#!/bin/sh
# Compile generated-view and plotting checks without linking GTK.
set -eu
"$SUN_EXECUTABLE" build-compile --dynamic
