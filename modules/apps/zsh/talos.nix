{ self, inputs, ... }: {
  flake.homeModules.talos = { pkgs, config, ... }: {
    home.packages = with pkgs; [
      talosctl
      kubectl
      kubernetes-helm
      k9s
    ];

    home.sessionVariables = {
      TALOSCONFIG = "${config.home.homeDirectory}/talos/talosconfig";
      KUBECONFIG = "${config.home.homeDirectory}/.kube/config";
    };
  };
}
