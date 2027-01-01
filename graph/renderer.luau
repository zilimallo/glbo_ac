-- Modern z1 Dashboard / Natro Macro local indexed-PNG Hourly Report renderer.
-- Runs cleanly in Roblox Luau (with buffer + task.wait) and standalone luau.exe.
return function(config, glyphs, icons, p, seconds, series)
	local floor, round, ceil, max, min, abs, sqrt = math.floor, math.round, math.ceil, math.max, math.min, math.abs, math.sqrt
	local clamp = math.clamp
	local yieldFn = type(task) == "table" and task.wait or nil

	local span = max(10, floor(tonumber(seconds) or 3600))
	local nowTs = tonumber(p.time) or os.time()
	local startTs = nowTs - span
	local extra = (series and series.extra) or {}
	local ratesMap = (series and series.rates) or {}
	local currentHoney = (series and tonumber(series.current)) or 0
	local bv = p.buff_values or {}
	local sbv = p.static_buff_values or {}

	-- Safe palette manager (max 256 indexed PNG colors; nearest-RGB fallback prevents overflow).
	local paletteRGB, lookup = {}, {}
	local function color(rgb)
		rgb = floor(rgb) % 0x1000000
		local existing = lookup[rgb]
		if existing then return existing end
		local count = #paletteRGB
		if count < 256 then
			lookup[rgb] = count
			paletteRGB[count + 1] = rgb
			return count
		end
		local r1 = floor(rgb / 65536) % 256
		local g1 = floor(rgb / 256) % 256
		local b1 = rgb % 256
		local bestIdx, bestDist = 0, math.huge
		for i = 1, count do
			local c2 = paletteRGB[i]
			local dr = r1 - (floor(c2 / 65536) % 256)
			local dg = g1 - (floor(c2 / 256) % 256)
			local db = b1 - (c2 % 256)
			local d = dr * dr * 2 + dg * dg * 4 + db * db * 3
			if d < bestDist then
				bestDist = d
				bestIdx = i - 1
			end
		end
		lookup[rgb] = bestIdx
		return bestIdx
	end

	local C = {}
	do
		local DEFAULT_HEX = {
			bg = "#101012", card = "#18181c", border = "#26262d", inner = "#202026",
			plot = "#141418", plotDim = "#1a1a21", grid = "#26262e",
			white = "#f2f3f5", ink = "#d2d3d9", muted = "#9a9ca8", dim = "#6e707c",
			green = "#6fd87c", greenBright = "#94e480", slate = "#7c8c9e",
			gold = "#e8b84a", khaki = "#c9b468", blue = "#59a7ea",
			red = "#dc5858", crimson = "#c95462", pink = "#d884b4",
			purple = "#9f85e8", aqua = "#6cc7d4", orange = "#de8f45",
			brown = "#a67449", teal = "#55c48c", black = "#0d0e11",
		}
		local cfgColors = (config and config.colors) or {}
		for k, defHex in pairs(DEFAULT_HEX) do
			local hex = cfgColors[k] or defHex
			C[k] = color(tonumber(tostring(hex):sub(2), 16) or 0x888888)
		end
	end

	local mixCache = {}
	local function mix(a, b, t)
		local qt = round(clamp(t, 0, 1) * 16)
		local mk = a * 4352 + b * 17 + qt
		local cached = mixCache[mk]
		if cached then return cached end
		local ft = qt / 16
		local x, y = paletteRGB[a + 1], paletteRGB[b + 1]
		local r = round((floor(x / 65536) % 256) * (1 - ft) + (floor(y / 65536) % 256) * ft)
		local g = round((floor(x / 256) % 256) * (1 - ft) + (floor(y / 256) % 256) * ft)
		local bl = round((x % 256) * (1 - ft) + (y % 256) * ft)
		local res = color(r * 65536 + g * 256 + bl)
		mixCache[mk] = res
		return res
	end

	local pal = {}
	if icons and icons.palette then
		for i, rgb in ipairs(icons.palette) do
			pal[i + 34] = color(rgb)
		end
	end

	-- Formatting helpers grouped in a table to minimize registers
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
		if u == 1 then return tostring(round(n)) end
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
			{ kind = "boosts", key = "redboost", label = "Boosts", icon = "redboost", color = C.red, h = 58, always = true },
			{ kind = "val", key = "balloonpollen", label = "Balloon Pollen", icon = "balloonaura", color = C.aqua, h = 52 },
			{ kind = "star", key = activePassive, label = starInfo.label, icon = starInfo.icon, color = starInfo.color, h = 54 },
			{ kind = "stack10", key = "haste", label = "Haste", icon = "haste", color = C.ink, h = 54, cap = 10 },
			{ kind = "stack10", key = "focus", label = "Focus", icon = "focus", color = C.green, h = 54, cap = 10 },
			{ kind = "stack10", key = "precision", label = "Precision", icon = "precision", color = C.purple, h = 54, cap = 10 },
			{ kind = "stack", key = "inspire", label = "Inspire", icon = "inspire", color = C.gold, h = 52 },
			{ kind = "stack10", key = "bombcombo", label = "Bomb Combo", icon = "bombcombo", color = C.white, h = 54, cap = 10 },
			{ kind = "stack", key = "balloonaura", label = "Balloon Aura", icon = "balloonaura", color = C.blue, h = 52, cap = 10 },
			{ kind = "stack", key = "flameheat", label = "Flame Heat", icon = "flameheat", color = C.red, h = 52 },
			{ kind = "val", key = "fieldcorruption", label = "Field Corruption", icon = "fieldcorruption", color = C.purple, h = 52 },
		}
		local stripDefs = {
			{ kind = "mark", key = "honeymark", label = "Honey Mark", icon = "honeymark", color = C.gold, h = 34 },
			{ kind = "mark", key = "pollenmark", label = "Pollen Mark", icon = "pollenmark", color = C.khaki, h = 34 },
			{ kind = "mark", key = "precisemark", label = "Precise Mark", icon = "precisemark", color = C.crimson, h = 34 },
			{ kind = "strip", key = "melody", label = "Melody", icon = "melody", color = C.ink, h = 34 },
			{ kind = "strip", key = "bear", label = "Bear Morph", icon = "bear", color = C.brown, h = 34 },
			{ kind = "strip", key = "babylove", label = "Baby Love", icon = "babylove", color = C.aqua, h = 34 },
			{ kind = "strip", key = "jbshare", label = "Jelly Beans Share", icon = "jbshare", color = C.pink, h = 34 },
			{ kind = "strip", key = "guiding", label = "Guiding Star", icon = "guiding", color = C.khaki, h = 34 },
			{ kind = "strip", key = "festivemark", label = "Festive Mark", icon = "festivemark", color = C.teal, h = 34 },
			{ kind = "strip", key = "reindeerfetch", label = "Reindeer Fetch", icon = "reindeerfetch", color = C.crimson, h = 34 },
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

	-- Layout table computed dynamically BEFORE allocating pixel buffer
	local L = {}
	do
		L.W = 1640
		L.padX = 20
		L.leftX, L.leftW = L.padX, 1230
		L.sideX = L.leftX + L.leftW + 14
		L.sideW = L.W - L.padX - L.sideX
		L.plotX, L.plotW = L.leftX + 178, 862
		L.statX = L.plotX + L.plotW + 16
		L.kpiY, L.kpiH = 62, 92
		L.bodyTopY = L.kpiY + L.kpiH + 14
		L.actCardY, L.actCardH = L.bodyTopY + 20, 80
		L.coreCardY = L.actCardY + L.actCardH + 10
		L.hpsH, L.totalHoneyH, L.bagH = 152, 86, 98
		L.coreCardH = L.hpsH + L.totalHoneyH + L.bagH + 16
		L.buffStartY = L.coreCardY + L.coreCardH + 18

		local cur = L.buffStartY
		L.buffRowYs, L.buffAxisYs = {}, {}
		for i, def in ipairs(D.activeBuffRows) do
			L.buffRowYs[i] = cur
			cur += def.h + 4
			if i + 2 <= #D.activeBuffRows and (i == 6 or i == 12 or i == 18) then
				table.insert(L.buffAxisYs, cur + 2)
				cur += 22
			end
		end
		L.bottomAxisY = cur + 4
		L.footerY = L.bottomAxisY + 24
		local leftEndY = L.footerY + (#D.inactiveNames > 0 and 22 or 4)

		L.rTimeY, L.rTimeH = L.bodyTopY, 168
		L.rHighY, L.rHighH = L.rTimeY + L.rTimeH + 12, 152
		L.rBuffY, L.rBuffH = L.rHighY + L.rHighH + 12, 206
		L.rStatY, L.rStatH = L.rBuffY + L.rBuffH + 12, 290
		L.rPlanY = L.rStatY + L.rStatH + 12
		L.rPlanH = max(124, 56 + max(1, min(3, #(p.planters or {}))) * 52)
		L.rFieldY = L.rPlanY + L.rPlanH + 12
		L.rFieldH = max(92, 56 + max(1, min(6, #D.gatherByField)) * 34)
		local rightEndY = L.rFieldY + L.rFieldH

		L.H = max(leftEndY, rightEndY) + 20
		L.stride = L.W + 1
	end

	local pixels = buffer.create(L.stride * L.H)
	for row = 0, L.H - 1 do
		buffer.fill(pixels, row * L.stride + 1, C.bg, L.W)
	end

	-- Drawing primitives grouped in G table
	local G = {}
	do
		local W, H, stride = L.W, L.H, L.stride
		function G.box(x, y, w, h, c)
			x, y, w, h = round(x), round(y), round(w), round(h)
			local x0, x1 = max(0, x), min(W, x + w)
			local y0, y1 = max(0, y), min(H, y + h)
			if x1 <= x0 or y1 <= y0 then return end
			local spanW = x1 - x0
			for row = y0, y1 - 1 do
				buffer.fill(pixels, row * stride + 1 + x0, c, spanW)
			end
		end

		function G.putPx(x, y, c)
			x, y = round(x), round(y)
			if x >= 0 and x < W and y >= 0 and y < H then
				buffer.writeu8(pixels, y * stride + 1 + x, c)
			end
		end

		function G.panel(x, y, w, h, r, fill, edge)
			x, y, w, h = round(x), round(y), round(w), round(h)
			r = min(r or 0, floor(min(w, h) / 2))
			if edge then
				G.box(x, y + r, w, h - 2 * r, edge)
				for i = 0, r - 1 do
					local pad = round(r - sqrt(max(0, r * r - (r - i - 0.5) ^ 2)))
					G.box(x + pad, y + i, w - 2 * pad, 1, edge)
					G.box(x + pad, y + h - 1 - i, w - 2 * pad, 1, edge)
				end
				local ir = max(0, r - 1)
				x, y, w, h = x + 1, y + 1, w - 2, h - 2
				G.box(x, y + ir, w, h - 2 * ir, fill)
				for i = 0, ir - 1 do
					local pad = round(ir - sqrt(max(0, ir * ir - (ir - i - 0.5) ^ 2)))
					G.box(x + pad, y + i, w - 2 * pad, 1, fill)
					G.box(x + pad, y + h - 1 - i, w - 2 * pad, 1, fill)
				end
			else
				G.box(x, y + r, w, h - 2 * r, fill)
				for i = 0, r - 1 do
					local pad = round(r - sqrt(max(0, r * r - (r - i - 0.5) ^ 2)))
					G.box(x + pad, y + i, w - 2 * pad, 1, fill)
					G.box(x + pad, y + h - 1 - i, w - 2 * pad, 1, fill)
				end
			end
		end

		function G.disk(cx, cy, r, c)
			cx, cy = round(cx), round(cy)
			for j = -r, r do
				local a = round(sqrt(max(0, r * r - j * j)))
				G.box(cx - a, cy + j, a * 2 + 1, 1, c)
			end
		end

		function G.triUp(cx, cy, sz, c)
			for k = 0, sz do
				local hw = floor(k * 0.6)
				G.box(cx - hw, cy + k, hw * 2 + 1, 1, c)
			end
		end

		function G.triDown(cx, cy, sz, c)
			for k = 0, sz do
				local hw = floor((sz - k) * 0.6)
				G.box(cx - hw, cy + k, hw * 2 + 1, 1, c)
			end
		end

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

		local rampCache = {}
		local function getRamp(under, c)
			local rk = under * 256 + c
			local r = rampCache[rk]
			if r then return r end
			r = {}
			for a = 1, 15 do
				local q = round(a * 4 / 15) / 4
				r[a] = q <= 0 and under or mix(under, c, q)
			end
			rampCache[rk] = r
			return r
		end

		function G.txt(x, y, s, size, c, align, under, maxW)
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
			local ramp = getRamp(under or C.card, c)
			for i = 1, #s do
				local g = tbl[s:byte(i) - 31] or tbl[32]
				local step = g[1] + 5
				local data = g[2]
				for k = 1, #data do
					local ch = data:byte(k)
					if ch ~= 48 then
						local a = ch > 57 and (ch - 87) or (ch - 48)
						local px = x - 1 + (k - 1) % step
						local py = y + floor((k - 1) / step)
						if px >= 0 and px < W and py >= 0 and py < H then
							buffer.writeu8(pixels, py * stride + 1 + px, ramp[a])
						end
					end
				end
				x += g[1]
			end
			return w
		end

		function G.icon(group, key, cx, cy, sz)
			local grp = icons and icons.groups and icons.groups[group]
			local id = grp and grp[key]
			local img = id and icons.images and icons.images[id]
			if not img then
				if key == "fieldcorruption" then
					G.disk(cx, cy, floor(sz * 0.42), C.purple)
					G.disk(cx, cy, floor(sz * 0.28), C.plot)
					G.disk(cx - 3, cy - 1, 2, C.pink)
					G.disk(cx + 3, cy - 1, 2, C.pink)
				elseif key == "balloonpollen" then
					G.disk(cx, cy - 2, floor(sz * 0.36), C.aqua)
					G.box(cx, cy + floor(sz * 0.25), 1, floor(sz * 0.22), C.muted)
				else
					G.disk(cx, cy, floor(sz * 0.36), C.gold)
				end
				return
			end
			local side = icons.size or 48
			local left, top = round(cx - floor(sz / 2)), round(cy - floor(sz / 2))
			for j = 0, sz - 1 do
				local py = top + j
				if py >= 0 and py < H then
					local row = floor((j + 0.5) * side / sz) * side
					local baseOff = py * stride + 1
					for i = 0, sz - 1 do
						local px = left + i
						if px >= 0 and px < W then
							local index = pal[img:byte(row + 1 + floor((i + 0.5) * side / sz))]
							if index then
								buffer.writeu8(pixels, baseOff + px, index)
							end
						end
					end
				end
			end
		end

		local FIELD_COLORS = {
			["Pepper Patch"] = C.red, ["Strawberry Field"] = C.red, ["Rose Field"] = C.crimson, ["Mushroom Field"] = C.red,
			["Pine Tree Forest"] = C.blue, ["Blue Flower Field"] = C.blue, ["Bamboo Field"] = C.aqua, ["Stump Field"] = C.teal,
			["Spider Field"] = C.ink, ["Coconut Field"] = C.gold, ["Pineapple Patch"] = C.gold, ["Dandelion Field"] = C.khaki,
			["Sunflower Field"] = C.gold, ["Pumpkin Patch"] = C.orange, ["Cactus Field"] = C.green, ["Clover Field"] = C.greenBright,
			["Mountain Top Field"] = C.purple, ["Ant Field"] = C.red, ["Hub Field"] = C.gold,
		}
		function G.fieldColor(name)
			return FIELD_COLORS[name] or C.green
		end

		function G.timeAxis(y, bgCol)
			for i = 1, D.tickCount - 1 do
				local px = L.plotX + round(L.plotW * i / D.tickCount)
				G.txt(px, y, D.tickLabels[i + 1], 12, C.muted, "c", bgCol or C.bg)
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

		function G.curve(x, y, w, h, arr, limit, lineCol, fillCol, modeByStatus)
			local nArr = #arr
			if nArr < 1 then return end
			local lim = max(limit or 1, 1e-6)
			local prevY
			local gFill = modeByStatus and mix(C.plot, C.green, 0.35) or fillCol
			local cFill = modeByStatus and mix(C.plot, C.gold, 0.35) or fillCol
			local oFill = modeByStatus and mix(C.plot, C.slate, 0.30) or fillCol
			for i = 0, w - 1 do
				local f = nArr > 1 and (i * (nArr - 1) / max(1, w - 1)) or 0
				local j = floor(f) + 1
				local v0 = arr[j] or 0
				local v1 = arr[j + 1] or v0
				local val = v0 + (v1 - v0) * (f % 1)
				local py = y + h - 1 - round(clamp(val / lim, 0, 1) * (h - 2))
				local col, body = lineCol, fillCol
				if modeByStatus then
					local st = D.statusAt(span * i / max(1, w - 1))
					if st == 1 then col, body = C.green, gFill
					elseif st == 2 then col, body = C.gold, cFill
					else col, body = C.slate, oFill end
				end
				if body and py < y + h - 1 then
					G.box(x + i, py, 1, y + h - py, body)
				end
				local yTop = min(py, prevY or py)
				local segH = abs(py - (prevY or py)) + 2
				G.box(x + i, yTop, 1, min(segH, y + h - yTop), col)
				prevY = py
			end
		end
	end

	-- 1. Header & 5 Top KPI Cards
	local function drawHeaderAndKpi()
		local titleW = G.txt(L.padX, 14, "Hourly report", 28, C.white, nil, C.bg)
		local dateSub = os.date("%A %d %B %Y, %H:%M", startTs) .. " - " .. os.date("%H:%M", nowTs)
		G.txt(L.padX + titleW + 14, 24, dateSub, 14, C.muted, nil, C.bg)
		G.txt(L.W - L.padX, 24, p.hidebranding and "Natro Macro" or "z1 Dashboard", 14, C.muted, "r", C.bg)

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
			G.txt(cx + 16, L.kpiY + 12, kc.label, 12, C.muted, nil, C.card)
			local valX = cx + 16
			if kc.arrow == "up" then
				G.triUp(valX + 7, L.kpiY + 37, 11, kc.color)
				valX += 20
			elseif kc.arrow == "down" then
				G.triDown(valX + 7, L.kpiY + 37, 11, kc.color)
				valX += 20
			end
			G.txt(valX, L.kpiY + 30, kc.val, 28, kc.color, nil, C.card, cw - (valX - cx) - 14)
			G.txt(cx + 16, L.kpiY + 69, kc.sub, 12, kc.subCol, nil, C.card, cw - 32)
		end
	end

	-- 2. Activity & Field Timeline Card
	local function drawActivityAndField()
		G.timeAxis(L.bodyTopY + 2, C.bg)
		G.panel(L.leftX, L.actCardY, L.leftW, L.actCardH, 10, C.card, C.border)

		local actRowY = L.actCardY + 10
		G.txt(L.leftX + 16, actRowY + 7, "Activity", 14, C.ink, nil, C.card)
		G.panel(L.plotX, actRowY + 3, L.plotW, 24, 4, C.plot)
		for _, seg in ipairs(D.statusSegs) do
			local sx0 = L.plotX + round(L.plotW * seg[1] / span)
			local sx1 = L.plotX + round(L.plotW * seg[2] / span)
			local sw = sx1 - sx0
			if sw >= 1 then
				local segCol = seg[3] == 1 and C.greenBright or (seg[3] == 2 and C.gold or C.slate)
				G.box(sx0, actRowY + 3, max(1, sw - 1), 24, segCol)
				if sw >= 44 then
					G.txt(sx0 + floor(sw / 2), actRowY + 9, F.mmss(seg[2] - seg[1]), 12, C.black, "c", segCol)
				end
			end
		end

		G.box(L.leftX + 12, L.actCardY + 41, L.leftW - 24, 1, C.border)

		local fldRowY = L.actCardY + 48
		G.txt(L.leftX + 16, fldRowY + 6, "Field", 14, C.ink, nil, C.card)
		G.panel(L.plotX, fldRowY + 2, L.plotW, 24, 4, C.plot)
		if #D.fieldSegs == 0 then
			G.txt(L.plotX + 12, fldRowY + 8, "No field data recorded", 12, C.dim, nil, C.plot)
		else
			for _, seg in ipairs(D.fieldSegs) do
				local sx0 = L.plotX + round(L.plotW * seg[1] / span)
				local sx1 = L.plotX + round(L.plotW * seg[2] / span)
				local sw = sx1 - sx0
				if sw >= 2 then
					G.panel(sx0, fldRowY + 2, max(2, sw - 2), 24, 4, C.inner, C.border)
					if sw >= 44 then
						G.box(sx0 + 7, fldRowY + 9, 8, 8, G.fieldColor(seg[3]))
						G.txt(sx0 + 20, fldRowY + 8, seg[3], 12, C.ink, nil, C.inner, sw - 26)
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

		-- Honey per second
		local hpsY = L.coreCardY + 12
		local hpsPlotY, hpsPlotH = hpsY + 6, L.hpsH - 18
		G.txt(L.leftX + 16, hpsY + 24, "Honey per second", "14b", C.white, nil, C.card)
		G.disk(L.leftX + 20, hpsY + 52, 3, C.green)
		G.txt(L.leftX + 29, hpsY + 46, "Gather", 12, C.muted, nil, C.card)
		G.disk(L.leftX + 20, hpsY + 68, 3, C.gold)
		G.txt(L.leftX + 29, hpsY + 62, "Convert", 12, C.muted, nil, C.card)
		G.disk(L.leftX + 20, hpsY + 84, 3, C.slate)
		G.txt(L.leftX + 29, hpsY + 78, "Other", 12, C.muted, nil, C.card)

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
			G.txt(L.plotX - 8, gy - 6, i == 2 and "0" or F.axis(hpsLimit * (2 - i) / 2), 12, C.dim, "r", C.card)
		end
		G.curve(L.plotX, hpsPlotY, L.plotW, hpsPlotH, hpsArr, hpsLimit, C.green, nil, true)

		local avgW = G.txt(L.statX, hpsPlotY + floor(hpsPlotH / 2) - 16, F.fmt(hpsAvg, true), "16b", C.white, nil, C.card)
		G.txt(L.statX + avgW + 6, hpsPlotY + floor(hpsPlotH / 2) - 13, "average", 12, C.muted, nil, C.card)
		G.txt(L.statX, hpsPlotY + floor(hpsPlotH / 2) + 4, F.fmt(hpsPeak, true) .. " peak, at " .. F.clock(startTs + hpsPeakIdx * 60), 12, C.muted, nil, C.card, L.leftX + L.leftW - L.statX - 10)

		-- Total honey
		local totY = L.coreCardY + L.hpsH + 4
		G.box(L.leftX + 12, totY - 4, L.leftW - 24, 1, C.border)
		local totPlotY, totPlotH = totY + 8, L.totalHoneyH - 18
		G.txt(L.leftX + 16, totPlotY + floor(totPlotH / 2) - 8, "Total honey", "14b", C.ink, nil, C.card)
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
			G.txt(L.plotX - 8, totPlotY - 4, F.fmt(totMax, true), 12, C.dim, "r", C.card)
			G.txt(L.plotX - 8, totPlotY + totPlotH - 11, F.fmt(totMin, true), 12, C.dim, "r", C.card)
			local normArr = {}
			for i, v in ipairs(totArr) do normArr[i] = v - totMin end
			G.curve(L.plotX, totPlotY, L.plotW, totPlotH, normArr, totMax - totMin, C.green, mix(C.plot, C.green, 0.22), false)
		end
		local ew = G.txt(L.statX, totPlotY + floor(totPlotH / 2) - 14, (earned >= 0 and "+" or "-") .. F.fmt(abs(earned), true), "16b", C.white, nil, C.card)
		G.txt(L.statX + ew + 6, totPlotY + floor(totPlotH / 2) - 11, "this hour", 12, C.muted, nil, C.card)
		if spent > 0 then
			G.txt(L.statX, totPlotY + floor(totPlotH / 2) + 6, F.fmt(spent, true) .. " spent", 12, C.muted, nil, C.card)
		end

		-- Backpack
		local bagY = totY + L.totalHoneyH + 4
		G.box(L.leftX + 12, bagY - 4, L.leftW - 24, 1, C.border)
		local bagPlotY, bagPlotH = bagY + 8, L.bagH - 18
		G.txt(L.leftX + 16, bagPlotY + floor(bagPlotH / 2) - 8, "Backpack", "14b", C.ink, nil, C.card)
		G.plotBg(L.plotX, bagPlotY, L.plotW, bagPlotH, false)
		for i, lbl in ipairs({ "100%", "50%", "0%" }) do
			local gy = bagPlotY + round(bagPlotH * (i - 1) / 2)
			G.box(L.plotX, gy, L.plotW, 1, C.grid)
			G.txt(L.plotX - 8, gy - 6, lbl, 12, C.dim, "r", C.card)
		end

		local bagGrad = {}
		local darkForest = color(0x1f4d36)
		for j = 1, 20 do
			local frac = (j - 1) / 19
			if frac < 0.45 then
				bagGrad[j] = mix(darkForest, C.teal, frac / 0.45)
			elseif frac < 0.68 then
				bagGrad[j] = mix(C.teal, C.gold, (frac - 0.45) / 0.23)
			elseif frac < 0.85 then
				bagGrad[j] = mix(C.gold, C.orange, (frac - 0.68) / 0.17)
			else
				bagGrad[j] = mix(C.orange, C.red, (frac - 0.85) / 0.15)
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
			local v = tonumber(bpMap[tostring(round(i * span / max(1, L.plotW - 1)))])
			if v then prevBp = clamp(v, 0, 100) end
			local barH = round(prevBp * bagPlotH / 100)
			for j = 1, barH do
				G.putPx(L.plotX + i, bagPlotY + bagPlotH - j, bagGrad[clamp(ceil((j / bagPlotH) * 20), 1, 20)])
			end
		end

		local fw = G.txt(L.statX, bagPlotY + floor(bagPlotH / 2) - 14, F.durShort(fullSecs), "16b", C.white, nil, C.card)
		G.txt(L.statX + fw + 6, bagPlotY + floor(bagPlotH / 2) - 11, "full", 12, C.muted, nil, C.card)
		G.txt(L.statX, bagPlotY + floor(bagPlotH / 2) + 6, F.durShort(fullGatherSecs) .. " of it while gathering", 12, C.muted, nil, C.card, L.leftX + L.leftW - L.statX - 10)
	end

	-- 4. Adaptive Buff Rows
	local function drawBuffRows()
		G.timeAxis(L.buffStartY - 16, C.bg)
		for _, ay in ipairs(L.buffAxisYs) do
			G.timeAxis(ay, C.bg)
		end

		for i, def in ipairs(D.activeBuffRows) do
			local ry, rh = L.buffRowYs[i], def.h
			G.panel(L.leftX, ry, L.leftW, rh, 8, C.card, C.border)

			local midY = ry + floor(rh / 2)
			if def.icon == "bear" then
				G.icon("bearVariants", "bear1", L.leftX + 24, midY, 24)
			elseif def.kind == "boosts" then
				G.icon("buffs", "redboost", L.leftX + 21, midY - 3, 22)
				G.icon("buffs", "blueboost", L.leftX + 29, midY + 7, 16)
			else
				G.icon("buffs", def.icon, L.leftX + 24, midY, rh >= 48 and 26 or 22)
			end

			local lbl = def.label
			if G.textLen(lbl, 12) > 96 and lbl:find(" ") then
				local sp = lbl:find(" ")
				G.txt(L.leftX + 44, midY - 13, lbl:sub(1, sp - 1), 12, C.ink, nil, C.card, 100)
				G.txt(L.leftX + 44, midY + 1, lbl:sub(sp + 1), 12, C.ink, nil, C.card, 100)
			else
				G.txt(L.leftX + 44, midY - 7, lbl, 12, C.ink, nil, C.card, 104)
			end

			local py, ph = ry + 6, rh - 12
			G.plotBg(L.plotX, py, L.plotW, ph, true)

			local st = def.stats
			if def.kind == "boosts" then
				local lim = max(10, D.redBoost.peak, D.blueBoost.peak)
				for t = 0, 2 do
					local gy = py + round(ph * t / 2)
					G.box(L.plotX, gy, L.plotW, 1, C.grid)
					G.txt(L.plotX - 8, gy - 6, tostring(round(lim * (2 - t) / 2)), 12, C.dim, "r", C.card)
				end
				if D.redBoost.active then
					G.curve(L.plotX, py, L.plotW, ph, D.redBoost.arr, lim, C.red, mix(C.plot, C.red, 0.24), false)
				end
				if D.blueBoost.active then
					G.curve(L.plotX, py, L.plotW, ph, D.blueBoost.arr, lim, C.blue, mix(C.plot, C.blue, 0.20), false)
				end
				local c1, c2 = L.statX + 94, L.statX + 148
				G.txt(c1, ry + 7, "uptime", 12, C.dim, "r", C.card)
				G.txt(c2, ry + 7, "at x10", 12, C.dim, "r", C.card)
				G.disk(L.statX + 4, ry + 28, 3, C.blue)
				G.txt(L.statX + 12, ry + 22, "Blue", 12, C.ink, nil, C.card)
				G.txt(c1, ry + 22, round(D.blueBoost.uptime) .. "%", "14b", C.white, "r", C.card)
				G.txt(c2, ry + 22, round(D.blueBoost.at10) .. "%", "14b", C.white, "r", C.card)
				G.disk(L.statX + 4, ry + 44, 3, C.red)
				G.txt(L.statX + 12, ry + 38, "Red", 12, C.ink, nil, C.card)
				G.txt(c1, ry + 38, round(D.redBoost.uptime) .. "%", "14b", C.white, "r", C.card)
				G.txt(c2, ry + 38, round(D.redBoost.at10) .. "%", "14b", C.white, "r", C.card)
			elseif def.kind == "val" or def.kind == "star" or def.kind == "stack10" or def.kind == "stack" then
				local lim = max(def.cap or 1, st.peak)
				if def.kind == "val" then lim = max(st.peak, 1)
				elseif def.key == "flameheat" and st.peak <= 2 then lim = 2 end
				G.box(L.plotX, py, L.plotW, 1, C.grid)
				G.box(L.plotX, py + ph - 1, L.plotW, 1, C.grid)
				G.txt(L.plotX - 8, py - 4, F.axis(lim), 12, C.dim, "r", C.card)
				G.txt(L.plotX - 8, py + ph - 11, "0", 12, C.dim, "r", C.card)
				G.curve(L.plotX, py, L.plotW, ph, st.arr, lim, def.color, mix(C.plot, def.color, 0.24), false)

				local maxStatW = L.leftX + L.leftW - L.statX - 8
				if def.key == "balloonpollen" then
					local w1 = G.txt(L.statX, midY - 14, F.fmt(st.avg, true), "16b", C.white, nil, C.card)
					G.txt(L.statX + w1 + 5, midY - 11, "average", 12, C.muted, nil, C.card)
					G.txt(L.statX, midY + 4, F.fmt(st.peak, true) .. " peak", 12, C.muted, nil, C.card, maxStatW)
				elseif def.kind == "stack10" then
					local w1 = G.txt(L.statX, midY - 14, round(st.uptime) .. "%", "16b", C.white, nil, C.card)
					G.txt(L.statX + w1 + 5, midY - 11, "uptime", 12, C.muted, nil, C.card)
					G.txt(L.statX, midY + 4, "x" .. F.stackVal(st.avg) .. " avg, x10 for " .. round(st.at10) .. "%", 12, C.muted, nil, C.card, maxStatW)
				elseif def.kind == "stack" then
					local w1 = G.txt(L.statX, midY - 14, round(st.uptime) .. "%", "16b", C.white, nil, C.card)
					G.txt(L.statX + w1 + 5, midY - 11, "uptime", 12, C.muted, nil, C.card)
					G.txt(L.statX, midY + 4, "x" .. F.stackVal(st.avg) .. " avg, x" .. F.stackVal(st.peak) .. " peak", 12, C.muted, nil, C.card, maxStatW)
				else
					local w1 = G.txt(L.statX, midY - 14, round(st.uptime) .. "%", "16b", C.white, nil, C.card)
					G.txt(L.statX + w1 + 5, midY - 11, "uptime", 12, C.muted, nil, C.card)
					G.txt(L.statX, midY + 4, F.stackVal(st.avg) .. " avg, " .. F.stackVal(st.peak) .. " peak", 12, C.muted, nil, C.card, maxStatW)
				end
			elseif def.kind == "mark" then
				local lim = max(1, st.peak)
				local barCol = mix(C.plot, def.color, 0.78)
				for xOff = 0, L.plotW - 1 do
					local v = st.arr[1 + round(xOff * D.buffCount / max(1, L.plotW - 1))] or 0
					if v > 0 then
						local bh = max(4, round(clamp(v / lim, 0, 1) * (ph - 2)))
						G.box(L.plotX + xOff, py + ph - bh, 1, bh, barCol)
					end
				end
				local w1 = G.txt(L.statX, midY - 8, round(st.uptime) .. "%", "14b", C.white, nil, C.card)
				G.txt(L.statX + w1 + 5, midY - 7, "uptime", 12, C.muted, nil, C.card)
			else
				local barCol = mix(C.plot, def.color, 0.75)
				for xOff = 0, L.plotW - 1 do
					if (st.arr[1 + round(xOff * D.buffCount / max(1, L.plotW - 1))] or 0) > 0 then
						G.box(L.plotX + xOff, py + 2, 1, ph - 4, barCol)
					end
				end
				local w1 = G.txt(L.statX, midY - 8, round(st.uptime) .. "%", "14b", C.white, nil, C.card)
				G.txt(L.statX + w1 + 5, midY - 7, "uptime", 12, C.muted, nil, C.card)
			end
		end

		G.timeAxis(L.bottomAxisY, C.bg)
		if #D.inactiveNames > 0 then
			G.txt(L.leftX + 4, L.footerY, "Not active this hour: " .. table.concat(D.inactiveNames, ", "), 12, C.dim, nil, C.bg, L.leftW - 8)
		end
	end

	-- 5. Right Sidebar (6 Cards)
	local function drawSidebar()
		local sx, sw = L.sideX, L.sideW
		local function sideCard(y, h, title, rightHdr1, rightHdr2)
			G.panel(sx, y, sw, h, 10, C.card, C.border)
			G.txt(sx + 16, y + 12, title, "16b", C.white, nil, C.card)
			if rightHdr1 then
				G.txt(sx + sw - (rightHdr2 and 78 or 16), y + 15, rightHdr1, 12, C.muted, "r", C.card)
			end
			if rightHdr2 then
				G.txt(sx + sw - 16, y + 15, rightHdr2, 12, C.muted, "r", C.card)
			end
		end

		-- Time Card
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

		local pieCX, pieCY, pieR = sx + 64, L.rTimeY + 98, 43
		local gFrac, cFrac = hg / hTot, hc / hTot
		for j = -pieR - 1, pieR + 1 do
			for i = -pieR - 1, pieR + 1 do
				local dist = sqrt(i * i + j * j)
				if dist <= pieR + 0.5 then
					local ang = (math.atan2(i, -j) / (math.pi * 2) + 1) % 1
					local col = ang < gFrac and C.greenBright or (ang < gFrac + cFrac and C.gold or C.slate)
					if dist > pieR - 0.5 then
						col = mix(C.card, col, clamp(pieR + 0.5 - dist, 0, 1))
					end
					G.putPx(pieCX + i, pieCY + j, col)
				end
			end
		end

		for i, tr in ipairs({
			{ "Gather", C.greenBright, hgp, hg, sgp, sg },
			{ "Convert", C.gold, hcp, hc, scp, sc },
			{ "Other", C.slate, max(0, 100 - hgp - hcp), ho, max(0, 100 - sgp - scp), so },
		}) do
			local ty = L.rTimeY + 46 + (i - 1) * 38
			G.disk(sx + 124, ty + 7, 3, tr[2])
			G.txt(sx + 134, ty + 1, tr[1], 12, C.ink, nil, C.card)
			G.txt(sx + sw - 78, ty, tr[3] .. "%", "14b", C.white, "r", C.card)
			G.txt(sx + sw - 78, ty + 16, F.durShort(tr[4]), 12, C.dim, "r", C.card)
			G.txt(sx + sw - 16, ty, tr[5] .. "%", "14b", C.white, "r", C.card)
			G.txt(sx + sw - 16, ty + 16, F.durShort(tr[6]), 12, C.dim, "r", C.card)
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
			local hy = L.rHighY + 42 + (i - 1) * 26
			G.txt(sx + 16, hy, hr[1], 12, C.muted, nil, C.card)
			if hr[3] ~= "" then
				G.txt(sx + sw - 16, hy, hr[3], 12, C.dim, "r", C.card)
				G.txt(sx + sw - 76, hy - 1, hr[2], "14b", C.white, "r", C.card)
			else
				G.txt(sx + sw - 16, hy - 1, hr[2], "14b", C.white, "r", C.card)
			end
		end

		-- Buffs Card (static buffs + vertical-fill nectar tiles)
		sideCard(L.rBuffY, L.rBuffH, "Buffs")
		local tileW, tileGap = 62, 5
		local tileStartX = sx + floor((sw - (tileW * 5 + tileGap * 4)) / 2)
		for i, stTile in ipairs({
			{ key = "clock", l1 = "Wealth", l2 = "Clock", c = C.gold },
			{ key = "blessing", l1 = "Balloon", l2 = "Blessing", c = C.blue },
			{ key = "bloat", l1 = "Bubble", l2 = "Bloat", c = C.aqua },
			{ key = "tideblessing", l1 = "Tide", l2 = "Blessing", c = C.teal },
			{ key = "mondo", l1 = "Mondo", l2 = "Blessing", c = C.orange },
		}) do
			local tx = tileStartX + (i - 1) * (tileW + tileGap)
			local ty = L.rBuffY + 42
			local count = tonumber(sbv[stTile.key]) or 0
			G.panel(tx, ty, tileW, 48, 8, count > 0 and mix(C.inner, stTile.c, 0.28) or C.inner, C.border)
			G.icon("buffs", stTile.key, tx + floor(tileW / 2) - 2, ty + 23, 34)
			G.panel(tx + tileW - 26, ty + 31, 24, 15, 3, C.plot)
			G.txt(tx + tileW - 4, ty + 32, "x" .. count, 12, count > 0 and C.white or C.muted, "r", C.plot)
			G.txt(tx + floor(tileW / 2), ty + 52, stTile.l1, 12, C.muted, "c", C.card)
			G.txt(tx + floor(tileW / 2), ty + 64, stTile.l2, 12, C.muted, "c", C.card)
		end

		for i, nt in ipairs({
			{ name = "Comforting", c = C.blue },
			{ name = "Motivating", c = C.purple },
			{ name = "Satisfying", c = C.pink },
			{ name = "Refreshing", c = C.green },
			{ name = "Invigorating", c = C.red },
		}) do
			local tx = tileStartX + (i - 1) * (tileW + tileGap)
			local ty = L.rBuffY + 124
			local pct = clamp(round(tonumber(sbv[nt.name:lower()]) or 0), 0, 100)
			G.panel(tx, ty, tileW, 56, 8, C.inner, C.border)
			local fillH = round(pct * 52 / 100)
			if fillH >= 2 then
				G.box(tx + 2, ty + 54 - fillH, tileW - 4, fillH, mix(C.inner, nt.c, 0.62))
			end
			G.icon("nectars", nt.name, tx + floor(tileW / 2), ty + 21, 24)
			local pctBg = fillH >= 16 and mix(C.inner, nt.c, 0.62) or C.inner
			G.txt(tx + tileW - 5, ty + 40, pct .. "%", 12, C.white, "r", pctBg)
			G.txt(tx + floor(tileW / 2), ty + 60, nt.name, 12, C.muted, "c", C.card, tileW + 3)
		end

		-- Stats Card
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
			local sy = L.rStatY + 42 + (i - 1) * 26
			if i > 1 then G.box(sx + 16, sy - 4, sw - 32, 1, C.border) end
			local totalVal = tonumber(statsNow[sr[1]]) or 0
			local deltaVal = statsOld and (totalVal - (tonumber(statsOld[sr[1]]) or 0)) or nil
			G.txt(sx + 16, sy + 1, sr[2], 12, C.muted, nil, C.card)
			G.txt(sx + sw - 78, sy, F.fmt(totalVal), "14b", C.white, "r", C.card)
			if deltaVal and deltaVal > 0 then
				G.txt(sx + sw - 16, sy, "+" .. F.fmt(deltaVal), "14b", C.green, "r", C.card)
			else
				G.txt(sx + sw - 16, sy + 1, "-", 12, C.dim, "r", C.card)
			end
		end

		-- Planters Card
		sideCard(L.rPlanY, L.rPlanH, "Planters", "Ready")
		local planters = p.planters or {}
		if #planters == 0 then
			G.txt(sx + floor(sw / 2), L.rPlanY + floor(L.rPlanH / 2), "No active planters", 14, C.muted, "c", C.card)
		else
			for i = 1, min(3, #planters) do
				local item = planters[i]
				local py = L.rPlanY + 46 + (i - 1) * 52
				if i > 1 then G.box(sx + 16, py - 6, sw - 32, 1, C.border) end
				local pName = tostring(item.name or "Planter")
				local iconKey = pName
				if icons and icons.groups and icons.groups.planters and not icons.groups.planters[iconKey] then
					local target = pName:lower():gsub("[^a-z]", "")
					for k in pairs(icons.groups.planters) do
						if k:lower():gsub("[^a-z]", "") == target then iconKey = k break end
					end
				end
				G.icon("planters", iconKey, sx + 34, py + 18, 36)
				G.txt(sx + 60, py + 4, pName, "14b", C.white, nil, C.card, sw - 144)
				local subInfo = tostring(item.field or "")
				if item.nectar and item.nectar ~= "" and item.nectar ~= "Unknown" then
					subInfo = subInfo .. ", " .. tostring(item.nectar)
				end
				G.txt(sx + 60, py + 22, subInfo, 12, C.muted, nil, C.card, sw - 144)

				local remSec = tonumber(item.remaining)
				if remSec and remSec > 0 then
					G.txt(sx + sw - 16, py + 4, F.clock(nowTs + remSec), "14b", C.white, "r", C.card)
					G.txt(sx + sw - 16, py + 22, "in " .. F.durShort(remSec), 12, C.dim, "r", C.card)
				else
					G.txt(sx + sw - 16, py + 4, tostring(item.time or "-"), "14b", C.white, "r", C.card)
				end
			end
		end

		-- Gathering by field Card
		sideCard(L.rFieldY, L.rFieldH, "Gathering by field")
		if #D.gatherByField == 0 then
			G.txt(sx + floor(sw / 2), L.rFieldY + floor(L.rFieldH / 2) + 4, "No field gathering yet", 12, C.muted, "c", C.card)
		else
			local topSecs = max(1, D.gatherByField[1].secs)
			for i = 1, min(6, #D.gatherByField) do
				local gf = D.gatherByField[i]
				local fy = L.rFieldY + 46 + (i - 1) * 34
				G.box(sx + 16, fy + 3, 10, 10, G.fieldColor(gf.name))
				G.txt(sx + 32, fy + 1, gf.name, 12, C.ink, nil, C.card, sw - 114)
				G.txt(sx + sw - 16, fy, F.durShort(gf.secs), "14b", C.white, "r", C.card)
				local trackW = sw - 32
				G.box(sx + 16, fy + 20, trackW, 4, C.inner)
				G.box(sx + 16, fy + 20, max(3, round(trackW * gf.secs / topSecs)), 4, C.greenBright)
			end
		end
	end

	-- 6. Encode 8-bit Indexed PNG (CRC32 + Stored DEFLATE + Adler32)
	local function encodePng()
		local function be(n)
			return string.char(floor(n / 16777216) % 256, floor(n / 65536) % 256, floor(n / 256) % 256, n % 256)
		end
		local bxor, rshift, band = bit32.bxor, bit32.rshift, bit32.band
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
					hash = bxor(rshift(hash, 8), crc[band(bxor(hash, string.byte(s, i)), 255)])
					if yieldFn and i % 131072 == 0 then yieldFn() end
				end
			end
			update(kind)
			update(data)
			return be(#data) .. kind .. data .. be(bit32.bnot(hash))
		end
		local palette = {}
		for _, c in ipairs(paletteRGB) do
			table.insert(palette, be(c):sub(2))
		end
		local parts = { string.char(120, 1) }
		local total = buffer.len(pixels)
		local a, b = 1, 0
		for start = 0, total - 1, 65535 do
			local len = min(total - start, 65535)
			local lo, hi = len % 256, floor(len / 256)
			table.insert(parts, string.char(start + len == total and 1 or 0, lo, hi, 255 - lo, 255 - hi))
			table.insert(parts, buffer.readstring(pixels, start, len))
			for i = start, start + len - 1 do
				a += buffer.readu8(pixels, i)
				b += a
			end
			a, b = a % 65521, b % 65521
			if yieldFn and start % 131070 == 0 then yieldFn() end
		end
		table.insert(parts, be(b * 65536 + a))
		return "\137PNG\r\n\26\n"
			.. chunk("IHDR", be(L.W) .. be(L.H) .. string.char(8, 3, 0, 0, 0))
			.. chunk("PLTE", table.concat(palette))
			.. chunk("IDAT", table.concat(parts))
			.. chunk("IEND", "")
	end

	drawHeaderAndKpi()
	drawActivityAndField()
	drawCoreMetrics()
	drawBuffRows()
	drawSidebar()
	return encodePng()
end
