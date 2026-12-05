-- Russian UI Main Entrypoint & Event Loop for The Powder Toy v100.1
local function fileExists(path)
	local f = io.open(path, "r")
	if f then
		f:close()
		return true
	end
	return false
end

-- Support launching with CWD in either userdata/ or root Powder/
if fileExists("ru_ui/utf8_util.lua") then
	package.path = "./?.lua;./?/init.lua;" .. package.path
elseif fileExists("userdata/ru_ui/utf8_util.lua") then
	package.path = "./userdata/?.lua;./userdata/?/init.lua;" .. package.path
end

local utf8 = require("ru_ui.utf8_util")
local icons = require("ru_ui.icons")
local data = require("ru_ui.data")
local ui_draw = require("ru_ui.ui_draw")

local floor = math.floor
local max = math.max
local min = math.min

data.buildCatalog()

local state = {
	enabled = true,
	mouseX = -1,
	mouseY = -1,
	catalogOpen = false,
	activeCat = "popular",
	searchText = "",
	searchFocused = false,
	autoCloseCatalog = true,
	catalogScroll = 0,
	catalogMaxScroll = 0,
	scrollDragging = false,
	scrollDragMeta = nil,
	popup = nil,
	viewModeId = 1,
	hitboxes = {},
	hoverTooltip = nil,
	fps = 60,
}

local fpsLastTime = socket and socket.getTime and socket.getTime() or 0
local fpsFrames = 0

local function focusSearch()
	state.searchFocused = true
	pcall(ui.grabTextInput)
end

local function dropSearchFocus()
	if state.searchFocused then
		state.searchFocused = false
		pcall(ui.dropTextInput)
	end
end

local function setEnabled(val)
	state.enabled = val and true or false
	if not state.enabled then
		state.catalogOpen = false
		state.popup = nil
		state.scrollDragging = false
		dropSearchFocus()
		pcall(ren.hud, true)
	else
		pcall(ren.hud, false)
	end
end

local function ptInRect(mx, my, x, y, w, h)
	return mx >= x and mx < x + w and my >= y and my < y + h
end

local function updateScrollDrag(y)
	local m = state.scrollDragMeta
	if not m or m.srh <= 0 or m.maxScroll <= 0 then return end
	local frac = (y - m.sry) / m.srh
	if frac < 0 then frac = 0 end
	if frac > 1 then frac = 1 end
	state.catalogScroll = floor(frac * m.maxScroll + 0.5)
end

local function safeCall(tag, fn, ...)
	local ok, res = xpcall(fn, debug.traceback, ...)
	if not ok then
		print("[RU_UI error in " .. tag .. "]: " .. tostring(res))
		return nil
	end
	return res
end

local function handleHitboxClick(hb, x, y, button)
	local k = hb.kind
	local p = hb.payload

	if k == "toggle_ru" then
		setEnabled(not state.enabled)
		return false
	elseif k == "open_catalog_lmb" or k == "open_catalog_rmb" then
		state.catalogOpen = true
		state.popup = nil
		return false
	elseif k == "toggle_catalog" then
		state.catalogOpen = not state.catalogOpen
		state.popup = nil
		if not state.catalogOpen then dropSearchFocus() end
		return false
	elseif k == "open_search" then
		state.catalogOpen = true
		state.popup = nil
		state.catalogScroll = 0
		focusSearch()
		return false
	elseif k == "close_catalog" then
		state.catalogOpen = false
		dropSearchFocus()
		return false
	elseif k == "focus_search" then
		focusSearch()
		return false
	elseif k == "clear_search" then
		state.searchText = ""
		state.catalogScroll = 0
		focusSearch()
		return false
	elseif k == "toggle_autoclose" then
		state.autoCloseCatalog = not state.autoCloseCatalog
		return false
	elseif k == "cat_tab" then
		state.activeCat = p
		state.searchText = ""
		state.catalogScroll = 0
		state.catalogOpen = true
		state.popup = nil
		dropSearchFocus()
		return false
	elseif k == "pick_item" then
		local slot = 0
		if button == 3 then
			slot = 1
		elseif button == 2 then
			slot = 2
		end
		pcall(ui.activeTool, slot, p.ident)
		if state.autoCloseCatalog and button == 1 then
			state.catalogOpen = false
			dropSearchFocus()
		end
		return false
	elseif k == "catalog_scroll" then
		state.scrollDragging = true
		state.scrollDragMeta = p
		updateScrollDrag(y)
		return false
	elseif k == "brush_shape" then
		local ok, cur = pcall(ui.brushID)
		cur = (ok and cur) or 0
		pcall(ui.brushID, (cur + 1) % 3)
		return false
	elseif k == "brush_dec" or k == "brush_inc" then
		local step = (button == 3) and 3 or 1
		if k == "brush_dec" then step = -step end
		local ok, rx, ry = pcall(ui.brushRadius)
		rx = max(0, min(100, ((ok and rx) or 4) + step))
		ry = max(0, min(100, ((ok and ry) or rx) + step))
		pcall(ui.brushRadius, rx, ry)
		return false
	elseif k == "toggle_pause" then
		local ok, ps = pcall(sim.paused)
		pcall(sim.paused, not (ok and ps))
		return false
	elseif k == "step_frame" then
		pcall(sim.paused, true)
		pcall(sim.frameRender, 1)
		return false
	elseif k == "undo" then
		pcall(sim.historyRestore)
		return false
	elseif k == "popup_clear" then
		state.popup = (state.popup == "clear") and nil or "clear"
		state.catalogOpen = false
		dropSearchFocus()
		return false
	elseif k == "popup_view" then
		state.popup = (state.popup == "view") and nil or "view"
		state.catalogOpen = false
		dropSearchFocus()
		return false
	elseif k == "popup_physics" then
		state.popup = (state.popup == "physics") and nil or "physics"
		state.catalogOpen = false
		dropSearchFocus()
		return false
	elseif k == "popup_help" then
		state.popup = (state.popup == "help") and nil or "help"
		state.catalogOpen = false
		dropSearchFocus()
		return false
	elseif k == "close_popup" then
		state.popup = nil
		return false
	elseif k == "confirm_clear" then
		pcall(sim.clearSim)
		state.popup = nil
		return false
	elseif k == "set_view_mode" then
		pcall(p.apply)
		state.viewModeId = p.id
		return false
	elseif k == "toggle_view_opt" then
		if p == "grid" then
			local ok, g = pcall(ren.grid)
			pcall(ren.grid, (ok and g and g > 0) and 0 or 4)
		elseif p == "deco" then
			local ok, d = pcall(ren.decorations)
			pcall(ren.decorations, not (ok and d))
		elseif p == "debug" then
			local ok, db = pcall(ren.debugHud)
			pcall(ren.debugHud, not (ok and db))
		end
		return false
	elseif k == "toggle_phys" then
		if p == "heat" then
			local ok, v = pcall(sim.heatSim)
			pcall(sim.heatSim, not (ok and v))
		elseif p == "ambheat" then
			local ok, v = pcall(sim.ambientHeatSim)
			pcall(sim.ambientHeatSim, not (ok and v))
		elseif p == "newt" then
			local ok, v = pcall(sim.newtonianGravity)
			local isOn = ok and (v == true or v == 1)
			pcall(sim.newtonianGravity, isOn and 0 or 1)
		elseif p == "water" then
			local ok, v = pcall(sim.waterEqualization)
			local isOn = ok and (v == true or v == 1)
			pcall(sim.waterEqualization, isOn and 0 or 1)
		end
		return false
	elseif k == "cycle_phys" then
		if p == "grav" then
			local ok, v = pcall(sim.gravityMode)
			pcall(sim.gravityMode, ((ok and v or 0) + 1) % 3)
		elseif p == "air" then
			local ok, v = pcall(sim.airMode)
			pcall(sim.airMode, ((ok and v or 0) + 1) % 4)
		elseif p == "edge" then
			local ok, v = pcall(sim.edgeMode)
			pcall(sim.edgeMode, ((ok and v or 1) + 1) % 3)
		end
		return false
	elseif k == "reset_phys" then
		if p == "reset_p" then
			pcall(sim.resetPressure)
		elseif p == "reset_t" then
			pcall(sim.resetTemp)
		elseif p == "reset_s" then
			pcall(sim.resetSpark)
		end
		return false
	elseif k == "run_scene" then
		pcall(p.run)
		state.popup = nil
		return false
	elseif k == "catalog_bg" then
		dropSearchFocus()
		return false
	elseif k == "popup_bg" then
		return false
	end
	return nil
end

-- === EVENT HOOKS ===

event.register(event.TICK, function()
	safeCall("TICK", function()
		if socket and socket.getTime then
			fpsFrames = fpsFrames + 1
			local now = socket.getTime()
			local dt = now - fpsLastTime
			if dt >= 0.25 then
				state.fps = fpsFrames / dt
				fpsFrames = 0
				fpsLastTime = now
			end
		end
		ui_draw.draw(state)
	end)
end)

event.register(event.MOUSEMOVE, function(x, y, dx, dy)
	state.mouseX = x
	state.mouseY = y
	if not state.enabled then return end
	if state.scrollDragging and state.catalogOpen then
		updateScrollDrag(y)
		return false
	end
	if y >= sim.YRES or x >= sim.XRES or state.catalogOpen or state.popup ~= nil then
		return false
	end
end)

event.register(event.MOUSEDOWN, function(x, y, button)
	state.mouseX = x
	state.mouseY = y
	return safeCall("MOUSEDOWN", function()
		for i = #state.hitboxes, 1, -1 do
			local hb = state.hitboxes[i]
			if ptInRect(x, y, hb.x, hb.y, hb.w, hb.h) then
				local res = handleHitboxClick(hb, x, y, button)
				if res ~= nil then return res end
			end
		end

		if not state.enabled then return end

		if state.catalogOpen or state.popup ~= nil then
			-- Click outside overlay closes it cleanly without leaking onto canvas
			state.catalogOpen = false
			state.popup = nil
			dropSearchFocus()
			return false
		end

		if y >= sim.YRES or x >= sim.XRES then
			return false
		end
	end)
end)

event.register(event.MOUSEUP, function(x, y, button, evt)
	state.mouseX = x
	state.mouseY = y
	state.scrollDragging = false
	if not state.enabled then return end
	if y >= sim.YRES or x >= sim.XRES or state.catalogOpen or state.popup ~= nil then
		return false
	end
end)

event.register(event.MOUSEWHEEL, function(x, y, d)
	state.mouseX = x
	state.mouseY = y
	if not state.enabled then return end
	if state.catalogOpen then
		local step = 42
		state.catalogScroll = max(0, min(state.catalogMaxScroll or 0, state.catalogScroll - d * step))
		return false
	end
	if y >= sim.YRES or x >= sim.XRES or state.popup ~= nil then
		return false
	end
end)

event.register(event.KEYPRESS, function(key, scan, rep, shift, ctrl, alt)
	return safeCall("KEYPRESS", function()
		-- F9 toggles Russian interface on/off
		if scan == 66 and not rep then
			setEnabled(not state.enabled)
			return false
		end

		if not state.enabled then return end

		-- Esc closes search / catalog / popup instead of quitting
		if scan == 41 and not rep then
			if state.searchFocused and state.searchText ~= "" then
				state.searchText = ""
				state.catalogScroll = 0
				return false
			elseif state.catalogOpen or state.popup ~= nil then
				state.catalogOpen = false
				state.popup = nil
				dropSearchFocus()
				return false
			end
		end

		-- Typing inside Russian search box
		if state.catalogOpen and state.searchFocused then
			if scan == 42 then -- Backspace
				state.searchText = utf8.utf8Backspace(state.searchText)
				state.catalogScroll = 0
				return false
			elseif (scan == 40 or scan == 88) and not rep then -- Enter
				local items = ui_draw.getFilteredItems(state)
				if items[1] then
					pcall(ui.activeTool, 0, items[1].ident)
				end
				dropSearchFocus()
				if state.autoCloseCatalog then
					state.catalogOpen = false
				end
				return false
			end
			if not ctrl and not alt then
				return false
			end
		end

		-- E key toggles catalog (physical SDL scancode works on RU & EN layouts)
		if scan == 8 and not rep and not ctrl and not alt then
			state.catalogOpen = not state.catalogOpen
			state.popup = nil
			if not state.catalogOpen then dropSearchFocus() end
			return false
		end
	end)
end)

event.register(event.TEXTINPUT, function(text)
	if not state.enabled then return end
	if state.catalogOpen and state.searchFocused and text and text ~= "" then
		local b = string.byte(text, 1)
		if b and b >= 32 then
			state.searchText = (state.searchText or "") .. text
			state.catalogScroll = 0
		end
		return false
	end
end)

-- Disable vanilla English HUD on startup
pcall(ren.hud, false)
print("[RU_UI] Русский интерфейс загружен: " .. tostring(#data.allItems) .. " элементов, " .. tostring(icons.count) .. " картинок")
