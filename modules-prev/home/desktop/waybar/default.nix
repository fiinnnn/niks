{
  config,
  lib,
  namespace,
  pkgs,
  ...
}:
with lib;
with lib.${namespace}; let
  cfg = config.${namespace}.desktop.waybar;
in {
  options.${namespace}.desktop.waybar = {
    enable = mkBoolOpt false "Enable waybar";
  };

  config = mkIf cfg.enable {
    programs.waybar = {
      enable = true;

      settings = {
        mainBar = {
          layer = "top";
          position = "top";

          height = 30;
          margin-top = 5;
          margin-left = 10;
          margin-right = 10;

          modules-left = ["sway/workspaces" "sway/mode" "memory"];
          modules-center = [];
          modules-right = [
            "pulseaudio"
            "network"
            "battery"
            "clock"
          ];

          memory = {
            format = "{}%  ";
          };
          clock = {
            format = "{:%H:%M %Y-%m-%d}";
          };
          network = {
            format-wifi = "  {signalStrength}%";
            format-ethernet = "󰈀  {ifname}";
            tooltip-format = "{ifname} via {gwaddr}";
            format-disconnected = "󱚼 ";
            format-alt = "{ifname}: {ipaddr}/{cidr}";
          };
          pulseaudio = {
            format = "{icon}  {volume}%";
            format-bluetooth = "{volume}% {icon} {format_source}";
            format-bluetooth-muted = " {icon} {format_source}";
            format-muted = " {format_source}";
            format-icons = {
              headphone = "";
              hands-free = "";
              headset = "";
              phone = "";
              portable = "";
              car = "";
              default = ["" "" ""];
            };
            on-click = "pavucontrol";
          };
        };
      };

      style = ''
        * {
          font-family: Iosevka NF;
          font-size: 13px;
          color: #fff;
        }

        window#waybar {
          background: transparent;
          border-radius: 13px;
        }

        .modules-right,
        .modules-left {
          background-color: rgba(31, 31, 40, 0.6);
          border-radius: 13px;
          padding: 0 5px;
        }
      '';
    };

    wayland.windowManager.sway.config = {
      bars = [
        {command = "${pkgs.waybar}/bin/waybar";}
      ];
    };

    stylix.targets.waybar.enable = false;
  };
}
