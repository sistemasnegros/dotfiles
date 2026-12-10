-- Evita que Copilot se adjunte a archivos con secretos: si no se adjunta,
-- el contenido del buffer nunca se envía al servidor de Copilot.
--
-- copilot.lua solo respeta el PRIMER require("copilot").setup() y hay dos
-- (plugings/copilot.lua y plugings/nvim-cmp.lua), así que ambos deben pasar
-- estas opciones.

local M = {}

-- Patrones Lua sobre el nombre del archivo (basename).
local blocked_names = {
	"^%.env$", -- .env
	"^%.env%..+", -- .env.local, .env.production, ...
}

local function is_blocked(bufname)
	local name = vim.fs.basename(bufname or "")
	for _, pattern in ipairs(blocked_names) do
		if name:match(pattern) then
			return true
		end
	end
	return false
end

---@param buf_id integer
---@param bufname string
---@return boolean
function M.should_attach(buf_id, bufname)
	if is_blocked(bufname) then
		return false
	end
	-- Mismo criterio que el default de copilot.lua.
	return vim.bo[buf_id].buflisted and vim.bo[buf_id].buftype == ""
end

--- Opciones de setup con el filtro de privacidad aplicado.
---@param opts table|nil
---@return table
function M.opts(opts)
	return vim.tbl_deep_extend("force", opts or {}, {
		should_attach = M.should_attach,
		-- Refuerzo: Neovim detecta .env y .env.* con filetype "env".
		filetypes = { env = false },
	})
end

return M
