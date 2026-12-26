	if state.beesmas26 then
		local b26 = state.beesmas26
		local ROSEBUD_CENTER = Vector3.new(-330, 20, 126)
		local ANOMALY_LOOT_IDS = {
			"2495935291", -- Red Extract
			"2495936060", -- Blue Extract
			"2314214749", -- Stinger
			"2545746569", -- Oil
			"1952682401", -- Sunflower Seed
			"2028453802", -- Blueberry
			"8277778300", -- Soft Wax
			"8277780065", -- Hard Wax
			"8277781666", -- Caustic Wax
			"8277783113", -- Swirled Wax
			"104576490572761", -- Rune Shards
			"109523888477729", -- Slot Swapper
			"102919124614648", -- Bloom Shaker
			"131089799487446", -- Nectar Shower Vial
			"136537739343771", -- Choose-A-Mythic Egg
			"1952740625", -- Strawberry (alt)
			"1952679735", -- Strawberry
			"2542899798", -- Glitter
		}

		local function horizDistXZ(a, b)
			local dx, dz = a.X - b.X, a.Z - b.Z
			return math.sqrt(dx * dx + dz * dz)
		end

		local function getFieldBoundsXZ(fieldPart)
			if not fieldPart then
				return nil
			end
			local fp, fs = fieldPart.Position, fieldPart.Size
			return {
				minX = fp.X - fs.X / 2 + 3,
				maxX = fp.X + fs.X / 2 - 3,
				minZ = fp.Z - fs.Z / 2 + 3,
				maxZ = fp.Z + fs.Z / 2 - 3,
				y = fp.Y + 3,
				center = Vector3.new(fp.X, fp.Y + 3, fp.Z),
			}
		end

		local function clampPosToBounds(pos, bounds)
			if not bounds then
				return pos
			end
			return Vector3.new(
				math.clamp(pos.X, bounds.minX, bounds.maxX),
				bounds.y,
				math.clamp(pos.Z, bounds.minZ, bounds.maxZ)
			)
		end

		local cachedBambooJumpFn = nil
		local cachedBambooJumpCheckAt = 0

		local function getBambooJumpFn()
			if not getconnections then
				return nil
			end
			local nowC = os.clock()
			if cachedBambooJumpFn and nowC - cachedBambooJumpCheckAt < 3 then
				return cachedBambooJumpFn
			end
			cachedBambooJumpCheckAt = nowC
			cachedBambooJumpFn = nil
			pcall(function()
				for _, conn in pairs(getconnections(UserInputService.JumpRequest)) do
					if conn then
						if not conn.Enabled and conn.Enable then
							pcall(conn.Enable, conn)
						end
						if conn.Function and debug and debug.info then
							local src = ""
							pcall(function()
								src = tostring(debug.info(conn.Function, "sl") or "")
							end)
							if string.find(src, "BambooMinigame", 1, true) then
								cachedBambooJumpFn = conn.Function
								break
							end
						end
					end
				end
			end)
			return cachedBambooJumpFn
		end

		local function triggerBambooSpringJump(hum, allowNormalJump)
			local bmFn = getBambooJumpFn()
			if bmFn then
				pcall(bmFn)
			end
			if allowNormalJump and hum and hum.Health > 0 then
				local okEn, canJump = pcall(hum.GetStateEnabled, hum, Enum.HumanoidStateType.Jumping)
				if not okEn or canJump then
					hum.Jump = true
				end
			end
		end

		local function setBambooGlider(want)
			local gNav = state.gliderNav
			if not gNav or not gNav.hasGlider or not gNav.hasGlider() then
				return false
			end
			local isOpen = gNav.hasActiveGlider and gNav.hasActiveGlider() or false
			if want and not isOpen then
				pcall(gNav.setGliderState, true)
				return true
			elseif not want and isOpen then
				pcall(gNav.setGliderState, false)
				return true
			end
			return false
		end

		local function readBambooState(anom)
			local hap = workspace:FindFirstChild("Happenings")
			local bmFolder = hap and hap:FindFirstChild("BambooMinigame")
			local particles = workspace:FindFirstChild("Particles")
			local bmTok = particles and particles:FindFirstChild("BambooMinigameToken")
			local bmLock = particles and particles:FindFirstChild("BambooMinigameLock")

			local solidShoots, growingShoots = {}, {}
			if bmFolder then
				for _, child in ipairs(bmFolder:GetChildren()) do
					if child:IsA("Model") or child:IsA("BasePart") then
						local plat = child:IsA("BasePart") and child
							or child:FindFirstChild("Platform")
							or child:FindFirstChild("Top")
							or child:FindFirstChild("Cap")
						if plat and plat:IsA("BasePart") then
							local solidAttr = child:GetAttribute("Solid")
							local isSolid = (solidAttr == true) or (solidAttr == nil and plat.CanCollide == true)
							local shootId = tonumber(child:GetAttribute("ShootID")) or tonumber(string.match(child.Name, "%d+")) or 0
							local needVal = tonumber(child:GetAttribute("Need")) or 0
							-- Verified from BambooMinigameListener.luau: Platform is an upright Cylinder (Size.X = vertical thickness, Size.Y = diameter)
							local isCyl = (plat.Name == "Platform") or (plat:IsA("Part") and plat.Shape == Enum.PartType.Cylinder)
							local topY = plat.Position.Y + (isCyl and plat.Size.X or plat.Size.Y) * 0.5
							local rad = math.max(2.0, (isCyl and plat.Size.Y or math.max(plat.Size.X, plat.Size.Z)) * 0.5)
							local item = {
								model = child,
								plat = plat,
								pos = Vector3.new(plat.Position.X, topY, plat.Position.Z),
								topY = topY,
								radius = rad,
								shootId = shootId,
								need = needVal,
								solid = isSolid,
							}
							if isSolid then
								table.insert(solidShoots, item)
							else
								table.insert(growingShoots, item)
							end
						end
					end
				end
			end

			table.sort(solidShoots, function(a, b)
				if math.abs(a.topY - b.topY) > 0.2 then
					return a.topY < b.topY
				end
				return a.shootId < b.shootId
			end)
			for i, s in ipairs(solidShoots) do
				s.idx = i
			end

			local tokenPos = (bmTok and bmTok:IsA("BasePart")) and bmTok.Position or (anom and anom.tokenPos) or nil
			local status = anom and anom.status or nil
			if not status or status == "" then
				status = (bmTok and not bmLock) and "Unlocked" or "Locked"
			elseif status == "Locked" and bmTok and not bmLock and #solidShoots > 0 and #growingShoots == 0 then
				status = "Unlocked"
			end

			return {
				solidShoots = solidShoots,
				growingShoots = growingShoots,
				tokenPos = tokenPos,
				tokenPart = bmTok,
				lockPart = bmLock,
				status = status,
				isUnlocked = status == "Unlocked",
				isClaimed = status == "Claimed",
			}
		end

		local function planBambooRoute(solidShoots, tokenPos, springRise, hasGlider)
			local n = #solidShoots
			local distToTok, costToTok, nextStep = {}, {}, {}
			for i = 1, n do
				distToTok[i] = math.huge
				costToTok[i] = math.huge
				nextStep[i] = nil
			end
			if n == 0 or not tokenPos then
				return { distToTok = distToTok, costToTok = costToTok, nextStep = nextStep }
			end

			local maxTokUp = math.clamp(springRise * 1.30, 24, 48)
			local maxTokXZ = hasGlider and 62 or 34
			local maxStepUp = math.clamp(springRise * 1.18, 20, 42)
			local maxStepXZ = 38

			local function relax(tokUp, tokXZ, stepUp, stepXZ)
				for i = 1, n do
					local s = solidShoots[i]
					local dy = tokenPos.Y - s.topY
					local dxz = horizDistXZ(s.pos, tokenPos)
					if dy <= tokUp and dxz <= tokXZ then
						local c = dxz + math.max(0, dy) * 0.5
						if 1 < distToTok[i] or (1 == distToTok[i] and c < costToTok[i]) then
							distToTok[i] = 1
							costToTok[i] = c
							nextStep[i] = 0
						end
					end
				end
				for _ = 1, math.min(n, 16) do
					local changed = false
					for i = 1, n do
						local si = solidShoots[i]
						for j = 1, n do
							if j ~= i and distToTok[j] < math.huge then
								local sj = solidShoots[j]
								local dy = sj.topY - si.topY
								if dy > 0.4 and dy <= stepUp then
									local dxz = horizDistXZ(si.pos, sj.pos)
									if dxz <= stepXZ then
										local nd = distToTok[j] + 1
										local nc = costToTok[j] + dxz + dy * 0.4
										if nd < distToTok[i] or (nd == distToTok[i] and nc < costToTok[i]) then
											distToTok[i] = nd
											costToTok[i] = nc
											nextStep[i] = j
											changed = true
										end
									end
								end
							end
						end
					end
					if not changed then
						break
					end
				end
			end

			relax(maxTokUp, maxTokXZ, maxStepUp, maxStepXZ)

			local anyReachable = false
			for i = 1, n do
				if distToTok[i] < math.huge then
					anyReachable = true
					break
				end
			end
			if not anyReachable then
				-- Guarantee fallback route from tallest shoot(s) to Token
				local bestTop = n
				distToTok[bestTop] = 1
				costToTok[bestTop] = horizDistXZ(solidShoots[bestTop].pos, tokenPos)
				nextStep[bestTop] = 0
				relax(65, 90, 52, 68)
			end

			return { distToTok = distToTok, costToTok = costToTok, nextStep = nextStep }
		end

		local function stepBambooClimb(anom, bmState, climbMem, bfBounds)
			local hum = getHumanoid()
			local root = getRootPart()
			if not hum or not root or hum.Health <= 0 then
				return
			end
			local tokenPos = bmState.tokenPos
			local solidShoots = bmState.solidShoots
			if not tokenPos or #solidShoots == 0 then
				return
			end

			local nowC = os.clock()
			local myPos = root.Position
			local vel = root.AssemblyLinearVelocity
			local feetY = myPos.Y - 3.0
			local groundY = bfBounds and (bfBounds.y - 3) or 19.7
			local gNav = state.gliderNav
			local hasGlider = gNav and gNav.hasGlider and gNav.hasGlider() or false
			local isAir = gNav and gNav.isAirborne and gNav.isAirborne(hum) or (hum.FloorMaterial == Enum.Material.Air)

			local grav = math.max(1, workspace.Gravity or 196.2)
			local jp = (hum.UseJumpPower ~= false) and (hum.JumpPower or 65) or math.sqrt(2 * grav * (hum.JumpHeight or 7.2))
			local normalJumpH = (jp * jp) / (2 * grav)
			local springCfg = anom and anom.spring or nil
			local springRise = math.max(normalJumpH + 10, tonumber(springCfg and (springCfg.Height or springCfg.LastHeight)) or 26)

			-- A. Direct Token Grab when already at/near Token elevation
			local dTokXZ = horizDistXZ(myPos, tokenPos)
			local dTokY = tokenPos.Y - myPos.Y
			if dTokXZ <= (hasGlider and 52 or 22) and (myPos.Y >= tokenPos.Y - 5.5 or (vel.Y > 14 and myPos.Y >= tokenPos.Y - 12)) then
				hum:Move(Vector3.zero, false)
				hum:MoveTo(tokenPos)
				logger.observe("Bamboo -> Token", 0.5, tokenPos)
				if dTokXZ <= 4.0 and myPos.Y > tokenPos.Y + 2.5 then
					setBambooGlider(false)
				elseif hasGlider and dTokXZ > 5.5 and vel.Y < 4 and myPos.Y >= tokenPos.Y - 4.5 and isAir then
					setBambooGlider(true)
				end
				return
			end

			local route = planBambooRoute(solidShoots, tokenPos, springRise, hasGlider)

			-- B. Detect if standing on or descending onto any solid shoot
			local onShoot, descShoot = nil, nil
			for i = #solidShoots, 1, -1 do
				local s = solidShoots[i]
				local dxz = horizDistXZ(myPos, s.pos)
				local dyFeet = feetY - s.topY
				if dxz <= s.radius + 2.2 and dyFeet >= -2.5 and dyFeet <= 3.8 and vel.Y <= 14 then
					onShoot = s
					break
				elseif not descShoot and dxz <= s.radius + 2.6 and dyFeet > 3.8 and dyFeet <= 13 and vel.Y < -2 then
					descShoot = s
				end
			end

			-- C. Descending onto a shoot -> close Glider and prime JumpWindow for max spring bounce
			if descShoot and not onShoot then
				setBambooGlider(false)
				if nowC - (climbMem.lastSpringFire or 0) >= 0.09 then
					climbMem.lastSpringFire = nowC
					triggerBambooSpringJump(hum, false)
				end
				local nextIdx = route.nextStep[descShoot.idx]
				if nextIdx ~= nil then
					climbMem.launchTarget = nextIdx == 0
						and { pos = tokenPos, radius = 3.5, isToken = true, topY = tokenPos.Y }
						or solidShoots[nextIdx]
					climbMem.launchUntil = nowC + 3.2
				end
				if horizDistXZ(myPos, descShoot.pos) <= math.max(1.5, descShoot.radius * 0.45) then
					hum:MoveTo(myPos)
				else
					hum:MoveTo(descShoot.pos)
				end
				logger.observe("Bamboo Land #" .. tostring(descShoot.shootId), 0.5, descShoot.pos)
				return
			end

			-- D. Standing on a shoot -> trigger spring bounce toward next higher shoot or Token
			if onShoot then
				setBambooGlider(false)
				if climbMem.lastShootId ~= onShoot.shootId then
					climbMem.lastShootId = onShoot.shootId
					climbMem.onShootSince = nowC
				end
				local nextIdx = route.nextStep[onShoot.idx]
				local nextObj = nil
				if nextIdx == 0 then
					nextObj = { pos = tokenPos, radius = 3.5, isToken = true, topY = tokenPos.Y }
				elseif nextIdx and solidShoots[nextIdx] then
					nextObj = solidShoots[nextIdx]
				else
					nextObj = { pos = tokenPos, radius = 3.5, isToken = true, topY = tokenPos.Y }
				end
				climbMem.launchTarget = nextObj
				climbMem.launchUntil = nowC + 3.2

				if nowC - (climbMem.lastSpringFire or 0) >= 0.09 then
					climbMem.lastSpringFire = nowC
					local okEn, canJump = pcall(hum.GetStateEnabled, hum, Enum.HumanoidStateType.Jumping)
					local shouldHop = (not okEn or canJump) and math.abs(vel.Y) < 4 and (nowC - (climbMem.onShootSince or nowC)) > 0.20
					triggerBambooSpringJump(hum, shouldHop)
				end

				local dwell = nowC - (climbMem.onShootSince or nowC)
				-- Verified from BambooMinigameListener.luau: when stationary on a shoot, Space held (v151) immediately starts beginSpring(0, true)
				if math.abs(vel.Y) < 4 and dwell >= 0.08 and (nowC - (climbMem.lastSpacePulse or 0)) > 0.30 and not isAir then
					climbMem.lastSpacePulse = nowC
					pcall(function()
						VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
						task.delay(0.08, function()
							pcall(VirtualInputManager.SendKeyEvent, VirtualInputManager, false, Enum.KeyCode.Space, false, game)
						end)
					end)
				end

				-- Stay centered on shoot while biasing slightly toward next target; if stalled > 2.2s step off to re-enter
				if dwell > 2.2 then
					hum:MoveTo(nextObj.pos)
				else
					local toNext = Vector3.new(nextObj.pos.X - onShoot.pos.X, 0, nextObj.pos.Z - onShoot.pos.Z)
					local bias = toNext.Magnitude > 0.1 and (toNext.Unit * math.min(onShoot.radius * 0.35, 1.8)) or Vector3.zero
					local holdPos = Vector3.new(onShoot.pos.X + bias.X, onShoot.topY, onShoot.pos.Z + bias.Z)
					if horizDistXZ(myPos, holdPos) > 1.2 then
						hum:MoveTo(holdPos)
					else
						hum:MoveTo(myPos)
					end
				end
				logger.observe("Bamboo Bounce #" .. tostring(onShoot.shootId), 0.5, onShoot.pos)
				return
			end

			-- E. Airborne after bouncing -> steer cleanly to launchTarget with mid-air bullseye brake
			if feetY > groundY + 3.5 and climbMem.launchTarget and nowC < (climbMem.launchUntil or 0) then
				local tgt = climbMem.launchTarget
				local dTgtXZ = horizDistXZ(myPos, tgt.pos)
				if tgt.isToken then
					hum:Move(Vector3.zero, false)
					hum:MoveTo(tokenPos)
					if hasGlider and vel.Y < 4 and myPos.Y >= tokenPos.Y - 4.5 and dTgtXZ > 5.0 and isAir then
						setBambooGlider(true)
					elseif dTgtXZ <= 4.0 and myPos.Y > tokenPos.Y + 2.5 then
						setBambooGlider(false)
					end
					logger.observe("Bamboo Air -> Token", 0.5, tokenPos)
					return
				else
					setBambooGlider(false)
					if dTgtXZ <= math.max(1.6, (tgt.radius or 3) * 0.45) then
						hum:MoveTo(myPos)
						if vel.Y < -1 and feetY <= tgt.topY + 12 and (nowC - (climbMem.lastSpringFire or 0)) >= 0.09 then
							climbMem.lastSpringFire = nowC
							triggerBambooSpringJump(hum, false)
						end
					else
						hum:MoveTo(tgt.pos)
					end
					logger.observe("Bamboo Air -> #" .. tostring(tgt.shootId), 0.5, tgt.pos)
					return
				end
			end

			-- F. On the ground -> pick best jumpable entry shoot and launch cleanly onto its Platform
			setBambooGlider(false)
			climbMem.lastShootId = nil
			local entryShoot, bestScore = nil, math.huge
			for i = 1, #solidShoots do
				local s = solidShoots[i]
				local heightDelta = s.topY - groundY
				local hops = route.distToTok[i] or math.huge
				if heightDelta <= normalJumpH + 2.8 and hops < math.huge then
					local sc = hops * 100 - heightDelta * 3 + horizDistXZ(myPos, s.pos) * 0.35
					if sc < bestScore then
						bestScore = sc
						entryShoot = s
					end
				end
			end
			if not entryShoot then
				for i = 1, #solidShoots do
					if (route.distToTok[i] or math.huge) < math.huge then
						entryShoot = solidShoots[i]
						break
					end
				end
			end
			entryShoot = entryShoot or solidShoots[1]

			local dEntryXZ = horizDistXZ(myPos, entryShoot.pos)
			if nowC - (climbMem.lastGroundTryAt or 0) > 2.4 then
				climbMem.lastGroundTryAt = nowC
				climbMem.approachAngleIdx = ((climbMem.approachAngleIdx or 0) + 1) % 6
			end

			if dEntryXZ < entryShoot.radius + 2.3 and not isAir then
				-- Too close under the bamboo cap -> back out slightly to get a clean jump arc
				local ang = (climbMem.approachAngleIdx or 0) * (math.pi / 3)
				local away = Vector3.new(myPos.X - entryShoot.pos.X, 0, myPos.Z - entryShoot.pos.Z)
				local dir = away.Magnitude > 0.2 and away.Unit or Vector3.new(math.cos(ang), 0, math.sin(ang))
				if (climbMem.approachAngleIdx or 0) > 0 then
					local c, sn = math.cos(ang), math.sin(ang)
					dir = Vector3.new(dir.X * c - dir.Z * sn, 0, dir.X * sn + dir.Z * c)
				end
				local backPos = clampPosToBounds(Vector3.new(
					entryShoot.pos.X + dir.X * (entryShoot.radius + 7.5),
					bfBounds and bfBounds.y or myPos.Y,
					entryShoot.pos.Z + dir.Z * (entryShoot.radius + 7.5)
				), bfBounds)
				hum:MoveTo(backPos)
				logger.observe("Bamboo Approach #" .. tostring(entryShoot.shootId), 0.5, backPos)
			elseif dEntryXZ <= entryShoot.radius + 11.5 then
				hum:MoveTo(entryShoot.pos)
				if not isAir and (nowC - (climbMem.lastSpringFire or 0)) >= 0.22 then
					climbMem.lastSpringFire = nowC
					triggerBambooSpringJump(hum, true)
					climbMem.launchTarget = entryShoot
					climbMem.launchUntil = nowC + 2.0
				end
				logger.observe("Bamboo Jump -> #" .. tostring(entryShoot.shootId), 0.5, entryShoot.pos)
			else
				hum:MoveTo(entryShoot.pos)
				logger.observe("Bamboo Entry #" .. tostring(entryShoot.shootId), 0.5, entryShoot.pos)
			end
		end

		local function looksLikeGoodBeamColor(col)
			if typeof(col) ~= "Color3" then
				return false
			end
			-- Good beam is golden/yellow/bright; Bad beams are strong red (high R, low G/B)
			return col.G >= 0.52 and col.G >= col.R * 0.6
		end

		local function readSunflowerBeams(anom, bounds)
			local root = getRootPart()
			local myPos = root and root.Position or nil
			local standY = (bounds and bounds.y) or (myPos and myPos.Y) or 7
			local beams = {}

			local hap = workspace:FindFirstChild("Happenings")
			local sfHap = hap and hap:FindFirstChild("SunflowerBeamsAnomaly")
			if sfHap then
				for _, child in ipairs(sfHap:GetChildren()) do
					local idx = tonumber(string.match(child.Name, "^Beam(%d+)$"))
					if idx then
						local centreVal = child:FindFirstChild("Centre")
						local target = centreVal and centreVal:IsA("ObjectValue") and centreVal.Value or nil
						local rawPos, rad = nil, nil
						if target then
							if target:IsA("BasePart") then
								rawPos = target.Position
								local md = math.max(target.Size.X, target.Size.Y, target.Size.Z)
								if md >= 6 and md <= 34 then
									rad = md / 2
								end
							elseif target:IsA("Attachment") then
								rawPos = target.WorldPosition
							elseif target:IsA("Model") then
								rawPos = b26.getPos(target)
							end
						end
						if not rawPos then
							rawPos = b26.getPos(child)
						end
						if rawPos then
							beams[idx] = {
								idx = idx,
								pos = Vector3.new(rawPos.X, standY, rawPos.Z),
								radius = rad,
								beamFolder = child,
								centreObj = target,
							}
						end
					end
				end
			end

			local particles = workspace:FindFirstChild("Particles")
			local sfLocal = particles and particles:FindFirstChild("SunflowerBeamsAnomalyLocal")
			if sfLocal then
				for _, child in ipairs(sfLocal:GetChildren()) do
					local idx = tonumber(string.match(child.Name, "^Circle(%d+)$"))
					if idx and child:IsA("BasePart") then
						local md = math.max(child.Size.X, child.Size.Y, child.Size.Z)
						local rad = (md >= 6 and md <= 34) and (md / 2) or nil
						local p = Vector3.new(child.Position.X, standY, child.Position.Z)
						if not beams[idx] then
							beams[idx] = {
								idx = idx,
								pos = p,
								radius = rad,
								circlePart = child,
							}
						else
							beams[idx].circlePart = child
							if not beams[idx].radius and rad then
								beams[idx].radius = rad
							end
						end
					end
				end
			end

			local attrGood = sfHap and tonumber(sfHap:GetAttribute("Good")) or nil
			local attrLvl = sfHap and tonumber(sfHap:GetAttribute("Level")) or nil
			if attrGood and anom then
				anom.goodBeam = attrGood
			end
			if attrLvl and anom then
				anom.level = attrLvl
			end

			local goodIdx = attrGood or (anom and tonumber(anom.goodBeam) or nil)
			if not goodIdx then
				-- Joined mid-event fallback: inspect circle/beam visuals for the non-red (yellow/gold) Good Beam
				local lowestIdx = nil
				for idx, b in pairs(beams) do
					if not lowestIdx or idx < lowestIdx then
						lowestIdx = idx
					end
					if b.circlePart and looksLikeGoodBeamColor(b.circlePart.Color) then
						goodIdx = idx
						break
					end
					local inspectRoot = b.circlePart or b.beamFolder
					if inspectRoot then
						for _, d in ipairs(inspectRoot:GetDescendants()) do
							if d:IsA("Beam") and d.Color and d.Color.Keypoints and d.Color.Keypoints[1] then
								if looksLikeGoodBeamColor(d.Color.Keypoints[1].Value) then
									goodIdx = idx
									break
								end
							end
						end
						if goodIdx then
							break
						end
					end
				end
				goodIdx = goodIdx or (beams[1] and 1 or lowestIdx)
			end

			local goodBeam = goodIdx and beams[goodIdx] or nil
			local goodPos = goodBeam and goodBeam.pos or nil
			local goodRadius = goodBeam and math.clamp(goodBeam.radius or 13.5, 7, 16) or 13.5
			local badList, avoidMap = {}, {}
			local nearestBad = nil

			for idx, b in pairs(beams) do
				if idx ~= goodIdx then
					local badR = math.clamp(b.radius or 13.5, 7, 16)
					local dangerR = badR + 2.5
					local dist = myPos and horizDistXZ(myPos, b.pos) or math.huge
					local item = {
						idx = idx,
						pos = b.pos,
						radius = badR,
						dangerR = dangerR,
						dist = dist,
					}
					table.insert(badList, item)
					if not nearestBad or dist < nearestBad.dist then
						nearestBad = item
					end
					local mapR = dangerR
					if goodPos then
						local dg = horizDistXZ(b.pos, goodPos)
						if dg < mapR + 3 then
							mapR = math.max(badR * 0.85, dg - 3)
						end
					end
					if mapR >= 4 then
						avoidMap[b.pos] = mapR
					end
				end
			end

			return goodPos, goodRadius, badList, avoidMap, nearestBad
		end

		local function segDistXZ(a, b, p)
			local abx, abz = b.X - a.X, b.Z - a.Z
			local lenSq = abx * abx + abz * abz
			if lenSq < 1e-4 then
				return horizDistXZ(a, p), 0
			end
			local t = math.clamp(((p.X - a.X) * abx + (p.Z - a.Z) * abz) / lenSq, 0, 1)
			local cx, cz = a.X + abx * t, a.Z + abz * t
			local dx, dz = p.X - cx, p.Z - cz
			return math.sqrt(dx * dx + dz * dz), t
		end

		local function computeSafeSunflowerStep(myPos, targetPos, badList, bounds)
			local clampedTarget = clampPosToBounds(targetPos, bounds)
			if not badList or #badList == 0 then
				return clampedTarget
			end
			local blocker, blockerT = nil, math.huge
			for _, b in ipairs(badList) do
				if horizDistXZ(clampedTarget, b.pos) >= b.dangerR - 1 then
					local dSeg, t = segDistXZ(myPos, clampedTarget, b.pos)
					if dSeg < b.dangerR and t > 0.02 and t < blockerT then
						blocker = b
						blockerT = t
					end
				end
			end
			if not blocker then
				return clampedTarget
			end
			local dirX, dirZ = clampedTarget.X - myPos.X, clampedTarget.Z - myPos.Z
			local dirLen = math.sqrt(dirX * dirX + dirZ * dirZ)
			if dirLen < 0.1 then
				return clampedTarget
			end
			local perpX, perpZ = -dirZ / dirLen, dirX / dirLen
			local bypassDist = blocker.dangerR + 4
			local bestCand, bestScore = nil, math.huge
			for _, sign in ipairs({ 1, -1 }) do
				local rawCand = Vector3.new(
					blocker.pos.X + perpX * sign * bypassDist,
					bounds and bounds.y or myPos.Y,
					blocker.pos.Z + perpZ * sign * bypassDist
				)
				local cand = clampPosToBounds(rawCand, bounds)
				local hits, minMargin = 0, math.huge
				for _, b in ipairs(badList) do
					local m = horizDistXZ(cand, b.pos) - b.dangerR
					if m < 0 then
						hits += 1
					end
					if m < minMargin then
						minMargin = m
					end
				end
				local outPenalty = horizDistXZ(rawCand, cand) * 4
				local score = hits * 1000 + outPenalty + horizDistXZ(myPos, cand) + horizDistXZ(cand, clampedTarget) - math.min(minMargin, 10)
				if score < bestScore then
					bestScore = score
					bestCand = cand
				end
			end
			return bestCand or clampedTarget
		end

		local function collectBrambleHazards(anom)
			local avoidMap = {}
			local nearestWavePos, nearestWaveDist = nil, math.huge
			local root = getRootPart()
			local myPos = root and root.Position or nil
			local particles = workspace:FindFirstChild("Particles")
			if particles then
				for _, child in ipairs(particles:GetChildren()) do
					if child.Name == "BrambleWave" or child.Name == "BrambleClump" then
						local isWave = child.Name == "BrambleWave"
						local partsAdded = 0
						for _, d in ipairs(child:GetChildren()) do
							if d:IsA("BasePart") then
								local p = d.Position
								if partsAdded < 6 then
									avoidMap[p] = 16
									partsAdded += 1
								end
								if isWave and myPos then
									local hd = Vector3.new(p.X - myPos.X, 0, p.Z - myPos.Z).Magnitude
									if hd < nearestWaveDist then
										nearestWaveDist = hd
										nearestWavePos = p
									end
								end
							end
						end
					end
				end
			end
			if anom and type(anom.dangerPos) == "table" then
				local nowC = os.clock()
				for p, exp in pairs(anom.dangerPos) do
					if exp <= nowC then
						anom.dangerPos[p] = nil
					else
						avoidMap[p] = 16
					end
				end
			end
			return avoidMap, nearestWavePos, nearestWaveDist
		end

		local function isNearHazard(pos, avoidMap)
			for hp, rad in pairs(avoidMap) do
				if Vector3.new(pos.X - hp.X, 0, pos.Z - hp.Z).Magnitude < (rad or 16) then
					return true
				end
			end
			return false
		end

		local function findSafeBrambleTarget(avoidMap)
			local hap = workspace:FindFirstChild("Happenings")
			local plants = hap and hap:FindFirstChild("PoppablePlants")
			if not plants then
				return nil
			end
			local bestPos, bestDist = nil, math.huge
			for _, child in ipairs(plants:GetChildren()) do
				local ln = string.lower(child.Name)
				if not string.find(ln, "rosebud", 1, true) then
					local pos = b26.getPos(child)
					if pos then
						local f = getFieldAt(pos)
						if f and f.Name == "Rose Field" and not isNearHazard(pos, avoidMap) then
							local d = distanceTo(pos, true)
							if d < bestDist then
								bestDist = d
								bestPos = pos
							end
						end
					end
				end
			end
			return bestPos, bestDist
		end

		local cachedLocalRunesMod = nil

		local function readRunePromptRemote(runeModel)
			if not cachedLocalRunesMod then
				local lr = ReplicatedStorage:FindFirstChild("LocalRunes")
				if lr and secureCall then
					local okMod, mod = pcall(secureCall, require, lr)
					if okMod and type(mod) == "table" then
						cachedLocalRunesMod = mod
					end
				end
			end
			local mod = cachedLocalRunesMod
			if type(mod) ~= "table" or type(mod.GetButtonText) ~= "function" or not secureCall then
				return nil, nil, nil, nil
			end
			-- Always run via secureCall (isolated thread) so game require() calls never drop autofarmLoop's thread identity
			local okTxt, txt, col, disabled = pcall(secureCall, mod.GetButtonText, localPlayer, runeModel)
			if not okTxt or type(txt) ~= "string" then
				return nil, nil, nil, mod
			end
			return txt, col, disabled == true, mod
		end

		local function isRunePromptActivatable(txt, col, disabled)
			if disabled == true or col == "Red" then
				return false
			end
			local lpTxt = string.lower(tostring(txt or ""))
			return string.find(lpTxt, "activate the rune", 1, true) ~= nil
				and not string.find(lpTxt, "change", 1, true)
				and not string.find(lpTxt, "shard", 1, true)
				and not string.find(lpTxt, "silent", 1, true)
				and not string.find(lpTxt, "robo bear", 1, true)
				and not string.find(lpTxt, "cooldown", 1, true)
		end

		b26.tryActivateRune = function()
			if not cfg.toys.autoactivaterune or state.stop or b26.getActiveAnomaly(true) then
				return
			end
			local runesFolder = workspace:FindFirstChild("PlayerRunes")
			if not runesFolder then
				return
			end
			local bees = state.bees or 0
			local nowC = os.clock()
			local candidate = nil
			for _, child in ipairs(runesFolder:GetChildren()) do
				if child and child.Parent then
					local info = b26.describeRune(child)
					local fieldName = info and info.field or nil
					local okField = fieldName == "Rose Field" or fieldName == "Sunflower Field" or fieldName == "Bamboo Field"
					local okGate = (fieldName == "Sunflower Field")
						or (fieldName == "Bamboo Field" and bees >= 5)
						or (fieldName == "Rose Field" and bees >= 15)
					if okField and okGate and info.pos then
						local runeKey = tostring(child.Name) .. "|" .. tostring(info.shape or "")
						local nextCheck = b26.checkedRunes[runeKey]
						if not nextCheck or nowC >= nextCheck then
							-- Remote check via LocalRunes.GetButtonText(localPlayer, runeModel) BEFORE walking anywhere!
							local rTxt, rCol, rDis, lrMod = readRunePromptRemote(child)
							if rTxt ~= nil and rTxt ~= "" then
								if isRunePromptActivatable(rTxt, rCol, rDis) then
									candidate = { child = child, info = info, key = runeKey, remoteText = rTxt, lrMod = lrMod }
									break
								else
									-- Silent (no matching Hive Combo), on cooldown, or Change-shape only -> skip remotely without walking!
									local mins, secs = string.match(rTxt, "(%d+):(%d+)")
									local cdWait = (mins and secs) and math.clamp(tonumber(mins) * 60 + tonumber(secs) + 2, 15, 300) or 180
									b26.checkedRunes[runeKey] = nowC + cdWait
									logger.log(string.format("Rune: Skipped %s @ %s remotely (%s)", tostring(info.name), tostring(info.field), rTxt))
								end
							else
								candidate = { child = child, info = info, key = runeKey, lrMod = lrMod }
								break
							end
						end
					end
				end
			end
			if not candidate then
				return
			end

			local info = candidate.info
			local runeKey = candidate.key
			local fieldPart = workspace.FlowerZones:FindFirstChild(info.field)
			if not fieldPart then
				b26.checkedRunes[runeKey] = os.clock() + 300
				return
			end

			logger.log(string.format("Rune: Walking to %s @ %s (%s)", tostring(info.name), tostring(info.field), tostring(candidate.remoteText or "check")))
			local okWalk, walkErr = pcall(function()
				setField(info.field)
				if getFieldAt(getRootPart().Position) ~= currentField then
					goToField()
				end
				local fp, fs = fieldPart.Position, fieldPart.Size
				local hx = math.max(2, fs.X / 2 - 4)
				local hz = math.max(2, fs.Z / 2 - 4)
				local standPos = Vector3.new(
					math.clamp(info.pos.X, fp.X - hx, fp.X + hx),
					fp.Y + 3,
					math.clamp(info.pos.Z, fp.Z - hz, fp.Z + hz)
				)
				local hum = getHumanoid()
				local moveStart = os.clock()
				while hum and candidate.child.Parent and not state.stop and os.clock() - moveStart < 6 do
					local d = distanceTo(standPos, true)
					if d <= 8 then
						break
					end
					local actBtn = gameGui and gameGui:FindFirstChild("ActivateButton")
					if actBtn and actBtn.Position.Y.Offset >= 0 then
						local tb = actBtn:FindFirstChild("TextBox")
						local txt = string.lower(tostring((tb and tb.Text) or (actBtn:IsA("TextButton") and actBtn.Text) or ""))
						if string.find(txt, "rune", 1, true) then
							break
						end
					end
					hum:MoveTo(standPos)
					RunService.Heartbeat:Wait()
				end
				task.wait(0.35)
			end)

			if not okWalk or state.stop or not candidate.child.Parent then
				b26.checkedRunes[runeKey] = os.clock() + 60
				if not okWalk and walkErr ~= "return" then
					logger.warn("Rune walk aborted:", walkErr)
				end
				return
			end

			local promptText, promptCol, promptDis, lrMod = readRunePromptRemote(candidate.child)
			if not promptText or promptText == "" then
				promptText = ""
				pcall(function()
					local actBtn = gameGui and gameGui:FindFirstChild("ActivateButton")
					if actBtn and actBtn.Position.Y.Offset >= 0 then
						local tb = actBtn:FindFirstChild("TextBox")
						promptText = tostring((tb and tb.Text) or (actBtn:IsA("TextButton") and actBtn.Text) or "")
					end
				end)
			end

			if isRunePromptActivatable(promptText, promptCol, promptDis) then
				b26.checkedRunes[runeKey] = os.clock() + 180
				logger.log(string.format("Rune: Activating %s @ %s (%s)", tostring(info.name), tostring(info.field), promptText))
				pcall(function()
					input:pressActivateButton(true)
				end)
				task.wait(0.6)
				if candidate.child.Parent and not b26.getActiveAnomaly(true) then
					local t2, c2, d2, m2 = readRunePromptRemote(candidate.child)
					if m2 and type(m2.Press) == "function" and secureCall and isRunePromptActivatable(t2, c2, d2) then
						pcall(secureCall, m2.Press, localPlayer, candidate.child)
					end
				end
				task.wait(1.5)
			else
				b26.checkedRunes[runeKey] = os.clock() + 240
				logger.log(string.format("Rune: Skipped %s @ %s (prompt='%s')", tostring(info.name), tostring(info.field), promptText ~= "" and promptText or "silent"))
			end
		end

		b26.runAnomaly = function()
			local anom = b26.getActiveAnomaly(true)
			if not anom or state.stop then
				return
			end
			local enabledForKind = (anom.kind == "Bramble" and cfg.toys.autobramble)
				or (anom.kind == "Sunflower" and cfg.toys.autosunflower)
				or (anom.kind == "Bamboo" and cfg.toys.autobamboo)
				or (anom.kind ~= "Bramble" and anom.kind ~= "Sunflower" and anom.kind ~= "Bamboo" and cfg.toys.autojoinanomaly)
			if not enabledForKind then
				return
			end
			local bees = state.bees or 0
			if (anom.field == "Rose Field" and bees < 15) or (anom.field == "Bamboo Field" and bees < 5) then
				return
			end

			local savedPrio = {}
			for _, id in ipairs(ANOMALY_LOOT_IDS) do
				savedPrio[id] = tokenPriority.sprout[id]
				tokenPriority.sprout[id] = true
			end
			local enabledBloomsHere = false
			if anom.kind == "Bramble" and not connections:Get("blooms") then
				watchBlooms(true)
				enabledBloomsHere = true
			end

			b26.currentRunKind = anom.kind
			logger.log(string.format("Anomaly: Joining %s (%s)", tostring(anom.field), tostring(anom.kind)))
			local lastDodge = 0
			local bambooClimbMem = {}
			local okRun, errRun = pcall(function()
				while true do
					if not RunService.Heartbeat:Wait() then
						break
					end
					if state.stop then
						break
					end
					anom = b26.getActiveAnomaly(true)
					if not anom then
						break
					end
					b26.currentRunKind = anom.kind
					if anom.kind == "Bramble" and not cfg.toys.autobramble then
						break
					elseif anom.kind == "Sunflower" and not cfg.toys.autosunflower then
						break
					elseif anom.kind == "Bamboo" and not cfg.toys.autobamboo then
						break
					elseif anom.kind ~= "Bramble" and anom.kind ~= "Sunflower" and anom.kind ~= "Bamboo" and not cfg.toys.autojoinanomaly then
						break
					end

					setField(anom.field)
					if getFieldAt(getRootPart().Position) ~= currentField then
						goToField()
					end
					if cfg.autofarm.autosprinkler and farmState.field ~= anom.field then
						pcall(farmState.Handle, farmState)
					end

					if anom.kind == "Bramble" then
						if anom.phase == "endshow" then
							local hum = getHumanoid()
							if hum and distanceTo(ROSEBUD_CENTER, true) > 10 then
								hum:MoveTo(ROSEBUD_CENTER)
							end
							farmStep({ loot = true })
						elseif anom.phase == "loot" then
							farmStep({ loot = true, loot2 = true })
						else
							if shouldConvert() then
								convertHoney()
							else
								local avoidMap, wavePos, waveDist = collectBrambleHazards(anom)
								local hum = getHumanoid()
								local root = getRootPart()
								if hum and root and wavePos and waveDist < 16 and os.clock() - lastDodge > 0.35 then
									lastDodge = os.clock()
									hum.Jump = true
									local away = Vector3.new(root.Position.X - wavePos.X, 0, root.Position.Z - wavePos.Z)
									if away.Magnitude < 0.1 then
										away = Vector3.new(1, 0, 0)
									end
									local dodgePos = root.Position + away.Unit * 14
									local clampedX = math.clamp(dodgePos.X, -384, -276)
									local clampedZ = math.clamp(dodgePos.Z, 94, 160)
									hum:MoveTo(Vector3.new(clampedX, root.Position.Y, clampedZ))
								else
									local bPos, bDist = findSafeBrambleTarget(avoidMap)
									if hum and bPos and bDist and bDist > 6 and bDist < 90 then
										hum:MoveTo(bPos)
									end
									farmStep({ avoid = avoidMap, blooms = true, loot = true })
								end
							end
						end
					elseif anom.kind == "Sunflower" then
						if anom.phase == "loot" then
							farmStep({ loot = true, loot2 = true, skipoverlap = true })
						else
							if shouldConvert() then
								convertHoney()
							else
								local sfPart = workspace.FlowerZones:FindFirstChild("Sunflower Field")
								local sfBounds = getFieldBoundsXZ(sfPart)
								local goodPos, goodRadius, badList, avoidMap, nearestBad = readSunflowerBeams(anom, sfBounds)
								local hum = getHumanoid()
								local root = getRootPart()
								local recentlyBurned = (os.clock() - (anom.lastBurn or 0)) < 0.65

								if hum and root and (recentlyBurned or (nearestBad and nearestBad.dist < nearestBad.dangerR)) then
									local escTarget = nil
									if nearestBad and nearestBad.dist < nearestBad.dangerR + 2 then
										local ax, az = root.Position.X - nearestBad.pos.X, root.Position.Z - nearestBad.pos.Z
										local aLen = math.sqrt(ax * ax + az * az)
										if aLen < 0.1 then
											if goodPos then
												ax, az = goodPos.X - nearestBad.pos.X, goodPos.Z - nearestBad.pos.Z
												aLen = math.sqrt(ax * ax + az * az)
											end
											if aLen < 0.1 then
												ax, az, aLen = 1, 0, 1
											end
										end
										local ux, uz = ax / aLen, az / aLen
										local pushPos = clampPosToBounds(Vector3.new(
											nearestBad.pos.X + ux * (nearestBad.dangerR + 4.5),
											sfBounds and sfBounds.y or root.Position.Y,
											nearestBad.pos.Z + uz * (nearestBad.dangerR + 4.5)
										), sfBounds)
										if goodPos and horizDistXZ(goodPos, nearestBad.pos) > nearestBad.dangerR + 1 then
											local gx, gz = goodPos.X - root.Position.X, goodPos.Z - root.Position.Z
											local gLen = math.sqrt(gx * gx + gz * gz)
											if gLen > 0.1 and (ux * (gx / gLen) + uz * (gz / gLen)) > 0.35 then
												escTarget = computeSafeSunflowerStep(root.Position, goodPos, badList, sfBounds)
											else
												escTarget = pushPos
											end
										else
											escTarget = pushPos
										end
									elseif goodPos then
										escTarget = computeSafeSunflowerStep(root.Position, goodPos, badList, sfBounds)
									elseif sfBounds then
										escTarget = sfBounds.center
									end
									if escTarget then
										hum:Move(Vector3.zero, false)
										hum:MoveTo(escTarget)
										logger.moveSource("SunflowerEscape", escTarget)
									end
								elseif hum and root and goodPos then
									local dGood = horizDistXZ(root.Position, goodPos)
									local innerR = math.max(5.5, goodRadius - 4.5)
									local collectR = math.max(6.5, goodRadius - 2.5)
									if dGood > innerR then
										local stepPos = computeSafeSunflowerStep(root.Position, goodPos, badList, sfBounds)
										hum:Move(Vector3.zero, false)
										hum:MoveTo(stepPos)
										logger.moveSource("SunflowerBeam", stepPos)
									else
										farmStep({
											avoid = avoidMap,
											origin = goodPos,
											range = collectR,
											strictRange = true,
											loot = true,
											loot2 = true,
											skipoverlap = true,
											ignoreflower = true,
										})
										if root and horizDistXZ(root.Position, goodPos) > 4.5 then
											hum:Move(Vector3.zero, false)
											hum:MoveTo(clampPosToBounds(goodPos, sfBounds))
										end
									end
								else
									farmStep({ avoid = avoidMap, loot = true, skipoverlap = true })
								end
							end
						end
					elseif anom.kind == "Bamboo" then
						if anom.phase == "loot" then
							setBambooGlider(false)
							farmStep({ loot = true, loot2 = true, skipoverlap = true })
						else
							local bmState = readBambooState(anom)
							if bmState.isClaimed then
								setBambooGlider(false)
								anom.phase = "loot"
								anom.lootUntil = math.max(anom.lootUntil or 0, os.clock() + 10)
								farmStep({ loot = true, loot2 = true, skipoverlap = true })
							elseif bmState.isUnlocked and bmState.tokenPos and #bmState.solidShoots > 0 then
								local bfPart = workspace.FlowerZones:FindFirstChild("Bamboo Field")
								local bfBounds = getFieldBoundsXZ(bfPart)
								stepBambooClimb(anom, bmState, bambooClimbMem, bfBounds)
							else
								setBambooGlider(false)
								if shouldConvert() then
									convertHoney()
								else
									local farmOrigin = anom.centre
									local root = getRootPart()
									if #bmState.growingShoots > 0 and root then
										local bestG, bestD = nil, math.huge
										for _, gs in ipairs(bmState.growingShoots) do
											local d = horizDistXZ(root.Position, gs.pos)
											if d < bestD then
												bestD = d
												bestG = gs
											end
										end
										if bestG then
											farmOrigin = bestG.pos
										end
									end
									if farmOrigin then
										logger.observe("Bamboo Unlocking", 0.6, farmOrigin)
										farmStep({ origin = farmOrigin, range = 34, loot = true })
									else
										farmStep({ loot = true })
									end
								end
							end
						end
					else
						if anom.phase == "loot" then
							farmStep({ loot = true, loot2 = true })
						else
							if shouldConvert() then
								convertHoney()
							else
								farmStep({ loot = true })
							end
						end
					end
				end
			end)

			b26.currentRunKind = nil
			setBambooGlider(false)
			for _, id in ipairs(ANOMALY_LOOT_IDS) do
				tokenPriority.sprout[id] = savedPrio[id]
			end
			if enabledBloomsHere and not cfg.autofarm.farmblooms and not cfg.face.blooms then
				watchBlooms(false)
			end
			if not okRun and errRun ~= "return" then
				logger.warn("Anomaly handler:", errRun)
			end
			logger.log("Anomaly: Finished / returned to normal tasks.")
		end
	end
