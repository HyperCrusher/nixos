{ ... }:

{
  programs.tmux = {
    enable = true;
    terminal = "tmux-256color";
    mouse = true;
    # /run is wiped on logout
    secureSocket = false;
  };
}
