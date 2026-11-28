{ config, lib, pkgs, ... }:
{
  # Themes for KDE Plasma. Apply them once with ./home/plasma-apply.nu
  config = lib.mkIf config.services.desktopManager.plasma6.enable {
    environment.systemPackages = [
      # Colloid, pink folders, bold (1.5px) symbolic/panel icons. nixpkgs doesn't expose --bold.
      ((pkgs.colloid-icon-theme.override { colorVariants = [ "pink" ]; }).overrideAttrs (old: {
        installPhase = builtins.replaceStrings [ "--dest" ] [ "--bold --dest" ] old.installPhase;
      }))
      pkgs.kdePackages.qttools # qdbus, used by home/plasma-apply.nu
    ];
  };
}
