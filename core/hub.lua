return function(Core)
	local Players = game:GetService("Players")
	local RS = game:GetService("RunService")
	local TeleportService = game:GetService("TeleportService")
	local HttpService = game:GetService("HttpService")
	local MarketplaceService = game:GetService("MarketplaceService")

	local new, corner, stroke, text, tw = Core.new, Core.corner, Core.stroke, Core.text, Core.tw
	local ripple, makeGlow, fadeLine, spinGradient = Core.ripple, Core.makeGlow, Core.fadeLine, Core.spinGradient
	local P, SYMBOL, DEFAULT_FONT, rng = Core.P, Core.SYMBOL, Core.DEFAULT_FONT, Core.rng
	local CONFIG, SetState, gui = Core.CONFIG, Core.SetState, Core.gui
	local player, updaters = Core.player, Core.updaters
	local notify, setStatus, infoSet = Core.notify, Core.setStatus, Core.infoSet
	local calibrateOn = Core.calibrateOn

	local EXEC_NAME, EXEC_VER = Core.execName, Core.execVer
	local EXEC_FULL = EXEC_NAME .. ((EXEC_VER ~= "") and (" " .. EXEC_VER) or "")

	local SHARED_PAGES = {
		HOME = {
			{ Title = "SYSTEM", Icon = "◈", Sub = "Live info", Rows = {
				{ type = "info", name = "Mode" },
				{ type = "info", name = "Executor" },
				{ type = "info", name = "Game" },
				{ type = "info", name = "Place ID" },
				{ type = "info", name = "Players" },
				{ type = "info", name = "FPS" },
				{ type = "info", name = "Ping" },
				{ type = "info", name = "Uptime" },
			} },
			{ Title = "QUICK ACTIONS", Icon = "▷", Sub = "One click", Rows = {
				{ type = "button", name = "Switch Mode" },
				{ type = "button", name = "Rejoin Server" },
				{ type = "button", name = "Server Hop" },
				{ type = "button", name = "Reset Character" },
				{ type = "button", name = "Copy Job ID" },
				{ type = "button", name = "Copy Place ID" },
			} },
		},
		SETTINGS = {
			{ Title = "INTERFACE", Icon = "⁝", Sub = "Hub settings", Rows = {
				{ type = "toggle", name = "Watermark", key = "watermark", store = "set" },
				{ type = "toggle", name = "Notifications", key = "notifications", store = "set" },
				{ type = "toggle", name = "Toggle Alerts", key = "toggleAlerts", store = "set" },
				{ type = "slider", name = "UI Scale", min = 0.7, max = 1.3, default = 1, dec = 2, key = "uiScale", store = "set" },
				{ type = "dropdown", name = "Menu Keybind", key = "keybind", store = "set", options = { "RightShift", "RightControl", "Insert", "Delete", "End", "RightAlt" } },
				{ type = "dropdown", name = "Startup Mode", key = "startupMode", store = "set", options = { "Selector", "Detected Game", "Universal" } },
			} },
			{ Title = "ABOUT", Icon = "✧", Sub = "WorthHUB", Rows = {
				{ type = "info", name = "Version" },
				{ type = "button", name = "Copy Discord Invite" },
				{ type = "button", name = "Unload Hub" },
			} },
		},
	}

	local COL_W, COL_GAP, COL_X = 262, 12, 6
	local hub = nil

	local function copy(str, label)
		if setclipboard then
			pcall(setclipboard, str)
			notify("Copied", label .. " copied to clipboard.", 2.5)
		else
			notify("Copy", "Your executor does not support setclipboard.", 3)
		end
	end

	local function fmtTime(sec)
		sec = math.floor(sec)
		return string.format("%02d:%02d:%02d", math.floor(sec / 3600), math.floor(sec / 60) % 60, sec % 60)
	end

	local function getPing()
		local ok, v = pcall(function()
			return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
		end)
		return ok and math.floor(v) or 0
	end

	local function installActions(current)
		local BA, TA, DA, SA = Core.ButtonActions, Core.ToggleActions, Core.DropdownActions, Core.SliderActions

		BA["Switch Mode"] = function() Core.switchMode() end
		BA["Unload Hub"] = function() Core.unload() end
		BA["Copy Job ID"] = function() copy(game.JobId, "Job ID") end
		BA["Copy Place ID"] = function() copy(tostring(game.PlaceId), "Place ID") end
		BA["Copy Discord Invite"] = function() copy(CONFIG.DiscordInvite, "Discord invite") end

		BA["Reset Character"] = function()
			local c = player.Character
			local hum = c and c:FindFirstChildOfClass("Humanoid")
			if hum then hum.Health = 0 elseif c then c:BreakJoints() end
		end

		BA["Rejoin Server"] = function()
			notify("Rejoin", "Rejoining the server...", 3)
			if #Players:GetPlayers() <= 1 then
				TeleportService:Teleport(game.PlaceId, player)
			else
				TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
			end
		end

		BA["Server Hop"] = function()
			notify("Server Hop", "Searching for a server...", 3)
			task.spawn(function()
				local ok, body = pcall(function()
					return game:HttpGet(string.format(
						"https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100&excludeFullGames=true",
						game.PlaceId))
				end)
				local picked = nil
				if ok then
					local dok, data = pcall(function() return HttpService:JSONDecode(body) end)
					if dok and type(data) == "table" and type(data.data) == "table" then
						local list = {}
						for _, s in ipairs(data.data) do
							if s.id ~= game.JobId and type(s.playing) == "number" and s.playing >= 1 and s.playing < s.maxPlayers - 1 then
								list[#list + 1] = s.id
							end
						end
						if #list > 0 then picked = list[math.random(1, math.min(#list, 20))] end
					end
				end
				if picked then
					TeleportService:TeleportToPlaceInstance(game.PlaceId, picked, player)
				else
					notify("Server Hop", "Could not load the server list, joining a random server.", 4)
					TeleportService:Teleport(game.PlaceId, player)
				end
			end)
		end

		TA["Watermark"] = function(on)
			if current.wm then current.wm.Visible = on end
		end
		DA["Menu Keybind"] = function(o) Core.setToggleKey(o) end
		SA["UI Scale"] = function(v)
			if current.win then current.win.setUiScale(v) end
		end
	end

	local function buildFontSelector(parent, page)
		local holder, card, sc, shadow = Core.cardShell(parent, 320)
		card.Name = "FontSelector"

		text(card, "FONT SELECTOR", 22, P.White, nil, { Position = UDim2.fromOffset(14, 10), Size = UDim2.new(1, -28, 0, 26) })
		text(card, "Click a font to apply it. Your choice is saved.", 15, P.Dim, nil, {
			Position = UDim2.fromOffset(14, 36),
			Size = UDim2.new(1, -28, 0, 20),
		})
		local search = new("TextBox", {
			Position = UDim2.fromOffset(12, 62),
			Size = UDim2.new(1, -24, 0, 30),
			BackgroundColor3 = P.Card2,
			TextColor3 = P.White,
			PlaceholderColor3 = P.Dim,
			PlaceholderText = "Search fonts...",
			Text = "",
			ClearTextOnFocus = false,
			TextSize = 17,
			Font = DEFAULT_FONT,
			BorderSizePixel = 0,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, card)
		corner(search, 7)
		local sst = stroke(search, P.Line, 1, 0.35)
		search.Focused:Connect(function() tw(sst, 0.25, { Color = P.White, Transparency = 0.1 }) end)
		search.FocusLost:Connect(function() tw(sst, 0.25, { Color = P.Line, Transparency = 0.35 }) end)
		new("UIPadding", { PaddingLeft = UDim.new(0, 10) }, search)
		local preview = text(card, CONFIG.Title .. " — The quick brown fox", 20, P.Soft, nil, {
			Position = UDim2.fromOffset(14, 98),
			Size = UDim2.new(1, -28, 0, 28),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		local list = new("ScrollingFrame", {
			Position = UDim2.fromOffset(12, 132),
			Size = UDim2.new(1, -24, 1, -144),
			BackgroundColor3 = P.Panel,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = P.Dim,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
		}, card)
		corner(list, 7)
		new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.Name }, list)
		new("UIPadding", {
			PaddingTop = UDim.new(0, 5),
			PaddingBottom = UDim.new(0, 5),
			PaddingLeft = UDim.new(0, 5),
			PaddingRight = UDim.new(0, 5),
		}, list)

		local buttons = {}
		local function applyFont(fe)
			Core.setFont(fe)
			preview.Font = fe
			preview.Text = CONFIG.Title .. " — " .. fe.Name
			for _, obj in ipairs(gui:GetDescendants()) do
				if (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox"))
					and not obj:IsDescendantOf(list) and not obj:GetAttribute("Symbol") then
					obj.Font = fe
				end
			end
			for name, b in pairs(buttons) do
				tw(b, 0.25, { BackgroundColor3 = (name == fe.Name) and P.Sel or P.Card2 })
			end
			setStatus("Font  ·  " .. fe.Name)
		end

		local all = Enum.Font:GetEnumItems()
		table.sort(all, function(a, b) return a.Name:lower() < b.Name:lower() end)
		local function rebuild()
			for _, c in ipairs(list:GetChildren()) do
				if c:IsA("TextButton") then c:Destroy() end
			end
			buttons = {}
			local q = string.lower(search.Text or "")
			for _, fe in ipairs(all) do
				if q == "" or string.find(string.lower(fe.Name), q, 1, true) then
					local b = new("TextButton", {
						Name = fe.Name,
						Size = UDim2.new(1, -2, 0, 28),
						BackgroundColor3 = (fe == Core.getFont()) and P.Sel or P.Card2,
						BorderSizePixel = 0,
						Text = fe.Name .. "   —   " .. CONFIG.Title,
						TextColor3 = P.Soft,
						TextSize = 15,
						FontExact = fe,
						TextXAlignment = Enum.TextXAlignment.Left,
						AutoButtonColor = false,
					}, list)
					new("UIPadding", { PaddingLeft = UDim.new(0, 8) }, b)
					corner(b, 6)
					buttons[fe.Name] = b
					b.MouseEnter:Connect(function()
						if fe ~= Core.getFont() then tw(b, 0.15, { BackgroundColor3 = P.Sel, TextColor3 = P.White }) end
					end)
					b.MouseLeave:Connect(function()
						tw(b, 0.2, { BackgroundColor3 = (fe == Core.getFont()) and P.Sel or P.Card2, TextColor3 = P.Soft })
					end)
					b.MouseButton1Click:Connect(function() applyFont(fe) end)
				end
			end
		end
		search:GetPropertyChangedSignal("Text"):Connect(rebuild)
		rebuild()

		page.cards[#page.cards + 1] = { frame = card, scale = sc, shadow = shadow }
	end

	function Core.openHub(mod)
		if hub then return end
		Core.clearActions()
		Core.resetHooks()

		local current = { alive = true, mod = mod, startedAt = os.clock() }
		hub = current
		installActions(current)

		local okStart, res = pcall(mod.Start, Core)
		if okStart then
			Core.moduleShutdown = res
		else
			warn("[WorthHUB] " .. tostring(mod.Name) .. " failed to start: " .. tostring(res))
			notify("Start failed", tostring(mod.Name) .. " could not start. Check the console.", 6, "err")
		end

		local win = Core.createWindow({ width = 940, height = 600, minimizable = true })
		current.win = win
		local body, main = win.body, win.main
		local wbind = win.bind

		local tabList = { { Name = "HOME", Icon = "⌂" } }
		for _, t in ipairs(mod.Tabs or {}) do tabList[#tabList + 1] = t end
		tabList[#tabList + 1] = { Name = "SETTINGS", Icon = "⁝" }
		local firstTab = (mod.Tabs and mod.Tabs[1] and mod.Tabs[1].Name) or "HOME"

		local pageHolder = new("CanvasGroup", {
			Position = UDim2.fromOffset(206, 8),
			Size = UDim2.fromOffset(548, 492),
			BackgroundTransparency = 1,
			GroupTransparency = 0,
		}, body)

		local pages = {}
		local function newPage(name)
			local sf = new("ScrollingFrame", {
				Name = name,
				Size = UDim2.fromOffset(548, 492),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ScrollBarThickness = 3,
				ScrollBarImageColor3 = P.Dim,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(),
				Visible = false,
				ElasticBehavior = Enum.ElasticBehavior.Always,
			}, pageHolder)
			local page = { sf = sf, cards = {} }
			pages[name] = page
			return page
		end

		local function twoColumns(page)
			local function col(x)
				local c = new("Frame", {
					Size = UDim2.fromOffset(COL_W, 0),
					Position = UDim2.fromOffset(x, 8),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
				}, page.sf)
				new("UIListLayout", { Padding = UDim.new(0, COL_GAP + 4), SortOrder = Enum.SortOrder.LayoutOrder }, c)
				return c
			end
			return col(COL_X), col(COL_X + COL_W + COL_GAP)
		end

		for _, tab in ipairs(tabList) do
			local page = newPage(tab.Name)
			local defs = SHARED_PAGES[tab.Name] or (mod.Pages and mod.Pages[tab.Name]) or {}
			local l, r = twoColumns(page)
			for i, def in ipairs(defs) do
				Core.buildCard(i % 2 == 1 and l or r, def, page, win)
			end
			if tab.Name == "SETTINGS" then
				buildFontSelector((#defs % 2 == 0) and l or r, page)
			end
		end

		infoSet("Version", CONFIG.Version)
		infoSet("Mode", mod.Name)
		for _, cb in ipairs(Core.onReady) do pcall(cb) end

		local function playPageIn(page)
			for i, c in ipairs(page.cards) do
				c.scale.Scale = 0.92
				c.frame.GroupTransparency = 1
				c.shadow.ImageTransparency = 1
				task.delay((i - 1) * 0.06, function()
					tw(c.scale, 0.6, { Scale = 1 }, Enum.EasingStyle.Back)
					tw(c.frame, 0.45, { GroupTransparency = 0 })
					tw(c.shadow, 0.7, { ImageTransparency = 0.62 })
				end)
			end
		end

		local TAB_H, TAB_PITCH, TAB_TOP = 36, 42, 10

		local sidebar = new("Frame", {
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromOffset(200, 500),
			BackgroundTransparency = 1,
		}, body)
		new("Frame", {
			Position = UDim2.fromOffset(199, 10),
			Size = UDim2.fromOffset(1, 470),
			BackgroundColor3 = P.Line,
			BackgroundTransparency = 0.5,
			BorderSizePixel = 0,
		}, body)

		local selPill = new("Frame", {
			Size = UDim2.fromOffset(176, TAB_H),
			Position = UDim2.fromOffset(14, TAB_TOP),
			BackgroundTransparency = 1,
			ZIndex = 0,
		}, sidebar)
		local selGlow = makeGlow(selPill, P.White, 16, 1, 0, 10, 10)

		local indicator = new("Frame", {
			Size = UDim2.fromOffset(3, 24),
			Position = UDim2.fromOffset(4, TAB_TOP + (TAB_H - 24) / 2),
			BackgroundColor3 = P.White,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, sidebar)
		corner(indicator, 2)
		local indStroke = stroke(indicator, P.White, 3, 0.7)
		makeGlow(indicator, P.White, 8, 0.6, 3, 2, 6)
		updaters[#updaters + 1] = function(dt, t)
			if not indicator.Parent then return "done" end
			indStroke.Transparency = 0.6 + 0.2 * math.sin(t * 2.5)
		end

		local tabs = {}
		local currentTab = nil

		local function refreshTab(t)
			if not t.ready then return end
			local sel, hov = t.selected, t.hover
			tw(t.frame, 0.3, {
				BackgroundTransparency = sel and 0.05 or (hov and 0.6 or 1),
				BackgroundColor3 = sel and P.Sel or P.Card2,
			})
			tw(t.inner, 0.4, { Position = UDim2.fromOffset(sel and 8 or (hov and 5 or 0), 0) }, Enum.EasingStyle.Back)
			tw(t.lbl, 0.25, { TextColor3 = sel and P.White or (hov and P.Soft or P.Dim) })
			tw(t.icon, 0.25, {
				BackgroundColor3 = sel and P.White or (hov and P.Soft or P.Dim),
				Size = UDim2.fromOffset(sel and 9 or 7, sel and 9 or 7),
			})
			tw(t.stroke, 0.3, { Transparency = sel and 0.1 or (hov and 0.45 or 0.78) })
		end

		local switchToken = 0
		local function showPage(name)
			if currentTab == name then return end
			currentTab = name
			switchToken = switchToken + 1
			local my = switchToken
			local idx = 1
			for i, d in ipairs(tabList) do
				local t = tabs[d.Name]
				t.selected = (d.Name == name)
				if d.Name == name then idx = i end
				refreshTab(t)
			end
			tw(indicator, 0.5, { Position = UDim2.fromOffset(4, TAB_TOP + (idx - 1) * TAB_PITCH + (TAB_H - 24) / 2) }, Enum.EasingStyle.Back)
			tw(selPill, 0.55, { Position = UDim2.fromOffset(14, TAB_TOP + (idx - 1) * TAB_PITCH) }, Enum.EasingStyle.Back)
			setStatus("Tab  ·  " .. name)
			Core.closeDropdown()
			task.spawn(function()
				tw(pageHolder, 0.13, { GroupTransparency = 1 }, Enum.EasingStyle.Sine)
				task.wait(0.14)
				if my ~= switchToken or not pageHolder.Parent then return end
				for n, p in pairs(pages) do p.sf.Visible = (n == name) end
				pages[name].sf.CanvasPosition = Vector2.zero
				tw(pageHolder, 0.25, { GroupTransparency = 0 })
				playPageIn(pages[name])
			end)
		end

		for i, def in ipairs(tabList) do
			local f = new("CanvasGroup", {
				Name = def.Name,
				Size = UDim2.fromOffset(176, TAB_H),
				Position = UDim2.fromOffset(14, TAB_TOP + (i - 1) * TAB_PITCH),
				BackgroundColor3 = P.Card2,
				BackgroundTransparency = 1,
				GroupTransparency = 1,
			}, sidebar)
			corner(f, 10)
			local st = stroke(f, P.Line, 1, 0.78)
			local inner = new("Frame", {
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromOffset(-26, 0),
				BackgroundTransparency = 1,
			}, f)
			local icon = new("Frame", {
				Size = UDim2.fromOffset(7, 7),
				Position = UDim2.fromOffset(24, TAB_H / 2),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = P.Dim,
				BorderSizePixel = 0,
			}, inner)
			corner(icon, 5)
			local lbl = text(inner, def.Name, 20, P.Dim, nil, {
				Position = UDim2.fromOffset(50, 0),
				Size = UDim2.new(1, -54, 1, 0),
			})
			local btn = new("TextButton", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Text = "",
				ZIndex = 5,
			}, f)
			local t = { frame = f, inner = inner, icon = icon, lbl = lbl, stroke = st, selected = false, hover = false, ready = false }
			tabs[def.Name] = t
			calibrateOn(btn)
			btn.MouseEnter:Connect(function()
				t.hover = true
				refreshTab(t)
			end)
			btn.MouseLeave:Connect(function()
				t.hover = false
				refreshTab(t)
			end)
			btn.MouseButton1Click:Connect(function()
				ripple(f)
				showPage(def.Name)
			end)
		end

		local built = new("Frame", {
			Position = UDim2.fromOffset(14, 440),
			Size = UDim2.fromOffset(176, 52),
			BackgroundTransparency = 1,
		}, sidebar)
		fadeLine(built, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 1))
		local crownS = text(built, "☯", 28, P.White, SYMBOL, {
			Position = UDim2.fromOffset(4, 10),
			Size = UDim2.fromOffset(36, 36),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextStrokeColor3 = P.White,
			TextStrokeTransparency = 0.8,
		})
		text(built, "BUILT BY", 13, P.Dim, nil, { Position = UDim2.fromOffset(48, 8), Size = UDim2.fromOffset(120, 14) })
		text(built, "Worth", 22, P.White, nil, { Position = UDim2.fromOffset(48, 22), Size = UDim2.fromOffset(120, 24) })
		updaters[#updaters + 1] = function(dt, t)
			if not crownS.Parent then return "done" end
			crownS.Position = UDim2.fromOffset(4, 10 + math.sin(t * 2) * 2)
			crownS.TextStrokeTransparency = 0.75 + 0.15 * math.sin(t * 2)
		end

		local rightPanel = new("Frame", {
			Position = UDim2.fromOffset(762, 8),
			Size = UDim2.fromOffset(162, 492),
			BackgroundTransparency = 1,
		}, body)
		new("UIListLayout", { Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder }, rightPanel)

		local sideCards = {}
		local function sideCard(h, order)
			local holder = new("Frame", {
				Size = UDim2.new(1, 0, 0, h),
				BackgroundTransparency = 1,
				LayoutOrder = order,
			}, rightPanel)
			local shadow = makeGlow(holder, P.Black, 12, 0.66, 0, 12, 7, 5)
			local rim = makeGlow(holder, P.White, 9, 1, 0, 12, 7)
			local f = new("CanvasGroup", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = P.Card,
				BorderSizePixel = 0,
				GroupTransparency = 1,
				ZIndex = 1,
			}, holder)
			corner(f, 12)
			local st = stroke(f, P.Line, 1, 0.35)
			local sc = new("UIScale", { Scale = 0.93 }, f)
			shadow.ImageTransparency = 1
			f.MouseEnter:Connect(function()
				tw(st, 0.3, { Transparency = 0.05, Color = Color3.fromRGB(200, 200, 208) })
				tw(rim, 0.35, { ImageTransparency = 0.9 })
			end)
			f.MouseLeave:Connect(function()
				tw(st, 0.3, { Transparency = 0.35, Color = P.Line })
				tw(rim, 0.4, { ImageTransparency = 1 })
			end)
			sideCards[#sideCards + 1] = { frame = f, scale = sc, shadow = shadow }
			return f
		end

		do
			local f = sideCard(76, 1)
			local av = new("ImageLabel", {
				Size = UDim2.fromOffset(50, 50),
				Position = UDim2.fromOffset(10, 13),
				BackgroundColor3 = Color3.fromRGB(10, 10, 12),
				BorderSizePixel = 0,
			}, f)
			corner(av, 12)
			spinGradient(stroke(av, P.White, 2, 0), 90)
			task.spawn(function()
				local ok, img = pcall(function()
					return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
				end)
				if ok and av.Parent then av.Image = img end
			end)
			text(f, player.Name, 21, P.White, nil, {
				Position = UDim2.fromOffset(68, 10),
				Size = UDim2.new(1, -72, 0, 22),
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
			text(f, "Executor", 17, P.Dim, nil, { Position = UDim2.fromOffset(68, 33), Size = UDim2.new(1, -72, 0, 16) })
			text(f, EXEC_FULL, 17, P.White, nil, {
				Position = UDim2.fromOffset(68, 49),
				Size = UDim2.new(1, -72, 0, 16),
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
		end

		do
			local f = sideCard(100, 2)
			local dIcon = text(f, "◉", 32, P.White, SYMBOL, {
				Position = UDim2.fromOffset(10, 8),
				Size = UDim2.fromOffset(40, 40),
				TextXAlignment = Enum.TextXAlignment.Center,
				TextStrokeColor3 = P.White,
				TextStrokeTransparency = 0.8,
			})
			text(f, "Discord Community", 18, P.White, nil, {
				Position = UDim2.fromOffset(56, 8),
				Size = UDim2.new(1, -60, 0, 40),
				TextWrapped = true,
			})
			local pill = new("TextButton", {
				Size = UDim2.new(1, -20, 0, 30),
				Position = UDim2.fromOffset(10, 58),
				BackgroundColor3 = P.Card2,
				Text = "Join Discord",
				TextColor3 = P.Soft,
				TextSize = 20,
				Font = DEFAULT_FONT,
				AutoButtonColor = false,
				ClipsDescendants = true,
			}, f)
			corner(pill, 15)
			local pst = stroke(pill, P.Line, 1, 0.2)
			pill.MouseEnter:Connect(function()
				tw(pill, 0.25, { BackgroundColor3 = P.Sel, TextColor3 = P.White })
				tw(pst, 0.25, { Color = P.White, Transparency = 0.05 })
			end)
			pill.MouseLeave:Connect(function()
				tw(pill, 0.25, { BackgroundColor3 = P.Card2, TextColor3 = P.Soft })
				tw(pst, 0.25, { Color = P.Line, Transparency = 0.2 })
			end)
			local busy = false
			pill.MouseButton1Click:Connect(function()
				ripple(pill)
				pcall(function() setclipboard(CONFIG.DiscordInvite) end)
				setStatus("Discord invite copied")
				if busy then return end
				busy = true
				pill.Text = "Copied!"
				task.delay(1.6, function()
					if pill.Parent then pill.Text = "Join Discord" end
					busy = false
				end)
			end)
			updaters[#updaters + 1] = function(dt, t)
				if not dIcon.Parent then return "done" end
				dIcon.TextStrokeTransparency = 0.78 + 0.12 * math.sin(t * 1.9 + 1)
			end
		end

		do
			local f = sideCard(118, 3)
			local cgHolder = new("Frame", {
				Position = UDim2.fromOffset(20, 40),
				Size = UDim2.fromOffset(40, 40),
				BackgroundTransparency = 1,
				ZIndex = 1,
			}, f)
			local cg = makeGlow(cgHolder, P.White, 24, 0.9, 1, 999, 14)
			local crown = text(f, "☯", 52, P.White, SYMBOL, {
				Position = UDim2.fromOffset(4, 22),
				Size = UDim2.fromOffset(60, 64),
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 3,
				TextStrokeColor3 = P.White,
				TextStrokeTransparency = 0.7,
			})
			local slogan = text(f, "Worth Systems Hub", 19, P.Soft, nil, {
				Position = UDim2.fromOffset(70, 16),
				Size = UDim2.new(1, -78, 1, -32),
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 3,
			})
			updaters[#updaters + 1] = function(dt, t)
				if not crown.Parent then return "done" end
				local p = 0.5 + 0.5 * math.sin(t * 2.1)
				crown.Position = UDim2.fromOffset(4, 22 + math.sin(t * 1.7) * 4)
				crown.Rotation = math.sin(t * 0.8) * 6
				crown.TextStrokeTransparency = 0.55 + 0.3 * p
				cg.ImageTransparency = 0.9 - 0.06 * p
				slogan.TextTransparency = 0.1 + 0.25 * (1 - p)
			end
		end

		do
			local f = sideCard(110, 4)
			local items = {
				{ "◉", "Version " .. CONFIG.Version, mod.Name },
				{ "⁝", "Secure Mode", "Protected" },
				{ "☯", "Worth Hub", nil },
			}
			for i, it in ipairs(items) do
				local y = 8 + (i - 1) * 33
				text(f, it[1], 18, P.White, SYMBOL, {
					Position = UDim2.fromOffset(8, y),
					Size = UDim2.fromOffset(28, 30),
					TextXAlignment = Enum.TextXAlignment.Center,
				})
				text(f, it[2], 19, P.White, nil, {
					Position = UDim2.fromOffset(42, y + (it[3] and 0 or 7)),
					Size = UDim2.new(1, -46, 0, 16),
				})
				if it[3] then
					text(f, it[3], 15, P.Dim, nil, {
						Position = UDim2.fromOffset(42, y + 15),
						Size = UDim2.new(1, -46, 0, 14),
						TextTruncate = Enum.TextTruncate.AtEnd,
					})
				end
			end
		end

		local wm = new("Frame", {
			Name = "Watermark",
			Position = UDim2.fromOffset(SetState.wmX or 14, SetState.wmY or 14),
			Size = UDim2.fromOffset(0, 28),
			AutomaticSize = Enum.AutomaticSize.X,
			Active = true,
			BackgroundColor3 = P.Panel,
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
			Visible = SetState.watermark ~= false,
			ZIndex = 300,
		}, gui)
		corner(wm, 8)
		stroke(wm, P.Line, 1, 0.3)
		local wmLbl = text(wm, "", 17, P.White, nil, {
			Size = UDim2.fromOffset(0, 28),
			AutomaticSize = Enum.AutomaticSize.X,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 301,
		})
		new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, wmLbl)
		current.wm = wm

		local wmDrag, wmOffset = false, Vector2.zero
		wm.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				local m = Core.guiMouse()
				wmDrag = true
				wmOffset = Vector2.new(wm.AbsolutePosition.X - m.X, wm.AbsolutePosition.Y - m.Y)
			end
		end)
		wbind(game:GetService("UserInputService").InputEnded, function(i)
			if wmDrag and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
				wmDrag = false
				SetState.wmX, SetState.wmY = math.floor(wm.Position.X.Offset), math.floor(wm.Position.Y.Offset)
				Core.SaveSettings()
			end
		end)
		wbind(RS.RenderStepped, function()
			if not wmDrag then return end
			local cam = workspace.CurrentCamera
			local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
			local m = Core.guiMouse() + wmOffset
			local x = math.clamp(m.X, 0, math.max(0, vp.X - wm.AbsoluteSize.X))
			local y = math.clamp(m.Y, 0, math.max(0, vp.Y - wm.AbsoluteSize.Y))
			wm.Position = UDim2.fromOffset(x, y)
		end)

		local fps = 60
		wbind(RS.RenderStepped, function(dt)
			if dt > 0 then fps = fps * 0.92 + (1 / dt) * 0.08 end
		end)

		task.spawn(function()
			local ok, info = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
			Core.info.gameName = (ok and info and info.Name) or game.Name or "Unknown"
		end)

		task.spawn(function()
			while current.alive do
				local ping = getPing()
				local f = math.floor(fps + 0.5)
				wmLbl.Text = string.format("WorthHUB  |  %d FPS  |  %d ms  |  %s", f, ping, EXEC_NAME)
				infoSet("Executor", EXEC_FULL)
				infoSet("Game", Core.info.gameName or "...")
				infoSet("Place ID", tostring(game.PlaceId))
				infoSet("Players", #Players:GetPlayers() .. "/" .. Players.MaxPlayers)
				infoSet("FPS", tostring(f))
				infoSet("Ping", ping .. " ms")
				infoSet("Uptime", fmtTime(os.clock() - current.startedAt))
				task.wait(0.5)
			end
		end)

		win.show()

		for i, d in ipairs(tabList) do
			local t = tabs[d.Name]
			task.delay(0.15 + i * 0.05, function()
				if not t.frame.Parent then return end
				tw(t.frame, 0.45, { GroupTransparency = 0 })
				tw(t.inner, 0.6, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Back)
				task.delay(0.5, function()
					t.ready = true
					refreshTab(t)
				end)
			end)
		end
		for i, c in ipairs(sideCards) do
			task.delay(0.35 + i * 0.08, function()
				if not c.frame.Parent then return end
				tw(c.scale, 0.6, { Scale = 1 }, Enum.EasingStyle.Back)
				tw(c.frame, 0.45, { GroupTransparency = 0 })
				tw(c.shadow, 0.7, { ImageTransparency = 0.66 })
			end)
		end
		task.delay(0.7, function()
			if not current.alive then return end
			tw(selGlow, 0.8, { ImageTransparency = 0.9 })
			showPage(firstTab)
		end)
		task.delay(1.4, function()
			if current.alive then notify(CONFIG.Title, mod.Name .. " loaded  ·  " .. EXEC_NAME, 3.4, "ok") end
		end)
		task.delay(1.8, function()
			if current.alive then setStatus("WorthHUB v" .. CONFIG.Version .. "  ·  " .. mod.Name) end
		end)
	end

	function Core.closeHub(cb)
		local h = hub
		if not h then
			if cb then cb() end
			return
		end
		hub = nil
		h.alive = false
		Core.shutdownModule()
		for _, c in ipairs(Core.espHolder:GetChildren()) do pcall(function() c:Destroy() end) end
		if h.wm then pcall(function() h.wm:Destroy() end) end
		Core.closeDropdown()
		Core.clearActions()
		Core.resetHooks()
		h.win.destroy(cb)
	end

	function Core.switchMode()
		local cfg = Core.selectorConfig
		if not cfg then
			notify("Switch Mode", "Selector is not available.", 3, "warn")
			return
		end
		Core.closeHub(function() Core.showSelector(cfg) end)
	end
end
