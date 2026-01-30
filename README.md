# DaVinci Resolve Studio - Arch Linux Package (PKGBUILD)

A stable PKGBUILD for installing DaVinci Resolve Studio on Arch Linux and Arch-based distros (Manjaro, EndeavourOS, etc). Avoids the common `libc++` segfault and `glib` symbol errors that occur after system updates.

[![Buy Me A Coffee](https://img.shields.io/badge/Buy%20Me%20A%20Coffee-support-yellow?style=flat&logo=buy-me-a-coffee)](https://buymeacoffee.com/sheridans)

## Approach

The [AUR package](https://aur.archlinux.org/packages/davinci-resolve-studio) takes a thorough approach, replacing bundled libraries with system versions for better Arch integration. That works well but can require maintenance after system updates on a rolling release.

This package takes a different approach - keeping most of DaVinci's bundled libraries intact:

- **Keeps bundled libraries** - Uses DaVinci's own Qt5, libc++, plugins, etc.
- **Minimal patching** - No patchelf, no RPATH manipulation
- **One critical replacement** - System glib (required for pango compatibility)
- **4 dependencies** instead of 23
- **Tested through full system updates** without breakage

## Installation

### Prerequisites
- Download DaVinci Resolve Studio `.zip` from [Blackmagic Design](https://www.blackmagicdesign.com/support/family/davinci-resolve-and-fusion)
- `base-devel` installed
- `libpng12` from AUR: `yay -S libpng12`

### Build and Install
```bash
# Clone this repo
git clone https://github.com/sheridans/davinci-resolve-arch.git
cd davinci-resolve-arch

# Place downloaded zip here
mv ~/Downloads/DaVinci_Resolve_Studio_20.3.1_Linux.zip .

# Build and install
makepkg -si
```

### Launch
```bash
davinci-resolve-studio
```

## Updating to a New Version

```bash
# Download new zip from Blackmagic, place in repo root, then:
./scripts/update-version.sh 20.4.0
```

The script automatically calculates the checksum, updates the PKGBUILD, and builds the package.

## How It Works

DaVinci Resolve ships as an AppImage containing all its dependencies. Instead of replacing bundled libraries with system ones (which breaks on updates), we keep them and only replace what's absolutely necessary.

### The glib Compromise

DaVinci doesn't bundle pango (font rendering). System pango requires matching system glib. So we replace glib/gio/gmodule with system versions - this is the ONE library set we must replace.

### Bundled libc++

DaVinci is compiled with a specific version of libc++ (LLVM's C++ runtime). By keeping the bundled version, system updates to libc++ won't affect DaVinci.

## Dependencies

### Required (4 total)
- `libpng12` (AUR) - Legacy PNG library
- `opencl-driver` - GPU compute
- `fuse2` - AppImage FUSE support
- `libxcrypt-compat` - Compatibility library

### Optional
- `cuda` - NVIDIA GPU acceleration
- `rocm-opencl-runtime` - AMD GPU acceleration

## Current Version

DaVinci Resolve Studio: **20.3.1**

## Common Issues This Package Fixes

**Segfault after system update:**
```
/opt/resolve/bin/resolve: Symbol `_ZNSt3__14cerrE' has different size in shared object, consider re-linking
Segmentation fault (core dumped)
```
Caused by system `libc++` updates. This package uses DaVinci's bundled `libc++` instead.

**Symbol lookup error:**
```
/opt/resolve/bin/resolve: symbol lookup error: /usr/lib/libpango-1.0.so.0: undefined symbol: g_once_init_leave_pointer
```
Caused by mismatched glib/pango versions. This package replaces glib with the system version to maintain compatibility.

**License activation failure:**
The `.license` directory needs correct ownership. The install script handles this automatically.

## License

DaVinci Resolve Studio is commercial software requiring a license key or dongle.
This packaging is for convenience only.
