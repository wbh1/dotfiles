#!/bin/bash
# ABOUTME: Prints waybar JSON showing a stop icon while a screen recording is running.
# ABOUTME: Refreshed by capture-screenrecording through the waybar custom module signal.

if pgrep -f "^gpu-screen-recorder" >/dev/null; then
  echo '{"text": "󰻂", "tooltip": "Stop recording", "class": "active"}'
else
  echo '{"text": ""}'
fi
