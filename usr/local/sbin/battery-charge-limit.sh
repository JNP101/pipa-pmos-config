#!/bin/sh
BAT_CAP="/sys/class/power_supply/qcom-battery/capacity"
CHG_EN="/sys/class/power_supply/pm8150b-charger/charging_enabled"
CHG_ON="/sys/class/power_supply/pm8150b-charger/online"
STOP_PCT=80
RESUME_PCT=75

while true; do
    if [ -r "$BAT_CAP" ] && [ -w "$CHG_EN" ] && [ -r "$CHG_ON" ]; then
        cap=$(cat "$BAT_CAP" 2>/dev/null)
        en=$(cat "$CHG_EN" 2>/dev/null)
        online=$(cat "$CHG_ON" 2>/dev/null)

        case "$cap" in ''|*[!0-9]*) cap="" ;; esac

        if [ "$online" = "0" ]; then
            [ "$en" != "1" ] && echo 1 > "$CHG_EN"
        elif [ -n "$cap" ]; then
            if [ "$cap" -ge "$STOP_PCT" ] && [ "$en" != "0" ]; then
                echo 0 > "$CHG_EN"
            elif [ "$cap" -le "$RESUME_PCT" ] && [ "$en" != "1" ]; then
                echo 1 > "$CHG_EN"
            fi
        fi
    fi
    sleep 30
done
