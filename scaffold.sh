#!/bin/bash

set -e

SCRIPT_DIRECTORY=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

case "${1:-}" in
  frontend)
    shift
    exec "$SCRIPT_DIRECTORY/scaffold-frontend.sh" "$@"
    ;;
  *)
    printf "Usage: %s frontend [options]\n" "$0"
    exit 1
    ;;
esac
