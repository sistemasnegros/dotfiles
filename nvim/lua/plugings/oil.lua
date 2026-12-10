if not Plugin_status["stevearc/oil.nvim"] then
	return {}
end
return {
	"stevearc/oil.nvim",

	dependencies = { "nvim-tree/nvim-web-devicons" },
	config = function()
		require("oil").setup({
			view_options = {
				-- Mostrar archivos ocultos por defecto (los que empiezan con punto)
				show_hidden = true,
				-- Mostrar archivos ignorados por sistemas de control de versiones
				is_hidden_file = function(name, bufnr)
					return vim.startswith(name, ".")
				end,
				-- Puedes personalizar qué archivos consideras "ocultos"
				is_always_hidden = function(name, bufnr)
					-- Ejemplo: ocultar node_modules
					return name == "node_modules"
				end,
			},

			keymaps = {
				["g?"] = "actions.show_help",
				["<CR>"] = "actions.select",
				["<C-v>"] = {
					"actions.select",
					opts = { vertical = true },
					desc = "Open the entry in a vertical split",
				},
				["<C-h>"] = {
					"actions.select",
					opts = { horizontal = true },
					desc = "Open the entry in a horizontal split",
				},
				["<C-q>"] = { "actions.select", opts = { tab = true }, desc = "Open the entry in new tab" },
				["<C-p>"] = {
					"actions.preview",
					opts = { vertical = true },
					desc = "Preview the entry",
				},
				["<C-c>"] = "actions.close",
				["<C-l>"] = "actions.refresh",
				["-"] = "actions.parent",
				["_"] = "actions.open_cwd",
				-- ["`"] = "actions.cd",
				-- ["~"] = { "actions.cd", opts = { scope = "tab" }, desc = ":tcd to the current oil directory" },
				-- ["gs"] = "actions.change_sort",
				-- ["gx"] = "actions.open_external",
				-- ["H"] = "actions.toggle_hidden",
				["g."] = "actions.toggle_hidden",
				["g\\"] = "actions.toggle_trash",
			},
			delete_to_trash = false,
			skip_confirm_for_simple_edit = true,
		})
		vim.keymap.set("n", "-", "<CMD>Oil<CR>", { desc = "Open parent directory" })
		-- open root folders
		-- vim.keymap.set("n", "_", "<CMD>Oil `=expand('$PWD')` <CR>", { desc = "Open current directory" })

		vim.keymap.set("n", "_", function()
			local root = vim.fn.getcwd()
			vim.cmd("Oil " .. root)
		end, { desc = "Open current directory" })
		-- previwe actions.preview
	end,
}
