if not Plugin_status["romgrk/barbar.nvim"] then
	return {}
end

return {
	"romgrk/barbar.nvim",
	dependencies = {
		"lewis6991/gitsigns.nvim", -- OPTIONAL: for git status
		"nvim-tree/nvim-web-devicons", -- OPTIONAL: for file icons
	},
	init = function()
		vim.g.barbar_auto_setup = false
	end,
	opts = {
		-- lazy.nvim will automatically call setup for you. put your options here, anything missing will use the default:
		-- animation = true,
		-- insert_at_start = true,
		-- …etc.
		icons = {
			diagnostics = {
				[vim.diagnostic.severity.ERROR] = { enabled = true, icon = "" },
				[vim.diagnostic.severity.WARN] = { enabled = false },
				[vim.diagnostic.severity.INFO] = { enabled = false },
				[vim.diagnostic.severity.HINT] = { enabled = false },
			},
			visible = { modified = { buffer_number = false } },
			gitsigns = {
				added = { enabled = true, icon = "+" },
				changed = { enabled = true, icon = "~" },
				deleted = { enabled = true, icon = "-" },
			},

			-- Configure the icons on the bufferline when modified or pinned.
			-- Supports all the base icon options.
			modified = { button = "●" },
			pinned = { button = "", filename = true },
		},
	},
	branch = "master", -- use master branch for neovim 0.13 compatibility
	config = function(_, opts)
		require("barbar").setup(opts)
		local options = { noremap = true, silent = true }

		-- Move to previous/next
		map("n", "<C-Left>", "<Cmd>BufferPrevious<CR>", options)
		map("n", "<C-Right>", "<Cmd>BufferNext<CR>", options)
		-- close buffer
		map("n", "<C-q>", "<Cmd>BufferClose<CR>", options)
		-- map('n', '<leader>q', ': bd <cr>', options)

		vim.g.bufferline = {
			auto_hide = true, -- Opcional: para ocultar automáticamente cuando hay un solo buffer
			icons = "both", -- Mostrar íconos y nombres
			icon_separator_active = "▎", -- Separador de tabs activas
			icon_separator_inactive = "▎", -- Separador de tabs inactivas
		}

		-- Set up bufferline with custom highlights
		vim.cmd([[
      highlight! link BufferCurrentMod BufferCurrent
      highlight! link BufferVisibleMod BufferVisible
      highlight! link BufferInactiveMod BufferInactive
      highlight! link BufferAlternateMod BufferAlternate
    ]])
	end,
}
