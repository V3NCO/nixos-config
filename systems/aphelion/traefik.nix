{ config, lib, ... }:
{
  systemd.services.traefik.serviceConfig.EnvironmentFile =
    "${config.services.traefik.dataDir}/cloudflare.env";

  services.traefik = {
    enable = true;

    staticConfigOptions = {
      global.sendAnonymousUsage = false;

      entryPoints = {
        web = {
          address = ":80";
          asDefault = true;
          http.redirections.entrypoint = {
            to = "websecure";
            scheme = "https";
          };
        };

        websecure = {
          address = ":443";
          asDefault = true;
          http.tls = { };
          transport.respondingTimeouts = {
            readTimeout = "0s";
            writeTimeout = "0s";
            idleTimeout = "600s";
          };
        };

        ssh = {
          address = ":222";
        };

        metrics = {
          address = "127.0.0.1:8082";
        };
      };

      metrics.prometheus = {
        entryPoint = "metrics";
        addEntryPointsLabels = true;
        addRoutersLabels = true;
        addServicesLabels = true;
      };

      log = {
        level = "DEBUG";
        filePath = "${config.services.traefik.dataDir}/traefik.log";
        format = "json";
      };

      accessLog = {
        filePath = "${config.services.traefik.dataDir}/access.log";
        format = "json";
        filters = {
          statusCodes = [
            "200-299"
            "400-599"
          ];
        };
        bufferingSize = 0;
        fields.headers = {
          defaultMode = "drop";
          names = {
            User-Agent = "keep";
          };
        };
      };

      certificatesResolvers.letsencrypt = {
        acme = {
          email = "certificates@v3nco.dev";
          storage = "${config.services.traefik.dataDir}/acme.json";
          httpChallenge = {
            entryPoint = "web";
          };
        };
      };

      api.dashboard = false;
    };

    dynamicConfigOptions = {
      http = {
        routers = {
          anubis = {
            entryPoints = [ "websecure" ];
            rule = "Host(`anubis.v3nco.dev`)";
            service = "anubis";
            tls.certResolver = "letsencrypt";
            middlewares = [ "security-headers" ];
          };

          # aperture-tts-slack = {
          #   entryPoints = [ "websecure" ];
          #   rule = "Host(`aperture-tts-slack.v3nco.dev`)";
          #   service = "aperture-tts-slack";
          #   tls.certResolver = "letsencrypt";
          #   middlewares = [ "security-headers" ];
          # };

          # nexus = {
          #   entryPoints = [ "websecure" ];
          #   rule = "Host(`nexus.v3nco.dev`)";
          #   service = "nexus";
          #   tls.certResolver = "letsencrypt";
          #   middlewares = [
          #     "security-headers"
          #     "anubis"
          #   ];
          # };

          # blahajid = {
          #   entryPoints = [ "websecure" ];
          #   rule = "Host(`identity.v3nco.dev`)";
          #   service = "blahajid";
          #   tls.certResolver = "letsencrypt";
          #   middlewares = [
          #     "security-headers"
          #   ];
          # };

          # synapse = {
          #   entryPoints = [ "websecure" ];
          #   rule = "Host(`synapse.v3nco.dev`)";
          #   service = "synapse";
          #   tls.certResolver = "letsencrypt";
          #   middlewares = [ "security-headers" ];
          # };

          git = {
            entryPoints = [ "websecure" ];
            rule = "Host(`git.v3nco.dev`)";
            service = "sentinel-sec";
            tls.certResolver = "letsencrypt";
            middlewares = [
              "security-headers"
              "anubis"
            ];
          };

          tinyauth = {
            entryPoints = [ "websecure" ];
            rule = "Host(`tinyauth.v3nco.dev`)";
            service = "sentinel-sec";
            tls.certResolver = "letsencrypt";
            middlewares = [
              "security-headers"
            ];
          };

          pocketid = {
            entryPoints = [ "websecure" ];
            rule = "Host(`pid.v3nco.dev`)";
            service = "sentinel-sec";
            tls.certResolver = "letsencrypt";
            middlewares = [
              "security-headers"
            ];
          };

          navidrome = {
            entryPoints = [ "websecure" ];
            rule = "Host(`navidrome.v3nco.dev`)";
            service = "sentinel-sec";
            tls.certResolver = "letsencrypt";
            middlewares = [
              "security-headers"
            ];
          };

          hajdentity = {
            entryPoints = [ "websecure" ];
            rule = "Host(`id.blahaj.engineering`)";
            service = "sentinel-sec";
            tls.certResolver = "letsencrypt";
            middlewares = [ "security-headers" ];
          };

          sharkey = {
            entryPoints = [ "websecure" ];
            rule = "Host(`social.blahaj.engineering`)";
            service = "sentinel-sec";
            tls.certResolver = "letsencrypt";
            middlewares = [ "security-headers" ];
          };

          matrix = {
            entryPoints = [ "websecure" ];
            rule = "Host(`grid.blahaj.engineering`)";
            service = "conduit";
            tls.certResolver = "letsencrypt";
            middlewares = [ "security-headers" ];
          };

          ipp = {
            entryPoints = [ "websecure" ];
            rule = "Host(`photos.esther.tf`)";
            service = "ipp";
            tls.certResolver = "letsencrypt";
            middlewares = [
              "security-headers"
              "anubis"
            ];
          };

          ipp-upload = {
            entryPoints = [ "websecure" ];
            rule = "Host(`photos.esther.tf`) && PathPrefix(`/upload`)";
            service = "ipp-upload";
            priority = 10;
            tls.certResolver = "letsencrypt";
            middlewares = [
              "security-headers"
              "anubis"
            ];
          };
        };

        services = {
          anubis.loadBalancer = {
            serversTransport = "insecureTransport";
            servers = [ { url = "http://localhost:7980"; } ];
          };
          conduit.loadBalancer = {
            serversTransport = "insecureTransport";
            servers = [ { url = "http://localhost:${toString config.services.matrix-conduit.settings.global.port}"; } ];
          };
          sentinel-sec.loadBalancer = {
            serversTransport = "insecureTransport";
            servers = [ { url = "https://100.96.199.124"; } ];
          };
          ipp.loadBalancer = {
            serversTransport = "insecureTransport";
            servers = [ { url = "https://100.96.199.124"; } ];
          };
          ipp.loadBalancer = {
            serversTransport = "insecureTransport";
            servers = [ { url = "http://localhost:${toString config.services.immich-public-proxy.port}"; } ];
          };
          ipp-upload.loadBalancer = {
            serversTransport = "insecureTransport";
            servers = [ { url = "http://localhost:${toString config.services.immich-public-proxy.upload.port}"; } ];
          };
        };

        middlewares = {
          local-ipwhitelist.ipAllowList.sourceRange = [
            "192.168.0.0/16"
            "10.0.0.0/8"
            "127.0.0.1/32"
            "172.16.0.0/12"
            "100.0.0.0/8"
          ];
          anubis.forwardauth.address = "http://localhost:7980/.within.website/x/cmd/anubis/api/check";
          security-headers.headers = {
            customResponseHeaders = {
              Server = "";
              X-Powered-By = "";
              X-Forwarded-Proto = "https";
            };
            sslProxyHeaders = {
              X-Forwarded-Proto = "https";
            };
            hostsProxyHeaders = [ "X-Forwarded-For" ];
            contentTypeNosniff = true;
            customFrameOptionsValue = "SAMEORIGIN";
            browserXssFilter = false;
            referrerPolicy = "strict-origin-when-cross-origin";
            forceSTSHeader = true;
            stsIncludeSubdomains = true;
            stsSeconds = 63072000;
            stsPreload = true;
          };
          rate-limit = {
            rateLimit = {
              average = 5;
              burst = 20;
              period = 5;
            };
          };
          basic-auth = {
            basicAuth = {
              usersFile = "${config.services.traefik.dataDir}/admindash.htpasswd";
            };
          };
        };
        serversTransports = {
          insecureTransport.insecureSkipVerify = true;
        };
      };

      tcp = {
        routers = {
          git-ssh = {
            entryPoints = [ "ssh" ];
            rule = "HostSNI(`*`)";
            service = "git-ssh-service";
          };
        };

        services = {
          git-ssh-service = {
            loadBalancer = {
              servers = [
                { address = "100.96.199.124:222"; }
              ];
            };
          };
        };
      };

      tls = {
        options = {
          default = {
            sniStrict = false;
            minVersion = "VersionTLS12";
            cipherSuites = [
              "TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256"
              "TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256"
              "TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384"
              "TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384"
              "TLS_ECDHE_ECDSA_WITH_CHACHA20_POLY1305"
              "TLS_ECDHE_RSA_WITH_CHACHA20_POLY1305"
            ];
          };
        };
      };
    };
  };
}
