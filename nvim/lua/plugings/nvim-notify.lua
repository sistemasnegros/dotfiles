if not Plugin_status["rcarriga/nvim-notify"] then
	return {}
end
return {
	"rcarriga/nvim-notify",
	config = function()
		require("notify").setup({})
		vim.notify = require("notify")
	end,
}
