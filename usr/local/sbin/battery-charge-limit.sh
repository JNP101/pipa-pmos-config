#!/bin/sh
BAT_CAP="/sys/class/power_supply/qcom-battery/capacity"
CHG_EN="/sys/class/power_supply/pm8150b-charger/charging_enabled"
CHG_ON="/sys/class/power_supply/pm8150b-charger/online"
SC_EN="/sys/bus/i2c/devices/16-0066/enable"
STOP_PCT=80
RESUME_PCT=75

while true; do
    if [ -r "$BAT_CAP" ] && [ -w "$CHG_EN" ] && [ -r "$CHG_ON" ]; then
        cap=$(cat "$BAT_CAP" 2>/dev/null)
        en=$(cat "$CHG_EN" 2>/dev/null)
        online=$(cat "$CHG_ON" 2>/dev/null)
        sc_en=$(cat "$SC_EN" 2>/dev/null || echo 0)

        case "$cap" in ''|*[!0-9]*) cap="" ;; esac

        if [ "$online" = "0" ]; then
            [ "$sc_en" = "1" ] && echo 0 > "$SC_EN" 2>/dev/null || true
            [ "$en" != "1" ] && echo 1 > "$CHG_EN"
        elif [ -n "$cap" ]; then
            if [ "$cap" -ge "$STOP_PCT" ]; then
                [ "$sc_en" = "1" ] && echo 0 > "$SC_EN" 2>/dev/null || true
                [ "$en" != "0" ] && echo 0 > "$CHG_EN"
            elif [ "$cap" -le "$RESUME_PCT" ] && [ "$en" != "1" ] && [ "$sc_en" != "1" ]; then
                echo 1 > "$CHG_EN"
            fi
        fi
    fi
    sleep 30
done
