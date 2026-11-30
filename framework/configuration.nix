
{ config, pkgs, ... }:
{
  imports = [ ./wireguard.nix ];
  modules.username = "mohammed";
  modules.boot.silent = true;
  modules.desktop.enable = true;
  modules.desktop.dev.enable = true;
  modules.services.desktop.enable = true;
  modules.virt.gui.enable = true;

  # Laptop: follow location for the timezone.
  services.automatic-timezoned.enable = true;
  boot.loader.systemd-boot.enable = true;
	networking.hostName = "framework";
	system.stateVersion = "24.11";
  boot.initrd.luks.devices."luks-cf287307-5394-4eb1-8973-4d7067d08036".device = "/dev/disk/by-uuid/cf287307-5394-4eb1-8973-4d7067d08036";
  boot.resumeDevice = "/dev/disk/by-uuid/92724313-234c-41b4-bd6c-ffa05890572a";
	services.fprintd.enable = true;
	security.pam.services.swaylock.fprintAuth = false;
  boot.kernelPackages = pkgs.linuxPackages_zen;
	boot.plymouth.enable = true;
	services.fwupd.enable = true;
	services.power-profiles-daemon.enable = true;
	services.upower.enable = true;
  hardware.bluetooth.enable = true;

	# services.grafana = {
	#   enable = true;
	#   settings = {
	#     server = {
	#       # Listening Address
	#       http_addr = "127.0.0.1";
	#       # and Port
	#       http_port = 3000;
	#       # Grafana needs to know on which domain and URL it's running
	#       domain = "localhost";
	#       serve_from_sub_path = true;
	#     };
	#   };
	# };
}
