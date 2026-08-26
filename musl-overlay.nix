(final: prev: {
  # what
  musl = prev.musl.overrideAttrs (old: {
    nativeBuildInputs = (old.nativeBuildInputs or []) ++ [ 
      prev.buildPackages.stdenv.cc.bintools
      # prev.buildPackages.binutils-unwrapped 
    ];

    makeFlags = (old.makeFlags or []) ++ [
      "CROSS_COMPILE=x86_64-unknown-linux-musl-"
    ];

    NIX_CFLAGS_COMPILE = (old.NIX_CFLAGS_COMPILE or "") 
      + " -Wno-error=implicit-function-declaration -Wno-error=int-conversion";
  });
    
  /*
  stdenv = prev.stdenv.override (old: {
    extraAttrs = (old.extraAttrs or {}) // {
      NIX_CFLAGS_COMPILE = (old.extraAttrs.NIX_CFLAGS_COMPILE or "") 
        + " -O3 -pipe -fno-plt";
    };
  });
  */

  noctalia = prev.noctalia.overrideAttrs (old: {
    mesonFlags = (old.mesonFlags or []) ++ [
      (prev.lib.mesonEnable "jemalloc" false)
    ];
  });

  tomlplusplus = prev.tomlplusplus.overrideAttrs (old: {
    doCheck = false;
  });

  unar = prev.unar.overrideAttrs (old: {
    postPatch = ''
      # sed -i -e '/-D_NATIVE_OBJC_EXCEPTIONS/d' */Makefile.linux
      
      cp Windows/include/regex.h ./xad_regex.h
      cp Windows/regex.c .
    '' + old.postPatch;

    patches = (old.patches or []) ++ [
      ./other-patches/fix-missing-method.patch
      ./other-patches/musl.patch
    ];
  });


  greetd = prev.greetd.overrideAttrs (old: {
    postInstall = ''
        for f in man/*.scd; do
          outfile="$(basename "$f" .scd)"
          scdoc < "$f" > "$outfile"
        done
        rm -f man/*.scd man/Makefile
        installManPage man/*
        '';
    });

  /*
  afdko = prev.afdko.overrideAttrs (old: {
    disabledTests = (old.disabledTests or []) ++
    [ "test_overlap_removal" ];
  });
  */
  accountsservice = prev.accountsservice.overrideAttrs (old: {
    mesonFlags = (old.mesonFlags or []) ++ [
      "-Dtests=false"
      "-Dwtmpfile=/var/log/wtmp"
    ];
  });
     

  # Included in 2.2.8 upstream, waiting on release
  ddcutil = prev.ddcutil.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace src/util/linux_util.c \
        --replace-fail "#include <execinfo.h>      // for segv handler" ""
    '';
  });

  gnustep-base = prev.gnustep-base.overrideAttrs (old: {
    configureFlags = (old.configureFlags or []) ++ [
      "--disable-iconv"
    ];
  });

  # PR'd
  # merged
  breakpad = prev.breakpad.overrideAttrs (old: {
    configureFlags = (old.configureFlags or []) ++ [
      "--disable-tools"
    ];
  });

  /*
   wayland = prev.wayland.overrideAttrs (old: {
    mesonFlags = (old.mesonFlags or []) ++ [
      "-Ddocumentation=false"
    ];
    outputs = ["out" "dev" ];
  });
  */

  ldb = prev.ldb.overrideAttrs (old: {
    patches = (old.patches or []) ++ [
      (prev.fetchpatch {
        url = "https://github.com/void-linux/void-packages/raw/e08638d889f4d142f5bfa4628216639e63643b6c/srcpkgs/ldb/patches/strtoull.patch";
        sha256 = "sha256-4uQ6HBCq9ODijuCxolKj/jcGG0SZoFJF+EQmUJmoFRQ=";
      })
    ];
  });

  lib2geom = prev.lib2geom.overrideAttrs (old: {
    doCheck = false;
  });

  protobuf_33 = prev.protobuf_33.overrideAttrs (old: {
    doCheck = false;
  });

  onnxruntime = prev.onnxruntime.overrideAttrs (old: {
    doCheck = false;
  });

  fish = prev.fish.overrideAttrs (old: {
    doCheck = false;
  });

  pytest-timeout = prev.pytest-timeout.overrideAttrs (old: {
    doCheck = false;
  });

  libfaketime = prev.libfaketime.overrideAttrs (old: {
    doCheck = false;
  });

  perl = prev.perl.overrideAttrs (old: {
    doCheck = false;
    dontCheck = true;
    LC_ALL = "C.UTF-8";
  });

  gcr = prev.gcr.overrideAttrs (old: {
    env.NIX_CFLAGS_COMPILE = (old.env.NIX_CFLAGS_COMPILE or "") 
      + " -Wno-error=implicit-function-declaration -Wno-error=int-conversion";
  });

  ffmpeg_7 = prev.ffmpeg.overrideAttrs (old: {
    doCheck = false;
  });

  ffmpeg-headless = prev.ffmpeg-headless.overrideAttrs (old: {
    doCheck = false;
  });

  ffmpeg= prev.ffmpeg.overrideAttrs (old: {
    doCheck = false;
  });

  adw-gtk3 = (prev.adw-gtk3.override {
    dart-sass = prev.sass; 
  }).overrideAttrs (old: {
  postPatch = (prev.postPatch or "") + ''
    substituteInPlace src/theme-{dark,light}/meson.build \
      --replace-fail '--no-source-map' '--sourcemap=none'
    '';
  });

  # Outdated, use pr
  /*
  firefox-unwrapped = prev.firefox-unwrapped.overrideAttrs (old: {
    patches = (old.patches or []) ++ [
      ./ff-patches/single-threaded-header.patch
      ./ff-patches/mallinfo.patch
      ./ff-patches/firefox-148-mach-clobber.patch
      ./ff-patches/firefox-148-webrtc-missing-includes.patch
      ./ff-patches/firefox-146-musl-linux-sys-prctl-conflict.patch
    ];
  });
  */

  libcanberra = prev.libcanberra.overrideAttrs (old: {
    # musl doesn't provide ldconfig, so bypass it
    #
    # also bypass relinking as we dont need to do so
    postConfigure = (old.postConfigure or "") + ''
      substituteInPlace libtool \
        --replace-fail 'ldconfig' 'true'
      substituteInPlace libtool \
        --replace-fail 'relink_command=' 'true; relink_command='
    '';
  });

  # Upstreamed :)
  # Waiting for new release
  enlightenment.efl = prev.enlightenment.efl.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      sed -i 's/ino64_t/uint64_t/g; s/off64_t/uint64_t/g' \
      src/lib/eina/eina_file_posix.c
    '';
  });

  level-zero = prev.level-zero.overrideAttrs (old: {
    patches = (old.patches or []) ++ [
      ./other-patches/Fix-incompatible-strerror_r-for-non-gnu-windows-libc.patch
      ./other-patches/meow.patch
    ];

    src = old.src.override {
      tag = "v1.32.0";
      hash = "sha256-u8q8VOuJKUCFNJ8aLR/BrVx9lU5vD+hwkHRmy77vFe8=";
    };
  });
  nfs-utils = prev.nfs-utils.overrideAttrs (old: {

  preConfigure = (old.preConfigure or "") + ''
        export ac_cv_func_getrpcbynumber=yes
        export ac_cv_func_getrpcbynumber_r=yes
      '';
      
  postPatch = (old.postPatch or "") + ''
        # Add missing stddef.h include for offsetof
        sed -i '/#include <errno.h>/a #include <stddef.h>' support/nfs/getport.c
        
        # Add missing libgen.h for basename
        sed -i '/#include <errno.h>/a #include <libgen.h>' utils/nfsdctl/nfsdctl.c
        
        # Insert prototype and stub at top of svc_socket.c
        sed -i '/#include "nfslib.h"/a \
        \
        int getrpcbynumber_r(int number, struct rpcent *rpcbuf, char *buffer, \
                             size_t buflen, struct rpcent **result); \
        \
        int getrpcbynumber_r(int number, struct rpcent *rpcbuf, char *buffer, \
                             size_t buflen, struct rpcent **result) { \
            (void)number; (void)rpcbuf; (void)buffer; (void)buflen; \
            *result = NULL; \
            return -1; \
        }' support/nfs/svc_socket.c
        '';
        patches = [
      (prev.fetchpatch {
      url = "https://raw.githubusercontent.com/alpinelinux/aports/cb880042d48d77af412d4688f24b8310ae44f55f/main/nfs-utils/musl-getservbyport.patch";
      sha256 = "1fqws9dz8n1d9a418c54r11y3w330qgy2652dpwcy96cm44sqyhf";
    })
    /*
    (prev.fetchpatch {
      url = "https://github.com/void-linux/void-packages/raw/31f0d5fef2f74999212bcfa6f982969973432750/srcpkgs/nfs-utils/patches/musl-includes.patch";
      hash = "sha256-dZEafrXDZH/IPo1u7B65u01nwFMfcqSMnVyHAapexa8=";
    })
    */
    (prev.fetchpatch {
      url = "https://github.com/void-linux/void-packages/raw/31f0d5fef2f74999212bcfa6f982969973432750/srcpkgs/nfs-utils/patches/musl-fix_long_unsigned_int.patch";
      hash = "sha256-wcQ2IRmlBP61qZVlXk6osi4UH8ETtjllVogPEaZNK9o=";
    })
    ];
  });

  openvino = prev.openvino.overrideAttrs (old: {
    patches = (old.patches or []) ++ [
      ./other-patches/openvino-musl.patch
    ];

      cmakeFlags = (old.cmakeFlags or []) ++ [ "-DENABLE_LTO=OFF" ];
  });

  /*
  sqlite = prev.sqlite.overrideAttrs (old: {
    doCheck = false;
  });
  */

  appstream = prev.appstream.overrideAttrs (old: {
    # none and required leaked into the meson file and
    # it thinks they're files I guess? not sure
    #
    # I'm surprised this built but it works
    postConfigure = ''
      sed -i 's/ none required / /g' build.ninja
      sed -i 's/ none$//g; s/ required$//g' build.ninja
    '';
  });

  # related to this, there was like a half fix
  # but cba to look into it 

  /*
  libfyaml = prev.libfyaml.overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      sed -i 's/none required//g' \
        $dev/lib/pkgconfig/libfyaml.pc
    '';
  });
  */

  lua-language-server = prev.lua-language-server.overrideAttrs (old: {
    doCheck = false;
  });

  perlPackages = prev.perlPackages // {
    Test2Harness = prev.perlPackages.Test2Harness.overrideAttrs { 
      doCheck = false; 
    };
  };


  # ==================== Not necessary for pkgsMusl ====================
  
  # Tests don't even fail they just take FOREVER
  # I don't wanna run them
  openssl_3_6 = prev.openssl_3_6.overrideAttrs (old: {
    doCheck = false;
  });

  /*
  pipewire = (prev.pipewire.override {
    enableSystemd = false;
    udev = prev.libudev-zero;
  }).overrideAttrs (o: {
    doCheck = false;
    NIX_CFLAGS_COMPILE = (o.NIX_CFLAGS_COMPILE or "") + " -Wno-error=nonnull -Wno-error=stringop-overread";
    patches = o.patches or [] ++ [ ./pipewire.patch ];
  });
  */

  wireplumber = prev.wireplumber.override {
    pipewire = final.pipewire;
  };

  seatd = prev.seatd.override { systemdSupport = false; };
})
