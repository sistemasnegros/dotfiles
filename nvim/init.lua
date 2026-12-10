local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.loop.fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable", -- latest stable release
		lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)

-- Silenciar solo la deprecación de `client.is_stopped()` (llamada con punto).
-- nvim-lspconfig aún la usa en su timer de LspDetach; se quita cuando upstream
-- migre a `client:is_stopped()`. Cualquier otra deprecación sigue avisando.
do
	local orig_deprecate = vim.deprecate
	vim.deprecate = function(name, ...)
		if name == "client.is_stopped" then
			return
		end
		return orig_deprecate(name, ...)
	end
end

vim.g.mapleader = " " -- Make sure to set `mapleader` before lazy so your mappings are correct
vim.g.maplocalleader = "\\" -- Same for `maplocalleader`

vim.opt.termguicolors = true

vim.o.lazyredraw = true
vim.o.ttyfast = true

vim.opt.hlsearch = false
-- set incsearch
vim.opt.incsearch = true
vim.opt.smartcase = true

-- set noignorecase
-- vim.opt.ignorecase = true

vim.o.cursorline = true
vim.o.number = true
vim.o.hidden = true

-- disable file backup
vim.opt.backup = false -- No guardar archivos de respaldo
vim.opt.writebackup = false -- No guardar respaldos al escribir
vim.opt.swapfile = false -- Desactiva los archivos de intercambio

-- vim.opt.backup = false
-- vim.opt.writebackup = false

vim.o.expandtab = true
vim.o.softtabstop = 2
vim.o.shiftwidth = 2
vim.o.tabstop = 2

vim.o.autoindent = true

vim.o.autoread = true

-- foldeing
vim.wo.foldmethod = "expr"
vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.wo.foldlevel = 99
-- vim.opt.foldlevelstart = 1
-- vim.opt.foldnestmax = 4

function mapV2(mode, lhs, rhs, opts)
	opts = opts or {}
	opts.noremap = opts.noremap ~= false -- noremap true por defecto
	opts.silent = opts.silent ~= false -- silent true por defecto
	vim.keymap.set(mode, lhs, rhs, opts)
end

function map(mode, lhs, rhs, opts)
	local options = { noremap = true }
	if opts then
		options = vim.tbl_extend("force", options, opts)
	end
	vim.api.nvim_set_keymap(mode, lhs, rhs, options)
end

map("n", "<leader>ss", ":w!<CR>", { desc = " Save file" })
-- map("n", "<C-s>", ":w!<CR>", { desc = " Save file" })
-- map("i", "<C-s>", "<Esc>:w!<CR>i", { desc = " Save file" })

map("v", "<leader>y", '"+y', { desc = " Yank to clipboard" })
map("n", "<leader>y", '"+y', { desc = " Yank to clipboard" })

map("v", "<leader>d", '"+d', { desc = " Delete to clipboard" })
map("n", "<leader>d", '"+d', { desc = " Delete to clipboard" })

map("v", "<leader>p", '"+p', { desc = " Paste from clipboard" })
map("n", "<leader>p", '"+p', { desc = " Paste from clipboard" })

map("v", "<leader>P", 'O<Esc>"+p', { desc = " Paste above from clipboard" })
map("n", "<leader>P", 'O"+p', { desc = " Paste above from clipboard" })

-- map("n", "<leader>w", "ciw", { desc = " Change inner word" })
vim.keymap.set("n", "<leader>w", function()
	-- Guarda la palabra bajo el cursor
	local word = vim.fn.expand("<cword>")
	-- Establece la búsqueda para encontrar palabras completas
	vim.fn.setreg("/", "\\<" .. vim.fn.escape(word, "\\") .. "\\>")
	-- Activa la búsqueda para poder usar 'n' después
	vim.opt.hlsearch = true
	-- Simplemente ejecuta el comando ciw directamente sin entrar en modo inserción automáticamente
	-- Esto permite que el comando se registre correctamente para repetirlo con '.'
	return "ciw"
end, { desc = "Change word y navegar a siguientes", expr = true, noremap = true })

map("n", "<leader>e", "viw", { desc = " Select inner word" })

-- map("n", "<leader>a", "ggVG", { desc = " Select all" })
vim.keymap.set("n", "<leader>a", function()
	vim.cmd("normal! gg")
	vim.defer_fn(function()
		vim.cmd("normal! VG")
	end, 300)
end, { desc = " Select all" })

-- keep selection when indenting in visual mode
map("v", ">", ">gv", { desc = " Indent right" })
map("v", "<", "<gv", { desc = " Indent left" })

map("n", "<S-UP>", ":move-2<CR>", { desc = " Move line up" })
map("n", "<S-DOWN>", ":move+1<CR>", { desc = " Move line down" })

map("v", "<S-UP>", ":m '<-2<CR>gv=gv", { desc = " Move selection up" })
map("v", "<S-DOWN>", ":m '>+1<CR>gv=gv", { desc = " Move selection down" })

map("i", "<S-UP>", "<Esc>:m .-2<CR>==gi", { desc = " Move line up in insert mode" })
map("i", "<S-DOWN>", "<Esc>:m .+1<CR>==gi", { desc = " Move line down in insert mode" })

vim.keymap.set("n", "<leader>vv", function()
	local kitty = vim.fn.exepath("kitty")
	if kitty == "" then
		vim.notify("Kitty no está en PATH", vim.log.levels.WARN)
		return
	end
	vim.fn.jobstart({ kitty, "-d", vim.fn.stdpath("config"), vim.v.progpath }, { detach = true })
end, { desc = " Open Neovim config in Kitty" })

vim.keymap.set("n", "<leader>h", ":set hlsearch!<CR>")

vim.opt.updatetime = 300
vim.opt.signcolumn = "yes"

-- highlight text on yank
vim.api.nvim_create_autocmd("TextYankPost", {
	callback = function()
		vim.highlight.on_yank({ timeout = 200 })
	end,
})

vim.diagnostic.config({
	virtual_text = true, -- Deshabilita el texto virtual si no lo necesitas
	-- virtual_lines = { only_current_line = true },
	signs = true, -- Habilita las señales en la línea de signo
	update_in_insert = false, -- No actualizar diagnósticos en modo insert
	underline = true, -- Subrayar el texto diagnosticado
	severity_sort = true, -- Ordenar por severidad
	float = true,
})

vim.keymap.set("n", "<leader>xc", function()
	vim.diagnostic.open_float(nil, { focus = true })
end, { desc = "Ver diagnóstico completo" })

-- Configura los signos
local signs = { Error = " ", Warn = "󰈺 ", Hint = " ", Info = "󰩃 " }

for type, icon in pairs(signs) do
	local hl = "DiagnosticSign" .. type
	vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = "" })
end

-- comannd
-- Función para generar un UUID y colocarlo en el cursor
local function insert_uuid()
	local handle = io.popen("uuidgen")
	if not handle then
		print("Error al generar el UUID")
		return
	end
	local uuid = handle:read("*a"):gsub("%s+", "") -- Obtiene el UUID y elimina espacios extra
	handle:close()
	vim.api.nvim_put({ uuid }, "c", true, true)
end

-- Inicialización básica
require("lsp-manager").setup()

-- Crea el comando :Uuid para insertar un UUID en la posición del cursor
vim.api.nvim_create_user_command("Uuid", insert_uuid, { desc = "Generar UUID en el cursor" })

-- logic for load plugings

Plugin_status = {
	-- disabled plugins
	["dense-analysis/ale"] = false,
	["yetone/avante.nvim"] = false,
	["akinsho/bufferline.nvim"] = false,
	["jackMort/ChatGPT.nvim"] = false,
	["neoclide/coc.nvim"] = false,
	["Exafunction/codeium.vim"] = false,
	["github/copilot.vim"] = false,
	["easymotion/vim-easymotion"] = false,
	["ggandor/leap.nvim"] = false,
	["gregorias/toggle.nvim"] = false,
	["rcarriga/nvim-dap-ui"] = false,
	["nvim-telescope/telescope.nvim"] = false,

	["lukas-reineke/indent-blankline.nvim"] = false,
	["declancm/cinnamon.nvim"] = false,
	["nvimdev/dashboard-nvim"] = false,
	["rcarriga/nvim-notify"] = false,
	["tpope/vim-surround"] = false,

	-- active plugins
	["nvim-treesitter/nvim-treesitter"] = true, -- rama main: solo instalador de parsers/queries; highlight = core
	["nvim-treesitter/nvim-treesitter-context"] = true,
	["zbirenbaum/copilot.lua"] = vim.env.DOTFILES_NVIM_COPILOT == "1",
	["romgrk/barbar.nvim"] = true,
	["jellydn/hurl.nvim"] = true,
	["numToStr/Comment.nvim"] = false, -- roto en nvim 0.13: vim.treesitter.get_parser devuelve nil sin error y ft.calculate crashea en silencio
	["folke/ts-comments.nvim"] = true,
	["stevearc/conform.nvim"] = true,
	["sindrets/diffview.nvim"] = true,
	["tpope/vim-fugitive"] = true,
	["lewis6991/gitsigns.nvim"] = true,
	["nvim-lualine/lualine.nvim"] = true,
	["williamboman/mason.nvim"] = true,
	["windwp/nvim-autopairs"] = true,
	["hrsh7th/nvim-cmp"] = true,
	["mfussenegger/nvim-jdtls"] = true,
	["mfussenegger/nvim-lint"] = true,
	["neovim/nvim-lspconfig"] = true,
	["dcampos/nvim-snippy"] = true,
	["stevearc/oil.nvim"] = true,
	["folke/persistence.nvim"] = true,
	["MeanderingProgrammer/render-markdown.nvim"] = true,
	["projekt0n/github-nvim-theme"] = true,
	["folke/trouble.nvim"] = true,
	["ThePrimeagen/vim-be-good"] = true,
	["itchyny/vim-cursorword"] = true,
	["mg979/vim-visual-multi"] = true,
	["kdheepak/lazygit.nvim"] = true,
	["folke/todo-comments.nvim"] = true,
	["folke/which-key.nvim"] = true,
	["folke/neoconf.nvim"] = true,
	["folke/lazydev.nvim"] = true,
	["b0o/SchemaStore.nvim"] = true,
	["gorkunov/smartpairs.vim"] = false,
	["folke/snacks.nvim"] = true,
	["markdown-preview.nvim"] = true,
	["folke/flash.nvim"] = true,
	["CopilotC-Nvim/CopilotChat.nvim"] = vim.env.DOTFILES_NVIM_COPILOT == "1"
		and vim.env.DOTFILES_NVIM_COPILOT_CHAT == "1",
	["nvim-mini/mini.surround"] = true,
	["nickjvandyke/opencode.nvim"] = vim.env.DOTFILES_NVIM_OPENCODE == "1",
}

require("lazy").setup("plugings")

-- Treesitter incremental selection (Neovim 0.12+)
vim.keymap.set('n', '<Tab>', ':normal van<CR>', { desc = "Expand selection to parent node" })
vim.keymap.set('v', '<Tab>', function()
	vim.api.nvim_feedkeys('an', 'v', false)
end, { desc = "Expand selection to parent node" })
vim.keymap.set('n', '<S-Tab>', ':normal vin<CR>', { desc = "Reduce selection to child node" })
vim.keymap.set('v', '<S-Tab>', function()
	vim.api.nvim_feedkeys('in', 'v', false)
end, { desc = "Reduce selection to child node" })
