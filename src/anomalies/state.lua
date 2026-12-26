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
