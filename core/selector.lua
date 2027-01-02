return function(Core)
	local new, corner, stroke, text, tw = Core.new, Core.corner, Core.stroke, Core.text, Core.tw
	local ripple, makeGlow = Core.ripple, Core.makeGlow
	local P, SYMBOL, DEFAULT_FONT = Core.P, Core.SYMBOL, Core.DEFAULT_FONT
	local updaters = Core.updaters

	local CATEGORIES = { "All", "Popular", "Combat", "Tycoon", "Simulation", "Obby", "Others" }
	local UNIVERSAL = {
		name = "Universal",
		icon = "◈",
		feats = "Works in any game",
		cats = { Popular = true, Others = true },
		universal = true,
	}

	local function Initials(g)
		if g.universal then
			return g.icon
		end
		local out = ""
		for word in string.gmatch(g.name, "%S+") do
			out = out .. string.upper(string.sub(word, 1, 1))
			if #out >= 2 then
				break
			end
		end
		return out
	end

	function Core.showSelector(opts)
		Core.selectorConfig = opts
		local detected = opts.detected
		local win = Core.createWindow({ width = 640, height = 560, minimizable = false })

		local sf = new("ScrollingFrame", {
			Position = UDim2.fromOffset(8, 8),
			Size = UDim2.new(1, -16, 1, -16),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = P.Dim,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(),
		}, win.body)

		local content = new("Frame", {
			Position = UDim2.fromOffset(8, 4),
			Size = UDim2.fromOffset(600, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		}, sf)
		new("UIListLayout", { Padding = UDim.new(0, 14), SortOrder = Enum.SortOrder.LayoutOrder }, content)

		local head = new("Frame", { Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1, LayoutOrder = 1 }, content)
		local ib = new("Frame", {
			Size = UDim2.fromOffset(46, 46),
			Position = UDim2.fromOffset(2, 3),
			BackgroundColor3 = P.Card2,
			BorderSizePixel = 0,
		}, head)
		corner(ib, 14)
		stroke(ib, P.Line, 1, 0.35)
		local ibGlow = makeGlow(ib, P.White, 14, 0.92, 0, 14, 8)
		if Core.logoAsset then
			Core.logoImage(ib, UDim2.new(1, -8, 1, -8), UDim2.fromOffset(4, 4), 4)
		else
			text(ib, "⁜", 28, P.White, SYMBOL, {
				Size = UDim2.fromScale(1, 1),
				TextXAlignment = Enum.TextXAlignment.Center,
				TextStrokeColor3 = P.White,
				TextStrokeTransparency = 0.8,
			})
		end
		text(head, "Select Mode", 26, P.White, nil, {
			Position = UDim2.fromOffset(62, 2),
			Size = UDim2.new(1, -62, 0, 28),
		})
		local subtitle = detected and ("Detected game: " .. detected.name)
			or "No supported game detected. Universal works everywhere."
		text(head, subtitle, 16, P.Dim, nil, {
			Position = UDim2.fromOffset(62, 30),
			Size = UDim2.new(1, -62, 0, 18),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		updaters[#updaters + 1] = function(dt, t)
			if not ib.Parent then return "done" end
			ibGlow.ImageTransparency = 0.9 + 0.05 * math.sin(t * 1.8)
		end

		local srow = new("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, LayoutOrder = 2 }, content)
		local sbox = new("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = P.Card,
			BorderSizePixel = 0,
		}, srow)
		corner(sbox, 12)
		local sst = stroke(sbox, P.Line, 1, 0.35)
		local sglow = makeGlow(sbox, P.White, 12, 1, 0, 12, 8)
		local mg = new("Frame", {
			Size = UDim2.fromOffset(12, 12),
			Position = UDim2.fromOffset(15, 12),
			BackgroundTransparency = 1,
		}, sbox)
		corner(mg, 6)
		stroke(mg, P.Dim, 1.6, 0)
		new("Frame", {
			Size = UDim2.fromOffset(6, 1.6),
			Position = UDim2.fromOffset(28, 27),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Rotation = 45,
			BackgroundColor3 = P.Dim,
			BorderSizePixel = 0,
		}, sbox)
		local search = new("TextBox", {
			Position = UDim2.fromOffset(38, 0),
			Size = UDim2.new(1, -48, 1, 0),
			BackgroundTransparency = 1,
			TextColor3 = P.White,
			PlaceholderColor3 = P.Dim,
			PlaceholderText = "Search game...",
			Text = "",
			ClearTextOnFocus = false,
			TextSize = 19,
			Font = DEFAULT_FONT,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, sbox)
		search.Focused:Connect(function()
			tw(sst, 0.25, { Color = P.White, Transparency = 0.1 })
			tw(sglow, 0.3, { ImageTransparency = 0.88 })
		end)
		search.FocusLost:Connect(function()
			tw(sst, 0.25, { Color = P.Line, Transparency = 0.35 })
			tw(sglow, 0.3, { ImageTransparency = 1 })
		end)

		local crow = new("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = 3 }, content)
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 6),
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, crow)

		local grid = new("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = 4,
		}, content)
		new("UIGridLayout", {
			CellSize = UDim2.fromOffset(192, 82),
			CellPadding = UDim2.fromOffset(12, 16),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, grid)
		local emptyLbl = text(content, "No games found", 20, P.Dim, nil, {
			Size = UDim2.new(1, 0, 0, 40),
			TextXAlignment = Enum.TextXAlignment.Center,
			LayoutOrder = 5,
			Visible = false,
		})

		local picking = false
		local function pick(g)
			if picking then return end
			picking = true
			Core.setStatus("Loading  ·  " .. g.name)
			win.destroy(function()
				task.spawn(opts.onPick, g.universal and "universal" or g)
			end)
		end

		local list = { UNIVERSAL }
		if detected then list[#list + 1] = detected end
		for _, g in ipairs(opts.games) do
			if g ~= detected then list[#list + 1] = g end
		end

		local entries, cards = {}, {}
		for _, g in ipairs(list) do
			local holder, card, sc, shadow = Core.cardShell(grid, 82)
			local isCurrent = (g == detected)
			local thumb = new("Frame", {
				Size = UDim2.fromOffset(58, 58),
				Position = UDim2.fromOffset(12, 12),
				BackgroundColor3 = P.Card2,
				BorderSizePixel = 0,
			}, card)
			corner(thumb, 12)
			stroke(thumb, P.Line, 1, 0.4)
			new("UIGradient", {
				Color = ColorSequence.new(Color3.fromRGB(80, 80, 90), Color3.fromRGB(22, 22, 28)),
				Rotation = 45,
			}, thumb)
			local gi = text(card, Initials(g), g.universal and 30 or 26, P.White, g.universal and SYMBOL or nil, {
				Position = UDim2.fromOffset(12, 12),
				Size = UDim2.fromOffset(58, 58),
				TextXAlignment = Enum.TextXAlignment.Center,
				TextStrokeColor3 = P.White,
				TextStrokeTransparency = 0.8,
			})
			if g.image then
				local img = new("ImageLabel", {
					Size = UDim2.fromOffset(58, 58),
					Position = UDim2.fromOffset(12, 12),
					BackgroundTransparency = 1,
					Image = g.image,
					ScaleType = Enum.ScaleType.Crop,
					ZIndex = 4,
				}, card)
				corner(img, 12)
				Core.loadIcon(img, g)
			end
			text(card, g.name, 19, P.White, nil, {
				Position = UDim2.fromOffset(80, 12),
				Size = UDim2.new(1, -90, 0, 40),
				TextWrapped = true,
				TextYAlignment = Enum.TextYAlignment.Top,
			})
			local dot = new("Frame", {
				Size = UDim2.fromOffset(5, 5),
				Position = UDim2.fromOffset(82, 62),
				BackgroundColor3 = P.White,
				BackgroundTransparency = isCurrent and 0 or 0.25,
				BorderSizePixel = 0,
			}, card)
			corner(dot, 3)
			local featLbl = text(card, isCurrent and "Current game" or g.feats, 15, isCurrent and P.White or P.Dim, nil, {
				Position = UDim2.fromOffset(92, 56),
				Size = UDim2.new(1, -98, 0, 17),
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
			if isCurrent then
				stroke(card, P.White, 1.6, 0.15)
			end
			local click = new("TextButton", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Text = "",
				ZIndex = 10,
			}, card)
			click.MouseButton1Click:Connect(function()
				ripple(click)
				pick(g)
			end)
			updaters[#updaters + 1] = function(dt, t)
				if not gi.Parent then return "done" end
				gi.TextStrokeTransparency = 0.78 + 0.12 * math.sin(t * 2)
				if isCurrent then dot.BackgroundTransparency = 0.1 + 0.4 * (0.5 + 0.5 * math.sin(t * 3)) end
			end
			entries[#entries + 1] = { g = g, holder = holder, feat = featLbl, isCurrent = isCurrent }
			cards[#cards + 1] = { frame = card, scale = sc, shadow = shadow }
		end

		local function refreshDates()
			local U = Core.updates
			if not U then
				return
			end
			for _, e in ipairs(entries) do
				local path = e.g.universal and "universal/init.lua" or e.g.file
				local f = path and U.files[path]
				if f and f.ts then
					e.feat.Text = (e.isCurrent and "Current · " or "Updated ") .. U.short(f.ts) .. (e.isCurrent and "" or " ago")
				end
			end
		end
		if Core.updates then
			refreshDates()
			table.insert(Core.updates.listeners, function()
				if not sf.Parent then
					return true
				end
				refreshDates()
			end)
		end

		local cat = "All"
		local chips = {}
		local function applyFilter()
			local q = string.lower(search.Text or "")
			local shown = 0
			for _, e in ipairs(entries) do
				local okCat = (cat == "All") or (e.g.cats and e.g.cats[cat] == true)
				local okQ = (q == "") or (string.find(string.lower(e.g.name), q, 1, true) ~= nil)
				e.holder.Visible = okCat and okQ and true or false
				if okCat and okQ then shown = shown + 1 end
			end
			emptyLbl.Visible = (shown == 0)
		end

		for i, cn in ipairs(CATEGORIES) do
			local b = new("TextButton", {
				Size = UDim2.fromOffset(0, 30),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = (i == 1) and P.White or P.Card,
				Text = cn,
				TextColor3 = (i == 1) and P.Bg or P.Soft,
				TextSize = 17,
				Font = DEFAULT_FONT,
				AutoButtonColor = false,
				ClipsDescendants = true,
				LayoutOrder = i,
			}, crow)
			new("UIPadding", { PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11) }, b)
			corner(b, 15)
			local st = stroke(b, (i == 1) and P.White or P.Line, 1, (i == 1) and 0.05 or 0.35)
			chips[i] = { b = b, st = st, name = cn }
			b.MouseEnter:Connect(function()
				if cat ~= cn then tw(b, 0.2, { BackgroundColor3 = P.Card2, TextColor3 = P.White }) end
			end)
			b.MouseLeave:Connect(function()
				if cat ~= cn then tw(b, 0.2, { BackgroundColor3 = P.Card, TextColor3 = P.Soft }) end
			end)
			b.MouseButton1Click:Connect(function()
				ripple(b)
				cat = cn
				for _, c in ipairs(chips) do
					local sel = (c.name == cn)
					tw(c.b, 0.3, { BackgroundColor3 = sel and P.White or P.Card, TextColor3 = sel and P.Bg or P.Soft })
					tw(c.st, 0.3, { Transparency = sel and 0.05 or 0.35, Color = sel and P.White or P.Line })
				end
				applyFilter()
				Core.setStatus("Category  ·  " .. cn)
			end)
		end

		search:GetPropertyChangedSignal("Text"):Connect(applyFilter)
		applyFilter()

		win.show()
		task.delay(0.5, function()
			for i, c in ipairs(cards) do
				c.scale.Scale = 0.92
				c.frame.GroupTransparency = 1
				c.shadow.ImageTransparency = 1
				task.delay((i - 1) * 0.07, function()
					tw(c.scale, 0.55, { Scale = 1 }, Enum.EasingStyle.Back)
					tw(c.frame, 0.4, { GroupTransparency = 0 })
					tw(c.shadow, 0.6, { ImageTransparency = 0.62 })
				end)
			end
		end)
		task.delay(1.2, function() Core.setStatus("Select a mode to continue") end)
		return win
	end
end
