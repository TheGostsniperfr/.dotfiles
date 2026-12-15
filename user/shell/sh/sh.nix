{ pkgs, ... }:
let 

  # Shell Aliases :
  myAliases = {

    # Path shortcut
    CF = "cd ~/.dotfiles";
    CCF = "code ~/.dotfiles";

    # Bash commands
    BC = "vim ~/.bashrc";
    SC = "source ~/.bashrc";
    CC = "clear";

    ll = "eza -l --git --group-directories-first";
    la = "eza -la --git --group-directories-first";
    lt = "eza --tree --level=2";
    ".." = "cd ..";
    # ep = "xdg-open ."; # open path in file explorer
    lc = "nix-shell -p criterion";

    k = "kubecolor";
    kubectl = "kubecolor";
    wk = "watch --color kubecolor"; 
    kx = "kubectx";
    kn = "kubens";

    # SSH alias
    sshmaster = "ssh master-node@192.168.1.73";
    sshworker01 = "ssh worker-01@192.168.1.168";

    # Other
    neofetch = "fastfetch"; # fastfetch is a neofetch alternative


    # Update cmd aliases
    update = "nh os switch";
    fupdate = "nix flake update --flake ~/.dotfiles";
    allupdate = "nh os switch --update";

    # Git commands
    gs = "git status";
    gpp = "git pull";
    gp = "git push";
    ga = "git add .";
    gc = "git checkout";
    # gc = "git commit -m " + curl -s "https://whatthecommit.com/index.txt" 

    # Epita tool alias : 
    aepita = "cd ~/Documents/aepita/";
    "3i" = "cd ~/Documents/aepita/ing2/3-Istor/";
    lmounette = "source ~/Documents/aepita/pyenv/mounette/bin/activate";
    lcms = "source ~/Documents/aepita/pyenv/cms/bin/activate";
    spyenv = "deactivate";
    apc="cd /home/brian/Documents/aepita/ing1/piscine/epita-ing-assistants-acu-piscine-2027-brian.perret";
    infra="cd ~/Documents/arffornia/infra";
    epimac="cd ~/Documents/epimac";

    # Epita SM alias:
    initepita = "bash ~/afs/.dotfiles/profiles/epita/init.sh";

    # Arffornia alias:
    arffornia = "cd ~/Documents/arffornia/";

    # Claude aliases
    CD = "claude";
    CDD = "claude --dangerously-skip-permissions";
    CDT = "claude --teleport";
    CT = "claude --think";
    CTH = "claude --think-hard";
    CO = "claude --continue";

    # Zellij session management
    zs = "zellij --session";
    za = "zellij attach";
    zl = "zellij list-sessions";
    zk = "zellij kill-session";

    # === LinOffice Aliases ===
    linoffice = "bash ~/.local/bin/linoffice/linoffice.sh";
    loffice-stop = "linoffice --stopcontainer";
    # loffice-reset = "linoffice reset"; 

    word = "linoffice word";
    excel = "linoffice excel";
    ppt = "linoffice powerpoint";
    outlook = "linoffice outlook";
  };
  
in
{
  home.packages = [ pkgs.grc ];

  # kubeswitch errors out when a store path is missing
  home.file.".kube/configs/.keep".text = "";
  home.file.".kube/switch-config.yaml".text = ''
    kind: SwitchConfig
    version: v1alpha1
    kubeconfigStores:
      - kind: filesystem
        id: main
        paths:
          - ~/.kube/config
      - kind: filesystem
        id: imported
        kubeconfigName: "*"
        paths:
          - ~/.kube/configs
  '';

  programs.bash = {
    enable = true;
    enableCompletion = true;
    shellAliases = myAliases;

    initExtra = ''
      # kubectl Autocompletion
      source ${pkgs.kubectl}/share/bash-completion/completions/kubectl.bash
      complete -F __start_kubectl k
      complete -F __start_kubectl kubecolor

      # switcher can't change the parent shell's KUBECONFIG, so it ships a
      # `switch` shell function that does. An alias to the binary does nothing.
      source <(${pkgs.kubeswitch}/bin/switcher init bash)
      source <(${pkgs.kubeswitch}/bin/switcher completion bash)
      # Keep the launcher's active infra in step with this shell's context.
      if command -v infractx >/dev/null; then
        eval "__kubeswitch () $(declare -f switch | tail -n +2)"
        switch () { __kubeswitch "$@" && infractx sync; }
      fi

      # Git Autocompletion for Alias
      if [ -f "${pkgs.git}/share/bash-completion/completions/git" ]; then
        source "${pkgs.git}/share/bash-completion/completions/git"
      fi

      if type __git_complete &>/dev/null; then
        __git_complete gc _git_checkout
        __git_complete gp _git_push
        __git_complete gpp _git_pull
        __git_complete ga _git_add
      fi

      if [ -f "${pkgs.grc}/etc/grc.bashrc" ]; then
        source "${pkgs.grc}/etc/grc.bashrc"
      fi
    '';
  };

  home.sessionVariables = {
    PGDATA = "~/postgres_data";
    PGHOST = "/run/postgresql";

    # Default glab/git identity (gitlab.com). Overridden per-directory by direnv
    # for EPITA student/pro contexts (see ~/Documents/aepita/.envrc and forge/.envrc).
    # Evaluated once at login via hm-session-vars.sh, unlike bashrc's initExtra
    # (interactive-only), so non-interactive shells (e.g. Claude Code) inherit it too.
    GITLAB_TOKEN = "$(cat /run/secrets/gitlab_com_token 2>/dev/null)";
    XMODIFIERS="@im=fcitx";
    SDL_IM_MODULE="fcitx";
    GLFW_IM_MODULE="ibus";
    HF_HUB_CACHE = "/media/raid5_proxmox/ai-models/huggingface/hub";
  };
}
