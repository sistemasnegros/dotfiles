local M = {}

-- ============================================
-- Configuración y Estado
-- ============================================

local default_config = {
	notify_level = vim.log.levels.INFO,
	save_file = vim.fn.stdpath("data") .. "/lsp_manager_disabled.json",
	auto_reload_on_enable = true,
	reload_delay = 100, -- ms delay entre recargas de buffers
}

M.config = default_config

-- Cache interno
local disabled_clients_cache = nil

-- ============================================
-- Utilidades Core (MEJORADAS)
-- ============================================

--- Función de notificación
local function notify(message, level)
	level = level or vim.log.levels.INFO
	if level >= M.config.notify_level then
		vim.notify(message, level, { title = "LSP Manager" })
	end
end

--- Cargar LSPs deshabilitados desde archivo
local function get_disabled_clients()
	if disabled_clients_cache then
		return disabled_clients_cache
	end

	local file = M.config.save_file
	local ok, data = pcall(vim.fn.readfile, file)

	if not ok or not data then
		disabled_clients_cache = {}
		return disabled_clients_cache
	end

	local content = table.concat(data, "\n")
	local success, decoded = pcall(vim.fn.json_decode, content)

	disabled_clients_cache = (success and type(decoded) == "table") and decoded or {}
	return disabled_clients_cache
end

--- Guardar LSPs deshabilitados a archivo
local function save_disabled_clients(disabled_list)
	local file = M.config.save_file
	local dir = vim.fn.fnamemodify(file, ":h")

	-- Crear directorio si no existe
	vim.fn.mkdir(dir, "p")

	local content = vim.fn.json_encode(disabled_list)
	local success = pcall(vim.fn.writefile, { content }, file)

	if success then
		disabled_clients_cache = disabled_list
	else
		notify("❌ Failed to save disabled clients state", vim.log.levels.ERROR)
	end
end

--- Verificar si un cliente está deshabilitado
local function is_client_disabled(client_name)
	local disabled = get_disabled_clients()
	return disabled[client_name] == true
end

--- Detener todas las instancias de un LSP por nombre
local function stop_all_clients_by_name(client_name)
	local all_clients = vim.lsp.get_clients({ name = client_name })
	local stopped_count = 0

	for _, client in ipairs(all_clients) do
		if client.name == client_name then
			client.stop(true) -- Force stop
			stopped_count = stopped_count + 1
		end
	end

	notify(string.format("🛑 Stopped %d instance(s) of %s", stopped_count, client_name), vim.log.levels.DEBUG)
	return stopped_count
end

--- Detach seguro de un cliente
local function safe_detach_client(bufnr, client_id)
	local client = vim.lsp.get_client_by_id(client_id)
	if client then
		vim.lsp.buf_detach_client(bufnr, client_id)
		return true
	end
	return false
end

--- Limpiar diagnósticos de todos los buffers
local function clear_all_diagnostics()
	vim.schedule(function()
		vim.diagnostic.reset()
	end)
end

--- Obtener clientes únicos (globalmente o por buffer)
local function get_unique_clients(opts)
	opts = opts or {}
	local clients = vim.lsp.get_clients(opts)
	local unique = {}

	for _, client in ipairs(clients) do
		if not unique[client.name] then
			unique[client.name] = client
		end
	end

	return unique
end

--- Verificar si un buffer es válido y editable
local function is_buffer_valid_for_lsp(bufnr)
	if not vim.api.nvim_buf_is_valid(bufnr) then
		return false
	end

	if not vim.api.nvim_buf_is_loaded(bufnr) then
		return false
	end

	if not vim.bo[bufnr].buflisted then
		return false
	end

	-- Verificar que no sea un buffer especial
	local buftype = vim.bo[bufnr].buftype
	if buftype ~= "" then
		return false
	end

	-- Verificar que tenga un nombre de archivo
	local bufname = vim.api.nvim_buf_get_name(bufnr)
	if bufname == "" then
		return false
	end

	return true
end

--- Recargar todos los buffers válidos CORRECTAMENTE
local function reload_all_valid_buffers()
	local current_buf = vim.api.nvim_get_current_buf()
	local valid_buffers = {}

	-- Recopilar todos los buffers válidos
	for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
		if is_buffer_valid_for_lsp(bufnr) then
			table.insert(valid_buffers, bufnr)
		end
	end

	if #valid_buffers == 0 then
		notify("No valid buffers to reload", vim.log.levels.DEBUG)
		return
	end

	notify(string.format("🔄 Reloading %d buffer(s)...", #valid_buffers), vim.log.levels.DEBUG)

	-- Recargar cada buffer secuencialmente
	local function reload_next_buffer(index)
		if index > #valid_buffers then
			-- Volver al buffer original
			vim.schedule(function()
				if vim.api.nvim_buf_is_valid(current_buf) then
					vim.api.nvim_set_current_buf(current_buf)
				end
				notify(string.format("✅ Reloaded %d buffer(s)", #valid_buffers), vim.log.levels.DEBUG)
			end)
			return
		end

		local bufnr = valid_buffers[index]

		vim.schedule(function()
			if vim.api.nvim_buf_is_valid(bufnr) then
				-- Cambiar al buffer
				vim.api.nvim_set_current_buf(bufnr)

				-- Recargar el buffer
				vim.cmd.edit({ bang = true })

				-- Programar la siguiente recarga
				vim.defer_fn(function()
					reload_next_buffer(index + 1)
				end, M.config.reload_delay)
			else
				-- Si el buffer no es válido, continuar con el siguiente
				reload_next_buffer(index + 1)
			end
		end)
	end

	-- Empezar la recarga
	reload_next_buffer(1)
end

--- Recargar buffer específico de forma segura
local function safe_reload_buffer(bufnr)
	bufnr = bufnr == 0 and vim.api.nvim_get_current_buf() or bufnr

	if not is_buffer_valid_for_lsp(bufnr) then
		return false
	end

	vim.schedule(function()
		local current_buf = vim.api.nvim_get_current_buf()
		if current_buf ~= bufnr then
			vim.api.nvim_set_current_buf(bufnr)
		end
		vim.cmd.edit({ bang = true })
	end)

	return true
end

--- Refrescar statusline
local function refresh_statusline()
	vim.schedule(function()
		vim.cmd.redrawstatus()
	end)
end

--- Forzar reattach de LSPs en un buffer específico
local function force_lsp_reattach(bufnr)
	if not is_buffer_valid_for_lsp(bufnr) then
		return
	end

	-- Obtener el filetype
	local filetype = vim.bo[bufnr].filetype
	if not filetype or filetype == "" then
		return
	end

	-- Trigger LSP attach manualmente
	vim.schedule(function()
		local current_buf = vim.api.nvim_get_current_buf()
		if current_buf ~= bufnr then
			vim.api.nvim_set_current_buf(bufnr)
		end

		-- Recargar el buffer para trigger autocomandos de LSP
		vim.cmd.edit({ bang = true })

		-- Forzar trigger de FileType si es necesario
		vim.cmd(string.format("doautocmd FileType %s", filetype))
	end)
end

--- Recargar todos los buffers válidos y forzar LSP reattach
local function reload_all_buffers_with_lsp_reattach()
	local current_buf = vim.api.nvim_get_current_buf()
	local valid_buffers = {}

	-- Recopilar todos los buffers válidos
	for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
		if is_buffer_valid_for_lsp(bufnr) then
			table.insert(valid_buffers, {
				bufnr = bufnr,
				filetype = vim.bo[bufnr].filetype,
			})
		end
	end

	if #valid_buffers == 0 then
		notify("No valid buffers to reload", vim.log.levels.DEBUG)
		return
	end

	notify(string.format("🔄 Reloading %d buffer(s) with LSP reattach...", #valid_buffers), vim.log.levels.INFO)

	-- Recargar cada buffer secuencialmente
	local function reload_next_buffer(index)
		if index > #valid_buffers then
			-- Volver al buffer original
			vim.schedule(function()
				if vim.api.nvim_buf_is_valid(current_buf) then
					vim.api.nvim_set_current_buf(current_buf)
				end
				notify(string.format("✅ Reloaded %d buffer(s) with LSP reattach", #valid_buffers))
				refresh_statusline()
			end)
			return
		end

		local buffer_info = valid_buffers[index]
		local bufnr = buffer_info.bufnr
		local filetype = buffer_info.filetype

		vim.schedule(function()
			if vim.api.nvim_buf_is_valid(bufnr) then
				-- Cambiar al buffer
				vim.api.nvim_set_current_buf(bufnr)

				-- Recargar el buffer
				vim.cmd.edit({ bang = true })

				-- Forzar trigger de FileType para asegurar LSP attach
				if filetype and filetype ~= "" then
					vim.cmd(string.format("doautocmd FileType %s", filetype))
				end

				-- Programar la siguiente recarga
				vim.defer_fn(function()
					reload_next_buffer(index + 1)
				end, M.config.reload_delay)
			else
				-- Si el buffer no es válido, continuar con el siguiente
				reload_next_buffer(index + 1)
			end
		end)
	end

	-- Empezar la recarga
	reload_next_buffer(1)
end

-- ============================================
-- Autocomandos Core (CORREGIDOS)
-- ============================================

--- Prevenir que LSPs deshabilitados se adjunten
local function setup_prevent_disabled_lsp()
	local group = vim.api.nvim_create_augroup("LSPManagerPreventDisabled", { clear = true })

	-- Interceptar cuando un LSP intenta adjuntarse
	vim.api.nvim_create_autocmd("LspAttach", {
		group = group,
		callback = function(args)
			local bufnr = args.buf
			local client = vim.lsp.get_client_by_id(args.data.client_id)

			if not client then
				return
			end

			-- Si el cliente está deshabilitado, detacharlo inmediatamente
			if is_client_disabled(client.name) then
				vim.schedule(function()
					safe_detach_client(bufnr, client.id)
					notify(string.format("🚫 Blocked disabled LSP: %s", client.name), vim.log.levels.DEBUG)
				end)
			end
		end,
	})

	-- También verificar en BufEnter para archivos que ya estaban abiertos
	vim.api.nvim_create_autocmd("BufEnter", {
		group = group,
		callback = function(args)
			local bufnr = args.buf
			local clients = vim.lsp.get_clients({ bufnr = bufnr })

			for _, client in ipairs(clients) do
				if is_client_disabled(client.name) then
					vim.schedule(function()
						safe_detach_client(bufnr, client.id)
						notify(
							string.format("🔄 Detached disabled LSP on buffer enter: %s", client.name),
							vim.log.levels.DEBUG
						)
					end)
				end
			end
		end,
	})
end

--- Prevenir LSPs duplicados en el mismo buffer
local function setup_prevent_duplicate_lsp()
	local group = vim.api.nvim_create_augroup("LSPManagerPreventDuplicate", { clear = true })

	vim.api.nvim_create_autocmd("LspAttach", {
		group = group,
		callback = function(args)
			local bufnr = args.buf
			local client = vim.lsp.get_client_by_id(args.data.client_id)

			if not client then
				return
			end

			-- Pequeño delay para asegurar que todos los clientes estén adjuntados
			vim.schedule(function()
				local clients = vim.lsp.get_clients({ bufnr = bufnr, name = client.name })

				-- Si hay más de uno, detach los duplicados (mantener el primero)
				if #clients > 1 then
					for i = 2, #clients do
						local duplicate_client = clients[i]
						safe_detach_client(bufnr, duplicate_client.id)
						notify(
							string.format(
								"⚠️ Prevented duplicate LSP: %s (ID: %d)",
								duplicate_client.name,
								duplicate_client.id
							),
							vim.log.levels.DEBUG
						)
					end
				end
			end)
		end,
	})
end

-- ============================================
-- Funciones Principales (MEJORADAS)
-- ============================================

--- Deshabilitar un LSP globalmente
function M.disable_lsp_globally()
	local unique_clients = get_unique_clients()

	if vim.tbl_isempty(unique_clients) then
		notify("No active LSP clients", vim.log.levels.WARN)
		return
	end

	-- Convertir a lista para vim.ui.select
	local client_list = {}
	for name, client in pairs(unique_clients) do
		if not is_client_disabled(name) then -- Solo mostrar habilitados
			table.insert(client_list, {
				name = name,
				client = client,
			})
		end
	end

	if #client_list == 0 then
		notify("No enabled LSP clients to disable", vim.log.levels.WARN)
		return
	end

	-- Ordenar alfabéticamente
	table.sort(client_list, function(a, b)
		return a.name < b.name
	end)

	local display_items = {}
	for i, item in ipairs(client_list) do
		table.insert(display_items, string.format("%d: %s", i, item.name))
	end

	vim.ui.select(display_items, {
		prompt = "Select LSP to disable globally:",
		format_item = function(item)
			return item
		end,
	}, function(choice, idx)
		if not choice or not idx then
			return
		end

		local selected = client_list[idx]
		local client_name = selected.name

		-- Marcar como deshabilitado (PERSISTENTE)
		local disabled_clients = get_disabled_clients()
		disabled_clients[client_name] = true
		save_disabled_clients(disabled_clients)

		-- Detener TODAS las instancias en TODOS los buffers
		stop_all_clients_by_name(client_name)

		-- Limpiar diagnósticos
		clear_all_diagnostics()

		-- Refrescar UI
		refresh_statusline()

		notify(string.format("✅ Disabled LSP globally: %s (persists across buffers)", client_name))
	end)
end

--- Habilitar un LSP previamente deshabilitado (CORREGIDO)
function M.enable_lsp_globally()
	local disabled_clients = get_disabled_clients()

	if vim.tbl_isempty(disabled_clients) then
		notify("No disabled LSP clients", vim.log.levels.WARN)
		return
	end

	-- Convertir a lista
	local disabled_list = {}
	for name, _ in pairs(disabled_clients) do
		table.insert(disabled_list, name)
	end

	-- Ordenar alfabéticamente
	table.sort(disabled_list)

	vim.ui.select(disabled_list, {
		prompt = "Select LSP to re-enable:",
		format_item = function(item)
			return item
		end,
	}, function(choice)
		if not choice then
			return
		end

		-- Remover de la lista de deshabilitados
		disabled_clients[choice] = nil
		save_disabled_clients(disabled_clients)

		if M.config.auto_reload_on_enable then
			-- CLAVE: Recargar TODOS los buffers válidos con LSP reattach
			reload_all_buffers_with_lsp_reattach()
		else
			-- Solo recargar el buffer actual
			safe_reload_buffer(0)
			refresh_statusline()
			notify(string.format("✅ Re-enabled LSP: %s (reload other buffers manually)", choice))
		end
	end)
end

--- Mostrar LSPs deshabilitados
function M.show_disabled_lsps()
	local disabled_clients = get_disabled_clients()

	if vim.tbl_isempty(disabled_clients) then
		notify("✅ No disabled LSP clients")
		return
	end

	local lines = { "🚫 Disabled LSP Clients:", "" }

	local sorted_names = {}
	for name, _ in pairs(disabled_clients) do
		table.insert(sorted_names, name)
	end
	table.sort(sorted_names)

	for _, name in ipairs(sorted_names) do
		table.insert(lines, string.format("  • %s", name))
	end

	notify(table.concat(lines, "\n"))
end

--- Listar todos los LSPs activos
function M.list_active_lsps()
	local unique_clients = get_unique_clients()
	local disabled_clients = get_disabled_clients()

	if vim.tbl_isempty(unique_clients) and vim.tbl_isempty(disabled_clients) then
		notify("No LSP clients (active or disabled)")
		return
	end

	local lines = { "📋 LSP Clients Status:", "" }

	-- Clientes activos
	if not vim.tbl_isempty(unique_clients) then
		lines[#lines + 1] = "✅ Active:"
		local sorted_active = {}
		for name, client in pairs(unique_clients) do
			table.insert(sorted_active, { name = name, client = client })
		end
		table.sort(sorted_active, function(a, b)
			return a.name < b.name
		end)

		for _, item in ipairs(sorted_active) do
			table.insert(lines, string.format("  • %s (ID: %d)", item.name, item.client.id))
		end
		lines[#lines + 1] = ""
	end

	-- Clientes deshabilitados
	if not vim.tbl_isempty(disabled_clients) then
		lines[#lines + 1] = "🚫 Disabled:"
		local sorted_disabled = {}
		for name, _ in pairs(disabled_clients) do
			table.insert(sorted_disabled, name)
		end
		table.sort(sorted_disabled)

		for _, name in ipairs(sorted_disabled) do
			table.insert(lines, string.format("  • %s", name))
		end
	end

	notify(table.concat(lines, "\n"))
end

--- Reiniciar un LSP específico
function M.restart_lsp()
	local unique_clients = get_unique_clients({ bufnr = 0 })

	if vim.tbl_isempty(unique_clients) then
		notify("No LSP clients attached to current buffer", vim.log.levels.WARN)
		return
	end

	local client_list = {}
	for name, client in pairs(unique_clients) do
		table.insert(client_list, { name = name, client = client })
	end

	table.sort(client_list, function(a, b)
		return a.name < b.name
	end)

	local display_items = {}
	for i, item in ipairs(client_list) do
		table.insert(display_items, string.format("%d: %s", i, item.name))
	end

	vim.ui.select(display_items, {
		prompt = "Select LSP to restart:",
	}, function(choice, idx)
		if not choice or not idx then
			return
		end

		local selected = client_list[idx]
		local client_name = selected.name

		-- Detener el cliente globalmente
		stop_all_clients_by_name(client_name)

		-- Recargar TODOS los buffers válidos para reiniciar el LSP
		if M.config.auto_reload_on_enable then
			reload_all_buffers_with_lsp_reattach()
		else
			-- Solo recargar buffer actual
			vim.schedule(function()
				safe_reload_buffer(0)
				notify(string.format("🔄 Restarted LSP: %s (in current buffer only)", client_name))
			end)
		end
	end)
end

--- Limpiar todos los LSPs deshabilitados (útil para debug)
function M.clear_all_disabled()
	save_disabled_clients({})
	notify("✅ Cleared all disabled LSPs. Reload buffers to re-attach them.")
	refresh_statusline()
end

--- Toggle rápido para deshabilitar/habilitar LSP
function M.toggle_lsp()
	local bufnr = vim.api.nvim_get_current_buf()
	local clients = vim.lsp.get_clients({ bufnr = bufnr })

	if #clients == 0 then
		notify("No LSP clients in current buffer", vim.log.levels.WARN)
		return
	end

	-- Si hay solo uno, toggle directamente
	if #clients == 1 then
		local client = clients[1]
		if is_client_disabled(client.name) then
			-- Habilitar
			local disabled = get_disabled_clients()
			disabled[client.name] = nil
			save_disabled_clients(disabled)

			if M.config.auto_reload_on_enable then
				reload_all_buffers_with_lsp_reattach()
			else
				safe_reload_buffer(bufnr)
				notify(string.format("✅ Enabled LSP: %s (reload other buffers manually)", client.name))
			end
		else
			-- Deshabilitar
			local disabled = get_disabled_clients()
			disabled[client.name] = true
			save_disabled_clients(disabled)
			stop_all_clients_by_name(client.name)
			notify(string.format("🚫 Disabled LSP: %s", client.name))
		end
		return
	end

	-- Si hay múltiples, mostrar menú
	M.disable_lsp_globally()
end

--- Forzar reattach de LSPs en todos los buffers (función manual)
function M.force_reattach_all_buffers()
	reload_all_buffers_with_lsp_reattach()
end

-- ============================================
-- Comandos
-- ============================================

local function setup_commands()
	vim.api.nvim_create_user_command("LspDisable", function()
		M.disable_lsp_globally()
	end, { desc = "Disable an LSP globally" })

	vim.api.nvim_create_user_command("LspEnable", function()
		M.enable_lsp_globally()
	end, { desc = "Enable a previously disabled LSP" })

	vim.api.nvim_create_user_command("LspToggle", function()
		M.toggle_lsp()
	end, { desc = "Toggle LSP on/off for current buffer" })

	vim.api.nvim_create_user_command("LspShowDisabled", function()
		M.show_disabled_lsps()
	end, { desc = "Show disabled LSP clients" })

	vim.api.nvim_create_user_command("LspList", function()
		M.list_active_lsps()
	end, { desc = "List all LSP clients status" })

	vim.api.nvim_create_user_command("LspRestart", function()
		M.restart_lsp()
	end, { desc = "Restart an LSP client" })

	vim.api.nvim_create_user_command("LspClearDisabled", function()
		M.clear_all_disabled()
	end, { desc = "Clear all disabled LSPs" })

	vim.api.nvim_create_user_command("LspForceReattach", function()
		M.force_reattach_all_buffers()
	end, { desc = "Force LSP reattach in all buffers" })
end

-- ============================================
-- Keymaps
-- ============================================

local function setup_keymaps()
	local keymap_opts = { silent = true, noremap = true }

	vim.keymap.set(
		"n",
		"<leader>uc",
		M.disable_lsp_globally,
		vim.tbl_extend("force", keymap_opts, { desc = "LSP: Disable globally" })
	)

	vim.keymap.set(
		"n",
		"<leader>ue",
		M.enable_lsp_globally,
		vim.tbl_extend("force", keymap_opts, { desc = "LSP: Enable globally" })
	)

	vim.keymap.set(
		"n",
		"<leader>ut",
		M.toggle_lsp,
		vim.tbl_extend("force", keymap_opts, { desc = "LSP: Toggle current" })
	)

	vim.keymap.set("n", "<leader>ur", M.restart_lsp, vim.tbl_extend("force", keymap_opts, { desc = "LSP: Restart" }))

	vim.keymap.set(
		"n",
		"<leader>ul",
		M.list_active_lsps,
		vim.tbl_extend("force", keymap_opts, { desc = "LSP: List status" })
	)

	vim.keymap.set(
		"n",
		"<leader>ud",
		M.show_disabled_lsps,
		vim.tbl_extend("force", keymap_opts, { desc = "LSP: Show disabled" })
	)

	vim.keymap.set(
		"n",
		"<leader>uF",
		M.force_reattach_all_buffers,
		vim.tbl_extend("force", keymap_opts, { desc = "LSP: Force reattach all" })
	)
end

-- ============================================
-- Funciones de Estado (NUEVAS)
-- ============================================

--- Obtener estado de un LSP específico
function M.get_lsp_status(client_name)
	local disabled = get_disabled_clients()
	if disabled[client_name] then
		return "disabled"
	end

	local clients = vim.lsp.get_clients({ name = client_name })
	return #clients > 0 and "active" or "inactive"
end

--- Verificar si hay LSPs activos en el buffer actual
function M.has_active_lsps(bufnr)
	bufnr = bufnr or vim.api.nvim_get_current_buf()
	local clients = vim.lsp.get_clients({ bufnr = bufnr })
	return #clients > 0
end

--- Obtener estadísticas de buffers válidos
function M.get_buffer_stats()
	local total_buffers = #vim.api.nvim_list_bufs()
	local valid_buffers = 0
	local buffers_with_lsp = 0

	for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
		if is_buffer_valid_for_lsp(bufnr) then
			valid_buffers = valid_buffers + 1
			if M.has_active_lsps(bufnr) then
				buffers_with_lsp = buffers_with_lsp + 1
			end
		end
	end

	return {
		total = total_buffers,
		valid = valid_buffers,
		with_lsp = buffers_with_lsp,
	}
end

-- ============================================
-- Inicialización
-- ============================================

--- Configurar el LSP Manager
--- @param user_config? table
function M.setup(user_config)
	-- Fusionar configuración
	M.config = vim.tbl_deep_extend("force", default_config, user_config or {})

	-- Configurar autocomandos
	setup_prevent_disabled_lsp()
	setup_prevent_duplicate_lsp()

	-- Configurar comandos y keymaps
	setup_commands()
	setup_keymaps()

	-- Inicializar cache
	get_disabled_clients()

	notify("LSP Manager initialized", vim.log.levels.DEBUG)
end

return M
