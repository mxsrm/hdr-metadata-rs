# Justfile

fmt:
    cargo +nightly fmt --all

clippy:
    cargo +nightly clippy --locked --all-targets -- -D warnings

check: clippy test
    cargo fmt --all -- --check
    RUSTDOCFLAGS="-D warnings" cargo doc --locked --no-deps --document-private-items

test:
    cargo test --locked --all-targets

# Check dependencies for advisories, licenses, and sources. Needs network access.
deny:
    cargo deny --locked check

# Check everything in Cargo.lock for advisories. Needs network access.
audit:
    cargo audit --deny warnings

build:
    cargo build --release --locked

# Show the next version and its changelog.
release-preview level:
    ./release.sh {{level}}

# Commit, tag, push and publish a release.
release level:
    ./release.sh {{level}} --execute
