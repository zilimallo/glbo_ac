			;(function()
				local trFolder = toys.AddFolder("Treasures & Runes", true)
				local statusLbl = trFolder.AddLabel("Treasures: ? | Live Runes: ?")
				local anomalyLbl = trFolder.AddLabel("Last Anomaly: None")
				local refreshLogsView = nil

				local function countClaimedTreasures()
					local claimed = 0
					pcall(function()
						local t = gameApi:Cache({ "Treasures" })
						if type(t) == "table" then
							for _ in pairs(t) do
								claimed += 1
							end
						end
					end)
					local colClaimed = (state.beesmas26 and state.beesmas26.claimedCollectiblesCount) or 0
					return math.max(claimed, colClaimed)
				end

				local function refreshStatus()
					local b26 = state.beesmas26
					local uncollected = 0
					for inst in pairs(tracked.treasures) do
						if inst and inst.Parent and (not b26 or b26.isTreasureVisible(inst)) then
							uncollected += 1
						end
					end
					local liveRunes = 0
					for inst in pairs(tracked.runes) do
						if inst and inst.Parent then
							liveRunes += 1
						end
					end
					local claimed = countClaimedTreasures()
					statusLbl.Text = string.format("Treasures left: %d (Claimed: %d) | Live Runes: %d", uncollected, claimed, liveRunes)

					local anom = state.lastAnomaly
					local actAnom = b26 and b26.getActiveAnomaly and b26.getActiveAnomaly() or nil
					local logCount = (b26 and type(b26.anomalyLog) == "table" and #b26.anomalyLog or 0) + (b26 and type(b26.remoteLog) == "table" and #b26.remoteLog or 0)
					if actAnom then
						if actAnom.kind == "Sunflower" and actAnom.level then
							anomalyLbl.Text = string.format("ACTIVE: Sunflower (L%d B%s %s) | Log: %d", tonumber(actAnom.level) or 1, tostring(actAnom.goodBeam or "?"), tostring(actAnom.phase), logCount)
						elseif actAnom.kind == "Bamboo" then
							anomalyLbl.Text = string.format("ACTIVE: Bamboo (%s %s) | Log: %d", tostring(actAnom.status or "?"), tostring(actAnom.phase), logCount)
						else
							anomalyLbl.Text = string.format("ACTIVE: %s (%s) | Log: %d", tostring(actAnom.field), tostring(actAnom.phase), logCount)
						end
					elseif b26 and b26.captureActive then
						local rem = math.max(0, math.ceil((b26.captureEnd or os.clock()) - os.clock()))
						anomalyLbl.Text = string.format("Capturing Anomaly (%ds) | Log: %d lines", rem, logCount)
					elseif type(anom) == "table" and anom.field then
						local ago = math.max(0, os.time() - (anom.time or os.time()))
						anomalyLbl.Text = string.format("Last: %s (%s, %ds) | Log: %d", tostring(anom.field), tostring(anom.player or "?"), ago, logCount)
					else
						anomalyLbl.Text = string.format("Last Anomaly: None | Log: %d lines", logCount)
					end
					if refreshLogsView then
						pcall(refreshLogsView)
					end
					return uncollected, claimed, liveRunes
				end

				if state.beesmas26 then
					state.beesmas26.refreshUi = refreshStatus
				end

				trFolder.AddSwitch("Auto Collect Hidden Treasures", nil, "toys", "hiddentreasures", {
					Tooltip = "Requires Toys enabled. Walks/Glides to unclaimed\npermanent hidden tokens in workspace.Collectibles\nand workspace.TreasureCollectibles (main map only).\nAutomatically skips gated or unreachable spots.",
				})

				local seenRuneSnapshots = {}
				local lastAutoRuneSig = ""

				local function getRuneRemoteTag(runeInst)
					local lr = ReplicatedStorage:FindFirstChild("LocalRunes")
					if not lr or not secureCall then
						return "?", false
					end
					local okMod, mod = pcall(secureCall, require, lr)
					if not okMod or type(mod) ~= "table" or type(mod.GetButtonText) ~= "function" then
						return "?", false
					end
					local okT, txt, col, dis = pcall(secureCall, mod.GetButtonText, localPlayer, runeInst)
					if not okT or type(txt) ~= "string" or txt == "" then
						return "?", false
					end
					local lp = string.lower(txt)
					if dis ~= true and col ~= "Red"
						and string.find(lp, "activate the rune", 1, true)
						and not string.find(lp, "change", 1, true)
						and not string.find(lp, "shard", 1, true)
						and not string.find(lp, "silent", 1, true)
						and not string.find(lp, "cooldown", 1, true) then
						return "READY", true
					elseif string.find(lp, "silent", 1, true) then
						return "Silent", false
					elseif string.find(lp, "change", 1, true) or string.find(lp, "shard", 1, true) then
						return "ShardOnly", false
					end
					return txt, false
				end

				local function scanLiveRunes(silentIfEmpty)
					local b26 = state.beesmas26
					for inst in pairs(tracked.runes) do
						if not inst or not inst.Parent then
							tracked.runes[inst] = nil
						end
					end
					local found = {}
					local sigParts = {}
					local readyLines = {}
					local folder = workspace:FindFirstChild("PlayerRunes")
					if folder then
						for _, child in ipairs(folder:GetChildren()) do
							local info = b26 and b26.describeRune(child) or { name = child.Name, field = "?", timer = "" }
							local tag, isReady = getRuneRemoteTag(child)
							info.statusTag = tag
							info.isReady = isReady
							tracked.runes[child] = info
							table.insert(found, info)
							table.insert(sigParts, tostring(info.name) .. "|" .. tostring(info.field) .. "|" .. tostring(info.shape or "") .. "|" .. tostring(tag))
							if b26 and type(b26.anomalyLog) == "table" and not seenRuneSnapshots[child] then
								seenRuneSnapshots[child] = true
								local attrs, kids = {}, {}
								for k, v in pairs(child:GetAttributes()) do
									table.insert(attrs, tostring(k) .. "=" .. tostring(v))
								end
								for _, d in ipairs(child:GetDescendants()) do
									if #kids < 12 then
										local ex = d:IsA("TextLabel") and ("='" .. d.Text .. "'") or (d:IsA("ValueBase") and ("=" .. tostring(d.Value)) or "")
										table.insert(kids, d.Name .. "[" .. d.ClassName .. "]" .. ex)
									end
								end
								local coord = info.pos and string.format("%.1f,%.1f,%.1f", info.pos.X, info.pos.Y, info.pos.Z) or "?"
								table.insert(b26.anomalyLog, string.format("%s RUNE_SCAN %s @ %s [%s] | timer=%s | pos=%s | attrs={%s} | kids=%s",
									os.date("[%H:%M:%S]"), tostring(info.name), tostring(info.field), tostring(tag), tostring(info.timer), coord,
									table.concat(attrs, ","), table.concat(kids, ",")))
								if #b26.anomalyLog > 250 then
									table.remove(b26.anomalyLog, 1)
								end
							end
						end
					end
					table.sort(sigParts)
					local curSig = table.concat(sigParts, ";")
					local comboDiscovered, comboActive = 0, 0
					pcall(function()
						local hc = gameApi:Cache({ "HiveCombos" })
						if type(hc) == "table" then
							if type(hc.Discovered) == "table" then
								for _ in pairs(hc.Discovered) do
									comboDiscovered += 1
								end
							end
							if type(hc.Active) == "table" then
								for _ in pairs(hc.Active) do
									comboActive += 1
								end
							end
						end
					end)
					refreshStatus()
					if #found == 0 then
						lastAutoRuneSig = ""
						if not silentIfEmpty then
							local msg = string.format("No active Runes right now.\nHive Combos: %d active / %d discovered", comboActive, comboDiscovered)
							logger.log(msg)
							ui.Notify("Live Runes", msg)
						end
						return
					end
					-- On automatic background scan, skip duplicate Console/toast spam when nothing changed
					if silentIfEmpty and curSig == lastAutoRuneSig then
						return
					end
					lastAutoRuneSig = curSig
					local lines = {}
					for i, r in ipairs(found) do
						local coord = r.pos and string.format("%.0f, %.0f, %.0f", r.pos.X, r.pos.Y, r.pos.Z) or "?"
						local tStr = (r.timer and r.timer ~= "") and (" | " .. r.timer) or ""
						local sStr = r.shape and (" | Shape=" .. tostring(r.shape)) or ""
						local line = string.format("[%s] %s @ %s%s%s (%s)", tostring(r.statusTag or "?"), tostring(r.name), tostring(r.field), tStr, sStr, coord)
						if not silentIfEmpty or r.isReady then
							logger.log((silentIfEmpty and "[Rune Ready] " or "Rune #" .. i .. ": ") .. line)
						end
						if r.isReady then
							table.insert(readyLines, line)
						end
						if i <= 6 then
							table.insert(lines, line)
						end
					end
					if not silentIfEmpty then
						table.insert(lines, string.format("Hive Combos: %d active / %d discovered", comboActive, comboDiscovered))
						ui.Notify("Live Runes (" .. #found .. ")", table.concat(lines, "\n"))
					elseif #readyLines > 0 then
						ui.Notify("Rune Ready (" .. #readyLines .. ")", table.concat(readyLines, "\n"))
					end
				end

				trFolder.AddSwitch("Auto Scan Runes (2m)", function(enabled)
					threads:Cancel("Auto Scan Runes")
					if enabled then
						threads:Add("Auto Scan Runes", function()
							task.wait(1)
							while cfg.toys.autoscanrunes do
								pcall(scanLiveRunes, true)
								task.wait(120)
							end
						end)
					end
				end, "toys", "autoscanrunes", {
					Tooltip = "Automatically scans PlayerRunes every 2 minutes,\nupdates status & anomaly log, and notifies\nwhenever a Rune is active.",
				})

				trFolder.AddSwitch("Auto Activate Rune", nil, "toys", "autoactivaterune", {
					Tooltip = "Walks to live Runes in PlayerRunes and presses [E]\nONLY when prompt says 'Activate the Rune'\n(never spends Rune Shards to change shape).",
				})

				trFolder.AddSwitch("Auto Rose Bramble Anomaly", nil, "toys", "autobramble", {
					Tooltip = "Walks to Rose Field during Bramble Anomaly,\nbreaks Brambles, dodges BrambleWaves, and\nloots Rosebud rewards (Red Extracts/Stingers/Wax).",
				})

				trFolder.AddSwitch("Auto Sunflower Beams Anomaly", nil, "toys", "autosunflower", {
					Tooltip = "Walks to Sunflower Field during Sunflower Beams\nAnomaly, tracks the Good Beam, dodges Red/Bad\nBeams to avoid Burn, and loots finale drops.",
				})

				trFolder.AddSwitch("Auto Bamboo Minigame Anomaly", nil, "toys", "autobamboo", {
					Tooltip = "Walks to Bamboo Field during Bamboo Minigame,\nfarms pollen to unlock Bamboo Shoots, spring-\nbounces up platforms & glides to claim Token.",
				})

				trFolder.AddSwitch("Auto Join Other Anomalies", nil, "toys", "autojoinanomaly", {
					Tooltip = "Walks to other unmapped Fields when an\nAnomaly triggers to farm & collect rewards.",
				})

				trFolder.AddButton("Scan Hidden Treasures", function()
					local b26 = state.beesmas26
					if b26 and b26.scanAllTreasures then
						b26.scanAllTreasures(true)
					end
					local found = {}
					for inst in pairs(tracked.treasures) do
						if inst and inst.Parent and (not b26 or b26.isTreasureVisible(inst)) then
							local info = b26 and b26.describeTreasure(inst) or { name = inst.Name, pos = nil }
							local dist = info.pos and math.floor(distanceTo(info.pos)) or -1
							table.insert(found, {
								name = info.name,
								pos = info.pos,
								dist = dist,
								open = (not b26 or not b26.isTreasureGateOpen or b26.isTreasureGateOpen(info.pos)),
							})
						end
					end
					table.sort(found, function(a, b)
						return a.dist < b.dist
					end)
					local _, claimed = refreshStatus()
					if #found == 0 then
						local st = b26 and b26.lastTreasureScanStats or nil
						local diag = st and string.format(" (Col=%d, claimed=%d, field=%d, oob=%d)", st.totalCol, st.claimed, st.inField, st.oob) or ""
						local hint = (st and st.totalCol == 0) and "\n(Collectibles=0: rejoin server if cleared by old Hide Tokens)" or ""
						logger.log(string.format("Hidden Treasures: 0 left on main map (%d claimed)%s.", claimed, diag))
						ui.Notify("Hidden Treasures", string.format("0 uncollected tokens left.\nClaimed: %d%s%s", claimed, diag, hint))
						return
					end
					local preview = {}
					for i, item in ipairs(found) do
						local coord = item.pos and string.format("%.0f, %.0f, %.0f", item.pos.X, item.pos.Y, item.pos.Z) or "?"
						local gateTag = item.open and "" or " [Locked]"
						local line = string.format("%s%s (%d st @ %s)", tostring(item.name), gateTag, item.dist, coord)
						logger.log("Treasure #" .. i .. ": " .. line)
						if i <= 6 then
							table.insert(preview, line)
						end
					end
					if #found > 6 then
						table.insert(preview, string.format("...and %d more (see Console)", #found - 6))
					end
					ui.Notify("Hidden Treasures (" .. #found .. " left)", table.concat(preview, "\n"))
				end, 170)

				trFolder.AddButton("Scan Live Runes", function()
					scanLiveRunes(false)
				end, 170)

				trFolder.AddButton("Snapshot Bamboo Now", function()
					local b26 = state.beesmas26
					if not b26 or not b26.takeWorldSnapshot then
						ui.Notify("Bamboo Snapshot", "Scanner unavailable.")
						return
					end
					b26.takeWorldSnapshot("Manual Bamboo Scan", true)
				end, 170)

				trFolder.AddButton("Copy Anomaly Log", function()
					local b26 = state.beesmas26
					if not b26 or not b26.formatAnomalyExport then
						ui.Notify("Anomaly Log", "Recorder unavailable.")
						return
					end
					local text = b26.formatAnomalyExport()
					local copyFn = setclipboard or toclipboard
					local totalLines = #b26.anomalyLog + #(b26.remoteLog or {})
					if copyFn then
						pcall(copyFn, text)
						ui.Notify("Anomaly Log", string.format("Copied %d lines (%d remote) to clipboard!", totalLines, #(b26.remoteLog or {})))
					else
						print(text)
						ui.Notify("Anomaly Log", "Clipboard unsupported; printed to console.")
					end
				end, 170)

				trFolder.AddButton("Capture 45s Now", function()
					local b26 = state.beesmas26
					if not b26 or not b26.startAnomalyCapture then
						return
					end
					b26.startAnomalyCapture("Manual", 45, true)
					ui.Notify("Anomaly Capture", "Recording for 45s...\nAuto-copies to clipboard when done.")
				end, 170)

				trFolder.AddButton("Clear Anomaly Log", function()
					local b26 = state.beesmas26
					if b26 then
						b26.anomalyLog = {}
						b26.remoteLog = {}
					end
					table.clear(seenRuneSnapshots)
					state.lastAnomaly = nil
					refreshStatus()
					ui.Notify("Anomaly Log", "Cleared live anomaly log.")
				end, 170)

				local logsFolder = toys.AddFolder("Recorded Anomaly Logs", true)
				local savedSummaryLbl = logsFolder.AddLabel("Saved: 0 | Remote: 0 | World: 0")
				local savedSelectedLbl = logsFolder.AddLabel("Selected: None")
				local savedSlotLbls = {}
				for i = 1, 6 do
					savedSlotLbls[i] = logsFolder.AddLabel(i == 1 and "  (No saved anomaly logs yet)" or "")
				end
				logsFolder.AddLabel("--- Latest Live Events ---")
				local liveSlotLbls = {}
				for i = 1, 4 do
					liveSlotLbls[i] = logsFolder.AddLabel(i == 1 and "  (Waiting for anomaly events)" or "")
				end

				local function clipLine(s, maxLen)
					local str = tostring(s or "")
					if #str > maxLen then
						return string.sub(str, 1, maxLen - 3) .. "..."
					end
					return str
				end

				refreshLogsView = function()
					local b26 = state.beesmas26
					local saved = b26 and type(b26.savedLogs) == "table" and b26.savedLogs or {}
					local rLog = b26 and type(b26.remoteLog) == "table" and b26.remoteLog or {}
					local wLog = b26 and type(b26.anomalyLog) == "table" and b26.anomalyLog or {}
					local nSaved = #saved
					savedSummaryLbl.Text = string.format("Saved: %d | Remote: %d | World: %d", nSaved, #rLog, #wLog)
					if nSaved == 0 then
						if b26 then
							b26.selectedLogIdx = 1
						end
						savedSelectedLbl.Text = "Selected: None"
						for i = 1, 6 do
							savedSlotLbls[i].Text = i == 1 and "  (No saved anomaly logs yet)" or ""
						end
					else
						local sel = math.clamp(tonumber(b26.selectedLogIdx) or 1, 1, nSaved)
						b26.selectedLogIdx = sel
						local curRec = saved[sel]
						savedSelectedLbl.Text = clipLine(string.format("Selected #%d/%d: [%s] %s (%dL)", sel, nSaved, tostring(curRec.time), tostring(curRec.title), tonumber(curRec.lines) or 0), 54)
						for i = 1, 6 do
							local rec = saved[i]
							if rec then
								local mark = (i == sel) and "> " or "  "
								savedSlotLbls[i].Text = clipLine(string.format("%s#%d [%s] %s (%dL)", mark, i, tostring(rec.time), tostring(rec.title), tonumber(rec.lines) or 0), 54)
							else
								savedSlotLbls[i].Text = ""
							end
						end
					end

					local recent = {}
					for i = #rLog, math.max(1, #rLog - 3), -1 do
						table.insert(recent, rLog[i])
					end
					if #recent < 4 then
						for i = #wLog, math.max(1, #wLog - (3 - #recent)), -1 do
							table.insert(recent, wLog[i])
						end
					end
					if #recent == 0 then
						for i = 1, 4 do
							liveSlotLbls[i].Text = i == 1 and "  (Waiting for anomaly events)" or ""
						end
					else
						for i = 1, 4 do
							liveSlotLbls[i].Text = recent[i] and clipLine("  " .. recent[i], 54) or ""
						end
					end
				end

				logsFolder.AddButton("Prev Saved Log", function()
					local b26 = state.beesmas26
					local n = b26 and type(b26.savedLogs) == "table" and #b26.savedLogs or 0
					if n == 0 then
						ui.Notify("Recorded Logs", "No saved logs yet.")
						return
					end
					b26.selectedLogIdx = ((tonumber(b26.selectedLogIdx) or 1) - 2) % n + 1
					refreshLogsView()
				end, 170)

				logsFolder.AddButton("Next Saved Log", function()
					local b26 = state.beesmas26
					local n = b26 and type(b26.savedLogs) == "table" and #b26.savedLogs or 0
					if n == 0 then
						ui.Notify("Recorded Logs", "No saved logs yet.")
						return
					end
					b26.selectedLogIdx = (tonumber(b26.selectedLogIdx) or 1) % n + 1
					refreshLogsView()
				end, 170)

				logsFolder.AddButton("Copy Selected Log", function()
					local b26 = state.beesmas26
					local saved = b26 and type(b26.savedLogs) == "table" and b26.savedLogs or {}
					if #saved == 0 then
						ui.Notify("Recorded Logs", "No saved logs to copy.")
						return
					end
					local sel = math.clamp(tonumber(b26.selectedLogIdx) or 1, 1, #saved)
					local rec = saved[sel]
					local copyFn = setclipboard or toclipboard
					if copyFn then
						pcall(copyFn, rec.text)
						ui.Notify("Recorded Logs", string.format("Copied #%d [%s] %s (%dL)!", sel, tostring(rec.time), tostring(rec.title), tonumber(rec.lines) or 0))
					else
						print(rec.text)
						ui.Notify("Recorded Logs", "Clipboard unsupported; printed to console.")
					end
				end, 170)

				logsFolder.AddButton("Copy All Saved Logs", function()
					local b26 = state.beesmas26
					local saved = b26 and type(b26.savedLogs) == "table" and b26.savedLogs or {}
					if #saved == 0 then
						ui.Notify("Recorded Logs", "No saved logs to copy.")
						return
					end
					local blocks = {}
					for i, rec in ipairs(saved) do
						table.insert(blocks, string.format("##### SAVED LOG #%d [%s] %s (%d lines) #####\n%s", i, tostring(rec.time), tostring(rec.title), tonumber(rec.lines) or 0, tostring(rec.text)))
					end
					local allText = table.concat(blocks, "\n\n")
					local copyFn = setclipboard or toclipboard
					if copyFn then
						pcall(copyFn, allText)
						ui.Notify("Recorded Logs", string.format("Copied all %d saved logs to clipboard!", #saved))
					else
						print(allText)
						ui.Notify("Recorded Logs", "Clipboard unsupported; printed to console.")
					end
				end, 170)

				logsFolder.AddButton("Clear Saved Logs", function()
					local b26 = state.beesmas26
					if b26 then
						b26.savedLogs = {}
						b26.selectedLogIdx = 1
					end
					refreshLogsView()
					ui.Notify("Recorded Logs", "Cleared saved log archive.")
				end, 170)

				task.spawn(function()
					task.wait(2)
					refreshStatus()
				end)
			end)()
