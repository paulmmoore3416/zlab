#cloud-config
# zlab guest: Ubuntu 24.04 LTS. Kept minimal on purpose -- everything
# mainframe-specific is done by scripts/provision.sh, which `zlab up`
# runs over SSH so it is visible, re-runnable and easy to read.
hostname: zlab
users:
  - name: zlab
    gecos: zlab mainframe lab
    groups: [sudo]
    shell: /bin/bash
    sudo: ALL=(ALL) NOPASSWD:ALL
    lock_passwd: true
    ssh_authorized_keys:
      - __SSH_PUBKEY__
ssh_pwauth: false
package_update: true
packages: [curl, unzip, tmux, python3]
final_message: "zlab base OS ready after $UPTIME seconds"
