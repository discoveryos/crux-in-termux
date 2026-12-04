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
2.Run with defaults (CRUX-ARM 3.8 aarch64):
  ```bash
   ./install-crux.sh
