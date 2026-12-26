{
  flake.nixvimModules.default = {
    clipboard.providers.wl-copy.enable = true;

    autoCmd = [
      {
        desc = "Highlight on yank";
        event = "TextYankPost";
        callback.__raw =
          # lua
          ''
            function() vim.highlight.on_yank({ higroup="IncSearch", timeout=250 }) end
          '';
      }
    ];

    globals = {
      mapleader = " ";
    };

    opts = {
      number = true;
      relativenumber = true;
      shiftwidth = 4;
      smartindent = true;
      cursorline = true;
      scrolloff = 8;
      title = true;
      spell = true;
      conceallevel = 2; # Enable syn-cchar replacements (for Obsidian)
    };
  };
}
