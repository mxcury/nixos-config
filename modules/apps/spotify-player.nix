{ self, inputs, ... }: {
  flake.homeModules.spotify-player = { pkgs, ... }: {
    programs.spotify-player = {
      enable = true;
      settings = {
        theme = "default";
        playback_window_position = "Top";
        device = {
          name = "spotify-player";
          device_type = "computer";
          volume = 70;
          autoplay = true;
        };
      };
    };
  };
}
