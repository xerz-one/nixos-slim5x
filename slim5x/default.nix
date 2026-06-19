{
  config,
  options,
  lib,
  pkgs,
  modulesPath,
  ...
}:

{
  nixpkgs.hostPlatform = lib.mkDefault "aarch64-linux";
  hardware.enableRedistributableFirmware = lib.mkDefault true;
}
