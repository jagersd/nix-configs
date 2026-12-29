# My NixOS configurations

A VM-first starting point for moving machines to NixOS, without managing
dotfiles through Nix. The old setup remains in Git history on `main`.

## How it fits together

`flake.nix` is the entry point. Each configuration combines the common module,
one host directory, and a few optional modules:

| Flake output | Desktop | Development / mise | Steam | Other |
| --- | --- | --- | --- | --- |
| `vm` | Sway + Noctalia | yes | no | QEMU guest |
| `vm-headless` | no | yes | no | Same VM and hardware as `vm` |
| `personal-laptop` | Sway + Noctalia | yes | yes | hardware TBD |
| `work-laptop` | Sway + Noctalia | yes | no | hardware TBD |
| `gaming-pc` | Sway + Noctalia | yes | yes | AMD GPU, CachyOS BORE kernel; hardware TBD |
| `server` | no | no | no | SSH, Caddy, persistent Docker; hardware TBD |

Every host also includes Docker and Docker Compose, rootless by default.

```text
flake.nix                 Inputs and the list of modules for each machine
hosts/<name>/             Hostname, hardware and host-specific settings
modules/common/           Settings, bootloader and user shared by every host
modules/containers/       Docker, rootless or rootful per host
modules/desktop/          Sway, Noctalia, audio, portals, fonts and fallback config
modules/development/      mise, fzf and nix-search-tv
modules/gaming/           Steam
modules/virtualization/   Virtual machines with virt-manager
modules/cachyos/          CachyOS kernel with BORE, and a standard kernel fallback
modules/server/           SSH, Caddy and server-specific Docker persistence
tests/evaluate.nix        Checks all hosts without building them
```

**All five hardware files are placeholders** until replaced with files generated
on each machine. All hosts use systemd-boot and are assumed to boot with UEFI.
`system.stateVersion` is `26.11` for new installations; keep the original value
for the life of an installation, also when updating NixOS.

The username is `stefan`; change it in `modules/common`, `modules/containers`
and `modules/server` if needed. No passwords, private keys, Wi-Fi secrets or
other credentials belong in this repository or the Nix store.

## Install the VM

This is also the rehearsal for the laptops, which are installed the same way.

1. Create a QEMU/KVM VM with **UEFI/OVMF** firmware, networking, a virtio GPU
   and a new, empty disk. Sway and Noctalia need working graphics; the 3D
   acceleration options depend on your QEMU host.
2. Boot the NixOS 26.11 **graphical** ISO. Open a terminal and check that it
   booted with UEFI; this directory must exist:

   ```sh
   ls /sys/firmware/efi
   ```

3. Run the installer with these choices. **It erases the disk you select.**
   - Username: `stefan`. The password you set is kept later on.
   - Disk: erase disk, with **encryption enabled**. You type this passphrase at
     every boot.
   - Swap: none, unless you want to hibernate. This repository already enables
     compressed swap in memory.
   - Desktop: any, or none. This configuration replaces it.
4. Reboot into the new system, get network access and clone the repository:

   ```sh
   nix-shell -p git
   git clone -b nixos-fresh-start <your-repository-url> ~/nixos-config
   cd ~/nixos-config
   ```

5. Use the hardware file that the installer generated. It describes the disks,
   including how to unlock the encrypted one:

   ```sh
   cp /etc/nixos/hardware-configuration.nix hosts/vm/hardware-configuration.nix
   git add hosts/vm/hardware-configuration.nix
   ```

   Flakes only see files that Git tracks, so always `git add` new files.
   Staging is not a commit.
6. If you chose a swap partition, look for its unlock setting. The installer puts
   it in `configuration.nix`, not in the hardware file:

   ```sh
   grep boot.initrd.luks /etc/nixos/configuration.nix
   ```

   Copy any line it prints into `hosts/vm/default.nix`.
7. Switch to this configuration and reboot:

   ```sh
   nixos-rebuild switch --sudo --flake .#vm
   sudo reboot
   ```

8. Enter the disk passphrase, then log in as `stefan` on the login screen with
   Sway as the session. If the screen stays black, press Ctrl+Alt+F2 for a text
   console.

If it does not boot, choose the previous generation in the boot menu: that is the
system the installer created. Once it works, commit the hardware file.
`/etc/nixos` is no longer used, but keep it until then.

## Things to try in the VM

```sh
# Apply a change you made in the repository
nixos-rebuild switch --sudo --flake .#vm

# Go back to the previous generation (or choose an older one in the boot menu)
nixos-rebuild switch --sudo --rollback

# Remove the desktop, then restore it
nixos-rebuild switch --sudo --flake .#vm-headless
nixos-rebuild switch --sudo --flake .#vm
```

Switch to headless from a console, since it can interrupt a graphical session.
The headless VM has no SSH; log in on its console. `server` is a separate
machine, not a headless version of the VM.

The boot menu shows the last 10 generations. A weekly cleanup removes
generations older than 30 days, after which you can no longer roll back to them.

## Desktop, dotfiles and mise

Sway uses the minimal `/etc/sway/config` fallback only if you have no
`~/.config/sway/config`. This repo never overwrites your home configuration.
The fallback uses the US `alt-intl` layout and these keys, among others:

| Key | Action |
| --- | --- |
| Super+Enter | Alacritty |
| Super+D | Noctalia launcher |
| Super+Escape | Lock the screen |
| Volume and brightness keys | Adjust in steps of 5% |

In your own Sway config, start Noctalia once with `exec noctalia` and include
`/etc/sway/config.d/*` for NixOS's D-Bus/systemd session integration. See the
[Noctalia Sway documentation](https://docs.noctalia.dev/noctalia/compositor-settings/sway-scroll/).
Noctalia comes from nixpkgs, so its version follows the NixOS release.

`mise` is installed on development hosts; no language versions are selected
here. Activate it in your zsh dotfiles with `eval "$(mise activate zsh)"`, then
use your own mise configuration. Some runtimes need extra system libraries.

To search Nix packages and NixOS options without a browser, add this alias to
your zsh dotfiles and run `ns`. The first run downloads an index.

```zsh
alias ns="nix-search-tv print | fzf --preview 'nix-search-tv preview {}' --scheme history"
```

Results may come from a newer NixOS branch than the one installed here.

## Preparing the laptops

Follow the VM steps with the laptop's name instead of `vm`, so its own files are
in `hosts/personal-laptop` or `hosts/work-laptop`. In addition:

- Back up anything you want to keep; the installer erases the whole disk.
- For the work laptop, check first that your employer allows it.
- Encryption is chosen in the installer. This repository does not check it, so
  verify it afterwards: `lsblk -f` should show `crypto_LUKS`.

`/boot` is not encrypted. Losing the passphrase means losing the data, so store
it safely.

## Work laptop VPNs

`hosts/work-laptop/vpn.nix` installs NetBird and OpenVPN support for
NetworkManager. The profiles themselves are not managed by Nix, because the Nix
store is readable by every user on the machine. Git ignores `.ovpn`, `.pfx` and
`.pem` files; keep them outside this repository anyway.

**NetBird:** log in once with `sudo netbird up`. If your company hosts its own
server, add `--management-url <url>`. Check it with `netbird status`.

**Azure with a client certificate:** Microsoft retired its Linux client in August
2026, but the gateway also accepts standard OpenVPN.

1. Download the VPN client profile package from the Azure gateway and open
   `OpenVPN/vpnconfig.ovpn`. This is not the XML file the Azure client uses.
2. Replace the certificate placeholder between `<cert>` and `</cert>` with your
   client certificate, and `$PRIVATEKEY` between `<key>` and `</key>` with its
   private key. If you only have a `.pfx` file, this extracts both:

   ```sh
   nix shell nixpkgs#openssl -c openssl pkcs12 -in client.pfx -nodes -out profileinfo.txt
   ```

   Delete `profileinfo.txt` afterwards; it contains the unencrypted key.
3. Put a `#` in front of the `log openvpn.log` line.
4. Import and connect:

   ```sh
   nmcli connection import type openvpn file vpnconfig.ovpn
   nmcli connection up vpnconfig
   ```

See [Microsoft's instructions](https://learn.microsoft.com/en-us/azure/vpn-gateway/point-to-site-vpn-client-certificate-openvpn-linux)
for details.

**AWS:** import the `.ovpn` profile in the same way if you log in with a
certificate or a password. Login through a browser (SAML) needs Amazon's own
client, which is not packaged in nixpkgs.

## Preparing the gaming PC

Follow the VM steps with `gaming-pc` instead of `vm`; encryption is optional.
Back up first if the disk holds anything you want to keep.

It uses the [community CachyOS kernel](https://github.com/xddxdd/nix-cachyos-kernel)
with the BORE scheduler. The AMD GPU needs no separate driver. For the first
switch, use this command instead, so the kernel is downloaded and not compiled:

```sh
sudo nix-shell -p git --run 'nixos-rebuild switch --flake .#gaming-pc \
  --option extra-substituters https://cache.lantian.pub/lantian \
  --option extra-trusted-public-keys lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ='
```

If the kernel causes trouble, choose the `stock-kernel` entry in the boot menu to
start the same system with the standard NixOS kernel. To drop CachyOS entirely,
remove `./modules/cachyos` from this host in `flake.nix`. Some games with
anti-cheat may not work with either kernel.

## Containers

Docker is rootless unless a host's `default.nix` says otherwise:

```nix
fleet.containers.rootless = false;
```

| | Rootless (default) | Rootful |
| --- | --- | --- |
| Daemon runs as | your user | root |
| Access | your own socket, through `DOCKER_HOST` | `docker` group, effectively root |
| Ports below 1024 | no, use a proxy | yes |
| Status | `systemctl --user status docker` | `systemctl status docker` |

The modes keep separate images, containers and volumes, so switching does not
move your data. Log out and back in after switching. In both cases, run
`docker` and `docker compose` without `sudo`.

Rootless Docker starts when you log in. Only the server keeps it running after
logout.

## Server

Install it like the VM, but confirm first that it boots with UEFI.

SSH accepts only keys; password and root login are disabled. Your public key is
deliberately not in this repository, so NixOS does not manage it. Add it once,
on the server's console as `stefan`:

```sh
mkdir -p -m 700 ~/.ssh
nano ~/.ssh/authorized_keys   # one public key per line
chmod 600 ~/.ssh/authorized_keys
```

To avoid typing the key, fetch the ones on your GitHub account and check them:

```sh
curl -fsS https://github.com/<your-username>.keys >> ~/.ssh/authorized_keys
cat ~/.ssh/authorized_keys
```

The file survives rebuilds, but not a reinstall. Without it you can only log in
on the console, so test SSH and sudo before you disconnect the screen.

Caddy runs as a system service on ports 80 and 443 and forwards to rootless
containers, which only need a high local port:

```text
internet -> Caddy (80/443) -> 127.0.0.1:8080 -> rootless container
```

1. Publish the container on localhost, e.g. `127.0.0.1:8080:80` in Compose.
2. Add the site in `hosts/server/default.nix`:

   ```nix
   services.caddy.virtualHosts."app.example.com".extraConfig = ''
     reverse_proxy 127.0.0.1:8080
   '';
   ```

3. Rebuild. Caddy requests the HTTPS certificate itself, which requires the
   domain to point to the server and ports 80/443 to be reachable from outside.

Containers need a restart policy such as `restart: unless-stopped` to return
after a reboot. Keep their data on a disk that is backed up.

## Updates and caches

`flake.lock` pins all inputs. Run `nix flake update`, review the changes, run
the check below and rebuild. A new NixOS release comes out every six months and
the old one loses support about a month later; to move, change the `nixpkgs`
version in `flake.nix` and read the release notes. Leave `stateVersion` alone.

The gaming PC trusts the CachyOS kernel maintainer's binary cache, which means
trusting its operator to supply binaries. No other third-party cache is used.

## Checking the configuration

From a machine with Nix and flakes enabled, run:

```sh
nix eval --impure --json --file tests/evaluate.nix
```

This evaluates every host, plus a rootful Docker variant, with a **test-only**
file system. It checks the module combinations and system assertions
without building or installing anything. It does not validate your real disks,
hardware, graphical session, containers or boot.
