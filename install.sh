#!/bin/sh
set -eu

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET_USER="${SUDO_USER:-$(id -un)}"
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"

echo "==> Installing system hardware & systemd configs (requires sudo)"
sudo install -Dm644 "$REPO_DIR/etc/modprobe.d/blacklist-bq25980.conf" /etc/modprobe.d/blacklist-bq25980.conf
sudo install -Dm644 "$REPO_DIR/etc/udev/rules.d/71-pipa-input-seat.rules" /etc/udev/rules.d/71-pipa-input-seat.rules
sudo install -Dm644 "$REPO_DIR/etc/udev/rules.d/72-pipa-backlight.rules" /etc/udev/rules.d/72-pipa-backlight.rules
sudo install -Dm644 "$REPO_DIR/etc/udev/rules.d/90-pipa-pd-current.rules" /etc/udev/rules.d/90-pipa-pd-current.rules
sudo install -Dm644 "$REPO_DIR/etc/default/pipa-fastcharge" /etc/default/pipa-fastcharge
sudo install -Dm755 "$REPO_DIR/usr/lib/systemd/system-sleep/99-velocity-wake" /usr/lib/systemd/system-sleep/99-velocity-wake
sudo install -Dm644 "$REPO_DIR/etc/systemd/logind.conf.d/10-pipa-powerkey.conf" /etc/systemd/logind.conf.d/10-pipa-powerkey.conf
sudo install -Dm644 "$REPO_DIR/etc/greetd/config.toml" /etc/greetd/config.toml

sudo install -Dm755 "$REPO_DIR/usr/local/sbin/battery-charge-limit.sh" /usr/local/sbin/battery-charge-limit.sh
sudo install -Dm755 "$REPO_DIR/usr/local/sbin/pipa-pd-sync.sh" /usr/local/sbin/pipa-pd-sync.sh
sudo install -Dm755 "$REPO_DIR/usr/local/sbin/pipa-mipps-auth" /usr/local/sbin/pipa-mipps-auth
sudo install -Dm755 "$REPO_DIR/usr/local/sbin/pipa-cp-ctrl" /usr/local/sbin/pipa-cp-ctrl
sudo install -Dm755 "$REPO_DIR/usr/local/sbin/pipa-fastcharge-run.sh" /usr/local/sbin/pipa-fastcharge-run.sh
sudo install -Dm755 "$REPO_DIR/usr/local/sbin/tune-pipa-perf.sh" /usr/local/sbin/tune-pipa-perf.sh
sudo install -Dm755 "$REPO_DIR/usr/local/sbin/fix-sensor-recover.sh" /usr/local/sbin/fix-sensor-recover.sh

sudo install -Dm644 "$REPO_DIR/etc/systemd/system/battery-charge-limit.service" /etc/systemd/system/battery-charge-limit.service
sudo install -Dm644 "$REPO_DIR/etc/systemd/system/pipa-fastcharge.service" /etc/systemd/system/pipa-fastcharge.service
sudo install -Dm644 "$REPO_DIR/etc/systemd/system/tune-pipa-perf.service" /etc/systemd/system/tune-pipa-perf.service
sudo install -Dm644 "$REPO_DIR/etc/systemd/system/fix-sensor-boot.service" /etc/systemd/system/fix-sensor-boot.service
sudo install -Dm644 "$REPO_DIR/etc/systemd/system/fix-sensor-resume.service" /etc/systemd/system/fix-sensor-resume.service

echo "==> Installing user configs for $TARGET_USER ($TARGET_HOME)"
mkdir -p "$TARGET_HOME/.config/velocityos" "$TARGET_HOME/.config/gtk-3.0" "$TARGET_HOME/.config/gtk-4.0" "$TARGET_HOME/.local/bin"
install -m644 "$REPO_DIR/home/config/velocityos/displays.conf" "$TARGET_HOME/.config/velocityos/displays.conf"
install -m644 "$REPO_DIR/home/config/gtk/settings.ini" "$TARGET_HOME/.config/gtk-3.0/settings.ini"
install -m644 "$REPO_DIR/home/config/gtk/settings.ini" "$TARGET_HOME/.config/gtk-4.0/settings.ini"
install -m755 "$REPO_DIR/home/local/bin/heroic-arm64-wrapper" "$TARGET_HOME/.local/bin/heroic-arm64-wrapper"

echo "==> Reloading udev & systemd units"
sudo udevadm control --reload-rules
sudo udevadm trigger --subsystem-match=input
sudo systemctl daemon-reload
sudo systemctl enable --now battery-charge-limit.service pipa-fastcharge.service tune-pipa-perf.service
sudo systemctl enable fix-sensor-boot.service fix-sensor-resume.service

if command -v flatpak >/dev/null 2>&1; then
    flatpak override --user --env=GTK_MODULES= || true
fi

echo "==> Done! Note: review /etc/greetd/config.toml user field before rebooting."
echo "    Optional: append home/config/gtk/velocity-tahoe.css to ~/.themes/MacTahoe-Dark/gtk-{3,4}.0/gtk.css"
