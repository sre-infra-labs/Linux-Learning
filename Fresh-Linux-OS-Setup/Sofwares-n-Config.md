# Linux Software Installation

- Ubuntu - Cinnamon - 
- Fedora - Cinnamon - https://fedoraproject.org/spins/cinnamon

> [!CAUTION] Avoid lvm for os/root partition. Otherwise Hibernate won't work by default.

> [!NOTE] To fix missing Hibernate warning
[hibernate-missing-on-ubuntu.md](./hibernate-missing-on-ubuntu.md)

```bash
# Configure "Hibernate after suspend" delay by 1 hour
sudo mkdir -p /etc/systemd/sleep.conf.d
sudo tee /etc/systemd/sleep.conf.d/hibernate-delay.conf << 'EOF'
[Sleep]
HibernateDelaySec=1h
EOF
sudo systemctl daemon-reload

# Verify
systemd-analyze cat-config systemd/sleep.conf | grep -E "^[^#]"

# -----------------------------------------------------------------------------

# Apply optimal "Power Settings" in Cinnamon GNome settings
  # Turn off the screen when inactive for: 30 minutes (1800 seconds)
  gsettings set org.cinnamon.settings-daemon.plugins.power sleep-display-ac 1800

  # Suspend when inactive for: Never (0)
  gsettings set org.cinnamon.settings-daemon.plugins.power sleep-inactive-ac-timeout 0

  # When the power button is pressed: Hibernate
  gsettings set org.cinnamon.settings-daemon.plugins.power button-power 'hibernate'

  # Enable Hybrid Sleep: Off (false)
  gsettings set org.cinnamon.settings-daemon.plugins.power enable-hybrid-sleep false

  # Enable Hibernate after suspend: On (true)
  gsettings set org.cinnamon.settings-daemon.plugins.power enable-hibernate-after-suspend true

  # Power mode: Performance
  powerprofilesctl set performance

# Verify - Open "Power Management" from Menu
```

# How to attach network to KVM VM

```bash
# If kvm vm is supposed to be used from hypervisor only
  # attach inet1 (192.168.100.0/24) & NAT Adapter

# If kvm vm is supposed to be used from other LAN devices
  # attach inet1 (192.168.100.0/24) & Bridged Adapter

# For connectivity b/w Inet1 & Inet2 machines, add route on each for other subnet

# IMPORTANT: Default route should always be adapter with Internet access (NAT or Bridged)
```

# Enable EPEL Repos on RHEL 10 - https://docs.fedoraproject.org/en-US/epel/getting-started/

```bash
sudo subscription-manager repos --enable codeready-builder-for-rhel-10-$(arch)-rpms
sudo dnf install https://dl.fedoraproject.org/pub/epel/epel-release-latest-10.noarch.rpm

sudo dnf update -y
sudo dnf upgrade -y

```


# Upgrade from Ubuntu 24 to Ubuntu 26

```bash
sudo cp -a /etc/apt/sources.list /etc/apt/sources.list.before-26.04
sudo cp -a /etc/apt/sources.list.d /etc/apt/sources.list.d.before-26.04

test -f /run/reboot-required && echo "REBOOT REQUIRED" || echo "No reboot required"

sudo do-release-upgrade

nvidia-smi
systemctl status display-manager
sudo apt install cinnamon-desktop-environment

```

# Bootable USB Creator Tool - Balena Etcher (Github)

# Install OS with inet1/inet2 adapter
![inet1-configuration-rhel](inet1-configuration-rhel.png)

# Drivers
```
sudo apt update -y
sudo apt upgrade -y

# install a specific driver
sudo apt install nvidia-driver-580
or
# install recommended driver
sudo ubuntu-drivers install

# reboot
sudo shutdown -r

# verify
nvidia-smi

```


# Install helping utilities
```
sudo apt install tldr vim nano git -y
sudo dnf install tldr vim nano git -y

sudo apt install guake -y
sudo dnf install guake -y
```

# numlockx - Enable numlock at startup (before login screen)
```bash
sudo dnf install numlockx

sudo nano /etc/lightdm/lightdm.conf

[Seat:*]
greeter-setup-script=/usr/bin/numlockx on
```

# Install ansible

```bash
# Ubuntu control node

  #Install ansible
  sudo apt install ansible-core

  ansible --version

  # Install ansible-navigator in virtual environment
  cd ~
  python -m venv .venv
  source .venv/bin/activate

  pip install ansible-navigator
```

# Setup Ubuntu Host with Ansible User
```bash
sudo -i -u root

sudo apt update && sudo apt install -y qemu-guest-agent
sudo systemctl enable --now qemu-guest-agent


sudo adduser ansible
sudo addgroup sudo-nopw
echo '%sudo-nopw ALL=(ALL:ALL) NOPASSWD:ALL' | sudo tee /etc/sudoers.d/sudo-nopw > /dev/null
echo 'saanvi ALL=(ALL) NOPASSWD: /sbin/shutdown, /sbin/poweroff, /sbin/reboot' | sudo tee /etc/sudoers.d/shutdown > /dev/null
sudo usermod -aG sudo-nopw ansible

cat ~/.ssh/id_ed25519.pub | ssh username@remote_host "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"

```

# Setup RHEL Host with Ansible
```bash
sudo -i

sudo dnf install -y qemu-guest-agent
sudo systemctl enable --now qemu-guest-agent

useradd -m ansible
passwd ansible

groupadd sudo-nopw

echo '%sudo-nopw ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/sudo-nopw
chmod 440 /etc/sudoers.d/sudo-nopw

usermod -aG sudo-nopw ansible
```

# Create Bridged Network for KVM machines
  # IMPORTANT - In order to access KVM VM using host network from other home devices, Bridged Network is ONLY way
  # IMPORTANT - Keep wifi connection OFF during bridge network setup
- https://www.xmodulo.com/configure-linux-bridge-network-manager-ubuntu.html

# Fix Internet Issue by Setting Proper Routing
- https://github.com/sre-infra-labs/Ansible-Learning/blob/dev/setup/Setup.md


# Custom environment variables file (~/.custom_vars) or take it from `Softwares/home-saanvi-backups/.custom_vars`

```bash
# Create custom env variables file or take it from "Softwares/home-saanvi-backups/.custom_vars"
cat << 'EOF' > ~/.custom_vars
# ---- Slack (required when AWS_ALERT_CHANNELS includes slack) ----
export SLACK_WEBHOOK_URL=https://hooks.slack.com/services/T00000000/B00000000/XXXXXXXXXXXXXXXXXXXXXXXX

# ---- Email (required when AWS_ALERT_CHANNELS includes email) ----
export SMTP_HOST=smtp.example.com
export SMTP_PORT=587
export SMTP_USER=alerts@example.com
export SMTP_PASSWORD=your-smtp-password
export EMAIL_FROM=alerts@example.com
export EMAIL_TO=ops@example.com,team@example.com


# Add custom paths to PATH if needed
  # export CUSTOM_PATH="/opt/my_tools/bin"
  # export PATH="$PATH:$CUSTOM_PATH"
EOF

# Import the file into ~/.bashrc
cat << 'EOF' >> ~/.bashrc

# Load custom environment variables
if [ -f ~/.custom_vars ]; then
    source ~/.custom_vars
fi
EOF

```


# Set Ipv4 for Inet Adapters (192.168.100.1/16 or 192.168.200.1/16) & NAT
  # Avoid using Bridge Adapters, and use NAT for internet access inside KVM VMs

```bash
# On Rhel

  # On Rhel, STATIC IP Configuration

    # See what exists now (look for duplicates / stale profiles)
    sudo nmcli -f NAME,UUID,TYPE,DEVICE con show

    # Check MAC address
    nmcli -g connection.interface-name,802-3-ethernet.mac-address con show enp7s0
    nmcli -g connection.interface-name,802-3-ethernet.mac-address con show enp2s0
    ip -br link

    # cleanup
    sudo nmcli con delete enp1s0
    sudo nmcli con delete enp2s0
    sudo nmcli con delete enp7s0

    # create the profiles
    sudo nmcli con add type ethernet con-name enp1s0 ifname enp1s0
    sudo nmcli con add type ethernet con-name bridged ifname enp2s0

    # configure hostonly (enp1s0). Avoid "Gateway" on this network
    sudo nmcli con mod enp1s0 ipv4.method manual ipv4.addresses 192.168.100.55/24
    sudo nmcli con mod enp1s0 ipv4.never-default yes
    sudo nmcli con mod enp1s0 ipv4.routes "192.168.200.0/24 192.168.100.1"
    sudo nmcli con mod enp1s0 ipv4.routes "172.18.0.0/16 192.168.100.1"
    sudo nmcli con mod enp1s0 ipv4.routes "172.19.0.0/16 192.168.100.1"
    sudo nmcli con mod enp1s0 ipv6.method disabled
    sudo nmcli con mod enp1s0 connection.autoconnect yes

    # configure bridged (enp2s0)
    sudo nmcli con mod enp2s0 ipv4.method manual ipv4.addresses 192.168.29.55/24
    sudo nmcli con mod enp2s0 ipv4.gateway 192.168.29.1
    sudo nmcli con mod enp2s0 ipv4.dns "192.168.29.1 8.8.8.8"
    sudo nmcli con mod enp2s0 ipv6.method disabled
    sudo nmcli con mod enp2s0 connection.autoconnect yes

    # Reload and activate
    sudo nmcli con reload
    sudo nmcli device connect enp1s0
    sudo nmcli device connect enp2s0
    sudo nmcli con up enp1s0
    sudo nmcli con up enp2s0

    # Verify
    nmcli con show
    nmcli device status
    ip -br a
    ip route
    ip route get 8.8.8.8
    ip neigh show dev enp2s0
    ping -c3 192.168.29.1
    ping -c3 google.com


  # On Rhel, Dynamic IP Configuration using DHCP

    # Switch to DHCP and clear the static settings
    sudo nmcli con mod bridged ipv4.method auto
    sudo nmcli con mod bridged ipv4.addresses ""
    sudo nmcli con mod bridged ipv4.gateway ""
    sudo nmcli con mod bridged ipv4.dns ""
    sudo nmcli con mod bridged ipv4.ignore-auto-dns no
    sudo nmcli con mod bridged ipv4.ignore-auto-routes no
    sudo nmcli con mod bridged ipv4.never-default no
    sudo nmcli con mod bridged ipv6.method disabled
    sudo nmcli con mod bridged connection.autoconnect yes

    # Reload and activate
    sudo nmcli con reload
    sudo nmcli device reapply enp2s0
    sudo nmcli con up bridged

    # if error in above
    sudo nmcli device disconnect enp2s0
    sudo nmcli device connect enp2s0

    # Verify
    nmcli -f IP4 device show enp2s0
    ip -br a show enp2s0
    ip route
    ip neigh show dev enp2s0
    ping -c3 google.com

    # DHCP with fixed DNS
    sudo nmcli con mod bridged ipv4.ignore-auto-dns yes
    sudo nmcli con mod bridged ipv4.dns "8.8.8.8 1.1.1.1"
    sudo nmcli con up bridged

# *****************************************************************************
# *****************************************************************************
# *****************************************************************************

# On Ubuntu

  # check existing config files
  sudo ls -l /etc/netplan/
    # set for enp1s0 config file
  sudo grep -l enp1s0 /etc/netplan/*.yaml

  # Edit existing config file
sudo tee /etc/netplan/50-cloud-init.yaml >/dev/null <<'EOF'
network:
  version: 2
  ethernets:
    enp1s0:
      dhcp4: false
      addresses:
        - 192.168.100.54/24
      routes:
        - to: 192.168.0.0/16
          via: 192.168.100.1
        - to: 172.18.0.0/16
          via: 192.168.100.1
        - to: 172.19.0.0/16
          via: 192.168.100.1
    enp2s0:
      dhcp4: false
      dhcp6: false
      accept-ra: false
      link-local: []
      addresses:
        - 192.168.29.54/24
      routes:
        - to: default
          via: 192.168.29.1
      nameservers:
        addresses:
          - 192.168.29.1
          - 8.8.8.8
EOF

sudo chmod 600 /etc/netplan/50-cloud-init.yaml
#sudo netplan generate
sudo netplan apply
or
sudo netplan try

ip route
ping -c2 192.168.100.1
ping -c2 google.com


# *****************************************************************************
# *****************************************************************************
# *****************************************************************************

# On Ubuntu

  # On Ubuntu Server, STATIC IP using netplan CLI

    # See what exists now
    ip -br link
    netplan get
    ls -l /etc/netplan/

    # Stop cloud-init from regenerating network config at boot (skip if not a cloud-init image)
    echo 'network: {config: disabled}' | sudo tee /etc/cloud/cloud.cfg.d/99-disable-network-config.cfg

    # Cleanup: move old netplan files out of the way (keeps a backup)
    sudo mkdir -p /root/netplan-backup
    sudo mv /etc/netplan/*.yaml /root/netplan-backup/

    # Configure hostonly (enp1s0). Avoid "Gateway" on this network
    sudo netplan set --origin-hint 01-netcfg 'ethernets.enp1s0.dhcp4=false'
    sudo netplan set --origin-hint 01-netcfg 'ethernets.enp1s0.dhcp6=false'
    sudo netplan set --origin-hint 01-netcfg 'ethernets.enp1s0.accept-ra=false'
    sudo netplan set --origin-hint 01-netcfg 'ethernets.enp1s0.link-local=[]'
    sudo netplan set --origin-hint 01-netcfg 'ethernets.enp1s0.addresses=[192.168.100.54/24]'
    sudo netplan set --origin-hint 01-netcfg 'ethernets.enp1s0.routes=[{"to":"192.168.200.0/24","via":"192.168.100.1"}]'

    # Configure bridged (enp2s0)
    sudo netplan set --origin-hint 01-netcfg 'ethernets.enp2s0.dhcp4=false'
    sudo netplan set --origin-hint 01-netcfg 'ethernets.enp2s0.dhcp6=false'
    sudo netplan set --origin-hint 01-netcfg 'ethernets.enp2s0.accept-ra=false'
    sudo netplan set --origin-hint 01-netcfg 'ethernets.enp2s0.link-local=[]'
    sudo netplan set --origin-hint 01-netcfg 'ethernets.enp2s0.addresses=[192.168.29.54/24]'
    sudo netplan set --origin-hint 01-netcfg 'ethernets.enp2s0.routes=[{"to":"default","via":"192.168.29.1"}]'
    sudo netplan set --origin-hint 01-netcfg 'ethernets.enp2s0.nameservers.addresses=[192.168.29.1,8.8.8.8]'

    # Review what was written
    sudo chmod 600 /etc/netplan/50-cloud-init.yaml
    netplan get
    sudo cat /etc/netplan/50-cloud-init.yaml

    # Validate, then apply with auto-rollback (reverts in 120s unless you press Enter)
    sudo netplan generate
    sudo netplan try
    sudo netplan generate
    sudo netplan apply

    # Verify
    networkctl status enp1s0 enp2s0 --no-pager
    ip -br a
    ip route
    ip route get 8.8.8.8            # expect: dev enp2s0 src 192.168.29.54
    ip route get 192.168.200.10     # expect: via 192.168.100.1 dev enp1s0

    # Quick test (lasts until reboot) to check if deleting a route has any effect
    sudo ip route del default via 192.168.100.1 dev enp1s0
    ping -c2 google.com

    ip neigh show dev enp2s0
    resolvectl status enp2s0
    ping -c3 192.168.29.1
    ping -c3 google.com


  # On Ubuntu Server, Dynamic IP (DHCP) on bridged, using netplan CLI

    # Switch to DHCP and clear the static settings
    sudo netplan set --origin-hint 01-netcfg 'ethernets.enp2s0.dhcp4=true'
    sudo netplan set --origin-hint 01-netcfg 'ethernets.enp2s0.addresses=null'
    sudo netplan set --origin-hint 01-netcfg 'ethernets.enp2s0.routes=null'
    sudo netplan set --origin-hint 01-netcfg 'ethernets.enp2s0.nameservers=null'

    sudo netplan try

    # DHCP with fixed DNS: ignore the router's DNS, use your own
    sudo netplan set --origin-hint 01-netcfg 'ethernets.enp2s0.dhcp4-overrides.use-dns=false'
    sudo netplan set --origin-hint 01-netcfg 'ethernets.enp2s0.nameservers.addresses=[8.8.8.8,1.1.1.1]'
    sudo netplan try

    # Verify
    ip -br a show enp2s0
    ip route
    resolvectl status enp2s0
    ping -c3 google.com


```


# Set routing for Inet networks (Both 192.168.100.0/24 & 192.168.200.0/24 traffic through same adapter)

```bash
# On Rhel
  # check existing routing
  ip route
      # use default when no direct subnet to dev match exists
      default via 192.168.29.1 dev enp2s0

      # if inet1 adapter (192.168.100.0/24 subnet), we should see something like below
      192.168.100.0/24 dev enp1s0 proto kernel scope link src 192.168.100.55 metric 100

      # if inet2 adapter (192.168.200.0/24 subnet), we should see something like below
      192.168.100.0/24 dev enp3s0 proto kernel scope link src 192.168.100.55 metric 100

      # if bridge adapter (192.168.29.0/24 subnet), we should see something like below
      192.168.29.0/24 dev enp2s0 proto kernel scope link src 192.168.29.55 metric 101 

  # check routing
  nmcli connection show enp1s0 | grep ipv4.routes

  # temporary routing
  sudo ip route add 192.168.200.0/24 via 192.168.100.1 dev enp1s0

  # remove extra route if any. In this example route "192.168.0.0/16" is not desired. Temporary
  sudo ip route del 192.168.0.0/16 via 192.168.100.1 dev enp1s0

  # add default routing through bridged adapter. Temporary
  sudo ip route add default via 192.168.29.1 dev enp2s0

  # permamently remove extra routing
  sudo nmcli connection modify enp1s0 -ipv4.routes "192.168.0.0/16 192.168.100.1"
  sudo nmcli connection up enp1s0

  # permanent routing
  nmcli connection show
  sudo nmcli connection modify enp1s0 +ipv4.routes "192.168.200.0/24 192.168.100.1"
  sudo nmcli connection up enp1s0

# On Ubuntu
  # Check existing routing
  ip route

  # locate netplan config file
  ls /etc/netplan

  # add routing
  sudo netplan set ethernets.enp1s0.routes='[{to: "192.168.200.0/24", via: "192.168.100.1"}]'
  sudo netplan apply
  ip route show dev enp1s0

```


# Fix /etc/resolv.conf on Redhat OS
```
  # sudo vim /etc/resolv.conf
    search lab.com
    nameserver 192.168.100.10
    nameserver 192.168.100.1
    nameserver 8.8.8.8
  # mark /etc/resolv.conf not for change after reboot
    # sudo chattr +i /etc/resolv.conf
```


# Openssh-Server
```
  # On ubuntu
    sudo apt install -y openssh-client openssh-server
    sudo systemctl enable ssh
    sudo systemctl status ssh
    sudo ufw allow ssh

  # On Rhel
    sudo systemctl status sshd
```


# Update & upgrade
```bash
  sudo apt update -y && sudo apt upgrade -y
```

# Install finding utilities
```
sudo apt install fd-find plocate -y
```

# Find commands
```bash
man -k "command_to_find"
compgen -ac | sort -u | xargs whatis
compgen -ac | sort -u | xargs -n 1 tldr
```

# Install pyenv to support multiple python versions
- [How to install pyenv](https://github.com/pyenv/pyenv?tab=readme-ov-file#linuxunix)
- [How to use pyenv](https://github.com/sre-infra-labs/Python-BootCamp#install-pyenv-to-work-with-multiple-python-versions-in-different-projects)

```bash
python3 --version

# install pyenv with automatic installer
curl -fsSL https://pyenv.run | bash

sudo apt install -y python3-pip
sudo apt install -y python-is-python3

python --version
python3 --version

```

# Install `Jupyter Notebook`
```
# create virtual environment for jupyter notebook
cd ~
python -m venv .venv

# active virtual environment
source ~/.venv/bin/activate

# In virtual environment, install notebook
pip install notebook

# Launch notebook
jupyter notebook
 or
jupyter notebook /stale-storage/GitHub/Python-BootCamp

    http://localhost:8888/tree

```

# Setup alias command for venv in ~/.custom_vars (imported in ~/.bashrc)

```bash
# Add below function for shell env
nano ~/.custom_vars

venv() {
    if [[ -z "${VIRTUAL_ENV}" ]]; then
        source ~/.venv/bin/activate
    else
        deactivate
    fi
}

# load the shell env
source ~/.bashrc
```

# Install other python packages

```bash
sudo apt install -y gcc
pip3 show psutil

source ~/.venv/bin/activate
sudo pip3 install psutil


```

# guake > terminal tool
  > Set "transparency"
  > Tabs on Top
  > Title in abbreviated form

# timeshift > Backup & Recovery Tool
  > Take 1st backup

# How to Install MATE Desktop on Ubuntu 22.04
  # https://itsfoss.com/install-mate-desktop-ubuntu/
```
  sudo apt update && sudo apt upgrade -y
  sudo apt install ubuntu-mate-desktop

  Choose "lightdm".
  Choose "mate" from Login Screen.
```

# Install configuration editor
  sudo apt install dconf-editor -y

  # Configure "Disks" to mount volumes
  # Configure "MATE Tweak"
    > Panel > Redmond Layout for Win7 like taskbar
    > Desktop > Enable desktop icons
  # Configure "Control Panel" > Appearance > Themes
  > Create Home Directory Shortcuts
    > /stale-storage/shortcuts.png


  # configure password less ssh
    # https://www.rosehosting.com/blog/how-to-enable-ssh-on-ubuntu-for-20-04-22-04/
  ssh-keygen
  ssh-copy-id saanvi@msi

  # If ssh-copy-id does not work, but ssh works, then
  cat ~/.ssh/id_ed25519.pub | ssh centos 'mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys'


# SSH for github (ryzen9--saanvi--id_ed25519.pub)
```bash
ssh-keygen
cat ~/.ssh/id_ed25519.pub

# Add public key "~/.ssh/id_ed25519.pub" to Github Account > SSH and GPG keys > SSH keys > <user@host>

# Test access
ssh -T git@github.com

# now clone git repo
git clone git@github.com:saanvidwivedi/grade3.git

# if remote url issue
git remote -v
    origin  https://github.com/saanvidwivedi/grade3.git (fetch)
    origin  https://github.com/saanvidwivedi/grade3.git (push)


# for using username & password based github access
git remote set-url origin https://github.com/saanvidwivedi/grade3.git
or
# for using ssh based github access
git remote set-url origin git@github.com:saanvidwivedi/grade3.git

```

# NOTE: Start a GUI software on remote SSH session
```
  ssh -X msi
  export DISPLAY=:0
  firefox

  ssh msi "DISPLAY=:0 nohup firefox"
```

# Configure /etc/hosts using [Linux-Learning/Fresh-Linux-OS-Setup/etc_hosts_ubuntu.txt](../Fresh-Linux-OS-Setup/etc_hosts_ubuntu.txt)
```
  192.168.1.2 officelaptop
  192.168.1.3 msi
  192.168.1.4 ryzen9
  192.168.1.7 buntu
  192.168.1.10 sqlmonitor
  192.168.1.11 workstation
  192.168.1.12 sqlpractice
  192.168.1.15 ajay-mobile
  192.168.1.16 saanvi-mobile
  192.168.1.18 pgprod
  192.168.1.20 aghost-1a
  192.168.1.21 aghost-1b

  officelaptop - 38:87:d5:c5:f7:65 - 192.168.1.2
  msi - 38:87:d5:c5:f7:65 - 192.168.1.3
  ryzen9 wifi - b4:0e:de:6f:b5:76 - 192.168.1.4
  ryzen9 lan - d8:bb:c1:3c:b2:9b - 192.168.1.5
  ryzen9 bridge0 - 1a:53:7f:1c:e4:44 - 192.168.1.6
  buntu - 52:54:00:53:c3:85 - 192.168.1.7
  sqlmonitor - 52:54:00:de:e0:76 - 192.168.1.10
  workstation - 52:54:00:ee:9a:19 - 192.168.1.11
  sqlpractice - 52:54:00:5d:d8:70 - 192.168.1.12
  experiment - 52:54:00:f0:74:ca - 
  demo - 52:54:00:b0:d4:77 - 
  sqlexpress - 52:54:00:7a:25:56 - 
  pgprod - 52:54:00:60:66:66 - 192.168.1.18
  aghost-1a - 52:54:00:eb:f5:35 - 192.168.1.20
  aghost-1b - 52:54:00:93:14:0f -  192.168.1.21
  aghost-2a - 52:54:00:4f:7e:24 - 
  aghost-2b - 52:54:00:09:31:a5 - 
  sqlprod-a - 52:54:00:78:91:21 - 
  sqldr-a - 52:54:00:d8:5d:d6 - 
  sqlprod-b - 52:54:00:66:3d:cf - 
  sqldr-b - 52:54:00:fc:30:0b - 
```

# Configure ssh profile
```
nano ~/.ssh/config
 |           |
 V           V

Host pi
  User saanvi

Host msi msi-airtel docpg-cls*-* kube*
  User ansible

Host ajay-mobile
  User u0_a432
  Port 8022

```

# Sofware Manager
  > sudo apt install gnome-software -Y

# Create shortcuts in Home Directory
```
find ~ -maxdepth 1 -type l

  ln -s /stale-storage/Personal/
  ln -s /stale-storage/GitHub/
  ln -s /stale-storage/Recreation-Zone/
  ln -s /stale-storage/Softwares/
  ln -s /stale-storage/share/
```

# Create shortcuts in subdirectories on homedirectory
```
mkdir 'Study-Videos'
cd 'Study-Videos'
find . -maxdepth 1 -type l
find . -maxdepth 1 -type l -exec sh -c 'printf "ln -s \"%s\"\n" "$(readlink -f "$1")"' _ {} \;
find . -maxdepth 1 -type l -exec sh -c 'printf "ln -s \"%s\" \"%s\"\n" "$(readlink -f "$1")" "$1"' _ {} \;

    ln -s "/stale-storage/Study-Zone/Linux/LiveLessons - Linux Under the Hood"
    ln -s "/stale-storage/Study-Zone/Python/Intermediate Python Programming Course.mp4"
    ln -s "/stale-storage/Study-Zone/Ansible/Red Hat Certified Engineer (RHCE) EX294 Red Hat Ansible Automation"
    ln -s "/stale-storage/Study-Zone/Linux/Bash Shell Scripting From Zero To Automation"
    ln -s "/stale-storage/Study-Zone/Ansible/Ansible Core Concepts and Advanced Features"
    ln -s "/stale-storage/Study-Zone/Virtualization/Docker and Kubernetes The Complete Guide"
    ln -s "/stale-storage/Study-Zone/Linux/Linux Fundamentals - 2nd Edition"
    ln -s "/stale-storage/Study-Zone/Data Structures & Algorithms/Data Structures and Algorithms The Complete Masterclass"
    ln -s "/stale-storage/Study-Zone/Ansible/Automating with Ansible"
    ln -s "/stale-storage/Study-Zone/SQL Server/BrentOzar-Recordings"
    ln -s "/stale-storage/Study-Zone/Linux/Complete Linux Bash Shell Scripting with Real Life Examples"
    ln -s "/stale-storage/Study-Zone/SQL Server/SQLSkills.com-Recording"
    ln -s "/stale-storage/Study-Zone/Data Structures & Algorithms/FreeCodeCamp - Algorithms and Data Structures Tutorial - Full Course for Beginners - 5.5 Hrs.mp4"
    ln -s "/stale-storage/Study-Zone/Virtualization/Hands-on with Podman Containers on Linux"
```

# Google Chrome
  > Setup all profiles
    > Office, Ajay, Priti, Saanvi, Anant, SqlAgentService
  > Login to Flipkart, Amazon, Github, GMail, YouTube

# Brave Browser > Advertisement free browser
  > Import profiles from other machine
  > Add home page button
  > Configure new tab settings

# Tor Browser
  > Download. Extract. Make desktop file as "Trusted".

# git
# Fonts
  > https://github.com/microsoft/cascadia-code
  > https://itsfoss.com/install-fonts-ubuntu/
  > .fonts directory in Home. Copy paste *.ttf

# VS Code
# VS Code Insiders

```bash
# Problem: It can happen that vs code insider does not launch due to sandboxing issue

# check if sandboxing is issue?
code-insiders --no-sandbox

# set the app to run under root
sudo chown root:root /usr/share/code-insiders/chrome-sandbox
sudo chmod 4755 /usr/share/code-insiders/chrome-sandbox

```

# Azure Data Studio

# Monitoring tools
```
top - default installed
htop - graph per cpu. Separate panel for IO.
btop - best gui for observation. Includes memory, cpu, disk, processor info, disk space  utilization, network usage, processes.
```

# File Handling tools
```
# File Reading
cat - default
bat or batcat - cat replacement. Syntax highlighting. Line numbers. Git integration.
tac - print files in reverse
rev - reverse characters of files
cut - cut out fields from stdin or files.
less - default
more - default
most - pagination of text file. Lots of functionality.
head - top lines
tail - last lines
od - octal dump. hex dump. ascii dump.
hexdump - hex dump. ascii dump.
grep - search for patterns in files.

# File Editing
nano - default
vi - default


```

# Terminal Multiplexer - https://ajaydwivedi.com/go/tmux
  > tmux


# Configure Code & Code Insiders "Git username & email"
  > git config --global user.name "Ajay Kumar Dwivedi"
  > git config --global user.email "ajay.dwivedi2007@gmail.com"


# Akamai VPN Client Tool (eaaclient)
```
# Install from package
sudo dpkg -i /stale-storage/Softwares/Linux-Softwares-Installed/eaaclient_ubuntu_24.04.deb

# create soft link in binary path
sudo chmod +x /opt/wapp/bin/EAAClient
sudo ln -s /opt/wapp/bin/EAAClient /usr/local/bin/eaaclient

# Add software in Startup Applications.
eaaclient --no-sandbox &
eaaclient --no-sandbox %U

sudo nano /usr/share/applications/appimagekit-eaaclient.desktop
  Exec="/opt/wapp/bin/EAAClient" %U
  to
  Exec="/opt/wapp/bin/EAAClient" --no-sandbox %U

sudo update-desktop-database

```

# Slack (https://slack.com/downloads/instructions/linux?ddl=1&build=deb)
  > office
  > sqlcommunity
  > ajaydwivedi
  > Slack
  > AdminIDE Team

# Flameshot

# KVM & Virt Viewer
  > https://linuxcapable.com/how-to-install-kvm-on-ubuntu-linux/
  > https://ubuntu.com/server/docs/virtualization-virt-tools
  > https://docs.netapp.com/us-en/netapp-solutions-virtualization/kvm/kvm-overview.html#overview-of-components

  > Reattach virtual machines
  > Ensure network ip in subnet 192.168.100.x & 192.168.200.x
  > Reboot after install

```bash
# RHEL
  sudo dnf group info virtualization
  sudo dnf install -y @virtualization

  systemctl is-enabled virtqemud.socket virtnetworkd.socket virtstoraged.socket libvirtd.socket libvirtd.service
  systemctl is-active virtqemud.socket virtnetworkd.socket virtstoraged.socket

  sudo systemctl start sockets.target
  systemctl is-active virtnetworkd.socket virtstoraged.socket virtnodedevd.socket virtsecretd.socket

  sudo virt-host-validate qemu
```

# KVM VM Guest Packages. This allows copy/paste, dynamic screen resizing, seamless mouse integration

```bash
# RHEL
  sudo dnf install -y qemu-guest-agent spice-vdagent
  sudo systemctl enable --now qemu-guest-agent
  sudo systemctl enable --now spice-vdagentd

  # ensure display protocol is set to Spice server, has spice channel, qemu agent channel
  sudo virsh dumpxml <vm-name> | grep -E "graphics|channel|spicevmc|qemu-ga" -A 4


```


## Additional Commands including related to drivers - SqlServerLab/qemu-kvm/common-commands.sh

```bash
# Save VM Config for future Restore.
  # Scriptout Path - SqlServerLab/kvm-vms-config/*.xml
  # https://schh.medium.com/backup-and-restore-kvm-vms-21c049e707c1
cd /stale-storage/GitHub/SqlServerLab/kvm-vms-config

VM_LIST=$(virsh list --all | awk 'NR > 2 {print $2}')

for VM in $VM_LIST; do
  echo
  echo "Working on __ $VM __"
  virsh dumpxml $VM > "$VM.xml"
done

# *************************************************

# Restore VM from Config file
  # Scriptout Path - SqlServerLab/kvm-vms-config/*.xml
  # https://schh.medium.com/backup-and-restore-kvm-vms-21c049e707c1
cd /stale-storage/GitHub/SqlServerLab/kvm-vms-config

VM_LIST=$(ls *.xml | sed 's/\.xml$//' | grep -v '^VM_LIST$')

for VM in $VM_LIST; do
  echo
  echo "Working on __ $VM __"
  virsh define --file "$VM.xml"
done

```

# Shared Folders (samba) when using "Ubuntu-Mate-Desktop"

Goal: folders are readable by members of the `sambashare` group only, writable by that group, and never world-writable. No guest access.

Why not `caja-share`: the GUI share feature creates Samba usershares with `usershare_acl=S-1-1-0:F` (Everyone, full control) and `guest ok = yes`. Do not use it for these folders. Remove any existing usershare first (step 5).

```bash
# 1. Install and enable Samba (no caja-share)
sudo apt install -y samba smbclient acl
sudo systemctl enable --now smbd

# 2. Group that may use the shares, and your user in it
sudo groupadd -f sambashare
sudo usermod -aG sambashare saanvi
sudo smbpasswd -a saanvi          # Samba password, separate from the Linux login

# 3. Firewall: Samba only from the LAN and the Docker lab-network (loopback is always allowed)
sudo ufw allow from 192.168.0.0/16 to any app Samba
sudo ufw allow from 172.18.0.0/16 to any app Samba     # Docker lab-network (containers)

# 4. Folder permissions for each shared folder (example: /stale-storage/share-stalestorage)
#    - group sambashare owns the folder, setgid so new files keep the group
#    - directories 2775 (others read, not write), files 664
#    - default ACL so new files and folders get the same rules
D=/stale-storage/share-stalestorage
sudo chgrp -R sambashare "$D"
sudo chmod 2775 "$D"
sudo find "$D" -type d -exec chmod 2775 {} +
sudo find "$D" -type f -exec chmod 664 {} +
sudo setfacl -R -m g:sambashare:rwX,o::rX "$D"       # access ACL: existing items
sudo setfacl -R -d -m g:sambashare:rwX,o::rX "$D"    # default ACL: new items
getfacl -p "$D" | grep -E '^(group|default:group):sambashare|^group::|^other::'   # group:sambashare must show rwx

# 5. Remove old usershares that grant Everyone access (only after the new share works on the clients)
net usershare list
sudo net usershare delete share-stalestorage

# 6. Define the share in /etc/samba/smb.conf (add to the existing [global] section, then the share)
sudo cp /etc/samba/smb.conf /etc/samba/smb.conf.bak.$(date +%F)
sudo nano /etc/samba/smb.conf
```

`/etc/samba/smb.conf` additions:

```ini
[global]
 server min protocol = SMB2
 map to guest = never
 # listen on loopback and the LAN; containers reach the host at 192.168.100.1 (inside 192.168.0.0/16)
 interfaces = 127.0.0.1 192.168.0.0/16
 bind interfaces only = yes

[share-stalestorage]
 path = /stale-storage/share-stalestorage
 comment = Shared storage (sambashare group)
 browseable = yes
 guest ok = no
 valid users = @sambashare
 read only = no
 write list = @sambashare
 # 172.18.0.0/16 = Docker lab-network: containers reach the host at 192.168.100.1 without NAT,
 # so Samba sees their 172.18.x.x source address
 hosts allow = 127.0.0.1 192.168.0.0/16 172.18.0.0/16
 create mask = 0664
 directory mask = 2775
 force group = sambashare
```

Check and apply:

```bash
sudo testparm -s
sudo systemctl restart smbd
smbclient //127.0.0.1/share-stalestorage -U saanvi -c 'ls'      # must work
smbclient //127.0.0.1/share-stalestorage -N -c 'ls'             # must fail: no guest access
stat -c '%A %G %n' /stale-storage/share-stalestorage /stale-storage/share-stalestorage/*   # no 'w' for others (last column of the mode)
```

Service account for backup clients (example: pgBackRest repo on `ryzen9`):

```
# Linux user with no login, in sambashare, with its own Samba password
sudo useradd --system -M -s /usr/sbin/nologin -G sambashare pgbackrest
sudo smbpasswd -a pgbackrest        # choose a Samba password; the client keeps it in a credentials file

# Repo folder: group-writable, others read-only, never world-writable
D=/stale-storage/share-stalestorage/pgbackrest_backups
sudo mkdir -p "$D"
sudo chgrp -R sambashare "$D"
sudo chmod 2775 "$D"
sudo find "$D" -type d -exec chmod 2775 {} +
sudo find "$D" -type f -exec chmod 664 {} +
sudo setfacl -R -m g:sambashare:rwX,o::rX "$D"       # access ACL: existing items
sudo setfacl -R -d -m g:sambashare:rwX,o::rX "$D"    # default ACL: new items
getfacl -p "$D" | grep -E '^(group|default:group):sambashare|^group::|^other::'   # group:sambashare must show rwx
```

Clients mount with a credentials file (mode 600, root-owned), not guest access. The client side is in `setup-configuration/config-steps/09-pgbackrest.md` section 9.5.

Other users on the LAN: add them to the group and give them a Samba password.

```bash
sudo usermod -aG sambashare <user>
sudo smbpasswd -a <user>
```

Service accounts (for example a backup client): create a Linux user without login, add it to `sambashare`, and give it a Samba password. Clients then mount with a credentials file (mode 600), not with guest access.

```bash
sudo useradd --system -M -s /usr/sbin/nologin -G sambashare <service-user>
sudo smbpasswd -a <service-user>
```

Note: clients that used guest access (no username) stop working after step 6. Each client must mount with `username=` and `password=` from a credentials file.


**Verify the Samba setup** (run on `ryzen9`). Expected results are in the comments:

```bash
testparm -s 2>&1 | grep -iE 'hosts allow|interfaces|map to guest|guest ok'   # hosts allow lists 127.0.0.1 192.168.0.0/16 172.18.0.0/16; map to guest = never
sudo systemctl is-active smbd                                                 # active
sudo ss -ltn | grep -E ':445 '                                                # smbd listening
sudo ufw status verbose | grep -iE 'samba|192.168.0.0/16|172.18.0.0/16'      # the Samba rules for both subnets
smbclient //127.0.0.1/share-stalestorage -U saanvi -c 'ls' >/dev/null && echo USER-OK   # USER-OK
smbclient //127.0.0.1/share-stalestorage -N -c 'ls' >/dev/null 2>&1 || echo GUEST-DENIED   # GUEST-DENIED
stat -c '%a %U:%G %n' /stale-storage/share-stalestorage                      # 2775 expected: the last digit (others) is 5 = read and execute, no write
getfacl -p /stale-storage/share-stalestorage/pgbackrest_backups | grep -E '^(group::|group:sambashare|other::|default:group:sambashare)'   # group:sambashare rwx, other r-x
```

From a container on `lab-network` (run on `centos-pg1` or `centos-pg2`, after 09-pgbackrest.md section 9.5.3):

```bash
smbclient -L //192.168.100.1 -U pgbackrest -c 'ls' >/dev/null && echo CONTAINER-OK   # CONTAINER-OK
```

If `CONTAINER-OK` is missing, check `hosts allow` and the `172.18.0.0/16` firewall rule. Checks on the `pgbackrest` user are in 09-pgbackrest.md section 9.5.5.

# SFTP server for pgBackRest repo (ryzen9, Ubuntu)

Goal: pgBackRest writes its repo to `/stale-storage/ftp-stalestorage` over SFTP (the OpenSSH server, not FTP). Access is key-only for one user with no shell, no forwarding, and no password login. Clients are described in `PostgreSQL-Learning/setup-configuration/config-steps/09-pgbackrest.md` section 9.6b.

```bash
# 1. OpenSSH server (Ubuntu Desktop may need it installed)
sudo apt install -y openssh-server
sudo systemctl enable --now ssh

# 2. Dedicated user: no login shell, home is the SFTP root
id pgbackrest-sftp >/dev/null 2>&1 || sudo useradd --system -d /stale-storage/ftp-stalestorage -s /usr/sbin/nologin pgbackrest-sftp

# 3. Folder: owned by the SFTP user (it writes), readable by others, not writable by others
sudo mkdir -p /stale-storage/ftp-stalestorage/pgbackrest
sudo chown pgbackrest-sftp:pgbackrest-sftp /stale-storage/ftp-stalestorage /stale-storage/ftp-stalestorage/pgbackrest
sudo chmod 0755 /stale-storage/ftp-stalestorage /stale-storage/ftp-stalestorage/pgbackrest

# 4. sshd rules for this user only: SFTP subsystem, keys only, no tunnels or shell
sudo tee /etc/ssh/sshd_config.d/pgbackrest-sftp.conf >/dev/null <<'EOF'
Match User pgbackrest-sftp
    ForceCommand internal-sftp
    PasswordAuthentication no
    PubkeyAuthentication yes
    AllowTcpForwarding no
    X11Forwarding no
    PermitTTY no
    AuthorizedKeysFile /etc/ssh/authorized_keys/%u
EOF

# 5. Public keys live outside the repo folder (paste the client's .pub line from 09-pgbackrest.md 9.6b.1)
sudo install -d -m 0755 -o root -g root /etc/ssh/authorized_keys
sudo tee /etc/ssh/authorized_keys/pgbackrest-sftp >/dev/null <<'EOF'
ssh-ed25519 AAAA...<client public key> postgres@<client-host> pgbackrest
EOF
sudo chown root:root /etc/ssh/authorized_keys/pgbackrest-sftp
sudo chmod 0644 /etc/ssh/authorized_keys/pgbackrest-sftp

# 6. Validate, then check the effective settings for this user
sudo sshd -t
sudo sshd -T -C user=pgbackrest-sftp,host=ryzen9,addr=192.168.100.1 | grep -Ei '^(forcecommand|passwordauthentication|allowtcpforwarding|authorizedkeysfile)'
sudo systemctl reload ssh

# 7. Firewall: SSH from the LAN and the Docker lab-network only
#    If a rule that allows SSH from anywhere exists, remove it first: sudo ufw status numbered
sudo ufw allow from 192.168.0.0/16 to any port 22 proto tcp
sudo ufw allow from 172.18.0.0/16 to any port 22 proto tcp

# 8. Host key fingerprint (clients compare this before trusting ryzen9)
ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```

Verify from a client after 09-pgbackrest.md 9.6b.1 and 9.6b.2 are done:

```bash
sftp -i /var/lib/pgsql/.ssh/id_ed25519_pgbackrest pgbackrest-sftp@ryzen9
```

It must open an `sftp>` prompt and show the `pgbackrest` folder with `ls`. A shell login must be refused.

**Verify the SFTP server** (run on `ryzen9`):

```bash
sudo systemctl is-active ssh                                       # active
sudo ss -ltn | grep -E ':22 '                                      # sshd listening
id pgbackrest-sftp                                                 # user exists, no login shell:
getent passwd pgbackrest-sftp | cut -d: -f7                        # /usr/sbin/nologin
stat -c '%a %U:%G %n' /stale-storage/ftp-stalestorage /stale-storage/ftp-stalestorage/pgbackrest   # 755 pgbackrest-sftp:pgbackrest-sftp
stat -c '%a %U:%G %n' /etc/ssh/authorized_keys/pgbackrest-sftp     # 644 root:root
sudo sshd -t && echo SSHD-CONFIG-OK                                # SSHD-CONFIG-OK
sudo sshd -T -C user=pgbackrest-sftp,host=ryzen9,addr=192.168.100.1 | grep -Ei '^(forcecommand|passwordauthentication|allowtcpforwarding|x11forwarding|permittty|authorizedkeysfile) '
#   expect: forcecommand internal-sftp, passwordauthentication no, allowtcpforwarding no,
#           x11forwarding no, permittty no, authorizedkeysfile /etc/ssh/authorized_keys/%u
sudo ufw status verbose | grep -E '22/tcp'                         # 192.168.0.0/16 and 172.18.0.0/16 only
ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub                   # compare with the fingerprint on the PostgreSQL host
```

From a client (PostgreSQL host, after 09-pgbackrest.md section 9.6b.1 and 9.6b.2):

```bash
sftp -b - -i /var/lib/pgsql/.ssh/id_ed25519_pgbackrest pgbackrest-sftp@192.168.100.1 <<< 'ls pgbackrest'    # lists the repo folder
ssh -i /var/lib/pgsql/.ssh/id_ed25519_pgbackrest -o BatchMode=yes pgbackrest-sftp@192.168.100.1 'echo SHELL' || echo SHELL-REFUSED   # SHELL-REFUSED
```

Checks for the repo and the backup are in 09-pgbackrest.md section 9.6b.6.

# NGinx
  > https://ubuntu.com/tutorials/install-and-configure-nginx#1-overview
  > sudo systemctl status nginx
  # configure /etc/nginx/nginx.conf from SQLServerLab > Other-Scripts > etc_nginx_nginx.conf
  > Test config file using -
    sudo nginx -t

# OBS Studio
```
  sudo add-apt-repository ppa:obsproject/obs-studio
  sudo apt install obs-studio
```

# Blender
```
  sudo add-apt-repository ppa:thomas-schiex/blender
  sudo apt-get update
  sudo apt-get install blender
```

# balenaEtcher
  > https://github.com/balena-io/etcher/releases

# simplescreenrecorder - SimpleScreenRecorder

# qBittorent
  > sudo apt install qbittorrent

# guvcview - Camera Testing tool

# vlc - VLC Media Player

```bash
# Fedora - https://www.videolan.org/vlc/download-fedora.html
  sudo dnf install https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm
  sudo dnf swap ffmpeg-free ffmpeg --allowerasing
  sudo dnf install gstreamer1-plugins-bad-freeworld gstreamer1-plugin-openh264

  dnf install vlc
```

# Stacer

# CPU-X
  > sudo apt-get install cpu-x

# Docker.
  > https://docs.docker.com/engine/install/ubuntu/
- Also move docker volumes to use /vm-os disk to avoid future space issues.
- Create lab-network on subnet 172.18.0.0/16

```bash
# 0. Create custom docker network for use. Auto ip assignment in range 172.18.100.0/24
docker network ls
docker network create --subnet=172.18.0.0/16 --ip-range=172.18.100.0/24 lab-network
docker network inspect -f '{{range .Containers}}{{.Name}} -> {{.IPv4Address}}{{"\n"}}{{end}}' lab-network

# 0. Update inotify config limits
sudo sysctl -w fs.inotify.max_user_watches=524288
sudo sysctl -w fs.inotify.max_user_instances=10000

sysctl fs.inotify.max_user_instances
sysctl fs.inotify.max_user_watches

sudo cat /etc/sysctl.d/99-inotify-watches.conf | grep -i fs.inotify.

echo 'fs.inotify.max_user_instances = 10000' | sudo tee /etc/sysctl.d/99-inotify.conf
echo 'fs.inotify.max_user_watches=524288' | sudo tee /etc/sysctl.d/99-inotify.conf

docker restart docpg-cls2-pg4
docker ps --filter name=docpg-cls2-pg4


# 1. Stop Docker (this stops all 5 containers)
sudo systemctl stop docker.socket docker

# 2. Copy the data, keeping ownership, permissions, hard links and xattrs
sudo mkdir -p /vm-os/docker
sudo rsync -aHAX --info=progress2 /var/lib/docker/ /vm-os/docker/

# 3. Point Docker at the new location
sudo tee /etc/docker/daemon.json > /dev/null <<'EOF'
{
  "data-root": "/vm-os/docker"
}
EOF

# 4. Start Docker and check
sudo systemctl start docker
docker info --format 'root={{.DockerRootDir}}'      # expect /vm-os/docker
docker ps                                            # all 5 containers back up
docker volume inspect pg-standalone-rhel-data-centos-pg1 --format '{{.Mountpoint}}'

# Get all running containers with context, container details, networks attached
{
  printf "CONTEXT\tID\tNAMES\tIMAGE\tSTATUS\tNETWORKS\n"
  for ctx in $(docker context ls -q); do
    docker --context "$ctx" ps -a --format "$ctx\t{{.ID}}\t{{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Networks}}"
  done
} | column -t -s $'\t'

```

# Cockpit - https://cockpit-project.org/applications - Directly on Host
  # IMPORTANT - Protect Cockpit using GAuth - Linux-Learning/Fresh-Linux-OS-Setup/cockpit-2-step-authentication.md
  # IMPORTANT - To use cockpit via Cloudflare Published Applications, we need to config /etc/cockpit/cockpit.conf. Follow `Linux-Learning/Fresh-Linux-OS-Setup/cockpit-2-step-authentication.md` guide.
  # IMPORTANT - Protect hostname cockpit.ajaydwivedi.com using Cloudflare Access - Linux-Learning/Miscellaneous/access-sqlserver-using-cloudflare-tunnel-on-host.md

```bash
  sudo apt-get install -y cockpit
  sudo systemctl enable --now cockpit.socket
  sudo usermod -aG sudo $USER
  sudo systemctl status cockpit cockpit

  sudo ufw allow 9090/tcp
  # sudo ufw allow from 192.168.0.0/16 to any port 9090 proto tcp
  sudo firewall-cmd --add-port=9090/tcp --permanent
  sudo firewall-cmd --permanent --add-service cockpit

  sudo apt-get install podman -y
  sudo systemctl enable --now podman

  sudo apt install -y cockpit-machines
  sudo apt install -y cockpit-ostree
  sudo apt install -y cockpit-storaged
  sudo apt install -y cockpit-packagekit
  sudo apt install -y cockpit-podman
  sudo apt install -y cockpit-session-recording
  sudo apt install -y cockpit-networkmanager
  sudo apt install -y cockpit-files
  sudo apt install -y cockpit-sosreport
  sudo apt install -y pcp-selinux

  # Install Sensors - https://github.com/ocristopfer/cockpit-sensors#debian--ubuntu-and-derivatives
  sudo install -d -m 0755 /etc/apt/keyrings
  curl -fsSL https://ocristopfer.github.io/cockpit-sensors/key.gpg | sudo gpg --dearmor -o /etc/apt/keyrings/cockpit-sensors.gpg
  echo "deb [signed-by=/etc/apt/keyrings/cockpit-sensors.gpg] https://ocristopfer.github.io/cockpit-sensors stable main" | sudo tee /etc/apt/sources.list.d/cockpit-sensors.list
  sudo apt update
  sudo apt install cockpit-sensors

  # Docker manager - https://github.com/chrisjbawden/cockpit-dockermanager#ubuntudeb
  echo "deb [trusted=yes arch=all] https://chrisjbawden.github.io/cockpit-dockermanager stable main" \
    | sudo tee /etc/apt/sources.list.d/cockpit-dockermanager.list

  # Cockpit Top - https://github.com/ismetozalp/ctop

  sudo apt update
  sudo apt install dockermanager

  sudo systemctl restart cockpit
  sudo systemctl status cockpit

  sudo netstat -pnltu | grep 9090
```

# Create Your Own CA with OpenSSL for future uses like in cockpit, pgbackrest backups etc

Do this once, on a secure admin machine (not on the DB servers). The CA private key (`ca.key`) can sign certificates, so keep it offline and protected.

`ca.crt` is used for *IAM Access Anywhere* on aws. More details on [PostgreSQL-Learning/miscellaneous/create-aws-s3-bucket.md](../PostgreSQL-Learning/miscellaneous/create-aws-s3-bucket.md)

> [!IMPORTANT] Saved on path
> `/stale-storage/Softwares/home-saanvi-backups/ca-certificates`

```bash
# Root CA: valid 10 years
openssl req -x509 -new -nodes -newkey rsa:4096 -sha256 -days 3650 \
  -keyout ca.key -out ca.crt -subj "/CN=onprem-labnetwork-ca/O=Example" \
  -addext "basicConstraints=critical,CA:TRUE" \
  -addext "keyUsage=critical,keyCertSign,cRLSign"

chmod 600 ca.key
```


## Configure cockpit with SSL if required. NOT REQUIRED if using Cloudflare for domain binding
   # Useful for localhost only. When not exposing to Internet

```bash
# Step 1 - On the cockpit host: create the private key and a certificate signing request (CSR)
sudo openssl req -new -nodes -newkey rsa:2048 \
  -keyout /etc/cockpit/ws-certs.d/50-cockpit.key \
  -out /tmp/cockpit.csr \
  -subj "/CN=centos" \
  -addext "subjectAltName = DNS:centos, DNS:localhost, IP:127.0.0.1"

# Copy the CSR to the admin machine that holds ca.key and ca.crt (from the CA section above)
scp /tmp/cockpit.csr <admin-user>@<admin-machine>:~/cockpit.csr

# Step 2 - On the admin machine: sign the CSR with your CA (valid 1 year)
cat > cockpit-san.ext <<'EOF'
basicConstraints=CA:FALSE
keyUsage=critical,digitalSignature,keyEncipherment
extendedKeyUsage=serverAuth
subjectAltName=DNS:centos,DNS:localhost,IP:127.0.0.1
EOF

openssl x509 -req -in cockpit.csr \
  -CA ca.crt -CAkey ca.key -CAcreateserial \
  -days 365 -sha256 \
  -extfile cockpit-san.ext \
  -out cockpit.crt

# Verify the signed cert chains to your CA
openssl verify -CAfile ca.crt cockpit.crt

# Copy the signed cert and CA cert back to the cockpit host
scp cockpit.crt ca.crt <cockpit-user>@centos:/tmp/

# Step 3 - On the cockpit host: install the cert (leaf cert followed by CA cert as chain)
sudo sh -c 'cat /tmp/cockpit.crt /tmp/ca.crt > /etc/cockpit/ws-certs.d/50-cockpit.crt'
sudo rm -f /tmp/cockpit.csr /tmp/cockpit.crt /tmp/ca.crt

ls -l /etc/cockpit/ws-certs.d/
    root@centos:~# ls -l /etc/cockpit/ws-certs.d/
    total 20
    -rw-r--r--. 1 root root 1448 Sep 14 17:46 0-self-signed-ca.pem
    -rw-r--r--. 1 root root 1346 Sep 14 17:46 0-self-signed.cert
    -rw-------. 1 root root 1704 Sep 14 17:46 0-self-signed.key
    -rw-r--r--. 1 root root 1115 Sep 25 10:38 50-cockpit.crt
    -rw-------. 1 root root 1704 Sep 25 10:38 50-cockpit.key

# Set file permissions
sudo chown root:root /etc/cockpit/ws-certs.d/50-cockpit.*
sudo chmod 600 /etc/cockpit/ws-certs.d/50-cockpit.key
sudo chmod 644 /etc/cockpit/ws-certs.d/50-cockpit.crt

# Restart cockpit.socket
sudo systemctl stop cockpit
sudo systemctl restart cockpit.socket

# Validate certification
openssl s_client -connect localhost:9090 -showcerts

# Validate cockpit cert is trusted by your CA (run on admin machine with ca.crt)
openssl s_client -connect centos:9090 -servername centos -CAfile ca.crt </dev/null 2>/dev/null | grep "Verify return code"
# Expected: Verify return code: 0 (ok)
# Clients (browsers) must also trust ca.crt, otherwise they will still show a warning

```


# Floci: AWS emulator | Run AWS/Azure/GCP Locally for Free

- [floci-aws](https://github.com/floci-io/floci)
  - [web ui - localhost:4506](http://localhost:4506/_floci/ui)
- [floci-az](https://github.com/floci-io/floci-az)
  - [web ui - localhost:4507](http://localhost:4507/_floci/ui)
- [floci-gcp](https://github.com/floci-io/floci-gcp)
  - [health - localhost:4588](http://localhost:4588/_floci/health)

Install AWS CLI, Azure CLI & GCP CLI.

```bash
# *** Step 1: Start Floci using docker container - https://floci.io/floci/getting-started/installation/
mkdir /vm-os/floci
cd /vm-os/floci
cp ~/GitHub/Linux-Learning/Fresh-Linux-OS-Setup/floci-docker/docker-compose.yml ./

docker compose down
docker compose up -d

curl http://localhost:4566


# *** Step 2: Configure AWS CLI using Environment Variables
  # Setup virtual environment to Active/Deactivate AWS CLI
cp ~/.custom_vars /tmp/custom_vars
tee -a <<'EOF' ~/.custom_vars

floci() {
    if [[ -z "${FLOCI_ENV}" ]]; then
        export FLOCI_ENV=1

        if [[ -v AWS_ACCESS_KEY_ID ]]; then
          export ORIGINAL_AWS_ACCESS_KEY_ID=$AWS_ACCESS_KEY_ID
        fi
        if [[ -v AWS_SECRET_ACCESS_KEY ]]; then
          export ORIGINAL_AWS_SECRET_ACCESS_KEY=$AWS_SECRET_ACCESS_KEY
        fi

        export AWS_ENDPOINT_URL="http://localhost:4566"
        export AWS_DEFAULT_REGION="ap-south-1"
        export AWS_ACCESS_KEY_ID="test"
        export AWS_SECRET_ACCESS_KEY="test"

        export AZURE_STORAGE_CONNECTION_STRING="DefaultEndpointsProtocol=http;AccountName=devstoreaccount1;AccountKey=Eby8vdM02xNOcqFlqUwJPLlmEtlCDXJ1OUzFT50uSRZ6IFsuFq2UVErCz4I6tq/K1SZFPTOtr/KBHBeksoGMGw==;BlobEndpoint=http://127.0.0.1:4577/devstoreaccount1;QueueEndpoint=http://127.0.0.1:4577/devstoreaccount1-queue;TableEndpoint=http://127.0.0.1:4577/devstoreaccount1-table;"

        # GCP
        export PUBSUB_EMULATOR_HOST=localhost:4588
        export FIRESTORE_EMULATOR_HOST=localhost:4588
        export DATASTORE_EMULATOR_HOST=localhost:4588
        export STORAGE_EMULATOR_HOST=http://localhost:4588
        export SECRET_MANAGER_EMULATOR_HOST=localhost:4588
        export FIREBASE_AUTH_EMULATOR_HOST=localhost:4588
        export GOOGLE_CLOUD_PROJECT=floci-local

        # Save original prompt and prepend (floci)
        export _OLD_FLOCI_PS1="${PS1}"
        export PS1="(floci) ${PS1}"
    else
        unset FLOCI_ENV
        unset AWS_ENDPOINT_URL
        unset AWS_DEFAULT_REGION
        unset AWS_ACCESS_KEY_ID
        unset AWS_SECRET_ACCESS_KEY

        unset AZURE_STORAGE_CONNECTION_STRING

        # GCP
        unset PUBSUB_EMULATOR_HOST
        unset FIRESTORE_EMULATOR_HOST
        unset DATASTORE_EMULATOR_HOST
        unset STORAGE_EMULATOR_HOST
        unset SECRET_MANAGER_EMULATOR_HOST
        unset FIREBASE_AUTH_EMULATOR_HOST
        unset GOOGLE_CLOUD_PROJECT

        if [[ -v ORIGINAL_AWS_ACCESS_KEY_ID ]]; then
          export AWS_ACCESS_KEY_ID=$ORIGINAL_AWS_ACCESS_KEY_ID
        fi
        if [[ -v ORIGINAL_AWS_SECRET_ACCESS_KEY ]]; then
          export AWS_SECRET_ACCESS_KEY=$ORIGINAL_AWS_SECRET_ACCESS_KEY
        fi

        # Restore original prompt
        if [[ -n "${_OLD_FLOCI_PS1}" ]]; then
            export PS1="${_OLD_FLOCI_PS1}"
            unset _OLD_FLOCI_PS1
        fi
    fi
}

EOF

# --------- Test commands using AWS CLI -------------
source ~/.bashrc # import ~/.custom_vars content
floci # Active floci environment

aws sts get-caller-identity
aws s3 ls


# *** Step 3: AWS CLI Profile
cp ~/.aws/config /tmp/aws_config
tee -a <<'EOF' ~/.aws/config

[profile floci]
endpoint_url = http://localhost:4566
region = ap-south-1
output = json

EOF

# ----------------------

cp ~/.aws/credentials /tmp/aws_credentials
tee -a <<'EOF' ~/.aws/credentials

[floci]
aws_access_key_id = test
aws_secret_access_key = test

EOF

# --------- Test commands using Profile -------------
aws sts get-caller-identity --profile floci
aws s3 ls --profile floci


# *** Step 4: Verify the Setup
# S3 — create a bucket and upload a file
floci
aws s3 mb s3://backups--ajaydwivedi
echo "hello floci" | aws s3 cp - s3://backups--ajaydwivedi/hello.txt
aws s3 ls s3://backups--ajaydwivedi

# SQS — create a queue and send a message
aws sqs create-queue --queue-name orders
aws sqs send-message \
  --queue-url $AWS_ENDPOINT_URL/000000000000/orders \
  --message-body '{"event":"order.placed"}'

# DynamoDB — create a table
aws dynamodb create-table \
  --table-name Users \
  --attribute-definitions AttributeName=id,AttributeType=S \
  --key-schema AttributeName=id,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \


# *** Step 5: Use in Your Application (Python)
import boto3

s3 = boto3.client(
    "s3",
    endpoint_url="http://localhost:4566",
    region_name="us-east-1",
    aws_access_key_id="test",
    aws_secret_access_key="test",
)


# *** Step 6: Terraform with Floci - https://floci.io/floci/getting-started/terraform/


# *** Step 7: Azure emulator (floci-az) - http://localhost:4577
# Health check and UI (UI on host port 4507)
curl http://localhost:4577/_floci/health
curl -I http://localhost:4507/_floci/ui

# Azure SDK / CLI: point storage at floci-az with the well-known local account
# (SharedKey is not validated, so the public Azurite-style key works)
export AZURE_STORAGE_CONNECTION_STRING="DefaultEndpointsProtocol=http;AccountName=devstoreaccount1;AccountKey=Eby8vdM02xNOcqFlqUwJPLlmEtlCDXJ1OUzFT50uSRZ6IFsuFq2UVErCz4I6tq/K1SZFPTOtr/KBHBeksoGMGw==;BlobEndpoint=http://127.0.0.1:4577/devstoreaccount1;QueueEndpoint=http://127.0.0.1:4577/devstoreaccount1-queue;TableEndpoint=http://127.0.0.1:4577/devstoreaccount1-table;"

# Test with Azure CLI (az storage ...)
az account show
az ad signed-in-user show
az storage container create --name backups
az storage container list --output table
echo "hello floci-az" > /tmp/hello-az.txt
az storage blob upload --container-name backups --name hello.txt --file /tmp/hello-az.txt
az storage blob list --container-name backups --output table

# Python
#   from azure.storage.blob import BlobServiceClient
#   client = BlobServiceClient.from_connection_string(os.environ["AZURE_STORAGE_CONNECTION_STRING"])


# *** Step 8: GCP emulator (floci-gcp) - http://localhost:4588
# Health check and UI (UI on host port 4508 - the floci-gcp README documents no console, so this may not respond)
curl http://localhost:4588/_floci/health
curl -I http://localhost:4508

# GCP SDKs pick these up from the environment (all APIs share port 4588)
export PUBSUB_EMULATOR_HOST=localhost:4588
export FIRESTORE_EMULATOR_HOST=localhost:4588
export DATASTORE_EMULATOR_HOST=localhost:4588
export STORAGE_EMULATOR_HOST=http://localhost:4588
export SECRET_MANAGER_EMULATOR_HOST=localhost:4588
export FIREBASE_AUTH_EMULATOR_HOST=localhost:4588
export GOOGLE_CLOUD_PROJECT=floci-local

# Test with GCP CLI
gcloud auth list
gcloud config list

# Python example (Cloud Storage client honours STORAGE_EMULATOR_HOST)
#   from google.cloud import storage
#   client = storage.Client(project="local-test")
#   client.create_bucket("backups-gcp")

```


## Floci - Local AWS Emulator - Generate SSH Keys

```bash
# activate virtual env
floci
echo $AWS_DEFAULT_REGION

# create key pair for the region
aws ec2 create-key-pair --key-name mumbai-key --query KeyMaterial --output text > ~/.ssh/floci-mumbai-key.pem
chmod 600 ~/.ssh/floci-mumbai-key.pem

# use above created key-pair while creation ec2 instances
aws ec2 run-instances --image-id ami-0593d733c2fc5bd2e \
  --instance-type t2.micro --key-name mumbai-key --count 1 \
  --query 'Instances[0].[InstanceId,State.Name]' --output text

# Find instance id
aws ec2 describe-instances --filters Name=tag:Owner,Values=ajay.dwivedi2007@gmail.com \
    --query "Reservations[*].Instances[*].{Name:Tags[?Key=='Name']|[0].Value, ID:InstanceId, State:State.Name, PublicIP:PublicIpAddress, PrivateIP:PrivateIpAddress}" --output table

# Connect to created ec2 instance using key-pair
ssh -i ~/.ssh/floci-mumbai-key.pem root@172.31.0.15

# ssh to ec2 using Instance Connect (NOT WORKING)
aws ec2-instance-connect ssh --instance-id i-c51c35bda8f3059c3 --os-user ec2-user

# ssh to ec2 using AWS SSM Session Manager (NOT WORKING)
aws ssm start-session --target i-c51c35bda8f3059c3
```


# Remote Desktop using VNC - Setup VNC Server

Client - client host that will run vnc viewer
Server - server host running vnc server whose RDP is needed

```bash
# On server host, install tigervnc-server
sudo dnf install tigervnc-server

# On server host, Configure a VNC User and Password
whoami
    saanvi
vncpasswd

# On server host, Configure the VNC Service
You need to map the VNC service to a specific display port (for example, display :1, which corresponds to port 5901).

sudo cp /lib/systemd/system/vncserver@.service /etc/systemd/system/vncserver@:1.service

# Add `saanvi` as VNC user
sudo nano /etc/tigervnc/vncserver.users
:<<'VNCSERVER_USERS_CODE'
:1=saanvi
VNCSERVER_USERS_CODE

# On Server, Configure Cinnamon for VNC
mkdir ~/.vnc
nano ~/.vnc/xstartup
chmod +x ~/.vnc/xstartup

:<<'CODE_BLOCK_4_xstartup_file'
#!/bin/sh
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS
exec cinnamon-session
CODE_BLOCK_4_xstartup_file

# On server, Start & Enable the service
sudo systemctl daemon-reload
sudo systemctl enable --now vncserver@:1.service

# On server, Open firewall ports
sudo firewall-cmd --permanent --add-port=5901/tcp
sudo firewall-cmd --reload

# On server, check service status
sudo systemctl status vncserver@:1.service

    :<<'SERVICE_STATUS_COMMAND_OUTPUT'
    ● vncserver@:1.service - Remote desktop service (VNC)
        Loaded: loaded (/etc/systemd/system/vncserver@:1.service; enabled; preset: disabled)
        Drop-In: /usr/lib/systemd/system/service.d
                └─10-timeout-abort.conf
        Active: active (running) since Wed 2026-09-23 09:38:08 IST; 5min ago
    Invocation: 001eaa2394f44a4cab458d9de10871c8
        Process: 13448 ExecStartPre=/usr/libexec/vncsession-restore :1 (code=exited, status=0/SUCCESS)
        Process: 13459 ExecStart=/usr/libexec/vncsession-start :1 (code=exited, status=0/SUCCESS)
      Main PID: 13467 (vncsession)
          Tasks: 498 (limit: 38071)
        Memory: 1.2G (peak: 1.4G)
            CPU: 30.750s
        CGroup: /system.slice/system-vncserver.slice/vncserver@:1.service
                ├─13467 /usr/bin/vncsession saanvi :1
                ├─13468 xinit /etc/X11/xinit/Xsession "env XDG_SESSION_TYPE=x11 cinnamon-session-cinnamon" -- />
                ├─13477 /usr/bin/Xvnc :1 -auth /home/saanvi/.Xauthority -desktop "msi:1 (saanvi)" -fp catalogue>
                ├─13487 /usr/libexec/cinnamon-session-binary --session cinnamon
                ├─13496 dbus-launch --sh-syntax --exit-with-session
                ├─13497 /usr/bin/dbus-daemon --syslog --fork --print-pid 5 --print-address 7 --session
                ├─13536 /usr/bin/ssh-agent /bin/sh -c "exec -l /bin/bash -c \"env XDG_SESSION_TYPE=x11 cinnamon>
                ├─13687 /usr/libexec/gvfsd
                ├─13693 /usr/libexec/gvfsd-fuse /home/saanvi/.gvfs -f
                ├─13708 /usr/bin/gnome-keyring-daemon --start --components=pkcs11
                ├─13728 /usr/bin/csd-color
                ├─13729 /usr/bin/csd-print-notifications
                ├─13730 /usr/bin/csd-housekeeping
                ├─13731 /usr/bin/csd-screensaver-proxy
                ├─13732 /usr/bin/csd-a11y-settings
                ├─13733 /usr/bin/csd-keyboard
                ├─13734 /usr/bin/csd-settings-remap
                ├─13735 /usr/bin/csd-automount
                ├─13737 /usr/bin/csd-media-keys
                ├─13738 /usr/bin/csd-wacom
SERVICE_STATUS_COMMAND_OUTPUT

# On client host, connect using below address
vnc://msi:5901

# On server, disable the service if not needed
sudo systemctl stop vncserver@:1.service
sudo systemctl disable vncserver@:1.service
```



# Apache/Libre Open Office

# Other common softwares

```bash
for PKG in supertux tuxmath tuxpaint supertuxkart gimp notepadqq scratch gparted; do
  sudo apt install -y $PKG
done

# On raspberry pi
  # supertuxkart is sluggish. Install vulkan drivers, and active it
sudo apt update
sudo apt install mesa-vulkan-drivers vulkan-tools mesa-utils

glxinfo -B | grep "Device"
vulkaninfo --summary | grep "deviceName"

supertuxkart --render-driver=vulkan -w -s 1280x720

```

## Ports to open for supertuxkart

```bash
sudo ufw allow 2759/udp
sudo ufw allow 2759/tcp
sudo ufw allow 2757/udp
sudo ufw allow 2757/tcp
sudo ufw reload

sudo firewall-cmd --info-service supertuxkart
sudo firewall-cmd --add-service=supertuxkart --permanent
or
sudo firewall-cmd --add-port=2759/udp --permanent
sudo firewall-cmd --add-port=2759/tcp --permanent
sudo firewall-cmd --add-port=2757/udp --permanent
sudo firewall-cmd --add-port=2757/tcp --permanent

sudo firewall-cmd --reload
```

# GCompris
  > Use "Software" application
# Zoom
# KDiskMark
  > https://github.com/JonMagon/KDiskMark/releases
# Telegram Desktop
# Postgres & PgAdmin
  > https://medium.com/@malymohsem/say-goodbye-to-downtime-upgrade-postgresql-14-to-16-effortlessly-with-pg-upgrade-42ef4dbf8524
  > https://www.postgresql.org/download/linux/ubuntu/

```bash
sudo sh -c 'echo "deb https://apt.postgresql.org/pub/repos/apt $(lsb_release -cs)-pgdg main" > /etc/apt/sources.list.d/pgdg.list'
wget --quiet -O - https://www.postgresql.org/media/keys/ACCC4CF8.asc | sudo apt-key add -
sudo apt-get update
sudo apt-get -y install postgresql-18
sudo pg_lsclusters
sudo ufw allow 5432/tcp

# Allow access to PostgreSQL (Port 5432) from local networks only
sudo ufw allow from 192.168.0.0/16 to any port 5432 proto tcp

# check udp 1434
nc -vuz 192.168.1.6 1434

# check tcp 5432
nc -vz 192.168.1.6 5432


Conf => /etc/postgresql/18/main/postgresql.conf
HBA File => /etc/postgresql/18/main/pg_hba.conf

# Add postgres bin path to $PATH for all users
echo 'export PATH="$PATH:/usr/lib/postgresql/18/bin"' | sudo tee /etc/profile.d/postgresql18.sh
sudo chmod +x /etc/profile.d/postgresql18.sh

source /etc/profile.d/postgresql18.sh

which pg_controldata
sudo -i -u postgres which pg_controldata

# read pg_controldata file to get idea about postgres db instance
sudo -i -u postgres pg_controldata "$(psql -tAc 'show data_directory;')"
```


  > Restore sample dbs
```bash
    /PostgreSQL/14/bin> pg_restore -h localhost -d dvdrental /stale-storage/Softwares/PostgreSQL/PostgreSQL-Sample-Dbs/dvdrental.tar

    > Create role before restore of forumdb
      > https://github.com/PacktPublishing/Learn-PostgreSQL-Second-Edition/tree/main/setup

    ~/Github> sudo -u postgres psql
    postgres=> select version();
    postgres=> \c postgres
    postgres=> create role luca with login password  'LearnPostgreSQL' connection limit 1;
    postgres=> create role enrico with login password 'LearnPostgreSQL';
    postgres=> CREATE ROLE forum WITH LOGIN PASSWORD 'LearnPostgreSQL';
    postgres=> CREATE DATABASE forumdb WITH OWNER forum;
    postgres=> \c forumdb
    postgres=> SET ROLE TO forum;
    postgres=> CREATE SCHEMA forum AUTHORIZATION forum;
    postgres=> SET default_tablespace = '';
    postgres=> SET default_table_access_method = heap;


    /PostgreSQL/14/bin> pg_restore -h localhost -d forumdb /stale-storage/Softwares/PostgreSQL/PostgreSQL-Sample-Dbs/forumdb.tar


  > Add new tablespace
```

# PowerShell
# ps modules
  > dbatools
  > sqlserver
  > importexcel
# mssql-cli
# sql server client tools
  > https://learn.microsoft.com/en-us/sql/linux/sql-server-linux-setup-tools?view=sql-server-ver16&tabs=redhat-install
# Office VPN
# FileZilla
# Remmina
# HTop
# sysstat for iostat

# ffmpeg - Video Decoding tool
  ``` ffmpeg -i tutorial-video.mp4 -i videoplayback.mp3 -c:v copy -c:a aac -strict experimental -map 0:v:0 -map 1:a:0 "Vim-tutorial-for-beginners.mp4" ```
# Configure softwares for resume github repo
# XRdp
# 7Zip
# Remove orca - Screen Reader
# Setup startup applications
# Preload - Make frequent used apps

# Install Media Codecs
  > sudo apt install ubuntu-restricted-extras
    > accept EULA

# Avoid setting up Autologin for user as it causes issues with Ring Buffer pam authentication

# Hide/Disable user from showing up on Login Screen of Desktop Manager (lightdm - Cinnamon)
```bash
# Find active Display Manager
systemctl status display-manager

## In below example, its `gdm.service`
    root@centos:~#  systemctl status display-manager
    ● gdm.service - GNOME Display Manager
        Loaded: loaded (/usr/lib/systemd/system/gdm.service; enabled; preset: enabled)
        Active: active (running) since Tue 2026-09-22 17:19:34 IST; 3h 23min ago
    Invocation: 6841d9a05ed4408eadea434914202ac4
      Main PID: 1367 (gdm)
          Tasks: 4 (limit: 29437)
        Memory: 3.2M (peak: 4.3M)
            CPU: 31ms
        CGroup: /system.slice/gdm.service
                └─1367 /usr/sbin/gdm

    Sep 22 17:19:34 centos systemd[1]: Starting gdm.service - GNOME Display Manager...
    Sep 22 17:19:34 centos systemd[1]: Started gdm.service - GNOME Display Manager.

## In below example, its `lightdm.service`
    root@msi:~# systemctl status display-manager
    ● lightdm.service - Light Display Manager
        Loaded: loaded (/usr/lib/systemd/system/lightdm.service; enabled; preset: enabled)
        Drop-In: /usr/lib/systemd/system/service.d
                └─10-timeout-abort.conf
        Active: active (running) since Tue 2026-09-22 20:43:38 IST; 1min 29s ago
    Invocation: bbb28305b18d4bb482d4fc8bc691628b
          Docs: man:lightdm(1)
      Main PID: 1270 (lightdm)
          Tasks: 20 (limit: 38071)
        Memory: 385.3M (peak: 473.5M)
            CPU: 3.528s
        CGroup: /system.slice/lightdm.service
                ├─1270 /usr/sbin/lightdm
                └─1308 /usr/libexec/Xorg :0 -seat seat0 -auth /run/lightdm/root/:0 -nolisten tcp vt1 -novtswitch -core -noreset

    Sep 22 20:43:38 msi systemd[1]: Starting lightdm.service - Light Display Manager...
    Sep 22 20:43:38 msi systemd[1]: Started lightdm.service - Light Display Manager.
    Sep 22 20:43:44 msi lightdm[2887]: pam_unix(lightdm-greeter:session): session opened for user lightdm(uid=979) by (uid=0)
    Sep 22 20:44:22 msi lightdm[3094]: gkr-pam: unable to locate daemon control file
    Sep 22 20:44:22 msi lightdm[3094]: gkr-pam: stashed password to try later in open session
    Sep 22 20:44:23 msi lightdm[3094]: pam_unix(lightdm:session): session opened for user saanvi(uid=1000) by saanvi(uid=0)
    Sep 22 20:44:23 msi lightdm[3094]: gkr-pam: gnome-keyring-daemon started properly and unlocked keyring

# Configure Hide Users via `AccountService`
Create or edit user override files in /var/lib/AccountsService/users/ for all users that should be hidden.

sudo bash -c 'echo -e "[User]\nSystemAccount=true" > /var/lib/AccountsService/users/anant'
sudo bash -c 'echo -e "[User]\nSystemAccount=true" > /var/lib/AccountsService/users/ansible'
sudo bash -c 'echo -e "[User]\nSystemAccount=true" > /var/lib/AccountsService/users/rhel'
sudo bash -c 'echo -e "[User]\nSystemAccount=true" > /var/lib/AccountsService/users/ubuntu'


restart now

sudo ls -l /var/lib/AccountsService/users/

In below example, saanvi is user to be used Actively, whereas anant is to be hidden on Login Screen
    root@msi:~# ls -l /var/lib/AccountsService/users/
    total 8
    -rw-------. 1 root root  26 Sep 21 21:20 ansible
    -rw-------. 1 root root 186 Sep 21 20:37 saanvi
    root@msi:~# cat /var/lib/AccountsService/users/ansible 
    [User]
    SystemAccount=true

    root@msi:~# 
    root@msi:~# cat /var/lib/AccountsService/users/saanvi 
    [org.freedesktop.DisplayManager.AccountsService]
    BackgroundFile='/usr/share/backgrounds/gnome/blobs-l.svg'

    [User]
    Session=
    XSession=cinnamon
    Icon=/home/saanvi/.face
    SystemAccount=false
    root@msi:~# 
```

# NOT-ON-DESKTOP OS ---- Install LightDM Desktop Manager on Ubuntu Server if Desired
```bash
sudo su -
apt update && apt install lightdm -y

apt list --installed | grep lightdm
dpkg -l | grep lightdm
    root@ubuntu24:~# apt list --installed | grep lightdm

    WARNING: apt does not have a stable CLI interface. Use with caution in scripts.

    liblightdm-gobject-1-0/noble,now 1.30.0-0ubuntu14 arm64 [installed,automatic]
    lightdm/noble,now 1

# Select LightDM as Default display manager
sudo dpkg-reconfigure lightdm
sudo systemctl enable lightdm --now

```

# Remove Password Keyrings
  > https://linuxconfig.org/how-to-disable-keyring-popup-on-ubuntu

# Install missing dependencies
  sudo apt-get install -f

# Install Kolibri on Ubuntu
  > https://learningequality.org/kolibri/download/

sudo systemctl status kolibri



#Videos to Watch
  # 20 Things You MUST DO After Installing Ubuntu (Right Now!)
    # https://www.youtube.com/watch?v=GrI5c9PXS5k
  # 23 Things You MUST DO After Installing NEW Ubuntu | Ubuntu 23.10
    # https://www.youtube.com/watch?v=YFQTSkqXf3I

# Create softlinks for Study Videos
```
cd ~

ln -s "/stale-storage/GitHub"
ln -s "/stale-storage/Personal"
ln -s "/stale-storage/Recreation-Zone"
ln -s "/stale-storage/share"
ln -s "/stale-storage/Softwares"

mkdir Study-Videos
cd Study-Videos
ln -s "/stale-storage/Study-Zone/Linux/Complete Linux Bash Shell Scripting with Real Life Examples"
ln -s "/stale-storage/Study-Zone/SQL Server/BrentOzar-Recordings"
ln -s "/stale-storage/Study-Zone/SQL Server/SQLSkills.com-Recording"
ln -s "/stale-storage/Study-Zone/Python/Complete Python Bootcamp"
ln -s "/stale-storage/Study-Zone/Python/Udemy - python-and-django-full-stack-web-developer-bootcamp"
ln -s "/stale-storage/Study-Zone/Python/Udemy - Django Core A Reference Guide to Core Django Concepts"
ln -s "/stale-storage/Study-Zone/Python/Rest API with Django Framework"
ln -s "/stale-storage/Study-Zone/Python/Intermediate Python Programming Course.mp4"
ln -s "/stale-storage/Study-Zone/Virtualization/Docker and Kubernetes The Complete Guide"
```

# Install yt-dlp for Video Downloader
https://github.com/yt-dlp/yt-dlp/wiki/Installation

wget https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp -O ~/.local/bin/yt-dlp
chmod a+rx ~/.local/bin/yt-dlp  # Make executable

yt-dlp -U

https://github.com/yt-dlp/yt-dlp?tab=readme-ov-file#usage-and-options


# Games to install
  # https://apps.kde.org/en-gb/categories/games/

## Language Learning (letters)
sudo apt install -y klettres

## Paint
sudo apt install -y kolourpaint

## Clone of Bomberman
sudo apt install -y granatier

## Clone of Packman
sudo apt install -y kapman

## KGoldrunner - Similar to Tobi on the Run
sudo apt install -y kgoldrunner

# TuxMath Server
sudo ss -tunap | grep tuxmath

# Check port (check connectivity on port)
nc -vz 192.168.1.6 4779

  :<<'COMMAND_OUTPUT'
(base) ----- [2025-Jan-11 19:32:29] saanvi@ryzen9 (Linux-Learning)
|------------$ sudo ss -tunap | grep tuxmath

udp   UNCONN     0      0                                  0.0.0.0:4779             0.0.0.0:*     users:(("tuxmath",pid=130513,fd=22))
tcp   LISTEN     0      5                                  0.0.0.0:4779             0.0.0.0:*     users:(("tuxmath",pid=130513,fd=21))
tcp   ESTAB      0      0                              192.168.1.6:4779         192.168.1.6:55118 users:(("tuxmath",pid=130513,fd=24))
tcp   ESTAB      0      0                              192.168.1.6:55118        192.168.1.6:4779  users:(("tuxmath",pid=130513,fd=23))

COMMAND_OUTPUT

# Install network related tools
sudo apt install -y net-tools

# Python in VSCode, Set indent to 2 spaces
> Ctrl + Shift + P
> Preferences: Open User Settings (JSON)
> Type following python specific block within curly braces

```json
"[python]": {
    "editor.tabSize": 2,
    "editor.insertSpaces": true,
    "editor.detectIndentation": false
}
```

# Python in VSCode, set python to venv python
> Ctrl + Shift + P
> Python: Select Interpreter
> Set path to /home/saanvi/.venv/bin/python

# Python in VSCode, assign F5 shortcut for Python file for action "Run Python File in Terminal"
> Ctrl + Shift + P
> Preferences: Open Keyboard Shortcuts (JSON)
> Paste the following block inside the square brackets [] of your keybindings.json file
```json
{
    "key": "f5",
    "command": "python.execInTerminal",
    "when": "editorLangId == 'python' && editorTextFocus"
}

```

# Common automation commands
- `awk` - https://github.com/sre-infra-labs/Linux-Learning/blob/main/Fundamentals/using-awk.sh
- `cut and sort` - https://github.com/sre-infra-labs/Linux-Learning/blob/main/Fundamentals/using-cut-and-sort.sh
- `xargs` - https://github.com/sre-infra-labs/Linux-Learning/blob/main/Fundamentals/using-xargs.sh
- `find` - https://github.com/sre-infra-labs/Linux-Learning/blob/main/Fundamentals/using-find.sh
- `sed` - https://github.com/sre-infra-labs/Linux-Learning/blob/main/Fundamentals/using-sed.sh
- read logs - https://github.com/sre-infra-labs/Linux-Learning/blob/main/Fundamentals/logging.sh
- `jq` - https://github.com/sre-infra-labs/Linux-Learning/blob/main/Fundamentals/json-processor-jq.md
- `grep` - https://github.com/sre-infra-labs/Linux-Learning/blob/main/Fundamentals/grep-regular-expressions.sh
- `grep` - https://github.com/sre-infra-labs/Linux-Learning/blob/main/Fundamentals/understanding-grep-&-regular-expressions.sh
- `tr` - https://github.com/sre-infra-labs/Linux-Learning/blob/main/Fundamentals/using-tr.sh
- redirection - https://github.com/sre-infra-labs/Linux-Learning/blob/main/Fundamentals/understanding-redirection.sh
- piping - https://github.com/sre-infra-labs/Linux-Learning/blob/main/Fundamentals/understanding-piping.sh
- 
