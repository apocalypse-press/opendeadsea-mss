#!/usr/bin/env bash
# VirusTotal scan of the offline Open Dead Sea explorer zip.
#
# Looks the zip up on VirusTotal by its SHA-256; uploads it only if
# VirusTotal has never seen it. Waits for the analysis, writes a Markdown
# report (also appended to the GitHub Actions job summary when present),
# and exits 1 if any engine rates the file malicious or suspicious, if the
# analysis does not finish, or if the scan cannot run. Fails closed.
#
# The API key is read from the VT_API_KEY environment variable only (the
# same secret name the Lex, Word, Verse and Scroll release workflows use).
# It is passed to curl through a config on stdin, never on the command line,
# and is never printed.
#
# Usage: virustotal_offline.sh [zip] [report.md]
#   zip defaults to offline/opendeadsea-offline.zip
#   report defaults to vt-report/virustotal.md
#
# Free public API limits: 4 requests/minute, 500/day. Polling every 20 s
# stays under that.
set -euo pipefail

zip="${1:-offline/opendeadsea-offline.zip}"
report="${2:-vt-report/virustotal.md}"
api="https://www.virustotal.com/api/v3"

mkdir -p "$(dirname "$report")"

summary() {
  if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
    cat "$report" >> "$GITHUB_STEP_SUMMARY"
  fi
  cat "$report"
}

not_run() {
  {
    echo "# VirusTotal check: not run"
    echo
    echo "$1"
    echo
    echo "No scan result is claimed. Nothing should be published as verified until a scan finishes clean."
  } > "$report"
  echo "::error title=VirusTotal::$1"
  summary
  exit 1
}

[ -f "$zip" ] || not_run "File not found: ${zip}"
[ -n "${VT_API_KEY:-}" ] || not_run "The VT_API_KEY secret is not set, so ${zip} was not scanned."
command -v jq >/dev/null 2>&1 || not_run "jq is not installed, so the VirusTotal response cannot be read."
command -v curl >/dev/null 2>&1 || not_run "curl is not installed."

# curl with the API key supplied on stdin (not argv).
vt_curl() {
  printf 'header = "x-apikey: %s"\n' "$VT_API_KEY" | curl -sS -K - "$@"
}

name="$(basename "$zip")"
size="$(stat -c %s "$zip")"
sha="$(sha256sum "$zip" | awk '{print $1}')"
link="https://www.virustotal.com/gui/file/${sha}"
echo "Scanning ${name} (${size} bytes, sha256 ${sha})"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# 1. Look the file up by hash.
code="$(vt_curl -o "$tmp/lookup.json" -w '%{http_code}' "${api}/files/${sha}" || echo 000)"
stats=""
scan_date=""
source=""

if [ "$code" = "200" ]; then
  stats="$(jq -c '.data.attributes.last_analysis_stats // empty' "$tmp/lookup.json")"
  scan_date="$(jq -r '.data.attributes.last_analysis_date // empty' "$tmp/lookup.json")"
  source="existing VirusTotal report (looked up by SHA-256)"
  if [ -z "$stats" ] || [ "$stats" = "null" ]; then
    stats=""
  fi
elif [ "$code" != "404" ]; then
  not_run "VirusTotal lookup for ${sha} failed with HTTP ${code}. ${name} was not scanned."
fi

# 2. Upload only if VirusTotal does not already have a finished report.
if [ -z "$stats" ]; then
  if [ "$size" -gt 33554432 ]; then
    ucode="$(vt_curl -o "$tmp/upload_url.json" -w '%{http_code}' "${api}/files/upload_url" || echo 000)"
    [ "$ucode" = "200" ] || not_run "Could not get a VirusTotal upload URL (HTTP ${ucode})."
    url="$(jq -r '.data // empty' "$tmp/upload_url.json")"
    [ -n "$url" ] || not_run "VirusTotal upload URL response was empty."
  else
    url="${api}/files"
  fi
  pcode="$(vt_curl -o "$tmp/upload.json" -w '%{http_code}' -F "file=@${zip}" "$url" || echo 000)"
  if [ "$pcode" != "200" ]; then
    not_run "VirusTotal upload of ${name} failed with HTTP ${pcode}."
  fi
  analysis="$(jq -r '.data.id // empty' "$tmp/upload.json")"
  [ -n "$analysis" ] || not_run "VirusTotal upload of ${name} returned no analysis id."
  source="fresh upload"
  for _ in $(seq 1 45); do
    sleep 20
    acode="$(vt_curl -o "$tmp/analysis.json" -w '%{http_code}' "${api}/analyses/${analysis}" || echo 000)"
    if [ "$acode" = "200" ] && [ "$(jq -r '.data.attributes.status // empty' "$tmp/analysis.json")" = "completed" ]; then
      stats="$(jq -c '.data.attributes.stats // empty' "$tmp/analysis.json")"
      scan_date="$(jq -r '.data.attributes.date // empty' "$tmp/analysis.json")"
      break
    fi
  done
  # Prefer the file object's last_analysis_date if the analysis has none.
  if [ -n "$stats" ]; then
    fcode="$(vt_curl -o "$tmp/file.json" -w '%{http_code}' "${api}/files/${sha}" || echo 000)"
    if [ "$fcode" = "200" ]; then
      file_stats="$(jq -c '.data.attributes.last_analysis_stats // empty' "$tmp/file.json")"
      file_date="$(jq -r '.data.attributes.last_analysis_date // empty' "$tmp/file.json")"
      if [ -n "$file_stats" ] && [ "$file_stats" != "null" ]; then
        stats="$file_stats"
      fi
      if [ -n "$file_date" ]; then
        scan_date="$file_date"
      fi
    fi
  fi
fi

if [ -z "$stats" ]; then
  {
    echo "# VirusTotal check"
    echo
    echo "| File | SHA-256 | Result | Report |"
    echo "|---|---|---|---|"
    echo "| ${name} | \`${sha}\` | NOT FINISHED | [report](${link}) |"
    echo
    echo "The analysis did not finish within 15 minutes. Re-run this workflow. Nothing is verified until it finishes."
  } > "$report"
  echo "::error title=VirusTotal::${name}: analysis did not finish in 15 minutes"
  summary
  exit 1
fi

mal="$(jq -r '.malicious // 0' <<<"$stats")"
sus="$(jq -r '.suspicious // 0' <<<"$stats")"
und="$(jq -r '.undetected // 0' <<<"$stats")"
harm="$(jq -r '.harmless // 0' <<<"$stats")"
timeout_n="$(jq -r '(.timeout // 0) + (."confirmed-timeout" // 0)' <<<"$stats")"
failure="$(jq -r '.failure // 0' <<<"$stats")"
unsupported="$(jq -r '."type-unsupported" // 0' <<<"$stats")"
engines="$(jq -r '[.[]] | add // 0' <<<"$stats")"
flagged=$((mal + sus))

when="unknown"
if [ -n "$scan_date" ] && [ "$scan_date" != "null" ]; then
  when="$(date -u -d "@${scan_date}" '+%Y-%m-%d %H:%M UTC' 2>/dev/null || echo "$scan_date")"
fi

result="clean"
status=0
if [ "$mal" -gt 0 ] || [ "$sus" -gt 0 ]; then
  result="FLAGGED"
  status=1
fi

{
  echo "# VirusTotal check"
  echo
  echo "| File | SHA-256 | Malicious | Suspicious | Undetected | Harmless | Engines | Result | Report |"
  echo "|---|---|---|---|---|---|---|---|---|"
  echo "| ${name} | \`${sha}\` | ${mal} | ${sus} | ${und} | ${harm} | ${engines} | ${result} (${flagged} / ${engines} flagged) | [report](${link}) |"
  echo
  echo "- Source: ${source}"
  echo "- Scan date: ${when}"
  echo "- Size: ${size} bytes"
  echo "- Other engine outcomes: timeout ${timeout_n}, failure ${failure}, type-unsupported ${unsupported}"
  echo "- Public report: ${link}"
  if [ "$status" -ne 0 ]; then
    echo
    echo "## Suggested fix"
    echo
    echo "- Open the report link and check which engines flagged the file and why."
    echo "- If it is a false positive, report it to those vendors from the VirusTotal page, then re-run this workflow."
    echo "- If it is not a false positive, find and remove the cause, rebuild the zip, and scan again before publishing."
    echo "- Do not link this file from /offline/ as verified while any engine flags it."
  fi
} > "$report"

if [ "$status" -ne 0 ]; then
  echo "::error title=VirusTotal::${name}: ${mal} malicious, ${sus} suspicious (${link})"
fi
summary
exit "$status"
