#!/usr/bin/env nix-shell
# shellcheck shell=bash
#!nix-shell -i bash -p curl jq

set -euo pipefail
cd "$(dirname "$0")"

currentVersion=$(jq -r .version sources.json)
release=$(curl -fsS https://api.github.com/repos/Floorp-Projects/Floorp/releases/latest)
latestVersion=$(jq -r '.tag_name[1:]' <<<"$release")

if [[ "$currentVersion" == "$latestVersion" ]]; then
	echo "Floorp is up-to-date: ${currentVersion}"
	exit 0
fi

jq '
  {
    version: .tag_name[1:],
    sources: (
      .assets
      | map(
          select(.name | (endswith(".tar.xz") or endswith(".dmg")))
            | {url: .browser_download_url, sha256: (.digest | split(":")[1])}
        )
      | map(
          if .url | contains("linux-aarch64") then {key: "aarch64-linux", value: .}
          elif .url | contains("linux-x86_64") then {key: "x86_64-linux", value: .}
          elif .url | contains("macOS-universal") then {key: "aarch64-darwin", value: .}
          else null end
        )
      | from_entries
    )
  }
' <<<"$release" >sources.json.new

mv sources.json.new sources.json
echo "Updated ${currentVersion} -> ${latestVersion}"
