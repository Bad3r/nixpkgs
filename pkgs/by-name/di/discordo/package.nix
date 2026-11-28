{
  lib,
  stdenv,
  buildGo127Module,
  fetchFromGitHub,
  nix-update-script,
  libpulseaudio,
  makeWrapper,
  xdg-utils,
  zenity,
}:

buildGo127Module (finalAttrs: {
  pname = "discordo";
  version = "0-unstable-2026-11-17";

  src = fetchFromGitHub {
    owner = "ayn2op";
    repo = "discordo";
    rev = "976d7584f1a9db706c4304eba0d2b1782ffc4450";
    hash = "sha256-RlK4+Fq5hfM1YqTRDjd+daHBbuyD3GvuXYeuJehIRSs=";
  };

  # https://github.com/ayn2op/discordo/pull/823 removed notifications.sound; this runs a command instead.
  patches = [ ./notifications-command.patch ];

  vendorHash = "sha256-7M1jZvuhT58TwcXe78TOuwWh6yRIfmcGgP+2P8ssv2A=";

  env.CGO_ENABLED = 1;

  ldflags = [
    "-s"
  ];

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    makeWrapper
  ];

  postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    wrapProgram $out/bin/discordo \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ libpulseaudio ]} \
      --prefix PATH : ${
        lib.makeBinPath [
          xdg-utils
          zenity
        ]
      }
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version=branch" ];
  };

  meta = {
    description = "Lightweight, secure, and feature-rich Discord terminal client";
    homepage = "https://github.com/ayn2op/discordo";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      arian-d
      siphc
    ];
    mainProgram = "discordo";
  };
})
