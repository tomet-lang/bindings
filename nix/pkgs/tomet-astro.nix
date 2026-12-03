# `@tomet/astro` as an npm package directory, compiled from src/ (never the
# checked-in dist/) and carrying the `@tomet/wasm` of the same revision in its
# own node_modules: Node resolves the import from the package's real path, so
# the renderer cannot come from anywhere else.
{
  lib,
  buildNpmPackage,
  jq,
  tomet-wasm,
}:
let
  npmPackage = lib.importJSON ../../astro/package.json;
in
buildNpmPackage {
  pname = "tomet-astro";
  inherit (npmPackage) version;

  # js/ is here only because the lockfile links `@tomet/wasm` to it;
  # the link is pointed at the built package before anything uses it.
  src = lib.fileset.toSource {
    root = ../..;
    fileset = lib.fileset.unions [
      ../../astro/package.json
      ../../astro/package-lock.json
      ../../astro/tsconfig.json
      ../../astro/README.md
      ../../astro/src
      ../../astro/test
      ../../js/package.json
    ];
  };
  sourceRoot = "source/astro";

  nativeBuildInputs = [ jq ];

  npmDepsHash = "sha256-X/nrl2zw7XyiULomN58Q53t107+svqkVmMIEU5zZB5g=";

  postConfigure = ''
    rm node_modules/@tomet/wasm
    ln -s ${tomet-wasm} node_modules/@tomet/wasm
  '';

  doCheck = true;
  checkPhase = ''
    runHook preCheck
    node --experimental-strip-types --test test/index.test.ts
    runHook postCheck
  '';

  # The installed shape of a package: what `npm pack` ships, without the
  # build-time fields. npm installs a `file:` dependency's devDependencies into
  # it as if it were a project under development, and this one is read-only.
  installPhase = ''
    runHook preInstall
    mkdir -p $out/node_modules/@tomet
    jq 'del(.devDependencies, .scripts)' package.json > $out/package.json
    cp -r README.md dist src $out/
    ln -s ${tomet-wasm} $out/node_modules/@tomet/wasm
    runHook postInstall
  '';

  passthru = { inherit tomet-wasm; };
}
