# skill-video-cut

A Claude Code skill (packaged as a plugin) that downloads a video from a URL
(YouTube, VK, Yandex.Video, etc. via `yt-dlp`) and cuts a time range with `ffmpeg`.

It fetches **only the requested time range** using `yt-dlp --download-sections`, so a
30-second clip from a 3-hour video downloads a few megabytes instead of the whole file.

## Requirements

- [`yt-dlp`](https://github.com/yt-dlp/yt-dlp)
- [`ffmpeg`](https://ffmpeg.org/)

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

The clip is written to `~/Videos/<id>_cut.mp4`.

## License

MIT
# skill-video-cut
