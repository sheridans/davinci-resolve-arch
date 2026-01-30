#!/usr/bin/bash
# DaVinci Resolve Studio launcher
# Uses DaVinci's bundled libraries

# Set library path to prefer DaVinci's bundled libraries
# This ensures pango uses DaVinci's glib instead of system glib
export LD_LIBRARY_PATH="/opt/resolve/libs:$LD_LIBRARY_PATH"

exec "/opt/resolve/bin/resolve" "$@"
