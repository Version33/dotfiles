# Upstream workarounds

Every site in `modules/` that papers over something broken or missing upstream
carries a one-line `# WORKAROUND(<id>)` comment pointing here. Audit with
`grep -rn 'WORKAROUND(' modules`. Last full check: 2026-12-26.

## Cargo hook forcing system libraries

nixpkgs' cargo setup hook now forces system libraries for several `*-sys`
crates (`ZSTD_SYS_USE_PKG_CONFIG`, `LIBSQLITE3_SYS_USE_PKG_CONFIG`,
`RUSTONIG_SYSTEM_LIBONIG`, `AWS_LC_SYS_USE_SYSTEM`, sentinel
`JEMALLOC_OVERRIDE`). Packages that don't list the library in `buildInputs`
fail at build time. nixpkgs has fixed its own packages; out-of-tree ones
remain. The override becomes a harmless no-op (duplicate `buildInputs`
entries) once fixed, so removing it is cleanup, not urgency.

### freenet-syslibs — `modules/services/freenet.nix`
freenet-core's `package.nix` declares no `nativeBuildInputs`/`buildInputs`,
so `pkg-config`, `zstd` and jemalloc are all ours (upstream has `pkg-config`
in its devShell only). Without the override the build stops in `zstd-sys`:
"The pkg-config command could not be found".
Uses `rust-jemalloc-sys-unprefixed` because the workspace enables
`unprefixed_malloc_on_supported_platforms` (prefixed → undefined `mallocx`).
**Remove when** upstream `package.nix` declares these (check after
`tack update freenet`). Not fixed upstream as of 2026-12-26.

## Waiting on nixpkgs

### libratbag-g502xplus / piper-g502xplus — `modules/hardware/mouse.nix`
libratbag 0.18 and piper 0.8 lack G502 X Plus support (libratbag PRs #1693,
#1728; piper `logitech-g502-x-plus.svg`). Both built from master snapshots.
**Remove when** nixpkgs ships libratbag > 0.18 / piper > 0.8. Still 0.18 / 0.8
in the locked nixpkgs as of 2026-12-26.

### lazygit-0.69 — `modules/base/cli/lazygit.nix`
The locked nixpkgs has lazygit 0.68.0; 0.69.0 is on nixpkgs master only.
Version and source are overridden with master's hash.
**Remove when** nixpkgs' `lazygit` is ≥ 0.69.0. Still 0.68.0 on
nixos-unstable as of 2026-12-28.

### deadlock-mod-manager-pnpm — `modules/gaming/apps.nix`
The package pins `pnpm_11_27_0`, which nixpkgs marks insecure
(CVE-2026-151531/151532), so evaluation refuses. Overridden to `pnpm_11`;
the `pnpmDeps` hash is unchanged with 11.29.1.
**Remove when** nixpkgs' `deadlock-mod-manager` no longer takes
`pnpm_11_27_0` (the override then fails with an unexpected-argument error).
Added 2026-12-26.

### git-ignore-assets — `modules/base/cli/tools.nix`
git-ignore's `build.rs` writes man page/completions four levels above
`OUT_DIR`; with the current cargo build-dir layout that is
`$releaseDir/assets`, not the `$releaseDir/../assets` nixpkgs' `postInstall`
reads. `postInstall` overridden with the new path.
**Remove when** `nix build nixpkgs#git-ignore` succeeds from the locked
nixpkgs. Added 2026-12-26.

### python-doc-build — `modules/dev/tools.nix`, `modules/users/_hacking-tools.nix`
`documentation.doc.enable` makes `system-path` install `python3.doc`, whose
Sphinx build fails in the locked nixpkgs (`tools/static/search_scorer.js`
not found) and is not in the binary cache. The `doc` attribute is stripped
from `python3` in `systemPackages`, so only the HTML docs are lost.
**Remove when** `nix build nixpkgs#python3.doc` succeeds from the locked
nixpkgs. Added 2026-12-26; fixed on nixpkgs master the day before
(NixOS/nixpkgs#607275), so the first bump that includes it clears this.

### zwave-js-server-node26 — `modules/hosts/homeserver/services/home-assistant/zwave-js.nix`
Since nixpkgs' default `nodejs` became 26, the package's `postbuild`
(`esm2cjs`, via yargs' bin script) dies with "require is not defined in ES
module scope", and the result is not in the binary cache. Built with
`nodejs_24` instead, which also becomes its runtime.
**Remove when** `nix build nixpkgs#zwave-js-server` succeeds from the locked
nixpkgs. Added 2026-12-27.

### lact-yaml-int-keys — `modules/hosts/k0or/amdgpu.nix`
`services.lact.settings` renders the fan curve's integer keys as quoted YAML
strings (Nix attribute names are strings); the daemon then rejects the whole
config. We `mkForce` `/etc/lact/config.yaml` to a sed-unquoted copy.
**Remove when** the nixpkgs `services.lact` module emits integer keys
(unreported upstream so far).

### fhs-diewithparent — `modules/gaming/{osu,steam}.nix`, `modules/printing/{hueforge,orca-slicer}.nix`
`bwrap --die-with-parent` kills the app when the short-lived spawn helper of
niri/DMS exits. Each FHS/AppImage wrapper is built with `dieWithParent =
false`; osu needs an `appimageTools` override because nixpkgs `osu-lazer-bin`
doesn't expose the flag, Steam a `buildFHSEnv` override.
**Remove when** the launcher keeps its child's parent alive, or per-package
once nixpkgs exposes the flag.
Investigated 2026-12-24: a `systemd-run --user` *service* parent fixes it, but
DMS forces `DMS_DEFAULT_LAUNCH_PREFIX=systemd-run --user --scope` (a scope
keeps the dying helper as parent) and only its GUI-owned `launchPrefix`
setting overrides that; niri's own `spawn` kills these apps too. The
per-package overrides are declarative and cover every launch path, so they stay.

## Waiting on project upstreams

### dux-shell-patches — `modules/desktop/dux-shell.nix`
Symptom without it: the keybind popup (Mod+Shift+/) opens empty. Re-tested
on 2.2.0, 2026-12-26: still needed.
One source patch; **it breaks `patchPhase` when upstream touches the
patched lines** (happened on the 2026-11-11 bump — regenerate with
`sed 's/Name\.String()/Name.ValueString()/g'` + `diff -u` against the new
source, or drop if obsolete).
- `niri-unquote-names`: `niri_parser.go` compares KDL node names via
  `Value.String()`, which keeps quotes, so wrapper-modules' `toKdl` output
  (`"binds"`, `"Mod+Q"`) never matches. Patch uses `ValueString()`.
  **Remove when** upstream no longer calls `Name.String()` there.

### xwayland-satellite-popup — `modules/desktop/niri.nix`
Popup X11→logical→X11 round-trip drops a pixel at fractional scale; strict
clients (JUCE in wine/yabridge, e.g. ShaperBox 3) dismiss instantly.
**Remove when** Supreeeme/xwayland-satellite PR #458 merges and nixpkgs ships
a release with it. The PR is ours and has been a draft since 2026-10-02 with
no reviews; it will not merge unless it is taken out of draft.

### goofcord-agc-volume — `modules/desktop/goofcord.nix`
Chromium's `WebRtcAllowInputVolumeAdjustment` lets WebRTC's gain control write
the system microphone volume. GoofCord has no setting for it, so we unpack
`app.asar`, append the feature to its disabled-features list and repack.
**Breaks the build** (`--replace-fail`) when upstream changes that list.
**Remove when** GoofCord disables the feature or exposes a setting.

### rtl8126-forced-slave — `modules/hosts/k0or/network.nix`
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

### feedback-salvaged — `modules/desktop/feedback.nix`, `flake.nix`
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

### niri-no-fullscreen-move — `modules/desktop/niri.nix`
Preference patch (refuse Mod+LMB move on fullscreen windows instead of
unfullscreening), not a bug fix. Keep as long as wanted; regenerate if niri's
drag code moves.

## Deliberately not listed
Pinned inputs in `.tack/pins.toml` (evo-control rev, ableton-linux not
following nixpkgs) and inline version pins (orca-slicer, godot, bitwig).
Those are version pins with bump instructions, not fixes for broken upstream.
