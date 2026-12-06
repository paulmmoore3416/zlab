# Installing and running zlab

## Requirements

- x86-64 CPU with virtualization (Intel VT-x / AMD-V) enabled in firmware
- ~8 GB free RAM (the VM uses 6 GB by default: `ZLAB_MEM=4G` works), ~15 GB disk
- Internet for the first build: Ubuntu cloud image (~600 MB) and TK5 (~450 MB)
- `qemu-system-x86_64`, `qemu-img`, `xorriso`, `ssh`, `curl`, `python3`
- Optional: `x3270` for a graphical 3270 terminal. Without it, `zlab tso` uses
  `c3270` inside the VM, which works in any terminal.

`./zlab setup` installs the prerequisites on Arch, Debian/Ubuntu, Fedora/RHEL,
openSUSE and macOS (Homebrew) and checks KVM.

## Platforms

| Host | Status |
|---|---|
| Linux x86-64 + KVM | developed and tested (Arch Linux) |
| Other Linux distros | `zlab setup` handles the packages; same QEMU command line |
| Windows | use WSL2 with nested virtualization (`/dev/kvm` must exist in WSL), or run the Ubuntu VM in Hyper-V/VirtualBox and follow `scripts/provision.sh` by hand |
| macOS Intel | `-accel hvf` is selected automatically |
| macOS Apple Silicon | works under TCG emulation (slow). TK5 also ships an aarch64 Hercules, so an arm64 guest is possible but untested |

No KVM? zlab falls back to TCG (software emulation): it works, just slower.

## What `zlab up` does

1. Downloads the Ubuntu 24.04 cloud image and verifies its SHA-256.
2. Creates a copy-on-write disk (`$ZLAB_HOME/zlab.qcow2`) and a cloud-init seed
   with a new SSH key (`$ZLAB_HOME/id_ed25519`, used only for this VM).
3. Boots QEMU, headless, with ports forwarded to `127.0.0.1` only.
4. Copies the repo into the VM (`~/zlab`) and runs `scripts/provision.sh`:
   packages, TK5 download + **SHA-256 check**, tools, the `mvs` systemd
   service, the Zowe CLI and a Zowe profile.
5. IPLs MVS and waits for HTTPD/mvsMF to listen.

State lives in `${ZLAB_HOME:-~/.local/share/zlab}`. `zlab destroy` deletes the
VM disk; the downloads are kept.

## Configuration (environment variables)

| Variable | Default | |
|---|---|---|
| `ZLAB_HOME` | `~/.local/share/zlab` | VM state |
| `ZLAB_MEM` / `ZLAB_CPUS` / `ZLAB_DISK` | `6G` / `4` / `40G` | VM size |
| `ZLAB_SSH_PORT` `ZLAB_3270_PORT` `ZLAB_ZOSMF_PORT` `ZLAB_HERC_PORT` `ZLAB_FTP_PORT` `ZLAB_RDR_PORT` | 2222 3270 8080 8038 2121 3505 | host ports |
| `ZOSMF_USER` / `ZOSMF_PASS` | `HERC01` / `CUL8TR` | identity for `zlab job` etc. |
| `TK5_SHA256=skip` | | accept a newer TK5 build (`zlab provision`) |

## Troubleshooting

| Problem | Do this |
|---|---|
| `error: QEMU not installed` | `./zlab setup` |
| very slow, `-accel tcg` | enable VT-x/AMD-V in BIOS; add yourself to the `kvm` group |
| port already in use | set e.g. `ZLAB_ZOSMF_PORT=18080` |
| `TK5 checksum mismatch` | upstream published a new TK5; `TK5_SHA256=skip zlab provision` |
| `Cannot reach z/OSMF` | `zlab status`; if MVS is down, `zlab ipl`; watch with `zlab console` |
| MVS hangs at IPL | `zlab console`; look for a WTOR (`D R,L`) |
| want a clean MVS | `zlab destroy && zlab up` (re-provisions; TK5 is downloaded again) |
