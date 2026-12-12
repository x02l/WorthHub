return {
	Name = "Car Dealership",

	Tabs = {
		{ Name = "AUTO FARM", Icon = "◈" },
	},

	Pages = {
		["AUTO FARM"] = {
			{ Title = "AUTO FARM", Icon = "◈", Sub = "Customers / Sell / Deliver", Rows = {
				{ type = "toggle", name = "Auto Customers" },
				{ type = "toggle", name = "Auto Sell" },
				{ type = "toggle", name = "Auto Deliver" },
				{ type = "slider", name = "Farm Speed", min = 1, max = 10, default = 5 },
				{ type = "toggle", name = "Debug Log" },
			} },
		},
	},

	Start = function(UI)
		local Players = game:GetService("Players")
		local GuiService = game:GetService("GuiService")
		local player = Players.LocalPlayer
		local gui = UI.gui

		local TA, SA = UI.ToggleActions, UI.SliderActions

		local SALE_WORDS = { "make sale", "make a sale", "sell car", "accept", "confirm", "sell" }
		local DELIVER_WORDS = { "deliver", "delivery" }
		local running = {}
		local farmDelay = 0.9
		local lastStatus = ""
		local Alive = true

		local function status(str)
			if str ~= lastStatus then
				lastStatus = str
				UI.setStatus(str)
			end
		end
		local function lower(x) return string.lower(tostring(x or "")) end
		local function hasAny(str, words)
			str = lower(str)
			for _, w in ipairs(words) do
				if string.find(str, w, 1, true) then return true end
			end
			return false
		end
		local function hrp()
			local c = player.Character
			return c and c:FindFirstChild("HumanoidRootPart")
		end
		local function playerGui() return player:FindFirstChildOfClass("PlayerGui") end

		local function shown(o)
			local cur = o
			while cur and cur ~= game do
				if cur:IsA("GuiObject") and not cur.Visible then return false end
				if cur:IsA("ScreenGui") and not cur.Enabled then return false end
				cur = cur.Parent
			end
			return true
		end

		local function clickButton(b)
			local fired = false
			if firesignal then
				pcall(function() firesignal(b.MouseButton1Click) end)
				pcall(function() firesignal(b.Activated) end)
				fired = true
			elseif getconnections then
				pcall(function() for _, c in ipairs(getconnections(b.MouseButton1Click)) do c:Fire() end end)
				pcall(function() for _, c in ipairs(getconnections(b.Activated)) do c:Fire() end end)
				fired = true
			end
			if not fired then
				pcall(function()
					local vim = game:GetService("VirtualInputManager")
					local ap, sz = b.AbsolutePosition, b.AbsoluteSize
					local inset = 0
					local sg = b:FindFirstAncestorOfClass("ScreenGui")
					if sg and not sg.IgnoreGuiInset then inset = GuiService:GetGuiInset().Y end
					local x, y = ap.X + sz.X / 2, ap.Y + sz.Y / 2 + inset
					vim:SendMouseButtonEvent(x, y, 0, true, game, 0)
					task.wait(0.03)
					vim:SendMouseButtonEvent(x, y, 0, false, game, 0)
				end)
			end
		end

		local function clickByWords(words)
			local pg = playerGui()
			if not pg then return false end
			for _, d in ipairs(pg:GetDescendants()) do
				if d:IsA("TextButton") and shown(d) and not d:IsDescendantOf(gui) and hasAny(d.Text, words) then
					clickButton(d)
					return true
				end
			end
			return false
		end

		local function promptPos(pr)
			local p = pr.Parent
			if p and p:IsA("Attachment") then return p.WorldPosition end
			if p and p:IsA("BasePart") then return p.Position end
			local m = pr:FindFirstAncestorOfClass("Model")
			if m then return m:GetPivot().Position end
		end
		local function findPrompts(pred)
			local out = {}
			for _, d in ipairs(workspace:GetDescendants()) do
				if d:IsA("ProximityPrompt") and d.Enabled then
					local m = d:FindFirstAncestorOfClass("Model")
					local ctx = lower(d.ActionText) .. "|" .. lower(d.ObjectText) .. "|"
						.. lower(d.Parent and d.Parent.Name) .. "|" .. lower(m and m.Name)
					if pred(ctx) then out[#out + 1] = d end
				end
			end
			return out
		end
		local function nearest(list)
			local root = hrp()
			if not root then return nil end
			local best, bd
			for _, pr in ipairs(list) do
				local pos = promptPos(pr)
				if pos then
					local d = (pos - root.Position).Magnitude
					if not bd or d < bd then best, bd = pr, d end
				end
			end
			return best, bd
		end
		local function usePrompt(pr, dist)
			local root, pos = hrp(), promptPos(pr)
			if not root or not pos then return end
			if dist > math.max((pr.MaxActivationDistance or 10) - 3, 3) then
				root.CFrame = CFrame.new(pos + Vector3.new(0, 3, 4), pos)
				task.wait(0.2)
			end
			if fireproximityprompt then
				pcall(fireproximityprompt, pr)
			else
				pcall(function()
					pr:InputHoldBegin()
					task.wait((pr.HoldDuration or 0) + 0.05)
					pr:InputHoldEnd()
				end)
			end
		end

		local function customerStep()
			local list = findPrompts(function(x) return string.find(x, "customer", 1, true) ~= nil end)
			if #list == 0 then
				list = findPrompts(function(x) return string.find(x, "talk", 1, true) ~= nil end)
			end
			local pr, dist = nearest(list)
			if not pr then
				status("Auto Customers  ·  waiting for customer")
				return
			end
			usePrompt(pr, dist)
			status("Auto Customers  ·  talking to customer")
		end

		local function findDeliveryGui()
			local pg = playerGui()
			if not pg then return nil end
			for _, d in ipairs(pg:GetDescendants()) do
				if d:IsA("TextLabel") and lower(d.Text) == "car delivery" and shown(d) and not d:IsDescendantOf(gui) then
					return d:FindFirstAncestorOfClass("ScreenGui") or pg
				end
			end
		end
		local function findButtonByText(scope, pred)
			for _, d in ipairs(scope:GetDescendants()) do
				if (d:IsA("TextButton") or d:IsA("TextLabel")) and shown(d) and pred(lower(d.Text)) then
					local b = d:IsA("GuiButton") and d or d:FindFirstAncestorWhichIsA("GuiButton")
					if b then return b end
				end
			end
		end
		local function bestDelivery(scope)
			local best, bestPay
			for _, d in ipairs(scope:GetDescendants()) do
				if d:IsA("TextLabel") and shown(d) then
					local pay = string.match(d.Text, "%$([%d,]+)")
					if pay then
						local n = tonumber((string.gsub(pay, ",", "")))
						local cont = d.Parent
						local hasMiles = false
						if cont then
							for _, sub in ipairs(cont:GetDescendants()) do
								if sub:IsA("TextLabel") and string.find(lower(sub.Text), "miles", 1, true) then
									hasMiles = true
									break
								end
							end
						end
						local b = d:FindFirstAncestorWhichIsA("GuiButton") or (cont and cont:FindFirstChildWhichIsA("GuiButton", true))
						if n and n > 0 and hasMiles and b and (not bestPay or n > bestPay) then
							best, bestPay = b, n
						end
					end
				end
			end
			return best, bestPay
		end
		local function deliverStep()
			local win = findDeliveryGui()
			if win then
				local b, pay = bestDelivery(win)
				if b then
					clickButton(b)
					status("Auto Deliver  ·  selected $" .. tostring(pay))
					task.wait(0.3)
				end
				local st = findButtonByText(win, function(t) return t == "start" end)
				if st then
					clickButton(st)
					status("Auto Deliver  ·  START pressed")
				end
				return
			end
			local list = findPrompts(function(x) return hasAny(x, DELIVER_WORDS) end)
			local pr, dist = nearest(list)
			if pr then
				usePrompt(pr, dist)
				status("Auto Deliver  ·  opening delivery")
			else
				status("Auto Deliver  ·  no delivery point found")
			end
		end

		local function startLoop(key, fn)
			local token = {}
			running[key] = token
			task.spawn(function()
				while Alive and running[key] == token and gui.Parent do
					local ok, err = pcall(fn)
					if not ok then warn("[WorthHUB] " .. key .. ": " .. tostring(err)) end
					task.wait(farmDelay)
				end
			end)
		end
		local function stopLoop(key) running[key] = nil end

		TA["Auto Customers"] = function(on)
			if on then startLoop("customers", customerStep) else stopLoop("customers") end
		end
		TA["Auto Sell"] = function(on)
			if on then startLoop("sell", function() clickByWords(SALE_WORDS) end) else stopLoop("sell") end
		end
		TA["Auto Deliver"] = function(on)
			if on then startLoop("deliver", deliverStep) else stopLoop("deliver") end
		end
		SA["Farm Speed"] = function(v) farmDelay = 1.6 - (v / 10) * 1.4 end

		TA["Debug Log"] = function(on)
			if not on then return end
			print("[WorthHUB] ---- ProximityPrompts ----")
			local n = 0
			for _, d in ipairs(workspace:GetDescendants()) do
				if d:IsA("ProximityPrompt") then
					n = n + 1
					if n <= 120 then
						print(d:GetFullName(), "| action:", d.ActionText, "| object:", d.ObjectText, "| enabled:", d.Enabled)
					end
				end
			end
			print("[WorthHUB] ---- Remotes (ReplicatedStorage) ----")
			local m = 0
			for _, d in ipairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
				if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
					m = m + 1
					if m <= 200 then print(d.ClassName, d:GetFullName()) end
				end
			end
			print("[WorthHUB] ---- Visible buttons ----")
			local pg, k = playerGui(), 0
			if pg then
				for _, d in ipairs(pg:GetDescendants()) do
					if d:IsA("TextButton") and shown(d) and not d:IsDescendantOf(gui) and d.Text ~= "" then
						k = k + 1
						if k <= 120 then print(d:GetFullName(), "| text:", d.Text) end
					end
				end
			end
			status("Debug Log  ·  printed to console (F9)")
		end

		return function()
			Alive = false
			table.clear(running)
		end
	end,
}
