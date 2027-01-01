			;(function()
				local hcCfg = cfg.hivecombos
				local hcFolder = (controls.hive or toys).AddFolder("Hive Combos")

				local badgeLbl = hcFolder.AddLabel("Badge: Loading...")
				local sacLbl = hcFolder.AddLabel("Sacrifice: 0 slots | Doable: 0 | RJ: 0")
				local nextLbl = hcFolder.AddLabel("Next: Select Sacrifice Slots first")

				local function countSac()
					local n = 0
					if type(hcCfg.sacrificeslots) == "table" then
						for _, v in pairs(hcCfg.sacrificeslots) do
							if v then n += 1 end
						end
					end
					return n
				end

				local function refreshPanel()
					local hc = state.hiveCombos
					if not hc then
						return
					end
					local prio = questData and questData.hiveComboReqs and questData.hiveComboReqs.specific or nil
					local plans, prog = hc.buildPlans(prio)
					badgeLbl.Text = string.format(
						"Badge: %s (%d/%d) • Next: %s (%d)",
						tostring(prog.currentTier), prog.discoveredCount, prog.totalCount, tostring(prog.nextTier), prog.nextCount
					)
					local sacN = countSac()
					sacLbl.Text = string.format(
						"Sacrifice: %d slot(s) | Doable: %d | RJ: %d",
						sacN, #plans, hc.rjUsed or 0
					)
					if sacN == 0 then
						nextLbl.Text = "Next: Click 'Select Sacrifice Slots' first"
					elseif #plans == 0 then
						nextLbl.Text = "Next: None fit current Sacrifice Slots / Max Rarity"
					else
						local p1 = plans[1]
						nextLbl.Text = string.format(
							"Next: %s (%d roll%s, ~%d RJ)%s",
							p1.name, #p1.edits, (#p1.edits == 1 and "" or "s"), p1.estRJ,
							p1.isPriority and " [QUEST]" or ""
						)
					end
				end

				if state.hiveCombos then
					state.hiveCombos.refreshUi = refreshPanel
				end

				controls["Auto Hive Combos"] = hcFolder.AddSwitch("Auto Hive Combo Badge", function(enabled)
					if not enabled or threads:Get("Auto Hive Combos") then
						if not enabled and threads:Get("Auto Hive Combos") then
							threads:Cancel("Auto Hive Combos")
							stopMovement()
							controls["Stop Everything"].Set(false)
						end
					else
						for _, otherName in ipairs({ "Moon Amulet", "Star Amulet", "Mutations", "Royal Jelly", "Gifted Basic", "Hive Leveler" }) do
							if threads:Get("Auto " .. otherName) then
								ui.Notify("Warning", "Auto " .. otherName .. " is still running")
								controls["Auto Hive Combos"].Set(false)
								return
							end
						end
						if countSac() == 0 then
							ui.Notify("Hive Combos", "Select Sacrifice Slots first!")
							controls["Auto Hive Combos"].Set(false)
							return
						end
						controls["Stop Everything"].Set(true)
						threads:Add("Auto Hive Combos", function()
							if state.hiveCombos then
								state.hiveCombos.runAutoDiscover()
							end
						end)
					end
				end, nil, nil, {
					Tooltip = "Auto-discovers Hive Combos using ONLY your selected\nSacrifice Slots. Auto-stops on Gifted/Mythic rolls\nand never touches Event bees.",
				})

				hcFolder.AddButton("Select Sacrifice Slots", function()
					ui.HivePreview(nil, nil, "sacrifice", {
						onChanged = function()
							if state.hiveCombos then
								state.hiveCombos.safetyStopped = false
							end
							refreshPanel()
						end,
					})
				end, 165)

				hcFolder.AddButton("Preview Next Combo", function()
					local hc = state.hiveCombos
					if not hc then return end
					local prio = questData and questData.hiveComboReqs and questData.hiveComboReqs.specific or nil
					local plans = hc.buildPlans(prio)
					if #plans == 0 then
						ui.Notify("Hive Combos", "No doable combo found.\nSelect 3-6 adjacent Sacrifice Slots first.")
						return
					end
					local p1 = plans[1]
					ui.HivePreview(nil, nil, "inspect", {
						overlay = {
							name = p1.name .. " (~" .. tostring(p1.estRJ) .. " RJ)",
							color = p1.color,
							cells = p1.cells,
						},
					})
				end, 165)

				hcFolder.AddDropdown("Target Badge", {
					"Cadet (5)",
					"Hotshot (20)",
					"Ace (50)",
					"Master (100)",
					"Grandmaster (200)",
					"All Possible",
				}, nil, function()
					refreshPanel()
				end, "hivecombos", "targetbadge", { Width = 230 })

				hcFolder.AddDropdown("Max Roll Rarity", {
					"Rare Only",
					"Rare + Epic",
					"Up to Legendary",
				}, nil, function()
					refreshPanel()
				end, "hivecombos", "maxrarity", {
					Width = 230,
					Tooltip = "Rare Only (~13 RJ/bee), Rare + Epic (~41 RJ/bee, recommended),\nUp to Legendary (~267 RJ/bee). Mythics/Events are never rolled.",
				})

				hcFolder.AddTextBox("Max RJ Budget (0 = unlim)", function(n)
					hcCfg.maxrj = math.max(0, math.floor(n))
					saveConfig()
				end, tostring(hcCfg.maxrj or 5000), true, { Size = 210, Number = true })

				hcFolder.AddSwitch("Stop on Gifted Roll", nil, "hivecombos", "stopgifted", {
					Tooltip = "ON (recommended): immediately stops Auto Hive Combos\nif a Royal Jelly roll produces any Gifted bee.",
				})

				hcFolder.AddSwitch("Stop on Mythic Roll", nil, "hivecombos", "stopmythic", {
					Tooltip = "ON (recommended): immediately stops Auto Hive Combos\nif a Royal Jelly roll produces any Mythic bee.",
				})

				hcFolder.AddSwitch("Auto Claim Combo Badge", nil, "hivecombos", "autoclaim", {
					Tooltip = "Automatically claims Hive Combo Badge tiers (Cadet..Grandmaster)\nas soon as you reach each discovery milestone.",
				})

				hcFolder.AddButton("Show Top 5 Plans", function()
					local hc = state.hiveCombos
					if not hc then return end
					refreshPanel()
					local prio = questData and questData.hiveComboReqs and questData.hiveComboReqs.specific or nil
					local plans, prog = hc.buildPlans(prio)
					if #plans == 0 then
						ui.Notify("Hive Combos", string.format("0 doable combos (%d/%d discovered).\nTry selecting 4-6 adjacent Sacrifice Slots.", prog.discoveredCount, prog.totalCount))
						return
					end
					local lines = {}
					for i = 1, math.min(5, #plans) do
						local p = plans[i]
						local rew = (p.def and p.def.DiscoveryReward and p.def.DiscoveryReward.Type)
							and (" | +" .. tostring(p.def.DiscoveryReward.Amount or 1) .. " " .. tostring(p.def.DiscoveryReward.Type)) or ""
						local line = string.format("%d. %s (%d rolls, ~%d RJ%s)%s", i, p.name, #p.edits, p.estRJ, rew, p.isPriority and " [Q]" or "")
						logger.log("Hive Combo Plan: " .. line)
						table.insert(lines, line)
					end
					ui.Notify("Top Plans (" .. #plans .. " doable)", table.concat(lines, "\n"))
				end, 150)

				hcFolder.AddButton("Reset RJ Counter", function()
					if state.hiveCombos then
						state.hiveCombos.rjUsed = 0
					end
					refreshPanel()
				end, 135)

				task.spawn(function()
					for _ = 1, 12 do
						local okC, hc = pcall(function() return gameApi:Cache("Honeycomb") end)
						if okC and type(hc) == "table" and next(hc) ~= nil then
							refreshPanel()
							return
						end
						task.wait(0.5)
					end
					refreshPanel()
				end)
			end)()
