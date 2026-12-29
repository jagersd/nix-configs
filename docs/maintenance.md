# Maintenance

How to keep the machines up to date and what to do when something breaks. For
installing a machine, see [setup.md](setup.md).

Run everything from the repository, as your normal user:

```sh
cd ~/nixos-config
```

Replace `<host>` with the name in `flake.nix`: `vm`, `personal-laptop`,
`work-laptop`, `gaming-pc` or `server`. You can leave out `#<host>` when it equals
the machine's hostname, which is the case everywhere except on the VM.

## At a glance

| When | What |
| --- | --- |
| Weekly, or at least monthly | [Update packages](#update-packages) |
| Monthly | [Health check](#health-check) |
| Around June and December | [Upgrade to the new NixOS release](#upgrade-to-a-new-nixos-release) |
| Before big changes | Check that your [backup](#what-to-back-up) is recent |

## Apply a change

After editing a file:

```sh
git add <new files>          # flakes ignore files Git does not track
nixos-rebuild switch --sudo --flake .#<host>
```

If it works, commit it. Other ways to run the same command:

| Command | Effect |
| --- | --- |
| `switch` | Activate now and at every boot |
| `test` | Activate now only; a reboot brings the old system back |
| `boot` | Activate at the next boot; nothing changes now |
| `build` | Only build, to see if it works |

Use `test` for risky changes, such as network or SSH settings on the server.
Follow it with `switch` once you know it works.

## Update packages

`flake.lock` pins the exact version of everything, so nothing updates until you
change it. Update on one machine first, then give the others the same versions.

1. On the first machine, preferably the VM or personal laptop:

   ```sh
   git pull
   nix flake update
   nix eval --impure --json --file tests/evaluate.nix   # checks all hosts
   ```

2. Build it and look at what changes:

   ```sh
   nixos-rebuild build --flake .#<host>
   nix store diff-closures /run/current-system ./result
   rm result
   ```

3. Activate it, and [reboot if needed](#do-i-need-to-reboot):

   ```sh
   nixos-rebuild switch --sudo --flake .#<host>
   ```

4. Use it for a while. If all is well, share it:

   ```sh
   git add flake.lock
   git commit -m "Update flake inputs"
   git push
   ```

5. On each other machine, do **not** run `nix flake update`:

   ```sh
   git pull
   nixos-rebuild switch --sudo --flake .#<host>
   ```

Do the work laptop and server last, and not right before you need them. The
CachyOS kernel only affects the gaming PC. To update everything except that
kernel, run `nix flake update nixpkgs`.

### Do I need to reboot?

A new kernel only takes effect after a reboot. This prints a message if one is
waiting:

```sh
[ "$(readlink -f /run/booted-system/kernel)" = "$(readlink -f /run/current-system/kernel)" ] || echo "Reboot needed"
```

### What this does not update

- **Containers:** run `docker compose pull` and `docker compose up -d` in each
  project.
- **Language runtimes from mise:** run `mise upgrade`.
- **Your dotfiles**, which are managed separately.

## Upgrade to a new NixOS release

New releases come out around the end of May and November. The old one gets
security fixes for about one more month, so upgrade within that month. NixOS
26.11 is supported until 30 June 2027.

1. Read the [release notes](https://nixos.org/manual/nixos/stable/release-notes),
   mainly the backward incompatibilities.
2. Make sure the current version is up to date, works and is committed.
3. Change the version in `flake.nix`, for example:

   ```nix
   nixpkgs.url = "github:NixOS/nixpkgs/nixos-27.05";
   ```

4. **Do not change `system.stateVersion`.** It records the release a machine was
   first installed with, not the one it runs.
5. Update and check:

   ```sh
   nix flake update
   nix eval --impure --json --file tests/evaluate.nix
   ```

   Options can be renamed or removed between releases. Errors and warnings
   usually name the replacement.
6. Install it for the next boot and restart, which is safer than replacing
   everything in a running system:

   ```sh
   nixos-rebuild boot --sudo --flake .#<host>
   sudo reboot
   ```

7. Start with the VM. Commit and push when it works, then do the other machines
   one at a time.

## When something breaks

**The rebuild fails:** your running system is normally unchanged. Read the last
lines of the error, or add `--show-trace` for more detail.

**The system works badly after a rebuild:**

```sh
nixos-rebuild switch --sudo --rollback
```

**It does not boot, or you cannot log in:** choose an older generation in the
boot menu. This applies to that boot only.

**Always undo the cause as well.** A rollback does not change this repository, so
the next rebuild would bring the problem back:

```sh
git restore flake.lock       # an update that is not committed yet
git revert <commit>          # something already committed
nixos-rebuild switch --sudo --flake .#<host>
```

**Only the gaming PC's kernel misbehaves:** choose the `stock-kernel` entry in the
boot menu.

Rollbacks restore the system, not your data. Files in your home directory,
databases and Docker volumes stay as they are.

## Health check

```sh
systemctl --failed                 # services that did not start
systemctl --user --failed          # the same for your user, including Docker
journalctl -b -p err               # errors since the last boot
df -h / /boot                      # free disk space
nixos-rebuild list-generations     # versions you can return to
```

Some errors in the journal are normal; look for new or repeated ones.

## Free up disk space

This happens automatically: generations older than 30 days are removed weekly,
and the boot menu shows at most 10. To clean up now:

```sh
sudo nix-collect-garbage --delete-older-than 14d
nix-collect-garbage --delete-older-than 14d
nixos-rebuild boot --sudo --flake .#<host>    # also cleans up /boot
```

You cannot roll back to removed generations, so only do this when the current
system works well.

Docker keeps its own data. This removes stopped containers, unused networks and
dangling images, but not volumes:

```sh
docker system prune
```

## What to back up

This repository can rebuild the system, but not your data. Back up to another
disk or machine:

- your home directory, including SSH keys and dotfiles
- Docker volumes and databases; stop the containers first, or use the database's
  own export
- on the server, `~/.ssh/authorized_keys`
- on the work laptop, VPN profiles and certificates

For encrypted machines, also keep the passphrase somewhere safe and save a copy of
the encryption header. If the header gets damaged, the data is lost even with the
right passphrase. Find the `crypto_LUKS` partition with `lsblk -f`, then:

```sh
sudo cryptsetup luksHeaderBackup /dev/<partition> --header-backup-file luks-header.img
```

Store that file off the machine and never in this repository. Anyone who has it and
the passphrase it was made with can unlock the disk, even if you change the
passphrase later.

Try restoring a file now and then. An untested backup may not work.
