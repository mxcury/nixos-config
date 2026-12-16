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

    home.shellAliases = {
      # --- kubectl ---
      k    = "kubectl";                                   # short for kubectl
      kg   = "kubectl get";                               # get any resource, e.g. kg deploy
      kgp  = "kubectl get pods";                          # list pods in current namespace
      kgpa = "kubectl get pods -A";                       # list pods in all namespaces
      kgn  = "kubectl get nodes -o wide";                 # list nodes with IPs, OS and kubelet version
      kgs  = "kubectl get svc";                           # list services
      kd   = "kubectl describe";                          # detailed info and events, e.g. kd pod <name>
      kl   = "kubectl logs";                              # print a pod's logs
      klf  = "kubectl logs -f";                           # follow a pod's logs live
      kx   = "kubectl exec -it";                          # open an interactive shell, e.g. kx <pod> -- sh
      ka   = "kubectl apply -f";                          # apply a manifest file
      kdel = "kubectl delete";                            # delete a resource
      kev  = "kubectl get events --sort-by=.lastTimestamp"; # recent cluster events, newest last

      # --- talosctl (node-specific commands are functions below) ---
      t    = "talosctl";                                  # short for talosctl
    };

    programs.zsh.initContent = ''
      # control plane IP(s) and worker IPs, from kubectl (sorted by node name)
      _tcp() { kubectl get nodes -o wide --no-headers | awk '$3 ~ /control-plane/ {print $6}'; }
      _tw()  { kubectl get nodes -o wide --no-headers | awk '$3 !~ /control-plane/ {print $6}'; }

      # _tworker <n> - IP of worker n (1-indexed)
      _tworker() {
        local ip
        printf %s "$1" | grep -qE '^[0-9]+$' || { echo "expected a worker number, cp or all" >&2; return 1; }
        ip=$(_tw | sed -n "$1p")
        [ -n "$ip" ] || { echo "worker $1 not found" >&2; return 1; }
        echo "$ip"
      }

      # _tnode <n|cp|all> - comma-separated IPs for that target
      _tnode() {
        case "$1" in
          cp)  _tcp | paste -sd, - ;;
          all) { _tcp; _tw; } | paste -sd, - ;;
          *)   _tworker "$1" ;;
        esac
      }

      # tlog <n|cp> [service] [flags] - service logs (default: kubelet)
      tlog() {
        local ip svc=''${2:-kubelet}
        ip=$(_tnode "$1") || return 1
        shift; shift 2>/dev/null
        talosctl -n "$ip" logs "$svc" "$@"
      }

      # tdmesg <n|cp> [-f] - kernel log
      tdmesg() {
        local ip
        ip=$(_tnode "$1") || return 1
        shift
        talosctl -n "$ip" dmesg "$@"
      }

      # tsvc [n|cp|all] - OS service status (default: all nodes)
      tsvc() {
        local ip
        ip=$(_tnode "''${1:-all}") || return 1
        talosctl -n "$ip" services
      }

      # tver [n|cp|all] - client/server versions, also a connectivity test (default: all nodes)
      tver() {
        local ip
        ip=$(_tnode "''${1:-all}") || return 1
        talosctl -n "$ip" version
      }

      # tmem - cluster members and their IPs, asked of the first control plane node
      tmem() { talosctl -n "$(_tcp | head -1)" get members; }

      # tdash [n|cp] - dashboard: all nodes if omitted, control plane only for cp,
      #                or control plane + worker n
      tdash() {
        local nodes w
        case "$1" in
          "" | all) nodes=$(_tnode all) ;;
          cp) nodes=$(_tnode cp) ;;
          *)  w=$(_tworker "$1") || return 1
              nodes=$( { _tcp; echo "$w"; } | paste -sd, - ) ;;
        esac
        talosctl dashboard -n "$nodes"
      }

      # tshutdown - gracefully shut down workers, then the control plane
      tshutdown() {
        echo "Shutting down workers..."
        talosctl -n "$(_tw | paste -sd, -)" shutdown || return 1
        echo "Waiting 60s for workers to power off..."
        sleep 60
        echo "Shutting down control plane..."
        talosctl -n "$(_tcp | head -1)" shutdown
}
    '';
  };
}
