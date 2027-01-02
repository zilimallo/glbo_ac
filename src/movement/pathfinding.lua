	local lastNavFailPos, lastNavFailAt, navConsecFails = nil, 0, 0

	local redCannonLabels = {
		["Pineapple Patch"] = true, ["Stump Field"] = true, ["Treat Dispenser"] = true,
		["Badge Guild"] = true, ["Cactus Field"] = true, ["Honey Bee"] = true,
		["Mythic Meteor Shower"] = true, ["Pine Tree Forest"] = true, ["Polar Bear"] = true,
		["Pumpkin Patch"] = true, ["Rose Field"] = true, ["20BeeGate"] = true,
		["Bamboo Field"] = true, ["Blue Flower Field"] = true, ["Blue HQ"] = true,
		["Brown Bear"] = true, ["Clover Field"] = true, ["Mountain Top Field"] = true,
		["Spider Field"] = true, ["Star Hall"] = true, ["Strawberry Field"] = true,
	}

	local function getLauncherToyForLabel(lbl)
		if not lbl or lbl == "" then
			return nil
		end
		if redCannonLabels[lbl] then
			return "Red Cannon"
		elseif lbl == "YellowCannon" or lbl:sub(1, 3) == "YC_" then
			return "Yellow Cannon"
		elseif lbl == "BlueCannon" or lbl:sub(1, 3) == "BC_" then
			return "Blue Cannon"
		elseif lbl == "Slingshot" or lbl:sub(1, 3) == "SL_" then
			return "Slingshot"
		end
		return nil
	end

	local function recordBlockedNavNode(pos)
		if not pos then
			return
		end
		state.blockedNavNodes = state.blockedNavNodes or {}
		local nowC = os.clock()
		for i = #state.blockedNavNodes, 1, -1 do
			if nowC >= state.blockedNavNodes[i].untilT then
				table.remove(state.blockedNavNodes, i)
			end
		end
		table.insert(state.blockedNavNodes, { pos = pos, untilT = nowC + 18 })
	end

	local function travelTo(to, stepLabel)
		if getHumanoid().Health == 0 then
			error("return", 0)
		end

		local dest = logger.resolveDest and logger.resolveDest(to, stepLabel) or tostring(stepLabel or "Target")
		if logger.setNav then
			logger.setNav(dest, to, nil, false)
		end

		waitForLanding()
		state.break1 = nil
		local cannon = cfg.vars.cannon
		local isNightRoute = (stepLabel == "Night Memory Match")
			or (dest == "Night Memory Match")
			or (typeof(to) == "Vector3" and (to - Vector3.new(-17.5, 306.5, -270)).Magnitude <= 28)
		local path = findPath(getRootPart().Position, to, cannon, nil, nil, isNightRoute, isNightRoute)
		if not isNightRoute and path then
			for i = 1, #path do
				if path[i] and path[i].Label == "Night" then
					isNightRoute = true
					break
				end
			end
		end

		if not isNightRoute and cfg.vars.glidershortcuts and path and state.gliderNav then
			local okGlide, gTime, wTime, toolName = state.gliderNav.shouldGlideDirect(getRootPart().Position, to, path)
			if okGlide then
				state.gliderNav.executeDirectGlide(to, dest, gTime, wTime, toolName, false, to, path, 1)
				if state.break1 or getHumanoid().Health == 0 then
					if logger.clearNav then logger.clearNav() end
					return
				end
				if distanceTo(to) <= 10 then
					if logger.clearNav then logger.clearNav() end
					return
				end
				path = findPath(getRootPart().Position, to, cannon)
			end
		end

		if not path and distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9 then
			if logger.clearNav then logger.clearNav() end
			logger.warn("No path found", stepLabel and "(" .. stepLabel .. ")" or nil)
			getHumanoid().Health = 0
			localPlayer.CharacterAdded:Wait()
			task.wait(1)
			error("return", 0)
		elseif not path then
			if logger.clearNav then logger.clearNav() end
			logger.warn("No path found", stepLabel and "(" .. stepLabel .. ")" or nil)
			task.wait(1)
			error("return", 0)
		end

		local totalSteps = #path
		local stepIdx = 1
		local lastMidGlideAt = 0
		local travelStart = os.clock()
		local replanCount = 0

		local function tryReplanFrom(pos)
			replanCount += 1
			if replanCount > 6 then
				return false
			end
			-- After 3 replans in one trip, disable A* Glide links on the replan so we walk cleanly on foot
			local newPath = findPath(pos, to, cannon, nil, nil, isNightRoute or replanCount >= 3, isNightRoute)
			if newPath and #newPath > 0 then
				path = newPath
				totalSteps = #path
				stepIdx = 1
				return true
			end
			return false
		end

		while stepIdx <= totalSteps do
			local waypoint = path[stepIdx]
			if not (not state.break1 and getHumanoid().Health ~= 0) then
				break
			end
			if os.clock() - travelStart > 90 then
				logger.warn("travelTo timeout (>90s) — aborting stuck route")
				stopMovement()
				break
			end

			if logger.setNav then
				logger.setNav(dest, to, string.format("[%d/%d]", stepIdx, totalSteps), false)
			end

			if not (waypoint.Label == "" or waypoint.Label == "Jump" or waypoint.Label == "Jump1") then
				local landedIdx, landedPos = handlers[waypoint.Label](waypoint.Position, to, path, stepIdx)
				if state.break1 or getHumanoid().Health == 0 then
					break
				end
				if distanceTo(to) <= 10 then
					break
				end
				if landedPos then
					local curAfter = getRootPart() and getRootPart().Position or nil
					local effIdx = type(landedIdx) == "number" and landedIdx or stepIdx
					if curAfter then
						local dXZ = Vector3.new(landedPos.X - curAfter.X, 0, landedPos.Z - curAfter.Z).Magnitude
						local dY = math.abs(curAfter.Y - landedPos.Y)
						if effIdx > stepIdx then
							if dXZ <= 18 and dY <= 10 then
								stepIdx = effIdx >= totalSteps and totalSteps or (effIdx + 1)
								continue
							end
							if tryReplanFrom(curAfter) then
								continue
							end
						elseif dXZ > 28 or dY > 12 then
							if tryReplanFrom(curAfter) then
								continue
							end
							stopMovement()
							break
						end
					end
				end
				stepIdx += 1
				continue
			end

			-- Mid-Path Cliff & Downhill Direct Glide: when walking out to a ledge/slope overlooking the destination, glide straight there
			if not isNightRoute and waypoint.Label == "" and cfg.vars.glidershortcuts and state.gliderNav and (os.clock() - lastMidGlideAt >= 1.5) then
				local curMid = getRootPart() and getRootPart().Position or nil
				local midHum = getHumanoid()
				if curMid and midHum and midHum:GetState() == Enum.HumanoidStateType.Running and (curMid.Y - to.Y) >= 6 then
					local remPath = {}
					for j = stepIdx, totalSteps do
						table.insert(remPath, path[j])
					end
					local okMid, gT, wT, tName = state.gliderNav.shouldGlideDirect(curMid, to, remPath)
					if okMid then
						lastMidGlideAt = os.clock()
						state.gliderNav.executeDirectGlide(to, dest, gT, wT, tName, false, to, path, stepIdx)
						if state.break1 or getHumanoid().Health == 0 then
							break
						end
						if distanceTo(to) <= 10 then
							break
						end
						if tryReplanFrom(getRootPart().Position) then
							continue
						end
					end
				end
			end

			-- Mid-Path Valley / Chasm / Downhill Glider: glide straight over deep valleys, sunken terrain, or slopes to a later waypoint
			if not isNightRoute and waypoint.Label == "" and cfg.vars.glidershortcuts and state.gliderNav and state.gliderNav.findValleyGlide then
				local vTarget, vEndIdx, vGlideT, vWalkT, vTool, vIsValley = state.gliderNav.findValleyGlide(path, stepIdx, getRootPart(), getHumanoid())
				if vTarget then
					if logger.setNav then
						logger.setNav(dest, to, string.format("[%d/%d] %s", stepIdx, totalSteps, vIsValley and "Valley" or "Glide"), false)
					end
					local vHitIdx, vHitPos = state.gliderNav.executeDirectGlide(vTarget, dest, vGlideT, vWalkT, vTool, vIsValley, to, path, vEndIdx)
					if state.break1 or getHumanoid().Health == 0 then
						break
					end
					if distanceTo(to) <= 10 then
						break
					end
					local curAfterV = getRootPart() and getRootPart().Position or nil
					local effVIdx = type(vHitIdx) == "number" and vHitIdx or vEndIdx
					local effVPos = vHitPos or vTarget
					if curAfterV then
						local dArrXZ = Vector3.new(effVPos.X - curAfterV.X, 0, effVPos.Z - curAfterV.Z).Magnitude
						if dArrXZ <= 18 and math.abs(curAfterV.Y - effVPos.Y) <= 10 then
							stepIdx = effVIdx >= totalSteps and totalSteps or (effVIdx + 1)
							continue
						end
						if tryReplanFrom(curAfterV) then
							continue
						end
					end
				end
			end

			if not isNightRoute and waypoint.Label == "" and cfg.vars.gliderhop and state.gliderNav and state.gliderNav.findHopRun then
				local hopTarget, hopEndIdx, hopRise, hdx, hdz = state.gliderNav.findHopRun(path, stepIdx, getRootPart(), getHumanoid())
				if hopTarget then
					if logger.setNav then
						logger.setNav(dest, to, string.format("[%d/%d] Hop", stepIdx, totalSteps), false)
					end
					local nextIdx = state.gliderNav.executeGliderHop(hopTarget, hopRise, stepIdx, hopEndIdx, path, hdx, hdz)
					if nextIdx > stepIdx then
						stepIdx = nextIdx
						continue
					end
				end
			end

			local position2 = getRootPart().Position
			local stuckTime = 0

			if not (waypoint.Label ~= "Jump1" or not (getHumanoid().WalkSpeed > 55)) then
				task.wait(0.1)
			end

			if waypoint.Label == "Jump" or waypoint.Label == "Jump1" then
				local now = os.clock()
				local jRoot = getRootPart()
				local jLastPos = jRoot and jRoot.Position or nil
				local jStillSince = nil

				while distanceTo(waypoint.Position, true) > 4 do
					local jHum = getHumanoid()
					if not jHum or jHum.Health == 0 or state.break1 then
						break
					end
					local jSt = jHum:GetState()
					local jHasPara = localPlayer.Character and (localPlayer.Character:FindFirstChild("Glider") or localPlayer.Character:FindFirstChild("Parachute")) ~= nil
					local jAir = jHum.Jump
						or jSt == Enum.HumanoidStateType.Freefall
						or jSt == Enum.HumanoidStateType.Landed
						or jHasPara
					if not jAir or os.clock() - now >= 4 then
						break
					end
					jRoot = getRootPart()
					if jRoot and jLastPos and not jHasPara then
						if (jRoot.Position - jLastPos).Magnitude < 0.25 and jRoot.AssemblyLinearVelocity.Magnitude < 1.8 then
							jStillSince = jStillSince or os.clock()
							if os.clock() - jStillSince >= 0.45 then
								break
							end
						else
							jLastPos = jRoot.Position
							jStillSince = nil
						end
					end
					RunService.Heartbeat:Wait()
				end

				local curJ = getRootPart() and getRootPart().Position or position2
				local needMeshJump = (waypoint.Position.Y - curJ.Y) > 1.0
				if not needMeshJump and distanceTo(waypoint.Position, true) > 4 then
					-- Only jump on flat "Jump" mesh edges if there is an actual gap or vertical obstacle ahead
					local jTo = Vector3.new(waypoint.Position.X - curJ.X, 0, waypoint.Position.Z - curJ.Z)
					local jDist = jTo.Magnitude
					local jRp = RaycastParams.new()
					jRp.FilterType = Enum.RaycastFilterType.Exclude
					jRp.RespectCanCollide = true
					local jRootPart = getRootPart()
					if jRootPart then
						pcall(function() jRp.CollisionGroup = jRootPart.CollisionGroup end)
					end
					local jEx = {}
					local jPlrs = getService("Players")
					if jPlrs then
						for _, pl in ipairs(jPlrs:GetPlayers()) do
							if pl.Character then table.insert(jEx, pl.Character) end
						end
					elseif localPlayer and localPlayer.Character then
						table.insert(jEx, localPlayer.Character)
					end
					local jCubs = workspace:FindFirstChild("Cubs")
					if jCubs then table.insert(jEx, jCubs) end
					jRp.FilterDescendantsInstances = jEx
					local obsHit = jDist > 1 and workspace:Raycast(Vector3.new(curJ.X, curJ.Y - 0.35, curJ.Z), jTo.Unit * math.min(jDist, 14), jRp) or nil
					local hasVertObs = obsHit ~= nil and math.abs(obsHit.Normal.Y) < 0.38
					local f1 = workspace:Raycast(curJ:Lerp(waypoint.Position, 0.35) + Vector3.new(0, 2, 0), Vector3.new(0, -6.5, 0), jRp)
					local f2 = workspace:Raycast(curJ:Lerp(waypoint.Position, 0.70) + Vector3.new(0, 2, 0), Vector3.new(0, -6.5, 0), jRp)
					needMeshJump = hasVertObs or (f1 == nil) or (f2 == nil)
				end
				if needMeshJump then
					disableJumpRequests()
				end
			end

			local hum = getHumanoid()
			-- Look up to 2 steps ahead for a Cannon/Slingshot launch: if already standing on its open Platform circle, fire immediately (0s delay, no wheel snagging!)
			local nextStepLbl = stepIdx < totalSteps and path[stepIdx + 1].Label or nil
			local upcomingLauncher, launcherStepIdx = nil, nil
			if waypoint.Label == "" then
				local l1 = getLauncherToyForLabel(nextStepLbl)
				if l1 then
					upcomingLauncher, launcherStepIdx = l1, stepIdx + 1
				elseif (nextStepLbl or "") == "" and (stepIdx + 2) <= totalSteps then
					local l2 = getLauncherToyForLabel(path[stepIdx + 2].Label)
					if l2 then
						upcomingLauncher, launcherStepIdx = l2, stepIdx + 2
					end
				end
			end
			local walkGoalPos = waypoint.Position
			if upcomingLauncher then
				local lToy = workspace.Toys and workspace.Toys:FindFirstChild(upcomingLauncher)
				local lPlat = lToy and lToy:FindFirstChild("Platform")
				if lPlat and lPlat:IsA("BasePart") then
					local pPos = lPlat.Position
					local curL = getRootPart().Position
					local dPadXZ = Vector3.new(pPos.X - curL.X, 0, pPos.Z - curL.Z).Magnitude
					if dPadXZ <= 10.5 and math.abs(pPos.Y - curL.Y) <= 6.5 then
						stepIdx = launcherStepIdx
						continue
					end
					if Vector3.new(pPos.X - waypoint.Position.X, 0, pPos.Z - waypoint.Position.Z).Magnitude <= 22 then
						walkGoalPos = Vector3.new(pPos.X, pPos.Y + 2, pPos.Z)
					end
				end
			end
			hum:MoveTo(walkGoalPos)
			local startY = position2.Y
			local nextWp = (stepIdx < totalSteps and (path[stepIdx + 1].Label or "") == "") and path[stepIdx + 1].Position or nil
			local edgeStart = (stepIdx > 1 and path[stepIdx - 1] and path[stepIdx - 1].Position) or position2
			local edgeDx = walkGoalPos.X - edgeStart.X
			local edgeDz = walkGoalPos.Z - edgeStart.Z
			local edgeDxz = math.sqrt(edgeDx * edgeDx + edgeDz * edgeDz)
			local edgeDy = walkGoalPos.Y - edgeStart.Y
			local isPlainWalk = (not isNightRoute and not upcomingLauncher and waypoint.Label == "")
			-- Only classify as ladder climb when the actual navmesh edge is a steep ladder (dY 6..30, dXZ <= 30, slope >= 0.55) AND player starts near its base (never when fallen below a ramp/upper floor!)
			local isLadderClimb = isPlainWalk
				and edgeDy >= 6 and edgeDy <= 30 and edgeDxz <= 30
				and (edgeDy / math.max(edgeDxz, 1)) >= 0.55
				and math.abs(startY - edgeStart.Y) <= 6.5
			if isLadderClimb and logger.setNav then
				logger.setNav(dest, to, string.format("[%d/%d] Climb", stepIdx, totalSteps), false)
			end
			local progressPos = getRootPart().Position
			local progressT = os.clock()
			local lastClimbRefresh = progressT
			local lowerFloorSince = nil
			local fellReplan = false
			local escapeAttempts = 0
			local escPrefSide = 1
			local caughtAirIdx, caughtAirPos = nil, nil
			local arriveTol = upcomingLauncher and 8.5
				or (isLadderClimb and 3.0)
				or ((isNightRoute and (nextStepLbl == "Night" or waypoint.Position.Y >= 225)) and 1.6)
				or ((isPlainWalk and nextWp ~= nil) and math.clamp(4.0 + (hum.WalkSpeed - 32) * 0.08, 4.0, 6.8))
				or 4
			local nightCheckPos = getRootPart().Position
			local nightCheckT = os.clock()
			local navRayParams = nil
			local lastObsProbe = 0
			local lastObsHop = 0
			local detourUntil = 0
			local detourSide = 0
			local detourCommitUntil = 0

			local function hasArrivedWalkGoal()
				local r = getRootPart()
				if not r then
					return true
				end
				local p = r.Position
				local dXZ = Vector3.new(walkGoalPos.X - p.X, 0, walkGoalPos.Z - p.Z).Magnitude
				if isLadderClimb then
					return dXZ <= 3.0 and p.Y >= walkGoalPos.Y - 3.5
				end
				if dXZ > arriveTol then
					return false
				end
				-- Never declare arrival while walking far underneath an upper-floor/ramp waypoint
				if p.Y < walkGoalPos.Y - 10 then
					return false
				end
				if hum:GetState() == Enum.HumanoidStateType.Climbing and walkGoalPos.Y > p.Y + 3.5 then
					return false
				end
				return true
			end

			local function getNavRayParams()
				if navRayParams then
					return navRayParams
				end
				local rp = RaycastParams.new()
				rp.FilterType = Enum.RaycastFilterType.Exclude
				rp.RespectCanCollide = true
				local rPart = getRootPart()
				if rPart then
					pcall(function()
						rp.CollisionGroup = rPart.CollisionGroup
					end)
				end
				local ex = {}
				local playersSvc = getService("Players")
				if playersSvc then
					for _, pl in ipairs(playersSvc:GetPlayers()) do
						if pl.Character then
							table.insert(ex, pl.Character)
						end
					end
				elseif localPlayer and localPlayer.Character then
					table.insert(ex, localPlayer.Character)
				end
				for _, fname in ipairs({ "Collectibles", "Particles", "Monsters", "Balloons", "Bees", "Cubs", "FlowerZones", "Flowers", "NPCs", "HiveComboBorders", "PlayerFlames", "PlayerRunes" }) do
					local f = workspace:FindFirstChild(fname)
					if f then table.insert(ex, f) end
				end
				rp.FilterDescendantsInstances = ex
				navRayParams = rp
				return rp
			end

			local function probeOpenSide(curP, fDir, rp, rayLen)
				local kneeO = Vector3.new(curP.X, curP.Y - 1.0, curP.Z)
				local bestDir, bestClear, bestSide = nil, -1, 1
				local angles = { { 35, 1 }, { -35, -1 }, { 68, 1 }, { -68, -1 } }
				local nowT = os.clock()
				for _, ang in ipairs(angles) do
					local rad = math.rad(ang[1])
					local cs, sn = math.cos(rad), math.sin(rad)
					local wDir = Vector3.new(fDir.X * cs - fDir.Z * sn, 0, fDir.X * sn + fDir.Z * cs)
					local wHit = workspace:Raycast(kneeO, wDir * rayLen, rp)
					local clr = wHit and wHit.Distance or rayLen
					local sc = clr + (math.abs(ang[1]) < 50 and 1.5 or 0)
					if nowT < detourCommitUntil and ang[2] == detourSide then
						sc += 2.5
					end
					if sc > bestClear then
						bestClear = sc
						bestDir = wDir
						bestSide = ang[2]
					end
				end
				return bestDir, bestClear, bestSide
			end

			while not hasArrivedWalkGoal() do
				local dt = RunService.Heartbeat:Wait()
				if not dt or state.break1 or hum.Health == 0 then
					break
				end

				-- Legacy-safe walk loop on Night Memory Match route (FPS-independent 0.35s stuck check, no Glider catch, no slope-skip, no sidestepping off floating Moon Platforms)
				if isNightRoute then
					local curNight = getRootPart().Position
					if os.clock() - nightCheckT >= 0.35 then
						if (curNight - nightCheckPos).Magnitude < 0.5 then
							stopMovement()
							return
						end
						nightCheckPos = curNight
						nightCheckT = os.clock()
					end
					position2 = curNight
					continue
				end

				local curNow = getRootPart().Position
				local curHumSt = hum:GetState()
				local isClimbingNow = curHumSt == Enum.HumanoidStateType.Climbing
				local climbingStep = isLadderClimb or (isClimbingNow and walkGoalPos.Y > curNow.Y + 2)

				-- Fall-to-Glide Catch: only catch true cliff/ledge drops during normal walking (never during ladder climbs, Jump/Jump1 climbs, or stuck-escape wall hops)
				if not climbingStep and waypoint.Label == "" and escapeAttempts == 0 and cfg.vars.glidershortcuts and state.gliderNav and state.gliderNav.tryAirborneGlideCatch and curHumSt == Enum.HumanoidStateType.Freefall then
					local cIdx, cPos = state.gliderNav.tryAirborneGlideCatch(path, stepIdx, to, getRootPart(), hum)
					if cIdx then
						caughtAirIdx, caughtAirPos = cIdx, cPos
						break
					end
				end

				-- If we dropped down past a slope/cliff waypoint and are already closer to the next same-level walk waypoint, advance immediately
				if not climbingStep and nextWp and startY > curNow.Y + 2 and math.abs(nextWp.Y - curNow.Y) <= 6 then
					local dCur = Vector3.new(waypoint.Position.X - curNow.X, 0, waypoint.Position.Z - curNow.Z).Magnitude
					local dNext = Vector3.new(nextWp.X - curNow.X, 0, nextWp.Z - curNow.Z).Magnitude
					if dNext < dCur then
						break
					end
				end

				-- Lower-floor fall recovery: if walking on an upper floor/ramp and dropped >=10st below goal onto ground, replan immediately instead of ramming walls
				if (not isLadderClimb or curNow.Y < edgeStart.Y - 8) and not isClimbingNow and curHumSt == Enum.HumanoidStateType.Running and curNow.Y < walkGoalPos.Y - 10 then
					lowerFloorSince = lowerFloorSince or os.clock()
					if os.clock() - lowerFloorSince >= 0.45 then
						if tryReplanFrom(curNow) then
							fellReplan = true
							break
						end
						lowerFloorSince = os.clock() + 1.5
					end
				else
					lowerFloorSince = nil
				end

				-- Smooth corner-cutting: if we already passed a plain intermediate waypoint at high WalkSpeed and nextWp is clear, advance instead of spinning back
				if isPlainWalk and not climbingStep and nextWp and math.abs(curNow.Y - nextWp.Y) <= 3.5 then
					local toCur = Vector3.new(walkGoalPos.X - curNow.X, 0, walkGoalPos.Z - curNow.Z)
					local dCurXZ = toCur.Magnitude
					if dCurXZ <= 12.5 then
						local wpToNext = Vector3.new(nextWp.X - walkGoalPos.X, 0, nextWp.Z - walkGoalPos.Z)
						if wpToNext.Magnitude > 1 and toCur:Dot(wpToNext) < 0 then
							local toNext = Vector3.new(nextWp.X - curNow.X, 0, nextWp.Z - curNow.Z)
							local rp = getNavRayParams()
							local losLen = math.min(toNext.Magnitude, 24)
							if losLen < 1 or not workspace:Raycast(Vector3.new(curNow.X, curNow.Y - 0.5, curNow.Z), toNext.Unit * losLen, rp) then
								break
							end
						end
					end
				end

				-- Proactive forward obstacle steering: sense REAL vertical obstacles (disabled during ladder climbs so rungs/walls never trigger sideways detours!)
				local nowObs = os.clock()
				if isPlainWalk and not climbingStep and escapeAttempts == 0 and (nowObs - lastObsProbe) >= 0.09 then
					lastObsProbe = nowObs
					local toGoalXZ = Vector3.new(walkGoalPos.X - curNow.X, 0, walkGoalPos.Z - curNow.Z)
					local gDist = toGoalXZ.Magnitude
					if gDist > 4.5 then
						local gDir = toGoalXZ / gDist
						local rp = getNavRayParams()
						-- Probe at waist height (Y - 0.35 ≈ 2.65 st above feet) so ramps, stairs, gate circles & <=1.8 st curbs are ignored
						local waistO = Vector3.new(curNow.X, curNow.Y - 0.35, curNow.Z)
						local fHit = workspace:Raycast(waistO, gDir * math.min(6.5, gDist - 0.5), rp)
						if fHit and math.abs(fHit.Normal.Y) < 0.35 then
							local headO = Vector3.new(curNow.X, curNow.Y + 3.2, curNow.Z)
							local hHit = workspace:Raycast(headO, gDir * math.min(7.5, gDist), rp)
							if not hHit then
								-- True low vertical barrier right in front (<= 3.8 st): only hop if solid ground exists ahead (never leap off narrow walkways!)
								if fHit.Distance <= 3.8 and (nowObs - lastObsHop) >= 1.1 and curHumSt == Enum.HumanoidStateType.Running then
									local landFloor = workspace:Raycast(curNow + gDir * 5.5 + Vector3.new(0, 2.5, 0), Vector3.new(0, -9, 0), rp)
									if landFloor then
										lastObsHop = nowObs
										disableJumpRequests()
									end
								end
								if nowObs >= detourUntil then
									hum:MoveTo(walkGoalPos)
								end
							else
								-- Tall vertical obstacle ahead (wall, Gift Box, pillar, tree): steer smoothly around open side without jumping
								local openDir, openClear, chosenSide = probeOpenSide(curNow, gDir, rp, 13.5)
								if openDir and openClear >= 5.0 then
									detourSide = chosenSide
									detourCommitUntil = nowObs + 0.55
									detourUntil = nowObs + 0.34
									hum:MoveTo(curNow + openDir * 14)
								end
							end
						elseif detourUntil > 0 and nowObs >= detourUntil then
							detourUntil = 0
							hum:MoveTo(walkGoalPos)
						end
					end
				end

				local isAirState = curHumSt == Enum.HumanoidStateType.Jumping or curHumSt == Enum.HumanoidStateType.Freefall
				if (curNow - position2).Magnitude >= 0.1 or isAirState then
					stuckTime = 0
				else
					stuckTime += dt
				end

				if climbingStep and (nowObs - lastClimbRefresh) >= 0.35 then
					lastClimbRefresh = nowObs
					hum:MoveTo(walkGoalPos)
				end

				local noProgress = false
				local progInterval = climbingStep and 1.15 or 0.65
				if os.clock() - progressT >= progInterval then
					-- Measure full 3D progress on ladders so vertical climbing (small dXZ, large dY) never false-triggers stuck escape!
					local moved = climbingStep
						and (curNow - progressPos).Magnitude
						or Vector3.new(curNow.X - progressPos.X, 0, curNow.Z - progressPos.Z).Magnitude
					if moved < 1.8 and not isAirState then
						noProgress = true
					end
					progressPos = curNow
					progressT = os.clock()
				end

				local stuckLimit = climbingStep and 0.75 or 0.38
				if stuckTime > stuckLimit or noProgress then
					escapeAttempts += 1
					stuckTime = 0
					progressPos = curNow
					progressT = os.clock()

					if escapeAttempts == 1 then
						if climbingStep then
							-- Ladder climb attempt 1: stay aligned on ladder center instead of sidestepping off into thin air; gentle hop only if standing at bottom/lip
							if curHumSt == Enum.HumanoidStateType.Running then
								disableJumpRequests()
							end
							hum:MoveTo(walkGoalPos)
						else
							-- Attempt 1: sidestep cleanly around tall walls WITHOUT jumping (prevents bouncing off ledges); only hop real low vertical obstacles
							local toWp = Vector3.new(walkGoalPos.X - curNow.X, 0, walkGoalPos.Z - curNow.Z)
							local dir = toWp.Magnitude > 0.1 and toWp.Unit or Vector3.new(1, 0, 0)
							local rp = getNavRayParams()
							local headBlocked = workspace:Raycast(Vector3.new(curNow.X, curNow.Y + 3.2, curNow.Z), dir * 7.0, rp) ~= nil
							local lowBlocked = workspace:Raycast(Vector3.new(curNow.X, curNow.Y - 0.5, curNow.Z), dir * 5.0, rp)
							if headBlocked then
								local openDir, _, chosenSide = probeOpenSide(curNow, dir, rp, 14)
								escPrefSide = chosenSide
								if openDir then
									hum:MoveTo(curNow + openDir * 12)
									task.wait(0.32)
									if not state.break1 and hum.Health > 0 then
										hum:MoveTo(walkGoalPos)
									end
									progressPos = getRootPart().Position
									progressT = os.clock()
								else
									hum:MoveTo(walkGoalPos)
								end
							elseif lowBlocked and math.abs(lowBlocked.Normal.Y) < 0.40 then
								disableJumpRequests()
								hum:MoveTo(walkGoalPos)
							else
								-- No vertical obstacle blocking us (likely a turn/lip): re-issue MoveTo cleanly without spurious jump
								hum:MoveTo(walkGoalPos)
							end
						end
					elseif escapeAttempts == 2 or escapeAttempts == 3 then
						-- Attempt 2: sidestep without jumping; Attempt 3: sidestep opposite side + hop if truly wedged
						local toWp = Vector3.new(walkGoalPos.X - curNow.X, 0, walkGoalPos.Z - curNow.Z)
						local dir = toWp.Magnitude > 0.1 and toWp.Unit or Vector3.new(1, 0, 0)
						if escapeAttempts == 2 then
							local _, _, chosenSide = probeOpenSide(curNow, dir, getNavRayParams(), 14)
							escPrefSide = chosenSide
						end
						local side = escapeAttempts == 2 and escPrefSide or -escPrefSide
						local perp = Vector3.new(-dir.Z * side, 0, dir.X * side)
						hum:MoveTo(curNow + perp * (escapeAttempts == 2 and 11 or 14) + dir * 3)
						if escapeAttempts == 3 then
							disableJumpRequests()
						end
						task.wait(0.38)
						if not state.break1 and hum.Health > 0 then
							hum:MoveTo(walkGoalPos)
						end
						progressPos = getRootPart().Position
						progressT = os.clock()
					elseif escapeAttempts == 4 then
						-- Attempt 4: back out of tight V-corners (e.g. Gift Box next to awning/wall) and jump
						local toWp = Vector3.new(walkGoalPos.X - curNow.X, 0, walkGoalPos.Z - curNow.Z)
						local dir = toWp.Magnitude > 0.1 and toWp.Unit or Vector3.new(1, 0, 0)
						local perp = Vector3.new(-dir.Z, 0, dir.X)
						hum:MoveTo(curNow - dir * 8 + perp * 10)
						disableJumpRequests()
						task.wait(0.42)
						if not state.break1 and hum.Health > 0 then
							hum:MoveTo(walkGoalPos)
						end
						progressPos = getRootPart().Position
						progressT = os.clock()
					else
						-- Blacklist the unreachable waypoint so next findPath picks a reachable lower/alternate node
						recordBlockedNavNode(waypoint.Position)
						local nowF = os.clock()
						if lastNavFailPos and (curNow - lastNavFailPos).Magnitude <= 14 and (nowF - lastNavFailAt) <= 25 then
							navConsecFails += 1
						else
							navConsecFails = 1
						end
						lastNavFailPos = curNow
						lastNavFailAt = nowF

						if navConsecFails >= 3 then
							navConsecFails = 0
							state.blockedNavNodes = {}
							stopMovement()
							logger.warn("Stuck repeatedly at same spot — resetting character to recover")
							getHumanoid().Health = 0
							localPlayer.CharacterAdded:Wait()
							task.wait(1)
							error("return", 0)
						end

						-- Push outward away from the blocking wall (helps drop off awnings/roofs like Blue HQ onto playable ground)
						local toWp = Vector3.new(waypoint.Position.X - curNow.X, 0, waypoint.Position.Z - curNow.Z)
						local dir = toWp.Magnitude > 0.1 and toWp.Unit or Vector3.new(1, 0, 0)
						hum:MoveTo(curNow - dir * 14)
						disableJumpRequests()
						task.wait(0.45)
						stopMovement()
						return
					end
				end

				position2 = curNow
			end
			if lastNavFailPos and getRootPart() and (getRootPart().Position - lastNavFailPos).Magnitude > 20 then
				navConsecFails = 0
			end
			if fellReplan then
				continue
			end
			if caughtAirIdx then
				if state.break1 or hum.Health == 0 or distanceTo(to) <= 10 then
					break
				end
				local curAfterCatch = getRootPart() and getRootPart().Position or nil
				if curAfterCatch and caughtAirPos then
					local dXZ = Vector3.new(caughtAirPos.X - curAfterCatch.X, 0, caughtAirPos.Z - curAfterCatch.Z).Magnitude
					if dXZ <= 18 and math.abs(curAfterCatch.Y - caughtAirPos.Y) <= 10 then
						stepIdx = caughtAirIdx >= totalSteps and totalSteps or (caughtAirIdx + 1)
						continue
					end
				end
				if tryReplanFrom(getRootPart().Position) then
					continue
				end
			end
			stepIdx += 1
		end
	end

	goTo = function(target, label, gentleTween)
		if distanceTo(target) > 10 then
			state.lastTravelClock = os.clock()
			local dest = logger.resolveDest and logger.resolveDest(target, label) or tostring(label or "Target")
			if logger.setNav then
				logger.setNav(dest, target, nil, true)
			end
			if not state.fasttween then
				state.stopface = true
			else
				if logger.clearNav then logger.clearNav() end
				error("return", 0)
			end

			if UserInputService.MouseIcon == "rbxasset://textures/MouseLockedCursor.png" then
				input.prepareInput()
				input.pressKey(Enum.KeyCode.LeftShift)
			end

			if cfg.vars.movement ~= "Tween" then
				travelTo(target, dest)
			else
				target += Vector3.new(0, 7, 0)
				tweenTo(target, gentleTween)
			end

			if logger.clearNav then logger.clearNav() end
			if distanceTo(target) > 10 then
				error("return", 0)
			else
				state.stopface = nil
			end
		end
	end

	goToField = function()
		if getFieldAt(getRootPart().Position) ~= currentField then
			state.lastTravelClock = os.clock()
			local fieldGoal = position + Vector3.new(0, 0, currentFieldName == "Coconut Field" and -10 or 0)
			local dest = logger.resolveDest and logger.resolveDest(fieldGoal, currentFieldName) or tostring(currentFieldName or "Field")
			if logger.setNav then
				logger.setNav(dest, fieldGoal, nil, true)
			end
			if not state.fasttween then
				state.stopface = true
			else
				if logger.clearNav then logger.clearNav() end
				error("return", 0)
			end

			if UserInputService.MouseIcon == "rbxasset://textures/MouseLockedCursor.png" then
				input.prepareInput()
				input.pressKey(Enum.KeyCode.LeftShift)
			end

			if cfg.vars.movement ~= "Tween" then
				travelTo(fieldGoal, dest)
			else
				tweenTo(position + Vector3.new(0, (currentFieldName == "Coconut Field" or currentFieldName == "Stump Field") and 16 or 9, currentFieldName == "Coconut Field" and -10 or 0))
			end

			if logger.clearNav then logger.clearNav() end
			if getFieldAt(getRootPart().Position) ~= currentField then
				local field = getFieldAt(getRootPart().Position)
				logger.warn("Failed to move to", currentFieldName)
				logger.warn("Player field", field and field.Name or "nil")
				error("return", 0)
			else
				state.stopface = nil
			end
		end
	end

	-- V4 4-stud multi-layer heightmap & 60-120Hz FPS-invariant spatial progress s splits (Red Cannon pad->land len=621.2st, Apex Y=249.9 @ s=0.791)
	handlers["Pineapple Patch"] = function(waypoint, to, path, stepIdx)
		return state.gliderNav.cannonGlide(0.900, waypoint, 5.0, Vector3.new(0, 0, 20), to, path, stepIdx)
	end

	handlers["Stump Field"] = function(waypoint, to, path, stepIdx)
		return state.gliderNav.cannonGlide(0.900, waypoint, 7.3, nil, to, path, stepIdx)
	end

	handlers["Treat Dispenser"] = function(waypoint, to, path, stepIdx)
		return state.gliderNav.cannonGlide(0.900, waypoint, 4.0, nil, to, path, stepIdx, { precision = true })
	end

	handlers["Badge Guild"] = function(waypoint, to, path, stepIdx)
		return state.gliderNav.cannonGlide(0.463, waypoint, 6.6, nil, to, path, stepIdx, { precision = true })
	end

	handlers["Cactus Field"] = function(waypoint, to, path, stepIdx)
		return state.gliderNav.cannonGlide(0.402, waypoint, 5.3, nil, to, path, stepIdx)
	end

	handlers["Honey Bee"] = function(waypoint, to, path, stepIdx)
		return state.gliderNav.cannonGlide(0.683, waypoint, 7.8, nil, to, path, stepIdx, { precision = true })
	end

	handlers["Mythic Meteor Shower"] = function(waypoint, to, path, stepIdx)
		return state.gliderNav.cannonGlide(0.664, waypoint, 6.8, nil, to, path, stepIdx, { precision = true })
	end

	handlers["Pine Tree Forest"] = function(waypoint, to, path, stepIdx)
		return state.gliderNav.cannonGlide(0.513, waypoint, 7.1, nil, to, path, stepIdx)
	end

	handlers["Polar Bear"] = function(waypoint, to, path, stepIdx)
		return state.gliderNav.cannonGlide(0.610, waypoint, 3.5, nil, to, path, stepIdx, { precision = true })
	end

	handlers["Pumpkin Patch"] = function(waypoint, to, path, stepIdx)
		return state.gliderNav.cannonGlide(0.463, waypoint, 6.2, nil, to, path, stepIdx)
	end

	handlers["Rose Field"] = function(waypoint, to, path, stepIdx)
		return state.gliderNav.cannonGlide(0.212, waypoint, 4.3, nil, to, path, stepIdx)
	end

	handlers["20BeeGate"] = function(waypoint, to, path, stepIdx)
		return state.gliderNav.cannonGlide(0.349, waypoint, 6.5, nil, to, path, stepIdx, { precision = true })
	end

	handlers["Bamboo Field"] = function(waypoint, to, path, stepIdx)
		return state.gliderNav.cannonGlide(0.717, waypoint, 4.1, nil, to, path, stepIdx)
	end

	handlers["Blue Flower Field"] = function(waypoint, to, path, stepIdx)
		return state.gliderNav.cannonGlide(0.536, waypoint, 5.0, nil, to, path, stepIdx)
	end

	handlers["Blue HQ"] = function(waypoint, to, path, stepIdx)
		return state.gliderNav.cannonGlide(0.536, waypoint, 6.4, nil, to, path, stepIdx, { precision = true })
	end

	handlers["Brown Bear"] = function(waypoint, to, path, stepIdx)
		return state.gliderNav.cannonGlide(0.485, waypoint, 7.6, nil, to, path, stepIdx, { precision = true })
	end

	handlers["Clover Field"] = function(waypoint, to, path, stepIdx)
		return state.gliderNav.cannonGlide(0.349, waypoint, 6.1, nil, to, path, stepIdx)
	end

	handlers["Mountain Top Field"] = function(waypoint, to, path, stepIdx)
		return state.gliderNav.mountainTopCannon(waypoint, to, path, stepIdx)
	end

	handlers["Spider Field"] = function(waypoint, to, path, stepIdx)
		return state.gliderNav.cannonGlide(0.683, waypoint, 2.1, nil, to, path, stepIdx)
	end

	handlers["Star Hall"] = function(waypoint, to, path, stepIdx)
		return state.gliderNav.cannonGlide(0.402, waypoint, 5.7, nil, to, path, stepIdx, { precision = true })
	end

	handlers["Strawberry Field"] = function(waypoint, to, path, stepIdx)
		return state.gliderNav.cannonGlide(0.442, waypoint, 3.9, nil, to, path, stepIdx)
	end

	-- V4 4-stud multi-layer heightmap verified Yellow Cannon / Blue Cannon / Slingshot spatial progress s splits
	local extraLauncherSplits = {
		YC_Clover     = { "Yellow Cannon", "Fire the Yellow Cannon", 0.403, 3.5, false },
		YC_Bamboo     = { "Yellow Cannon", "Fire the Yellow Cannon", 0.235, 2.9, false },
		YC_BlueFlower = { "Yellow Cannon", "Fire the Yellow Cannon", 0.334, 2.1, false },
		YC_Spider     = { "Yellow Cannon", "Fire the Yellow Cannon", 0.376, 4.8, false },
		YC_Mushroom   = { "Yellow Cannon", "Fire the Yellow Cannon", 0.716, 3.5, false },
		YC_Strawberry = { "Yellow Cannon", "Fire the Yellow Cannon", 0.743, 5.6, false },
		YC_StarHall   = { "Yellow Cannon", "Fire the Yellow Cannon", 0.626, 3.9, true },
		YC_Sunflower  = { "Yellow Cannon", "Fire the Yellow Cannon", 0.743, 4.6, false },
		BC_Bamboo     = { "Blue Cannon",   "Fire the Blue Cannon",   0.653, 4.6, false },
		BC_BlueFlower = { "Blue Cannon",   "Fire the Blue Cannon",   0.800, 2.9, false },
		BC_BlueHQ     = { "Blue Cannon",   "Fire the Blue Cannon",   0.855, 3.7, true },
		BC_BrownBear  = { "Blue Cannon",   "Fire the Blue Cannon",   0.855, 4.2, true },
		BC_Spider     = { "Blue Cannon",   "Fire the Blue Cannon",   0.315, 3.9, false },
		BC_Mushroom   = { "Blue Cannon",   "Fire the Blue Cannon",   0.402, 2.1, false },
		BC_Dandelion  = { "Blue Cannon",   "Fire the Blue Cannon",   0.483, 3.4, false },
		BC_20BeeGate  = { "Blue Cannon",   "Fire the Blue Cannon",   0.520, 6.6, true },
		BC_StarHall   = { "Blue Cannon",   "Fire the Blue Cannon",   0.855, 3.6, true },
		SL_Bamboo     = { "Slingshot",     "Use the Slingshot",      0.612, 1.9, false },
		SL_Pineapple  = { "Slingshot",     "Use the Slingshot",      0.888, 3.7, false },
		SL_Spider     = { "Slingshot",     "Use the Slingshot",      0.357, 4.4, false },
	}
	for splitLbl, spec in pairs(extraLauncherSplits) do
		handlers[splitLbl] = function(waypoint, to, path, stepIdx)
			return state.gliderNav.launcherGlide(spec[1], spec[2], spec[3], waypoint, spec[4], nil, to, path, stepIdx, spec[5] and { precision = true } or nil)
		end
	end

	handlers.Glide = function(waypoint, to, path, stepIdx)
		if not state.gliderNav then
			return stepIdx, waypoint
		end
		local tool = state.gliderNav.getTool()
		local root = getRootPart()
		if not tool or not root then
			return stepIdx, waypoint
		end
		local cur = root.Position
		-- Verify live 3D clearance & edge blacklist right before takeoff so blocked cliffs never trigger a jump loop
		if (state.gliderNav.isNearFailedGlideSpot and state.gliderNav.isNearFailedGlideSpot(cur))
			or (state.gliderNav.isFailedGlideEdge and state.gliderNav.isFailedGlideEdge(cur, waypoint))
			or (state.gliderNav.isAirCorridorClear and not state.gliderNav.isAirCorridorClear(cur, waypoint, tool.ratio * 0.90, 6.0)) then
			if state.gliderNav.markFailedGlideSpot then
				state.gliderNav.markFailedGlideSpot(cur)
			end
			if state.gliderNav.markFailedGlideEdge then
				state.gliderNav.markFailedGlideEdge(cur, waypoint)
			end
			return stepIdx, waypoint
		end
		local hd = Vector3.new(waypoint.X - cur.X, 0, waypoint.Z - cur.Z).Magnitude
		local gTime = 0.72 + hd / tool.speed
		return state.gliderNav.executeDirectGlide(waypoint, (state and state.navDest) or "Glider Link", gTime, hd / math.max(18, getHumanoid().WalkSpeed), tool.name, true, to, path, stepIdx)
	end

	handlers.DiamondGlider = function(waypoint)
		task.wait(0.3)
		local hum = getHumanoid()
		local root = getRootPart()
		if not hum or not root or hum.Health == 0 then
			return
		end
		if state.gliderNav and state.gliderNav.getTool() then
			hum.Jump = true
			local t0 = os.clock()
			while os.clock() - t0 < 0.25 and not state.gliderNav.isAirborne(hum) do
				RunService.Heartbeat:Wait()
			end
			task.wait(0.12)
			hum:MoveTo(Vector3.new(waypoint.X, root.Position.Y, waypoint.Z))
			state.gliderNav.setGliderState(true)
			local gStart = os.clock()
			while os.clock() - gStart < 3.4 do
				if state.break1 or hum.Health == 0 then
					break
				end
				if not RunService.Heartbeat:Wait() then
					break
				end
				root = getRootPart()
				if root then
					hum:MoveTo(Vector3.new(waypoint.X, root.Position.Y, waypoint.Z))
					if Vector3.new(waypoint.X - root.Position.X, 0, waypoint.Z - root.Position.Z).Magnitude <= 8 then
						break
					end
					if not state.gliderNav.hasActiveGlider() and not state.gliderNav.isAirborne(hum) and os.clock() - gStart > 0.5 then
						break
					end
				end
			end
			state.gliderNav.setGliderState(false)
			hum:MoveTo(getRootPart().Position)
			waitForLanding()
			return
		end
		input.prepareInput()
		input.pressKey(Enum.KeyCode.Space, true)
		task.wait(0.3)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.Space)
		hum:MoveTo(waypoint)
		task.wait(2.8)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.Space)
		hum:MoveTo(getRootPart().Position)
		waitForLanding()
	end

	handlers.Diamond1 = function()
		input.prepareInput()
		input.pressKey(Enum.KeyCode.LeftShift)
		local currentCamera = workspace.CurrentCamera
		currentCamera.CFrame = CFrame.fromMatrix(currentCamera.CFrame.Position, Vector3.new(1, 0, 0), Vector3.new(0, 1, -0.5))
		task.wait(0.2)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.LeftShift)
		task.wait(0.2)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.Space, true)
		task.wait(0.45)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.Space)
		task.wait(0.4)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.Space)
		waitForLanding()
	end

	handlers.Diamond2 = function()
		input.prepareInput()
		input.pressKey(Enum.KeyCode.LeftShift)
		local currentCamera = workspace.CurrentCamera
		currentCamera.CFrame = CFrame.fromMatrix(currentCamera.CFrame.Position, Vector3.new(1, 0, 0), Vector3.new(0, 1, -0.5))
		task.wait(0.2)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.LeftShift)
		task.wait(0.2)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.Space, true)
		task.wait(0.4)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.Space)
		task.wait(0.5)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.Space)
		waitForLanding()
	end

	handlers.Diamond3 = function()
		input.prepareInput()
		input.pressKey(Enum.KeyCode.LeftShift)
		local currentCamera = workspace.CurrentCamera
		currentCamera.CFrame = CFrame.fromMatrix(currentCamera.CFrame.Position, Vector3.new(1, 0, 0), Vector3.new(0, 1, -0.5))
		task.wait(0.2)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.LeftShift)
		task.wait(0.2)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.Space, true)
		task.wait(0.4)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.Space)
		task.wait(0.4)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.Space)
		waitForLanding()
	end

	handlers.Diamond4 = function()
		walkTo(Vector3.new(-340, 132, -378), true, 5)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.LeftShift)
		local currentCamera = workspace.CurrentCamera
		currentCamera.CFrame = CFrame.fromMatrix(currentCamera.CFrame.Position, Vector3.new(1, 0, 0), Vector3.new(0, -1, -0.5))
		task.wait(0.2)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.LeftShift)
		task.wait(0.2)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.Space, true)
		task.wait(0.4)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.Space)
		task.wait(0.4)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.Space)
		waitForLanding()
	end

	handlers.Diamond5 = function()
		input.prepareInput()
		input.pressKey(Enum.KeyCode.LeftShift)
		local currentCamera = workspace.CurrentCamera
		currentCamera.CFrame = CFrame.fromMatrix(currentCamera.CFrame.Position, Vector3.new(1, 0, 0), Vector3.new(0, -1, -0.5))
		task.wait(0.2)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.LeftShift)
		task.wait(0.2)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.Space, true)
		task.wait(0.4)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.Space)
		task.wait(0.5)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.Space)
		waitForLanding()
	end

	handlers.Diamond6 = function()
		input.prepareInput()
		input.pressKey(Enum.KeyCode.LeftShift)
		local currentCamera = workspace.CurrentCamera
		currentCamera.CFrame = CFrame.fromMatrix(currentCamera.CFrame.Position, Vector3.new(1, 0, 0), Vector3.new(0, -1, -0.5))
		task.wait(0.2)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.LeftShift)
		task.wait(0.2)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.Space, true)
		task.wait(0.45)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.Space)
		task.wait(0.4)
		input.prepareInput()
		input.pressKey(Enum.KeyCode.Space)
		waitForLanding()
	end

	handlers.Drop = function(waypoint, to, path, stepIdx)
		local t0 = os.clock()
		while os.clock() - t0 < 0.5 do
			local hum = getHumanoid()
			if state.break1 or not hum or hum.Health == 0 then
				return
			end
			if cfg.vars.glidershortcuts and state.gliderNav and state.gliderNav.tryAirborneGlideCatch and hum:GetState() == Enum.HumanoidStateType.Freefall then
				local cIdx, cPos = state.gliderNav.tryAirborneGlideCatch(path, stepIdx, to, getRootPart(), hum)
				if cIdx then
					return cIdx, cPos
				end
			end
			if not RunService.Heartbeat:Wait() then
				break
			end
		end
		waitForLanding()
	end

	handlers.Wait = function(waypoint)
		task.wait(0.2)
		getHumanoid():MoveTo(waypoint)
		task.wait(0.2)
		getHumanoid():MoveTo(waypoint + Vector3.new(0, 0, 2))
		task.wait(0.2)
	end

	handlers["Glue Dispenser"] = function(target)
		if distanceTo(target) > 500 then
			goTo(workspace.Toys["Gummy Bee Claimer"].Platform.Position + Vector3.new(-2, 0, 8), "Gummy Bee Claimer")

			if cfg.vars.movement == "Tween" then
				task.wait(0.2)
			end

			waitForLanding()
			disableJumpRequests()
			task.wait(1)
			inventory:Use("Gumdrops")
			local now = os.clock()

			while distanceTo(target) > 500 and os.clock() - now < 4 do
				RunService.Heartbeat:Wait()
			end

			if distanceTo(target) > 500 then
				error("return", 0)
			end
		end

		walkTo(target, true, 10)
	end

	handlers.MultiJump = function(target)
		local now = os.clock()

		while distanceTo(target, true) > 8 do
			if not RunService.Heartbeat:Wait() then
				break
			end

			if os.clock() - now > 2 or getHumanoid().Health == 0 then
				error("return", 0)
			else
				getHumanoid():MoveTo(target)
				local y = target.Y

				if math.abs(getRootPart().Position.Y - y) > 2 then
					disableJumpRequests()
				end
			end
		end
	end

	handlers.CoconutJump = function(target)
		local now = os.clock()

		while true do
			local heartbeat

			if distanceTo(target, true) > 4 then
				heartbeat = RunService.Heartbeat

				if heartbeat:Wait() then
					if os.clock() - now > 2 or getHumanoid().Health == 0 then
						error("return", 0)
					else
						getHumanoid():MoveTo(target)
						disableJumpRequests()
					end

					continue
				end

				break
			end

			local y = target.Y

			if math.abs(getRootPart().Position.Y - y) > 2 then
				heartbeat = RunService.Heartbeat

				if heartbeat:Wait() then
					if os.clock() - now > 2 or getHumanoid().Health == 0 then
						error("return", 0)
					else
						getHumanoid():MoveTo(target)
						disableJumpRequests()
					end

					continue
				end
			end

			break
		end
	end

	handlers.KingBeetle = function()
		if not workspace.Decorations.Misc:FindFirstChild("Blue Flower 5") then
			walkTo(Vector3.new(219, 2, 125), true, 0)
			task.wait(0.35)
			disableJumpRequests()
			walkTo(Vector3.new(219, 2, 150), true)
		else
			walkTo(Vector3.new(227, 2, 120), true, 0)
			task.wait(0.35)
			disableJumpRequests()
			walkTo(Vector3.new(219, 18, 132), true)
			walkTo(Vector3.new(219, 2, 150), true)
		end
	end

	handlers.Night = function(waypoint)
		local hum = getHumanoid()
		local root = getRootPart()
		if not hum or not root or hum.Health == 0 then
			return
		end
		local gNav = state.gliderNav
		if gNav and gNav.hasActiveGlider and gNav.hasActiveGlider() then
			gNav.setGliderState(false)
		end

		-- Settle feet cleanly on the Moon Platform edge before jumping (prevents bouncing off or sideways drift)
		local settleStart = os.clock()
		while os.clock() - settleStart < 0.45 do
			if state.break1 or hum.Health == 0 then
				return
			end
			local st = hum:GetState()
			if st ~= Enum.HumanoidStateType.Jumping and st ~= Enum.HumanoidStateType.Freefall then
				break
			end
			RunService.Heartbeat:Wait()
		end
		root = getRootPart()
		if not root or state.break1 or hum.Health == 0 then
			return
		end
		hum:MoveTo(root.Position)
		task.wait(0.06)

		root = getRootPart()
		if not root or state.break1 or hum.Health == 0 then
			return
		end
		local dx0, dz0 = waypoint.X - root.Position.X, waypoint.Z - root.Position.Z
		local dy0 = waypoint.Y - root.Position.Y
		local initHd = math.sqrt(dx0 * dx0 + dz0 * dz0)
		local isSteepWallClimb = dy0 > 14

		-- Simultaneous persistent lookahead MoveTo + native jump (ControlModule:OnRenderStepped never wipes MoveTo; ZERO Glider on Night Moon Platforms)
		local prevAutoJump = hum.AutoJumpEnabled
		pcall(function() hum.AutoJumpEnabled = false end)
		if initHd > 0.1 then
			hum:MoveTo(Vector3.new(root.Position.X + (dx0 / initHd) * 30, root.Position.Y, root.Position.Z + (dz0 / initHd) * 30))
		else
			hum:MoveTo(waypoint)
		end
		disableJumpRequests()

		local jumpStart = os.clock()
		local lastWallHopAt = jumpStart
		local maxTime = isSteepWallClimb and 2.45 or 1.45

		while os.clock() - jumpStart < maxTime do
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

			local now = os.clock()
			local elapsed = now - jumpStart
			local cur = root.Position
			local st = hum:GetState()
			local airborne = st == Enum.HumanoidStateType.Jumping or st == Enum.HumanoidStateType.Freefall
			local dx, dz = waypoint.X - cur.X, waypoint.Z - cur.Z
			local hd = math.sqrt(dx * dx + dz * dz)

			if hd > 2.5 then
				hum:MoveTo(Vector3.new(cur.X + (dx / hd) * 30, cur.Y, cur.Z + (dz / hd) * 30))
			else
				hum:MoveTo(Vector3.new(waypoint.X, cur.Y, waypoint.Z))
			end

			if isSteepWallClimb then
				-- Final Moon #8 -> HoneyBearWall stepped rim (282.4 -> 296.3 -> 304.2 -> 307.0): hop cleanly up remaining steps after landing
				if hd <= 3.8 and cur.Y >= waypoint.Y - 3.5 then
					break
				end
				if elapsed >= 0.45 and not airborne then
					if cur.Y >= waypoint.Y - 3.5 then
						break
					elseif now - lastWallHopAt >= 0.55 then
						lastWallHopAt = now
						disableJumpRequests()
					end
				end
			else
				if elapsed >= 0.35 and not airborne then
					break
				end
			end
		end

		if gNav and gNav.hasActiveGlider and gNav.hasActiveGlider() then
			gNav.setGliderState(false)
		end
		pcall(function() hum.AutoJumpEnabled = prevAutoJump end)
		root = getRootPart()
		if root and hum.Health > 0 then
			hum:MoveTo(root.Position)
		end
	end

	handlers.BluePortal = function(waypoint, to, path, stepIdx)
		useToyAt("Blue Portal", "Enter the Portal")
		waitForLanding()
		return stepIdx, waypoint
	end

	handlers.RedPortal = function(waypoint, to, path, stepIdx)
		useToyAt("Red Portal", "Enter the Portal")
		waitForLanding()
		return stepIdx, waypoint
	end

	handlers.BlueCannon = function(waypoint, to, path, stepIdx)
		return state.gliderNav.simpleCannon("Blue Cannon", "Fire the Blue Cannon", waypoint, to, path, stepIdx)
	end

	handlers.YellowCannon = function(waypoint, to, path, stepIdx)
		return state.gliderNav.simpleCannon("Yellow Cannon", "Fire the Yellow Cannon", waypoint, to, path, stepIdx)
	end

	handlers.Slingshot = function(waypoint, to, path, stepIdx)
		return state.gliderNav.simpleCannon("Slingshot", "Use the Slingshot", waypoint, to, path, stepIdx)
	end
