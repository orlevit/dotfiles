return {
	"nvim-tree/nvim-tree.lua",
	dependencies = "nvim-tree/nvim-web-devicons",
	config = function()
		local nvimtree = require("nvim-tree")

		-- recommended settings from nvim-tree documentation
		vim.g.loaded_netrw = 1
		vim.g.loaded_netrwPlugin = 1

		local copy_source = nil

		local function split_name(path, is_dir)
			local name = vim.fn.fnamemodify(path, ":t")
			if is_dir then
				return name, ""
			end
			local ext = name:match("(%.[^.]+)$") or ""
			local stem = ext == "" and name or name:sub(1, -#ext - 1)
			return stem, ext
		end

		local function exists(p)
			return vim.loop.fs_stat(p) ~= nil
		end

		local function unique_path(dir, stem, ext)
			local candidate = dir .. "/" .. stem .. ext
			if not exists(candidate) then
				return candidate
			end
			candidate = dir .. "/" .. stem .. " copy" .. ext
			local n = 2
			while exists(candidate) do
				candidate = dir .. "/" .. stem .. " copy " .. n .. ext
				n = n + 1
			end
			return candidate
		end

		local function mark_copy()
			local node = require("nvim-tree.api").tree.get_node_under_cursor()
			if not node or node.name == ".." then
				return
			end
			copy_source = node.absolute_path
			vim.notify("Copied: " .. node.name)
		end

		local function paste_with_increment()
			if not copy_source then
				vim.notify("Nothing to paste", vim.log.levels.WARN)
				return
			end
			if not exists(copy_source) then
				vim.notify("Source no longer exists: " .. copy_source, vim.log.levels.ERROR)
				copy_source = nil
				return
			end
			local api = require("nvim-tree.api")
			local node = api.tree.get_node_under_cursor()
			local dest_dir
			if not node or node.name == ".." then
				dest_dir = vim.fn.getcwd()
			elseif node.type == "directory" then
				dest_dir = node.absolute_path
			else
				dest_dir = vim.fn.fnamemodify(node.absolute_path, ":h")
			end

			local is_dir = vim.fn.isdirectory(copy_source) == 1
			local stem, ext = split_name(copy_source, is_dir)
			local target = unique_path(dest_dir, stem, ext)

			local ok
			if is_dir then
				ok = vim.fn.system({ "cp", "-r", copy_source, target })
				ok = vim.v.shell_error == 0
			else
				ok = vim.loop.fs_copyfile(copy_source, target)
			end
			if ok then
				api.tree.reload()
				vim.notify("Pasted: " .. vim.fn.fnamemodify(target, ":t"))
			else
				vim.notify("Paste failed", vim.log.levels.ERROR)
			end
		end

		nvimtree.setup({
			on_attach = function(bufnr)
				local api = require("nvim-tree.api")
				api.config.mappings.default_on_attach(bufnr)
				local opts = function(desc)
					return { desc = "nvim-tree: " .. desc, buffer = bufnr, noremap = true, silent = true, nowait = true }
				end
				vim.keymap.set("n", "c", mark_copy, opts("Copy (auto-increment on paste)"))
				vim.keymap.set("n", "p", paste_with_increment, opts("Paste (auto-increment)"))
			end,
			view = {
				width = 35,
				relativenumber = true,
			},
    -- Top-level modified settings (not under renderer)
    modified = {
      enable = true,             -- Enable the feature
      show_on_dirs = true,       -- Show indicator on directories
      show_on_open_dirs = true,  -- Show on open directories
    },

    renderer = {
      icons = {
        show = {
          modified = true,  -- Ensure the icon actually shows
        },
      },
      -- (Other renderer config you might already have)
    },
			-- disable window_picker for
			-- explorer to work well with
			-- window splits
			actions = {
				open_file = {
					window_picker = {
						enable = false,
					},
				},
			},
			filters = {
				custom = {
					".DS_Store",
					"__pycache__",
					"*.pyc",
					".git",
					"node_modules",
					".pytest_cache",
				},
			},
			git = {
				ignore = false,
			},
		})

		-- set keymaps
		local keymap = vim.keymap -- for conciseness

		keymap.set("n", "<leader>ee", "<cmd>NvimTreeToggle<CR>", { desc = "Toggle file explorer" })
		keymap.set(
			"n",
			"<leader>ef",
			"<cmd>NvimTreeFindFileToggle<CR>",
			{ desc = "Toggle file explorer on current file" }
		)
		keymap.set("n", "<leader>ec", "<cmd>NvimTreeCollapse<CR>", { desc = "Collapse file explorer" })
		keymap.set("n", "<leader>er", "<cmd>NvimTreeRefresh<CR>", { desc = "Refresh file explorer" })
	end,
}
