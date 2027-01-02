		patterns = {
			CornerXSnake = { 20, 20, 0, 0, "4E", "1S", "4W", "1S", "4E", "1S", "4W", "1S", "4E" },
			Diamond = { 0, 20, 20, 0, "4SW", "4SE", "4NE", "4NW" },
			Square = { 15, 15, 0, 0, "3S", "3E", "3N", "3W" },
			E_lol = { 15, 30, 10, 10, "3E", "1S", "3W", "1S", "3E", "1S", "3W", "1S", "3E", "1S", "3W" },
			Tideshift = {
				20,
				20,
				20,
				10,
				"4E",
				"3S",
				"1W",
				"1.5N",
				"1W",
				"1.5S",
				"1W",
				"1.5N",
				"1W",
				"1.5S",
				"1W",
				"3N",
			},
		}

		local buffNames = {
			["rbxassetid://1629649299"] = "Focus",
			["rbxassetid://1472256444"] = "Baby Love",
			["rbxassetid://4097473201"] = "Dark Heat",
			["http://www.roblox.com/asset/?id=253828517"] = "Melody",
			["http://www.roblox.com/asset/?id=4528208186"] = "Flame Fuel",
			["rbxassetid://8173559749"] = "Precision",
			["rbxassetid://1442859163"] = "Red Boost",
			["rbxassetid://1442863423"] = "Blue Boost",
		}

		pickTarget = function(opts)
			local fallbackToken = nil
			local bestToken = nil
			local bestTarget = nil
			local flameOverride = nil
			local autofarm = cfg.autofarm
			local checkSmileyFirst = autofarm.smileyadaptive and not (opts.combo or opts.loot or opts.ignorefield or opts.range or opts.rbc or opts.avoid or opts.petals or opts.nowait)
			if checkSmileyFirst then
				local dSmiley, dSlack = nil, nil
				if autofarm.farmdupedtokens or opts.dupedtokensquest then
					dSmiley, dSlack = tokenSys.pickSmiley(opts)
				end
				local cSmiley, cSlack = tokenSys.pickCollectibleSmiley(opts)
				if dSmiley and (not cSmiley or (dSlack or math.huge) <= (cSlack or math.huge)) then
					return "Duped Smiley", dSmiley
				elseif cSmiley then
					return "Token", cSmiley
				end
			end

			if not (not autofarm.autoxflame or not (not opts.rbc and not opts.nowait and not opts.avoid and not opts.petals and not opts.dupedtokens and not opts.ignorefield and not opts.range and not opts.origin)) then
				for _, child in ipairs(state.passivesgrid:GetChildren()) do
					local BG = child:FindFirstChild("BG")
					local Icon = BG and BG:FindFirstChild("Icon")

					if not (not Icon or Icon.Image ~= "rbxassetid://2594637519") then
						if Icon.ImageTransparency == 0 then
							local passiveCount = tonumber(BG.Text.Text)

							if passiveCount >= 18 and tokenSys.scorchingReady() then
								opts.origin = position
								opts.range = passiveCount >= 22 and 30 or 40
								flameOverride = true
							end
						end

						break
					end
				end
			end

			local linkDistance, tokenIsCached, icon, tokenDistance, buffName, buffTimeLeft, buffTile, timerStart, timerDur, scale, cloudDistance, fuzzDistance, bubbleDistance, flameClusters, bestCluster, flameIsObject, joinedCluster, scorchingStacks, scale2, leafDistance

			if not (not flameOverride and not opts.loot) then
				if not opts.combo then
					-- Token selection ported from Atlas v1.2 (see tokenSys)
					local pickedToken, pickedFallback = tokenSys.pick(opts, flameOverride)
					if pickedToken then
						return "Token", pickedToken
					end
					if not opts.loot and opts.leavesquest then
						local bestLeaf, bestLeafDist = nil, nil
						for k in pairs(tracked.leaves) do
							if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
								local dL = distanceTo(k.Position, true)
								if not bestLeafDist or dL < bestLeafDist then
									bestLeaf, bestLeafDist = k, dL
								end
							end
						end
						if bestLeaf then
							return "Leaf", bestLeaf
						end
					end
					if pickedFallback and (not fallbackToken or pickedFallback.d < fallbackToken.d) then
						fallbackToken = pickedFallback
					end

					if not opts.loot then
						if autofarm.farmclouds then
							scale = buffs.Cloud and buffs.Cloud.Size.Y.Scale or 0

							if scale < 0.25 then
								for k in pairs(tracked.clouds) do
									if not ((not opts.ignorefield or getFieldAt(k.Plane.Position)) and not (not opts.ignorefield and getFieldAt(k.Plane.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Plane.Position, opts.avoid))) then
										cloudDistance = distanceTo(k.Plane.Position, true)

										if not bestTarget or cloudDistance < bestTarget.d then
											bestTarget = { d = cloudDistance, v = k.Plane }
										end
									end
								end

								if bestTarget then
									return "Cloud", bestTarget.v
								end
							end
						end

						if autofarm.farmfuzzbombs then
							for k in pairs(tracked.fuzzbombs) do
								if not (not k:FindFirstChild("Plane") or not ((not opts.range or (opts.origin - k.Plane.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Plane.Position)) and not (not opts.ignorefield and getFieldAt(k.Plane.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Plane.Position, opts.avoid))))) then
									fuzzDistance = distanceTo(k.Plane.Position, true)

									if not bestTarget or fuzzDistance < bestTarget.d then
										bestTarget = { d = fuzzDistance, v = k.Plane }
									end
								end
							end

							if bestTarget then
								return "Fuzz", bestTarget.v
							end
						end

						if not (not autofarm.farmbubbles and (not autofarm.autopopstar or not buffs["Pop Star Aura"] and not buffs["Tidal Surge"])) then
							for k, bubble in pairs(tracked.bubbles) do
								if type(k) == "number" then
									k = bubble
								end

								if not opts.range or (opts.origin - k.Position).magnitude < opts.range then
									if not opts.ignorefield or getFieldAt(k.Position) then
										if opts.ignorefield then
											continue
										end

										if getFieldAt(k.Position) ~= currentField then
											continue
										end
									end

									if not opts.avoid or not isPathClear(k.Position, opts.avoid) then
										bubbleDistance = distanceTo(k.Position, true)

										if not bestTarget or bubbleDistance < bestTarget.d then
											bestTarget = { d = bubbleDistance, v = k }
										end
									end
								end
							end

							if bestTarget then
								return "Bubble", bestTarget.v
							end
						end

						if autofarm.farmfires then
							scale2 = buffs.Flame and buffs.Flame.Size.Y.Scale or 0

							if scale2 < 0.85 then
								flameClusters = {}
								bestCluster = nil

								for k, flame in pairs(tracked.flames) do
									flameIsObject = type(flame) ~= "number"

									if flameIsObject then
										k = flame
									end

									if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
										joinedCluster = nil

										for k2, cluster in pairs(flameClusters) do
											if (cluster[1].Position - k.Position).magnitude < 15 then
												table.insert(flameClusters[k2], k)
												joinedCluster = true
												break
											end
										end

										if not joinedCluster then
											table.insert(flameClusters, { k })
										end
									else
										tracked.flames[k] = nil
										tracked.flames[k.Position] = nil
									end
								end

								for _, cluster in pairs(flameClusters) do
									if not bestCluster or bestCluster[2] < #cluster then
										bestCluster = { cluster[1], #cluster }
									end
								end

								if bestCluster then
									return "Flame", bestCluster[1]
								end
							elseif not (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) then
								if cfg.autofarm.scorchingscore == 0 then
									flameClusters = {}
									bestCluster = nil

									for k, flame in pairs(tracked.flames) do
										flameIsObject = type(flame) ~= "number"

										if flameIsObject then
											k = flame
										end

										if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
											joinedCluster = nil

											for k2, cluster in pairs(flameClusters) do
												if (cluster[1].Position - k.Position).magnitude < 15 then
													table.insert(flameClusters[k2], k)
													joinedCluster = true
													break
												end
											end

											if not joinedCluster then
												table.insert(flameClusters, { k })
											end
										else
											tracked.flames[k] = nil
											tracked.flames[k.Position] = nil
										end
									end

									for _, cluster in pairs(flameClusters) do
										if not bestCluster or bestCluster[2] < #cluster then
											bestCluster = { cluster[1], #cluster }
										end
									end

									if bestCluster then
										return "Flame", bestCluster[1]
									end
								else
									scorchingStacks = tonumber(string.match(buffs["Scorching Star Aura"].Text, "%d+")) or 0

									if scorchingStacks < cfg.autofarm.scorchingscore then
										flameClusters = {}
										bestCluster = nil

										for k, flame in pairs(tracked.flames) do
											flameIsObject = type(flame) ~= "number"

											if flameIsObject then
												k = flame
											end

											if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
												joinedCluster = nil

												for k2, cluster in pairs(flameClusters) do
													if (cluster[1].Position - k.Position).magnitude < 15 then
														table.insert(flameClusters[k2], k)
														joinedCluster = true
														break
													end
												end

												if not joinedCluster then
													table.insert(flameClusters, { k })
												end
											else
												tracked.flames[k] = nil
												tracked.flames[k.Position] = nil
											end
										end

										for _, cluster in pairs(flameClusters) do
											if not bestCluster or bestCluster[2] < #cluster then
												bestCluster = { cluster[1], #cluster }
											end
										end

										if bestCluster then
											return "Flame", bestCluster[1]
										end
									end
								end
							end
						elseif not (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) then
							if cfg.autofarm.scorchingscore == 0 then
								flameClusters = {}
								bestCluster = nil

								for k, flame in pairs(tracked.flames) do
									flameIsObject = type(flame) ~= "number"

									if flameIsObject then
										k = flame
									end

									if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
										joinedCluster = nil

										for k2, cluster in pairs(flameClusters) do
											if (cluster[1].Position - k.Position).magnitude < 15 then
												table.insert(flameClusters[k2], k)
												joinedCluster = true
												break
											end
										end

										if not joinedCluster then
											table.insert(flameClusters, { k })
										end
									else
										tracked.flames[k] = nil
										tracked.flames[k.Position] = nil
									end
								end

								for _, cluster in pairs(flameClusters) do
									if not bestCluster or bestCluster[2] < #cluster then
										bestCluster = { cluster[1], #cluster }
									end
								end

								if bestCluster then
									return "Flame", bestCluster[1]
								end
							else
								scorchingStacks = tonumber(string.match(buffs["Scorching Star Aura"].Text, "%d+")) or 0

								if scorchingStacks < cfg.autofarm.scorchingscore then
									flameClusters = {}
									bestCluster = nil

									for k, flame in pairs(tracked.flames) do
										flameIsObject = type(flame) ~= "number"

										if flameIsObject then
											k = flame
										end

										if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
											joinedCluster = nil

											for k2, cluster in pairs(flameClusters) do
												if (cluster[1].Position - k.Position).magnitude < 15 then
													table.insert(flameClusters[k2], k)
													joinedCluster = true
													break
												end
											end

											if not joinedCluster then
												table.insert(flameClusters, { k })
											end
										else
											tracked.flames[k] = nil
											tracked.flames[k.Position] = nil
										end
									end

									for _, cluster in pairs(flameClusters) do
										if not bestCluster or bestCluster[2] < #cluster then
											bestCluster = { cluster[1], #cluster }
										end
									end

									if bestCluster then
										return "Flame", bestCluster[1]
									end
								end
							end
						end

						if autofarm.farmtriangulate then
							for k in pairs(tracked.triangulate) do
								if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
									return "Triangulate"
								end
							end
						end
					end

					if fallbackToken then
						return "Token", fallbackToken.v
					end

					if not opts.loot and (autofarm.farmleaves or opts.leavesquest) then
						for k in pairs(tracked.leaves) do
							if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
								leafDistance = distanceTo(k.Position, true)

								if not bestTarget or leafDistance < bestTarget.d then
									bestTarget = { d = leafDistance, v = k }
								end
							end
						end

						if bestTarget then
							return "Leaf", bestTarget.v
						end
					end

					return
				end

				local comboamount = autofarm.comboamount
				local comboamount2 = tracked.comboamount

				if not (comboamount == 0 or not comboamount2) then
					local time = comboamount2.time

					if not (os.clock() - time > 30 or comboamount2.amount < comboamount) then
						-- Token selection ported from Atlas v1.2 (see tokenSys)
						local pickedToken, pickedFallback = tokenSys.pick(opts, flameOverride)
						if pickedToken then
							return "Token", pickedToken
						end
						if pickedFallback and (not fallbackToken or pickedFallback.d < fallbackToken.d) then
							fallbackToken = pickedFallback
						end

						if not opts.loot then
							if autofarm.farmclouds then
								scale = buffs.Cloud and buffs.Cloud.Size.Y.Scale or 0

								if scale < 0.25 then
									for k in pairs(tracked.clouds) do
										if not ((not opts.ignorefield or getFieldAt(k.Plane.Position)) and not (not opts.ignorefield and getFieldAt(k.Plane.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Plane.Position, opts.avoid))) then
											cloudDistance = distanceTo(k.Plane.Position, true)

											if not bestTarget or cloudDistance < bestTarget.d then
												bestTarget = { d = cloudDistance, v = k.Plane }
											end
										end
									end

									if bestTarget then
										return "Cloud", bestTarget.v
									end
								end
							end

							if autofarm.farmfuzzbombs then
								for k in pairs(tracked.fuzzbombs) do
									if not (not k:FindFirstChild("Plane") or not ((not opts.range or (opts.origin - k.Plane.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Plane.Position)) and not (not opts.ignorefield and getFieldAt(k.Plane.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Plane.Position, opts.avoid))))) then
										fuzzDistance = distanceTo(k.Plane.Position, true)

										if not bestTarget or fuzzDistance < bestTarget.d then
											bestTarget = { d = fuzzDistance, v = k.Plane }
										end
									end
								end

								if bestTarget then
									return "Fuzz", bestTarget.v
								end
							end

							if not (not autofarm.farmbubbles and (not autofarm.autopopstar or not buffs["Pop Star Aura"] and not buffs["Tidal Surge"])) then
								for k, bubble in pairs(tracked.bubbles) do
									if type(k) == "number" then
										k = bubble
									end

									if not opts.range or (opts.origin - k.Position).magnitude < opts.range then
										if not opts.ignorefield or getFieldAt(k.Position) then
											if opts.ignorefield then
												continue
											end

											if getFieldAt(k.Position) ~= currentField then
												continue
											end
										end

										if not opts.avoid or not isPathClear(k.Position, opts.avoid) then
											bubbleDistance = distanceTo(k.Position, true)

											if not bestTarget or bubbleDistance < bestTarget.d then
												bestTarget = { d = bubbleDistance, v = k }
											end
										end
									end
								end

								if bestTarget then
									return "Bubble", bestTarget.v
								end
							end

							if autofarm.farmfires then
								scale2 = buffs.Flame and buffs.Flame.Size.Y.Scale or 0

								if scale2 < 0.85 then
									flameClusters = {}
									bestCluster = nil

									for k, flame in pairs(tracked.flames) do
										flameIsObject = type(flame) ~= "number"

										if flameIsObject then
											k = flame
										end

										if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
											joinedCluster = nil

											for k2, cluster in pairs(flameClusters) do
												if (cluster[1].Position - k.Position).magnitude < 15 then
													table.insert(flameClusters[k2], k)
													joinedCluster = true
													break
												end
											end

											if not joinedCluster then
												table.insert(flameClusters, { k })
											end
										else
											tracked.flames[k] = nil
											tracked.flames[k.Position] = nil
										end
									end

									for _, cluster in pairs(flameClusters) do
										if not bestCluster or bestCluster[2] < #cluster then
											bestCluster = { cluster[1], #cluster }
										end
									end

									if bestCluster then
										return "Flame", bestCluster[1]
									end
								elseif not (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) then
									if cfg.autofarm.scorchingscore == 0 then
										flameClusters = {}
										bestCluster = nil

										for k, flame in pairs(tracked.flames) do
											flameIsObject = type(flame) ~= "number"

											if flameIsObject then
												k = flame
											end

											if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
												joinedCluster = nil

												for k2, cluster in pairs(flameClusters) do
													if (cluster[1].Position - k.Position).magnitude < 15 then
														table.insert(flameClusters[k2], k)
														joinedCluster = true
														break
													end
												end

												if not joinedCluster then
													table.insert(flameClusters, { k })
												end
											else
												tracked.flames[k] = nil
												tracked.flames[k.Position] = nil
											end
										end

										for _, cluster in pairs(flameClusters) do
											if not bestCluster or bestCluster[2] < #cluster then
												bestCluster = { cluster[1], #cluster }
											end
										end

										if bestCluster then
											return "Flame", bestCluster[1]
										end
									else
										scorchingStacks = tonumber(string.match(buffs["Scorching Star Aura"].Text, "%d+")) or 0

										if scorchingStacks < cfg.autofarm.scorchingscore then
											flameClusters = {}
											bestCluster = nil

											for k, flame in pairs(tracked.flames) do
												flameIsObject = type(flame) ~= "number"

												if flameIsObject then
													k = flame
												end

												if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
													joinedCluster = nil

													for k2, cluster in pairs(flameClusters) do
														if (cluster[1].Position - k.Position).magnitude < 15 then
															table.insert(flameClusters[k2], k)
															joinedCluster = true
															break
														end
													end

													if not joinedCluster then
														table.insert(flameClusters, { k })
													end
												else
													tracked.flames[k] = nil
													tracked.flames[k.Position] = nil
												end
											end

											for _, cluster in pairs(flameClusters) do
												if not bestCluster or bestCluster[2] < #cluster then
													bestCluster = { cluster[1], #cluster }
												end
											end

											if bestCluster then
												return "Flame", bestCluster[1]
											end
										end
									end
								end
							elseif not (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) then
								if cfg.autofarm.scorchingscore == 0 then
									flameClusters = {}
									bestCluster = nil

									for k, flame in pairs(tracked.flames) do
										flameIsObject = type(flame) ~= "number"

										if flameIsObject then
											k = flame
										end

										if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
											joinedCluster = nil

											for k2, cluster in pairs(flameClusters) do
												if (cluster[1].Position - k.Position).magnitude < 15 then
													table.insert(flameClusters[k2], k)
													joinedCluster = true
													break
												end
											end

											if not joinedCluster then
												table.insert(flameClusters, { k })
											end
										else
											tracked.flames[k] = nil
											tracked.flames[k.Position] = nil
										end
									end

									for _, cluster in pairs(flameClusters) do
										if not bestCluster or bestCluster[2] < #cluster then
											bestCluster = { cluster[1], #cluster }
										end
									end

									if bestCluster then
										return "Flame", bestCluster[1]
									end
								else
									scorchingStacks = tonumber(string.match(buffs["Scorching Star Aura"].Text, "%d+")) or 0

									if scorchingStacks < cfg.autofarm.scorchingscore then
										flameClusters = {}
										bestCluster = nil

										for k, flame in pairs(tracked.flames) do
											flameIsObject = type(flame) ~= "number"

											if flameIsObject then
												k = flame
											end

											if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
												joinedCluster = nil

												for k2, cluster in pairs(flameClusters) do
													if (cluster[1].Position - k.Position).magnitude < 15 then
														table.insert(flameClusters[k2], k)
														joinedCluster = true
														break
													end
												end

												if not joinedCluster then
													table.insert(flameClusters, { k })
												end
											else
												tracked.flames[k] = nil
												tracked.flames[k.Position] = nil
											end
										end

										for _, cluster in pairs(flameClusters) do
											if not bestCluster or bestCluster[2] < #cluster then
												bestCluster = { cluster[1], #cluster }
											end
										end

										if bestCluster then
											return "Flame", bestCluster[1]
										end
									end
								end
							end

							if autofarm.farmtriangulate then
								for k in pairs(tracked.triangulate) do
									if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
										return "Triangulate"
									end
								end
							end
						end

						if fallbackToken then
							return "Token", fallbackToken.v
						end

						if not opts.loot and (autofarm.farmleaves or opts.leavesquest) then
							for k in pairs(tracked.leaves) do
								if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
									leafDistance = distanceTo(k.Position, true)

									if not bestTarget or leafDistance < bestTarget.d then
										bestTarget = { d = leafDistance, v = k }
									end
								end
							end

							if bestTarget then
								return "Leaf", bestTarget.v
							end
						end

						return
					end
				end

				for k in pairs(tracked.combococonuts) do
					local comboDistance

					if opts.ignorefield then
						if not getFieldAt(k.Position) then
							if not (not opts.avoid or not isPathClear(k.Position, opts.avoid)) then
								continue
							end
							comboDistance = distanceTo(k.Position, true)
							if not (not bestTarget or comboDistance < bestTarget.d) then
								continue
							end
							bestTarget = { d = comboDistance, v = k }
							continue
						end
					end

					if not opts.ignorefield and getFieldAt(k.Position) == currentField then
						if not opts.avoid or not isPathClear(k.Position, opts.avoid) then
							comboDistance = distanceTo(k.Position, true)

							if not bestTarget or comboDistance < bestTarget.d then
								bestTarget = { d = comboDistance, v = k }
							end
						end
					end
				end

				if not bestTarget then
					-- Token selection ported from Atlas v1.2 (see tokenSys)
					local pickedToken, pickedFallback = tokenSys.pick(opts, flameOverride)
					if pickedToken then
						return "Token", pickedToken
					end
					if not opts.loot and opts.leavesquest then
						local bestLeaf, bestLeafDist = nil, nil
						for k in pairs(tracked.leaves) do
							if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
								local dL = distanceTo(k.Position, true)
								if not bestLeafDist or dL < bestLeafDist then
									bestLeaf, bestLeafDist = k, dL
								end
							end
						end
						if bestLeaf then
							return "Leaf", bestLeaf
						end
					end
					if pickedFallback and (not fallbackToken or pickedFallback.d < fallbackToken.d) then
						fallbackToken = pickedFallback
					end

					if not opts.loot then
						if autofarm.farmclouds then
							scale = buffs.Cloud and buffs.Cloud.Size.Y.Scale or 0

							if scale < 0.25 then
								for k in pairs(tracked.clouds) do
									if not ((not opts.ignorefield or getFieldAt(k.Plane.Position)) and not (not opts.ignorefield and getFieldAt(k.Plane.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Plane.Position, opts.avoid))) then
										cloudDistance = distanceTo(k.Plane.Position, true)

										if not bestTarget or cloudDistance < bestTarget.d then
											bestTarget = { d = cloudDistance, v = k.Plane }
										end
									end
								end

								if bestTarget then
									return "Cloud", bestTarget.v
								end
							end
						end

						if autofarm.farmfuzzbombs then
							for k in pairs(tracked.fuzzbombs) do
								if not (not k:FindFirstChild("Plane") or not ((not opts.range or (opts.origin - k.Plane.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Plane.Position)) and not (not opts.ignorefield and getFieldAt(k.Plane.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Plane.Position, opts.avoid))))) then
									fuzzDistance = distanceTo(k.Plane.Position, true)

									if not bestTarget or fuzzDistance < bestTarget.d then
										bestTarget = { d = fuzzDistance, v = k.Plane }
									end
								end
							end

							if bestTarget then
								return "Fuzz", bestTarget.v
							end
						end

						if not (not autofarm.farmbubbles and (not autofarm.autopopstar or not buffs["Pop Star Aura"] and not buffs["Tidal Surge"])) then
							for k, bubble in pairs(tracked.bubbles) do
								if type(k) == "number" then
									k = bubble
								end

								if not opts.range or (opts.origin - k.Position).magnitude < opts.range then
									if not opts.ignorefield or getFieldAt(k.Position) then
										if opts.ignorefield then
											continue
										end

										if getFieldAt(k.Position) ~= currentField then
											continue
										end
									end

									if not opts.avoid or not isPathClear(k.Position, opts.avoid) then
										bubbleDistance = distanceTo(k.Position, true)

										if not bestTarget or bubbleDistance < bestTarget.d then
											bestTarget = { d = bubbleDistance, v = k }
										end
									end
								end
							end

							if bestTarget then
								return "Bubble", bestTarget.v
							end
						end

						if autofarm.farmfires then
							scale2 = buffs.Flame and buffs.Flame.Size.Y.Scale or 0

							if scale2 < 0.85 then
								flameClusters = {}
								bestCluster = nil

								for k, flame in pairs(tracked.flames) do
									flameIsObject = type(flame) ~= "number"

									if flameIsObject then
										k = flame
									end

									if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
										joinedCluster = nil

										for k2, cluster in pairs(flameClusters) do
											if (cluster[1].Position - k.Position).magnitude < 15 then
												table.insert(flameClusters[k2], k)
												joinedCluster = true
												break
											end
										end

										if not joinedCluster then
											table.insert(flameClusters, { k })
										end
									else
										tracked.flames[k] = nil
										tracked.flames[k.Position] = nil
									end
								end

								for _, cluster in pairs(flameClusters) do
									if not bestCluster or bestCluster[2] < #cluster then
										bestCluster = { cluster[1], #cluster }
									end
								end

								if bestCluster then
									return "Flame", bestCluster[1]
								end
							elseif not (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) then
								if cfg.autofarm.scorchingscore == 0 then
									flameClusters = {}
									bestCluster = nil

									for k, flame in pairs(tracked.flames) do
										flameIsObject = type(flame) ~= "number"

										if flameIsObject then
											k = flame
										end

										if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
											joinedCluster = nil

											for k2, cluster in pairs(flameClusters) do
												if (cluster[1].Position - k.Position).magnitude < 15 then
													table.insert(flameClusters[k2], k)
													joinedCluster = true
													break
												end
											end

											if not joinedCluster then
												table.insert(flameClusters, { k })
											end
										else
											tracked.flames[k] = nil
											tracked.flames[k.Position] = nil
										end
									end

									for _, cluster in pairs(flameClusters) do
										if not bestCluster or bestCluster[2] < #cluster then
											bestCluster = { cluster[1], #cluster }
										end
									end

									if bestCluster then
										return "Flame", bestCluster[1]
									end
								else
									scorchingStacks = tonumber(string.match(buffs["Scorching Star Aura"].Text, "%d+")) or 0

									if scorchingStacks < cfg.autofarm.scorchingscore then
										flameClusters = {}
										bestCluster = nil

										for k, flame in pairs(tracked.flames) do
											flameIsObject = type(flame) ~= "number"

											if flameIsObject then
												k = flame
											end

											if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
												joinedCluster = nil

												for k2, cluster in pairs(flameClusters) do
													if (cluster[1].Position - k.Position).magnitude < 15 then
														table.insert(flameClusters[k2], k)
														joinedCluster = true
														break
													end
												end

												if not joinedCluster then
													table.insert(flameClusters, { k })
												end
											else
												tracked.flames[k] = nil
												tracked.flames[k.Position] = nil
											end
										end

										for _, cluster in pairs(flameClusters) do
											if not bestCluster or bestCluster[2] < #cluster then
												bestCluster = { cluster[1], #cluster }
											end
										end

										if bestCluster then
											return "Flame", bestCluster[1]
										end
									end
								end
							end
						elseif not (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) then
							if cfg.autofarm.scorchingscore == 0 then
								flameClusters = {}
								bestCluster = nil

								for k, flame in pairs(tracked.flames) do
									flameIsObject = type(flame) ~= "number"

									if flameIsObject then
										k = flame
									end

									if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
										joinedCluster = nil

										for k2, cluster in pairs(flameClusters) do
											if (cluster[1].Position - k.Position).magnitude < 15 then
												table.insert(flameClusters[k2], k)
												joinedCluster = true
												break
											end
										end

										if not joinedCluster then
											table.insert(flameClusters, { k })
										end
									else
										tracked.flames[k] = nil
										tracked.flames[k.Position] = nil
									end
								end

								for _, cluster in pairs(flameClusters) do
									if not bestCluster or bestCluster[2] < #cluster then
										bestCluster = { cluster[1], #cluster }
									end
								end

								if bestCluster then
									return "Flame", bestCluster[1]
								end
							else
								scorchingStacks = tonumber(string.match(buffs["Scorching Star Aura"].Text, "%d+")) or 0

								if scorchingStacks < cfg.autofarm.scorchingscore then
									flameClusters = {}
									bestCluster = nil

									for k, flame in pairs(tracked.flames) do
										flameIsObject = type(flame) ~= "number"

										if flameIsObject then
											k = flame
										end

										if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
											joinedCluster = nil

											for k2, cluster in pairs(flameClusters) do
												if (cluster[1].Position - k.Position).magnitude < 15 then
													table.insert(flameClusters[k2], k)
													joinedCluster = true
													break
												end
											end

											if not joinedCluster then
												table.insert(flameClusters, { k })
											end
										else
											tracked.flames[k] = nil
											tracked.flames[k.Position] = nil
										end
									end

									for _, cluster in pairs(flameClusters) do
										if not bestCluster or bestCluster[2] < #cluster then
											bestCluster = { cluster[1], #cluster }
										end
									end

									if bestCluster then
										return "Flame", bestCluster[1]
									end
								end
							end
						end

						if autofarm.farmtriangulate then
							for k in pairs(tracked.triangulate) do
								if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
									return "Triangulate"
								end
							end
						end
					end

					if fallbackToken then
						return "Token", fallbackToken.v
					end

					if not opts.loot and (autofarm.farmleaves or opts.leavesquest) then
						for k in pairs(tracked.leaves) do
							if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
								leafDistance = distanceTo(k.Position, true)

								if not bestTarget or leafDistance < bestTarget.d then
									bestTarget = { d = leafDistance, v = k }
								end
							end
						end

						if bestTarget then
							return "Leaf", bestTarget.v
						end
					end

					return
				end

				local comboCoconut = bestTarget.v

				if comboamount ~= 0 then
					tracked.comboamount = {
						time = os.clock(),
						amount = comboCoconut.Name == true and comboCoconut.Points or tonumber(string.match(comboCoconut.GuiAttach.Gui.TextLabel.Text, "%d+")) or 1,
					}
				end

				return "Combo Coconut", comboCoconut
			end

			local preciseCount = 0
			local bestPrecise = nil
			local scorchingStarAura = autofarm.autoscorchingstar and buffs["Scorching Star Aura"]
			local standInPrecise = cfg.convert.standInPrecise and localPlayer.CoreStats.Pollen.Value / localPlayer.CoreStats.Capacity.Value * 100 >= cfg.convert.standInPreciseAt
			local precision, preciseMarkActive, preciseMarkCount, name, isPurpleMark, preciseKind, preciseDistance, precise2Kind, ownGroup, otherMark, sameGroupMark, precise2Distance, showerWalkTime, start, showerArrival, showerScore, start2, target3, now, start3, target2, now2, start4, petalDistance, target, now3, start5, duped, match, icon2, dupedDistance, coconutWalkTime, start6, coconutArrival, coconutScore, start7, bestBloom, Stem, bloomDistance

			if not autofarm.farmcombococonuts then
				if not (not standInPrecise and not autofarm.farmprecise and not autofarm.farmprecisemark) then
					precision = buffs.Precision
					preciseMarkActive = autofarm.farmprecisemark and precision and precision.Text.Text == "x10" and precision.Percent.Size.Y.Scale > 0.5
					preciseMarkCount = 0

					if scorchingStarAura then
						for k in pairs(tracked.precisemark) do
							preciseMarkCount += 1
						end

						if preciseMarkCount < 3 then
							scorchingStarAura = false
						end
					end

					if not state.precise then
						for k in pairs(tracked.precise) do
							preciseCount += 1
							name = k.BrickColor.Name

							if not (name == "Flint" or touchedMarks[k]) then
								isPurpleMark = name == "Alder"
								preciseKind = standInPrecise and "Precise Convert" or isPurpleMark and preciseMarkActive and not scorchingStarAura and "Precise Purple" or (not preciseMarkActive or scorchingStarAura) and "Precise"

								if (not preciseKind or preciseKind == "Precise") and not isPurpleMark and not (not preciseMarkActive or scorchingStarAura) then
									if not opts.avoid then
										opts.avoid = {}
									end

									opts.avoid[k] = 7
								end

								if preciseKind then
									if not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
										preciseDistance = distanceTo(k.Position, true)

										if not bestPrecise or preciseDistance < bestPrecise.d then
											bestPrecise = { name = preciseKind, d = preciseDistance, v = k }
										end
									end
								end
							end
						end
					else
						for k, preciseMark in pairs(tracked.precise2) do
							preciseCount += 1

							if not preciseMark.Touched and not touchedMarks[preciseMark] then
								precise2Kind = standInPrecise and "Precise2Convert" or preciseMark.Mark and preciseMarkActive and not scorchingStarAura and "Precise2Purple" or (not preciseMarkActive or scorchingStarAura) and "Precise2"

								if precise2Kind ~= "Precise2Convert" then
									ownGroup = tracked.precisegroup[k]

									for k2, groupValue in pairs(tracked.precisegroup) do
										if ownGroup ~= groupValue then
											if not (not preciseMarkActive or scorchingStarAura) then
												otherMark = tracked.precise2[k2]

												if not (not otherMark or not (not otherMark.Mark and not otherMark.Touched and not touchedMarks[otherMark])) then
													if not opts.avoid then
														opts.avoid = {}
													end

													opts.avoid[otherMark] = 7
												end
											end
										else
											sameGroupMark = tracked.precise2[k2]

											if not (not sameGroupMark or not (not sameGroupMark.Mark and sameGroupMark.Touched)) then
												precise2Kind = "Precise2All"
											end
										end
									end
								end

								if (not precise2Kind or precise2Kind == "Precise2") and not preciseMark.Mark and not (not preciseMarkActive or scorchingStarAura) then
									if not opts.avoid then
										opts.avoid = {}
									end

									opts.avoid[preciseMark] = 7
								end

								if precise2Kind then
									if not ((not opts.ignorefield or getFieldAt(preciseMark.Position)) and not (not opts.ignorefield and getFieldAt(preciseMark.Position) == currentField) or not (not opts.avoid or not isPathClear(preciseMark.Position, opts.avoid))) then
										precise2Distance = distanceTo(preciseMark.Position, true)

										if not bestPrecise or precise2Distance < bestPrecise.d then
											bestPrecise = { name = precise2Kind, d = precise2Distance, v = preciseMark }
										end
									end
								end
							end
						end
					end
				end

				if not opts.nowait and autofarm.farmshowers then
					if not cfg.detected.fastshowertween then
						for k, shower in pairs(tracked.showers) do
							showerWalkTime = distanceTo(k.Position, true) / getHumanoid().WalkSpeed
							start = k.Name == true and k.Start or shower
							showerArrival = os.time() + showerWalkTime

							if showerArrival < start + 1.9 then
								showerScore = start + showerWalkTime + (start + 1.9 - showerArrival)

								if (not bestTarget or showerScore < bestTarget.score) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
									bestTarget = { v = k, score = showerScore }
								end
							end
						end
					else
						for k in pairs(tracked.showers) do
							start2 = k.Name == true and k.Start or k.Transparency

							if (not bestTarget or start2 < bestTarget.t) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
								bestTarget = { t = start2, v = k }
							end
						end
					end

					if bestTarget then
						return "Shower", bestTarget.v
					end
				end

				if not opts.nowait and autofarm.farmlobs and state.lobFarm and state.lobFarm.pickLob then
					local lobTarget = state.lobFarm.pickLob(opts, "priority")
					if lobTarget then
						return "Lob", lobTarget
					end
				end

				if not (not bestPrecise or not (bestPrecise.name == "Precise" or not not (preciseCount > 2))) then
					return bestPrecise.name, bestPrecise.v
				end

				if not (not autofarm.farmdupedtokens and not opts.dupedtokensquest) then
					if not checkSmileyFirst then
						local smiley = tokenSys.pickSmiley(opts)
						if smiley then return "Duped Smiley", smiley end
					end

					if not buffs.Bear then
						for k, bearEntry in pairs(tracked.dupedbear) do
							if type(k) == "number" then
								k = bearEntry
							end

							target2 = k.Position - Vector3.new(0, 10, 0)
							now2 = os.clock()
							start4 = k.Name == true and k.Start or bearEntry
							if now2 - start4 > 10 and not ((not opts.ignorefield or getFieldAt(target2)) and not (not opts.ignorefield and getFieldAt(target2) == currentField) or not (not opts.avoid or not isPathClear(target2, opts.avoid))) then
								return "Duped Bear", k
							end
						end
					end
				end

				if not (not autofarm.farmblooms and not autofarm.farmpetals and not opts.petals) then
					for k in pairs(tracked.petals) do
						if not touchedMarks[k] then
							if (not opts.ignorefield or getFieldAt(k.Position)) and (k.Name ~= true or k.ZoneName ~= currentFieldName) then
								if k.Name == true or not (not opts.ignorefield and getFieldAt(k.Position) == currentField) then
									continue
								end
							end

							if not opts.avoid or not isPathClear(k.Position, opts.avoid) then
								petalDistance = distanceTo(k.Position, true)

								if not bestTarget or petalDistance < bestTarget.d then
									bestTarget = { d = petalDistance, v = k }
								end
							end
						end
					end

					if bestTarget then
						return "Petal", bestTarget.v
					end
				end

				if not (not autofarm.farmdupedtokens and not opts.dupedtokensquest) then
					for k, dupedtoken in pairs(tracked.dupedtokens) do
						if type(k) == "number" then
							k = dupedtoken
						end

						target = k.Position - Vector3.new(0, 10, 0)
						now3 = os.clock()
						start5 = k.Name == true and k.Start or dupedtoken.time

						if now3 - start5 > 2 then
							if not opts.dupedtokensquest then
								duped = tokenPriority.duped
								match = string.match
								icon2 = k.Name == true and k.Icon or dupedtoken.decal.Texture
								if not duped[match(icon2, "%d+")] then
									continue
								end
							end

							if not ((not opts.ignorefield or getFieldAt(target)) and not (not opts.ignorefield and getFieldAt(target) == currentField) or not (not opts.avoid or not isPathClear(target, opts.avoid))) then
								dupedDistance = distanceTo(target, true)

								if not bestTarget or dupedDistance < bestTarget.d then
									bestTarget = { d = dupedDistance, v = k }
								end
							end
						end
					end

					if bestTarget then
						return "Duped", bestTarget.v
					end
				end

				if not opts.nowait and autofarm.farmlobs and state.lobFarm and state.lobFarm.pickLob then
					local lobTarget = state.lobFarm.pickLob(opts, "normal")
					if lobTarget then
						return "Lob", lobTarget
					end
				end

				if not (not autofarm.farmpuppyball or not (not buffs.ReindeerFetch or buffs.ReindeerFetch.Text.Text ~= "x10" or buffs.ReindeerFetch.Percent.Size.Y.Scale < 0.5)) then
					for k in pairs(tracked.puppyball) do
						if not touchedMarks[k] and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
							return "Puppy Ball", k
						end
					end
				end

				if not opts.nowait and autofarm.farmcoconuts or not (not cfg.convert.coconut or not (cfg.convert.coconutAt <= localPlayer.CoreStats.Pollen.Value / localPlayer.CoreStats.Capacity.Value * 100)) then
					if not cfg.detected.fastcoconuttween then
						for k, coconut in pairs(tracked.coconuts) do
							coconutWalkTime = distanceTo(k.Position, true) / getHumanoid().WalkSpeed
							start6 = k.Name == true and k.Start or coconut
							coconutArrival = os.time() + coconutWalkTime

							if coconutArrival < start6 + 2.4 then
								coconutScore = start6 + coconutWalkTime + (start6 + 2.4 - coconutArrival)

								if (not bestTarget or coconutScore < bestTarget.score) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
									bestTarget = { v = k, score = coconutScore }
								end
							end
						end
					else
						for k in pairs(tracked.coconuts) do
							start7 = k.Name == true and k.Start or k.Transparency

							if not bestTarget or start7 < bestTarget.t then
								if not opts.ignorefield or getFieldAt(k.Position) then
									if opts.ignorefield then
										continue
									end

									if getFieldAt(k.Position) ~= currentField then
										continue
									end
								end

								if not opts.avoid or not isPathClear(k.Position, opts.avoid) then
									bestTarget = { t = start7, v = k }
								end
							end
						end
					end

					if bestTarget then
						return "Coconut", bestTarget.v
					end
				end

				if not opts.blooms or not (not opts.origin and not opts.range and (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"])) then
					-- Token selection ported from Atlas v1.2 (see tokenSys)
					local pickedToken, pickedFallback = tokenSys.pick(opts, flameOverride)
					if pickedToken then
						return "Token", pickedToken
					end
					if not opts.loot and opts.leavesquest then
						local bestLeaf, bestLeafDist = nil, nil
						for k in pairs(tracked.leaves) do
							if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
								local dL = distanceTo(k.Position, true)
								if not bestLeafDist or dL < bestLeafDist then
									bestLeaf, bestLeafDist = k, dL
								end
							end
						end
						if bestLeaf then
							return "Leaf", bestLeaf
						end
					end
					if pickedFallback and (not fallbackToken or pickedFallback.d < fallbackToken.d) then
						fallbackToken = pickedFallback
					end

					if not opts.loot then
						if autofarm.farmclouds then
							scale = buffs.Cloud and buffs.Cloud.Size.Y.Scale or 0

							if scale < 0.25 then
								for k in pairs(tracked.clouds) do
									if not ((not opts.ignorefield or getFieldAt(k.Plane.Position)) and not (not opts.ignorefield and getFieldAt(k.Plane.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Plane.Position, opts.avoid))) then
										cloudDistance = distanceTo(k.Plane.Position, true)

										if not bestTarget or cloudDistance < bestTarget.d then
											bestTarget = { d = cloudDistance, v = k.Plane }
										end
									end
								end

								if bestTarget then
									return "Cloud", bestTarget.v
								end
							end
						end

						if autofarm.farmfuzzbombs then
							for k in pairs(tracked.fuzzbombs) do
								if not (not k:FindFirstChild("Plane") or not ((not opts.range or (opts.origin - k.Plane.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Plane.Position)) and not (not opts.ignorefield and getFieldAt(k.Plane.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Plane.Position, opts.avoid))))) then
									fuzzDistance = distanceTo(k.Plane.Position, true)

									if not bestTarget or fuzzDistance < bestTarget.d then
										bestTarget = { d = fuzzDistance, v = k.Plane }
									end
								end
							end

							if bestTarget then
								return "Fuzz", bestTarget.v
							end
						end

						if not (not autofarm.farmbubbles and (not autofarm.autopopstar or not buffs["Pop Star Aura"] and not buffs["Tidal Surge"])) then
							for k, bubble in pairs(tracked.bubbles) do
								if type(k) == "number" then
									k = bubble
								end

								if not opts.range or (opts.origin - k.Position).magnitude < opts.range then
									if not opts.ignorefield or getFieldAt(k.Position) then
										if opts.ignorefield then
											continue
										end

										if getFieldAt(k.Position) ~= currentField then
											continue
										end
									end

									if not opts.avoid or not isPathClear(k.Position, opts.avoid) then
										bubbleDistance = distanceTo(k.Position, true)

										if not bestTarget or bubbleDistance < bestTarget.d then
											bestTarget = { d = bubbleDistance, v = k }
										end
									end
								end
							end

							if bestTarget then
								return "Bubble", bestTarget.v
							end
						end

						if autofarm.farmfires then
							scale2 = buffs.Flame and buffs.Flame.Size.Y.Scale or 0

							if scale2 < 0.85 then
								flameClusters = {}
								bestCluster = nil

								for k, flame in pairs(tracked.flames) do
									flameIsObject = type(flame) ~= "number"

									if flameIsObject then
										k = flame
									end

									if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
										joinedCluster = nil

										for k2, cluster in pairs(flameClusters) do
											if (cluster[1].Position - k.Position).magnitude < 15 then
												table.insert(flameClusters[k2], k)
												joinedCluster = true
												break
											end
										end

										if not joinedCluster then
											table.insert(flameClusters, { k })
										end
									else
										tracked.flames[k] = nil
										tracked.flames[k.Position] = nil
									end
								end

								for _, cluster in pairs(flameClusters) do
									if not bestCluster or bestCluster[2] < #cluster then
										bestCluster = { cluster[1], #cluster }
									end
								end

								if bestCluster then
									return "Flame", bestCluster[1]
								end
							elseif not (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) then
								if cfg.autofarm.scorchingscore == 0 then
									flameClusters = {}
									bestCluster = nil

									for k, flame in pairs(tracked.flames) do
										flameIsObject = type(flame) ~= "number"

										if flameIsObject then
											k = flame
										end

										if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
											joinedCluster = nil

											for k2, cluster in pairs(flameClusters) do
												if (cluster[1].Position - k.Position).magnitude < 15 then
													table.insert(flameClusters[k2], k)
													joinedCluster = true
													break
												end
											end

											if not joinedCluster then
												table.insert(flameClusters, { k })
											end
										else
											tracked.flames[k] = nil
											tracked.flames[k.Position] = nil
										end
									end

									for _, cluster in pairs(flameClusters) do
										if not bestCluster or bestCluster[2] < #cluster then
											bestCluster = { cluster[1], #cluster }
										end
									end

									if bestCluster then
										return "Flame", bestCluster[1]
									end
								else
									scorchingStacks = tonumber(string.match(buffs["Scorching Star Aura"].Text, "%d+")) or 0

									if scorchingStacks < cfg.autofarm.scorchingscore then
										flameClusters = {}
										bestCluster = nil

										for k, flame in pairs(tracked.flames) do
											flameIsObject = type(flame) ~= "number"

											if flameIsObject then
												k = flame
											end

											if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
												joinedCluster = nil

												for k2, cluster in pairs(flameClusters) do
													if (cluster[1].Position - k.Position).magnitude < 15 then
														table.insert(flameClusters[k2], k)
														joinedCluster = true
														break
													end
												end

												if not joinedCluster then
													table.insert(flameClusters, { k })
												end
											else
												tracked.flames[k] = nil
												tracked.flames[k.Position] = nil
											end
										end

										for _, cluster in pairs(flameClusters) do
											if not bestCluster or bestCluster[2] < #cluster then
												bestCluster = { cluster[1], #cluster }
											end
										end

										if bestCluster then
											return "Flame", bestCluster[1]
										end
									end
								end
							end
						elseif not (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) then
							if cfg.autofarm.scorchingscore == 0 then
								flameClusters = {}
								bestCluster = nil

								for k, flame in pairs(tracked.flames) do
									flameIsObject = type(flame) ~= "number"

									if flameIsObject then
										k = flame
									end

									if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
										joinedCluster = nil

										for k2, cluster in pairs(flameClusters) do
											if (cluster[1].Position - k.Position).magnitude < 15 then
												table.insert(flameClusters[k2], k)
												joinedCluster = true
												break
											end
										end

										if not joinedCluster then
											table.insert(flameClusters, { k })
										end
									else
										tracked.flames[k] = nil
										tracked.flames[k.Position] = nil
									end
								end

								for _, cluster in pairs(flameClusters) do
									if not bestCluster or bestCluster[2] < #cluster then
										bestCluster = { cluster[1], #cluster }
									end
								end

								if bestCluster then
									return "Flame", bestCluster[1]
								end
							else
								scorchingStacks = tonumber(string.match(buffs["Scorching Star Aura"].Text, "%d+")) or 0

								if scorchingStacks < cfg.autofarm.scorchingscore then
									flameClusters = {}
									bestCluster = nil

									for k, flame in pairs(tracked.flames) do
										flameIsObject = type(flame) ~= "number"

										if flameIsObject then
											k = flame
										end

										if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
											joinedCluster = nil

											for k2, cluster in pairs(flameClusters) do
												if (cluster[1].Position - k.Position).magnitude < 15 then
													table.insert(flameClusters[k2], k)
													joinedCluster = true
													break
												end
											end

											if not joinedCluster then
												table.insert(flameClusters, { k })
											end
										else
											tracked.flames[k] = nil
											tracked.flames[k.Position] = nil
										end
									end

									for _, cluster in pairs(flameClusters) do
										if not bestCluster or bestCluster[2] < #cluster then
											bestCluster = { cluster[1], #cluster }
										end
									end

									if bestCluster then
										return "Flame", bestCluster[1]
									end
								end
							end
						end

						if autofarm.farmtriangulate then
							for k in pairs(tracked.triangulate) do
								if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
									return "Triangulate"
								end
							end
						end
					end

					if fallbackToken then
						return "Token", fallbackToken.v
					end

					if not opts.loot and (autofarm.farmleaves or opts.leavesquest) then
						for k in pairs(tracked.leaves) do
							if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
								leafDistance = distanceTo(k.Position, true)

								if not bestTarget or leafDistance < bestTarget.d then
									bestTarget = { d = leafDistance, v = k }
								end
							end
						end

						if bestTarget then
							return "Leaf", bestTarget.v
						end
					end

					return
				end

				bestBloom = nil

				for k in pairs(tracked.blooms) do
					Stem = k:FindFirstChild("Stem")

					if not (not Stem or (not opts.ignorefield or getFieldAt(Stem.Position)) and not (not opts.ignorefield and getFieldAt(Stem.Position) == currentField) or not (not opts.avoid or not isPathClear(Stem.Position, opts.avoid))) then
						bloomDistance = distanceTo(Stem.Position, true)

						if not bestBloom or bloomDistance < bestBloom.d then
							bestBloom = { d = bloomDistance, v = Stem }
						end
					end
				end

				if not bestBloom then
					-- Token selection ported from Atlas v1.2 (see tokenSys)
					local pickedToken, pickedFallback = tokenSys.pick(opts, flameOverride)
					if pickedToken then
						return "Token", pickedToken
					end
					if not opts.loot and opts.leavesquest then
						local bestLeaf, bestLeafDist = nil, nil
						for k in pairs(tracked.leaves) do
							if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
								local dL = distanceTo(k.Position, true)
								if not bestLeafDist or dL < bestLeafDist then
									bestLeaf, bestLeafDist = k, dL
								end
							end
						end
						if bestLeaf then
							return "Leaf", bestLeaf
						end
					end
					if pickedFallback and (not fallbackToken or pickedFallback.d < fallbackToken.d) then
						fallbackToken = pickedFallback
					end

					if not opts.loot then
						if autofarm.farmclouds then
							scale = buffs.Cloud and buffs.Cloud.Size.Y.Scale or 0

							if scale < 0.25 then
								for k in pairs(tracked.clouds) do
									if not ((not opts.ignorefield or getFieldAt(k.Plane.Position)) and not (not opts.ignorefield and getFieldAt(k.Plane.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Plane.Position, opts.avoid))) then
										cloudDistance = distanceTo(k.Plane.Position, true)

										if not bestTarget or cloudDistance < bestTarget.d then
											bestTarget = { d = cloudDistance, v = k.Plane }
										end
									end
								end

								if bestTarget then
									return "Cloud", bestTarget.v
								end
							end
						end

						if autofarm.farmfuzzbombs then
							for k in pairs(tracked.fuzzbombs) do
								if not (not k:FindFirstChild("Plane") or not ((not opts.range or (opts.origin - k.Plane.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Plane.Position)) and not (not opts.ignorefield and getFieldAt(k.Plane.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Plane.Position, opts.avoid))))) then
									fuzzDistance = distanceTo(k.Plane.Position, true)

									if not bestTarget or fuzzDistance < bestTarget.d then
										bestTarget = { d = fuzzDistance, v = k.Plane }
									end
								end
							end

							if bestTarget then
								return "Fuzz", bestTarget.v
							end
						end

						if not (not autofarm.farmbubbles and (not autofarm.autopopstar or not buffs["Pop Star Aura"] and not buffs["Tidal Surge"])) then
							for k, bubble in pairs(tracked.bubbles) do
								if type(k) == "number" then
									k = bubble
								end

								if not opts.range or (opts.origin - k.Position).magnitude < opts.range then
									if not opts.ignorefield or getFieldAt(k.Position) then
										if opts.ignorefield then
											continue
										end

										if getFieldAt(k.Position) ~= currentField then
											continue
										end
									end

									if not opts.avoid or not isPathClear(k.Position, opts.avoid) then
										bubbleDistance = distanceTo(k.Position, true)

										if not bestTarget or bubbleDistance < bestTarget.d then
											bestTarget = { d = bubbleDistance, v = k }
										end
									end
								end
							end

							if bestTarget then
								return "Bubble", bestTarget.v
							end
						end

						if autofarm.farmfires then
							scale2 = buffs.Flame and buffs.Flame.Size.Y.Scale or 0

							if scale2 < 0.85 then
								flameClusters = {}
								bestCluster = nil

								for k, flame in pairs(tracked.flames) do
									flameIsObject = type(flame) ~= "number"

									if flameIsObject then
										k = flame
									end

									if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
										joinedCluster = nil

										for k2, cluster in pairs(flameClusters) do
											if (cluster[1].Position - k.Position).magnitude < 15 then
												table.insert(flameClusters[k2], k)
												joinedCluster = true
												break
											end
										end

										if not joinedCluster then
											table.insert(flameClusters, { k })
										end
									else
										tracked.flames[k] = nil
										tracked.flames[k.Position] = nil
									end
								end

								for _, cluster in pairs(flameClusters) do
									if not bestCluster or bestCluster[2] < #cluster then
										bestCluster = { cluster[1], #cluster }
									end
								end

								if bestCluster then
									return "Flame", bestCluster[1]
								end
							elseif not (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) then
								if cfg.autofarm.scorchingscore == 0 then
									flameClusters = {}
									bestCluster = nil

									for k, flame in pairs(tracked.flames) do
										flameIsObject = type(flame) ~= "number"

										if flameIsObject then
											k = flame
										end

										if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
											joinedCluster = nil

											for k2, cluster in pairs(flameClusters) do
												if (cluster[1].Position - k.Position).magnitude < 15 then
													table.insert(flameClusters[k2], k)
													joinedCluster = true
													break
												end
											end

											if not joinedCluster then
												table.insert(flameClusters, { k })
											end
										else
											tracked.flames[k] = nil
											tracked.flames[k.Position] = nil
										end
									end

									for _, cluster in pairs(flameClusters) do
										if not bestCluster or bestCluster[2] < #cluster then
											bestCluster = { cluster[1], #cluster }
										end
									end

									if bestCluster then
										return "Flame", bestCluster[1]
									end
								else
									scorchingStacks = tonumber(string.match(buffs["Scorching Star Aura"].Text, "%d+")) or 0

									if scorchingStacks < cfg.autofarm.scorchingscore then
										flameClusters = {}
										bestCluster = nil

										for k, flame in pairs(tracked.flames) do
											flameIsObject = type(flame) ~= "number"

											if flameIsObject then
												k = flame
											end

											if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
												joinedCluster = nil

												for k2, cluster in pairs(flameClusters) do
													if (cluster[1].Position - k.Position).magnitude < 15 then
														table.insert(flameClusters[k2], k)
														joinedCluster = true
														break
													end
												end

												if not joinedCluster then
													table.insert(flameClusters, { k })
												end
											else
												tracked.flames[k] = nil
												tracked.flames[k.Position] = nil
											end
										end

										for _, cluster in pairs(flameClusters) do
											if not bestCluster or bestCluster[2] < #cluster then
												bestCluster = { cluster[1], #cluster }
											end
										end

										if bestCluster then
											return "Flame", bestCluster[1]
										end
									end
								end
							end
						elseif not (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) then
							if cfg.autofarm.scorchingscore == 0 then
								flameClusters = {}
								bestCluster = nil

								for k, flame in pairs(tracked.flames) do
									flameIsObject = type(flame) ~= "number"

									if flameIsObject then
										k = flame
									end

									if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
										joinedCluster = nil

										for k2, cluster in pairs(flameClusters) do
											if (cluster[1].Position - k.Position).magnitude < 15 then
												table.insert(flameClusters[k2], k)
												joinedCluster = true
												break
											end
										end

										if not joinedCluster then
											table.insert(flameClusters, { k })
										end
									else
										tracked.flames[k] = nil
										tracked.flames[k.Position] = nil
									end
								end

								for _, cluster in pairs(flameClusters) do
									if not bestCluster or bestCluster[2] < #cluster then
										bestCluster = { cluster[1], #cluster }
									end
								end

								if bestCluster then
									return "Flame", bestCluster[1]
								end
							else
								scorchingStacks = tonumber(string.match(buffs["Scorching Star Aura"].Text, "%d+")) or 0

								if scorchingStacks < cfg.autofarm.scorchingscore then
									flameClusters = {}
									bestCluster = nil

									for k, flame in pairs(tracked.flames) do
										flameIsObject = type(flame) ~= "number"

										if flameIsObject then
											k = flame
										end

										if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
											joinedCluster = nil

											for k2, cluster in pairs(flameClusters) do
												if (cluster[1].Position - k.Position).magnitude < 15 then
													table.insert(flameClusters[k2], k)
													joinedCluster = true
													break
												end
											end

											if not joinedCluster then
												table.insert(flameClusters, { k })
											end
										else
											tracked.flames[k] = nil
											tracked.flames[k.Position] = nil
										end
									end

									for _, cluster in pairs(flameClusters) do
										if not bestCluster or bestCluster[2] < #cluster then
											bestCluster = { cluster[1], #cluster }
										end
									end

									if bestCluster then
										return "Flame", bestCluster[1]
									end
								end
							end
						end

						if autofarm.farmtriangulate then
							for k in pairs(tracked.triangulate) do
								if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
									return "Triangulate"
								end
							end
						end
					end

					if fallbackToken then
						return "Token", fallbackToken.v
					end

					if not opts.loot and (autofarm.farmleaves or opts.leavesquest) then
						for k in pairs(tracked.leaves) do
							if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
								leafDistance = distanceTo(k.Position, true)

								if not bestTarget or leafDistance < bestTarget.d then
									bestTarget = { d = leafDistance, v = k }
								end
							end
						end

						if bestTarget then
							return "Leaf", bestTarget.v
						end
					end

					return
				end

				opts.origin = bestBloom.v.Position
				opts.range = 25

				-- Token selection ported from Atlas v1.2 (see tokenSys)
				local pickedToken, pickedFallback = tokenSys.pick(opts, flameOverride)
				if pickedToken then
					return "Token", pickedToken
				end
				if pickedFallback and (not fallbackToken or pickedFallback.d < fallbackToken.d) then
					fallbackToken = pickedFallback
				end

				if not opts.loot then
					if autofarm.farmclouds then
						scale = buffs.Cloud and buffs.Cloud.Size.Y.Scale or 0

						if scale < 0.25 then
							for k in pairs(tracked.clouds) do
								if not ((not opts.ignorefield or getFieldAt(k.Plane.Position)) and not (not opts.ignorefield and getFieldAt(k.Plane.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Plane.Position, opts.avoid))) then
									cloudDistance = distanceTo(k.Plane.Position, true)

									if not bestTarget or cloudDistance < bestTarget.d then
										bestTarget = { d = cloudDistance, v = k.Plane }
									end
								end
							end

							if bestTarget then
								return "Cloud", bestTarget.v
							end
						end
					end

					if autofarm.farmfuzzbombs then
						for k in pairs(tracked.fuzzbombs) do
							if not (not k:FindFirstChild("Plane") or not ((not opts.range or (opts.origin - k.Plane.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Plane.Position)) and not (not opts.ignorefield and getFieldAt(k.Plane.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Plane.Position, opts.avoid))))) then
								fuzzDistance = distanceTo(k.Plane.Position, true)

								if not bestTarget or fuzzDistance < bestTarget.d then
									bestTarget = { d = fuzzDistance, v = k.Plane }
								end
							end
						end

						if bestTarget then
							return "Fuzz", bestTarget.v
						end
					end

					if not (not autofarm.farmbubbles and (not autofarm.autopopstar or not buffs["Pop Star Aura"] and not buffs["Tidal Surge"])) then
						for k, bubble in pairs(tracked.bubbles) do
							if type(k) == "number" then
								k = bubble
							end

							if not opts.range or (opts.origin - k.Position).magnitude < opts.range then
								if not opts.ignorefield or getFieldAt(k.Position) then
									if opts.ignorefield then
										continue
									end

									if getFieldAt(k.Position) ~= currentField then
										continue
									end
								end

								if not opts.avoid or not isPathClear(k.Position, opts.avoid) then
									bubbleDistance = distanceTo(k.Position, true)

									if not bestTarget or bubbleDistance < bestTarget.d then
										bestTarget = { d = bubbleDistance, v = k }
									end
								end
							end
						end

						if bestTarget then
							return "Bubble", bestTarget.v
						end
					end

					if autofarm.farmfires then
						scale2 = buffs.Flame and buffs.Flame.Size.Y.Scale or 0

						if scale2 < 0.85 then
							flameClusters = {}
							bestCluster = nil

							for k, flame in pairs(tracked.flames) do
								flameIsObject = type(flame) ~= "number"

								if flameIsObject then
									k = flame
								end

								if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
									joinedCluster = nil

									for k2, cluster in pairs(flameClusters) do
										if (cluster[1].Position - k.Position).magnitude < 15 then
											table.insert(flameClusters[k2], k)
											joinedCluster = true
											break
										end
									end

									if not joinedCluster then
										table.insert(flameClusters, { k })
									end
								else
									tracked.flames[k] = nil
									tracked.flames[k.Position] = nil
								end
							end

							for _, cluster in pairs(flameClusters) do
								if not bestCluster or bestCluster[2] < #cluster then
									bestCluster = { cluster[1], #cluster }
								end
							end

							if bestCluster then
								return "Flame", bestCluster[1]
							end
						elseif not (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) then
							if cfg.autofarm.scorchingscore == 0 then
								flameClusters = {}
								bestCluster = nil

								for k, flame in pairs(tracked.flames) do
									flameIsObject = type(flame) ~= "number"

									if flameIsObject then
										k = flame
									end

									if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
										joinedCluster = nil

										for k2, cluster in pairs(flameClusters) do
											if (cluster[1].Position - k.Position).magnitude < 15 then
												table.insert(flameClusters[k2], k)
												joinedCluster = true
												break
											end
										end

										if not joinedCluster then
											table.insert(flameClusters, { k })
										end
									else
										tracked.flames[k] = nil
										tracked.flames[k.Position] = nil
									end
								end

								for _, cluster in pairs(flameClusters) do
									if not bestCluster or bestCluster[2] < #cluster then
										bestCluster = { cluster[1], #cluster }
									end
								end

								if bestCluster then
									return "Flame", bestCluster[1]
								end
							else
								scorchingStacks = tonumber(string.match(buffs["Scorching Star Aura"].Text, "%d+")) or 0

								if scorchingStacks < cfg.autofarm.scorchingscore then
									flameClusters = {}
									bestCluster = nil

									for k, flame in pairs(tracked.flames) do
										flameIsObject = type(flame) ~= "number"

										if flameIsObject then
											k = flame
										end

										if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
											joinedCluster = nil

											for k2, cluster in pairs(flameClusters) do
												if (cluster[1].Position - k.Position).magnitude < 15 then
													table.insert(flameClusters[k2], k)
													joinedCluster = true
													break
												end
											end

											if not joinedCluster then
												table.insert(flameClusters, { k })
											end
										else
											tracked.flames[k] = nil
											tracked.flames[k.Position] = nil
										end
									end

									for _, cluster in pairs(flameClusters) do
										if not bestCluster or bestCluster[2] < #cluster then
											bestCluster = { cluster[1], #cluster }
										end
									end

									if bestCluster then
										return "Flame", bestCluster[1]
									end
								end
							end
						end
					elseif not (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) then
						if cfg.autofarm.scorchingscore == 0 then
							flameClusters = {}
							bestCluster = nil

							for k, flame in pairs(tracked.flames) do
								flameIsObject = type(flame) ~= "number"

								if flameIsObject then
									k = flame
								end

								if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
									joinedCluster = nil

									for k2, cluster in pairs(flameClusters) do
										if (cluster[1].Position - k.Position).magnitude < 15 then
											table.insert(flameClusters[k2], k)
											joinedCluster = true
											break
										end
									end

									if not joinedCluster then
										table.insert(flameClusters, { k })
									end
								else
									tracked.flames[k] = nil
									tracked.flames[k.Position] = nil
								end
							end

							for _, cluster in pairs(flameClusters) do
								if not bestCluster or bestCluster[2] < #cluster then
									bestCluster = { cluster[1], #cluster }
								end
							end

							if bestCluster then
								return "Flame", bestCluster[1]
							end
						else
							scorchingStacks = tonumber(string.match(buffs["Scorching Star Aura"].Text, "%d+")) or 0

							if scorchingStacks < cfg.autofarm.scorchingscore then
								flameClusters = {}
								bestCluster = nil

								for k, flame in pairs(tracked.flames) do
									flameIsObject = type(flame) ~= "number"

									if flameIsObject then
										k = flame
									end

									if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
										joinedCluster = nil

										for k2, cluster in pairs(flameClusters) do
											if (cluster[1].Position - k.Position).magnitude < 15 then
												table.insert(flameClusters[k2], k)
												joinedCluster = true
												break
											end
										end

										if not joinedCluster then
											table.insert(flameClusters, { k })
										end
									else
										tracked.flames[k] = nil
										tracked.flames[k.Position] = nil
									end
								end

								for _, cluster in pairs(flameClusters) do
									if not bestCluster or bestCluster[2] < #cluster then
										bestCluster = { cluster[1], #cluster }
									end
								end

								if bestCluster then
									return "Flame", bestCluster[1]
								end
							end
						end
					end

					if autofarm.farmtriangulate then
						for k in pairs(tracked.triangulate) do
							if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
								return "Triangulate"
							end
						end
					end
				end

				if fallbackToken then
					return "Token", fallbackToken.v
				end

				if not opts.loot and (autofarm.farmleaves or opts.leavesquest) then
					for k in pairs(tracked.leaves) do
						if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
							leafDistance = distanceTo(k.Position, true)

							if not bestTarget or leafDistance < bestTarget.d then
								bestTarget = { d = leafDistance, v = k }
							end
						end
					end

					if bestTarget then
						return "Leaf", bestTarget.v
					end
				end

				return
			end

			local comboamount = autofarm.comboamount
			local comboamount2 = tracked.comboamount

			if comboamount ~= 0 then
				if comboamount2 then
					local time = comboamount2.time

					if not (os.clock() - time > 30 or comboamount2.amount < comboamount) then
						if not (not standInPrecise and not autofarm.farmprecise and not autofarm.farmprecisemark) then
							precision = buffs.Precision
							preciseMarkActive = autofarm.farmprecisemark and precision and precision.Text.Text == "x10" and precision.Percent.Size.Y.Scale > 0.5
							preciseMarkCount = 0

							if scorchingStarAura then
								for k in pairs(tracked.precisemark) do
									preciseMarkCount += 1
								end

								if preciseMarkCount < 3 then
									scorchingStarAura = false
								end
							end

							if not state.precise then
								for k in pairs(tracked.precise) do
									preciseCount += 1
									name = k.BrickColor.Name

									if not (name == "Flint" or touchedMarks[k]) then
										isPurpleMark = name == "Alder"
										preciseKind = standInPrecise and "Precise Convert" or isPurpleMark and preciseMarkActive and not scorchingStarAura and "Precise Purple" or (not preciseMarkActive or scorchingStarAura) and "Precise"

										if (not preciseKind or preciseKind == "Precise") and not isPurpleMark and not (not preciseMarkActive or scorchingStarAura) then
											if not opts.avoid then
												opts.avoid = {}
											end

											opts.avoid[k] = 7
										end

										if preciseKind then
											if not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
												preciseDistance = distanceTo(k.Position, true)

												if not bestPrecise or preciseDistance < bestPrecise.d then
													bestPrecise = { name = preciseKind, d = preciseDistance, v = k }
												end
											end
										end
									end
								end
							else
								for k, preciseMark in pairs(tracked.precise2) do
									preciseCount += 1

									if not preciseMark.Touched and not touchedMarks[preciseMark] then
										precise2Kind = standInPrecise and "Precise2Convert" or preciseMark.Mark and preciseMarkActive and not scorchingStarAura and "Precise2Purple" or (not preciseMarkActive or scorchingStarAura) and "Precise2"

										if precise2Kind ~= "Precise2Convert" then
											ownGroup = tracked.precisegroup[k]

											for k2, groupValue in pairs(tracked.precisegroup) do
												if ownGroup ~= groupValue then
													if not (not preciseMarkActive or scorchingStarAura) then
														otherMark = tracked.precise2[k2]

														if not (not otherMark or not (not otherMark.Mark and not otherMark.Touched and not touchedMarks[otherMark])) then
															if not opts.avoid then
																opts.avoid = {}
															end

															opts.avoid[otherMark] = 7
														end
													end
												else
													sameGroupMark = tracked.precise2[k2]

													if not (not sameGroupMark or not (not sameGroupMark.Mark and sameGroupMark.Touched)) then
														precise2Kind = "Precise2All"
													end
												end
											end
										end

										if (not precise2Kind or precise2Kind == "Precise2") and not preciseMark.Mark and not (not preciseMarkActive or scorchingStarAura) then
											if not opts.avoid then
												opts.avoid = {}
											end

											opts.avoid[preciseMark] = 7
										end

										if precise2Kind then
											if not ((not opts.ignorefield or getFieldAt(preciseMark.Position)) and not (not opts.ignorefield and getFieldAt(preciseMark.Position) == currentField) or not (not opts.avoid or not isPathClear(preciseMark.Position, opts.avoid))) then
												precise2Distance = distanceTo(preciseMark.Position, true)

												if not bestPrecise or precise2Distance < bestPrecise.d then
													bestPrecise = { name = precise2Kind, d = precise2Distance, v = preciseMark }
												end
											end
										end
									end
								end
							end
						end

						if not opts.nowait and autofarm.farmshowers then
							if not cfg.detected.fastshowertween then
								for k, shower in pairs(tracked.showers) do
									showerWalkTime = distanceTo(k.Position, true) / getHumanoid().WalkSpeed
									start = k.Name == true and k.Start or shower
									showerArrival = os.time() + showerWalkTime

									if showerArrival < start + 1.9 then
										showerScore = start + showerWalkTime + (start + 1.9 - showerArrival)

										if (not bestTarget or showerScore < bestTarget.score) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
											bestTarget = { v = k, score = showerScore }
										end
									end
								end
							else
								for k in pairs(tracked.showers) do
									start2 = k.Name == true and k.Start or k.Transparency

									if (not bestTarget or start2 < bestTarget.t) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
										bestTarget = { t = start2, v = k }
									end
								end
							end

							if bestTarget then
								return "Shower", bestTarget.v
							end
						end

						if not opts.nowait and autofarm.farmlobs and state.lobFarm and state.lobFarm.pickLob then
							local lobTarget = state.lobFarm.pickLob(opts, "priority")
							if lobTarget then
								return "Lob", lobTarget
							end
						end

						if not (not bestPrecise or not (bestPrecise.name == "Precise" or not not (preciseCount > 2))) then
							return bestPrecise.name, bestPrecise.v
						end

						if not (not autofarm.farmdupedtokens and not opts.dupedtokensquest) then
							if not checkSmileyFirst then
								local smiley = tokenSys.pickSmiley(opts)
								if smiley then return "Duped Smiley", smiley end
							end

							if not buffs.Bear then
								for k, bearEntry in pairs(tracked.dupedbear) do
									if type(k) == "number" then
										k = bearEntry
									end

									target2 = k.Position - Vector3.new(0, 10, 0)
									now2 = os.clock()
									start4 = k.Name == true and k.Start or bearEntry
									if now2 - start4 > 10 and not ((not opts.ignorefield or getFieldAt(target2)) and not (not opts.ignorefield and getFieldAt(target2) == currentField) or not (not opts.avoid or not isPathClear(target2, opts.avoid))) then
										return "Duped Bear", k
									end
								end
							end
						end

						if not (not autofarm.farmblooms and not autofarm.farmpetals and not opts.petals) then
							for k in pairs(tracked.petals) do
								if not touchedMarks[k] then
									if (not opts.ignorefield or getFieldAt(k.Position)) and (k.Name ~= true or k.ZoneName ~= currentFieldName) then
										if k.Name == true or not (not opts.ignorefield and getFieldAt(k.Position) == currentField) then
											continue
										end
									end

									if not opts.avoid or not isPathClear(k.Position, opts.avoid) then
										petalDistance = distanceTo(k.Position, true)

										if not bestTarget or petalDistance < bestTarget.d then
											bestTarget = { d = petalDistance, v = k }
										end
									end
								end
							end

							if bestTarget then
								return "Petal", bestTarget.v
							end
						end

						if not (not autofarm.farmdupedtokens and not opts.dupedtokensquest) then
							for k, dupedtoken in pairs(tracked.dupedtokens) do
								if type(k) == "number" then
									k = dupedtoken
								end

								target = k.Position - Vector3.new(0, 10, 0)
								now3 = os.clock()
								start5 = k.Name == true and k.Start or dupedtoken.time

								if now3 - start5 > 2 then
									if not opts.dupedtokensquest then
										duped = tokenPriority.duped
										match = string.match
										icon2 = k.Name == true and k.Icon or dupedtoken.decal.Texture
										if not duped[match(icon2, "%d+")] then
											continue
										end
									end

									if not ((not opts.ignorefield or getFieldAt(target)) and not (not opts.ignorefield and getFieldAt(target) == currentField) or not (not opts.avoid or not isPathClear(target, opts.avoid))) then
										dupedDistance = distanceTo(target, true)

										if not bestTarget or dupedDistance < bestTarget.d then
											bestTarget = { d = dupedDistance, v = k }
										end
									end
								end
							end

							if bestTarget then
								return "Duped", bestTarget.v
							end
						end

						if not opts.nowait and autofarm.farmlobs and state.lobFarm and state.lobFarm.pickLob then
							local lobTarget = state.lobFarm.pickLob(opts, "normal")
							if lobTarget then
								return "Lob", lobTarget
							end
						end

						if not (not autofarm.farmpuppyball or not (not buffs.ReindeerFetch or buffs.ReindeerFetch.Text.Text ~= "x10" or buffs.ReindeerFetch.Percent.Size.Y.Scale < 0.5)) then
							for k in pairs(tracked.puppyball) do
								if not touchedMarks[k] and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
									return "Puppy Ball", k
								end
							end
						end

						if not opts.nowait and autofarm.farmcoconuts or not (not cfg.convert.coconut or not (cfg.convert.coconutAt <= localPlayer.CoreStats.Pollen.Value / localPlayer.CoreStats.Capacity.Value * 100)) then
							if not cfg.detected.fastcoconuttween then
								for k, coconut in pairs(tracked.coconuts) do
									coconutWalkTime = distanceTo(k.Position, true) / getHumanoid().WalkSpeed
									start6 = k.Name == true and k.Start or coconut
									coconutArrival = os.time() + coconutWalkTime

									if coconutArrival < start6 + 2.4 then
										coconutScore = start6 + coconutWalkTime + (start6 + 2.4 - coconutArrival)

										if (not bestTarget or coconutScore < bestTarget.score) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
											bestTarget = { v = k, score = coconutScore }
										end
									end
								end
							else
								for k in pairs(tracked.coconuts) do
									start7 = k.Name == true and k.Start or k.Transparency

									if not bestTarget or start7 < bestTarget.t then
										if not opts.ignorefield or getFieldAt(k.Position) then
											if opts.ignorefield then
												continue
											end

											if getFieldAt(k.Position) ~= currentField then
												continue
											end
										end

										if not opts.avoid or not isPathClear(k.Position, opts.avoid) then
											bestTarget = { t = start7, v = k }
										end
									end
								end
							end

							if bestTarget then
								return "Coconut", bestTarget.v
							end
						end

						if not opts.blooms or not (not opts.origin and not opts.range and (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"])) then
							-- Token selection ported from Atlas v1.2 (see tokenSys)
							local pickedToken, pickedFallback = tokenSys.pick(opts, flameOverride)
							if pickedToken then
								return "Token", pickedToken
							end
							if pickedFallback and (not fallbackToken or pickedFallback.d < fallbackToken.d) then
								fallbackToken = pickedFallback
							end

							if not opts.loot then
								if autofarm.farmclouds then
									scale = buffs.Cloud and buffs.Cloud.Size.Y.Scale or 0

									if scale < 0.25 then
										for k in pairs(tracked.clouds) do
											if not ((not opts.ignorefield or getFieldAt(k.Plane.Position)) and not (not opts.ignorefield and getFieldAt(k.Plane.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Plane.Position, opts.avoid))) then
												cloudDistance = distanceTo(k.Plane.Position, true)

												if not bestTarget or cloudDistance < bestTarget.d then
													bestTarget = { d = cloudDistance, v = k.Plane }
												end
											end
										end

										if bestTarget then
											return "Cloud", bestTarget.v
										end
									end
								end

								if autofarm.farmfuzzbombs then
									for k in pairs(tracked.fuzzbombs) do
										if not (not k:FindFirstChild("Plane") or not ((not opts.range or (opts.origin - k.Plane.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Plane.Position)) and not (not opts.ignorefield and getFieldAt(k.Plane.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Plane.Position, opts.avoid))))) then
											fuzzDistance = distanceTo(k.Plane.Position, true)

											if not bestTarget or fuzzDistance < bestTarget.d then
												bestTarget = { d = fuzzDistance, v = k.Plane }
											end
										end
									end

									if bestTarget then
										return "Fuzz", bestTarget.v
									end
								end

								if not (not autofarm.farmbubbles and (not autofarm.autopopstar or not buffs["Pop Star Aura"] and not buffs["Tidal Surge"])) then
									for k, bubble in pairs(tracked.bubbles) do
										if type(k) == "number" then
											k = bubble
										end

										if not opts.range or (opts.origin - k.Position).magnitude < opts.range then
											if not opts.ignorefield or getFieldAt(k.Position) then
												if opts.ignorefield then
													continue
												end

												if getFieldAt(k.Position) ~= currentField then
													continue
												end
											end

											if not opts.avoid or not isPathClear(k.Position, opts.avoid) then
												bubbleDistance = distanceTo(k.Position, true)

												if not bestTarget or bubbleDistance < bestTarget.d then
													bestTarget = { d = bubbleDistance, v = k }
												end
											end
										end
									end

									if bestTarget then
										return "Bubble", bestTarget.v
									end
								end

								if autofarm.farmfires then
									scale2 = buffs.Flame and buffs.Flame.Size.Y.Scale or 0

									if scale2 < 0.85 then
										flameClusters = {}
										bestCluster = nil

										for k, flame in pairs(tracked.flames) do
											flameIsObject = type(flame) ~= "number"

											if flameIsObject then
												k = flame
											end

											if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
												joinedCluster = nil

												for k2, cluster in pairs(flameClusters) do
													if (cluster[1].Position - k.Position).magnitude < 15 then
														table.insert(flameClusters[k2], k)
														joinedCluster = true
														break
													end
												end

												if not joinedCluster then
													table.insert(flameClusters, { k })
												end
											else
												tracked.flames[k] = nil
												tracked.flames[k.Position] = nil
											end
										end

										for _, cluster in pairs(flameClusters) do
											if not bestCluster or bestCluster[2] < #cluster then
												bestCluster = { cluster[1], #cluster }
											end
										end

										if bestCluster then
											return "Flame", bestCluster[1]
										end
									elseif not (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) then
										if cfg.autofarm.scorchingscore == 0 then
											flameClusters = {}
											bestCluster = nil

											for k, flame in pairs(tracked.flames) do
												flameIsObject = type(flame) ~= "number"

												if flameIsObject then
													k = flame
												end

												if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
													joinedCluster = nil

													for k2, cluster in pairs(flameClusters) do
														if (cluster[1].Position - k.Position).magnitude < 15 then
															table.insert(flameClusters[k2], k)
															joinedCluster = true
															break
														end
													end

													if not joinedCluster then
														table.insert(flameClusters, { k })
													end
												else
													tracked.flames[k] = nil
													tracked.flames[k.Position] = nil
												end
											end

											for _, cluster in pairs(flameClusters) do
												if not bestCluster or bestCluster[2] < #cluster then
													bestCluster = { cluster[1], #cluster }
												end
											end

											if bestCluster then
												return "Flame", bestCluster[1]
											end
										else
											scorchingStacks = tonumber(string.match(buffs["Scorching Star Aura"].Text, "%d+")) or 0

											if scorchingStacks < cfg.autofarm.scorchingscore then
												flameClusters = {}
												bestCluster = nil

												for k, flame in pairs(tracked.flames) do
													flameIsObject = type(flame) ~= "number"

													if flameIsObject then
														k = flame
													end

													if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
														joinedCluster = nil

														for k2, cluster in pairs(flameClusters) do
															if (cluster[1].Position - k.Position).magnitude < 15 then
																table.insert(flameClusters[k2], k)
																joinedCluster = true
																break
															end
														end

														if not joinedCluster then
															table.insert(flameClusters, { k })
														end
													else
														tracked.flames[k] = nil
														tracked.flames[k.Position] = nil
													end
												end

												for _, cluster in pairs(flameClusters) do
													if not bestCluster or bestCluster[2] < #cluster then
														bestCluster = { cluster[1], #cluster }
													end
												end

												if bestCluster then
													return "Flame", bestCluster[1]
												end
											end
										end
									end
								elseif not (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) then
									if cfg.autofarm.scorchingscore == 0 then
										flameClusters = {}
										bestCluster = nil

										for k, flame in pairs(tracked.flames) do
											flameIsObject = type(flame) ~= "number"

											if flameIsObject then
												k = flame
											end

											if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
												joinedCluster = nil

												for k2, cluster in pairs(flameClusters) do
													if (cluster[1].Position - k.Position).magnitude < 15 then
														table.insert(flameClusters[k2], k)
														joinedCluster = true
														break
													end
												end

												if not joinedCluster then
													table.insert(flameClusters, { k })
												end
											else
												tracked.flames[k] = nil
												tracked.flames[k.Position] = nil
											end
										end

										for _, cluster in pairs(flameClusters) do
											if not bestCluster or bestCluster[2] < #cluster then
												bestCluster = { cluster[1], #cluster }
											end
										end

										if bestCluster then
											return "Flame", bestCluster[1]
										end
									else
										scorchingStacks = tonumber(string.match(buffs["Scorching Star Aura"].Text, "%d+")) or 0

										if scorchingStacks < cfg.autofarm.scorchingscore then
											flameClusters = {}
											bestCluster = nil

											for k, flame in pairs(tracked.flames) do
												flameIsObject = type(flame) ~= "number"

												if flameIsObject then
													k = flame
												end

												if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
													joinedCluster = nil

													for k2, cluster in pairs(flameClusters) do
														if (cluster[1].Position - k.Position).magnitude < 15 then
															table.insert(flameClusters[k2], k)
															joinedCluster = true
															break
														end
													end

													if not joinedCluster then
														table.insert(flameClusters, { k })
													end
												else
													tracked.flames[k] = nil
													tracked.flames[k.Position] = nil
												end
											end

											for _, cluster in pairs(flameClusters) do
												if not bestCluster or bestCluster[2] < #cluster then
													bestCluster = { cluster[1], #cluster }
												end
											end

											if bestCluster then
												return "Flame", bestCluster[1]
											end
										end
									end
								end

								if autofarm.farmtriangulate then
									for k in pairs(tracked.triangulate) do
										if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
											return "Triangulate"
										end
									end
								end
							end

							if fallbackToken then
								return "Token", fallbackToken.v
							end

							if not opts.loot and (autofarm.farmleaves or opts.leavesquest) then
								for k in pairs(tracked.leaves) do
									if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
										leafDistance = distanceTo(k.Position, true)

										if not bestTarget or leafDistance < bestTarget.d then
											bestTarget = { d = leafDistance, v = k }
										end
									end
								end

								if bestTarget then
									return "Leaf", bestTarget.v
								end
							end

							return
						end

						bestBloom = nil

						for k in pairs(tracked.blooms) do
							Stem = k:FindFirstChild("Stem")

							if not (not Stem or (not opts.ignorefield or getFieldAt(Stem.Position)) and not (not opts.ignorefield and getFieldAt(Stem.Position) == currentField) or not (not opts.avoid or not isPathClear(Stem.Position, opts.avoid))) then
								bloomDistance = distanceTo(Stem.Position, true)

								if not bestBloom or bloomDistance < bestBloom.d then
									bestBloom = { d = bloomDistance, v = Stem }
								end
							end
						end

						if not bestBloom then
							-- Token selection ported from Atlas v1.2 (see tokenSys)
							local pickedToken, pickedFallback = tokenSys.pick(opts, flameOverride)
							if pickedToken then
								return "Token", pickedToken
							end
							if pickedFallback and (not fallbackToken or pickedFallback.d < fallbackToken.d) then
								fallbackToken = pickedFallback
							end

							if not opts.loot then
								if autofarm.farmclouds then
									scale = buffs.Cloud and buffs.Cloud.Size.Y.Scale or 0

									if scale < 0.25 then
										for k in pairs(tracked.clouds) do
											if not ((not opts.ignorefield or getFieldAt(k.Plane.Position)) and not (not opts.ignorefield and getFieldAt(k.Plane.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Plane.Position, opts.avoid))) then
												cloudDistance = distanceTo(k.Plane.Position, true)

												if not bestTarget or cloudDistance < bestTarget.d then
													bestTarget = { d = cloudDistance, v = k.Plane }
												end
											end
										end

										if bestTarget then
											return "Cloud", bestTarget.v
										end
									end
								end

								if autofarm.farmfuzzbombs then
									for k in pairs(tracked.fuzzbombs) do
										if not (not k:FindFirstChild("Plane") or not ((not opts.range or (opts.origin - k.Plane.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Plane.Position)) and not (not opts.ignorefield and getFieldAt(k.Plane.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Plane.Position, opts.avoid))))) then
											fuzzDistance = distanceTo(k.Plane.Position, true)

											if not bestTarget or fuzzDistance < bestTarget.d then
												bestTarget = { d = fuzzDistance, v = k.Plane }
											end
										end
									end

									if bestTarget then
										return "Fuzz", bestTarget.v
									end
								end

								if not (not autofarm.farmbubbles and (not autofarm.autopopstar or not buffs["Pop Star Aura"] and not buffs["Tidal Surge"])) then
									for k, bubble in pairs(tracked.bubbles) do
										if type(k) == "number" then
											k = bubble
										end

										if not opts.range or (opts.origin - k.Position).magnitude < opts.range then
											if not opts.ignorefield or getFieldAt(k.Position) then
												if opts.ignorefield then
													continue
												end

												if getFieldAt(k.Position) ~= currentField then
													continue
												end
											end

											if not opts.avoid or not isPathClear(k.Position, opts.avoid) then
												bubbleDistance = distanceTo(k.Position, true)

												if not bestTarget or bubbleDistance < bestTarget.d then
													bestTarget = { d = bubbleDistance, v = k }
												end
											end
										end
									end

									if bestTarget then
										return "Bubble", bestTarget.v
									end
								end

								if autofarm.farmfires then
									scale2 = buffs.Flame and buffs.Flame.Size.Y.Scale or 0

									if scale2 < 0.85 then
										flameClusters = {}
										bestCluster = nil

										for k, flame in pairs(tracked.flames) do
											flameIsObject = type(flame) ~= "number"

											if flameIsObject then
												k = flame
											end

											if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
												joinedCluster = nil

												for k2, cluster in pairs(flameClusters) do
													if (cluster[1].Position - k.Position).magnitude < 15 then
														table.insert(flameClusters[k2], k)
														joinedCluster = true
														break
													end
												end

												if not joinedCluster then
													table.insert(flameClusters, { k })
												end
											else
												tracked.flames[k] = nil
												tracked.flames[k.Position] = nil
											end
										end

										for _, cluster in pairs(flameClusters) do
											if not bestCluster or bestCluster[2] < #cluster then
												bestCluster = { cluster[1], #cluster }
											end
										end

										if bestCluster then
											return "Flame", bestCluster[1]
										end
									elseif not (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) then
										if cfg.autofarm.scorchingscore == 0 then
											flameClusters = {}
											bestCluster = nil

											for k, flame in pairs(tracked.flames) do
												flameIsObject = type(flame) ~= "number"

												if flameIsObject then
													k = flame
												end

												if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
													joinedCluster = nil

													for k2, cluster in pairs(flameClusters) do
														if (cluster[1].Position - k.Position).magnitude < 15 then
															table.insert(flameClusters[k2], k)
															joinedCluster = true
															break
														end
													end

													if not joinedCluster then
														table.insert(flameClusters, { k })
													end
												else
													tracked.flames[k] = nil
													tracked.flames[k.Position] = nil
												end
											end

											for _, cluster in pairs(flameClusters) do
												if not bestCluster or bestCluster[2] < #cluster then
													bestCluster = { cluster[1], #cluster }
												end
											end

											if bestCluster then
												return "Flame", bestCluster[1]
											end
										else
											scorchingStacks = tonumber(string.match(buffs["Scorching Star Aura"].Text, "%d+")) or 0

											if scorchingStacks < cfg.autofarm.scorchingscore then
												flameClusters = {}
												bestCluster = nil

												for k, flame in pairs(tracked.flames) do
													flameIsObject = type(flame) ~= "number"

													if flameIsObject then
														k = flame
													end

													if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
														joinedCluster = nil

														for k2, cluster in pairs(flameClusters) do
															if (cluster[1].Position - k.Position).magnitude < 15 then
																table.insert(flameClusters[k2], k)
																joinedCluster = true
																break
															end
														end

														if not joinedCluster then
															table.insert(flameClusters, { k })
														end
													else
														tracked.flames[k] = nil
														tracked.flames[k.Position] = nil
													end
												end

												for _, cluster in pairs(flameClusters) do
													if not bestCluster or bestCluster[2] < #cluster then
														bestCluster = { cluster[1], #cluster }
													end
												end

												if bestCluster then
													return "Flame", bestCluster[1]
												end
											end
										end
									end
								elseif not (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) then
									if cfg.autofarm.scorchingscore == 0 then
										flameClusters = {}
										bestCluster = nil

										for k, flame in pairs(tracked.flames) do
											flameIsObject = type(flame) ~= "number"

											if flameIsObject then
												k = flame
											end

											if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
												joinedCluster = nil

												for k2, cluster in pairs(flameClusters) do
													if (cluster[1].Position - k.Position).magnitude < 15 then
														table.insert(flameClusters[k2], k)
														joinedCluster = true
														break
													end
												end

												if not joinedCluster then
													table.insert(flameClusters, { k })
												end
											else
												tracked.flames[k] = nil
												tracked.flames[k.Position] = nil
											end
										end

										for _, cluster in pairs(flameClusters) do
											if not bestCluster or bestCluster[2] < #cluster then
												bestCluster = { cluster[1], #cluster }
											end
										end

										if bestCluster then
											return "Flame", bestCluster[1]
										end
									else
										scorchingStacks = tonumber(string.match(buffs["Scorching Star Aura"].Text, "%d+")) or 0

										if scorchingStacks < cfg.autofarm.scorchingscore then
											flameClusters = {}
											bestCluster = nil

											for k, flame in pairs(tracked.flames) do
												flameIsObject = type(flame) ~= "number"

												if flameIsObject then
													k = flame
												end

												if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
													joinedCluster = nil

													for k2, cluster in pairs(flameClusters) do
														if (cluster[1].Position - k.Position).magnitude < 15 then
															table.insert(flameClusters[k2], k)
															joinedCluster = true
															break
														end
													end

													if not joinedCluster then
														table.insert(flameClusters, { k })
													end
												else
													tracked.flames[k] = nil
													tracked.flames[k.Position] = nil
												end
											end

											for _, cluster in pairs(flameClusters) do
												if not bestCluster or bestCluster[2] < #cluster then
													bestCluster = { cluster[1], #cluster }
												end
											end

											if bestCluster then
												return "Flame", bestCluster[1]
											end
										end
									end
								end

								if autofarm.farmtriangulate then
									for k in pairs(tracked.triangulate) do
										if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
											return "Triangulate"
										end
									end
								end
							end

							if fallbackToken then
								return "Token", fallbackToken.v
							end

							if not opts.loot and (autofarm.farmleaves or opts.leavesquest) then
								for k in pairs(tracked.leaves) do
									if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
										leafDistance = distanceTo(k.Position, true)

										if not bestTarget or leafDistance < bestTarget.d then
											bestTarget = { d = leafDistance, v = k }
										end
									end
								end

								if bestTarget then
									return "Leaf", bestTarget.v
								end
							end

							return
						end

						opts.origin = bestBloom.v.Position
						opts.range = 25

						-- Token selection ported from Atlas v1.2 (see tokenSys)
						local pickedToken, pickedFallback = tokenSys.pick(opts, flameOverride)
						if pickedToken then
							return "Token", pickedToken
						end
						if pickedFallback and (not fallbackToken or pickedFallback.d < fallbackToken.d) then
							fallbackToken = pickedFallback
						end

						if not opts.loot then
							if autofarm.farmclouds then
								scale = buffs.Cloud and buffs.Cloud.Size.Y.Scale or 0

								if scale < 0.25 then
									for k in pairs(tracked.clouds) do
										if not ((not opts.ignorefield or getFieldAt(k.Plane.Position)) and not (not opts.ignorefield and getFieldAt(k.Plane.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Plane.Position, opts.avoid))) then
											cloudDistance = distanceTo(k.Plane.Position, true)

											if not bestTarget or cloudDistance < bestTarget.d then
												bestTarget = { d = cloudDistance, v = k.Plane }
											end
										end
									end

									if bestTarget then
										return "Cloud", bestTarget.v
									end
								end
							end

							if autofarm.farmfuzzbombs then
								for k in pairs(tracked.fuzzbombs) do
									if not (not k:FindFirstChild("Plane") or not ((not opts.range or (opts.origin - k.Plane.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Plane.Position)) and not (not opts.ignorefield and getFieldAt(k.Plane.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Plane.Position, opts.avoid))))) then
										fuzzDistance = distanceTo(k.Plane.Position, true)

										if not bestTarget or fuzzDistance < bestTarget.d then
											bestTarget = { d = fuzzDistance, v = k.Plane }
										end
									end
								end

								if bestTarget then
									return "Fuzz", bestTarget.v
								end
							end

							if not (not autofarm.farmbubbles and (not autofarm.autopopstar or not buffs["Pop Star Aura"] and not buffs["Tidal Surge"])) then
								for k, bubble in pairs(tracked.bubbles) do
									if type(k) == "number" then
										k = bubble
									end

									if not opts.range or (opts.origin - k.Position).magnitude < opts.range then
										if not opts.ignorefield or getFieldAt(k.Position) then
											if opts.ignorefield then
												continue
											end

											if getFieldAt(k.Position) ~= currentField then
												continue
											end
										end

										if not opts.avoid or not isPathClear(k.Position, opts.avoid) then
											bubbleDistance = distanceTo(k.Position, true)

											if not bestTarget or bubbleDistance < bestTarget.d then
												bestTarget = { d = bubbleDistance, v = k }
											end
										end
									end
								end

								if bestTarget then
									return "Bubble", bestTarget.v
								end
							end

							if autofarm.farmfires then
								scale2 = buffs.Flame and buffs.Flame.Size.Y.Scale or 0

								if scale2 < 0.85 then
									flameClusters = {}
									bestCluster = nil

									for k, flame in pairs(tracked.flames) do
										flameIsObject = type(flame) ~= "number"

										if flameIsObject then
											k = flame
										end

										if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
											joinedCluster = nil

											for k2, cluster in pairs(flameClusters) do
												if (cluster[1].Position - k.Position).magnitude < 15 then
													table.insert(flameClusters[k2], k)
													joinedCluster = true
													break
												end
											end

											if not joinedCluster then
												table.insert(flameClusters, { k })
											end
										else
											tracked.flames[k] = nil
											tracked.flames[k.Position] = nil
										end
									end

									for _, cluster in pairs(flameClusters) do
										if not bestCluster or bestCluster[2] < #cluster then
											bestCluster = { cluster[1], #cluster }
										end
									end

									if bestCluster then
										return "Flame", bestCluster[1]
									end
								elseif not (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) then
									if cfg.autofarm.scorchingscore == 0 then
										flameClusters = {}
										bestCluster = nil

										for k, flame in pairs(tracked.flames) do
											flameIsObject = type(flame) ~= "number"

											if flameIsObject then
												k = flame
											end

											if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
												joinedCluster = nil

												for k2, cluster in pairs(flameClusters) do
													if (cluster[1].Position - k.Position).magnitude < 15 then
														table.insert(flameClusters[k2], k)
														joinedCluster = true
														break
													end
												end

												if not joinedCluster then
													table.insert(flameClusters, { k })
												end
											else
												tracked.flames[k] = nil
												tracked.flames[k.Position] = nil
											end
										end

										for _, cluster in pairs(flameClusters) do
											if not bestCluster or bestCluster[2] < #cluster then
												bestCluster = { cluster[1], #cluster }
											end
										end

										if bestCluster then
											return "Flame", bestCluster[1]
										end
									else
										scorchingStacks = tonumber(string.match(buffs["Scorching Star Aura"].Text, "%d+")) or 0

										if scorchingStacks < cfg.autofarm.scorchingscore then
											flameClusters = {}
											bestCluster = nil

											for k, flame in pairs(tracked.flames) do
												flameIsObject = type(flame) ~= "number"

												if flameIsObject then
													k = flame
												end

												if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
													joinedCluster = nil

													for k2, cluster in pairs(flameClusters) do
														if (cluster[1].Position - k.Position).magnitude < 15 then
															table.insert(flameClusters[k2], k)
															joinedCluster = true
															break
														end
													end

													if not joinedCluster then
														table.insert(flameClusters, { k })
													end
												else
													tracked.flames[k] = nil
													tracked.flames[k.Position] = nil
												end
											end

											for _, cluster in pairs(flameClusters) do
												if not bestCluster or bestCluster[2] < #cluster then
													bestCluster = { cluster[1], #cluster }
												end
											end

											if bestCluster then
												return "Flame", bestCluster[1]
											end
										end
									end
								end
							elseif not (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) then
								if cfg.autofarm.scorchingscore == 0 then
									flameClusters = {}
									bestCluster = nil

									for k, flame in pairs(tracked.flames) do
										flameIsObject = type(flame) ~= "number"

										if flameIsObject then
											k = flame
										end

										if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
											joinedCluster = nil

											for k2, cluster in pairs(flameClusters) do
												if (cluster[1].Position - k.Position).magnitude < 15 then
													table.insert(flameClusters[k2], k)
													joinedCluster = true
													break
												end
											end

											if not joinedCluster then
												table.insert(flameClusters, { k })
											end
										else
											tracked.flames[k] = nil
											tracked.flames[k.Position] = nil
										end
									end

									for _, cluster in pairs(flameClusters) do
										if not bestCluster or bestCluster[2] < #cluster then
											bestCluster = { cluster[1], #cluster }
										end
									end

									if bestCluster then
										return "Flame", bestCluster[1]
									end
								else
									scorchingStacks = tonumber(string.match(buffs["Scorching Star Aura"].Text, "%d+")) or 0

									if scorchingStacks < cfg.autofarm.scorchingscore then
										flameClusters = {}
										bestCluster = nil

										for k, flame in pairs(tracked.flames) do
											flameIsObject = type(flame) ~= "number"

											if flameIsObject then
												k = flame
											end

											if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
												joinedCluster = nil

												for k2, cluster in pairs(flameClusters) do
													if (cluster[1].Position - k.Position).magnitude < 15 then
														table.insert(flameClusters[k2], k)
														joinedCluster = true
														break
													end
												end

												if not joinedCluster then
													table.insert(flameClusters, { k })
												end
											else
												tracked.flames[k] = nil
												tracked.flames[k.Position] = nil
											end
										end

										for _, cluster in pairs(flameClusters) do
											if not bestCluster or bestCluster[2] < #cluster then
												bestCluster = { cluster[1], #cluster }
											end
										end

										if bestCluster then
											return "Flame", bestCluster[1]
										end
									end
								end
							end

							if autofarm.farmtriangulate then
								for k in pairs(tracked.triangulate) do
									if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
										return "Triangulate"
									end
								end
							end
						end

						if fallbackToken then
							return "Token", fallbackToken.v
						end

						if not opts.loot and (autofarm.farmleaves or opts.leavesquest) then
							for k in pairs(tracked.leaves) do
								if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
									leafDistance = distanceTo(k.Position, true)

									if not bestTarget or leafDistance < bestTarget.d then
										bestTarget = { d = leafDistance, v = k }
									end
								end
							end

							if bestTarget then
								return "Leaf", bestTarget.v
							end
						end

						return
					end
				end
			end

			for k in pairs(tracked.combococonuts) do
				if not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
					local distance = distanceTo(k.Position, true)

					if not bestTarget or distance < bestTarget.d then
						bestTarget = { d = distance, v = k }
					end
				end
			end

			if bestTarget then
				local comboCoconut = bestTarget.v

				if comboamount ~= 0 then
					tracked.comboamount = {
						time = os.clock(),
						amount = comboCoconut.Name == true and comboCoconut.Points or tonumber(string.match(comboCoconut.GuiAttach.Gui.TextLabel.Text, "%d+")) or 1,
					}
				end

				return "Combo Coconut", comboCoconut
			end

			if not (not standInPrecise and not autofarm.farmprecise and not autofarm.farmprecisemark) then
				precision = buffs.Precision
				preciseMarkActive = autofarm.farmprecisemark and precision and precision.Text.Text == "x10" and precision.Percent.Size.Y.Scale > 0.5
				preciseMarkCount = 0

				if scorchingStarAura then
					for k in pairs(tracked.precisemark) do
						preciseMarkCount += 1
					end

					if preciseMarkCount < 3 then
						scorchingStarAura = false
					end
				end

				if not state.precise then
					for k in pairs(tracked.precise) do
						preciseCount += 1
						name = k.BrickColor.Name

						if not (name == "Flint" or touchedMarks[k]) then
							isPurpleMark = name == "Alder"
							preciseKind = standInPrecise and "Precise Convert" or isPurpleMark and preciseMarkActive and not scorchingStarAura and "Precise Purple" or (not preciseMarkActive or scorchingStarAura) and "Precise"

							if (not preciseKind or preciseKind == "Precise") and not isPurpleMark and not (not preciseMarkActive or scorchingStarAura) then
								if not opts.avoid then
									opts.avoid = {}
								end

								opts.avoid[k] = 7
							end

							if preciseKind then
								if not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
									preciseDistance = distanceTo(k.Position, true)

									if not bestPrecise or preciseDistance < bestPrecise.d then
										bestPrecise = { name = preciseKind, d = preciseDistance, v = k }
									end
								end
							end
						end
					end
				else
					for k, preciseMark in pairs(tracked.precise2) do
						preciseCount += 1

						if not preciseMark.Touched and not touchedMarks[preciseMark] then
							precise2Kind = standInPrecise and "Precise2Convert" or preciseMark.Mark and preciseMarkActive and not scorchingStarAura and "Precise2Purple" or (not preciseMarkActive or scorchingStarAura) and "Precise2"

							if precise2Kind ~= "Precise2Convert" then
								ownGroup = tracked.precisegroup[k]

								for k2, groupValue in pairs(tracked.precisegroup) do
									if ownGroup ~= groupValue then
										if not (not preciseMarkActive or scorchingStarAura) then
											otherMark = tracked.precise2[k2]

											if not (not otherMark or not (not otherMark.Mark and not otherMark.Touched and not touchedMarks[otherMark])) then
												if not opts.avoid then
													opts.avoid = {}
												end

												opts.avoid[otherMark] = 7
											end
										end
									else
										sameGroupMark = tracked.precise2[k2]

										if not (not sameGroupMark or not (not sameGroupMark.Mark and sameGroupMark.Touched)) then
											precise2Kind = "Precise2All"
										end
									end
								end
							end

							if (not precise2Kind or precise2Kind == "Precise2") and not preciseMark.Mark and not (not preciseMarkActive or scorchingStarAura) then
								if not opts.avoid then
									opts.avoid = {}
								end

								opts.avoid[preciseMark] = 7
							end

							if precise2Kind then
								if not ((not opts.ignorefield or getFieldAt(preciseMark.Position)) and not (not opts.ignorefield and getFieldAt(preciseMark.Position) == currentField) or not (not opts.avoid or not isPathClear(preciseMark.Position, opts.avoid))) then
									precise2Distance = distanceTo(preciseMark.Position, true)

									if not bestPrecise or precise2Distance < bestPrecise.d then
										bestPrecise = { name = precise2Kind, d = precise2Distance, v = preciseMark }
									end
								end
							end
						end
					end
				end
			end

			if not opts.nowait and autofarm.farmshowers then
				if not cfg.detected.fastshowertween then
					for k, shower in pairs(tracked.showers) do
						showerWalkTime = distanceTo(k.Position, true) / getHumanoid().WalkSpeed
						start = k.Name == true and k.Start or shower
						showerArrival = os.time() + showerWalkTime

						if showerArrival < start + 1.9 then
							showerScore = start + showerWalkTime + (start + 1.9 - showerArrival)

							if (not bestTarget or showerScore < bestTarget.score) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
								bestTarget = { v = k, score = showerScore }
							end
						end
					end
				else
					for k in pairs(tracked.showers) do
						start2 = k.Name == true and k.Start or k.Transparency

						if (not bestTarget or start2 < bestTarget.t) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
							bestTarget = { t = start2, v = k }
						end
					end
				end

				if bestTarget then
					return "Shower", bestTarget.v
				end
			end

			if not opts.nowait and autofarm.farmlobs and state.lobFarm and state.lobFarm.pickLob then
				local lobTarget = state.lobFarm.pickLob(opts, "priority")
				if lobTarget then
					return "Lob", lobTarget
				end
			end

			if not (not bestPrecise or not (bestPrecise.name == "Precise" or not not (preciseCount > 2))) then
				return bestPrecise.name, bestPrecise.v
			end

			if not (not autofarm.farmdupedtokens and not opts.dupedtokensquest) then
				if not checkSmileyFirst then
					local smiley = tokenSys.pickSmiley(opts)
					if smiley then return "Duped Smiley", smiley end
				end

				if not buffs.Bear then
					for k, bearEntry in pairs(tracked.dupedbear) do
						if type(k) == "number" then
							k = bearEntry
						end

						target2 = k.Position - Vector3.new(0, 10, 0)
						if os.clock() - (k.Name == true and k.Start or bearEntry) > 10 and not ((not opts.ignorefield or getFieldAt(target2)) and not (not opts.ignorefield and getFieldAt(target2) == currentField) or not (not opts.avoid or not isPathClear(target2, opts.avoid))) then
							return "Duped Bear", k
						end
					end
				end
			end

			if not (not autofarm.farmblooms and not autofarm.farmpetals and not opts.petals) then
				for k in pairs(tracked.petals) do
					if not touchedMarks[k] then
						if (not opts.ignorefield or getFieldAt(k.Position)) and (k.Name ~= true or k.ZoneName ~= currentFieldName) then
							if k.Name == true or not (not opts.ignorefield and getFieldAt(k.Position) == currentField) then
								continue
							end
						end

						if not opts.avoid or not isPathClear(k.Position, opts.avoid) then
							petalDistance = distanceTo(k.Position, true)

							if not bestTarget or petalDistance < bestTarget.d then
								bestTarget = { d = petalDistance, v = k }
							end
						end
					end
				end

				if bestTarget then
					return "Petal", bestTarget.v
				end
			end

			if not (not autofarm.farmdupedtokens and not opts.dupedtokensquest) then
				for k, dupedtoken in pairs(tracked.dupedtokens) do
					if type(k) == "number" then
						k = dupedtoken
					end

					target = k.Position - Vector3.new(0, 10, 0)

					if os.clock() - (k.Name == true and k.Start or dupedtoken.time) > 2 then
						if not opts.dupedtokensquest then
							if not tokenPriority.duped[string.match(k.Name == true and k.Icon or dupedtoken.decal.Texture, "%d+")] then
								continue
							end
						end

						if not ((not opts.ignorefield or getFieldAt(target)) and not (not opts.ignorefield and getFieldAt(target) == currentField) or not (not opts.avoid or not isPathClear(target, opts.avoid))) then
							dupedDistance = distanceTo(target, true)

							if not bestTarget or dupedDistance < bestTarget.d then
								bestTarget = { d = dupedDistance, v = k }
							end
						end
					end
				end

				if bestTarget then
					return "Duped", bestTarget.v
				end
			end

			if not opts.nowait and autofarm.farmlobs and state.lobFarm and state.lobFarm.pickLob then
				local lobTarget = state.lobFarm.pickLob(opts, "normal")
				if lobTarget then
					return "Lob", lobTarget
				end
			end

			if not (not autofarm.farmpuppyball or not (not buffs.ReindeerFetch or buffs.ReindeerFetch.Text.Text ~= "x10" or buffs.ReindeerFetch.Percent.Size.Y.Scale < 0.5)) then
				for k in pairs(tracked.puppyball) do
					if not touchedMarks[k] and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
						return "Puppy Ball", k
					end
				end
			end

			if not opts.nowait and autofarm.farmcoconuts or not (not cfg.convert.coconut or not (cfg.convert.coconutAt <= localPlayer.CoreStats.Pollen.Value / localPlayer.CoreStats.Capacity.Value * 100)) then
				if not cfg.detected.fastcoconuttween then
					for k, coconut in pairs(tracked.coconuts) do
						coconutWalkTime = distanceTo(k.Position, true) / getHumanoid().WalkSpeed
						start6 = k.Name == true and k.Start or coconut
						coconutArrival = os.time() + coconutWalkTime

						if coconutArrival < start6 + 2.4 then
							coconutScore = start6 + coconutWalkTime + (start6 + 2.4 - coconutArrival)

							if (not bestTarget or coconutScore < bestTarget.score) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
								bestTarget = { v = k, score = coconutScore }
							end
						end
					end
				else
					for k in pairs(tracked.coconuts) do
						start7 = k.Name == true and k.Start or k.Transparency

						if not bestTarget or start7 < bestTarget.t then
							if not opts.ignorefield or getFieldAt(k.Position) then
								if opts.ignorefield then
									continue
								end

								if getFieldAt(k.Position) ~= currentField then
									continue
								end
							end

							if not opts.avoid or not isPathClear(k.Position, opts.avoid) then
								bestTarget = { t = start7, v = k }
							end
						end
					end
				end

				if bestTarget then
					return "Coconut", bestTarget.v
				end
			end

			if not opts.blooms or not (not opts.origin and not opts.range and (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"])) then
				-- Token selection ported from Atlas v1.2 (see tokenSys)
				local pickedToken, pickedFallback = tokenSys.pick(opts, flameOverride)
				if pickedToken then
					return "Token", pickedToken
				end
				if pickedFallback and (not fallbackToken or pickedFallback.d < fallbackToken.d) then
					fallbackToken = pickedFallback
				end

				if not opts.loot then
					if autofarm.farmclouds then
						scale = buffs.Cloud and buffs.Cloud.Size.Y.Scale or 0

						if scale < 0.25 then
							for k in pairs(tracked.clouds) do
								if not ((not opts.ignorefield or getFieldAt(k.Plane.Position)) and not (not opts.ignorefield and getFieldAt(k.Plane.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Plane.Position, opts.avoid))) then
									cloudDistance = distanceTo(k.Plane.Position, true)

									if not bestTarget or cloudDistance < bestTarget.d then
										bestTarget = { d = cloudDistance, v = k.Plane }
									end
								end
							end

							if bestTarget then
								return "Cloud", bestTarget.v
							end
						end
					end

					if autofarm.farmfuzzbombs then
						for k in pairs(tracked.fuzzbombs) do
							if not (not k:FindFirstChild("Plane") or not ((not opts.range or (opts.origin - k.Plane.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Plane.Position)) and not (not opts.ignorefield and getFieldAt(k.Plane.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Plane.Position, opts.avoid))))) then
								fuzzDistance = distanceTo(k.Plane.Position, true)

								if not bestTarget or fuzzDistance < bestTarget.d then
									bestTarget = { d = fuzzDistance, v = k.Plane }
								end
							end
						end

						if bestTarget then
							return "Fuzz", bestTarget.v
						end
					end

					if not (not autofarm.farmbubbles and (not autofarm.autopopstar or not buffs["Pop Star Aura"] and not buffs["Tidal Surge"])) then
						for k, bubble in pairs(tracked.bubbles) do
							if type(k) == "number" then
								k = bubble
							end

							if not opts.range or (opts.origin - k.Position).magnitude < opts.range then
								if not opts.ignorefield or getFieldAt(k.Position) then
									if opts.ignorefield then
										continue
									end

									if getFieldAt(k.Position) ~= currentField then
										continue
									end
								end

								if not opts.avoid or not isPathClear(k.Position, opts.avoid) then
									bubbleDistance = distanceTo(k.Position, true)

									if not bestTarget or bubbleDistance < bestTarget.d then
										bestTarget = { d = bubbleDistance, v = k }
									end
								end
							end
						end

						if bestTarget then
							return "Bubble", bestTarget.v
						end
					end

					if autofarm.farmfires then
						scale2 = buffs.Flame and buffs.Flame.Size.Y.Scale or 0

						if scale2 < 0.85 then
							flameClusters = {}
							bestCluster = nil

							for k, flame in pairs(tracked.flames) do
								flameIsObject = type(flame) ~= "number"

								if flameIsObject then
									k = flame
								end

								if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
									joinedCluster = nil

									for k2, cluster in pairs(flameClusters) do
										if (cluster[1].Position - k.Position).magnitude < 15 then
											table.insert(flameClusters[k2], k)
											joinedCluster = true
											break
										end
									end

									if not joinedCluster then
										table.insert(flameClusters, { k })
									end
								else
									tracked.flames[k] = nil
									tracked.flames[k.Position] = nil
								end
							end

							for _, cluster in pairs(flameClusters) do
								if not bestCluster or bestCluster[2] < #cluster then
									bestCluster = { cluster[1], #cluster }
								end
							end

							if bestCluster then
								return "Flame", bestCluster[1]
							end
						elseif not (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) then
							if cfg.autofarm.scorchingscore == 0 then
								flameClusters = {}
								bestCluster = nil

								for k, flame in pairs(tracked.flames) do
									flameIsObject = type(flame) ~= "number"

									if flameIsObject then
										k = flame
									end

									if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
										joinedCluster = nil

										for k2, cluster in pairs(flameClusters) do
											if (cluster[1].Position - k.Position).magnitude < 15 then
												table.insert(flameClusters[k2], k)
												joinedCluster = true
												break
											end
										end

										if not joinedCluster then
											table.insert(flameClusters, { k })
										end
									else
										tracked.flames[k] = nil
										tracked.flames[k.Position] = nil
									end
								end

								for _, cluster in pairs(flameClusters) do
									if not bestCluster or bestCluster[2] < #cluster then
										bestCluster = { cluster[1], #cluster }
									end
								end

								if bestCluster then
									return "Flame", bestCluster[1]
								end
							else
								scorchingStacks = tonumber(string.match(buffs["Scorching Star Aura"].Text, "%d+")) or 0

								if scorchingStacks < cfg.autofarm.scorchingscore then
									flameClusters = {}
									bestCluster = nil

									for k, flame in pairs(tracked.flames) do
										flameIsObject = type(flame) ~= "number"

										if flameIsObject then
											k = flame
										end

										if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
											joinedCluster = nil

											for k2, cluster in pairs(flameClusters) do
												if (cluster[1].Position - k.Position).magnitude < 15 then
													table.insert(flameClusters[k2], k)
													joinedCluster = true
													break
												end
											end

											if not joinedCluster then
												table.insert(flameClusters, { k })
											end
										else
											tracked.flames[k] = nil
											tracked.flames[k.Position] = nil
										end
									end

									for _, cluster in pairs(flameClusters) do
										if not bestCluster or bestCluster[2] < #cluster then
											bestCluster = { cluster[1], #cluster }
										end
									end

									if bestCluster then
										return "Flame", bestCluster[1]
									end
								end
							end
						end
					elseif not (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) then
						if cfg.autofarm.scorchingscore == 0 then
							flameClusters = {}
							bestCluster = nil

							for k, flame in pairs(tracked.flames) do
								flameIsObject = type(flame) ~= "number"

								if flameIsObject then
									k = flame
								end

								if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
									joinedCluster = nil

									for k2, cluster in pairs(flameClusters) do
										if (cluster[1].Position - k.Position).magnitude < 15 then
											table.insert(flameClusters[k2], k)
											joinedCluster = true
											break
										end
									end

									if not joinedCluster then
										table.insert(flameClusters, { k })
									end
								else
									tracked.flames[k] = nil
									tracked.flames[k.Position] = nil
								end
							end

							for _, cluster in pairs(flameClusters) do
								if not bestCluster or bestCluster[2] < #cluster then
									bestCluster = { cluster[1], #cluster }
								end
							end

							if bestCluster then
								return "Flame", bestCluster[1]
							end
						else
							scorchingStacks = tonumber(string.match(buffs["Scorching Star Aura"].Text, "%d+")) or 0

							if scorchingStacks < cfg.autofarm.scorchingscore then
								flameClusters = {}
								bestCluster = nil

								for k, flame in pairs(tracked.flames) do
									flameIsObject = type(flame) ~= "number"

									if flameIsObject then
										k = flame
									end

									if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
										joinedCluster = nil

										for k2, cluster in pairs(flameClusters) do
											if (cluster[1].Position - k.Position).magnitude < 15 then
												table.insert(flameClusters[k2], k)
												joinedCluster = true
												break
											end
										end

										if not joinedCluster then
											table.insert(flameClusters, { k })
										end
									else
										tracked.flames[k] = nil
										tracked.flames[k.Position] = nil
									end
								end

								for _, cluster in pairs(flameClusters) do
									if not bestCluster or bestCluster[2] < #cluster then
										bestCluster = { cluster[1], #cluster }
									end
								end

								if bestCluster then
									return "Flame", bestCluster[1]
								end
							end
						end
					end

					if autofarm.farmtriangulate then
						for k in pairs(tracked.triangulate) do
							if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
								return "Triangulate"
							end
						end
					end
				end

				if fallbackToken then
					return "Token", fallbackToken.v
				end

				if not opts.loot and (autofarm.farmleaves or opts.leavesquest) then
					for k in pairs(tracked.leaves) do
						if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
							leafDistance = distanceTo(k.Position, true)

							if not bestTarget or leafDistance < bestTarget.d then
								bestTarget = { d = leafDistance, v = k }
							end
						end
					end

					if bestTarget then
						return "Leaf", bestTarget.v
					end
				end

				return
			end

			bestBloom = nil

			for k in pairs(tracked.blooms) do
				Stem = k:FindFirstChild("Stem")

				if not (not Stem or (not opts.ignorefield or getFieldAt(Stem.Position)) and not (not opts.ignorefield and getFieldAt(Stem.Position) == currentField) or not (not opts.avoid or not isPathClear(Stem.Position, opts.avoid))) then
					bloomDistance = distanceTo(Stem.Position, true)

					if not bestBloom or bloomDistance < bestBloom.d then
						bestBloom = { d = bloomDistance, v = Stem }
					end
				end
			end

			if not bestBloom then
				-- Token selection ported from Atlas v1.2 (see tokenSys)
				local pickedToken, pickedFallback = tokenSys.pick(opts, flameOverride)
				if pickedToken then
					return "Token", pickedToken
				end
				if pickedFallback and (not fallbackToken or pickedFallback.d < fallbackToken.d) then
					fallbackToken = pickedFallback
				end

				if not opts.loot then
					if autofarm.farmclouds then
						scale = buffs.Cloud and buffs.Cloud.Size.Y.Scale or 0

						if scale < 0.25 then
							for k in pairs(tracked.clouds) do
								if not ((not opts.ignorefield or getFieldAt(k.Plane.Position)) and not (not opts.ignorefield and getFieldAt(k.Plane.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Plane.Position, opts.avoid))) then
									cloudDistance = distanceTo(k.Plane.Position, true)

									if not bestTarget or cloudDistance < bestTarget.d then
										bestTarget = { d = cloudDistance, v = k.Plane }
									end
								end
							end

							if bestTarget then
								return "Cloud", bestTarget.v
							end
						end
					end

					if autofarm.farmfuzzbombs then
						for k in pairs(tracked.fuzzbombs) do
							if not (not k:FindFirstChild("Plane") or not ((not opts.range or (opts.origin - k.Plane.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Plane.Position)) and not (not opts.ignorefield and getFieldAt(k.Plane.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Plane.Position, opts.avoid))))) then
								fuzzDistance = distanceTo(k.Plane.Position, true)

								if not bestTarget or fuzzDistance < bestTarget.d then
									bestTarget = { d = fuzzDistance, v = k.Plane }
								end
							end
						end

						if bestTarget then
							return "Fuzz", bestTarget.v
						end
					end

					if not (not autofarm.farmbubbles and (not autofarm.autopopstar or not buffs["Pop Star Aura"] and not buffs["Tidal Surge"])) then
						for k, bubble in pairs(tracked.bubbles) do
							if type(k) == "number" then
								k = bubble
							end

							if not opts.range or (opts.origin - k.Position).magnitude < opts.range then
								if not opts.ignorefield or getFieldAt(k.Position) then
									if opts.ignorefield then
										continue
									end

									if getFieldAt(k.Position) ~= currentField then
										continue
									end
								end

								if not opts.avoid or not isPathClear(k.Position, opts.avoid) then
									bubbleDistance = distanceTo(k.Position, true)

									if not bestTarget or bubbleDistance < bestTarget.d then
										bestTarget = { d = bubbleDistance, v = k }
									end
								end
							end
						end

						if bestTarget then
							return "Bubble", bestTarget.v
						end
					end

					if autofarm.farmfires then
						scale2 = buffs.Flame and buffs.Flame.Size.Y.Scale or 0

						if scale2 < 0.85 then
							flameClusters = {}
							bestCluster = nil

							for k, flame in pairs(tracked.flames) do
								flameIsObject = type(flame) ~= "number"

								if flameIsObject then
									k = flame
								end

								if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
									joinedCluster = nil

									for k2, cluster in pairs(flameClusters) do
										if (cluster[1].Position - k.Position).magnitude < 15 then
											table.insert(flameClusters[k2], k)
											joinedCluster = true
											break
										end
									end

									if not joinedCluster then
										table.insert(flameClusters, { k })
									end
								else
									tracked.flames[k] = nil
									tracked.flames[k.Position] = nil
								end
							end

							for _, cluster in pairs(flameClusters) do
								if not bestCluster or bestCluster[2] < #cluster then
									bestCluster = { cluster[1], #cluster }
								end
							end

							if bestCluster then
								return "Flame", bestCluster[1]
							end
						elseif not (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) then
							if cfg.autofarm.scorchingscore == 0 then
								flameClusters = {}
								bestCluster = nil

								for k, flame in pairs(tracked.flames) do
									flameIsObject = type(flame) ~= "number"

									if flameIsObject then
										k = flame
									end

									if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
										joinedCluster = nil

										for k2, cluster in pairs(flameClusters) do
											if (cluster[1].Position - k.Position).magnitude < 15 then
												table.insert(flameClusters[k2], k)
												joinedCluster = true
												break
											end
										end

										if not joinedCluster then
											table.insert(flameClusters, { k })
										end
									else
										tracked.flames[k] = nil
										tracked.flames[k.Position] = nil
									end
								end

								for _, cluster in pairs(flameClusters) do
									if not bestCluster or bestCluster[2] < #cluster then
										bestCluster = { cluster[1], #cluster }
									end
								end

								if bestCluster then
									return "Flame", bestCluster[1]
								end
							else
								scorchingStacks = tonumber(string.match(buffs["Scorching Star Aura"].Text, "%d+")) or 0

								if scorchingStacks < cfg.autofarm.scorchingscore then
									flameClusters = {}
									bestCluster = nil

									for k, flame in pairs(tracked.flames) do
										flameIsObject = type(flame) ~= "number"

										if flameIsObject then
											k = flame
										end

										if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
											joinedCluster = nil

											for k2, cluster in pairs(flameClusters) do
												if (cluster[1].Position - k.Position).magnitude < 15 then
													table.insert(flameClusters[k2], k)
													joinedCluster = true
													break
												end
											end

											if not joinedCluster then
												table.insert(flameClusters, { k })
											end
										else
											tracked.flames[k] = nil
											tracked.flames[k.Position] = nil
										end
									end

									for _, cluster in pairs(flameClusters) do
										if not bestCluster or bestCluster[2] < #cluster then
											bestCluster = { cluster[1], #cluster }
										end
									end

									if bestCluster then
										return "Flame", bestCluster[1]
									end
								end
							end
						end
					elseif not (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) then
						if cfg.autofarm.scorchingscore == 0 then
							flameClusters = {}
							bestCluster = nil

							for k, flame in pairs(tracked.flames) do
								flameIsObject = type(flame) ~= "number"

								if flameIsObject then
									k = flame
								end

								if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
									joinedCluster = nil

									for k2, cluster in pairs(flameClusters) do
										if (cluster[1].Position - k.Position).magnitude < 15 then
											table.insert(flameClusters[k2], k)
											joinedCluster = true
											break
										end
									end

									if not joinedCluster then
										table.insert(flameClusters, { k })
									end
								else
									tracked.flames[k] = nil
									tracked.flames[k.Position] = nil
								end
							end

							for _, cluster in pairs(flameClusters) do
								if not bestCluster or bestCluster[2] < #cluster then
									bestCluster = { cluster[1], #cluster }
								end
							end

							if bestCluster then
								return "Flame", bestCluster[1]
							end
						else
							scorchingStacks = tonumber(string.match(buffs["Scorching Star Aura"].Text, "%d+")) or 0

							if scorchingStacks < cfg.autofarm.scorchingscore then
								flameClusters = {}
								bestCluster = nil

								for k, flame in pairs(tracked.flames) do
									flameIsObject = type(flame) ~= "number"

									if flameIsObject then
										k = flame
									end

									if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
										joinedCluster = nil

										for k2, cluster in pairs(flameClusters) do
											if (cluster[1].Position - k.Position).magnitude < 15 then
												table.insert(flameClusters[k2], k)
												joinedCluster = true
												break
											end
										end

										if not joinedCluster then
											table.insert(flameClusters, { k })
										end
									else
										tracked.flames[k] = nil
										tracked.flames[k.Position] = nil
									end
								end

								for _, cluster in pairs(flameClusters) do
									if not bestCluster or bestCluster[2] < #cluster then
										bestCluster = { cluster[1], #cluster }
									end
								end

								if bestCluster then
									return "Flame", bestCluster[1]
								end
							end
						end
					end

					if autofarm.farmtriangulate then
						for k in pairs(tracked.triangulate) do
							if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
								return "Triangulate"
							end
						end
					end
				end

				if fallbackToken then
					return "Token", fallbackToken.v
				end

				if not opts.loot and (autofarm.farmleaves or opts.leavesquest) then
					for k in pairs(tracked.leaves) do
						if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
							leafDistance = distanceTo(k.Position, true)

							if not bestTarget or leafDistance < bestTarget.d then
								bestTarget = { d = leafDistance, v = k }
							end
						end
					end

					if bestTarget then
						return "Leaf", bestTarget.v
					end
				end

				return
			end

			opts.origin = bestBloom.v.Position
			opts.range = 25

			-- Token selection ported from Atlas v1.2 (see tokenSys)
			local pickedToken, pickedFallback = tokenSys.pick(opts, flameOverride)
			if pickedToken then
				return "Token", pickedToken
			end
			if pickedFallback and (not fallbackToken or pickedFallback.d < fallbackToken.d) then
				fallbackToken = pickedFallback
			end

			if not opts.loot then
				if autofarm.farmclouds then
					if (buffs.Cloud and buffs.Cloud.Size.Y.Scale or 0) < 0.25 then
						for k in pairs(tracked.clouds) do
							if not ((not opts.ignorefield or getFieldAt(k.Plane.Position)) and not (not opts.ignorefield and getFieldAt(k.Plane.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Plane.Position, opts.avoid))) then
								cloudDistance = distanceTo(k.Plane.Position, true)

								if not bestTarget or cloudDistance < bestTarget.d then
									bestTarget = { d = cloudDistance, v = k.Plane }
								end
							end
						end

						if bestTarget then
							return "Cloud", bestTarget.v
						end
					end
				end

				if autofarm.farmfuzzbombs then
					for k in pairs(tracked.fuzzbombs) do
						if not (not k:FindFirstChild("Plane") or not ((not opts.range or (opts.origin - k.Plane.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Plane.Position)) and not (not opts.ignorefield and getFieldAt(k.Plane.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Plane.Position, opts.avoid))))) then
							fuzzDistance = distanceTo(k.Plane.Position, true)

							if not bestTarget or fuzzDistance < bestTarget.d then
								bestTarget = { d = fuzzDistance, v = k.Plane }
							end
						end
					end

					if bestTarget then
						return "Fuzz", bestTarget.v
					end
				end

				if not (not autofarm.farmbubbles and (not autofarm.autopopstar or not buffs["Pop Star Aura"] and not buffs["Tidal Surge"])) then
					for k, bubble in pairs(tracked.bubbles) do
						if type(k) == "number" then
							k = bubble
						end

						if not opts.range or (opts.origin - k.Position).magnitude < opts.range then
							if not opts.ignorefield or getFieldAt(k.Position) then
								if opts.ignorefield then
									continue
								end

								if getFieldAt(k.Position) ~= currentField then
									continue
								end
							end

							if not opts.avoid or not isPathClear(k.Position, opts.avoid) then
								bubbleDistance = distanceTo(k.Position, true)

								if not bestTarget or bubbleDistance < bestTarget.d then
									bestTarget = { d = bubbleDistance, v = k }
								end
							end
						end
					end

					if bestTarget then
						return "Bubble", bestTarget.v
					end
				end

				if not autofarm.farmfires then
					if not (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) then
						if cfg.autofarm.scorchingscore == 0 then
							flameClusters = {}
							bestCluster = nil

							for k, flame in pairs(tracked.flames) do
								flameIsObject = type(flame) ~= "number"

								if flameIsObject then
									k = flame
								end

								if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
									joinedCluster = nil

									for k2, cluster in pairs(flameClusters) do
										if (cluster[1].Position - k.Position).magnitude < 15 then
											table.insert(flameClusters[k2], k)
											joinedCluster = true
											break
										end
									end

									if not joinedCluster then
										table.insert(flameClusters, { k })
									end
								else
									tracked.flames[k] = nil
									tracked.flames[k.Position] = nil
								end
							end

							for _, cluster in pairs(flameClusters) do
								if not bestCluster or bestCluster[2] < #cluster then
									bestCluster = { cluster[1], #cluster }
								end
							end

							if bestCluster then
								return "Flame", bestCluster[1]
							end
						else
							scorchingStacks = tonumber(string.match(buffs["Scorching Star Aura"].Text, "%d+")) or 0

							if scorchingStacks < cfg.autofarm.scorchingscore then
								flameClusters = {}
								bestCluster = nil

								for k, flame in pairs(tracked.flames) do
									flameIsObject = type(flame) ~= "number"

									if flameIsObject then
										k = flame
									end

									if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
										joinedCluster = nil

										for k2, cluster in pairs(flameClusters) do
											if (cluster[1].Position - k.Position).magnitude < 15 then
												table.insert(flameClusters[k2], k)
												joinedCluster = true
												break
											end
										end

										if not joinedCluster then
											table.insert(flameClusters, { k })
										end
									else
										tracked.flames[k] = nil
										tracked.flames[k.Position] = nil
									end
								end

								for _, cluster in pairs(flameClusters) do
									if not bestCluster or bestCluster[2] < #cluster then
										bestCluster = { cluster[1], #cluster }
									end
								end

								if bestCluster then
									return "Flame", bestCluster[1]
								end
							end
						end
					end
				elseif (buffs.Flame and buffs.Flame.Size.Y.Scale or 0) < 0.85 then
					flameClusters = {}
					bestCluster = nil

					for k, flame in pairs(tracked.flames) do
						flameIsObject = type(flame) ~= "number"

						if flameIsObject then
							k = flame
						end

						if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
							joinedCluster = nil

							for k2, cluster in pairs(flameClusters) do
								if (cluster[1].Position - k.Position).magnitude < 15 then
									table.insert(flameClusters[k2], k)
									joinedCluster = true
									break
								end
							end

							if not joinedCluster then
								table.insert(flameClusters, { k })
							end
						else
							tracked.flames[k] = nil
							tracked.flames[k.Position] = nil
						end
					end

					for _, cluster in pairs(flameClusters) do
						if not bestCluster or bestCluster[2] < #cluster then
							bestCluster = { cluster[1], #cluster }
						end
					end

					if bestCluster then
						return "Flame", bestCluster[1]
					end
				elseif not (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) then
					if cfg.autofarm.scorchingscore == 0 then
						flameClusters = {}
						bestCluster = nil

						for k, flame in pairs(tracked.flames) do
							flameIsObject = type(flame) ~= "number"

							if flameIsObject then
								k = flame
							end

							if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
								joinedCluster = nil

								for k2, cluster in pairs(flameClusters) do
									if (cluster[1].Position - k.Position).magnitude < 15 then
										table.insert(flameClusters[k2], k)
										joinedCluster = true
										break
									end
								end

								if not joinedCluster then
									table.insert(flameClusters, { k })
								end
							else
								tracked.flames[k] = nil
								tracked.flames[k.Position] = nil
							end
						end

						for _, cluster in pairs(flameClusters) do
							if not bestCluster or bestCluster[2] < #cluster then
								bestCluster = { cluster[1], #cluster }
							end
						end

						if bestCluster then
							return "Flame", bestCluster[1]
						end
					elseif (tonumber(string.match(buffs["Scorching Star Aura"].Text, "%d+")) or 0) < cfg.autofarm.scorchingscore then
						flameClusters = {}
						bestCluster = nil

						for k, flame in pairs(tracked.flames) do
							flameIsObject = type(flame) ~= "number"

							if flameIsObject then
								k = flame
							end

							if (not flameIsObject and not (not k:FindFirstChild("PF") or not (k.PF.Size.Keypoints[1].Value > 1.4)) or not (not flameIsObject or not (k.Size > 1.4))) and (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
								joinedCluster = nil

								for k2, cluster in pairs(flameClusters) do
									if (cluster[1].Position - k.Position).magnitude < 15 then
										table.insert(flameClusters[k2], k)
										joinedCluster = true
										break
									end
								end

								if not joinedCluster then
									table.insert(flameClusters, { k })
								end
							else
								tracked.flames[k] = nil
								tracked.flames[k.Position] = nil
							end
						end

						for _, cluster in pairs(flameClusters) do
							if not bestCluster or bestCluster[2] < #cluster then
								bestCluster = { cluster[1], #cluster }
							end
						end

						if bestCluster then
							return "Flame", bestCluster[1]
						end
					end
				end

				if autofarm.farmtriangulate then
					for k in pairs(tracked.triangulate) do
						if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
							return "Triangulate"
						end
					end
				end
			end

			if fallbackToken then
				return "Token", fallbackToken.v
			end

			if not opts.loot and (autofarm.farmleaves or opts.leavesquest) then
				for k in pairs(tracked.leaves) do
					if (not opts.range or (opts.origin - k.Position).magnitude < opts.range) and not ((not opts.ignorefield or getFieldAt(k.Position)) and not (not opts.ignorefield and getFieldAt(k.Position) == currentField) or not (not opts.avoid or not isPathClear(k.Position, opts.avoid))) then
						leafDistance = distanceTo(k.Position, true)

						if not bestTarget or leafDistance < bestTarget.d then
							bestTarget = { d = leafDistance, v = k }
						end
					end
				end

				if bestTarget then
					return "Leaf", bestTarget.v
				end
			end
		end

		function tokenSys.needsPrecise()
			local stats = localPlayer.CoreStats
			return cfg.convert.standInPrecise and stats.Capacity.Value > 0
				and stats.Pollen.Value / stats.Capacity.Value * 100 >= cfg.convert.standInPreciseAt
		end
		
		function tokenSys.approachMark(obj, precise, deadline, opts)
			local started = os.clock()
			local best, progress, sent, goal = math.huge, started, -math.huge, nil
			local lastSmileyCheck = started
			local reason, d = nil, -1
			tokenSys.actionId = (tokenSys.actionId or 0) + 1
			local label = (precise and "Precise" or "Petal") .. " / Approach #" .. tokenSys.actionId
			while true do
				local now = os.clock()
				if not tracked then reason = "expired" break end
				if tokenSys.isInMechshotDanger and tokenSys.isInMechshotDanger(getRootPart().Position, opts and opts.avoid) then
					reason = "mechshot-dodge"
					break
				end
				if now - lastSmileyCheck >= 0.14 then
					lastSmileyCheck = now
					if tokenSys.hasUrgentSmiley and tokenSys.hasUrgentSmiley() then
						reason = "smiley-urgent"
						break
					end
				end
				if precise then
					if tracked.precise2[obj.ID] ~= obj then reason = "expired" break end
					if not tokenSys.needsPrecise() then reason = "conversion-off" break end
				elseif not tracked.petals[obj] or (obj.Name ~= true and not obj.Parent) then
					tracked.petals[obj] = nil
					reason = "expired"
					break
				end
				local pos = obj.Position
				if opts and opts.avoid and isPathClear(pos, opts.avoid) then
					reason = "mechshot-dodge"
					break
				end
				d = distanceTo(pos,true)
				if d <= 6 or (precise and obj.Touched) then reason = "reached" break end
				if now >= deadline then reason = "timeout" break end
				if best - d >= 0.25 then best, progress = d, now end
				if now - progress >= 0.6 then reason = "stalled" break end
				if not goal or (now - sent >= 0.3 and (now - progress >= 0.3 or (pos.X-goal.X)^2 + (pos.Z-goal.Z)^2 > 1)) then
					getHumanoid():MoveTo(pos)
					logger.moveSource("Mark", pos)
					goal, sent = pos, now
				end
				logger.observe(label,0.5,goal)
				RunService.Heartbeat:Wait()
			end
			if reason == "stalled" or reason == "timeout" then
				touchedMarks[obj] = true
				task.delay(1,function() touchedMarks[obj] = nil end)
			elseif not precise and reason == "reached" then
				tracked.petals[obj] = nil
			end
			logger.approachEnd(label,reason,os.clock()-started,d)
			return reason
		end
		
		collectObject = function(object, trackedKey, reachDistance, longTimeout, keepMoving, useTween, cloudMode, hasId, opts)
			if state.tweenLocked then
				useTween = false
			end
			local now = os.clock()

			if useTween then
				local linear = Enum.EasingStyle.Linear
				local out = Enum.EasingDirection.Out
				TweenService:Create(getRootPart(), TweenInfo.new(distanceTo(object.Position) / 400, linear, out), { CFrame = CFrame.new(object.Position) }):Play()
			end

			local reach = reachDistance or 5
			local stopDist = cloudMode and 6 or reach
			local steerState = (not useTween and tokenSys and tokenSys.newSteerState) and tokenSys.newSteerState() or nil
			local bestD = math.huge
			local lastProgress = now
			local lastUrgentCheck = now
			local canInterrupt = opts ~= nil and not longTimeout and not cloudMode
				and (trackedKey == "bubbles" or trackedKey == "flames" or trackedKey == "fuzzbombs" or (trackedKey == nil and reachDistance == nil))

			while true do
				if state.stop or state.break1 then
					return false
				end
				local hum = getHumanoid()
				local root = getRootPart()
				if not hum or not root or hum.Health <= 0 then
					return false
				end
				if cloudMode then
					if not ((buffs.Cloud and buffs.Cloud.Size.Y.Scale or 0) < 0.8) then
						return true
					end
				end

				if not ((object.Name == true or object.Parent) and (object.Name ~= true or not trackedKey or not (not hasId and not tracked[trackedKey][object] or not (not hasId or tracked[trackedKey][object.ID])))) then
					break
				end

				local nowC = os.clock()
				if (longTimeout and 5 or 3) < nowC - now then
					break
				end

				local objPos = object.Position
				local rPos = root.Position
				if not longTimeout and not cloudMode and tokenSys and tokenSys.isInMechshotDanger and tokenSys.isInMechshotDanger(rPos, opts and opts.avoid) then
					return false, "mechshot-dodge"
				end
				local dx = objPos.X - rPos.X
				local dz = objPos.Z - rPos.Z
				local d = math.sqrt(dx * dx + dz * dz)

				if not longTimeout and d < reach then
					break
				end

				-- Let urgent expiring Smiley interrupt non-critical field objects immediately
				if not longTimeout and (nowC - lastUrgentCheck >= 0.14) then
					lastUrgentCheck = nowC
					if tokenSys and tokenSys.hasUrgentSmiley and tokenSys.hasUrgentSmiley(opts) then
						return false
					end
					if canInterrupt and tokenSys and tokenSys.hasUrgentLinkOrQuest and tokenSys.hasUrgentLinkOrQuest(opts) then
						return false
					end
				end

				if d <= bestD - 0.25 then
					bestD = d
					lastProgress = nowC
				end

				if not useTween then
					if d > stopDist then
						local stallLimit = longTimeout and 1.15 or 0.65
						if nowC - lastProgress >= stallLimit then
							break
						end
						if tokenSys and tokenSys.steerStep and steerState then
							tokenSys.steerStep(root, hum, objPos, steerState, (nowC - lastProgress) >= 0.14)
						else
							hum:MoveTo(objPos)
						end
						logger.moveSource("Object", objPos)
					elseif longTimeout then
						hum:Move(Vector3.zero, false)
					end
					if not RunService.PreRender:Wait() then
						return false
					end
				else
					if not RunService.Heartbeat:Wait() then
						return false
					end
				end
			end

			if not trackedKey then
				touchedMarks[object] = true

				task.delay(3, function()
					touchedMarks[object] = nil
				end)
			elseif trackedKey ~= "flames" then
				tracked[trackedKey][object.Name == true and hasId and object.ID or object] = nil
			end

			return true
		end

		local function waitUntilNear(part)
			local now = os.clock()

			while true do
				if not RunService.Heartbeat:Wait() then
					return
				else
					if not part.Parent or os.clock() - now > 3 or distanceTo(part.Position, true) < 2 then
						break
					end
					getHumanoid():MoveTo(part.Position)
					logger.moveSource("Part", part.Position)
				end
			end

			touchedMarks[part] = true

			task.delay(1, function()
				touchedMarks[part] = nil
			end)

			return true
		end

		local function buildAvoidGrid(v128)
			local nodePositions = {}
			local nodeEdges = {}
			local nextNodeId = 1

			local function addNode(point)
				local nodeId = nextNodeId
				nextNodeId += 1
				local z = point.Z
				nodePositions[nodeId] = Vector3.new(math.floor(point.X), math.floor(point.Y), math.floor(z))
				nodeEdges[nodeId] = {}
				return nodeId
			end

			local function removeNode(nodeToRemove)
				nodePositions[nodeToRemove] = nil

				for k in pairs(nodeEdges[nodeToRemove]) do
					nodeEdges[nodeToRemove][k] = nil
					nodeEdges[k][nodeToRemove] = nil
				end

				nodeEdges[nodeToRemove] = nil
			end

			local function addLink(fromId, toId, bidirectional)
				nodeEdges[fromId][toId] = { bidirectional = bidirectional, label = "" }

				if bidirectional then
					nodeEdges[toId][fromId] = { bidirectional = true, label = "" }
				end
			end

			local edgeNodes = {}
			local edgeSet = {}
			local minX

			if vector.X > 3 then
				minX = position.X - vector.X / 2 + 1.5
			else
				minX = position.X - vector.X / 2
			end

			local maxX

			if vector.X > 3 then
				maxX = position.X + vector.X / 2 - 1.5
			else
				maxX = position.X + vector.X / 2
			end

			local minZ

			if vector.Z > 3 then
				minZ = position.Z - vector.Z / 2 + 1.5
			else
				minZ = position.Z - vector.Z / 2
			end

			local maxZ

			if vector.Z > 3 then
				maxZ = position.Z + vector.Z / 2 - 1.5
			else
				maxZ = position.Z + vector.Z / 2
			end

			local gridY = position.Y - vector.Y / 2 + 1
			local gridColumns = {}
			local countX = math.floor((maxX - minX) / 3)
			local countZ = math.floor((maxZ - minZ) / 3)
			local startX = position.X - countX * 3 / 2
			local startZ = position.Z - countZ * 3 / 2

			for i = 0, countX do
				local cellX = startX + 3 * i
				local column = {}

				for i2 = 0, countZ do
					local newNodeId = addNode(Vector3.new(cellX, gridY, startZ + 3 * i2))

					if i == 0 or not (i ~= countX and not (i2 == 0 or i2 == countZ)) then
						edgeSet[newNodeId] = 1
						table.insert(edgeNodes, newNodeId)
					end

					table.insert(column, newNodeId)
				end

				table.insert(gridColumns, column)
			end

			for k, gridColumn in pairs(gridColumns) do
				for k2, cellNode in pairs(gridColumn) do
					local nextColumnNode

					if not gridColumns[k + 1] then
						nextColumnNode = nil
					else
						nextColumnNode = gridColumns[k + 1][k2]
					end

					local nextRowNode = gridColumns[k][k2 + 1]
					local nextDiagNode

					if not gridColumns[k + 1] then
						nextDiagNode = nil
					else
						nextDiagNode = gridColumns[k + 1][k2 + 1]
					end

					local prevDiagNode

					if not gridColumns[k - 1] then
						prevDiagNode = nil
					else
						prevDiagNode = gridColumns[k - 1][k2 + 1]
					end

					if nextColumnNode then
						addLink(cellNode, nextColumnNode, true)
					end

					if nextRowNode then
						addLink(cellNode, nextRowNode, true)
					end

					if nextDiagNode then
						addLink(cellNode, nextDiagNode, true)
					end

					if prevDiagNode then
						addLink(cellNode, prevDiagNode, true)
					end
				end
			end

			for _, gridColumn in pairs(gridColumns) do
				for _, cellNode in pairs(gridColumn) do
					local hasLinks = false
					local v150, v151, v152 = pairs(nodeEdges[cellNode])
					local v153 = table.pack(v150(v151, v152))

					if v153[1] then
						hasLinks = true
					end

					if not hasLinks then
						removeNode(cellNode)
						local edgeIndex = table.find(edgeNodes, cellNode)

						if edgeIndex then
							edgeSet[cellNode] = nil
							table.remove(edgeNodes, edgeIndex)
						end
					end
				end
			end

			for _, edgeId in ipairs(edgeNodes) do
				local edgePosition = nodePositions[edgeId]

				for _, otherEdgeId in ipairs(edgeNodes) do
					if otherEdgeId ~= edgeId and not nodeEdges[edgeId][otherEdgeId] and (nodePositions[otherEdgeId] - edgePosition).magnitude < 6 then
						addLink(edgeId, otherEdgeId, true)
					end
				end
			end

			for k, nodePosition in pairs(nodePositions) do
				for k2, avoidRadius in pairs(v128) do
					if (type(k2) == "vector" and k2 or k2.Name ~= true and k2:FindFirstChild("Plane") and k2.Plane.Position or k2.Position - nodePosition).magnitude < avoidRadius then
						removeNode(k)
						break
					end
				end
			end

			return nodePositions, nodeEdges
		end

		local function dodgePrecise(preciseMark, options)
			if not options.avoid then
				options.avoid = {}
			end

			local avoid = options.avoid

			for k in pairs(tracked.precise) do
				if k.BrickColor.Name == "Red flip/flop" then
					avoid[k] = 10
				end
			end

			state.break1 = nil
			local nodes, links = buildAvoidGrid(avoid)
			local position2 = preciseMark.Position
			local path = findPath(getRootPart().Position, position2, false, nodes, links)
			local now = os.clock()

			if not path then
				logger.warn("No path to precise found")
				touchedMarks[preciseMark] = true
				return true
			end

			for _, waypoint in ipairs(path) do
				if not (not state.break1 and getHumanoid().Health ~= 0) then
					break
				end
				getHumanoid():MoveTo(waypoint.Position)
				logger.moveSource("Path", waypoint.Position)

				while distanceTo(waypoint.Position, true) > 6 do
					if not RunService.Heartbeat:Wait() then
						break
					end

					if not preciseMark.Parent or os.clock() - now > 4 then
						touchedMarks[preciseMark] = true

						task.delay(3, function()
							touchedMarks[preciseMark] = nil
						end)

						return true
					end
				end
			end

			touchedMarks[preciseMark] = true

			task.delay(3, function()
				touchedMarks[preciseMark] = nil
			end)

			return true
		end

		local function followPrecise(startMark, options)
			local now = os.clock()
			local v132 = { v = startMark }
			local now2

			while true do
				if not v132 or not (os.clock() - now < 4) then
					return
				else
					if not RunService.Heartbeat:Wait() then
						return
					end
					now2 = os.clock()

					if distanceTo(v132.v.Position, true) > 6 then
						getHumanoid():MoveTo(v132.v.Position)
						logger.moveSource("Precise", v132.v.Position)
					end

					while not (not v132.v.Parent or not (not not (distanceTo(v132.v.Position, true) > 6) and os.clock() - now2 < 4)) do
						if tokenSys and tokenSys.isInMechshotDanger and tokenSys.isInMechshotDanger(getRootPart().Position, options and options.avoid) then
							return false, "mechshot-dodge"
						end
						if tokenSys and tokenSys.hasUrgentSmiley and tokenSys.hasUrgentSmiley(options) then
							return false
						end
						RunService.Heartbeat:Wait()
					end

					local mark = v132.v
					local matchCount = 0
					local totalCount = 0
					local best = nil
					touchedMarks[mark] = true

					task.delay(3, function()
						touchedMarks[mark] = nil
					end)

					for k in pairs(tracked.precise) do
						totalCount += 1

						if not (k.BrickColor.Name == "Flint" or not (not touchedMarks[k] and not ((not options.ignorefield or getFieldAt(k.Position)) and not (not options.ignorefield and getFieldAt(k.Position) == currentField) or not (not options.avoid or not isPathClear(k.Position, options.avoid))))) then
							matchCount += 1
							local distance = distanceTo(k.Position, true)

							if not best or distance < best.d then
								best = { d = distance, v = k }
							end
						end
					end

					if totalCount > 2 and matchCount == 0 then
						break
					end
					v132 = best
				end
			end

			while not (not v132.v.Parent or not (os.clock() - now2 < 4)) do
				if tokenSys and tokenSys.hasUrgentSmiley and tokenSys.hasUrgentSmiley(options) then
					return false
				end
				RunService.Heartbeat:Wait()
			end
		end

		local function dodgeMarks(mark, options)
			if not options.avoid then
				options.avoid = {}
			end

			local avoid = options.avoid

			for _, preciseMark in pairs(tracked.precise2) do
				if not preciseMark.Mark and not preciseMark.Touched and not touchedMarks[preciseMark] then
					avoid[preciseMark.Position] = 10
				end
			end

			state.break1 = nil
			local nodes, links = buildAvoidGrid(avoid)
			local position2 = mark.Position
			local path = findPath(getRootPart().Position, position2, false, nodes, links)
			local now = os.clock()

			if not path then
				logger.warn("No path to precise found")
				touchedMarks[mark] = true
				return true
			end

			for _, waypoint in ipairs(path) do
				if not (not state.break1 and getHumanoid().Health ~= 0) then
					break
				end
				getHumanoid():MoveTo(waypoint.Position)
				logger.moveSource("Path", waypoint.Position)

				while distanceTo(waypoint.Position, true) > 6 do
					if not RunService.Heartbeat:Wait() then
						break
					end

					if not tracked.precise2[mark.ID] or os.clock() - now > 4 then
						touchedMarks[mark] = true

						task.delay(3, function()
							touchedMarks[mark] = nil
						end)

						return true
					end
				end
			end

			touchedMarks[mark] = true

			task.delay(3, function()
				touchedMarks[mark] = nil
			end)

			return true
		end

		local function followMarks(startMark, options)
			local deadline = os.clock()+4
			local v134 = { v = startMark }
			while v134 and os.clock() < deadline do
				local mark = v134.v
				local result = tokenSys.approachMark(mark,true,deadline,options)
				if result == "stalled" or result == "timeout" then return false,"token-stalled" end
				if result == "mechshot-dodge" then return false,"mechshot-dodge" end
				if result ~= "reached" then return true end
				local matchCount = 0
				local totalCount = 0
				local best = nil
				touchedMarks[mark] = true

				task.delay(3, function()
					touchedMarks[mark] = nil
				end)

				for _, candidate in pairs(tracked.precise2) do
					totalCount += 1

					if not candidate.Touched and not touchedMarks[candidate] and not ((not options.ignorefield or getFieldAt(candidate.Position)) and not (not options.ignorefield and getFieldAt(candidate.Position) == currentField) or not (not options.avoid or not isPathClear(candidate.Position, options.avoid))) then
						matchCount += 1
						local distance = distanceTo(candidate.Position, true)

						if not best or distance < best.d then
							best = { d = distance, v = candidate }
						end
					end
				end

				if totalCount > 2 and matchCount == 0 then
						local label = "Precise / Convert wait #" .. tokenSys.actionId
						local started = os.clock()
						while tracked and tracked.precise2[mark.ID] == mark and os.clock() < deadline and tokenSys.needsPrecise()
							and distanceTo(mark.Position,true) <= 6 do
							if tokenSys and tokenSys.hasUrgentSmiley and tokenSys.hasUrgentSmiley(options) then
								return false
							end
							logger.observe(label,0.5,mark.Position)
							RunService.Heartbeat:Wait()
						end
						logger.approachEnd(label,"wait-ended",os.clock()-started,distanceTo(mark.Position,true))
						return true
				end
				v134 = best
			end
			return true
		end

		local function fieldCorners()
			local x = vector.X
			local z = vector.Z
			local v133 = position.Z - z / 2
			local vector2 = Vector3.new(position.X - x / 2, getRootPart().Position.Y, v133)
			local v134 = position.Z + z / 2
			local vector3 = Vector3.new(position.X + x / 2, getRootPart().Position.Y, v134)
			local v135 = position.Z + z / 2
			local vector4 = Vector3.new(position.X - x / 2, getRootPart().Position.Y, v135)
			local v136 = position.Z - z / 2
			local vector5 = Vector3.new(position.X + x / 2, getRootPart().Position.Y, v136)
			local target3 = distanceTo(vector2) > distanceTo(vector3) and vector2 or vector3
			local target2 = distanceTo(vector4) > distanceTo(target3) and vector4 or target3
			local target = distanceTo(vector5) > distanceTo(target2) and vector5 or target2

			if distanceTo(target) > 4 then
				getHumanoid():MoveTo(target)
				logger.moveSource("Corner", target)
			end

			local triangulating = true
			local now = os.clock()

			while not (not triangulating or not (os.clock() - now < 3)) do
				if not RunService.Heartbeat:Wait() then
					break
				end
				task.wait(0.2)
				triangulating = nil

				for k in pairs(tracked.triangulate) do
					triangulating = true
				end
			end

			return true
		end

		local function walkOnto(targetObject, trackedKey, opts)
			local lastMove = 0
			if distanceTo(targetObject.Position, true) > 4 then
				getHumanoid():MoveTo(targetObject.Position)
				logger.moveSource("Dupe", targetObject.Position)
				lastMove = os.clock()
			end

			local now = os.clock()

			local kind = trackedKey == "dupedsmiley" and "Smiley" or trackedKey == "dupedbear" and "Duped Bear" or "Duped Token"
			while true do
				if not RunService.Heartbeat:Wait() then
					return
				else
					if tokenSys and tokenSys.isInMechshotDanger and tokenSys.isInMechshotDanger(getRootPart().Position, opts and opts.avoid) then
						logger.endAction(kind .. " / ")
						return false, "mechshot-dodge"
					end
					local tNow = os.clock()
					if tNow - now > 6 or not ((targetObject.Name == true or targetObject.Parent) and (targetObject.Name ~= true or tracked[trackedKey][targetObject.ID]) and (targetObject.Name == true or not (targetObject.Attachment.BillboardGuiBack.FrontCircle1.Rotation < 90))) then
						break
					end

					if tNow - lastMove >= 0.25 and distanceTo(targetObject.Position, true) > 4 then
						getHumanoid():MoveTo(targetObject.Position)
						logger.moveSource("Dupe", targetObject.Position)
						lastMove = tNow
					end

					logger.dupePhase(kind, targetObject)
					if targetObject.Name ~= true or not targetObject.ChargeStart then
						continue
					end
					local chargeStart = targetObject.ChargeStart
					if tNow - chargeStart > 1 then
						break
					end
				end
			end

			logger.endAction(kind .. " / ")
			tracked[trackedKey][targetObject] = nil
			if tracked.dupeddeadlines then
				tracked.dupeddeadlines[targetObject] = nil
			end
			return true
		end

		local function collectToken(token, options)
			return tokenSys.collect(token, options)
		end

		-- @include src/farming/lobs.lua

		collectTarget = function(options)
			logger.startPick(options)
			local targetKind, targetObject = pickTarget(options)
			logger.finishPick(targetKind,targetObject)
			if targetKind and targetKind ~= "Token" and targetKind ~= "Petal" and targetKind ~= "Precise2Convert" then
				local tPos = nil
				if typeof(targetObject) == "Vector3" then
					tPos = targetObject
				elseif type(targetObject) == "table" or typeof(targetObject) == "Instance" then
					local okP, posVal = pcall(function()
						return targetObject.Position
					end)
					if okP and typeof(posVal) == "Vector3" then
						tPos = posVal
					end
				end
				logger.observe("Target > " .. tostring(targetKind), 3, tPos)
			elseif not targetKind and not options.ignoreflower and (not nextMoveTime or nextMoveTime < os.clock()) then
				logger.observe("Scanning field", 0.25)
			end
			if targetKind == "Token" then
				return collectToken(targetObject, options)
			end

			if targetKind == "Shower" then
				return collectObject(targetObject, "showers", 5, true, nil, cfg.detected.fastshowertween, nil, nil, options)
			end

			if targetKind == "Lob" and state.lobFarm and state.lobFarm.collectLob then
				return state.lobFarm.collectLob(targetObject)
			end

			if targetKind == "Combo Coconut" then
				return collectObject(targetObject, "combococonuts", 10, true, nil, cfg.detected.fastcoconuttween, nil, nil, options)
			end

			if targetKind == "Coconut" then
				return collectObject(targetObject, "coconuts", 10, true, nil, cfg.detected.fastcoconuttween, nil, nil, options)
			end

			if targetKind == "Precise Convert" then
				return followPrecise(targetObject, options)
			end

			if targetKind == "Precise Purple" then
				return dodgePrecise(targetObject, options)
			end

			if targetKind == "Precise" then
				return collectObject(targetObject, "precise", 6, nil, nil, nil, nil, nil, options)
			end

			if targetKind == "Precise2Convert" then
				return followMarks(targetObject, options)
			end

			if targetKind == "Precise2Purple" then
				return dodgeMarks(targetObject, options)
			end

			if targetKind == "Precise2" or targetKind == "Precise2All" then
				return collectObject(targetObject, nil, 6, nil, nil, nil, nil, true, options)
			end

			if targetKind == "Puppy Ball" then
				return waitUntilNear(targetObject)
			end

			if targetKind == "Duped Smiley" then
				if cfg.autofarm.smileyadaptive then
					local start = targetObject.Name == true and targetObject.Start or tracked.dupedsmiley[targetObject]
					local pos = targetObject.Position - Vector3.new(0, 10, 0)
					local ready, _, reason, count, remaining, travel, bufferSecs = tokenSys.smileyReady(start, pos, targetObject)
					if not ready then return end
					if logger.isMonitoring() and logger.setAction then
						logger.smileyDecision(reason,count,tonumber(cfg.autofarm.smileyminduped) or 5,remaining,travel,bufferSecs)
						logger.setAction(string.format("Smiley %d/%d (%s)", count, tonumber(cfg.autofarm.smileyminduped) or 5, reason))
					end
				end
				return walkOnto(targetObject, "dupedsmiley", options)
			end

			if targetKind == "Duped Bear" then
				return walkOnto(targetObject, "dupedbear", options)
			end

			if targetKind == "Duped" then
				return walkOnto(targetObject, "dupedtokens", options)
			end

			if targetKind == "Petal" then
				local result = tokenSys.approachMark(targetObject,false,os.clock()+3,options)
				if result == "stalled" or result == "timeout" then return false,"token-stalled" end
				if result == "mechshot-dodge" then return false,"mechshot-dodge" end
				return true
			end

			if targetKind == "Cloud" then
				return collectObject(targetObject, nil, 10, true, true, nil, true, nil, options)
			end

			if targetKind == "Fuzz" then
				return collectObject(targetObject, "fuzzbombs", 2, nil, true, nil, nil, nil, options)
			end

			if targetKind == "Bubble" then
				return collectObject(targetObject, "bubbles", 8.5, nil, nil, nil, nil, true, options)
			end

			if targetKind == "Flame" then
				return collectObject(targetObject, "flames", nil, nil, nil, nil, nil, nil, options)
			end

			if targetKind == "Triangulate" then
				return fieldCorners()
			end

			if not targetKind then
				return
			end
			return collectObject(targetObject, nil, nil, nil, nil, nil, nil, nil, options)
		end

		local function nextSmoothSweepPoint(options)
			if not position or not vector then
				return nil
			end
			local halfX = math.max(4, vector.X * 0.5 - 6)
			local halfZ = math.max(4, vector.Z * 0.5 - 6)
			local minX, maxX = position.X - halfX, position.X + halfX
			local minZ, maxZ = position.Z - halfZ, position.Z + halfZ
			local root = getRootPart()
			local rPos = root and root.Position or position

			if state.sweepField ~= currentFieldName or not state.sweepAngle then
				state.sweepField = currentFieldName
				local lmd = tokenSys and tokenSys.lastMoveDir
				if lmd and (lmd.X ~= 0 or lmd.Z ~= 0) then
					state.sweepAngle = math.atan2(lmd.Z, lmd.X)
				else
					state.sweepAngle = math.rad(math.random(0, 359))
				end
			else
				state.sweepAngle = state.sweepAngle + math.rad(math.random(-50, 50))
			end

			local stepLen = math.random(22, 36)
			local tx = rPos.X + math.cos(state.sweepAngle) * stepLen
			local tz = rPos.Z + math.sin(state.sweepAngle) * stepLen

			-- Reflect cleanly inward if our sweep arc approaches a field wall/fence
			if tx < minX or tx > maxX or tz < minZ or tz > maxZ then
				local toCenterX = position.X - rPos.X
				local toCenterZ = position.Z - rPos.Z
				state.sweepAngle = math.atan2(toCenterZ, toCenterX) + math.rad(math.random(-45, 45))
				tx = math.clamp(rPos.X + math.cos(state.sweepAngle) * stepLen, minX, maxX)
				tz = math.clamp(rPos.Z + math.sin(state.sweepAngle) * stepLen, minZ, maxZ)
			end

			return Vector3.new(tx, position.Y, tz)
		end

		farmStep = function(options)
			if options.loot and not options.combatStep and not options.rbc then logger.stingerRoute("Paused (Loot)") end
			if tokenSys and tokenSys.dodgeMechshots and tokenSys.dodgeMechshots(options) then
				state.sweepTarget = nil
				nextMoveTime = nil
				return
			end
			if tracked and tracked.mechshots and next(tracked.mechshots) ~= nil and tokenSys and tokenSys.mergeMechshotsAvoid then
				local mergedAvoid = tokenSys.mergeMechshotsAvoid(options.avoid)
				if mergedAvoid ~= options.avoid then
					local optsCopy = {}
					for k, v in pairs(options) do
						optsCopy[k] = v
					end
					optsCopy.avoid = mergedAvoid
					options = optsCopy
				end
			end
			local handled, reason = collectTarget(options)
			if handled then
				state.sweepTarget = nil
				return
			end
			if (reason == "mechshot-dodge" or (tokenSys and tokenSys.isInMechshotDanger and tokenSys.isInMechshotDanger(getRootPart().Position, options.avoid))) and tokenSys and tokenSys.dodgeMechshots then
				tokenSys.dodgeMechshots(options)
				state.sweepTarget = nil
				nextMoveTime = nil
				return
			end
			-- Re-evaluate on the next heartbeat before starting a field sweep.
			if reason == "token-stalled" then return end

			if not options.ignoreflower then
				local nowC = os.clock()
				if state.sweepTarget and state.sweepField == currentFieldName and nextMoveTime and nowC < nextMoveTime then
					if distanceTo(state.sweepTarget, true) <= 6 or (options.avoid and isPathClear(state.sweepTarget, options.avoid, true, options.rbc)) then
						state.sweepTarget = nil
						nextMoveTime = nil
					else
						return
					end
				end

				if not nextMoveTime or nextMoveTime < nowC then
					local damage = logger.damage
					local diagnostic = damage and damage.on and damage.beginSearch(options) or nil
					local target = nil
					if not options.avoid and not options.range then
						local cand = nextSmoothSweepPoint(options)
						if cand and (options.loot or options.skipoverlap or not (cfg.autofarm.farmballoons2 or cfg.autofarm.farmmarks) or questTasks:check(cand)) then
							target = cand
						end
					end
					if not target then
						target = randomFieldPosition(options, nil, nil, diagnostic)
					end

					if not target or not options.loot and not options.skipoverlap and not (not cfg.autofarm.farmballoons2 and not cfg.autofarm.farmmarks or questTasks:check(target)) then
						logger.observe(target and "Waiting / Outside marks or balloons" or "Waiting / No field point", 0.24)
						if diagnostic then pcall(damage.finishSearch,diagnostic,target,target and "overlap" or "no-point") end
						state.sweepTarget = nil
						nextMoveTime = nowC + 0.2
					else
						local distance = distanceTo(target, true)

						if distance > 5 then
							local travelTime = distance / math.max(16, getHumanoid().WalkSpeed)
							local holdDur = math.clamp(travelTime * 0.90, 0.45, 2.2)
							state.sweepTarget = target
							nextMoveTime = nowC + holdDur
							logger.observe("Walk / Field sweep", holdDur, target)
							getHumanoid():MoveTo(target)
							logger.moveSource("Field", target, options.avoid)
							if diagnostic then pcall(damage.finishSearch,diagnostic,target,"move") end
						else
							logger.observe("Waiting / Already nearby", 0.24)
							if diagnostic then pcall(damage.finishSearch,diagnostic,target,"nearby") end
							state.sweepTarget = nil
							nextMoveTime = nowC + 0.2
						end
					end
				end
			end
		end

		walkPattern = function()
			logger.observe("Walk / Pattern", 3)
			local x = vector.X
			local z = vector.Z
			local pattern = patterns[cfg.autofarm.pattern]
			local startCorner = cfg.autofarm.patternstart == "Top Left" and 1 or cfg.autofarm.patternstart == "Top Right" and 2 or cfg.autofarm.patternstart == "Bottom Left" and 3 or cfg.autofarm.patternstart == "Bottom Right" and 4 or 5
			local target = startCorner == 1

			if target then
				local v138 = position.Z - z / 2 + pattern[4]
				target = Vector3.new(position.X - x / 2 + pattern[3], getRootPart().Position.Y, v138)
			end

			if not target then
				target = startCorner == 2

				if target then
					local v138 = position.Z - z / 2 + pattern[4]
					target = Vector3.new(position.X + x / 2 - pattern[3], getRootPart().Position.Y, v138)
				end
			end

			if not target then
				target = startCorner == 3

				if target then
					local v138 = position.Z + z / 2 - pattern[4]
					target = Vector3.new(position.X - x / 2 + pattern[3], getRootPart().Position.Y, v138)
				end
			end

			if not target then
				target = startCorner == 4

				if target then
					local v138 = position.Z + z / 2 - pattern[4]
					target = Vector3.new(position.X + x / 2 - pattern[3], getRootPart().Position.Y, v138)
				end
			end

			if not target then
				local v138 = position.Z - pattern[2]
				target = Vector3.new(position.X - pattern[1], getRootPart().Position.Y, v138)
			end

			local function applyMoves(moveString)
				local directions = string.match(moveString, "%a+") or ""
				local stepSize = (directions == "NW" or directions == "NE" or directions == "SW" or directions == "SE") and 5 or 10
				local stepCount = string.match(moveString, "%d+%.?%d*") or 1

				string.gsub(directions, ".", function(direction)
					if startCorner == 2 then
						target += Vector3.new((direction == "E" and -stepCount or direction == "W" and stepCount or 0) * stepSize, 0, (direction == "N" and -stepCount or direction == "S" and stepCount or 0) * stepSize)
					elseif startCorner ~= 3 then
						if startCorner ~= 4 then
							target += Vector3.new((direction == "E" and stepCount or direction == "W" and -stepCount or 0) * stepSize, 0, (direction == "N" and -stepCount or direction == "S" and stepCount or 0) * stepSize)
						else
							target += Vector3.new((direction == "E" and -stepCount or direction == "W" and stepCount or 0) * stepSize, 0, (direction == "N" and stepCount or direction == "S" and -stepCount or 0) * stepSize)
						end
					else
						target += Vector3.new((direction == "E" and stepCount or direction == "W" and -stepCount or 0) * stepSize, 0, (direction == "N" and stepCount or direction == "S" and -stepCount or 0) * stepSize)
					end
				end)

				return target
			end

			for i, move in ipairs(pattern) do
				if getHumanoid().Health == 0 then
					error("return", 0)
				elseif i ~= 1 then
					if i > 4 then
						walkTo(applyMoves(move), true, 0)
					end
				else
					walkTo(target, true, 0)
				end
			end
		end

		farmFor = function(options, maxCount, interval)
			local now = os.clock()
			local stepsDone = 0

			while stepsDone <= maxCount do
				if not RunService.Heartbeat:Wait() then
					break
				end

				if not ((interval or 1.2) < os.clock() - now) then
					if getHumanoid().Health == 0 then
						error("return", 0)
					end
				else
					stepsDone += 1
				end

				farmStep(options)
			end
		end

		setFacing = function(enabled)
			if not enabled or threads:Get("face") then
				if not enabled and not cfg.face.balloons and not cfg.face.gballoons and not cfg.face.bubbles and not cfg.face.gbubbles and not cfg.face.blooms and not cfg.face.center and not cfg.face.fires then
					threads:Cancel("face")
					state.stopdig = nil

					if not state.questgyro and state.gyro then
						state.gyro:Destroy()
						state.gyro = nil
					end
				end
			else
				threads:Add("face", function()
					while RunService.Heartbeat:Wait() do
						if not cfg.autofarm.enabled or not (not state.stop and not state.stopface) then
							if not state.questgyro and state.gyro then
								state.gyro:Destroy()
								state.gyro = nil
							else
								state.stopdig = nil
							end
						else
							local faceTarget = nil
							local field = getFieldAt(getRootPart().Position)

							if field then
								if cfg.face.bubbles then
									for k, bubble in pairs(tracked.bubbles) do
										if type(k) == "number" then
											k = bubble
										end

										if distanceTo(k.Position, true) > 6 then
											if getFieldAt(k.Position) == field then
												local distance = distanceTo(k.Position, true)

												if not faceTarget or faceTarget.d < distance then
													faceTarget = { d = distance, v = k }
												end
											end
										end
									end
								end

								if cfg.face.gbubbles then
									for k, bubble in pairs(tracked.bubbles) do
										if type(k) == "number" then
											k = bubble
										end

										if not ((k.Name ~= true or not k.Gold) and (k.Name == true or k.BrickColor.Name ~= "Fire Yellow") or not (not not (distanceTo(k.Position, true) > 6) and getFieldAt(k.Position) == field)) then
											local distance = distanceTo(k.Position, true)

											if not faceTarget or faceTarget.d < distance then
												faceTarget = { d = distance, v = k }
											end
										end
									end
								end

								if not (not cfg.face.balloons or not buffs["Tidal Surge"]) then
									for k in pairs(tracked.balloons) do
										if not (not k:FindFirstChild("BalloonBody") or not k:FindFirstChild("PlayerName") or k.PlayerName.Value ~= localPlayer.Name or not (not not (distanceTo(k.BalloonBody.Position, true) > 6) and getFieldAt(k.BalloonBody.Position) == field)) then
											local distance = distanceTo(k.BalloonBody.Position, true)

											if not faceTarget or faceTarget.d < distance then
												faceTarget = { d = distance, v = k.BalloonBody }
											end
										end
									end
								end

								if not (not cfg.face.gballoons or not buffs["Tidal Surge"]) then
									for k in pairs(tracked.balloons) do
										if not (not k:FindFirstChild("BalloonBody") or not k:FindFirstChild("PlayerName") or k.PlayerName.Value ~= localPlayer.Name) then
											if not (k.BalloonBody.BrickColor.Name ~= "Gold" or not (not not (distanceTo(k.BalloonBody.Position, true) > 6) and getFieldAt(k.BalloonBody.Position) == field)) then
												local distance = distanceTo(k.BalloonBody.Position, true)

												if not faceTarget or faceTarget.d < distance then
													faceTarget = { d = distance, v = k.BalloonBody }
												end
											end
										end
									end
								end

								if cfg.face.blooms then
									for k in pairs(tracked.blooms) do
										local Stem = k:FindFirstChild("Stem")

										if not (not Stem or not (not not (distanceTo(Stem.Position, true) > 6) and getFieldAt(Stem.Position) == field)) then
											local distance = distanceTo(Stem.Position, true)

											if not faceTarget or faceTarget.d < distance then
												faceTarget = { d = distance, v = Stem }
											end
										end
									end
								end

								if not cfg.face.fires or not cfg.face.refresh then
									if cfg.face.fires then
										for k, flame in pairs(tracked.flames) do
											local flameIsObject = type(flame) ~= "number"

											if flameIsObject then
												k = flame
											end

											if (not flameIsObject and not (not k:FindFirstChild("PF") or not (not not (k.PF.Size.Keypoints[1].Value > 1.4) and k.PF.Color.Keypoints[1].Value.G > 0.2)) or not (not flameIsObject or not (not not (k.Size > 1.4) and not k.Dark))) and getFieldAt(k.Position) == field then
												local distance = distanceTo(k.Position, true)

												if distance > 4 and (not faceTarget or distance < faceTarget.d) then
													faceTarget = { d = distance, v = k }
												end
											end
										end
									end
								else
									local stopdig = nil

									for k, flame in pairs(tracked.flames) do
										local flameIsObject = type(flame) ~= "number"

										if flameIsObject then
											k = flame
										end

										if not (not flameIsObject and not (not k:FindFirstChild("PF") or not (not not (k.PF.Size.Keypoints[1].Value > 1.4) and k.PF.Color.Keypoints[1].Value.G > 0.2))) then
											if not flameIsObject then
												continue
											end

											if not (not not (k.Size > 1.4) and not k.Dark) then
												continue
											end
										end

										if getFieldAt(k.Position) == field then
											local distance = distanceTo(k.Position, true)

											if not ((not flameIsObject or not (not not (k.T > 3) and distance < 30)) and not (not flameIsObject and not (not (os.clock() - flame < 3) or not (distance < 30)))) then
												stopdig = true
											end

											if (not flameIsObject or not (k.T < 3) or not (not not (distance > 4) and distance < 30)) and not (not flameIsObject and not not (os.clock() - flame > 3) and not not (distance > 4) and distance < 30) or not (not faceTarget or not faceTarget.flame or distance < faceTarget.d) then
												if distance > 4 and (not faceTarget or not faceTarget.flame and distance < faceTarget.d) then
													faceTarget = { d = distance, v = k }
												end
											else
												faceTarget = { flame = true, d = distance, v = k }
											end
										end
									end

									if not faceTarget or not faceTarget.flame then
										state.stopdig = stopdig
									else
										state.stopdig = nil
									end
								end

								if not faceTarget and not (not cfg.face.center or not (distanceTo(position, true) > 6)) then
									faceTarget = { v = field }
								end
							end

							if cfg.face.method ~= "BodyGyro" then
								if faceTarget then
									if UserInputService.MouseIcon ~= "rbxasset://textures/MouseLockedCursor.png" then
										input.prepareInput()
										input.pressKey(Enum.KeyCode.LeftShift)
									end

									local position2 = faceTarget.v.Position
									local currentCamera = workspace.CurrentCamera
									currentCamera.CFrame = CFrame.lookAt(currentCamera.CFrame.Position, Vector3.new(position2.X, currentCamera.CFrame.Position.Y - 30, position2.Z))
								end
							else
								local rootPart = getRootPart()
								local gyro = state.gyro

								if not gyro then
									gyro = Instance.new("BodyGyro")
									state.gyro = gyro
									gyro.D = 0
									gyro.P = 5000
									gyro.Parent = rootPart
								end

								if not faceTarget then
									gyro.MaxTorque = Vector3.new(0, 0, 0)
								else
									gyro.MaxTorque = Vector3.new(0, math.huge, 0)
									gyro.CFrame = CFrame.new(rootPart.Position, faceTarget.v.Position)
								end
							end
						end
					end
				end)
			end
		end
