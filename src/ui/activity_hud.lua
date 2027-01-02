	do (function()
		-- Compact, calm, draggable Activity & Debug HUD (toggleable via Debug > Show Activity HUD)
		if ScreenGui:FindFirstChild("ActivityHud") then
			ScreenGui.ActivityHud:Destroy()
		end

		local HUD_W = math.clamp(ScreenGui.AbsoluteSize.X - 24, 330, 404)
		local HUD_H = math.clamp(ScreenGui.AbsoluteSize.Y - 110, 260, 338)
		local HUD_COLLAPSED_H = 23
		local hudCollapsed = true
		local hudHistory = {}
		local hudAction = "Idle"
		local hudMode = ""

		local hudFrame = Instance.new("Frame")
		hudFrame.Name = "ActivityHud"
		hudFrame.Active = true
		hudFrame.BackgroundColor3 = color_
		hudFrame.BackgroundTransparency = 0.08
		hudFrame.BorderSizePixel = 0
		hudFrame.ClipsDescendants = true
		hudFrame.Position = UDim2.new(0, 14, 0, 56)
		hudFrame.Size = UDim2.new(0, HUD_W, 0, HUD_H)
		hudFrame.Visible = false
		hudFrame.ZIndex = 20
		hudFrame.Parent = ScreenGui

		local hudBgImg = Instance.new("ImageLabel")
		hudBgImg.Name = "AppearanceBg"
		hudBgImg.BackgroundTransparency = 1
		hudBgImg.BorderSizePixel = 0
		hudBgImg.Image = _G.background or ""
		hudBgImg.ImageTransparency = 0.52
		hudBgImg.ScaleType = Enum.ScaleType.Crop
		hudBgImg.Size = UDim2.new(1, 0, 1, 0)
		hudBgImg.Visible = (_G.background ~= nil and _G.background ~= "")
		hudBgImg.ZIndex = 20
		hudBgImg.Parent = hudFrame

		local hudCorner = Instance.new("UICorner")
		hudCorner.CornerRadius = UDim.new(0, 6)
		hudCorner.Parent = hudFrame

		local hudStroke = Instance.new("UIStroke")
		hudStroke.Color = Color3.fromRGB(58, 67, 82)
		hudStroke.Transparency = 0.48
		hudStroke.Thickness = 1
		hudStroke.Parent = hudFrame

		local hudBar = Instance.new("Frame")
		hudBar.Name = "Header"
		hudBar.BackgroundColor3 = uicolor
		hudBar.BackgroundTransparency = 0.08
		hudBar.BorderSizePixel = 0
		hudBar.Size = UDim2.new(1, 0, 0, HUD_COLLAPSED_H)
		hudBar.ZIndex = 21
		hudBar.Parent = hudFrame

		local hudBarCorner = Instance.new("UICorner")
		hudBarCorner.CornerRadius = UDim.new(0, 6)
		hudBarCorner.Parent = hudBar

		hudBar.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				if not dragState then
					dragState = {}
				end
				dragState[hudFrame] = { inp.Position, hudFrame.Position }
			end
		end)

		local statusDot = Instance.new("Frame")
		statusDot.BackgroundColor3 = Color3.fromRGB(130, 178, 212)
		statusDot.BorderSizePixel = 0
		statusDot.Position = UDim2.new(0, 7, 0, 8)
		statusDot.Size = UDim2.new(0, 6, 0, 6)
		statusDot.ZIndex = 22
		statusDot.Parent = hudBar
		local dotCorner = Instance.new("UICorner")
		dotCorner.CornerRadius = UDim.new(1, 0)
		dotCorner.Parent = statusDot

		local hudTitle = Instance.new("TextLabel")
		hudTitle.BackgroundTransparency = 1
		hudTitle.Font = Enum.Font.GothamSemibold
		hudTitle.Text = "Activity Debug"
		hudTitle.TextColor3 = Color3.fromRGB(224, 232, 240)
		hudTitle.TextSize = 11
		hudTitle.TextXAlignment = Enum.TextXAlignment.Left
		hudTitle.Position = UDim2.new(0, 18, 0, 0)
		hudTitle.Size = UDim2.new(1, -138, 0, 21)
		hudTitle.ZIndex = 22
		hudTitle.TextTruncate = Enum.TextTruncate.AtEnd
		hudTitle.Parent = hudBar

		local xyzBadge = Instance.new("TextLabel")
		xyzBadge.Name = "Coords"
		xyzBadge.BackgroundTransparency = 1
		xyzBadge.Font = Enum.Font.GothamMedium
		xyzBadge.Text = "0,0,0"
		xyzBadge.TextColor3 = Color3.fromRGB(158, 178, 202)
		xyzBadge.TextSize = 9
		xyzBadge.TextXAlignment = Enum.TextXAlignment.Right
		xyzBadge.Position = UDim2.new(1, -90, 0, 0)
		xyzBadge.Size = UDim2.new(0, 64, 0, 21)
		xyzBadge.ZIndex = 22
		xyzBadge.TextTruncate = Enum.TextTruncate.AtEnd
		xyzBadge.Parent = hudBar

		local minBtn = Instance.new("TextButton")
		minBtn.AutoButtonColor = false
		minBtn.BackgroundColor3 = color_3
		minBtn.BorderSizePixel = 0
		minBtn.Font = Enum.Font.GothamBold
		minBtn.Text = "+"
		minBtn.TextColor3 = Color3.fromRGB(210, 218, 228)
		minBtn.TextSize = 11
		minBtn.Position = UDim2.new(1, -21, 0, 3)
		minBtn.Size = UDim2.new(0, 16, 0, 15)
		minBtn.ZIndex = 22
		minBtn.Parent = hudBar
		local minCorner = Instance.new("UICorner")
		minCorner.CornerRadius = UDim.new(0, 4)
		minCorner.Parent = minBtn

		local hudBody = Instance.new("Frame")
		hudBody.BackgroundTransparency = 1
		hudBody.Visible = false
		hudBody.Position = UDim2.new(0, 7, 0, 26)
		hudBody.Size = UDim2.new(1, -14, 1, -30)
		hudBody.ZIndex = 21
		hudBody.Parent = hudFrame

		local copyBtn = Instance.new("TextButton")
		copyBtn.AutoButtonColor = false
		copyBtn.BackgroundColor3 = color_3
		copyBtn.BorderSizePixel = 0
		copyBtn.Font = Enum.Font.GothamMedium
		copyBtn.Text = "Copy"
		copyBtn.TextColor3 = Color3.fromRGB(208, 216, 226)
		copyBtn.TextSize = 11
		copyBtn.Position = UDim2.new(0, 78, 1, -22)
		copyBtn.Size = UDim2.new(0, 56, 0, 21)
		copyBtn.ZIndex = 24
		copyBtn.Parent = hudBody
		local copyCorner = Instance.new("UICorner")
		copyCorner.CornerRadius = UDim.new(0, 5)
		copyCorner.Parent = copyBtn
		local copyStroke = Instance.new("UIStroke")
		copyStroke.Color = Color3.fromRGB(58, 67, 82)
		copyStroke.Transparency = 0.45
		copyStroke.Thickness = 1
		copyStroke.Parent = copyBtn

		-- Debug-focused chrome: customizable 1-or-2-line collapsed bar + dense 3-line debug summary (packed in closure for Luau local limit)
		local function buildHudOverview()
			local o = {}

			o.barDefs = {
				{ key = "MoveState", label = "Bar: Move State (Glider/Cannon/Walk)", def = true,  row = 1 },
				{ key = "Action",    label = "Bar: Current Action",                  def = true,  row = 1 },
				{ key = "Bag",       label = "Bar: Bag %",                           def = true,  row = 1 },
				{ key = "XYZ",       label = "Bar: Coords XYZ",                      def = true,  row = 1 },
				{ key = "Task",      label = "Bar: Current Task",                    def = true,  row = 2 },
				{ key = "PrioToken", label = "Bar: Priority Token",                  def = true,  row = 2 },
				{ key = "Quest",     label = "Bar: Active Quest",                    def = true,  row = 2 },
				{ key = "Field",     label = "Bar: Field Name",                      def = false, row = 2 },
				{ key = "SpeedFPS",  label = "Bar: Speed & FPS",                     def = false, row = 2 },
				{ key = "Stalls",    label = "Bar: Stall Count",                     def = false, row = 2 },
				{ key = "HoneyHr",   label = "Bar: Honey / hr",                      def = false, row = 2 },
			}
			o.barDefaults = {}
			for _, d in ipairs(o.barDefs) do
				o.barDefaults[d.key] = d.def
			end
			o.barEnabled = function(key)
				local t = cfg and cfg.misc and cfg.misc.hudBarFields
				if type(t) == "table" and t[key] ~= nil then
					return t[key] == true
				end
				return o.barDefaults[key] == true
			end
			o.hasRow2 = function()
				for _, d in ipairs(o.barDefs) do
					if d.row == 2 and o.barEnabled(d.key) then
						return true
					end
				end
				return false
			end
			o.getCollapsedW = function()
				return math.clamp(ScreenGui.AbsoluteSize.X - 36, 265, 356)
			end
			o.getCollapsedH = function()
				return o.hasRow2() and 37 or 23
			end

			-- Row 1 right badges (compact, dynamically positioned based on enabled Bar fields)
			statusDot.Position = UDim2.new(0, 7, 0, 8)
			minBtn.Position = UDim2.new(1, -21, 0, 3)

			local bagPill = Instance.new("TextLabel")
			bagPill.Name = "BagPill"
			bagPill.BackgroundColor3 = Color3.fromRGB(38, 46, 58)
			bagPill.BackgroundTransparency = 0.25
			bagPill.BorderSizePixel = 0
			bagPill.Font = Enum.Font.GothamSemibold
			bagPill.Text = "0%"
			bagPill.TextColor3 = Color3.fromRGB(168, 202, 226)
			bagPill.TextSize = 9
			bagPill.Position = UDim2.new(1, -124, 0, 4)
			bagPill.Size = UDim2.new(0, 29, 0, 13)
			bagPill.ZIndex = 22
			bagPill.Parent = hudBar
			local bpCorner = Instance.new("UICorner")
			bpCorner.CornerRadius = UDim.new(0, 3)
			bpCorner.Parent = bagPill
			o.bagPill = bagPill

			xyzBadge.Position = UDim2.new(1, -90, 0, 0)
			xyzBadge.Size = UDim2.new(0, 64, 0, 21)
			hudTitle.Position = UDim2.new(0, 18, 0, 0)
			hudTitle.Size = UDim2.new(1, -146, 0, 21)

			-- Row 2 customizable compact debug strip (visible only when collapsed & >= 1 row-2 bar field enabled)
			local subBar = Instance.new("TextLabel")
			subBar.Name = "SubBar"
			subBar.BackgroundTransparency = 1
			subBar.Font = Enum.Font.GothamMedium
			subBar.Text = ""
			subBar.TextColor3 = Color3.fromRGB(164, 196, 184)
			subBar.TextSize = 9
			subBar.TextXAlignment = Enum.TextXAlignment.Left
			subBar.TextTruncate = Enum.TextTruncate.AtEnd
			subBar.Position = UDim2.new(0, 8, 0, 20)
			subBar.Size = UDim2.new(1, -16, 0, 15)
			subBar.Visible = false
			subBar.ZIndex = 22
			subBar.Parent = hudBar
			o.subBar = subBar

			-- Slim 2px pollen bar along bottom of header
			local hdrTrack = Instance.new("Frame")
			hdrTrack.Name = "HdrBagTrack"
			hdrTrack.BackgroundColor3 = Color3.fromRGB(44, 52, 64)
			hdrTrack.BackgroundTransparency = 0.35
			hdrTrack.BorderSizePixel = 0
			hdrTrack.Position = UDim2.new(0, 0, 1, -2)
			hdrTrack.Size = UDim2.new(1, 0, 0, 2)
			hdrTrack.ZIndex = 23
			hdrTrack.Parent = hudBar
			local hdrFill = Instance.new("Frame")
			hdrFill.Name = "Fill"
			hdrFill.BackgroundColor3 = Color3.fromRGB(118, 168, 210)
			hdrFill.BorderSizePixel = 0
			hdrFill.Size = UDim2.new(0, 0, 1, 0)
			hdrFill.ZIndex = 24
			hdrFill.Parent = hdrTrack
			o.hdrFill = hdrFill

			o.getExpandedTitle = function()
				local lookTitle = (cfg and cfg.look and type(cfg.look.title) == "string" and cfg.look.title ~= "") and cfg.look.title
					or (uiLook and (uiLook.title or uiLook.defaultTitle))
					or "z1 BSS (Test Version)"
				return lookTitle .. " / HUD"
			end

			o.applyAppearance = function(look)
				local themeObj = state and state.theme and state.theme.current ~= "Default" and state.theme.themes and state.theme.themes[state.theme.current] or nil
				local tc = themeObj and themeObj.colors or nil
				local hasCustom = (type(look) == "table" and look.custom == true) or (_G.atlaslookcolor == true)
				local barCol = (tc and tc.header) or (hasCustom and uicolor) or uicolor
				local bgCol = (tc and tc.bg) or color_
				local sumCol = (tc and tc.row) or color_2
				local btnCol = (tc and tc.header) or color_3
				local strokeCol = (tc and tc.divider) or (hasCustom and uicolor) or Color3.fromRGB(58, 67, 82)

				hudFrame.BackgroundColor3 = bgCol
				hudBar.BackgroundColor3 = barCol
				hudStroke.Color = strokeCol
				o.container.BackgroundColor3 = sumCol
				minBtn.BackgroundColor3 = btnCol
				copyBtn.BackgroundColor3 = btnCol
				if o.recBtnRef and not (o.isRecActive and o.isRecActive()) then
					o.recBtnRef.BackgroundColor3 = btnCol
				end
				if o.editBtnRef then
					o.editBtnRef.BackgroundColor3 = btnCol
				end
				o.btnStockColor = btnCol

				-- Auto-contrast text on header if user picks a bright RGB UI color
				local lum = 0.299 * barCol.R + 0.587 * barCol.G + 0.114 * barCol.B
				local lightBg = lum > 0.66
				hudTitle.TextColor3 = lightBg and Color3.fromRGB(24, 28, 34) or Color3.fromRGB(224, 232, 240)
				xyzBadge.TextColor3 = lightBg and Color3.fromRGB(48, 56, 68) or Color3.fromRGB(168, 186, 208)
				o.subBar.TextColor3 = lightBg and Color3.fromRGB(36, 52, 46) or Color3.fromRGB(164, 196, 184)

				-- Background image sync from Config > Appearance
				local bgStr = (type(look) == "table" and type(look.background) == "string") and string.gsub(look.background, "%s", "") or (_G.background or "")
				if tonumber(bgStr) then
					bgStr = "rbxassetid://" .. bgStr
				end
				o.hasBgImage = bgStr ~= ""
				hudBgImg.Image = bgStr
				hudBgImg.Visible = o.hasBgImage and not hudCollapsed
				o.container.BackgroundTransparency = o.hasBgImage and 0.36 or 0.08

				if not hudCollapsed then
					hudTitle.Text = o.getExpandedTitle()
				end
			end

			o.layoutHeader = function(isCollapsed)
				local showXyz = (not isCollapsed) or o.barEnabled("XYZ")
				local showBag = (not isCollapsed) or o.barEnabled("Bag")
				xyzBadge.Visible = showXyz
				bagPill.Visible = showBag
				local rightUsed = 25
				if showXyz then
					xyzBadge.Position = UDim2.new(1, -(rightUsed + 64), 0, 0)
					rightUsed += 67
				end
				if showBag then
					bagPill.Position = UDim2.new(1, -(rightUsed + 29), 0, 4)
					rightUsed += 33
				end
				hudTitle.Size = UDim2.new(1, -(18 + rightUsed + 4), 0, 21)
				local useRow2 = isCollapsed and o.hasRow2()
				subBar.Visible = useRow2
				hudBar.Size = UDim2.new(1, 0, 0, useRow2 and 37 or 23)
				hudFrame.BackgroundTransparency = isCollapsed and 0.14 or 0.06
				hudBgImg.Visible = (o.hasBgImage == true) and not isCollapsed
			end

			-- Compact 4-line Debug Summary box (74px total: Current Task + Live Action + Prio/Quest + Metrics)
			local wrap = Instance.new("Frame")
			wrap.Name = "DebugSummary"
			wrap.BackgroundColor3 = Color3.fromRGB(27, 31, 38)
			wrap.BackgroundTransparency = 0.08
			wrap.BorderSizePixel = 0
			wrap.Position = UDim2.new(0, 0, 0, 0)
			wrap.Size = UDim2.new(1, 0, 0, 74)
			wrap.ZIndex = 22
			wrap.Parent = hudBody
			local wc = Instance.new("UICorner")
			wc.CornerRadius = UDim.new(0, 5)
			wc.Parent = wrap
			local ws = Instance.new("UIStroke")
			ws.Color = Color3.fromRGB(50, 58, 72)
			ws.Transparency = 0.45
			ws.Thickness = 1
			ws.Parent = wrap
			o.container = wrap

			local taskPill = Instance.new("TextLabel")
			taskPill.Name = "TaskPill"
			taskPill.BackgroundColor3 = Color3.fromRGB(38, 43, 52)
			taskPill.BorderSizePixel = 0
			taskPill.Font = Enum.Font.GothamBold
			taskPill.Text = "IDLE"
			taskPill.TextColor3 = Color3.fromRGB(168, 178, 192)
			taskPill.TextSize = 9
			taskPill.Position = UDim2.new(0, 7, 0, 4)
			taskPill.Size = UDim2.new(0, 54, 0, 15)
			taskPill.ZIndex = 23
			taskPill.Parent = wrap
			local tpCorner = Instance.new("UICorner")
			tpCorner.CornerRadius = UDim.new(0, 4)
			tpCorner.Parent = taskPill
			o.taskPill = taskPill

			local taskDetail = Instance.new("TextLabel")
			taskDetail.Name = "TaskDetail"
			taskDetail.BackgroundTransparency = 1
			taskDetail.Font = Enum.Font.GothamSemibold
			taskDetail.Text = "Idle"
			taskDetail.TextColor3 = Color3.fromRGB(228, 235, 244)
			taskDetail.TextSize = 11
			taskDetail.TextXAlignment = Enum.TextXAlignment.Left
			taskDetail.TextTruncate = Enum.TextTruncate.AtEnd
			taskDetail.Position = UDim2.new(0, 66, 0, 3)
			taskDetail.Size = UDim2.new(1, -166, 0, 16)
			taskDetail.ZIndex = 23
			taskDetail.Parent = wrap
			o.taskDetail = taskDetail

			local taskElapsed = Instance.new("TextLabel")
			taskElapsed.Name = "TaskElapsed"
			taskElapsed.BackgroundTransparency = 1
			taskElapsed.Font = Enum.Font.GothamMedium
			taskElapsed.Text = ""
			taskElapsed.TextColor3 = Color3.fromRGB(152, 166, 184)
			taskElapsed.TextSize = 9
			taskElapsed.TextXAlignment = Enum.TextXAlignment.Right
			taskElapsed.Position = UDim2.new(1, -98, 0, 4)
			taskElapsed.Size = UDim2.new(0, 38, 0, 15)
			taskElapsed.ZIndex = 23
			taskElapsed.Parent = wrap
			o.taskElapsed = taskElapsed

			local function makeSumLine(y, h, font, sz, col, rightMargin)
				local l = Instance.new("TextLabel")
				l.BackgroundTransparency = 1
				l.Font = font
				l.Text = ""
				l.TextColor3 = col
				l.TextSize = sz
				l.TextXAlignment = Enum.TextXAlignment.Left
				l.TextTruncate = Enum.TextTruncate.AtEnd
				l.Position = UDim2.new(0, 8, 0, y)
				l.Size = UDim2.new(1, -(16 + (rightMargin or 0)), 0, h)
				l.ZIndex = 23
				l.Parent = wrap
				return l
			end

			o.line1 = makeSumLine(21, 16, Enum.Font.GothamMedium, 10, Color3.fromRGB(204, 216, 230), 0)
			o.line2 = makeSumLine(38, 16, Enum.Font.GothamMedium, 10, Color3.fromRGB(160, 204, 186), 0)
			o.line3 = makeSumLine(55, 15, Enum.Font.Gotham, 10, Color3.fromRGB(164, 178, 196), 0)

			local stateBadge = Instance.new("TextLabel")
			stateBadge.BackgroundColor3 = Color3.fromRGB(34, 52, 45)
			stateBadge.BorderSizePixel = 0
			stateBadge.Font = Enum.Font.GothamSemibold
			stateBadge.Text = "IDLE"
			stateBadge.TextColor3 = Color3.fromRGB(168, 178, 192)
			stateBadge.TextSize = 9
			stateBadge.Position = UDim2.new(1, -56, 0, 4)
			stateBadge.Size = UDim2.new(0, 48, 0, 15)
			stateBadge.ZIndex = 23
			stateBadge.Parent = wrap
			local sbCorner = Instance.new("UICorner")
			sbCorner.CornerRadius = UDim.new(0, 4)
			sbCorner.Parent = stateBadge
			o.stateBadge = stateBadge

			o.getMoveState = function(hum, root, actionText, speed, idle)
				if not hum or not root or hum.Health <= 0 then
					return "Dead"
				end
				if state and state.gliderNav and state.gliderNav.hasActiveGlider and state.gliderNav.hasActiveGlider() then
					return "Glider"
				end
				if string.sub(actionText, 1, 9) == "Cannon > " or (state and state.navStep and string.find(state.navStep, "Cannon", 1, true)) then
					return "Cannon"
				end
				local st = hum:GetState()
				local vy = root.AssemblyLinearVelocity.Y
				if st == Enum.HumanoidStateType.Jumping or (st == Enum.HumanoidStateType.Freefall and vy > 6) then
					return "Jump"
				elseif st == Enum.HumanoidStateType.Freefall then
					return "Fall"
				elseif st == Enum.HumanoidStateType.Climbing then
					return "Climb"
				elseif st == Enum.HumanoidStateType.Swimming then
					return "Swim"
				elseif speed >= 1.2 then
					return string.format("Walk %.0f", speed)
				elseif idle >= 0.8 then
					return string.format("Idle %.1fs", idle)
				end
				return "Idle"
			end

			o.barToggles = {}
			o.makeSectionHeader = function(parent, text, order)
				local lbl = Instance.new("TextLabel")
				lbl.BackgroundTransparency = 1
				lbl.Font = Enum.Font.GothamBold
				lbl.Text = text
				lbl.TextColor3 = Color3.fromRGB(142, 168, 198)
				lbl.TextSize = 10
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				lbl.Size = UDim2.new(1, -7, 0, 18)
				lbl.LayoutOrder = order
				lbl.ZIndex = 23
				lbl.Parent = parent
				return lbl
			end

			o.layoutHeader(false)
			return o
		end

		local uiCards = buildHudOverview()

		local function makeHudLine(yPos, height, font, size, color, initialText)
			local lbl = Instance.new("TextLabel")
			lbl.BackgroundTransparency = 1
			lbl.Font = font
			lbl.Text = initialText or ""
			lbl.TextColor3 = color
			lbl.TextSize = size
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.TextTruncate = Enum.TextTruncate.AtEnd
			lbl.Position = UDim2.new(0, 0, 0, yPos)
			lbl.Size = UDim2.new(1, 0, 0, height)
			lbl.ZIndex = 22
			lbl.Parent = hudBody
			return lbl
		end

		local actionLbl = makeHudLine(0, 16, Enum.Font.GothamSemibold, 12, Color3.fromRGB(178, 208, 232), "Now: Idle")
		local metaLbl = makeHudLine(38, 15, Enum.Font.Gotham, 11, Color3.fromRGB(164, 174, 188), "Field: - | Move: - | Bag: 0% | XYZ: -")
		local currentTaskLbl = makeHudLine(55, 15, Enum.Font.GothamMedium, 11, Color3.fromRGB(174, 212, 196), "Task: Idle")
		local recentTaskLbl = makeHudLine(55, 15, Enum.Font.Gotham, 10, Color3.fromRGB(152, 168, 184), "Recent: -")
		local tasksLbl = makeHudLine(55, 15, Enum.Font.Gotham, 11, Color3.fromRGB(152, 184, 166), "Threads: -")

		local diagLines = {}
		for i=1,7 do
			diagLines[i] = makeHudLine(72+(i-1)*16,15,Enum.Font.Gotham,11,Color3.fromRGB(169,202,223),"")
		end
		local divider = Instance.new("Frame")
		divider.BackgroundColor3 = Color3.fromRGB(60, 69, 82)
		divider.BackgroundTransparency = 0.45
		divider.BorderSizePixel = 0
		divider.Position = UDim2.new(0, 0, 0, 186)
		divider.Size = UDim2.new(1, 0, 0, 1)
		divider.ZIndex = 22
		divider.Parent = hudBody

		local logSlots = {}
		for i = 1, 5 do
			logSlots[i] = makeHudLine(192 + (i - 1) * 16, 15, Enum.Font.Gotham, 11, Color3.fromRGB(204, 211, 220), "")
		end

		local function levelColor(lvl)
			if lvl == "Error" then
				return Color3.fromRGB(226, 142, 142)
			elseif lvl == "Warn" then
				return Color3.fromRGB(232, 196, 128)
			end
			return Color3.fromRGB(204, 211, 220)
		end

		local function renderHudLogs()
			local total = #hudHistory
			local startIdx = math.max(1, total - 4)
			for slot = 1, 5 do
				local entry = hudHistory[startIdx + slot - 1]
				if entry then
					logSlots[slot].Text = entry.text
					logSlots[slot].TextColor3 = entry.color
				else
					logSlots[slot].Text = ""
				end
			end
		end

		-- Diagnostics stay local. Record & Copy live inside the expanded panel so the collapsed bar stays spacious.
		local recBtn = copyBtn:Clone()
		recBtn.Name = "Record"
		recBtn.Position = UDim2.new(0, 0, 1, -22)
		recBtn.Size = UDim2.new(0, 74, 0, 21)
		recBtn.Text = "Rec"
		recBtn.ZIndex = 24
		recBtn.Parent = hudBody
		local motionLbl = makeHudLine(19, 16, Enum.Font.GothamMedium, 11, Color3.fromRGB(168,204,190), "")
		local fileLbl = makeHudLine(247, 16, Enum.Font.Gotham, 10, Color3.fromRGB(152,164,180), "Record starts a local log. Stop saves it.")
		local rec = { active=false, lines={}, part=1, busy=false, sizes={} }
		local motion = { fps=0, frames=0, stalls=0, speed=0, idle=0, last=0, lastStats=0 }
		local activity = { label="", expires=0, modeUntil=0, started=0 }
		local function clockText(sec)
			return string.format("%02d:%02d", math.floor(sec/60), math.floor(sec%60))
		end

		local sections={"Activity","Movement","Field & bag","Tasks","Token decisions","Star Saw","Console"}
		table.insert(sections,"Damage")
		local sources={}
		local function group(name,keys)
			table.insert(sections,name)
			sources[name]=string.split(keys," ")
		end
		group("Token objects","tokens tokenlink")
		group("Dupes & Smiley","dupedbear dupedsmiley dupedtokens")
		group("Precise & marks","precise precise2 precisemark marks triangulate")
		group("Field effects","flames balloons bubbles clouds petals fuzzbombs blooms leaves showers lobs")
		group("Coconuts & abilities","coconuts combococonuts puppyball guiding meteors")
		group("Field events","planters sprouts puffshrooms stickers fireflies sprinklers totems runes treasures")
		group("Enemies","mobs aphids vicious giftedvicious windy windymob")
		group("Bosses","cococrab commando kingbeetle snowbear stumpsnail tunnelbear stickbug mondo")
		group("Hazards","antfire avoid crabcoconuts grenades cogsaws mechshots")
		group("Robo Bear","cogs mech cogturrets goldcogs megamech partycog partymech partycogturret partymegamech")
		group("Other state","slots stickbugtext comboamount corruptedfield gummybeacon precisegroup")
		for _,name in ipairs({"Buffs","Materials","Nectar","Field boosts"}) do
			table.insert(sections,name)
			sources[name]={}
		end
		local function enabled(name)
			local t=cfg and cfg.misc and cfg.misc.activityGroups
			if type(t)=="table" and t[name]~=nil then return t[name]==true end
			return sources[name]==nil
		end

		local hudSizeTween = nil
		local function applyHudSize(instant)
			uiCards.layoutHeader(hudCollapsed)
			local targetW = hudCollapsed and uiCards.getCollapsedW() or HUD_W
			local targetH = hudCollapsed and uiCards.getCollapsedH() or HUD_H
			if hudSizeTween then
				pcall(function() hudSizeTween:Cancel() end)
			end
			if instant then
				hudFrame.Size = UDim2.new(0, targetW, 0, targetH)
			else
				hudSizeTween = TweenService:Create(
					hudFrame,
					TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ Size = UDim2.new(0, targetW, 0, targetH) }
				)
				hudSizeTween:Play()
			end
		end

		minBtn.MouseButton1Click:Connect(function()
			hudCollapsed = not hudCollapsed
			minBtn.Text = hudCollapsed and "+" or "-"
			hudBody.Visible = not hudCollapsed
			if not hudCollapsed then
				hudTitle.Text = uiCards.getExpandedTitle()
				renderHudLogs()
			end
			applyHudSize(false)
		end)
		local rows={}
		local function row(name,label)
			table.insert(rows,{group=name,label=label})
		end
		row("Activity",actionLbl)
		row("Movement",motionLbl)
		row("Field & bag",metaLbl)
		row("Tasks",currentTaskLbl)
		row("Tasks",recentTaskLbl)
		row("Tasks",tasksLbl)
		for i,label in ipairs(diagLines) do row(i<=4 and "Token decisions" or "Star Saw",label) end
		local syncLine=makeHudLine(0,16,Enum.Font.Gotham,11,Color3.fromRGB(255,211,127),"")
		row("Star Saw",syncLine)
		local delayLine=makeHudLine(0,16,Enum.Font.Gotham,11,Color3.fromRGB(169,202,223),"")
		local modeLine=makeHudLine(0,16,Enum.Font.Gotham,11,Color3.fromRGB(169,202,223),"")
		row("Star Saw",delayLine)
		row("Star Saw",modeLine)
		local ownerLine=makeHudLine(0,16,Enum.Font.Gotham,11,Color3.fromRGB(169,202,223),"Stinger Owner: Idle")
		row("Star Saw",ownerLine)
		local damageLine=makeHudLine(0,16,Enum.Font.Gotham,11,Color3.fromRGB(255,156,132),"Damage V2 r2.1 | Record to track")
		row("Damage",damageLine)
		local lists={}
		for _,name in ipairs(sections) do
			if sources[name] then
				local label=makeHudLine(0,16,Enum.Font.Gotham,11,Color3.fromRGB(158,215,191),"")
				label.TextWrapped=true
				label.TextTruncate=Enum.TextTruncate.None
				label.AutomaticSize=Enum.AutomaticSize.Y
				lists[name]=label
				row(name,label)
			end
		end
		for _,label in ipairs(logSlots) do row("Console",label) end
		divider.Visible=false
		local function scroll()
			local pane=Instance.new("ScrollingFrame")
			pane.Size=UDim2.new(1,0,1,-44)
			pane.BackgroundTransparency=1
			pane.BorderSizePixel=0
			pane.ScrollBarThickness=4
			pane.ScrollBarImageTransparency=0.55
			pane.ScrollBarImageColor3=Color3.fromRGB(148,158,174)
			pane.CanvasSize=UDim2.new()
			pane.AutomaticCanvasSize=Enum.AutomaticSize.Y
			pane.ScrollingDirection=Enum.ScrollingDirection.Y
			pane.ZIndex=22
			pane.Parent=hudBody
			local layout=Instance.new("UIListLayout")
			layout.SortOrder=Enum.SortOrder.LayoutOrder
			layout.Padding=UDim.new(0,2)
			layout.Parent=pane
			return pane
		end
		local view,settings=scroll(),scroll()
		view.Position=UDim2.new(0,0,0,78)
		view.Size=UDim2.new(1,0,1,-122)
		settings.Position=UDim2.new(0,0,0,0)
		settings.Size=UDim2.new(1,0,1,-44)
		settings.Visible=false
		for i,r in ipairs(rows) do
			r.label.LayoutOrder=i
			r.label.Size=UDim2.new(1,-7,0,16)
			r.label.Parent=view
		end
		local function hudButton(parent,caption)
			local btn=copyBtn:Clone()
			btn.Text=caption
			btn.Name=caption
			btn.Size=UDim2.new(1,-7,0,25)
			btn.ZIndex=24
			btn.Parent=parent
			return btn
		end
		local edit=hudButton(hudBody,"Configure")
		edit.Size=UDim2.new(0,80,0,21)
		edit.Position=UDim2.new(1,-80,1,-22)
		uiCards.recBtnRef = recBtn
		uiCards.editBtnRef = edit
		uiCards.isRecActive = function() return rec.active end
		if uiLook and uiLook.bind then
			uiLook.bind(hudFrame, function()
				uiCards.applyAppearance(cfg and cfg.look or {})
			end)
		else
			if uiLook and uiLook.listeners then
				table.insert(uiLook.listeners, uiCards.applyAppearance)
			end
			uiCards.applyAppearance(cfg and cfg.look or {})
		end
		applyHudSize(true)
		fileLbl.Position=UDim2.new(0,0,1,-41)
		fileLbl.Size=UDim2.new(1,0,0,15)
		-- Activity log clipboard controls. Keep preferences separate from saved file boundaries.
		uiCards.makeSectionHeader(settings, "--- COLLAPSED BAR FIELDS ---", -30)
		uiCards.makeSectionHeader(settings, "--- DEBUG SECTIONS & LOG ---", -5)
		rec.limitButton = hudButton(settings, "Copy limit")
		rec.limitButton.LayoutOrder = -4
		rec.restartButton = hudButton(settings, "Restart copy from beginning")
		rec.restartButton.LayoutOrder = -3
		-- Old MiB settings are not safe for the mobile clipboard.
		rec.limits = {64, 32, 16, 128}
		function rec.limit()
			local value = tonumber(cfg and cfg.misc and cfg.misc.activityCopyKiB)
			return table.find(rec.limits, value) and value or 64
		end
		function rec.refreshCopy()
			local kb = rec.limit()
			local size = kb .. " KiB"
			if cfg and cfg.misc then cfg.misc.activityCopyKiB = kb end
			rec.limitButton.Text = "Copy limit: " .. size .. "  (tap to change)"
			rec.restartButton.Visible = rec.plan ~= nil
			copyBtn.Text = rec.copying and "..." or rec.plan and "Next" or "Copy"
		end
		function rec.resetCopy()
			rec.plan = nil
			rec.refreshCopy()
		end
		rec.limitButton.Activated:Connect(function()
			if rec.copying or not (cfg and cfg.misc) then return end
			local i = table.find(rec.limits, rec.limit())
			cfg.misc.activityCopyKiB = rec.limits[i % #rec.limits + 1]
			rec.resetCopy()
			fileLbl.Text = "Copy starts from the first line."
			if not pcall(saveConfig) then fileLbl.Text = "Copy limit changed for this session only." end
		end)
		rec.restartButton.Activated:Connect(function()
			if rec.copying then return end
			rec.resetCopy()
			fileLbl.Text = "Tap Copy to start from the first line."
		end)
		local toggles={}
		local function refreshGroups()
			rec.refreshCopy()
			for _,r in ipairs(rows) do
				-- Activity, Movement, and Field & bag are shown in the compact 3-line debug summary above (raw labels stay updated for Rec/Copy)
				if r.label == actionLbl or r.label == motionLbl or r.label == metaLbl then
					r.label.Visible = false
				else
					r.label.Visible = enabled(r.group)
				end
			end
			for name,btn in pairs(toggles) do
				btn.Text=(enabled(name) and "[ON]   " or "[OFF]  ")..name
				btn.TextColor3=enabled(name) and Color3.fromRGB(146,208,176) or Color3.fromRGB(162,172,188)
			end
			for _, d in ipairs(uiCards.barDefs) do
				local b = uiCards.barToggles[d.key]
				if b then
					local on = uiCards.barEnabled(d.key)
					b.Text = (on and "[ON]   " or "[OFF]  ") .. d.label
					b.TextColor3 = on and Color3.fromRGB(146, 208, 176) or Color3.fromRGB(162, 172, 188)
				end
			end
			uiCards.layoutHeader(hudCollapsed)
			if hudCollapsed then
				applyHudSize(true)
			end
		end
		for idx, d in ipairs(uiCards.barDefs) do
			local btn = hudButton(settings, d.label)
			btn.LayoutOrder = -30 + idx
			uiCards.barToggles[d.key] = btn
			btn.Activated:Connect(function()
				if type(cfg.misc.hudBarFields) ~= "table" then
					cfg.misc.hudBarFields = {}
				end
				cfg.misc.hudBarFields[d.key] = not uiCards.barEnabled(d.key)
				refreshGroups()
				if not pcall(saveConfig) then fileLbl.Text = "Bar config not saved" end
			end)
		end
		for i,name in ipairs(sections) do
			local btn=hudButton(settings,name)
			btn.LayoutOrder=i
			toggles[name]=btn
			btn.Activated:Connect(function()
				local value=not enabled(name)
				if type(cfg.misc.activityGroups)~="table" then cfg.misc.activityGroups={} end
				cfg.misc.activityGroups[name]=value
				refreshGroups()
				motion.lastStats=0
				if not pcall(saveConfig) then fileLbl.Text="Group not saved" end
			end)
		end
		edit.Activated:Connect(function()
			settings.Visible=not settings.Visible
			view.Visible=not settings.Visible
			uiCards.container.Visible=not settings.Visible
			edit.Text=settings.Visible and "Done" or "Configure"
			refreshGroups()
		end)
		refreshGroups()
		local eventGroup={SMILEY="Dupes & Smiley",ACTION="Activity",END="Activity",RESULT="Activity",STALL="Movement",MOVE="Movement",PICK="Token decisions",STAR="Star Saw",ABILITY="Star Saw",PASSIVES="Star Saw",SAW_CONFIG="Star Saw",STINGER="Star Saw",SAW_ALERT="Star Saw",SYNC="Star Saw",STINGER_OWNER="Star Saw"}
		local function appendEvent(kind, text)
			if not rec.active then return end
			if eventGroup[kind] and not enabled(eventGroup[kind]) then return end
			local stamp = os.date("%Y-%m-%d %H:%M:%S")
			local line = string.format("%s\t+%.3fs\t%s\t%s", stamp, os.clock()-rec.start, kind, text)
			table.insert(rec.lines, line)
		end

		-- Keep the observer's locals out of the HUD function at Luau optimization level 0.
		local function initDamageTracking()
			-- Damage V2 is a recording-only observer. Use the local monotonic clock for all ages.
			local d={shots={},frames={},models={},links={},ids=setmetatable({},{__mode="k"}),mobId=0,serial=0,fxSerial=0,searchId=0,epoch=0}
			logger.damage=d
			local fmt=string.format
			local function point(v)
				if typeof(v)=="Vector3" then return v end
				if typeof(v)=="CFrame" then return v.Position end
				if typeof(v)=="Instance" then
					if v:IsA("BasePart") then return v.Position end
					local body=v:FindFirstChild("HumanoidRootPart") or v:FindFirstChild("Body") or v:FindFirstChild("Head")
					if body and body:IsA("BasePart") then return body.Position end
					if v:IsA("Model") and v.PrimaryPart then return v.PrimaryPart.Position end
				end
			end
			local function xyz(p)
				return p and fmt("%.1f,%.1f,%.1f",p.X,p.Y,p.Z) or "?"
			end
			local function age(now,t)
				return t and fmt("%.3fs",now-t) or "?"
			end
			local function rootPart()
				local char=d.hum and d.hum.Parent
				return char and char:FindFirstChild("HumanoidRootPart")
			end
			local function field(p)
				if not p or not getFieldAt then return "field=? edgeXZ=?" end
				local ok,zone=pcall(getFieldAt,p)
				if not ok or not zone or not zone:IsA("BasePart") then return "field=? edgeXZ=?" end
				local r=zone.CFrame:PointToObjectSpace(p)
				return fmt("field=%s edgeXZ=%.1f,%.1f",zone.Name,zone.Size.X/2-math.abs(r.X),zone.Size.Z/2-math.abs(r.Z))
			end
			local function push(list,item,limit)
				if #list>=limit then table.remove(list,1) end
				table.insert(list,item)
			end
			local function snapshot(now)
				local root=rootPart()
				if not root then return end
				local p=root.Position
				local frames=d.frames
				local prev=frames[#frames]
				local elapsed=prev and now-prev.time
				local delta=prev and p-prev.p
				local still=0
				if elapsed and elapsed>0 and elapsed<=0.35 and delta.X^2+delta.Z^2 < (elapsed*0.5)^2 then
					still=prev.still+elapsed
				elseif elapsed==0 then
					still=prev.still
				end
				local active=activity.expires>now
				return {time=now,p=p,v=root.AssemblyLinearVelocity,still=still,dir=d.hum.MoveDirection,
					action=active and activity.label or "none",target=active and point(activity.target) or nil,
					source=d.source,owner=d.owner,goal=d.goal,at=d.at}
			end
			-- Only store observed locations. A model ID is stable within this recording.
			local function nearby(p,now,update)
				local list,seen={},{}
				local function add(m)
					if seen[m] or not m.Parent or (d.hum and m==d.hum.Parent) then return end
					seen[m]=true
					local pos=point(m)
					if not pos then return end
					local dist=(pos-p).Magnitude
					if dist>100 then return end
					local hum=m:FindFirstChildOfClass("Humanoid")
					if hum and (hum.Health<=0 or game:GetService("Players"):GetPlayerFromCharacter(m)) then return end
					local last=d.ids[m]
					if not last then
						d.mobId+=1
						last={id=d.mobId,name=m.Name:gsub("[%c]"," "):sub(1,48)}
						d.ids[m]=last
					end
					local dt=last.t and now-last.t
					local velocity
					if dt and dt<=0.6 then
						velocity=dt>=0.05 and (pos-last.pos)*(1/dt) or last.v
					end
					local prior=not update and dt and dt>0 and dt<=0.30 and (not d.lastHit or last.t>d.lastHit) and last.dist or nil
					if update or not dt then last.pos,last.t,last.v,last.dist=pos,now,velocity,dist end
					table.insert(list,{label=last.name.."#"..last.id,name=last.name,dist=dist,p=pos,v=velocity,prior=prior,dt=dt})
				end
				local folder=workspace:FindFirstChild("Monsters")
				if folder then for _,m in ipairs(folder:GetChildren()) do add(m) end end
				for m in pairs(d.models) do add(m) end
				table.sort(list,function(a,b) return a.dist<b.dist end)
				return list
			end
			local function mobText(list)
				local names={}
				for i=1,math.min(#list,6) do
					local m=list[i]
					local previous=m.prior and fmt(" prev=%.1f@-%.2fs",m.prior,m.dt) or ""
					names[i]=fmt("%s dist=%.1f pos=%s v=%s%s",m.label,m.dist,xyz(m.p),xyz(m.v),previous)
				end
				return fmt("count=%d | %s",#list,#list>0 and table.concat(names," | ") or "none")
			end
			-- Distinguish an observed stop from an explicit stall reported by the collector.
			local function motionReason(f)
				if f.still<0.25 then
					return f.v and f.v.X^2+f.v.Z^2>=0.25 and "moving" or "brief"
				end
				if d.stallAt and f.time-d.stallAt<=0.75 then return "reported-stall" end
				if d.waitAt and f.time-d.waitAt<=0.45 then return d.waitReason end
				local goal=f.goal
				local near=goal and (f.p.X-goal.X)^2+(f.p.Z-goal.Z)^2<=25
				if (f.action=="Target / Flame" or f.action=="Target > Flame") and f.source=="Object" and near then return "flame" end
				if f.action=="Token stalled" then return "reported-stall" end
				if f.action=="Waiting / Outside marks or balloons" then return "overlap" end
				if f.action=="Waiting / No field point" then return "no-point" end
				if f.action=="Waiting / Already nearby" then return "nearby" end
				if f.at and f.time-f.at<1 and goal and not near then return "still-with-goal" end
				return "still-unknown"
			end
			local function noteWait(f)
				local reason=f.still>=0.25 and motionReason(f) or nil
				if d.waitLabel==reason then return end
				if d.waitLabel then
					appendEvent("DMG_WAIT",fmt("end reason=%s lastStill=%.2fs",d.waitLabel,d.lastStill or 0))
				end
				d.waitLabel=reason
				if reason then
					appendEvent("DMG_WAIT",fmt("begin reason=%s stillXZ=%.2fs pos=%s cmd=%s goal=%s",
						reason,f.still,xyz(f.p),f.source or "?",xyz(f.goal)))
				end
			end
			function d.stall()
				if d.on and rec.active and enabled("Damage") then d.stallAt=os.clock() end
			end
			local function sampleFrame()
				local now=os.clock()
				if not d.hum or not d.on or not rec.active or not enabled("Damage") or (d.nextFrame and now<d.nextFrame) then return end
				d.nextFrame=now+0.095
				local f=snapshot(now)
				if not f then return end
				push(d.frames,f,24)
				noteWait(f)
				d.lastStill=f.still
				if not d.mobTime or now-d.mobTime>=0.19 then
					d.mobs=nearby(f.p,now,true)
					d.mobTime=now
				end
			end
			local function sampleGuard()
				if not pcall(sampleFrame) and not d.warned then
					d.warned=true
					appendEvent("DMG_STATUS","V2 | partial motion or mob history")
				end
			end
			local function originHint(name,p,now)
				if not p or not d.mobTime or now-d.mobTime>0.35 then return "?" end
				local best,which,second=12
				for _,m in ipairs(d.mobs) do
					local relevant=name=="CogSawProjectile" or (m.name:find("Mechsquito",1,true)
						and (name~="MegaMechsquitoShot" or m.name:find("Mega",1,true)))
					if relevant then
						local dist=(m.p-p).Magnitude
						if dist<best then
							second,best,which=which and best or second,dist,m.label
						elseif not second or dist<second then second=dist end
					end
				end
				if not which then return "?" end
				if second and second-best<2 then return "ambiguous" end
				return fmt("%s@%.1f",which,best)
			end
			-- Log field names and types once per shape in each saved part. Never dump the FX table.
			local fromKeys={"Pos1","StartPos","Origin","From","Start","StartPosition","FromPosition"}
			local toKeys={"Pos2","EndPos","TargetPos","To","End","EndPosition","TargetPosition","Position","Pos"}
			local function endpoint(data,keys)
				for _,key in ipairs(keys) do
					local v=point(data[key])
					if v then return v,key end
				end
				return nil,"?"
			end
			local function shape(name,data)
				if d.shapePart~=rec.part then
					d.shapes,d.shapeCount,d.shapePart={},0,rec.part
				end
				local fields={}
				for k,value in next,data do
					if #fields==24 then table.insert(fields,"...") break end
					local key="?"
					if type(k)=="string" and #k<=28 and k:match("^[%a_][%w_]*$") then
						key=k
					elseif type(k)=="number" and k>=1 and k<=32 and k%1==0 then
						key="["..k.."]"
					end
					table.insert(fields,key.."="..typeof(value))
				end
				table.sort(fields)
				local sig=name.." "..table.concat(fields,",")
				if d.shapes[sig] then return d.shapes[sig] end
				if d.shapeCount>=16 then return "other" end
				d.shapeCount+=1
				local id="S"..d.fxSerial
				d.shapes[sig]=id
				appendEvent("DMG_SCHEMA",id.." "..sig)
				return id
			end
			local function gapText(dist)
				return dist and fmt("%.2f",dist) or "?"
			end
			function d.fx(name,data)
				if not d.on or not rec.active or not d.hum or not enabled("Damage") or type(data)~="table" then return end
				local now=os.clock()
				local root=rootPart()
				local player=root and root.Position
				local a,ak=endpoint(data,fromKeys)
				local b,bk=endpoint(data,toKeys)
				local server=workspace:FindFirstChild("ServerTime")
				local clock=server and server.Value
				local t0,t1=data.StartTime,data.EndTime
				d.fxSerial+=1
				local shot={name=name,time=now,a=a,b=b,origin=originHint(name,a,now),id=d.fxSerial,after=d.serial,
					ak=ak,bk=bk,shape=shape(name,data),player=player,atB=player and b and (player-b).Magnitude}
				-- Receipt time is not launch time. Only interpolate when both endpoints are timestamped.
				if type(clock)=="number" and type(t1)=="number" and t1-clock>=-2 and t1-clock<=10 then
					shot.finish=now+(t1-clock)
					if type(t0)=="number" and t1>t0 and t1-t0<=10 and t0-clock<=0.25 then
						shot.start=now+(t0-clock)
					end
				end
				d.seen=(d.seen or 0)+1
				d.lastFx=now
				local oldest=d.shots[1]
				if #d.shots>=32 and (now-oldest.time<=2 or (oldest.finish and oldest.finish>=now-0.30)) then
					d.evicted+=1
				end
				push(d.shots,shot,32)
				appendEvent("DMG_SHOT",fmt("F%d %s %s afterHP=%d AKey=%s BKey=%s A=%s B=%s playerFX=%s gapFX=%s",
					shot.id,name,shot.shape,shot.after,ak,bk,xyz(a),xyz(b),xyz(player),gapText(shot.atB)))
				end
			local function closest(a,b)
				local v=b-a
				local len=v:Dot(v)
				local u=len>0 and math.clamp(-a:Dot(v)/len,0,1) or 0
				return (a+v*u).Magnitude,u
			end
			local function evaluate(s,f)
				local now=f.time
				local since=math.max(now-0.30,d.lastHit or -math.huge)
				local a,b=s.a,s.b
				local timed=s.start and s.finish and a and b
				local info={shot=s,mode=timed and "linear" or (s.finish and "endOnly" or "spatial")}
				-- A single observed B is a point of interest, never a confirmed path or a hit.
				if b then
					info.nowB=(f.p-b).Magnitude
					info.minB,info.bTime=info.nowB,now
					if s.atB and s.atB<info.minB then info.minB,info.bTime=s.atB,s.time end
					for _,frame in ipairs(d.frames) do
						if frame.time>=s.time and frame.time<=now then
							local dist=(frame.p-b).Magnitude
							if dist<info.minB then info.minB,info.bTime=dist,frame.time end
						end
					end
				end
				if not a or not b then
					info.mode=b and "pointB" or "incomplete"
					return info
				end
				info.current=closest(a-f.p,b-f.p)
				local delta=b-a
				if delta.Magnitude>0 then info.dir=delta*(1/delta.Magnitude) end
				local function proj(t) return a+delta*((t-s.start)/(s.finish-s.start)) end
				local function consider(dist,t)
					if not info.gap or dist<info.gap then info.gap,info.at,info.pos=dist,t,proj(t) end
				end
				local prev
				local function compare(cur)
					local t=cur.time
					if t>=since and t<=now and (timed or t>=s.time) then
						local path=closest(a-cur.p,b-cur.p)
						if not info.path or path<info.path then info.path=path end
						if timed and t>=s.start and t<=s.finish then consider((proj(t)-cur.p).Magnitude,t) end
					end
					if timed and prev and t>prev.time and t-prev.time<=0.25 then
						local lo,hi=math.max(s.start,prev.time,since),math.min(s.finish,t,now)
						if lo<=hi then
							local function relative(u)
								return proj(u)-(prev.p+(cur.p-prev.p)*((u-prev.time)/(t-prev.time)))
							end
							local gap,ratio=closest(relative(lo),relative(hi))
							consider(gap,lo+(hi-lo)*ratio)
						end
					end
					prev=cur
				end
				for _,v in ipairs(d.frames) do if v.time>=now-0.55 then compare(v) end end
				compare(f)
				-- Distances are evidence thresholds, not game hitbox sizes.
				if info.gap and info.gap<=6 then info.rank=2
				elseif not timed and (not s.finish or s.finish>=since) and info.path and info.path<=6 then info.rank=1 end
				return info
			end
			local function inspect(f,mobs)
				local ranked={}
				for _,s in ipairs(d.shots) do
					if f.time-s.time<=2 or (s.finish and s.finish>=f.time-0.30) then
						table.insert(ranked,evaluate(s,f))
					end
				end
				table.sort(ranked,function(a,b)
					local r,t=a.rank or 0,b.rank or 0
					if r~=t then return r>t end
					local da,db=a.gap or a.path or math.huge,b.gap or b.path or math.huge
					if da~=db then return da<db end
					return a.shot.id>b.shot.id
				end)
				local high,low,details={},{},{}
				for i,info in ipairs(ranked) do
					local s=info.shot
					if info.rank then table.insert(info.rank==2 and high or low,s.name) end
					local fields=fmt("%s age=%s mode=%s A=%s B=%s id=F%d schema=%s AKey=%s BKey=%s newSinceHP=%s",
						s.name,age(f.time,s.time),info.mode,xyz(s.a),xyz(s.b),s.id,s.shape,s.ak,s.bk,tostring(s.after==d.serial-1))
					if s.b then
						fields..=fmt(" playerFX=%s gapFX=%s gapHP=%s minB=%s minBAgo=%s",
							xyz(s.player),gapText(s.atB),gapText(info.nowB),gapText(info.minB),age(f.time,info.bTime))
					end
					if s.a and s.b then
						fields..=fmt(" dir=%s originNear=%s gapNow=%s pathGap=%s timedGap=%s closestAgo=%s proj=%s endIn=%s",
							xyz(info.dir),s.origin,info.current and fmt("%.1f",info.current) or "?",
							info.path and fmt("%.1f",info.path) or "?",info.gap and fmt("%.1f",info.gap) or "?",
							age(f.time,info.at),xyz(info.pos),s.finish and fmt("%.3fs",s.finish-f.time) or "?")
					end
					details[i]=fields
				end
				for _,m in ipairs(mobs) do
					if m.dist<=7 then table.insert(low,"contact "..m.label)
					elseif m.prior and m.prior<=7 then table.insert(low,"recent proximity "..m.label) end
				end
				local candidate,confidence="unknown","none"
				if #high+#low>1 then candidate,confidence="ambiguous","low"
				elseif #high==1 then candidate,confidence=high[1],"medium"
				elseif #low==1 then candidate,confidence=low[1],"low" end
				local function hints(items)
					return #items>0 and table.concat(items,",",1,math.min(#items,5)) or "-"
				end
				local detail=fmt("recent=%d seen=%d lastAgo=%s latest=%s evicted=%d timedCandidates=%d [%s] weakCandidates=%d [%s] | %s",
					#ranked,d.seen or 0,age(f.time,d.lastFx),d.lastFx and ("F"..d.fxSerial) or "-",d.evicted,
					#high,hints(high),#low,hints(low),#details>0 and table.concat(details," | ") or "none")
				return candidate,confidence,detail
			end
			-- Observe the actual farmStep search. Do not generate extra random points or replay a filter.
			function d.route(map,used)
				if not d.on or not rec.active or not enabled("Damage") then return end
				local has=map and next(map)~=nil
				d.policy=has and (used and "passed" or "present-but-omitted") or "empty"
				d.policyAt=os.clock()
			end
			local function policy(now)
				return fmt("rbcMap=%s ago=%s lastAvoidFieldMoveAgo=%s",d.policy or "?",age(now,d.policyAt),age(now,d.lastAvoid))
			end
			function d.beginSearch(options)
				if not d.on or not d.hum or not rec.active or not enabled("Damage") then return end
				local n=0
				if type(options.avoid)=="table" then for _ in pairs(options.avoid) do n+=1 end end
				return {epoch=d.epoch,time=os.clock(),rbc=options.rbc==true,radius=options.range,hazards=n,
					tried=0,range=0,area=0,cross=0,timer=0,fallback=0}
			end
			local function history(f)
				local frames={}
				local nextAge=0.07
				for i=#d.frames,1,-1 do
					local old=d.frames[i]
					local dt=f.time-old.time
					if dt>2.0 then break end
					if dt>=nextAge then
						table.insert(frames,1,fmt("-%.2fs %s v=%s %s %s/%s goal=%s",dt,xyz(old.p),xyz(old.v),
							old.action,old.owner or "?",old.source or "?",xyz(old.goal)))
						nextAge=dt+0.16
					end
				end
				return #frames>0 and table.concat(frames," | ") or "no history"
			end
			local function state(f)
				return fmt("action=%s target=%s | cmd=%s/%s age=%s goal=%s | pos=%s v=%s input=%s stillXZ=%.2fs | %s",
					f.action,xyz(f.target),f.owner or "?",f.source or "?",age(f.time,f.at),xyz(f.goal),
					xyz(f.p),xyz(f.v),xyz(f.dir),f.still,field(f.p)).." | motion="..motionReason(f)
			end
			function d.finishSearch(s,target,status)
				if not d.on or s.epoch~=d.epoch or not rec.active or not enabled("Damage") then return end
				local now=os.clock()
				if not d.searchAt or now-d.searchAt>1 then d.blocked,d.filtered=0,0 end
				d.searchAt=now
				d.waitAt=status~="move" and now or nil
				d.waitReason=status
				d.searchId+=1
				local filter="-"
				if status=="overlap" then
					local kind=questTasks and questTasks.itemtype
					filter=(kind=="marks" or kind=="balloons") and kind or "?"
				end
				d.search=fmt("outcome=%s rbc=%s radius=%s hazards=%d tried=%d accepted=%d range=%d area=%d crossing=%d timer=%d fallback=%d elapsed=%.3fs search=Q%d sent=%d filter=%s point=%s",
					status,tostring(s.rbc),tostring(s.radius or "-"),s.hazards,s.tried,target and 1 or 0,
					s.range,s.area,s.cross,s.timer,s.fallback,now-s.time,d.searchId,status=="move" and 1 or 0,filter,xyz(target))
				if status=="overlap" then
					d.filtered+=1
					local settings=cfg.autofarm
					appendEvent("DMG_FILTER",fmt("consecutive=%d marks=%s balloons=%s | %s | %s",
						d.filtered,tostring(settings.farmmarks==true),tostring(settings.farmballoons2==true),d.search,policy(now)))
				else
					d.filtered=0
				end
				if target then d.blocked=0 return end
				d.blocked=(d.blocked or 0)+1
				local f=snapshot(now)
				local context=f and state(f) or "no root"
				local mobs=d.mobs and d.mobTime and now-d.mobTime<0.4 and mobText(d.mobs) or "?"
				appendEvent("DMG_BLOCK",fmt("V2 consecutive=%d | %s | %s | %s | nearby %s",d.blocked,d.search,policy(now),context,mobs))
			end
			local function hit(now)
				local f=snapshot(now)
				if not f then return "unknown","none","no root","no history","?","?" end
				local mobs=nearby(f.p,now,false)
				local candidate,confidence,detail=inspect(f,mobs)
				return candidate,confidence,state(f),history(f),mobText(mobs),detail
			end
			local function report(old,hp)
				local now=os.clock()
				d.serial+=1
				local id="#"..d.serial.." "
				local ok,candidate,confidence,live,path,mobs,detail=pcall(hit,now)
				d.lastHit=now
				if not ok then
					candidate,confidence,live,path,mobs,detail="unknown","none","snapshot unavailable","?","?","?"
				end
				local text=fmt("-%.1f HP %.1f->%.1f",old-hp,old,hp)
				appendEvent("DAMAGE",fmt("%s%s | candidate=%s confidence=%s | %s | TrackMobs=%s | V2 r2.1",
					id,text,candidate,confidence,live,tostring(cfg.rbc.trackmobs)))
				appendEvent("DMG_PATH",id..path)
				appendEvent("DMG_MOBS",id..mobs)
				appendEvent("DMG_FX",id..detail)
				appendEvent("DMG_SEARCH",fmt("%sago=%s %s | %s",id,age(now,d.searchAt),d.search or "no field search",policy(now)))
				d.label.Text=fmt("V2 r2.1 %s-%.1f HP | %s (%s)",id,old-hp,candidate,confidence)
			end
			local function resetHistory()
				d.epoch+=1
				table.clear(d.frames)
				table.clear(d.shots)
				d.mobs,d.mobTime,d.nextFrame=nil,nil,nil
				d.at,d.source,d.owner,d.co,d.goal=nil,nil,nil,nil,nil
				d.blocked,d.policy,d.policyAt,d.search,d.searchAt,d.lastAvoid=0,nil,nil,nil,nil,nil
				d.filtered,d.waitReason,d.waitAt,d.waitLabel,d.stallAt,d.lastStill=0,nil,nil,nil,nil,nil
				d.lastHit=nil
				d.warned=false
				d.seen,d.lastFx,d.ownerAt=0,nil,nil
				d.shapes,d.shapeCount,d.shapePart,d.evicted={},0,rec.part,0
			end
			function d.stop()
				d.on=false
				d.haveConfig=false
				for _,conn in pairs(d.links) do conn:Disconnect() end
				table.clear(d.links)
				table.clear(d.models)
				table.clear(d.ids)
				d.hum=nil
				resetHistory()
			end
			function d.sync(hum)
				if not rec.active or not enabled("Damage") then
					if d.on then d.stop() end
					return
				end
				if not d.on then
					d.on=true
					if d.session~=rec.start then d.mobId,d.serial,d.fxSerial,d.searchId,d.session=0,0,0,0,rec.start end
					local function add(m)
						local name=m.Name
						if name:find("Mechsquito",1,true) or name:find("Cogmower",1,true) or name:find("Cogturret",1,true)
							or (m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") and not game:GetService("Players"):GetPlayerFromCharacter(m)) then
							d.models[m]=true
						end
					end
					d.links.add=workspace.ChildAdded:Connect(add)
					d.links.remove=workspace.ChildRemoved:Connect(function(m) d.models[m]=nil end)
					for _,m in ipairs(workspace:GetChildren()) do add(m) end
					d.links.frames=RunService.Heartbeat:Connect(sampleGuard)
					d.label.Text="Damage V2 r2.1 | Listening"
				end
				-- Keep the settings visible even in log parts with no rejected field points.
				local farming=cfg.autofarm
				local marks=farming and farming.farmmarks==true
				local balloons=farming and farming.farmballoons2==true
				local track=cfg.rbc.trackmobs==true
				if not d.haveConfig or d.cfgPart~=rec.part or d.marks~=marks or d.balloons~=balloons or d.track~=track then
					d.haveConfig,d.cfgPart,d.marks,d.balloons,d.track=true,rec.part,marks,balloons,track
					appendEvent("DMG_CONFIG",fmt("V2 r2.1 marks=%s balloons=%s TrackMobs=%s",tostring(marks),tostring(balloons),tostring(track)))
				end
				if hum==d.hum then return end
				if d.links.hp then d.links.hp:Disconnect() d.links.hp=nil end
				d.hum=hum
				resetHistory()
				if not hum then return end
				local previous=hum.Health
				d.links.hp=hum.HealthChanged:Connect(function(hp)
					if hum~=d.hum or not d.on or not rec.active then return end
					local old=previous
					previous=hp
					if hp<old and enabled("Damage") then report(old,hp) end
				end)
				sampleGuard()
			end
		end
		initDamageTracking()
		logger.damage.label=damageLine

		logger.smileyDecision=function(reason,count,minimum,remaining,travel,bufferSecs)
			if not rec.active or not enabled("Dupes & Smiley") then return end
			local function seconds(n) return n and string.format("%.2fs",n) or "?" end
			appendEvent("SMILEY",string.format("%s %d/%d | Remaining=%s Travel=%s Buffer=%s Emergency=%s",
				reason,count,minimum,seconds(remaining),seconds(travel),seconds(bufferSecs),
				remaining and (remaining <= (travel or 0)+bufferSecs and "ON" or "OFF") or "unknown"))
		end
		logger.sawStatus=function(msg) appendEvent("SYNC",msg) end
		logger.anomalyEvent=function(msg) appendEvent("ANOMALY",msg) end
		local function reportObjects()
			if not tracked then return end
			for name,label in pairs(lists) do
				if enabled(name) then
					local parts={}
					for _,key in ipairs(sources[name]) do
						local data=tracked[key]
						if type(data)=="table" then
							local count=0
							for _ in pairs(data) do count+=1 end
							if count>0 then table.insert(parts,key.." "..count) end
						elseif data then
							table.insert(parts,key.." on")
						end
					end
					if name=="Field events" then
						if type(tracked.runes)=="table" then
							local rfields={}
							for inst,meta in pairs(tracked.runes) do
								if inst and inst.Parent then
									local fn=type(meta)=="table" and meta.field or nil
									if fn and fn~="" then table.insert(rfields,fn) end
								end
							end
							if #rfields>0 then
								table.sort(rfields)
								table.insert(parts,"runeFields["..table.concat(rfields,"/").."]")
							end
						end
						local anom=state and state.lastAnomaly
						if type(anom)=="table" and anom.time and os.time()-anom.time<=120 then
							table.insert(parts,"anomaly "..tostring(anom.field or "Active"))
						end
					end
					if name=="Token objects" and tokenSys and tokenSys.map then
						local cats={}
						for _,entry in pairs(tokenSys.map) do
							local cat=entry.cat1 or "other"
							cats[cat]=(cats[cat] or 0)+1
						end
						for k,v in pairs(cats) do table.insert(parts,k.." "..v) end
					end
					if tokenSys and tokenSys.readHudBuffs and #sources[name]==0 then tokenSys.readHudBuffs(name,parts) end
					table.sort(parts)
					local summary=name.."  |  "..(#parts>0 and table.concat(parts,", ") or "-")
					if label.Text~=summary or rec.active and motion.lastStats==0 then appendEvent("OBJECTS",summary) end
					label.Text=summary
				end
			end
		end
		-- Local observations only. A passive icon is not evidence of activation.
		local sawProbe = {}
		local function resetSaw()
			sawProbe = {seen=setmetatable({}, {__mode="k"}), nextRead=0, nextGrid=0}
		end
		resetSaw()
		-- Observe the active route without issuing material requests.
		function logger.stingerRoute(owner)
			logger.stingerSeen=os.clock()
			logger.stingerOwner=owner
			if rec.active and sawProbe.owner~=owner then
				appendEvent("STINGER_OWNER",owner)
				sawProbe.owner=owner
			end
		end
		function logger.readStingerRoute(now)
			if not logger.stingerSeen or now-logger.stingerSeen>5 then return "Idle" end
			return logger.stingerOwner
		end
		
		local function sawSignal(name, data)
			if not enabled("Star Saw") then return end
			if not (rec.active or logger.hudVisible) or type(data)~="table" then return end
			local value = type(data.Values)=="table" and data.Values[1] or nil
			local action=type(data.Action)=="string" and data.Action or "?"
			local raw=type(value)=="number" and tostring(value) or "?"
			local msg=name.." "..action.." value1="..raw
			if name=="Star Saw" then
				sawProbe.eventAt=os.clock()
				sawProbe.event=action.." "..raw
			end
			if sawProbe[name]~=msg then
				sawProbe[name]=msg
				appendEvent("ABILITY",msg)
			end
		end
		logger.observeStars=function(data)
			if type(data)~="table" then return end
			sawSignal("Star Saw",data["Star Saw"] or data.StarSaw)
			sawSignal("Scorching Star",data["Scorching Star"])
		end
		
		local function sawAlerts(now)
			local gui=localPlayer.PlayerGui:FindFirstChild("ScreenGui")
			local alerts=gui and gui:FindFirstChild("Alerts")
			if not alerts then return end
			local p=sawProbe
			for _,label in ipairs(alerts:GetChildren()) do
				if label:IsA("TextLabel") or label:IsA("TextButton") then
					local msg=label.Text
					if msg~="" and p.seen[label]~=msg then
						p.seen[label]=msg
						local event
						if string.find(msg,"from Star Saw",1,true) then
							if string.find(msg,"Stinger",1,true) then event="refund"
							elseif string.find(msg,"Honey",1,true) then event="honey" end
						elseif string.find(msg,"Activated",1,true) and string.find(msg,"Stinger",1,true) then
							event="stinger"
						end
						if event and p.primed then
							if event~="honey" or not p.honey or now-p.honey>2 then
								appendEvent("SAW_ALERT",event)
							end
							p[event]=now
						end
					end
				end
			end
			p.primed=true
		end
		
		local function sampleSaw(now)
			local p=sawProbe
			if now<p.nextRead then return end
			p.nextRead=now+0.5
			sawAlerts(now)
			local pg=state and state.passivesgrid
			local bg=state and state.boostsgrid
			local tiles={}
			local iconText,format,bar="?",pg and "absent" or "?",nil
			local scor=bg and "off" or "?"
			local sting=bg and "off" or "?"
			local function readGrid(grid,passive)
				if not grid then return end
				for _,child in ipairs(grid:GetChildren()) do
					local box=child:FindFirstChild("BG")
					local icon=box and box:FindFirstChild("Icon")
					if not icon then continue end
					local image=icon.Image
					local id=string.match(image,"[?&]id=(%d+)") or string.match(image,"(%d+)")
					if not id then continue end
					if passive then
						local label=box:FindFirstChild("Text")
						local raw=label and string.sub(string.gsub(label.Text,"%c"," "),1,16) or ""
						if raw=="" then raw="-" end
						if rec.active and now>=p.nextGrid then table.insert(tiles,id.."="..raw) end
						if id=="5101566678" then
							iconText=raw
							format=image=="http://www.roblox.com/asset/?id=5101566678" and "exact" or "alternate"
							if icon.ImageTransparency>=1 or not icon.Visible or not child.Visible then format..="/hidden" end
						end
					elseif id=="2314214749" and child.Visible then
						sting="on"
						local meter=box:FindFirstChild("Bar")
						if meter then bar=meter.Size.Y.Scale end
					elseif id=="5101329167" and child.Visible then scor="on" end
				end
			end
			readGrid(pg,true)
			readGrid(bg,false)
			if rec.active and now>=p.nextGrid then
				p.nextGrid=now+3
				table.sort(tiles)
				local grid=table.concat(tiles," ")
				if grid~=p.grid then
					appendEvent("PASSIVES",grid~="" and grid or "no tiles")
					p.grid=grid
				end
			end
			if scor~=p.scor then
				p.scorAt=scor=="on" and p.scor=="off" and now or nil
				p.scor=scor
			end
			if sting~=p.sting then
				p.stingAt=sting=="on" and p.sting=="off" and now or nil
				p.sting=sting
			end
			local count="?"
			if gameApi and gameApi.ClientStatCache then
				local ok,eggs=pcall(gameApi.Cache,gameApi,"Eggs")
				if ok and type(eggs)=="table" and type(eggs.Stinger)=="number" then count=tostring(eggs.Stinger) end
			end
			local function age(t) return t and string.format(" +%.1fs",now-t) or "" end
			local progress=state and state.scorchingTokens
			local saw=p.refund and now-p.refund<=3 and "refund" or p.honey and now-p.honey<=2 and "honey" or "?"
			local raw=p.eventAt and now-p.eventAt<3 and p.event or iconText
			local c=cfg.toys
			local m=c.materials2 and c.materials2.Stinger or {}
			local delay=math.clamp(tonumber(c.sawDelay) or 0,0,45)
			local aura,start,source
			if tokenSys and tokenSys.sawWindow then aura,start,source=tokenSys.sawWindow(m,now) end
			local elapsed=start and math.max(0,now-start)
			local remaining=elapsed and math.max(0,delay-elapsed)
			local function secs(v) return v and string.format("%.1fs",v) or "-" end
			local function flag(x) return x and "ON" or "OFF" end
			local function counter(x)
				local n=tonumber(x)
				return (n==0 or n==1 or n==2) and tostring(n).."/3" or "?"
			end
			local owner=logger.readStingerRoute(now)
			ownerLine.Text="Stinger Owner: "..owner
			if rec.active and p.owner~=owner then
				appendEvent("STINGER_OWNER",owner)
				p.owner=owner
			end
			local status=c.sawSync and (tokenSys and tokenSys.sawState and tokenSys.sawState.status or "Waiting for farm") or "Off"
			if owner~="Toys" then status="Inactive" end
			local timing=string.format("delay=%s elapsed=%s remaining=%s source=%s aura=%s sync=%s prep=%s repeat=%s status=%s",delay,secs(elapsed),secs(remaining),source or "-",aura or "-",flag(c.sawSync),flag(c.sawPrep),flag(c.sawRepeat),status)
			delayLine.Text=string.format("%s %s  |  Delay %ss  |  Left %s",aura or "Idle",secs(elapsed),delay,secs(remaining))
			modeLine.Text="Pre-stack "..flag(c.sawPrep).."  |  Reactivate "..flag(c.sawRepeat).."  |  "..(source or "-")
			if aura=="Scorching" and start then p.scorAt=start end
			diagLines[5].Text=string.format("Scorch %s%s  |  Tokens %s/30",scor,age(p.scorAt),tostring(progress or "?"))
			diagLines[6].Text=string.format("Saw %s  |  Icon %s  |  Hit %s",counter(iconText),format,saw)
			diagLines[7].Text=string.format("Stinger x%s  |  Buff %s%s",count,sting,age(p.stingAt))
			if rec.active then

				local flags=string.format("auto=%s enabled=%s until=%s scorch=%s interval=%s/%s",
					tostring(cfg and cfg.toys and cfg.toys.materials),tostring(m[1]),tostring(m[7]),tostring(m[5]),tostring(m[3]),tostring(m[2]))
				flags..=string.format(" sync=%s delay=%s prep=%s repeat=%s pop=%s gummy=%s",flag(c.sawSync),delay,flag(c.sawPrep),flag(c.sawRepeat),flag(m[4]),flag(m[6]))
				if flags~=p.flags then appendEvent("SAW_CONFIG",flags) p.flags=flags end
				local requested=cache and cache.Materials and cache.Materials.Stinger
				if requested and p.checked and requested~=p.requested then appendEvent("STINGER","request recorded") end
				p.checked,p.requested=true,requested
				appendEvent("STAR",table.concat({diagLines[5].Text,diagLines[6].Text,diagLines[7].Text,"iconText="..iconText,
					timing,"owner="..owner,"raw="..raw,"barY="..(bar and string.format("%.3f",bar) or "?"),"abilityFeed="..tostring(tokenSys and tokenSys.abilityHooked or false)}," | "))
			end
		end
		local function safeSampleSaw(now)
			local ok=pcall(sampleSaw,now)
			if not ok then
				diagLines[5].Text,diagLines[6].Text,diagLines[7].Text="Star data unavailable","",""
				if not sawProbe.failed then appendEvent("STAR","read failed") sawProbe.failed=true end
			end
		end
		local function storeLog()
			if rec.busy or #rec.lines == 0 then return end
			rec.busy = true
			local segment = rec.lines
			rec.lines = {}
			local path = string.format("%s-%02d.txt", rec.base, rec.part)
			local content = table.concat(segment, "\n") .. "\n"
			local ok = pcall(function()
				if not isfolder("atlas") then makefolder("atlas") end
				assert(not isfile(path))
				assert(writefile(path, content) ~= false and isfile(path))
			end)
			if ok then
				rec.sizes[rec.part] = #content
				rec.part += 1
				rec.saved = path
				rec.failed = false
				if not rec.plan then fileLbl.Text = "Saved  " .. path end
				if not rec.active then rec.lastText = content end
			else
				rec.active = false
				rec.resetCopy()
				logger.damage.stop()
				for _,line in ipairs(rec.lines) do table.insert(segment,line) end
				rec.lines = segment
				rec.failed = true
				fileLbl.Text = "Save failed. Copy log or tap Retry."
			end
			rec.busy = false
		end

		local function updateButtons()
			recBtn.Text = rec.active and ("Stop " .. clockText(os.clock()-rec.start)) or rec.failed and "Retry" or "Rec"
			recBtn.BackgroundColor3 = rec.active and Color3.fromRGB(124,56,62) or (uiCards.btnStockColor or color_3)
		end

		local function stopRecording()
			if not rec.active or rec.busy then return end
			rec.resetCopy()
			appendEvent("STOP", "stalls=" .. tostring(motion.stalls-rec.stalls))
			rec.active = false
			logger.damage.stop()
			storeLog()
			updateButtons()
		end

		recBtn.MouseButton1Click:Connect(function()
			if rec.busy or rec.copying then return end
			if rec.active then stopRecording() return end
			if rec.failed then storeLog() updateButtons() return end
			local now = os.clock()
			rec.base = "atlas/activity-" .. os.date("%Y%m%d-%H%M%S") .. "-" .. tostring(math.floor(now*1000))
			rec.resetCopy()
			rec.sizes, rec.lastText, rec.saved = {}, nil, nil
			rec.start, rec.lines, rec.part, rec.stalls = now, {}, 1, motion.stalls
			rec.active = true
			logger.damage.label.Text="Damage V2 r2.1 | Listening"
			logger.damage.sync(localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid"))
			resetSaw()
			motion.lastStats = 0
			fileLbl.Text = "Recording locally  /  Stop to save in atlas"
			appendEvent("START", hudAction)
			updateButtons()
		end)

		-- Clipboard snapshot: only this recording's saved prefix and one frozen tail.
		function rec.snapshot()
			local tail = rec.lastText
			local count = #rec.sizes
			if tail then
				count -= 1 -- Stop also saved the cached tail to disk.
			elseif #rec.lines > 0 then
				tail = table.concat(rec.lines, "\n") .. "\n"
			elseif not rec.base then
				local lines = {}
				for _,r in ipairs(rows) do
					if enabled(r.group) and r.group ~= "Console" then table.insert(lines,r.label.Text) end
				end
				if enabled("Console") then
					for _,item in ipairs(hudHistory) do table.insert(lines,item.text) end
				end
				tail = table.concat(lines, "\n")
			end
			return {base=rec.base, sizes=rec.sizes, count=count, tail=tail or "",
				limit=rec.limit()*1024, part=1, offset=1, page=1}
		end

		-- Advance only after the clipboard accepts this page. Never cut a line in two.
		function rec.copyPage(p)
			local part, offset, left = p.part, p.offset, math.min(p.limit, 128 * 1024)
			local pieces = {}
			local nextCache
			local last = p.count + (#p.tail > 0 and 1 or 0)
			while part <= last and left > 0 do
				local data = p.tail
				if part == p.cachedPart then
					data = p.cachedData
				elseif part <= p.count then
					local path = string.format("%s-%02d.txt", p.base, part)
					local ok, bytes = pcall(readfile, path)
					if not ok or type(bytes) ~= "string" or #bytes ~= p.sizes[part] then
						return false, "Cannot read full file " .. part .. ". Check atlas."
					end
					data = bytes
				end
				local finish = #data
				if finish-offset+1 > left then
					local cut, cursor = nil, offset
					while true do
						local nl = string.find(data, "\n", cursor, true)
						if not nl or nl-offset+1 > left then break end
						cut, cursor = nl, nl+1
					end
					if not cut then
						if #pieces == 0 then return false, "Line too long. Use saved log file." end
						if part <= p.count then nextCache = data end
						break
					end
					finish = cut
				end
				table.insert(pieces, string.sub(data, offset, finish))
				left -= finish-offset+1
				if finish < #data then
					if part <= p.count then nextCache = data end
					offset = finish+1
					break
				end
				part, offset = part+1, 1
			end
			if #pieces == 0 then return false, "Nothing to copy." end
			local payload = #pieces == 1 and pieces[1] or table.concat(pieces)
			if #payload > 128 * 1024 then return false, "Clipboard limit exceeded." end
			if setclipboard(payload) == false then return false, "Copy failed. Lower Copy limit." end
			-- Cache only the unfinished file. A failed copy leaves both cursors unchanged.
			p.cachedPart, p.cachedData = nextCache and part or nil, nextCache
			p.part, p.offset, p.page = part, offset, p.page+1
			return true, part <= last
		end

		copyBtn.MouseButton1Click:Connect(function()
			if rec.copying then return end
			if rec.busy then fileLbl.Text = "Saving log. Tap again shortly." return end
			local p = rec.plan or rec.snapshot()
			rec.copying = true
			rec.refreshCopy()
			local ok, done, more = pcall(rec.copyPage, p)
			rec.copying = false
			if ok and done then
				rec.plan = more and p or nil
				if more then
					fileLbl.Text = "Copied " .. (p.page-1) .. ". Paste, then tap Next."
				elseif p.page > 2 then
					fileLbl.Text = "Copied final part " .. (p.page-1) .. "."
				else
					fileLbl.Text = p.base and "Full log sent to clipboard." or "HUD sent to clipboard."
				end
			else
				fileLbl.Text = ok and more or "Copy failed. Lower Copy limit."
			end
			rec.refreshCopy()
			if not ok or not done or not more then
				local label = ok and done and "OK" or "Err"
				copyBtn.Text = label
				task.delay(1.2, function()
					if copyBtn.Parent and copyBtn.Text == label then rec.refreshCopy() end
				end)
			end
		end)

		logger.hudVisible = false
		logger.toggleHud = function(show)
			refreshGroups()
			logger.hudVisible = not not show
			if logger.hudVisible then
				applyHudSize(true)
			end
			hudFrame.Visible = logger.hudVisible
			if logger.hudVisible and not hudCollapsed then renderHudLogs() end
		end

		logger.hudPush = function(level, message)
			local line = os.date("%H:%M:%S") .. "  " .. tostring(message)
			table.insert(hudHistory, { text = line, color = levelColor(level), level = level })
			if #hudHistory > 40 then table.remove(hudHistory, 1) end
			if hudFrame.Visible and not hudCollapsed then renderHudLogs() end
		end

		-- Never call the dashboard logger for diagnostic events.
		logger.observe = function(label, ttl, target)
			local now = os.clock()
			if activity.label ~= label or now >= activity.expires or (target and activity.target and target ~= activity.target) then
				activity.started = now
				appendEvent("ACTION", label)
			end
			activity.label, activity.expires, activity.target = label, now + (ttl or 1), target
		end
		logger.setAction = logger.observe
		local TASK_PALETTE = {
			Farm    = { bg = Color3.fromRGB(30, 50, 40), fg = Color3.fromRGB(146, 206, 170), tag = "FARM" },
			Convert = { bg = Color3.fromRGB(54, 46, 30), fg = Color3.fromRGB(224, 194, 126), tag = "CONVERT" },
			Planter = { bg = Color3.fromRGB(32, 46, 62), fg = Color3.fromRGB(146, 192, 228), tag = "PLANTER" },
			Toy     = { bg = Color3.fromRGB(32, 46, 62), fg = Color3.fromRGB(146, 192, 228), tag = "TOY" },
			Boss    = { bg = Color3.fromRGB(58, 36, 40), fg = Color3.fromRGB(224, 148, 152), tag = "BOSS" },
			Mob     = { bg = Color3.fromRGB(58, 36, 40), fg = Color3.fromRGB(224, 148, 152), tag = "MOB" },
			Event   = { bg = Color3.fromRGB(32, 52, 54), fg = Color3.fromRGB(138, 202, 206), tag = "EVENT" },
			Anomaly = { bg = Color3.fromRGB(32, 52, 54), fg = Color3.fromRGB(138, 202, 206), tag = "ANOMALY" },
			Quest   = { bg = Color3.fromRGB(44, 38, 60), fg = Color3.fromRGB(186, 168, 228), tag = "QUEST" },
			RBC     = { bg = Color3.fromRGB(44, 38, 60), fg = Color3.fromRGB(186, 168, 228), tag = "RBC" },
			Hive    = { bg = Color3.fromRGB(48, 42, 56), fg = Color3.fromRGB(194, 178, 218), tag = "HIVE" },
			Hop     = { bg = Color3.fromRGB(48, 42, 56), fg = Color3.fromRGB(194, 178, 218), tag = "HOP" },
			Paused  = { bg = Color3.fromRGB(42, 46, 54), fg = Color3.fromRGB(172, 180, 194), tag = "PAUSED" },
			Idle    = { bg = Color3.fromRGB(38, 43, 52), fg = Color3.fromRGB(164, 174, 190), tag = "IDLE" },
		}
		local taskRecent = {}
		local function fmtTaskDur(sec)
			sec = math.max(0, math.floor(sec or 0))
			if sec >= 3600 then
				return string.format("%dh%02dm", math.floor(sec / 3600), math.floor(sec / 60) % 60)
			elseif sec >= 60 then
				return string.format("%dm%02ds", math.floor(sec / 60), sec % 60)
			end
			return string.format("%ds", sec)
		end
		local function pushRecentTask(prev, now)
			if not prev or not prev.kind or prev.kind == "Idle" or prev.kind == "Paused" then
				return
			end
			local dur = math.max(0, math.floor((now - (prev.started or now))))
			local label = prev.detail and prev.detail ~= "" and (prev.kind .. " - " .. prev.detail) or prev.kind
			if dur >= 1 then
				label ..= " (" .. fmtTaskDur(dur) .. ")"
			end
			table.insert(taskRecent, 1, label)
			while #taskRecent > 3 do
				table.remove(taskRecent)
			end
		end

		logger.setTask = function(kind, detail)
			local now = os.clock()
			local k = tostring(kind or "Idle")
			local d = detail and tostring(detail) or ""
			local cur = state and state.currentTask
			if cur and cur.kind == k and cur.detail == d then
				cur.updated = now
				return
			end
			if cur then
				pushRecentTask(cur, now)
			end
			if state then
				state.currentTask = { kind = k, detail = d, started = now, updated = now }
			end
			appendEvent("TASK", d ~= "" and (k .. " | " .. d) or k)
		end

		logger.clearTask = function(kind)
			local cur = state and state.currentTask
			if not cur then
				return
			end
			if kind and cur.kind ~= kind then
				return
			end
			pushRecentTask(cur, os.clock())
			state.currentTask = nil
		end

		logger.getRecentTasks = function()
			return taskRecent
		end

		local HIVE_AUTO_THREADS = {
			"Auto Star Amulet", "Auto Moon Amulet", "Auto Royal Jelly",
			"Auto Gifted Basic", "Auto Mutations", "Auto Hive Leveler", "Auto Hive Combos",
		}
		logger.getTask = function(now)
			now = now or os.clock()
			local kind, detail, started = "Idle", "Autofarm off", nil
			if state and state.stop then
				kind, detail = "Paused", "Stop Everything"
			elseif state and state.currentTask and state.currentTask.kind then
				local ct = state.currentTask
				local farmRunning = (cfg and cfg.autofarm and cfg.autofarm.enabled) or (threads and threads:Get("Autofarm") ~= nil)
				if farmRunning or ct.kind == "Hive" or ct.kind == "Hop" or (now - (ct.updated or ct.started or now)) <= 12 then
					kind, detail, started = ct.kind, ct.detail or "", ct.started
				end
			end
			if kind == "Idle" then
				if threads then
					for _, tn in ipairs(HIVE_AUTO_THREADS) do
						local co = threads:Get(tn)
						if co and coroutine.status(co) ~= "dead" then
							kind, detail = "Hive", tn
							break
						end
					end
				end
			end
			if kind == "Idle" and threads and threads:Get("ServerHop") and not (state and state.stop) then
				kind, detail = "Hop", "Server Hopping"
			end
			if kind == "Idle" and not (state and state.stop) and ((cfg and cfg.autofarm and cfg.autofarm.enabled) or (threads and threads:Get("Autofarm") ~= nil)) then
				if hudMode == "Converting at Hive" then
					kind, detail = "Convert", "Hive"
				elseif currentFieldName and currentFieldName ~= "" then
					kind, detail = "Farm", currentFieldName
				else
					kind, detail = "Farm", "Preparing..."
				end
			end
			local pal = TASK_PALETTE[kind] or TASK_PALETTE.Idle
			local elapsed = started and math.max(0, now - started) or 0
			local shortDetail = detail ~= "" and string.gsub(string.gsub(string.gsub(detail, " Field", ""), " Patch", ""), " Forest", "") or ""
			local compact = shortDetail ~= "" and (kind .. " · " .. shortDetail) or kind
			if started and elapsed >= 1 then
				compact ..= " (" .. fmtTaskDur(elapsed) .. ")"
			end
			return {
				kind = kind,
				tag = pal.tag,
				detail = detail ~= "" and detail or kind,
				compact = compact,
				elapsedText = started and fmtTaskDur(elapsed) or "",
				bg = pal.bg,
				fg = pal.fg,
			}
		end

		logger.setHudMode = function(modeText)
			hudMode = modeText or ""
			activity.modeUntil = os.clock() + 300
		end
		logger.resolveDest = function(target, label)
			if type(label) == "string" and label ~= "" then
				return label
			end
			if typeof(target) == "Vector3" then
				local sp = localPlayer and localPlayer:FindFirstChild("SpawnPos")
				if sp and sp.Value and (target - sp.Value.Position).Magnitude <= 26 then
					return "Hive"
				end
				if getFieldAt then
					local ok, zone = pcall(getFieldAt, target)
					if ok and zone and zone.Name then
						return zone.Name
					end
				end
				return string.format("%.0f,%.0f,%.0f", target.X, target.Y, target.Z)
			end
			return "Target"
		end
		logger.setNav = function(dest, target, stepText, resetTimer)
			local label = "Move > " .. tostring(dest or "Target")
			local now = os.clock()
			if state then
				state.navDest = tostring(dest or "Target")
				state.navTarget = target
				state.navStep = stepText
			end
			if resetTimer or activity.label ~= label then
				if resetTimer or not (state and state.navStarted) then
					activity.started = now
					if state then state.navStarted = now end
				else
					activity.started = state.navStarted
				end
				appendEvent("ACTION", label)
			end
			activity.label, activity.expires, activity.target = label, now + 6, target
		end
		logger.clearNav = function()
			if state then
				state.navDest = nil
				state.navTarget = nil
				state.navStep = nil
				state.navStarted = nil
			end
			logger.endAction("Move > ")
		end
		logger.endAction = function(prefix)
			if string.sub(activity.label,1,#prefix) == prefix then
				activity.expires, activity.target = 0, nil
				appendEvent("END", activity.label)
				activity.label = ""
			end
		end
		logger.noteStall = function(d, delay)
			motion.stalls += 1
			if logger.damage then logger.damage.stall() end
			appendEvent("STALL", string.format("%.1f studs, retry in %ds",d,delay))
			logger.observe("Token stalled",0.45)
		end

		logger.approachEnd = function(label,reason,elapsed,d)
			if reason == "stalled" or reason == "timeout" then
				motion.stalls += 1
				if logger.damage then logger.damage.stall() end
			end
			appendEvent("RESULT",string.format("%s %s %.2fs %.1f studs",label,reason,elapsed,d))
			logger.endAction(label)
		end
		logger.isMonitoring = function() return logger.hudVisible or rec.active end
		logger.dupePhase = function(kind, obj)
			if not logger.isMonitoring() then return end
			local charge = obj.Name == true and obj.ChargeStart
			local p = motion.prev
			local target = obj.Position
			local near = p and (p.X-target.X)^2 + (p.Z-target.Z)^2 <= 16
			local phase = charge and " / Charging" or near and " / Waiting" or " / Approaching"
			logger.observe(kind .. phase, 0.45, target)
			if charge then activity.started = charge end
		end
		-- Decision telemetry. Never rescan game objects or invoke filters for display.
		local scans = setmetatable({}, {__mode="k"})
		local trace = { changes={}, serial=0, moveAt=-100, at=-100 }
		local function owner(co)
			for name,thread in pairs(threads.list) do
				if thread==co and type(name)=="string" then return name end
			end
			return "unnamed"
		end
		logger.moveSource = function(source,goal,avoid)
			local damage=logger.damage
			if damage and damage.on and rec.active and enabled("Damage") then
				local co,now=coroutine.running(),os.clock()
				if damage.co~=co or not damage.ownerAt or now-damage.ownerAt>=1 then
					damage.co,damage.owner,damage.ownerAt=co,owner(co),now
				end
				damage.at,damage.source,damage.goal=now,source,goal
				damage.waitAt,damage.stallAt,damage.filtered,damage.blocked=nil,nil,0,0
				if type(avoid)=="table" and next(avoid) then damage.lastAvoid=now end
			end
			if not enabled("Movement") and not enabled("Token decisions") then return end
			if not logger.isMonitoring() then return end
			local co,now=coroutine.running(),os.clock()
			if co~=trace.co or source~=trace.source or now-trace.moveAt>1 then
				trace.co,trace.source,trace.owner=co,source,owner(co)
				appendEvent("MOVE",trace.owner.." / "..source)
			end
			trace.moveAt=now
		end
		logger.startPick = function(opts)
			if not enabled("Token decisions") then return end
			if not logger.isMonitoring() then return end
			scans[coroutine.running() or logger]={seen={},scope=opts.ignorefield and "All" or currentFieldName or "none",
				loot=opts.loot,ignore=opts.ignoreprio,stage="not scanned"}
		end
		logger.pickScan = function()
			return scans[coroutine.running() or logger]
		end
		local function switches(now)
			local list=trace.changes
			while list[1] and now-list[1]>=1 do table.remove(list,1) end
			return #list
		end
		logger.finishPick = function(kind,obj)
			local co=coroutine.running() or logger
			local scan=scans[co]
			if not scan then return end
			scans[co]=nil
			local now=os.clock()
			local ok,fail,reasons=0,0,{}
			local passedPriority,rejectedPriority=0,0
			for item,why in pairs(scan.seen) do
				local info=tokenSys.map[item.ID]
				if info and (info.cat1=="priotoken" or info.cat1=="priotokenloot") then
					if why==true then passedPriority+=1 else rejectedPriority+=1 end
				end
				if why==true then ok+=1 else
					fail+=1
					reasons[why]=(reasons[why] or 0)+1
				end
			end
			local parts={}
			for k,v in pairs(reasons) do table.insert(parts,k.." "..v) end
			table.sort(parts)
			local detail=#parts>0 and table.concat(parts,", ") or "-"
			local tag=kind or "none"
			local key=obj
			if kind=="Token" and obj then
				local info=tokenSys.map[obj.ID]
				tag=tostring((tokenSys.getTokenName and tokenSys.getTokenName(obj, info)) or obj.Buff or (info and info.cat1) or "Token")
			end
			local changed=key~=trace.key or kind~=trace.kind
			if changed and key then
				if trace.key then table.insert(trace.changes,now) end
				trace.serial+=1
			end
			trace.key,trace.kind,trace.at=key,kind,now
			trace.scope,trace.detail=scan.scope,detail
			trace.summary=string.format("%s  |  Pass %d  Reject %d",scan.stage,ok,fail)
			local flags=(scan.loot and " loot" or "")..(scan.ignore and " ignoreprio" or "")
			local rate=switches(now)
			if rec.active and (changed or not trace.logged or now-trace.logged>=0.6) then
				trace.logged=now
				local pos=kind=="Token" and obj and obj.Position
				local point=pos and string.format(" XZ %.1f,%.1f",pos.X,pos.Z) or ""
				if pos and scan.root then point ..= string.format(" %.1f st",math.sqrt((pos.X-scan.root.X)^2+(pos.Z-scan.root.Z)^2)) end
				appendEvent("PICK",string.format("#%d %s%s | %s%s | %s | %s | changes/s %d",trace.serial,tag,point,scan.scope,flags,trace.summary.." | priority pass "..passedPriority.." reject "..rejectedPriority,detail,rate))
			end
		end
		local function readTrace(now)
			local fresh=now-trace.at<=1.5
			local field=fresh and trace.scope or currentFieldName or "none"
			local count,prio=0,0
			if tokenSys and tokenSys.map then
				for _,info in pairs(tokenSys.map) do
					if (field=="All" or info.field==field) and info.End>now then
						count+=1
						if info.cat1=="priotoken" or info.cat1=="priotokenloot" or info.cat2=="priotokenloot" then prio+=1 end
					end
				end
			end
			local move=now-trace.moveAt<1 and (trace.owner.." / "..trace.source) or "-"
			diagLines[1].Text=string.format("%s  |  Tokens %d  Priority %d",field,count,prio)
			diagLines[2].Text=fresh and trace.summary or "No recent selection"
			diagLines[3].Text="Rejected  "..(fresh and trace.detail or "-")
			diagLines[4].Text=string.format("Changes %d/s  |  Last move  %s",switches(now),move)
			return table.concat({diagLines[1].Text,diagLines[2].Text,diagLines[3].Text,diagLines[4].Text}," | ")
		end
		local function sample(now)
			local char = localPlayer.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			logger.damage.sync(hum)
			local p = root and root.Position
			local dt = now - motion.last
			if p and motion.prev and dt > 0 and dt < 1 and motion.root == root then
				local dx, dz = p.X-motion.prev.X, p.Z-motion.prev.Z
				motion.speed = math.sqrt(dx*dx+dz*dz)/dt
				motion.idle = motion.speed < 0.5 and motion.idle+dt or 0
			else
				motion.speed, motion.idle = 0, 0
			end
			motion.last, motion.prev, motion.root = now, p, root
			local current = now < activity.expires
			local action = current and activity.label or (now < activity.modeUntil and hudMode ~= "" and hudMode) or "Idle"
			local navFallback = false
			if not p or not hum or hum.Health <= 0 then action = "Waiting for character"
			elseif state and state.fasttween then action = "Rare token travel"
			elseif state and state.stop and not current then action = "Autofarm paused"
			elseif not current and motion.speed >= 0.5 then
				if state and state.navDest then
					action = "Move > " .. tostring(state.navDest)
					navFallback = true
				elseif now < activity.modeUntil and hudMode ~= "" then
					action = hudMode .. " (Moving)"
				elseif motion.field and motion.field ~= "-" then
					action = "Move @ " .. motion.field
				else
					action = "Moving"
				end
			end
			local timed = current and action == activity.label
			local navPrefix = string.sub(action, 1, 7) == "Move > "
			if (timed or navFallback) and navPrefix and state and state.navStep and state.navStep ~= "" then
				action ..= " " .. state.navStep
			end
			local distTarget = (timed and activity.target) or (navFallback and state and state.navTarget)
			if distTarget and p then
				local dx, dz = distTarget.X-p.X, distTarget.Z-p.Z
				action ..= string.format(" %.0fst",math.sqrt(dx*dx+dz*dz))
			end
			if timed then action ..= string.format(" %.1fs", now-activity.started) end
			hudAction = action
			local xyz = p and string.format("%.0f,%.0f,%.0f", p.X,p.Y,p.Z) or "-"
			local cs = localPlayer:FindFirstChild("CoreStats")
			local pol = cs and cs:FindFirstChild("Pollen")
			local cap = cs and cs:FindFirstChild("Capacity")
			local bag = pol and cap and cap.Value>0 and tostring(math.floor(100*pol.Value/cap.Value)).."%" or "-"
			if now-motion.lastStats >= 0.5 or not motion.field then
				motion.field = "-"
				if p and getFieldAt then
					local ok, zone = pcall(getFieldAt,p)
					if ok and zone then motion.field = zone.Name end
				end
			end
			local meta = string.format("%s  |  Bag %s  |  XYZ %s",motion.field,bag,xyz)
			local metrics = string.format("%d FPS  |  %.1f st/s  |  Still %.1fs  |  Stalls %d",motion.fps,motion.speed,motion.idle,motion.stalls)
			local liveTask = logger.getTask(now)
			if now-motion.lastStats >= 0.5 then
				local names = {}
				for k,co in pairs(threads.list) do
					if type(k)=="string" and k~="Tooltip" and type(co)=="thread" and coroutine.status(co)~="dead" then
						table.insert(names,k)
					end
				end
				table.sort(names)
				currentTaskLbl.Text = "Task  " .. liveTask.compact
				recentTaskLbl.Text = "Recent  " .. (#taskRecent > 0 and table.concat(taskRecent, "  >  ") or "-")
				tasksLbl.Text = "Threads  " .. (#names>0 and table.concat(names,", ") or "-")
				local fields={}
				if enabled("Activity") then table.insert(fields,action) end
				if enabled("Movement") then table.insert(fields,metrics) end
				if enabled("Field & bag") then table.insert(fields,meta) end
				if enabled("Token decisions") then table.insert(fields,readTrace(now)) end
				if enabled("Tasks") then
					table.insert(fields,currentTaskLbl.Text)
					table.insert(fields,tasksLbl.Text)
				end
				if enabled("Star Saw") then
					safeSampleSaw(now)
					local v=tokenSys and tokenSys.sawState
					syncLine.Text=cfg.toys.sawSync and (logger.readStingerRoute(now)~="Toys" and "Sync  |  Inactive" or ("Sync  |  "..(v and v.status or "Waiting for farm")) ) or "Star Saw sync off"
				end
				if not pcall(reportObjects) then appendEvent("OBJECTS","read unavailable") end
				if #fields>0 then appendEvent("SAMPLE",table.concat(fields," | ")) end

				motion.lastStats = now
			end
			if hudFrame.Visible then
				local pct = (pol and cap and cap.Value > 0) and math.clamp(pol.Value / cap.Value, 0, 1) or 0
				local bagCol = pct >= 0.96 and Color3.fromRGB(214, 130, 132)
					or pct >= 0.80 and Color3.fromRGB(218, 182, 114)
					or Color3.fromRGB(118, 168, 210)
				local moveState = uiCards.getMoveState(hum, root, hudAction, motion.speed, motion.idle)
				local prioText = (tokenSys and tokenSys.getPriorityDebug) and tokenSys.getPriorityDebug(motion.field ~= "-" and motion.field or currentFieldName) or "-"
				local questText = (cfg and cfg.autoquest and cfg.autoquest.enabled and state and state.activeQuestText) or "-"
				local fieldShort = (motion.field and motion.field ~= "-") and string.gsub(string.gsub(string.gsub(motion.field, " Field", ""), " Patch", ""), " Forest", "") or "Roam"

				-- Collapsed bar Row 1 (customizable)
				if hudCollapsed then
					local r1 = {}
					if uiCards.barEnabled("MoveState") then
						table.insert(r1, "[" .. moveState .. "]")
					end
					if uiCards.barEnabled("Action") then
						table.insert(r1, hudAction)
					end
					hudTitle.Text = #r1 > 0 and table.concat(r1, " ") or "Activity Debug"

					-- Collapsed bar Row 2 (customizable secondary debug strip; skips empty "-" entries)
					if uiCards.hasRow2() then
						local r2 = {}
						if uiCards.barEnabled("Task") then
							table.insert(r2, "Task: " .. liveTask.compact)
						end
						if uiCards.barEnabled("PrioToken") and prioText ~= "-" then
							table.insert(r2, "Prio: " .. prioText)
						end
						if uiCards.barEnabled("Quest") and questText ~= "-" then
							table.insert(r2, "Q: " .. questText)
						end
						if uiCards.barEnabled("Field") then
							table.insert(r2, "F: " .. fieldShort)
						end
						if uiCards.barEnabled("SpeedFPS") then
							table.insert(r2, string.format("%.0fst/s %dfps", motion.speed, motion.fps))
						end
						if uiCards.barEnabled("Stalls") then
							table.insert(r2, "Stall:" .. tostring(motion.stalls))
						end
						if uiCards.barEnabled("HoneyHr") then
							local honeyObj = cs and cs:FindFirstChild("Honey")
							local upSec = state and state.start and math.max(1, now - state.start) or 1
							if honeyObj and state and state.honeyatstart then
								table.insert(r2, "+" .. formatNumber(math.max(0, honeyObj.Value - state.honeyatstart) / upSec * 3600) .. "/h")
							end
						end
						uiCards.subBar.Text = #r2 > 0 and table.concat(r2, " | ") or "Task: Idle"
					end
				else
					hudTitle.Text = uiCards.getExpandedTitle()
				end

				xyzBadge.Text = xyz
				uiCards.bagPill.Text = bag
				uiCards.bagPill.TextColor3 = bagCol
				uiCards.hdrFill.Size = UDim2.new(pct, 0, 1, 0)
				uiCards.hdrFill.BackgroundColor3 = bagCol
				actionLbl.Text = "[" .. moveState .. "] " .. hudAction
				motionLbl.Text, metaLbl.Text = metrics, meta

				-- Compact 3-line expanded debug summary
				local isRunningNow = (not (state and state.stop)) and (cfg and cfg.autofarm and cfg.autofarm.enabled or (threads and threads:Get("Autofarm") ~= nil))
				if rec.active then
					uiCards.stateBadge.Text = "REC"
					uiCards.stateBadge.BackgroundColor3 = Color3.fromRGB(64, 36, 40)
					uiCards.stateBadge.TextColor3 = Color3.fromRGB(228, 146, 150)
				elseif isRunningNow then
					uiCards.stateBadge.Text = "RUN"
					uiCards.stateBadge.BackgroundColor3 = Color3.fromRGB(33, 52, 44)
					uiCards.stateBadge.TextColor3 = Color3.fromRGB(142, 204, 170)
				else
					uiCards.stateBadge.Text = "PAUSE"
					uiCards.stateBadge.BackgroundColor3 = Color3.fromRGB(40, 45, 54)
					uiCards.stateBadge.TextColor3 = Color3.fromRGB(164, 174, 190)
				end

				uiCards.taskPill.Text = liveTask.tag
				uiCards.taskPill.BackgroundColor3 = liveTask.bg
				uiCards.taskPill.TextColor3 = liveTask.fg
				uiCards.taskDetail.Text = liveTask.detail
				uiCards.taskElapsed.Text = liveTask.elapsedText
				uiCards.line1.Text = "[" .. moveState .. "]  " .. hudAction
				uiCards.line2.Text = "Prio: " .. prioText .. "   |   Q: " .. questText
				local bagDetail = (pol and cap and cap.Value > 0) and (formatNumber(pol.Value) .. "/" .. formatNumber(cap.Value) .. " " .. bag) or bag
				uiCards.line3.Text = string.format("%s  |  Bag %s  |  %.0fst/s %dfps Still %.1fs Stall %d", fieldShort, bagDetail, motion.speed, motion.fps, motion.idle, motion.stalls)

				local isNavNow = string.sub(hudAction, 1, 7) == "Move > "
					or string.sub(hudAction, 1, 8) == "Glide > "
					or string.sub(hudAction, 1, 9) == "Cannon > "
					or string.sub(hudAction, 1, 6) == "Air > "
				statusDot.BackgroundColor3 = rec.active and Color3.fromRGB(218,126,128)
					or isNavNow and Color3.fromRGB(128,178,216)
					or (not isRunningNow and not current) and Color3.fromRGB(142,152,168)
					or motion.idle>=1 and Color3.fromRGB(218,182,114)
					or Color3.fromRGB(132,196,162)
				updateButtons()
			end
			if rec.active and #rec.lines >= 3900 and not rec.busy then storeLog() updateButtons() end
		end

		local fpsStart = os.clock()
		local frameConn = RunService.RenderStepped:Connect(function()
			if not (hudFrame.Visible or rec.active) then return end
			motion.frames += 1
			local now = os.clock()
			if now-fpsStart >= 0.5 then
				motion.fps = math.round(motion.frames/(now-fpsStart))
				motion.frames, fpsStart = 0, now
			end
		end)
		boot.stopHud = function()
			frameConn:Disconnect()
			logger.damage.stop()
			stopRecording()
		end
		task.spawn(function()
			while ScreenGui and ScreenGui.Parent do
				if hudFrame.Visible or rec.active then
					local ok = pcall(sample, os.clock())
					if not ok then actionLbl.Text = "Waiting for data" hudTitle.Text = "Waiting for data" end
				else
					if sawProbe.primed or sawProbe.checked then resetSaw() end
					trace.key,trace.kind,trace.co,trace.at,trace.moveAt=nil,nil,nil,-100,-100
					table.clear(trace.changes)
					motion.prev, motion.root, motion.frames, fpsStart = nil,nil,0,os.clock()
				end
				task.wait(0.2)
			end
		end)
	end)() end
