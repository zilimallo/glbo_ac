		-- ============================================================================
		-- Dynamic Sticker Quest Resolver (reads live ReplicatedStorage.Stickers.StickerTypes.DescSources)
		--  * Supports "Obtain To Give" (single or multi-option stickers) and generic "Sticker" tasks
		--  * Filters out Extremely Rare+ sources unless cfg.autoquest.stickerextremelyrare is enabled
		--  * Gates Sticker Planter behind cfg.autoquest.stickerplanter (prevents disrupting Nectar / long stalls)
		--  * Enforces per-sticker time limit (cfg.autoquest.stickermaxmins) to prevent infinite grinding
		-- ============================================================================
		local stickerQuests = {
			typesCache = nil,
			sortedNames = nil,
			byId = nil,
			cooldowns = {},
			activeKey = nil,
			activeStart = nil,
		}

		do
			local DEFAULT_LEAF_FIELDS = { "Sunflower Field", "Mushroom Field", "Clover Field", "Strawberry Field", "Bamboo Field" }

			local UNFARMABLE_PATTERNS = {
				"sticker printer",
				"quest reward",
				"leaderboard",
				"voucher",
				"robux",
				"catalog",
				"trading",
				"gift box",
				"retro swarm",
				"ant challenge",
				"promo code",
				"redeem",
				"wind shrine",
				"memory match",
				"sticker stack",
				"ticket tent",
			}

			local MOB_PATTERNS = {
				{ pat = "werewolf", spawner = "WerewolfCave", mob = "Werewolf", field = "Cactus Field" },
				{ pat = "spider", spawner = "Spider Cave", mob = "Spider", field = "Spider Field" },
				{ pat = "mantis", spawner = "PineappleMantis1", mob = "Mantis", field = "Pineapple Patch" },
				{ pat = "scorpion", spawner = "RoseBush", mob = "Scorpion", field = "Rose Field" },
				{ pat = "ladybug", spawner = "MushroomBush", mob = "Ladybug", field = "Mushroom Field" },
				{ pat = "rhino", spawner = "Rhino Bush", mob = "Rhino Beetle", field = "Blue Flower Field" },
				{ pat = "king beetle", spawner = "King Beetle Cave", mob = "King Beetle" },
				{ pat = "tunnel bear", spawner = "TunnelBear", mob = "Tunnel Bear" },
				{ pat = "coconut crab", spawner = "CoconutCrab", mob = "Coconut Crab" },
				{ pat = "stump snail", spawner = "StumpSnail", mob = "Stump Snail" },
			}

			local EXTRA_TOOLS = {
				"Sticker-Seeker",
				"Gummyballer",
				"Dark Scythe",
				"Tide Popper",
				"Petal Wand",
				"Porcelain Dipper",
				"Golden Rake",
				"Spark Staff",
				"Bubble Wand",
				"Scythe",
				"Honey Dipper",
				"Pulsar",
				"Electro-Magnet",
				"Scissors",
				"Super-Scooper",
				"Vacuum",
				"Magnet",
				"Clippers",
				"Rake",
				"Scooper",
			}

			local function loadTypes()
				if stickerQuests.typesCache then
					return stickerQuests.typesCache
				end
				local ok, mod = pcall(function()
					return require(ReplicatedStorage.Stickers.StickerTypes)
				end)
				local raw = (ok and type(mod) == "table" and type(mod.GetTypes) == "function") and secureCall(mod.GetTypes) or (ok and type(mod) == "table" and mod) or nil
				if type(raw) ~= "table" then
					return nil
				end
				local names = {}
				local byId = {}
				for name, def in pairs(raw) do
					if type(name) == "string" and type(def) == "table" and (def.CosmeticType == nil or def.CosmeticType == "Sticker") then
						table.insert(names, name)
						if def.ID ~= nil then
							byId[def.ID] = name
						end
					end
				end
				-- Longest names first so "Wobbly Looker Bee" matches before "Looker Bee"
				table.sort(names, function(a, b)
					if #a ~= #b then
						return #a > #b
					end
					return a < b
				end)
				stickerQuests.typesCache = raw
				stickerQuests.sortedNames = names
				stickerQuests.byId = byId
				return raw
			end

			function stickerQuests.parseRarity(srcText)
				local s = string.lower(tostring(srcText or ""))
				if string.find(s, "unfathomably rare", 1, true)
					or string.find(s, "nearly impossible", 1, true)
					or string.find(s, "almost impossible", 1, true) then
					return 5, "Nearly Impossible"
				elseif string.find(s, "extremely rare", 1, true) then
					return 4, "Extremely Rare"
				elseif string.find(s, "very rare", 1, true) then
					return 3, "Very Rare"
				elseif string.find(s, "rare", 1, true) then
					return 2, "Rare"
				end
				return 1, "Common"
			end

			function stickerQuests.sourceAllowed(kind)
				local aq = cfg and cfg.autoquest
				if not aq or not aq.stickers then
					return false
				end
				if kind == "Planter" then
					return aq.stickerplanter == true
				end
				local srcCfg = aq.stickersources
				if type(srcCfg) ~= "table" or next(srcCfg) == nil then
					-- Default safe sources ON when dropdown has not been explicitly customized
					return kind == "Leaves" or kind == "Hidden" or kind == "Tools" or kind == "Mobs" or kind == "Bees"
				end
				local map = {
					Leaves = "Leaves",
					Hidden = "Hidden Stickers",
					Tools = "Tools",
					Mobs = "Mobs",
					Bees = "Bees",
				}
				local uiKey = map[kind]
				return uiKey ~= nil and srcCfg[uiKey] == true
			end

			local function extractFields(srcText)
				local found = {}
				local seen = {}
				local low = string.lower(srcText or "")
				if availableFields then
					for fieldName in pairs(availableFields) do
						if fieldName ~= "Hub Field" and not seen[fieldName] then
							if string.find(low, string.lower(fieldName), 1, true) then
								seen[fieldName] = true
								table.insert(found, fieldName)
							end
						end
					end
				end
				table.sort(found)
				return found
			end

			local function extractPreferredFields(srcText)
				local idx = string.find(string.lower(srcText or ""), "higher chance", 1, true)
				if idx then
					local pref = extractFields(string.sub(srcText, idx))
					if #pref > 0 then
						return pref
					end
				end
				return extractFields(srcText)
			end

			local function playerOwnsTool(toolName, playerData)
				if not toolName or not playerData then
					return false
				end
				if playerData.EquippedCollector == toolName then
					return true
				end
				if type(playerData.Collectors) == "table" then
					for _, owned in pairs(playerData.Collectors) do
						if owned == toolName then
							return true
						end
					end
				end
				return false
			end

			local function playerHasBee(beeName, playerData)
				if not beeName or not playerData or type(playerData.Honeycomb) ~= "table" then
					return false
				end
				local target = string.lower(beeName)
				for _, col in pairs(playerData.Honeycomb) do
					if type(col) == "table" then
						for _, slot in pairs(col) do
							if type(slot) == "table" and type(slot.CellType) == "string" then
								local cellL = string.lower(slot.CellType)
								if cellL == target or cellL == target .. "bee" then
									return true
								end
							end
						end
					end
				end
				return false
			end

			local function parseOneSource(srcText, stickerName, playerData)
				if type(srcText) ~= "string" or srcText == "" then
					return nil
				end
				local low = string.lower(srcText)

				-- Skip sources requiring Hub Field exclusively
				if string.find(low, "hub field", 1, true) and #extractFields(srcText) == 0 and not string.find(low, "any field", 1, true) then
					return nil
				end

				for _, bad in ipairs(UNFARMABLE_PATTERNS) do
					if string.find(low, bad, 1, true) then
						return nil
					end
				end

				local rarityTier, rarityLabel = stickerQuests.parseRarity(srcText)
				if rarityTier >= 4 and not (cfg and cfg.autoquest and cfg.autoquest.stickerextremelyrare) then
					return nil
				end

				-- 1) Hidden Sticker on walls/map
				if string.find(low, "hidden sticker", 1, true) then
					if stickerQuests.sourceAllowed("Hidden") then
						return {
							kind = "Hidden",
							sticker = stickerName,
							rarity = rarityTier,
							rarityLabel = rarityLabel,
							score = rarityTier * 10 + 1,
							detail = "Hidden Sticker",
						}
					end
					return nil
				end

				-- 2) Leaves on specific fields
				if string.find(low, "gathering leaves", 1, true) or string.find(low, "from leaves", 1, true) or string.find(low, "leaves in ", 1, true) then
					if stickerQuests.sourceAllowed("Leaves") then
						local fields = extractFields(srcText)
						if #fields == 0 then
							for _, df in ipairs(DEFAULT_LEAF_FIELDS) do
								if availableFields and availableFields[df] then
									table.insert(fields, df)
								end
							end
						end
						if #fields > 0 then
							return {
								kind = "Leaves",
								sticker = stickerName,
								fields = fields,
								rarity = rarityTier,
								rarityLabel = rarityLabel,
								score = rarityTier * 10 + 2,
								detail = "Leaves @ " .. fields[1],
							}
						end
					end
					return nil
				end

				-- 3) Sticker Planter (only when explicitly enabled by user to avoid long quest stalls / Nectar conflicts)
				if string.find(low, "sticker planter", 1, true) then
					if stickerQuests.sourceAllowed("Planter") then
						local ownsPlanter = (inventory and inventory.planters and inventory.planters["Sticker Planter"])
							or (playerData and playerData.Eggs and (playerData.Eggs.StickerPlanter or 0) > 0)
						if ownsPlanter then
							local fields = extractFields(srcText)
							return {
								kind = "Planter",
								sticker = stickerName,
								planter = "Sticker Planter",
								fields = fields,
								rarity = rarityTier,
								rarityLabel = rarityLabel,
								score = rarityTier * 10 + 8,
								detail = "Sticker Planter" .. (#fields > 0 and (" @ " .. fields[1]) or ""),
							}
						end
					end
					return nil
				end

				-- 4) Specific Collector / Tool (including Sticker-Seeker, Petal Wand, Scythe, etc.)
				if string.find(low, "using the ", 1, true) or string.find(low, "with the ", 1, true) or string.find(low, "sticker-seeker", 1, true) then
					if stickerQuests.sourceAllowed("Tools") then
						local matchedTool = nil
						for _, tName in ipairs(EXTRA_TOOLS) do
							if string.find(low, string.lower(tName), 1, true) then
								matchedTool = tName
								break
							end
						end
						if matchedTool and playerOwnsTool(matchedTool, playerData) then
							local fields = extractPreferredFields(srcText)
							return {
								kind = "Tools",
								sticker = stickerName,
								tool = matchedTool,
								fields = fields,
								rarity = rarityTier,
								rarityLabel = rarityLabel,
								score = rarityTier * 10 + 4,
								detail = matchedTool .. (#fields > 0 and (" @ " .. fields[1]) or ""),
							}
						end
					end
					return nil
				end

				-- 5) Mobs / Bosses
				if stickerQuests.sourceAllowed("Mobs") then
					for _, mp in ipairs(MOB_PATTERNS) do
						if string.find(low, mp.pat, 1, true) then
							local ready = true
							if mp.spawner and monsterSpawners and monsterSpawners[mp.spawner] then
								ready = not mobCooldown(monsterSpawners[mp.spawner])
							end
							if ready and (not mp.field or (availableFields and availableFields[mp.field])) then
								return {
									kind = "Mobs",
									sticker = stickerName,
									mob = mp.mob,
									field = mp.field,
									rarity = rarityTier,
									rarityLabel = rarityLabel,
									score = rarityTier * 10 + 3,
									detail = "Mob: " .. mp.mob,
								}
							end
						end
					end
				end

				-- 6) Specific Bee gathering / happy / sad in a field
				if stickerQuests.sourceAllowed("Bees") then
					local beeRaw = string.match(low, "([%a]+)%s+bee")
					if beeRaw and beeRaw ~= "bear" and beeRaw ~= "gifted" and playerHasBee(beeRaw, playerData) then
						local fields = extractPreferredFields(srcText)
						local capBee = string.upper(string.sub(beeRaw, 1, 1)) .. string.sub(beeRaw, 2) .. " Bee"
						return {
							kind = "Bees",
							sticker = stickerName,
							bee = capBee,
							fields = fields,
							rarity = rarityTier,
							rarityLabel = rarityLabel,
							score = rarityTier * 10 + 6,
							detail = capBee .. (#fields > 0 and (" @ " .. fields[1]) or ""),
						}
					end
				end

				return nil
			end

			function stickerQuests.extractNames(taskDef, desc)
				local types = loadTypes()
				local names = {}
				local seen = {}
				local function addName(n)
					if type(n) == "string" and types and types[n] and not seen[n] then
						seen[n] = true
						table.insert(names, n)
					end
				end

				-- 1) Inspect taskDef.Pack recursively (handles list of names, sticker structs, or IDs)
				local function scanPack(val, depth)
					if depth > 4 or val == nil then
						return
					end
					if type(val) == "string" then
						addName(val)
					elseif type(val) == "number" and stickerQuests.byId and stickerQuests.byId[val] then
						addName(stickerQuests.byId[val])
					elseif type(val) == "table" then
						if type(val.Sticker) == "string" then addName(val.Sticker) end
						if type(val.Name) == "string" then addName(val.Name) end
						if type(val.Type) == "string" then addName(val.Type) end
						for k, v in pairs(val) do
							if type(k) == "string" then addName(k) end
							scanPack(v, depth + 1)
						end
					end
				end
				if taskDef and taskDef.Pack then
					scanPack(taskDef.Pack, 0)
				end

				-- 2) Parse Description against all known StickerTypes names (longest-first, covers multi-option quests)
				if #names == 0 and type(desc) == "string" and stickerQuests.sortedNames then
					local lowDesc = string.lower(desc)
					local matchedSpans = {}
					for _, sName in ipairs(stickerQuests.sortedNames) do
						local idx = string.find(lowDesc, string.lower(sName), 1, true)
						if idx then
							local stopIdx = idx + #sName - 1
							local overlap = false
							for _, sp in ipairs(matchedSpans) do
								if not (stopIdx < sp[1] or idx > sp[2]) then
									overlap = true
									break
								end
							end
							if not overlap then
								table.insert(matchedSpans, { idx, stopIdx })
								addName(sName)
							end
						end
					end
				end

				return names
			end

			function stickerQuests.isTimedOut(key)
				local now = os.clock()
				local untilT = stickerQuests.cooldowns[key]
				if untilT and now < untilT then
					return true
				end
				stickerQuests.cooldowns[key] = nil
				return false
			end

			function stickerQuests.tickActiveTimer(key, stickerLabel)
				local maxMins = tonumber(cfg and cfg.autoquest and cfg.autoquest.stickermaxmins) or 0
				if maxMins <= 0 then
					return false
				end
				local now = os.clock()
				if stickerQuests.activeKey ~= key then
					stickerQuests.activeKey = key
					stickerQuests.activeStart = now
					return false
				end
				if now - (stickerQuests.activeStart or now) >= maxMins * 60 then
					local cdMins = math.max(15, maxMins)
					stickerQuests.cooldowns[key] = now + cdMins * 60
					stickerQuests.activeKey = nil
					stickerQuests.activeStart = nil
					logger.log("Auto Quest: Sticker farm limit reached (" .. tostring(stickerLabel) .. ", " .. tostring(maxMins) .. "m) — pausing " .. tostring(cdMins) .. "m")
					return true
				end
				return false
			end

			function stickerQuests.clearActiveTimer()
				stickerQuests.activeKey = nil
				stickerQuests.activeStart = nil
			end

			function stickerQuests.resolveTask(taskDef, desc, title, playerData, synergy)
				if not (cfg and cfg.autoquest and cfg.autoquest.stickers) then
					return nil
				end
				local tType = tostring(taskDef.Type or "")
				local lowDesc = string.lower(tostring(desc or ""))
				local isStickerTask = (tType == "Obtain To Give")
					or string.find(string.lower(tType), "sticker", 1, true) ~= nil
					or string.find(lowDesc, "sticker", 1, true) ~= nil
				if not isStickerTask then
					return nil
				end

				local types = loadTypes()
				local candidates = {}
				local sNames = stickerQuests.extractNames(taskDef, desc)

				if #sNames > 0 and types then
					for _, sName in ipairs(sNames) do
						local def = types[sName]
						if type(def) == "table" then
							-- Boost exact sticker icon ID in tokenPriority.quest so dropped stickers on field are prioritized immediately
							if def.Image and tokenPriority and tokenPriority.quest then
								local iconId = string.match(tostring(def.Image), "%d+")
								if iconId then
									tokenPriority.quest[iconId] = true
								end
							end
							if type(def.DescSources) == "table" then
								for _, srcText in ipairs(def.DescSources) do
									local plan = parseOneSource(srcText, sName, playerData)
									if plan then
										table.insert(candidates, plan)
									end
								end
							end
						end
					end
				else
					-- Generic sticker quest (e.g., "Find 3 Hidden Stickers", "Collect 2 Stickers from Leaves", "Collect 1 Sticker with Sticker-Seeker")
					local plan = parseOneSource(desc, "Sticker", playerData)
					if plan then
						table.insert(candidates, plan)
					end
				end

				if #candidates == 0 then
					return nil
				end

				-- Record passive synergies (Hidden Stickers, Leaf fields, Sticker Planter) even while doing normal tasks
				if synergy then
					for _, c in ipairs(candidates) do
						if c.kind == "Hidden" then
							synergy.needHidden = true
						elseif c.kind == "Leaves" and c.fields then
							for _, f in ipairs(c.fields) do
								synergy.leafFields[f] = true
							end
						elseif c.kind == "Planter" then
							table.insert(synergy.planterReqs, {
								title = title,
								sticker = c.sticker,
								planter = c.planter or "Sticker Planter",
								fields = c.fields,
							})
						end
					end
				end

				-- Pick easiest actionable farming plan (exclude Planter-only since Planter runs passively in planterRewards)
				local activeCandidates = {}
				for _, c in ipairs(candidates) do
					if c.kind ~= "Planter" and c.kind ~= "Hidden" then
						table.insert(activeCandidates, c)
					end
				end
				if #activeCandidates == 0 then
					return nil
				end

				table.sort(activeCandidates, function(a, b)
					if a.score ~= b.score then
						return a.score < b.score
					end
					return tostring(a.sticker) < tostring(b.sticker)
				end)

				local best = activeCandidates[1]
				local key = tostring(title) .. "|" .. tostring(best.sticker) .. "|" .. tostring(best.kind)
				if stickerQuests.isTimedOut(key) then
					return nil
				end

				best.key = key
				best.title = title
				return best
			end
		end
