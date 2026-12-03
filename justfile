# bindings development tasks.

default:
    @just --list

build:
    cargo build --workspace

test:
    cargo test --workspace

clippy:
    cargo clippy --workspace --all-targets

# Generate and update all derived documentation and the published schemas and declarations.
docs:
    cargo run -q -p spec -- schema --out schema
    cargo run -q -p spec -- typescript --out js
    tomet-convert .
    tomet format -i .

# Check that all documents parse, format cleanly, match export targets, and that the schemas and
# declarations are what the Rust types generate.
docs-check:
    tomet check .
    tomet format --check .
    tomet-convert --check .
    twrit check .
    catasto check .
    cargo run -q -p spec -- schema --check --out schema
    cargo run -q -p spec -- typescript --check --out js
