local NEEDS = { "Hungry", "Thirsty", "Sleepy", "Bored", "Dirty", "Sick", "Toilet" }
local ACTIVITIES = { "Camping", "Beach Party", "School", "Pizza Party", "Salon", "Pool Party", "Zoo", "Playground", "Walk", "Ride", "Mystery" }
local EGGS = { ["Cracked Egg"] = "cracked_egg", ["Pet Egg"] = "pet_egg", ["Royal Egg"] = "royal_egg" }
local EGG_NAMES = { "Cracked Egg", "Pet Egg", "Royal Egg" }
local PET_AGES = { "Newborn", "Junior", "Pre-Teen", "Teen", "Post-Teen", "Full-Grown" }
local EVENT_WORDS = { "gingerbread", "candy", "present", "snow", "advent", "christmas", "xmas", "ornament", "holiday", "mistletoe", "carrot" }

local function rows(list)
	local out = {}
	for _, n in ipairs(list) do
		out[#out + 1] = { type = "status", name = n }
	end
	return out
end

return {
	Name = "Adopt Me",

	Tabs = {
		{ Name = "OVERVIEW", Section = "Status" },
		{ Name = "PETS", Section = "Status" },
		{ Name = "EVENT", Section = "Gameplay" },
		{ Name = "FARM", Section = "Gameplay" },
		{ Name = "TOOLS", Section = "Gameplay" },
	},

	Pages = {
		OVERVIEW = {
			{ Title = "PLAYER", Icon = "◈", Sub = "Live", Rows = rows({ "Bucks", "Equipped Pet", "Pet Age", "Pet Type" }) },
			{ Title = "SESSION", Icon = "▷", Sub = "This session", Rows = {
				{ type = "info", name = "Session Time" },
				{ type = "info", name = "Bucks Gained" },
				{ type = "info", name = "Bucks / Hour" },
			} },
			{ Title = "COMPATIBILITY", Icon = "⁝", Sub = "Game API checks", Rows = rows({ "Data Module", "Router API", "Pet Data", "Ailment Data" }) },
		},
		PETS = {
			{ Title = "NEEDS", Icon = "◉", Sub = "Cross = needs attention", Rows = rows(NEEDS) },
			{ Title = "ACTIVITIES", Icon = "◆", Sub = "Cross = task active", Rows = rows(ACTIVITIES) },
		},
		EVENT = {
			{ Title = "CHRISTMAS STATUS", Icon = "◈", Sub = "Gingerbread", Rows = {
				{ type = "status", name = "Gingerbread" },
				{ type = "status", name = "Pickups Nearby" },
				{ type = "info", name = "Collected" },
				{ type = "info", name = "Collector" },
			} },
			{ Title = "GINGERBREAD", Icon = "▷", Sub = "Ice skating / minigames", Rows = {
				{ type = "toggle", name = "Auto Collect Gingerbread", key = "autoGinger" },
				{ type = "slider", name = "Collect Delay (ms)", key = "collectDelay", min = 100, max = 1500, default = 300 },
				{ type = "slider", name = "Search Radius", key = "radius", min = 100, max = 3000, default = 900 },
				{ type = "button", name = "Learn Pickup" },
				{ type = "button", name = "Collect Now" },
				{ type = "info", name = "Learned Name" },
			} },
			{ Title = "ADVENT", Icon = "◆", Sub = "Calendar", Rows = {
				{ type = "button", name = "Try Claim Advent" },
				{ type = "info", name = "Last Advent" },
			} },
		},
		FARM = {
			{ Title = "REWARDS", Icon = "◈", Sub = "Daily login", Rows = {
				{ type = "toggle", name = "Auto Claim Daily Reward", key = "autoDaily" },
				{ type = "button", name = "Claim Daily Now" },
				{ type = "info", name = "Last Daily" },
			} },
			{ Title = "EGGS", Icon = "▷", Sub = "Shop purchase", Rows = {
				{ type = "toggle", name = "Auto Buy Egg", key = "autoEgg" },
				{ type = "dropdown", name = "Egg", key = "egg", options = EGG_NAMES },
				{ type = "slider", name = "Buy Delay (s)", key = "eggDelay", min = 5, max = 120, default = 30 },
				{ type = "button", name = "Buy Egg Now" },
				{ type = "info", name = "Last Egg" },
			} },
			{ Title = "SAFETY", Icon = "◎", Sub = "Session", Rows = {
				{ type = "toggle", name = "Anti-AFK", key = "antiAfk" },
			} },
		},
		TOOLS = {
			{ Title = "DIAGNOSTICS", Icon = "⁝", Sub = "Report problems", Rows = {
				{ type = "button", name = "API Dump" },
				{ type = "button", name = "Scan Event Objects" },
				{ type = "info", name = "Dump File" },
			} },
		},
	},

	StartTab = "EVENT",

	Start = function(UI)
		local Players = game:GetService("Players")
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local Workspace = game:GetService("Workspace")
		local HttpService = game:GetService("HttpService")
		local VirtualUser = game:GetService("VirtualUser")

		local LocalPlayer = Players.LocalPlayer
		local Alive = true
		local Connections = {}
		local Threads = {}

		local CONFIG_FILE = "WorthHUB_AdoptMe.json"
		local DUMP_FILE = "WorthHUB_adoptme_dump.txt"

		local State = {
			autoDaily = false,
			autoEgg = false,
			antiAfk = true,
			autoGinger = false,
			pickupName = "",
			egg = "Cracked Egg",
			eggDelay = 30,
			collectDelay = 300,
			radius = 900,
		}

		pcall(function()
			if isfile and readfile and isfile(CONFIG_FILE) then
				local d = HttpService:JSONDecode(readfile(CONFIG_FILE))
				if type(d) == "table" then
					for k, v in pairs(State) do
						if type(d[k]) == type(v) then
							State[k] = d[k]
						end
					end
				end
			end
		end)
		if not EGGS[State.egg] then
			State.egg = "Cracked Egg"
		end

		local function SaveConfig()
			pcall(function()
				if writefile then
					writefile(CONFIG_FILE, HttpService:JSONEncode(State))
				end
			end)
		end
		UI.hooks.state = State
		UI.hooks.save = SaveConfig

		local function Spawn(fn)
			local t = task.spawn(fn)
			Threads[#Threads + 1] = t
			return t
		end
		local function Notify(title, msg, duration, kind)
			if Alive then
				pcall(UI.notify, title, msg, duration, kind)
			end
		end

		local function Fmt(n)
			if type(n) ~= "number" then
				return "?"
			end
			local s = tostring(math.floor(n))
			local formatted = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
			return (formatted:gsub("^,", ""))
		end

		local function Prettify(s)
			s = tostring(s or "")
			s = s:gsub("_", " ")
			return (s:gsub("(%a)([%w']*)", function(a, b)
				return a:upper() .. b
			end))
		end

		local function Short(v)
			local s = tostring(v)
			if #s > 34 then
				s = string.sub(s, 1, 31) .. "..."
			end
			return s
		end

		local ClientData, Router = nil, nil
		local nextResolve = 0

		local function FindModule(name)
			local ok, m = pcall(function()
				local inst = ReplicatedStorage:FindFirstChild(name, true)
				if inst and inst:IsA("ModuleScript") then
					return require(inst)
				end
				return nil
			end)
			if ok and type(m) == "table" then
				return m
			end
			return nil
		end

		local function Resolve()
			if ClientData and Router then
				return
			end
			if os.clock() < nextResolve then
				return
			end
			nextResolve = os.clock() + 5
			ClientData = ClientData or FindModule("ClientData")
			Router = Router or FindModule("RouterClient")
		end

		local function FindKey(tbl, keys, depth)
			if type(tbl) ~= "table" or depth > 3 then
				return nil
			end
			for _, k in ipairs(keys) do
				local v = tbl[k]
				if v ~= nil then
					return v
				end
			end
			for k, v in pairs(tbl) do
				if type(v) == "table" and not string.find(string.lower(tostring(k)), "inventory", 1, true) then
					local r = FindKey(v, keys, depth + 1)
					if r ~= nil then
						return r
					end
				end
			end
			return nil
		end

		local function MyData()
			Resolve()
			if not ClientData then
				return nil
			end
			local ok, d = pcall(function()
				local all = ClientData.get_data()
				return all[LocalPlayer.Name] or all[tostring(LocalPlayer.UserId)] or all[LocalPlayer.UserId]
			end)
			if ok and type(d) == "table" then
				return d
			end
			return nil
		end

		local function RemoteMatches(inst, words)
			local n = string.lower(inst.Name)
			for _, w in ipairs(words) do
				if not string.find(n, w, 1, true) then
					return false
				end
			end
			return inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction")
		end

		local function GetRemote(name, words)
			Resolve()
			if Router and type(Router.get) == "function" then
				local ok, r = pcall(Router.get, name)
				if ok and typeof(r) == "Instance" then
					return r
				end
			end
			local api = ReplicatedStorage:FindFirstChild("API")
			if api then
				local exact = api:FindFirstChild(name)
				if exact then
					return exact
				end
				if words then
					for _, c in ipairs(api:GetChildren()) do
						if RemoteMatches(c, words) then
							return c
						end
					end
				end
			end
			return nil
		end

		local function Call(name, words, ...)
			local r = GetRemote(name, words)
			if not r then
				return false, "remote not found"
			end
			local args = table.pack(...)
			if r:IsA("RemoteFunction") then
				local ok, res = pcall(function()
					return r:InvokeServer(table.unpack(args, 1, args.n))
				end)
				return ok, res, r.Name
			elseif r:IsA("RemoteEvent") then
				local ok, err = pcall(function()
					r:FireServer(table.unpack(args, 1, args.n))
				end)
				return ok, ok and "sent" or err, r.Name
			end
			return false, "unsupported remote"
		end

		local function EquippedPet(d)
			local em = d and (d.equip_manager or FindKey(d, { "equip_manager" }, 1))
			local pets = em and em.pets
			if type(pets) == "table" then
				local p = pets[1]
				if p == nil then
					local _, v = next(pets)
					p = v
				end
				if type(p) == "table" then
					return p
				end
			end
			return nil
		end

		local function AilmentKey(name)
			return (string.lower(name):gsub(" ", "_"))
		end

		local KNOWN = {}
		for _, n in ipairs(NEEDS) do
			KNOWN[AilmentKey(n)] = true
		end
		for _, n in ipairs(ACTIVITIES) do
			KNOWN[AilmentKey(n)] = true
		end

		local function PetAilments(d, pet)
			local am = d and (d.ailments_manager or FindKey(d, { "ailments_manager" }, 2))
			local all = am and am.ailments
			if type(all) ~= "table" then
				return nil
			end
			local id = pet and (pet.unique or pet.pet_unique)
			if id and type(all[id]) == "table" then
				return all[id]
			end
			for k in pairs(all) do
				if KNOWN[k] then
					return all
				end
			end
			return pet and {} or nil
		end

		local startedAt = os.clock()
		local startBucks = nil
		local gingerCache = { at = 0, value = nil }

		local function ReadGingerbread(d)
			if os.clock() - gingerCache.at < 4 then
				return gingerCache.value
			end
			gingerCache.at = os.clock()
			local v = d and FindKey(d, { "gingerbread", "gingerbread_currency", "event_currency" }, 0)
			if type(v) == "table" then
				v = v.amount or v.count or v.value
			end
			gingerCache.value = type(v) == "number" and v or nil
			return gingerCache.value
		end

		local candidates = {}
		local tried = {}
		local collected = 0
		local collectorState = "Idle"

		local function NameMatches(s)
			s = string.lower(s)
			if State.pickupName ~= "" then
				return s == string.lower(State.pickupName)
			end
			return string.find(s, "gingerbread", 1, true) ~= nil
		end

		local function InCharacter(inst)
			local m = inst:FindFirstAncestorOfClass("Model")
			while m do
				if m:FindFirstChildOfClass("Humanoid") then
					return true
				end
				m = m.Parent and m.Parent:FindFirstAncestorOfClass("Model") or nil
			end
			return false
		end

		local function Consider(inst)
			if not inst:IsA("BasePart") then
				return
			end
			if inst:IsDescendantOf(Players) or inst:IsDescendantOf(UI.gui) or InCharacter(inst) then
				return
			end
			local parent = inst.Parent
			if parent and parent:IsA("Model") and NameMatches(parent.Name) then
				candidates[parent] = true
			elseif NameMatches(inst.Name) then
				candidates[inst] = true
			end
		end

		local function PosOf(inst)
			if inst:IsA("BasePart") then
				return inst.Position
			end
			local ok, p = pcall(function()
				return inst:GetPivot().Position
			end)
			return ok and p or nil
		end

		local function PartOf(inst)
			if inst:IsA("BasePart") then
				return inst
			end
			return inst:FindFirstChildWhichIsA("BasePart", true)
		end

		local function PromptOf(inst)
			return inst:FindFirstChildWhichIsA("ProximityPrompt", true) or (inst.Parent and inst.Parent:FindFirstChildWhichIsA("ProximityPrompt"))
		end

		local function Interactive(inst)
			if State.pickupName ~= "" then
				return true
			end
			local part = PartOf(inst)
			return (part ~= nil and part:FindFirstChildWhichIsA("TouchTransmitter") ~= nil) or PromptOf(inst) ~= nil
		end

		local function Rescan()
			table.clear(candidates)
			table.clear(tried)
			Spawn(function()
				local n = 0
				for _, inst in ipairs(Workspace:GetDescendants()) do
					Consider(inst)
					n = n + 1
					if n % 4000 == 0 then
						task.wait()
					end
					if not Alive then
						return
					end
				end
			end)
		end
		Rescan()
		table.insert(Connections, Workspace.DescendantAdded:Connect(function(inst)
			if Alive then
				Consider(inst)
			end
		end))

		local function GetRoot()
			local c = LocalPlayer.Character
			return c and c:FindFirstChild("HumanoidRootPart")
		end

		local function NearbyTargets(root, includeTried)
			local list = {}
			local now = os.clock()
			for inst in pairs(candidates) do
				if not inst.Parent then
					candidates[inst] = nil
				elseif inst:IsDescendantOf(Workspace) and Interactive(inst) then
					local pos = PosOf(inst)
					if pos then
						local d = (pos - root.Position).Magnitude
						if d <= State.radius and (includeTried or not (tried[inst] and now - tried[inst] < 30)) then
							list[#list + 1] = { inst = inst, pos = pos, d = d }
						end
					end
				end
			end
			table.sort(list, function(a, b)
				return a.d < b.d
			end)
			return list
		end

		local function Touch(root, inst)
			local part = PartOf(inst)
			if firetouchinterest and part then
				pcall(function()
					firetouchinterest(root, part, 0)
					task.wait()
					firetouchinterest(root, part, 1)
				end)
			end
			local prompt = PromptOf(inst)
			if prompt and fireproximityprompt then
				pcall(fireproximityprompt, prompt)
			end
		end

		local collecting = false
		local function CollectPass(limit)
			if collecting then
				return 0
			end
			collecting = true
			local root = GetRoot()
			local gathered = 0
			if root then
				local home = root.CFrame
				local moved = false
				local targets = NearbyTargets(root, false)
				for i, t in ipairs(targets) do
					if not Alive or (limit == nil and not State.autoGinger) or i > (limit or 400) then
						break
					end
					root = GetRoot()
					if not root or not t.inst.Parent then
						break
					end
					collectorState = string.format("Collecting %d/%d", i, #targets)
					UI.infoSet("Collector", collectorState)
					local pos = PosOf(t.inst) or t.pos
					if (pos - root.Position).Magnitude > 8 then
						root.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
						root.AssemblyLinearVelocity = Vector3.zero
						moved = true
					end
					Touch(root, t.inst)
					task.wait(math.max(State.collectDelay, 50) / 1000)
					local gone = not t.inst.Parent or (t.inst:IsA("BasePart") and t.inst.Transparency >= 1)
					if gone then
						collected = collected + 1
						gathered = gathered + 1
					else
						tried[t.inst] = os.clock()
					end
				end
				root = GetRoot()
				if moved and root then
					root.CFrame = home
					root.AssemblyLinearVelocity = Vector3.zero
				end
			end
			collectorState = "Idle"
			UI.infoSet("Collector", State.autoGinger and "Waiting for pickups" or "Idle")
			collecting = false
			return gathered
		end

		Spawn(function()
			while Alive do
				if State.autoGinger then
					pcall(CollectPass, nil)
				end
				task.wait(1)
			end
		end)

		local function Learn()
			local root = GetRoot()
			if not root then
				return nil, "No character"
			end
			local params = OverlapParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = { LocalPlayer.Character }
			local parts = Workspace:GetPartBoundsInRadius(root.Position, 14, params)
			local best, bestD = nil, math.huge
			for _, part in ipairs(parts) do
				if part.Size.Magnitude < 25 and not part:IsDescendantOf(Players) and not part:IsDescendantOf(UI.gui) and not InCharacter(part) then
					local container = part
					local p = part.Parent
					if p and p:IsA("Model") and p ~= Workspace then
						container = p
					end
					local pos = PosOf(container)
					if pos then
						local d = (pos - root.Position).Magnitude
						if d < bestD then
							best, bestD = container, d
						end
					end
				end
			end
			if not best then
				return nil, "Nothing small enough near you. Stand right next to a gingerbread."
			end
			State.pickupName = best.Name
			SaveConfig()
			Rescan()
			UI.infoSet("Learned Name", best.Name .. " (" .. best.ClassName .. ")")
			print("[WorthHUB] Learned pickup: " .. best:GetFullName() .. "  class=" .. best.ClassName)
			return best, best:GetFullName()
		end

		UI.onReady[#UI.onReady + 1] = function()
			UI.infoSet("Learned Name", State.pickupName ~= "" and State.pickupName or "Not set (auto: gingerbread)")
		end

		UI.ButtonActions["Learn Pickup"] = function()
			local best, info = Learn()
			if best then
				Notify("Learned", best.Name .. "  ·  " .. best.ClassName .. ". Path printed to the console (F9).", 6, "ok")
			else
				Notify("Learn Pickup", tostring(info), 5, "warn")
			end
		end

		local function StatusLoop()
			local d = MyData()
			UI.statusSet("Data Module", ClientData ~= nil, ClientData and "Found" or "Not found")
			local api = ReplicatedStorage:FindFirstChild("API")
			UI.statusSet("Router API", Router ~= nil or api ~= nil, Router and "RouterClient" or (api and "API folder" or "Not found"))

			local bucks = d and (d.money or d.bucks)
			if type(bucks) ~= "number" and d then
				bucks = FindKey(d, { "money", "bucks" }, 1)
			end
			if type(bucks) == "number" then
				if not startBucks then
					startBucks = bucks
				end
				UI.statusSet("Bucks", true, Fmt(bucks))
				local gained = bucks - startBucks
				local hours = math.max((os.clock() - startedAt) / 3600, 1 / 3600)
				UI.infoSet("Bucks Gained", (gained >= 0 and "+" or "") .. Fmt(gained))
				UI.infoSet("Bucks / Hour", Fmt(gained / hours))
			else
				UI.statusSet("Bucks", nil, "Unknown")
			end
			local sec = math.floor(os.clock() - startedAt)
			UI.infoSet("Session Time", string.format("%02d:%02d:%02d", math.floor(sec / 3600), math.floor(sec / 60) % 60, sec % 60))

			local ginger = ReadGingerbread(d)
			UI.statusSet("Gingerbread", ginger ~= nil, ginger and Fmt(ginger) or "Not readable")
			local root = GetRoot()
			local count = 0
			if root then
				count = #NearbyTargets(root, true)
			end
			UI.statusSet("Pickups Nearby", count > 0, count > 0 and (count .. " in range") or "None found")
			UI.infoSet("Collected", tostring(collected))

			local pet = EquippedPet(d)
			UI.statusSet("Pet Data", pet ~= nil, pet and "Readable" or "No pet equipped / unreadable")
			if pet then
				local kind = pet.kind or pet.id or "?"
				local props = type(pet.properties) == "table" and pet.properties or {}
				local tags = {}
				if props.mega_neon then
					tags[#tags + 1] = "Mega Neon"
				elseif props.neon then
					tags[#tags + 1] = "Neon"
				end
				if props.flyable then
					tags[#tags + 1] = "F"
				end
				if props.rideable then
					tags[#tags + 1] = "R"
				end
				UI.statusSet("Equipped Pet", true, Prettify(kind))
				UI.statusSet("Pet Age", type(props.age) == "number", type(props.age) == "number" and (PET_AGES[props.age] or ("Age " .. props.age)) or "Unknown")
				UI.statusSet("Pet Type", true, #tags > 0 and table.concat(tags, " · ") or "Normal")
			else
				UI.statusSet("Equipped Pet", false, "None")
				UI.statusSet("Pet Age", nil, "-")
				UI.statusSet("Pet Type", nil, "-")
			end

			local ail = PetAilments(d, pet)
			UI.statusSet("Ailment Data", ail ~= nil, ail ~= nil and "Readable" or "Not readable")
			local function setAilment(name)
				if ail == nil then
					UI.statusSet(name, nil, "Unknown")
				elseif ail[AilmentKey(name)] ~= nil then
					UI.statusSet(name, false, "Active")
				else
					UI.statusSet(name, true, "OK")
				end
			end
			for _, n in ipairs(NEEDS) do
				setAilment(n)
			end
			for _, n in ipairs(ACTIVITIES) do
				setAilment(n)
			end
		end

		Spawn(function()
			while Alive do
				local ok, err = pcall(StatusLoop)
				if not ok then
					warn("[WorthHUB] status error: " .. tostring(err))
				end
				task.wait(1)
			end
		end)

		local nextDaily, nextEgg = 0, 0

		local function Report(row, ok, res, remoteName)
			local text = (ok and "Sent: " or "Failed: ") .. Short(res)
			if remoteName then
				text = text .. " [" .. Short(remoteName) .. "]"
			end
			UI.infoSet(row, text)
		end

		local function ClaimDaily()
			local ok, res, rn = Call("DailyLoginAPI/ClaimDailyReward", { "daily", "claim" })
			Report("Last Daily", ok, res, rn)
			return ok
		end

		local function ClaimAdvent()
			local ok, res, rn = Call("AdventAPI/ClaimDoor", { "advent" })
			Report("Last Advent", ok, res, rn)
			return ok
		end

		local function BuyEgg()
			local ok, res, rn = Call("ShopAPI/BuyItem", { "shop", "buy" }, "pets", EGGS[State.egg], { buy_count = 1 })
			Report("Last Egg", ok, res, rn)
			return ok
		end

		Spawn(function()
			while Alive do
				local now = os.clock()
				if State.autoDaily and now >= nextDaily then
					nextDaily = now + 1800
					pcall(ClaimDaily)
				end
				if State.autoEgg and now >= nextEgg then
					nextEgg = now + math.max(State.eggDelay, 5)
					pcall(BuyEgg)
				end
				task.wait(1)
			end
		end)

		UI.ButtonActions["Claim Daily Now"] = function()
			local ok = ClaimDaily()
			Notify("Daily Reward", ok and "Request sent. Check the Last Daily row." or "Request failed. Run API Dump.", 4, ok and "ok" or "warn")
		end
		UI.ButtonActions["Try Claim Advent"] = function()
			local ok = ClaimAdvent()
			Notify("Advent", ok and "Request sent. Check the Last Advent row." or "Request failed. Run API Dump.", 4, ok and "ok" or "warn")
		end
		UI.ButtonActions["Buy Egg Now"] = function()
			local ok = BuyEgg()
			Notify("Buy Egg", ok and "Request sent. Check the Last Egg row." or "Request failed. Run API Dump.", 4, ok and "ok" or "warn")
		end
		UI.ButtonActions["Collect Now"] = function()
			task.spawn(function()
				local n = CollectPass(400)
				Notify("Gingerbread", n > 0 and (n .. " pickups collected.") or "No collectable pickups found. Run Scan Event Objects.", 4, n > 0 and "ok" or "warn")
			end)
		end

		table.insert(Connections, LocalPlayer.Idled:Connect(function()
			if Alive and State.antiAfk then
				pcall(function()
					VirtualUser:CaptureController()
					VirtualUser:ClickButton2(Vector2.new(0, 0))
				end)
			end
		end))

		local function KeyLines(tbl, depth, prefix, out)
			if depth > 3 or #out > 500 then
				return
			end
			local keys = {}
			for k in pairs(tbl) do
				keys[#keys + 1] = tostring(k)
			end
			table.sort(keys)
			for _, k in ipairs(keys) do
				local v = tbl[k]
				if v == nil then
					v = tbl[tonumber(k)]
				end
				local t = typeof(v)
				if t == "table" then
					local n = 0
					for _ in pairs(v) do
						n = n + 1
					end
					out[#out + 1] = string.format("%s%s (table, %d)", prefix, k, n)
					if n <= 60 then
						KeyLines(v, depth + 1, prefix .. "  ", out)
					end
				else
					out[#out + 1] = string.format("%s%s (%s)", prefix, k, t)
				end
			end
		end

		local function EventLines(out)
			local found, n = 0, 0
			for _, inst in ipairs(Workspace:GetDescendants()) do
				n = n + 1
				if n % 4000 == 0 then
					task.wait()
				end
				if (inst:IsA("BasePart") or inst:IsA("Model")) and not inst:IsDescendantOf(Players) and not inst:IsDescendantOf(UI.gui) then
					local lname = string.lower(inst.Name)
					for _, w in ipairs(EVENT_WORDS) do
						if string.find(lname, w, 1, true) then
							local touch = inst:IsA("BasePart") and inst:FindFirstChildWhichIsA("TouchTransmitter") ~= nil
							local prompt = inst:FindFirstChildWhichIsA("ProximityPrompt", true) ~= nil
							out[#out + 1] = string.format("%s  %s  touch=%s prompt=%s", inst.ClassName, inst:GetFullName(), tostring(touch), tostring(prompt))
							found = found + 1
							break
						end
					end
					if found >= 250 then
						break
					end
				end
			end
		end

		local function Finish(text, label)
			print(text)
			local saved = false
			pcall(function()
				if writefile then
					writefile(DUMP_FILE, text)
					saved = true
				end
			end)
			pcall(function()
				if setclipboard then
					setclipboard(text)
				end
			end)
			UI.infoSet("Dump File", saved and DUMP_FILE or "Console only")
			Notify(label, "Printed to the console (F9)" .. (saved and ", saved to a file" or "") .. " and copied to the clipboard.", 6, "ok")
		end

		UI.ButtonActions["Scan Event Objects"] = function()
			task.spawn(function()
				local out = { "== WorthHUB Adopt Me event scan ==", "PlaceId " .. tostring(game.PlaceId), "" }
				EventLines(out)
				Finish(table.concat(out, "\n"), "Event Scan")
			end)
		end

		UI.ButtonActions["API Dump"] = function()
			task.spawn(function()
				local out = {}
				out[#out + 1] = "== WorthHUB Adopt Me dump =="
				out[#out + 1] = "PlaceId " .. tostring(game.PlaceId) .. "  GameId " .. tostring(game.GameId)
				nextResolve = 0
				Resolve()
				out[#out + 1] = "ClientData: " .. tostring(ClientData ~= nil) .. "  RouterClient: " .. tostring(Router ~= nil)
				out[#out + 1] = ""
				out[#out + 1] = "-- ReplicatedStorage.API --"
				local api = ReplicatedStorage:FindFirstChild("API")
				if api then
					local names = {}
					for _, c in ipairs(api:GetChildren()) do
						names[#names + 1] = c.ClassName .. "  " .. c.Name
					end
					table.sort(names)
					for i, n in ipairs(names) do
						if i <= 700 then
							out[#out + 1] = n
						end
					end
				else
					out[#out + 1] = "(no API folder)"
				end
				out[#out + 1] = ""
				out[#out + 1] = "-- My data keys --"
				local d = MyData()
				if d then
					KeyLines(d, 0, "", out)
				else
					out[#out + 1] = "(not readable)"
				end
				out[#out + 1] = ""
				out[#out + 1] = "-- Event objects --"
				EventLines(out)
				Finish(table.concat(out, "\n"), "API Dump")
			end)
		end

		return function()
			Alive = false
			SaveConfig()
			for _, c in ipairs(Connections) do
				pcall(function()
					c:Disconnect()
				end)
			end
			for _, t in ipairs(Threads) do
				pcall(task.cancel, t)
			end
		end
	end,
}
