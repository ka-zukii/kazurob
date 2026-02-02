--[[
	FREE FLY + FULL INVISIBLE CHARACTER
	AUTO RUN (NO TOGGLE)
	BY: KAZUKI
]]

-- ===== SERVICES =====
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

-- ===== PLAYER =====
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
camera.CameraType = Enum.CameraType.Scriptable

-- ===== CONFIG =====
local FLY_SPEED = 60
local SENS = 0.25

-- ===== STATE =====
local char, hrp, humanoid
local yaw, pitch = 0, 0
local moveDir = Vector3.zero

-- ===== INVISIBLE TOTAL =====
local function makeInvisible(character)
	local hum = character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum:ChangeState(Enum.HumanoidStateType.Physics)
	end

	for _, v in ipairs(character:GetDescendants()) do
		if v:IsA("BasePart") then
			v.Transparency = 1
			v.LocalTransparencyModifier = 1
			v.CanCollide = false
			v.CastShadow = false
		elseif v:IsA("Decal") then
			v.Transparency = 1
		elseif v:IsA("Accessory") then
			local h = v:FindFirstChild("Handle")
			if h then
				h.Transparency = 1
				h.LocalTransparencyModifier = 1
				h.CanCollide = false
				h.CastShadow = false
			end
		elseif v:IsA("BillboardGui") or v:IsA("SurfaceGui") then
			v.Enabled = false
		end
	end
end

-- ===== SETUP CHARACTER =====
local function setupCharacter(c)
	char = c
	humanoid = c:WaitForChild("Humanoid")
	hrp = c:WaitForChild("HumanoidRootPart")

	makeInvisible(c)

	-- Physics movers
	local att = Instance.new("Attachment", hrp)

	local vel = Instance.new("LinearVelocity")
	vel.Attachment0 = att
	vel.MaxForce = math.huge
	vel.RelativeTo = Enum.ActuatorRelativeTo.World
	vel.Parent = hrp

	local ori = Instance.new("AlignOrientation")
	ori.Attachment0 = att
	ori.MaxTorque = math.huge
	ori.Responsiveness = 200
	ori.Parent = hrp

	return vel, ori
end

local linearVel, alignOri

if player.Character then
	linearVel, alignOri = setupCharacter(player.Character)
end

player.CharacterAdded:Connect(function(c)
	linearVel, alignOri = setupCharacter(c)
end)

-- ===== INPUT =====
UIS.InputBegan:Connect(function(i, g)
	if g then return end
	if i.KeyCode == Enum.KeyCode.W then moveDir += Vector3.new(0,0,-1) end
	if i.KeyCode == Enum.KeyCode.S then moveDir += Vector3.new(0,0,1) end
	if i.KeyCode == Enum.KeyCode.A then moveDir += Vector3.new(-1,0,0) end
	if i.KeyCode == Enum.KeyCode.D then moveDir += Vector3.new(1,0,0) end
	if i.KeyCode == Enum.KeyCode.Space then moveDir += Vector3.new(0,1,0) end
	if i.KeyCode == Enum.KeyCode.LeftControl then moveDir += Vector3.new(0,-1,0) end
end)

UIS.InputEnded:Connect(function(i)
	if i.KeyCode == Enum.KeyCode.W then moveDir -= Vector3.new(0,0,-1) end
	if i.KeyCode == Enum.KeyCode.S then moveDir -= Vector3.new(0,0,1) end
	if i.KeyCode == Enum.KeyCode.A then moveDir -= Vector3.new(-1,0,0) end
	if i.KeyCode == Enum.KeyCode.D then moveDir -= Vector3.new(1,0,0) end
	if i.KeyCode == Enum.KeyCode.Space then moveDir -= Vector3.new(0,1,0) end
	if i.KeyCode == Enum.KeyCode.LeftControl then moveDir -= Vector3.new(0,-1,0) end
end)

-- ===== MAIN LOOP =====
RunService.RenderStepped:Connect(function(dt)
	if not hrp or not linearVel or not alignOri then return end

	-- mouse look
	local delta = UIS:GetMouseDelta()
	yaw -= delta.X * SENS
	pitch = math.clamp(pitch - delta.Y * SENS, -80, 80)
	UIS.MouseBehavior = Enum.MouseBehavior.LockCenter

	local camRot =
		CFrame.Angles(0, math.rad(yaw), 0) *
		CFrame.Angles(math.rad(pitch), 0, 0)

	-- direction based on camera
	local worldDir = camRot:VectorToWorldSpace(moveDir)
	if worldDir.Magnitude > 0 then
		worldDir = worldDir.Unit
	end

	linearVel.VectorVelocity = worldDir * FLY_SPEED
	alignOri.CFrame = camRot

	-- camera follow
	camera.CFrame = CFrame.new(hrp.Position) * camRot
end)
