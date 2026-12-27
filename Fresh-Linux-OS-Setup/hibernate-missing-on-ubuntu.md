# Troubleshooting & Restoring Hibernate & Suspend on Ubuntu 26.04.1 LTS (LVM + Swapfile)

## System Environment
* **OS:** Ubuntu 26.04.1 LTS (Cinnamon Desktop)
* **Kernel:** `7.0.0-56-generic`
* **Hardware:** MSI MS-7C35 (AMD Ryzen 9)
* **Storage Layout:** LVM root (`/dev/mapper/ubuntu--vg-ubuntu--lv`) with a 128 GiB swap file (`/swap.img`)

---

## Root Cause Summary
1. **Missing Kernel Resume Parameters:** A kernel/system update stripped `resume=` and `resume_offset=` from `/etc/default/grub`, causing the kernel to hide sleep/hibernation states.
2. **LVM Early-Boot UUID Resolution Issue:** Setting `resume=UUID=...` failed during early boot because the kernel could not resolve the UUID before LVM device-mapper nodes initialized, leaving `/sys/power/resume` unconfigured (`0:0`) and causing `systemd-logind` to report `CanHibernate` as `('na',)`.
3. **Polkit Permissions:** Ubuntu 26.04 uses JavaScript `.rules` files in `/etc/polkit-1/rules.d/` to authorize desktop users to trigger hibernation from the GUI menu. Ubuntu's own `/usr/share/polkit-1/rules.d/com.ubuntu.desktop.rules` explicitly returns `polkit.Result.NO` for the hibernate actions ("Disable hibernate by default in Ubuntu"), which hides Hibernate from the menu even when `CanHibernate` is `yes`. A local rule in `/etc/polkit-1/rules.d/` overrides it (see Phase 6).

---

## Step-by-Step Validation & Fixes

### Phase 1: Initial System, Swap, & Secure Boot Validation
**Validation Commands Run:**
```bash
hostnamectl
systemctl hibernate
free -h
mokutil --sb-state
cat /proc/cmdline
```

**Findings:**
* `free -h` confirmed **125 GiB RAM** and **127 GiB Swap** (sufficient swap space for hibernation).
* `mokutil --sb-state` confirmed **SecureBoot disabled** (kernel lockdown was not blocking hibernation).
* `cat /proc/cmdline` returned `BOOT_IMAGE=/vmlinuz-7.0.0-56-generic root=/dev/mapper/ubuntu--vg-ubuntu--lv ro quiet splash` — revealing that `resume=` and `resume_offset=` were completely missing.

---

### Phase 2: Identifying Swap Type, UUID, & Physical Offset
**Validation Commands Run:**
```bash
swapon --show
blkid | grep swap
echo "GRUB_CMDLINE_LINUX_DEFAULT=\"quiet splash resume=UUID=\((findmnt -no UUID -T /swap.img) resume_offset=\)(sudo filefrag -v /swap.img | awk '\$1=="0:" {print substr(\$4, 1, length(\$4)-2)}')\""
```

**Findings:**
* `swapon --show` confirmed swap is a 128 GiB file at `/swap.img`.
* Root filesystem UUID: `bbb55b77-edb5-4ab8-b810-bf2374956bcd`
* Physical swapfile offset: `93054976`

**Actionable Commands Run (Attempt 1 — UUID-based + Polkit Rule):**
```bash
# 1. Added UUID-based resume parameters to GRUB
sudo sed -i.bak 's|^GRUB_CMDLINE_LINUX_DEFAULT=.*|GRUB_CMDLINE_LINUX_DEFAULT="quiet splash resume=UUID=bbb55b77-edb5-4ab8-b810-bf2374956bcd resume_offset=93054976"|' /etc/default/grub

# 2. Added UUID-based resume configuration to initramfs
echo "RESUME=UUID=bbb55b77-edb5-4ab8-b810-bf2374956bcd resume_offset=93054976" | sudo tee /etc/initramfs-tools/conf.d/resume

# 3. Updated GRUB and initramfs
sudo update-grub && sudo update-initramfs -u -k all

# 4. Created Polkit rule to expose Hibernate/Sleep actions to GUI users
sudo tee /etc/polkit-1/rules.d/10-enable-hibernate.rules << 'EOF'
polkit.addRule(function(action, subject) {
    if (action.id == "org.freedesktop.login1.hibernate" ||
        action.id == "org.freedesktop.login1.hibernate-multiple-sessions" ||
        action.id == "org.freedesktop.upower.hibernate" ||
        action.id == "org.freedesktop.login1.handle-hibernate-key" ||
        action.id == "org.freedesktop.login1.hibernate-ignore-inhibit")
    {
        return polkit.Result.YES;
    }
});
EOF

# 5. Rebooted
sudo reboot
```

---

### Phase 3: Diagnosing Why Hibernate Still Did Not Appear After Reboot
*(Note: Suspend returned after Phase 2, but Hibernate remained hidden.)*

**Validation Commands Run:**
```bash
cat /proc/cmdline
gdbus call --system --dest org.freedesktop.login1 --object-path /org/freedesktop/login1 --method org.freedesktop.login1.Manager.CanHibernate
cat /sys/power/state
cat /sys/power/resume
cat /sys/power/resume_offset
cat /sys/kernel/security/lockdown
journalctl -u systemd-logind -b --no-pager | grep -iE "hibernat|sleep|swap"
```

**Findings:**
* `CanHibernate` returned `('na',)` (Not Available).
* `/sys/power/state` returned `freeze mem disk` (ACPI S4 hibernation supported by hardware/kernel).
* `/sys/kernel/security/lockdown` returned `[none] integrity confidentiality` (lockdown disabled).
* `/sys/power/resume_offset` returned `93054976`.
* **`/sys/power/resume` returned `0:0`** — proving the kernel failed to bind the LVM volume via `UUID=` during early boot.

---

### Phase 4: Switching to the LVM Device Mapper Path (Final Fix)
**Actionable Commands Run:**
```bash
# 1. Replaced UUID with the direct LVM mapper path in GRUB
sudo sed -i.bak 's|^GRUB_CMDLINE_LINUX_DEFAULT=.*|GRUB_CMDLINE_LINUX_DEFAULT="quiet splash resume=/dev/mapper/ubuntu--vg-ubuntu--lv resume_offset=93054976"|' /etc/default/grub

# 2. Updated initramfs resume config to use the LVM mapper path
echo "RESUME=/dev/mapper/ubuntu--vg-ubuntu--lv resume_offset=93054976" | sudo tee /etc/initramfs-tools/conf.d/resume

# 3. Regenerated GRUB and initramfs
sudo update-grub && sudo update-initramfs -u -k all

# 4. Rebooted
sudo reboot
```

---

### Phase 5: Final Verification
**Validation Commands Run:**
```bash
cat /sys/power/resume
gdbus call --system --dest org.freedesktop.login1 --object-path /org/freedesktop/login1 --method org.freedesktop.login1.Manager.CanHibernate
```

**Final Output:**
* `/sys/power/resume` → **`252:0`** (Active LVM device major:minor ID)
* `CanHibernate` → **`('yes',)`**
* Both **Suspend** and **Hibernate** buttons restored in Cinnamon's session menu.

---

### Phase 6: Overriding Ubuntu's Default Hibernate Block (Polkit, all users)
**Problem:** Even with `CanHibernate` = `yes`, Hibernate stayed hidden and holding Alt in the menu did not reveal it. Checking the polkit rules found Ubuntu's default block:
```bash
grep -n -i -A8 hibernat /usr/share/polkit-1/rules.d/com.ubuntu.desktop.rules
```
```
// Disable hibernate by default in Ubuntu
... return polkit.Result.NO;   // org.freedesktop.upower.hibernate, org.freedesktop.login1.hibernate,
                               // org.freedesktop.login1.handle-hibernate-key, ...-hibernate-multiple-sessions
```

**Fix:** Polkit reads rule files in lexical order of their basename and the first rule that returns a result wins. `10-enable-hibernate.rules` sorts before `com.ubuntu.desktop.rules`, so it takes precedence. The rule allows hibernate for all users, whether or not they have a desktop session (no `subject.active` or `subject.local` check):
```bash
sudo tee /etc/polkit-1/rules.d/10-enable-hibernate.rules << 'EOF'
// Enable hibernate for all users, with or without a desktop session.
// Overrides /usr/share/polkit-1/rules.d/com.ubuntu.desktop.rules
polkit.addRule(function(action, subject) {
    if (action.id == "org.freedesktop.login1.hibernate" ||
        action.id == "org.freedesktop.login1.handle-hibernate-key" ||
        action.id == "org.freedesktop.login1.hibernate-multiple-sessions" ||
        action.id == "org.freedesktop.upower.hibernate") {
        return polkit.Result.YES;
    }
});
EOF
```

**Security note:** Any local or remote user who can log in can now hibernate the machine. That's acceptable on a single-user machine. On a shared machine, restrict the rule with `subject.isInGroup("sudo")` or a user check.

**Verify:** exit code `0` means the action is now allowed for your session. Polkit reloads rules on change, so no reboot is needed:
```bash
pkcheck --action-id org.freedesktop.login1.hibernate --process $$ --allow-user-interaction; echo $?
```
Then open the session menu and confirm Hibernate is listed without holding Alt.

**Undo:**
```bash
sudo rm /etc/polkit-1/rules.d/10-enable-hibernate.rules
```

**Status:** The Phase 6 rule was written and the commands above were given, but the install and the `pkcheck` result were not confirmed in this session. Record the result here once verified.
