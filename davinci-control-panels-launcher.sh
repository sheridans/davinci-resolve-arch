#!/usr/bin/bash
# DaVinci Control Panels Setup launcher

# Preload Qt6 XCB platform plugin (required for control panels)
export LD_PRELOAD="libQt6XcbQpa.so.6"

exec "/opt/resolve/DaVinci Control Panels Setup/DaVinci Control Panels Setup" "$@"
