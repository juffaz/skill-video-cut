# skill-video-cut

A Claude Code skill (packaged as a plugin) that downloads a video from a URL
(YouTube, VK, Yandex.Video, etc. via `yt-dlp`) and cuts a time range with `ffmpeg`.

It fetches **only the requested time range** using `yt-dlp --download-sections`, so a
30-second clip from a 3-hour video downloads a few megabytes instead of the whole file.

## Cross-platform

Works on **macOS, Linux, and Windows** — both `yt-dlp` and `ffmpeg` run on all three.
The skill's shell snippets are POSIX (bash/zsh), which covers macOS, Linux, and Windows
via Git Bash or WSL. In native Windows PowerShell/cmd the syntax is adapted automatically
(`~` → `$HOME`/`$env:USERPROFILE`, no `\` line continuations).

## Requirements

- [`yt-dlp`](https://github.com/yt-dlp/yt-dlp)
- [`ffmpeg`](https://ffmpeg.org/)

Install them per OS:

| OS | Command |
|----|---------|
| macOS | `brew install yt-dlp ffmpeg` |
| Linux (Arch/Manjaro) | `sudo pacman -S yt-dlp ffmpeg` |
| Linux (Debian/Ubuntu) | `sudo apt install yt-dlp ffmpeg` |
| Windows | `winget install yt-dlp.yt-dlp ffmpeg` (or `scoop install yt-dlp ffmpeg`) |
| Any OS (Python) | `pipx install yt-dlp` — install ffmpeg separately |

## Install

Add this repo as a plugin marketplace and install:

```
/plugin marketplace add juffaz/skill-video-cut
/plugin install video-cut@video-cut-marketplace
```

## Usage

```
/video-cut <url> <start> <end>
```

`start`/`end` accept `HH:MM:SS` or seconds. Example:

```
/video-cut https://www.youtube.com/watch?v=XYZ 00:41:40 00:42:30
```

The clip is written to `~/Videos/<id>_cut.mp4` (`~/Videos` is created if missing).

## License

MIT
