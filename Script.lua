--------------------------- SERVICES ---------------------------
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

--------------------------- SETTINGS ---------------------------
local flingEnabled = false -- false = Anti-Fling | true = Fling ke pemain
local FLING_POWER = 10000
local ANTI_MAX_SPEED = 120
local antiSavedCanCollide = {}

--------------------------- GUI ---------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "FlingToggleGUI"
gui.ResetOnSpawn = false
gui.Parent = game:GetService("CoreGui")

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 148, 0, 56)
main.Position = UDim2.new(0, 20, 0, 120)
main.BackgroundColor3 = Color3.fromRGB(14, 16, 24)
main.BackgroundTransparency = 0.06
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.ClipsDescendants = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)

local stroke = Instance.new("UIStroke")
stroke.Thickness = 1.2
stroke.Color = Color3.fromRGB(0, 235, 255)
stroke.Transparency = 0.25
stroke.Parent = main

local neonGrad = Instance.new("UIGradient")
neonGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 240, 255)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 45, 165)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 240, 255))
})
neonGrad.Parent = stroke

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -46, 0, 18)
title.Position = UDim2.new(0, 7, 0, 3)
title.BackgroundTransparency = 1
title.Text = "Hamimsfy"
title.TextColor3 = Color3.fromRGB(220, 250, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 10
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local exitBtn = Instance.new("TextButton")
exitBtn.Size = UDim2.new(0, 34, 0, 15)
exitBtn.Position = UDim2.new(1, -40, 0, 4)
exitBtn.Text = "EXIT"
exitBtn.BackgroundColor3 = Color3.fromRGB(70, 18, 36)
exitBtn.TextColor3 = Color3.fromRGB(255, 105, 155)
exitBtn.Font = Enum.Font.GothamBold
exitBtn.TextSize = 7
exitBtn.Parent = main
Instance.new("UICorner", exitBtn).CornerRadius = UDim.new(0, 4)

local row = Instance.new("Frame")
row.Size = UDim2.new(1, -14, 0, 26)
row.Position = UDim2.new(0, 7, 0, 25)
row.BackgroundColor3 = Color3.fromRGB(10, 12, 18)
row.BackgroundTransparency = 0.25
row.BorderSizePixel = 0
row.Parent = main
Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

local antiBtn = Instance.new("TextButton")
antiBtn.Size = UDim2.new(0.5, -2, 1, -4)
antiBtn.Position = UDim2.new(0, 2, 0, 2)
antiBtn.Text = "ANTI"
antiBtn.Font = Enum.Font.GothamBold
antiBtn.TextSize = 8
antiBtn.Parent = row
Instance.new("UICorner", antiBtn).CornerRadius = UDim.new(0, 5)

local flingBtn = Instance.new("TextButton")
flingBtn.Size = UDim2.new(0.5, -2, 1, -4)
flingBtn.Position = UDim2.new(0.5, 0, 0, 2)
flingBtn.Text = "FLING"
flingBtn.Font = Enum.Font.GothamBold
flingBtn.TextSize = 8
flingBtn.Parent = row
Instance.new("UICorner", flingBtn).CornerRadius = UDim.new(0, 5)

--------------------------- HELPERS ---------------------------
local function getRoot()
	local char = LocalPlayer.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

local function zeroSelfVelocity()
	local root = getRoot()
	if root then
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		root.Velocity = Vector3.zero
	end
end

local function restoreOtherPlayersCollide()
	for part, oldVal in pairs(antiSavedCanCollide) do
		if part and part.Parent then
			part.CanCollide = oldVal
		end
		antiSavedCanCollide[part] = nil
	end
end

local function applyOtherPlayersNoCollide()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			for _, obj in ipairs(plr.Character:GetDescendants()) do
				if obj:IsA("BasePart") and obj.CanCollide then
					if antiSavedCanCollide[obj] == nil then
						antiSavedCanCollide[obj] = true
					end
					obj.CanCollide = false
				end
			end
		end
	end
end

local function updateButtons()
	if flingEnabled then
		flingBtn.BackgroundColor3 = Color3.fromRGB(16, 118, 76)
		flingBtn.TextColor3 = Color3.fromRGB(190, 255, 225)
		antiBtn.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
		antiBtn.TextColor3 = Color3.fromRGB(130, 145, 165)
	else
		antiBtn.BackgroundColor3 = Color3.fromRGB(16, 86, 132)
		antiBtn.TextColor3 = Color3.fromRGB(195, 245, 255)
		flingBtn.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
		flingBtn.TextColor3 = Color3.fromRGB(130, 145, 165)
	end
end

local function setFlingEnabled(enabled)
	flingEnabled = enabled
	if flingEnabled then
		restoreOtherPlayersCollide()
	end
	updateButtons()
end

--------------------------- LOOP ---------------------------
local movel = 0.1
local isRunning = true

local borderConn = RunService.RenderStepped:Connect(function(dt)
	if not isRunning then return end
	neonGrad.Rotation = (neonGrad.Rotation + dt * 95) % 360
end)

local loopConn = RunService.Heartbeat:Connect(function()
	if not isRunning then return end
	local root = getRoot()
	if not root then return end

	if flingEnabled then
		local vel = root.Velocity
		root.Velocity = vel * FLING_POWER + Vector3.new(0, FLING_POWER, 0)
		RunService.RenderStepped:Wait()
		if not isRunning or not flingEnabled or not root.Parent then
			zeroSelfVelocity()
			return
		end
		root.Velocity = vel
		RunService.Stepped:Wait()
		if not isRunning or not flingEnabled or not root.Parent then
			zeroSelfVelocity()
			return
		end
		root.Velocity = vel + Vector3.new(0, movel, 0)
		movel = -movel
	else
		applyOtherPlayersNoCollide()
		local vel = root.AssemblyLinearVelocity
		if vel.Magnitude > ANTI_MAX_SPEED then
			root.AssemblyLinearVelocity = Vector3.zero
		end
		root.AssemblyAngularVelocity = Vector3.zero
	end
end)

--------------------------- EVENTS ---------------------------
antiBtn.MouseButton1Click:Connect(function()
	setFlingEnabled(false)
end)

flingBtn.MouseButton1Click:Connect(function()
	setFlingEnabled(true)
end)

local isClosing = false
local function cleanup()
	isRunning = false
	flingEnabled = false

	if borderConn then
		borderConn:Disconnect()
		borderConn = nil
	end
	if loopConn then
		loopConn:Disconnect()
		loopConn = nil
	end

	restoreOtherPlayersCollide()
	zeroSelfVelocity()
end

local function exitGui()
	if isClosing then return end
	isClosing = true
	cleanup()

	local blackout = Instance.new("Frame")
	blackout.Size = UDim2.new(1, 0, 1, 0)
	blackout.BackgroundColor3 = Color3.fromRGB(0, 245, 255)
	blackout.BackgroundTransparency = 0.35
	blackout.BorderSizePixel = 0
	blackout.ZIndex = 10
	blackout.Parent = main

	task.wait(0.05)
	blackout.BackgroundColor3 = Color3.fromRGB(255, 35, 145)
	blackout.BackgroundTransparency = 0.55
	task.wait(0.05)
	blackout.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	blackout.BackgroundTransparency = 0

	local shrink = TweenService:Create(
		main,
		TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ Size = UDim2.new(0, 148, 0, 0), BackgroundTransparency = 1 }
	)
	shrink:Play()
	shrink.Completed:Connect(function()
		gui:Destroy()
	end)
end

exitBtn.MouseButton1Click:Connect(exitGui)
gui.Destroying:Connect(cleanup)
updateButtons()
