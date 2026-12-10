{ config, pkgs, ... }:
{
  homelab = {
    ports = [ config.services.aurral.port ];
    services = {
      aurral = {
        subdomain = "aurral";
        zone = "v3nco";
        upstream = {
          scheme = "http";
          host = "127.0.0.1";
          port = config.services.aurral.port;
        };
        middlewares = [
          "security-headers"
        ];
      };
    };
  };

  services.aurral = {
    enable = true;
    group = "music";
    package = pkgs.aurral.overrideAttrs (_: { doCheck = false; }); 
    plugins = with pkgs.aurralPlugins; [road-trip metadata];
    port = 8686;
    directories = [ "/shared/music" "/shared/" "/shared/vocaloid" ];
    environment = {
      LIBRARY_FOLDER = "/shared/music";
      TRUST_PROXY = "true";
    };
  };

  users.groups.music = {};
  users.users.aurral.group = "music";
}
