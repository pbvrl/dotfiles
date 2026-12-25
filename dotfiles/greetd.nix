{
  config,
  pkgs,
  ...
}: let
  sessions = "${config.services.displayManager.sessionData.desktops}/share/wayland-sessions";
  autologinDelay = 5;
  autologin = pkgs.writeShellScript "autologin" ''
    printf '\033[2J\033[H'
    echo "Starting Sway in ${toString autologinDelay} seconds. Press any key for tuigreet."
    if read -r -s -n 1 -t ${toString autologinDelay} _; then
      exit
    fi
    exec sway
  '';
in {
  services.displayManager.sessionPackages = [pkgs.sway];
  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings = {
      initial_session = {
        command = "${autologin}";
        user = config.userDefinedGlobalVariables.username;
      };
      default_session.command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-session --sessions ${sessions} --cmd sway";
    };
  };
}
