# Shell experience: zsh set up after github.com/radleylewis/zsh, with plugins
# from nixpkgs instead of its clone-on-first-launch plugin manager.
{ inputs, ... }:
{
  flake.modules.nixos.shell = { pkgs, ... }: {
    programs.zsh.enable = true;
    environment.systemPackages = with pkgs; [ eza git bat fd ripgrep neovim lf ];
    fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ]; # prompt and eza icons
  };

  flake.modules.homeManager.shell = { pkgs, lib, ... }: {
    home.sessionVariables = {
      EDITOR = "micro";
      VISUAL = "micro";
      MANPAGER = "sh -c 'col -bx | bat -l man -p'";
      MANROFFOPT = "-c";
    };
    home.sessionPath = [ "$HOME/.local/bin" ];

    programs.fzf.enable = true;
    programs.zoxide.enable = true;

    programs.starship = {
      enable = true;
      settings = lib.recursiveUpdate
        (builtins.fromTOML (builtins.readFile "${inputs.radley-zsh}/starship.toml"))
        { os.symbols.NixOS = "󱄅"; };
    };

    programs.zsh = {
      enable = true;
      enableCompletion = true;

      history = {
        size = 100000;
        save = 100000;
        share = true;
        extended = true;
        ignoreDups = true;
        ignoreSpace = true;
        expireDuplicatesFirst = true;
        findNoDups = true;
      };

      shellAliases.gs = "git status";

      # Order matters: settings, aliases, key bindings, then plugins.
      initContent = ''
        setopt HIST_VERIFY HIST_REDUCE_BLANKS AUTOCD NO_BEEP NUMERIC_GLOB_SORT
        export GPG_TTY=$TTY

        _comp_options+=(globdots)
        zstyle ':completion:*' menu select
        zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
        zstyle ':completion:*' list-colors "''${(@s.:.)LS_COLORS}"

        source ${inputs.radley-zsh}/fzf.zsh
        source ${inputs.radley-zsh}/aliases.zsh
        # These depend on the author's own hardware and window manager.
        unalias night day stream

        source ${inputs.radley-zsh}/bindings.zsh

        ZSH_AUTOSUGGEST_STRATEGY=(history completion)
        source ${pkgs.zsh-autosuggestions}/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.plugin.zsh
        source ${pkgs.zsh-vi-mode}/share/zsh-vi-mode/zsh-vi-mode.plugin.zsh
        source ${pkgs.zsh-fast-syntax-highlighting}/share/zsh/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh
        # Must load after the syntax highlighter.
        source ${pkgs.zsh-history-substring-search}/share/zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.plugin.zsh
      '';
    };
  };
}
