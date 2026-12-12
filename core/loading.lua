return function(Core)
	local RS = game:GetService("RunService")

	local new, corner, stroke, text, tw = Core.new, Core.corner, Core.stroke, Core.text, Core.tw
	local makeGlow = Core.makeGlow
	local P, SYMBOL, rng = Core.P, Core.SYMBOL, Core.rng
	local CONFIG, gui, player = Core.CONFIG, Core.gui, Core.player
	local updaters = Core.updaters

	local EMB_Y = 0.36

	function Core.runLoading(onDone)
		local L = new("CanvasGroup", {
			Name = "Loading",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(4, 4, 6),
			BorderSizePixel = 0,
			ZIndex = 1000,
			Active = true,
		}, gui)
		local Lscale = new("UIScale", { Scale = 1 }, L)

		local stars = {}
		for i = 1, 150 do
			local s = rng:NextNumber(1.2, 3.6)
			local sx, sy = rng:NextNumber(), rng:NextNumber()
			local f = new("Frame", {
				Size = UDim2.fromOffset(s, s),
				Position = UDim2.fromScale(sx, sy),
				BackgroundColor3 = P.White,
				BackgroundTransparency = 0.6,
				BorderSizePixel = 0,
				ZIndex = 1,
			}, L)
			corner(f, 4)
			stars[i] = {
				f = f,
				x = sx,
				y = sy,
				sp = rng:NextNumber(0.004, 0.018) * (s / 2),
				ph = rng:NextNumber(0, 6.28),
				base = rng:NextNumber(0.3, 0.85),
			}
		end

		for i = 1, 9 do
			local h = new("Frame", {
				Size = UDim2.fromOffset(3, 3),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(rng:NextNumber(0.03, 0.97), rng:NextNumber(0.03, 0.97)),
				BackgroundColor3 = P.White,
				BorderSizePixel = 0,
				ZIndex = 1,
			}, L)
			corner(h, 3)
			local gl = makeGlow(h, P.White, 12, 0.7, 1, 4, 8)
			local ph = rng:NextNumber(0, 6.28)
			updaters[#updaters + 1] = function(dt, t)
				if not h.Parent then return "done" end
				gl.ImageTransparency = 0.72 + 0.18 * math.sin(t * 1.3 + ph)
			end
		end

		local haloHolder = new("Frame", {
			Size = UDim2.fromOffset(4, 4),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, EMB_Y),
			BackgroundTransparency = 1,
			ZIndex = 2,
		}, L)
		local halo = makeGlow(haloHolder, P.White, 330, 1, 2, 999, 30)

		local stage = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 3 }, L)

		local rays = {}
		for i = 1, 6 do
			local r = new("Frame", {
				Size = UDim2.fromOffset(3, 820),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, EMB_Y),
				BackgroundColor3 = P.White,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Rotation = (i - 1) * 30,
				ZIndex = 1,
			}, stage)
			new("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.3, 0.75),
					NumberSequenceKeypoint.new(0.5, 0.3),
					NumberSequenceKeypoint.new(0.7, 0.75),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}, r)
			rays[i] = { f = r, base = (i - 1) * 30, w = 1.5 + (i % 3) }
		end

		local emb = new("CanvasGroup", {
			Size = UDim2.fromOffset(220, 220),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, EMB_Y),
			BackgroundTransparency = 1,
			GroupTransparency = 1,
			ZIndex = 2,
		}, stage)
		local embScale = new("UIScale", { Scale = 0.6 }, emb)

		local function makeRing(size, thick, trans, seq)
			local r = new("Frame", {
				Size = UDim2.fromOffset(size, size),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundTransparency = 1,
				ZIndex = 2,
			}, emb)
			new("UICorner", { CornerRadius = UDim.new(1, 0) }, r)
			local st = stroke(r, P.White, thick, trans)
			local g = seq and new("UIGradient", { Transparency = seq }, st) or nil
			return r, g
		end
		local arcA = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.02, 0),
			NumberSequenceKeypoint.new(0.45, 0.85),
			NumberSequenceKeypoint.new(0.46, 1),
			NumberSequenceKeypoint.new(1, 1),
		})
		local arcB = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.02, 0.1),
			NumberSequenceKeypoint.new(0.3, 0.8),
			NumberSequenceKeypoint.new(0.31, 1),
			NumberSequenceKeypoint.new(0.62, 1),
			NumberSequenceKeypoint.new(0.64, 0.2),
			NumberSequenceKeypoint.new(0.8, 0.9),
			NumberSequenceKeypoint.new(0.81, 1),
			NumberSequenceKeypoint.new(1, 1),
		})
		makeRing(204, 1, 0.86, nil)
		local _, gradA = makeRing(170, 2.5, 0, arcA)
		local _, gradB = makeRing(134, 1.6, 0.1, arcB)

		local coreHolder = new("Frame", {
			Size = UDim2.fromOffset(40, 40),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1,
			ZIndex = 3,
		}, emb)
		local coreGlow = makeGlow(coreHolder, P.White, 50, 0.82, 3, 999, 18)
		local symbol = text(emb, "☯", 84, P.White, SYMBOL, {
			Size = UDim2.fromOffset(110, 110),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextStrokeColor3 = P.White,
			TextStrokeTransparency = 0.7,
			ZIndex = 6,
		})

		local logoImg = Core.logoImage(emb, UDim2.fromOffset(120, 120), UDim2.new(0.5, -60, 0.5, -60), 7)
		if logoImg then
			symbol.Visible = false
		end

		local orbit = {}
		local orbitDefs = { { 5, 1.15, 0 }, { 4, -0.85, 2.1 }, { 3.2, 1.7, 4.2 }, { 3, -1.4, 1.0 } }
		for i, d in ipairs(orbitDefs) do
			local f = new("Frame", {
				Size = UDim2.fromOffset(d[1], d[1]),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = P.White,
				BorderSizePixel = 0,
				ZIndex = 5,
			}, emb)
			corner(f, 6)
			makeGlow(f, P.White, 8, 0.55, 5, 6, 6)
			orbit[i] = { f = f, size = d[1], speed = d[2], phase = d[3], r = (i == 4) and 82 or 100 }
		end

		local titleGlowHolder = new("Frame", {
			Size = UDim2.fromOffset(240, 34),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.555),
			BackgroundTransparency = 1,
			ZIndex = 4,
		}, stage)
		local titleGlow = makeGlow(titleGlowHolder, P.White, 46, 1, 4, 20, 14)

		local titleRow = new("Frame", {
			Size = UDim2.new(1, 0, 0, 64),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.555),
			BackgroundTransparency = 1,
			ZIndex = 5,
		}, stage)
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, titleRow)
		local letters = {}
		do
			local idx = 0
			for _, cp in utf8.codes(CONFIG.Title) do
				idx = idx + 1
				local w = new("Frame", {
					Size = UDim2.fromOffset(0, 64),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundTransparency = 1,
					LayoutOrder = idx,
				}, titleRow)
				letters[idx] = text(w, utf8.char(cp), 54, P.White, nil, {
					Size = UDim2.fromOffset(0, 64),
					AutomaticSize = Enum.AutomaticSize.X,
					Position = UDim2.fromOffset(0, 18),
					TextTransparency = 1,
					TextStrokeColor3 = P.White,
					TextStrokeTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Center,
				})
			end
		end

		local loadingTxt = text(stage, "is loading", 22, P.Soft, nil, {
			Size = UDim2.fromOffset(300, 28),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.615),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextTransparency = 1,
			ZIndex = 5,
		})
		local loadGrad = new("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(110, 110, 118)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(110, 110, 118)),
			}),
		}, loadingTxt)

		local welcome = text(stage, "Welcome! " .. player.Name, 28, P.White, nil, {
			Size = UDim2.fromOffset(500, 34),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.665, 14),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextTransparency = 1,
			ZIndex = 5,
		})

		local BAR_W = 380
		local barGlowHolder = new("Frame", {
			Size = UDim2.fromOffset(BAR_W, 6),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.745),
			BackgroundTransparency = 1,
			ZIndex = 4,
		}, stage)
		local barGlow = makeGlow(barGlowHolder, P.White, 16, 1, 4, 4, 10)
		local barHolder = new("CanvasGroup", {
			Size = UDim2.fromOffset(BAR_W, 6),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.745),
			BackgroundColor3 = Color3.fromRGB(24, 24, 30),
			BorderSizePixel = 0,
			GroupTransparency = 1,
			ZIndex = 5,
		}, stage)
		corner(barHolder, 3)
		stroke(barHolder, P.Line, 1, 0.5)
		local fill = new("Frame", {
			Size = UDim2.fromScale(0, 1),
			BackgroundColor3 = P.White,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 6,
		}, barHolder)
		corner(fill, 3)
		new("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(120, 120, 130), P.White) }, fill)
		local shimmer = new("Frame", {
			Size = UDim2.fromOffset(70, 6),
			BackgroundColor3 = P.White,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 7,
		}, fill)
		new("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0.45),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, shimmer)

		local headWrap = new("Frame", {
			Size = UDim2.fromOffset(BAR_W, 6),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.745),
			BackgroundTransparency = 1,
			ZIndex = 8,
		}, stage)
		local head = new("Frame", {
			Size = UDim2.fromOffset(8, 8),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(0, 3),
			BackgroundColor3 = P.White,
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			ZIndex = 9,
		}, headWrap)
		corner(head, 4)
		local headGlow = makeGlow(head, P.White, 14, 0.5, 9, 6, 10)

		local stageLbl = text(stage, CONFIG.Loading.Stages[1], 17, P.Dim, nil, {
			Size = UDim2.fromOffset(260, 20),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0.5, -BAR_W / 2, 0.78, 0),
			TextTransparency = 1,
			ZIndex = 5,
		})
		local percentLbl = text(stage, "0%", 17, P.Soft, nil, {
			Size = UDim2.fromOffset(80, 20),
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(0.5, BAR_W / 2, 0.78, 0),
			TextXAlignment = Enum.TextXAlignment.Right,
			TextTransparency = 1,
			ZIndex = 5,
		})

		local TR = 42
		local trailA, trailB = {}, {}
		for i = 1, TR do
			local b = new("Frame", {
				Size = UDim2.fromOffset(8, 8),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = P.White,
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				ZIndex = 6,
			}, L)
			new("UICorner", { CornerRadius = UDim.new(1, 0) }, b)
			trailB[i] = b
			local a = new("Frame", {
				Size = UDim2.fromOffset(8, 4),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = P.White,
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				ZIndex = 7,
			}, L)
			new("UICorner", { CornerRadius = UDim.new(1, 0) }, a)
			trailA[i] = a
		end
		local meteor = new("Frame", {
			Size = UDim2.fromOffset(12, 12),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = P.White,
			BorderSizePixel = 0,
			ZIndex = 9,
			Visible = false,
		}, L)
		corner(meteor, 12)
		makeGlow(meteor, P.White, 36, 0.35, 9, 12, 12)

		local shooters = {}
		for i = 1, 8 do
			local f = new("Frame", {
				Size = UDim2.fromOffset(160, 2),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = P.White,
				BorderSizePixel = 0,
				ZIndex = 2,
				Visible = false,
			}, L)
			corner(f, 2)
			new("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(1, 0),
				}),
			}, f)
			shooters[i] = { f = f, active = false, t = 0, wait = rng:NextNumber(0.1, 2.2) }
		end

		local flash = new("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = P.White,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 20,
		}, L)

		local D = CONFIG.Loading.Duration
		local stages = CONFIG.Loading.Stages
		local phase, phaseT, elapsed = "load", 0, 0
		local finished, doneCalled = false, false
		local lastStage = 0
		local shake = 0
		local spinBoost = 0
		local angA, angB = 0, 0
		local bursts = {}
		local conn

		local function callDone()
			if doneCalled then return end
			doneCalled = true
			onDone()
		end
		local function finish()
			if finished then return end
			finished = true
			if conn then conn:Disconnect() end
			pcall(function() L:Destroy() end)
			callDone()
		end
		task.delay(D + 6, finish)

		tw(emb, 0.9, { GroupTransparency = 0 })
		tw(embScale, 1.1, { Scale = 1 }, Enum.EasingStyle.Back)
		tw(halo, 1.4, { ImageTransparency = 0.92 })
		tw(titleGlow, 1.6, { ImageTransparency = 0.9 })
		for i, r in ipairs(rays) do
			task.delay(0.2 + i * 0.08, function()
				if finished then return end
				tw(r.f, 1.4, { BackgroundTransparency = 0.82 })
			end)
		end
		for i, lb in ipairs(letters) do
			task.delay(0.45 + (i - 1) * 0.07, function()
				if finished then return end
				tw(lb, 0.6, {
					TextTransparency = 0,
					Position = UDim2.fromOffset(0, 0),
					TextStrokeTransparency = 0.75,
				}, Enum.EasingStyle.Back)
			end)
		end
		task.delay(1.0, function() if not finished then tw(loadingTxt, 0.6, { TextTransparency = 0 }) end end)
		task.delay(1.25, function()
			if finished then return end
			tw(welcome, 0.7, { TextTransparency = 0, Position = UDim2.fromScale(0.5, 0.665) }, Enum.EasingStyle.Quint)
		end)
		task.delay(0.8, function()
			if finished then return end
			tw(barHolder, 0.6, { GroupTransparency = 0 })
			tw(barGlow, 0.8, { ImageTransparency = 0.93 })
			tw(stageLbl, 0.6, { TextTransparency = 0.15 })
			tw(percentLbl, 0.6, { TextTransparency = 0.1 })
		end)

		local vp0 = L.AbsoluteSize
		if vp0.X < 10 then
			local cam = workspace.CurrentCamera
			vp0 = cam and cam.ViewportSize or Vector2.new(1280, 720)
		end
		local T = Vector2.new(vp0.X * 0.5, vp0.Y * EMB_Y)
		local starts = {
			Vector2.new(-90, vp0.Y * 0.12),
			Vector2.new(vp0.X + 90, vp0.Y * 0.18),
			Vector2.new(-90, vp0.Y * 0.78),
			Vector2.new(vp0.X + 90, vp0.Y * 0.72),
		}
		local S = starts[rng:NextInteger(1, #starts)]
		local dirv = T - S
		local perp = Vector2.new(-dirv.Y, dirv.X).Unit
		local Cc = (S + T) * 0.5 + perp * (vp0.Y * 0.22) * (rng:NextNumber() < 0.5 and -1 or 1)
		local function bez(u)
			local a = 1 - u
			return S * (a * a) + Cc * (2 * a * u) + T * (u * u)
		end

		local function ease(x)
			if x < 0.5 then return 4 * x * x * x end
			return 1 - ((-2 * x + 2) ^ 3) / 2
		end

		local function shockwave(delay, thick)
			task.delay(delay, function()
				if finished then return end
				local ring = new("Frame", {
					Size = UDim2.fromOffset(60, 60),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromOffset(T.X, T.Y),
					BackgroundTransparency = 1,
					ZIndex = 12,
				}, L)
				new("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
				local st = stroke(ring, P.White, thick or 4, 0.1)
				tw(ring, 0.95, { Size = UDim2.fromOffset(vp0.X * 0.95, vp0.X * 0.95) }, Enum.EasingStyle.Quad)
				tw(st, 0.95, { Transparency = 1, Thickness = 0.5 }, Enum.EasingStyle.Quad)
				task.delay(1.05, function() pcall(function() ring:Destroy() end) end)
			end)
		end

		local function impact()
			meteor.Visible = false
			for i = 1, TR do
				trailA[i].BackgroundTransparency = 1
				trailB[i].BackgroundTransparency = 1
			end
			flash.BackgroundTransparency = 0.5
			tw(flash, 0.75, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
			shockwave(0, 5)
			shockwave(0.14, 3)
			shockwave(0.28, 2)
			for i = 1, 16 do
				local ray = new("Frame", {
					Size = UDim2.fromOffset(5, 30),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromOffset(T.X, T.Y),
					BackgroundColor3 = P.White,
					BorderSizePixel = 0,
					Rotation = i * (360 / 16) + rng:NextNumber(-7, 7),
					ZIndex = 11,
				}, L)
				new("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.5, 0),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}, ray)
				tw(ray, rng:NextNumber(0.55, 0.95), {
					Size = UDim2.fromOffset(2, rng:NextNumber(500, 950)),
					BackgroundTransparency = 1,
				}, Enum.EasingStyle.Quad)
				task.delay(1.05, function() pcall(function() ray:Destroy() end) end)
			end
			for i = 1, 44 do
				local ang = rng:NextNumber(0, math.pi * 2)
				local spd = rng:NextNumber(200, 820)
				local s = rng:NextNumber(2.5, 6)
				local f = new("Frame", {
					Size = UDim2.fromOffset(s, s),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromOffset(T.X, T.Y),
					BackgroundColor3 = P.White,
					BorderSizePixel = 0,
					ZIndex = 11,
				}, L)
				corner(f, 6)
				local life = rng:NextNumber(0.55, 1.15)
				bursts[#bursts + 1] = {
					f = f,
					pos = T,
					vel = Vector2.new(math.cos(ang), math.sin(ang)) * spd,
					life = life,
					max = life,
				}
			end
			tw(embScale, 0.12, { Scale = 1.28 }, Enum.EasingStyle.Quad)
			task.delay(0.12, function()
				if not finished then tw(embScale, 0.75, { Scale = 1 }, Enum.EasingStyle.Back) end
			end)
			for _, lb in ipairs(letters) do
				lb.TextStrokeTransparency = 0.1
				tw(lb, 0.8, { TextStrokeTransparency = 0.75 })
			end
			for _, r in ipairs(rays) do
				r.f.BackgroundTransparency = 0.5
				tw(r.f, 1.2, { BackgroundTransparency = 0.82 })
			end
			tw(halo, 0.15, { ImageTransparency = 0.74 })
			task.delay(0.15, function() if not finished then tw(halo, 1, { ImageTransparency = 0.92 }) end end)
			spinBoost = 1
			shake = 1
		end

		conn = RS.RenderStepped:Connect(function(dt)
			elapsed = elapsed + dt

			for _, s in ipairs(stars) do
				s.y = s.y - s.sp * dt
				if s.y < -0.02 then
					s.y = 1.02
					s.x = rng:NextNumber()
				end
				s.f.Position = UDim2.fromScale(s.x, s.y)
				s.f.BackgroundTransparency = 1 - s.base * (0.6 + 0.4 * math.sin(elapsed * 1.5 + s.ph))
			end

			for _, sh in ipairs(shooters) do
				if not sh.active then
					sh.wait = sh.wait - dt
					if sh.wait <= 0 then
						sh.active, sh.t = true, 0
						local ang = rng:NextNumber(math.rad(14), math.rad(52))
						local dx = rng:NextNumber() < 0.5 and 1 or -1
						sh.dir = Vector2.new(math.cos(ang) * dx, math.sin(ang))
						sh.pos = Vector2.new(
							dx == 1 and rng:NextNumber(-120, vp0.X * 0.6) or rng:NextNumber(vp0.X * 0.4, vp0.X + 120),
							rng:NextNumber(-60, vp0.Y * 0.55)
						)
						sh.len = rng:NextNumber(90, 240)
						sh.speed = rng:NextNumber(650, 1300)
						sh.life = rng:NextNumber(0.55, 1.2)
						sh.f.Size = UDim2.fromOffset(sh.len, rng:NextNumber(1.4, 2.8))
						sh.f.Rotation = math.deg(math.atan2(sh.dir.Y, sh.dir.X))
						sh.f.Visible = true
					end
				else
					sh.t = sh.t + dt
					sh.pos = sh.pos + sh.dir * sh.speed * dt
					local c = sh.pos - sh.dir * (sh.len / 2)
					sh.f.Position = UDim2.fromOffset(c.X, c.Y)
					local a = sh.t / sh.life
					sh.f.BackgroundTransparency = math.clamp(0.05 + a * a * 0.95, 0, 1)
					if sh.t >= sh.life then
						sh.active = false
						sh.wait = rng:NextNumber(0.25, 1.8)
						sh.f.Visible = false
					end
				end
			end

			for _, r in ipairs(rays) do
				r.f.Rotation = r.base + elapsed * 7
				r.f.Size = UDim2.fromOffset(r.w + 1.2 * math.sin(elapsed * 1.7 + r.base), 820)
			end

			spinBoost = math.max(0, spinBoost - dt * 1.2)
			angA = (angA + dt * (140 + spinBoost * 700)) % 360
			angB = (angB - dt * (95 + spinBoost * 500)) % 360
			gradA.Rotation = angA
			gradB.Rotation = angB
			symbol.Rotation = (elapsed * 22) % 360
			symbol.TextStrokeTransparency = 0.65 + 0.15 * math.sin(elapsed * 2.4)
			coreGlow.ImageTransparency = 0.8 + 0.05 * math.sin(elapsed * 2.4)
			for _, o in ipairs(orbit) do
				local a = elapsed * o.speed + o.phase
				o.f.Position = UDim2.new(0.5, math.cos(a) * o.r, 0.5, math.sin(a) * o.r)
			end
			loadGrad.Offset = Vector2.new(((elapsed * 0.55) % 2) - 1, 0)
			titleGlow.ImageTransparency = 0.9 + 0.03 * math.sin(elapsed * 1.8)

			if shake > 0 then
				shake = math.max(0, shake - dt * 2.4)
				stage.Position = UDim2.fromOffset(
					rng:NextNumber(-1, 1) * 9 * shake,
					rng:NextNumber(-1, 1) * 9 * shake
				)
			else
				stage.Position = UDim2.fromOffset(0, 0)
			end

			for i = #bursts, 1, -1 do
				local b = bursts[i]
				b.life = b.life - dt
				if b.life <= 0 then
					b.f:Destroy()
					table.remove(bursts, i)
				else
					b.vel = b.vel * (1 - 2.4 * dt)
					b.pos = b.pos + b.vel * dt
					b.f.Position = UDim2.fromOffset(b.pos.X, b.pos.Y)
					b.f.BackgroundTransparency = 1 - (b.life / b.max)
				end
			end

			if phase == "load" then
				local x = math.clamp(elapsed / D, 0, 1)
				local p = ease(x)

				fill.Size = UDim2.fromScale(p, 1)
				local fx = p * BAR_W
				head.Position = UDim2.fromOffset(fx, 3)
				head.BackgroundTransparency = (p > 0.005 and p < 0.999) and 0.1 or 1
				headGlow.ImageTransparency = (p > 0.005 and p < 0.999) and 0.5 or 1
				shimmer.Position = UDim2.fromOffset(((elapsed * 1.1) % 1.6) * (fx + 70) - 70, 0)
				percentLbl.Text = math.floor(p * 100) .. "%"

				local idx = math.min(#stages, math.floor(p * #stages) + 1)
				if idx ~= lastStage then
					lastStage = idx
					stageLbl.Text = stages[idx]
					stageLbl.TextTransparency = 0.8
					tw(stageLbl, 0.45, { TextTransparency = 0.15 })
				end

				local u = x ^ 1.45
				if u > 0.01 then
					meteor.Visible = true
					local pos = bez(u)
					local hs = 12 + 16 * u
					meteor.Size = UDim2.fromOffset(hs, hs)
					meteor.Position = UDim2.fromOffset(pos.X, pos.Y)
					local sizeF = 0.55 + 0.45 * u
					for i = 1, TR do
						local p1 = bez(math.max(0, u - (i - 1) * 0.0085))
						local p2 = bez(math.max(0, u - i * 0.0085))
						local d = p1 - p2
						local len = d.Magnitude
						local a, b = trailA[i], trailB[i]
						if len > 0.05 then
							local mid = (p1 + p2) * 0.5
							local rot = math.deg(math.atan2(d.Y, d.X))
							local k = i / TR
							local th = 1 + 11 * sizeF * (1 - k) ^ 0.8
							local mp = UDim2.fromOffset(mid.X, mid.Y)
							a.Position, a.Rotation = mp, rot
							a.Size = UDim2.fromOffset(len + 1, th)
							a.BackgroundTransparency = 0.04 + 0.96 * k ^ 0.7
							b.Position, b.Rotation = mp, rot
							b.Size = UDim2.fromOffset(len + 1, th * 3.4)
							b.BackgroundTransparency = 0.88 + 0.12 * k
						else
							a.BackgroundTransparency = 1
							b.BackgroundTransparency = 1
						end
					end
				end

				if x >= 1 then
					phase, phaseT = "impact", 0
					impact()
				end
			elseif phase == "impact" then
				phaseT = phaseT + dt
				if phaseT >= 0.85 then
					phase, phaseT = "out", 0
					tw(L, 0.65, { GroupTransparency = 1 }, Enum.EasingStyle.Quad)
					tw(Lscale, 0.65, { Scale = 1.07 }, Enum.EasingStyle.Quad)
					callDone()
				end
			else
				phaseT = phaseT + dt
				if phaseT >= 0.7 then finish() end
			end
		end)
		Core.conns[#Core.conns + 1] = conn
	end
end
