#!/bin/sh
# Set GPU devfreq polling_interval to 10ms for 120Hz responsiveness
if [ -w /sys/class/devfreq/3d00000.gpu/polling_interval ]; then
    echo 10 > /sys/class/devfreq/3d00000.gpu/polling_interval
fi

# Tune schedutil rate limits if present
for d in /sys/devices/system/cpu/cpufreq/policy*/schedutil; do
    [ -d "$d" ] || continue
    [ -w "$d/rate_limit_us" ] && echo 500 > "$d/rate_limit_us"
    [ -w "$d/up_rate_limit_us" ] && echo 500 > "$d/up_rate_limit_us"
    [ -w "$d/down_rate_limit_us" ] && echo 10000 > "$d/down_rate_limit_us"
done
exit 0
