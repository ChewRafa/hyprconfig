#!/usr/bin/sh
# Waybar weather module.
#
# Set WTTR_LOCATION to your city, using + for spaces, for example:
#   export WTTR_LOCATION="New+York"
# The default is London so the repository does not expose the author's location.
location="${WTTR_LOCATION:-London}"

req=$(curl -s "wttr.in/${location}?format=%t|%l+(%c%f)+%h,+%C")
bar=$(printf '%s' "$req" | awk -F "|" '{print $1}')
tooltip=$(printf '%s' "$req" | awk -F "|" '{print $2}')

if command -v jq >/dev/null 2>&1; then
    jq -n --arg text "$bar" --arg tooltip "$tooltip" '{text: $text, tooltip: $tooltip}'
else
    printf '{"text":"%s", "tooltip":"%s"}\n' "$bar" "$tooltip"
fi
