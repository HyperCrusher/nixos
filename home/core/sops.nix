{
  inputs,
  pkgs,
  config,
  ...
}:

{
  imports = [ inputs.sops-nix.homeManagerModules.sops ];

  home.file.".config/sops/age/keys.txt".source = inputs.nix-secrets + "/yubikey-identity.txt";

  sops = {
    defaultSopsFile = inputs.nix-secrets + "/secrets/personal.yaml";
    age = {
      keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
      plugins = [ pkgs.age-plugin-yubikey ];
    };
    secrets.deepseek_api_key = { };
    secrets.github_ssh_key.path = "${config.home.homeDirectory}/.ssh/id_github";
    templates.authinfo = {
      path = "${config.home.homeDirectory}/.authinfo";
      content = ''
        machine api.deepseek.com login apikey password ${config.sops.placeholder.deepseek_api_key}
      '';
    };
  };
}
