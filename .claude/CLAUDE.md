# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A Nix flake packaging the prebuilt Floorp browser binary (`floorp-bin`), vendored from nixpkgs after it was removed upstream (NixOS/nixpkgs@8dd7211, nixpkgs PR #594421). It's a personal-use flake; there is no Floorp source build here, only repackaging of upstream release artifacts.

## Commands

```sh
nix build .#floorp-bin --print-build-logs   # wrapped browser (also the default package)
nix build .#floorp-bin-unwrapped            # raw repackaged binary, no wrapFirefox
nix fmt                                     # treefmt: nix, shell, json, yaml
./update.sh                                 # bump sources.json to latest GitHub release (needs curl/jq via nix-shell)
```

Smoke test, as CI runs it after a build:

```sh
HOME=$(mktemp -d) ./result/bin/floorp --version
HOME=$(mktemp -d) timeout 90 ./result/bin/floorp --headless --screenshot "$PWD/shot.png" "data:text/html,<h1>ok</h1>"
```

There are no `checks` outputs or tests beyond this.

## Architecture

- `sources.json` is the single source of truth for version, URLs and sha256 per system (`x86_64-linux`, `aarch64-linux`, `aarch64-darwin`). `package.nix` reads it with `lib.importJSON`, and `meta.platforms` is derived from its keys, so adding/removing a system there changes supported platforms.
- `package.nix` builds `floorp-bin-unwrapped`: on Linux it autopatchelfs the tarball (using `patchelfUnstable` with `--no-clobber-old-sections` because of Firefox's relrhack), deletes the updater, and installs an enterprise `policies.json` with `DisableAppUpdate`. On Darwin it unpacks the `.dmg` with `undmg` and skips fixup to keep code signing intact. The `passthru` attrs (`binaryName`, `libName`, `applicationName`, etc.) are what `wrapFirefox` consumes.
- `flake.nix` exposes `overlays.default` (defines `floorp-bin-unwrapped` and `floorp-bin = wrapFirefox floorp-bin-unwrapped`), and `packages` are built by applying that overlay to nixpkgs for each system from `nix-systems/default`.
- `update.sh` queries the GitHub releases API and rewrites `sources.json` wholesale, mapping asset names (`linux-aarch64`, `linux-x86_64`, `macOS-universal`) to Nix systems and taking sha256 from GitHub's asset `digest` field (hex, not SRI).
- `.forgejo/workflows/update.yml` runs daily on the Forgejo instance (the canonical repo; GitHub is only a push mirror, so anything committed on GitHub gets force-overwritten — don't add `.github/workflows`). It runs in a `nixos/nix` container on the `docker` runner label, which has no Node, so it uses no JS actions: checkout and push are plain `git` with `secrets.UPDATE_TOKEN` falling back to the automatic token. Steps: `update.sh` → validates the new `sources.json` (semver, URL contains `/v<version>/`, 64-hex sha256, version strictly newer) → builds → smoke tests (with `MOZ_DISABLE_CONTENT_SANDBOX=1`) → commits `floorp-bin: update to <version>` directly to `main`. Only `x86_64-linux` is built/validated in CI.

## Formatting note

`format/treefmt.nix` enables both alejandra (priority 1) and nixfmt (priority 2); nixfmt runs last, so committed Nix code is in nixfmt style.
