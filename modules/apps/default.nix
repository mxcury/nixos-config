{ inputs, self, ... }: {
  flake.homeModules.ttt =
    { pkgs, ... }:
    {
      home.packages = [
        inputs.ttt.packages.${pkgs.stdenv.hostPlatform.system}.default
        pkgs.git       # TTT requires git
        pkgs.wl-clipboard
        pkgs.nixd      # LSPs are separate; add the ones you used in nvf
        pkgs.nixfmt-rfc-style
        pkgs.typescript-language-server
        pkgs.vscode-langservers-extracted  # html/css/json
      ];

      home.shellAliases = { vi = "ttt"; vim = "ttt"; };

      xdg.configFile."noctalia/templates/ttt.json".source = ./ttt-template.json;
      xdg.configFile."noctalia/user-templates.toml".source = ./user-templates.toml;
    };
}
