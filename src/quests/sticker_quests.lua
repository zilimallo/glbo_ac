		-- ============================================================================
		-- Dynamic Sticker Quest Resolver (reads live ReplicatedStorage.Stickers.StickerTypes.DescSources)
		--  * Supports "Obtain To Give" (single or multi-option stickers) and generic "Sticker" tasks
		--  * Full Wiki & 265-sticker catalog rules:
		--      - Rarity tiers 1..5 (blocks Extremely Rare / Unbelievably Rare / 1-in-250+ unless enabled)
		--      - Regular Planters (all 11) + generic planter sources (respects Allowed Planters, 1-slot cap)
		--      - Separate gate for consumable Sticker Planter (cfg.autoquest.stickerplanter, default OFF)
		--      - Bee Mood (Liked/Disliked fields via live BeeTypes + Wiki fallback), Gifted & Mutated checks
		--      - Direction A fallback: if required Bee is missing from Hive, tries other sources first;
		--        only skips & logs once cleanly if no alternative source remains (never touches RJ/Hive)
		--      - Passive World Events synergy: Fireflies, Sprouts, Puffshrooms, Meteors, Wealth Clock, Stockings
		--      - Date-window & Nighttime filters; blocks consumable-burn / Hub-only / leaderboard / quest-reward sources
		--  * Enforces per-sticker time limit (cfg.autoquest.stickermaxmins) to prevent infinite grinding
		-- ============================================================================
		local stickerQuests = {
			typesCache = nil,
			sortedNames = nil,
			byId = nil,
			beePrefsCache = nil,
			cooldowns = {},
			loggedMissing = {},
			activeKey = nil,
			activeStart = nil,
		}

		do
			local DEFAULT_LEAF_FIELDS = { "Sunflower Field", "Mushroom Field", "Clover Field", "Strawberry Field", "Bamboo Field" }

			local MONTHS = {
				january = 1, jan = 1,
				february = 2, feb = 2,
				march = 3, mar = 3,
				april = 4, apr = 4,
				may = 5,
				june = 6, jun = 6,
				july = 7, jul = 7,
				august = 8, aug = 8,
				september = 9, sep = 9, sept = 9,
				october = 10, oct = 10,
				november = 11, nov = 11,
				december = 12, dec = 12,
			}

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
				"robo bear challenge",
				"robo party",
				"completing ",
				"pack of ",
				"standing beekeeper",
				"radioactive",
				"hive hub",
				"red extract",
				"blue extract",
				"purple potion",
				"star jelly",
				"glitter",
				"royal jelly",
				"festive gifts",
				"festive wreaths",
			}

			local REGULAR_PLANTERS = {
				"The Planter Of Plenty",
				"Heat-Treated Planter",
				"Hydroponic Planter",
				"Pesticide Planter",
				"Red Clay Planter",
				"Blue Clay Planter",
				"Plastic Planter",
				"Candy Planter",
				"Tacky Planter",
				"Petal Planter",
				"Paper Planter",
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

			-- BSS Wiki fallback for Bee Liked / Disliked fields (used only if ReplicatedStorage.BeeTypes lacks them)
			local WIKI_BEE_PREFS = {
				basic = { liked = { "Sunflower Field", "Clover Field", "Mountain Top Field" }, disliked = { "Spider Field" } },
				bomber = { liked = { "Dandelion Field", "Sunflower Field", "Pumpkin Patch" }, disliked = { "Blue Flower Field" } },
				brave = { liked = { "Spider Field", "Cactus Field", "Pepper Patch" }, disliked = { "Dandelion Field" } },
				bumble = { liked = { "Blue Flower Field", "Bamboo Field" }, disliked = { "Strawberry Field" } },
				cool = { liked = { "Blue Flower Field", "Bamboo Field", "Pine Tree Forest" }, disliked = { "Strawberry Field" } },
				hasty = { liked = { "Sunflower Field", "Cactus Field", "Pumpkin Patch" }, disliked = { "Stump Field" } },
				looker = { liked = { "Clover Field", "Mountain Top Field", "Sunflower Field" }, disliked = { "Mushroom Field" } },
				rad = { liked = { "Strawberry Field", "Rose Field", "Pepper Patch" }, disliked = { "Pine Tree Forest" } },
				rascal = { liked = { "Rose Field", "Strawberry Field", "Pineapple Patch" }, disliked = { "Pine Tree Forest" } },
				stubborn = { liked = { "Dandelion Field", "Strawberry Field" }, disliked = { "Rose Field" } },
				bubble = { liked = { "Blue Flower Field", "Pine Tree Forest" }, disliked = { "Strawberry Field" } },
				bucko = { liked = { "Blue Flower Field", "Bamboo Field", "Pine Tree Forest" }, disliked = { "Rose Field" } },
				commander = { liked = { "Clover Field", "Spider Field", "Mountain Top Field" }, disliked = { "Dandelion Field" } },
				demo = { liked = { "Dandelion Field", "Sunflower Field", "Pumpkin Patch" }, disliked = { "Blue Flower Field" } },
				exhausted = { liked = { "Sunflower Field", "Dandelion Field", "Stump Field" }, disliked = { "Cactus Field" } },
				fire = { liked = { "Mushroom Field", "Strawberry Field", "Pepper Patch" }, disliked = { "Pine Tree Forest" } },
				frosty = { liked = { "Blue Flower Field", "Pine Tree Forest" }, disliked = { "Mushroom Field" } },
				honey = { liked = { "Sunflower Field", "Clover Field", "Pineapple Patch" }, disliked = { "Spider Field" } },
				rage = { liked = { "Rose Field", "Spider Field" }, disliked = { "Blue Flower Field" } },
				riley = { liked = { "Mushroom Field", "Strawberry Field", "Rose Field" }, disliked = { "Pine Tree Forest" } },
				shocked = { liked = { "Dandelion Field", "Spider Field", "Pineapple Patch" }, disliked = { "Mushroom Field" } },
				baby = { liked = { "Dandelion Field", "Strawberry Field", "Clover Field" }, disliked = { "Spider Field" } },
				carpenter = { liked = { "Pine Tree Forest", "Stump Field" }, disliked = { "Cactus Field" } },
				demon = { liked = { "Mushroom Field", "Pepper Patch" }, disliked = { "Mountain Top Field" } },
				diamond = { liked = { "Blue Flower Field", "Pine Tree Forest", "Clover Field" }, disliked = { "Pumpkin Patch" } },
				lion = { liked = { "Pineapple Patch", "Sunflower Field" }, disliked = { "Blue Flower Field" } },
				music = { liked = { "Clover Field", "Dandelion Field", "Pumpkin Patch" }, disliked = { "Cactus Field" } },
				ninja = { liked = { "Bamboo Field", "Blue Flower Field" }, disliked = { "Mushroom Field" } },
				shy = { liked = { "Strawberry Field", "Rose Field", "Pineapple Patch" }, disliked = { "Spider Field" } },
				buoyant = { liked = { "Bamboo Field", "Coconut Field" }, disliked = { "Pepper Patch" } },
				fuzzy = { liked = { "Dandelion Field", "Pineapple Patch" }, disliked = { "Mountain Top Field" } },
				precise = { liked = { "Rose Field", "Mountain Top Field" }, disliked = { "Pine Tree Forest" } },
				spicy = { liked = { "Pepper Patch", "Strawberry Field" }, disliked = { "Stump Field" } },
				tadpole = { liked = { "Pine Tree Forest", "Blue Flower Field", "Stump Field" }, disliked = { "Cactus Field" } },
				vector = { liked = { "Coconut Field", "Spider Field" }, disliked = { "Pineapple Patch" } },
				bear = { liked = { "Pumpkin Patch", "Pine Tree Forest" }, disliked = { "Blue Flower Field" } },
				cobalt = { liked = { "Blue Flower Field", "Pine Tree Forest", "Cactus Field" }, disliked = { "Strawberry Field" } },
				crimson = { liked = { "Rose Field", "Strawberry Field", "Cactus Field" }, disliked = { "Blue Flower Field" } },
				digital = { liked = { "Mountain Top Field", "Coconut Field", "Clover Field" }, disliked = { "Dandelion Field" } },
				festive = { liked = { "Pine Tree Forest", "Strawberry Field", "Mountain Top Field" }, disliked = { "Spider Field" } },
				gummy = { liked = { "Pineapple Patch", "Stump Field", "Mountain Top Field" }, disliked = { "Pumpkin Patch" } },
				photon = { liked = { "Sunflower Field", "Pineapple Patch" }, disliked = { "Mushroom Field" } },
				puppy = { liked = { "Clover Field", "Pumpkin Patch" }, disliked = { "Rose Field" } },
				tabby = { liked = { "Clover Field", "Spider Field" }, disliked = { "Cactus Field" } },
				vicious = { liked = { "Cactus Field", "Rose Field", "Spider Field" }, disliked = { "Dandelion Field" } },
				windy = { liked = { "Dandelion Field", "Coconut Field", "Pineapple Patch" }, disliked = { "Strawberry Field" } },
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

			local function extractFieldList(rawFieldTbl)
				local out = {}
				local seen = {}
				if type(rawFieldTbl) ~= "table" then
					return out
				end
				for k, v in pairs(rawFieldTbl) do
					local fname = nil
					if type(v) == "string" then
						fname = v
					elseif type(k) == "string" and v == true then
						fname = k
					end
					if fname and not seen[fname] then
						seen[fname] = true
						table.insert(out, fname)
					end
				end
				return out
			end

			local function loadBeePrefs()
				if stickerQuests.beePrefsCache then
					return stickerQuests.beePrefsCache
				end
				local prefs = {}
				for k, v in pairs(WIKI_BEE_PREFS) do
					prefs[k] = { liked = v.liked, disliked = v.disliked }
				end
				pcall(function()
					local btMod = ReplicatedStorage:FindFirstChild("BeeTypes")
					if not btMod then
						return
					end
					local raw = secureCall(require, btMod)
					if type(raw) == "table" and type(raw.GetTypes) == "function" then
						raw = secureCall(raw.GetTypes)
					end
					if type(raw) ~= "table" then
						return
					end
					for bKey, bDef in pairs(raw) do
						if type(bDef) == "table" then
							local norm = string.lower(string.gsub(tostring(bDef.Name or bKey), "%s*[Bb]ee$", ""))
							norm = string.gsub(norm, "%s+", "")
							local liked = extractFieldList(bDef.LikedFields or bDef.Likes)
							local disliked = extractFieldList(bDef.DislikedFields or bDef.Dislikes)
							if #liked > 0 or #disliked > 0 then
								prefs[norm] = {
									liked = (#liked > 0) and liked or (prefs[norm] and prefs[norm].liked) or {},
									disliked = (#disliked > 0) and disliked or (prefs[norm] and prefs[norm].disliked) or {},
								}
							end
						end
					end
				end)
				stickerQuests.beePrefsCache = prefs
				return prefs
			end

			local function isWithinDateWindow(srcText)
				local low = string.lower(tostring(srcText or ""))
				local m1s, d1s, m2s, d2s = string.match(low, "between%s+([%a]+)%s+(%d+)%s+and%s+([%a]+)%s+(%d+)")
				if not m1s then
					return true
				end
				local m1, d1 = MONTHS[m1s], tonumber(d1s)
				local m2, d2 = MONTHS[m2s], tonumber(d2s)
				if not (m1 and d1 and m2 and d2) then
					return true
				end
				local dt = os.date("*t")
				local cur = dt.month * 100 + dt.day
				local sVal = m1 * 100 + d1
				local eVal = m2 * 100 + d2
				if sVal <= eVal then
					return cur >= sVal and cur <= eVal
				else
					return cur >= sVal or cur <= eVal
				end
			end

			function stickerQuests.parseRarity(srcText)
				local s = string.lower(tostring(srcText or ""))
				if string.find(s, "unfathomably rare", 1, true)
					or string.find(s, "unbelievably rare", 1, true)
					or string.find(s, "nearly impossible", 1, true)
					or string.find(s, "almost impossible", 1, true) then
					return 5, "Nearly Impossible"
				end
				-- Explicit 1-in-N odds (e.g. "1 in 250 chance", "1 in 1,000 chance")
				local denomStr = string.match(s, "1%s+in%s+([%d,]+)")
				if denomStr then
					local denom = tonumber((string.gsub(denomStr, ",", "")))
					if denom then
						if denom >= 500 then
							return 5, "1 in " .. denomStr
						elseif denom >= 200 then
							return 4, "1 in " .. denomStr
						elseif denom >= 50 then
							return 3, "1 in " .. denomStr
						end
					end
				end
				if string.find(s, "extremely rare", 1, true) then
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
				if kind == "StickerPlanter" then
					return aq.stickerplanter == true
				end
				local srcCfg = aq.stickersources
				if type(srcCfg) ~= "table" or next(srcCfg) == nil then
					-- Default safe sources ON when dropdown has not been explicitly customized
					return kind == "Leaves"
						or kind == "Hidden"
						or kind == "Tools"
						or kind == "Mobs"
						or kind == "Bees"
						or kind == "RegularPlanter"
						or kind == "WorldEvent"
				end
				local map = {
					Leaves = "Leaves",
					Hidden = "Hidden Stickers",
					Tools = "Tools",
					Mobs = "Mobs",
					Bees = "Bees",
					RegularPlanter = "Planters",
					WorldEvent = "World Events",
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

			local function playerHasBee(beeName, playerData, needGifted, needMutated)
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
									local giftedOk = (not needGifted) or (slot.Gifted == true)
									local mutaOk = (not needMutated) or (slot.Mutas ~= nil and (type(slot.Mutas) ~= "table" or next(slot.Mutas) ~= nil))
									if giftedOk and mutaOk then
										return true
									end
								end
							end
						end
					end
				end
				return false
			end

			local function getAllowedRegularPlanters()
				local allowed = cfg and cfg.autoquest and cfg.autoquest.allowedplanters
				if type(allowed) == "table" and next(allowed) ~= nil then
					return allowed
				end
				local nectarAllowed = cfg and cfg.planters and cfg.planters.nectar and cfg.planters.nectar.allowedplanters
				if type(nectarAllowed) == "table" and next(nectarAllowed) ~= nil then
					return nectarAllowed
				end
				return nil
			end

			local function makeStickerPlanterPlan(srcText, stickerName, playerData, rarityTier, rarityLabel)
				if not stickerQuests.sourceAllowed("StickerPlanter") then
					return nil
				end
				local aq = cfg and cfg.autoquest
				local maxUse = math.max(0, math.floor(tonumber(aq and aq.stickerplantermaxuse) or 0))
				local keepMin = math.max(0, math.floor(tonumber(aq and aq.stickerplanterkeep) or 0))
				local used = (state and state.stickerPlanterUsed) or 0
				local ownedCount = (playerData and playerData.Eggs and tonumber(playerData.Eggs.StickerPlanter)) or 0
				if ownedCount == 0 and inventory and inventory.Fetch then
					local okF, inv = pcall(function() return inventory:Fetch() end)
					if okF and type(inv) == "table" then
						ownedCount = tonumber(inv["Sticker Planter"]) or 0
					end
				end
				local withinCap = (maxUse == 0 or used < maxUse)
				local aboveReserve = ownedCount > keepMin
				if withinCap and aboveReserve then
					local fields = extractFields(srcText)
					return {
						kind = "Planter",
						isStickerPlanter = true,
						sticker = stickerName,
						planter = "Sticker Planter",
						fields = fields,
						rarity = rarityTier or 1,
						rarityLabel = rarityLabel or "Common",
						score = (rarityTier or 1) * 10 + 9,
						detail = "Sticker Planter" .. (#fields > 0 and (" @ " .. fields[1]) or ""),
					}
				end
				return nil
			end

			local function parseOneSource(srcText, stickerName, playerData, missingBeesOut)
				if type(srcText) ~= "string" or srcText == "" then
					return nil
				end
				local low = string.lower(srcText)

				-- Skip out-of-season date-window sources (e.g. Star Signs "between May 21 and June 20")
				if not isWithinDateWindow(srcText) then
					return nil
				end

				-- Skip Nighttime-only sources during daytime
				if string.find(low, "during nighttime", 1, true) or string.find(low, "at night", 1, true) then
					local ct = Lighting and Lighting.ClockTime or 12
					if not (ct >= 19 or ct <= 5) then
						return nil
					end
				end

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

				-- 2) Passive World Events (Wealth Clock / Stockings / Fireflies / Sprouts / Puffshrooms / Meteors)
				-- Checked BEFORE Tools so "Using the Wealth Clock" is never misclassified as a collector tool
				if string.find(low, "wealth clock", 1, true) then
					if stickerQuests.sourceAllowed("WorldEvent") then
						return {
							kind = "WorldEvent",
							event = "WealthClock",
							sticker = stickerName,
							rarity = rarityTier,
							rarityLabel = rarityLabel,
							score = rarityTier * 10 + 7,
							detail = "Wealth Clock",
						}
					end
					return nil
				end
				if string.find(low, "stocking", 1, true) then
					if state and state.beesmas and stickerQuests.sourceAllowed("WorldEvent") then
						return {
							kind = "WorldEvent",
							event = "Stockings",
							sticker = stickerName,
							rarity = rarityTier,
							rarityLabel = rarityLabel,
							score = rarityTier * 10 + 7,
							detail = "Stockings",
						}
					end
					return nil
				end
				if string.find(low, "firefl", 1, true) then
					if stickerQuests.sourceAllowed("WorldEvent") then
						return {
							kind = "WorldEvent",
							event = "Fireflies",
							sticker = stickerName,
							rarity = rarityTier,
							rarityLabel = rarityLabel,
							score = rarityTier * 10 + 7,
							detail = "Fireflies",
						}
					end
					return nil
				end
				if string.find(low, "sprout", 1, true) then
					if stickerQuests.sourceAllowed("WorldEvent") then
						return {
							kind = "WorldEvent",
							event = "Sprouts",
							sticker = stickerName,
							rarity = rarityTier,
							rarityLabel = rarityLabel,
							score = rarityTier * 10 + 7,
							detail = "Sprouts",
						}
					end
					return nil
				end
				if string.find(low, "puffshroom", 1, true) then
					if stickerQuests.sourceAllowed("WorldEvent") then
						local fields = extractFields(srcText)
						return {
							kind = "WorldEvent",
							event = "Puffshrooms",
							fields = fields,
							sticker = stickerName,
							rarity = rarityTier,
							rarityLabel = rarityLabel,
							score = rarityTier * 10 + 7,
							detail = "Puffshrooms",
						}
					end
					return nil
				end
				if string.find(low, "mythic meteor", 1, true) then
					if stickerQuests.sourceAllowed("WorldEvent") then
						return {
							kind = "WorldEvent",
							event = "Meteors",
							sticker = stickerName,
							rarity = rarityTier,
							rarityLabel = rarityLabel,
							score = rarityTier * 10 + 7,
							detail = "Mythic Meteors",
						}
					end
					return nil
				end

				-- 3) Leaves on specific fields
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

				-- 4a) Consumable Sticker Planter (explicitly gated by Allow Sticker Planter + session max use & inventory reserve)
				if string.find(low, "sticker planter", 1, true) then
					return makeStickerPlanterPlan(srcText, stickerName, playerData, rarityTier, rarityLabel)
				end

				-- 4b) Never burn Ticket / Festive consumable planters automatically
				if string.find(low, "festive planter", 1, true) or string.find(low, "ticket planter", 1, true) then
					return nil
				end

				-- 4c) Regular Planters (all 11) + generic "from planters" / "any planter" / "harvesting a planter"
				if string.find(low, "planter", 1, true) then
					if stickerQuests.sourceAllowed("RegularPlanter") then
						local matchedPlanter = nil
						for _, pName in ipairs(REGULAR_PLANTERS) do
							if string.find(low, string.lower(pName), 1, true) then
								matchedPlanter = pName
								break
							end
						end
						local isGeneric = (matchedPlanter == nil) and (
							string.find(low, "from planter", 1, true)
							or string.find(low, "any planter", 1, true)
							or string.find(low, "harvesting a planter", 1, true)
							or string.find(low, "harvesting planter", 1, true)
						)
						if matchedPlanter or isGeneric then
							local allowed = getAllowedRegularPlanters()
							if matchedPlanter then
								if allowed and not allowed[matchedPlanter] then
									return nil
								end
								if inventory and inventory.planters and not inventory.planters[matchedPlanter] then
									return nil
								end
							end
							local fields = extractFields(srcText)
							return {
								kind = "Planter",
								isStickerPlanter = false,
								sticker = stickerName,
								planter = matchedPlanter,
								fields = fields,
								rarity = rarityTier,
								rarityLabel = rarityLabel,
								score = rarityTier * 10 + 8,
								detail = (matchedPlanter or "Planter") .. (#fields > 0 and (" @ " .. fields[1]) or ""),
							}
						end
					end
					return nil
				end

				-- 5) Specific Collector / Tool (including Sticker-Seeker, Petal Wand, Scythe, etc.)
				if string.find(low, "using the ", 1, true) or string.find(low, "with the ", 1, true) or string.find(low, "using ", 1, true) or string.find(low, "sticker-seeker", 1, true) then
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

				-- 6) Mobs / Bosses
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

				-- 7) Specific Bee gathering / happy / upset / Gifted / Mutated (Direction A: fallback if missing)
				if stickerQuests.sourceAllowed("Bees") then
					local beeRaw = string.match(low, "([%a]+)%s+bee")
					if beeRaw and beeRaw ~= "bear" and beeRaw ~= "gifted" and beeRaw ~= "mutated" and beeRaw ~= "any" and beeRaw ~= "wild" then
						local needGifted = string.find(low, "gifted " .. beeRaw .. " bee", 1, true) ~= nil
							or string.find(low, "gifted ", 1, true) ~= nil
						local needMutated = string.find(low, "mutated ", 1, true) ~= nil
						local capBee = string.upper(string.sub(beeRaw, 1, 1)) .. string.sub(beeRaw, 2) .. " Bee"
						local beeLabel = (needGifted and "Gifted " or "") .. (needMutated and "Mutated " or "") .. capBee

						if not playerHasBee(beeRaw, playerData, needGifted, needMutated) then
							if type(missingBeesOut) == "table" then
								table.insert(missingBeesOut, { sticker = stickerName, bee = beeLabel })
							end
							return nil
						end

						local fields = extractPreferredFields(srcText)
						local wantHappy = string.find(low, "very happy", 1, true) ~= nil or string.find(low, "while happy", 1, true) ~= nil
						local wantUpset = string.find(low, "upset", 1, true) ~= nil or string.find(low, "unhappy", 1, true) ~= nil
						local moodTag = nil

						if wantHappy or wantUpset then
							local prefs = loadBeePrefs()
							local bPref = prefs[beeRaw]
							local moodList = bPref and (wantHappy and bPref.liked or bPref.disliked) or nil
							local validMood = {}
							if type(moodList) == "table" then
								for _, mf in ipairs(moodList) do
									if availableFields and availableFields[mf] then
										table.insert(validMood, mf)
									end
								end
							end
							if #fields == 0 then
								fields = validMood
							elseif #validMood > 0 then
								-- Intersect explicit fields with mood fields when overlap exists
								local mSet = {}
								for _, mf in ipairs(validMood) do mSet[mf] = true end
								local inter = {}
								for _, ef in ipairs(fields) do
									if mSet[ef] then table.insert(inter, ef) end
								end
								if #inter > 0 then
									fields = inter
								end
							end
							if #fields == 0 then
								return nil
							end
							moodTag = wantHappy and "Happy" or "Upset"
						end

						return {
							kind = "Bees",
							sticker = stickerName,
							bee = beeLabel,
							mood = moodTag,
							fields = fields,
							rarity = rarityTier,
							rarityLabel = rarityLabel,
							score = rarityTier * 10 + 6,
							detail = beeLabel .. (moodTag and (" [" .. moodTag .. "]") or "") .. (#fields > 0 and (" @ " .. fields[1]) or ""),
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
				local missingBees = {}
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
									local plan = parseOneSource(srcText, sName, playerData, missingBees)
									if plan then
										table.insert(candidates, plan)
									end
								end
							end
						end
					end
				else
					-- Generic sticker quest (e.g., "Find 3 Hidden Stickers", "Collect 2 Stickers from Leaves", "Collect 3 Stickers from Planters")
					-- For generic "from Planters" quests, prioritize Sticker Planter first when Allow Sticker Planter is enabled,
					-- and keep regular planters as fallback / extra slots.
					if string.find(lowDesc, "planter", 1, true) then
						local isSpecificPlanter = string.find(lowDesc, "sticker planter", 1, true) ~= nil
							or string.find(lowDesc, "festive planter", 1, true) ~= nil
							or string.find(lowDesc, "ticket planter", 1, true) ~= nil
						if not isSpecificPlanter then
							for _, pName in ipairs(REGULAR_PLANTERS) do
								if string.find(lowDesc, string.lower(pName), 1, true) then
									isSpecificPlanter = true
									break
								end
							end
						end
						if not isSpecificPlanter then
							local spPlan = makeStickerPlanterPlan(desc, "Sticker", playerData, 1, "Common")
							if spPlan then
								table.insert(candidates, spPlan)
							end
						end
					end
					local plan = parseOneSource(desc, "Sticker", playerData, missingBees)
					if plan then
						table.insert(candidates, plan)
					end
				end

				-- Direction A: if NO valid source remains and a required bee was missing from Hive, log cleanly once and skip
				if #candidates == 0 then
					if #missingBees > 0 then
						local mb = missingBees[1]
						local logKey = tostring(title) .. "|" .. tostring(mb.sticker) .. "|" .. tostring(mb.bee)
						if not stickerQuests.loggedMissing[logKey] then
							stickerQuests.loggedMissing[logKey] = true
							logger.log("Auto Quest: Skipped sticker '" .. tostring(mb.sticker) .. "' (needs " .. tostring(mb.bee) .. " in Hive, no alternative source)")
						end
					end
					return nil
				end

				-- Record passive synergies (Hidden Stickers, Leaf fields, Planters, World Events) even while doing normal tasks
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
								planter = c.planter,
								isStickerPlanter = c.isStickerPlanter == true,
								fields = c.fields,
							})
						elseif c.kind == "WorldEvent" then
							if c.event == "Fireflies" then
								synergy.needFireflies = true
							elseif c.event == "Sprouts" then
								synergy.needSprouts = true
							elseif c.event == "Puffshrooms" then
								synergy.needPuffshrooms = true
							elseif c.event == "Meteors" then
								synergy.needMeteors = true
							elseif c.event == "WealthClock" then
								synergy.needWealthClock = true
							elseif c.event == "Stockings" then
								synergy.needStockings = true
							end
						end
					end
				end

				-- Pick easiest actionable farming plan (Planter / Hidden / WorldEvent run passively without blocking farming)
				local activeCandidates = {}
				for _, c in ipairs(candidates) do
					if c.kind ~= "Planter" and c.kind ~= "Hidden" and c.kind ~= "WorldEvent" then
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
