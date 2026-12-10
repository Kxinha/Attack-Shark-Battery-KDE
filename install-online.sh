#!/usr/bin/env bash
# Downloads the latest release, checks its SHA256 and installs it.
#   curl -fsSL https://raw.githubusercontent.com/Kxinha/Attack-Shark-Battery-KDE/main/install-online.sh | bash
set -euo pipefail

main() {
  local name=attack-shark-battery-kde tmp base file
  tmp="$(mktemp -d)"
  trap "rm -rf '$tmp'" EXIT
  for base in https://github.com/Kxinha/Attack-Shark-Battery-KDE/releases/latest/download \
              https://gitlab.com/kxinha/Attack-Shark-Battery-KDE/-/releases/permalink/latest/downloads; do
    curl -fsSL "$base/SHA256SUMS" -o "$tmp/SHA256SUMS" && break
  done
  file="$(awk '{print $2}' "$tmp/SHA256SUMS" | grep "^$name-.*\.tar\.gz$")"
  curl -fL --progress-bar "$base/$file" -o "$tmp/$file"
  (cd "$tmp" && sha256sum -c --quiet SHA256SUMS)
  mkdir "$tmp/src"
  tar xzf "$tmp/$file" -C "$tmp/src" --strip-components=1
  bash "$tmp/src/install.sh" </dev/null
}
main
