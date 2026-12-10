set quiet := true
set no-exit-message := true

nix := require('nix')

machine := env('CONFIG_MACHINE_NAME', `hostname -s`)
flavor  := if os() == "macos" { "darwin" } else if path_exists("/etc/NIXOS") == "true" { "os" } else { "home" }
target  := if flavor == "home" { "-c " + machine } else { "-H " + machine }

flags := if env('CONFIG_PRIVATE_URL', "") != "" { "--override-input private " + env('CONFIG_PRIVATE_URL', "")} else { "" }

default: switch

build:
  nh {{ flavor }} build .# {{ target }} -- {{ flags }}

switch:
  nh {{ flavor }} switch .# {{ target }} -- {{ flags }}

[linux]
boot:
  nh os boot .# -H {{ machine }} -- {{ flags }}

[linux]
bootstrap:
  #!/usr/bin/env nix
  #!nix shell --inputs-from . nixpkgs-unstable#nh --command sh
  {{ just_executable() }}

update:
  {{ nix }} flake update
  {{ if os() == "macos" { just_executable() + " brew" } else { "" } }}

[macos]
brew:
  brew update
  brew upgrade --greedy

check:
  {{ nix }} flake check {{ flags }}

fmt:
  {{ nix }} fmt

clean:
  {{ nix }} store gc -v
  {{ nix }} store optimise -v
