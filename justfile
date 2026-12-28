# NixOS Configuration Management

# Default recipe to display help
default:
    @just --list

# Build and switch to the new configuration (nh bundles nom output + nvd diff)
switch:
    nh os switch .

# Build and test the new configuration without making it default
test:
    nh os test .

# Build without switching
build:
    nh os build .

# Update tack pins and godot, switch to new config, and commit the bump
update:
    nix run .#update && if git diff --quiet .tack modules/dev/godot.nix; then echo "No updates."; else just switch && git commit .tack modules/dev/godot.nix -m "chore(lock): $(date -I) input bump"; fi

# Format all nix files
fmt:
    nix fmt

# --- homeserver (built here, pushed with deploy-rs, which comes from the dev shell) ---

# Extra deploy-rs flags pass through: --dry-activate, --boot, or
# `--interactive-sudo true` before the NOPASSWD rule is live.

# Deploy to the server (push closure, activate with magic rollback)
deploy *FLAGS:
    nix develop --command deploy .#homeserver {{ FLAGS }}

# Roll the server back to its previous system generation
server-rollback:
    ssh -t homeserver "sudo nix-env --rollback -p /nix/var/nix/profiles/system && sudo /nix/var/nix/profiles/system/bin/switch-to-configuration switch"
