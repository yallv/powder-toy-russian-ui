-- UTF-8 helpers tailored for Russian Cyrillic & Powder Toy bitmap font rendering
local M = {}

local byte = string.byte
local char = string.char
local sub = string.sub
local concat = table.concat

-- Iterates UTF-8 codepoint byte ranges: returns startIdx, endIdx
function M.utf8Next(s, i)
	local b = byte(s, i)
	if not b then return nil end
	local len = 1
	if b >= 240 then
		len = 4
	elseif b >= 224 then
		len = 3
	elseif b >= 192 then
		len = 2
	end
	local j = i + len - 1
	if j > #s then j = #s end
	return i, j
end

-- Lowercases ASCII A-Z, Cyrillic А-Я, and folds Ё/ё -> е for easy search
function M.utf8Lower(s)
	if not s or s == "" then return "" end
	local out = {}
	local i = 1
	local n = #s
	while i <= n do
		local b1 = byte(s, i)
		if b1 >= 65 and b1 <= 90 then
			out[#out + 1] = char(b1 + 32)
			i = i + 1
		elseif b1 == 208 and i < n then
			local b2 = byte(s, i + 1)
			if b2 == 129 then -- Ё -> е
				out[#out + 1] = "\208\181"
			elseif b2 >= 144 and b2 <= 159 then -- А..П -> а..п
				out[#out + 1] = char(208, b2 + 32)
			elseif b2 >= 160 and b2 <= 175 then -- Р..Я -> р..я
				out[#out + 1] = char(209, b2 - 32)
			else
				out[#out + 1] = sub(s, i, i + 1)
			end
			i = i + 2
		elseif b1 == 209 and i < n then
			local b2 = byte(s, i + 1)
			if b2 == 145 then -- ё -> е
				out[#out + 1] = "\208\181"
			else
				out[#out + 1] = sub(s, i, i + 1)
			end
			i = i + 2
		else
			local _, j = M.utf8Next(s, i)
			out[#out + 1] = sub(s, i, j)
			i = j + 1
		end
	end
	return concat(out)
end

-- Removes the last complete UTF-8 codepoint from a string
function M.utf8Backspace(s)
	if not s or #s == 0 then return "" end
	local i = #s
	while i > 1 do
		local b = byte(s, i)
		if b < 128 or b >= 192 then
			break
		end
		i = i - 1
	end
	return sub(s, 1, i - 1)
end

-- Truncates a UTF-8 string cleanly to fit within maxWidth pixels using gfx.textSize
function M.utf8Truncate(s, maxWidth)
	if not s or s == "" then return "" end
	local w = gfx.textSize(s)
	if w <= maxWidth then return s end
	local ell = ".."
	local ellW = gfx.textSize(ell)
	local lastGood = ""
	local i = 1
	local n = #s
	while i <= n do
		local _, j = M.utf8Next(s, i)
		local cand = sub(s, 1, j)
		if gfx.textSize(cand) + ellW > maxWidth then
			break
		end
		lastGood = cand
		i = j + 1
	end
	if lastGood == "" then return ell end
	return lastGood .. ell
end

-- Wraps UTF-8 text by words into at most maxLines lines fitting maxWidth pixels
function M.utf8Wrap(s, maxWidth, maxLines)
	if not s or s == "" then return {} end
	maxLines = maxLines or 2
	local lines = {}
	local cur = ""
	for word in s:gmatch("%S+") do
		local cand = (cur == "") and word or (cur .. " " .. word)
		if gfx.textSize(cand) <= maxWidth then
			cur = cand
		else
			if cur ~= "" then
				lines[#lines + 1] = cur
				if #lines >= maxLines then
					-- Append remaining overflow with truncation on the last line
					local prev = lines[#lines]
					lines[#lines] = M.utf8Truncate(prev .. " " .. word, maxWidth)
					return lines
				end
				cur = word
			else
				lines[#lines + 1] = M.utf8Truncate(word, maxWidth)
				if #lines >= maxLines then
					return lines
				end
				cur = ""
			end
		end
	end
	if cur ~= "" and #lines < maxLines then
		lines[#lines + 1] = cur
	end
	return lines
end

return M
