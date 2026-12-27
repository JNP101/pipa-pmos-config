# pipa-pmos-config

postmarketOS hardware, driver, systemd, and desktop integration configs for **Xiaomi Pad 6 (`xiaomi-pipa`)** running **Velocity OS** (`JNP101/velocity-desktop`, branch `pipa-tablet`).

## Contents

### Hardware / Kernel / Driver
- `kernel/linux-7.2.4-pipa-fc/` — Custom mainline `linux-7.2.4` fast-charging patches (apply on top of `linux-xiaomi-pipa`, skipping `0017-arm64-dts-qcom-pipa-restrict-charging-to-5-V.patch`):
  - `0001-tcpm-xiaomi-uvdm-sysfs.patch` — Raw Xiaomi vendor UVDM (`SVID 0x2717`) RX capture + `xiaomi_pd/{info,uvdm_tx,get_source_cap}` sysfs on `tcpm`.
  - `0002-pm8150b-fcc-control.patch` — R/W `CONSTANT_CHARGE_CURRENT_MAX` (`0x1061`, 50mA/LSB) in `qcom_pm8150b_charger` initialized from DT (`3.5A`).
  - `0003-power-supply-pipa-sc8551.patch` — Built-in safety-first `SC8551A` 2:1 switched-capacitor charge pump driver (`southchip,sc8551` @ `i2c-16 0x66`, strictly 2:1 mode, hardware 5s WDT, `BUS_OCP 4.75A`, `BAT_OVP 4.625V`, `BUS_OVP 11.5V`, fault IRQ auto-disable, live ADC telemetry).
  - `0004-dts-pipa-pps-sc8551-fcc.patch` — Disable unused `fsa4480` (fixes `typec@1500` deferred probe), advertise `5V/3A`, `9V/3A`, `PPS 3.3–11V/5A`, set `3.5A` FCC, bind `southchip,sc8551`.
- `etc/modprobe.d/blacklist-bq25980.conf` — Blacklist dummy `bq25980_charger` so battery reports real `qcom-battery` percentage.
- `etc/udev/rules.d/71-pipa-input-seat.rules` — Tag virtual input devices (`NVTCapacitiveTouchScreen`, `NVTCapacitivePen`) with `seat0` for `wlroots`/`libinput`.
- `etc/udev/rules.d/72-pipa-backlight.rules` — Allow unprivileged backlight control.
- `etc/udev/rules.d/90-pipa-pd-current.rules` — Auto-sync PM8150B ICL and start/stop `pipa-fastcharge.service` on USB-C plug/unplug.

### Fast Charging (MiPPS + Standard USB-PD PPS + SC8551A 2:1)
- `usr/local/sbin/pipa-mipps-auth` — Xiaomi `0x2717` UVDM handshake daemon to unlock hidden PPS APDOs on genuine Xiaomi adapters (tested with Xiaomi 90W -> unlocks `3.6–11V / 6.1A`). Non-Xiaomi standard PPS chargers pass straight through.
- `usr/local/sbin/pipa-cp-ctrl` — Closed-loop PPS + `SC8551A` 2:1 controller with <1s hardware WDT kicking, 4s PPS RDO keepalive, anti-windup, CC/CV taper (`4.45V`), thermal throttling (`Tbat ≥ 42°C` / `Tdie ≥ 76°C`), hard cutoffs (`Tbat ≥ 45°C` / `Tdie ≥ 85°C` / `STOP_PCT`), and automatic PM8150B handoff.
- `usr/local/sbin/pipa-fastcharge-run.sh` + `etc/systemd/system/pipa-fastcharge.service` + `etc/default/pipa-fastcharge` — End-to-end plug-in orchestrator and user-tunable config (`MAX_IBUS_MA`, `MAX_IBAT_MA`, `VBAT_CV_MV`, `STOP_PCT`).
- `usr/local/sbin/pipa-pd-sync.sh` — Syncs PM8150B ICL up to `3.0A` for non-PPS fixed PD fallback (~14–15W).

**Measured on hardware (Xiaomi Pad 6 + Xiaomi 90W charger):**
- Before (stock mainline): `7.7W` (`3.88V × 1.99A`)
- Fixed PD 9V fallback (no PPS): `~14–15W` (`4.05V × 3.47A`)
- Unlocked MiPPS + `SC8551A` 2:1: **`38–41W` USB-C input (`41.7W` peak) / `32–37W` net into battery (`~7.5A`)** at `Tbat ~32–34°C`, `Tdie ~55–59°C`, zero faults.

### System Services & Power
- `etc/systemd/logind.conf.d/10-pipa-powerkey.conf` — `HandlePowerKey=ignore` (handled by `velocity-compositor`).
- `etc/systemd/system/battery-charge-limit.service` + `usr/local/sbin/battery-charge-limit.sh` — 80% charge limit (resumes at 75%), coordinated with `SC8551A` so it never conflicts with the charge pump.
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
