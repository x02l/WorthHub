return function(Core)
	local UIS = game:GetService("UserInputService")
	local RS = game:GetService("RunService")

	local new, corner, stroke, text, tw = Core.new, Core.corner, Core.stroke, Core.text, Core.tw
	local ripple, makeGlow, fadeLine = Core.ripple, Core.makeGlow, Core.fadeLine
	local P, SYMBOL = Core.P, Core.SYMBOL
	local CONFIG, gui = Core.CONFIG, Core.gui
	local guiMouse, calibrateOn = Core.guiMouse, Core.calibrateOn

	function Core.createWindow(opts)
		local W, H = opts.width, opts.height
		local HEADER_H = 58
		local w = {
			W = W,
			H = H,
			HEADER_H = HEADER_H,
			visible = true,
			ready = false,
			minimized = false,
			destroyed = false,
			uiBase = Core.SetState.uiScale or 1,
			conns = {},
		}

		local function effScale()
			local cam = workspace.CurrentCamera
			local fit = 1
			if cam then
				local vp = cam.ViewportSize
				fit = math.clamp(math.min((vp.X - 24) / W, (vp.Y - 24) / H), 0.4, 1)
			end
			return w.uiBase * fit
		end

		local function wbind(signal, fn)
			local c = signal:Connect(fn)
			w.conns[#w.conns + 1] = c
			Core.conns[#Core.conns + 1] = c
			return c
		end
		w.bind = wbind

		local root = new("Frame", {
			Name = "Root",
			Size = UDim2.fromOffset(W, H),
			Position = UDim2.new(0.5, 0, 0.5, -H / 2),
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
		}, gui)
		local rootScale = new("UIScale", { Scale = 0.9 }, root)
		w.root, w.rootScale = root, rootScale

		makeGlow(root, P.Black, 40, 0.45, 0, 16, 12, 10)

		local main = new("CanvasGroup", {
			Name = "Main",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = P.Bg,
			BorderSizePixel = 0,
			GroupTransparency = 1,
			ZIndex = 2,
		}, root)
		corner(main, 14)
		w.main = main
		local bgFill = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, main)
		new("UIGradient", {
			Color = ColorSequence.new(Color3.fromRGB(21, 21, 29), Color3.fromRGB(4, 4, 6)),
			Rotation = 55,
		}, bgFill)

		local pattern = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true }, main)
		for i = 0, 16 do
			new("Frame", {
				Size = UDim2.new(0, 1, 1.8, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(i / 16, 0, 0.5, 0),
				Rotation = 28,
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0.965,
				BorderSizePixel = 0,
			}, pattern)
		end
		local sheen = new("Frame", {
			Size = UDim2.new(1, 0, 0.55, 0),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
		}, pattern)
		new("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.93),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, sheen)
		if Core.logoAsset then
			local mark = Core.logoImage(pattern, UDim2.fromOffset(330, 200), UDim2.new(1, 40, 1, 20), 1)
			if mark then
				mark.AnchorPoint = Vector2.new(1, 1)
				mark.ImageTransparency = 0.93
			end
		end
		stroke(main, P.Line, 1.2, 0.2)

		local header = new("Frame", { Size = UDim2.new(1, 0, 0, HEADER_H), BackgroundTransparency = 1 }, main)
		w.header = header

		local brand = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0, HEADER_H / 2),
			Size = UDim2.fromOffset(0, 44),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			ZIndex = 3,
		}, header)
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 12),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, brand)
		local logo = Core.logoImage(brand, UDim2.fromOffset(56, 35), nil, 3)
		if logo then
			logo.LayoutOrder = 1
		end
		local col = new("Frame", {
			Size = UDim2.fromOffset(0, 42),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			LayoutOrder = 2,
		}, brand)
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, col)
		text(col, CONFIG.Title, 28, P.White, nil, {
			Size = UDim2.fromOffset(0, 27),
			AutomaticSize = Enum.AutomaticSize.X,
			TextXAlignment = Enum.TextXAlignment.Center,
			LayoutOrder = 1,
			ZIndex = 3,
		})
		text(col, CONFIG.SubTitle, 13, P.Dim, nil, {
			Size = UDim2.fromOffset(0, 14),
			AutomaticSize = Enum.AutomaticSize.X,
			TextXAlignment = Enum.TextXAlignment.Center,
			LayoutOrder = 2,
			ZIndex = 3,
		})
		fadeLine(main, UDim2.fromOffset(0, HEADER_H), UDim2.new(1, 0, 0, 1))

		local function headerButton(sym, xOff, cb)
			local b = new("TextButton", {
				Size = UDim2.fromOffset(32, 32),
				Position = UDim2.new(1, xOff, 0, 13),
				BackgroundColor3 = P.Card2,
				BackgroundTransparency = 0.3,
				Text = sym,
				TextSize = 17,
				TextColor3 = P.Soft,
				Font = SYMBOL,
				AutoButtonColor = false,
				ClipsDescendants = true,
				ZIndex = 6,
			}, header)
			corner(b, 9)
			local st = stroke(b, P.Line, 1, 0.5)
			b.MouseEnter:Connect(function()
				tw(b, 0.2, { BackgroundTransparency = 0, TextColor3 = P.White })
				tw(st, 0.2, { Transparency = 0.1 })
			end)
			b.MouseLeave:Connect(function()
				tw(b, 0.2, { BackgroundTransparency = 0.3, TextColor3 = P.Soft })
				tw(st, 0.2, { Transparency = 0.5 })
			end)
			b.MouseButton1Click:Connect(function()
				ripple(b)
				cb(b)
			end)
			return b
		end

		function w.setVisible(v)
			if not w.ready then return end
			w.visible = v
			if v then
				root.Visible = true
				tw(rootScale, 0.4, { Scale = effScale() }, Enum.EasingStyle.Back)
				tw(main, 0.3, { GroupTransparency = 0 })
			else
				tw(rootScale, 0.25, { Scale = 0.92 * effScale() }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
				tw(main, 0.22, { GroupTransparency = 1 })
				task.delay(0.26, function()
					if not w.visible and root.Parent then root.Visible = false end
				end)
			end
		end

		function w.setUiScale(v)
			w.uiBase = v
			if w.ready and w.visible then tw(rootScale, 0.2, { Scale = effScale() }) end
		end

		function w.show()
			root.Visible = true
			tw(rootScale, 0.6, { Scale = effScale() }, Enum.EasingStyle.Back)
			tw(main, 0.5, { GroupTransparency = 0 })
			task.delay(0.6, function() w.ready = true end)
		end

		function w.destroy(cb)
			if w.destroyed then return end
			w.destroyed = true
			w.ready = false
			if Core.closeDropdown then Core.closeDropdown() end
			tw(rootScale, 0.3, { Scale = 0.85 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
			tw(main, 0.28, { GroupTransparency = 1 })
			task.delay(0.32, function()
				for _, c in ipairs(w.conns) do pcall(function() c:Disconnect() end) end
				if Core.statusHook == w.statusHook then Core.statusHook = nil end
				pcall(function() root:Destroy() end)
				if cb then cb() end
			end)
		end

		headerButton("×", -46, function()
			if w.closing then return end
			w.closing = true
			local finished = false
			local function finish()
				if finished then return end
				finished = true
				Core.unload()
			end
			pcall(w.destroy, finish)
			task.delay(1, finish)
		end)
		if opts.minimizable then
			local minBtn
			minBtn = headerButton("—", -84, function()
				w.minimized = not w.minimized
				if Core.closeDropdown then Core.closeDropdown() end
				if w.footer then w.footer.Visible = not w.minimized end
				if w.body then w.body.Visible = not w.minimized end
				tw(root, 0.4, { Size = UDim2.fromOffset(W, w.minimized and HEADER_H or H) }, Enum.EasingStyle.Quint)
				minBtn.Text = w.minimized and "▢" or "—"
			end)
		end

		local handle = new("TextButton", {
			Size = UDim2.new(1, -130, 1, 0),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 100,
			AutoButtonColor = false,
			Active = true,
		}, header)

		local targetPos, curPos = Vector2.zero, Vector2.zero
		local dragging = false
		local dragStartMouse, dragStartPos = Vector2.zero, Vector2.zero

		local function clampDelta(predicted)
			local cam = workspace.CurrentCamera
			if not cam then return Vector2.zero end
			local vp = cam.ViewportSize
			local as = root.AbsoluteSize
			local dx, dy = 0, 0
			local minL, maxL = math.min(0, vp.X - as.X), math.max(0, vp.X - as.X)
			if predicted.X < minL then dx = minL - predicted.X elseif predicted.X > maxL then dx = maxL - predicted.X end
			local maxT = math.max(0, vp.Y - as.Y)
			if predicted.Y < 0 then dy = -predicted.Y elseif predicted.Y > maxT then dy = maxT - predicted.Y end
			return Vector2.new(dx, dy)
		end

		local function startDrag()
			if not w.ready then return end
			dragging = true
			dragStartMouse = guiMouse()
			dragStartPos = targetPos
		end

		calibrateOn(handle)
		handle.MouseButton1Down:Connect(startDrag)
		bgFill.Active = true
		bgFill.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 then startDrag() end
		end)
		wbind(UIS.InputEnded, function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
		end)
		wbind(RS.RenderStepped, function(dt)
			if dragging then
				if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
					targetPos = dragStartPos + (guiMouse() - dragStartMouse)
				else
					dragging = false
				end
			end
			if w.ready then
				local predicted = root.AbsolutePosition + (targetPos - curPos)
				local fix = clampDelta(predicted)
				if fix.Magnitude > 0.5 then targetPos = targetPos + fix end
			end
			curPos = curPos:Lerp(targetPos, 1 - math.exp(-dt * 16))
			root.Position = UDim2.new(0.5, curPos.X, 0.5, curPos.Y - H / 2)
		end)

		local body = new("Frame", {
			Position = UDim2.fromOffset(0, HEADER_H + 1),
			Size = UDim2.new(1, 0, 1, -(HEADER_H + 1 + 32)),
			BackgroundTransparency = 1,
		}, main)
		w.body = body

		local overlay = new("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 50,
		}, main)
		w.overlay = overlay

		local footer = new("Frame", {
			Position = UDim2.new(0, 0, 1, -32),
			Size = UDim2.new(1, 0, 0, 32),
			BackgroundColor3 = P.Panel,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 20,
		}, main)
		w.footer = footer
		fadeLine(footer, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 1))
		text(footer, CONFIG.Title .. "   |   v" .. CONFIG.Version, 14, P.Dim, nil, {
			Position = UDim2.fromOffset(20, 5),
			Size = UDim2.fromOffset(220, 22),
		})
		text(footer, "By Worth", 17, P.Dim, nil, {
			Position = UDim2.new(1, -220, 0, 4),
			Size = UDim2.fromOffset(200, 24),
			TextXAlignment = Enum.TextXAlignment.Right,
		})
		local statusLbl = text(footer, "Ready", 15, P.Soft, nil, {
			Position = UDim2.new(0.5, 40, 0, 4),
			Size = UDim2.fromOffset(320, 22),
			AnchorPoint = Vector2.new(0.5, 0),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextTransparency = 1,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		local statusToken = 0
		w.statusHook = function(s)
			statusToken = statusToken + 1
			local my = statusToken
			statusLbl.Text = s
			statusLbl.TextTransparency = 1
			tw(statusLbl, 0.25, { TextTransparency = 0.05 })
			task.delay(2.6, function()
				if my == statusToken and statusLbl.Parent then tw(statusLbl, 0.6, { TextTransparency = 0.7 }) end
			end)
		end
		Core.statusHook = w.statusHook

		wbind(UIS.InputBegan, function(input, gp)
			if gp then return end
			if input.KeyCode == CONFIG.ToggleKey then w.setVisible(not w.visible) end
		end)

		return w
	end
end
