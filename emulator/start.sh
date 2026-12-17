#!/usr/bin/env bash
# Start AWS Emulator in Docker on 127.0.0.1:9297. Leave this terminal open; Ctrl+C stops it (and deletes everything).
set -euo pipefail
mkdir -p ~/.aws/emulator
docker run --rm --memory=2g --memory-swap=2g -p 127.0.0.1:9297:9297 \
  -e HOME="$HOME" -v "$HOME/.aws/emulator:$HOME/.aws/emulator" \
  aws-emulator -p 9297 --telemetry off
