{
  inputs,
  ...
}:
{
  flake.modules.nixos.norish-hm =
  {
    config,
    ...
  }:
  {
    #networking.firewall.allowedTCPPorts = [ 7000 ];

    home-manager.users.sam = { pkgs, config, ... }: {

      imports = [ inputs.quadlet-nix.homeManagerModules.quadlet ];

      virtualisation.quadlet = {
        autoUpdate = {
          enable = true;
          calendar = "*-*-* 04:00:00";
        };
        pods.norish = {
          autoStart = true;
          podConfig = {
            name = "norish";
            publishPorts = [ "127.0.0.1:7000:3000" ];
          };
        };
        containers = {
          norish-app = {
            autoStart = true;
            serviceConfig = {
              RestartSec = "10";
              Restart = "always";
            };
            unitConfig = {
              After = [
                "norish-db.service"
                "norish-redis.service"
              ];
            };
            containerConfig = {
              image = "docker.io/norishapp/norish:latest";
              pod = "norish.pod";
              environments = {
                AUTH_URL =  "https://norish.pertaka.duckdns.org";
                DATABASE_URL = "postgres://postgres:norish@localhost:5432/norish";
                MASTER_KEY = "EUpSSTvMSV9lj8ISvAbQBh6WCv6XjhBUQfGimLz8jog=";
                CHROME_WS_ENDPOINT = "ws://127.0.0.1:3001";
                UPLOADS_DIR = "/app/uploads";
                NEXT_PUBLIC_LOG_LEVEL = "info";
                REDIS_URL = "redis://localhost:6379";
                RECIPE_RENDERER= "chrome";
                AI_ENABLED = "true";
              };
              volumes = [ "/persist/containers/norish/data:/app/uploads" ];
              #healthCmd = ''
              #node -e "require('http').get('http://localhost:3000/api/v1/health', r => process.exit(r.statusCode===200?0:1))"
              #'';              healthInterval = "1m";
              #healthRetries = 3;
              #healthStartPeriod = "1m";
              #healthTimeout = "15s";
            };
          };
          norish-db = {
            containerConfig = {
              name = "norish-db";
              pod = "norish.pod";
              environments = {
                POSTGRES_USER = "postgres";
                POSTGRES_PASSWORD = "norish";
                POSTGRES_DB = "norish";
              };
              image = "docker.io/postgres:17-alpine";
              volumes = [ "/persist/containers/norish/postgres:/var/lib/postgresql/data" ];
            };
            serviceConfig = {
              Restart = "always";
            };
          };
          chrome-headless = {
            containerConfig = {
              name = "chrome-headless";
              pod = "norish.pod";
              exec = [
                "chromium-browser"
                "--no-sandbox"
                "--disable-setuid-sandbox"
                "--disable-gpu"
                "--disable-dev-shm-usage"
                "--remote-debugging-address=0.0.0.0"
                "--remote-debugging-port=3001"
                "--headless"
              ];
              image = "docker.io/zenika/alpine-chrome:latest";
            };
            serviceConfig = {
               Restart = "always";
            };
          };
          norish-redis = {
            containerConfig = {
              pod = "norish.pod";
              name = "norish-redis";
              image = "docker.io/redis:8.6.0";
              volumes = [ "/persist/containers/norish/redis:/data" ];
            };
            serviceConfig = {
              Restart = "always";
            };
          };
        };
      };
    };
  };
}
