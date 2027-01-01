	-- Server Hopping (Vicious / Windy / Sprout)
	-- Hops public servers until one has an enabled target. Then: claim a hive,
	-- let the script's own logic fight / break it, and hop again.
	-- Autofarm is never touched; this only watches and hops.
	-- =====================================================================
	state.serverHop = {
		visitedFile = "atlashop-" .. localPlayer.Name .. ".json",
		cacheFile = "atlashopservers-" .. localPlayer.Name .. ".json",
		visitTTL = 21600, -- never rejoin a server for 6 hours
		cacheTTL = 90, -- reuse a fetched server list for 90 seconds (avoids API rate limits)
		hopDelay = 3, -- seconds shown on the stop button before leaving
		firstGrace = 3, -- seconds to wait for targets to register after joining
		afterGrace = 2, -- seconds to wait after finishing a target before hopping
		bannerY = 64, -- how far from the top of the screen the banner sits (pixels)
	}

	do
		local SH = state.serverHop

		SH.readJson = function(path)
			if not isfile(path) then
				return nil
			end

			local ok, data = pcall(function()
				return HttpService:JSONDecode(readfile(path))
			end)

			if ok and type(data) == "table" then
				return data
			end
			return nil
		end

		SH.writeJson = function(path, data)
			pcall(function()
				writefile(path, HttpService:JSONEncode(data))
			end)
		end

		SH.anyEnabled = function()
			if state.hoppingLocked then
				return false
			end
			local h = cfg and cfg.hopping

			if not h then
				return false
			end

			if h.sprout or h.vicious or h.windy then
				return true
			end
			return false
		end

		SH.label = function(sep)
			local names = {}
			local h = cfg and cfg.hopping

			if h then
				if h.vicious then
					table.insert(names, "Vicious")
				end

				if h.windy then
					table.insert(names, "Windy")
				end

				if h.sprout then
					table.insert(names, "Sprout")
				end
			end

			return table.concat(names, sep or "/")
		end

		-- Keeps the Hopping copy and the Combat copy of the same setting showing the same value.
		-- (a switch's Set always fires its callback, so the flag stops them bouncing back and forth)
		SH.mirror = function(name, value)
			local control = controls and controls[name]

			if not control or SH.mirroring then
				return
			end

			SH.mirroring = true
			pcall(control.Set, value)
			SH.mirroring = false
		end

		-- same idea for dropdowns: re-read the saved selection into the other copy
		SH.refresh = function(name)
			local control = controls and controls[name]

			if control and control.SyncFromConfig then
				pcall(control.SyncFromConfig)
			end
		end

		SH.hasFreeHive = function()
			local honeycombs = workspace:FindFirstChild("Honeycombs")

			if not honeycombs then
				return false
			end

			for _, hive in ipairs(honeycombs:GetChildren()) do
				local owner = hive:FindFirstChild("Owner")

				if owner and not owner.Value then
					return true
				end
			end
			return false
		end

		-- ---- target checks -------------------------------------------------------
		-- strict = false: just "is it in the server" (used before the hive is claimed)
		-- strict = true : the script can actually go and fight / farm it (field unlocked etc.)

		SH.sproutPresent = function(strict)
			if strict then
				return findSprout() ~= nil
			end

			local folder = workspace:FindFirstChild("Sprouts")

			if not folder then
				return false
			end

			for _, child in ipairs(folder:GetChildren()) do
				if child.Name == "Sprout" then
					return true
				end
			end
			return false
		end

		SH.viciousPresent = function(strict)
			local monsters = workspace:FindFirstChild("Monsters")

			if not monsters then
				return false
			end

			for _, mob in ipairs(monsters:GetChildren()) do
				if string.find(mob.Name, "Vicious", 1, true) then
					local level = tonumber(string.match(mob.Name, "%d+"))
					local gifted = string.find(mob.Name, "Gifted", 1, true) ~= nil

					-- same filters the Vicious Bee settings in Combat use
					if level and level >= cfg.combat.viciousmin and level <= cfg.combat.viciousmax and (gifted or not cfg.combat.giftedvicious) then
						if not strict then
							return true
						end

						local root = mob:FindFirstChild("HumanoidRootPart")
						local field = root and getFieldAt(root.Position)

						if field and availableFields[field.Name] then
							return true
						end
					end
				end
			end
			return false
		end

		SH.windyPresent = function(strict)
			local npcBees = workspace:FindFirstChild("NPCBees")
			local windy = npcBees and npcBees:FindFirstChild("Windy")

			if not windy then
				return false
			end

			-- if Windy Bee mobs are around, at least one has to be inside the Min/Max level in Combat
			local monsters = workspace:FindFirstChild("Monsters")
			local sawMob = false
			local levelOk = false

			if monsters then
				for _, mob in ipairs(monsters:GetChildren()) do
					if string.find(mob.Name, "Windy Bee", 1, true) then
						sawMob = true
						local level = tonumber(string.match(mob.Name, "%d+"))

						if level and level >= cfg.combat.windymin and level <= cfg.combat.windymax then
							levelOk = true
						end
					end
				end
			end

			if sawMob and not levelOk then
				return false
			end

			if not strict then
				return true
			end

			local field = getFieldAt(windy.Position)
			return field ~= nil and availableFields[field.Name] ~= nil and availableFields[field.Name] ~= false
		end

		-- which enabled target (if any) is in this server right now
		SH.targetPresent = function(strict)
			local h = cfg and cfg.hopping

			if not h then
				return nil
			end

			if h.vicious and SH.viciousPresent(strict) then
				return "vicious"
			end

			if h.windy and SH.windyPresent(strict) then
				return "windy"
			end

			if h.sprout and SH.sproutPresent(strict) then
				return "sprout"
			end
			return nil
		end

		-- ---- on-screen stop button --------------------------------------------------
		-- switches every hopping toggle off (through the real switches when the UI exists)
		SH.disableAll = function()
			local keys = {
				{ "vicious", "Vicious Hopping" },
				{ "windy", "Windy Hopping" },
				{ "sprout", "Sprout Hopping" },
			}

			for _, pair in ipairs(keys) do
				local control = controls and controls[pair[2]]

				if control and control.Set then
					pcall(control.Set, false)
				elseif cfg and cfg.hopping then
					cfg.hopping[pair[1]] = false
				end
			end

			if cfg then
				saveConfig()
			end
		end

		-- ---- on-screen banner -------------------------------------------------------------------
		-- Same look as the script's own window: blue title bar, dark body, GothamBold text,
		-- 4px-rounded Stop button. Shows what hopping is doing.
		SH.cap = function(text)
			return string.upper(string.sub(text, 1, 1)) .. string.sub(text, 2)
		end

		SH.getNotice = function()
			if SH.gui and SH.gui.Parent and SH.parts then
				return SH.gui, SH.parts
			end

			local accent = _G.uicolor and _G.uicolor or Color3.fromRGB(41, 74, 122)

			local gui = Instance.new("ScreenGui")
			gui.Name = "ServerHopNotice"
			gui.ResetOnSpawn = false
			gui.DisplayOrder = 100

			local parented = pcall(function()
				gui.Parent = gethui and gethui() or getService("CoreGui")
			end)

			if not parented or not gui.Parent then
				gui.Parent = localPlayer:WaitForChild("PlayerGui")
			end

			local window = Instance.new("Frame")
			window.Name = "Window"
			window.AnchorPoint = Vector2.new(0.5, 0)
			window.Position = UDim2.new(0.5, 0, 0, SH.bannerY)
			window.Size = UDim2.new(0, 330, 0, 84)
			window.BackgroundColor3 = Color3.fromRGB(21, 22, 23)
			window.BorderSizePixel = 0
			window.ClipsDescendants = true
			window.Parent = gui

			local windowCorner = Instance.new("UICorner")
			windowCorner.CornerRadius = UDim.new(0, 5)
			windowCorner.Parent = window

			-- title bar (same as the main window's)
			local bar = Instance.new("Frame")
			bar.Name = "Bar"
			bar.BackgroundColor3 = accent
			bar.BorderSizePixel = 0
			bar.Size = UDim2.new(1, 0, 0, 25)
			bar.Parent = window

			local barCorner = Instance.new("UICorner")
			barCorner.CornerRadius = UDim.new(0, 5)
			barCorner.Parent = bar

			local barStrip = Instance.new("Frame")
			barStrip.BackgroundColor3 = accent
			barStrip.BorderSizePixel = 0
			barStrip.Position = UDim2.new(0, 0, 0.85, 0)
			barStrip.Size = UDim2.new(1, 0, 0, 4)
			barStrip.Parent = bar

			local title = Instance.new("TextLabel")
			title.Name = "Title"
			title.BackgroundTransparency = 1
			title.Font = Enum.Font.GothamBold
			title.Text = "Server Hopping"
			title.TextColor3 = Color3.fromRGB(255, 255, 255)
			title.TextSize = 14
			title.TextXAlignment = Enum.TextXAlignment.Left
			title.Position = UDim2.new(0, 10, 0, 0)
			title.Size = UDim2.new(0.5, -10, 0, 25)
			title.Parent = bar

			-- which targets are on, right-aligned in the title bar
			local modes = Instance.new("TextLabel")
			modes.Name = "Modes"
			modes.BackgroundTransparency = 1
			modes.Font = Enum.Font.GothamSemibold
			modes.Text = ""
			modes.TextColor3 = Color3.fromRGB(255, 255, 255)
			modes.TextTransparency = 0.2
			modes.TextSize = 12
			modes.TextXAlignment = Enum.TextXAlignment.Right
			modes.Position = UDim2.new(0.5, 0, 0, 0)
			modes.Size = UDim2.new(0.5, -10, 0, 25)
			modes.Parent = bar

			local headline = Instance.new("TextLabel")
			headline.Name = "Headline"
			headline.BackgroundTransparency = 1
			headline.Font = Enum.Font.GothamBold
			headline.Text = ""
			headline.TextColor3 = Color3.new(1, 1, 1)
			headline.TextSize = 14
			headline.TextXAlignment = Enum.TextXAlignment.Left
			headline.TextTruncate = Enum.TextTruncate.AtEnd
			headline.Position = UDim2.new(0, 10, 0, 32)
			headline.Size = UDim2.new(1, -90, 0, 18)
			headline.Parent = window

			local detail = Instance.new("TextLabel")
			detail.Name = "Detail"
			detail.BackgroundTransparency = 1
			detail.Font = Enum.Font.GothamSemibold
			detail.Text = ""
			detail.TextColor3 = Color3.new(0.784314, 0.784314, 0.784314)
			detail.TextSize = 12
			detail.TextXAlignment = Enum.TextXAlignment.Left
			detail.TextTruncate = Enum.TextTruncate.AtEnd
			detail.Position = UDim2.new(0, 10, 0, 50)
			detail.Size = UDim2.new(1, -90, 0, 16)
			detail.Parent = window

			-- progress bar (fills toward the hop)
			local track = Instance.new("Frame")
			track.Name = "Track"
			track.BackgroundColor3 = Color3.fromRGB(42, 42, 42)
			track.BorderSizePixel = 0
			track.Position = UDim2.new(0, 10, 0, 72)
			track.Size = UDim2.new(1, -20, 0, 4)
			track.Parent = window

			local trackCorner = Instance.new("UICorner")
			trackCorner.CornerRadius = UDim.new(0, 2)
			trackCorner.Parent = track

			local fill = Instance.new("Frame")
			fill.Name = "Fill"
			fill.BackgroundColor3 = accent
			fill.BorderSizePixel = 0
			fill.Size = UDim2.new(0, 0, 1, 0)
			fill.Parent = track

			local fillCorner = Instance.new("UICorner")
			fillCorner.CornerRadius = UDim.new(0, 2)
			fillCorner.Parent = fill

			-- Stop button (same style as the script's buttons)
			local stop = Instance.new("TextButton")
			stop.Name = "Stop"
			stop.AutoButtonColor = false
			stop.BackgroundColor3 = accent
			stop.BorderSizePixel = 0
			stop.Font = Enum.Font.GothamBold
			stop.Text = "Stop"
			stop.TextColor3 = Color3.new(1, 1, 1)
			stop.TextSize = 13
			stop.Position = UDim2.new(1, -70, 0, 38)
			stop.Size = UDim2.new(0, 60, 0, 22)
			stop.Parent = window

			local stopCorner = Instance.new("UICorner")
			stopCorner.CornerRadius = UDim.new(0, 4)
			stopCorner.Parent = stop

			stop.MouseEnter:Connect(function()
				stop.BackgroundTransparency = 0.25
			end)

			stop.MouseLeave:Connect(function()
				stop.BackgroundTransparency = 0
			end)

			stop.MouseButton1Click:Connect(function()
				SH.cancelled = true
				SH.disableAll()
				headline.Text = "Hopping stopped"
				detail.Text = ""
			end)

			if state.theme then
				pcall(state.theme.addRoot, gui)
			end

			SH.gui = gui
			SH.parts = { headline = headline, detail = detail, modes = modes, fill = fill }
			return gui, SH.parts
		end

		-- headline: what it's doing; detail: the small line under it; progress: 0..1 for the bar
		SH.setStatus = function(headline, detail, progress)
			if logger and logger.setTask and type(headline) == "string" and headline ~= "" and headline ~= "Hopping stopped" then
				logger.setTask("Hop", headline)
			elseif logger and logger.clearTask then
				logger.clearTask("Hop")
			end
			pcall(function()
				local _, parts = SH.getNotice()

				parts.headline.Text = headline or ""
				parts.detail.Text = detail or ""
				parts.modes.Text = (SH.label("  •  "))

				getService("TweenService"):Create(parts.fill, TweenInfo.new(0.4, Enum.EasingStyle.Linear), { Size = UDim2.new(math.clamp(progress or 0, 0, 1), 0, 1, 0) }):Play()
			end)
		end

		SH.destroyNotice = function()
			if logger and logger.clearTask then
				logger.clearTask("Hop")
			end
			if SH.gui then
				pcall(function()
					SH.gui:Destroy()
				end)
			end

			SH.gui = nil
			SH.parts = nil
		end

		-- ---- server list ----------------------------------------------------------------
		SH.fetchServers = function(visited)
			local result = {}
			local cursor = nil

			for _ = 1, 3 do
				local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Desc&excludeFullGames=true&limit=100"

				if cursor then
					url = url .. "&cursor=" .. cursor
				end

				local body = httprequest({ Url = url, Method = "GET" }, "Hopping: failed to get server list")

				if not body then
					local ok, res = pcall(game.HttpGet, game, url)
					body = ok and res or nil
				end

				if not body then
					break
				end

				local ok, data = pcall(HttpService.JSONDecode, HttpService, body)

				if not ok or type(data) ~= "table" or type(data.data) ~= "table" then
					break
				end

				for _, server in ipairs(data.data) do
					if server.id ~= game.JobId and not visited[server.id] and type(server.playing) == "number" and type(server.maxPlayers) == "number" and server.playing < server.maxPlayers then
						table.insert(result, server.id)
					end
				end

				cursor = data.nextPageCursor

				if not cursor then
					break
				end
				task.wait(0.3)
			end

			return result
		end

		-- returns a server id we haven't been to recently, or nil
		SH.pickServer = function()
			local now = os.time()
			local visited = SH.readJson(SH.visitedFile) or {}

			for id, t in pairs(visited) do
				if type(t) ~= "number" or now - t > SH.visitTTL then
					visited[id] = nil
				end
			end

			visited[game.JobId] = now

			local list = {}
			local cache = SH.readJson(SH.cacheFile)

			if cache and type(cache.t) == "number" and now - cache.t < SH.cacheTTL and type(cache.servers) == "table" then
				for _, id in ipairs(cache.servers) do
					if not visited[id] then
						table.insert(list, id)
					end
				end
			end

			if #list == 0 then
				list = SH.fetchServers(visited)
				cache = { t = now, servers = list }
			end

			if #list == 0 then
				SH.writeJson(SH.visitedFile, visited)
				return nil
			end

			local id = table.remove(list, math.random(#list))
			visited[id] = now

			pcall(function()
				SH.rep.load().pending = os.time()
				SH.rep.save()
			end)

			SH.writeJson(SH.visitedFile, visited)
			SH.writeJson(SH.cacheFile, { t = cache and cache.t or now, servers = list })
			return id
		end

		-- Re-runs the script (always the main-test repository) after every hop.
		SH.queueReload = function()
			local queue = queue_on_teleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)

			if not queue then
				return
			end

			pcall(queue, "loadstring(game:HttpGet(" .. string.format("%q", SCRIPT_URL) .. "))()")
		end

		-- Leaves for another server. Only returns if the hop was cancelled.
		SH.hop = function(reason)
			if SH.hopping then
				return
			end

			SH.hopping = true
			SH.cancelled = false
			logger.log("Hopping:", reason)

			for i = SH.hopDelay, 1, -1 do
				if SH.cancelled or not SH.anyEnabled() then
					break
				end

				SH.setStatus("Hopping in " .. i .. "s", SH.cap(reason), (SH.hopDelay - i + 1) / SH.hopDelay)
				task.wait(1)
			end

			SH.queueReload()

			while SH.anyEnabled() and not SH.cancelled do
				SH.setStatus("Finding a server", "Checking the server list", 0)
				local id = SH.pickServer()

				if not id then
					SH.setStatus("No servers found", "Trying again in 5s", 0)
					task.wait(5)
				else
					local failed = false

					local failConnection = TeleportService.TeleportInitFailed:Connect(function()
						failed = true
					end)

					SH.setStatus("Joining server", "Teleporting...", 1)
					local ok, err = pcall(TeleportService.TeleportToPlaceInstance, TeleportService, game.PlaceId, id, localPlayer)

					if not ok then
						failed = true
						logger.warn("Hopping: teleport error:", err)
					end

					local now = os.clock()

					while not failed and os.clock() - now < 15 do
						task.wait(0.25)
					end

					failConnection:Disconnect()
					-- if we're still here the teleport didn't go through, so try another server
					task.wait(1)
				end
			end

			SH.setStatus("Hopping stopped", "", 0)
			task.wait(1.5)
			SH.destroyNotice()
			SH.hopping = false
		end

		-- Runs once at startup, before the hive is claimed.
		SH.precheck = function()
			if SH.checked then
				return
			end

			SH.checked = true
			pcall(SH.rep.tick)
			local deadline = os.clock() + 5

			-- give the world a moment to replicate; stop waiting as soon as a target shows up
			while os.clock() < deadline and not SH.targetPresent(false) do
				task.wait(0.25)
			end

			if not SH.anyEnabled() then
				return
			end

			local found = SH.targetPresent(false)

			if found then
				if localPlayer:FindFirstChild("Honeycomb") or SH.hasFreeHive() then
					logger.log("Hopping:", found, "found, claiming hive")
					return
				end

				SH.hop(found .. " found but no free hive")
				return
			end

			SH.hop("no " .. SH.label() .. " in this server")
		end

		-- ---- hourly webhook reports ------------------------------------------------------------
		-- One rolling one-hour window per mode, kept in a file so it survives every server hop.
		-- Items come from the script's own inventory snapshot; donated vials are counted at the
		-- moment the donation event fires (so new vials collected can't hide them).
		SH.rep = {
			file = "atlashopreport-" .. localPlayer.Name .. ".json",
			interval = 3600,
			modes = { "sprout", "vicious", "windy" },
			titles = {
				sprout = "Sprout Hopping - Hourly Report",
				vicious = "Vicious Hopping - Hourly Report",
				windy = "Windy Hopping - Hourly Report",
			},
		}

		SH.rep.load = function()
			if not SH.rep.data then
				SH.rep.data = SH.readJson(SH.rep.file) or {}
			end

			return SH.rep.data
		end

		SH.rep.save = function()
			if SH.rep.data then
				SH.writeJson(SH.rep.file, SH.rep.data)
			end
		end

		-- hopping for this target is on AND its Hourly Webhook Report switch is on
		SH.rep.wanted = function(mode)
			local h = cfg and cfg.hopping

			if h and h[mode] and h[mode .. "report"] then
				return true
			end
			return false
		end

		SH.rep.snapshot = function()
			local ok, items = pcall(function()
				return inventory:Fetch()
			end)

			if ok and type(items) == "table" then
				return items
			end
			return nil
		end

		-- same exclusions as the script's own Items report
		SH.rep.skip = function(name)
			local lower = string.lower(name)

			return string.find(name, "Planter") or string.find(name, "Token") or string.find(name, "Beequip") or string.find(name, "Quest Tracker") or string.find(name, "The Games") or string.find(name, "Xmas") or string.find(name, "Cheater Flag") or string.find(lower, "roblox") or string.find(lower, "plastic egg")
		end

		-- everything that went UP since the window started, grouped like the script's Items report
		SH.rep.itemsText = function(base, current, extra)
			local treatNames = { "Treat", "Sunflower Seed", "Strawberry", "Pineapple", "Blueberry", "Bitterberry", "Neonberry", "Moon Charm" }

			local rareNames = {
				"Gingerbread Bear",
				"Tropical Drink",
				"Marshmallow Bee",
				"Super Smoothie",
				"Purple Potion",
				"Loaded Dice",
				"Blue Extract",
				"Red Extract",
				"Atomic Treat",
				"Star Treat",
				"Magic Bean",
				"Enzymes",
				"Glitter",
				"Glue",
				"Oil",
			}

			local sections = { Eggs = {}, Treats = {}, Waxes = {}, Rares = {}, Others = {} }
			local names = {}
			local total = 0

			for name in pairs(current) do
				names[name] = true
			end

			for name in pairs(extra) do
				names[name] = true
			end

			for name in pairs(names) do
				local gained = (current[name] or 0) - (base[name] or 0) + (extra[name] or 0)

				if gained > 0 and not SH.rep.skip(name) then
					local bucket = "Others"

					if string.find(name, "Egg") or (string.find(name, "Jelly") and not string.find(name, "Bean")) then
						bucket = "Eggs"
					elseif table.find(treatNames, name) then
						bucket = "Treats"
					elseif string.find(name, "Wax") or string.find(name, "Turpentine") then
						bucket = "Waxes"
					elseif table.find(rareNames, name) then
						bucket = "Rares"
					end

					table.insert(sections[bucket], name .. ": +" .. gained)
					total += 1
				end
			end

			local parts = {}

			for _, bucket in ipairs({ "Eggs", "Treats", "Waxes", "Rares", "Others" }) do
				if #sections[bucket] > 0 then
					table.sort(sections[bucket])
					table.insert(parts, bucket .. ":\n" .. table.concat(sections[bucket], "\n"))
				end
			end

			return table.concat(parts, "\n\n"), total
		end

		-- returns title, message (or nil if the inventory can't be read yet)
		SH.rep.build = function(mode, window)
			local current = SH.rep.snapshot()

			if not current then
				return nil
			end

			local base = window.base or {}

			local lines = {
				"**Period:** " .. formatTime(os.time() - window.start) .. "  |  **Servers hopped:** " .. (window.hops or 0),
			}

			if mode == "vicious" then
				local gained = (current.Stinger or 0) - (base.Stinger or 0)

				table.insert(lines, "**Stingers gained:** " .. (gained >= 0 and "+" or "") .. gained)
				table.insert(lines, "**Stingers now:** " .. (current.Stinger or 0))

				if cfg.combat.stingers then
					table.insert(lines, "*Auto Stingers is on, so any stingers it used are already subtracted.*")
				end
			else
				local extra = {}
				local donated = window.vials or 0

				if mode == "windy" and donated > 0 then
					extra["Cloud Vial"] = donated
				end

				local text, count = SH.rep.itemsText(base, current, extra)

				if mode == "windy" and cfg.combat.donatevials then
					table.insert(lines, "**Cloud Vials donated:** " .. donated)
				end

				if count == 0 then
					table.insert(lines, "No new items this period.")
				else
					if #text > 3300 then
						text = string.sub(text, 1, 3300) .. "\n..."
					end

					table.insert(lines, "**Items collected:**\n```" .. text .. "```")
				end
			end

			return SH.rep.titles[mode], table.concat(lines, "\n")
		end

		SH.rep.deliver = function(title, message)
			if not cfg.webhook.enabled or cfg.webhook.url == "" or state.disconnect then
				return false
			end

			return (pcall(discord.Send, title, message))
		end

		-- the "Send Report Now" buttons: sends the current window without resetting it
		SH.rep.sendNow = function(mode)
			local window = SH.rep.load()[mode]

			if not window then
				ui.Notify("Hopping", "Turn this hopping mode and its Hourly Webhook Report on first, then try again")
				return
			end

			if not cfg.webhook.enabled or cfg.webhook.url == "" then
				ui.Notify("Hopping", "Enable the webhook and add a URL in the Webhook tab first")
				return
			end

			local title, message = SH.rep.build(mode, window)

			if not title then
				ui.Notify("Hopping", "Couldn't read your inventory yet, try again in a moment")
				return
			end

			SH.rep.deliver(title .. " (manual)", message)
			ui.Notify("Hopping", "Report sent")
		end

		-- vials donated, counted when the donation event fires
		SH.rep.noteDonation = function(eggType, amount)
			local data = SH.rep.load()
			local window = data.windy

			if not window or not SH.rep.wanted("windy") or type(amount) ~= "number" then
				return
			end

			if inventory.names and inventory.names[eggType] == "Cloud Vial" then
				window.vials = (window.vials or 0) + amount
				SH.rep.save()
			end
		end

		-- runs on every server visit: starts windows, counts hops, sends the report when an hour is up
		SH.rep.tick = function()
			local data = SH.rep.load()
			local now = os.time()
			local changed = false

			-- count the hop that brought us here
			if data.pending then
				if now - data.pending < 300 then
					for _, mode in ipairs(SH.rep.modes) do
						if data[mode] then
							data[mode].hops = (data[mode].hops or 0) + 1
						end
					end
				end

				data.pending = nil
				changed = true
			end

			for _, mode in ipairs(SH.rep.modes) do
				local window = data[mode]

				if SH.rep.wanted(mode) then
					if not window then
						local base = SH.rep.snapshot()

						if base then
							data[mode] = { start = now, base = base, hops = 0, vials = 0 }
							changed = true
						end
					elseif now - window.start >= SH.rep.interval then
						-- an hour is up: report it (unless it's stale, e.g. the script was closed for a while)
						local stale = now - window.start > SH.rep.interval * 2
						local title, message

						if not stale then
							title, message = SH.rep.build(mode, window)
						end

						if stale or title then
							if title then
								SH.rep.deliver(title, message)
							end

							local base = SH.rep.snapshot()
							data[mode] = base and { start = now, base = base, hops = 0, vials = 0 } or nil
							changed = true
						end
					end
				elseif window then
					data[mode] = nil
					changed = true
				end
			end

			if changed then
				SH.rep.save()
			end
		end

		-- watch (never change) donations going to the Wind Shrine
		SH.innerEvent = gameApi.Event

		gameApi.Event = function(api, eventName, ...)
			if eventName == "WindShrineDonation" then
				pcall(SH.rep.noteDonation, ...)
			end

			return SH.innerEvent(api, eventName, ...)
		end

		-- ---- busy tracking ---------------------------------------------------------------
		-- Wraps one of the script's own functions so the hopper knows when it is busy
		-- fighting / farming a target. Plain pass-through whenever hopping is off or
		-- there's nothing to mark, and it can never break the wrapped function.
		SH.wrap = function(inner, shouldMark)
			return function(...)
				local ok, mark = pcall(function()
					return SH.anyEnabled() and shouldMark()
				end)

				if not ok or not mark then
					return inner(...)
				end

				-- forget a stale "busy" mark (e.g. the thread running it got cancelled)
				if SH.busySince and os.clock() - SH.busySince >= 360 then
					SH.depth = 0
					SH.busySince = nil
				end

				SH.depth = (SH.depth or 0) + 1
				SH.busySince = SH.busySince or os.clock()

				local results = table.pack(pcall(inner, ...))

				SH.depth = math.max((SH.depth or 1) - 1, 0)

				if SH.depth == 0 then
					SH.busySince = nil
				end

				SH.lastActivity = os.clock()
				SH.grace = SH.afterGrace

				if not results[1] then
					error(results[2], 0)
				end

				return table.unpack(results, 2, results.n)
			end
		end

		SH.busy = function()
			return SH.busySince ~= nil and os.clock() - SH.busySince < 360
		end

		-- sprouts: farmSprouts breaks the sprout and collects the loot
		farmSprouts = SH.wrap(farmSprouts, function()
			return cfg.hopping.sprout and findSprout() ~= nil
		end)

		-- vicious / windy: v127 is the script's combat step (where both get killed)
		v127 = SH.wrap(v127, function()
			return (cfg.hopping.vicious and SH.viciousPresent(true)) or (cfg.hopping.windy and SH.windyPresent(true))
		end)

		-- ---- supervisor ------------------------------------------------------------------
		SH.step = function()
			if state.stop then
				SH.lastActivity = os.clock()
				SH.waitingSince = nil
				SH.setStatus("Paused", "Stop Everything is on", 0)
				return
			end

			local now = os.clock()

			-- a target is being fought / broken / looted right now
			if SH.busy() then
				SH.lastActivity = now
				SH.waitingSince = nil
				SH.setStatus("Working on a target", "Fighting / farming it now", 1)
				return
			end

			local mode = SH.targetPresent(true)

			if mode then
				SH.lastActivity = now
				SH.setStatus(SH.cap(mode) .. " found", threads:Get("Autofarm") and "Waiting for Autofarm to reach it" or "Going for it now", 1)

				if threads:Get("Autofarm") then
					-- Autofarm will get to it itself; don't hop forever if it never does
					SH.waitingSince = SH.waitingSince or now

					if now - SH.waitingSince >= 120 then
						SH.waitingSince = nil
						SH.hop(mode .. " not reachable")
						SH.lastActivity = os.clock()
						SH.grace = SH.firstGrace
					end
				else
					-- Autofarm is off: do just that one job ourselves
					SH.waitingSince = nil

					if getHumanoid().Health > 0 then
						closePopups()

						if mode == "sprout" then
							farmSprouts()
						else
							v127()
						end
					else
						localPlayer.CharacterAdded:Wait()
						task.wait(1)
					end
				end

				return
			end

			SH.waitingSince = nil

			local left = math.max(0, math.ceil(SH.grace - (now - SH.lastActivity)))
			SH.setStatus("Searching for " .. SH.label(" / "), "Nothing here yet - hopping in " .. left .. "s", 1 - left / SH.grace)

			if now - SH.lastActivity >= SH.grace then
				SH.hop("no " .. SH.label() .. " left in this server")
				SH.lastActivity = os.clock()
				SH.grace = SH.firstGrace
			end
		end

		SH.loop = function()
			SH.lastActivity = os.clock()
			SH.grace = SH.firstGrace
			SH.waitingSince = nil

			while SH.anyEnabled() do
				pcall(SH.rep.tick)
				local ok, err = pcall(SH.step)

				if not ok and err ~= "return" and not (type(err) == "string" and string.find(err, "invalid key to 'next'", 1, true)) then
					logger.warn(err)
					task.wait(1)
				end

				task.wait(0.5)
			end

			threads.list.ServerHop = nil
		end

		SH.start = function()
			if state.hoppingLocked then
				SH.stop()
				return
			end
			if threads:Get("ServerHop") then
				return
			end

			threads:Add("ServerHop", SH.loop)
		end

		SH.stop = function()
			threads:Cancel("ServerHop")
			SH.hopping = false
			SH.depth = 0
			SH.busySince = nil

			SH.destroyNotice()
		end

		-- called by every hopping switch: run while at least one is on
		SH.sync = function()
			if not state.hoppingLocked and SH.anyEnabled() then
				SH.start()
			else
				SH.stop()
			end
		end
	end
