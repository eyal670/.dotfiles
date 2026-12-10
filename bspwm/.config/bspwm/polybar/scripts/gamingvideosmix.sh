#!/bin/bash

STATE="$HOME/.cache/youtube-channels/gamingvideosmix-subs-count"
MUTE="/tmp/gamingvideosmix-subs-muted"
URL="https://www.youtube.com/@gamingvideosmix/about"

mkdir -p "$(dirname "$STATE")"

# Get subscriber count
COUNT=$(curl -Ls -A "Mozilla/5.0" "$URL" |
  grep -oE '[0-9,.]+[KMB]? subscribers' | head -1)

COUNT=${COUNT% subscribers}

# Check if count was retrieved
if [[ -z "$COUNT" ]]; then
  echo "󰗃 N/A"
  exit 1
fi

# Read previous count
OLD_COUNT=$(cat "$STATE" 2>/dev/null)

# Play sound if count changed and not muted
if [[ -n "$OLD_COUNT" && "$COUNT" != "$OLD_COUNT" && ! -f "$MUTE" ]]; then
  canberra-gtk-play -i message >/dev/null 2>&1 &
fi

# Save new count
echo "$COUNT" >"$STATE"

# Display count with mute status
if [[ -f "$MUTE" ]]; then
  echo "%{F#2E3440}%{T4}󰗃 %{T-}%{F-}$COUNT"
else
  echo "%{F#FFFFFF}%{T4}󰗃 %{T-}$COUNT%{F-}"
fi
