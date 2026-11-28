{ config, lib, ... }:
{
  nixpkgs.config.allowUnfree = true;
  nix.settings = {
    trusted-users = [ "root" config.modules.username ];
    experimental-features = [ "nix-command" "flakes" ];
    # CI pushes what it builds (Colloid icons, xwayland, Discord/Steam wrappers, ...) here.
    substituters = [ "https://al-tameemi.cachix.org" ];
    trusted-public-keys = [ "al-tameemi.cachix.org-1:TzAyHjaM5ROnrL3M9Q6nDpBs98YpDazyBQN9K4YRIMU=" ];
  };
  nix.optimise.automatic = true;
}
