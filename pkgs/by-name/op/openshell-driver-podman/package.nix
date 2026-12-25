{
  lib,
  rustPlatform,
  fetchFromGitHub,
  aws-lc,
  openshell,
  versionCheckHook,
  pkg-config,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "openshell-driver-podman";
  inherit (openshell) version;
  __structuredAttrs = true;

  # The desktop repository has no release tags. Use the commit whose Cargo.lock
  # pins the openshell crates to the tag of the packaged gateway.
  src = fetchFromGitHub {
    owner = "ai-openshell";
    repo = "desktop";
    rev = "a3843cb1cce87f50683cc5cda7e37bec01b6697a";
    hash = "sha256-NCwF7zsptbTGw5684IdB/MF+lL+JfYJZTNbFFWq21Cw=";
  };

  cargoHash = "sha256-wnPgu6u3M/ZZ1FKPdy7LbJ+Da09qswzCry1QDd4IET4=";

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [ aws-lc ];

  postPatch = ''
    # build scripts of the vendored openshell crates read ../../proto
    cp -r ${openshell.src}/proto "$cargoDepsCopy/proto"
  '';

  cargoBuildFlags = [
    "--package"
    "openshell-driver-podman"
  ];
  cargoTestFlags = finalAttrs.cargoBuildFlags;

  env = {
    # read by the vendored openshell-core at compile time
    OPENSHELL_GIT_VERSION = finalAttrs.version;
    OPENSHELL_IMAGE_TAG = finalAttrs.version;
  };

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    inherit (openshell.meta) license maintainers;
    description = "Podman compute driver launched by the OpenShell gateway";
    homepage = "https://github.com/ai-openshell/desktop";
    mainProgram = "openshell-driver-podman";
    platforms = lib.platforms.linux;
  };
})
