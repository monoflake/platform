# Released inputs

**The OS is the latest stable release, what it takes newer is nixos-unstable's, and a named
exception is nixpkgs-unstable's**. The flake's `nixpkgs` input follows the release channel,
`nixos-26.05`, and builds the system. `unstable`, `nixos-unstable` as `pkgs.unstable`, is where
software newer than the release comes from by default, RFC vr5lw: containerd, the runtimes,
btrfs-progs and the maintenance tools. `latest`, `nixpkgs-unstable` as `pkgs.latest`, takes only
what the author names, and that is Tailscale alone: it is the network layer and tracks the newest
release, and `nixos-unstable` advances only once Hydra's NixOS tests pass where `nixpkgs-unstable`
waits on a smaller set, so a fix can sit on `nixpkgs-unstable` a day or more first. Nothing else
moves to `latest` unless the author names it. [The update workflow](../.github/workflows/update.yml)
calls the workspace's reusable one, which moves all three with the flake's lock and verifies them
before committing. Its message names Tailscale's version when it changes.

**The update moves the crates, the npm packages and this repository's own tools beside the flake**,
by the author's word: `packages` under `[update]` in `workspace.toml` takes the workspace's shared
mover, the workspace's docs/toolchain/dependencies.md, so an advisory a newer crate clears is taken
by the daily run rather than waiting on a hand. The flake's inputs stay this repository's own
`update` task, and the update workflow keeps each move only where verify passes.

**The Nix that builds, evaluates, signs or asks upstream for the fleet is the OS channel's, taken
from the lock**. It moves only when the lock moves. CI takes its client through the mise path and
its daemon through `channel daemon`; `nix-installer` only bootstraps. The author's Mac takes its
client through the mise path and runs upstream Nix installed by NixOS/nix-installer, never
Determinate Nix, its version held by root's default profile. Only
`mise -C repos/monoflake/platform/machine run channel mac` changes it, asking for sudo when the daemon differs
from the channel, as the resolver's warning says. It installs by name, keeping nss-cacert, and
restarts the daemon. Once the profile's client and the daemon are the channel's version and a fresh
derivation builds, it keeps one generation back and nothing older; the installer's original root
chain, `/nix/var/nix/profiles/per-user/root`, has only its links removed, its store paths left to
the author's own garbage collection. `nix upgrade-nix`, which takes Nix's latest release rather than
the channel's, `nix-env --set`, rerunning the installer and Determinate Nix are never used. Rollback
is `sudo nix-env --profile /nix/var/nix/profiles/default --rollback` followed by
`sudo launchctl kickstart -k system/org.nixos.nix-daemon`. The launchd job
`systems.determinate.nix-installer.nix-hook` keeps its name and runs `/nix/nix-installer repair` at
boot to restore the shell hook after a macOS update; renaming it would desync `/nix/receipt.json`
and the installer's uninstall.

**A machine takes the released driver as it takes the runtimes' images**, RFC 8c0rg.
`system/containers/manifest.toml` names each source, monoflake/runtime's images at its top and
monoflake/driver's `driver-machine` in its `[driver]` table, and the workspace's
`scripts/deps/releases.res` locks the newest version each source's releases list in `manifest.lock`
at `mise run update`. The update workflow moves that lock with the flake's inputs and names the
driver's version in its message beside the runtimes'.

**The driver is fetched like any other source**. Each architecture's entry in the lock is its one
GitHub Releases URL and its SHA-256; whichever builder builds a system fetches the archive by that
fixed output and packages it, and the package travels as any own path does, uploaded to a platform's
bucket by CI, RFC mgzfp. The release needs no bucket of its own.

**`machine.driver.package` defaults to that package** on the host's architecture, set in
`system/driver.nix` by `lib.mkDefault`, so a package a configuration sets replaces it. A test
machine's `machine.driver.override` stands in for it and leaves the default null. Where the lock
holds no driver entry the default is null, so a machine enabling the driver sets a package or an
override; no invented hash enters a system.

**`.github/update/driver-test.sh` evaluates the package on both Linux systems** and fetches nothing:
once from this checkout's lock, and once from a copy whose lock is the hand-written
`.github/update/driver.lock`, which no configuration reads. It holds the package's version, its one
URL and hash, both services' executable and the override. The update workflow runs it through verify
once any declared input has moved.

**Systems can follow CI's signed pointer**, through `machine.update`, [update.md](update.md).
Machines with `machine.driver.channel` take the driver from their signed driver pointer,
independently of system releases. NixOS supplies their units, runtime arguments, directories and
trusted signer without selecting a driver version. The release lock described here stays for frozen
machines until monoflake/cloud's reset.
