#!/usr/bin/env bash
# Download YouTube auto-caption transcripts -- for one video, or for a channel's
# videos within a date range -- and write timestamped markdown.
#
# Usage:
#   fetch_transcripts.sh [--no-timestamps] [--chunk N] <video_url>
#   fetch_transcripts.sh [--no-timestamps] [--chunk N] <channel_url> [start_YYYYMMDD] [end_YYYYMMDD] [max]
#
# Args:
#   --no-timestamps    optional; omit the [HH:MM:SS] prefixes (still markdown,
#                      still with frontmatter)
#   --chunk N          optional; group text into ~N-second paragraphs instead of
#                      one timestamped line per caption line
#   video_url          a single video: a watch?v=, youtu.be/, /shorts/, /live/ or
#                      /embed/ link. Dates and max don't apply and are ignored.
#   channel_url        e.g. https://www.youtube.com/@AIDailyBrief/videos
#   start              inclusive lower bound, YYYYMMDD (default: 7 days ago)
#   end                inclusive upper bound, YYYYMMDD (default: today)
#   max                optional cap on number of transcripts (default: no cap)

set -euo pipefail

STRIP=0
CHUNK=0
while [ "$#" -gt 0 ]; do
  case "${1:-}" in
    --no-timestamps) STRIP=1; shift ;;
    --keep-timestamps) shift ;;   # accepted for compatibility; now the default
    --chunk) CHUNK="${2:?--chunk needs a number of seconds}"; shift 2 ;;
    *) break ;;
  esac
done

case "$CHUNK" in
  ''|*[!0-9]*) echo "Error: --chunk must be a whole number of seconds" >&2; exit 1 ;;
esac

if [ "$#" -lt 1 ]; then
  echo "Usage: $0 [--no-timestamps] [--chunk N] <video_url>" >&2
  echo "       $0 [--no-timestamps] [--chunk N] <channel_url> [start_YYYYMMDD] [end_YYYYMMDD] [max]" >&2
  exit 1
fi

URL="$1"
START="${2:-}"
END="${3:-}"
MAX="${4:-}"

# A link to one video rather than a channel. Channel tabs like /@name/shorts
# have nothing after the tab name, so they don't match.
SINGLE=0
case "$URL" in
  *watch\?*v=*|*youtu.be/?*|*/shorts/?*|*/live/?*|*/embed/?*) SINGLE=1 ;;
esac

if [ "$SINGLE" -eq 1 ]; then
  if [ -n "$START$END$MAX" ]; then
    echo ">> Single video URL: ignoring the date range / max arguments."
  fi
else
  # A missing date range would otherwise mean "the entire channel". Fall back to
  # the last week instead -- a wrong guess costs a few files, not a back catalog.
  DEFAULT_DAYS=7

  days_ago() {
    date -v-"$1"d +%Y%m%d 2>/dev/null || date -d "$1 days ago" +%Y%m%d
  }

  if [ -z "$START" ] || [ -z "$END" ]; then
    [ -n "$START" ] || START="$(days_ago "$DEFAULT_DAYS")"
    [ -n "$END" ] || END="$(date +%Y%m%d)"
    echo ">> No date range given; defaulting to the last $DEFAULT_DAYS days ($START..$END)."
    echo ">> Pass explicit dates to widen it."
  fi

  for d in "$START" "$END"; do
    case "$d" in
      [0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]) : ;;
      *) echo "Error: dates must be YYYYMMDD (got '$d')" >&2; exit 1 ;;
    esac
  done

  if [ "$START" -gt "$END" ]; then
    echo "Error: start date $START is after end date $END" >&2
    exit 1
  fi

  # Normalize to the /videos tab so we get the channel's uploads newest-first.
  case "$URL" in
    */videos) : ;;
    */) URL="${URL}videos" ;;
    *) URL="${URL}/videos" ;;
  esac
fi

# yt-dlp is the only dependency: it converts ttml -> srt itself, without ffmpeg.
command -v yt-dlp >/dev/null 2>&1 || { echo "Error: yt-dlp not found on PATH" >&2; exit 1; }

if [ "$SINGLE" -eq 1 ]; then
  # --no-playlist: a watch link copied out of a playlist carries &list=..., and
  # without this yt-dlp would fetch the whole playlist.
  SELECT_ARGS=(--no-playlist)
  echo ">> Fetching transcript for $URL"
else
  # --break-match-filters stops the run once we pass below the start date
  # (channel is newest-first), so we don't scan the whole back catalog.
  # --max-downloads stops once the cap is hit. Both exit non-zero by design,
  # so we tolerate those specific cases.
  SELECT_ARGS=(
    --break-match-filters "upload_date >= '$START'"
    --match-filter "upload_date <= '$END'"
    --lazy-playlist
  )
  if [ -n "$MAX" ]; then
    SELECT_ARGS+=(--max-downloads "$MAX")
  fi
  echo ">> Fetching transcripts from $URL for $START..$END ${MAX:+(max $MAX)}"
fi

# Snapshot everything already in this directory. Only files that appear after
# the fetch belong to this run, and only those get converted or deleted --
# whatever else is here is someone else's, whatever it happens to be named.
shopt -s nullglob dotglob
PRE=$'\n'
for f in *; do
  PRE="$PRE$f"$'\n'
done
shopt -u dotglob

is_ours() {
  case "$PRE" in
    *$'\n'"$1"$'\n'*) return 1 ;;
    *) return 0 ;;
  esac
}

# The output is also kept in a log so a rate limit can be told apart from an
# empty date range afterward: yt-dlp reports HTTP 429 per video and carries on,
# which otherwise looks exactly like "nothing matched".
LOG="$(mktemp "${TMPDIR:-/tmp}/fetch_transcripts.XXXXXX")"
trap 'rm -f "$LOG"' EXIT

{ yt-dlp "$URL" \
  "${SELECT_ARGS[@]}" \
  --skip-download \
  --write-auto-subs \
  --sub-langs "en" \
  --sub-format ttml \
  --convert-subs srt \
  -o "%(upload_date)s - %(title)s [%(id)s].%(ext)s" 2>&1 || true; } | tee "$LOG"

RATE_LIMITED="$(grep -c 'HTTP Error 429' "$LOG" || true)"

rate_limit_notice() {
  echo ">> YouTube rate-limited this run (HTTP 429 Too Many Requests): $RATE_LIMITED caption download(s) were refused${1:-}." >&2
  echo ">> Those videos do have captions; YouTube is throttling this network. Wait a while and run the same command again." >&2
}

srts=()
skipped=0
for f in *; do
  if is_ours "$f"; then
    case "$f" in *.en.srt) srts+=("$f") ;; esac
  else
    skipped=$((skipped + 1))
  fi
done

if [ "$skipped" -gt 0 ]; then
  echo ">> Ignoring $skipped file(s) that were already in this directory."
fi

if [ "${#srts[@]}" -eq 0 ]; then
  if [ "$RATE_LIMITED" -gt 0 ]; then
    rate_limit_notice ", so no transcripts were saved"
    exit 1
  fi
  if [ "$SINGLE" -eq 1 ]; then
    echo ">> No transcript saved: that video has no English auto-captions, or yt-dlp could not fetch it (see its output above)." >&2
    exit 1
  fi
  echo ">> No transcripts matched that range." >&2
  exit 0
fi

AWK_PROG="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/srt_to_md.awk"

if [ "$STRIP" -eq 1 ]; then
  echo ">> Converting ${#srts[@]} file(s) to .md (no timestamps)..."
else
  echo ">> Converting ${#srts[@]} file(s) to timestamped .md..."
fi

mds=()
for f in "${srts[@]}"; do
  base="${f%.en.srt}"
  date_part="${base%% - *}"
  title="${base#* - }"
  # yt-dlp appends " [VIDEOID]" via the -o template; peel it back off.
  vid="${title##*\[}"; vid="${vid%\]}"
  title="${title% \[*\]}"
  {
    printf -- '---\ntitle: %s\n' "$title"
    if [ "$date_part" != "$base" ]; then
      printf 'date: %s\n' "$date_part"
    fi
    printf 'video_id: %s\nurl: https://www.youtube.com/watch?v=%s\n' "$vid" "$vid"
    printf -- '---\n\n# %s\n\n' "$title"
    if [ "$STRIP" -eq 0 ]; then
      printf 'Link to any moment: `https://www.youtube.com/watch?v=%s&t=<seconds>s`\n\n' "$vid"
    fi
    awk -v chunk="$CHUNK" -v stamps="$((1 - STRIP))" -f "$AWK_PROG" "$f"
  } > "$base.md"
  mds+=("$base.md")
done

# Remove the intermediate .srt files, keep the readable .md
rm -f "${srts[@]}"

echo ">> Done. Transcripts:"
ls -1 "${mds[@]}"

# Some videos came through and some were throttled: say so, so a short list
# isn't mistaken for the complete range.
if [ "$RATE_LIMITED" -gt 0 ]; then
  rate_limit_notice "; the list above is incomplete"
  exit 1
fi
