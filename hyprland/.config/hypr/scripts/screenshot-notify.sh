#!/usr/bin/env bash
# Sends a clickable SwayNC notification for a saved screenshot.
# Clicking the notification (or its Annotate button) opens the image in Satty.

set -euo pipefail

if [[ "${1:-}" != "--notify" ]]; then
    IMG="${1:-}"
    [[ -n "$IMG" && -f "$IMG" ]] || exit 0
    exec setsid -f "$0" --notify "$IMG" </dev/null >/dev/null 2>&1
fi

IMG="${2:-}"
[[ -n "$IMG" && -f "$IMG" ]] || exit 0

ACTION=$(notify-send "Screenshot saved" \
    "Saved to <i>${IMG##*/}</i> and copied to clipboard. Click to annotate in Satty." \
    -t 5000 \
    -i "$IMG" \
    -a "Hyprshot" \
    -A "default=Annotate" \
    -A "annotate=Annotate" 2>/dev/null || true)

if [[ "$ACTION" == "default" || "$ACTION" == "annotate" ]]; then
    exec satty \
        --filename "$IMG" \
        --output-filename "$IMG" \
        --copy-command "wl-copy"
fi
