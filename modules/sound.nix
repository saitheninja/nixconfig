{ config, lib, ... }:

{
  options.configSound.enable = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = "Enable Pipewire, add some latency optimisations.";
  };

  config = lib.mkIf config.configSound.enable {
    boot.kernel.sysctl = {
      # lower number means use ram more, swap to disk less
      # helps with audio latency
      # min 0, max 200, default 60
      "vm.swappiness" = 10;
    };

    security.rtkit.enable = true;

    # See https://github.com/musnix/musnix
    # Grant real-time priority and unlimited memory locking to the audio group.
    security.pam.loginLimits = [
      # Do not move RAM to swap. Swap is stored on disk, so it is slow.
      {
        domain = "@audio";
        type = "-";
        item = "memlock";
        # WARN If "unlimited", system may lock up if RAM is filled. Cap locked memory instead of unlimited.
        # value = "unlimited";
        value = "8388608"; # 8 GB, in KB.
        # value = "16777216"; # 16 GB, in KB.
      }
      # Let audio threads bypass normal CPU scheduling, so audio processing happens immediately.
      {
        domain = "@audio";
        type = "-";
        item = "rtprio";
        # WARN Set to 95 to keep critical kernel threads (like USB or disk controllers) above audio apps.
        # value = "99";
        value = "95";
      }
      # Raise the limit on how many files, sockets, and audio streams a single process can open at once.
      # Prevents apps from crashing with "Too many open files" errors.
      # {
      #   domain = "@audio";
      #   type = "soft";
      #   item = "nofile";
      #   value = "4096";
      #   value = "99999";
      # }
      # {
      #   domain = "@audio";
      #   type = "hard";
      #   item = "nofile";
      #   value = "99999";
      # }
    ];

    services.pipewire = {
      enable = true;

      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      jack.enable = true;

      # use the example session manager (no others are packaged yet so this is enabled by default,
      # no need to redefine it in your config for now)
      #media-session.enable = true;
    };
    services.pulseaudio.enable = false;
  };
}
