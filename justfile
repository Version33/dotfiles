# NixOS Configuration Management

# Default recipe to display help
default:
    @just --list

# Build and switch to the new configuration (nh bundles nom output + nvd diff)
switch:
    nh os switch .

# Build and switch (plain output, fallback option)
switch-plain:
    sudo nixos-rebuild switch --flake .#k0or

# Build and set as boot default without activating now
boot:
    nh os boot .

# Build without switching
build:
    nh os build .

# Update tack pins and godot, switch to new config, and commit the bump
update:
    nix run .#update && if git diff --quiet .tack modules/dev/godot.nix; then echo "No updates."; else just switch && git commit .tack modules/dev/godot.nix -m "chore(lock): $(date -I) input bump"; fi

# Update specific pin (e.g., just update-input nixpkgs)
update-input INPUT:
    tack update {{INPUT}}

# Show which pins have moved upstream, without touching the lock
look:
    tack look

# Build and test the new configuration without making it default
test:
    nh os test .

# Build and test (plain output, fallback option)
test-plain:
    sudo nixos-rebuild test --flake .#k0or

# Format all nix files
fmt:
    nix fmt

# Check for issues with statix
check:
    statix check .

# Find and remove unused code
deadcode:
    deadnix .

# Check flake and show any errors (with nom for better output)
flake-check:
    nom flake check

# Check flake (plain output, fallback option)
flake-check-plain:
    nix flake check

# Show locked pins and their transitive inputs
pins:
    tack tree

# Show what would be built/downloaded
dry-run:
    nh os build --dry .

# Clean up old generations (keeps last 3 and anything newer than 14 days)
clean:
    nh clean all --keep-since 14d --keep 3

# List all generations
generations:
    sudo nix-env --list-generations --profile /nix/var/nix/profiles/system

# Show disk usage of /nix, plus the current system's closure size
disk-usage:
    df -h /nix
    nix path-info -Sh /run/current-system

# Optimize nix store
optimize:
    sudo nix-store --optimize

# Show system configuration diff
diff:
    nh os build --out-link ./result .
    nix store diff-closures /run/current-system ./result

# Git commit with conventional message
commit MESSAGE:
    git add .
    git commit -m '{{MESSAGE}}'

# Quick commit and switch
quick MESSAGE: switch (commit MESSAGE)

# Show dependency tree (requires nix-tree)
tree:
    nix-tree /run/current-system

# Search for a package
search PACKAGE:
    nix search nixpkgs {{PACKAGE}}

# Enter development shell
dev:
    nix develop

# --- homeserver (built here, pushed with deploy-rs, which comes from the dev shell) ---

deploy_cmd := "nix develop --command deploy .#homeserver"

# Build the server's system without deploying
server-build:
    nix build --no-link .#nixosConfigurations.homeserver.config.system.build.toplevel

# Deploy to the server (push closure, activate with magic rollback)
deploy:
    {{ deploy_cmd }}

# Push and evaluate the activation on the server without switching to it
deploy-dry:
    {{ deploy_cmd }} --dry-activate

# Deploy, but only make the config active from the next boot
deploy-boot:
    {{ deploy_cmd }} --boot

# Deploy prompting for the sudo password; needed before the NOPASSWD rule is live
deploy-interactive:
    {{ deploy_cmd }} --interactive-sudo true

# Roll the server back to its previous system generation
server-rollback:
    ssh -t homeserver "sudo nix-env --rollback -p /nix/var/nix/profiles/system && sudo /nix/var/nix/profiles/system/bin/switch-to-configuration switch"

# Closure diff: server's running system vs a fresh local build (needs its closure locally)
server-diff:
    nix store diff-closures "$(ssh homeserver readlink -f /run/current-system)" "$(nix build --no-link --print-out-paths .#nixosConfigurations.homeserver.config.system.build.toplevel)"

# Clean up old generations on the server (keeps last 30 days)
server-clean:
    ssh -t homeserver "sudo nix-collect-garbage --delete-older-than 30d"

# List the server's system generations
server-generations:
    ssh homeserver "sudo nix-env --list-generations --profile /nix/var/nix/profiles/system"
