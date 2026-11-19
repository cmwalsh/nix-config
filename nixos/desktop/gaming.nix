{ pkgs, ... }:

{
  programs.steam = {
    enable = true;
    gamescopeSession.enable = true;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
  };

  environment.systemPackages = with pkgs; [
    mangohud
    lutris
    protonup-qt
    bottles
  ];

  programs.gamemode.enable = true;
}
