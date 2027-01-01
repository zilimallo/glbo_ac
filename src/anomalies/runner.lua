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

		-- @include src/anomalies/bamboo.lua

		-- @include src/anomalies/sunflower.lua

		-- @include src/anomalies/bramble.lua

		-- @include src/runes/activate.lua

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
			if logger.setTask then logger.setTask("Anomaly", tostring(anom.kind) .. " @ " .. tostring(anom.field)) end
			logger.log(string.format("Anomaly: Joining %s (%s)", tostring(anom.field), tostring(anom.kind)))
			local lastDodge = 0
			local bambooClimbMem = {}
			local bambooHum0 = anom.kind == "Bamboo" and getHumanoid() or nil
			local bambooPrevAutoJump = bambooHum0 and bambooHum0.AutoJumpEnabled or nil
			if bambooHum0 then
				pcall(function() bambooHum0.AutoJumpEnabled = false end)
			end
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
					local rootLoop = getRootPart()
					local needGoField = not rootLoop or getFieldAt(rootLoop.Position) ~= currentField
					local inBambooSky = false
					if anom.kind == "Bamboo" and rootLoop then
						local bfPart0 = workspace.FlowerZones:FindFirstChild("Bamboo Field")
						local bfB0 = getFieldBoundsXZ(bfPart0)
						if bfB0 then
							local rp = rootLoop.Position
							if rp.X >= bfB0.minX - 18 and rp.X <= bfB0.maxX + 18 and rp.Z >= bfB0.minZ - 18 and rp.Z <= bfB0.maxZ + 18 and rp.Y >= bfB0.y - 10 and rp.Y <= bfB0.y + 175 then
								needGoField = false
								if rp.Y > bfB0.y + 8 then
									inBambooSky = true
								end
							end
						end
					end
					if needGoField then
						goToField()
					end
					if not inBambooSky and cfg.autofarm.autosprinkler and farmState.field ~= anom.field then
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
							logger.observe("Sunflower Loot", 0.6)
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
								local lvl = tonumber(anom.level) or 1
								local recentlyBurned = (os.clock() - (anom.lastBurn or 0)) < 0.55
								local safeGoodSpot, goodHasSafeSpot = pickSafeGoodBeamSpot(goodPos, goodRadius, badList, sfBounds)
								local inDanger = nearestBad and nearestBad.dist < nearestBad.dangerR

								if hum and root and (recentlyBurned or inDanger) then
									local escTarget = pickSunflowerEscapeSpot(root.Position, goodHasSafeSpot and safeGoodSpot or nil, badList, sfBounds)
									hum:Move(Vector3.zero, false)
									hum:MoveTo(escTarget)
									logger.moveSource("SunflowerDodge", escTarget)
									logger.observe(string.format("Sunflower Lv%d Dodge", lvl), 0.5, escTarget)
								elseif hum and root and safeGoodSpot and goodHasSafeSpot then
									local dGoal = horizDistXZ(root.Position, safeGoodSpot)
									local dGoodCenter = goodPos and horizDistXZ(root.Position, goodPos) or dGoal
									local stayR = math.max(4.5, goodRadius - 4.0)
									if dGoodCenter > stayR or dGoal > 6.5 then
										local stepPos = computeSafeSunflowerStep(root.Position, safeGoodSpot, badList, sfBounds)
										hum:Move(Vector3.zero, false)
										hum:MoveTo(stepPos)
										logger.moveSource("SunflowerBeam", stepPos)
										logger.observe(string.format("Sunflower Lv%d -> Good", lvl), 0.5, safeGoodSpot)
									else
										logger.observe(string.format("Sunflower Lv%d Good Beam", lvl), 0.5, safeGoodSpot)
										local collectR = math.max(5.5, goodRadius - 3.0)
										farmStep({
											avoid = avoidMap,
											origin = safeGoodSpot,
											range = collectR,
											strictRange = true,
											loot = true,
											loot2 = true,
											skipoverlap = true,
											ignoreflower = true,
										})
										if root and horizDistXZ(root.Position, safeGoodSpot) > 5.0 then
											hum:Move(Vector3.zero, false)
											hum:MoveTo(safeGoodSpot)
										end
									end
								elseif hum and root and goodPos and not goodHasSafeSpot then
									-- Entire Good Beam is temporarily covered by lethal red beams -> wait safely right outside it!
									local waitSpot = pickSunflowerEscapeSpot(root.Position, goodPos, badList, sfBounds)
									hum:Move(Vector3.zero, false)
									hum:MoveTo(waitSpot)
									logger.observe(string.format("Sunflower Lv%d Wait Safe", lvl), 0.5, waitSpot)
								else
									logger.observe(string.format("Sunflower Lv%d", lvl), 0.5)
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
							local bfPart = workspace.FlowerZones:FindFirstChild("Bamboo Field")
							local bfBounds = getFieldBoundsXZ(bfPart)
							local canClimb, bmRoute = canClimbBambooNow(anom, bmState, bfBounds)
							if bmState.isClaimed then
								setBambooGlider(false)
								anom.phase = "loot"
								anom.lootUntil = math.max(anom.lootUntil or 0, os.clock() + 10)
								farmStep({ loot = true, loot2 = true, skipoverlap = true })
							elseif canClimb or (bmState.isUnlocked and #bmState.solidShoots > 0 and #bmState.growingShoots == 0 and bmState.tokenPos ~= nil) then
								stepBambooClimb(anom, bmState, bambooClimbMem, bfBounds, bmRoute)
							else
								setBambooGlider(false)
								if shouldConvert() then
									convertHoney()
								else
									local farmOrigin = anom.centre
									local root = getRootPart()
									local groundY = bfBounds and (bfBounds.y - 3) or 19.7
									if #bmState.growingShoots > 0 and root then
										-- Prioritize the growing shoot closest to finishing (highest Meter/Need) to unlock tiers fast
										local bestG, bestScore = nil, -math.huge
										for _, gs in ipairs(bmState.growingShoots) do
											local pct = (gs.need and gs.need > 0) and (math.clamp((gs.meter or 0) / gs.need, 0, 1)) or 0
											local d = horizDistXZ(root.Position, gs.pos)
											local sc = pct * 100 - d * 0.6
											if sc > bestScore then
												bestScore = sc
												bestG = gs
											end
										end
										if bestG then
											farmOrigin = clampPosToBounds(Vector3.new(bestG.pos.X, bfBounds and bfBounds.y or bestG.pos.Y, bestG.pos.Z), bfBounds)
										end
									else
										-- Fallback to HintArrow position if all visible shoots are solid while Status is still Locked
										local hap = workspace:FindFirstChild("Happenings")
										local bmFolder = hap and hap:FindFirstChild("BambooMinigame")
										local hint = bmFolder and bmFolder:FindFirstChild("HintArrow")
										local hintPos = hint and b26.getPos(hint) or nil
										if hintPos then
											farmOrigin = clampPosToBounds(Vector3.new(hintPos.X, bfBounds and bfBounds.y or hintPos.Y, hintPos.Z), bfBounds)
										end
									end

									-- Avoid stepping onto low solid spring shoots while farming pollen so we don't get bounced 40 st into the sky
									local shootAvoid = {}
									for _, ss in ipairs(bmState.solidShoots) do
										if ss.topY <= groundY + 14 and (not farmOrigin or horizDistXZ(ss.pos, farmOrigin) > ss.radius + 3.5) then
											shootAvoid[Vector3.new(ss.pos.X, bfBounds and bfBounds.y or ss.pos.Y, ss.pos.Z)] = ss.radius + 3.5
										end
									end

									if farmOrigin then
										logger.observe(bmState.isUnlocked and "Bamboo Growing Shoots" or "Bamboo Unlocking", 0.6, farmOrigin)
										farmStep({ origin = farmOrigin, range = 20, strictRange = true, avoid = shootAvoid, loot = true })
									else
										farmStep({ avoid = shootAvoid, loot = true })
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
			if bambooHum0 and bambooHum0.Parent and bambooPrevAutoJump ~= nil then
				pcall(function() bambooHum0.AutoJumpEnabled = bambooPrevAutoJump end)
			end
			for _, id in ipairs(ANOMALY_LOOT_IDS) do
				tokenPriority.sprout[id] = savedPrio[id]
			end
			if enabledBloomsHere and not cfg.autofarm.farmblooms and not cfg.face.blooms then
				watchBlooms(false)
			end
			if not okRun and errRun ~= "return" then
				logger.warn("Anomaly handler:", errRun)
			end
			if logger.clearTask then logger.clearTask("Anomaly") end
			logger.log("Anomaly: Finished / returned to normal tasks.")
		end
	end
