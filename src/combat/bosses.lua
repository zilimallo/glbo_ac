	local killCommando

	killCommando = function()
		if toyUse.time.commando then
			local commando = toyUse.time.commando
			if os.clock() - commando < 600 then
				return
			end
		end

		local shouldKillCommando = cfg.combat.killcommando and not mobCooldown(monsterSpawners["Commando Chick"])
		local commando = nil
		local commandoRoot = nil
		local helpingCommando = nil

		if not shouldKillCommando and cfg.combat.commandohelp then
			for k in pairs(tracked.commando) do
				local now = os.clock()
				local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

				while not HumanoidRootPart and not (not k.Parent or not (os.clock() - now < 1)) do
					HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")
					RunService.Heartbeat:Wait()
				end

				if not (not HumanoidRootPart or not k.Parent) then
					helpingCommando = true
					commando = k
					commandoRoot = HumanoidRootPart
					break
				end
			end
		end

		if not shouldKillCommando and not helpingCommando then
			return
		end

		if not (not cfg.combat.demonmask or not cfg.combat.dmwhitelist or not cfg.combat.dmwhitelist["Commando Chick"]) then
			if not localPlayer.Character:FindFirstChild("Demon Mask") then
				equipAccessory("Demon Mask")
			end
		end

		if helpingCommando then
			goTo(Vector3.new(470, 49, 165), "Commando Chick")

			while not (not commando.Parent or getHumanoid().Health == 0) do
				RunService.Heartbeat:Wait()
			end

			local canKillCommando = cfg.combat.killcommando and not mobCooldown(monsterSpawners["Commando Chick"])
			local v130 = nil
			local v131 = nil

			if getHumanoid().Health ~= 0 then
				if canKillCommando then
					killCommando()
					return
				end
				local now = os.clock()

				while not v130 and os.clock() - now < 4 do
					if not RunService.Heartbeat:Wait() then
						break
					end

					for k in pairs(tracked.commando) do
						local now2 = os.clock()
						local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

						while not HumanoidRootPart and not (not k.Parent or not (os.clock() - now2 < 4)) do
							HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")
							RunService.Heartbeat:Wait()
						end

						if not (not HumanoidRootPart or not k.Parent) then
							v131 = true
							v130 = k
							break
						end
					end
				end

				if v131 then
					killCommando()
				end

				return
			end

			toyUse.time.commando = os.clock()
			return
		end

		reportStatus(3)
		if logger.setTask then logger.setTask("Boss", "Commando Chick") end
		logger.log("Killing Commando Chick")
		position = Vector3.new(530, 48, 160)
		vector = Vector3.new(75, 0, 75)
		currentFieldName = nil

		if cfg.combat.commandomethod ~= "Tween" then
			goTo(position, "Commando Chick")
			local now = os.clock()

			while not commando and os.clock() - now < 2 do
				if not RunService.Heartbeat:Wait() then
					break
				end

				for k in pairs(tracked.commando) do
					local Target = k:FindFirstChild("Target")
					local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

					if not (not HumanoidRootPart or not Target or not Target.Value or Target.Value.Name ~= localPlayer.Name) then
						commando = k
						commandoRoot = HumanoidRootPart
						break
					end
				end
			end

			if not commando then
				toyUse.time.commando = os.clock()
				return
			end

			while not (not commando.Parent or getHumanoid().Health == 0) do
				if not RunService.Heartbeat:Wait() then
					break
				end

				if cfg.combat.commandoshell then
					local Emote = commando:FindFirstChild("Emote")

					if not (not Emote or Emote.Value ~= "Hide") then
						goTo(Vector3.new(465, 60, 160))
						local now2 = os.clock()

						while not (not commando.Parent or not (os.clock() - now2 < 4)) do
							RunService.Heartbeat:Wait()
						end

						goTo(position)
						local now3 = os.clock()
						commando = nil

						while not commando and os.clock() - now3 < 4 do
							if not RunService.Heartbeat:Wait() then
								break
							end

							for k in pairs(tracked.commando) do
								local Target = k:FindFirstChild("Target")
								local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

								if not (not HumanoidRootPart or not Target or not Target.Value or Target.Value.Name ~= localPlayer.Name) then
									commando = k
									commandoRoot = HumanoidRootPart
									break
								end
							end
						end

						commando = commando or {}
					end
				end

				local avoidList = { [commandoRoot.Position] = 20 }

				for k in pairs(tracked.grenades) do
					avoidList[k] = 15
				end

				local commandoChick = cfg.combat.stingers and cfg.combat.wlstingers and cfg.combat.wlstingers["Commando Chick"]
				local commandoChick2 = cfg.combat.starsaw and cfg.combat.wlstarsaw and cfg.combat.wlstarsaw["Commando Chick"]

				logger.stingerRoute((commandoChick or commandoChick2) and "Combat" or "Combat (Off)")
				if not (not commandoChick and not commandoChick2) then
					useItems({ Skip = true, Stingers = commandoChick, Starsaw = commandoChick2 })
				end

				farmStep({ combatStep = true, loot = true, avoid = avoidList, ignorefield = true })
			end

			if getHumanoid().Health == 0 then
				toyUse.time.commando = os.clock()
				return
			end
		else
			local vector2 = Vector3.new(530, 68, 160)
			local platform = state.platform

			if not platform then
				platform = Instance.new("Part")
				state.platform = platform
				platform.Anchored = true
				platform.CanCollide = true
				platform.Transparency = 1
				platform.Size = vector + Vector3.new(125, 1, 10)
				platform.Position = vector2
				platform.Parent = workspace
			else
				platform.Orientation = Vector3.new(0, 0, 0)
				platform.Size = vector + Vector3.new(125, 1, 10)
				platform.Position = vector2
			end

			if distanceTo(vector2) > 50 then
				goTo(Vector3.new(345, 87, 191))
				task.wait(8)
			end

			goTo(vector2 + Vector3.new(0, 5, 0))
			local now = os.clock()

			while not commando and os.clock() - now < 2 do
				if not RunService.Heartbeat:Wait() then
					break
				end

				for k in pairs(tracked.commando) do
					local Target = k:FindFirstChild("Target")
					local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

					if not (not HumanoidRootPart or not Target or not Target.Value or Target.Value.Name ~= localPlayer.Name) then
						commando = k
						commandoRoot = HumanoidRootPart
						break
					end
				end
			end

			if not commando then
				toyUse.time.commando = os.clock()
				return
			end

			while not (not commando.Parent or getHumanoid().Health == 0) do
				if not RunService.Heartbeat:Wait() then
					break
				end

				if cfg.combat.commandoshell then
					local Emote = commando:FindFirstChild("Emote")

					if not (not Emote or Emote.Value ~= "Hide") then
						goTo(Vector3.new(455, 73, 160))
						local now2 = os.clock()

						while not (not commando.Parent or not (os.clock() - now2 < 4)) do
							RunService.Heartbeat:Wait()
						end

						goTo(vector2 + Vector3.new(0, 5, 0))
						local now3 = os.clock()
						commando = nil

						while not commando and os.clock() - now3 < 4 do
							if not RunService.Heartbeat:Wait() then
								break
							end

							for k in pairs(tracked.commando) do
								local Target = k:FindFirstChild("Target")
								local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

								if not (not HumanoidRootPart or not Target or not Target.Value or Target.Value.Name ~= localPlayer.Name) then
									commando = k
									commandoRoot = HumanoidRootPart
									break
								end
							end
						end

						commando = commando or {}
					end
				end

				local y = vector2.Y

				if math.abs(getRootPart().Position.Y - y) > 10 then
					goTo(vector2 + Vector3.new(0, 5, 0))
				end

				local avoidList = {}

				for k in pairs(tracked.grenades) do
					avoidList[k] = 15
				end

				local commandoChick = cfg.combat.stingers and cfg.combat.wlstingers and cfg.combat.wlstingers["Commando Chick"]
				local commandoChick2 = cfg.combat.starsaw and cfg.combat.wlstarsaw and cfg.combat.wlstarsaw["Commando Chick"]

				logger.stingerRoute((commandoChick or commandoChick2) and "Combat" or "Combat (Off)")
				if not (not commandoChick and not commandoChick2) then
					useItems({ Skip = true, Stingers = commandoChick, Starsaw = commandoChick2 })
				end

				farmStep({ combatStep = true,
					origin = commandoRoot.Position,
					loot = true,
					range = 30,
					avoid = avoidList,
					ignorefield = true,
					checkheight = true,
				})
			end

			platform:Destroy()
			local ok = nil

			for i = 1, 4 do
				ok = ok or pcall(goTo, position)
			end

			if not ok then
				toyUse.time.commando = os.clock()
				return
			end
		end

		local lootOptions = {
			ignorefield = true,
			ignoreflower = true,
			origin = position,
			ignoreprio = true,
			loot2 = true,
			loot = true,
			range = 30,
		}

		local now = os.clock()
		local stats = discord.stats
		stats["Total Boss Kills"] = stats["Total Boss Kills"] + 1

		while os.clock() - now < 4 do
			if RunService.Heartbeat:Wait() then
				farmStep(lootOptions)
				continue
			end
			break
		end
	end

	local function killMondo(v126, v127)
		local mondo = tracked.mondo

		if not mondo and cfg.combat.mondoprep then
			local text = workspace.Clock.SurfaceGui.TextLabel.Text
			local minutesText, secondsText = string.match(text, "(%d+):(%d+)")

			if not minutesText and not secondsText then
				secondsText = string.match(text, "%d+")
			end

			local secondsRemaining

			if not minutesText then
				secondsRemaining = tonumber(secondsText)
			else
				secondsRemaining = tonumber(minutesText) * 60 + tonumber(secondsText)
			end

			if not secondsRemaining or cfg.combat.mondopreptime < secondsRemaining then
				return
			end
			logger.log("Preparing to kill Mondo Chick")

			if not (not cfg.combat.demonmask or not cfg.combat.dmwhitelist or not cfg.combat.dmwhitelist["Mondo Chick"]) then
				if not localPlayer.Character:FindFirstChild("Demon Mask") then
					equipAccessory("Demon Mask")
				end
			end

			setField("Mountain Top Field")
			local now = os.clock()

			while not tracked.mondo and os.clock() - now < 60 do
				if not RunService.Heartbeat:Wait() then
					break
				end
				reportStatus(1, "Mountain Top Field")
				goToField()

				if not (not cfg.autofarm.autosprinkler or farmState.field == currentField.Name) then
					farmState:Handle()
				end

				if cfg.face.shiftlock then
					input:handleShiftLock(true)
				end

				farmStep({})
			end

			if not tracked.mondo then
				return
			end
			mondo = tracked.mondo
		elseif not mondo then
			return
		end

		local HumanoidRootPart = mondo:FindFirstChild("HumanoidRootPart")
		if not HumanoidRootPart then
			return
		end

		if not v126 and cfg.combat.mondochicktime < 15 then
			local scale = nil

			for _, child in ipairs(mondo.Head.GuiAttachment.MonsterGui:GetChildren()) do
				if not (child.Name ~= "BarRow" or not child:FindFirstChild("Bar") or not string.find(child.Bar.NumberLabel.Text, "Time")) then
					scale = child.Bar.FillBar.Size.X.Scale
					break
				end
			end

			if not scale or cfg.combat.mondochicktime < scale * 15 then
				return
			end

			if not (not cfg.combat.demonmask or not cfg.combat.dmwhitelist or not cfg.combat.dmwhitelist["Mondo Chick"]) then
				if not localPlayer.Character:FindFirstChild("Demon Mask") then
					equipAccessory("Demon Mask")
				end
			end
		end

		reportStatus(3)
		if logger.setTask then logger.setTask("Boss", "Mondo Chick") end
		setField("Mountain Top Field")

		if not v126 then
			logger.log("Killing Mondo Chick")
		end

		local exitTo = nil

		while true do
			if not mondo.Parent then
				exitTo = 1
				break
			else
				if not RunService.Heartbeat:Wait() then
					exitTo = 1
					break
				else
					if getFieldAt(getRootPart().Position) ~= currentField then
						local position2 = getRootPart().Position
						local fieldCenter = position + Vector3.new(0, 3, 0)
						local clampedX = math.clamp(position2.X, fieldCenter.X - vector.X / 2, fieldCenter.X + vector.X / 2)
						local clampedZ = math.clamp(position2.Z, fieldCenter.Z - vector.Z / 2, fieldCenter.Z + vector.Z / 2)
						goTo(Vector3.new(clampedX, fieldCenter.Y, clampedZ), "Mountain Top Field")
					end

					local mondoChick = cfg.combat.stingers and cfg.combat.wlstingers and cfg.combat.wlstingers["Mondo Chick"]
					local mondoChick2 = cfg.combat.starsaw and cfg.combat.wlstarsaw and cfg.combat.wlstarsaw["Mondo Chick"]

					logger.stingerRoute((mondoChick or mondoChick2) and "Combat" or "Combat (Off)")
					if not (not mondoChick and not mondoChick2) then
						useItems({ Skip = true, Stingers = mondoChick, Starsaw = mondoChick2 })
					end

					local avoidList = { [HumanoidRootPart.Position] = 40 }

					for k, avoidRadius in pairs(tracked.avoid) do
						avoidList[k] = avoidRadius
					end

					if v127 then
						for k in pairs(tracked.cogs) do
							if k:FindFirstChild("Body") then
								avoidList[k.Body] = 20
							end
						end

						for k in pairs(tracked.goldcogs) do
							if k:FindFirstChild("Body") then
								avoidList[k.Body] = 20
							end
						end

						for k in pairs(tracked.cogturrets) do
							local Body = k:FindFirstChild("Body")

							if Body then
								avoidList[Body.Position] = 20
							end
						end

						for k in pairs(tracked.partycog) do
							if k:FindFirstChild("Body") then
								avoidList[k.Body] = 20
							end
						end

						for k in pairs(tracked.partycogturret) do
							if k:FindFirstChild("Body") then
								avoidList[k.Body] = 20
							end
						end
					end

					farmStep({ avoid = avoidList, skipoverlap = true })
					if not v126 then
						continue
					end
				end

				break
			end
		end

		if exitTo ~= 1 then
			return
		end

		if not cfg.combat.lootmondo then
			if not v126 then
				local stats = discord.stats
				stats["Total Boss Kills"] = stats["Total Boss Kills"] + 1
			end
		else
			local now = os.clock()

			while os.clock() - now < 60 do
				if not RunService.Heartbeat:Wait() then
					break
				end
				local rNow = getRootPart()
				if not rNow or distanceTo(position, true) > 75 or math.abs(rNow.Position.Y - position.Y) > 9 then
					goToField()
				end
				farmStep({ ignorefield = true, checkheight = true, loot = true, loot2 = true, origin = position, range = 68 })
			end
		end
	end

	local function killStumpSnail(v127)
		if not ((not cfg.puffshrooms.enabled or not findPuffshroom()) and (not cfg.sprouts.enabled or not findSprout()) and not mobCooldown(monsterSpawners.StumpSnail)) then
			return
		end
		local stumpSnail = not v127 and cfg.combat.demonmask and cfg.combat.dmwhitelist and cfg.combat.dmwhitelist["Stump Snail"]

		if stumpSnail then
			if not localPlayer.Character:FindFirstChild("Demon Mask") then
				equipAccessory("Demon Mask")
			end
		end

		if not stumpSnail and not (not cfg.convert.autoHoneyMask and not cfg.combat.demonmask or not (cfg.vars.movement == "Tween" or cfg.convert.defaultMask ~= "Demon Mask")) then
			if not localPlayer.Character:FindFirstChild(cfg.convert.defaultMask) then
				equipAccessory(cfg.convert.defaultMask)
			end
		end

		if logger.setTask then logger.setTask("Boss", "Stump Snail") end
		setField("Stump Field")
		goToField()

		if not state.stumpsnail or not state.stumpsnail.Parent or not state.stumpsnail.Parent.Parent then
			for k in pairs(tracked.stumpsnail) do
				local Target = k:FindFirstChild("Target")
				if not (not Target or not Target.Value or Target.Value.Name ~= localPlayer.Name) then
					state.stumpsnail = k.HumanoidRootPart
					break
				end
			end
		end

		if not state.stumpsnail then
			error("return", 0)
		end

		if not (not cfg.autofarm.autosprinkler or farmState.field == "Stump Field") then
			farmState:Handle()
		end

		local stumpSnail2 = cfg.combat.stingers and cfg.combat.wlstingers and cfg.combat.wlstingers["Stump Snail"]
		local stumpSnail3 = cfg.combat.starsaw and cfg.combat.wlstarsaw and cfg.combat.wlstarsaw["Stump Snail"]

		logger.stingerRoute((stumpSnail2 or stumpSnail3) and "Combat" or "Combat (Off)")
		if not (not stumpSnail2 and not stumpSnail3) then
			useItems({ Skip = true, Stingers = stumpSnail2, Starsaw = stumpSnail3 })
		end

		if cfg.face.shiftlock then
			input:handleShiftLock(true)
		end

		farmStep({ avoid = { [state.stumpsnail.Position] = 25 }, skipoverlap = true })
		error("return", 0)
	end
