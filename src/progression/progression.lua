	remoteData = {
		default = {
			{
				Type = "Codes",
				Data = {
					"38217",
					"BeesBuzz123",
					"BopMaster",
					"Connoisseur",
					"Crawlers",
					"Nectar",
					"Roof",
					"Wax",
				},
			},
			{ Type = "Codes", Data = "777", Group = true },
			{ Type = "Codes", Data = "ClubBean", Group = true, Bees = 15 },
			{
				Type = "Present",
				Data = { "Black Bear", "Robo Bear", "Bucko Bee", "Science Bear", "Spirit Bear" },
			},
			{
				Type = "Field",
				Data = { "Dandelion Field", "Bamboo Field", "Pineapple Patch", "Pine Tree Forest" },
			},
			{ Type = "Event Bee", Data = { "Tabby", "Cobalt", "Festive" } },
			{ Type = "Bees", Data = 50 },
			{
				Type = "Purchase",
				Craft = true,
				BlenderTickets = false,
				Bees = 0,
				Data = {
					"Backpack",
					"Magnet",
					"Canister",
					"Vacuum",
					"Belt Pocket",
					"Basic Boots",
					"Compressor",
					"Super-Scooper",
					"Helmet",
					"Port-O-Hive",
					"Electro-Magnet",
					"Honey Dipper",
					"Propeller Hat",
					"Looker Guard",
					"Brave Guard",
					"Hiking Boots",
					"Belt Bag",
					"Bubble Wand",
					"Basic Sprinkler",
					"PlasticPlanter",
					"Beekeeper's Mask",
					"Beekeeper's Boots",
					"Mondo Belt Bag",
					"Blue Port-O-Hive",
					"Silver Soakers",
					"Elite Blue Guard",
					"Elite Red Guard",
					"CandyPlanter",
					"Glider",
					"Porcelain Dipper",
					"Porcelain Port-O-Hive",
					"Blue ClayPlanter",
					"Red ClayPlanter",
					"Bubble Mask",
					"Cobalt Guard",
					"Golden Gushers",
					"TackyPlanter",
					"Diamond Mask",
					"Petal Belt",
					"Crimson Guard",
					"Diamond Drenchers",
					"Coconut Canister",
					"PesticidePlanter",
					"Coconut Clogs",
					"Petal Wand",
					"The Supreme Saturator",
					"Tide Popper",
					"HydroponicPlanter",
					"PetalPlanter",
					"Heat-TreatedPlanter",
					"Gummy Boots",
					"Coconut Belt",
					"PlentyPlanter",
				},
			},
		},
		event = {
			Cobalt = true,
			Crimson = true,
			Festive = true,
			Gummy = true,
			Photon = true,
			Puppy = true,
			Tabby = true,
			Vicious = true,
		},
		items = {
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
				"Sticker-Seeker",
				"Golden Rake",
				"Spark Staff",
				"Porcelain Dipper",
				"Petal Wand",
				"Tide Popper",
				"Dark Scythe",
				"Gummyballer",
			},
			backpacks = {
				"Pouch",
				"Jar",
				"Backpack",
				"Canister",
				"Mega-Jug",
				"Compressor",
				"Elite Barrel",
				"Port-O-Hive",
				"Blue Port-O-Hive",
				"Red Port-O-Hive",
				"Porcelain Port-O-Hive",
				"Coconut Canister",
			},
			masks = {
				"Helmet",
				"Propeller Hat",
				"Beekeeper's Mask",
				"Honey Mask",
				"Fire Mask",
				"Bubble Mask",
				"Gummy Mask",
				"Demon Mask",
				"Diamond Mask",
			},
			guards = {
				"Brave Guard",
				"Hasty Guard",
				"Bomber Guard",
				"Looker Guard",
				"Blue Guard",
				"Red Guard",
				"Elite Blue Guard",
				"Elite Red Guard",
				"Bucko Guard",
				"Riley Guard",
				"Cobalt Guard",
				"Crimson Guard",
			},
			boots = { "Basic Boots", "Hiking Boots", "Beekeeper's Boots", "Coconut Clogs", "Gummy Boots" },
			belts = {
				"Belt Pocket",
				"Belt Bag",
				"Mondo Belt Bag",
				"Honeycomb Belt",
				"Petal Belt",
				"Coconut Belt",
			},
			sprinklers = {
				"Basic Sprinkler",
				"Silver Soakers",
				"Golden Gushers",
				"Diamond Drenchers",
				"The Supreme Saturator",
			},
			gliders = { "Parachute", "Glider" },
			planters = {
				"PlasticPlanter",
				"CandyPlanter",
				"TackyPlanter",
				"PesticidePlanter",
				"Blue ClayPlanter",
				"Red ClayPlanter",
				"Heat-TreatedPlanter",
				"HydroponicPlanter",
				"PetalPlanter",
				"PlentyPlanter",
			},
		},
		HatchEgg = function(progression, honeycomb, eggType)
			honeycomb = honeycomb or {}
			eggType = eggType or "Basic"

			local function occupied(x, y)
				local column = honeycomb["x" .. x]
				return column ~= nil and column["y" .. y] ~= nil
			end

			local function usable(x, y)
				local cell = state.hive.Cells:FindFirstChild("C" .. x .. "," .. y)
				return cell ~= nil and not cell.CellLocked.Value and not occupied(x, y)
			end

			local targetCell

			if next(honeycomb) == nil then
				targetCell = { 1, 1 }
			else
				-- Prefer a free, unlocked cell next to an existing bee; fall back to any free, unlocked cell.
				for y = 1, 10 do
					for x = 1, 5 do
						if usable(x, y) and (occupied(x, y - 1) or occupied(x, y + 1) or occupied(x - 1, y) or occupied(x + 1, y)) then
							targetCell = { x, y }
							break
						end
					end
					if targetCell then
						break
					end
				end

				if not targetCell then
					for y = 1, 10 do
						for x = 1, 5 do
							if usable(x, y) then
								targetCell = { x, y }
								break
							end
						end
						if targetCell then
							break
						end
					end
				end
			end

			if not targetCell then
				logger.warn("No free hive cell to hatch", eggType, "Bee")
				error("return", 0)
			end

			logger.log("Hatching", eggType, "Bee at cell", targetCell[1] .. ",", targetCell[2])

			if distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9 then
				goTo(localPlayer.SpawnPos.Value.Position, "Hive")
				task.wait(0.5)
			end

			local eggName = eggType == "Basic" and eggType or eggType .. "Bee"
			local eggsLeft, hatchOk, newHoneycomb, discoveredBees, eggUses = gameApi:Event("ConstructHiveCellFromEgg", targetCell[1], targetCell[2], eggName, 1, false)

			if not hatchOk then
				logger.warn("Failed to hatch", eggType, "Bee Egg")
				error("return", 0)
			end

			gameApi:CacheSet({ "Eggs", eggName }, eggsLeft)
			gameApi:CacheSet("Honeycomb", newHoneycomb)
			gameApi:CacheSet("DiscoveredBees", discoveredBees)
			gameApi:CacheSet({ "Totals", "EggUses" }, eggUses)
			inventory.time[eggType == "Basic" and "Basic Egg" or eggName] = nil
			secureCall(gameApi.GateManager)

			local beesBefore = state.bees
			claimHive()
			updateAvailableFields(true)

			if beesBefore < 15 and state.bees >= 15 then
				controls.bestbluefield.Set("Pine Tree Forest")
				controls.bestredfield.Set("Rose Field")
			elseif beesBefore < 5 and state.bees >= 5 then
				controls.bestbluefield.Set("Bamboo Field")
				controls.bestredfield.Set("Strawberry Field")
				controls.bestwhitefield.Set("Spider Field")
			end

			progression.time = nil
			task.wait(0.25)
			error("return", 0)
		end,
		-- One purchase at a time. Expand only the deficit, sharing stock across recipe branches.
		queue = {manual=false, jobs={}, pending={}, needs={}, page=1},
		materialFields={
			Pineapple={"Pineapple Patch"},
			SunflowerSeed={"Sunflower Field"},
			Strawberry={"Strawberry Field","Mushroom Field"},
			Blueberry={"Blue Flower Field","Bamboo Field"},
			Coconut={"Coconut Field"},
		},
		-- Only use explicit inventory metadata for materials with a field source.
		MaterialCaps=function(self)
			if self.caps then return self.caps end
			local caps={Coconut=500}
			if gameApi.EggTypes then
				local ok,types=pcall(function() return secureCall(gameApi.EggTypes) end)
				if ok and type(types)=="table" then
					for name in pairs(self.materialFields) do
						local info=types[name]
						if type(info)=="table" then
							local cap=tonumber(info.MaxStack or info.MaxInventory or info.MaxHeld or info.MaxAmount)
							if cap and cap>0 and cap%1==0 then caps[name]=cap end
						end
					end
				end
			end
			self.caps=caps
			return caps
		end,
		PrioritySupply=function(self,needs,eggs)
			local candidates={}
			for name,cap in pairs(self:MaterialCaps()) do
				local amount=math.min(needs[name] or 0,cap)
				if amount>(eggs[name] or 0) then table.insert(candidates,name) end
			end
			table.sort(candidates)
			for _,name in ipairs(candidates) do
				local field=self:MaterialField(name)
				if field then
					return {name=name,amount=math.min(needs[name],self.caps[name]),field=field,priority=true}
				end
			end
		end,
		MaterialField=function(self,name)
			if name=="MoonCharm" then
				local npcs=workspace:FindFirstChild("NPCBees")
				if not npcs then return end
				for _,fly in ipairs(npcs:GetChildren()) do
					if fly.Name=="Firefly" then
						local velocity=fly:FindFirstChild("BodyVelocity")
						if velocity and velocity.Velocity.Magnitude==0 then
							local field=getFieldAt(fly.Position)
							if field and availableFields[field.Name] then return field.Name end
						end
					end
				end
				return
			end
			local fields=self.materialFields[(name:gsub(" ",""))]
			if not fields then return end
			for _,field in ipairs(fields) do
				if field=="Coconut Field" then
					if state.bees>=35 and monsterSpawners.CoconutCrab and mobCooldown(monsterSpawners.CoconutCrab) then return field end
				elseif availableFields[field] then return field end
			end
		end,
		GatherField=function(self)
			local q=self.queue
			local g=q.gather
			local t=cfg.toys
			if not g or not t.enabled or not t.farmCraftMaterials or q.locked or state.disconnect
				or g.manual~=q.manual or (q.manual and q.jobs[1]~=g.job)
				or (not q.manual and (not t.prog or t.route~=g.route))
				or g.limit~=(tonumber(t.maxCraftBatch) or 0) or os.clock()-q.lastScan>12 then
				q.gather=nil
				return
			end
			local data=gameApi:Cache()
			if (data.BlenderState and not g.priority) or self:MaterialField(g.name)~=g.field then q.gather=nil return end
			if (data.Eggs[g.name] or 0)>=g.amount then
				q.gather=nil
				q.checkAt=nil
				self.time=nil
				q.waitReason="Recheck "..g.recipe
				if not g.priority and currentFieldName==g.field then return g.field end
				return
			end
			return g.field
		end,
		NextBatch = function(costs, eggs, recipes, getRecipe, view)
			local stock, demand, order, active = {}, {}, {}, {}
			local function requirePart(kind, amount)
				if not kind or not amount or amount <= 0 then return true end
				if view then view.needs[kind]=(view.needs[kind] or 0)+amount end
				local available = stock[kind] or eggs[kind] or 0
				stock[kind] = math.max(0, available - amount)
				local missing = amount - available
				if missing <= 0 or not recipes[kind] then return true end
				if active[kind] then return false end
				active[kind] = true
				local entry = demand[kind]
				if not entry then
					local recipe = getRecipe(kind)
					if not recipe or not recipe.Ingredients then return false end
					entry = { count = 0, inputs = recipe.Ingredients }
					demand[kind] = entry
				end
				entry.count += missing
				for _, part in ipairs(entry.inputs) do
					if not requirePart(part.Type, part.Amount * missing) then return false end
				end
				active[kind] = nil
				if not entry.queued then
					entry.queued = true
					table.insert(order, kind)
				end
				return true
			end
			for _, part in ipairs(costs) do
				if part.Category ~= "Honey" and not requirePart(part.Type, part.Amount) then return end
			end
			if view then
				for _, kind in ipairs(order) do
					table.insert(view.pending,{kind=kind,count=demand[kind].count})
				end
			end
			-- Prefer recipes that spend capped inventory, without changing the purchase target.
			local fallback, fallbackCount
			for _, kind in ipairs(order) do
				local entry = demand[kind]
				local batch = view and view.limit and view.limit>0 and math.min(entry.count,view.limit) or entry.count
				local capped=false
				if view and view.caps then
					for _,part in ipairs(entry.inputs) do
						local cap=view.caps[part.Type]
						if cap and part.Amount>0 then
							capped=true
							batch=math.min(batch,math.floor(cap/part.Amount))
						end
					end
				end
				local ready=batch>0
				for _, part in ipairs(entry.inputs) do
					local required=part.Amount*batch
					if (eggs[part.Type] or 0) < required then
						ready=false
						if view and view.shortages and (not recipes[part.Type] or part.Type=="MoonCharm") then
							table.insert(view.shortages,{name=part.Type,amount=required,recipe=kind})
						end
					end
				end
				if ready then
						if capped and view.shortages then return kind,batch end
						if not fallback then fallback,fallbackCount=kind,batch end
					end
				end
				return fallback,fallbackCount
				end,

		-- Reserve an earlier blocked item's full ingredient tree from a mutable stock table.
		ReserveCosts = function(costs, stock, recipes, getRecipe)
			local active = {}
			local function reservePart(kind, amount)
				if not kind or not amount or amount <= 0 then
					return
				end
				local avail = stock[kind] or 0
				local take = math.min(avail, amount)
				stock[kind] = avail - take
				local missing = amount - take
				if missing <= 0 or not recipes[kind] or active[kind] then
					return
				end
				active[kind] = true
				local recipe = getRecipe(kind)
				if recipe and recipe.Ingredients then
					for _, part in ipairs(recipe.Ingredients) do
						reservePart(part.Type, part.Amount * missing)
					end
				end
				active[kind] = nil
			end
			for _, part in ipairs(costs) do
				if part.Category ~= "Honey" then
					reservePart(part.Type, part.Amount)
				end
			end
		end,

		RunQueue = function(self, target, gate, reason)
			local q=self.queue
			q.lastScan=os.clock()
			q.phase="Checking inventory"
			local manual=q.manual
			local job=manual and q.jobs[1]
			local snapshot=gameApi:Cache()
			local timer=getTimer("Blender")
			local checking
			if gate and cfg.toys.enabled and not snapshot.BlenderState and timer and os.time()<timer and (job or target or q.claim) then
				-- A cancelled order can leave a persisted timer. Confirm before clearing only that timer.
				if os.clock()>=(q.verifyAfter or 0) then
					q.verifyAfter=os.clock()+10
					q.waitReason="Checking Blender"
					local ok,fresh=pcall(gameApi.CacheUpdate,gameApi)
					if not state or state.disconnect or not cfg.toys.enabled or manual~=q.manual or (manual and job~=q.jobs[1]) or (not manual and not cfg.toys.prog) then return end
					if ok and type(fresh)=="table" and type(fresh.Eggs)=="table" then
						snapshot=fresh
						if not fresh.BlenderState and not gameApi:Cache().BlenderState and getTimer("Blender")==timer then
							setTimer("Blender",nil)
							q.verifyAfter=nil
							if cfg.toys.progblender then logger.log("Blender: cleared stale timer after idle check") end
						end
					end
				end
				checking=not snapshot.BlenderState and getTimer("Blender")~=nil
			end
			local busy=snapshot.BlenderState
			local eggs=snapshot.Eggs
			local limit=tonumber(cfg.toys.maxCraftBatch) or 0
			if limit<0 or limit%1~=0 or limit>2147483647 then limit=0 end
			local gather=cfg.toys.farmCraftMaterials==true
			q.gather=nil
			local caps=self:MaterialCaps()
			local view={needs={},pending={},limit=limit,shortages=gather and {} or nil,caps=caps}
			local supplyNeeds=view.needs
			local kind,count
			if manual then
				view.pending=q.jobs
				if job then
					kind,count=job.kind,limit>0 and math.min(job.count,limit) or job.count
					local recipe=secureCall(gameApi.Blender,kind)
					if not recipe or not recipe.Ingredients then return end
					for _,part in ipairs(recipe.Ingredients) do
						local cap=caps[part.Type]
						if cap and part.Amount>0 then count=math.min(count,math.floor(cap/part.Amount)) end
					end
					if count<=0 then q.waitReason="Recipe exceeds inventory cap" return end
					for _,part in ipairs(recipe.Ingredients) do
						view.needs[part.Type]=(view.needs[part.Type] or 0)+part.Amount*count
					end
					if gather then
						-- A manual quantity means additional output. Do not consume existing finished stock.
						local inputs={}
						supplyNeeds={}
						for _,part in ipairs(recipe.Ingredients) do
							table.insert(inputs,{Type=part.Type,Amount=part.Amount*count})
						end
						local sub,qty=self.NextBatch(inputs,eggs,locations.blender,function(name)
							return secureCall(gameApi.Blender,name)
						end,{needs=supplyNeeds,pending={},shortages=view.shortages,limit=limit,caps=caps})
						for _,part in ipairs(recipe.Ingredients) do
							if caps[part.Type] then supplyNeeds[part.Type]=part.Amount*job.count end
						end
						if sub then
							kind,count=sub,qty
						else
							for _,part in ipairs(inputs) do
								if (eggs[part.Type] or 0)<part.Amount then
									kind=nil
									if not locations.blender[part.Type] or part.Type=='MoonCharm' then
										table.insert(view.shortages,{name=part.Type,amount=part.Amount,recipe=job.kind})
									end
								end
							end
						end
					else
						for name,amount in pairs(view.needs) do
							if (eggs[name] or 0)<amount then kind=nil end
						end
					end
				end
			elseif target then
				local projected=table.clone(eggs)
				if busy then projected[busy.Recipe]=(projected[busy.Recipe] or 0)+busy.Count end
				kind,count=self.NextBatch(target.costs,projected,locations.blender,function(name)
					return secureCall(gameApi.Blender,name)
				end,view)
				if target.honey and target.honey>0 then view.needs.Honey=target.honey end
			end
			local aheadTarget = nil
			if not manual and target and not busy and not kind and cfg.toys.progahead and target.fallbacks then
				local getRec = function(name)
					return secureCall(gameApi.Blender, name)
				end
				for _, fb in ipairs(target.fallbacks) do
					local fbView = { needs = {}, pending = {}, limit = limit, shortages = nil, caps = caps }
					local fbKind, fbCount = self.NextBatch(fb.costs, table.clone(fb.spareStock), locations.blender, getRec, fbView)
					if fbKind and fbCount and fbCount > 0 then
						local recInfo = getRec(fbKind)
						local safeAhead = recInfo and recInfo.Ingredients ~= nil
						if safeAhead then
							for _, part in ipairs(recInfo.Ingredients) do
								if (fb.spareStock[part.Type] or 0) < part.Amount * fbCount then
									safeAhead = false
									break
								end
							end
						end
						if safeAhead then
							kind, count = fbKind, fbCount
							aheadTarget = fb
							view.pending = fbView.pending
							view.needs = fbView.needs
							break
						end
					end
				end
			end
			if manual~=q.manual then return end
			q.pending,q.needs=view.pending,view.needs
			q.target=if manual then (job and job.kind or "Empty") elseif aheadTarget then (aheadTarget.item .. " (ahead of " .. target.item .. ")") else (target and target.item or reason or "Route complete")
			q.waitReason=nil
			if not manual and target and not busy and not kind then
				if #view.pending>0 then
					q.waitReason="Waiting for ingredients"
				else
					for name,amount in pairs(view.needs) do
						if name~="Honey" and (eggs[name] or 0)<amount then
							q.waitReason="Missing "..name
							break
						end
					end
					if not q.waitReason then
						if target.honey and target.honey>0 and localPlayer.CoreStats.Honey.Value<target.honey then
							q.waitReason="Waiting for Honey"
						elseif not target.shopReady then
							q.waitReason="Waiting for shop"
						else
							q.waitReason="Waiting for purchase"
						end
					end
				end
			end
			q.nextKind=kind
			q.batch=kind and count or nil
			q.locked=not gate
			q.phase=busy and "In Blender" or (kind and "Recipe selected" or "No ready recipe")
			if not gate or not cfg.toys.enabled then return end
			if gather and not checking and (target or job) then
				local supply=self:PrioritySupply(supplyNeeds,eggs)
				if supply then
					supply.manual,supply.job,supply.limit,supply.route=manual,job,limit,cfg.toys.route
					supply.recipe=q.target
					q.gather=supply
					q.waitReason="Priority: "..supply.field
					if not busy then
						q.nextKind,q.batch=nil,nil
						return
					end
				end
			end
			if busy then
				if not manual or job or q.claim then
					useBlender(nil,nil,nil,nil,true)
				end
				return
			end
			q.claim=nil
			if checking then
				q.waitReason="Recheck Blender in "..math.max(0,math.ceil((q.verifyAfter or 0)-os.clock())).."s"
				return
			end
			if not kind then
				if job then q.waitReason="Waiting for ingredients" end
				if gather and view.shortages[1] then
					local first=view.shortages[1]
					q.waitReason="Missing "..first.name.." x"..(first.amount-(eggs[first.name] or 0))
					for _,missing in ipairs(view.shortages) do
						if caps[missing.name] then
							missing.amount=math.min(missing.amount,caps[missing.name])
							if (eggs[missing.name] or 0)>=missing.amount then continue end
						end
						local field=self:MaterialField(missing.name)
						if field then
							missing.field,missing.job,missing.route=field,job,cfg.toys.route
							missing.manual,missing.limit=manual,limit
							q.gather=missing
							q.waitReason="Farm "..field
							break
						end
					end
				end
				return
			end
			local function valid(placed)
				if placed then
					if manual and kind==job.kind then
						local index=table.find(q.jobs,job)
						if index then
							job.count-=count
							if job.count<=0 then table.remove(q.jobs,index) end
						end
					end
					q.claim=manual
					return
				end
				return not state.disconnect and cfg.toys.enabled and q.manual==manual and
					(tonumber(cfg.toys.maxCraftBatch) or 0)==limit and (cfg.toys.farmCraftMaterials==true)==gather and
					((manual and q.jobs[1]==job) or (not manual and cfg.toys.prog))
			end
			if not valid() then q.waitReason="Settings changed" return end
			if state.fasttween then q.waitReason="Waiting for rare token" return end
			q.waitReason=nil
			q.phase="Checking "..kind
			local ok,result=pcall(useBlender,kind,count,not manual and (aheadTarget and aheadTarget.tickets or target.tickets),q.target..":",false,valid)
			if not ok then
				local stage=q.phase
				local line=type(result)=="string" and result:match(":(%d+):")
				q.waitReason=(result=="return" and "Interrupted: " or "Error: ")..stage..(line and " L"..line or "")
				if cfg.toys.progblender and q.lastFailure~=q.waitReason then
					q.lastFailure=q.waitReason
					logger.warn("Blender B04",q.lastFailure)
				end
				error(result,0)
			end
			q.phase=q.claim and "Manual order sent" or "Check order"
			q.waitReason=result or (gameApi:Cache().BlenderState and "Order active" or "No active order")
		end,

		Handle = function(progression)
			if progression.time then
				local time = progression.time
				if os.clock() - time < 3 then
					return
				end
			end

			progression.time = os.clock()
			local playerData = gameApi:Cache()
			local honeycomb = playerData.Honeycomb
			local cellCount = 0
			local data = nil
			local hasEmptyCell = nil
			local craftTarget, craftReason
			local ipairs_ = ipairs
			local route = cfg.toys.route or progression.default

			for _, routeStep in ipairs_(route) do
				if not (routeStep.Type ~= "Bees" or type(routeStep.Data) ~= "number") then
					data = routeStep.Data
					break
				end
			end

			for k in pairs(honeycomb) do
				for k2 in pairs(honeycomb[k]) do
					cellCount += 1
				end
			end

			if not data or cellCount < data then
				for i = 1, 5 do
					if not hasEmptyCell then
						for i2 = 1, 10 do
							local hiveCell = state.hive.Cells["C" .. i .. "," .. i2]
							if not hiveCell.CellLocked.Value and not hiveCell:FindFirstChild("Faceplate") then
								hasEmptyCell = true
								break
							end
						end
					end
				end

				if state.bees >= 25 and (not playerData.Totals.Purchases.HiveSlots or playerData.Totals.Purchases.HiveSlots < 25) then
					local slotPackage = { Category = "HiveSlot", Amount = 1 }
					local amount = secureCall(gameApi.ItemPackages.GetCost, slotPackage, playerData).Amount

					if controls["Hive Slot"] then
						controls["Hive Slot"].Text = "Next hive slot: " .. formatNumber(amount)
					end

					if amount < localPlayer.CoreStats.Honey.Value then
						logger.log("Purchasing hive slot")
						goTo(locations.Mountaintop, "Mountaintop")
						task.wait(0.25)

						if gameApi:Event("ItemPackageEvent", "Purchase", slotPackage) then
							progression.time = nil
							gameApi:CacheUpdate()
							progression:Handle()
							return
						end
					end
				elseif state.bees >= 25 and controls["Hive Slot"] then
					controls["Hive Slot"].Text = "Next hive slot: 0?"
				end

				if hasEmptyCell then
					local ipairs_2 = ipairs
					local route2 = cfg.toys.route or progression.default

					for _, eventStep in ipairs_2(route2) do
						if eventStep.Type == "Event Bee" then
							local ipairs_3 = ipairs
							local data2 = type(eventStep.Data) == "table" and eventStep.Data or { eventStep.Data }

							for _, eventBeeName in ipairs_3(data2) do
								if not (not remoteData.event[eventBeeName] or playerData.Eggs[eventBeeName .. "Bee"] ~= 1) then
									progression:HatchEgg(honeycomb, eventBeeName)
								end
							end
						end
					end
				end

				if hasEmptyCell then
					if not inventory:Has({ ["Basic Egg"] = 1 }) then
						local eggPackage = { Category = "Eggs", Type = "Basic", Amount = 1 }

						if gameApi:CanBuy(playerData, nil, eggPackage) then
							logger.log("Buying basic eggs")
							goTo(locations.BasicEggShop, "Basic Egg Shop")
							task.wait(0.25)

							if gameApi:Event("ItemPackageEvent", "Purchase", eggPackage) then
								progression.time = nil
								inventory.time["Basic Egg"] = nil
								gameApi:CacheUpdate()
								progression:Handle()
								return
							end
						end
					else
						progression:HatchEgg(honeycomb, "Basic")
					end
				end

				for k in pairs(honeycomb) do
					for k2 in pairs(honeycomb[k]) do
						local beeData = honeycomb[k][k2]
						local isGifted = false
						if beeData.Type ~= "Basic" then
							continue
						end

						for _, trait in ipairs(beeData.Traits) do
							if trait == "Gifted" then
								isGifted = true
								break
							end
						end

						if not isGifted and inventory:Has({ ["Royal Jelly"] = 1 }) then
							logger.log("Applying royal jelly to cell", k .. ",", k2)
							gameApi:Event("PlayerSettingsEvent", "RollToLegendary", false)
							gameApi:Event("PlayerSettingsEvent", "RollToMythic", false)
							gameApi:Event("PlayerSettingsEvent", "RollToMutation", false)
							gameApi:Event("PlayerSettingsEvent", "RollToGifted", false)

							if distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9 then
								goTo(localPlayer.SpawnPos.Value.Position, "Hive")
								task.wait(0.5)
							end

							local ConstructHiveCellFromEgg, jellyOk, newHoneycomb, discoveredBees, eggUses = gameApi:Event("ConstructHiveCellFromEgg", tonumber(string.sub(k, 2)), tonumber(string.sub(k2, 2)), "RoyalJelly", 1, false)

							if not jellyOk then
								logger.warn("Failed to use royal jelly")
								task.wait(1)
								return
							end

							gameApi:CacheSet({ "Eggs", "RoyalJelly" }, ConstructHiveCellFromEgg)
							gameApi:CacheSet("Honeycomb", newHoneycomb)
							gameApi:CacheSet("DiscoveredBees", discoveredBees)
							gameApi:CacheSet({ "Totals", "EggUses" }, eggUses)
							progression.time = nil
							task.wait(0.25)
							error("return", 0)
						end
					end
				end
			end

			local gooBadgeUnlocked = state.bees >= 15 and playerData.Badges and playerData.Badges.Goo and playerData.Badges.Goo >= 2
			local badgeGateOpen = state.bees >= 15 and state.isGateUnlocked and state.isGateUnlocked("Badge Build Gate")
			local masterRoomOpen = state.bees >= 15 and state.isGateUnlocked and state.isGateUnlocked("Master Room Gate")
			local dapperShopOpen = state.bees >= 10 and state.isGateUnlocked and state.isGateUnlocked("Dapper Shop")
			local ipairs_2 = ipairs
			local route2 = cfg.toys.route or progression.default

			local routeBlocked = false -- set once a purchase step isn't finished; later purchases wait (unless progahead is enabled)
			local spareStock = nil
			local reservedHoney = 0
			local aheadFallbacks = nil
			local getBlenderRec = function(recName)
				return secureCall(gameApi.Blender, recName)
			end
			local function initReserveStock()
				if not spareStock then
					spareStock = table.clone(playerData.Eggs or {})
					if playerData.BlenderState and playerData.BlenderState.Recipe then
						local rName = playerData.BlenderState.Recipe
						spareStock[rName] = (spareStock[rName] or 0) + (playerData.BlenderState.Count or 0)
					end
				end
			end

			for _, routeItem in ipairs_2(route2) do
				if not (routeItem.Type ~= "Present" or not ((playerData.Eggs.Present or 0) > 0)) then
					local ipairs_3 = ipairs
					local data2 = type(routeItem.Data) == "table" and routeItem.Data or { routeItem.Data }

					for _, label in ipairs_3(data2) do
						if (playerData.Eggs.Present or 0) > 0 and (label == "Brown Bear" or label == "Black Bear" or label == "Mother Bear" or not ((label ~= "Spirit Bear" or state.bees ~= 35) and (label ~= "Onett" or not (state.bees >= 30)) and not ((label == "Polar Bear" or label == "Honey Bee") and state.bees >= 15 or not ((label ~= "Dapper Bear" or not (not not (state.bees >= 10) and dapperShopOpen)) and (label ~= "Riley Bee" or not (not not (state.bees >= 15) and state.redhq)) and (label ~= "Bucko Bee" or not state.bluehq) and (label ~= "Science Bear" or not (state.bees >= 10)) and (label ~= "Panda Bear" or not (state.bees >= 5)))))) then
							local alreadyDelivered = true

							if label == "Robo Bear" or label == "Bucko Bee" or label == "Riley Bee" then
								local questPrefix = label == "Robo Bear" and "RoboBear" or label == "Bucko Bee" and "Bucko" or "Riley"
								local fullPrefix = string.gsub(label, " ", "")
								for _, completedQuest in ipairs(playerData.Quests and playerData.Quests.Completed or {}) do
									if completedQuest == questPrefix .. "Xmas26" or completedQuest == questPrefix .. "Xmas25" or completedQuest == fullPrefix .. "Xmas26" or completedQuest == fullPrefix .. "Xmas25" then
										alreadyDelivered = nil
										break
									end
								end
							else
								alreadyDelivered = nil
							end

							if not alreadyDelivered then
								for _, playerFlag in ipairs(playerData.Flags or {}) do
									if playerFlag == label .. "Xmas2026" or playerFlag == label .. "Xmas2025" then
										alreadyDelivered = true
										break
									end
								end
							end

							if alreadyDelivered then
								continue
							end
							local dialog = gameGui.Dialog
							local OnettWithStickers

							if label ~= "Onett" then
								OnettWithStickers = workspace.NPCs:FindFirstChild(label)
							else
								OnettWithStickers = workspace.NPCs:FindFirstChild("Onett With Stickers") or workspace.NPCs:FindFirstChild("Onett")
							end

							if not OnettWithStickers or not OnettWithStickers:FindFirstChild("Platform") then
								continue
							end

							logger.log("Auto Progression: Delivering Present to", label)
							goTo(OnettWithStickers.Platform.Position, label)
							input:pressActivateButton(nil, true)
							secureCall(gameApi.NPCs, localPlayer, OnettWithStickers)
							local now = os.clock()

							while not dialog.Visible and os.clock() - now < 2 do
								RunService.Heartbeat:Wait()
							end

							if not dialog.Visible then
								logger.warn("Failed to open", label, "dialog")
								return
							end
							skipDialog(dialog, true, true)
							task.wait(7)
						end
					end

					continue
				end

				if routeItem.Type == "Field" then
					local bestField = nil

					for i = #routeItem.Data, 1, -1 do
						local candidateField = routeItem.Data[i]
						if availableFields[candidateField] then
							bestField = candidateField
							break
						end
					end

					if not (not bestField or not (not state.progfield and cfg.autofarm.field1 ~= bestField)) then
						state.progfield = true
						cfg.autofarm.field1 = bestField
						controls.Field.SetValue(bestField)
						saveConfig()
					end
				elseif not (routeItem.Type ~= "Codes" or game.PlaceId ~= 1537690962 or not (not routeItem.Bees or not not (routeItem.Bees <= state.bees))) then
					local ipairs_3 = ipairs
					local data2 = type(routeItem.Data) == "table" and routeItem.Data or { routeItem.Data }

					for _, promoCode in ipairs_3(data2) do
						if promoCode ~= "777" then
							local alreadyRedeemed = nil

							if playerData.Codes then
								for _, code in ipairs(playerData.Codes) do
									if string.lower(code) == string.lower(promoCode) then
										alreadyRedeemed = true
										break
									end
								end
							end

							if not (not routeItem.Group or state.group) then
								state.group = localPlayer:IsInGroup(3982592)
							end

							if not alreadyRedeemed and (not routeItem.Group or state.group) then
								logger.log("Redeeming code:", promoCode)
								gameApi:Event("PromoCodeEvent", promoCode)
								gameApi:CacheUpdate("Codes")
								task.wait(0.5)
							end
						end
					end
				elseif routeItem.Type ~= "Event Bee" then
					if routeItem.Type == "Purchase" and routeBlocked and not cfg.toys.progahead then
						-- an earlier purchase step in the route isn't finished yet, so don't skip ahead
					elseif routeItem.Type == "Purchase" and routeItem.Bees and routeItem.Bees > state.bees then
						if not routeBlocked then
							craftReason="Needs "..routeItem.Bees.." bees"
							routeBlocked = true

							if controls["Next Item"] then
								local waitingItem = type(routeItem.Data) == "table" and routeItem.Data[1] or routeItem.Data
								controls["Next Item"].Text = "Next item: " .. tostring(waitingItem) .. " (needs " .. routeItem.Bees .. " bees)"
							end
						end
					elseif routeItem.Type == "Purchase" then
						local data2 = type(routeItem.Data) == "table" and routeItem.Data or { routeItem.Data }

						for i = 1, #data2 do
							if routeBlocked and not cfg.toys.progahead then break end
							local nextItem = data2[i]
							local itemCategory = nil
							local itemList = nil

							for k, item in pairs(progression.items) do
								for _, listItem in ipairs(item) do
									if listItem == nextItem then
										if k == "tools" then
											itemCategory = "Collector"
										elseif k == "sprinklers" then
											itemCategory = "Sprinkler"
										elseif k ~= "gliders" then
											if k ~= "planters" then
												itemCategory = "Accessory"
											else
												itemCategory = "Eggs"
											end
										else
											itemCategory = "Parachute"
										end

										itemList = item
										break
									end
								end
							end

							if not itemList then
								logger.warn("Unknown progression item:", nextItem)
								controls["Auto Progression"].Set(false)
								error("return", 0)
							end

							local itemIndex = table.find(itemList, nextItem)
							local ownedIndex = nil
							local name = nil
							local hasPetalBelt = nil

							if itemCategory ~= "Eggs" then
								local ipairs_3 = ipairs
								local inventoryKey = itemCategory == "Accessory" and "Accessories" or itemCategory .. "s"

								for _, ownedItem in ipairs_3(playerData[inventoryKey] or {}) do
									local ownedItemIndex = table.find(itemList, ownedItem)

									if not (not ownedItemIndex or not (not ownedIndex or ownedIndex < ownedItemIndex)) then
										ownedIndex = ownedItemIndex
									end

									if ownedItem == "Petal Belt" then
										hasPetalBelt = true
									end
								end
							else
								-- Planters are independent purchases, not upgrades of each other.
								if (playerData.Totals.Purchases.Eggs or {})[nextItem] or (playerData.Totals.EggsReceived or {})[nextItem] then
									ownedIndex = itemIndex
								end
							end

							local isAheadItem = routeBlocked
							if not ownedIndex or ownedIndex < itemIndex then
								if not routeBlocked then
									routeBlocked = true

									if controls["Next Item"] then
										controls["Next Item"].Text = "Next item: " .. nextItem
									end
								end
							end

							if nextItem ~= "HydroponicPlanter" then
								if nextItem ~= "PetalPlanter" then
									for _, child in ipairs(workspace.Shops:GetChildren()) do
										for _, child2 in ipairs(child.Items:GetChildren()) do
											if child2.Name == nextItem then
												name = child.Name
												break
											end
										end
									end
								else
									name = "Petal Shop"
								end
							else
								name = "BlueHQ"
							end

							if not ownedIndex or ownedIndex < itemIndex then
								-- Access gates the shop visit, not the Blender recipe.
								local shopReady = not (not name or not ((not ownedIndex or ownedIndex < itemIndex) and (nextItem ~= "Petal Wand" or hasPetalBelt) and (name == "BasicShop" or not ((name ~= "ProShop" or not (state.bees >= 10)) and (name ~= "DiamondMaskShop" or not (state.bees >= 15)) and (name ~= "Mountaintop" or not (state.bees >= 25)) and (name ~= "Petal Shop" or not (state.bees >= 35)) and (name ~= "BlueHQ" or not state.bluehq) and (name ~= "RedHQ" or not state.redhq) and (name ~= "GummyBearShop" or not gooBadgeUnlocked) and (name ~= "LavaShop" or cfg.vars.movement ~= "Tween") and (name ~= "CoconutShop" or not mobCooldown(monsterSpawners.CoconutCrab)) and (name ~= "DapperPlanterShop" or not dapperShopOpen) and (name ~= "BadgeBearersGuild" or not badgeGateOpen) and (name ~= "MasterRoomShop" or not masterRoomOpen)))))
								local itemPackage = { Type = nextItem, Category = itemCategory }

								if itemCategory == "Eggs" then
									itemPackage.Amount = 1
								end

								local itemCost = secureCall(gameApi.ItemPackages.GetCost, itemPackage, playerData)

								if not itemCost then
									if not isAheadItem then
										craftReason="No price: "..nextItem
										logger.warn("Auto Progression: No price found for", nextItem)
									end
									continue
								end

								local canAfford = true
								local honeyCost = 0
								local costList = not itemCost[1] and { itemCost } or itemCost
								if isAheadItem then
									initReserveStock()
									for _, costPart in ipairs(costList) do
										if costPart.Category == "Honey" then
											honeyCost += costPart.Amount
										elseif not secureCall(gameApi.ItemPackages.PlayerHas, costPart, playerData) or (spareStock[costPart.Type] or 0) < costPart.Amount then
											canAfford = false
										end
									end
								else
									for _, costPart in ipairs(costList) do
										if costPart.Category == "Honey" then
											honeyCost += costPart.Amount
										elseif not secureCall(gameApi.ItemPackages.PlayerHas, costPart, playerData) then
											canAfford = false
										end
									end
								end

								if not (itemCategory ~= "Sprinkler" or secureCall(gameApi.StatReqs, playerData, { Type = "Earn Badges", Amount = 10, Tier = itemIndex })) then
									canAfford = false
								end

								-- Honey gates the purchase only, never the ingredient plan.
								if canAfford and honeyCost > 0 then
									local availHoney = localPlayer.CoreStats.Honey.Value - (isAheadItem and reservedHoney or 0)
									if availHoney < honeyCost then
										canAfford = false
									end
								end
								if not shopReady or not canAfford or not (itemCategory == "Eggs" or itemCategory == "Parachute" or secureCall(gameApi.ItemPackages.CanPurchase, itemPackage, playerData)) then
									if not isAheadItem then
										if not routeItem.Craft then
											craftReason="Craft off: "..nextItem
										elseif itemCategory=="Sprinkler" then
											craftReason="Waiting: "..nextItem
										else
											craftTarget = { costs = costList, item = nextItem, tickets = routeItem.BlenderTickets, honey = honeyCost, shopReady = shopReady }
										end
										if controls["Next Item"] then
											controls["Next Item"].Text = "Next item: " .. nextItem
										end
									elseif routeItem.Craft and itemCategory ~= "Sprinkler" then
										initReserveStock()
										if not craftTarget then
											craftTarget = { costs = {}, item = craftReason or "Earlier item", tickets = false, honey = 0, shopReady = false }
										end
										if not aheadFallbacks then
											aheadFallbacks = {}
											craftTarget.fallbacks = aheadFallbacks
										end
										table.insert(aheadFallbacks, {
											costs = costList,
											item = nextItem,
											tickets = routeItem.BlenderTickets,
											honey = honeyCost,
											shopReady = shopReady,
											spareStock = table.clone(spareStock),
										})
									end
									if cfg.toys.progahead then
										initReserveStock()
										progression.ReserveCosts(costList, spareStock, locations.blender, getBlenderRec)
										reservedHoney += honeyCost
									end
								else
									if not isAheadItem then
										craftReason="Purchasing "..nextItem
									end
									logger.log(isAheadItem and "Purchasing (ahead)" or "Purchasing", nextItem)
									local ok = nil

									for i2 = 1, 4 do
										ok = ok or pcall(function()
											if name ~= "GummyBearShop" then
												goTo(locations[name == "MasterRoomShop" and "Ace" or name], name)
											else
												handlers["Glue Dispenser"](locations.GummyBearShop)
											end
										end)
									end

									if not ok then
										task.wait(1)
										error("return", 0)
									end

									if not state.disconnect and not (not cfg.webhook.enabled or cfg.webhook.url == "") then
										discord.Send("Atlas Progression", (isAheadItem and "Purchasing (ahead) " or "Purchasing ") .. nextItem .. "\nTimestamp: <t:" .. os.time() .. ":R>")
									end

									task.wait(0.25)
									gameApi:Event("ItemPackageEvent", "Purchase", itemPackage)
									playerData = gameApi:CacheUpdate()

									if isAheadItem and spareStock then
										for _, costPart in ipairs(costList) do
											if costPart.Category ~= "Honey" and costPart.Type then
												spareStock[costPart.Type] = math.max(0, (spareStock[costPart.Type] or 0) - costPart.Amount)
											end
										end
									end

									if name == "DapperPlanterShop" then
										inventory.planters = nil
									end

									if not (itemCategory ~= "Collector" or not cfg.autoquest.oldtool) then
										cfg.autoquest.oldtool = nextItem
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
				else
					if routeBlocked then
						continue
					end

					local ipairs_3 = ipairs
					local data2 = type(routeItem.Data) == "table" and routeItem.Data or { routeItem.Data }

					for _, eventBee in ipairs_3(data2) do
						if not (playerData.Totals.Purchases.Eggs or {})[eventBee .. "Bee"] and not (playerData.Totals.EggsReceived or {})[eventBee .. "Bee"] and remoteData.event[eventBee] then
							local purchasePackage, stinger, label, claimerToy, claimerText, claimerStatus, now, activateButton

							if eventBee ~= "Gummy" then
								if eventBee ~= "Vicious" then
									if eventBee == "Gummy" or eventBee == "Vicious" then
										continue
									else
										purchasePackage = { Category = "Eggs", Type = eventBee .. "Bee", Amount = 1 }

										if gameApi:CanBuy(playerData, nil, purchasePackage) then
											logger.log("Buying", eventBee, "Bee Egg")
											goTo(locations.EventShop, "Event Egg Shop")
											task.wait(0.25)

											if gameApi:Event("ItemPackageEvent", "Purchase", purchasePackage) then
												playerData = gameApi:CacheUpdate()
											end

											continue
										end
									end
								else
									stinger = playerData.Eggs.Stinger or 0

									if stinger >= 250 then
										label = eventBee .. " Bee Claimer"
										claimerToy = workspace.Toys[label]
										claimerText, claimerStatus = secureCall(gameApi.ToysText, localPlayer, claimerToy)

										if not (not claimerText or claimerStatus == "Red") then
											logger.log("Claiming", eventBee, "Bee")
											goTo(claimerToy.Platform.Position, label)

											if not input:pressActivateButton() then
												logger.warn("Failed to activate", label)
											else
												secureCall(gameApi.Toys, localPlayer, claimerToy)
												now = os.clock()
												activateButton = gameGui.ActivateButton

												while not (activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255) or not (os.clock() - now < 2)) do
													RunService.Heartbeat:Wait()
												end
											end
										end

										continue
									else
										if eventBee == "Gummy" or eventBee == "Vicious" then
											continue
										else
											purchasePackage = { Category = "Eggs", Type = eventBee .. "Bee", Amount = 1 }

											if gameApi:CanBuy(playerData, nil, purchasePackage) then
												logger.log("Buying", eventBee, "Bee Egg")
												goTo(locations.EventShop, "Event Egg Shop")
												task.wait(0.25)

												if gameApi:Event("ItemPackageEvent", "Purchase", purchasePackage) then
													playerData = gameApi:CacheUpdate()
												end

												continue
											end
										end

										break
									end
								end
							elseif (playerData.Eggs.Gumdrops or 0) >= 2500 then
								label = eventBee .. " Bee Claimer"
								claimerToy = workspace.Toys[label]
								claimerText, claimerStatus = secureCall(gameApi.ToysText, localPlayer, claimerToy)

								if not (not claimerText or claimerStatus == "Red") then
									logger.log("Claiming", eventBee, "Bee")
									goTo(claimerToy.Platform.Position, label)

									if not input:pressActivateButton() then
										logger.warn("Failed to activate", label)
									else
										secureCall(gameApi.Toys, localPlayer, claimerToy)
										now = os.clock()
										activateButton = gameGui.ActivateButton

										while not (activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255) or not (os.clock() - now < 2)) do
											RunService.Heartbeat:Wait()
										end
									end
								end

								continue
							elseif eventBee ~= "Vicious" then
								if eventBee == "Gummy" or eventBee == "Vicious" then
									continue
								else
									purchasePackage = { Category = "Eggs", Type = eventBee .. "Bee", Amount = 1 }

									if gameApi:CanBuy(playerData, nil, purchasePackage) then
										logger.log("Buying", eventBee, "Bee Egg")
										goTo(locations.EventShop, "Event Egg Shop")
										task.wait(0.25)

										if gameApi:Event("ItemPackageEvent", "Purchase", purchasePackage) then
											playerData = gameApi:CacheUpdate()
										end

										continue
									end
								end
							else
								stinger = playerData.Eggs.Stinger or 0

								if stinger >= 250 then
									label = eventBee .. " Bee Claimer"
									claimerToy = workspace.Toys[label]
									claimerText, claimerStatus = secureCall(gameApi.ToysText, localPlayer, claimerToy)

									if not (not claimerText or claimerStatus == "Red") then
										logger.log("Claiming", eventBee, "Bee")
										goTo(claimerToy.Platform.Position, label)

										if not input:pressActivateButton() then
											logger.warn("Failed to activate", label)
										else
											secureCall(gameApi.Toys, localPlayer, claimerToy)
											now = os.clock()
											activateButton = gameGui.ActivateButton

											while not (activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255) or not (os.clock() - now < 2)) do
												RunService.Heartbeat:Wait()
											end
										end
									end

									continue
								else
									if eventBee == "Gummy" or eventBee == "Vicious" then
										continue
									else
										purchasePackage = { Category = "Eggs", Type = eventBee .. "Bee", Amount = 1 }

										if gameApi:CanBuy(playerData, nil, purchasePackage) then
											logger.log("Buying", eventBee, "Bee Egg")
											goTo(locations.EventShop, "Event Egg Shop")
											task.wait(0.25)

											if gameApi:Event("ItemPackageEvent", "Purchase", purchasePackage) then
												playerData = gameApi:CacheUpdate()
											end

											continue
										end
									end

									break
								end
							end
						else
							continue
						end

						break
					end
				end
			end

			if not routeBlocked and controls["Next Item"] then
				controls["Next Item"].Text = "Next item: route complete"
			end

			if cfg.toys.progamulet and progStarAmulet then
				local amuletOk, amuletErr = pcall(progStarAmulet, gameApi:Cache())

				if not amuletOk and amuletErr ~= "return" then
					logger.warn("Star Amulet upgrade:", amuletErr)
				end
			end

			if not progression.queue.manual then progression:RunQueue(craftTarget,badgeGateOpen,craftReason) end
		end,
	}
