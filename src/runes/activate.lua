		local cachedLocalRunesMod = nil
		local cachedActivatablesRunes = nil

		local function getRunesModules()
			if not cachedLocalRunesMod then
				local lr = ReplicatedStorage:FindFirstChild("LocalRunes")
				if lr and secureCall then
					local okMod, mod = pcall(secureCall, require, lr)
					if okMod and type(mod) == "table" then
						cachedLocalRunesMod = mod
					end
				end
			end
			if not cachedActivatablesRunes then
				local act = ReplicatedStorage:FindFirstChild("Activatables")
				local ar = act and act:FindFirstChild("Runes")
				if ar and secureCall then
					local okAr, modAr = pcall(secureCall, require, ar)
					if okAr and type(modAr) == "table" then
						cachedActivatablesRunes = modAr
					end
				end
			end
			return cachedLocalRunesMod, cachedActivatablesRunes
		end

		local function readRunePromptRemote(runeModel)
			local mod = getRunesModules()
			if type(mod) ~= "table" or type(mod.GetButtonText) ~= "function" or not secureCall then
				return nil, nil, nil, nil
			end
			-- Always run via secureCall (isolated thread) so game require() calls never drop autofarmLoop's thread identity
			local okTxt, txt, col, disabled = pcall(secureCall, mod.GetButtonText, localPlayer, runeModel)
			if not okTxt or type(txt) ~= "string" then
				return nil, nil, nil, mod
			end
			return txt, col, disabled == true, mod
		end

		local function isRunePromptActivatable(txt, col, disabled)
			if disabled == true or col == "Red" then
				return false
			end
			local lpTxt = string.lower(tostring(txt or ""))
			return string.find(lpTxt, "activate the rune", 1, true) ~= nil
				and not string.find(lpTxt, "change", 1, true)
				and not string.find(lpTxt, "shard", 1, true)
				and not string.find(lpTxt, "silent", 1, true)
				and not string.find(lpTxt, "robo bear", 1, true)
				and not string.find(lpTxt, "cooldown", 1, true)
		end

		local function summarizeRuneSkipReason(txt)
			local raw = tostring(txt or "")
			local lp = string.lower(raw)
			if lp == "" then
				return "Silent", "Silent"
			end
			if string.find(lp, "change", 1, true) then
				return "Change shape", "Change shape"
			end
			if string.find(lp, "silent", 1, true) or string.find(lp, "combo", 1, true) or string.find(lp, "harmon", 1, true) then
				return "Thiếu Hive Combo", "Combo"
			end
			if string.find(lp, "shard", 1, true) then
				return "Thiếu Rune Shard", "Shard"
			end
			if string.find(lp, "robo bear", 1, true) then
				return "Đang chạy RBC", "RBC"
			end
			local mins, secs = string.match(raw, "(%d+):(%d+)")
			if mins and secs then
				return string.format("Cooldown %s:%s", mins, secs), "Cooldown"
			end
			if string.find(lp, "cooldown", 1, true) then
				return "Cooldown", "Cooldown"
			end
			local compact = string.gsub(raw, "%s+", " ")
			if #compact > 36 then
				compact = string.sub(compact, 1, 33) .. "..."
			end
			return compact, compact
		end

		local function logRuneSkipOnce(runeKey, fieldName, rawTxt)
			b26.lastRuneSkipReason = b26.lastRuneSkipReason or {}
			local reason, dedupeKey = summarizeRuneSkipReason(rawTxt)
			if b26.lastRuneSkipReason[runeKey] == dedupeKey then
				return
			end
			b26.lastRuneSkipReason[runeKey] = dedupeKey
			local shortField = string.gsub(tostring(fieldName or "?"), " Field$", "")
			logger.log(string.format("Rune: Skip %s (%s)", shortField, reason))
		end

		b26.tryActivateRune = function()
			if not cfg.toys.autoactivaterune or state.stop or b26.getActiveAnomaly(true) then
				return
			end
			local runesFolder = workspace:FindFirstChild("PlayerRunes")
			if not runesFolder then
				return
			end
			local bees = state.bees or 0
			local nowC = os.clock()
			local candidate = nil
			for _, child in ipairs(runesFolder:GetChildren()) do
				if child and child.Parent then
					local info = b26.describeRune(child)
					local fieldName = info and info.field or nil
					local okField = fieldName == "Rose Field" or fieldName == "Sunflower Field" or fieldName == "Bamboo Field"
					local okGate = (fieldName == "Sunflower Field")
						or (fieldName == "Bamboo Field" and bees >= 5)
						or (fieldName == "Rose Field" and bees >= 15)
					if okField and okGate and info.pos then
						local runeKey = tostring(child.Name) .. "|" .. tostring(info.shape or "")
						local nextCheck = b26.checkedRunes[runeKey]
						if not nextCheck or nowC >= nextCheck then
							-- Remote check via LocalRunes.GetButtonText(localPlayer, runeModel) BEFORE walking anywhere!
							local rTxt, rCol, rDis, lrMod = readRunePromptRemote(child)
							if rTxt ~= nil and rTxt ~= "" then
								if isRunePromptActivatable(rTxt, rCol, rDis) then
									if b26.lastRuneSkipReason then
										b26.lastRuneSkipReason[runeKey] = nil
									end
									candidate = { child = child, info = info, key = runeKey, remoteText = rTxt, lrMod = lrMod }
									break
								else
									-- Silent (no matching Hive Combo), on cooldown, or Change-shape only -> skip remotely without walking!
									local mins, secs = string.match(rTxt, "(%d+):(%d+)")
									local cdWait = (mins and secs) and math.clamp(tonumber(mins) * 60 + tonumber(secs) + 2, 15, 300) or 180
									b26.checkedRunes[runeKey] = nowC + cdWait
									logRuneSkipOnce(runeKey, info.field, rTxt)
								end
							else
								candidate = { child = child, info = info, key = runeKey, lrMod = lrMod }
								break
							end
						end
					end
				end
			end
			if not candidate then
				return
			end

			local info = candidate.info
			local runeKey = candidate.key
			local fieldPart = workspace.FlowerZones:FindFirstChild(info.field)
			if not fieldPart then
				b26.checkedRunes[runeKey] = os.clock() + 300
				return
			end

			local function getActivateButtonText()
				local actBtn = gameGui and gameGui.ActivateButton
				if typeof(actBtn) ~= "Instance" then
					local pg = localPlayer:FindFirstChild("PlayerGui")
					local sg = pg and pg:FindFirstChild("ScreenGui")
					actBtn = sg and sg:FindFirstChild("ActivateButton") or nil
				end
				if typeof(actBtn) == "Instance" and actBtn.Position.Y.Offset >= 0 then
					local tb = actBtn:FindFirstChild("TextBox")
					return tostring((tb and tb.Text) or (actBtn:IsA("TextButton") and actBtn.Text) or "")
				end
				return ""
			end

			logger.log(string.format("Rune: Walking to %s @ %s (%s)", tostring(info.name), tostring(info.field), tostring(candidate.remoteText or "check")))
			local basePart = candidate.child.PrimaryPart or candidate.child:FindFirstChild("Base")
			local runeCF = (basePart and basePart:IsA("BasePart")) and basePart.CFrame or candidate.child:GetPivot()
			local runePos = runeCF.Position
			-- Verified live: Base.CFrame.ZVector points outward from wall into field (REACH=14, REACH_HEIGHT=14)
			local frontPos = runePos + runeCF.ZVector * 6
			local fp, fs = fieldPart.Position, fieldPart.Size
			local hx = math.max(2, fs.X / 2 - 3)
			local hz = math.max(2, fs.Z / 2 - 3)
			local standPos = Vector3.new(
				math.clamp(frontPos.X, fp.X - hx, fp.X + hx),
				fp.Y + 3,
				math.clamp(frontPos.Z, fp.Z - hz, fp.Z + hz)
			)

			local function isInRuneReach()
				local r = getRootPart()
				if not r then
					return false
				end
				-- Pure math check matching verified Runes.Config (REACH=14, REACH_HEIGHT=14) with 0.5 st safety margin
				local d = r.Position - runePos
				return math.abs(d.Y) <= 13.5 and (d.X * d.X + d.Z * d.Z) <= (13.5 * 13.5)
			end

			local okWalk, walkErr = pcall(function()
				setField(info.field)
				-- Walk directly to front-of-wall standPos (never bypass movement)
				if not isInRuneReach() and distanceTo(standPos) > 10 then
					local okDirect = pcall(goTo, standPos, "Rune @ " .. tostring(info.field))
					if not okDirect and not isInRuneReach() and getFieldAt(getRootPart().Position) ~= currentField then
						goToField()
					end
				end
				local hum = getHumanoid()
				local moveStart = os.clock()
				while hum and candidate.child.Parent and not state.stop and os.clock() - moveStart < 8 do
					if isInRuneReach() and distanceTo(standPos, true) <= 6 then
						break
					end
					local txt = string.lower(getActivateButtonText())
					if isInRuneReach() and string.find(txt, "rune", 1, true) then
						break
					end
					hum:MoveTo(standPos)
					RunService.Heartbeat:Wait()
				end
				if hum and getRootPart() then
					hum:MoveTo(getRootPart().Position)
				end
				task.wait(0.25)
			end)

			if not okWalk or state.stop or not candidate.child.Parent then
				b26.checkedRunes[runeKey] = os.clock() + 45
				if not okWalk and walkErr ~= "return" then
					logger.warn("Rune walk aborted:", walkErr)
				end
				return
			end

			if not isInRuneReach() then
				local r = getRootPart()
				local dNow = r and (r.Position - runePos).Magnitude or -1
				b26.checkedRunes[runeKey] = os.clock() + 30
				logger.warn(string.format("Rune: Out of reach for %s @ %s (dist=%.1f)", tostring(info.name), tostring(info.field), dNow))
				return
			end

			local promptText, promptCol, promptDis, lrMod = readRunePromptRemote(candidate.child)
			if not promptText or promptText == "" then
				promptText = ""
				pcall(function()
					promptText = getActivateButtonText()
				end)
			end

			if isRunePromptActivatable(promptText, promptCol, promptDis) then
				b26.checkedRunes[runeKey] = os.clock() + 180
				logger.log(string.format("Rune: Activating %s @ %s (%s)", tostring(info.name), tostring(info.field), promptText))
				local modLR, modAR = getRunesModules()
				local triggered = false

				-- Method 1: Activatables.Runes.ButtonEffect (same official client path as Toys/NPCs/Hives, works on both Android & PC!)
				if modAR and type(modAR.ButtonEffect) == "function" and secureCall then
					local okEff, errEff = pcall(secureCall, modAR.ButtonEffect, localPlayer, candidate.child)
					if okEff then
						triggered = true
					else
						logger.warn("Rune ButtonEffect err:", errEff)
					end
				end

				-- Method 2: LocalRunes.Press fallback
				if not triggered and (modLR or lrMod) and type((modLR or lrMod).Press) == "function" and secureCall then
					local mPress = (modLR or lrMod).Press
					local okPr, errPr = pcall(secureCall, mPress, localPlayer, candidate.child)
					if okPr then
						triggered = true
					else
						logger.warn("Rune Press err:", errPr)
					end
				end

				-- Method 3: ActivateButton key press fallback (PC)
				task.wait(0.65)
				if candidate.child.Parent and not b26.getActiveAnomaly(true) then
					local t2, c2, d2 = readRunePromptRemote(candidate.child)
					if isRunePromptActivatable(t2, c2, d2) then
						pcall(function()
							input:pressActivateButton(true)
						end)
					end
				end

				-- Wait up to 8s right in the field for the ~4.7s Rune flight animation + Anomaly Start event
				-- so the bot never walks off to Boosters/Toys/another field before joining the Anomaly it just triggered!
				local waitStart = os.clock()
				while os.clock() - waitStart < 8.0 do
					if state.stop or b26.getActiveAnomaly(true) then
						break
					end
					if not RunService.Heartbeat:Wait() then
						break
					end
				end
			else
				b26.checkedRunes[runeKey] = os.clock() + 240
				logRuneSkipOnce(runeKey, info.field, promptText)
			end
		end
