{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  alsa-lib,
  fontconfig,
  freetype,
  glib,
  libGL,
  libx11,
  libxext,
  libxi,
  libxkbcommon,
  libxrender,
  libxtst,
  wayland,
  zlib,
}:

# Tasks.org desktop app. Upstream only ships prebuilt binaries: a Java app
# with its own bundled runtime and native libraries. autoPatchelfHook points
# those at Nix store libraries instead of /usr/lib.
stdenv.mkDerivation rec {
  pname = "tasks-org";
  version = "15.14.2";

  src = fetchurl {
    url = "https://update.tasks.org/tasks-org-${version}-linux-amd64.tar.gz";
    hash = "sha256-LebX75/bnlQhwuMABK2fosf/u7svBX/V7zGQopg678w=";
  };

  nativeBuildInputs = [ autoPatchelfHook ];

  buildInputs = [
    stdenv.cc.cc.lib
    alsa-lib
    fontconfig
    freetype
    glib # notifications
    libGL
    libx11
    libxext
    libxi
    libxkbcommon
    libxrender
    libxtst
    wayland
    zlib
  ];

  installPhase = ''
    runHook preInstall

    # The launcher finds lib/ relative to itself, so keep the layout intact
    mkdir -p $out/opt/tasks-org $out/bin
    cp -r bin lib $out/opt/tasks-org/
    cp -r share $out/
    ln -s $out/opt/tasks-org/bin/tasks-org $out/bin/tasks-org

    substituteInPlace $out/share/applications/org.tasks.desktop \
      --replace-fail "Exec=/usr/lib/tasksorg-llc/tasks-org/bin/tasks-org" "Exec=tasks-org"

    runHook postInstall
  '';

  meta = {
    description = "Tasks.org to-do list desktop app";
    homepage = "https://tasks.org";
    license = lib.licenses.gpl3Only;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "tasks-org";
  };
}
