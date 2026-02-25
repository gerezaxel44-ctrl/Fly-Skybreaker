local player = game.Players.LocalPlayer
local camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local humanoid
local rootPart

-- CONFIG
local flyEnabled = false
local goingUp = false
local goingDown = false

local flySpeed = 50
local verticalSpeed = 25

local bodyVelocity
local bodyGyro

-- CHARACTER
local function setupCharacter(char)
	humanoid = char:WaitForChild("Humanoid")
	rootPart = char:WaitForChild("HumanoidRootPart")
end

if player.Character then
	setupCharacter(player.Character)
end
player.CharacterAdded:Connect(setupCharacter)

-- GUI
local gui = Instance.new("ScreenGui")
gui.Parent = player.PlayerGui
gui.ResetOnSpawn = false

local frame = Instance.new("Frame")
frame.Parent = gui
frame.Size = UDim2.new(0,200,0,280)
frame.Position = UDim2.new(0,20,0.3,0)
frame.BackgroundColor3 = Color3.fromRGB(0,0,0)
frame.Active = true

local stroke = Instance.new("UIStroke")
stroke.Parent = frame
stroke.Color = Color3.fromRGB(0,120,255)
stroke.Thickness = 2

-- TOP BAR
local top = Instance.new("Frame")
top.Parent = frame
top.Size = UDim2.new(1,0,0,30)
top.BackgroundColor3 = Color3.fromRGB(0,80,200)
top.Active = true

local title = Instance.new("TextLabel")
title.Parent = top
title.Size = UDim2.new(0.7,0,1,0)
title.BackgroundTransparency = 1
title.Text = "FLY MENU"
title.TextColor3 = Color3.new(1,1,1)
title.TextScaled = true

local minimize = Instance.new("TextButton")
minimize.Parent = top
minimize.Size = UDim2.new(0.3,0,1,0)
minimize.Position = UDim2.new(0.7,0,0,0)
minimize.Text = "-"
minimize.BackgroundColor3 = Color3.fromRGB(0,0,0)
minimize.TextColor3 = Color3.fromRGB(0,120,255)
minimize.TextScaled = true

-- DRAG FIX MOBILE
local dragging = false
local dragStart
local startPos

top.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = frame.Position
	end
end)

top.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

UIS.InputChanged:Connect(function(input)
	if dragging and input.UserInputType == Enum.UserInputType.Touch then
		local delta = input.Position - dragStart
		frame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

-- BOTONES
local function makeButton(text, y)
	local b = Instance.new("TextButton")
	b.Parent = frame
	b.Size = UDim2.new(1,-20,0,30)
	b.Position = UDim2.new(0,10,0,y)
	b.BackgroundColor3 = Color3.fromRGB(0,0,0)
	b.TextColor3 = Color3.fromRGB(0,120,255)
	b.TextScaled = true
	b.Text = text
	return b
end

local flyBtn = makeButton("Fly: OFF",40)
local upBtn = makeButton("Up: OFF",80)
local downBtn = makeButton("Down: OFF",120)

local speedLabel = Instance.new("TextLabel")
speedLabel.Parent = frame
speedLabel.Size = UDim2.new(1,-20,0,30)
speedLabel.Position = UDim2.new(0,10,0,160)
speedLabel.BackgroundColor3 = Color3.fromRGB(0,0,0)
speedLabel.TextColor3 = Color3.fromRGB(0,120,255)
speedLabel.TextScaled = true
speedLabel.Text = "FlySpeed: "..flySpeed

local plus = makeButton("+",200)
local minus = makeButton("-",240)

-- MINIMIZE FIX
local minimized = false

minimize.MouseButton1Click:Connect(function()

	minimized = not minimized

	for _,v in pairs(frame:GetChildren()) do
		if v ~= top and v:IsA("GuiObject") then
			v.Visible = not minimized
		end
	end

	frame.Size = minimized
	and UDim2.new(0,200,0,30)
	or UDim2.new(0,200,0,280)

	minimize.Text = minimized and "+" or "-"

end)

-- FLY BUTTON
flyBtn.MouseButton1Click:Connect(function()

	flyEnabled = not flyEnabled

	if flyEnabled then

		bodyVelocity = Instance.new("BodyVelocity")
		bodyVelocity.MaxForce = Vector3.new(1,1,1)*1000000
		bodyVelocity.Parent = rootPart

		bodyGyro = Instance.new("BodyGyro")
		bodyGyro.MaxTorque = Vector3.new(1,1,1)*1000000
		bodyGyro.P = 10000
		bodyGyro.Parent = rootPart

		humanoid.PlatformStand = true

		flyBtn.Text = "Fly: ON"

	else

		if bodyVelocity then bodyVelocity:Destroy() end
		if bodyGyro then bodyGyro:Destroy() end

		humanoid.PlatformStand = false

		flyBtn.Text = "Fly: OFF"

	end

end)

upBtn.MouseButton1Click:Connect(function()
	goingUp = not goingUp
	upBtn.Text = goingUp and "Up: ON" or "Up: OFF"
end)

downBtn.MouseButton1Click:Connect(function()
	goingDown = not goingDown
	downBtn.Text = goingDown and "Down: ON" or "Down: OFF"
end)

plus.MouseButton1Click:Connect(function()
	flySpeed += 10
	speedLabel.Text = "FlySpeed: "..flySpeed
end)

minus.MouseButton1Click:Connect(function()
	flySpeed = math.max(0, flySpeed-10)
	speedLabel.Text = "FlySpeed: "..flySpeed
end)

-- LOOP
RunService.RenderStepped:Connect(function()

	if flyEnabled and bodyVelocity and humanoid then

		local moveDir = humanoid.MoveDirection

		local velocity = Vector3.new(
			moveDir.X * flySpeed,
			0,
			moveDir.Z * flySpeed
		)

		if goingUp then
			velocity += Vector3.new(0, verticalSpeed, 0)
		end

		if goingDown then
			velocity += Vector3.new(0, -verticalSpeed, 0)
		end

		bodyVelocity.Velocity = velocity
		bodyGyro.CFrame = camera.CFrame

	end

end)
