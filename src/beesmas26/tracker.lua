	do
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

		function beesmas26.describeRune(inst)
			local pos = beesmas26.getPos(inst)
			local fieldName = beesmas26.nearestFieldName(pos)
			local timerText = ""
			local timers = workspace:FindFirstChild("PlayerRuneTimers")
			local timerObj = timers and inst and timers:FindFirstChild(inst.Name)
			if timerObj then
				for _, d in ipairs(timerObj:GetDescendants()) do
					if d:IsA("TextLabel") and d.Text ~= "" then
						timerText = d.Text
						break
					end
				end
			end
			return {
				name = inst and inst.Name or "Rune",
				field = fieldName,
				pos = pos,
				timer = timerText,
				shape = inst and inst:GetAttribute("Shape") or nil,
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

		local function addRune(child, announce)
			if not child then
				return
			end
			local info = beesmas26.describeRune(child)
			tracked.runes[child] = info
			if announce then
				logger.log(string.format("Rune appeared: %s (%s)", tostring(info.name), tostring(info.field)))
				if logger.anomalyEvent then
					logger.anomalyEvent(string.format("RUNE_SPAWN %s field=%s", tostring(info.name), tostring(info.field)))
				end
			end
			if beesmas26.refreshUi then
				pcall(beesmas26.refreshUi)
			end
		end

		local function bindRunes(folder)
			if not folder or connections:Get("runes") then
				return
			end
			connections:Add("runes", folder.ChildAdded:Connect(function(child)
				task.defer(function()
					if child and child.Parent then
						addRune(child, true)
					end
				end)
			end))
			connections:Add("runes2", folder.ChildRemoved:Connect(function(child)
				tracked.runes[child] = nil
				if beesmas26.refreshUi then
					pcall(beesmas26.refreshUi)
				end
			end))
			for _, child in ipairs(folder:GetChildren()) do
				addRune(child, false)
			end
		end

		bindTreasures(workspace:FindFirstChild("TreasureCollectibles"))
		bindRunes(workspace:FindFirstChild("PlayerRunes"))

		connections:Add("beesmas26Ws", workspace.ChildAdded:Connect(function(child)
			if child.Name == "TreasureCollectibles" then
				bindTreasures(child)
			elseif child.Name == "PlayerRunes" then
				bindRunes(child)
			end
		end))

		local function bindAnomalyAlerts()
			if connections:Get("anomalyAlerts") then
				return
			end
			local screenGui = localPlayer.PlayerGui:FindFirstChild("ScreenGui")
			local alerts = screenGui and screenGui:FindFirstChild("Alerts")
			if not alerts then
				return
			end
			connections:Add("anomalyAlerts", alerts.ChildAdded:Connect(function(child)
				task.defer(function()
					RunService.Heartbeat:Wait()
					if not child or not child.Parent or not (child:IsA("TextLabel") or child:IsA("TextButton")) then
						return
					end
					local text = tostring(child.Text or "")
					if string.find(text, "has triggered an Anomaly in the ", 1, true) then
						local who, fieldName = string.match(text, "^(.-)%s+has triggered an Anomaly in the%s+(.-)%.+$")
						if not fieldName then
							fieldName = string.match(text, "has triggered an Anomaly in the%s+(.+)") or "Unknown"
							fieldName = string.gsub(fieldName, "%.+$", "")
						end
						state.lastAnomaly = {
							text = text,
							player = who or "?",
							field = fieldName,
							time = os.time(),
						}
						logger.log("Anomaly triggered: " .. text)
						if logger.anomalyEvent then
							logger.anomalyEvent(text)
						end
						local lowerField = string.lower(tostring(fieldName))
						local kind = string.find(lowerField, "rose", 1, true) and "Bramble" or (string.find(lowerField, "sunflower", 1, true) and "Sunflower" or (string.find(lowerField, "bamboo", 1, true) and "Bamboo" or nil))
						if kind and beesmas26.noteAnomaly then
							local normField = kind == "Bramble" and "Rose Field" or (kind == "Sunflower" and "Sunflower Field" or "Bamboo Field")
							beesmas26.noteAnomaly(kind, normField, "active")
						end
						beesmas26.startAnomalyCapture("Alert: " .. tostring(fieldName), 60, false)
						if kind == "Bamboo" and beesmas26.takeWorldSnapshot then
							task.delay(6, function()
								pcall(beesmas26.takeWorldSnapshot, "Auto: Bamboo Alert +6s", false)
							end)
						end
						if beesmas26.refreshUi then
							pcall(beesmas26.refreshUi)
						end
					end
				end)
			end))
		end

		local function serVal(v, depth)
			if depth <= 0 then
				return type(v)
			end
			local tv = typeof(v)
			if tv == "Vector3" then
				return string.format("V3(%.1f,%.1f,%.1f)", v.X, v.Y, v.Z)
			elseif tv == "CFrame" then
				local p = v.Position
				return string.format("CF(%.1f,%.1f,%.1f)", p.X, p.Y, p.Z)
			elseif tv == "Instance" then
				return v:GetFullName() .. "[" .. v.ClassName .. "]"
			elseif type(v) == "table" then
				local parts, n = {}, 0
				for k, val in pairs(v) do
					n += 1
					if n > 12 then
						table.insert(parts, "...")
						break
					end
					table.insert(parts, tostring(k) .. "=" .. serVal(val, depth - 1))
				end
				return "{" .. table.concat(parts, ", ") .. "}"
			end
			return tostring(v)
		end

		local function fmtInstPos(inst)
			if inst:IsA("BasePart") then
				local p = inst.Position
				return string.format("%.1f,%.1f,%.1f (sz=%.1f,%.1f,%.1f)", p.X, p.Y, p.Z, inst.Size.X, inst.Size.Y, inst.Size.Z)
			elseif inst:IsA("Model") then
				local ok, cf = pcall(inst.GetPivot, inst)
				if ok and cf then
					local p = cf.Position
					return string.format("%.1f,%.1f,%.1f", p.X, p.Y, p.Z)
				end
			end
			return "?"
		end

		local function pushAnomalyLine(msg)
			local stamp = beesmas26.captureActive and string.format("[+%.1fs]", os.clock() - beesmas26.captureStart) or os.date("[%H:%M:%S]")
			table.insert(beesmas26.anomalyLog, stamp .. " " .. tostring(msg))
			if #beesmas26.anomalyLog > 250 then
				table.remove(beesmas26.anomalyLog, 1)
			end
			if beesmas26.refreshUi then
				pcall(beesmas26.refreshUi)
			end
		end

		local function pushRemoteLine(msg)
			local stamp = beesmas26.captureActive and string.format("[+%.1fs]", os.clock() - beesmas26.captureStart) or os.date("[%H:%M:%S]")
			table.insert(beesmas26.remoteLog, stamp .. " " .. tostring(msg))
			if #beesmas26.remoteLog > 200 then
				table.remove(beesmas26.remoteLog, 1)
			end
			if beesmas26.refreshUi then
				pcall(beesmas26.refreshUi)
			end
		end

		local ignoredNames = {
			C = true,
			["Smoke Puff"] = true,
			Snowflakes = true,
			DustBunnyInstance = true,
			OilGlob = true,
			HoneyGlob = true,
			Orb = true,
			PopStars = true,
			WTs = true,
			Thorn = true,
			WarningDisk = true,
			Giftbox = true,
			Spotlight = true,
			ShadowDisc = true,
			Crosshair = true,
			BalloonBody = true,
			Gumdrop = true,
			TornadoInstance = true,
			Gust = true,
			Claw = true,
		}

		function beesmas26.isAnomalyEnabled(kind)
			local bees = state.bees or 0
			if kind == "Bramble" then
				return cfg.toys.autobramble == true and bees >= 15
			elseif kind == "Sunflower" then
				return cfg.toys.autosunflower == true
			elseif kind == "Bamboo" then
				return cfg.toys.autobamboo == true and bees >= 5
			else
				return cfg.toys.autojoinanomaly == true
			end
		end

		function beesmas26.noteAnomaly(kind, fieldName, phase, extra)
			if not kind or kind == "" then
				return
			end
			local nowC = os.clock()
			local act = type(extra) == "table" and extra.Action or nil
			local cur = beesmas26.activeAnomalies[kind]
			if kind == "Bamboo" and act == "Start" then
				beesmas26.claimedBambooEndTime = 0
				beesmas26.claimedBambooTokenPos = nil
				cur = nil
			elseif kind == "Bamboo" and beesmas26.claimedBambooEndTime and nowC < beesmas26.claimedBambooEndTime and act ~= "End" then
				if not cur then
					return
				end
			end
			if not cur then
				cur = {
					kind = kind,
					field = fieldName,
					phase = phase or "active",
					started = nowC,
					lastEvent = nowC,
					endAt = nowC + 195,
					popAt = nil,
					lootUntil = nil,
					dangerPos = {},
					goodBeam = kind == "Sunflower" and 1 or nil,
					level = kind == "Sunflower" and 1 or nil,
					beamCount = kind == "Sunflower" and 5 or nil,
					lastBurn = 0,
					status = kind == "Bamboo" and "Locked" or nil,
					tokenUp = false,
					onShoots = false,
					tokenPos = nil,
					centre = nil,
					spring = nil,
					shootName = nil,
					claimed = false,
					sawWorldFolder = false,
					worldGoneAt = nil,
				}
				beesmas26.activeAnomalies[kind] = cur
			else
				cur.lastEvent = nowC
				if fieldName and fieldName ~= "" then
					cur.field = fieldName
				end
			end
			if kind == "Sunflower" and type(extra) == "table" then
				if act == "Start" then
					cur.goodBeam = 1
					cur.level = 1
					cur.beamCount = tonumber(extra.Beams) or cur.beamCount or 5
					cur.groundY = tonumber(extra.GroundY) or 3.5
					local rem = tonumber(extra.TimeLeft) or tonumber(extra.Duration) or 180
					cur.endAt = nowC + rem + 12
					cur.phase = "active"
					cur.lootUntil = nil
					cur.worldGoneAt = nil
				elseif act == "Level" then
					if tonumber(extra.Good) then
						cur.goodBeam = tonumber(extra.Good)
					end
					if tonumber(extra.Level) then
						cur.level = tonumber(extra.Level)
					end
				elseif act == "Burn" then
					cur.lastBurn = nowC
				elseif act == "Shots" then
					cur.lastShots = nowC
					if not cur.goodBeam and tonumber(extra.Beam) then
						cur.goodBeam = tonumber(extra.Beam)
					end
				end
			elseif kind == "Bamboo" and type(extra) == "table" then
				if act == "Start" then
					cur.status = type(extra.Status) == "string" and extra.Status or "Locked"
					cur.tokenUp = extra.TokenUp == true
					cur.onShoots = false
					if typeof(extra.TokenPos) == "Vector3" then
						cur.tokenPos = extra.TokenPos
					end
					if typeof(extra.Centre) == "Vector3" then
						cur.centre = extra.Centre
					end
					if type(extra.Spring) == "table" then
						cur.spring = extra.Spring
					end
					if type(extra.ShootName) == "string" then
						cur.shootName = extra.ShootName
					end
					local rem = tonumber(extra.Duration) or 180
					cur.endAt = nowC + rem + 12
					cur.phase = "active"
					cur.lootUntil = nil
					cur.claimed = false
					cur.worldGoneAt = nil
				elseif act == "State" then
					if type(extra.Status) == "string" then
						cur.status = extra.Status
					end
					if extra.TokenUp ~= nil then
						cur.tokenUp = extra.TokenUp == true
					end
					if extra.OnShoots ~= nil then
						cur.onShoots = extra.OnShoots == true
					end
					if cur.status == "Claimed" and not cur.claimed then
						cur.claimed = true
						local remSec = math.clamp((cur.endAt or (nowC + 180)) - nowC, 20, 200)
						beesmas26.claimedBambooEndTime = nowC + remSec
						beesmas26.claimedBambooTokenPos = cur.tokenPos
						cur.phase = "loot"
						cur.lootUntil = math.max(cur.lootUntil or 0, nowC + 10)
						cur.endAt = math.max(cur.endAt or 0, cur.lootUntil + 5)
					end
				elseif act == "End" then
					beesmas26.claimedBambooEndTime = 0
					beesmas26.claimedBambooTokenPos = nil
				end
			end
			if phase == "endshow" then
				local untilPop = (type(extra) == "table" and tonumber(extra.UntilPop)) or 3.25
				cur.phase = "endshow"
				cur.popAt = nowC + untilPop
				cur.lootUntil = cur.popAt + 26
				cur.endAt = math.max(cur.endAt or 0, cur.lootUntil + 5)
			elseif phase == "loot" then
				local lootDur = kind == "Bramble" and 26 or (kind == "Sunflower" and 24 or (kind == "Bamboo" and 12 or 20))
				cur.phase = "loot"
				cur.lootUntil = math.max(cur.lootUntil or 0, nowC + lootDur)
				cur.endAt = math.max(cur.endAt or 0, cur.lootUntil + 5)
			elseif phase == "active" and cur.phase ~= "endshow" and cur.phase ~= "loot" then
				cur.phase = "active"
			end
			if type(extra) == "table" and typeof(extra.At) == "Vector3" then
				cur.dangerPos[extra.At] = nowC + 2.2
			end
			beesmas26.activeAnomaly = cur
			if beesmas26.refreshUi then
				pcall(beesmas26.refreshUi)
			end
		end

		function beesmas26.getActiveAnomaly(onlyEnabled)
			local nowC = os.clock()
			local hap = workspace:FindFirstChild("Happenings")
			local particles = workspace:FindFirstChild("Particles")

			local sfHap = hap and hap:FindFirstChild("SunflowerBeamsAnomaly")
			local sfLoc = particles and particles:FindFirstChild("SunflowerBeamsAnomalyLocal")
			local hasSfWorld = (sfHap ~= nil and #sfHap:GetChildren() > 0) or (sfLoc ~= nil and #sfLoc:GetChildren() > 0)
			if hasSfWorld and not beesmas26.activeAnomalies.Sunflower then
				beesmas26.noteAnomaly("Sunflower", "Sunflower Field", "active")
				local sf = beesmas26.activeAnomalies.Sunflower
				if sf then
					local attrGood = sfHap and tonumber(sfHap:GetAttribute("Good")) or nil
					local attrLvl = sfHap and tonumber(sfHap:GetAttribute("Level")) or nil
					sf.goodBeam = attrGood
					sf.level = attrLvl or sf.level
					sf.sawWorldFolder = true
				end
			end

			local bmHap = hap and hap:FindFirstChild("BambooMinigame")
			local bmTok = particles and particles:FindFirstChild("BambooMinigameToken")
			local hasBmWorld = (bmHap ~= nil and #bmHap:GetChildren() > 0) or (bmTok ~= nil)
			if not hasBmWorld and beesmas26.claimedBambooEndTime and beesmas26.claimedBambooEndTime > 0 then
				beesmas26.claimedBambooEndTime = 0
				beesmas26.claimedBambooTokenPos = nil
			end
			if hasBmWorld and not beesmas26.activeAnomalies.Bamboo then
				if not (beesmas26.claimedBambooEndTime and nowC < beesmas26.claimedBambooEndTime) then
					beesmas26.noteAnomaly("Bamboo", "Bamboo Field", "active")
					local bm = beesmas26.activeAnomalies.Bamboo
					if bm then
						bm.sawWorldFolder = true
						bm.tokenUp = bmTok ~= nil
						if bmTok and bmTok:IsA("BasePart") then
							bm.tokenPos = bmTok.Position
						end
						local bmLock = particles and particles:FindFirstChild("BambooMinigameLock")
						bm.status = (bmTok and not bmLock) and "Unlocked" or "Locked"
					end
				end
			end

			local removedAny = false
			for kind, cur in pairs(beesmas26.activeAnomalies) do
				if cur.phase == "endshow" and cur.popAt and nowC >= cur.popAt then
					cur.phase = "loot"
				end
				if cur.phase == "loot" then
					if cur.lootUntil and nowC >= cur.lootUntil then
						beesmas26.activeAnomalies[kind] = nil
						removedAny = true
					end
				else
					if kind == "Sunflower" then
						if hasSfWorld then
							cur.sawWorldFolder = true
							cur.worldGoneAt = nil
							cur.lastEvent = nowC
							if sfHap then
								local attrGood = tonumber(sfHap:GetAttribute("Good"))
								local attrLvl = tonumber(sfHap:GetAttribute("Level"))
								if attrGood then
									cur.goodBeam = attrGood
								end
								if attrLvl then
									cur.level = attrLvl
								end
							end
						elseif cur.sawWorldFolder then
							if not cur.worldGoneAt then
								cur.worldGoneAt = nowC
							elseif nowC - cur.worldGoneAt >= 2.5 then
								cur.phase = "loot"
								cur.lootUntil = math.max(cur.lootUntil or 0, nowC + 24)
								cur.endAt = math.max(cur.endAt or 0, cur.lootUntil + 5)
							end
						end
					elseif kind == "Bamboo" then
						if hasBmWorld then
							cur.sawWorldFolder = true
							cur.worldGoneAt = nil
							cur.lastEvent = nowC
							if bmTok and bmTok:IsA("BasePart") then
								cur.tokenPos = bmTok.Position
								cur.tokenUp = true
							end
						elseif cur.sawWorldFolder then
							if not cur.worldGoneAt then
								cur.worldGoneAt = nowC
							elseif nowC - cur.worldGoneAt >= 2.5 then
								cur.phase = "loot"
								cur.lootUntil = math.max(cur.lootUntil or 0, nowC + 12)
								cur.endAt = math.max(cur.endAt or 0, cur.lootUntil + 5)
							end
						end
					end
					local idleMax = (kind == "Bamboo" and not cur.sawWorldFolder) and 75 or 45
					if cur.phase ~= "loot" and ((cur.endAt and nowC >= cur.endAt) or (cur.lastEvent and nowC - cur.lastEvent > idleMax)) then
						beesmas26.activeAnomalies[kind] = nil
						removedAny = true
					end
				end
			end

			local prioRank = { Sunflower = 3, Bramble = 2, Bamboo = 1 }
			local bestEnabled, bestEnabledScore = nil, -1
			local bestAny, bestAnyScore = nil, -1
			for kind, cur in pairs(beesmas26.activeAnomalies) do
				local score = (prioRank[kind] or 0) * 10
				if cur.phase == "endshow" or cur.phase == "loot" then
					score += 100
				end
				if beesmas26.currentRunKind == kind then
					score += 50
				end
				if beesmas26.isAnomalyEnabled(kind) and score > bestEnabledScore then
					bestEnabledScore = score
					bestEnabled = cur
				end
				if score > bestAnyScore then
					bestAnyScore = score
					bestAny = cur
				end
			end

			local chosen = onlyEnabled and bestEnabled or (bestEnabled or bestAny)
			beesmas26.activeAnomaly = chosen
			if removedAny and beesmas26.refreshUi then
				pcall(beesmas26.refreshUi)
			end
			return chosen
		end

		function beesmas26.buildLiveWorldSnapshot()
			local out = {}
			local function add(s)
				if #out < 180 then
					table.insert(out, tostring(s))
				end
			end
			local function fmtP(p)
				return string.format("%.1f,%.1f,%.1f", p.X, p.Y, p.Z)
			end
			local fz = workspace:FindFirstChild("FlowerZones")
			local bf = fz and fz:FindFirstChild("Bamboo Field")
			local bfPos = bf and bf.Position or Vector3.new(130, 20, -25)
			local bfSz = bf and bf.Size or Vector3.new(110, 4, 80)
			add("BambooField: pos=" .. fmtP(bfPos) .. " sz=" .. fmtP(bfSz))

			local function inBamboo(p)
				return math.abs(p.X - bfPos.X) <= bfSz.X / 2 + 18 and math.abs(p.Z - bfPos.Z) <= bfSz.Z / 2 + 18
			end

			local function dumpInst(tag, inst)
				local pos, sz = "?", ""
				if inst:IsA("BasePart") then
					pos = fmtP(inst.Position)
					sz = " sz=" .. fmtP(inst.Size)
				elseif inst:IsA("Model") then
					local okBb, cf, s = pcall(inst.GetBoundingBox, inst)
					if okBb and cf then
						pos = fmtP(cf.Position)
						sz = " bb=" .. fmtP(s)
					end
				end
				local attrs = {}
				for k, v in pairs(inst:GetAttributes()) do
					table.insert(attrs, tostring(k) .. "=" .. tostring(v))
				end
				local kids = {}
				for _, c in ipairs(inst:GetChildren()) do
					if #kids < 10 then
						local extra = ""
						if c:IsA("BasePart") then
							extra = "@" .. fmtP(c.Position) .. ",sz=" .. fmtP(c.Size)
						elseif c:IsA("ValueBase") then
							extra = "=" .. tostring(c.Value)
						end
						table.insert(kids, c.Name .. "[" .. c.ClassName .. "]" .. extra)
					end
				end
				local txtParts = {}
				for _, d in ipairs(inst:GetDescendants()) do
					if d:IsA("TextLabel") and d.Text ~= "" and #txtParts < 3 then
						table.insert(txtParts, d.Text)
					end
				end
				local txtStr = #txtParts > 0 and (" txt={" .. table.concat(txtParts, " | ") .. "}") or ""
				add(string.format("%s.%s[%s] pos=%s%s attrs={%s}%s kids=%s", tag, inst.Name, inst.ClassName, pos, sz, table.concat(attrs, ","), txtStr, table.concat(kids, "; ")))
			end

			local roots = {
				{ "Happenings", workspace:FindFirstChild("Happenings"), true },
				{ "Sprouts", workspace:FindFirstChild("Sprouts"), true },
				{ "WS", workspace, false },
				{ "Particles", workspace:FindFirstChild("Particles"), false },
			}
			for _, rInfo in ipairs(roots) do
				local tag, folder, dumpAll = rInfo[1], rInfo[2], rInfo[3]
				if folder then
					local subCount = 0
					for _, c in ipairs(folder:GetChildren()) do
						local ln = string.lower(c.Name)
						local matchKw = string.find(ln, "bamboo", 1, true)
							or string.find(ln, "shoot", 1, true)
							or string.find(ln, "stalk", 1, true)
							or string.find(ln, "minigame", 1, true)
							or string.find(ln, "anom", 1, true)
							or string.find(ln, "sunflower", 1, true)
							or string.find(ln, "bramble", 1, true)
						local inBfTall = false
						if tag == "WS" and not matchKw and not Players:GetPlayerFromCharacter(c) and (c:IsA("Model") or c:IsA("BasePart")) then
							if c.Name ~= "Map" and c.Name ~= "Terrain" and c.Name ~= "Baseplate" and c.Name ~= "FlowerZones" and c.Name ~= "Flowers" then
								local p = beesmas26.getPos(c)
								if p and inBamboo(p) and (p.Y - bfPos.Y) > 4 then
									inBfTall = true
								end
							end
						end
						if dumpAll or matchKw or inBfTall then
							subCount += 1
							if subCount <= 20 then
								dumpInst(tag, c)
								if c:IsA("Folder") then
									local n = 0
									for _, sub in ipairs(c:GetChildren()) do
										n += 1
										if n <= 22 then
											dumpInst(tag .. "." .. c.Name, sub)
										end
									end
								end
							end
						end
					end
				end
			end

			local col = workspace:FindFirstChild("Collectibles")
			if col then
				local elevated = 0
				for _, c in ipairs(col:GetChildren()) do
					if c:IsA("BasePart") and inBamboo(c.Position) and (c.Position.Y - bfPos.Y) > 5 then
						elevated += 1
						if elevated <= 20 then
							local dec = c:FindFirstChild("FrontDecal")
							local tex = dec and dec:IsA("Decal") and dec.Texture or "?"
							add(string.format("HIGH_TOKEN %s pos=%s dy=+%.1f tr=%.2f tex=%s", c.Name, fmtP(c.Position), c.Position.Y - bfPos.Y, c.Transparency, tex))
						end
					end
				end
				add("HighTokensInBamboo=" .. elevated)
			end

			local rsCount = 0
			for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
				local ln = string.lower(d.Name)
				if string.find(ln, "bamboo", 1, true) or string.find(ln, "shoot", 1, true) then
					rsCount += 1
					if rsCount <= 20 then
						add("RS " .. d:GetFullName() .. "[" .. d.ClassName .. "]")
					end
				end
			end

			return out
		end

		function beesmas26.archiveLog(title, text, lineCount)
			local rec = {
				time = os.date("%H:%M:%S"),
				title = tostring(title or "Anomaly Log"),
				lines = tonumber(lineCount) or 0,
				text = tostring(text or ""),
			}
			table.insert(beesmas26.savedLogs, 1, rec)
			if #beesmas26.savedLogs > 15 then
				table.remove(beesmas26.savedLogs)
			end
			beesmas26.selectedLogIdx = 1
			if beesmas26.refreshUi then
				pcall(beesmas26.refreshUi)
			end
			return rec
		end

		function beesmas26.takeWorldSnapshot(reason, copyToClipboard)
			local tag = tostring(reason or "Bamboo Snapshot")
			local out = { string.format("=== LIVE WORLD SNAPSHOT (%s @ %s) ===", tag, os.date("%H:%M:%S")) }
			local anom = state.lastAnomaly
			if type(anom) == "table" and anom.field then
				table.insert(out, string.format("LastAnomaly: %s | player=%s | text=%s", tostring(anom.field), tostring(anom.player), tostring(anom.text)))
			end
			local runesFolder = workspace:FindFirstChild("PlayerRunes")
			if runesFolder and #runesFolder:GetChildren() > 0 then
				for _, r in ipairs(runesFolder:GetChildren()) do
					local info = beesmas26.describeRune(r)
					local coord = info.pos and string.format("%.1f,%.1f,%.1f", info.pos.X, info.pos.Y, info.pos.Z) or "?"
					table.insert(out, string.format("LiveRune: %s @ %s | timer=%s | pos=%s | Shape=%s", tostring(info.name), tostring(info.field), tostring(info.timer), coord, tostring(info.shape)))
				end
			end
			local snapLines = beesmas26.buildLiveWorldSnapshot()
			table.insert(out, "--- WORLD SNAPSHOT (" .. #snapLines .. ") ---")
			for _, line in ipairs(snapLines) do
				table.insert(out, line)
			end
			local rCount = #beesmas26.remoteLog
			if rCount > 0 then
				local startIdx = math.max(1, rCount - 29)
				table.insert(out, "--- RECENT REMOTE EVENTS (" .. (rCount - startIdx + 1) .. ") ---")
				for i = startIdx, rCount do
					table.insert(out, beesmas26.remoteLog[i])
				end
			end
			local text = table.concat(out, "\n")
			beesmas26.archiveLog(tag, text, #out)
			pushAnomalyLine(string.format("SNAPSHOT %s (%d lines)", tag, #out))
			if copyToClipboard then
				local copyFn = setclipboard or toclipboard
				if copyFn then
					pcall(copyFn, text)
					if ui and ui.Notify then
						ui.Notify("Bamboo Snapshot", string.format("Captured & copied %d lines (%s)!", #out, tag))
					end
				else
					print(text)
					if ui and ui.Notify then
						ui.Notify("Bamboo Snapshot", string.format("Captured %d lines (printed to console).", #out))
					end
				end
			end
			return text, #out
		end

		function beesmas26.stopAnomalyCapture(notifyDone)
			beesmas26.captureActive = false
			for _, key in ipairs({ "anomalyCapWS", "anomalyCapParticles", "anomalyCapHappenings", "anomalyCapBamboo", "anomalyCapPoppable", "anomalyCapBrickBlooms", "anomalyCapRunes", "anomalyCapGui" }) do
				connections:Cancel(key)
			end
			for _, c in ipairs(workspace:GetChildren()) do
				local ln = string.lower(c.Name)
				if string.find(ln, "sun", 1, true) or string.find(ln, "beam", 1, true) or string.find(ln, "ray", 1, true) or string.find(ln, "anom", 1, true) or string.find(ln, "bamboo", 1, true) or string.find(ln, "bramble", 1, true) or string.find(ln, "shoot", 1, true) then
					pushAnomalyLine("SNAP WS." .. c.Name .. "[" .. c.ClassName .. "] pos=" .. fmtInstPos(c))
				end
			end
			pushAnomalyLine("=== CAPTURE END ===")
			local exportText = beesmas26.formatAnomalyExport()
			local totalLines = #beesmas26.anomalyLog + #beesmas26.remoteLog
			beesmas26.archiveLog(beesmas26.captureReason ~= "" and beesmas26.captureReason or "Capture", exportText, totalLines)
			if beesmas26.refreshUi then
				pcall(beesmas26.refreshUi)
			end
			if notifyDone then
				local copyFn = setclipboard or toclipboard
				if copyFn then
					pcall(copyFn, exportText)
				end
				if ui and ui.Notify then
					ui.Notify("Anomaly Capture Done", string.format("Saved & captured %d lines%s", totalLines, copyFn and " (copied to clipboard)!" or "."))
				end
			end
		end

		function beesmas26.startAnomalyCapture(reason, durationSec, notifyWhenDone)
			local dur = tonumber(durationSec) or 60
			local nowC = os.clock()
			beesmas26.captureToken += 1
			local myToken = beesmas26.captureToken
			beesmas26.captureEnd = math.max(beesmas26.captureEnd, nowC + dur)

			if not beesmas26.captureActive then
				beesmas26.captureActive = true
				beesmas26.captureReason = tostring(reason or "Auto")
				beesmas26.captureStart = nowC
				beesmas26.captureNoiseCount = {}
				table.insert(beesmas26.anomalyLog, string.format("=== ANOMALY CAPTURE (%s @ %s) ===", tostring(reason or "Auto"), os.date("%H:%M:%S")))
				if #beesmas26.anomalyLog > 250 then
					table.remove(beesmas26.anomalyLog, 1)
				end

				local function watchCap(connKey, label, folder)
					if not folder then
						return
					end
					connections:Add(connKey, folder.ChildAdded:Connect(function(c)
						task.defer(function()
							if not beesmas26.captureActive or not c or not c.Parent then
								return
							end
							local n = c.Name
							if ignoredNames[n] then
								return
							end
							if label == "Particles" or label == "PoppablePlants" or label == "BrickBlooms" or label == "WS" then
								local pKey = label .. "_" .. n
								beesmas26.captureNoiseCount[pKey] = (beesmas26.captureNoiseCount[pKey] or 0) + 1
								if beesmas26.captureNoiseCount[pKey] > (label == "Particles" and 6 or (label == "WS" and 8 or 10)) then
									return
								end
							end
							local kids = {}
							for _, d in ipairs(c:GetDescendants()) do
								if #kids < 8 then
									table.insert(kids, d.Name .. "[" .. d.ClassName .. "]")
								end
							end
							pushAnomalyLine("ADD " .. label .. "." .. n .. "[" .. c.ClassName .. "] pos=" .. fmtInstPos(c) .. (#kids > 0 and (" kids=" .. table.concat(kids, ",")) or ""))
							if label == "Happenings" and n == "BambooMinigame" then
								watchCap("anomalyCapBamboo", "BambooMinigame", c)
							end
						end)
					end))
				end

				local hap = workspace:FindFirstChild("Happenings")
				watchCap("anomalyCapWS", "WS", workspace)
				watchCap("anomalyCapParticles", "Particles", workspace:FindFirstChild("Particles"))
				watchCap("anomalyCapHappenings", "Happenings", hap)
				watchCap("anomalyCapBamboo", "BambooMinigame", hap and hap:FindFirstChild("BambooMinigame"))
				watchCap("anomalyCapPoppable", "PoppablePlants", hap and hap:FindFirstChild("PoppablePlants"))
				watchCap("anomalyCapBrickBlooms", "BrickBlooms", hap and hap:FindFirstChild("BrickBlooms"))
				watchCap("anomalyCapRunes", "PlayerRunes", workspace:FindFirstChild("PlayerRunes"))

				local pg = localPlayer:FindFirstChild("PlayerGui")
				if pg then
					connections:Add("anomalyCapGui", pg.DescendantAdded:Connect(function(d)
						if not beesmas26.captureActive then
							return
						end
						local ln = string.lower(d.Name)
						if string.find(ln, "minigame", 1, true) or string.find(ln, "anomaly", 1, true) or string.find(ln, "sunflower", 1, true) or string.find(ln, "beam", 1, true) or string.find(ln, "bamboo", 1, true) or string.find(ln, "bramble", 1, true) then
							pushRemoteLine("GUI " .. d:GetFullName() .. "[" .. d.ClassName .. "]")
						end
					end))
				end

				logger.log(string.format("Anomaly capture started (%s, %ds)", tostring(reason or "Auto"), dur))
			end

			if beesmas26.refreshUi then
				pcall(beesmas26.refreshUi)
			end

			task.delay(dur, function()
				if beesmas26.captureActive and beesmas26.captureToken == myToken then
					beesmas26.stopAnomalyCapture(notifyWhenDone)
				end
			end)
		end

		function beesmas26.formatAnomalyExport()
			local out = { "=== BEESMAS 2026 ANOMALY & RUNE LOG ===" }
			local anom = state.lastAnomaly
			if type(anom) == "table" and anom.field then
				table.insert(out, string.format("LastAnomaly: %s | player=%s | text=%s", tostring(anom.field), tostring(anom.player), tostring(anom.text)))
			else
				table.insert(out, "LastAnomaly: None")
			end
			local runesFolder = workspace:FindFirstChild("PlayerRunes")
			if runesFolder and #runesFolder:GetChildren() > 0 then
				for _, r in ipairs(runesFolder:GetChildren()) do
					local info = beesmas26.describeRune(r)
					local attrs = {}
					for k, v in pairs(r:GetAttributes()) do
						table.insert(attrs, tostring(k) .. "=" .. tostring(v))
					end
					local coord = info.pos and string.format("%.1f,%.1f,%.1f", info.pos.X, info.pos.Y, info.pos.Z) or "?"
					table.insert(out, string.format("LiveRune: %s @ %s | timer=%s | pos=%s | attrs={%s}", tostring(info.name), tostring(info.field), tostring(info.timer), coord, table.concat(attrs, ",")))
				end
			else
				table.insert(out, "LiveRunes: 0")
			end
			table.insert(out, "--- REMOTE & GUI EVENTS (" .. #beesmas26.remoteLog .. ") ---")
			if #beesmas26.remoteLog == 0 then
				table.insert(out, "(No remote/GUI anomaly events yet)")
			else
				for _, line in ipairs(beesmas26.remoteLog) do
					table.insert(out, line)
				end
			end
			table.insert(out, "--- WORLD OBJECTS (" .. #beesmas26.anomalyLog .. ") ---")
			if #beesmas26.anomalyLog == 0 then
				table.insert(out, "(No world events captured yet)")
			else
				for _, line in ipairs(beesmas26.anomalyLog) do
					table.insert(out, line)
				end
			end
			local okSnap, snapLines = pcall(beesmas26.buildLiveWorldSnapshot)
			if okSnap and type(snapLines) == "table" and #snapLines > 0 then
				table.insert(out, "--- LIVE WORLD SNAPSHOT (" .. #snapLines .. ") ---")
				for _, line in ipairs(snapLines) do
					table.insert(out, line)
				end
			end
			return table.concat(out, "\n")
		end

		local function bindAnomalyRemotes()
			local eventsFolder = ReplicatedStorage:FindFirstChild("Events")
			if not eventsFolder then
				return
			end
			local triggerEvents = {
				SunflowerBeamsAnomalyEvent = true,
				BambooMinigameEvent = true,
				BrambleAnomalyEvent = true,
				RuneActivatedEvent = true,
				AnomalyRankRewardEvent = true,
			}
			for _, evName in ipairs({ "SunflowerBeamsAnomalyEvent", "BambooMinigameEvent", "BrambleAnomalyEvent", "RuneActivatedEvent", "AnomalyRankRewardEvent", "RuneEvent" }) do
				local connKey = "anomEv_" .. evName
				local ev = eventsFolder:FindFirstChild(evName)
				if ev and ev:IsA("RemoteEvent") and not connections:Get(connKey) then
					connections:Add(connKey, ev.OnClientEvent:Connect(function(...)
						local firstArg = select(1, ...)
						if evName == "BrambleAnomalyEvent" and type(firstArg) == "table" then
							local act = firstArg.Action
							if act == "EndShow" then
								beesmas26.noteAnomaly("Bramble", "Rose Field", "endshow", firstArg)
							elseif act == "End" then
								beesmas26.noteAnomaly("Bramble", "Rose Field", "loot", firstArg)
							elseif act == "WaveHit" then
								beesmas26.noteAnomaly("Bramble", "Rose Field", "active", firstArg)
							else
								beesmas26.noteAnomaly("Bramble", "Rose Field", "active", firstArg)
							end
						elseif evName == "SunflowerBeamsAnomalyEvent" then
							local act = type(firstArg) == "table" and firstArg.Action or nil
							beesmas26.noteAnomaly("Sunflower", "Sunflower Field", act == "End" and "loot" or "active", firstArg)
						elseif evName == "BambooMinigameEvent" then
							local act = type(firstArg) == "table" and firstArg.Action or nil
							beesmas26.noteAnomaly("Bamboo", "Bamboo Field", act == "End" and "loot" or "active", firstArg)
							local nowC = os.clock()
							if type(firstArg) == "table" and firstArg.TokenUp == true and nowC - (beesmas26.lastBambooTokenSnapAt or 0) >= 20 then
								beesmas26.lastBambooTokenSnapAt = nowC
								beesmas26.lastBambooSnapAt = nowC
								task.delay(0.25, function()
									pcall(beesmas26.takeWorldSnapshot, "Auto: Bamboo TokenUp", false)
								end)
							elseif nowC - (beesmas26.lastBambooSnapAt or 0) >= 25 then
								beesmas26.lastBambooSnapAt = nowC
								task.delay(0.5, function()
									pcall(beesmas26.takeWorldSnapshot, "Auto: Bamboo Event", false)
								end)
							end
						end
						local parts = {}
						for _, a in ipairs({ ... }) do
							table.insert(parts, serVal(a, 2))
						end
						if triggerEvents[evName] and not beesmas26.captureActive then
							beesmas26.startAnomalyCapture("Remote: " .. evName, 60, false)
						end
						pushRemoteLine("EVENT " .. evName .. "(" .. table.concat(parts, " | ") .. ")")
					end))
				end
			end
		end

		bindAnomalyAlerts()
		bindAnomalyRemotes()

		local function bindLobFx()
			local fxEv = ReplicatedStorage:FindFirstChild("Events") and ReplicatedStorage.Events:FindFirstChild("LocalFX")
			if not fxEv or not fxEv:IsA("RemoteEvent") or connections:Get("lobFx") then
				return
			end
			local lobPathMod = nil
			pcall(function()
				local m = ReplicatedStorage:FindFirstChild("LobPath")
				if m and secureCall then
					local okL, res = pcall(secureCall, require, m)
					if okL and type(res) == "table" then
						lobPathMod = res
					end
				end
			end)
			local lobById = {}
			local loggedLobSchema = false
			connections:Add("lobFx", fxEv.OnClientEvent:Connect(function(effectName, effectData)
				if effectName ~= "Lob" or not cfg.autofarm.farmlobs or type(effectData) ~= "table" then
					return
				end
				-- Exact LocalFX.Lob schema: Caught removes lob immediately, Bounce recomputes landing via LobPath.MakeFrom
				if effectData.Caught ~= nil then
					local old = lobById[effectData.Caught]
					if old then
						lobById[effectData.Caught] = nil
						if tracked and tracked.lobs then
							tracked.lobs[old] = nil
						end
					end
					return
				end
				if effectData.Bounce ~= nil then
					local old = lobById[effectData.Bounce]
					if old and lobPathMod and lobPathMod.MakeFrom and typeof(effectData.Pos) == "Vector3" and typeof(effectData.Velocity) == "Vector3" then
						local okF, flight = pcall(lobPathMod.MakeFrom, effectData.Pos, effectData.Velocity, tonumber(effectData.Gravity) or workspace.Gravity, old.FloorY or (effectData.Pos.Y - 3), old.TopY)
						if okF and type(flight) == "table" then
							local tLand = flight.TimeFloor or flight.TimeEnd or 1.5
							if lobPathMod.LandAge then
								local okL, la = pcall(lobPathMod.LandAge, flight, old.Radius or 1.925)
								if okL and type(la) == "number" then
									tLand = la
								end
							end
							if lobPathMod.PositionAt then
								local okP, newPos = pcall(lobPathMod.PositionAt, flight, tLand)
								if okP and typeof(newPos) == "Vector3" then
									old.Position = newPos
								end
							end
							local nowB = os.clock()
							old.Start = nowB
							old.Expires = nowB + (tonumber(flight.TimeEnd) or tLand) + 0.45
							if tracked and tracked.lobs then
								tracked.lobs[old] = old
							end
						end
					end
					return
				end
				if not loggedLobSchema then
					loggedLobSchema = true
					local ks = {}
					for k, v in pairs(effectData) do
						if #ks < 16 then
							table.insert(ks, tostring(k) .. "=" .. serVal(v, 1))
						end
					end
					table.sort(ks)
					logger.log("Lob FX schema: {" .. table.concat(ks, ", ") .. "}")
				end
				if effectData.Player and effectData.Player ~= localPlayer then
					return
				end
				if effectData.Owner and effectData.Owner ~= localPlayer then
					return
				end
				if effectData.UserId and effectData.UserId ~= localPlayer.UserId then
					return
				end
				if typeof(effectData.Target) == "Instance" and effectData.Target:IsA("Player") and effectData.Target ~= localPlayer then
					return
				end

				local landPos = typeof(effectData.Goal) == "Vector3" and effectData.Goal or nil
				if not landPos then
					for _, key in ipairs({ "EndPos", "TargetPos", "LandPos", "CatchPos", "End", "To", "Dest", "Pos", "Target" }) do
						if typeof(effectData[key]) == "Vector3" then
							landPos = effectData[key]
							break
						end
					end
				end
				if not landPos then
					return
				end

				local floorY = tonumber(effectData.FloorY) or (typeof(effectData.Start) == "Vector3" and (effectData.Start.Y - 3)) or (landPos.Y - 3)
				local topY = tonumber(effectData.TopY)
				local dur = tonumber(effectData.FlightTime or effectData.Dur or effectData.Duration)
					or (lobPathMod and tonumber(lobPathMod.FLIGHT_TIME))
					or 2
				if lobPathMod and lobPathMod.Make and typeof(effectData.Start) == "Vector3" and typeof(effectData.Goal) == "Vector3" then
					local okM, flight = pcall(lobPathMod.Make, effectData.Start, effectData.Goal, floorY, topY, effectData.PeakHeight, effectData.FlightTime)
					if okM and type(flight) == "table" and tonumber(flight.TimeEnd) then
						dur = tonumber(flight.TimeFloor) or tonumber(flight.TimeEnd) or dur
					end
				end

				local lobId = effectData.ID
				if lobId ~= nil and lobById[lobId] and tracked and tracked.lobs then
					tracked.lobs[lobById[lobId]] = nil
				end

				local nowC = os.clock()
				local rad = (type(effectData.Size) == "number" and effectData.Size > 0 and effectData.Size or 3.85) * 0.5
				local lobEntry = {
					Name = true,
					ID = lobId,
					Position = landPos,
					FloorY = floorY,
					TopY = topY,
					Radius = rad,
					Start = nowC,
					Expires = nowC + dur + 0.6,
					kind = "fx",
				}
				tracked.lobs[lobEntry] = lobEntry
				if lobId ~= nil then
					lobById[lobId] = lobEntry
				end
				threadCount += 1
				threads.list[threadCount] = task.delay(dur + 2.5, function()
					if lobId ~= nil and lobById[lobId] == lobEntry and os.clock() >= (lobEntry.Expires or 0) then
						lobById[lobId] = nil
					end
					if tracked and tracked.lobs and os.clock() >= (lobEntry.Expires or 0) then
						tracked.lobs[lobEntry] = nil
					end
				end)
			end))
		end

		bindLobFx()
	end
