# macOS counterpart of common/mounts.nix: there are no bind mounts, so link each shared app's
# directory to the repo. Edits stay live, and only the listed apps are touched.
{ config, lib, ... }:
let
  cfg = config.modules.dotfiles;
  user = config.modules.username;
  home = config.users.users.${user}.home;

  link = app: target: ''
    linkDotfile ${lib.escapeShellArgs [ "${cfg.dir}/${app}" "${home}/${target}" ]}
  '';
in
{
  options.modules.dotfiles = {
    dir = lib.mkOption {
      type = lib.types.str;
      default = "${home}/config/home/.config";
      description = "Checkout of this repo's home/.config on this machine";
    };
    apps = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Directories of home/.config to link into ~/.config";
    };
  };

  config = lib.mkIf (cfg.apps != [ ]) {
    system.activationScripts.postActivation.text = ''
      linkDotfile() {
        if [ -e "$2" ] && [ ! -L "$2" ]; then
          echo "dotfiles: $2 already exists and is not a symlink, leaving it alone" >&2
          return 0
        fi
        [ -e "$1" ] || echo "dotfiles: $1 does not exist, so $2 will dangle (is the repo at ${cfg.dir}?)" >&2
        sudo -u ${lib.escapeShellArg user} mkdir -p "$(dirname "$2")"
        sudo -u ${lib.escapeShellArg user} ln -sfn "$1" "$2"
      }
      ${lib.concatMapStrings (app: link app ".config/${app}") cfg.apps}
      ${lib.optionalString (lib.elem "nushell" cfg.apps)
        # nushell looks here on macOS unless XDG_CONFIG_HOME is set before it starts.
        (link "nushell" "Library/Application Support/nushell")}
    '';
  };
}
