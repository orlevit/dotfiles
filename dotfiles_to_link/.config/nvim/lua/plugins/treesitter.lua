return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "master",
    build = ":TSUpdate",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = { "nvim-treesitter/nvim-treesitter-textobjects", "windwp/nvim-ts-autotag" },
    config = function()
      local config = require("nvim-treesitter.configs")
      config.setup({
        auto_install = true,
        ignore_install = { "latex" }, -- needs tree-sitter CLI to build; vimtex has its own tex syntax
        highlight = { enable = true },
        indent = { enable = true },
        autotag = { enable = true }, -- enable autotagging (w/ nvim-ts-autotag plugin)
        ensure_installed = {
          "python",
          "lua",
          "html",
          "yaml",
          "dockerfile",
          "vim",
          "markdown",
          "json",
          "bash",
          "gitignore",
          "markdown",
          "markdown_inline",
        },
        incremental_selection = {
          enable = true,
          keymaps = {
            init_selection = "<leader>s",
            node_incremental = "<leader>s",
            scope_incremental = false,
            node_decremental = "<leader>S",
          },
        },
      })
    end,
  },
}
