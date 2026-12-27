{ inputs, ... }:

{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."github.com" = {
      IdentityFile = "~/.ssh/id_github";
      IdentitiesOnly = "yes";
      StrictHostKeyChecking = "accept-new";
    };
  };

  home.file.".ssh/id_github.pub".source = inputs.nix-secrets + "/github_ssh_key.pub";
}
