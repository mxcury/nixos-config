{ self, inputs, ... }: {
  perSystem = { pkgs, ... }: {
    packages.noctalia = pkgs.noctalia;
  };

  flake.homeModules.noctalia = { ... }: {
    home.packages = [ pkgs.noctalia ];
    xdg.configFile."noctalia/config.toml".source = ./config.toml;
  };
}
