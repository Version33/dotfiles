# v33's NixOS Configuration

NixOS configuration for two machines: `k0or` (desktop, built and switched
locally) and `homeserver` (built here, pushed with `just deploy`). Both share
one nixpkgs pin, so `just update` also changes what the next deploy ships.

```bash
# Build and switch to configuration (uses nom for better output)
just switch

# Or manually (plain output)
sudo nixos-rebuild switch --flake .#k0or

# Build without switching (plain output)
just build

# Update tack pins (.tack/), switch to new config, and commit the lock
just update
```

## Layout

Every `.nix` file under `modules/` is a flake-parts module, loaded
automatically (files and folders starting with `_` are skipped). Each one
defines a named NixOS module, `flake.modules.nixos.<name>`, and/or packages.

- `modules/hosts/<host>/` — the host: which modules it uses, plus facts that
  only apply to that machine. Nothing is enabled unless a host lists it.
- `modules/{base,desktop,audio,gaming,dev}/` — one feature per file. Each
  folder's `default.nix` is an aggregate of the same name that imports the
  folder's modules, so a host can take the folder whole or pick single names.
- `modules/{hardware,services,printing}/` — single features a host picks
  by name.
- `modules/users/` — one folder per user.
- `modules/flake/` — flake plumbing: systems, nixpkgs, formatter, dev shell.

Adding a feature: create the file, then add its name to the folder's
`default.nix` or to a host.
