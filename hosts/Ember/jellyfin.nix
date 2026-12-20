{ ... }:

{
  services.jellyfin.enable = true;

  users.users.jellyfin.extraGroups = [
    "render"
    "video"
  ];
}
