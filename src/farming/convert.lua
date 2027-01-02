	do
		local function instantConvert()
			if cfg.convert.instantType["Honey Wreath"] then
				if (not gameGui.RBChallenge.Visible or gameGui.RBChallenge.Position.X.Scale > 0.9) and not (not toyUse:Do("Honey Wreath", true) or not (not cfg.convert.convertField or not ((not currentField or getFieldAt(getRootPart().Position) ~= currentField) and not (distanceTo(workspace.Toys["Honey Wreath"].Platform.Position) < 20)))) then
					local v123 = toyUse:Do("Honey Wreath")

					if v123 ~= "error" then
						if v123 then
							return true
						end
					else
						cfg.convert.instantType["Honey Wreath"] = nil
						controls["Instant Convert Type"].Set(cfg.convert.instantType)
					end
				end
			end

			if not cfg.convert.instantType["Micro Converter"] or not currentField or getFieldAt(getRootPart().Position) ~= currentField or not inventory:Use("Micro-Converter", true) then
				if not cfg.convert.instantType["Ticket Converters"] or not inventory:Has({ Ticket = 1 }) or (not toyUse:Do("Instant Converter", true) or not ((not cfg.convert.convertField or not ((not currentField or getFieldAt(getRootPart().Position) ~= currentField) and not (distanceTo(workspace.Toys["Instant Converter"].Platform.Position) < 20))) and toyUse:Do("Instant Converter"))) and not (not not (state.bees >= 10) and not (not toyUse:Do("Instant Converter B", true) or not ((not cfg.convert.convertField or not ((not currentField or getFieldAt(getRootPart().Position) ~= currentField) and not (distanceTo(workspace.Toys["Instant Converter B"].Platform.Position) < 20))) and toyUse:Do("Instant Converter B"))) or not not (state.bees >= 25) and not (not toyUse:Do("Instant Converter C", true) or not ((not cfg.convert.convertField or not ((not currentField or getFieldAt(getRootPart().Position) ~= currentField) and not (distanceTo(workspace.Toys["Instant Converter C"].Platform.Position) < 20))) and toyUse:Do("Instant Converter C")))) then
					return
				end
				return true
			end

			cache.Materials.microconverter = os.time()
			return true
		end

		bagPercent = function()
			local bagFillPercent = localPlayer.CoreStats.Pollen.Value / localPlayer.CoreStats.Capacity.Value * 100

			if cfg.convert.waitBeforeConverting then
				if not state.lastfullbag and cfg.convert.convertHoneyAt <= bagFillPercent then
					state.lastfullbag = os.clock()
				elseif bagFillPercent < cfg.convert.convertHoneyAt then
					state.lastfullbag = nil
				end
			end

			return bagFillPercent
		end

		local function getHiveBalloon()
			for _, child in ipairs(workspace.Balloons.HiveBalloons:GetChildren()) do
				local BalloonRoot = child:FindFirstChild("BalloonRoot")
				if not BalloonRoot then
					continue
				end

				if BalloonRoot.Position.X ~= localPlayer.SpawnPos.Value.Position.X then
					continue
				end
				return true
			end
		end

		shouldConvert = function(v124, v125)
			local bagFill = bagPercent()

			if v124 and cfg.convert.convertHoney and not buffs.FestiveBlessing then
				local ok25 = not cache.Materials.coconut

				if not ok25 then
					local coconut = cache.Materials.coconut
					ok25 = not not (os.time() - coconut > 10)
				end

				if ok25 then
					local ok24 = not cache.Materials.microconverter

					if not ok24 then
						local microconverter = cache.Materials.microconverter
						ok24 = not not (os.time() - microconverter > 5)
					end

					if ok24 then
						if state.beesmas and cfg.beesmas.snowflake and not buffs.CoolBreeze and (cfg.beesmas.snowflakeAt or 95) <= bagFill then
							local ok23 = not cache.Materials.snowflake

							if not ok23 then
								local snowflake = cache.Materials.snowflake
								ok23 = not not (os.time() - snowflake > 3)
							end

							if ok23 then
								if not (not currentField or getFieldAt(getRootPart().Position) ~= currentField or not inventory:Use("Snowflake", true)) then
									cache.Materials.snowflake = os.time()
									return
								end
							end
						end

						if cfg.convert.coconut and (cfg.convert.coconutAt or 75) <= bagFill then
							local ok22 = not cache.Materials.coconut

							if not ok22 then
								local coconut = cache.Materials.coconut
								ok22 = not not (os.time() - coconut > 10)
							end

							if ok22 then
								if not (not currentField or getFieldAt(getRootPart().Position) ~= currentField or not inventory:Use("Coconut", true)) then
									cache.Materials.coconut = os.time()
									return
								end
							end
						end
					end
				end
			end

			local ok19, coconut, ok18, microconverter, v127, ok15, whirligig, lastfullbag, character, ok16, whirligig2, lastfullbag2

			if not v124 then
				if not (not v124 or not cfg.convert.convertHoney or not cfg.convert.instantToggle or not cfg.convert.instantType or not (not buffs.FestiveBlessing and not not (cfg.convert.convertHoneyAt <= bagFill))) then
					ok19 = not cache.Materials.coconut

					if not ok19 then
						coconut = cache.Materials.coconut
						ok19 = not not (os.time() - coconut > 10)
					end

					if ok19 then
						ok18 = not cache.Materials.microconverter

						if not ok18 then
							microconverter = cache.Materials.microconverter
							ok18 = not not (os.time() - microconverter > 5)
						end

						if ok18 then
							v127 = instantConvert()
							if v127 then
								return shouldConvert(true)
							end

							if v127 == "continue" then
								return
							end
						end
					end
				end

				if not (not v125 or not (bagFill > 0 or not (not cfg.convert.convertHiveBalloon or not getHiveBalloon() or not cfg.convert.alwaysConvertBalloon and (not cfg.convert.convert6xBubbleBloat or not buffs.BubbleBloat or not (buffs.BubbleBloat.Size.Y.Scale > 0.8))))) then
					return true
				end

				if not (not cfg.convert.convertHiveBalloon or not getHiveBalloon()) then
					local balloonPercent = buffs.Balloon and buffs.Balloon.Percent.Size.Y.Scale * 60 or 0

					if balloonPercent <= cfg.convert.convertHiveBalloonAt then
						if not (not cfg.convert.resetWhenConverting or not (distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9)) then
							getHumanoid().Health = 0
							localPlayer.CharacterAdded:Wait()
							task.wait(1)
							return true
						end

						if not (not v124 or not cfg.convert.autoHoneyMask) then
							local character2 = localPlayer.Character

							if not character2:FindFirstChild("Honey Mask") then
								equipAccessory("Honey Mask")
							end
						end

						if not (not v124 or not cfg.convert.instantToggle or not cfg.convert.instantType) then
							if cfg.convert.instantType.Whirligig then
								ok15 = not cache.Materials.whirligig

								if not ok15 then
									whirligig = cache.Materials.whirligig
									ok15 = not not (os.time() - whirligig > 180)
								end

								if ok15 then
									if distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9 and inventory:Use("Whirligig") then
										cache.Materials.whirligig = os.time()
										task.wait(1)
									end
								end
							end
						end

						return true
					end
				end

				if not (not cfg.convert.convertHiveBalloon or not getHiveBalloon() or not (cfg.convert.convertHoneyAt <= bagFill)) then
					if not cfg.convert.convertField then
						if not (not cfg.convert.alwaysConvertBalloon and (not cfg.convert.convert6xBubbleBloat or not buffs.BubbleBloat or not (buffs.BubbleBloat.Size.Y.Scale > 0.8))) then
							if cfg.convert.waitBeforeConverting then
								lastfullbag = state.lastfullbag
								if os.clock() - lastfullbag < cfg.convert.timeToWait then
									return
								end
							end

							if not (not cfg.convert.resetWhenConverting or not (distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9)) then
								getHumanoid().Health = 0
								localPlayer.CharacterAdded:Wait()
								task.wait(1)
								return true
							end

							if not (not v124 or not cfg.convert.autoHoneyMask) then
								character = localPlayer.Character

								if not character:FindFirstChild("Honey Mask") then
									equipAccessory("Honey Mask")
								end
							end

							if not (not v124 or not cfg.convert.instantToggle or not cfg.convert.instantType or not cfg.convert.instantType.Whirligig) then
								ok16 = not cache.Materials.whirligig

								if not ok16 then
									whirligig2 = cache.Materials.whirligig
									ok16 = not not (os.time() - whirligig2 > 180)
								end

								if ok16 then
									if distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9 and inventory:Use("Whirligig") then
										cache.Materials.whirligig = os.time()
										task.wait(1)
									end
								end
							end

							return true
						end
					else
						local ok17 = not currentField or getFieldAt(getRootPart().Position) ~= currentField

						if ok17 then
							if distanceTo(locations.Ace) < 20 then
								if not (not cfg.convert.alwaysConvertBalloon and (not cfg.convert.convert6xBubbleBloat or not buffs.BubbleBloat or not (buffs.BubbleBloat.Size.Y.Scale > 0.8))) then
									if cfg.convert.waitBeforeConverting then
										lastfullbag = state.lastfullbag
										if os.clock() - lastfullbag < cfg.convert.timeToWait then
											return
										end
									end

									if not (not cfg.convert.resetWhenConverting or not (distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9)) then
										getHumanoid().Health = 0
										localPlayer.CharacterAdded:Wait()
										task.wait(1)
										return true
									end

									if not (not v124 or not cfg.convert.autoHoneyMask) then
										character = localPlayer.Character

										if not character:FindFirstChild("Honey Mask") then
											equipAccessory("Honey Mask")
										end
									end

									if not (not v124 or not cfg.convert.instantToggle or not cfg.convert.instantType or not cfg.convert.instantType.Whirligig) then
										ok16 = not cache.Materials.whirligig

										if not ok16 then
											whirligig2 = cache.Materials.whirligig
											ok16 = not not (os.time() - whirligig2 > 180)
										end

										if ok16 then
											if distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9 and inventory:Use("Whirligig") then
												cache.Materials.whirligig = os.time()
												task.wait(1)
											end
										end
									end

									return true
								end
							end
						elseif not (not cfg.convert.alwaysConvertBalloon and (not cfg.convert.convert6xBubbleBloat or not buffs.BubbleBloat or not (buffs.BubbleBloat.Size.Y.Scale > 0.8))) then
							if cfg.convert.waitBeforeConverting then
								lastfullbag = state.lastfullbag
								if os.clock() - lastfullbag < cfg.convert.timeToWait then
									return
								end
							end

							if not (not cfg.convert.resetWhenConverting or not (distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9)) then
								getHumanoid().Health = 0
								localPlayer.CharacterAdded:Wait()
								task.wait(1)
								return true
							end

							if not (not v124 or not cfg.convert.autoHoneyMask) then
								character = localPlayer.Character

								if not character:FindFirstChild("Honey Mask") then
									equipAccessory("Honey Mask")
								end
							end

							if not (not v124 or not cfg.convert.instantToggle or not cfg.convert.instantType or not cfg.convert.instantType.Whirligig) then
								ok16 = not cache.Materials.whirligig

								if not ok16 then
									whirligig2 = cache.Materials.whirligig
									ok16 = not not (os.time() - whirligig2 > 180)
								end

								if ok16 then
									if distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9 and inventory:Use("Whirligig") then
										cache.Materials.whirligig = os.time()
										task.wait(1)
									end
								end
							end

							return true
						end
					end
				end

				if not (not cfg.convert.convertHoney or not (not not (cfg.convert.convertHoneyAt <= bagFill) and not buffs.FestiveBlessing)) then
					if not cfg.convert.convertField or not ((not currentField or getFieldAt(getRootPart().Position) ~= currentField) and not (distanceTo(locations.Ace) < 20)) then
						if cfg.convert.waitBeforeConverting then
							lastfullbag2 = state.lastfullbag
							if os.clock() - lastfullbag2 < cfg.convert.timeToWait then
								return
							end
						end

						if not cfg.convert.resetWhenConverting or not (distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9) then
							return true
						end
						getHumanoid().Health = 0
						localPlayer.CharacterAdded:Wait()
						task.wait(1)
						return
					end
				end

				return
			end

			local ok21 = not cache.Materials.coconut

			if not ok21 then
				local coconut2 = cache.Materials.coconut
				ok21 = not (os.time() - coconut2 < 10)
			end

			if ok21 then
				local ok20 = not cache.Materials.microconverter

				if not ok20 then
					local microconverter2 = cache.Materials.microconverter
					ok20 = not (os.time() - microconverter2 < 5)
				end

				if ok20 then
					if not buffs.FestiveBlessing and (not cfg.autofarm.autopopstar or not buffs["Pop Star Aura"] and not buffs["Tidal Surge"]) then
						if (not cfg.autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) and (not cfg.autofarm.autogummystar or not buffs["Gummy Star Aura"]) then
							if not (not v124 or not cfg.convert.convertHoney or not cfg.convert.instantToggle or not cfg.convert.instantType or not (not buffs.FestiveBlessing and not not (cfg.convert.convertHoneyAt <= bagFill))) then
								ok19 = not cache.Materials.coconut

								if not ok19 then
									coconut = cache.Materials.coconut
									ok19 = not not (os.time() - coconut > 10)
								end

								if ok19 then
									ok18 = not cache.Materials.microconverter

									if not ok18 then
										microconverter = cache.Materials.microconverter
										ok18 = not not (os.time() - microconverter > 5)
									end

									if ok18 then
										v127 = instantConvert()
										if v127 then
											return shouldConvert(true)
										end

										if v127 == "continue" then
											return
										end
									end
								end
							end

							if not (not v125 or not (bagFill > 0 or not (not cfg.convert.convertHiveBalloon or not getHiveBalloon() or not cfg.convert.alwaysConvertBalloon and (not cfg.convert.convert6xBubbleBloat or not buffs.BubbleBloat or not (buffs.BubbleBloat.Size.Y.Scale > 0.8))))) then
								return true
							end

							if not (not cfg.convert.convertHiveBalloon or not getHiveBalloon()) then
								if (buffs.Balloon and buffs.Balloon.Percent.Size.Y.Scale * 60 or 0) <= cfg.convert.convertHiveBalloonAt then
									if not (not cfg.convert.resetWhenConverting or not (distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9)) then
										getHumanoid().Health = 0
										localPlayer.CharacterAdded:Wait()
										task.wait(1)
										return true
									end

									if not (not v124 or not cfg.convert.autoHoneyMask) then
										if not localPlayer.Character:FindFirstChild("Honey Mask") then
											equipAccessory("Honey Mask")
										end
									end

									if not (not v124 or not cfg.convert.instantToggle or not cfg.convert.instantType) then
										if cfg.convert.instantType.Whirligig then
											ok15 = not cache.Materials.whirligig

											if not ok15 then
												whirligig = cache.Materials.whirligig
												ok15 = not not (os.time() - whirligig > 180)
											end

											if ok15 then
												if distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9 and inventory:Use("Whirligig") then
													cache.Materials.whirligig = os.time()
													task.wait(1)
												end
											end
										end
									end

									return true
								end
							end

							if not (not cfg.convert.convertHiveBalloon or not getHiveBalloon() or not (cfg.convert.convertHoneyAt <= bagFill)) then
								if not cfg.convert.convertField then
									if not (not cfg.convert.alwaysConvertBalloon and (not cfg.convert.convert6xBubbleBloat or not buffs.BubbleBloat or not (buffs.BubbleBloat.Size.Y.Scale > 0.8))) then
										if cfg.convert.waitBeforeConverting then
											lastfullbag = state.lastfullbag
											if os.clock() - lastfullbag < cfg.convert.timeToWait then
												return
											end
										end

										if not (not cfg.convert.resetWhenConverting or not (distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9)) then
											getHumanoid().Health = 0
											localPlayer.CharacterAdded:Wait()
											task.wait(1)
											return true
										end

										if not (not v124 or not cfg.convert.autoHoneyMask) then
											character = localPlayer.Character

											if not character:FindFirstChild("Honey Mask") then
												equipAccessory("Honey Mask")
											end
										end

										if not (not v124 or not cfg.convert.instantToggle or not cfg.convert.instantType or not cfg.convert.instantType.Whirligig) then
											ok16 = not cache.Materials.whirligig

											if not ok16 then
												whirligig2 = cache.Materials.whirligig
												ok16 = not not (os.time() - whirligig2 > 180)
											end

											if ok16 then
												if distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9 and inventory:Use("Whirligig") then
													cache.Materials.whirligig = os.time()
													task.wait(1)
												end
											end
										end

										return true
									end
								elseif not currentField or getFieldAt(getRootPart().Position) ~= currentField then
									if distanceTo(locations.Ace) < 20 then
										if not (not cfg.convert.alwaysConvertBalloon and (not cfg.convert.convert6xBubbleBloat or not buffs.BubbleBloat or not (buffs.BubbleBloat.Size.Y.Scale > 0.8))) then
											if cfg.convert.waitBeforeConverting then
												lastfullbag = state.lastfullbag
												if os.clock() - lastfullbag < cfg.convert.timeToWait then
													return
												end
											end

											if not (not cfg.convert.resetWhenConverting or not (distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9)) then
												getHumanoid().Health = 0
												localPlayer.CharacterAdded:Wait()
												task.wait(1)
												return true
											end

											if not (not v124 or not cfg.convert.autoHoneyMask) then
												character = localPlayer.Character

												if not character:FindFirstChild("Honey Mask") then
													equipAccessory("Honey Mask")
												end
											end

											if not (not v124 or not cfg.convert.instantToggle or not cfg.convert.instantType or not cfg.convert.instantType.Whirligig) then
												ok16 = not cache.Materials.whirligig

												if not ok16 then
													whirligig2 = cache.Materials.whirligig
													ok16 = not not (os.time() - whirligig2 > 180)
												end

												if ok16 then
													if distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9 and inventory:Use("Whirligig") then
														cache.Materials.whirligig = os.time()
														task.wait(1)
													end
												end
											end

											return true
										end
									end
								elseif not (not cfg.convert.alwaysConvertBalloon and (not cfg.convert.convert6xBubbleBloat or not buffs.BubbleBloat or not (buffs.BubbleBloat.Size.Y.Scale > 0.8))) then
									if cfg.convert.waitBeforeConverting then
										lastfullbag = state.lastfullbag
										if os.clock() - lastfullbag < cfg.convert.timeToWait then
											return
										end
									end

									if not (not cfg.convert.resetWhenConverting or not (distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9)) then
										getHumanoid().Health = 0
										localPlayer.CharacterAdded:Wait()
										task.wait(1)
										return true
									end

									if not (not v124 or not cfg.convert.autoHoneyMask) then
										if not localPlayer.Character:FindFirstChild("Honey Mask") then
											equipAccessory("Honey Mask")
										end
									end

									if not (not v124 or not cfg.convert.instantToggle or not cfg.convert.instantType or not cfg.convert.instantType.Whirligig) then
										ok16 = not cache.Materials.whirligig

										if not ok16 then
											whirligig2 = cache.Materials.whirligig
											ok16 = not not (os.time() - whirligig2 > 180)
										end

										if ok16 then
											if distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9 and inventory:Use("Whirligig") then
												cache.Materials.whirligig = os.time()
												task.wait(1)
											end
										end
									end

									return true
								end
							end

							if not (not cfg.convert.convertHoney or not (not not (cfg.convert.convertHoneyAt <= bagFill) and not buffs.FestiveBlessing)) then
								if not cfg.convert.convertField or not ((not currentField or getFieldAt(getRootPart().Position) ~= currentField) and not (distanceTo(locations.Ace) < 20)) then
									if cfg.convert.waitBeforeConverting then
										lastfullbag2 = state.lastfullbag
										if os.clock() - lastfullbag2 < cfg.convert.timeToWait then
											return
										end
									end

									if not cfg.convert.resetWhenConverting or not (distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9) then
										return true
									end
									getHumanoid().Health = 0
									localPlayer.CharacterAdded:Wait()
									task.wait(1)
									return
								end
							end

							return
						end
					end
				end
			end
		end

		convertHoney = function()
			local ok = not cfg.convert.convertHiveBalloon or not getHiveBalloon()

			if ok then
				if logger.setTask then logger.setTask("Convert", "Hive") end
				logger.log("Converting honey")
			elseif not cfg.convert.alwaysConvertBalloon then
				if (buffs.Balloon and buffs.Balloon.Percent.Size.Y.Scale * 60 or 0) <= cfg.convert.convertHiveBalloonAt or not (not cfg.convert.convert6xBubbleBloat or not buffs.BubbleBloat or not (buffs.BubbleBloat.Size.Y.Scale > 0.8)) then
					if logger.setTask then logger.setTask("Convert", "Hive Balloon") end
					logger.log("Converting hive balloon")
				else
					if logger.setTask then logger.setTask("Convert", "Hive") end
					logger.log("Converting honey")
				end
			else
				if logger.setTask then logger.setTask("Convert", "Hive Balloon") end
				logger.log("Converting hive balloon")
			end

			while not (not cfg.convert.convertHoney and not cfg.convert.convertHiveBalloon or not shouldConvert(nil, true)) do
				if not RunService.Heartbeat:Wait() then
					break
				end
				local v124 = false

				local ok2, result = pcall(function()
					closePopups()

					if cfg.toys.enabled and cfg.boosters.enabled2 and (cfg.boosters.allowed or (cfg.boosters.dice and cfg.boosters.dice ~= "None")) then
						pickBoostedField(nil, true, true)
					end

					if distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9 then
						goTo(localPlayer.SpawnPos.Value.Position + Vector3.new(0, 0, cfg.vars.movement == "Tween" and 8 or 0), "Hive")

						if not (cfg.vars.movement ~= "Tween" or not (distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9)) then
							getHumanoid():MoveTo(localPlayer.SpawnPos.Value.Position + Vector3.new(0, 0, 8))
							task.wait(0.5)
						end
					end

					if not (not cfg.convert.convertHiveBalloon or not cfg.convert.useEnzymesBalloon or not getHiveBalloon()) then
						useItems({ Skip = true, Enzymes = true })
					end

					if state.beesmas and not (not cfg.beesmas.coolbreeze or buffs.CoolBreeze) then
						local ok = not cache.Materials.snowflake

						if not ok then
							local snowflake = cache.Materials.snowflake
							ok = not not (os.time() - snowflake > 3)
						end

						if ok then
							if inventory:Use("Snowflake", true) then
								cache.Materials.snowflake = os.time()
							end
						end
					end

					reportStatus(2)
					local activateResult = input:pressActivateButton()

					if activateResult == "To Make Honey, Collect Pollen From Flower Fields" then
						v124 = true
					elseif activateResult == "Stop Making Honey" then
						if cfg.convert.festivegift then
							if tokenSys.hasNear("2652424740", localPlayer.SpawnPos.Value.Position, 25) then
								farmFor({
									ignoreflower = true,
									ignorefield = true,
									ignoreprio = true,
									origin = localPlayer.SpawnPos.Value.Position,
									range = 25,
									loot2 = true,
									loot = true,
								}, 12)
							end
						end
					else
						secureCall(gameApi.Hives, localPlayer, state.hive.Platform.Value)
						local now = os.clock()

						while not (input:pressActivateButton() == "Stop Making Honey" or not (os.clock() - now < 2)) do
							RunService.Heartbeat:Wait()
						end

						if input:pressActivateButton() ~= "Stop Making Honey" then
							logger.warn("Failed to press convert button")
							logger.warn("Debug:", input:pressActivateButton())
						end
					end
				end)

				if not ok2 and not (result == "return" or string.find(result, "invalid key to 'next'", 1, true)) then
					task.wait()
					logger.warn(result)
					task.wait(1)
					task.wait(1)
					reportStatus(2)
				elseif not v124 then
					task.wait(1)
					reportStatus(2)
				else
					break
				end
			end

			logger.observe("Conversion / Waiting", 5)
			task.wait(5)
			state.conversions = state.conversions + 1
		end
	end
