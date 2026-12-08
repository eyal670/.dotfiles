#!/bin/bash

STATE=$(xinput list-props 12 | awk '/Device Enabled/ {print $NF}')

if [ "$STATE" = "1" ]; then
  echo "󰟸"
else
  echo "%{F#ff0000}󰟸"
fi
