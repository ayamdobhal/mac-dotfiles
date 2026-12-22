{ lib, ... }:
let
  # Workspaces 1-10, on alt - 1 … alt - 0. They are not pinned to a display:
  # a workspace lives on whichever monitor it was last shown on.
  workspaces = lib.genList (i: i + 1) 10;
  key = n: toString (lib.mod n 10);

  perWorkspace =
    f:
    lib.listToAttrs (
      map (
        n:
        let
          b = f n;
        in
        lib.nameValuePair b.key b.command
      ) workspaces
    );
in
{
  # Tiling window manager. The config is generated from the settings below, so
  # a change needs a switch (`nrs`), which also reloads the running AeroSpace.
  #
  # The nixpkgs build is ad-hoc signed and lives at a new store path after
  # every update, so macOS drops its Accessibility grant each time: re-grant it
  # in System Settings > Privacy & Security > Accessibility after an update.
  programs.aerospace = {
    enable = true;
    launchd.enable = true;

    settings = {
      config-version = 2;

      default-root-container-layout = "tiles";
      default-root-container-orientation = "auto";
      enable-normalization-flatten-containers = true;
      enable-normalization-opposite-orientation-for-nested-containers = true;

      # Do not move the mouse when focus changes monitor.
      on-focused-monitor-changed = [ ];

      # Empty workspaces do not exist, so cmd - tab only cycles through the
      # ones that have windows.
      persistent-workspaces = [ ];

      gaps = {
        inner.horizontal = 0;
        inner.vertical = 0;
        outer.top = 10;
        outer.bottom = 10;
        outer.left = 10;
        outer.right = 10;
      };

      on-window-detected = [
        {
          "if".app-id = "com.apple.systempreferences";
          run = "layout floating";
        }
        {
          "if".app-id = "com.apple.calculator";
          run = "layout floating";
        }
      ];

      mode.main.binding = {
        alt-f = "fullscreen";
        alt-t = "layout floating tiling";

        alt-tab = "workspace-back-and-forth";
        # Replaces the macOS app switcher: next workspace on this monitor.
        cmd-tab = "workspace --wrap-around next";

        ctrl-left = "focus left";
        ctrl-down = "focus down";
        ctrl-up = "focus up";
        ctrl-right = "focus right";

        alt-shift-left = "move left";
        alt-shift-down = "move down";
        alt-shift-up = "move up";
        alt-shift-right = "move right";

        ctrl-alt-shift-h = "swap --wrap-around left";

        ctrl-alt-u = "resize width +40";
        ctrl-alt-p = "resize width -40";
        ctrl-alt-i = "resize height -40";
        ctrl-alt-o = "resize height +40";

        ctrl-shift-r = "reload-config";

        # Your own launcher at ~/.local/bin/open-terminal if there is one,
        # else Ghostty.
        cmd-shift-enter = ''exec-and-forget "$HOME/.local/bin/open-terminal" 2>/dev/null || open -n /Applications/Ghostty.app'';

        alt-shift-semicolon = "mode service";
      }
      // perWorkspace (n: {
        key = "alt-${key n}";
        command = "workspace ${toString n}";
      })
      // perWorkspace (n: {
        key = "alt-shift-${key n}";
        command = "move-node-to-workspace ${toString n}";
      });

      # alt + shift - ; then one key. Nested splits are made here with join-with.
      mode.service.binding = {
        esc = "mode main";
        r = [
          "flatten-workspace-tree"
          "mode main"
        ];
        b = [
          "balance-sizes"
          "mode main"
        ];
        left = [
          "join-with left"
          "mode main"
        ];
        down = [
          "join-with down"
          "mode main"
        ];
        up = [
          "join-with up"
          "mode main"
        ];
        right = [
          "join-with right"
          "mode main"
        ];
      };
    };
  };
}
