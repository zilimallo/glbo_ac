	do
		local function fmtLobVal(v)
			local tv = typeof(v)
			if tv == "Vector3" then
				return string.format("V3(%.1f,%.1f,%.1f)", v.X, v.Y, v.Z)
			elseif tv == "Instance" then
				return v:GetFullName() .. "[" .. v.ClassName .. "]"
			elseif type(v) == "table" then
				return "table"
			end
			return tostring(v)
		end

		local function bindLobFx()
			local fxEv = ReplicatedStorage:FindFirstChild("Events") and ReplicatedStorage.Events:FindFirstChild("LocalFX")
			if not fxEv or not fxEv:IsA("RemoteEvent") or connections:Get("lobFx") then
				return
			end
			local lobPathMod = nil
			pcall(function()
				local m = ReplicatedStorage:FindFirstChild("LobPath")
				if m and secureCall then
					local okL, res = pcall(secureCall, require, m)
					if okL and type(res) == "table" then
						lobPathMod = res
					end
				end
			end)
			local lobById = {}
			local loggedLobSchema = false
			connections:Add("lobFx", fxEv.OnClientEvent:Connect(function(effectName, effectData)
				if effectName ~= "Lob" or not cfg.autofarm.farmlobs or type(effectData) ~= "table" then
					return
				end
				-- Exact LocalFX.Lob schema: Caught removes lob immediately, Bounce recomputes landing via LobPath.MakeFrom
				if effectData.Caught ~= nil then
					local old = lobById[effectData.Caught]
					if old then
						lobById[effectData.Caught] = nil
						if tracked and tracked.lobs then
							tracked.lobs[old] = nil
						end
					end
					return
				end
				if effectData.Bounce ~= nil then
					local old = lobById[effectData.Bounce]
					if old and lobPathMod and lobPathMod.MakeFrom and typeof(effectData.Pos) == "Vector3" and typeof(effectData.Velocity) == "Vector3" then
						local okF, flight = pcall(lobPathMod.MakeFrom, effectData.Pos, effectData.Velocity, tonumber(effectData.Gravity) or workspace.Gravity, old.FloorY or (effectData.Pos.Y - 3), old.TopY)
						if okF and type(flight) == "table" then
							local tLand = flight.TimeFloor or flight.TimeEnd or 1.5
							if lobPathMod.LandAge then
								local okL, la = pcall(lobPathMod.LandAge, flight, old.Radius or 1.925)
								if okL and type(la) == "number" then
									tLand = la
								end
							end
							if lobPathMod.PositionAt then
								local okP, newPos = pcall(lobPathMod.PositionAt, flight, tLand)
								if okP and typeof(newPos) == "Vector3" then
									old.Position = newPos
								end
							end
							local nowB = os.clock()
							old.Start = nowB
							old.Expires = nowB + (tonumber(flight.TimeEnd) or tLand) + 0.45
							if tracked and tracked.lobs then
								tracked.lobs[old] = old
							end
						end
					end
					return
				end
				if not loggedLobSchema then
					loggedLobSchema = true
					local ks = {}
					for k, v in pairs(effectData) do
						if #ks < 16 then
							table.insert(ks, tostring(k) .. "=" .. fmtLobVal(v))
						end
					end
					table.sort(ks)
					logger.log("Lob FX schema: {" .. table.concat(ks, ", ") .. "}")
				end
				if effectData.Player and effectData.Player ~= localPlayer then
					return
				end
				if effectData.Owner and effectData.Owner ~= localPlayer then
					return
				end
				if effectData.UserId and effectData.UserId ~= localPlayer.UserId then
					return
				end
				if typeof(effectData.Target) == "Instance" and effectData.Target:IsA("Player") and effectData.Target ~= localPlayer then
					return
				end

				local landPos = typeof(effectData.Goal) == "Vector3" and effectData.Goal or nil
				if not landPos then
					for _, key in ipairs({ "EndPos", "TargetPos", "LandPos", "CatchPos", "End", "To", "Dest", "Pos", "Target" }) do
						if typeof(effectData[key]) == "Vector3" then
							landPos = effectData[key]
							break
						end
					end
				end
				if not landPos then
					return
				end

				local floorY = tonumber(effectData.FloorY) or (typeof(effectData.Start) == "Vector3" and (effectData.Start.Y - 3)) or (landPos.Y - 3)
				local topY = tonumber(effectData.TopY)
				local dur = tonumber(effectData.FlightTime or effectData.Dur or effectData.Duration)
					or (lobPathMod and tonumber(lobPathMod.FLIGHT_TIME))
					or 2
				if lobPathMod and lobPathMod.Make and typeof(effectData.Start) == "Vector3" and typeof(effectData.Goal) == "Vector3" then
					local okM, flight = pcall(lobPathMod.Make, effectData.Start, effectData.Goal, floorY, topY, effectData.PeakHeight, effectData.FlightTime)
					if okM and type(flight) == "table" and tonumber(flight.TimeEnd) then
						dur = tonumber(flight.TimeFloor) or tonumber(flight.TimeEnd) or dur
					end
				end

				local lobId = effectData.ID
				if lobId ~= nil and lobById[lobId] and tracked and tracked.lobs then
					tracked.lobs[lobById[lobId]] = nil
				end

				local nowC = os.clock()
				local rad = (type(effectData.Size) == "number" and effectData.Size > 0 and effectData.Size or 3.85) * 0.5
				local iconId = type(effectData.Icon) == "string" and string.match(effectData.Icon, "%d+") or nil
				local isItem = effectData.Item and true or false
				local lobEntry = {
					Name = true,
					ID = lobId,
					Icon = iconId,
					IsItem = isItem,
					Position = landPos,
					FloorY = floorY,
					TopY = topY,
					Radius = rad,
					Start = nowC,
					Expires = nowC + dur + 0.6,
					kind = "fx",
				}
				tracked.lobs[lobEntry] = lobEntry
				if lobId ~= nil then
					lobById[lobId] = lobEntry
				end
				threadCount += 1
				threads.list[threadCount] = task.delay(dur + 2.5, function()
					if lobId ~= nil and lobById[lobId] == lobEntry and os.clock() >= (lobEntry.Expires or 0) then
						lobById[lobId] = nil
					end
					if tracked and tracked.lobs and os.clock() >= (lobEntry.Expires or 0) then
						tracked.lobs[lobEntry] = nil
					end
				end)
			end))
		end

		bindLobFx()
	end
