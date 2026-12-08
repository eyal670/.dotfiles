#!/bin/bash

STATE=$(xinput list-props 12 | awk '/Device Enabled/ {print $NF}')

if [ "$STATE" = "1" ]; then
  xinput disable 12
else
  xinput enable 12
fi
