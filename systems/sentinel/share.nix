{ config, pkgs, inputs, ... }:
let
  copysettings = config.services.copyparty.settings;

  ftpPassive = { from = 12000; to = 12049; };
  tftpData = { from = 12050; to = 12099; };
  range = r: "${toString r.from}-${toString r.to}";

  lanRules = {
    allowedTCPPorts = [ copysettings.ftp copysettings.sftp ];
    allowedTCPPortRanges = [ ftpPassive ];
    allowedUDPPorts = [ copysettings.tftp ];
    allowedUDPPortRanges = [ tftpData ];
  };
in
{
  imports = [ inputs.copyparty.nixosModules.default ];
  nixpkgs.overlays = [ inputs.copyparty.overlays.default ];

  homelab = {
    ports = [ copysettings.p copysettings.ftp copysettings.sftp copysettings.tftp ];

    services.copyparty = {
      subdomain = "cp";
      zone = "v3nco";
      upstream = {
        scheme = "http";
        host = "127.0.0.1";
        port = copysettings.p;
      };
      middlewares = [ "security-headers" "local-ipwhitelist" ];
    };
  };

  networking.firewall.interfaces = {
    br0 = lanRules;
    tailscale0 = lanRules;
  };

  services.copyparty = {
    enable = true;
    user = "copyparty";
    group = "music";

    package = pkgs.copyparty.override {
      withHashedPasswords = true;
      withCertgen = true;
      withThumbnails = true;
      withFastThumbnails = true;
      withMediaProcessing = true;
      withBasicAudioMetadata = true;
      withZeroMQ = true;
      withFTP = true;
      withFTPS = true;
      withTFTP = true;
      withSMB = false;
      withMagic = true;
      extraPythonPackages = (p: [ p.paramiko ]);
    };

    settings = {
      name = "quasarparty";
      site = "https://cp.v3nco.dev/";
      no-reload = true;

      i = "127.0.0.1";
      p = 3289;

      xff-hdr = "x-real-ip";
      rproxy = 1;

      ftp-i = "0.0.0.0";
      ftp = 3921;
      ftp-pr = range ftpPassive;

      sftp-i = "0.0.0.0";
      sftp = 2389;
      sftp-pw = true;

      tftp-i = "0.0.0.0";
      tftp = 3969;
      tftp-pr = range tftpData;

      usernames = true;
      shr = "/shr";
      rss = true;
      e2dsa = true;
      e2ts = true;
      hist = "/var/lib/copyparty";
    };

    accounts.esther.passwordFile = "/var/lib/secrets/copyparty/esther_pw";

    groups.admin = [ "esther" ];

    volumes."/shared" = {
      path = "/shared";
      access = {
        r = "*";
        rwmda = "@admin";
      };
      flags = {
        fk = 4;
        scan = 60;
      };
    };
  };

  services.nfs.server = {
    enable = true;
    exports = ''
      /shared  192.168.0.0/24(rw,sync,no_subtree_check,no_root_squash) 100.64.0.0/10(rw,sync,no_subtree_check,no_root_squash)
    '';
  };

  networking.firewall = {
    allowedTCPPorts = [ 2049 ];
    trustedInterfaces = [ "tailscale0" ];
  };
}
