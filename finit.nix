{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  hwdata,
  kmod,
  libcap,
  libconfuse,
  libite,
  libuev,
  shadow,
  sysctl,
  dbusSupport ? true,
  pamSupport ? true,
  pam,
  plymouthSupport ? false,
  plymouth,
  systemdSupport ? true,
  udevSupport ? true,
  util-linuxMinimal,
}:

let
  libconfuse' = libconfuse.overrideAttrs (finalAttrs: {
    version = "3.4";
    src = fetchFromGitHub {
      owner = "libconfuse";
      repo = "libconfuse";
      rev = "v${finalAttrs.version}";
      hash = "sha256-iqH7XH/ZEcGVFEQ7t97o6BqdrEuo+3mRJXOmsmWZ7to=";
    };
    patches = [ ];
  });
in

stdenv.mkDerivation (finalAttrs: {
  pname = "finit";
  version = "5.0";

  src = fetchFromGitHub {
    owner = "finit-project";
    repo = "finit";
    rev = "4b6d31bcab6b9a03540e5a80db06302aebc1ca1f"; # finalAttrs.version;
    hash = "sha256-0BYWd8jckQhrMgALIp7MX3e0milvzDuseV9fqxj/2B4=";
  };

  postPatch = ''
    substituteInPlace plugins/modprobe.c --replace-fail \
      '"/lib/modules"' '"/run/booted-system/kernel-modules/lib/modules"'
  ''
  + lib.optionalString udevSupport ''
    substituteInPlace keventd/uevent.c \
      --replace-fail '"/sbin/modprobe", "modprobe"' '"${kmod}/bin/modprobe", "modprobe"' \
      --replace-fail '"/usr/lib/firmware/' '"/run/current-system/firmware/lib/firmware/'

    substituteInPlace keventd/builtin.c \
      --replace-fail  '"/lib/udev/hwdb.d"' '"/run/current-system/sw/lib/udev/hwdb.d"' \
      --replace-fail  '"/usr/share/hwdata/usb.ids"' '"${hwdata}/share/hwdata/usb.ids"'
  '';

  strictDeps = true;

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  buildInputs = [
    libcap
    libconfuse'
    libite
    libuev
  ]
  ++ lib.optionals pamSupport [ pam ]
  ++ lib.optionals udevSupport [ util-linuxMinimal ];

  outputs = [
    "out"
    "dev"
    "doc"
  ];

  configureFlags = [
    "--sysconfdir=/etc"
    "--localstatedir=/var"

    (lib.enableFeature dbusSupport "dbus")
    (lib.enableFeature pamSupport "pam")
    (lib.enableFeature plymouthSupport "plymouth-plugin")

    # tweak default plugin list
    (lib.enableFeature false "dbus-plugin")

    # udev compatible device manager
    (lib.withFeature udevSupport "keventd")

    # minimal replacement for systemd notification library
    (lib.withFeature systemdSupport "libsystemd")
  ];

  installFlags = lib.optionals dbusSupport [
    "dbuspolicydir=${placeholder "out"}/etc/dbus-1/system.d"
  ];

  env.NIX_CFLAGS_COMPILE = toString (
    [
      "-D_PATH_LOGIN=\"${shadow}/bin/login\""
      "-DSYSCTL_PATH=\"${sysctl}/bin/sysctl\""
    ]
    ++ lib.optionals plymouthSupport [
      "-DPLYMOUTH_PATH=\"${plymouth}/bin/plymouth\""
      "-DPLYMOUTHD_PATH=\"${plymouth}/bin/plymouthd\""
    ]
  );

  meta = {
    description = "Fast init for Linux";
    mainProgram = "initctl";
    homepage = "https://troglobit.com/projects/finit/";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ aanderse ];
    platforms = lib.platforms.unix;
  };
})
