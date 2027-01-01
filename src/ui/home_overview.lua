	do (function()
		-- Modern, calm 2-column Home Overview & Quick Controls (synced 100% with uiLook.bind & Activity HUD)
		local homeLeft = controls.home.AddFolder("Session Overview")
		local homeControls = controls.home.AddFolder("Quick Controls")
		local homeRight = controls.home.AddFolder("Live Snapshot", true)

		-- Helper to add custom card inside a folder's Box (measured cleanly by folderApi.Toggle/Refresh)
		local function getFolderBox(tabKey, folderName)
			local tabScroll = uiParts[tabKey]
			if not tabScroll then return nil end
			for _, desc in ipairs(tabScroll:GetDescendants()) do
				if desc.Name == "Folder" and desc:FindFirstChild("TextButton") and desc.TextButton.Text == ("   " .. folderName) then
					return desc:FindFirstChild("Box")
				end
			end
			return nil
		end

		local leftBox = getFolderBox("Home", "Session Overview")
		local rightBox = getFolderBox("Home2", "Live Snapshot") or getFolderBox("Home", "Live Snapshot")

		local function makeCard(parent, height)
			local f = Instance.new("Frame")
			f.Name = "OverviewCard"
			f.BackgroundColor3 = Color3.fromRGB(27, 30, 36)
			f.BackgroundTransparency = 0.08
			f.BorderSizePixel = 0
			f.Size = UDim2.new(1, -15, 0, height)
			f.Parent = parent
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0, 6)
			c.Parent = f
			local s = Instance.new("UIStroke")
			s.Color = Color3.fromRGB(58, 66, 80)
			s.Transparency = 0.45
			s.Thickness = 1
			s.Parent = f
			return f, s
		end

		local function makeLbl(parent, text, font, sz, col, pos, size, align)
			local l = Instance.new("TextLabel")
			l.BackgroundTransparency = 1
			l.Font = font
			l.Text = text
			l.TextColor3 = col
			l.TextSize = sz
			l.TextXAlignment = align or Enum.TextXAlignment.Left
			l.TextTruncate = Enum.TextTruncate.AtEnd
			l.Position = pos
			l.Size = size
			l.Parent = parent
			return l
		end

		-- 1. Current Task Card (Left Column)
		local taskCard, taskStroke, taskPill, taskDetailLbl, taskElapsedLbl
		local statsCard, statsStroke
		local valUptime, valServer, valSession, valRate, valCurrent, valField, fieldStampImg
		local bagPctLbl, bagBarFill
		if leftBox then
			taskCard, taskStroke = makeCard(leftBox, 44)
			makeLbl(taskCard, "CURRENT TASK", Enum.Font.GothamBold, 9, Color3.fromRGB(136, 152, 174), UDim2.new(0, 10, 0, 5), UDim2.new(0.6, 0, 0, 12))
			taskElapsedLbl = makeLbl(taskCard, "", Enum.Font.GothamMedium, 10, Color3.fromRGB(148, 162, 180), UDim2.new(1, -68, 0, 5), UDim2.new(0, 58, 0, 12), Enum.TextXAlignment.Right)

			taskPill = Instance.new("TextLabel")
			taskPill.Name = "TaskPill"
			taskPill.BackgroundColor3 = Color3.fromRGB(38, 43, 52)
			taskPill.BorderSizePixel = 0
			taskPill.Font = Enum.Font.GothamBold
			taskPill.Text = "IDLE"
			taskPill.TextColor3 = Color3.fromRGB(168, 178, 192)
			taskPill.TextSize = 9
			taskPill.Position = UDim2.new(0, 10, 0, 22)
			taskPill.Size = UDim2.new(0, 56, 0, 16)
			taskPill.Parent = taskCard
			local tpC = Instance.new("UICorner")
			tpC.CornerRadius = UDim.new(0, 4)
			tpC.Parent = taskPill

			taskDetailLbl = makeLbl(taskCard, "Autofarm off", Enum.Font.GothamSemibold, 12, Color3.fromRGB(230, 236, 244), UDim2.new(0, 72, 0, 21), UDim2.new(1, -82, 0, 18))

			-- 2. Session Metrics Card (Left Column)
			statsCard, statsStroke = makeCard(leftBox, 142)
			local function addStatRow(idx, leftTitle, rightTitle)
				local y = 8 + (idx - 1) * 34
				makeLbl(statsCard, leftTitle, Enum.Font.GothamMedium, 10, Color3.fromRGB(144, 156, 172), UDim2.new(0, 10, 0, y), UDim2.new(0.48, -10, 0, 12))
				local lv = makeLbl(statsCard, "-", Enum.Font.GothamBold, 12, Color3.fromRGB(232, 238, 246), UDim2.new(0, 10, 0, y + 13), UDim2.new(0.48, -10, 0, 16))
				makeLbl(statsCard, rightTitle, Enum.Font.GothamMedium, 10, Color3.fromRGB(144, 156, 172), UDim2.new(0.52, 0, 0, y), UDim2.new(0.48, -10, 0, 12))
				local rv = makeLbl(statsCard, "-", Enum.Font.GothamBold, 12, Color3.fromRGB(232, 238, 246), UDim2.new(0.52, 0, 0, y + 13), UDim2.new(0.48, -10, 0, 16))
				return lv, rv
			end

			valSession, valRate = addStatRow(1, "Session Honey", "Honey / Hour")
			valSession.TextColor3 = Color3.fromRGB(142, 208, 166)
			valRate.TextColor3 = Color3.fromRGB(174, 162, 230)

			valCurrent, valUptime = addStatRow(2, "Current Honey", "Session Uptime")
			valCurrent.TextColor3 = Color3.fromRGB(228, 196, 124)

			valField, valServer = addStatRow(3, "Active Field", "Server Uptime")
			fieldStampImg = Instance.new("ImageLabel")
			fieldStampImg.Name = "FieldIcon"
			fieldStampImg.BackgroundTransparency = 1
			fieldStampImg.Position = UDim2.new(0, 10, 0, 89)
			fieldStampImg.Size = UDim2.new(0, 15, 0, 15)
			fieldStampImg.Visible = false
			fieldStampImg.Parent = statsCard

			-- Backpack mini-bar row inside statsCard
			makeLbl(statsCard, "Backpack", Enum.Font.GothamMedium, 10, Color3.fromRGB(144, 156, 172), UDim2.new(0, 10, 0, 112), UDim2.new(0, 64, 0, 13))
			bagPctLbl = makeLbl(statsCard, "0%", Enum.Font.GothamSemibold, 10, Color3.fromRGB(154, 196, 224), UDim2.new(1, -110, 0, 112), UDim2.new(0, 100, 0, 13), Enum.TextXAlignment.Right)
			local bagTrack = Instance.new("Frame")
			bagTrack.BackgroundColor3 = Color3.fromRGB(40, 46, 56)
			bagTrack.BorderSizePixel = 0
			bagTrack.Position = UDim2.new(0, 10, 0, 128)
			bagTrack.Size = UDim2.new(1, -20, 0, 6)
			bagTrack.Parent = statsCard
			local btC = Instance.new("UICorner")
			btC.CornerRadius = UDim.new(1, 0)
			btC.Parent = bagTrack
			bagBarFill = Instance.new("Frame")
			bagBarFill.BackgroundColor3 = Color3.fromRGB(118, 172, 214)
			bagBarFill.BorderSizePixel = 0
			bagBarFill.Size = UDim2.new(0, 0, 1, 0)
			bagBarFill.Parent = bagTrack
			local bfC = Instance.new("UICorner")
			bfC.CornerRadius = UDim.new(1, 0)
			bfC.Parent = bagBarFill
		end

		-- 3. Quick Controls (Left Column)
		controls["Stop Everything"] = homeControls.AddSwitch("Stop Everything", function(stop)
			if stop then
				state.stop = true
				state.break1 = true
				if state.gliderNav and state.gliderNav.setGliderState then
					pcall(state.gliderNav.setGliderState, false)
				end
				if threads:Get("Autofarm") then
					threads:Cancel("Autofarm")
				end
				stopMovement()
				if logger and logger.clearNav then
					logger.clearNav()
				end
				if logger and logger.hudPush then
					logger.hudPush("Info", "Stopped everything")
				end
			else
				for _, amuletName in ipairs({ "Moon Amulet", "Star Amulet", "Mutations", "Royal Jelly", "Gifted Basic", "Hive Leveler", "Hive Combos" }) do
					if not threads:Get("Auto " .. amuletName) then
						continue
					end
					ui.Notify("Warning", "Auto " .. amuletName .. " is still running")
					controls["Stop Everything"].Set(true)
					return
				end

				state.stop = nil
				state.break1 = nil
				if cfg.autofarm.enabled and not threads:Get("Autofarm") then
					threads:Add("Autofarm", autofarmLoop)
				end
				if logger and logger.hudPush then
					logger.hudPush("Info", "Resumed")
				end
			end

			if state.refreshRunStopButton then
				state.refreshRunStopButton(true)
			end
		end)

		homeControls.AddButton("Toggle Activity HUD", function()
			if controls["Show Activity HUD"] and controls["Show Activity HUD"].Set then
				controls["Show Activity HUD"].Set(not (logger and logger.hudVisible))
			elseif logger and logger.toggleHud then
				logger.toggleHud(not logger.hudVisible)
			end
		end, 146)

		homeControls.AddButton("Send Test Report", function()
			if discord.renderingGraph then
				ui.Notify("Discord graph", "Graph already rendering.")
				return
			end
			ui.Notify("Discord graph", "Rendering HD report...")
			task.spawn(function()
				local ok, sent, reason = pcall(discord.SendGraph, discord, true, false)
				ui.Notify("Discord graph", ok and sent and "Graph sent." or (ok and reason or "Could not prepare graph."))
			end)
		end, 146)

		-- 4. Right Column: Live Snapshot (Preset + Quest, Planters, Nectars)
		local questCard, questStroke, presetLbl, questLbl
		local planterCard, planterStroke, planterRows, planterEmptyLbl
		local nectarCard, nectarStroke, nectarBars = nil, nil, {}

		if rightBox then
			questCard, questStroke = makeCard(rightBox, 52)
			makeLbl(questCard, "PRESET & QUEST", Enum.Font.GothamBold, 9, Color3.fromRGB(136, 152, 174), UDim2.new(0, 10, 0, 5), UDim2.new(0.55, 0, 0, 12))
			presetLbl = makeLbl(questCard, "Preset 1", Enum.Font.GothamSemibold, 10, Color3.fromRGB(154, 192, 224), UDim2.new(0.55, 0, 0, 5), UDim2.new(0.45, -10, 0, 12), Enum.TextXAlignment.Right)
			questLbl = makeLbl(questCard, "No active quest", Enum.Font.GothamMedium, 11, Color3.fromRGB(214, 222, 232), UDim2.new(0, 10, 0, 22), UDim2.new(1, -20, 0, 24))
			questLbl.TextWrapped = true

			planterCard, planterStroke = makeCard(rightBox, 88)
			makeLbl(planterCard, "ACTIVE PLANTERS", Enum.Font.GothamBold, 9, Color3.fromRGB(136, 152, 174), UDim2.new(0, 10, 0, 5), UDim2.new(1, -20, 0, 12))
			planterEmptyLbl = makeLbl(planterCard, "No active planters", Enum.Font.Gotham, 11, Color3.fromRGB(142, 152, 168), UDim2.new(0, 10, 0, 38), UDim2.new(1, -20, 0, 18), Enum.TextXAlignment.Center)
			planterRows = {}
			for i = 1, 3 do
				local ry = 21 + (i - 1) * 21
				local rowF = Instance.new("Frame")
				rowF.BackgroundTransparency = 1
				rowF.Position = UDim2.new(0, 8, 0, ry)
				rowF.Size = UDim2.new(1, -16, 0, 19)
				rowF.Visible = false
				rowF.Parent = planterCard
				local ic = Instance.new("ImageLabel")
				ic.BackgroundTransparency = 1
				ic.Position = UDim2.new(0, 0, 0, 1)
				ic.Size = UDim2.new(0, 16, 0, 16)
				ic.Parent = rowF
				local nm = makeLbl(rowF, "", Enum.Font.GothamMedium, 10, Color3.fromRGB(216, 224, 234), UDim2.new(0, 20, 0, 1), UDim2.new(1, -76, 0, 16))
				local tm = makeLbl(rowF, "", Enum.Font.GothamSemibold, 10, Color3.fromRGB(154, 196, 176), UDim2.new(1, -54, 0, 1), UDim2.new(0, 54, 0, 16), Enum.TextXAlignment.Right)
				planterRows[i] = { frame = rowF, icon = ic, name = nm, time = tm }
			end

			nectarCard, nectarStroke = makeCard(rightBox, 108)
			makeLbl(nectarCard, "NECTARS", Enum.Font.GothamBold, 9, Color3.fromRGB(136, 152, 174), UDim2.new(0, 10, 0, 5), UDim2.new(1, -20, 0, 12))
			local nectarDefs = {
				{ name = "Comforting",   col = Color3.fromRGB(112, 164, 214) },
				{ name = "Motivating",   col = Color3.fromRGB(152, 134, 214) },
				{ name = "Satisfying",   col = Color3.fromRGB(204, 128, 162) },
				{ name = "Refreshing",   col = Color3.fromRGB(112, 188, 144) },
				{ name = "Invigorating", col = Color3.fromRGB(214, 122, 118) },
			}
			for i, nd in ipairs(nectarDefs) do
				local y = 21 + (i - 1) * 17
				makeLbl(nectarCard, nd.name, Enum.Font.GothamMedium, 10, Color3.fromRGB(184, 194, 208), UDim2.new(0, 10, 0, y), UDim2.new(0, 74, 0, 14))
				local tr = Instance.new("Frame")
				tr.BackgroundColor3 = Color3.fromRGB(40, 46, 56)
				tr.BorderSizePixel = 0
				tr.Position = UDim2.new(0, 86, 0, y + 4)
				tr.Size = UDim2.new(1, -128, 0, 6)
				tr.Parent = nectarCard
				local tc = Instance.new("UICorner")
				tc.CornerRadius = UDim.new(1, 0)
				tc.Parent = tr
				local fl = Instance.new("Frame")
				fl.BackgroundColor3 = nd.col
				fl.BorderSizePixel = 0
				fl.Size = UDim2.new(0, 0, 1, 0)
				fl.Parent = tr
				local fc = Instance.new("UICorner")
				fc.CornerRadius = UDim.new(1, 0)
				fc.Parent = fl
				local pl = makeLbl(nectarCard, "0%", Enum.Font.GothamSemibold, 10, Color3.fromRGB(174, 184, 198), UDim2.new(1, -38, 0, y), UDim2.new(0, 28, 0, 14), Enum.TextXAlignment.Right)
				nectarBars[i] = { name = nd.name, fill = fl, pct = pl }
			end
		end

		-- Live Appearance & Theme sync via uiLook.bind
		local cardRefs = {
			{ taskCard, taskStroke },
			{ statsCard, statsStroke },
			{ questCard, questStroke },
			{ planterCard, planterStroke },
			{ nectarCard, nectarStroke },
		}
		if uiLook and uiLook.bind and taskCard then
			uiLook.bind(taskCard, function(pal)
				for _, pair in ipairs(cardRefs) do
					if pair[1] then
						pair[1].BackgroundColor3 = pal.rowCol
						pair[1].BackgroundTransparency = pal.hasBgImage and 0.34 or 0.08
					end
					if pair[2] then
						pair[2].Color = pal.strokeCol
					end
				end
			end)
		end

		local function fmtPlanterRem(sec)
			sec = math.max(0, math.floor(sec or 0))
			if sec >= 3600 then
				return string.format("%dh%02dm", math.floor(sec / 3600), math.floor(sec / 60) % 60)
			elseif sec >= 60 then
				return string.format("%dm", math.floor(sec / 60))
			end
			return string.format("%ds", sec)
		end

		local lastFieldIcon = nil
		threads:Add("Stats", function()
			while task.wait(1) do
				local homeTab = uiParts and uiParts.Home
				if mobileToggleButton and mobileToggleButton.Visible and homeTab and homeTab.Parent then
					local now = os.clock()
					local elapsed = math.max(1, now - (state.start or now))
					local cs = localPlayer and localPlayer:FindFirstChild("CoreStats")
					local honeyObj = cs and cs:FindFirstChild("Honey")
					local curHoney = honeyObj and honeyObj.Value or 0
					local sesHoney = math.max(0, curHoney - (state.honeyatstart or curHoney))
					local hph = sesHoney / elapsed * 3600

					if taskPill and logger and logger.getTask then
						local t = logger.getTask(now)
						taskPill.Text = t.tag
						taskPill.BackgroundColor3 = t.bg
						taskPill.TextColor3 = t.fg
						taskDetailLbl.Text = t.detail
						taskElapsedLbl.Text = t.elapsedText
					end

					if valSession then
						valSession.Text = formatNumber(sesHoney)
						valRate.Text = formatNumber(hph) .. "/h"
						valCurrent.Text = formatNumber(curHoney)
						valUptime.Text = formatTime(elapsed)
						valServer.Text = formatTime(workspace.ServerTime.Value)

						local fName = currentFieldName or "-"
						valField.Text = fName
						if fieldStampImg and ui.Icons and fName ~= lastFieldIcon then
							lastFieldIcon = fName
							local img, col, bg = fName ~= "-" and ui.Icons.resolve(fName, "Field") or nil
							if img then
								ui.Icons.applyToImage(fieldStampImg, img, col, bg)
								fieldStampImg.Visible = true
								valField.Position = UDim2.new(0, 29, 0, 89)
								valField.Size = UDim2.new(0.48, -29, 0, 16)
							else
								fieldStampImg.Visible = false
								valField.Position = UDim2.new(0, 10, 0, 89)
								valField.Size = UDim2.new(0.48, -10, 0, 16)
							end
						end

						local pol = cs and cs:FindFirstChild("Pollen")
						local cap = cs and cs:FindFirstChild("Capacity")
						local pct = (pol and cap and cap.Value > 0) and math.clamp(pol.Value / cap.Value, 0, 1) or 0
						local bagCol = pct >= 0.96 and Color3.fromRGB(214, 130, 132)
							or pct >= 0.80 and Color3.fromRGB(218, 182, 114)
							or Color3.fromRGB(118, 172, 214)
						bagPctLbl.Text = (pol and cap and cap.Value > 0) and (formatNumber(pol.Value) .. " / " .. formatNumber(cap.Value) .. " (" .. math.floor(pct * 100) .. "%)") or "0%"
						bagPctLbl.TextColor3 = bagCol
						bagBarFill.Size = UDim2.new(pct, 0, 1, 0)
						bagBarFill.BackgroundColor3 = bagCol
					end

					if presetLbl then
						presetLbl.Text = tostring(state.config or "Preset 1")
						local qTxt = (cfg and cfg.autoquest and cfg.autoquest.enabled and state and state.activeQuestText)
						questLbl.Text = (type(qTxt) == "string" and qTxt ~= "") and qTxt or ((cfg and cfg.autoquest and cfg.autoquest.enabled) and "Auto Quest: Scanning..." or "Auto Quest off")
					end

					if planterRows then
						local pList = tracked and tracked.planters or {}
						local count = math.min(3, #pList)
						planterEmptyLbl.Visible = (count == 0)
						for i = 1, 3 do
							local row = planterRows[i]
							local item = pList[i]
							if item then
								row.frame.Visible = true
								local pName = tostring(item.name or "Planter")
								local shortField = item.field and string.gsub(string.gsub(string.gsub(item.field, " Field", ""), " Patch", ""), " Forest", "") or "?"
								local pctVal = item.percent and math.floor((tonumber(item.percent.Value) or 0) * 100) or 0
								row.name.Text = pName:gsub(" Planter", "") .. " · " .. shortField .. " (" .. pctVal .. "%)"
								local rem = discord and discord.planterRemainingSeconds and discord.planterRemainingSeconds(item)
								row.time.Text = rem and fmtPlanterRem(rem) or (pctVal .. "%")
								if ui.Icons and row.lastPlanter ~= pName then
									row.lastPlanter = pName
									local img, col, bg = ui.Icons.resolve(pName, "Planter")
									if img then
										ui.Icons.applyToImage(row.icon, img, col, bg)
										row.icon.Visible = true
									else
										row.icon.Visible = false
									end
								end
							else
								row.frame.Visible = false
							end
						end
					end

					for _, nb in ipairs(nectarBars) do
						local bObj = buffs and buffs.Nectar and buffs.Nectar[nb.name]
						local p = bObj and math.clamp(bObj.Size.Y.Scale, 0, 1) or 0
						nb.fill.Size = UDim2.new(p, 0, 1, 0)
						nb.pct.Text = tostring(math.floor(p * 100 + 0.5)) .. "%"
					end
				end
			end
		end)

		homeLeft.Toggle(true)
		homeControls.Toggle(true)
		homeRight.Toggle(true)
	end)() end
