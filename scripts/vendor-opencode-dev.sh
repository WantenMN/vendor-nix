#!/usr/bin/env bash
# Track the official OpenCode Dev Linux x64 AppImage through its update API.
. "$(dirname "$0")/lib.sh"

target=dist/nix/opencode-dev.nix
api=https://opencode.ai/update/api/dev/desktop/opencode

metadata="$RUNNER_TEMP/opencode-dev-metadata.json"
curl -fsSL --retry 5 --retry-delay 5 --retry-all-errors -o "$metadata" "$api"
readarray -t values < <(python3 - "$metadata" <<'PY'
import json, sys
data = json.load(open(sys.argv[1]))
target = data["metadata"]["targets"]["linux-x64-appimage"]
print(data["version"])
print(target["url"])
print(target["sha256"])
PY
)
version=${values[0]}
url=${values[1]}
sha256=${values[2]}
[ -n "$version" ] && [ -n "$url" ] && [ -n "$sha256" ] || die "invalid dev update metadata"
log "OpenCode Dev version: $version"
log "AppImage URL: $url"

if is_up_to_date "$target" "$version"; then
  log "already up to date: $version"
  exit 0
fi

tmp="$RUNNER_TEMP/opencode-dev.AppImage"
curl -fsSL --retry 5 --retry-delay 5 --retry-all-errors -o "$tmp" "$url"
actual=$(nix hash file --type sha256 --base16 "$tmp")
[ "$actual" = "$sha256" ] || die "AppImage checksum mismatch: expected $sha256, got $actual"
hash=$(nix hash convert --hash-algo sha256 --to sri "$sha256")
log "SRI hash: $hash"

sed -i -E \
  -e "s|version = \"[^\"]*\";|version = \"${version}\";|" \
  -e "s|url = \"https://[^\"]*\";|url = \"${url}\";|" \
  "$target"
replace_hashes "$target" "$hash"
grep -nE 'version = |url = |hash = ' "$target"

out=$(build_package "$target")
log "built: $out"
test -x "$out/bin/opencode-dev" || die "wrapped executable missing"
test -f "$out/share/applications/opencode-dev.desktop" || die "desktop entry missing"

publish_asset "$target"
log "published: $target"
