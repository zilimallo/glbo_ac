	-- ============================================================================
	-- Hexagonal Hive Preview & Slot Picker (matches real BSS 5x10 staggered hive)
	--  * Even columns (2, 4) shifted UP by half a row (exact BSS Honeycombs geometry)
	--  * Pure Roblox UI flat-topped hexagon cells (3 rotated layers, zero asset risk)
	--  * Reads live Hive Combo border colors from Cache("HiveCombos"),
	--    ReplicatedStorage combo definitions, and workspace.HiveComboBorders
	-- ============================================================================
	do
		local TEAM_COLORS = {
			None = Color3.fromRGB(27, 42, 53),
			Red = Color3.fromRGB(234, 75, 71),
			Blue = Color3.fromRGB(91, 159, 237),
		}

		local BEE_TEAMS = {
			Rascal = "Red",
			Bumble = "Blue",
			Cool = "Blue",
			Rad = "Red",
			Looker = "Skip",
			Bubble = "Blue",
			Rage = "Red",
			Frosty = "Blue",
			Bucko = "Blue",
			Riley = "Red",
			Fire = "Red",
			Diamond = "Blue",
			Shy = "Red",
			Demon = "Red",
			Ninja = "Blue",
			Carpenter = "Skip",
			Cobalt = "Blue",
			Crimson = "Red",
			Vicious = "Blue",
			Festive = "Red",
			Tadpole = "Blue",
			Spicy = "Red",
			Buoyant = "Blue",
			Precise = "Red",
		}

		local FALLBACK_COMBO_COLORS = {
			Color3.fromRGB(92, 174, 230),
			Color3.fromRGB(232, 118, 96),
			Color3.fromRGB(96, 194, 142),
			Color3.fromRGB(182, 134, 232),
			Color3.fromRGB(240, 174, 92),
			Color3.fromRGB(88, 206, 218),
			Color3.fromRGB(235, 130, 168),
			Color3.fromRGB(154, 204, 108),
		}

		local comboDefsCache = nil

		local function toColor3(val)
			if typeof(val) == "Color3" then
				return val
			elseif typeof(val) == "BrickColor" then
				return val.Color
			elseif typeof(val) == "ColorSequence" and val.Keypoints and val.Keypoints[1] then
				return val.Keypoints[1].Value
			elseif type(val) == "table" then
				local r = val.R or val.r or val[1]
				local g = val.G or val.g or val[2]
				local b = val.B or val.b or val[3]
				if type(r) == "number" and type(g) == "number" and type(b) == "number" then
					if r > 1 or g > 1 or b > 1 then
						return Color3.fromRGB(r, g, b)
					end
					return Color3.new(r, g, b)
				end
			end
			return nil
		end

		local function loadComboDefs()
			if comboDefsCache ~= nil then
				return comboDefsCache
			end
			comboDefsCache = {}
			pcall(function()
				local candidates = {}
				for _, name in ipairs({ "HiveCombos", "HiveComboTypes", "HiveComboData", "ComboTypes" }) do
					local inst = ReplicatedStorage:FindFirstChild(name)
					if inst then
						table.insert(candidates, inst)
						if inst:IsA("Folder") then
							for _, ch in ipairs(inst:GetChildren()) do
								if ch:IsA("ModuleScript") then
									table.insert(candidates, ch)
								end
							end
						end
					end
				end
				for _, mod in ipairs(candidates) do
					if mod:IsA("ModuleScript") then
						local ok, res = pcall(secureCall, require, mod)
						if ok and type(res) == "table" then
							local tbl = res
							if type(res.GetTypes) == "function" then
								local ok2, r2 = pcall(secureCall, res.GetTypes)
								if ok2 and type(r2) == "table" then tbl = r2 end
							elseif type(res.GetAll) == "function" then
								local ok2, r2 = pcall(secureCall, res.GetAll)
								if ok2 and type(r2) == "table" then tbl = r2 end
							elseif type(res.Combos) == "table" then
								tbl = res.Combos
							elseif type(res.Types) == "table" then
								tbl = res.Types
							end
							for k, v in pairs(tbl) do
								if type(v) == "table" then
									local cName = tostring(v.DisplayName or v.Name or k)
									local col = toColor3(v.BorderColor or v.Color or v.OutlineColor or v.BorderColor3 or v.LineColor)
									local rec = { name = cName, color = col, raw = v }
									comboDefsCache[tostring(k)] = rec
									comboDefsCache[cName] = rec
									if v.ID ~= nil then
										comboDefsCache[tostring(v.ID)] = rec
									end
								end
							end
						end
					end
				end
			end)
			return comboDefsCache
		end

		local function parseCellCoord(item)
			if type(item) == "string" then
				local c, r = string.match(item, "(%d+)%s*[,;:%-xX]%s*(%d+)")
				if c and r then
					return tonumber(c), tonumber(r)
				end
			elseif type(item) == "table" then
				local c = tonumber(item.Col or item.col or item.X or item.x or item[1])
				local r = tonumber(item.Row or item.row or item.Y or item.y or item[2])
				if c and r then
					return c, r
				end
			elseif typeof(item) == "Vector2" then
				return math.round(item.X), math.round(item.Y)
			end
			return nil, nil
		end

		local function hashColor(label)
			local h = 0
			local s = tostring(label or "Combo")
			for idx = 1, #s do
				h = (h * 31 + string.byte(s, idx)) % 100000
			end
			return FALLBACK_COMBO_COLORS[(h % #FALLBACK_COMBO_COLORS) + 1]
		end

		local function readHiveComboState(hive)
			local cellCombos = {}
			local comboList = {}
			local comboByKey = {}
			local discoveredCount = 0
			local activeCount = 0
			local defs = loadComboDefs()

			local function ensureCombo(key, displayName, color)
				local k = tostring(key or displayName or "Combo")
				local existing = comboByKey[k]
				if not existing then
					existing = {
						key = k,
						name = tostring(displayName or k),
						color = color,
						cells = {},
						cellSet = {},
					}
					comboByKey[k] = existing
					table.insert(comboList, existing)
				else
					if color and not existing.color then
						existing.color = color
					end
					if displayName and displayName ~= "" and (existing.name == existing.key or string.sub(existing.name, 1, 6) == "Combo ") then
						existing.name = tostring(displayName)
					end
				end
				return existing
			end

			local function attachCell(comboRec, c, r)
				if not (c and r and c >= 1 and c <= 5 and r >= 1 and r <= 10) then
					return
				end
				local ck = c .. "," .. r
				if not comboRec.cellSet[ck] then
					comboRec.cellSet[ck] = true
					table.insert(comboRec.cells, ck)
				end
				if not cellCombos[ck] then
					cellCombos[ck] = comboRec
				end
			end

			-- Layer 1: Read playerData.HiveCombos (Active + Discovered)
			pcall(function()
				local hc = gameApi and gameApi.Cache and gameApi:Cache({ "HiveCombos" })
				if type(hc) ~= "table" then
					return
				end
				if type(hc.Discovered) == "table" then
					for _ in pairs(hc.Discovered) do
						discoveredCount += 1
					end
				end
				if type(hc.Active) == "table" then
					for k, entry in pairs(hc.Active) do
						activeCount += 1
						local def = defs[tostring(k)]
						local eName = (type(entry) == "table" and (entry.DisplayName or entry.Name or entry.Combo or entry.ID))
							or (type(entry) == "string" and entry)
							or (def and def.name)
							or tostring(k)
						if not def then
							def = defs[tostring(eName)]
						end
						local eColor = (type(entry) == "table" and toColor3(entry.BorderColor or entry.Color or entry.OutlineColor or entry.BorderColor3))
							or (def and def.color)
						local cRec = ensureCombo(tostring(eName), (def and def.name) or tostring(eName), eColor)
						if type(entry) == "table" then
							local slotLists = { entry.Cells, entry.Slots, entry.Coords, entry.Positions, entry.Bees }
							for _, sl in ipairs(slotLists) do
								if type(sl) == "table" then
									for sk, sv in pairs(sl) do
										local c, r = parseCellCoord(sv)
										if not c then
											c, r = parseCellCoord(sk)
										end
										if c and r then
											attachCell(cRec, c, r)
										end
									end
								end
							end
							-- Also handle direct array of coords on entry itself
							for _, sv in ipairs(entry) do
								local c, r = parseCellCoord(sv)
								if c and r then
									attachCell(cRec, c, r)
								end
							end
						end
					end
				end
			end)

			-- Layer 2: Live 3D workspace.HiveComboBorders (exact rendered border colors around state.hive cells)
			pcall(function()
				local cellsFolder = hive and hive:FindFirstChild("Cells")
				if not cellsFolder then
					return
				end
				local cellWorld = {}
				local minX, maxX = math.huge, -math.huge
				local minY, maxY = math.huge, -math.huge
				local minZ, maxZ = math.huge, -math.huge
				for c = 1, 5 do
					for r = 1, 10 do
						local cell = cellsFolder:FindFirstChild("C" .. c .. "," .. r)
						if cell then
							local part = cell:FindFirstChild("Cell") or cell:FindFirstChild("Backplate") or cell:FindFirstChild("Faceplate")
							if part and part:IsA("BasePart") then
								local p = part.Position
								cellWorld[c .. "," .. r] = { c = c, r = r, pos = p, cell = cell }
								if p.X < minX then minX = p.X end
								if p.X > maxX then maxX = p.X end
								if p.Y < minY then minY = p.Y end
								if p.Y > maxY then maxY = p.Y end
								if p.Z < minZ then minZ = p.Z end
								if p.Z > maxZ then maxZ = p.Z end
							end
						end
					end
				end
				if minX == math.huge then
					return
				end

				local function inHiveBounds(pos)
					return pos.X >= minX - 6 and pos.X <= maxX + 6
						and pos.Y >= minY - 6 and pos.Y <= maxY + 6
						and pos.Z >= minZ - 8 and pos.Z <= maxZ + 8
				end

				local function matchPosToCells(pos, halfX, halfY, matchedSet)
					local tolX = math.max(2.9, (halfX or 0) + 1.8)
					local tolY = math.max(2.2, (halfY or 0) + 1.4)
					local bestKey, bestDist = nil, math.huge
					for ck, info in pairs(cellWorld) do
						local dx = math.abs(pos.X - info.pos.X)
						local dy = math.abs(pos.Y - info.pos.Y)
						if dx <= tolX and dy <= tolY then
							local d2 = dx * dx + dy * dy
							if halfX and (halfX > 3.5 or (halfY and halfY > 3.0)) then
								-- Wide/tall merged border part covering multiple cells
								matchedSet[ck] = true
							elseif d2 < bestDist then
								bestDist = d2
								bestKey = ck
							end
						end
					end
					if bestKey then
						matchedSet[bestKey] = true
					end
				end

				local function colorKeyStr(col)
					return string.format("%d,%d,%d", math.round(col.R * 255), math.round(col.G * 255), math.round(col.B * 255))
				end

				local function processBorderContainer(container, defaultName)
					local groupColor = nil
					local groupCells = {}
					local function inspectInst(inst)
						if inst:IsA("BasePart") then
							if inst.Transparency < 0.98 and inHiveBounds(inst.Position) then
								local col = inst.Color
								if not groupColor then groupColor = col end
								local sz = inst.Size
								matchPosToCells(inst.Position, sz.X * 0.5, sz.Y * 0.5, groupCells)
							end
						elseif inst:IsA("Beam") then
							if inst.Enabled and inst.Attachment0 and inst.Attachment1 then
								local p0 = inst.Attachment0.WorldPosition
								local p1 = inst.Attachment1.WorldPosition
								if inHiveBounds(p0) or inHiveBounds(p1) then
									local col = toColor3(inst.Color)
									if col and not groupColor then groupColor = col end
									if inHiveBounds(p0) then matchPosToCells(p0, 0, 0, groupCells) end
									if inHiveBounds(p1) then matchPosToCells(p1, 0, 0, groupCells) end
									local mid = (p0 + p1) * 0.5
									if inHiveBounds(mid) then matchPosToCells(mid, 0, 0, groupCells) end
								end
							end
						elseif inst:IsA("Highlight") then
							if inst.Enabled and inst.Adornee then
								local col = inst.OutlineColor
								local ad = inst.Adornee
								if ad:IsDescendantOf(cellsFolder) then
									for ck, info in pairs(cellWorld) do
										if ad == info.cell or ad:IsDescendantOf(info.cell) then
											if not groupColor then groupColor = col end
											groupCells[ck] = true
										end
									end
								end
							end
						elseif inst:IsA("SelectionBox") then
							if inst.Visible and inst.Adornee and inst.Adornee:IsDescendantOf(cellsFolder) then
								local col = inst.Color3
								for ck, info in pairs(cellWorld) do
									if inst.Adornee == info.cell or inst.Adornee:IsDescendantOf(info.cell) then
										if not groupColor then groupColor = col end
										groupCells[ck] = true
									end
								end
							end
						end
					end

					inspectInst(container)
					for _, desc in ipairs(container:GetDescendants()) do
						inspectInst(desc)
					end

					if groupColor and next(groupCells) ~= nil then
						-- If a Layer 1 combo already matched any of these cells, assign this exact live 3D color to it!
						local linkedCombo = nil
						for ck in pairs(groupCells) do
							if cellCombos[ck] then
								linkedCombo = cellCombos[ck]
								break
							end
						end
						if linkedCombo then
							linkedCombo.color = groupColor
							for ck in pairs(groupCells) do
								local c, r = parseCellCoord(ck)
								if c and r then
									attachCell(linkedCombo, c, r)
								end
							end
						else
							local rawName = tostring(defaultName or container.Name or "")
							local attrName = container:GetAttribute("ComboName") or container:GetAttribute("Combo") or container:GetAttribute("Name")
							local def = defs[tostring(attrName or rawName)]
							local cKey = (attrName and tostring(attrName)) or (def and def.name) or ("Border_" .. colorKeyStr(groupColor))
							local prettyName = (attrName and tostring(attrName))
								or (def and def.name)
								or ((rawName ~= "" and rawName ~= "Part" and rawName ~= "Model" and rawName ~= "Folder" and rawName ~= "Border" and not string.match(rawName, "^Hive%d+$")) and rawName)
								or ("Hive Combo #" .. tostring(#comboList + 1))
							local cRec = ensureCombo(cKey, prettyName, groupColor)
							for ck in pairs(groupCells) do
								local c, r = parseCellCoord(ck)
								if c and r then
									attachCell(cRec, c, r)
								end
							end
						end
					end
				end

				local bordersFolder = workspace:FindFirstChild("HiveComboBorders")
				if bordersFolder then
					local function scanFolder(folder)
						local children = folder:GetChildren()
						local hasLooseParts = false
						for _, ch in ipairs(children) do
							if ch:IsA("Model") or ch:IsA("Folder") then
								-- If this child is a hive-level wrapper (e.g. "Hive6"), recurse into its combo children
								if ch.Name == hive.Name or string.match(ch.Name, "^Hive%d+$") then
									if ch.Name == hive.Name then
										scanFolder(ch)
									end
								else
									processBorderContainer(ch, ch.Name)
								end
							elseif ch:IsA("BasePart") or ch:IsA("Beam") or ch:IsA("Highlight") or ch:IsA("SelectionBox") then
								hasLooseParts = true
							end
						end
						if hasLooseParts then
							-- Group loose parts by exact Color3 so separate combos keep separate entries
							local byCol = {}
							for _, ch in ipairs(children) do
								if ch:IsA("BasePart") and ch.Transparency < 0.98 and inHiveBounds(ch.Position) then
									local ck = colorKeyStr(ch.Color)
									if not byCol[ck] then byCol[ck] = { color = ch.Color, cells = {}, name = ch:GetAttribute("ComboName") or ch:GetAttribute("Combo") } end
									local sz = ch.Size
									matchPosToCells(ch.Position, sz.X * 0.5, sz.Y * 0.5, byCol[ck].cells)
								elseif ch:IsA("Beam") and ch.Enabled and ch.Attachment0 and ch.Attachment1 then
									local p0 = ch.Attachment0.WorldPosition
									local p1 = ch.Attachment1.WorldPosition
									if inHiveBounds(p0) or inHiveBounds(p1) then
										local col = toColor3(ch.Color)
										if col then
											local ck = colorKeyStr(col)
											if not byCol[ck] then byCol[ck] = { color = col, cells = {}, name = ch:GetAttribute("ComboName") or ch:GetAttribute("Combo") } end
											if inHiveBounds(p0) then matchPosToCells(p0, 0, 0, byCol[ck].cells) end
											if inHiveBounds(p1) then matchPosToCells(p1, 0, 0, byCol[ck].cells) end
										end
									end
								end
							end
							for ck, grp in pairs(byCol) do
								if next(grp.cells) ~= nil then
									local linkedCombo = nil
									for cellK in pairs(grp.cells) do
										if cellCombos[cellK] then linkedCombo = cellCombos[cellK] break end
									end
									if linkedCombo then
										linkedCombo.color = grp.color
										for cellK in pairs(grp.cells) do
											local c, r = parseCellCoord(cellK)
											if c and r then attachCell(linkedCombo, c, r) end
										end
									else
										local cRec = ensureCombo("Border_" .. ck, grp.name or ("Hive Combo #" .. tostring(#comboList + 1)), grp.color)
										for cellK in pairs(grp.cells) do
											local c, r = parseCellCoord(cellK)
											if c and r then attachCell(cRec, c, r) end
										end
									end
								end
							end
						end
					end
					scanFolder(bordersFolder)
				end

				-- Also check per-cell combo border children directly inside hive.Cells
				for ck, info in pairs(cellWorld) do
					for _, ch in ipairs(info.cell:GetChildren()) do
						local nl = string.lower(ch.Name)
						if (string.find(nl, "combo", 1, true) or string.find(nl, "border", 1, true)) and ch:IsA("BasePart") and ch.Transparency < 0.98 then
							local col = ch.Color
							local existing = cellCombos[ck]
							if existing then
								existing.color = col
							else
								local cKey = "CellBorder_" .. colorKeyStr(col)
								local cRec = ensureCombo(cKey, ch:GetAttribute("ComboName") or ("Hive Combo #" .. tostring(#comboList + 1)), col)
								attachCell(cRec, info.c, info.r)
							end
						end
					end
				end
			end)

			-- Layer 3: Assign calm fallback colors to any Layer 1 combos still missing a Color3
			for _, rec in ipairs(comboList) do
				if not rec.color then
					rec.color = hashColor(rec.name)
				end
			end

			if activeCount == 0 and #comboList > 0 then
				activeCount = #comboList
			end

			return {
				cellCombos = cellCombos,
				combos = comboList,
				activeCount = activeCount,
				discoveredCount = discoveredCount,
			}
		end

		local function addHexLayer(parent, cx, cy, radius, color, zIndex, transparency)
			local w = math.round(radius)
			local h = math.round(radius * 1.73205)
			if w % 2 == 1 then w += 1 end
			if h % 2 == 1 then h += 1 end
			local parts = {}
			for _, rot in ipairs({ 0, 60, -60 }) do
				local f = Instance.new("Frame")
				f.Name = "Hex"
				f.AnchorPoint = Vector2.new(0.5, 0.5)
				f.Position = UDim2.fromOffset(cx, cy)
				f.Size = UDim2.fromOffset(w, h)
				f.Rotation = rot
				f.BackgroundColor3 = color
				f.BackgroundTransparency = transparency or 0
				f.BorderSizePixel = 0
				f.ZIndex = zIndex
				f.Parent = parent
				table.insert(parts, f)
			end
			return parts
		end

		ui.HivePreview = function(configKey, fieldKey, inspectOnly)
			local hive = state.hive or (localPlayer and localPlayer:FindFirstChild("Honeycomb") and localPlayer.Honeycomb.Value)
			if not hive or not hive:FindFirstChild("Cells") then
				ui.Notify("Hive Preview", "Claim a hive first to preview it.")
				return
			end

			local existingModal = ScreenGui:FindFirstChild("Modal")
			if existingModal then
				existingModal:Destroy()
			end

			local beeSelection = (not inspectOnly and configKey) and cfg[configKey] or nil
			local beeModels = ReplicatedStorage:FindFirstChild("BeeModels")
			local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
			local modalW = 316
			local modalH = math.clamp(math.floor(vp.Y * 0.84), 380, 620)

			local modal = Instance.new("Frame")
			modal.Name = "Modal"
			modal.BackgroundColor3 = Color3.fromRGB(24, 26, 30)
			modal.BorderSizePixel = 0
			modal.AnchorPoint = Vector2.new(0.5, 0.5)
			modal.Position = UDim2.new(0.5, 0, 0.5, 0)
			modal.Size = UDim2.fromOffset(modalW, modalH)
			modal.ZIndex = 40
			modal.Parent = ScreenGui

			local mCorner = Instance.new("UICorner")
			mCorner.CornerRadius = UDim.new(0, 8)
			mCorner.Parent = modal

			local mStroke = Instance.new("UIStroke")
			mStroke.Color = Color3.fromRGB(58, 63, 74)
			mStroke.Thickness = 1
			mStroke.Parent = modal

			-- Header bar (draggable)
			local header = Instance.new("Frame")
			header.Name = "Header"
			header.BackgroundColor3 = Color3.fromRGB(32, 35, 41)
			header.BorderSizePixel = 0
			header.Size = UDim2.new(1, 0, 0, 38)
			header.ZIndex = 41
			header.Parent = modal

			local hCorner = Instance.new("UICorner")
			hCorner.CornerRadius = UDim.new(0, 8)
			hCorner.Parent = header

			local hMask = Instance.new("Frame")
			hMask.BackgroundColor3 = Color3.fromRGB(32, 35, 41)
			hMask.BorderSizePixel = 0
			hMask.Position = UDim2.new(0, 0, 1, -8)
			hMask.Size = UDim2.new(1, 0, 0, 8)
			hMask.ZIndex = 41
			hMask.Parent = header

			local titleLbl = Instance.new("TextLabel")
			titleLbl.BackgroundTransparency = 1
			titleLbl.Font = Enum.Font.GothamBold
			titleLbl.Text = inspectOnly and "Hive Preview" or "Select Hive Slot"
			titleLbl.TextColor3 = Color3.fromRGB(236, 240, 246)
			titleLbl.TextSize = 13
			titleLbl.TextXAlignment = Enum.TextXAlignment.Left
			titleLbl.Position = UDim2.fromOffset(12, 3)
			titleLbl.Size = UDim2.new(1, -84, 0, 17)
			titleLbl.ZIndex = 42
			titleLbl.Parent = header

			local subLbl = Instance.new("TextLabel")
			subLbl.BackgroundTransparency = 1
			subLbl.Font = Enum.Font.GothamMedium
			subLbl.Text = "Loading hive..."
			subLbl.TextColor3 = Color3.fromRGB(160, 170, 186)
			subLbl.TextSize = 10
			subLbl.TextXAlignment = Enum.TextXAlignment.Left
			subLbl.Position = UDim2.fromOffset(12, 20)
			subLbl.Size = UDim2.new(1, -84, 0, 14)
			subLbl.ZIndex = 42
			subLbl.Parent = header

			local refreshBtn = Instance.new("TextButton")
			refreshBtn.AutoButtonColor = false
			refreshBtn.BackgroundColor3 = Color3.fromRGB(48, 52, 62)
			refreshBtn.BorderSizePixel = 0
			refreshBtn.Font = Enum.Font.GothamBold
			refreshBtn.Text = "↻"
			refreshBtn.TextColor3 = Color3.fromRGB(224, 230, 238)
			refreshBtn.TextSize = 14
			refreshBtn.Position = UDim2.new(1, -64, 0.5, -11)
			refreshBtn.Size = UDim2.fromOffset(24, 22)
			refreshBtn.ZIndex = 42
			refreshBtn.Parent = header
			local rfCorner = Instance.new("UICorner")
			rfCorner.CornerRadius = UDim.new(0, 5)
			rfCorner.Parent = refreshBtn

			local closeBtn = Instance.new("TextButton")
			closeBtn.AutoButtonColor = false
			closeBtn.BackgroundColor3 = Color3.fromRGB(64, 52, 56)
			closeBtn.BorderSizePixel = 0
			closeBtn.Font = Enum.Font.GothamBold
			closeBtn.Text = "✕"
			closeBtn.TextColor3 = Color3.fromRGB(238, 226, 228)
			closeBtn.TextSize = 12
			closeBtn.Position = UDim2.new(1, -34, 0.5, -11)
			closeBtn.Size = UDim2.fromOffset(24, 22)
			closeBtn.ZIndex = 42
			closeBtn.Parent = header
			local clCorner = Instance.new("UICorner")
			clCorner.CornerRadius = UDim.new(0, 5)
			clCorner.Parent = closeBtn

			closeBtn.MouseButton1Click:Connect(function()
				modal:Destroy()
			end)

			-- Drag support on header (cleanly disconnected when modal closes)
			do
				local dragging = false
				local dragStart, startPos
				header.InputBegan:Connect(function(inp)
					if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
						dragging = true
						dragStart = inp.Position
						startPos = modal.Position
					end
				end)
				local cChanged = UserInputService.InputChanged:Connect(function(inp)
					if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
						local d = inp.Position - dragStart
						modal.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
					end
				end)
				local cEnded = UserInputService.InputEnded:Connect(function(inp)
					if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
						dragging = false
					end
				end)
				modal.Destroying:Connect(function()
					dragging = false
					if cChanged then cChanged:Disconnect() end
					if cEnded then cEnded:Disconnect() end
				end)
			end

			-- Hover / Info bar
			local infoBar = Instance.new("TextLabel")
			infoBar.Name = "InfoBar"
			infoBar.BackgroundColor3 = Color3.fromRGB(29, 32, 38)
			infoBar.BorderSizePixel = 0
			infoBar.Font = Enum.Font.GothamMedium
			infoBar.Text = inspectOnly and "Hover a bee to inspect • Click a combo below to highlight" or "Hover to inspect • Click any bee hex to select slot"
			infoBar.TextColor3 = Color3.fromRGB(186, 196, 212)
			infoBar.TextSize = 11
			infoBar.TextTruncate = Enum.TextTruncate.AtEnd
			infoBar.Position = UDim2.fromOffset(0, 38)
			infoBar.Size = UDim2.new(1, 0, 0, 22)
			infoBar.ZIndex = 41
			infoBar.Parent = modal

			-- Body scroll container
			local scroll = Instance.new("ScrollingFrame")
			scroll.Name = "Box"
			scroll.BackgroundTransparency = 1
			scroll.BorderSizePixel = 0
			scroll.Position = UDim2.fromOffset(0, 62)
			scroll.Size = UDim2.new(1, 0, 1, -66)
			scroll.ScrollBarThickness = 5
			scroll.ScrollBarImageColor3 = Color3.fromRGB(92, 98, 112)
			scroll.ScrollingDirection = Enum.ScrollingDirection.Y
			scroll.ZIndex = 41
			scroll.Parent = modal

			local function renderHive()
				for _, ch in ipairs(scroll:GetChildren()) do
					ch:Destroy()
				end

				local comboState = readHiveComboState(hive)
				local honeycombCache = gameApi and gameApi.Cache and gameApi:Cache("Honeycomb") or nil

				-- Hexagon honeycomb geometry (exact BSS stagger: columns 2 & 4 shifted UP by 0.5 row)
				local R = 24
				local colStep = 40
				local rowStep = 46
				local staggerY = 23
				local gridW = 4 * colStep + R * 2
				local originX = math.floor((modalW - 8 - gridW) * 0.5) + R

				-- Determine highest unlocked/occupied row so the preview fits tightly without huge empty space
				local maxRow = 5
				local beeCount = 0
				local unlockedCount = 0
				local cellData = {}
				for c = 1, 5 do
					for r = 1, 10 do
						local cell = hive.Cells:FindFirstChild("C" .. c .. "," .. r)
						if cell then
							local hasFace = cell:FindFirstChild("Faceplate") ~= nil
							local isLocked = cell:FindFirstChild("CellLocked") and cell.CellLocked.Value == true
							if hasFace or not isLocked then
								unlockedCount += 1
								if hasFace then beeCount += 1 end
								if r > maxRow then maxRow = r end
								cellData[c .. "," .. r] = { cell = cell, hasFace = hasFace, c = c, r = r }
							end
						end
					end
				end

				local topPad = 38
				local gridH = (maxRow - 1) * rowStep + 42 + staggerY
				local baseBottomY = topPad + gridH

				-- Subtle honeycomb frame silhouette behind the hive (matches BSS hive stand/arch)
				local hiveFrame = Instance.new("Frame")
				hiveFrame.Name = "HiveBackdrop"
				hiveFrame.BackgroundColor3 = Color3.fromRGB(30, 32, 38)
				hiveFrame.BorderSizePixel = 0
				hiveFrame.Position = UDim2.fromOffset(originX - R - 14, topPad - 24)
				hiveFrame.Size = UDim2.fromOffset(gridW + 28, gridH + 34)
				hiveFrame.ZIndex = 41
				hiveFrame.Parent = scroll
				local hfCorner = Instance.new("UICorner")
				hfCorner.CornerRadius = UDim.new(0, 14)
				hfCorner.Parent = hiveFrame
				local hfStroke = Instance.new("UIStroke")
				hfStroke.Color = Color3.fromRGB(76, 66, 46)
				hfStroke.Thickness = 1.5
				hfStroke.Parent = hiveFrame

				-- Hive base ledge bar at bottom (like in-game hive floor)
				local baseBar = Instance.new("Frame")
				baseBar.BackgroundColor3 = Color3.fromRGB(88, 72, 42)
				baseBar.BorderSizePixel = 0
				baseBar.Position = UDim2.fromOffset(originX - R - 18, baseBottomY + 8)
				baseBar.Size = UDim2.fromOffset(gridW + 36, 5)
				baseBar.ZIndex = 42
				baseBar.Parent = scroll
				local bbCorner = Instance.new("UICorner")
				bbCorner.CornerRadius = UDim.new(0, 3)
				bbCorner.Parent = baseBar

				-- Track rendered cells so combo filter chips can highlight/dim cells cleanly
				local cellVisuals = {}
				local activeHighlightCombo = nil

				for c = 1, 5 do
					for r = 1, maxRow do
						local ck = c .. "," .. r
						local cd = cellData[ck]
						if cd then
							local cell = cd.cell
							local cx = originX + (c - 1) * colStep
							-- Row 1 at bottom, maxRow at top; even columns (2, 4) shifted UP by half a row!
							local cy = topPad + staggerY + (maxRow - r) * rowStep - ((c % 2 == 0) and staggerY or 0) + 18

							local comboRec = comboState.cellCombos[ck]
							local isGifted = cd.hasFace and (cell:FindFirstChild("GiftedCell") ~= nil)
							local isSelected = (beeSelection ~= nil) and (beeSelection[fieldKey] == ck)

							if not cd.hasFace then
								-- Empty unlocked slot (preserves authentic BSS hive silhouette)
								local outerParts = addHexLayer(scroll, cx, cy, R, Color3.fromRGB(68, 60, 44), 42)
								addHexLayer(scroll, cx, cy, R - 3, Color3.fromRGB(27, 29, 34), 43)
								local hit = Instance.new("TextButton")
								hit.AutoButtonColor = false
								hit.BackgroundTransparency = 1
								hit.Text = ""
								hit.AnchorPoint = Vector2.new(0.5, 0.5)
								hit.Position = UDim2.fromOffset(cx, cy)
								hit.Size = UDim2.fromOffset(36, 32)
								hit.ZIndex = 46
								hit.Parent = scroll
								hit.MouseEnter:Connect(function()
									infoBar.Text = string.format("Slot [%d,%d] • Empty Unlocked Cell", c, r)
								end)
								cellVisuals[ck] = { combo = nil, dimTargets = outerParts }
							else
								local rawType = (cell:FindFirstChild("CellType") and cell.CellType.Value) or "BasicBee"
								local beeBaseName = string.gsub(rawType, "Bee$", "")
								local team = BEE_TEAMS[beeBaseName]
								local backCol = (cell:FindFirstChild("Backplate") and cell.Backplate.Color) or Color3.fromRGB(58, 58, 64)

								-- Outer hexagon border: Hive Combo border > Selected > Gifted > Default honey rim
								local outerColor = (comboRec and comboRec.color)
									or (isSelected and Color3.fromRGB(110, 178, 245))
									or (isGifted and Color3.fromRGB(238, 198, 52))
									or Color3.fromRGB(88, 76, 52)

								local outerParts = addHexLayer(scroll, cx, cy, R, outerColor, 42)
								local midParts = nil
								local innerRadius = R - 4

								-- Double ring when a cell has BOTH a Hive Combo border AND Gifted or Selected
								if comboRec and (isSelected or isGifted) then
									local midColor = isSelected and Color3.fromRGB(240, 246, 255) or Color3.fromRGB(244, 206, 58)
									midParts = addHexLayer(scroll, cx, cy, R - 4, midColor, 43)
									innerRadius = R - 6
								end

								local innerParts = addHexLayer(scroll, cx, cy, innerRadius, backCol, 44)

								-- Bee face icon
								local faceImg = ""
								if beeModels then
									local bm = beeModels:FindFirstChild(beeBaseName) or beeModels:FindFirstChild(rawType)
									local ft = bm and bm:FindFirstChild("FaceTexture")
									if ft and ft:IsA("Decal") then
										faceImg = ft.Texture
									end
								end

								local btn = Instance.new("ImageButton")
								btn.Name = "Cell_" .. ck
								btn.AutoButtonColor = false
								btn.BackgroundTransparency = 1
								btn.AnchorPoint = Vector2.new(0.5, 0.5)
								btn.Position = UDim2.fromOffset(cx, cy)
								btn.Size = UDim2.fromOffset(26, 26)
								btn.Image = faceImg
								if team ~= "Skip" then
									btn.ImageColor3 = TEAM_COLORS[team or "None"]
								end
								btn.ZIndex = 45
								btn.Parent = scroll

								-- Level & Mutation color from live LevelPart
								local lvlText, lvlColor, isRadioactive = "1", Color3.new(1, 1, 1), false
								for _, child in ipairs(cell:GetChildren()) do
									if child.Name == "LevelPart" and child:FindFirstChild("SurfaceGui") then
										local tl = child.SurfaceGui:FindFirstChild("TextLabel")
										if tl then
											if tl.Text == "☢️" then
												isRadioactive = true
											else
												lvlText = tl.Text
												lvlColor = tl.TextColor3
											end
										end
									end
								end

								local hasMutation = false
								if honeycombCache then
									local hcCol = honeycombCache["x" .. c]
									local hcSlot = hcCol and hcCol["y" .. r]
									if hcSlot and hcSlot.Mutas ~= nil and (type(hcSlot.Mutas) ~= "table" or next(hcSlot.Mutas) ~= nil) then
										hasMutation = true
									end
								end

								local lvlLbl = Instance.new("TextLabel")
								lvlLbl.BackgroundTransparency = 1
								lvlLbl.Font = Enum.Font.GothamBold
								lvlLbl.Text = lvlText
								lvlLbl.TextColor3 = lvlColor
								lvlLbl.TextSize = 10
								lvlLbl.TextStrokeTransparency = 0.15
								lvlLbl.TextXAlignment = Enum.TextXAlignment.Left
								lvlLbl.TextYAlignment = Enum.TextYAlignment.Bottom
								lvlLbl.AnchorPoint = Vector2.new(0.5, 0.5)
								lvlLbl.Position = UDim2.fromOffset(cx - 5, cy + 7)
								lvlLbl.Size = UDim2.fromOffset(18, 14)
								lvlLbl.ZIndex = 46
								lvlLbl.Parent = scroll

								if isGifted then
									local starLbl = Instance.new("TextLabel")
									starLbl.BackgroundTransparency = 1
									starLbl.Font = Enum.Font.GothamBold
									starLbl.Text = "★"
									starLbl.TextColor3 = Color3.fromRGB(255, 226, 56)
									starLbl.TextSize = 11
									starLbl.TextStrokeTransparency = 0.2
									starLbl.AnchorPoint = Vector2.new(0.5, 0.5)
									starLbl.Position = UDim2.fromOffset(cx - 8, cy - 8)
									starLbl.Size = UDim2.fromOffset(12, 12)
									starLbl.ZIndex = 46
									starLbl.Parent = scroll
								end

								if isRadioactive or hasMutation then
									local mutLbl = Instance.new("TextLabel")
									mutLbl.BackgroundTransparency = 1
									mutLbl.Font = Enum.Font.GothamBold
									mutLbl.Text = isRadioactive and "☢" or "•"
									mutLbl.TextColor3 = isRadioactive and Color3.fromRGB(145, 240, 120) or Color3.fromRGB(160, 232, 150)
									mutLbl.TextSize = isRadioactive and 9 or 13
									mutLbl.TextStrokeTransparency = 0.2
									mutLbl.AnchorPoint = Vector2.new(0.5, 0.5)
									mutLbl.Position = UDim2.fromOffset(cx + 8, cy - 8)
									mutLbl.Size = UDim2.fromOffset(12, 12)
									mutLbl.ZIndex = 46
									mutLbl.Parent = scroll
								end

								if isSelected then
									local selLbl = Instance.new("TextLabel")
									selLbl.BackgroundColor3 = Color3.fromRGB(42, 92, 148)
									selLbl.BorderSizePixel = 0
									selLbl.Font = Enum.Font.GothamBold
									selLbl.Text = "SEL"
									selLbl.TextColor3 = Color3.fromRGB(240, 248, 255)
									selLbl.TextSize = 8
									selLbl.AnchorPoint = Vector2.new(0.5, 0.5)
									selLbl.Position = UDim2.fromOffset(cx + 5, cy + 9)
									selLbl.Size = UDim2.fromOffset(20, 11)
									selLbl.ZIndex = 47
									selLbl.Parent = scroll
									local sc = Instance.new("UICorner")
									sc.CornerRadius = UDim.new(0, 3)
									sc.Parent = selLbl
								end

								local hoverDesc = string.format(
									"[%d,%d] %s%s Bee (Lvl %s)%s%s",
									c, r,
									isGifted and "Gifted " or "",
									beeBaseName,
									tostring(lvlText),
									hasMutation and " • Mut" or "",
									comboRec and (" • Combo: " .. comboRec.name) or ""
								)

								btn.MouseEnter:Connect(function()
									infoBar.Text = hoverDesc
								end)

								btn.MouseButton1Click:Connect(function()
									if beeSelection and fieldKey then
										beeSelection[fieldKey] = ck
										saveConfig()
										modal:Destroy()
									else
										infoBar.Text = hoverDesc
									end
								end)

								local dimTargets = { btn }
								for _, p in ipairs(outerParts) do table.insert(dimTargets, p) end
								if midParts then
									for _, p in ipairs(midParts) do table.insert(dimTargets, p) end
								end
								for _, p in ipairs(innerParts) do table.insert(dimTargets, p) end
								cellVisuals[ck] = { combo = comboRec, dimTargets = dimTargets, btn = btn }
							end
						end
					end
				end

				-- Update header summary
				subLbl.Text = string.format(
					"%d/%d Bees • %d Active Combos (%d Discovered)",
					beeCount, unlockedCount, comboState.activeCount, comboState.discoveredCount
				)

				-- Active Hive Combos Legend below the hive
				local legendY = baseBottomY + 22
				if #comboState.combos > 0 then
					local legTitle = Instance.new("TextLabel")
					legTitle.BackgroundTransparency = 1
					legTitle.Font = Enum.Font.GothamBold
					legTitle.Text = "Active Hive Combos (click to highlight):"
					legTitle.TextColor3 = Color3.fromRGB(178, 188, 204)
					legTitle.TextSize = 11
					legTitle.TextXAlignment = Enum.TextXAlignment.Left
					legTitle.Position = UDim2.fromOffset(14, legendY)
					legTitle.Size = UDim2.new(1, -28, 0, 16)
					legTitle.ZIndex = 42
					legTitle.Parent = scroll
					legendY += 20

					local function applyComboHighlight(targetCombo)
						activeHighlightCombo = (activeHighlightCombo == targetCombo) and nil or targetCombo
						for _, vis in pairs(cellVisuals) do
							local dim = activeHighlightCombo ~= nil and vis.combo ~= activeHighlightCombo
							for _, obj in ipairs(vis.dimTargets) do
								if obj:IsA("ImageButton") then
									obj.ImageTransparency = dim and 0.72 or 0
								elseif obj:IsA("Frame") then
									obj.BackgroundTransparency = dim and 0.75 or 0
								end
							end
						end
						if activeHighlightCombo then
							infoBar.Text = string.format("Highlighting Combo: %s (%d cells) — click again to reset", activeHighlightCombo.name, #activeHighlightCombo.cells)
						else
							infoBar.Text = inspectOnly and "Hover a bee to inspect • Click a combo below to highlight" or "Hover to inspect • Click any bee hex to select slot"
						end
					end

					for _, cRec in ipairs(comboState.combos) do
						local chip = Instance.new("TextButton")
						chip.AutoButtonColor = false
						chip.BackgroundColor3 = Color3.fromRGB(33, 36, 43)
						chip.BorderSizePixel = 0
						chip.Text = ""
						chip.Position = UDim2.fromOffset(14, legendY)
						chip.Size = UDim2.new(1, -28, 0, 22)
						chip.ZIndex = 42
						chip.Parent = scroll

						local cc = Instance.new("UICorner")
						cc.CornerRadius = UDim.new(0, 5)
						cc.Parent = chip

						local cs = Instance.new("UIStroke")
						cs.Color = cRec.color
						cs.Thickness = 1.2
						cs.Transparency = 0.25
						cs.Parent = chip

						local swatch = Instance.new("Frame")
						swatch.BackgroundColor3 = cRec.color
						swatch.BorderSizePixel = 0
						swatch.Position = UDim2.fromOffset(7, 5)
						swatch.Size = UDim2.fromOffset(12, 12)
						swatch.ZIndex = 43
						swatch.Parent = chip
						local swc = Instance.new("UICorner")
						swc.CornerRadius = UDim.new(0, 3)
						swc.Parent = swatch

						local cLbl = Instance.new("TextLabel")
						cLbl.BackgroundTransparency = 1
						cLbl.Font = Enum.Font.GothamMedium
						cLbl.Text = string.format("%s (%d)", cRec.name, #cRec.cells)
						cLbl.TextColor3 = Color3.fromRGB(224, 230, 240)
						cLbl.TextSize = 11
						cLbl.TextXAlignment = Enum.TextXAlignment.Left
						cLbl.TextTruncate = Enum.TextTruncate.AtEnd
						cLbl.Position = UDim2.fromOffset(25, 0)
						cLbl.Size = UDim2.new(1, -32, 1, 0)
						cLbl.ZIndex = 43
						cLbl.Parent = chip

						chip.MouseButton1Click:Connect(function()
							applyComboHighlight(cRec)
						end)

						legendY += 26
					end
				else
					local noComboLbl = Instance.new("TextLabel")
					noComboLbl.BackgroundTransparency = 1
					noComboLbl.Font = Enum.Font.GothamMedium
					noComboLbl.Text = "No active Hive Combo borders detected on hive."
					noComboLbl.TextColor3 = Color3.fromRGB(132, 142, 158)
					noComboLbl.TextSize = 10
					noComboLbl.Position = UDim2.fromOffset(14, legendY)
					noComboLbl.Size = UDim2.new(1, -28, 0, 16)
					noComboLbl.ZIndex = 42
					noComboLbl.Parent = scroll
					legendY += 20
				end

				scroll.CanvasSize = UDim2.fromOffset(0, legendY + 10)
			end

			refreshBtn.MouseButton1Click:Connect(renderHive)
			renderHive()
		end
	end
