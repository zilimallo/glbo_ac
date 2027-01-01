		useItems = function(useOptions)
			local cachedBoostMet = nil
			local function isBoostMet()
				if cachedBoostMet == nil then
					cachedBoostMet = (state and state.isMaterialBoostMet and state.isMaterialBoostMet()) == true
				end
				return cachedBoostMet
			end

			for _, materialName in ipairs({
				"Gumdrops",
				"Stinger",
				"Enzymes",
				"Glue",
				"Oil",
				"Snowflake",
				"Blue Extract",
				"Red Extract",
				"Jelly Beans",
				"Tropical Drink",
				"Purple Potion",
				"Super Smoothie",
			}) do
				if not useOptions.RBC then
					local materials2 = cfg.toys.materials2 and cfg.toys.materials2[materialName]

					if materialName=="Stinger" and cfg.toys.sawSync and not useOptions.Skip then
						tokenSys.syncSaw(materials2)
						continue
					end
					if not (materialName ~= "Stinger" or not useOptions.Starsaw and (useOptions.Skip or not cfg.toys.materials or not materials2 or not materials2[1] or not materials2[7] or (materials2[8] and not isBoostMet()) or not buffs["Pop Star Aura"] and not buffs["Scorching Star Aura"] and not buffs["Gummy Star Aura"])) then
						local ok = not cache.Materials[materialName]

						if not ok then
							local lastUsed = cache.Materials[materialName]
							ok = not not (os.time() - lastUsed > 10)
						end

						if ok then
							local hasStarsawIcon = nil

							for _, child in ipairs(state.passivesgrid:GetChildren()) do
								local BG = child:FindFirstChild("BG")
								local Icon = BG and BG:FindFirstChild("Icon")
								if Icon and (string.match(Icon.Image, "[?&]id=(%d+)") or string.match(Icon.Image, "(%d+)")) == "5101566678" then
									hasStarsawIcon = true
									break
								end
							end

							if not hasStarsawIcon or not inventory:Use(materialName, true) then
								continue
							end
							logger.log("Using material:", materialName)
							cache.Materials[materialName] = os.time()
							saveConfig(true)
							continue
						end
					end

					if not (materialName ~= "Gumdrops" or not useOptions.Gumdrops and not buffs.UnlimitedGumdrops) then
						if not cache.Materials[materialName] then
							if not inventory:Use(materialName, true) then
								continue
							end
							logger.log("Using material:", materialName)
							cache.Materials[materialName] = os.time()
							saveConfig(true)
							continue
						end

						local lastUsed = cache.Materials[materialName]

						if os.time() - lastUsed > 2.5 then
							if inventory:Use(materialName, true) then
								logger.log("Using material:", materialName)
								cache.Materials[materialName] = os.time()
								saveConfig(true)
							end

							continue
						end
					end

					if not (materialName ~= "Stinger" or not useOptions.Stingers) then
						if not cache.Materials[materialName] then
							if inventory:Use(materialName, true) then
								logger.log("Using material:", materialName)
								cache.Materials[materialName] = os.time()
								saveConfig(true)
							end

							continue
						end

						local lastUsed = cache.Materials[materialName]

						if os.time() - lastUsed > 29 then
							if inventory:Use(materialName, true) then
								logger.log("Using material:", materialName)
								cache.Materials[materialName] = os.time()
								saveConfig(true)
							end

							continue
						end
					end

					if not (materialName ~= "Enzymes" or not useOptions.Enzymes) then
						if not cache.Materials[materialName] then
							if inventory:Use(materialName, true) then
								logger.log("Using material:", materialName)
								cache.Materials[materialName] = os.time()
								saveConfig(true)
							end

							continue
						end

						local lastUsed = cache.Materials[materialName]

						if os.time() - lastUsed > 600 then
							if inventory:Use(materialName, true) then
								logger.log("Using material:", materialName)
								cache.Materials[materialName] = os.time()
								saveConfig(true)
							end

							continue
						end
					end

					if not (materialName ~= "Oil" or not useOptions.Oil) then
						if not cache.Materials[materialName] then
							if inventory:Use(materialName, true) then
								logger.log("Using material:", materialName)
								cache.Materials[materialName] = os.time()
								saveConfig(true)
							end

							continue
						end

						local lastUsed = cache.Materials[materialName]

						if os.time() - lastUsed > 600 then
							if inventory:Use(materialName, true) then
								logger.log("Using material:", materialName)
								cache.Materials[materialName] = os.time()
								saveConfig(true)
							end

							continue
						end
					end

					if not useOptions.Skip and not (not cfg.toys.materials or not materials2 or not materials2[1]) then
						-- Use When Boost gate: requires Auto Boosters ON + standing on Allowed Field with Boost >= Wanted Field Boost
						if materials2[8] and not isBoostMet() then
							continue
						end

						local intervalSecs = (materials2[2] or 15) * ((materialName == "Gumdrops" or materialName == "Stinger" or materialName == "Snowflake") and 1 or 60)
						local boostOnlyMode = materials2[8] and not materials2[3] and not materials2[4] and not materials2[5] and not materials2[6] and not (materialName == "Stinger" and materials2[7])

						if materials2[3] or boostOnlyMode then
							local cleanMat = string.gsub(materialName, " ", "")
							local lastUsed = cache.Materials[materialName]
							local readyToUse = (not lastUsed) or (intervalSecs < os.time() - lastUsed)
							if boostOnlyMode and not materials2[3] and buffs.Materials[cleanMat] then
								readyToUse = false
							end
							if readyToUse then
								if inventory:Use(materialName, true) then
									logger.log("Using material:", materialName)
									cache.Materials[materialName] = os.time()
									saveConfig(true)
								end
								continue
							end
						end

						if not buffs.Materials[string.gsub(materialName, " ", "")] and not ((not materials2[4] or not buffs["Pop Star Aura"]) and (not materials2[5] or not buffs["Scorching Star Aura"]) and (not materials2[6] or not buffs["Gummy Star Aura"])) then
							if not cache.Materials[materialName] then
								if inventory:Use(materialName, true) then
									logger.log("Using material:", materialName)
									cache.Materials[materialName] = os.time()
									saveConfig(true)
								end
							else
								local lastUsed = cache.Materials[materialName]

								if intervalSecs < os.time() - lastUsed then
									if inventory:Use(materialName, true) then
										logger.log("Using material:", materialName)
										cache.Materials[materialName] = os.time()
										saveConfig(true)
									end
								end
							end
						end
					end
				elseif useOptions.RBC then
					local rbcMaterial = cfg.rbc.materials[materialName]

					if not (materialName ~= "Stinger" or not rbcMaterial or not rbcMaterial[1] or not (not rbcMaterial[3] or not rbcMaterial[3][useOptions.Round])) then
						local allowedMobs, hasDisallowedMob

						if not cache.Materials[materialName] then
							allowedMobs = rbcMaterial[4]
							hasDisallowedMob = nil

							if allowedMobs then
								for k in pairs(useOptions.Mobs) do
									if not allowedMobs[k] then
										hasDisallowedMob = true
										break
									end
								end
							end

							if not hasDisallowedMob or not inventory:Use(materialName, true) then
								continue
							end
							logger.log("Using material:", materialName)
							cache.Materials[materialName] = os.time()
							saveConfig(true)
							continue
						end

						local lastUsed = cache.Materials[materialName]

						if (rbcMaterial[5] and 10 or 29) < os.time() - lastUsed then
							allowedMobs = rbcMaterial[4]
							hasDisallowedMob = nil

							if allowedMobs then
								for k in pairs(useOptions.Mobs) do
									if not allowedMobs[k] then
										hasDisallowedMob = true
										break
									end
								end
							end

							if not hasDisallowedMob or not inventory:Use(materialName, true) then
								continue
							end
							logger.log("Using material:", materialName)
							cache.Materials[materialName] = os.time()
							saveConfig(true)
							continue
						end
					end

					if useOptions.Field then
						if not (materialName ~= "Gumdrops" or not buffs.UnlimitedGumdrops) then
							if not cache.Materials[materialName] then
								if not inventory:Use(materialName, true) then
									continue
								end
								logger.log("Using material:", materialName)
								cache.Materials[materialName] = os.time()
								saveConfig(true)
								continue
							end

							local lastUsed = cache.Materials[materialName]

							if os.time() - lastUsed > 2.5 then
								if inventory:Use(materialName, true) then
									logger.log("Using material:", materialName)
									cache.Materials[materialName] = os.time()
									saveConfig(true)
								end

								continue
							end
						end

						if not (not useOptions.Field or materialName == "Stinger" or not rbcMaterial or not rbcMaterial[1] or not (not rbcMaterial[3] or not rbcMaterial[3][useOptions.Round])) then
							if not cache.Materials[materialName] then
								if inventory:Use(materialName, true) then
									logger.log("Using material:", materialName)
									cache.Materials[materialName] = os.time()
									saveConfig(true)
								end
							else
								local lastUsed = cache.Materials[materialName]

								if rbcMaterial[2] * ((materialName == "Gumdrops" or materialName == "Stinger" or materialName == "Snowflake") and 1 or 60) < os.time() - lastUsed then
									if inventory:Use(materialName, true) then
										logger.log("Using material:", materialName)
										cache.Materials[materialName] = os.time()
										saveConfig(true)
									end
								end
							end
						end
					end
				end
			end
		end

		doAntChallenge = function()
			local antChallenge = workspace.Toys["Ant Challenge"]
			if antChallenge.Busy.Value then
				return
			end

			if not inventory:Has({ ["Ant Pass"] = 1 }) then
				if not (not cfg.ant.antpass or not (state.bees >= 20)) then
					while true do
						local heartbeat

						if not toyUse.time["Ant Pass Dispenser"] then
							if not (not inventory:Has({ Ticket = 10, ["Ant Pass"] = "lessthan10" }, true) or not toyUse:Do("Ant Pass Dispenser")) then
								heartbeat = RunService.Heartbeat

								if heartbeat:Wait() then
									inventory.time["Ant Pass"] = nil
									inventory.time.Ticket = nil
									continue
								end
							end

							break
						end

						local antPassDispenser = toyUse.time["Ant Pass Dispenser"]

						if os.clock() - antPassDispenser > 300 then
							if not (not inventory:Has({ Ticket = 10, ["Ant Pass"] = "lessthan10" }, true) or not toyUse:Do("Ant Pass Dispenser")) then
								heartbeat = RunService.Heartbeat

								if heartbeat:Wait() then
									inventory.time["Ant Pass"] = nil
									inventory.time.Ticket = nil
									continue
								end
							end
						elseif not getTimer("Ant Pass Dispenser") then
							if not (not inventory:Has({ Ticket = 10, ["Ant Pass"] = "lessthan10" }, true) or not toyUse:Do("Ant Pass Dispenser")) then
								heartbeat = RunService.Heartbeat

								if heartbeat:Wait() then
									inventory.time["Ant Pass"] = nil
									inventory.time.Ticket = nil
									continue
								end
							end

							break
						else
							local now = os.time()

							if getTimer("Ant Pass Dispenser") < now then
								if not (not inventory:Has({ Ticket = 10, ["Ant Pass"] = "lessthan10" }, true) or not toyUse:Do("Ant Pass Dispenser")) then
									heartbeat = RunService.Heartbeat

									if heartbeat:Wait() then
										inventory.time["Ant Pass"] = nil
										inventory.time.Ticket = nil
										continue
									end
								end

								break
							end
						end

						break
					end
				end
			else
				reportStatus(3, "Ant Field")
				if logger.setTask then logger.setTask("Toy", "Ant Challenge") end
				logger.log("Doing Ant Challenge")

				if not (not cfg.combat.demonmask or not cfg.combat.dmwhitelist or not cfg.combat.dmwhitelist["Ant Challenge"]) then
					if not localPlayer.Character:FindFirstChild("Demon Mask") then
						equipAccessory("Demon Mask")
					end
				end

				goTo(antChallenge.Platform.Position, "Ant Challenge")
				task.wait(cfg.vars.tweenspeed > 20 and 6 or cfg.vars.tweenspeed > 10 and 4 or 2)
				if antChallenge.Busy.Value then
					return
				end
				secureCall(gameApi.Toys, localPlayer, antChallenge)
				local now = os.clock()

				while not buffs.AntChallenge and os.clock() - now < 4 do
					RunService.Heartbeat:Wait()
				end

				if not buffs.AntChallenge then
					logger.warn("Failed to activate Ant Challenge")
					inventory.time["Ant Pass"] = os.clock()
					return
				end

				local now2 = os.clock()
				local field = getFieldAt(getRootPart().Position)

				while (not field or field.Name ~= "Ant Field") and os.clock() - now2 < 2 do
					field = getFieldAt(getRootPart().Position)
					RunService.Heartbeat:Wait()
				end

				if not field or field.Name ~= "Ant Field" then
					logger.warn("Failed to activate Ant Challenge")
					inventory.time["Ant Pass"] = os.clock()
					return
				end

				setField("Ant Field")
				inventory.time["Ant Pass"] = os.clock()

				if not (not cfg.autofarm.autosprinkler or farmState.field == "Ant Field") then
					farmState:Place({ position })
					farmState.field = "Ant Field"
				end

				local mowerLane = nil
				local now3 = os.clock()

				threads:Add("Lawnmower", function()
					local wallLeft = antChallenge.Walls.WallLeft
					local wallRight = antChallenge.Walls.WallRight

					while antChallenge.Busy.Value do
						if wallLeft.Door1.BrickColor.Name == "Really red" or wallRight.Door1.BrickColor.Name == "Really red" then
							mowerLane = "front"
						elseif wallLeft.Door2.BrickColor.Name == "Really red" or wallRight.Door2.BrickColor.Name == "Really red" then
							mowerLane = "middle"
						end

						RunService.Heartbeat:Wait()
					end
				end)

				connections:Add("LawnmowerRemove", antChallenge.Obstacles.ChildRemoved:Connect(function()
					mowerLane = nil
				end))

				while not (not antChallenge.Busy.Value or not (os.clock() - now3 < 300)) do
					if not RunService.Heartbeat:Wait() then
						break
					end
					local antChallenge2 = cfg.combat.stingers and cfg.combat.wlstingers and cfg.combat.wlstingers["Ant Challenge"]
					local antChallenge3 = cfg.combat.starsaw and cfg.combat.wlstarsaw and cfg.combat.wlstarsaw["Ant Challenge"]

					logger.stingerRoute((antChallenge2 or antChallenge3) and "Combat" or "Combat (Off)")
					if not (not antChallenge2 and not antChallenge3) then
						useItems({ Skip = true, Stingers = antChallenge2, Starsaw = antChallenge3 })
					end

					local avoidMap = {}

					for k in pairs(tracked.mobs) do
						if not string.find(k.Name, "Ant") then
							if string.find(k.Name, "Giant Ant") then
								local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

								if HumanoidRootPart then
									avoidMap[HumanoidRootPart.Position] = 25
								end
							end
						else
							local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

							if HumanoidRootPart then
								avoidMap[HumanoidRootPart.Position] = 15
							end
						end
					end

					for k in pairs(tracked.antfire) do
						avoidMap[k.Position] = 8
					end

					for i = 20, 160, 20 do
						avoidMap[Vector3.new(i, 39, 612)] = 20
					end

					if mowerLane ~= "front" then
						if mowerLane == "middle" then
							for i = 20, 160, 20 do
								avoidMap[Vector3.new(i, 39, 593)] = 20
							end
						end
					else
						for i = 20, 160, 20 do
							avoidMap[Vector3.new(i, 39, 574)] = 20
						end
					end

					local farmOptions = { loot = true, avoid = avoidMap }

					if not collectTarget(farmOptions) and (not nextMoveTime or nextMoveTime < os.clock()) then
						local target = randomFieldPosition(farmOptions, true)

						if not target then
							nextMoveTime = os.clock() + 0.2
						else
							local distance = distanceTo(target, true)

							if distance > 5 then
								local travelTime = distance / getHumanoid().WalkSpeed
								nextMoveTime = os.clock() + (travelTime > 1 and 1 or travelTime)
								getHumanoid():MoveTo(target)
							else
								nextMoveTime = os.clock() + 0.2
							end
						end
					end
				end

				threads:Cancel("Lawnmower")
				connections:Cancel("LawnmowerRemove")
				inventory.time["Ant Pass"] = os.clock()
			end
		end

		windShrine = function(forcedItem, forcedAmount)
			if not getTimer("Wind Shrine") then
				local lastDonation = gameApi:Cache({ "SystemTimes", "WindShrine" })
				if not (not lastDonation or not (workspace:GetServerTimeNow() - lastDonation < 3600)) then
					setTimer("Wind Shrine", os.time() + (3600 - (workspace:GetServerTimeNow() - lastDonation)))
					return
				end
			end

			local ok = not getTimer("Wind Shrine")

			if not ok then
				local now = os.time()
				ok = getTimer("Wind Shrine") < now
			end

			if ok then
				local donateItem = forcedItem
				local shrineamount = forcedAmount
				local eggType = nil

				if not donateItem and cfg.combat.donatevials then
					shrineamount = inventory:Get("Cloud Vial")

					if not (not shrineamount or not (shrineamount >= 3)) then
						donateItem = "Cloud Vial"
					end
				end

				if not donateItem and cfg.toys.windshrine then
					shrineamount = inventory:Get(cfg.toys.shrineitem)

					if shrineamount then
						donateItem = cfg.toys.shrineitem
						shrineamount = cfg.toys.shrineamount
					end
				end

				if not donateItem then
					return
				end

				if not inventory.names then
					local eggTypes = secureCall(gameApi.EggTypes)
					inventory.names = {}

					for k, eggInfo in pairs(eggTypes) do
						inventory.names[k] = eggInfo.DisplayName

						if eggInfo.DisplayName == donateItem then
							eggType = k
						end
					end
				else
					for k, name in pairs(inventory.names) do
						if name == donateItem then
							eggType = k
							break
						end
					end
				end

				if not eggType then
					logger.warn("Failed to find egg type for", donateItem)
					setTimer("Wind Shrine", os.time() + 60)
					return
				end

				local position2 = workspace.NPCs["Wind Shrine"].Platform.Position
				reportStatus(3)
				logger.log("Donating x" .. shrineamount, donateItem)
				goTo(position2 + Vector3.new(0, 10, 0), "Wind Shrine")
				setTimer("Wind Shrine", os.time() + 3600)
				gameApi:Event("WindShrineDonation", eggType, shrineamount)
				task.wait(0.5)
				gameApi:Event("WindShrineTrigger")
				task.wait(0.5)

				farmFor({
					ignoreflower = true,
					ignorefield = true,
					ignoreprio = true,
					origin = position2,
					range = 50,
					loot2 = true,
					loot = true,
				}, 20)
			end
		end

		useBlender = function(recipe, count, speedUp, logPrefix, checkOnly, planned)
			local playerCache = gameApi:Cache()
			local blenderState = playerCache.BlenderState

			if blenderState then
				local recipeInfo = secureCall(gameApi.Blender, blenderState.Recipe)
				local floor = math.floor
				local clamp = math.clamp
				local baseElapsed = playerCache.PlaytimeAtLoad + (playerCache.OfflineProgressTime or 0)
				local loadTime = playerCache.LoadTime
				local startTime = blenderState.StartTime

				if not (blenderState.Count <= floor(clamp((baseElapsed + (workspace:GetServerTimeNow() - loadTime) - startTime) / (blenderState.Count * recipeInfo.Time), 0, 1) * blenderState.Count)) then
					local totalTime = blenderState.Count * recipeInfo.Time
					local baseElapsed2 = playerCache.PlaytimeAtLoad + (playerCache.OfflineProgressTime or 0)
					local loadTime2 = playerCache.LoadTime
					local startTime2 = blenderState.StartTime
					local remainingTime = totalTime - (baseElapsed2 + (workspace:GetServerTimeNow() - loadTime2) - startTime2)
					setTimer("Blender", os.time() + remainingTime)
					return
				end

				logger.log("Claiming x" .. blenderState.Count, blenderState.Recipe, "from Blender")
				goTo(workspace.Toys.Blender.Platform.Position, "Blender")
				gameApi:Event("BlenderCommand", "StopOrder")
				gameApi:CacheSet("BlenderState", nil)
				task.wait(1)
				error("return", 0)
			end

			if checkOnly then
				return
			end
			local recipeInfo = secureCall(gameApi.Blender, recipe)
			local requiredIngredients = {}
			local missingIngredients = {}

			for _, ingredient in ipairs(recipeInfo.Ingredients) do
				table.insert(requiredIngredients, { Category = ingredient.Category, Type = ingredient.Type, Amount = ingredient.Amount * count })
			end

			for _, requiredIngredient in ipairs(requiredIngredients) do
				if not secureCall(gameApi.ItemPackages.PlayerHas, requiredIngredient, playerCache) then
					table.insert(missingIngredients, requiredIngredient)
				end
			end

			if planned and #missingIngredients > 0 then return "Missing "..tostring(missingIngredients[1].Type) end
			for _, missingIngredient in ipairs(missingIngredients) do
				if cfg.toys.progblender then
					logger.log(logPrefix, "Crafting x" .. count, recipe)
					logger.log(logPrefix, "Missing x" .. missingIngredient.Amount, missingIngredient.Type)
				end

				if locations.blender[missingIngredient.Type] then
					useBlender(missingIngredient.Type, missingIngredient.Amount, speedUp, logPrefix)
				end

				setTimer("Blender", os.time() + 15)
				return
			end

			logger.log(logPrefix, "Crafting x" .. count, recipe)
			if type(planned)=="function" then remoteData.queue.phase="Travel to Blender" end
			goTo(workspace.Toys.Blender.Platform.Position, "Blender")
			if type(planned)=="function" then remoteData.queue.phase="Check arrival" end
			if type(planned) == "function" and (not planned() or gameApi:Cache().BlenderState) then return "Order changed" end
			if type(planned)=="function" then remoteData.queue.phase="Submit order" end
			local BlenderCommand = gameApi:Event("BlenderCommand", "PlaceOrder", { Recipe = recipe, Count = count })
if planned and not BlenderCommand then
	remoteData.queue.verifyAfter=nil
	setTimer("Blender",os.time()+12)
	return "Order not confirmed"
end
if BlenderCommand then
				if type(planned) == "function" then planned(true) end
				local craftTime = recipeInfo.Time * count
				setTimer("Blender", os.time() + craftTime)
				gameApi:CacheSet("BlenderState", BlenderCommand)

				if not (not speedUp or not cfg.toys.progblendertickets or not inventory:Has({ Ticket = count / recipeInfo.AutoCompletePerTicket })) then
					gameApi:Event("BlenderCommand", "SpeedUpOrder")
				end
			end
		end

		local function nectarCondenser(label)
			local selectedCount = 0

			if cfg.toys.nectars then
				for k in pairs(cfg.toys.nectars) do
					selectedCount += 1
				end
			end

			if selectedCount ~= 0 then
				if not inventory.time.condenser or inventory.time.condenser == 0 or inventory.time.condenser + 60 < os.clock() then
					inventory.time.condenser = os.clock()

					for k, nectarBuff in pairs(buffs.Nectar) do
						if nectarBuff.Size.Y.Scale > 0.5 and not (not cfg.toys.nectars[k] or not inventory:Has({ [k .. " Vial"] = "lessthan10" })) then
							logger.log("Condensing", k, "Nectar")
							goTo(workspace.Toys[label].Platform.Position, label)

							if not input:pressActivateButton() then
								logger.warn("Failed to activate", label)
								inventory.time[k .. " Viallessthan10"] = os.clock()
								continue
							end

							local activateButton = gameGui.ActivateButton
							local now = os.clock()

							while activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255) and os.clock() - now < 8 do
								RunService.Heartbeat:Wait()
							end

							if activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255) then
								inventory.time[k .. " Viallessthan10"] = os.clock()
								return
							end
							gameApi:Event("NectarCondenser", k)
							task.wait(0.5)
						end
					end
				end
			else
				controls["Auto Condenser"].Set(false)
				ui.Notify("Auto Nectar Condenser", "You must select at least one nectar")
			end
		end

		toyUse.messages = {
			["discover 3 mythic bee types"] = "Auto Meteor Shower",
			["discover 4 legendary bee types"] = "Auto Honeystorm",
			["discover 5 bee types"] = "Auto Wealth Clock",
			["discover 8 legendary bee types"] = "Auto Sprout Summoner",
			["an empty plate"] = "Auto Beesmas Feast",
			["the red bees are having trouble lighting the candles"] = "Auto Candles",
			["this gingerbread house is far from complete"] = "Auto Gingerbread House",
			["this art is missing something"] = "Auto Onett's Lid Art",
			["this strange thing is looking a little rusty"] = "Auto Samovar",
			["this mantle looks so barren without stockings on the hooks"] = "Auto Stockings",
			["the snow machine is missing some integral parts"] = "Auto Snow Machine",
			["this satellite dish isn't working"] = "Auto Gummy Beacon",
			["have 1 gifted bee"] = "Auto Royal Jelly Dispenser",
			["looks like you need a membership of some sort to play winter memory match"] = "Auto Winter Memory Match",
			["you need 100 snowflakes"] = "Auto Winter Memory Match",
			["is this unsightly scaffolding"] = "Auto Robo Party",
			["last year's snowbear is already complete"] = "Auto Snowbear",
			["earn 2 goo badges to use the glue dispenser"] = "Auto Glue Dispenser",
		}

		toyUse.beesmasLockedControls = {
			["Auto Beesmas Feast"] = true,
			["Auto Candles"] = true,
			["Auto Gingerbread House"] = true,
			["Auto Onett's Lid Art"] = true,
			["Auto Samovar"] = true,
			["Auto Stockings"] = true,
			["Auto Snow Machine"] = true,
			["Auto Gummy Beacon"] = true,
			["Auto Winter Memory Match"] = true,
			["Auto Robo Party"] = true,
			["Auto Snowbear"] = true,
		}

		toyUse.Do = function(toySelf, name, v141)
			local toyObject, position2, toyText, toyColor, text2, matchedKey, timeText, timeDigits, hours, minutes, strippedText, colonCount, seconds, now, ok2, ok3, activateButton, text, v155, v156, v157, v158, v159, v160, v161, v162, v163, now2, v164, now3, options, now4, v166, v167, v168, minigameLayer, now5, GuiGrid, v169, now6, now7, ok4, result, now8, ok5, result2

			if name == "Ant Pass Dispenser" or name == "Robo Pass Dispenser" then
				toyObject = workspace.Toys:FindFirstChild(name)
				if not toyObject or not toyObject:FindFirstChild("Platform") then
					toySelf.time[name] = os.clock()
					return
				end
				position2 = toyObject.Platform.Position
				if not ((name ~= "Free Ant Pass Dispenser" or not inventory:Has({ ["Ant Pass"] = 10 })) and (name ~= "Free Robo Pass Dispenser" or not inventory:Has({ ["Robo Pass"] = 10 }))) then
					toySelf.time[name] = os.clock()
					return
				end

				if name ~= "Free Ant Pass Dispenser" then
					if name == "Free Robo Pass Dispenser" then
						inventory.time["Robo Pass"] = nil
					end
				else
					inventory.time["Ant Pass"] = nil
				end

				if not getTimer(name) and not (name == "Ant Pass Dispenser" or name == "Robo Pass Dispenser" or name == "Blue Portal" or name == "Red Portal") then
					toyText, toyColor = secureCall(gameApi.ToysText, localPlayer, toyObject)
					if not toyText then
						setTimer(name, os.time() + 30)
						return
					end

					if toyColor == "Red" then
						text2 = string.gsub(string.gsub(string.lower(toyText), "%(%d+ royal jellies%)", ""), "%(rank", "")
						if string.find(text2, "this wreath looks frankly uninspired") then
							return "error"
						end

						if string.find(text2, "discover 5 blue bee types") then
							cfg.boosters.allowed["Blue Field Booster"] = nil
							controls.Boosters.Set(cfg.boosters.allowed)
							return
						end

						if string.find(text2, "discover 5 red bee types") then
							cfg.boosters.allowed["Red Field Booster"] = nil
							controls.Boosters.Set(cfg.boosters.allowed)
							return
						end

						if string.find(text2, "discover 20 bee types") then
							cfg.boosters.allowed["Field Booster"] = nil
							controls.Boosters.Set(cfg.boosters.allowed)
							return
						end

						if string.find(text2, "a gummy siege is in progress") then
							setTimer(name, os.time() + 300)
							return
						end

						if string.find(text2, "a meteor shower is in progress") then
							setTimer(name, os.time() + 180)
							return
						end

						if string.find(text2, "you need pollen") then
							setTimer(name, os.time() + 30)
							return
						end
						matchedKey = findMatch(toySelf.messages, text2, true)
						if matchedKey then
							local ctrlName = toySelf.messages[matchedKey]
							if toySelf.beesmasLockedControls and toySelf.beesmasLockedControls[ctrlName] then
								setTimer(name, os.time() + 600)
								toySelf.time[name] = os.clock()
								logger.log("Beesmas toy locked (recheck in 10m): " .. tostring(name))
								return
							end
							if controls[ctrlName] then
								controls[ctrlName].Set(false)
							end
							return
						end
						timeText = string.match(text2, "%(([^)]+)%)")
						if not timeText then
							logger.warn(text2, toyColor)
							return
						end
						timeDigits = string.gsub(timeText, "s", "")
						hours = nil
						minutes = nil
						strippedText, colonCount = string.gsub(timeDigits, ":", "")

						if colonCount ~= 2 then
							if colonCount ~= 1 then
								seconds = string.match(timeDigits, "%d+")
							else
								local parsedMinutes, parsedSeconds = string.match(timeDigits, "(%d+):(%d+)")
								minutes = parsedMinutes
								seconds = parsedSeconds
							end
						else
							local timeHours, timeMinutes, timeSeconds = string.match(timeDigits, "(%d+):(%d+):(%d+)")
							hours = timeHours
							minutes = timeMinutes
							seconds = timeSeconds
						end

						now = os.time()

						if hours then
							now += tonumber(hours) * 3600
						end

						if minutes then
							now += tonumber(minutes) * 60
						end

						if seconds then
							now += tonumber(seconds)
						end

						setTimer(name, now)
						return
					end
				end

				if v141 then
					return true
				end

				if not (name ~= "Honey Wreath" or not cfg.convert.autoHoneyMask or not cfg.beesmas.honeymaskforwreath) then
					local character = localPlayer.Character

					if not character:FindFirstChild("Honey Mask") then
						equipAccessory("Honey Mask")
					end
				end

				reportStatus(3)
				if logger.setTask then logger.setTask("Toy", tostring(name)) end
				logger.log("Doing", name)

				if name == "Glue Dispenser" then
					ok3 = nil

					for i = 1, 4 do
						ok3 = ok3 or pcall(handlers["Glue Dispenser"], position2)
					end

					if not ok3 then
						toySelf.time[name] = os.clock()
						return
					end
				elseif name ~= "Night Memory Match" or cfg.vars.movement ~= "Tween" then
					if name == "Night Memory Match" or name == "Free Royal Jelly Dispenser" then
						ok2 = nil

						for i = 1, 4 do
							ok2 = ok2 or pcall(goTo, position2, name)
						end

						if not ok2 then
							toySelf.time[name] = os.clock()
							return
						end
					else
						goTo(position2, name)
					end
				else
					goTo(position2 + Vector3.new(0, 10, 0), name)
				end

				if not input:pressActivateButton() then
					logger.warn("Failed to activate", name)
					toySelf.time[name] = os.clock()
				else
					activateButton = gameGui.ActivateButton

					if activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255) then
						text = string.lower(activateButton.TextBox.Text)
						if string.find(text, "this wreath looks frankly uninspired") then
							setTimer(name, nil)
							return "error"
						end

						if string.find(text, "discover 5 blue bee types") then
							cfg.boosters.allowed["Blue Field Booster"] = nil
							controls.Boosters.Set(cfg.boosters.allowed)
							setTimer(name, nil)
							return
						end

						if string.find(text, "discover 5 red bee types") then
							cfg.boosters.allowed["Red Field Booster"] = nil
							controls.Boosters.Set(cfg.boosters.allowed)
							setTimer(name, nil)
							return
						end

						if string.find(text, "discover 20 bee types") then
							cfg.boosters.allowed["Field Booster"] = nil
							controls.Boosters.Set(cfg.boosters.allowed)
							setTimer(name, nil)
							return
						end

						if string.find(text, "a gummy siege is in progress") then
							setTimer(name, os.time() + 300)
							return
						end

						if string.find(text, "a meteor shower is in progress") then
							setTimer(name, os.time() + 180)
							return
						end

						if string.find(text, "you need pollen") then
							setTimer(name, os.time() + 30)
							return
						end
						v155 = findMatch(toySelf.messages, text, true)

						if v155 then
							controls[toySelf.messages[v155]].Set(false)
							setTimer(name, nil)
							return
						end

						v156 = string.gsub(string.gsub(text, "%(%d+ royal jell", ""), "%(rank", "")
						v157 = string.match(v156, "%(([^)]+)%)")
						if not v157 then
							logger.warn(v156, color)
							return
						end
						v158 = string.gsub(v157, "s", "")
						v159 = nil
						v160 = nil
						v161, v162 = string.gsub(v158, ":", "")

						if v162 ~= 2 then
							if v162 ~= 1 then
								v163 = string.match(v158, "%d+")
							else
								local timeMinutes, timeSeconds = string.match(v158, "(%d+):(%d+)")
								v160 = timeMinutes
								v163 = timeSeconds
							end
						else
							local timeHours, timeMinutes, timeSeconds = string.match(v158, "(%d+):(%d+):(%d+)")
							v159 = timeHours
							v160 = timeMinutes
							v163 = timeSeconds
						end

						now2 = os.time()

						if v159 then
							now2 += tonumber(v159) * 3600
						end

						if v160 then
							now2 += tonumber(v160) * 60
						end

						if v163 then
							now2 += tonumber(v163)
						end

						setTimer(name, now2)
					else
						setTimer(name, nil)
						v164 = 0

						if not (name ~= "Sprout Summoner" or not cfg.sprouts.enabled) then
							for k in pairs(tracked.sprouts) do
								v164 += 1
							end
						end

						secureCall(gameApi.Toys, localPlayer, toyObject)
						now3 = os.clock()

						while not (activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255) or not (os.clock() - now3 < 2)) do
							RunService.Heartbeat:Wait()
						end

						if name == "Snowbear" or name == "Robo Party Cake" or name == "Robo Pass Dispenser" or name == "Ant Pass Dispenser" then
							return true
						end

						if name == "Honey Wreath" or name == "Beesmas Feast" or name == "Honeyday Candles" or name == "Samovar" or name == "Stockings" or name == "Onett's Lid Art" then
							options = {
								ignoreflower = true,
								ignorefield = true,
								ignoreprio = true,
								origin = position2,
								range = 25,
								loot2 = true,
								loot = true,
							}

							now4 = os.clock()
							state.stopfasttween = true

							while not pickTarget(options) and os.clock() - now4 < 4 do
								RunService.Heartbeat:Wait()
							end

							if name == "Stockings" then
								farmFor(options, 1)
								task.wait(0.2)
							end

							v166 = farmFor
							v167 = options
							v168 = name == "Beesmas Feast" and 10 or name == "Honeyday Candles" and 1
							v168 = v168 or name == "Samovar" and 16 or name == "Stockings" and 5 or 12
							v166(v167, v168)
							state.stopfasttween = nil
							if name == "Honey Wreath" then
								return true
							end
							elseif name == "Honeystorm" then
								now8 = os.clock()
								setField("Clover Field")
								local hadHoneyPrio = tokenPriority.sprout["1472135114"]
								tokenPriority.sprout["1472135114"] = true

								while os.clock() - now8 < 35 do
									local heartbeat = RunService.Heartbeat
									if not heartbeat:Wait() then
										break
									end

									ok5, result2 = pcall(function()
										goToField()
										farmStep({ loot = true, loot2 = true })
									end)

									if not ok5 and not (result2 == "return" or string.find(result2, "invalid key to 'next'", 1, true)) then
										task.wait()
										logger.warn(result2)
										task.wait(1)
									end
								end

								tokenPriority.sprout["1472135114"] = hadHoneyPrio
						elseif name ~= "Snow Machine" then
							if name ~= "Sprout Summoner" or not cfg.sprouts.enabled then
								if string.find(name, "Instant Converter") then
									task.wait(1)
									return true
								end

								if string.find(name, "Memory Match") then
									minigameLayer = gameGui.MinigameLayer
									now5 = os.clock()

									while os.clock() - now5 < 2 do
										if minigameLayer.Visible then
											for _, child in ipairs(minigameLayer:GetChildren()) do
												GuiGrid = child:FindFirstChild("GuiGrid")

												if not (not GuiGrid or child.Position.Y.Scale == 1 or not child:FindFirstChild("ChancesFrame") or child.ChancesFrame.CountLabel.Text == "0") then
													for _, child2 in ipairs(GuiGrid:GetChildren()) do
														if child2:FindFirstChild("MemoryMatchGuiSlot") then
															memoryMatch:Do(child, child2, child2:GetChildren())
															break
														end
													end
												end
											end
										end
									end
								elseif string.find(name, "Field Booster") then
									task.wait(1.5)
								elseif name ~= "Free Ant Pass Dispenser" then
									if name == "Free Robo Pass Dispenser" then
										inventory.time["Robo Pass"] = nil
									end
								else
									inventory.time["Ant Pass"] = nil
								end
							else
								v169 = function()
									local sproutCount = 0

									for k in pairs(tracked.sprouts) do
										sproutCount += 1
									end

									return sproutCount
								end

								now6 = os.clock()

								while v169() <= v164 and os.clock() - now6 < 2 do
									RunService.Heartbeat:Wait()
								end

								if v164 < v169() then
									error("return", 0)
								end
							end
						else
							now7 = os.clock()
							setField("Blue Flower Field")
							local hadSnowPrio = tokenPriority.sprout["6087969886"]
							tokenPriority.sprout["6087969886"] = true

							while os.clock() - now7 < 35 do
								local heartbeat = RunService.Heartbeat
								if not heartbeat:Wait() then
									break
								end

								ok4, result = pcall(function()
									goToField()
									farmStep({ loot = true })
								end)

								if not ok4 and not (result == "return" or string.find(result, "invalid key to 'next'", 1, true)) then
									task.wait()
									logger.warn(result)
									task.wait(1)
								end
							end

							if not hadSnowPrio and not (cfg.autofarm.prioritytokens and cfg.autofarm.prioritytokens.Snowflake) then
								tokenPriority.sprout["6087969886"] = nil
							end
						end
					end
				end

				if name == "Glue Dispenser" then
					getHumanoid().Health = 0
					localPlayer.CharacterAdded:Wait()
					task.wait(1)
				end

				return
			end

			local ok = not toySelf.time[name]

			if not ok then
				local lastUsedClock = toySelf.time[name]
				ok = not (os.clock() - lastUsedClock < 300)
			end

			if ok then
				if not getTimer(name) or not (os.time() < getTimer(name)) then
					toyObject = workspace.Toys:FindFirstChild(name)
					if not toyObject or not toyObject:FindFirstChild("Platform") then
						toySelf.time[name] = os.clock()
						return
					end
					position2 = toyObject.Platform.Position
					if not ((name ~= "Free Ant Pass Dispenser" or not inventory:Has({ ["Ant Pass"] = 10 })) and (name ~= "Free Robo Pass Dispenser" or not inventory:Has({ ["Robo Pass"] = 10 }))) then
						toySelf.time[name] = os.clock()
						return
					end

					if name ~= "Free Ant Pass Dispenser" then
						if name == "Free Robo Pass Dispenser" then
							inventory.time["Robo Pass"] = nil
						end
					else
						inventory.time["Ant Pass"] = nil
					end

					if not getTimer(name) and not (name == "Ant Pass Dispenser" or name == "Robo Pass Dispenser" or name == "Blue Portal" or name == "Red Portal") then
						toyText, toyColor = secureCall(gameApi.ToysText, localPlayer, toyObject)
						if not toyText then
							setTimer(name, os.time() + 30)
							return
						end

						if toyColor == "Red" then
							text2 = string.gsub(string.gsub(string.lower(toyText), "%(%d+ royal jellies%)", ""), "%(rank", "")
							if string.find(text2, "this wreath looks frankly uninspired") then
								return "error"
							end

							if string.find(text2, "discover 5 blue bee types") then
								cfg.boosters.allowed["Blue Field Booster"] = nil
								controls.Boosters.Set(cfg.boosters.allowed)
								return
							end

							if string.find(text2, "discover 5 red bee types") then
								cfg.boosters.allowed["Red Field Booster"] = nil
								controls.Boosters.Set(cfg.boosters.allowed)
								return
							end

							if string.find(text2, "discover 20 bee types") then
								cfg.boosters.allowed["Field Booster"] = nil
								controls.Boosters.Set(cfg.boosters.allowed)
								return
							end

							if string.find(text2, "a gummy siege is in progress") then
								setTimer(name, os.time() + 300)
								return
							end

							if string.find(text2, "a meteor shower is in progress") then
								setTimer(name, os.time() + 180)
								return
							end

							if string.find(text2, "you need pollen") then
								setTimer(name, os.time() + 30)
								return
							end
							matchedKey = findMatch(toySelf.messages, text2, true)
							if matchedKey then
								local ctrlName = toySelf.messages[matchedKey]
								if toySelf.beesmasLockedControls and toySelf.beesmasLockedControls[ctrlName] then
									setTimer(name, os.time() + 600)
									toySelf.time[name] = os.clock()
									logger.log("Beesmas toy locked (recheck in 10m): " .. tostring(name))
									return
								end
								if controls[ctrlName] then
									controls[ctrlName].Set(false)
								end
								return
							end
							timeText = string.match(text2, "%(([^)]+)%)")
							if not timeText then
								logger.warn(text2, toyColor)
								return
							end
							timeDigits = string.gsub(timeText, "s", "")
							hours = nil
							minutes = nil
							strippedText, colonCount = string.gsub(timeDigits, ":", "")

							if colonCount ~= 2 then
								if colonCount ~= 1 then
									seconds = string.match(timeDigits, "%d+")
								else
									minutes, seconds = string.match(timeDigits, "(%d+):(%d+)")
								end
							else
								hours, minutes, seconds = string.match(timeDigits, "(%d+):(%d+):(%d+)")
							end

							now = os.time()

							if hours then
								now += tonumber(hours) * 3600
							end

							if minutes then
								now += tonumber(minutes) * 60
							end

							if seconds then
								now += tonumber(seconds)
							end

							setTimer(name, now)
							return
						end
					end

					if v141 then
						return true
					end

					if not (name ~= "Honey Wreath" or not cfg.convert.autoHoneyMask or not cfg.beesmas.honeymaskforwreath) then
						if not localPlayer.Character:FindFirstChild("Honey Mask") then
							equipAccessory("Honey Mask")
						end
					end

					reportStatus(3)
					if logger.setTask then logger.setTask("Toy", tostring(name)) end
					logger.log("Doing", name)

					if name == "Glue Dispenser" then
						ok3 = nil

						for i = 1, 4 do
							ok3 = ok3 or pcall(handlers["Glue Dispenser"], position2)
						end

						if not ok3 then
							toySelf.time[name] = os.clock()
							return
						end
					elseif name ~= "Night Memory Match" or cfg.vars.movement ~= "Tween" then
						if name == "Night Memory Match" or name == "Free Royal Jelly Dispenser" then
							ok2 = nil

							for i = 1, 4 do
								ok2 = ok2 or pcall(goTo, position2, name)
							end

							if not ok2 then
								toySelf.time[name] = os.clock()
								return
							end
						else
							goTo(position2, name)
						end
					else
						goTo(position2 + Vector3.new(0, 10, 0), name)
					end

					if not input:pressActivateButton() then
						logger.warn("Failed to activate", name)
						toySelf.time[name] = os.clock()
					else
						activateButton = gameGui.ActivateButton

						if activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255) then
							text = string.lower(activateButton.TextBox.Text)
							if string.find(text, "this wreath looks frankly uninspired") then
								setTimer(name, nil)
								return "error"
							end

							if string.find(text, "discover 5 blue bee types") then
								cfg.boosters.allowed["Blue Field Booster"] = nil
								controls.Boosters.Set(cfg.boosters.allowed)
								setTimer(name, nil)
								return
							end

							if string.find(text, "discover 5 red bee types") then
								cfg.boosters.allowed["Red Field Booster"] = nil
								controls.Boosters.Set(cfg.boosters.allowed)
								setTimer(name, nil)
								return
							end

							if string.find(text, "discover 20 bee types") then
								cfg.boosters.allowed["Field Booster"] = nil
								controls.Boosters.Set(cfg.boosters.allowed)
								setTimer(name, nil)
								return
							end

							if string.find(text, "a gummy siege is in progress") then
								setTimer(name, os.time() + 300)
								return
							end

							if string.find(text, "a meteor shower is in progress") then
								setTimer(name, os.time() + 180)
								return
							end

							if string.find(text, "you need pollen") then
								setTimer(name, os.time() + 30)
								return
							end
							v155 = findMatch(toySelf.messages, text, true)

							if v155 then
								controls[toySelf.messages[v155]].Set(false)
								setTimer(name, nil)
								return
							end

							v156 = string.gsub(string.gsub(text, "%(%d+ royal jell", ""), "%(rank", "")
							v157 = string.match(v156, "%(([^)]+)%)")
							if not v157 then
								logger.warn(v156, tostring(activateButton.BackgroundColor3))
								return
							end
							v158 = string.gsub(v157, "s", "")
							v159 = nil
							v160 = nil
							v161, v162 = string.gsub(v158, ":", "")

							if v162 ~= 2 then
								if v162 ~= 1 then
									v163 = string.match(v158, "%d+")
								else
									v160, v163 = string.match(v158, "(%d+):(%d+)")
								end
							else
								v159, v160, v163 = string.match(v158, "(%d+):(%d+):(%d+)")
							end

							now2 = os.time()

							if v159 then
								now2 += tonumber(v159) * 3600
							end

							if v160 then
								now2 += tonumber(v160) * 60
							end

							if v163 then
								now2 += tonumber(v163)
							end

							setTimer(name, now2)
						else
							setTimer(name, nil)
							v164 = 0

							if not (name ~= "Sprout Summoner" or not cfg.sprouts.enabled) then
								for k in pairs(tracked.sprouts) do
									v164 += 1
								end
							end

							secureCall(gameApi.Toys, localPlayer, toyObject)
							now3 = os.clock()

							while not (activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255) or not (os.clock() - now3 < 2)) do
								RunService.Heartbeat:Wait()
							end

							if name == "Snowbear" or name == "Robo Party Cake" or name == "Robo Pass Dispenser" or name == "Ant Pass Dispenser" then
								return true
							end

							if name == "Honey Wreath" or name == "Beesmas Feast" or name == "Honeyday Candles" or name == "Samovar" or name == "Stockings" or name == "Onett's Lid Art" then
								options = {
									ignoreflower = true,
									ignorefield = true,
									ignoreprio = true,
									origin = position2,
									range = 25,
									loot2 = true,
									loot = true,
								}

								now4 = os.clock()
								state.stopfasttween = true

								while not pickTarget(options) and os.clock() - now4 < 4 do
									RunService.Heartbeat:Wait()
								end

								if name == "Stockings" then
									farmFor(options, 1)
									task.wait(0.2)
								end

								v166 = farmFor
								v167 = options
								v168 = name == "Beesmas Feast" and 10 or name == "Honeyday Candles" and 1
								v166(v167, v168 or name == "Samovar" and 16 or name == "Stockings" and 5 or 12)
								state.stopfasttween = nil
								if name == "Honey Wreath" then
									return true
								end
							elseif name == "Honeystorm" then
								now8 = os.clock()
								setField("Clover Field")
								local hadHoneyPrio = tokenPriority.sprout["1472135114"]
								tokenPriority.sprout["1472135114"] = true

								while os.clock() - now8 < 35 do
									if not RunService.Heartbeat:Wait() then
										break
									end

									ok5, result2 = pcall(function()
										goToField()
										farmStep({ loot = true, loot2 = true })
									end)

									if not ok5 and not (result2 == "return" or string.find(result2, "invalid key to 'next'", 1, true)) then
										task.wait()
										logger.warn(result2)
										task.wait(1)
									end
								end

								tokenPriority.sprout["1472135114"] = hadHoneyPrio
							elseif name ~= "Snow Machine" then
								if name ~= "Sprout Summoner" or not cfg.sprouts.enabled then
									if string.find(name, "Instant Converter") then
										task.wait(1)
										return true
									end

									if string.find(name, "Memory Match") then
										minigameLayer = gameGui.MinigameLayer
										now5 = os.clock()

										while os.clock() - now5 < 2 do
											if minigameLayer.Visible then
												for _, child in ipairs(minigameLayer:GetChildren()) do
													GuiGrid = child:FindFirstChild("GuiGrid")

													if not (not GuiGrid or child.Position.Y.Scale == 1 or not child:FindFirstChild("ChancesFrame") or child.ChancesFrame.CountLabel.Text == "0") then
														for _, child2 in ipairs(GuiGrid:GetChildren()) do
															if child2:FindFirstChild("MemoryMatchGuiSlot") then
																memoryMatch:Do(child, child2, child2:GetChildren())
																break
															end
														end
													end
												end
											end
										end
									elseif string.find(name, "Field Booster") then
										task.wait(1.5)
									elseif name ~= "Free Ant Pass Dispenser" then
										if name == "Free Robo Pass Dispenser" then
											inventory.time["Robo Pass"] = nil
										end
									else
										inventory.time["Ant Pass"] = nil
									end
								else
									v169 = function()
										local sproutCount = 0

										for k in pairs(tracked.sprouts) do
											sproutCount += 1
										end

										return sproutCount
									end

									now6 = os.clock()

									while v169() <= v164 and os.clock() - now6 < 2 do
										RunService.Heartbeat:Wait()
									end

									if v164 < v169() then
										error("return", 0)
									end
								end
							else
								now7 = os.clock()
								setField("Blue Flower Field")
								local hadSnowPrio = tokenPriority.sprout["6087969886"]
								tokenPriority.sprout["6087969886"] = true

								while os.clock() - now7 < 35 do
									if not RunService.Heartbeat:Wait() then
										break
									end

									ok4, result = pcall(function()
										goToField()
										farmStep({ loot = true })
									end)

									if not ok4 and not (result == "return" or string.find(result, "invalid key to 'next'", 1, true)) then
										task.wait()
										logger.warn(result)
										task.wait(1)
									end
								end

								if not hadSnowPrio and not (cfg.autofarm.prioritytokens and cfg.autofarm.prioritytokens.Snowflake) then
									tokenPriority.sprout["6087969886"] = nil
								end
							end
						end
					end

					if name == "Glue Dispenser" then
						getHumanoid().Health = 0
						localPlayer.CharacterAdded:Wait()
						task.wait(1)
					end

					return
				end
			end
		end

		useDispensers = function(v139)
			local value = localPlayer.CoreStats.Honey.Value
			local bees = state.bees

			if cfg.dispensers.honey then
				toyUse:Do("Honey Dispenser")
			end

			if bees >= 20 and cfg.dispensers.antpass then
				toyUse:Do("Free Ant Pass Dispenser")
			end

			if bees >= 20 and cfg.dispensers.glue then
				toyUse:Do("Glue Dispenser")
			end

			if state.beesmas and not (not cfg.beesmas.gummybeacon or not cfg.beesmas.gummybeacon2 or not cfg.vars.cannon and cfg.vars.movement ~= "Tween") then
				toyUse:Do("Gummy Beacon")
			end

			if not (not cfg.dispensers.royaljelly or not cfg.vars.cannon and cfg.vars.movement ~= "Tween") then
				toyUse:Do("Free Royal Jelly Dispenser")
			end

			if state.beesmas and cfg.beesmas.gingerbreadhouse then
				toyUse:Do("Gingerbread House")
			end

			local sqSynToy = (cfg.autoquest and cfg.autoquest.enabled and cfg.autoquest.stickers and questData and questData.stickerSynergy) or nil
			if cfg.toys.wealthclock or (sqSynToy and sqSynToy.needWealthClock) then
				toyUse:Do("Wealth Clock")
			end

			if state.beesmas and (cfg.beesmas.stockings or (sqSynToy and sqSynToy.needStockings)) then
				toyUse:Do("Stockings")
			end

			if cfg.toys.honeystorm then
				toyUse:Do("Honeystorm")
			end

			if state.beesmas and bees >= 15 and cfg.beesmas.snowmachine then
				toyUse:Do("Snow Machine")
			end

			if not (not cfg.dispensers.blueberry or not state.bluehq) then
				toyUse:Do("Blueberry Dispenser")
			end

			if state.beesmas and bees >= 15 and cfg.beesmas.beesmasfeast then
				toyUse:Do("Beesmas Feast")
			end

			if state.beesmas and bees >= 30 and cfg.beesmas.onettlidart then
				toyUse:Do("Onett's Lid Art")
			end

			if bees >= 25 and not (not cfg.toys.stickerprinter or not cfg.toys.printereggs) then
				local ok = not getTimer("Sticker Printer")

				if not ok then
					local now = os.time()
					ok = getTimer("Sticker Printer") < now
				end

				if ok then
					stickerPrinter("Sticker Printer")
				end
			end

			local questNeedsHidden = cfg.autoquest and cfg.autoquest.enabled and cfg.autoquest.stickers and questData and questData.stickerSynergy and questData.stickerSynergy.needHidden
			if cfg.toys.hiddenstickers or questNeedsHidden then
				if questNeedsHidden and workspace:FindFirstChild("HiddenStickers") then
					for _, child in ipairs(workspace.HiddenStickers:GetChildren()) do
						tracked.stickers[child] = true
					end
				end
				local b26s = state.beesmas26
				local nowS = os.clock()
				local closestSticker = nil

				for k in pairs(tracked.stickers) do
					if not k or not k.Parent then
						tracked.stickers[k] = nil
					elseif (k.Position - Vector3.new(96, 30, 595)).magnitude < 300 or k.Position.Z < -1000 or k.Position.Y > 450 then
						tracked.stickers[k] = nil
					elseif not (b26s and b26s.stickerCooldown[k] and b26s.stickerCooldown[k] > nowS) then
						local cd = k:FindFirstChildOfClass("ClickDetector")
						if cd and cd.MaxActivationDistance > 0 then
							local distance = distanceTo(k.Position)
							if not closestSticker or distance < closestSticker.d then
								closestSticker = { d = distance, v = k, cd = cd }
							end
						end
					end
				end

				if closestSticker then
					local stickerPart = closestSticker.v
					local cd = closestSticker.cd
					local maxClickDist = math.max(12, (cd.MaxActivationDistance or 32) - 1)
					logger.log("Collecting hidden sticker")

					-- Walk/Glide close enough to click (never bypass movement)
					if distanceTo(stickerPart.Position) > maxClickDist then
						pcall(goTo, stickerPart.Position, "Hidden Sticker")
					end

					if stickerPart.Parent and distanceTo(stickerPart.Position) <= maxClickDist + 4 then
						local now = os.clock()
						pcall(fireclickdetector, cd, 5)
						while stickerPart.Parent and (os.clock() - now < 2) do
							RunService.Heartbeat:Wait()
						end
						task.wait(0.5)
					end

					if not stickerPart.Parent then
						tracked.stickers[stickerPart] = nil
						if b26s then b26s.stickerCooldown[stickerPart] = nil end
						logger.log("Collected hidden sticker")
					else
						if b26s then
							b26s.stickerCooldown[stickerPart] = os.clock() + 900
						end
						logger.log("Skipped unreachable hidden sticker for 15m")
					end
					error("return", 0)
				end
			end

			if cfg.toys.hiddentreasures and state.beesmas26 then
				local b26 = state.beesmas26
				if b26.scanAllTreasures then
					b26.scanAllTreasures(false)
				end
				local nowT = os.clock()
				local closestTreasure = nil

				for inst in pairs(tracked.treasures) do
					if not inst or not inst.Parent or not b26.isTreasureVisible(inst) then
						tracked.treasures[inst] = nil
					elseif not b26.treasureCooldown[inst] or b26.treasureCooldown[inst] <= nowT then
						local pos = b26.getPos(inst)
						if pos and b26.isMainMapTreasurePos(pos) and b26.isTreasureGateOpen(pos) then
							local dist = distanceTo(pos)
							if not closestTreasure or dist < closestTreasure.d then
								closestTreasure = { d = dist, inst = inst, pos = pos }
							end
						end
					end
				end

				if closestTreasure then
					local inst = closestTreasure.inst
					local pos = closestTreasure.pos
					local info = b26.describeTreasure(inst)
					logger.log("Collecting hidden treasure: " .. tostring(info.name))

					-- Walk/Glide via pathfinder; only run local walk+jump approach if horizontally close AND within jumpable vertical range (avoids jumping on a roof 30+ st above a cave token)
					pcall(goTo, pos, "Treasure: " .. tostring(info.name))
					local rootT0 = getRootPart()
					if inst.Parent and b26.isTreasureVisible(inst) and rootT0 and distanceTo(pos, true) <= 28 and math.abs(pos.Y - rootT0.Position.Y) <= 14 then
						local gNavT = state.gliderNav
						local hum0 = getHumanoid()
						local prevAutoJumpT = hum0 and hum0.AutoJumpEnabled or false
						if hum0 then
							pcall(function() hum0.AutoJumpEnabled = false end)
						end
						local touchStart = os.clock()
						local lastTryPos = getRootPart() and getRootPart().Position or nil
						local lastProgAt = touchStart
						local lastJumpAt = 0
						while inst.Parent and b26.isTreasureVisible(inst) and not state.break1 and os.clock() - touchStart < 4.5 do
							local hum = getHumanoid()
							local root = getRootPart()
							if not hum or not root or hum.Health == 0 then
								break
							end
							if gNavT and gNavT.hasActiveGlider and gNavT.hasActiveGlider() then
								pcall(gNavT.setGliderState, false)
							end
							hum:MoveTo(pos)
							local cur = root.Position
							local nowA = os.clock()
							if lastTryPos and (cur - lastTryPos).Magnitude >= 0.8 then
								lastTryPos = cur
								lastProgAt = nowA
							end
							local needHop = (pos.Y > cur.Y + 1.5 and distanceTo(pos, true) <= 18) or (nowA - lastProgAt >= 0.35)
							if needHop and (nowA - lastJumpAt >= 0.55) then
								lastJumpAt = nowA
								disableJumpRequests()
							end
							RunService.Heartbeat:Wait()
						end
						if hum0 and hum0.Parent then
							pcall(function() hum0.AutoJumpEnabled = prevAutoJumpT end)
						end
					end

					if not inst.Parent or not b26.isTreasureVisible(inst) then
						tracked.treasures[inst] = nil
						b26.treasureTries[inst] = nil
						b26.treasureCooldown[inst] = nil
						logger.log("Collected hidden treasure: " .. tostring(info.name))
					else
						local tries = (b26.treasureTries[inst] or 0) + 1
						b26.treasureTries[inst] = tries
						if tries >= 2 then
							b26.treasureCooldown[inst] = os.clock() + 900
							b26.treasureTries[inst] = 0
							logger.log("Skipped unreachable treasure for 15m: " .. tostring(info.name))
						else
							b26.treasureCooldown[inst] = os.clock() + 20
						end
					end
					error("return", 0)
				end
			end

			if bees >= 30 and not (not cfg.memorymatch.night and v139 ~= "Match" or not (not not (value > 5000000) and (Lighting.ClockTime >= 19 or not not (Lighting.ClockTime <= 5)) and (cfg.vars.movement == "Tween" or not not (getHumanoid().WalkSpeed <= 50)))) then
				toyUse:Do("Night Memory Match")
			end

			if bees >= 30 and cfg.dispensers.robopass then
				toyUse:Do("Free Robo Pass Dispenser")
			end

			if bees >= 10 and not (not cfg.memorymatch.basic and v139 ~= "Match" or not (value > 25000)) then
				toyUse:Do("Memory Match")
			end

			if bees >= 10 and cfg.dispensers.treat then
				toyUse:Do("Treat Dispenser")
			end

			if state.beesmas and bees >= 15 and cfg.beesmas.samovar then
				toyUse:Do("Samovar")
			end

			if bees >= 15 and not (not cfg.misc.bqbuy and not cfg.misc.bqdel2) then
				if not (not cfg.misc.bqbuy or not (not toyUse.time.BQShop or toyUse.time.BQShop < os.clock())) then
					local buyConfigCount = 0

					if cfg.misc.bqbuyconf then
						for k in pairs(cfg.misc.bqbuyconf) do
							buyConfigCount += 1
						end
					end

					if buyConfigCount ~= 0 then
						local value2 = localPlayer.CoreStats.Honey.Value
						local playerCache = gameApi:Cache()

						for k, shopTool in pairs(secureCall(gameApi.CyclingShopTools.GetCache)) do
							local buyConfig = cfg.misc.bqbuyconf[shopTool.DisplayName]
							local canAfford = true

							if string.match(k, "%d+") == "1" then
								local nextUpdate = shopTool.NextUpdate
								toyUse.time.BQShop = os.clock() + nextUpdate - workspace:GetServerTimeNow()
							end

							if not (not buyConfig or not buyConfig[1] or not (shopTool.CycleCount < shopTool.CycleLimit) or not (buyConfig[2] < shopTool.Packs[1].Quality * 5)) then
								local dapperslots = cfg.misc.dapperslots

								if tonumber(string.match(k, "%d+")) <= dapperslots then
									for _, costEntry in ipairs(shopTool.Cost) do
										if not ((costEntry.Category ~= "Honey" or not (value2 < costEntry.Amount)) and (costEntry.Category == "Honey" or secureCall(gameApi.ItemPackages.PlayerHas, costEntry, playerCache))) then
											canAfford = false
											break
										end
									end

									if not (not canAfford or not shopTool.Requirements) then
										for _, requirement in ipairs(shopTool.Requirements) do
											if not secureCall(gameApi.StatReqs, playerCache, requirement) then
												canAfford = false
												break
											end
										end
									end

									if canAfford then
										logger.log("Buying", shopTool.DisplayName, "from Dapper Bear Shop")
										goTo(Vector3.new(504, 139, -366), "Dapper Bear")
										task.wait(0.25)

										if not gameApi:Event("ItemPackageEvent", "Purchase", { Type = k, Category = "Bundle", Amount = 1 }) then
											logger.warn("Failed to buy", shopTool.DisplayName)
										else
											logger.log("Purchased", shopTool.DisplayName, "with", math.round(shopTool.Packs[1].Quality * 5 * 100) / 100, "potential")
											playerCache = gameApi:CacheUpdate()
										end
									end
								end
							end
						end
					else
						controls["Auto Beequips"].Set(false)
						ui.Notify("Auto Beequips", "No beequips selected")
					end
				end

				if cfg.misc.bqdel2 then
					local ok2 = not toyUse.time.BQDel

					if not ok2 then
						local bqDel = toyUse.time.BQDel
						ok2 = not not (os.clock() - bqDel > 60)
					end

					if ok2 then
						local deleteConfigCount = 0

						if cfg.misc.bqdelconf then
							for k in pairs(cfg.misc.bqdelconf) do
								deleteConfigCount += 1
							end
						end

						if deleteConfigCount ~= 0 then
							toyUse.time.BQDel = os.clock()
							local Beequips = gameApi:Cache("Beequips")

							for _, storageName in ipairs({ "Storage", "Inbox" }) do
								for _, beequip in ipairs(Beequips[storageName]) do
									local beequipTypeDef = secureCall(beequip.GetTypeDef, beequip)
									local deleteConfig = cfg.misc.bqdelconf[beequipTypeDef.DisplayName]
									local potential = beequip.Q * 5

									if not (not deleteConfig or not deleteConfig[1]) then
										if not deleteConfig[3] then
											local minPotential = deleteConfig[2]
											if not (math.floor(potential) < minPotential) then
												continue
											end
										end

										logger.log("Discarding", beequipTypeDef.DisplayName, "with", math.round(potential * 10) / 10, "potential")
										gameApi:Event("BeequipEvent", "Discard", { BeequipIDs = beequip.IDs })
										task.wait(0.25)
									end
								end
							end
						else
							controls["Auto BQ Delete"].Set(false)
							ui.Notify("Auto Beequips", "No beequips to delete selected")
						end
					end
				end
			end

			if state.beesmas and bees >= 15 and cfg.beesmas.wintermm then
				toyUse:Do("Winter Memory Match")
			end

			if bees >= 15 and not (not cfg.toys.stickerstacker or buffs["Sticker Stacker"]) then
				local ok3 = not toyUse.time["Sticker Stacker"]

				if not ok3 then
					local stickerStacker = toyUse.time["Sticker Stacker"]
					ok3 = not not (os.clock() - stickerStacker > 60)
				end

				if ok3 then
					useToyTimed("Sticker Stack")
				end
			end

			if cfg.toys.discardstickers then
				local ok4 = not inventory.time.discardstickers

				if not ok4 then
					local discardstickers = inventory.time.discardstickers
					ok4 = not not (os.clock() - discardstickers > 120)
				end

				if ok4 then
					discardStickers()
				end
			end

			if bees >= 15 and not (not cfg.memorymatch.mega and v139 ~= "Match" or not (value > 500000)) then
				toyUse:Do("Mega Memory Match")
			end

			if state.beesmas and bees >= 15 and not (not cfg.beesmas.candles or not state.redhq) then
				toyUse:Do("Honeyday Candles")
			end

			if bees >= 15 and not (not cfg.dispensers.strawberry or not state.redhq) then
				toyUse:Do("Strawberry Dispenser")
			end

			if bees >= 15 and cfg.toys.sproutsummoner then
				toyUse:Do("Sprout Summoner")
			end

			if not (bees ~= 35 or not cfg.toys.nectarcondenser) then
				nectarCondenser("Nectar Condenser")
			end

			if not (bees ~= 35 or not cfg.memorymatch.extreme and v139 ~= "Match" or not (value > 25000000)) then
				toyUse:Do("Extreme Memory Match")
			end

			if not (bees ~= 35 or not cfg.toys.windshrine and not cfg.combat.donatevials) then
				windShrine()
			end

			if not (bees ~= 35 or not cfg.dispensers.coconut or not mobCooldown(monsterSpawners.CoconutCrab)) then
				toyUse:Do("Coconut Dispenser")
			end

			if bees >= 15 and not (not cfg.toys.meteor or not cfg.vars.cannon and cfg.vars.movement ~= "Tween") then
				toyUse:Do("Mythic Meteor Shower")
			end
		end
