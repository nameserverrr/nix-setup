{ pkgs, ... }:

{
  # Icons in the prompt need a Nerd Font.
  home.packages = [ pkgs.nerd-fonts.jetbrains-mono ];

  programs = {
    kitty = {
      enable = true;
      themeFile = "Catppuccin-Mocha";
      font = {
        name = "JetBrainsMono Nerd Font";
        size = 11;
      };
      settings = {
        background_opacity = "0.92";
        window_padding_width = 8;
        cursor_shape = "beam";
        scrollback_lines = 10000;
        enable_audio_bell = false;
        tab_bar_style = "powerline";
        # Updates come from the flake.
        update_check_interval = 0;
      };
    };

    # The prompt, in every terminal. Other themes: https://ohmyposh.dev/docs/themes
    oh-my-posh = {
      enable = true;
      useTheme = "catppuccin_mocha";
    };
  };
}
