# Maintainer: Your Name <your@email.com>
# Based on original by: Muflone, Alex S., Jonathon Fernyhough

# SIMPLIFIED APPROACH: Keeps DaVinci's bundled libraries instead of replacing them

_pkgname=resolve
pkgname=davinci-resolve-studio
pkgver=20.3.2
pkgrel=1
pkgdesc='Professional A/V post-production software suite from Blackmagic Design. Studio edition, requires license key or license dongle.'
arch=('x86_64')
url="https://www.blackmagicdesign.com/support/family/davinci-resolve-and-fusion"
license=('LicenseRef-Commercial')

# SIMPLIFIED DEPENDENCIES: Only what we actually need from system
depends=(
    'libpng12'       # Older libpng version (AUR)
    'opencl-driver'  # GPU compute
    'fuse2'          # For AppImage FUSE support
    'libxcrypt-compat'
)

# Optional dependencies for better integration
optdepends=(
    'libpng: Alternative PNG library'
    'cuda: NVIDIA GPU acceleration'
    'rocm-opencl-runtime: AMD GPU acceleration'
)

makedepends=('libarchive')

conflicts=('davinci-resolve' 'davinci-resolve-beta' 'davinci-resolve-studio-beta')

source=("file://DaVinci_Resolve_Studio_${pkgver}_Linux.zip"
        "davinci-resolve-launcher.sh"
        "davinci-control-panels-launcher.sh")

sha256sums=('5fbd904996158b907bc755511580aca59f6374977fac956f2eccd86c0dbe3bf8'
            'SKIP'
            'SKIP')

install="${pkgname}.install"
options=('!strip')  # Don't strip DaVinci's binaries

prepare() {
  msg2 "Extracting AppImage..."
  chmod u+x "./DaVinci_Resolve_Studio_${pkgver}_Linux.run"
  "./DaVinci_Resolve_Studio_${pkgver}_Linux.run" --appimage-extract

  # Fix permissions
  chmod -R u+rwX,go+rX,go-w "squashfs-root"

  msg2 "Extracting control panels framework..."
  pushd "squashfs-root/share/panels"
  tar -zxf dvpanel-framework-linux-x86_64.tgz
  chmod -R u+rwX,go+rX,go-w "lib"
  mv *.so "${srcdir}/squashfs-root/libs"
  mv lib/* "${srcdir}/squashfs-root/libs"
  popd

  # Remove installer cruft
  rm -rf squashfs-root/installer squashfs-root/installer* \
         squashfs-root/AppRun squashfs-root/AppRun*

  # Fix directory permissions
  find "squashfs-root" -type d -exec chmod 0755 {} \;

  # Fix ELF binary permissions
  while IFS= read -r -d '' _file; do
    [[ -f "${_file}" && $(od -t x1 -N 4 "${_file}") == *"7f 45 4c 46"* ]] || continue
    chmod 0755 "${_file}"
  done < <(find "squashfs-root" -type f -print0)

  # SIMPLIFIED PATCHING: Only fix desktop files, keep bundled libraries
  msg2 "Fixing desktop files..."
  while IFS= read -r -d '' _file; do
    sed -i "s|RESOLVE_INSTALL_LOCATION|/opt/${_pkgname}|g" "${_file}"
  done < <(find . -type f \( -name "*.desktop" -o -name "*.directory" -o -name "*.menu" \) -print0)

  # Fix desktop file entries
  sed -i 's#Exec=.*#Exec=davinci-resolve-studio#' \
    "squashfs-root/share/DaVinciResolve.desktop"
  sed -i 's#Exec=.*#Exec=davinci-control-panels-setup#' \
    "squashfs-root/share/DaVinciControlPanelsSetup.desktop"

  # Fix icon references
  sed -i 's#Icon=.*#Icon=davinci-resolve#' \
    "squashfs-root/share/DaVinciResolve.desktop"
  sed -i 's#Icon=.*#Icon=davinci-resolve-panels-setup#' \
    "squashfs-root/share/DaVinciControlPanelsSetup.desktop"
  sed -i 's#Icon=.*#Icon=blackmagicraw-player#' \
    "squashfs-root/share/blackmagicraw-player.desktop"
  sed -i 's#Icon=.*#Icon=blackmagicraw-speedtest#' \
    "squashfs-root/share/blackmagicraw-speedtest.desktop"

  # Add WM class for proper window management
  echo "StartupWMClass=resolve" >> "squashfs-root/share/DaVinciResolve.desktop"

  # Create udev rule for control panels (USB vendor ID 096e = Blackmagic)
  echo 'SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTRS{idVendor}=="096e", MODE="0666"' > \
    "squashfs-root/share/etc/udev/rules.d/99-DavinciPanel.rules"

  # Symlink BlackmagicRAW API for convenience
  ln -s "../BlackmagicRAWPlayer/BlackmagicRawAPI" "squashfs-root/bin/"

  # CRITICAL: Replace DaVinci's old glib with system glib
  # This is necessary because DaVinci doesn't bundle pango, and system pango
  # requires a matching glib version. Without this, you get symbol errors.
  msg2 "Replacing bundled glib with system glib (required for pango compatibility)..."
  rm "squashfs-root/libs/libglib-2.0.so"* \
     "squashfs-root/libs/libgio-2.0.so"* \
     "squashfs-root/libs/libgmodule-2.0.so"* 2>/dev/null || true
  ln -s /usr/lib/libglib-2.0.so.0 "squashfs-root/libs/libglib-2.0.so.0"
  ln -s /usr/lib/libgio-2.0.so.0 "squashfs-root/libs/libgio-2.0.so.0"
  ln -s /usr/lib/libgmodule-2.0.so.0 "squashfs-root/libs/libgmodule-2.0.so.0"
  ln -s /usr/lib/libgdk_pixbuf-2.0.so.0 "squashfs-root/libs/libgdk_pixbuf-2.0.so.0"
}

package() {
  msg2 "Installing to /opt/${_pkgname}..."

  # Install main application
  install -d -m 0755 "${pkgdir}/opt/${_pkgname}"
  cp -rf squashfs-root/* "${pkgdir}/opt/${_pkgname}"

  # Install launchers
  install -D -m 0755 "${srcdir}/davinci-resolve-launcher.sh" \
    "${pkgdir}/usr/bin/${pkgname}"
  install -D -m 0755 "${srcdir}/davinci-control-panels-launcher.sh" \
    "${pkgdir}/usr/bin/davinci-control-panels-setup"

  pushd "${pkgdir}/opt/${_pkgname}"

  # Install config files
  install -D -m 0644 -t "${pkgdir}/opt/${_pkgname}/configs" \
    "share/default-config.dat" \
    "share/log-conf.xml"

  # Install DolbyVision config
  install -D -m 0644 -t "${pkgdir}/opt/${_pkgname}/DolbyVision" \
    "share/default_cm_config.bin"

  # Create necessary directories
  install -d -m 0755 "${pkgdir}/opt/${_pkgname}/.license"
  install -d -m 0755 "${pkgdir}/opt/${_pkgname}/Apple Immersive/Calibration"

  # Install desktop integration
  install -D -m 0644 -t "${pkgdir}/usr/share/applications" \
    "share/DaVinciResolve.desktop" \
    "share/DaVinciControlPanelsSetup.desktop" \
    "share/blackmagicraw-player.desktop" \
    "share/blackmagicraw-speedtest.desktop"

  install -D -m 0644 -t "${pkgdir}/usr/share/desktop-directories" \
    "share/DaVinciResolve.directory"

  install -D -m 0644 -t "${pkgdir}/etc/xdg/menus" \
    "share/DaVinciResolve.menu"

  # Install icons
  install -D -m 0644 -t "${pkgdir}/usr/share/icons/hicolor/64x64/apps" \
    "graphics/DV_Resolve.png" \
    "graphics/DV_ResolveProj.png"
  install -D -m 0644 "graphics/DV_Resolve.png" \
    "${pkgdir}/usr/share/icons/hicolor/128x128/apps/davinci-resolve.png"
  install -D -m 0644 "graphics/DV_Panels.png" \
    "${pkgdir}/usr/share/icons/hicolor/128x128/apps/davinci-resolve-panels-setup.png"
  install -D -m 0644 "graphics/blackmagicraw-player_256x256_apps.png" \
    "${pkgdir}/usr/share/icons/hicolor/256x256/apps/blackmagicraw-player.png"
  install -D -m 0644 "graphics/blackmagicraw-speedtest_256x256_apps.png" \
    "${pkgdir}/usr/share/icons/hicolor/256x256/apps/blackmagicraw-speedtest.png"

  # Install MIME types
  install -D -m 0644 -t "${pkgdir}/usr/share/mime/packages" \
    "share/resolve.xml"

  # Install udev rules
  install -D -m 0644 -t "${pkgdir}/usr/lib/udev/rules.d" \
    "share/etc/udev/rules.d"/{99-BlackmagicDevices.rules,99-ResolveKeyboardHID.rules,99-DavinciPanel.rules}

  popd

  # Fix .license directory permissions for license activation
  msg2 "Fixing .license directory permissions..."
  chmod 755 "${pkgdir}/opt/${_pkgname}/.license"

  msg2 "Installation complete!"
  msg2 "Note: This package uses DaVinci's bundled libraries for stability,"
  msg2 "      except glib which must use system version for pango compatibility."
}
