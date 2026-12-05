-- Russian UI Renderer & Hitbox Layout for The Powder Toy v100.1
local utf8 = require("ru_ui.utf8_util")
local icons = require("ru_ui.icons")
local data = require("ru_ui.data")
local scenes = require("ru_ui.scenes")

local M = {}

local floor = math.floor
local max = math.max
local min = math.min

-- Theme colors (Dark Slate High-Contrast)
local C = {
	panelBg    = { 20,  25,  35, 244},
	panelBg2   = { 16,  20,  29, 250},
	cardBg     = { 30,  38,  54, 255},
	cardHover  = { 43,  56,  80, 255},
	btnBg      = { 33,  42,  59, 255},
	btnHover   = { 49,  64,  90, 255},
	btnActive  = { 37,  78, 118, 255},
	border     = { 51,  65,  85, 255},
	borderHi   = { 88, 110, 140, 255},
	lmb        = { 56, 189, 248, 255}, -- cyan
	rmb        = {251, 146,  60, 255}, -- orange
	text       = {241, 245, 249, 255},
	textMuted  = {148, 163, 184, 255},
	textSoft   = {203, 213, 225, 255},
	gold       = {250, 204,  21, 255},
	green      = { 34, 197,  94, 255},
	greenBg    = { 22, 101,  52, 255},
	red        = {239,  68,  68, 255},
	redBg      = {127,  29,  29, 255},
	hudBg      = { 15,  20,  28, 205},
	tooltipBg  = { 12,  16,  24, 246},
	inputBg    = { 13,  17,  24, 255},
}

local function fillRect(x, y, w, h, col, alphaOverride)
	gfx.fillRect(x, y, w, h, col[1], col[2], col[3], alphaOverride or col[4] or 255)
end

local function drawRect(x, y, w, h, col, alphaOverride)
	gfx.drawRect(x, y, w, h, col[1], col[2], col[3], alphaOverride or col[4] or 255)
end

local function drawText(x, y, s, col, alphaOverride)
	gfx.drawText(x, y, s, col[1], col[2], col[3], alphaOverride or col[4] or 255)
end

local function ptInRect(mx, my, x, y, w, h)
	return mx >= x and mx < x + w and my >= y and my < y + h
end

local function addHitbox(state, x, y, w, h, kind, payload, tooltip)
	state.hitboxes[#state.hitboxes + 1] = {
		x = x, y = y, w = w, h = h,
		kind = kind,
		payload = payload,
		tooltip = tooltip,
	}
	return ptInRect(state.mouseX, state.mouseY, x, y, w, h)
end

-- Display mode presets (explicit ren.* bitmasks)
M.VIEW_MODES = {
	{
		id = 1, name = "Обычный (Огонь)",
		apply = function()
			ren.renderMode(bit.bor(ren.RENDER_BASC, ren.RENDER_FIRE, ren.RENDER_EFFE))
			ren.displayMode(0)
			ren.colorMode(ren.COLOUR_DEFAULT)
		end,
	},
	{
		id = 2, name = "Красивый (Эффекты)",
		apply = function()
			ren.renderMode(bit.bor(ren.RENDER_BASC, ren.RENDER_FIRE, ren.RENDER_GLOW, ren.RENDER_BLUR, ren.RENDER_EFFE))
			ren.displayMode(bit.bor(ren.DISPLAY_WARP, ren.DISPLAY_EFFE))
			ren.colorMode(ren.COLOUR_DEFAULT)
		end,
	},
	{
		id = 3, name = "Капли (Плавный)",
		apply = function()
			ren.renderMode(bit.bor(ren.RENDER_BASC, ren.RENDER_FIRE, ren.RENDER_BLOB, ren.RENDER_EFFE))
			ren.displayMode(0)
			ren.colorMode(ren.COLOUR_DEFAULT)
		end,
	},
	{
		id = 4, name = "Тепловизор",
		apply = function()
			ren.renderMode(ren.RENDER_BASC)
			ren.displayMode(ren.DISPLAY_AIRH or 0)
			ren.colorMode(ren.COLOUR_HEAT)
		end,
	},
	{
		id = 5, name = "Потоки воздуха",
		apply = function()
			ren.renderMode(bit.bor(ren.RENDER_BASC, ren.RENDER_EFFE))
			ren.displayMode(ren.DISPLAY_AIRV)
			ren.colorMode(ren.COLOUR_DEFAULT)
		end,
	},
	{
		id = 6, name = "Давление",
		apply = function()
			ren.renderMode(bit.bor(ren.RENDER_BASC, ren.RENDER_EFFE))
			ren.displayMode(ren.DISPLAY_AIRP)
			ren.colorMode(ren.COLOUR_DEFAULT)
		end,
	},
	{
		id = 7, name = "Шлейф (Следы)",
		apply = function()
			ren.renderMode(bit.bor(ren.RENDER_BASC, ren.RENDER_EFFE))
			ren.displayMode(ren.DISPLAY_PERS)
			ren.colorMode(ren.COLOUR_DEFAULT)
		end,
	},
	{
		id = 8, name = "Простой (Быстрый)",
		apply = function()
			ren.renderMode(ren.RENDER_BASC)
			ren.displayMode(0)
			ren.colorMode(ren.COLOUR_DEFAULT)
		end,
	},
}

-- Compute filtered catalog items for current category / search query
function M.getFilteredItems(state)
	local q = utf8.utf8Lower(state.searchText or "")
	if q ~= "" then
		local res = {}
		for _, item in ipairs(data.allItems) do
			if item.searchKey:find(q, 1, true) then
				res[#res + 1] = item
			end
		end
		return res
	end
	return data.byCat[state.activeCat] or {}
end

local function getBrushNameAndIcon()
	local ok, id = pcall(ui.brushID)
	id = (ok and id) or 0
	if id == 1 then
		return "Квадратная кисть (TAB)", "ui_brush_square"
	elseif id == 2 then
		return "Треугольная кисть (TAB)", "ui_brush_tri"
	end
	return "Круглая кисть (TAB)", "ui_brush_circle"
end

-- === TOP-LEFT RUSSIAN HUD ===
local function drawHud(state)
	if state.catalogOpen or state.popup == "help" then return end

	local mx, my = state.mouseX, state.mouseY
	local infoIcon, infoName, infoTempStr = nil, "Пусто", nil

	if mx >= 0 and mx < sim.XRES and my >= 0 and my < sim.YRES then
		local okId, pid = pcall(sim.partID, mx, my)
		if okId and pid and pid >= 0 then
			local okT, ptype = pcall(sim.partProperty, pid, "type")
			local okTemp, ptemp = pcall(sim.partProperty, pid, "temp")
			local item = okT and data.getItemByPartType(ptype)
			infoIcon = item and item.icon or "tpl_powder"
			infoName = item and item.ru or ("Частица #" .. tostring(ptype or "?"))
			if okTemp and ptemp then
				infoTempStr = string.format("%d°C", floor(ptemp - 273.15 + 0.5))
			end
		else
			local okW, wid = pcall(sim.wallMap, floor(mx / 4), floor(my / 4))
			if okW and wid and wid > 0 then
				local witem = data.getWallById(wid)
				infoIcon = witem and witem.icon or "wall_brick"
				infoName = witem and witem.ru or ("Стена #" .. tostring(wid))
			end
		end
	end

	local okCnt, partCount = pcall(sim.partCount)
	partCount = (okCnt and partCount) or 0
	local isPaused = false
	local okPause, pState = pcall(sim.paused)
	if okPause then isPaused = pState and true or false end

	-- Build top-left info box
	local line1 = infoName
	if infoTempStr then line1 = line1 .. "  " .. infoTempStr end
	local line2 = string.format("Частиц: %d   FPS: %d", partCount, floor(state.fps + 0.5))

	local w1 = gfx.textSize(line1) + (infoIcon and 22 or 8)
	local w2 = gfx.textSize(line2) + 12
	local boxW = max(168, w1 + 10, w2 + 8)
	if isPaused then boxW = max(boxW, gfx.textSize(line1) + 84) end
	local boxH = 34

	fillRect(4, 4, boxW, boxH, C.hudBg)
	drawRect(4, 4, boxW, boxH, C.border)

	if infoIcon then
		local itemCol = nil
		if mx >= 0 and mx < sim.XRES and my >= 0 and my < sim.YRES then
			local okId, pid = pcall(sim.partID, mx, my)
			if okId and pid and pid >= 0 then
				local okT, pt = pcall(sim.partProperty, pid, "type")
				local it = okT and data.getItemByPartType(pt)
				itemCol = it and it.color
			end
		end
		icons.drawIcon(infoIcon, 8, 6, 1, itemCol)
		drawText(26, 8, line1, C.text)
	else
		drawText(10, 8, line1, C.textMuted)
	end
	drawText(10, 21, line2, C.textMuted)

	if isPaused then
		local pw = 54
		local px = 4 + boxW - pw - 4
		fillRect(px, 7, pw, 12, {217, 119, 6, 235})
		drawText(px + 6, 9, "ПАУЗА", C.text)
	end

	-- Subtle quick-controls hint at top-right of canvas (only when empty or first few seconds)
	if partCount == 0 then
		local hint = "ЛКМ: рисовать | ПКМ: стирать | Колесо: кисть | E: каталог"
		local hw = gfx.textSize(hint) + 12
		local hx = sim.XRES - hw - 6
		fillRect(hx, 4, hw, 16, {15, 20, 28, 190})
		drawRect(hx, 4, hw, 16, C.border, 160)
		drawText(hx + 6, 8, hint, C.textSoft)
	end
end

-- === RIGHT VERTICAL CATEGORY STRIP (x = 612 .. gfx.WIDTH-1, y = 0..383) ===
local function drawRightStrip(state, W)
	local sx = sim.XRES
	local sw = max(17, W - sx)
	fillRect(sx, 0, sw, sim.YRES, C.panelBg2)
	gfx.drawLine(sx, 0, sx, sim.YRES - 1, C.border[1], C.border[2], C.border[3], 255)

	local iconX = sx + floor((sw - 14) / 2)
	for i, cat in ipairs(data.CATEGORIES) do
		local cy = 5 + (i - 1) * 19
		local isActive = state.catalogOpen and state.activeCat == cat.id and (state.searchText == "")
		local hovered = addHitbox(state, sx + 1, cy - 1, sw - 2, 17, "cat_tab", cat.id, cat.name)
		if isActive then
			fillRect(sx + 1, cy - 1, sw - 2, 16, C.btnActive)
			drawRect(sx + 1, cy - 1, sw - 2, 16, C.lmb)
		elseif hovered then
			fillRect(sx + 1, cy - 1, sw - 2, 16, C.btnHover)
		end
		icons.drawIcon(cat.icon, iconX, cy, 1)

		-- Floating label popout to the left on hover
		if hovered then
			local lw = gfx.textSize(cat.name) + 12
			local lx = sx - lw - 4
			fillRect(lx, cy - 1, lw, 16, C.tooltipBg)
			drawRect(lx, cy - 1, lw, 16, cat.color)
			drawText(lx + 6, cy + 3, cat.name, C.text)
		end
	end

	-- Bottom "RU" toggle pill to switch to vanilla TPT interface (e.g. for online saves)
	local ry = sim.YRES - 24
	local rHov = addHitbox(state, sx + 1, ry, sw - 2, 20, "toggle_ru", nil, "Скрыть/показать русский интерфейс (F9)")
	fillRect(sx + 1, ry, sw - 2, 20, rHov and C.btnHover or C.btnBg)
	drawRect(sx + 1, ry, sw - 2, 20, C.lmb)
	drawText(sx + floor((sw - gfx.textSize("RU")) / 2), ry + 6, "RU", C.lmb)
end

-- === BOTTOM 2-ROW RUSSIAN BAR (y = 384 .. gfx.HEIGHT-1) ===
local function drawBottomBar(state, W, H)
	local barY = sim.YRES
	local barH = max(40, H - barY)
	fillRect(0, barY, W, barH, C.panelBg)
	gfx.drawLine(0, barY, W - 1, barY, C.borderHi[1], C.borderHi[2], C.borderHi[3], 255)

	local r1Y = barY + 2
	local r1H = 18

	-- Active LMB & RMB tools
	local okL, lIdent = pcall(ui.activeTool, 0)
	local okR, rIdent = pcall(ui.activeTool, 1)
	local lItem = data.getItemByTool(okL and lIdent or nil)
	local rItem = data.getItemByTool(okR and rIdent or nil)

	local lName = lItem and lItem.ru or (okL and tostring(lIdent):gsub("^DEFAULT_%w+_", "") or "?")
	local rName = rItem and rItem.ru or (okR and tostring(rIdent):gsub("^DEFAULT_%w+_", "") or "Ластик")

	-- LMB badge (x=2, w=88)
	local lHov = addHitbox(state, 2, r1Y, 88, r1H, "open_catalog_lmb", nil, "Левая кнопка (ЛКМ): " .. lName .. " - выбрать")
	fillRect(2, r1Y, 88, r1H, lHov and C.btnHover or C.cardBg)
	drawRect(2, r1Y, 88, r1H, C.lmb)
	icons.drawIcon(lItem and lItem.icon or "tpl_powder", 4, r1Y + 2, 1, lItem and lItem.color)
	drawText(20, r1Y + 5, utf8.utf8Truncate(lName, 67), C.text)

	-- RMB badge (x=92, w=84)
	local rHov = addHitbox(state, 92, r1Y, 84, r1H, "open_catalog_rmb", nil, "Правая кнопка (ПКМ): " .. rName .. " - выбрать")
	fillRect(92, r1Y, 84, r1H, rHov and C.btnHover or C.cardBg)
	drawRect(92, r1Y, 84, r1H, C.rmb)
	icons.drawIcon(rItem and rItem.icon or "eraser", 94, r1Y + 2, 1, rItem and rItem.color)
	drawText(110, r1Y + 5, utf8.utf8Truncate(rName, 63), C.text)

	-- [Каталог] (x=178, w=56)
	local catOpenHov = addHitbox(state, 178, r1Y, 56, r1H, "toggle_catalog", nil, "Открыть каталог элементов (E)")
	fillRect(178, r1Y, 56, r1H, state.catalogOpen and C.btnActive or (catOpenHov and C.btnHover or C.btnBg))
	drawRect(178, r1Y, 56, r1H, state.catalogOpen and C.lmb or C.border)
	icons.drawIcon("ui_catalog", 181, r1Y + 3, 1)
	drawText(195, r1Y + 5, "Каталог", C.text)

	-- [Поиск] (x=236, w=46)
	local searchHov = addHitbox(state, 236, r1Y, 46, r1H, "open_search", nil, "Поиск элемента по названию")
	fillRect(236, r1Y, 46, r1H, searchHov and C.btnHover or C.btnBg)
	drawRect(236, r1Y, 46, r1H, C.border)
	icons.drawIcon("ui_search", 239, r1Y + 3, 1)
	drawText(253, r1Y + 5, "Поиск", C.text)

	-- Brush shape + size group (x=284 .. 353)
	local brushTip, brushIcon = getBrushNameAndIcon()
	local bShapeHov = addHitbox(state, 284, r1Y, 18, r1H, "brush_shape", nil, brushTip)
	fillRect(284, r1Y, 18, r1H, bShapeHov and C.btnHover or C.btnBg)
	drawRect(284, r1Y, 18, r1H, C.border)
	icons.drawIcon(brushIcon, 287, r1Y + 3, 1)

	local bMinusHov = addHitbox(state, 303, r1Y, 14, r1H, "brush_dec", nil, "Уменьшить размер кисти ([)")
	fillRect(303, r1Y, 14, r1H, bMinusHov and C.btnHover or C.btnBg)
	drawRect(303, r1Y, 14, r1H, C.border)
	drawText(308, r1Y + 5, "-", C.text)

	local okBr, brx = pcall(ui.brushRadius)
	local brText = tostring((okBr and brx) or 4)
	fillRect(317, r1Y, 22, r1H, C.inputBg)
	drawRect(317, r1Y, 22, r1H, C.border)
	drawText(317 + floor((22 - gfx.textSize(brText)) / 2), r1Y + 5, brText, C.gold)

	local bPlusHov = addHitbox(state, 339, r1Y, 14, r1H, "brush_inc", nil, "Увеличить размер кисти (])")
	fillRect(339, r1Y, 14, r1H, bPlusHov and C.btnHover or C.btnBg)
	drawRect(339, r1Y, 14, r1H, C.border)
	drawText(343, r1Y + 5, "+", C.text)

	-- Play/Pause (x=356, w=46)
	local okP, paused = pcall(sim.paused)
	paused = okP and paused
	local pHov = addHitbox(state, 356, r1Y, 46, r1H, "toggle_pause", nil, paused and "Продолжить (Пробел)" or "Пауза (Пробел)")
	fillRect(356, r1Y, 46, r1H, paused and {146, 64, 14, 255} or (pHov and C.btnHover or C.btnBg))
	drawRect(356, r1Y, 46, r1H, paused and C.rmb or C.border)
	icons.drawIcon(paused and "ui_play" or "ui_pause", 358, r1Y + 3, 1)
	drawText(371, r1Y + 5, paused and "Пуск" or "Пауза", C.text)

	-- Step (x=404, w=18)
	local sHov = addHitbox(state, 404, r1Y, 18, r1H, "step_frame", nil, "Следующий кадр (F)")
	fillRect(404, r1Y, 18, r1H, sHov and C.btnHover or C.btnBg)
	drawRect(404, r1Y, 18, r1H, C.border)
	icons.drawIcon("ui_step", 407, r1Y + 3, 1)

	-- Undo (x=424, w=18)
	local uHov = addHitbox(state, 424, r1Y, 18, r1H, "undo", nil, "Отменить действие (Ctrl+Z)")
	fillRect(424, r1Y, 18, r1H, uHov and C.btnHover or C.btnBg)
	drawRect(424, r1Y, 18, r1H, C.border)
	icons.drawIcon("ui_undo", 427, r1Y + 3, 1)

	-- Clear (x=444, w=18)
	local cHov = addHitbox(state, 444, r1Y, 18, r1H, "popup_clear", nil, "Очистить весь экран")
	fillRect(444, r1Y, 18, r1H, cHov and C.redBg or C.btnBg)
	drawRect(444, r1Y, 18, r1H, cHov and C.red or C.border)
	icons.drawIcon("ui_clear", 447, r1Y + 3, 1)

	-- View (x=464, w=38)
	local vOpen = state.popup == "view"
	local vHov = addHitbox(state, 464, r1Y, 38, r1H, "popup_view", nil, "Режимы вида: огонь, тепловизор, давление...")
	fillRect(464, r1Y, 38, r1H, vOpen and C.btnActive or (vHov and C.btnHover or C.btnBg))
	drawRect(464, r1Y, 38, r1H, vOpen and C.lmb or C.border)
	icons.drawIcon("ui_eye", 466, r1Y + 3, 1)
	drawText(480, r1Y + 5, "Вид", C.text)

	-- Physics (x=504, w=52)
	local phOpen = state.popup == "physics"
	local phHov = addHitbox(state, 504, r1Y, 52, r1H, "popup_physics", nil, "Настройки физики: тепло, гравитация, воздух")
	fillRect(504, r1Y, 52, r1H, phOpen and C.btnActive or (phHov and C.btnHover or C.btnBg))
	drawRect(504, r1Y, 52, r1H, phOpen and C.lmb or C.border)
	icons.drawIcon("ui_physics", 506, r1Y + 3, 1)
	drawText(520, r1Y + 5, "Физика", C.text)

	-- Help / Scenes (x=558, w=69)
	local hOpen = state.popup == "help"
	local hW = max(66, W - 560)
	local hHov = addHitbox(state, 558, r1Y, hW, r1H, "popup_help", nil, "Готовые опыты и подсказки по управлению")
	fillRect(558, r1Y, hW, r1H, hOpen and C.btnActive or (hHov and C.btnHover or C.btnBg))
	drawRect(558, r1Y, hW, r1H, hOpen and C.gold or C.border)
	icons.drawIcon("ui_help", 561, r1Y + 3, 1)
	drawText(575, r1Y + 5, "Опыты/?", C.text)

	-- Row 2: 12 Russian category tabs (y = barY + 22, h = 16)
	local r2Y = barY + 22
	local r2H = 16
	local numCats = #data.CATEGORIES
	local gap = 2
	local tabW = floor((W - 6 - (numCats - 1) * gap) / numCats)
	local curX = 3
	for _, cat in ipairs(data.CATEGORIES) do
		local isAct = state.catalogOpen and state.activeCat == cat.id and (state.searchText == "")
		local hov = addHitbox(state, curX, r2Y, tabW, r2H, "cat_tab", cat.id, cat.name)
		fillRect(curX, r2Y, tabW, r2H, isAct and C.btnActive or (hov and C.btnHover or C.cardBg))
		drawRect(curX, r2Y, tabW, r2H, isAct and cat.color or C.border)
		-- Color dot + short Russian label
		fillRect(curX + 3, r2Y + 5, 5, 6, cat.color)
		local tw = gfx.textSize(cat.short)
		local tx = curX + 9 + floor((tabW - 11 - tw) / 2)
		if tx < curX + 9 then tx = curX + 9 end
		drawText(tx, r2Y + 4, cat.short, isAct and C.text or C.textSoft)
		curX = curX + tabW + gap
	end
end

-- === VISUAL ELEMENT CATALOG OVERLAY ===
local function drawCatalog(state)
	if not state.catalogOpen then return end

	local ox, oy, ow, oh = 10, 20, 594, 360
	fillRect(ox, oy, ow, oh, C.panelBg2)
	drawRect(ox, oy, ow, oh, C.borderHi)

	-- Consume all background clicks inside catalog box
	addHitbox(state, ox, oy, ow, oh, "catalog_bg", nil, nil)

	local items = M.getFilteredItems(state)
	local activeCatObj = data.CATEGORIES[1]
	for _, c in ipairs(data.CATEGORIES) do
		if c.id == state.activeCat then activeCatObj = c break end
	end

	-- Header bar (y = 24..46)
	local isSearching = (state.searchText ~= "")
	icons.drawIcon(isSearching and "ui_search" or activeCatObj.icon, ox + 8, oy + 7, 1)
	local titleText = isSearching
		and string.format("Поиск (%d)", #items)
		or string.format("%s (%d)", activeCatObj.name, #items)
	drawText(ox + 26, oy + 10, utf8.utf8Truncate(titleText, 180), C.text)

	-- Search box (x = 220..460, y = 25..45)
	local sbx, sby, sbw, sbh = ox + 210, oy + 5, 240, 20
	local sbHov = addHitbox(state, sbx, sby, sbw, sbh, "focus_search", nil, "Нажмите для ввода (русский или английский)")
	fillRect(sbx, sby, sbw, sbh, C.inputBg)
	drawRect(sbx, sby, sbw, sbh, state.searchFocused and C.lmb or (sbHov and C.borderHi or C.border))
	icons.drawIcon("ui_search", sbx + 4, sby + 4, 1)

	local qText = state.searchText or ""
	local textX = sbx + 20
	if qText == "" and not state.searchFocused then
		drawText(textX, sby + 6, "Поиск (напр: вода, tnt)...", C.textMuted)
	else
		local dispQ = utf8.utf8Truncate(qText, sbw - 42)
		drawText(textX, sby + 6, dispQ, C.text)
		if state.searchFocused and (socket.getTime() % 1 < 0.55) then
			local curX = textX + gfx.textSize(dispQ) + 1
			fillRect(curX, sby + 4, 1, 12, C.lmb)
		end
	end

	if qText ~= "" then
		local clrX, clrY = sbx + sbw - 17, sby + 2
		local clrHov = addHitbox(state, clrX, clrY, 15, 16, "clear_search", nil, "Очистить поиск")
		fillRect(clrX, clrY, 15, 16, clrHov and C.btnHover or C.btnBg)
		drawText(clrX + 5, clrY + 4, "x", C.text)
	end

	-- Auto-close toggle (x = 468..574, y = 25..45)
	local acx, acy, acw, ach = ox + 458, oy + 5, 108, 20
	local acHov = addHitbox(state, acx, acy, acw, ach, "toggle_autoclose", nil, "Закрывать каталог сразу после выбора")
	fillRect(acx, acy, acw, ach, acHov and C.btnHover or C.btnBg)
	drawRect(acx, acy, acw, ach, state.autoCloseCatalog and C.green or C.border)
	fillRect(acx + 5, acy + 5, 10, 10, state.autoCloseCatalog and C.greenBg or C.inputBg)
	drawRect(acx + 5, acy + 5, 10, 10, state.autoCloseCatalog and C.green or C.border)
	if state.autoCloseCatalog then
		drawText(acx + 7, acy + 6, "v", C.green)
	end
	drawText(acx + 19, acy + 6, "Автозакрытие", C.textSoft)

	-- Close [X] button (x = 580..600, y = 25..45)
	local clx, cly = ox + ow - 24, oy + 5
	local clHov = addHitbox(state, clx, cly, 20, 20, "close_catalog", nil, "Закрыть каталог (Esc)")
	fillRect(clx, cly, 20, 20, clHov and C.redBg or C.btnBg)
	drawRect(clx, cly, 20, 20, clHov and C.red or C.border)
	icons.drawIcon("ui_close", clx + 4, cly + 4, 1)

	-- Scrollable Picture Grid (6 cols x 5 rows)
	local gx, gy, gw, gh = ox + 4, oy + 30, 572, 278
	local cols = 6
	local cardW, cardH = 91, 52
	local gapX, gapY = 4, 4
	local totalRows = floor((#items + cols - 1) / cols)
	local rowStep = cardH + gapY
	local contentH = max(gh, totalRows * rowStep - gapY)
	local maxScroll = max(0, contentH - gh)
	if state.catalogScroll > maxScroll then state.catalogScroll = maxScroll end
	if state.catalogScroll < 0 then state.catalogScroll = 0 end

	local okL, lIdent = pcall(ui.activeTool, 0)
	local okR, rIdent = pcall(ui.activeTool, 1)
	local lTool = okL and lIdent or nil
	local rTool = okR and rIdent or nil

	local hoveredItem = nil
	gfx.setClipRect(gx, gy, gw, gh)

	if #items == 0 then
		local emptyMsg = "Ничего не найдено по запросу \"" .. (state.searchText or "") .. "\""
		drawText(gx + floor((gw - gfx.textSize(emptyMsg)) / 2), gy + 120, emptyMsg, C.textMuted)
	else
		local startX = gx + 3
		for idx, item in ipairs(items) do
			local zero = idx - 1
			local col = zero % cols
			local row = floor(zero / cols)
			local cx = startX + col * (cardW + gapX)
			local cy = gy + row * rowStep - state.catalogScroll

			if cy + cardH >= gy and cy <= gy + gh then
				local inGrid = ptInRect(state.mouseX, state.mouseY, gx, gy, gw, gh)
				local hov = inGrid and ptInRect(state.mouseX, state.mouseY, cx, cy, cardW, cardH)
				if hov then
					hoveredItem = item
					state.hitboxes[#state.hitboxes + 1] = {
						x = max(gx, cx), y = max(gy, cy),
						w = min(gx + gw, cx + cardW) - max(gx, cx),
						h = min(gy + gh, cy + cardH) - max(gy, cy),
						kind = "pick_item",
						payload = item,
					}
				elseif inGrid then
					-- Still register clipped hitbox even if not currently hovered
					state.hitboxes[#state.hitboxes + 1] = {
						x = max(gx, cx), y = max(gy, cy),
						w = min(gx + gw, cx + cardW) - max(gx, cx),
						h = min(gy + gh, cy + cardH) - max(gy, cy),
						kind = "pick_item",
						payload = item,
					}
				end

				local isL = (item.ident == lTool)
				local isR = (item.ident == rTool)
				fillRect(cx, cy, cardW, cardH, hov and C.cardHover or C.cardBg)

				if isL and isR then
					drawRect(cx, cy, cardW, cardH, C.lmb)
					drawRect(cx + 1, cy + 1, cardW - 2, cardH - 2, C.rmb)
				elseif isL then
					drawRect(cx, cy, cardW, cardH, C.lmb)
				elseif isR then
					drawRect(cx, cy, cardW, cardH, C.rmb)
				elseif hov then
					drawRect(cx, cy, cardW, cardH, C.borderHi)
				else
					drawRect(cx, cy, cardW, cardH, C.border)
				end

				if isL then
					fillRect(cx + 2, cy + 2, 10, 10, C.lmb)
					drawText(cx + 4, cy + 3, "Л", {12, 18, 28, 255})
				end
				if isR then
					fillRect(cx + cardW - 12, cy + 2, 10, 10, C.rmb)
					drawText(cx + cardW - 10, cy + 3, "П", {12, 18, 28, 255})
				end

				-- 28x28 pixel-art picture centered on card
				icons.drawIcon(item.icon, cx + 31, cy + 5, 2, item.color)

				-- Centered Russian name
				local label = utf8.utf8Truncate(item.ru, cardW - 6)
				local lw = gfx.textSize(label)
				drawText(cx + floor((cardW - lw) / 2), cy + 38, label, C.text)
			end
		end
	end

	gfx.setClipRect(0, 0, gfx.WIDTH, gfx.HEIGHT)

	-- Scrollbar on right of grid
	local srx, sry, srw, srh = ox + ow - 13, gy, 8, gh
	fillRect(srx, sry, srw, srh, C.inputBg)
	drawRect(srx, sry, srw, srh, C.border)
	if maxScroll > 0 then
		local thumbH = max(24, floor(gh * gh / contentH))
		local thumbY = sry + floor((srh - thumbH) * (state.catalogScroll / maxScroll))
		local sbTrackHov = addHitbox(state, srx - 2, sry, srw + 4, srh, "catalog_scroll", { sry = sry, srh = srh, maxScroll = maxScroll }, nil)
		fillRect(srx + 1, thumbY, srw - 2, thumbH, (sbTrackHov or state.scrollDragging) and C.lmb or C.borderHi)
	end
	state.catalogMaxScroll = maxScroll

	-- Description Footer (y = 332..377)
	local fy = oy + oh - 46
	fillRect(ox + 4, fy, ow - 8, 42, C.panelBg)
	drawRect(ox + 4, fy, ow - 8, 42, C.border)

	local previewItem = hoveredItem or data.getItemByTool(lTool) or items[1]
	if previewItem then
		icons.drawIcon(previewItem.icon, ox + 11, fy + 7, 2, previewItem.color)
		local headTitle = previewItem.ru
		local titleW = gfx.textSize(headTitle)
		drawText(ox + 46, fy + 5, headTitle, C.text)
		local codeStr = " (" .. (previewItem.code or "") .. ")"
		drawText(ox + 46 + titleW, fy + 5, codeStr, C.gold)

		local hint = "ЛКМ - левая | ПКМ - правая"
		drawText(ox + ow - 12 - gfx.textSize(hint), fy + 5, hint, C.textMuted)

		local lines = utf8.utf8Wrap(previewItem.desc, ow - 60, 2)
		for li = 1, #lines do
			drawText(ox + 46, fy + 17 + (li - 1) * 11, lines[li], C.textSoft)
		end
	end
end

-- === POPUPS ===
local function drawPopups(state)
	local p = state.popup
	if not p then return end

	if p == "view" then
		local px, py, pw, ph = 368, 122, 234, 258
		fillRect(px, py, pw, ph, C.panelBg2)
		drawRect(px, py, pw, ph, C.borderHi)
		addHitbox(state, px, py, pw, ph, "popup_bg", nil, nil)

		drawText(px + 10, py + 8, "Вид отображения", C.text)
		local clH = addHitbox(state, px + pw - 20, py + 4, 16, 16, "close_popup", nil, nil)
		fillRect(px + pw - 20, py + 4, 16, 16, clH and C.redBg or C.btnBg)
		drawText(px + pw - 15, py + 8, "x", C.text)

		local y = py + 25
		for _, vm in ipairs(M.VIEW_MODES) do
			local active = (state.viewModeId == vm.id)
			local hov = addHitbox(state, px + 8, y, pw - 16, 20, "set_view_mode", vm, nil)
			fillRect(px + 8, y, pw - 16, 20, active and C.btnActive or (hov and C.btnHover or C.cardBg))
			drawRect(px + 8, y, pw - 16, 20, active and C.lmb or C.border)
			fillRect(px + 14, y + 6, 7, 8, active and C.green or C.border)
			drawText(px + 26, y + 6, vm.name, C.text)
			y = y + 22
		end

		gfx.drawLine(px + 8, y + 1, px + pw - 9, y + 1, C.border[1], C.border[2], C.border[3], 255)
		y = y + 5

		local okG, gridV = pcall(ren.grid)
		local okD, decoV = pcall(ren.decorations)
		local okDb, dbgV = pcall(ren.debugHud)
		local toggles = {
			{ key = "grid", label = "Сетка (G)", on = okG and gridV and gridV > 0 },
			{ key = "deco", label = "Украшения (Декор)", on = okD and decoV and true or false },
			{ key = "debug", label = "Отладка (D)", on = okDb and dbgV and true or false },
		}
		for _, tg in ipairs(toggles) do
			local hov = addHitbox(state, px + 8, y, pw - 16, 16, "toggle_view_opt", tg.key, nil)
			fillRect(px + 8, y, pw - 16, 16, hov and C.btnHover or C.cardBg)
			drawRect(px + 8, y, pw - 16, 16, tg.on and C.green or C.border)
			drawText(px + 14, y + 4, tg.label, C.text)
			local st = tg.on and "ВКЛ" or "ВЫКЛ"
			drawText(px + pw - 16 - gfx.textSize(st), y + 4, st, tg.on and C.green or C.textMuted)
			y = y + 18
		end

	elseif p == "physics" then
		local px, py, pw, ph = 354, 146, 250, 234
		fillRect(px, py, pw, ph, C.panelBg2)
		drawRect(px, py, pw, ph, C.borderHi)
		addHitbox(state, px, py, pw, ph, "popup_bg", nil, nil)

		drawText(px + 10, py + 8, "Физика симуляции", C.text)
		local clH = addHitbox(state, px + pw - 20, py + 4, 16, 16, "close_popup", nil, nil)
		fillRect(px + pw - 20, py + 4, 16, 16, clH and C.redBg or C.btnBg)
		drawText(px + pw - 15, py + 8, "x", C.text)

		local okH, hSim = pcall(sim.heatSim)
		local okAH, ahSim = pcall(sim.ambientHeatSim)
		local okNG, ngSim = pcall(sim.newtonianGravity)
		local okWE, weSim = pcall(sim.waterEqualization)

		local boolOpts = {
			{ key = "heat", label = "Тепло (теплопроводность)", on = okH and hSim and true or false },
			{ key = "ambheat", label = "Тепло воздуха (U)", on = okAH and ahSim and true or false },
			{ key = "newt", label = "Ньютон. гравитация (N)", on = okNG and (ngSim == true or ngSim == 1) },
			{ key = "water", label = "Выравнивание воды", on = okWE and (weSim == true or weSim == 1) },
		}

		local y = py + 26
		for _, op in ipairs(boolOpts) do
			local hov = addHitbox(state, px + 8, y, pw - 16, 20, "toggle_phys", op.key, nil)
			fillRect(px + 8, y, pw - 16, 20, hov and C.btnHover or C.cardBg)
			drawRect(px + 8, y, pw - 16, 20, op.on and C.green or C.border)
			drawText(px + 14, y + 6, op.label, C.text)
			local st = op.on and "ВКЛ" or "ВЫКЛ"
			fillRect(px + pw - 46, y + 3, 34, 14, op.on and C.greenBg or C.btnBg)
			drawText(px + pw - 43, y + 6, st, op.on and C.green or C.textMuted)
			y = y + 23
		end

		local okGM, gMode = pcall(sim.gravityMode)
		local okAM, aMode = pcall(sim.airMode)
		local okEM, eMode = pcall(sim.edgeMode)
		local gravNames = { [0] = "Вниз", [1] = "Нет", [2] = "К центру", [3] = "Своя" }
		local airNames  = { [0] = "Обычный", [1] = "Без давл.", [2] = "Без скор.", [3] = "Выкл", [4] = "Заморож." }
		local edgeNames = { [0] = "Пустота", [1] = "Стены", [2] = "Замкнутый" }

		local cycles = {
			{ key = "grav", label = "Гравитация (W):", val = gravNames[okGM and gMode or 0] or "Вниз" },
			{ key = "air",  label = "Воздух (Y):",     val = airNames[okAM and aMode or 0] or "Обычный" },
			{ key = "edge", label = "Границы (Ctrl+E):", val = edgeNames[okEM and eMode or 1] or "Стены" },
		}
		for _, cyc in ipairs(cycles) do
			local hov = addHitbox(state, px + 8, y, pw - 16, 20, "cycle_phys", cyc.key, "Нажмите чтобы переключить")
			fillRect(px + 8, y, pw - 16, 20, hov and C.btnHover or C.cardBg)
			drawRect(px + 8, y, pw - 16, 20, C.border)
			drawText(px + 14, y + 6, cyc.label, C.textSoft)
			drawText(px + pw - 14 - gfx.textSize(cyc.val), y + 6, cyc.val, C.gold)
			y = y + 23
		end

		-- Reset buttons row
		local rBtns = {
			{ key = "reset_p", label = "Сброс давл.", w = 74 },
			{ key = "reset_t", label = "Сброс темп.", w = 74 },
			{ key = "reset_s", label = "Сброс искр", w = 74 },
		}
		local rx = px + 8
		for _, rb in ipairs(rBtns) do
			local hov = addHitbox(state, rx, y + 4, rb.w, 22, "reset_phys", rb.key, nil)
			fillRect(rx, y + 4, rb.w, 22, hov and C.btnHover or C.btnBg)
			drawRect(rx, y + 4, rb.w, 22, C.borderHi)
			drawText(rx + floor((rb.w - gfx.textSize(rb.label)) / 2), y + 11, rb.label, C.text)
			rx = rx + rb.w + 6
		end

	elseif p == "help" then
		local px, py, pw, ph = 54, 114, 504, 266
		fillRect(px, py, pw, ph, C.panelBg2)
		drawRect(px, py, pw, ph, C.borderHi)
		addHitbox(state, px, py, pw, ph, "popup_bg", nil, nil)

		icons.drawIcon("ui_help", px + 10, py + 7, 1)
		drawText(px + 28, py + 9, "Опыты и управление", C.text)
		local clH = addHitbox(state, px + pw - 24, py + 5, 18, 18, "close_popup", nil, nil)
		fillRect(px + pw - 24, py + 5, 18, 18, clH and C.redBg or C.btnBg)
		icons.drawIcon("ui_close", px + pw - 21, py + 8, 1)

		-- Left column: Russian controls cheat sheet
		local lx, ly = px + 10, py + 30
		fillRect(lx, ly, 232, 226, C.panelBg)
		drawRect(lx, ly, 232, 226, C.border)
		drawText(lx + 8, ly + 7, "Как играть:", C.gold)

		local tips = {
			{ "ЛКМ", "Рисовать выбранным" },
			{ "ПКМ", "Стирать (или 2-й эл.)" },
			{ "Колесо", "Размер кисти (или [ ])" },
			{ "TAB", "Форма кисти" },
			{ "Пробел", "Пауза / Пуск" },
			{ "F", "Один шаг вперёд" },
			{ "E", "Каталог и поиск" },
			{ "Средн. кл.", "Пипетка с экрана" },
			{ "Ctrl + Z", "Отменить действие" },
			{ "Z", "Увеличение (лупа)" },
			{ "Shift+тянуть", "Ровная линия" },
			{ "Ctrl+тянуть", "Прямоугольник" },
			{ "F9", "Обычный вид / Русский" },
		}
		local ty = ly + 24
		for _, t in ipairs(tips) do
			drawText(lx + 8, ty, t[1], C.lmb)
			drawText(lx + 76, ty, t[2], C.textSoft)
			ty = ty + 14
		end

		-- Right column: 4 one-click starter experiments
		local rx, ry = px + 250, py + 30
		fillRect(rx, ry, 244, 226, C.panelBg)
		drawRect(rx, ry, 244, 226, C.border)
		drawText(rx + 8, ry + 7, "Готовые опыты (нажмите!):", C.gold)

		local sy = ry + 24
		for _, sc in ipairs(scenes.LIST) do
			local hov = addHitbox(state, rx + 8, sy, 228, 40, "run_scene", sc, nil)
			fillRect(rx + 8, sy, 228, 40, hov and C.cardHover or C.cardBg)
			drawRect(rx + 8, sy, 228, 40, hov and sc.color or C.border)
			icons.drawIcon(sc.icon, rx + 13, sy + 6, 2)
			drawText(rx + 46, sy + 6, sc.name, C.text)
			local slines = utf8.utf8Wrap(sc.desc, 184, 2)
			for i = 1, #slines do
				drawText(rx + 46, sy + 18 + (i - 1) * 10, slines[i], C.textMuted)
			end
			sy = sy + 44
		end

		local vanH = addHitbox(state, rx + 8, sy + 2, 228, 22, "toggle_ru", nil, "Временно вернуть меню TPT для онлайн-сейвов")
		fillRect(rx + 8, sy + 2, 228, 22, vanH and C.btnHover or C.btnBg)
		drawRect(rx + 8, sy + 2, 228, 22, C.lmb)
		local vText = "Оригинальный интерфейс TPT (F9)"
		drawText(rx + 8 + floor((228 - gfx.textSize(vText)) / 2), sy + 9, vText, C.lmb)

	elseif p == "clear" then
		local px, py, pw, ph = 330, 304, 220, 76
		fillRect(px, py, pw, ph, C.panelBg2)
		drawRect(px, py, pw, ph, C.red)
		addHitbox(state, px, py, pw, ph, "popup_bg", nil, nil)

		local msg = "Очистить весь экран?"
		drawText(px + floor((pw - gfx.textSize(msg)) / 2), py + 14, msg, C.text)

		local yHov = addHitbox(state, px + 14, py + 38, 94, 26, "confirm_clear", nil, nil)
		fillRect(px + 14, py + 38, 94, 26, yHov and C.red or C.redBg)
		drawRect(px + 14, py + 38, 94, 26, C.red)
		drawText(px + 14 + floor((94 - gfx.textSize("Да, очистить")) / 2), py + 47, "Да, очистить", C.text)

		local nHov = addHitbox(state, px + 114, py + 38, 92, 26, "close_popup", nil, nil)
		fillRect(px + 114, py + 38, 92, 26, nHov and C.btnHover or C.btnBg)
		drawRect(px + 114, py + 38, 92, 26, C.borderHi)
		drawText(px + 114 + floor((92 - gfx.textSize("Отмена")) / 2), py + 47, "Отмена", C.text)
	end
end

-- === FLOATING HOVER TOOLTIP (clamped cleanly inside window) ===
local function drawTooltip(state, W, H)
	if not state.hoverTooltip or state.hoverTooltip == "" then return end
	local txt = state.hoverTooltip
	local tw = gfx.textSize(txt) + 12
	local th = 16
	local tx = state.mouseX + 10
	local ty = state.mouseY - 22

	if tx + tw > W - 4 then tx = W - tw - 4 end
	if tx < 4 then tx = 4 end
	if ty < 4 then ty = state.mouseY + 14 end
	if ty + th > H - 4 then ty = H - th - 4 end

	fillRect(tx, ty, tw, th, C.tooltipBg)
	drawRect(tx, ty, tw, th, C.borderHi)
	drawText(tx + 6, ty + 4, txt, C.text)
end

function M.draw(state)
	local W = gfx.WIDTH or 629
	local H = gfx.HEIGHT or 424
	state.hitboxes = {}

	if not state.enabled then
		-- Tiny unobtrusive [RU: F9] badge at bottom-right corner to restore Russian UI
		local bx, by, bw, bh = sim.XRES - 54, 4, 50, 16
		local hov = addHitbox(state, bx, by, bw, bh, "toggle_ru", nil, "Включить русский интерфейс (F9)")
		fillRect(bx, by, bw, bh, hov and C.btnHover or C.hudBg)
		drawRect(bx, by, bw, bh, C.lmb)
		drawText(bx + 7, by + 4, "RU: F9", C.lmb)
		return
	end

	drawHud(state)
	drawRightStrip(state, W)
	drawBottomBar(state, W, H)
	drawCatalog(state)
	drawPopups(state)

	-- Resolve hovered tooltip from highest-priority hitbox under cursor
	state.hoverTooltip = nil
	for i = #state.hitboxes, 1, -1 do
		local hb = state.hitboxes[i]
		if ptInRect(state.mouseX, state.mouseY, hb.x, hb.y, hb.w, hb.h) then
			if hb.tooltip then
				state.hoverTooltip = hb.tooltip
			end
			break
		end
	end

	drawTooltip(state, W, H)
end

return M
