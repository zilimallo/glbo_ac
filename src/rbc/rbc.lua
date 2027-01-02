	local rbc

	rbc = {
		all = {
			"Blue Flower Field",
			"Clover Field",
			"Dandelion Field",
			"Sunflower Field",
			"Mushroom Field",
			"Bamboo Field",
			"Spider Field",
			"Strawberry Field",
			"Pineapple Patch",
			"Stump Field",
			"Pine Tree Forest",
			"Rose Field",
			"Cactus Field",
			"Pumpkin Patch",
			"Mountain Top Field",
			"Coconut Field",
			"Pepper Patch",
			"Blue Pollen",
			"Blue Flowers",
			"Red Pollen",
			"Red Flowers",
			"White Pollen",
			"White Flowers",
		},
		blue = {
			"Blue Flower Field",
			"Bamboo Field",
			"Stump Field",
			"Pine Tree Forest",
			"Mountain Top Field",
		},
		red = { "Mushroom Field", "Strawberry Field", "Rose Field", "Mountain Top Field", "Pepper Patch" },
		white = { "Sunflower Field", "Dandelion Field", "Spider Field", "Pineapple Patch", "Coconut Field" },
		bluebees = {
			Digital = 1,
			Windy = 2,
			Bear = 3,
			Tabby = 4,
			Vicious = 5,
			Cobalt = 6,
			Basic = 7,
			Cool = 8,
			Fuzzy = 9,
			Music = 10,
			Rage = 11,
			Commander = 12,
			Frosty = 13,
			Bubble = 14,
			Tadpole = 15,
			Looker = 16,
			Ninja = 17,
			Bomber = 18,
			Buoyant = 19,
			Bucko = 20,
			Bumble = 21,
			Shocked = 22,
			Gummy = 23,
			Puppy = 24,
		},
		redbees = {
			Digital = 1,
			Vicious = 2,
			Bear = 3,
			Tabby = 4,
			Photon = 5,
			Festive = 6,
			Crimson = 7,
			Basic = 8,
			Riley = 9,
			Rad = 10,
			Brave = 11,
			Commander = 12,
			Carpenter = 13,
			Precise = 14,
			Spicy = 15,
			Vector = 16,
			Fuzzy = 17,
		},
		whitebees = { Digital = 1, Tabby = 2, Bear = 3, Photon = 4, Gummy = 5, Vector = 6 },
		cogupgrades = { "Botnet", "Credit", "RAM", "Subscribe", "beeBay", "Stack Overflow" },
		upgrades = {},
		bluepollen = { "Blue Pollen", "Blue Flowers" },
		redpollen = { "Red Pollen", "Red Flowers" },
		whitepollen = { "White Pollen", "White Flowers" },
		frame = localPlayer.PlayerGui.ScreenGui.RoboBearPrompt,
		challenge = localPlayer.PlayerGui.ScreenGui.ChallengeInfo.RBChallengeInfo,
		IsChallengeActive = function(self)
			local ch = self.challenge
			if not ch or not ch.Visible then
				return false
			end
			local chParent = ch.Parent
			if chParent and chParent:IsA("GuiObject") and not chParent.Visible then
				return false
			end
			local parentGui = ch:FindFirstAncestorOfClass("ScreenGui")
			local screenW = (parentGui and parentGui.AbsoluteSize.X > 0) and parentGui.AbsoluteSize.X or (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X or 0)
			if screenW > 0 then
				local absW = ch.AbsoluteSize.X
				if absW <= 0 then
					return false
				end
				local absX = ch.AbsolutePosition.X
				return (absX + absW * 0.5) < screenW and (absX + absW) > 0
			end
			return ch.Position.X.Scale < 0.98
		end,
		GetTrackedFlying = function()
			if not cfg.rbc.trackmobs or not getupvalue then
				return nil
			end
			local okLfe, groups = pcall(function()
				local lfeMod = secureCall(require, ReplicatedStorage.LocalFlyingEntity)
				if lfeMod and type(lfeMod.Destroy) == "function" then
					return getupvalue(lfeMod.Destroy, 3)
				end
				return nil
			end)
			if okLfe and type(groups) == "table" then
				return groups
			end
			return nil
		end,
		HandleCogmowers = function(v131, allowNormalCogs)
			local goldcogs = nil
			local cogField = nil
			local cogType = nil

			if cfg.rbc.goldcogmowers then
				goldcogs, cogField = v131.Mob("goldcogs", true)
				cogType = "goldcogs"
			end

			if not goldcogs and allowNormalCogs then
				goldcogs, cogField = v131.Mob("cogs", true)
				cogType = "cogs"
			end

			if goldcogs then
				if cfg.rbc.mask then
					if not localPlayer.Character:FindFirstChild(cfg.rbc.redmask) then
						equipAccessory(cfg.rbc.redmask)
					end
				end

				if cogType ~= "goldcogs" then
					logger.log("RBC: Killing cogmowers in", cogField.Name)
				else
					tokenPriority.autofarm["11804999942"] = true
					logger.log("RBC: Killing gold cogmowers in", cogField.Name)
				end

				local now = os.clock()
				if logger.setTask then logger.setTask("RBC", (cogType == "goldcogs" and "Gold Cogmowers @ " or "Cogmowers @ ") .. cogField.Name) end
				setField(cogField.Name)
				reportStatus(3)

				while true do
					if os.clock() - now < (cogType == "goldcogs" and 6 or 1) then
						if RunService.Heartbeat:Wait() then
							if goldcogs then
								now = os.clock()
							end

							goldcogs = v131.Mob(cogType)

							if cogField.Name ~= "Mountain Top Field" or not tracked.mondo then
								local farmOptions = {}
								goToField()

								if cfg.combat.avoidmobs then
									getAggroMobs()
								end

								if not (not cfg.autofarm.autosprinkler or farmState.field == cogField.Name) then
									farmState:Handle()
								end

								if cfg.rbc.materialsenabled then
									local v136 = useItems

									local materialOptions = {
										RBC = true,
										Round = "Round " .. (tonumber(string.match(v131.challenge.MainFrame.RoundLabel.Text, "%d+")) or 99),
									}

									local mobs = {}
									mobs[cogType == "goldcogs" and "Golden Cogmowers" or "Field Cogmowers"] = true
									materialOptions.Mobs = mobs
									v136(materialOptions)
								end

								if cfg.face.shiftlock then
									input:handleShiftLock(true)
								end

								for k in pairs(tracked.cogs) do
									local Body = k:FindFirstChild("Body")

									if Body then
										farmOptions[Body.Position] = 20
									end
								end

								for k in pairs(tracked.goldcogs) do
									local Body = k:FindFirstChild("Body")

									if Body then
										farmOptions[Body.Position] = 20
									end
								end

								for k in pairs(tracked.cogturrets) do
									local Body = k:FindFirstChild("Body")

									if Body then
										farmOptions[Body.Position] = 15
									end
								end

								local lfeGroups = v131.GetTrackedFlying()
								if lfeGroups then
									for k, entitySet in pairs(lfeGroups) do
										if not (k == "Bee" or k == "Mechsquito") and type(entitySet) == "table" then
											for k2 in pairs(entitySet) do
												if k2.Alive and k2.Pos then
													local field = getFieldAt(k2.Pos)

													if not (not field or field.Name ~= cogField.Name) then
														farmOptions[k2.Pos] = 18

														if not mob then
															mob = k2.Pos
														end

														if not (not k2.Moving or not k2.PosNext) then
															rbc.Avoid(farmOptions, k2.Pos, k2.PosNext, 10)
														end
													end
												end
											end
										end
									end
								end

								for k in pairs(tracked.cogsaws) do
									rbc.Avoid(farmOptions, k.Start, k.End, 10)
								end

								if logger.damage and logger.damage.on then logger.damage.route(farmOptions,true) end
								farmStep({
									rbc = true,
									avoid = farmOptions,
									origin = goldcogs and goldcogs.Position or nil,
									range = goldcogs and 44 or nil,
									skipoverlap = true,
								})
							else
								killMondo(true, true)
							end

							continue
						end
					end

					break
				end

				if (not allowNormalCogs or string.find(allowNormalCogs.Text, "Complete")) and (not cfg.rbc.goldcogmowers or not v131.Mob("goldcogs", true)) then
					return true
				end
				v131:HandleCogmowers(allowNormalCogs)
			end
		end,
		Mob = function(mobType, v132)
			local v133 = nil

			for k in pairs(tracked[mobType]) do
				local Body = k:FindFirstChild("Body")

				if Body then
					local field = getFieldAt(Body.Position)

					if not (not field or (not v132 or not availableFields[field.Name]) and field ~= currentField) then
						local distance = distanceTo(Body.Position)

						if not v133 or distance < v133.d then
							v133 = { d = distance, v = Body, field = field }
						end
					end
				end
			end

			if not v133 then
				return
			end
			return v133.v, v133.field
		end,
		DefaultMask = function()
			if not (not cfg.rbc.mask and not cfg.rbc.tool) then
				if cfg.rbc.mask then
					if not localPlayer.Character:FindFirstChild(cfg.rbc[string.lower(cfg.rbc.preset) .. "mask"]) then
						equipAccessory(cfg.rbc[string.lower(cfg.rbc.preset) .. "mask"], true)
					end
				end

				if cfg.rbc.tool then
					if not localPlayer.Character:FindFirstChild(cfg.rbc[string.lower(cfg.rbc.preset) .. "tool"]) then
						equipCollector(cfg.rbc[string.lower(cfg.rbc.preset) .. "tool"], true)
					end
				end

				if distanceTo(locations.GummyBearShop) < 500 then
					getHumanoid().Health = 0
					localPlayer.CharacterAdded:Wait()
					task.wait(1)
				end
			end
		end,
		Avoid = function(avoidTable, startPosition, endPosition, spacing)
			local offset = endPosition - startPosition
			local magnitude = offset.magnitude
			if magnitude < spacing then
				return
			end
			local unit = offset.unit

			for i = 1, math.floor(magnitude / spacing) - 1 do
				avoidTable[startPosition + unit * (i * spacing)] = 15
			end
		end,
		Priority = function(v131, targetPollen)
			if not v131.Pollen and not v131.Field then
				return 100
			end

			if v131.Pollen ~= targetPollen then
				local text = v131.Text.Text

				if not findMatch(rbc[string.lower(targetPollen)], text) then
					if v131.Pollen == "White" or findMatch(rbc.white, v131.Text.Text) then
						return 2
					end
					return 10
				end
			end

			return 1
		end,
	}

	local rbcAmuletCheck

	rbcAmuletCheck = function()
		local rewardsPopUp = localPlayer.PlayerGui.ScreenGui.RewardsPopUp

		if not rbc.frame.Visible and rewardsPopUp.Visible then
			handleAmuletPopup(rbc.frame)
		end

		if cfg.rbc.materialsenabled then
			local v132 = 0

			if cfg.rbc.materials then
				for _, material in pairs(cfg.rbc.materials) do
					if material[1] then
						v132 += 1
					end
				end
			end

			if v132 == 0 then
				controls["Auto Use Materials"].Set(false)
				ui.Notify("Auto Use Materials", "No materials selected")
			end
		end

		if cfg.rbc.upgradesenabled then
			local v132 = 0

			if cfg.rbc.upgrades then
				for _, upgrade in pairs(cfg.rbc.upgrades) do
					if upgrade[1] then
						v132 += 1
					end
				end
			end

			if v132 == 0 then
				controls["Auto Buy Upgrades"].Set(false)
				ui.Notify("Auto Buy Upgrades", "No upgrades selected")
			end
		end

		if rbc.frame.Visible then
			local box = rbc.frame.MainFrame.Box
			local startRoundButton = box.StartRoundButton
			local questSelectScreen = box.QuestSelectScreen
			local beeSelectScreen = box.BeeSelectScreen
			local upgradeSelectScreen = box.UpgradeSelectScreen
			local visible = box.EndScreen.Visible
			local v132 = 25

			while rbc.frame.Visible do
				if not RunService.Heartbeat:Wait() then
					break
				end

				if questSelectScreen.Visible then
					local questButtons = {}
					local v134 = nil

					for _, child in ipairs(questSelectScreen.ButtonFrame:GetChildren()) do
						if string.find(child.Name, "Button") then
							local rewardText = string.match(child.RewardLbl.Text, "%d+")
							local taskTexts = {}

							for _, child2 in ipairs(child:GetChildren()) do
								if not (not string.find(child2.Name, "TaskLbl") or not child2.Visible) then
									table.insert(taskTexts, child2.Text)
								end
							end

							if #taskTexts > 0 then
								logger.log(rewardText, "cogs", table.concat(taskTexts, ", "))

								table.insert(questButtons, {
									button = child,
									index = tonumber(string.match(child.Name, "%d+")) or 1,
									reward = rewardText,
									tasks = taskTexts,
								})
							end
						end
					end

					table.sort(questButtons, function(buttonA, buttonB)
						if cfg.rbc.highestcog then
							local highestcogmax = cfg.rbc.highestcogmax

							if tonumber(string.match(rbc.challenge.MainFrame.RoundLabel.Text, "%d+")) <= highestcogmax then
								local hasConvertTask = nil

								if not cfg.rbc.cogconvert then
									for _, task_ in ipairs(buttonA.tasks) do
										if string.find(task_, "Convert") then
											hasConvertTask = true
										end
									end

									for _, task_ in ipairs(buttonB.tasks) do
										if string.find(task_, "Convert") then
											hasConvertTask = true
										end
									end
								end

								if (not hasConvertTask or cfg.rbc.cogconvert) and buttonA.reward ~= buttonB.reward then
									return buttonA.reward > buttonB.reward
								end
							end
						end

						local scoreA = 0
						local scoreB = 0

						for _, task_ in ipairs(buttonA.tasks) do
							if string.find(task_, "Convert") then
								scoreA -= 25
							elseif not (not findMatch(rbc[string.lower(cfg.rbc.preset)], task_) and not findMatch(rbc[string.lower(cfg.rbc.preset) .. "pollen"], task_)) then
								scoreA += 2
							elseif not (not findMatch(rbc.white, task_) and not findMatch(rbc.whitepollen, task_)) then
								scoreA += 1
							elseif not (cfg.rbc.preset ~= "Blue" or not findMatch(rbc.red, task_) and not findMatch(rbc.redpollen, task_)) then
								scoreA -= 1
							elseif not (cfg.rbc.preset ~= "Red" or not findMatch(rbc.blue, task_) and not findMatch(rbc.bluepollen, task_)) then
								scoreA -= 1
							elseif not findMatch(rbc.all, task_) and not (not string.find(task_, "Make") and not string.find(task_, "Collect") or not string.find(task_, "Goo")) then
								scoreA += 3
							elseif not findMatch(rbc.all, task_) and not (not string.find(task_, "Make") and not string.find(task_, "Collect") or not string.find(task_, "Honey") and not string.find(task_, "Pollen")) then
								scoreA += 8
							end
						end

						for _, task_ in ipairs(buttonB.tasks) do
							if string.find(task_, "Convert") then
								scoreB -= 25
							elseif not (not findMatch(rbc[string.lower(cfg.rbc.preset)], task_) and not findMatch(rbc[string.lower(cfg.rbc.preset) .. "pollen"], task_)) then
								scoreB += 2
							elseif not (not findMatch(rbc.white, task_) and not findMatch(rbc.whitepollen, task_)) then
								scoreB += 1
							elseif not (cfg.rbc.preset ~= "Blue" or not findMatch(rbc.red, task_) and not findMatch(rbc.redpollen, task_)) then
								scoreB -= 1
							elseif not (cfg.rbc.preset ~= "Red" or not findMatch(rbc.blue, task_) and not findMatch(rbc.bluepollen, task_)) then
								scoreB -= 1
							elseif not findMatch(rbc.all, task_) and not (not string.find(task_, "Make") and not string.find(task_, "Collect") or not string.find(task_, "Goo")) then
								scoreB += 3
							elseif not findMatch(rbc.all, task_) and not (not string.find(task_, "Make") and not string.find(task_, "Collect") or not string.find(task_, "Honey") and not string.find(task_, "Pollen")) then
								scoreB += 8
							end
						end

						if not (not (scoreA < -14) or not (scoreB < -14)) then
							v134 = true
						end

						return scoreA > scoreB or scoreA == scoreB and buttonA.reward > buttonB.reward
					end)

					if not v134 and not (not cfg.rbc.rerollquests or not (cfg.rbc.rerollmin <= tonumber(string.match(rbc.challenge.MainFrame.RoundLabel.Text, "%d+")))) then
						v134 = true

						for _, task_ in ipairs(questButtons[1].tasks) do
							if not (not findMatch(rbc[string.lower(cfg.rbc.preset)], task_) and not findMatch(rbc[string.lower(cfg.rbc.preset) .. "pollen"], task_) and not findMatch(rbc.white, task_) and not findMatch(rbc.whitepollen, task_) and not (not findMatch(rbc.all, task_) and not (not string.find(task_, "Make") and not string.find(task_, "Collect") or not string.find(task_, "Goo")) or not findMatch(rbc.all, task_) and not (not string.find(task_, "Make") and not string.find(task_, "Collect") or not string.find(task_, "Honey") and not string.find(task_, "Pollen")))) then
								v134 = nil
								break
							end
						end
					end

					if not (not v134 or not box.RerollButton.Visible or box.RerollButton.BackgroundTransparency ~= 0) then
						if rbc.reroll then
							local reroll = rbc.reroll
							local elapsed = os.clock() - reroll

							if elapsed < 0.25 then
								task.wait(0.25 - elapsed)
							end
						end

						logger.log("Rerolling quests")
						local rerollButton = box.RerollButton
						local text = rerollButton.Text1.Text
						local now = os.clock()
						rbc.reroll = now
						gameApi:Event("RoboBearReroll")

						while not (text ~= rerollButton.Text1.Text or not (os.clock() - now < 2)) do
							RunService.Heartbeat:Wait()
						end

						task.wait(0.25)
						error("return", 0)
					end

					if rbc.questselect then
						local questselect = rbc.questselect
						local elapsed = os.clock() - questselect

						if elapsed < 0.3 then
							task.wait(0.3 - elapsed)
						end
					end

					local now = os.clock()
					rbc.questselect = now
					gameApi:Event("RoboBearQuestSelect", questButtons[1].index)

					while not (not questSelectScreen.Visible or not (os.clock() - now < 2)) do
						RunService.Heartbeat:Wait()
					end
				end

				local attempts = 0

				while not (not (attempts < 5) or not beeSelectScreen.Visible) do
					local v134 = nil
					attempts += 1

					for _, child in ipairs(beeSelectScreen.ButtonFrame:GetChildren()) do
						if not (not string.find(child.Name, "Button") or not child.Visible) then
							local text = child.Text1.Text
							local beeLevel = tonumber(string.match(text, "%d+")) or 1
							local isGifted = string.find(text, "★", 1, true) ~= nil
							local beeName = string.gsub(string.gsub(string.gsub(text, "★ ", ""), " %(Lvl %d+%)", ""), " Bee", "")
							local v138 = rbc[string.lower(cfg.rbc.preset) .. "bees"][beeName]
							local hasBeequip = string.find(child.Text2.Text, "Beequip: None") == nil
							local hasMutation = string.find(child.Text2.Text, "Mutation: None") == nil

							if not v134 or not (not v138 or not (v138 < v134.priority) and (v138 ~= v134.priority or not (not v134.gifted and isGifted or not v134.beequip and hasMutation or not v134.mutated and not v134.beequip and hasBeequip or not v134.mutated and not v134.beequip and not (v134.gifted ~= isGifted or not (v134.lvl < beeLevel))))) then
								v134 = {
									button = child,
									index = tonumber(string.match(child.Name, "%d+")) or 1,
									priority = v138 or 51,
									beequip = hasMutation,
									mutated = hasBeequip,
									gifted = isGifted,
									lvl = beeLevel,
								}
							end
						end
					end

					if not (not cfg.rbc.rerollbees or not box.RerollButton.Visible or box.RerollButton.BackgroundTransparency ~= 0 or not (rbc.rerollbeesround ~= box.TitleBar.Title.Text or rbc.rerollbees < cfg.rbc.rerollbeesmax)) then
						local foundBeeIcon = nil

						for _, child in ipairs(rbc.frame.MainFrame.BeeLog:GetChildren()) do
							if not (child.Name ~= "BIcon" or child.Image ~= "rbxassetid://11871422222") then
								foundBeeIcon = true
								break
							end
						end

						if not foundBeeIcon then
							if rbc.reroll then
								local reroll = rbc.reroll
								local sinceReroll = os.clock() - reroll

								if sinceReroll < 0.25 then
									task.wait(0.25 - sinceReroll)
								end
							end

							logger.log("Rerolling bees")
							local rerollButton = box.RerollButton
							local text = rerollButton.Text1.Text
							local now = os.clock()
							rbc.reroll = now

							if rbc.rerollbeesround ~= box.TitleBar.Title.Text then
								rbc.rerollbees = 1
							else
								rbc.rerollbees = rbc.rerollbees and rbc.rerollbees + 1 or 1
							end

							rbc.rerollbeesround = box.TitleBar.Title.Text
							gameApi:Event("RoboBearReroll")

							while not (text ~= rerollButton.Text1.Text or not (os.clock() - now < 2)) do
								RunService.Heartbeat:Wait()
							end

							task.wait(0.25)
							error("return", 0)
						end
					end

					if rbc.beeselect then
						local beeselect = rbc.beeselect
						local sinceBeeSelect = os.clock() - beeselect

						if sinceBeeSelect < 0.3 then
							task.wait(0.3 - sinceBeeSelect)
						end
					end

					local text = rbc.frame.MainFrame.ActiveBeesTxt.Text
					local now = os.clock()
					rbc.beeselect = now
					gameApi:Event("RoboBearBeeSelect", v134 and v134.index or 1)

					while not (text ~= rbc.frame.MainFrame.ActiveBeesTxt.Text or not (os.clock() - now < 2)) do
						RunService.Heartbeat:Wait()
					end
				end

				if not (not upgradeSelectScreen.Visible or not cfg.rbc.cogupgrades and not cfg.rbc.upgradesenabled) then
					local canRerollUpgrades = true

					for _, child in ipairs(upgradeSelectScreen.ButtonFrame:GetChildren()) do
						if not (not string.find(child.Name, "Button") or not child.Visible or not child.TextTitle.Visible) then
							local pickUpgrade = cfg.rbc.cogupgrades and not child.FadeOut.Visible and findMatch(rbc.cogupgrades, child.TextTitle.Text)

							if not pickUpgrade and not (not cfg.rbc.upgradesenabled or not cfg.rbc.upgrades) then
								local roundNumber = tonumber(string.match(box.TitleBar.Title.Text, "%d+"))
								local upgradeLevel = tonumber(string.match(child.TextTitle.Text, "LVL (%d+)"))
								local upgradeName = string.gsub(string.gsub(string.match(child.TextTitle.Text, "%[.-%]") or "", "%[", ""), "%]", "")
								local upgradeSettings = cfg.rbc.upgrades[upgradeName]

								if not upgradeLevel or not roundNumber then
									logger.warn("Failed to get info for", upgradeName, "Level:", upgradeLevel, "Round:", roundNumber)
								elseif not (not upgradeSettings or not upgradeSettings[1] or not (not not (upgradeLevel <= upgradeSettings[3]) and (not upgradeSettings[4] or not upgradeSettings[4]["Round " .. roundNumber]))) then
									if not child.FadeOut.Visible then
										logger.log("Upgrading", upgradeName, "to level", upgradeLevel)
										pickUpgrade = true
									else
										local lockButton = upgradeSelectScreen.LockFrame["Button" .. (tonumber(string.match(child.Name, "%d+")) or 1)]
										canRerollUpgrades = nil

										if not (lockButton.ImageTransparency == 0 or not upgradeSettings[2]) then
											logger.log("Locking upgrade", upgradeName)
											local now = os.clock()

											while not (lockButton.ImageTransparency == 0 or not (os.clock() - now < 2)) do
												input:pressButton(lockButton, true, true)
											end
										end
									end
								end
							end

							if pickUpgrade then
								if rbc.upgrade then
									local upgrade = rbc.upgrade
									local sinceUpgrade = os.clock() - upgrade

									if sinceUpgrade < 0.3 then
										task.wait(0.3 - sinceUpgrade)
									end
								end

								local now = os.clock()
								rbc.upgrade = now
								gameApi:Event("RoboBearUpgradeSelect", tonumber(string.match(child.Name, "%d+")) or 1)

								while not (not child.Visible or not child.TextTitle.Visible or not (os.clock() - now < 2)) do
									RunService.Heartbeat:Wait()
								end
							end
						end
					end

					if not (not canRerollUpgrades or not cfg.rbc.rerollupgrades or not box.RerollButton.Visible or box.RerollButton.BackgroundTransparency ~= 0 or not (rbc.rerollupground ~= box.TitleBar.Title.Text or rbc.rerollupg < cfg.rbc.rerollupgmax)) then
						if rbc.reroll then
							local reroll = rbc.reroll
							local sinceUpgradeReroll = os.clock() - reroll

							if sinceUpgradeReroll < 0.25 then
								task.wait(0.25 - sinceUpgradeReroll)
							end
						end

						logger.log("Rerolling upgrades")
						local rerollButton = box.RerollButton
						local text = rerollButton.Text1.Text
						local now = os.clock()
						rbc.reroll = now

						if rbc.rerollupground ~= box.TitleBar.Title.Text then
							rbc.rerollupg = 1
						else
							rbc.rerollupg = rbc.rerollupg and rbc.rerollupg + 1 or 1
						end

						rbc.rerollupground = box.TitleBar.Title.Text
						gameApi:Event("RoboBearReroll")

						while not (text ~= rerollButton.Text1.Text or not (os.clock() - now < 2)) do
							RunService.Heartbeat:Wait()
						end

						task.wait(0.25)
						error("return", 0)
					end
				end

				if startRoundButton.Visible then
					if rbc.starttime then
						local starttime = rbc.starttime
						local sinceStartRound = os.clock() - starttime

						if sinceStartRound < 0.25 then
							task.wait(0.25 - sinceStartRound)
						end
					end

					local now = os.clock()
					rbc.starttime = now

					if visible then
						v132 = tonumber(string.match(box.EndScreen.InfoLbl.Text, "Rounds Completed: (%d+)")) or 25

						if rbc.disableroundend then
							controls["Auto RBC"].Set(false)
							rbc.disableroundend = nil
						end
					end

					gameApi:Event(visible and "RoboBearClaimRewards" or "RoboBearRoundStart")

					if visible then
						secureCall(gameApi.RoboBearGuiClose)
					end

					while not (not rbc.frame.Visible or not (os.clock() - now < 2)) do
						if RunService.Heartbeat:Wait() then
							RunService.Heartbeat:Wait()
							continue
						end
						break
					end
				end
			end

			local now = os.clock()

			if not visible then
				while not rbc:IsChallengeActive() and os.clock() - now < 2 do
					RunService.Heartbeat:Wait()
				end
			elseif v132 > 4 then
				while not rewardsPopUp.Visible and os.clock() - now < 2 do
					RunService.Heartbeat:Wait()
				end
			end

			if cfg.rbc.enabled or (not visible and rbc:IsChallengeActive()) then
				rbcAmuletCheck()
			end
		elseif rbc:IsChallengeActive() then
			if not rbc.disableusedrives and not (not cfg.rbc.usedrives.Blue and not cfg.rbc.usedrives.Red and not cfg.rbc.usedrives.White and not cfg.rbc.usedrives.Glitched) then
				local exitTo = nil

				for _, child in ipairs(rbc.frame.MainFrame.BeeLog:GetChildren()) do
					if not (child.Name ~= "BIcon" or child.Image ~= "rbxassetid://11871422222") then
						exitTo = 1
						break
					end
				end

				if exitTo == 1 then
					local now = os.clock()

					while rbc:IsChallengeActive() and os.clock() - now < 300 do
						if RunService.Heartbeat:Wait() then
							local hasSpareDrive = nil

							for k in pairs(cfg.rbc.usedrives) do
								local driveCount = inventory:Get(k .. " Drive", true) or 0
								inventory.time[k .. " Drive"] = nil

								if driveCount > 1 then
									hasSpareDrive = true
								end

								if driveCount > 0 and inventory:Use(k .. " Drive", true) then
									task.wait(0.25)
								end
							end

							if hasSpareDrive then
								task.wait(0.5)
								getHumanoid().Health = 0
								localPlayer.CharacterAdded:Wait()
								task.wait(1)
								continue
							end
						end

						break
					end
				end

				rbc.disableusedrives = true
			end

			local mainFrame = rbc.challenge.MainFrame
			local currentRound = tonumber(string.match(mainFrame.RoundLabel.Text, "%d+")) or 25
			rbc.disableroundend = nil

			if not cfg.rbc.disableroundend or not (cfg.rbc.maxround <= currentRound) then
				if not (not cfg.rbc.stoproundend or not (cfg.rbc.maxround < currentRound)) then
					if rbc.starttime then
						local starttime = rbc.starttime
						local sinceStartClick = os.clock() - starttime

						if sinceStartClick < 0.25 then
							task.wait(0.25 - sinceStartClick)
						end
					end

					local now = os.clock()
					gameApi:Event("RoboBearRoundEnd", true)

					while rbc:IsChallengeActive() and os.clock() - now < 2 do
						RunService.Heartbeat:Wait()
					end

					error("return", 0)
				end
			else
				rbc.disableroundend = true
			end

			if not (not cfg.toys.stickerstacker or not (not not (state.bees >= 15) and not buffs["Sticker Stacker"])) then
				local ok3 = not toyUse.time["Sticker Stacker"]

				if not ok3 then
					local stickerStacker = toyUse.time["Sticker Stacker"]
					ok3 = not not (os.clock() - stickerStacker > 30)
				end

				if ok3 then
					useToyTimed("Sticker Stack")
				end
			end

			local now = os.clock()
			local incompleteLabels = {}
			local convertTasks = {}
			local cogmowerTasks = {}
			local megaMechsquitoTasks = {}
			local mechsquitoTasks = {}
			local gooTasks = {}
			local pollenTasks = {}

			for _, child in ipairs(mainFrame.TaskFrame:GetChildren()) do
				if not (not string.find(child.Name, "ProgressBar") or not child.Visible) then
					local textLabel = child.TextLabel
					local text = textLabel.Text

					if not string.find(text, "Complete") then
						table.insert(incompleteLabels, textLabel)

						if not (not string.find(text, "Collect") and not string.find(text, "Make") or not string.find(text, "Pollen") and not string.find(text, "Honey")) then
							local text2 = findMatch(questData.pollentypes, text)

							table.insert(pollenTasks, {
								Text = textLabel,
								Pollen = text2 and findMatch({ "Blue", "Red", "White" }, text2) or nil,
								Field = findMatch(availableFields, text, true),
							})
						elseif not (not string.find(text, "Collect") or not string.find(text, "Goo")) then
							local text2 = findMatch(questData.pollentypes, text)

							table.insert(gooTasks, {
								Text = textLabel,
								Pollen = text2 and findMatch({ "Blue", "Red", "White" }, text2) or nil,
								Field = findMatch(availableFields, text, true),
							})
						elseif string.find(text, "Convert") then
							table.insert(convertTasks, textLabel)
						elseif string.find(text, "Defeat") then
							if string.find(text, "Cogmower") then
								table.insert(cogmowerTasks, textLabel)
							elseif not string.find(text, "Mega Mechsquito") then
								if string.find(text, "Mechsquito") then
									table.insert(mechsquitoTasks, textLabel)
								end
							else
								table.insert(megaMechsquitoTasks, textLabel)
							end
						end
					end
				end
			end

			table.sort(pollenTasks, function(taskA, taskB)
				return rbc.Priority(taskA, cfg.rbc.preset) < rbc.Priority(taskB, cfg.rbc.preset)
			end)

			local exitTo2 = nil

			while true do
				if not rbc:IsChallengeActive() or not (os.clock() - now < 300) then
					exitTo2 = 1
					break
				else
					if not RunService.Heartbeat:Wait() then
						exitTo2 = 1
						break
					else
						local v140 = nil
						local needGumdrops = nil
						local hasPollenQuest = nil

						for _, convertTask in ipairs(convertTasks) do
							if not string.find(convertTask.Text, "Complete") then
								if bagPercent() > 50 then
									convertHoney()
									break
								else
									local value = localPlayer.CoreStats.Pollen.Value
									if tonumber(string.match(string.gsub(convertTask.Text, ",", ""), "%d+")) < value then
										convertHoney()
										break
									end
								end
							end
						end

						local cogmowerTask = nil

						for _, cogTaskEntry in ipairs(cogmowerTasks) do
							if not string.find(cogTaskEntry.Text, "Complete") then
								cogmowerTask = cogTaskEntry
								break
							end
						end

						if not cogmowerTask and (not cfg.rbc.goldcogmowers or not (currentRound < 20)) or not rbc:HandleCogmowers(cogmowerTask) then
							if not cfg.convert.convertHoney and not cfg.convert.convertHiveBalloon or not shouldConvert(true) then
								if not (not cfg.toys.stickerstacker or not (not not (state.bees >= 15) and not buffs["Sticker Stacker"])) then
									local ok4 = not toyUse.time["Sticker Stacker"]

									if not ok4 then
										local stickerStacker = toyUse.time["Sticker Stacker"]
										ok4 = not not (os.clock() - stickerStacker > 30)
									end

									if ok4 then
										useToyTimed("Sticker Stack")
									end
								end

								for _, pollenTask in ipairs(pollenTasks) do
									if not string.find(pollenTask.Text.Text, "Complete") then
										if not (not pollenTask.Field and not pollenTask.Pollen) then
											v140 = { Field = pollenTask.Field, Pollen = pollenTask.Pollen }
										end

										hasPollenQuest = true
										break
									end
								end

								if not v140 and cfg.rbc.preset == "Red" or not (not v140 or v140.Pollen ~= "Red") then
									local homepageMatched = nil

									if cfg.rbc.homepage then
										for _, child in ipairs(rbc.frame.MainFrame.UpgradeLog:GetChildren()) do
											if child.Name == "UGEntry" then
												local text = child.TitleLbl.Text

												if not (not string.find(text, "Homepage") or not (cfg.rbc.homepagemin <= tonumber(string.match(text, "%d+")))) then
													homepageMatched = true
													v140 = { Field = "Mushroom Field", Pollen = "Red" }
												end

												break
											end
										end
									end

									if not homepageMatched then
										v140 = { Field = cfg.rbc.bestredfield, Pollen = "Red" }
									end
								elseif not v140 and cfg.rbc.preset == "Blue" or not (not v140 or v140.Pollen ~= "Blue") then
									local homepageMatched = nil

									if cfg.rbc.homepage then
										for _, child in ipairs(rbc.frame.MainFrame.UpgradeLog:GetChildren()) do
											if child.Name == "UGEntry" then
												local text = child.TitleLbl.Text

												if not (not string.find(text, "Homepage") or not (cfg.rbc.homepagemin <= tonumber(string.match(text, "%d+")))) then
													homepageMatched = true
													v140 = { Field = "Blue Flower Field", Pollen = "Blue" }
												end

												break
											end
										end
									end

									if not homepageMatched then
										if not (cfg.rbc.bestbluefield ~= "Stump Field" or mobCooldown(monsterSpawners.StumpSnail)) then
											cfg.rbc.bestbluefield = "Pine Tree Forest"
										end

										v140 = { Field = cfg.rbc.bestbluefield, Pollen = "Blue" }
									end
								elseif not v140 and cfg.rbc.preset == "White" or not (not v140 or v140.Pollen ~= "White") then
									local homepageMatched = nil

									if cfg.rbc.homepage then
										for _, child in ipairs(rbc.frame.MainFrame.UpgradeLog:GetChildren()) do
											if child.Name == "UGEntry" then
												local text = child.TitleLbl.Text

												if not (not string.find(text, "Homepage") or not (cfg.rbc.homepagemin <= tonumber(string.match(text, "%d+")))) then
													homepageMatched = true
													v140 = { Field = "Dandelion Field", Pollen = "White" }
												end

												break
											end
										end
									end

									if not homepageMatched then
										if not (cfg.rbc.bestwhitefield ~= "Coconut Field" or mobCooldown(monsterSpawners.CoconutCrab)) then
											cfg.rbc.bestwhitefield = "Spider Field"
										end

										v140 = { Field = cfg.rbc.bestwhitefield, Pollen = "White" }
									end
								end

								if not (not cfg.rbc.mask and not cfg.rbc.tool) then
									local pollen = v140.Pollen and string.lower(v140.Pollen) or v140.Field == "Mountain Top Field" and (cfg.rbc.preset == "Red" or cfg.rbc.preset == "Blue") and string.lower(cfg.rbc.preset) or findMatch(rbc.red, v140.Field) and "red" or findMatch(rbc.blue, v140.Field) and "blue" or findMatch(rbc.white, v140.Field) and "white"

									if not (not pollen or not cfg.rbc.mask) then
										if not localPlayer.Character:FindFirstChild(cfg.rbc[pollen .. "mask"]) then
											equipAccessory(cfg.rbc[pollen .. "mask"], true)
										end
									end

									if not (not pollen or not cfg.rbc.tool) then
										if not localPlayer.Character:FindFirstChild(cfg.rbc[pollen .. "tool"]) then
											equipCollector(cfg.rbc[pollen .. "tool"], true)
										end
									end

									if distanceTo(locations.GummyBearShop) < 500 then
										getHumanoid().Health = 0
										localPlayer.CharacterAdded:Wait()
										task.wait(1)
									end
								end

								if cfg.rbc.goomethod == "Gumdrops" then
									for _, gooTask in ipairs(gooTasks) do
										if not string.find(gooTask.Text.Text, "Complete") and (not gooTask.Pollen and not gooTask.Field or not (gooTask.Field ~= v140.Field and (not gooTask.Pollen or gooTask.Pollen ~= v140.Pollen))) then
											needGumdrops = true
										end
									end
								end

								reportStatus(1, v140.Field)
								if logger.setTask then logger.setTask("RBC", "Farm @ " .. tostring(v140.Field)) end
								setField(v140.Field)
								goToField()

								if not (v140.Field ~= "Mountain Top Field" or not tracked.mondo) then
									killMondo(true, true)
								end

								if cfg.combat.avoidmobs then
									getAggroMobs()
								end

								if not (not cfg.autofarm.autosprinkler or farmState.field == v140.Field) then
									farmState:Handle()
								end

								logger.stingerRoute(cfg.rbc.materialsenabled and cfg.rbc.materials.Stinger and cfg.rbc.materials.Stinger[1] and "RBC" or "RBC (Off)")
								if not cfg.rbc.materialsenabled or not cfg.rbc.materials.Stinger or not cfg.rbc.materials.Stinger[1] then
									if cfg.rbc.materialsenabled then
										useItems({
											RBC = true,
											Field = hasPollenQuest,
											Round = "Round " .. tonumber(string.match(mainFrame.RoundLabel.Text, "%d+")),
										})
									end
								else
									local mobFlags = {}

									for _, cogTaskItem in ipairs(cogmowerTasks) do
										if not string.find(cogTaskItem.Text, "Complete") then
											mobFlags["Quest Cogmowers"] = true
											break
										end
									end

									for _, megaTaskItem in ipairs(megaMechsquitoTasks) do
										if not string.find(megaTaskItem.Text, "Complete") then
											mobFlags["Quest Mega Mechsquitoes"] = true
											break
										end
									end

									for _, mechTaskItem in ipairs(mechsquitoTasks) do
										if not string.find(mechTaskItem.Text, "Complete") then
											mobFlags["Quest Mechsquitoes"] = true
											break
										end
									end

									for k in pairs(tracked.cogs) do
										local Body = k:FindFirstChild("Body")

										if Body then
											local field = getFieldAt(Body.Position)
											if not (not field or field.Name ~= v140.Field) then
												mobFlags["Field Cogmowers"] = true
												break
											end
										end
									end

									for k in pairs(tracked.mech) do
										local Body = k:FindFirstChild("Body")

										if Body then
											local field = getFieldAt(Body.Position)
											if not (not field or field.Name ~= v140.Field) then
												mobFlags["Field Mechsquitoes"] = true
												break
											end
										end
									end

									for k in pairs(tracked.megamech) do
										local Body = k:FindFirstChild("Body")

										if Body then
											local field = getFieldAt(Body.Position)
											if not (not field or field.Name ~= v140.Field) then
												mobFlags["Field Mega Mechsquitoes"] = true
												break
											end
										end
									end

									for k in pairs(tracked.cogturrets) do
										local Body = k:FindFirstChild("Body")

										if Body then
											local field = getFieldAt(Body.Position)
											if not (not field or field.Name ~= v140.Field) then
												mobFlags.Cogturrets = true
												break
											end
										end
									end

									useItems({
										RBC = true,
										Mobs = mobFlags,
										Field = hasPollenQuest,
										Round = "Round " .. tonumber(string.match(mainFrame.RoundLabel.Text, "%d+")),
									})
								end

								if needGumdrops then
									useItems({ Skip = true, Gumdrops = true })
								end

								if cfg.face.shiftlock then
									input:handleShiftLock(true)
								end

								local avoidMap = {}
								local position2 = nil

								for k in pairs(tracked.cogturrets) do
									local Body = k:FindFirstChild("Body")

									if Body then
										local field = getFieldAt(Body.Position)

										if not (not field or field.Name ~= v140.Field) then
											avoidMap[Body.Position] = 15
											position2 = position2 or Body.Position
										end
									end
								end

								for k in pairs(tracked.goldcogs) do
									local Body = k:FindFirstChild("Body")

									if Body then
										local field = getFieldAt(Body.Position)

										if not (not field or field.Name ~= v140.Field) then
											avoidMap[Body.Position] = 20
											position2 = position2 or Body.Position
										end
									end
								end

								for k in pairs(tracked.cogs) do
									local Body = k:FindFirstChild("Body")

									if Body then
										local field = getFieldAt(Body.Position)

										if not (not field or field.Name ~= v140.Field) then
											avoidMap[Body.Position] = 20
											position2 = position2 or Body.Position
										end
									end
								end

								local lfeGroups2 = rbc.GetTrackedFlying()
								if lfeGroups2 then
									for k, entityGroup in pairs(lfeGroups2) do
										if not (k == "Bee" or k == "Mechsquito") and type(entityGroup) == "table" then
											for k2 in pairs(entityGroup) do
												if k2.Alive and k2.Pos then
													local field = getFieldAt(k2.Pos)

													if not (not field or field.Name ~= v140.Field) then
														avoidMap[k2.Pos] = 20
														position2 = position2 or k2.Pos

														if not (not k2.Moving or not k2.PosNext) then
															rbc.Avoid(avoidMap, k2.Pos, k2.PosNext, 10)
														end
													end
												end
											end
										end
									end
								end

								for k in pairs(tracked.cogsaws) do
									rbc.Avoid(avoidMap, k.Start, k.End, 10)
								end

								if logger.damage and logger.damage.on then logger.damage.route(avoidMap,position2~=nil) end
								if not position2 then
									if next(avoidMap) ~= nil then
										farmStep({ rbc = true, avoid = avoidMap, skipoverlap = true })
									else
										farmStep({ rbc = true })
									end
								else
									farmStep({
										rbc = true,
										avoid = avoidMap,
										skipoverlap = true,
										origin = position2,
										range = 50,
									})
								end
							elseif shouldConvert() then
								convertHoney()
							end

							continue
						end
					end

					break
				end
			end

			if exitTo2 ~= 1 then
				rbcAmuletCheck()
				return
			end

			if cfg.rbc.enabled then
				task.wait(0.2)
				rbcAmuletCheck()
			end
		elseif not (not inventory:Has({ ["Robo Pass"] = 1 }, true) and not inventory:Has({ Cog = 1 })) then
			if rbc.disableroundend then
				controls["Auto RBC"].Set(false)
				rbc.disableroundend = nil
				rbc.DefaultMask()
				return
			end

			if not (not cfg.combat.killcrab or state.bees ~= 35) then
				local ok2 = not toyUse.time.crab

				if not ok2 then
					local crab = toyUse.time.crab
					ok2 = not not (os.clock() - crab > 600)
				end

				if ok2 then
					if not mobCooldown(monsterSpawners.CoconutCrab) then
						v127()
					end
				end
			end

			if cfg.puffshrooms.enabled then
				farmPuffshroom()
			end

			if (not cfg.autofarm.autopopstar or not buffs["Pop Star Aura"] and not buffs["Tidal Surge"]) and (not cfg.autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) and (not cfg.autofarm.autogummystar or not buffs["Gummy Star Aura"]) then
				if not (not cfg.autofarm.farmfireflies or not (Lighting.ClockTime >= 19 or not not (Lighting.ClockTime <= 5))) then
					nightMemoryMatch()
				end

				if cfg.sprouts.enabled then
					farmSprouts()
				end

				local interrupt = cfg.toys.interrupt or state.conversions >= cfg.toys.conversions
				local intwhitelist = cfg.toys.intwhitelist

				if not interrupt and not intwhitelist then
					if not (not cfg.toys.enabled or not cfg.toys.wealthclock) then
						toyUse:Do("Wealth Clock")
					end
				else
					if not (not interrupt and not intwhitelist.Combat) then
						v128()
					end

					if not (not cfg.planters.enabled or not interrupt and not intwhitelist.Planters) then
						planterRewards()
					end

					if not (not cfg.toys.enabled or not interrupt and not intwhitelist.Toys) then
						useDispensers()
					end

					if interrupt then
						state.conversions = 0
					end
				end
			end

			if cfg.rbc.precise then
				local activeChallenge = gameApi:Cache({ "RoboChallenges", "ActiveChallenge" })
				local precision = buffs.Precision

				if (cfg.rbc.precisemin == 1 or not (not activeChallenge or not (cfg.rbc.precisemin <= activeChallenge.Round))) and (not precision or precision.Text.Text ~= "x10" or precision.Percent.Size.Y.Scale < 0.5) then
					logger.log("Maintaining 10x Precision")
					setField("Rose Field")
					local now = os.clock()

					while not (not (os.clock() - now < 90) or not (not buffs.Precision or buffs.Precision.Text.Text ~= "x10" or buffs.Precision.Percent.Size.Y.Scale < 0.5)) do
						if not RunService.Heartbeat:Wait() then
							break
						end

						if not cfg.convert.convertHoney and not cfg.convert.convertHiveBalloon or not shouldConvert(true) then
							reportStatus(1, "Rose Field")
							goToField()

							if cfg.combat.avoidmobs then
								getAggroMobs()
							end

							if not (not cfg.autofarm.autosprinkler or farmState.field == currentField.Name) then
								farmState:Handle()
							end

							if cfg.face.shiftlock then
								input:handleShiftLock(true)
							end

							farmStep({ nowait = true })
						elseif shouldConvert() then
							convertHoney()
						end
					end
				end
			end

			local buyAttempts = 0
			local cacheData = gameApi:Cache()
			local Cog = inventory:Get("Cog", true) or 0
			inventory.time.Cog = nil

			while Cog >= 50 and buyAttempts < 5 do
				if RunService.Heartbeat:Wait() then
					buyAttempts += 1
					local bestDrive = nil

					for k in pairs(cfg.rbc.buydrives) do
						local driveCount = inventory:Get(k .. " Drive", true) or 0
						inventory.time[k .. " Drive"] = nil

						if not (not (driveCount < 5) or not ((not bestDrive or not ((not (driveCount < bestDrive.amount) or k == "Glitched") and (bestDrive.drive ~= "Glitched" or k == "Glitched"))) and (k ~= "Glitched" or not (Cog < 100)))) then
							bestDrive = { drive = k, amount = driveCount }
						end
					end

					if bestDrive then
						local drivePurchase = { Category = "Bundle", Type = "Robo Bear " .. bestDrive.drive .. " Drive", Amount = 1 }

						if (bestDrive.drive ~= "Glitched" or cacheData.RoboChallenges.HighestRound > 14) and gameApi:CanBuy(cacheData, nil, drivePurchase) then
							local vector2 = Vector3.new(-473, 61, 111)
							logger.log("Buying", bestDrive.drive, "Drive")

							if distanceTo(vector2) > 10 then
								goTo(vector2, "Digital Bee Shop")
							end

							task.wait(0.25)
							gameApi:Event("ItemPackageEvent", "Purchase", drivePurchase)
							cacheData = gameApi:CacheUpdate()
							Cog = inventory:Get("Cog") or 0
							inventory.time.Cog = nil
						end

						continue
					end
				end

				break
			end

			local dialog = gameGui.Dialog
			local roboBear = workspace.NPCs["Robo Bear"]
			goTo(roboBear.Platform.Position, "Robo Bear")

			if not (not rbc.frame.Visible and (not rewardsPopUp.Visible or not string.find(rewardsPopUp.AmuletFrame.Title.Text, "Cog Amulet"))) then
				handleAmuletPopup(rbc.frame)
			end

			input:open(dialog, "Robo Bear", "NPCs", roboBear)
			local optionFrame = dialog.OptionFrame

			if not (not optionFrame.Visible or not optionFrame.Option2.Visible) then
				input:pressButton(optionFrame.Option2, true, true)
				local now = os.clock()

				while not string.find(dialog.TextBox.Text, "BEEP") and not string.find(dialog.TextBox.Text, "Welcome User") and os.clock() - now < 2 do
					RunService.Heartbeat:Wait()
				end
			end

			if not string.find(dialog.TextBox.Text, "BEEP") and not string.find(dialog.TextBox.Text, "Welcome User") then
				skipDialog(dialog, true)
				if rbc:IsChallengeActive() then
					return
				end
				logger.warn(string.format("RBC: Auto RBC disabled (Robo Bear dialog: '%s')", tostring(dialog.TextBox.Text or "")))
				controls["Auto RBC"].Set(false)
				rbc.DefaultMask()
			else
				local optionFrame2 = dialog.OptionFrame
				local now = os.clock()

				while not (not dialog.Visible or not (os.clock() - now < 10)) do
					if not optionFrame2.Visible then
						local incrementDialogue = localPlayer.PlayerGui.Camera.Controllers.NPC.IncrementDialogue
						secureCall(incrementDialogue.Invoke, incrementDialogue)
						RunService.Heartbeat:Wait()
					else
						input:pressButton(string.find(optionFrame2.Option1.Text, "Give Present") and optionFrame2.Option2 or optionFrame2.Option1, true, true)
					end
				end

				local now2 = os.clock()

				while not rbc.frame.Visible and os.clock() - now2 < 2 do
					RunService.Heartbeat:Wait()
				end

				if rbc.frame.Visible then
					rbc.disableusedrives = nil
					rbcAmuletCheck()
				end
			end
		elseif not cfg.rbc.buypass or not (state.bees >= 30) then
			if not (not cfg.rbc.mask and not cfg.rbc.tool) then
				rbc.DefaultMask()
			end
		else
			local ok = cfg.rbc.passcooldown == 0 or not rbc.pass

			if not ok then
				local pass = rbc.pass
				ok = cfg.rbc.passcooldown * 60 < os.clock() - pass
			end

			if ok then
				if not inventory:Has({ Ticket = 50, ["Robo Pass"] = "lessthan10" }) or not toyUse:Do("Robo Pass Dispenser") then
					if not (not cfg.rbc.mask and not cfg.rbc.tool) then
						rbc.DefaultMask()
					end
				else
					inventory.time["Robo Pass"] = nil
					inventory.time.Ticket = nil
					rbc.pass = os.clock()
					task.wait(0.2)
					rbcAmuletCheck()
				end
			elseif not (not cfg.rbc.mask and not cfg.rbc.tool) then
				rbc.DefaultMask()
			end
		end
	end

	local function findPartyMob(targetField)
		local partyMobTrackers = {
			["Party Cogmower"] = "partycog",
			["Party Cogturret"] = "partycogturret",
			["Party Mechsquito"] = "partymech",
			["Party Mega Mechsquito"] = "partymegamech",
		}

		local closestMob = nil

		for _, mobName in ipairs({ "Party Cogmower", "Party Cogturret", "Party Mechsquito", "Party Mega Mechsquito" }) do
			if not cfg.beesmas.partymobsbl2 or not cfg.beesmas.partymobsbl2[mobName] then
				for k in pairs(tracked[partyMobTrackers[mobName]]) do
					local Body = k:FindFirstChild("Body")

					if Body then
						local field = getFieldAt(Body.Position)

						if not (not field or not (not targetField and availableFields[field.Name] or field.Name == targetField)) then
							local distance = distanceTo(Body.Position)

							if not closestMob or distance < closestMob.d then
								closestMob = { name = mobName, d = distance, v = Body, field = field.Name }
							end
						end
					end
				end

				if not closestMob then
					continue
				end
				return closestMob
			end
		end
	end

	local doRoboParty

	doRoboParty = function()
		local partyMob = findPartyMob()

		if partyMob then
			if not (not cfg.combat.demonmask or not cfg.combat.dmwhitelist or not cfg.combat.dmwhitelist["Robo Party"]) then
				if not localPlayer.Character:FindFirstChild("Demon Mask") then
					equipAccessory("Demon Mask")
				end
			end

			local now = os.clock()
			local field = partyMob.field
			local name = partyMob.name
			if logger.setTask then logger.setTask("Event", "Robo Party · " .. tostring(partyMob.name) .. " @ " .. tostring(field)) end
			logger.log("Robo Party: Killing", partyMob.name, "in", field)
			reportStatus(3)
			setField(field)

			while os.clock() - now < 4 do
				if not RunService.Heartbeat:Wait() then
					break
				end

				if partyMob then
					now = os.clock()
				end

				partyMob = findPartyMob(field)

				if not (not partyMob or partyMob.name == name) then
					if logger.setTask then logger.setTask("Event", "Robo Party · " .. tostring(partyMob.name) .. " @ " .. tostring(field)) end
			logger.log("Robo Party: Killing", partyMob.name, "in", field)
					name = partyMob.name
				end

				if field ~= "Mountain Top Field" or not tracked.mondo then
					local avoidMap = {}
					goToField()

					if not (not cfg.autofarm.autosprinkler or farmState.field == field) then
						farmState:Handle()
					end

					for _, trackerKey in ipairs({ "partymech", "partycog", "partycogturret", "partymegamech" }) do
						for k in pairs(tracked[trackerKey]) do
							local Body = k:FindFirstChild("Body")

							if Body then
								avoidMap[Body.Position] = 20
							end
						end
					end

					local roboParty = cfg.combat.stingers and cfg.combat.wlstingers and cfg.combat.wlstingers["Robo Party"]
					local roboParty2 = cfg.combat.starsaw and cfg.combat.wlstarsaw and cfg.combat.wlstarsaw["Robo Party"]

					logger.stingerRoute((roboParty or roboParty2) and "Combat" or "Combat (Off)")
					if not (not roboParty and not roboParty2) then
						useItems({ Skip = true, Stingers = roboParty, Starsaw = roboParty2 })
					end

					farmStep({ combatStep = true,
						loot = true,
						avoid = avoidMap,
						origin = partyMob and partyMob.v.Position or nil,
						range = partyMob and 34 or nil,
					})
				else
					killMondo(true, true)
				end
			end

			error("return", 0)
		end

		if not (not cfg.beesmas.partyspawn or not toyUse:Do("Robo Party Cake", true)) then
			if not (not cfg.combat.demonmask or not cfg.combat.dmwhitelist or not cfg.combat.dmwhitelist["Robo Party"]) then
				if not localPlayer.Character:FindFirstChild("Demon Mask") then
					equipAccessory("Demon Mask")
				end
			end

			if toyUse:Do("Robo Party Cake") then
				local now = os.clock()

				while not findPartyMob() and os.clock() - now < 8 do
					RunService.Heartbeat:Wait()
				end

				doRoboParty()
			end
		end
	end
