		do
			local lobFarm = {}
			state.lobFarm = lobFarm

			local function getLobMeta(k, isFx)
				if isFx then
					return k.Icon, k.IsItem == true
				end
				if typeof(k) == "Instance" and k:IsA("BasePart") then
					local dec = k:FindFirstChild("FrontDecal") or k:FindFirstChild("BackDecal")
					if dec and dec:IsA("Decal") and type(dec.Texture) == "string" then
						return string.match(dec.Texture, "%d+"), false
					end
				end
				return nil, false
			end

			function lobFarm.isPriority(iconId, isItem)
				if not tokenPriority then
					return false
				end
				if iconId and ((tokenPriority.autofarm and tokenPriority.autofarm[iconId]) or (tokenPriority.sprout and tokenPriority.sprout[iconId])) then
					return true
				end
				if isItem and tokenPriority.lobPriority and tokenPriority.lobPriority["__ITEM__"] then
					return true
				end
				return false
			end

			function lobFarm.isAllowed(iconId, isItem, opts)
				local allow = tokenPriority and tokenPriority.lobs
				if not allow then
					return true
				end
				if opts and opts.loot and isItem then
					return true
				end
				if isItem and allow["__ITEM__"] then
					return true
				end
				if iconId and allow[iconId] then
					return true
				end
				local known = tokenPriority.lobKnown
				if (not iconId or not (known and known[iconId])) and allow["__OTHER__"] then
					return true
				end
				return false
			end

			function lobFarm.pickLob(opts, tier)
				if not tracked or not tracked.lobs then
					return nil
				end
				local nowC = os.clock()
				local ws = math.max(16, getHumanoid().WalkSpeed)
				local hasFxOnField = false
				local hasDiscOnField = false
				local validList = {}

				for k, meta in pairs(tracked.lobs) do
					local isFx = type(k) == "table" and k.Name == true
					local alive = isFx and (not k.Expires or nowC < k.Expires) or (not isFx and k and k.Parent ~= nil)
					local startT = isFx and k.Start or (type(meta) == "table" and meta.start or nowC)
					if not alive or nowC - startT > 8 then
						tracked.lobs[k] = nil
					else
						local pos = k.Position
						local okField = (opts.ignorefield and getFieldAt(pos) ~= nil) or (not opts.ignorefield and getFieldAt(pos) == currentField)
						if okField and (not opts.avoid or not isPathClear(pos, opts.avoid)) then
							local iconId, isItem = getLobMeta(k, isFx)
							if lobFarm.isAllowed(iconId, isItem, opts) then
								local isPrio = lobFarm.isPriority(iconId, isItem)
								if (tier ~= "priority" or isPrio) and (tier ~= "normal" or not isPrio or opts.ignoreprio) then
									local kind = isFx and "fx" or (type(meta) == "table" and meta.kind or "disc")
									if kind == "fx" then
										hasFxOnField = true
									elseif kind == "disc" then
										hasDiscOnField = true
									end
									table.insert(validList, {
										target = k,
										pos = pos,
										kind = kind,
										isPrio = isPrio,
										isItem = isItem,
										startT = startT,
										expires = isFx and k.Expires or (startT + 2.6),
									})
								end
							end
						end
					end
				end

				local bestTarget, bestScore = nil, math.huge
				for _, item in ipairs(validList) do
					-- Prefer exact FX Goal landing spot over moving mid-air ShadowDisc; fall back to disc if no FX lob on field
					if hasFxOnField and item.kind ~= "fx" then
						continue
					elseif not hasFxOnField and hasDiscOnField and item.kind ~= "disc" then
						continue
					end
					local dist = distanceTo(item.pos, true)
					local walkTime = dist / ws
					local remaining = math.max(0.25, item.expires - nowC)
					if walkTime <= remaining + 0.65 then
						local prioBonus = item.isPrio and -10 or (item.isItem and -3 or 0)
						local kindPenalty = item.kind == "fx" and 0 or (item.kind == "disc" and 0.25 or 0.45)
						local score = prioBonus + walkTime + kindPenalty
						if score < bestScore then
							bestScore = score
							bestTarget = item.target
						end
					end
				end
				return bestTarget
			end

			function lobFarm.collectLob(targetObject)
				if not targetObject then
					return false
				end
				local isFx = type(targetObject) == "table" and targetObject.Name == true
				local startC = os.clock()
				local steerState = tokenSys and tokenSys.newSteerState and tokenSys.newSteerState() or nil
				local bestD = math.huge
				local lastProgress = startC
				while true do
					if state.stop then
						return false
					end
					local nowC = os.clock()
					local alive = isFx and (tracked.lobs[targetObject] ~= nil and (not targetObject.Expires or nowC < targetObject.Expires))
						or (not isFx and targetObject.Parent ~= nil)
					if not alive then
						break
					end
					if nowC - startC > 3.5 then
						if isFx then
							tracked.lobs[targetObject] = nil
						end
						break
					end
					local root = getRootPart()
					local hum = getHumanoid()
					if not root or not hum or hum.Health == 0 then
						return false
					end
					local pos = targetObject.Position
					local horizDist = Vector3.new(pos.X - root.Position.X, 0, pos.Z - root.Position.Z).Magnitude
					if horizDist <= bestD - 0.25 then
						bestD = horizDist
						lastProgress = nowC
					end
					if horizDist > 3.0 then
						if horizDist > 6 and nowC - lastProgress >= 0.90 then
							break
						end
						if tokenSys and tokenSys.steerStep and steerState then
							tokenSys.steerStep(root, hum, pos, steerState, (nowC - lastProgress) >= 0.16)
						else
							hum:MoveTo(Vector3.new(pos.X, root.Position.Y, pos.Z))
						end
						logger.moveSource("Lob", Vector3.new(pos.X, root.Position.Y, pos.Z))
					else
						hum:Move(Vector3.zero, false)
					end
					if not RunService.PreRender:Wait() then
						return false
					end
				end
				return true
			end

			if state.beesmas26 then
				state.beesmas26.pickLob = lobFarm.pickLob
				state.beesmas26.collectLob = lobFarm.collectLob
			end
		end
