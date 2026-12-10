if not Plugin_status["easymotion/vim-easymotion"] then
	return {}
end

return {
	"easymotion/vim-easymotion",
	config = function()
		vim.g.EasyMotion_do_mapping = 0 -- Disable default mappings
		vim.g.EasyMotion_smartcase = 1 -- Enable smart case sensitivity
		vim.g.EasyMotion_use_mappings = 0 -- Enable user-defined mappings
		map("n", "S", "<Plug>(easymotion-s2)", { desc = "EasyMotion Over Window" })
		map("n", "s", "<Plug>(easymotion-s)", { desc = "EasyMotion Over Word" })
		map("n", "<leader>s", "<Plug>(easymotion-w)", { desc = "EasyMotion Words" })
	end,
}
