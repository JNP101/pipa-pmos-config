#!/bin/sh
# Orchestrate Xiaomi 0x2717 UVDM PPS unlock + SC8551A 2:1 charge pump on plug-in
set -u
CHG="/sys/class/power_supply/pm8150b-charger"
[ "$(cat "$CHG/online" 2>/dev/null || echo 0)" = "1" ] || exit 0

# Wait up to 4s for USB-PD explicit contract to settle
TCPM=""
i=0
while [ "$i" -lt 20 ]; do
    [ "$(cat "$CHG/online" 2>/dev/null || echo 0)" = "1" ] || exit 0
    for p in /sys/class/power_supply/tcpm-source-psy-*; do
        [ -d "$p" ] || continue
        on=$(cat "$p/online" 2>/dev/null || echo 0)
        if [ "$on" = "1" ] || [ "$on" = "2" ]; then
            TCPM="$p"
            break
        fi
    done
    [ -n "$TCPM" ] && break
    sleep 0.2
    i=$((i + 1))
done

# Always sync PM8150B ICL first
/usr/local/sbin/pipa-pd-sync.sh || true
[ -n "$TCPM" ] || exit 0

# Unlock Xiaomi PPS if SVID 0x2717 is present (no-op / returns 0 if already unlocked or non-Xiaomi PPS)
/usr/local/sbin/pipa-mipps-auth || true

# Check if PPS is available (either Xiaomi-unlocked or standard USB-PD PPS)
utype=$(cat "$TCPM/usb_type" 2>/dev/null || echo "")
has_pps=0
case "$utype" in
    *"[PD_PPS]"*) has_pps=1 ;;
esac
if [ "$has_pps" -eq 0 ] && [ -r "$TCPM/xiaomi_pd/info" ]; then
    # Check if any source_cap is an APDO (top 2 bits == 0b11 -> 0xc..0xf)
    if grep -E '^src_caps=.*0x[cdef][0-9a-f]{7}' "$TCPM/xiaomi_pd/info" >/dev/null 2>&1; then
        has_pps=1
    fi
fi

[ "$has_pps" -eq 1 ] || exit 0

exec /usr/local/sbin/pipa-cp-ctrl
