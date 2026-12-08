{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # core utils
    bat
    glow
    bottom
    fd
    jq
    ripgrep
    tree
    wget
    lazygit
    gh
    fastfetch
    awscli2
    ngrok
    yt-dlp
    ffmpeg
    switchaudio-osx

    # languages and language servers
    bun
    tree-sitter
    lua5_5
    basedpyright
    rust-analyzer
    elixir-ls
    beamPackages.elixir
    vtsls

    # xAI's coding agent (`grok`) is not installed from nixpkgs: that build
    # lags far behind. The official installer keeps a self-updating copy in
    # ~/.grok/bin, which shell.nix puts on PATH.

    # open-source terminal coding agent
    opencode

    # fonts
    nerd-fonts.hack
  ];

  # glow reads its config from ~/Library/Preferences on macOS.
  # width: 0 in the *config* makes glow wrap at the terminal width (capped at
  # 120 cols); the same value on the CLI (-w 0) disables wrapping instead.
  home.file."Library/Preferences/glow/glow.yml" = {
    force = true;
    text = ''
      style: "auto"
      mouse: false
      pager: false
      width: 0
      all: false
    '';
  };
}
