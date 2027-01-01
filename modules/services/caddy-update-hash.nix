{
  flake.modules.nixos.caddy-update-hash =
    {
      pkgs,
      ...
    }:
    let
      deployUser = "deploy";
      deployHome = "/var/lib/deploy";
      repoPath = "${deployHome}/dotfiles";
      githubRepo = "git@github.com:SamIAm789/dotfiles.git";
      caddyFile = "modules/services/caddy-new.nix";
      lockFile = "${deployHome}/.dotfiles.lock";
      caddyPackage = ".#nixosConfigurations.server.config.services.caddy.package";
    in
    {
      systemd.services.caddy-hash-update = {
        description = "Update Caddy plugin dependency hash";

        path = [
          pkgs.git
          pkgs.nix
          pkgs.openssh
          pkgs.coreutils
          pkgs.gnugrep
          pkgs.gnused
          pkgs.util-linux
        ];

        serviceConfig = {
          Type = "oneshot";
          User = deployUser;
          Group = deployUser;
          WorkingDirectory = repoPath;
          TimeoutStartSec = "2h";
        };

        environment = {
          HOME = deployHome;
        };

        script = ''
          set -euo pipefail

          # Wait for any other repository update to finish.
          exec 9>${lockFile}
          flock 9

          cd ${repoPath}

          # Ensure the repository exists.
          if [ ! -d .git ]; then
            git clone "${githubRepo}" .
          fi

          # Ensure the correct GitHub remote.
          current_origin="$(git remote get-url origin 2>/dev/null || true)"

          if [ "$current_origin" != "${githubRepo}" ]; then
            if git remote | grep -qx origin; then
              git remote set-url origin "${githubRepo}"
            else
              git remote add origin "${githubRepo}"
            fi
          fi

          # Start from the latest committed version.
          git fetch origin
          git reset --hard origin/main

          echo "Checking Caddy plugin hash..."

          # First try building with the existing hash.
          if build_output=$(nix build --no-link --print-build-logs "${caddyPackage}" 2>&1); then
            echo "Caddy plugin hash is already correct."
            exit 0
          fi

          # Only handle the expected Caddy plugin hash mismatch.
          if ! printf '%s\n' "$build_output" |
            grep -qE 'hash mismatch in fixed-output derivation.*caddy-src-with-plugins'; then
            echo "Build failed for a reason other than the expected Caddy hash mismatch:"
            printf '%s\n' "$build_output"
            exit 1
          fi

          # Extract the actual hash reported by Nix.
          actual_hash="$(
            printf '%s\n' "$build_output" |
            sed -nE 's/^[[:space:]]*got: (sha256-[A-Za-z0-9+/=]+)$/\1/p' |
            tail -n 1
          )"

          if [ -z "$actual_hash" ]; then
            echo "Could not extract the actual Caddy hash."
            printf '%s\n' "$build_output"
            exit 1
          fi

          echo "Found updated hash: $actual_hash"

          # Make sure there is exactly one hash assignment to update.
          hash_count="$(grep -Ec '^[[:space:]]*hash = "sha256-[^"]+";' "${caddyFile}")"

          if [ "$hash_count" -ne 1 ]; then
            echo "Expected exactly one Caddy plugin hash, found $hash_count."
            exit 1
          fi

          # Back up the file before modifying it.
          cp "${caddyFile}" "${caddyFile}.backup"

          # Replace the old hash.
          sed -i -E \
            "s|(^[[:space:]]*hash = \")[^\"]+(\";)|\1''${actual_hash}\2|" \
            "${caddyFile}"

          # Verify the updated hash by building again.
          if ! verify_output=$(nix build --no-link --print-build-logs "${caddyPackage}" 2>&1); then
            echo "Updated hash failed verification. Restoring original file."
            cp "${caddyFile}.backup" "${caddyFile}"
            rm -f "${caddyFile}.backup"
            printf '%s\n' "$verify_output"
            exit 1
          fi

          rm -f "${caddyFile}.backup"

          echo "Caddy build successful."

          # Commit only the Caddy configuration change.
          git add "${caddyFile}"

          if git diff --cached --quiet; then
            echo "No changes to commit."
            exit 0
          fi

          git config user.name "github-bot"
          git config user.email "github-bot@example.com"

          git commit -m "caddy: update plugin dependency hash $(date +%F)"
          git push origin HEAD:main

          echo "Caddy plugin hash successfully updated."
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