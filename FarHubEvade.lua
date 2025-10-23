local player = game.Players.LocalPlayer
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local playerGui = player:WaitForChild("PlayerGui")
local autoJump = false
local hover = false
local defaultButtonColor = Color3.fromRGB(0,150,255)

-- ===== Splash Screen =====
local splash = Instance.new("ScreenGui")
splash.Name = "FarHubSplash"
splash.ResetOnSpawn = false
splash.Parent = playerGui

local splashFrame = Instance.new("Frame")
splashFrame.Size = UDim2.new(1,0,1,0)
splashFrame.Position = UDim2.new(0,0,0,0)
splashFrame.BackgroundColor3 = Color3.fromRGB(0,0,0)
splashFrame.BackgroundTransparency = 1
splashFrame.BorderSizePixel = 0
splashFrame.Parent = splash

local splashText = Instance.new("TextLabel")
splashText.Size = UDim2.new(0,400,0,100)
splashText.Position = UDim2.new(0.5,0,0.5,0)
splashText.AnchorPoint = Vector2.new(0.5,0.5)
splashText.BackgroundTransparency = 1
splashText.TextColor3 = Color3.fromRGB(0,170,255)
splashText.Text = ""
splashText.Font = Enum.Font.SourceSansBold
splashText.TextScaled = true
splashText.Parent = splashFrame

-- Fade in ของ Splash Frame
TweenService:Create(splashFrame, TweenInfo.new(1), {BackgroundTransparency = 0}):Play()

-- Typewriter Effect
local function typeText(textLabel, text, speed)
	for i = 1, #text do
		textLabel.Text = string.sub(text,1,i)
		wait(speed)
	end
end

typeText(splashText, "Far Hub", 0.15)

-- ===== GUI หลัก (สร้างแต่ซ่อน) =====
local gui = Instance.new("ScreenGui")
gui.Name = "AutoSystemGUI"
gui.ResetOnSpawn = false
gui.Enabled = false
gui.Parent = playerGui

-- ขนาดปุ่ม
local buttonWidth = 200
local buttonHeight = 50
local buttonSpacing = 10

-- สร้าง Frame ขนาดพอดีกับปุ่มทั้งหมด
local totalButtons = 2
local frameHeight = totalButtons * buttonHeight + (totalButtons + 1) * buttonSpacing
local frameWidth = buttonWidth + 20

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, frameWidth, 0, frameHeight)
frame.Position = UDim2.new(0.5,0,0.5,0)
frame.AnchorPoint = Vector2.new(0.5,0.5)
frame.BackgroundColor3 = Color3.fromRGB(0,0,0)
frame.BorderSizePixel = 2
frame.BorderColor3 = defaultButtonColor
frame.Parent = gui
frame.BackgroundTransparency = 1
Instance.new("UICorner", frame).CornerRadius = UDim.new(0,16)

-- ฟังก์ชันสร้างปุ่ม
local function makeButton(text, index)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, buttonWidth, 0, buttonHeight)
	btn.Position = UDim2.new(0, 10, 0, buttonSpacing + (index-1)*(buttonHeight + buttonSpacing))
	btn.Text = text
	btn.BackgroundColor3 = defaultButtonColor
	btn.TextColor3 = Color3.fromRGB(255,255,255)
	btn.Font = Enum.Font.SourceSansBold
	btn.TextSize = 20
	btn.BorderSizePixel = 0
	btn.Parent = frame
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0,12)

	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://6895079853"
	sound.Volume = 1
	sound.Parent = btn

	btn.MouseButton1Click:Connect(function()
		sound:Play()
	end)
	return btn
end

local jumpButton = makeButton("🦘 กระโดดอัตโนมัติ: ปิด",1)
local hoverButton = makeButton("🕹️ Hover: ปิด",2)

-- ปุ่มเปิด/ปิด GUI ลากได้
local toggleGUIButton = Instance.new("ImageButton")
toggleGUIButton.Size = UDim2.new(0,50,0,50)
toggleGUIButton.Position = UDim2.new(0.03,0,0.03,0)
toggleGUIButton.BackgroundColor3 = defaultButtonColor
toggleGUIButton.BorderSizePixel = 0
toggleGUIButton.Parent = gui
toggleGUIButton.Image = "rbxassetid://85405179562823"
toggleGUIButton.ScaleType = Enum.ScaleType.Fit
Instance.new("UICorner", toggleGUIButton).CornerRadius = UDim.new(0,12)

local toggleSound = Instance.new("Sound")
toggleSound.SoundId = "rbxassetid://6895079853"
toggleSound.Volume = 1
toggleSound.Parent = toggleGUIButton

toggleGUIButton.MouseButton1Click:Connect(function()
	frame.Visible = not frame.Visible
	toggleSound:Play()
end)

-- ลากปุ่ม GUI
local dragging, dragInput, dragStart, startPos = false,nil,nil,nil
toggleGUIButton.InputBegan:Connect(function(input)
	if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
		dragging=true
		dragStart=input.Position
		startPos=toggleGUIButton.Position
		input.Changed:Connect(function()
			if input.UserInputState==Enum.UserInputState.End then dragging=false end
		end)
	end
end)
toggleGUIButton.InputChanged:Connect(function(input)
	if input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch then
		dragInput=input
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and input==dragInput then
		local delta=input.Position-dragStart
		toggleGUIButton.Position=UDim2.new(
			startPos.X.Scale,startPos.X.Offset+delta.X,
			startPos.Y.Scale,startPos.Y.Offset+delta.Y
		)
	end
end)

-- กระโดดอัตโนมัติ
jumpButton.MouseButton1Click:Connect(function()
	autoJump = not autoJump
	jumpButton.Text = autoJump and "🦘 กระโดดอัตโนมัติ: เปิด" or "🦘 กระโดดอัตโนมัติ: ปิด"
end)

-- Hover
hoverButton.MouseButton1Click:Connect(function()
	local char = player.Character or player.CharacterAdded:Wait()
	local hrp = char:WaitForChild("HumanoidRootPart")
	local humanoid = char:WaitForChild("Humanoid")

	hover = not hover
	hoverButton.Text = hover and "🕹️ Hover: เปิด" or "🕹️ Hover: ปิด"

	if hover then
		local targetPos = hrp.Position + Vector3.new(0,100,0)
		hrp.CFrame = CFrame.new(targetPos)
		humanoid.PlatformStand=true

		local bp = Instance.new("BodyPosition")
		bp.Name="HoverBP"
		bp.MaxForce=Vector3.new(1e5,1e5,1e5)
		bp.Position=targetPos
		bp.D=10
		bp.P=5000
		bp.Parent=hrp

		local bg=Instance.new("BodyGyro")
		bg.Name="HoverBG"
		bg.MaxTorque=Vector3.new(1e5,1e5,1e5)
		bg.CFrame=hrp.CFrame
		bg.D=10
		bg.P=5000
		bg.Parent=hrp
	else
		humanoid.PlatformStand=false
		if hrp:FindFirstChild("HoverBP") then hrp.HoverBP:Destroy() end
		if hrp:FindFirstChild("HoverBG") then hrp.HoverBG:Destroy() end
	end
end)

-- ระบบหลัก
RunService.RenderStepped:Connect(function()
	local char=player.Character
	if not char then return end
	local humanoid=char:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end

	if autoJump and humanoid.FloorMaterial~=Enum.Material.Air then
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end)

-- ===== Intro จบ → Fade out Splash → รอ 3 วิ → Fade in GUI =====
coroutine.wrap(function()
	wait(0.1)
	TweenService:Create(splashFrame,TweenInfo.new(0.5),{BackgroundTransparency=0}):Play()
	wait(0.5)

	TweenService:Create(splashFrame,TweenInfo.new(0.5),{BackgroundTransparency=1}):Play()
	wait(0.5)

	splash:Destroy()

	wait(3) -- รอ 3 วินาที ก่อนให้ UI ค่อย ๆ มา

	gui.Enabled = true
	TweenService:Create(frame,TweenInfo.new(1),{BackgroundTransparency=0}):Play()
end)()
