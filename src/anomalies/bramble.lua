		local function collectBrambleHazards(anom)
			local avoidMap = {}
			local nearestWavePos, nearestWaveDist = nil, math.huge
			local root = getRootPart()
			local myPos = root and root.Position or nil
			local particles = workspace:FindFirstChild("Particles")
			if particles then
				for _, child in ipairs(particles:GetChildren()) do
					if child.Name == "BrambleWave" or child.Name == "BrambleClump" then
						local isWave = child.Name == "BrambleWave"
						local partsAdded = 0
						for _, d in ipairs(child:GetChildren()) do
							if d:IsA("BasePart") then
								local p = d.Position
								if partsAdded < 6 then
									avoidMap[p] = 16
									partsAdded += 1
								end
								if isWave and myPos then
									local hd = Vector3.new(p.X - myPos.X, 0, p.Z - myPos.Z).Magnitude
									if hd < nearestWaveDist then
										nearestWaveDist = hd
										nearestWavePos = p
									end
								end
							end
						end
					end
				end
			end
			if anom and type(anom.dangerPos) == "table" then
				local nowC = os.clock()
				for p, exp in pairs(anom.dangerPos) do
					if exp <= nowC then
						anom.dangerPos[p] = nil
					else
						avoidMap[p] = 16
					end
				end
			end
			return avoidMap, nearestWavePos, nearestWaveDist
		end

		local function isNearHazard(pos, avoidMap)
			for hp, rad in pairs(avoidMap) do
				if Vector3.new(pos.X - hp.X, 0, pos.Z - hp.Z).Magnitude < (rad or 16) then
					return true
				end
			end
			return false
		end

		local function findSafeBrambleTarget(avoidMap)
			local hap = workspace:FindFirstChild("Happenings")
			local plants = hap and hap:FindFirstChild("PoppablePlants")
			if not plants then
				return nil
			end
			local bestPos, bestDist = nil, math.huge
			for _, child in ipairs(plants:GetChildren()) do
				local ln = string.lower(child.Name)
				if not string.find(ln, "rosebud", 1, true) then
					local pos = b26.getPos(child)
					if pos then
						local f = getFieldAt(pos)
						if f and f.Name == "Rose Field" and not isNearHazard(pos, avoidMap) then
							local d = distanceTo(pos, true)
							if d < bestDist then
								bestDist = d
								bestPos = pos
							end
						end
					end
				end
			end
			return bestPos, bestDist
		end
