{
  flake.modules.nixos.gnome =
  {
    pkgs,
    ...
  }:
  {

    services.displayManager.gdm.enable = true;
    services.desktopManager.gnome.enable = true;

    environment.gnome.excludePackages = with pkgs; [
      gnome-music
      gnome-tour
      gnome-weather
      epiphany
      simple-scan
      totem
    ];

  #environment.systemPackages = with pkgs; [
  #  gnome-tweaks
  #  gnomeExtensions.dash-to-dock
  #  gnomeExtensions.gsconnect
  #];

    programs.kdeconnect = {
      enable = true;
      package = pkgs.gnomeExtensions.gsconnect;
    };

    services.flatpak.enable = true;

    #systemd.services.flatpak-repo = {
    #  wantedBy = [ "multi-user.target" ];
    #  path = [ pkgs.flatpak ];
    #  script = ''
    #    flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
    #  '';
    #};

    programs.firefox.enable = true;

    programs.dconf.enable = true;

    home-manager.users.sam = {

      imports = [
      #  inputs.nix-flatpak.homeManagerModules.nix-flatpak
      ];

      services.flatpak.packages = [
        "com.belmoussaoui.Authenticator"
        "com.github.tchx84.Flatseal"
      ];

      home.packages = with pkgs; [
        gnome-tweaks
        gnomeExtensions.dash-to-dock
        gnomeExtensions.gsconnect
         gnomeExtensions.wallpaper-slideshow
        kitty
      ];

      dconf = {

        enable = true;

        settings = {
          "org/gnome/desktop/interface" = { color-scheme = "prefer-dark"; };

          "org/gnome/desktop/peripherals/touchpad" = { natural-scroll = false; };

          "org/gnome/shell/extensions/dash-to-dock" = {
            multi-monitor = true;
            #transparency-mode = "'DYNAMIC'";
            backgroun-opacity = "0.35";
          };

          "org/gnome/shell" = {
            favorite-apps = [
              "org.gnome.Nautilus.desktop"
              "org.gnome.Ptyxis.desktop"
              "org.gnome.TextEditor.desktop"
              "firefox.desktop"
              "spotify.desktop"
              "joplin.desktop"
              "writer.desktop"
              "calc.desktop"
              "zotero.desktop"
              "com.bellmoussaoui.Authenticator.desktop"
            ];
          };

          "org/gnome/shell" = {
            enabled-extensions = with pkgs.gnomeExtensions; [
              blur-my-shell.extensionUuid
              dash-to-dock.extensionUuid
              gsconnect.extensionUuid
              wallpaper-slideshow.extensionUuid
            ];
          };
        };
      };
    };
  };
}
