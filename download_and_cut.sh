#!/bin/bash
# Script to download and cut video from Yandex
# Since yt-dlp Yandex extractor is broken, we have alternatives

VIDEO_URL="https://yandex.kz/video/preview/14265192997973211429"
START_TIME="00:30:00"
END_TIME="00:30:38"
OUTPUT_FILE="cut_video.mp4"

echo "=== Video Cut Tool ==="
echo "URL: $VIDEO_URL"
echo "Cut from: $START_TIME to $END_TIME"
echo ""

# Method 1: Try yt-dlp with generic extractor
echo "Method 1: Attempting yt-dlp generic download..."
yt-dlp -f "best" -o "downloaded_video.%(ext)s" --no-playlist "$VIDEO_URL" 2>&1
if [ $? -eq 0 ]; then
    INPUT_FILE=$(ls -t downloaded_video.* 2>/dev/null | head -1)
    if [ -n "$INPUT_FILE" ]; then
        echo "Download successful: $INPUT_FILE"
        echo "Cutting video..."
        ffmpeg -ss "$START_TIME" -to "$END_TIME" -i "$INPUT_FILE" -c copy "$OUTPUT_FILE" -y
        if [ $? -eq 0 ]; then
            echo "✓ Success! Output file: $OUTPUT_FILE"
            rm -f downloaded_video.*
            exit 0
        fi
    fi
fi

# Method 2: Try with different user agent
echo ""
echo "Method 2: Trying with different user agent..."
yt-dlp -f "best" -o "downloaded_video.%(ext)s" --user-agent "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36" "$VIDEO_URL" 2>&1
if [ $? -eq 0 ]; then
    INPUT_FILE=$(ls -t downloaded_video.* 2>/dev/null | head -1)
    if [ -n "$INPUT_FILE" ]; then
        echo "Download successful: $INPUT_FILE"
        echo "Cutting video..."
        ffmpeg -ss "$START_TIME" -to "$END_TIME" -i "$INPUT_FILE" -c copy "$OUTPUT_FILE" -y
        if [ $? -eq 0 ]; then
            echo "✓ Success! Output file: $OUTPUT_FILE"
            rm -f downloaded_video.*
            exit 0
        fi
    fi
fi

echo ""
echo "✗ Automatic download failed."
echo ""
echo "Manual alternatives:"
echo "1. Download the video manually from the browser:"
echo "   - Open the video in your browser"
echo "   - Use browser dev tools (F12) → Network tab"
echo "   - Filter by 'media' and find the video stream URL"
echo "   - Use that URL with this script"
echo ""
echo "2. If you have a local file, run:"
echo "   ffmpeg -ss 00:30:00 -to 00:30:38 -i your_video.mp4 -c copy output.mp4"
echo ""
echo "3. Try using youtube-dl instead (older version might work):"
echo "   youtube-dl \"$VIDEO_URL\""
