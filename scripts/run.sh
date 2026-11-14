#!/bin/bash
set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
ROOT_DIR="$( cd "$SCRIPT_DIR/.." && pwd )"

# Kill existing instance if running
killall "EvoFox Ronin" 2>/dev/null || true

# Launch application
open "$ROOT_DIR/EvoFox Ronin.app"
echo "==> EvoFox Ronin launched."
