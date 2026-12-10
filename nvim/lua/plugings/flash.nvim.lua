if not Plugin_status["folke/flash.nvim"] then
	return {}
end
return {
	"folke/flash.nvim",
	event = "VeryLazy",
	opts = {
		-- Configuración para reducir coincidencias
		label = {
			-- Usa 2 caracteres para buscar (como leap.nvim)
			-- min_pattern_length = 2, -- Requiere mínimo 2 caracteres antes de mostrar labels
		},
		modes = {
			search = {
				enabled = true,
			},
			char = {
				enabled = true,
				-- Para f, t, F, T también puede requerir más caracteres
				multi_line = true,
			},
		},
	},
  -- stylua: ignore
  keys = {
     -- { "s", mode = { "n", "x", "o" }, function() require("flash").jump(
     --   { search = { forward = true, wrap = false, multi_window = false }}
     -- ) end, desc = "Flash Forward" },
     --
     --  { "S", mode = { "n", "x", "o" }, function() require("flash").jump(
     --    { search = { forward = false, wrap = false, multi_window = false }}
     --  ) end, desc = "Flash Backward" },

     { "gf", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash" },
     { "gF", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash Treesitter" },
     { "r", mode = "o", function() require("flash").remote() end, desc = "Remote Flash" },
    { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end , desc = "Treesitter Search" },


  },
}
