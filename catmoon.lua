-- Cat Moon Hub v7.1: Meow khi mo Hub (Loading, Ctrl, Icon) + Cooldown + Fly Stable + Aimbot + Fix Lag
local P, RS, L, U, SS = game:GetService("Players"), game:GetService("RunService"), game:GetService("Lighting"), game:GetService("UserInputService"), game:GetService("SoundService")
local lp = P.LocalPlayer
local pg = lp:WaitForChild("PlayerGui")
if pg:FindFirstChild("BellHubLite") then pg.BellHubLite:Destroy() end

local ICON_ID = ""
local MEOW_SOUND_ID = "rbxassetid://9118823106"

local gui = Instance.new("ScreenGui")
gui.Name = "BellHubLite"
gui.ResetOnSpawn = false
gui.Parent = pg

local function corner(o, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = o
end

local lastMeow = 0
local function playMeow()
	local now = os.clock()
	if now - lastMeow < 0.35 then return end
	lastMeow = now

	local s = Instance.new("Sound")
	s.SoundId = MEOW_SOUND_ID
	s.Volume = 1.2
	s.Parent = SS
	s.Ended:Connect(function() s:Destroy() end)
	pcall(function() s:Play() end)
end

-- Man hinh Loading
local loadFrame = Instance.new("Frame")
loadFrame.Size = UDim2.fromOffset(220, 76)
loadFrame.Position = UDim2.fromScale(0.38, 0.42)
loadFrame.BackgroundColor3 = Color3.fromRGB(24, 26, 34)
loadFrame.Parent = gui
corner(loadFrame, 10)

local loadTxt = Instance.new("TextLabel")
loadTxt.Size = UDim2.new(1, 0, 0, 34)
loadTxt.BackgroundTransparency = 1
loadTxt.Text = "Cat Moon Hub v7.1..."
loadTxt.TextColor3 = Color3.new(1, 1, 1)
loadTxt.Font = Enum.Font.GothamBold
loadTxt.TextSize = 14
loadTxt.Parent = loadFrame

local barBg = Instance.new("Frame")
barBg.Size = UDim2.new(0.86, 0, 0, 10)
barBg.Position = UDim2.fromScale(0.07, 0.62)
barBg.BackgroundColor3 = Color3.fromRGB(55, 60, 75)
barBg.Parent = loadFrame

local bar = Instance.new("Frame")
bar.Size = UDim2.fromScale(0, 1)
bar.BackgroundColor3 = Color3.fromRGB(255, 195, 65)
bar.Parent = barBg

-- Nut icon Hub
local iconBtn = Instance.new("ImageButton")
iconBtn.Size = UDim2.fromOffset(52, 52)
iconBtn.Position = UDim2.fromScale(0.03, 0.22)
iconBtn.BackgroundColor3 = Color3.fromRGB(24, 26, 34)
iconBtn.Image = ICON_ID
iconBtn.ScaleType = Enum.ScaleType.Fit
iconBtn.Visible = false
iconBtn.Active = true
iconBtn.Draggable = true
iconBtn.Parent = gui
corner(iconBtn, 26)

if ICON_ID == "" then
	local fallback = Instance.new("TextLabel")
	fallback.Size = UDim2.fromScale(1, 1)
	fallback.BackgroundTransparency = 1
	fallback.Text = "CAT"
	fallback.TextColor3 = Color3.fromRGB(255, 195, 65)
	fallback.Font = Enum.Font.GothamBold
	fallback.TextSize = 14
	fallback.Parent = iconBtn
end

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(220, 316)
main.Position = UDim2.fromScale(0.11, 0.2)
main.BackgroundColor3 = Color3.fromRGB(26, 28, 36)
main.Visible = false
main.Active = true
main.Draggable = true
main.Parent = gui
corner(main, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 32)
title.BackgroundColor3 = Color3.fromRGB(48, 42, 85)
title.Text = "Cat Moon v7.1 [Ctrl]"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = main

local box = Instance.new("TextBox")
box.Size = UDim2.new(0.88, 0, 0, 28)
box.Position = UDim2.fromOffset(13, 38)
box.BackgroundColor3 = Color3.fromRGB(40, 43, 55)
box.Text = "55"
box.TextColor3 = Color3.new(1, 1, 1)
box.Font = Enum.Font.GothamBold
box.TextSize = 13
box.ClearTextOnFocus = false
box.Parent = main

local state = {fly = false, noclip = false, speed = false, jump = false, bright = false, aim = false, fixlag = false}
local btns = {}
local flyAtt, flyLV
local oldL = {L.Brightness, L.ClockTime, L.FogEnd, L.GlobalShadows}
local AIM_FOV, AIM_SMOOTH = 180, 0.25

local function spd() return math.clamp(tonumber(box.Text) or 55, 8, 200) end
local function charP()
	local c = lp.Character
	return c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChildOfClass("Humanoid")
end
local function paint(k, lbl)
	btns[k].Text = lbl .. (state[k] and ": BAT" or ": TAT")
	btns[k].BackgroundColor3 = state[k] and Color3.fromRGB(45, 165, 105) or Color3.fromRGB(62, 66, 82)
end

local function applyFixLag()
	L.GlobalShadows = false
	L.FogEnd = 1e5
	settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
	for _, v in ipairs(workspace:GetDescendants()) do
		if v:IsA("BasePart") then
			v.Material = Enum.Material.SmoothPlastic
			v.Reflectance = 0
			v.CastShadow = false
		elseif v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
			v.Enabled = false
		elseif v:IsA("Decal") or v:IsA("Texture") then
			v.Transparency = 1
		end
	end
end

local function ensureFlyRig(r)
	if not r then return nil end
	if not flyAtt or flyAtt.Parent ~= r then
		if flyAtt then flyAtt:Destroy() end
		flyAtt = Instance.new("Attachment")
		flyAtt.Name = "CatFlyAtt"
		flyAtt.Parent = r
	end
	if not flyLV or flyLV.Parent ~= r then
		if flyLV then flyLV:Destroy() end
		flyLV = Instance.new("LinearVelocity")
		flyLV.Name = "CatFlyLV"
		flyLV.Attachment0 = flyAtt
		flyLV.RelativeTo = Enum.ActuatorRelativeTo.World
		flyLV.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
		flyLV.MaxForce = 1e6
		flyLV.VectorVelocity = Vector3.zero
		flyLV.Parent = r
	end
	return flyLV
end

local function stopFly()
	state.fly = false
	if btns.fly then paint("fly", "Fly Stable") end
	if flyLV then flyLV:Destroy() flyLV = nil end
	if flyAtt then flyAtt:Destroy() flyAtt = nil end
	local r, h = charP()
	if h then h:ChangeState(Enum.HumanoidStateType.GettingUp) end
	if r then r.AssemblyLinearVelocity = Vector3.zero end
end

local function getClosestTarget()
	local cam = workspace.CurrentCamera
	if not cam then return nil end
	local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
	local bestPart, bestDist = nil, AIM_FOV
	for _, plr in ipairs(P:GetPlayers()) do
		if plr ~= lp and plr.Character then
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			local head = plr.Character:FindFirstChild("Head")
			if hum and hum.Health > 0 and head then
				local pos, onScreen = cam:WorldToViewportPoint(head.Position)
				if onScreen and pos.Z > 0 then
					local d = (Vector2.new(pos.X, pos.Y) - center).Magnitude
					if d < bestDist then bestDist = d; bestPart = head end
				end
			end
		end
	end
	return bestPart
end

local function addBtn(k, lbl, y)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.88, 0, 0, 30)
	b.Position = UDim2.fromOffset(13, y)
	b.BackgroundColor3 = Color3.fromRGB(62, 66, 82)
	b.Text = lbl .. ": TAT"
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.Parent = main
	corner(b, 7)
	btns[k] = b
	b.MouseButton1Click:Connect(function()
		local r, h = charP()
		if k == "fly" then
			if state.fly then stopFly() return end
			if not r or not h then return end
			state.fly = true
			ensureFlyRig(r)
			paint("fly", lbl)
		elseif k == "noclip" then
			state.noclip = not state.noclip; paint("noclip", lbl)
		elseif k == "speed" then
			state.speed = not state.speed; paint("speed", lbl)
			if h then h.WalkSpeed = state.speed and spd() or 16 end
		elseif k == "jump" then
			state.jump = not state.jump; paint("jump", lbl)
			if h then h.UseJumpPower = true; h.JumpPower = state.jump and 110 or 50 end
		elseif k == "bright" then
			state.bright = not state.bright; paint("bright", lbl)
			L.Brightness = state.bright and 2.5 or oldL[1]; L.ClockTime = state.bright and 14 or oldL[2]
			L.FogEnd = state.bright and 1e5 or oldL[3]; L.GlobalShadows = not state.bright and oldL[4]
		elseif k == "aim" then
			state.aim = not state.aim; paint("aim", lbl)
		elseif k == "fixlag" then
			if not state.fixlag then
				state.fixlag = true
				paint("fixlag", lbl)
				applyFixLag()
			end
		end
	end)
end

addBtn("fly", "Fly Stable", 74)
addBtn("noclip", "Noclip", 108)
addBtn("speed", "Speed", 142)
addBtn("jump", "Super Jump", 176)
addBtn("bright", "Fullbright", 210)
addBtn("aim", "Aimbot", 244)
addBtn("fixlag", "Fix Lag", 278)

local function toggleMenu()
	if not iconBtn.Visible then return end
	local willShow = not main.Visible
	main.Visible = willShow
	if willShow then
		playMeow()
	end
end

iconBtn.MouseButton1Click:Connect(toggleMenu)

U.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.RightControl then
		toggleMenu()
	end
end)

lp.CharacterAdded:Connect(function(char)
	stopFly()
	task.wait(0.35)
	local h = char:FindFirstChildOfClass("Humanoid")
	if h then
		if state.speed then h.WalkSpeed = spd() end
		if state.jump then h.UseJumpPower = true; h.JumpPower = 110 end
	end
end)

RS.Heartbeat:Connect(function()
	local c = lp.Character
	if not c then return end
	if state.noclip then
		for _, p in ipairs(c:GetDescendants()) do
			if p:IsA("BasePart") then p.CanCollide = false end
		end
	end
	local r, h = charP()
	local cam = workspace.CurrentCamera
	if state.speed and h and not state.fly then h.WalkSpeed = spd() end

	if state.fly and r and h and cam then
		local lv = ensureFlyRig(r)
		if lv then
			if h:GetState() ~= Enum.HumanoidStateType.Freefall then
				h:ChangeState(Enum.HumanoidStateType.Freefall)
			end
			local s = spd()
			local d = h.MoveDirection
			local vel = Vector3.zero
			if d.Magnitude > 0 then
				local flatLook = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
				if flatLook.Magnitude > 0 then flatLook = flatLook.Unit end
				local forwardAmt = d:Dot(flatLook)
				local rightAmt = d:Dot(cam.CFrame.RightVector)
				vel = (cam.CFrame.LookVector * forwardAmt) + (cam.CFrame.RightVector * rightAmt)
				if vel.Magnitude > 0 then vel = vel.Unit * s end
			end
			if U:IsKeyDown(Enum.KeyCode.Space) or h.Jump then
				vel += Vector3.yAxis * (s * 0.7)
			elseif U:IsKeyDown(Enum.KeyCode.LeftShift) then
				vel -= Vector3.yAxis * (s * 0.7)
			end
			lv.VectorVelocity = vel
		end
	end
end)

RS.RenderStepped:Connect(function(dt)
	if state.aim then
		local cam = workspace.CurrentCamera
		if cam then
			local target = getClosestTarget()
			if target then
				local desired = CFrame.lookAt(cam.CFrame.Position, target.Position)
				cam.CFrame = cam.CFrame:Lerp(desired, math.clamp(AIM_SMOOTH * (dt * 60), 0, 1))
			end
		end
	end
end)

task.spawn(function()
	for i = 1, 20 do bar.Size = UDim2.fromScale(i / 20, 1); task.wait(0.05) end
	loadFrame:Destroy()
	iconBtn.Visible = true
	main.Visible = true
	playMeow()
end)
