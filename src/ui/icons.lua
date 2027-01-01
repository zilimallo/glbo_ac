	-- ============================================================================
	-- Unified BSS UI Icon Resolver (100% in-game rbxassetid://, lazy-cached)
	--  * Reads live icons from ReplicatedStorage (EggTypes, BeeModels, StickerTypes,
	--    Buffs, PassiveTile, Accessories/Collectors/Beequips) + verified static tables.
	--  * Zero external disk/network downloads; shares Roblox client texture cache.
	-- ============================================================================
	do (function()
		local uiIcons = {}
		local loadedRuntime = false
		local eggMap = {}
		local stickerMap = {}
		local beeFaceMap = {}
		local buffMap = {}
		local equipMap = {}
		local beequipMap = {}
		local npcMap = {}
		local maskMap = {}
		local amuletMap = {}

		local function normalizeKey(str)
			if type(str) ~= "string" then
				return ""
			end
			return string.lower((string.gsub(str, "[^%w]", "")))
		end

		local function toAssetUrl(raw)
			if raw == nil then
				return nil
			end
			local t = typeof(raw)
			if t == "Instance" then
				if raw:IsA("Decal") or raw:IsA("Texture") then
					raw = raw.Texture
				elseif raw:IsA("ImageLabel") or raw:IsA("ImageButton") then
					raw = raw.Image
				else
					return nil
				end
			elseif t == "number" then
				return "rbxassetid://" .. tostring(math.floor(raw))
			end
			if type(raw) ~= "string" or raw == "" then
				return nil
			end
			if string.match(raw, "^%d+$") then
				return "rbxassetid://" .. raw
			end
			if string.sub(raw, 1, 13) == "rbxassetid://" or string.sub(raw, 1, 11) == "rbxasset://" or string.sub(raw, 1, 7) == "http://" or string.sub(raw, 1, 8) == "https://" then
				return raw
			end
			local digits = string.match(raw, "%d+")
			if digits then
				return "rbxassetid://" .. digits
			end
			return nil
		end

		-- Static normalized maps from verified script tables
		local FIELD_MAP = {}
		for k, v in pairs(fieldImages) do
			FIELD_MAP[normalizeKey(k)] = v
		end

		local PLANTER_MAP = {}
		for k, v in pairs(planterImages) do
			PLANTER_MAP[normalizeKey(k)] = v
		end

		local NECTAR_MAP = {
			comforting = "rbxassetid://8137322789",
			motivating = "rbxassetid://8137317537",
			satisfying = "rbxassetid://8137320184",
			refreshing = "rbxassetid://8137318809",
			invigorating = "rbxassetid://8137321630",
		}

		local PASSIVE_MAP = {
			popstar = "rbxassetid://5101328809",
			scorchingstar = "rbxassetid://5101329167",
			gummystar = "rbxassetid://5101329457",
			guidingstar = "rbxassetid://5101691186",
		}

		local TOKEN_MAP = {
			blueboost = "rbxassetid://1442863423",
			redboost = "rbxassetid://1442859163",
			haste = "rbxassetid://65867881",
			focus = "rbxassetid://1629649299",
			babylove = "rbxassetid://1472256444",
			melody = "rbxassetid://253828517",
			inflateballoon = "rbxassetid://8083436978",
			surpriseparty = "rbxassetid://8083943936",
			fuzzbombs = "rbxassetid://4889322534",
			pollenhaze = "rbxassetid://4889470194",
			targetpractice = "rbxassetid://8173559749",
			precision = "rbxassetid://8173559749",
			inferno = "rbxassetid://4519549299",
			flamefuel = "rbxassetid://4528208186",
			summonfrog = "rbxassetid://4528414666",
			triangulate = "rbxassetid://4519523935",
			pollenmark = "rbxassetid://2499540966",
			honeymark = "rbxassetid://2499514197",
			festivemark = "rbxassetid://6077288982",
			marksurge = "rbxassetid://4528379338",
			festivegift = "rbxassetid://1874564120",
			tornado = "rbxassetid://3582519526",
			tokenlink = "rbxassetid://1629547638",
			inspire = "rbxassetid://2000457501",
			bearmorph = "rbxassetid://1472425802",
			itemlobs = "rbxassetid://1874564120",
			otherunlistedlobs = "rbxassetid://1629547638",
			sticker = "rbxassetid://15943639398",
			stickers = "rbxassetid://15943639398",
			wealthclock = "rbxassetid://247421299",
		}

		local ITEM_FALLBACK_MAP = {
			treat = "rbxassetid://2028574353",
			sunflowerseed = "rbxassetid://1952682401",
			strawberry = "rbxassetid://1952679735",
			pineapple = "rbxassetid://1952681305",
			blueberry = "rbxassetid://1952680613",
			coconut = "rbxassetid://3012679515",
			gumdrops = "rbxassetid://1838129169",
			fielddice = "rbxassetid://2863468407",
			jellybeans = "rbxassetid://3080740120",
			mooncharm = "rbxassetid://2306224708",
			royaljelly = "rbxassetid://1471882621",
			stinger = "rbxassetid://2314214749",
			enzymes = "rbxassetid://2584584968",
			glue = "rbxassetid://2504978518",
			oil = "rbxassetid://2545746569",
			glitter = "rbxassetid://2542899798",
			redextract = "rbxassetid://2495935291",
			blueextract = "rbxassetid://2495936060",
			tropicaldrink = "rbxassetid://3835877932",
			purplepotion = "rbxassetid://4935580111",
			supersmoothie = "rbxassetid://5144657109",
			marshmallowbee = "rbxassetid://3027672238",
			loadeddice = "rbxassetid://8055428094",
			causticwax = "rbxassetid://8277781666",
			swirledwax = "rbxassetid://8277783113",
			turpentine = "rbxassetid://8310376128",
			neonberry = "rbxassetid://4483267595",
			bitterberry = "rbxassetid://6087985073",
			cloudvial = "rbxassetid://3030569073",
			startreat = "rbxassetid://2028603146",
			starjelly = "rbxassetid://2319943273",
			magicbean = "rbxassetid://2529092020",
			snowflake = "rbxassetid://6087969886",
			gingerbreadbear = "rbxassetid://6077173317",
			honey = "rbxassetid://1952683491",
			runeshards = "rbxassetid://104576490572761",
			slotswapper = "rbxassetid://109523888477729",
			bloomshaker = "rbxassetid://102919124614648",
			nectarshowervial = "rbxassetid://131089799487446",
			chooseamythicegg = "rbxassetid://136537739343771",
			goldegg = "rbxassetid://1471849394",
			diamondegg = "rbxassetid://1471850677",
			mythicegg = "rbxassetid://4520739302",
			giftedgoldegg = "rbxassetid://1987255318",
			gifteddiamondegg = "rbxassetid://1987257040",
			giftedmythicegg = "rbxassetid://6134473023",
			staregg = "rbxassetid://2007771339",
			sticker = "rbxassetid://15943639398",
			stickers = "rbxassetid://15943639398",
		}

		local ITEM_ALIASES = {
			tickets = "ticket",
			ticketconverters = "ticket",
			honeywreath = "honey",
			fieldbooster = "fielddice",
			bluefieldbooster = "blueextract",
			redfieldbooster = "redextract",
			cog = "cogs",
		}

		local NPC_FALLBACK = {
			stickbug = { url = "rbxassetid://134696927769330" },
			stickerseeker = { url = "rbxassetid://15859974319" },
			brownbear = { url = "rbxassetid://1472425802", bg = Color3.fromRGB(130, 97, 57) },
			blackbear = { url = "rbxassetid://1472491940", bg = Color3.fromRGB(58, 66, 74) },
			pandabear = { url = "rbxassetid://1472571731", bg = Color3.fromRGB(205, 205, 205) },
			polarbear = { url = "rbxassetid://1472532912", bg = Color3.fromRGB(237, 234, 234) },
			motherbear = { url = "rbxassetid://2032949183", bg = Color3.fromRGB(218, 196, 94) },
			sciencebear = { url = "rbxassetid://1489734171", bg = Color3.fromRGB(150, 101, 27) },
			gummybear = { url = "rbxassetid://1837410537", bg = Color3.fromRGB(242, 129, 255) },
			spiritbear = { url = "rbxassetid://3986042487", bg = Color3.fromRGB(168, 168, 164) },
			dapperbear = { url = "rbxassetid://8278094445", bg = Color3.fromRGB(130, 102, 82) },
			onett = { url = "rbxasset://textures/face.png", bg = Color3.fromRGB(196, 56, 44) },
			beebear = { url = "rbxassetid://2648864670", bg = Color3.fromRGB(237, 234, 234) },
			sunbear = { url = "rbxassetid://1675894431", bg = Color3.fromRGB(196, 152, 72) },
			robobear = { url = "rbxassetid://11908843437", bg = Color3.fromRGB(69, 72, 80) },
			rileybee = { url = "rbxassetid://1463201282", bg = Color3.fromRGB(186, 42, 34) },
			buckobee = { url = "rbxassetid://1463233085", bg = Color3.fromRGB(48, 108, 214) },
			honeybee = { url = "rbxassetid://1463198396", bg = Color3.fromRGB(229, 207, 56) },
		}

		local MASK_FALLBACK = {
			bubblemask = { url = "rbxassetid://1463286833", bg = Color3.fromRGB(98, 178, 238) },
			firemask = { url = "rbxassetid://1463197016", bg = Color3.fromRGB(224, 92, 54) },
			honeymask = { url = "rbxassetid://1463198396", bg = Color3.fromRGB(236, 198, 72) },
			gummymask = { url = "rbxassetid://1837450254", bg = Color3.fromRGB(224, 134, 232) },
			demonmask = { url = "rbxassetid://1463195639", bg = Color3.fromRGB(178, 42, 46) },
			diamondmask = { url = "rbxassetid://1463196025", bg = Color3.fromRGB(112, 212, 240) },
		}

		local AMULET_FALLBACK = {
			bronzeantamulet = "rbxassetid://2036273769",
			silverantamulet = "rbxassetid://2036274617",
			goldantamulet = "rbxassetid://2036275869",
			diamondantamulet = "rbxassetid://2036276857",
			supremeantamulet = "rbxassetid://2252685255",
			kingbeetleamulet = "rbxassetid://2036277795",
			moonamulet = "rbxassetid://2324231474",
			bronzestaramulet = "rbxassetid://2036361635",
			silverstaramulet = "rbxassetid://2036362894",
			goldstaramulet = "rbxassetid://2036363764",
			diamondstaramulet = "rbxassetid://2036364719",
			supremestaramulet = "rbxassetid://5145010513",
			bronzeshellamulet = "rbxassetid://2569348518",
			silvershellamulet = "rbxassetid://2569348998",
			goldshellamulet = "rbxassetid://2569349481",
			diamondshellamulet = "rbxassetid://2569349995",
			supremeshellamulet = "rbxassetid://3985226749",
			bronzestickbugamulet = "rbxassetid://2569369918",
			silverstickbugamulet = "rbxassetid://2569370474",
			goldstickbugamulet = "rbxassetid://2569370995",
			diamondstickbugamulet = "rbxassetid://2569371609",
			bronzecogamulet = "rbxassetid://11783082821",
			silvercogamulet = "rbxassetid://11783084597",
			goldcogamulet = "rbxassetid://11783085716",
			diamondcogamulet = "rbxassetid://11783087177",
			supremecogamulet = "rbxassetid://11783088577",
		}

		-- Bee face tint & soft rarity chip background so dark faces pop cleanly on dark/light UIs
		local BEE_TEAM_COLORS = {
			None = Color3.fromRGB(27, 42, 53),
			Red = Color3.fromRGB(224, 68, 64),
			Blue = Color3.fromRGB(76, 146, 232),
		}

		local BEE_TEAMS = {
			rascal = "Red",
			bumble = "Blue",
			cool = "Blue",
			rad = "Red",
			looker = "Skip",
			bubble = "Blue",
			rage = "Red",
			frosty = "Blue",
			bucko = "Blue",
			riley = "Red",
			fire = "Red",
			diamond = "Blue",
			shy = "Red",
			demon = "Red",
			ninja = "Blue",
			carpenter = "Skip",
			cobalt = "Blue",
			crimson = "Red",
			vicious = "Blue",
			festive = "Red",
			tadpole = "Blue",
			spicy = "Red",
			buoyant = "Blue",
			precise = "Red",
		}

		local BEE_RARITY_BG = {
			basic = Color3.fromRGB(218, 210, 178),
			-- Rare
			bomber = Color3.fromRGB(214, 216, 224),
			brave = Color3.fromRGB(214, 216, 224),
			bumble = Color3.fromRGB(214, 216, 224),
			cool = Color3.fromRGB(214, 216, 224),
			hasty = Color3.fromRGB(214, 216, 224),
			looker = Color3.fromRGB(214, 216, 224),
			rad = Color3.fromRGB(214, 216, 224),
			rascal = Color3.fromRGB(214, 216, 224),
			stubborn = Color3.fromRGB(214, 216, 224),
			-- Epic
			bubble = Color3.fromRGB(238, 206, 108),
			bucko = Color3.fromRGB(238, 206, 108),
			commander = Color3.fromRGB(238, 206, 108),
			demo = Color3.fromRGB(238, 206, 108),
			exhausted = Color3.fromRGB(238, 206, 108),
			fire = Color3.fromRGB(238, 206, 108),
			frosty = Color3.fromRGB(238, 206, 108),
			honey = Color3.fromRGB(238, 206, 108),
			rage = Color3.fromRGB(238, 206, 108),
			riley = Color3.fromRGB(238, 206, 108),
			shocked = Color3.fromRGB(238, 206, 108),
			-- Legendary
			baby = Color3.fromRGB(132, 226, 232),
			carpenter = Color3.fromRGB(132, 226, 232),
			demon = Color3.fromRGB(132, 226, 232),
			diamond = Color3.fromRGB(132, 226, 232),
			lion = Color3.fromRGB(132, 226, 232),
			music = Color3.fromRGB(132, 226, 232),
			ninja = Color3.fromRGB(132, 226, 232),
			shy = Color3.fromRGB(132, 226, 232),
			-- Mythic
			buoyant = Color3.fromRGB(196, 166, 240),
			fuzzy = Color3.fromRGB(196, 166, 240),
			precise = Color3.fromRGB(196, 166, 240),
			spicy = Color3.fromRGB(196, 166, 240),
			tadpole = Color3.fromRGB(196, 166, 240),
			vector = Color3.fromRGB(196, 166, 240),
			-- Event
			bear = Color3.fromRGB(158, 222, 134),
			cobalt = Color3.fromRGB(158, 222, 134),
			crimson = Color3.fromRGB(158, 222, 134),
			digital = Color3.fromRGB(158, 222, 134),
			festive = Color3.fromRGB(158, 222, 134),
			gummy = Color3.fromRGB(158, 222, 134),
			photon = Color3.fromRGB(158, 222, 134),
			puppy = Color3.fromRGB(158, 222, 134),
			tabby = Color3.fromRGB(158, 222, 134),
			vicious = Color3.fromRGB(158, 222, 134),
			windy = Color3.fromRGB(158, 222, 134),
		}

		local function registerMapEntry(targetMap, rawKey, rawAsset)
			local url = toAssetUrl(rawAsset)
			if not url then
				return
			end
			local k = normalizeKey(rawKey)
			if k ~= "" and not targetMap[k] then
				targetMap[k] = url
			end
		end

		local function scanDecalFolder(folder, targetMap)
			if not folder then
				return
			end
			for _, child in ipairs(folder:GetChildren()) do
				if child:IsA("Decal") or child:IsA("Texture") or child:IsA("ImageLabel") or child:IsA("ImageButton") then
					local url = toAssetUrl(child)
					if url then
						local clean = string.gsub(child.Name, "[Ii]con$", "")
						clean = string.gsub(clean, "[Dd]ecal$", "")
						registerMapEntry(targetMap, child.Name, url)
						registerMapEntry(targetMap, clean, url)
					end
				end
			end
		end

		local function safeRequire(inst)
			if not inst then
				return nil
			end
			local ok, mod
			if type(secureCall) == "function" then
				ok, mod = pcall(secureCall, require, inst)
			else
				ok, mod = pcall(require, inst)
			end
			if ok then
				return mod
			end
			return nil
		end

		local function safeCallFn(fn, ...)
			if type(fn) ~= "function" then
				return nil
			end
			local ok, res
			if type(secureCall) == "function" then
				ok, res = pcall(secureCall, fn, ...)
			else
				ok, res = pcall(fn, ...)
			end
			if ok then
				return res
			end
			return nil
		end

		local function ensureLoaded(forceRetry)
			if loadedRuntime and not forceRetry then
				return
			end
			-- Wait until gameApi / ReplicatedStorage has populated EggTypes if possible, otherwise still populate whatever exists
			local hasEggFn = (type(gameApi) == "table" and type(gameApi.EggTypes) == "function")
			local eggMod = ReplicatedStorage:FindFirstChild("EggTypes")
			if not hasEggFn and not eggMod then
				return
			end
			if loadedRuntime and next(eggMap) ~= nil then
				return
			end
			loadedRuntime = true

			-- 1) EggTypes (all inventory items, eggs, drives, vials, waxes, materials, planters, Beesmas items)
			pcall(function()
				local defs = nil
				if hasEggFn then
					defs = safeCallFn(gameApi.EggTypes)
				end
				if type(defs) ~= "table" and eggMod then
					local m = safeRequire(eggMod)
					if type(m) == "table" and type(m.GetTypes) == "function" then
						defs = safeCallFn(m.GetTypes)
					end
				end
				if type(defs) == "table" then
					for k, def in pairs(defs) do
						if type(def) == "table" then
							local rawIcon = def.Icon or def.Image or def.Thumbnail or def.Decal
							local url = toAssetUrl(rawIcon)
							if url then
								registerMapEntry(eggMap, tostring(k), url)
								if type(def.Name) == "string" then
									registerMapEntry(eggMap, def.Name, url)
								end
								if type(def.DisplayName) == "string" then
									registerMapEntry(eggMap, def.DisplayName, url)
								end
								if type(def.EggName) == "string" then
									registerMapEntry(eggMap, def.EggName, url)
								end
							end
						end
					end
				end
				if eggMod then
					scanDecalFolder(eggMod, eggMap)
				end
			end)

			-- 2) StickerTypes (all 265+ stickers + matching tool/item artwork fallback)
			pcall(function()
				local stickersFolder = ReplicatedStorage:FindFirstChild("Stickers")
				local stModInst = stickersFolder and stickersFolder:FindFirstChild("StickerTypes")
				local stMod = safeRequire(stModInst)
				local defs = (type(stMod) == "table" and type(stMod.GetTypes) == "function") and safeCallFn(stMod.GetTypes) or nil
				if type(defs) == "table" then
					for k, def in pairs(defs) do
						if type(def) == "table" then
							local url = toAssetUrl(def.Image or def.Icon)
							if url then
								registerMapEntry(stickerMap, tostring(k), url)
								if type(def.Name) == "string" then
									registerMapEntry(stickerMap, def.Name, url)
								end
							end
						end
					end
				end
			end)

			-- 3) BeeModels (46 bee faces)
			pcall(function()
				local bmFolder = ReplicatedStorage:FindFirstChild("BeeModels")
				if bmFolder then
					for _, bm in ipairs(bmFolder:GetChildren()) do
						local ft = bm:FindFirstChild("FaceTexture")
						local url = toAssetUrl(ft)
						if url then
							local nk = normalizeKey(bm.Name)
							if nk ~= "" then
								beeFaceMap[nk] = url
								local stripped = string.gsub(nk, "bee$", "")
								if stripped ~= "" and not beeFaceMap[stripped] then
									beeFaceMap[stripped] = url
								end
							end
						end
					end
				end
			end)

			-- 4) Buffs & TileDisplay decals (Star Saw, Star Shower, Field Boosters, etc.)
			pcall(function()
				scanDecalFolder(ReplicatedStorage:FindFirstChild("Buffs"), buffMap)
				local guiFolder = ReplicatedStorage:FindFirstChild("Gui")
				local td = guiFolder and guiFolder:FindFirstChild("TileDisplay")
				if td then
					scanDecalFolder(td, buffMap)
					for _, sub in ipairs(td:GetChildren()) do
						scanDecalFolder(sub, buffMap)
					end
				end
				for _, key in ipairs({ "popstar", "scorchingstar", "gummystar", "guidingstar", "starsaw", "starshower" }) do
					if not PASSIVE_MAP[key] and buffMap[key] then
						PASSIVE_MAP[key] = buffMap[key]
					end
				end
			end)

			-- 5) Equipment (Accessories / Collectors) & Beequips (best-effort from RS modules/decals)
			pcall(function()
				local function scanTypeModule(inst, targetMap)
					if not inst then
						return
					end
					if inst:IsA("ModuleScript") then
						local m = safeRequire(inst)
						if type(m) == "table" then
							local defs = (type(m.GetTypes) == "function" and safeCallFn(m.GetTypes))
								or (type(m.GetAll) == "function" and safeCallFn(m.GetAll))
								or m
							if type(defs) == "table" then
								for k, def in pairs(defs) do
									if type(def) == "table" then
										local url = toAssetUrl(def.Icon or def.Image or def.Thumbnail or def.Texture or def.Decal)
										if url then
											registerMapEntry(targetMap, tostring(k), url)
											if type(def.Name) == "string" then
												registerMapEntry(targetMap, def.Name, url)
											end
											if type(def.DisplayName) == "string" then
												registerMapEntry(targetMap, def.DisplayName, url)
											end
										end
									end
								end
							end
						end
					end
					scanDecalFolder(inst, targetMap)
				end

				for _, eqName in ipairs({ "Accessories", "AccessoryTypes", "Collectors", "CollectorTypes", "Equipments" }) do
					scanTypeModule(ReplicatedStorage:FindFirstChild(eqName), equipMap)
				end

				-- Masks face decals from RS.Accessories[maskName].Face
				local accInst = ReplicatedStorage:FindFirstChild("Accessories")
				if accInst then
					for _, accChild in ipairs(accInst:GetChildren()) do
						local facePart = accChild:FindFirstChild("Face")
						if facePart then
							local fDecal = facePart:FindFirstChild("FaceTexture") or facePart:FindFirstChild("Decal") or facePart:FindFirstChildOfClass("Decal")
							local fUrl = toAssetUrl(fDecal)
							if fUrl then
								local mk = normalizeKey(accChild.Name)
								if mk ~= "" and not maskMap[mk] then
									maskMap[mk] = {
										url = fUrl,
										bg = facePart:IsA("BasePart") and facePart.Color or nil,
									}
								end
							end
						end
					end
				end

				-- Beequips live in RS.Beequips.BeequipTypes (each entry has .Icon = rbxassetid://...)
				local bqRoot = ReplicatedStorage:FindFirstChild("Beequips")
				if bqRoot then
					scanTypeModule(bqRoot:FindFirstChild("BeequipTypes"), beequipMap)
					scanTypeModule(bqRoot, beequipMap)
				end
				for _, bqName in ipairs({ "BeequipTypes", "BeequipStats" }) do
					scanTypeModule(ReplicatedStorage:FindFirstChild(bqName), beequipMap)
				end
				local bqMenus = ReplicatedStorage:FindFirstChild("Gui") and ReplicatedStorage.Gui:FindFirstChild("BeequipMenus")
				if bqMenus then
					scanDecalFolder(bqMenus, beequipMap)
					for _, sub in ipairs(bqMenus:GetChildren()) do
						scanDecalFolder(sub, beequipMap)
					end
				end

				-- Amulet icons from RS.Amulets.Icons
				local amuletsInst = ReplicatedStorage:FindFirstChild("Amulets")
				local amuletIcons = amuletsInst and amuletsInst:FindFirstChild("Icons")
				if amuletIcons then
					scanDecalFolder(amuletIcons, amuletMap)
				end

				-- NPC / Bear icons from RS.Gui.QuestMenu.NPCIcons
				local qMenu = ReplicatedStorage:FindFirstChild("Gui") and ReplicatedStorage.Gui:FindFirstChild("QuestMenu")
				local npcIcons = qMenu and qMenu:FindFirstChild("NPCIcons")
				if npcIcons then
					for _, ch in ipairs(npcIcons:GetChildren()) do
						local nk = normalizeKey(ch.Name)
						if nk ~= "" then
							if ch:IsA("Decal") then
								local u = toAssetUrl(ch)
								if u then
									npcMap[nk] = { url = u }
								end
							else
								local bestDecal = nil
								for _, d in ipairs(ch:GetDescendants()) do
									if d:IsA("Decal") then
										local dn = string.lower(d.Name)
										if dn == "face" or dn == "facetexture" or string.find(dn, "dapper", 1, true) then
											bestDecal = d
											break
										elseif not bestDecal then
											bestDecal = d
										end
									end
								end
								local u = toAssetUrl(bestDecal)
								if u then
									local bg = nil
									if nk ~= "stickerseeker" and nk ~= "stickbug" then
										local fb = NPC_FALLBACK[nk]
										if fb and fb.bg then
											bg = fb.bg
										elseif bestDecal and bestDecal.Parent and bestDecal.Parent:IsA("BasePart") then
											bg = bestDecal.Parent.Color
										end
									end
									npcMap[nk] = { url = u, bg = bg }
								end
							end
						end
					end
				end
			end)
		end

		uiIcons.warm = function()
			ensureLoaded(true)
		end

		local function lookupItem(nk)
			local u = eggMap[nk] or ITEM_FALLBACK_MAP[nk]
			if not u and ITEM_ALIASES[nk] then
				local aliasKey = ITEM_ALIASES[nk]
				u = eggMap[aliasKey] or ITEM_FALLBACK_MAP[aliasKey] or buffMap[aliasKey]
			end
			return u
		end

		local function lookupBee(nk)
			local base = string.gsub(nk, "bee$", "")
			local face = beeFaceMap[base] or beeFaceMap[nk]
			if not face then
				return nil
			end
			local team = BEE_TEAMS[base]
			local imgCol = nil
			if team ~= "Skip" then
				imgCol = BEE_TEAM_COLORS[team or "None"]
			end
			local bgCol = BEE_RARITY_BG[base] or Color3.fromRGB(214, 216, 224)
			return face, imgCol, bgCol
		end

		uiIcons.resolve = function(name, category, valueHint)
			if type(name) ~= "string" or name == "" then
				return nil
			end
			ensureLoaded()

			local nk = normalizeKey(name)
			if nk == "none" then
				return fieldImages.None, Color3.fromRGB(165, 170, 180), nil
			end

			local hintUrl = nil
			if valueHint ~= nil and type(valueHint) ~= "boolean" and valueHint ~= "__ITEM__" and valueHint ~= "__OTHER__" then
				if type(valueHint) == "string" and string.match(valueHint, "^%d+$") then
					hintUrl = "rbxassetid://" .. valueHint
				elseif type(valueHint) == "string" and (string.sub(valueHint, 1, 13) == "rbxassetid://" or string.sub(valueHint, 1, 7) == "http://" or string.sub(valueHint, 1, 8) == "https://") then
					hintUrl = valueHint
				end
			end

			if category == "Field" then
				local u = FIELD_MAP[nk] or stickerMap[nk .. "stamp"]
				return u
			elseif category == "Planter" then
				local u = PLANTER_MAP[nk] or lookupItem(nk)
				return u
			elseif category == "Nectar" then
				local u = NECTAR_MAP[nk]
				if not u then
					for nectarKey, nectarUrl in pairs(NECTAR_MAP) do
						if string.find(nk, nectarKey, 1, true) then
							u = nectarUrl
							break
						end
					end
				end
				return u
			elseif category == "Bee" then
				return lookupBee(nk)
			elseif category == "Sticker" then
				local u = stickerMap[nk] or lookupItem(nk)
				return u
			elseif category == "Drive" then
				local u = lookupItem(nk .. "drive") or lookupItem(nk)
				return u
			elseif category == "Passive" then
				local u = PASSIVE_MAP[nk] or buffMap[nk] or stickerMap[nk]
				return u
			elseif category == "Token" then
				local u = hintUrl or TOKEN_MAP[nk] or lookupItem(nk) or buffMap[nk] or stickerMap[nk]
				return u
			elseif category == "Boss" then
				if nk == "antchallenge" then
					return amuletMap.supremeantamulet or AMULET_FALLBACK.supremeantamulet
				elseif nk == "coconutcrab" then
					return lookupItem("coconut")
				elseif nk == "commandochick" then
					return stickerMap.commandochick or "rbxassetid://4866023853"
				elseif nk == "kingbeetle" then
					return amuletMap.kingbeetleamulet or AMULET_FALLBACK.kingbeetleamulet
				elseif nk == "mondochick" then
					return "rbxassetid://4866023853"
				elseif nk == "roboparty" or nk == "robobear" then
					local rb = npcMap.robobear or NPC_FALLBACK.robobear
					if rb then
						return rb.url, nil, rb.bg
					end
				elseif nk == "snowbear" then
					return lookupItem("snowflake")
				elseif nk == "stickbug" then
					local sb = npcMap.stickbug or NPC_FALLBACK.stickbug
					if sb then
						return sb.url
					end
				elseif nk == "stumpsnail" then
					return amuletMap.supremeshellamulet or AMULET_FALLBACK.supremeshellamulet
				elseif nk == "tunnelbear" then
					if stickerMap.tunnelbear then
						return stickerMap.tunnelbear
					end
					local bb = npcMap.blackbear or NPC_FALLBACK.blackbear
					if bb then
						return bb.url, nil, bb.bg
					end
				elseif nk == "viciousbee" or nk == "vicious" then
					return lookupBee("vicious")
				elseif nk == "windybee" or nk == "windy" then
					return lookupBee("windy")
				end
				return stickerMap[nk] or lookupItem(nk)
			elseif category == "Amulet" then
				local u = amuletMap[nk] or AMULET_FALLBACK[nk]
				if not u then
					u = amuletMap["supreme" .. nk] or AMULET_FALLBACK["supreme" .. nk]
						or amuletMap["diamond" .. nk] or AMULET_FALLBACK["diamond" .. nk]
				end
				return u
			elseif category == "NPC" then
				local npcKey = string.gsub(nk, "^auto", "")
				local entry = npcMap[npcKey] or NPC_FALLBACK[npcKey] or npcMap[nk] or NPC_FALLBACK[nk]
				if entry then
					return entry.url, nil, entry.bg
				end
				return stickerMap[npcKey] or stickerMap[nk]
			elseif category == "Mask" then
				local mEntry = MASK_FALLBACK[nk] or maskMap[nk]
				if mEntry then
					return mEntry.url, nil, mEntry.bg
				end
				return equipMap[nk] or lookupItem(nk) or stickerMap[nk] or buffMap[nk]
			elseif category == "Tool" or category == "Equipment" then
				if nk == "stickerseeker" then
					local ss = npcMap.stickerseeker or NPC_FALLBACK.stickerseeker
					if ss then
						return ss.url
					end
				end
				local u = equipMap[nk] or lookupItem(nk) or stickerMap[nk] or buffMap[nk]
				return u
			elseif category == "Beequip" then
				local u = beequipMap[nk] or stickerMap[nk] or lookupItem(nk)
				return u
			elseif category == "Item" then
				local u = hintUrl or lookupItem(nk) or PLANTER_MAP[nk] or buffMap[nk] or stickerMap[nk]
				return u
			end

			-- Auto mode
			local u = hintUrl
				or FIELD_MAP[nk]
				or PLANTER_MAP[nk]
				or NECTAR_MAP[nk]
				or lookupItem(nk)
				or TOKEN_MAP[nk]
				or PASSIVE_MAP[nk]
				or amuletMap[nk]
				or AMULET_FALLBACK[nk]
				or buffMap[nk]
				or equipMap[nk]
				or beequipMap[nk]
				or stickerMap[nk]
			return u
		end

		uiIcons.applyToImage = function(imgLabel, url, imgCol, bgCol)
			if not imgLabel or not url then
				return
			end
			imgLabel.Image = url
			imgLabel.ScaleType = Enum.ScaleType.Fit
			imgLabel.ImageColor3 = imgCol or Color3.new(1, 1, 1)
			if bgCol then
				imgLabel.BackgroundColor3 = bgCol
				imgLabel.BackgroundTransparency = 0
				if not imgLabel:FindFirstChildOfClass("UICorner") then
					local c = Instance.new("UICorner")
					c.CornerRadius = UDim.new(0, 4)
					c.Parent = imgLabel
				end
			else
				imgLabel.BackgroundTransparency = 1
			end
		end

		ui.Icons = uiIcons
	end)() end
