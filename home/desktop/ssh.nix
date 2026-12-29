{ inputs, ... }:

let
  key = "~/.ssh/id_github";
in
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "github.com" = {
        IdentityFile = key;
        IdentitiesOnly = "yes";
        StrictHostKeyChecking = "accept-new";
      };
      "*".IdentityFile = key;
    };
  };

  home.file.".ssh/id_github.pub".source = inputs.nix-secrets + "/github_ssh_key.pub";
}
