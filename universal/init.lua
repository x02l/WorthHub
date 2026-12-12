return {
	Name = "Universal",

	Tabs = {
		{ Name = "COMBAT", Section = "Gameplay" },
		{ Name = "VISUALS", Section = "Gameplay" },
		{ Name = "MOVEMENT", Section = "Gameplay" },
		{ Name = "PLAYER", Section = "Gameplay" },
		{ Name = "WORLD", Section = "Gameplay" },
		{ Name = "UTILITIES", Section = "Utilities" },
	},

	Pages = {
		UTILITIES = {
			{ Title = "UTILITIES", Icon = "◈", Sub = "Works in any game", Rows = {
				{ type = "toggle", name = "Anti-AFK" },
				{ type = "toggle", name = "Auto Rejoin" },
				{ type = "toggle", name = "FPS Unlocker" },
				{ type = "dropdown", name = "FPS Cap", key = "fpsCap", store = "set", options = { "60", "120", "240", "Unlimited" } },
				{ type = "toggle", name = "FPS Booster" },
			} },
			{ Title = "EXECUTOR SUPPORT", Icon = "⁝", Sub = "Function check", Rows = {
				{ type = "info", name = "firetouchinterest" },
				{ type = "info", name = "fireclickdetector" },
				{ type = "info", name = "fireproximityprompt" },
				{ type = "info", name = "getconnections" },
				{ type = "info", name = "sethiddenproperty" },
				{ type = "info", name = "queue_on_teleport" },
				{ type = "info", name = "setclipboard" },
				{ type = "info", name = "setfpscap" },
				{ type = "info", name = "writefile / readfile" },
			} },
		},
		COMBAT = {
			{ Title = "AIM ASSIST", Icon = "◎", Sub = "Camera aimbot", Rows = {
				{ type = "toggle", name = "Aimbot Enabled" },
				{ type = "dropdown", name = "Aim Key", default = "Right Mouse", options = { "Right Mouse", "Left Shift", "Always" } },
				{ type = "dropdown", name = "Aim Part", default = "Head", options = { "Head", "Torso" } },
				{ type = "slider", name = "FOV Radius", min = 30, max = 500, default = 150 },
				{ type = "slider", name = "Smoothness", min = 1, max = 95, default = 25 },
				{ type = "toggle", name = "Show FOV Circle" },
				{ type = "toggle", name = "Wall Check" },
				{ type = "toggle", name = "Aim Team Check" },
			} },
			{ Title = "HITBOX", Icon = "◉", Sub = "Expand enemy hitboxes", Rows = {
				{ type = "toggle", name = "Hitbox Expander" },
				{ type = "slider", name = "Hitbox Size", min = 2, max = 30, default = 8 },
				{ type = "toggle", name = "Hitbox Team Check" },
			} },
		},
		VISUALS = {
			{ Title = "PLAYER ESP", Icon = "◉", Sub = "See players", Rows = {
				{ type = "toggle", name = "Player ESP" },
				{ type = "dropdown", name = "Box Style", default = "Outline", options = { "Outline", "Fill", "Both" } },
				{ type = "toggle", name = "Name Tags" },
				{ type = "toggle", name = "Health Bar" },
				{ type = "toggle", name = "Show Distance" },
				{ type = "toggle", name = "ESP Team Check" },
				{ type = "slider", name = "Max Distance", min = 100, max = 5000, default = 1500 },
			} },
		},
		MOVEMENT = {
			{ Title = "SPEED & JUMP", Icon = "▷", Sub = "Character movement", Rows = {
				{ type = "toggle", name = "Speed Hack" },
				{ type = "slider", name = "WalkSpeed Value", min = 16, max = 250, default = 60 },
				{ type = "toggle", name = "Jump Power" },
				{ type = "slider", name = "Jump Power Value", min = 50, max = 300, default = 100 },
				{ type = "toggle", name = "Infinite Jump" },
				{ type = "toggle", name = "Bunny Hop" },
			} },
			{ Title = "TRAVEL", Icon = "✲", Sub = "Fly / noclip", Rows = {
				{ type = "toggle", name = "No Clip" },
				{ type = "toggle", name = "Fly" },
				{ type = "slider", name = "Fly Speed", min = 20, max = 250, default = 70 },
				{ type = "toggle", name = "Click Teleport" },
			} },
		},
		PLAYER = {
			{ Title = "CHARACTER", Icon = "℗", Sub = "Self", Rows = {
				{ type = "toggle", name = "God Mode" },
				{ type = "button", name = "Reset Character" },
				{ type = "button", name = "Sit" },
			} },
			{ Title = "CAMERA", Icon = "◎", Sub = "View", Rows = {
				{ type = "dropdown", name = "Field of View", default = "Default", options = { "Default", "70", "80", "90", "100", "110", "120" } },
				{ type = "slider", name = "Camera Zoom", min = 10, max = 1000, default = 128 },
			} },
		},
		WORLD = {
			{ Title = "LIGHTING", Icon = "◆", Sub = "Visibility", Rows = {
				{ type = "toggle", name = "Fullbright" },
				{ type = "toggle", name = "No Fog" },
				{ type = "toggle", name = "No Shadows" },
				{ type = "dropdown", name = "Time Changer", default = "Default", options = { "Default", "Morning", "Noon", "Evening", "Night", "Midnight" } },
				{ type = "slider", name = "Ambient Brightness", min = 0, max = 5, default = 2, dec = 1 },
			} },
			{ Title = "PHYSICS", Icon = "▷", Sub = "World", Rows = {
				{ type = "slider", name = "Gravity", min = 20, max = 400, default = 196 },
			} },
		},
	},

	Start = function(UI)
		local Players = game:GetService("Players")
		local RunService = game:GetService("RunService")
		local UserInputService = game:GetService("UserInputService")
		local Lighting = game:GetService("Lighting")
		local Workspace = game:GetService("Workspace")
		local TeleportService = game:GetService("TeleportService")
		local VirtualUser = game:GetService("VirtualUser")

		local new, stroke = UI.new, UI.stroke
		local LocalPlayer = Players.LocalPlayer
		local Alive = true
		local conns = {}
		local function track(c)
			conns[#conns + 1] = c
			return c
		end
		local function notify(t, m, d)
			pcall(UI.notify, t, m, d)
		end

		local TA, SA, DA, BA = UI.ToggleActions, UI.SliderActions, UI.DropdownActions, UI.ButtonActions

		local S = {
			speed = false, speedVal = 60, jump = false, jumpVal = 100, infJump = false, bhop = false,
			noclip = false, fly = false, flySpeed = 70, clickTp = false, god = false,
			fov = nil,
			esp = false, espStyle = "Outline", espName = false, espHealth = false, espDistShow = false,
			espTeam = false, espMax = 1500,
			aim = false, aimFov = 150, aimShow = false, aimWall = false, aimTeam = false,
			aimPart = "Head", aimKey = "Right Mouse", aimSmooth = 25,
			hitbox = false, hitSize = 8, hitTeam = false,
			fullbright = false, noFog = false, noShadows = false, clock = nil, bright = nil, gravity = nil,
			afk = false, autoRejoin = false, fpsUnlock = false, fpsCap = 0, boost = false,
		}

		local function getChar()
			local c = LocalPlayer.Character
			if not c then return nil end
			return c, c:FindFirstChild("HumanoidRootPart"), c:FindFirstChildOfClass("Humanoid")
		end

		local function sameTeam(plr)
			return plr.Team ~= nil and plr.Team == LocalPlayer.Team
		end

		local orig = { gravity = Workspace.Gravity }

		TA["Speed Hack"] = function(on)
			local _, _, hum = getChar()
			if on then
				if hum then orig.walk = hum.WalkSpeed end
				S.speed = true
			else
				S.speed = false
				if hum then hum.WalkSpeed = orig.walk or 16 end
			end
		end
		SA["WalkSpeed Value"] = function(v) S.speedVal = v end

		TA["Jump Power"] = function(on)
			local _, _, hum = getChar()
			if on then
				if hum then orig.jump = hum.JumpPower end
				S.jump = true
			else
				S.jump = false
				if hum then hum.JumpPower = orig.jump or 50 end
			end
		end
		SA["Jump Power Value"] = function(v) S.jumpVal = v end

		TA["Infinite Jump"] = function(on) S.infJump = on end
		TA["Bunny Hop"] = function(on) S.bhop = on end
		TA["No Clip"] = function(on) S.noclip = on end
		TA["Click Teleport"] = function(on)
			S.clickTp = on
			if on then notify("Click Teleport", "Hold CTRL and left click to teleport.", 3) end
		end
		TA["God Mode"] = function(on)
			S.god = on
			if on then notify("God Mode", "Client-side healing. Works only if the game has no server-side damage.", 4) end
		end

		track(UserInputService.JumpRequest:Connect(function()
			if S.infJump then
				local _, _, hum = getChar()
				if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
			end
		end))

		track(UserInputService.InputBegan:Connect(function(input, gp)
			if gp or not S.clickTp then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
				local _, hrp = getChar()
				local mouse = LocalPlayer:GetMouse()
				if hrp and mouse and mouse.Hit then
					hrp.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0))
				end
			end
		end))

		local flyObjs = nil
		local function stopFly()
			if flyObjs then
				for _, o in ipairs(flyObjs) do pcall(function() o:Destroy() end) end
				flyObjs = nil
			end
			local _, _, hum = getChar()
			if hum then hum.PlatformStand = false end
		end
		local function startFly()
			local _, hrp, hum = getChar()
			if not hrp or not hum then return end
			stopFly()
			local bv = Instance.new("BodyVelocity")
			bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
			bv.Velocity = Vector3.zero
			bv.Parent = hrp
			local bg = Instance.new("BodyGyro")
			bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
			bg.P = 9e4
			bg.CFrame = hrp.CFrame
			bg.Parent = hrp
			hum.PlatformStand = true
			flyObjs = { bv, bg }
		end
		TA["Fly"] = function(on)
			S.fly = on
			if on then
				startFly()
				notify("Fly", "WASD to move, Space to go up, Ctrl to go down.", 4)
			else
				stopFly()
			end
		end
		SA["Fly Speed"] = function(v) S.flySpeed = v end

		track(RunService.RenderStepped:Connect(function()
			local cam = Workspace.CurrentCamera
			if S.fly then
				local _, hrp = getChar()
				if hrp and (not flyObjs or not flyObjs[1].Parent) then startFly() end
				if flyObjs and hrp and cam then
					local d = Vector3.zero
					if UserInputService:IsKeyDown(Enum.KeyCode.W) then d = d + cam.CFrame.LookVector end
					if UserInputService:IsKeyDown(Enum.KeyCode.S) then d = d - cam.CFrame.LookVector end
					if UserInputService:IsKeyDown(Enum.KeyCode.D) then d = d + cam.CFrame.RightVector end
					if UserInputService:IsKeyDown(Enum.KeyCode.A) then d = d - cam.CFrame.RightVector end
					if UserInputService:IsKeyDown(Enum.KeyCode.Space) then d = d + Vector3.new(0, 1, 0) end
					if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then d = d - Vector3.new(0, 1, 0) end
					flyObjs[1].Velocity = d.Magnitude > 0 and d.Unit * S.flySpeed or Vector3.zero
					flyObjs[2].CFrame = cam.CFrame
				end
			end
			if S.fov and cam then cam.FieldOfView = S.fov end
		end))

		track(RunService.Heartbeat:Connect(function()
			local _, _, hum = getChar()
			if hum then
				if S.speed then hum.WalkSpeed = S.speedVal end
				if S.jump then
					hum.UseJumpPower = true
					hum.JumpPower = S.jumpVal
				end
				if S.god and hum.Health > 0 and hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
				if S.bhop and hum.MoveDirection.Magnitude > 0 and hum.FloorMaterial ~= Enum.Material.Air then
					hum:ChangeState(Enum.HumanoidStateType.Jumping)
				end
			end
			if S.gravity then Workspace.Gravity = S.gravity end
		end))

		track(RunService.Stepped:Connect(function()
			if S.noclip then
				local c = LocalPlayer.Character
				if c then
					for _, p in ipairs(c:GetDescendants()) do
						if p:IsA("BasePart") then p.CanCollide = false end
					end
				end
			end
		end))

		DA["Field of View"] = function(opt) S.fov = tonumber(opt) end
		SA["Camera Zoom"] = function(v) LocalPlayer.CameraMaxZoomDistance = v end
		BA["Sit"] = function()
			local _, _, hum = getChar()
			if hum then hum.Sit = true end
		end

		local esp = {}
		local function espRemove(plr)
			local e = esp[plr]
			if e then
				pcall(function()
					e.hl:Destroy()
					e.bb:Destroy()
				end)
				esp[plr] = nil
			end
		end
		local function espCreate(plr)
			local hl = Instance.new("Highlight")
			hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			hl.Parent = UI.espParent
			local bb = Instance.new("BillboardGui")
			bb.Size = UDim2.fromOffset(150, 44)
			bb.StudsOffset = Vector3.new(0, 3.4, 0)
			bb.AlwaysOnTop = true
			bb.Parent = UI.espParent
			local function lab(y, h, size)
				local l = Instance.new("TextLabel")
				l.BackgroundTransparency = 1
				l.Position = UDim2.fromOffset(0, y)
				l.Size = UDim2.new(1, 0, 0, h)
				l.TextColor3 = Color3.new(1, 1, 1)
				l.TextStrokeTransparency = 0.4
				l.Font = Enum.Font.GothamBold
				l.TextSize = size
				l.Parent = bb
				return l
			end
			local nameL, distL = lab(0, 16, 14), lab(16, 14, 12)
			local barBg = Instance.new("Frame")
			barBg.Position = UDim2.new(0.2, 0, 0, 34)
			barBg.Size = UDim2.new(0.6, 0, 0, 5)
			barBg.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
			barBg.BorderSizePixel = 0
			barBg.Parent = bb
			local barFill = Instance.new("Frame")
			barFill.Size = UDim2.fromScale(1, 1)
			barFill.BackgroundColor3 = Color3.fromRGB(235, 235, 240)
			barFill.BorderSizePixel = 0
			barFill.Parent = barBg
			local e = { hl = hl, bb = bb, name = nameL, dist = distL, barBg = barBg, barFill = barFill, adornee = nil }
			esp[plr] = e
			return e
		end

		local function updateEsp()
			local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer then
					local char = plr.Character
					local hrp = char and char:FindFirstChild("HumanoidRootPart")
					local head = char and char:FindFirstChild("Head")
					local hum = char and char:FindFirstChildOfClass("Humanoid")
					local dist = (hrp and myHrp) and (hrp.Position - myHrp.Position).Magnitude or math.huge
					local ok = S.esp and hrp and head and hum and hum.Health > 0 and dist <= S.espMax
						and not (S.espTeam and sameTeam(plr))
					if ok then
						local e = esp[plr] or espCreate(plr)
						if e.adornee ~= char then
							e.hl.Adornee = char
							e.bb.Adornee = head
							e.adornee = char
						end
						local col = plr.Team and plr.TeamColor.Color or Color3.new(1, 1, 1)
						e.hl.FillColor, e.hl.OutlineColor = col, col
						if S.espStyle == "Fill" then
							e.hl.FillTransparency, e.hl.OutlineTransparency = 0.5, 1
						elseif S.espStyle == "Both" then
							e.hl.FillTransparency, e.hl.OutlineTransparency = 0.6, 0
						else
							e.hl.FillTransparency, e.hl.OutlineTransparency = 1, 0
						end
						e.name.Visible = S.espName
						e.name.Text = plr.DisplayName
						e.dist.Visible = S.espDistShow
						e.dist.Text = string.format("[%dm]", math.floor(dist))
						e.barBg.Visible = S.espHealth
						e.barFill.Size = UDim2.fromScale(math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1), 1)
					else
						espRemove(plr)
					end
				end
			end
			for plr in pairs(esp) do
				if not plr.Parent then espRemove(plr) end
			end
		end

		TA["Player ESP"] = function(on)
			S.esp = on
			if not on then
				for plr in pairs(esp) do espRemove(plr) end
			end
		end
		DA["Box Style"] = function(o) S.espStyle = o end
		TA["Name Tags"] = function(on) S.espName = on end
		TA["Health Bar"] = function(on) S.espHealth = on end
		TA["Show Distance"] = function(on) S.espDistShow = on end
		TA["ESP Team Check"] = function(on) S.espTeam = on end
		SA["Max Distance"] = function(v) S.espMax = v end

		local fovCircle = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(300, 300),
			Visible = false,
			ZIndex = 250,
		}, UI.gui)
		new("UICorner", { CornerRadius = UDim.new(1, 0) }, fovCircle)
		stroke(fovCircle, Color3.new(1, 1, 1), 1.5, 0.35)

		local function visibleTo(cam, part, char)
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = { LocalPlayer.Character }
			local res = Workspace:Raycast(cam.CFrame.Position, part.Position - cam.CFrame.Position, params)
			return res == nil or res.Instance:IsDescendantOf(char)
		end

		local function aimKeyDown()
			if S.aimKey == "Always" then return true end
			if S.aimKey == "Left Shift" then return UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) end
			return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
		end

		local function getAimTarget(cam)
			local mouse = UserInputService:GetMouseLocation()
			local best, bestD = nil, S.aimFov
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer and plr.Character and not (S.aimTeam and sameTeam(plr)) then
					local char = plr.Character
					local hum = char:FindFirstChildOfClass("Humanoid")
					local part = (S.aimPart == "Torso") and char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
					if hum and hum.Health > 0 and part then
						local sp, on = cam:WorldToViewportPoint(part.Position)
						if on then
							local d = (Vector2.new(sp.X, sp.Y) - mouse).Magnitude
							if d < bestD and (not S.aimWall or visibleTo(cam, part, char)) then
								best, bestD = part, d
							end
						end
					end
				end
			end
			return best
		end

		track(RunService.RenderStepped:Connect(function()
			local cam = Workspace.CurrentCamera
			fovCircle.Visible = S.aim and S.aimShow
			if fovCircle.Visible then
				local m = UI.guiMouse()
				fovCircle.Position = UDim2.fromOffset(m.X, m.Y)
				fovCircle.Size = UDim2.fromOffset(S.aimFov * 2, S.aimFov * 2)
			end
			if S.aim and cam and aimKeyDown() then
				local target = getAimTarget(cam)
				if target then
					local alpha = math.clamp(1 - S.aimSmooth / 100, 0.03, 1)
					cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, target.Position), alpha)
				end
			end
		end))

		TA["Aimbot Enabled"] = function(on)
			S.aim = on
			if on then notify("Aimbot", "Aim key: " .. S.aimKey, 3) end
		end
		TA["Show FOV Circle"] = function(on) S.aimShow = on end
		TA["Wall Check"] = function(on) S.aimWall = on end
		TA["Aim Team Check"] = function(on) S.aimTeam = on end
		DA["Aim Part"] = function(o) S.aimPart = o end
		DA["Aim Key"] = function(o) S.aimKey = o end
		SA["FOV Radius"] = function(v) S.aimFov = v end
		SA["Smoothness"] = function(v) S.aimSmooth = v end

		local hitOrig = {}
		local function hitRestore()
			for hrp, o in pairs(hitOrig) do
				pcall(function()
					if hrp.Parent then
						hrp.Size, hrp.Transparency, hrp.CanCollide = o.size, o.tr, o.cc
					end
				end)
				hitOrig[hrp] = nil
			end
		end
		local function hitUpdate()
			if not S.hitbox then
				hitRestore()
				return
			end
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer and plr.Character and not (S.hitTeam and sameTeam(plr)) then
					local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
					if hrp then
						if not hitOrig[hrp] then
							hitOrig[hrp] = { size = hrp.Size, tr = hrp.Transparency, cc = hrp.CanCollide }
						end
						hrp.Size = Vector3.new(S.hitSize, S.hitSize, S.hitSize)
						hrp.Transparency = 0.7
						hrp.CanCollide = false
					end
				end
			end
		end
		TA["Hitbox Expander"] = function(on)
			S.hitbox = on
			if not on then hitRestore() end
		end
		SA["Hitbox Size"] = function(v) S.hitSize = v end
		TA["Hitbox Team Check"] = function(on) S.hitTeam = on end

		local lightOrig = nil
		local atmoOrig = {}
		local function saveLight()
			if lightOrig then return end
			lightOrig = {
				Brightness = Lighting.Brightness,
				ClockTime = Lighting.ClockTime,
				FogEnd = Lighting.FogEnd,
				FogStart = Lighting.FogStart,
				GlobalShadows = Lighting.GlobalShadows,
				Ambient = Lighting.Ambient,
				OutdoorAmbient = Lighting.OutdoorAmbient,
			}
		end
		local function restoreLight(keys)
			if not lightOrig then return end
			for _, k in ipairs(keys) do
				pcall(function() Lighting[k] = lightOrig[k] end)
			end
		end

		TA["Fullbright"] = function(on)
			saveLight()
			S.fullbright = on
			if not on then restoreLight({ "Brightness", "ClockTime", "GlobalShadows", "Ambient", "OutdoorAmbient" }) end
		end
		TA["No Fog"] = function(on)
			saveLight()
			S.noFog = on
			if not on then
				restoreLight({ "FogEnd", "FogStart" })
				for a, d in pairs(atmoOrig) do
					pcall(function() a.Density = d end)
					atmoOrig[a] = nil
				end
			end
		end
		TA["No Shadows"] = function(on)
			saveLight()
			S.noShadows = on
			if not on then restoreLight({ "GlobalShadows" }) end
		end
		DA["Time Changer"] = function(o)
			local map = { Morning = 7, Noon = 12, Evening = 18, Night = 21, Midnight = 0 }
			S.clock = map[o]
		end
		SA["Ambient Brightness"] = function(v)
			saveLight()
			S.bright = v
		end
		SA["Gravity"] = function(v) S.gravity = v end

		track(RunService.Heartbeat:Connect(function()
			if S.fullbright then
				Lighting.Brightness = 2
				Lighting.ClockTime = 14
				Lighting.GlobalShadows = false
				Lighting.Ambient = Color3.fromRGB(178, 178, 178)
				Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
			end
			if S.noFog then
				Lighting.FogEnd = 1e6
				Lighting.FogStart = 1e6
				for _, a in ipairs(Lighting:GetChildren()) do
					if a:IsA("Atmosphere") then
						if atmoOrig[a] == nil then atmoOrig[a] = a.Density end
						a.Density = 0
					end
				end
			end
			if S.noShadows then Lighting.GlobalShadows = false end
			if S.clock and not S.fullbright then Lighting.ClockTime = S.clock end
			if S.bright and not S.fullbright then Lighting.Brightness = S.bright end
		end))

		TA["Anti-AFK"] = function(on) S.afk = on end
		track(LocalPlayer.Idled:Connect(function()
			if S.afk then
				pcall(function()
					VirtualUser:CaptureController()
					VirtualUser:ClickButton2(Vector2.new(0, 0))
				end)
			end
		end))

		TA["Auto Rejoin"] = function(on)
			S.autoRejoin = on
			if on then notify("Auto Rejoin", "You will rejoin automatically after a connection error.", 4) end
		end
		task.spawn(function()
			local ok = pcall(function()
				local CoreGui = game:GetService("CoreGui")
				local overlay = CoreGui:WaitForChild("RobloxPromptGui", 10):WaitForChild("promptOverlay", 10)
				track(overlay.ChildAdded:Connect(function(c)
					if c.Name == "ErrorPrompt" and S.autoRejoin then
						task.wait(2)
						TeleportService:Teleport(game.PlaceId, LocalPlayer)
					end
				end))
			end)
			if not ok then warn("[WorthHUB] Auto Rejoin could not attach (no CoreGui access).") end
		end)

		local function applyFpsCap()
			if not setfpscap then return false end
			pcall(setfpscap, S.fpsUnlock and S.fpsCap or 60)
			return true
		end
		TA["FPS Unlocker"] = function(on)
			S.fpsUnlock = on
			if not applyFpsCap() then notify("FPS Unlocker", "Your executor does not support setfpscap.", 4) end
		end
		DA["FPS Cap"] = function(o)
			S.fpsCap = (o == "Unlimited") and 0 or (tonumber(o) or 0)
			applyFpsCap()
		end

		local boosted, boostConn, boostQuality = {}, nil, nil
		local function boostInst(o)
			if o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam") or o:IsA("Smoke") or o:IsA("Fire") or o:IsA("Sparkles") then
				if o.Enabled then
					boosted[#boosted + 1] = o
					o.Enabled = false
				end
			end
		end
		TA["FPS Booster"] = function(on)
			S.boost = on
			if on then
				pcall(function()
					boostQuality = settings().Rendering.QualityLevel
					settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
				end)
				Lighting.GlobalShadows = false
				for _, e in ipairs(Lighting:GetChildren()) do
					if e:IsA("PostEffect") and e.Enabled then
						boosted[#boosted + 1] = e
						e.Enabled = false
					end
				end
				task.spawn(function()
					local n = 0
					for _, o in ipairs(Workspace:GetDescendants()) do
						boostInst(o)
						n = n + 1
						if n % 3000 == 0 then task.wait() end
					end
					notify("FPS Booster", "Effects disabled.", 3)
				end)
				boostConn = Workspace.DescendantAdded:Connect(function(o)
					if S.boost then boostInst(o) end
				end)
			else
				if boostConn then
					boostConn:Disconnect()
					boostConn = nil
				end
				for _, o in ipairs(boosted) do
					pcall(function() if o.Parent then o.Enabled = true end end)
				end
				table.clear(boosted)
				pcall(function() if boostQuality then settings().Rendering.QualityLevel = boostQuality end end)
				if lightOrig then Lighting.GlobalShadows = lightOrig.GlobalShadows end
			end
		end

		UI.onReady[#UI.onReady + 1] = function()
			local function has(f) return type(f) == "function" end
			local rows = {
				["firetouchinterest"] = has(firetouchinterest),
				["fireclickdetector"] = has(fireclickdetector),
				["fireproximityprompt"] = has(fireproximityprompt),
				["getconnections"] = has(getconnections),
				["sethiddenproperty"] = has(sethiddenproperty),
				["queue_on_teleport"] = has(queue_on_teleport) or (syn ~= nil and has(syn.queue_on_teleport)),
				["setclipboard"] = has(setclipboard),
				["setfpscap"] = has(setfpscap),
				["writefile / readfile"] = has(writefile) and has(readfile),
			}
			for name, ok in pairs(rows) do
				UI.infoSet(name, ok and "Yes" or "No", ok and Color3.fromRGB(235, 235, 240) or Color3.fromRGB(150, 150, 158))
			end
			local c = UI.SetState.fpsCap
			S.fpsCap = (c == "Unlimited") and 0 or (tonumber(c) or 0)
		end

		task.spawn(function()
			while Alive do
				pcall(updateEsp)
				pcall(hitUpdate)
				task.wait(0.1)
			end
		end)

		return function()
			Alive = false
			for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
			pcall(stopFly)
			hitRestore()
			for plr in pairs(esp) do espRemove(plr) end
			pcall(function() fovCircle:Destroy() end)
			if S.fullbright then restoreLight({ "Brightness", "ClockTime", "GlobalShadows", "Ambient", "OutdoorAmbient" }) end
			if S.noFog then restoreLight({ "FogEnd", "FogStart" }) end
			if S.gravity then Workspace.Gravity = orig.gravity end
			local _, _, hum = getChar()
			if hum then
				if S.speed then hum.WalkSpeed = orig.walk or 16 end
				if S.jump then hum.JumpPower = orig.jump or 50 end
			end
			if S.boost then pcall(TA["FPS Booster"], false) end
		end
	end,
}
