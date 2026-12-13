{ pkgs, ... }:
let
  version = "0-unstable-7a3393d";
  src = pkgs.fetchFromGitHub {
    owner = "dq1Mango";
    repo = "avante.nvim";
    rev = "7a3393d0a839611be1f958d957130ad9a0efa53a";
    hash = "sha256-DMCc2wqUTxX0gQRnyvfALKg/z8UBkIP0lASKOfjs3ZQ=";
  };
  avante-nvim-lib = pkgs.vimPlugins.avante-nvim.avante-nvim-lib.overrideAttrs {
    inherit version src;
    cargoDeps = pkgs.rustPlatform.fetchCargoVendor {
      inherit src;
      name = "avante-nvim-lib-${version}";
      hash = "sha256-pTWCT2s820mjnfTscFnoSKC37RE7DAPKxP71QuM+JXQ=";
    };
  };
  ext = pkgs.stdenv.hostPlatform.extensions.sharedLibrary;
in
{
  plugins.avante = {
    enable = false;
    package = pkgs.vimPlugins.avante-nvim.overrideAttrs {
      inherit version src;
      name = "vimplugin-avante.nvim-${version}";
      postInstall = ''
        mkdir -p $out/lua
        cp ${avante-nvim-lib}/lib/libavante_repo_map${ext} $out/lua/avante_repo_map${ext}
        cp ${avante-nvim-lib}/lib/libavante_templates${ext} $out/lua/avante_templates${ext}
        cp ${avante-nvim-lib}/lib/libavante_tokenizers${ext} $out/lua/avante_tokenizers${ext}
        cp ${avante-nvim-lib}/lib/libavante_html2md${ext} $out/lua/avante_html2md${ext}
      '';
    };
    settings = {
      provider = "claude";
      providers = {
        claude = {
          auth_type = "max";
        };
      };
    };
  };
}
