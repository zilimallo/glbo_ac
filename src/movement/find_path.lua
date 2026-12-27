local findPathPlayersSvc = game:GetService("Players")
local findPathExcludeNames = {
	"Bees", "NPCBees", "Collectibles", "Particles", "Monsters", "FEMonsters",
	"Happenings", "FlowerZones", "Flowers", "Balloons", "Indicators",
	"PlayerFlames", "PlayerRunes", "PlayerRuneTimers", "HiddenStickers",
	"PublicStickers", "Stickers", "TreasureCollectibles", "Sprouts",
	"FlyingEntities", "Planters", "Pollen", "Clouds",
	"GlitchParticlesFolder", "GhostPlayerParts", "HiveComboBorders",
}

local function isBlockedStartNode(pos)
	local list = state and state.blockedNavNodes
	if type(list) ~= "table" or #list == 0 then
		return false
	end
	local nowC = os.clock()
	for i = #list, 1, -1 do
		local e = list[i]
		if nowC >= e.untilT then
			table.remove(list, i)
		elseif (pos - e.pos).Magnitude <= 10 then
			return true
		end
	end
	return false
end

local NIGHT_MM_POS = Vector3.new(-17.5, 306.5, -270)

local function isNightMemoryTarget(to)
	return typeof(to) == "Vector3" and (to - NIGHT_MM_POS).Magnitude <= 28
end

local function findPath(from, to, useCannon, nodes, links, noGlide, legacyNight)
	local nodePositions = nodes or pathNodes
	local nodeLinks = links or pathLinks
	local isNight = legacyNight == true or isNightMemoryTarget(to)
	if isNight then
		noGlide = true
	end
	local startNode = nil
	local startScore = math.huge
	local fallbackNode12, fallbackScore12 = nil, math.huge
	local fallbackNodeAny, fallbackScoreAny = nil, math.huge
	local goalNode = nil
	local huge2 = math.huge

	local raycastParams = RaycastParams.new()
	if isNight then
		-- Legacy main.lua raycast for Night Memory Match: avoids thin night Moon Platforms clipping startNode LOS
		local includeList = {}
		if workspace:FindFirstChild("Map") then
			table.insert(includeList, workspace.Map)
		end
		if workspace:FindFirstChild("Gates") then
			table.insert(includeList, workspace.Gates)
		end
		local lb = workspace:FindFirstChild("Leaderboards")
		if lb then
			table.insert(includeList, lb)
		end
		raycastParams.FilterDescendantsInstances = includeList
		raycastParams.FilterType = Enum.RaycastFilterType.Include
	else
		-- Exclude only characters & non-wall dynamic folders with RespectCanCollide=true so Blue HQ walls, Cave, Shops, Gift Boxes, Snowmen, and locked Gates ALL block properly
		local exclude = {}
		for _, pl in ipairs(findPathPlayersSvc:GetPlayers()) do
			if pl.Character then
				table.insert(exclude, pl.Character)
			end
		end
		for _, folderName in ipairs(findPathExcludeNames) do
			local f = workspace:FindFirstChild(folderName)
			if f then
				table.insert(exclude, f)
			end
		end
		raycastParams.FilterDescendantsInstances = exclude
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		pcall(function()
			raycastParams.RespectCanCollide = true
		end)
	end

	for k, nodePosition in pairs(nodePositions) do
		local magnitude = (from - nodePosition).magnitude
		local magnitude2 = (to - nodePosition).magnitude

		if isNight then
			if magnitude < startScore and magnitude < 100 and not workspace:Raycast(from, nodePosition - from, raycastParams) then
				startScore = magnitude
				startNode = k
			end
		elseif magnitude < 100 then
			local dy = nodePosition.Y - from.Y
			local targetPt = nodePosition + Vector3.new(0, 1.5, 0)
			local clear = not workspace:Raycast(from, targetPt - from, raycastParams)
			if clear then
				-- Prefer level or drop-down nodes over upward climbs; strictly avoid unreachable upper-tier roof nodes (dy > 6.5)
				local score = magnitude + (dy > 2 and dy * 4.5 or 0)
				if dy <= 6.5 and not isBlockedStartNode(nodePosition) then
					if score < startScore then
						startScore = score
						startNode = k
					end
				elseif dy <= 12 then
					if score < fallbackScore12 then
						fallbackScore12 = score
						fallbackNode12 = k
					end
				else
					if magnitude < fallbackScoreAny then
						fallbackScoreAny = magnitude
						fallbackNodeAny = k
					end
				end
			end
		end

		if magnitude2 < huge2 then
			huge2 = magnitude2
			goalNode = k
		end
	end

	startNode = startNode or fallbackNode12 or fallbackNodeAny
	if not startNode or not goalNode then
		return
	end
	local glideTool = (not noGlide and cfg and cfg.vars and cfg.vars.glidershortcuts and state and state.gliderNav and state.gliderNav.getTool) and state.gliderNav.getTool() or nil
	local walkSpd = glideTool and math.max(18, getHumanoid().WalkSpeed) or 28
	local hScale = glideTool and math.min(1, walkSpd / glideTool.speed) or 1
	local magnitude = (to - from).magnitude * hScale
	local goalPosition = nodePositions[goalNode]
	local openSet = { [startNode] = { 0, magnitude, magnitude } }
	local closedSet = {}
	local cameFrom = {}
	local huge3 = math.huge

	while true do
		local currentNode = nil
		local currentG = nil
		local currentH = nil
		local huge4 = math.huge

		for k, openEntry in pairs(openSet) do
			local entryG = openEntry[1]
			local entryH = openEntry[2]
			local entryF = openEntry[3]

			if entryF < huge4 then
				currentNode = k
				currentG = entryG
				currentH = entryH
				huge4 = entryF
			end
		end

		if not currentNode then
			return
		end

		if currentH < huge3 then
			huge3 = currentH
		end

		openSet[currentNode] = nil
		closedSet[currentNode] = true
		if currentNode == goalNode then
			break
		end
		local currentPosition = nodePositions[currentNode]

		for k, link in pairs(nodeLinks[currentNode]) do
			local neighborPosition = nodePositions[k]

			if neighborPosition and not closedSet[k] then
				local baseCost = currentG
				local newCost

				if link.label == "Glide" then
					if not glideTool then
						continue
					end
					if state.gliderNav and ((state.gliderNav.isNearFailedGlideSpot and state.gliderNav.isNearFailedGlideSpot(currentPosition))
						or (state.gliderNav.isFailedGlideEdge and state.gliderNav.isFailedGlideEdge(currentPosition, neighborPosition))) then
						continue
					end
					local gDxz = Vector3.new(neighborPosition.X - currentPosition.X, 0, neighborPosition.Z - currentPosition.Z).Magnitude
					local gDy = currentPosition.Y - neighborPosition.Y
					if gDy < 12 or gDxz > (gDy + 7) * glideTool.ratio then
						continue
					end
					if state.gliderNav and state.gliderNav.isAirCorridorClear and not state.gliderNav.isAirCorridorClear(currentPosition, neighborPosition, glideTool.ratio * 0.90, 6.0) then
						continue
					end
					newCost = baseCost + gDxz * (walkSpd / glideTool.speed) + 18
				elseif link.label:sub(1, 3) == "YC_" or link.label:sub(1, 3) == "BC_" or link.label:sub(1, 3) == "SL_" then
					if not useCannon or not glideTool then
						continue
					end
					if (from - to).magnitude < 140 then
						newCost = baseCost + (neighborPosition - currentPosition).magnitude
					else
						newCost = baseCost + 45 + (neighborPosition - currentPosition).magnitude * 0.25
					end
				elseif not useCannon or link.label == "" or link.label == "Jump" or link.label == "Jump1" or link.label == "CoconutJump" or link.label == "MultiJump" or link.label == "Drop" or link.label == "Wait" or (from - to).magnitude < 300 then
					newCost = baseCost + (neighborPosition - currentPosition).magnitude
				else
					newCost = baseCost + (from - currentPosition).magnitude * 0.7
				end

				if not openSet[k] then
					local v92 = newCost
					local magnitude2 = useCannon and 0 or ((neighborPosition - goalPosition).magnitude * hScale)
					openSet[k] = { v92, magnitude2, v92 + magnitude2 }
					cameFrom[k] = { parent = currentNode, connection = link }
				elseif newCost < openSet[k][1] then
					openSet[k][1] = newCost
					openSet[k][3] = newCost + openSet[k][2]
					cameFrom[k] = { parent = currentNode, connection = link }
				end
			end
		end
	end

	local pathPoints = {}
	local parent = goalNode

	while true do
		local cameFromEntry = cameFrom[parent]

		if not cameFromEntry then
			break
		else
			table.insert(pathPoints, 1, { Position = nodePositions[parent], Label = cameFromEntry.connection.label })
			parent = cameFromEntry.parent
		end
	end

	table.insert(pathPoints, { Position = to, Label = "" })
	return pathPoints
end

local function walkTo(target, timeout, range)
	if getHumanoid().Health == 0 then
		error("return", 0)
	end

	if range ~= 0 then
		if distanceTo(target, true) < (range or 5) then
			return
		end
	end

	getHumanoid():MoveTo(target)
	local now, finished = os.clock()

	connections:Add("movetofinished", getHumanoid().MoveToFinished:Connect(function()
		finished = true
		connections:Cancel("movetofinished")
	end))

	if timeout == true then
		timeout = 2 + distanceTo(target, true) / getHumanoid().WalkSpeed
	end

	while not finished do
		if not (not (os.clock() - now < (timeout or 5)) or not (getHumanoid().Health > 0)) then
			if range == 0 then
				RunService.Heartbeat:Wait()
				continue
			elseif (range or 5) < distanceTo(target, true) then
				RunService.Heartbeat:Wait()
				continue
			end
		end

		break
	end

	if range == 0 then
		local elapsed = os.clock() - now
		local timeLimit = timeout or 5

		if timeLimit <= elapsed then
			error("return", 0)
		end
	elseif not ((range or 5) < distanceTo(target, true)) then
		if (timeout or 5) <= os.clock() - now then
			error("return", 0)
			return
		end
	else
		error("return", 0)
		return
	end
end

local useToyAt

local launcherToysFast = {
	["Red Cannon"] = true,
	["Yellow Cannon"] = true,
	["Blue Cannon"] = true,
	["Slingshot"] = true,
}

useToyAt = function(toyName, expectedPrompt, retried)
	local toy = workspace.Toys[toyName]
	local platPos = toy and toy:FindFirstChild("Platform") and toy.Platform.Position
	if not platPos then
		error("return", 0)
	end

	if not (distanceTo(platPos) < 11) then
		if not retried then
			walkTo(platPos, true, 6)
			useToyAt(toyName, expectedPrompt, true)
		else
			task.wait(0.35)
			error("return", 0)
		end
	else
		local prompt = input:pressActivateButton()
		if prompt ~= expectedPrompt then
			if not retried then
				walkTo(platPos, true, 5)
				task.wait(0.12)
				useToyAt(toyName, expectedPrompt, true)
				return
			end
			if type(prompt) == "string" and (prompt:find("Discover") or prompt:find("Requires")) and toyName == "Red Cannon" then
				controls["Use Red Cannon"].Set(false)
			end
			error("return", 0)
		else
			secureCall(gameApi.Toys, localPlayer, toy)
			task.wait(launcherToysFast[toyName] and 0.08 or 1)
		end
	end
end

local function setCannonPaths(enable)
	if not enable or state.cannon then
		if not enable and state.cannon then
			state.cannon = nil

			for k, linkSet in pairs(cannonLinks) do
				for k2 in pairs(linkSet) do
					pathLinks[k][k2] = nil
				end
			end
		end
	else
		state.cannon = true

		for k, linkSet in pairs(cannonLinks) do
			for k2, linkLabel in pairs(linkSet) do
				pathLinks[k][k2] = { bidirectional = false, label = linkLabel }
			end
		end
	end
end

local function setJumpPaths(enable)
	if not enable or state.jump then
		if not enable and state.jump then
			state.jump = nil

			for k, linkSet in pairs(jumpLinks) do
				for k2 in pairs(linkSet) do
					pathLinks[k][k2] = nil
				end
			end
		end
	else
		state.jump = true

		for k, linkSet in pairs(jumpLinks) do
			for k2, linkLabel in pairs(linkSet) do
				pathLinks[k][k2] = { bidirectional = false, label = linkLabel }
			end
		end
	end
end
