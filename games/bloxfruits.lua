local LISTS = {
	weapon = { "Melee", "Sword", "Blox Fruit", "Gun" },
	raid = { "Flame", "Ice", "Quake", "Light", "Dark", "Spider", "Rumble", "Magma", "Buddha", "Sand", "Phoenix", "Dough" },
	stat = { "Melee", "Defense", "Sword", "Gun", "Demon Fruit" },
	heading = { "Current Heading", "North", "South", "East", "West" },
}

local BOSS_LISTS = {
	[1] = {
		"Saber Expert", "The Saw", "Greybeard", "Gorilla King", "Bobby", "Yeti", "Mob Leader", "Vice Admiral",
		"Warden", "Chief Warden", "Swan", "Magma Admiral", "Fishman Lord", "Wysper", "Thunder God", "Cyborg",
	},
	[2] = {
		"Diamond", "Jeremy", "Fajita", "Don Swan", "Smoke Admiral",
		"Awakened Ice Admiral", "Tide Keeper", "Darkbeard", "Order",
	},
	[3] = {
		"Stone", "Island Empress", "Kilo Admiral", "Captain Elephant", "Beautiful Pirate",
		"Cake Queen", "Longma", "Soul Reaper", "rip_indra",
	},
}

local SEA_NAMES = { [1] = {}, [2] = {}, [3] = {} }
local COMMON = { "Fruit On Map", "Chests On Map", "Full Moon", "Night Time", "Fruit Dealer" }
local ALWAYS = { "Bosses Alive", "Events Active", "Raid State", "Melee Equipped" }

local function rows(sea, list, from, to)
	local out = {}
	for i = from or 1, to or #list do
		local n = list[i]
		if sea then table.insert(SEA_NAMES[sea], n) end
		out[#out + 1] = { type = "status", name = n }
	end
	return out
end

local Module
Module = {
	Name = "Blox Fruits",

	Tabs = {
		{ Name = "STATUS", Section = "Status" },
		{ Name = "FARM", Section = "Gameplay" },
		{ Name = "EVENTS", Section = "Gameplay" },
		{ Name = "ISLANDS", Section = "Gameplay" },
		{ Name = "PLAYER", Section = "Gameplay" },
	},

	Pages = {
		OVERVIEW = {
			{ Title = "LIVE STATUS", Icon = "◈", Sub = "Blox Fruits", Rows = {
				{ type = "info", name = "Sea" },
				{ type = "info", name = "Location" },
				{ type = "info", name = "Level" },
				{ type = "info", name = "Beli" },
				{ type = "info", name = "Fragments" },
				{ type = "info", name = "Task" },
			} },
			{ Title = "WORLD STATUS", Icon = "◉", Sub = "Time / Spawns", Rows = {
				{ type = "info", name = "Time" },
				{ type = "info", name = "Next Spawn" },
				{ type = "info", name = "Fruit" },
				{ type = "info", name = "Mirage" },
				{ type = "info", name = "Boat" },
				{ type = "info", name = "Moon" },
				{ type = "info", name = "Fruit Dealer" },
			} },
		},
		["SEA 1"] = {
			{ Title = "BOSSES I", Icon = "◎", Sub = "Sea 1", Rows = rows(1, BOSS_LISTS[1], 1, 8) },
			{ Title = "BOSSES II", Icon = "◎", Sub = "Sea 1", Rows = rows(1, BOSS_LISTS[1], 9, 16) },
			{ Title = "PROGRESS", Icon = "▷", Sub = "Sea unlocks", Rows = rows(1, { "Second Sea Unlocked", "Third Sea Unlocked" }) },
			{ Title = "WORLD", Icon = "◉", Sub = "Live checks", Rows = rows(nil, COMMON) },
		},
		["SEA 2"] = {
			{ Title = "BOSSES I", Icon = "◎", Sub = "Sea 2", Rows = rows(2, BOSS_LISTS[2], 1, 5) },
			{ Title = "BOSSES II", Icon = "◎", Sub = "Sea 2", Rows = rows(2, BOSS_LISTS[2], 6, 9) },
			{ Title = "CURSED SHIP", Icon = "◆", Sub = "Boss + window", Rows = rows(2, { "Cursed Captain", "Cursed Ship", "Spawn Window" }) },
			{ Title = "RAID", Icon = "▷", Sub = "Lab / Chip", Rows = rows(2, { "Raid Lab Loaded", "Raid Active", "Raid Chip Owned", "Fragments" }) },
			{ Title = "ITEMS", Icon = "◈", Sub = "Inventory", Rows = rows(2, { "Fist of Darkness" }) },
			{ Title = "WORLD", Icon = "◉", Sub = "Live checks", Rows = rows(nil, COMMON) },
		},
		["SEA 3"] = {
			{ Title = "BOSSES I", Icon = "◎", Sub = "Sea 3", Rows = rows(3, BOSS_LISTS[3], 1, 5) },
			{ Title = "BOSSES II", Icon = "◎", Sub = "Sea 3", Rows = rows(3, BOSS_LISTS[3], 6, 9) },
			{ Title = "CAKE PRINCE", Icon = "◆", Sub = "Dough King path", Rows = rows(3, { "Cake Prince Kills Left", "Cake Prince Spawned", "Dough King Spawned", "Sweet Chalice" }) },
			{ Title = "ELITE HUNTER", Icon = "▷", Sub = "Quest + bosses", Rows = rows(3, { "Elite Boss Spawned", "Elite Quest Active", "Elite Defeated" }) },
			{ Title = "EVENTS", Icon = "◉", Sub = "Islands / Sea", Rows = rows(3, { "Mirage Island", "Blue Gear", "Prehistoric Island", "Kitsune Island", "Sea Beast", "Terrorshark" }) },
			{ Title = "RAID", Icon = "▷", Sub = "Lab / Chip", Rows = rows(3, { "Raid Lab Loaded", "Raid Active", "Raid Chip Owned", "Fragments" }) },
			{ Title = "WORLD", Icon = "◉", Sub = "Live checks", Rows = rows(nil, COMMON) },
		},
		FARM = {
			{ Title = "CURSED CAPTAIN", Icon = "◎", Sub = "Sea 2 boss", Rows = {
				{ type = "toggle", name = "Cursed Captain Farm", key = "autoBossFarm", req = { 2 } },
				{ type = "button", name = "Tween Ghost Ship", req = { 2 } },
				{ type = "button", name = "Exit Cursed Ship", req = { 2 } },
			} },
			{ Title = "COMBAT", Icon = "◉", Sub = "Aura / Safety", Rows = {
				{ type = "toggle", name = "Fast Aura", key = "killAura" },
				{ type = "status", name = "Melee Equipped" },
				{ type = "toggle", name = "Auto Skills", key = "autoSkills" },
				{ type = "slider", name = "Skill Delay (ms)", key = "skillDelay", min = 300, max = 3000, default = 1200 },
				{ type = "slider", name = "Aura Range", key = "auraRange", min = 30, max = 300, default = 55 },
				{ type = "slider", name = "Attack Delay (ms)", key = "attackDelay", min = 20, max = 200, default = 60 },
				{ type = "toggle", name = "Bring Mobs", key = "bringMobs" },
				{ type = "toggle", name = "Safe Mode (low HP)", key = "safeMode" },
			} },
			{ Title = "AUTO FARM", Icon = "▷", Sub = "Level / Boss / Chest", Rows = {
				{ type = "toggle", name = "Auto Farm Level", key = "autoLevel" },
				{ type = "toggle", name = "Boss Hunter", key = "bossHunter" },
				{ type = "toggle", name = "Auto Elite Hunter", key = "autoElite", req = { 3 } },
				{ type = "toggle", name = "Auto Chest", key = "autoChest" },
				{ type = "toggle", name = "Auto Stats", key = "autoStats" },
				{ type = "dropdown", name = "Stat Type", key = "statType", options = LISTS.stat },
			} },
		},
		EVENTS = {
			{ Title = "RAID", Icon = "◆", Sub = "Chip / Start / Farm", Rows = {
				{ type = "toggle", name = "Auto Raid", key = "autoRaid", req = { 2, 3 } },
				{ type = "dropdown", name = "Raid Chip", key = "raidChip", options = LISTS.raid, req = { 2, 3 } },
				{ type = "toggle", name = "Instant Kill", key = "instantKill", req = { 2, 3 } },
				{ type = "toggle", name = "Auto Awaken", key = "autoAwaken", req = { 2, 3 } },
				{ type = "button", name = "Start Raid Now", req = { 2, 3 } },
				{ type = "button", name = "Buy Raid Chip", req = { 2, 3 } },
				{ type = "button", name = "Tween Raid Lab", req = { 2, 3 } },
			} },
			{ Title = "RAID STATUS", Icon = "◈", Sub = "Live", Rows = {
				{ type = "info", name = "Raid" },
				{ type = "info", name = "Raid Island" },
				{ type = "info", name = "Mobs Left" },
				{ type = "info", name = "Chip" },
			} },
			{ Title = "MIRAGE", Icon = "◉", Sub = "Auto boat + finder", Rows = {
				{ type = "toggle", name = "Mirage Finder", key = "mirageFinder", req = { 3 } },
				{ type = "slider", name = "Sail Speed", key = "sailSpeed", min = 100, max = 400, default = 200, req = { 3 } },
				{ type = "dropdown", name = "Sail Heading", key = "sailHeading", options = LISTS.heading, req = { 3 } },
				{ type = "slider", name = "Turn After (studs)", key = "sailTurn", min = 3000, max = 30000, default = 12000, req = { 3 } },
				{ type = "button", name = "Buy Best Boat", req = { 3 } },
				{ type = "button", name = "Tween Tiki Outpost", req = { 3 } },
				{ type = "button", name = "Tween Mirage Island", req = { 3 } },
				{ type = "button", name = "Tween Blue Gear", req = { 3 } },
			} },
		},
		ISLANDS = {
			{ Title = "ISLAND TELEPORT", Icon = "✲", Sub = "Tween to any island", Rows = {
				{ type = "dropdown", name = "Island", key = "island", options = { "(none)" } },
				{ type = "button", name = "Tween To Island" },
				{ type = "button", name = "Print Islands" },
				{ type = "button", name = "Tween Nearest Fruit" },
				{ type = "button", name = "Tween Fruit Dealer" },
				{ type = "button", name = "Tween Cafe" },
				{ type = "button", name = "Stop Tween" },
			} },
			{ Title = "SEA & SERVER", Icon = "◆", Sub = "Hop / Sea / Speed", Rows = {
				{ type = "toggle", name = "Auto Hop", key = "autoHop" },
				{ type = "button", name = "Hop Now" },
				{ type = "slider", name = "Travel Speed", key = "travelSpeed", min = 100, max = 400, default = 250 },
				{ type = "button", name = "Travel Sea 1" },
				{ type = "button", name = "Travel Sea 2" },
				{ type = "button", name = "Travel Sea 3" },
			} },
		},
		PLAYER = {
			{ Title = "PLAYER & ESP", Icon = "℗", Sub = "Haki / Energy / ESP", Rows = {
				{ type = "toggle", name = "Auto Buso", key = "autoBuso" },
				{ type = "toggle", name = "Infinite Energy", key = "infEnergy" },
				{ type = "toggle", name = "Walk on Water", key = "walkWater" },
				{ type = "toggle", name = "Auto Store Fruit", key = "autoStore" },
				{ type = "toggle", name = "Auto Random Fruit", key = "autoRandomFruit" },
				{ type = "toggle", name = "Fruit ESP", key = "fruitEsp" },
				{ type = "toggle", name = "Chest ESP", key = "chestEsp" },
				{ type = "toggle", name = "Boss ESP", key = "bossEsp" },
				{ type = "button", name = "Buy Random Fruit" },
			} },
		},
	},

	Start = function(UI)
		local Players = game:GetService("Players")
		local Lighting = game:GetService("Lighting")
		local Workspace = game:GetService("Workspace")
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local TweenService = game:GetService("TweenService")
		local GuiService = game:GetService("GuiService")
		local RunService = game:GetService("RunService")
		local HttpService = game:GetService("HttpService")
		local TeleportService = game:GetService("TeleportService")
		local VirtualUser = game:GetService("VirtualUser")

		local LocalPlayer = Players.LocalPlayer
		local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
		local env = UI.env
		local ScreenGui = UI.gui

		local CONFIG_FILE = "CursedCaptainTracker_Config.json"
		local VISITED_FILE = "CursedCaptainTracker_Visited.json"
		local LOADER_URL = "https://raw.githubusercontent.com/x02l/WorthHub/main/loader.lua"

		local AUTO_TEAM = "Pirates"

		local CURSED_SHIP_DOOR_CFRAME = CFrame.new(-6518.5, 83.5, -122.8)
		local CAFE_CFRAME = CFrame.new(-380.4, 73.1, 297.2)

		local AUTO_HOP_WAIT_SECONDS = 3
		local STARTUP_GRACE = 3
		local HOP_RETRY_COOLDOWN = 4
		local JOIN_WAIT = 1.5
		local VISITED_TTL = 1800

		local TWEEN_SPEED = 250
		local KILL_AURA_RANGE = 55
		local FAST_ATTACK_INTERVAL = 0.06
		local MAX_AURA_TARGETS = 60
		local BOSS_HOVER_HEIGHT = 27
		local BOSS_LOCK_RANGE = 80
		local BOSS_AURA_RANGE = 90
		local MOB_HOVER_HEIGHT = 20
		local HOVER_LOCK_RANGE = 70
		local MIRAGE_HOVER = 250

		local SHIP_INTERIOR_POS = Vector3.new(923.2, 126.9, 32852.8)
		local SHIP_INTERIOR_RADIUS = 1500
		local RS_ONLY_GRACE = 40

		local WEAPON_TYPES = LISTS.weapon
		local RAID_CHIPS = LISTS.raid
		local STAT_TYPES = LISTS.stat

		local BOSS_NAMES = {
			"Saber Expert", "The Saw", "Greybeard", "Gorilla King", "Bobby", "Yeti", "Mob Leader", "Vice Admiral",
			"Warden", "Chief Warden", "Swan", "Magma Admiral", "Fishman Lord", "Wysper", "Thunder God", "Cyborg",
			"Diamond", "Jeremy", "Fajita", "Don Swan", "Smoke Admiral", "Awakened Ice Admiral", "Tide Keeper", "Darkbeard",
			"Stone", "Island Empress", "Kilo Admiral", "Captain Elephant", "Beautiful Pirate", "Cake Queen", "Longma", "Soul Reaper",
			"Deandre", "Diablo", "Urban",
		}

		local SEA_BY_PLACE = {
			[2753915549] = 1, [85211729168715] = 1,
			[4442272183] = 2, [79091703265657] = 2,
			[7449423635] = 3, [100117331123089] = 3,
		}
		local CurrentSea = SEA_BY_PLACE[game.PlaceId] or 0

		if type(env.CursedCaptainShutdown) == "function" then
			pcall(env.CursedCaptainShutdown)
		end

		local function SafeRead(path)
			if type(isfile) ~= "function" or type(readfile) ~= "function" then
				return nil
			end
			local ok, exists = pcall(isfile, path)
			if not (ok and exists) then
				return nil
			end
			local ok2, raw = pcall(readfile, path)
			if ok2 and type(raw) == "string" and #raw > 0 then
				return raw
			end
			return nil
		end

		local function SafeWrite(path, data)
			if type(writefile) == "function" then
				pcall(writefile, path, data)
			end
		end

		local function ReadJson(path)
			local raw = SafeRead(path)
			if not raw then
				return nil
			end
			local ok, decoded = pcall(function()
				return HttpService:JSONDecode(raw)
			end)
			if ok and type(decoded) == "table" then
				return decoded
			end
			return nil
		end

		local function WriteJson(path, tbl)
			local ok, encoded = pcall(function()
				return HttpService:JSONEncode(tbl)
			end)
			if ok then
				SafeWrite(path, encoded)
			end
		end

		local State = {
			autoBossFarm = true,
			killAura = true,
			autoTween = true,
			autoHop = true,
			autoLevel = false,
			bossHunter = false,
			autoRaid = false,
			mirageFinder = false,
			autoStats = false,
			autoBuso = true,
			antiAfk = true,
			bringMobs = true,
			instantKill = true,
			autoAwaken = false,
			autoRandomFruit = false,
			autoSkills = false,
			bossEsp = false,
			skillDelay = 1200,
			auraRange = KILL_AURA_RANGE,
			attackDelay = 60,
			travelSpeed = TWEEN_SPEED,
			sailSpeed = 200,
			sailTurn = 12000,
			island = "",
			sailHeading = "Current Heading",
			autoChest = false,
			autoElite = false,
			autoStore = false,
			infEnergy = false,
			walkWater = false,
			safeMode = false,
			fruitEsp = false,
			chestEsp = false,
			weapon = "Melee",
			raidChip = "Flame",
			statType = "Melee",
		}
		local BOOL_KEYS = {
			"autoBossFarm", "killAura", "autoTween", "autoHop", "autoLevel", "bossHunter",
			"autoRaid", "mirageFinder", "autoStats", "autoBuso", "antiAfk", "bringMobs", "instantKill", "autoAwaken", "autoRandomFruit", "autoSkills", "bossEsp", "autoChest",
			"autoElite", "autoStore", "infEnergy", "walkWater", "safeMode", "fruitEsp", "chestEsp",
		}
		local LearnedShipPos = nil

		do
			local d = ReadJson(CONFIG_FILE)
			if d then
				for _, k in ipairs(BOOL_KEYS) do
					if type(d[k]) == "boolean" then
						State[k] = d[k]
					end
				end
				if table.find(WEAPON_TYPES, d.weapon) then
					State.weapon = d.weapon
				end
				if table.find(RAID_CHIPS, d.raidChip) then
					State.raidChip = d.raidChip
				end
				if table.find(STAT_TYPES, d.statType) then
					State.statType = d.statType
				end
				for _, k in ipairs({ "auraRange", "attackDelay", "travelSpeed", "sailSpeed", "sailTurn", "skillDelay" }) do
					if type(d[k]) == "number" then
						State[k] = d[k]
					end
				end
				if type(d.island) == "string" then
					State.island = d.island
				end
				if table.find(LISTS.heading, d.sailHeading) then
					State.sailHeading = d.sailHeading
				end
				if type(d.shipPos) == "table" and type(d.shipPos[1]) == "number" and type(d.shipPos[2]) == "number" and type(d.shipPos[3]) == "number" then
					LearnedShipPos = Vector3.new(d.shipPos[1], d.shipPos[2], d.shipPos[3])
				end
			end
		end

		local function SaveConfig()
			local payload = {}
			for k, v in pairs(State) do
				payload[k] = v
			end
			if LearnedShipPos then
				payload.shipPos = { LearnedShipPos.X, LearnedShipPos.Y, LearnedShipPos.Z }
			end
			WriteJson(CONFIG_FILE, payload)
		end

		local Alive = true
		local Connections = {}
		local Threads = {}
		env.CursedCaptainTrackerActive = true

		local Shared = {
			bossHere = false, fruitBusy = false, extraBusy = false, extraStatus = "", hunterBoss = nil,
			bring = nil, instant = false, levelReset = false, safe = false,
		}
		local Loc = { sea = CurrentSea, inShip = false, inRaid = false, raidExists = false, raidIsland = 0, mirage = nil, name = "..." }
		local Hover = { part = nil, height = 0, expires = 0 }
		local RaidAPI = { state = { active = false, mobsLeft = 0, island = 0 } }
		local MirageAPI = {}
		local MoonAPI = {}

		local function Track(conn)
			table.insert(Connections, conn)
			return conn
		end

		local function Spawn(fn)
			local t = task.spawn(fn)
			table.insert(Threads, t)
			return t
		end

		local function Notify(title, msg, duration)
			if not Alive then
				return
			end
			pcall(UI.notify, title, msg, duration)
		end

		local function ClearError()
			pcall(function()
				GuiService:ClearError()
			end)
		end

		local function GetCharacter()
			local char = LocalPlayer.Character
			if not char then
				return nil
			end
			local hrp = char:FindFirstChild("HumanoidRootPart")
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hrp and hum and hum.Health > 0 then
				return char, hrp, hum
			end
			return nil
		end

		local function TouchPart(hrp, part)
			if type(firetouchinterest) ~= "function" or not hrp or not part then
				return
			end
			pcall(function()
				firetouchinterest(hrp, part, 0)
				task.wait()
				firetouchinterest(hrp, part, 1)
			end)
		end

		local function CommF()
			local remotes = ReplicatedStorage:FindFirstChild("Remotes")
			return remotes and remotes:FindFirstChild("CommF_")
		end

		local function Invoke(...)
			local r = CommF()
			if not r then
				return false, nil
			end
			local args = table.pack(...)
			local ok, res = pcall(function()
				return r:InvokeServer(table.unpack(args, 1, args.n))
			end)
			return ok, res
		end

		local function GetData(name)
			local d = LocalPlayer:FindFirstChild("Data")
			local v = d and d:FindFirstChild(name)
			if v and v:IsA("ValueBase") then
				return v.Value
			end
			return nil
		end

		local function Fmt(n)
			if type(n) ~= "number" then
				return "?"
			end
			local s = tostring(math.floor(n))
			local formatted = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
			return (formatted:gsub("^,", ""))
		end

		local noclipUntil = 0
		local collisionOff = false
		local savedCollide = {}

		local function ApplyNoclip(on)
			if on then
				local char = LocalPlayer.Character
				if not char then
					return
				end
				for _, part in ipairs(char:GetDescendants()) do
					if part:IsA("BasePart") then
						if savedCollide[part] == nil then
							savedCollide[part] = part.CanCollide
						end
						part.CanCollide = false
					end
				end
				collisionOff = true
			elseif collisionOff then
				for part, was in pairs(savedCollide) do
					if part.Parent then
						part.CanCollide = was
					end
				end
				table.clear(savedCollide)
				collisionOff = false
			end
		end

		local function RequestNoclip(seconds)
			noclipUntil = math.max(noclipUntil, os.clock() + (seconds or 0.3))
		end

		local activeMoveTween = nil
		local activeTweenRef = nil
		local activeTargetPos = nil

		local function StopMoveTween()
			if activeMoveTween then
				pcall(function()
					activeMoveTween:Cancel()
				end)
			end
			activeMoveTween = nil
			activeTweenRef = nil
			activeTargetPos = nil
		end

		local function IsManualTweenActive()
			return activeMoveTween ~= nil and (activeTweenRef == "GhostShip" or activeTweenRef == "Cafe" or activeTweenRef == "Mirage"
				or activeTweenRef == "Island" or activeTweenRef == "Tiki")
		end

		local function TweenToCFrame(targetCFrame, refKey)
			if not Alive or typeof(targetCFrame) ~= "CFrame" then
				return
			end

			local _, hrp = GetCharacter()
			if not hrp then
				StopMoveTween()
				return
			end

			local distance = (hrp.Position - targetCFrame.Position).Magnitude
			if distance <= 4 then
				StopMoveTween()
				return
			end

			if activeMoveTween and activeTweenRef == refKey and activeTargetPos then
				if (activeTargetPos - targetCFrame.Position).Magnitude <= 3 then
					return
				end
			end

			StopMoveTween()

			local duration = math.clamp(distance / math.max(State.travelSpeed or TWEEN_SPEED, 50), 0.12, 60)
			activeTweenRef = refKey
			activeTargetPos = targetCFrame.Position

			local tween = TweenService:Create(
				hrp,
				TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
				{ CFrame = targetCFrame }
			)
			activeMoveTween = tween

			tween.Completed:Connect(function()
				if activeMoveTween == tween then
					activeMoveTween = nil
					activeTweenRef = nil
					activeTargetPos = nil
				end
			end)

			tween:Play()
		end

		Track(RunService.Stepped:Connect(function()
			if not Alive then
				return
			end
			if activeMoveTween ~= nil or os.clock() < noclipUntil then
				ApplyNoclip(true)
				local _, hrp = GetCharacter()
				if hrp then
					hrp.AssemblyLinearVelocity = Vector3.zero
					hrp.AssemblyAngularVelocity = Vector3.zero
				end
			else
				ApplyNoclip(false)
			end
		end))

		Track(LocalPlayer.CharacterAdded:Connect(function()
			table.clear(savedCollide)
			collisionOff = false
			activeMoveTween = nil
			activeTweenRef = nil
			activeTargetPos = nil
		end))

		Track(RunService.Heartbeat:Connect(function()
			if not Alive then
				return
			end
			local part = Hover.part
			if not part or not part.Parent or os.clock() > Hover.expires then
				return
			end
			local _, hrp = GetCharacter()
			if not hrp then
				return
			end
			if (part.Position - hrp.Position).Magnitude <= HOVER_LOCK_RANGE then
				if activeMoveTween then
					StopMoveTween()
				end
				RequestNoclip(0.3)
				hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, Hover.height, 0)) * (hrp.CFrame - hrp.CFrame.Position)
				hrp.AssemblyLinearVelocity = Vector3.zero
			end
		end))

		local function SetHover(part, height)
			Hover.part = part
			Hover.height = height
			Hover.expires = os.clock() + 0.8
		end

		local bossCache, bossCacheAt = nil, 0

		local function BossStillValid(m)
			if not m or not m.Parent then
				return false
			end
			local h = m:FindFirstChildOfClass("Humanoid")
			return (not h) or h.Health > 0
		end

		local function FindCursedCaptainModel()
			local now = os.clock()
			if now - bossCacheAt < 0.25 and (bossCache == nil or BossStillValid(bossCache)) then
				return bossCache
			end
			bossCacheAt = now
			bossCache = nil

			local enemies = Workspace:FindFirstChild("Enemies")
			if enemies then
				for _, m in ipairs(enemies:GetChildren()) do
					if m:IsA("Model") and string.find(string.lower(m.Name), "cursed captain", 1, true) and BossStillValid(m) then
						bossCache = m
						break
					end
				end
			end
			return bossCache
		end

		local function GetBossHeadPart(bossModel)
			if not bossModel then
				return nil
			end
			local head = bossModel:FindFirstChild("Head")
			if head and head:IsA("BasePart") then
				return head
			end
			return bossModel:FindFirstChild("HumanoidRootPart") or bossModel:FindFirstChildWhichIsA("BasePart", true)
		end

		local function GetEnemyPart(mob)
			return mob:FindFirstChild("Head")
				or mob:FindFirstChild("HumanoidRootPart")
				or mob:FindFirstChild("UpperTorso")
				or mob:FindFirstChild("Torso")
		end

		local function GetLocations()
			local wo = Workspace:FindFirstChild("_WorldOrigin")
			return wo and wo:FindFirstChild("Locations")
		end

		local function PartPos(obj)
			if not obj then
				return nil
			end
			if obj:IsA("BasePart") then
				return obj.Position
			end
			if obj:IsA("Model") then
				local ok, p = pcall(function()
					return obj:GetPivot().Position
				end)
				if ok then
					return p
				end
			end
			local bp = obj:FindFirstChildWhichIsA("BasePart", true)
			return bp and bp.Position
		end

		local function HighestRaidIsland()
			local locs = GetLocations()
			if not locs then
				return nil, nil
			end
			for i = 5, 1, -1 do
				local isl = locs:FindFirstChild("Island " .. i)
				if isl then
					return i, isl
				end
			end
			return nil, nil
		end

		local doorCache, doorCacheAt = nil, 0

		local function GetGhostShipDoor()
			if doorCache and doorCache.part and doorCache.part.Parent and os.clock() - doorCacheAt < 10 then
				return doorCache.part, doorCache.cf
			end

			local mapFolder = Workspace:FindFirstChild("Map")
			if mapFolder then
				for _, child in ipairs(mapFolder:GetChildren()) do
					local lowerName = string.lower(child.Name)
					if (string.find(lowerName, "ghostship", 1, true) or string.find(lowerName, "cursed", 1, true))
						and not string.find(lowerName, "interior", 1, true)
					then
						for _, desc in ipairs(child:GetDescendants()) do
							if desc:IsA("BasePart") then
								local dName = string.lower(desc.Name)
								if desc:FindFirstChildOfClass("TouchTransmitter")
									or string.find(dName, "door", 1, true)
									or string.find(dName, "entrance", 1, true)
									or string.find(dName, "teleport", 1, true)
								then
									doorCache = { part = desc, cf = desc.CFrame }
									doorCacheAt = os.clock()
									return desc, desc.CFrame
								end
							end
						end
					end
				end
			end
			return nil, CURSED_SHIP_DOOR_CFRAME
		end

		local doorTouch = nil
		local function TouchDoor(hrp, doorPart)
			doorTouch = { at = os.clock(), from = hrp.Position }
			TouchPart(hrp, doorPart)
		end

		local function IsInsideCursedShip(hrp, bossHead)
			if not hrp then
				return false
			end
			if bossHead and (hrp.Position - bossHead.Position).Magnitude < 700 then
				return true
			end
			return (hrp.Position - (LearnedShipPos or SHIP_INTERIOR_POS)).Magnitude < SHIP_INTERIOR_RADIUS
		end

		local function GetCafeCFrame()
			local mapFolder = Workspace:FindFirstChild("Map")
			if mapFolder then
				for _, child in ipairs(mapFolder:GetDescendants()) do
					if (child:IsA("Model") or child:IsA("Folder")) and string.find(string.lower(child.Name), "cafe", 1, true) then
						local part = child:FindFirstChildWhichIsA("BasePart", true)
						if part then
							return CFrame.new(part.Position + Vector3.new(0, 4, 0))
						end
					end
				end
			end
			return CAFE_CFRAME
		end

		local function ScanDroppedFruits()
			local entries = {}
			for _, obj in ipairs(Workspace:GetChildren()) do
				if (obj:IsA("Tool") or obj:IsA("Model"))
					and string.find(string.lower(obj.Name), "fruit", 1, true)
					and not obj:FindFirstChildOfClass("Humanoid")
				then
					local handle = obj:FindFirstChild("Handle")
					if not (handle and handle:IsA("BasePart")) and obj:IsA("Model") then
						handle = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
					end
					if handle and handle:IsA("BasePart") then
						table.insert(entries, { name = obj.Name, instance = obj, part = handle })
					end
				end
			end
			return entries
		end

		local function IsHunterBoss(name)
			local l = string.lower(name)
			if string.find(l, "cursed captain", 1, true) then
				return false
			end
			for _, b in ipairs(BOSS_NAMES) do
				if string.find(l, string.lower(b), 1, true) then
					return true
				end
			end
			return false
		end

		local function FindNearestBoss(hrp)
			local enemies = Workspace:FindFirstChild("Enemies")
			if not enemies then
				return nil, nil
			end
			local best, bestPart, bestD = nil, nil, math.huge
			for _, m in ipairs(enemies:GetChildren()) do
				if m:IsA("Model") and IsHunterBoss(m.Name) then
					local h = m:FindFirstChildOfClass("Humanoid")
					if h and h.Health > 0 then
						local part = GetEnemyPart(m)
						if part and part:IsA("BasePart") then
							local d = hrp and (part.Position - hrp.Position).Magnitude or 0
							if d < bestD then
								best, bestPart, bestD = m, part, d
							end
						end
					end
				end
			end
			return best, bestPart
		end

		local RegisterAttack, RegisterHit = nil, nil

		local function ResolveRemotes()
			if RegisterAttack and RegisterAttack.Parent and RegisterHit and RegisterHit.Parent then
				return true
			end
			local modules = ReplicatedStorage:FindFirstChild("Modules")
			local net = modules and modules:FindFirstChild("Net")
			if net then
				RegisterAttack = net:FindFirstChild("RE/RegisterAttack")
				RegisterHit = net:FindFirstChild("RE/RegisterHit")
			end
			return RegisterAttack ~= nil and RegisterHit ~= nil
		end

		local function GetTargets(char, hrp, range, maxCount, bossOnly)
			local list = {}
			local enemies = Workspace:FindFirstChild("Enemies")
			if not enemies then
				return list
			end
			local boss = FindCursedCaptainModel()
			local myPos = hrp.Position

			for _, mob in ipairs(enemies:GetChildren()) do
				if mob:IsA("Model") and mob ~= char and (not bossOnly or mob == boss) then
					local mh = mob:FindFirstChildOfClass("Humanoid")
					if mh and mh.Health > 0 then
						local part = GetEnemyPart(mob)
						if part and part:IsA("BasePart") then
							local dist = (part.Position - myPos).Magnitude
							local isBoss = (mob == boss) or IsHunterBoss(mob.Name)
							if dist <= (isBoss and BOSS_AURA_RANGE or range) then
								table.insert(list, { model = mob, part = part, dist = dist, boss = isBoss })
							end
						end
					end
				end
			end

			table.sort(list, function(a, b)
				if a.boss ~= b.boss then
					return a.boss
				end
				return a.dist < b.dist
			end)

			while #list > maxCount do
				table.remove(list)
			end
			return list
		end

		local function AttackTargets(tool, targets)
			if ResolveRemotes() then
				pcall(function()
					local hits = {}
					for _, t in ipairs(targets) do
						hits[#hits + 1] = { t.model, t.part }
					end
					for _ = 1, (Shared.instant and 5 or 1) do
						RegisterAttack:FireServer(0)
						RegisterHit:FireServer(targets[1].part, hits)
					end
				end)
			end

			if tool and tool.Parent then
				pcall(function()
					tool:Activate()
				end)
			end
		end

		Spawn(function()
			local nextWarn = 0
			while Alive do
				local bossAlive = FindCursedCaptainModel() ~= nil
				if State.killAura or (State.autoBossFarm and bossAlive) or Shared.extraBusy then
					local char, hrp = GetCharacter()
					if char then
						local tool = char:FindFirstChildOfClass("Tool")
						if tool and tool.ToolTip == "Melee" then
							local anyMode = State.killAura or Shared.extraBusy
							local range = Shared.instant and 450 or State.auraRange
							local targets = GetTargets(char, hrp, range, Shared.instant and 80 or MAX_AURA_TARGETS, not anyMode)
							if #targets > 0 then
								AttackTargets(tool, targets)
							end
						elseif os.clock() >= nextWarn then
							nextWarn = os.clock() + 30
							Notify("Fast Aura", "Hold your Melee to attack. Weapons are not equipped automatically.", 4)
						end
					end
				end
				task.wait(Shared.instant and 0.03 or math.max(State.attackDelay / 1000, 0.02))
			end
		end)


		Track(RunService.Heartbeat:Connect(function()
			if not Alive or not State.autoBossFarm or IsManualTweenActive() or Shared.safe then
				return
			end
			local boss = FindCursedCaptainModel()
			if not boss then
				return
			end
			local head = GetBossHeadPart(boss)
			if not head then
				return
			end
			local _, hrp = GetCharacter()
			if not hrp then
				return
			end
			if (head.Position - hrp.Position).Magnitude <= BOSS_LOCK_RANGE then
				if activeMoveTween then
					StopMoveTween()
				end
				RequestNoclip(0.3)
				hrp.CFrame = CFrame.new(head.Position + Vector3.new(0, BOSS_HOVER_HEIGHT, 0)) * (hrp.CFrame - hrp.CFrame.Position)
				hrp.AssemblyLinearVelocity = Vector3.zero
			end
		end))

		Spawn(function()
			while Alive do
				local _, hrp = GetCharacter()
				local boss = FindCursedCaptainModel()
				local head = boss and GetBossHeadPart(boss)

				if hrp and doorTouch then
					if os.clock() - doorTouch.at > 8 then
						doorTouch = nil
					elseif (hrp.Position - doorTouch.from).Magnitude > 1500 then
						LearnedShipPos = hrp.Position
						SaveConfig()
						doorTouch = nil
						Notify("Cursed Ship", "Learned the inside-ship position.", 3)
					end
				end

				Loc.inShip = hrp ~= nil and IsInsideCursedShip(hrp, head)

				local idx, isl = HighestRaidIsland()
				local nearRaid = false
				if idx and hrp then
					local ip = PartPos(isl)
					nearRaid = ip ~= nil and (ip - hrp.Position).Magnitude < 1800
				end
				Loc.raidExists = idx ~= nil
				Loc.inRaid = idx ~= nil and (nearRaid or RaidAPI.state.active == true)
				Loc.raidIsland = Loc.inRaid and idx or 0

				local locs = GetLocations()
				Loc.mirage = locs and locs:FindFirstChild("Mirage Island") or nil

				local name
				if Loc.inRaid then
					name = "Raid • Island " .. tostring(idx)
				elseif Loc.inShip then
					name = "Cursed Ship (inside)"
				else
					name = "Open World"
					if Loc.mirage and hrp then
						local mp = PartPos(Loc.mirage)
						if mp and (mp - hrp.Position).Magnitude < 1800 then
							name = "Mirage Island"
						end
					end
					if CurrentSea > 0 then
						name = name .. " • Sea " .. CurrentSea
					end
				end
				Loc.name = name

				task.wait(0.3)
			end
		end)

		local exiting = false
		local badPortals = {}

		local function FindExitPortal(hrp)
			local origin = hrp.Position
			local best, bestScore = nil, math.huge
			local count = 0
			for _, obj in ipairs(Workspace:GetDescendants()) do
				count = count + 1
				if count % 4000 == 0 then
					task.wait()
				end
				if obj:IsA("BasePart") and not badPortals[obj] then
					local d = (obj.Position - origin).Magnitude
					if d < 800 then
						local nm = string.lower(obj.Name .. " " .. (obj.Parent and obj.Parent.Name or ""))
						local hasTouch = obj:FindFirstChildOfClass("TouchTransmitter") ~= nil
						local kw = string.find(nm, "exit", 1, true) or string.find(nm, "portal", 1, true)
							or string.find(nm, "leave", 1, true) or string.find(nm, "teleport", 1, true)
						local c = obj.Color
						local white = c.R > 0.85 and c.G > 0.85 and c.B > 0.85
							and (obj.Material == Enum.Material.Neon or obj.Material == Enum.Material.ForceField or obj.Material == Enum.Material.Glass)
						local score = nil
						if kw and hasTouch then
							score = d
						elseif hasTouch and white then
							score = d + 100
						elseif white and obj.Size.Magnitude > 6 and not obj:IsDescendantOf(Workspace:FindFirstChild("Enemies") or obj) then
							score = d + 300
						end
						if score and score < bestScore then
							best, bestScore = obj, score
						end
					end
				end
			end
			return best
		end

		local function ExitCursedShip()
			if exiting or not Alive then
				return
			end
			exiting = true
			task.spawn(function()
				local ok, err = pcall(function()
					local _, hrp = GetCharacter()
					if not hrp then
						return
					end
					local startPos = hrp.Position
					Notify("Cursed Ship", "Searching for the white portal...", 3)
					local portal = FindExitPortal(hrp)

					if portal then
						local t0 = os.clock()
						while Alive and os.clock() - t0 < 25 do
							local _, h = GetCharacter()
							if not h then
								break
							end
							if (h.Position - startPos).Magnitude > 1500 then
								Notify("Cursed Ship", "Left the Cursed Ship.", 3)
								return
							end
							if (h.Position - portal.Position).Magnitude > 6 then
								TweenToCFrame(CFrame.new(portal.Position), "ExitPortal")
							else
								StopMoveTween()
								RequestNoclip(0.5)
								TouchPart(h, portal)
							end
							task.wait(0.35)
						end
						badPortals[portal] = true
					else
						Notify("Cursed Ship", "Portal not found, trying a fallback.", 4)
						Invoke("requestEntrance", CURSED_SHIP_DOOR_CFRAME.Position)
						task.wait(2)
					end
				end)
				if not ok then
					warn("[WorthHUB] ExitCursedShip:", err)
				end
				StopMoveTween()
				exiting = false
			end)
		end

		local isHopping = false
		local hopCooldownUntil = 0
		local startedAt = os.clock()
		local HopServer, GetBrowserRoot, SetHopText = nil, nil, nil

		do
			local hopsDone = 0
			local queuedReload = false
			local Visited = {}
			local lastHopError = "unknown"
			local BrowserRoot, BrowserOpener = nil, nil

			local VirtualInputManager = nil
			pcall(function()
				VirtualInputManager = game:GetService("VirtualInputManager")
			end)

			local function SaveVisited()
				WriteJson(VISITED_FILE, Visited)
			end

			do
				local d = ReadJson(VISITED_FILE)
				local now = os.time()
				if d then
					for name, t in pairs(d) do
						if type(t) == "number" and now - t < VISITED_TTL then
							Visited[name] = t
						end
					end
				end
			end

			local function QueueReload()
				local q = (type(queue_on_teleport) == "function" and queue_on_teleport)
					or (syn and type(syn.queue_on_teleport) == "function" and syn.queue_on_teleport)
					or nil
				if not q then
					return false
				end
				local code = string.format(
					'getgenv().WorthAutoPick = "Blox Fruits"; loadstring(game:HttpGet(%q))()',
					LOADER_URL
				)
				return (pcall(q, code))
			end

			SetHopText = function(msg)
				UI.setStatus("Hop  ·  " .. msg)
			end

			local function FireButton(btn)
				if not btn or not btn.Parent then
					return false
				end
				local fired = false
				if type(getconnections) == "function" then
					for _, sigName in ipairs({ "MouseButton1Click", "Activated", "MouseButton1Down", "MouseButton1Up" }) do
						local ok, sig = pcall(function()
							return btn[sigName]
						end)
						if ok and sig then
							local cOk, conns = pcall(getconnections, sig)
							if cOk and type(conns) == "table" and #conns > 0 then
								for _, c in ipairs(conns) do
									pcall(function()
										if c.Fire then
											c:Fire()
										elseif c.Function then
											c.Function()
										end
									end)
								end
								fired = true
								if sigName == "MouseButton1Click" or sigName == "Activated" then
									break
								end
							end
						end
					end
				end
				if not fired and type(firesignal) == "function" then
					pcall(firesignal, btn.MouseButton1Click)
					pcall(firesignal, btn.Activated)
					fired = true
				end
				return fired
			end

			local function VirtualClick(btn)
				if not VirtualInputManager or not btn or not btn.Parent then
					return false
				end
				local pos, size = btn.AbsolutePosition, btn.AbsoluteSize
				local inset = Vector2.zero
				local sg = btn:FindFirstAncestorOfClass("ScreenGui")
				if sg and not sg.IgnoreGuiInset then
					inset = GuiService:GetGuiInset()
				end
				local x = math.floor(pos.X + size.X / 2)
				local y = math.floor(pos.Y + size.Y / 2 + inset.Y)
				pcall(function()
					VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1)
					task.wait(0.05)
					VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1)
				end)
				return true
			end

			local function IsVisibleWithin(obj, root)
				local cur = obj
				while cur and cur ~= root do
					if cur:IsA("GuiObject") and not cur.Visible then
						return false
					end
					cur = cur.Parent
				end
				return true
			end

			local function IsRootShown(root)
				local cur = root
				while cur and cur ~= PlayerGui do
					if cur:IsA("GuiObject") and not cur.Visible then
						return false
					end
					if cur:IsA("ScreenGui") and not cur.Enabled then
						return false
					end
					cur = cur.Parent
				end
				return true
			end

			local function FindServerBrowserRoot()
				for _, g in ipairs(PlayerGui:GetDescendants()) do
					if g:IsA("TextLabel") and not g:IsDescendantOf(ScreenGui) then
						local t = string.lower(g.Text)
						if (string.find(t, "showing", 1, true) and string.find(t, "servers", 1, true))
							or string.find(t, "server browser", 1, true)
						then
							local parent = g.Parent
							for _ = 1, 6 do
								if not parent or parent == PlayerGui then
									break
								end
								for _, d in ipairs(parent:GetDescendants()) do
									if d:IsA("TextButton") and string.lower(d.Text) == "refresh" then
										return parent
									end
								end
								parent = parent.Parent
							end
						end
					end
				end
				return nil
			end

			local function FindRefreshButton(root)
				for _, d in ipairs(root:GetDescendants()) do
					if d:IsA("TextButton") and string.lower(d.Text) == "refresh" then
						return d
					end
				end
				return nil
			end

			GetBrowserRoot = function(allowOpen)
				if BrowserRoot and BrowserRoot.Parent and IsRootShown(BrowserRoot) then
					return BrowserRoot
				end
				local root = FindServerBrowserRoot()
				if root and IsRootShown(root) then
					BrowserRoot = root
					return root
				end
				if not allowOpen then
					return nil
				end

				if BrowserOpener and BrowserOpener.Parent then
					FireButton(BrowserOpener)
					task.wait(0.3)
					root = FindServerBrowserRoot()
					if root and IsRootShown(root) then
						BrowserRoot = root
						return root
					end
				end

				for _, g in ipairs(PlayerGui:GetDescendants()) do
					if (g:IsA("TextButton") or g:IsA("ImageButton"))
						and not g:IsDescendantOf(ScreenGui)
						and not (root and g:IsDescendantOf(root))
						and g ~= BrowserOpener
					then
						local n = string.lower(g.Name)
						local t = g:IsA("TextButton") and string.lower(g.Text) or ""
						if (string.find(n, "server", 1, true) or string.find(t, "server", 1, true)) and not string.find(n, "your", 1, true) then
							FireButton(g)
							task.wait(0.35)
							local found = FindServerBrowserRoot()
							if found and IsRootShown(found) then
								BrowserOpener = g
								BrowserRoot = found
								return found
							end
						end
					end
				end
				return FindServerBrowserRoot()
			end

			local function CollectBrowserServers(root)
				local list = {}
				for _, desc in ipairs(root:GetDescendants()) do
					if desc:IsA("TextButton") and string.lower(desc.Text) == "join" and IsVisibleWithin(desc, root) then
						local row = desc.Parent
						local players, maxPlayers, name = nil, nil, nil

						for _ = 1, 4 do
							if not row or row == root then
								break
							end
							local joinCount = 0
							players, maxPlayers, name = nil, nil, nil

							for _, d in ipairs(row:GetDescendants()) do
								if d:IsA("TextButton") and string.lower(d.Text) == "join" then
									joinCount = joinCount + 1
								elseif d:IsA("TextLabel") then
									local c, m = string.match(d.Text, "[Pp]layers:%s*(%d+)%s*/%s*(%d+)")
									if c then
										players, maxPlayers = tonumber(c), tonumber(m)
									else
										local n = string.match(d.Text, "[Ss]erver [Nn]ame:%s*(.+)")
										if n then
											name = n
										elseif not name and string.find(d.Text, "#%d+") then
											name = d.Text
										end
									end
								end
							end

							if joinCount > 1 then
								players = nil
								break
							end
							if players then
								break
							end
							row = row.Parent
						end

						if players and maxPlayers and players < maxPlayers then
							table.insert(list, { button = desc, players = players, maxPlayers = maxPlayers, name = name })
						end
					end
				end
				return list
			end

			HopServer = function(manual)
				if not Alive or isHopping then
					return
				end
				if not manual and os.clock() < hopCooldownUntil then
					return
				end

				isHopping = true
				hopCooldownUntil = os.clock() + HOP_RETRY_COOLDOWN
				SetHopText("Searching...")

				task.spawn(function()
					ClearError()

					if not queuedReload then
						queuedReload = QueueReload()
						if not queuedReload then
							Notify("Auto Hop", "queue_on_teleport is unavailable. The hub will not reload after hopping.", 5)
							queuedReload = true
						end
					end

					local ok, err = pcall(function()
						local root = GetBrowserRoot(true)
						if not root then
							lastHopError = "Server Browser UI not found"
							Notify("Auto Hop", "Server Browser not found. Open the in-game Server Browser once manually.", 6)
							return
						end

						local servers = CollectBrowserServers(root)
						if #servers == 0 then
							local refresh = FindRefreshButton(root)
							if refresh then
								SetHopText("Refreshing...")
								FireButton(refresh)
								task.wait(1.2)
								servers = CollectBrowserServers(root)
							end
						end

						if #servers == 0 then
							lastHopError = "No suitable server in the list"
							Notify("Auto Hop", "No suitable server in the list.", 4)
							return
						end

						local fresh = {}
						for _, s in ipairs(servers) do
							if not (s.name and Visited[s.name]) then
								table.insert(fresh, s)
							end
						end
						local pool = (#fresh > 0) and fresh or servers

						hopsDone = hopsDone + 1

						for _ = 1, math.min(#pool, 3) do
							if not Alive then
								return
							end
							local target = table.remove(pool, math.random(1, #pool))
							if target.name then
								Visited[target.name] = os.time()
								SaveVisited()
							end

							SetHopText(string.format("Joining %d/%d", target.players, target.maxPlayers))
							FireButton(target.button)
							task.wait(JOIN_WAIT)
							if not Alive then
								return
							end

							if IsRootShown(root) and IsVisibleWithin(target.button, root) then
								VirtualClick(target.button)
								task.wait(JOIN_WAIT)
							end
							ClearError()
						end
					end)

					if not ok then
						lastHopError = tostring(err)
						warn("[WorthHUB] Hop error:", err)
						Notify("Auto Hop", "Error: " .. tostring(err), 5)
					end

					task.wait(0.5)
					if Alive then
						isHopping = false
						SetHopText("Hop Now")
					end
				end)
			end

			Track(TeleportService.TeleportInitFailed:Connect(function(_, result, msg)
				Notify("Teleport Failed", tostring(result) .. " | " .. tostring(msg), 6)
				if not Alive then
					return
				end
				ClearError()
				isHopping = false
				hopCooldownUntil = os.clock() + 2
				SetHopText("Hop Now")
			end))
		end

		local ExtraTasks = {}
		local waterOrig = nil

		do
			local function SetBring(center, nameLower, radius)
				Shared.bring = { center = center, name = nameLower, radius = radius or 400, expires = os.clock() + 0.6 }
			end

			Spawn(function()
				while Alive do
					local b = Shared.bring
					if (State.bringMobs or Shared.instant) and b and os.clock() < b.expires then
						pcall(function()
							if sethiddenproperty then
								sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge)
							end
							LocalPlayer.MaximumSimulationRadius = math.huge
						end)
						local en = Workspace:FindFirstChild("Enemies")
						if en then
							for _, mob in ipairs(en:GetChildren()) do
								if mob:IsA("Model") and not IsHunterBoss(mob.Name) and not string.find(string.lower(mob.Name), "cursed captain", 1, true) then
									if (not b.name) or string.find(string.lower(mob.Name), b.name, 1, true) then
										local h = mob:FindFirstChildOfClass("Humanoid")
										local r = mob:FindFirstChild("HumanoidRootPart")
										if h and h.Health > 0 and r and (r.Position - b.center).Magnitude <= b.radius then
											pcall(function()
												r.CanCollide = false
												r.AssemblyLinearVelocity = Vector3.zero
												r.CFrame = CFrame.new(b.center)
												h.WalkSpeed = 0
												h.JumpPower = 0
											end)
										end
									end
								end
							end
						end
					end
					task.wait(0.1)
				end
			end)

			Track(LocalPlayer.Idled:Connect(function()
				if not Alive or not State.antiAfk then
					return
				end
				pcall(function()
					VirtualUser:CaptureController()
					VirtualUser:ClickButton2(Vector2.new(0, 0))
				end)
			end))

			local nextStatAt, nextBusoAt = 0, 0

			local function TickMisc()
				local now = os.clock()
				if State.autoStats and now >= nextStatAt then
					nextStatAt = now + 3
					local pts = GetData("Points")
					if type(pts) == "number" and pts > 0 then
						Invoke("AddPoint", State.statType, pts)
					end
				end
				if State.autoBuso and now >= nextBusoAt then
					local char = GetCharacter()
					if char and not char:FindFirstChild("HasBuso") then
						nextBusoAt = now + 4
						Invoke("Buso")
					end
				end
			end

			local RAID_LAB_POS = {
				[2] = Vector3.new(-6438.7, 250.6, -4501.5),
				[3] = Vector3.new(-5017.4, 314.8, -2823.0),
			}

			do
				local raidState = RaidAPI.state
				raidState.nextAction = 0
				raidState.warned = false
				raidState.starting = false
				raidState.clickedAt = 0
				raidState.waitUntil = 0
				raidState.chipTries = 0
				raidState.clickTries = 0
				raidState.manual = false
				raidState.awakenAt = nil

				local btnCache = { main = nil, cd = nil, at = 0 }

				local function HasChip(char)
					local bp = LocalPlayer:FindFirstChild("Backpack")
					return (bp and bp:FindFirstChild("Special Microchip") ~= nil) or (char and char:FindFirstChild("Special Microchip") ~= nil) or false
				end
				RaidAPI.HasChip = HasChip

				local function FindRaidButton()
					if btnCache.cd and btnCache.cd.Parent then
						return btnCache.main, btnCache.cd
					end
					if os.clock() - btnCache.at < 3 then
						return nil, nil
					end
					btnCache.at = os.clock()
					local map = Workspace:FindFirstChild("Map")
					if not map then
						return nil, nil
					end
					for _, holderName in ipairs({ "CircleIsland", "Boat Castle" }) do
						local holder = map:FindFirstChild(holderName)
						local summon = holder and holder:FindFirstChild("RaidSummon2")
						local button = summon and summon:FindFirstChild("Button")
						local main = button and button:FindFirstChild("Main")
						local cd = main and main:FindFirstChildOfClass("ClickDetector")
						if cd then
							btnCache.main, btnCache.cd = main, cd
							return main, cd
						end
					end
					local n = 0
					for _, d in ipairs(map:GetDescendants()) do
						n = n + 1
						if n % 3000 == 0 then
							task.wait()
						end
						if d:IsA("ClickDetector") and d.Parent and d.Parent:IsA("BasePart") then
							if string.find(string.lower(d:GetFullName()), "raidsummon", 1, true) then
								btnCache.main, btnCache.cd = d.Parent, d
								return d.Parent, d
							end
						end
					end
					return nil, nil
				end

				local function RaidFarmTick(hrp, idx, islandPos)
					local enemies = Workspace:FindFirstChild("Enemies")
					local best, bestPart, bestD = nil, nil, math.huge
					local alive = 0

					if enemies then
						for _, mob in ipairs(enemies:GetChildren()) do
							if mob:IsA("Model") then
								local h = mob:FindFirstChildOfClass("Humanoid")
								local part = GetEnemyPart(mob)
								if h and h.Health > 0 and part and part:IsA("BasePart") then
									local d = (part.Position - hrp.Position).Magnitude
									if d < 900 or (islandPos and (part.Position - islandPos).Magnitude < 1500) then
										alive = alive + 1
										if d < bestD then
											best, bestPart, bestD = mob, part, d
										end
									end
								end
							end
						end
					end
					raidState.mobsLeft = alive

					if best then
						SetHover(bestPart, MOB_HOVER_HEIGHT)
						SetBring(bestPart.Position, nil, Shared.instant and 3000 or 1100)
						if bestD > HOVER_LOCK_RANGE then
							TweenToCFrame(CFrame.new(bestPart.Position + Vector3.new(0, MOB_HOVER_HEIGHT, 0)), "RaidMove")
						end
					elseif islandPos then
						local tgt = islandPos + Vector3.new(0, 35, 0)
						if (hrp.Position - tgt).Magnitude > 20 then
							TweenToCFrame(CFrame.new(tgt), "RaidMove")
						end
					end
				end

				local function DoRaid()
					local char, hrp = GetCharacter()
					if not hrp then
						return false
					end

					if not (State.autoRaid or raidState.manual) then
						if raidState.active or raidState.starting then
							raidState.active = false
							raidState.starting = false
							raidState.island = 0
							raidState.mobsLeft = 0
							Notify("Raid", "Auto Raid is off.", 3)
						end
						Shared.instant = false
						return false
					end

					local idx, island = HighestRaidIsland()
					local islandPos = island and PartPos(island)

					if not idx then
						if raidState.active then
							raidState.active = false
							raidState.manual = false
							raidState.island = 0
							raidState.mobsLeft = 0
							Notify("Raid", "Raid finished.", 5)
							if State.autoAwaken then
								raidState.awakenAt = os.clock() + 3
							end
						end
						Shared.instant = false
					elseif not raidState.active and islandPos then
						if (islandPos - hrp.Position).Magnitude < 2500 or raidState.starting then
							raidState.active = true
							raidState.starting = false
							raidState.clickTries = 0
							Notify("Raid", "Raid detected, farming.", 4)
						end
					end

					if raidState.active and idx then
						raidState.island = idx
						raidState.nextAction = os.clock() + 20
						Shared.instant = State.instantKill
						RaidFarmTick(hrp, idx, islandPos)
						return true, string.format("RAID: Island %d/5  ·  %d mobs%s", idx, raidState.mobsLeft, Shared.instant and "  ·  INSTANT" or "")
					end
					Shared.instant = false

					if raidState.awakenAt and os.clock() >= raidState.awakenAt then
						raidState.awakenAt = nil
						Invoke("Awakener", "Check")
						local ok, res = Invoke("Awakener", "Awaken")
						Notify("Auto Awaken", ok and ("Response: " .. tostring(res)) or "Command could not be sent.", 5)
					end

					if raidState.starting then
						if os.clock() - raidState.clickedAt > 8 and HasChip(char) and not idx then
							raidState.starting = false
							raidState.clickTries = raidState.clickTries + 1
						elseif os.clock() < raidState.waitUntil then
							StopMoveTween()
							return true, "RAID: waiting for teleport to island..."
						else
							raidState.starting = false
							Notify("Auto Raid", "Teleport timed out, retrying.", 4)
						end
					end

					if idx then
						return false
					end
					if not (State.autoRaid or raidState.manual) or CurrentSea < 2 then
						return false
					end
					if raidState.clickTries >= 5 then
						if not raidState.warned then
							raidState.warned = true
							Notify("Auto Raid", "The raid button click keeps failing.", 6)
						end
						raidState.manual = false
						return false
					end
					if os.clock() < raidState.nextAction then
						return true, "RAID: preparing..."
					end

					if not HasChip(char) then
						Invoke("RaidsNpc", "Select", State.raidChip)
						raidState.chipTries = raidState.chipTries + 1
						raidState.nextAction = os.clock() + 3
						if raidState.chipTries == 4 then
							Notify("Auto Raid", "Could not get a chip. Check your Fragments.", 6)
						end
						if raidState.chipTries >= 6 then
							raidState.chipTries = 0
							raidState.manual = false
							raidState.nextAction = os.clock() + 60
							return false
						end
						return true, "RAID: getting chip (" .. State.raidChip .. ")"
					end
					raidState.chipTries = 0

					local main, cd = FindRaidButton()
					if not main then
						local ref = RAID_LAB_POS[CurrentSea]
						if ref and (hrp.Position - ref).Magnitude > 80 then
							TweenToCFrame(CFrame.new(ref + Vector3.new(0, 8, 0)), "RaidStart")
							return true, "RAID: heading to the raid lab"
						end
						if not raidState.warned then
							raidState.warned = true
							Notify("Auto Raid", "Raid button not found at the raid lab.", 6)
						end
						return false
					end
					raidState.warned = false

					if (main.Position - hrp.Position).Magnitude > 14 then
						TweenToCFrame(CFrame.new(main.Position + Vector3.new(0, 5, 0)), "RaidStart")
						return true, "RAID: moving to the button"
					end

					StopMoveTween()
					if type(fireclickdetector) ~= "function" then
						Notify("Auto Raid", "Your executor does not support fireclickdetector.", 6)
						raidState.manual = false
						return false
					end
					pcall(fireclickdetector, cd)
					raidState.starting = true
					raidState.clickedAt = os.clock()
					raidState.waitUntil = os.clock() + 70
					Notify("Auto Raid", "Raid started (" .. State.raidChip .. "), waiting for teleport.", 4)
					return true, "RAID: started, waiting for teleport"
				end
				RaidAPI.Do = DoRaid

				UI.ButtonActions["Start Raid Now"] = function()
					raidState.manual = true
					raidState.clickTries = 0
					raidState.nextAction = 0
					Notify("Raid", "Starting a raid...", 3)
				end
				UI.ButtonActions["Buy Raid Chip"] = function()
					local ok, res = Invoke("RaidsNpc", "Select", State.raidChip)
					Notify("Raid Chip", ok and ("Response: " .. tostring(res)) or "Command could not be sent.", 4)
				end
				UI.ButtonActions["Tween Raid Lab"] = function()
					local ref = RAID_LAB_POS[CurrentSea]
					if not ref then
						Notify("Raid", "The raid lab exists only in Sea 2 and Sea 3.", 4)
						return
					end
					TweenToCFrame(CFrame.new(ref + Vector3.new(0, 8, 0)), "Island")
				end
			end

			do
				local mirageNotified = false
				local gearCache, gearCacheAt = nil, 0
				local boatState = { buying = false, tween = nil, heading = nil, headingKey = nil, runStart = nil, failUntil = 0, warned = false }
				local BOAT_PRIORITY = {
					"PirateGrandBrigade", "MarineGrandBrigade", "Guardian", "Beast Hunter", "BeastHunter",
					"PirateBrigade", "MarineBrigade", "Sloop", "Dinghy",
				}

				local function FindBlueGear()
					if gearCache and gearCache.Parent and os.clock() - gearCacheAt < 8 then
						return gearCache
					end
					gearCacheAt = os.clock()
					gearCache = nil
					local map = Workspace:FindFirstChild("Map")
					local mystic = map and map:FindFirstChild("MysticIsland")
					if mystic then
						for _, d in ipairs(mystic:GetDescendants()) do
							if d:IsA("BasePart") and string.find(string.lower(d.Name), "gear", 1, true) then
								gearCache = d
								break
							end
						end
					end
					return gearCache
				end
				MirageAPI.FindBlueGear = FindBlueGear

				local function GetMyBoat()
					local boats = Workspace:FindFirstChild("Boats")
					if not boats then
						return nil, nil
					end
					for _, b in ipairs(boats:GetChildren()) do
						local o = b:FindFirstChild("Owner")
						if o and (o.Value == LocalPlayer or tostring(o.Value) == LocalPlayer.Name) then
							local seat = b:FindFirstChildWhichIsA("VehicleSeat", true) or b:FindFirstChildWhichIsA("Seat", true)
							if seat then
								return b, seat
							end
						end
					end
					return nil, nil
				end
				MirageAPI.GetMyBoat = GetMyBoat

				local function FindBoatDealer()
					local npcs = Workspace:FindFirstChild("NPCs")
					if npcs then
						for _, c in ipairs(npcs:GetChildren()) do
							if string.find(string.lower(c.Name), "boat dealer", 1, true) then
								return c
							end
						end
					end
					return nil
				end

				local function TikiPos()
					local dealer = FindBoatDealer()
					local p = dealer and PartPos(dealer)
					if p then
						return p
					end
					local locs = GetLocations()
					local tiki = locs and locs:FindFirstChild("Tiki Outpost")
					return tiki and PartPos(tiki)
				end

				local function BuyBestBoat()
					for _, name in ipairs(BOAT_PRIORITY) do
						if not Alive then
							return false
						end
						Invoke("BuyBoat", name)
						for _ = 1, 8 do
							task.wait(0.4)
							if GetMyBoat() then
								return true, name
							end
						end
					end
					return false
				end

				local function StopBoat()
					if boatState.tween then
						pcall(function()
							boatState.tween:Cancel()
						end)
					end
					boatState.tween = nil
					boatState.heading = nil
					boatState.headingKey = nil
					boatState.runStart = nil
				end

				local function HeadingVector(seat)
					local h = State.sailHeading
					if h == "North" then
						return Vector3.new(0, 0, -1)
					elseif h == "South" then
						return Vector3.new(0, 0, 1)
					elseif h == "East" then
						return Vector3.new(1, 0, 0)
					elseif h == "West" then
						return Vector3.new(-1, 0, 0)
					end
					local look = seat.CFrame.LookVector
					local flat = Vector3.new(look.X, 0, look.Z)
					if flat.Magnitude < 0.1 then
						return Vector3.new(0, 0, -1)
					end
					return flat.Unit
				end

				local function SailStep(hrp, hum)
					local boat, seat = GetMyBoat()
					if not boat then
						StopBoat()
						if boatState.buying then
							return true, "MIRAGE: buying a boat..."
						end
						if os.clock() < boatState.failUntil then
							return false
						end
						local dpos = TikiPos()
						if not dpos then
							if not boatState.warned then
								boatState.warned = true
								Notify("Mirage", "Tiki Outpost / boat dealer not found.", 6)
							end
							return false
						end
						if (hrp.Position - dpos).Magnitude > 30 then
							TweenToCFrame(CFrame.new(dpos + Vector3.new(0, 5, 0)), "BoatDealer")
							return true, "MIRAGE: heading to Tiki Outpost"
						end
						StopMoveTween()
						boatState.buying = true
						task.spawn(function()
							local ok, name = BuyBestBoat()
							boatState.buying = false
							if ok then
								Notify("Mirage", "Bought: " .. tostring(name), 4)
							else
								boatState.failUntil = os.clock() + 30
								Notify("Mirage", "Could not buy a boat (not enough Beli or too far from the dealer).", 6)
							end
						end)
						return true, "MIRAGE: buying the best boat"
					end
					boatState.warned = false

					if not hum or hum.SeatPart ~= seat then
						if boatState.tween then
							StopBoat()
						end
						if (hrp.Position - seat.Position).Magnitude > 12 then
							TweenToCFrame(CFrame.new(seat.Position + Vector3.new(0, 4, 0)), "BoatSeat")
							return true, "MIRAGE: going to the boat"
						end
						StopMoveTween()
						pcall(function()
							seat:Sit(hum)
						end)
						TouchPart(hrp, seat)
						return true, "MIRAGE: boarding"
					end

					if boatState.headingKey ~= State.sailHeading or not boatState.heading then
						StopBoat()
						boatState.headingKey = State.sailHeading
						boatState.heading = HeadingVector(seat)
						boatState.runStart = seat.Position
					end

					local moved = ((seat.Position - boatState.runStart) * Vector3.new(1, 0, 1)).Magnitude
					if moved > State.sailTurn then
						local h = boatState.heading
						boatState.heading = Vector3.new(-h.Z, 0, h.X)
						boatState.runStart = seat.Position
						StopBoat()
						boatState.headingKey = State.sailHeading
						boatState.heading = Vector3.new(-h.Z, 0, h.X)
						boatState.runStart = seat.Position
					end

					if not boatState.tween or boatState.tween.PlaybackState ~= Enum.PlaybackState.Playing then
						local pos = seat.Position
						local dir = boatState.heading
						local segment = 1200
						local target = Vector3.new(pos.X + dir.X * segment, pos.Y, pos.Z + dir.Z * segment)
						local tween = TweenService:Create(
							seat,
							TweenInfo.new(segment / math.max(State.sailSpeed, 50), Enum.EasingStyle.Linear),
							{ CFrame = CFrame.lookAt(target, target + dir) }
						)
						tween:Play()
						boatState.tween = tween
					end
					return true, string.format("MIRAGE: sailing  ·  %d studs  ·  searching", moved)
				end

				local function DoMirage()
					if not State.mirageFinder or CurrentSea ~= 3 then
						mirageNotified = false
						StopBoat()
						return false
					end
					local _, hrp, hum = GetCharacter()
					if not hrp then
						return false
					end
					local mir = Loc.mirage
					if not mir or not mir.Parent then
						mirageNotified = false
						return SailStep(hrp, hum)
					end

					StopBoat()
					if hum and hum.SeatPart then
						hum.Sit = false
						hum:ChangeState(Enum.HumanoidStateType.Jumping)
					end

					if not mirageNotified then
						mirageNotified = true
						Notify("MIRAGE ISLAND!", "Mirage Island found, heading there.", 8)
					end

					local gear = FindBlueGear()
					if gear then
						if (gear.Position - hrp.Position).Magnitude > 8 then
							TweenToCFrame(CFrame.new(gear.Position), "MirageGear")
						else
							StopMoveTween()
							RequestNoclip(0.5)
							TouchPart(hrp, gear)
						end
						return true, "MIRAGE: Blue Gear"
					end

					local pos = PartPos(mir)
					if pos and (hrp.Position - (pos + Vector3.new(0, MIRAGE_HOVER, 0))).Magnitude > 40 then
						TweenToCFrame(CFrame.new(pos + Vector3.new(0, MIRAGE_HOVER, 0)), "MirageMove")
					end
					return true, "MIRAGE: heading to the island"
				end
				MirageAPI.Do = DoMirage

				UI.ButtonActions["Buy Best Boat"] = function()
					if boatState.buying then
						return
					end
					boatState.buying = true
					task.spawn(function()
						local ok, name = BuyBestBoat()
						boatState.buying = false
						Notify("Boat", ok and ("Bought: " .. tostring(name)) or "Could not buy a boat (go near the dealer, check Beli).", 5)
					end)
				end
				UI.ButtonActions["Tween Tiki Outpost"] = function()
					local pos = TikiPos()
					if not pos then
						Notify("Mirage", "Tiki Outpost / boat dealer not found.", 4)
						return
					end
					TweenToCFrame(CFrame.new(pos + Vector3.new(0, 5, 0)), "Tiki")
				end
			end

			local function DoHunter()
				if not State.bossHunter then
					return false
				end
				local _, hrp = GetCharacter()
				if not hrp then
					return false
				end
				local boss, part = FindNearestBoss(hrp)
				if not boss or not part then
					return false
				end
				SetHover(part, BOSS_HOVER_HEIGHT)
				if (part.Position - hrp.Position).Magnitude > HOVER_LOCK_RANGE then
					TweenToCFrame(CFrame.new(part.Position + Vector3.new(0, BOSS_HOVER_HEIGHT, 0)), "HunterMove")
				end
				return true, "BOSS: " .. boss.Name
			end

			local levelState = { nextQuestAt = 0, cacheLevel = -1, pick = nil, warned = false }
			local questModule = nil

			local function GetQuestModule()
				if questModule then
					return questModule
				end
				local m = ReplicatedStorage:FindFirstChild("Quests")
				if m and m:IsA("ModuleScript") then
					local ok, data = pcall(require, m)
					if ok and type(data) == "table" then
						questModule = data
					end
				end
				return questModule
			end

			local function GetSpawnsFolder()
				local wo = Workspace:FindFirstChild("_WorldOrigin")
				return wo and wo:FindFirstChild("EnemySpawns")
			end

			local function MobExists(mobName)
				local low = string.lower(mobName)
				local sp = GetSpawnsFolder()
				if sp then
					for _, c in ipairs(sp:GetChildren()) do
						if string.find(string.lower(c.Name), low, 1, true) then
							return true
						end
					end
				end
				local en = Workspace:FindFirstChild("Enemies")
				if en then
					for _, c in ipairs(en:GetChildren()) do
						if string.find(string.lower(c.Name), low, 1, true) then
							return true
						end
					end
				end
				return false
			end

			local function GetQuestPick(level)
				if levelState.cacheLevel == level then
					return levelState.pick
				end
				local data = GetQuestModule()
				if not data then
					return nil
				end
				local best = nil
				for qName, tiers in pairs(data) do
					if type(qName) == "string" and type(tiers) == "table" then
						for idx, q in pairs(tiers) do
							if type(q) == "table" and type(q.LevelReq) == "number" and type(q.Task) == "table" and q.LevelReq <= level then
								local mobName, cnt = next(q.Task)
								if type(mobName) == "string" and type(cnt) == "number" and cnt > 1 and (not best or q.LevelReq > best.req) then
									if MobExists(mobName) then
										best = { quest = qName, index = idx, mob = mobName, req = q.LevelReq, count = cnt }
									end
								end
							end
						end
					end
				end
				levelState.cacheLevel = level
				levelState.pick = best
				return best
			end

			local function IsQuestActive()
				local main = PlayerGui:FindFirstChild("Main")
				local q = main and main:FindFirstChild("Quest")
				return q ~= nil and q:IsA("GuiObject") and q.Visible == true
			end

			local function FindMobByName(mobName, hrp)
				local low = string.lower(mobName)
				local en = Workspace:FindFirstChild("Enemies")
				local best, bestPart, bestD = nil, nil, math.huge
				if en then
					for _, m in ipairs(en:GetChildren()) do
						if m:IsA("Model") and string.find(string.lower(m.Name), low, 1, true) then
							local h = m:FindFirstChildOfClass("Humanoid")
							local part = GetEnemyPart(m)
							if h and h.Health > 0 and part and part:IsA("BasePart") then
								local d = (part.Position - hrp.Position).Magnitude
								if d < bestD then
									best, bestPart, bestD = m, part, d
								end
							end
						end
					end
				end
				return best, bestPart
			end

			local function FindSpawnPos(mobName, hrp)
				local sp = GetSpawnsFolder()
				if not sp then
					return nil
				end
				local low = string.lower(mobName)
				local best, bestD = nil, math.huge
				for _, c in ipairs(sp:GetChildren()) do
					if c:IsA("BasePart") and string.find(string.lower(c.Name), low, 1, true) then
						local d = (c.Position - hrp.Position).Magnitude
						if d < bestD then
							best, bestD = c.Position, d
						end
					end
				end
				return best
			end

			local function DoLevel()
				if not State.autoLevel then
					return false
				end
				if Shared.levelReset then
					levelState.cacheLevel = -1
					Shared.levelReset = false
				end
				local _, hrp = GetCharacter()
				if not hrp then
					return false
				end
				local level = GetData("Level")
				if type(level) ~= "number" then
					return false
				end

				local pick = GetQuestPick(level)
				if not pick then
					if not levelState.warned then
						levelState.warned = true
						Notify("Auto Level", "No quest or mob found for this level (the Quests module may be unreadable).", 6)
					end
					return false
				end
				levelState.warned = false

				if not IsQuestActive() and os.clock() >= levelState.nextQuestAt then
					levelState.nextQuestAt = os.clock() + 10
					Invoke("StartQuest", pick.quest, pick.index)
				end

				local mob, part = FindMobByName(pick.mob, hrp)
				if mob and part then
					SetHover(part, MOB_HOVER_HEIGHT)
					SetBring(part.Position, string.lower(pick.mob), 450)
					if (part.Position - hrp.Position).Magnitude > HOVER_LOCK_RANGE then
						TweenToCFrame(CFrame.new(part.Position + Vector3.new(0, MOB_HOVER_HEIGHT, 0)), "LevelMove")
					end
				else
					local sp = FindSpawnPos(pick.mob, hrp)
					if sp then
						local tgt = sp + Vector3.new(0, MOB_HOVER_HEIGHT, 0)
						if (hrp.Position - tgt).Magnitude > 25 then
							TweenToCFrame(CFrame.new(tgt), "LevelMove")
						end
					end
				end
				return true, string.format("LEVEL %d: %s (%s)", level, pick.mob, pick.quest)
			end

			local function SafeCall(fn)
				local ok, a, b = pcall(fn)
				if ok then
					return a, b
				end
				warn("[WorthHUB] task error:", a)
				return false, nil
			end

			Spawn(function()
				while Alive do
					SafeCall(TickMisc)

					local _, hrp = GetCharacter()
					local hb = nil
					if hrp and State.bossHunter then
						hb = FindNearestBoss(hrp)
					end
					Shared.hunterBoss = hb

					local yield = Shared.fruitBusy
						or Shared.safe
						or (Shared.bossHere and State.autoBossFarm and not Loc.inRaid)
						or exiting
						or IsManualTweenActive()

					Shared.burst = false
					local busy, status = false, ""
					if not yield and hrp then
						local h, s = SafeCall(RaidAPI.Do)
						if not h then
							h, s = SafeCall(MirageAPI.Do)
						end
						if not h then
							h, s = SafeCall(DoHunter)
						end
						if not h then
							h, s = SafeCall(DoLevel)
						end
						if not h then
							for _, fn in ipairs(ExtraTasks) do
								h, s = SafeCall(fn)
								if h then
									break
								end
							end
						end
						busy = h and true or false
						status = s or ""
					end

					Shared.extraBusy = busy
					Shared.extraStatus = status
					task.wait(0.35)
				end
			end)

			local CollectionService = game:GetService("CollectionService")
			local GOOD = Color3.fromRGB(80, 230, 140)

			local chestTry = { chest = nil, since = 0 }
			local chestSkip = {}
			local function ChestPart(c)
				if c:IsA("BasePart") then
					return c
				end
				return c:FindFirstChildWhichIsA("BasePart", true)
			end

			ExtraTasks[#ExtraTasks + 1] = function()
				if not State.autoChest then
					return false
				end
				local _, hrp = GetCharacter()
				if not hrp then
					return false
				end
				local best, bestPart, bestD = nil, nil, math.huge
				for _, c in ipairs(CollectionService:GetTagged("_ChestTagged")) do
					if c:IsDescendantOf(Workspace) and not c:GetAttribute("IsDisabled") and not (chestSkip[c] and os.clock() < chestSkip[c]) then
						local part = ChestPart(c)
						if part then
							local d = (part.Position - hrp.Position).Magnitude
							if d < bestD then
								best, bestPart, bestD = c, part, d
							end
						end
					end
				end
				if not best then
					return false
				end
				if chestTry.chest ~= best then
					chestTry.chest = best
					chestTry.since = os.clock()
				end
				if os.clock() - chestTry.since > 12 then
					chestSkip[best] = os.clock() + 60
					chestTry.chest = nil
					return false
				end
				if bestD > 5 then
					TweenToCFrame(CFrame.new(bestPart.Position + Vector3.new(0, 2, 0)), "ChestMove")
				else
					StopMoveTween()
					RequestNoclip(0.5)
					TouchPart(hrp, bestPart)
				end
				return true, "CHEST: collecting"
			end

			local ELITE_NAMES = { "deandre", "diablo", "urban" }
			local nextEliteAt = 0
			local function FindElite()
				local en = Workspace:FindFirstChild("Enemies")
				if not en then
					return nil, nil
				end
				for _, m in ipairs(en:GetChildren()) do
					local l = string.lower(m.Name)
					for _, n in ipairs(ELITE_NAMES) do
						if string.find(l, n, 1, true) then
							local h = m:FindFirstChildOfClass("Humanoid")
							local p = GetEnemyPart(m)
							if h and h.Health > 0 and p and p:IsA("BasePart") then
								return m, p
							end
						end
					end
				end
				return nil, nil
			end

			ExtraTasks[#ExtraTasks + 1] = function()
				if not State.autoElite then
					return false
				end
				local _, hrp = GetCharacter()
				if not hrp then
					return false
				end
				local boss, part = FindElite()
				if not boss then
					if os.clock() >= nextEliteAt then
						nextEliteAt = os.clock() + 30
						Invoke("EliteHunter")
					end
					return false
				end
				SetHover(part, BOSS_HOVER_HEIGHT)
				if (part.Position - hrp.Position).Magnitude > HOVER_LOCK_RANGE then
					TweenToCFrame(CFrame.new(part.Position + Vector3.new(0, BOSS_HOVER_HEIGHT, 0)), "EliteMove")
				end
				return true, "ELITE: " .. boss.Name
			end

			local safeTarget = nil
			Spawn(function()
				while Alive do
					local _, hrp, hum = GetCharacter()
					if State.safeMode and hrp and hum and hum.MaxHealth > 0 then
						local ratio = hum.Health / hum.MaxHealth
						if not Shared.safe and ratio < 0.35 then
							Shared.safe = true
							safeTarget = hrp.Position + Vector3.new(0, 350, 0)
							Hover.part = nil
							StopMoveTween()
							Notify("Safe Mode", "Low health: recovering at a safe height.", 4)
						end
						if Shared.safe then
							if ratio > 0.8 then
								Shared.safe = false
								safeTarget = nil
								Notify("Safe Mode", "Health restored, resuming tasks.", 3)
							elseif safeTarget then
								if (hrp.Position - safeTarget).Magnitude > 15 then
									TweenToCFrame(CFrame.new(safeTarget), "SafeMove")
								else
									StopMoveTween()
									RequestNoclip(0.3)
									hrp.CFrame = CFrame.new(safeTarget)
									hrp.AssemblyLinearVelocity = Vector3.zero
								end
							end
						end
					elseif Shared.safe then
						Shared.safe = false
						safeTarget = nil
					end
					task.wait(0.1)
				end
			end)

			Spawn(function()
				while Alive do
					if State.infEnergy then
						local char = LocalPlayer.Character
						local e = char and char:FindFirstChild("Energy")
						if e and e:IsA("ValueBase") then
							pcall(function()
								local ok, mx = pcall(function()
									return e.MaxValue
								end)
								e.Value = (ok and type(mx) == "number") and mx or math.max(e.Value, 10000)
							end)
						end
					end
					task.wait(0.3)
				end
			end)

			Spawn(function()
				while Alive do
					local map = Workspace:FindFirstChild("Map")
					local w = map and map:FindFirstChild("WaterBase-Plane")
					if w and w:IsA("BasePart") then
						if State.walkWater then
							waterOrig = waterOrig or w.Size
							w.Size = Vector3.new(1000, 112, 1000)
						elseif waterOrig then
							w.Size = waterOrig
							waterOrig = nil
						end
					end
					task.wait(1)
				end
			end)

			local nextStoreAt = 0
			Spawn(function()
				while Alive do
					if State.autoStore and os.clock() >= nextStoreAt then
						nextStoreAt = os.clock() + 6
						local function try(container)
							if not container then
								return
							end
							for _, tool in ipairs(container:GetChildren()) do
								if tool:IsA("Tool") and tool.ToolTip == "Blox Fruit" then
									local nm = tool:GetAttribute("OriginalName") or tool.Name
									Invoke("StoreFruit", nm, tool)
									task.wait(0.4)
								end
							end
						end
						try(LocalPlayer:FindFirstChild("Backpack"))
						try(LocalPlayer.Character)
					end
					task.wait(1)
				end
			end)

			Spawn(function()
				local lastFull = nil
				local mirageSeen = false
				while Alive do
					local full, phase = false, nil
					if MoonAPI.get then
						full, phase = MoonAPI.get()
					end
					Loc.fullMoon = full
					UI.infoSet("Moon", full and "FULL MOON  ·  8/8" or (phase and (phase .. "/8") or "Learning..."), full and GOOD or nil)
					if lastFull ~= nil and full and not lastFull then
						Notify("Full Moon!", "The full moon has started.", 6)
					end
					lastFull = full

					local npcs = Workspace:FindFirstChild("NPCs")
					Loc.dealer = npcs and npcs:FindFirstChild("Advanced Fruit Dealer") or nil
					if CurrentSea ~= 3 then
						UI.infoSet("Mirage", "Sea 3 only")
					elseif Loc.mirage then
						UI.infoSet("Mirage", "SPAWNED!", GOOD)
						if not mirageSeen then
							mirageSeen = true
							Notify("Mirage Island", "Mirage Island is on this server!", 6)
						end
					else
						mirageSeen = false
						UI.infoSet("Mirage", "Not on server")
					end
					UI.infoSet("Fruit Dealer", Loc.dealer and "Present" or "-", Loc.dealer and GOOD or nil)
					task.wait(1)
				end
			end)

			local espStores = { fruit = {}, chest = {}, boss = {} }
			local BOSS_PREFIXES = {}
			for _, list in pairs(BOSS_LISTS) do
				for _, n in ipairs(list) do
					BOSS_PREFIXES[#BOSS_PREFIXES + 1] = string.lower(n)
				end
			end
			for _, n in ipairs({ "cursed captain", "cake prince", "dough king", "deandre", "diablo", "urban", "terrorshark" }) do
				BOSS_PREFIXES[#BOSS_PREFIXES + 1] = n
			end

			local function EspClear(store)
				for inst, e in pairs(store) do
					pcall(function()
						e.hl:Destroy()
						e.bb:Destroy()
					end)
					store[inst] = nil
				end
			end

			local function EspSync(store, targets, fillTr)
				local alive = {}
				for _, t in ipairs(targets) do
					alive[t.inst] = true
					local e = store[t.inst]
					if not e then
						local hl = Instance.new("Highlight")
						hl.Adornee = t.adornee
						hl.FillColor = Color3.new(1, 1, 1)
						hl.OutlineColor = Color3.new(1, 1, 1)
						hl.FillTransparency = fillTr
						hl.OutlineTransparency = 0
						hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
						hl.Parent = UI.espParent
						local bb = Instance.new("BillboardGui")
						bb.Adornee = t.adornee
						bb.Size = UDim2.fromOffset(180, 20)
						bb.StudsOffset = Vector3.new(0, 3, 0)
						bb.AlwaysOnTop = true
						bb.Parent = UI.espParent
						local lbl = Instance.new("TextLabel")
						lbl.Size = UDim2.fromScale(1, 1)
						lbl.BackgroundTransparency = 1
						lbl.TextColor3 = Color3.new(1, 1, 1)
						lbl.TextStrokeTransparency = 0.4
						lbl.Font = Enum.Font.GothamBold
						lbl.TextSize = 14
						lbl.Parent = bb
						e = { hl = hl, bb = bb, lbl = lbl }
						store[t.inst] = e
					end
					e.lbl.Text = t.label
				end
				for inst, e in pairs(store) do
					if not alive[inst] or not inst.Parent then
						pcall(function()
							e.hl:Destroy()
							e.bb:Destroy()
						end)
						store[inst] = nil
					end
				end
			end

			Spawn(function()
				while Alive do
					local _, hrp = GetCharacter()

					if State.fruitEsp then
						local targets = {}
						for _, f in ipairs(ScanDroppedFruits()) do
							local d = hrp and math.floor((f.part.Position - hrp.Position).Magnitude) or 0
							targets[#targets + 1] = { inst = f.instance, adornee = f.part, label = string.format("%s [%dm]", f.name, d) }
							if #targets >= 8 then
								break
							end
						end
						EspSync(espStores.fruit, targets, 0.5)
					else
						EspClear(espStores.fruit)
					end

					if State.chestEsp and hrp then
						local list = {}
						for _, c in ipairs(CollectionService:GetTagged("_ChestTagged")) do
							if c:IsDescendantOf(Workspace) and not c:GetAttribute("IsDisabled") then
								local part = ChestPart(c)
								if part then
									list[#list + 1] = { inst = c, adornee = part, d = (part.Position - hrp.Position).Magnitude }
								end
							end
						end
						table.sort(list, function(a, b)
							return a.d < b.d
						end)
						local targets = {}
						for i = 1, math.min(#list, 12) do
							local it = list[i]
							targets[#targets + 1] = { inst = it.inst, adornee = it.adornee, label = string.format("Chest [%dm]", math.floor(it.d)) }
						end
						EspSync(espStores.chest, targets, 0.7)
					else
						EspClear(espStores.chest)
					end
					if State.bossEsp then
						local targets = {}
						local en = Workspace:FindFirstChild("Enemies")
						if en then
							for _, mob in ipairs(en:GetChildren()) do
								if mob:IsA("Model") then
									local l = string.lower(mob.Name)
									local isBoss = false
									for _, p in ipairs(BOSS_PREFIXES) do
										if string.sub(l, 1, #p) == p then
											isBoss = true
											break
										end
									end
									local h = mob:FindFirstChildOfClass("Humanoid")
									local part = GetEnemyPart(mob)
									if isBoss and h and h.Health > 0 and part then
										local d = hrp and math.floor((part.Position - hrp.Position).Magnitude) or 0
										targets[#targets + 1] = { inst = mob, adornee = part, label = string.format("%s [%dm]", mob.Name, d) }
									end
								end
							end
						end
						EspSync(espStores.boss, targets, 0.6)
					else
						EspClear(espStores.boss)
					end
					task.wait(1)
				end
			end)

			Spawn(function()
				while Alive do
					if State.autoRandomFruit then
						local beli = GetData("Beli")
						if type(beli) == "number" and beli >= 25000 then
							Invoke("Cousin", "Buy")
						end
						task.wait(60)
					else
						task.wait(2)
					end
				end
			end)

			do
				local function BuildIslandList()
					local list = {}
					local wo = Workspace:FindFirstChild("_WorldOrigin") or Workspace:WaitForChild("_WorldOrigin", 3)
					local locs = wo and (wo:FindFirstChild("Locations") or wo:WaitForChild("Locations", 3))
					if locs then
						for _, c in ipairs(locs:GetChildren()) do
							local n = c.Name
							if not string.match(n, "^Island %d+$") and n ~= "Mirage Island" and PartPos(c) then
								list[#list + 1] = n
							end
						end
					end
					table.sort(list)
					return list
				end

				local list = BuildIslandList()
				Module.Pages.ISLANDS[1].Rows[1].options = (#list > 0) and list or { "(none)" }
				if not table.find(list, State.island) then
					State.island = list[1] or ""
				end

				UI.ButtonActions["Tween To Island"] = function()
					local locs = GetLocations()
					local obj = locs and locs:FindFirstChild(State.island)
					local pos = obj and PartPos(obj)
					if not pos then
						Notify("Islands", "Island marker not found: " .. tostring(State.island), 4)
						return
					end
					TweenToCFrame(CFrame.new(pos + Vector3.new(0, 60, 0)), "Island")
				end
				UI.ButtonActions["Print Islands"] = function()
					print("[WorthHUB] ---- Islands (" .. #list .. ") ----")
					for _, n in ipairs(list) do
						print(n)
					end
					Notify("Islands", #list .. " islands printed to the console (F9).", 4)
				end
			end


			local VIM = nil
			pcall(function()
				VIM = game:GetService("VirtualInputManager")
			end)
			local SKILL_KEYS = { Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V }
			Spawn(function()
				while Alive do
					if State.autoSkills and VIM then
						local char, hrp = GetCharacter()
						local tool = char and char:FindFirstChildOfClass("Tool")
						if tool and tool.ToolTip == "Melee" and hrp then
							local near = false
							local en = Workspace:FindFirstChild("Enemies")
							if en then
								for _, mob in ipairs(en:GetChildren()) do
									local r = mob:FindFirstChild("HumanoidRootPart")
									local h = mob:FindFirstChildOfClass("Humanoid")
									if r and h and h.Health > 0 and (r.Position - hrp.Position).Magnitude < 60 then
										near = true
										break
									end
								end
							end
							if near then
								for _, key in ipairs(SKILL_KEYS) do
									pcall(function()
										VIM:SendKeyEvent(true, key, false, game)
									end)
									task.wait(0.08)
									pcall(function()
										VIM:SendKeyEvent(false, key, false, game)
									end)
									task.wait(0.15)
								end
							end
						end
						task.wait(math.max(State.skillDelay, 300) / 1000)
					else
						task.wait(1)
					end
				end
			end)

			UI.ButtonActions["Tween Nearest Fruit"] = function()
				local _, hrp = GetCharacter()
				local best, bestD = nil, nil
				for _, f in ipairs(ScanDroppedFruits()) do
					local d = hrp and (f.part.Position - hrp.Position).Magnitude or 0
					if not bestD or d < bestD then
						best, bestD = f, d
					end
				end
				if not best then
					Notify("Fruit", "No fruit on the map.", 3)
					return
				end
				TweenToCFrame(CFrame.new(best.part.Position), "Island")
			end

			UI.ButtonActions["Tween Blue Gear"] = function()
				local gear = MirageAPI.FindBlueGear()
				if not gear then
					Notify("Mirage", "Blue Gear not found (no Mirage or not loaded yet).", 4)
					return
				end
				TweenToCFrame(CFrame.new(gear.Position), "Mirage")
			end

			UI.ButtonActions["Tween Fruit Dealer"] = function()
				local d = Loc.dealer
				local pos = d and PartPos(d)
				if not pos then
					Notify("Fruit Dealer", "Advanced Fruit Dealer is not on this server.", 4)
					return
				end
				TweenToCFrame(CFrame.new(pos + Vector3.new(0, 4, 0)), "Mirage")
			end

			local function Travel(remote, label)
				Notify("Travel", "Traveling to " .. label .. "...", 4)
				local ok = Invoke(remote)
				if not ok then
					Notify("Travel", "Command could not be sent.", 4)
				end
			end
			UI.ButtonActions["Travel Sea 1"] = function() Travel("TravelMain", "Sea 1") end
			UI.ButtonActions["Travel Sea 2"] = function() Travel("TravelDressrosa", "Sea 2") end
			UI.ButtonActions["Travel Sea 3"] = function() Travel("TravelZou", "Sea 3") end

			UI.ButtonActions["Buy Random Fruit"] = function()
				local ok, res = Invoke("Cousin", "Buy")
				Notify("Random Fruit", ok and ("Response: " .. tostring(res)) or "Command could not be sent.", 4)
			end
		end

		local THEME = {
			good = Color3.fromRGB(80, 230, 140),
			blue = Color3.fromRGB(100, 185, 255),
			warn = Color3.fromRGB(255, 196, 87),
			purple = Color3.fromRGB(180, 140, 255),
			grey = Color3.fromRGB(125, 130, 148),
			sub = Color3.fromRGB(158, 158, 166),
			text = Color3.fromRGB(242, 242, 246),
		}

		local lastStatusText = ""
		local ACTIVITY_KIND = { idle = "idle", autohop = "wait", scan = "wait", bossoff = "wait" }
		local function SetStatus(key, msg, color)
			if msg ~= lastStatusText then
				lastStatusText = msg
				UI.setStatus(msg)
			end
			UI.infoSet("Task", msg, color)
			UI.setActivity(msg, ACTIVITY_KIND[key] or "busy")
		end

		local noBossElapsed = 0

		UI.hooks.state = State
		UI.hooks.save = SaveConfig
		UI.hooks.onToggle = function(key)
			if key == "autoHop" then
				noBossElapsed = 0
			end
			if key == "autoTween" and not State.autoTween and not IsManualTweenActive() then
				StopMoveTween()
			end
			if key == "autoLevel" then
				Shared.levelReset = true
			end
		end

		UI.ButtonActions["Server Hop"] = function()
			Notify("Server Hop", "Use Hop Now in the TRAVEL tab for Blox Fruits.", 5)
		end

		UI.ButtonActions["Tween Ghost Ship"] = function()
			if activeTweenRef == "GhostShip" and activeMoveTween then
				StopMoveTween()
				return
			end
			local _, doorCf = GetGhostShipDoor()
			TweenToCFrame(doorCf, "GhostShip")
		end

		UI.ButtonActions["Tween Cafe"] = function()
			if activeTweenRef == "Cafe" and activeMoveTween then
				StopMoveTween()
				return
			end
			TweenToCFrame(GetCafeCFrame(), "Cafe")
		end

		UI.ButtonActions["Tween Mirage Island"] = function()
			if activeTweenRef == "Mirage" and activeMoveTween then
				StopMoveTween()
				return
			end
			local pos = Loc.mirage and PartPos(Loc.mirage)
			if not pos then
				Notify("Mirage", "There is no Mirage Island on this server.", 3)
				return
			end
			TweenToCFrame(CFrame.new(pos + Vector3.new(0, MIRAGE_HOVER, 0)), "Mirage")
		end

		UI.ButtonActions["Hop Now"] = function()
			hopCooldownUntil = 0
			HopServer(true)
		end

		UI.ButtonActions["Exit Cursed Ship"] = function()
			ExitCursedShip()
		end

		UI.ButtonActions["Stop Tween"] = function()
			StopMoveTween()
		end

		local function Shutdown()
			if not Alive then
				return
			end
			Alive = false
			env.CursedCaptainTrackerActive = false
			SaveConfig()
			StopMoveTween()
			ApplyNoclip(false)
			pcall(function()
				local map = Workspace:FindFirstChild("Map")
				local w = map and map:FindFirstChild("WaterBase-Plane")
				if w and waterOrig then
					w.Size = waterOrig
					waterOrig = nil
				end
			end)
			for _, c in ipairs(Connections) do
				pcall(function()
					c:Disconnect()
				end)
			end
			for _, t in ipairs(Threads) do
				pcall(task.cancel, t)
			end
			env.CursedCaptainShutdown = nil
		end
		env.CursedCaptainShutdown = Shutdown

		Spawn(function()
			if AUTO_TEAM == "" then
				return
			end
			local t0 = os.clock()
			while Alive and LocalPlayer.Team == nil and os.clock() - t0 < 25 do
				Invoke("SetTeam", AUTO_TEAM)
				task.wait(2)
			end
		end)

		local function GetNextSpawnText(bossHere, clockTime, isNight)
			if bossHere then
				return "Here right now!"
			end
			if isNight then
				return "Night window active"
			end
			local hoursLeft = 18 - clockTime
			if hoursLeft > 0 then
				local h = math.floor(hoursLeft)
				local m = math.floor((hoursLeft - h) * 60)
				return string.format("18:00  (in %dh %dm)", h, m)
			end
			return "Tonight 18:00"
		end

		local function Info(key, msg, color)
			UI.infoSet(key, msg, color)
		end

		Spawn(function()
			local totalElapsedDays = 0
			local clock0 = Lighting.ClockTime
			local wasNight = (clock0 >= 18 or clock0 < 6)
			local bossNotified = false
			local lastFruitSummary = ""
			local rsOnlyElapsed = 0
			local lastTick = os.clock()
			local browserPrepared = false

			while Alive do
				local now = os.clock()
				local dt = now - lastTick
				lastTick = now

				if not browserPrepared and State.autoHop and now - startedAt > 1 then
					browserPrepared = true
					task.spawn(function()
						pcall(GetBrowserRoot, true)
					end)
				end

				local clockTime = Lighting.ClockTime
				local hours = math.floor(clockTime)
				local minutes = math.floor((clockTime - hours) * 60)
				local isNight = clockTime >= 18 or clockTime < 6
				if isNight and not wasNight then
					totalElapsedDays = totalElapsedDays + 1
					Notify("Night Spawn Window", "Day " .. totalElapsedDays .. " • Boss spawns at 18:00!", 5)
				end
				wasNight = isNight

				local bossModel = FindCursedCaptainModel()
				local inRS = ReplicatedStorage:FindFirstChild("Cursed Captain") ~= nil
				if bossModel == nil and inRS then
					rsOnlyElapsed = rsOnlyElapsed + dt
				else
					rsOnlyElapsed = 0
				end
				local bossHere = bossModel ~= nil or (inRS and rsOnlyElapsed < RS_ONLY_GRACE)
				Shared.bossHere = bossHere

				Info("Time", string.format("%02d:%02d  •  %s  •  Day %d", hours, minutes, isNight and "Night" or "Day", totalElapsedDays))
				Info("Next Spawn", GetNextSpawnText(bossHere, clockTime, isNight), bossHere and THEME.good or THEME.text)
				Info("Location", Loc.name, Loc.inShip and THEME.purple or (Loc.inRaid and THEME.warn or THEME.text))
				local lvl = GetData("Level")
				Info("Level", lvl and tostring(lvl) or "?")
				Info("Sea", CurrentSea > 0 and ("Sea " .. CurrentSea) or "Unknown")
				local boatObj = MirageAPI.GetMyBoat and MirageAPI.GetMyBoat()
				Info("Boat", boatObj and boatObj.Name or "None", boatObj and THEME.good or nil)
				local rs = RaidAPI.state
				Info("Raid", rs.active and "In progress" or (Loc.raidExists and "Other raid" or "Idle"), rs.active and THEME.warn or nil)
				Info("Raid Island", rs.active and (tostring(rs.island) .. "/5") or "-")
				Info("Mobs Left", rs.active and tostring(rs.mobsLeft or 0) or "-")
				local hasChip = RaidAPI.HasChip and RaidAPI.HasChip(GetCharacter()) or false
				Info("Chip", hasChip and "Owned" or "None", hasChip and THEME.good or nil)
				Info("Beli", "$" .. Fmt(GetData("Beli")))
				Info("Fragments", Fmt(GetData("Fragments")))

				local fruits = ScanDroppedFruits()
				local nearestFruit = nil
				local _, hrp = GetCharacter()

				if #fruits > 0 then
					local names = {}
					local bestDist = math.huge
					for _, f in ipairs(fruits) do
						table.insert(names, f.name)
						if hrp then
							local d = (f.part.Position - hrp.Position).Magnitude
							if d < bestDist then
								bestDist = d
								nearestFruit = f
							end
						else
							nearestFruit = nearestFruit or f
						end
					end
					local summary = table.concat(names, ", ")
					Info("Fruit", "FOUND: " .. summary, THEME.good)
					if summary ~= lastFruitSummary then
						lastFruitSummary = summary
						Notify("Fruit Spawned!", "On the map: " .. summary, 7)
					end
				else
					Info("Fruit", "None on map", THEME.sub)
					lastFruitSummary = ""
					if typeof(activeTweenRef) == "Instance" then
						StopMoveTween()
					end
				end

				Shared.fruitBusy = State.autoTween and #fruits > 0 and not Loc.inRaid
				local manual = IsManualTweenActive()
				local insideShip = Loc.inShip

				if State.autoTween and not bossHere and not manual and not Loc.inRaid and nearestFruit and hrp then
					local target = nearestFruit.part.Position
					local dist = (hrp.Position - target).Magnitude
					if insideShip and dist > 1500 then
						ExitCursedShip()
					elseif not exiting then
						if dist > 5 then
							TweenToCFrame(CFrame.new(target), nearestFruit.instance)
						else
							if typeof(activeTweenRef) == "Instance" then
								StopMoveTween()
							end
							RequestNoclip(0.5)
							TouchPart(hrp, nearestFruit.part)
						end
					end
				end

				if bossHere then
					noBossElapsed = 0

					if not bossNotified then
						bossNotified = true
						Notify("Cursed Captain Found!", "Heading to the ship and locking onto the boss!", 6)
					end

					if State.autoBossFarm then
						SetStatus(
							insideShip and "boss" or "enter",
							insideShip and "HOVERING BOSS + FAST AURA" or "ENTERING CURSED SHIP",
							insideShip and THEME.good or THEME.purple
						)
					else
						SetStatus("bossoff", "BOSS HERE (FARM OFF)", THEME.warn)
					end

					if State.autoBossFarm and not manual and hrp and not exiting then
						local doorPart, doorCf = GetGhostShipDoor()
						local headPart = bossModel and GetBossHeadPart(bossModel)
						local distShip = (doorCf.Position - hrp.Position).Magnitude

						if not insideShip then
							if distShip > 22 then
								TweenToCFrame(doorCf, "BossShipRoute")
							else
								TouchDoor(hrp, doorPart)
							end
						elseif headPart then
							local distHead = (headPart.Position - hrp.Position).Magnitude
							if distHead > BOSS_LOCK_RANGE then
								TweenToCFrame(CFrame.new(headPart.Position + Vector3.new(0, BOSS_HOVER_HEIGHT, 0)), "BossHeadRoute")
							end
						end
					end
				else
					if bossNotified then
						bossNotified = false
						Notify("Cursed Captain", "Boss cleared. Continuing...", 5)
					end

					if activeTweenRef == "BossShipRoute" or activeTweenRef == "BossHeadRoute" then
						StopMoveTween()
					end

					local inGrace = (now - startedAt) < STARTUP_GRACE
					local objective = (State.mirageFinder and CurrentSea == 3 and Loc.mirage ~= nil)
						or (State.bossHunter and Shared.hunterBoss ~= nil)

					if isHopping then
						noBossElapsed = 0
						SetStatus("hopping", "HOPPING SERVER...", THEME.warn)
					elseif exiting then
						noBossElapsed = 0
						SetStatus("exit", "EXITING CURSED SHIP (PORTAL)", THEME.purple)
					elseif manual then
						SetStatus("manual", "MANUAL TWEEN", THEME.purple)
					elseif Shared.fruitBusy then
						noBossElapsed = 0
						SetStatus("fruit", "COLLECTING FRUIT", THEME.warn)
					elseif Shared.extraBusy or objective then
						noBossElapsed = 0
						SetStatus("extra", (Shared.extraStatus ~= "") and Shared.extraStatus or "OBJECTIVE FOUND", THEME.purple)
					elseif State.autoHop then
						if not inGrace and now >= hopCooldownUntil then
							noBossElapsed = noBossElapsed + dt
						end
						local left = math.max(0, math.ceil(AUTO_HOP_WAIT_SECONDS - noBossElapsed))
						if inGrace then
							SetStatus("scan", "SCANNING SERVER...", THEME.blue)
						else
							SetStatus("autohop", string.format("NO TARGET • HOP IN %ds", left), THEME.blue)
						end
						if noBossElapsed >= AUTO_HOP_WAIT_SECONDS then
							noBossElapsed = 0
							HopServer(false)
						end
					else
						noBossElapsed = 0
						SetStatus("idle", "IDLE (nothing enabled)", THEME.grey)
					end
				end

				task.wait(0.35)
			end
		end)

		do
			local CollectionService = game:GetService("CollectionService")

			do
				local FULL_ID = "9709149431"
				local MOON_FILE = "WorthHUB_moon.json"
				local known = {}
				local saved = ReadJson(MOON_FILE)
				if saved and type(saved.ids) == "table" then
					for k, v in pairs(saved.ids) do
						if type(v) == "number" then
							known[tostring(k)] = v
						end
					end
				end
				known[FULL_ID] = 8
				local lastId, phase = nil, nil

				function MoonAPI.get()
					local sky = Lighting:FindFirstChildOfClass("Sky")
					local tex = sky and sky.MoonTextureId or ""
					local id = string.match(tex, "(%d+)")
					local full = id == FULL_ID
					if id then
						if known[id] then
							phase = known[id]
						elseif lastId and phase and id ~= lastId then
							local nextPhase = phase % 8 + 1
							if nextPhase ~= 8 then
								phase = nextPhase
								known[id] = phase
								WriteJson(MOON_FILE, { ids = known })
							else
								phase = nil
							end
						else
							phase = nil
						end
						lastId = id
					end
					return full, phase
				end
			end

			local enemies = {}
			local function RefreshEnemies()
				local list = {}
				local en = Workspace:FindFirstChild("Enemies")
				if en then
					for _, m in ipairs(en:GetChildren()) do
						if m:IsA("Model") then
							local h = m:FindFirstChildOfClass("Humanoid")
							if h and h.Health > 0 then
								list[#list + 1] = { l = string.lower(m.Name), h = h, name = m.Name }
							end
						end
					end
				end
				enemies = list
			end

			local function FindEntry(prefix)
				for _, e in ipairs(enemies) do
					if string.sub(e.l, 1, #prefix) == prefix then
						return e
					end
				end
				return nil
			end

			local function BossCheck(name)
				local pfx = string.lower(name)
				return function()
					local e = FindEntry(pfx)
					if e then
						return true, string.format("Alive  ·  HP %d%%", math.floor(e.h.Health / math.max(e.h.MaxHealth, 1) * 100))
					end
					return false, "Not spawned"
				end
			end

			local Inv = {}
			local CakeInfo = { left = nil, total = nil, text = nil }
			local EliteProgress = nil

			Spawn(function()
				while Alive do
					local ok, inv = Invoke("getInventory")
					if ok and type(inv) == "table" then
						local set = {}
						for _, it in pairs(inv) do
							if type(it) == "table" and type(it.Name) == "string" then
								set[string.lower(it.Name)] = true
							end
						end
						Inv = set
					end
					if CurrentSea == 3 then
						local ok2, res = Invoke("CakePrinceSpawner", true)
						if ok2 and type(res) == "string" then
							CakeInfo.text = res
							local a, b = string.match(res, "(%d+)%s*/%s*(%d+)")
							if a then
								CakeInfo.total = tonumber(b)
								CakeInfo.left = tonumber(b) - tonumber(a)
							else
								local n = string.match(res, "(%d+)")
								CakeInfo.left = n and tonumber(n) or nil
								CakeInfo.total = nil
							end
						end
						local ok3, p = Invoke("EliteHunter", "Progress")
						if ok3 and type(p) == "number" then
							EliteProgress = p
						end
					end
					task.wait(25)
				end
			end)

			local namedCache = {}
			local function NamedIsland(keyword)
				local c = namedCache[keyword]
				if c and os.clock() - c.at < 3 then
					return c.found
				end
				local found = nil
				local function scan(folder)
					if not folder then
						return
					end
					for _, ch in ipairs(folder:GetChildren()) do
						if string.find(string.lower(ch.Name), keyword, 1, true) then
							found = ch.Name
							return
						end
					end
				end
				scan(GetLocations())
				if not found then
					scan(Workspace:FindFirstChild("Map"))
				end
				namedCache[keyword] = { at = os.clock(), found = found }
				return found
			end

			local function NpcContains(keyword)
				local npcs = Workspace:FindFirstChild("NPCs")
				if npcs then
					for _, c in ipairs(npcs:GetChildren()) do
						if string.find(string.lower(c.Name), keyword, 1, true) then
							return c.Name
						end
					end
				end
				return nil
			end

			local function Frac(a, b)
				return math.clamp(a / b, 0, 1)
			end

			local CHECKS = {}
			for _, list in pairs(BOSS_LISTS) do
				for _, n in ipairs(list) do
					CHECKS[n] = BossCheck(n)
				end
			end

			CHECKS["Fruit On Map"] = function()
				local f = ScanDroppedFruits()
				if #f > 0 then
					local names = {}
					for i = 1, math.min(2, #f) do
						names[#names + 1] = f[i].name
					end
					return true, table.concat(names, ", ")
				end
				return false, "None"
			end

			CHECKS["Chests On Map"] = function()
				local n = 0
				for _, c in ipairs(CollectionService:GetTagged("_ChestTagged")) do
					if c:IsDescendantOf(Workspace) and not c:GetAttribute("IsDisabled") then
						n = n + 1
					end
				end
				return n > 0, n > 0 and (n .. " chests") or "None"
			end

			CHECKS["Night Time"] = function()
				local t = Lighting.ClockTime
				local night = t >= 18 or t < 6
				return night, string.format("%02d:%02d", math.floor(t), math.floor((t % 1) * 60))
			end

			CHECKS["Full Moon"] = function()
				local full, phase = MoonAPI.get()
				if full then
					return true, "8/8", 1
				end
				if phase then
					return false, phase .. "/8", phase / 8
				end
				return false, "Learning phases..."
			end

			CHECKS["Fruit Dealer"] = function()
				local n = NpcContains("fruit dealer")
				return n ~= nil, n or "Not on server"
			end

			CHECKS["Second Sea Unlocked"] = function()
				local lv = GetData("Level")
				if type(lv) ~= "number" then
					return nil, "Level unknown"
				end
				return lv >= 700, "Lv " .. lv .. " / 700", Frac(lv, 700)
			end
			CHECKS["Third Sea Unlocked"] = function()
				local lv = GetData("Level")
				if type(lv) ~= "number" then
					return nil, "Level unknown"
				end
				return lv >= 1500, "Lv " .. lv .. " / 1500", Frac(lv, 1500)
			end

			CHECKS["Cursed Captain"] = function()
				if Shared.bossHere then
					return true, "Alive"
				end
				return false, "Not spawned"
			end
			CHECKS["Cursed Ship"] = function()
				local part = GetGhostShipDoor()
				return part ~= nil, part and "Loaded" or "Not found"
			end
			CHECKS["Spawn Window"] = function()
				local t = Lighting.ClockTime
				local night = t >= 18 or t < 6
				if night then
					return true, "Night window active"
				end
				local left = 18 - t
				return false, string.format("18:00 in %dh %dm", math.floor(left), math.floor((left % 1) * 60))
			end

			CHECKS["Raid Lab Loaded"] = function()
				local map = Workspace:FindFirstChild("Map")
				local holder = map and (map:FindFirstChild("CircleIsland") or map:FindFirstChild("Boat Castle"))
				local ok = holder ~= nil and holder:FindFirstChild("RaidSummon2") ~= nil
				return ok, ok and "Loaded" or "Not loaded (go closer)"
			end
			CHECKS["Raid Active"] = function()
				local rs = RaidAPI.state
				if rs.active then
					return true, string.format("Island %d/5  ·  %d mobs", rs.island or 0, rs.mobsLeft or 0), (rs.island or 0) / 5
				end
				if Loc.raidExists then
					return false, "Another raid is running"
				end
				return false, "Idle"
			end
			CHECKS["Raid Chip Owned"] = function()
				local has = RaidAPI.HasChip and RaidAPI.HasChip(LocalPlayer.Character) or false
				return has, has and "Special Microchip" or "None"
			end
			CHECKS["Fragments"] = function()
				local f = GetData("Fragments")
				if type(f) ~= "number" then
					return nil, "Unknown"
				end
				return f > 0, Fmt(f)
			end
			CHECKS["Fist of Darkness"] = function()
				local has = Inv["fist of darkness"] == true
				return has, has and "Owned" or "Not owned"
			end

			CHECKS["Cake Prince Spawned"] = BossCheck("Cake Prince")
			CHECKS["Dough King Spawned"] = BossCheck("Dough King")
			CHECKS["Cake Prince Kills Left"] = function()
				if FindEntry("cake prince") then
					return true, "Cake Prince is alive"
				end
				if CakeInfo.left == nil then
					return nil, "Unknown (talk to the Cake Land NPC)"
				end
				if CakeInfo.left <= 0 then
					return true, "Ready to spawn"
				end
				local frac = CakeInfo.total and (1 - CakeInfo.left / CakeInfo.total) or nil
				return false, CakeInfo.left .. " left", frac
			end
			CHECKS["Sweet Chalice"] = function()
				local has = Inv["sweet chalice"] == true
				return has, has and "Owned" or "Not owned"
			end

			CHECKS["Elite Boss Spawned"] = function()
				for _, n in ipairs({ "deandre", "diablo", "urban" }) do
					local e = FindEntry(n)
					if e then
						return true, e.name
					end
				end
				return false, "Not spawned"
			end
			CHECKS["Elite Quest Active"] = function()
				local main = PlayerGui:FindFirstChild("Main")
				local q = main and main:FindFirstChild("Quest")
				if q and q:IsA("GuiObject") and q.Visible then
					for _, d in ipairs(q:GetDescendants()) do
						if d:IsA("TextLabel") and string.find(string.lower(d.Text), "elite", 1, true) then
							return true, "Active"
						end
					end
				end
				return false, "No elite quest"
			end
			CHECKS["Elite Defeated"] = function()
				if EliteProgress == nil then
					return nil, "Unknown"
				end
				return EliteProgress > 0, EliteProgress .. " defeated"
			end

			CHECKS["Mirage Island"] = function()
				local ok = Loc.mirage ~= nil
				return ok, ok and "Spawned" or "Not on server"
			end
			CHECKS["Blue Gear"] = function()
				local g = MirageAPI.FindBlueGear and MirageAPI.FindBlueGear()
				return g ~= nil, g and "Found" or "Not found"
			end
			CHECKS["Prehistoric Island"] = function()
				local n = NamedIsland("prehistoric")
				return n ~= nil, n and "Spawned" or "Not on server"
			end
			CHECKS["Kitsune Island"] = function()
				local n = NamedIsland("kitsune")
				return n ~= nil, n and "Spawned" or "Not on server"
			end
			CHECKS["Sea Beast"] = function()
				local sb = Workspace:FindFirstChild("SeaBeasts")
				local n = sb and #sb:GetChildren() or 0
				return n > 0, n > 0 and (n .. " active") or "None"
			end
			CHECKS["Terrorshark"] = function()
				if FindEntry("terrorshark") then
					return true, "Alive"
				end
				local sb = Workspace:FindFirstChild("SeaBeasts")
				if sb then
					for _, c in ipairs(sb:GetChildren()) do
						if string.find(string.lower(c.Name), "terrorshark", 1, true) then
							return true, "Alive"
						end
					end
				end
				return false, "Not spawned"
			end

			local CUR_PREFIXES = {}
			for _, n in ipairs(BOSS_LISTS[CurrentSea] or {}) do
				CUR_PREFIXES[#CUR_PREFIXES + 1] = string.lower(n)
			end
			if CurrentSea == 2 then
				CUR_PREFIXES[#CUR_PREFIXES + 1] = "cursed captain"
			elseif CurrentSea == 3 then
				for _, n in ipairs({ "cake prince", "dough king", "deandre", "diablo", "urban", "terrorshark" }) do
					CUR_PREFIXES[#CUR_PREFIXES + 1] = n
				end
			end

			CHECKS["Bosses Alive"] = function()
				local names, seen = {}, {}
				for _, e in ipairs(enemies) do
					for _, p in ipairs(CUR_PREFIXES) do
						if string.sub(e.l, 1, #p) == p then
							if not seen[e.name] then
								seen[e.name] = true
								names[#names + 1] = e.name
							end
							break
						end
					end
				end
				if #names == 0 then
					return false, "None alive"
				end
				local shown = {}
				for i = 1, math.min(3, #names) do
					shown[i] = names[i]
				end
				return true, #names .. "  ·  " .. table.concat(shown, ", ")
			end

			CHECKS["Events Active"] = function()
				local list = {}
				if MoonAPI.get() then
					list[#list + 1] = "Full Moon"
				end
				if #ScanDroppedFruits() > 0 then
					list[#list + 1] = "Fruit"
				end
				if RaidAPI.state.active or Loc.raidExists then
					list[#list + 1] = "Raid"
				end
				local sb = Workspace:FindFirstChild("SeaBeasts")
				if sb and #sb:GetChildren() > 0 then
					list[#list + 1] = "Sea Beast"
				end
				if FindEntry("terrorshark") then
					list[#list + 1] = "Terrorshark"
				end
				if CurrentSea == 2 and Shared.bossHere then
					list[#list + 1] = "Cursed Captain"
				end
				if CurrentSea == 3 then
					if Loc.mirage then
						list[#list + 1] = "Mirage"
					end
					if NamedIsland("prehistoric") then
						list[#list + 1] = "Prehistoric"
					end
					if NamedIsland("kitsune") then
						list[#list + 1] = "Kitsune"
					end
				end
				if #list == 0 then
					return false, "Nothing active"
				end
				return true, table.concat(list, ", ")
			end

			CHECKS["Raid State"] = function()
				if CurrentSea < 2 then
					return nil, "No raids in Sea 1"
				end
				local rs = RaidAPI.state
				if rs.active then
					return true, string.format("Farming  ·  Island %d/5  ·  %d mobs", rs.island or 0, rs.mobsLeft or 0), (rs.island or 0) / 5
				end
				if Loc.raidExists then
					return true, State.autoRaid and "Raid running nearby" or "Raid running (Auto Raid off)"
				end
				return false, State.autoRaid and "Waiting to start" or "Auto Raid off"
			end

			CHECKS["Melee Equipped"] = function()
				local c = LocalPlayer.Character
				local t = c and c:FindFirstChildOfClass("Tool")
				local ok = t ~= nil and t.ToolTip == "Melee"
				return ok, ok and t.Name or "Equip your Melee"
			end

			local COMMON_SET = {}
			for _, n in ipairs(COMMON) do
				COMMON_SET[n] = true
			end
			local ALWAYS_SET = {}
			for _, n in ipairs(ALWAYS) do
				ALWAYS_SET[n] = true
			end
			local mine = {}
			for _, n in ipairs(SEA_NAMES[CurrentSea] or {}) do
				mine[n] = true
			end

			Spawn(function()
				while Alive do
					RefreshEnemies()
					for name, fn in pairs(CHECKS) do
						if COMMON_SET[name] or ALWAYS_SET[name] or mine[name] then
							local ok, a, b, c = pcall(fn)
							if ok then
								UI.statusSet(name, a, b, c)
							end
						end
					end
					for sea = 1, 3 do
						if sea ~= CurrentSea then
							for _, n in ipairs(SEA_NAMES[sea]) do
								if not mine[n] and not COMMON_SET[n] then
									UI.statusSet(n, nil, "Not in Sea " .. sea)
								end
							end
						end
					end
					task.wait(1)
				end
			end)
		end

		do
			local pages = Module.Pages
			local cards = {
				{ Title = "RIGHT NOW", Icon = "◈", Sub = "Current sea", Rows = {
					{ type = "status", name = "Bosses Alive" },
					{ type = "status", name = "Events Active" },
					{ type = "status", name = "Raid State" },
					{ type = "status", name = "Melee Equipped" },
				} },
			}
			for _, c in ipairs(pages.OVERVIEW) do
				cards[#cards + 1] = c
			end
			local seaCards = CurrentSea > 0 and pages["SEA " .. CurrentSea] or nil
			if seaCards then
				for _, c in ipairs(seaCards) do
					cards[#cards + 1] = c
				end
			end
			pages.STATUS = cards
			pages.OVERVIEW, pages["SEA 1"], pages["SEA 2"], pages["SEA 3"] = nil, nil, nil, nil
		end
		Module.StartTab = "STATUS"


		if CurrentSea > 0 then
			UI.hooks.sea = CurrentSea
			for _, cards in pairs(Module.Pages) do
				for _, card in ipairs(cards) do
					for _, rd in ipairs(card.Rows) do
						if rd.req and rd.key and not table.find(rd.req, CurrentSea) then
							State[rd.key] = false
						end
					end
				end
			end
			task.delay(2, function()
				Notify("Sea " .. CurrentSea, "Features not available in this sea were disabled.", 4)
			end)
		end

		return Shutdown

	end,
}

Module.Pages.STATUS = Module.Pages.OVERVIEW

return Module
