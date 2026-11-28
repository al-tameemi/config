{ config, lib, pkgs, ... }:
{
  options.modules.dev.langs.enable = lib.mkEnableOption "development languages";
  # Off by default: prefer a per-project flake (devShell) for Rust toolchains.
  options.modules.dev.langs.rust.enable = lib.mkEnableOption "rustup";

  config = lib.mkIf config.modules.dev.langs.enable {
    users.users.${config.modules.username}.packages = with pkgs; [
      python3
      lldb
      # haskellPackages.ghcup
    ] ++ lib.optional config.modules.dev.langs.rust.enable pkgs.rustup;
  };
}
