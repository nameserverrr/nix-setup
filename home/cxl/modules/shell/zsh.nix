{
  programs.zsh = {
    enable = true;

    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    history = {
      size = 10000;
      save = 10000;
      path = "$HOME/.zsh_history";
      ignoreDups = true;
      share = true;
    };

    initContent = ''
      bindkey -e
      setopt AUTO_CD
      setopt INTERACTIVE_COMMENTS
      setopt HIST_IGNORE_SPACE
    '';
  };
}
