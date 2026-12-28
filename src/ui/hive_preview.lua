	-- ============================================================================
	-- Compact Interlocking Hexagonal Hive Preview, Slot Picker & Sacrifice Selector
	--  * Tight edge-to-edge BSS honeycomb (R=20, colStep=30, rowStep=34, cols 2&4 UP 17px)
	--  * True continuous outer-perimeter Hive Combo ribbons (black-cased, inset 0.88 so
	--    adjacent combos render cleanly side-by-side without overlapping internal edges)
	--  * Synced live to Config > Appearance & Themes via uiLook.bind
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

			-- Layer 1: ClientStatCache("HiveCombos") + RS.HiveCombos.Get/Placements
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

			-- Layer 2: Live 3D Beam fallback from workspace.HiveComboBorders.<hive.Name>.HCxxx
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

		-- Exact pixel-sharp flat-topped hexagon layer (3 rotated rectangles at 0, +60, -60)
		local function addHexRects(parent, cx, cy, w, h, color, zIndex, transparency)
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

		-- Draw continuous outer-perimeter ribbon border around a set of hex cells (matches BSS combo outline!)
		-- Only draws edges whose neighbor is NOT in cellSet; inset slightly (0.87) so adjacent combos never clash
		local function drawPerimeterRibbon(parent, c, r, cx, cy, cellSet, color, baseZ, outList)
			local isEven = (c % 2 == 0)
			local inset = 0.87
			local edges = {
				{ c,     r + 1,                        0,    -17,    0   }, -- Top
				{ c,     r - 1,                        0,     17,    0   }, -- Bottom
				{ c + 1, isEven and (r + 1) or r,      15,  -8.5,   59.5 }, -- Top-Right
				{ c + 1, isEven and r or (r - 1),      15,   8.5,  -59.5 }, -- Bottom-Right
				{ c - 1, isEven and (r + 1) or r,     -15,  -8.5,  -59.5 }, -- Top-Left
				{ c - 1, isEven and r or (r - 1),     -15,   8.5,   59.5 }, -- Bottom-Left
			}
			for _, e in ipairs(edges) do
				local nKey = e[1] .. "," .. e[2]
				if not cellSet[nKey] then
					local mx = math.round(cx + e[3] * inset)
					local my = math.round(cy + e[4] * inset)
					local rot = e[5]

					-- Black outer casing (Z = baseZ)
					local casing = Instance.new("Frame")
					casing.Name = "ComboCasing"
					casing.AnchorPoint = Vector2.new(0.5, 0.5)
					casing.Position = UDim2.fromOffset(mx, my)
					casing.Size = UDim2.fromOffset(22, 5)
					casing.Rotation = rot
					casing.BackgroundColor3 = Color3.fromRGB(16, 14, 14)
					casing.BorderSizePixel = 0
					casing.ZIndex = baseZ
					casing.Parent = parent
					local cCor = Instance.new("UICorner")
					cCor.CornerRadius = UDim.new(1, 0)
					cCor.Parent = casing

					-- Vibrant combo color stroke (Z = baseZ + 1, continuous across vertices)
					local ribbon = Instance.new("Frame")
					ribbon.Name = "ComboRibbon"
					ribbon.AnchorPoint = Vector2.new(0.5, 0.5)
					ribbon.Position = UDim2.fromOffset(mx, my)
					ribbon.Size = UDim2.fromOffset(20, 3)
					ribbon.Rotation = rot
					ribbon.BackgroundColor3 = color
					ribbon.BorderSizePixel = 0
					ribbon.ZIndex = baseZ + 1
					ribbon.Parent = parent
					local rCor = Instance.new("UICorner")
					rCor.CornerRadius = UDim.new(1, 0)
					rCor.Parent = ribbon

					if outList then
						table.insert(outList, casing)
						table.insert(outList, ribbon)
					end
				end
			end
		end

		-- modeOrInspect: false/"select" (single-slot for Auto RJ), true/"inspect" (read-only + overlay),
		--                "leveler" (multi-select integrated with Hive Leveler Selected Slots), "sacrifice" (multi-select for Hive Combos)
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
			elseif modeOrInspect == "leveler" then
				mode = "leveler"
			end
			opts = type(opts) == "table" and opts or {}

			local existingModal = ScreenGui:FindFirstChild("Modal")
			if existingModal then
				existingModal:Destroy()
			end

			local beeSelection = (mode == "select" and configKey) and cfg[configKey] or nil
			local beeModels = ReplicatedStorage:FindFirstChild("BeeModels")
			local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
			local modalW = 228
			local modalH = math.clamp(math.floor(vp.Y * 0.82), 360, 520)

			local modal = Instance.new("Frame")
			modal.Name = "Modal"
			modal.BackgroundColor3 = color_
			modal.BackgroundTransparency = 0.04
			modal.BorderSizePixel = 0
			modal.ClipsDescendants = true
			modal.AnchorPoint = Vector2.new(0.5, 0.5)
			modal.Position = UDim2.new(0.5, 0, 0.5, 0)
			modal.Size = UDim2.fromOffset(modalW, modalH)
			modal.ZIndex = 40
			modal.Parent = ScreenGui

			local mCorner = Instance.new("UICorner")
			mCorner.CornerRadius = UDim.new(0, 7)
			mCorner.Parent = modal

			local mStroke = Instance.new("UIStroke")
			mStroke.Color = Color3.fromRGB(58, 67, 82)
			mStroke.Thickness = 1
			mStroke.Parent = modal

			-- Appearance background image support
			local bgImg = Instance.new("ImageLabel")
			bgImg.Name = "BgImage"
			bgImg.BackgroundTransparency = 1
			bgImg.Size = UDim2.new(1, 0, 1, 0)
			bgImg.ScaleType = Enum.ScaleType.Crop
			bgImg.ImageTransparency = 0.55
			bgImg.Visible = false
			bgImg.ZIndex = 40
			bgImg.Parent = modal

			-- Compact Header bar (32 px, draggable)
			local header = Instance.new("Frame")
			header.Name = "Header"
			header.BackgroundColor3 = color_3
			header.BorderSizePixel = 0
			header.Size = UDim2.new(1, 0, 0, 32)
			header.ZIndex = 41
			header.Parent = modal

			local hCorner = Instance.new("UICorner")
			hCorner.CornerRadius = UDim.new(0, 7)
			hCorner.Parent = header

			local hMask = Instance.new("Frame")
			hMask.BackgroundColor3 = color_3
			hMask.BorderSizePixel = 0
			hMask.Position = UDim2.new(0, 0, 1, -7)
			hMask.Size = UDim2.new(1, 0, 0, 7)
			hMask.ZIndex = 41
			hMask.Parent = header

			local titleLbl = Instance.new("TextLabel")
			titleLbl.BackgroundTransparency = 1
			titleLbl.Font = Enum.Font.GothamBold
			titleLbl.Text = mode == "sacrifice" and "Sacrifice Slots"
				or (mode == "leveler" and "Hive Preview (Leveler Slots)"
				or (mode == "inspect" and (opts.overlay and ("Plan: " .. tostring(opts.overlay.name)) or "Hive Preview") or "Select Slot (RJ)"))
			titleLbl.TextColor3 = Color3.fromRGB(236, 240, 246)
			titleLbl.TextSize = 11
			titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
			titleLbl.TextXAlignment = Enum.TextXAlignment.Left
			titleLbl.Position = UDim2.fromOffset(9, 2)
			titleLbl.Size = UDim2.new(1, -60, 0, 15)
			titleLbl.ZIndex = 42
			titleLbl.Parent = header

			local subLbl = Instance.new("TextLabel")
			subLbl.BackgroundTransparency = 1
			subLbl.Font = Enum.Font.GothamMedium
			subLbl.Text = "Loading..."
			subLbl.TextColor3 = Color3.fromRGB(164, 174, 190)
			subLbl.TextSize = 9
			subLbl.TextTruncate = Enum.TextTruncate.AtEnd
			subLbl.TextXAlignment = Enum.TextXAlignment.Left
			subLbl.Position = UDim2.fromOffset(9, 17)
			subLbl.Size = UDim2.new(1, -60, 0, 12)
			subLbl.ZIndex = 42
			subLbl.Parent = header

			local refreshBtn = Instance.new("TextButton")
			refreshBtn.AutoButtonColor = false
			refreshBtn.BackgroundColor3 = color_4
			refreshBtn.BorderSizePixel = 0
			refreshBtn.Font = Enum.Font.GothamBold
			refreshBtn.Text = "↻"
			refreshBtn.TextColor3 = Color3.fromRGB(228, 234, 242)
			refreshBtn.TextSize = 12
			refreshBtn.Position = UDim2.new(1, -48, 0.5, -10)
			refreshBtn.Size = UDim2.fromOffset(20, 20)
			refreshBtn.ZIndex = 42
			refreshBtn.Parent = header
			local rfCorner = Instance.new("UICorner")
			rfCorner.CornerRadius = UDim.new(0, 4)
			rfCorner.Parent = refreshBtn

			local closeBtn = Instance.new("TextButton")
			closeBtn.AutoButtonColor = false
			closeBtn.BackgroundColor3 = Color3.fromRGB(72, 52, 56)
			closeBtn.BorderSizePixel = 0
			closeBtn.Font = Enum.Font.GothamBold
			closeBtn.Text = "✕"
			closeBtn.TextColor3 = Color3.fromRGB(240, 226, 228)
			closeBtn.TextSize = 10
			closeBtn.Position = UDim2.new(1, -24, 0.5, -10)
			closeBtn.Size = UDim2.fromOffset(20, 20)
			closeBtn.ZIndex = 42
			closeBtn.Parent = header
			local clCorner = Instance.new("UICorner")
			clCorner.CornerRadius = UDim.new(0, 4)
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

			local defaultInfoText = mode == "sacrifice"
				and "Click hexes to toggle Sacrifice (Events locked)"
				or (mode == "leveler" and "Click bees to multi-select for Leveler • Click combo below"
				or (mode == "inspect" and "Hover hex • Click combo to highlight" or "Click 1 bee hex to select slot"))

			local infoBar = Instance.new("TextLabel")
			infoBar.Name = "InfoBar"
			infoBar.BackgroundColor3 = color_2
			infoBar.BackgroundTransparency = 0.1
			infoBar.BorderSizePixel = 0
			infoBar.Font = Enum.Font.GothamMedium
			infoBar.Text = defaultInfoText
			infoBar.TextColor3 = Color3.fromRGB(190, 200, 214)
			infoBar.TextSize = 9
			infoBar.TextTruncate = Enum.TextTruncate.AtEnd
			infoBar.Position = UDim2.fromOffset(0, 32)
			infoBar.Size = UDim2.new(1, 0, 0, 18)
			infoBar.ZIndex = 41
			infoBar.Parent = modal

			local footerH = (mode == "sacrifice" or mode == "leveler") and 30 or 0
			local footerRef = nil
			local chipFrames = {}

			local scroll = Instance.new("ScrollingFrame")
			scroll.Name = "Box"
			scroll.BackgroundTransparency = 1
			scroll.BorderSizePixel = 0
			scroll.Position = UDim2.fromOffset(0, 51)
			scroll.Size = UDim2.new(1, 0, 1, -(53 + footerH))
			scroll.ScrollBarThickness = 4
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

			local function getLevelerTable()
				if not cfg.hiveleveler then
					cfg.hiveleveler = {}
				end
				if type(cfg.hiveleveler.slots) ~= "table" then
					cfg.hiveleveler.slots = {}
				end
				return cfg.hiveleveler.slots
			end

			local function countLevelerSlots()
				local sl = cfg.hiveleveler and cfg.hiveleveler.slots
				local n = 0
				if type(sl) == "table" then
					for _, v in pairs(sl) do
						if v then n += 1 end
					end
				end
				return n
			end

			local renderHive = nil

			if mode == "sacrifice" or mode == "leveler" then
				local footer = Instance.new("Frame")
				footer.Name = "MultiFooter"
				footer.BackgroundColor3 = color_2
				footer.BorderSizePixel = 0
				footer.Position = UDim2.new(0, 0, 1, -footerH)
				footer.Size = UDim2.new(1, 0, 0, footerH)
				footer.ZIndex = 42
				footer.Parent = modal
				footerRef = footer

				local clearBtn = Instance.new("TextButton")
				clearBtn.AutoButtonColor = false
				clearBtn.BackgroundColor3 = Color3.fromRGB(72, 54, 58)
				clearBtn.BorderSizePixel = 0
				clearBtn.Font = Enum.Font.GothamBold
				clearBtn.Text = "Clear"
				clearBtn.TextColor3 = Color3.fromRGB(238, 224, 226)
				clearBtn.TextSize = 10
				clearBtn.Position = UDim2.fromOffset(10, 5)
				clearBtn.Size = UDim2.fromOffset(74, 20)
				clearBtn.ZIndex = 43
				clearBtn.Parent = footer
				local cbc = Instance.new("UICorner")
				cbc.CornerRadius = UDim.new(0, 4)
				cbc.Parent = clearBtn

				local doneBtn = Instance.new("TextButton")
				doneBtn.AutoButtonColor = false
				doneBtn.BackgroundColor3 = Color3.fromRGB(52, 92, 74)
				doneBtn.BorderSizePixel = 0
				doneBtn.Font = Enum.Font.GothamBold
				doneBtn.Text = "Done"
				doneBtn.TextColor3 = Color3.fromRGB(232, 246, 238)
				doneBtn.TextSize = 10
				doneBtn.Position = UDim2.new(1, -84, 0, 5)
				doneBtn.Size = UDim2.fromOffset(74, 20)
				doneBtn.ZIndex = 43
				doneBtn.Parent = footer
				local dbc = Instance.new("UICorner")
				dbc.CornerRadius = UDim.new(0, 4)
				dbc.Parent = doneBtn

				clearBtn.MouseButton1Click:Connect(function()
					if mode == "sacrifice" then
						cfg.hivecombos.sacrificeslots = false
					else
						cfg.hiveleveler.slots = false
						cfg.hiveleveler.slot = false
					end
					saveConfig()
					if opts.onChanged then pcall(opts.onChanged) end
					if mode == "leveler" and state.syncLevelerSlotsUi then pcall(state.syncLevelerSlotsUi) end
					if renderHive then renderHive() end
				end)

				doneBtn.MouseButton1Click:Connect(function()
					saveConfig()
					if opts.onChanged then pcall(opts.onChanged) end
					if mode == "leveler" and state.syncLevelerSlotsUi then pcall(state.syncLevelerSlotsUi) end
					modal:Destroy()
				end)
			end

			-- Live Appearance & Theme sync (automatically unbinds on modal close)
			local function applyModalAppearance(pal)
				if not pal then return end
				modal.BackgroundColor3 = pal.bgCol
				mStroke.Color = pal.strokeCol
				header.BackgroundColor3 = pal.barCol
				hMask.BackgroundColor3 = pal.barCol
				titleLbl.TextColor3 = pal.titleText
				subLbl.TextColor3 = pal.subText
				refreshBtn.BackgroundColor3 = pal.btnCol
				refreshBtn.TextColor3 = pal.titleText
				infoBar.BackgroundColor3 = pal.rowCol
				infoBar.BackgroundTransparency = pal.hasBgImage and 0.35 or 0.08
				if footerRef then
					footerRef.BackgroundColor3 = pal.rowCol
					footerRef.BackgroundTransparency = pal.hasBgImage and 0.28 or 0
				end
				bgImg.Image = pal.bgImage
				bgImg.Visible = pal.hasBgImage
				for _, chip in ipairs(chipFrames) do
					if chip and chip.Parent then
						chip.BackgroundColor3 = pal.rowCol
						chip.BackgroundTransparency = pal.hasBgImage and 0.32 or 0.05
					end
				end
			end

			if uiLook and uiLook.bind then
				uiLook.bind(modal, applyModalAppearance)
			end

			renderHive = function()
				for _, ch in ipairs(scroll:GetChildren()) do
					ch:Destroy()
				end
				table.clear(chipFrames)

				local comboState = readHiveComboState(hive)
				local honeycombCache = gameApi and gameApi.Cache and gameApi:Cache("Honeycomb") or nil
				local sacMap = (cfg.hivecombos and type(cfg.hivecombos.sacrificeslots) == "table") and cfg.hivecombos.sacrificeslots or {}
				local levelerMap = (cfg.hiveleveler and type(cfg.hiveleveler.slots) == "table") and cfg.hiveleveler.slots or {}
				local overlay = opts.overlay

				-- Tight interlocking BSS honeycomb geometry (ZERO gap; even cols 2 & 4 UP by 17px)
				local R = 20
				local colStep = 30
				local rowStep = 34
				local staggerY = 17
				local gridW = 4 * colStep + R * 2 -- 160 px
				local originX = math.floor((modalW - 6 - gridW) * 0.5) + R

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

				local topPad = 14
				local gridH = (maxRow - 1) * rowStep + 34 + staggerY
				local baseBottomY = topPad + gridH

				-- Auto-size modal height cleanly to fit the hive compactly
				local idealH = math.clamp(baseBottomY + 72 + footerH + (#comboState.combos > 0 and math.min(#comboState.combos, 4) * 20 + 18 or 8), 320, math.floor(vp.Y * 0.86))
				modal.Size = UDim2.fromOffset(modalW, idealH)

				local cellVisuals = {}
				local activeHighlightCombo = nil
				local overlayCellSet = {}
				if overlay and type(overlay.cells) == "table" then
					for ock in pairs(overlay.cells) do
						overlayCellSet[ock] = true
					end
				end

				-- Pass 1: Render interlocking hexagonal cells (outer dark line + gold/honey rim + Backplate fill + face + badges)
				for c = 1, 5 do
					for r = 1, maxRow do
						local ck = c .. "," .. r
						local cd = cellData[ck]
						if cd then
							local cell = cd.cell
							local cx = originX + (c - 1) * colStep
							local cy = topPad + staggerY + (maxRow - r) * rowStep - ((c % 2 == 0) and staggerY or 0) + 17

							local comboRec = comboState.cellCombos[ck]
							local isGifted = cd.hasFace and (cell:FindFirstChild("GiftedCell") ~= nil)
							local isSelected = ((beeSelection ~= nil) and (beeSelection[fieldKey] == ck))
								or (mode == "leveler" and levelerMap[ck] == true)
							local isSacrifice = (mode == "sacrifice") and (sacMap[ck] == true)
							local ovCell = overlay and overlay.cells and overlay.cells[ck] or nil

							-- Outer black cell silhouette (exact tile size 20x34)
							local darkParts = addHexRects(scroll, cx, cy, 20, 34, Color3.fromRGB(22, 18, 14), 42)

							if not cd.hasFace then
								local rimParts = addHexRects(scroll, cx, cy, 19, 32, Color3.fromRGB(82, 70, 48), 43)
								local fillParts = addHexRects(scroll, cx, cy, 15, 26, Color3.fromRGB(34, 34, 38), 44)
								local hit = Instance.new("TextButton")
								hit.AutoButtonColor = false
								hit.BackgroundTransparency = 1
								hit.Text = ""
								hit.AnchorPoint = Vector2.new(0.5, 0.5)
								hit.Position = UDim2.fromOffset(cx, cy)
								hit.Size = UDim2.fromOffset(26, 26)
								hit.ZIndex = 46
								hit.Parent = scroll
								hit.MouseEnter:Connect(function()
									infoBar.Text = string.format("[%d,%d] Empty Cell%s", c, r, ovCell and (" • Need: " .. tostring(ovCell.bee)) or "")
								end)
								local dt = {}
								for _, p in ipairs(darkParts) do table.insert(dt, p) end
								for _, p in ipairs(rimParts) do table.insert(dt, p) end
								for _, p in ipairs(fillParts) do table.insert(dt, p) end
								cellVisuals[ck] = { combo = nil, dimTargets = dt, cx = cx, cy = cy }
							else
								local rawType = (cell:FindFirstChild("CellType") and cell.CellType.Value) or "BasicBee"
								local beeBaseName = string.gsub(rawType, "Bee$", "")
								local team = BEE_TEAMS[beeBaseName]
								local isEvent = EVENT_BEES[beeBaseName] == true
								local isMythic = MYTHIC_BEES[beeBaseName] == true
								local backCol = (cell:FindFirstChild("Backplate") and cell.Backplate.Color) or Color3.fromRGB(58, 58, 64)

								-- Only Gifted bees keep the thick gold rim; non-Gifted bees fill cleanly with Backplate.Color (no extra rim!)
								local rimParts = nil
								local fillParts = nil
								if isGifted then
									rimParts = addHexRects(scroll, cx, cy, 19, 32, Color3.fromRGB(248, 202, 24), 43)
									fillParts = addHexRects(scroll, cx, cy, 15, 26, backCol, 44)
								else
									fillParts = addHexRects(scroll, cx, cy, 19, 32, backCol, 44)
								end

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
								btn.Size = UDim2.fromOffset(20, 20)
								btn.Image = faceImg
								if team ~= "Skip" then
									btn.ImageColor3 = TEAM_COLORS[team or "None"]
								end
								btn.ZIndex = 45
								btn.Parent = scroll

								-- Level + Mutation (kept intact!)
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
								lvlLbl.TextSize = 8
								lvlLbl.TextStrokeTransparency = 0.1
								lvlLbl.TextXAlignment = Enum.TextXAlignment.Left
								lvlLbl.TextYAlignment = Enum.TextYAlignment.Bottom
								lvlLbl.AnchorPoint = Vector2.new(0.5, 0.5)
								lvlLbl.Position = UDim2.fromOffset(cx - 5, cy + 7)
								lvlLbl.Size = UDim2.fromOffset(14, 11)
								lvlLbl.ZIndex = 46
								lvlLbl.Parent = scroll

								-- Gifted star at TOP-RIGHT (matching exact BSS hive preview style!)
								if isGifted then
									local starLbl = Instance.new("TextLabel")
									starLbl.BackgroundTransparency = 1
									starLbl.Font = Enum.Font.GothamBold
									starLbl.Text = "★"
									starLbl.TextColor3 = Color3.fromRGB(255, 224, 48)
									starLbl.TextSize = 11
									starLbl.TextStrokeColor3 = Color3.fromRGB(48, 32, 6)
									starLbl.TextStrokeTransparency = 0.1
									starLbl.AnchorPoint = Vector2.new(0.5, 0.5)
									starLbl.Position = UDim2.fromOffset(cx + 10, cy - 8)
									starLbl.Size = UDim2.fromOffset(12, 12)
									starLbl.ZIndex = 50
									starLbl.Parent = scroll
								end

								-- Mutation / Radioactive badge kept on left side (no collision with star!)
								if isRadioactive or hasMutation then
									local mutLbl = Instance.new("TextLabel")
									mutLbl.BackgroundTransparency = 1
									mutLbl.Font = Enum.Font.GothamBold
									mutLbl.Text = isRadioactive and "☢" or "•"
									mutLbl.TextColor3 = Color3.fromRGB(128, 236, 92)
									mutLbl.TextSize = isRadioactive and 9 or 12
									mutLbl.TextStrokeColor3 = Color3.fromRGB(16, 22, 14)
									mutLbl.TextStrokeTransparency = 0.05
									mutLbl.AnchorPoint = Vector2.new(0.5, 0.5)
									mutLbl.Position = UDim2.fromOffset(cx - 10, cy - 6)
									mutLbl.Size = UDim2.fromOffset(12, 12)
									mutLbl.ZIndex = 50
									mutLbl.Parent = scroll
								end

								if isSelected or isSacrifice or ovCell then
									local pill = Instance.new("TextLabel")
									pill.BorderSizePixel = 0
									pill.Font = Enum.Font.GothamBold
									pill.TextSize = 7
									pill.AnchorPoint = Vector2.new(0.5, 0.5)
									pill.Position = UDim2.fromOffset(cx + 4, cy + 8)
									pill.Size = UDim2.fromOffset(ovCell and 26 or 18, 9)
									pill.ZIndex = 51
									if ovCell then
										pill.BackgroundColor3 = ovCell.matched and Color3.fromRGB(48, 102, 70) or Color3.fromRGB(58, 78, 118)
										pill.TextColor3 = Color3.fromRGB(240, 246, 255)
										pill.Text = string.sub(tostring(ovCell.bee or "?"), 1, 4)
									elseif isSacrifice then
										pill.BackgroundColor3 = Color3.fromRGB(156, 98, 32)
										pill.TextColor3 = Color3.fromRGB(255, 244, 224)
										pill.Text = "SAC"
									else
										pill.BackgroundColor3 = Color3.fromRGB(42, 92, 148)
										pill.TextColor3 = Color3.fromRGB(240, 248, 255)
										pill.Text = "SEL"
									end
									pill.Parent = scroll
									local sc = Instance.new("UICorner")
									sc.CornerRadius = UDim.new(0, 2)
									sc.Parent = pill
								end

								local hoverDesc = string.format(
									"[%d,%d] %s%s (L%s)%s%s",
									c, r,
									isGifted and "★" or "",
									beeBaseName,
									tostring(lvlText),
									isSacrifice and " [SAC]" or "",
									comboRec and (" • " .. comboRec.name) or (ovCell and (" • Need:" .. tostring(ovCell.bee)) or "")
								)

								btn.MouseEnter:Connect(function()
									infoBar.Text = hoverDesc
								end)

								btn.MouseButton1Click:Connect(function()
									if mode == "select" and beeSelection and fieldKey then
										beeSelection[fieldKey] = ck
										saveConfig()
										modal:Destroy()
									elseif mode == "leveler" then
										local lt = getLevelerTable()
										if lt[ck] then
											lt[ck] = nil
											if next(lt) == nil then
												cfg.hiveleveler.slots = false
											end
											infoBar.Text = string.format("Removed [%d,%d] (%d Leveler slots)", c, r, countLevelerSlots())
										else
											lt[ck] = true
											cfg.hiveleveler.slot = ck
											infoBar.Text = string.format("Selected [%d,%d] %s (%d Leveler slots)", c, r, beeBaseName, countLevelerSlots())
										end
										saveConfig()
										if opts.onChanged then pcall(opts.onChanged) end
										if state.syncLevelerSlotsUi then pcall(state.syncLevelerSlotsUi) end
										renderHive()
									elseif mode == "sacrifice" then
										if isEvent then
											infoBar.Text = string.format("Blocked [%d,%d]: Event (%s) locked!", c, r, beeBaseName)
											return
										end
										local st = getSacrificeTable()
										if st[ck] then
											st[ck] = nil
											if next(st) == nil then
												cfg.hivecombos.sacrificeslots = false
											end
											infoBar.Text = string.format("Removed [%d,%d] (%d sac)", c, r, countSacrificeSlots())
										else
											st[ck] = true
											local warnStr = (isMythic and " [Mythic!]" or "") .. (isGifted and " [Gifted!]" or "")
											infoBar.Text = string.format("Added [%d,%d] %s%s (%d)", c, r, beeBaseName, warnStr, countSacrificeSlots())
										end
										saveConfig()
										if opts.onChanged then pcall(opts.onChanged) end
										renderHive()
									else
										infoBar.Text = hoverDesc .. ((comboRec and comboRec.buff ~= "") and (" — " .. comboRec.buff) or "")
									end
								end)

								local dt = { btn }
								for _, p in ipairs(darkParts) do table.insert(dt, p) end
								if rimParts then
									for _, p in ipairs(rimParts) do table.insert(dt, p) end
								end
								for _, p in ipairs(fillParts) do table.insert(dt, p) end
								cellVisuals[ck] = { combo = comboRec, dimTargets = dt, cx = cx, cy = cy, c = c, r = r }
							end
						end
					end
				end

				-- Pass 2: Draw TRUE continuous outer-perimeter Hive Combo ribbons (Z = 47..48)
				for ck, vis in pairs(cellVisuals) do
					if vis.combo and vis.c and vis.r then
						drawPerimeterRibbon(scroll, vis.c, vis.r, vis.cx, vis.cy, vis.combo.cellSet, vis.combo.color, 47, vis.dimTargets)
					end
					if mode == "sacrifice" and sacMap[ck] and vis.c and vis.r then
						drawPerimeterRibbon(scroll, vis.c, vis.r, vis.cx, vis.cy, sacMap, Color3.fromRGB(238, 168, 72), 49, nil)
					elseif mode == "leveler" and levelerMap[ck] and vis.c and vis.r then
						drawPerimeterRibbon(scroll, vis.c, vis.r, vis.cx, vis.cy, levelerMap, Color3.fromRGB(108, 178, 246), 49, nil)
					elseif mode == "select" and beeSelection and beeSelection[fieldKey] == ck and vis.c and vis.r then
						drawPerimeterRibbon(scroll, vis.c, vis.r, vis.cx, vis.cy, { [ck] = true }, Color3.fromRGB(108, 178, 246), 49, nil)
					elseif overlayCellSet[ck] and vis.c and vis.r then
						drawPerimeterRibbon(scroll, vis.c, vis.r, vis.cx, vis.cy, overlayCellSet, overlay.color or Color3.fromRGB(92, 174, 230), 49, nil)
					end
				end

				-- Update header summary
				if mode == "sacrifice" then
					local doableTxt = ""
					if state.hiveCombos and state.hiveCombos.countDoable then
						local okD, nDoable = pcall(state.hiveCombos.countDoable)
						if okD and type(nDoable) == "number" then
							doableTxt = " • " .. tostring(nDoable) .. " doable"
						end
					end
					subLbl.Text = string.format(
						"Sac: %d%s • %d/%d (%s)",
						countSacrificeSlots(), doableTxt, comboState.discoveredCount, comboState.totalCombos, comboState.badgeTier
					)
				elseif mode == "leveler" then
					subLbl.Text = string.format(
						"Selected: %d • %d Active • %d/%d",
						countLevelerSlots(), comboState.activeCount, comboState.discoveredCount, comboState.totalCombos
					)
				else
					subLbl.Text = string.format(
						"%d Bees • %d Active • %d/%d (%s)",
						beeCount, comboState.activeCount, comboState.discoveredCount, comboState.totalCombos, comboState.badgeTier
					)
				end

				-- Compact Active Hive Combos legend below hive
				local legendY = baseBottomY + 8
				local pal = uiLook and uiLook.getPalette and uiLook.getPalette() or nil
				if #comboState.combos > 0 then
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
						chip.BackgroundColor3 = pal and pal.rowCol or color_2
						chip.BackgroundTransparency = (pal and pal.hasBgImage) and 0.32 or 0.05
						chip.BorderSizePixel = 0
						chip.Text = ""
						chip.Position = UDim2.fromOffset(8, legendY)
						chip.Size = UDim2.new(1, -18, 0, 18)
						chip.ZIndex = 42
						chip.Parent = scroll
						table.insert(chipFrames, chip)

						local cc = Instance.new("UICorner")
						cc.CornerRadius = UDim.new(0, 4)
						cc.Parent = chip

						local cs = Instance.new("UIStroke")
						cs.Color = cRec.color
						cs.Thickness = 1
						cs.Transparency = 0.25
						cs.Parent = chip

						local swatch = Instance.new("Frame")
						swatch.BackgroundColor3 = cRec.color
						swatch.BorderSizePixel = 0
						swatch.Position = UDim2.fromOffset(5, 4)
						swatch.Size = UDim2.fromOffset(10, 10)
						swatch.ZIndex = 43
						swatch.Parent = chip
						local swc = Instance.new("UICorner")
						swc.CornerRadius = UDim.new(0, 2)
						swc.Parent = swatch

						local cLbl = Instance.new("TextLabel")
						cLbl.BackgroundTransparency = 1
						cLbl.Font = Enum.Font.GothamMedium
						cLbl.Text = string.format("%s (%d)", cRec.name, #cRec.cells)
						cLbl.TextColor3 = Color3.fromRGB(224, 230, 240)
						cLbl.TextSize = 9
						cLbl.TextXAlignment = Enum.TextXAlignment.Left
						cLbl.TextTruncate = Enum.TextTruncate.AtEnd
						cLbl.Position = UDim2.fromOffset(20, 0)
						cLbl.Size = UDim2.new(1, -24, 1, 0)
						cLbl.ZIndex = 43
						cLbl.Parent = chip

						chip.MouseButton1Click:Connect(function()
							applyComboHighlight(cRec)
						end)

						legendY += 20
					end
				end

				scroll.CanvasSize = UDim2.fromOffset(0, legendY + 6)
			end

			refreshBtn.MouseButton1Click:Connect(renderHive)
			renderHive()
		end
	end
