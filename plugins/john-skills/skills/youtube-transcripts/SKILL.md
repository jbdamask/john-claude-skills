---
name: youtube-transcripts
description: >
  Download transcripts (auto-captions) for a single YouTube video, or for a
  channel's videos within a date range, as timestamped markdown linked back to
  the source video. Use when the user wants to grab transcripts/subtitles/
  captions from a video or a channel, e.g. "get the transcript of this video",
  "download transcripts for all AI Daily Brief videos from July 2026", "get the
  captions from this channel for last month", "pull transcripts between two
  dates". Requires yt-dlp installed.
---

# YouTube Transcripts

Downloads English auto-caption transcripts — for one video, or for a channel's
videos in a given date range — and leaves one markdown file per video, with frontmatter linking it
back to the source video. Lines are timestamped by default; `--no-timestamps`
drops the times and leaves the prose.

## Requirements

`yt-dlp` must be on PATH. Nothing else is needed — `ffmpeg` is not used.

```bash
yt-dlp --version
```

If missing on macOS: `brew install yt-dlp`.

## Parameters

The first argument is either a video URL or a channel URL; the script tells
them apart.

- **video_url** — a single video: a `watch?v=`, `youtu.be/`, `/shorts/`, `/live/` or `/embed/` link. No dates or max; if given they're ignored. A `&list=` on the link is ignored too, so only that one video is fetched.
- **channel_url** — channel URL, e.g. `https://www.youtube.com/@AIDailyBrief/videos`. The `/videos` suffix is added automatically if absent.
- **start** (channel only) — inclusive start date, `YYYYMMDD`. Defaults to 7 days ago.
- **end** (channel only) — inclusive end date, `YYYYMMDD`. Defaults to today.
- **max** (optional, channel only) — cap on number of transcripts.
- **--no-timestamps** (optional flag, goes first) — omit the `[HH:MM:SS]` prefixes. Still markdown, still with the same frontmatter; only the per-line times go away.
- **--chunk N** (optional flag, goes first) — group the text into ~N-second paragraphs instead of one line per caption line. `--chunk 30` reads well as prose; the default is better for grepping and citing exact moments. Combines with `--no-timestamps` for plain paragraphs.

Timestamps are the default — don't pass a flag for them. Output is always `.md`,
and the intermediate `.srt` is never left behind.

Ask the user for the video or channel URL if it isn't given.

For several specific videos, run the script once per video URL.

**If a channel request has no date range, ask for one before running.** (A
single video needs no dates — just run it.) An active
channel can have thousands of videos, and a request that doesn't mention dates
is far more likely to be an oversight than a request for the entire back
catalog. Offer the last 7 days as the default and let the user widen it. Only
skip the question when the user has already stated a range, said something like
"everything" or "all of it", or already declined to narrow it.

Convert natural-language ranges yourself ("July 2026" → `20260701` `20260731`,
"last month", "since May"). Look up today's date rather than assuming it.

The script applies the same 7-day default on its own if dates are omitted, so a
forgotten range can't turn into a full-catalog download — but ask first rather
than relying on that.

## Usage

```bash
scripts/fetch_transcripts.sh [--no-timestamps] [--chunk N] <video_url>
scripts/fetch_transcripts.sh [--no-timestamps] [--chunk N] <channel_url> [start_YYYYMMDD] [end_YYYYMMDD] [max]
```

For a channel, omitting the dates fetches the last 7 days and says so.

Example — one video:

```bash
scripts/fetch_transcripts.sh "https://www.youtube.com/watch?v=lmQqiWQF_8I"
```

Example — all July 2026 videos from AI Daily Brief, as timestamped markdown:

```bash
scripts/fetch_transcripts.sh "https://www.youtube.com/@AIDailyBrief/videos" 20260701 20260731
```

Example — at most 5 transcripts:

```bash
scripts/fetch_transcripts.sh "https://www.youtube.com/@AIDailyBrief/videos" 20260701 20260731 5
```

Example — timestamps grouped into 30-second paragraphs:

```bash
scripts/fetch_transcripts.sh --chunk 30 "https://www.youtube.com/@AIDailyBrief/videos" 20260701 20260731
```

Example — prose without timestamps:

```bash
scripts/fetch_transcripts.sh --no-timestamps "https://www.youtube.com/@AIDailyBrief/videos" 20260701 20260731
```

Output lands in the current directory as `YYYYMMDD - Title [VIDEOID].md`. The
video ID is kept in the filename so a transcript can always be traced back to
its source, and every file carries it in YAML frontmatter regardless of mode:

```markdown
---
title: Is Kimi K3 Really Fable Class
date: 20260721
video_id: lmQqiWQF_8I
url: https://www.youtube.com/watch?v=lmQqiWQF_8I
---

# Is Kimi K3 Really Fable Class

Link to any moment: `https://www.youtube.com/watch?v=lmQqiWQF_8I&t=<seconds>s`

[00:00:00] Today on the AI Daily Brief, did we
[00:00:02] actually just get a fable level open
```

With `--chunk 30`, one paragraph per 30 seconds instead of one line per caption
line. With `--no-timestamps`, the same file minus the `[HH:MM:SS]` prefixes and
the deep-link hint — the frontmatter is unchanged.

To deep-link a quote, convert its `[HH:MM:SS]` to seconds and append
`&t=<seconds>s` to the `url` from the frontmatter — no lookup or web search
needed.

## How it works

- A single-video URL is passed to `yt-dlp` with `--no-playlist` and no date
  filters; everything after the download is the same as for a channel.
- Channels list newest-first, so the script uses `--break-match-filters` on the
  start date to stop walking the catalog once it passes below the range —
  it does not scan all videos.
- `--sub-langs en` (not `en.*`) avoids downloading both `en` and `en-orig`,
  which are duplicates on most channels.
- `--sub-format ttml` is what keeps the output clean. YouTube serves auto-captions
  in several formats; the default `vtt`/`srt` ones are a rolling two-line window
  where each cue repeats the previous line above the new one (interleaved with
  10 ms "hold" cues), so every phrase lands in the file about twice. `ttml` has
  one entry per phrase with no repetition, and `--convert-subs srt` turns it into
  a plain SRT. Requesting the right format beats deduplicating afterward — a
  transcript is allowed to contain genuinely repeated lines.
- That ttml → srt step runs inside `yt-dlp` itself, in Python. `ffmpeg` is only
  called when converting to some other target format, and `--skip-download`
  means no media is fetched, so the skill has no `ffmpeg` dependency. Keep the
  target as `srt` to keep it that way.
- The ttml → srt conversion wraps each line in `<font …>` styling tags; both
  output paths strip them.
- `scripts/srt_to_md.awk` does the `.md` formatting: it drops index and timestamp
  lines and re-tags each caption line with its start time as `[HH:MM:SS]`.

## Notes

- `yt-dlp` exits non-zero when `--break-match-filters` or `--max-downloads`
  trips; the script treats those as normal completion.
- In a channel run, a video with no English auto-captions is silently skipped.
  For a single video the script says no transcript was saved and exits 1.
- If YouTube throttles the caption downloads (HTTP 429), the script says so and
  exits 1 instead of reporting "No transcripts matched that range". Any
  transcripts that did come through are still converted and listed, with a
  warning that the list is incomplete. Tell the user it's a rate limit and to
  retry later; don't loop on retries, which prolongs the throttling.
- The script takes a snapshot of the directory before fetching, and only files
  that appear afterward are converted or cleaned up. Anything already present is
  counted, reported, and left untouched, whatever it's named — so running twice
  in the same directory can't mangle or delete the first run's output.
- This skill is YouTube-only by design. `--sub-format ttml` relies on YouTube
  offering that format, which it does for every video and language; other sites
  may not, in which case the fetch would find no matching subtitle format.
