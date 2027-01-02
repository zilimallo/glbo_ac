		-- @include src/quests/sticker_quests.lua

		questData = {
			bond = {
				10,
				50,
				250,
				1000,
				5000,
				20000,
				80000,
				350000,
				800000,
				2000000,
				4000000,
				8000000,
				15000000,
				30000000,
				150000000,
				600000000,
				2.5e9,
				1e10,
				2.5e10,
				5e11,
				5e12,
				1e14,
				1e15,
				1e16,
			},
			shrineitems = {
				"Cloud Vial",
				"Sunflower Seed",
				"Blueberries",
				"Pineapples",
				"Oil",
				"Blue Extract",
				"Red Extract",
				"Gold Egg",
				"Tropical Drink",
				"Basic Egg",
				"Treat",
				"Glue",
				"Royal Jellies",
				"Strawberries",
				"Silver Egg",
				"Star Jelly",
				"Purple Potion",
			},
			feeditems = {
				"Treat",
				"Sunflower Seed",
				"Pineapple",
				"Strawberry",
				"Strawberries",
				"Blueberry",
				"Blueberries",
				"Moon Charm",
			},
			pollentypes = {
				"White Pollen",
				"Red Pollen",
				"Blue Pollen",
				"Blue Flowers",
				"Red Flowers",
				"White Flowers",
			},
			petaltypes = {
				"Red Bloom",
				"Blue Bloom",
				"White Bloom",
				"Green Bloom",
				"Black Bloom",
				"Yellow Bloom",
				"Scarlet Bloom",
				"Cyan Bloom",
				"Grey Bloom",
				"Violet Bloom",
				"Pink Bloom",
				"Marigold Bloom",
				"Periwinkle Bloom",
			},
			tools = {
				"Scooper",
				"Rake",
				"Clippers",
				"Magnet",
				"Vacuum",
				"Super-Scooper",
				"Pulsar",
				"Electro-Magnet",
				"Scissors",
				"Honey Dipper",
				"Bubble Wand",
				"Scythe",
				"Golden Rake",
				"Spark Staff",
				"Porcelain Dipper",
				"Petal Wand",
				"Tide Popper",
				"Dark Scythe",
				"Gummyballer",
			},
			blackbear = {
				"Sunflower Start",
				"Dandelion Deed",
				"Pollen Fetcher",
				"Red Request",
				"Into The Blue",
				"Variety Fetcher",
				"Bamboo Boogie",
				"Red Request 2",
				"Cobweb Sweeper",
				"Leisure Loot",
				"White Pollen Wrangler",
				"Pineapple Picking",
				"Pollen Fetcher 2",
				"Weed Wacker",
				"Red + Blue = Gold",
				"Colorless Collection",
				"Spirit Of Springtime",
				"Weed Wacker 2",
				"Pollen Fetcher 3",
				"Lucky Landscaping",
				"Azure Adventure",
				"Pink Pineapples",
				"Blue Mushrooms",
				"Cobweb Sweeper 2",
				"Rojo-A-Go-Go",
				"Pumpkin Plower",
				"Pollen Fetcher 4",
				"Bouncing Around Biomes",
				"Blue Pineapples",
				"Rose Request",
				"Search For The White Clover",
				"Stomping Grounds",
				"Collecting Cliffside",
				"Mountain Meandering",
				"Quest Of Legends",
				"High Altitude",
				"Blissfully Blue",
				"Rouge Round-up",
				"White As Snow",
				"Solo On The Stump",
				"Colorful Craving",
				"Pumpkins, Please!",
				"Smorgasbord",
				"Pollen Fetcher 5",
				"White Clover Redux",
				"Strawberry Field Forever",
				"Tasting The Sky",
				"Whispy And Crispy",
				"Walk Through The Woods",
				"Get Red-y",
				"One Stop On The Tip Top",
				"Blue Mushrooms 2",
				"Pretty Pumpkins",
				"Black Bear, Why?",
				"Bee A Star",
				"Bamboo Boogie 2: Bamboo Boogaloo",
				"Rocky Red Mountain",
				"Can't Without Ants",
				"The 15 Bee Zone",
				"Bubble Trouble",
				"Sweet And Sour",
				"Rare Red Clover",
				"Low Tier Treck",
				"Okey-Pokey",
				"Pollen Fetcher 6",
				"Capsaicin Collector",
				"Mountain Mix",
				"You Blue It",
				"Variety Fetcher 2",
				"Getting Stumped",
				"Weed Wacker 3",
				"All-Whitey Then",
				"Red Delicacy",
				"Boss Battles",
				"Myth In The Making",
			},
			motherbear = {
				"Treat Tutorial",
				"Bonding With Bees",
				"Search For A Sunflower Seed",
				"The Gist Of Jellies",
				"Search For Strawberries",
				"Binging On Blueberries",
				"Royal Jelly Jamboree",
				"Search For Sunflower Seeds",
				"Picking Out Pineapples",
				"Seven To Seven",
				"Mother Bear's Midterm",
				"Eight To Eight",
				"Sights On The Stars",
				"The Family Final",
			},
			pandabear = {
				"Lesson on Ladybugs",
				"Rhino Rumble",
				"Beetle Battle",
				"Spider Slayer",
				"Ladybug Bonker",
				"Spider Slayer 2",
				"Rhino Wrecking",
				"Final Showdown",
				"Werewolf Hunter",
				"Skirmish with Scorpions",
				"Mantis Massacre",
				"The REAL Final Showdown",
				"Ant Arrival",
				"Winged Wack Attack",
				"Fire Fighter",
				"Army Ant Assault",
				"Colossal Combat",
				"Eager Exterminator",
				"Leaper Lickin'",
				"Colossal Combat 2",
				"Outrageous Onslaught",
				"Royal Rumble",
				"Ultimate Ant Annihilation 1",
				"Ultimate Ant Annihilation 2",
				"Ultimate Ant Annihilation 3",
				"Ultimate Ant Annihilation 4",
				"Ultimate Ant Annihilation 5",
				"Ready For The Red Drive?",
			},
			sciencebear = {
				"Preliminary Research",
				"Biology Study",
				"Proving The Hypothesis",
				"Bear Botany",
				"Kingdom Collection",
				"Defensive Adaptions",
				"Benefits of Technology",
				"Spider Study",
				"Roses And Weeds",
				"Blue Review",
				"Ongoing Progress",
				"Red / Blue Duality",
				"Costs Of Computation",
				"Pollination Practice",
				"Optimizing Abilities",
				"Ready For Infrared",
				"Breaking Down Badges",
				"Subsidized Agriculture",
				"Meticulously Crafted",
				"Smart, Not Hard",
				"Limits of Language",
				"Patterns and Probability",
				"Chemical Analysis",
				"Mark Mechanics",
				"Meditating On Phenomenon",
				"Beesperanto",
				"Hive Minded Bias",
				"Mushroom Measurement Monotony",
				"The Power Of Information",
				"Testing Teamwork",
				"Epistemological Endeavor",
				"Repairing The White Drive",
				"Corrupting The Glitched Drive",
			},
			dapperbear = {
				"Planter Practice",
				"Liquid Motivation",
				"A Good Infection",
				"All About Appearances",
				"Means of Mutation",
				"Creative Comforts",
				"Keeping It Chromatic",
				"Wandering Ambition",
				"Unintended Intimidation",
				"The Long Haul",
				"The Trick To Tickets",
				"Invigorating View",
				"Ongoing Maintanence",
				"Solitarily Steadfast",
				"More Than Myth",
				"Sticker Style",
				"Barter For The Blue Drive",
			},
			spiritbear = {
				"Spirit's Starter",
				"The First Offering",
				"Rules Of The Road",
				"QR Quest",
				"Pleasant Pastimes",
				"Nature's Lessons",
				"The Gifts Of Life",
				"Out-Questing Questions",
				"Forcefully Friendly",
				"Sway Away",
				"Memories of Memories",
				"Beans Becoming",
				"Do You Bee-lieve In Magic?",
				"The Ways Of The Winds",
				"Beauty Duty",
				"Witness Grandeur",
				"Beeternity",
				"A Breath Of Blue",
				"Glory Of Goo",
				"Tickle The Wind",
				"Rhubarb That Could Have Been",
				"Dreams Of Being A Bee",
				"The Sky Over The Stump",
				"Space Oblivion",
				"Pollenpalooza",
				"Dancing With Stick Bug",
				"Bear Without Despair",
				"Spirit Spree",
				"Echoing Call",
				"Spring Out Of The Mountain",
			},
			petalfields = {
				White = { "Dandelion Field", "Spider Field", "Coconut Field" },
				Red = { "Pepper Patch", "Mushroom Field", "Strawberry Field", "Rose Field" },
				Blue = { "Pine Tree Forest", "Bamboo Field", "Blue Flower Field", "Stump Field" },
				Green = { "Cactus Field", "Clover Field" },
				Pink = { "Strawberry Field" },
				Black = { "Cactus Field" },
				Yellow = { "Sunflower Field", "Pineapple Patch" },
				Grey = { "Dandelion Field", "Rose Field", "Pumpkin Patch" },
				Cyan = { "Stump Field", "Pumpkin Patch", "Pineapple Patch", "Blue Flower Field" },
				Scarlet = { "Pepper Patch", "Mountain Top Field", "Rose Field" },
				Violet = { "Rose Field", "Clover Field" },
				Marigold = { "Mountain Top Field" },
			},
			Status = function(v132, ...)
				local v133 = {}

				for k, v134 in next, { ... }, nil do
					if type(v134) == "string" then
						table.insert(v133, (k > 1 and " " or "") .. v134)
					else
						table.insert(v133, (k > 1 and " " or "") .. v134)
					end
				end

				local text = table.concat(v133, "")

				if state and string.sub(text, 1, 12) == "Auto Quest: " then
					local clean = string.sub(text, 13)
					-- Ignore transient tool-restore logs so the real active quest stays visible on HUD
					if not string.find(clean, "(Default Tool)", 1, true) and not string.find(clean, "(Last Tool)", 1, true) then
						state.activeQuestText = clean
						state.activeQuestAt = os.clock()
					end
				end

				if not v132.text or v132.text ~= text then
					v132.text = text
					v132.texttime = os.clock()
					logger.log(text)
				else
					local texttime = v132.texttime

					if os.clock() - texttime > 30 then
						v132.text = text
						v132.texttime = os.clock()
						logger.log(text)
						return
					end
				end
			end,
		}

		local function v132(label)
			local v134 = 0
			local dialog = gameGui.Dialog
			local OnettWithStickers, imageLabel

			questData.claimcooldown = questData.claimcooldown or {}

			if questData.claimcooldown[label] and os.clock() < questData.claimcooldown[label] then
				return
			end

			if label ~= "Onett" then
				OnettWithStickers = workspace.NPCs[label]
				imageLabel = OnettWithStickers.Platform.AlertPos.AlertGui.ImageLabel
			else
				OnettWithStickers = workspace.NPCs:FindFirstChild("Onett With Stickers") or workspace.NPCs.Onett
				imageLabel = OnettWithStickers.Platform.AlertPos.AlertGui.ImageLabel
			end

			if imageLabel.ImageTransparency == 0 or not (label ~= "Polar Bear" or gameApi:Cache({ "NPCs", label })) then
				if logger.setTask then logger.setTask("Quest", "Claim " .. tostring(label)) end
				logger.log("Auto Quest: Claiming", label)
				local exitTo = nil

				while true do
					if not (v134 < 3) or not (imageLabel.ImageTransparency == 0 or not (label ~= "Polar Bear" or gameApi:Cache({ "NPCs", label }))) then
						exitTo = 1
						break
					else
						if not RunService.Heartbeat:Wait() then
							exitTo = 1
							break
						else
							v134 += 1
							goTo(OnettWithStickers.Platform.Position, label)
							secureCall(gameApi.NPCs, localPlayer, OnettWithStickers)
							local now = os.clock()

							while not dialog.Visible and os.clock() - now < 2 do
								RunService.Heartbeat:Wait()
							end

							if dialog.Visible then
								questData.data = nil
								skipDialog(dialog, true)
								task.wait(0.5)
								continue
							end
						end

						break
					end
				end

				if exitTo ~= 1 then
					logger.warn("Failed to open", label, "dialog")
					questData.claimcooldown[label] = os.clock() + 60
					return
				end

				if v134 >= 3 and (imageLabel.ImageTransparency == 0 or not (label ~= "Polar Bear" or gameApi:Cache({ "NPCs", label }))) then
					-- Talked to them 3 times and the quest marker is still there. Usually the client's copy of
					-- your stats has drifted from the server (e.g. 500/500 locally but 476/500 on the server),
					-- so the quest looks done but can't be turned in. Re-download the real data from the server
					-- (same as what a rejoin does) and give it a minute before trying this NPC again.
					logger.warn("Auto Quest:", label, "quest won't turn in, resyncing quest data with the server")
					gameApi:CacheUpdate()
					questData.data = nil
					questData.data2 = nil
					questData.time = nil
					questData.claimcooldown[label] = os.clock() + 60
				end

				questData.data = nil
				questData.data2 = nil
				questData.time = nil

				if v134 > 1 and (not cfg.webhook.enabled or not cfg.webhook.questdone2 or cfg.webhook.url == "") then
					local stats = discord.stats
					stats["Quests Done"] = stats["Quests Done"] + 1
				end

				return true
			end

			return false
		end

		questData.claimAll = function()
			local popStarAura = cfg.autofarm.autopopstar and (buffs["Pop Star Aura"] or buffs["Tidal Surge"]) or cfg.autofarm.autoscorchingstar and buffs["Scorching Star Aura"] or cfg.autofarm.autogummystar and buffs["Gummy Star Aura"]
			local claimedAny = false

			if not popStarAura and cfg.autoquest.claim2 then
				for k in pairs(cfg.autoquest.claim2) do
					if k ~= "Bee Bear" then
						if k == "Brown Bear" or k == "Black Bear" or k == "Mother Bear" or not ((k ~= "Spirit Bear" or state.bees ~= 35) and (k ~= "Onett" or not (state.bees >= 30)) and not ((k == "Polar Bear" or k == "Honey Bee") and state.bees >= 15 or not ((k ~= "Dapper Bear" or not (not not (state.bees >= 10) and state.dapper)) and (k ~= "Riley Bee" or not (not not (state.bees >= 15) and state.redhq)) and (k ~= "Bucko Bee" or not state.bluehq) and (k ~= "Science Bear" or not (state.bees >= 10)) and (k ~= "Panda Bear" or not (state.bees >= 5))))) then
							if v132(k) then
								claimedAny = true
							end
						end
					else
						if not state.beesmas then
							continue
						end
						if not questData.beebear then
							for _, child in ipairs(workspace.NPCs:GetChildren()) do
								if string.find(child.Name, "Bee Bear") then
									questData.beebear = child.Name
									break
								end
							end
						end

						if not questData.beebear then
							cfg.autoquest.claim2[k] = nil
						else
							if v132(questData.beebear) then
								claimedAny = true
							end
						end
					end
				end
			end

			return claimedAny
		end

		v129 = function(options)
			questData.claimAll()

			if not cfg.autoquest.enabled then
				if state then
					state.activeQuestText = nil
					state.activeQuestAt = nil
				end
				if tokenPriority and tokenPriority.quest then
					table.clear(tokenPriority.quest)
				end
				questData.needLeaves = false
				questData.leafFields = nil
				questData.stickerSynergy = nil
				questData.hiveComboReqs = nil
				if stickerQuests then
					stickerQuests.clearActiveTimer()
				end
			else
				local data = {}
				local data2 = {}
				local autoquest = cfg.autoquest
				local ok14 = not questData.data

				if not ok14 then
					local time = questData.time
					ok14 = not not (os.clock() - time > 3)
				end

				if ok14 then
					if tokenPriority and tokenPriority.quest then
						table.clear(tokenPriority.quest)
					end
					questData.needLeaves = false
					questData.leafFields = {}
					questData.hiveComboReqs = { specific = {}, targetBadge = 0 }
					questData.stickerSynergy = {
						needHidden = false,
						leafFields = {},
						planterReqs = {},
						needFireflies = false,
						needSprouts = false,
						needPuffshrooms = false,
						needMeteors = false,
						needWealthClock = false,
						needStockings = false,
					}

					-- Build runtime item icon table once from EggTypes so rare/event item tokens also resolve
					if not questData.dynamicItemIcons then
						questData.dynamicItemIcons = {}
						local okEggs, eggDefs = pcall(secureCall, gameApi.EggTypes)
						if okEggs and type(eggDefs) == "table" then
							for kEgg, eggDef in pairs(eggDefs) do
								if type(eggDef) == "table" and eggDef.Icon then
									local id = string.match(tostring(eggDef.Icon), "%d+")
									if id then
										questData.dynamicItemIcons[string.lower(tostring(kEgg))] = id
										if type(eggDef.Name) == "string" then
											questData.dynamicItemIcons[string.lower(eggDef.Name)] = id
										end
									end
								end
							end
						end
					end

					local questTokenRules = {
						{ pat = "blue boost", label = "Blue Boost", ids = { "1442863423" } },
						{ pat = "red boost", label = "Red Boost", ids = { "1442859163" } },
						{ pat = "honey mark", label = "Honey Mark", ids = { "2499514197" } },
						{ pat = "pollen mark", label = "Pollen Mark", ids = { "2499540966" } },
						{ pat = "festive mark", label = "Festive Mark", ids = { "6077288982" } },
						{ pat = "mark surge", label = "Mark Surge", ids = { "4528379338" } },
						{ pat = "festive gift", label = "Festive Gift", ids = { "1874564120" } },
						{ pat = "token link", label = "Token Link", ids = { "1629547638" } },
						{ pat = "baby love", label = "Baby Love", ids = { "1472256444" } },
						{ pat = "bear morph", label = "Bear Morph", ids = { "1472425802", "1472580249", "1472532912", "1472491940", "1837410537", "2032949183", "1489734171", "2652364563", "2652424740" } },
						{ pat = "inflate balloon", label = "Inflate Balloon", ids = { "8083436978" } },
						{ pat = "surprise party", label = "Surprise Party", ids = { "8083943936" } },
						{ pat = "fuzz bomb", label = "Fuzz Bombs", ids = { "4889322534" } },
						{ pat = "pollen haze", label = "Pollen Haze", ids = { "4889470194" } },
						{ pat = "target practice", label = "Target Practice", ids = { "8173559749" } },
						{ pat = "precision", label = "Precision", ids = { "8173559749" } },
						{ pat = "flame fuel", label = "Flame Fuel", ids = { "4528208186" } },
						{ pat = "summon frog", label = "Summon Frog", ids = { "4528414666" } },
						{ pat = "triangulate", label = "Triangulate", ids = { "4519523935" } },
						{ pat = "inferno", label = "Inferno", ids = { "4519549299" } },
						{ pat = "tornado", label = "Tornado", ids = { "3582519526" } },
						{ pat = "inspire", label = "Inspire", ids = { "2000457501" } },
						{ pat = "melody", label = "Melody", ids = { "253828517" } },
						{ pat = "focus", label = "Focus", ids = { "1629649299" } },
						{ pat = "haste", label = "Haste", ids = { "65867881" } },
						{ pat = "buzz bomb", label = "Buzz Bomb", ids = { "1442725244", "__ABILITY__" } },
						{ pat = "red bomb", label = "Red Bomb", ids = { "1442764904", "__ABILITY__" } },
						{ pat = "blue bomb", label = "Blue Bomb", ids = { "__ABILITY__" } },
						{ pat = "bomb", label = "Bomb", ids = { "1442725244", "__ABILITY__" } },
						{ pat = "boost", label = "Boost", ids = { "1442863423", "1442859163" } },
						{ pat = "mark", label = "Mark", ids = { "2499514197", "2499540966", "6077288982" } },
						{ pat = "sunflower seed", label = "Sunflower Seeds", ids = { "1952682401" }, fields = { "Sunflower Field" } },
						{ pat = "strawberr", label = "Strawberries", ids = { "1952679735", "1952740625" }, fields = { "Strawberry Field", "Rose Field", "Pepper Patch", "Mushroom Field" } },
						{ pat = "blueberr", label = "Blueberries", ids = { "1952680613", "2028453802" }, fields = { "Pine Tree Forest", "Bamboo Field", "Blue Flower Field", "Stump Field" } },
						{ pat = "pineapple", label = "Pineapples", ids = { "1952681305", "1952796032" }, fields = { "Pineapple Patch" } },
						{ pat = "bitterberr", label = "Bitterberries", ids = { "4483236276", "6087985073" } },
						{ pat = "neonberr", label = "Neonberries", ids = { "4483267595", "6087992633" } },
						{ pat = "gingerbread", label = "Gingerbread Bear", ids = { "6077173317" } },
						{ pat = "snowflake", label = "Snowflakes", ids = { "6087969886" } },
						{ pat = "royal jell", label = "Royal Jelly", ids = { "1471882621" } },
						{ pat = "moon charm", label = "Moon Charms", ids = { "2306224708" } },
						{ pat = "red extract", label = "Red Extract", ids = { "2495935291" } },
						{ pat = "blue extract", label = "Blue Extract", ids = { "2495936060" } },
						{ pat = "tropical drink", label = "Tropical Drink", ids = { "3835877932" } },
						{ pat = "magic bean", label = "Magic Bean", ids = { "2529092020" } },
						{ pat = "cloud vial", label = "Cloud Vial", ids = { "3030569073" } },
						{ pat = "field dice", label = "Field Dice", ids = { "2863468407" } },
						{ pat = "jelly bean", label = "Jelly Beans", ids = { "3080740120" } },
						{ pat = "star jelly", label = "Star Jelly", ids = { "2319943273" } },
						{ pat = "gumdrop", label = "Gumdrops", ids = { "1838129169" } },
						{ pat = "stinger", label = "Stinger", ids = { "2314214749" } },
						{ pat = "ticket", label = "Tickets", ids = { "1674871631" } },
						{ pat = "enzyme", label = "Enzymes", ids = { "2584584968" } },
						{ pat = "glitter", label = "Glitter", ids = { "2542899798" } },
						{ pat = "glue", label = "Glue", ids = { "2504978518" } },
						{ pat = "oil", label = "Oil", ids = { "2545746569" } },
						{ pat = "treat", label = "Treats", ids = { "2028574353" } },
						{ pat = "fruit", label = "Fruits", ids = { "1952679735", "1952740625", "1952680613", "2028453802", "1952681305", "1952796032", "1952682401" }, fields = { "Strawberry Field", "Pineapple Patch", "Bamboo Field", "Sunflower Field" } },
						{ pat = "honey token", label = "Honey Tokens", ids = { "1472135114", "1952683491" } },
						{ pat = "ability token", label = "Ability Tokens", ids = { "__ABILITY__" } },
					}

					local function resolveQuestTokenInfo(taskDef, desc)
						local tagStr = type(taskDef.Tag) == "string" and taskDef.Tag or ""
						local itemStr = type(taskDef.Item) == "string" and taskDef.Item or ""
						local srcStr = type(taskDef.Source) == "string" and string.lower(taskDef.Source) or ""
						local tagL = string.lower(tagStr)
						local itemL = string.lower(itemStr)
						local descL = string.lower(desc or "")
						local allL = tagL .. " " .. itemL .. " " .. srcStr .. " " .. descL

						-- Skip non-field / boss / mob / event sources handled by dedicated systems
						local skipSources = {
							"planter", "dispenser", "memory match", "sticker", "shop", "blender",
							"wind shrine", "hive", "rosebud", "windy", "stick bug", "stick nymph",
							"mondo", "snowbear", "puffshroom", "sprout", "vicious", "commando",
							"coconut crab", "king beetle", "tunnel bear", "stump snail", "werewolf",
							"spider", "mantis", "scorpion", "ladybug", "rhino", "aphid",
							"firefl", "meteor", "stocking", "samovar", "wreath", "candles",
							"lid art", "feast", "ant", "robo", "cog", "anomaly", "bramble",
							"bamboo shoot", "sparkle", "festive", "jelly bean", "cloud vial",
						}
						for _, bad in ipairs(skipSources) do
							if string.find(allL, bad, 1, true) then
								return nil
							end
						end

						local isLeaf = taskDef.Type == "Collect Leaves"
							or tagL == "leaf" or tagL == "leaves"
							or string.find(descL, "from leaves", 1, true) ~= nil
							or string.find(descL, "leaf token", 1, true) ~= nil
							or string.find(descL, "leaves in ", 1, true) ~= nil
							or string.find(descL, "pop %d+ leaves") ~= nil

						local ids = {}
						local label = nil
						local fruitFields = nil
						local haystack = tagL .. " " .. itemL .. " " .. descL

						for _, rule in ipairs(questTokenRules) do
							if string.find(haystack, rule.pat, 1, true) then
								label = rule.label
								for _, id in ipairs(rule.ids) do
									ids[id] = true
								end
								if rule.fields then
									fruitFields = rule.fields
								end
								break
							end
						end

						-- Honey check by explicit tag/item (avoid false match on "Honey Bee" or "Honey Mark")
						if not label and (tagL == "honey" or itemL == "honey") then
							label = "Honey Tokens"
							ids["1472135114"] = true
							ids["1952683491"] = true
						end

						-- Coconut item check (avoid false match on "Coconut Field" / "Coconut Crab")
						if not label and (itemL == "coconut" or tagL == "coconut" or (string.find(descL, "coconut", 1, true) and not string.find(descL, "coconut field", 1, true) and not string.find(descL, "coconut crab", 1, true))) then
							label = "Coconuts"
							ids["1952681863"] = true
							ids["3012679515"] = true
							fruitFields = { "Coconut Field" }
						end

						-- Runtime EggTypes lookup for known item tokens only (never mob/boss tags)
						if not label and questData.dynamicItemIcons and itemL ~= "" then
							local dynId = questData.dynamicItemIcons[itemL]
							if dynId then
								label = itemStr
								ids[dynId] = true
							end
						end

						local zone = (taskDef.Zone and availableFields[taskDef.Zone]) and taskDef.Zone or nil
						if not zone and isLeaf then
							local matchedField = findMatch(availableFields, desc, true)
							if matchedField then
								zone = matchedField
							end
						end

						-- Only accept verified Ability/Item/Fruit/Honey/Leaf or explicit field-zone token tasks
						if not isLeaf and not label and not zone then
							return nil
						end

						return {
							ids = ids,
							label = label or (isLeaf and "Leaf Tokens" or "Tokens"),
							isLeaf = isLeaf,
							zone = zone,
							fruitFields = fruitFields,
						}
					end

					local v134 = gameApi:Cache()

					for _, v135 in ipairs(v134.Quests.Active) do
						local v136 = secureCall(gameApi.Quests.Get, nil, v135.Name)

						if not (not v136 or not (not v136.Hidden and not (((not state.beesmas or not autoquest.xmas) or v136.Theme ~= "Xmas") and v136.Theme == "Xmas"))) then
							local npc = v136.NPC

							if not (not npc or (npc ~= "Black Bear" or not (not v136.Repeatable and autoquest.blackbear)) and (npc ~= "Mother Bear" or not autoquest.motherbear) and (npc ~= "Panda Bear" or not autoquest.pandabear) and (npc ~= "Science Bear" or not autoquest.sciencebear) and (npc ~= "Dapper Bear" or not autoquest.dapperbear) and (npc ~= "Onett" or not autoquest.onett) and (npc ~= "Spirit Bear" or not autoquest.spiritbear) and (npc ~= "Black Bear" or not v136.Repeatable or not autoquest.blackbear2) and (npc ~= "Brown Bear" or not autoquest.brownbear) and (npc ~= "Bucko Bee" or not autoquest.buckobee) and (npc ~= "Riley Bee" or not autoquest.rileybee) and (npc ~= "Honey Bee" or not autoquest.honeybee) and (npc ~= "Polar Bear" or not autoquest.polarbear) and (npc ~= "Stick Bug" or not autoquest.stickbug) and (not string.find(npc, "Gummy Bear") or not autoquest.gummybear) and (not string.find(npc, "Bee Bear") or not autoquest.beebear) and (not string.find(npc, "Sticker-Seeker", 1, true) or not autoquest.stickerseeker)) then
								local v137 = secureCall(gameApi.Quests.Progress, nil, v136.Name, v134)

								if not (not v137 or type(v137) ~= "table") then
									for k, v138 in pairs(v137) do
										if v138[1] < 1 then
											local v139 = v136.Tasks[k]
											local v140 = {}

											if not v139 then
												continue
											end
											if not (v139.Type ~= "Collect Pollen" or not autoquest.pollen) then
												v140.Type = "Farm"
											elseif not (v139.Type ~= "Collect Goo" or not autoquest.goo) then
												v140.Type = "Goo"
											elseif not (v139.Type ~= "Defeat Monsters" or not autoquest.ants or not (not not (state.bees >= 15) and type(v139.MonsterType) == "string" and string.find(v139.MonsterType, "Ant"))) then
												v140.Type = "Ant"
											elseif not (v139.Type ~= "Defeat Monsters" or not autoquest.mobs) then
												v140.Type = "Mob"
											elseif not (v139.Type ~= "Collect Tokens" or not autoquest.dupedtokens or v139.Tag ~= "Duped Ability") then
												v140.Type = "Duped"
											elseif not (v139.Type ~= "Collect Tokens" or not autoquest.ragetokens or v139.Tag ~= "Rage") then
												v140.Type = "Rage"
											elseif autoquest.tokens ~= false and (v139.Type == "Collect Tokens" or v139.Type == "Collect Items" or v139.Type == "Collect Leaves") then
												v140.Type = "Token"
											elseif not (v139.Type ~= "Match Pairs" or not autoquest.memorymatch) then
												v140.Type = "Match"
											elseif not (type(v139.Type) ~= "string" or not string.find(v139.Type, "Puffshrooms") or not autoquest.puffshrooms) then
												v140.Type = "Puffshrooms"
											elseif not (v139.Type ~= "Donate To Wind Shrine" or not autoquest.windshrine or state.bees ~= 35) then
												v140.Type = "Donate"
											elseif not (v139.Type ~= "Use Toy" or not autoquest.toys or type(v139.Toy) ~= "string" or not string.find(v139.Toy, "Field Booster") and not string.find(v139.Toy, "Portal")) then
												v140.Type = "Toy"
											elseif not (v139.Type ~= "Share Jelly Beans" or not autoquest.sharebeans) then
												v140.Type = "Share"
											elseif not (v139.Type ~= "Craft Ingredients" or not autoquest.craft) then
												v140.Type = "Craft"
											elseif not (v139.Type ~= "Have Total" or not autoquest.blooms or type(v139.Tag) ~= "table" or v139.Tag[1] ~= "Petals" or not (not v139.Tag[4] or availableFields[v139.Tag[4]])) then
												v140.Type = "Blooms"
											elseif not (v139.Type ~= "Use Items" or not autoquest.rj or v139.Item ~= "RoyalJelly") then
												v140.Type = "RJ"
											elseif v139.Type ~= "Use Items" or not autoquest.feedbees or v139.Item == "RoyalJelly" then
												if not (v139.Type ~= "Have Bees" or not autoquest.levelbees or not v139.Level) then
													v140.Type = "Level"
													v140.Level = v139.Level
												end
											else
												v140.Type = "Items"
											end

											if not v140.Type and state.hiveCombos then
												local hcDesc = v139.Description
												if type(hcDesc) ~= "string" then
													hcDesc = secureCall(hcDesc, v134)
												end
												local hcLow = string.lower(tostring(hcDesc or ""))
												local isHCTask = (v139.Type == "Discover Hive Combos")
													or (string.find(hcLow, "hive combo", 1, true) ~= nil)
												if isHCTask then
													local matchedId = nil
													local quotedName = string.match(tostring(hcDesc or ""), '"([^"]+)"')
													if quotedName then
														local cDef = state.hiveCombos.findByName(quotedName)
														if cDef and cDef.Name then
															matchedId = tostring(cDef.Name)
														end
													end
													if not matchedId and type(v139.Combo) == "string" then
														local cDef = state.hiveCombos.findByName(v139.Combo)
														matchedId = cDef and tostring(cDef.Name) or v139.Combo
													end
													if matchedId then
														if not table.find(questData.hiveComboReqs.specific, matchedId) then
															table.insert(questData.hiveComboReqs.specific, matchedId)
														end
													end
													local badgeGoal = 0
													if string.find(hcLow, "grandmaster", 1, true) then badgeGoal = 200
													elseif string.find(hcLow, "master", 1, true) then badgeGoal = 100
													elseif string.find(hcLow, "ace", 1, true) then badgeGoal = 50
													elseif string.find(hcLow, "hotshot", 1, true) then badgeGoal = 20
													elseif string.find(hcLow, "cadet", 1, true) then badgeGoal = 5
													end
													if badgeGoal > (questData.hiveComboReqs.targetBadge or 0) then
														questData.hiveComboReqs.targetBadge = badgeGoal
													end
													if autoquest.hivecombos and cfg.hivecombos and type(cfg.hivecombos.sacrificeslots) == "table" and next(cfg.hivecombos.sacrificeslots) ~= nil then
														table.insert(data2, {
															Type = "HiveCombo",
															ComboId = matchedId,
															BadgeGoal = badgeGoal,
															Title = v136.Name,
															Description = tostring(hcDesc or ""),
															Theme = v136.Theme,
														})
													end
												end
											end

											if not v140.Type and autoquest.stickers and stickerQuests then
												local sDesc = v139.Description
												if type(sDesc) ~= "string" then
													sDesc = secureCall(sDesc, v134)
												end
												if type(sDesc) == "string" then
													local sqPlan = stickerQuests.resolveTask(v139, sDesc, v136.Name, v134, questData.stickerSynergy)
													if sqPlan then
														table.insert(data, {
															Type = "Sticker",
															StickerPlan = sqPlan,
															Title = v136.Name,
															Description = sDesc,
															Theme = v136.Theme,
														})
													end
												end
											end

											if v140.Type then
												local description = v139.Description

												if type(description) ~= "string" then
													description = secureCall(description, v134)
												end

												if type(description) == "string" then
													v140.Theme = v136.Theme
													v140.Description = description
													v140.Title = v136.Name

													if not (v140.Type ~= "Farm" or not autoquest.ants or not (not not (state.bees >= 15) and v139.Zone == "Ant Field")) then
														v140.Type = "Ant"
														table.insert(data2, v140)
													elseif v140.Type == "Token" then
														local tInfo = resolveQuestTokenInfo(v139, description)
														if tInfo then
															if tokenPriority and tokenPriority.quest then
																for id in pairs(tInfo.ids) do
																	tokenPriority.quest[id] = true
																end
															end
															if tInfo.isLeaf then
																questData.needLeaves = true
																questData.leafFields[tInfo.zone or "__ANY__"] = true
																watchFlowers(true)
															end
															v140.IsLeaf = tInfo.isLeaf
															v140.TokenLabel = tInfo.label
															v140.FruitFields = tInfo.fruitFields
															v140.Field = tInfo.zone
															if tInfo.zone then
																v140.Type2 = "Field"
															end
															table.insert(data, v140)
														elseif autoquest.stickers and stickerQuests then
															local sqPlan = stickerQuests.resolveTask(v139, description, v136.Name, v134, questData.stickerSynergy)
															if sqPlan then
																table.insert(data, {
																	Type = "Sticker",
																	StickerPlan = sqPlan,
																	Title = v136.Name,
																	Description = description,
																	Theme = v136.Theme,
																})
															end
														end
													elseif v140.Type == "Farm" or v140.Type == "Goo" then
														if not (not v139.Zone or not availableFields[v139.Zone]) then
															v140.Type2 = "Field"
															v140.Field = v139.Zone
															table.insert(data, v140)
														elseif not v139.Color then
															if not (not autoquest.tools or not v139.Tag or not table.find(questData.tools, v139.Tag)) then
																v140.Type = "Tool"
																v140.Tool = v139.Tag
																table.insert(data2, v140)
															end
														else
															v140.Type2 = "Color"
															v140.Color = v139.Color
															table.insert(data, v140)
														end
													elseif not (v140.Type ~= "Duped" or not tracked.corruptedfield) then
														v140.Field = tracked.corruptedfield
														table.insert(data, v140)
													elseif not (v140.Type ~= "Items" or not string.find(v140.Description, "Feed")) then
														v140.Type = "Feed"
														v140.Progress = v138
														table.insert(data2, v140)
													elseif v140.Type ~= "Blooms" then
														if v140.Type == "Craft" then
															v140.Progress = v138
															v140.CraftItem = v139.Item or v139.Recipe or v139.Tag
															table.insert(data2, v140)
														elseif v140.Type == "Level" or v140.Type == "Share" or v140.Type == "RJ" or v140.Type == "Donate" then
															v140.Progress = v138
															table.insert(data2, v140)
														elseif v140.Type == "Ant" or v140.Type == "Mob" or v140.Type == "Rage" or v140.Type == "Puffshrooms" or v140.Type == "Toy" or v140.Type == "Match" then
															table.insert(data2, v140)
														end
													elseif not v139.Tag[4] then
														local match = findMatch(questData.petaltypes, v140.Description)

														if match then
															v140.Color = match
															table.insert(data, v140)
														end
													else
														v140.Field = v139.Tag[4]
														table.insert(data, v140)
													end
												end
											end
										end
									end
								end
							end
						end
					end

					if questData.stickerSynergy and questData.stickerSynergy.leafFields and next(questData.stickerSynergy.leafFields) ~= nil then
						questData.needLeaves = true
						for lf in pairs(questData.stickerSynergy.leafFields) do
							questData.leafFields[lf] = true
						end
						watchFlowers(true)
					end
					if questData.stickerSynergy and questData.stickerSynergy.needFireflies then
						watchNpcBees(true)
					end

					questData.time = os.clock()
					questData.data = data
					questData.data2 = data2
				else
					data = questData.data
					data2 = questData.data2
				end

				if not popStarAura then
					local tool_ = nil
					local quickOrder = {
						Feed = 1,
						Level = 2,
						RJ = 3,
						HiveCombo = 4,
						Craft = 5,
						Donate = 6,
						Toy = 7,
						Match = 8,
						Mob = 9,
						Ant = 10,
						Rage = 11,
						Puffshrooms = 12,
						Share = 13,
						Tool = 14,
					}

					table.sort(data2, function(a, b)
						local oa = quickOrder[a.Type] or 99
						local ob = quickOrder[b.Type] or 99
						if oa ~= ob then
							return oa < ob
						end
						return (a.Title or "") < (b.Title or "")
					end)

					for _, v134 in ipairs(data2) do
						if v134.Type == "Ant" then
							doAntChallenge()
							continue
						end

						if v134.Type == "Mob" or v134.Type == "Rage" then
							if not (v134.Type ~= "Rage" or not (not not (state.bees >= 15) and not mobCooldown(monsterSpawners.StumpSnail))) then
								questData:Status(v134.Type == "Mob" and "Auto Quest: Defeating Stump Snail" or "Auto Quest: Collecting rage tokens from Stump Snail", "(" .. v134.Title .. ")")
								killStumpSnail(true)
							end

							if state.bees >= 15 and (v134.Type == "Rage" or string.find(v134.Description, "Werewolf")) and not mobCooldown(monsterSpawners.WerewolfCave) then
								questData:Status(v134.Type == "Mob" and "Auto Quest: Defeating Werewolf" or "Auto Quest: Collecting rage tokens from Werewolf", "(" .. v134.Title .. ")")
								if v131("WerewolfCave") then
									return
								end
							end

							if state.bees >= 15 and (v134.Type == "Rage" or string.find(v134.Description, "Mantis")) and not mobCooldown(monsterSpawners.ForestMantis1) then
								questData:Status(v134.Type == "Mob" and "Auto Quest: Defeating Mantis" or "Auto Quest: Collecting rage tokens from Mantis", "(" .. v134.Title .. ")")
								if v131("ForestMantis1", "ForestMantis2") then
									return
								end
							end

							if state.bees >= 15 and (v134.Type == "Rage" or string.find(v134.Description, "Scorpion")) and not mobCooldown(monsterSpawners.RoseBush) then
								questData:Status(v134.Type == "Mob" and "Auto Quest: Defeating Scorpion" or "Auto Quest: Collecting rage tokens from Scorpion", "(" .. v134.Title .. ")")
								if v131("RoseBush", "RoseBush2") then
									return
								end
							end

							if (v134.Type == "Rage" or string.find(v134.Description, "Ladybug")) and (not mobCooldown(monsterSpawners.MushroomBush) or not mobCooldown(monsterSpawners["Ladybug Bush"])) then
								questData:Status(v134.Type == "Mob" and "Auto Quest: Defeating Ladybug" or "Auto Quest: Collecting rage tokens from Ladybug", "(" .. v134.Title .. ")")
								local MushroomBush = v131("MushroomBush")
								local ladybugBush = v131("Ladybug Bush", "Rhino Bush")
								if not (not MushroomBush and not ladybugBush) then
									return
								end
							end

							if (v134.Type == "Rage" or string.find(v134.Description, "Rhino Beetle")) and (not mobCooldown(monsterSpawners["Rhino Bush"]) or not mobCooldown(monsterSpawners["Rhino Cave 1"]) or state.bees >= 5 and not mobCooldown(monsterSpawners["Rhino Cave 2"]) or state.bees >= 10 and not mobCooldown(monsterSpawners.PineappleBeetle)) then
								questData:Status(v134.Type == "Mob" and "Auto Quest: Defeating Rhino Beetle" or "Auto Quest: Collecting rage tokens from Rhino Beetle", "(" .. v134.Title .. ")")
								local rhinoBush = v131("Rhino Bush", "Ladybug Bush")
								local rhinoCave1 = v131("Rhino Cave 1")
								local rhinoCave2 = state.bees >= 5 and v131("Rhino Cave 2", "Rhino Cave 3")
								local PineappleBeetle = state.bees >= 10 and v131("PineappleBeetle", "PineappleMantis1")
								if not (not rhinoBush and not rhinoCave1 and not rhinoCave2 and not PineappleBeetle) then
									return
								end
							end

							if state.bees >= 10 and (v134.Type == "Rage" or string.find(v134.Description, "Mantis")) and not mobCooldown(monsterSpawners.PineappleMantis1) then
								questData:Status(v134.Type == "Mob" and "Auto Quest: Defeating Mantis" or "Auto Quest: Collecting rage tokens from Mantis", "(" .. v134.Title .. ")")
								if v131("PineappleMantis1", "PineappleBeetle") then
									return
								end
							end

							if state.bees >= 5 and (v134.Type == "Rage" or string.find(v134.Description, "Spider")) and not mobCooldown(monsterSpawners["Spider Cave"]) then
								questData:Status(v134.Type == "Mob" and "Auto Quest: Defeating Spider" or "Auto Quest: Collecting rage tokens from Spider", "(" .. v134.Title .. ")")
								if v131("Spider Cave") then
									return
								end
							end

							if not (not not (state.bees >= 5) and (v134.Type == "Rage" or string.find(v134.Description, "Ladybug")) and not mobCooldown(monsterSpawners["Ladybug Bush 2"])) then
								continue
							end
							questData:Status(v134.Type == "Mob" and "Auto Quest: Defeating Ladybug" or "Auto Quest: Collecting rage tokens from Ladybug", "(" .. v134.Title .. ")")
							if not v131("Ladybug Bush 2", "Ladybug Bush 3") then
								continue
							end
							return
						end

						if v134.Type == "Feed" then
							local ok15 = not questData.feedtime

							if not ok15 then
								local feedtime = questData.feedtime
								ok15 = not not (os.clock() - feedtime > 3)
							end

							if ok15 then
								local match = findMatch(questData.feeditems, v134.Description)
								local v136, v137

								if not v134.Progress then
									v136, v137 = string.match(string.gsub(v134.Description, ",", ""), "(%d+%a?)/(%d+%a?)")
								else
									v136 = v134.Progress[2]
									v137 = v134.Progress[3]
								end

								questData.feedtime = os.clock()
								if not match or not v136 or not v137 then
									continue
								end
								local v138 = tonumber(v136)
								local v139 = tonumber(v137)
								local v140 = v139 - v138

								if match ~= "Strawberries" then
									if match == "Blueberries" then
										match = "Blueberry"
									end
								else
									match = "Strawberry"
								end

								if not inventory:Has({ [match] = v140 }) then
									continue
								end
								local Honeycomb = gameApi:Cache("Honeycomb")
								local v141 = nil

								for k in pairs(Honeycomb) do
									for k2 in pairs(Honeycomb[k]) do
										local v142 = Honeycomb[k][k2]

										if not v141 or v142.Bond < v141.Bond then
											v141 = { Col = k, Row = k2, Bond = v142.Bond }
										end
									end
								end

								if not v141 then
									continue
								end

								if not v134.Progress then
									questData:Status("Debug:", v138 .. " / " .. v139, desc)
								end

								questData:Status("Auto Quest: Feeding x" .. v140, match, "to bee at", v141.Col, v141.Row)

								if distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9 then
									goTo(localPlayer.SpawnPos.Value.Position, "Hive")
									task.wait(0.5)
								end

								local v142 = string.gsub(match, " ", "")
								local ConstructHiveCellFromEgg, v143, v144, v145, v146 = gameApi:Event("ConstructHiveCellFromEgg", tonumber(string.sub(v141.Col, 2)), tonumber(string.sub(v141.Row, 2)), v142, v140, false)

								if not v143 then
									logger.warn("Failed to feed bee")
									task.wait(1)
								else
									gameApi:CacheSet({ "Eggs", v142 }, ConstructHiveCellFromEgg)
									gameApi:CacheSet("Honeycomb", v144)
									gameApi:CacheSet("DiscoveredBees", v145)
									gameApi:CacheSet({ "Totals", "EggUses" }, v146)
									task.wait(0.25)
									error("return", 0)
								end

								continue
							end
						end

						if v134.Type == "Level" then
							local ok16 = not questData.feedtime

							if not ok16 then
								local feedtime = questData.feedtime
								ok16 = not not (os.clock() - feedtime > 3)
							end

							if ok16 then
								local v135, v136

								if not v134.Progress then
									v135, v136 = string.match(string.gsub(v134.Description, ",", ""), "(%d+%a?)/(%d+%a?)")
								else
									v135 = v134.Progress[2]
									v136 = v134.Progress[3]
								end

								questData.feedtime = os.clock()
								local level = v134.Level or string.match(v134.Description, "Level (%d+)")
								if not v135 or not v136 or not level then
									continue
								end
								local v137 = tonumber(v135)
								local v138 = tonumber(v136)
								local v139 = tonumber(level)
								local Honeycomb = gameApi:Cache("Honeycomb")
								local v140 = nil

								while not v140 and v139 > 0 do
									for k in pairs(Honeycomb) do
										for k2 in pairs(Honeycomb[k]) do
											local v141 = Honeycomb[k][k2]
											local nextBond = questData.bond[v141.Lvl]
											if nextBond then
												local v142 = nextBond - v141.Bond

												if not (v141.Lvl + 1 ~= v139 or not (not v140 or v142 < v140.Needed)) then
													v140 = { Col = k, Row = k2, Needed = math.max(1, v142) }
												end
											end
										end
									end

									if not v140 then
										v139 -= 1
									end
								end

								if not v140 then
									continue
								end

								local treatsNeeded = math.ceil(v140.Needed / 10)
								if not inventory:Has({ Treat = treatsNeeded }) then
									if autoquest.treats then
										local invNow = inventory:Fetch() or {}
										local ownedTreats = tonumber(invNow.Treat) or 0
										local missingTreats = math.max(0, treatsNeeded - ownedTreats)
										local treatCost = missingTreats * 10000
										if missingTreats > 0 and localPlayer.CoreStats.Honey.Value >= treatCost then
											questData:Status("Auto Quest: Buying x" .. missingTreats, "Treats at Treat Shop")
											local okShop = pcall(goTo, locations.TreatShop, "Treat Shop")
											if okShop and distanceTo(locations.TreatShop, true) <= 15 then
												local leftToBuy = missingTreats
												while leftToBuy > 0 do
													local batch = math.min(leftToBuy, 1000000)
													local buyOk = gameApi:Event("ItemPackageEvent", "Purchase", { Type = "Treat", Category = "Eggs", Amount = batch })
													if not buyOk then
														break
													end
													leftToBuy -= batch
													task.wait(0.15)
												end
												gameApi:CacheUpdate()
												task.wait(0.25)
											end
										end
									end
									if not inventory:Has({ Treat = treatsNeeded }) then
										continue
									end
								end

								if not v134.Progress or not v134.Level then
									questData:Status("Debug:", "lvl", v139, v137 .. " / " .. v138, v134.Description)
								end

								local col = v140.Col
								local row = v140.Row
								questData:Status("Auto Quest: Feeding x" .. treatsNeeded, "Treats to bee at", col, row)

								if distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9 then
									goTo(localPlayer.SpawnPos.Value.Position, "Hive")
									task.wait(0.5)
								end

								local ConstructHiveCellFromEgg, v141, v142, v143, v144 = gameApi:Event("ConstructHiveCellFromEgg", tonumber(string.sub(v140.Col, 2)), tonumber(string.sub(v140.Row, 2)), "Treat", treatsNeeded, false)

								if not v141 then
									logger.warn("Failed to feed bee")
									task.wait(1)
								else
									gameApi:CacheSet({ "Eggs", "Treat" }, ConstructHiveCellFromEgg)
									gameApi:CacheSet("Honeycomb", v142)
									gameApi:CacheSet("DiscoveredBees", v143)
									gameApi:CacheSet({ "Totals", "EggUses" }, v144)
									task.wait(0.25)
									error("return", 0)
								end

								continue
							end
						end

						if v134.Type == "RJ" then
							local ok17 = not questData.feedtime

							if not ok17 then
								local feedtime = questData.feedtime
								ok17 = not not (os.clock() - feedtime > 3)
							end

							if ok17 then
								local v135, v136

								if not v134.Progress then
									v135, v136 = string.match(string.gsub(v134.Description, ",", ""), "(%d+%a?)/(%d+%a?)")
								else
									v135 = v134.Progress[2]
									v136 = v134.Progress[3]
								end

								questData.feedtime = os.clock()
								if not v135 or not v136 then
									continue
								end
								local v137 = tonumber(v135)
								local v138 = tonumber(v136)
								local Honeycomb = gameApi:Cache("Honeycomb")
								local v139 = nil

								for k in pairs(Honeycomb) do
									for k2 in pairs(Honeycomb[k]) do
										local v140 = Honeycomb[k][k2]
										local v141 = false
										local type_ = v140.Type

										for _, trait in ipairs(v140.Traits) do
											if trait == "Gifted" then
												v141 = true
												break
											end
										end

										if not v141 and (not autoquest.rjbl or not autoquest.rjbl[type_]) and (type_ == "Basic" or type_ == "Bomber" or type_ == "Brave" or type_ == "Bumble" or type_ == "Cool" or type_ == "Hasty" or type_ == "Looker" or type_ == "Rad" or type_ == "Rascal" or type_ == "Stubborn") then
											v139 = { Col = k, Row = k2 }
											break
										end
									end

									if not v139 then
										continue
									end
									break
								end

								if not v139 or not inventory:Has({ ["Royal Jelly"] = 1 }) then
									continue
								end

								if not v134.Progress then
									questData:Status("Debug:", v137 .. " / " .. v138, desc)
								end

								questData:Status("Auto Quest: Using Royal Jelly on bee at", v139.Col, v139.Row)
								gameApi:Event("PlayerSettingsEvent", "RollToLegendary", false)
								gameApi:Event("PlayerSettingsEvent", "RollToMythic", false)
								gameApi:Event("PlayerSettingsEvent", "RollToMutation", false)
								gameApi:Event("PlayerSettingsEvent", "RollToGifted", false)

								if distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9 then
									goTo(localPlayer.SpawnPos.Value.Position, "Hive")
									task.wait(0.5)
								end

								local ConstructHiveCellFromEgg, v140, v141, v142, v143 = gameApi:Event("ConstructHiveCellFromEgg", tonumber(string.sub(v139.Col, 2)), tonumber(string.sub(v139.Row, 2)), "RoyalJelly", 1, false)

								if not v140 then
									logger.warn("Failed to use royal jelly")
									task.wait(1)
								else
									gameApi:CacheSet({ "Eggs", "RoyalJelly" }, ConstructHiveCellFromEgg)
									gameApi:CacheSet("Honeycomb", v141)
									gameApi:CacheSet("DiscoveredBees", v142)
									gameApi:CacheSet({ "Totals", "EggUses" }, v143)
									task.wait(0.25)
									error("return", 0)
								end

								continue
							end
						end

						if v134.Type == "HiveCombo" then
							if autoquest.hivecombos and state.hiveCombos and cfg.hivecombos and type(cfg.hivecombos.sacrificeslots) == "table" and next(cfg.hivecombos.sacrificeslots) ~= nil then
								local pIds = v134.ComboId and { v134.ComboId } or (questData.hiveComboReqs and questData.hiveComboReqs.specific)
								local bGoal = (v134.BadgeGoal and v134.BadgeGoal > 0) and v134.BadgeGoal or state.hiveCombos.getTargetCount()
								local plans = state.hiveCombos.buildPlans(pIds)
								if #plans > 0 and (not v134.ComboId or plans[1].id == v134.ComboId) then
									questData:Status("Auto Quest: Discovering Hive Combo", plans[1].name, "(" .. v134.Title .. ")")
									if state.hiveCombos.runAutoDiscover(pIds, bGoal, true) then
										error("return", 0)
									end
								end
							end
							continue
						end

						if v134.Type == "Donate" then
							if not getTimer("Wind Shrine") then
								local v135 = gameApi:Cache({ "SystemTimes", "WindShrine" })

								if not (not v135 or not (workspace:GetServerTimeNow() - v135 < 3600)) then
									setTimer("Wind Shrine", os.time() + (3600 - (workspace:GetServerTimeNow() - v135)))
								end
							end

							if getTimer("Wind Shrine") then
								local now = os.time()
								if not (getTimer("Wind Shrine") < now) then
									continue
								end
							end

							local forcedItem = findMatch(questData.shrineitems, v134.Description)
							local currentText, targetText

							if not v134.Progress then
								currentText, targetText = string.match(string.gsub(v134.Description, ",", ""), "(%d+%a?)/(%d+%a?)")
							else
								currentText = v134.Progress[2]
								targetText = v134.Progress[3]
							end

							if not (not forcedItem or not currentText or not targetText) then
								local v138 = tonumber(currentText)
								local forcedAmount = tonumber(targetText) - v138

								if forcedItem == "Strawberries" then
									forcedItem = "Strawberry"
								elseif forcedItem == "Blueberries" then
									forcedItem = "Blueberry"
								elseif forcedItem ~= "Pineapples" then
									if forcedItem == "Royal Jellies" then
										forcedItem = "Royal Jelly"
									end
								else
									forcedItem = "Pineapple"
								end

								if inventory:Has({ [forcedItem] = forcedAmount }) then
									windShrine(forcedItem, forcedAmount)
								end
							end
						elseif v134.Type == "Craft" then
							if state.bees >= 15 and (not getTimer("Blender") or getTimer("Blender") < os.time()) and state.isGateUnlocked and state.isGateUnlocked("Badge Build Gate") then
								local craftRecipe = nil
								if type(v134.CraftItem) == "string" then
									local compact = string.gsub(v134.CraftItem, "%s+", "")
									if locations.blender[compact] then
										craftRecipe = compact
									end
								end
								if not craftRecipe and type(v134.Description) == "string" then
									local dl = string.lower(v134.Description)
									local recipePatterns = {
										{ "RedExtract", "red extract" },
										{ "BlueExtract", "blue extract" },
										{ "TropicalDrink", "tropical drink" },
										{ "SuperSmoothie", "super smoothie" },
										{ "PurplePotion", "purple potion" },
										{ "MoonCharm", "moon charm" },
										{ "StarJelly", "star jelly" },
										{ "SoftWax", "soft wax" },
										{ "HardWax", "hard wax" },
										{ "SwirledWax", "swirled wax" },
										{ "CausticWax", "caustic wax" },
										{ "FieldDice", "field dice" },
										{ "SmoothDice", "smooth dice" },
										{ "LoadedDice", "loaded dice" },
										{ "Gumdrops", "gumdrop" },
										{ "Enzymes", "enzyme" },
										{ "Glitter", "glitter" },
										{ "Turpentine", "turpentine" },
										{ "Glue", "glue" },
										{ "Oil", "oil" },
									}
									for _, pair in ipairs(recipePatterns) do
										if string.find(dl, pair[2], 1, true) then
											craftRecipe = pair[1]
											break
										end
									end
								end
								craftRecipe = craftRecipe or "Gumdrops"
								local progNow = (v134.Progress and tonumber(v134.Progress[2])) or 0
								local progGoal = (v134.Progress and tonumber(v134.Progress[3])) or 1
								local craftAmt = math.max(1, math.ceil(progGoal - progNow))
								useBlender(craftRecipe, craftAmt, cfg.toys.progblendertickets == true, "Auto Quest:")
							end
						elseif v134.Type == "Share" then
							if inventory:Has({ ["Jelly Beans"] = 1 }) then
								local v137, v138
								if not v134.Progress then
									v137, v138 = string.match(string.gsub(v134.Description, ",", ""), "(%d+%a?)/(%d+%a?)")
								else
									v137 = v134.Progress[2]
									v138 = v134.Progress[3]
								end

								if v137 and v138 then
									local v140 = tonumber(v138) - tonumber(v137)
									if not questData.players then
										questData.players = {}
									end

									for _, otherPlayer in game.Players:GetPlayers() do
										if otherPlayer ~= localPlayer then
											if questData.players[otherPlayer.Name] and not (os.clock() - questData.players[otherPlayer.Name].time > 3) then
												continue
											end
											local otherChar = workspace:FindFirstChild(otherPlayer.Name)
											local otherRoot = otherChar and otherChar:FindFirstChild("HumanoidRootPart")
											if otherRoot then
												questData.players[otherPlayer.Name] = { time = os.clock(), pos = otherRoot.Position }
											end
										end
									end

									for k, player in pairs(questData.players) do
										local otherChar = workspace:FindFirstChild(k)
										local otherRoot = otherChar and otherChar:FindFirstChild("HumanoidRootPart")
										if otherRoot and (otherRoot.Position - player.pos).magnitude > 5 then
											local targetField = getFieldAt(otherRoot.Position)
											if targetField and availableFields[targetField.Name] then
												questData:Status("Auto Quest: Sharing jelly beans with", k, "in", targetField.Name)
												local now, stopShare, threwBean = os.clock(), nil, nil

												while not stopShare and v140 > 0 and os.clock() - now < 300 do
													if not RunService.Heartbeat:Wait() then
														break
													end
													setField(targetField.Name)
													goToField()
													local beanReady = not cache.Materials["Jelly Beans"] or (os.time() - cache.Materials["Jelly Beans"] > 30)

													if beanReady then
														local fPos = targetField.Position
														local fHalf = targetField.Size / 2
														walkTo(Vector3.new(fPos.X + fHalf.X, fPos.Y, fPos.Z + fHalf.Z), true, 8)

														if cfg.face.method ~= "BodyGyro" then
															if UserInputService.MouseIcon ~= "rbxasset://textures/MouseLockedCursor.png" then
																input.prepareInput()
																input.pressKey(Enum.KeyCode.LeftShift)
															end
															local cam = workspace.CurrentCamera
															cam.CFrame = CFrame.lookAt(cam.CFrame.Position, Vector3.new(fPos.X, cam.CFrame.Position.Y - 30, fPos.Z))
															task.wait(0.2)
															if UserInputService.MouseIcon == "rbxasset://textures/MouseLockedCursor.png" then
																input.prepareInput()
																input.pressKey(Enum.KeyCode.LeftShift)
															end
														else
															state.stopface = true
															state.questgyro = true
															local rootP = getRootPart()
															local gyro = state.gyro
															if not gyro then
																gyro = Instance.new("BodyGyro")
																state.gyro = gyro
																gyro.D = 0
																gyro.P = 5000
																gyro.Parent = rootP
															end
															gyro.MaxTorque = Vector3.new(0, math.huge, 0)
															gyro.CFrame = CFrame.new(rootP.Position, fPos)
															task.wait(0.5)
															gyro:Destroy()
															state.gyro = nil
															state.stopface = nil
															state.questgyro = nil
														end

														threwBean = true
														logger.log("Jelly beans left to share:", v140)
														inventory:Use("Jelly Beans", 1)
														cache.Materials["Jelly Beans"] = os.time()
														saveConfig(true)
														task.wait(6)

														if not inventory:Has({ ["Jelly Beans"] = 1 }) then
															break
														end
														if cfg.combat.avoidmobs then
															getAggroMobs()
														end
														if cfg.face.shiftlock then
															input:handleShiftLock(true)
														end
														reportStatus(3)
														farmStep(options)
													else
														if threwBean and cache.Materials["Jelly Beans"] and os.time() - cache.Materials["Jelly Beans"] > 15 then
															local qCache = gameApi:Cache()
															for _, activeQuest in ipairs(qCache.Quests.Active) do
																local qDef = secureCall(gameApi.Quests.Get, nil, activeQuest.Name)
																if qDef and not qDef.Hidden and qDef.Name == v134.Title then
																	local qProg = secureCall(gameApi.Quests.Progress, nil, qDef.Name, qCache)
																	if type(qProg) == "table" then
																		for k2, taskProgress in pairs(qProg) do
																			if qDef.Tasks[k2] and qDef.Tasks[k2].Type == "Share Jelly Beans" and taskProgress[2] and taskProgress[3] then
																				local rem = taskProgress[3] - taskProgress[2]
																				if v140 ~= rem then
																					logger.log("Amount shared:", v140 - rem)
																					v140 = rem
																				else
																					logger.log("Amount shared: 0")
																					stopShare = true
																				end
																			end
																		end
																	end
																end
															end
															threwBean = false
														end

														if cfg.combat.avoidmobs then
															getAggroMobs()
														end
														if cfg.face.shiftlock then
															input:handleShiftLock(true)
														end
														reportStatus(3)
														farmStep(options)
													end
												end

												error("return", 0)
											end
										end
									end
								end
							end
						elseif v134.Type == "Tool" then
							tool_ = v134.Tool
							local character = localPlayer.Character
							local equippedNow = gameApi:Cache("EquippedCollector")

							if not (character and character:FindFirstChild(v134.Tool)) and equippedNow ~= v134.Tool then
								local shopName = nil

								if table.find(gameApi:Cache().Collectors, v134.Tool) then
									local shopsFolder = workspace:FindFirstChild("Shops")
									if shopsFolder then
										for _, child in ipairs(shopsFolder:GetChildren()) do
											local shopItems = child:FindFirstChild("Items")
											if shopItems then
												for _, child2 in ipairs(shopItems:GetChildren()) do
													if child2.Name == v134.Tool then
														shopName = child.Name
														break
													end
												end
											end
										end
									end

									if shopName and (shopName == "BasicShop"
										or (shopName == "ProShop" and state.bees >= 10)
										or (shopName == "Mountaintop" and state.bees >= 25)
										or (shopName == "Petal Shop" and state.bees >= 35)
										or (shopName == "BlueHQ" and state.bluehq)
										or (shopName == "RedHQ" and state.redhq)
										or (shopName == "GummyBearShop" and gummylair)
										or (shopName == "MasterRoomShop" and state.bees >= 15 and state.isGateUnlocked and state.isGateUnlocked("Master Room Gate"))) then
										local shopPos = locations[shopName == "MasterRoomShop" and "Ace" or shopName]
										if shopPos or shopName == "GummyBearShop" then
											questData:Status("Auto Quest: Equipping", v134.Tool, "(" .. tostring(v134.Title) .. ")")
											local ok = nil

											for i = 1, 4 do
												ok = ok or pcall(function()
													if shopName ~= "GummyBearShop" then
														goTo(shopPos, shopName)
													else
														handlers["Glue Dispenser"](locations.GummyBearShop)
													end
												end)
											end

											if not ok then
												task.wait(1)
												error("return", 0)
											end

											local prevCollector = gameApi:Cache("EquippedCollector")
											task.wait(0.25)
											gameApi:Event("ItemPackageEvent", "Equip", { Type = v134.Tool, Category = "Collector" })
											gameApi:CacheUpdate()

											if not autoquest.oldtool and prevCollector and prevCollector ~= v134.Tool then
												-- Never lock a low-tier quest tool (e.g. Clippers/Scissors/Scooper) as oldtool if player owns an endgame tool
												local savePrev = prevCollector
												local prevIdx = table.find(questData.tools, prevCollector)
												if prevIdx and prevIdx <= 14 then
													local ownedCols = gameApi:Cache().Collectors
													if type(ownedCols) == "table" then
														for ti = #questData.tools, 16, -1 do
															if table.find(ownedCols, questData.tools[ti]) then
																savePrev = questData.tools[ti]
																break
															end
														end
													end
												end
												autoquest.oldtool = savePrev
												saveConfig()
											end

											if shopName == "GummyBearShop" then
												task.wait(0.5)
												getHumanoid().Health = 0
												localPlayer.CharacterAdded:Wait()
												task.wait(1)
											end
										end
									end
								end
							end
						elseif v134.Type == "Puffshrooms" then
							local match = findMatch(availableFields, v134.Description, true)

							if not match then
								farmPuffshroom(true)
							else
								farmPuffshroom(match)
							end
						elseif v134.Type == "Match" then
							local value = localPlayer.CoreStats.Honey.Value
							local bees = state.bees

							if bees >= 30 and value > 5000000 and (Lighting.ClockTime >= 19 or Lighting.ClockTime <= 5) and (cfg.vars.movement == "Tween" or getHumanoid().WalkSpeed < 50) then
								toyUse:Do("Night Memory Match")
							end

							if bees >= 10 and value > 25000 then
								toyUse:Do("Memory Match")
							end

							if bees >= 15 and value > 500000 then
								toyUse:Do("Mega Memory Match")
							end

							if bees == 35 and value > 25000000 then
								toyUse:Do("Extreme Memory Match")
							end
						elseif v134.Type == "Toy" then
							if string.find(v134.Description, "Blue Field Booster") and state.bluehq then
								local v135, v136 = secureCall(gameApi.ToysText, localPlayer, workspace.Toys["Blue Field Booster"])
								if v135 and v136 ~= "Red" then
									toyUse:Do("Blue Field Booster")
								end
							elseif string.find(v134.Description, "Red Field Booster") and state.bees >= 15 and state.redhq then
								local v135, v136 = secureCall(gameApi.ToysText, localPlayer, workspace.Toys["Red Field Booster"])
								if v135 and v136 ~= "Red" then
									toyUse:Do("Red Field Booster")
								end
							elseif string.find(v134.Description, "Field Booster") and state.bees >= 25 then
								local v135, v136 = secureCall(gameApi.ToysText, localPlayer, workspace.Toys["Field Booster"])
								if v135 and v136 ~= "Red" then
									toyUse:Do("Field Booster")
								end
							elseif string.find(v134.Description, "Blue Portal") and state.bluehq then
								local v135, v136 = secureCall(gameApi.ToysText, localPlayer, workspace.Toys["Blue Portal"])
								if v135 and v136 ~= "Red" then
									toyUse:Do("Blue Portal")
									error("return", 0)
								end
							elseif string.find(v134.Description, "Red Portal") and state.bees >= 15 and state.redhq then
								local v135, v136 = secureCall(gameApi.ToysText, localPlayer, workspace.Toys["Red Portal"])
								if v135 and v136 ~= "Red" then
									toyUse:Do("Red Portal")
									error("return", 0)
								end
							end
						end
					end

					local activeStickerNeedsTool = nil
					if autoquest.stickers and not tool_ then
						local hasNormalData = false
						for _, dItem in ipairs(data) do
							if dItem.Type ~= "Sticker" then
								hasNormalData = true
								break
							end
						end
						if autoquest.stickerpriority == "Before Normal Tasks" or not hasNormalData then
							for _, dItem in ipairs(data) do
								if dItem.Type == "Sticker" and dItem.StickerPlan and dItem.StickerPlan.kind == "Tools" and dItem.StickerPlan.tool then
									activeStickerNeedsTool = dItem.StickerPlan.tool
									break
								end
							end
						end
					end

					local restoreTool = nil
					if not tool_ and not activeStickerNeedsTool then
						if autoquest.defaulttool and autoquest.defaulttool ~= "" and autoquest.defaulttool ~= "None" then
							if autoquest.tools or autoquest.oldtool then
								restoreTool = autoquest.defaulttool
							end
						elseif autoquest.oldtool then
							restoreTool = autoquest.oldtool
							local oldIdx = table.find(questData.tools, restoreTool)
							if oldIdx and oldIdx <= 14 then
								local ownedCols = gameApi:Cache().Collectors
								if type(ownedCols) == "table" then
									for ti = #questData.tools, 16, -1 do
										if table.find(ownedCols, questData.tools[ti]) then
											restoreTool = questData.tools[ti]
											break
										end
									end
								end
							end
						end
					end

					if restoreTool then
						local equippedNow = gameApi:Cache("EquippedCollector")
						if localPlayer.Character:FindFirstChild(restoreTool) or equippedNow == restoreTool then
							if autoquest.oldtool then
								autoquest.oldtool = false
								saveConfig()
							end
						elseif not (cfg.rbc and cfg.rbc.enabled and cfg.rbc.tool and state.rbc) then
							local name = nil

							if table.find(gameApi:Cache().Collectors, restoreTool) then
								for _, child in ipairs(workspace.Shops:GetChildren()) do
									for _, child2 in ipairs(child.Items:GetChildren()) do
										if child2.Name == restoreTool then
											name = child.Name
											break
										end
									end
								end

								if not (not name or not (name == "BasicShop" or not ((name ~= "ProShop" or not (state.bees >= 10)) and (name ~= "Mountaintop" or not (state.bees >= 25)) and (name ~= "Petal Shop" or not (state.bees >= 35)) and (name ~= "BlueHQ" or not state.bluehq) and (name ~= "RedHQ" or not state.redhq) and (name ~= "GummyBearShop" or not gummylair) and (name ~= "MasterRoomShop" or not (state.bees >= 15 and state.isGateUnlocked and state.isGateUnlocked("Master Room Gate")))))) then
									local shopPos = locations[name == "MasterRoomShop" and "Ace" or name]
									if shopPos or name == "GummyBearShop" then
										local reasonTag = (autoquest.defaulttool and autoquest.defaulttool ~= "" and autoquest.defaulttool ~= "None") and "(Default Tool)" or "(Last Tool)"
										questData:Status("Auto Quest: Equipping", restoreTool, reasonTag)
										local ok = nil

										for i = 1, 4 do
											ok = ok or pcall(function()
												if name ~= "GummyBearShop" then
													goTo(shopPos, name)
												else
													handlers["Glue Dispenser"](locations.GummyBearShop)
												end
											end)
										end

										if not ok then
											task.wait(1)
											error("return", 0)
										end

										task.wait(0.25)
										gameApi:Event("ItemPackageEvent", "Equip", { Type = restoreTool, Category = "Collector" })
										gameApi:CacheUpdate()
										if autoquest.oldtool then
											autoquest.oldtool = false
											saveConfig()
										end

										if name == "GummyBearShop" then
											task.wait(0.5)
											getHumanoid().Health = 0
											localPlayer.CharacterAdded:Wait()
											task.wait(1)
										end
									end
								end
							end
						end
					end
				end

				table.sort(data, function(v134, v135)
					if questData.Current then
						if not (v134.Title ~= questData.Current.Title or v134.Description ~= questData.Current.Description) then
							return true
						end

						if not (v135.Title ~= questData.Current.Title or v135.Description ~= questData.Current.Description) then
							return false
						end
					end

					local v136 = 0
					local v137 = 0

					if v134.Type == "Sticker" then
						v136 += (autoquest.stickerpriority == "Before Normal Tasks") and 20 or -12
					elseif v134.Type == "Duped" then
						v136 += 10
					elseif v134.Type2 ~= "Field" then
						if v134.Type2 == "Color" then
							v136 += 1
						end
					else
						v136 += 2
					end

					if v135.Type == "Sticker" then
						v137 += (autoquest.stickerpriority == "Before Normal Tasks") and 20 or -12
					elseif v135.Type == "Duped" then
						v137 += 10
					elseif v135.Type2 ~= "Field" then
						if v135.Type2 == "Color" then
							v137 += 1
						end
					else
						v137 += 2
					end

					if v134.Type == "Goo" then
						v136 += 5
					end

					if v135.Type == "Goo" then
						v137 += 5
					end

					if v134.Theme == "Xmas" then
						v136 += 3
					end

					if v135.Theme == "Xmas" then
						v137 += 3
					end

					if v137 < v136 then
						return true
					end

					if v136 ~= v137 then
						return false
					end
					local v138 = string.gsub(v134.Description, ",", "")
					local v139 = string.gsub(v135.Description, ",", "")
					return (tonumber(string.match(v138, "%d+")) or string.len(v138)) < (tonumber(string.match(v139, "%d+")) or string.len(v139))
				end)

				local function applyQuestLeafFlag(fieldName)
					if questData.needLeaves and questData.leafFields and (questData.leafFields["__ANY__"] or (fieldName and questData.leafFields[fieldName])) then
						options.leavesquest = true
					end
				end

				local function isQuestFieldSafe(fn)
					return fn and availableFields[fn]
						and (fn ~= "Stump Field" or mobCooldown(monsterSpawners.StumpSnail))
						and (fn ~= "Coconut Field" or mobCooldown(monsterSpawners.CoconutCrab))
						and (fn ~= "Mountain Top Field" or not tracked.mondo)
				end

				local function equipStickerTool(toolName, statusLabel)
					local equippedNow = gameApi:Cache("EquippedCollector")
					if localPlayer.Character:FindFirstChild(toolName) or equippedNow == toolName then
						return true
					end
					if not table.find(gameApi:Cache().Collectors or {}, toolName) then
						return false
					end
					if not autoquest.oldtool then
						local curEq = equippedNow
						local curIdx = curEq and table.find(questData.tools, curEq) or nil
						if curEq and (not curIdx or curIdx > 14) then
							autoquest.oldtool = curEq
							saveConfig()
						end
					end
					local shopName, shopPos = nil, nil
					for _, child in ipairs(workspace.Shops:GetChildren()) do
						local items = child:FindFirstChild("Items")
						if items and items:FindFirstChild(toolName) then
							shopName = child.Name
							shopPos = locations[shopName == "MasterRoomShop" and "Ace" or shopName]
							if not shopPos then
								local plat = child:FindFirstChild("Platform") or child:FindFirstChild("Shop")
								if plat and plat:IsA("BasePart") then
									shopPos = plat.Position
								else
									local okPiv, piv = pcall(function() return child:GetPivot().Position end)
									if okPiv then shopPos = piv end
								end
							end
							break
						end
					end
					if not shopName or (not shopPos and shopName ~= "GummyBearShop") then
						return false
					end
					questData:Status("Auto Quest: Equipping", toolName, "(" .. tostring(statusLabel) .. ")")
					local ok = nil
					for i = 1, 4 do
						ok = ok or pcall(function()
							if shopName ~= "GummyBearShop" then
								goTo(shopPos, shopName)
							else
								handlers["Glue Dispenser"](locations.GummyBearShop)
							end
						end)
					end
					if not ok then
						return false
					end
					task.wait(0.25)
					gameApi:Event("ItemPackageEvent", "Equip", { Type = toolName, Category = "Collector" })
					gameApi:CacheUpdate()
					if shopName == "GummyBearShop" then
						task.wait(0.5)
						getHumanoid().Health = 0
						localPlayer.CharacterAdded:Wait()
						task.wait(1)
					end
					return true
				end

				for _, v134 in ipairs(data) do
					if v134.Type ~= "Sticker" and stickerQuests then
						stickerQuests.clearActiveTimer()
					end
					if v134.Type == "Sticker" and v134.StickerPlan then
						local plan = v134.StickerPlan
						if stickerQuests and stickerQuests.tickActiveTimer(plan.key, plan.sticker) then
							continue
						end
						local targetField = nil
						if plan.fields and #plan.fields > 0 then
							for _, cf in ipairs(plan.fields) do
								if cf == currentFieldName and isQuestFieldSafe(cf) then
									targetField = cf
									break
								end
							end
							if not targetField then
								for _, cf in ipairs(plan.fields) do
									if isQuestFieldSafe(cf) then
										targetField = cf
										break
									end
								end
							end
						elseif plan.field and isQuestFieldSafe(plan.field) then
							targetField = plan.field
						end
						if not targetField then
							local fallbacks = { cfg.autofarm.field1, autoquest.bestbluefield, autoquest.bestredfield, autoquest.bestwhitefield, "Sunflower Field", "Dandelion Field", "Clover Field" }
							for _, cf in ipairs(fallbacks) do
								if isQuestFieldSafe(cf) then
									targetField = cf
									break
								end
							end
						end
						if not targetField then
							continue
						end

						if plan.kind == "Leaves" then
							options.leavesquest = true
							watchFlowers(true)
							questData:Status("Auto Quest: Sticker", plan.sticker, "(Leaves @", targetField .. ")")
							questData.Current = v134
							setField(targetField)
							return
						elseif plan.kind == "Tools" and plan.tool then
							if equipStickerTool(plan.tool, "Sticker: " .. plan.sticker) then
								applyQuestLeafFlag(targetField)
								questData:Status("Auto Quest: Sticker", plan.sticker, "(" .. plan.tool .. " @", targetField .. ")")
								questData.Current = v134
								setField(targetField)
								return
							end
						elseif plan.kind == "Mobs" then
							questData:Status("Auto Quest: Sticker", plan.sticker, "(Mob:", plan.mob .. " @", targetField .. ")")
							questData.Current = v134
							setField(targetField)
							return
						elseif plan.kind == "Bees" then
							applyQuestLeafFlag(targetField)
							questData:Status("Auto Quest: Sticker", plan.sticker, "(" .. plan.bee .. " @", targetField .. ")")
							questData.Current = v134
							setField(targetField)
							return
						end
						continue
					end

					if not (v134.Type == "Farm" or v134.Type == "Goo") then
						if v134.Type == "Token" then
							local targetField = nil
							local function isFieldSafe(fn)
								return fn and availableFields[fn]
									and (fn ~= "Stump Field" or mobCooldown(monsterSpawners.StumpSnail))
									and (fn ~= "Coconut Field" or mobCooldown(monsterSpawners.CoconutCrab))
									and (fn ~= "Mountain Top Field" or not tracked.mondo)
							end
							if isFieldSafe(v134.Field) then
								targetField = v134.Field
							elseif type(v134.FruitFields) == "table" then
								for _, candF in ipairs(v134.FruitFields) do
									if isFieldSafe(candF) then
										targetField = candF
										break
									end
								end
							end
							if not targetField then
								local fallbackList = { cfg.autofarm.field1, autoquest.bestbluefield, autoquest.bestredfield, autoquest.bestwhitefield, "Sunflower Field", "Dandelion Field", "Clover Field" }
								for _, candF in ipairs(fallbackList) do
									if isFieldSafe(candF) then
										targetField = candF
										break
									end
								end
							end
							if not targetField then
								continue
							end
							if v134.IsLeaf then
								options.leavesquest = true
							else
								applyQuestLeafFlag(targetField)
							end
							questData:Status("Auto Quest: Collecting", v134.TokenLabel or "tokens", "in", targetField, "(" .. v134.Title .. ")")
							questData.Current = v134
							setField(targetField)
							return
						end

						if v134.Type ~= "Duped" or not ((v134.Field ~= "Mountain Top Field" or not tracked.mondo) and (v134.Field ~= "Coconut Field" or mobCooldown(monsterSpawners.CoconutCrab))) then
							if v134.Type ~= "Blooms" then
								continue
							end

							if v134.Field then
								questData:Status("Auto Quest: Collecting petals in", v134.Field, "(" .. v134.Title .. ")")
								options.petals = true
								applyQuestLeafFlag(v134.Field)
								questData.Current = v134
								setField(v134.Field)
								return
							end

							if not v134.Color then
								continue
							end
							local fieldName = nil
							local ipairs_ = ipairs
							local v136 = questData.petalfields[string.gsub(v134.Color, " Bloom", "")] or {}

							for _, v137 in ipairs_(v136) do
								if not (not availableFields[v137] or not ((v137 ~= "Stump Field" or mobCooldown(monsterSpawners.StumpSnail)) and (v137 ~= "Coconut Field" or mobCooldown(monsterSpawners.CoconutCrab)) and (v137 ~= "Mountain Top Field" or not tracked.mondo))) then
									fieldName = v137
									break
								end
							end

							if not fieldName then
								continue
							end
							local v137 = "(" .. v134.Title .. ")"
							questData:Status("Auto Quest: Collecting", string.lower(v134.Color) .. " petals in", fieldName, v137)
							options.petals = true
							applyQuestLeafFlag(fieldName)
							questData.Current = v134
							setField(fieldName)
							return
						end

						questData:Status("Auto Quest: Collecting duped tokens in " .. v134.Field .. " (" .. v134.Title .. ")")
						options.dupedtokensquest = true
						applyQuestLeafFlag(v134.Field)
						setField(v134.Field)
						return
					end

					if not (not v134.Field or not ((v134.Field ~= "Mountain Top Field" or not tracked.mondo) and (v134.Field ~= "Coconut Field" or mobCooldown(monsterSpawners.CoconutCrab)))) then
						questData:Status("Auto Quest: Collecting", v134.Type == "Goo" and "goo" or "pollen", "in", v134.Field, "(" .. v134.Title .. ")")

						if not (v134.Type ~= "Goo" or autoquest.goomethod ~= "Gumdrops") then
							options.gooquest = true
						end

						applyQuestLeafFlag(v134.Field)
						questData.Current = v134
						setField(v134.Field)
						return
					end

					if v134.Color == "Blue" then
						if not (autoquest.bestbluefield ~= "Stump Field" or mobCooldown(monsterSpawners.StumpSnail)) then
							if not availableFields["Pine Tree Forest"] then
								controls.bestbluefield.Set("Bamboo Field")
							else
								controls.bestbluefield.Set("Pine Tree Forest")
							end
						end

						questData:Status("Auto Quest: Collecting", v134.Type == "Goo" and "goo" or string.lower(v134.Color) .. " pollen", "in", autoquest.bestbluefield, "(" .. v134.Title .. ")")

						if not (v134.Type ~= "Goo" or autoquest.goomethod ~= "Gumdrops") then
							options.gooquest = true
						end

						applyQuestLeafFlag(autoquest.bestbluefield)
						questData.Current = v134
						setField(autoquest.bestbluefield)
						return
					end

					if v134.Color == "Red" then
						questData:Status("Auto Quest: Collecting", v134.Type == "Goo" and "goo" or string.lower(v134.Color) .. " pollen", "in", autoquest.bestredfield, "(" .. v134.Title .. ")")

						if not (v134.Type ~= "Goo" or autoquest.goomethod ~= "Gumdrops") then
							options.gooquest = true
						end

						applyQuestLeafFlag(autoquest.bestredfield)
						questData.Current = v134
						setField(autoquest.bestredfield)
						return
					end

					if v134.Color ~= "White" then
						if not v134.Field and not (v134.Type ~= "Goo" or autoquest.goomethod ~= "Gumdrops") then
							options.gooquest = true
						end

						continue
					end

					if not (autoquest.bestwhitefield ~= "Coconut Field" or mobCooldown(monsterSpawners.CoconutCrab)) then
						autoquest.bestwhitefield = "Spider Field"
					end

					questData:Status("Auto Quest: Collecting", v134.Type == "Goo" and "goo" or string.lower(v134.Color) .. " pollen", "in", autoquest.bestwhitefield, "(" .. v134.Title .. ")")

					if not (v134.Type ~= "Goo" or autoquest.goomethod ~= "Gumdrops") then
						options.gooquest = true
					end

					applyQuestLeafFlag(autoquest.bestwhitefield)
					questData.Current = v134
					setField(autoquest.bestwhitefield)
					return
				end
			end
			if state and state.activeQuestAt and (os.clock() - state.activeQuestAt) > 20 then
				state.activeQuestText = nil
			end
		end
