if not Plugin_status["itchyny/vim-cursorword"] then
	return {}
end
return {
	"itchyny/vim-cursorword",
	event = { "BufEnter", "BufNewFile" },
	config = function()
		vim.api.nvim_command("augroup user_plugin_cursorword")
		vim.api.nvim_command("autocmd!")
		vim.api.nvim_command("autocmd FileType NvimTree,lspsagafinder,dashboard,vista let b:cursorword = 0")
		vim.api.nvim_command("autocmd WinEnter * if &diff || &pvw | let b:cursorword = 0 | endif")
		vim.api.nvim_command("autocmd InsertEnter * let b:cursorword = 0")
		vim.api.nvim_command("autocmd InsertLeave * let b:cursorword = 1")
		vim.api.nvim_command("augroup END")
		vim.api.nvim_set_hl(0, "CursorWord", { bg = "#3c3836", underline = true })
		vim.api.nvim_set_hl(0, "CursorWord0", { bg = "#3c3836", underline = true })
	end,
}
