{ pkgs, ... }:

let
  shadercSource = pkgs.runCommand "shaderc-source" { } ''
    cp -r --no-preserve=mode ${pkgs.shaderc.src} $out
    mkdir -p $out/third_party
    ln -s ${pkgs.glslang.src} $out/third_party/glslang
    ln -s ${pkgs.spirv-tools.src} $out/third_party/spirv-tools
    ln -s ${pkgs.spirv-headers.src} $out/third_party/spirv-headers
  '';
in
{
  services.ollama = {
    enable = true;
    # the build tries to download shaderc, NixOS/nixpkgs#604822
    package = pkgs.ollama-vulkan.overrideAttrs (old: {
      nativeBuildInputs = old.nativeBuildInputs ++ [ pkgs.python3 ];
      cmakeFlags = (old.cmakeFlags or [ ]) ++ [ "-DGGML_VULKAN_SHADERC_SOURCE_DIR=${shadercSource}" ];
    });
    environmentVariables.OLLAMA_CONTEXT_LENGTH = "64000";
    loadModels = [ "huihui_ai/gemma-4-abliterated:12b" ];
  };
}
