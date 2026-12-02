
{
  flake.modules.nixos.caddy-hash-update =
  {
    pkgs,
    ...
  }:
  let
    deployUser = "deploy";
    deployHome = "/var/lib/deploy";
    repoPath = "${deployHome}/dotfiles";
    caddyFile = "modules/services/caddy-new.nix";
    target = ".#nixosConfigurations.server.config.services.caddy.package";
  in
  {
    systemd.services.caddy-hash-update = {
      description = "Update Caddy plugin dependency hash";

      path = [
        pkgs.git
        pkgs.nix
        pkgs.openssh
        pkgs.coreutils
        pkgs.gnused
        pkgs.gnugrep
        pkgs.util-linux
      ];

      serviceConfig = {
        Type = "oneshot";
        User = deployUser;
        WorkingDirectory = repoPath;
        TimeoutStartSec = "2h";
      };

      environment.HOME = deployHome;

      script = ''
        set -euo pipefail

        # Shared lock with flake-update.
        exec 9>/var/lib/deploy/.dotfiles.lock
        flock 9

        cd ${repoPath}

        if [ ! -d .git ]; then
          git clone git@github.com:SamIAm789/dotfiles.git .
        fi

        git fetch origin
        git reset --hard origin/main

        echo "Checking Caddy package..."

        if build_output="$(nix build --no-link --print-build-logs ${target} 2>&1)"; then
          echo "Caddy plugin hash is already valid."
          exit 0
        fi

        # Only handle the specific Caddy plugin hash mismatch.
        if ! printf '%s\n' "$build_output" |
          grep -Eq 'hash mismatch in fixed-output derivation.*caddy-src-with-plugins'; then
          printf '%s\n' "$build_output"
          echo "Build failed for a reason other than the Caddy plugin hash."
          exit 1
        fi

        actual_hash="$(
          printf '%s\n' "$build_output" |
          sed -nE 's/^[[:space:]]*got: (sha256-[A-Za-z0-9+/=]+)$/\1/p' |
          tail -n1
        )"

        if [ -z "$actual_hash" ]; then
          printf '%s\n' "$build_output"
          echo "Could not extract the replacement hash."
          exit 1
        fi

        echo "Found replacement hash: $actual_hash"

        hash_count="$(grep -Ec '^[[:space:]]*hash = "sha256-[A-Za-z0-9+/=]+";' ${caddyFile})"

        if [ "$hash_count" -ne 1 ]; then
          echo "Expected exactly one Caddy plugin hash in ${caddyFile}."
          exit 1
        fi

        backup="$(mktemp)"
        cp ${caddyFile} "$backup"

        sed -i -E \
          "s|(hash = \")sha256-[A-Za-z0-9+/=]+(\";)|\1$actual_hash\2|" \
          ${caddyFile}

        echo "Verifying updated Caddy package..."

        if ! verify_output="$(nix build --no-link --print-build-logs ${target} 2>&1)"; then
          printf '%s\n' "$verify_output"
          echo "Verification failed; restoring original hash."
          cp "$backup" ${caddyFile}
          rm -f "$backup"
          exit 1
        fi

        rm -f "$backup"

        git add -- ${caddyFile}

        if git diff --cached --quiet; then
          echo "No changes to commit."
          exit 0
        fi

        git config user.name "github-bot"
        git config user.email "github-bot@example.com"

        git commit -m "caddy: update plugin dependency hash $(date +%F)"
        git push origin HEAD:main

        echo "Caddy plugin hash updated and pushed."
      '';
    };

    systemd.timers.caddy-hash-update = {
      wantedBy = [ "timers.target" ];

      timerConfig = {
        OnCalendar = "Sun *-*-* 03:00:00";
        Persistent = true;
        RandomizedDelaySec = "15m";
      };
    };
  };
}
