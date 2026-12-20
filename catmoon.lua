-- Cat Moon Hub v7.3: Free Cam + Fly Speed rieng + ESP Player (Highlight + Name/HP/Dist)
local P, RS, L, U, SS, VU = game:GetService("Players"), game:GetService("RunService"), game:GetService("Lighting"), game:GetService("UserInputService"), game:GetService("SoundService"), game:GetService("VirtualUser")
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
loadTxt.Text = "Cat Moon Hub v7.3..."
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
main.Size = UDim2.fromOffset(236, 468)
main.Position = UDim2.fromScale(0.11, 0.12)
main.BackgroundColor3 = Color3.fromRGB(26, 28, 36)
main.Visible = false
main.Active = true
main.Draggable = true
main.Parent = gui
corner(main, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 32)
title.BackgroundColor3 = Color3.fromRGB(48, 42, 85)
title.Text = "Cat Moon v7.3 [Ctrl]"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = main

-- 2 o chinh toc do rieng: Walk Speed & Fly Speed
local function makeNumBox(x, w, placeholder, defaultVal)
	local b = Instance.new("TextBox")
	b.Size = UDim2.fromOffset(w, 28)
	b.Position = UDim2.fromOffset(x, 38)
	b.BackgroundColor3 = Color3.fromRGB(40, 43, 55)
	b.PlaceholderText = placeholder
	b.Text = defaultVal
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.ClearTextOnFocus = false
	b.Parent = main
	corner(b, 6)
	return b
end

local walkBox = makeNumBox(12, 102, "Walk Spd", "55")
local flyBox = makeNumBox(122, 102, "Fly Spd", "75")

local state = {
	fly = false, freecam = false, noclip = false, speed = false, jump = false,
	bright = false, aim = false, fixlag = false,
	esp = false, clicktp = false, antiafk = false
}
local btns = {}
local flyAtt, flyLV
local oldL = {L.Brightness, L.ClockTime, L.FogEnd, L.GlobalShadows}
local AIM_FOV, AIM_SMOOTH = 180, 0.25

local function walkSpd() return math.clamp(tonumber(walkBox.Text) or 55, 8, 250) end
local function flySpd() return math.clamp(tonumber(flyBox.Text) or 75, 10, 400) end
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

-- ESP Nguoi choi (Highlight vien sang + Ten / HP / Khoang cach)
local espFolder = Instance.new("Folder")
espFolder.Name = "CatMoonESP"
espFolder.Parent = gui

local function clearESP()
	for _, o in ipairs(espFolder:GetChildren()) do o:Destroy() end
end

local function updateESP()
	clearESP()
	if not state.esp then return end
	local myRoot = charP()
	for _, plr in ipairs(P:GetPlayers()) do
		if plr ~= lp and plr.Character then
			local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			if hrp and hum and hum.Health > 0 then
				local hl = Instance.new("Highlight")
				hl.Adornee = plr.Character
				hl.FillColor = Color3.fromRGB(255, 85, 85)
				hl.FillTransparency = 0.65
				hl.OutlineColor = Color3.fromRGB(255, 220, 95)
				hl.OutlineTransparency = 0
				hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				hl.Parent = espFolder

				local bgui = Instance.new("BillboardGui")
				bgui.Adornee = hrp
				bgui.Size = UDim2.fromOffset(170, 32)
				bgui.StudsOffset = Vector3.new(0, 3.2, 0)
				bgui.AlwaysOnTop = true
				bgui.Parent = espFolder

				local dist = myRoot and math.floor((hrp.Position - myRoot.Position).Magnitude) or 0
				local lbl = Instance.new("TextLabel")
				lbl.Size = UDim2.fromScale(1, 1)
				lbl.BackgroundTransparency = 1
				lbl.Text = string.format("%s | %dHP [%dm]", plr.DisplayName, math.floor(hum.Health), dist)
				lbl.TextColor3 = Color3.fromRGB(255, 230, 120)
				lbl.TextStrokeTransparency = 0.2
				lbl.Font = Enum.Font.GothamBold
				lbl.TextSize = 12
				lbl.Parent = bgui
			end
		end
	end
end

-- Free Cam (giu nhan vat dung yen, di chuyen camera tu do)
local fcPos = Vector3.zero
local fcYaw, fcPitch = 0, 0
local savedWalk, savedJump

local function stopFreeCam()
	if not state.freecam then return end
	state.freecam = false
	if btns.freecam then paint("freecam", "Free Cam") end
	local cam = workspace.CurrentCamera
	local r, h = charP()
	if cam then
		cam.CameraType = Enum.CameraType.Custom
		if h then cam.CameraSubject = h end
	end
	if r then r.Anchored = false end
	if h then
		h.WalkSpeed = state.speed and walkSpd() or (savedWalk or 16)
		h.JumpPower = state.jump and 110 or (savedJump or 50)
	end
end

local function startFreeCam()
	local cam = workspace.CurrentCamera
	local r, h = charP()
	if not cam then return end
	state.freecam = true
	paint("freecam", "Free Cam")
	fcPos = cam.CFrame.Position
	local rx, ry = cam.CFrame:ToEulerAnglesYXZ()
	fcPitch, fcYaw = rx, ry
	if r then r.Anchored = true; r.AssemblyLinearVelocity = Vector3.zero end
	if h then
		savedWalk = h.WalkSpeed
		savedJump = h.JumpPower
		h.WalkSpeed = 0
		h.JumpPower = 0
	end
	cam.CameraType = Enum.CameraType.Scriptable
end

U.InputChanged:Connect(function(input)
	if not state.freecam then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		if input.UserInputType == Enum.UserInputType.Touch or U:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
			fcYaw -= input.Delta.X * 0.0045
			fcPitch = math.clamp(fcPitch - input.Delta.Y * 0.0045, -1.48, 1.48)
		end
	end
end)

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
	b.Size = UDim2.new(0.89, 0, 0, 30)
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
			if state.freecam then stopFreeCam() end
			if not r or not h then return end
			state.fly = true
			ensureFlyRig(r)
			paint("fly", lbl)
		elseif k == "freecam" then
			if state.freecam then stopFreeCam() else
				if state.fly then stopFly() end
				startFreeCam()
			end
		elseif k == "noclip" then
			state.noclip = not state.noclip; paint("noclip", lbl)
		elseif k == "speed" then
			state.speed = not state.speed; paint("speed", lbl)
			if h and not state.freecam then h.WalkSpeed = state.speed and walkSpd() or 16 end
		elseif k == "jump" then
			state.jump = not state.jump; paint("jump", lbl)
			if h and not state.freecam then h.UseJumpPower = true; h.JumpPower = state.jump and 110 or 50 end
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
		elseif k == "esp" then
			state.esp = not state.esp; paint("esp", lbl)
			updateESP()
		elseif k == "clicktp" then
			state.clicktp = not state.clicktp; paint("clicktp", lbl)
		elseif k == "antiafk" then
			state.antiafk = not state.antiafk; paint("antiafk", lbl)
		end
	end)
end

addBtn("fly", "Fly Stable", 74)
addBtn("freecam", "Free Cam", 108)
addBtn("noclip", "Noclip", 142)
addBtn("speed", "Speed", 176)
addBtn("jump", "Super Jump", 210)
addBtn("bright", "Fullbright", 244)
addBtn("aim", "Aimbot", 278)
addBtn("fixlag", "Fix Lag", 312)
addBtn("esp", "ESP Player", 346)
addBtn("clicktp", "Click TP", 380)
addBtn("antiafk", "Anti-AFK", 414)

-- Click TP
local mouse = lp:GetMouse()
mouse.Button1Down:Connect(function()
	if not state.clicktp then return end
	local r = charP()
	if r and mouse.Hit then
		r.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0))
	end
end)

-- Anti-AFK
lp.Idled:Connect(function()
	if not state.antiafk then return end
	pcall(function()
		VU:CaptureController()
		VU:ClickButton2(Vector2.zero)
	end)
end)

local function toggleMenu()
	if not iconBtn.Visible then return end
	local willShow = not main.Visible
	main.Visible = willShow
	if willShow then playMeow() end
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
	stopFreeCam()
	task.wait(0.35)
	local h = char:FindFirstChildOfClass("Humanoid")
	if h then
		if state.speed then h.WalkSpeed = walkSpd() end
		if state.jump then h.UseJumpPower = true; h.JumpPower = 110 end
	end
end)

local espTimer = 0
RS.Heartbeat:Connect(function(dt)
	local c = lp.Character
	if not c then return end
	if state.noclip then
		for _, p in ipairs(c:GetDescendants()) do
			if p:IsA("BasePart") then p.CanCollide = false end
		end
	end
	local r, h = charP()
	local cam = workspace.CurrentCamera
	if state.speed and h and not state.fly and not state.freecam then
		h.WalkSpeed = walkSpd()
	end

	if state.fly and r and h and cam then
		local lv = ensureFlyRig(r)
		if lv then
			if h:GetState() ~= Enum.HumanoidStateType.Freefall then
				h:ChangeState(Enum.HumanoidStateType.Freefall)
			end
			local s = flySpd()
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

	if state.esp then
		espTimer += dt
		if espTimer >= 0.35 then
			espTimer = 0
			updateESP()
		end
	end
end)

RS.RenderStepped:Connect(function(dt)
	local cam = workspace.CurrentCamera
	if state.freecam and cam then
		local rot = CFrame.fromEulerAnglesYXZ(fcPitch, fcYaw, 0)
		local move = Vector3.zero
		if U:IsKeyDown(Enum.KeyCode.W) then move += rot.LookVector end
		if U:IsKeyDown(Enum.KeyCode.S) then move -= rot.LookVector end
		if U:IsKeyDown(Enum.KeyCode.D) then move += rot.RightVector end
		if U:IsKeyDown(Enum.KeyCode.A) then move -= rot.RightVector end
		if U:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
		if U:IsKeyDown(Enum.KeyCode.LeftShift) then move -= Vector3.yAxis end
		if move.Magnitude > 0 then
			fcPos += move.Unit * flySpd() * dt
		end
		cam.CFrame = CFrame.new(fcPos) * rot
		return
	end

	if state.aim and cam then
		local target = getClosestTarget()
		if target then
			local desired = CFrame.lookAt(cam.CFrame.Position, target.Position)
			cam.CFrame = cam.CFrame:Lerp(desired, math.clamp(AIM_SMOOTH * (dt * 60), 0, 1))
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
