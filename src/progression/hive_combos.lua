		-- ============================================================================
		-- Hive Combo Badge & Auto-Discover System (Beesmas 2026)
		--  * Reads all 204 live combos from ReplicatedStorage.HiveCombos.GetAll()
		--  * Uses ONLY user-selected Sacrifice Slots (never modifies other slots,
		--    never overwrites Event bees, and anchors onto existing neighboring bees!)
		--  * Auto-stops immediately if an RJ roll lands on a Gifted or Mythic bee
		--    (cfg.hivecombos.stopgifted / cfg.hivecombos.stopmythic, both ON by default)
		--  * Smart greedy chaining minimizes RJ spent between consecutive combos
		--  * Supports Auto Quest "Discover <Name> Hive Combo" & "Hive Combo <Tier> Badge"
		-- ============================================================================
		local hiveCombos = {
			allCache = nil,
			byId = nil,
			byPlainLower = nil,
			rjUsed = 0,
			discoveredSession = 0,
			safetyStopped = false,
			refreshUi = nil,
		}
		state.hiveCombos = hiveCombos

		do
			local BADGE_TIERS = {
				{ name = "Cadet", key = "Cadet (5)", count = 5 },
				{ name = "Hotshot", key = "Hotshot (20)", count = 20 },
				{ name = "Ace", key = "Ace (50)", count = 50 },
				{ name = "Master", key = "Master (100)", count = 100 },
				{ name = "Grandmaster", key = "Grandmaster (200)", count = 200 },
			}

			local BEE_INFO = {
				-- Rare (70% RJ pool / 9 bees ≈ 13 RJ expected per specific bee)
				Bomber = { rarity = 1, color = "Colorless", avgRJ = 13, rollable = true },
				Brave = { rarity = 1, color = "Colorless", avgRJ = 13, rollable = true },
				Bumble = { rarity = 1, color = "Blue", avgRJ = 13, rollable = true },
				Cool = { rarity = 1, color = "Blue", avgRJ = 13, rollable = true },
				Hasty = { rarity = 1, color = "Colorless", avgRJ = 13, rollable = true },
				Looker = { rarity = 1, color = "Colorless", avgRJ = 13, rollable = true },
				Rad = { rarity = 1, color = "Red", avgRJ = 13, rollable = true },
				Rascal = { rarity = 1, color = "Red", avgRJ = 13, rollable = true },
				Stubborn = { rarity = 1, color = "Colorless", avgRJ = 13, rollable = true },
				-- Epic (27% RJ pool / 11 bees ≈ 41 RJ expected)
				Bubble = { rarity = 2, color = "Blue", avgRJ = 41, rollable = true },
				Bucko = { rarity = 2, color = "Blue", avgRJ = 41, rollable = true },
				Commander = { rarity = 2, color = "Colorless", avgRJ = 41, rollable = true },
				Demo = { rarity = 2, color = "Colorless", avgRJ = 41, rollable = true },
				Exhausted = { rarity = 2, color = "Colorless", avgRJ = 41, rollable = true },
				Fire = { rarity = 2, color = "Red", avgRJ = 41, rollable = true },
				Frosty = { rarity = 2, color = "Blue", avgRJ = 41, rollable = true },
				Honey = { rarity = 2, color = "Colorless", avgRJ = 41, rollable = true },
				Rage = { rarity = 2, color = "Red", avgRJ = 41, rollable = true },
				Riley = { rarity = 2, color = "Red", avgRJ = 41, rollable = true },
				Shocked = { rarity = 2, color = "Colorless", avgRJ = 41, rollable = true },
				-- Legendary (3% RJ pool / 8 bees ≈ 267 RJ expected)
				Baby = { rarity = 3, color = "Colorless", avgRJ = 267, rollable = true },
				Carpenter = { rarity = 3, color = "Colorless", avgRJ = 267, rollable = true },
				Demon = { rarity = 3, color = "Red", avgRJ = 267, rollable = true },
				Diamond = { rarity = 3, color = "Blue", avgRJ = 267, rollable = true },
				Lion = { rarity = 3, color = "Colorless", avgRJ = 267, rollable = true },
				Music = { rarity = 3, color = "Colorless", avgRJ = 267, rollable = true },
				Ninja = { rarity = 3, color = "Blue", avgRJ = 267, rollable = true },
				Shy = { rarity = 3, color = "Red", avgRJ = 267, rollable = true },
				-- Mythic (NEVER auto-rolled)
				Buoyant = { rarity = 4, color = "Blue", avgRJ = 150000, rollable = false, mythic = true },
				Fuzzy = { rarity = 4, color = "Colorless", avgRJ = 150000, rollable = false, mythic = true },
				Precise = { rarity = 4, color = "Red", avgRJ = 150000, rollable = false, mythic = true },
				Spicy = { rarity = 4, color = "Red", avgRJ = 150000, rollable = false, mythic = true },
				Tadpole = { rarity = 4, color = "Blue", avgRJ = 150000, rollable = false, mythic = true },
				Vector = { rarity = 4, color = "Colorless", avgRJ = 150000, rollable = false, mythic = true },
				-- Basic & Event (NEVER auto-rolled with RJ)
				Basic = { rarity = 0, color = "Colorless", avgRJ = 999999, rollable = false },
				Bear = { rarity = 5, color = "Colorless", avgRJ = 999999, rollable = false, event = true },
				Cobalt = { rarity = 5, color = "Blue", avgRJ = 999999, rollable = false, event = true },
				Crimson = { rarity = 5, color = "Red", avgRJ = 999999, rollable = false, event = true },
				Digital = { rarity = 5, color = "Colorless", avgRJ = 999999, rollable = false, event = true },
				Festive = { rarity = 5, color = "Red", avgRJ = 999999, rollable = false, event = true },
				Gummy = { rarity = 5, color = "Colorless", avgRJ = 999999, rollable = false, event = true },
				Photon = { rarity = 5, color = "Colorless", avgRJ = 999999, rollable = false, event = true },
				Puppy = { rarity = 5, color = "Colorless", avgRJ = 999999, rollable = false, event = true },
				Tabby = { rarity = 5, color = "Colorless", avgRJ = 999999, rollable = false, event = true },
				Vicious = { rarity = 5, color = "Blue", avgRJ = 999999, rollable = false, event = true },
				Windy = { rarity = 5, color = "Colorless", avgRJ = 999999, rollable = false, event = true },
			}

			local function normBee(name)
				if type(name) ~= "string" then
					return nil
				end
				local s = string.gsub(name, "%s*[Bb]ee$", "")
				s = string.gsub(s, "^%s+", "")
				s = string.gsub(s, "%s+$", "")
				return s
			end

			function hiveCombos.loadAll()
				if hiveCombos.allCache then
					return hiveCombos.allCache
				end
				local list = {}
				local byId = {}
				local byPlain = {}
				pcall(function()
					local modInst = ReplicatedStorage:FindFirstChild("HiveCombos")
					if not modInst then
						return
					end
					local ok, mod = pcall(secureCall, require, modInst)
					if not ok or type(mod) ~= "table" or type(mod.GetAll) ~= "function" then
						return
					end
					local ok2, raw = pcall(secureCall, mod.GetAll)
					if not ok2 or type(raw) ~= "table" then
						return
					end
					for _, def in pairs(raw) do
						if type(def) == "table" and def.Name and type(def.Slots) == "table" and type(def.Placements) == "table" then
							local plain = tostring(def.PlainName or def.DisplayName or def.Name)
							plain = string.gsub(plain, '^"(.*)"$', "%1")
							table.insert(list, def)
							byId[tostring(def.Name)] = def
							byPlain[string.lower(plain)] = def
						end
					end
				end)
				table.sort(list, function(a, b)
					return (tonumber(a.Index) or 9999) < (tonumber(b.Index) or 9999)
				end)
				hiveCombos.allCache = list
				hiveCombos.byId = byId
				hiveCombos.byPlainLower = byPlain
				return list
			end

			function hiveCombos.findByName(nameOrId)
				hiveCombos.loadAll()
				if not nameOrId then
					return nil
				end
				local s = tostring(nameOrId)
				if hiveCombos.byId and hiveCombos.byId[s] then
					return hiveCombos.byId[s]
				end
				local clean = string.lower(string.gsub(s, '^"(.*)"$', "%1"))
				if hiveCombos.byPlainLower and hiveCombos.byPlainLower[clean] then
					return hiveCombos.byPlainLower[clean]
				end
				return nil
			end

			function hiveCombos.getBadgeProgress()
				local all = hiveCombos.loadAll()
				local discSet = {}
				local discCount = 0
				local activeCount = 0
				pcall(function()
					local hc = gameApi:Cache({ "HiveCombos" })
					if type(hc) == "table" then
						if type(hc.Discovered) == "table" then
							for k, v in pairs(hc.Discovered) do
								local id = (type(v) == "string") and v or tostring(k)
								if not discSet[id] then
									discSet[id] = true
									discCount += 1
								end
							end
						end
						if type(hc.Active) == "table" then
							for _ in pairs(hc.Active) do
								activeCount += 1
							end
						end
					end
				end)
				local curTier = "None"
				local nextTier, nextCount = "Max", #all
				for _, t in ipairs(BADGE_TIERS) do
					if discCount >= t.count then
						curTier = t.name
					else
						nextTier = t.name
						nextCount = t.count
						break
					end
				end
				return {
					discoveredSet = discSet,
					discoveredCount = discCount,
					activeCount = activeCount,
					totalCount = #all > 0 and #all or 204,
					currentTier = curTier,
					nextTier = nextTier,
					nextCount = nextCount,
				}
			end

			function hiveCombos.getTargetCount()
				local sel = tostring((cfg.hivecombos and cfg.hivecombos.targetbadge) or "Hotshot (20)")
				for _, t in ipairs(BADGE_TIERS) do
					if sel == t.key or sel == t.name then
						return t.count
					end
				end
				return 999
			end

			function hiveCombos.getMaxRarity()
				local sel = tostring((cfg.hivecombos and cfg.hivecombos.maxrarity) or "Rare + Epic")
				if sel == "Rare Only" then
					return 1
				elseif sel == "Up to Legendary" then
					return 3
				end
				return 2
			end

			local function readLiveHiveCells()
				local hive = state.hive or (localPlayer and localPlayer:FindFirstChild("Honeycomb") and localPlayer.Honeycomb.Value)
				if not hive or not hive:FindFirstChild("Cells") then
					return nil
				end
				local hcCache = gameApi:Cache("Honeycomb")
				local cells = {}
				for c = 1, 5 do
					for r = 1, 10 do
						local cell = hive.Cells:FindFirstChild("C" .. c .. "," .. r)
						if cell then
							local hasFace = cell:FindFirstChild("Faceplate") ~= nil
							local isLocked = cell:FindFirstChild("CellLocked") and cell.CellLocked.Value == true
							local beeName = nil
							if hasFace and cell:FindFirstChild("CellType") then
								beeName = normBee(cell.CellType.Value)
							end
							local isGifted = hasFace and (cell:FindFirstChild("GiftedCell") ~= nil)
							local hasMuta = false
							if hcCache and hcCache["x" .. c] and hcCache["x" .. c]["y" .. r] then
								local m = hcCache["x" .. c]["y" .. r].Mutas
								if m ~= nil and (type(m) ~= "table" or next(m) ~= nil) then
									hasMuta = true
								end
							end
							cells[c .. "," .. r] = {
								c = c,
								r = r,
								cell = cell,
								unlocked = hasFace or not isLocked,
								hasFace = hasFace,
								bee = beeName,
								gifted = isGifted,
								mutated = hasMuta,
								info = beeName and BEE_INFO[beeName] or nil,
							}
						end
					end
				end
				return cells
			end

			-- Check whether a slot requirement is satisfied by a given bee, or rollable by RJ
			local function evalRequirement(slotDef, comboDef, curCell, maxRarity)
				local reqRaw = slotDef[3]
				-- Detect explicit Gifted/Mutation requirement on slot or combo
				local needGifted = (slotDef[4] == "Gifted" or slotDef.Gifted == true or comboDef.RequireGifted == true or comboDef.Gifted == true)
				local needMutated = (slotDef.Mutation ~= nil or comboDef.Mutation ~= nil)
				if type(reqRaw) == "string" then
					local rl = string.lower(reqRaw)
					if string.find(rl, "gifted", 1, true) then
						needGifted = true
						reqRaw = string.gsub(reqRaw, "[Gg]ifted%s*", "")
					end
				end

				local targetBee = normBee(reqRaw)
				if not targetBee or targetBee == "" then
					return false, false, 0, nil
				end

				-- Check if current cell ALREADY matches
				local curMatches = false
				if curCell and curCell.hasFace and curCell.bee then
					if curCell.bee == targetBee then
						curMatches = true
					elseif targetBee == "Any" then
						curMatches = true
					elseif targetBee == "Red" or targetBee == "Blue" or targetBee == "Colorless" then
						curMatches = curCell.info and curCell.info.color == targetBee
					elseif targetBee == "Rare" then
						curMatches = curCell.info and curCell.info.rarity == 1
					elseif targetBee == "Epic" then
						curMatches = curCell.info and curCell.info.rarity == 2
					elseif targetBee == "Legendary" then
						curMatches = curCell.info and curCell.info.rarity == 3
					end
					if curMatches and needGifted and not curCell.gifted then
						curMatches = false
					end
					if curMatches and needMutated and not curCell.mutated then
						curMatches = false
					end
				end

				if curMatches then
					return true, true, 0, targetBee
				end

				-- Never auto-roll RJ chasing Gifted or Mutation
				if needGifted or needMutated then
					return false, false, 999999, targetBee
				end

				-- Rollability check for specific bee
				local bInfo = BEE_INFO[targetBee]
				if bInfo then
					if bInfo.rollable and bInfo.rarity <= maxRarity then
						return false, true, bInfo.avgRJ, targetBee
					end
					return false, false, 999999, targetBee
				end

				-- Rollability check for category wildcard if present in catalog
				if targetBee == "Any" or targetBee == "Red" or targetBee == "Blue" or targetBee == "Colorless" or targetBee == "Rare" then
					return false, true, 4, targetBee
				elseif targetBee == "Epic" and maxRarity >= 2 then
					return false, true, 5, targetBee
				elseif targetBee == "Legendary" and maxRarity >= 3 then
					return false, true, 35, targetBee
				end

				return false, false, 999999, targetBee
			end

			function hiveCombos.beeMatchesTarget(beeName, targetBee)
				local bn = normBee(beeName)
				if not bn or not targetBee then
					return false
				end
				if bn == targetBee or targetBee == "Any" then
					return true
				end
				local bi = BEE_INFO[bn]
				if not bi then
					return false
				end
				if targetBee == "Red" or targetBee == "Blue" or targetBee == "Colorless" then
					return bi.color == targetBee
				elseif targetBee == "Rare" then
					return bi.rarity == 1
				elseif targetBee == "Epic" then
					return bi.rarity == 2
				elseif targetBee == "Legendary" then
					return bi.rarity == 3
				end
				return false
			end

			-- Find all doable undiscovered combos for the user's selected Sacrifice Slots
			function hiveCombos.buildPlans(priorityIds)
				local all = hiveCombos.loadAll()
				local prog = hiveCombos.getBadgeProgress()
				local cells = readLiveHiveCells()
				if not cells then
					return {}, prog
				end

				local sacMap = (cfg.hivecombos and type(cfg.hivecombos.sacrificeslots) == "table") and cfg.hivecombos.sacrificeslots or {}
				local hasSac = next(sacMap) ~= nil
				local maxRarity = hiveCombos.getMaxRarity()
				local prioSet = {}
				if type(priorityIds) == "table" then
					for _, pid in ipairs(priorityIds) do
						prioSet[tostring(pid)] = true
					end
				end

				local plans = {}
				for _, def in ipairs(all) do
					local cid = tostring(def.Name)
					if not prog.discoveredSet[cid] then
						local bestPlan = nil
						for _, pl in ipairs(def.Placements) do
							if type(pl) == "table" and type(pl.Slots) == "table" and #pl.Slots == #def.Slots then
								local valid = true
								local edits = {}
								local allCellsMap = {}
								local totalEstRJ = 0

								for k = 1, #pl.Slots do
									local coord = pl.Slots[k]
									local slotDef = def.Slots[k]
									local col, row = tonumber(coord[1]), tonumber(coord[2])
									local ck = (col and row) and (col .. "," .. row) or nil
									local curCell = ck and cells[ck] or nil

									if not curCell or not curCell.unlocked or not curCell.hasFace then
										valid = false
										break
									end

									local matched, rollable, estRJ, targetBee = evalRequirement(slotDef, def, curCell, maxRarity)
									if not targetBee then
										valid = false
										break
									end

									allCellsMap[ck] = { bee = targetBee, matched = matched, c = col, r = row }

									if not matched then
										-- Strict safety: ONLY sacrifice slots can be modified; Event bees are NEVER overwritten
										if not hasSac or not sacMap[ck] or (curCell.info and curCell.info.event) or not rollable then
											valid = false
											break
										end
										totalEstRJ += estRJ
										table.insert(edits, {
											ck = ck,
											c = col,
											r = row,
											targetBee = targetBee,
											estRJ = estRJ,
										})
									end
								end

								if valid then
									-- Sort edits so cheapest rolls happen first
									table.sort(edits, function(a, b) return a.estRJ < b.estRJ end)
									if not bestPlan
										or totalEstRJ < bestPlan.estRJ
										or (totalEstRJ == bestPlan.estRJ and #edits < #bestPlan.edits) then
										local plain = tostring(def.PlainName or def.DisplayName or cid)
										plain = string.gsub(plain, '^"(.*)"$', "%1")
										bestPlan = {
											id = cid,
											name = plain,
											color = typeof(def.Color) == "Color3" and def.Color or Color3.fromRGB(92, 174, 230),
											def = def,
											anchorX = pl.X,
											anchorY = pl.Y,
											edits = edits,
											estRJ = totalEstRJ,
											cells = allCellsMap,
											isPriority = prioSet[cid] == true,
										}
									end
								end
							end
						end
						if bestPlan then
							table.insert(plans, bestPlan)
						end
					end
				end

				table.sort(plans, function(a, b)
					if a.isPriority ~= b.isPriority then
						return a.isPriority
					end
					if a.estRJ ~= b.estRJ then
						return a.estRJ < b.estRJ
					end
					if #a.edits ~= #b.edits then
						return #a.edits < #b.edits
					end
					return a.name < b.name
				end)

				return plans, prog
			end

			function hiveCombos.countDoable()
				local plans = hiveCombos.buildPlans()
				return #plans
			end

			function hiveCombos.tryClaimBadge()
				if not (cfg.hivecombos and cfg.hivecombos.autoclaim) then
					return false
				end
				local claimed = false
				pcall(function()
					local cache = gameApi:Cache()
					local sets = secureCall(gameApi.Badges.GetSets)
					if type(sets) ~= "table" then
						return
					end
					for k in pairs(sets) do
						if string.find(string.lower(tostring(k)), "combo", 1, true) then
							local setData = secureCall(gameApi.Badges.GetSetData, k, cache)
							if setData and setData.NextTier and setData.PercentProgress == 1 then
								logger.log("Hive Combos: Claiming badge", tostring(setData.TierName or k))
								gameApi:Event("BadgeEvent", "Collect", k)
								claimed = true
								task.wait(0.5)
							end
						end
					end
				end)
				return claimed
			end

			function hiveCombos.runAutoDiscover(questPriorityIds, questTargetCount, isQuestCall)
				if isQuestCall and hiveCombos.safetyStopped then
					return false
				end
				if not isQuestCall then
					hiveCombos.safetyStopped = false
				end
				local hcCfg = cfg.hivecombos
				if not hcCfg or type(hcCfg.sacrificeslots) ~= "table" or next(hcCfg.sacrificeslots) == nil then
					if not isQuestCall then
						if controls["Auto Hive Combos"] then controls["Auto Hive Combos"].Set(false) end
						ui.Notify("Hive Combos", "Select at least 1 Sacrifice Slot first\n(click 'Select Sacrifice Slots').")
					end
					return false
				end

				local targetCount = questTargetCount or hiveCombos.getTargetCount()
				local maxRJ = tonumber(hcCfg.maxrj) or 5000
				local hive = state.hive or (localPlayer and localPlayer:FindFirstChild("Honeycomb") and localPlayer.Honeycomb.Value)
				if not hive or not hive:FindFirstChild("Cells") then
					if not isQuestCall then
						if controls["Auto Hive Combos"] then controls["Auto Hive Combos"].Set(false) end
						ui.Notify("Hive Combos", "Claim a hive first.")
					end
					return false
				end

				local prioList = questPriorityIds
				if not prioList and questData and questData.hiveComboReqs and type(questData.hiveComboReqs.specific) == "table" then
					prioList = questData.hiveComboReqs.specific
				end

				while true do
					if not RunService.Heartbeat:Wait() then
						break
					end
					if not isQuestCall and not threads:Get("Auto Hive Combos") then
						break
					end

					local plans, prog = hiveCombos.buildPlans(prioList)
					if hiveCombos.refreshUi then pcall(hiveCombos.refreshUi) end

					-- Check if any priority quest combo is still undone
					local hasUndonePrio = false
					if type(prioList) == "table" then
						for _, pid in ipairs(prioList) do
							if not prog.discoveredSet[tostring(pid)] then
								hasUndonePrio = true
								break
							end
						end
					end

					if prog.discoveredCount >= targetCount and not hasUndonePrio then
						hiveCombos.tryClaimBadge()
						if hiveCombos.refreshUi then pcall(hiveCombos.refreshUi) end
						logger.log("Hive Combos: Target reached (" .. prog.discoveredCount .. "/" .. targetCount .. ")")
						if not isQuestCall then
							ui.Notify("Hive Combos", string.format("Target reached: %d/%d (%s)!", prog.discoveredCount, targetCount, prog.currentTier))
							if controls["Auto Hive Combos"] then controls["Auto Hive Combos"].Set(false) end
						end
						return true
					end

					if #plans == 0 then
						hiveCombos.tryClaimBadge()
						if hiveCombos.refreshUi then pcall(hiveCombos.refreshUi) end
						logger.log("Hive Combos: No more doable undiscovered combos in selected Sacrifice Slots.")
						if not isQuestCall then
							ui.Notify("Hive Combos", string.format("Done! %d/%d discovered.\nNo more combos fit your current Sacrifice Slots / Max Rarity.", prog.discoveredCount, prog.totalCount))
							if controls["Auto Hive Combos"] then controls["Auto Hive Combos"].Set(false) end
						end
						return false
					end

					local plan = plans[1]
					-- If running from Auto Quest and we only care about specific quest combo, verify plan matches
					if isQuestCall and hasUndonePrio and not plan.isPriority and prog.discoveredCount >= targetCount then
						return false
					end

					logger.log(string.format("Hive Combos: Targeting '%s' (%s) | %d slot(s) to roll | ~%d RJ", plan.name, plan.id, #plan.edits, plan.estRJ))

					-- Disable BSS built-in auto-jelly roll-until filters so each call uses strictly 1 RJ
					pcall(function()
						gameApi:Event("PlayerSettingsEvent", "RollToLegendary", false)
						gameApi:Event("PlayerSettingsEvent", "RollToMythic", false)
						gameApi:Event("PlayerSettingsEvent", "RollToMutation", false)
						gameApi:Event("PlayerSettingsEvent", "RollToGifted", false)
					end)

					-- Walk to hive cleanly before rolling (never bypass movement)
					if localPlayer:FindFirstChild("SpawnPos") and localPlayer.SpawnPos.Value then
						if distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9 then
							goTo(localPlayer.SpawnPos.Value.Position, "Hive")
							task.wait(0.4)
						end
					end

					local aborted = false
					for _, edit in ipairs(plan.edits) do
						local cell = hive.Cells:FindFirstChild("C" .. edit.c .. "," .. edit.r)
						if not cell or not cell:FindFirstChild("CellType") then
							aborted = true
							break
						end

						-- Double-check Event bee protection before touching slot
						local startBee = normBee(cell.CellType.Value)
						if startBee and BEE_INFO[startBee] and BEE_INFO[startBee].event then
							logger.warn("Hive Combos: Skipped Event Bee at [" .. edit.ck .. "]")
							aborted = true
							break
						end

						while not hiveCombos.beeMatchesTarget(cell.CellType.Value, edit.targetBee) do
							if not RunService.Heartbeat:Wait() then
								aborted = true
								break
							end
							if not isQuestCall and not threads:Get("Auto Hive Combos") then
								aborted = true
								break
							end
							if maxRJ > 0 and hiveCombos.rjUsed >= maxRJ then
								logger.log("Hive Combos: Max RJ budget reached (" .. hiveCombos.rjUsed .. "/" .. maxRJ .. ")")
								if not isQuestCall then
									ui.Notify("Hive Combos", "Stopped: Max RJ budget reached (" .. hiveCombos.rjUsed .. " RJ).")
									if controls["Auto Hive Combos"] then controls["Auto Hive Combos"].Set(false) end
								end
								return false
							end

							inventory.time["Royal Jelly"] = nil
							if not inventory:Has({ ["Royal Jelly"] = 1 }) then
								logger.warn("Hive Combos: Out of Royal Jelly")
								if not isQuestCall then
									ui.Notify("Hive Combos", "Stopped: Out of Royal Jelly.")
									if controls["Auto Hive Combos"] then controls["Auto Hive Combos"].Set(false) end
								end
								return false
							end

							if localPlayer:FindFirstChild("SpawnPos") and localPlayer.SpawnPos.Value then
								if distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9 then
									goTo(localPlayer.SpawnPos.Value.Position, "Hive")
									task.wait(0.4)
								end
							end

							local rjLeft, success, honeycombData, discoveredBees, eggUses = gameApi:Event("ConstructHiveCellFromEgg", edit.c, edit.r, "RoyalJelly", 1, false)
							if not success then
								logger.warn("Hive Combos: RoyalJelly call failed at [" .. edit.ck .. "]")
								task.wait(0.6)
								aborted = true
								break
							end

							hiveCombos.rjUsed += 1
							gameApi:CacheSet({ "Eggs", "RoyalJelly" }, rjLeft)
							gameApi:CacheSet("Honeycomb", honeycombData)
							gameApi:CacheSet("DiscoveredBees", discoveredBees)
							gameApi:CacheSet({ "Totals", "EggUses" }, eggUses)
							task.wait(0.32)

							local rolledBee = normBee(cell.CellType.Value)
							local rolledGifted = cell:FindFirstChild("GiftedCell") ~= nil
							local rolledMythic = rolledBee ~= nil and BEE_INFO[rolledBee] ~= nil and BEE_INFO[rolledBee].mythic == true

							-- User Rule #2: Auto-stop immediately if RJ lands on Gifted or Mythic!
							if hcCfg.stopmythic ~= false and rolledMythic then
								hiveCombos.safetyStopped = true
								local msg = string.format("STOPPED: Rolled Mythic %s Bee at [%s]!", tostring(rolledBee), edit.ck)
								logger.log("Hive Combos: " .. msg)
								ui.Notify("Hive Combos — Mythic Stop", msg)
								if controls["Auto Hive Combos"] then controls["Auto Hive Combos"].Set(false) end
								if hiveCombos.refreshUi then pcall(hiveCombos.refreshUi) end
								return false
							end
							if hcCfg.stopgifted ~= false and rolledGifted then
								hiveCombos.safetyStopped = true
								local msg = string.format("STOPPED: Rolled Gifted %s Bee at [%s]!", tostring(rolledBee), edit.ck)
								logger.log("Hive Combos: " .. msg)
								ui.Notify("Hive Combos — Gifted Stop", msg)
								if controls["Auto Hive Combos"] then controls["Auto Hive Combos"].Set(false) end
								if hiveCombos.refreshUi then pcall(hiveCombos.refreshUi) end
								return false
							end
						end

						if aborted then
							break
						end
					end

					if not aborted then
						task.wait(0.8)
						pcall(function() gameApi:CacheUpdate() end)
						local afterProg = hiveCombos.getBadgeProgress()
						if afterProg.discoveredSet[plan.id] then
							hiveCombos.discoveredSession += 1
							logger.log(string.format("Hive Combos: Discovered '%s'! (%d/%d - %s)", plan.name, afterProg.discoveredCount, afterProg.totalCount, afterProg.currentTier))
							pcall(function()
								local ev = ReplicatedStorage:FindFirstChild("Events") and ReplicatedStorage.Events:FindFirstChild("HiveComboOpened")
								if ev and ev:IsA("RemoteEvent") then
									ev:FireServer(plan.id)
								end
							end)
						else
							logger.warn("Hive Combos: Finished rolling '" .. plan.name .. "' but discovery did not register yet.")
							task.wait(1.0)
						end
						hiveCombos.tryClaimBadge()
						if hiveCombos.refreshUi then pcall(hiveCombos.refreshUi) end
						if isQuestCall then
							return true
						end
					else
						task.wait(0.5)
					end
				end
				return false
			end
		end
