		local function looksLikeGoodBeamColor(col)
			if typeof(col) ~= "Color3" then
				return false
			end
			-- Good beam is golden/yellow/bright; Bad beams are strong red (high R, low G/B)
			return col.G >= 0.52 and col.G >= col.R * 0.6
		end

		local function evalSunflowerRagePath(pathStr, serverNow, standY)
			if type(pathStr) ~= "string" or pathStr == "" then
				return nil
			end
			local parts = string.split(pathStr, ";")
			local startT = tonumber(parts[1])
			if not startT or #parts < 3 then
				return nil
			end
			local elapsed = serverNow - startT
			if elapsed < 0 then
				return nil
			end
			local prevX, prevZ, prevT = nil, nil, nil
			for i = 2, #parts do
				local seg = string.split(parts[i], ",")
				local px, pz, pt = tonumber(seg[1]), tonumber(seg[2]), tonumber(seg[3])
				if not (px and pz and pt) then
					return nil
				end
				if prevT and elapsed <= pt then
					local dt = pt - prevT
					local a = dt <= 0 and 1 or math.clamp((elapsed - prevT) / dt, 0, 1)
					return Vector3.new(prevX + (px - prevX) * a, standY, prevZ + (pz - prevZ) * a)
				end
				prevX, prevZ, prevT = px, pz, pt
			end
			if prevX and prevZ then
				return Vector3.new(prevX, standY, prevZ)
			end
			return nil
		end

		local function readSunflowerBeams(anom, bounds)
			local root = getRootPart()
			local myPos = root and root.Position or nil
			local standY = (bounds and bounds.y) or (myPos and myPos.Y) or 7
			local okNow, serverNow = pcall(workspace.GetServerTimeNow, workspace)
			if not okNow or type(serverNow) ~= "number" then
				serverNow = os.clock()
			end
			local beams = {}

			-- Verified from SunflowerBeamsAnomalyListener.luau:
			-- Beam<idx>.Centre.Value is the LAMP ON THE WALL (NOT the ground spot!).
			-- The actual live ground spot is Beam<idx>:GetAttribute("Pos") + Vel/At/RagePath, with Radius/On/Dark/Big/PulseAt/Rage/Chase!
			local hap = workspace:FindFirstChild("Happenings")
			local sfHap = hap and hap:FindFirstChild("SunflowerBeamsAnomaly")
			if sfHap then
				for _, child in ipairs(sfHap:GetChildren()) do
					local idx = tonumber(string.match(child.Name, "^Beam(%d+)$"))
					if idx then
						local attrPos = child:GetAttribute("Pos")
						local attrVel = child:GetAttribute("Vel")
						local attrAt = child:GetAttribute("At")
						local attrRadius = tonumber(child:GetAttribute("Radius"))
						local attrOn = child:GetAttribute("On")
						local attrDark = child:GetAttribute("Dark") == true
						local attrBig = child:GetAttribute("Big") == true
						local attrRage = tonumber(child:GetAttribute("Rage")) or 0
						local attrPulseAt = tonumber(child:GetAttribute("PulseAt"))
						local attrChase = tonumber(child:GetAttribute("Chase")) or 0
						local attrRagePath = child:GetAttribute("RagePath")

						local rawPos = nil
						if typeof(attrPos) == "Vector3" then
							local vel = typeof(attrVel) == "Vector3" and attrVel or Vector3.zero
							local age = type(attrAt) == "number" and math.clamp(serverNow - attrAt, 0, 0.35) or 0
							rawPos = attrPos + vel * age
						end
						if type(attrRagePath) == "string" and attrRagePath ~= "" then
							local rpPos = evalSunflowerRagePath(attrRagePath, serverNow, standY)
							if rpPos then
								rawPos = rpPos
							end
						end

						beams[idx] = {
							idx = idx,
							pos = rawPos and Vector3.new(rawPos.X, standY, rawPos.Z) or nil,
							vel = typeof(attrVel) == "Vector3" and Vector3.new(attrVel.X, 0, attrVel.Z) or Vector3.zero,
							radius = (attrRadius and attrRadius >= 4 and attrRadius <= 36) and attrRadius or nil,
							isOn = (attrOn ~= false) and not attrDark,
							isBig = attrBig,
							rage = attrRage,
							pulseSoon = (attrPulseAt ~= nil and attrPulseAt > 0 and (attrPulseAt - serverNow) >= -0.25 and (attrPulseAt - serverNow) <= 1.6),
							chasingMe = (localPlayer and attrChase == localPlayer.UserId),
							ragePath = attrRagePath,
							beamFolder = child,
						}
					end
				end
			end

			-- Live smoothed client ground spot from Particles.SunflowerBeamsAnomalyLocal.Circle<idx>
			local particles = workspace:FindFirstChild("Particles")
			local sfLocal = particles and particles:FindFirstChild("SunflowerBeamsAnomalyLocal")
			if sfLocal then
				for _, child in ipairs(sfLocal:GetChildren()) do
					local idx = tonumber(string.match(child.Name, "^Circle(%d+)$"))
					if idx and child:IsA("BasePart") then
						local p = Vector3.new(child.Position.X, standY, child.Position.Z)
						if not beams[idx] then
							beams[idx] = {
								idx = idx,
								pos = p,
								vel = Vector3.zero,
								radius = nil,
								isOn = true,
								isBig = false,
								rage = 0,
								pulseSoon = false,
								chasingMe = false,
								circlePart = child,
							}
						else
							beams[idx].circlePart = child
							-- Prefer live Circle<idx> ground position when server Pos attribute is absent or stale
							if not beams[idx].pos then
								beams[idx].pos = p
							end
						end
					end
				end
			end

			local attrGood = sfHap and tonumber(sfHap:GetAttribute("Good")) or nil
			local attrLvl = sfHap and tonumber(sfHap:GetAttribute("Level")) or nil
			if attrGood and anom then
				anom.goodBeam = attrGood
			end
			if attrLvl and anom then
				anom.level = attrLvl
			end

			local goodIdx = attrGood or (anom and tonumber(anom.goodBeam) or nil)
			if not goodIdx then
				local lowestIdx = nil
				for idx, b in pairs(beams) do
					if b.pos then
						if not lowestIdx or idx < lowestIdx then
							lowestIdx = idx
						end
						local inspectRoot = b.circlePart or b.beamFolder
						if inspectRoot then
							for _, d in ipairs(inspectRoot:GetDescendants()) do
								if d:IsA("Beam") and d.Color and d.Color.Keypoints and d.Color.Keypoints[1] then
									if looksLikeGoodBeamColor(d.Color.Keypoints[1].Value) then
										goodIdx = idx
										break
									end
								end
							end
							if goodIdx then
								break
							end
						end
					end
				end
				goodIdx = goodIdx or (beams[1] and beams[1].pos and 1 or lowestIdx)
			end

			local goodBeam = goodIdx and beams[goodIdx] or nil
			local goodPos = (goodBeam and goodBeam.pos) and clampPosToBounds(goodBeam.pos, bounds) or nil
			local goodRadius = goodBeam and math.clamp(goodBeam.radius or 13.5, 7, 22) or 13.5
			local badList, avoidMap = {}, {}
			local nearestBad = nil

			for idx, b in pairs(beams) do
				if idx ~= goodIdx and b.pos and b.isOn ~= false then
					local badR = math.clamp(b.radius or (b.isBig and 18 or 13.5), 7, 26)
					local extraPad = 2.6
					if b.isBig or b.pulseSoon then
						extraPad += 2.5
					end
					if b.rage == 8 or b.chasingMe then
						extraPad += 2.5
					end
					local dangerR = badR + extraPad
					local predPos = b.pos + b.vel * 0.28
					if type(b.ragePath) == "string" and b.ragePath ~= "" then
						local pAhead = evalSunflowerRagePath(b.ragePath, serverNow + 0.28, standY)
						if pAhead then
							predPos = pAhead
						end
					end
					local dist = myPos and horizDistXZ(myPos, b.pos) or math.huge
					local predDist = myPos and horizDistXZ(myPos, predPos) or math.huge
					local item = {
						idx = idx,
						pos = b.pos,
						predPos = predPos,
						vel = b.vel,
						radius = badR,
						dangerR = dangerR,
						dist = math.min(dist, predDist),
						curDist = dist,
						chasingMe = b.chasingMe,
						rage = b.rage,
						pulseSoon = b.pulseSoon,
					}
					table.insert(badList, item)
					if not nearestBad or item.dist < nearestBad.dist then
						nearestBad = item
					end
					local mapR = dangerR
					if goodPos then
						local dg = horizDistXZ(b.pos, goodPos)
						if dg < mapR + 2 then
							mapR = math.max(badR * 0.9, dg - 2)
						end
					end
					if mapR >= 4 then
						avoidMap[b.pos] = mapR
					end
				end
			end

			return goodPos, goodRadius, badList, avoidMap, nearestBad
		end

		local function segDistXZ(a, b, p)
			local abx, abz = b.X - a.X, b.Z - a.Z
			local lenSq = abx * abx + abz * abz
			if lenSq < 1e-4 then
				return horizDistXZ(a, p), 0
			end
			local t = math.clamp(((p.X - a.X) * abx + (p.Z - a.Z) * abz) / lenSq, 0, 1)
			local cx, cz = a.X + abx * t, a.Z + abz * t
			local dx, dz = p.X - cx, p.Z - cz
			return math.sqrt(dx * dx + dz * dz), t
		end

		local function sunflowerPointHazard(pt, badList, bounds)
			local penalty = 0
			local insideCount = 0
			local minClear = math.huge
			for _, b in ipairs(badList) do
				local dCur = horizDistXZ(pt, b.pos)
				local dPred = b.predPos and horizDistXZ(pt, b.predPos) or dCur
				local dEff = math.min(dCur, dPred)
				local clear = dEff - b.dangerR
				if clear < minClear then
					minClear = clear
				end
				if dCur < b.radius + 1.0 then
					insideCount += 1
					penalty += 5000 + (b.radius + 1.0 - dCur) * 250
				elseif clear < 0 then
					insideCount += 1
					penalty += 1200 + (-clear) * 140
				elseif clear < 6 then
					penalty += (6 - clear) * 12
				end
			end
			-- Gentle anti-wall-pin penalty so dodging prefers open interior over dead-end field walls
			if bounds then
				local edgeClear = math.min(pt.X - bounds.minX, bounds.maxX - pt.X, pt.Z - bounds.minZ, bounds.maxZ - pt.Z)
				if edgeClear < 5 then
					penalty += (5 - edgeClear) * 18
				end
			end
			return penalty, insideCount, minClear
		end

		local function pickSafeGoodBeamSpot(goodPos, goodRadius, badList, bounds)
			if not goodPos then
				return nil, false
			end
			local center = clampPosToBounds(goodPos, bounds)
			if not badList or #badList == 0 then
				return center, true
			end
			local cPen, cInside = sunflowerPointHazard(center, badList, bounds)
			if cInside == 0 then
				return center, true
			end
			-- Good Beam center is overlapped by a red beam -> shift to the safe side of the Good Beam ring!
			local ringR = math.max(3.5, goodRadius - 4.2)
			local bestPt, bestPen, bestInside = center, cPen, cInside
			for i = 0, 7 do
				local ang = i * (math.pi / 4)
				local cand = clampPosToBounds(Vector3.new(
					goodPos.X + math.cos(ang) * ringR,
					bounds and bounds.y or goodPos.Y,
					goodPos.Z + math.sin(ang) * ringR
				), bounds)
				if horizDistXZ(cand, goodPos) <= goodRadius - 1.5 then
					local pen, ins = sunflowerPointHazard(cand, badList, bounds)
					if ins < bestInside or (ins == bestInside and pen < bestPen) then
						bestPt, bestPen, bestInside = cand, pen, ins
					end
				end
			end
			return bestPt, bestInside == 0
		end

		local function computeSafeSunflowerStep(myPos, targetPos, badList, bounds)
			local clampedTarget = clampPosToBounds(targetPos, bounds)
			if not badList or #badList == 0 then
				return clampedTarget
			end
			local blocker, blockerT = nil, math.huge
			for _, b in ipairs(badList) do
				if horizDistXZ(clampedTarget, b.pos) >= b.dangerR - 1 then
					local dSeg, t = segDistXZ(myPos, clampedTarget, b.pos)
					if dSeg < b.dangerR and t > 0.02 and t < blockerT then
						blocker = b
						blockerT = t
					end
				end
			end
			if not blocker then
				return clampedTarget
			end
			local dirX, dirZ = clampedTarget.X - myPos.X, clampedTarget.Z - myPos.Z
			local dirLen = math.sqrt(dirX * dirX + dirZ * dirZ)
			if dirLen < 0.1 then
				return clampedTarget
			end
			local perpX, perpZ = -dirZ / dirLen, dirX / dirLen
			local bypassDist = blocker.dangerR + 4.5
			local bestCand, bestScore = nil, math.huge
			for _, sign in ipairs({ 1, -1 }) do
				local rawCand = Vector3.new(
					blocker.pos.X + perpX * sign * bypassDist,
					bounds and bounds.y or myPos.Y,
					blocker.pos.Z + perpZ * sign * bypassDist
				)
				local cand = clampPosToBounds(rawCand, bounds)
				local pen = sunflowerPointHazard(cand, badList, bounds)
				local outPenalty = horizDistXZ(rawCand, cand) * 12
				local score = pen + outPenalty + horizDistXZ(myPos, cand) + horizDistXZ(cand, clampedTarget)
				if score < bestScore then
					bestScore = score
					bestCand = cand
				end
			end
			return bestCand or clampedTarget
		end

		local function pickSunflowerEscapeSpot(myPos, goodGoal, badList, bounds)
			local standY = bounds and bounds.y or myPos.Y
			local bestPt, bestScore = nil, math.huge
			local goalRef = goodGoal or (bounds and bounds.center) or myPos

			local function evalCand(cand)
				local pen = sunflowerPointHazard(cand, badList, bounds)
				local pathCrossPen = 0
				for _, b in ipairs(badList) do
					local dSeg, t = segDistXZ(myPos, cand, b.pos)
					if t > 0.15 and dSeg < b.radius + 1.0 then
						pathCrossPen += 1800
					end
				end
				local moveDist = horizDistXZ(myPos, cand)
				local stuckPen = moveDist < 4 and 400 or 0
				local goalDist = horizDistXZ(cand, goalRef)
				local sc = pen + pathCrossPen + stuckPen + goalDist * 1.4
				if sc < bestScore then
					bestScore = sc
					bestPt = cand
				end
			end

			-- Sample 16 compass points around player (never backs into a dead-end wall!) + safe Good Beam spot
			for _, rad in ipairs({ 15, 26 }) do
				for i = 0, 7 do
					local ang = i * (math.pi / 4)
					local cand = clampPosToBounds(Vector3.new(
						myPos.X + math.cos(ang) * rad,
						standY,
						myPos.Z + math.sin(ang) * rad
					), bounds)
					evalCand(cand)
				end
			end
			if goodGoal then
				evalCand(clampPosToBounds(goodGoal, bounds))
			end
			if bounds and bounds.center then
				evalCand(bounds.center)
			end
			return bestPt or (bounds and bounds.center) or myPos
		end
