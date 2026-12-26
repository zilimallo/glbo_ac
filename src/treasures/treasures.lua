		local beesmas26 = {
			treasureCooldown = {},
			treasureTries = {},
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
			if inst:IsA("BasePart") then
				return inst.Transparency < 0.9
			end
			local part = inst:FindFirstChildWhichIsA("BasePart", true)
			if part then
				return part.Transparency < 0.9
			end
			return true
		end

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
			local itemName = (iconId and iconMap[iconId]) or (inst and inst.Name) or "Treasure"
			return {
				name = itemName,
				iconId = iconId or "?",
				pos = pos,
			}
		end

		local function addTreasure(child)
			if child and (child:IsA("BasePart") or child:IsA("Model")) then
				tracked.treasures[child] = true
				if beesmas26.refreshUi then
					pcall(beesmas26.refreshUi)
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

		bindTreasures(workspace:FindFirstChild("TreasureCollectibles"))
		connections:Add("treasuresWs", workspace.ChildAdded:Connect(function(child)
			if child.Name == "TreasureCollectibles" then
				bindTreasures(child)
			end
		end))
