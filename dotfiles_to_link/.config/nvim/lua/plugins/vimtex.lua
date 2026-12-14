return {
  "lervag/vimtex",
  version = "v2.18", -- master needs nvim 0.12.4; bump when nvim is upgraded
  ft = { "tex", "bib" },
  init = function()
    vim.g.vimtex_view_method = "zathura" -- PDF opens beside nvim, auto-reloads, SyncTeX both ways
    vim.g.vimtex_compiler_method = "latexmk" -- continuous build on save
    vim.g.vimtex_quickfix_mode = 0 -- don't yank focus to the error list on every warning
  end,
}
