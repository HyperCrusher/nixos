{ pkgs, inputs, ... }:

{
  nixpkgs.overlays = [ inputs.emacs-overlay.overlays.default ];

  environment.systemPackages = with pkgs; [
    (emacsWithPackagesFromUsePackage {
      package = inputs.emacs-overlay.packages.${stdenv.hostPlatform.system}.emacs-igc-pgtk;
      config = "";
      defaultInitFile = false;
      alwaysEnsure = true;
      extraEmacsPackages = epkgs: [
        epkgs.vterm
        epkgs.jinx
        (epkgs.treesit-grammars.with-grammars (g: [
          g.tree-sitter-bash
          g.tree-sitter-c
          g.tree-sitter-c-sharp
          g.tree-sitter-cmake
          g.tree-sitter-cpp
          g.tree-sitter-css
          g.tree-sitter-dockerfile
          g.tree-sitter-glsl
          g.tree-sitter-go
          g.tree-sitter-gomod
          g.tree-sitter-haskell
          g.tree-sitter-html
          g.tree-sitter-hyprlang
          g.tree-sitter-javascript
          g.tree-sitter-json
          g.tree-sitter-kotlin
          g.tree-sitter-lua
          g.tree-sitter-make
          g.tree-sitter-markdown
          g.tree-sitter-markdown-inline
          g.tree-sitter-nix
          g.tree-sitter-odin
          g.tree-sitter-python
          g.tree-sitter-rust
          g.tree-sitter-scss
          g.tree-sitter-slint
          g.tree-sitter-svelte
          g.tree-sitter-toml
          g.tree-sitter-tsx
          g.tree-sitter-typescript
          g.tree-sitter-wgsl
          g.tree-sitter-yaml
          g.tree-sitter-yuck
          g.tree-sitter-zig
        ]))
      ];
    })
    nixd
    nixfmt
    shfmt
    hunspellDicts.en_US
  ];

  environment.sessionVariables.DICPATH = "/run/current-system/sw/share/hunspell";
}
