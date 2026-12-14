#!/bin/bash
set -euo pipefail

binary="${1:?Usage: bash scripts/test-batch-resume.sh PATH_TO_SHIFTDROP_BINARY}"
if [[ "$binary" != /* ]]; then binary="$PWD/$binary"; fi
work="$(mktemp -d "${TMPDIR:-/tmp}/shiftdrop-resume-test.XXXXXX")"
trap 'rm -rf "$work"' EXIT

printf '1\n00:00:01,007 --> 00:00:02,999\nFirst sample\n' > "$work/first.srt"
printf '1\n00:00:01,007 --> 00:00:02,999\nSecond sample\n' > "$work/second.srt"
"$binary" --batch-new "$work/queue" "$work/output" vtt \
  "$work/first.srt" "$work/second.srt" > "$work/new.stdout"
first_id="$(awk '$1 == "complete" && /\/first\.vtt$/ {print $2}' "$work/new.stdout")"
second_id="$(awk '$1 == "complete" && /\/second\.vtt$/ {print $2}' "$work/new.stdout")"
test -n "$first_id"
test -n "$second_id"
grep -q '^WEBVTT$' "$work/output/first.vtt"
grep -q '^WEBVTT$' "$work/output/second.vtt"
cp "$work/output/second.vtt" "$work/expected-second.vtt"
printf 'Replacement output\n' > "$work/replacement.vtt"
cp "$work/replacement.vtt" "$work/expected-first.vtt"
mv -f "$work/replacement.vtt" "$work/output/first.vtt"

status=0
"$binary" --batch-resume "$work/queue" "$work/output" \
  > "$work/resume.stdout" 2> "$work/resume.stderr" || status="$?"
if [[ "$status" != 1 ]]; then
  echo "Expected per-job failure exit status 1, got $status." >&2
  cat "$work/resume.stderr" >&2
  exit 1
fi
grep -F "ShiftDrop batch $first_id:" "$work/resume.stderr"
grep -Fx "complete $second_id" "$work/resume.stdout"
cmp "$work/expected-first.vtt" "$work/output/first.vtt"
cmp "$work/expected-second.vtt" "$work/output/second.vtt"
outputs=("$work/output/"*)
test "${#outputs[@]}" -eq 2

# A stopped job must stay visible without rewriting the recovery record.
printf 'Not a directory\n' > "$work/wrong-destination"
status=0
"$binary" --batch-new "$work/paused" "$work/wrong-destination" vtt \
  "$work/first.srt" "$work/second.srt" > "$work/failed.stdout" 2> "$work/failed.stderr" || status="$?"
test "$status" = 1
cp "$work/paused/manifest.json" "$work/original.json"
status=0
"$binary" --batch-status "$work/paused" > "$work/status.json" || status="$?"
test "$status" = 1
cmp "$work/paused/manifest.json" "$work/original.json"
second_id="$(python3 - "$work/status.json" <<'PY'
import json, sys
jobs = json.load(open(sys.argv[1]))["jobs"]
if len(jobs) != 2 or any(j["state"] != "failed" or j["next_action"] != "review_then_retry" for j in jobs):
    raise SystemExit("Expected two reviewable failures")
if [j["input_name"] for j in jobs] != ["first.srt", "second.srt"]:
    raise SystemExit("Job names did not identify the chosen file")
print(jobs[1]["id"])
PY
)"
for missing in "--job" "--job=$second_id" ""; do
  status=0
  (cd "$work" && "$binary" --batch-resume "$work/paused" "$missing") 2> "$work/missing.stderr" || status="$?"
  test "$status" = 2
  cmp "$work/original.json" "$work/paused/manifest.json"
  if [[ -n "$missing" ]]; then test ! -e "$work/$missing"; fi
done
"$binary" --batch-resume "$work/paused" "$work/new-output" --job "$second_id"
test ! -e "$work/new-output/first.vtt"
cmp "$work/expected-second.vtt" "$work/new-output/second.vtt"
status=0
"$binary" --batch-status "$work/paused" > "$work/partial.json" || status="$?"
test "$status" = 1
python3 - "$work/partial.json" <<'PY'
import json, sys
if [row["state"] for row in json.load(open(sys.argv[1]))["jobs"]] != ["failed","complete_verified"]:
    raise SystemExit("Selective retry touched the wrong job")
PY
"$binary" --batch-resume "$work/paused" "$work/new-output"
"$binary" --batch-status "$work/paused" > "$work/completed.json"
test -f "$work/new-output/first.vtt"
test ! -e "$work/new-output/second (2).vtt"
