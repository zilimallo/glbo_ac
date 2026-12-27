		function beesmas26.describeRune(inst)
			local pos = beesmas26.getPos(inst)
			local fieldName = beesmas26.nearestFieldName(pos)
			local timerText = ""
			local timers = workspace:FindFirstChild("PlayerRuneTimers")
			local timerObj = timers and inst and timers:FindFirstChild(inst.Name)
			if timerObj then
				for _, d in ipairs(timerObj:GetDescendants()) do
					if d:IsA("TextLabel") and d.Text ~= "" then
						timerText = d.Text
						break
					end
				end
			end
			return {
				name = inst and inst.Name or "Rune",
				field = fieldName,
				pos = pos,
				timer = timerText,
				shape = inst and inst:GetAttribute("Shape") or nil,
			}
		end

		local runeShapeConns = {}

		local function addRune(child, announce)
			if not child then
				return
			end
			local info = beesmas26.describeRune(child)
			tracked.runes[child] = info
			if not runeShapeConns[child] and child.GetAttributeChangedSignal then
				local okSig, sig = pcall(child.GetAttributeChangedSignal, child, "Shape")
				if okSig and sig then
					runeShapeConns[child] = sig:Connect(function()
						if child and child.Parent then
							tracked.runes[child] = beesmas26.describeRune(child)
							if beesmas26.refreshUi then
								pcall(beesmas26.refreshUi)
							end
						end
					end)
				end
			end
			if announce then
				if logger.anomalyEvent then
					logger.anomalyEvent(string.format("RUNE_SPAWN %s field=%s", tostring(info.name), tostring(info.field)))
				end
			end
			if beesmas26.refreshUi then
				pcall(beesmas26.refreshUi)
			end
		end

		local function bindRunes(folder)
			if not folder or connections:Get("runes") then
				return
			end
			connections:Add("runes", folder.ChildAdded:Connect(function(child)
				task.defer(function()
					if child and child.Parent then
						addRune(child, true)
					end
				end)
			end))
			connections:Add("runes2", folder.ChildRemoved:Connect(function(child)
				tracked.runes[child] = nil
				if runeShapeConns[child] then
					pcall(function() runeShapeConns[child]:Disconnect() end)
					runeShapeConns[child] = nil
				end
				if beesmas26.refreshUi then
					pcall(beesmas26.refreshUi)
				end
			end))
			for _, child in ipairs(folder:GetChildren()) do
				addRune(child, false)
			end
		end

		bindRunes(workspace:FindFirstChild("PlayerRunes"))
		connections:Add("runesWs", workspace.ChildAdded:Connect(function(child)
			if child.Name == "PlayerRunes" then
				bindRunes(child)
			end
		end))
