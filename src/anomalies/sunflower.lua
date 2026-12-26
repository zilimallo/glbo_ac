		local function looksLikeGoodBeamColor(col)
			if typeof(col) ~= "Color3" then
				return false
			end
			-- Good beam is golden/yellow/bright; Bad beams are strong red (high R, low G/B)
			return col.G >= 0.52 and col.G >= col.R * 0.6
		end

		local function readSunflowerBeams(anom, bounds)
			local root = getRootPart()
			local myPos = root and root.Position or nil
			local standY = (bounds and bounds.y) or (myPos and myPos.Y) or 7
			local beams = {}

			local hap = workspace:FindFirstChild("Happenings")
			local sfHap = hap and hap:FindFirstChild("SunflowerBeamsAnomaly")
			if sfHap then
				for _, child in ipairs(sfHap:GetChildren()) do
					local idx = tonumber(string.match(child.Name, "^Beam(%d+)$"))
					if idx then
						local centreVal = child:FindFirstChild("Centre")
						local target = centreVal and centreVal:IsA("ObjectValue") and centreVal.Value or nil
						local rawPos, rad = nil, nil
						if target then
							if target:IsA("BasePart") then
								rawPos = target.Position
								local md = math.max(target.Size.X, target.Size.Y, target.Size.Z)
								if md >= 6 and md <= 34 then
									rad = md / 2
								end
							elseif target:IsA("Attachment") then
								rawPos = target.WorldPosition
							elseif target:IsA("Model") then
								rawPos = b26.getPos(target)
							end
						end
						if not rawPos then
							rawPos = b26.getPos(child)
						end
						if rawPos then
							beams[idx] = {
								idx = idx,
								pos = Vector3.new(rawPos.X, standY, rawPos.Z),
								radius = rad,
								beamFolder = child,
								centreObj = target,
							}
						end
					end
				end
			end

			local particles = workspace:FindFirstChild("Particles")
			local sfLocal = particles and particles:FindFirstChild("SunflowerBeamsAnomalyLocal")
			if sfLocal then
				for _, child in ipairs(sfLocal:GetChildren()) do
					local idx = tonumber(string.match(child.Name, "^Circle(%d+)$"))
					if idx and child:IsA("BasePart") then
						local md = math.max(child.Size.X, child.Size.Y, child.Size.Z)
						local rad = (md >= 6 and md <= 34) and (md / 2) or nil
						local p = Vector3.new(child.Position.X, standY, child.Position.Z)
						if not beams[idx] then
							beams[idx] = {
								idx = idx,
								pos = p,
								radius = rad,
								circlePart = child,
							}
						else
							beams[idx].circlePart = child
							if not beams[idx].radius and rad then
								beams[idx].radius = rad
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
				-- Joined mid-event fallback: inspect circle/beam visuals for the non-red (yellow/gold) Good Beam
				local lowestIdx = nil
				for idx, b in pairs(beams) do
					if not lowestIdx or idx < lowestIdx then
						lowestIdx = idx
					end
					if b.circlePart and looksLikeGoodBeamColor(b.circlePart.Color) then
						goodIdx = idx
						break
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
				goodIdx = goodIdx or (beams[1] and 1 or lowestIdx)
			end

			local goodBeam = goodIdx and beams[goodIdx] or nil
			local goodPos = goodBeam and goodBeam.pos or nil
			local goodRadius = goodBeam and math.clamp(goodBeam.radius or 13.5, 7, 16) or 13.5
			local badList, avoidMap = {}, {}
			local nearestBad = nil

			for idx, b in pairs(beams) do
				if idx ~= goodIdx then
					local badR = math.clamp(b.radius or 13.5, 7, 16)
					local dangerR = badR + 2.5
					local dist = myPos and horizDistXZ(myPos, b.pos) or math.huge
					local item = {
						idx = idx,
						pos = b.pos,
						radius = badR,
						dangerR = dangerR,
						dist = dist,
					}
					table.insert(badList, item)
					if not nearestBad or dist < nearestBad.dist then
						nearestBad = item
					end
					local mapR = dangerR
					if goodPos then
						local dg = horizDistXZ(b.pos, goodPos)
						if dg < mapR + 3 then
							mapR = math.max(badR * 0.85, dg - 3)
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
			local bypassDist = blocker.dangerR + 4
			local bestCand, bestScore = nil, math.huge
			for _, sign in ipairs({ 1, -1 }) do
				local rawCand = Vector3.new(
					blocker.pos.X + perpX * sign * bypassDist,
					bounds and bounds.y or myPos.Y,
					blocker.pos.Z + perpZ * sign * bypassDist
				)
				local cand = clampPosToBounds(rawCand, bounds)
				local hits, minMargin = 0, math.huge
				for _, b in ipairs(badList) do
					local m = horizDistXZ(cand, b.pos) - b.dangerR
					if m < 0 then
						hits += 1
					end
					if m < minMargin then
						minMargin = m
					end
				end
				local outPenalty = horizDistXZ(rawCand, cand) * 4
				local score = hits * 1000 + outPenalty + horizDistXZ(myPos, cand) + horizDistXZ(cand, clampedTarget) - math.min(minMargin, 10)
				if score < bestScore then
					bestScore = score
					bestCand = cand
				end
			end
			return bestCand or clampedTarget
		end
