-- z1 Dashboard / Natro Macro HD True-Color 24-bit Anti-Aliased PNG Report Renderer (v3).
-- Zero pixelation: 24-bit RGB canvas, SDF rounded panels, 4x4 supersampled pie chart,
-- sub-pixel anti-aliased vector curves with gradient fills, 16-level AA Lato typography,
-- soft-outlined badges, per-icon RGBA Bilinear icons, and fast Fixed-Huffman DEFLATE PNG output.
-- Runs cleanly in Roblox Luau (buffer + task.wait) and standalone luau.exe.
return function(config, glyphs, icons, p, seconds, series, yieldOverride)
	local floor, round, ceil, max, min, abs, sqrt = math.floor, math.round, math.ceil, math.max, math.min, math.abs, math.sqrt
	local clamp = math.clamp
	local osClock = os.clock
	local bufReadu8, bufWriteu8, bufReadu32, bufCopy, bufReadstr = buffer.readu8, buffer.writeu8, buffer.readu32, buffer.copy, buffer.readstring
	local yieldFn = type(yieldOverride) == "function" and yieldOverride or (type(task) == "table" and type(task.wait) == "function" and task.wait) or nil
	local sliceStart = osClock()
	local function maybeYield()
		if yieldFn and (osClock() - sliceStart) >= 0.003 then
			yieldFn()
			sliceStart = osClock()
		end
	end

	local span = max(10, floor(tonumber(seconds) or 3600))
	local nowTs = tonumber(p.time) or os.time()
	local startTs = nowTs - span
	local extra = (series and series.extra) or {}
	local ratesMap = (series and series.rates) or {}
	local currentHoney = (series and tonumber(series.current)) or 0
	local bv = p.buff_values or {}
	local sbv = p.static_buff_values or {}

	-- True 24-bit RGB color palette (calm, soft report palette; no 256-color quantization)
	local function hexRgb(hex, fallback)
		local n = type(hex) == "string" and tonumber(hex:sub(2), 16) or fallback or 0x888888
		return { floor(n / 65536) % 256, floor(n / 256) % 256, n % 256 }
	end
	local function intRgb(n)
		return { floor(n / 65536) % 256, floor(n / 256) % 256, n % 256 }
	end
	local function lerpRgb(a, b, t)
		local u = 1 - t
		return {
			round(a[1] * u + b[1] * t),
			round(a[2] * u + b[2] * t),
			round(a[3] * u + b[3] * t),
		}
	end

	local C = {}
	do
		local DEFAULT_HEX = {
			bg = "#0f1115", card = "#161920", border = "#252a35", inner = "#1d212b",
			plot = "#12151b", plotDim = "#181c24", grid = "#222733",
			white = "#f3f5f8", ink = "#d4d8e1", muted = "#949ba8", dim = "#6b7280",
			green = "#6bd47d", greenBright = "#86df84", slate = "#7b8c9f",
			gold = "#e5b855", khaki = "#c8b56c", blue = "#5da6e8",
			red = "#dc6060", crimson = "#c95a69", pink = "#d686b6",
			purple = "#9d86e6", aqua = "#6ac5d4", orange = "#de924c",
			brown = "#a67950", teal = "#58c28e", black = "#0b0d11",
		}
		local cfgColors = (config and config.colors) or {}
		for k, defHex in pairs(DEFAULT_HEX) do
			C[k] = hexRgb(cfgColors[k] or defHex)
		end
		-- Ensure soft slate-tinted card/bg contrast even if config.json uses older flat dark hexes
		C.badgeBg = lerpRgb(C.card, C.border, 0.55)
		C.divider = lerpRgb(C.card, C.border, 0.72)
	end

	local NECTAR_STYLES = {
		{ name = "Comforting",   darkBg = intRgb(0x2f4356), darkIcon = intRgb(0x496782), fillBg = intRgb(0x5292d4), fillIcon = intRgb(0x96caff) },
		{ name = "Motivating",   darkBg = intRgb(0x40365a), darkIcon = intRgb(0x605287), fillBg = intRgb(0x7c62c2), fillIcon = intRgb(0xbba2f5) },
		{ name = "Satisfying",   darkBg = intRgb(0x573744), darkIcon = intRgb(0x7c4e61), fillBg = intRgb(0xc6648b), fillIcon = intRgb(0xf7a4c5) },
		{ name = "Refreshing",   darkBg = intRgb(0x2b4d39), darkIcon = intRgb(0x427656), fillBg = intRgb(0x4bb070), fillIcon = intRgb(0x8de8ad) },
		{ name = "Invigorating", darkBg = intRgb(0x522c2a), darkIcon = intRgb(0x7a403c), fillBg = intRgb(0xcf5954), fillIcon = intRgb(0xff9d98) },
	}

	-- Safe ASCII byte -> 1-based icon palette index lookup (matches build_icons_v3.ps1 SafeChars)
	local BYTE_TO_IDX = {}
	do
		local idx = 1
		for b = 35, 91 do
			BYTE_TO_IDX[b] = idx
			idx += 1
		end
		for b = 93, 126 do
			BYTE_TO_IDX[b] = idx
			idx += 1
		end
	end

	-- Formatting helpers grouped in a table to minimize local registers
	local F = {}
	function F.fmt(n, lowerUnits)
		if n == nil then return "-" end
		local sign = n < 0 and "-" or ""
		local a = abs(n)
		local units = lowerUnits and { "", "k", "m", "b", "t", "q", "qt" } or { "", "K", "M", "B", "T", "Q", "Qt" }
		local u = 1
		while a >= 1000 and u < 7 do
			a /= 1000
			u += 1
		end
		if u == 1 then return sign .. tostring(round(a)) end
		if a >= 100 then return sign .. string.format("%.1f%s", a, units[u]) end
		if a >= 10 then return sign .. string.format("%.2f%s", a, units[u]) end
		return sign .. string.format("%.3f%s", a, units[u])
	end

	function F.axis(n)
		if n == nil then return "0" end
		local a = abs(n)
		local units = { "", "k", "m", "b", "t", "q", "qt" }
		local u = 1
		while a >= 1000 and u < 7 do
			a /= 1000
			u += 1
		end
		if u == 1 then
			if abs(n - round(n)) < 0.05 then return tostring(round(n)) end
			return string.format("%.1f", n):gsub("%.0+$", "")
		end
		local s = a >= 100 and string.format("%.0f", a) or (a >= 10 and string.format("%.1f", a) or string.format("%.2f", a))
		s = s:gsub("%.0+$", ""):gsub("(%.%d-)0+$", "%1")
		return s .. units[u]
	end

	function F.durShort(sec)
		sec = max(0, floor(sec or 0))
		local h = floor(sec / 3600)
		local m = floor(sec / 60) % 60
		local s = sec % 60
		if h > 0 then return string.format("%dh %dm", h, m) end
		if m > 0 then return string.format("%dm %ds", m, s) end
		return string.format("%ds", s)
	end

	function F.mmss(sec)
		sec = max(0, floor(sec or 0))
		return string.format("%02d:%02d", floor(sec / 60), sec % 60)
	end

	function F.clock(ts)
		return os.date("%H:%M", floor(ts))
	end

	function F.stackVal(v)
		if v >= 100 then return tostring(round(v)) end
		if abs(v - round(v)) < 0.05 then return tostring(round(v)) end
		return string.format("%.2f", v):gsub("0+$", ""):gsub("%.$", "")
	end

	-- Parsed time-series data container
	local D = {}
	do
		local statuses = {}
		if type(p.status_changes) == "table" then
			for t, v in pairs(p.status_changes) do
				local tn = tonumber(t)
				if tn then table.insert(statuses, { clamp(tn, 0, span), tonumber(v) or 3 }) end
			end
		end
		table.sort(statuses, function(a, b) return a[1] < b[1] end)
		if #statuses == 0 then
			statuses = { { 0, 3 } }
		elseif statuses[1][1] > 0 then
			table.insert(statuses, 1, { 0, statuses[1][2] })
		end
		D.statuses = statuses

		local statusSegs = {}
		for i = 1, #statuses do
			local t0 = statuses[i][1]
			local t1 = (i < #statuses) and statuses[i + 1][1] or span
			local st = statuses[i][2]
			if t1 > t0 then
				local prev = statusSegs[#statusSegs]
				if prev and prev[3] == st then
					prev[2] = t1
				else
					table.insert(statusSegs, { t0, t1, st })
				end
			end
		end
		D.statusSegs = statusSegs

		function D.statusAt(sec)
			for i = #statuses, 1, -1 do
				if statuses[i][1] <= sec then return statuses[i][2] end
			end
			return 3
		end

		local fieldEvents = {}
		if type(p.field) == "table" then
			for t, name in pairs(p.field) do
				local tn = tonumber(t)
				if tn and type(name) == "string" and name ~= "" then
					table.insert(fieldEvents, { clamp(tn, 0, span), name })
				end
			end
		end
		table.sort(fieldEvents, function(a, b) return a[1] < b[1] end)

		local fieldSegs = {}
		for i = 1, #fieldEvents do
			local t0 = fieldEvents[i][1]
			local t1 = (i < #fieldEvents) and fieldEvents[i + 1][1] or span
			local nm = fieldEvents[i][2]
			if t1 > t0 then
				local prev = fieldSegs[#fieldSegs]
				if prev and prev[3] == nm then
					prev[2] = t1
				else
					table.insert(fieldSegs, { t0, t1, nm })
				end
			end
		end
		D.fieldSegs = fieldSegs

		local gatherByFieldMap = {}
		for _, sSeg in ipairs(statusSegs) do
			if sSeg[3] == 1 then
				for _, fSeg in ipairs(fieldSegs) do
					local a = max(sSeg[1], fSeg[1])
					local b = min(sSeg[2], fSeg[2])
					if b > a then
						gatherByFieldMap[fSeg[3]] = (gatherByFieldMap[fSeg[3]] or 0) + (b - a)
					end
				end
			end
		end
		local gatherByField = {}
		for nm, secs in pairs(gatherByFieldMap) do
			if secs >= 1 then table.insert(gatherByField, { name = nm, secs = secs }) end
		end
		table.sort(gatherByField, function(a, b) return a.secs > b.secs end)
		D.gatherByField = gatherByField

		local buffCount = max(1, floor(span / 6))
		D.buffCount = buffCount
		local function buffSeries(key)
			local src = bv[key] or extra[key]
			local arr, peak, sumPos, nonZero, atCap, total = {}, 0, 0, 0, 0, 0
			if type(src) == "table" then
				for i = 0, buffCount do
					local v = tonumber(src[tostring(i)]) or 0
					if v < 0 then v = 0 end
					arr[i + 1] = v
					total += 1
					if v > 0 then
						nonZero += 1
						sumPos += v
						if v > peak then peak = v end
						if v >= 10 then atCap += 1 end
					end
				end
			else
				for i = 0, buffCount do
					arr[i + 1] = 0
					total += 1
				end
			end
			return {
				arr = arr,
				peak = peak,
				uptime = total > 0 and (nonZero / total * 100) or 0,
				avg = nonZero > 0 and (sumPos / nonZero) or 0,
				at10 = total > 0 and (atCap / total * 100) or 0,
				active = peak > 0,
			}
		end

		local activePassive = p.passive or "popstar"
		local passiveMeta = {
			scorchingstar = { label = "Scorching Star", color = C.red, icon = "scorchingstar" },
			popstar = { label = "Pop Star", color = C.blue, icon = "popstar" },
			gummystar = { label = "Gummy Star", color = C.pink, icon = "gummystar" },
		}
		local starInfo = passiveMeta[activePassive] or passiveMeta.popstar
		D.redBoost = buffSeries("redboost")
		D.blueBoost = buffSeries("blueboost")

		local numericDefs = {
			{ kind = "boosts", key = "redboost", label = "Boosts", icon = "boosts", color = C.red, h = 62, always = true, cap = 10, ticks = 3 },
			{ kind = "val", key = "balloonpollen", label = "Balloon Pollen", icon = "balloonpollen", color = C.aqua, h = 56 },
			{ kind = "star", key = activePassive, label = starInfo.label, icon = starInfo.icon, color = starInfo.color, h = 58, cap = 100 },
			{ kind = "stack10", key = "haste", label = "Haste", icon = "haste", color = C.ink, h = 58, cap = 10, ticks = 3 },
			{ kind = "stack10", key = "focus", label = "Focus", icon = "focus", color = C.green, h = 58, cap = 10, ticks = 3 },
			{ kind = "stack10", key = "precision", label = "Precision", icon = "precision", color = C.purple, h = 58, cap = 10, ticks = 3 },
			{ kind = "stack", key = "inspire", label = "Inspire", icon = "inspire", color = C.gold, h = 56, cap = 4, ticks = 3 },
			{ kind = "stack10", key = "bombcombo", label = "Bomb Combo", icon = "bombcombo", color = C.white, h = 58, cap = 10, ticks = 3 },
			{ kind = "stack", key = "balloonaura", label = "Balloon Aura", icon = "balloonaura", color = C.blue, h = 56, cap = 10, ticks = 3 },
			{ kind = "stack", key = "flameheat", label = "Flame Heat", icon = "flameheat", color = C.red, h = 56, cap = 2, yMin = 1, ticks = 3 },
			{ kind = "val", key = "fieldcorruption", label = "Field Corruption", icon = "fieldcorruption", color = C.purple, h = 56, cap = 10 },
		}
		local stripDefs = {
			{ kind = "mark", key = "honeymark", label = "Honey Mark", icon = "honeymark", color = C.gold, h = 38 },
			{ kind = "mark", key = "pollenmark", label = "Pollen Mark", icon = "pollenmark", color = C.khaki, h = 38 },
			{ kind = "mark", key = "precisemark", label = "Precise Mark", icon = "precisemark", color = C.crimson, h = 38 },
			{ kind = "strip", key = "melody", label = "Melody", icon = "melody", color = C.ink, h = 38 },
			{ kind = "strip", key = "bear", label = "Bear Morph", icon = "bear", color = C.brown, h = 38 },
			{ kind = "strip", key = "babylove", label = "Baby Love", icon = "babylove", color = C.aqua, h = 38 },
			{ kind = "strip", key = "jbshare", label = "Jelly Beans Share", icon = "jbshare", color = C.pink, h = 38 },
			{ kind = "strip", key = "guiding", label = "Guiding Star", icon = "guiding", color = C.khaki, h = 38 },
			{ kind = "strip", key = "festivemark", label = "Festive Mark", icon = "festivemark", color = C.teal, h = 38 },
			{ kind = "strip", key = "reindeerfetch", label = "Reindeer Fetch", icon = "reindeerfetch", color = C.crimson, h = 38 },
		}

		local activeBuffRows, inactiveNames = {}, {}
		for _, def in ipairs(numericDefs) do
			local st = (def.kind == "boosts") and D.redBoost or buffSeries(def.key)
			if def.always or st.active or (def.kind == "boosts" and D.blueBoost.active) then
				def.stats = st
				table.insert(activeBuffRows, def)
			else
				table.insert(inactiveNames, def.label)
			end
		end
		for _, def in ipairs(stripDefs) do
			local st = buffSeries(def.key)
			if st.active then
				def.stats = st
				table.insert(activeBuffRows, def)
			else
				table.insert(inactiveNames, def.label)
			end
		end
		D.activeBuffRows = activeBuffRows
		D.inactiveNames = inactiveNames

		D.rateCount = min(59, max(0, floor(span / 60)))
		D.tickCount = 6
		D.tickLabels = {}
		for i = 0, D.tickCount do
			local ts = startTs + round(span * i / D.tickCount)
			D.tickLabels[i + 1] = span < 360 and os.date("%H:%M:%S", ts) or F.clock(ts)
		end
	end

	-- Layout metrics computed dynamically before allocating 24-bit RGB canvas
	local L = {}
	do
		L.W = 1640
		L.padX = 22
		L.leftX, L.leftW = L.padX, 1224
		L.sideX = L.leftX + L.leftW + 14
		L.sideW = L.W - L.padX - L.sideX
		L.plotX, L.plotW = L.leftX + 186, 844
		L.statX = L.plotX + L.plotW + 16
		L.kpiY, L.kpiH = 64, 94
		L.bodyTopY = L.kpiY + L.kpiH + 14
		L.actCardY, L.actCardH = L.bodyTopY + 20, 84
		L.coreCardY = L.actCardY + L.actCardH + 10
		L.hpsH, L.totalHoneyH, L.bagH = 158, 94, 104
		L.coreCardH = L.hpsH + L.totalHoneyH + L.bagH + 22
		L.buffStartY = L.coreCardY + L.coreCardH + 20

		local cur = L.buffStartY
		L.buffRowYs, L.buffAxisYs = {}, {}
		for i, def in ipairs(D.activeBuffRows) do
			L.buffRowYs[i] = cur
			cur += def.h + 5
			if i + 2 <= #D.activeBuffRows and (i == 6 or i == 12 or i == 18) then
				table.insert(L.buffAxisYs, cur + 2)
				cur += 22
			end
		end
		L.bottomAxisY = cur + 4
		L.footerY = L.bottomAxisY + 24
		local leftEndY = L.footerY + (#D.inactiveNames > 0 and 22 or 4)

		L.rTimeY, L.rTimeH = L.bodyTopY, 170
		L.rHighY, L.rHighH = L.rTimeY + L.rTimeH + 12, 154
		L.rBuffY, L.rBuffH = L.rHighY + L.rHighH + 12, 236
		L.rStatY, L.rStatH = L.rBuffY + L.rBuffH + 12, 294
		L.rPlanY = L.rStatY + L.rStatH + 12
		L.rPlanH = max(126, 56 + max(1, min(3, #(p.planters or {}))) * 54)
		L.rFieldY = L.rPlanY + L.rPlanH + 12
		L.rFieldH = max(94, 56 + max(1, min(6, #D.gatherByField)) * 38)
		local rightEndY = L.rFieldY + L.rFieldH

		L.H = max(leftEndY, rightEndY) + 22
		L.stride = 1 + L.W * 3
	end

	-- Allocate 24-bit RGB canvas buffer (byte 0 of each row = PNG Filter 0)
	local pixels = buffer.create(L.stride * L.H)
	do
		local bgRow = buffer.create(L.stride)
		buffer.writeu8(bgRow, 0, 0)
		local br, bg, bb = C.bg[1], C.bg[2], C.bg[3]
		local off = 1
		for _ = 1, L.W do
			buffer.writeu8(bgRow, off, br)
			buffer.writeu8(bgRow, off + 1, bg)
			buffer.writeu8(bgRow, off + 2, bb)
			off += 3
		end
		for row = 0, L.H - 1 do
			bufCopy(pixels, row * L.stride, bgRow, 0, L.stride)
			if row % 256 == 0 then maybeYield() end
		end
	end

	-- 24-bit True-Color Anti-Aliased Drawing Primitives
	local G = {}
	do
		local W, H, stride = L.W, L.H, L.stride
		-- Reusable 1-row scratch buffer for ultra-fast horizontal solid fills via buffer.copy
		local fillRow = buffer.create(W * 3)
		local fillRowKey = -1
		local function ensureFillRow(r, g, b)
			local key = r * 65536 + g * 256 + b
			if fillRowKey == key then return end
			fillRowKey = key
			local off = 0
			for _ = 1, W do
				buffer.writeu8(fillRow, off, r)
				buffer.writeu8(fillRow, off + 1, g)
				buffer.writeu8(fillRow, off + 2, b)
				off += 3
			end
		end

		function G.putRGB(x, y, r, g, b)
			if x >= 0 and x < W and y >= 0 and y < H then
				local off = y * stride + 1 + x * 3
				bufWriteu8(pixels, off, r)
				bufWriteu8(pixels, off + 1, g)
				bufWriteu8(pixels, off + 2, b)
			end
		end

		function G.blendRGB(x, y, r, g, b, a)
			if a <= 0.002 or x < 0 or x >= W or y < 0 or y >= H then return end
			local off = y * stride + 1 + x * 3
			if a >= 0.998 then
				bufWriteu8(pixels, off, r)
				bufWriteu8(pixels, off + 1, g)
				bufWriteu8(pixels, off + 2, b)
				return
			end
			local inv = 1 - a
			bufWriteu8(pixels, off, floor(bufReadu8(pixels, off) * inv + r * a + 0.5))
			bufWriteu8(pixels, off + 1, floor(bufReadu8(pixels, off + 1) * inv + g * a + 0.5))
			bufWriteu8(pixels, off + 2, floor(bufReadu8(pixels, off + 2) * inv + b * a + 0.5))
		end

		function G.box(x, y, w, h, col, alpha)
			x, y, w, h = round(x), round(y), round(w), round(h)
			local x0, x1 = max(0, x), min(W, x + w)
			local y0, y1 = max(0, y), min(H, y + h)
			if x1 <= x0 or y1 <= y0 then return end
			local r, g, b = col[1], col[2], col[3]
			if not alpha or alpha >= 0.998 then
				ensureFillRow(r, g, b)
				local byteLen = (x1 - x0) * 3
				local xOff = 1 + x0 * 3
				for row = y0, y1 - 1 do
					bufCopy(pixels, row * stride + xOff, fillRow, 0, byteLen)
				end
			else
				local inv = 1 - alpha
				local ra, ga, ba = r * alpha + 0.5, g * alpha + 0.5, b * alpha + 0.5
				for row = y0, y1 - 1 do
					local off = row * stride + 1 + x0 * 3
					for _ = x0, x1 - 1 do
						bufWriteu8(pixels, off, floor(bufReadu8(pixels, off) * inv + ra))
						bufWriteu8(pixels, off + 1, floor(bufReadu8(pixels, off + 1) * inv + ga))
						bufWriteu8(pixels, off + 2, floor(bufReadu8(pixels, off + 2) * inv + ba))
						off += 3
					end
				end
			end
		end

		-- Sub-pixel SDF Anti-Aliased Rounded Panel with optional crisp 1px border
		function G.panel(x, y, w, h, r, fill, edge)
			x, y, w, h = round(x), round(y), round(w), round(h)
			if w <= 0 or h <= 0 then return end
			r = clamp(r or 0, 0, min(w, h) * 0.5)
			local fr, fg, fb = fill[1], fill[2], fill[3]
			if r <= 0.5 then
				if edge then
					G.box(x, y, w, h, edge)
					G.box(x + 1, y + 1, w - 2, h - 2, fill)
				else
					G.box(x, y, w, h, fill)
				end
				return
			end

			local rBand = ceil(r + 1)
			local inset = edge and 1 or 0
			-- Fast flat center fills (middle band + top/bottom horizontal bars between corners)
			local midY0 = y + rBand
			local midY1 = y + h - rBand
			if midY1 > midY0 then
				G.box(x + inset, midY0, w - inset * 2, midY1 - midY0, fill)
				if edge then
					G.box(x, midY0, 1, midY1 - midY0, edge)
					G.box(x + w - 1, midY0, 1, midY1 - midY0, edge)
				end
			end
			local topX0 = x + rBand
			local topX1 = x + w - rBand
			if topX1 > topX0 then
				if edge then
					G.box(topX0, y, topX1 - topX0, 1, edge)
					G.box(topX0, y + 1, topX1 - topX0, max(0, rBand - 1), fill)
					G.box(topX0, y + h - rBand, topX1 - topX0, max(0, rBand - 1), fill)
					G.box(topX0, y + h - 1, topX1 - topX0, 1, edge)
				else
					G.box(topX0, y, topX1 - topX0, rBand, fill)
					G.box(topX0, y + h - rBand, topX1 - topX0, rBand, fill)
				end
			end

			-- Exact SDF anti-aliasing on the 4 corner boxes
			local er, eg, eb = edge and edge[1] or fr, edge and edge[2] or fg, edge and edge[3] or fb
			local halfW, halfH = w * 0.5, h * 0.5
			local cx, cy = x + halfW, y + halfH
			local bx, by = halfW - r, halfH - r
			local function drawCorner(x0, y0, x1, y1)
				x0, x1 = max(0, x0), min(W - 1, x1)
				y0, y1 = max(0, y0), min(H - 1, y1)
				for py = y0, y1 do
					local qy = abs((py + 0.5) - cy) - by
					local qyPos = qy > 0 and qy or 0
					for px = x0, x1 do
						local qx = abs((px + 0.5) - cx) - bx
						local qxPos = qx > 0 and qx or 0
						local dist = sqrt(qxPos * qxPos + qyPos * qyPos) + min(max(qx, qy), 0) - r
						local covOut = clamp(0.5 - dist, 0, 1)
						if covOut > 0.002 then
							if edge then
								local covIn = clamp(-0.5 - dist, 0, 1)
								if covIn >= 0.998 then
									G.putRGB(px, py, fr, fg, fb)
								else
									local off = py * stride + 1 + px * 3
									local bgR, bgG, bgB = buffer.readu8(pixels, off), buffer.readu8(pixels, off + 1), buffer.readu8(pixels, off + 2)
									-- Composite border over bg, then interior fill over border
									local outInv = 1 - covOut
									local rr = bgR * outInv + er * covOut
									local gg = bgG * outInv + eg * covOut
									local bb = bgB * outInv + eb * covOut
									if covIn > 0.002 then
										local inInv = 1 - covIn
										rr = rr * inInv + fr * covIn
										gg = gg * inInv + fg * covIn
										bb = bb * inInv + fb * covIn
									end
									buffer.writeu8(pixels, off, floor(rr + 0.5))
									buffer.writeu8(pixels, off + 1, floor(gg + 0.5))
									buffer.writeu8(pixels, off + 2, floor(bb + 0.5))
								end
							else
								G.blendRGB(px, py, fr, fg, fb, covOut)
							end
						end
					end
				end
			end

			local leftX1 = min(x + rBand - 1, x + floor(w / 2) - 1)
			local rightX0 = max(x + w - rBand, leftX1 + 1)
			local topY1 = min(y + rBand - 1, y + floor(h / 2) - 1)
			local botY0 = max(y + h - rBand, topY1 + 1)
			drawCorner(x, y, leftX1, topY1)
			drawCorner(rightX0, y, x + w - 1, topY1)
			drawCorner(x, botY0, leftX1, y + h - 1)
			drawCorner(rightX0, botY0, x + w - 1, y + h - 1)
		end

		-- Exact SDF Anti-Aliased Circle / Legend Dot
		function G.disk(cx, cy, r, col)
			local r0, g0, b0 = col[1], col[2], col[3]
			local x0, x1 = max(0, floor(cx - r - 1)), min(W - 1, ceil(cx + r + 1))
			local y0, y1 = max(0, floor(cy - r - 1)), min(H - 1, ceil(cy + r + 1))
			for py = y0, y1 do
				local dy = (py + 0.5) - cy
				for px = x0, x1 do
					local dx = (px + 0.5) - cx
					local cov = clamp(r + 0.5 - sqrt(dx * dx + dy * dy), 0, 1)
					if cov > 0.002 then
						G.blendRGB(px, py, r0, g0, b0, cov)
					end
				end
			end
		end

		-- Exact SDF Anti-Aliased KPI Arrow Triangles
		local function drawTriAA(x1, y1, x2, y2, x3, y3, col)
			local r0, g0, b0 = col[1], col[2], col[3]
			local minX = max(0, floor(min(x1, x2, x3)) - 1)
			local maxX = min(W - 1, ceil(max(x1, x2, x3)) + 1)
			local minY = max(0, floor(min(y1, y2, y3)) - 1)
			local maxY = min(H - 1, ceil(max(y1, y2, y3)) + 1)
			local function edgeLen(ax, ay, bx, by) return max(1e-5, sqrt((bx - ax) ^ 2 + (by - ay) ^ 2)) end
			local l12, l23, l31 = edgeLen(x1, y1, x2, y2), edgeLen(x2, y2, x3, y3), edgeLen(x3, y3, x1, y1)
			-- Ensure consistent winding sign
			local area = (x2 - x1) * (y3 - y1) - (y2 - y1) * (x3 - x1)
			local sgn = area >= 0 and 1 or -1
			for py = minY, maxY do
				local fy = py + 0.5
				for px = minX, maxX do
					local fx = px + 0.5
					local d1 = sgn * ((x2 - x1) * (fy - y1) - (y2 - y1) * (fx - x1)) / l12
					local d2 = sgn * ((x3 - x2) * (fy - y2) - (y3 - y2) * (fx - x2)) / l23
					local d3 = sgn * ((x1 - x3) * (fy - y3) - (y1 - y3) * (fx - x3)) / l31
					local dIn = min(d1, d2, d3)
					local cov = clamp(dIn + 0.5, 0, 1)
					if cov > 0.002 then
						G.blendRGB(px, py, r0, g0, b0, cov)
					end
				end
			end
		end

		function G.triUp(cx, cy, sz, col)
			local hw = sz * 0.58
			drawTriAA(cx, cy, cx + hw, cy + sz, cx - hw, cy + sz, col)
		end

		function G.triDown(cx, cy, sz, col)
			local hw = sz * 0.58
			drawTriAA(cx - hw, cy, cx + hw, cy, cx, cy + sz, col)
		end

		-- Full 16-Level Anti-Aliased Lato Typography directly onto 24-bit RGB canvas
		local FONT_FALLBACK = {
			["28"] = { "28", "21", "18", "16", "14" },
			["21"] = { "21", "18", "16", "14" },
			["18"] = { "18", "16", "14" },
			["16b"] = { "16b", "16", "18", "14" },
			["16"] = { "16", "14" },
			["14b"] = { "14b", "14", "16" },
			["14"] = { "14", "16" },
			["12"] = { "12", "14" },
		}
		local function getFont(size)
			local key = tostring(size)
			if glyphs[key] then return glyphs[key] end
			local fb = FONT_FALLBACK[key]
			if fb then
				for _, k in ipairs(fb) do
					if glyphs[k] then return glyphs[k] end
				end
			end
			return glyphs["14"]
		end

		function G.textLen(s, size)
			local tbl = getFont(size)
			local w = 0
			for i = 1, #s do
				local g = tbl[s:byte(i) - 31] or tbl[32]
				w += g[1]
			end
			return w
		end

		function G.txt(x, y, s, size, col, align, _under, maxW)
			s = tostring(s or ""):gsub("[^ -~]", "?")
			local tbl = getFont(size)
			if maxW and maxW > 12 and G.textLen(s, size) > maxW then
				local ew = G.textLen("...", size)
				while #s > 1 and G.textLen(s, size) + ew > maxW do
					s = s:sub(1, #s - 1)
				end
				s = s .. "..."
			end
			local w = G.textLen(s, size)
			if align == "c" then x -= round(w / 2) elseif align == "r" then x -= w end
			x, y = round(x), round(y)
			local r0, g0, b0 = col[1], col[2], col[3]
			for i = 1, #s do
				local g = tbl[s:byte(i) - 31] or tbl[32]
				local step = g[1] + 5
				local data = g[2]
				for k = 1, #data do
					local ch = data:byte(k)
					if ch ~= 48 then
						local a = (ch > 57 and (ch - 87) or (ch - 48)) / 15
						local px = x - 1 + (k - 1) % step
						local py = y + floor((k - 1) / step)
						G.blendRGB(px, py, r0, g0, b0, a)
					end
				end
				x += g[1]
			end
			return w
		end

		-- Smooth Anti-Aliased Outlined/Shadowed Text (CSS text-shadow / UIStroke look, zero pixel blocks!)
		function G.txtOutlined(x, y, s, size, fg, outline, align)
			s = tostring(s or ""):gsub("[^ -~]", "?")
			local tbl = getFont(size)
			local w = G.textLen(s, size)
			if align == "c" then x -= round(w / 2) elseif align == "r" then x -= w end
			x, y = round(x), round(y)
			local fr, fgC, fb = (fg or C.white)[1], (fg or C.white)[2], (fg or C.white)[3]
			local or0, og0, ob0 = (outline or C.black)[1], (outline or C.black)[2], (outline or C.black)[3]

			-- Accumulate continuous max halo alpha across the whole string so adjacent letters never double-darken
			local halo = {}
			local haloX0, haloX1, haloY0, haloY1 = W, -1, H, -1
			local cx = x
			for i = 1, #s do
				local g = tbl[s:byte(i) - 31] or tbl[32]
				local step = g[1] + 5
				local data = g[2]
				for k = 1, #data do
					local ch = data:byte(k)
					if ch ~= 48 then
						local a = (ch > 57 and (ch - 87) or (ch - 48)) / 15
						local bx = cx - 1 + (k - 1) % step
						local by = y + floor((k - 1) / step)
						for dy = -1, 1 do
							local py = by + dy
							if py >= 0 and py < H then
								for dx = -1, 1 do
									local px = bx + dx
									if px >= 0 and px < W then
										local wt = (dx == 0 and dy == 0) and 0.92 or ((dx == 0 or dy == 0) and 0.82 or 0.56)
										local ha = a * wt
										local key = py * W + px
										if ha > (halo[key] or 0) then
											halo[key] = ha
											if px < haloX0 then haloX0 = px end
											if px > haloX1 then haloX1 = px end
											if py < haloY0 then haloY0 = py end
											if py > haloY1 then haloY1 = py end
										end
									end
								end
							end
						end
					end
				end
				cx += g[1]
			end

			for py = haloY0, haloY1 do
				local rowKey = py * W
				for px = haloX0, haloX1 do
					local ha = halo[rowKey + px]
					if ha and ha > 0.01 then
						G.blendRGB(px, py, or0, og0, ob0, clamp(ha * 1.15, 0, 0.92))
					end
				end
			end

			-- Composite crisp 16-level AA foreground glyph on top
			cx = x
			for i = 1, #s do
				local g = tbl[s:byte(i) - 31] or tbl[32]
				local step = g[1] + 5
				local data = g[2]
				for k = 1, #data do
					local ch = data:byte(k)
					if ch ~= 48 then
						local a = (ch > 57 and (ch - 87) or (ch - 48)) / 15
						local px = cx - 1 + (k - 1) % step
						local py = y + floor((k - 1) / step)
						G.blendRGB(px, py, fr, fgC, fb, a)
					end
				end
				cx += g[1]
			end
			return w
		end

		-- Per-icon RGBA decoded cache (premultiplied-friendly channels)
		local decodedIconCache = {}
		local function getIconObj(group, key)
			local grp = icons and icons.groups and icons.groups[group]
			if not grp then return nil end
			local id = grp[key]
			if not id and type(key) == "string" then
				local target = key:lower():gsub("[^a-z0-9]", "")
				for k, v in pairs(grp) do
					if k:lower():gsub("[^a-z0-9]", "") == target then
						id = v
						break
					end
				end
			end
			if not id then return nil end
			local cached = decodedIconCache[id]
			if cached ~= nil then return cached or nil end
			local raw = icons.images and icons.images[id]
			if type(raw) ~= "table" then
				decodedIconCache[id] = false
				return nil
			end
			if raw.m then
				local obj = { s = raw.s or 48, m = raw.m }
				decodedIconCache[id] = obj
				return obj
			end
			local pal = raw.p
			local pr, pg, pb, pa = {}, {}, {}, {}
			for i = 1, #pal do
				local v = pal[i]
				pa[i] = floor(v / 16777216) % 256
				pr[i] = floor(v / 65536) % 256
				pg[i] = floor(v / 256) % 256
				pb[i] = v % 256
			end
			local obj = { s = raw.s or 32, d = raw.d, pr = pr, pg = pg, pb = pb, pa = pa }
			decodedIconCache[id] = obj
			return obj
		end

		-- True Bilinear Premultiplied-Alpha RGBA Icon Rendering (with exact 1:1 fast path!)
		function G.icon(group, key, cx, cy, sz, dimMode)
			local ic = getIconObj(group, key)
			if not ic or not ic.d then return false end
			local side = ic.s
			local dStr = ic.d
			local pr, pg, pb, pa = ic.pr, ic.pg, ic.pb, ic.pa
			local left, top = round(cx - sz * 0.5), round(cy - sz * 0.5)

			local function applyDim(r, g, b, a)
				if not dimMode then return r, g, b, a end
				-- Calm, refined dimmed state for inactive x0 Static Buffs
				local lum = r * 0.299 + g * 0.587 + b * 0.114
				local dr = (r * 0.52 + lum * 0.48) * 0.44 + C.card[1] * 0.14
				local dg = (g * 0.52 + lum * 0.48) * 0.44 + C.card[2] * 0.14
				local db = (b * 0.52 + lum * 0.48) * 0.44 + C.card[3] * 0.14
				return dr, dg, db, a
			end

			if sz == side then
				-- Exact 1:1 native pixel composite (zero scaling blur, e.g., 58x58 Static Buffs!)
				for j = 0, side - 1 do
					local py = top + j
					if py >= 0 and py < H then
						local rowOff = j * side + 1
						for i = 0, side - 1 do
							local px = left + i
							if px >= 0 and px < W then
								local idx = BYTE_TO_IDX[dStr:byte(rowOff + i)]
								if idx then
									local a = pa[idx] / 255
									if a > 0.002 then
										local r, g, b, fa = applyDim(pr[idx], pg[idx], pb[idx], a)
										G.blendRGB(px, py, r, g, b, fa)
									end
								end
							end
						end
					end
				end
				return true
			end

			-- Smooth premultiplied-alpha Bilinear resampling for arbitrary target size
			local scale = side / sz
			local function samplePremul(sx, sy)
				local idx = BYTE_TO_IDX[dStr:byte(sy * side + sx + 1)]
				if not idx then return 0, 0, 0, 0 end
				local a = pa[idx] / 255
				return pr[idx] * a, pg[idx] * a, pb[idx] * a, a
			end

			for j = 0, sz - 1 do
				local py = top + j
				if py >= 0 and py < H then
					local fy = (j + 0.5) * scale - 0.5
					local y0 = clamp(floor(fy), 0, side - 1)
					local y1 = min(side - 1, y0 + 1)
					local wy = clamp(fy - y0, 0, 1)
					local iwy = 1 - wy
					for i = 0, sz - 1 do
						local px = left + i
						if px >= 0 and px < W then
							local fx = (i + 0.5) * scale - 0.5
							local x0 = clamp(floor(fx), 0, side - 1)
							local x1 = min(side - 1, x0 + 1)
							local wx = clamp(fx - x0, 0, 1)
							local iwx = 1 - wx

							local w00, w10, w01, w11 = iwx * iwy, wx * iwy, iwx * wy, wx * wy
							local r00, g00, b00, a00 = samplePremul(x0, y0)
							local r10, g10, b10, a10 = samplePremul(x1, y0)
							local r01, g01, b01, a01 = samplePremul(x0, y1)
							local r11, g11, b11, a11 = samplePremul(x1, y1)

							local a = a00 * w00 + a10 * w10 + a01 * w01 + a11 * w11
							if a > 0.004 then
								local invA = 1 / a
								local r = clamp((r00 * w00 + r10 * w10 + r01 * w01 + r11 * w11) * invA, 0, 255)
								local g = clamp((g00 * w00 + g10 * w10 + g01 * w01 + g11 * w11) * invA, 0, 255)
								local b = clamp((b00 * w00 + b10 * w10 + b01 * w01 + b11 * w11) * invA, 0, 255)
								r, g, b, a = applyDim(r, g, b, a)
								G.blendRGB(px, py, r, g, b, a)
							end
						end
					end
				end
			end
			return true
		end

		-- Ultra-smooth SDF Rounded-Square Two-Tone Water-Level Nectar Tile (16-level AA native 48x48 mask!)
		function G.nectarTile(tx, ty, tileSz, r, pct, nt)
			local ic = getIconObj("nectars", nt.name)
			local mStr = ic and ic.m or nil
			local mSide = ic and ic.s or 48
			local iconPad = floor((tileSz - mSide) / 2)
			local fillY = ty + tileSz - (pct * tileSz / 100)
			local half = tileSz * 0.5
			local cx, cy = tx + half, ty + half
			local bx, by = half - r, half - r
			local dBg, dIc, fBg, fIc = nt.darkBg, nt.darkIcon, nt.fillBg, nt.fillIcon

			for j = 0, tileSz - 1 do
				local py = ty + j
				if py >= 0 and py < H then
					local qy = abs((py + 0.5) - cy) - by
					local qyPos = qy > 0 and qy or 0
					-- Sub-pixel smooth water horizon
					local fillFrac = clamp((py + 1) - fillY, 0, 1)
					local bgR = dBg[1] + (fBg[1] - dBg[1]) * fillFrac
					local bgG = dBg[2] + (fBg[2] - dBg[2]) * fillFrac
					local bgB = dBg[3] + (fBg[3] - dBg[3]) * fillFrac
					local icR = dIc[1] + (fIc[1] - dIc[1]) * fillFrac
					local icG = dIc[2] + (fIc[2] - dIc[2]) * fillFrac
					local icB = dIc[3] + (fIc[3] - dIc[3]) * fillFrac

					-- Gentle 1px bright meniscus highlight at water surface when partially filled
					local meniscus = (pct > 0 and pct < 100) and clamp(1 - abs((py + 0.5) - fillY), 0, 1) * 0.16 or 0
					if meniscus > 0 then
						bgR = bgR + (255 - bgR) * meniscus
						bgG = bgG + (255 - bgG) * meniscus
						bgB = bgB + (255 - bgB) * meniscus
					end

					local mj = j - iconPad
					local mRowOff = (mStr and mj >= 0 and mj < mSide) and (mj * mSide + 1) or nil

					for i = 0, tileSz - 1 do
						local px = tx + i
						if px >= 0 and px < W then
							local qx = abs((px + 0.5) - cx) - bx
							local qxPos = qx > 0 and qx or 0
							local dist = sqrt(qxPos * qxPos + qyPos * qyPos) + min(max(qx, qy), 0) - r
							local cov = clamp(0.5 - dist, 0, 1)
							if cov > 0.002 then
								local pr, pg, pb = bgR, bgG, bgB
								if mRowOff then
									local mi = i - iconPad
									if mi >= 0 and mi < mSide then
										local ch = mStr:byte(mRowOff + mi)
										if ch and ch ~= 48 then
											local ma = (ch > 57 and (ch - 87) or (ch - 48)) / 15
											local invM = 1 - ma
											pr = pr * invM + icR * ma
											pg = pg * invM + icG * ma
											pb = pb * invM + icB * ma
										end
									end
								end
								-- Subtle inner gloss border (1px inside tile edge)
								if dist > -1.35 and dist < -0.15 then
									pr = pr + (255 - pr) * 0.10
									pg = pg + (255 - pg) * 0.10
									pb = pb + (255 - pb) * 0.10
								end
								G.blendRGB(px, py, pr, pg, pb, cov)
							end
						end
					end
				end
			end
		end

		function G.timeAxis(y)
			for i = 1, D.tickCount - 1 do
				local px = L.plotX + round(L.plotW * i / D.tickCount)
				G.txt(px, y, D.tickLabels[i + 1], 12, C.muted, "c")
			end
		end

		function G.plotBg(x, y, w, h, shadeNonGather)
			G.box(x, y, w, h, C.plot)
			if shadeNonGather then
				for _, seg in ipairs(D.statusSegs) do
					if seg[3] ~= 1 then
						local sx0 = x + round(w * seg[1] / span)
						local sx1 = x + round(w * seg[2] / span)
						if sx1 > sx0 then G.box(sx0, y, sx1 - sx0, h, C.plotDim) end
					end
				end
			end
			for i = 1, D.tickCount - 1 do
				G.box(x + round(w * i / D.tickCount), y, 1, h, C.grid)
			end
		end

		-- Exact squared distance from point (px, py) to segment (ax, ay)-(bx, by)
		local function segDistSq(px, py, ax, ay, bx, by)
			local dx, dy = bx - ax, by - ay
			local lenSq = dx * dx + dy * dy
			if lenSq < 1e-6 then
				local ex, ey = px - ax, py - ay
				return ex * ex + ey * ey
			end
			local t = clamp(((px - ax) * dx + (py - ay) * dy) / lenSq, 0, 1)
			local ex, ey = px - (ax + dx * t), py - (ay + dy * t)
			return ex * ex + ey * ey
		end

		-- Smooth Anti-Aliased Vector Curve + Vertical Gradient Area Fill (inline RGB blending, zero jagged staircases!)
		function G.curve(x, y, w, h, arr, limit, lineCol, fillAlphaMax, modeByStatus, yMin)
			local nArr = #arr
			if nArr < 1 or w < 2 then return end
			local base = yMin or 0
			local rng = max((limit or 1) - base, 1e-6)
			local yBot = y + h - 1
			local ys, cols = {}, {}
			for i = 0, w - 1 do
				local f = nArr > 1 and (i * (nArr - 1) / (w - 1)) or 0
				local j = floor(f) + 1
				local v0 = arr[j] or 0
				local v1 = arr[j + 1] or v0
				local val = v0 + (v1 - v0) * (f % 1)
				ys[i] = yBot - clamp((val - base) / rng, 0, 1) * (h - 2)
				if modeByStatus then
					local st = D.statusAt(span * i / (w - 1))
					cols[i] = st == 1 and C.green or (st == 2 and C.gold or C.slate)
				else
					cols[i] = lineCol
				end
			end

			-- Pass 1: Smooth vertical gradient area fill (inlined buffer blend)
			local aMax = fillAlphaMax or 0.28
			if aMax > 0.005 then
				local invPlotH = 1 / max(1, h)
				for i = 0, w - 1 do
					local yc = ys[i]
					if yc < yBot - 0.1 then
						local col = cols[i]
						local r0, g0, b0 = col[1], col[2], col[3]
						local topRow = max(y, floor(yc))
						local px = x + i
						local localSpan = max(14, yBot - yc)
						local invLocal = 1 / localSpan
						local xOff = 1 + px * 3
						for py = topRow, yBot do
							local subCov = py == topRow and clamp((py + 1) - yc, 0, 1) or 1
							local gPlot = clamp((py - y) * invPlotH, 0, 1)
							local gLocal = clamp((py - yc) * invLocal, 0, 1)
							local fa = (aMax * (1 - (gPlot * 0.55 + gLocal * 0.45) * 0.84) + 0.025) * subCov
							if fa > 0.002 then
								local off = py * stride + xOff
								local inv = 1 - fa
								bufWriteu8(pixels, off, floor(bufReadu8(pixels, off) * inv + r0 * fa + 0.5))
								bufWriteu8(pixels, off + 1, floor(bufReadu8(pixels, off + 1) * inv + g0 * fa + 0.5))
								bufWriteu8(pixels, off + 2, floor(bufReadu8(pixels, off + 2) * inv + b0 * fa + 0.5))
							end
						end
					end
					if i % 128 == 0 then maybeYield() end
				end
			end

			-- Pass 2: True constant-width anti-aliased stroke (skips sqrt outside 1.35px band!)
			local rad = 1.35
			local radSq = rad * rad
			for i = 0, w - 1 do
				local yCur = ys[i]
				local yPrev = i > 0 and ys[i - 1] or yCur
				local yNext = i < w - 1 and ys[i + 1] or yCur
				local yLo = max(y, floor(min(yPrev, yCur, yNext)) - 2)
				local yHi = min(yBot, ceil(max(yPrev, yCur, yNext)) + 2)
				local col = cols[i]
				local r0, g0, b0 = col[1], col[2], col[3]
				local xOff = 1 + (x + i) * 3
				local fx = i + 0.5
				for py = yLo, yHi do
					local fy = py + 0.5
					local dSq = segDistSq(fx, fy, i - 0.5, yPrev, fx, yCur)
					if i < w - 1 then
						local dSq2 = segDistSq(fx, fy, fx, yCur, i + 1.5, yNext)
						if dSq2 < dSq then dSq = dSq2 end
					end
					if dSq < radSq then
						local cov = clamp(rad - sqrt(dSq), 0, 1)
						if cov > 0.005 then
							local off = py * stride + xOff
							if cov >= 0.995 then
								bufWriteu8(pixels, off, r0)
								bufWriteu8(pixels, off + 1, g0)
								bufWriteu8(pixels, off + 2, b0)
							else
								local inv = 1 - cov
								bufWriteu8(pixels, off, floor(bufReadu8(pixels, off) * inv + r0 * cov + 0.5))
								bufWriteu8(pixels, off + 1, floor(bufReadu8(pixels, off + 1) * inv + g0 * cov + 0.5))
								bufWriteu8(pixels, off + 2, floor(bufReadu8(pixels, off + 2) * inv + b0 * cov + 0.5))
							end
						end
					end
				end
				if i % 128 == 0 then maybeYield() end
			end
		end
	end

	-- 1. Header & 5 Top KPI Cards
	local function drawHeaderAndKpi()
		local titleW = G.txt(L.padX, 15, "Hourly report", 28, C.white)
		local dateSub = os.date("%A %d %B %Y, %H:%M", startTs) .. " - " .. os.date("%H:%M", nowTs)
		G.txt(L.padX + titleW + 16, 25, dateSub, 14, C.muted)

		-- Subtle refined brand pill in top-right header
		local brandText = p.hidebranding and "Natro Macro" or "z1 Dashboard"
		local bw = G.textLen(brandText, 12) + 20
		G.panel(L.W - L.padX - bw, 20, bw, 24, 12, C.card, C.border)
		G.txt(L.W - L.padX - floor(bw / 2), 26, brandText, 12, C.ink, "c")

		local earned = tonumber(p.honey_earned) or 0
		local spent = tonumber(p.honey_spent) or 0
		local sessionAvg = tonumber(p.honey_average) or 0
		local sessionTotal = tonumber(p.session_total) or 0
		local sessionTime = max(1, tonumber(p.session_time) or 1)
		local honeyAtStart = tonumber(p.honey_at_start)
		local kpiGap = 12
		local kpiCardW = floor((L.W - L.padX * 2 - kpiGap * 4) / 5)

		local kpiCards = {
			{
				label = "Honey this hour",
				val = F.fmt(abs(earned), true),
				color = earned >= 0 and C.green or C.red,
				arrow = earned >= 0 and "up" or "down",
				sub = spent > 0 and ("after spending " .. F.fmt(spent, true)) or (span < 3500 and ("in " .. F.durShort(span)) or "net gain this hour"),
				subCol = C.muted,
			},
			{
				label = "Session average",
				val = F.fmt(sessionAvg, true) .. "/h",
				color = C.purple,
				sub = (type(p.honey_change) == "string" and p.honey_change ~= "" and p.honey_change ~= "(+0%)") and ("vs last hour " .. p.honey_change) or "hourly pace",
				subCol = C.muted,
			},
			{
				label = "Session honey",
				val = F.fmt(sessionTotal, true),
				color = C.green,
				sub = "in " .. F.durShort(sessionTime),
				subCol = C.muted,
			},
			{
				label = "Current honey",
				val = F.fmt(currentHoney, true),
				color = C.gold,
				sub = (honeyAtStart and honeyAtStart > 0) and string.format("%+d%%", round(sessionTotal / honeyAtStart * 100)) or "current balance",
				subCol = (honeyAtStart and honeyAtStart > 0 and sessionTotal >= 0) and C.green or C.muted,
			},
			{
				label = "In a day at this pace",
				val = F.fmt(sessionAvg * 24, true),
				color = C.white,
				sub = "24 hours at the session average",
				subCol = C.muted,
			},
		}

		for i, kc in ipairs(kpiCards) do
			local cx = L.padX + (i - 1) * (kpiCardW + kpiGap)
			local cw = (i == 5) and (L.W - L.padX - cx) or kpiCardW
			G.panel(cx, L.kpiY, cw, L.kpiH, 10, C.card, C.border)
			G.txt(cx + 16, L.kpiY + 13, kc.label, 12, C.muted)
			local valX = cx + 16
			if kc.arrow == "up" then
				G.triUp(valX + 6.5, L.kpiY + 38, 10.5, kc.color)
				valX += 19
			elseif kc.arrow == "down" then
				G.triDown(valX + 6.5, L.kpiY + 38, 10.5, kc.color)
				valX += 19
			end
			G.txt(valX, L.kpiY + 31, kc.val, 28, kc.color, nil, nil, cw - (valX - cx) - 14)
			G.txt(cx + 16, L.kpiY + 71, kc.sub, 12, kc.subCol, nil, nil, cw - 32)
		end
	end

	-- 2. Activity & Field Timeline Card
	local function drawActivityAndField()
		G.timeAxis(L.bodyTopY + 2)
		G.panel(L.leftX, L.actCardY, L.leftW, L.actCardH, 10, C.card, C.border)

		local actRowY = L.actCardY + 10
		G.txt(L.leftX + 16, actRowY + 7, "Activity", 14, C.ink)
		G.panel(L.plotX, actRowY + 3, L.plotW, 24, 5, C.plot)
		for idx, seg in ipairs(D.statusSegs) do
			local sx0 = L.plotX + round(L.plotW * seg[1] / span)
			local sx1 = L.plotX + round(L.plotW * seg[2] / span)
			local sw = sx1 - sx0
			if sw >= 1 then
				local segCol = seg[3] == 1 and C.greenBright or (seg[3] == 2 and C.gold or C.slate)
				local drawW = max(1, sw - (idx < #D.statusSegs and 1 or 0))
				if drawW >= 6 then
					G.panel(sx0, actRowY + 3, drawW, 24, 3, segCol)
				else
					G.box(sx0, actRowY + 3, drawW, 24, segCol)
				end
				if sw >= 44 then
					G.txt(sx0 + floor(sw / 2), actRowY + 9, F.mmss(seg[2] - seg[1]), 12, C.black, "c")
				end
			end
		end

		G.box(L.leftX + 14, L.actCardY + 43, L.leftW - 28, 1, C.divider)

		local fldRowY = L.actCardY + 50
		G.txt(L.leftX + 16, fldRowY + 6, "Field", 14, C.ink)
		G.panel(L.plotX, fldRowY + 2, L.plotW, 24, 5, C.plot)
		if #D.fieldSegs == 0 then
			G.txt(L.plotX + 12, fldRowY + 8, "No field data recorded", 12, C.dim)
		else
			for _, seg in ipairs(D.fieldSegs) do
				local sx0 = L.plotX + round(L.plotW * seg[1] / span)
				local sx1 = L.plotX + round(L.plotW * seg[2] / span)
				local sw = sx1 - sx0
				if sw >= 2 then
					G.panel(sx0, fldRowY + 2, max(2, sw - 2), 24, 4, C.inner, C.border)
					if sw >= 26 then
						G.icon("fields", seg[3], sx0 + 13, fldRowY + 14, 18)
						if sw >= 54 then
							G.txt(sx0 + 26, fldRowY + 8, seg[3], 12, C.ink, nil, nil, sw - 32)
						end
					end
				end
			end
		end
	end

	-- 3. Core Metrics Card (Honey/sec, Total honey, Backpack)
	local function drawCoreMetrics()
		local earned = tonumber(p.honey_earned) or 0
		local spent = tonumber(p.honey_spent) or 0
		G.panel(L.leftX, L.coreCardY, L.leftW, L.coreCardH, 10, C.card, C.border)

		local hpsY = L.coreCardY + 12
		local hpsPlotY, hpsPlotH = hpsY + 6, L.hpsH - 18
		G.txt(L.leftX + 16, hpsY + 24, "Honey per second", "14b", C.white)
		G.disk(L.leftX + 20, hpsY + 52, 3.2, C.green)
		G.txt(L.leftX + 29, hpsY + 46, "Gather", 12, C.muted)
		G.disk(L.leftX + 20, hpsY + 68, 3.2, C.gold)
		G.txt(L.leftX + 29, hpsY + 62, "Convert", 12, C.muted)
		G.disk(L.leftX + 20, hpsY + 84, 3.2, C.slate)
		G.txt(L.leftX + 29, hpsY + 78, "Other", 12, C.muted)

		local hpsArr, hpsPeak, hpsPeakIdx, hpsSum = {}, 0, 0, 0
		for i = 0, D.rateCount do
			local v = max(0, tonumber(ratesMap[tostring(i)]) or 0)
			hpsArr[i + 1] = v
			hpsSum += v
			if v > hpsPeak then
				hpsPeak = v
				hpsPeakIdx = i
			end
		end
		local hpsLimit = max(hpsPeak, 1)
		local hpsAvg = earned > 0 and (earned / max(1, span)) or (hpsSum / max(1, #hpsArr))

		G.plotBg(L.plotX, hpsPlotY, L.plotW, hpsPlotH, false)
		for i = 0, 2 do
			local gy = hpsPlotY + round(hpsPlotH * i / 2)
			G.box(L.plotX, gy, L.plotW, 1, C.grid)
			G.txt(L.plotX - 8, gy - 6, i == 2 and "0" or F.axis(hpsLimit * (2 - i) / 2), 12, C.dim, "r")
		end
		G.curve(L.plotX, hpsPlotY, L.plotW, hpsPlotH, hpsArr, hpsLimit, C.green, 0.34, true)

		local avgW = G.txt(L.statX, hpsPlotY + floor(hpsPlotH / 2) - 16, F.fmt(hpsAvg, true), "16b", C.white)
		G.txt(L.statX + avgW + 6, hpsPlotY + floor(hpsPlotH / 2) - 13, "average", 12, C.muted)
		G.txt(L.statX, hpsPlotY + floor(hpsPlotH / 2) + 4, F.fmt(hpsPeak, true) .. " peak, at " .. F.clock(startTs + hpsPeakIdx * 60), 12, C.muted, nil, nil, L.leftX + L.leftW - L.statX - 10)

		-- Total honey
		maybeYield()
		local totY = L.coreCardY + L.hpsH + 8
		G.box(L.leftX + 14, totY - 4, L.leftW - 28, 1, C.divider)
		local totPlotY, totPlotH = totY + 10, L.totalHoneyH - 22
		G.txt(L.leftX + 16, totPlotY + floor(totPlotH / 2) - 8, "Total honey", "14b", C.white)
		local totArr, totMin, totMax = {}, nil, nil
		for i = 0, D.rateCount do
			local v = tonumber(p.honey_values and p.honey_values[tostring(i)])
			if v then
				table.insert(totArr, v)
				totMin = min(totMin or v, v)
				totMax = max(totMax or v, v)
			end
		end
		G.plotBg(L.plotX, totPlotY, L.plotW, totPlotH, true)
		G.box(L.plotX, totPlotY, L.plotW, 1, C.grid)
		G.box(L.plotX, totPlotY + totPlotH - 1, L.plotW, 1, C.grid)
		if #totArr >= 1 then
			if totMin == totMax then totMax = totMin + 1 end
			G.txt(L.plotX - 8, totPlotY - 4, F.fmt(totMax, true), 12, C.dim, "r")
			G.txt(L.plotX - 8, totPlotY + totPlotH - 11, F.fmt(totMin, true), 12, C.dim, "r")
			local normArr = {}
			for i, v in ipairs(totArr) do normArr[i] = v - totMin end
			G.curve(L.plotX, totPlotY, L.plotW, totPlotH, normArr, totMax - totMin, C.green, 0.24, false)
		end
		local ew = G.txt(L.statX, totPlotY + floor(totPlotH / 2) - 14, (earned >= 0 and "+" or "-") .. F.fmt(abs(earned), true), "16b", C.white)
		G.txt(L.statX + ew + 6, totPlotY + floor(totPlotH / 2) - 11, "this hour", 12, C.muted)
		if spent > 0 then
			G.txt(L.statX, totPlotY + floor(totPlotH / 2) + 6, F.fmt(spent, true) .. " spent", 12, C.muted)
		end

		-- Backpack (smooth continuous 24-bit vertical gradient + sub-pixel AA top!)
		maybeYield()
		local bagY = totY + L.totalHoneyH + 8
		G.box(L.leftX + 14, bagY - 4, L.leftW - 28, 1, C.divider)
		local bagPlotY, bagPlotH = bagY + 10, L.bagH - 22
		G.txt(L.leftX + 16, bagPlotY + floor(bagPlotH / 2) - 8, "Backpack", "14b", C.white)
		G.plotBg(L.plotX, bagPlotY, L.plotW, bagPlotH, false)
		for i, lbl in ipairs({ "100%", "50%", "0%" }) do
			local gy = bagPlotY + round(bagPlotH * (i - 1) / 2)
			G.box(L.plotX, gy, L.plotW, 1, C.grid)
			G.txt(L.plotX - 8, gy - 6, lbl, 12, C.dim, "r")
		end

		local darkForest = intRgb(0x21523a)
		local rowGrad = {}
		for j = 1, bagPlotH do
			local frac = (j - 1) / max(1, bagPlotH - 1)
			if frac < 0.45 then
				rowGrad[j] = lerpRgb(darkForest, C.teal, frac / 0.45)
			elseif frac < 0.68 then
				rowGrad[j] = lerpRgb(C.teal, C.gold, (frac - 0.45) / 0.23)
			elseif frac < 0.85 then
				rowGrad[j] = lerpRgb(C.gold, C.orange, (frac - 0.68) / 0.17)
			else
				rowGrad[j] = lerpRgb(C.orange, C.red, (frac - 0.85) / 0.15)
			end
		end

		local bpMap = p.backpack_values or {}
		local fullSecs, fullGatherSecs = 0, 0
		for s = 0, span do
			local v = tonumber(bpMap[tostring(s)])
			if v and v >= 98 then
				fullSecs += 1
				if D.statusAt(s) == 1 then fullGatherSecs += 1 end
			end
		end
		local prevBp = 0
		for i = 0, L.plotW - 1 do
			local sExact = i * span / max(1, L.plotW - 1)
			local s0 = floor(sExact)
			local v0 = tonumber(bpMap[tostring(s0)])
			local v1 = tonumber(bpMap[tostring(min(span, s0 + 1))])
			local v = (v0 and v1) and (v0 + (v1 - v0) * (sExact - s0)) or v0 or v1
			if v then prevBp = clamp(v, 0, 100) end
			local exactH = prevBp * bagPlotH / 100
			local fullH = floor(exactH)
			local fracTop = exactH - fullH
			local px = L.plotX + i
			for j = 1, fullH do
				local gc = rowGrad[j]
				G.putRGB(px, bagPlotY + bagPlotH - j, gc[1], gc[2], gc[3])
			end
			if fracTop > 0.01 and fullH < bagPlotH then
				local gc = rowGrad[fullH + 1]
				G.blendRGB(px, bagPlotY + bagPlotH - fullH - 1, gc[1], gc[2], gc[3], fracTop)
			end
			if i % 128 == 0 then maybeYield() end
		end

		local fw = G.txt(L.statX, bagPlotY + floor(bagPlotH / 2) - 14, F.durShort(fullSecs), "16b", C.white)
		G.txt(L.statX + fw + 6, bagPlotY + floor(bagPlotH / 2) - 11, "full", 12, C.muted)
		G.txt(L.statX, bagPlotY + floor(bagPlotH / 2) + 6, F.durShort(fullGatherSecs) .. " of it while gathering", 12, C.muted, nil, nil, L.leftX + L.leftW - L.statX - 10)
	end

	-- 4. Adaptive Buff Rows
	local function drawBuffRows()
		G.timeAxis(L.buffStartY - 17)
		for _, ay in ipairs(L.buffAxisYs) do
			G.timeAxis(ay)
		end

		for i, def in ipairs(D.activeBuffRows) do
			local ry, rh = L.buffRowYs[i], def.h
			G.panel(L.leftX, ry, L.leftW, rh, 8, C.card, C.border)

			local midY = ry + floor(rh / 2)
			local icSz = rh >= 48 and 28 or 24
			if def.icon == "bear" then
				G.icon("bearVariants", "bear1", L.leftX + 26, midY, icSz)
			else
				G.icon("buffs", def.icon, L.leftX + 26, midY, icSz)
			end

			local lbl = def.label
			if G.textLen(lbl, "14b") > 108 and lbl:find(" ") then
				local sp = lbl:find(" ")
				G.txt(L.leftX + 48, midY - 14, lbl:sub(1, sp - 1), "14b", C.white, nil, nil, 112)
				G.txt(L.leftX + 48, midY + 1, lbl:sub(sp + 1), "14b", C.white, nil, nil, 112)
			else
				G.txt(L.leftX + 48, midY - 8, lbl, "14b", C.white, nil, nil, 114)
			end

			local py, ph = ry + 6, rh - 12
			G.plotBg(L.plotX, py, L.plotW, ph, true)

			local st = def.stats
			if def.kind == "boosts" then
				local lim = 10
				if max(D.redBoost.peak, D.blueBoost.peak) > 10 then
					lim = ceil(max(D.redBoost.peak, D.blueBoost.peak) / 2) * 2
				end
				for t = 0, 2 do
					local gy = py + round(ph * t / 2)
					G.box(L.plotX, gy, L.plotW, 1, C.grid)
					G.txt(L.plotX - 8, gy - 6, F.axis(lim * (2 - t) / 2), 12, C.dim, "r")
				end
				if D.redBoost.active then
					G.curve(L.plotX, py, L.plotW, ph, D.redBoost.arr, lim, C.red, 0.26, false)
				end
				if D.blueBoost.active then
					G.curve(L.plotX, py, L.plotW, ph, D.blueBoost.arr, lim, C.blue, 0.22, false)
				end
				local c1, c2 = L.statX + 102, L.statX + 158
				G.txt(c1, ry + 8, "uptime", 12, C.dim, "r")
				G.txt(c2, ry + 8, "at x10", 12, C.dim, "r")
				G.disk(L.statX + 4, ry + 30, 3.2, C.blue)
				G.txt(L.statX + 12, ry + 24, "Blue", 12, C.ink)
				G.txt(c1, ry + 24, round(D.blueBoost.uptime) .. "%", "14b", C.white, "r")
				G.txt(c2, ry + 24, round(D.blueBoost.at10) .. "%", "14b", C.white, "r")
				G.disk(L.statX + 4, ry + 46, 3.2, C.red)
				G.txt(L.statX + 12, ry + 40, "Red", 12, C.ink)
				G.txt(c1, ry + 40, round(D.redBoost.uptime) .. "%", "14b", C.white, "r")
				G.txt(c2, ry + 40, round(D.redBoost.at10) .. "%", "14b", C.white, "r")
			elseif def.kind == "val" or def.kind == "star" or def.kind == "stack10" or def.kind == "stack" then
				local yMin = def.yMin or 0
				local lim = def.cap or max(st.peak, 1)
				if def.kind == "stack10" then
					lim = st.peak > 10 and (ceil(st.peak / 2) * 2) or 10
				elseif def.key == "flameheat" then
					lim = st.peak > 2.05 and ceil(st.peak) or 2
					if st.peak <= 1 then yMin = 0 end
				elseif def.kind == "star" then
					lim = max(100, ceil(st.peak / 50) * 50)
				elseif def.key == "fieldcorruption" then
					lim = st.peak > 10 and (ceil(st.peak / 5) * 5) or 10
				elseif def.kind == "val" then
					lim = max(st.peak, 1)
				else
					lim = max(def.cap or 1, ceil(st.peak))
				end

				if def.ticks == 3 then
					for t = 0, 2 do
						local gy = py + round(ph * t / 2)
						G.box(L.plotX, gy, L.plotW, 1, C.grid)
						local vTick = yMin + (lim - yMin) * (2 - t) / 2
						G.txt(L.plotX - 8, gy - 6, F.axis(vTick), 12, C.dim, "r")
					end
				else
					G.box(L.plotX, py, L.plotW, 1, C.grid)
					G.box(L.plotX, py + ph - 1, L.plotW, 1, C.grid)
					G.txt(L.plotX - 8, py - 4, F.axis(lim), 12, C.dim, "r")
					G.txt(L.plotX - 8, py + ph - 11, F.axis(yMin), 12, C.dim, "r")
				end
				G.curve(L.plotX, py, L.plotW, ph, st.arr, lim, def.color, 0.26, false, yMin)

				local maxStatW = L.leftX + L.leftW - L.statX - 8
				if def.key == "balloonpollen" then
					local w1 = G.txt(L.statX, midY - 14, F.fmt(st.avg, true), "16b", C.white)
					G.txt(L.statX + w1 + 5, midY - 11, "average", 12, C.muted)
					G.txt(L.statX, midY + 4, F.fmt(st.peak, true) .. " peak", 12, C.muted, nil, nil, maxStatW)
				elseif def.kind == "stack10" then
					local w1 = G.txt(L.statX, midY - 14, round(st.uptime) .. "%", "16b", C.white)
					G.txt(L.statX + w1 + 5, midY - 11, "uptime", 12, C.muted)
					G.txt(L.statX, midY + 4, "x" .. F.stackVal(st.avg) .. " average, x10 for " .. round(st.at10) .. "%", 12, C.muted, nil, nil, maxStatW)
				elseif def.kind == "stack" then
					local w1 = G.txt(L.statX, midY - 14, round(st.uptime) .. "%", "16b", C.white)
					G.txt(L.statX + w1 + 5, midY - 11, "uptime", 12, C.muted)
					G.txt(L.statX, midY + 4, "x" .. F.stackVal(st.avg) .. " average, x" .. F.stackVal(st.peak) .. " peak", 12, C.muted, nil, nil, maxStatW)
				else
					local w1 = G.txt(L.statX, midY - 14, round(st.uptime) .. "%", "16b", C.white)
					G.txt(L.statX + w1 + 5, midY - 11, "uptime", 12, C.muted)
					G.txt(L.statX, midY + 4, F.stackVal(st.avg) .. " average, " .. F.stackVal(st.peak) .. " peak", 12, C.muted, nil, nil, maxStatW)
				end
			elseif def.kind == "mark" then
				local lim = max(1, st.peak)
				for xOff = 0, L.plotW - 1 do
					local v = st.arr[1 + round(xOff * D.buffCount / max(1, L.plotW - 1))] or 0
					if v > 0 then
						local bh = max(4, round(clamp(v / lim, 0, 1) * (ph - 2)))
						G.box(L.plotX + xOff, py + ph - bh, 1, bh, def.color, 0.78)
					end
				end
				local w1 = G.txt(L.statX, midY - 8, round(st.uptime) .. "%", "14b", C.white)
				G.txt(L.statX + w1 + 5, midY - 7, "uptime", 12, C.muted)
			else
				for xOff = 0, L.plotW - 1 do
					if (st.arr[1 + round(xOff * D.buffCount / max(1, L.plotW - 1))] or 0) > 0 then
						G.box(L.plotX + xOff, py + 2, 1, ph - 4, def.color, 0.75)
					end
				end
				local w1 = G.txt(L.statX, midY - 8, round(st.uptime) .. "%", "14b", C.white)
				G.txt(L.statX + w1 + 5, midY - 7, "uptime", 12, C.muted)
			end
			maybeYield()
		end

		G.timeAxis(L.bottomAxisY)
		if #D.inactiveNames > 0 then
			G.txt(L.leftX + 4, L.footerY, "Not active this hour: " .. table.concat(D.inactiveNames, ", "), 12, C.dim, nil, nil, L.leftW - 8)
		end
	end

	-- 5. Right Sidebar (6 Cards)
	local function drawSidebar()
		local sx, sw = L.sideX, L.sideW
		local function sideCard(y, h, title, rightHdr1, rightHdr2)
			G.panel(sx, y, sw, h, 10, C.card, C.border)
			G.txt(sx + 16, y + 13, title, "16b", C.white)
			if rightHdr1 then
				G.txt(sx + sw - (rightHdr2 and 78 or 16), y + 16, rightHdr1, 12, C.muted, "r")
			end
			if rightHdr2 then
				G.txt(sx + sw - 16, y + 16, rightHdr2, 12, C.muted, "r")
			end
		end

		-- Time Card with 4x4 Supersampled Anti-Aliased Pie Chart
		sideCard(L.rTimeY, L.rTimeH, "Time", "This hour", "Session")
		local hg = tonumber(p.hourGatherTime) or 0
		local hc = tonumber(p.hourConvertTime) or 0
		local ho = tonumber(p.hourOtherTime) or 0
		local hTot = max(1, hg + hc + ho)
		local sg = tonumber(p.gatherTime) or 0
		local sc = tonumber(p.convertTime) or 0
		local so = tonumber(p.otherTime) or 0
		local sTot = max(1, sg + sc + so)

		local hgp = round(hg / hTot * 100)
		local hcp = min(100 - hgp, round(hc / hTot * 100))
		local sgp = round(sg / sTot * 100)
		local scp = min(100 - sgp, round(sc / sTot * 100))

		local pieCX, pieCY, pieR = sx + 64, L.rTimeY + 99, 43
		local pieRSq = pieR * pieR
		local gFrac, cFrac = hg / hTot, hc / hTot
		local gcFrac = gFrac + cFrac
		local twoPi = math.pi * 2
		local function nearAngle(a, target, tol)
			local d = abs(a - target)
			if d > 0.5 then d = 1 - d end
			return d <= tol
		end
		for py = pieCY - pieR - 2, pieCY + pieR + 2 do
			for px = pieCX - pieR - 2, pieCX + pieR + 2 do
				local cdx = (px + 0.5) - pieCX
				local cdy = (py + 0.5) - pieCY
				local cdist = sqrt(cdx * cdx + cdy * cdy)
				if cdist <= pieR + 1.2 then
					local cAng = (math.atan2(cdx, -cdy) / twoPi + 1) % 1
					local angTol = 1.6 / max(2, cdist) / twoPi
					local needAA = cdist >= pieR - 1.2 or cdist <= 3.0
						or nearAngle(cAng, 0, angTol)
						or (gFrac > 0 and gFrac < 1 and nearAngle(cAng, gFrac, angTol))
						or (cFrac > 0 and gcFrac < 1 and nearAngle(cAng, gcFrac, angTol))
					if not needAA then
						local c = cAng < gFrac and C.greenBright or (cAng < gcFrac and C.gold or C.slate)
						G.putRGB(px, py, c[1], c[2], c[3])
					else
						local sr, sgC, sb, covSum = 0, 0, 0, 0
						for sy = 0, 3 do
							local dy = (py + (sy + 0.5) * 0.25) - pieCY
							for sxSub = 0, 3 do
								local dx = (px + (sxSub + 0.5) * 0.25) - pieCX
								if dx * dx + dy * dy <= pieRSq then
									local ang = (math.atan2(dx, -dy) / twoPi + 1) % 1
									local c = ang < gFrac and C.greenBright or (ang < gcFrac and C.gold or C.slate)
									sr += c[1]
									sgC += c[2]
									sb += c[3]
									covSum += 1
								end
							end
						end
						if covSum > 0 then
							G.blendRGB(px, py, sr / covSum, sgC / covSum, sb / covSum, covSum / 16)
						end
					end
				end
			end
		end
		maybeYield()

		for i, tr in ipairs({
			{ "Gather", C.greenBright, hgp, hg, sgp, sg },
			{ "Convert", C.gold, hcp, hc, scp, sc },
			{ "Other", C.slate, max(0, 100 - hgp - hcp), ho, max(0, 100 - sgp - scp), so },
		}) do
			local ty = L.rTimeY + 47 + (i - 1) * 38
			G.disk(sx + 124, ty + 7, 3.2, tr[2])
			G.txt(sx + 134, ty + 1, tr[1], 12, C.ink)
			G.txt(sx + sw - 78, ty, tr[3] .. "%", "14b", C.white, "r")
			G.txt(sx + sw - 78, ty + 16, F.durShort(tr[4]), 12, C.dim, "r")
			G.txt(sx + sw - 16, ty, tr[5] .. "%", "14b", C.white, "r")
			G.txt(sx + sw - 16, ty + 16, F.durShort(tr[6]), 12, C.dim, "r")
		end

		-- Highlights Card
		sideCard(L.rHighY, L.rHighH, "Highlights")
		local earned = tonumber(p.honey_earned) or 0
		local gatherRate = hg >= 10 and (earned / hg * 3600) or nil
		local best10Delta, best10At = nil, nil
		if type(p.honey_values) == "table" then
			for m = 0, D.rateCount do
				local vStart = tonumber(p.honey_values[tostring(m)])
				local mEnd = min(D.rateCount, m + 10)
				local vEnd = tonumber(p.honey_values[tostring(mEnd)])
				if vStart and vEnd and mEnd > m then
					local d = vEnd - vStart
					if not best10Delta or d > best10Delta then
						best10Delta = d
						best10At = startTs + m * 60
					end
				end
			end
		end
		local longestGather, longestGatherAt, longestOther, longestOtherAt = 0, nil, 0, nil
		for _, seg in ipairs(D.statusSegs) do
			local d = seg[2] - seg[1]
			if seg[3] == 1 and d > longestGather then
				longestGather, longestGatherAt = d, startTs + seg[1]
			elseif seg[3] == 3 and d > longestOther then
				longestOther, longestOtherAt = d, startTs + seg[1]
			end
		end

		for i, hr in ipairs({
			{ "Honey per hour of gathering", gatherRate and F.fmt(gatherRate, true) or "-", "" },
			{ "Best 10 minutes", best10Delta and F.fmt(best10Delta, true) or "-", best10At and ("at " .. F.clock(best10At)) or "" },
			{ "Longest gathering", longestGather > 0 and F.durShort(longestGather) or "-", longestGatherAt and ("at " .. F.clock(longestGatherAt)) or "" },
			{ "Longest other activity", longestOther > 0 and F.durShort(longestOther) or "-", longestOtherAt and ("at " .. F.clock(longestOtherAt)) or "" },
		}) do
			local hy = L.rHighY + 43 + (i - 1) * 26
			G.txt(sx + 16, hy, hr[1], 12, C.muted)
			if hr[3] ~= "" then
				G.txt(sx + sw - 16, hy, hr[3], 12, C.dim, "r")
				G.txt(sx + sw - 76, hy - 1, hr[2], "14b", C.white, "r")
			else
				G.txt(sx + sw - 16, hy - 1, hr[2], "14b", C.white, "r")
			end
		end

		-- Buffs Card (EXACT 58x58 Native HD Static Buffs + Smooth SDF/16-Level AA Nectar Tiles!)
		sideCard(L.rBuffY, L.rBuffH, "Buffs")
		local tileSz, tileGap = 58, 9
		local tileStartX = sx + floor((sw - (tileSz * 5 + tileGap * 4)) / 2)
		for i, stTile in ipairs({
			{ key = "clock",        full = "Wealth Clock", l1 = "Wealth",  l2 = "Clock" },
			{ key = "blessing",     full = nil,            l1 = "Balloon", l2 = "Blessing" },
			{ key = "bloat",        full = "Bubble Bloat", l1 = "Bubble",  l2 = "Bloat" },
			{ key = "tideblessing", full = "Tide Blessing",l1 = "Tide",    l2 = "Blessing" },
			{ key = "mondo",        full = nil,            l1 = "Mondo",   l2 = "Blessing" },
		}) do
			local tx = tileStartX + (i - 1) * (tileSz + tileGap)
			local ty = L.rBuffY + 43
			local count = tonumber(sbv[stTile.key]) or 0
			G.icon("buffs", stTile.key, tx + tileSz * 0.5, ty + tileSz * 0.5, tileSz, count <= 0)
			G.txtOutlined(tx + tileSz - 4, ty + tileSz - 16, "x" .. count, "14b", C.white, C.black, "r")
			if stTile.full and G.textLen(stTile.full, 12) <= tileSz + 7 then
				G.txt(tx + floor(tileSz / 2), ty + tileSz + 6, stTile.full, 12, C.muted, "c")
			else
				G.txt(tx + floor(tileSz / 2), ty + tileSz + 5, stTile.l1, 12, C.muted, "c")
				G.txt(tx + floor(tileSz / 2), ty + tileSz + 18, stTile.l2, 12, C.muted, "c")
			end
			maybeYield()
		end

		for i, nt in ipairs(NECTAR_STYLES) do
			local tx = tileStartX + (i - 1) * (tileSz + tileGap)
			local ty = L.rBuffY + 145
			local pct = clamp(round(tonumber(sbv[nt.name:lower()]) or 0), 0, 100)
			G.nectarTile(tx, ty, tileSz, 9, pct, nt)
			G.txtOutlined(tx + tileSz - 4, ty + tileSz - 16, pct .. "%", "14b", C.white, C.black, "r")
			G.txt(tx + floor(tileSz / 2), ty + tileSz + 6, nt.name, 12, C.muted, "c", nil, tileSz + 7)
			maybeYield()
		end

		-- Stats Card
		maybeYield()
		sideCard(L.rStatY, L.rStatH, "Stats", "Session", "This hour")
		local statsNow, statsOld = p.stats or {}, p.statsold
		for i, sr in ipairs({
			{ "Quests Done", "Quests done" },
			{ "Total Boss Kills", "Boss kills" },
			{ "Total Bug Kills", "Bug kills" },
			{ "Total Vicious Kills", "Vicious Bee kills" },
			{ "Total Windy Kills", "Windy Bee kills" },
			{ "Total Sprouts", "Sprouts" },
			{ "Total Planters", "Planters" },
			{ "Collected Tickets", "Tickets" },
			{ "Disconnects", "Disconnects" },
		}) do
			local sy = L.rStatY + 43 + (i - 1) * 26
			if i > 1 then G.box(sx + 16, sy - 4, sw - 32, 1, C.divider) end
			local totalVal = tonumber(statsNow[sr[1]]) or 0
			local deltaVal = statsOld and (totalVal - (tonumber(statsOld[sr[1]]) or 0)) or nil
			G.txt(sx + 16, sy + 1, sr[2], 12, C.muted)
			G.txt(sx + sw - 78, sy, F.fmt(totalVal), "14b", C.white, "r")
			if deltaVal and deltaVal > 0 then
				G.txt(sx + sw - 16, sy, "+" .. F.fmt(deltaVal), "14b", C.green, "r")
			else
				G.txt(sx + sw - 16, sy + 1, "-", 12, C.dim, "r")
			end
		end

		-- Planters Card
		maybeYield()
		sideCard(L.rPlanY, L.rPlanH, "Planters", "Ready")
		local planters = p.planters or {}
		if #planters == 0 then
			G.txt(sx + floor(sw / 2), L.rPlanY + floor(L.rPlanH / 2), "No active planters", 14, C.muted, "c")
		else
			for i = 1, min(3, #planters) do
				local item = planters[i]
				local py = L.rPlanY + 47 + (i - 1) * 54
				if i > 1 then G.box(sx + 16, py - 6, sw - 32, 1, C.divider) end
				local pName = tostring(item.name or "Planter")
				G.icon("planters", pName, sx + 34, py + 19, 38)
				G.txt(sx + 60, py + 4, pName, "14b", C.white, nil, nil, sw - 144)
				local subInfo = tostring(item.field or "")
				if item.nectar and item.nectar ~= "" and item.nectar ~= "Unknown" then
					subInfo = subInfo .. ", " .. tostring(item.nectar)
				end
				G.txt(sx + 60, py + 23, subInfo, 12, C.muted, nil, nil, sw - 144)

				local remSec = tonumber(item.remaining)
				if remSec and remSec > 0 then
					G.txt(sx + sw - 16, py + 4, F.clock(nowTs + remSec), "14b", C.white, "r")
					G.txt(sx + sw - 16, py + 23, "in " .. F.durShort(remSec), 12, C.dim, "r")
				else
					G.txt(sx + sw - 16, py + 4, tostring(item.time or "-"), "14b", C.white, "r")
				end
			end
		end

		-- Gathering by field Card
		maybeYield()
		sideCard(L.rFieldY, L.rFieldH, "Gathering by field")
		if #D.gatherByField == 0 then
			G.txt(sx + floor(sw / 2), L.rFieldY + floor(L.rFieldH / 2) + 4, "No field gathering yet", 12, C.muted, "c")
		else
			local topSecs = max(1, D.gatherByField[1].secs)
			for i = 1, min(6, #D.gatherByField) do
				local gf = D.gatherByField[i]
				local fy = L.rFieldY + 47 + (i - 1) * 38
				G.icon("fields", gf.name, sx + 27, fy + 11, 22)
				G.txt(sx + 44, fy + 2, gf.name, 12, C.ink, nil, nil, sw - 126)
				G.txt(sx + sw - 16, fy + 1, F.durShort(gf.secs), "14b", C.white, "r")
				local barX = sx + 44
				local trackW = sw - 60
				G.panel(barX, fy + 22, trackW, 5, 2.5, C.inner)
				G.panel(barX, fy + 22, max(5, round(trackW * gf.secs / topSecs)), 5, 2.5, C.greenBright)
			end
		end
	end

	-- 6. Fast True-Color 24-bit PNG Encoder with RFC 1951 Fixed-Huffman DEFLATE
	-- Exploits vertical row repeats (dist = stride) and horizontal solid RGB runs (dist = 3)
	-- via buffer.readu32 for ~20x-30x compression in pure Luau (~250-450 KB output).
	local function encodePng()
		local bxor, rshift, lshift, band, bor = bit32.bxor, bit32.rshift, bit32.lshift, bit32.band, bit32.bor
		local function be(n)
			return string.char(floor(n / 16777216) % 256, floor(n / 65536) % 256, floor(n / 256) % 256, n % 256)
		end

		local function revBits(v, n)
			local r = 0
			for _ = 1, n do
				r = bor(lshift(r, 1), band(v, 1))
				v = rshift(v, 1)
			end
			return r
		end

		-- Precompute Fixed-Huffman literal/length code tables (RFC 1951 section 3.2.6)
		local litCode, litLen = {}, {}
		for i = 0, 143 do litCode[i] = revBits(48 + i, 8); litLen[i] = 8 end
		for i = 144, 255 do litCode[i] = revBits(400 + (i - 144), 9); litLen[i] = 9 end
		for i = 256, 279 do litCode[i] = revBits(i - 256, 7); litLen[i] = 7 end
		for i = 280, 287 do litCode[i] = revBits(192 + (i - 280), 8); litLen[i] = 8 end

		-- Precompute length -> (packed huffman+extra bits, total bit count) for lengths 3..258
		local lenVal, lenBits = {}, {}
		do
			local lBase = { 3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258 }
			local lExtra = { 0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0 }
			for ci = 1, 29 do
				local sym = 256 + ci
				local hc, hl = litCode[sym], litLen[sym]
				local eb = lExtra[ci]
				local b0 = lBase[ci]
				local b1 = ci == 29 and 258 or (lBase[ci + 1] - 1)
				for mLen = b0, b1 do
					lenVal[mLen] = bor(hc, lshift(mLen - b0, hl))
					lenBits[mLen] = hl + eb
				end
			end
		end

		-- Precompute distance encoding helper for fixed 5-bit distance codes
		local dBase = { 1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577 }
		local dExtra = { 0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13 }
		local function packDist(dist)
			for i = 30, 1, -1 do
				if dist >= dBase[i] then
					local dc = revBits(i - 1, 5)
					return bor(dc, lshift(dist - dBase[i], 5)), 5 + dExtra[i]
				end
			end
			return 0, 5
		end
		local dist3Val, dist3Bits = packDist(3)
		local distStrideVal, distStrideBits = packDist(L.stride)
		local canUseStride = L.stride <= 32768

		-- Fast output byte-chunk writer (localized buffer calls + 3ms time-budget yielding)
		local outCap = 262144
		local outBuf = buffer.create(outCap)
		local outLen = 0
		local outChunks = { string.char(120, 1) }
		local bitAcc, bitCnt = 3, 3 -- BFINAL=1, BTYPE=01 (Fixed Huffman)

		local function flushOutBuf()
			if outLen > 0 then
				table.insert(outChunks, bufReadstr(outBuf, 0, outLen))
				outLen = 0
			end
		end
		local function putBits(val, n)
			bitAcc = bor(bitAcc, lshift(val, bitCnt))
			bitCnt += n
			while bitCnt >= 8 do
				if outLen >= outCap then flushOutBuf() end
				bufWriteu8(outBuf, outLen, band(bitAcc, 255))
				outLen += 1
				bitAcc = rshift(bitAcc, 8)
				bitCnt -= 8
			end
		end

		local total = buffer.len(pixels)
		local stride = L.stride
		local pos = 0
		local yieldStep = 0

		while pos < total do
			local rem = total - pos
			local maxM = rem < 258 and rem or 258
			local bestLen, bestDistVal, bestDistBits = 0, 0, 0

			-- Candidate 1: Vertical scanline copy (dist = stride)
			if canUseStride and pos >= stride and maxM >= 4 then
				local pPrev = pos - stride
				if bufReadu32(pixels, pos) == bufReadu32(pixels, pPrev) then
					local m = 4
					while m + 4 <= maxM and bufReadu32(pixels, pos + m) == bufReadu32(pixels, pPrev + m) do
						m += 4
					end
					while m < maxM and bufReadu8(pixels, pos + m) == bufReadu8(pixels, pPrev + m) do
						m += 1
					end
					bestLen, bestDistVal, bestDistBits = m, distStrideVal, distStrideBits
				end
			end

			-- Candidate 2: Horizontal solid RGB pixel run (dist = 3)
			if bestLen < 258 and pos >= 3 and maxM >= 4 then
				local p3 = pos - 3
				if bufReadu32(pixels, pos) == bufReadu32(pixels, p3) then
					local m = 4
					while m + 4 <= maxM and bufReadu32(pixels, pos + m) == bufReadu32(pixels, p3 + m) do
						m += 4
					end
					while m < maxM and bufReadu8(pixels, pos + m) == bufReadu8(pixels, p3 + m) do
						m += 1
					end
					if m > bestLen or (m == bestLen and m >= 4) then
						bestLen, bestDistVal, bestDistBits = m, dist3Val, dist3Bits
					end
				end
			end

			if bestLen >= 4 then
				putBits(lenVal[bestLen], lenBits[bestLen])
				putBits(bestDistVal, bestDistBits)
				pos += bestLen
			else
				local b = bufReadu8(pixels, pos)
				putBits(litCode[b], litLen[b])
				pos += 1
			end

			if yieldFn then
				yieldStep += 1
				if yieldStep >= 1024 then
					yieldStep = 0
					maybeYield()
				end
			end
		end

		-- End-of-block symbol 256 (7 bits of 0) + flush remaining bits
		putBits(litCode[256], litLen[256])
		if bitCnt > 0 then
			if outLen >= outCap then flushOutBuf() end
			bufWriteu8(outBuf, outLen, band(bitAcc, 255))
			outLen += 1
		end
		flushOutBuf()
		maybeYield()

		-- Fast u32-batched Adler32 over uncompressed pixels with 3ms frame-budget yielding
		local adA, adB = 1, 0
		local pAd = 0
		local adBlock = 0
		while pAd < total do
			local blockEnd = min(total, pAd + 5552)
			while pAd + 4 <= blockEnd do
				local v = bufReadu32(pixels, pAd)
				adA += band(v, 255); adB += adA
				adA += band(rshift(v, 8), 255); adB += adA
				adA += band(rshift(v, 16), 255); adB += adA
				adA += rshift(v, 24); adB += adA
				pAd += 4
			end
			while pAd < blockEnd do
				adA += bufReadu8(pixels, pAd)
				adB += adA
				pAd += 1
			end
			adA %= 65521
			adB %= 65521
			adBlock += 1
			if yieldFn and adBlock % 4 == 0 then
				maybeYield()
			end
		end
		table.insert(outChunks, be(adB * 65536 + adA))
		local idatPayload = table.concat(outChunks)
		maybeYield()

		-- CRC32 only hashes the small compressed IDAT payload (~650 KB) with 3ms frame-budget yielding
		local strByte = string.byte
		local crc = {}
		for i = 0, 255 do
			local n = i
			for _ = 1, 8 do
				n = bxor(rshift(n, 1), n % 2 == 1 and 0xedb88320 or 0)
			end
			crc[i] = n
		end
		local function chunk(kind, data)
			local hash = 4294967295
			local function update(s)
				for i = 1, #s do
					hash = bxor(rshift(hash, 8), crc[band(bxor(hash, strByte(s, i)), 255)])
					if yieldFn and i % 16384 == 0 then maybeYield() end
				end
			end
			update(kind)
			update(data)
			return be(#data) .. kind .. data .. be(bit32.bnot(hash))
		end

		return "\137PNG\r\n\26\n"
			.. chunk("IHDR", be(L.W) .. be(L.H) .. string.char(8, 2, 0, 0, 0))
			.. chunk("IDAT", idatPayload)
			.. chunk("IEND", "")
	end

	drawHeaderAndKpi()
	maybeYield()
	drawActivityAndField()
	maybeYield()
	drawCoreMetrics()
	maybeYield()
	drawBuffRows()
	maybeYield()
	drawSidebar()
	maybeYield()
	return encodePng()
end
