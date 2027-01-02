#!/usr/bin/env bash
# Track the official Neovim nightly x86_64 Linux tarball via the release page.
. "$(dirname "$0")/lib.sh"

target=dist/nix/neovim-nightly.nix
release_page="$RUNNER_TEMP/neovim-nightly-release.html"

curl -fsSL --retry 5 --retry-delay 5 --retry-all-errors \
  -o "$release_page" https://github.com/neovim/neovim/releases/tag/nightly
commit=$(python3 - "$release_page" <<'PY'
import re, sys

html = open(sys.argv[1], encoding="utf-8").read()
match = re.search(r'href="/neovim/neovim/commit/([0-9a-f]{40})(?:/hovercard)?"', html)
if not match:
    raise SystemExit("could not find the nightly commit on the GitHub release page")
print(match.group(1))
PY
)
version="nightly-${commit:0:12}"
url=https://github.com/neovim/neovim/releases/download/nightly/nvim-linux-x86_64.tar.gz
log "version: $version"
log "url:     $url"

if is_up_to_date "$target" "$version"; then
  log "already up to date: $version"
  exit 0
fi

tmp_tar="$RUNNER_TEMP/nvim-linux-x86_64.tar.gz"
curl -fsSL --retry 5 --retry-delay 5 --retry-all-errors -o "$tmp_tar" "$url"
hash=$(nix hash file --sri "$tmp_tar")
log "hash: $hash"
sed -i -E \
  -e "s|version = \"[^\"]*\";|version = \"${version}\";|" \
  -e "s|url = \"https://github.com/neovim/neovim/releases/download/nightly/nvim-linux-x86_64.tar.gz\";|url = \"${url}\";|" \
  "$target"
replace_hashes "$target" "$hash"
grep -nE 'version = |url = |hash = ' "$target"

out=$(build_package "$target")
log "built: $out"
test -x "$out/bin/nvim"
"$out/bin/nvim" --version | sed -n '1,3p'

publish_asset "$target"
log "published: $target"
