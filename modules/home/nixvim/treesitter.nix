{ pkgs, ... }:
let
  treesitter-tql-grammar = pkgs.tree-sitter.buildGrammar {
    language = "tql";
    version = "0.5.rc1";
    location = "packages/tree-sitter-tql";
    src = pkgs.fetchFromGitHub {
      owner = "tonyd33";
      repo = "tql";
      rev = "49677c9f000aefc0e25a49768b4982115b365807";
      hash = "sha256-GlY9wGbNYBqmOzeCVVxv29TYNlkp3mWV8Hj8IAAme1A=";
    };
    meta.homepage = "https://github.com/tonyd33/tql";
  };
  adtb-grammar = pkgs.tree-sitter.buildGrammar {
    language = "adtb";
    version = "0.1.rc1";
    location = "tools/tree-sitter-adtb";
    src = pkgs.fetchFromGitHub {
      owner = "tonyd33";
      repo = "adtb";
      rev = "8fbfd8a1ee572b7c2e9dd1a6a571caee780fc4ad";
      hash = "sha256-6vgelhnUdNbepzNPl+OXQOeR0/nVnE19xk23UmtJdCE=";
    };
    meta.homepage = "https://github.com/tonyd33/adtb";
  };
in
{
  plugins.treesitter = {
    enable = true;
    folding.enable = true;
    settings.auto_install = true;
    settings.highlight.enable = true;
    grammarPackages = pkgs.vimPlugins.nvim-treesitter.passthru.allGrammars ++ [
      treesitter-tql-grammar
      adtb-grammar
    ];
  };
  plugins.treesitter-textobjects = {
    enable = true;
    settings = {
      select = {
        enable = true;
        keymaps = {
          "if" = "@function.inner";
          "af" = "@function.outer";
          "ic" = "@class.inner";
          "ac" = "@class.outer";
        };
      };
      move = {
        enable = true;
      };
      swap.enable = true;
    };
  };
  plugins.treesitter-context = {
    enable = false;
    settings = {
      multiline_threshold = 1;
      max_lines = 3;
    };
  };
}
