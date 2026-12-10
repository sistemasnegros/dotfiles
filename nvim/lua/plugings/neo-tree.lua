if not Plugin_status["nvim-neo-tree/neo-tree.nvim"] then
	return {}
end

return {
	"nvim-neo-tree/neo-tree.nvim",
	branch = "v3.x",
	lazy = false,
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-tree/nvim-web-devicons", -- not strictly required, but recommended
		"MunifTanjim/nui.nvim",
	},
	keys = {
		{ "<C-B>", "<cmd>Neotree toggle<cr>", desc = "NeoTree" },
	},
	opts = {
		enable_diagnostics = true,

		window = {
			mappings = {
				["a"] = {
					"add",
					config = {
						show_path = "relative", -- "none", "relative", "absolute"
					},
				},
				["m"] = {
					"move",
					config = {
						show_path = "relative", -- "none", "relative", "absolute"
					},
				},
				["c"] = {
					"copy",
					config = {
						show_path = "relative", -- "none", "relative", "absolute"
					},
				},
			},
		},
	},

	config = function(_, opts)
		require("neo-tree").setup(opts)
	end,
}
