if not Plugin_status["nvim-telescope/telescope.nvim"] then
	return {}
end
return {
	"nvim-telescope/telescope.nvim",
	tag = "0.1.5",
	dependencies = { "nvim-lua/plenary.nvim" },
	keys = {
		{
			"<C-f>",
			function()
				require("telescope.builtin").current_buffer_fuzzy_find({
					case_mode = "case-sensitive", -- Ensure case sensitivity
					fuzzy = false, -- Disable fuzzy mode for exact search
				})
			end,
			desc = "Telescope current buffer fuzzy find (case-sensitive)",
		},
		-- { "<C-S-f>", "<cmd>Telescope live_grep<cr>", desc = "Telescope live grep 󰊢 " },
		{
			"<C-S-f>",
			function()
				require("telescope.builtin").live_grep({
					additional_args = function()
						return { "--fixed-strings" }
					end,
					prompt_title = "Live Grep (Literal Search) 󰊢 ",
				})
			end,
			desc = "Telescope live grep (literal) 󰊢 ",
		},

		{ "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Telescope find files 󰱼 " },
		{
			"<leader>fg",
			function()
				require("telescope.builtin").git_files({ show_untracked = true })
			end,
			desc = "Telescope git files 󰊢 ",
		},

		{ "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Telescope buffers 󰈚 " },
		{
			"<leader>fh",
			function()
				require("telescope.builtin").help_tags()
			end,
			desc = "Telescope help tags 󰈚 ",
		},
		{
			"<leader>fc",
			function()
				require("telescope.builtin").commands()
			end,
			desc = "Telescope commands 󰈚 ",
		},
		{
			"<leader>ft",
			function()
				require("telescope.builtin").tags()
			end,
			desc = "Telescope tags 󰈚 ",
		},
		{ "<leader>fa", "<cmd>Telescope find_files<cr>", desc = "Telescope find files 󰱼 " },
		{
			"<leader>ff",
			function()
				require("telescope.builtin").resume()
			end,
			desc = "Telescope resume 󰈚 ",
		},
		{
			"<leader>fs",
			function()
				require("telescope.builtin").lsp_document_symbols()
			end,
			desc = "Telescope lsp document symbols 󰈚 ",
		},
		{
			"<leader>fr",
			function()
				require("telescope.builtin").lsp_references()
			end,
			desc = "Telescope lsp references 󰈚 ",
		},
		{
			"<leader>fi",
			function()
				require("telescope.builtin").lsp_implementations()
			end,
			desc = "Telescope lsp implementations 󰈚 ",
		},
		{
			"<leader>fd",
			function()
				require("telescope.builtin").lsp_definitions()
			end,
			desc = "Telescope lsp definitions 󰈚 ",
		},
		{
			"<leader>fe",
			function()
				require("telescope.builtin").diagnostics()
			end,
			desc = "Telescope diagnostics 󰒡 ",
		},
	},
}
