<p align="center"><img src="../assets/AppIcon.png" width="100" alt="ShiftDrop icon"></p>
<h1 align="center">ShiftDrop</h1>
<p align="center"><strong>Stay in Finder.</strong><br>Drag a file. Hold Shift. Drop on its next format.</p>
<p align="center"><a href="https://github.com/nazeeh111/ShiftDrop/releases/latest">Download for Mac</a> · <a href="#install">Install</a> · <a href="TOOLS.md">Tools</a> · <a href="FORMATS.md">Formats</a> · <a href="../CHANGELOG.md">Changes</a></p>

[![macOS build](https://github.com/nazeeh111/ShiftDrop/actions/workflows/ci.yml/badge.svg)](https://github.com/nazeeh111/ShiftDrop/actions/workflows/ci.yml)
[![Latest release](https://img.shields.io/github/v/release/nazeeh111/ShiftDrop)](https://github.com/nazeeh111/ShiftDrop/releases/latest)
![macOS 13+](https://img.shields.io/badge/macOS-13%2B-132119)
[![MIT license](https://img.shields.io/badge/license-MIT-CFFA6B)](../LICENSE)

ShiftDrop is a background Finder file utility. It starts quietly in the menu bar, including on first launch. A radial wheel appears at your pointer when you drag files and hold a modifier. Converted copies land beside their originals. A small job panel shows progress and results.

There is no dashboard to open or Dock icon to switch to. Settings and file editors appear only when you ask for them. macOS installs the background utility in an ordinary `.app` bundle.

[![Watch ShiftDrop in Finder: 20-second native utility demo](../assets/brag-utility.gif)](https://github.com/nazeeh111/ShiftDrop/releases/download/v0.2.0/ShiftDrop-0.2.0-demo.mp4)

[Watch the 20-second film](https://github.com/nazeeh111/ShiftDrop/releases/download/v0.2.0/ShiftDrop-0.2.0-demo.mp4) · [Editable presentation source](../presentation/rebuild.md). Actual native captures with explanatory motion.

## Three gestures

| Hold while dragging | At your pointer | After you drop |
| --- | --- | --- |
| **Shift** | Compatible output formats | Convert locally and save a new copy. |
| **Command** | Tools for the selected files | Open that tool's preview and controls. |
| **Control** | Six file actions | AirDrop, Float, Copy files, Move, Copy paths or Terminal. |

Start the drag and hold a key briefly, or hold it before starting a fresh drag. Release the key and keep dragging; the wheel stays open until you drop or cancel. Move into a labeled sector to select it. The center is a safe area that performs no operation. A second ring keeps longer format lists accessible.

Change the three keys in **Settings**. The menu bar can also open each wheel manually; click a format or use arrow keys and Return, then choose files. VoiceOver can activate its labeled operations. Finder's Escape cancels an external drag; the wheel then dismisses. Reading public drag/modifier state does not require Accessibility or Input Monitoring access.

## Copies where the files are

Conversions save beside **each** original by default, including selections from different folders. Individual tool outputs follow their source folders; combined results such as collages or merged PDFs use the first source's folder. Choose a custom destination in Settings or in a tool when you want one.

Existing names receive numbered suffixes. Originals are preserved by conversions and editing tools. **Move** is an explicit exception: it asks for a destination and confirmation before relocating originals. Unfinished output is cleaned up after failures or cancellation. Closing the job panel keeps active work running; reopen it from **Recent Jobs**.

Quick drops arriving during an active conversion wait for that batch, then run automatically. Per-file formats, errors, retries and results remain available in the compact job panel. The queue is saved locally and restored when ShiftDrop reopens. Completed copies can be revealed in Finder automatically; disable that in Settings if desired.

## Tools when you need them

Choose a tool from the Command wheel. Its editor opens with the dropped files, actual previews, input ordering and output controls. **Render preview** runs the real operation in temporary storage; **Save a copy** creates the new result.

- **Images:** resize/compress, crop, exposure/color/detail adjustments, layered annotations, backgrounds/frames, local face/text detection and manual redaction, collages and image PDFs.
- **Video:** trim, crop, speed, join, snapshots, custom splits and timed rectangular covers or blur. Requires FFmpeg and ffprobe.
- **Audio:** edge-silence trim, measured loudness normalization, mono/stereo gains, selected-interval bleeps and waveform videos. Requires FFmpeg and ffprobe.
- **PDF:** merge, reorder, repeat, omit and rotate pages; document-information edits; raster compression.
- **General:** supported metadata reports/edits, archive extraction/repacking and ZIP compression.

[Tool controls and exact limits](TOOLS.md) · [Conversion routes and fidelity limits](FORMATS.md)

Everything is processed locally using macOS frameworks and optional installed engines. No account is required. AirDrop uses Apple's sharing service when you explicitly choose it.

## Install

1. Download the [stable v0.2.0 ZIP with its MIT license](https://github.com/nazeeh111/ShiftDrop/releases/download/v0.2.0/ShiftDrop-0.2.0-macOS-with-license.zip) and [matching checksum](https://github.com/nazeeh111/ShiftDrop/releases/download/v0.2.0/ShiftDrop-0.2.0-macOS-with-license.zip.sha256), or choose [v0.2.1 Preview 1](https://github.com/nazeeh111/ShiftDrop/releases/tag/v0.2.1-preview.1) to try saved conversion batches. The prebuilt binaries target **Apple silicon** and declare **macOS 13 or later**.
2. For the stable ZIP, verify the download from the directory containing both files with `shasum -a 256 -c ShiftDrop-0.2.0-macOS-with-license.zip.sha256`. Extract the ZIP and move **ShiftDrop.app** into Applications.
3. Open ShiftDrop once and look for its menu bar icon. Save the [sample PNG](https://raw.githubusercontent.com/nazeeh111/ShiftDrop/a194dc0425e12d82cd7efcebf19ce5c46c864709/presentation/assets/Signal.png) in a writable folder. Drag it in Finder, hold **Shift**, and drop on **JPEG**. The folder now contains both `Signal.png` and its JPEG copy. Open **Recent Jobs** from the menu bar to inspect the conversion.

The build is ad-hoc signed and **not Apple notarized**, so macOS may block a downloaded copy. Building from source is available below. Launch at login is off until you enable it in Settings; install in Applications first. No LaunchAgent or system daemon is installed.

### Optional local engines

**FFmpeg and ffprobe** enable media tools and extra image encoders. Discovery checks `PATH`, `/opt/homebrew/bin`, `/usr/local/bin`, `/usr/bin` and `~/.local/bin`. Codec support depends on the installed build.

**LibreOffice** enables spreadsheet, presentation and additional document routes. Discovery checks `/Applications`, `~/Applications` and `soffice` on `PATH`. Office/text helpers use isolated temporary storage and `/usr/bin/sandbox-exec` to deny network access.

ShiftDrop does not download or bundle those executables. Reopen the utility after installing them.

## Material limits

- Apple Pages documents are unsupported.
- PDF-to-document exports reflow selectable text. They do not reconstruct layout or perform OCR. PDF-to-PPTX uses page images; PDF-to-XLSX uses extracted text rows.
- Spreadsheet delimited export keeps the first sheet's values. Markdown/EPUB exports reflow text. Some image conversions use the first frame; still-image tools reject animated or multipage input.
- SVG input is rasterized after rejecting scripts and external resources.
- PDF raster compression loses text selection, forms, links and vector structure. A compressed result is not always smaller.
- Face/text detection can miss content. Blur can remain recognizable. Metadata removal has a format-specific scope, rather than being a complete privacy audit.

The guides document support rather than promising arbitrary codec/document compatibility. [Verification](VERIFICATION.md) separates actual checks from untested environments.

## Build from source

Requires macOS 13+ and an Xcode toolchain with Swift 5.9+. No third-party Swift package dependencies.

```sh
git clone https://github.com/nazeeh111/ShiftDrop.git
cd ShiftDrop
swift test --scratch-path /private/tmp/shiftdrop-tests
bash scripts/package.sh
open dist/ShiftDrop.app
```

Packaging stages outside cloud-synced storage, validates the bundle, applies and verifies an ad-hoc signature, and writes an app/ZIP into `dist/`. The binary targets the build machine's architecture. The ZIP is the distributable to preserve when cloud storage adds Finder metadata to an extracted bundle.

The optional command-line converter runs without opening windows:

```sh
dist/ShiftDrop.app/Contents/MacOS/ShiftDrop --convert /path/to/photo.png --to jpeg --output /path/to/results
```

Use lowercase format names such as `jpeg`, `docx` or `tgz`. It prints result paths on success and exits nonzero on failure. File tools are exposed through the UI and `ShiftDropCore`'s `ToolRequest` API.

## Contribute

[Report a reproducible bug](https://github.com/nazeeh111/ShiftDrop/issues/new?template=bug_report.yml) with the utility/macOS versions, exact steps, expected result and input type. Share only nonprivate sample files. CI runs the test suite and packages a build; release checks are documented separately.

Original Swift source and graphics use the [MIT license](../LICENSE). Apple frameworks/SF Symbols and optional FFmpeg/LibreOffice retain their respective terms. Optional executables are not redistributed. Presentation audio credits are supplied with the demo.

### Resumable conversion batches

ShiftDrop saves the conversion queue under its application-support `ShiftDrop/Queue` directory. That directory contains source paths, captured source bytes for recoverable jobs, staged output and receipts; treat it as private. Opening the app does not automatically run interrupted jobs or silently reacquire file permissions. Review an interrupted job and choose Retry after restoring access. The saved paths are not security-scoped bookmarks.

Recoverable jobs use bounded regular inputs and a single regular output of at most 32 MiB. Text, subtitle and native image conversions consume the captured bytes directly. Other single-file converters use an exclusively owned private snapshot and check its identity before and after conversion; a malicious change-and-restore during conversion is outside that check. Inputs are checked again before a new publication. The queue and destination must be on the same volume for exclusive hard-link publication. An existing name is never replaced; a numbered name is selected and recorded before publication. Reopening reconciles a previously published output only when it is the same file as the retained stage and matches its saved digest. Stages are retained as recovery evidence and consume disk space; completed outputs can be verified without trusting a filename alone.

Directory inputs, directory or multi-file outputs, and inputs over 32 MiB remain available as explicitly labeled one-shot operations. Interrupted one-shot jobs cannot be retried automatically: inspect the destination and create a new job. Their output paths and staging cleanup are not independently verified after restart. File Tools also remain one-shot and are not resumed. Original inputs are never intentionally deleted. When rollback cannot safely verify an output or cleanup fails, the path is retained and reported. Cleanup checks assume stable parent directories and are not a hostile-filesystem sandbox.

The headless batch commands use the same queue owner:

```sh
ShiftDrop --batch-new /path/to/new-session /path/to/output vtt /path/to/input.srt
ShiftDrop --batch-status /path/to/new-session
ShiftDrop --batch-resume /path/to/new-session /path/to/output
```

A session path for `--batch-new` must not already exist. Resume is explicit. A changed or unavailable recoverable output is reported by job ID and left untouched, while other jobs can finish. The command exits nonzero if any job needs attention. Interrupted one-shot jobs are never repeated. In the earlier 0.2.1 preview, a failed planning step may leave already-added jobs in the new session. Current source captures the whole selection before publishing its job list. The private session directory can remain empty of jobs if planning fails. A Finder drop continues to list any skipped inputs. No durable handoff to another machine or automatic restoration of sandbox authority is claimed.


### Retry a single file

In **Recent Jobs**, open the file’s actions menu and choose **Retry only this file**. A separate waiting item stays queued. This action is available for eligible failed or interrupted conversions when the queue is idle.

Use the current source build for this flow. The older downloads retain their existing behavior. Close any other owner of the batch first. You can inspect a stopped session without changing its manifest, creating a lock or running conversions.

```sh
ShiftDrop --batch-status /path/to/session
ShiftDrop --batch-resume /path/to/session /path/to/output --job ID
ShiftDrop --batch-status /path/to/session
```

Use `input_name` to identify the source by its filename, then replace `ID` with the full UUID from that status row. Directory components are omitted. For paths beginning with a dash, use an explicit prefix such as `./--job`. A missing destination is an error. Use the same destination if the job already has a prepared output. Without `--job`, resume works through the entire batch. A successful selected retry returns 0 for that job even if a different item still needs attention. Check the batch again to see what remains.

| Status or next action | What to do |
| --- | --- |
| `complete_verified` | The retained stage and the copy still share a file identity, byte count and digest. A later edit to the source is reported separately. |
| `one_shot_unverified` | Inspect the output yourself. The saved path alone does not establish its contents. |
| `resume` or `review_then_retry` | Check the job message and destination. Resolve access and input problems before retrying the selected item. |
| `restore_source_or_create_new` | Restore the exact source or plan a new conversion for the changed file. |
| `reconcile_receipt` | Resume explicitly against the original destination. A previously linked result must match the retained stage. |
| `review_output` or `inspect_then_create_new` | Review the existing files. These items cannot be retried as ordinary conversions. A new conversion chooses an unused name. |

Batch commands return 0 for finished work, 1 for work still requiring attention and 2 for an invalid request or unavailable session. Empty sessions return 1 on status and cannot be resumed. Status represents a saved running item as interrupted in memory. It leaves the file unchanged. Existing schema 1 batches need no migration. Inspection reads files locally, and error messages may include local paths. Keep the report private.

The [packaged-app test](../scripts/test-batch-resume.sh) uses two real subtitle conversions and a destination that is a regular file. Both jobs fail. Retrying the second by ID into a directory publishes only `second.vtt`. Batch status returns 1 until the first conversion finishes. A final full resume leaves exactly one copy of each. The same test replaces one completed output, checks that verification refuses it, and preserves the other file.
