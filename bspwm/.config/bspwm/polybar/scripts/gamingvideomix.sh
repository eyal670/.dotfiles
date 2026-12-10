#!/bin/bash

STATE="$HOME/.cache/youtube-channels/gamingvideomix-subs-count"
URL="https://www.youtube.com/@gamingvideosmix/about"

# Create cache directory
mkdir -p "$(dirname "$STATE")"

# Get subscriber count
COUNT=$(curl -Ls -A "Mozilla/5.0" "$URL" |
  grep -oE '[0-9,.]+[KMB]? subscribers' | head -1)

COUNT=${COUNT% subscribers}

# Check if count was retrieved
if [[ -z "$COUNT" ]]; then
  echo "N/A"
  exit 1
fi

# Read previous count
OLD_COUNT=$(cat "$STATE" 2>/dev/null)

# Play sound if subscriber count changed
if [[ -n "$OLD_COUNT" && "$COUNT" != "$OLD_COUNT" ]]; then
  canberra-gtk-play -i message >/dev/null 2>&1 &
fi

# Save new count
echo "$COUNT" >"$STATE"

# Display in Polybar
echo "$COUNT"
