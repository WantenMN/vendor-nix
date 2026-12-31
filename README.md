# vendor-nix

Nix packaging pointers for upstream binaries that dotfiles installs without
building. **Not upstream releases** — nothing is built here. One daily CI run
tracks all packages, and a failure in one never blocks the others.

Consumed by `pkgs/update-fork-tarballs.sh` in
[dotfiles](https://github.com/WantenMN/dotfiles); every pointer is uploaded to
the [`rolling` release](https://github.com/WantenMN/vendor-nix/releases/tag/rolling)
under its own fixed filename.

| Package | Upstream | Version source | Template |
|---|---|---|---|
| `magpie.nix` | [yetone/magpie](https://github.com/yetone/magpie) | GitHub releases | [`dist/nix/magpie.nix`](dist/nix/magpie.nix) |
| `orca.nix` | [stablyai/orca](https://github.com/stablyai/orca) | GitHub releases (semver) | [`dist/nix/orca.nix`](dist/nix/orca.nix) |
| `todoist.nix` | [todoist.com/downloads/linux](https://www.todoist.com/downloads/linux) | download-page redirect | [`dist/nix/todoist.nix`](dist/nix/todoist.nix) |
| `vscode-insiders.nix` | Microsoft update API | redirect + `code.visualstudio.com/sha` | [`dist/nix/vscode-insiders.nix`](dist/nix/vscode-insiders.nix) |
| `platform-tools.nix` | [Google repository2-3.xml](https://dl.google.com/android/repository/repository2-3.xml) | stable channel revision | [`dist/nix/platform-tools.nix`](dist/nix/platform-tools.nix) |
| `w-flow-vscode.nix` | [WantenMN/w-flow](https://github.com/WantenMN/w-flow) | GitHub releases | [`dist/nix/w-flow-vscode.nix`](dist/nix/w-flow-vscode.nix) |
| `opencode-dev.nix` | [anomalyco/opencode](https://github.com/anomalyco/opencode) | official dev update API (Linux x64 AppImage) | [`dist/nix/opencode-dev.nix`](dist/nix/opencode-dev.nix) |
| `ab-download-manager.nix` | [amir1376/ab-download-manager](https://github.com/amir1376/ab-download-manager) | GitHub latest release (Linux x64 tarball) | [`dist/nix/ab-download-manager.nix`](dist/nix/ab-download-manager.nix) |
| `zed-preview.nix` | [zed.dev/releases/preview](https://zed.dev/releases/preview) | latest preview release (Linux x64 tarball) | [`dist/nix/zed-preview.nix`](dist/nix/zed-preview.nix) |

## Layout

- `.github/workflows/vendor-all.yml` — daily cron plus manual dispatch. A
  `prepare` job ensures the `rolling` release exists; one job per package then
  runs independently (`needs: prepare` only), so failures stay isolated. A
  final `summary` job reports per-package results without affecting publishing.
- `scripts/vendor-<package>.sh` — resolve, download, hash, rewrite the
  template, verify with `nix build`, upload. Shared helpers live in
  `scripts/lib.sh`; jobs compare the template to the published pointer so
  packaging fixes are published even when the upstream version is unchanged.
- `dist/nix/<pointer>.nix` — templates whose `version`/`hash` (and for VSCode,
  `rev`/`url`/`name`) fields CI rewrites in place.

## Manual run

```sh
gh workflow run vendor-all.yml -R WantenMN/vendor-nix
# force regeneration even when upstream version is unchanged:
gh workflow run vendor-all.yml -R WantenMN/vendor-nix -f force=true
```

`orca`, `todoist` and `vscode-insiders` ship proprietary binaries and are
marked `unfree`; consumers need `nixpkgs.config.allowUnfree` or an allowlist.
