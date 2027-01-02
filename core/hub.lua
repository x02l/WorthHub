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
				{ type = "toggle", name = "Update Alerts", key = "updateAlerts", store = "set" },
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
		BA["Check For Updates"] = function()
			if Core.checkUpdates then Core.checkUpdates() end
		end
		BA["Reload Script"] = function()
			if Core.reloadScript then Core.reloadScript() end
		end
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

	local function homeDefs()
		local defs = {}
		for _, c in ipairs(SHARED_PAGES.HOME) do
			defs[#defs + 1] = c
		end
		defs[#defs + 1] = { Title = "UPDATES", Icon = "◆", Sub = "Live update check", Rows = {
			{ type = "info", name = "Update Status" },
			{ type = "info", name = "Checked At" },
			{ type = "info", name = "Latest Change" },
			{ type = "button", name = "Check For Updates" },
			{ type = "button", name = "Reload Script" },
		} }
		local rows = { { type = "info", name = "Universal" } }
		local cfg = Core.selectorConfig
		for _, g in ipairs((cfg and cfg.games) or {}) do
			rows[#rows + 1] = { type = "info", name = g.name }
		end
		defs[#defs + 1] = { Title = "GAME UPDATES", Icon = "▷", Sub = "Last updated", Rows = rows }
		return defs
	end

	function Core.openHub(mod)
		if hub then return end
		Core.clearActions()
		Core.resetHooks()

		Core.currentModName = mod.Name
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
		tabList[#tabList + 1] = { Name = "SETTINGS", Icon = "⁝", Section = "System" }
		local firstTab = mod.StartTab or (mod.Tabs and mod.Tabs[1] and mod.Tabs[1].Name) or "HOME"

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
			local defs = (tab.Name == "HOME" and homeDefs()) or SHARED_PAGES[tab.Name] or (mod.Pages and mod.Pages[tab.Name]) or {}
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

		local function refreshUpdateRows()
			local U = Core.updates
			if not U then
				return
			end
			local AMBER, GOOD = Color3.fromRGB(255, 196, 87), Color3.fromRGB(80, 230, 140)
			infoSet("Update Status", U.status, U.available and AMBER or (U.status == "Up to date" and GOOD or nil))
			infoSet("Checked At", U.checkedAt and os.date("%H:%M:%S", U.checkedAt) or "-")
			infoSet("Latest Change", U.headTs and U.format(U.headTs) or "-")
			local function row(name, path)
				local f = path and U.files[path]
				infoSet(name, (f and f.ts) and U.format(f.ts) or "Unknown")
			end
			row("Universal", "universal/init.lua")
			local cfg = Core.selectorConfig
			for _, g in ipairs((cfg and cfg.games) or {}) do
				row(g.name, g.file)
			end
		end
		if Core.updates then
			refreshUpdateRows()
			table.insert(Core.updates.listeners, function()
				if not pageHolder.Parent then
					return true
				end
				refreshUpdateRows()
			end)
		end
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

		local TAB_H, ROW_PITCH, HEAD_H = 30, 34, 28

		local sideRoot = new("Frame", {
			Size = UDim2.fromOffset(200, 500),
			BackgroundTransparency = 1,
		}, body)
		new("Frame", {
			Position = UDim2.fromOffset(199, 10),
			Size = UDim2.fromOffset(1, 470),
			BackgroundColor3 = P.Line,
			BackgroundTransparency = 0.6,
			BorderSizePixel = 0,
		}, body)

		local sbox = new("Frame", {
			Position = UDim2.fromOffset(14, 8),
			Size = UDim2.fromOffset(176, 32),
			BackgroundColor3 = P.Card,
			BorderSizePixel = 0,
		}, sideRoot)
		corner(sbox, 10)
		local sst = stroke(sbox, P.Line, 1, 0.5)
		local searchBox = new("TextBox", {
			Position = UDim2.fromOffset(12, 0),
			Size = UDim2.new(1, -20, 1, 0),
			BackgroundTransparency = 1,
			TextColor3 = P.White,
			PlaceholderColor3 = P.Dim,
			PlaceholderText = "Search",
			Text = "",
			ClearTextOnFocus = false,
			TextSize = 18,
			Font = DEFAULT_FONT,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, sbox)
		searchBox.Focused:Connect(function() tw(sst, 0.2, { Transparency = 0.05, Color = P.White }) end)
		searchBox.FocusLost:Connect(function() tw(sst, 0.2, { Transparency = 0.5, Color = P.Line }) end)

		local sidebar = new("ScrollingFrame", {
			Position = UDim2.fromOffset(0, 48),
			Size = UDim2.fromOffset(200, 450),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 0,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(),
		}, sideRoot)

		local indicator = new("Frame", {
			Size = UDim2.fromOffset(3, 18),
			Position = UDim2.fromOffset(5, 8),
			BackgroundColor3 = P.White,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, sidebar)
		corner(indicator, 2)

		local tabs = {}
		local entries = {}
		local collapsed = {}
		local currentTab = nil
		local relayout

		local lastSection = nil
		for _, def in ipairs(tabList) do
			local sec = def.Section
			if sec and sec ~= lastSection then
				entries[#entries + 1] = { kind = "head", name = sec }
			end
			lastSection = sec
			entries[#entries + 1] = { kind = "tab", def = def, section = sec }
		end

		local function refreshTab(t)
			if not t.ready then return end
			local sel, hov = t.selected, t.hover
			tw(t.frame, 0.25, {
				BackgroundTransparency = sel and 0.05 or (hov and 0.65 or 1),
				BackgroundColor3 = sel and P.Sel or P.Card2,
			})
			tw(t.inner, 0.3, { Position = UDim2.fromOffset(sel and 6 or (hov and 3 or 0), 0) }, Enum.EasingStyle.Back)
			tw(t.lbl, 0.2, { TextColor3 = sel and P.White or (hov and P.Soft or P.Dim) })
			tw(t.icon, 0.2, {
				BackgroundColor3 = sel and P.White or (hov and P.Soft or P.Dim),
				Size = UDim2.fromOffset(sel and 9 or 7, sel and 9 or 7),
			})
			tw(t.stroke, 0.25, { Transparency = sel and 0.2 or 1 })
		end

		local function moveSelection(instant)
			local t = currentTab and tabs[currentTab]
			if not t or t.hidden then
				indicator.Visible = false
				return
			end
			indicator.Visible = true
			local pos = UDim2.fromOffset(5, t.y + (TAB_H - 18) / 2)
			if instant then
				indicator.Position = pos
			else
				tw(indicator, 0.35, { Position = pos }, Enum.EasingStyle.Back)
			end
		end

		relayout = function(instant)
			local q = string.lower(searchBox.Text or "")
			local secHas = {}
			for _, e in ipairs(entries) do
				if e.kind == "tab" then
					e.match = (q == "") or (string.find(string.lower(e.def.Name), q, 1, true) ~= nil)
					if e.match then secHas[e.section or ""] = true end
				end
			end
			local y = 4
			for _, e in ipairs(entries) do
				if e.kind == "head" then
					local show = secHas[e.name] == true
					e.frame.Visible = show
					if show then
						local pos = UDim2.fromOffset(14, y)
						if instant then e.frame.Position = pos else tw(e.frame, 0.25, { Position = pos }) end
						tw(e.chev, 0.25, { Rotation = collapsed[e.name] and -90 or 0 })
						y = y + HEAD_H
					end
				else
					local hidden = (not e.match) or (e.section ~= nil and collapsed[e.section] == true and q == "")
					local t = e.t
					t.hidden = hidden
					t.frame.Visible = not hidden
					if not hidden then
						t.y = y
						local pos = UDim2.fromOffset(14, y)
						if instant then t.frame.Position = pos else tw(t.frame, 0.25, { Position = pos }) end
						y = y + ROW_PITCH
					end
				end
			end
			moveSelection(instant)
		end

		for _, e in ipairs(entries) do
			if e.kind == "head" then
				local f = new("Frame", {
					Size = UDim2.fromOffset(176, HEAD_H - 4),
					BackgroundTransparency = 1,
				}, sidebar)
				local lbl = text(f, string.upper(e.name), 14, P.Dim, nil, {
					Position = UDim2.fromOffset(2, 0),
					Size = UDim2.new(1, -24, 1, 0),
				})
				e.chev = text(f, "▾", 15, P.Dim, SYMBOL, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(1, -10, 0.5, 0),
					Size = UDim2.fromOffset(18, 18),
					TextXAlignment = Enum.TextXAlignment.Center,
				})
				local hb = new("TextButton", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Text = "",
					ZIndex = 5,
				}, f)
				hb.MouseEnter:Connect(function() tw(lbl, 0.15, { TextColor3 = P.Soft }) end)
				hb.MouseLeave:Connect(function() tw(lbl, 0.15, { TextColor3 = P.Dim }) end)
				hb.MouseButton1Click:Connect(function()
					collapsed[e.name] = not collapsed[e.name]
					relayout(false)
				end)
				e.frame = f
			else
				local def = e.def
				local f = new("CanvasGroup", {
					Name = def.Name,
					Size = UDim2.fromOffset(176, TAB_H),
					BackgroundColor3 = P.Card2,
					BackgroundTransparency = 1,
					GroupTransparency = 1,
				}, sidebar)
				corner(f, 9)
				local st = stroke(f, P.Line, 1, 1)
				local inner = new("Frame", {
					Size = UDim2.fromScale(1, 1),
					Position = UDim2.fromOffset(-26, 0),
					BackgroundTransparency = 1,
				}, f)
				local icon = new("Frame", {
					Size = UDim2.fromOffset(7, 7),
					Position = UDim2.fromOffset(20, TAB_H / 2),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = P.Dim,
					BorderSizePixel = 0,
				}, inner)
				corner(icon, 5)
				local lbl = text(inner, def.Name, 19, P.Dim, nil, {
					Position = UDim2.fromOffset(38, 0),
					Size = UDim2.new(1, -42, 1, 0),
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
				local btn = new("TextButton", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Text = "",
					ZIndex = 5,
				}, f)
				local t = { frame = f, inner = inner, icon = icon, lbl = lbl, stroke = st, selected = false, hover = false, ready = false, hidden = false, y = 0 }
				tabs[def.Name] = t
				e.t = t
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
					Core.showTab(def.Name)
				end)
			end
		end

		searchBox:GetPropertyChangedSignal("Text"):Connect(function() relayout(false) end)
		relayout(true)

		local switchToken = 0
		local function showPage(name)
			if currentTab == name or not pages[name] then return end
			currentTab = name
			switchToken = switchToken + 1
			local my = switchToken
			for _, d in ipairs(tabList) do
				local t = tabs[d.Name]
				t.selected = (d.Name == name)
				refreshTab(t)
			end
			moveSelection(false)
			setStatus("Tab  ·  " .. name)
			Core.closeDropdown()
			task.spawn(function()
				tw(pageHolder, 0.12, { GroupTransparency = 1 }, Enum.EasingStyle.Sine)
				task.wait(0.13)
				if my ~= switchToken or not pageHolder.Parent then return end
				for n, p in pairs(pages) do p.sf.Visible = (n == name) end
				pages[name].sf.CanvasPosition = Vector2.zero
				tw(pageHolder, 0.22, { GroupTransparency = 0 })
				playPageIn(pages[name])
			end)
		end
		Core.showTab = showPage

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

		local UIS = game:GetService("UserInputService")
		local ACT_COLORS = {
			busy = Color3.fromRGB(80, 230, 140),
			wait = Color3.fromRGB(255, 196, 87),
			idle = Color3.fromRGB(125, 130, 148),
		}

		local wm = new("Frame", {
			Name = "Watermark",
			Position = UDim2.fromOffset(SetState.wmX or 14, SetState.wmY or 14),
			Size = UDim2.fromOffset(0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			Active = true,
			BackgroundColor3 = P.Panel,
			BackgroundTransparency = 0.08,
			BorderSizePixel = 0,
			Visible = SetState.watermark ~= false,
			ZIndex = 300,
		}, gui)
		corner(wm, 9)
		stroke(wm, P.Line, 1, 0.35)
		new("UIPadding", {
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			PaddingTop = UDim.new(0, 5),
			PaddingBottom = UDim.new(0, 6),
		}, wm)
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			Padding = UDim.new(0, 2),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, wm)
		local wmLbl = text(wm, "", 17, P.White, nil, {
			Size = UDim2.fromOffset(0, 20),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 1,
			ZIndex = 301,
		})
		local actRow = new("Frame", {
			Size = UDim2.fromOffset(0, 18),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			ZIndex = 301,
		}, wm)
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 7),
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, actRow)
		local actDot = new("Frame", {
			Size = UDim2.fromOffset(7, 7),
			BackgroundColor3 = ACT_COLORS.idle,
			BorderSizePixel = 0,
			LayoutOrder = 1,
			ZIndex = 301,
		}, actRow)
		corner(actDot, 4)
		local actLbl = text(actRow, "Idle", 15, P.Dim, nil, {
			Size = UDim2.fromOffset(0, 18),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 2,
			ZIndex = 301,
		})
		current.wm = wm

		local wmDrag, wmStartRaw, wmStartPos = false, Vector2.zero, Vector2.zero
		wm.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				wmDrag = true
				wmStartRaw = UIS:GetMouseLocation()
				wmStartPos = Vector2.new(wm.Position.X.Offset, wm.Position.Y.Offset)
			end
		end)
		wbind(UIS.InputEnded, function(i)
			if wmDrag and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
				wmDrag = false
				SetState.wmX, SetState.wmY = math.floor(wm.Position.X.Offset), math.floor(wm.Position.Y.Offset)
				Core.SaveSettings()
			end
		end)
		wbind(RS.RenderStepped, function()
			if not wmDrag then return end
			local vp = gui.AbsoluteSize
			if vp.X < 10 then
				local cam = workspace.CurrentCamera
				vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
			end
			local p = wmStartPos + (UIS:GetMouseLocation() - wmStartRaw)
			local x = math.clamp(p.X, 0, math.max(0, vp.X - wm.AbsoluteSize.X))
			local y = math.clamp(p.Y, 0, math.max(0, vp.Y - wm.AbsoluteSize.Y))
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
				local act = Core.activity
				actLbl.Text = string.sub(act.text, 1, 60)
				actLbl.TextColor3 = (act.kind == "idle") and P.Dim or P.Soft
				actDot.BackgroundColor3 = ACT_COLORS[act.kind] or ACT_COLORS.idle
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
		Core.currentModName = nil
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
