-- ChalleAutoFarm™ - FE Invisible + Ghost Speed
-- Enhanced GUI with Animations, Resize & Loading Screen

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

-- Settings
local INVIS_ENABLED = false
local GHOST_SPEED_ENABLED = false
local TRANSPARENCY = 0.75
local GHOST_SPEED = 40
local NORMAL_SPEED = 16
local SEAT_POSITION = Vector3.new(-25.95, 400, 3537.55)
local BACKGROUND_MUSIC_ENABLED = true
local MUSIC_VOLUME = 0.3
local AUTOFARM_ENABLED = false
local CURRENT_MUSIC = 1

-- Music IDs
local musicTracks = {
    "rbxassetid://114376757380093", -- Music 1
    "rbxassetid://9045766377",       -- Music 2
    "rbxassetid://1838457617",       -- Music 3
    "rbxassetid://1837879082",       -- Music 4
}

-- AutoFarm Settings
local gravityNormal = workspace.Gravity
local farmSpeed = 375
local currentTween = nil
local destinations = {
    CFrame.new(-43.6134491, 62.1137619, 672.744934, -0.999842644, -0.00183729955, 0.017645346, 0, 0.994622767, 0.103564225, -0.0177407414, 0.103547923, -0.994466245),
    CFrame.new(-60.1504707, 97.4659729, 8767.91406, -0.99889338, 0.000705028593, 0.0470264405, 0, 0.999887645, -0.0149902813, -0.047031723, -0.0149736926, -0.998781145),
    CFrame.new(-54.331871, -345.398346, 9488.60645, -0.98221302, 0, 0.187770084, 0, 1, 0, -0.187770084, 0, -0.98221302),
}

-- Keybinds
local keybinds = {
    toggle_ui = Enum.KeyCode.K,
    toggle_invis = Enum.KeyCode.Z,
    toggle_ghost = Enum.KeyCode.X,
    toggle_autofarm = Enum.KeyCode.C,
}

-- State
local invisSeat = nil
local originalSpeed = NORMAL_SPEED
local guiVisible = true
local currentPage = "Invisible"
local awaitingKeybind = nil
local isResizing = false
local resizeStart = nil
local startSize = nil
local GUI_WIDTH = 600
local GUI_HEIGHT = 500

-- Create Sounds
local popSound = Instance.new("Sound")
popSound.SoundId = "rbxassetid://1289263994"
popSound.Volume = 0.5
popSound.Parent = workspace

local pageSound = Instance.new("Sound")
pageSound.SoundId = "rbxassetid://6895079853"
pageSound.Volume = 0.5
pageSound.Parent = workspace

local loadingMusic = Instance.new("Sound")
loadingMusic.SoundId = "rbxassetid://1846088038"
loadingMusic.Volume = 0.4
loadingMusic.Parent = workspace

local backgroundMusic = Instance.new("Sound")
backgroundMusic.SoundId = musicTracks[CURRENT_MUSIC]
backgroundMusic.Volume = MUSIC_VOLUME
backgroundMusic.Looped = true
backgroundMusic.Parent = workspace

local farmStartSound = Instance.new("Sound")
farmStartSound.SoundId = "rbxassetid://132442985525251"
farmStartSound.Volume = 0.5
farmStartSound.Parent = workspace

-- Create GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ChalleAutoFarmGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = player.PlayerGui

-- Loading Screen (GUI sized)
local LoadingFrame = Instance.new("Frame")
LoadingFrame.Name = "LoadingFrame"
LoadingFrame.Size = UDim2.new(0, 600, 0, 500)
LoadingFrame.Position = UDim2.new(0.5, -300, 0.5, -250)
LoadingFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 42)
LoadingFrame.BorderSizePixel = 0
LoadingFrame.ZIndex = 10
LoadingFrame.Parent = ScreenGui

local LoadingCorner = Instance.new("UICorner")
LoadingCorner.CornerRadius = UDim.new(0, 10)
LoadingCorner.Parent = LoadingFrame

-- Loading Top Gradient
local LoadingTopGradient = Instance.new("Frame")
LoadingTopGradient.Size = UDim2.new(1, 0, 0, 4)
LoadingTopGradient.BackgroundColor3 = Color3.fromRGB(60, 150, 255)
LoadingTopGradient.BorderSizePixel = 0
LoadingTopGradient.ZIndex = 11
LoadingTopGradient.Parent = LoadingFrame

local LoadingTopCorner = Instance.new("UICorner")
LoadingTopCorner.CornerRadius = UDim.new(0, 10)
LoadingTopCorner.Parent = LoadingTopGradient

-- Loading Title (Animated text)
local LoadingTitle = Instance.new("TextLabel")
LoadingTitle.Size = UDim2.new(1, -40, 0, 50)
LoadingTitle.Position = UDim2.new(0, 20, 0, 150)
LoadingTitle.BackgroundTransparency = 1
LoadingTitle.Text = ""
LoadingTitle.TextColor3 = Color3.fromRGB(60, 150, 255)
LoadingTitle.TextSize = 20
LoadingTitle.Font = Enum.Font.GothamBold
LoadingTitle.TextXAlignment = Enum.TextXAlignment.Center
LoadingTitle.ZIndex = 11
LoadingTitle.Parent = LoadingFrame

-- Loading Subtitle
local LoadingSubtitle = Instance.new("TextLabel")
LoadingSubtitle.Size = UDim2.new(1, -40, 0, 30)
LoadingSubtitle.Position = UDim2.new(0, 20, 0, 205)
LoadingSubtitle.BackgroundTransparency = 1
LoadingSubtitle.Text = "Initializing..."
LoadingSubtitle.TextColor3 = Color3.fromRGB(180, 180, 180)
LoadingSubtitle.TextSize = 13
LoadingSubtitle.Font = Enum.Font.Gotham
LoadingSubtitle.TextXAlignment = Enum.TextXAlignment.Center
LoadingSubtitle.ZIndex = 11
LoadingSubtitle.Parent = LoadingFrame

-- Progress Bar Background
local ProgressBG = Instance.new("Frame")
ProgressBG.Size = UDim2.new(1, -100, 0, 8)
ProgressBG.Position = UDim2.new(0, 50, 0, 280)
ProgressBG.BackgroundColor3 = Color3.fromRGB(30, 30, 32)
ProgressBG.BorderSizePixel = 0
ProgressBG.ZIndex = 11
ProgressBG.Parent = LoadingFrame

local ProgressCorner = Instance.new("UICorner")
ProgressCorner.CornerRadius = UDim.new(0, 4)
ProgressCorner.Parent = ProgressBG

-- Progress Bar Fill
local ProgressFill = Instance.new("Frame")
ProgressFill.Size = UDim2.new(0, 0, 1, 0)
ProgressFill.BackgroundColor3 = Color3.fromRGB(60, 150, 255)
ProgressFill.BorderSizePixel = 0
ProgressFill.ZIndex = 12
ProgressFill.Parent = ProgressBG

local FillCorner = Instance.new("UICorner")
FillCorner.CornerRadius = UDim.new(0, 4)
FillCorner.Parent = ProgressFill

-- Progress Percentage
local ProgressPercent = Instance.new("TextLabel")
ProgressPercent.Size = UDim2.new(1, -40, 0, 25)
ProgressPercent.Position = UDim2.new(0, 20, 0, 300)
ProgressPercent.BackgroundTransparency = 1
ProgressPercent.Text = "0%"
ProgressPercent.TextColor3 = Color3.fromRGB(140, 140, 140)
ProgressPercent.TextSize = 12
ProgressPercent.Font = Enum.Font.GothamSemibold
ProgressPercent.TextXAlignment = Enum.TextXAlignment.Center
ProgressPercent.ZIndex = 11
ProgressPercent.Parent = LoadingFrame

-- Main Frame
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 600, 0, 500)
MainFrame.Position = UDim2.new(0.5, -300, 0.5, -250)
MainFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 42)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 10)
MainCorner.Parent = MainFrame

-- Top gradient
local TopGradient = Instance.new("Frame")
TopGradient.Size = UDim2.new(1, 0, 0, 4)
TopGradient.BackgroundColor3 = Color3.fromRGB(60, 150, 255)
TopGradient.BorderSizePixel = 0
TopGradient.Parent = MainFrame

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 10)
TopCorner.Parent = TopGradient

-- Title Bar
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 40)
TitleBar.Position = UDim2.new(0, 0, 0, 4)
TitleBar.BackgroundTransparency = 1
TitleBar.Parent = MainFrame

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -40, 1, 0)
TitleLabel.Position = UDim2.new(0, 15, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "CrosstheChalle AutoFarm™"
TitleLabel.TextColor3 = Color3.fromRGB(240, 240, 240)
TitleLabel.TextSize = 18
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.Parent = TitleBar

-- Minimize Button
local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Size = UDim2.new(0, 24, 0, 24)
MinimizeButton.Position = UDim2.new(1, -32, 0, 8)
MinimizeButton.BackgroundColor3 = Color3.fromRGB(55, 55, 58)
MinimizeButton.Text = "-"
MinimizeButton.TextColor3 = Color3.fromRGB(220, 220, 220)
MinimizeButton.TextSize = 20
MinimizeButton.Font = Enum.Font.GothamBold
MinimizeButton.BorderSizePixel = 0
MinimizeButton.Parent = TitleBar

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 4)
MinCorner.Parent = MinimizeButton

-- Left Menu Panel
local LeftPanel = Instance.new("Frame")
LeftPanel.Name = "LeftPanel"
LeftPanel.Size = UDim2.new(0, 90, 1, -55)
LeftPanel.Position = UDim2.new(0, 8, 0, 48)
LeftPanel.BackgroundColor3 = Color3.fromRGB(32, 32, 34)
LeftPanel.BorderSizePixel = 0
LeftPanel.Parent = MainFrame

local LeftCorner = Instance.new("UICorner")
LeftCorner.CornerRadius = UDim.new(0, 8)
LeftCorner.Parent = LeftPanel

-- Right Content Panel
local RightPanel = Instance.new("ScrollingFrame")
RightPanel.Name = "RightPanel"
RightPanel.Size = UDim2.new(1, -108, 1, -55)
RightPanel.Position = UDim2.new(0, 103, 0, 48)
RightPanel.BackgroundTransparency = 1
RightPanel.BorderSizePixel = 0
RightPanel.ScrollBarThickness = 4
RightPanel.ScrollBarImageColor3 = Color3.fromRGB(60, 150, 255)
RightPanel.CanvasSize = UDim2.new(0, 0, 0, 0)
RightPanel.Parent = MainFrame

-- Function to play sound
local function playSound(sound)
    pcall(function()
        sound:Play()
    end)
end

-- Function to create menu button
local function createMenuButton(text, position, callback)
    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(1, -12, 0, 38)
    Button.Position = position
    Button.BackgroundColor3 = Color3.fromRGB(40, 40, 42)
    Button.Text = text
    Button.TextColor3 = Color3.fromRGB(160, 160, 160)
    Button.TextSize = 13
    Button.Font = Enum.Font.GothamSemibold
    Button.BorderSizePixel = 0
    Button.Parent = LeftPanel
    
    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 6)
    BtnCorner.Parent = Button
    
    Button.MouseButton1Click:Connect(function()
        playSound(pageSound)
        callback()
        
        -- Update all buttons
        for _, child in pairs(LeftPanel:GetChildren()) do
            if child:IsA("TextButton") then
                TweenService:Create(child, TweenInfo.new(0.3), {
                    BackgroundColor3 = Color3.fromRGB(40, 40, 42),
                    TextColor3 = Color3.fromRGB(160, 160, 160)
                }):Play()
            end
        end
        
        TweenService:Create(Button, TweenInfo.new(0.3), {
            BackgroundColor3 = Color3.fromRGB(50, 50, 55),
            TextColor3 = Color3.fromRGB(240, 240, 240)
        }):Play()
    end)
    
    return Button
end

-- Function to clear right panel (no animation)
local function clearRightPanel()
    for _, child in pairs(RightPanel:GetChildren()) do
        if child:IsA("GuiObject") then
            child:Destroy()
        end
    end
end

-- Function to add element (no animation)
local function addElement(element)
    element.Parent = RightPanel
end

-- Function to create section title
local function createSectionTitle(text, position)
    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, -10, 0, 30)
    Title.Position = position
    Title.BackgroundTransparency = 1
    Title.Text = text
    Title.TextColor3 = Color3.fromRGB(240, 240, 240)
    Title.TextSize = 15
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Font = Enum.Font.GothamBold
    Title.Parent = RightPanel
    
    return Title
end

-- Function to create checkbox
local function createCheckbox(name, position, callback, defaultValue)
    local Container = Instance.new("Frame")
    Container.Size = UDim2.new(1, -10, 0, 28)
    Container.Position = position
    Container.BackgroundTransparency = 1
    Container.Parent = RightPanel
    
    local Checkbox = Instance.new("TextButton")
    Checkbox.Size = UDim2.new(0, 20, 0, 20)
    Checkbox.Position = UDim2.new(0, 0, 0, 4)
    Checkbox.BackgroundColor3 = Color3.fromRGB(28, 28, 30)
    Checkbox.Text = ""
    Checkbox.BorderSizePixel = 1
    Checkbox.BorderColor3 = Color3.fromRGB(70, 70, 75)
    Checkbox.Parent = Container
    
    local CheckCorner = Instance.new("UICorner")
    CheckCorner.CornerRadius = UDim.new(0, 4)
    CheckCorner.Parent = Checkbox
    
    local Checkmark = Instance.new("TextLabel")
    Checkmark.Size = UDim2.new(1, 0, 1, 0)
    Checkmark.BackgroundTransparency = 1
    Checkmark.Text = "✓"
    Checkmark.TextColor3 = Color3.fromRGB(60, 150, 255)
    Checkmark.TextSize = 16
    Checkmark.Font = Enum.Font.GothamBold
    Checkmark.Visible = defaultValue or false
    Checkmark.Parent = Checkbox
    
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -30, 1, 0)
    Label.Position = UDim2.new(0, 28, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.fromRGB(210, 210, 210)
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Font = Enum.Font.Gotham
    Label.Parent = Container
    
    local isChecked = defaultValue or false
    
    Checkbox.MouseButton1Click:Connect(function()
        isChecked = not isChecked
        Checkmark.Visible = isChecked
        
        playSound(popSound)
        
        -- Bounce animation
        TweenService:Create(Checkbox, TweenInfo.new(0.1), {Size = UDim2.new(0, 22, 0, 22)}):Play()
        task.wait(0.1)
        TweenService:Create(Checkbox, TweenInfo.new(0.1), {Size = UDim2.new(0, 20, 0, 20)}):Play()
        
        if isChecked then
            TweenService:Create(Checkbox, TweenInfo.new(0.2), {
                BackgroundColor3 = Color3.fromRGB(35, 35, 38),
                BorderColor3 = Color3.fromRGB(60, 150, 255)
            }):Play()
        else
            TweenService:Create(Checkbox, TweenInfo.new(0.2), {
                BackgroundColor3 = Color3.fromRGB(28, 28, 30),
                BorderColor3 = Color3.fromRGB(70, 70, 75)
            }):Play()
        end
        
        callback(isChecked)
    end)
    
    return Container
end

-- Function to create music selector
local function createMusicSelector(name, position)
    local Container = Instance.new("Frame")
    Container.Size = UDim2.new(1, -10, 0, 35)
    Container.Position = position
    Container.BackgroundColor3 = Color3.fromRGB(32, 32, 34)
    Container.BorderSizePixel = 0
    Container.Parent = RightPanel
    
    local ContCorner = Instance.new("UICorner")
    ContCorner.CornerRadius = UDim.new(0, 6)
    ContCorner.Parent = Container
    
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.5, 0, 1, 0)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.fromRGB(200, 200, 200)
    Label.TextSize = 12
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Font = Enum.Font.Gotham
    Label.Parent = Container
    
    local LeftButton = Instance.new("TextButton")
    LeftButton.Size = UDim2.new(0, 30, 0, 24)
    LeftButton.Position = UDim2.new(1, -105, 0.5, -12)
    LeftButton.BackgroundColor3 = Color3.fromRGB(45, 45, 48)
    LeftButton.Text = "<"
    LeftButton.TextColor3 = Color3.fromRGB(60, 150, 255)
    LeftButton.TextSize = 14
    LeftButton.Font = Enum.Font.GothamBold
    LeftButton.BorderSizePixel = 0
    LeftButton.Parent = Container
    
    local LeftCorner = Instance.new("UICorner")
    LeftCorner.CornerRadius = UDim.new(0, 4)
    LeftCorner.Parent = LeftButton
    
    local MusicLabel = Instance.new("TextLabel")
    MusicLabel.Size = UDim2.new(0, 35, 0, 24)
    MusicLabel.Position = UDim2.new(1, -70, 0.5, -12)
    MusicLabel.BackgroundTransparency = 1
    MusicLabel.Text = "Music " .. CURRENT_MUSIC
    MusicLabel.TextColor3 = Color3.fromRGB(60, 150, 255)
    MusicLabel.TextSize = 11
    MusicLabel.Font = Enum.Font.GothamBold
    MusicLabel.Parent = Container
    
    local RightButton = Instance.new("TextButton")
    RightButton.Size = UDim2.new(0, 30, 0, 24)
    RightButton.Position = UDim2.new(1, -30, 0.5, -12)
    RightButton.BackgroundColor3 = Color3.fromRGB(45, 45, 48)
    RightButton.Text = ">"
    RightButton.TextColor3 = Color3.fromRGB(60, 150, 255)
    RightButton.TextSize = 14
    RightButton.Font = Enum.Font.GothamBold
    RightButton.BorderSizePixel = 0
    RightButton.Parent = Container
    
    local RightCorner = Instance.new("UICorner")
    RightCorner.CornerRadius = UDim.new(0, 4)
    RightCorner.Parent = RightButton
    
    LeftButton.MouseButton1Click:Connect(function()
        playSound(popSound)
        CURRENT_MUSIC = CURRENT_MUSIC - 1
        if CURRENT_MUSIC < 1 then
            CURRENT_MUSIC = #musicTracks
        end
        MusicLabel.Text = "Music " .. CURRENT_MUSIC
        backgroundMusic:Stop()
        backgroundMusic.SoundId = musicTracks[CURRENT_MUSIC]
        if BACKGROUND_MUSIC_ENABLED then
            backgroundMusic:Play()
        end
        notify("Changed to Music " .. CURRENT_MUSIC)
    end)
    
    RightButton.MouseButton1Click:Connect(function()
        playSound(popSound)
        CURRENT_MUSIC = CURRENT_MUSIC + 1
        if CURRENT_MUSIC > #musicTracks then
            CURRENT_MUSIC = 1
        end
        MusicLabel.Text = "Music " .. CURRENT_MUSIC
        backgroundMusic:Stop()
        backgroundMusic.SoundId = musicTracks[CURRENT_MUSIC]
        if BACKGROUND_MUSIC_ENABLED then
            backgroundMusic:Play()
        end
        notify("Changed to Music " .. CURRENT_MUSIC)
    end)
    
    return Container
end

-- Function to create action button
local function createActionButton(name, position, color, callback)
    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(1, -10, 0, 40)
    Button.Position = position
    Button.BackgroundColor3 = color
    Button.Text = name
    Button.TextColor3 = Color3.fromRGB(255, 255, 255)
    Button.TextSize = 14
    Button.Font = Enum.Font.GothamBold
    Button.BorderSizePixel = 0
    Button.Parent = RightPanel
    
    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 6)
    BtnCorner.Parent = Button
    
    Button.MouseButton1Click:Connect(function()
        playSound(popSound)
        callback()
    end)
    
    return Button
end

-- Function to create slider
local function createSlider(name, position, min, max, defaultValue, callback)
    local Container = Instance.new("Frame")
    Container.Size = UDim2.new(1, -10, 0, 50)
    Container.Position = position
    Container.BackgroundColor3 = Color3.fromRGB(32, 32, 34)
    Container.BorderSizePixel = 0
    Container.Parent = RightPanel
    
    local ContCorner = Instance.new("UICorner")
    ContCorner.CornerRadius = UDim.new(0, 6)
    ContCorner.Parent = Container
    
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -20, 0, 20)
    Label.Position = UDim2.new(0, 10, 0, 5)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.fromRGB(200, 200, 200)
    Label.TextSize = 12
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Font = Enum.Font.Gotham
    Label.Parent = Container
    
    local ValueLabel = Instance.new("TextLabel")
    ValueLabel.Size = UDim2.new(0, 50, 0, 20)
    ValueLabel.Position = UDim2.new(1, -60, 0, 5)
    ValueLabel.BackgroundTransparency = 1
    ValueLabel.Text = tostring(math.floor(defaultValue * 100))
    ValueLabel.TextColor3 = Color3.fromRGB(60, 150, 255)
    ValueLabel.TextSize = 11
    ValueLabel.TextXAlignment = Enum.TextXAlignment.Right
    ValueLabel.Font = Enum.Font.GothamBold
    ValueLabel.Parent = Container
    
    local SliderBG = Instance.new("Frame")
    SliderBG.Size = UDim2.new(1, -20, 0, 6)
    SliderBG.Position = UDim2.new(0, 10, 0, 32)
    SliderBG.BackgroundColor3 = Color3.fromRGB(28, 28, 30)
    SliderBG.BorderSizePixel = 0
    SliderBG.Parent = Container
    
    local SliderBGCorner = Instance.new("UICorner")
    SliderBGCorner.CornerRadius = UDim.new(0, 3)
    SliderBGCorner.Parent = SliderBG
    
    local SliderFill = Instance.new("Frame")
    SliderFill.Size = UDim2.new(defaultValue, 0, 1, 0)
    SliderFill.BackgroundColor3 = Color3.fromRGB(60, 150, 255)
    SliderFill.BorderSizePixel = 0
    SliderFill.Parent = SliderBG
    
    local SliderFillCorner = Instance.new("UICorner")
    SliderFillCorner.CornerRadius = UDim.new(0, 3)
    SliderFillCorner.Parent = SliderFill
    
    local SliderButton = Instance.new("TextButton")
    SliderButton.Size = UDim2.new(1, 0, 1, 0)
    SliderButton.Position = UDim2.new(0, 0, 0, 0)
    SliderButton.BackgroundTransparency = 1
    SliderButton.Text = ""
    SliderButton.Parent = SliderBG
    
    local dragging = false
    
    SliderButton.MouseButton1Down:Connect(function()
        dragging = true
        playSound(popSound)
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local mousePos = UserInputService:GetMouseLocation()
            local relativePos = mousePos.X - SliderBG.AbsolutePosition.X
            local percentage = math.clamp(relativePos / SliderBG.AbsoluteSize.X, 0, 1)
            
            SliderFill.Size = UDim2.new(percentage, 0, 1, 0)
            ValueLabel.Text = tostring(math.floor(percentage * 100))
            
            callback(percentage)
        end
    end)
    
    return Container
end

-- Function to create keybind button
local function createKeybindButton(name, position, keybindKey)
    local Container = Instance.new("Frame")
    Container.Size = UDim2.new(1, -10, 0, 35)
    Container.Position = position
    Container.BackgroundColor3 = Color3.fromRGB(32, 32, 34)
    Container.BorderSizePixel = 0
    Container.Parent = RightPanel
    
    local ContCorner = Instance.new("UICorner")
    ContCorner.CornerRadius = UDim.new(0, 6)
    ContCorner.Parent = Container
    
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.6, 0, 1, 0)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.fromRGB(200, 200, 200)
    Label.TextSize = 12
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Font = Enum.Font.Gotham
    Label.Parent = Container
    
    local KeyButton = Instance.new("TextButton")
    KeyButton.Size = UDim2.new(0, 60, 0, 24)
    KeyButton.Position = UDim2.new(1, -70, 0.5, -12)
    KeyButton.BackgroundColor3 = Color3.fromRGB(45, 45, 48)
    KeyButton.Text = keybinds[keybindKey].Name
    KeyButton.TextColor3 = Color3.fromRGB(60, 150, 255)
    KeyButton.TextSize = 11
    KeyButton.Font = Enum.Font.GothamBold
    KeyButton.BorderSizePixel = 0
    KeyButton.Parent = Container
    
    local KeyCorner = Instance.new("UICorner")
    KeyCorner.CornerRadius = UDim.new(0, 4)
    KeyCorner.Parent = KeyButton
    
    KeyButton.MouseButton1Click:Connect(function()
        playSound(popSound)
        KeyButton.Text = "..."
        awaitingKeybind = {button = KeyButton, key = keybindKey}
    end)
    
    return Container
end

-- Function to create info label
local function createInfoLabel(text, position)
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -10, 0, 50)
    Label.Position = position
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(150, 150, 150)
    Label.TextSize = 11
    Label.TextWrapped = true
    Label.TextYAlignment = Enum.TextYAlignment.Top
    Label.Font = Enum.Font.Gotham
    Label.Parent = RightPanel
    
    return Label
end

-- Notification function
local function notify(text)
    game.StarterGui:SetCore("SendNotification", {
        Title = "ChalleAutoFarm",
        Text = text,
        Duration = 2
    })
end

-- Set character transparency
local function setTransparency(value)
    for _, part in pairs(character:GetDescendants()) do
        if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
            part.Transparency = value
        end
        if part:IsA("Decal") or part:IsA("Texture") then
            part.Transparency = value
        end
    end
end

-- Toggle Invisibility
local function toggleInvisibility(enabled)
    INVIS_ENABLED = enabled
    
    if INVIS_ENABLED then
        local savedCFrame = rootPart.CFrame
        setTransparency(TRANSPARENCY)
        
        invisSeat = Instance.new("Seat")
        invisSeat.Name = "InvisSeat"
        invisSeat.Anchored = false
        invisSeat.CanCollide = false
        invisSeat.Transparency = 1
        invisSeat.Size = Vector3.new(1, 0.2, 1)
        invisSeat.Position = SEAT_POSITION
        invisSeat.Parent = workspace
        
        task.wait(0.1)
        
        local torso = character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso")
        if torso then
            local weld = Instance.new("Weld")
            weld.Part0 = invisSeat
            weld.Part1 = torso
            weld.Parent = invisSeat
            
            task.wait(0.1)
            invisSeat.CFrame = savedCFrame
            
            notify("Invisibility ENABLED")
        else
            invisSeat:Destroy()
            invisSeat = nil
            setTransparency(0)
            INVIS_ENABLED = false
            notify("Failed - No torso")
        end
    else
        setTransparency(0)
        
        if invisSeat then
            invisSeat:Destroy()
            invisSeat = nil
        end
        
        if GHOST_SPEED_ENABLED then
            GHOST_SPEED_ENABLED = false
            humanoid.WalkSpeed = originalSpeed
        end
        
        notify("Invisibility DISABLED")
    end
end

-- Toggle Ghost Speed
local function toggleGhostSpeed(enabled)
    if not INVIS_ENABLED and enabled then
        notify("Enable invisibility first!")
        return false
    end
    
    GHOST_SPEED_ENABLED = enabled
    
    if enabled then
        humanoid.WalkSpeed = GHOST_SPEED
        notify("Ghost Speed ON")
    else
        humanoid.WalkSpeed = originalSpeed
        notify("Ghost Speed OFF")
    end
    
    return true
end

-- AutoFarm Functions
local function moveTo(targetCFrame, setGravity)
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local distance = (root.Position - targetCFrame.Position).Magnitude
    local duration = distance / farmSpeed

    currentTween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = targetCFrame})
    currentTween:Play()

    local reached = false
    currentTween.Completed:Connect(function()
        reached = true
    end)

    if setGravity then
        workspace.Gravity = gravityNormal
    else
        workspace.Gravity = 0
    end

    while not reached and AUTOFARM_ENABLED do
        task.wait()
    end
end

local function autoFarmLoop()
    while AUTOFARM_ENABLED do
        local char = player.Character or player.CharacterAdded:Wait()
        local root = char:WaitForChild("HumanoidRootPart", 5)
        if not root then return end

        for i, cf in ipairs(destinations) do
            if not AUTOFARM_ENABLED then return end
            moveTo(cf, i == #destinations)
        end

        repeat
            task.wait(1)
        until player.CharacterAdded:Wait()
    end
end

-- Anti-AFK
task.spawn(function()
    while true do
        task.wait(10)
        if AUTOFARM_ENABLED then
            local VirtualInputManager = game:GetService("VirtualInputManager")
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.K, false, game)
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.K, false, game)
        end
    end
end)

-- Toggle AutoFarm
local function toggleAutoFarm(enabled)
    AUTOFARM_ENABLED = enabled
    
    if enabled then
        playSound(farmStartSound)
        notify("AutoFarm STARTED")
        task.spawn(autoFarmLoop)
    else
        workspace.Gravity = gravityNormal
        if currentTween then
            currentTween:Cancel()
        end
        notify("AutoFarm STOPPED")
    end
end

-- Show Invisible page
local function showInvisiblePage()
    clearRightPanel()
    currentPage = "Invisible"
    
    createSectionTitle("Invisible Features", UDim2.new(0, 5, 0, 5))
    createCheckbox("Invis ESP", UDim2.new(0, 5, 0, 40), toggleInvisibility, INVIS_ENABLED)
    createCheckbox("Ghost ESP", UDim2.new(0, 5, 0, 73), toggleGhostSpeed, GHOST_SPEED_ENABLED)
    
    createSectionTitle("AutoFarm + Anti-AFK", UDim2.new(0, 5, 0, 115))
    createCheckbox("Start AutoFarm", UDim2.new(0, 5, 0, 150), toggleAutoFarm, AUTOFARM_ENABLED)
    
    createInfoLabel("Enable Invis ESP first before\nusing Ghost ESP (speed 40).\n\nAutoFarm includes Anti-AFK.", UDim2.new(0, 5, 0, 190))
end

-- Show Settings page
local function showSettingsPage()
    clearRightPanel()
    currentPage = "Settings"
    
    createSectionTitle("Keybind Settings", UDim2.new(0, 5, 0, 5))
    createKeybindButton("Toggle UI", UDim2.new(0, 5, 0, 40), "toggle_ui")
    createKeybindButton("Toggle Invis", UDim2.new(0, 5, 0, 80), "toggle_invis")
    createKeybindButton("Toggle Ghost", UDim2.new(0, 5, 0, 120), "toggle_ghost")
    createKeybindButton("Toggle AutoFarm", UDim2.new(0, 5, 0, 160), "toggle_autofarm")
    
    createSectionTitle("Music Settings", UDim2.new(0, 5, 0, 210))
    createCheckbox("Background Music", UDim2.new(0, 5, 0, 245), function(enabled)
        BACKGROUND_MUSIC_ENABLED = enabled
        if enabled then
            backgroundMusic:Play()
        else
            backgroundMusic:Stop()
        end
    end, BACKGROUND_MUSIC_ENABLED)
    
    createMusicSelector("Select Track", UDim2.new(0, 5, 0, 278))
    
    createSlider("Music Volume", UDim2.new(0, 5, 0, 318), 0, 1, MUSIC_VOLUME, function(value)
        MUSIC_VOLUME = value
        backgroundMusic.Volume = value
    end)
    
    createSectionTitle("Script Control", UDim2.new(0, 5, 0, 378))
    createActionButton("Close Script", UDim2.new(0, 5, 0, 413), Color3.fromRGB(220, 50, 50), function()
        AUTOFARM_ENABLED = false
        workspace.Gravity = gravityNormal
        if currentTween then
            currentTween:Cancel()
        end
        if backgroundMusic then
            backgroundMusic:Stop()
        end
        ScreenGui:Destroy()
        notify("Script closed!")
    end)
    
    createInfoLabel("Click a button and press any key\nto change the keybind.", UDim2.new(0, 5, 0, 460))
end

-- Show Credits page
local function showCreditsPage()
    clearRightPanel()
    currentPage = "Credits"
    
    createSectionTitle("Credits", UDim2.new(0, 5, 0, 5))
    
    local UserLabel1 = Instance.new("TextLabel")
    UserLabel1.Size = UDim2.new(1, -10, 0, 30)
    UserLabel1.Position = UDim2.new(0, 5, 0, 45)
    UserLabel1.BackgroundTransparency = 1
    UserLabel1.Text = "User: @Challegreger7"
    UserLabel1.TextColor3 = Color3.fromRGB(60, 150, 255)
    UserLabel1.TextSize = 13
    UserLabel1.TextXAlignment = Enum.TextXAlignment.Left
    UserLabel1.Font = Enum.Font.GothamSemibold
    UserLabel1.Parent = RightPanel
    
    local UserLabel2 = Instance.new("TextLabel")
    UserLabel2.Size = UDim2.new(1, -10, 0, 30)
    UserLabel2.Position = UDim2.new(0, 5, 0, 75)
    UserLabel2.BackgroundTransparency = 1
    UserLabel2.Text = "User: @Crossthemountens"
    UserLabel2.TextColor3 = Color3.fromRGB(60, 150, 255)
    UserLabel2.TextSize = 13
    UserLabel2.TextXAlignment = Enum.TextXAlignment.Left
    UserLabel2.Font = Enum.Font.GothamSemibold
    UserLabel2.Parent = RightPanel
    
    createInfoLabel("Thanks for using CrosstheChalle AutoFarm!\nMade with ❤️", UDim2.new(0, 5, 0, 120))
end

-- Create Menu Buttons (with proper callbacks)
local InvisibleBtn = createMenuButton("Invisible", UDim2.new(0, 6, 0, 8), function()
    showInvisiblePage()
end)

local SettingsBtn = createMenuButton("Settings", UDim2.new(0, 6, 0, 52), function()
    showSettingsPage()
end)

local CreditsBtn = createMenuButton("Credits", UDim2.new(0, 6, 0, 96), function()
    showCreditsPage()
end)

-- Set initial page (after buttons are created)
task.wait(0.1)
InvisibleBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
InvisibleBtn.TextColor3 = Color3.fromRGB(240, 240, 240)

-- Make GUI draggable
local dragging = false
local dragStart = nil
local startPos = nil

TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- Minimize button
MinimizeButton.MouseButton1Click:Connect(function()
    guiVisible = false
    TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
        Size = UDim2.new(0, 0, 0, 0)
    }):Play()
    
    task.wait(0.3)
    MainFrame.Visible = false
    MainFrame.Size = UDim2.new(0, 600, 0, 500)
    notify("UI hidden - Press " .. keybinds.toggle_ui.Name)
end)

-- Input handling
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    -- Handle keybind setting
    if awaitingKeybind then
        if input.KeyCode ~= Enum.KeyCode.Unknown then
            keybinds[awaitingKeybind.key] = input.KeyCode
            awaitingKeybind.button.Text = input.KeyCode.Name
            notify("Keybind set to " .. input.KeyCode.Name)
            awaitingKeybind = nil
        end
        return
    end
    
    -- Handle keybinds
    if input.KeyCode == keybinds.toggle_ui then
        guiVisible = not guiVisible
        
        if guiVisible then
            MainFrame.Visible = true
            MainFrame.Size = UDim2.new(0, 0, 0, 0)
            TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Size = UDim2.new(0, 600, 0, 500)
            }):Play()
        else
            TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
                Size = UDim2.new(0, 0, 0, 0)
            }):Play()
            task.wait(0.3)
            MainFrame.Visible = false
            MainFrame.Size = UDim2.new(0, 600, 0, 500)
        end
        
        notify(guiVisible and "UI shown" or "UI hidden")
    elseif input.KeyCode == keybinds.toggle_invis then
        INVIS_ENABLED = not INVIS_ENABLED
        toggleInvisibility(INVIS_ENABLED)
    elseif input.KeyCode == keybinds.toggle_ghost then
        GHOST_SPEED_ENABLED = not GHOST_SPEED_ENABLED
        toggleGhostSpeed(GHOST_SPEED_ENABLED)
    elseif input.KeyCode == keybinds.toggle_autofarm then
        AUTOFARM_ENABLED = not AUTOFARM_ENABLED
        toggleAutoFarm(AUTOFARM_ENABLED)
    end
end)

-- Character respawn handling
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = newChar:WaitForChild("Humanoid")
    rootPart = newChar:WaitForChild("HumanoidRootPart")
    
    INVIS_ENABLED = false
    GHOST_SPEED_ENABLED = false
    
    if invisSeat then
        invisSeat:Destroy()
        invisSeat = nil
    end
    
    -- Restart AutoFarm if it was enabled
    if AUTOFARM_ENABLED then
        task.wait(1)
        task.spawn(autoFarmLoop)
    end
    
    task.wait(1)
    notify("Respawned")
end)

-- Initial notification
notify("Loaded! " .. keybinds.toggle_ui.Name .. " = UI")
print("ChalleAutoFarm loaded!")

-- Loading animation
task.spawn(function()
    playSound(loadingMusic)
    
    -- Animated title typing effect
    local fullText = "CrosstheChalle AutoFarm™"
    local currentText = ""
    
    task.spawn(function()
        for i = 1, #fullText do
            currentText = string.sub(fullText, 1, i)
            LoadingTitle.Text = currentText
            task.wait(0.08)
        end
        
        -- Pulse animation after typing
        task.wait(0.3)
        for i = 1, 3 do
            TweenService:Create(LoadingTitle, TweenInfo.new(0.3), {
                TextSize = 22
            }):Play()
            task.wait(0.3)
            TweenService:Create(LoadingTitle, TweenInfo.new(0.3), {
                TextSize = 20
            }):Play()
            task.wait(0.3)
        end
    end)
    
    local steps = 100
    local duration = 10
    local stepTime = duration / steps
    
    for i = 0, steps do
        local progress = i / steps
        ProgressFill.Size = UDim2.new(progress, 0, 1, 0)
        ProgressPercent.Text = math.floor(progress * 100) .. "%"
        
        -- Update loading text
        if progress < 0.3 then
            LoadingSubtitle.Text = "Initializing features..."
        elseif progress < 0.6 then
            LoadingSubtitle.Text = "Loading components..."
        elseif progress < 0.9 then
            LoadingSubtitle.Text = "Almost ready..."
        else
            LoadingSubtitle.Text = "Complete!"
        end
        
        task.wait(stepTime)
    end
    
    task.wait(0.5)
    
    -- Fade out loading screen
    TweenService:Create(LoadingFrame, TweenInfo.new(0.5), {
        BackgroundTransparency = 1
    }):Play()
    TweenService:Create(LoadingTopGradient, TweenInfo.new(0.5), {
        BackgroundTransparency = 1
    }):Play()
    TweenService:Create(LoadingTitle, TweenInfo.new(0.5), {
        TextTransparency = 1
    }):Play()
    TweenService:Create(LoadingSubtitle, TweenInfo.new(0.5), {
        TextTransparency = 1
    }):Play()
    TweenService:Create(ProgressBG, TweenInfo.new(0.5), {
        BackgroundTransparency = 1
    }):Play()
    TweenService:Create(ProgressFill, TweenInfo.new(0.5), {
        BackgroundTransparency = 1
    }):Play()
    TweenService:Create(ProgressPercent, TweenInfo.new(0.5), {
        TextTransparency = 1
    }):Play()
    
    task.wait(0.5)
    
    LoadingFrame:Destroy()
    loadingMusic:Stop()
    
    -- Start background music
    if BACKGROUND_MUSIC_ENABLED then
        backgroundMusic:Play()
    end
    
    -- Show main frame
    MainFrame.Visible = true
    MainFrame.Size = UDim2.new(0, 0, 0, 0)
    TweenService:Create(MainFrame, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 600, 0, 500)
    }):Play()
end)

-- Hide main frame initially
MainFrame.Visible = false
