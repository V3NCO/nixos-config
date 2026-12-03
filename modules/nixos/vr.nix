{ lib, unstable, pkgs, ... }:
{
  services.wivrn = {
    enable = true;
    openFirewall = true;
    package = unstable.wivrn;
  };

  environment.systemPackages = with pkgs; [
    wayvr
    android-tools
    unstable.bs-manager
  ];

  programs.steam.package = lib.mkDefault (
    pkgs.steam.override (prev: {
      extraEnv = {
        PRESSURE_VESSEL_IMPORT_OPENXR_1_RUNTIMES = "1";
        PRESSURE_VESSEL_FILESYSTEMS_RW = "$XDG_RUNTIME_DIR/wivrn/comp_ipc";
      } // (prev.extraEnv or {});
    })
  );
}
