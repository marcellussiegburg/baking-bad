#!/bin/sh
nix build .#bundle
cp -rL result ./baking-bad && zip -r9 baking-bad.zip ./baking-bad
