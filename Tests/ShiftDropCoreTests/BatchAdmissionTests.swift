import Foundation
import XCTest
@testable import ShiftDropCore

@MainActor final class BatchAdmissionTests: XCTestCase {
    private func workspace() throws -> URL {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false)
        addTeardownBlock { try? FileManager.default.removeItem(at: root) }
        return root
    }

    private func source(_ directory: URL, _ name: String) throws -> URL {
        let file = directory.appendingPathComponent(name + ".srt")
        try Data("1\n00:00:01,007 --> 00:00:02,999\n\(name)\n".utf8).write(to: file)
        return file
    }

    func testWholeSelectionBecomesRunnableTogether() async throws {
        let root = try workspace()
        let owner = try QueueSession(directory: root.appendingPathComponent("queue"))
        let a = try source(root, "one"), b = try source(root, "two")
        let before = try owner.enqueue(input: a, format: .vtt)
        let manifest = owner.directory.appendingPathComponent("manifest.json")
        let original = try Data(contentsOf: manifest)
        var writes = 0
        owner.beforeManifestWrite = { writes += 1 }
        XCTAssertThrowsError(try owner.enqueue(inputs: [b, root.appendingPathComponent("missing.srt")], format: .vtt))
        XCTAssertThrowsError(try owner.enqueue(inputs: Array(repeating: a, count: 100), format: .vtt))
        XCTAssertEqual(writes, 0)
        XCTAssertEqual(owner.jobs.map(\.id), [before.id])
        XCTAssertEqual(try Data(contentsOf: manifest), original)
        let known = try FileManager.default.contentsOfDirectory(atPath: owner.directory.path).sorted()
        XCTAssertEqual(known.filter { $0.hasPrefix("input-") }.count, 1)
        owner.beforeManifestWrite = { throw POSIXError(.ENOSPC) }
        XCTAssertThrowsError(try owner.enqueue(inputs: [a,b], format: .vtt))
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: owner.directory.path).sorted(), known)
        XCTAssertEqual(try Data(contentsOf: manifest), original)
        XCTAssertEqual(owner.jobs.map(\.id), [before.id])
        owner.beforeManifestWrite = { writes += 1 }
        let added = try owner.enqueue(inputs: [a,b], format: .vtt)
        XCTAssertEqual(writes, 1)
        XCTAssertEqual(added.map(\.input), [a,b].map(\.standardizedFileURL))
        XCTAssertEqual(owner.jobs.count, 3)
    }

    func testInspectionNeverCreatesOrRewritesEvenInterruptedWork() async throws {
        let root = try workspace()
        let dir = root.appendingPathComponent("queue")
        XCTAssertThrowsError(try QueueSession.inspect(directory: dir))
        XCTAssertFalse(FileManager.default.fileExists(atPath: dir.path))
        var owner: QueueSession? = try QueueSession(directory: dir)
        XCTAssertThrowsError(try QueueSession.inspect(directory: dir))
        let a = try source(root, "α track")
        let b = try source(root, "β track")
        try Data(contentsOf: a).write(to: b)
        let added = try owner!.enqueue(inputs: [a,b], format: .vtt)
        owner = nil
        let manifest = dir.appendingPathComponent("manifest.json")
        var saved = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: manifest)) as? [String:Any])
        var jobs = try XCTUnwrap(saved["jobs"] as? [[String:Any]])
        for index in jobs.indices { jobs[index]["state"] = "running" }
        saved["jobs"] = jobs
        let input = try JSONSerialization.data(withJSONObject: saved)
        try input.write(to: manifest)
        let report = try QueueSession.inspect(directory: dir)
        XCTAssertTrue(report.needsAttention)
        XCTAssertEqual(report.jobs.map(\.inputName), ["α track.srt", "β track.srt"])
        XCTAssertEqual(report.jobs[0].inputSHA256, report.jobs[1].inputSHA256)
        XCTAssertEqual(report.jobs.map(\.state), ["interrupted","interrupted"])
        XCTAssertEqual(report.jobs.map(\.nextAction), ["review_then_retry","review_then_retry"])
        XCTAssertThrowsError(try QueueSession(resuming: dir, job: UUID()))
        XCTAssertEqual(try Data(contentsOf: manifest), input)

        let selected = try QueueSession(resuming: dir, job: added[1].id)
        XCTAssertEqual(selected.jobs.map(\.state), [.running, .interrupted])
        XCTAssertTrue(selected.jobs[1].canRetry)
        try selected.retry(added[1].id)
        let result = try await selected.execute(added[1].id, destination: root.appendingPathComponent("out"))
        XCTAssertEqual(result.outputURLs.map(\.lastPathComponent), ["β track.vtt"])
        XCTAssertEqual(selected.jobs.map(\.state), [.running,.complete])
        XCTAssertFalse(selected.jobs[1].canRetry)
        XCTAssertFalse(FileManager.default.fileExists(atPath: root.appendingPathComponent("out/α track.vtt").path))
    }

    func testChangedSourceAndChangedResultHaveDifferentActions() async throws {
        let root = try workspace()
        let dir = root.appendingPathComponent("queue")
        var owner: QueueSession? = try QueueSession(directory: dir)
        let a = try source(root, "a"), b = try source(root, "b")
        let jobs = try owner!.enqueue(inputs: [a,b], format: .vtt)
        let result = try await owner!.execute(jobs[0].id, destination: root.appendingPathComponent("out"))
        owner = nil
        try Data("edited".utf8).write(to: b)
        let before = try QueueSession.inspect(directory: dir)
        XCTAssertEqual(before.jobs.map(\.nextAction), ["none", "restore_source_or_create_new"])
        let output = result.outputURLs[0]
        try Data(contentsOf: output).write(to: output, options: .atomic)
        let after = try QueueSession.inspect(directory: dir)
        XCTAssertTrue(after.needsAttention)
        XCTAssertEqual(after.jobs[0].state, "output_changed")
        XCTAssertEqual(after.jobs[0].nextAction, "review_output")
    }
}
