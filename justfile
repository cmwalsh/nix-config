flake := "."
host := `hostname`

default:
    @just --lists

switch:
    nh os switch {{flake}} -H {{host}}

test:
    nh os test {{flake}} -H {{host}}

boot:
    nh os boot {{flake}} -H {{host}}

upgrade:
    nh os switch {{flake}} -H {{host}} --update --ask

check:
    nix flake check {{flake}}

update:
    nix flake update --flake {{flake}}

fmt:
    nix fmt {{flake}}
