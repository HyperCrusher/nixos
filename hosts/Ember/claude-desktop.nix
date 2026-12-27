{ pkgs, inputs, ... }:

{
  environment.systemPackages = [
    (inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-desktop.override {
      commandLineArgs = "--password-store=gnome-libsecret";
    })
  ];
}
