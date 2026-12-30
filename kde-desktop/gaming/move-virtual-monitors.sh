#!/usr/bin/env bash
set -u

# Launch Option: /home/henry/Documents/Repositories/server_scripts/kde_desktop/gaming/move-virtual-monitors.sh %command%
# https://gitlab.gnome.org/GNOME/mutter/-/blob/main/doc/man/gdctl.rst

if gdctl show | grep -q 'AW3423DWF' && gdctl show | grep -q 'Q27G2WG4'; then
    echo "Both monitors are connected"
else
    echo "Expected monitors not detected. Exiting."
    exit 1
fi

DP2_MODE="3440x1440@164.900"
HDMI1_MODE="2560x1440@143.912"

# Move monitors diagonally while preserving refresh rates.
if ! gdctl set \
    --logical-monitor --primary --monitor DP-2 --mode "$DP2_MODE" --x 2560 --y 0 \
    --logical-monitor --monitor HDMI-1 --mode "$HDMI1_MODE" --x 0 --y 1415; then
    notify-send -a "Monitor Move" -i dialog-error -t 6000 "Monitor Move" "Failed to apply FPS mode layout."
    exit 1
fi

notify-send -a "Monitor Move" -i video-display-symbolic -t 4000 "Monitor Move" "Moved monitors to FPS mode."

"$@"
exit_code=$?

# On game close, move monitors back (also keeping --mode).
gdctl set \
    --logical-monitor --monitor HDMI-1 --mode "$HDMI1_MODE" --x 0 --y 0 \
    --logical-monitor --primary --monitor DP-2 --mode "$DP2_MODE" --x 2560 --y 0

notify-send -a "Monitor Move" -i video-display-symbolic -t 4000 "Monitor Move" "Monitors returned to original position."

exit $exit_code
