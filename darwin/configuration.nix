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

  modules.cli-utils.enable = true;
  modules.misc.enable = true;
  modules.dev.minimal.enable = true;
  modules.dev.editors.gui.enable = true;
  modules.dev.editors.tui.enable = true;
  modules.dev.utils.gui.enable = true;
  modules.dev.utils.tui.enable = true;
  modules.dev.langs.enable = true;

  modules.dotfiles.apps = [ "alacritty" "helix" "nushell" ];

  # Login shell. Set with dscl because users.users.<name>.shell only applies to users that
  # nix-darwin creates and owns (users.knownUsers), which should not include the primary account.
  system.activationScripts.postActivation.text = ''
    dscl . -create /Users/${user} UserShell /run/current-system/sw/bin/nu
  '';
  # Still wanted: /etc/zshrc and /etc/zshenv set up nix for anything that runs zsh.
  programs.zsh.enable = true;
  environment.shells = [ pkgs.nushell ];
  # nix-darwin only links systemPackages into /Applications/Nix Apps, so pass it everything the
  # shared modules give the user. Otherwise their GUI apps never show up as apps.
  environment.systemPackages = [
    pkgs.nushell
    # nix-locate with a prebuilt database; nushell's command_not_found hook uses it (config.nu).
    inputs.nix-index-database.packages.${pkgs.stdenv.hostPlatform.system}.nix-index-with-db
  ] ++ config.users.users.${user}.packages;
  environment.variables.EDITOR = "hx";

  fonts.packages = [ pkgs.jetbrains-mono pkgs.font-awesome ];

  nixpkgs.hostPlatform = "aarch64-darwin";
  system.stateVersion = 6;
}
