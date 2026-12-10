if not Plugin_status["williamboman/mason.nvim"] then
	return {}
end

return {
	"williamboman/mason.nvim",
	dependencies = {
		"williamboman/mason-lspconfig.nvim",
	},
	config = function()
		require("mason").setup()
		-- require("mason-lspconfig").setup()
	end,
}
