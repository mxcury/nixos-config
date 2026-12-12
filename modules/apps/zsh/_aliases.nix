{
  ll = "eza -l --icons --git --group-directories-first --header --total-size";
  la = "eza -la --icons --git --group-directories-first --header --total-size";

  lg = "lazygit";
  sys-upgrade = "cd $FLAKE && noctalia config export --credentials omit > /tmp/noctalia-config.toml && [ -s /tmp/noctalia-config.toml ] && mv /tmp/noctalia-config.toml modules/features/noctalia/config.toml && nix flake update && nh os switch --ask";
  cat = "bat -pp";
  find = "fd";
  grep = "rg";

  ".." = "cd ..";
  "..." = "cd ../..";
  "...." = "cd ../../..";
  "....." = "cd ../../../..";

  "--" = "cd --";

  mkdir = "mkdir -p";
  rmdir = "rm -rf";
}
