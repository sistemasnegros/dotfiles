if not Plugin_status["windwp/nvim-autopairs"] then
	return {}
end
return {
	"windwp/nvim-autopairs",
	event = "InsertEnter",
	enabled = true,
	config = function(_, opts)
		require("nvim-autopairs").setup(opts)
		local cmp_autopairs = require("nvim-autopairs.completion.cmp")
		local cmp = require("cmp")
		cmp.event:on("confirm_done", cmp_autopairs.on_confirm_done())
	end,
	-- use opts = {} for passing setup options
	-- this is equalent to setup({}) function
}
