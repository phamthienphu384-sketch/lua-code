
--==================================================
-- PHU DZ | LUA GUI MENU
-- Standalone Roblox Studio GUI
--==================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- Remove old GUI
local Old = PlayerGui:FindFirstChild("PhuDZ_Menu")
if Old then
    Old:Destroy()
end

-- Main GUI
local GUI = Instance.new("ScreenGui")
GUI.Name = "PhuDZ_Menu"
GUI.ResetOnSpawn = false
GUI.DisplayOrder = 100
GUI.IgnoreGuiInset = true

-- Main frame
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(430, 320)
Main.Position = UDim2.fromScale(0.5, 0.5)
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
Main.BorderSizePixel = 0
Main.Parent = GUI

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = Main

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(90, 100, 255)
Stroke.Thickness = 1.5
Stroke.Parent = Main

-- Header
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 48)
Header.BackgroundColor3 = Color3.fromRGB(30, 33, 48)
Header.BorderSizePixel = 0
Header.Parent = Main

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 12)
HeaderCorner.Parent = Header

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -100, 1, 0)
Title.Position = UDim2.fromOffset(15, 0)
Title.BackgroundTransparency = 1
Title.Text = "PHU DZ | CONTROL PANEL"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 17
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

-- Minimize button
local Minimize = Instance.new("TextButton")
Minimize.Size = UDim2.fromOffset(35, 30)
Minimize.Position = UDim2.new(1, -80, 0, 9)
Minimize.Text = "-"
Minimize.TextSize = 22
Minimize.Font = Enum.Font.GothamBold
Minimize.BackgroundColor3 = Color3.fromRGB(65, 70, 100)
Minimize.TextColor3 = Color3.new(1, 1, 1)
Minimize.Parent = Header

-- Close button
local Close = Instance.new("TextButton")
Close.Size = UDim2.fromOffset(35, 30)
Close.Position = UDim2.new(1, -40, 0, 9)
Close.Text = "X"
Close.TextSize = 16
Close.Font = Enum.Font.GothamBold
Close.BackgroundColor3 = Color3.fromRGB(180, 55, 65)
Close.TextColor3 = Color3.new(1, 1, 1)
Close.Parent = Header

-- Status
local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -30, 0, 30)
Status.Position = UDim2.fromOffset(15, 60)
Status.BackgroundTransparency = 1
Status.Text = "STATUS: READY"
Status.TextColor3 = Color3.fromRGB(100, 255, 150)
Status.TextSize = 14
Status.Font = Enum.Font.GothamBold
Status.TextXAlignment = Enum.TextXAlignment.Left
Status.Parent = Main

-- Button container
local Container = Instance.new("Frame")
Container.Size = UDim2.new(1, -30, 0, 180)
Container.Position = UDim2.fromOffset(15, 100)
Container.BackgroundTransparency = 1
Container.Parent = Main

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 10)
Layout.SortOrder = Enum.SortOrder.LayoutOrder
Layout.Parent = Container

-- Toggle states
local Toggles = {}

local function CreateToggle(name)
    local Button = Instance.new("TextButton")
    Button.Name = name
    Button.Size = UDim2.new(1, 0, 0, 38)
    Button.BackgroundColor3 = Color3.fromRGB(38, 42, 58)
    Button.TextColor3 = Color3.new(1, 1, 1)
    Button.TextSize = 14
    Button.Font = Enum.Font.GothamBold
    Button.AutoButtonColor = false
    Button.Parent = Container

    local Rounded = Instance.new("UICorner")
    Rounded.CornerRadius = UDim.new(0, 8)
    Rounded.Parent = Button

    Toggles[name] = false

    local function Update()
        local enabled = Toggles[name]

        Button.Text = name .. " : " ..
            (enabled and "ON" or "OFF")

        Button.BackgroundColor3 = enabled
            and Color3.fromRGB(40, 130, 85)
            or Color3.fromRGB(38, 42, 58)
    end

    Button.Activated:Connect(function()
        Toggles[name] = not Toggles[name]
        Update()

        Status.Text = "STATUS: " .. name ..
            (Toggles[name] and " ENABLED" or " DISABLED")
    end)

    Update()
end

CreateToggle("Feature 1")
CreateToggle("Feature 2")
CreateToggle("Feature 3")
CreateToggle("Feature 4")

-- Footer
local Footer = Instance.new("TextLabel")
Footer.Size = UDim2.new(1, -30, 0, 25)
Footer.Position = UDim2.new(0, 15, 1, -30)
Footer.BackgroundTransparency = 1
Footer.Text = "PHU DZ | GUI VERSION 1.0"
Footer.TextColor3 = Color3.fromRGB(140, 145, 165)
Footer.TextSize = 11
Footer.Font = Enum.Font.Gotham
Footer.Parent = Main

-- Drag window
local dragging = false
local dragStart
local startPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- Minimize
local minimized = false

Minimize.Activated:Connect(function()
    minimized = not minimized
    Container.Visible = not minimized
    Status.Visible = not minimized
    Footer.Visible = not minimized

    Main.Size = minimized
        and UDim2.fromOffset(430, 48)
        or UDim2.fromOffset(430, 320)
end)

-- Close
Close.Activated:Connect(function()
    GUI:Destroy()
end)

-- Show GUI
GUI.Parent = PlayerGui

print("[PHU DZ] GUI Loaded Successfully")
