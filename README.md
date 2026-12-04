# CRUX Linux in Termux (`install-crux.sh`)

Run CRUX Linux inside Android Termux using `proot` without root access. Each install run removes any previous CRUX rootfs and launcher first so old files do not mix with a fresh rootfs.

## Features

- **Clean reinstall:** Removes any existing rootfs directory, launcher script, and leftover archive before extracting a fresh rootfs.
- **Custom options:** Supports passing a custom rootfs URL, custom rootfs directory, custom launcher name/path, or `--uninstall` to remove CRUX without reinstalling.
- **Usable shell & DNS:** Launches `/bin/bash` (falling back to `/bin/sh`) with a clean `PS1` prompt and ensures `/etc/resolv.conf` has a fallback nameserver if empty.

> **WARNING: Destructive Removal**
> Installing or running `--uninstall` permanently deletes the target CRUX rootfs directory. Back up any files inside it first.

## Quick Start

1. Save `install-crux.sh` in Termux and make it executable:

   ```bash
   chmod +x install-crux.sh
   ```

2. Run with defaults (CRUX-ARM 3.8 aarch64):

   ```bash
   ./install-crux.sh
   ```

3. Run with custom options:

   ```bash
   ./install-crux.sh --url "https://example.com/crux-rootfs.tar.xz" --dir "$HOME/crux-custom" --name "crux"
   ```

4. Uninstall completely without reinstalling:

   ```bash
   ./install-crux.sh --uninstall
   ```

## User Accounts

- **Set your username during installation:** Pass your desired username as the second argument. Leave it blank to use the default username, `user`:

  ```bash
  bash install-crux.sh "" rahul
  ```

- **Enter as root** (green `crux:-#` prompt):

  ```bash
  start-crux
  ```

- **Enter directly as your normal user** (green `rahul:-$` prompt):

  ```bash
  start-crux rahul
  ```

- **Switch users inside the shell:** From root, run `su - rahul`. From your normal user, run `exit` to leave the shell, or `sudo su -` if sudo is installed. Install the sudo port from inside CRUX with `prt-get depinst sudo`.

## Notes & Troubleshooting

- **Architecture (`aarch64` vs `x86_64`):** Most Android devices use `aarch64`. An `x86_64` rootfs will not run directly under `proot` without QEMU user-mode emulation.
- **Cleanup permission errors:** `proot` can leave read-only or special permission bits on files. The script runs `chmod -R u+w` before `rm -rf` to help remove them.
- **Source ports (`prt-get` / `pkgmk`):** Building ports inside `proot` is slower than on native hardware and may encounter filesystem or mount limitations with certain build scripts.

## Repository

- **Repository:** [discoveryos/crux-in-termux](https://github.com/discoveryos/crux-in-termux)
- **Description:** The crux linux in termux
- **Language:** Not reported in the repository metadata.
