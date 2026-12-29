--------------------------- SERVICES ---------------------------
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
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
main.Size = UDim2.new(0, 180, 0, 92)
main.Position = UDim2.new(0, 20, 0, 120)
main.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -34, 0, 26)
title.Position = UDim2.new(0, 10, 0, 4)
title.BackgroundTransparency = 1
title.Text = "Fling / Anti"
title.TextColor3 = Color3.fromRGB(235, 235, 245)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 22, 0, 22)
closeBtn.Position = UDim2.new(1, -28, 0, 6)
closeBtn.Text = "X"
closeBtn.BackgroundColor3 = Color3.fromRGB(160, 45, 45)
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 11
closeBtn.Parent = main
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 5)

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(1, -20, 0, 42)
toggleBtn.Position = UDim2.new(0, 10, 0, 38)
toggleBtn.Text = "OFF (Anti-Fling)"
toggleBtn.BackgroundColor3 = Color3.fromRGB(35, 115, 185)
toggleBtn.TextColor3 = Color3.new(1, 1, 1)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 12
toggleBtn.Parent = main
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 8)

--------------------------- HELPERS ---------------------------
local function getRoot()
	local char = LocalPlayer.Character
	return char and char:FindFirstChild("HumanoidRootPart")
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

local function updateButton()
	if flingEnabled then
		toggleBtn.Text = "ON (Fling)"
		toggleBtn.BackgroundColor3 = Color3.fromRGB(35, 145, 75)
	else
		toggleBtn.Text = "OFF (Anti-Fling)"
		toggleBtn.BackgroundColor3 = Color3.fromRGB(35, 115, 185)
	end
end

local function setFlingEnabled(enabled)
	flingEnabled = enabled
	if flingEnabled then
		restoreOtherPlayersCollide()
	end
	updateButton()
end

--------------------------- LOOP ---------------------------
local movel = 0.1
local isRunning = true
local loopConn = RunService.Heartbeat:Connect(function()
	if not isRunning then return end
	local root = getRoot()
	if not root then return end

	if flingEnabled then
		local vel = root.Velocity
		root.Velocity = vel * FLING_POWER + Vector3.new(0, FLING_POWER, 0)
		RunService.RenderStepped:Wait()
		if not isRunning or not flingEnabled or not root.Parent then return end
		root.Velocity = vel
		RunService.Stepped:Wait()
		if not isRunning or not flingEnabled or not root.Parent then return end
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
toggleBtn.MouseButton1Click:Connect(function()
	setFlingEnabled(not flingEnabled)
end)

local function cleanup()
	isRunning = false
	flingEnabled = false
	if loopConn then
		loopConn:Disconnect()
		loopConn = nil
	end
	restoreOtherPlayersCollide()
end

closeBtn.MouseButton1Click:Connect(function()
	cleanup()
	gui:Destroy()
end)

gui.Destroying:Connect(cleanup)
updateButton()
