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
			local deadline = (tracked and tracked.dupeddeadlines and tracked.dupeddeadlines[obj]) or obj:GetAttribute("EndTime")
			if not deadline and tokenFilter and tokenFilter.MatchDupedDeadline then
				deadline = tokenFilter:MatchDupedDeadline(obj)
			end
			if type(deadline) == "number" then
				remaining = deadline - workspace.ServerTime.Value
			elseif waitSecs <= 0 then
				-- Safety fallback if the visible Smiley spawned before the animator hook was installed.
				remaining = math.max(0.05, 13.5 - age)
			end
		end

		if remaining and remaining <= 0 then return false end
		local bufferSecs = math.clamp(tonumber(farm.smileybuffer) or 2.5, 1, 5)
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
		opts = opts or {}
		local best, bestSlack, bestReason
		for key, value in pairs(tracked.dupedsmiley) do
			local obj = type(key) == "number" and value or key
			if obj.Name ~= true and not obj.Parent then continue end
			local pos = obj.Position - Vector3.new(0, 10, 0)
			local field = getFieldAt(pos)
			if (opts.ignorefield and field) or (not opts.ignorefield and field ~= currentField) then continue end
			if opts.avoid and isPathClear(pos, opts.avoid) then continue end
			local ready, slack, reason = tokenSys.smileyReady(obj.Name == true and obj.Start or value, pos, obj)
			if ready then
				if slack == nil then return obj, nil, reason end
				if not best or slack < bestSlack then best, bestSlack, bestReason = obj, slack, reason end
			end
		end
		return best, bestSlack, bestReason
	end

	function tokenSys.pickCollectibleSmiley(opts)
		opts = opts or {}
		if not cfg or not cfg.autofarm or not cfg.autofarm.smileyadaptive then
			return nil
		end
		tokenSys.sweep()
		local fName = currentFieldName or "none"
		local ft = tokenSys.field[fName]
		if not ft then
			return nil
		end
		local now = os.clock()
		local root = getRootPart()
		local rPos = root and root.Position
		local best, bestSlack, bestReason
		for _, bucketName in ipairs({ "priotoken", "priotokenloot", "token" }) do
			local bucket = ft[bucketName]
			if bucket then
				for _, entry in pairs(bucket) do
					if entry.Icon and string.find(entry.Icon, "5877939956", 1, true) then
						if entry.retryAfter and now < entry.retryAfter then continue end
						local pos = entry.Position
						if entry.End and entry.End - now <= 0.15 then continue end
						if rPos and (opts.checkheight or opts.ignorefield) and math.abs(pos.Y - rPos.Y) >= (opts.checkheight and 6 or 9) then continue end
						if opts.avoid and isPathClear(pos, opts.avoid) then continue end
						local ready, slack, reason = tokenSys.smileyReady(entry.Start, pos, entry)
						if ready then
							if slack == nil then return entry, nil, reason end
							if not best or slack < bestSlack then best, bestSlack, bestReason = entry, slack, reason end
						end
					end
				end
			end
		end
		return best, bestSlack, bestReason
	end

	function tokenSys.hasUrgentSmiley(opts)
		if not cfg or not cfg.autofarm or not cfg.autofarm.smileyadaptive or not tracked then
			return false
		end
		opts = opts or {}
		if opts.combo or opts.loot or opts.ignorefield or opts.range or opts.rbc or opts.avoid or opts.petals or opts.nowait then
			return false
		end
		if (cfg.autofarm.farmdupedtokens or opts.dupedtokensquest) and tracked.dupedsmiley and next(tracked.dupedsmiley) ~= nil then
			local obj, slack, reason = tokenSys.pickSmiley(opts)
			if obj and (reason == "expiry" or reason == "wait limit" or (slack ~= nil and slack <= 0.5)) then
				return true
			end
		end
		local cObj, cSlack, cReason = tokenSys.pickCollectibleSmiley(opts)
		if cObj and (cReason == "expiry" or cReason == "wait limit" or (cSlack ~= nil and cSlack <= 0.5)) then
			return true
		end
		return false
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
		local rootPart = getRootPart()
		local vel = rootPart and rootPart.AssemblyLinearVelocity or Vector3.zero
		local vFlat = math.sqrt(vel.X * vel.X + vel.Z * vel.Z)
		local moveDirX, moveDirZ = 0, 0
		if vFlat > 6 then
			moveDirX, moveDirZ = vel.X / vFlat, vel.Z / vFlat
		elseif tokenSys.lastMoveDir then
			moveDirX, moveDirZ = tokenSys.lastMoveDir.X, tokenSys.lastMoveDir.Z
		end
		local hasHeading = (moveDirX ~= 0 or moveDirZ ~= 0)

		-- Momentum & urgency-aware scoring: smoothly prefer forward tokens, penalize 180-deg hairpins unless very close or expiring soon
		local function scoreToken(entry, distSq)
			local dist = math.sqrt(distSq)
			if dist <= 6 then
				return dist
			end
			local sc = dist
			if hasHeading then
				local invD = 1 / dist
				local dot = ((entry.Position.X - root.X) * moveDirX + (entry.Position.Z - root.Z) * moveDirZ) * invD
				local turnWeight = math.min(1, (dist - 6) / 14)
				if dot >= 0 then
					sc -= dot * 3.5 * turnWeight
				else
					sc += (-dot) * 9.5 * turnWeight
				end
			end
			local tokInfo = entry.ID and tokenSys.map[entry.ID]
			if tokInfo and tokInfo.End then
				local rem = tokInfo.End - pickTime
				if rem > 0 and rem < 3.5 then
					sc -= (3.5 - rem) * 2.5
				end
			end
			return sc
		end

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

		-- 1) dropped Sticker / Rainbow tokens (highest priority so rare stickers never despawn) + token links
		local strictRange = xflame or opts.strictRange or (opts.ignorefield and opts.range ~= nil)
		local bestEntry, bestScore
		for _, fieldTable in ipairs(fields) do
			for _, entry in pairs(fieldTable.priotokenloot) do
				if entry.Rainbow and usable(entry, strictRange) then
					if scan then mark(entry, true) end
					local sc = scoreToken(entry, flatDistanceSq(entry.Position, root))
					if not bestEntry or sc < bestScore then
						bestEntry, bestScore = entry, sc
					end
				end
			end
		end

		if bestEntry then
			return bestEntry
		end

		for _, fieldTable in ipairs(fields) do
			for _, entry in pairs(fieldTable.tokenlink) do
				if usable(entry, strictRange) then
					if scan then mark(entry,true) end
					local sc = scoreToken(entry, flatDistanceSq(entry.Position, root))

					if not bestEntry or sc < bestScore then
						bestEntry, bestScore = entry, sc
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
			local qEntry, qScore
			for _, fieldTable in ipairs(fields) do
				for _, bucketName in ipairs({ "priotoken", "priotokenloot", "bufftoken", "treattoken", "token" }) do
					for _, entry in pairs(fieldTable[bucketName]) do
						local iconId = entry.Icon and string.match(entry.Icon, "%d+") or ""
						local isMatch = qMap[iconId]
							or (anyAbility and not TREAT_ICONS[entry.Icon] and (bucketName == "bufftoken" or bucketName == "priotoken" or bucketName == "token"))
						if isMatch and usable(entry, strictRange) then
							if scan then mark(entry, true) end
							local sc = scoreToken(entry, flatDistanceSq(entry.Position, root))
							if not qEntry or sc < qScore then
								qEntry, qScore = entry, sc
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
							local sc = scoreToken(entry, flatDistanceSq(entry.Position, root))

							if not bestEntry or sc < bestScore then
								local buffTile = secureCall(gameApi.BuffTile, entry.Buff)
								local timeLeft = buffTile and buffTile.TimerDur - (os.time() - buffTile.TimerStart) or 0
								local ratio = buffTile and timeLeft / buffTile.TimerDur or 0

								if scan then mark(entry,timeLeft<=4 and true or "buff timer") end
								if timeLeft <= 4 and (not bestEntry or ratio < bestRatio) then
									bestEntry, bestScore, bestRatio = entry, sc, ratio
								end
							end
						end
					end
				end

				for _, entry in pairs(fieldTable.priotokenloot) do
					if usable(entry, strictRange) then
						if scan then mark(entry,true) end
						local sc = scoreToken(entry, flatDistanceSq(entry.Position, root))

						if not bestEntry or sc < bestScore then
							bestEntry, bestScore = entry, sc
						end
					end
				end

				if not loot then
					for _, entry in pairs(fieldTable.priotoken) do
						if usable(entry, strictRange) then
							if scan then mark(entry,true) end
							local sc = scoreToken(entry, flatDistanceSq(entry.Position, root))

							if not bestEntry or sc < bestScore then
								bestEntry, bestScore = entry, sc
							end
						end
					end
				end
			end

			if bestEntry then
				return bestEntry
			end
		end

		-- 3) nearest momentum-aligned regular token
		if scan then scan.stage="regular" end
		local fallbackEntry, fallbackScore, fallbackDistSq
		local qNeedsTreatOrHoney = tokenPriority and tokenPriority.quest and (tokenPriority.quest["1472135114"] or tokenPriority.quest["1952683491"] or tokenPriority.quest["2028574353"])
		local includeTreats = opts.loot2 or qNeedsTreatOrHoney or not (loot or autofarm.ignorehoneytokens)

		local function consider(entry, checkOverlap)
			if usable(entry, true) then
				if checkOverlap and not noOverlap(entry) then
					if scan then mark(entry,"overlap") end
					return
				end
				if scan then mark(entry,true) end
				local dSq = flatDistanceSq(entry.Position, root)
				local sc = scoreToken(entry, dSq)

				if not fallbackEntry or sc < fallbackScore then
					fallbackEntry, fallbackScore, fallbackDistSq = entry, sc, dSq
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
			return nil, { d = math.sqrt(fallbackDistSq), v = fallbackEntry }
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
		if m[8] and not (state and state.isMaterialBoostMet and state.isMaterialBoostMet()) then
			status("Waiting for Wanted Boost")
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
					local srcStr=buffs.formatSources and buffs.formatSources(k) or ""
					if srcStr~="" then
						value=(value~="" and (value.." ") or "").."["..srcStr.."]"
					end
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

	local function getTokenRayParams(root)
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.RespectCanCollide = true
		if root then
			pcall(function()
				rp.CollisionGroup = root.CollisionGroup
			end)
		end
		local ex = {}
		local playersSvc = getService("Players")
		if playersSvc then
			for _, pl in ipairs(playersSvc:GetPlayers()) do
				if pl.Character then
					table.insert(ex, pl.Character)
				end
			end
		elseif localPlayer and localPlayer.Character then
			table.insert(ex, localPlayer.Character)
		end
		for _, fname in ipairs({ "Collectibles", "Particles", "Monsters", "Balloons", "Bees", "Cubs", "FlowerZones", "Flowers", "NPCs", "HiveComboBorders", "PlayerFlames", "PlayerRunes" }) do
			local f = workspace:FindFirstChild(fname)
			if f then table.insert(ex, f) end
		end
		rp.FilterDescendantsInstances = ex
		return rp
	end

	-- Shared proactive obstacle-aware steering helper for smooth 60Hz PreRender movement (Tokens, Bubbles, Flames, Lobs, etc.)
	function tokenSys.newSteerState()
		return {
			lastObsCheck = 0,
			lastObsJump = 0,
			steerDir = nil,
			steerUntil = 0,
			commitSide = 0,
			commitUntil = 0,
			rp = nil,
		}
	end

	function tokenSys.steerStep(root, humanoid, targetPos, st, stalledFast)
		local rPos = root.Position
		local dx = targetPos.X - rPos.X
		local dz = targetPos.Z - rPos.Z
		local d = math.sqrt(dx * dx + dz * dz)
		if d < 0.05 then
			return d, Vector3.zero
		end
		local now = os.clock()
		local flatDir = Vector3.new(dx / d, 0, dz / d)
		if d > 4.5 and (now - st.lastObsCheck >= 0.08 or (stalledFast and now - st.lastObsCheck >= 0.04)) then
			st.lastObsCheck = now
			if not st.rp or (now - (st.rpAt or 0) >= 2.0) then
				st.rp = getTokenRayParams(root)
				st.rpAt = now
			end
			local probeLen = math.min(5.5, d - 0.8)
			-- Waist-height probe (rPos.Y - 0.35) + near-vertical normal check ignores walkable slopes, curbs & sprinkler bases
			local waistOrigin = Vector3.new(rPos.X, rPos.Y - 0.35, rPos.Z)
			local waistHit = workspace:Raycast(waistOrigin, flatDir * probeLen, st.rp)
			if waistHit and math.abs(waistHit.Normal.Y) < 0.38 then
				local headOrigin = Vector3.new(rPos.X, rPos.Y + 3.0, rPos.Z)
				local headHit = workspace:Raycast(headOrigin, flatDir * math.min(6.5, d), st.rp)
				if not headHit then
					if waistHit.Distance <= 3.6 and now - st.lastObsJump >= 1.1 and humanoid:GetState() == Enum.HumanoidStateType.Running then
						st.lastObsJump = now
						disableJumpRequests()
					end
					st.steerDir = nil
				else
					local bestSideDir, bestScore, bestSide = nil, -1, 0
					local angles = { { 42, 1 }, { -42, -1 }, { 74, 1 }, { -74, -1 } }
					for _, ang in ipairs(angles) do
						local rad = math.rad(ang[1])
						local cs, sn = math.cos(rad), math.sin(rad)
						local wDir = Vector3.new(flatDir.X * cs - flatDir.Z * sn, 0, flatDir.X * sn + flatDir.Z * cs)
						local wHit = workspace:Raycast(waistOrigin, wDir * 10.5, st.rp)
						local clearDist = wHit and wHit.Distance or 10.5
						local score = clearDist + (math.abs(ang[1]) < 55 and 1.2 or 0)
						if now < st.commitUntil and ang[2] == st.commitSide then
							score += 2.2
						end
						if score > bestScore then
							bestScore = score
							bestSideDir = wDir
							bestSide = ang[2]
						end
					end
					if bestSideDir and bestScore >= 4.0 then
						st.steerDir = bestSideDir
						st.steerUntil = now + 0.26
						st.commitSide = bestSide
						st.commitUntil = now + 0.55
					elseif stalledFast and now - st.lastObsJump >= 1.1 and humanoid:GetState() == Enum.HumanoidStateType.Running then
						st.lastObsJump = now
						disableJumpRequests()
					end
				end
			elseif now >= st.steerUntil then
				st.steerDir = nil
			end
		end

		local moveDir = (st.steerDir and now < st.steerUntil) and st.steerDir or flatDir
		tokenSys.lastMoveDir = moveDir
		humanoid:Move(moveDir, false)
		return d, moveDir
	end

	-- Fast check: has an urgent Token Link or Quest Priority Token spawned on the current field?
	function tokenSys.hasUrgentLinkOrQuest(opts)
		local fName = currentFieldName or "none"
		local ft = tokenSys.field[fName]
		if not ft then
			return false
		end
		local now = os.clock()
		for _, entry in pairs(ft.tokenlink) do
			if (not entry.retryAfter or now >= entry.retryAfter) and (not entry.End or entry.End > now + 0.6) then
				return true
			end
		end
		if not (opts and opts.ignoreprio) and tokenPriority and tokenPriority.quest and next(tokenPriority.quest) ~= nil then
			local qMap = tokenPriority.quest
			for _, bucketName in ipairs({ "priotoken", "priotokenloot", "bufftoken", "treattoken", "token" }) do
				for _, entry in pairs(ft[bucketName]) do
					if (not entry.retryAfter or now >= entry.retryAfter) and (not entry.End or entry.End > now + 0.6) then
						local iconId = entry.Icon and string.match(entry.Icon, "%d+") or ""
						if qMap[iconId] then
							return true
						end
					end
				end
			end
		end
		return false
	end

	-- MechsquitoShot / MegaMechsquitoShot + RBC/field hazard live danger check, avoid-map merge, and active Walk sidestep
	local function resolveAvoidPos(ak)
		if typeof(ak) == "Vector3" then
			return ak
		elseif type(ak) == "table" then
			return ak.Position
		elseif typeof(ak) == "Instance" then
			if ak:IsA("BasePart") then
				return ak.Position
			end
			local pl = ak:FindFirstChild("Plane")
			if pl and pl:IsA("BasePart") then
				return pl.Position
			end
		end
		return nil
	end

	function tokenSys.isInMechshotDanger(rPos, extraAvoid)
		if not rPos then
			return false, nil, nil
		end
		local nowC = os.clock()
		local worstShot, worstRatio, worstKind = nil, math.huge, nil
		if tracked and tracked.mechshots and next(tracked.mechshots) ~= nil then
			for shot in pairs(tracked.mechshots) do
				if type(shot) ~= "table" or not shot.Pos or nowC >= (shot.ExpireAt or 0) then
					tracked.mechshots[shot] = nil
				else
					local dy = math.abs(rPos.Y - shot.Pos.Y)
					if dy <= 18 then
						local dx = rPos.X - shot.Pos.X
						local dz = rPos.Z - shot.Pos.Z
						local rad = shot.Radius or 12
						local dSq = dx * dx + dz * dz
						if dSq < rad * rad then
							local ratio = math.sqrt(dSq) / rad
							if ratio < worstRatio then
								worstRatio = ratio
								worstShot = shot
								worstKind = "MechsquitoShot"
							end
						end
					end
				end
			end
		end
		if worstShot then
			return true, worstShot, worstKind
		end
		if type(extraAvoid) == "table" and next(extraAvoid) ~= nil then
			for ak, ar in pairs(extraAvoid) do
				local aPos = resolveAvoidPos(ak)
				if aPos and math.abs(rPos.Y - aPos.Y) <= 16 then
					local fullRad = (type(ar) == "number" and ar > 100) and 24 or (tonumber(ar) or 15)
					local trigRad = fullRad * 0.85
					local dx = rPos.X - aPos.X
					local dz = rPos.Z - aPos.Z
					local dSq = dx * dx + dz * dz
					if dSq < trigRad * trigRad then
						local ratio = math.sqrt(dSq) / trigRad
						if ratio < worstRatio then
							worstRatio = ratio
							worstShot = { Pos = aPos, Radius = fullRad }
							worstKind = "Hazard"
						end
					end
				end
			end
		end
		return worstShot ~= nil, worstShot, worstKind
	end

	function tokenSys.mergeMechshotsAvoid(baseAvoid)
		if not tracked or not tracked.mechshots or next(tracked.mechshots) == nil then
			return baseAvoid
		end
		local nowC = os.clock()
		local root = getRootPart()
		local rPos = root and root.Position
		local merged = nil
		for shot in pairs(tracked.mechshots) do
			if type(shot) ~= "table" or not shot.Pos or nowC >= (shot.ExpireAt or 0) then
				tracked.mechshots[shot] = nil
			elseif not rPos or ((rPos.X - shot.Pos.X) ^ 2 + (rPos.Z - shot.Pos.Z) ^ 2) <= 8100 then
				if not merged then
					merged = {}
					if type(baseAvoid) == "table" then
						for k, v in pairs(baseAvoid) do
							merged[k] = v
						end
					end
				end
				merged[shot.Pos] = shot.Radius or 12
			end
		end
		return merged or baseAvoid
	end

	function tokenSys.dodgeMechshots(opts)
		local root = getRootPart()
		local hum = getHumanoid()
		if not root or not hum or hum.Health <= 0 then
			return false
		end
		local extraAvoid = opts and opts.avoid or nil
		local inDanger = tokenSys.isInMechshotDanger(root.Position, extraAvoid)
		if not inDanger then
			return false
		end

		local startClock = os.clock()
		local dodgeDeadline = startClock + 0.85
		local useFieldBounds = (not (opts and opts.ignorefield)) and currentField ~= nil and position ~= nil and vector ~= nil
		local minX, maxX, minZ, maxZ
		if useFieldBounds then
			local hx = math.max(3, vector.X * 0.5 - 4)
			local hz = math.max(3, vector.Z * 0.5 - 4)
			minX, maxX = position.X - hx, position.X + hx
			minZ, maxZ = position.Z - hz, position.Z + hz
		end

		local function pickEscapePoint(rPos, primaryThreat, avoidTbl)
			local vel = root.AssemblyLinearVelocity
			local vx, vz = vel.X, vel.Z
			local vLen = math.sqrt(vx * vx + vz * vz)
			local hasVel = vLen > 6
			if hasVel then
				vx, vz = vx / vLen, vz / vLen
			end

			local awayX = rPos.X - primaryThreat.Pos.X
			local awayZ = rPos.Z - primaryThreat.Pos.Z
			local awayLen = math.sqrt(awayX * awayX + awayZ * awayZ)
			local baseAngle = awayLen > 0.5 and math.atan2(awayZ, awayX) or (hasVel and math.atan2(vz, vx) or 0)

			local bestPos, bestScore = nil, -math.huge
			local nowC = os.clock()
			local baseRad = primaryThreat.Radius or 12
			local stepDists = { baseRad + 4, baseRad + 11 }

			for _, dist in ipairs(stepDists) do
				for i = 0, 15 do
					local ang = baseAngle + (i * math.pi * 2 / 16)
					local cx = rPos.X + math.cos(ang) * dist
					local cz = rPos.Z + math.sin(ang) * dist
					if useFieldBounds then
						cx = math.clamp(cx, minX, maxX)
						cz = math.clamp(cz, minZ, maxZ)
					end
					local stepDx, stepDz = cx - rPos.X, cz - rPos.Z
					local stepD = math.sqrt(stepDx * stepDx + stepDz * stepDz)
					if stepD >= 3 then
						local minClear = math.huge
						local insideAny = false
						if tracked and tracked.mechshots then
							for shot in pairs(tracked.mechshots) do
								if type(shot) == "table" and shot.Pos and nowC < (shot.ExpireAt or 0) then
									local sdx, sdz = cx - shot.Pos.X, cz - shot.Pos.Z
									local clear = math.sqrt(sdx * sdx + sdz * sdz) - (shot.Radius or 12)
									if clear < minClear then
										minClear = clear
									end
									if clear < 1.5 then
										insideAny = true
									end
								end
							end
						end
						local avoidPenalty = 0
						if type(avoidTbl) == "table" then
							for ak, ar in pairs(avoidTbl) do
								local aPos = resolveAvoidPos(ak)
								if aPos then
									local rad = (type(ar) == "number" and ar > 100) and 24 or (tonumber(ar) or 15)
									local ad = math.sqrt((cx - aPos.X) ^ 2 + (cz - aPos.Z) ^ 2)
									local clear = ad - rad
									if clear < minClear then
										minClear = clear
									end
									if ad < rad then
										insideAny = true
										avoidPenalty += (rad - ad) * 6
									end
								end
							end
						end
						local centerPull = 0
						if useFieldBounds then
							local cd = math.sqrt((cx - position.X) ^ 2 + (cz - position.Z) ^ 2)
							centerPull = -cd * 0.14
						end
						local momBonus = hasVel and (((stepDx / stepD) * vx + (stepDz / stepD) * vz) * 5.0) or 0
						local score = (insideAny and -500 or 100) + math.min(minClear, 18) * 8 - stepD * 0.4 + momBonus + centerPull - avoidPenalty
						if score > bestScore then
							bestScore = score
							bestPos = Vector3.new(cx, rPos.Y, cz)
						end
					end
				end
			end
			return bestPos
		end

		local lastGoal = nil
		local lastSent = 0
		while os.clock() < dodgeDeadline do
			if not tracked or not state or state.stop or hum.Health <= 0 then
				break
			end
			local rPos = root.Position
			local stillDanger, curThreat, curKind = tokenSys.isInMechshotDanger(rPos, extraAvoid)
			if not stillDanger then
				break
			end
			local nowC = os.clock()
			if not lastGoal or (nowC - lastSent >= 0.08) then
				local esc = pickEscapePoint(rPos, curThreat, extraAvoid)
				if esc then
					lastGoal = esc
					lastSent = nowC
					hum:MoveTo(esc)
					logger.observe("Dodge > " .. tostring(curKind or "Hazard"), 0.35, esc)
					logger.moveSource("Dodge", esc, extraAvoid)
				end
			end
			RunService.PreRender:Wait()
		end
		return true
	end

	-- Fast check during continuous token chaining: should we yield back to autofarmLoop for conversion, urgent targets, or mob dodge?
	local function shouldYieldChain(opts, now, chainStart, chainedCount, rPos)
		if state.stop or state.fasttween or state.break1 then
			return true
		end
		if tokenSys.isInMechshotDanger(rPos, opts and opts.avoid) then
			return true
		end
		if chainedCount >= 8 or (now - chainStart) >= 0.85 then
			return true
		end
		-- Bag full check (yield immediately to convert)
		if cfg.convert and cfg.convert.convertHoney and localPlayer and localPlayer.CoreStats then
			local cap = localPlayer.CoreStats.Capacity.Value
			if cap > 0 and (localPlayer.CoreStats.Pollen.Value / cap * 100) >= (cfg.convert.convertAt or 100) then
				return true
			end
		end
		-- Stay inside target field when not doing off-field loot
		if not opts.ignorefield and currentField and getFieldAt(rPos) ~= currentField then
			return true
		end
		-- Yield for aggro mobs on current field
		if cfg.combat and cfg.combat.avoidmobs and not opts.avoid and tracked.mobs and next(tracked.mobs) ~= nil then
			for m in pairs(tracked.mobs) do
				local tgt = m and m.Parent and m:FindFirstChild("Target")
				if tgt and tgt.Value and tgt.Value.Name == localPlayer.Name then
					local hrp = m:FindFirstChild("HumanoidRootPart")
					if hrp and (hrp.Position - rPos).Magnitude <= 55 then
						return true
					end
				end
			end
		end
		-- Yield when urgent special field mechanics appear (Showers, Precise, Petals, Lobs, Combo Coconuts, Smiley, Aphids)
		if not opts.loot then
			local af = cfg.autofarm
			if af.farmshowers and tracked.showers and next(tracked.showers) ~= nil then return true end
			if af.farmcombococonuts and tracked.combococonuts and next(tracked.combococonuts) ~= nil then return true end
			if (af.farmprecise or af.farmprecisemark or (cfg.convert and cfg.convert.standInPrecise))
				and ((tracked.precise and next(tracked.precise) ~= nil) or (tracked.precise2 and next(tracked.precise2) ~= nil)) then
				return true
			end
			if (af.farmblooms or af.farmpetals or opts.petals) and tracked.petals and next(tracked.petals) ~= nil then return true end
			if af.farmlobs and tracked.lobs and next(tracked.lobs) ~= nil then return true end
			if af.farmcoconuts and tracked.coconuts and next(tracked.coconuts) ~= nil then return true end
			if tokenSys.hasUrgentSmiley(opts) then return true end
			if (af.farmdupedtokens or opts.dupedtokensquest) and tracked.dupedsmiley and next(tracked.dupedsmiley) ~= nil and tokenSys.pickSmiley(opts) ~= nil then return true end
			if cfg.combat and cfg.combat.killAphid and tracked.aphids and next(tracked.aphids) ~= nil then return true end
		end
		return false
	end

	local CAT_LABELS = {
		tokenlink = "Link",
		priotoken = "Priority",
		priotokenloot = "Loot",
		treattoken = "Treat",
		bufftoken = "Buff",
		token = "Normal",
	}

	local function getTokenName(entry, info)
		if not entry then
			return "-"
		end
		if entry.Buff then
			return entry.Buff
		end
		local iconId = entry.Icon and string.match(entry.Icon, "%d+") or ""
		if iconId ~= "" and tokenPriority and tokenPriority.names and tokenPriority.names[iconId] then
			return tokenPriority.names[iconId]
		end
		if entry.Rainbow then
			return "Rainbow"
		end
		local cat = info and info.cat1 or nil
		if cat and CAT_LABELS[cat] then
			return CAT_LABELS[cat]
		end
		return iconId ~= "" and ("#" .. iconId) or "Token"
	end

	tokenSys.getTokenName = getTokenName

	local function getTokenLabel(entry, info)
		local name = getTokenName(entry, info)
		if entry.QuestBoost then
			return "Token > Q:" .. tostring(name)
		end
		local cat = info and info.cat1 or nil
		if cat == "tokenlink" then
			return "Token > Link"
		elseif cat == "priotoken" or cat == "priotokenloot" then
			return "Token > Prio:" .. tostring(name)
		end
		return "Token > " .. tostring(name)
	end

	-- Live debug summary of active/nearby Priority Tokens on the current field (for Activity HUD)
	function tokenSys.getPriorityDebug(fieldName)
		local now = os.clock()
		local cur = tokenSys.currentTarget
		if cur and cur.entry and cur.info and tokenSys.map[cur.entry.ID] == cur.info then
			local cat = cur.info.cat1
			if cur.entry.QuestBoost or cat == "tokenlink" or cat == "priotoken" or cat == "priotokenloot" or cur.entry.Rainbow then
				local tag = cur.entry.QuestBoost and "Q:" or (cat == "tokenlink" and "" or "")
				return tag .. getTokenName(cur.entry, cur.info) .. " *"
			end
		end

		local ft = tokenSys.field[fieldName or currentFieldName or "none"]
		if not ft then
			return "-"
		end
		local found = {}
		local seen = {}
		local total = 0
		local function addBucket(bucket, prefix)
			if not bucket then return end
			for _, entry in pairs(bucket) do
				local info = entry.ID and tokenSys.map[entry.ID]
				if info and info.End > now and (not entry.retryAfter or now >= entry.retryAfter) then
					total += 1
					local label = (prefix or "") .. getTokenName(entry, info)
					if not seen[label] then
						seen[label] = true
						if #found < 3 then
							table.insert(found, label)
						end
					end
				end
			end
		end
		addBucket(ft.tokenlink, "")
		addBucket(ft.priotokenloot, "")
		addBucket(ft.priotoken, "")

		-- Also list quest-boosted tokens on field if active
		if tokenPriority and tokenPriority.quest and next(tokenPriority.quest) ~= nil then
			local qMap = tokenPriority.quest
			for _, bName in ipairs({ "bufftoken", "treattoken", "token" }) do
				for _, entry in pairs(ft[bName]) do
					local info = entry.ID and tokenSys.map[entry.ID]
					if info and info.End > now then
						local iconId = entry.Icon and string.match(entry.Icon, "%d+") or ""
						if qMap[iconId] then
							total += 1
							local label = "Q:" .. getTokenName(entry, info)
							if not seen[label] then
								seen[label] = true
								if #found < 3 then
									table.insert(found, label)
								end
							end
						end
					end
				end
			end
		end

		if #found == 0 then
			return "-"
		end
		local extra = total - #found
		return table.concat(found, ", ") .. (extra > 0 and (" +" .. extra) or "")
	end

	-- Measure progress towards this token and seamlessly chain consecutive tokens inside PreRender with zero brake gaps.
	function tokenSys.collect(entry, opts)
		local humanoid = getHumanoid()
		local root = getRootPart()
		local info = tokenSys.map[entry.ID]
		if not info then return true end
		local chainStart = os.clock()
		local chainedCount = 0
		local canChain = type(opts) == "table" and not opts.noChain
		local started = chainStart
		local lastProgress = chainStart
		local best = math.huge
		local steerState = tokenSys.newSteerState()
		local lastSmileyCheck = chainStart
		local diagnosticLabel = getTokenLabel(entry, info)
		tokenSys.currentTarget = { entry = entry, info = info }

		local function tryChainNext(now, rPos)
			if not canChain then
				return false
			end
			chainedCount += 1
			if shouldYieldChain(opts, now, chainStart, chainedCount, rPos) then
				return false
			end
			local nextBest, nextFallback = tokenSys.pick(opts)
			local nextEntry = nextBest
			if not nextEntry and nextFallback then
				-- Only chain into regular fallback tokens when no priority field objects (Cloud/Fuzz/Bubble/Flame) are waiting
				local af = cfg.autofarm
				local hasFieldObj = not opts.loot and (
					(af.farmfuzzbombs and tracked.fuzzbombs and next(tracked.fuzzbombs) ~= nil)
					or (af.farmbubbles and tracked.bubbles and next(tracked.bubbles) ~= nil)
					or (af.farmfires and tracked.flames and next(tracked.flames) ~= nil)
					or (af.farmclouds and tracked.clouds and next(tracked.clouds) ~= nil and (buffs.Cloud and buffs.Cloud.Size.Y.Scale or 0) < 0.25)
				)
				if not hasFieldObj then
					nextEntry = nextFallback.v
				end
			end
			if nextEntry and nextEntry.ID and tokenSys.map[nextEntry.ID] then
				entry = nextEntry
				info = tokenSys.map[entry.ID]
				started = now
				lastProgress = now
				best = math.huge
				diagnosticLabel = getTokenLabel(entry, info)
				tokenSys.currentTarget = { entry = entry, info = info }
				return true
			end
			return false
		end

		while true do
			if not tracked or not state or humanoid.Health <= 0 then tokenSys.currentTarget = nil return end
			local now = os.clock()
			local rPos = root.Position

			if tokenSys.isInMechshotDanger(rPos, opts and opts.avoid) then
				tokenSys.currentTarget = nil
				return false, "mechshot-dodge"
			end

			if tokenSys.map[entry.ID] ~= info then
				if tryChainNext(now, rPos) then
					-- Immediately steer toward chained token in the exact same PreRender frame (zero micro-brake!)
				else
					tokenSys.currentTarget = nil
					return true
				end
			end

			local sfAnom = state.beesmas26 and ((state.beesmas26.activeAnomalies and state.beesmas26.activeAnomalies.Sunflower) or (state.beesmas26.activeAnomaly and state.beesmas26.activeAnomaly.kind == "Sunflower" and state.beesmas26.activeAnomaly))
			if sfAnom and (now - (sfAnom.lastBurn or 0)) < 0.25 then
				humanoid:Move(Vector3.zero, false)
				tokenSys.currentTarget = nil
				return false
			end

			logger.observe(diagnosticLabel, 0.5, entry.Position)
			local dx = entry.Position.X - rPos.X
			local dz = entry.Position.Z - rPos.Z
			local d = math.sqrt(dx * dx + dz * dz)
			local pickRadius = math.clamp(4.0 + (humanoid.WalkSpeed - 35) * 0.025, 4.0, 4.75)

			if d < pickRadius or now >= info.End then
				tokenSys.remove(entry.ID)
				if tryChainNext(now, rPos) then
					dx = entry.Position.X - rPos.X
					dz = entry.Position.Z - rPos.Z
					d = math.sqrt(dx * dx + dz * dz)
					logger.observe(diagnosticLabel, 0.5, entry.Position)
				else
					tokenSys.currentTarget = nil
					return true
				end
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
				tokenSys.currentTarget = nil
				return false, "token-stalled"
			end

			if now - lastSmileyCheck >= 0.14 then
				lastSmileyCheck = now
				if not (entry.Icon and string.find(entry.Icon, "5877939956", 1, true)) and tokenSys.hasUrgentSmiley(opts) then
					tokenSys.currentTarget = nil
					return false
				end
			end

			tokenSys.steerStep(root, humanoid, entry.Position, steerState, (now - lastProgress) >= 0.14)
			logger.moveSource("Token", entry.Position)
			RunService.PreRender:Wait()
		end
	end
end
