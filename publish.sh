#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

publish() {
    local crate="$1"
    echo "Publishing ${crate}..."
    cargo publish -p "$crate" --locked
}

wait_for_registry() {
    local crate="$1"
    local version="$2"

    echo "Waiting for ${crate} ${version} on crates.io..."
    for _ in {1..60}; do
        if cargo info "${crate}@${version}" >/dev/null 2>&1; then
            return
        fi
        sleep 5
    done

    echo "Timed out waiting for ${crate} ${version} to appear on crates.io." >&2
    exit 1
}

# Dependency order matters: ptv cannot be published until its versioned
# dependencies are available from crates.io.
publish ptvrs-codegen
wait_for_registry ptvrs-codegen 0.1.0

publish ptvrs-macros
wait_for_registry ptvrs-macros 0.1.0

publish ptv
