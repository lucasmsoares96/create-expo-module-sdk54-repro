#!/usr/bin/env bash
# Minimal reproduction: `create-expo-module@sdk-54` crashes and would scaffold the wrong SDK.
# Expected: an Expo SDK 54 module. Actual: it crashes (see crash-output.txt).
set -uo pipefail

npx create-expo-module@sdk-54 my-module
echo "exit code: $?"
