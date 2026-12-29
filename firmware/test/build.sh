#!/bin/sh
set -eu

cd "$(dirname "$0")/.."
project=$(mktemp -d)
trap 'rm -rf "$project"' EXIT

# Test a fresh checkout without reading the developer's network settings.
mkdir "$project/include"
cp include/wifi_config.example.h "$project/include/wifi_config.h"
cp -R platformio.ini src "$project/"
pio run -d "$project" -e doorbell -e alert
for board in doorbell alert; do
    test -s "$project/.pio/build/$board/firmware.bin"
done
