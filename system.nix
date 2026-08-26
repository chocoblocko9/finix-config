(
  {
    nixpkgs,
    finix,
    community-modules,
    sops-nix,
    sessiond,
    sessiond-backlight,
    sessiond-uaccess,
    ...
  }:
  let
    pkgs = import nixpkgs {
      config = {
        allowUnfree = true;
        problems.handlers = {
          openjdk.broken = "warn"; # or "ignore"
        };
      };

      localSystem = {
        config = "x86_64-unknown-linux-musl";
        system = "x86_64-linux";
      };

      overlays = [
        (final: prev: {
          xdg-desktop-portal = prev.xdg-desktop-portal.override { enableSystemd = false; };
          xwayland-satellite = prev.xwayland-satellite.override { withSystemd = false; };

          # r0chdware
          sessiond = sessiond.packages.${final.stdenv.hostPlatform.system}.default;
          sessiond-backlight = sessiond-backlight.packages.${final.stdenv.hostPlatform.system}.default;
          sessiond-uaccess = sessiond-uaccess.packages.${final.stdenv.hostPlatform.system}.default;
        })

        sops-nix.overlays.default
        (import ./musl-overlay.nix)
      ];
    };
  in
  {
    nixosConfigurations.framework = finix.lib.finixSystem {
      inherit (pkgs) lib;

      specialArgs.modules = {
        inherit (community-modules.nixosModules)
          cups
          dinit
          laptop
          # turnstile
          ;

        # r0chdware
        sessiond = sessiond.finixModules.default;
        # sessiond-backlight = sessiond-uaccess.finixModules.default;
        sessiond-uaccess = sessiond-uaccess.finixModules.default;

        flirc = toString nixpkgs + "/nixos/modules/hardware/flirc.nix";
        noisetorch = toString nixpkgs + "/nixos/modules/programs/noisetorch.nix";
        xfconf = ./xfconf.nix;
      };

      modules = [
        ./configuration.nix
        ./hardware-configuration.nix
        ./pam.nix
        ./sops
        # ./openbox.nix
        # ./plasma.nix
        # ./xfce.nix
        # ./podman.nix

        { nixpkgs.pkgs = pkgs; }
      ];
    };

    legacyPackages.x86_64-linux = pkgs;
  }
)
  (import ./.tack)
