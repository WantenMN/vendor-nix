#!/usr/bin/env bash
# Track the official Zed Preview x86_64 Linux tarball.
. "$(dirname "$0")/lib.sh"

target=dist/nix/zed-preview.nix
release_page="$RUNNER_TEMP/zed-preview-releases.html"

curl -fsSL --retry 5 --retry-delay 5 --retry-all-errors \
  -o "$release_page" https://zed.dev/releases/preview
version=$(python3 - "$release_page" <<'PY'
import re, sys

html = open(sys.argv[1], encoding="utf-8").read()
versions = re.findall(r'href="/releases/preview/([0-9]+\.[0-9]+\.[0-9]+)"', html)
if not versions:
    raise SystemExit("could not find the latest preview version on zed.dev")
print(versions[0])
PY
)
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "invalid preview version: $version"
url="https://zed.dev/api/releases/preview/${version}/zed-linux-x86_64.tar.gz"
log "version: $version"
log "url:     $url"

if is_up_to_date "$target" "$version"; then
  log "already up to date: $version"
  exit 0
fi

tmp_tar="$RUNNER_TEMP/zed-preview-linux-x86_64.tar.gz"
curl -fsSL --retry 5 --retry-delay 5 --retry-all-errors -o "$tmp_tar" "$url"
hash=$(nix hash file --sri "$tmp_tar")
log "hash: $hash"
sed -i -E \
  -e "s|version = \"[^\"]*\";|version = \"${version}\";|" \
  -e "s|https://zed.dev/api/releases/preview/[^/]*/zed-linux-x86_64.tar.gz|${url}|" \
  "$target"
replace_hashes "$target" "$hash"
grep -nE 'version = |url = |hash = ' "$target"

out=$(build_package "$target")
log "built: $out"
test -x "$out/bin/zed"
test -x "$out/bin/zeditor"
test -f "$out/share/applications/dev.zed.Zed-Preview.desktop"
test -f "$out/share/icons/hicolor/512x512/apps/zed.png"
version_output=$("$out/bin/zed" --version)
printf '%s\n' "$version_output" | sed -n '1,3p'
printf '%s\n' "$version_output" | grep -Fq "$version" \
  || die "packaged Zed reports a different version than $version"

publish_asset "$target"
log "published: $target"
