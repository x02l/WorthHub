return function(Core)
	local HttpService = game:GetService("HttpService")

	local new, corner, stroke, text, tw = Core.new, Core.corner, Core.stroke, Core.text, Core.tw
	local ripple, makeGlow = Core.ripple, Core.makeGlow
	local P, SYMBOL, gui = Core.P, Core.SYMBOL, Core.gui
	local SetState = Core.SetState

	local owner, repoName, branch = string.match(Core.baseUrl or "", "raw%.githubusercontent%.com/([^/]+)/([^/]+)/([^/]+)/")
	local CACHE_FILE = "WorthHUB_updates.json"
	local POLL_SECONDS = 180
	local BACKOFF_SECONDS = 600
	local CACHE_MAX_AGE = 6 * 3600

	local U = {
		head = nil,
		headTs = nil,
		headMsg = nil,
		loadedHead = nil,
		available = false,
		files = {},
		checkedAt = nil,
		status = owner and "Not checked" or "Unavailable",
		listeners = {},
		filesAt = nil,
		started = false,
	}
	Core.updates = U

	local function firstLine(s)
		s = tostring(s or "")
		return (string.match(s, "^[^\r\n]*"))
	end

	local function http(url)
		local req = request or http_request or (syn and syn.request) or (http and http.request)
		if req then
			local ok, res = pcall(req, {
				Url = url,
				Method = "GET",
				Headers = { ["User-Agent"] = "WorthHUB", Accept = "application/vnd.github+json" },
			})
			if ok and type(res) == "table" then
				if res.StatusCode == 200 then
					return res.Body, 200
				end
				if res.StatusCode == 403 or res.StatusCode == 429 then
					return nil, 403
				end
			end
		end
		local ok, body = pcall(function()
			return game:HttpGet(url)
		end)
		if ok and type(body) == "string" then
			return body, 200
		end
		return nil, 0
	end

	local function api(path)
		local body, code = http("https://api.github.com/repos/" .. owner .. "/" .. repoName .. "/" .. path)
		if not body then
			return nil, code
		end
		local ok, data = pcall(function()
			return HttpService:JSONDecode(body)
		end)
		if ok and type(data) == "table" then
			return data, 200
		end
		return nil, 0
	end

	local function toTime(iso)
		if type(iso) ~= "string" then
			return nil
		end
		local ok, dt = pcall(function()
			return DateTime.fromIsoDate(iso)
		end)
		if ok and dt then
			return dt.UnixTimestamp
		end
		return nil
	end

	function U.short(ts)
		local d = math.max(os.time() - ts, 0)
		if d < 60 then
			return "now"
		elseif d < 3600 then
			return math.floor(d / 60) .. "m"
		elseif d < 86400 then
			return math.floor(d / 3600) .. "h"
		elseif d < 86400 * 60 then
			return math.floor(d / 86400) .. "d"
		end
		return math.floor(d / 86400 / 30) .. "mo"
	end

	function U.format(ts)
		local s = U.short(ts)
		local when = (s == "now") and "just now" or (s .. " ago")
		return when .. "  ·  " .. os.date("%d %b %H:%M", ts)
	end

	function U.changed()
		for i = #U.listeners, 1, -1 do
			local ok, dead = pcall(U.listeners[i])
			if not ok or dead == true then
				table.remove(U.listeners, i)
			end
		end
	end

	local function tracked()
		local list = { { name = "Universal", path = "universal/init.lua" } }
		local cfg = Core.selectorConfig
		for _, g in ipairs((cfg and cfg.games) or {}) do
			if g.file then
				list[#list + 1] = { name = g.name, path = g.file }
			end
		end
		return list
	end

	local function loadCache()
		pcall(function()
			if isfile and readfile and isfile(CACHE_FILE) then
				local d = HttpService:JSONDecode(readfile(CACHE_FILE))
				if type(d) == "table" and type(d.files) == "table" then
					U.filesAt = type(d.at) == "number" and d.at or nil
					for path, f in pairs(d.files) do
						if type(f) == "table" and type(f.ts) == "number" then
							U.files[path] = { ts = f.ts, msg = f.msg }
						end
					end
				end
			end
		end)
	end

	local function saveCache()
		pcall(function()
			if writefile then
				writefile(CACHE_FILE, HttpService:JSONEncode({ files = U.files, at = U.filesAt }))
			end
		end)
	end

	local function refreshFiles()
		for _, e in ipairs(tracked()) do
			local data = api("commits?per_page=1&sha=" .. branch .. "&path=" .. e.path)
			local c = data and data[1]
			local ts = c and c.commit and c.commit.committer and toTime(c.commit.committer.date)
			if ts then
				U.files[e.path] = { ts = ts, msg = firstLine(c.commit.message) }
			end
			task.wait(0.3)
		end
		U.filesAt = os.time()
		saveCache()
		U.changed()
	end

	local function dismissToast(holder)
		if not holder or not holder.Parent or holder:GetAttribute("Closing") then
			return
		end
		holder:SetAttribute("Closing", true)
		tw(holder, 0.35, { Position = UDim2.new(0.5, 0, 0, -140) }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		task.delay(0.4, function()
			pcall(function()
				holder:Destroy()
			end)
		end)
	end

	function U.showToast()
		if not gui.Parent then
			return
		end
		if U.toast and U.toast.Parent then
			pcall(function()
				U.toast:Destroy()
			end)
		end
		local W, H = 410, 112
		local holder = new("Frame", {
			Size = UDim2.fromOffset(W, H),
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, -H - 30),
			BackgroundTransparency = 1,
			ZIndex = 400,
		}, gui)
		U.toast = holder
		makeGlow(holder, P.Black, 16, 0.5, 399, 12, 6, 5)
		local card = new("CanvasGroup", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = P.Card,
			BorderSizePixel = 0,
			ZIndex = 400,
		}, holder)
		corner(card, 12)
		stroke(card, P.White, 1.2, 0.3)

		local ib = new("Frame", {
			Size = UDim2.fromOffset(40, 40),
			Position = UDim2.fromOffset(14, 14),
			BackgroundColor3 = P.Card2,
			BorderSizePixel = 0,
			ZIndex = 401,
		}, card)
		corner(ib, 10)
		stroke(ib, P.Line, 1, 0.4)
		if Core.logoAsset then
			Core.logoImage(ib, UDim2.new(1, -8, 1, -8), UDim2.fromOffset(4, 4), 402)
		else
			text(ib, "↻", 22, P.White, SYMBOL, {
				Size = UDim2.fromScale(1, 1),
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 402,
			})
		end
		text(card, "Script updated", 24, P.White, nil, {
			Position = UDim2.fromOffset(66, 8),
			Size = UDim2.new(1, -80, 0, 26),
			ZIndex = 401,
		})
		local msg = U.headMsg and U.headMsg ~= "" and U.headMsg or "A new version is available."
		text(card, string.sub(msg, 1, 70), 15, P.Dim, nil, {
			Position = UDim2.fromOffset(66, 33),
			Size = UDim2.new(1, -80, 0, 18),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 401,
		})

		local function button(label, x, w, primary, cb)
			local b = new("TextButton", {
				Size = UDim2.fromOffset(w, 28),
				Position = UDim2.fromOffset(x, 66),
				BackgroundColor3 = primary and P.White or P.Card2,
				Text = label,
				TextColor3 = primary and P.Bg or P.Soft,
				TextSize = 18,
				Font = Core.DEFAULT_FONT,
				AutoButtonColor = false,
				ClipsDescendants = true,
				ZIndex = 402,
			}, card)
			corner(b, 8)
			local st = stroke(b, P.Line, 1, primary and 1 or 0.4)
			b.MouseEnter:Connect(function()
				tw(b, 0.15, { BackgroundColor3 = primary and Color3.fromRGB(215, 215, 222) or P.Sel })
			end)
			b.MouseLeave:Connect(function()
				tw(b, 0.15, { BackgroundColor3 = primary and P.White or P.Card2 })
			end)
			b.MouseButton1Click:Connect(function()
				ripple(b)
				cb()
			end)
			return b
		end
		button("Reload Script", 66, 150, true, function()
			dismissToast(holder)
			Core.reloadScript()
		end)
		button("Dismiss", 226, 110, false, function()
			dismissToast(holder)
		end)

		local bar = new("Frame", {
			Size = UDim2.new(1, 0, 0, 3),
			Position = UDim2.new(0, 0, 1, -3),
			BackgroundColor3 = P.White,
			BorderSizePixel = 0,
			ZIndex = 403,
		}, card)
		tw(holder, 0.5, { Position = UDim2.new(0.5, 0, 0, 16) }, Enum.EasingStyle.Back)
		tw(bar, 10, { Size = UDim2.new(0, 0, 0, 3) }, Enum.EasingStyle.Linear)
		task.delay(10, function()
			dismissToast(holder)
		end)
	end

	function U.check()
		if not owner then
			return false
		end
		local data, code = api("commits?per_page=1&sha=" .. branch)
		U.checkedAt = os.time()
		local c = data and data[1]
		if not c or not c.sha then
			U.status = (code == 403) and "Rate limited, retrying later" or "Check failed"
			U.changed()
			return false
		end
		local sha = c.sha
		U.headMsg = firstLine(c.commit and c.commit.message)
		U.headTs = toTime(c.commit and c.commit.committer and c.commit.committer.date)
		if not U.loadedHead then
			U.loadedHead, U.head = sha, sha
			U.status = "Up to date"
			if not U.filesAt or os.time() - U.filesAt > CACHE_MAX_AGE then
				task.spawn(refreshFiles)
			end
		elseif sha ~= U.head then
			U.head = sha
			if sha ~= U.loadedHead then
				U.available = true
				U.status = "Update available"
				task.spawn(refreshFiles)
				if SetState.updateAlerts ~= false then
					U.showToast()
				end
			else
				U.available = false
				U.status = "Up to date"
			end
		else
			U.status = U.available and "Update available" or "Up to date"
		end
		U.changed()
		return true
	end

	function Core.startUpdater()
		if U.started or not owner then
			return
		end
		U.started = true
		loadCache()
		task.spawn(function()
			task.wait(3)
			while gui.Parent do
				pcall(U.check)
				local wait = (U.status == "Rate limited, retrying later") and BACKOFF_SECONDS or POLL_SECONDS
				for _ = 1, wait / 5 do
					if not gui.Parent then
						return
					end
					task.wait(5)
				end
			end
		end)
	end

	function Core.checkUpdates()
		Core.notify("Updates", "Checking for updates...", 2.5)
		task.spawn(function()
			local ok = U.check()
			if ok then
				if U.available then
					Core.notify("Updates", "An update is available. Use Reload Script.", 4, "warn")
				else
					Core.notify("Updates", "You are on the latest version.", 3, "ok")
				end
			else
				Core.notify("Updates", U.status, 4, "warn")
			end
		end)
	end

	function Core.reloadScript()
		local env, base = Core.env, Core.baseUrl
		if Core.currentModName then
			env.WorthAutoPick = Core.currentModName
		end
		env.WorthReload = true
		Core.unload()
		task.spawn(function()
			local ok, src = pcall(function()
				return game:HttpGet(base .. "loader.lua?t=" .. os.time())
			end)
			if ok and type(src) == "string" then
				local fn = loadstring(src)
				if fn then
					fn()
				end
			end
		end)
	end
end
