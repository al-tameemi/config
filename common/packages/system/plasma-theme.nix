{ config, lib, pkgs, ... }:
{
  # Themes for KDE Plasma. Apply them once with ./home/plasma-apply.nu
  config = lib.mkIf config.services.desktopManager.plasma6.enable {
    environment.systemPackages = [
      # Colloid, pink folders, bold (1.5px) symbolic/panel icons. nixpkgs doesn't expose --bold.
      ((pkgs.colloid-icon-theme.override { colorVariants = [ "pink" ]; }).overrideAttrs (old: {
        installPhase = builtins.replaceStrings [ "--dest" ] [ "--bold --dest" ] old.installPhase;
        # The stdenv broken-symlink check walks ~22k symlinks one by one and was about 3 of the
        # 4 minutes this takes to build in CI. The package already deletes broken links itself
        # in postFixup, so the check has nothing left to catch.
        dontCheckForBrokenSymlinks = true;
      }))
      pkgs.kdePackages.qttools # qdbus, used by home/plasma-apply.nu
    ];
  };
}
