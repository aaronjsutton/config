#!/bin/bash
set -euo pipefail

load_nix() {
  set +u
  for p in /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh \
           /nix/var/nix/profiles/default/etc/profile.d/nix.sh \
           "$HOME/.nix-profile/etc/profile.d/nix.sh"; do
    [[ -e "$p" ]] && . "$p" && break
  done
  set -u
}

# Install nix.
load_nix
if ! command -v nix >/dev/null 2>&1; then
  curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install | sh -s -- --daemon
  load_nix
fi

# One-shot configuraton.
mkdir -p ~/.config/nix

if ! grep -q '^trusted-users' /etc/nix/nix.conf 2>/dev/null; then
  echo "trusted-users = root $USER" | sudo tee -a /etc/nix/nix.conf >/dev/null
  if command -v systemctl >/dev/null 2>&1 && systemctl is-active --quiet nix-daemon; then
    sudo systemctl restart nix-daemon
  else
    sudo pkill nix-daemon || true
  fi
fi

grep -q '^experimental-features' ~/.config/nix/nix.conf 2>/dev/null \
  || echo "experimental-features = nix-command flakes" >> ~/.config/nix/nix.conf

CACHE_PUBLIC_KEY='nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs='
CACHE_URL='https://nix-community.cachix.org'

grep -q '^extra-substituters' ~/.config/nix/nix.conf 2>/dev/null \
  || echo "extra-substituters = $CACHE_URL" >> ~/.config/nix/nix.conf

grep -q '^extra-trusted-public-keys' ~/.config/nix/nix.conf 2>/dev/null \
  || echo "extra-trusted-public-keys = $CACHE_PUBLIC_KEY" >> ~/.config/nix/nix.conf

mkdir -p -m 700 ~/.ssh

GITHUB_PUBLIC_SSH_KEY='github.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl'

grep -qxF "$GITHUB_PUBLIC_SSH_KEY" ~/.ssh/known_hosts 2>/dev/null \
  || echo "$GITHUB_PUBLIC_SSH_KEY" >> ~/.ssh/known_hosts

# Bootstrap home-manager.
cd "$(dirname "$0")"
CONFIG_MACHINE_NAME=kaon nix run --inputs-from . nixpkgs-unstable#just bootstrap
