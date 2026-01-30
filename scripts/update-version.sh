#!/usr/bin/bash
# Update DaVinci Resolve to a new version
# Usage: ./scripts/update-version.sh 20.4.0

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
PKGBUILD_PATH="$REPO_ROOT/PKGBUILD"

if [ $# -ne 1 ]; then
    echo "Usage: $0 <new_version>"
    echo "Example: $0 20.4.0"
    exit 1
fi

NEW_VERSION="$1"
ZIP_FILE="DaVinci_Resolve_Studio_${NEW_VERSION}_Linux.zip"

echo "==> Updating DaVinci Resolve Studio to version $NEW_VERSION"

have_cmd() {
    command -v "$1" >/dev/null 2>&1
}

preflight_checks() {
    local missing=0
    for cmd in sha256sum makepkg sed; do
        if ! have_cmd "$cmd"; then
            echo "ERROR: Required command not found: $cmd"
            missing=1
        fi
    done
    if [ "$missing" -ne 0 ]; then
        exit 1
    fi
}

match_in_file() {
    local pattern="$1"
    local file="$2"
    if have_cmd rg; then
        rg -n "$pattern" "$file" >/dev/null
    else
        grep -qE "$pattern" "$file"
    fi
}

preflight_checks

# Sanity-check PKGBUILD presence
if [ ! -f "$PKGBUILD_PATH" ]; then
    echo "ERROR: PKGBUILD not found: $PKGBUILD_PATH"
    exit 1
fi

# Check if source file exists
if [ ! -f "$REPO_ROOT/$ZIP_FILE" ]; then
    echo ""
    echo "ERROR: Source file not found: $REPO_ROOT/$ZIP_FILE"
    echo ""
    echo "Please download it from:"
    echo "  https://www.blackmagicdesign.com/support/family/davinci-resolve-and-fusion"
    echo ""
    echo "Then place it in: $REPO_ROOT/"
    exit 1
fi

echo "==> Validating PKGBUILD source entry..."
if ! match_in_file "DaVinci_Resolve_Studio_.*_Linux.zip" "$PKGBUILD_PATH"; then
    echo "ERROR: PKGBUILD source entry not found or has unexpected format."
    echo "Please ensure the source line references the DaVinci zip."
    exit 1
fi
if ! match_in_file "DaVinci_Resolve_Studio_${NEW_VERSION}_Linux.zip" "$PKGBUILD_PATH"; then
    echo "==> Updating PKGBUILD source entry to ${ZIP_FILE}..."
    sed -i "s/DaVinci_Resolve_Studio_[0-9.]*_Linux.zip/${ZIP_FILE}/" "$PKGBUILD_PATH"
fi

echo "==> Calculating SHA256 checksum..."
NEW_SHA256=$(sha256sum "$REPO_ROOT/$ZIP_FILE" | awk '{print $1}')
echo "    SHA256: $NEW_SHA256"

echo "==> Updating PKGBUILD..."
cd "$REPO_ROOT"

# Update version
sed -i "s/^pkgver=.*/pkgver=$NEW_VERSION/" PKGBUILD

# Update checksum (first entry corresponds to the zip)
sed -i "s/^sha256sums=('.*'/sha256sums=('$NEW_SHA256'/" PKGBUILD

# Reset pkgrel to 1 for new version
sed -i "s/^pkgrel=.*/pkgrel=1/" PKGBUILD

echo "==> Verifying PKGBUILD updates..."
if ! match_in_file "^pkgver=${NEW_VERSION}$" PKGBUILD; then
    echo "ERROR: pkgver update failed in PKGBUILD."
    exit 1
fi
if ! match_in_file "^sha256sums=\\('${NEW_SHA256}'" PKGBUILD; then
    echo "ERROR: sha256sums update failed in PKGBUILD."
    exit 1
fi

echo "==> Building package..."
makepkg -si
