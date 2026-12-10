if not Plugin_status["ggandor/leap.nvim"] then
	return {}
end
return {
	"ggandor/leap.nvim",
	event = "VeryLazy",
	config = function()
		-- map

		vim.keymap.set({ "n", "x" }, "s", function()
			require("leap").leap({ target_windows = { vim.api.nvim_get_current_win() } })
		end, { desc = "Leap forward" })

		vim.keymap.set({ "n", "x" }, "S", function()
			require("leap").leap({ target_windows = { vim.api.nvim_get_current_win() }, backward = true })
		end, { desc = "Leap backward" })
	end,
}
