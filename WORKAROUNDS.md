# Upstream workarounds

Every site in `modules/` that papers over something broken or missing upstream
carries a one-line `# WORKAROUND(<id>)` comment pointing here. Audit with
`grep -rn 'WORKAROUND(' modules flake.nix`. Last full check: 2026-12-24.

## Cargo hook forcing system libraries

nixpkgs' cargo setup hook now forces system libraries for several `*-sys`
crates (`ZSTD_SYS_USE_PKG_CONFIG`, `LIBSQLITE3_SYS_USE_PKG_CONFIG`,
`RUSTONIG_SYSTEM_LIBONIG`, `AWS_LC_SYS_USE_SYSTEM`, sentinel
`JEMALLOC_OVERRIDE`). Packages that don't list the library in `buildInputs`
fail at build time. nixpkgs has fixed its own packages; out-of-tree ones
remain. The override becomes a harmless no-op (duplicate `buildInputs`
entries) once fixed, so removing it is cleanup, not urgency.

### freenet-syslibs — `modules/services/freenet.nix`
freenet-core's own build lacks `zstd` and jemalloc (`pkg-config` has since
been added upstream; ours is now a duplicate).
Uses `rust-jemalloc-sys-unprefixed` because the workspace enables
`unprefixed_malloc_on_supported_platforms` (prefixed → undefined `mallocx`).
**Remove when** upstream `package.nix` declares these (check after
`tack update freenet`). Not fixed upstream as of 2026-12-24.

## Waiting on nixpkgs

### libratbag-g502xplus / piper-g502xplus — `modules/hardware/mouse.nix`
libratbag 0.18 and piper 0.8 lack G502 X Plus support (libratbag PRs #1693,
#1728; piper `logitech-g502-x-plus.svg`). Both built from master snapshots.
**Remove when** nixpkgs ships libratbag > 0.18 / piper > 0.8. Still 0.18 / 0.8
in the locked nixpkgs as of 2026-12-24.

### lact-yaml-int-keys — `modules/hardware/amdgpu.nix`
`services.lact.settings` renders the fan curve's integer keys as quoted YAML
strings (Nix attribute names are strings); the daemon then rejects the whole
config. We `mkForce` `/etc/lact/config.yaml` to a sed-unquoted copy.
**Remove when** the nixpkgs `services.lact` module emits integer keys
(unreported upstream so far).

### fhs-diewithparent — `modules/packages/{osu,hueforge,orca-slicer}.nix`, `modules/users/packages.nix` (Steam)
`bwrap --die-with-parent` kills the app when the short-lived spawn helper of
niri/DMS exits. Each FHS/AppImage wrapper is built with `dieWithParent =
false`; osu needs an `appimageTools` override because nixpkgs `osu-lazer-bin`
doesn't expose the flag, Steam a `buildFHSEnv` override.
**Remove when** the launcher keeps its child's parent alive (e.g. spawns via
`systemd-run --user`), or per-package once nixpkgs exposes the flag.

## Waiting on project upstreams

### dux-shell-patches — `modules/packages/dux-shell.nix`
One source patch; **it breaks `patchPhase` when upstream touches the
patched lines** (happened on the 2026-11-11 bump — regenerate with
`sed 's/Name\.String()/Name.ValueString()/g'` + `diff -u` against the new
source, or drop if obsolete).
- `niri-unquote-names`: `niri_parser.go` compares KDL node names via
  `Value.String()`, which keeps quotes, so wrapper-modules' `toKdl` output
  (`"binds"`, `"Mod+Q"`) never matches. Patch uses `ValueString()`.
  **Remove when** upstream no longer calls `Name.String()` there.

### xwayland-satellite-popup — `modules/packages/niri.nix`
Popup X11→logical→X11 round-trip drops a pixel at fractional scale; strict
clients (JUCE in wine/yabridge, e.g. ShaperBox 3) dismiss instantly.
**Remove when** Supreeeme/xwayland-satellite PR #458 merges and nixpkgs ships
a release with it. The PR is ours and has been a draft since 2026-10-02 with
no reviews; it will not merge unless it is taken out of draft.

### tobiifree-zig — `modules/hardware/_tobiifree.nix` (module disabled)
Upstream follows our nixpkgs, where `zig` is 0.17; the driver targets 0.15.
Upstream now pins `zig_0_15` for one package but another still uses
`pkgs.zig`. We pin `zig_0_15` for both.
**Remove when** the upstream flake pins zig everywhere.

### goofcord-agc-volume — `modules/packages/goofcord.nix`
Chromium's `WebRtcAllowInputVolumeAdjustment` lets WebRTC's gain control write
the system microphone volume. GoofCord has no setting for it, so we unpack
`app.asar`, append the feature to its disabled-features list and repack.
**Breaks the build** (`--replace-fail`) when upstream changes that list.
**Remove when** GoofCord disables the feature or exposes a setting.

### wireplumber-reprobe — `modules/hardware/sound.nix`
WirePlumber sometimes finishes ALSA probing with a card reporting zero
profiles; pipewire-pulse then exposes a NULL active profile, which crashes
Steam's bundled `libaudio.so`. A user oneshot restarts WirePlumber when it
sees that state.
**Remove when** the unit has logged no restart for a few weeks
(`journalctl --user -u wireplumber-reprobe`).

### tack-inputs-prime — `flake.nix`
flake-parts builds `inputs'` from `self.inputs`, which Nix fills only with
native flake inputs, so tack pins are missing. We overlay `self` with
`inputs`. Used by `dev/shell.nix`, `dev/rust.nix`, `packages/update.nix`.
**Remove when** those three use `inputs.<name>.packages.${system}` instead, or
tack/flake-parts offer a supported hook.

### rtl8126-forced-slave — `modules/network/networking.nix`
On the 5 Gbps link to the BGW320-505 (fw 6.40.4) the RTL8126 (r8169) corrupts
frames whenever it resolves as clock master: 66–72% ping loss, hardware
`rx_errors` climbing; as slave the link is clean. Since 2026-11-16 the gateway
no longer claims master, so every link training (resume, replug, `ethtool -r`)
is a coin flip. A boot oneshot runs `ethtool -s enp10s0 master-slave
forced-slave`, going through `preferred-slave` first when the PHY register
still reads forced from the previous boot: the kernel skips a no-change
request, and the setting then vanishes at the first resume. No link against a
partner that also forces slave.
**Remove when** `ethtool enp10s0` shows `master-slave status: slave` on ~10
consecutive retrains with the unit disabled (gateway firmware change), or the
NIC/gateway is replaced.

### feedback-salvaged — `modules/packages/feedback.nix`, `flake.nix`
`github.com/got-feedback/feedBack-desktop` and its rolling `nightly` release
went 404 on 2026-12-11 (org shows no public repos), and the pinned AppImage was
no longer in the store. The package is built from the unpacked tree of the
last nightly, archived at
`~/Proprietary/feedback/feedback-0.3.0-nightly-extracted.tar.zst` and wired in
as the native flake input `feedback-bin`. That file is the only copy: losing
it breaks the build.
**Remove when** upstream publishes releases again: restore a `type = "fixed"`,
`unpack = "file"` tack pin on the AppImage URL and go back to
`appimageTools.wrapType2`.

## Preference patches

### niri-no-fullscreen-move — `modules/packages/niri.nix`
Preference patch (refuse Mod+LMB move on fullscreen windows instead of
unfullscreening), not a bug fix. Keep as long as wanted; regenerate if niri's
drag code moves.

## Deliberately not listed
Pinned inputs in `.tack/pins.toml` (evo-control rev, ableton-linux not
following nixpkgs) and inline version pins (orca-slicer, godot, bitwig).
Those are version pins with bump instructions, not fixes for broken upstream.
