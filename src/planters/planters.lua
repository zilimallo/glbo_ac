		findPlanter = function(planterName)
			for _, planter in ipairs(tracked.planters) do
				if planter.name ~= planterName then
					continue
				end
				return planter
			end
		end

		local function harvestPlanter(planterData)
			reportStatus(3)
			if logger.setTask then logger.setTask("Planter", "Harvest " .. tostring(planterData.name) .. " @ " .. tostring(planterData.field)) end
			logger.log("Harvesting", planterData.name, "in", planterData.field)
			setField(planterData.field)
			goToField()
			walkTo(planterData.position, true, 5)
			local planterTypesMod = secureCall(require, ReplicatedStorage.PlanterTypes)
			local planterTypes, actorID = secureCall(planterTypesMod.GetTypes)

			for _, localPlanter in pairs(debug.getupvalue(gameApi.LocalPlanters, 1)) do
				if localPlanter.IsMine then
					if planterTypes[localPlanter.Type].DisplayName == planterData.name then
						actorID = localPlanter.ActorID
						break
					end
				end
			end

			if not actorID then
				logger.warn("Failed to find planter ID for", planterData.name)
				error("return", 0)
			end

			for i = 1, 2 do
				if findPlanter(planterData.name) then
					input:pressActivateButton()
					gameApi:Event("PlanterModelCollect", actorID)
					local now = os.clock()

					while not (not findPlanter(planterData.name) or not (os.clock() - now < 2)) do
						RunService.Heartbeat:Wait()
					end
				end
			end

			if findPlanter(planterData.name) then
				logger.warn("Failed to harvest", planterData.name)
				error("return", 0)
			end

			local stats = discord.stats
			stats["Total Planters"] = stats["Total Planters"] + 1
			farmFor({ loot = true }, planterData.name == "The Planter Of Plenty" and 50 or 40, 4)
		end

		local function plantMonthly(planterName, fieldName, suffix)
			local ok = not inventory.time[planterName]

			if not ok then
				local plantedTime = inventory.time[planterName]
				ok = not not (os.clock() - plantedTime > 30)
			end

			if ok then
				reportStatus(3)
				if logger.setTask then logger.setTask("Planter", "Plant " .. tostring(planterName) .. " @ " .. tostring(fieldName)) end
				logger.log("Planting", planterName, "in", fieldName, suffix and "(" .. suffix .. ")" or "")
				setField(fieldName)
				goToField()
				walkTo(position, true)

				if inventory:Use(planterName) then
					local now = os.clock()

					while not findPlanter(planterName) and os.clock() - now < 2 do
						RunService.Heartbeat:Wait()
					end

					return true
				end
			end
		end

		local function pickPlanterField(candidateFields, planterName)
			local bestGrowth = 0
			local bestPlanter = nil
			local bestField = nil
			local allowedplanters = cfg.autoquest.allowedplanters

			if not (not candidateFields or not planterName or not inventory.planters[planterName]) then
				for _, candidateField in ipairs(candidateFields) do
					if availableFields[candidateField] then
						local growth = planterInfo.planters[planterName].GrowthFields[candidateField] or 0

						if bestGrowth < growth then
							local occupied = nil

							for _, planter in ipairs(tracked.planters) do
								if planter.field == candidateField then
									occupied = true
									break
								end
							end

							if not occupied then
								bestGrowth = growth
								bestPlanter = planterName
								bestField = candidateField
							end
						end
					end
				end
			elseif not planterName or not inventory.planters[planterName] then
				if not candidateFields then
					for k in pairs(availableFields) do
						local occupied = nil

						for _, planter in ipairs(tracked.planters) do
							if planter.field == k then
								occupied = true
								break
							end
						end

						if not occupied then
							for k2, planter in pairs(planterInfo.planters) do
								if not (not allowedplanters[k2] or not (not findPlanter(k2) and inventory.planters[k2])) then
									local growth = planter.GrowthFields[k] or 0

									if bestGrowth < growth then
										bestGrowth = growth
										bestPlanter = k2
										bestField = k
									end
								end
							end
						end
					end
				else
					for _, candidateField in ipairs(candidateFields) do
						if availableFields[candidateField] then
							local occupied = nil

							for _, planter in ipairs(tracked.planters) do
								if planter.field == candidateField then
									occupied = true
									break
								end
							end

							if not occupied then
								for k, planter in pairs(planterInfo.planters) do
									if not (not allowedplanters[k] or not (not findPlanter(k) and inventory.planters[k])) then
										local growth = planter.GrowthFields[candidateField] or 0

										if bestGrowth < growth then
											bestGrowth = growth
											bestPlanter = k
											bestField = candidateField
										end
									end
								end
							end
						end
					end
				end
			else
				for k in pairs(availableFields) do
					local growth = planterInfo.planters[planterName].GrowthFields[k] or 0

					if bestGrowth < growth then
						local occupied = nil

						for _, planter in ipairs(tracked.planters) do
							if planter.field == k then
								occupied = true
								break
							end
						end

						if not occupied then
							bestGrowth = growth
							bestPlanter = planterName
							bestField = k
						end
					end
				end
			end

			return bestPlanter, bestField
		end

		planterRewards = function()
			local autoPlantersOn = cfg.planters and cfg.planters.enabled == true
			local busyPlanters = {}
			local lastcycle = nil

			if autoPlantersOn and not (not cfg.planters.rewards.enabled or cfg.planters.rewards.smoothie) then
				local rewards = cfg.planters.rewards
				local selectedCount = 0

				if not (not rewards.swirledwax or not rewards.swirledwaxp) then
					for k in pairs(rewards.swirledwaxp) do
						selectedCount += 1
					end
				end

				if not (not rewards.causticwax or not rewards.causticwaxp) then
					for k in pairs(rewards.causticwaxp) do
						selectedCount += 1
					end
				end

				if selectedCount == 0 then
					controls["Auto Monthly Rewards"].Set(false)
					ui.Notify("Auto Monthly Rewards", "You must select at least one planter")
				end
			end

			if autoPlantersOn and cfg.planters.method == "Nectar" then
				local nectar = cfg.planters.nectar
				local selectedCount = 0

				if nectar.allowedplanters then
					for k in pairs(nectar.allowedplanters) do
						selectedCount += 1
					end
				end

				if selectedCount == 0 then
					controls["Auto Planters"].Set(false)
					ui.Notify("Auto Planters", "You must select at least one planter")
					return
				end

				if not nectar.comforting and not nectar.motivating and not nectar.satisfying and not nectar.refreshing and not nectar.invigorating then
					controls["Auto Planters"].Set(false)
					ui.Notify("Auto Planters", "You must select at least one nectar type")
					return
				end

				if not nectar.harvestatpercentage and not nectar.harvestaftertime then
					controls["Auto Planters"].Set(false)
					ui.Notify("Auto Planters", "You must select a harvest condition")
					return
				end
			end

			if autoPlantersOn and cfg.planters.method == "Cycles" then
				local cycles = cfg.planters.cycles

				if not cycles.lastcycle or not cycles.started then
					lastcycle = 1
				else
					local cycleCfg = cycles["cycle" .. cycles.lastcycle]

					if not cycleCfg.harvestatpercentage and not cycleCfg.harvestaftertime then
						ui.Notify("Auto Planters", "You must select a harvest condition")
						controls["Auto Planters"].Set(false)
						return
					end

					local ok = not cycleCfg.harvestaftertime

					if not ok then
						local started = cycles.started
						ok = not (cycleCfg.timetoharvest * 3600 < os.time() - started)
					end

					if ok then
						if cycleCfg.harvestatpercentage then
							local anyBelowThreshold = nil

							for _, planter in ipairs(tracked.planters) do
								if planter.percent.Value * 100 < cycleCfg.harvestat then
									anyBelowThreshold = true
									break
								end
							end

							if not anyBelowThreshold and cycles.lastcycle == 5 then
								lastcycle = 1
							elseif not anyBelowThreshold then
								lastcycle = cycles.lastcycle + 1
							end
						end
					elseif cycles.lastcycle ~= 5 then
						lastcycle = cycles.lastcycle + 1
					else
						lastcycle = 1
					end
				end

				if lastcycle then
					local emptyCount = 0
					local nextCycle = cycles["cycle" .. lastcycle]

					for i = 1, 3 do
						if nextCycle["planter" .. i].planter == "None" then
							emptyCount += 1
						end
					end

					if not (emptyCount ~= 3 or lastcycle ~= 1) then
						controls["Auto Planters"].Set(false)
						ui.Notify("Auto Planters", "You must select at least one planter\nfor cycle 1")
						return
					end

					if emptyCount == 3 then
						cycles.lastcycle = lastcycle
						saveConfig()
						planterRewards()
						return
					end

					if not nextCycle.harvestatpercentage and not nextCycle.harvestaftertime then
						ui.Notify("Auto Planters", "You must select a harvest condition")
						controls["Auto Planters"].Set(false)
						return
					end
				end
			end

			if autoPlantersOn and cfg.planters.method == "Manual" then
				local anyHarvest = false
				local anyPlant = false

				for i = 1, 3 do
					local slotCfg = cfg.planters.manual["planter" .. i]

					if slotCfg.plant then
						anyPlant = true
					end

					if not slotCfg.harvest then
						continue
					end

					if not (not slotCfg.harvestatpercentage and not slotCfg.harvestaftertime) then
						anyHarvest = true
						continue
					end
					controls["Auto Harvest" .. i].Set(false)
					ui.Notify("Auto Planters", "You must select a harvest condition")
					return
				end

				if not anyHarvest then
					controls["Auto Planters"].Set(false)
					ui.Notify("Auto Planters", "You must enable at least one planter to harvest")
					return
				end

				if not anyPlant then
					controls["Auto Planters"].Set(false)
					ui.Notify("Auto Planters", "You must enable at least one planter to plant")
					return
				end
			end

			if not (not cfg.autoquest.enabled or not cfg.autoquest.planters) then
				local allowedplanters = cfg.autoquest.allowedplanters
				local allowedCount = 0

				if allowedplanters then
					for k in pairs(allowedplanters) do
						allowedCount += 1
					end
				end

				if allowedCount == 0 then
					controls["Auto Quest Planters"].Set(false)
					ui.Notify("Auto Quest Planters", "You must select at least one planter")
					return
				end
			end

			if autoPlantersOn and cfg.planters.rewards.enabled then
				for i = #tracked.planters, 1, -1 do
					local trackedPlanter = tracked.planters[i]
					local swirledInfo = planterInfo.swirled[trackedPlanter.name]
					local causticInfo = planterInfo.caustic[trackedPlanter.name]

					if not (not swirledInfo and not causticInfo) then
						local waxType = swirledInfo and swirledInfo.field == trackedPlanter.field and "swirled" or causticInfo and causticInfo.field == trackedPlanter.field and "caustic"

						if not waxType or trackedPlanter.percent.Value ~= 1 then
							if waxType then
								busyPlanters[trackedPlanter.name] = true
							end
						else
							local lastHarvestTime = planterInfo.timers[waxType]
							lastHarvestTime = lastHarvestTime and lastHarvestTime[trackedPlanter.name]

							if lastHarvestTime then
								if not (planterInfo[waxType][trackedPlanter.name].cooldown < os.time() - lastHarvestTime) then
									continue
								end
							end

							if not planterInfo.timers[waxType] then
								planterInfo.timers[waxType] = {}
							end

							planterInfo.timers[waxType][trackedPlanter.name] = os.time()
							writefile("atlasplanters-" .. localPlayer.Name .. ".json", HttpService:JSONEncode(planterInfo.timers))
							harvestPlanter(trackedPlanter)
						end
					end
				end
			end

			if not (not cfg.autoquest.enabled or not cfg.autoquest.planters) then
				local ok2 = not planterInfo.data

				if not ok2 then
					local time = planterInfo.time
					ok2 = not not (os.clock() - time > 5)
				end

				if ok2 then
					local autoquest = cfg.autoquest
					local questCache = gameApi:Cache()
					local data = {}

					for _, activeQuest in ipairs(questCache.Quests.Active) do
						local quest = secureCall(gameApi.Quests.Get, nil, activeQuest.Name)

						if not (not quest or not (not quest.Hidden and not ((not autoquest.xmas or quest.Theme ~= "Xmas") and quest.Theme == "Xmas"))) then
							local npc = quest.NPC

							if not (not npc or (npc ~= "Black Bear" or not (not quest.Repeatable and autoquest.blackbear)) and (npc ~= "Mother Bear" or not autoquest.motherbear) and (npc ~= "Panda Bear" or not autoquest.pandabear) and (npc ~= "Science Bear" or not autoquest.sciencebear) and (npc ~= "Dapper Bear" or not autoquest.dapperbear) and (npc ~= "Onett" or not autoquest.onett) and (npc ~= "Spirit Bear" or not autoquest.spiritbear) and (npc ~= "Black Bear" or not quest.Repeatable or not autoquest.blackbear2) and (npc ~= "Brown Bear" or not autoquest.brownbear) and (npc ~= "Bucko Bee" or not autoquest.buckobee) and (npc ~= "Riley Bee" or not autoquest.rileybee) and (npc ~= "Honey Bee" or not autoquest.honeybee) and (npc ~= "Polar Bear" or not autoquest.polarbear) and (npc ~= "Stick Bug" or not autoquest.stickbug) and (not string.find(npc, "Gummy Bear") or not autoquest.gummybear) and (not string.find(npc, "Bee Bear") or not autoquest.beebear) and (not string.find(npc, "Sticker-Seeker", 1, true) or not autoquest.stickerseeker)) then
								local progress = secureCall(gameApi.Quests.Progress, nil, quest.Name, questCache)

								if not (not progress or type(progress) ~= "table") then
									for k, taskProgress in pairs(progress) do
										if taskProgress[1] < 1 then
											local questTask = quest.Tasks[k]
											local entry = {}

											if not questTask then
												continue
											end
											if not (questTask.Type ~= "Collect Tokens" or type(questTask.Tag) ~= "string" or not string.find(questTask.Tag, "Planter")) then
												entry.Type = "Planter Tokens"
											elseif questTask.Type ~= "Collect Items" or questTask.Source ~= "Planter" then
												if questTask.Type == "Collect Nectar" then
													entry.Type = "Planter Nectar"
												end
											else
												entry.Type = "Planter Items"
											end

											if entry.Type then
												local description = questTask.Description

												if type(description) ~= "string" then
													description = secureCall(description, questCache)
												end

												if type(description) == "string" then
													entry.Description = description
													entry.Title = quest.Name

													if entry.Type == "Planter Tokens" then
														local match2 = findMatch(availableFields, entry.Description, true)
														local match = findMatch(planterInfo.planters, entry.Description, true)

														if match2 then
															entry.Field = match2
														end

														if match then
															entry.Planter = match
														end

														table.insert(data, entry)
													elseif entry.Type ~= "Planter Items" then
														if entry.Type == "Planter Nectar" then
															entry.NectarType = questTask.NectarType
															entry.Progress = taskProgress
															table.insert(data, entry)
														end
													else
														entry.Item = questTask.Item
														table.insert(data, entry)
													end
												end
											end
										end
									end
								end
							end
						end
					end

					planterInfo.time = os.clock()
					planterInfo.data = data
				end

				local data = planterInfo.data

				if data[1] then
					for _, questEntry in ipairs(data) do
						if questEntry.Type ~= "Planter Items" then
							if questEntry.Type == "Planter Tokens" then
								for _, planter in ipairs(tracked.planters) do
									if planter.percent.Value ~= 1 then
										if not questEntry.Field or questEntry.Field == planter.field then
											busyPlanters[planter.name] = true
										end
									else
										harvestPlanter(planter)
									end
								end
							end
						else
							for _, planter in ipairs(tracked.planters) do
								if isPlanterItemConflict(planter.name, planter.field, questEntry.Item) then
									if planter.percent.Value ~= 1 then
										busyPlanters[planter.name] = true
									else
										harvestPlanter(planter)
									end
								end
							end
						end
					end
				end
			end

			local stickerSlots = state.stickerPlanterSlots
			if type(stickerSlots) == "table" then
				for i = #stickerSlots, 1, -1 do
					local slot = stickerSlots[i]
					local planted = slot and findPlanter(slot.name) or nil
					if not planted or planted.field ~= slot.field then
						table.remove(stickerSlots, i)
					elseif planted.percent.Value == 1 then
						table.remove(stickerSlots, i)
						harvestPlanter(planted)
					else
						busyPlanters[planted.name] = true
					end
				end
			end

			-- Also protect & harvest any active Sticker Planter that was planted before rejoin/re-execute
			if cfg.autoquest and cfg.autoquest.enabled and cfg.autoquest.stickers and cfg.autoquest.stickerplanter then
				local liveSP = findPlanter("Sticker Planter")
				if liveSP then
					if liveSP.percent.Value == 1 then
						harvestPlanter(liveSP)
					else
						busyPlanters["Sticker Planter"] = true
					end
				end
			end

			if autoPlantersOn and cfg.planters.method == "Nectar" then
				local nectar = cfg.planters.nectar

				for i = #tracked.planters, 1, -1 do
					local currentPlanter = tracked.planters[i]

					if not busyPlanters[currentPlanter.name] and (not nectar.ignoresmoking or not currentPlanter.puffshrooms.Enabled) and not ((currentPlanter.name == "Ticket Planter" or currentPlanter.name == "Sticker Planter" or currentPlanter.name == "Festive Planter") and currentPlanter.percent.Value ~= 1 or not (currentPlanter.percent.Value == 1 or not ((not nectar.harvestatpercentage or not (nectar.harvestat <= currentPlanter.percent.Value * 100)) and (not nectar.harvestaftertime or not planterInfo[currentPlanter.name] or not (nectar.timetoharvest <= currentPlanter.percent.Value * planterInfo[currentPlanter.name]))))) then
						local nectarType = nil

						for _, nectarName in ipairs({ "comforting", "motivating", "satisfying", "refreshing", "invigorating" }) do
							if table.find(planterInfo[nectarName], currentPlanter.field) then
								nectarType = nectarName
								break
							end
						end

						if nectarType then
							nectar[nectarType .. "lastfield"] = currentPlanter.field
							saveConfig()
						end

						harvestPlanter(currentPlanter)
					end
				end
			end

			if autoPlantersOn and not (cfg.planters.method ~= "Cycles" or not lastcycle) then
				local cycles = cfg.planters.cycles
				local cycleCfg = cycles["cycle" .. lastcycle]

				for i = #tracked.planters, 1, -1 do
					local currentPlanter = tracked.planters[i]

					if not busyPlanters[currentPlanter.name] and (not cycleCfg.ignoresmoking or not currentPlanter.puffshrooms.Enabled) and not ((currentPlanter.name == "Ticket Planter" or currentPlanter.name == "Sticker Planter" or currentPlanter.name == "Festive Planter") and currentPlanter.percent.Value ~= 1) then
						if not (currentPlanter.percent.Value == 1 or not (not cycleCfg.harvestatpercentage or not (cycleCfg.harvestat <= currentPlanter.percent.Value * 100))) then
							if not cycleCfg.harvestaftertime or not cycles.started or not planterInfo[currentPlanter.name] then
								continue
							end
							local started = cycles.started
							if not (cycleCfg.timetoharvest * 3600 < os.time() - started) then
								continue
							end
						end

						harvestPlanter(currentPlanter)
					end
				end
			end

			if autoPlantersOn and cfg.planters.method == "Manual" then
				for i = 1, 3 do
					local slotCfg = cfg.planters.manual["planter" .. i]

					if slotCfg.harvest then
						local planterData = findPlanter(slotCfg.planter)

						if not (not planterData or not (not busyPlanters[planterData.name] and (not slotCfg.ignoresmoking or not planterData.puffshrooms.Enabled) and not ((slotCfg.planter == "Ticket Planter" or slotCfg.planter == "Sticker Planter" or slotCfg.planter == "Festive Planter") and planterData.percent.Value ~= 1 or not (planterData.percent.Value == 1 or not ((not slotCfg.harvestatpercentage or not (slotCfg.harvestat <= planterData.percent.Value * 100)) and (not slotCfg.harvestaftertime or not planterInfo[slotCfg.planter] or not (slotCfg.timetoharvest <= planterData.percent.Value * planterInfo[slotCfg.planter]))))))) then
							cfg.planters.manual["planter" .. i].lastfield = planterData.field
							saveConfig()
							harvestPlanter(planterData)
						end
					end
				end
			end

			if not (not (#tracked.planters < 3) or inventory.planters) then
				local inventoryItems = inventory:Fetch()
				if not inventoryItems then
					return
				end
				local planters = {}

				for k in pairs(inventoryItems) do
					if string.find(k, "Planter") then
						planters[k] = true
					end
				end

				for _, planter in ipairs(tracked.planters) do
					planters[planter.name] = true
				end

				inventory.planters = planters
			end

			if #tracked.planters < 3 then
				if autoPlantersOn and cfg.planters.rewards.enabled then
					local rewards = cfg.planters.rewards

					if not (not rewards.swirledwax or not rewards.swirledwaxp) then
						for k in pairs(rewards.swirledwaxp) do
							if #tracked.planters > 2 then
								break
							end

							if not findPlanter(k) and not (not rewards.swirledwaxp[k] or not inventory.planters[k]) then
								local swirled = planterInfo.timers.swirled
								swirled = swirled and swirled[k]

								if not swirled or planterInfo.swirled[k].cooldown < os.time() - swirled then
									plantMonthly(k, planterInfo.swirled[k].field, "swirled monthly")
								end
							end
						end
					end

					if not (not rewards.causticwax or not rewards.causticwaxp) then
						for k in pairs(rewards.causticwaxp) do
							if #tracked.planters > 2 then
								break
							end

							if not findPlanter(k) and not (not rewards.causticwaxp[k] or not inventory.planters[k]) then
								local caustic = planterInfo.timers.caustic
								caustic = caustic and caustic[k]

								if not caustic or planterInfo.caustic[k].cooldown < os.time() - caustic then
									plantMonthly(k, planterInfo.caustic[k].field, "caustic monthly")
								end
							end
						end
					end

					if not (not rewards.smoothie or not (#tracked.planters < 3) or not (not findPlanter("The Planter Of Plenty") and inventory.planters["The Planter Of Plenty"])) then
						plantMonthly("The Planter Of Plenty", "Bamboo Field", "super smoothie monthly")
					end
				end

				if not (not cfg.autoquest.enabled or not cfg.autoquest.planters) then
					local ok3 = not planterInfo.data

					if not ok3 then
						local time = planterInfo.time
						ok3 = not not (os.clock() - time > 5)
					end

					if ok3 then
						local autoquest = cfg.autoquest
						local questCache = gameApi:Cache()
						local data = {}

						for _, activeQuest in ipairs(questCache.Quests.Active) do
							local quest = secureCall(gameApi.Quests.Get, nil, activeQuest.Name)

							if not (not quest or not (not quest.Hidden and not ((not autoquest.xmas or quest.Theme ~= "Xmas") and quest.Theme == "Xmas"))) then
								local npc = quest.NPC

								if not (not npc or (npc ~= "Black Bear" or not (not quest.Repeatable and autoquest.blackbear)) and (npc ~= "Mother Bear" or not autoquest.motherbear) and (npc ~= "Panda Bear" or not autoquest.pandabear) and (npc ~= "Science Bear" or not autoquest.sciencebear) and (npc ~= "Dapper Bear" or not autoquest.dapperbear) and (npc ~= "Onett" or not autoquest.onett) and (npc ~= "Spirit Bear" or not autoquest.spiritbear) and (npc ~= "Black Bear" or not quest.Repeatable or not autoquest.blackbear2) and (npc ~= "Brown Bear" or not autoquest.brownbear) and (npc ~= "Bucko Bee" or not autoquest.buckobee) and (npc ~= "Riley Bee" or not autoquest.rileybee) and (npc ~= "Honey Bee" or not autoquest.honeybee) and (npc ~= "Polar Bear" or not autoquest.polarbear) and (npc ~= "Stick Bug" or not autoquest.stickbug) and (not string.find(npc, "Gummy Bear") or not autoquest.gummybear) and (not string.find(npc, "Bee Bear") or not autoquest.beebear) and (not string.find(npc, "Sticker-Seeker", 1, true) or not autoquest.stickerseeker)) then
									local progress = secureCall(gameApi.Quests.Progress, nil, quest.Name, questCache)

									if not (not progress or type(progress) ~= "table") then
										for k, taskProgress in pairs(progress) do
											if taskProgress[1] < 1 then
												local questTask = quest.Tasks[k]
												local entry = {}

												if not questTask then
													continue
												end
												if not (questTask.Type ~= "Collect Tokens" or type(questTask.Tag) ~= "string" or not string.find(questTask.Tag, "Planter")) then
													entry.Type = "Planter Tokens"
												elseif questTask.Type ~= "Collect Items" or questTask.Source ~= "Planter" then
													if questTask.Type == "Collect Nectar" then
														entry.Type = "Planter Nectar"
													end
												else
													entry.Type = "Planter Items"
												end

												if entry.Type then
													local description = questTask.Description

													if type(description) ~= "string" then
														description = secureCall(description, questCache)
													end

													if type(description) == "string" then
														entry.Description = description
														entry.Title = quest.Name

														if entry.Type == "Planter Tokens" then
															local match2 = findMatch(availableFields, entry.Description, true)
															local match = findMatch(planterInfo.planters, entry.Description, true)

															if match2 then
																entry.Field = match2
															end

															if match then
																entry.Planter = match
															end

															table.insert(data, entry)
														elseif entry.Type ~= "Planter Items" then
															if entry.Type == "Planter Nectar" then
																entry.NectarType = questTask.NectarType
																entry.Progress = taskProgress
																table.insert(data, entry)
															end
														else
															entry.Item = questTask.Item
															table.insert(data, entry)
														end
													end
												end
											end
										end
									end
								end
							end
						end

						planterInfo.time = os.clock()
						planterInfo.data = data
					end

					for _, questEntry in ipairs(planterInfo.data) do
						if #tracked.planters > 2 then
							return
						end

						if questEntry.Type == "Planter Items" then
							local hasConflict = nil

							for _, planter in ipairs(tracked.planters) do
								if isPlanterItemConflict(planter.name, planter.field, questEntry.Item) then
									hasConflict = true
									break
								end
							end

							if not hasConflict then
								local allowedplanters = cfg.autoquest.allowedplanters
								local candyPlanter = nil
								local fieldName = nil

								if questEntry.Item == "Gumdrops" then
									if not (not allowedplanters["Candy Planter"] or not (not findPlanter("Candy Planter") and inventory.planters["Candy Planter"])) then
										candyPlanter, fieldName = pickPlanterField({ "Blue Flower Field", "Strawberry Field", "Pineapple Patch" }, "Candy Planter")
									end

									if not candyPlanter and not (not allowedplanters["The Planter Of Plenty"] or not (not findPlanter("The Planter Of Plenty") and inventory.planters["The Planter Of Plenty"])) then
										candyPlanter, fieldName = pickPlanterField(nil, "The Planter Of Plenty")
									end

									if not candyPlanter then
										candyPlanter, fieldName = pickPlanterField({ "Stump Field" })
									end
								elseif questEntry.Item == "Blueberry" then
									candyPlanter, fieldName = pickPlanterField({ "Blue Flower Field", "Bamboo Field", "Stump Field", "Pine Tree Forest" })
								elseif questEntry.Item == "Strawberry" then
									candyPlanter, fieldName = pickPlanterField({ "Mushroom Field", "Strawberry Field", "Rose Field", "Pepper Patch" })
								elseif questEntry.Item == "Pineapple" then
									candyPlanter, fieldName = pickPlanterField({ "Pineapple Patch" })
								elseif questEntry.Item == "SunflowerSeed" then
									if not (not allowedplanters["Tacky Planter"] or not (not findPlanter("Tacky Planter") and inventory.planters["Tacky Planter"])) then
										candyPlanter, fieldName = pickPlanterField(nil, "Tacky Planter")
									end

									if not candyPlanter then
										candyPlanter, fieldName = pickPlanterField({ "Sunflower Field" })
									end
								elseif questEntry.Item == "Honeysuckle" then
									if not (not allowedplanters["Blue Clay Planter"] or not (not findPlanter("Blue Clay Planter") and inventory.planters["Blue Clay Planter"])) then
										candyPlanter, fieldName = pickPlanterField(nil, "Blue Clay Planter")
									end

									if not candyPlanter then
										candyPlanter, fieldName = pickPlanterField({ "Sunflower Field", "Blue Flower Field", "Rose Field" })
									end
								elseif questEntry.Item == "Stinger" then
									if not (not allowedplanters["Heat-Treated Planter"] or not (not findPlanter("Heat-Treated Planter") and inventory.planters["Heat-Treated Planter"])) then
										candyPlanter, fieldName = pickPlanterField({ "Cactus Field" }, "Heat-Treated Planter")
									end

									if not candyPlanter then
										candyPlanter, fieldName = pickPlanterField({ "Cactus Field", "Rose Field" })
									end
								elseif questEntry.Item == "Whirligig" then
									candyPlanter, fieldName = pickPlanterField({ "Pine Tree Forest" })
								elseif questEntry.Item == "Micro-Converter" then
									if not (not allowedplanters["The Planter Of Plenty"] or not (not findPlanter("The Planter Of Plenty") and inventory.planters["The Planter Of Plenty"])) then
										candyPlanter, fieldName = pickPlanterField(nil, "The Planter Of Plenty")
									end

									if not candyPlanter and not (not allowedplanters["Blue Clay Planter"] or not (not findPlanter("Blue Clay Planter") and inventory.planters["Blue Clay Planter"])) then
										candyPlanter, fieldName = pickPlanterField({ "Spider Field" }, "Blue Clay Planter")
									end
								elseif questEntry.Item == "JellyBeans" then
									if not (not allowedplanters["The Planter Of Plenty"] or not (not findPlanter("The Planter Of Plenty") and inventory.planters["The Planter Of Plenty"])) then
										candyPlanter, fieldName = pickPlanterField(nil, "The Planter Of Plenty")
									end

									if not candyPlanter and not (not allowedplanters["Petal Planter"] or not (not findPlanter("Petal Planter") and inventory.planters["Petal Planter"])) then
										candyPlanter, fieldName = pickPlanterField(nil, "Petal Planter")
									end

									if not candyPlanter and not (not allowedplanters["Candy Planter"] or not (not findPlanter("Candy Planter") and inventory.planters["Candy Planter"])) then
										candyPlanter, fieldName = pickPlanterField(nil, "Candy Planter")
									end
								elseif questEntry.Item ~= "BlueExtract" then
									if questEntry.Item == "RedExtract" then
										if not (not allowedplanters["Heat-Treated Planter"] or not (not findPlanter("Heat-Treated Planter") and inventory.planters["Heat-Treated Planter"])) then
											candyPlanter, fieldName = pickPlanterField(nil, "Heat-Treated Planter")
										end

										if not candyPlanter and not (not allowedplanters["Red Clay Planter"] or not (not findPlanter("Red Clay Planter") and inventory.planters["Red Clay Planter"])) then
											candyPlanter, fieldName = pickPlanterField(nil, "Red Clay Planter")
										end
									elseif questEntry.Item ~= "Glue" then
										if questEntry.Item == "Oil" then
											if not (not allowedplanters["Hydroponic Planter"] or not (not findPlanter("Hydroponic Planter") and inventory.planters["Hydroponic Planter"])) then
												candyPlanter, fieldName = pickPlanterField({ "Sunflower Field" }, "Hydroponic Planter")

												if not candyPlanter then
													candyPlanter, fieldName = pickPlanterField(nil, "Hydroponic Planter")
												end
											end

											if not fieldName then
												candyPlanter, fieldName = pickPlanterField({ "Sunflower Field" })
											end
										elseif questEntry.Item ~= "Enzymes" then
											if questEntry.Item == "Neonberry" then
												if not (not allowedplanters["The Planter Of Plenty"] or not (not findPlanter("The Planter Of Plenty") and inventory.planters["The Planter Of Plenty"])) then
													candyPlanter, fieldName = pickPlanterField(nil, "The Planter Of Plenty")
												end

												if not candyPlanter and not (not allowedplanters["Pesticide Planter"] or not (not findPlanter("Pesticide Planter") and inventory.planters["Pesticide Planter"])) then
													candyPlanter, fieldName = pickPlanterField(nil, "Pesticide Planter")
												end
											end
										else
											if not (not allowedplanters["Heat-Treated Planter"] or not (not findPlanter("Heat-Treated Planter") and inventory.planters["Heat-Treated Planter"])) then
												candyPlanter, fieldName = pickPlanterField({ "Pineapple Patch" }, "Heat-Treated Planter")

												if not candyPlanter then
													candyPlanter, fieldName = pickPlanterField(nil, "Heat-Treated Planter")
												end
											end

											if not fieldName then
												candyPlanter, fieldName = pickPlanterField({ "Pineapple Patch" })
											end
										end
									elseif not (not allowedplanters["Candy Planter"] or not (not findPlanter("Candy Planter") and inventory.planters["Candy Planter"])) then
										candyPlanter, fieldName = pickPlanterField({ "Stump Field" }, "Candy Planter")
									end
								elseif not (not allowedplanters["Hydroponic Planter"] or not (not findPlanter("Hydroponic Planter") and inventory.planters["Hydroponic Planter"])) then
									candyPlanter, fieldName = pickPlanterField(nil, "Hydroponic Planter")
								end

								if candyPlanter then
									plantMonthly(candyPlanter, fieldName, questEntry.Title .. ": " .. questEntry.Item)
								end
							end
						end
					end

					for _, questEntry in ipairs(planterInfo.data) do
						if #tracked.planters > 2 then
							return
						end

						if questEntry.Type ~= "Planter Tokens" then
							if not (questEntry.Type ~= "Planter Nectar" or not questEntry.NectarType) then
								local nectarNeeded = questEntry.Progress[3] - questEntry.Progress[2]
								local attempts = 0
								local plantedHours = 0

								for _, planter in ipairs(tracked.planters) do
									local field = planter.field

									if table.find(planterInfo[string.lower(questEntry.NectarType)], field) then
										plantedHours += planterInfo[planter.name] or 0
									end
								end

								while attempts <= 3 and plantedHours * 3600 < nectarNeeded do
									attempts += 1
									local allowedplanters = cfg.autoquest.allowedplanters
									local nectarKey = string.lower(questEntry.NectarType)
									local bestScore = 0
									local bestPlanter = nil
									local fieldName = nil

									for _, candidateField in ipairs(planterInfo[nectarKey]) do
										local occupied = nil

										for _, planter in ipairs(tracked.planters) do
											if planter.field == candidateField then
												occupied = true
												break
											end
										end

										if not occupied and availableFields[candidateField] then
											for k, planter in pairs(planterInfo.planters) do
												if not (not allowedplanters[k] or not (not findPlanter(k) and inventory.planters[k])) then
													local nectarBonus = planter.NectarTypes[nectarKey] or 0
													local growthBonus = planter.GrowthFields[candidateField] or 0

													if bestScore < nectarBonus + growthBonus then
														bestScore = nectarBonus + growthBonus
														bestPlanter = k
														fieldName = candidateField
													end
												end
											end
										end
									end

									if bestPlanter then
										plantMonthly(bestPlanter, fieldName, questEntry.Title .. ": " .. questEntry.NectarType)
									end
								end
							end
						else
							local hasPlanter = nil

							for _, planter in ipairs(tracked.planters) do
								if not questEntry.Field or questEntry.Field == planter.field then
									hasPlanter = true
									break
								end
							end

							if not hasPlanter then
								local planterToPlant, fieldName = pickPlanterField(questEntry.Field and { questEntry.Field }, questEntry.Planter)

								if planterToPlant then
									plantMonthly(planterToPlant, fieldName, questEntry.Title .. ": Tokens")
								end
							end
						end
					end
				end

				-- Auto Quest Sticker Planters (multi-slot 1-3 distinct planter types + optional Sticker Planter session cap & inventory reserve)
				if cfg.autoquest and cfg.autoquest.enabled and cfg.autoquest.stickers and questData and questData.stickerSynergy and type(questData.stickerSynergy.planterReqs) == "table" and #questData.stickerSynergy.planterReqs > 0 then
					state.stickerPlanterSlots = state.stickerPlanterSlots or {}
					local stickerSlots = state.stickerPlanterSlots
					local maxSlots = math.clamp(math.floor(tonumber(cfg.autoquest.stickerplanterslots) or 1), 1, 3)

					-- Prune finished/missing tracked sticker planter slots & count live active slots
					local activeStickerSlots = 0
					local trackedStickerPlanter = false
					for i = #stickerSlots, 1, -1 do
						local slot = stickerSlots[i]
						local sp = slot and findPlanter(slot.name) or nil
						if sp and sp.field == slot.field then
							activeStickerSlots += 1
							if slot.name == "Sticker Planter" then
								trackedStickerPlanter = true
							end
						else
							table.remove(stickerSlots, i)
						end
					end
					if not trackedStickerPlanter and findPlanter("Sticker Planter") then
						activeStickerSlots += 1
					end

					local function pickStickerField(candidateFields, planterName)
						local pDef = planterInfo.planters and planterInfo.planters[planterName]
						local growthTbl = pDef and pDef.GrowthFields or nil
						local fieldsToTry = {}
						if candidateFields and #candidateFields > 0 then
							for _, cf in ipairs(candidateFields) do
								if availableFields[cf] then
									table.insert(fieldsToTry, cf)
								end
							end
						else
							for cf in pairs(availableFields) do
								table.insert(fieldsToTry, cf)
							end
						end
						local bestField, bestGrowth = nil, -1
						for _, cf in ipairs(fieldsToTry) do
							local occupied = false
							for _, pl in ipairs(tracked.planters) do
								if pl.field == cf then
									occupied = true
									break
								end
							end
							if not occupied then
								local g = (growthTbl and growthTbl[cf]) or 0
								if g > bestGrowth then
									bestGrowth = g
									bestField = cf
								end
							end
						end
						if bestField then
							return planterName, bestField
						end
						return nil, nil
					end

					local function canUseConsumableStickerPlanter()
						if not cfg.autoquest.stickerplanter or findPlanter("Sticker Planter") then
							return false
						end
						local maxUse = math.max(0, math.floor(tonumber(cfg.autoquest.stickerplantermaxuse) or 0))
						local used = state.stickerPlanterUsed or 0
						if maxUse > 0 and used >= maxUse then
							local capKey = "cap:" .. tostring(maxUse)
							if state.stickerPlanterLimitLog ~= capKey then
								state.stickerPlanterLimitLog = capKey
								logger.log(string.format("Auto Quest: Sticker Planter session cap reached (%d/%d)", used, maxUse))
							end
							return false
						end
						local liveInv = inventory:Fetch()
						local owned = tonumber(liveInv and liveInv["Sticker Planter"]) or 0
						if owned <= 0 then
							if inventory.planters then
								inventory.planters["Sticker Planter"] = nil
							end
							return false
						end
						local keepMin = math.max(0, math.floor(tonumber(cfg.autoquest.stickerplanterkeep) or 0))
						if owned <= keepMin then
							local resKey = "keep:" .. tostring(owned) .. ":" .. tostring(keepMin)
							if state.stickerPlanterLimitLog ~= resKey then
								state.stickerPlanterLimitLog = resKey
								logger.log(string.format("Auto Quest: Keeping Sticker Planter reserve (%d owned <= %d min)", owned, keepMin))
							end
							return false
						end
						state.stickerPlanterLimitLog = nil
						return true, owned
					end

					local allowedReg = (cfg.autoquest.allowedplanters and next(cfg.autoquest.allowedplanters) ~= nil) and cfg.autoquest.allowedplanters
						or (cfg.planters and cfg.planters.nectar and cfg.planters.nectar.allowedplanters)

					while activeStickerSlots < maxSlots and #tracked.planters < 3 do
						local plantedOne = false
						for _, req in ipairs(questData.stickerSynergy.planterReqs) do
							if activeStickerSlots >= maxSlots or #tracked.planters >= 3 then
								break
							end
							if req.isStickerPlanter then
								local canUse, ownedBefore = canUseConsumableStickerPlanter()
								if canUse then
									local pickedPlanter, fieldName = nil, nil
									if req.fields and #req.fields > 0 then
										pickedPlanter, fieldName = pickStickerField(req.fields, "Sticker Planter")
									end
									if not pickedPlanter then
										pickedPlanter, fieldName = pickStickerField(nil, "Sticker Planter")
									end
									if pickedPlanter and fieldName then
										local maxUse = math.max(0, math.floor(tonumber(cfg.autoquest.stickerplantermaxuse) or 0))
										local nextUsed = (state.stickerPlanterUsed or 0) + 1
										local tag = tostring(req.title) .. ": Sticker " .. tostring(req.sticker)
										if maxUse > 0 then
											tag = tag .. string.format(" [%d/%d]", nextUsed, maxUse)
										end
										if plantMonthly(pickedPlanter, fieldName, tag) then
											state.stickerPlanterUsed = nextUsed
											if ownedBefore <= 1 and inventory.planters then
												inventory.planters["Sticker Planter"] = nil
											end
											table.insert(stickerSlots, { name = pickedPlanter, field = fieldName, sticker = req.sticker })
											activeStickerSlots += 1
											plantedOne = true
										end
									end
								end
							else
								-- Regular planter (never burns Sticker/Festive/Ticket planters)
								local reqP = req.planter
								local pickedPlanter, fieldName = nil, nil
								if reqP then
									if (not allowedReg or allowedReg[reqP]) and not findPlanter(reqP) and inventory.planters and inventory.planters[reqP] then
										pickedPlanter, fieldName = pickStickerField((req.fields and #req.fields > 0) and req.fields or nil, reqP)
									end
								else
									-- Generic "from planters": pick best allowed owned regular planter not already planted
									local candFields = (req.fields and #req.fields > 0) and req.fields or nil
									local bestGrowth = -1
									local fieldsToTry = {}
									if candFields then
										for _, cf in ipairs(candFields) do
											if availableFields[cf] then table.insert(fieldsToTry, cf) end
										end
									else
										for cf in pairs(availableFields) do
											table.insert(fieldsToTry, cf)
										end
									end
									for _, cf in ipairs(fieldsToTry) do
										local occupied = false
										for _, pl in ipairs(tracked.planters) do
											if pl.field == cf then occupied = true break end
										end
										if not occupied then
											for pName, pDef in pairs(planterInfo.planters) do
												if pName ~= "Sticker Planter" and pName ~= "Festive Planter" and pName ~= "Ticket Planter"
													and (not allowedReg or allowedReg[pName])
													and not findPlanter(pName)
													and inventory.planters and inventory.planters[pName] then
													local g = (pDef.GrowthFields and pDef.GrowthFields[cf]) or 0
													if g > bestGrowth then
														bestGrowth = g
														pickedPlanter = pName
														fieldName = cf
													end
												end
											end
										end
									end
								end
								if pickedPlanter and fieldName then
									if plantMonthly(pickedPlanter, fieldName, tostring(req.title) .. ": Sticker " .. tostring(req.sticker)) then
										table.insert(stickerSlots, { name = pickedPlanter, field = fieldName, sticker = req.sticker })
										activeStickerSlots += 1
										plantedOne = true
									end
								end
							end
						end
						if not plantedOne then
							break
						end
					end
				end

				if autoPlantersOn and cfg.planters.method == "Nectar" then
					local nectar = cfg.planters.nectar
					local allowedplanters = nectar.allowedplanters
					local attempts = 0
					local exitTo = nil

					while true do
						if not (attempts < 4) or not (#tracked.planters < 3) then
							exitTo = 1
							break
						else
							local nectarCandidates = {}
							attempts += 1

							for _, nectarLabel in ipairs({ "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating" }) do
								local nectarKey = string.lower(nectarLabel)

								if nectar[nectarKey] then
									local planterCount = 0

									for _, planter in ipairs(tracked.planters) do
										if table.find(planterInfo[nectarKey], planter.field) then
											planterCount += 1
										end
									end

									local buffBar = buffs.Nectar[nectarLabel]
									local nectarLevel = buffBar and buffBar.Size.Y.Scale * 24 or 0

									if planterCount == 0 or not (planterCount ~= 1 or not (nectarLevel < nectar[nectarKey .. "min2"])) then
										table.insert(nectarCandidates, { name = nectarKey, nectar = nectarLevel, p = nectar[nectarKey .. "p"] })

										if nectarLevel < nectar[nectarKey .. "min2"] then
											table.insert(nectarCandidates, { name = nectarKey, nectar = nectarLevel, p = nectar[nectarKey .. "p"] })
										end
									end
								end
							end

							table.sort(nectarCandidates, function(entryA, entryB)
								local scoreA = 0
								local scoreB = 0

								if not (entryA.nectar < entryB.nectar) then
									scoreB += 1
								else
									scoreA += 1
								end

								if entryA.nectar < nectar[entryA.name .. "min2"] then
									if not (entryA.p < entryB.p) then
										scoreB += 1
									else
										scoreA += 1
									end

									scoreA += 2
								end

								if entryB.nectar < nectar[entryB.name .. "min2"] then
									if not (entryA.p < entryB.p) then
										scoreB += 1
									else
										scoreA += 1
									end

									scoreB += 2
								end

								return scoreA > scoreB
							end)

							local exitTo2 = nil

							for _, candidate in ipairs(nectarCandidates) do
								if #tracked.planters > 2 then
									exitTo2 = 1
									break
								else
									local bestScore = 0
									local bestPlanter = nil
									local fieldName = nil
									local name = candidate.name

									for _, candidateField in ipairs(planterInfo[name]) do
										local occupied = nil

										for _, planter in ipairs(tracked.planters) do
											if planter.field == candidateField then
												occupied = true
												break
											end
										end

										if not occupied and not (not availableFields[candidateField] or not nectar.ignorefielddeg and nectar[name .. "lastfield"] == candidateField or not (not nectar.blacklistedfields or not nectar.blacklistedfields[candidateField])) then
											for k, planter in pairs(planterInfo.planters) do
												if not (not allowedplanters[k] or not (not findPlanter(k) and inventory.planters[k])) then
													local nectarBonus = planter.NectarTypes[name] or 0
													local growthBonus = planter.GrowthFields[candidateField] or 0

													if bestScore < nectarBonus + growthBonus then
														bestScore = nectarBonus + growthBonus
														bestPlanter = k
														fieldName = candidateField
													end
												end
											end
										end
									end

									if not bestPlanter or not plantMonthly(bestPlanter, fieldName, name) then
										continue
									end
								end

								break
							end

							if exitTo2 ~= 1 then
								continue
							end
							break
						end
					end

					if exitTo ~= 1 then
						return
					end
				end

				if autoPlantersOn and not (cfg.planters.method ~= "Cycles" or not lastcycle and not (#tracked.planters < 3)) then
					local cycles = cfg.planters.cycles
					local cycleCfg = lastcycle and cycles["cycle" .. lastcycle] or cycles["cycle" .. cycles.lastcycle]

					for i = 1, 3 do
						local slot = cycleCfg["planter" .. i]

						if not (slot.planter == "None" or not (#tracked.planters < 3) or not (not findPlanter(slot.planter) and inventory.planters[slot.planter])) then
							local field = slot.field
							local occupied = nil

							for _, planter in ipairs(tracked.planters) do
								if planter.field == field then
									occupied = true
									break
								end
							end

							if not occupied and plantMonthly(slot.planter, field) then
								if lastcycle then
									cycles.lastcycle = lastcycle
								end

								cycles.started = os.time()
								saveConfig()
							end
						end
					end
				end

				if autoPlantersOn and cfg.planters.method == "Manual" then
					for i = 1, 3 do
						local slotCfg = cfg.planters.manual["planter" .. i]

						if not (not slotCfg.plant or not (#tracked.planters < 3) or not (not findPlanter(slotCfg.planter) and inventory.planters[slotCfg.planter])) then
							local field1 = slotCfg.field1
							local occupied = nil

							if not (slotCfg.lastfield ~= slotCfg.field1 or slotCfg.field2 == "None") then
								field1 = slotCfg.field2
							elseif slotCfg.lastfield ~= slotCfg.field2 or slotCfg.field3 == "None" then
								if not (slotCfg.lastfield ~= slotCfg.field3 or slotCfg.field4 == "None") then
									field1 = slotCfg.field4
								end
							else
								field1 = slotCfg.field3
							end

							for _, planter in ipairs(tracked.planters) do
								if planter.field == field1 then
									controls["Auto Plant" .. i].Set(false)
									occupied = true
									break
								end
							end

							if not occupied then
								plantMonthly(slotCfg.planter, field1)
							end
						end
					end
				end
			end
		end
