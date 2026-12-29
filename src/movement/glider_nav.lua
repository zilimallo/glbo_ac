	state.gliderNav = {}
	do
		local gNav = state.gliderNav
		local playersSvc = game:GetService("Players")
		local cachedTool, cachedToolAt = nil, 0
		local injectedLinks = {}
		local lastHopAt = 0
		local lastValleyGlideAt = 0
		local lastFallCatchAt = 0
		local failedGlideSpots = {}
		local failedGlideEdges = {}
		local cachedCtrlChar, cachedCtrlFn = nil, nil

		local function markFailedGlideSpot(pos)
			if not pos then
				return
			end
			local nowC = os.clock()
			for i = #failedGlideSpots, 1, -1 do
				if nowC >= failedGlideSpots[i].untilT then
					table.remove(failedGlideSpots, i)
				end
			end
			table.insert(failedGlideSpots, { pos = pos, untilT = nowC + 25 })
		end

		local function isNearFailedGlideSpot(pos)
			if not pos then
				return false
			end
			local nowC = os.clock()
			for i = #failedGlideSpots, 1, -1 do
				local entry = failedGlideSpots[i]
				if nowC >= entry.untilT then
					table.remove(failedGlideSpots, i)
				elseif (pos - entry.pos).Magnitude <= 20 then
					return true
				end
			end
			return false
		end

		local function markFailedGlideEdge(fromPos, toPos)
			if not fromPos or not toPos then
				return
			end
			local nowC = os.clock()
			for i = #failedGlideEdges, 1, -1 do
				if nowC >= failedGlideEdges[i].untilT then
					table.remove(failedGlideEdges, i)
				end
			end
			table.insert(failedGlideEdges, { a = fromPos, b = toPos, untilT = nowC + 45 })
		end

		local function isFailedGlideEdge(fromPos, toPos)
			if not fromPos or not toPos then
				return false
			end
			local nowC = os.clock()
			for i = #failedGlideEdges, 1, -1 do
				local entry = failedGlideEdges[i]
				if nowC >= entry.untilT then
					table.remove(failedGlideEdges, i)
				elseif (fromPos - entry.a).Magnitude <= 16 and (toPos - entry.b).Magnitude <= 20 then
					return true
				end
			end
			return false
		end

		gNav.markFailedGlideSpot = markFailedGlideSpot
		gNav.isNearFailedGlideSpot = isNearFailedGlideSpot
		gNav.markFailedGlideEdge = markFailedGlideEdge
		gNav.isFailedGlideEdge = isFailedGlideEdge

		-- 64 V4 4-stud multi-layer heightmap & 3D OBB-verified 1-way open-air downhill Glide shortcuts across BSS (also live-checked via 3D raycast inside findPath)
		gNav.links = {
			[615]  = { [2524] = "Glide" }, -- Cactus South open edge -> Strawberry
			[2896] = { [720] = "Glide" }, -- Blue HQ mid-slope -> Clover West
			[2920] = { [720] = "Glide" }, -- Blue HQ upper-north -> Clover West
			[2938] = { [783] = "Glide", [762] = "Glide", [756] = "Glide" }, -- Snow Machine / Blue HQ Roof -> Wealth Clock / Clover / Brown Bear
			[2942] = { [770] = "Glide", [2868] = "Glide", [720] = "Glide", [661] = "Glide" }, -- Blue HQ Roof West -> Clover / Brown Bear
			[2947] = { [783] = "Glide", [753] = "Glide" }, -- Blue HQ South Roof -> Wealth Clock / Clover
			[2991] = { [64] = "Glide" }, -- Pineapple South -> Bamboo
			[3072] = { [783] = "Glide", [762] = "Glide", [2860] = "Glide", [720] = "Glide", [683] = "Glide", [393] = "Glide", [640] = "Glide" }, -- Science Bear / Red Portal Cliff -> Wealth Clock, Clover, Brown Bear, Blue HQ
			[3174] = { [2428] = "Glide", [64] = "Glide", [326] = "Glide", [685] = "Glide", [1260] = "Glide", [893] = "Glide", [2250] = "Glide", [741] = "Glide", [738] = "Glide", [680] = "Glide", [704] = "Glide" }, -- Mountain Top South Rim -> Spider, Bamboo, Blue Flower, Clover, Mushroom, Dandelion, Hive
			[3175] = { [753] = "Glide" }, -- 25-Bee South Rim -> Clover
			[3178] = { [720] = "Glide", [640] = "Glide" }, -- 25-Bee Ramp -> Clover / Blue Flower
			[3257] = { [2673] = "Glide" }, -- Red HQ slope -> Sunflower
			[3265] = { [1888] = "Glide" }, -- 15-Bee above Rose -> Rose North
			[3279] = { [1891] = "Glide" }, -- Red HQ roof -> Rose center
			[3385] = { [1998] = "Glide" }, -- Mythic Meteor Cliff -> Rose / Badge Guild
			[3402] = { [1660] = "Glide", [3245] = "Glide", [3159] = "Glide", [3237] = "Glide", [1606] = "Glide", [2367] = "Glide", [3209] = "Glide", [1895] = "Glide", [1858] = "Glide", [2330] = "Glide", [1831] = "Glide", [2206] = "Glide", [2385] = "Glide", [2249] = "Glide", [2295] = "Glide", [3264] = "Glide", [3272] = "Glide", [2231] = "Glide", [3268] = "Glide", [2680] = "Glide", [1566] = "Glide", [2677] = "Glide", [913] = "Glide" }, -- 30-Bee High Ridge -> Honey Bee, Pine, Rose, Sunflower, Dandelion, Hive, Clover
			[3421] = { [741] = "Glide", [680] = "Glide" }, -- Mountain Top East / Sticker Printer -> Clover
			[3629] = { [2798] = "Glide" }, -- 35-Zone Cliff -> Red Cannon
		}

		function gNav.setPaths(enable)
			if not pathLinks or not pathNodes then
				return
			end
			if enable and not state.gliderPaths then
				state.gliderPaths = true
				injectedLinks = {}
				for fromId, targets in pairs(gNav.links) do
					if pathNodes[fromId] and pathLinks[fromId] then
						for toId, lbl in pairs(targets) do
							if pathNodes[toId] and not pathLinks[fromId][toId] then
								pathLinks[fromId][toId] = { bidirectional = false, label = lbl }
								table.insert(injectedLinks, { fromId, toId })
							end
						end
					end
				end
			elseif not enable and state.gliderPaths then
				state.gliderPaths = nil
				for _, pair in ipairs(injectedLinks) do
					if pathLinks[pair[1]] and pathLinks[pair[1]][pair[2]] and pathLinks[pair[1]][pair[2]].label == "Glide" then
						pathLinks[pair[1]][pair[2]] = nil
					end
				end
				injectedLinks = {}
			end
		end

		-- Instant 0ms client-side check: BSS's Controls creates SteeringVelocity synchronously on Open and destroys it on Close/Land
		local function hasActiveGlider()
			local char = localPlayer.Character
			if not char then
				return false
			end
			local root = char.PrimaryPart or char:FindFirstChild("HumanoidRootPart")
			return root ~= nil and root:FindFirstChild("SteeringVelocity") ~= nil
		end

		local function isAirborne(hum)
			if not hum or hum.Health == 0 then
				return false
			end
			local st = hum:GetState()
			return st == Enum.HumanoidStateType.Jumping or st == Enum.HumanoidStateType.Freefall
		end

		local function waitGliderState(wantOpen, timeout)
			local t0 = os.clock()
			while os.clock() - t0 < timeout do
				if hasActiveGlider() == wantOpen then
					return true
				end
				RunService.Heartbeat:Wait()
			end
			return hasActiveGlider() == wantOpen
		end

		-- Re-enable any JumpRequest connections left disabled by older script versions (restores manual Glider immediately)
		local function healJumpConnections()
			if not getconnections then
				return
			end
			pcall(function()
				for _, conn in pairs(getconnections(UserInputService.JumpRequest)) do
					if conn and not conn.Enabled and conn.Enable then
						pcall(conn.Enable, conn)
					end
				end
			end)
		end

		healJumpConnections()

		local function getControlsJumpFn()
			if not getconnections then
				return nil
			end
			local char = localPlayer.Character
			if cachedCtrlFn and cachedCtrlChar == char and char and char.Parent then
				return cachedCtrlFn
			end
			cachedCtrlChar, cachedCtrlFn = char, nil
			pcall(function()
				local fallbackFn = nil
				for _, conn in pairs(getconnections(UserInputService.JumpRequest)) do
					if conn then
						if not conn.Enabled and conn.Enable then
							pcall(conn.Enable, conn)
						end
						if conn.Function then
							local src = ""
							if debug and debug.info then
								pcall(function()
									src = tostring(debug.info(conn.Function, "sl") or "")
								end)
							end
							if string.find(src, "Controls", 1, true) then
								cachedCtrlFn = conn.Function
								break
							elseif not string.find(src, "BambooMinigame", 1, true) and not fallbackFn then
								fallbackFn = conn.Function
							end
						end
					end
				end
				if not cachedCtrlFn then
					cachedCtrlFn = fallbackFn
				end
			end)
			return cachedCtrlFn
		end

		local function fireJumpOnce()
			-- Verified live on MuMuPlayer Android & PC: calling Controls' JumpRequest fn directly opens/closes Glider synchronously (0ms SV)
			local ctrlFn = getControlsJumpFn()
			if ctrlFn then
				if pcall(ctrlFn) then
					return true
				end
			end
			if firesignal then
				if pcall(firesignal, UserInputService.JumpRequest) then
					return true
				end
			end
			input.prepareInput()
			input.pressKey(Enum.KeyCode.Space, true)
			return true
		end

		local function takeoffJump()
			local hum = getHumanoid()
			if not hum or hum.Health == 0 then
				return
			end
			-- Native jump, let StateChanged mark airborne, then prime Controls' 1st-jump counter (u3: 0 -> 1)
			hum.Jump = true
			local t0 = os.clock()
			while os.clock() - t0 < 0.25 do
				if isAirborne(hum) then
					break
				end
				RunService.Heartbeat:Wait()
			end
			task.wait(0.04)
			if isAirborne(hum) and not hasActiveGlider() then
				fireJumpOnce()
			end
		end

		local function setGliderState(wantOpen)
			if hasActiveGlider() == wantOpen then
				return true
			end
			local hum = getHumanoid()
			if wantOpen then
				-- Never fire Open on the ground
				if not isAirborne(hum) then
					return false
				end
				fireJumpOnce()
				if waitGliderState(true, 0.06) then
					return true
				end
				-- If Controls hadn't counted jump #1 yet (e.g. Red Cannon launch), wait past 0.15s debounce and tap once more
				local waitStart = os.clock()
				while os.clock() - waitStart < 0.17 do
					if hasActiveGlider() then
						return true
					end
					if not isAirborne(hum) or state.break1 then
						return false
					end
					RunService.Heartbeat:Wait()
				end
				if isAirborne(hum) and not hasActiveGlider() then
					fireJumpOnce()
					waitGliderState(true, 0.06)
				end
				return hasActiveGlider()
			else
				-- Only send Close while SteeringVelocity is genuinely active (0ms truth -> never double-toggles after landing!)
				if not hasActiveGlider() then
					return true
				end
				fireJumpOnce()
				return waitGliderState(false, 0.08)
			end
		end

		gNav.hasActiveGlider = hasActiveGlider
		gNav.isAirborne = isAirborne
		gNav.setGliderState = setGliderState
		gNav.takeoffJump = takeoffJump
		gNav.primeJump = function()
			if not hasActiveGlider() then
				fireJumpOnce()
			end
		end
		gNav.hasGlider = function()
			return gNav.getTool() ~= nil
		end

		function gNav.getTool()
			local nowC = os.clock()
			if nowC - cachedToolAt > 10 then
				cachedToolAt = nowC
				cachedTool = nil
				pcall(function()
					local eq = gameApi:Cache("EquippedParachute")
					if eq == "Glider" or eq == "Parachute" then
						cachedTool = eq
					end
				end)
			end
			if not cachedTool then
				return nil
			end
			if cachedTool == "Glider" then
				-- Verified from RS.Parachutes.Get("Glider"): fixed Speed=70, Float=-24 (independent of WalkSpeed; conservative speed=68, ratio=2.85)
				return { name = "Glider", speed = 68, ratio = 2.85, minDrop = 14 }
			end
			-- Verified from RS.Parachutes.Get("Parachute"): fixed Speed=30, Float=-14 (ratio=2.14; conservative speed=29, ratio=2.05)
			return { name = "Parachute", speed = 29, ratio = 2.05, minDrop = 16 }
		end

		function gNav.estimateWalkTime(fromPos, path)
			if type(path) ~= "table" or #path == 0 then
				return math.huge, math.huge
			end
			local ws = math.max(18, getHumanoid().WalkSpeed)
			local prev = fromPos
			local totalDist = 0
			local penalty = 0
			for _, wp in ipairs(path) do
				local pos = wp.Position
				if pos then
					local lbl = wp.Label or ""
					if lbl == "" or lbl == "Jump" or lbl == "Jump1" or lbl == "Drop" or lbl == "Wait" then
						totalDist += (pos - prev).Magnitude
						if lbl == "Jump" or lbl == "Jump1" then
							penalty += 0.35
						elseif lbl == "Drop" then
							penalty += 0.5
						elseif lbl == "Wait" then
							penalty += 0.6
						end
					elseif lbl == "Glide" then
						local hd = Vector3.new(pos.X - prev.X, 0, pos.Z - prev.Z).Magnitude
						local t = gNav.getTool()
						penalty += 0.75 + hd / (t and t.speed or 52)
					else
						-- Cannon or special portal handler
						penalty += 4.5
					end
					prev = pos
				end
			end
			return (totalDist / ws) + penalty, totalDist
		end

		local rayExcludeNames = {
			"Bees", "NPCBees", "Collectibles", "Particles", "Monsters", "FEMonsters",
			"Happenings", "FlowerZones", "Flowers", "Balloons", "Indicators",
			"PlayerFlames", "PlayerRunes", "PlayerRuneTimers", "HiddenStickers",
			"PublicStickers", "Stickers", "TreasureCollectibles", "Sprouts",
			"FlyingEntities", "Planters", "Pollen", "Clouds",
			"GlitchParticlesFolder", "GhostPlayerParts", "HiveComboBorders",
		}

		local function makeObstacleRayParams()
			-- Exclude only dynamic non-wall folders & player characters so Map, Cave, Gates, Toys, Decorations, Terrain, and top-level Part/Wedge walls are ALL detected!
			local rayParams = RaycastParams.new()
			rayParams.FilterType = Enum.RaycastFilterType.Exclude
			local exclude = {}
			if localPlayer and localPlayer.Character then
				table.insert(exclude, localPlayer.Character)
			end
			for _, pl in ipairs(playersSvc:GetPlayers()) do
				if pl ~= localPlayer and pl.Character then
					table.insert(exclude, pl.Character)
				end
			end
			for _, folderName in ipairs(rayExcludeNames) do
				local f = workspace:FindFirstChild(folderName)
				if f then
					table.insert(exclude, f)
				end
			end
			rayParams.FilterDescendantsInstances = exclude
			pcall(function()
				rayParams.RespectCanCollide = true
			end)
			return rayParams
		end

		local function getJumpPeak(hum)
			local g = workspace.Gravity > 0 and workspace.Gravity or 196.2
			local jp = hum and (hum.UseJumpPower and hum.JumpPower or math.sqrt(2 * g * math.max(1, hum.JumpHeight))) or 50
			local peakH = math.clamp((jp * jp) / (2 * g), 6, 18.5)
			return peakH, jp / g
		end

		local function hasOpenHeadroom(pos, height, rayParams)
			local rp = rayParams or makeObstacleRayParams()
			return workspace:Raycast(pos + Vector3.new(0, 2, 0), Vector3.new(0, height, 0), rp) == nil
		end

		function gNav.isAirCorridorClear(fromPos, toPos, ratio, launchRise)
			local rayParams = makeObstacleRayParams()
			local dx, dz = toPos.X - fromPos.X, toPos.Z - fromPos.Z
			local horizDist = math.sqrt(dx * dx + dz * dz)
			local glideRatio = math.max(1.2, tonumber(ratio) or 2.85)
			local rise = tonumber(launchRise)
			if rise == nil then
				rise = 5.5
			end
			local startY = fromPos.Y + rise
			local minY = toPos.Y + 2.5

			local hasShoulders = horizDist > 6
			local sx, sz = 0, 0
			local dirX, dirZ = 0, 0
			if horizDist > 1 then
				dirX, dirZ = dx / horizDist, dz / horizDist
			end
			if hasShoulders then
				sx, sz = -dirZ * 1.75, dirX * 1.75
			end

			-- Takeoff face & climb-arc clearance: catch walls/cliff lips right in front of the launch spot before apex
			if rise > 1 and horizDist > 4 then
				local faceLen = math.min(8, horizDist * 0.25)
				local faceOrigin = fromPos + Vector3.new(0, 2.5, 0)
				if workspace:Raycast(faceOrigin, Vector3.new(dirX * faceLen, 0, dirZ * faceLen), rayParams) then
					return false
				end
				local apexStep = math.min(10, horizDist * 0.20)
				if workspace:Raycast(faceOrigin, Vector3.new(dirX * apexStep, rise - 1.5, dirZ * apexStep), rayParams) then
					return false
				end
			end

			-- Sample 6 points along the real linear Glider descent path (center hi/lo + +-1.75 st shoulder clearance from step 1..5)
			local prevHi, prevLo, prevL, prevR = nil, nil, nil, nil
			for step = 0, 5 do
				local t = step / 5
				local px = fromPos.X + dx * t
				local pz = fromPos.Z + dz * t
				local py = math.max(minY, startY - (horizDist * t) / glideRatio)
				local ptHi = Vector3.new(px, py, pz)
				local ptLo = Vector3.new(px, math.max(toPos.Y + 1.2, py - 2.8), pz)
				local midY = math.max(toPos.Y + 1.8, py - 1.2)
				local ptL = hasShoulders and Vector3.new(px + sx, midY, pz + sz) or nil
				local ptR = hasShoulders and Vector3.new(px - sx, midY, pz - sz) or nil
				if prevHi then
					local segHi = ptHi - prevHi
					if segHi.Magnitude > 1 and workspace:Raycast(prevHi, segHi, rayParams) then
						return false
					end
					local segLo = ptLo - prevLo
					if segLo.Magnitude > 1 and workspace:Raycast(prevLo, segLo, rayParams) then
						return false
					end
					if step >= 2 and prevL and ptL then
						local segL = ptL - prevL
						if segL.Magnitude > 1 and workspace:Raycast(prevL, segL, rayParams) then
							return false
						end
						local segR = ptR - prevR
						if segR.Magnitude > 1 and workspace:Raycast(prevR, segR, rayParams) then
							return false
						end
					end
				end
				prevHi, prevLo, prevL, prevR = ptHi, ptLo, ptL, ptR
			end
			return true
		end

		local NIGHT_MM_POS = Vector3.new(-17.5, 306.5, -270)

		local function isNightMemoryPath(finalDest, path)
			if typeof(finalDest) == "Vector3" and (finalDest - NIGHT_MM_POS).Magnitude <= 28 then
				return true
			end
			if type(path) == "table" then
				for i = 1, #path do
					if path[i] and path[i].Label == "Night" then
						return true
					end
				end
			end
			return false
		end

		local function pickMidAirGlideTarget(curPos, defaultTarget, defaultIdx, finalDest, path, tool)
			local fallbackIdx = type(defaultIdx) == "number" and defaultIdx or nil
			local total = type(path) == "table" and #path or 0
			local isDefFinal = fallbackIdx ~= nil and total > 0 and fallbackIdx >= total
			if isNightMemoryPath(finalDest, path) then
				return defaultTarget, fallbackIdx, isDefFinal
			end
			if not (cfg and cfg.vars and cfg.vars.glidershortcuts) or not tool or not curPos or total == 0 or not fallbackIdx then
				return defaultTarget, fallbackIdx, isDefFinal
			end

			-- Never skip past special interactive handlers (portals, cannons, KingBeetle, Diamond, etc.)
			local maxWalkIdx = fallbackIdx
			while maxWalkIdx < total do
				local nextWp = path[maxWalkIdx + 1]
				local lbl = nextWp and (nextWp.Label or "") or ""
				if lbl == "" or lbl == "Jump" or lbl == "Jump1" or lbl == "Drop" or lbl == "Wait" or lbl == "Glide" then
					maxWalkIdx += 1
				else
					break
				end
			end

			local function canHit(pos, ratioMult)
				if not pos then
					return false
				end
				local dropY = curPos.Y - (pos.Y + 2.5)
				if dropY < 4 then
					return false
				end
				local dx, dz = pos.X - curPos.X, pos.Z - curPos.Z
				local hd = math.sqrt(dx * dx + dz * dz)
				if hd < 12 or hd > dropY * (tool.ratio * ratioMult) then
					return false
				end
				return gNav.isAirCorridorClear(curPos, pos, tool.ratio * ratioMult, 0)
			end

			if maxWalkIdx >= total and finalDest and canHit(finalDest, 0.90) then
				return finalDest, total, true
			end

			for k = maxWalkIdx, fallbackIdx + 1, -1 do
				local wp = path[k]
				if wp and wp.Position and (wp.Label or "") == "" then
					local dFromDef = defaultTarget and Vector3.new(wp.Position.X - defaultTarget.X, 0, wp.Position.Z - defaultTarget.Z).Magnitude or 999
					if dFromDef >= 15 and canHit(wp.Position, 0.88) then
						return wp.Position, k, (k >= total)
					end
				end
			end

			return defaultTarget, fallbackIdx, isDefFinal
		end

		local function steerControlledLanding(activeTarget, nextSteer, isPrecision, isFinalTarget)
			local t0 = os.clock()
			local root = getRootPart()
			local lastPos = root and root.Position or nil
			local stillSince = nil

			while os.clock() - t0 < 3.4 do
				local hum = getHumanoid()
				if state.break1 or not hum or hum.Health == 0 then
					break
				end
				local st = hum:GetState()
				local hasPara = hasActiveGlider()
				local inAir = hum.Jump
					or st == Enum.HumanoidStateType.Jumping
					or st == Enum.HumanoidStateType.Freefall
					or st == Enum.HumanoidStateType.Landed
					or hasPara
				if not inAir then
					break
				end

				root = getRootPart()
				if root and activeTarget then
					local cur = root.Position
					local dropTarget = activeTarget
					if not isFinalTarget and not isPrecision and nextSteer and (cur.Y - activeTarget.Y) <= 24 then
						dropTarget = nextSteer
					end
					local dx, dz = dropTarget.X - cur.X, dropTarget.Z - cur.Z
					local hd = math.sqrt(dx * dx + dz * dz)
					if hd > 2.5 then
						hum:MoveTo(Vector3.new(dropTarget.X, cur.Y, dropTarget.Z))
					else
						hum:MoveTo(cur)
					end

					if lastPos and not hasPara then
						if (cur - lastPos).Magnitude < 0.25 and root.AssemblyLinearVelocity.Magnitude < 1.8 then
							stillSince = stillSince or os.clock()
							if os.clock() - stillSince >= 0.45 then
								hum.Jump = true
								break
							end
						else
							lastPos = cur
							stillSince = nil
						end
					end
				end

				if not RunService.Heartbeat:Wait() then
					break
				end
			end
		end

		local function runGlideFlight(activeTarget, hitIdx, isFinalTarget, maxGlideTime, finalDest, path, tool, isPrecision, hudPrefix, hudDest)
			local hum = getHumanoid()
			local root = getRootPart()
			if not hum or not root or hum.Health == 0 then
				return hitIdx, activeTarget
			end

			local cur0 = root.Position
			local initHd = Vector3.new(activeTarget.X - cur0.X, 0, activeTarget.Z - cur0.Z).Magnitude
			local spd = tool and tool.speed or 66
			local maxDur = math.clamp(math.max(tonumber(maxGlideTime) or 2.0, (initHd / spd) + 2.5), 2.5, 11.5)
			local prefix = hudPrefix or "Glide > "
			local destName = hudDest or (state and state.navDest) or "Target"
			logger.observe(prefix .. tostring(destName), math.min(12, maxDur + 2), activeTarget)

			local gStart = os.clock()
			local lastUpgradeAt = gStart
			local lastCheckPos = cur0
			local lastCheckT = gStart
			local redeployTried = false

			while os.clock() - gStart < maxDur do
				hum = getHumanoid()
				root = getRootPart()
				if state.break1 or not hum or not root or hum.Health == 0 then
					break
				end
				if not RunService.Heartbeat:Wait() then
					break
				end

				local now = os.clock()
				local cur = root.Position
				local dx, dz = activeTarget.X - cur.X, activeTarget.Z - cur.Z
				local hd = math.sqrt(dx * dx + dz * dz)
				local aboveY = cur.Y - activeTarget.Y

				-- Re-check mid-flight every 0.25s in case clearing a ridge opens a direct shot to finalDest or a farther waypoint
				if not isFinalTarget and tool and cfg.vars.glidershortcuts and (now - lastUpgradeAt >= 0.25) and aboveY > 12 then
					lastUpgradeAt = now
					local upgPos, upgIdx, upgFinal = pickMidAirGlideTarget(cur, activeTarget, hitIdx, finalDest, path, tool)
					if upgPos and upgIdx and (not hitIdx or upgIdx > hitIdx) then
						activeTarget, hitIdx, isFinalTarget = upgPos, upgIdx, upgFinal
						if upgFinal then
							isPrecision = true
						end
						dx, dz = activeTarget.X - cur.X, activeTarget.Z - cur.Z
						hd = math.sqrt(dx * dx + dz * dz)
						aboveY = cur.Y - activeTarget.Y
						local needMore = (now - gStart) + (hd / spd) + 2.2
						if needMore > maxDur then
							maxDur = math.min(12.5, needMore)
						end
						logger.observe(prefix .. tostring(destName), math.min(12, maxDur - (now - gStart) + 2), activeTarget)
					end
				end

				-- Lookahead MoveTo sets persistent C++ WalkToPoint (unlike hum:Move which ControlModule:OnRenderStepped wipes every frame!)
				if hd > 14 then
					local inv = 1 / hd
					hum:MoveTo(Vector3.new(cur.X + dx * inv * math.max(hd, 35), cur.Y, cur.Z + dz * inv * math.max(hd, 35)))
				else
					hum:MoveTo(Vector3.new(activeTarget.X, cur.Y, activeTarget.Z))
				end

				if not redeployTried and not hasActiveGlider() and isAirborne(hum) and (now - gStart) >= 0.14 and hd > 14 and aboveY > 8 then
					redeployTried = true
					setGliderState(true)
				end

				-- V4 Physics Lead-Fold: BSS Glider cruises at fixed 70 st/s along LookVector and coasts during freefall; fold early by live-velocity drop drift so we land dead-on target
				local arriveR = (isPrecision or isFinalTarget) and 6.0 or 7.5
				if aboveY > 6 and hasActiveGlider() then
					local gv = root.AssemblyLinearVelocity
					local liveVH = math.min(spd, math.sqrt(gv.X * gv.X + gv.Z * gv.Z))
					local tDrop = math.sqrt(2 * aboveY / 192.5)
					local coastLead = liveVH * 0.20 * (1 - math.exp(-tDrop / 0.25))
					arriveR = math.clamp(coastLead, arriveR, 14.0)
				end
				if hd <= arriveR then
					break
				end
				if not hasActiveGlider() and not isAirborne(hum) and (now - gStart) > 0.45 then
					break
				end
				if now - lastCheckT >= 0.65 then
					local moved = Vector3.new(cur.X - lastCheckPos.X, 0, cur.Z - lastCheckPos.Z).Magnitude
					lastCheckPos = cur
					lastCheckT = now
					if moved < 0.8 then
						break
					end
				end
			end

			setGliderState(false)

			-- Identify safe next walk waypoint for smooth drop blending (wide open intermediate landings only)
			local nextSteer = nil
			if not isFinalTarget and not isPrecision and type(path) == "table" and type(hitIdx) == "number" and hitIdx < #path then
				local nw = path[hitIdx + 1]
				if nw and nw.Position and (nw.Label or "") == "" then
					local nd = Vector3.new(nw.Position.X - activeTarget.X, 0, nw.Position.Z - activeTarget.Z).Magnitude
					if nd <= 45 and math.abs(nw.Position.Y - activeTarget.Y) <= 4 then
						nextSteer = nw.Position
					end
				end
			end

			steerControlledLanding(activeTarget, nextSteer, isPrecision, isFinalTarget)
			logger.endAction(prefix)
			return hitIdx, activeTarget
		end

		function gNav.findValleyGlide(path, startIdx, root, hum)
			if not (cfg and cfg.vars and cfg.vars.glidershortcuts) then
				return nil
			end
			if os.clock() - lastValleyGlideAt < 0.65 then
				return nil
			end
			if not root or not hum or hum.Health == 0 then
				return nil
			end
			if hum:GetState() ~= Enum.HumanoidStateType.Running then
				return nil
			end
			local tool = gNav.getTool()
			if not tool then
				return nil
			end

			local peakH = getJumpPeak(hum)
			local usablePeak = peakH * 0.78
			local safeRatio = tool.ratio * 0.90

			local fromPos = root.Position
			if isNearFailedGlideSpot(fromPos) then
				return nil
			end
			local total = #path
			local maxLook = math.min(total, startIdx + 36)
			if maxLook < startIdx + 2 then
				return nil
			end

			local rayParams = makeObstacleRayParams()

			-- Require open headroom above launch spot (don't try valley-gliding inside tunnels/caves)
			if not hasOpenHeadroom(fromPos, peakH + 2.5, rayParams) then
				return nil
			end

			-- Scan farthest reachable landing waypoint first to bridge deep valleys, sunken terrain, or gentle downhills in one glide
			for k = maxLook, startIdx + 2, -1 do
				local wp = path[k]
				if not wp or not wp.Position then
					continue
				end
				local lbl = wp.Label or ""
				if lbl ~= "" and lbl ~= "Jump" and lbl ~= "Jump1" then
					continue
				end
				local targetPos = wp.Position
				local dx, dz = targetPos.X - fromPos.X, targetPos.Z - fromPos.Z
				local horizDist = math.sqrt(dx * dx + dz * dz)

				local minMidY = math.huge
				local hasCannon = false
				local subPath = {}
				for j = startIdx, k do
					local wj = path[j]
					if wj and wj.Position then
						table.insert(subPath, wj)
						if j < k and wj.Position.Y < minMidY then
							minMidY = wj.Position.Y
						end
						local jLbl = wj.Label or ""
						if jLbl ~= "" and jLbl ~= "Jump" and jLbl ~= "Jump1" and jLbl ~= "Drop" and jLbl ~= "Wait" and jLbl ~= "Glide" then
							hasCannon = true
						end
					end
				end
				if hasCannon then
					continue
				end

				local dropY = fromPos.Y - targetPos.Y
				local valleyDepth = math.min(fromPos.Y, targetPos.Y) - minMidY
				local isDeepValley = valleyDepth >= 7.0
				local isDownhill = dropY >= 6.0
				if not isDeepValley and not isDownhill then
					continue
				end

				local effDrop = (fromPos.Y + usablePeak) - (targetPos.Y + 2.2)
				if effDrop < (isDeepValley and 3.0 or 10.0) then
					continue
				end
				if horizDist < (isDeepValley and 20 or 28) or horizDist > effDrop * safeRatio then
					continue
				end

				local walkTime = gNav.estimateWalkTime(fromPos, subPath)
				local glideTime = 0.72 + horizDist / tool.speed
				if glideTime + (isDeepValley and 0.85 or 0.95) >= walkTime then
					continue
				end

				-- Verify solid landing ledge at targetPos and shoulder-clear 3D descent corridor
				if not workspace:Raycast(targetPos + Vector3.new(0, 6, 0), Vector3.new(0, -12, 0), rayParams) then
					continue
				end
				if not gNav.isAirCorridorClear(fromPos, targetPos, safeRatio, usablePeak) then
					continue
				end

				return targetPos, k, glideTime, walkTime, tool.name, isDeepValley
			end

			return nil
		end

		function gNav.shouldGlideDirect(fromPos, toPos, walkPath)
			if not cfg.vars.glidershortcuts then
				return false
			end
			local tool = gNav.getTool()
			if not tool then
				return false
			end
			if isNearFailedGlideSpot(fromPos) then
				return false
			end
			local hum = getHumanoid()
			local peakH = getJumpPeak(hum)
			local usablePeak = peakH * 0.78
			local dropY = fromPos.Y - toPos.Y
			if dropY < 6 then
				return false
			end
			local effDrop = (fromPos.Y + usablePeak) - (toPos.Y + 2.2)
			if effDrop < 10 then
				return false
			end
			local horizDist = Vector3.new(toPos.X - fromPos.X, 0, toPos.Z - fromPos.Z).Magnitude
			if horizDist < 32 then
				return false
			end
			local safeRatio = tool.ratio * 0.90
			if horizDist > effDrop * safeRatio then
				return false
			end
			local walkTime = gNav.estimateWalkTime(fromPos, walkPath)
			local glideTime = 0.72 + horizDist / tool.speed
			if glideTime + 1.0 >= walkTime then
				return false
			end
			if not hasOpenHeadroom(fromPos, peakH + 2.5) then
				return false
			end
			if not gNav.isAirCorridorClear(fromPos, toPos, safeRatio, usablePeak) then
				return false
			end
			return true, glideTime, walkTime, tool.name
		end

		function gNav.executeDirectGlide(toPos, stepLabel, glideTime, walkTime, toolName, valleyMode, finalDest, path, stepIdx)
			local hum = getHumanoid()
			local root = getRootPart()
			if not hum or not root or hum.Health == 0 then
				return stepIdx, toPos
			end
			local tool = gNav.getTool()
			local _, tRise = getJumpPeak(hum)
			local launchStartPos = root.Position

			-- If arriving on a launch ledge via a Jump waypoint (e.g. 2528 -> 3292), let feet touch down first
			local initSt = hum:GetState()
			if initSt == Enum.HumanoidStateType.Jumping or initSt == Enum.HumanoidStateType.Freefall then
				local initY = root.Position.Y
				local settleT = os.clock()
				while os.clock() - settleT < 0.45 do
					if state.break1 or hum.Health == 0 then
						break
					end
					local stNow = hum:GetState()
					if stNow ~= Enum.HumanoidStateType.Jumping and stNow ~= Enum.HumanoidStateType.Freefall then
						break
					end
					if root.Position.Y < initY - 2.5 then
						break
					end
					RunService.Heartbeat:Wait()
				end
			end

			-- Steer toward target and jump off the slope/ledge, waiting for true velocity apex (adapts to any JumpPower)
			hum:MoveTo(Vector3.new(toPos.X, root.Position.Y, toPos.Z))
			takeoffJump()
			local apexCap = math.clamp((tRise or 0.26) * 1.10, 0.22, 0.38)
			local riseStart = os.clock()
			while os.clock() - riseStart < apexCap do
				if state.break1 or hum.Health == 0 then
					break
				end
				root = getRootPart()
				if not root then
					break
				end
				hum:MoveTo(Vector3.new(toPos.X, root.Position.Y, toPos.Z))
				local elapsedR = os.clock() - riseStart
				if elapsedR >= 0.16 and (root.AssemblyLinearVelocity.Y <= 4 or hum:GetState() == Enum.HumanoidStateType.Freefall) then
					break
				end
				RunService.Heartbeat:Wait()
			end

			local curDeploy = getRootPart() and getRootPart().Position or toPos
			local activeTarget, hitIdx, isFinalTarget = pickMidAirGlideTarget(curDeploy, toPos, stepIdx, finalDest, path, tool)
			if not hitIdx and finalDest and Vector3.new(toPos.X - finalDest.X, 0, toPos.Z - finalDest.Z).Magnitude <= 4 then
				isFinalTarget = true
			end

			if not state.break1 and hum.Health > 0 then
				hum:MoveTo(Vector3.new(activeTarget.X, curDeploy.Y, activeTarget.Z))
				setGliderState(true)
			end

			local isPrecision = isFinalTarget or valleyMode == true
			local outIdx, outPos = runGlideFlight(activeTarget, hitIdx, isFinalTarget, glideTime + 2.5, finalDest, path, tool, isPrecision, "Glide > ", stepLabel)
			local endRoot = getRootPart()
			local endPos = endRoot and endRoot.Position or nil
			local progXZ = endPos and Vector3.new(endPos.X - launchStartPos.X, 0, endPos.Z - launchStartPos.Z).Magnitude or 0
			local goalXZ = (endPos and outPos) and Vector3.new(outPos.X - endPos.X, 0, outPos.Z - endPos.Z).Magnitude or 999
			if not state.break1 and hum.Health > 0 and (progXZ < 16 or goalXZ > 26) then
				markFailedGlideSpot(launchStartPos)
				markFailedGlideEdge(launchStartPos, outPos or toPos)
				lastValleyGlideAt = os.clock() + 3.5
			else
				lastValleyGlideAt = os.clock()
			end
			return outIdx, outPos
		end

		function gNav.tryAirborneGlideCatch(path, startIdx, finalDest, root, hum)
			if not (cfg and cfg.vars and cfg.vars.glidershortcuts) then
				return nil
			end
			if os.clock() - lastFallCatchAt < 1.2 then
				return nil
			end
			if not root or not hum or hum.Health == 0 then
				return nil
			end
			if hasActiveGlider() then
				return nil
			end
			if hum:GetState() ~= Enum.HumanoidStateType.Freefall then
				return nil
			end
			if root.AssemblyLinearVelocity.Y > -22 then
				return nil
			end
			local cur = root.Position
			if isNearFailedGlideSpot(cur) then
				return nil
			end
			local tool = gNav.getTool()
			if not tool or type(path) ~= "table" or #path == 0 then
				return nil
			end

			local upgPos, upgIdx, upgFinal = pickMidAirGlideTarget(cur, cur, startIdx, finalDest, path, tool)
			if not upgPos or not upgIdx or (not upgFinal and upgIdx < startIdx + 2) then
				return nil
			end
			local dx, dz = upgPos.X - cur.X, upgPos.Z - cur.Z
			local hd = math.sqrt(dx * dx + dz * dz)
			local dropY = cur.Y - upgPos.Y
			if hd < 28 or dropY < 10 then
				return nil
			end

			local subPath = {}
			for j = startIdx, math.min(upgIdx, #path) do
				table.insert(subPath, path[j])
			end
			local walkTime = gNav.estimateWalkTime(cur, subPath)
			local glideTime = 0.35 + hd / tool.speed
			if glideTime + 0.75 >= walkTime then
				return nil
			end

			lastFallCatchAt = os.clock()
			hum:MoveTo(Vector3.new(upgPos.X, cur.Y, upgPos.Z))
			if not setGliderState(true) or not hasActiveGlider() then
				return nil
			end

			local outIdx, outPos = runGlideFlight(upgPos, upgIdx, upgFinal, glideTime + 2.5, finalDest, path, tool, upgFinal, "Air > ", (state and state.navDest) or "Target")
			lastValleyGlideAt = os.clock()
			return outIdx, outPos
		end

		local function getControlsJumpCount()
			local ctrlFn = getControlsJumpFn()
			if ctrlFn and debug and debug.getupvalue then
				local ok, u3 = pcall(debug.getupvalue, ctrlFn, 3)
				if ok and type(u3) == "number" then
					return u3
				end
			end
			return nil
		end

		local function primeCannonJump()
			if hasActiveGlider() then
				return true, true
			end
			local u3Before = getControlsJumpCount()
			if u3Before ~= nil and u3Before >= 1 then
				return true, true
			end
			fireJumpOnce()
			if u3Before == nil then
				-- Upvalue introspection unavailable: tap once only to guarantee zero early double-tap
				return true, false
			end
			local u3After = getControlsJumpCount()
			return (u3After ~= nil and u3After >= 1) or hasActiveGlider(), true
		end

		local function waitForCannonTakeoff(startY, timeout)
			local root = getRootPart()
			local hum = getHumanoid()
			if not root or not hum or hum.Health == 0 then
				return false, false
			end
			if isAirborne(hum) or (root.Position.Y > startY + 2.5) or (root.AssemblyLinearVelocity.Y > 25) then
				return true, true
			end
			local t0 = os.clock()
			while os.clock() - t0 < (timeout or 0.9) do
				if state.break1 or hum.Health == 0 then
					return false, false
				end
				if not RunService.Heartbeat:Wait() then
					return false, false
				end
				root = getRootPart()
				if not root then
					return false, false
				end
				if isAirborne(hum) or (root.Position.Y > startY + 2.5) or (root.AssemblyLinearVelocity.Y > 25) then
					return true, false
				end
			end
			return false, false
		end

		-- V4 60-120Hz real-time recorded launcher arcs (FPS/ping-invariant spatial progress s = dot(cur - pad, land - pad) / |land - pad|^2)
		local launcherArcs = {
			["Red Cannon"] = { padX = -240.38, padZ = 344.91, dx = 316.52, dz = -534.53, len2 = 385907.23, maxDur = 2.95, apexS = 0.791 },
			["Yellow Cannon"] = { padX = 266.96, padZ = -24.58, dx = -382.61, dz = 297.76, len2 = 235051.43, maxDur = 2.65, apexS = 0.446 },
			["Blue Cannon"] = { padX = -286.39, padZ = 21.89, dx = 491.16, dz = 168.18, len2 = 269522.66, maxDur = 2.65, apexS = 0.622 },
			["Slingshot"] = { padX = 78.82, padZ = 148.17, dx = 90.70, dz = -273.04, len2 = 82777.33, maxDur = 2.15, apexS = 0.760 },
		}

		local function getLauncherProgress(toyName, pos)
			local arc = launcherArcs[toyName]
			if not arc or not pos then
				return nil
			end
			return ((pos.X - arc.padX) * arc.dx + (pos.Z - arc.padZ) * arc.dz) / arc.len2
		end

		function gNav.launcherGlide(toyName, promptText, splitTarget, waypoint, maxGlideTime, offset, finalDest, path, stepIdx, opts)
			local rootBefore = getRootPart()
			local startY = rootBefore and rootBefore.Position.Y or 18
			useToyAt(toyName, promptText)

			local tookOff, alreadyAirborne = waitForCannonTakeoff(startY, 1.1)
			if not tookOff then
				return stepIdx, waypoint
			end

			local defaultTarget = offset and (waypoint + offset) or waypoint
			local isPrecision = opts and opts.precision == true
			local tool = gNav.getTool()
			local airStart = os.clock()
			local arc = launcherArcs[toyName]
			local maxDur = (arc and arc.maxDur) or 2.6
			local useSpatial = arc ~= nil and type(splitTarget) == "number" and splitTarget > 0 and splitTarget <= 1.0
			local fallbackWait = math.max(0.18, (tonumber(splitTarget) or 0.8) - (alreadyAirborne and 0.08 or 0))
			local primed = false
			local primeTries = 0
			local lastPrimeAt = 0

			-- Pre-prime Controls jump counter (u3: 0 -> 1) early during launch, then split at exact FPS/ping-invariant spatial progress s
			while true do
				local hum = getHumanoid()
				local root = getRootPart()
				if state.break1 or not hum or not root or hum.Health == 0 then
					return stepIdx, defaultTarget
				end

				local now = os.clock()
				local elapsed = now - airStart
				local flightT = elapsed + (alreadyAirborne and 0.08 or 0)
				local cur = root.Position
				local vel = root.AssemblyLinearVelocity
				local s = useSpatial and getLauncherProgress(toyName, cur) or nil

				-- Pre-prime right after takeoff so the 0.15s Controls debounce finishes before deploy (0ms instant Glider open)
				if tool and not primed and primeTries < 2 and (now - lastPrimeAt >= 0.04) and elapsed >= 0.04 and isAirborne(hum) and cur.Y > startY + 3 then
					primeTries += 1
					lastPrimeAt = now
					local okPrime = primeCannonJump()
					if okPrime then
						primed = true
					end
				end

				if useSpatial then
					if (s >= splitTarget and flightT >= 0.22)
						or s >= 0.92
						or (vel.Y < -115 and cur.Y < defaultTarget.Y + 25)
						or elapsed >= maxDur then
						break
					end
				else
					if elapsed >= fallbackWait or elapsed >= maxDur then
						break
					end
				end

				if not isAirborne(hum) and elapsed > 0.35 then
					break
				end
				if not RunService.Heartbeat:Wait() then
					break
				end
			end

			local curDeploy = getRootPart() and getRootPart().Position or defaultTarget
			local activeTarget, hitIdx, isFinalTarget = pickMidAirGlideTarget(curDeploy, defaultTarget, stepIdx, finalDest, path, tool)
			if hitIdx and stepIdx and hitIdx > stepIdx then
				isPrecision = isFinalTarget
			end

			if tool then
				local humDeploy = getHumanoid()
				if humDeploy and humDeploy.Health > 0 then
					local ddx, ddz = activeTarget.X - curDeploy.X, activeTarget.Z - curDeploy.Z
					local dhd = math.sqrt(ddx * ddx + ddz * ddz)
					if dhd > 1 then
						humDeploy:MoveTo(Vector3.new(curDeploy.X + (ddx / dhd) * math.max(dhd, 35), curDeploy.Y, curDeploy.Z + (ddz / dhd) * math.max(dhd, 35)))
					else
						humDeploy:MoveTo(Vector3.new(activeTarget.X, curDeploy.Y, activeTarget.Z))
					end
				end
				setGliderState(true)
				return runGlideFlight(activeTarget, hitIdx, isFinalTarget, maxGlideTime, finalDest, path, tool, isPrecision, "Cannon > ")
			end

			steerControlledLanding(activeTarget, nil, isPrecision, isFinalTarget)
			return hitIdx, activeTarget
		end

		function gNav.cannonGlide(splitTarget, waypoint, maxGlideTime, offset, finalDest, path, stepIdx, opts)
			return gNav.launcherGlide("Red Cannon", "Fire the Red Cannon", splitTarget, waypoint, maxGlideTime, offset, finalDest, path, stepIdx, opts)
		end

		function gNav.mountainTopCannon(waypoint, finalDest, path, stepIdx)
			local rootBefore = getRootPart()
			local startY = rootBefore and rootBefore.Position.Y or 18
			local isNight = isNightMemoryPath(finalDest, path)
			useToyAt("Red Cannon", "Fire the Red Cannon")

			local tookOff, alreadyAirborne = waitForCannonTakeoff(startY, 1.1)
			if not tookOff then
				return stepIdx, waypoint
			end

			-- Legacy Night Memory Match behavior: land cleanly on Mountain Top with zero Glider interference
			if isNight then
				local airStartN = os.clock()
				local maxWaitN = alreadyAirborne and 3.10 or 3.20
				while os.clock() - airStartN < maxWaitN do
					local hum = getHumanoid()
					if state.break1 or not hum or hum.Health == 0 then
						return stepIdx, waypoint
					end
					if os.clock() - airStartN >= 1.80 and not isAirborne(hum) then
						break
					end
					if not RunService.Heartbeat:Wait() then
						break
					end
				end
				waitForLanding()
				return stepIdx, waypoint
			end

			local tool = gNav.getTool()
			local total = type(path) == "table" and #path or 0
			local wantSkipMountainTop = tool
				and cfg.vars.glidershortcuts
				and finalDest
				and type(stepIdx) == "number"
				and stepIdx < total
				and Vector3.new(finalDest.X - waypoint.X, 0, finalDest.Z - waypoint.Z).Magnitude > 55
			local airStart = os.clock()
			-- V4 real-time Red Cannon arc (Apex Y=249.9 @ s=0.791 / ~1.52s, land Y=175.3 @ s=1.000 / ~2.45s); cap 3.15s covers slow-FPS clients too
			local maxArcWait = 3.15
			local primed = false
			local primeTries = 0
			local lastPrimeAt = 0
			local lastApexCheck = 0

			while os.clock() - airStart < maxArcWait do
				local hum = getHumanoid()
				local root = getRootPart()
				if state.break1 or not hum or not root or hum.Health == 0 then
					return stepIdx, waypoint
				end
				local now = os.clock()
				local elapsed = now - airStart
				local cur = root.Position
				local vel = root.AssemblyLinearVelocity
				local s = getLauncherProgress("Red Cannon", cur) or 0

				if wantSkipMountainTop and not primed and primeTries < 2 and (now - lastPrimeAt >= 0.04) and elapsed >= 0.06 and isAirborne(hum) and cur.Y > startY + 5 then
					primeTries += 1
					lastPrimeAt = now
					local okPrime = primeCannonJump()
					if okPrime then
						primed = true
					end
				end

				-- Right at V4 FPS-invariant apex zone (s=0.72..0.85, Y~248-250): snap Glider open if a clear shot past Mountain Top opens up
				if wantSkipMountainTop and (s >= 0.75 or (s >= 0.65 and vel.Y <= 8)) then
					if s > 0.85 then
						wantSkipMountainTop = false
					elseif now - lastApexCheck >= 0.08 then
						lastApexCheck = now
						local upgPos, upgIdx, upgFinal = pickMidAirGlideTarget(cur, waypoint, stepIdx, finalDest, path, tool)
						if upgPos and upgIdx and upgIdx > stepIdx then
							local udx, udz = upgPos.X - cur.X, upgPos.Z - cur.Z
							local uhd = math.sqrt(udx * udx + udz * udz)
							if uhd > 1 then
								hum:MoveTo(Vector3.new(cur.X + (udx / uhd) * math.max(uhd, 35), cur.Y, cur.Z + (udz / uhd) * math.max(uhd, 35)))
							else
								hum:MoveTo(Vector3.new(upgPos.X, cur.Y, upgPos.Z))
							end
							setGliderState(true)
							return runGlideFlight(upgPos, upgIdx, upgFinal, 6.0, finalDest, path, tool, upgFinal, "Cannon > ")
						end
					end
				end

				-- Final descent onto Mountain Top: steer straight toward our actual Mountain Top goal if close
				if s >= 0.86 then
					local landGoal = waypoint
					if finalDest and Vector3.new(finalDest.X - waypoint.X, 0, finalDest.Z - waypoint.Z).Magnitude <= 65 and math.abs(finalDest.Y - waypoint.Y) <= 15 then
						landGoal = finalDest
					elseif type(path) == "table" and type(stepIdx) == "number" and path[stepIdx + 1] and path[stepIdx + 1].Position then
						local np = path[stepIdx + 1].Position
						if math.abs(np.Y - waypoint.Y) <= 12 then
							landGoal = np
						end
					end
					hum:MoveTo(Vector3.new(landGoal.X, cur.Y, landGoal.Z))
				end

				if (s >= 0.92 or elapsed >= 1.50) and not isAirborne(hum) then
					break
				end
				if not RunService.Heartbeat:Wait() then
					break
				end
			end

			steerControlledLanding(waypoint, nil, false, (type(stepIdx) == "number" and stepIdx >= total))
			return stepIdx, waypoint
		end

		function gNav.simpleCannon(toyName, promptText, waypoint, finalDest, path, stepIdx)
			local rootBefore = getRootPart()
			local startY = rootBefore and rootBefore.Position.Y or 18
			useToyAt(toyName, promptText)

			local tookOff, alreadyAirborne = waitForCannonTakeoff(startY, 1.1)
			if not tookOff then
				return stepIdx, waypoint
			end

			local tool = gNav.getTool()
			local total = type(path) == "table" and #path or 0
			local arc = launcherArcs[toyName]
			local maxArc = (arc and arc.maxDur) or 2.6
			local airStart = os.clock()
			local primed = false
			local primeTries = 0
			local lastPrimeAt = 0
			local lastUpgCheck = 0

			while os.clock() - airStart < maxArc do
				local hum = getHumanoid()
				local root = getRootPart()
				if state.break1 or not hum or not root or hum.Health == 0 then
					return stepIdx, waypoint
				end
				local now = os.clock()
				local elapsed = now - airStart
				local cur = root.Position
				local s = getLauncherProgress(toyName, cur) or 0

				if tool and cfg.vars.glidershortcuts and not primed and primeTries < 2 and (now - lastPrimeAt >= 0.04) and elapsed >= 0.06 and isAirborne(hum) then
					primeTries += 1
					lastPrimeAt = now
					if primeCannonJump() then
						primed = true
					end
				end

				-- Mid-flight dynamic Glider upgrade if we can skip past the default cannon landing directly toward finalDest
				if tool and cfg.vars.glidershortcuts and waypoint and (s >= 0.25 or elapsed >= 0.30) and (now - lastUpgCheck >= 0.12) and type(stepIdx) == "number" and stepIdx < total then
					lastUpgCheck = now
					local upgPos, upgIdx, upgFinal = pickMidAirGlideTarget(cur, waypoint, stepIdx, finalDest, path, tool)
					if upgPos and upgIdx and upgIdx > stepIdx and cur.Y > upgPos.Y + 14 then
						local udx, udz = upgPos.X - cur.X, upgPos.Z - cur.Z
						local uhd = math.sqrt(udx * udx + udz * udz)
						if uhd > 1 then
							hum:MoveTo(Vector3.new(cur.X + (udx / uhd) * math.max(uhd, 35), cur.Y, cur.Z + (udz / uhd) * math.max(uhd, 35)))
						else
							hum:MoveTo(Vector3.new(upgPos.X, cur.Y, upgPos.Z))
						end
						setGliderState(true)
						return runGlideFlight(upgPos, upgIdx, upgFinal, 5.5, finalDest, path, tool, upgFinal, "Cannon > ")
					end
				end

				if (s >= 0.90 or elapsed >= 0.45) and not isAirborne(hum) then
					break
				end
				if not RunService.Heartbeat:Wait() then
					break
				end
			end

			if waypoint then
				steerControlledLanding(waypoint, nil, false, (type(stepIdx) == "number" and stepIdx >= total))
			else
				waitForLanding()
			end
			return stepIdx, waypoint
		end

		function gNav.findHopRun(path, startIdx, root, hum)
			if not (cfg and cfg.vars and cfg.vars.gliderhop) then
				return nil
			end
			if os.clock() - lastHopAt < 0.08 then
				return nil
			end
			if not root or not hum or hum.Health == 0 then
				return nil
			end
			if hum:GetState() ~= Enum.HumanoidStateType.Running then
				return nil
			end
			local tool = gNav.getTool()
			if not tool or tool.name ~= "Glider" then
				return nil
			end
			local ws = hum.WalkSpeed
			if ws <= 0 or ws >= 64 then
				return nil
			end
			local peakH, tRise = getJumpPeak(hum)
			if peakH < 5 then
				return nil
			end

			local cur = root.Position
			local total = #path
			local firstIdx = nil
			local dirX, dirZ = 0, 0
			for j = startIdx, total do
				local wp = path[j]
				if not wp or (wp.Label or "") ~= "" or not wp.Position then
					return nil
				end
				if wp.Position.Y > cur.Y + 1.5 or wp.Position.Y < cur.Y - 14 then
					return nil
				end
				local dx = wp.Position.X - cur.X
				local dz = wp.Position.Z - cur.Z
				local hd = math.sqrt(dx * dx + dz * dz)
				if hd >= 5 then
					firstIdx = j
					dirX, dirZ = dx / hd, dz / hd
					break
				end
			end
			if not firstIdx then
				return nil
			end

			local endIdx = firstIdx
			local prevPos = cur
			local runDist = 0
			for j = firstIdx, total do
				local wp = path[j]
				if not wp or (wp.Label or "") ~= "" or not wp.Position then
					break
				end
				local pos = wp.Position
				if pos.Y > prevPos.Y + 0.6 or pos.Y < prevPos.Y - 12 then
					break
				end
				local sdx = pos.X - prevPos.X
				local sdz = pos.Z - prevPos.Z
				local shd = math.sqrt(sdx * sdx + sdz * sdz)
				if shd > 2 then
					local dot = (sdx * dirX + sdz * dirZ) / shd
					if dot < 0.85 then
						break
					end
				end
				local rdx = pos.X - cur.X
				local rdz = pos.Z - cur.Z
				local proj = rdx * dirX + rdz * dirZ
				local perp = math.abs(rdx * dirZ - rdz * dirX)
				if proj < runDist - 1 or perp > 6.5 then
					break
				end
				endIdx = j
				runDist = proj
				prevPos = pos
				if runDist >= 90 then
					break
				end
			end

			-- Leave buffer before any special waypoint (Jump / Glide / Cannon) OR steep climb/ladder right after this straight run
			if endIdx < total and endIdx > firstIdx then
				local nxtWp = path[endIdx + 1]
				local curEndPos = path[endIdx].Position
				local isSpecialNext = (nxtWp.Label or "") ~= ""
				local isClimbNext = nxtWp.Position and curEndPos and (nxtWp.Position.Y - curEndPos.Y) > 5
				if isSpecialNext or isClimbNext then
					endIdx -= 1
					local pEnd = path[endIdx].Position
					runDist = (pEnd.X - cur.X) * dirX + (pEnd.Z - cur.Z) * dirZ
				end
			end

			if runDist < 32 then
				return nil
			end

			-- Raycast along the ACTUAL chord vector (cur -> targetPos), not just the first segment's tangent
			local targetPos = path[endIdx].Position
			local fdx, fdz = targetPos.X - cur.X, targetPos.Z - cur.Z
			local fhd = math.sqrt(fdx * fdx + fdz * fdz)
			if fhd < 32 then
				return nil
			end
			local fDirX, fDirZ = fdx / fhd, fdz / fhd

			-- Never Glider-Hop near Bee Gates (narrow walkways + gate arches cause wall collisions / cliff falls)
			local gatesFolder = workspace:FindFirstChild("Gates")
			if gatesFolder then
				local midHop = cur + Vector3.new(fDirX * 14, 0, fDirZ * 14)
				for _, g in ipairs(gatesFolder:GetChildren()) do
					local gPos = nil
					if g:IsA("BasePart") then
						gPos = g.Position
					elseif g:IsA("Model") then
						local p = g.PrimaryPart or g:FindFirstChild("Door") or g:FindFirstChildOfClass("BasePart")
						gPos = p and p.Position or nil
					end
					if gPos then
						local d0 = Vector3.new(gPos.X - cur.X, 0, gPos.Z - cur.Z).Magnitude
						local d1 = Vector3.new(gPos.X - midHop.X, 0, gPos.Z - midHop.Z).Magnitude
						if (d0 < 20 or d1 < 20) and math.abs(gPos.Y - cur.Y) < 18 then
							return nil
						end
					end
				end
			end

			-- Effective speed accounts for gentle downhill slope (more airtime at 70 st/s!)
			local totalDrop = math.max(0, cur.Y - targetPos.Y)
			local dropPerHop = math.min(totalDrop, (26 / math.max(26, fhd)) * totalDrop)
			local tGlide = (peakH + dropPerHop) / 24.0
			local vEff = (ws * tRise + 68 * tGlide) / (tRise + tGlide + 0.06)
			if vEff <= ws * 1.10 then
				return nil
			end

			local rayParams = makeObstacleRayParams()

			-- 1. Headroom check at takeoff AND 10 st ahead (55 st blocks indoor hops in Red HQ / Blue HQ / caves, awnings, overhangs)
			local headroomH = math.max(55, peakH + 3.5)
			if not hasOpenHeadroom(cur, headroomH, rayParams) then
				return nil
			end
			if not hasOpenHeadroom(cur + Vector3.new(fDirX * 10, 0, fDirZ * 10), headroomH, rayParams) then
				return nil
			end

			-- 2. Forward low, mid, full-apex, and +-2.8 st shoulder clearance along actual flight vector
			local probeDist = math.min(fhd - 3, 38)
			local fwdVec = Vector3.new(fDirX * probeDist, 0, fDirZ * probeDist)
			local lowVec = Vector3.new(fDirX * math.min(fhd - 2, 18), 0, fDirZ * math.min(fhd - 2, 18))
			local sx, sz = -fDirZ * 2.8, fDirX * 2.8
			if workspace:Raycast(cur + Vector3.new(0, 1.8, 0), lowVec, rayParams) then
				return nil
			end
			if workspace:Raycast(cur + Vector3.new(0, 3.2, 0), fwdVec, rayParams) then
				return nil
			end
			if workspace:Raycast(cur + Vector3.new(0, peakH * 0.65 + 2.0, 0), fwdVec, rayParams) then
				return nil
			end
			if workspace:Raycast(cur + Vector3.new(0, peakH + 1.5, 0), fwdVec, rayParams) then
				return nil
			end
			if workspace:Raycast(cur + Vector3.new(sx, peakH * 0.55 + 2.0, sz), fwdVec, rayParams) then
				return nil
			end
			if workspace:Raycast(cur + Vector3.new(-sx, peakH * 0.55 + 2.0, -sz), fwdVec, rayParams) then
				return nil
			end

			-- 3. Continuous wide flat floor ahead (prevents hopping on narrow elevated walkways/ledges or near cliff drop-offs)
			for _, dStep in ipairs({ 10, 20, math.min(fhd - 4, 30) }) do
				local fp = cur + Vector3.new(fDirX * dStep, 4, fDirZ * dStep)
				local fRes = workspace:Raycast(fp, Vector3.new(0, -14, 0), rayParams)
				if not fRes or fRes.Normal.Y < 0.55 then
					return nil
				end
			end
			local sideX, sideZ = -fDirZ * 4.5, fDirX * 4.5
			local midP = cur + Vector3.new(fDirX * 12, 4, fDirZ * 12)
			if not workspace:Raycast(midP + Vector3.new(sideX, 0, sideZ), Vector3.new(0, -12, 0), rayParams)
				or not workspace:Raycast(midP - Vector3.new(sideX, 0, sideZ), Vector3.new(0, -12, 0), rayParams) then
				return nil
			end

			return targetPos, endIdx, tRise, fDirX, fDirZ
		end

		function gNav.executeGliderHop(targetPos, tRise, startIdx, endIdx, path, dirX, dirZ)
			local hum = getHumanoid()
			local root = getRootPart()
			if not hum or not root or hum.Health == 0 then
				return startIdx
			end

			hum:MoveTo(Vector3.new(targetPos.X, root.Position.Y, targetPos.Z))
			takeoffJump()

			-- Wait for true physics jump apex (adapts automatically to Gummy Boots / Bear Morph high JumpPower!)
			local riseCap = math.clamp((tRise or 0.28) * 1.15, 0.22, 0.42)
			local riseStart = os.clock()
			while os.clock() - riseStart < riseCap do
				if state.break1 or hum.Health == 0 then
					break
				end
				root = getRootPart()
				if not root then
					break
				end
				hum:MoveTo(Vector3.new(targetPos.X, root.Position.Y, targetPos.Z))
				local elapsedR = os.clock() - riseStart
				if elapsedR >= 0.16 and (root.AssemblyLinearVelocity.Y <= 4 or hum:GetState() == Enum.HumanoidStateType.Freefall) then
					break
				end
				RunService.Heartbeat:Wait()
			end

			if not state.break1 and hum.Health > 0 then
				setGliderState(true)
			end

			local hopStart = os.clock()
			local lastPos = root.Position
			local lastCheck = hopStart
			local hopBlocked = false
			while os.clock() - hopStart < 1.85 do
				if state.break1 or hum.Health == 0 then
					break
				end
				if not RunService.Heartbeat:Wait() then
					break
				end
				root = getRootPart()
				if not root then
					break
				end
				local cur = root.Position
				local dx, dz = targetPos.X - cur.X, targetPos.Z - cur.Z
				local hd = math.sqrt(dx * dx + dz * dz)
				if hd > 14 then
					local inv = 1 / hd
					hum:MoveTo(Vector3.new(cur.X + dx * inv * math.max(hd, 25), cur.Y, cur.Z + dz * inv * math.max(hd, 25)))
				else
					hum:MoveTo(Vector3.new(targetPos.X, cur.Y, targetPos.Z))
				end
				if hd <= 7.5 then
					setGliderState(false)
					break
				end
				local st = hum:GetState()
				if not hasActiveGlider() and st ~= Enum.HumanoidStateType.Freefall and st ~= Enum.HumanoidStateType.Jumping and os.clock() - hopStart > 0.14 then
					break
				end
				if os.clock() - lastCheck >= 0.40 then
					local moved = Vector3.new(cur.X - lastPos.X, 0, cur.Z - lastPos.Z).Magnitude
					lastPos = cur
					lastCheck = os.clock()
					if moved < 2.2 then
						hopBlocked = true
						setGliderState(false)
						break
					end
				end
			end

			setGliderState(false)
			lastHopAt = os.clock() + (hopBlocked and 2.2 or 0)

			-- Advance past any plain-walk waypoints we already flew over so we never backtrack
			local curAfter = root.Position
			local nextIdx = startIdx
			while nextIdx < endIdx do
				local wp = path[nextIdx]
				if not wp or not wp.Position then
					break
				end
				local dx = wp.Position.X - curAfter.X
				local dz = wp.Position.Z - curAfter.Z
				local proj = dx * dirX + dz * dirZ
				local dist = math.sqrt(dx * dx + dz * dz)
				if proj <= 3 or dist <= 9 then
					nextIdx += 1
				else
					break
				end
			end
			return nextIdx
		end
	end
