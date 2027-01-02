local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local RS = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local player = Players.LocalPlayer

local env = (getgenv and getgenv()) or _G
if env.WorthUIUnload then pcall(env.WorthUIUnload) end
pcall(function() GuiService.AutoSelectGuiEnabled = false end)

local CONFIG = {
	Title = "WorthHUB",
	Version = "12.0",
	Tagline = { "BETTER", "FASTER", "STRONGER" },
	SubTitle = "https://discord.gg/9wkYxCpPrU",
	DiscordInvite = "https://discord.gg/9wkYxCpPrU",
	ToggleKey = Enum.KeyCode.RightShift,
	CursorGlowOffset = Vector2.new(0, 0),
	Loading = {
		Duration = 3.6,
		Stages = { "Preparing interface", "Building components", "Applying theme", "Almost ready" },
	},
}

local Core = {
	env = env,
	player = player,
	CONFIG = CONFIG,
	info = {},
	onReady = {},
	ToggleActions = {},
	SliderActions = {},
	ButtonActions = {},
	DropdownActions = {},
	InfoLabels = {},
	activity = { text = "Idle", kind = "idle" },
	StatusRows = {},
	hooks = {},
}

local function noop() end
function Core.resetHooks()
	Core.hooks.state = {}
	Core.hooks.save = noop
	Core.hooks.onToggle = noop
	Core.hooks.sea = nil
	Core.activity.text = "Idle"
	Core.activity.kind = "idle"
end

function Core.setActivity(text, kind)
	Core.activity.text = text
	Core.activity.kind = kind or "busy"
end
Core.resetHooks()

function Core.clearActions()
	for _, t in ipairs({ Core.ToggleActions, Core.SliderActions, Core.ButtonActions, Core.DropdownActions, Core.InfoLabels, Core.StatusRows }) do
		for k in pairs(t) do t[k] = nil end
	end
	table.clear(Core.onReady)
end

function Core.shutdownModule()
	local fn = Core.moduleShutdown
	Core.moduleShutdown = nil
	if fn then pcall(fn) end
end

local SETTINGS_FILE = "WorthHUB_settings.json"
local SetState = {
	watermark = true,
	notifications = true,
	toggleAlerts = true,
	uiScale = 1,
	keybind = "RightShift",
	startupMode = "Selector",
	fpsCap = "Unlimited",
	updateAlerts = true,
	wmX = 14,
	wmY = 14,
}
pcall(function()
	if isfile and readfile and isfile(SETTINGS_FILE) then
		local d = HttpService:JSONDecode(readfile(SETTINGS_FILE))
		if type(d) == "table" then
			for k, v in pairs(SetState) do
				if type(d[k]) == type(v) then SetState[k] = d[k] end
			end
		end
	end
end)
local function SaveSettings()
	pcall(function()
		if writefile then writefile(SETTINGS_FILE, HttpService:JSONEncode(SetState)) end
	end)
end
pcall(function() CONFIG.ToggleKey = Enum.KeyCode[SetState.keybind] end)
local function setToggleKey(name)
	local ok, kc = pcall(function() return Enum.KeyCode[name] end)
	if ok and kc then CONFIG.ToggleKey = kc end
end
Core.SetState, Core.SaveSettings, Core.setToggleKey = SetState, SaveSettings, setToggleKey

local EXEC_NAME, EXEC_VER = "Unknown", ""
pcall(function()
	if identifyexecutor then
		local n, v = identifyexecutor()
		EXEC_NAME = tostring(n or "Unknown")
		EXEC_VER = tostring(v or "")
	elseif getexecutorname then
		EXEC_NAME = tostring(getexecutorname())
	end
end)
Core.execName, Core.execVer = EXEC_NAME, EXEC_VER

local SYMBOL = Enum.Font.SourceSansBold
local DEFAULT_FONT = Enum.Font.Garamond
local ACTIVE_FONT = DEFAULT_FONT
local FONT_FILE = "WorthHUB_font.txt"
pcall(function()
	if isfile and readfile and isfile(FONT_FILE) then
		local name = readfile(FONT_FILE):gsub("%s+", "")
		local f = Enum.Font[name]
		if f then ACTIVE_FONT = f end
	end
end)
function Core.getFont() return ACTIVE_FONT end
function Core.setFont(f)
	ACTIVE_FONT = f
	pcall(function() if writefile then writefile(FONT_FILE, f.Name) end end)
end

local P = {
	Bg = Color3.fromRGB(5, 5, 6),
	Panel = Color3.fromRGB(9, 9, 11),
	Card = Color3.fromRGB(14, 14, 17),
	Card2 = Color3.fromRGB(22, 22, 27),
	Sel = Color3.fromRGB(32, 32, 38),
	Line = Color3.fromRGB(50, 50, 58),
	Dim = Color3.fromRGB(128, 128, 137),
	Soft = Color3.fromRGB(188, 188, 197),
	White = Color3.fromRGB(235, 235, 240),
	Off = Color3.fromRGB(26, 26, 31),
	Black = Color3.fromRGB(0, 0, 0),
}

local rng = Random.new()
local conns, updaters = {}, {}

local function bind(signal, fn)
	local c = signal:Connect(fn)
	conns[#conns + 1] = c
	return c
end

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do
		if k == "Font" then
			if v == SYMBOL then
				o.Font = v
				o:SetAttribute("Symbol", true)
			else
				o.Font = ACTIVE_FONT
			end
		elseif k == "FontExact" then
			o.Font = v
		else
			o[k] = v
		end
	end
	if o:IsA("GuiButton") then
		o.Selectable = false
		pcall(function() o.AutoButtonColor = false end)
	end
	o.Parent = parent
	return o
end

local function corner(o, r)
	return new("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o)
end

local function stroke(o, color, th, tr)
	return new("UIStroke", {
		Color = color or P.Line,
		Thickness = th or 1,
		Transparency = tr or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, o)
end

local function text(parent, str, size, color, font, props)
	local p = {
		BackgroundTransparency = 1,
		Text = str,
		TextSize = size or 14,
		TextColor3 = color or P.White,
		Font = font or DEFAULT_FONT,
		TextXAlignment = Enum.TextXAlignment.Left,
	}
	for k, v in pairs(props or {}) do p[k] = v end
	return new("TextLabel", p, parent)
end

local function tw(o, t, props, style, dir)
	local tween = TS:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	tween:Play()
	return tween
end

local mouseDY = nil
local function guiInsetY()
	local ok, ins = pcall(function() return GuiService:GetGuiInset() end)
	return (ok and ins and ins.Y > 0) and ins.Y or 36
end
local function guiMouse()
	local m = UIS:GetMouseLocation()
	return Vector2.new(m.X, m.Y - (mouseDY or guiInsetY()))
end

local function ripple(target)
	task.spawn(function()
		local m = guiMouse()
		local ap = target.AbsolutePosition
		local d = new("Frame", {
			BackgroundColor3 = P.White,
			BackgroundTransparency = 0.75,
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(0, 0),
			Position = UDim2.fromOffset(m.X - ap.X, m.Y - ap.Y),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ZIndex = 30,
		}, target)
		corner(d, 999)
		local big = math.max(target.AbsoluteSize.X, target.AbsoluteSize.Y) * 2.4
		tw(d, 0.6, { Size = UDim2.fromOffset(big, big), BackgroundTransparency = 1 })
		task.wait(0.65)
		d:Destroy()
	end)
end

local function smooth(t) return t * t * (3 - 2 * t) end

local function makeGlow(parent, color, pad, peakTr, z, rad, steps, offY)
	local N = steps or 14
	local g = new("ImageLabel", {
		BackgroundTransparency = 1,
		Image = "",
		ImageColor3 = color,
		ImageTransparency = peakTr,
		Size = UDim2.new(1, pad * 2, 1, pad * 2),
		Position = UDim2.fromOffset(-pad, -pad + (offY or 0)),
		ZIndex = z or 1,
		Active = false,
	}, parent)
	local layers = {}
	for k = 1, N do
		local inset = pad * (k - 1) / N
		local l = new("Frame", {
			Size = UDim2.new(1, -inset * 2, 1, -inset * 2),
			Position = UDim2.fromOffset(inset, inset),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			ZIndex = z or 1,
			Active = false,
		}, g)
		new("UICorner", { CornerRadius = UDim.new(0, (rad or 14) + pad - inset) }, l)
		layers[k] = l
	end

	local lastTr, lastCol
	local function refresh()
		local peak = math.clamp(1 - g.ImageTransparency, 0, 0.98)
		local col = g.ImageColor3
		g.Visible = peak > 0.003
		if not g.Visible then return end
		local prevA = 0
		for k = 1, N do
			local A = peak * smooth(k / N)
			local a = 1 - (1 - A) / math.max(1 - prevA, 0.001)
			prevA = A
			local l = layers[k]
			l.BackgroundColor3 = col
			l.BackgroundTransparency = 1 - math.clamp(a, 0, 1)
		end
	end
	refresh()
	lastTr, lastCol = g.ImageTransparency, g.ImageColor3

	updaters[#updaters + 1] = function()
		if not g.Parent then return "done" end
		local tr, col = g.ImageTransparency, g.ImageColor3
		if tr ~= lastTr or col ~= lastCol then
			lastTr, lastCol = tr, col
			refresh()
		end
	end
	return g
end

local function spinGradient(parent, speed)
	local g = new("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(60, 60, 66)),
			ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(60, 60, 66)),
			ColorSequenceKeypoint.new(0.75, Color3.fromRGB(210, 210, 216)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 60, 66)),
		}),
	}, parent)
	updaters[#updaters + 1] = function(dt)
		if not g.Parent then return "done" end
		g.Rotation = (g.Rotation + dt * (speed or 50)) % 360
	end
	return g
end

local function fadeLine(parent, pos, size)
	local l = new("Frame", {
		Position = pos,
		Size = size,
		BackgroundColor3 = P.White,
		BackgroundTransparency = 0.6,
		BorderSizePixel = 0,
	}, parent)
	local g = new("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.2),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, l)
	return l, g
end

local warned = {}
bind(RS.Heartbeat, function(dt)
	for i = #updaters, 1, -1 do
		local fn = updaters[i]
		local ok, res = pcall(fn, dt, os.clock())
		if not ok then
			if not warned[fn] then
				warned[fn] = true
				warn("[WorthHUB] animation error: " .. tostring(res))
			end
		elseif res == "done" then
			table.remove(updaters, i)
		end
	end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "WorthHUB"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local parented = false
if gethui then parented = pcall(function() gui.Parent = gethui() end) end
if not parented and syn and syn.protect_gui then
	pcall(function() syn.protect_gui(gui) end)
	parented = pcall(function() gui.Parent = game:GetService("CoreGui") end)
end
if not parented then parented = pcall(function() gui.Parent = game:GetService("CoreGui") end) end
if not parented or not gui.Parent then gui.Parent = player:WaitForChild("PlayerGui") end

local espHolder = Instance.new("Folder")
espHolder.Name = "WorthHUB_ESP"
espHolder.Parent = gui.Parent

local calib = { n = 0, score = {}, hover = nil }
local function calibrateOn(obj)
	obj.MouseEnter:Connect(function() calib.hover = obj end)
	obj.MouseLeave:Connect(function() if calib.hover == obj then calib.hover = nil end end)
end
updaters[#updaters + 1] = function()
	local obj = calib.hover
	if not obj or not obj.Parent then return end
	local m = UIS:GetMouseLocation()
	local p, sz = obj.AbsolutePosition, obj.AbsoluteSize
	if m.X < p.X or m.X > p.X + sz.X then return end
	local ins = guiInsetY()
	local cands = { 0, ins, -ins }
	calib.n = calib.n + 1
	for _, c in ipairs(cands) do
		local y = m.Y - c
		if y >= p.Y and y <= p.Y + sz.Y then calib.score[c] = (calib.score[c] or 0) + 1 end
	end
	if calib.n >= 12 then
		local cur = mouseDY or ins
		local bestC, bestS = cur, calib.score[cur] or 0
		for _, c in ipairs(cands) do
			local sc = calib.score[c] or 0
			if sc > bestS then bestC, bestS = c, sc end
		end
		mouseDY = bestC
	end
end

local function setStatus(s)
	if Core.statusHook then Core.statusHook(s) end
end

local function infoSet(key, str, color)
	local l = Core.InfoLabels[key]
	if l and l.Parent then
		l.Text = str
		if color then l.TextColor3 = color end
	end
end

function Core.statusSet(name, ok, detail, frac)
	local list = Core.StatusRows[name]
	if not list then return end
	for _, r in ipairs(list) do
		if r.frame.Parent then r.set(ok, detail, frac) end
	end
end

local toasts = {}
local TOAST_H, TOAST_GAP, TOAST_W = 66, 10, 292
local TOAST_GLYPH = { ok = "◉", warn = "◆", err = "✕", info = "◈" }

local function layoutToasts()
	for i, t in ipairs(toasts) do
		tw(t.holder, 0.4, {
			Position = UDim2.new(1, -24, 1, -(24 + (i - 1) * (TOAST_H + TOAST_GAP))),
		}, Enum.EasingStyle.Back)
	end
end

local function notify(title, msg, duration, kind)
	if not gui.Parent then return end
	if SetState.notifications == false then return end
	duration = duration or 3.2
	kind = kind or "info"

	while #toasts >= 5 do
		local old = table.remove(toasts)
		pcall(function() old.holder:Destroy() end)
	end

	local holder = new("Frame", {
		Size = UDim2.fromOffset(TOAST_W, TOAST_H),
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, TOAST_W + 40, 1, -24),
		BackgroundTransparency = 1,
		ZIndex = 200,
	}, gui)
	makeGlow(holder, P.Black, 18, 0.55, 199, 12, 8, 6)
	makeGlow(holder, P.White, 12, 0.93, 199, 12, 8)
	local toast = new("CanvasGroup", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = P.Card,
		BorderSizePixel = 0,
		ZIndex = 200,
	}, holder)
	corner(toast, 12)
	stroke(toast, P.White, 1.2, (kind == "err" or kind == "warn") and 0.1 or 0.35)

	local ib = new("Frame", {
		Size = UDim2.fromOffset(36, 36),
		Position = UDim2.fromOffset(12, 15),
		BackgroundColor3 = P.Card2,
		BorderSizePixel = 0,
		ZIndex = 201,
	}, toast)
	corner(ib, 10)
	stroke(ib, P.Line, 1, 0.4)
	text(ib, TOAST_GLYPH[kind] or TOAST_GLYPH.info, 20, P.White, SYMBOL, {
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 202,
	})
	text(toast, title, 24, P.White, nil, {
		Position = UDim2.fromOffset(58, 6),
		Size = UDim2.new(1, -70, 0, 28),
		ZIndex = 201,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	text(toast, msg, 16, P.Dim, nil, {
		Position = UDim2.fromOffset(58, 34),
		Size = UDim2.new(1, -70, 0, 24),
		ZIndex = 201,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local bar = new("Frame", {
		Size = UDim2.new(1, 0, 0, 3),
		Position = UDim2.new(0, 0, 1, -3),
		BackgroundColor3 = P.White,
		BorderSizePixel = 0,
		ZIndex = 202,
	}, toast)

	local entry = { holder = holder }
	table.insert(toasts, 1, entry)
	layoutToasts()
	tw(bar, duration, { Size = UDim2.new(0, 0, 0, 3) }, Enum.EasingStyle.Linear)

	task.delay(duration + 0.2, function()
		local idx = table.find(toasts, entry)
		if not idx then return end
		table.remove(toasts, idx)
		tw(holder, 0.45, { Position = UDim2.new(1, TOAST_W + 40, holder.Position.Y.Scale, holder.Position.Y.Offset) },
			Enum.EasingStyle.Back, Enum.EasingDirection.In)
		task.delay(0.5, function() pcall(function() holder:Destroy() end) end)
		layoutToasts()
	end)
end

function Core.loadLogo()
	if Core.logoAsset ~= nil then
		return Core.logoAsset
	end
	Core.logoAsset = false
	if not (writefile and getcustomasset and Core.baseUrl) then
		return false
	end
	pcall(function()
		local path = "WorthHUB_logo.png"
		local ok, data = pcall(function()
			return game:HttpGet(Core.baseUrl .. "assets/logo.png?t=" .. os.time())
		end)
		if ok and type(data) == "string" and #data > 100 and string.sub(data, 2, 4) == "PNG" then
			writefile(path, data)
		end
		if isfile and isfile(path) then
			Core.logoAsset = getcustomasset(path)
		end
	end)
	return Core.logoAsset
end

function Core.logoImage(parent, size, pos, z)
	local asset = Core.logoAsset
	if not asset then
		return nil
	end
	return new("ImageLabel", {
		Size = size,
		Position = pos or UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		Image = asset,
		ImageRectOffset = Vector2.new(100, 270),
		ImageRectSize = Vector2.new(1054, 660),
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = z or 4,
	}, parent)
end

function Core.fetchGameIcon(universeId)
	Core.iconCache = Core.iconCache or {}
	if Core.iconCache[universeId] ~= nil then
		return Core.iconCache[universeId] or nil
	end
	Core.iconCache[universeId] = false
	if not (writefile and getcustomasset) then
		return nil
	end
	local path = "WorthHUB_icon_" .. tostring(universeId) .. ".png"
	pcall(function()
		if not (isfile and isfile(path)) then
			local url = "https://thumbnails.roblox.com/v1/games/icons?universeIds=" .. tostring(universeId)
				.. "&returnPolicy=PlaceHolder&size=150x150&format=Png&isCircular=false"
			local body = game:HttpGet(url)
			local data = HttpService:JSONDecode(body)
			local img = data and data.data and data.data[1] and data.data[1].imageUrl
			if img then
				writefile(path, game:HttpGet(img))
			end
		end
		if isfile and isfile(path) then
			Core.iconCache[universeId] = getcustomasset(path)
		end
	end)
	return Core.iconCache[universeId] or nil
end

function Core.loadIcon(img, g)
	if not g.image then
		return
	end
	task.spawn(function()
		for attempt = 1, 5 do
			if not img.Parent then
				return
			end
			if img.IsLoaded then
				return
			end
			if attempt > 1 then
				img.Image = ""
				task.wait(0.1)
				img.Image = g.image
			end
			task.wait(1.5)
		end
		if img.Parent and not img.IsLoaded and g.gameId then
			local asset = Core.fetchGameIcon(g.gameId)
			if asset and img.Parent then
				img.Image = asset
			end
		end
	end)
end

local function unload()
	Core.shutdownModule()
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	pcall(function() gui:Destroy() end)
	pcall(function() espHolder:Destroy() end)
	if env.WorthUIInstance == gui then env.WorthUIInstance = nil end
	if env.WorthUIUnload == unload then env.WorthUIUnload = nil end
end
env.WorthUIUnload = unload
env.WorthUIInstance = gui

Core.new, Core.corner, Core.stroke, Core.text, Core.tw = new, corner, stroke, text, tw
Core.ripple, Core.makeGlow, Core.spinGradient, Core.fadeLine = ripple, makeGlow, spinGradient, fadeLine
Core.P, Core.SYMBOL, Core.DEFAULT_FONT, Core.rng = P, SYMBOL, DEFAULT_FONT, rng
Core.bind, Core.conns, Core.updaters = bind, conns, updaters
Core.guiMouse, Core.guiInsetY, Core.calibrateOn = guiMouse, guiInsetY, calibrateOn
Core.gui, Core.espHolder, Core.espParent = gui, espHolder, espHolder
Core.notify, Core.setStatus, Core.infoSet = notify, setStatus, infoSet
Core.unload = unload

return Core
