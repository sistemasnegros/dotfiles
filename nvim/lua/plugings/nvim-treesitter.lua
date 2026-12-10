-- Tree-sitter con la API del core (Neovim 0.12+).
--
-- El core hace highlight, folds, inyecciones (bloques de código en markdown)
-- y selección incremental (an/in). Solo trae parsers y queries de c, lua,
-- markdown, markdown_inline, query, vim y vimdoc; el resto hay que instalarlo.
--
-- nvim-treesitter rama `main` se usa SOLO como instalador de parsers + queries
-- (:TSInstall, :TSUpdate, :TSUninstall). No tiene módulos: el highlight lo
-- arranca vim.treesitter.start() en el autocmd de abajo. La rama `master`
-- (API vieja con setup{ highlight = ... }) está congelada; no usarla.
--
-- Requisitos: tree-sitter-cli >= 0.26.1 (pacman, no npm), cc, tar y curl.

local specs = {}

if Plugin_status["nvim-treesitter/nvim-treesitter"] then
	-- Parsers que se instalan solos (no-op si ya están). Incluye los que trae
	-- el core para que parser y queries tengan la misma versión.
	local ensure_installed = {
		-- core
		"c",
		"lua",
		"markdown",
		"markdown_inline",
		"query",
		"vim",
		"vimdoc",
		-- web / ts
		"javascript",
		"typescript",
		"tsx",
		"jsdoc",
		"html",
		"css",
		-- backend
		"go",
		"gomod",
		"gosum",
		"java",
		"python",
		"rust",
		"cpp",
		"sql",
		-- datos / config
		"json",
		"yaml",
		"toml",
		"dockerfile",
		"http",
		"hurl",
		-- shell / git
		"bash",
		"diff",
		"regex",
		"git_config",
		"gitcommit",
		"gitignore",
	}

	table.insert(specs, {
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false, -- no soporta lazy-loading
		build = ":TSUpdate",
		config = function()
			require("nvim-treesitter").install(ensure_installed)

			-- Arranca tree-sitter en cualquier buffer cuyo lenguaje tenga parser.
			-- Sin parser se queda el syntax regex de Vim. Los folds ya usan
			-- vim.treesitter.foldexpr() de forma global (init.lua).
			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("core_treesitter_start", { clear = true }),
				callback = function(args)
					local lang = vim.treesitter.language.get_lang(args.match)
					if lang and vim.treesitter.language.add(lang) then
						pcall(vim.treesitter.start, args.buf, lang)
					end
				end,
			})
		end,
	})
end

if Plugin_status["nvim-treesitter/nvim-treesitter-context"] then
	-- Contexto fijo (función/clase actual) arriba de la ventana; usa el core.
	table.insert(specs, {
		"nvim-treesitter/nvim-treesitter-context",
		opts = {
			enable = true,
			multiwindow = false,
			max_lines = 3,
			min_window_height = 10,
			line_numbers = true,
			multiline_threshold = 10,
			trim_scope = "outer",
			mode = "cursor",
			separator = "-",
			zindex = 20,
			on_attach = nil,
		},
		config = function(_, opts)
			require("treesitter-context").setup(opts)
			vim.api.nvim_set_hl(0, "TreesitterContextBottom", { underline = true, sp = "Grey" })
			vim.api.nvim_set_hl(0, "TreesitterContextLineNumberBottom", { underline = true, sp = "Grey" })
			vim.keymap.set("n", "<leader>t", function()
				require("treesitter-context").go_to_context(vim.v.count1)
			end, { silent = true, desc = "Go to treesitter context" })
		end,
	})
end

return specs
