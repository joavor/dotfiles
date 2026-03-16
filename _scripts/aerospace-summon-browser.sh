#!/bin/bash

browser_name="Vivaldi"

# Get browser window string
window_str=$(aerospace list-windows --all | grep "$browser_name")

# Extrapolate ID from window string
window=${window_str%%|*}
window=$(echo "$window" | xargs)  # optional trim

focused_browser=$(aerospace list-windows --focused | grep "$browser_name")

if [[ -n "$focused_browser" ]]; then

    aerospace fullscreen off
    aerospace move-node-to-workspace --window-id "$window" "1"
    aerospace focus-back-and-forth

else

    # Get current workspace ID
    workspace=$(aerospace list-workspaces --focused)

    aerospace move-node-to-workspace --window-id "$window" "$workspace"
    aerospace focus --window-id "$window"
    aerospace fullscreen on

fi
