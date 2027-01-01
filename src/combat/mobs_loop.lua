		local function v130(v131, v132, v133)
			if v132 then
				for k in pairs(tracked.clouds) do
					local Plane = k:FindFirstChild("Plane")
					if not Plane or not ((v132 - Plane.Position).magnitude < 10) then
						continue
					end
					return true
				end
			end

			if not v133 then
				for k in pairs(tracked.windymob) do
					local value = k.Level.Value
					if cfg.combat.windymin <= value and value <= cfg.combat.windymax and (not v131 or getFieldAt(k.HumanoidRootPart.Position) == v131) then
						return true
					end
				end
			end
		end

		v127 = function()
			local combat = cfg.combat
			local bees = state.bees

			if not (not cfg.stickbug.enabled or cfg.vars.movement ~= "Tween") then
				stickBugChallenge()
			end

			if not (not combat.killkingbeetle or not (not combat.babylove or buffs.BabyLove)) then
				local ok5 = not toyUse.time.kingbeetle

				if not ok5 then
					local kingbeetle = toyUse.time.kingbeetle
					ok5 = not not (os.clock() - kingbeetle > 600)
				end

				if not (not ok5 or mobCooldown(monsterSpawners["King Beetle Cave"])) then
					if not (not cfg.combat.demonmask or not cfg.combat.dmwhitelist or not cfg.combat.dmwhitelist["King Beetle"]) then
						if not localPlayer.Character:FindFirstChild("Demon Mask") then
							equipAccessory("Demon Mask")
						end
					end

					if logger.setTask then logger.setTask("Boss", "King Beetle") end
					logger.log("Killing King Beetle")
					goTo(Vector3.new(182, 9, 150), "King Beetle")
					local now, v131 = os.clock()

					while not v131 and os.clock() - now < 2 do
						if not RunService.Heartbeat:Wait() then
							break
						end

						for k in pairs(tracked.kingbeetle) do
							local Target = k:FindFirstChild("Target")
							if not (not Target or not Target.Value or Target.Value.Name ~= localPlayer.Name) then
								v131 = k
								break
							end
						end
					end

					if not v131 then
						toyUse.time.kingbeetle = os.clock()
						v127()
						return
					end

					local vector2 = Vector3.new(132, 5, 160)
					local vector3 = Vector3.new(232, 5, 160)
					local vector4 = Vector3.new(132, 5, 220)
					local vector5 = Vector3.new(232, 5, 220)
					local vector6 = Vector3.new(122, 5, 180)
					local vector7 = Vector3.new(242, 5, 180)
					local vector8 = Vector3.new(182, 5, 240)
					local vector9 = Vector3.new(182, 5, 150)
					local v132 = "down"
					local now2 = os.clock()
					state.stopfasttween = true
					reportStatus(3)

					while not (not v131.Parent or getHumanoid().Health == 0 or not (os.clock() - now2 < 300)) do
						if not RunService.Heartbeat:Wait() then
							break
						end

						local ok, result = pcall(function()
							local function waitBeetle(sec)
								local t0 = os.clock()
								while os.clock() - t0 < sec do
									if not v131.Parent or getHumanoid().Health == 0 then
										return
									end
									task.wait(0.1)
								end
							end
							if v132 == "down" then
								v132 = "right"
								walkTo(vector2, true, 8)
								if not v131.Parent then return end
								walkTo(vector6, true, 8)
								waitBeetle(1)
							elseif v132 == "right" then
								v132 = "up"
								walkTo(vector4, true, 8)
								if not v131.Parent then return end
								walkTo(vector8, true, 8)
								waitBeetle(1)
							elseif v132 ~= "up" then
								if v132 == "left" then
									v132 = "down"
									walkTo(vector3, true, 8)
									if not v131.Parent then return end
									walkTo(vector9, true, 8)
									waitBeetle(1)
								end
							else
								v132 = "left"
								walkTo(vector5, true, 8)
								if not v131.Parent then return end
								walkTo(vector7, true, 8)
								waitBeetle(1)
							end
						end)

						if not ok and result ~= "return" then
							task.wait()
							logger.warn(result)
						end
					end

					if getHumanoid().Health == 0 or os.clock() - now2 >= 300 then
						toyUse.time.kingbeetle = os.clock()
						state.stopfasttween = nil
						v127()
						return
					end

					local options = {
						ignorefield = true,
						ignoreflower = true,
						origin = Vector3.new(182, 5, 195),
						ignoreprio = true,
						loot2 = true,
						loot = true,
						checkheight = true,
						strictRange = true,
						range = 72,
					}

					local now3 = os.clock()
					local lastLootSeen = now3
					local stats = discord.stats
					stats["Total Boss Kills"] = stats["Total Boss Kills"] + 1
					if logger.observe then
						logger.observe("Loot > King Beetle", 12, options.origin)
					end

					while os.clock() - now3 < 12 do
						if getHumanoid().Health == 0 or state.stop then
							break
						end
						if not RunService.Heartbeat:Wait() then
							break
						end
						local bestTok, fbTok = tokenSys.pick(options)
						if bestTok or fbTok then
							lastLootSeen = os.clock()
						elseif os.clock() - now3 >= 2.8 and os.clock() - lastLootSeen >= 1.2 then
							break
						end
						farmStep(options)
					end

					if logger.endAction then
						logger.endAction("Loot > ")
					end
					state.stopfasttween = nil
				end
			end

			if not (not combat.killtunnelbear or not (not not (bees >= 15) and (not combat.babylove or buffs.BabyLove))) then
				local ok3 = not toyUse.time.tunnelbear

				if not ok3 then
					local tunnelbear = toyUse.time.tunnelbear
					ok3 = not not (os.clock() - tunnelbear > 600)
				end

				if not (not ok3 or mobCooldown(monsterSpawners.TunnelBear)) then
					if not (not cfg.combat.demonmask or not cfg.combat.dmwhitelist or not cfg.combat.dmwhitelist["Tunnel Bear"]) then
						if not localPlayer.Character:FindFirstChild("Demon Mask") then
							equipAccessory("Demon Mask")
						end
					end

					if cfg.vars.movement == "Walk" then
						local platform = state.platform

						if not platform then
							local Part = Instance.new("Part")
							state.platform = Part
							Part.Anchored = true
							Part.CanCollide = true
							Part.Transparency = 1
							Part.Position = Vector3.new(284.25, 75, -61)
							Part.Orientation = Vector3.new(135, 0, 0)
							Part.Size = Vector3.new(10, 1, 30)
							Part.Parent = workspace
						else
							platform.Position = Vector3.new(284.25, 75, -61)
							platform.Orientation = Vector3.new(135, 0, 0)
							platform.Size = Vector3.new(10, 1, 30)
						end
					end

					reportStatus(3)
					if logger.setTask then logger.setTask("Boss", "Tunnel Bear") end
					logger.log("Killing Tunnel Bear")
					local vector2 = Vector3.new(403, 7, -37)
					goTo(vector2, "Tunnel Bear")
					local now = os.clock()
					local v131 = nil
					local v132 = nil
					local v133 = nil

					while not v131 and os.clock() - now < 2 do
						if not RunService.Heartbeat:Wait() then
							break
						end

						for k in pairs(tracked.tunnelbear) do
							local Target = k:FindFirstChild("Target")
							local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

							if not (not HumanoidRootPart or not Target or not Target.Value or Target.Value.Name ~= localPlayer.Name) then
								v131 = k
								v132 = HumanoidRootPart
								break
							end
						end
					end

					if not v131 then
						if cfg.vars.movement == "Walk" then
							getHumanoid().Health = 0
							localPlayer.CharacterAdded:Wait()
							task.wait(1)
						end

						toyUse.time.tunnelbear = os.clock()
						v127()
						return
					end

					state.stopfasttween = true

					while not (not v131.Parent or getHumanoid().Health == 0 or not (os.clock() - now < 150)) do
						if RunService.Heartbeat:Wait() then
							local ok, result = pcall(function()
								if not v133 or v133 == 8 then
									walkTo(vector2, true, 8)
									v133 = 0
								elseif v133 == 1 then
									walkTo(vector2 + Vector3.new(50, 0, 0), true, 8)
								elseif v133 == 2 then
									walkTo(vector2 + Vector3.new(100, 0, 0), true, 8)
								elseif v133 == 3 then
									walkTo(vector2 + Vector3.new(150, 0, 0), true, 8)
								elseif v133 == 4 then
									walkTo(vector2 + Vector3.new(150, 0, -22), true, 8)
									walkTo(vector2 + Vector3.new(100, 0, -22), true, 8)
								elseif v133 == 5 then
									walkTo(vector2 + Vector3.new(50, 0, -22), true, 8)
								elseif v133 ~= 6 then
									if v133 == 7 then
										walkTo(vector2, true, 8)
										walkTo(vector2 + Vector3.new(50, 0, 0), true, 8)
										v133 = 1
									end
								else
									walkTo(vector2 + Vector3.new(0, 0, -22), true, 8)
								end
							end)

							if not ok and result ~= "return" then
								task.wait()
								logger.warn(result)
							end

							while not (not v131.Parent or not (distanceTo(v132.Position, true) > 25)) do
								RunService.Heartbeat:Wait()
							end

							v133 += 1
							if v131.Parent then
								continue
							end
						end

						break
					end

					if not (cfg.vars.movement ~= "Walk" or not (os.clock() - now >= 150)) then
						getHumanoid().Health = 0
						localPlayer.CharacterAdded:Wait()
						task.wait(1)
					end

					if getHumanoid().Health == 0 or os.clock() - now >= 150 then
						toyUse.time.tunnelbear = os.clock()
						state.stopfasttween = nil
						v127()
						return
					end

					local options = {
						origin = Vector3.new(550, 5, -50),
						ignoreprio = true,
						loot2 = true,
						loot = true,
						range = 200,
						ignorefield = true,
						ignoreflower = true,
						checkheight = true,
						strictRange = true,
					}

					local now2 = os.clock()
					local stats = discord.stats
					stats["Total Boss Kills"] = stats["Total Boss Kills"] + 1

					while os.clock() - now2 < 10 do
						if RunService.Heartbeat:Wait() then
							farmStep(options)
							continue
						end
						break
					end

					state.stopfasttween = nil

					if cfg.vars.movement == "Walk" then
						getHumanoid().Health = 0
						localPlayer.CharacterAdded:Wait()
						task.wait(1)
					end
				end
			end

			if not (not combat.killcrab or bees ~= 35) then
				local ok = not toyUse.time.crab

				if not ok then
					local crab = toyUse.time.crab
					ok = not not (os.clock() - crab > 600)
				end

				if not (not ok or mobCooldown(monsterSpawners.CoconutCrab)) then
					if not (not cfg.combat.demonmask or not cfg.combat.dmwhitelist or not cfg.combat.dmwhitelist["Coconut Crab"]) then
						if not localPlayer.Character:FindFirstChild("Demon Mask") then
							equipAccessory("Demon Mask")
						end
					end

					if logger.setTask then logger.setTask("Boss", "Coconut Crab") end
					logger.log("Killing Coconut Crab")
					setField("Coconut Field")

					if cfg.combat.crabmethod ~= "Tween" then
						goToField()
						local now, v131, v132 = os.clock()
						state.coconuts = 0

						while not v131 and os.clock() - now < 6 do
							if not RunService.Heartbeat:Wait() then
								break
							end

							for k in pairs(tracked.cococrab) do
								local Target = k:FindFirstChild("Target")
								local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

								if not (not HumanoidRootPart or not Target or not Target.Value or Target.Value.Name ~= localPlayer.Name) then
									v132 = HumanoidRootPart
									v131 = k
									break
								end
							end
						end

						if not v131 then
							toyUse.time.crab = os.clock()
							v127()
							return
						end

						local v133 = nil
						local target2 = nil
						state.stopfasttween = true
						reportStatus(3)

						while not (not v131.Parent or getHumanoid().Health == 0) do
							if not RunService.Heartbeat:Wait() then
								break
							end

							local ok2, result = pcall(function()
								goToField()
								local coconutCrab = cfg.combat.stingers and cfg.combat.wlstingers and cfg.combat.wlstingers["Coconut Crab"]
								local coconutCrab2 = cfg.combat.starsaw and cfg.combat.wlstarsaw and cfg.combat.wlstarsaw["Coconut Crab"]

								logger.stingerRoute((coconutCrab or coconutCrab2) and "Combat" or "Combat (Off)")
								if not (not coconutCrab and not coconutCrab2 and not cfg.combat.craboil) then
									useItems({ Skip = true, Stingers = coconutCrab, Starsaw = coconutCrab2, Oil = cfg.combat.craboil })
								end

								local v135 = { [v132.Position] = 50 }

								for k, crabcoconut in pairs(tracked.crabcoconuts) do
									v135[k] = crabcoconut
								end

								for i = 1, 5 do
									v135[v132.Position + Vector3.new(30 * i, 0, 0)] = 30
									v135[v132.Position + Vector3.new(30 * -i, 0, 0)] = 30
								end

								if state.coconuts == 0 or state.coconuts >= 8 then
									state.coconuts = 0

									for i = 1, 4 do
										v135[v132.Position + Vector3.new(0, 0, 40 * i)] = 40
										v135[v132.Position + Vector3.new(0, 0, 40 * -i)] = 40
									end
								end

								local constraints = { nowait = true, avoid = v135, skipoverlap = true }

								if not (not collectTarget(constraints) and (not target2 or not (distanceTo(target2, true) < 4))) then
									v133 = nil
								end

								if (not v133 or os.clock() - nextMoveTime > 2) and not collectTarget(constraints) then
									local target = randomFieldPosition(constraints, nil, true)

									if not target then
										nextMoveTime = os.clock() + 2.1
									elseif distanceTo(target, true) > 5 then
										target2 = target
										v133 = true
										nextMoveTime = os.clock()
										getHumanoid():MoveTo(target)
									else
										nextMoveTime = os.clock() + 1.9
									end
								end
							end)

							if not ok2 and result ~= "return" then
								task.wait()
								logger.warn(result)
							end
						end

						if getHumanoid().Health == 0 then
							toyUse.time.crab = os.clock()
							state.stopfasttween = nil
							v127()
							return
						end
					else
						local vector2 = Vector3.new(-258, 106, 483)
						local platform = state.platform

						if not platform then
							platform = Instance.new("Part")
							state.platform = platform
							platform.Anchored = true
							platform.CanCollide = true
							platform.Transparency = 1
							platform.Size = vector + Vector3.new(10, 1, 10)
							platform.Position = vector2
							platform.Parent = workspace
						else
							platform.Orientation = Vector3.new(0, 0, 0)
							platform.Size = vector + Vector3.new(10, 1, 10)
							platform.Position = vector2
						end

						if distanceTo(vector2) > 50 then
							goTo(Vector3.new(-450, 123, 483), "Crab Wait")
							task.wait(8)
						end

						goTo(vector2 + Vector3.new(0, 10, 0), "Crab Platform")
						local now, v131 = os.clock()

						while not v131 and os.clock() - now < 6 do
							if not RunService.Heartbeat:Wait() then
								break
							end

							for k in pairs(tracked.cococrab) do
								local Target = k:FindFirstChild("Target")
								if not (not Target or not Target.Value or Target.Value.Name ~= localPlayer.Name) then
									v131 = k
									break
								end
							end
						end

						if not v131 then
							toyUse.time.crab = os.clock()
							v127()
							return
						end

						state.stopfasttween = true
						reportStatus(3)

						while not (not v131.Parent or getHumanoid().Health == 0) do
							if not RunService.Heartbeat:Wait() then
								break
							end

							local ok2, result = pcall(function()
								local y = vector2.Y

								if math.abs(getRootPart().Position.Y - y) > 10 then
									goTo(vector2 + Vector3.new(0, 5, 0), "Crab Platform")
								end

								local coconutCrab = cfg.combat.stingers and cfg.combat.wlstingers and cfg.combat.wlstingers["Coconut Crab"]
								local coconutCrab2 = cfg.combat.starsaw and cfg.combat.wlstarsaw and cfg.combat.wlstarsaw["Coconut Crab"]

								logger.stingerRoute((coconutCrab or coconutCrab2) and "Combat" or "Combat (Off)")
								if not (not coconutCrab and not coconutCrab2 and not cfg.combat.craboil) then
									useItems({ Skip = true, Stingers = coconutCrab, Starsaw = coconutCrab2, Oil = cfg.combat.craboil })
								end

								farmStep({ combatStep = true,
									origin = vector2,
									loot = true,
									range = 30,
									ignorefield = true,
									ignoreflower = true,
									checkheight = true,
								})
							end)

							if not ok2 and result ~= "return" then
								task.wait()
								logger.warn(result)
							end
						end

						platform:Destroy()
						local ok2 = nil

						for i = 1, 4 do
							ok2 = ok2 or pcall(goToField)
						end

						if not ok2 then
							toyUse.time.crab = os.clock()
							state.stopfasttween = nil
							v127()
							return
						end
					end

					local now = os.clock()
					local stats = discord.stats
					stats["Total Boss Kills"] = stats["Total Boss Kills"] + 1

					while os.clock() - now < 40 do
						if not RunService.Heartbeat:Wait() then
							break
						end
						goToField()
						farmStep({ loot = true })
					end

					state.stopfasttween = nil
				end
			end

			if not (not combat.killcommando and not combat.commandohelp or cfg.vars.movement ~= "Tween") then
				killCommando()
			end

			if state.beesmas and not (not cfg.beesmas.snowbear or not (bees >= 5)) then
				local v131 = nil
				local v132 = nil

				for k in pairs(tracked.snowbear) do
					local Target = k:FindFirstChild("Target")

					if not (not Target or not Target.Value or Target.Value.Name ~= localPlayer.Name) then
						local now = os.clock()
						local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

						while not HumanoidRootPart and not (not k.Parent or not (os.clock() - now < 1)) do
							HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")
							RunService.Heartbeat:Wait()
						end

						if not (not HumanoidRootPart or not k.Parent) then
							v131 = k
							v132 = HumanoidRootPart
							break
						end
					end
				end

				if not v131 then
					if toyUse:Do("Snowbear", true) then
						if not (not cfg.combat.demonmask or not cfg.combat.dmwhitelist or not cfg.combat.dmwhitelist.Snowbear) then
							if not localPlayer.Character:FindFirstChild("Demon Mask") then
								equipAccessory("Demon Mask")
							end
						end

						if toyUse:Do("Snowbear") then
							local now = os.clock()
							local exitTo = nil

							while true do
								if not (os.clock() - now < 4) then
									exitTo = 1
									break
								else
									if not RunService.Heartbeat:Wait() then
										exitTo = 1
										break
									else
										local exitTo2 = nil

										for k in pairs(tracked.snowbear) do
											local Target = k:FindFirstChild("Target")
											if not (not Target or not Target.Value or Target.Value.Name ~= localPlayer.Name) then
												exitTo2 = 1
												break
											end
										end

										if exitTo2 ~= 1 then
											continue
										end
									end

									break
								end
							end

							if exitTo ~= 1 then
								v127()
								return
							end
						end
					end
				else
					if not (not cfg.combat.demonmask or not cfg.combat.dmwhitelist or not cfg.combat.dmwhitelist.Snowbear) then
						if not localPlayer.Character:FindFirstChild("Demon Mask") then
							equipAccessory("Demon Mask")
						end
					end

					reportStatus(3)
					if logger.setTask then logger.setTask("Boss", "Snowbear") end
					logger.log("Killing Snowbear")
					local stats = discord.stats
					stats["Total Boss Kills"] = stats["Total Boss Kills"] + 1
					setField("Spider Field")
					local now = os.clock()

					local fCenter = position
					local fSize = vector
					local hx = math.max(12, fSize.X * 0.5 - 7)
					local hz = math.max(12, fSize.Z * 0.5 - 7)
					local ring = {
						Vector3.new(fCenter.X - hx, fCenter.Y, fCenter.Z - hz),
						Vector3.new(fCenter.X - hx * 0.5, fCenter.Y, fCenter.Z - hz),
						Vector3.new(fCenter.X, fCenter.Y, fCenter.Z - hz),
						Vector3.new(fCenter.X + hx * 0.5, fCenter.Y, fCenter.Z - hz),
						Vector3.new(fCenter.X + hx, fCenter.Y, fCenter.Z - hz),
						Vector3.new(fCenter.X + hx, fCenter.Y, fCenter.Z - hz * 0.5),
						Vector3.new(fCenter.X + hx, fCenter.Y, fCenter.Z),
						Vector3.new(fCenter.X + hx, fCenter.Y, fCenter.Z + hz * 0.5),
						Vector3.new(fCenter.X + hx, fCenter.Y, fCenter.Z + hz),
						Vector3.new(fCenter.X + hx * 0.5, fCenter.Y, fCenter.Z + hz),
						Vector3.new(fCenter.X, fCenter.Y, fCenter.Z + hz),
						Vector3.new(fCenter.X - hx * 0.5, fCenter.Y, fCenter.Z + hz),
						Vector3.new(fCenter.X - hx, fCenter.Y, fCenter.Z + hz),
						Vector3.new(fCenter.X - hx, fCenter.Y, fCenter.Z + hz * 0.5),
						Vector3.new(fCenter.X - hx, fCenter.Y, fCenter.Z),
						Vector3.new(fCenter.X - hx, fCenter.Y, fCenter.Z - hz * 0.5),
					}
					local ringN = #ring
					local orbitDir = 1
					local lastFlipAt = 0
					local lastDodgeJumpAt = 0
					local lastScanAt = 0
					local lastHudAt = 0
					local lastHudLbl = nil
					local cachedSnowballs = {}

					local function setSnowHud(lbl, goal)
						local t = os.clock()
						if lbl ~= lastHudLbl or (t - lastHudAt) >= 0.25 then
							lastHudLbl = lbl
							lastHudAt = t
							logger.observe(lbl, 0.35, goal)
						end
					end

					local function distXZ(a, b)
						local dx = a.X - b.X
						local dz = a.Z - b.Z
						return math.sqrt(dx * dx + dz * dz)
					end

					local function segMinDistXZ(a, b, p)
						local abx = b.X - a.X
						local abz = b.Z - a.Z
						local ab2 = abx * abx + abz * abz
						if ab2 < 1e-4 then
							return distXZ(a, p)
						end
						local t = math.clamp(((p.X - a.X) * abx + (p.Z - a.Z) * abz) / ab2, 0, 1)
						local cx = a.X + abx * t - p.X
						local cz = a.Z + abz * t - p.Z
						return math.sqrt(cx * cx + cz * cz)
					end

					local function clampToSpider(pt)
						return Vector3.new(
							math.clamp(pt.X, fCenter.X - hx, fCenter.X + hx),
							fCenter.Y,
							math.clamp(pt.Z, fCenter.Z - hz, fCenter.Z + hz)
						)
					end

					local function scanSnowballs()
						local list = {}
						local char = localPlayer.Character
						local containers = { workspace.Particles, workspace }
						for _, container in ipairs(containers) do
							if container then
								for _, obj in ipairs(container:GetChildren()) do
									if obj ~= v131 and obj ~= char then
										local part = nil
										if obj:IsA("BasePart") then
											part = obj
										elseif obj:IsA("Model") then
											local nl = string.lower(obj.Name)
											if string.find(nl, "snowball", 1, true) then
												part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
											end
										end
										if part and part.Parent then
											local pp = part.Position
											if math.abs(pp.X - fCenter.X) <= (hx + 52) and math.abs(pp.Z - fCenter.Z) <= (hz + 52) and pp.Y >= (fCenter.Y - 6) and pp.Y <= (fCenter.Y + 75) then
												local nl = string.lower(obj.Name)
												local isBall = false
												if string.find(nl, "snowball", 1, true) then
													isBall = true
												elseif obj.Name == "WarningDisk" and part.Size.X >= 6 and part.Size.X <= 30 then
													isBall = true
												elseif part:IsA("Part") and part.Shape == Enum.PartType.Ball and part.Size.X >= 1.5 and part.Size.X <= 16 then
													local c = part.Color
													if c.R > 0.72 and c.G > 0.78 and c.B > 0.85 and part.AssemblyLinearVelocity.Magnitude > 14 then
														isBall = true
													end
												end
												if isBall then
													table.insert(list, part)
												end
											end
										end
									end
								end
							end
						end
						return list
					end

					while v131.Parent and (os.clock() - now < 95) do
						if not RunService.Heartbeat:Wait() then
							break
						end
						local hum = getHumanoid()
						local root = getRootPart()
						if not hum or not root or hum.Health <= 0 then
							break
						end
						goToField()
						hum = getHumanoid()
						root = getRootPart()
						if not hum or not root or hum.Health <= 0 or not v131.Parent then
							break
						end

						local snowbear = cfg.combat.stingers and cfg.combat.wlstingers and cfg.combat.wlstingers.Snowbear
						local snowbear2 = cfg.combat.starsaw and cfg.combat.wlstarsaw and cfg.combat.wlstarsaw.Snowbear
						logger.stingerRoute((snowbear or snowbear2) and "Combat" or "Combat (Off)")
						if snowbear or snowbear2 then
							useItems({ Skip = true, Stingers = snowbear, Starsaw = snowbear2 })
						end

						local snowRoot = v131:FindFirstChild("HumanoidRootPart") or v132
						local bearPos2D = nil
						local bearRad = 32
						local lowHp = hum.MaxHealth > 0 and (hum.Health / hum.MaxHealth) <= 0.42
						if snowRoot and snowRoot.Parent then
							local okExt, extSize = pcall(v131.GetExtentsSize, v131)
							local bodyHalf = (okExt and typeof(extSize) == "Vector3") and (math.max(extSize.X, extSize.Z) * 0.5) or snowRoot.Size.X
							bearRad = math.clamp(math.max(snowRoot.Size.X, bodyHalf) + (lowHp and 28 or 22), 30, 48)
							bearPos2D = Vector3.new(snowRoot.Position.X, fCenter.Y, snowRoot.Position.Z)
						end

						local nowC = os.clock()
						if nowC - lastScanAt >= 0.05 then
							lastScanAt = nowC
							cachedSnowballs = scanSnowballs()
						end

						local myPos = root.Position
						local myPos2D = Vector3.new(myPos.X, fCenter.Y, myPos.Z)
						local avoidMap = {}
						if bearPos2D then
							avoidMap[bearPos2D] = bearRad
						end

						local dodgeGoal = nil
						local bestThreatDist = math.huge
						for _, sb in ipairs(cachedSnowballs) do
							if sb and sb.Parent then
								local sbPos2D = Vector3.new(sb.Position.X, fCenter.Y, sb.Position.Z)
								local sbVel = sb.AssemblyLinearVelocity
								local sbVel2D = Vector3.new(sbVel.X, 0, sbVel.Z)
								local sbSpeed = sbVel2D.Magnitude
								avoidMap[sbPos2D] = 15
								if sbSpeed > 10 then
									local predPos = sbPos2D + sbVel2D * 0.35
									avoidMap[predPos] = 17
									local toMe = myPos2D - sbPos2D
									local vDir = sbVel2D / sbSpeed
									local along = toMe:Dot(vDir)
									local tHit = along / sbSpeed
									if tHit >= -0.05 and tHit <= 0.80 then
										local perpDist = (toMe - vDir * along).Magnitude
										if perpDist < 15.5 and perpDist < bestThreatDist then
											bestThreatDist = perpDist
											local leftP = Vector3.new(-vDir.Z, 0, vDir.X)
											local rightP = Vector3.new(vDir.Z, 0, -vDir.X)
											local candA = clampToSpider(myPos2D + leftP * 28)
											local candB = clampToSpider(myPos2D + rightP * 28)
											local function scoreDodge(c)
												local dLine = ((c - sbPos2D) - vDir * (c - sbPos2D):Dot(vDir)).Magnitude
												local dBear = bearPos2D and distXZ(c, bearPos2D) or 60
												local dMove = distXZ(c, myPos2D)
												return dLine * 2.2 + math.min(dBear, bearRad + 16) * 1.4 + dMove * 0.3 - (dBear < bearRad and 45 or 0)
											end
											dodgeGoal = scoreDodge(candA) >= scoreDodge(candB) and candA or candB
											if tHit < 0.38 and (nowC - lastDodgeJumpAt) >= 0.90 and hum:GetState() == Enum.HumanoidStateType.Running then
												lastDodgeJumpAt = nowC
												disableJumpRequests()
											end
										end
									end
								elseif distXZ(myPos2D, sbPos2D) < 16 and 16 < bestThreatDist then
									bestThreatDist = distXZ(myPos2D, sbPos2D)
									local away = myPos2D - sbPos2D
									local awayDir = away.Magnitude > 0.1 and away.Unit or Vector3.new(1, 0, 0)
									dodgeGoal = clampToSpider(myPos2D + awayDir * 24)
								end
							end
						end

						if dodgeGoal then
							hum:MoveTo(dodgeGoal)
							setSnowHud("Snowbear > Dodge", dodgeGoal)
							continue
						end

						local dToBear = bearPos2D and distXZ(myPos2D, bearPos2D) or 999
						local tokGoal = nil
						if not lowHp and hum.WalkSpeed > 2 and dToBear >= (bearRad + 5) then
							local tokObj = pickTarget({ combatStep = true, loot = true, avoid = avoidMap, origin = myPos2D, range = 24 })
							if tokObj then
								local tp = typeof(tokObj) == "Vector3" and tokObj
									or ((typeof(tokObj) == "Instance" and tokObj:IsA("BasePart") or type(tokObj) == "table") and tokObj.Position)
									or nil
								if typeof(tp) == "Vector3" then
									local tp2D = Vector3.new(tp.X, fCenter.Y, tp.Z)
									if not bearPos2D or (distXZ(tp2D, bearPos2D) >= bearRad + 3 and segMinDistXZ(myPos2D, tp2D, bearPos2D) >= bearRad) then
										tokGoal = clampToSpider(tp2D)
									end
								end
							end
						end

						if tokGoal then
							hum:MoveTo(tokGoal)
							setSnowHud("Snowbear > Loot", tokGoal)
							continue
						end

						-- Smooth continuous perimeter kiting: always move tangentially around Spider Field edges so Snowbear snowballs miss behind us
						local nearestIdx = 1
						local nearestDist = math.huge
						for i = 1, ringN do
							local d = distXZ(myPos2D, ring[i])
							if d < nearestDist then
								nearestDist = d
								nearestIdx = i
							end
						end

						local function wrapIdx(idx)
							return ((idx - 1) % ringN) + 1
						end

						local kiteGoal = nil
						if bearPos2D and dToBear < bearRad then
							-- Emergency exit out of Snowbear's body radius along the safest perimeter direction
							local bestScore = -math.huge
							for i = 1, ringN do
								local node = ring[i]
								local dB = distXZ(node, bearPos2D)
								local dSeg = segMinDistXZ(myPos2D, node, bearPos2D)
								local dM = distXZ(node, myPos2D)
								if dM >= 14 then
									local sc = dB * 1.6 + dSeg * 1.8 - dM * 0.25
									if sc > bestScore then
										bestScore = sc
										kiteGoal = node
									end
								end
							end
						else
							local fwd1 = ring[wrapIdx(nearestIdx + orbitDir)]
							local fwd2 = ring[wrapIdx(nearestIdx + orbitDir * 2)]
							local alt1 = ring[wrapIdx(nearestIdx - orbitDir)]
							local alt2 = ring[wrapIdx(nearestIdx - orbitDir * 2)]

							if bearPos2D and (nowC - lastFlipAt) >= 0.75 then
								local fwdBlocked = distXZ(fwd1, bearPos2D) < (bearRad + 4)
									or distXZ(fwd2, bearPos2D) < (bearRad + 2)
									or segMinDistXZ(myPos2D, fwd2, bearPos2D) < bearRad
								if fwdBlocked then
									local fwdClear = math.min(distXZ(fwd1, bearPos2D), distXZ(fwd2, bearPos2D))
									local altClear = math.min(distXZ(alt1, bearPos2D), distXZ(alt2, bearPos2D))
									if altClear > fwdClear + 3 then
										orbitDir = -orbitDir
										lastFlipAt = nowC
										fwd2 = alt2
									end
								end
							end
							kiteGoal = fwd2
						end

						kiteGoal = kiteGoal or ring[wrapIdx(nearestIdx + orbitDir * 2)]
						hum:MoveTo(kiteGoal)
						setSnowHud(lowHp and "Snowbear > Kite (Low HP)" or "Snowbear > Kite", kiteGoal)
					end

					if not v131.Parent and getHumanoid() and getHumanoid().Health > 0 then
						local options = { ignoreprio = true, ignorefield = true, checkheight = true, loot = true, loot2 = true, origin = fCenter, range = 62 }
						local now2 = os.clock()

						while os.clock() - now2 < 8 and getHumanoid() and getHumanoid().Health > 0 do
							if not RunService.Heartbeat:Wait() then
								break
							end
							local rNow = getRootPart()
							if not rNow or distanceTo(fCenter, true) > 68 or math.abs(rNow.Position.Y - fCenter.Y) > 9 then
								goToField()
							end
							farmStep(options)
						end
					end
				end
			end

			if not (not cfg.ant.enabled or not (bees >= 20)) then
				doAntChallenge()
			end

			if not (not combat.killmondochick or not (bees >= 25)) then
				killMondo()
			end

			if combat.killvicious then
				for _, v131 in ipairs({ "vicious", "giftedvicious" }) do
					if v131 == "giftedvicious" or not cfg.combat.giftedvicious then
						for k in pairs(tracked[v131]) do
							local v132 = tonumber(string.match(k.Name, "%d+"))
							local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")
							if not HumanoidRootPart or not v132 or not (not not (cfg.combat.viciousmin <= v132) and not not (v132 <= cfg.combat.viciousmax)) then
								continue
							end
							local WaitingThorn = workspace.Particles.WTs:FindFirstChild("WaitingThorn")
							local field = getFieldAt(HumanoidRootPart.Position)

							if not field or not availableFields[field.Name] then
								tracked[v131][k] = nil
								v127()
								return
							end

							reportStatus(3)
							if logger.setTask then logger.setTask("Mob", (v131 == "giftedvicious" and "Gifted Vicious" or "Vicious") .. " @ " .. field.Name) end
							setField(field.Name)
							logger.log((v131 == "giftedvicious" and "Gifted " or "") .. "Vicious Bee (lvl", v132 .. "): Found in", field.Name)
							goToField()
							task.wait(0.2)

							if not (not WaitingThorn or not WaitingThorn.Parent) then
								tracked.avoid[WaitingThorn] = 8
							end

							local lastViciousPos = HumanoidRootPart.Position
							while k.Parent do
								if not RunService.Heartbeat:Wait() then
									break
								end
								if HumanoidRootPart and HumanoidRootPart.Parent then
									lastViciousPos = HumanoidRootPart.Position
								end
								goToField()

								if not (not WaitingThorn or not WaitingThorn.Parent) then
									walkTo(WaitingThorn.Position + Vector3.new(0, 0, 5), true, 6)
								end

								if field.Name ~= "Mountain Top Field" or not tracked.mondo then
									farmStep({
										avoid = tracked.avoid,
										origin = lastViciousPos + Vector3.new(0, -15, 0),
										skipoverlap = true,
										range = 30,
									})
								else
									local v134 = { [tracked.mondo.HumanoidRootPart.Position] = 40 }

									for k2, v135 in pairs(tracked.avoid) do
										v134[k2] = v135
									end

									farmStep({
										avoid = v134,
										origin = lastViciousPos + Vector3.new(0, -15, 0),
										skipoverlap = true,
										range = 58,
									})
								end
							end

							local stats = discord.stats
							stats["Total Vicious Kills"] = stats["Total Vicious Kills"] + 1

							if WaitingThorn then
								tracked.avoid[WaitingThorn] = nil
							end

							-- Sweep edge-dropped Stingers/loot around Vicious Bee's death spot
							if getHumanoid() and getHumanoid().Health > 0 and lastViciousPos then
								farmFor({
									ignoreprio = true,
									ignorefield = true,
									checkheight = true,
									loot = true,
									loot2 = true,
									origin = lastViciousPos,
									range = 38,
								}, 4.5)
							end
						end
					end
				end
			end

			if combat.killwindy then
				for k in pairs(tracked.windy) do
					local field2 = getFieldAt(k.Position)
					local v132 = false
					local v133 = 0

					while not field2 and v133 < 25 do
						task.wait(1)
						v133 += 1
						field2 = getFieldAt(k.Position)
					end

					if not field2 then
						tracked.windy[k] = nil
					elseif not (not availableFields[field2.Name] or not ((field2.Name ~= "Coconut Field" or mobCooldown(monsterSpawners.CoconutCrab)) and v130(field2, k.Position))) then
						reportStatus(3)
						if logger.setTask then logger.setTask("Mob", "Windy Bee @ " .. field2.Name) end
						logger.log("Windy Bee: Found in", field2.Name)
						setField(field2.Name)
						goToField()
						local now = os.clock()
						local stats = discord.stats
						stats["Total Windy Kills"] = stats["Total Windy Kills"] + 1
						local exitTo3 = nil

						while true do
							if not v130(nil, k.Position, true) then
								exitTo3 = 1
								break
							else
								if not RunService.Heartbeat:Wait() then
									exitTo3 = 1
									break
								elseif os.clock() - now > 6 then
									exitTo3 = 2
									break
								else
									local z = k.Position.Z
									local vector2 = Vector3.new(k.Position.X, getRootPart().Position.Y, z)
									local now2 = os.clock()
									local now3 = os.clock()
									getHumanoid():MoveTo(vector2)

									while RunService.Heartbeat:Wait() do
										local now4 = os.clock()

										if now4 - now2 > 3 or not (not (distanceTo(vector2, true) < 10) and not (distanceTo(vector2) > 200)) then
											getHumanoid():MoveTo(getRootPart().Position)
											break
										else
											if now4 - now3 > 0.1 then
												getHumanoid():MoveTo(vector2)
												now3 = now4
											end

											local z2 = k.Position.Z
											vector2 = Vector3.new(k.Position.X, getRootPart().Position.Y, z2)
										end
									end

									if not (distanceTo(vector2) > 200) then
										disableJumpRequests()
										continue
									end
								end

								break
							end
						end

						if exitTo3 ~= 1 then
							if exitTo3 == 2 then
								tracked.windy[k] = nil
								v127()
								return
							end

							v127()
							return
						end

						if v130(field2) then
							threads:Cancel("windyfield")

							threads:Add("windyfield", function()
								while true do
									if not k.Parent then
										return
									else
										if not RunService.Heartbeat:Wait() then
											return
										end
										local field = getFieldAt(k.Position)
										v133 = 0

										while not field and v133 < 25 do
											if not v130() then
												field2 = nil
												return
											end
											v132 = true
											tokenPriority.sprout["3030569073"] = true
											v133 += 1
											task.wait(1)
											field = getFieldAt(k.Position)
										end

										if not field then
											tracked.windy[k] = nil
											field2 = nil
											return
										end

										if not availableFields[field.Name] or not (field.Name ~= "Coconut Field" or mobCooldown(monsterSpawners.CoconutCrab)) then
											field2 = nil
											return
										end

										if field.Name ~= field2.Name then
											if not v130(field) then
												break
											end
											logger.log("Windy Bee: Found in", field.Name)
											local stats2 = discord.stats
											stats2["Total Windy Kills"] = stats2["Total Windy Kills"] + 1
										end

										task.wait(5)
										field2 = field
										v132 = false
										setField(field2.Name)
									end
								end

								field2 = nil
							end)

							local lastWindyPos = k.Position
							while not (not cfg.combat.killwindy or not k.Parent or not field2) do
								if not RunService.Heartbeat:Wait() then
									break
								end
								if k and k.Parent then
									lastWindyPos = k.Position
								end
								local rNow = getRootPart()
								local nearField = rNow and position and distanceTo(position, true) <= 68 and math.abs(rNow.Position.Y - position.Y) <= 9
								if not nearField then
									goToField()
								end

								if not field2 or field2.Name ~= "Mountain Top Field" or not tracked.mondo then
									if not v132 then
										farmStep({
											loot = true,
											loot2 = true,
											ignorefield = true,
											checkheight = true,
											avoid = tracked.avoid,
											origin = lastWindyPos + Vector3.new(0, -15, 0),
											range = 54,
										})
									else
										farmStep({
											loot = true,
											loot2 = true,
											ignorefield = true,
											ignoreflower = true,
											checkheight = true,
											origin = position or lastWindyPos,
											range = 60,
										})
									end
								else
									local v134 = { [tracked.mondo.HumanoidRootPart.Position] = 40 }

									for k2, v135 in pairs(tracked.avoid) do
										v134[k2] = v135
									end

									farmStep({
										loot = true,
										loot2 = true,
										ignorefield = true,
										checkheight = true,
										avoid = v134,
										origin = lastWindyPos + Vector3.new(0, -15, 0),
										skipoverlap = true,
										range = 58,
									})
								end
							end

							threads:Cancel("windyfield")
						end
					end
				end
			end
		end

		local function v131(v132, v133)
			local spawner = monsterSpawners[v132]
			local v135 = monsterSpawners[v133]
			if not spawner or mobCooldown(spawner) then
				return
			end
			local cactusField = spawner.Name == "WerewolfCave" and workspace.FlowerZones["Cactus Field"] or getFieldAt(spawner.Position)

			if not cactusField or not availableFields[cactusField.Name] then
				logger.log("No field found for", cactusField.Name, "or field not unlocked")
				monsterSpawners[spawner.Name] = nil

				if v135 then
					monsterSpawners[v135.Name] = nil
				end

				return
			end

			local v136 = {}
			local v137 = 0
			local v138 = 0
			local v139 = string.find(spawner.Name, "ForestMantis") ~= nil
			local now, v140, v141 = os.clock()
			local v142 = {}

			for _, v143 in ipairs({ spawner, v135 }) do
				table.insert(v142, v143.MonsterType)
				v138 += 1

				threads:Add(v143.Name, function()
					while tracked do
						if not RunService.Heartbeat:Wait() then
							break
						end

						if not v143.timer.Visible then
							for k in pairs(tracked.mobs) do
								if string.find(k.Name, v143.MonsterType) then
									local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

									if HumanoidRootPart then
										if not v141 and getFieldAt(HumanoidRootPart.Position) == cactusField then
											v141 = true
										end

										v136[k] = HumanoidRootPart.Position
									end
								end
							end
						else
							v137 += 1
							break
						end
					end
				end)
			end

			reportStatus(3)
			setField(cactusField.Name)
			logger.log("Killing", table.concat(v142, ", "))

			while getFieldAt(getRootPart().Position) ~= currentField and os.clock() - now < 30 do
				if not RunService.Heartbeat:Wait() then
					break
				end
				local ok, result = pcall(goToField)

				if not ok and result ~= "return" then
					task.wait()
					logger.warn(result)
				end
			end

			local now2 = os.clock()

			while not v141 and os.clock() - now2 < 2 do
				RunService.Heartbeat:Wait()
			end

			if not v141 then
				setTimer(spawner.Name, os.time() + 300)
				return
			end
			local exitTo = nil

			while true do
				if v137 ~= v138 and os.clock() - now2 < 30 then
					if not RunService.Heartbeat:Wait() then
						exitTo = 1
						break
					elseif getFieldAt(getRootPart().Position) == cactusField then
						if v139 then
							if not v140 or v140 == "left" then
								walkTo(cactusField.Position - Vector3.new(0, 0, 15), true, 8)
								v140 = "right"
							else
								walkTo(cactusField.Position + Vector3.new(0, 0, 15), true, 8)
								v140 = "left"
							end
						end

						task.wait(0.5)
						disableJumpRequests()
						task.wait(1)
						continue
					end

					break
				else
					exitTo = 1
					break
				end
			end

			if exitTo ~= 1 then
				return
			end

			for _, v143 in pairs({ spawner, v135 }) do
				threads:Cancel(v143.Name .. "pos")
				threads:Cancel(v143.Name .. "timer")
			end

			for _, v143 in pairs(v136) do
				local stats = discord.stats
				stats["Total Bug Kills"] = stats["Total Bug Kills"] + 1
				farmFor({ ignoreprio = true, ignorefield = true, checkheight = true, loot2 = true, loot = true, origin = v143, range = 34 }, 9)
			end

			return true
		end

		v128 = function()
			if not ((not cfg.puffshrooms.enabled or not findPuffshroom()) and (not cfg.sprouts.enabled or not findSprout())) then
				return
			end
			local combat = cfg.combat
			local bees = state.bees

			if not (not combat.killWerewolf or not (bees >= 15)) then
				v131("WerewolfCave")
			end

			if not (not combat.killMantis or not (bees >= 15)) then
				v131("ForestMantis1", "ForestMantis2")
			end

			if not (not combat.killScorpion or not (bees >= 15)) then
				v131("RoseBush", "RoseBush2")
			end

			if combat.killLadybug then
				v131("MushroomBush")
				v131("Ladybug Bush", "Rhino Bush")
			end

			if combat.killRhinoBeetle then
				v131("Rhino Bush", "Ladybug Bush")
				v131("Rhino Cave 1")

				if bees >= 5 then
					v131("Rhino Cave 2", "Rhino Cave 3")
				end

				if bees >= 10 then
					v131("PineappleBeetle", "PineappleMantis1")
				end
			end

			if not (not combat.killMantis or not (bees >= 10)) then
				v131("PineappleMantis1", "PineappleBeetle")
			end

			if not (not combat.killSpider or not (bees >= 5)) then
				v131("Spider Cave")
			end

			if not (not combat.killLadybug or not (bees >= 5)) then
				v131("Ladybug Bush 2", "Ladybug Bush 3")
			end
		end
