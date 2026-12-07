local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local DECAL_ID = "123343570594505"

-- ========== UI ==========
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DecalSpamUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 350, 0, 300)
frame.Position = UDim2.new(0.5, -175, 0.5, -150)
frame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
frame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.Text = "decal spam"
title.TextScaled = true
title.BackgroundTransparency = 1
title.TextColor3 = Color3.new(1, 1, 1)
title.Parent = frame

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 24)
status.Position = UDim2.new(0, 10, 0, 42)
status.Text = "ready"
status.BackgroundTransparency = 1
status.TextColor3 = Color3.fromRGB(180, 180, 180)
status.Parent = frame

local function makeButton(text, yPos)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 200, 0, 45)
	btn.Position = UDim2.new(0.5, -100, 0, yPos)
	btn.Text = text
	btn.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.TextScaled = true
	btn.Parent = frame

	local c = Instance.new("UICorner")
	c.Parent = btn
	return btn
end

local btnSky = makeButton("skybox", 75)
local btnDecal = makeButton("decal", 135)
local btnFire = makeButton("fire", 195)

-- ========== SYNCAPI HELPERS ==========
local remote
local tool

local function findTool()
	tool = nil
	for _, v in player:GetDescendants() do
		if v.Name == "SyncAPI" then
			tool = v.Parent
		end
	end
	if not tool then
		for _, v in game.ReplicatedStorage:GetDescendants() do
			if v.Name == "SyncAPI" then
				tool = v.Parent
			end
		end
	end
	if not tool then
		status.Text = "f3x tool not found"
		return false
	end
	remote = tool.SyncAPI.ServerEndpoint
	status.Text = "ready"
	return true
end

local function _(args)
	remote:InvokeServer(unpack(args))
end

local function SetLocked(part, boolean)
	_({
		[1] = "SetLocked",
		[2] = { [1] = part },
		[3] = boolean,
	})
end

local function CreatePart(cf, parent)
	_({
		[1] = "CreatePart",
		[2] = "Normal",
		[3] = cf,
		[4] = parent,
	})
end

local function SetName(part, name)
	_({
		[1] = "SetName",
		[2] = { [1] = part },
		[3] = name,
	})
end

local function AddMesh(part)
	_({
		[1] = "CreateMeshes",
		[2] = { [1] = { ["Part"] = part } },
	})
end

local function SetMesh(part, meshid)
	_({
		[1] = "SyncMesh",
		[2] = { [1] = { ["Part"] = part, ["MeshId"] = "rbxassetid://" .. meshid } },
	})
end

local function SetTexture(part, texid)
	_({
		[1] = "SyncMesh",
		[2] = { [1] = { ["Part"] = part, ["TextureId"] = "rbxassetid://" .. texid } },
	})
end

local function MeshResize(part, size)
	_({
		[1] = "SyncMesh",
		[2] = { [1] = { ["Part"] = part, ["Scale"] = size } },
	})
end

local function SpawnDecal(part, side)
	_({
		[1] = "CreateTextures",
		[2] = { [1] = { ["Part"] = part, ["Face"] = side, ["TextureType"] = "Decal" } },
	})
end

local function AddDecal(part, asset, side)
	_({
		[1] = "SyncTexture",
		[2] = {
			[1] = {
				["Part"] = part,
				["Face"] = side,
				["TextureType"] = "Decal",
				["Texture"] = "rbxassetid://" .. asset,
			},
		},
	})
end

local function AddFire(part)
	_({
		[1] = "CreateDecorations",
		[2] = { [1] = { ["Part"] = part, ["DecorationType"] = "Fire" } },
	})
end

-- ========== FUNÇÕES DOS BOTÕES ==========

local function doSkybox()
	if not remote and not findTool() then return end
	local char = player.Character
	if not char or not char:FindFirstChild("HumanoidRootPart") then
		status.Text = "no character"
		return
	end

	local pos = char.HumanoidRootPart.Position
	local cf = CFrame.new(math.floor(pos.X), math.floor(pos.Y), math.floor(pos.Z)) + Vector3.new(0, 6, 0)

	CreatePart(cf, workspace)

	for _, v in workspace:GetDescendants() do
		if v:IsA("BasePart") and v.CFrame.X == math.floor(pos.X) and v.CFrame.Z == math.floor(pos.Z) then
			SetName(v, "Sky")
			AddMesh(v)
			SetMesh(v, "8006679977")
			SetTexture(v, DECAL_ID)
			MeshResize(v, Vector3.new(50, 50, 50))
			SetLocked(v, true)
		end
	end

	status.Text = "skybox placed"
end

local function doDecal()
	if not remote and not findTool() then return end
	status.Text = "applying decals..."

	for _, v in workspace:GetDescendants() do
		if v:IsA("BasePart") then
			task.spawn(function()
				SetLocked(v, false)
				for _, face in ipairs({
					Enum.NormalId.Front,
					Enum.NormalId.Back,
					Enum.NormalId.Right,
					Enum.NormalId.Left,
					Enum.NormalId.Bottom,
					Enum.NormalId.Top,
				}) do
					SpawnDecal(v, face)
					AddDecal(v, DECAL_ID, face)
				end
			end)
		end
	end

	status.Text = "decal done"
end

local function doFire()
	if not remote and not findTool() then return end
	status.Text = "igniting..."

	for _, v in workspace:GetDescendants() do
		if v:IsA("BasePart") then
			task.spawn(function()
				SetLocked(v, false)
				AddFire(v)
			end)
		end
	end

	status.Text = "fire done"
end

btnSky.MouseButton1Click:Connect(doSkybox)
btnDecal.MouseButton1Click:Connect(doDecal)
btnFire.MouseButton1Click:Connect(doFire)

-- ========== DRAG ==========
local dragging = false
local dragStart
local startPos

frame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = frame.Position
	end
end)

frame.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and (
		input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch
	) then
		local delta = input.Position - dragStart
		frame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)
