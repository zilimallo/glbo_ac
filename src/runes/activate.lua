		local cachedLocalRunesMod = nil

		local function readRunePromptRemote(runeModel)
			if not cachedLocalRunesMod then
				local lr = ReplicatedStorage:FindFirstChild("LocalRunes")
				if lr and secureCall then
					local okMod, mod = pcall(secureCall, require, lr)
					if okMod and type(mod) == "table" then
						cachedLocalRunesMod = mod
					end
				end
			end
			local mod = cachedLocalRunesMod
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
									candidate = { child = child, info = info, key = runeKey, remoteText = rTxt, lrMod = lrMod }
									break
								else
									-- Silent (no matching Hive Combo), on cooldown, or Change-shape only -> skip remotely without walking!
									local mins, secs = string.match(rTxt, "(%d+):(%d+)")
									local cdWait = (mins and secs) and math.clamp(tonumber(mins) * 60 + tonumber(secs) + 2, 15, 300) or 180
									b26.checkedRunes[runeKey] = nowC + cdWait
									logger.log(string.format("Rune: Skipped %s @ %s remotely (%s)", tostring(info.name), tostring(info.field), rTxt))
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
			local fp, fs = fieldPart.Position, fieldPart.Size
			local hx = math.max(2, fs.X / 2 - 4)
			local hz = math.max(2, fs.Z / 2 - 4)
			local standPos = Vector3.new(
				math.clamp(info.pos.X, fp.X - hx, fp.X + hx),
				fp.Y + 3,
				math.clamp(info.pos.Z, fp.Z - hz, fp.Z + hz)
			)

			local okWalk, walkErr = pcall(function()
				setField(info.field)
				-- Walk directly to standPos near the Rune (avoid detouring to far field center & falling off ledges)
				if distanceTo(standPos) > 12 then
					local okDirect = pcall(goTo, standPos, "Rune @ " .. tostring(info.field))
					if not okDirect and getFieldAt(getRootPart().Position) ~= currentField then
						goToField()
					end
				end
				local hum = getHumanoid()
				local moveStart = os.clock()
				while hum and candidate.child.Parent and not state.stop and os.clock() - moveStart < 6 do
					local d = distanceTo(standPos, true)
					if d <= 8 then
						break
					end
					local txt = string.lower(getActivateButtonText())
					if string.find(txt, "rune", 1, true) then
						break
					end
					hum:MoveTo(standPos)
					RunService.Heartbeat:Wait()
				end
				task.wait(0.35)
			end)

			if not okWalk or state.stop or not candidate.child.Parent then
				b26.checkedRunes[runeKey] = os.clock() + 60
				if not okWalk and walkErr ~= "return" then
					logger.warn("Rune walk aborted:", walkErr)
				end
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
				pcall(function()
					input:pressActivateButton(true)
				end)
				task.wait(0.6)
				if candidate.child.Parent and not b26.getActiveAnomaly(true) then
					local t2, c2, d2, m2 = readRunePromptRemote(candidate.child)
					if m2 and type(m2.Press) == "function" and secureCall and isRunePromptActivatable(t2, c2, d2) then
						pcall(secureCall, m2.Press, localPlayer, candidate.child)
					end
				end
				task.wait(1.5)
			else
				b26.checkedRunes[runeKey] = os.clock() + 240
				logger.log(string.format("Rune: Skipped %s @ %s (prompt='%s')", tostring(info.name), tostring(info.field), promptText ~= "" and promptText or "silent"))
			end
		end
