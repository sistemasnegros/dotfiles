if not Plugin_status["jellydn/hurl.nvim"] then
	return {}
end

return {
	"jellydn/hurl.nvim",
dependencies = {
		"MunifTanjim/nui.nvim",
		"nvim-lua/plenary.nvim",
	},
	ft = { "hurl", "http" },
	opts = {
		env_file = {
			".rest",
		},
		-- Show debugging info
		debug = false,
		-- Show notification on run
		show_notification = false,
		-- Show response in popup or split
		mode = "popup",
		popup_position = "0%",
		popup_size = {
			width = "100%",
			height = "99%",
		},

		-- Default formatter
		formatters = {
			json = { "jq" }, -- Make sure you have install jq in your system, e.g: brew install jq
			html = {
				"prettier", -- Make sure you have install prettier in your system, e.g: npm install -g prettier
				"--parser",
				"html",
			},
		},
	},
	keys = {
		-- Run API request
		{ "<leader>rR", "<cmd>HurlRunner<CR>", desc = "Run All requests 󱂛 " },
		{ "<leader>rr", "<cmd>HurlRunnerAt<CR>", desc = "Run current request 󱂛 " },

		-- { "<leader>rr", "<cmd>HurlRunnerToEntry<CR>", desc = "Run current request" },
		-- { "<leader>rr", "<cmd>HurlRunnerAt<CR>", desc = "Run Api request" },
		-- { "<leader>te", "<cmd>HurlRunnerToEntry<CR>", desc = "Run Api request to entry" },
		-- { "<leader>tm", "<cmd>HurlToggleMode<CR>",    desc = "Hurl Toggle Mode" },
		-- { "<leader>tv", "<cmd>HurlVerbose<CR>",       desc = "Run Api in verbose mode" },
		-- Run Hurl request in visual mode
		-- { "<leader>h",  ":HurlRunner<CR>",            desc = "Hurl Runner",             mode = "v" },
	},
}
