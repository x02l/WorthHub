return function(Core)
	local UIS = game:GetService("UserInputService")

	local new, corner, stroke, text, tw = Core.new, Core.corner, Core.stroke, Core.text, Core.tw
	local ripple, makeGlow, fadeLine = Core.ripple, Core.makeGlow, Core.fadeLine
	local P, SYMBOL, DEFAULT_FONT, rng = Core.P, Core.SYMBOL, Core.DEFAULT_FONT, Core.rng
	local SetState, SaveSettings = Core.SetState, Core.SaveSettings
	local setStatus, notify = Core.setStatus, Core.notify
	local updaters, guiMouse = Core.updaters, Core.guiMouse
	local ToggleActions, SliderActions = Core.ToggleActions, Core.SliderActions
	local ButtonActions, DropdownActions = Core.ButtonActions, Core.DropdownActions

	local openDrop = nil
	local function closeDropdown()
		if openDrop then
			local d = openDrop
			openDrop = nil
			d.close()
		end
	end
	Core.closeDropdown = closeDropdown

	local function pointIn(gobj, m)
		local p, s = gobj.AbsolutePosition, gobj.AbsoluteSize
		return m.X >= p.X and m.X <= p.X + s.X and m.Y >= p.Y and m.Y <= p.Y + s.Y
	end
	Core.pointIn = pointIn

	Core.bind(UIS.InputBegan, function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseButton1 or not openDrop then return end
		local m = guiMouse()
		if pointIn(openDrop.list, m) or pointIn(openDrop.btn, m) then return end
		closeDropdown()
	end)

	local function storeFor(rd)
		if rd and rd.store == "set" then return SetState, SaveSettings end
		return Core.hooks.state, Core.hooks.save
	end

	local function makeToggle(row, name, rd)
		local holder = new("Frame", {
			Size = UDim2.fromOffset(42, 22),
			Position = UDim2.new(1, -4, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundTransparency = 1,
		}, row)
		local track = new("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = P.Off,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 2,
		}, holder)
		corner(track, 11)
		local st = stroke(track, P.Line, 1, 0.3)
		local knob = new("Frame", {
			Size = UDim2.fromOffset(16, 16),
			Position = UDim2.fromOffset(3, 3),
			BackgroundColor3 = P.Soft,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, track)
		corner(knob, 8)

		local key = rd and rd.key
		local store, saveFn = storeFor(rd)
		local on = false
		if key and store then on = store[key] == true end

		local function apply()
			tw(track, 0.3, { BackgroundColor3 = on and Color3.fromRGB(222, 222, 228) or P.Off })
			tw(knob, 0.45, {
				Position = on and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3),
				Size = UDim2.fromOffset(16, 16),
				BackgroundColor3 = on and Color3.fromRGB(18, 18, 22) or P.Soft,
			}, Enum.EasingStyle.Back)
			tw(st, 0.3, { Transparency = on and 0.8 or 0.3 })
		end
		if on then apply() end

		local function burst()
			local ring = new("Frame", {
				Size = UDim2.fromOffset(42, 22),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundTransparency = 1,
				ZIndex = 4,
			}, holder)
			new("UICorner", { CornerRadius = UDim.new(0, 11) }, ring)
			local rs = stroke(ring, P.White, 2, 0.2)
			tw(ring, 0.55, { Size = UDim2.fromOffset(72, 40) }, Enum.EasingStyle.Quad)
			tw(rs, 0.55, { Transparency = 1, Thickness = 0.5 }, Enum.EasingStyle.Quad)
			task.delay(0.6, function() pcall(function() ring:Destroy() end) end)
		end

		track.MouseButton1Down:Connect(function() tw(knob, 0.12, { Size = UDim2.fromOffset(22, 16) }) end)
		track.MouseButton1Click:Connect(function()
			on = not on
			apply()
			if on then burst() end
			setStatus(name .. "  ·  " .. (on and "ON" or "OFF"))
			if key and store then
				store[key] = on
				pcall(saveFn)
				if not (rd and rd.store == "set") then pcall(Core.hooks.onToggle, key) end
			end
			if SetState.toggleAlerts ~= false then
				notify(name, on and "Enabled" or "Disabled", 1.8, on and "ok" or "info")
			end
			local act = ToggleActions[name]
			if act then
				task.spawn(function()
					local ok, err = pcall(act, on)
					if not ok then warn("[WorthHUB] " .. name .. ": " .. tostring(err)) end
				end)
			end
		end)
		track.MouseLeave:Connect(function() tw(knob, 0.15, { Size = UDim2.fromOffset(16, 16) }) end)
	end

	local function makeSlider(row, name, rd, win)
		local mn, mx = rd.min or 0, rd.max or 1
		local dec = rd.dec or 0
		local key = rd.key
		local store, saveFn = storeFor(rd)
		local startVal = rd.default or mn
		if key and store and type(store[key]) == "number" then startVal = store[key] end
		local function fmt(v) return string.format("%." .. dec .. "f", v) end

		local lbl = text(row, name, 20, P.Soft, nil, {
			Position = UDim2.fromOffset(6, 0),
			Size = UDim2.new(1, -64, 0, 24),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		local val = text(row, fmt(startVal), 18, P.Dim, nil, {
			Position = UDim2.new(1, -6, 0, 0),
			AnchorPoint = Vector2.new(1, 0),
			Size = UDim2.fromOffset(54, 24),
			TextXAlignment = Enum.TextXAlignment.Right,
		})
		local track = new("Frame", {
			Position = UDim2.new(0, 8, 0, 33),
			Size = UDim2.new(1, -16, 0, 4),
			BackgroundColor3 = P.Off,
			BorderSizePixel = 0,
		}, row)
		corner(track, 2)
		local target = math.clamp((startVal - mn) / (mx - mn), 0, 1)
		local cur = target
		local fill = new("Frame", {
			Size = UDim2.fromScale(cur, 1),
			BackgroundColor3 = P.White,
			BorderSizePixel = 0,
		}, track)
		corner(fill, 2)
		new("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(100, 100, 108), P.White) }, fill)
		local knob = new("Frame", {
			Size = UDim2.fromOffset(12, 12),
			Position = UDim2.fromScale(cur, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = P.White,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, track)
		corner(knob, 6)
		local kst = stroke(knob, P.White, 2, 0.75)
		local hit = new("TextButton", {
			Position = UDim2.fromOffset(0, 22),
			Size = UDim2.new(1, 0, 0, 22),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 6,
		}, row)

		local sliding, lastFire = false, 0
		local function actual()
			local v = mn + target * (mx - mn)
			if dec == 0 then v = math.floor(v + 0.5) end
			return v
		end
		local function fire(save)
			local v = actual()
			if key and store then
				store[key] = v
				if save then pcall(saveFn) end
			end
			local sact = SliderActions[name]
			if sact then pcall(sact, v) end
		end
		local function setX(x)
			target = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		end
		local function grow(big)
			tw(knob, 0.3, { Size = big and UDim2.fromOffset(17, 17) or UDim2.fromOffset(12, 12) }, Enum.EasingStyle.Back)
			tw(kst, 0.25, { Transparency = big and 0.35 or 0.75, Thickness = big and 4 or 2 })
		end
		hit.MouseEnter:Connect(function() if not sliding then grow(true) end end)
		hit.MouseLeave:Connect(function() if not sliding then grow(false) end end)
		hit.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				sliding = true
				grow(true)
				tw(val, 0.2, { TextColor3 = P.White })
				setX(i.Position.X)
			end
		end)
		win.bind(UIS.InputChanged, function(i)
			if sliding and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				setX(i.Position.X)
			end
		end)
		win.bind(UIS.InputEnded, function(i)
			if sliding and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
				sliding = false
				grow(false)
				tw(val, 0.4, { TextColor3 = P.Dim })
				fire(true)
				setStatus(name .. "  ·  " .. fmt(actual()))
			end
		end)
		updaters[#updaters + 1] = function(dt)
			if not row.Parent then return "done" end
			if math.abs(target - cur) > 0.0004 then
				cur = cur + (target - cur) * (1 - math.exp(-dt * 16))
				fill.Size = UDim2.fromScale(cur, 1)
				knob.Position = UDim2.fromScale(cur, 0.5)
				val.Text = fmt(mn + cur * (mx - mn))
			end
			if sliding and os.clock() - lastFire > 0.06 then
				lastFire = os.clock()
				fire(false)
			end
		end
		return lbl
	end

	local function makeDropdown(row, page, name, rd, win)
		local optNames = (rd and rd.options) or { "Option 1", "Option 2", "Option 3" }
		local key = rd and rd.key
		local N = #optNames
		local VIS = math.min(N, 6)
		local OPT_PITCH = 26
		local overlay, main = win.overlay, win.main

		local btn = new("TextButton", {
			Size = UDim2.fromOffset(118, 26),
			Position = UDim2.new(1, -4, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = P.Card2,
			Text = "",
			AutoButtonColor = false,
			ClipsDescendants = true,
			ZIndex = 3,
		}, row)
		corner(btn, 7)
		local bst = stroke(btn, P.Line, 1, 0.3)
		local lbl = text(btn, "Select", 18, P.Soft, nil, {
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -30, 1, 0),
			ZIndex = 4,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		local arrow = text(btn, "▾", 16, P.White, SYMBOL, {
			Position = UDim2.new(1, -24, 0, 0),
			Size = UDim2.fromOffset(18, 26),
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 4,
		})

		local LIST_H = VIS * OPT_PITCH + 8
		local shell = new("Frame", {
			BackgroundTransparency = 1,
			Visible = false,
			Size = UDim2.fromOffset(118, 0),
			ZIndex = 51,
		}, overlay)
		makeGlow(shell, P.Black, 14, 0.5, 50, 10, 7, 5)
		local list = new("ScrollingFrame", {
			BackgroundColor3 = P.Card2,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 51,
			BorderSizePixel = 0,
			ScrollBarThickness = (N > VIS) and 3 or 0,
			ScrollBarImageColor3 = P.Dim,
			CanvasSize = UDim2.fromOffset(0, N * OPT_PITCH + 8),
			ScrollingDirection = Enum.ScrollingDirection.Y,
		}, shell)
		corner(list, 8)
		stroke(list, P.White, 1, 0.65)

		local store, saveFn = storeFor(rd)
		local selIdx = 0
		local initial = (key and store and store[key]) or (rd and rd.default)
		if initial then
			selIdx = table.find(optNames, initial) or 0
			if selIdx > 0 then lbl.Text = optNames[selIdx] end
		end

		local opts = {}
		local function paint(i, hov)
			local o = opts[i]
			tw(o, 0.2, {
				BackgroundTransparency = hov and 0.88 or (selIdx == i and 0.93 or 1),
				TextColor3 = (hov or selIdx == i) and P.White or P.Soft,
			})
		end
		for i = 1, N do
			local o = new("TextButton", {
				Size = UDim2.new(1, -(N > VIS and 14 or 8), 0, 24),
				Position = UDim2.fromOffset(4, 4 + (i - 1) * OPT_PITCH),
				BackgroundColor3 = P.White,
				BackgroundTransparency = (selIdx == i) and 0.93 or 1,
				Text = optNames[i],
				TextColor3 = (selIdx == i) and P.White or P.Soft,
				TextSize = 18,
				Font = DEFAULT_FONT,
				AutoButtonColor = false,
				ZIndex = 52,
				ClipsDescendants = true,
			}, list)
			corner(o, 6)
			opts[i] = o
			o.MouseEnter:Connect(function() paint(i, true) end)
			o.MouseLeave:Connect(function() paint(i, false) end)
			o.MouseButton1Click:Connect(function()
				ripple(o)
				local prev = selIdx
				selIdx = i
				if prev > 0 then paint(prev, false) end
				paint(i, false)
				lbl.Text = optNames[i]
				lbl.TextColor3 = P.White
				tw(lbl, 0.6, { TextColor3 = P.Soft })
				setStatus(name .. "  ·  " .. optNames[i])
				if key and store then
					store[key] = optNames[i]
					pcall(saveFn)
				end
				local dact = DropdownActions[name]
				if dact then pcall(dact, optNames[i]) end
				closeDropdown()
			end)
		end

		local token = 0
		local this = { btn = btn, list = list }
		this.close = function()
			token = token + 1
			local my = token
			tw(shell, 0.22, { Size = UDim2.fromOffset(shell.Size.X.Offset, 0) })
			tw(arrow, 0.3, { Rotation = 0 })
			tw(bst, 0.3, { Transparency = 0.3, Color = P.Line })
			task.delay(0.24, function() if token == my then shell.Visible = false end end)
		end

		btn.MouseEnter:Connect(function() tw(btn, 0.2, { BackgroundColor3 = P.Sel }) end)
		btn.MouseLeave:Connect(function() tw(btn, 0.2, { BackgroundColor3 = P.Card2 }) end)
		btn.MouseButton1Click:Connect(function()
			ripple(btn)
			if openDrop == this then
				closeDropdown()
				return
			end
			closeDropdown()
			openDrop = this
			token = token + 1
			local ap, mp = btn.AbsolutePosition, main.AbsolutePosition
			shell.Position = UDim2.fromOffset(ap.X - mp.X, ap.Y - mp.Y + 30)
			shell.Size = UDim2.fromOffset(btn.AbsoluteSize.X, 0)
			shell.Visible = true
			list.CanvasPosition = Vector2.zero
			tw(shell, 0.38, { Size = UDim2.fromOffset(btn.AbsoluteSize.X, LIST_H) }, Enum.EasingStyle.Back)
			tw(arrow, 0.38, { Rotation = 180 }, Enum.EasingStyle.Back)
			tw(bst, 0.3, { Transparency = 0.05, Color = P.White })
			for i, o in ipairs(opts) do
				o.TextTransparency = 1
				task.delay(0.05 + math.min(i - 1, 6) * 0.05, function()
					if openDrop == this then tw(o, 0.3, { TextTransparency = 0 }) end
				end)
			end
		end)
		page.sf:GetPropertyChangedSignal("CanvasPosition"):Connect(closeDropdown)
	end


	local GOOD_C, BAD_C, NONE_C = Color3.fromRGB(80, 230, 140), Color3.fromRGB(255, 95, 110), Color3.fromRGB(110, 110, 120)

	local function makeStatus(row, name)
		local lbl = text(row, name, 19, P.Soft, nil, {
			Position = UDim2.fromOffset(6, 0),
			Size = UDim2.new(0.55, -6, 0, 26),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		local detail = text(row, "", 16, P.Dim, nil, {
			Position = UDim2.new(0.5, 0, 0, 0),
			Size = UDim2.new(0.5, -34, 0, 26),
			TextXAlignment = Enum.TextXAlignment.Right,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		local icon = new("Frame", {
			Size = UDim2.fromOffset(20, 20),
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -5, 0, 13),
			BackgroundColor3 = NONE_C,
			BackgroundTransparency = 0.8,
			BorderSizePixel = 0,
		}, row)
		corner(icon, 10)
		local function bar(w, h, rot, dx, dy)
			local f = new("Frame", {
				Size = UDim2.fromOffset(w, h),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, dx, 0.5, dy),
				Rotation = rot,
				BorderSizePixel = 0,
				BackgroundColor3 = P.White,
				Visible = false,
			}, icon)
			corner(f, 2)
			return f
		end
		local tickA, tickB = bar(2.5, 6, -45, -3.2, 1.6), bar(2.5, 11, 45, 1.8, -0.6)
		local crossA, crossB = bar(2.5, 11, 45, 0, 0), bar(2.5, 11, -45, 0, 0)
		local dash = bar(8, 2.5, 0, 0, 0)

		local track = new("Frame", {
			Position = UDim2.new(0, 6, 0, 26),
			Size = UDim2.new(1, -12, 0, 3),
			BackgroundColor3 = P.Off,
			BorderSizePixel = 0,
			Visible = false,
		}, row)
		corner(track, 2)
		local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = P.White, BorderSizePixel = 0 }, track)
		corner(fill, 2)

		local obj = { frame = row }
		local last = nil
		function obj.set(ok, det, frac)
			local key = tostring(ok) .. "|" .. tostring(det) .. "|" .. tostring(frac)
			if key == last then return end
			last = key
			local col = (ok == true) and GOOD_C or ((ok == false) and BAD_C or NONE_C)
			icon.BackgroundColor3 = col
			tickA.Visible, tickB.Visible = ok == true, ok == true
			crossA.Visible, crossB.Visible = ok == false, ok == false
			dash.Visible = ok == nil
			for _, f in ipairs({ tickA, tickB, crossA, crossB, dash }) do f.BackgroundColor3 = col end
			detail.Text = det or ""
			detail.TextColor3 = (ok == true) and Color3.fromRGB(170, 235, 200) or P.Dim
			lbl.TextColor3 = (ok == nil) and P.Dim or P.Soft
			if frac then
				track.Visible = true
				tw(fill, 0.3, { Size = UDim2.fromScale(math.clamp(frac, 0, 1), 1) })
				fill.BackgroundColor3 = col
			else
				track.Visible = false
			end
		end
		obj.set(nil, "", nil)
		Core.StatusRows[name] = Core.StatusRows[name] or {}
		table.insert(Core.StatusRows[name], obj)
		return lbl
	end

	local function makeButton(row, name)
		local btn = new("TextButton", {
			Size = UDim2.fromOffset(78, 24),
			Position = UDim2.new(1, -4, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = P.Card2,
			Text = "Run",
			TextColor3 = P.Soft,
			TextSize = 17,
			Font = DEFAULT_FONT,
			AutoButtonColor = false,
			ClipsDescendants = true,
			ZIndex = 3,
		}, row)
		corner(btn, 7)
		local bst = stroke(btn, P.Line, 1, 0.3)
		btn.MouseEnter:Connect(function()
			tw(btn, 0.2, { BackgroundColor3 = P.Sel, TextColor3 = P.White })
			tw(bst, 0.2, { Color = P.White, Transparency = 0.1 })
		end)
		btn.MouseLeave:Connect(function()
			tw(btn, 0.2, { BackgroundColor3 = P.Card2, TextColor3 = P.Soft })
			tw(bst, 0.2, { Color = P.Line, Transparency = 0.3 })
		end)
		btn.MouseButton1Click:Connect(function()
			ripple(btn)
			setStatus(name)
			local act = ButtonActions[name]
			if act then
				task.spawn(function()
					local ok, err = pcall(act)
					if not ok then warn("[WorthHUB] " .. name .. ": " .. tostring(err)) end
				end)
			end
		end)
	end

	local ROW_H = { toggle = 28, dropdown = 28, button = 28, slider = 46, info = 22, status = 30 }

	function Core.cardShell(parent, height)
		local holder = new("Frame", {
			Size = UDim2.new(1, 0, 0, height),
			BackgroundTransparency = 1,
			LayoutOrder = #parent:GetChildren(),
		}, parent)
		local shadow = makeGlow(holder, P.Black, 10, 0.7, 0, 14, 4, 4)
		local card = new("CanvasGroup", {
			Size = UDim2.new(1, 0, 0, height),
			BackgroundColor3 = P.Card,
			BorderSizePixel = 0,
			GroupTransparency = 0,
			ZIndex = 1,
		}, holder)
		corner(card, 12)
		local st = stroke(card, P.Line, 1, 0.35)
		local sc = new("UIScale", { Scale = 1 }, card)

		card.MouseEnter:Connect(function()
			tw(st, 0.3, { Transparency = 0.05, Color = Color3.fromRGB(200, 200, 208) })
			tw(card, 0.3, { BackgroundColor3 = Color3.fromRGB(18, 18, 22) })
		end)
		card.MouseLeave:Connect(function()
			tw(st, 0.3, { Transparency = 0.35, Color = P.Line })
			tw(card, 0.3, { BackgroundColor3 = P.Card })
		end)
		return holder, card, sc, shadow, st
	end

	function Core.buildCard(parent, def, page, win)
		local fullH = 10 + 12 + 42 + 1 + 6 * (#def.Rows + 1)
		for _, rd0 in ipairs(def.Rows) do fullH = fullH + (ROW_H[rd0.type] or 28) end
		local holder, card, sc, shadow = Core.cardShell(parent, fullH)
		new("UIPadding", {
			PaddingTop = UDim.new(0, 10),
			PaddingBottom = UDim.new(0, 12),
			PaddingLeft = UDim.new(0, 14),
			PaddingRight = UDim.new(0, 14),
		}, card)
		new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, card)

		local top = new("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1, LayoutOrder = 0 }, card)
		local iconBox = new("Frame", {
			Size = UDim2.fromOffset(36, 36),
			Position = UDim2.fromOffset(0, 3),
			BackgroundColor3 = P.Card2,
			BorderSizePixel = 0,
		}, top)
		corner(iconBox, 10)
		local ist = stroke(iconBox, P.Line, 1, 0.4)
		local ic = text(iconBox, def.Icon, 22, P.White, SYMBOL, {
			Size = UDim2.fromScale(1, 1),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextStrokeColor3 = P.White,
			TextStrokeTransparency = 0.85,
		})
		text(top, def.Title, 22, P.White, nil, {
			Position = UDim2.fromOffset(48, 0),
			Size = UDim2.new(1, -76, 0, 24),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		text(top, def.Sub or "Worth Systems", 16, P.Dim, nil, {
			Position = UDim2.fromOffset(48, 24),
			Size = UDim2.new(1, -48, 0, 16),
		})

		local sep, sepG = fadeLine(card, UDim2.new(), UDim2.new(1, 0, 0, 1))
		sep.LayoutOrder = 1
		local phase = rng:NextNumber(0, 6)

		local collapsed = false
		local chev = text(top, "▾", 18, P.Dim, SYMBOL, {
			Position = UDim2.new(1, -24, 0, 0),
			Size = UDim2.fromOffset(24, 42),
			TextXAlignment = Enum.TextXAlignment.Center,
		})
		local topBtn = new("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 8,
		}, top)
		topBtn.MouseEnter:Connect(function() tw(chev, 0.2, { TextColor3 = P.White }) end)
		topBtn.MouseLeave:Connect(function() tw(chev, 0.2, { TextColor3 = P.Dim }) end)
		topBtn.MouseButton1Click:Connect(function()
			collapsed = not collapsed
			closeDropdown()
			local h = collapsed and (10 + 42 + 12) or fullH
			tw(card, 0.45, { Size = UDim2.new(1, 0, 0, h) }, Enum.EasingStyle.Quint)
			tw(holder, 0.45, { Size = UDim2.new(1, 0, 0, h) }, Enum.EasingStyle.Quint)
			tw(chev, 0.4, { Rotation = collapsed and -90 or 0 }, Enum.EasingStyle.Back)
			setStatus(def.Title .. "  ·  " .. (collapsed and "Collapsed" or "Expanded"))
		end)

		for i, rd in ipairs(def.Rows) do
			local row = new("Frame", {
				Size = UDim2.new(1, 0, 0, ROW_H[rd.type] or 28),
				BackgroundColor3 = P.White,
				BackgroundTransparency = 1,
				LayoutOrder = i + 1,
			}, card)
			corner(row, 6)
			local lbl
			local lockedSea = rd.req and Core.hooks.sea and not table.find(rd.req, Core.hooks.sea)
			if lockedSea and rd.type ~= "info" then
				lbl = text(row, rd.name, 20, P.Dim, nil, {
					Position = UDim2.fromOffset(6, 0),
					Size = UDim2.new(1, -110, 0, (rd.type == "slider") and 24 or 28),
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
				text(row, "Sea " .. table.concat(rd.req, "/") .. " only", 16, P.Dim, nil, {
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -4, 0, (rd.type == "slider") and 2 or 4),
					Size = UDim2.fromOffset(100, 20),
					TextXAlignment = Enum.TextXAlignment.Right,
				})
			elseif rd.type == "slider" then
				lbl = makeSlider(row, rd.name, rd, win)
			elseif rd.type == "status" then
				lbl = makeStatus(row, rd.name)
			elseif rd.type == "info" then
				lbl = text(row, rd.name, 18, P.Dim, nil, {
					Position = UDim2.fromOffset(6, 0),
					Size = UDim2.new(0.34, 0, 1, 0),
				})
				Core.InfoLabels[rd.name] = text(row, "...", 18, P.White, nil, {
					Position = UDim2.new(0.34, 0, 0, 0),
					Size = UDim2.new(0.66, -6, 1, 0),
					TextXAlignment = Enum.TextXAlignment.Right,
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
			else
				local labelW = (rd.type == "dropdown" and -132) or (rd.type == "button" and -92) or -60
				lbl = text(row, rd.name, 20, P.Soft, nil, {
					Position = UDim2.fromOffset(6, 0),
					Size = UDim2.new(1, labelW, 1, 0),
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
				if rd.type == "toggle" then
					makeToggle(row, rd.name, rd)
				elseif rd.type == "button" then
					makeButton(row, rd.name)
				else
					makeDropdown(row, page, rd.name, rd, win)
				end
			end
			row.MouseEnter:Connect(function()
				tw(row, 0.2, { BackgroundTransparency = 0.955 })
				if rd.type ~= "info" and rd.type ~= "status" and not lockedSea then tw(lbl, 0.2, { TextColor3 = P.White }) end
			end)
			row.MouseLeave:Connect(function()
				tw(row, 0.2, { BackgroundTransparency = 1 })
				if rd.type ~= "info" and rd.type ~= "status" and not lockedSea then tw(lbl, 0.2, { TextColor3 = P.Soft }) end
			end)
		end

		card.MouseEnter:Connect(function() tw(ist, 0.3, { Transparency = 0.05, Color = P.White }) end)
		card.MouseLeave:Connect(function() tw(ist, 0.3, { Transparency = 0.4, Color = P.Line }) end)
		updaters[#updaters + 1] = function(dt, t)
			if not ic.Parent then return "done" end
			ic.TextStrokeTransparency = 0.82 + 0.1 * math.sin(t * 2 + #def.Title)
			sepG.Offset = Vector2.new(math.sin(t * 0.8 + phase) * 0.45, 0)
		end

		page.cards[#page.cards + 1] = { frame = card, scale = sc, shadow = shadow }
		return holder
	end
end
