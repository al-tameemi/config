{ config, lib, pkgs, ... }:
{
  options.modules.dev.editors.gui.enable = lib.mkEnableOption "GUI editors";
  # Off by default: the closure is large (IDE tarball, JetBrains JDK) and unfree, so it dominates build time.
  options.modules.dev.editors.rustRover.enable = lib.mkEnableOption "JetBrains RustRover";

  config = lib.mkIf config.modules.dev.editors.gui.enable {
    users.users.${config.modules.username}.packages = with pkgs; [
      # vscode
      # code-cursor
      zed-editor
    ] ++ lib.optional config.modules.dev.editors.rustRover.enable pkgs.jetbrains.rust-rover;
  };
}
