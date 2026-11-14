{ config, lib, ... }:

let
  # Also referenced from hosts/mac.nix, which makes this the default profile.
  guid = "8f4a1c52-6d3e-4b7a-9e21-5c0d7f3a1b64";

  # iTerm2 stores each channel as a float between 0 and 1.
  color =
    hex:
    let
      channel = start: lib.fromHexString (builtins.substring start 2 hex) / 255.0;
    in
    {
      "Red Component" = channel 0;
      "Green Component" = channel 2;
      "Blue Component" = channel 4;
      "Alpha Component" = 1;
      "Color Space" = "sRGB";
    };

  # Carried over from the Terminal.app profile. Three values deliberately
  # differ from iTerm2's bundled Solarized Dark preset: the background, the
  # light selection and the dimmer cursor.
  profile = {
    Name = "Solarized Dark";
    Guid = guid;

    "Normal Font" = "JetBrainsMonoNF-Regular 11";
    # iTerm2's own drawing of the agnoster prompt separators, which keeps them
    # intact whichever font ends up active.
    "Draw Powerline Glyphs" = true;
    "Use Bold Font" = false;
    # The dircolors theme relies on bold selecting the bright half of the
    # palette, which is how Solarized exposes all 16 colours.
    "Use Bright Bold" = true;
    "Minimum Contrast" = 0;
    "Terminal Type" = "xterm-256color";

    "Background Color" = color "022b36";
    "Foreground Color" = color "839496";
    "Bold Color" = color "93a1a1";
    "Cursor Color" = color "657b83";
    "Cursor Text Color" = color "002b36";
    "Selection Color" = color "eee8d5";
    # iTerm2 repaints selected text, unlike Terminal.app, so the light
    # selection needs a dark text colour to stay readable.
    "Selected Text Color" = color "073642";

    "Ansi 0 Color" = color "073642";
    "Ansi 1 Color" = color "dc322f";
    "Ansi 2 Color" = color "859900";
    "Ansi 3 Color" = color "b58900";
    "Ansi 4 Color" = color "268bd2";
    "Ansi 5 Color" = color "d33682";
    "Ansi 6 Color" = color "2aa198";
    "Ansi 7 Color" = color "eee8d5";
    "Ansi 8 Color" = color "002b36";
    "Ansi 9 Color" = color "cb4b16";
    "Ansi 10 Color" = color "586e75";
    "Ansi 11 Color" = color "657b83";
    "Ansi 12 Color" = color "839496";
    "Ansi 13 Color" = color "6c71c4";
    "Ansi 14 Color" = color "93a1a1";
    "Ansi 15 Color" = color "fdf6e3";
  };
in
{
  options.my.iterm2.enable = lib.mkEnableOption ''
    the iTerm2 Solarized Dark profile, installed as a Dynamic Profile so it is
    tracked here rather than in iTerm2's own preferences
  '';

  config = lib.mkIf config.my.iterm2.enable {
    home.file."Library/Application Support/iTerm2/DynamicProfiles/solarized-dark.json".text =
      builtins.toJSON
        { Profiles = [ profile ]; };
  };
}
