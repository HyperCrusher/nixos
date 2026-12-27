{ inputs, ... }:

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
      user.email = "hypercrusher@proton.me";
      init.defaultBranch = "master";
      gpg.ssh.allowedSignersFile = "~/.ssh/allowed_signers";
    };
  };

  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
  };

  home.file.".ssh/allowed_signers".text =
    "hypercrusher@proton.me " + builtins.readFile (inputs.nix-secrets + "/github_ssh_key.pub");
}
