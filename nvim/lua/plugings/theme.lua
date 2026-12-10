-- if not Plugin_status["projekt0n/github-nvim-theme"] then
-- 	return {}
-- end
return {
	{
		"EdenEast/nightfox.nvim",
		enabled = false,
		lazy = false, -- make sure we load this during startup if it is your main colorscheme
		priority = 1000, -- make sure to load this before all the other start plugins
		config = function()
			require("nightfox").setup({
				options = {
					transparent = false,
					styles = {
						comments = "italic",
						keywords = "bold",
						types = "italic,bold",
					},
				},
			})
			-- load the colorscheme here
			vim.cmd([[colorscheme carbonfox]])
		end,
	},
	{
		"projekt0n/github-nvim-theme",
		name = "github-theme",
		enabled = true,
		lazy = false, -- make sure we load this during startup if it is your main colorscheme
		priority = 1000, -- make sure to load this before all the other start plugins
		config = function()
			require("github-theme").setup({
				options = {
					styles = {
						comments = "italic",
						keywords = "bold",
						types = "italic,bold",
					},
				},
			})

			-- vim.cmd("colorscheme github_dark")
			-- vim.cmd("colorscheme github_dark_tritanopia")
			vim.cmd("colorscheme github_dark_dimmed")
		end,
	},
	{
		"shaunsingh/nord.nvim",
		enabled = false,
		lazy = false,
		priority = 1000,
		config = function()
			vim.cmd([[colorscheme nord]])
		end,
	},
	{
		"catppuccin/nvim",
		enabled = false,
		name = "catppuccin",
		priority = 1000,
		config = function()
			require("catppuccin").setup({
				-- flavour = "auto", -- latte, frappe, macchiato, mocha
				flavour = "macchiato", -- latte, frappe, macchiato, mocha
				-- transparent_background = true, -- disables setting the background color.
				styles = { -- Handles the styles of general hi groups (see `:h highlight-args`):
					comments = { "italic", "bold" }, -- Change the style of comments
					-- conditionals = { "italic" },
					-- loops = {},
					functions = { "bold" },
					keywords = { "bold" },
					strings = { "italic", "bold" },
					variables = {},
					-- numbers = { "italic" },
					-- booleans = { "italic" },
					-- properties = { "italic" },
					types = { "italic", "bold" },
					operators = { "bold" },
					-- miscs = {}, -- Uncomment to turn off hard-coded styles
				},
				default_integrations = true,
				integrations = {
					cmp = true,
					gitsigns = true,
					nvimtree = true,
					treesitter = true,
					notify = false,
					barbar = true,
					diffview = true,
					indent_blankline = {
						enabled = true,
						scope_color = "", -- catppuccin color (eg. `lavender`) Default: text
						colored_indent_levels = false,
					},
					lsp_trouble = true,
					which_key = true,
					-- For more plugins integrations please scroll down (https://github.com/catppuccin/nvim#integrations)
				},
			})

			vim.cmd([[colorscheme catppuccin]])
		end,
	},
	{
		"scottmckendry/cyberdream.nvim",
		enabled = false,
		lazy = false,
		priority = 1000,
		config = function()
			require("cyberdream").setup({
				transparent = false,
				italic_comments = true,
				hide_fillchars = false,
				terminal_colors = true,
				cache = false, -- generate cache with :CyberdreamBuildCache and clear with :CyberdreamClearCache
				theme = {
					variant = "default", -- use "light" for the light variant. Also accepts "auto" to set dark or light colors based on the current value of `vim.o.background`
					highlights = {
						Comment = { fg = "#696969", bg = "NONE", italic = true },
					},
				},

				-- Disable or enable colorscheme extensions
				extensions = {
					telescope = true,
					notify = true,
				},
			})

			vim.cmd([[colorscheme cyberdream]])
		end,
	},
	{
		"tiagovla/tokyodark.nvim",
		enabled = false,
		opts = {
			-- custom options here
			transparent_background = false, -- set background to transparent
			-- gamma = 1.00, -- adjust the brightness of the theme
			gamma = 1.3, -- adjust the brightness of the theme
			styles = {
				comments = { italic = true }, -- style for comments
				keywords = { italic = true }, -- style for keywords
				identifiers = { italic = true }, -- style for identifiers
				functions = {}, -- style for functions
				variables = {}, -- style for variables
			},
			custom_highlights = {} or function(highlights, palette)
				return {}
			end, -- extend highlights
			custom_palette = {} or function(palette)
				return {}
			end, -- extend palette
			terminal_colors = true, -- enable terminal colors
		},
		config = function(_, opts)
			require("tokyodark").setup(opts) -- calling setup is optional
			vim.cmd([[colorscheme tokyodark]])
		end,
	},
	{
		"nyoom-engineering/oxocarbon.nvim",
		enabled = false,
		config = function()
			vim.opt.background = "dark" -- set this to dark or light
			vim.cmd("colorscheme oxocarbon")
			-- vim.api.nvim_set_hl(0, "DiagnosticVirtualTextHint", { fg = "#7f849c", bg = "#23272e", italic = true }) -- Hint: subtle blue-gray
			-- vim.api.nvim_set_hl(0, "DiagnosticVirtualTextInfo", { fg = "#8aadf4", bg = "#23272e", italic = true }) -- Info: brighter blue
			-- vim.api.nvim_set_hl(0, "DiagnosticVirtualTextWarn", { fg = "#f5a97f", bg = "#23272e", italic = true }) -- Warn: orange
			-- vim.api.nvim_set_hl(0, "DiagnosticVirtualTextError", { fg = "#ed8796", bg = "#23272e", italic = true }) -- Error: red
		end,
	},
}
