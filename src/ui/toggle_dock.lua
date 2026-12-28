	do
		-- Compact, calm floating Quick Dock: [Toggle UI] | [Run / Stop]
		if ScreenGui:FindFirstChild("Button") then
			ScreenGui.Button:Destroy()
		end

		local dock = Instance.new("Frame")
		dock.Name = "Button"
		dock.Active = true
		dock.BackgroundColor3 = Color3.fromRGB(22, 25, 30)
		dock.BackgroundTransparency = 0.16
		dock.BorderSizePixel = 0
		local dockX = math.min(math.floor(ScreenGui.AbsoluteSize.X * 0.5) + 150, math.max(8, ScreenGui.AbsoluteSize.X - 140))
		dock.Position = UDim2.new(0, dockX, 0, 14)
		dock.Size = UDim2.new(0, 86, 0, 30)
		dock.Visible = false
		dock.ZIndex = 25
		dock.Parent = ScreenGui

		local dockCorner = Instance.new("UICorner")
		dockCorner.CornerRadius = UDim.new(0, 8)
		dockCorner.Parent = dock

		local dockStroke = Instance.new("UIStroke")
		dockStroke.Color = Color3.fromRGB(64, 73, 88)
		dockStroke.Transparency = 0.48
		dockStroke.Thickness = 1
		dockStroke.Parent = dock

		local dragOrigin = nil
		local function beginDockDrag(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				dragOrigin = inp.Position
				if not dragState then
					dragState = {}
				end
				dragState[dock] = { inp.Position, dock.Position }
			end
		end

		local function wasDragged(inp)
			if not dragOrigin then
				return false
			end
			local curPos = (inp and inp.Position) or UserInputService:GetMouseLocation()
			if not curPos then
				return false
			end
			local dx = curPos.X - dragOrigin.X
			local dy = curPos.Y - dragOrigin.Y
			return (dx * dx + dy * dy) > 49
		end

		-- Left: UI visibility toggle button
		local toggleBtn = Instance.new("TextButton")
		toggleBtn.Name = "ToggleUI"
		toggleBtn.AutoButtonColor = false
		toggleBtn.BackgroundColor3 = Color3.fromRGB(34, 39, 48)
		toggleBtn.BackgroundTransparency = 0.58
		toggleBtn.BorderSizePixel = 0
		toggleBtn.Position = UDim2.new(0, 3, 0, 3)
		toggleBtn.Size = UDim2.new(0, 24, 0, 24)
		toggleBtn.Text = ""
		toggleBtn.ZIndex = 26
		toggleBtn.Parent = dock

		local toggleCorner = Instance.new("UICorner")
		toggleCorner.CornerRadius = UDim.new(0, 6)
		toggleCorner.Parent = toggleBtn

		local toggleIcon = Instance.new("ImageLabel")
		toggleIcon.Name = "Image"
		toggleIcon.BackgroundTransparency = 1
		toggleIcon.Image = "rbxassetid://120901539385431"
		toggleIcon.Position = UDim2.new(0, 2, 0, 2)
		toggleIcon.Size = UDim2.new(0, 20, 0, 20)
		toggleIcon.ZIndex = 27
		toggleIcon.Parent = toggleBtn

		-- Subtle vertical hairline between buttons
		local dockSep = Instance.new("Frame")
		dockSep.Name = "Divider"
		dockSep.BackgroundColor3 = Color3.fromRGB(76, 86, 102)
		dockSep.BackgroundTransparency = 0.58
		dockSep.BorderSizePixel = 0
		dockSep.Position = UDim2.new(0, 30, 0.5, -8)
		dockSep.Size = UDim2.new(0, 1, 0, 16)
		dockSep.ZIndex = 26
		dockSep.Parent = dock

		-- Right: Run / Stop quick toggle button
		local runBtn = Instance.new("TextButton")
		runBtn.Name = "RunStop"
		runBtn.AutoButtonColor = false
		runBtn.BackgroundColor3 = Color3.fromRGB(31, 44, 39)
		runBtn.BackgroundTransparency = 0.16
		runBtn.BorderSizePixel = 0
		runBtn.Position = UDim2.new(0, 34, 0, 3)
		runBtn.Size = UDim2.new(0, 49, 0, 24)
		runBtn.Text = ""
		runBtn.ZIndex = 26
		runBtn.Parent = dock

		local runCorner = Instance.new("UICorner")
		runCorner.CornerRadius = UDim.new(0, 6)
		runCorner.Parent = runBtn

		local runStroke = Instance.new("UIStroke")
		runStroke.Color = Color3.fromRGB(76, 118, 96)
		runStroke.Transparency = 0.48
		runStroke.Thickness = 1
		runStroke.Parent = runBtn

		local runGlyph = Instance.new("Frame")
		runGlyph.Name = "Glyph"
		runGlyph.BackgroundColor3 = Color3.fromRGB(130, 196, 160)
		runGlyph.BorderSizePixel = 0
		runGlyph.Position = UDim2.new(0, 7, 0.5, -3)
		runGlyph.Size = UDim2.new(0, 6, 0, 6)
		runGlyph.ZIndex = 27
		runGlyph.Parent = runBtn

		local runGlyphCorner = Instance.new("UICorner")
		runGlyphCorner.CornerRadius = UDim.new(1, 0)
		runGlyphCorner.Parent = runGlyph

		local runLbl = Instance.new("TextLabel")
		runLbl.Name = "Label"
		runLbl.BackgroundTransparency = 1
		runLbl.Font = Enum.Font.GothamSemibold
		runLbl.Text = "Run"
		runLbl.TextColor3 = Color3.fromRGB(210, 232, 220)
		runLbl.TextSize = 11
		runLbl.TextXAlignment = Enum.TextXAlignment.Left
		runLbl.Position = UDim2.new(0, 17, 0, 0)
		runLbl.Size = UDim2.new(1, -19, 1, 0)
		runLbl.ZIndex = 27
		runLbl.Parent = runBtn

		local function isAutofarmRunning()
			if not state or not cfg or not cfg.autofarm then
				return false
			end
			if state.stop then
				return false
			end
			return cfg.autofarm.enabled == true or (threads and threads:Get("Autofarm") ~= nil)
		end

		local lastVisualRunning, lastVisualUiOpen = nil, nil
		local function refreshRunStop(force)
			local running = isAutofarmRunning()
			local uiOpen = mobileToggleButton ~= nil and mobileToggleButton.Visible == true
			if force or running ~= lastVisualRunning then
				lastVisualRunning = running
				if running then
					runLbl.Text = "Stop"
					runLbl.TextColor3 = Color3.fromRGB(238, 214, 216)
					runBtn.BackgroundColor3 = Color3.fromRGB(56, 35, 39)
					runStroke.Color = Color3.fromRGB(132, 78, 84)
					runGlyph.BackgroundColor3 = Color3.fromRGB(216, 134, 138)
					runGlyphCorner.CornerRadius = UDim.new(0, 2)
				else
					runLbl.Text = "Run"
					runLbl.TextColor3 = Color3.fromRGB(210, 232, 220)
					runBtn.BackgroundColor3 = Color3.fromRGB(31, 44, 39)
					runStroke.Color = Color3.fromRGB(76, 118, 96)
					runGlyph.BackgroundColor3 = Color3.fromRGB(130, 196, 160)
					runGlyphCorner.CornerRadius = UDim.new(1, 0)
				end
			end
			if force or uiOpen ~= lastVisualUiOpen then
				lastVisualUiOpen = uiOpen
				toggleBtn.BackgroundTransparency = uiOpen and 0.35 or 0.72
				toggleIcon.ImageTransparency = uiOpen and 0 or 0.18
			end
		end

		state.refreshRunStopButton = refreshRunStop
		refreshRunStop(true)
		dock:GetPropertyChangedSignal("Visible"):Connect(function()
			if dock.Visible then
				refreshRunStop(true)
			end
		end)

		local function syncDockAppearance(look)
			local themeObj = state and state.theme and state.theme.current ~= "Default" and state.theme.themes and state.theme.themes[state.theme.current] or nil
			local tc = themeObj and themeObj.colors or nil
			local hasCustom = (type(look) == "table" and look.custom == true) or (_G.atlaslookcolor == true)
			dock.BackgroundColor3 = (tc and tc.bg) or color_
			dockStroke.Color = (tc and tc.divider) or (hasCustom and uicolor) or Color3.fromRGB(64, 73, 88)
			toggleBtn.BackgroundColor3 = (tc and tc.header) or (hasCustom and uicolor) or color_3
		end
		if uiLook and uiLook.listeners then
			table.insert(uiLook.listeners, syncDockAppearance)
		end
		syncDockAppearance(cfg and cfg.look or {})

		toggleBtn.InputBegan:Connect(beginDockDrag)
		runBtn.InputBegan:Connect(beginDockDrag)
		dock.InputBegan:Connect(beginDockDrag)

		toggleBtn.InputEnded:Connect(function(inp)
			if inp.UserInputType ~= Enum.UserInputType.MouseButton1 and inp.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
			if wasDragged(inp) then
				dragOrigin = nil
				return
			end
			dragOrigin = nil
			if not mobileToggleButton then
				return
			end
			state.mobiletoggle = mobileToggleButton.Visible
			mobileToggleButton.Visible = not mobileToggleButton.Visible
			if cfg.misc.console then
				logger.toggle(mobileToggleButton.Visible)
			end
			refreshRunStop(true)
		end)

		runBtn.InputEnded:Connect(function(inp)
			if inp.UserInputType ~= Enum.UserInputType.MouseButton1 and inp.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
			if wasDragged(inp) then
				dragOrigin = nil
				return
			end
			dragOrigin = nil

			if isAutofarmRunning() then
				state.break1 = true
				if state.gliderNav and state.gliderNav.setGliderState then
					pcall(state.gliderNav.setGliderState, false)
				end
				if controls and controls.Autofarm and controls.Autofarm.Set then
					controls.Autofarm.Set(false)
				else
					cfg.autofarm.enabled = false
					if threads and threads:Get("Autofarm") then
						threads:Cancel("Autofarm")
					end
					stopMovement()
				end
				if logger and logger.clearNav then
					logger.clearNav()
				end
				if logger and logger.hudPush then
					logger.hudPush("Info", "Autofarm stopped")
				end
			else
				if state.stop then
					if controls and controls["Stop Everything"] and controls["Stop Everything"].Set then
						controls["Stop Everything"].Set(false)
					else
						state.stop = nil
					end
				end
				if not state.stop then
					state.break1 = nil
					if controls and controls.Autofarm and controls.Autofarm.Set then
						controls.Autofarm.Set(true)
					else
						cfg.autofarm.enabled = true
						if threads and not threads:Get("Autofarm") then
							threads:Add("Autofarm", autofarmLoop)
						end
					end
					if logger and logger.hudPush then
						logger.hudPush("Info", "Autofarm started")
					end
				end
			end
			refreshRunStop(true)
		end)

		task.spawn(function()
			while ScreenGui and ScreenGui.Parent and dock.Parent do
				if dock.Visible then
					pcall(refreshRunStop, false)
				end
				task.wait(0.25)
			end
		end)
	end
