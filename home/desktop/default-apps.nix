{ ... }:

{
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "x-scheme-handler/http" = "brave-origin.desktop";
      "x-scheme-handler/https" = "brave-origin.desktop";
      "text/html" = "brave-origin.desktop";
      "application/pdf" = "brave-origin.desktop";
      "image/png" = "brave-origin.desktop";
      "image/jpeg" = "brave-origin.desktop";
      "image/gif" = "brave-origin.desktop";
      "image/webp" = "brave-origin.desktop";
      "image/svg+xml" = "brave-origin.desktop";
      "inode/directory" = "thunar.desktop";
      "text/plain" = "emacs.desktop";
      "video/mp4" = "mpv.desktop";
      "video/x-matroska" = "mpv.desktop";
      "video/webm" = "mpv.desktop";
      "audio/mpeg" = "mpv.desktop";
      "audio/flac" = "mpv.desktop";
      "audio/ogg" = "mpv.desktop";
    };
  };
}
