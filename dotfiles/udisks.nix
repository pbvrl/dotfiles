# (Auto)Mount block devices.
{
  pkgs,
  config,
  ...
}: let
  user = "${config.userDefinedGlobalVariables.username}";
in {
  services.udisks2.enable = true;

  # Runs as the user so drives land in /run/media/<user>, where the user's scripts can reach them.
  systemd.services.automount = {
    script = builtins.readFile ../scripts_as_dotfiles/udisks/automount.sh;
    environment = {
      AUTOMOUNTABLE_SERIALS_FILE = config.sops.secrets."USUAL_USBS_SERIALS".path;
      USER_UID = toString config.users.users.${user}.uid;
    };
    path = with pkgs; [
      bash
      coreutils # Provides stdbuf
      systemd # Provides udevadm
      udisks2
    ];
    wantedBy = ["multi-user.target"];
    serviceConfig = {
      Restart = "always";
      User = user;
    };
  };
  # Allows mounting with 'udisksctl mount --no-user-interaction' to the user and the automount service.
  # The service has no login session on the drive's seat, so udisks checks 'filesystem-mount-other-seat' for it.
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if ((action.id == "org.freedesktop.udisks2.filesystem-mount" ||
           action.id == "org.freedesktop.udisks2.filesystem-mount-other-seat") &&
          subject.user == "${user}") {
        return polkit.Result.YES;
      }
    });
  '';
}
