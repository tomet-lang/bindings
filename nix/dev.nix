{
  lib,
  pkgs,
  mkShell,
  fenix,
  tomet,
  tomet-convert,
  twrit,
  catasto,
  sisho,
  ...
}:
let
  rustToolchain = fenix.combine [
    (fenix.stable.withComponents [
      "cargo"
      "clippy"
      "rustc"
      "rust-src"
      "rustfmt"
      "rust-analyzer"
    ])
    fenix.targets.wasm32-unknown-unknown.stable.rust-std
  ];
  rustTargetUpper = lib.toUpper (
    builtins.replaceStrings [ "-" ] [ "_" ] pkgs.stdenv.hostPlatform.rust.rustcTarget
  );
in
mkShell {
  buildInputs = with pkgs; [
    tomet
    tomet-convert
    twrit
    catasto
    sisho
    just

    #= Build
    pkg-config

    #= Rust
    rustToolchain
    cargo-edit
    cargo-outdated
    cargo-nextest
    wasm-bindgen-cli
    binaryen # wasm-opt: the size a browser downloads is after this
    twiggy # which crates the wasm size is spent in

    #= Python @dir(python)
    python313

    #= Packages @dir(astro) @dir(react) @dir(svelte)
    nodejs
  ];

  LD_LIBRARY_PATH = lib.makeLibraryPath [
    pkgs.python313
  ];

  PYO3_PYTHON = "${pkgs.python313}/bin/python3";
  PYO3_USE_ABI3_FORWARD_COMPATIBILITY = "1";
  "CARGO_TARGET_${rustTargetUpper}_RUSTFLAGS" = "-C link-args=-Wl,-rpath,${pkgs.python313}/lib";

  shellHook = ''
    echo "🦀📚 Rust Tomet (bindings)"
  '';
}
