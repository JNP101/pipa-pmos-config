#!/bin/sh
# Sync PM8150B input current limit (ICL) to USB-PD negotiated current (up to 3.0A)
# Falls back to safe limits for non-PD USB sources (DCP/CDP: 2.5A, SDP: 0.5A)
CHG="/sys/class/power_supply/pm8150b-charger"
[ -w "$CHG/current_max" ] || exit 0
[ "$(cat "$CHG/online" 2>/dev/null)" = "1" ] || exit 0

TARGET=0
for pd in /sys/class/power_supply/tcpm-source-psy-*; do
    [ -d "$pd" ] || continue
    on=$(cat "$pd/online" 2>/dev/null || echo 0)
    if [ "$on" = "1" ] || [ "$on" = "2" ]; then
        c=$(cat "$pd/current_max" 2>/dev/null || echo 0)
        case "$c" in ""|*[!0-9]*) c=0;; esac
        if [ "$c" -gt 0 ]; then
            [ "$c" -gt 3000000 ] && c=3000000
            TARGET="$c"
            break
        fi
    fi
done

if [ "$TARGET" -eq 0 ]; then
    utype=$(cat "$CHG/usb_type" 2>/dev/null || echo "")
    case "$utype" in
        *"[DCP]"*|*"[CDP]"*) TARGET=2500000 ;;
        *"[SDP]"*)           TARGET=500000 ;;
        *)                   TARGET=2000000 ;;
    esac
fi

[ "$TARGET" -gt 0 ] && echo "$TARGET" > "$CHG/current_max" 2>/dev/null || true
