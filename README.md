# pipa-pmos-config

postmarketOS hardware, driver, systemd, and desktop integration configs for **Xiaomi Pad 6 (`xiaomi-pipa`)** running **Velocity OS** (`JNP101/velocity-desktop`, branch `pipa-tablet`).

## Contents

### Hardware / Kernel / Driver
- `etc/modprobe.d/blacklist-bq25980.conf` — Blacklist dummy `bq25980_charger` so battery reports real `qcom-battery` percentage.
- `etc/udev/rules.d/71-pipa-input-seat.rules` — Tag virtual input devices (`NVTCapacitiveTouchScreen`, `NVTCapacitivePen`) with `seat0` for `wlroots`/`libinput`.

### System Services & Power
- `etc/systemd/logind.conf.d/10-pipa-powerkey.conf` — `HandlePowerKey=suspend`, `HandlePowerKeyLongPress=poweroff`.
- `etc/systemd/system/battery-charge-limit.service` + `usr/local/sbin/battery-charge-limit.sh` — 80% charge limit (resumes at 75%).
- `etc/systemd/system/tune-pipa-perf.service` + `usr/local/sbin/tune-pipa-perf.sh` — Adreno 650 10ms polling & schedutil tuning for 120Hz responsiveness.
- `etc/systemd/system/fix-sensor-{boot,resume}.service` + `usr/local/sbin/fix-sensor-recover.sh` — Recover Qualcomm SLPI / `iio-sensor-proxy` after boot/resume.
- `etc/greetd/config.toml` — `greetd` session config launching `/opt/velocityos/bin/velocityos-session` (change `user` as needed).

### User / Desktop / Gaming
- `home/config/velocityos/displays.conf` — `DSI-1 1800x2880@120 scale=2 transform=rotate-270`.
- `home/config/gtk/settings.ini` — `MacTahoe-Dark`, `SF Pro Display 11`, left traffic-light layout (`close,minimize,maximize:`).
- `home/config/gtk/velocity-tahoe.css` — 24px Tahoe window corner radius & glossy rim snippet for `MacTahoe-Dark`.
- `home/local/bin/heroic-arm64-wrapper` — ARM64EC Proton wrapper for Heroic Games Launcher via `fex-ubuntu` distrobox.

## Usage

```sh
git clone https://github.com/JNP101/pipa-pmos-config.git
cd pipa-pmos-config
./install.sh
```

> **Note:** No passwords, API keys, tokens, or Tailscale keys are stored in this repository.
> Pair this with the Velocity OS desktop fork at [JNP101/velocity-desktop](https://github.com/JNP101/velocity-desktop) (branch `pipa-tablet`).
