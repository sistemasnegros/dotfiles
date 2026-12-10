if not Plugin_status["Exafunction/codeium.vim"] then
	return {}
end

return {
	"Exafunction/codeium.vim",
	event = "BufEnter",
	config = function()
		vim.g.codeium_disable_bindings = 1

		vim.keymap.set("i", "<Tab>", function()
			return vim.fn["codeium#Accept"]()
		end, { expr = true, silent = true })

		vim.keymap.set("i", "<S-Tab>", function()
			return vim.fn["codeium#Complete()"]()
		end, { expr = true, silent = true })

		vim.keymap.set("i", "<c-i>", function()
			return vim.fn["codeium#CycleCompletions"](1)
		end, { expr = true, silent = true })
		vim.keymap.set("i", "<c-I>", function()
			return vim.fn["codeium#CycleCompletions"](-1)
		end, { expr = true, silent = true })

		vim.keymap.set("i", "<c-x>", function()
			return vim.fn["codeium#Clear"]()
		end, { expr = true, silent = true })

		vim.keymap.set("i", "<c-q>", function()
			return vim.fn["codeium#Chat"]()
		end, { expr = true, silent = true })
	end,
}
