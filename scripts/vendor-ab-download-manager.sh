#!/usr/bin/env bash
# Track the official AB Download Manager Linux x64 release tarball.
. "$(dirname "$0")/lib.sh"

target=dist/nix/ab-download-manager.nix
metadata="$RUNNER_TEMP/ab-download-manager-release.json"

gh api repos/amir1376/ab-download-manager/releases/latest >"$metadata"
readarray -t values < <(python3 - "$metadata" <<'PY'
import json, sys

release = json.load(open(sys.argv[1]))
tag = release["tag_name"]
version = tag.removeprefix("v")
asset_name = f"ABDownloadManager_{version}_linux_x64.tar.gz"
asset = next((a for a in release["assets"] if a["name"] == asset_name), None)
if asset is None:
    raise SystemExit(f"Linux x64 asset not found in {tag}: {asset_name}")
print(version)
print(asset["browser_download_url"])
PY
)
version=${values[0]:-}
url=${values[1]:-}
[[ "$version" =~ ^[0-9]+(\.[0-9]+)+$ ]] || die "invalid release version: $version"
[ -n "$url" ] || die "failed to resolve Linux x64 release asset"
log "version: $version"
log "url:     $url"

if is_up_to_date "$target" "$version"; then
  log "already up to date: $version"
  exit 0
fi

tmp_tar="$RUNNER_TEMP/ABDownloadManager_${version}_linux_x64.tar.gz"
curl -fsSL --retry 5 --retry-delay 5 --retry-all-errors -o "$tmp_tar" "$url"
hash=$(nix hash file --sri "$tmp_tar")
log "hash: $hash"
sed -i -E \
  -e "s|version = \"[^\"]*\";|version = \"${version}\";|" \
  -e "s|url = \"https://github.com/amir1376/ab-download-manager/releases/download/v[^/]*/ABDownloadManager_[^\"]*\";|url = \"${url}\";|" \
  "$target"
replace_hashes "$target" "$hash"
grep -nE 'version = |url = |hash = ' "$target"

out=$(build_package "$target")
log "built: $out"
test -x "$out/bin/ab-download-manager"
test -x "$out/bin/ab-download-manager-cli"
test -f "$out/share/applications/com.abdownloadmanager.desktop"
test -f "$out/share/pixmaps/ab-download-manager.png"
test -f "$out/share/icons/hicolor/512x512/apps/ab-download-manager.png"
"$out/bin/ab-download-manager-cli" gui run --help | grep -q -- '--background'

publish_asset "$target"
log "published: $target"
