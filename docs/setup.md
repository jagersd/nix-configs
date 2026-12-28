# My NixOS configurations

A VM-first starting point for moving machines to NixOS, without managing
dotfiles through Nix. The old setup remains in Git history on `main`.

## How it fits together

`flake.nix` is the entry point. Each configuration combines the common module,
one host directory, and a few optional modules:

| Flake output | Desktop | Development / mise | Steam | Other |
| --- | --- | --- | --- | --- |
| `vm` | Sway + Noctalia | yes | no | QEMU guest, UEFI |
| `vm-headless` | no | yes | no | Same VM and hardware as `vm` |
| `personal-laptop` | Sway + Noctalia | yes | yes | hardware and bootloader TBD |
| `gaming-pc` | Sway + Noctalia | yes | yes | CachyOS BORE kernel; hardware and bootloader TBD |
| `work-laptop` | Sway + Noctalia | yes | no | hardware and bootloader TBD |
| `server` | no | no | no | SSH and persistent Docker service; hardware and bootloader TBD |

Every host also includes rootless Docker and Docker Compose.

```text
flake.nix                 Inputs and the list of modules for each machine
hosts/<name>/             Hostname, hardware, boot and host-specific settings
modules/common/           Settings and user shared by every host
modules/containers/       Rootless Docker and Docker Compose
modules/desktop/          Sway, Noctalia, audio, portals and fallback config
modules/development/      mise
modules/gaming/           Steam
modules/cachyos/          CachyOS kernel and BORE scheduler
modules/server/           SSH and server-specific Docker persistence
```

**All five hardware files are placeholders.** They do not describe disks and
are not ready to install until replaced with files generated on each machine.
Only the VM has a bootloader selected. The physical hosts are starting points,
not tested, install-ready configurations. `system.stateVersion` is initially
`26.05` for a new installation; preserve the original value on an existing
NixOS install and do not routinely change it when updating NixOS.

The shared username is currently `stefan`, based on the previous configuration;
change it in `modules/common/default.nix`, `modules/containers/default.nix` and
`modules/server/default.nix` if needed. The shared timezone is
`Europe/Amsterdam` and locale is `en_US.UTF-8`;
adjust them in the common module. No passwords, SSH private keys, Wi-Fi secrets,
or other credentials belong in this repository or the Nix store.

## Try it in a QEMU/KVM VM

These are installation notes, **not an automatic disk partitioner**. Use a new,
disposable VM disk; installing NixOS will overwrite whatever disk you select.
Do not run the installation steps on your existing Linux machines unless you
intend to install NixOS on them.

1. Create a QEMU/KVM VM with **UEFI/OVMF** firmware, networking, a virtio GPU
   and a virtual disk. Boot a NixOS 26.05 installer ISO and get network access.
   A working graphics setup is needed by Sway and Noctalia; the available 3D
   acceleration options depend on your QEMU host.
2. Following the [NixOS installation manual](https://nixos.org/manual/nixos/stable/#sec-installation),
   partition and format the **VM's** disk, then mount the root filesystem at
   `/mnt` and the EFI system partition at `/mnt/boot`. Verify the mounts and
   target disk before proceeding. The provided VM configuration uses
   systemd-boot and expects the EFI partition at `/boot`.
3. Generate hardware settings for that VM (the installer does not magically
   populate this repository):

   ```sh
   sudo nixos-generate-config --root /mnt
   ```

4. Clone this branch into the installed system and replace its VM placeholder:

   ```sh
   sudo git clone -b nixos-fresh-start <your-repository-url> /mnt/etc/nixos-config
   sudo cp /mnt/etc/nixos/hardware-configuration.nix /mnt/etc/nixos-config/hosts/vm/hardware-configuration.nix
   sudo git -C /mnt/etc/nixos-config add hosts/vm/hardware-configuration.nix
   ```

   Replace the URL with a remote containing this branch. If you have not yet
   committed and pushed the branch, transfer your working tree by another
   method instead. Review the generated file, particularly filesystem UUIDs.
   Git-backed flakes include tracked files only: `git add` new files and the
   generated hardware file before evaluating the flake. Staging is not a commit.
5. From the installer, install and set a password for the normal user:

   ```sh
   sudo nixos-install --flake /mnt/etc/nixos-config#vm --no-root-passwd
   sudo nixos-enter --root /mnt -c 'passwd stefan'
   ```

   If you changed the username, use that name instead. The password is not
   stored in this repository. Leave the installer, reboot into the VM, log in
   as that user on a console, and start the desktop with `exec sway`.
   There is deliberately no display manager or automatic login yet.

The first install can take a while, especially if a cache is unavailable. The
Noctalia cache in the system configuration only takes effect after activation;
see **Caches** below if you want to use it for the initial build.

After booting, make the cloned repo writable by your normal user as appropriate,
then run updates from it. For example, for the default account:

```sh
sudo chown -R stefan:users /etc/nixos-config
```

This changes only the cloned repository; do not apply it to `/etc` itself.
The generated hardware file may contain device IDs or filesystem UUIDs; review
it before committing it to a public repository.

## Desktop, dotfiles and mise

Sway uses the minimal `/etc/sway/config` fallback only if you have no
`~/.config/sway/config`. It starts Noctalia, opens Alacritty with Super+Enter,
and opens Noctalia's launcher with Super+D. Bring your own dotfiles whenever
you want; this repo never overwrites your home configuration. In your own Sway
config, start Noctalia with `exec noctalia` and include
`/etc/sway/config.d/*` for NixOS's D-Bus/systemd session integration. Avoid
starting a second Noctalia instance if your dotfiles already do it. See the
[Noctalia Sway documentation](https://docs.noctalia.dev/noctalia/compositor-settings/sway-scroll/).

`mise` is installed on development hosts; no language versions are selected
here. Activate it in your zsh dotfiles, for example:

```zsh
eval "$(mise activate zsh)"
```

Then use your own mise configuration or project-specific `mise.toml` files.
Language plugins may require extra system libraries or build tools, depending
on the runtime and whether a prebuilt binary is available.

## Switching the VM to headless and back

Both outputs use `hosts/vm` and its generated hardware file. From a running
VM, in the repo:

```sh
sudo nixos-rebuild switch --flake .#vm-headless
# To restore the desktop:
sudo nixos-rebuild switch --flake .#vm
```

The selected configuration persists across reboots. Switching away from a
desktop can interrupt a graphical session, so use a VM console. The headless
VM does not enable SSH by default; use its console to log in and switch back.
The `server` output is a separate machine, not a headless version of the VM.

## Preparing the other hosts

When ready, generate each machine's own hardware file and replace the matching
placeholder. Choose its bootloader and disk mounts, review the username and
`system.stateVersion`, and configure GPU drivers if needed. Then follow the
NixOS installation manual and use the matching flake output. Never reuse the
VM's filesystem UUIDs on a physical machine. For existing NixOS systems, check
the current bootloader, filesystem and state version before switching.

The gaming PC selects the [community CachyOS kernel](https://github.com/xddxdd/nix-cachyos-kernel)
using the BORE kernel scheduler. It is not an SCX userspace scheduler. It uses
the kernel project's pinned nixpkgs overlay and binary-cache release branch.
GPU drivers, kernel modules and anti-cheat compatibility depend on the actual
hardware and games; test them when preparing that machine. Remove
`./modules/cachyos` from the gaming PC's list in `flake.nix` to use the normal
NixOS kernel instead. The personal laptop uses the normal kernel.

## Containers

Every host includes rootless Docker, with Compose available as `docker compose`.
Run Docker as your normal user, without `sudo`. Each user has a separate daemon,
containers and images. The Docker client is pointed at the user's rootless
socket through `DOCKER_HOST`; an already-set value is not replaced.

After logging in, check the service and client:

```sh
systemctl --user status docker
docker info
docker compose version
```

The rootless Docker service starts as a user service. On non-server hosts this
configuration does not enable lingering, so it does not guarantee that the
service or containers keep running after logout. Existing imperative lingering
settings or other system policies can affect that behavior. Rootless networking,
low-numbered ports, privileged containers and hardware access have limitations.
No rootful Docker daemon or membership of the privileged `docker` group is
configured.

## Server access and persistence

Before building the server, add at least one **public** SSH key to
`hosts/server/authorized-keys.nix`. The build deliberately fails without one.
SSH password and root login are disabled. Keep console access available until
you have verified you can log in and use sudo; set a local user password during
installation as for the VM.

On the server, `stefan` has lingering enabled, so the user's rootless Docker
service can start at boot and remain running after logout. Verify this with:

```sh
loginctl show-user "$USER" -p Linger
```

Containers themselves also need a restart policy such as `--restart unless-stopped`
or an equivalent Compose policy to come back after a reboot or daemon restart.
Expose only the ports you need and review the firewall for each service.
Persistent container data should live on an explicitly configured, backed-up disk.

## Updates and caches

The flake lock pins all inputs. Update the NixOS and kernel inputs with
`nix flake update` and review the resulting changes before rebuilding. Noctalia
is additionally pinned to a stable **tag** in `flake.nix`; to move to a newer
release, change that tag and run `nix flake update noctalia`. A lock update
alone does not move it to a different release tag. The Noctalia input keeps
its own nixpkgs revision, as recommended for its binary cache.

The desktop configuration trusts Noctalia's Cachix cache; the gaming PC also
trusts the CachyOS kernel maintainer's cache. Trusting a third-party cache means
trusting its operator to supply binaries. These settings are effective only
after the system is activated: for a first install, either build without them
or consciously configure the relevant substituter and public key in the
installer's Nix configuration before building. See the upstream
[Noctalia instructions](https://docs.noctalia.dev/noctalia/getting-started/nixos/)
and [CachyOS cache instructions](https://github.com/xddxdd/nix-cachyos-kernel/blob/master/docs/binary-cache.md)
for the current cache details. Do not blindly trust unfamiliar caches.

## Checking the configuration

From a machine with Nix and flakes enabled, run:

```sh
nix eval --impure --json --file tests/evaluate.nix
```

This evaluates the six configurations using **test-only** fake disk settings,
a test platform, and a dummy server key. It checks the module combinations and
system assertions without building or installing anything. It does not validate
your real disks, hardware drivers, graphical session, containers, or VM boot.
