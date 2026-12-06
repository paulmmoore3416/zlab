#!/usr/bin/env bash
# provision.sh — turn the Ubuntu guest into the zlab mainframe host.
# Runs inside the VM as root (zlab up / zlab provision call it). Idempotent.
set -euo pipefail
REPO="${1:-/home/zlab/zlab}"
TK5_URL="${TK5_URL:-https://www.prince-webdesign.nl/images/downloads/mvs-tk5.zip}"
# SHA-256 of "MVS 3.8J TK5 Update 6" (2026-11-30). If upstream publishes a new
# build the check fails loudly; set TK5_SHA256=skip to accept it.
TK5_SHA256="${TK5_SHA256:-8c5e42f6083fb52c8c9b904a12fbc6a70398ced219134318e49157f327112968}"
TK5_HOME=/opt/mvs-tk5
export DEBIAN_FRONTEND=noninteractive NEEDRESTART_SUSPEND=1

step() { printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }

step "Packages: 3270 terminal, GnuCOBOL, Regina REXX, tools"
# Throwaway lab VM: skip dpkg's per-file fsync (10x faster package installs)
echo force-unsafe-io > /etc/dpkg/dpkg.cfg.d/zlab-unsafe-io
apt-get update -qq
apt-get install -y -qq c3270 gnucobol regina-rexx git netcat-openbsd jq xz-utils >/dev/null

if [[ ! -x $TK5_HOME/mvs ]]; then
  step "Downloading MVS 3.8J Turnkey 5 (~450 MB, one time)"
  mkdir -p /opt/dl
  [[ -f /opt/dl/mvs-tk5.zip ]] || curl -fL --progress-bar -o /opt/dl/mvs-tk5.zip.part "$TK5_URL"
  [[ -f /opt/dl/mvs-tk5.zip.part ]] && mv /opt/dl/mvs-tk5.zip.part /opt/dl/mvs-tk5.zip
  if [[ $TK5_SHA256 != skip ]]; then
    echo "$TK5_SHA256  /opt/dl/mvs-tk5.zip" | sha256sum -c - || {
      echo "TK5 checksum mismatch: upstream may have published a new build."
      echo "Re-run with TK5_SHA256=skip (zlab provision --any-tk5) to accept it."; exit 1; }
  fi
  step "Unpacking TK5 into $TK5_HOME"
  unzip -q -o /opt/dl/mvs-tk5.zip -d /opt
  chmod -R u+x $TK5_HOME
fi
chown -R zlab:zlab $TK5_HOME

step "Installing zlab tools (mvs-start, mvs-halt, mvscmd, zosmf, zscenario)"
install -m 755 "$REPO/tools/mvs-start" "$REPO/tools/mvs-halt" "$REPO/tools/mvscmd" "$REPO/tools/zlab-newvol" /usr/local/bin/
install -m 755 "$REPO/tools/zosmf.py" /usr/local/bin/zosmf
install -m 755 "$REPO/tools/zscenario" /usr/local/bin/zscenario

step "MVS as a service (IPL at boot, orderly shutdown at poweroff)"
cat > /etc/systemd/system/mvs.service <<'UNIT'
[Unit]
Description=MVS 3.8J TK5 on Hercules (panel: tmux attach -t mvs)
After=network-online.target

[Service]
Type=forking
User=zlab
Environment=TERM=xterm-256color
ExecStart=/usr/bin/tmux new-session -d -s mvs -x 160 -y 50 /usr/local/bin/mvs-start
ExecStop=/usr/local/bin/mvs-halt
TimeoutStopSec=300

[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable mvs >/dev/null 2>&1

if ! command -v node >/dev/null || [[ $(node -p 'process.versions.node.split(".")[0]') -lt 20 ]]; then
  step "Node.js 22 LTS (official build, checksum-verified) for the Zowe CLI"
  case $(uname -m) in x86_64) narch=x64 ;; aarch64) narch=arm64 ;; esac
  base=https://nodejs.org/dist/latest-v22.x
  file=$(curl -fsSL "$base/SHASUMS256.txt" | awk -v a="linux-$narch.tar.xz" '$2 ~ a"$" {print $2}')
  curl -fsSL -o "/tmp/$file" "$base/$file"
  (cd /tmp && curl -fsSL "$base/SHASUMS256.txt" | grep " $file\$" | sha256sum -c -)
  tar -C /usr/local --strip-components=1 -xJf "/tmp/$file" && rm -f "/tmp/$file"
  hash -r
  # native add-ons (keyring) are built per Node ABI: rebuild Zowe after a Node change
  command -v zowe >/dev/null && rm -f /usr/local/bin/zowe
fi
if ! command -v zowe >/dev/null || ! zowe --version >/dev/null 2>&1; then
  step "Zowe CLI (the same client you will use against IBM Z Xplore)"
  npm install -g --no-fund --no-audit @zowe/cli@zowe-v3-lts >/dev/null 2>&1 || echo "zowe install failed (optional)"
fi
# A Zowe team profile pointing at the local MVS (mvsMF speaks z/OSMF REST)
sudo -u zlab mkdir -p /home/zlab/.zowe
[[ -f /home/zlab/.zowe/zowe.config.json ]] || sudo -u zlab tee /home/zlab/.zowe/zowe.config.json >/dev/null <<'JSON'
{
  "$schema": "./zowe.schema.json",
  "profiles": {
    "zlab": {
      "type": "zosmf",
      "properties": { "host": "localhost", "port": 8080, "protocol": "http",
                      "user": "HERC01", "password": "CUL8TR", "rejectUnauthorized": false }
    }
  },
  "defaults": { "zosmf": "zlab" },
  "autoStore": true
}
JSON

cat > /etc/motd <<'MOTD'

  zlab — MVS 3.8J (TK5) on Hercules            https://github.com/paulmmoore3416/zlab
  ---------------------------------------------------------------------------
  MVS console (Hercules panel) ... tmux attach -t mvs      (detach: Ctrl-b d)
  Operator command ............... mvscmd 'D A,L'    mvscmd '$DA'
  Submit a job ................... zosmf job FILE.jcl [--all|--dd DDNAME]
  TSO / ISPF ..................... c3270 localhost:3270    HERC01 / CUL8TR
  Zowe CLI ....................... zowe zos-jobs list jobs --owner '*'
  Labs ........................... ~/zlab/labs

MOTD
step "Provisioning complete"
