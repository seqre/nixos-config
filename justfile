# Run on the machine itself; nixos-rebuild builds nixosConfigurations.<hostname>.

host := `hostname`
# seculab reads /etc/nixos/secrets/arr-apikey at evaluation time (hosts/seculab/homelab/arr-stack.nix).
impure := if host == "seculab" { "--impure" } else { "" }
# Root-owned checkouts (seculab) need sudo to write flake.lock.
sudo := `[ -w flake.lock ] || echo sudo`

default:
    @just --list

# Update all flake inputs, or only the named ones: `just update eventually`
update *inputs:
    {{ sudo }} nix flake update {{ inputs }}

# Build this machine's configuration and switch to it
switch:
    sudo nixos-rebuild switch --flake .#{{ host }} {{ impure }}

# Update all flake inputs, then switch
upgrade: update switch
