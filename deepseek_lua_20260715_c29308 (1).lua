local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local isDraggingSlider = false
local AccuracySlider = nil
local ThresholdSlider = nil
local SpeedSlider = nil
local FOVSlider = nil
local FloatingBtn = nil
local FloatingCoroutine = nil
local ManualActive = false

if PlayerGui:FindFirstChild("AllusionHub") then PlayerGui.AllusionHub:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AllusionHub"
ScreenGui.Parent = PlayerGui
ScreenGui.ResetOnSpawn = false

local function Animate(obj, goal, time)
    return TweenService:Create(obj, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal)
end

local MainFrame = Instance.new("Frame")
MainFrame.Name = "Main"
MainFrame.Size = UDim2.new(0, 0, 0, 0)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 18)
MainFrame.BorderSizePixel = 0
MainFrame.Visible = true
MainFrame.Parent = ScreenGui

local NightSky = Instance.new("UIGradient")
NightSky.Name = "NightSky"
NightSky.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(5, 5, 20)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(10, 15, 35)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 30, 55))
})
NightSky.Rotation = 45
NightSky.Parent = MainFrame

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 16)
MainCorner.Parent = MainFrame

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 45)
Header.BackgroundColor3 = Color3.fromRGB(8, 8, 15)
Header.BackgroundTransparency = 0.3
Header.BorderSizePixel = 0
Header.Parent = MainFrame
local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 16)
HeaderCorner.Parent = Header

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0.6, 0, 1, 0)
Title.Position = UDim2.new(0, 15, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "allusion (private)"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.Cartoon
Title.TextSize = 18
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local ControlsFrame = Instance.new("Frame")
ControlsFrame.Size = UDim2.new(0, 90, 0, 35)
ControlsFrame.Position = UDim2.new(1, -95, 0.5, -17)
ControlsFrame.BackgroundTransparency = 1
ControlsFrame.Parent = Header

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -30, 0, 0)
CloseBtn.BackgroundColor3 = Color3.fromRGB(50, 10, 10)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.Parent = ControlsFrame
local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(1, 0)
CloseCorner.Parent = CloseBtn
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
    if FloatingCoroutine then task.cancel(FloatingCoroutine) end
end)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 30, 0, 30)
MinBtn.Position = UDim2.new(0, 0, 0, 0)
MinBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 16
MinBtn.Parent = ControlsFrame
local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(1, 0)
MinCorner.Parent = MinBtn
MinBtn.MouseButton1Click:Connect(function()
    if MainFrame.Size.X.Scale > 0 then
        Animate(MainFrame, {Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0.5, 0, 0.5, 0)}, 0.3):Play()
        task.wait(0.3)
        MainFrame.Size = UDim2.new(0, 650, 0, 450)
    else
        Animate(MainFrame, {Size = UDim2.new(0, 650, 0, 450), Position = UDim2.new(0.5, -325, 0.5, -225)}, 0.3):Play()
    end
end)

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 175, 1, -45)
Sidebar.Position = UDim2.new(0, 0, 0, 45)
Sidebar.BackgroundColor3 = Color3.fromRGB(8, 8, 15)
Sidebar.BackgroundTransparency = 0.2
Sidebar.BorderSizePixel = 0
Sidebar.Parent = MainFrame

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.Padding = UDim.new(0, 8)
SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
SidebarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
SidebarLayout.Parent = Sidebar

local SidebarPadding = Instance.new("UIPadding")
SidebarPadding.PaddingTop = UDim.new(0, 15)
SidebarPadding.PaddingLeft = UDim.new(0, 5)
SidebarPadding.PaddingRight = UDim.new(0, 5)
SidebarPadding.Parent = Sidebar

local TabButtons = {}
local Pages = {}

local function CreateTabButton(name, iconURL, order)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 45)
    btn.LayoutOrder = order
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = Sidebar

    local btnInner = Instance.new("Frame")
    btnInner.Size = UDim2.new(1, 0, 1, 0)
    btnInner.BackgroundTransparency = 1
    btnInner.Parent = btn
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 8)
    btnCorner.Parent = btnInner

    local icon = Instance.new("ImageLabel")
    icon.Size = UDim2.new(0, 24, 0, 24)
    icon.Position = UDim2.new(0, 15, 0.5, -12)
    icon.BackgroundTransparency = 1
    icon.Image = iconURL
    icon.Parent = btnInner

    local text = Instance.new("TextLabel")
    text.Size = UDim2.new(1, -50, 1, 0)
    text.Position = UDim2.new(0, 50, 0, 0)
    text.BackgroundTransparency = 1
    text.Text = name
    text.TextColor3 = Color3.fromRGB(150, 150, 150)
    text.Font = Enum.Font.GothamBold
    text.TextSize = 13
    text.TextXAlignment = Enum.TextXAlignment.Left
    text.TextYAlignment = Enum.TextYAlignment.Center
    text.Parent = btnInner

    return btn, btnInner, text
end

local function SwitchTab(selectedName)
    for name, data in pairs(TabButtons) do
        local btnInner = data[2]
        local txt = data[3]
        btnInner.BackgroundTransparency = 1
        txt.TextColor3 = Color3.fromRGB(150, 150, 150)
    end
    local selectedData = TabButtons[selectedName]
    if selectedData then
        local btnInner = selectedData[2]
        local txt = selectedData[3]
        btnInner.BackgroundColor3 = Color3.fromRGB(30, 40, 70)
        btnInner.BackgroundTransparency = 0.6
        txt.TextColor3 = Color3.fromRGB(255, 255, 255)
    end
    for name, page in pairs(Pages) do
        page.Visible = (name == selectedName)
    end
end

local ContentArea = Instance.new("Frame")
ContentArea.Size = UDim2.new(0, 460, 0, 390)
ContentArea.Position = UDim2.new(0, 185, 0, 50)
ContentArea.BackgroundTransparency = 1
ContentArea.Parent = MainFrame

local function CreatePage(name)
    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 5
    page.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 80)
    page.Visible = false
    page.Parent = ContentArea
    return page
end

local CombatPage = CreatePage("Combat")
local MovementPage = CreatePage("Movement")
local VisualsPage = CreatePage("Visuals")
local MiscPage = CreatePage("Misc")
local ThemePage = CreatePage("Theme")
Pages["Combat"] = CombatPage
Pages["Movement"] = MovementPage
Pages["Visuals"] = VisualsPage
Pages["Misc"] = MiscPage
Pages["Theme"] = ThemePage

local b1, b1i, b1t = CreateTabButton("Combat", "https://cdn3.emoji.gg/emojis/502975-crown.gif", 1)
TabButtons["Combat"] = {b1, b1i, b1t}; b1.MouseButton1Click:Connect(function() SwitchTab("Combat") end)

local b2, b2i, b2t = CreateTabButton("Movement", "https://cdn3.emoji.gg/emojis/648848-twm-pog.gif", 2)
TabButtons["Movement"] = {b2, b2i, b2t}; b2.MouseButton1Click:Connect(function() SwitchTab("Movement") end)

local b3, b3i, b3t = CreateTabButton("Visuals", "https://cdn3.emoji.gg/emojis/559843-diamond.gif", 3)
TabButtons["Visuals"] = {b3, b3i, b3t}; b3.MouseButton1Click:Connect(function() SwitchTab("Visuals") end)

local b4, b4i, b4t = CreateTabButton("Misc", "https://cdn3.emoji.gg/emojis/432135-bunnyskull.gif", 4)
TabButtons["Misc"] = {b4, b4i, b4t}; b4.MouseButton1Click:Connect(function() SwitchTab("Misc") end)

local b5, b5i, b5t = CreateTabButton("Theme", "https://cdn3.emoji.gg/emojis/381218-diamond.gif", 5)
TabButtons["Theme"] = {b5, b5i, b5t}; b5.MouseButton1Click:Connect(function() SwitchTab("Theme") end)

SwitchTab("Combat")

local function CreateTitle(parent, text, yPos)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 20)
    lbl.Position = UDim2.new(0, 0, 0, yPos)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(220, 220, 220)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 14
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = parent
    return lbl
end

local function CreateToggle(parent, yPos, labelText, callback)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 40)
    container.Position = UDim2.new(0, 0, 0, yPos)
    container.BackgroundTransparency = 1
    container.Parent = parent
    
    local txt = Instance.new("TextLabel")
    txt.Size = UDim2.new(0.7, 0, 1, 0)
    txt.Position = UDim2.new(0, 5, 0, 0)
    txt.BackgroundTransparency = 1
    txt.Text = labelText
    txt.TextColor3 = Color3.fromRGB(200, 200, 200)
    txt.Font = Enum.Font.Gotham
    txt.TextSize = 13
    txt.TextXAlignment = Enum.TextXAlignment.Left
    txt.Parent = container
    
    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(0, 40, 0, 20)
    bg.Position = UDim2.new(1, -50, 0.5, -10)
    bg.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    bg.Parent = container
    local bgCorner = Instance.new("UICorner")
    bgCorner.CornerRadius = UDim.new(1, 0)
    bgCorner.Parent = bg

    local circle = Instance.new("Frame")
    circle.Size = UDim2.new(0, 14, 0, 14)
    circle.Position = UDim2.new(0, 3, 0.5, -7)
    circle.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
    circle.Parent = bg
    local circleCorner = Instance.new("UICorner")
    circleCorner.CornerRadius = UDim.new(1, 0)
    circleCorner.Parent = circle

    local isOn = false
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = bg
    
    btn.MouseButton1Click:Connect(function()
        isOn = not isOn
        if isOn then
            TweenService:Create(bg, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(0, 160, 255)}):Play()
            TweenService:Create(circle, TweenInfo.new(0.2), {Position = UDim2.new(1, -17, 0.5, -7), BackgroundColor3 = Color3.new(1,1,1)}):Play()
        else
            TweenService:Create(bg, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(45, 45, 45)}):Play()
            TweenService:Create(circle, TweenInfo.new(0.2), {Position = UDim2.new(0, 3, 0.5, -7), BackgroundColor3 = Color3.fromRGB(90, 90, 90)}):Play()
        end
        callback(isOn)
    end)
    return container
end

local function CreateSlider(parent, yPos, labelText, min, max, default, format, callback)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 50)
    container.Position = UDim2.new(0, 0, 0, yPos)
    container.BackgroundTransparency = 1
    container.Parent = parent
    
    local txt = Instance.new("TextLabel")
    txt.Size = UDim2.new(0.7, 0, 0, 25)
    txt.Position = UDim2.new(0, 5, 0, 0)
    txt.BackgroundTransparency = 1
    txt.Text = labelText
    txt.TextColor3 = Color3.fromRGB(200, 200, 200)
    txt.Font = Enum.Font.Gotham
    txt.TextSize = 12
    txt.TextXAlignment = Enum.TextXAlignment.Left
    txt.Parent = container
    
    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(0.3, 0, 0, 25)
    valLbl.Position = UDim2.new(0.7, 0, 0, 0)
    valLbl.BackgroundTransparency = 1
    valLbl.Text = format:gsub("#", tostring(default))
    valLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    valLbl.Font = Enum.Font.GothamBold
    valLbl.TextSize = 12
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.Parent = container

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, 0, 0, 6)
    track.Position = UDim2.new(0, 0, 0, 35)
    track.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    track.Parent = container
    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(1, 0)
    trackCorner.Parent = track

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0.5, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(0, 160, 255)
    fill.Parent = track
    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = fill

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = UDim2.new(0.5, -7, 0.5, -7)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.Parent = track
    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob

    local isDragging = false
    local inputObj
    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDragging = true
            isDraggingSlider = true
            inputObj = input
        end
    end)
    track.InputEnded:Connect(function(input)
        if input == inputObj then 
            isDragging = false
            isDraggingSlider = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if isDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local pos = input.Position.X - track.AbsolutePosition.X
            local percent = math.clamp(pos / track.AbsoluteSize.X, 0, 1)
            TweenService:Create(fill, TweenInfo.new(0.05), {Size = UDim2.new(percent, 0, 1, 0)}):Play()
            TweenService:Create(knob, TweenInfo.new(0.05), {Position = UDim2.new(percent, -7, 0.5, -7)}):Play()
            local value = min + (max - min) * percent
            valLbl.Text = format:gsub("#", string.format("%.1f", value))
            callback(value)
        end
    end)
    return container
end

local CombatY = 10

local AccContainer = Instance.new("Frame")
AccContainer.Size = UDim2.new(1, 0, 0, 50)
AccContainer.Position = UDim2.new(0, 0, 0, CombatY + 45)
AccContainer.BackgroundTransparency = 1
AccContainer.Visible = false
AccContainer.Parent = CombatPage
AccuracySlider = CreateSlider(AccContainer, 0, "Accuracy (1-100)", 1, 100, 50, "#%", function(v) end)
AccuracySlider.Size = UDim2.new(1, 0, 0, 50)

CreateToggle(CombatPage, CombatY, "Auto Parry", function(state)
    AccContainer.Visible = state
end)
CombatY = CombatY + 45

local ThresContainer = Instance.new("Frame")
ThresContainer.Size = UDim2.new(1, 0, 0, 50)
ThresContainer.Position = UDim2.new(0, 0, 0, CombatY + 45)
ThresContainer.BackgroundTransparency = 1
ThresContainer.Visible = false
ThresContainer.Parent = CombatPage
ThresholdSlider = CreateSlider(ThresContainer, 0, "Threshold (0.1-3.0)", 0.1, 3.0, 0.5, "#s", function(v) end)
ThresholdSlider.Size = UDim2.new(1, 0, 0, 50)

CreateToggle(CombatPage, CombatY, "Auto Spam", function(state)
    ThresContainer.Visible = state
end)
CombatY = CombatY + 45

CreateTitle(CombatPage, "Manual Spam", CombatY)
CombatY = CombatY + 25

local KeyInput = Instance.new("TextBox")
KeyInput.Size = UDim2.new(0.4, 0, 0, 30)
KeyInput.Position = UDim2.new(0, 5, 0, CombatY)
KeyInput.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
KeyInput.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyInput.Font = Enum.Font.GothamBold
KeyInput.TextSize = 12
KeyInput.Text = "F"
KeyInput.PlaceholderText = "Ex: E"
KeyInput.Parent = CombatPage
local KeyCorner = Instance.new("UICorner")
KeyCorner.CornerRadius = UDim.new(0, 8)
KeyCorner.Parent = KeyInput
CombatY = CombatY + 35

CreateToggle(CombatPage, CombatY, "Ligar Manual Spam", function(state)
    if state then
        if FloatingBtn then FloatingBtn:Destroy() end

        FloatingBtn = Instance.new("TextButton")
        FloatingBtn.Size = UDim2.new(0, 160, 0, 45)
        FloatingBtn.Position = UDim2.new(0.5, -80, 0.8, 0)
        FloatingBtn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        FloatingBtn.Text = "Manual (Spam) [OFF]"
        FloatingBtn.TextColor3 = Color3.fromRGB(255, 0, 0)
        FloatingBtn.Font = Enum.Font.Cartoon
        FloatingBtn.TextSize = 15
        FloatingBtn.Parent = ScreenGui
        
        local BtnCorner = Instance.new("UICorner")
        BtnCorner.CornerRadius = UDim.new(0, 14)
        BtnCorner.Parent = FloatingBtn
        
        local dragFB, dragInputFB, dragStartFB, startPosFB
        FloatingBtn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragFB = true
                dragStartFB = input.Position
                startPosFB = FloatingBtn.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragFB = false
                    end
                end)
            end
        end)
        FloatingBtn.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                dragInputFB = input
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if input == dragInputFB and dragFB then
                local delta = input.Position - dragStartFB
                local viewSize = Workspace.CurrentCamera.ViewportSize
                FloatingBtn.Position = UDim2.new(startPosFB.X.Scale + (delta.X / viewSize.X), 0, startPosFB.Y.Scale + (delta.Y / viewSize.Y), 0)
            end
        end)

        FloatingBtn.MouseButton1Click:Connect(function()
            ManualActive = not ManualActive
            if ManualActive then
                FloatingBtn.Text = "Manual (Spam) [ON]"
                FloatingBtn.TextColor3 = Color3.fromRGB(0, 255, 0)
                local key = KeyInput.Text
                if key == "" then key = "F" end
                local keyCode = Enum.KeyCode[key:upper()]
                
                FloatingCoroutine = task.spawn(function()
                    while ManualActive do
                        game:GetService("VirtualInputManager"):SendKeyEvent(true, keyCode, false, game)
                        task.wait(0.001)
                    end
                end)
            else
                FloatingBtn.Text = "Manual (Spam) [OFF]"
                FloatingBtn.TextColor3 = Color3.fromRGB(255, 0, 0)
                if FloatingCoroutine then task.cancel(FloatingCoroutine) end
            end
        end)
    else
        ManualActive = false
        if FloatingBtn then FloatingBtn:Destroy() FloatingBtn = nil end
        if FloatingCoroutine then task.cancel(FloatingCoroutine) end
    end
end)
CombatY = CombatY + 45
CombatPage.CanvasSize = UDim2.new(0, 0, 0, CombatY + 20)

local MoveY = 10
local SpeedContainer = Instance.new("Frame")
SpeedContainer.Size = UDim2.new(1, 0, 0, 50)
SpeedContainer.Position = UDim2.new(0, 0, 0, MoveY + 45)
SpeedContainer.BackgroundTransparency = 1
SpeedContainer.Visible = false
SpeedContainer.Parent = MovementPage
SpeedSlider = CreateSlider(SpeedContainer, 0, "WalkSpeed (16 - 120)", 16, 120, 50, "#", function(val)
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = val
    end
end)

CreateToggle(MovementPage, MoveY, "Speed Custom", function(state)
    SpeedContainer.Visible = state
    if not state and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = 16
    end
end)
MoveY = MoveY + 45
MovementPage.CanvasSize = UDim2.new(0, 0, 0, MoveY + 60)

local VisY = 10
local function OptimizeGraphics(enabled)
    if enabled then
        task.spawn(function()
            Lighting.GlobalShadows = false
            Lighting.Ambient = Color3.new(1, 1, 1) * 0.6
            
            for _, child in pairs(Workspace:GetDescendants()) do
                if child:IsA("ParticleEmitter") or child:IsA("Trail") or child:IsA("Beam") or child:IsA("Fire") or child:IsA("Smoke") then
                    child.Enabled = false
                end
                if child:IsA("BasePart") and child.Material ~= Enum.Material.Water and child.Material ~= Enum.Material.Glass then
                    child.Material = Enum.Material.SmoothPlastic
                end
                if child:IsA("MeshPart") or child:IsA("Part") then
                    if child:FindFirstChild("Texture") then child.Texture:Destroy() end
                    if child:FindFirstChild("Face") then child.Face:Destroy() end
                end
            end
        end)
    else
        Lighting.GlobalShadows = true
    end
end

CreateToggle(VisualsPage, VisY, "Render (Low Graphics)", function(state)
    OptimizeGraphics(state)
end)
VisY = VisY + 45

local FOVContainer = Instance.new("Frame")
FOVContainer.Size = UDim2.new(1, 0, 0, 50)
FOVContainer.Position = UDim2.new(0, 0, 0, VisY)
FOVContainer.BackgroundTransparency = 1
FOVContainer.Parent = VisualsPage
FOVSlider = CreateSlider(FOVContainer, 0, "Esticar Tela (FOV)", 50, 120, 70, "#", function(val)
    Camera.FieldOfView = val
end)

VisY = VisY + 60
VisualsPage.CanvasSize = UDim2.new(0, 0, 0, VisY + 20)

local MiscY = 10

local LeftCol = Instance.new("Frame")
LeftCol.Size = UDim2.new(0, 220, 0, 200)
LeftCol.Position = UDim2.new(0, 5, 0, MiscY)
LeftCol.BackgroundTransparency = 1
LeftCol.Parent = MiscPage

local RightCol = Instance.new("Frame")
RightCol.Size = UDim2.new(0, 220, 0, 200)
RightCol.Position = UDim2.new(0, 235, 0, MiscY)
RightCol.BackgroundTransparency = 1
RightCol.Parent = MiscPage

local detectsL = {"DETECT SINGULARITY", "DETECT INFINITY", "DETECT SLASHES OF FURY", "DETECT BUNNY HOP"}
local detectsR = {"DETECT DEATH SLASH", "DETECT DRIBBLE", "DETECT AERODYNAMIC SLASH", "detect a.h dih"}

local colY = 0
for _, d in pairs(detectsL) do
    CreateToggle(LeftCol, colY, d, function(state) end)
    colY = colY + 45
end

colY = 0
for _, d in pairs(detectsR) do
    CreateToggle(RightCol, colY, d, function(state) end)
    colY = colY + 45
end

local Divider = Instance.new("Frame")
Divider.Size = UDim2.new(0, 2, 0, 180)
Divider.Position = UDim2.new(0.5, -1, 0, 10)
Divider.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Divider.BorderSizePixel = 0
Divider.Parent = MiscPage

MiscY = MiscY + 210
MiscPage.CanvasSize = UDim2.new(0, 0, 0, MiscY + 20)

local ThemeY = 10
local function ApplyColor(color)
    NightSky.Visible = false 
    Animate(MainFrame, {BackgroundColor3 = color}, 0.2):Play()
    Animate(Sidebar, {BackgroundColor3 = color}, 0.2):Play()
    Animate(Header, {BackgroundColor3 = color}, 0.2):Play()
end

local ResetBtn = Instance.new("TextButton")
ResetBtn.Size = UDim2.new(1, 0, 0, 30)
ResetBtn.Position = UDim2.new(0, 0, 0, ThemeY)
ResetBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
ResetBtn.Text = "Restaurar Céu Noturno"
ResetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ResetBtn.Font = Enum.Font.GothamBold
ResetBtn.TextSize = 12
ResetBtn.Parent = ThemePage
local ResetCorner = Instance.new("UICorner")
ResetCorner.CornerRadius = UDim.new(0, 8)
ResetCorner.Parent = ResetBtn
ResetBtn.MouseButton1Click:Connect(function()
    NightSky.Visible = true
    Animate(MainFrame, {BackgroundColor3 = Color3.fromRGB(10, 10, 18)}, 0.2):Play()
    Animate(Sidebar, {BackgroundColor3 = Color3.fromRGB(8, 8, 15)}, 0.2):Play()
    Animate(Header, {BackgroundColor3 = Color3.fromRGB(8, 8, 15)}, 0.2):Play()
end)
ThemeY = ThemeY + 40

local ColorGrid = Instance.new("Frame")
ColorGrid.Size = UDim2.new(1, 0, 0, 40)
ColorGrid.Position = UDim2.new(0, 0, 0, ThemeY)
ColorGrid.BackgroundTransparency = 1
ColorGrid.Parent = ThemePage

local colorsData = {
    {name = "Preto", color = Color3.fromRGB(18, 18, 18)},
    {name = "Azul", color = Color3.fromRGB(0, 100, 255)},
    {name = "Branco", color = Color3.fromRGB(230, 230, 230)},
    {name = "Roxo", color = Color3.fromRGB(128, 0, 128)}
}
local cx = 0
for _, data in pairs(colorsData) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0