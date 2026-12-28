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

-- Time-based launcher & portal cost model (seconds -> stud-equivalent via walkSpd) so A* compares walk vs launch fairly
local LAUNCHER_ARC_INFO = {
	RC = { padX = -240.38, padZ = 344.91, dx = 316.52, dz = -534.53, maxDur = 2.95 },
	YC = { padX = 266.96,  padZ = -24.58, dx = -382.61, dz = 297.76, maxDur = 2.65 },
	BC = { padX = -286.39, padZ = 21.89,  dx = 491.16, dz = 168.18, maxDur = 2.65 },
	SL = { padX = 78.82,   padZ = 148.17, dx = 90.70,  dz = -273.04, maxDur = 2.15 },
}

-- { arcKey, splitS (nil = full arc landing), requiresGlide, setupOverheadSecs }
local LAUNCHER_EDGE_SPECS = {
	-- Red Cannon
	["Mountain Top Field"]  = { "RC", nil,   false, 0.85 },
	["Pineapple Patch"]     = { "RC", 0.900, false, 0.85 },
	["Stump Field"]         = { "RC", 0.900, false, 0.85 },
	["Treat Dispenser"]     = { "RC", 0.900, false, 0.85 },
	["Badge Guild"]         = { "RC", 0.463, false, 0.85 },
	["Cactus Field"]        = { "RC", 0.402, false, 0.85 },
	["Honey Bee"]           = { "RC", 0.683, false, 0.85 },
	["Mythic Meteor Shower"]= { "RC", 0.664, false, 0.85 },
	["Pine Tree Forest"]    = { "RC", 0.513, false, 0.85 },
	["Polar Bear"]          = { "RC", 0.610, false, 0.85 },
	["Pumpkin Patch"]       = { "RC", 0.463, false, 0.85 },
	["Rose Field"]          = { "RC", 0.212, false, 0.85 },
	["20BeeGate"]           = { "RC", 0.349, false, 0.85 },
	["Bamboo Field"]        = { "RC", 0.717, false, 0.85 },
	["Blue Flower Field"]   = { "RC", 0.536, false, 0.85 },
	["Blue HQ"]             = { "RC", 0.536, false, 0.85 },
	["Brown Bear"]          = { "RC", 0.485, false, 0.85 },
	["Clover Field"]        = { "RC", 0.349, false, 0.85 },
	["Spider Field"]        = { "RC", 0.683, false, 0.85 },
	["Star Hall"]           = { "RC", 0.402, false, 0.85 },
	["Strawberry Field"]    = { "RC", 0.442, false, 0.85 },
	-- Yellow Cannon
	["YellowCannon"]        = { "YC", nil,   false, 0.85 },
	["YC_Clover"]           = { "YC", 0.403, true,  0.85 },
	["YC_Bamboo"]           = { "YC", 0.235, true,  0.85 },
	["YC_BlueFlower"]       = { "YC", 0.334, true,  0.85 },
	["YC_Spider"]           = { "YC", 0.376, true,  0.85 },
	["YC_Mushroom"]         = { "YC", 0.716, true,  0.85 },
	["YC_Strawberry"]       = { "YC", 0.743, true,  0.85 },
	["YC_StarHall"]         = { "YC", 0.626, true,  0.85 },
	["YC_Sunflower"]        = { "YC", 0.743, true,  0.85 },
	-- Blue Cannon
	["BlueCannon"]          = { "BC", nil,   false, 0.85 },
	["BC_Bamboo"]           = { "BC", 0.653, true,  0.85 },
	["BC_BlueFlower"]       = { "BC", 0.800, true,  0.85 },
	["BC_BlueHQ"]           = { "BC", 0.855, true,  0.85 },
	["BC_BrownBear"]        = { "BC", 0.855, true,  0.85 },
	["BC_Spider"]           = { "BC", 0.315, true,  0.85 },
	["BC_Mushroom"]         = { "BC", 0.402, true,  0.85 },
	["BC_Dandelion"]        = { "BC", 0.483, true,  0.85 },
	["BC_20BeeGate"]        = { "BC", 0.520, true,  0.85 },
	["BC_StarHall"]         = { "BC", 0.855, true,  0.85 },
	-- Slingshot
	["Slingshot"]           = { "SL", nil,   false, 0.85 },
	["SL_Bamboo"]           = { "SL", 0.612, true,  0.85 },
	["SL_Pineapple"]        = { "SL", 0.888, true,  0.85 },
	["SL_Spider"]           = { "SL", 0.357, true,  0.85 },
}

local function estimateLauncherCost(label, neighborPosition, walkSpd, glideTool)
	if label == "RedPortal" or label == "BluePortal" then
		return 1.35 * walkSpd
	end
	local spec = LAUNCHER_EDGE_SPECS[label]
	if not spec then
		return nil
	end
	local arc = LAUNCHER_ARC_INFO[spec[1]]
	if not arc then
		return nil
	end
	local splitS = spec[2]
	local overhead = spec[4] or 0.85
	if not splitS then
		-- Full ballistic flight straight to landing zone
		return (overhead + arc.maxDur) * walkSpd
	end
	local tArc = splitS * arc.maxDur * 0.88
	local splitX = arc.padX + arc.dx * splitS
	local splitZ = arc.padZ + arc.dz * splitS
	local gDx = neighborPosition.X - splitX
	local gDz = neighborPosition.Z - splitZ
	local glideDist = math.sqrt(gDx * gDx + gDz * gDz)
	local airSpd = glideTool and glideTool.speed or math.max(24, walkSpd * 0.72)
	local tGlide = glideDist / airSpd
	return (overhead + tArc + tGlide) * walkSpd
end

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
	local walkSpd = math.max(18, getHumanoid().WalkSpeed)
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
				elseif link.label == "RedPortal" or link.label == "BluePortal" then
					if not useCannon then
						continue
					end
					local gateName = link.label == "BluePortal" and "Blue HQ Gate" or "Red HQ Gate"
					if state.isGateUnlocked and not state.isGateUnlocked(gateName) then
						continue
					end
					newCost = baseCost + 1.45 * walkSpd
				elseif LAUNCHER_EDGE_SPECS[link.label] then
					local spec = LAUNCHER_EDGE_SPECS[link.label]
					if not useCannon or (spec[3] and not glideTool) then
						continue
					end
					newCost = baseCost + estimateLauncherCost(link.label, neighborPosition, walkSpd, glideTool)
				else
					newCost = baseCost + (neighborPosition - currentPosition).magnitude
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
		if distanceTo(platPos) > 45 then
			logger.warn("Launcher/Portal too far:", toyName, math.floor(distanceTo(platPos)), "studs")
			error("return", 0)
		end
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
