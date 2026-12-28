	-- =====================================================================
	-- Themes (Config > Themes)
	-- Recolors the script's windows and decorates every title bar.
	-- Everything it changes is remembered, so "Default" puts it all back.
	-- To add a theme later: add an entry to T.themes (colors per role + a bar decoration).
	-- =====================================================================
	state.theme = {
		current = "Default",
		roots = { ScreenGui }, -- GUIs being themed (the script's own, plus the hopping banner)
		saved = {}, -- GuiObject -> { stock color, themed color }
		bars = {}, -- title bar -> what was added to it
		connections = {},
		map = {}, -- stock color -> themed color (for the active theme)
		themes = {},
		-- the colors the script's UI normally uses, by role
		roles = {
			bg = Color3.fromRGB(21, 22, 23),
			modal = Color3.fromRGB(27, 27, 29),
			row = Color3.fromRGB(30, 30, 30),
			header = Color3.fromRGB(42, 42, 42),
			hover = Color3.fromRGB(52, 53, 56),
			raised = Color3.fromRGB(65, 67, 71),
			divider = Color3.fromRGB(56, 56, 56),
			accent = _G.uicolor and _G.uicolor or Color3.fromRGB(41, 74, 122),
		},
	}

	do
		local T = state.theme

		T.key = function(color)
			return math.floor(color.R * 255 + 0.5) .. "," .. math.floor(color.G * 255 + 0.5) .. "," .. math.floor(color.B * 255 + 0.5)
		end

		-- ---- Christmas ------------------------------------------------------------------
		-- red and white diagonal candy-cane stripes on every title bar, evergreen backgrounds,
		-- cranberry-red accents
		T.themes.Christmas = {
			colors = {
				bg = Color3.fromRGB(12, 34, 24),
				modal = Color3.fromRGB(15, 40, 29),
				row = Color3.fromRGB(19, 48, 34),
				header = Color3.fromRGB(27, 66, 46),
				hover = Color3.fromRGB(34, 80, 56),
				raised = Color3.fromRGB(42, 96, 66),
				divider = Color3.fromRGB(46, 90, 64),
				accent = Color3.fromRGB(176, 28, 46),
			},
			bar = function(bar)
				T.candyCane(bar)
			end,
		}

		T.candyCane = function(bar)
			if T.bars[bar] then
				return
			end

			local record = { extras = {}, restore = {}, made = 0 }
			T.bars[bar] = record

			local cane = Instance.new("Frame")
			cane.Name = "CandyCane"
			cane.BackgroundColor3 = Color3.fromRGB(200, 24, 44)
			cane.BorderSizePixel = 0
			cane.ClipsDescendants = true
			cane.Size = UDim2.new(1, 0, 1, 0)
			cane.ZIndex = 2
			cane.Parent = bar
			record.cane = cane

			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 5)
			corner.Parent = cane

			-- thin gold trim along the bottom edge
			local trim = Instance.new("Frame")
			trim.Name = "Trim"
			trim.BackgroundColor3 = Color3.fromRGB(212, 175, 55)
			trim.BorderSizePixel = 0
			trim.Position = UDim2.new(0, 0, 1, -2)
			trim.Size = UDim2.new(1, 0, 0, 2)
			trim.ZIndex = 4
			trim.Parent = cane

			-- the stripes: enough to cover the bar, more get added if the bar ever grows
			record.fill = function()
				local needed = math.max(60, math.ceil((bar.AbsoluteSize.X + 40) / 18) + 2)

				for i = record.made + 1, needed do
					local stripe = Instance.new("Frame")
					stripe.Name = "Stripe"
					stripe.AnchorPoint = Vector2.new(0.5, 0.5)
					stripe.BackgroundColor3 = Color3.fromRGB(250, 250, 250)
					stripe.BorderSizePixel = 0
					stripe.Position = UDim2.new(0, (i - 2) * 18, 0.5, 0)
					stripe.Rotation = 40
					stripe.Size = UDim2.new(0, 7, 0, 64)
					stripe.ZIndex = 3
					stripe.Parent = cane
				end

				record.made = math.max(record.made, needed)
			end

			record.fill()
			table.insert(T.connections, bar:GetPropertyChangedSignal("AbsoluteSize"):Connect(record.fill))

			-- keep the title / arrow on top of the stripes and readable on the white ones
			for _, child in ipairs(bar:GetChildren()) do
				if child ~= cane then
					if child:IsA("TextLabel") or child:IsA("TextButton") then
						table.insert(record.restore, { child, "ZIndex", child.ZIndex })
						child.ZIndex = 5

						local stroke = Instance.new("UIStroke")
						stroke.Name = "CandyStroke"
						stroke.Color = Color3.fromRGB(96, 0, 12)
						stroke.Thickness = 1.5
						stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
						stroke.Parent = child
						table.insert(record.extras, stroke)
					elseif child:IsA("ImageButton") or child:IsA("ImageLabel") then
						table.insert(record.restore, { child, "ZIndex", child.ZIndex })
						table.insert(record.restore, { child, "ImageColor3", child.ImageColor3 })
						child.ZIndex = 5
						child.ImageColor3 = Color3.fromRGB(12, 92, 46)
					end
				end
			end
		end

		T.undecorate = function(bar)
			local record = T.bars[bar]
			T.bars[bar] = nil

			if not record then
				return
			end

			pcall(function()
				record.cane:Destroy()
			end)

			for _, extra in ipairs(record.extras) do
				pcall(function()
					extra:Destroy()
				end)
			end

			for _, item in ipairs(record.restore) do
				pcall(function()
					item[1][item[2]] = item[3]
				end)
			end
		end

		-- ---- shared title-bar decorator ---------------------------------------------------
		-- opts: base (bar color), trim (bottom line), stroke (text outline), arrow (arrow tint),
		-- spacing (px between decorations), item(deco, i) (adds the i-th decoration)
		T.rnd = function(i, k)
			return math.abs(math.sin(i * 12.9898 + k * 78.233) * 43758.5453) % 1
		end

		T.themedBar = function(bar, opts)
			if T.bars[bar] then
				return
			end

			local record = { extras = {}, restore = {}, made = 0 }
			T.bars[bar] = record

			local deco = Instance.new("Frame")
			deco.Name = "ThemeDeco"
			deco.BackgroundColor3 = opts.base
			deco.BorderSizePixel = 0
			deco.ClipsDescendants = true
			deco.Size = UDim2.new(1, 0, 1, 0)
			deco.ZIndex = 2
			deco.Parent = bar
			record.cane = deco

			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 5)
			corner.Parent = deco

			local trim = Instance.new("Frame")
			trim.Name = "Trim"
			trim.BackgroundColor3 = opts.trim
			trim.BorderSizePixel = 0
			trim.Position = UDim2.new(0, 0, 1, -2)
			trim.Size = UDim2.new(1, 0, 0, 2)
			trim.ZIndex = 4
			trim.Parent = deco

			record.fill = function()
				local needed = math.max(30, math.ceil((bar.AbsoluteSize.X + 40) / opts.spacing) + 2)

				for i = record.made + 1, needed do
					pcall(opts.item, deco, i)
				end

				record.made = math.max(record.made, needed)
			end

			record.fill()
			table.insert(T.connections, bar:GetPropertyChangedSignal("AbsoluteSize"):Connect(record.fill))

			for _, child in ipairs(bar:GetChildren()) do
				if child ~= deco then
					if child:IsA("TextLabel") or child:IsA("TextButton") then
						table.insert(record.restore, { child, "ZIndex", child.ZIndex })
						child.ZIndex = 5

						local stroke = Instance.new("UIStroke")
						stroke.Name = "ThemeStroke"
						stroke.Color = opts.stroke
						stroke.Thickness = 1.5
						stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
						stroke.Parent = child
						table.insert(record.extras, stroke)
					elseif child:IsA("ImageButton") or child:IsA("ImageLabel") then
						table.insert(record.restore, { child, "ZIndex", child.ZIndex })
						table.insert(record.restore, { child, "ImageColor3", child.ImageColor3 })
						child.ZIndex = 5
						child.ImageColor3 = opts.arrow
					end
				end
			end
		end

		T.dot = function(parent, x, y, size, color, transparency)
			local dot = Instance.new("Frame")
			dot.BackgroundColor3 = color
			dot.BackgroundTransparency = transparency or 0
			dot.BorderSizePixel = 0
			dot.Position = UDim2.new(0, x, 0, y)
			dot.Size = UDim2.new(0, size, 0, size)
			dot.ZIndex = 3
			dot.Parent = parent

			local round = Instance.new("UICorner")
			round.CornerRadius = UDim.new(1, 0)
			round.Parent = dot
			return dot
		end

		T.glyph = function(parent, text, x, y, size, color, transparency)
			local label = Instance.new("TextLabel")
			label.BackgroundTransparency = 1
			label.Font = Enum.Font.GothamBold
			label.Text = text
			label.TextColor3 = color
			label.TextTransparency = transparency or 0
			label.TextSize = size
			label.Position = UDim2.new(0, x, 0, y)
			label.Size = UDim2.new(0, size + 4, 0, size + 4)
			label.ZIndex = 3
			label.Parent = parent
			return label
		end

		T.blueOcean = function(bar)
			T.themedBar(bar, {
				base = Color3.fromRGB(0, 105, 170),
				trim = Color3.fromRGB(120, 220, 255),
				stroke = Color3.fromRGB(0, 40, 80),
				arrow = Color3.fromRGB(0, 60, 110),
				spacing = 22,
				item = function(deco, i)
					local size = 3 + math.floor(T.rnd(i, 1) * 7)
					T.dot(deco, (i - 1) * 22 + T.rnd(i, 2) * 20, 2 + T.rnd(i, 3) * 18, size, Color3.fromRGB(255, 255, 255), 0.5 + T.rnd(i, 4) * 0.3)

					if i % 4 == 0 then
						local wave = T.dot(deco, (i - 1) * 22, 17, 30, Color3.fromRGB(0, 150, 210), 0.35)
						wave.Size = UDim2.new(0, 30, 0, 12)
					end
				end,
			})
		end

		T.greenForest = function(bar)
			T.themedBar(bar, {
				base = Color3.fromRGB(32, 98, 44),
				trim = Color3.fromRGB(140, 200, 90),
				stroke = Color3.fromRGB(10, 40, 16),
				arrow = Color3.fromRGB(10, 56, 24),
				spacing = 16,
				item = function(deco, i)
					local size = 12 + math.floor(T.rnd(i, 1) * 12)
					local shade = 40 + math.floor(T.rnd(i, 2) * 40)
					T.glyph(deco, utf8.char(9650), (i - 1) * 16 - 2, 25 - size, size, Color3.fromRGB(14, shade + 20, 24), 0.1)

					if i % 5 == 0 then
						T.dot(deco, (i - 1) * 16 + 4, 3 + T.rnd(i, 3) * 6, 4, Color3.fromRGB(190, 255, 120), 0.2)
					end
				end,
			})
		end

		T.honeyDrops = function(bar)
			T.themedBar(bar, {
				base = Color3.fromRGB(235, 160, 20),
				trim = Color3.fromRGB(255, 220, 110),
				stroke = Color3.fromRGB(80, 40, 0),
				arrow = Color3.fromRGB(90, 50, 0),
				spacing = 26,
				item = function(deco, i)
					local x = (i - 1) * 26 + T.rnd(i, 1) * 14

					-- a drip hanging from the top edge
					if i % 2 == 0 then
						local length = 7 + T.rnd(i, 2) * 12
						local drip = T.dot(deco, x, -6, 8, Color3.fromRGB(255, 205, 70), 0)
						drip.Size = UDim2.new(0, 8, 0, length + 6)
						T.dot(deco, x + 1, length - 1, 6, Color3.fromRGB(255, 232, 150), 0.3)
					end

					-- drops of honey scattered on the bar
					local size = 5 + math.floor(T.rnd(i, 3) * 8)
					T.dot(deco, x + 8, 4 + T.rnd(i, 4) * 14, size, Color3.fromRGB(190, 105, 0), 0.35)
					T.dot(deco, x + 9, 5 + T.rnd(i, 4) * 14, math.max(2, size - 4), Color3.fromRGB(255, 225, 120), 0.4)
				end,
			})
		end

		T.purpleBliss = function(bar)
			T.themedBar(bar, {
				base = Color3.fromRGB(92, 38, 158),
				trim = Color3.fromRGB(210, 170, 255),
				stroke = Color3.fromRGB(34, 8, 66),
				arrow = Color3.fromRGB(50, 16, 96),
				spacing = 18,
				item = function(deco, i)
					local stripe = Instance.new("Frame")
					stripe.AnchorPoint = Vector2.new(0.5, 0.5)
					stripe.BackgroundColor3 = Color3.fromRGB(190, 140, 255)
					stripe.BackgroundTransparency = 0.55
					stripe.BorderSizePixel = 0
					stripe.Position = UDim2.new(0, (i - 2) * 18, 0.5, 0)
					stripe.Rotation = 40
					stripe.Size = UDim2.new(0, 4, 0, 64)
					stripe.ZIndex = 3
					stripe.Parent = deco

					if i % 2 == 1 then
						local size = 8 + math.floor(T.rnd(i, 1) * 8)
						T.glyph(deco, utf8.char(9733), (i - 1) * 18 + T.rnd(i, 2) * 8, 1 + T.rnd(i, 3) * 12, size, Color3.fromRGB(255, 255, 255), 0.05 + T.rnd(i, 4) * 0.3)
					end
				end,
			})
		end

		T.halloween = function(bar)
			T.themedBar(bar, {
				base = Color3.fromRGB(226, 96, 0),
				trim = Color3.fromRGB(20, 12, 6),
				stroke = Color3.fromRGB(30, 10, 0),
				arrow = Color3.fromRGB(30, 10, 0),
				spacing = 30,
				item = function(deco, i)
					T.glyph(deco, utf8.char(127875), (i - 1) * 30 + (i % 2) * 6, 2 + (i % 2) * 3, 18, Color3.fromRGB(255, 255, 255), 0)
				end,
			})
		end

		-- ---- Blue Ocean ----
		-- deep navy backgrounds, ocean-blue accents, bubbles on every title bar
		T.themes["Blue Ocean"] = {
			colors = {
				bg = Color3.fromRGB(6, 22, 40),
				modal = Color3.fromRGB(8, 28, 50),
				row = Color3.fromRGB(10, 34, 60),
				header = Color3.fromRGB(14, 52, 88),
				hover = Color3.fromRGB(20, 68, 110),
				raised = Color3.fromRGB(28, 86, 134),
				divider = Color3.fromRGB(24, 70, 110),
				accent = Color3.fromRGB(0, 119, 182),
			},
			bar = function(bar)
				T.blueOcean(bar)
			end,
		}

		-- ---- Green Forest ----
		-- dark pine backgrounds, leaf-green accents, a row of trees on every title bar
		T.themes["Green Forest"] = {
			colors = {
				bg = Color3.fromRGB(10, 26, 16),
				modal = Color3.fromRGB(12, 32, 20),
				row = Color3.fromRGB(15, 40, 24),
				header = Color3.fromRGB(24, 62, 36),
				hover = Color3.fromRGB(32, 78, 46),
				raised = Color3.fromRGB(42, 96, 58),
				divider = Color3.fromRGB(40, 84, 52),
				accent = Color3.fromRGB(46, 125, 50),
			},
			bar = function(bar)
				T.greenForest(bar)
			end,
		}

		-- ---- Honey ----
		-- warm amber-brown backgrounds, honey accents, honey drops dripping across every title bar
		T.themes["Honey"] = {
			colors = {
				bg = Color3.fromRGB(34, 23, 6),
				modal = Color3.fromRGB(41, 28, 8),
				row = Color3.fromRGB(50, 34, 10),
				header = Color3.fromRGB(80, 56, 14),
				hover = Color3.fromRGB(100, 70, 18),
				raised = Color3.fromRGB(124, 88, 24),
				divider = Color3.fromRGB(110, 78, 20),
				accent = Color3.fromRGB(230, 160, 20),
			},
			bar = function(bar)
				T.honeyDrops(bar)
			end,
		}

		-- ---- Purple Bliss ----
		-- deep violet backgrounds, purple accents, stars and stripes on every title bar
		T.themes["Purple Bliss"] = {
			colors = {
				bg = Color3.fromRGB(18, 10, 32),
				modal = Color3.fromRGB(23, 13, 40),
				row = Color3.fromRGB(29, 17, 50),
				header = Color3.fromRGB(50, 30, 84),
				hover = Color3.fromRGB(64, 40, 104),
				raised = Color3.fromRGB(80, 52, 128),
				divider = Color3.fromRGB(70, 46, 110),
				accent = Color3.fromRGB(138, 66, 200),
			},
			bar = function(bar)
				T.purpleBliss(bar)
			end,
		}

		-- ---- Halloween ----
		-- near-black backgrounds, pumpkin-orange accents, jack-o'-lanterns along every title bar
		T.themes["Halloween"] = {
			colors = {
				bg = Color3.fromRGB(18, 11, 6),
				modal = Color3.fromRGB(24, 14, 7),
				row = Color3.fromRGB(30, 18, 9),
				header = Color3.fromRGB(58, 32, 10),
				hover = Color3.fromRGB(76, 42, 12),
				raised = Color3.fromRGB(96, 54, 16),
				divider = Color3.fromRGB(86, 48, 14),
				accent = Color3.fromRGB(230, 100, 10),
			},
			bar = function(bar)
				T.halloween(bar)
			end,
		}

		-- ---- engine -------------------------------------------------------------------------
		-- recolors one thing (and decorates it if it's a title bar)
		T.visit = function(inst)
			if not inst:IsA("GuiObject") then
				return
			end

			local target = T.map[T.key(inst.BackgroundColor3)]

			if target and not T.saved[inst] then
				T.saved[inst] = { inst.BackgroundColor3, target }
				inst.BackgroundColor3 = target

				-- if the script tweens it back to a stock color later, paint it again
				table.insert(T.connections, inst:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
					local info = T.saved[inst]
					local again = info and T.map[T.key(inst.BackgroundColor3)]

					if again then
						info[1] = inst.BackgroundColor3
						info[2] = again
						inst.BackgroundColor3 = again
					end
				end))
			end

			if inst.Name == "Bar" and inst:IsA("Frame") and inst:FindFirstChild("Title") then
				local theme = T.themes[T.current]

				if theme and theme.bar then
					theme.bar(inst)
				end
			end
		end

		-- themes everything in a GUI now, and everything added to it later
		T.watchRoot = function(root)
			for _, inst in ipairs(root:GetDescendants()) do
				pcall(T.visit, inst)
			end

			table.insert(T.connections, root.DescendantAdded:Connect(function(inst)
				task.defer(function()
					if T.current ~= "Default" then
						pcall(T.visit, inst)
					end
				end)
			end))
		end

		-- another GUI that should follow the theme (the hopping banner)
		T.addRoot = function(root)
			for _, existing in ipairs(T.roots) do
				if existing == root then
					return
				end
			end

			table.insert(T.roots, root)

			if T.current ~= "Default" then
				T.watchRoot(root)
			end
		end

		-- puts every original color and title bar back
		T.revert = function()
			for _, connection in ipairs(T.connections) do
				connection:Disconnect()
			end

			T.connections = {}

			for inst, info in pairs(T.saved) do
				if inst.Parent and T.key(inst.BackgroundColor3) == T.key(info[2]) then
					inst.BackgroundColor3 = info[1]
				end
			end

			T.saved = {}
			local bars = {}

			for bar in pairs(T.bars) do
				table.insert(bars, bar)
			end

			for _, bar in ipairs(bars) do
				T.undecorate(bar)
			end

			T.map = {}
			T.current = "Default"
		end

		T.apply = function(name)
			if name == T.current then
				return
			end

			T.revert()

			local theme = T.themes[name]

			if not theme then
				if uiLook and uiLook.listeners then
					for _, fn in ipairs(uiLook.listeners) do
						pcall(fn, cfg and cfg.look or {})
					end
				end
				return -- "Default" (or an unknown name): everything is back to stock
			end

			T.current = name
			T.map = {}

			for role, color in pairs(theme.colors) do
				local stock = T.roles[role]

				if stock then
					T.map[T.key(stock)] = color
				end
			end

			for i = #T.roots, 1, -1 do
				if not T.roots[i].Parent then
					table.remove(T.roots, i)
				end
			end

			for _, root in ipairs(T.roots) do
				T.watchRoot(root)
			end

			if uiLook and uiLook.listeners then
				for _, fn in ipairs(uiLook.listeners) do
					pcall(fn, cfg and cfg.look or {})
				end
			end
		end
	end
