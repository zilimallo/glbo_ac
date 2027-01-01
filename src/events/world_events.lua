	local function findFirefly(recentlySeen)
		local closestFirefly = nil

		for k in pairs(tracked.fireflies) do
			local seenClock = recentlySeen and recentlySeen[k]

			if not seenClock or os.clock() - seenClock > 2 then
				local BodyVelocity = k:FindFirstChild("BodyVelocity")

				if not (not BodyVelocity or BodyVelocity.Velocity ~= Vector3.new(0, 0, 0)) then
					local distance = distanceTo(k.Position)

					if not closestFirefly or distance < closestFirefly.d then
						closestFirefly = { d = distance, v = k }
					end
				end
			end
		end

		return closestFirefly and closestFirefly.v
	end

	nightMemoryMatch = function()
		if not (not cfg.toys.enabled or not cfg.memorymatch.night or not (not not (state.bees >= 30) and not not (localPlayer.CoreStats.Honey.Value > 5000000))) then
			local ok = not getTimer("Night Memory Match")

			if not ok then
				local now = os.time()
				ok = getTimer("Night Memory Match") < now
			end

			if not (not ok or not (cfg.vars.movement == "Tween" or getHumanoid().WalkSpeed < 50)) then
				return
			end
		end

		local firefly = findFirefly()

		if firefly then
			local field2 = getFieldAt(firefly.Position)

			if not (not field2 or not availableFields[field2.Name]) then
				local now = os.clock()
				local seenFireflies = {}
				reportStatus(3)
				if logger.setTask then logger.setTask("Event", "Fireflies @ " .. field2.Name) end
				logger.log("Fireflies: Found in", field2.Name)
				setField(field2.Name)

				while (cfg.autofarm.farmfireflies or (cfg.autoquest and cfg.autoquest.enabled and cfg.autoquest.stickers and questData and questData.stickerSynergy and questData.stickerSynergy.needFireflies)) and (Lighting.ClockTime >= 19 or Lighting.ClockTime <= 5) and os.clock() - now < 120 do
					if not RunService.Heartbeat:Wait() then
						break
					end

					local ok, result = pcall(function()
						if not cfg.convert.convertHoney and not cfg.convert.convertHiveBalloon or not shouldConvert(true) then
							local v126 = nil

							if firefly then
								local field = getFieldAt(firefly.Position)

								if not (not field or not availableFields[field.Name]) then
									if field2.Name ~= field.Name then
										logger.log("Fireflies: Found in", field.Name)
									end

									field2 = field
									setField(field.Name)
									goToField()

									if cfg.combat.avoidmobs then
										getAggroMobs()
									end

									walkTo(firefly.Position, true, 5)
									now = os.clock()
									seenFireflies[firefly] = now
									firefly = findFirefly(seenFireflies)
									v126 = true
								end
							end

							if not v126 then
								goToField()

								if cfg.combat.avoidmobs then
									getAggroMobs()
								end

								farmStep({ loot = true })
								firefly = findFirefly(seenFireflies)
							end
						elseif shouldConvert() then
							convertHoney()
						end
					end)

					if not ok and not (result == "return" or string.find(result, "invalid key to 'next'", 1, true)) then
						task.wait()
						logger.warn(result)
						task.wait(1)
					end
				end
			end
		end
	end
end

local function findPuffshroom(v118, v119, v120)
	if not v118 and not (not cfg.puffshrooms.maintain or not buffs.PuffBlessing or buffs.PuffBlessing.Text.Text ~= "x100" or not (buffs.PuffBlessing.Percent.Size.Y.Scale > 0.3)) then
		return
	end
	local bestPuffshroom = nil

	for k in pairs(tracked.puffshrooms) do
		local PuffballTop = k:FindFirstChild("Puffball Top")
		if not PuffballTop or not PuffballTop:FindFirstChild("Attachment") then
			continue
		end

		if not PuffballTop.Attachment:FindFirstChild("Gui") then
			continue
		end

		if not PuffballTop.Attachment.Gui:FindFirstChild("NameRow") then
			continue
		end
		local remainingSeconds = 0

		for _, child in pairs(PuffballTop.Attachment.Gui:GetChildren()) do
			if not (child.Name ~= "BarRow" or not child:FindFirstChild("Bar")) then
				local NumberLabel = child.Bar:FindFirstChild("NumberLabel")

				if NumberLabel then
					local text = NumberLabel.Text
					local v123, colonCount = string.gsub(text, ":", "")

					if colonCount > 0 or string.find(text, "s") then
						local minutesPart = nil
						local secondsPart

						if colonCount ~= 1 then
							secondsPart = string.match(text, "%d+")
						else
							minutesPart, secondsPart = string.match(text, "(%d+):(%d+)")
						end

						if minutesPart then
							remainingSeconds += tonumber(minutesPart) * 60
						end

						if secondsPart then
							remainingSeconds += tonumber(secondsPart)
						end

						break
					end
				end
			end
		end

		if not (cfg.puffshrooms.mintime < remainingSeconds) then
			tracked.puffshrooms[k] = nil
			continue
		end
		local text = PuffballTop.Attachment.Gui.NameRow.TextLabel.Text
		local puffRarity = string.match(text, "(%a*)%s+Puffshroom") or "Common"
		local puffLevel = tonumber(string.match(text, "Lvl (%d+)")) or 1

		if puffLevel <= cfg.puffshrooms.max and cfg.puffshrooms.min <= puffLevel and k:FindFirstChild("Puffball Stem") then
			local field = getFieldAt(k["Puffball Stem"].Position)
			if not field or not availableFields[field.Name] or not ((not cfg.puffshrooms.blacklistedfields or not cfg.puffshrooms.blacklistedfields[field.Name]) and (field.Name ~= "Mountain Top Field" or not tracked.mondo)) then
				continue
			end

			if not (not v120 and (cfg.puffshrooms.rarity == "Common" or not ((cfg.puffshrooms.rarity ~= "Rare" or puffRarity == "Common") and (cfg.puffshrooms.rarity ~= "Epic" or puffRarity == "Common" or puffRarity == "Rare")))) then
				if not v120 or not (v119 ~= k and not ((v120 ~= "Common" or puffRarity == "Common") and (v120 ~= "Rare" or puffRarity == "Common" or puffRarity == "Rare") and (v120 ~= "Epic" or puffRarity == "Common" or puffRarity == "Rare" or puffRarity == "Epic") and (v120 ~= "Legendary" or puffRarity == "Common" or puffRarity == "Rare" or puffRarity == "Epic" or puffRarity == "Legendary"))) then
					continue
				end
				return true
			end

			local distance = distanceTo(PuffballTop.Position)

			if not bestPuffshroom then
				bestPuffshroom = { d = distance, rarity = puffRarity, lvl = puffLevel, v = k }
			elseif not (puffRarity ~= "Rare" or bestPuffshroom.rarity ~= "Common") then
				bestPuffshroom = { d = distance, rarity = puffRarity, lvl = puffLevel, v = k }
			elseif not (puffRarity ~= "Epic" or not (bestPuffshroom.rarity == "Common" or bestPuffshroom.rarity == "Rare")) then
				bestPuffshroom = { d = distance, rarity = puffRarity, lvl = puffLevel, v = k }
			elseif not (puffRarity ~= "Legendary" or not (bestPuffshroom.rarity == "Common" or bestPuffshroom.rarity == "Rare" or bestPuffshroom.rarity == "Epic")) then
				bestPuffshroom = { d = distance, rarity = puffRarity, lvl = puffLevel, v = k }
			elseif puffRarity ~= "Mythic" or not (bestPuffshroom.rarity == "Common" or bestPuffshroom.rarity == "Rare" or bestPuffshroom.rarity == "Epic" or bestPuffshroom.rarity == "Legendary") then
				if puffRarity == bestPuffshroom.rarity then
					local priorityfields = v118 == field.Name or cfg.puffshrooms.priorityfields and cfg.puffshrooms.priorityfields[field.Name]

					if not ((not priorityfields or not (not bestPuffshroom.priofield or not cfg.puffshrooms.highlvlpriority and distance < bestPuffshroom.d or not (not cfg.puffshrooms.highlvlpriority or not (bestPuffshroom.lvl < puffLevel) and (puffLevel ~= bestPuffshroom.lvl or not (distance < bestPuffshroom.d))))) and not (not priorityfields and not bestPuffshroom.priofield and (not cfg.puffshrooms.highlvlpriority and distance < bestPuffshroom.d or not (not cfg.puffshrooms.highlvlpriority or not (bestPuffshroom.lvl < puffLevel) and (puffLevel ~= bestPuffshroom.lvl or not (distance < bestPuffshroom.d)))))) then
						bestPuffshroom = { d = distance, rarity = puffRarity, lvl = puffLevel, v = k, priofield = priorityfields }
					end
				end
			else
				bestPuffshroom = { d = distance, rarity = puffRarity, lvl = puffLevel, v = k }
			end
		end
	end

	if not bestPuffshroom then
		return
	end
	return bestPuffshroom.v, bestPuffshroom.rarity, bestPuffshroom.lvl
end

local farmPuffshroom

farmPuffshroom = function(v119)
	local puffshroom, puffRarity, puffLevel = findPuffshroom(v119)
	if not puffshroom then
		return
	end
	local position2 = puffshroom["Puffball Stem"].Position
	local field = getFieldAt(position2)

	if not field or not availableFields[field.Name] then
		tracked.puffshrooms[puffshroom] = nil
	else
		if not (field.Name ~= "Coconut Field" or mobCooldown(monsterSpawners.CoconutCrab)) then
			logger.log("Puffshroom: Cannot farm in Coconut Field: Coconut Crab is alive")
			tracked.puffshrooms[puffshroom] = nil
			error("return", 0)
		end

		if not cfg.convert.convertHoney and not cfg.convert.convertHiveBalloon or not shouldConvert(true) then
			if logger.setTask then logger.setTask("Event", tostring(puffRarity) .. " Puffshroom Lv" .. tostring(puffLevel) .. " @ " .. field.Name) end
			logger.log(puffRarity, "Puffshroom (lvl:", puffLevel .. "): Found in", field.Name)
			setField(field.Name)

			if not (not cfg.convert.autoHoneyMask and not cfg.combat.demonmask or not (cfg.vars.movement == "Tween" or cfg.convert.defaultMask ~= "Demon Mask")) then
				if not localPlayer.Character:FindFirstChild(cfg.convert.defaultMask) then
					equipAccessory(cfg.convert.defaultMask)
				end
			end

			if getFieldAt(getRootPart().Position) ~= field then
				goTo(position2, field.Name)
			end

			walkTo(position2, true, 10)

			if not (not cfg.autofarm.autosprinkler or farmState.field == field.Name) then
				farmState:Place({ position2 })
				farmState.field = field.Name
			end

			local farmOptions = { loot = true, origin = position2, range = 25 }
			local now = os.clock()
			local exitTo = nil

			while true do
				if not puffshroom.Parent or not (os.clock() - now < 300) then
					exitTo = 1
					break
				else
					if not RunService.Heartbeat:Wait() then
						exitTo = 1
						break
					elseif not cfg.convert.convertHoney and not cfg.convert.convertHiveBalloon or not shouldConvert(true) then
						if not findPuffshroom(v119, puffshroom, puffRarity) then
							if not (not cfg.convert.autoHoneyMask and not cfg.combat.demonmask or not (cfg.vars.movement == "Tween" or cfg.convert.defaultMask ~= "Demon Mask")) then
								if not localPlayer.Character:FindFirstChild(cfg.convert.defaultMask) then
									equipAccessory(cfg.convert.defaultMask)
								end
							end

							if getFieldAt(getRootPart().Position) ~= field then
								goTo(position2, field.Name)
							end

							if cfg.combat.avoidmobs then
								getAggroMobs()
							end

							if cfg.face.shiftlock then
								input:handleShiftLock(true)
							end

							reportStatus(3)
							farmStep(farmOptions)
							continue
						end
					else
						if shouldConvert() then
							convertHoney()
						end

						continue
					end

					break
				end
			end

			if exitTo ~= 1 then
				farmPuffshroom(v119)
				return
			end

			if os.clock() - now >= 300 then
				tracked.puffshrooms[puffshroom] = nil
			else
				farmFor(farmOptions, puffRarity ~= "Common" and puffRarity ~= "Rare" and 14 or 8, puffRarity ~= "Common" and puffRarity ~= "Rare" and 6 or 2)
			end
		elseif shouldConvert() then
			convertHoney()
		end
	end

	error("return", 0)
end

local function destroyTotems()
	for k in pairs(tracked.totems) do
		local Part = k:FindFirstChild("Part")

		if Part then
			local field = getFieldAt(Part.Position)

			if field then
				setField(field.Name)
				local now = os.clock()

				while not (not Part.Parent or not Part.Parent.Parent or not (os.clock() - now < 180)) do
					if not RunService.Heartbeat:Wait() then
						break
					end

					if not cfg.convert.convertHoney and not cfg.convert.convertHiveBalloon or not shouldConvert(true) then
						goToField()

						if cfg.combat.avoidmobs then
							getAggroMobs()
						end

						if not (not cfg.autofarm.autosprinkler or farmState.field == field.Name) then
							farmState:Handle()
						end

						if cfg.face.shiftlock then
							input:handleShiftLock(true)
						end

						if field.Name ~= "Mountain Top Field" or not tracked.mondo then
							farmStep({ skipoverlap = true })
						else
							handleMondoChick(true)
						end
					elseif shouldConvert() then
						convertHoney()
					end
				end

				if cfg.stickbug.loot then
					local now2 = os.clock()

					while os.clock() - now2 < 6 do
						if not RunService.Heartbeat:Wait() then
							break
						end
						goToField()
						farmStep({ loot = true, loot2 = true })
					end
				end
			end
		end
	end
end

local autofarmLoop

do
	local stickBugChallenge

	stickBugChallenge = function()
		local sbChallengeInfo = localPlayer.PlayerGui.ScreenGui.ChallengeInfo.SBChallengeInfo

		if not sbChallengeInfo.Visible or not (sbChallengeInfo.Position.X.Scale < 0.9) then
			if cfg.stickbug.spawn then
				local ok = not (not cfg.stickbug.tickets and getTimer("Stick Bug"))

				if not ok then
					local now = os.time()
					ok = getTimer("Stick Bug") < now
				end

				if ok then
					if not cfg.stickbug.maintain or not buffs.NymphBlessing or buffs.NymphBlessing.Text.Text ~= "x250" or buffs.NymphBlessing.Percent.Size.Y.Scale < 0.1 then
						if not cfg.stickbug.tickets and not getTimer("Stick Bug") then
							local freeEntryTime = gameApi:Cache({ "SystemTimes", "StickBugFreeEntry" })
							if not (not freeEntryTime or not (workspace:GetServerTimeNow() - freeEntryTime < 129600)) then
								setTimer("Stick Bug", os.time() + (129600 - (workspace:GetServerTimeNow() - freeEntryTime)))
								return
							end
						end

						if not (not cfg.combat.demonmask or not cfg.combat.dmwhitelist or not cfg.combat.dmwhitelist["Stick Bug"]) then
							if not localPlayer.Character:FindFirstChild("Demon Mask") then
								equipAccessory("Demon Mask")
							end
						end

						reportStatus(3)
						if logger.setTask then logger.setTask("Boss", "Stick Bug Challenge") end
						logger.log("Doing Stick Bug Challenge")
						local stickBug = workspace.NPCs["Stick Bug"]
						goTo(stickBug.Platform.Position, "Stick Bug")
						local npc = localPlayer.PlayerGui.ScreenGui.NPC
						input:open(npc, "Stick Bug", "NPCs", stickBug)
						local optionFrame = npc.OptionFrame

						if not (not optionFrame.Visible or not optionFrame.Option2.Visible) then
							input:pressButton(optionFrame.Option2, true, true)
							local now = os.clock()

							while not string.find(npc.TextBox.Text, "Hey there") and os.clock() - now < 2 do
								RunService.Heartbeat:Wait()
							end
						end

						if not string.find(npc.TextBox.Text, "Hey there") then
							controls["Auto Stick Bug"].Set(false)
							skipDialog(npc, true)
						else
							local questionBox = localPlayer.PlayerGui.ScreenGui.QuestionBox
							local now, v122 = os.clock()
							local exitTo = nil
							local text

							while true do
								if not npc.Visible or not (os.clock() - now < 4) then
									exitTo = 1
									break
								else
									if not RunService.Heartbeat:Wait() then
										exitTo = 1
										break
									elseif not questionBox.Visible then
										local optionFrame2 = npc.OptionFrame
										local option1 = optionFrame2.Visible and optionFrame2.Option1

										if not option1 then
											option1 = npc.ButtonOverlay
											input:pressButton(option1, true, true)
											continue
										elseif option1.TextTransparency == 0 or not cfg.stickbug.tickets then
											if option1.TextTransparency == 0 then
												input:pressButton(option1, true, true)
												continue
											else
												text = optionFrame2.Option1.Text
												local timeText = string.match(text, "%(([^)]+)%)")

												if timeText then
													local timeDigits = string.gsub(timeText, "s", "")
													local daysPart = nil
													local hoursPart = nil
													local minutesPart = nil
													local v128, colonCount = string.gsub(timeDigits, ":", "")
													local secondsPart

													if colonCount == 3 then
														daysPart, hoursPart, minutesPart, secondsPart = string.match(timeDigits, "(%d+):(%d+):(%d+):(%d+)")
													elseif colonCount ~= 2 then
														if colonCount ~= 1 then
															secondsPart = string.match(timeDigits, "%d+")
														else
															minutesPart, secondsPart = string.match(timeDigits, "(%d+):(%d+)")
														end
													else
														hoursPart, minutesPart, secondsPart = string.match(timeDigits, "(%d+):(%d+):(%d+)")
													end

													local now2 = os.time()

													if daysPart then
														now2 += tonumber(daysPart) * 86400
													end

													if hoursPart then
														now2 += tonumber(hoursPart) * 3600
													end

													if minutesPart then
														now2 += tonumber(minutesPart) * 60
													end

													if secondsPart then
														now2 += tonumber(secondsPart)
													end

													setTimer("Stick Bug", now2)
													option1 = optionFrame2.Option3
													v122 = true
													input:pressButton(option1, true, true)
													continue
												end
											end
										else
											input:pressButton(optionFrame2.Option2, true, true)
											continue
										end
									else
										input:questionBox(cfg.stickbug.tickets, 2, true)
										continue
									end

									break
								end
							end

							if exitTo ~= 1 then
								logger.warn(text, color)
								return
							end

							if not v122 then
								local now2 = os.clock()

								while (not sbChallengeInfo.Visible or sbChallengeInfo.Position.X.Scale > 0.9) and os.clock() - now2 < 4 do
									RunService.Heartbeat:Wait()
								end

								if not (not sbChallengeInfo.Visible or not (sbChallengeInfo.Position.X.Scale < 0.9)) then
									stickBugChallenge()
								end
							end
						end
					end
				end
			end
		else
			local targetValue = sbChallengeInfo.TargetValue
			local label = findMatch(availableFields, targetValue.Text, true)
			if not label then
				return
			end

			if cfg.stickbug.totem then
				destroyTotems()
			end

			local humanoidRootPart = nil
			local v123 = nil
			local v124 = "d"

			for k in pairs(tracked.stickbug) do
				if not (not k:FindFirstChild("HumanoidRootPart") or not string.find(k.Name, "Stick Bug")) then
					humanoidRootPart = k.HumanoidRootPart
					break
				end
			end

			if not humanoidRootPart then
				error("return", 0)
			end

			if not (not cfg.combat.demonmask or not cfg.combat.dmwhitelist or not cfg.combat.dmwhitelist["Stick Bug"]) then
				if not localPlayer.Character:FindFirstChild("Demon Mask") then
					equipAccessory("Demon Mask")
				end
			end

			setField(label)
			local platform = state.platform
			local now = os.clock()

			if not platform then
				platform = Instance.new("Part")
				state.platform = platform
				platform.Anchored = true
				platform.CanCollide = true
				platform.Transparency = 1
				platform.Size = Vector3.new(200, 1, 200)
				platform.Parent = workspace
			else
				platform.Orientation = Vector3.new(0, 0, 0)
				platform.Size = Vector3.new(200, 1, 200)
			end

			threads:Cancel("stickbugfield")

			threads:Add("stickbugfield", function()
				while not (not sbChallengeInfo.Visible or not (sbChallengeInfo.Position.X.Scale < 0.9) or not (os.clock() - now < 600)) do
					if RunService.Heartbeat:Wait() then
						local match = findMatch(availableFields, targetValue.Text, true)

						if match then
							if match ~= label then
								local now2 = os.clock()

								while not localPlayer.Character:FindFirstChild("Splinter Trap") and os.clock() - now2 < 4 do
									RunService.Heartbeat:Wait()
								end

								local now3 = os.clock()

								while not (not localPlayer.Character:FindFirstChild("Splinter Trap") or not (os.clock() - now3 < 30)) do
									RunService.Heartbeat:Wait()
								end

								if cfg.stickbug.loot then
									local lootOptions = { loot = true, loot2 = true }
									v123 = true
									local now4 = os.clock()

									while not (not pickTarget(lootOptions) or not (os.clock() - now4 < 10)) do
										RunService.Heartbeat:Wait()
									end

									v123 = nil
								end

								if not (not (os.clock() - now2 < 6) or cfg.vars.movement ~= "Tween") then
									task.wait(6 - (os.clock() - now2))
								end

								humanoidRootPart = nil
								label = match

								for k in pairs(tracked.stickbug) do
									if not (not k:FindFirstChild("HumanoidRootPart") or not string.find(k.Name, "Stick Bug")) then
										humanoidRootPart = k.HumanoidRootPart
										break
									end
								end
							end

							continue
						end
					end

					break
				end

				label = nil
			end)

			while label do
				if not RunService.Heartbeat:Wait() then
					break
				end

				if cfg.stickbug.totem then
					destroyTotems()
				end

				if not (not label or not humanoidRootPart) then
					reportStatus(3)
					setField(label)
					local v125 = humanoidRootPart.Position.Y < 300 and getFieldAt(humanoidRootPart.Position) == currentField
					local v126 = true

					for k in pairs(tracked.stickbug) do
						local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

						if not (not HumanoidRootPart or getFieldAt(HumanoidRootPart.Position) ~= currentField) then
							v126 = nil
						end
					end

					if not v126 then
						local ok2, y, position2, position3

						if not (not v125 or cfg.stickbug.circle) then
							local ok3 = distanceTo(humanoidRootPart.Position + Vector3.new(0, 20, 25)) > 30

							if not ok3 then
								local y2 = humanoidRootPart.Position.Y
								ok3 = not not (math.abs(getRootPart().Position.Y - y2 - 20) > 10)
							end

							if ok3 then
								platform.Position = humanoidRootPart.Position + Vector3.new(0, 20, 25)
								goTo(platform.Position + Vector3.new(0, 10, 0), "Stickbug Platform")
							elseif not v125 and not cfg.stickbug.circle then
								ok2 = distanceTo(position + Vector3.new(0, 20, 25)) > 30

								if ok2 then
									platform.Position = position + Vector3.new(0, 20, 25)
									goTo(platform.Position + Vector3.new(0, 10, 0), "Sticknymph Platform")
								else
									y = position.Y
									ok2 = not not (math.abs(getRootPart().Position.Y - y - 20) > 10)

									if ok2 then
										platform.Position = position + Vector3.new(0, 20, 25)
										goTo(platform.Position + Vector3.new(0, 10, 0), "Sticknymph Platform")
									elseif not v125 or not cfg.stickbug.circle then
										if not v125 and cfg.stickbug.circle then
											position2 = nil

											if v124 == "d" then
												position2 = position + Vector3.new(-20, 20, 0)
												v124 = "l"
											elseif v124 == "l" then
												position2 = position + Vector3.new(0, 20, -20)
												v124 = "u"
											elseif v124 ~= "u" then
												if v124 == "r" then
													position2 = position + Vector3.new(0, 20, 20)
													v124 = "d"
												end
											else
												position2 = position + Vector3.new(20, 20, 0)
												v124 = "r"
											end

											platform.Position = position2
											goTo(platform.Position, "Sticknymph Platform", true)
										end
									else
										position3 = nil

										if v124 == "d" then
											position3 = humanoidRootPart.Position + Vector3.new(-20, 20, 0)
											v124 = "l"
										elseif v124 == "l" then
											position3 = humanoidRootPart.Position + Vector3.new(0, 20, -20)
											v124 = "u"
										elseif v124 ~= "u" then
											if v124 == "r" then
												position3 = humanoidRootPart.Position + Vector3.new(0, 20, 20)
												v124 = "d"
											end
										else
											position3 = humanoidRootPart.Position + Vector3.new(20, 20, 0)
											v124 = "r"
										end

										platform.Position = position3
										goTo(platform.Position, "Stickbug Platform", true)
									end
								end
							elseif not v125 or not cfg.stickbug.circle then
								if not v125 and cfg.stickbug.circle then
									position2 = nil

									if v124 == "d" then
										position2 = position + Vector3.new(-20, 20, 0)
										v124 = "l"
									elseif v124 == "l" then
										position2 = position + Vector3.new(0, 20, -20)
										v124 = "u"
									elseif v124 ~= "u" then
										if v124 == "r" then
											position2 = position + Vector3.new(0, 20, 20)
											v124 = "d"
										end
									else
										position2 = position + Vector3.new(20, 20, 0)
										v124 = "r"
									end

									platform.Position = position2
									goTo(platform.Position, "Sticknymph Platform", true)
								end
							else
								position3 = nil

								if v124 == "d" then
									position3 = humanoidRootPart.Position + Vector3.new(-20, 20, 0)
									v124 = "l"
								elseif v124 == "l" then
									position3 = humanoidRootPart.Position + Vector3.new(0, 20, -20)
									v124 = "u"
								elseif v124 ~= "u" then
									if v124 == "r" then
										position3 = humanoidRootPart.Position + Vector3.new(0, 20, 20)
										v124 = "d"
									end
								else
									position3 = humanoidRootPart.Position + Vector3.new(20, 20, 0)
									v124 = "r"
								end

								platform.Position = position3
								goTo(platform.Position, "Stickbug Platform", true)
							end
						elseif not v125 and not cfg.stickbug.circle then
							ok2 = distanceTo(position + Vector3.new(0, 20, 25)) > 30

							if ok2 then
								platform.Position = position + Vector3.new(0, 20, 25)
								goTo(platform.Position + Vector3.new(0, 10, 0), "Sticknymph Platform")
							else
								y = position.Y
								ok2 = not not (math.abs(getRootPart().Position.Y - y - 20) > 10)

								if ok2 then
									platform.Position = position + Vector3.new(0, 20, 25)
									goTo(platform.Position + Vector3.new(0, 10, 0), "Sticknymph Platform")
								elseif not v125 or not cfg.stickbug.circle then
									if not v125 and cfg.stickbug.circle then
										position2 = nil

										if v124 == "d" then
											position2 = position + Vector3.new(-20, 20, 0)
											v124 = "l"
										elseif v124 == "l" then
											position2 = position + Vector3.new(0, 20, -20)
											v124 = "u"
										elseif v124 ~= "u" then
											if v124 == "r" then
												position2 = position + Vector3.new(0, 20, 20)
												v124 = "d"
											end
										else
											position2 = position + Vector3.new(20, 20, 0)
											v124 = "r"
										end

										platform.Position = position2
										goTo(platform.Position, "Sticknymph Platform", true)
									end
								else
									position3 = nil

									if v124 == "d" then
										position3 = humanoidRootPart.Position + Vector3.new(-20, 20, 0)
										v124 = "l"
									elseif v124 == "l" then
										position3 = humanoidRootPart.Position + Vector3.new(0, 20, -20)
										v124 = "u"
									elseif v124 ~= "u" then
										if v124 == "r" then
											position3 = humanoidRootPart.Position + Vector3.new(0, 20, 20)
											v124 = "d"
										end
									else
										position3 = humanoidRootPart.Position + Vector3.new(20, 20, 0)
										v124 = "r"
									end

									platform.Position = position3
									goTo(platform.Position, "Stickbug Platform", true)
								end
							end
						elseif not v125 or not cfg.stickbug.circle then
							if not v125 and cfg.stickbug.circle then
								position2 = nil

								if v124 == "d" then
									position2 = position + Vector3.new(-20, 20, 0)
									v124 = "l"
								elseif v124 == "l" then
									position2 = position + Vector3.new(0, 20, -20)
									v124 = "u"
								elseif v124 ~= "u" then
									if v124 == "r" then
										position2 = position + Vector3.new(0, 20, 20)
										v124 = "d"
									end
								else
									position2 = position + Vector3.new(20, 20, 0)
									v124 = "r"
								end

								platform.Position = position2
								goTo(platform.Position, "Sticknymph Platform", true)
							end
						else
							position3 = nil

							if v124 == "d" then
								position3 = humanoidRootPart.Position + Vector3.new(-20, 20, 0)
								v124 = "l"
							elseif v124 == "l" then
								position3 = humanoidRootPart.Position + Vector3.new(0, 20, -20)
								v124 = "u"
							elseif v124 ~= "u" then
								if v124 == "r" then
									position3 = humanoidRootPart.Position + Vector3.new(0, 20, 20)
									v124 = "d"
								end
							else
								position3 = humanoidRootPart.Position + Vector3.new(20, 20, 0)
								v124 = "r"
							end

							platform.Position = position3
							goTo(platform.Position, "Stickbug Platform", true)
						end

						local stickBug = cfg.combat.stingers and cfg.combat.wlstingers and cfg.combat.wlstingers["Stick Bug"]
						local stickBug2 = cfg.combat.starsaw and cfg.combat.wlstarsaw and cfg.combat.wlstarsaw["Stick Bug"]

						logger.stingerRoute((stickBug or stickBug2) and "Combat" or "Combat (Off)")
						if not (not stickBug and not stickBug2) then
							useItems({ Skip = true, Stingers = stickBug, Starsaw = stickBug2 })
						end

						if not cfg.stickbug.circle then
							farmStep({ combatStep = true,
								origin = platform.Position,
								loot = true,
								range = 30,
								ignoreflower = true,
								ignorefield = true,
								checkheight = true,
							})
						end
					else
						platform.Position = Vector3.new(0, 0, 0)

						if getFieldAt(getRootPart().Position) ~= currentField then
							local position2 = getRootPart().Position
							local fieldCenter = position + Vector3.new(0, 3, 0)
							local clampedX = math.clamp(position2.X, fieldCenter.X - vector.X / 2, fieldCenter.X + vector.X / 2)
							local clampedZ = math.clamp(position2.Z, fieldCenter.Z - vector.Z / 2, fieldCenter.Z + vector.Z / 2)
							goTo(Vector3.new(clampedX, fieldCenter.Y, clampedZ), label)
						end

						if not (not cfg.autofarm.autosprinkler or farmState.field == label) then
							farmState:Handle()
						end

						local stickbugText = nil
						local avoid = {}
						local farmOptions = {}

						for k in pairs(tracked.stickbugtext) do
							local field = getFieldAt(k.Position)
							if not (not field or field.Name ~= label) then
								stickbugText = k
								break
							end
						end

						if not (label ~= "Mountain Top Field" or not tracked.mondo) then
							local HumanoidRootPart = tracked.mondo:FindFirstChild("HumanoidRootPart")

							if HumanoidRootPart then
								avoid[HumanoidRootPart.Position] = 40
							end
						end

						for k, avoidRadius in pairs(tracked.avoid) do
							avoid[k] = avoidRadius
						end

						if stickbugText then
							farmOptions.origin = stickbugText.Position
							farmOptions.range = 20
						end

						if not v123 then
							farmOptions.skipoverlap = true
						else
							farmOptions.loot = true
							farmOptions.loot2 = true
						end

						farmOptions.avoid = avoid
						farmOptions.combatStep = true
						farmStep(farmOptions)
					end
				end
			end

			threads:Cancel("stickbugfield")
		end
	end

	local function findSprout()
		local v123 = {}

		for k in pairs(tracked.sprouts) do
			local name = k.BrickColor.Name
			local field = getFieldAt(k.Position)
			local sproutType = name == "Sage green" and "Basic" or name == "Light grey metallic" and "Rare" or name == "Medium blue" and "Moon" or name == "Alder" and "Gummy" or "Epic+"

			if not field or not availableFields[field.Name] or field.Name ~= cfg.autofarm.field1 and not (not cfg.sprouts.fieldsblacklist or not cfg.sprouts.fieldsblacklist[field.Name]) then
				tracked.sprouts[k] = nil
			elseif not (field.Name ~= "Coconut Field" or mobCooldown(monsterSpawners.CoconutCrab)) then
				logger.log("Sprout: Cannot farm in Coconut Field: Coconut Crab is alive")
				tracked.sprouts[k] = nil
			elseif not (field.Name ~= cfg.autofarm.field1 and not (not cfg.sprouts.rarity3 or not ((sproutType ~= "Basic" or cfg.sprouts.rarity3.Basic) and (sproutType ~= "Rare" or cfg.sprouts.rarity3.Rare) and (sproutType ~= "Moon" or cfg.sprouts.rarity3.Moon) and (sproutType ~= "Gummy" or cfg.sprouts.rarity3.Gummy) and (sproutType ~= "Epic+" or cfg.sprouts.rarity3["Epic+"])))) then
				if not v123.rarity then
					v123 = { rarity = sproutType, v = k, field = field }
				elseif not (sproutType ~= "Rare" or v123.rarity ~= "Basic") then
					v123 = { rarity = sproutType, v = k, field = field }
				elseif sproutType ~= "Moon" or not (v123.rarity == "Basic" or v123.rarity == "Rare") then
					if not (sproutType ~= "Epic" or not (v123.rarity == "Basic" or v123.rarity == "Rare" or v123.rarity == "Moon")) then
						v123 = { rarity = sproutType, v = k, field = field }
					end
				else
					v123 = { rarity = sproutType, v = k, field = field }
				end
			end
		end

		return v123.v, v123.rarity, v123.field
	end

	local farmSprouts

	farmSprouts = function()
		local sprout, sproutType, sproutField = findSprout()

		if not sprout and not (not cfg.sprouts.plant or not cfg.sprouts.amount or not (not not (cfg.sprouts.left > 0) and (cfg.autofarm.field1 ~= "Mountain Top Field" or not tracked.mondo) and (cfg.autofarm.field1 ~= "Coconut Field" or mobCooldown(monsterSpawners.CoconutCrab)) and (not cfg.sprouts.plantday and not cfg.sprouts.plantnight or not ((not cfg.sprouts.plantnight or not (Lighting.ClockTime >= 19 or Lighting.ClockTime <= 5)) and (not cfg.sprouts.plantday or not (Lighting.ClockTime < 19) or not (Lighting.ClockTime > 5)))))) then
			local sproutCount = 0

			for k in pairs(tracked.sprouts) do
				sproutCount += 1
			end

			local field = getFieldAt(getRootPart().Position)
			local inFarmField = field and field.Name == cfg.autofarm.field1

			if inventory:Has({ ["Magic Bean"] = 1 }, inFarmField, inFarmField) then
				reportStatus(1, cfg.autofarm.field1)
				logger.log("Planting sprout in", cfg.autofarm.field1)
				setField(cfg.autofarm.field1)
				goToField()

				if inventory:Use("Magic Bean") then
					local sprouts = cfg.sprouts
					sprouts.left = sprouts.left - 1
					controls["Sprouts Left"].Text = "Amount Left: " .. cfg.sprouts.left
					inventory.time["Magic Bean"] = os.clock() - 24
					saveConfig()

					local function countSprouts()
						local sproutTotal = 0

						for k in pairs(tracked.sprouts) do
							sproutTotal += 1
						end

						return sproutTotal
					end

					local now = os.clock()

					while countSprouts() <= sproutCount and os.clock() - now < 2 do
						RunService.Heartbeat:Wait()
					end

					if sproutCount < countSprouts() then
						farmSprouts()
					end
				end
			end
		elseif sprout then
			local stats = discord.stats
			stats["Total Sprouts"] = stats["Total Sprouts"] + 1
			if logger.setTask then logger.setTask("Event", tostring(sproutType) .. " Sprout @ " .. sproutField.Name) end
			logger.log("Sprout: Found in", sproutField.Name, "(" .. sproutType .. ")")
			setField(sproutField.Name)
			local now = os.clock()

			while not (not sprout.Parent or not (os.clock() - now < 300)) do
				if not RunService.Heartbeat:Wait() then
					break
				end

				if not cfg.convert.convertHoney and not cfg.convert.convertHiveBalloon or not shouldConvert(true) then
					local newSprout, newSproutType = findSprout()

					if not (not newSprout or not (newSprout ~= sprout and not ((newSproutType ~= "Rare" or sproutType ~= "Basic") and (newSproutType ~= "Moon" or not (sproutType == "Basic" or sproutType == "Rare")) and (newSproutType ~= "Epic" or not (sproutType == "Basic" or sproutType == "Rare" or sproutType == "Moon"))))) then
						error("return", 0)
					end

					reportStatus(1, sproutField.Name)
					goToField()

					if sproutField.Name ~= "Mountain Top Field" or not tracked.mondo then
						if cfg.combat.avoidmobs then
							getAggroMobs()
						end

						if not (not cfg.autofarm.autosprinkler or farmState.field == sproutField.Name) then
							farmState:Handle()
						end

						farmStep({})
					else
						local avoidList = { [tracked.mondo.HumanoidRootPart.Position] = 40 }

						for k, avoidRadius in pairs(tracked.avoid) do
							avoidList[k] = avoidRadius
						end

						farmStep({ avoid = avoidList, skipoverlap = true })
					end
				elseif shouldConvert() then
					convertHoney()
				end
			end

			if os.clock() - now >= 300 then
				tracked.sprouts[sprout] = nil
				error("return", 0)
			end

			if not cfg.sprouts.plant or cfg.autofarm.field1 ~= sproutField.Name or not cfg.sprouts.amount or not (not not (cfg.sprouts.left > 0) and (sproutField.Name ~= "Mountain Top Field" or not tracked.mondo) and (sproutField.Name ~= "Coconut Field" or mobCooldown(monsterSpawners.CoconutCrab)) and (not cfg.sprouts.plantday and not cfg.sprouts.plantnight or not ((not cfg.sprouts.plantnight or not (Lighting.ClockTime >= 19 or Lighting.ClockTime <= 5)) and (not cfg.sprouts.plantday or not (Lighting.ClockTime < 19) or not (Lighting.ClockTime > 5))))) then
				local now2 = os.clock()

				while os.clock() - now2 < 20 do
					if not RunService.Heartbeat:Wait() then
						break
					end
					goToField()
					farmStep({ loot = true })
				end
			else
				local now2 = os.clock()

				while os.clock() - now2 < 20 do
					if not RunService.Heartbeat:Wait() then
						break
					end
					goToField()

					if cfg.sprouts.collect then
						farmStep({ loot = true })
					end

					if not (not cfg.sprouts.plant or not (not not (cfg.sprouts.left > 0) and (sproutField.Name ~= "Mountain Top Field" or not tracked.mondo) and (sproutField.Name ~= "Coconut Field" or mobCooldown(monsterSpawners.CoconutCrab)) and (not cfg.sprouts.plantday and not cfg.sprouts.plantnight or not ((not cfg.sprouts.plantnight or not (Lighting.ClockTime >= 19 or Lighting.ClockTime <= 5)) and (not cfg.sprouts.plantday or not (Lighting.ClockTime < 19) or not (Lighting.ClockTime > 5)))))) then
						local sproutInField = nil

						for k in pairs(tracked.sprouts) do
							if getFieldAt(k.Position) == sproutField then
								sproutInField = true
							end
						end

						if not sproutInField and inventory:Use("Magic Bean") then
							local sprouts = cfg.sprouts
							sprouts.left = sprouts.left - 1
							controls["Sprouts Left"].Text = "Amount Left: " .. cfg.sprouts.left
							inventory.time["Magic Bean"] = os.clock() - 24
							saveConfig()
							local stats2 = discord.stats
							stats2["Total Sprouts"] = stats2["Total Sprouts"] + 1
							logger.log("Planting sprout in", sproutField.Name)
							now2 = os.clock()
						end
					end
				end
			end
		end
	end
