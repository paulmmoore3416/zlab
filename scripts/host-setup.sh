#!/usr/bin/env bash
# Install what the host needs to run the zlab VM: QEMU (with KVM), an ISO
# builder for the cloud-init seed, and curl/ssh. x3270 is optional: without it
# `zlab tso` opens c3270 inside the VM, which works in any terminal.
set -euo pipefail

need_kvm() {
  if [[ ! -e /dev/kvm ]]; then
    echo "!! /dev/kvm not found. Enable virtualization (VT-x / AMD-V) in your BIOS/UEFI,"
    echo "   or on WSL2 make sure nested virtualization is on. zlab will fall back to"
    echo "   software emulation (TCG), which works but is several times slower."
  elif [[ ! -w /dev/kvm ]]; then
    echo "!! /dev/kvm is not writable by $USER. Run: sudo usermod -aG kvm $USER  (then log out/in)"
  else
    echo "ok: KVM acceleration available"
  fi
}

if [[ $(uname -s) == Darwin ]]; then
  command -v brew >/dev/null || { echo "Install Homebrew first: https://brew.sh"; exit 1; }
  brew install qemu xorriso
  echo "note: on Apple Silicon the x86_64 guest runs under emulation (slow but usable)."
  exit 0
fi

. /etc/os-release
case " ${ID} ${ID_LIKE:-} " in
  *" arch "*)
    sudo pacman -S --needed --noconfirm qemu-base qemu-img libisoburn openssh curl ;;
  *" debian "*|*" ubuntu "*)
    sudo apt-get update
    sudo apt-get install -y qemu-system-x86 qemu-utils xorriso openssh-client curl x3270 || \
    sudo apt-get install -y qemu-system-x86 qemu-utils xorriso openssh-client curl ;;
  *" fedora "*|*" rhel "*)
    sudo dnf install -y qemu-kvm qemu-img xorriso openssh-clients curl x3270-x11 || \
    sudo dnf install -y qemu-kvm qemu-img xorriso openssh-clients curl ;;
  *" suse "*|*" opensuse "*)
    sudo zypper install -y qemu-x86 qemu-tools xorriso openssh curl ;;
  *) echo "Unknown distro '$ID'. Install: qemu-system-x86_64, qemu-img, xorriso, ssh, curl."; exit 1 ;;
esac
need_kvm
command -v x3270 >/dev/null && echo "ok: x3270 found (graphical 3270 terminal)" \
  || echo "info: x3270 not installed; 'zlab tso' will use c3270 inside the VM instead."
