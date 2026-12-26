	state.gliderNav = {}
	do
		local gNav = state.gliderNav
		local cachedTool, cachedToolAt = nil, 0
		local injectedLinks = {}
		local lastHopAt = 0
		local lastValleyGlideAt = 0
		local cachedCtrlChar, cachedCtrlFn = nil, nil

		-- 35 verified 1-way downhill Glide shortcuts across BSS (works even with Destroy Decorations ON)
		gNav.links = {
			[3257] = { [2510] = "Glide", [2519] = "Glide", [2673] = "Glide" }, -- Red HQ slope -> Strawberry S (clears 3293), Sunflower
			[3261] = { [2510] = "Glide", [3293] = "Glide" }, -- Red HQ ridge -> Strawberry S, Strawberry/Spider ledge
			[3292] = { [2699] = "Glide", [1205] = "Glide" }, -- Strawberry Blue Ramp mid -> Sunflower E / Mushroom (clears Gingerbread House east)
			[3293] = { [2640] = "Glide", [2641] = "Glide", [2625] = "Glide" }, -- Strawberry Blue Ramp top -> Sunflower W/Mid near Rose jump (clears Gingerbread & Red HQ)
			[3265] = { [1867] = "Glide", [1888] = "Glide" }, -- 15-Bee above Rose -> Rose NW/N
			[3279] = { [1891] = "Glide" }, -- Red HQ roof -> Rose center
			[3243] = { [2679] = "Glide" }, -- Rose SE ledge -> Sunflower S / Hive
			[3284] = { [1867] = "Glide" }, -- 15-Bee Ridge -> Rose
			[624]  = { [2428] = "Glide" }, -- Cactus East -> Spider
			[543]  = { [2508] = "Glide" }, -- Cactus South -> Strawberry
			[576]  = { [2524] = "Glide" }, -- Cactus -> Strawberry
			[2991] = { [64] = "Glide", [326] = "Glide" }, -- Pineapple South -> Bamboo, Blue Flower
			[2910] = { [326] = "Glide" }, -- Pineapple South2 -> Blue Flower
			[3077] = { [3000] = "Glide" }, -- Stump West -> Pineapple East
			[661]  = { [326] = "Glide" }, -- Clover North -> Blue Flower
			[3412] = { [570] = "Glide", [576] = "Glide" }, -- Mountain Top West -> Pumpkin, Cactus
			[3414] = { [3077] = "Glide", [2556] = "Glide" }, -- Mountain Top East high rim -> Stump West / Stump NW (clears Pineapple & Stump wall)
			[3417] = { [1727] = "Glide" }, -- Mountain Top East -> Pineapple
			[3174] = { [2428] = "Glide", [64] = "Glide", [1260] = "Glide", [893] = "Glide", [2250] = "Glide" }, -- Mountain Top South -> Spider, Bamboo, Mushroom, Dandelion, Hive
			[3629] = { [1871] = "Glide", [2673] = "Glide" }, -- 35-Zone Cliff -> Rose, Sunflower
			[841]  = { [2250] = "Glide" }, -- Coconut North -> Hive
			[1482] = { [837] = "Glide" }, -- Pepper East -> Coconut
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
			local ws = math.max(18, getHumanoid().WalkSpeed)
			if cachedTool == "Glider" then
				-- Verified from RS.Parachutes.Get("Glider"): Speed=70, Float=-24 (conservative speed=66, ratio=2.85)
				return { name = "Glider", speed = math.max(ws, 66), ratio = 2.85, minDrop = 14 }
			end
			return { name = "Parachute", speed = math.max(ws, 28), ratio = 1.8, minDrop = 16 }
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

		function gNav.isAirCorridorClear(fromPos, toPos, ratio, launchRise)
			local rayParams = RaycastParams.new()
			rayParams.FilterType = Enum.RaycastFilterType.Include
			local filter = {}
			if workspace:FindFirstChild("Map") then
				table.insert(filter, workspace.Map)
			end
			if workspace:FindFirstChild("Gates") then
				table.insert(filter, workspace.Gates)
			end
			if workspace:FindFirstChild("Toys") then
				table.insert(filter, workspace.Toys)
			end
			rayParams.FilterDescendantsInstances = filter
			pcall(function()
				rayParams.RespectCanCollide = true
			end)

			local dx, dz = toPos.X - fromPos.X, toPos.Z - fromPos.Z
			local horizDist = math.sqrt(dx * dx + dz * dz)
			local glideRatio = math.max(1.2, tonumber(ratio) or 2.85)
			local startY = fromPos.Y + (tonumber(launchRise) or 5.5)
			local minY = toPos.Y + 2.5

			-- Sample 6 points along the real linear Glider descent path (upper + lower body rays) to avoid clipping roofs/cliffs/Gift Boxes
			local prevHi, prevLo = nil, nil
			for step = 0, 5 do
				local t = step / 5
				local px = fromPos.X + dx * t
				local pz = fromPos.Z + dz * t
				local py = math.max(minY, startY - (horizDist * t) / glideRatio)
				local ptHi = Vector3.new(px, py, pz)
				local ptLo = Vector3.new(px, math.max(toPos.Y + 1.2, py - 2.4), pz)
				if prevHi then
					local segHi = ptHi - prevHi
					if segHi.Magnitude > 1 and workspace:Raycast(prevHi, segHi, rayParams) then
						return false
					end
					local segLo = ptLo - prevLo
					if segLo.Magnitude > 1 and workspace:Raycast(prevLo, segLo, rayParams) then
						return false
					end
				end
				prevHi, prevLo = ptHi, ptLo
			end
			return true
		end

		function gNav.findValleyGlide(path, startIdx, root, hum)
			if not (cfg and cfg.vars and cfg.vars.glidershortcuts) then
				return nil
			end
			if os.clock() - lastValleyGlideAt < 2.2 then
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

			local g = workspace.Gravity > 0 and workspace.Gravity or 196.2
			local jp = hum.UseJumpPower and hum.JumpPower or math.sqrt(2 * g * math.max(1, hum.JumpHeight))
			local peakH = math.clamp((jp * jp) / (2 * g), 6, 13)
			local usablePeak = peakH * 0.78
			local safeRatio = tool.ratio * 0.90

			local fromPos = root.Position
			local total = #path
			local maxLook = math.min(total, startIdx + 30)
			if maxLook < startIdx + 2 then
				return nil
			end

			local rayParams = RaycastParams.new()
			rayParams.FilterType = Enum.RaycastFilterType.Include
			local filter = {}
			if workspace:FindFirstChild("Map") then
				table.insert(filter, workspace.Map)
			end
			if workspace:FindFirstChild("Gates") then
				table.insert(filter, workspace.Gates)
			end
			if workspace:FindFirstChild("Toys") then
				table.insert(filter, workspace.Toys)
			end
			rayParams.FilterDescendantsInstances = filter
			pcall(function()
				rayParams.RespectCanCollide = true
			end)

			-- Require open headroom above launch spot (don't try valley-gliding inside tunnels/caves)
			if workspace:Raycast(fromPos + Vector3.new(0, 2, 0), Vector3.new(0, peakH + 2.5, 0), rayParams) then
				return nil
			end

			-- Scan farthest reachable landing waypoint first to bridge deep valleys / sunken terrain in one glide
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
				local isHighDrop = dropY >= tool.minDrop
				if not isDeepValley and not isHighDrop then
					continue
				end

				local effDrop = (fromPos.Y + usablePeak) - (targetPos.Y + 2.2)
				if effDrop < 3.0 then
					continue
				end
				if horizDist < (isDeepValley and 20 or 38) or horizDist > effDrop * safeRatio then
					continue
				end

				local walkTime = gNav.estimateWalkTime(fromPos, subPath)
				local glideTime = 0.75 + horizDist / tool.speed
				if glideTime + (isDeepValley and 0.95 or 1.35) >= walkTime then
					continue
				end

				-- Verify solid landing ledge at targetPos and clear 3D descent corridor over the valley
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
			local dropY = fromPos.Y - toPos.Y
			if dropY < tool.minDrop then
				return false
			end
			local horizDist = Vector3.new(toPos.X - fromPos.X, 0, toPos.Z - fromPos.Z).Magnitude
			if horizDist < 45 then
				return false
			end
			if horizDist > (dropY + 7) * tool.ratio then
				return false
			end
			local walkTime = gNav.estimateWalkTime(fromPos, walkPath)
			local glideTime = 0.75 + horizDist / tool.speed
			if glideTime + 1.2 >= walkTime then
				return false
			end
			if not gNav.isAirCorridorClear(fromPos, toPos, tool.ratio) then
				return false
			end
			return true, glideTime, walkTime, tool.name
		end

		function gNav.executeDirectGlide(toPos, stepLabel, glideTime, walkTime, toolName, valleyMode)
			local hum = getHumanoid()
			local root = getRootPart()
			if not hum or not root or hum.Health == 0 then
				return
			end
			logger.log(string.format("Glider (%s%s -> %s): glide ~%.1fs vs walk ~%.1fs", tostring(toolName), valleyMode and " Valley" or "", tostring(stepLabel or "Target"), glideTime, walkTime))
			logger.observe("Glide > " .. tostring(stepLabel or "Target"), math.min(10, glideTime + 2), toPos)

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

			-- Steer toward target and jump immediately off the slope/ledge (works on both Android & PC)
			hum:MoveTo(Vector3.new(toPos.X, root.Position.Y, toPos.Z))
			takeoffJump()
			local riseStart = os.clock()
			while os.clock() - riseStart < 0.26 do
				if state.break1 or hum.Health == 0 then
					break
				end
				hum:MoveTo(Vector3.new(toPos.X, root.Position.Y, toPos.Z))
				if hum:GetState() == Enum.HumanoidStateType.Freefall and os.clock() - riseStart >= 0.16 then
					break
				end
				RunService.Heartbeat:Wait()
			end

			-- Deploy Glider / Parachute at jump apex via Controls JumpRequest fn
			if not state.break1 and hum.Health > 0 then
				local deployed = setGliderState(true)
				if not deployed then
					logger.log("Glider deploy retry pending (state=" .. tostring(hum:GetState().Name) .. ")")
				end
			end

			local startT = os.clock()
			local maxDur = math.min(10, glideTime + 3.5)
			local lastCheckPos = root.Position
			local lastCheckT = startT
			local redeployTried = false

			while os.clock() - startT < maxDur do
				if state.break1 or hum.Health == 0 then
					break
				end
				if not RunService.Heartbeat:Wait() then
					break
				end
				local cur = root.Position
				local horizDist = Vector3.new(toPos.X - cur.X, 0, toPos.Z - cur.Z).Magnitude
				local aboveY = cur.Y - toPos.Y
				hum:MoveTo(Vector3.new(toPos.X, cur.Y, toPos.Z))

				if not redeployTried and not hasActiveGlider() and hum:GetState() == Enum.HumanoidStateType.Freefall and os.clock() - startT > 0.15 and horizDist > 12 and aboveY > 5 then
					redeployTried = true
					setGliderState(true)
				end

				-- Valley-safe landing: never fold Glider prematurely while still mid-chasm over sunken terrain!
				local arriveR = valleyMode and 6.5 or 9
				local stNow = hum:GetState()
				if horizDist <= arriveR then
					setGliderState(false)
					hum:MoveTo(cur)
					break
				end
				if not valleyMode and aboveY <= 2.5 and horizDist <= 18 then
					setGliderState(false)
					hum:MoveTo(cur)
					break
				end
				if aboveY <= -2.5 and stNow ~= Enum.HumanoidStateType.Freefall then
					setGliderState(false)
					break
				end
				if not hasActiveGlider() and stNow ~= Enum.HumanoidStateType.Freefall and os.clock() - startT > 0.65 then
					break
				end
				if os.clock() - lastCheckT >= 0.65 then
					local moved = Vector3.new(cur.X - lastCheckPos.X, 0, cur.Z - lastCheckPos.Z).Magnitude
					lastCheckPos = cur
					lastCheckT = os.clock()
					if moved < 0.8 then
						setGliderState(false)
						break
					end
				end
			end

			setGliderState(false)
			lastValleyGlideAt = os.clock()
			waitForLanding()
			logger.endAction("Glide > ")
		end

		function gNav.cannonGlide(launchWait, waypoint, maxGlideTime, offset)
			useToyAt("Red Cannon", "Fire the Red Cannon")
			task.wait(launchWait)
			local targetPos = offset and (waypoint + offset) or waypoint
			getHumanoid():MoveTo(targetPos)
			if cfg.vars.glidershortcuts then
				setGliderState(true)
			else
				input.pressKey(Enum.KeyCode.Space)
				input.pressKey(Enum.KeyCode.Space)
			end
			if cfg.vars.glidershortcuts and maxGlideTime and maxGlideTime > 0 then
				local gStart = os.clock()
				while os.clock() - gStart < maxGlideTime do
					if state.break1 or getHumanoid().Health == 0 then
						break
					end
					if not RunService.Heartbeat:Wait() then
						break
					end
					local root = getRootPart()
					if root then
						getHumanoid():MoveTo(Vector3.new(targetPos.X, root.Position.Y, targetPos.Z))
						local hd = Vector3.new(targetPos.X - root.Position.X, 0, targetPos.Z - root.Position.Z).Magnitude
						if hd <= 10 then
							break
						end
						if not hasActiveGlider() and getHumanoid():GetState() ~= Enum.HumanoidStateType.Freefall and os.clock() - gStart > 0.6 then
							break
						end
					end
				end
				setGliderState(false)
			else
				if maxGlideTime and maxGlideTime > 0 then
					task.wait(maxGlideTime)
				end
				input.pressKey(Enum.KeyCode.Space)
			end
			getHumanoid():MoveTo(getRootPart().Position)
			waitForLanding()
		end

		function gNav.findHopRun(path, startIdx, root, hum)
			if not (cfg and cfg.vars and cfg.vars.gliderhop) then
				return nil
			end
			if os.clock() - lastHopAt < 0.30 then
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
			if ws <= 0 or ws >= 56 then
				return nil
			end
			local g = workspace.Gravity > 0 and workspace.Gravity or 196.2
			local jp = hum.UseJumpPower and hum.JumpPower or math.sqrt(2 * g * math.max(1, hum.JumpHeight))
			if jp < 35 then
				return nil
			end
			local tRise = jp / g
			local peakH = (jp * jp) / (2 * g)
			local tGlide = peakH / 24.0
			local vEff = (ws * tRise + 66 * tGlide) / (tRise + tGlide + 0.08)
			if vEff <= ws * 1.12 then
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
				if wp.Position.Y > cur.Y + 1.5 or wp.Position.Y < cur.Y - 8 then
					return nil
				end
				local dx = wp.Position.X - cur.X
				local dz = wp.Position.Z - cur.Z
				local hd = math.sqrt(dx * dx + dz * dz)
				if hd >= 6 then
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
				if pos.Y > prevPos.Y + 1.5 or pos.Y < prevPos.Y - 8 then
					break
				end
				local sdx = pos.X - prevPos.X
				local sdz = pos.Z - prevPos.Z
				local shd = math.sqrt(sdx * sdx + sdz * sdz)
				if shd > 2 then
					local dot = (sdx * dirX + sdz * dirZ) / shd
					if dot < 0.90 then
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
				if runDist >= 80 then
					break
				end
			end

			-- Leave buffer before any special waypoint (Jump / Glide / Cannon) right after this straight run
			if endIdx < total and (path[endIdx + 1].Label or "") ~= "" and endIdx > firstIdx then
				endIdx -= 1
				local pEnd = path[endIdx].Position
				runDist = (pEnd.X - cur.X) * dirX + (pEnd.Z - cur.Z) * dirZ
			end

			if runDist < 36 then
				return nil
			end

			local rayParams = RaycastParams.new()
			rayParams.FilterType = Enum.RaycastFilterType.Include
			local filter = {}
			if workspace:FindFirstChild("Map") then
				table.insert(filter, workspace.Map)
			end
			if workspace:FindFirstChild("Gates") then
				table.insert(filter, workspace.Gates)
			end
			if workspace:FindFirstChild("Toys") then
				table.insert(filter, workspace.Toys)
			end
			rayParams.FilterDescendantsInstances = filter
			pcall(function()
				rayParams.RespectCanCollide = true
			end)

			-- 1. Headroom check (avoid caves/tunnels/roofs)
			if workspace:Raycast(cur + Vector3.new(0, 2, 0), Vector3.new(0, peakH + 3.5, 0), rayParams) then
				return nil
			end

			-- 2. Forward low & apex air-corridor clearance
			local probeDist = math.min(runDist - 4, 34)
			local fwdVec = Vector3.new(dirX * probeDist, 0, dirZ * probeDist)
			if workspace:Raycast(cur + Vector3.new(0, 3.0, 0), fwdVec, rayParams) then
				return nil
			end
			if workspace:Raycast(cur + Vector3.new(0, peakH * 0.7 + 2.0, 0), fwdVec, rayParams) then
				return nil
			end

			-- 3. Solid landing floor ahead (avoid cliffs/pits)
			local floorProbe = cur + Vector3.new(dirX * math.min(runDist - 6, 28), 6, dirZ * math.min(runDist - 6, 28))
			if not workspace:Raycast(floorProbe, Vector3.new(0, -18, 0), rayParams) then
				return nil
			end

			return path[endIdx].Position, endIdx, tRise, dirX, dirZ
		end

		function gNav.executeGliderHop(targetPos, tRise, startIdx, endIdx, path, dirX, dirZ)
			local hum = getHumanoid()
			local root = getRootPart()
			if not hum or not root or hum.Health == 0 then
				return startIdx
			end

			hum:MoveTo(Vector3.new(targetPos.X, root.Position.Y, targetPos.Z))
			takeoffJump()

			local riseWait = math.clamp((tRise or 0.28) * 0.85, 0.17, 0.30)
			local riseStart = os.clock()
			while os.clock() - riseStart < riseWait do
				if state.break1 or hum.Health == 0 then
					break
				end
				hum:MoveTo(Vector3.new(targetPos.X, root.Position.Y, targetPos.Z))
				if hum:GetState() == Enum.HumanoidStateType.Freefall and os.clock() - riseStart >= 0.17 then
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
			while os.clock() - hopStart < 1.65 do
				if state.break1 or hum.Health == 0 then
					break
				end
				if not RunService.Heartbeat:Wait() then
					break
				end
				local cur = root.Position
				local hd = Vector3.new(targetPos.X - cur.X, 0, targetPos.Z - cur.Z).Magnitude
				hum:MoveTo(Vector3.new(targetPos.X, cur.Y, targetPos.Z))
				if hd <= 11 then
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
					if moved < 0.8 then
						setGliderState(false)
						break
					end
				end
			end

			setGliderState(false)
			lastHopAt = os.clock()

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
