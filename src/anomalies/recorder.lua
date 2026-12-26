		local function serVal(v, depth)
			if depth <= 0 then
				return type(v)
			end
			local tv = typeof(v)
			if tv == "Vector3" then
				return string.format("V3(%.1f,%.1f,%.1f)", v.X, v.Y, v.Z)
			elseif tv == "CFrame" then
				local p = v.Position
				return string.format("CF(%.1f,%.1f,%.1f)", p.X, p.Y, p.Z)
			elseif tv == "Instance" then
				return v:GetFullName() .. "[" .. v.ClassName .. "]"
			elseif type(v) == "table" then
				local parts, n = {}, 0
				for k, val in pairs(v) do
					n += 1
					if n > 12 then
						table.insert(parts, "...")
						break
					end
					table.insert(parts, tostring(k) .. "=" .. serVal(val, depth - 1))
				end
				return "{" .. table.concat(parts, ", ") .. "}"
			end
			return tostring(v)
		end

		local function fmtInstPos(inst)
			if inst:IsA("BasePart") then
				local p = inst.Position
				return string.format("%.1f,%.1f,%.1f (sz=%.1f,%.1f,%.1f)", p.X, p.Y, p.Z, inst.Size.X, inst.Size.Y, inst.Size.Z)
			elseif inst:IsA("Model") then
				local ok, cf = pcall(inst.GetPivot, inst)
				if ok and cf then
					local p = cf.Position
					return string.format("%.1f,%.1f,%.1f", p.X, p.Y, p.Z)
				end
			end
			return "?"
		end

		local function pushAnomalyLine(msg)
			local stamp = beesmas26.captureActive and string.format("[+%.1fs]", os.clock() - beesmas26.captureStart) or os.date("[%H:%M:%S]")
			table.insert(beesmas26.anomalyLog, stamp .. " " .. tostring(msg))
			if #beesmas26.anomalyLog > 250 then
				table.remove(beesmas26.anomalyLog, 1)
			end
			if beesmas26.refreshUi then
				pcall(beesmas26.refreshUi)
			end
		end

		local function pushRemoteLine(msg)
			local stamp = beesmas26.captureActive and string.format("[+%.1fs]", os.clock() - beesmas26.captureStart) or os.date("[%H:%M:%S]")
			table.insert(beesmas26.remoteLog, stamp .. " " .. tostring(msg))
			if #beesmas26.remoteLog > 200 then
				table.remove(beesmas26.remoteLog, 1)
			end
			if beesmas26.refreshUi then
				pcall(beesmas26.refreshUi)
			end
		end

		local ignoredNames = {
			C = true,
			["Smoke Puff"] = true,
			Snowflakes = true,
			DustBunnyInstance = true,
			OilGlob = true,
			HoneyGlob = true,
			Orb = true,
			PopStars = true,
			WTs = true,
			Thorn = true,
			WarningDisk = true,
			Giftbox = true,
			Spotlight = true,
			ShadowDisc = true,
			Crosshair = true,
			BalloonBody = true,
			Gumdrop = true,
			TornadoInstance = true,
			Gust = true,
			Claw = true,
			AreaRing = true,
			LobSparkles = true,
		}

		function beesmas26.buildLiveWorldSnapshot()
			local out = {}
			local function add(s)
				if #out < 180 then
					table.insert(out, tostring(s))
				end
			end
			local function fmtP(p)
				return string.format("%.1f,%.1f,%.1f", p.X, p.Y, p.Z)
			end
			local fz = workspace:FindFirstChild("FlowerZones")
			local bf = fz and fz:FindFirstChild("Bamboo Field")
			local bfPos = bf and bf.Position or Vector3.new(130, 20, -25)
			local bfSz = bf and bf.Size or Vector3.new(110, 4, 80)
			add("BambooField: pos=" .. fmtP(bfPos) .. " sz=" .. fmtP(bfSz))

			local function inBamboo(p)
				return math.abs(p.X - bfPos.X) <= bfSz.X / 2 + 18 and math.abs(p.Z - bfPos.Z) <= bfSz.Z / 2 + 18
			end

			local function dumpInst(tag, inst)
				local pos, sz = "?", ""
				if inst:IsA("BasePart") then
					pos = fmtP(inst.Position)
					sz = " sz=" .. fmtP(inst.Size)
				elseif inst:IsA("Model") then
					local okBb, cf, s = pcall(inst.GetBoundingBox, inst)
					if okBb and cf then
						pos = fmtP(cf.Position)
						sz = " bb=" .. fmtP(s)
					end
				end
				local attrs = {}
				for k, v in pairs(inst:GetAttributes()) do
					table.insert(attrs, tostring(k) .. "=" .. tostring(v))
				end
				local kids = {}
				for _, c in ipairs(inst:GetChildren()) do
					if #kids < 10 then
						local extra = ""
						if c:IsA("BasePart") then
							extra = "@" .. fmtP(c.Position) .. ",sz=" .. fmtP(c.Size)
						elseif c:IsA("ValueBase") then
							extra = "=" .. tostring(c.Value)
						end
						table.insert(kids, c.Name .. "[" .. c.ClassName .. "]" .. extra)
					end
				end
				local txtParts = {}
				for _, d in ipairs(inst:GetDescendants()) do
					if d:IsA("TextLabel") and d.Text ~= "" and #txtParts < 3 then
						table.insert(txtParts, d.Text)
					end
				end
				local txtStr = #txtParts > 0 and (" txt={" .. table.concat(txtParts, " | ") .. "}") or ""
				add(string.format("%s.%s[%s] pos=%s%s attrs={%s}%s kids=%s", tag, inst.Name, inst.ClassName, pos, sz, table.concat(attrs, ","), txtStr, table.concat(kids, "; ")))
			end

			local roots = {
				{ "Happenings", workspace:FindFirstChild("Happenings"), true },
				{ "Sprouts", workspace:FindFirstChild("Sprouts"), true },
				{ "WS", workspace, false },
				{ "Particles", workspace:FindFirstChild("Particles"), false },
			}
			for _, rInfo in ipairs(roots) do
				local tag, folder, dumpAll = rInfo[1], rInfo[2], rInfo[3]
				if folder then
					local subCount = 0
					for _, c in ipairs(folder:GetChildren()) do
						local ln = string.lower(c.Name)
						local matchKw = string.find(ln, "bamboo", 1, true)
							or string.find(ln, "shoot", 1, true)
							or string.find(ln, "stalk", 1, true)
							or string.find(ln, "minigame", 1, true)
							or string.find(ln, "anom", 1, true)
							or string.find(ln, "sunflower", 1, true)
							or string.find(ln, "bramble", 1, true)
						local inBfTall = false
						if tag == "WS" and not matchKw and not Players:GetPlayerFromCharacter(c) and (c:IsA("Model") or c:IsA("BasePart")) then
							if c.Name ~= "Map" and c.Name ~= "Terrain" and c.Name ~= "Baseplate" and c.Name ~= "FlowerZones" and c.Name ~= "Flowers" then
								local p = beesmas26.getPos(c)
								if p and inBamboo(p) and (p.Y - bfPos.Y) > 4 then
									inBfTall = true
								end
							end
						end
						if dumpAll or matchKw or inBfTall then
							subCount += 1
							if subCount <= 20 then
								dumpInst(tag, c)
								if c:IsA("Folder") then
									local n = 0
									for _, sub in ipairs(c:GetChildren()) do
										n += 1
										if n <= 22 then
											dumpInst(tag .. "." .. c.Name, sub)
										end
									end
								end
							end
						end
					end
				end
			end

			local col = workspace:FindFirstChild("Collectibles")
			if col then
				local elevated = 0
				for _, c in ipairs(col:GetChildren()) do
					if c:IsA("BasePart") and inBamboo(c.Position) and (c.Position.Y - bfPos.Y) > 5 then
						elevated += 1
						if elevated <= 20 then
							local dec = c:FindFirstChild("FrontDecal")
							local tex = dec and dec:IsA("Decal") and dec.Texture or "?"
							add(string.format("HIGH_TOKEN %s pos=%s dy=+%.1f tr=%.2f tex=%s", c.Name, fmtP(c.Position), c.Position.Y - bfPos.Y, c.Transparency, tex))
						end
					end
				end
				add("HighTokensInBamboo=" .. elevated)
			end

			local rsCount = 0
			for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
				local ln = string.lower(d.Name)
				if string.find(ln, "bamboo", 1, true) or string.find(ln, "shoot", 1, true) then
					rsCount += 1
					if rsCount <= 20 then
						add("RS " .. d:GetFullName() .. "[" .. d.ClassName .. "]")
					end
				end
			end

			return out
		end

		function beesmas26.archiveLog(title, text, lineCount)
			local rec = {
				time = os.date("%H:%M:%S"),
				title = tostring(title or "Anomaly Log"),
				lines = tonumber(lineCount) or 0,
				text = tostring(text or ""),
			}
			table.insert(beesmas26.savedLogs, 1, rec)
			if #beesmas26.savedLogs > 15 then
				table.remove(beesmas26.savedLogs)
			end
			beesmas26.selectedLogIdx = 1
			if beesmas26.refreshUi then
				pcall(beesmas26.refreshUi)
			end
			return rec
		end

		function beesmas26.takeWorldSnapshot(reason, copyToClipboard)
			local tag = tostring(reason or "Bamboo Snapshot")
			local out = { string.format("=== LIVE WORLD SNAPSHOT (%s @ %s) ===", tag, os.date("%H:%M:%S")) }
			local anom = state.lastAnomaly
			if type(anom) == "table" and anom.field then
				table.insert(out, string.format("LastAnomaly: %s | player=%s | text=%s", tostring(anom.field), tostring(anom.player), tostring(anom.text)))
			end
			local runesFolder = workspace:FindFirstChild("PlayerRunes")
			if runesFolder and #runesFolder:GetChildren() > 0 then
				for _, r in ipairs(runesFolder:GetChildren()) do
					local info = beesmas26.describeRune(r)
					local coord = info.pos and string.format("%.1f,%.1f,%.1f", info.pos.X, info.pos.Y, info.pos.Z) or "?"
					table.insert(out, string.format("LiveRune: %s @ %s | timer=%s | pos=%s | Shape=%s", tostring(info.name), tostring(info.field), tostring(info.timer), coord, tostring(info.shape)))
				end
			end
			local snapLines = beesmas26.buildLiveWorldSnapshot()
			table.insert(out, "--- WORLD SNAPSHOT (" .. #snapLines .. ") ---")
			for _, line in ipairs(snapLines) do
				table.insert(out, line)
			end
			local rCount = #beesmas26.remoteLog
			if rCount > 0 then
				local startIdx = math.max(1, rCount - 29)
				table.insert(out, "--- RECENT REMOTE EVENTS (" .. (rCount - startIdx + 1) .. ") ---")
				for i = startIdx, rCount do
					table.insert(out, beesmas26.remoteLog[i])
				end
			end
			local text = table.concat(out, "\n")
			beesmas26.archiveLog(tag, text, #out)
			pushAnomalyLine(string.format("SNAPSHOT %s (%d lines)", tag, #out))
			if copyToClipboard then
				local copyFn = setclipboard or toclipboard
				if copyFn then
					pcall(copyFn, text)
					if ui and ui.Notify then
						ui.Notify("Bamboo Snapshot", string.format("Captured & copied %d lines (%s)!", #out, tag))
					end
				else
					print(text)
					if ui and ui.Notify then
						ui.Notify("Bamboo Snapshot", string.format("Captured %d lines (printed to console).", #out))
					end
				end
			end
			return text, #out
		end

		function beesmas26.stopAnomalyCapture(notifyDone)
			beesmas26.captureActive = false
			for _, key in ipairs({ "anomalyCapWS", "anomalyCapParticles", "anomalyCapHappenings", "anomalyCapBamboo", "anomalyCapPoppable", "anomalyCapBrickBlooms", "anomalyCapRunes", "anomalyCapGui" }) do
				connections:Cancel(key)
			end
			for _, c in ipairs(workspace:GetChildren()) do
				local ln = string.lower(c.Name)
				if string.find(ln, "sun", 1, true) or string.find(ln, "beam", 1, true) or string.find(ln, "ray", 1, true) or string.find(ln, "anom", 1, true) or string.find(ln, "bamboo", 1, true) or string.find(ln, "bramble", 1, true) or string.find(ln, "shoot", 1, true) then
					pushAnomalyLine("SNAP WS." .. c.Name .. "[" .. c.ClassName .. "] pos=" .. fmtInstPos(c))
				end
			end
			pushAnomalyLine("=== CAPTURE END ===")
			local exportText = beesmas26.formatAnomalyExport()
			local totalLines = #beesmas26.anomalyLog + #beesmas26.remoteLog
			beesmas26.archiveLog(beesmas26.captureReason ~= "" and beesmas26.captureReason or "Capture", exportText, totalLines)
			if beesmas26.refreshUi then
				pcall(beesmas26.refreshUi)
			end
			if notifyDone then
				local copyFn = setclipboard or toclipboard
				if copyFn then
					pcall(copyFn, exportText)
				end
				if ui and ui.Notify then
					ui.Notify("Anomaly Capture Done", string.format("Saved & captured %d lines%s", totalLines, copyFn and " (copied to clipboard)!" or "."))
				end
			end
		end

		function beesmas26.startAnomalyCapture(reason, durationSec, notifyWhenDone)
			local dur = tonumber(durationSec) or 60
			local nowC = os.clock()
			beesmas26.captureToken += 1
			local myToken = beesmas26.captureToken
			beesmas26.captureEnd = math.max(beesmas26.captureEnd, nowC + dur)

			if not beesmas26.captureActive then
				beesmas26.captureActive = true
				beesmas26.captureReason = tostring(reason or "Auto")
				beesmas26.captureStart = nowC
				beesmas26.captureNoiseCount = {}
				table.insert(beesmas26.anomalyLog, string.format("=== ANOMALY CAPTURE (%s @ %s) ===", tostring(reason or "Auto"), os.date("%H:%M:%S")))
				if #beesmas26.anomalyLog > 250 then
					table.remove(beesmas26.anomalyLog, 1)
				end

				local function watchCap(connKey, label, folder)
					if not folder then
						return
					end
					connections:Add(connKey, folder.ChildAdded:Connect(function(c)
						task.defer(function()
							if not beesmas26.captureActive or not c or not c.Parent then
								return
							end
							local n = c.Name
							if ignoredNames[n] then
								return
							end
							if label == "Particles" or label == "PoppablePlants" or label == "BrickBlooms" or label == "WS" then
								local pKey = label .. "_" .. n
								beesmas26.captureNoiseCount[pKey] = (beesmas26.captureNoiseCount[pKey] or 0) + 1
								if beesmas26.captureNoiseCount[pKey] > (label == "Particles" and 6 or (label == "WS" and 8 or 10)) then
									return
								end
							end
							local kids = {}
							for _, d in ipairs(c:GetDescendants()) do
								if #kids < 8 then
									table.insert(kids, d.Name .. "[" .. d.ClassName .. "]")
								end
							end
							pushAnomalyLine("ADD " .. label .. "." .. n .. "[" .. c.ClassName .. "] pos=" .. fmtInstPos(c) .. (#kids > 0 and (" kids=" .. table.concat(kids, ",")) or ""))
							if label == "Happenings" and n == "BambooMinigame" then
								watchCap("anomalyCapBamboo", "BambooMinigame", c)
							end
						end)
					end))
				end

				local hap = workspace:FindFirstChild("Happenings")
				watchCap("anomalyCapWS", "WS", workspace)
				watchCap("anomalyCapParticles", "Particles", workspace:FindFirstChild("Particles"))
				watchCap("anomalyCapHappenings", "Happenings", hap)
				watchCap("anomalyCapBamboo", "BambooMinigame", hap and hap:FindFirstChild("BambooMinigame"))
				watchCap("anomalyCapPoppable", "PoppablePlants", hap and hap:FindFirstChild("PoppablePlants"))
				watchCap("anomalyCapBrickBlooms", "BrickBlooms", hap and hap:FindFirstChild("BrickBlooms"))
				watchCap("anomalyCapRunes", "PlayerRunes", workspace:FindFirstChild("PlayerRunes"))

				local pg = localPlayer:FindFirstChild("PlayerGui")
				if pg then
					connections:Add("anomalyCapGui", pg.DescendantAdded:Connect(function(d)
						if not beesmas26.captureActive then
							return
						end
						local ln = string.lower(d.Name)
						if string.find(ln, "minigame", 1, true) or string.find(ln, "anomaly", 1, true) or string.find(ln, "sunflower", 1, true) or string.find(ln, "beam", 1, true) or string.find(ln, "bamboo", 1, true) or string.find(ln, "bramble", 1, true) then
							pushRemoteLine("GUI " .. d:GetFullName() .. "[" .. d.ClassName .. "]")
						end
					end))
				end

				logger.log(string.format("Anomaly capture started (%s, %ds)", tostring(reason or "Auto"), dur))
			end

			if beesmas26.refreshUi then
				pcall(beesmas26.refreshUi)
			end

			task.delay(dur, function()
				if beesmas26.captureActive and beesmas26.captureToken == myToken then
					beesmas26.stopAnomalyCapture(notifyWhenDone)
				end
			end)
		end

		function beesmas26.formatAnomalyExport()
			local out = { "=== BEESMAS 2026 ANOMALY & RUNE LOG ===" }
			local anom = state.lastAnomaly
			if type(anom) == "table" and anom.field then
				table.insert(out, string.format("LastAnomaly: %s | player=%s | text=%s", tostring(anom.field), tostring(anom.player), tostring(anom.text)))
			else
				table.insert(out, "LastAnomaly: None")
			end
			local runesFolder = workspace:FindFirstChild("PlayerRunes")
			if runesFolder and #runesFolder:GetChildren() > 0 then
				for _, r in ipairs(runesFolder:GetChildren()) do
					local info = beesmas26.describeRune(r)
					local attrs = {}
					for k, v in pairs(r:GetAttributes()) do
						table.insert(attrs, tostring(k) .. "=" .. tostring(v))
					end
					local coord = info.pos and string.format("%.1f,%.1f,%.1f", info.pos.X, info.pos.Y, info.pos.Z) or "?"
					table.insert(out, string.format("LiveRune: %s @ %s | timer=%s | pos=%s | attrs={%s}", tostring(info.name), tostring(info.field), tostring(info.timer), coord, table.concat(attrs, ",")))
				end
			else
				table.insert(out, "LiveRunes: 0")
			end
			table.insert(out, "--- REMOTE & GUI EVENTS (" .. #beesmas26.remoteLog .. ") ---")
			if #beesmas26.remoteLog == 0 then
				table.insert(out, "(No remote/GUI anomaly events yet)")
			else
				for _, line in ipairs(beesmas26.remoteLog) do
					table.insert(out, line)
				end
			end
			table.insert(out, "--- WORLD OBJECTS (" .. #beesmas26.anomalyLog .. ") ---")
			if #beesmas26.anomalyLog == 0 then
				table.insert(out, "(No world events captured yet)")
			else
				for _, line in ipairs(beesmas26.anomalyLog) do
					table.insert(out, line)
				end
			end
			local okSnap, snapLines = pcall(beesmas26.buildLiveWorldSnapshot)
			if okSnap and type(snapLines) == "table" and #snapLines > 0 then
				table.insert(out, "--- LIVE WORLD SNAPSHOT (" .. #snapLines .. ") ---")
				for _, line in ipairs(snapLines) do
					table.insert(out, line)
				end
			end
			return table.concat(out, "\n")
		end
