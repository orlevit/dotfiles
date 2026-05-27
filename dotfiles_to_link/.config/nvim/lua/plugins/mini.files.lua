return {
	"echasnovski/mini.nvim",
	version = "*",
	config = function()
		require("mini.files").setup({
      mappings = {
        go_in = 'L',       -- Make plain `L` just open without closing
        go_in_plus = 'l',  -- Make `l` open AND close explorer
      },
			windows = { preview = true, 
                  width_preview = 100 },
		  }
    )

    vim.keymap.set("n", "<leader>em", function() require("mini.files").open() end, { desc = "Open mini.files explorer" })

    vim.api.nvim_create_autocmd("User", {
      pattern = "MiniFilesBufferCreate",
      callback = function(args)
        vim.keymap.set("n", "<C-t>", function()
          local entry = MiniFiles.get_fs_entry()
          if entry == nil or entry.fs_type ~= "file" then return end
          vim.cmd("tabedit " .. vim.fn.fnameescape(entry.path))
          MiniFiles.close()
        end, { buffer = args.data.buf_id, desc = "Open in new tab" })
      end,
    })

	end,
}
