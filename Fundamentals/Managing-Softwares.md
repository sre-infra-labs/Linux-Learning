# Managing Softwares

## Installing Softwares from Source Packages

- Softwares can be delivered in a compressed tar ball (an archive that is compressed with the `tar` utility)
- This may contain a setup script, or just source files
- To get this on your computer, you need to install it, which often involves compiling
- Compiling makes software ready to run on a specific platform
- The disadvantage: There is no central registration on your machine of software that was installed this way.

## Understanding Software Packages

- A Package is a tar ball with something in addition
  - A script to copy files to the right location
  - A database to keep track of what is installed
- Packages typically focus on the software they want to install, and use dependencies for related software packages
- That means the dependency needs to be installed before you can install the package
- With a result that can be a real dependency hell
- RPM is the standard package format in Red Hat, DEB is the standard package format in Ubuntu

## Understanding Libraries

- Libraries make working with software easier
- They provide common functionality that may be used by multiple packages
- Some libraries are specific
- Some libraries are more generic
- And there is `libc`, the C-Library that provides all of the common functions in the Linux operating system
- When installing software packages, libraries are installed as dependencies

## Working with Software Managers

- Software Managers were developed to fix the dependency problems
- They do so by working with repositories
- Repositories typically are on-line resources where packages are stored
- Before installing a package, the software manager analyzes the dependencies and will try to fetch the dependencies from the repositories
- Repositories are provided by the Linux distribution, or software vendors, or you may create your own
- Common software managers are `yum/dnf` and `apt`

### Get repos installed

```bash
dnf repolist
```

### Check existing gpg keys

```bash
rpm -q --queryformat "%{SUMMARY}\n" $(rpm -q gpg-pubkey)
rpm -q gpg-pubkey
rpm -qi <gpg-pubkey-fd431d51-4ae0493b>
rpm -q openssh
rpm -q postgresql18
```

### Validate an already downloaded package signature

```bash
dnf download httpd
    Updating Subscription Management repositories.
    Last metadata expiration check: 2:14:18 ago on Fri 04 Dec 2026 08:00:22 AM IST.
    httpd-2.4.63-13.el10_2.8.x86_64.rpm

rpm -K httpd-2.4.63-13.el10_2.8.x86_64.rpm -v
    httpd-2.4.63-13.el10_2.8.x86_64.rpm: digests signatures OK
```

### Enable extra repos in RHEL

```bash
sudo dnf install \
https://dl.fedoraproject.org/pub/epel/epel-release-latest-9.noarch.rpm

sudo dnf install snapd -y
sudo dnf install tldr -y
```

## Managing Packages with yum/dnf

- `yum` is used in older versions of Red Hat, the yum backend has recently been replaced with `dnf`
- `dnf` is the preferred tool in current RHEL versions, but as of now `dnf` and `yum` are basically the same
  - Both commands are a symbolic link to the same binary
- `dnf` uses repositories that are in `/etc/yum.repos.d`
- The command was written to be intuitive
  - `dnf install`
  - `dnf search`
  - `dnf remove`
- `dnf` allows working with package groups to make installation of specific functionality easy
  - `dnf group list`
  - `dnf group install`
- Yum Modules provide a way to install different versions of packages, including all of the required dependencies
  - `yum module install container-tools`
- Finding the right package may be a challenge, but there's `dnf provides` to fix that: `dnf provides */selinux`
- And `dnf history` allows you to undo changes after installing packages
- Finding the right package may be a challenge, but there's `dnf whatprovides` to fix that: `dnf whatprovides */httpd`

## Understanding apt

- `apt` is the Ubuntu-equivalent of `yum`
- `apt` is a newer replacement of older utilities like `apt-cache` and `apt-get`
- Like yum, apt was developed to work with packages in an intuitive way
- `apt` repositories are defined in `/etc/apt/sources.list`
- Use `sudo apt search filename` to search for packages containing a specific file
- First, make sure that the local list of packages is updated to the most recent version of packages using `apt update`
- Use `apt search` to search for packages
- Use `apt list --installed` to get installed packages

```bash
sudo apt list --installed | grep cow
```

- Use `apt install` to install packages
  - If a package contains a service, it will be started and enabled automatically
- Use `apt upgrade` to upgrade packages
- Sometimes packages are installed as dependencies, but no longer required. Use `apt autoremove` to remove them
- Use `sudo apt-cache search filename` to search for packages containing a specific file

```bash
sudo apt-cache search nmap
```

## Understanding rpm

- The `rpm` command should not be used for package installation anymore
- It is still useful to work with the RPM database, and allows you to do package queries
  - `rpm -qf /my/file` will tell you which package a file is from
  - `rpm -ql mypackage` queries the database to list package contents
- To query the package file instead of the package contents, add a `p` to the options
  - `rpm -qpc mypackage.rpm` lists configuration files in a downloaded package file
  - `rpm -qp --scripts mypackage.rpm` shows scripts that may be present in a package

## Kernel Updates

- Update means, save package name, but never version.
- Kernel modules are never upgraded, rather always installed with new version side by side
- Kernels are multiple installed at same time.

## Commands Reference

### List installed packages

```bash
dnf list --installed
rpm -qa
apt list --installed
```

### Check a particular package

```bash
rpm -ql httpd
```

### List all configuration files

```bash
rpm -qlc httpd
```

### Get package for a configuration file

```bash
rpm -qf /etc/hosts
rpm -qf /etc/locale.conf
```

### Verify changes on a packaged generated file since package installation (`man 8 rpm`)

```bash
rpm -V openssh-server
```

### What other packages are dependent on httpd

```bash
rpm -q --whatrequires httpd
```

### Query for package information

```bash
rpm -qi httpd
```

### Show scripts attached for execution with httpd package transaction

```bash
rpm -q --scripts httpd | less
```

### Get change log for package (created by Packager)

```bash
rpm -q --changelog httpd | less
```

### Install from package

```bash
sudo rpm -ivh emacs-auctex-12.3-2.el9.noarch.rpm
```

### Extract help of rpm for "ivh" options

```bash
rpm --help | grep -E '^\s*-([ivh])'
```

### Display shared library dependencies of a binary using `ldd`

```bash
which passwd
whatis ldd

ldd $(which passwd)
```

```text
|------------$ ldd $(which passwd)
        linux-vdso.so.1 (0x00007fff441e6000)
        libpam.so.0 => /lib/x86_64-linux-gnu/libpam.so.0 (0x00007d15b06e6000)
        libpam_misc.so.0 => /lib/x86_64-linux-gnu/libpam_misc.so.0 (0x00007d15b06df000)
        libaudit.so.1 => /lib/x86_64-linux-gnu/libaudit.so.1 (0x00007d15b06b1000)
        libselinux.so.1 => /lib/x86_64-linux-gnu/libselinux.so.1 (0x00007d15b0684000)
        libc.so.6 => /lib/x86_64-linux-gnu/libc.so.6 (0x00007d15b0400000)
        libcap-ng.so.0 => /lib/x86_64-linux-gnu/libcap-ng.so.0 (0x00007d15b067a000)
        libpcre2-8.so.0 => /lib/x86_64-linux-gnu/libpcre2-8.so.0 (0x00007d15b0366000)
        /lib64/ld-linux-x86-64.so.2 (0x00007d15b072f000)
```

### Search for packages

```bash
sudo yum search nmap
sudo yum provides */nmap
```

### Search package through manager

```bash
sudo yum search seinfo
```

### If normal search does not work, then try search in package files

```bash
sudo yum provides */seinfo
sudo yum provides */seinfo
```

### Get more info about a package

```bash
sudo yum info setools-console
```

### Package history (undo / redo)

```bash
sudo yum history
sudo dnf history undo 13
sudo dnf history redo 13
```

### Upgrade packages

```bash
sudo yum upgrade
```

### Get groups of packages

```bash
sudo yum group list
```

### Install group of packages

```bash
sudo yum group install "system Tools"
```

### Find the package the `ifconfig` file is part of

```bash
sudo rpm -qf $(which ifconfig)
    # net-tools-2.0-0.71.20160912git.fc41.x86_64
```

### Find all files for a package

```bash
sudo rpm -ql net-tools | grep bin
```

```text
    /usr/bin/netstat
    /usr/sbin/arp
    /usr/sbin/ether-wake
    /usr/sbin/ifconfig
    /usr/sbin/ipmaddr
    /usr/sbin/iptunnel
    /usr/sbin/mii-diag
    /usr/sbin/mii-tool
    /usr/sbin/nameif
    /usr/sbin/plipconfig
    /usr/sbin/route
    /usr/sbin/slattach
```

### Download a sample external rpm package, and check configuration files in it

```bash
curl https://rpmfind.net/linux/centos-stream/10-stream/AppStream/x86_64/os/Packages/virtio-win-1.9.44-1.el10.noarch.rpm --output ./Downloads/virtio-win-1.9.44-1.el10.noarch.rpm
ls ./Downloads/*rpm
rpm -qpc ./Downloads/virtio-win-1.9.44-1.el10.noarch.rpm
```

### Check entire content of the package

```bash
rpm -qpl ./Downloads/virtio-win-1.9.44-1.el10.noarch.rpm
```

### Check for any installation script in package

```bash
rpm -qp --scripts ./Downloads/virtio-win-1.9.44-1.el10.noarch.rpm
```

### What updates are available for installed packages

```bash
sudo cat /etc/os-release

sudo dnf check-update
sudo dnf list updates
sudo dnf upgrade --assumeno

sudo apt list --upgradable
```

### What updates are available (RHEL)

```bash
sudo dnf updateinfo --summary
```

```text
    Updating Subscription Management repositories.
    Last metadata expiration check: 3:42:22 ago on Mon 02 Nov 2026 05:48:37 AM IST.
    Updates Information Summary: available
        29 Security notice(s)
            1 Critical Security notice(s)
            22 Important Security notice(s)
            6 Moderate Security notice(s)
        9 Bugfix notice(s)
```

### Give me only critical security updates ([CVE reference](https://www.cve.org/))

```bash
sudo dnf -q updateinfo list --security | grep 'Critical/Sec.'
```

### Give me only critical & important security updates ([CVE reference](https://www.cve.org/))

```bash
sudo dnf -q updateinfo list --security | grep -E 'Critical/Sec\.|Important/Sec\.'
```

### Get security advisories to patch ([CVE reference](https://www.cve.org/))

```bash
sudo su -
HOT=$(dnf -q updateinfo list --security \
  | awk '/Critical\/Sec\.|Important\/Sec\./ {print $1}' \
  | sort -u | paste -sd,)
echo "Advisories to patch: $HOT"

# Get details of advisories to patch
dnf updateinfo info --advisory=$HOT

# Patch by advisories
dnf update --advisory=$HOT
```

### What updates are available (Ubuntu)

```bash
sudo apt list --upgradable
sudo /usr/lib/update-notifier/update-motd-updates-available
```

### Update a particular package

```bash
dnf update httpd
```

### Install only security updates

```bash
dnf update --security
```

### Check kernel content (RHEL)

```bash
ls -l /lib/modules
```

### Get current kernel

```bash
uname -r
```

### Update kernel

```bash
dnf update kernel
apt update && apt upgrade linux-image-generic
```

### To remove a kernel (Ubuntu)

```bash
dpkg -l | grep linux-image
```

```text
    root@ubuntu24:~# dpkg -l | grep linux-image
    ii  linux-image-6.8.0-101-generic         6.8.0-101.101                                    arm64        Signed kernel image generic
    ii  linux-image-6.8.0-139-generic         6.8.0-139.139                                    arm64        Signed kernel image generic
    ii  linux-image-generic                   6.8.0-139.139                                    arm64        Generic Linux kernel image
    root@ubuntu24:~#
    root@ubuntu24:~# uname -r
    6.8.0-139-generic
```

### List kernels (RHEL)

```bash
dnf list kernel
```

```text
    root@centos:~# dnf list kernel
    Last metadata expiration check: 0:21:29 ago on Tue 22 Sep 2026 04:56:57 PM IST.
    Installed Packages
    kernel.aarch64                                           6.12.0-264.el10                                           @anaconda
    kernel.aarch64                                           6.12.0-266.el10                                           @baseos
    kernel.aarch64                                           6.12.0-267.el10                                           @baseos
    root@centos:~# 
    root@centos:~# uname -r
    6.12.0-266.el10.aarch64
    root@centos:~# 
```

```bash
uname -r
```

```text
    root@centos:~# uname -r
    6.12.0-267.el10.aarch64
```

### Purge a kernel (Ubuntu)

```bash
apt purge linux-image-6.8.0-101-generic
```

```text
    root@ubuntu24:~# apt purge linux-image-6.8.0-101-generic
    Reading package lists... Done
    Building dependency tree... Done
    Reading state information... Done
    The following packages were automatically installed and are no longer required:
      libcmark0.30.2 libfwupd2 libgusb2 tldr-hs
    Use 'apt autoremove' to remove them.
    The following packages will be REMOVED:
      linux-image-6.8.0-101-generic*
    0 upgraded, 0 newly installed, 1 to remove and 0 not upgraded.
    After this operation, 18.4 MB disk space will be freed.
    Do you want to continue? [Y/n] Y
    (Reading database ... 135059 files and directories currently installed.)
    Removing linux-image-6.8.0-101-generic (6.8.0-101.101) ...
    I: /boot/vmlinuz.old is now a symlink to vmlinuz-6.8.0-139-generic
    I: /boot/initrd.img.old is now a symlink to initrd.img-6.8.0-139-generic
    /etc/kernel/postrm.d/initramfs-tools:
    update-initramfs: Deleting /boot/initrd.img-6.8.0-101-generic
    /etc/kernel/postrm.d/zz-update-grub:
    Sourcing file `/etc/default/grub'
    Generating grub configuration file ...
    Found linux image: /boot/vmlinuz-6.8.0-139-generic
    Found initrd image: /boot/initrd.img-6.8.0-139-generic
    Warning: os-prober will not be executed to detect other bootable partitions.
    Systems on them will not be added to the GRUB boot configuration.
    Check GRUB_DISABLE_OS_PROBER documentation entry.
    Adding boot menu entry for UEFI Firmware Settings ...
    done
    (Reading database ... 135055 files and directories currently installed.)
    Purging configuration files for linux-image-6.8.0-101-generic (6.8.0-101.101) ...
    rmdir: failed to remove '/lib/modules/6.8.0-101-generic': Directory not empty
    root@ubuntu24:~# 
```

### Remove a kernel (RHEL)

```bash
dnf remove kernel-6.12.0-264.el10
```

```text
    root@centos:~# dnf remove kernel-6.12.0-264.el10
    Dependencies resolved.
    ============================================================================================================================
    Package                   Architecture               Version                            Repository                    Size
    ============================================================================================================================
    Removing:
    kernel                    aarch64                    6.12.0-264.el10                    @anaconda                      0

    Transaction Summary
    ============================================================================================================================
    Remove  1 Package

    Freed space: 0  
    Is this ok [y/N]: y
    Running transaction check
    Transaction check succeeded.
    Running transaction test
    Transaction test succeeded.
    Running transaction
      Preparing        :                                                                                                    1/1
      Erasing          : kernel-6.12.0-264.el10.aarch64                                                                     1/1

    Removed:
      kernel-6.12.0-264.el10.aarch64

    Complete!
    root@centos:~#
```

### Verify remaining kernels

```bash
dnf list kernel
```

```text
    root@centos:~# dnf list kernel
    Last metadata expiration check: 0:31:44 ago on Tue 22 Sep 2026 04:56:57 PM IST.
    Installed Packages
    kernel.aarch64                                            6.12.0-266.el10                                            @baseos
    kernel.aarch64                                            6.12.0-267.el10                                            @baseos
    root@centos:~#
```

```bash
dpkg -l | grep linux-image
```

```text
    root@ubuntu24:~# dpkg -l | grep linux-image
    ii  linux-image-6.8.0-139-generic         6.8.0-139.139                                    arm64        Signed kernel image generic
    ii  linux-image-generic                   6.8.0-139.139                                    arm64        Generic Linux kernel image
```

## Live Kernel Patch

- If your system has a kernel that is susceptible to security issue, then Red Hat may provide live kernel patch for it if possible.

```bash
dnf install kpatch
kpatch list
dnf list kpatch-patch*

dnf install "kpatch-patch = $(uname -r)"
```

### Get list of changes inside a patch

```bash
uname -r
rpm -q --changelog kernel-$(uname -r)
rpm -q --changelog kpatch-patch-$(uname -r)
```

## Pre-staging Updates Before a Maintenance Window

- Means, don't install the updates, just download them to cache

```bash
dnf update --downloadonly
```

- Now, install the packages present in cache

```bash
dnf update --cacheonly
# or
dnf upgrade
```

## Automatic Updates

- For automatic updates (NOT recommended)

```bash
dnf install dnf-automatic
```

## Red Hat Security Advisories

- Red Hat Security Advisories: <https://access.redhat.com/security/security-updates/>
- This helps us figure out found & fixed critical vulnerability & Exposures (CVE).
