#!/bin/sh
# Fast, non-blocking recovery for Qualcomm SLPI, iio-sensor-proxy, and KWin auto-rotate.

check_accel() {
    has=$(gdbus call --system --dest net.hadess.SensorProxy \
        --object-path /net/hadess/SensorProxy \
        --method org.freedesktop.DBus.Properties.Get \
        net.hadess.SensorProxy HasAccelerometer 2>/dev/null)
    case "$has" in
        *true*) return 0 ;;
    esac
    return 1
}

# Wait briefly (3s) in case SLPI is already up.
i=0
while [ "$i" -lt 3 ]; do
    if check_accel; then
        break
    fi
    sleep 1
    i=$((i + 1))
done

# If accelerometer is still missing, reset SLPI (remoteproc0) immediately (~10s total).
if ! check_accel; then
    if [ -w /sys/class/remoteproc/remoteproc0/state ]; then
        echo stop > /sys/class/remoteproc/remoteproc0/state 2>/dev/null || true
        sleep 1
        echo start > /sys/class/remoteproc/remoteproc0/state 2>/dev/null || true
        sleep 4
    fi
    systemctl restart hexagonrpcd-sdsp
    sleep 3
fi

systemctl restart iio-sensor-proxy
sleep 2

if [ -S /run/user/10000/bus ]; then
    runuser -u laxzo -- env XDG_RUNTIME_DIR=/run/user/10000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/10000/bus \
        systemctl --user start fix-kwin-autorotate.service 2>/dev/null || true
fi
