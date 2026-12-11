return function(Core)
	local UIS = game:GetService("UserInputService")
	local RS = game:GetService("RunService")

	local new, corner, stroke, text, tw = Core.new, Core.corner, Core.stroke, Core.text, Core.tw
	local ripple, makeGlow, fadeLine, spinGradient = Core.ripple, Core.makeGlow, Core.fadeLine, Core.spinGradient
	local P, SYMBOL, rng = Core.P, Core.SYMBOL, Core.rng
	local CONFIG, gui = Core.CONFIG, Core.gui
	local guiMouse, calibrateOn = Core.guiMouse, Core.calibrateOn

	local function pointIn(gobj, m)
		local p, s = gobj.AbsolutePosition, gobj.AbsoluteSize
		return m.X >= p.X and m.X <= p.X + s.X and m.Y >= p.Y and m.Y <= p.Y + s.Y
	end

	function Core.createWindow(opts)
		local W, H = opts.width, opts.height
		local HEADER_H = 66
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

		local function wupdate(fn)
			Core.updaters[#Core.updaters + 1] = function(dt, t)
				if not w.root.Parent then return "done" end
				fn(dt, t)
			end
		end

		local root = new("Frame", {
			Name = "Root",
			Size = UDim2.fromOffset(W, H),
			Position = UDim2.new(0.5, 0, 0.5, -H / 2),
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
		}, gui)
		local rootScale = new("UIScale", { Scale = 0.85 }, root)
		local fade = new("NumberValue", { Value = 0 }, root)
		w.root, w.rootScale, w.fade = root, rootScale, fade
		local glowBoost = 0

		local dropShadow = makeGlow(root, P.Black, 56, 0.35, 0, 20, 18, 14)
		local outerGlow = makeGlow(root, P.White, 38, 1, 0, 18, 20)
		local innerGlow = makeGlow(root, Color3.fromRGB(150, 150, 160), 14, 1, 0, 16, 10)

		local main = new("CanvasGroup", {
			Name = "Main",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = P.Bg,
			BorderSizePixel = 0,
			GroupTransparency = 1,
			ZIndex = 2,
		}, root)
		corner(main, 16)
		w.main = main
		local bgFill = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = P.Bg, BorderSizePixel = 0 }, main)
		new("UIGradient", {
			Color = ColorSequence.new(Color3.fromRGB(26, 26, 30), Color3.fromRGB(7, 7, 9)),
			Rotation = 90,
		}, bgFill)
		local mainStroke = stroke(main, P.White, 1.6, 0.15)
		spinGradient(mainStroke, 45)

		local fx = new("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
		}, main)

		local particles = {}
		for i = 1, 60 do
			local s = rng:NextInteger(2, 6)
			local f = new("Frame", {
				Size = UDim2.fromOffset(s, s),
				BackgroundColor3 = P.White,
				BackgroundTransparency = 0.6,
				BorderSizePixel = 0,
			}, fx)
			corner(f, 4)
			particles[i] = {
				f = f,
				x = rng:NextNumber(),
				y = rng:NextNumber(),
				sp = rng:NextNumber(0.012, 0.045),
				ph = rng:NextNumber(0, 6.28),
				amp = rng:NextNumber(0.004, 0.02),
			}
		end
		wupdate(function(dt, t)
			for _, p in ipairs(particles) do
				p.y = p.y - p.sp * dt
				if p.y < -0.03 then
					p.y = 1.03
					p.x = rng:NextNumber()
				end
				p.f.Position = UDim2.fromScale(p.x + math.sin(t * 0.6 + p.ph) * p.amp, p.y)
				p.f.BackgroundTransparency = 0.55 + 0.35 * math.sin(t * 1.4 + p.ph)
			end
		end)

		local orbs = {}
		for i = 1, 4 do
			local holder = new("Frame", {
				Size = UDim2.fromOffset(10, 10),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
			}, fx)
			makeGlow(holder, Color3.fromRGB(190, 190, 205), 150, 0.94, 1, 999, 22)
			orbs[i] = {
				f = holder,
				ph = i * 1.7,
				sx = rng:NextNumber(0.07, 0.16),
				sy = rng:NextNumber(0.06, 0.13),
				cx = rng:NextNumber(0.15, 0.85),
				cy = rng:NextNumber(0.2, 0.8),
			}
		end
		wupdate(function(dt, t)
			for _, o in ipairs(orbs) do
				o.f.Position = UDim2.fromScale(
					o.cx + math.sin(t * o.sx + o.ph) * 0.3,
					o.cy + math.cos(t * o.sy + o.ph * 1.3) * 0.25
				)
			end
		end)

		local sweep = new("Frame", {
			Size = UDim2.new(0.22, 0, 1.5, 0),
			Rotation = 14,
			BackgroundColor3 = P.White,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
		}, fx)
		new("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0.92),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, sweep)
		wupdate(function(dt, t)
			sweep.Position = UDim2.new(-0.3 + 1.7 * ((t / 9) % 1), 0, -0.25, 0)
		end)

		local header = new("Frame", { Size = UDim2.new(1, 0, 0, HEADER_H), BackgroundTransparency = 1 }, main)
		w.header = header

		local titleGlowHolder = new("Frame", {
			Position = UDim2.fromOffset(26, 8),
			Size = UDim2.fromOffset(150, 30),
			BackgroundTransparency = 1,
			ZIndex = 1,
		}, header)
		local hTitleGlow = makeGlow(titleGlowHolder, P.White, 30, 0.93, 1, 18, 14)

		local title = text(header, CONFIG.Title, 38, P.White, nil, {
			Position = UDim2.fromOffset(26, 4),
			Size = UDim2.fromOffset(260, 42),
			ZIndex = 3,
			TextStrokeColor3 = P.White,
			TextStrokeTransparency = 0.82,
		})
		local titleGrad = new("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(110, 110, 118)),
				ColorSequenceKeypoint.new(0.4, Color3.fromRGB(190, 190, 198)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(0.6, Color3.fromRGB(190, 190, 198)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(110, 110, 118)),
			}),
		}, title)

		text(header, CONFIG.SubTitle, 15, P.Dim, nil, {
			Position = UDim2.fromOffset(28, 46),
			Size = UDim2.fromOffset(300, 16),
			ZIndex = 3,
		})

		new("Frame", {
			Position = UDim2.fromOffset(340, 14),
			Size = UDim2.fromOffset(1, 38),
			BackgroundColor3 = P.Line,
			BorderSizePixel = 0,
		}, header)

		local taglines = {}
		for i, word in ipairs(CONFIG.Tagline) do
			taglines[i] = text(header, word, 14, P.Soft, nil, {
				Position = UDim2.fromOffset(356, 6 + (i - 1) * 18),
				Size = UDim2.fromOffset(160, 18),
				ZIndex = 3,
			})
		end

		local headLine, headLineGrad = fadeLine(main, UDim2.fromOffset(0, HEADER_H), UDim2.new(1, 0, 0, 1))

		wupdate(function(dt, t)
			titleGrad.Offset = Vector2.new(((t * 0.28) % 2) - 1, 0)
			hTitleGlow.ImageTransparency = 0.93 + 0.03 * math.sin(t * 1.8)
			title.TextStrokeTransparency = 0.8 + 0.1 * math.sin(t * 1.8)
			for i, l in ipairs(taglines) do
				l.TextTransparency = 0.15 + 0.4 * (0.5 + 0.5 * math.sin(t * 2.2 - i * 0.9))
			end
			headLine.BackgroundTransparency = 0.5 + 0.2 * math.sin(t * 1.2)
			headLineGrad.Offset = Vector2.new(math.sin(t * 0.7) * 0.4, 0)
			if (t % 5) < 0.16 then
				title.Position = UDim2.fromOffset(26 + rng:NextInteger(-3, 3), 4 + rng:NextInteger(-1, 1))
				title.TextTransparency = rng:NextNumber(0, 0.5)
			else
				title.Position = UDim2.fromOffset(26, 4)
				title.TextTransparency = 0
			end
		end)

		local function headerButton(sym, xOff, cb)
			local holder = new("Frame", {
				Size = UDim2.fromOffset(34, 34),
				Position = UDim2.new(1, xOff, 0, 16),
				BackgroundTransparency = 1,
				ZIndex = 6,
			}, header)
			local bg = makeGlow(holder, P.White, 10, 1, 5, 10, 7)
			local b = new("TextButton", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = P.Card2,
				BackgroundTransparency = 0.4,
				Text = sym,
				TextSize = 18,
				TextColor3 = P.Soft,
				Font = SYMBOL,
				AutoButtonColor = false,
				ClipsDescendants = true,
				ZIndex = 6,
			}, holder)
			corner(b, 10)
			local st = stroke(b, P.Line, 1, 0.5)
			b.MouseEnter:Connect(function()
				tw(b, 0.25, { BackgroundTransparency = 0.05, TextColor3 = P.White })
				tw(st, 0.25, { Transparency = 0.05, Color = P.White })
				tw(bg, 0.3, { ImageTransparency = 0.86 })
			end)
			b.MouseLeave:Connect(function()
				tw(b, 0.25, { BackgroundTransparency = 0.4, TextColor3 = P.Soft })
				tw(st, 0.25, { Transparency = 0.5, Color = P.Line })
				tw(bg, 0.3, { ImageTransparency = 1 })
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
				tw(rootScale, 0.55, { Scale = effScale() }, Enum.EasingStyle.Back)
				tw(main, 0.35, { GroupTransparency = 0 })
				tw(fade, 0.5, { Value = 1 })
			else
				tw(rootScale, 0.3, { Scale = 0.9 * effScale() }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
				tw(main, 0.28, { GroupTransparency = 1 })
				tw(fade, 0.3, { Value = 0 })
				task.delay(0.32, function()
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
			tw(rootScale, 0.9, { Scale = effScale() }, Enum.EasingStyle.Back)
			tw(main, 0.7, { GroupTransparency = 0 })
			tw(fade, 1, { Value = 1 })
			task.delay(0.7, function() w.ready = true end)
		end

		function w.destroy(cb)
			if w.destroyed then return end
			w.destroyed = true
			w.ready = false
			if Core.closeDropdown then Core.closeDropdown() end
			tw(rootScale, 0.4, { Scale = 0.6 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
			tw(main, 0.35, { GroupTransparency = 1 })
			tw(fade, 0.35, { Value = 0 })
			task.delay(0.42, function()
				for _, c in ipairs(w.conns) do pcall(function() c:Disconnect() end) end
				if Core.statusHook == w.statusHook then Core.statusHook = nil end
				pcall(function() root:Destroy() end)
				if cb then cb() end
			end)
		end

		headerButton("✕", -50, function()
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
			minBtn = headerButton("—", -92, function()
				w.minimized = not w.minimized
				if Core.closeDropdown then Core.closeDropdown() end
				if w.footer then w.footer.Visible = not w.minimized end
				if w.body then w.body.Visible = not w.minimized end
				tw(root, 0.5, { Size = UDim2.fromOffset(W, w.minimized and HEADER_H or H) }, Enum.EasingStyle.Quint)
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
		wbind(UIS.InputBegan, function(i)
			if i.UserInputType ~= Enum.UserInputType.MouseButton1 or dragging or not w.visible or not w.ready then return end
			local m = guiMouse()
			local hp, hs = header.AbsolutePosition, header.AbsoluteSize
			if m.X >= hp.X and m.X <= hp.X + hs.X - 130 and m.Y >= hp.Y and m.Y <= hp.Y + hs.Y then
				startDrag()
			end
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
			curPos = curPos:Lerp(targetPos, 1 - math.exp(-dt * 14))
			root.Position = UDim2.new(0.5, curPos.X, 0.5, curPos.Y - H / 2)
		end)

		wupdate(function(dt, t)
			glowBoost = glowBoost + ((dragging and 1 or 0) - glowBoost) * (1 - math.exp(-dt * 8))
			local f = fade.Value
			local pulse = 0.5 + 0.5 * math.sin(t * 1.6)
			outerGlow.ImageTransparency = 1 - (0.13 + 0.04 * pulse + 0.1 * glowBoost) * f
			innerGlow.ImageTransparency = 1 - (0.10 + 0.03 * pulse + 0.06 * glowBoost) * f
			dropShadow.ImageTransparency = 1 - (0.62 + 0.1 * glowBoost) * f
			mainStroke.Thickness = 1.5 + 0.5 * glowBoost
		end)

		local body = new("Frame", {
			Position = UDim2.fromOffset(0, HEADER_H + 1),
			Size = UDim2.new(1, 0, 1, -(HEADER_H + 1 + 34)),
			BackgroundTransparency = 1,
		}, main)
		w.body = body

		local overlay = new("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 50,
		}, main)
		w.overlay = overlay

		do
			local spot = new("Frame", {
				Size = UDim2.fromOffset(2, 2),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				ZIndex = 49,
			}, main)
			local spotGlow = makeGlow(spot, Color3.fromRGB(235, 235, 245), 70, 1, 49, 999, 18)
			local coreGlow = makeGlow(spot, P.White, 16, 1, 49, 999, 10)
			local spotPos, spotTr, coreTr = nil, 1, 1
			wupdate(function(dt)
				local m = guiMouse() + (CONFIG.CursorGlowOffset or Vector2.zero)
				local mp, ms = main.AbsolutePosition, main.AbsoluteSize
				local inside = m.X >= mp.X and m.X <= mp.X + ms.X and m.Y >= mp.Y and m.Y <= mp.Y + ms.Y
				local lp = (m - mp) / math.max(rootScale.Scale, 0.01)
				if not spotPos then spotPos = lp end
				spotPos = spotPos:Lerp(lp, 1 - math.exp(-dt * 24))
				spot.Position = UDim2.fromOffset(spotPos.X, spotPos.Y)
				spotTr = spotTr + ((inside and 0.935 or 1) - spotTr) * (1 - math.exp(-dt * 6))
				coreTr = coreTr + ((inside and 0.955 or 1) - coreTr) * (1 - math.exp(-dt * 6))
				spotGlow.ImageTransparency = spotTr
				coreGlow.ImageTransparency = coreTr
			end)
		end

		local footer = new("Frame", {
			Position = UDim2.new(0, 0, 1, -34),
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundColor3 = P.Panel,
			BackgroundTransparency = 0.05,
			BorderSizePixel = 0,
			ZIndex = 20,
		}, main)
		w.footer = footer
		fadeLine(footer, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 1))
		text(footer, CONFIG.Title .. "   |   " .. CONFIG.SubTitle, 15, P.Dim, nil, {
			Position = UDim2.fromOffset(24, 6),
			Size = UDim2.fromOffset(300, 22),
		})
		local thanks = text(footer, "By Worth", 19, P.Soft, nil, {
			Position = UDim2.new(1, -224, 0, 3),
			Size = UDim2.fromOffset(200, 24),
			TextXAlignment = Enum.TextXAlignment.Right,
		})
		local statusLbl = text(footer, "Ready", 16, P.Soft, nil, {
			Position = UDim2.new(0.5, 40, 0, 4),
			Size = UDim2.fromOffset(300, 22),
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
			statusLbl.Position = UDim2.new(0.5, 40, 0, 10)
			tw(statusLbl, 0.35, { TextTransparency = 0.05, Position = UDim2.new(0.5, 40, 0, 4) }, Enum.EasingStyle.Back)
			task.delay(2.6, function()
				if my == statusToken and statusLbl.Parent then tw(statusLbl, 0.6, { TextTransparency = 0.7 }) end
			end)
		end
		Core.statusHook = w.statusHook
		wupdate(function(dt, t)
			thanks.TextTransparency = 0.1 + 0.3 * (0.5 + 0.5 * math.sin(t * 1.5))
		end)

		do
			local RAD = 16
			local function sides(ww, hh)
				return math.max(ww - 2 * RAD, 0), math.max(hh - 2 * RAD, 0)
			end
			local function perim(s, ww, hh)
				local r = RAD
				local a = math.pi * r / 2
				local top, side = sides(ww, hh)
				local total = 2 * top + 2 * side + 4 * a
				s = s % total
				if s < top then return Vector2.new(r + s, 0), 0 end
				s = s - top
				if s < a then
					local ang = -math.pi / 2 + s / r
					return Vector2.new(ww - r + r * math.cos(ang), r + r * math.sin(ang)), math.deg(ang) + 90
				end
				s = s - a
				if s < side then return Vector2.new(ww, r + s), 90 end
				s = s - side
				if s < a then
					local ang = s / r
					return Vector2.new(ww - r + r * math.cos(ang), hh - r + r * math.sin(ang)), math.deg(ang) + 90
				end
				s = s - a
				if s < top then return Vector2.new(ww - r - s, hh), 180 end
				s = s - top
				if s < a then
					local ang = math.pi / 2 + s / r
					return Vector2.new(r + r * math.cos(ang), hh - r + r * math.sin(ang)), math.deg(ang) + 90
				end
				s = s - a
				if s < side then return Vector2.new(0, hh - r - s), 270 end
				s = s - side
				local ang = math.pi + s / r
				return Vector2.new(r + r * math.cos(ang), r + r * math.sin(ang)), math.deg(ang) + 90
			end

			local runLayer = new("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = 3,
				Active = false,
			}, root)
			local N, GAP = 32, 5
			local runners = {}
			for ri = 1, 2 do
				local r = { s = nil, seg = {}, glow = {}, off = (ri - 1) * 0.5 }
				for i = 1, N do
					local g = new("Frame", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = P.White,
						BorderSizePixel = 0,
						BackgroundTransparency = 1,
						ZIndex = 3,
					}, runLayer)
					new("UICorner", { CornerRadius = UDim.new(1, 0) }, g)
					local f = new("Frame", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = P.White,
						BorderSizePixel = 0,
						BackgroundTransparency = 1,
						ZIndex = 4,
					}, runLayer)
					new("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
					r.glow[i], r.seg[i] = g, f
				end
				r.head = new("Frame", {
					Size = UDim2.fromOffset(5, 5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = P.White,
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					ZIndex = 5,
				}, runLayer)
				new("UICorner", { CornerRadius = UDim.new(1, 0) }, r.head)
				r.headGlow = makeGlow(r.head, P.White, 18, 1, 5, 4, 10)
				runners[ri] = r
			end

			wupdate(function(dt, t)
				local f = fade.Value
				local ww, hh = root.Size.X.Offset, root.Size.Y.Offset
				local top, side = sides(ww, hh)
				local total = 2 * top + 2 * side + 2 * math.pi * RAD
				local speed = 320 + 130 * math.sin(t * 0.6)
				for _, r in ipairs(runners) do
					if not r.s then r.s = r.off * total end
					r.s = (r.s + dt * speed) % total
					for i = 1, N do
						local pos, rot = perim(r.s - (i - 1) * GAP, ww, hh)
						local k = (i - 1) / (N - 1)
						local fs, gs = r.seg[i], r.glow[i]
						fs.Position = UDim2.fromOffset(pos.X, pos.Y)
						fs.Rotation = rot
						fs.Size = UDim2.fromOffset(GAP + 3, 2.6 * (1 - k * 0.7))
						fs.BackgroundTransparency = 1 - (1 - (0.02 + 0.98 * k ^ 0.55)) * f
						gs.Position = fs.Position
						gs.Rotation = rot
						gs.Size = UDim2.fromOffset(GAP + 4, 9 * (1 - k * 0.5))
						gs.BackgroundTransparency = 1 - (1 - (0.9 + 0.1 * k)) * f
					end
					local hp = perim(r.s, ww, hh)
					r.head.Position = UDim2.fromOffset(hp.X, hp.Y)
					r.head.BackgroundTransparency = 1 - 0.95 * f
					r.headGlow.ImageTransparency = 1 - 0.5 * f
				end
			end)
		end

		wbind(UIS.InputBegan, function(i)
			if i.UserInputType ~= Enum.UserInputType.MouseButton1 or not w.visible or not w.ready then return end
			local m = guiMouse()
			if not pointIn(main, m) then return end
			local mp = main.AbsolutePosition
			local sc = math.max(rootScale.Scale, 0.01)
			local ring = new("Frame", {
				Size = UDim2.fromOffset(8, 8),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset((m.X - mp.X) / sc, (m.Y - mp.Y) / sc),
				BackgroundTransparency = 1,
				ZIndex = 48,
			}, main)
			new("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
			local st = stroke(ring, P.White, 1.5, 0.3)
			tw(ring, 0.5, { Size = UDim2.fromOffset(72, 72) }, Enum.EasingStyle.Quad)
			tw(st, 0.5, { Transparency = 1, Thickness = 0.5 }, Enum.EasingStyle.Quad)
			task.delay(0.55, function() pcall(function() ring:Destroy() end) end)
		end)

		wbind(UIS.InputBegan, function(input, gp)
			if gp then return end
			if input.KeyCode == CONFIG.ToggleKey then w.setVisible(not w.visible) end
		end)

		return w
	end
end
