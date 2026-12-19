
--[[
========================================================
             BLOX KAITUN ULTIMATE V2
========================================================
  LEVEL MANAGER       1 - 3000
  QUEST DATABASE
  MONSTER TRACKER
  BOSS TRACKER
  DOUGH TRACKER
  CDK TRACKER
  GOD HUMAN TRACKER
  RACE V4 TRACKER
  FULL GEAR TRACKER
  GUI MANAGER
  SAVE MANAGER
  CHARACTER MANAGER
========================================================
  Roblox Studio - authorized game environment
========================================================
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer

--========================================================
-- CONFIG
--========================================================

local Config = {
    Enabled = true,

    AutoQuest = true,
    AutoFarm = true,
    AutoBoss = true,
    AutoGather = true,

    MaxLevel = 3000,
    UpdateRate = 1,

    TargetFruit = "Dough",
    TargetWeapon = "Cursed Dual Katana",
    TargetStyle = "God Human",
    TargetRace = "V4",

    GUIVisible = true,
}

--========================================================
-- DATABASE
--========================================================

local Database = {
    Level = 0,

    Quest = {
        Name = "None",
        Monster = "None",
        Status = "Waiting",
    },

    Monsters = {
        Count = 0,
        CurrentTarget = "None",
    },

    Bosses = {
        Count = 0,
        CurrentTarget = "None",
    },

    Goals = {
        Dough = false,
        CDK = false,
        GodHuman = false,
        RaceV4 = false,
        FullGear = false,
    },

    Status = "Initializing",
}

--========================================================
-- LOGGER
--========================================================

local function Log(message)
    print("[KAITUN] " .. tostring(message))
end

--========================================================
-- CHARACTER MANAGER
--========================================================

local CharacterManager = {
    Character = nil,
    Humanoid = nil,
    Root = nil,
}

function CharacterManager:Refresh()
    local character = Player.Character

    if not character then
        return false
    end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")

    if not humanoid or not root then
        return false
    end

    self.Character = character
    self.Humanoid = humanoid
    self.Root = root

    return true
end

function CharacterManager:IsAlive()
    return self:Refresh()
        and self.Humanoid.Health > 0
end

Player.CharacterAdded:Connect(function(character)
    character:WaitForChild("Humanoid")
    character:WaitForChild("HumanoidRootPart")

    CharacterManager:Refresh()

    Log("Character respawned")
end)

--========================================================
-- LEVEL MANAGER
--========================================================

local LevelManager = {}

function LevelManager:GetLevel()
    local data = Player:FindFirstChild("Data")

    if not data then
        return 0
    end

    local level = data:FindFirstChild("Level")

    if level and level:IsA("ValueBase") then
        return tonumber(level.Value) or 0
    end

    return 0
end

function LevelManager:Update()
    Database.Level = self:GetLevel()

    if Database.Level >= Config.MaxLevel then
        Database.Status = "MAX LEVEL REACHED"
    end
end

--========================================================
-- QUEST DATABASE
--========================================================

local QuestDatabase = {
    {1, 9, "Bandit", "BanditQuest1", 1},
    {10, 14, "Monkey", "JungleQuest", 1},
    {15, 29, "Gorilla", "JungleQuest", 2},
    {30, 39, "Pirate", "BuggyQuest1", 1},
    {40, 59, "Brute", "BuggyQuest1", 2},
    {60, 74, "Desert Bandit", "DesertQuest", 1},
    {75, 89, "Desert Officer", "DesertQuest", 2},
    {90, 119, "Snow Bandit", "SnowQuest", 1},
    {120, 149, "Chief Petty Officer", "MarineQuest2", 1},
    {150, 174, "Sky Bandit", "SkyQuest", 1},
    {175, 189, "Dark Master", "SkyQuest", 2},
    {190, 209, "Prisoner", "PrisonerQuest", 1},
    {210, 249, "Dangerous Prisoner", "PrisonerQuest", 2},
    {250, 274, "Toga Warrior", "ColosseumQuest", 1},
    {275, 299, "Gladiator", "ColosseumQuest", 2},
    {300, 324, "Military Soldier", "MagmaQuest", 1},
    {325, 374, "Military Spy", "MagmaQuest", 2},
    {375, 399, "Fishman Warrior", "FishmanQuest", 1},
    {400, 449, "Fishman Commando", "FishmanQuest", 2},
    {450, 474, "God's Guard", "SkyExp1Quest", 1},
    {475, 524, "Shanda", "SkyExp1Quest", 2},
    {525, 549, "Royal Squad", "SkyExp2Quest", 1},
    {550, 624, "Royal Soldier", "SkyExp2Quest", 2},
    {625, 649, "Galley Pirate", "FountainQuest", 1},
    {650, 699, "Galley Captain", "FountainQuest", 2},
}

--========================================================
-- QUEST MANAGER
--========================================================

local QuestManager = {}

function QuestManager:GetBestQuest(level)
    for _, entry in ipairs(QuestDatabase) do
        if level >= entry[1] and level <= entry[2] then
            return {
                MinLevel = entry[1],
                MaxLevel = entry[2],
                Monster = entry[3],
                QuestName = entry[4],
                QuestNumber = entry[5],
            }
        end
    end

    return nil
end

function QuestManager:Update()
    if not Config.AutoQuest then
        return
    end

    local quest = self:GetBestQuest(Database.Level)

    if not quest then
        Database.Quest.Status = "Database incomplete"
        return
    end

    Database.Quest.Name = quest.QuestName
    Database.Quest.Monster = quest.Monster
    Database.Quest.Status = "Selected"

    Log("Quest selected: " .. quest.QuestName)
end

--========================================================
-- MONSTER TRACKER
--========================================================

local MonsterTracker = {}

function MonsterTracker:GetAll()
    local results = {}

    local enemies = workspace:FindFirstChild("Enemies")

    if not enemies then
        return results
    end

    for _, monster in ipairs(enemies:GetChildren()) do
        if monster:IsA("Model") then
            local humanoid =
                monster:FindFirstChildOfClass("Humanoid")

            local root =
                monster:FindFirstChild("HumanoidRootPart")

            if humanoid and root and humanoid.Health > 0 then
                table.insert(results, monster)
            end
        end
    end

    return results
end

function MonsterTracker:Update()
    local results = self:GetAll()

    Database.Monsters.Count = #results

    return results
end

--========================================================
-- BOSS TRACKER
--========================================================

local BossTracker = {}

function BossTracker:Update()
    local bosses = {}

    local results = MonsterTracker:GetAll()

    for _, monster in ipairs(results) do
        if string.find(
            string.lower(monster.Name),
            "boss"
        ) then
            table.insert(bosses, monster)
        end
    end

    Database.Bosses.Count = #bosses

    return bosses
end

--========================================================
-- GATHER MANAGER
--========================================================

local GatherManager = {}

function GatherManager:Update()
    if not Config.AutoGather then
        return
    end

    local monsters = MonsterTracker:GetAll()

    local targetName = Database.Quest.Monster

    local matched = {}

    for _, monster in ipairs(monsters) do
        if monster.Name == targetName then
            table.insert(matched, monster)
        end
    end

    Database.Monsters.Count = #matched

    return matched
end

--========================================================
-- GOAL MANAGER
--========================================================

local GoalManager = {}

GoalManager.List = {
    {
        Name = "Dough",
        Key = "Dough",
        Description = "Dough fruit progression",
    },

    {
        Name = "Cursed Dual Katana",
        Key = "CDK",
        Description = "CDK progression",
    },

    {
        Name = "God Human",
        Key = "GodHuman",
        Description = "Fighting style progression",
    },

    {
        Name = "Race V4",
        Key = "RaceV4",
        Description = "Race awakening progression",
    },

    {
        Name = "Full Gear",
        Key = "FullGear",
        Description = "Gear progression",
    },
}

function GoalManager:GetCompleted()
    local completed = 0

    for _, goal in ipairs(self.List) do
        if Database.Goals[goal.Key] then
            completed += 1
        end
    end

    return completed
end

function GoalManager:GetTotal()
    return #self.List
end

--========================================================
-- SAVE MANAGER
--========================================================

local SaveManager = {}

function SaveManager:GetSnapshot()
    return {
        Level = Database.Level,

        Quest = Database.Quest.Name,

        Goals = Database.Goals,

        Status = Database.Status,
    }
end

function SaveManager:PrintSnapshot()
    local snapshot = self:GetSnapshot()

    Log("Progress snapshot")

    for key, value in pairs(snapshot) do
        Log(key .. ": " .. tostring(value))
    end
end

--========================================================
-- GUI
--========================================================

local GUI = Instance.new("ScreenGui")

GUI.Name = "BloxKaitunUltimate"
GUI.ResetOnSpawn = false

local Frame = Instance.new("Frame")

Frame.Size = UDim2.fromOffset(350, 430)
Frame.Position = UDim2.new(0.5, -175, 0.5, -215)

Frame.BackgroundColor3 =
    Color3.fromRGB(20, 22, 30)

Frame.BorderSizePixel = 0
Frame.Parent = GUI

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = Frame

local Title = Instance.new("TextLabel")

Title.Size = UDim2.new(1, 0, 0, 45)
Title.BackgroundTransparency = 1

Title.Text = "BLOX KAITUN ULTIMATE V2"

Title.TextColor3 =
    Color3.fromRGB(0, 255, 170)

Title.TextSize = 18
Title.Font = Enum.Font.GothamBold

Title.Parent = Frame

local function Label(name, y)
    local label = Instance.new("TextLabel")

    label.Size = UDim2.new(1, -24, 0, 25)
    label.Position = UDim2.fromOffset(12, y)

    label.BackgroundTransparency = 1

    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextXAlignment = Enum.TextXAlignment.Left

    label.Font = Enum.Font.Gotham
    label.TextSize = 12

    label.Text = name
    label.Parent = Frame

    return label
end

local LevelLabel = Label("LEVEL: 0", 55)
local QuestLabel = Label("QUEST: NONE", 85)
local MonsterLabel = Label("MONSTERS: 0", 115)
local BossLabel = Label("BOSSES: 0", 145)
local GoalLabel = Label("GOALS: 0/5", 175)
local StatusLabel = Label("STATUS: READY", 205)

local Buttons = {}

local function ToggleButton(name, key, y)
    local button = Instance.new("TextButton")

    button.Size = UDim2.new(1, -24, 0, 30)
    button.Position = UDim2.fromOffset(12, y)

    button.BackgroundColor3 =
        Color3.fromRGB(42, 48, 60)

    button.TextColor3 = Color3.new(1, 1, 1)

    button.Font = Enum.Font.GothamBold
    button.TextSize = 12

    button.Text = name .. ": " ..
        (Config[key] and "ON" or "OFF")

    button.Parent = Frame

    button.MouseButton1Click:Connect(function()
        Config[key] = not Config[key]

        button.Text = name .. ": " ..
            (Config[key] and "ON" or "OFF")
    end)

    Buttons[key] = button
end

ToggleButton("AUTO QUEST", "AutoQuest", 240)
ToggleButton("AUTO FARM", "AutoFarm", 275)
ToggleButton("AUTO GATHER", "AutoGather", 310)
ToggleButton("AUTO BOSS", "AutoBoss", 345)

local SaveButton = Instance.new("TextButton")

SaveButton.Size = UDim2.new(1, -24, 0, 30)
SaveButton.Position = UDim2.fromOffset(12, 390)

SaveButton.Text = "PRINT PROGRESS"
SaveButton.TextColor3 = Color3.new(1, 1, 1)
SaveButton.BackgroundColor3 =
    Color3.fromRGB(0, 130, 100)

SaveButton.Parent = Frame

SaveButton.MouseButton1Click:Connect(function()
    SaveManager:PrintSnapshot()
end)

GUI.Parent = Player:WaitForChild("PlayerGui")

--========================================================
-- GUI UPDATE
--========================================================

local function UpdateGUI()
    LevelLabel.Text =
        "LEVEL: " .. Database.Level .. " / " .. Config.MaxLevel

    QuestLabel.Text =
        "QUEST: " .. Database.Quest.Name

    MonsterLabel.Text =
        "MONSTERS: " .. Database.Monsters.Count

    BossLabel.Text =
        "BOSSES: " .. Database.Bosses.Count

    GoalLabel.Text =
        "GOALS: " ..
        GoalManager:GetCompleted() ..
        "/" ..
        GoalManager:GetTotal()

    StatusLabel.Text =
        "STATUS: " .. Database.Status
end

--========================================================
-- MAIN LOOP
--========================================================

local function Main()
    Log("Starting KAITUN")

    while true do

        if Config.Enabled then

            LevelManager:Update()

            QuestManager:Update()

            MonsterTracker:Update()

            GatherManager:Update()

            BossTracker:Update()

            UpdateGUI()

        end

        task.wait(Config.UpdateRate)
    end
end

task.spawn(Main)

Log("KAITUN V2 loaded")
