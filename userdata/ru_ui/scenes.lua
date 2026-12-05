-- 4 one-click starter experiments in Russian for The Powder Toy v100.1
local M = {}

local floor = math.floor
local abs = math.abs
local max = math.max
local min = math.min

local function safePt(key)
	if elem and elem[key] then return elem[key] end
	return nil
end

local function put(x, y, pt, tempK, life, ctype)
	if not pt then return nil end
	x = floor(x)
	y = floor(y)
	if x < 4 or x >= sim.XRES - 4 or y < 4 or y >= sim.YRES - 4 then return nil end
	local ok, id = pcall(sim.partCreate, -3, x, y, pt)
	if ok and id and id >= 0 then
		if tempK then pcall(sim.partProperty, id, "temp", tempK) end
		if life then pcall(sim.partProperty, id, "life", life) end
		if ctype then pcall(sim.partProperty, id, "ctype", ctype) end
		return id
	end
	return nil
end

local function box(x1, y1, x2, y2, pt, tempK, life)
	if not pt then return end
	if x1 > x2 then x1, x2 = x2, x1 end
	if y1 > y2 then y1, y2 = y2, y1 end
	for y = y1, y2 do
		for x = x1, x2 do
			put(x, y, pt, tempK, life)
		end
	end
end

local function hollowBox(x1, y1, x2, y2, thick, pt)
	box(x1, y1, x2, y1 + thick - 1, pt)
	box(x1, y2 - thick + 1, x2, y2, pt)
	box(x1, y1, x1 + thick - 1, y2, pt)
	box(x2 - thick + 1, y1, x2, y2, pt)
end

local function disk(cx, cy, r, pt, tempK)
	if not pt then return end
	local r2 = r * r
	for dy = -r, r do
		for dx = -r, r do
			if dx * dx + dy * dy <= r2 then
				put(cx + dx, cy + dy, pt, tempK)
			end
		end
	end
end

local function line(x1, y1, x2, y2, r, pt, tempK)
	local steps = max(abs(x2 - x1), abs(y2 - y1), 1)
	for i = 0, steps do
		local t = i / steps
		local x = floor(x1 + (x2 - x1) * t + 0.5)
		local y = floor(y1 + (y2 - y1) * t + 0.5)
		if r <= 0 then
			put(x, y, pt, tempK)
		else
			disk(x, y, r, pt, tempK)
		end
	end
end

local function resetWorld(ambHeat)
	sim.clearSim()
	sim.paused(false)
	sim.heatSim(true)
	sim.ambientHeatSim(ambHeat and true or false)
	sim.gravityMode(0)
	sim.airMode(0)
	sim.edgeMode(1) -- Solid edges so creations stay nicely inside
end

M.LIST = {
	{
		id = "volcano",
		name = "Вулкан и озеро",
		desc = "Раскалённая лава кипит в кратере рядом с лесом и водой.",
		icon = "lava",
		color = {249, 115, 22},
		run = function()
			resetWorld(false)
			local PT_ROCK = safePt("DEFAULT_PT_ROCK")
			local PT_BRCK = safePt("DEFAULT_PT_BRCK")
			local PT_LAVA = safePt("DEFAULT_PT_LAVA")
			local PT_WATR = safePt("DEFAULT_PT_WATR")
			local PT_SAND = safePt("DEFAULT_PT_SAND")
			local PT_WOOD = safePt("DEFAULT_PT_WOOD")
			local PT_PLNT = safePt("DEFAULT_PT_PLNT")
			local PT_FIRE = safePt("DEFAULT_PT_FIRE")

			-- Ground bed & lake basin
			box(8, 340, 600, 376, PT_BRCK)
			box(260, 326, 595, 342, PT_SAND)
			box(290, 290, 585, 325, PT_WATR, 293.15)

			-- Volcano cone made of rock & brick walls
			for row = 0, 170 do
				local y = 170 + row
				local halfW = floor(22 + row * 0.65)
				local leftX = 165 - halfW
				local rightX = 165 + halfW
				box(leftX, y, leftX + 18, y, PT_ROCK)
				box(rightX - 18, y, rightX, y, PT_ROCK)
			end
			-- Magma chamber + flowing hot lava
			box(144, 185, 186, 339, PT_LAVA, 2400)
			box(135, 250, 195, 339, PT_LAVA, 2500)
			-- Heat burst at bottom to drive eruption
			box(152, 325, 178, 338, PT_FIRE, 3500)

			-- Trees on the right hillside
			for _, tx in ipairs({420, 480, 540}) do
				box(tx - 3, 250, tx + 3, 290, PT_WOOD)
				disk(tx, 240, 18, PT_PLNT)
				disk(tx - 10, 248, 12, PT_PLNT)
				disk(tx + 10, 248, 12, PT_PLNT)
			end
		end,
	},
	{
		id = "fireworks",
		name = "Пиротехника и С-4",
		desc = "Фитиль поджигает порох, динамит, С-4 и залп салютов!",
		icon = "tnt",
		color = {239, 68, 68},
		run = function()
			resetWorld(false)
			local PT_BRCK = safePt("DEFAULT_PT_BRCK")
			local PT_TTAN = safePt("DEFAULT_PT_TTAN")
			local PT_GUNP = safePt("DEFAULT_PT_GUNP")
			local PT_BANG = safePt("DEFAULT_PT_BANG")
			local PT_PLEX = safePt("DEFAULT_PT_PLEX")
			local PT_FIRW = safePt("DEFAULT_PT_FIRW")
			local PT_FUSE = safePt("DEFAULT_PT_FUSE")
			local PT_FIRE = safePt("DEFAULT_PT_FIRE")
			local PT_SAND = safePt("DEFAULT_PT_SAND")

			-- Strong titanium floor & brick bunker walls
			box(20, 352, 590, 372, PT_TTAN)
			box(40, 290, 560, 351, PT_SAND)

			-- Brick bunker housing TNT + C4 + gunpowder
			hollowBox(210, 210, 390, 292, 6, PT_BRCK)
			box(220, 265, 280, 285, PT_GUNP)
			box(285, 248, 335, 285, PT_BANG)
			box(340, 255, 382, 285, PT_PLEX)

			-- Fireworks launch rack on the right
			box(420, 282, 540, 290, PT_TTAN)
			for fx = 435, 525, 18 do
				box(fx - 2, 262, fx + 2, 281, PT_FIRW)
			end

			-- Long burning fuse connecting left spark to bunker and fireworks
			line(70, 286, 218, 280, 2, PT_FUSE)
			line(382, 280, 530, 280, 2, PT_FUSE)
			disk(68, 286, 6, PT_FIRE, 1800)
		end,
	},
	{
		id = "garden",
		name = "Живой сад",
		desc = "Дождь поливает семена на песке - прямо на глазах растут деревья!",
		icon = "seed",
		color = {34, 197, 94},
		run = function()
			resetWorld(false)
			local PT_WOOD = safePt("DEFAULT_PT_WOOD")
			local PT_SAND = safePt("DEFAULT_PT_SAND")
			local PT_SEED = safePt("DEFAULT_PT_SEED")
			local PT_WATR = safePt("DEFAULT_PT_WATR")
			local PT_CLNE = safePt("DEFAULT_PT_CLNE")
			local PT_VOID = safePt("DEFAULT_PT_VOID")
			local PT_GLAS = safePt("DEFAULT_PT_GLAS")

			-- Greenhouse frame
			box(40, 345, 570, 365, PT_WOOD)
			box(40, 120, 50, 345, PT_GLAS)
			box(560, 120, 570, 345, PT_GLAS)

			-- Terraced sand beds
			box(55, 315, 555, 344, PT_SAND)
			box(180, 270, 420, 282, PT_WOOD)
			box(195, 254, 405, 269, PT_SAND)

			-- Sprinkle seeds across both terraces
			for sx = 85, 525, 35 do
				box(sx, 311, sx + 3, 314, PT_SEED)
			end
			for sx = 215, 385, 34 do
				box(sx, 250, sx + 3, 253, PT_SEED)
			end

			-- Gentle rain cloud at top using CLNE + WATR + drain
			box(120, 42, 490, 47, PT_CLNE)
			for rx = 135, 475, 26 do
				put(rx, 49, PT_WATR)
			end
			-- Drain holes along bottom corners
			box(55, 345, 70, 348, PT_VOID)
			box(540, 345, 555, 348, PT_VOID)
		end,
	},
	{
		id = "electro",
		name = "Электро-цех",
		desc = "Батарейка питает лампы, катушку Теслы и управляемый клон.",
		icon = "battery",
		color = {250, 204, 21},
		run = function()
			resetWorld(false)
			local PT_BTRY = safePt("DEFAULT_PT_BTRY")
			local PT_METL = safePt("DEFAULT_PT_METL")
			local PT_PSCN = safePt("DEFAULT_PT_PSCN")
			local PT_LCRY = safePt("DEFAULT_PT_LCRY")
			local PT_TESC = safePt("DEFAULT_PT_TESC")
			local PT_TTAN = safePt("DEFAULT_PT_TTAN")
			local PT_PCLN = safePt("DEFAULT_PT_PCLN")
			local PT_SAND = safePt("DEFAULT_PT_SAND")
			local PT_INSL = safePt("DEFAULT_PT_INSL")

			-- Power station left: Battery -> Metal -> PSCN -> LCRY lamp grid & Tesla coil
			box(50, 180, 74, 210, PT_BTRY)
			box(75, 192, 160, 198, PT_METL)
			box(161, 192, 175, 198, PT_PSCN)

			-- Glowing LCRY lamp frame
			hollowBox(176, 155, 260, 235, 6, PT_LCRY)
			box(195, 175, 240, 215, PT_LCRY)

			-- Tesla arc chamber center
			hollowBox(280, 90, 420, 250, 5, PT_TTAN)
			box(285, 245, 415, 255, PT_INSL)
			box(140, 198, 146, 268, PT_METL)
			box(146, 262, 352, 268, PT_METL)
			box(345, 225, 355, 244, PT_TESC)
			box(347, 245, 353, 262, PT_METL)

			-- Right side: Powered clone fountain activated by PSCN
			box(450, 120, 470, 140, PT_BTRY)
			box(471, 128, 498, 134, PT_METL)
			box(499, 128, 512, 134, PT_PSCN)
			box(513, 124, 545, 138, PT_PCLN)
			box(522, 121, 536, 123, PT_SAND)
			-- Catcher bowl below
			box(475, 325, 580, 334, PT_TTAN)
			box(475, 290, 483, 325, PT_TTAN)
			box(572, 290, 580, 325, PT_TTAN)
		end,
	},
}

return M
