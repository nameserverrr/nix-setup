# All Git settings live here, so there is no need to run `git config`.
{
  programs = {
    git = {
      enable = true;

      settings = {
        user = {
          name = "Callum Collins";
          email = "hey@callumcollins.com";
        };

        init.defaultBranch = "main";
        push.autoSetupRemote = true;
        fetch.prune = true;
        pull.ff = "only";
        merge.conflictStyle = "zdiff3";
        diff.algorithm = "histogram";
        rerere.enabled = true;
      };

      ignores = [
        "*.swp"
        ".DS_Store"
        ".direnv/"
        "result"
        "result-*"
      ];
    };

    # GitHub CLI. Run `gh auth login` once and HTTPS remotes work too.
    gh = {
      enable = true;
      settings.git_protocol = "ssh";
    };
  };
}
