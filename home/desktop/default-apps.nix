{ ... }:

let
  browser = "brave-origin.desktop";
  player = "mpv.desktop";
in
{
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "x-scheme-handler/http" = browser;
      "x-scheme-handler/https" = browser;
      "text/html" = browser;
      "application/pdf" = browser;
      "image/png" = browser;
      "image/jpeg" = browser;
      "image/gif" = browser;
      "image/webp" = browser;
      "image/svg+xml" = browser;
      "inode/directory" = "thunar.desktop";
      "text/plain" = "emacs.desktop";
      "video/mp4" = player;
      "video/x-matroska" = player;
      "video/webm" = player;
      "audio/mpeg" = player;
      "audio/flac" = player;
      "audio/ogg" = player;
    };
  };
}
