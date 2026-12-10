if not Plugin_status["folke/persistence.nvim"] then
	return {}
end
return {
	"folke/persistence.nvim",
	-- event = "BufReadPre", -- this will only start session saving when an actual file was opened
	module = "persistence",
	config = function()
		require("persistence").setup({
			dir = vim.fn.stdpath("state") .. "/sessions/",
			options = { "buffers", "curdir", "tabpages", "winsize", "globals" },
			-- pre_save = nil,     -- a function to call before saving the session
			save_empty = false, -- don't save if there are no open file buffers
			pre_save = function()
				vim.api.nvim_exec_autocmds("User", { pattern = "SessionSavePre" })
			end,
		})
		-- restore the session for the current directory
		vim.api.nvim_set_keymap("n", "<leader>l", [[<cmd>lua require("persistence").load()<cr>]], {})
		-- restore the last session
		-- vim.api.nvim_set_keymap("n", "<leader>ql", [[<cmd>lua require("persistence").load({ last = true })<cr>]], {})

		-- stop Persistence => session won't be saved on exit
		-- vim.api.nvim_set_keymap("n", "<leader>qd", [[<cmd>lua require("persistence").stop()<cr>]], {})

		-- load the session automatically
		-- require("persistence").load()

		-- lvim.builtin.which_key.mappings["S"] = {
		--   name = "Session",
		--   c = { "<cmd>lua require('persistence').load()<cr>", "Restore last session for current dir" },
		--   l = { "<cmd>lua require('persistence').load({ last = true })<cr>", "Restore last session" },
		--   Q = { "<cmd>lua require('persistence').stop()<cr>", "Quit without saving session" },
		-- }
	end,
}
