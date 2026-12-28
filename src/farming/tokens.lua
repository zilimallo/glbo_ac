-- ============================================================================
-- Token collection (ported from Atlas v1.2)
--  * tokens are tracked from the game's CollectibleEvent (position/icon/duration), per field and per category,
--    instead of watching Collectibles parts
--  * selection: token links > priority tokens (low buffs, rainbow, sprout/autofarm) > nearest token
--  * collection: walks straight at the token with Humanoid:Move + stuck detection
-- ============================================================================
tokenSys = {
	field = {},
	map = {},
	zones = nil,
	hooked = false,
	hookTried = false,
}

do
	local LINK_ICON = "rbxassetid://1629547638"
	local TREAT_ICONS = {
		["rbxassetid://1472135114"] = true,
		["rbxassetid://2028574353"] = true,
	}
	local BUFF_ICONS = {
		["rbxassetid://1629649299"] = "Focus",
		["rbxassetid://1472256444"] = "Baby Love",
		["rbxassetid://4097473201"] = "Dark Heat",
		["http://www.roblox.com/asset/?id=253828517"] = "Melody",
		["http://www.roblox.com/asset/?id=4528208186"] = "Flame Fuel",
		["rbxassetid://8173559749"] = "Precision",
		["rbxassetid://1442859163"] = "Red Boost",
		["rbxassetid://1442863423"] = "Blue Boost",
	}

	local function newFieldTable()
		return {
			token = {},
			bufftoken = {},
			priotoken = {},
			priotokenloot = {},
			treattoken = {},
			tokenlink = {},
		}
	end

	tokenSys.field.none = newFieldTable()

	-- Bounding boxes used to work out which field a token spawned in (no raycast needed)
	local function buildZones()
		local zones = {}
		local folder = workspace:FindFirstChild("FlowerZones")

		if folder then
			for _, zone in ipairs(folder:GetChildren()) do
				if zone:IsA("BasePart") then
					local size = zone.Size
					local extent = Vector3.new(size.X * 0.5 + 5, size.Y * 0.5 + 100, size.Z * 0.5 + 5)

					if zone.Name == "Clover Field" then
						extent -= Vector3.new(5, 0, 0)
					elseif zone.Name == "Blue Flower Field" then
						extent -= Vector3.new(0, 0, 5)
					elseif zone.Name == "Stump Field" then
						extent -= Vector3.new(10, 0, 10)
					elseif zone.Name == "Pepper Patch" then
						extent += Vector3.new(0, 0, 10)
					end

					table.insert(zones, { name = zone.Name, min = zone.Position - extent, max = zone.Position + extent })

					if not tokenSys.field[zone.Name] then
						tokenSys.field[zone.Name] = newFieldTable()
					end
				end
			end
		end

		tokenSys.zones = zones
	end

	function tokenSys.fieldAt(point)
		if not tokenSys.zones then
			buildZones()
		end

		for _, zone in ipairs(tokenSys.zones) do
			local min, max = zone.min, zone.max

			if point.X >= min.X and point.X <= max.X and point.Y >= min.Y and point.Y <= max.Y and point.Z >= min.Z and point.Z <= max.Z then
				return zone.name
			end
		end

		return "none"
	end

	function tokenSys.remove(id)
		local info = tokenSys.map[id]

		if info then
			tokenSys.map[id] = nil
			local fieldTable = tokenSys.field[info.field]

			if fieldTable then
				fieldTable[info.cat1][id] = nil

				if info.cat2 then
					fieldTable[info.cat2][id] = nil
				end
			end
		end
	end

	function tokenSys.clear()
		tokenSys.map = {}

		for name in pairs(tokenSys.field) do
			tokenSys.field[name] = newFieldTable()
		end
	end

	-- True when the rare-token fast tween (Teleport To Rares) should grab this token instead of tracking it
	local function isRare(iconId, rainbow)
		return cfg.detected.fastraretween and not state.stop and not state.fasttween and not state.stopfasttween and (state.rares[iconId] or (state.rares.Sticker and rainbow)) and true or false
	end

	function tokenSys.add(data)
		if not data.Dur or not data.Pos or not data.Icon then
			return
		end

		local icon = data.Icon
		local iconId = string.match(icon, "%d+") or ""

		if isRare(iconId, data.Rainbow) then
			tokenFilter.TokenSpawn(data)
			return
		end

		if not tokenSys.zones then
			buildZones()
		end

		local fieldName = tokenSys.fieldAt(data.Pos)
		local fieldTable = tokenSys.field[fieldName]
		local now = os.clock()
		local entry = { Name = true, ID = data.ID, Position = data.Pos, Icon = icon, Rainbow = data.Rainbow, Field = fieldName, Start = now, End = now + data.Dur, SyntheticLifetime = data.SyntheticLifetime }
		local cat1, cat2
		local prio = tokenPriority or { autofarm = {}, sprout = {} }

		if icon == LINK_ICON then
			cat1 = "tokenlink"
		elseif TREAT_ICONS[icon] then
			cat1 = "treattoken"
		elseif BUFF_ICONS[icon] then
			cat1 = "bufftoken"
			entry.Buff = BUFF_ICONS[icon]
		elseif data.Rainbow then
			cat1 = "priotoken"
			cat2 = "priotokenloot"
		elseif prio.autofarm[iconId] then
			cat1 = "priotoken"
		elseif prio.sprout[iconId] then
			cat1 = "priotokenloot"
		else
			cat1 = "token"
		end

		tokenSys.remove(data.ID)
		fieldTable[cat1][data.ID] = entry

		if cat2 then
			fieldTable[cat2][data.ID] = entry
		end

		tokenSys.map[data.ID] = { field = fieldName, cat1 = cat1, cat2 = cat2, End = entry.End }
	end

	-- Drops tokens whose lifetime ran out (the game never tells us)
	function tokenSys.sweep()
		local now = os.clock()

		for id, info in pairs(tokenSys.map) do
			if info.End <= now then
				tokenSys.remove(id)
			end
		end
	end

	-- Hooks the game's CollectibleEvent handler: tracks every token spawn / pickup and hides them when Anti Lag asks to
	function tokenSys.install()
		if tokenSys.hooked then
			return true
		end

		if not tracked or not tokenPriority or not tokenFilter or not gameApi or not gameApi.Events then
			return false
		end

		if not (getconnections and hookfunction and isfunctionhooked and newcclosure) then
			return false
		end

		local ok, err = pcall(function()
			local remote = gameApi.Events:WaitForChild("CollectibleEvent", 10)
			local connection = remote and getconnections(remote.OnClientEvent)[1]
			local handler = connection and connection.Function

			if not handler then
				error("CollectibleEvent handler not found")
			end

			if isfunctionhooked(handler) then
				error("CollectibleEvent handler is already hooked")
			end

			local original
			original = hookfunction(handler, newcclosure(function(action, data, ...)
				if not tracked or not cfg then
					return original(action, data, ...)
				end

				if action == "Spawn" then
					if type(data) ~= "table" or not data.Dur then
						return
					end

					pcall(tokenSys.add, data)
					local antilag = cfg.antilag

					if not antilag.tokens or (antilag.honeytokens and data.Icon ~= "rbxassetid://1472135114") then
						return original(action, data, ...)
					end

					return
				elseif action == "Collect" then
					if type(data) == "table" and data.ID then
						tokenSys.remove(data.ID)
					end
				end

				return original(action, data, ...)
			end))

			tokenSys.hooked = true
			tokenFilter.list[handler] = true

			threadCount += 1
			threads.list[threadCount] = task.spawn(function()
				while tracked do
					task.wait(2)
					tokenSys.sweep()
				end
			end)
		end)

		if not ok then
			tokenSys.hookError = err
			logger.warn("Token tracking hook failed, using Collectibles fallback:", tostring(err))
		end

		return tokenSys.hooked
	end

	-- Fallback used only when the event hook could not be installed: track the Collectibles parts like before
	function tokenSys.fallbackAdded(part)
		if tokenSys.hooked or not tracked then
			return
		end

		local ok = pcall(function()
			local texture = part.FrontDecal.Texture
			local iconId = string.match(texture, "%d+") or ""

			tokenSys.add({
				ID = part,
				Pos = part.Position,
				Icon = texture,
				Rainbow = nil,
				Dur = 60, SyntheticLifetime = true,
			})

			if isRare(iconId, part:FindFirstChild("Spots")) then
				tokenFilter.TokenSpawn({ ID = part, Pos = part.Position, Icon = texture, Rainbow = true, Dur = 60 })
			end
		end)

		return ok
	end

	function tokenSys.fallbackRemoved(part)
		tokenSys.remove(part)
	end

	local function flatDistanceSq(a, root)
		local dx, dz = a.X - root.X, a.Z - root.Z

		return dx * dx + dz * dz
	end

	-- Counts all active Duped Tokens (normal, bear, and other duped smileys) on the same field as smileyPos.
	-- Works for both visible workspace.Camera.DupedTokens parts and Hide Duped Tokens tracked tables.
	function tokenSys.countDupedInField(smileyPos, excludeObj, limit)
		if not tracked or not smileyPos then
			return 0
		end

		local targetField = tokenSys.fieldAt(smileyPos)
		local count = 0

		for _, bucketName in ipairs({ "dupedtokens", "dupedbear", "dupedsmiley" }) do
			local bucket = tracked[bucketName]

			if bucket then
				for k, v in pairs(bucket) do
					local obj = type(k) == "number" and v or k

					if type(obj) == "table" and obj.EndTime and obj.EndTime <= workspace.ServerTime.Value then continue end
					if obj and obj ~= excludeObj and (obj.Name == true or obj.Parent ~= nil) then
						local pos = obj.Position

						if pos then
							pos = pos - Vector3.new(0, 10, 0)

							if targetField ~= "none" then
								if tokenSys.fieldAt(pos) == targetField then
									count += 1
									if limit and count >= limit then return count end
								end
							elseif (pos - smileyPos).Magnitude <= 75 then
								count += 1
								if limit and count >= limit then return count end
							end
						end
					end
				end
			end
		end

		return count
	end

	-- Use server time only for EndTime. Start and End use the local clock.
	function tokenSys.smileyReady(startTime, smileyPos, obj)
		local farm = cfg.autofarm
		local now = os.clock()
		local age = now - (startTime or now)
		local waitSecs = tonumber(farm.smileytime) or 0
		local minimum = tonumber(farm.smileyminduped) or 5
		if not farm.smileyadaptive then
			if age < waitSecs then return false end
			return minimum <= 0 or tokenSys.countDupedInField(smileyPos, obj, minimum) >= minimum
		end

		local remaining
		if type(obj) == "table" then
			if obj.EndTime then
				remaining = obj.EndTime - workspace.ServerTime.Value
			elseif obj.End and not obj.SyntheticLifetime then
				remaining = obj.End - now
			end
		elseif typeof(obj) == "Instance" then
			local deadline = obj:GetAttribute("EndTime")
			if type(deadline) == "number" then remaining = deadline - workspace.ServerTime.Value end
		end

		if remaining and remaining <= 0 then return false end
		local bufferSecs=math.clamp(tonumber(farm.smileybuffer) or 2.5,1,5)
		local travel
		local slack = math.huge
		if remaining then
			local speed = getHumanoid().WalkSpeed
			-- Keep the full trip estimate even when the remaining window is short.
			if speed > 0 then travel = distanceTo(smileyPos, true) / speed end
			slack = remaining - ((travel or 0) + bufferSecs)
		elseif waitSecs > 0 then
			-- No deadline on the visible part. Zero disables this fallback.
			slack = waitSecs - age
		end
		if minimum <= 0 then return true, slack, "min off", 0, remaining, travel, bufferSecs end
		local count = tokenSys.countDupedInField(smileyPos, obj, minimum)
		if count >= minimum then return true, slack, "count met", count, remaining, travel, bufferSecs end
		if slack <= 0 then return true, slack, remaining and "expiry" or "wait limit", count, remaining, travel, bufferSecs end
		return false, slack, "waiting", count, remaining, travel, bufferSecs
	end

	function tokenSys.pickSmiley(opts)
		local best, bestSlack
		for key, value in pairs(tracked.dupedsmiley) do
			local obj = type(key) == "number" and value or key
			if obj.Name ~= true and not obj.Parent then continue end
			local pos = obj.Position - Vector3.new(0, 10, 0)
			local field = getFieldAt(pos)
			if (opts.ignorefield and field) or (not opts.ignorefield and field ~= currentField) then continue end
			if opts.avoid and isPathClear(pos, opts.avoid) then continue end
			local ready, slack = tokenSys.smileyReady(obj.Name == true and obj.Start or value, pos, obj)
			if ready then
				if slack == nil then return obj end
				if not best or slack < bestSlack then best, bestSlack = obj, slack end
			end
		end
		return best
	end

	-- opts: the pickTarget options. xflame: true while lining up X-Flame (applies opts.range to every token kind).
	-- Returns bestToken (take it right away) and fallbackToken ({d, v}: only if nothing else needs doing)
	function tokenSys.pick(opts, xflame)
		tokenSys.sweep()

		local autofarm = cfg.autofarm
		local root = getRootPart().Position
		local checkHeight = opts.checkheight
		local avoid = opts.avoid
		local range, origin = opts.range, opts.origin
		local loot = opts.loot
		local ignorePrio = opts.ignoreprio
		local fields = {}

		if opts.ignorefield then
			for _, fieldTable in pairs(tokenSys.field) do
				table.insert(fields, fieldTable)
			end
		else
			table.insert(fields, tokenSys.field[currentFieldName or "none"] or tokenSys.field.none)
		end

		local pickTime = os.clock()
		local walkSpeed = math.max(16, getHumanoid().WalkSpeed)
		local scan=logger.pickScan()
		if scan then scan.stage="links" scan.root=root end
		local function mark(entry,result)
			if scan and scan.seen[entry]~=true then scan.seen[entry]=result end
		end
		local function usable(entry, applyRange)
			if entry.retryAfter and pickTime < entry.retryAfter then if scan then mark(entry,"retry") end return false end
			local pos = entry.Position

			local tokInfo = entry.ID and tokenSys.map[entry.ID]
			if tokInfo and tokInfo.End then
				local rem = tokInfo.End - pickTime - 0.45
				if rem <= 0 or (rem * walkSpeed) * (rem * walkSpeed) < flatDistanceSq(pos, root) then
					if scan then mark(entry, "expire") end
					return false
				end
			end

			if entry.Icon and string.find(entry.Icon, "5877939956", 1, true) and not tokenSys.smileyReady(entry.Start, pos, entry) then
				if scan then mark(entry,"smiley") end
				return false
			end

			if (checkHeight or opts.ignorefield) and math.abs(pos.Y - root.Y) >= (checkHeight and 6 or 9) then
				if scan then mark(entry,"height") end
				return false
			end

			if applyRange and range and origin then
				local dx, dz = pos.X - origin.X, pos.Z - origin.Z

				if range * range < dx * dx + dz * dz then
					if scan then mark(entry,"range") end
					return false
				end
			end

			if avoid and isPathClear(pos, avoid) then
				if scan then mark(entry,"avoid") end
				return false
			end

			return true
		end

		local function noOverlap(entry)
			return avoid or loot or opts.skipoverlap or not (autofarm.farmballoons2 or autofarm.farmmarks) or questTasks:check(entry.Position)
		end

		-- 1) token links
		local strictRange = xflame or opts.strictRange or (opts.ignorefield and opts.range ~= nil)
		local bestEntry, bestDist
		for _, fieldTable in ipairs(fields) do
			for _, entry in pairs(fieldTable.tokenlink) do
				if usable(entry, strictRange) then
					if scan then mark(entry,true) end
					local d = flatDistanceSq(entry.Position, root)

					if not bestEntry or d < bestDist then
						bestEntry, bestDist = entry, d
					end
				end
			end
		end

		if bestEntry then
			return bestEntry
		end

		-- 1.5) quest priority tokens (Ability / Item / Fruit / Honey boosted by active quests)
		if not ignorePrio and not loot and tokenPriority and tokenPriority.quest and next(tokenPriority.quest) ~= nil then
			local qMap = tokenPriority.quest
			local anyAbility = qMap["__ABILITY__"] == true
			local qEntry, qDist
			for _, fieldTable in ipairs(fields) do
				for _, bucketName in ipairs({ "priotoken", "priotokenloot", "bufftoken", "treattoken", "token" }) do
					for _, entry in pairs(fieldTable[bucketName]) do
						local iconId = entry.Icon and string.match(entry.Icon, "%d+") or ""
						local isMatch = qMap[iconId]
							or (anyAbility and not TREAT_ICONS[entry.Icon] and (bucketName == "bufftoken" or bucketName == "priotoken" or bucketName == "token"))
						if isMatch and usable(entry, strictRange) then
							if scan then mark(entry, true) end
							local d = flatDistanceSq(entry.Position, root)
							if not qEntry or d < qDist then
								qEntry, qDist = entry, d
							end
						end
					end
				end
			end
			if qEntry then
				qEntry.QuestBoost = true
				return qEntry
			end
		end

		-- 2) priority tokens: buffs about to run out, then sprout/rainbow, then autofarm tokens
		if not ignorePrio then
			if scan then scan.stage="priority" end
			local bestRatio

			for _, fieldTable in ipairs(fields) do
				if not loot then
					for _, entry in pairs(fieldTable.bufftoken) do
						if usable(entry, strictRange) then
							if scan then mark(entry,"distance") end
							local d = flatDistanceSq(entry.Position, root)

							if not bestEntry or d < bestDist then
								local buffTile = secureCall(gameApi.BuffTile, entry.Buff)
								local timeLeft = buffTile and buffTile.TimerDur - (os.time() - buffTile.TimerStart) or 0
								local ratio = buffTile and timeLeft / buffTile.TimerDur or 0

								if scan then mark(entry,timeLeft<=4 and true or "buff timer") end
								if timeLeft <= 4 and (not bestEntry or ratio < bestRatio) then
									bestEntry, bestDist, bestRatio = entry, d, ratio
								end
							end
						end
					end
				end

				for _, entry in pairs(fieldTable.priotokenloot) do
					if usable(entry, strictRange) then
						if scan then mark(entry,true) end
						local d = flatDistanceSq(entry.Position, root)

						if not bestEntry or d < bestDist then
							bestEntry, bestDist = entry, d
						end
					end
				end

				if not loot then
					for _, entry in pairs(fieldTable.priotoken) do
						if usable(entry, strictRange) then
							if scan then mark(entry,true) end
							local d = flatDistanceSq(entry.Position, root)

							if not bestEntry or d < bestDist then
								bestEntry, bestDist = entry, d
							end
						end
					end
				end
			end

			if bestEntry then
				return bestEntry
			end
		end

		-- 3) nearest regular token
		if scan then scan.stage="regular" end
		local fallbackEntry, fallbackDist
		local qNeedsTreatOrHoney = tokenPriority and tokenPriority.quest and (tokenPriority.quest["1472135114"] or tokenPriority.quest["1952683491"] or tokenPriority.quest["2028574353"])
		local includeTreats = opts.loot2 or qNeedsTreatOrHoney or not (loot or autofarm.ignorehoneytokens)

		local function consider(entry, checkOverlap)
			if usable(entry, true) then
				if checkOverlap and not noOverlap(entry) then
					if scan then mark(entry,"overlap") end
					return
				end
				if scan then mark(entry,true) end
				local d = flatDistanceSq(entry.Position, root)

				if not fallbackEntry or d < fallbackDist then
					fallbackEntry, fallbackDist = entry, d
				end
			end
		end

		for _, fieldTable in ipairs(fields) do
			if includeTreats then
				for _, entry in pairs(fieldTable.treattoken) do
					consider(entry, true)
				end
			end

			for _, entry in pairs(fieldTable.bufftoken) do
				consider(entry, true)
			end

			for _, entry in pairs(fieldTable.token) do
				consider(entry, true)
			end

			if ignorePrio then
				for _, kind in ipairs({ "priotoken", "priotokenloot", "tokenlink" }) do
					for _, entry in pairs(fieldTable[kind]) do
						consider(entry, false)
					end
				end
			end
		end

		if fallbackEntry then
			return nil, { d = math.sqrt(fallbackDist), v = fallbackEntry }
		end
	end

	-- True if a tracked token with this icon id sits within radius of point (used by Festive Gift conversion)
	function tokenSys.hasNear(iconId, point, radius)
		local wanted = "rbxassetid://" .. iconId

		for _, fieldTable in pairs(tokenSys.field) do
			for _, kind in ipairs({ "token", "priotoken", "priotokenloot", "bufftoken", "treattoken" }) do
				for _, entry in pairs(fieldTable[kind]) do
					if entry.Icon == wanted and (point - entry.Position).magnitude < radius then
						return true
					end
				end
			end
		end

		return false
	end

	-- Tracks how many Scorching Star tokens are stacked (PlayerAbilityEvent), used by "Minimum Scorching Tokens To Line Up"
	function tokenSys.watchAbilities(enable)
		if not enable or tokenSys.abilityHooked then
			return
		end

		if not (getconnections and hookfunction and isfunctionhooked and newcclosure) or not tokenFilter then
			return
		end

		local ok, err = pcall(function()
			local remote = gameApi.Events:WaitForChild("PlayerAbilityEvent", 10)
			local connection = remote and getconnections(remote.OnClientEvent)[1]
			local handler = connection and connection.Function

			if not handler or isfunctionhooked(handler) then
				error("PlayerAbilityEvent handler unavailable")
			end

			local original
			original = hookfunction(handler, newcclosure(function(abilities, ...)
				if state and type(abilities) == "table" then
					local fired=abilities["Scorching Star"]
					if type(fired)=="table" and fired.Action=="Use" and tokenSys.noteAura then
						tokenSys.noteAura("Scorching",os.clock(),"event")
					end
					local saw=abilities["Star Saw"] or abilities.StarSaw
					if type(saw)=="table" and saw.Action=="Use" and tokenSys.sawUsed then tokenSys.sawUsed(os.clock()) end
					if logger and logger.observeStars then pcall(logger.observeStars,abilities) end
					local scorching = abilities["Scorching Star"]

					if scorching then
						if scorching.Action == "Update" then
							state.scorchingTokens = scorching.Values and scorching.Values[1]
						elseif scorching.Action == "Remove" or scorching.Action == "Use" then
							state.scorchingTokens = nil
						end
					end
				end

				return original(abilities, ...)
			end))

			tokenSys.abilityHooked = true
			tokenFilter.list[handler] = true
		end)

		if not ok then
			logger.warn("Scorching token tracking unavailable:", tostring(err))
		end
	end

	-- Star Saw sync: only the normal Toys material loop may issue a request.
	tokenSys.sawAuras = {}
	-- Anchor each cycle to the ability event. Icon recreation must not restart it.
	tokenSys.sawSources={}
	function tokenSys.noteAura(name,now,source)
		local start=tokenSys.sawAuras[name]
		if start and now-start<45 then
			if source~="event" or tokenSys.sawSources[name]=="event" then return end
		end
		tokenSys.sawAuras[name]=now
		tokenSys.sawSources[name]=source
		local v=tokenSys.sawState
		if v and v.aura==name and v.cycle==start and start and now-start<45 then
			v.cycle=now
		end
	end
	function tokenSys.sawWindow(m,now)
		if not buffs then return end
		local aura=m[5] and buffs["Scorching Star Aura"] and "Scorching" or m[4] and buffs["Pop Star Aura"] and "Pop" or m[6] and buffs["Gummy Star Aura"] and "Gummy" or nil
		if not aura then return end
		local start=tokenSys.sawAuras[aura]
		if not start or now-start>=45 then return aura,nil,"unknown" end
		return aura,start,tokenSys.sawSources[aura] or "icon"
	end
	function tokenSys.sawUsed(now)
		local v=tokenSys.sawState
		if v then
			v.untilTime=now+30
			v.pending=nil
			v.lastCount=0
			if v.cycle then v.done=true end
		end
	end
	function tokenSys.syncSaw(m)
		local c=cfg.toys
		local now=os.clock()
		local v=tokenSys.sawState
		if not v then
			v={untilTime=0,last=-100}
			tokenSys.sawState=v
		end
		local function status(msg)
			if msg~=v.status then
				v.status=msg
				if logger.sawStatus then logger.sawStatus(msg) end
			end
		end
		if not (c.materials and m and m[1] and m[7] and (m[4] or m[5] or m[6])) then
			status("Select Stinger + Until + aura")
			return
		end
		local aura,start=tokenSys.sawWindow(m,now)
		if not aura and m[5] and tokenSys.sawAuras.Scorching and now-tokenSys.sawAuras.Scorching<45 then
			status("Waiting for aura icon")
			return
		end

		if v.cycle~=start or v.aura~=aura then
			v.cycle,v.aura,v.done=start,aura,false
		end
		local count
		if state.passivesgrid then
			for _,tile in ipairs(state.passivesgrid:GetChildren()) do
				local box=tile:FindFirstChild("BG")
				local icon=box and box:FindFirstChild("Icon")
				if icon and (string.match(icon.Image,"[?&]id=(%d+)") or string.match(icon.Image,"(%d+)"))=="5101566678" then
					local label=box:FindFirstChild("Text")
					count=label and tonumber(label.Text)
					break
				end
			end
		end
		if count~=0 and count~=1 and count~=2 then status("Waiting for Saw counter") return end
		if v.lastCount==2 and count==0 then tokenSys.sawUsed(now) end
		v.lastCount=count
		if v.pending~=nil then
			if count==v.pending then
				status(now-v.last>=5 and "No confirmation - paused" or "Awaiting counter")
				return
			end
			v.pending=nil
		end
		if now<v.untilTime and not (c.sawRepeat and aura and start and v.done and count<2 and v.untilTime<start+45) then status("Saw active (estimated)") return end
		if aura and (not start or now-start>=45) then status("Waiting for next aura") return end
		if aura and v.done and not c.sawRepeat then status("Done this aura") return end
		if not aura and (not c.sawPrep or count==2) then status("Waiting for aura") return end
		local delay=math.clamp(tonumber(c.sawDelay) or 0,0,45)
		if count==2 and (not start or now<start+delay) then status("Ready - waiting for delay") return end
		-- Use elapsed time for our own requests. A restored or external timestamp has only whole seconds.
		local stamp=cache.Materials.Stinger
		local externalCooldown=stamp and stamp~=v.lastStamp and os.time()-stamp<=10
		if now-v.last<10 or externalCooldown then
			status("Stinger cooldown") return
		end
		v.last,v.pending=now,count
		if not inventory:Use("Stinger",true) then
			v.pending=nil
			status("Stinger unavailable")
			return
		end
		v.last=os.clock()
		v.lastStamp=os.time()
		cache.Materials.Stinger=v.lastStamp
		status(count==2 and "Activation requested" or "Building Saw progress")
		logger.log("Using material:","Stinger")
		saveConfig(true)
	end
	function tokenSys.readHudBuffs(name,parts)
		if not buffs then return end
		local src=({Buffs=buffs.Graph,Materials=buffs.Materials,Nectar=buffs.Nectar,["Field boosts"]=buffs.Fields})[name]
		for k,item in pairs(src or {}) do
			if item then
				local value=""
				if name=="Buffs" and typeof(item)=="Instance" and item:IsA("TextLabel") then
					value=item.Text
				elseif name=="Nectar" and typeof(item)=="Instance" and item:IsA("GuiObject") then
					value=math.round(item.Size.Y.Scale*100).."%"
				elseif name=="Field boosts" and type(item)=="table" and item.Text then
					value=item.Text.Text
				end
				table.insert(parts,tostring(k)..(value~="" and " "..value or ""))
			end
		end
	end
	-- X-Flame only lines up once enough Scorching Star tokens are stacked (0 = always line up)
	function tokenSys.scorchingReady()
		local minimum = cfg.autofarm.xflametokens or 0

		if minimum <= 0 then
			return true
		end

		return (state.scorchingTokens ~= nil and state.scorchingTokens >= minimum) or buffs["Scorching Star Aura"] ~= nil
	end

	local function getTokenRayParams()
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.RespectCanCollide = true
		local ex = {}
		if localPlayer and localPlayer.Character then table.insert(ex, localPlayer.Character) end
		for _, fname in ipairs({ "Collectibles", "Particles", "Monsters", "Balloons", "Bees", "FlowerZones", "Flowers", "NPCs" }) do
			local f = workspace:FindFirstChild(fname)
			if f then table.insert(ex, f) end
		end
		rp.FilterDescendantsInstances = ex
		return rp
	end

	-- Measure progress towards this token, not motion across the field.
	function tokenSys.collect(entry)
		local humanoid = getHumanoid()
		local root = getRootPart()
		local info = tokenSys.map[entry.ID]
		if not info then return true end
		local started = os.clock()
		local lastProgress = started
		local best = math.huge
		local lastObsCheck = 0
		local lastObsJump = 0
		local steerDir = nil
		local steerUntil = 0
		local commitSide = 0
		local commitUntil = 0
		local rp = nil

		local catLabelMap = {
			tokenlink = "Link",
			priotoken = "Priority",
			priotokenloot = "Loot",
			treattoken = "Treat",
			bufftoken = "Buff",
			token = "Normal",
		}
		local tokenName = entry.QuestBoost and (entry.Buff and ("Quest " .. entry.Buff) or "Quest") or entry.Buff or catLabelMap[info.cat1] or info.cat1 or "Normal"
		local diagnosticLabel = "Token > " .. tostring(tokenName)
		while true do
			if not tracked or not state or humanoid.Health <= 0 then return end
			if tokenSys.map[entry.ID] ~= info then return true end
			local now = os.clock()
			local sfAnom = state.beesmas26 and ((state.beesmas26.activeAnomalies and state.beesmas26.activeAnomalies.Sunflower) or (state.beesmas26.activeAnomaly and state.beesmas26.activeAnomaly.kind == "Sunflower" and state.beesmas26.activeAnomaly))
			if sfAnom and (now - (sfAnom.lastBurn or 0)) < 0.25 then
				humanoid:Move(Vector3.zero, false)
				return false
			end
			logger.observe(diagnosticLabel, 0.5, entry.Position)
			local rPos = root.Position
			local dx = entry.Position.X - rPos.X
			local dz = entry.Position.Z - rPos.Z
			local d = math.sqrt(dx * dx + dz * dz)
			if d < 4 or now >= info.End then
				tokenSys.remove(entry.ID)
				return true
			end

			if d <= best - 0.25 then
				best = d
				lastProgress = now
			end
			if now - lastProgress >= 0.60 or now - started >= 8 then
				-- Keep the token until it expires. Other targets can be picked right away.
				entry.retryDelay = math.min(3, (entry.retryDelay or 0.5) * 2)
				entry.retryAfter = now + entry.retryDelay
				logger.noteStall(d, entry.retryDelay)
				if logger.hudVisible and logger.hudPush and now >= (tokenSys.nextStallLog or 0) then
					tokenSys.nextStallLog = now + 3
					logger.hudPush("Info", string.format("Token stalled at %.1f studs, retry in %ds", d, entry.retryDelay))
				end
				return false, "token-stalled"
			end

			local flatDir = Vector3.new(dx / d, 0, dz / d)
			if d > 4.5 and (now - lastObsCheck >= 0.08 or (now - lastProgress >= 0.14 and now - lastObsCheck >= 0.04)) then
				lastObsCheck = now
				rp = rp or getTokenRayParams()
				local probeLen = math.min(6.5, d - 0.8)
				local kneeOrigin = Vector3.new(rPos.X, rPos.Y - 1.0, rPos.Z)
				local kneeHit = workspace:Raycast(kneeOrigin, flatDir * probeLen, rp)
				if kneeHit then
					local headOrigin = Vector3.new(rPos.X, rPos.Y + 3.0, rPos.Z)
					local headHit = workspace:Raycast(headOrigin, flatDir * math.min(7.0, d), rp)
					if not headHit then
						-- Low obstacle ahead (planter base, low ledge, sprinkler): hop cleanly over it
						if now - lastObsJump >= 0.65 and humanoid:GetState() == Enum.HumanoidStateType.Running then
							lastObsJump = now
							disableJumpRequests()
						end
						steerDir = nil
					else
						-- Tall obstacle ahead: probe angled whiskers and steer smoothly around the open side
						local bestSideDir, bestScore, bestSide = nil, -1, 0
						local angles = { { 42, 1 }, { -42, -1 }, { 74, 1 }, { -74, -1 } }
						for _, ang in ipairs(angles) do
							local rad = math.rad(ang[1])
							local cs, sn = math.cos(rad), math.sin(rad)
							local wDir = Vector3.new(flatDir.X * cs - flatDir.Z * sn, 0, flatDir.X * sn + flatDir.Z * cs)
							local wHit = workspace:Raycast(kneeOrigin, wDir * 10.5, rp)
							local clearDist = wHit and wHit.Distance or 10.5
							local score = clearDist + (math.abs(ang[1]) < 55 and 1.2 or 0)
							if now < commitUntil and ang[2] == commitSide then
								score += 2.2
							end
							if score > bestScore then
								bestScore = score
								bestSideDir = wDir
								bestSide = ang[2]
							end
						end
						if bestSideDir and bestScore >= 4.0 then
							steerDir = bestSideDir
							steerUntil = now + 0.26
							commitSide = bestSide
							commitUntil = now + 0.55
						elseif now - lastObsJump >= 0.65 and humanoid:GetState() == Enum.HumanoidStateType.Running then
							lastObsJump = now
							disableJumpRequests()
						end
					end
				elseif now >= steerUntil then
					steerDir = nil
				end
			end

			local moveDir = (steerDir and now < steerUntil) and steerDir or flatDir
			humanoid:Move(moveDir, false)
			logger.moveSource("Token", entry.Position)
			RunService.PreRender:Wait()
		end
	end
end
