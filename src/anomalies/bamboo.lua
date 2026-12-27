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
			-- Glider is disabled inside Bamboo Minigame (only close if already open)
			if want then
				return false
			end
			local gNav = state.gliderNav
			if not gNav or not gNav.hasActiveGlider then
				return false
			end
			if gNav.hasActiveGlider() then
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
					if child.Name ~= "HintArrow" and (child:IsA("Model") or child:IsA("BasePart")) then
						local plat = child:IsA("BasePart") and child
							or child:FindFirstChild("Platform")
							or child:FindFirstChild("Top")
							or child:FindFirstChild("Cap")
						if plat and plat:IsA("BasePart") then
							local solidAttr = child:GetAttribute("Solid")
							local lockedAttr = child:GetAttribute("Locked") == true
							local isSolid = (solidAttr == true) or (solidAttr == nil and plat.CanCollide == true)
							local shootId = tonumber(child:GetAttribute("ShootID")) or tonumber(string.match(child.Name, "%d+")) or 0
							local needVal = tonumber(child:GetAttribute("Need")) or 0
							local meterVal = tonumber(child:GetAttribute("Meter")) or 0
							-- Exact orientation-independent world-space topY and horizontal radius for dynamically spawned shoots
							local cf, sz = plat.CFrame, plat.Size
							local rx, ry, rz = cf.RightVector, cf.UpVector, cf.LookVector
							local extY = math.abs(rx.Y) * sz.X + math.abs(ry.Y) * sz.Y + math.abs(rz.Y) * sz.Z
							local extX = math.abs(rx.X) * sz.X + math.abs(ry.X) * sz.Y + math.abs(rz.X) * sz.Z
							local extZ = math.abs(rx.Z) * sz.X + math.abs(ry.Z) * sz.Y + math.abs(rz.Z) * sz.Z
							local topY = plat.Position.Y + extY * 0.5
							local rad = math.max(2.2, math.min(extX, extZ) * 0.5)
							local item = {
								model = child,
								plat = plat,
								pos = Vector3.new(plat.Position.X, topY, plat.Position.Z),
								topY = topY,
								radius = rad,
								shootId = shootId,
								need = needVal,
								meter = meterVal,
								locked = lockedAttr,
								solid = isSolid,
							}
							if isSolid then
								table.insert(solidShoots, item)
							end
							if not isSolid or (needVal > 0 and not lockedAttr and meterVal < needVal) then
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

		local function springAirTime(springRise, dy, grav)
			local g = math.max(1, grav or 192.5)
			local v0 = math.sqrt(2 * g * math.max(10, springRise or 40))
			local disc = v0 * v0 - 2 * g * math.max(0, dy or 0)
			if disc <= 0 then
				return v0 / g
			end
			return (v0 + math.sqrt(disc)) / g
		end

		local function planBambooRoute(solidShoots, tokenPos, springRise, walkSpeed, groundY, normalJumpH, grav)
			local n = #solidShoots
			local distToTok, costToTok, nextStep = {}, {}, {}
			for i = 1, n do
				distToTok[i] = math.huge
				costToTok[i] = math.huge
				nextStep[i] = nil
			end
			if n == 0 or not tokenPos then
				return { distToTok = distToTok, costToTok = costToTok, nextStep = nextStep, reachable = false }
			end

			-- Pure spring-bounce step-by-step routing (NO Glider): respects live shoot coordinates, topY, and actual WalkSpeed
			local ws = math.max(22, tonumber(walkSpeed) or 29)
			local maxTokUp = math.clamp(springRise - 1, 24, 42)
			local maxStepUp = math.clamp(springRise - 3, 22, 38)

			for i = 1, n do
				local s = solidShoots[i]
				local dy = tokenPos.Y - s.topY
				local dxz = horizDistXZ(s.pos, tokenPos)
				local maxTokXZ = math.clamp(ws * springAirTime(springRise, math.max(0, dy), grav) * 0.82, 22, 29)
				if dy <= maxTokUp and dxz <= maxTokXZ then
					local c = dxz + math.max(0, dy) * 0.6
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
							-- Prefer strictly ascending steps; allow level/slight-lateral step only if same top tier needs to bridge closer to Token
							if dy >= -1.5 and dy <= maxStepUp then
								local dxz = horizDistXZ(si.pos, sj.pos)
								local maxStepXZ = math.clamp(ws * springAirTime(springRise, math.max(0, dy), grav) * 0.85, 24, 31)
								if dxz <= maxStepXZ then
									local nd = distToTok[j] + 1
									local lateralPen = dy <= 0.5 and 22 or 0
									local nc = costToTok[j] + dxz + math.max(0, dy) * 0.4 + lateralPen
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

			-- Require an actual solid shoot path from a ground-jumpable entry shoot all the way to TokenPos
			local reachable = false
			local maxEntryY = (groundY or 19.7) + (normalJumpH or 11) + 4.5
			for i = 1, n do
				if distToTok[i] < math.huge and solidShoots[i].topY <= maxEntryY then
					reachable = true
					break
				end
			end

			return { distToTok = distToTok, costToTok = costToTok, nextStep = nextStep, reachable = reachable }
		end

		local function canClimbBambooNow(anom, bmState, bfBounds)
			if not bmState or not bmState.isUnlocked or not bmState.tokenPos or #bmState.solidShoots == 0 then
				return false, nil
			end
			local hum = getHumanoid()
			local ws = hum and hum.WalkSpeed or 29
			local groundY = bfBounds and (bfBounds.y - 3) or 19.7
			local grav = math.max(1, workspace.Gravity or 192.5)
			local jp = hum and ((hum.UseJumpPower ~= false) and (hum.JumpPower or 65) or math.sqrt(2 * grav * (hum.JumpHeight or 7.2))) or 65
			local normalJumpH = (jp * jp) / (2 * grav)
			local springCfg = anom and anom.spring or nil
			local springRise = tonumber(springCfg and springCfg.Height) or 40
			local route = planBambooRoute(bmState.solidShoots, bmState.tokenPos, springRise, ws, groundY, normalJumpH, grav)
			return route.reachable == true, route
		end

		local function steerBambooMoveTo(hum, myPos, destPos, stopDist)
			local dx, dz = destPos.X - myPos.X, destPos.Z - myPos.Z
			local hd = math.sqrt(dx * dx + dz * dz)
			if hd <= (stopDist or 1.4) then
				hum:MoveTo(myPos)
			elseif hd > 8 then
				local inv = 1 / hd
				hum:MoveTo(Vector3.new(myPos.X + dx * inv * 24, myPos.Y, myPos.Z + dz * inv * 24))
			else
				hum:MoveTo(Vector3.new(destPos.X, myPos.Y, destPos.Z))
			end
			return hd
		end

		local function stepBambooClimb(anom, bmState, climbMem, bfBounds, preRoute)
			local hum = getHumanoid()
			local root = getRootPart()
			if not hum or not root or hum.Health <= 0 then
				return
			end
			-- Strictly keep Glider closed during Bamboo Minigame
			setBambooGlider(false)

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
			local isAir = gNav and gNav.isAirborne and gNav.isAirborne(hum) or (hum.FloorMaterial == Enum.Material.Air)

			local grav = math.max(1, workspace.Gravity or 192.5)
			local jp = (hum.UseJumpPower ~= false) and (hum.JumpPower or 65) or math.sqrt(2 * grav * (hum.JumpHeight or 7.2))
			local normalJumpH = (jp * jp) / (2 * grav)
			local springCfg = anom and anom.spring or nil
			local springRise = tonumber(springCfg and springCfg.Height) or 40

			-- A. Direct Token Grab ONLY when truly close to Token (<= 15 st XZ) and at/near Token elevation
			local dTokXZ = horizDistXZ(myPos, tokenPos)
			if dTokXZ <= 15 and (myPos.Y >= tokenPos.Y - 5.5 or (vel.Y > 10 and myPos.Y >= tokenPos.Y - 12)) then
				steerBambooMoveTo(hum, myPos, tokenPos, 1.2)
				logger.observe("Bamboo -> Token", 0.5, tokenPos)
				return
			end

			local route = preRoute or planBambooRoute(solidShoots, tokenPos, springRise, hum.WalkSpeed, groundY, normalJumpH, grav)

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

			-- C. Descending onto a shoot -> brake cleanly onto platform center and prime JumpWindow (<0.06s) for max spring bounce
			if descShoot and not onShoot then
				if nowC - (climbMem.lastSpringFire or 0) >= 0.04 then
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
				steerBambooMoveTo(hum, myPos, descShoot.pos, math.max(1.4, descShoot.radius * 0.45))
				logger.observe("Bamboo Land #" .. tostring(descShoot.shootId), 0.5, descShoot.pos)
				return
			end

			-- D. Standing on a shoot -> trigger spring bounce purely via BambooMinigameListener JumpRequest (<0.06s sets v151=true)
			if onShoot then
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
					-- Fallback: pick highest reachable higher shoot nearby instead of leaping blindly to a far token
					local bestNext, bestScore = nil, math.huge
					for _, cand in ipairs(solidShoots) do
						if cand.shootId ~= onShoot.shootId and cand.topY > onShoot.topY + 0.5 and (cand.topY - onShoot.topY) <= springRise - 2 then
							local d = horizDistXZ(onShoot.pos, cand.pos)
							if d <= 30 then
								local sc = d + horizDistXZ(cand.pos, tokenPos) * 0.5
								if sc < bestScore then
									bestScore = sc
									bestNext = cand
								end
							end
						end
					end
					nextObj = bestNext or { pos = tokenPos, radius = 3.5, isToken = true, topY = tokenPos.Y }
				end
				climbMem.launchTarget = nextObj
				climbMem.launchUntil = nowC + 3.2

				-- Verified from BambooMinigameListener.luau: os.clock() - u85 <= 0.06 sets v151=true without opening Glider
				if nowC - (climbMem.lastSpringFire or 0) >= 0.04 then
					climbMem.lastSpringFire = nowC
					triggerBambooSpringJump(hum, false)
				end

				local dwell = nowC - (climbMem.onShootSince or nowC)
				if dwell > 2.2 then
					hum:MoveTo(nextObj.pos)
				else
					local toNext = Vector3.new(nextObj.pos.X - onShoot.pos.X, 0, nextObj.pos.Z - onShoot.pos.Z)
					local bias = toNext.Magnitude > 0.1 and (toNext.Unit * math.min(onShoot.radius * 0.35, 1.5)) or Vector3.zero
					local holdPos = Vector3.new(onShoot.pos.X + bias.X, onShoot.topY, onShoot.pos.Z + bias.Z)
					steerBambooMoveTo(hum, myPos, holdPos, 1.2)
				end
				logger.observe("Bamboo Bounce #" .. tostring(onShoot.shootId), 0.5, onShoot.pos)
				return
			end

			-- E. Airborne after bouncing -> steer cleanly on Walk air-control to next shoot or Token (ZERO Glider!)
			if feetY > groundY + 3.5 and climbMem.launchTarget and nowC < (climbMem.launchUntil or 0) then
				local tgt = climbMem.launchTarget
				if tgt.isToken then
					steerBambooMoveTo(hum, myPos, tokenPos, 1.2)
					logger.observe("Bamboo Air -> Token", 0.5, tokenPos)
					return
				else
					-- Re-evaluate if target shoot disappeared; steer straight to its live platform center & brake overhead
					local tgtRad = tgt.radius or 3
					local stopR = math.max(1.5, tgtRad * 0.50)
					local dTgtXZ = steerBambooMoveTo(hum, myPos, tgt.pos, stopR)
					if dTgtXZ <= tgtRad + 1.2 and vel.Y < -1 and feetY <= tgt.topY + 14 and (nowC - (climbMem.lastSpringFire or 0)) >= 0.04 then
						climbMem.lastSpringFire = nowC
						triggerBambooSpringJump(hum, false)
					end
					logger.observe("Bamboo Air -> #" .. tostring(tgt.shootId), 0.5, tgt.pos)
					return
				end
			end

			-- F. On the ground -> pick best jumpable entry shoot (lowest hops to Token, reachable by normal jump)
			climbMem.lastShootId = nil
			local entryShoot, bestScore = nil, math.huge
			for i = 1, #solidShoots do
				local s = solidShoots[i]
				local heightDelta = s.topY - groundY
				local hops = route.distToTok[i] or math.huge
				if heightDelta <= normalJumpH + 2.8 and hops < math.huge then
					local sc = hops * 100 + (route.costToTok[i] or 0) * 0.35 + horizDistXZ(myPos, s.pos) * 0.30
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
			if nowC - (climbMem.lastGroundTryAt or 0) > 2.2 then
				climbMem.lastGroundTryAt = nowC
				climbMem.approachAngleIdx = ((climbMem.approachAngleIdx or 0) + 1) % 6
			end

			if dEntryXZ < entryShoot.radius + 2.4 and not isAir then
				-- Too close under the bamboo cap -> back out slightly to get a clean jump arc onto the top
				local ang = (climbMem.approachAngleIdx or 0) * (math.pi / 3)
				local away = Vector3.new(myPos.X - entryShoot.pos.X, 0, myPos.Z - entryShoot.pos.Z)
				local dir = away.Magnitude > 0.2 and away.Unit or Vector3.new(math.cos(ang), 0, math.sin(ang))
				if (climbMem.approachAngleIdx or 0) > 0 then
					local c, sn = math.cos(ang), math.sin(ang)
					dir = Vector3.new(dir.X * c - dir.Z * sn, 0, dir.X * sn + dir.Z * c)
				end
				local backPos = clampPosToBounds(Vector3.new(
					entryShoot.pos.X + dir.X * (entryShoot.radius + 6.0),
					bfBounds and bfBounds.y or myPos.Y,
					entryShoot.pos.Z + dir.Z * (entryShoot.radius + 6.0)
				), bfBounds)
				hum:MoveTo(backPos)
				logger.observe("Bamboo Approach #" .. tostring(entryShoot.shootId), 0.5, backPos)
			elseif dEntryXZ <= entryShoot.radius + 7.8 then
				steerBambooMoveTo(hum, myPos, entryShoot.pos, 1.0)
				if not isAir and (nowC - (climbMem.lastSpringFire or 0)) >= 0.22 then
					climbMem.lastSpringFire = nowC
					triggerBambooSpringJump(hum, true)
					climbMem.launchTarget = entryShoot
					climbMem.launchUntil = nowC + 2.4
				end
				logger.observe("Bamboo Jump -> #" .. tostring(entryShoot.shootId), 0.5, entryShoot.pos)
			else
				hum:MoveTo(entryShoot.pos)
				logger.observe("Bamboo Entry #" .. tostring(entryShoot.shootId), 0.5, entryShoot.pos)
			end
		end
