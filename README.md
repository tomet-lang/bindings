<!-- Generated from tmtroot/readme.tmt. Edit that, then `tomet-convert .`. -->

# Tomet Bindings

Tomet for other languages and frameworks. The documents are read with `tomet`'s crates and converted with `tomet-convert`'s; this repository is what hands that to JavaScript, Python, Java and the web frameworks.

## What is here

- `crates/core` (`tomet-binding`) -- What the bindings hand out and take: a vault to read documents in, the processed document, and the diagnostics about it. Shared by the bindings of each language.
- `js` (`@tomet/wasm`) -- JavaScript, through WebAssembly.
- `python` (`tomet` on PyPI) -- Python.
- `java` (`org.tomet:tomet`) -- Java.
- `schema` -- The JSON Schemas of the AST wire format, of plain data and of what the bindings hand out (`schema/README.md`).
- `astro`, `react`, `svelte` (`@tomet/astro`, `@tomet/react`, `@tomet/svelte`) -- The packages for those frameworks, on `@tomet/wasm`.
- `app` -- Writes the schemas and the TypeScript declarations of `@tomet/wasm` (`js/ast.d.ts`, `js/binding.d.ts`) from the Rust types. `just docs` runs it, and `just docs-check` runs it with `--check`.

The bindings' behaviour is specified under `tmtroot/spec/bindings`.

## Building and Testing

```bash
just build
just test
just clippy
just docs-check
```

The Nix packages are `tomet-wasm` (the `@tomet/wasm` package directory) and `tomet-astro`.

