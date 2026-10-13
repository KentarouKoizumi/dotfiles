{
  config,
  pkgs,
  username,
  homeDirectory,
  gitUserName,
  gitUserEmail,
  ...
}:

{
  imports = [
    ./lsp.nix
  ];

  home.username = username;
  home.homeDirectory = homeDirectory;

  home.stateVersion = "25.11";

  home.packages = with pkgs; [
    git
    neovim
    tmux
    nixfmt
    ripgrep
    zellij
    yazi
    lazygit
    mise
    fzf
    tree-sitter
    gh
    marp-cli
    jq
    go-task
    xdg-utils
    uv
    dust
    gcc
    pnpm
    nodejs

    drawio

    dotnet-sdk_10

    direnv
    nix-direnv
  ];

  home.file = {
  };

  home.sessionVariables = {
    BUN_INSTALL = "$HOME/.bun";
    # EDITOR = "emacs";
  };

  home.sessionPath = [
    "$HOME/.local/share/vite-plus/bin"
    "$HOME/.nix-profile/bin"
    "$HOME/.local/bin"
    "$HOME/.bun/bin"
    "$HOME/scripts"
  ];

  programs.home-manager.enable = true;

  programs.fish = {
    enable = true;

    plugins = [
      {
        name = "tide";
        src = pkgs.fishPlugins.tide.src;
      }
      {
        name = "z";
        src = pkgs.fishPlugins.z.src;
      }
    ];

    interactiveShellInit = ''
      eval (direnv hook fish)

      if test -f "$HOME/.config/.vite-plus/env.fish"
        source "$HOME/.config/vite-plus/env.fish"
      end

      set -g fish_key_bindings fish_vi_key_bindings
      set -g fish_sequence_key_delay_ms 200
      set -x PATH $HOME/.tfenv/bin $PATH
    '';

    functions = {
      fish_user_key_bindings = ''
        # ノーマル(=command)モード: yy / Y で行コピーをクリップボードへ
        bind -M default yy fish_clipboard_copy
        bind -M default Y fish_clipboard_copy

        # ビジュアルモード: 選択範囲を y でクリップボードへ
        bind -M visual y fish_clipboard_copy

        # ノーマル(=command)モード: p でクリップボードから貼り付け
        bind -M default p fish_clipboard_paste

        # insert mode: jj で normal mode へ戻る
        bind -M insert -m default jj cancel repaint-mode
      '';
    };

    shellAbbrs = {
      ch = "sudo chown $USER -R .";
      chm = "sudo chmod 777 -R .";
      rbd = "git fetch origin develop && git rebase origin/develop";
      g-skip = "git update-index --skip-worktree";
      g-unskip = "git update-index --no-skip-worktree";
      g-skip-ls = "git ls-files -v | grep '^S' | cut -c3-";
      zellij-kill = "zellij kill-all-sessions -y";
      zellij-delete = "zellij delete-all-sessions -y";
    };
  };

  programs.bash = {
    enable = true;

    profileExtra = ''

      if [[ ":$PATH:" != *":${builtins.head config.home.sessionPath}:"* ]]; then
        unset __HM_SESS_VARS_SOURCED
        . "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh"
      fi
    '';

    initExtra = ''

      if [[ $- == *i* ]] \
        && [[ -z "$BASH_EXECUTION_STRING" ]] \
        && [[ "$(ps -p "$PPID" -o comm=)" != "fish" ]]
      then
        exec ${pkgs.fish}/bin/fish
      fi
    '';
  };
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = gitUserName;
        email = gitUserEmail;
      };
      push.autoSetupRemote = true;
      init.defaultBranch = "main";
    };
  };
}
