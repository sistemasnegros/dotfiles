if not Plugin_status["nvim-lualine/lualine.nvim"] then
	return {}
end

return {
	"nvim-lualine/lualine.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	opts = {
		options = {
			icons_enabled = true,
			theme = "auto",
		},
		sections = {
			lualine_a = { "mode" },
			lualine_b = { "filename" },
			-- lualine_c = { "g:coc_status" },
			lualine_c = {
				function()
					-- Solo clientes atachados al buffer actual (no todos los de la sesión)
					local clients = vim.lsp.get_clients({ bufnr = 0 })
					if next(clients) == nil then
						return " LSP:off"
					end
					-- Deduplicar por nombre (varios clientes pueden compartir nombre)
					local seen = {}
					local names = {}
					for _, client in ipairs(clients) do
						if not seen[client.name] then
							seen[client.name] = true
							table.insert(names, client.name)
						end
					end
					table.sort(names)
					return " " .. table.concat(names, " ")
				end,
				-- icon = " LSP:",
				-- color = { fg = "#ffffff", gui = "bold" },
			},
			lualine_x = { "branch", "diff", "diagnostics" },
			lualine_y = { "encoding", "fileformat", "filetype" },
			lualine_z = { "location" },
		},
	},
	config = function(_, opts)
		require("lualine").setup(opts)

		-- Auto-refresh lualine cuando cambie el estado de LSP
		local group = vim.api.nvim_create_augroup("LualineLSPRefresh", { clear = true })

		vim.api.nvim_create_autocmd({ "LspAttach", "LspDetach" }, {
			group = group,
			callback = function()
				-- Pequeño delay para asegurar que el estado se haya actualizado
				vim.defer_fn(function()
					require("lualine").refresh()
				end, 100)
			end,
		})

		-- También refresh cuando cambies de buffer
		vim.api.nvim_create_autocmd("BufEnter", {
			group = group,
			callback = function()
				vim.defer_fn(function()
					require("lualine").refresh()
				end, 50)
			end,
		})
	end,
}
