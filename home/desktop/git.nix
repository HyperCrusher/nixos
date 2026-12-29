{ inputs, ... }:

let
  email = "hypercrusher@proton.me";
in
{
  programs.git = {
    enable = true;
    signing = {
      format = "ssh";
      key = "~/.ssh/id_github.pub";
      signByDefault = true;
    };
    settings = {
      user.name = "Hyper";
      user.email = email;
      init.defaultBranch = "master";
      gpg.ssh.allowedSignersFile = "~/.ssh/allowed_signers";
    };
  };

  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
  };

  home.file.".ssh/allowed_signers".text =
    "${email} " + builtins.readFile (inputs.nix-secrets + "/github_ssh_key.pub");
}
