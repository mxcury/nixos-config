{ self, inputs, ... }: {
  flake.nixosModules.niri =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      system = pkgs.stdenv.hostPlatform.system;
    in
    {
      programs.niri = {
        enable = true;
        package = self.packages.${system}.niri-wrapped;
      };

      # Forces the fully validated copy to build on every rebuild
      system.extraDependencies = [ self.packages.${system}.niri-validated ];

      # Make sure the include file exists (never overwrites Noctalia's colours)
      systemd.tmpfiles.rules = [
        "d /home/dev/.config/niri 0755 dev users -"
        "f /home/dev/.config/niri/noctalia.kdl 0644 dev users -"
      ];
    };

  perSystem =
    {
      pkgs,
      lib,
      self',
      ...
    }:
    let
      baseSettings = {
        spawn-at-startup = [
          (lib.getExe self'.packages.noctalia)
        ];

        #environment."LIBGL_ALWAYS_SOFTWARE" = "1";
        xwayland-satellite.path = lib.getExe pkgs.xwayland-satellite;
        input = {
          keyboard.xkb.layout = "gb,us";
          touchpad = {
            tap = _: { };
            natural-scroll = _: { };
            click-method = "clickfinger";
          };
        };
        hotkey-overlay.skip-at-startup = true;

        blur = {
          passes = 3;
          offset = 3.0;
          noise = 0.02;
          saturation = 1.2;
        };

        layout = {
          gaps = 12;
        };

        animations = {
          window-open = {
            duration-ms = 200;
            curve = "ease-out-expo";
          };

          window-close = {
            duration-ms = 150;
            curve = "ease-out-quad";
          };
        };

        window-rule = [
          {
            geometry-corner-radius = 12;
            clip-to-geometry = true;
          }
        ];

        binds = import ./_binds.nix { inherit lib pkgs self'; };
      };
    in
    {
      # Everything except the include, fully validated at build time
      packages.niri-validated = inputs.wrapper-modules.wrappers.niri.wrap {
        inherit pkgs;
        settings = baseSettings;
      };

      # The one you actually run: same settings plus the live include
      packages.niri-wrapped = inputs.wrapper-modules.wrappers.niri.wrap {
        inherit pkgs;
        disableConfigValidation = true;
        settings = baseSettings // {
          include = "/home/dev/.config/niri/noctalia.kdl";
        };
      };
    };
}
