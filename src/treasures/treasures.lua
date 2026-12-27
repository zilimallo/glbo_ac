		local beesmas26 = {
			treasureCooldown = {},
			treasureTries = {},
			stickerCooldown = {},
			collectibleSeenAt = {},
			claimedCollectiblesCount = 0,
			eggIconMap = nil,
			anomalyLog = {},
			remoteLog = {},
			savedLogs = {},
			selectedLogIdx = 1,
			captureReason = "",
			lastBambooSnapAt = 0,
			lastBambooTokenSnapAt = 0,
			activeAnomaly = nil,
			activeAnomalies = {},
			currentRunKind = nil,
			claimedBambooEndTime = 0,
			claimedBambooTokenPos = nil,
			checkedRunes = {},
			captureActive = false,
			captureStart = 0,
			captureEnd = 0,
			captureToken = 0,
			captureNoiseCount = {},
		}
		state.beesmas26 = beesmas26

		state.beesmasUnlockMap = {
			["Auto Beesmas Feast"] = { toy = "Beesmas Feast", quest = "PolarBearXmas26", bear = "Polar Bear", lockedMsg = "an empty plate" },
			["Auto Candles"] = { toy = "Honeyday Candles", quest = "RileyXmas26", bear = "Riley Bee", lockedMsg = "the red bees are having trouble lighting the candles" },
			["Auto Gingerbread House"] = { toy = "Gingerbread House", quest = "MotherBearXmas26", bear = "Mother Bear", lockedMsg = "this gingerbread house is far from complete" },
			["Auto Onett's Lid Art"] = { toy = "Onett's Lid Art", quest = "OnettXmas26", bear = "Onett", lockedMsg = "this art is missing something" },
			["Auto Samovar"] = { toy = "Samovar", quest = "DapperBearXmas26", bear = "Dapper Bear", lockedMsg = "this strange thing is looking a little rusty" },
			["Auto Stockings"] = { toy = "Stockings", quest = "BrownBearXmas26", bear = "Brown Bear", lockedMsg = "this mantle looks so barren without stockings on the hooks" },
			["Auto Snow Machine"] = { toy = "Snow Machine", quest = "BuckoXmas26", bear = "Bucko Bee", lockedMsg = "the snow machine is missing some integral parts" },
			["Auto Gummy Beacon"] = { toy = "Gummy Beacon", quest = "GummyBearXmas26", bear = "Gummy Bear", lockedMsg = "this satellite dish isn't working" },
			["Auto Winter Memory Match"] = { toy = "Winter Memory Match", quest = "SpiritBearXmas26", bear = "Winter Memory Match", lockedMsg = "looks like you need a membership of some sort to play winter memory match" },
			["Auto Snowbear"] = { toy = "Snowbear", quest = "PandaBearXmas26", bear = "Panda Bear", lockedMsg = "last year's snowbear is already complete" },
			["Auto Spawn Robo Party"] = { toy = "Robo Party Cake", quest = "RoboBearXmas26", bear = "Robo Bear", lockedMsg = "is this unsightly scaffolding" },
			["Honey Wreath"] = { toy = "Honey Wreath", quest = "BlackBearXmas26", bear = "Black Bear", lockedMsg = "this wreath looks frankly uninspired" },
		}

		state.isBeesmasToyUnlocked = function(key)
			local info = state.beesmasUnlockMap and state.beesmasUnlockMap[key]
			if not info then
				return true, nil
			end
			local toysFolder = workspace:FindFirstChild("Toys")
			local toyObj = toysFolder and toysFolder:FindFirstChild(info.toy)
			if toyObj and gameApi and gameApi.ToysText and secureCall then
				local okText, toyText, toyColor = pcall(secureCall, gameApi.ToysText, localPlayer, toyObj)
				if okText and type(toyText) == "string" and toyText ~= "" then
					local lowerText = string.lower(toyText)
					if toyColor == "Red" and string.find(lowerText, info.lockedMsg, 1, true) then
						return false, info
					end
					return true, info
				end
			end
			local okQuest, done = pcall(function()
				local completed = gameApi:Cache({ "Quests", "Completed" })
				if type(completed) == "table" and info.quest then
					return table.find(completed, info.quest) ~= nil
				end
				return false
			end)
			if okQuest then
				return done == true, info
			end
			return false, info
		end

		function beesmas26.getPos(inst)
			if not inst then
				return nil
			end
			if inst:IsA("BasePart") then
				return inst.Position
			end
			if inst:IsA("Model") then
				local ok, cf = pcall(inst.GetPivot, inst)
				if ok and cf then
					return cf.Position
				end
			end
			local part = inst:FindFirstChildWhichIsA("BasePart", true)
			return part and part.Position or nil
		end

		function beesmas26.isTreasureVisible(inst)
			if not inst or not inst.Parent then
				return false
			end
			-- Claimed permanent hidden tokens in workspace.Collectibles turn Transparency = 0.70 (unclaimed = 0.00)
			if inst:IsA("BasePart") then
				return inst.Transparency < 0.35
			end
			local part = inst:FindFirstChildWhichIsA("BasePart", true)
			if part then
				return part.Transparency < 0.35
			end
			return true
		end

		function beesmas26.isMainMapTreasurePos(pos)
			if not pos then
				return false
			end
			-- Main BSS map only: exclude Hive Hub (Z ~ -9959), Gummy Lair (Y ~ 25289), and Ant Challenge interior (Z > 620)
			return pos.X >= -650 and pos.X <= 680
				and pos.Y >= -15 and pos.Y <= 450
				and pos.Z >= -650 and pos.Z <= 620
		end

		function beesmas26.isTreasureGateOpen(pos)
			if not pos then
				return false
			end
			local bees = (state and state.bees) or 0
			if pos.Z > 380 and pos.X < -310 and bees < 35 then
				return false
			end
			if pos.Y > 180 and pos.Z < -230 and bees < 30 then
				return false
			end
			if pos.Y > 135 and pos.Z < -85 and bees < 25 then
				return false
			end
			if pos.X < -245 and pos.Y > 45 and pos.Z < 230 and bees < 15 then
				return false
			end
			if pos.Z < 55 and pos.Y > 15 and bees < 5 then
				return false
			end
			return true
		end

		local function isTrackedTempToken(pos)
			if not pos or not tokenSys or type(tokenSys.map) ~= "table" then
				return false
			end
			for _, info in pairs(tokenSys.map) do
				local p = info and info.Position
				if p and (p - pos).Magnitude <= 3.0 then
					return true
				end
			end
			return false
		end

		function beesmas26.isStaticHiddenCollectible(inst, assumePersistent)
			if not inst or not inst.Parent or not inst:IsA("BasePart") then
				return false, false
			end
			local pos = inst.Position
			if not beesmas26.isMainMapTreasurePos(pos) then
				return false, false
			end
			local dec = inst:FindFirstChildOfClass("Decal")
			if not dec then
				return false, false
			end
			-- Temporary bee/sprout tokens spawn at ground height inside FlowerZones; permanent hidden tokens sit outside fields or high on ledges/roofs
			local field = getFieldAt and getFieldAt(pos) or nil
			if field and pos.Y <= field.Position.Y + 12 then
				return false, false
			end
			if isTrackedTempToken(pos) then
				return false, false
			end
			-- Claimed permanent hidden tokens stay in workspace.Collectibles at Transparency ~ 0.70
			if inst.Transparency >= 0.60 and inst.Transparency <= 0.85 then
				return false, true
			end
			if inst.Transparency >= 0.35 then
				return false, false
			end
			local seenAt = beesmas26.collectibleSeenAt[inst]
			if not assumePersistent then
				if seenAt == nil then
					beesmas26.collectibleSeenAt[inst] = os.clock()
					return false, false
				end
				-- Wait 18s for dynamically added parts so temporary mob/windy tokens outside fields expire first
				if seenAt > 0 and (os.clock() - seenAt) < 18 then
					return false, false
				end
			elseif seenAt == nil then
				beesmas26.collectibleSeenAt[inst] = 0
			end
			return true, false
		end

		local fallbackTreasureIcons = {
			["6077173317"] = "Gingerbread Bear",
			["1674871631"] = "Ticket",
			["1471882621"] = "Royal Jelly",
			["2319943273"] = "Star Jelly",
			["3080529618"] = "Blue Extract",
			["3080740120"] = "Red Extract",
			["2584584968"] = "Glue",
			["3036899811"] = "Cloud Vial",
			["3012679515"] = "Enzymes",
			["2060626811"] = "Oil",
			["1472135114"] = "Treat",
			["6087969886"] = "Snowflake",
			["13369738621"] = "Nectar Vial",
		}

		function beesmas26.getEggIconMap()
			if beesmas26.eggIconMap then
				return beesmas26.eggIconMap
			end
			local map = {}
			pcall(function()
				local types = nil
				if gameApi and gameApi.EggTypes and secureCall then
					local okE, res = pcall(secureCall, gameApi.EggTypes)
					if okE and type(res) == "table" then
						types = res
					end
				end
				if not types and secureCall then
					local mod = ReplicatedStorage:FindFirstChild("EggTypes")
					local okM, eggTypes = pcall(secureCall, require, mod)
					if okM and type(eggTypes) == "table" and eggTypes.GetTypes then
						local okT, res = pcall(secureCall, eggTypes.GetTypes)
						if okT and type(res) == "table" then
							types = res
						end
					end
				end
				if type(types) == "table" then
					for k, v in pairs(types) do
						if type(v) == "table" and v.Icon then
							local id = string.match(tostring(v.Icon), "%d+")
							if id and not map[id] then
								map[id] = v.Name or k
							end
						end
					end
				end
			end)
			beesmas26.eggIconMap = map
			return map
		end

		function beesmas26.nearestFieldName(pos)
			if not pos then
				return "Unknown"
			end
			local field = getFieldAt(pos)
			if field then
				return field.Name
			end
			local fz = workspace:FindFirstChild("FlowerZones")
			if not fz then
				return "Unknown"
			end
			local bestName, bestDist = "Unknown", math.huge
			for _, zone in ipairs(fz:GetChildren()) do
				if zone:IsA("BasePart") then
					local d = (zone.Position - pos).Magnitude
					if d < bestDist then
						bestDist = d
						bestName = zone.Name
					end
				end
			end
			return bestName
		end

		function beesmas26.describeTreasure(inst)
			local pos = beesmas26.getPos(inst)
			local iconId = nil
			if inst then
				for _, d in ipairs(inst:GetDescendants()) do
					if (d:IsA("Decal") or d:IsA("Texture")) and d.Texture ~= "" then
						iconId = string.match(d.Texture, "%d+")
						if iconId then
							break
						end
					end
				end
			end
			local iconMap = beesmas26.getEggIconMap()
			local itemName = (iconId and (iconMap[iconId] or fallbackTreasureIcons[iconId])) or (inst and inst.Name) or "Treasure"
			return {
				name = itemName,
				iconId = iconId or "?",
				pos = pos,
			}
		end

		function beesmas26.isProtectedHiddenCollectible(inst)
			if not inst or not inst.Parent or not inst:IsA("BasePart") then
				return false
			end
			if beesmas26.collectibleSeenAt[inst] == 0 then
				-- Existed at startup: keep unless it is a ground-level temporary field token
				local field = getFieldAt and getFieldAt(inst.Position) or nil
				if not field or inst.Position.Y > field.Position.Y + 12 then
					return true
				end
			end
			local isHidden, isClaimed = beesmas26.isStaticHiddenCollectible(inst, true)
			return isHidden or isClaimed
		end

		function beesmas26.scanAllTreasures(assumeInitial)
			local stats = { totalCol = 0, unclaimed = 0, claimed = 0, inField = 0, oob = 0, temp = 0 }
			-- Clean stale or newly claimed entries
			for inst in pairs(tracked.treasures) do
				if not inst or not inst.Parent or not beesmas26.isTreasureVisible(inst) then
					tracked.treasures[inst] = nil
				end
			end
			local tf = workspace:FindFirstChild("TreasureCollectibles")
			if tf then
				for _, child in ipairs(tf:GetChildren()) do
					if (child:IsA("BasePart") or child:IsA("Model")) and beesmas26.isTreasureVisible(child) then
						local p = beesmas26.getPos(child)
						if beesmas26.isMainMapTreasurePos(p) then
							tracked.treasures[child] = true
						end
					end
				end
			end
			local cf = workspace:FindFirstChild("Collectibles")
			if cf then
				for _, child in ipairs(cf:GetChildren()) do
					stats.totalCol += 1
					if child:IsA("BasePart") then
						local pos = child.Position
						if not beesmas26.isMainMapTreasurePos(pos) then
							stats.oob += 1
						else
							local field = getFieldAt and getFieldAt(pos) or nil
							if field and pos.Y <= field.Position.Y + 12 then
								stats.inField += 1
							elseif isTrackedTempToken(pos) then
								stats.temp += 1
							elseif child.Transparency >= 0.60 and child.Transparency <= 0.85 then
								stats.claimed += 1
							elseif child.Transparency < 0.35 and child:FindFirstChildOfClass("Decal") then
								local seenAt = beesmas26.collectibleSeenAt[child]
								if assumeInitial or seenAt == 0 or (seenAt and (os.clock() - seenAt) >= 18) then
									if seenAt == nil then
										beesmas26.collectibleSeenAt[child] = 0
									end
									tracked.treasures[child] = true
									stats.unclaimed += 1
								else
									if seenAt == nil then
										beesmas26.collectibleSeenAt[child] = os.clock()
									end
									stats.temp += 1
								end
							end
						end
					end
				end
			end
			beesmas26.claimedCollectiblesCount = stats.claimed
			beesmas26.lastTreasureScanStats = stats
			return stats
		end

		local function addTreasure(child)
			if child and (child:IsA("BasePart") or child:IsA("Model")) then
				local p = beesmas26.getPos(child)
				if beesmas26.isTreasureVisible(child) and beesmas26.isMainMapTreasurePos(p) then
					tracked.treasures[child] = true
					if beesmas26.refreshUi then
						pcall(beesmas26.refreshUi)
					end
				end
			end
		end

		local function bindTreasures(folder)
			if not folder or connections:Get("treasures") then
				return
			end
			connections:Add("treasures", folder.ChildAdded:Connect(addTreasure))
			connections:Add("treasures2", folder.ChildRemoved:Connect(function(child)
				tracked.treasures[child] = nil
				beesmas26.treasureCooldown[child] = nil
				beesmas26.treasureTries[child] = nil
				if beesmas26.refreshUi then
					pcall(beesmas26.refreshUi)
				end
			end))
			for _, child in ipairs(folder:GetChildren()) do
				addTreasure(child)
			end
		end

		local function bindCollectibleTreasures(folder)
			if not folder or connections:Get("colTreasures") then
				return
			end
			connections:Add("colTreasures", folder.ChildAdded:Connect(function(child)
				if child:IsA("BasePart") then
					beesmas26.collectibleSeenAt[child] = os.clock()
				end
			end))
			connections:Add("colTreasures2", folder.ChildRemoved:Connect(function(child)
				tracked.treasures[child] = nil
				beesmas26.collectibleSeenAt[child] = nil
				beesmas26.treasureCooldown[child] = nil
				beesmas26.treasureTries[child] = nil
			end))
			-- Everything already present in workspace.Collectibles at startup is tagged seenAt=0 (persistent)
			for _, child in ipairs(folder:GetChildren()) do
				if child:IsA("BasePart") then
					beesmas26.collectibleSeenAt[child] = 0
				end
			end
			beesmas26.scanAllTreasures(true)
		end

		bindTreasures(workspace:FindFirstChild("TreasureCollectibles"))
		bindCollectibleTreasures(workspace:FindFirstChild("Collectibles"))
		connections:Add("treasuresWs", workspace.ChildAdded:Connect(function(child)
			if child.Name == "TreasureCollectibles" then
				bindTreasures(child)
			elseif child.Name == "Collectibles" then
				bindCollectibleTreasures(child)
			end
		end))
