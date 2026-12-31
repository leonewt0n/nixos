{config, lib, pkgs, ... }: {
  imports = [ ./hardware-configuration.nix ];
  system = { copySystemConfiguration = true; stateVersion = "26.05"; };
  time.timeZone = "America/Los_Angeles";
  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  hardware.graphics.enable = true;
  boot = {consoleLogLevel = 3; initrd.compressor = "lz4";kernelParams = [ "systemd.show_status=auto" "quiet" "udev.log_level=3" "rd.udev.log_level=3" "8250.nr_uarts=0" "pcie_aspm=off" "intel_iommu=on" "iommu=pt" "split_lock_detect=off" "radeon.si_support=0" "amdgpu.si_support=1" ]; loader = { systemd-boot.enable = true; efi.canTouchEfiVariables = true; }; supportedFilesystems = [ "btrfs" ];kernelPackages = pkgs.linuxPackages_latest; };
  fileSystems."/mnt/pool" = { device = "/dev/disk/by-uuid/de16d916-380a-4d43-9ce2-e5da254059e8"; fsType = "btrfs"; options = [ "degraded" "defaults" "compress=zstd" ]; };
  fileSystems."/".options = [ "compress=zstd" ];
  networking = { useNetworkd = true; networkmanager.enable = false; firewall = { allowedTCPPorts = [ 5000 80 443 ]; allowedUDPPorts = [ 5000 10000 ]; }; };
  environment = { variables.EDITOR = "hx"; systemPackages = with pkgs; [  mako tailscale helix git btop ghostty tmux fzf fuzzel google-chrome swaybg xwayland-satellite ]; };
  programs = {
    steam.enable = true;
    niri.enable = true;
    zsh = { enable = true; enableCompletion = true; autosuggestions.enable = true; syntaxHighlighting.enable = true; ohMyZsh = { enable = true; theme = "robbyrussell"; plugins = [ "git" ]; }; };
    fzf = { fuzzyCompletion = true; keybindings = true; };
  };
  users.users = {
    nix = { isNormalUser = true; description = "nix"; shell = pkgs.zsh; extraGroups = [  "wheel" "docker" ]; };
  };
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
  };
  services = {
   scx-loader = {
    enable = true;
    config = {
      default_sched = "scx_lavd";
      default_mode = "Gaming";
     };
   };
    openssh.enable = true;
    tailscale = { enable = true; openFirewall = true; };
    flatpak.enable = true;
      };
  systemd.network.wait-online.enable = false;
  
  virtualisation.docker = { enableOnBoot = false; enable = true; daemon.settings = { log-driver = "json-file"; log-opts = { max-size = "10m"; max-file = "3"; }; }; };
  systemd = {
    services.duckdns = { description = "Update DuckDNS IP"; path = [ pkgs.curl ]; script = ''curl -s "https://www.duckdns.org/update?domains=leonewton&token=4eab7f8f-7105-4bae-a01a-26ee4306df5d&ip="''; serviceConfig.Type = "oneshot"; };
    timers.duckdns = { wantedBy = [ "timers.target" ]; timerConfig = { OnBootSec = "1m"; OnUnitActiveSec = "5m"; }; };
  };
}
