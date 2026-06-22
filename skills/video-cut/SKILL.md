---
name: video-cut
description: Download a video from a URL (YouTube, Yandex.Video, etc. via yt-dlp) and cut a time range with ffmpeg. Use when the user provides a video URL and start/end timestamps and asks to extract/cut/trim a fragment.
---

# video-cut

Extracts a time-range fragment from an online video.

## Arguments

The user provides: `<url> <start> <end>` where `start`/`end` are `HH:MM:SS` or seconds.

Example: `/video-cut https://youtu.be/XYZ 00:30:00 00:30:38`

## Steps

1. Verify `yt-dlp` and `ffmpeg` are installed:
   ```bash
   command -v yt-dlp && command -v ffmpeg
   ```
   (On Windows PowerShell use `Get-Command yt-dlp, ffmpeg`.)
   If something is missing, install per OS:
   - **macOS:** `brew install yt-dlp ffmpeg`
   - **Linux:** `sudo pacman -S yt-dlp ffmpeg` (Arch/Manjaro), `sudo apt install yt-dlp ffmpeg` (Debian/Ubuntu)
   - **Windows:** `winget install yt-dlp.yt-dlp ffmpeg` (or `scoop install yt-dlp ffmpeg`)
   - **Any OS (Python):** `pipx install yt-dlp` — ffmpeg still needed separately.

2. **Fetch only the requested range — never download the whole file.** Use yt-dlp's
   `--download-sections`, which fetches just the requested time range (HTTP range / HLS
   segment selection) instead of the full asset. This turns a multi-gigabyte download into
   a few megabytes. Always try this first.

   Pick a writable output directory and create it first (don't assume `~/Videos` exists —
   on macOS the default media folder is `~/Movies`):
   ```bash
   mkdir -p ~/Videos && cd ~/Videos && yt-dlp \
     --download-sections "*<START>-<END>" \
     -f 'bv*+ba/b' --merge-output-format mp4 \
     -o '%(id)s_cut.%(ext)s' "<URL>"
   ```
   - `<START>`/`<END>` accept `HH:MM:SS` or seconds, e.g. `*00:41:40-00:42:30`.
   - yt-dlp clips on keyframe boundaries, so the output may start a second or two early.
     If the cut must be frame-accurate, add `--force-keyframes-at-cuts` (re-encodes the
     boundary segments), or fall back to step 3 for a precise ffmpeg pass.
   - Capture the output filename from `[download] Destination:` / `[Merger] Merging formats into`.
   - If `--download-sections` succeeds you are **done** — skip step 3.

3. **Fallback only if step 2 fails** (extractor doesn't support range requests, or you need
   a frame-accurate cut from a fuller download). Two options:

   a. Stream the source URL into ffmpeg and let it seek over HTTP — still no full download:
   ```bash
   ffmpeg -y -ss <START> -to <END> -i "$(yt-dlp -f 'bv*+ba/b' -g '<URL>' | head -1)" \
     -c:v libx264 -c:a aac '<ID>_cut.mp4'
   ```
   (If yt-dlp returns separate video+audio URLs, prefer step 2 or download then cut.)

   b. Download the full file, then cut locally (last resort — wasteful):
   ```bash
   yt-dlp -f 'bv*+ba/b' --merge-output-format mp4 -o '%(id)s.%(ext)s' "<URL>"
   ffmpeg -y -ss <START> -to <END> -i <INPUT> -c copy <INPUT_BASENAME>_cut.mp4
   # re-encode instead of -c copy if a frame-accurate start is needed:
   ffmpeg -y -ss <START> -to <END> -i <INPUT> -c:v libx264 -c:a aac <INPUT_BASENAME>_cut.mp4
   ```

4. Report the output path and duration to the user.

## Notes

- **Cross-platform.** Works on macOS, Linux, and Windows — `yt-dlp` and `ffmpeg` run on all
  three. The shell snippets here are POSIX (bash/zsh), which covers macOS, Linux, and Windows
  via Git Bash or WSL. In native Windows PowerShell/cmd, adapt the syntax: `~` doesn't expand
  (use `$HOME` / `$env:USERPROFILE`), and drop the `\` line continuations (put the command on
  one line or use PowerShell's backtick `` ` ``).
- Default to `--download-sections`; it's a ~100–400× reduction in bytes transferred for a
  short clip from a long video. Only fall through to a full download when range fetching
  genuinely isn't supported by the extractor.
- Yandex.Video preview URLs (`yandex.*/video/preview/...`) often redirect to an embedded
  source; yt-dlp may need `--referer` or may fail — in that case ask the user for the
  original source URL.
- Do not download content the user is not authorized to download.
