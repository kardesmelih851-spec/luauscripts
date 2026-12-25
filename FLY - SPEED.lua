
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

-- Ensure PlayerGui exists
if not player:FindFirstChild("PlayerGui") then
    Instance.new("PlayerGui").Parent = player
end

-- UI Setup
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player.PlayerGui
screenGui.Name = "NexusFlyUI"

-- Text Animation at the Beginning
local textLabel = Instance.new("TextLabel")
textLabel.Size = UDim2.new(1, 0, 0.1, 0)
textLabel.Position = UDim2.new(0, 0, 0.45, 0)
textLabel.Text = "NexusScripts"
textLabel.TextColor3 = Color3.fromRGB(255, 85, 127)
textLabel.BackgroundTransparency = 1
textLabel.Font = Enum.Font.SourceSansBold
textLabel.TextSize = 28
textLabel.TextTransparency = 1
textLabel.Parent = screenGui

-- Fade in animation
local fadeIn = TweenService:Create(
    textLabel,
    TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    {TextTransparency = 0}
)
fadeIn:Play()

-- Wait for the text to stay visible
wait(2)

-- Fade out animation
local fadeOut = TweenService:Create(
    textLabel,
    TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    {TextTransparency = 1}
)
fadeOut:Play()

-- Wait for the fade out to finish
wait(1)

-- Remove the text label
textLabel:Destroy()

-- Main Frame - Koyu Siyah Tema
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 220, 0, 200)
frame.Position = UDim2.new(0.5, -110, -0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
frame.BorderSizePixel = 0
frame.ClipsDescendants = true
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui

-- Add rounded corners to the frame
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0.1, 0)
corner.Parent = frame

-- Title Label
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(0.8, 0, 0, 20)
titleLabel.Position = UDim2.new(0.1, 0, 0.05, 0)
titleLabel.Text = "Nexus Premium"
titleLabel.TextColor3 = Color3.fromRGB(255, 85, 127)
titleLabel.BackgroundTransparency = 1
titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.TextSize = 16
titleLabel.Parent = frame

-- Close Button (Mac OS Style)
local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(0, 12, 0, 12)
closeButton.Position = UDim2.new(1, -30, 0, 8)
closeButton.Text = ""
closeButton.BackgroundColor3 = Color3.fromRGB(255, 96, 92)
closeButton.AutoButtonColor = false
closeButton.Parent = frame

local closeButtonShadow = Instance.new("UIStroke")
closeButtonShadow.Color = Color3.fromRGB(0, 0, 0)
closeButtonShadow.Transparency = 0.7
closeButtonShadow.Thickness = 1
closeButtonShadow.Parent = closeButton

local closeButtonCorner = Instance.new("UICorner")
closeButtonCorner.CornerRadius = UDim.new(1, 0)
closeButtonCorner.Parent = closeButton

closeButton.MouseEnter:Connect(function()
    closeButton.Text = "X"
    closeButton.TextColor3 = Color3.fromRGB(225, 223, 225)
    closeButton.TextSize = 8
    closeButton.Font = Enum.Font.SourceSansBold
end)

closeButton.MouseLeave:Connect(function()
    closeButton.Text = ""
end)

-- Minimize Button (Mac OS Style)
local minimizeButton = Instance.new("TextButton")
minimizeButton.Size = UDim2.new(0, 12, 0, 12)
minimizeButton.Position = UDim2.new(1, -50, 0, 8)
minimizeButton.Text = ""
minimizeButton.BackgroundColor3 = Color3.fromRGB(255, 189, 68)
minimizeButton.AutoButtonColor = false
minimizeButton.Parent = frame

local minimizeButtonShadow = Instance.new("UIStroke")
minimizeButtonShadow.Color = Color3.fromRGB(0, 0, 0)
minimizeButtonShadow.Transparency = 0.7
minimizeButtonShadow.Thickness = 1
minimizeButtonShadow.Parent = minimizeButton

local minimizeButtonCorner = Instance.new("UICorner")
minimizeButtonCorner.CornerRadius = UDim.new(1, 0)
minimizeButtonCorner.Parent = minimizeButton

minimizeButton.MouseEnter:Connect(function()
    minimizeButton.Text = "-"
    minimizeButton.TextColor3 = Color3.fromRGB(225, 223, 225)
    minimizeButton.TextSize = 14
    minimizeButton.TextYAlignment = Enum.TextYAlignment.Center
    minimizeButton.TextXAlignment = Enum.TextXAlignment.Center
    minimizeButton.Font = Enum.Font.SourceSansBold
end)

minimizeButton.MouseLeave:Connect(function()
    minimizeButton.Text = ""
end)

-- Fly Speed Label
local flySpeedLabel = Instance.new("TextLabel")
flySpeedLabel.Size = UDim2.new(0.8, 0, 0, 20)
flySpeedLabel.Position = UDim2.new(0.1, 0, 0.2, 0)
flySpeedLabel.Text = "Fly Speed: 50"
flySpeedLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
flySpeedLabel.BackgroundTransparency = 1
flySpeedLabel.Font = Enum.Font.SourceSans
flySpeedLabel.TextSize = 14
flySpeedLabel.Parent = frame

-- Fly Speed Slider Track
local flySliderTrack = Instance.new("Frame")
flySliderTrack.Size = UDim2.new(0.7, 0, 0, 3)
flySliderTrack.Position = UDim2.new(0.15, 0, 0.3, 0)
flySliderTrack.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
flySliderTrack.BorderSizePixel = 0
flySliderTrack.Parent = frame

local flySliderCorner = Instance.new("UICorner")
flySliderCorner.CornerRadius = UDim.new(1, 0)
flySliderCorner.Parent = flySliderTrack

-- Fly Slider Thumb
local flySliderThumb = Instance.new("TextButton")
flySliderThumb.Size = UDim2.new(0, 14, 0, 14)
flySliderThumb.Position = UDim2.new(0.5, -7, 0.3, -5)
flySliderThumb.BackgroundColor3 = Color3.fromRGB(255, 85, 127)
flySliderThumb.Text = ""
flySliderThumb.AutoButtonColor = false
flySliderThumb.Parent = frame

local flySliderThumbShadow = Instance.new("UIStroke")
flySliderThumbShadow.Color = Color3.fromRGB(0, 0, 0)
flySliderThumbShadow.Transparency = 0.7
flySliderThumbShadow.Thickness = 1
flySliderThumbShadow.Parent = flySliderThumb

local flyThumbCorner = Instance.new("UICorner")
flyThumbCorner.CornerRadius = UDim.new(1, 0)
flyThumbCorner.Parent = flySliderThumb

-- Walk Speed Label
local walkSpeedLabel = Instance.new("TextLabel")
walkSpeedLabel.Size = UDim2.new(0.8, 0, 0, 20)
walkSpeedLabel.Position = UDim2.new(0.1, 0, 0.42, 0)
walkSpeedLabel.Text = "Walk Speed: 16"
walkSpeedLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
walkSpeedLabel.BackgroundTransparency = 1
walkSpeedLabel.Font = Enum.Font.SourceSans
walkSpeedLabel.TextSize = 14
walkSpeedLabel.Parent = frame

-- Walk Speed Slider Track
local walkSliderTrack = Instance.new("Frame")
walkSliderTrack.Size = UDim2.new(0.7, 0, 0, 3)
walkSliderTrack.Position = UDim2.new(0.15, 0, 0.52, 0)
walkSliderTrack.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
walkSliderTrack.BorderSizePixel = 0
walkSliderTrack.Parent = frame

local walkSliderCorner = Instance.new("UICorner")
walkSliderCorner.CornerRadius = UDim.new(1, 0)
walkSliderCorner.Parent = walkSliderTrack

-- Walk Speed Slider Thumb
local walkSliderThumb = Instance.new("TextButton")
walkSliderThumb.Size = UDim2.new(0, 14, 0, 14)
walkSliderThumb.Position = UDim2.new(0.15, -7, 0.52, -5)
walkSliderThumb.BackgroundColor3 = Color3.fromRGB(255, 85, 127)
walkSliderThumb.Text = ""
walkSliderThumb.AutoButtonColor = false
walkSliderThumb.Parent = frame

local walkSliderThumbShadow = Instance.new("UIStroke")
walkSliderThumbShadow.Color = Color3.fromRGB(0, 0, 0)
walkSliderThumbShadow.Transparency = 0.7
walkSliderThumbShadow.Thickness = 1
walkSliderThumbShadow.Parent = walkSliderThumb

local walkThumbCorner = Instance.new("UICorner")
walkThumbCorner.CornerRadius = UDim.new(1, 0)
walkThumbCorner.Parent = walkSliderThumb

-- Fly Button
local flyButton = Instance.new("TextButton")
flyButton.Size = UDim2.new(0.35, 0, 0, 30)
flyButton.Position = UDim2.new(0.1, 0, 0.65, 0)
flyButton.Text = "Fly: OFF"
flyButton.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
flyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
flyButton.Font = Enum.Font.SourceSansBold
flyButton.TextSize = 14
flyButton.Parent = frame

local flyButtonShadow = Instance.new("UIStroke")
flyButtonShadow.Color = Color3.fromRGB(0, 0, 0)
flyButtonShadow.Transparency = 0.7
flyButtonShadow.Thickness = 1
flyButtonShadow.Parent = flyButton

local flyButtonCorner = Instance.new("UICorner")
flyButtonCorner.CornerRadius = UDim.new(0.2, 0)
flyButtonCorner.Parent = flyButton

-- NoClip Button
local noclipButton = Instance.new("TextButton")
noclipButton.Size = UDim2.new(0.35, 0, 0, 30)
noclipButton.Position = UDim2.new(0.55, 0, 0.65, 0)
noclipButton.Text = "NoClip: OFF"
noclipButton.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
noclipButton.TextColor3 = Color3.fromRGB(255, 255, 255)
noclipButton.Font = Enum.Font.SourceSansBold
noclipButton.TextSize = 14
noclipButton.Parent = frame

local noclipButtonShadow = Instance.new("UIStroke")
noclipButtonShadow.Color = Color3.fromRGB(0, 0, 0)
noclipButtonShadow.Transparency = 0.7
noclipButtonShadow.Thickness = 1
noclipButtonShadow.Parent = noclipButton

local noclipButtonCorner = Instance.new("UICorner")
noclipButtonCorner.CornerRadius = UDim.new(0.2, 0)
noclipButtonCorner.Parent = noclipButton

-- Walk Speed Toggle Button
local walkSpeedButton = Instance.new("TextButton")
walkSpeedButton.Size = UDim2.new(0.8, 0, 0, 30)
walkSpeedButton.Position = UDim2.new(0.1, 0, 0.82, 0)
walkSpeedButton.Text = "Walk Speed: OFF"
walkSpeedButton.BackgroundColor3 = Color3.fromRGB(255, 85, 127)
walkSpeedButton.TextColor3 = Color3.fromRGB(255, 255, 255)
walkSpeedButton.Font = Enum.Font.SourceSansBold
walkSpeedButton.TextSize = 14
walkSpeedButton.Parent = frame

local walkSpeedButtonShadow = Instance.new("UIStroke")
walkSpeedButtonShadow.Color = Color3.fromRGB(0, 0, 0)
walkSpeedButtonShadow.Transparency = 0.7
walkSpeedButtonShadow.Thickness = 1
walkSpeedButtonShadow.Parent = walkSpeedButton

local walkSpeedButtonCorner = Instance.new("UICorner")
walkSpeedButtonCorner.CornerRadius = UDim.new(0.2, 0)
walkSpeedButtonCorner.Parent = walkSpeedButton

-- Notification
local notification = Instance.new("Frame")
notification.Size = UDim2.new(0.3, 0, 0.04, 0)
notification.Position = UDim2.new(0.35, 0, 0.97, 0)
notification.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
notification.BackgroundTransparency = 0.3
notification.BorderSizePixel = 0
notification.Visible = false
notification.Parent = screenGui

local notificationCorner = Instance.new("UICorner")
notificationCorner.CornerRadius = UDim.new(0.5, 0)
notificationCorner.Parent = notification

local notificationText = Instance.new("TextLabel")
notificationText.Size = UDim2.new(1, 0, 1, 0)
notificationText.Text = "UI minimized. Press Right Alt to reopen."
notificationText.TextColor3 = Color3.fromRGB(255, 255, 255)
notificationText.BackgroundTransparency = 1
notificationText.Font = Enum.Font.SourceSans
notificationText.TextSize = 12
notificationText.ZIndex = 2
notificationText.Parent = notification

-- UI Slide-In Animation
local slideIn = TweenService:Create(
    frame,
    TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    {Position = UDim2.new(0.5, -110, 0, 10)}
)
slideIn:Play()

-- Flying Variables
local flySpeed = 50
local flying = false
local bodyVelocity, bodyGyro

-- Walk Speed Variables
local defaultWalkSpeed = 16
local customWalkSpeed = 16
local walkSpeedEnabled = false

-- NoClip Variables
local noclip = false
local noclipConnection

local uiVisible = true
local notificationVisible = false

local function showNotification()
    notification.Visible = true
    notification.Position = UDim2.new(0.35, 0, 1.1, 0)
    local notifyIn = TweenService:Create(
        notification,
        TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
        {Position = UDim2.new(0.35, 0, 0.97, 0)}
    )
    notifyIn:Play()
    notificationVisible = true
end

local function hideNotification()
    if not notificationVisible then return end
    local notifyOut = TweenService:Create(
        notification,
        TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
        {Position = UDim2.new(0.35, 0, 1.1, 0)}
    )
    notifyOut:Play()
    notifyOut.Completed:Connect(function()
        notification.Visible = false
        notificationVisible = false
    end)
end

local function toggleUI()
    uiVisible = not uiVisible
    if uiVisible then
        local slideIn = TweenService:Create(
            frame,
            TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            {Position = UDim2.new(0.5, -110, 0, 10)}
        )
        slideIn:Play()
        hideNotification()
    else
        local slideOut = TweenService:Create(
            frame,
            TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            {Position = UDim2.new(0.5, -110, -0.3, 0)}
        )
        slideOut:Play()
        showNotification()
    end
end

minimizeButton.MouseButton1Click:Connect(toggleUI)

closeButton.MouseButton1Click:Connect(function()
    hideNotification()
    screenGui:Destroy()
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.RightAlt then
        toggleUI()
    end
end)

local function updateFlySlider(input)
    local sliderWidth = flySliderTrack.AbsoluteSize.X
    local sliderStart = flySliderTrack.AbsolutePosition.X
    local mouseX = input.Position.X
    local thumbHalfWidth = flySliderThumb.AbsoluteSize.X / 2
    local thumbPosition = math.clamp(mouseX, sliderStart + thumbHalfWidth, sliderStart + sliderWidth - thumbHalfWidth)
    local relativePosition = (thumbPosition - sliderStart - thumbHalfWidth) / (sliderWidth - thumbHalfWidth * 2)
    local scalePosition = math.clamp(relativePosition, 0, 1)
    local actualScale = 0.15 + (scalePosition * 0.7)
    
    flySliderThumb.Position = UDim2.new(actualScale, -7, 0.3, -5)
    flySpeed = math.floor(10 + (scalePosition * 90))
    flySpeedLabel.Text = "Fly Speed: " .. flySpeed
end

local function updateWalkSlider(input)
    local sliderWidth = walkSliderTrack.AbsoluteSize.X
    local sliderStart = walkSliderTrack.AbsolutePosition.X
    local mouseX = input.Position.X
    local thumbHalfWidth = walkSliderThumb.AbsoluteSize.X / 2
    local thumbPosition = math.clamp(mouseX, sliderStart + thumbHalfWidth, sliderStart + sliderWidth - thumbHalfWidth)
    local relativePosition = (thumbPosition - sliderStart - thumbHalfWidth) / (sliderWidth - thumbHalfWidth * 2)
    local scalePosition = math.clamp(relativePosition, 0, 1)
    local actualScale = 0.15 + (scalePosition * 0.7)
    
    walkSliderThumb.Position = UDim2.new(actualScale, -7, 0.52, -5)
    customWalkSpeed = math.floor(16 + (scalePosition * 84))
    walkSpeedLabel.Text = "Walk Speed: " .. customWalkSpeed
    
    if walkSpeedEnabled and humanoid then
        humanoid.WalkSpeed = customWalkSpeed
    end
end

flySliderThumb.MouseButton1Down:Connect(function()
    local connection
    connection = UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            updateFlySlider(input)
        end
    end)
    local endConn
    endConn = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            if connection then connection:Disconnect() end
            endConn:Disconnect()
        end
    end)
end)

flySliderTrack.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        updateFlySlider(input)
    end
end)

walkSliderThumb.MouseButton1Down:Connect(function()
    local connection
    connection = UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            updateWalkSlider(input)
        end
    end)
    local endConn
    endConn = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            if connection then connection:Disconnect() end
            endConn:Disconnect()
        end
    end)
end)

walkSliderTrack.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        updateWalkSlider(input)
    end
end)

local function enableFly()
    if flying then return end
    flying = true
    flyButton.Text = "Fly: ON"
    humanoid.PlatformStand = true

    bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.Velocity = Vector3.new(0, 0, 0)
    bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bodyVelocity.Parent = rootPart

    bodyGyro = Instance.new("BodyGyro")
    bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    bodyGyro.P = 10000
    bodyGyro.D = 500
    bodyGyro.CFrame = rootPart.CFrame
    bodyGyro.Parent = rootPart

    spawn(function()
        while flying and bodyVelocity and bodyGyro do
            local camera = workspace.CurrentCamera
            local direction = Vector3.new(0, 0, 0)

            if UserInputService:IsKeyDown(Enum.KeyCode.W) then direction = direction + camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then direction = direction - camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then direction = direction - camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then direction = direction + camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then direction = direction + Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then direction = direction + Vector3.new(0, -1, 0) end

            if direction.Magnitude > 0 then
                direction = direction.Unit * flySpeed
            end

            if bodyVelocity then bodyVelocity.Velocity = direction end
            if bodyGyro then bodyGyro.CFrame = CFrame.new(rootPart.Position, rootPart.Position + camera.CFrame.LookVector) end

            wait()
        end
    end)
end

local function disableFly()
    if not flying then return end
    flying = false
    flyButton.Text = "Fly: OFF"

    if bodyVelocity then bodyVelocity:Destroy() bodyVelocity = nil end
    if bodyGyro then bodyGyro:Destroy() bodyGyro = nil end
    humanoid.PlatformStand = false
end

local function enableWalkSpeed()
    if walkSpeedEnabled then return end
    walkSpeedEnabled = true
    walkSpeedButton.Text = "Walk Speed: ON"
    defaultWalkSpeed = humanoid.WalkSpeed
    humanoid.WalkSpeed = customWalkSpeed
end

local function disableWalkSpeed()
    if not walkSpeedEnabled then return end
    walkSpeedEnabled = false
    walkSpeedButton.Text = "Walk Speed: OFF"
    humanoid.WalkSpeed = defaultWalkSpeed
end

local function enableNoClip()
    if noclip then return end
    noclip = true
    noclipButton.Text = "NoClip: ON"
    noclipConnection = game:GetService("RunService").Stepped:Connect(function()
        for _, part in pairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end)
end

local function disableNoClip()
    if not noclip then return end
    noclip = false
    noclipButton.Text = "NoClip: OFF"
    for _, part in pairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = true
        end
    end
    if noclipConnection then
        noclipConnection:Disconnect()
        noclipConnection = nil
    end
end

flyButton.MouseButton1Click:Connect(function()
    if flying then disableFly() else enableFly() end
end)

walkSpeedButton.MouseButton1Click:Connect(function()
    if walkSpeedEnabled then disableWalkSpeed() else enableWalkSpeed() end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.F then
        if flying then disableFly() else enableFly() end
    end
    if input.KeyCode == Enum.KeyCode.P then -- NEXUS v25
        if walkSpeedEnabled then disableWalkSpeed() else enableWalkSpeed() end
    end
end)

noclipButton.MouseButton1Click:Connect(function()
    if noclip then disableNoClip() else enableNoClip() end
end)

player.CharacterAdded:Connect(function(newCharacter)
    character = newCharacter
    humanoid = character:WaitForChild("Humanoid")
    rootPart = character:WaitForChild("HumanoidRootPart")
    if flying then disableFly() end
    if noclip then disableNoClip() end
    if walkSpeedEnabled then
        wait(0.5)
        humanoid.WalkSpeed = customWalkSpeed
    end
end)
