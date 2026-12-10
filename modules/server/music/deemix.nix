{ config, ... }:

let
  dataDir = "/var/lib/deemix";
  downloadDir = "/shared/downloads/deemix";
  port = 8301;
in
{
  homelab.ports = [ port ];
  homelab.services.deemix = {
    subdomain = "deemix";
    zone = "v3nco";
    upstream = {
      scheme = "http";
      host = "127.0.0.1";
      port = port;
    };
    middlewares = [ "security-headers" "tinyauth" ];
  };

  systemd.tmpfiles.rules = [
    "d ${dataDir} 0750 1000 1000 -"
    "d ${downloadDir} 2770 1000 976 -"
  ];

  virtualisation.oci-containers.containers.deemix = {
    image = "ghcr.io/bambanah/deemix:latest";
    autoStart = true;
    environment = {
      DEEMIX_SERVER_PORT = toString port;
      DEEMIX_HOST = "127.0.0.1";
      DEEMIX_DATA_DIR = "/config";
      DEEMIX_MUSIC_DIR = "/downloads";
      DEEMIX_SINGLE_USER = "true";
      PUID = "1000";
      PGID = "976";
      UMASK_SET = "002";
    };
    volumes = [
      "${dataDir}:/config"
      "${downloadDir}:/downloads"
    ];
    extraOptions = [ "--network=host" ];
  };
}
