#!/usr/bin/env bash
# Bumps flake.nix to a released tag and refreshes the binary SHA-256 hashes.
#
# Usage: ./update-flake.sh v0.1.0
# Env:   AUTO_PUSH=true (set by release.yml) commits and pushes the bump.
set -euo pipefail

TAG="${1:?usage: update-flake.sh <tag>}"
FLAKE="flake.nix"
VERSION="${TAG#v}"

sha() {
  curl -fsSL \
    "https://github.com/swcstudiospace/aimeecodes/releases/download/${TAG}/$1" |
    shasum -a 256 | awk '{print $1}'
}

SHA_X86_64_LINUX=$(sha "aimee-x86_64-unknown-linux-gnu")
SHA_AARCH64_LINUX=$(sha "aimee-aarch64-unknown-linux-gnu")
SHA_X86_64_DARWIN=$(sha "aimee-x86_64-apple-darwin")
SHA_AARCH64_DARWIN=$(sha "aimee-aarch64-apple-darwin")

# Only the `hashes` map matches: the `targets` map values contain letters and
# hyphens outside the [0-9a-fA-F_] hash class.
sed -i \
  -e "s|version = \"[^\"]*\"|version = \"${VERSION}\"|" \
  -e "s|x86_64-linux = \"[0-9a-fA-F_]*\"|x86_64-linux = \"${SHA_X86_64_LINUX}\"|" \
  -e "s|aarch64-linux = \"[0-9a-fA-F_]*\"|aarch64-linux = \"${SHA_AARCH64_LINUX}\"|" \
  -e "s|x86_64-darwin = \"[0-9a-fA-F_]*\"|x86_64-darwin = \"${SHA_X86_64_DARWIN}\"|" \
  -e "s|aarch64-darwin = \"[0-9a-fA-F_]*\"|aarch64-darwin = \"${SHA_AARCH64_DARWIN}\"|" \
  "$FLAKE"

echo "flake.nix updated to ${TAG}"

if [[ "${AUTO_PUSH:-false}" == "true" ]]; then
  git config user.name "aimee-release-bot"
  git config user.email "noreply@aimeecodes.dev"
  git add "$FLAKE"
  git diff --cached --quiet ||
    git commit -m "chore: release ${TAG}" \
      -m "Co-Authored-By: AimeeCodes <noreply@aimeecodes.dev>"
  git push origin main
fi
