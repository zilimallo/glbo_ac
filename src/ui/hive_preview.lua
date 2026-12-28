	-- ============================================================================
	-- Hexagonal Hive Preview, Slot Picker & Sacrifice Selector
	--  * Matches real BSS 5x10 staggered honeycomb geometry (cols 2 & 4 shifted UP 0.5 row)
	--  * Uses live ReplicatedStorage.HiveCombos (exact Color, Placements, PlainName, Display)
	--    plus ClientStatCache("HiveCombos") Active/Discovered & Beam fallback
	--  * Modes:
	--      "select"    -> single-slot picker (Auto RJ / Hive Leveler)
	--      "inspect"   -> read-only preview + optional target combo ghost overlay
	--      "sacrifice" -> multi-select Sacrifice Slots for Auto Hive Combo Badge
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

		local EVENT_BEES = {
			Bear = true,
			Cobalt = true,
			Crimson = true,
			Digital = true,
			Festive = true,
			Gummy = true,
			Photon = true,
			Puppy = true,
			Tabby = true,
			Vicious = true,
			Windy = true,
		}

		local MYTHIC_BEES = {
			Buoyant = true,
			Fuzzy = true,
			Precise = true,
			Spicy = true,
			Tadpole = true,
			Vector = true,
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

		local hcModCache = nil
		local hcByNameCache = nil
		local hcTotalCount = 204

		local function loadHiveCombosModule()
			if hcModCache ~= nil then
				return hcModCache, hcByNameCache, hcTotalCount
			end
			hcModCache = false
			hcByNameCache = {}
			pcall(function()
				local modInst = ReplicatedStorage:FindFirstChild("HiveCombos")
				if not modInst then
					return
				end
				local ok, mod = pcall(secureCall, require, modInst)
				if not ok or type(mod) ~= "table" then
					return
				end
				hcModCache = mod
				local allList = nil
				if type(mod.GetAll) == "function" then
					local ok2, r2 = pcall(secureCall, mod.GetAll)
					if ok2 and type(r2) == "table" then
						allList = r2
					end
				end
				if type(allList) == "table" then
					local cnt = 0
					for _, def in pairs(allList) do
						if type(def) == "table" and def.Name then
							cnt += 1
							hcByNameCache[tostring(def.Name)] = def
						end
					end
					if cnt > 0 then
						hcTotalCount = cnt
					end
				end
			end)
			return hcModCache, hcByNameCache, hcTotalCount
		end

		local function getComboDef(name)
			local mod, byName = loadHiveCombosModule()
			if byName and byName[tostring(name)] then
				return byName[tostring(name)]
			end
			if mod and type(mod.Get) == "function" then
				local ok, def = pcall(secureCall, mod.Get, name)
				if ok and type(def) == "table" then
					if byName then
						byName[tostring(name)] = def
					end
					return def
				end
			end
			return nil
		end

		local function resolvePlacementSlots(def, anchorX, anchorY)
			if type(def) ~= "table" then
				return nil
			end
			if type(def.Placements) == "table" and anchorX and anchorY then
				for _, pl in ipairs(def.Placements) do
					if type(pl) == "table" and pl.X == anchorX and pl.Y == anchorY and type(pl.Slots) == "table" then
						return pl.Slots
					end
				end
			end
			local mod = loadHiveCombosModule()
			if mod and type(mod.GetSlots) == "function" and anchorX and anchorY then
				local ok, slots = pcall(secureCall, mod.GetSlots, def, anchorX, anchorY)
				if ok and type(slots) == "table" then
					return slots
				end
			end
			return nil
		end

		local function toColor3(val)
			if typeof(val) == "Color3" then
				return val
			elseif typeof(val) == "BrickColor" then
				return val.Color
			elseif typeof(val) == "ColorSequence" and val.Keypoints and val.Keypoints[1] then
				return val.Keypoints[1].Value
			end
			return nil
		end

		local function hashColor(label)
			local h = 0
			local s = tostring(label or "Combo")
			for idx = 1, #s do
				h = (h * 31 + string.byte(s, idx)) % 100000
			end
			return FALLBACK_COMBO_COLORS[(h % #FALLBACK_COMBO_COLORS) + 1]
		end

		local function getBadgeTierLabel(discovered)
			if discovered >= 200 then return "Grandmaster"
			elseif discovered >= 100 then return "Master"
			elseif discovered >= 50 then return "Ace"
			elseif discovered >= 20 then return "Hotshot"
			elseif discovered >= 5 then return "Cadet"
			end
			return "None"
		end

		local function readHiveComboState(hive)
			local _, _, totalCombos = loadHiveCombosModule()
			local cellCombos = {}
			local comboList = {}
			local comboByKey = {}
			local discoveredCount = 0
			local activeCount = 0

			-- Layer 1 (Exact BSS API): ClientStatCache("HiveCombos") + RS.HiveCombos.Get/Placements
			pcall(function()
				local hc = gameApi and gameApi.Cache and gameApi:Cache({ "HiveCombos" })
				if type(hc) ~= "table" then
					return
				end
				if type(hc.Discovered) == "table" then
					local seenD = {}
					for k, v in pairs(hc.Discovered) do
						local id = (type(v) == "string") and v or tostring(k)
						if not seenD[id] then
							seenD[id] = true
							discoveredCount += 1
						end
					end
				end
				if type(hc.Active) == "table" then
					for idx, entry in pairs(hc.Active) do
						if type(entry) == "table" and entry.Name then
							activeCount += 1
							local comboId = tostring(entry.Name)
							local ax = tonumber(entry.X)
							local ay = tonumber(entry.Y)
							local def = getComboDef(comboId)
							local cName = (def and (def.PlainName or def.DisplayName)) or comboId
							cName = string.gsub(tostring(cName), '^"(.*)"$', "%1")
							local buffText = (def and type(def.Display) == "string") and string.gsub(def.Display, "\n", " | ") or ""
							local col = (def and toColor3(def.Color)) or hashColor(comboId)
							local recKey = comboId .. "@" .. tostring(ax) .. "," .. tostring(ay) .. "#" .. tostring(idx)
							local rec = {
								key = recKey,
								id = comboId,
								name = cName,
								buff = buffText,
								color = col,
								cells = {},
								cellSet = {},
							}
							local slots = resolvePlacementSlots(def, ax, ay)
							if type(slots) == "table" then
								for _, pair in ipairs(slots) do
									local c = tonumber(pair[1] or pair.X or pair.x)
									local r = tonumber(pair[2] or pair.Y or pair.y)
									if c and r and c >= 1 and c <= 5 and r >= 1 and r <= 10 then
										local ck = c .. "," .. r
										if not rec.cellSet[ck] then
											rec.cellSet[ck] = true
											table.insert(rec.cells, ck)
										end
										if not cellCombos[ck] then
											cellCombos[ck] = rec
										end
									end
								end
							end
							comboByKey[comboId] = rec
							table.insert(comboList, rec)
						end
					end
				end
			end)

			-- Layer 2 (Live 3D Beam fallback from workspace.HiveComboBorders.<hive.Name>.HCxxx)
			pcall(function()
				local wsHB = workspace:FindFirstChild("HiveComboBorders")
				local hiveFolder = wsHB and hive and wsHB:FindFirstChild(hive.Name)
				if not hiveFolder then
					return
				end
				local cellsFolder = hive:FindFirstChild("Cells")
				local cellWorld = {}
				if cellsFolder then
					for c = 1, 5 do
						for r = 1, 10 do
							local cell = cellsFolder:FindFirstChild("C" .. c .. "," .. r)
							local part = cell and (cell:FindFirstChild("Cell") or cell:FindFirstChild("Backplate"))
							if part and part:IsA("BasePart") then
								cellWorld[c .. "," .. r] = part.Position
							end
						end
					end
				end

				for _, ch in ipairs(hiveFolder:GetChildren()) do
					if string.sub(ch.Name, 1, 2) == "HC" then
						local comboId = ch.Name
						-- Read actual Beam color (Holder Part is always invisible gray, real color is on Line[Beam])
						local beamCol = nil
						local beamCells = {}
						for _, d in ipairs(ch:GetDescendants()) do
							if d:IsA("Beam") and d.Enabled then
								if not beamCol then
									beamCol = toColor3(d.Color)
								end
								if not comboByKey[comboId] and d.Attachment0 and d.Attachment1 then
									local mid = (d.Attachment0.WorldPosition + d.Attachment1.WorldPosition) * 0.5
									for ck, cp in pairs(cellWorld) do
										if math.abs(mid.X - cp.X) <= 3.0 and math.abs(mid.Y - cp.Y) <= 2.3 then
											beamCells[ck] = true
										end
									end
								end
							end
						end
						if comboByKey[comboId] then
							-- Keep exact def.Color when present, fallback to Beam color if missing
							if not comboByKey[comboId].color and beamCol then
								comboByKey[comboId].color = beamCol
							end
						elseif beamCol and next(beamCells) ~= nil then
							local def = getComboDef(comboId)
							local cName = (def and (def.PlainName or def.DisplayName)) or comboId
							cName = string.gsub(tostring(cName), '^"(.*)"$', "%1")
							local buffText = (def and type(def.Display) == "string") and string.gsub(def.Display, "\n", " | ") or ""
							local rec = {
								key = comboId,
								id = comboId,
								name = cName,
								buff = buffText,
								color = (def and toColor3(def.Color)) or beamCol,
								cells = {},
								cellSet = {},
							}
							for ck in pairs(beamCells) do
								rec.cellSet[ck] = true
								table.insert(rec.cells, ck)
								if not cellCombos[ck] then
									cellCombos[ck] = rec
								end
							end
							comboByKey[comboId] = rec
							table.insert(comboList, rec)
						end
					end
				end
			end)

			if activeCount == 0 and #comboList > 0 then
				activeCount = #comboList
			end

			return {
				cellCombos = cellCombos,
				combos = comboList,
				activeCount = activeCount,
				discoveredCount = discoveredCount,
				totalCombos = totalCombos,
				badgeTier = getBadgeTierLabel(discoveredCount),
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

		-- modeOrInspect: false/"select" (single picker), true/"inspect" (preview + optional overlay), "sacrifice" (multi-select sacrifice slots)
		-- opts: { overlay = { name, color, cells = { ["c,r"] = { bee, matched } } }, onChanged = fn }
		ui.HivePreview = function(configKey, fieldKey, modeOrInspect, opts)
			local hive = state.hive or (localPlayer and localPlayer:FindFirstChild("Honeycomb") and localPlayer.Honeycomb.Value)
			if not hive or not hive:FindFirstChild("Cells") then
				ui.Notify("Hive Preview", "Claim a hive first to preview it.")
				return
			end

			local mode = "select"
			if modeOrInspect == true or modeOrInspect == "inspect" then
				mode = "inspect"
			elseif modeOrInspect == "sacrifice" then
				mode = "sacrifice"
			end
			opts = type(opts) == "table" and opts or {}

			local existingModal = ScreenGui:FindFirstChild("Modal")
			if existingModal then
				existingModal:Destroy()
			end

			local beeSelection = (mode == "select" and configKey) and cfg[configKey] or nil
			local beeModels = ReplicatedStorage:FindFirstChild("BeeModels")
			local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
			local modalW = 324
			local modalH = math.clamp(math.floor(vp.Y * 0.85), 390, 635)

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
			titleLbl.Text = mode == "sacrifice" and "Select Sacrifice Slots (Hive Combos)"
				or (mode == "inspect" and (opts.overlay and ("Combo Overlay: " .. tostring(opts.overlay.name)) or "Hive Preview") or "Select Hive Slot")
			titleLbl.TextColor3 = Color3.fromRGB(236, 240, 246)
			titleLbl.TextSize = 12
			titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
			titleLbl.TextXAlignment = Enum.TextXAlignment.Left
			titleLbl.Position = UDim2.fromOffset(12, 3)
			titleLbl.Size = UDim2.new(1, -82, 0, 17)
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
			subLbl.Size = UDim2.new(1, -82, 0, 14)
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

			-- Drag support on header (cleanly disconnected on close)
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
			local defaultInfoText = mode == "sacrifice"
				and "Click hexes to toggle Sacrifice Slots (Event bees protected)"
				or (mode == "inspect" and "Hover a hex to inspect • Click a combo below to highlight" or "Hover to inspect • Click any bee hex to select slot")

			local infoBar = Instance.new("TextLabel")
			infoBar.Name = "InfoBar"
			infoBar.BackgroundColor3 = Color3.fromRGB(29, 32, 38)
			infoBar.BorderSizePixel = 0
			infoBar.Font = Enum.Font.GothamMedium
			infoBar.Text = defaultInfoText
			infoBar.TextColor3 = Color3.fromRGB(186, 196, 212)
			infoBar.TextSize = 10
			infoBar.TextTruncate = Enum.TextTruncate.AtEnd
			infoBar.Position = UDim2.fromOffset(0, 38)
			infoBar.Size = UDim2.new(1, 0, 0, 22)
			infoBar.ZIndex = 41
			infoBar.Parent = modal

			local footerH = (mode == "sacrifice") and 34 or 0

			-- Body scroll container
			local scroll = Instance.new("ScrollingFrame")
			scroll.Name = "Box"
			scroll.BackgroundTransparency = 1
			scroll.BorderSizePixel = 0
			scroll.Position = UDim2.fromOffset(0, 62)
			scroll.Size = UDim2.new(1, 0, 1, -(66 + footerH))
			scroll.ScrollBarThickness = 5
			scroll.ScrollBarImageColor3 = Color3.fromRGB(92, 98, 112)
			scroll.ScrollingDirection = Enum.ScrollingDirection.Y
			scroll.ZIndex = 41
			scroll.Parent = modal

			local function getSacrificeTable()
				if not cfg.hivecombos then
					cfg.hivecombos = {}
				end
				if type(cfg.hivecombos.sacrificeslots) ~= "table" then
					cfg.hivecombos.sacrificeslots = {}
				end
				return cfg.hivecombos.sacrificeslots
			end

			local function countSacrificeSlots()
				local sac = cfg.hivecombos and cfg.hivecombos.sacrificeslots
				local n = 0
				if type(sac) == "table" then
					for _, v in pairs(sac) do
						if v then n += 1 end
					end
				end
				return n
			end

			local renderHive = nil

			if mode == "sacrifice" then
				local footer = Instance.new("Frame")
				footer.Name = "SacrificeFooter"
				footer.BackgroundColor3 = Color3.fromRGB(30, 33, 39)
				footer.BorderSizePixel = 0
				footer.Position = UDim2.new(0, 0, 1, -footerH)
				footer.Size = UDim2.new(1, 0, 0, footerH)
				footer.ZIndex = 42
				footer.Parent = modal

				local clearBtn = Instance.new("TextButton")
				clearBtn.AutoButtonColor = false
				clearBtn.BackgroundColor3 = Color3.fromRGB(72, 54, 58)
				clearBtn.BorderSizePixel = 0
				clearBtn.Font = Enum.Font.GothamBold
				clearBtn.Text = "Clear All"
				clearBtn.TextColor3 = Color3.fromRGB(238, 224, 226)
				clearBtn.TextSize = 11
				clearBtn.Position = UDim2.fromOffset(12, 6)
				clearBtn.Size = UDim2.fromOffset(88, 22)
				clearBtn.ZIndex = 43
				clearBtn.Parent = footer
				local cbc = Instance.new("UICorner")
				cbc.CornerRadius = UDim.new(0, 5)
				cbc.Parent = clearBtn

				local doneBtn = Instance.new("TextButton")
				doneBtn.AutoButtonColor = false
				doneBtn.BackgroundColor3 = Color3.fromRGB(52, 92, 74)
				doneBtn.BorderSizePixel = 0
				doneBtn.Font = Enum.Font.GothamBold
				doneBtn.Text = "Done"
				doneBtn.TextColor3 = Color3.fromRGB(232, 246, 238)
				doneBtn.TextSize = 11
				doneBtn.Position = UDim2.new(1, -100, 0, 6)
				doneBtn.Size = UDim2.fromOffset(88, 22)
				doneBtn.ZIndex = 43
				doneBtn.Parent = footer
				local dbc = Instance.new("UICorner")
				dbc.CornerRadius = UDim.new(0, 5)
				dbc.Parent = doneBtn

				clearBtn.MouseButton1Click:Connect(function()
					cfg.hivecombos.sacrificeslots = false
					saveConfig()
					if opts.onChanged then pcall(opts.onChanged) end
					if renderHive then renderHive() end
				end)

				doneBtn.MouseButton1Click:Connect(function()
					saveConfig()
					if opts.onChanged then pcall(opts.onChanged) end
					modal:Destroy()
				end)
			end

			renderHive = function()
				for _, ch in ipairs(scroll:GetChildren()) do
					ch:Destroy()
				end

				local comboState = readHiveComboState(hive)
				local honeycombCache = gameApi and gameApi.Cache and gameApi:Cache("Honeycomb") or nil
				local sacMap = (cfg.hivecombos and type(cfg.hivecombos.sacrificeslots) == "table") and cfg.hivecombos.sacrificeslots or {}
				local overlay = opts.overlay

				-- Hexagon honeycomb geometry (exact BSS stagger: columns 2 & 4 shifted UP by 0.5 row)
				local R = 24
				local colStep = 40
				local rowStep = 46
				local staggerY = 23
				local gridW = 4 * colStep + R * 2
				local originX = math.floor((modalW - 8 - gridW) * 0.5) + R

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

				-- Subtle honeycomb backdrop matching BSS hive frame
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

				local cellVisuals = {}
				local activeHighlightCombo = nil

				for c = 1, 5 do
					for r = 1, maxRow do
						local ck = c .. "," .. r
						local cd = cellData[ck]
						if cd then
							local cell = cd.cell
							local cx = originX + (c - 1) * colStep
							local cy = topPad + staggerY + (maxRow - r) * rowStep - ((c % 2 == 0) and staggerY or 0) + 18

							local comboRec = comboState.cellCombos[ck]
							local isGifted = cd.hasFace and (cell:FindFirstChild("GiftedCell") ~= nil)
							local isSelected = (beeSelection ~= nil) and (beeSelection[fieldKey] == ck)
							local isSacrifice = sacMap[ck] == true
							local ovCell = overlay and overlay.cells and overlay.cells[ck] or nil

							if not cd.hasFace then
								local outerCol = ovCell and (overlay.color or Color3.fromRGB(92, 174, 230))
									or (isSacrifice and Color3.fromRGB(230, 162, 76))
									or Color3.fromRGB(68, 60, 44)
								local outerParts = addHexLayer(scroll, cx, cy, R, outerCol, 42)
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
									infoBar.Text = string.format("[%d,%d] Empty Unlocked Cell%s", c, r, ovCell and (" • Needs: " .. tostring(ovCell.bee)) or "")
								end)
								cellVisuals[ck] = { combo = nil, dimTargets = outerParts }
							else
								local rawType = (cell:FindFirstChild("CellType") and cell.CellType.Value) or "BasicBee"
								local beeBaseName = string.gsub(rawType, "Bee$", "")
								local team = BEE_TEAMS[beeBaseName]
								local isEvent = EVENT_BEES[beeBaseName] == true
								local isMythic = MYTHIC_BEES[beeBaseName] == true
								local backCol = (cell:FindFirstChild("Backplate") and cell.Backplate.Color) or Color3.fromRGB(58, 58, 64)

								-- Outer hexagon border priority: Overlay > Sacrifice (in sacrifice mode) > Live Hive Combo > Selected > Gifted > Default honey rim
								local outerColor = (ovCell and (overlay.color or Color3.fromRGB(92, 174, 230)))
									or (mode == "sacrifice" and isSacrifice and Color3.fromRGB(232, 162, 74))
									or (comboRec and comboRec.color)
									or (isSacrifice and Color3.fromRGB(232, 162, 74))
									or (isSelected and Color3.fromRGB(110, 178, 245))
									or (isGifted and Color3.fromRGB(238, 198, 52))
									or Color3.fromRGB(88, 76, 52)

								local outerParts = addHexLayer(scroll, cx, cy, R, outerColor, 42)
								local midParts = nil
								local innerRadius = R - 4

								if (comboRec or ovCell or isSacrifice) and (isSelected or isGifted) then
									local midColor = isSelected and Color3.fromRGB(240, 246, 255) or Color3.fromRGB(244, 206, 58)
									midParts = addHexLayer(scroll, cx, cy, R - 4, midColor, 43)
									innerRadius = R - 6
								end

								local innerParts = addHexLayer(scroll, cx, cy, innerRadius, backCol, 44)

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

								if isSelected or isSacrifice or ovCell then
									local pill = Instance.new("TextLabel")
									pill.BorderSizePixel = 0
									pill.Font = Enum.Font.GothamBold
									pill.TextSize = 8
									pill.AnchorPoint = Vector2.new(0.5, 0.5)
									pill.Position = UDim2.fromOffset(cx + 4, cy + 10)
									pill.Size = UDim2.fromOffset(ovCell and 32 or 22, 11)
									pill.ZIndex = 47
									if ovCell then
										pill.BackgroundColor3 = ovCell.matched and Color3.fromRGB(48, 102, 70) or Color3.fromRGB(58, 78, 118)
										pill.TextColor3 = Color3.fromRGB(240, 246, 255)
										pill.Text = string.sub(tostring(ovCell.bee or "?"), 1, 5)
									elseif isSacrifice then
										pill.BackgroundColor3 = Color3.fromRGB(146, 94, 34)
										pill.TextColor3 = Color3.fromRGB(255, 244, 224)
										pill.Text = "SAC"
									else
										pill.BackgroundColor3 = Color3.fromRGB(42, 92, 148)
										pill.TextColor3 = Color3.fromRGB(240, 248, 255)
										pill.Text = "SEL"
									end
									pill.Parent = scroll
									local sc = Instance.new("UICorner")
									sc.CornerRadius = UDim.new(0, 3)
									sc.Parent = pill
								end

								local hoverDesc = string.format(
									"[%d,%d] %s%s Bee (L%s)%s%s%s",
									c, r,
									isGifted and "Gifted " or "",
									beeBaseName,
									tostring(lvlText),
									isSacrifice and " [SAC]" or "",
									ovCell and (" • Need: " .. tostring(ovCell.bee)) or "",
									comboRec and (" • " .. comboRec.name) or ""
								)

								btn.MouseEnter:Connect(function()
									infoBar.Text = hoverDesc
								end)

								btn.MouseButton1Click:Connect(function()
									if mode == "select" and beeSelection and fieldKey then
										beeSelection[fieldKey] = ck
										saveConfig()
										modal:Destroy()
									elseif mode == "sacrifice" then
										if isEvent then
											infoBar.Text = string.format("Blocked [%d,%d]: Event Bee (%s) cannot be sacrificed!", c, r, beeBaseName)
											return
										end
										local st = getSacrificeTable()
										if st[ck] then
											st[ck] = nil
											if next(st) == nil then
												cfg.hivecombos.sacrificeslots = false
											end
											infoBar.Text = string.format("Removed [%d,%d] from Sacrifice Slots (%d left)", c, r, countSacrificeSlots())
										else
											st[ck] = true
											local warnStr = (isMythic and " [WARN: Mythic!]" or "") .. (isGifted and " [WARN: Gifted!]" or "")
											infoBar.Text = string.format("Added [%d,%d] %s Bee%s (%d total)", c, r, beeBaseName, warnStr, countSacrificeSlots())
										end
										saveConfig()
										if opts.onChanged then pcall(opts.onChanged) end
										renderHive()
									else
										infoBar.Text = hoverDesc .. ((comboRec and comboRec.buff ~= "") and (" — " .. comboRec.buff) or "")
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
				if mode == "sacrifice" then
					local doableTxt = ""
					if state.hiveCombos and state.hiveCombos.countDoable then
						local okD, nDoable = pcall(state.hiveCombos.countDoable)
						if okD and type(nDoable) == "number" then
							doableTxt = " • Fits " .. tostring(nDoable) .. " undiscovered"
						end
					end
					subLbl.Text = string.format(
						"Sacrifice: %d slots%s • %d/%d (%s)",
						countSacrificeSlots(), doableTxt, comboState.discoveredCount, comboState.totalCombos, comboState.badgeTier
					)
				else
					subLbl.Text = string.format(
						"%d/%d Bees • %d Active • %d/%d (%s)",
						beeCount, unlockedCount, comboState.activeCount, comboState.discoveredCount, comboState.totalCombos, comboState.badgeTier
					)
				end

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
							local buffPart = (activeHighlightCombo.buff and activeHighlightCombo.buff ~= "") and (" — " .. activeHighlightCombo.buff) or ""
							infoBar.Text = string.format("%s (%d)%s", activeHighlightCombo.name, #activeHighlightCombo.cells, buffPart)
						else
							infoBar.Text = defaultInfoText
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
						cLbl.Text = string.format("%s (%d)%s", cRec.name, #cRec.cells, (cRec.buff ~= "" and (" — " .. cRec.buff) or ""))
						cLbl.TextColor3 = Color3.fromRGB(224, 230, 240)
						cLbl.TextSize = 10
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
					noComboLbl.Text = "No active Hive Combos detected on your hive."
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
