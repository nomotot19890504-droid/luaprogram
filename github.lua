local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

-- 設定
local PALLET_COUNT = 10     -- 片側の枚数
local PALLET_SIZE = Vector3.new(3, 0.4, 1.2) -- パレットのサイズ
local FLAP_SPEED = 5        -- 速さ
local FLAP_ANGLE = 35       -- 角度
local BEND_DELAY = 0.3      -- しなやかさ

local function createWing(character, isRight)
	local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	if not torso then return end

	local previousPart = torso
	local sideMultiplier = isRight and 1 or -1
	local wingFolder = Instance.new("Model", character)
	wingFolder.Name = isRight and "RightWing" or "LeftWing"

	for i = 1, PALLET_COUNT do
		local part = Instance.new("Part")
		part.Name = "WingPart" .. i
		part.Size = PALLET_SIZE
		part.CanCollide = false
		part.Massless = true
		part.Parent = wingFolder
		
		-- 初期の向きを自分を挟むようにセット
		part.CFrame = torso.CFrame * CFrame.new(sideMultiplier * (i * 2), 0, 0)

		-- 接続ポイントの設定
		local att0 = Instance.new("Attachment", previousPart)
		local att1 = Instance.new("Attachment", part)

		if i == 1 then
			-- 1枚目を胴体の真横（少し後ろ）に配置
			att0.Position = Vector3.new(sideMultiplier * (torso.Size.X/2), 0, 0.5)
			att1.Position = Vector3.new(sideMultiplier * (-PALLET_SIZE.X/2), 0, 0)
		else
			-- 2枚目以降を繋いでいく
			att0.Position = Vector3.new(sideMultiplier * (PALLET_SIZE.X/2), 0, 0)
			att1.Position = Vector3.new(sideMultiplier * (-PALLET_SIZE.X/2), 0, 0)
		end

		-- ヒンジ（関節）の作成
		local hinge = Instance.new("HingeConstraint", previousPart)
		hinge.Attachment0 = att0
		hinge.Attachment1 = att1
		hinge.ActuatorType = Enum.ActuatorType.Motor
		hinge.ServoMaxTorque = 1e8
		hinge.AngularSpeed = 10
		
		-- 衝突禁止
		local noCollide = Instance.new("NoCollisionConstraint", part)
		noCollide.Part0 = part
		noCollide.Part1 = previousPart

		-- 羽ばたき
		RunService.Heartbeat:Connect(function()
			local angle = math.sin(tick() * FLAP_SPEED - (i * BEND_DELAY)) * FLAP_ANGLE
			hinge.TargetAngle = angle * sideMultiplier
		end)

		previousPart = part
	end
end

-- プレイヤーがスポーンした時に実行
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		task.wait(1) -- ロード待ち
		createWing(character, false) -- 左羽
		createWing(character, true)  -- 右羽
	end)
end)