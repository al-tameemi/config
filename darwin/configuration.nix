# MacBook Air (Apple Silicon), managed with nix-darwin. Reuses the shared modules that only
# install packages or configure nix; the rest of common/ is NixOS-specific.
{ config, pkgs, inputs, ... }:
let
  user = config.modules.username;
in
{
  imports = [
    ../common/nix.nix
    ../common/packages/options.nix
    ../common/packages/cli/cli-utils.nix
    ../common/packages/cli/misc.nix
    ../common/packages/dev/dev-minimal.nix
    ../common/packages/dev/editors/gui.nix
    ../common/packages/dev/editors/tui.nix
    ../common/packages/dev/utils/gui.nix
    ../common/packages/dev/utils/tui.nix
    ../common/packages/dev/langs/default.nix
    ../common/darwin/dotfiles.nix
  ];

  modules.username = "mohammed";
  users.users.${user}.home = "/Users/${user}";

  security.pam.services.sudo_local.touchIdAuth = true; # Touch ID for sudo

  modules.cli-utils.enable = true;
  modules.misc.enable = true;
  modules.dev.minimal.enable = true;
  modules.dev.editors.gui.enable = true;
  modules.dev.editors.tui.enable = true;
  modules.dev.utils.gui.enable = true;
  modules.dev.utils.tui.enable = true;
  modules.dev.langs.enable = true;

  modules.dotfiles.apps = [ "alacritty" "helix" "nushell" ];

  # Login shell: a small wrapper on the root volume that starts nushell, or zsh if /nix isn't
  # mounted or the system isn't activated yet, so a missing store path can't lock you out.
  # Set with dscl because users.users.<name>.shell only applies to users that nix-darwin creates
  # and owns (users.knownUsers), which should not include the primary account.
  system.activationScripts.postActivation.text = ''
    mkdir -p /usr/local/bin
    tmp=$(mktemp /usr/local/bin/.nu-login.XXXXXX)
    cat > "$tmp" <<'EOF'
    #!/bin/bash
    # `-c` runs (ssh commands, tools running $SHELL -c) are POSIX command lines: leave them to zsh.
    for arg in "$@"; do
      case "$arg" in
        -c|-[!-]*c*) exec -a zsh /bin/zsh "$@" ;;  # -c, -lc, -ic, ... (also after -l)
        -*) ;;
        *) break ;;
      esac
    done
    if [ -x /run/current-system/sw/bin/nu ]; then
      exec -a -nu /run/current-system/sw/bin/nu "$@"
    fi
    exec -a -zsh /bin/zsh "$@"
    EOF
    chmod 755 "$tmp"
    # mv replaces it atomically; a login never sees a half-written script.
    mv -f "$tmp" /usr/local/bin/nu-login
    dscl . -create /Users/${user} UserShell /usr/local/bin/nu-login
  '';
  # Still wanted: /etc/zshrc and /etc/zshenv set up nix for anything that runs zsh.
  programs.zsh.enable = true;
  environment.shells = [ pkgs.nushell "/usr/local/bin/nu-login" ];
  # nix-darwin only links systemPackages into /Applications/Nix Apps, so pass it everything the
  # shared modules give the user. Otherwise their GUI apps never show up as apps.
  environment.systemPackages = [
    pkgs.nushell
    # nix-locate with a prebuilt database; nushell's command_not_found hook uses it (config.nu).
    inputs.nix-index-database.packages.${pkgs.stdenv.hostPlatform.system}.nix-index-with-db
  ] ++ config.users.users.${user}.packages;

  fonts.packages = [ pkgs.jetbrains-mono pkgs.font-awesome ];

  nixpkgs.hostPlatform = "aarch64-darwin";
  system.stateVersion = 6;
}
