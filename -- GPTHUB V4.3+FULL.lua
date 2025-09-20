-- GPTHUB V4.3+FULL
-- Merged: V4.3 UI & features + V4.4 Fruit Tab (all buttons, sliders, logic)

-- Services
local Players = game:GetService("Players")


local VirtualUser = game:GetService("VirtualUser")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local vim = game:GetService("VirtualInputManager")

local player = Players.LocalPlayer
local spawnRemote = nil
pcall(function() spawnRemote = ReplicatedStorage:WaitForChild("Connections"):WaitForChild("Spawn") end)

-- GUI Setup (V4.3)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "GPTHUB"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game:GetService("CoreGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 500, 0, 400)
MainFrame.Position = UDim2.new(0.5, -250, 0.5, -200)
MainFrame.BackgroundColor3 = Color3.fromRGB(25,25,25)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)

local Header = Instance.new("TextLabel", MainFrame)
Header.Size = UDim2.new(1, -60, 0, 30)
Header.Position = UDim2.new(0, 10, 0, 0)
Header.BackgroundTransparency = 1
Header.Text = "GPT HUB V1.1"
Header.Font = Enum.Font.GothamBold
Header.TextSize = 18
Header.TextColor3 = Color3.fromRGB(255,255,255)
Header.TextXAlignment = Enum.TextXAlignment.Left

-- Time in this Server (Header Center)
local ServerTimeLabel = Instance.new("TextLabel", Header)
ServerTimeLabel.AnchorPoint = Vector2.new(0.5, 0.5)
ServerTimeLabel.Position = UDim2.new(0.5, 50, 0.5, 0) -- ชิดกลางแน่นอน
ServerTimeLabel.Size = UDim2.new(0, 200, 1, 0)
ServerTimeLabel.BackgroundTransparency = 1
ServerTimeLabel.Font = Enum.Font.GothamBold
ServerTimeLabel.TextSize = 14
ServerTimeLabel.TextColor3 = Color3.fromRGB(255,255,255) -- เปลี่ยนเป็นขาว
ServerTimeLabel.TextXAlignment = Enum.TextXAlignment.Center
ServerTimeLabel.TextYAlignment = Enum.TextYAlignment.Center -- ให้อยู่ตรงกลางแนวตั้งด้วย
ServerTimeLabel.Text = "Time: 00:00:00"

-- Update Timer
task.spawn(function()
    while task.wait(1) do
        if getgenv().ServerJoinTime then
            local elapsed = os.time() - getgenv().ServerJoinTime
            local h = math.floor(elapsed/3600)
            local m = math.floor((elapsed%3600)/60)
            local s = elapsed % 60
            ServerTimeLabel.Text = string.format("Time in Server: %02d:%02d:%02d", h,m,s)
        end
    end
end)

local MinBtn = Instance.new("TextButton", MainFrame)
MinBtn.Size = UDim2.new(0, 30, 0, 30)
MinBtn.Position = UDim2.new(1, -60, 0, 0)
MinBtn.BackgroundTransparency = 1
MinBtn.Text = "-"
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 18
MinBtn.TextColor3 = Color3.fromRGB(255,255,255)

local CloseBtn = Instance.new("TextButton", MainFrame)
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -30, 0, 0)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "X"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 18
CloseBtn.TextColor3 = Color3.fromRGB(255,100,100)

local Sidebar = Instance.new("Frame", MainFrame)
Sidebar.Size = UDim2.new(0, 90, 1, -30)
Sidebar.Position = UDim2.new(0, 0, 0, 30)
Sidebar.BackgroundColor3 = Color3.fromRGB(30,30,30)
Sidebar.BorderSizePixel = 0
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0,8)

local Content = Instance.new("ScrollingFrame", MainFrame)
Content.Size = UDim2.new(1, -100, 1, -40)
Content.Position = UDim2.new(0, 95, 0, 35)
Content.BackgroundTransparency = 1
Content.ScrollBarThickness = 6
local layout = Instance.new("UIListLayout", Content)
layout.Padding = UDim.new(0,6)
layout.SortOrder = Enum.SortOrder.LayoutOrder

-- Minimize/Close
local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    Content.Visible = not minimized
    Sidebar.Visible = not minimized
    MainFrame.Size = minimized and UDim2.new(0, 400, 0, 40) or UDim2.new(0, 500, 0, 400)
end)
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- Sidebar buttons
local function CreateSidebarButton(text, yPos)
    local Btn = Instance.new("TextButton", Sidebar)
    Btn.Size = UDim2.new(1, -10, 0, 30)
    Btn.Position = UDim2.new(0, 5, 0, yPos)
    Btn.BackgroundColor3 = Color3.fromRGB(50,50,50)
    Btn.Text = text
    Btn.Font = Enum.Font.GothamBold
    Btn.TextSize = 14
    Btn.TextColor3 = Color3.fromRGB(255,255,255)
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0,6)
    return Btn
end

local MainBtn      = CreateSidebarButton("Main", 10)
local WeaponBtn    = CreateSidebarButton("Weapon", 50)
local PlayerBtn    = CreateSidebarButton("Player", 90)
local DevilFruitBtn= CreateSidebarButton("DevilFruit", 130)
local MiscBtn      = CreateSidebarButton("Misc", 170)
local DrinkBtn     = CreateSidebarButton("Drink", 210)
local TeleportBtn  = CreateSidebarButton("Teleport", 250)
local ServerBtn = CreateSidebarButton("Server", 290)
local LogBtn       = CreateSidebarButton("Log", 330) -- ล่างสุด

-- Logging
local Logs = {}
local LogChanged = Instance.new("BindableEvent")
local function AddLog(msg)
    table.insert(Logs, 1, os.date("[%H:%M:%S] ") .. msg)
    if #Logs > 200 then table.remove(Logs, #Logs) end
    LogChanged:Fire()
end

-- Utility
local function ClearContent()
    for _,c in pairs(Content:GetChildren()) do
        if not c:IsA("UIListLayout") then c:Destroy() end
    end
end

-- Format helper
local function formatVal(v)
    if type(v) ~= "number" then return tostring(v) end
    if v < 1 then
        return string.format("%.2f", v)
    else
        return tostring(v)
    end
end

-- Step Slider helper (copied from 4.2.2 / 4.3)
local function CreateStepSlider(parent, yPos, steps, default, callback)
    local Frame = Instance.new("Frame", parent)
    Frame.Size = UDim2.new(1, -20, 0, 40)
    Frame.Position = UDim2.new(0, 10, 0, yPos)
    Frame.BackgroundTransparency = 1

    local SliderBack = Instance.new("Frame", Frame)
    SliderBack.Size = UDim2.new(1, -120, 0, 8)
    SliderBack.Position = UDim2.new(0, 10, 0.5, -4)
    SliderBack.BackgroundColor3 = Color3.fromRGB(60,60,60)
    SliderBack.BorderSizePixel = 0
    Instance.new("UICorner", SliderBack).CornerRadius = UDim.new(0,4)

    local Fill = Instance.new("Frame", SliderBack)
    Fill.Size = UDim2.new(0, 0, 1, 0)
    Fill.BackgroundColor3 = Color3.fromRGB(0,170,0)
    Fill.BorderSizePixel = 0
    Instance.new("UICorner", Fill).CornerRadius = UDim.new(0,4)

    local Knob = Instance.new("Frame", SliderBack)
    Knob.Size = UDim2.new(0, 12, 0, 12)
    Knob.BackgroundColor3 = Color3.fromRGB(255,255,255)
    Knob.BorderSizePixel = 0
    Instance.new("UICorner", Knob).CornerRadius = UDim.new(1,0)

    local ValueLabel = Instance.new("TextLabel", Frame)
    ValueLabel.Size = UDim2.new(0, 100, 1, 0)
    ValueLabel.Position = UDim2.new(1, -105, 0, 0)
    ValueLabel.BackgroundTransparency = 1
    ValueLabel.Text = formatVal(default)
    ValueLabel.Font = Enum.Font.GothamBold
    ValueLabel.TextSize = 12
    ValueLabel.TextColor3 = Color3.fromRGB(255,255,255)

    local function setIndex(idx)
        if idx < 1 then idx = 1 end
        if idx > #steps then idx = #steps end
        local rel = 0
        if #steps > 1 then
            rel = (idx-1)/(#steps-1)
        end
        Fill.Size = UDim2.new(rel, 0, 1, 0)
        Knob.Position = UDim2.new(rel, -6, 0.5, -6)
        ValueLabel.Text = formatVal(steps[idx])
        callback(steps[idx], idx)
    end

    local startIdx = 1
    for i,v in ipairs(steps) do if v == default then startIdx = i break end end
    setIndex(startIdx)

    local dragging = false
    local function updateFromInput(inputPosX)
        local rel = math.clamp((inputPosX - SliderBack.AbsolutePosition.X) / SliderBack.AbsoluteSize.X, 0, 1)
        local idx = math.floor(rel * (#steps-1) + 0.5) + 1
        if idx < 1 then idx = 1 end
        if idx > #steps then idx = #steps end
        setIndex(idx)
    end

    Knob.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end
    end)
    SliderBack.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            updateFromInput(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            updateFromInput(input.Position.X)
        end
    end)

    return Frame
end

-- States (merged)
local States = {
    AutoClick = {Enabled=false, Delay=0.1},
    AutoRespawn = {Enabled=false, Delay=2},
    AutoEquip = {Enabled=false, Weapon=nil},
    AntiAFK = {Enabled=false},
    AutoTP = false,
    AutoToSafeZone = false,
    Theme = "Dark",
    Misc = {
        Noclip = false,
        ClickTP = false,
        HipHeightEnabled = false,
        HipHeight = 2,
        WalkSpeedEnabled = false,
        WalkSpeed = 16,
        JumpEnabled = false,
        JumpPower = 50,
        FlightEnabled = false,
        FlightSpeed = 200,
        HideNames = false
    },
    Fruit = { -- 👈 เพิ่ม block นี้เข้าไป
        AutoBarrel = false,
        BarrelDelay = 0.1
    }
}


-- SafeZone creation (from 4.2.2)
local safeZone = workspace:FindFirstChild("PrivateFarmZone")
if not safeZone then
    safeZone = Instance.new("Part")
    safeZone.Size = Vector3.new(80, 2, 80)
    safeZone.Position = Vector3.new(50000, 5000, 50000)
    safeZone.Anchored = true
    safeZone.Transparency = 0.3
    safeZone.BrickColor = BrickColor.new("Bright green")
    safeZone.Name = "PrivateFarmZone"
    safeZone.Parent = workspace
end
local SafeZoneCFrame = CFrame.new(safeZone.Position + Vector3.new(0,5,0))

-- Auto respawn helper (from 4.2.2)
local function setupAutoRespawn(character)
    if not character then return end
    local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid")
    humanoid.Died:Connect(function()
        if States.AutoRespawn.Enabled then
            AddLog("Respawning in "..States.AutoRespawn.Delay.."s")
            task.wait(States.AutoRespawn.Delay)
            local ok, userData = pcall(function()
                return workspace:WaitForChild("UserData"):WaitForChild("User_" .. player.UserId)
            end)
            if ok and userData then
                local spawnNumber = userData:FindFirstChild("Data") and userData.Data:FindFirstChild("SpawnNumber")
                if spawnNumber and spawnRemote then
                    spawnRemote:FireServer(spawnNumber.Value)
                    AddLog("Respawned")
                else
                    AddLog("Respawn failed: spawnNumber not found or spawnRemote missing")
                end
            else
                AddLog("Respawn failed: UserData not found")
            end
        end
    end)
end
player.CharacterAdded:Connect(setupAutoRespawn)
if player.Character then setupAutoRespawn(player.Character) end

-- Global connections (to manage repeated connections)
local flightConnection = nil
local noclipConnection = nil
local autoTPConnection = nil
local autoToSafeZoneConnection = nil
local posLabelRef = nil

-- Mouse for ClickTP
local mouse = player:GetMouse()

-- =====================================================
-- MAIN TAB (FULL)
-- =====================================================
local function LoadMainTab()
    ClearContent()

-----------------------------------------------------------------
-- AUTO CLICK
----------------------------------------------------------------
local autoClickThread = nil

-- ปุ่ม AutoClick
local AutoClickBtn = Instance.new("TextButton", Content)
AutoClickBtn.Size = UDim2.new(1, -20, 0, 30)
AutoClickBtn.BackgroundColor3 = States.AutoClick.Enabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(170,0,0)
AutoClickBtn.Text = "AutoClick: "..(States.AutoClick.Enabled and "ON" or "OFF")
AutoClickBtn.Font = Enum.Font.GothamBold
AutoClickBtn.TextSize = 14
AutoClickBtn.TextColor3 = Color3.fromRGB(255,255,255)
Instance.new("UICorner", AutoClickBtn).CornerRadius = UDim.new(0,6)

AutoClickBtn.MouseButton1Click:Connect(function()
    States.AutoClick.Enabled = not States.AutoClick.Enabled
    AutoClickBtn.BackgroundColor3 = States.AutoClick.Enabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(170,0,0)
    AutoClickBtn.Text = "AutoClick: "..(States.AutoClick.Enabled and "ON" or "OFF")
    AddLog("AutoClick "..(States.AutoClick.Enabled and "ON" or "OFF"))

    if States.AutoClick.Enabled then
        -- ถ้ามี thread เดิมให้หยุดก่อน
        if autoClickThread then
            task.cancel(autoClickThread)
            autoClickThread = nil
        end
        autoClickThread = task.spawn(function()
            while States.AutoClick.Enabled do
                pcall(function()
                    VirtualUser:Button1Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
                    task.wait(0.01)
                    VirtualUser:Button1Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
                end)
                task.wait(States.AutoClick.Delay or 0.1)
            end
        end)
    else
        if autoClickThread then
            task.cancel(autoClickThread)
            autoClickThread = nil
        end
    end
end)

-- ✅ Slider สำหรับ AutoClick Delay
CreateStepSlider(Content, 0, {0.01,0.05,0.1,0.2,0.5}, States.AutoClick.Delay or 0.1, function(v)
    States.AutoClick.Delay = v
    AddLog("AutoClick Delay set to "..tostring(v))
end)

    -----------------------------------------------------------------
    -- AUTO RESPAWN
    -----------------------------------------------------------------
    local function StartAutoRespawn()
        if autoRespawnConn then autoRespawnConn:Disconnect() end

        autoRespawnConn = player.CharacterAdded:Connect(function(char)
            local hum = char:WaitForChild("Humanoid", 5)
            if hum then
                hum.Died:Connect(function()
                    if States.AutoRespawn.Enabled then
                        task.wait(States.AutoRespawn.Delay or 3)
                        pcall(function()
                            local spawnEvent = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("Spawn")
                            if spawnEvent then
                                spawnEvent:FireServer()
                            else
                                player:LoadCharacter()
                            end
                            AddLog("AutoRespawn Triggered")
                        end)
                    end
                end)
            end
        end)
    end

    local RespawnBtn = Instance.new("TextButton", Content)
    RespawnBtn.Size = UDim2.new(1, -20, 0, 30)
    RespawnBtn.BackgroundColor3 = States.AutoRespawn.Enabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(170,0,0)
    RespawnBtn.Text = "AutoRespawn: "..(States.AutoRespawn.Enabled and "ON" or "OFF")
    RespawnBtn.Font = Enum.Font.GothamBold
    RespawnBtn.TextSize = 14
    RespawnBtn.TextColor3 = Color3.fromRGB(255,255,255)
    Instance.new("UICorner", RespawnBtn).CornerRadius = UDim.new(0,6)

    RespawnBtn.MouseButton1Click:Connect(function()
        States.AutoRespawn.Enabled = not States.AutoRespawn.Enabled
        RespawnBtn.BackgroundColor3 = States.AutoRespawn.Enabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(170,0,0)
        RespawnBtn.Text = "AutoRespawn: "..(States.AutoRespawn.Enabled and "ON" or "OFF")
        AddLog("AutoRespawn "..(States.AutoRespawn.Enabled and "ON" or "OFF"))

        if States.AutoRespawn.Enabled then
            StartAutoRespawn()
        end
    end)

    -- ปุ่ม Delay Respawn (วนค่า)
    local respawnDelaySteps = {2,3,4,5}
    local respawnDelayIndex = table.find(respawnDelaySteps, States.AutoRespawn.Delay) or 2
    States.AutoRespawn.Delay = respawnDelaySteps[respawnDelayIndex]

    local RespawnDelayBtn = Instance.new("TextButton", Content)
    RespawnDelayBtn.Size = UDim2.new(1, -20, 0, 30)
    RespawnDelayBtn.Text = "Respawn Delay: "..States.AutoRespawn.Delay.."s"
    RespawnDelayBtn.BackgroundColor3 = Color3.fromRGB(120,120,120)
    RespawnDelayBtn.TextColor3 = Color3.new(1,1,1)
    RespawnDelayBtn.Font = Enum.Font.GothamBold
    RespawnDelayBtn.TextSize = 14
    Instance.new("UICorner", RespawnDelayBtn).CornerRadius = UDim.new(0,6)

    RespawnDelayBtn.MouseButton1Click:Connect(function()
        respawnDelayIndex = respawnDelayIndex % #respawnDelaySteps + 1
        States.AutoRespawn.Delay = respawnDelaySteps[respawnDelayIndex]
        RespawnDelayBtn.Text = "Respawn Delay: "..States.AutoRespawn.Delay.."s"
        AddLog("AutoRespawn Delay set to "..States.AutoRespawn.Delay.."s")
    end)

    if States.AutoRespawn.Enabled then
        StartAutoRespawn()
    end

    -----------------------------------------------------------------
    -- ANTI AFK
    -----------------------------------------------------------------
    local AntiAFKBtn = Instance.new("TextButton", Content)
    AntiAFKBtn.Size = UDim2.new(1, -20, 0, 30)
    AntiAFKBtn.BackgroundColor3 = States.AntiAFK.Enabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(170,0,0)
    AntiAFKBtn.Text = "AntiAFK: "..(States.AntiAFK.Enabled and "ON" or "OFF")
    AntiAFKBtn.Font = Enum.Font.GothamBold
    AntiAFKBtn.TextSize = 14
    AntiAFKBtn.TextColor3 = Color3.fromRGB(255,255,255)
    Instance.new("UICorner", AntiAFKBtn).CornerRadius = UDim.new(0,6)

    AntiAFKBtn.MouseButton1Click:Connect(function()
        States.AntiAFK.Enabled = not States.AntiAFK.Enabled
        AntiAFKBtn.BackgroundColor3 = States.AntiAFK.Enabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(170,0,0)
        AntiAFKBtn.Text = "AntiAFK: "..(States.AntiAFK.Enabled and "ON" or "OFF")
        AddLog("AntiAFK "..(States.AntiAFK.Enabled and "ON" or "OFF"))

        if States.AntiAFK.Enabled then
            task.spawn(function()
                while States.AntiAFK.Enabled do
                    task.wait(600)
                    pcall(function()
                        VirtualUser:CaptureController()
                        VirtualUser:ClickButton2(Vector2.new())
                    end)
                    AddLog("AntiAFK Triggered")
                end
            end)
        end
    end)

    -----------------------------------------------------------------
    -- AUTO TO SAFE ZONE
    -----------------------------------------------------------------
    local AutoSafeBtn = Instance.new("TextButton", Content)
    AutoSafeBtn.Size = UDim2.new(1, -20, 0, 30)
    AutoSafeBtn.BackgroundColor3 = States.AutoTP and Color3.fromRGB(0,170,0) or Color3.fromRGB(170,0,0)
    AutoSafeBtn.Text = "Auto To Safe Zone (Hold): "..(States.AutoTP and "ON" or "OFF")
    AutoSafeBtn.Font = Enum.Font.GothamBold
    AutoSafeBtn.TextSize = 14
    AutoSafeBtn.TextColor3 = Color3.fromRGB(255,255,255)
    Instance.new("UICorner", AutoSafeBtn).CornerRadius = UDim.new(0,6)

    AutoSafeBtn.MouseButton1Click:Connect(function()
        States.AutoTP = not States.AutoTP
        AutoSafeBtn.BackgroundColor3 = States.AutoTP and Color3.fromRGB(0,170,0) or Color3.fromRGB(170,0,0)
        AutoSafeBtn.Text = "Auto To Safe Zone (Hold): "..(States.AutoTP and "ON" or "OFF")
        AddLog("Auto To Safe Zone "..(States.AutoTP and "ON" or "OFF"))

        if States.AutoTP then
            if autoTPConnection then autoTPConnection:Disconnect(); autoTPConnection = nil end
            autoTPConnection = RunService.Heartbeat:Connect(function()
                if not States.AutoTP then
                    if autoTPConnection then autoTPConnection:Disconnect(); autoTPConnection = nil end
                    return
                end
                if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                    pcall(function()
                        player.Character.HumanoidRootPart.CFrame = SafeZoneCFrame
                    end)
                end
            end)
        else
            if autoTPConnection then autoTPConnection:Disconnect(); autoTPConnection = nil end
        end
    end)

    -----------------------------------------------------------------
    -- TP TO SAFE ZONE (ครั้งเดียว)
    -----------------------------------------------------------------
    local Btn = Instance.new("TextButton", Content)
    Btn.Size = UDim2.new(1, -20, 0, 36)
    Btn.BackgroundColor3 = Color3.fromRGB(0,120,255)
    Btn.Text = "TP to Safe Zone"
    Btn.Font = Enum.Font.GothamBold
    Btn.TextSize = 14
    Btn.TextColor3 = Color3.new(1,1,1)
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0,6)
    Btn.MouseButton1Click:Connect(function()
        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            player.Character.HumanoidRootPart.CFrame = SafeZoneCFrame
            AddLog("Teleported to Safe Zone")
        end
    end)

    AddLog("Main Tab Loaded")
end

-- Swords Tab (choose weapon to auto-equip)
local function LoadSwordsTab()
    ClearContent()
-- AutoEquip
    local EquipBtn = Instance.new("TextButton", Content)
    EquipBtn.Size = UDim2.new(1, -20, 0, 30)
    EquipBtn.BackgroundColor3 = States.AutoEquip.Enabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(170,0,0)
    EquipBtn.Text = "AutoEquip Weapon: "..(States.AutoEquip.Enabled and "ON" or "OFF")
    EquipBtn.Font = Enum.Font.GothamBold
    EquipBtn.TextSize = 14
    EquipBtn.TextColor3 = Color3.fromRGB(255,255,255)
    Instance.new("UICorner", EquipBtn).CornerRadius = UDim.new(0,6)

    EquipBtn.MouseButton1Click:Connect(function()
        States.AutoEquip.Enabled = not States.AutoEquip.Enabled
        EquipBtn.BackgroundColor3 = States.AutoEquip.Enabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(170,0,0)
        EquipBtn.Text = "AutoEquip Weapon: "..(States.AutoEquip.Enabled and "ON" or "OFF")
        AddLog("AutoEquip Weapon "..(States.AutoEquip.Enabled and "ON" or "OFF"))
        if States.AutoEquip.Enabled then
            task.spawn(function()
                while States.AutoEquip.Enabled do
                    task.wait(1)
                    if player.Character and player.Character:FindFirstChild("Humanoid") and States.AutoEquip.Weapon then
                        local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
                        local backpack = player:FindFirstChild("Backpack")
                        if backpack and humanoid then
                            local tool = backpack:FindFirstChild(States.AutoEquip.Weapon)
                            if tool and not humanoid:FindFirstChild(States.AutoEquip.Weapon) then
                                humanoid:EquipTool(tool)
                                AddLog("Equipped "..States.AutoEquip.Weapon)
                            end
                        end
                    end
                end
            end)
        end
    end)

    local ListFrame = Instance.new("ScrollingFrame", Content)
    ListFrame.Size = UDim2.new(1, -20, 1, -20)
    ListFrame.Position = UDim2.new(0, 0, 0, 0)
    ListFrame.CanvasSize = UDim2.new(0,0,0,0)
    ListFrame.ScrollBarThickness = 6
    ListFrame.BackgroundTransparency = 1
    local layout = Instance.new("UIListLayout", ListFrame)
    layout.Padding = UDim.new(0,5)

    local function RefreshList()
        for _,v in pairs(ListFrame:GetChildren()) do if v:IsA("TextButton") then v:Destroy() end end
        local backpack = player:FindFirstChild("Backpack")
        if not backpack then return end
        for _,tool in pairs(backpack:GetChildren()) do
            if tool:IsA("Tool") then
                local Btn = Instance.new("TextButton", ListFrame)
                Btn.Size = UDim2.new(1, -10, 0, 30)
                Btn.Text = "Set AutoEquip: "..tool.Name
                Btn.BackgroundColor3 = Color3.fromRGB(50,50,50)
                Btn.TextColor3 = Color3.fromRGB(255,255,255)
                Btn.Font = Enum.Font.GothamBold
                Btn.TextSize = 14
                Instance.new("UICorner", Btn).CornerRadius = UDim.new(0,6)
                Btn.MouseButton1Click:Connect(function()
                    States.AutoEquip.Weapon = tool.Name
                    AddLog("Selected Weapon: "..tool.Name)
                end)
            end
        end
        local count = 0
        for _,v in pairs(ListFrame:GetChildren()) do if v:IsA("TextButton") then count = count + 1 end end
        ListFrame.CanvasSize = UDim2.new(0,0,0, math.max(1, count)*35)
    end

    RefreshList()
    local backpack = player:FindFirstChild("Backpack")
    if backpack then
        backpack.ChildAdded:Connect(RefreshList)
        backpack.ChildRemoved:Connect(RefreshList)
    else
        player.ChildAdded:Connect(function(child)
            if child.Name == "Backpack" then
                child.ChildAdded:Connect(RefreshList)
                child.ChildRemoved:Connect(RefreshList)
                RefreshList()
            end
        end)
    end

    AddLog("Swords Tab Loaded")
end

----------------------------------------------------------------
-- PLAYER TAB (ESP + BOX + PLAYER LIST)
----------------------------------------------------------------
function LoadPlayerTab()
    ClearContent()

    local player = Players.LocalPlayer
    local currentSpectate = nil

    -----------------------------
    -- ESP Config
    -----------------------------
    local espEnabled = false
    local boxEspEnabled = false
    local espSize = 12
    local espConnections = {}

    -- ฟังก์ชันอัปเดตขนาดทั้งหมด
    local function updateAllESP()
        for _, plr in pairs(Players:GetPlayers()) do
            if plr.Character and plr.Character:FindFirstChild("Head") then
                local gui = plr.Character.Head:FindFirstChild("ESP_Name")
                if gui and gui:IsA("BillboardGui") then
                    gui.Size = UDim2.new(0, espSize*10, 0, espSize*4)
                    local label = gui:FindFirstChildOfClass("TextLabel")
                    if label then
                        label.TextSize = espSize
                    end
                end
            end
        end
    end

    -- ฟังก์ชันสร้าง Billboard
    local function createBillboard(plr)
        if not plr.Character then return end
        if plr.Character:FindFirstChild("Head") and not plr.Character.Head:FindFirstChild("ESP_Name") then
            local billboard = Instance.new("BillboardGui")
            billboard.Name = "ESP_Name"
            billboard.Size = UDim2.new(0, espSize*10, 0, espSize*4)
            billboard.AlwaysOnTop = true
            billboard.Adornee = plr.Character.Head
            billboard.Parent = plr.Character.Head
            billboard.StudsOffset = Vector3.new(0, 3, 0)

            local text = Instance.new("TextLabel", billboard)
            text.Size = UDim2.new(1,0,1,0)
            text.BackgroundTransparency = 1
            text.TextColor3 = Color3.new(1,1,1)
            text.TextStrokeTransparency = 0
            text.Font = Enum.Font.GothamBold
            text.TextScaled = false
            text.TextSize = espSize

            task.spawn(function()
                while billboard.Parent and espEnabled do
                    if plr.Character and plr.Character:FindFirstChild("Humanoid") and plr.Character:FindFirstChild("HumanoidRootPart") then
                        local hum = plr.Character:FindFirstChild("Humanoid")
                        local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                        local dist = (hrp.Position - player.Character.HumanoidRootPart.Position).Magnitude

                        local hpPercent = hum.Health / hum.MaxHealth
                        if hpPercent > 0.6 then
                            text.TextColor3 = Color3.fromRGB(0,255,0)
                        elseif hpPercent > 0.3 then
                            text.TextColor3 = Color3.fromRGB(255,255,0)
                        else
                            text.TextColor3 = Color3.fromRGB(255,0,0)
                        end

                        text.Text = string.format("%s | %.0f", plr.Name, dist)
                    end
                    task.wait(0.2)
                end
                if billboard then billboard:Destroy() end
            end)
        end
    end

    local function enableESP()
        espEnabled = true
        for _,plr in pairs(Players:GetPlayers()) do
            if plr ~= player then
                createBillboard(plr)
            end
        end
        espConnections["Added"] = Players.PlayerAdded:Connect(function(plr)
            plr.CharacterAdded:Connect(function()
                task.wait(1)
                createBillboard(plr)
            end)
        end)
    end

    local function disableESP()
        espEnabled = false
        for _,plr in pairs(Players:GetPlayers()) do
            if plr.Character and plr.Character:FindFirstChild("Head") then
                local gui = plr.Character.Head:FindFirstChild("ESP_Name")
                if gui then gui:Destroy() end
            end
        end
        for _,con in pairs(espConnections) do
            if con then con:Disconnect() end
        end
        espConnections = {}
    end

    local function enableBoxESP()
        boxEspEnabled = true
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= player and plr.Character then
                if not plr.Character:FindFirstChild("BoxESP") then
                    local highlight = Instance.new("Highlight")
                    highlight.Name = "BoxESP"
                    highlight.Adornee = plr.Character
                    highlight.FillTransparency = 1
                    highlight.OutlineColor = Color3.fromRGB(0,255,0)
                    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    highlight.Parent = plr.Character
                end
            end
            plr.CharacterAdded:Connect(function(char)
                task.wait(1)
                if not char:FindFirstChild("BoxESP") then
                    local highlight = Instance.new("Highlight")
                    highlight.Name = "BoxESP"
                    highlight.Adornee = char
                    highlight.FillTransparency = 1
                    highlight.OutlineColor = Color3.fromRGB(0,255,0)
                    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    highlight.Parent = char
                end
            end)
        end
    end

    local function disableBoxESP()
        boxEspEnabled = false
        for _, plr in pairs(Players:GetPlayers()) do
            if plr.Character and plr.Character:FindFirstChild("BoxESP") then
                plr.Character.BoxESP:Destroy()
            end
        end
    end

    -----------------------------
    -- ปุ่ม UI ESP
    -----------------------------
    local espBtn = Instance.new("TextButton", Content)
    espBtn.Size = UDim2.new(1, -20, 0, 30)
    espBtn.Text = "ESP Players: OFF"
    espBtn.BackgroundColor3 = Color3.fromRGB(170,0,0)
    espBtn.TextColor3 = Color3.new(1,1,1)
    espBtn.Font = Enum.Font.GothamBold
    espBtn.TextSize = 14
    Instance.new("UICorner", espBtn).CornerRadius = UDim.new(0,6)

    espBtn.MouseButton1Click:Connect(function()
        espEnabled = not espEnabled
        espBtn.Text = "ESP Players: " .. (espEnabled and "ON" or "OFF")
        espBtn.BackgroundColor3 = espEnabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(170,0,0)
        if espEnabled then enableESP() else disableESP() end
    end)

    local minusBtn = Instance.new("TextButton", Content)
    minusBtn.Size = UDim2.new(1, -20, 0, 30)
    minusBtn.Text = "- ESP Size"
    minusBtn.BackgroundColor3 = Color3.fromRGB(100,100,100)
    minusBtn.TextColor3 = Color3.new(1,1,1)
    minusBtn.Font = Enum.Font.GothamBold
    minusBtn.TextSize = 14
    Instance.new("UICorner", minusBtn).CornerRadius = UDim.new(0,6)

    minusBtn.MouseButton1Click:Connect(function()
        espSize = math.max(8, espSize - 2)
        updateAllESP()
    end)

    local plusBtn = Instance.new("TextButton", Content)
    plusBtn.Size = UDim2.new(1, -20, 0, 30)
    plusBtn.Text = "+ ESP Size"
    plusBtn.BackgroundColor3 = Color3.fromRGB(100,100,100)
    plusBtn.TextColor3 = Color3.new(1,1,1)
    plusBtn.Font = Enum.Font.GothamBold
    plusBtn.TextSize = 14
    Instance.new("UICorner", plusBtn).CornerRadius = UDim.new(0,6)

    plusBtn.MouseButton1Click:Connect(function()
        espSize = math.min(30, espSize + 2)
        updateAllESP()
    end)

    local boxEspBtn = Instance.new("TextButton", Content)
    boxEspBtn.Size = UDim2.new(1, -20, 0, 30)
    boxEspBtn.Text = "Box ESP: OFF"
    boxEspBtn.BackgroundColor3 = Color3.fromRGB(170,0,0)
    boxEspBtn.TextColor3 = Color3.new(1,1,1)
    boxEspBtn.Font = Enum.Font.GothamBold
    boxEspBtn.TextSize = 14
    Instance.new("UICorner", boxEspBtn).CornerRadius = UDim.new(0,6)

    boxEspBtn.MouseButton1Click:Connect(function()
        boxEspEnabled = not boxEspEnabled
        boxEspBtn.Text = "Box ESP: " .. (boxEspEnabled and "ON" or "OFF")
        boxEspBtn.BackgroundColor3 = boxEspEnabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(170,0,0)
        if boxEspEnabled then enableBoxESP() else disableBoxESP() end
    end)

    -----------------------------
    -- รายชื่อผู้เล่น + ปุ่ม Spectate / Teleport
    -----------------------------
    local playerList = Instance.new("ScrollingFrame", Content)
    playerList.Size = UDim2.new(1, -10, 1, -200)
    playerList.Position = UDim2.new(0,5,0,190)
    playerList.CanvasSize = UDim2.new(0,0,0,0)
    playerList.ScrollBarThickness = 6
    playerList.BackgroundTransparency = 1
    playerList.AutomaticCanvasSize = Enum.AutomaticSize.Y

    local layout = Instance.new("UIListLayout", playerList)
    layout.Padding = UDim.new(0,5)
    layout.SortOrder = Enum.SortOrder.LayoutOrder

    local function createPlayerButton(plr)
        local frame = Instance.new("Frame", playerList)
        frame.Size = UDim2.new(1, -10, 0, 40)
        frame.BackgroundColor3 = Color3.fromRGB(40,40,40)
        frame.BorderSizePixel = 0
        frame.Name = plr.Name
        Instance.new("UICorner", frame).CornerRadius = UDim.new(0,6)

        local nameLabel = Instance.new("TextLabel", frame)
        nameLabel.Size = UDim2.new(0.5,0,1,0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = plr.Name
        nameLabel.TextColor3 = Color3.new(1,1,1)
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextScaled = false   -- ปิด auto scale
        nameLabel.TextSize = 18        -- ✅ กำหนดขนาดฟอนต์

        -- ปุ่ม Spectate
        local spectateBtn = Instance.new("TextButton", frame)
        spectateBtn.Size = UDim2.new(0.22,0,1,0)
        spectateBtn.Position = UDim2.new(0.55,0,0,0)
        spectateBtn.Text = "Spectate"
        spectateBtn.BackgroundColor3 = Color3.fromRGB(0,120,255)
        spectateBtn.TextColor3 = Color3.new(1,1,1)
        spectateBtn.Font = Enum.Font.GothamBold
        spectateBtn.TextScaled = true
        Instance.new("UICorner", spectateBtn).CornerRadius = UDim.new(0,6)

        -- ปุ่ม Teleport
        local tpBtn = Instance.new("TextButton", frame)
        tpBtn.Size = UDim2.new(0.22,0,1,0)
        tpBtn.Position = UDim2.new(0.78,0,0,0)
        tpBtn.Text = "Teleport"
        tpBtn.BackgroundColor3 = Color3.fromRGB(0,200,0)
        tpBtn.TextColor3 = Color3.new(1,1,1)
        tpBtn.Font = Enum.Font.GothamBold
        tpBtn.TextScaled = true
        Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0,6)

        spectateBtn.MouseButton1Click:Connect(function()
            if currentSpectate == plr then
                currentSpectate = nil
                if player.Character and player.Character:FindFirstChild("Humanoid") then
                    workspace.CurrentCamera.CameraSubject = player.Character.Humanoid
                end
                spectateBtn.Text = "Spectate"
                spectateBtn.BackgroundColor3 = Color3.fromRGB(0,120,255)
            else
                currentSpectate = plr
                if plr.Character and plr.Character:FindFirstChild("Humanoid") then
                    workspace.CurrentCamera.CameraSubject = plr.Character.Humanoid
                end
                spectateBtn.Text = "Unspectate"
                spectateBtn.BackgroundColor3 = Color3.fromRGB(255,0,0)
            end
        end)

        tpBtn.MouseButton1Click:Connect(function()
            if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                    player.Character.HumanoidRootPart.CFrame = plr.Character.HumanoidRootPart.CFrame + Vector3.new(0,3,0)
                    AddLog("Teleported to "..plr.Name)
                end
            end
        end)
    end

    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= player then
            createPlayerButton(plr)
        end
    end
    Players.PlayerAdded:Connect(function(plr)
        if plr ~= player then
            createPlayerButton(plr)
        end
    end)
    Players.PlayerRemoving:Connect(function(plr)
        local btn = playerList:FindFirstChild(plr.Name)
        if btn then btn:Destroy() end
    end)

    AddLog("Player Tab Loaded")
end



----------------------------------------------------------------
-- DEVIL FRUIT TAB (Spectate + Teleport + ESP + Sorted A-Z)
----------------------------------------------------------------
function LoadDevilFruitTab()
    ClearContent()
    local fruitEspEnabled = false
    local fruitEspConnections = {}
    local currentSpectate = nil

    -----------------------------------------------------
    -- ฟังก์ชันสร้าง Billboard สำหรับผล
    -----------------------------------------------------
    local function createFruitESP(fruit)
        if not fruit:IsDescendantOf(workspace) then return end
        if fruit:FindFirstChild("FruitESP") then return end

        local target = fruit:FindFirstChild("Handle") or fruit.PrimaryPart or (fruit:IsA("BasePart") and fruit)
        if not target then return end

        local billboard = Instance.new("BillboardGui")
        billboard.Name = "FruitESP"
        billboard.Size = UDim2.new(0,200,0,50)
        billboard.AlwaysOnTop = true
        billboard.Adornee = target
        billboard.StudsOffset = Vector3.new(0, 3, 0)
        billboard.Parent = fruit

        local label = Instance.new("TextLabel", billboard)
        label.Size = UDim2.new(1,0,1,0)
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.fromRGB(255,255,0)
        label.TextStrokeTransparency = 0
        label.Font = Enum.Font.GothamBold
        label.TextScaled = false
        label.TextSize = 14

        task.spawn(function()
            while billboard.Parent and fruitEspEnabled do
                if player.Character and player.Character:FindFirstChild("HumanoidRootPart") and target then
                    local dist = (target.Position - player.Character.HumanoidRootPart.Position).Magnitude
                    label.Text = string.format("%s | %.0f", fruit.Name, dist)
                end
                task.wait(0.3)
            end
            if billboard then billboard:Destroy() end
        end)
    end

    -----------------------------------------------------
    -- เปิด/ปิด ESP
    -----------------------------------------------------
    local function enableFruitESP()
        fruitEspEnabled = true
        for _, obj in pairs(workspace:GetChildren()) do
            if string.find(obj.Name, "Fruit") then
                createFruitESP(obj)
            end
        end
        fruitEspConnections["Added"] = workspace.ChildAdded:Connect(function(obj)
            if fruitEspEnabled and string.find(obj.Name, "Fruit") then
                task.wait(0.5)
                createFruitESP(obj)
            end
        end)
    end

    local function disableFruitESP()
        fruitEspEnabled = false
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:FindFirstChild("FruitESP") then
                obj.FruitESP:Destroy()
            end
        end
        for _,con in pairs(fruitEspConnections) do
            if con then con:Disconnect() end
        end
        fruitEspConnections = {}
    end

    -----------------------------------------------------
    -- ปุ่ม ESP Fruits (บนสุด)
    -----------------------------------------------------
    local fruitEspBtn = Instance.new("TextButton", Content)
    fruitEspBtn.Size = UDim2.new(1, -20, 0, 30)
    fruitEspBtn.Text = "ESP Fruits: OFF"
    fruitEspBtn.BackgroundColor3 = Color3.fromRGB(170,0,0)
    fruitEspBtn.TextColor3 = Color3.new(1,1,1)
    fruitEspBtn.Font = Enum.Font.GothamBold
    fruitEspBtn.TextSize = 14
    Instance.new("UICorner", fruitEspBtn).CornerRadius = UDim.new(0,6)

    fruitEspBtn.MouseButton1Click:Connect(function()
        fruitEspEnabled = not fruitEspEnabled
        fruitEspBtn.Text = "ESP Fruits: " .. (fruitEspEnabled and "ON" or "OFF")
        fruitEspBtn.BackgroundColor3 = fruitEspEnabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(170,0,0)
        if fruitEspEnabled then enableFruitESP() else disableFruitESP() end
    end)

    -----------------------------------------------------
    -- รายชื่อผล + ปุ่ม Spectate / Teleport
    -----------------------------------------------------
    local fruitList = Instance.new("ScrollingFrame", Content)
    fruitList.Size = UDim2.new(1, -10, 1, -50)
    fruitList.Position = UDim2.new(0,5,0,40)
    fruitList.CanvasSize = UDim2.new(0,0,0,0)
    fruitList.ScrollBarThickness = 6
    fruitList.BackgroundTransparency = 1
    fruitList.AutomaticCanvasSize = Enum.AutomaticSize.Y

    local layout = Instance.new("UIListLayout", fruitList)
    layout.Padding = UDim.new(0,5)
    layout.SortOrder = Enum.SortOrder.LayoutOrder

    local function getFruitCFrame(fruit)
        if fruit:IsA("BasePart") then
            return fruit.CFrame
        elseif fruit:FindFirstChild("Handle") then
            return fruit.Handle.CFrame
        elseif fruit.PrimaryPart then
            return fruit.PrimaryPart.CFrame
        end
        return nil
    end

    local function stopSpectate()
        currentSpectate = nil
        if player.Character and player.Character:FindFirstChild("Humanoid") then
            workspace.CurrentCamera.CameraSubject = player.Character.Humanoid
        end
    end

    local function startSpectate(fruit)
        currentSpectate = fruit
        local target = fruit:FindFirstChild("Handle") or fruit.PrimaryPart or (fruit:IsA("BasePart") and fruit)
        if target then
            workspace.CurrentCamera.CameraSubject = target
        end
    end

    local function createFruitButton(fruit)
        local frame = Instance.new("Frame", fruitList)
        frame.Size = UDim2.new(1, -10, 0, 30)
        frame.BackgroundColor3 = Color3.fromRGB(40,40,40)
        frame.BorderSizePixel = 0
        frame.Name = fruit.Name
        Instance.new("UICorner", frame).CornerRadius = UDim.new(0,6)

        local nameLabel = Instance.new("TextLabel", frame)
        nameLabel.Size = UDim2.new(0.5,0,1,0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = fruit.Name
        nameLabel.TextColor3 = Color3.new(1,1,1)
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextScaled = false
        nameLabel.TextSize = 18

        local spectateBtn = Instance.new("TextButton", frame)
        spectateBtn.Size = UDim2.new(0.22,0,1,0)
        spectateBtn.Position = UDim2.new(0.55,0,0,0)
        spectateBtn.Text = "Spectate"
        spectateBtn.BackgroundColor3 = Color3.fromRGB(0,120,255)
        spectateBtn.TextColor3 = Color3.new(1,1,1)
        spectateBtn.Font = Enum.Font.GothamBold
        spectateBtn.TextScaled = true
        Instance.new("UICorner", spectateBtn).CornerRadius = UDim.new(0,6)

        spectateBtn.MouseButton1Click:Connect(function()
            if currentSpectate == fruit then
                stopSpectate()
                spectateBtn.Text = "Spectate"
                spectateBtn.BackgroundColor3 = Color3.fromRGB(0,120,255)
            else
                startSpectate(fruit)
                spectateBtn.Text = "Unspectate"
                spectateBtn.BackgroundColor3 = Color3.fromRGB(255,0,0)
            end
        end)

        local tpBtn = Instance.new("TextButton", frame)
        tpBtn.Size = UDim2.new(0.22,0,1,0)
        tpBtn.Position = UDim2.new(0.78,0,0,0)
        tpBtn.Text = "Teleport"
        tpBtn.BackgroundColor3 = Color3.fromRGB(0,200,0)
        tpBtn.TextColor3 = Color3.new(1,1,1)
        tpBtn.Font = Enum.Font.GothamBold
        tpBtn.TextScaled = true
        Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0,6)

        tpBtn.MouseButton1Click:Connect(function()
            local cf = getFruitCFrame(fruit)
            if cf and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                player.Character.HumanoidRootPart.CFrame = cf + Vector3.new(0,5,0)
                AddLog("Teleported to "..fruit.Name)
            end
        end)
    end

    -----------------------------------------------------
    -- ฟังก์ชัน Refresh เรียงผล A-Z
    -----------------------------------------------------
    local function RefreshFruitList()
        for _, child in ipairs(fruitList:GetChildren()) do
            if child:IsA("Frame") then child:Destroy() end
        end

        local fruits = {}
        for _, obj in pairs(workspace:GetChildren()) do
            if string.find(obj.Name, "Fruit") then
                table.insert(fruits, obj)
            end
        end

        table.sort(fruits, function(a,b) return a.Name:lower() < b.Name:lower() end)

        for _, fruit in ipairs(fruits) do
            createFruitButton(fruit)
        end
    end

    RefreshFruitList()

    workspace.ChildAdded:Connect(function(obj)
        if string.find(obj.Name, "Fruit") then
            task.wait(0.2)
            RefreshFruitList()
        end
    end)
    workspace.ChildRemoved:Connect(function(obj)
        if string.find(obj.Name, "Fruit") then
            task.wait(0.1)
            RefreshFruitList()
        end
    end)

    AddLog("Devil Fruit Tab Loaded")
end



    ----------------------------------------------------------------
    -- LOG TAB
    ----------------------------------------------------------------
local function LoadLogTab()
    ClearContent()
    local ListFrame = Instance.new("ScrollingFrame", Content)
    ListFrame.Size = UDim2.new(1, -20, 1, -20)
    ListFrame.Position = UDim2.new(0, 0, 0, 0)
    ListFrame.CanvasSize = UDim2.new(0,0,0,0)
    ListFrame.ScrollBarThickness = 6
    ListFrame.BackgroundTransparency = 1
    local layout = Instance.new("UIListLayout", ListFrame)
    layout.Padding = UDim.new(0,2)

    local function RefreshLogs()
        for _,v in pairs(ListFrame:GetChildren()) do if v:IsA("TextLabel") then v:Destroy() end end
        for i,msg in ipairs(Logs) do
            local Label = Instance.new("TextLabel", ListFrame)
            Label.Size = UDim2.new(1, -10, 0, 20)
            Label.Text = msg
            Label.TextXAlignment = Enum.TextXAlignment.Left
            Label.BackgroundTransparency = 1
            Label.Font = Enum.Font.Code
            Label.TextSize = 12
            Label.TextColor3 = Color3.fromRGB(200,200,200)
        end
        ListFrame.CanvasSize = UDim2.new(0,0,0,#Logs*22)
    end

    LogChanged.Event:Connect(RefreshLogs)
    RefreshLogs()
    AddLog("Log Tab Loaded")
end

----------------------------------------------------------------
-- SERVER TAB (FULL FIXED with Save Settings + Hide UI)
----------------------------------------------------------------

-- ✅ Global UI Toggle Key (RightAlt by default)
if not getgenv().UIKey then
    getgenv().UIKey = Enum.KeyCode.RightAlt
end

-- ✅ Bind toggle UI (ป้องกันซ้ำ)
if not getgenv().UIBinded then
    getgenv().UIBinded = true
    game:GetService("UserInputService").InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.KeyCode == getgenv().UIKey then
            if MainFrame then
                MainFrame.Visible = not MainFrame.Visible
            end
        end
    end)
end

-- ✅ เก็บเวลาเข้าเซิร์ฟครั้งแรก
if not getgenv().ServerJoinTime then
    getgenv().ServerJoinTime = os.time()
end

-- ✅ ถ้ามี SavedStates (ตอน Rejoin/Hop) โหลดกลับมา
if getgenv().SavedStates then
    States = getgenv().SavedStates
end

local function LoadServerTab()
    ClearContent()

    ----------------------------------------------------------------
    -- Label แสดงข้อมูล
    ----------------------------------------------------------------
    local infoLabel = Instance.new("TextLabel", Content)
    infoLabel.Size = UDim2.new(1, -20, 0, 40)
    infoLabel.BackgroundTransparency = 1
    infoLabel.TextColor3 = Color3.new(1,1,1)
    infoLabel.Font = Enum.Font.GothamBold
    infoLabel.TextSize = 14
    infoLabel.Text = "Loading..."
    infoLabel.TextYAlignment = Enum.TextYAlignment.Top

    task.spawn(function()
        while task.wait(1) do
            infoLabel.Text =
                "Rejoin Count: "..tostring(getgenv().RejoinCount or 0)..
                "\nHop Count: "..tostring(getgenv().HopCount or 0)
        end
    end)

    ----------------------------------------------------------------
    -- ฟังก์ชันช่วยบันทึกค่าและเตรียม queue_on_teleport
    ----------------------------------------------------------------
    local function teleportWithSave(callback)
        if getgenv().SaveSettings then
            local HttpService = game:GetService("HttpService")
            getgenv().SavedStates = States
            getgenv().SavedStatesJSON = HttpService:JSONEncode(States)
        else
            getgenv().SavedStates = nil
            getgenv().SavedStatesJSON = nil
        end

        local savedStr = getgenv().SavedStatesJSON and
            (string.format("game:GetService('HttpService'):JSONDecode([[%s]])", getgenv().SavedStatesJSON))
            or "nil"

        queue_on_teleport([[
            getgenv().RejoinCount = ]]..(getgenv().RejoinCount or 0)..[[;
            getgenv().HopCount = ]]..(getgenv().HopCount or 0)..[[;
            getgenv().UIKey = Enum.KeyCode.]]..getgenv().UIKey.Name..[[;
            getgenv().ServerJoinTime = os.time();
            getgenv().SavedStates = ]]..savedStr..[[

            loadstring(game:HttpGet("https://raw.githubusercontent.com/Mashirino/GPTHUB-V1.1/refs/heads/main/GPT%20HUB%20V.1.1.lua"))()

            if getgenv().SavedStates then
                States = getgenv().SavedStates
            end
            MainFrame.Visible = true
        ]])

        callback()
    end

    ----------------------------------------------------------------
    -- REJOIN BUTTON
    ----------------------------------------------------------------
    local rejoinBtn = Instance.new("TextButton", Content)
    rejoinBtn.Size = UDim2.new(1, -20, 0, 30)
    rejoinBtn.Position = UDim2.new(0,0,0,50)
    rejoinBtn.Text = "Rejoin Server"
    rejoinBtn.BackgroundColor3 = Color3.fromRGB(50,50,50)
    rejoinBtn.TextColor3 = Color3.fromRGB(255,255,255)
    rejoinBtn.Font = Enum.Font.GothamBold
    rejoinBtn.TextSize = 14
    Instance.new("UICorner", rejoinBtn).CornerRadius = UDim.new(0,6)

    rejoinBtn.MouseButton1Click:Connect(function()
        getgenv().RejoinCount = (getgenv().RejoinCount or 0) + 1
        teleportWithSave(function()
            game:GetService("TeleportService"):TeleportToPlaceInstance(
                game.PlaceId, game.JobId, game.Players.LocalPlayer
            )
        end)
    end)

    ----------------------------------------------------------------
    -- SERVER HOP BUTTON
    ----------------------------------------------------------------
    local hopBtn = rejoinBtn:Clone()
    hopBtn.Parent = Content
    hopBtn.Position = UDim2.new(0,0,0,90)
    hopBtn.Text = "Server Hop"

    hopBtn.MouseButton1Click:Connect(function()
        getgenv().HopCount = (getgenv().HopCount or 0) + 1
        teleportWithSave(function()
            local HttpService = game:GetService("HttpService")
            local servers = HttpService:JSONDecode(game:HttpGet(
                "https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&limit=100"
            ))

            for _,srv in ipairs(servers.data) do
                if srv.id ~= game.JobId and srv.playing < srv.maxPlayers then
                    game:GetService("TeleportService"):TeleportToPlaceInstance(
                        game.PlaceId, srv.id, game.Players.LocalPlayer
                    )
                    break
                end
            end
        end)
    end)

    ----------------------------------------------------------------
    -- HIDE UI TOGGLE KEY BUTTON
    ----------------------------------------------------------------
    local hideKeyBtn = rejoinBtn:Clone()
    hideKeyBtn.Parent = Content
    hideKeyBtn.Position = UDim2.new(0,0,0,130)
    hideKeyBtn.Text = "Hide UI Key (Now: "..(getgenv().UIKey and getgenv().UIKey.Name or "RightAlt")..")"

    hideKeyBtn.MouseButton1Click:Connect(function()
        hideKeyBtn.Text = "Press a key..."
        local conn; conn = game:GetService("UserInputService").InputBegan:Connect(function(input,gp)
            if gp then return end
            if input.UserInputType == Enum.UserInputType.Keyboard then
                getgenv().UIKey = input.KeyCode
                hideKeyBtn.Text = "Hide UI Key (Now: "..getgenv().UIKey.Name..")"
                conn:Disconnect()
                AddLog("Hide UI Key changed to "..getgenv().UIKey.Name)
            end
        end)
    end)

    ----------------------------------------------------------------
    -- SAVE SETTINGS BUTTON
    ----------------------------------------------------------------
    local saveBtn = rejoinBtn:Clone()
    saveBtn.Parent = Content
    saveBtn.Position = UDim2.new(0,0,0,170)
    saveBtn.Text = "Save Settings: " .. (getgenv().SaveSettings and "ON" or "OFF")

    saveBtn.MouseButton1Click:Connect(function()
        getgenv().SaveSettings = not getgenv().SaveSettings
        saveBtn.Text = "Save Settings: " .. (getgenv().SaveSettings and "ON" or "OFF")
        AddLog("Save Settings "..(getgenv().SaveSettings and "ON" or "OFF"))
    end)

    -- ✅ Label อธิบายใต้ปุ่ม Save Settings (2 บรรทัด)
    local saveInfo1 = Instance.new("TextLabel", Content)
    saveInfo1.Size = UDim2.new(1, -20, 0, 20)
    saveInfo1.Position = UDim2.new(0,0,0,210)
    saveInfo1.BackgroundTransparency = 1
    saveInfo1.TextColor3 = Color3.fromRGB(200,200,200)
    saveInfo1.Font = Enum.Font.Gotham
    saveInfo1.TextSize = 12
    saveInfo1.TextWrapped = true
    saveInfo1.Text = "(Enable to auto-save all UI settings when activated)"

    local saveInfo2 = Instance.new("TextLabel", Content)
    saveInfo2.Size = UDim2.new(1, -20, 0, 20)
    saveInfo2.Position = UDim2.new(0,0,0,230)
    saveInfo2.BackgroundTransparency = 1
    saveInfo2.TextColor3 = Color3.fromRGB(200,200,200)
    saveInfo2.Font = Enum.Font.Gotham
    saveInfo2.TextSize = 12
    saveInfo2.TextWrapped = true
    saveInfo2.Text = "(Takes effect when you Rejoin/Hop server)"

    AddLog("Server Tab Loaded")
end

-- ===================== MISC TAB (FULL) ======================
local function LoadMiscTab()
    ClearContent()

    ----------------------------------------------------------------
    -- AUTO CHEST (FAST MODE)
    ----------------------------------------------------------------
    local chestThread = nil
    local function StartChestThread()
        if chestThread then task.cancel(chestThread) end
        chestThread = task.spawn(function()
            while States.Misc.AutoChest do
                local chests = workspace:FindFirstChild("Chests")
                if chests and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                    for _, chest in ipairs(chests:GetChildren()) do
                        if not States.Misc.AutoChest then break end
                        if chest:IsA("Model") and chest.PrimaryPart then
                            player.Character.HumanoidRootPart.CFrame = chest.PrimaryPart.CFrame + Vector3.new(0,3,0)
                            AddLog("TP chest "..tostring(chest.PrimaryPart.Position))
                            task.wait(0.1)
                        end
                    end
                end
                task.wait(0.2)
            end
        end)
    end

    local chestBtn = Instance.new("TextButton", Content)
    chestBtn.Size = UDim2.new(1, -20, 0, 30)
    chestBtn.Text = "Auto Chest: " .. (States.Misc.AutoChest and "ON" or "OFF")
    chestBtn.BackgroundColor3 = States.Misc.AutoChest and Color3.fromRGB(0,170,0) or Color3.fromRGB(170,0,0)
    chestBtn.TextColor3 = Color3.fromRGB(255,255,255)
    chestBtn.Font = Enum.Font.GothamBold
    chestBtn.TextSize = 14
    Instance.new("UICorner", chestBtn).CornerRadius = UDim.new(0,6)

    chestBtn.MouseButton1Click:Connect(function()
        States.Misc.AutoChest = not States.Misc.AutoChest
        chestBtn.Text = "Auto Chest: "..(States.Misc.AutoChest and "ON" or "OFF")
        chestBtn.BackgroundColor3 = States.Misc.AutoChest and Color3.fromRGB(0,170,0) or Color3.fromRGB(170,0,0)
        if States.Misc.AutoChest then StartChestThread()
        else if chestThread then task.cancel(chestThread) chestThread = nil end end
    end)

    ----------------------------------------------------------------
    -- NOCLIP
    ----------------------------------------------------------------
    local noclipBtn = Instance.new("TextButton", Content)
    noclipBtn.Size = UDim2.new(1, -20, 0, 30)
    noclipBtn.BackgroundColor3 = States.Misc.Noclip and Color3.fromRGB(0,170,0) or Color3.fromRGB(170,0,0)
    noclipBtn.Text = "Noclip: "..(States.Misc.Noclip and "ON" or "OFF")
    noclipBtn.Font = Enum.Font.GothamBold
    noclipBtn.TextSize = 14
    noclipBtn.TextColor3 = Color3.fromRGB(255,255,255)
    Instance.new("UICorner", noclipBtn).CornerRadius = UDim.new(0,6)

    noclipBtn.MouseButton1Click:Connect(function()
        States.Misc.Noclip = not States.Misc.Noclip
        noclipBtn.BackgroundColor3 = States.Misc.Noclip and Color3.fromRGB(0,170,0) or Color3.fromRGB(170,0,0)
        noclipBtn.Text = "Noclip: "..(States.Misc.Noclip and "ON" or "OFF")
        AddLog("Noclip "..(States.Misc.Noclip and "ON" or "OFF"))
    end)

    ----------------------------------------------------------------
    -- CLICK TP
    ----------------------------------------------------------------
    local ctpBtn = Instance.new("TextButton", Content)
    ctpBtn.Size = UDim2.new(1, -20, 0, 30)
    ctpBtn.BackgroundColor3 = States.Misc.ClickTP and Color3.fromRGB(0,170,0) or Color3.fromRGB(170,0,0)
    ctpBtn.Text = "ClickTP: "..(States.Misc.ClickTP and "ON" or "OFF")
    ctpBtn.Font = Enum.Font.GothamBold
    ctpBtn.TextSize = 14
    ctpBtn.TextColor3 = Color3.fromRGB(255,255,255)
    Instance.new("UICorner", ctpBtn).CornerRadius = UDim.new(0,6)

    ctpBtn.MouseButton1Click:Connect(function()
        States.Misc.ClickTP = not States.Misc.ClickTP
        ctpBtn.BackgroundColor3 = States.Misc.ClickTP and Color3.fromRGB(0,170,0) or Color3.fromRGB(170,0,0)
        ctpBtn.Text = "ClickTP: "..(States.Misc.ClickTP and "ON" or "OFF")
        AddLog("ClickTP "..(States.Misc.ClickTP and "ON" or "OFF"))
    end)

----------------------------------------------------------------
-- CLICK TP KEYBIND TOGGLE
----------------------------------------------------------------
-- ค่า Default = RightControl
States.Misc.ClickTPKey = States.Misc.ClickTPKey or Enum.KeyCode.RightControl
local listeningForToggleKey = false

local toggleKeyBtn = Instance.new("TextButton", Content)
toggleKeyBtn.Size = UDim2.new(1, -20, 0, 30)
toggleKeyBtn.BackgroundColor3 = Color3.fromRGB(120,120,120)
toggleKeyBtn.Text = "Set Toggle Key (Now: "..States.Misc.ClickTPKey.Name..")"
toggleKeyBtn.Font = Enum.Font.GothamBold
toggleKeyBtn.TextSize = 14
toggleKeyBtn.TextColor3 = Color3.fromRGB(255,255,255)
Instance.new("UICorner", toggleKeyBtn).CornerRadius = UDim.new(0,6)

-- เวลาเปลี่ยนปุ่ม
toggleKeyBtn.MouseButton1Click:Connect(function()
    if listeningForToggleKey then return end
    listeningForToggleKey = true
    toggleKeyBtn.Text = "Press any key..."
    toggleKeyBtn.BackgroundColor3 = Color3.fromRGB(200,170,0)

    local conn
    conn = UserInputService.InputBegan:Connect(function(input,gp)
        if gp then return end
        if input.UserInputType == Enum.UserInputType.Keyboard then
            States.Misc.ClickTPKey = input.KeyCode
            toggleKeyBtn.Text = "Set Toggle Key (Now: "..States.Misc.ClickTPKey.Name..")"
            toggleKeyBtn.BackgroundColor3 = Color3.fromRGB(120,120,120)
            listeningForToggleKey = false
            conn:Disconnect()
            AddLog("ClickTP Toggle Key changed to "..States.Misc.ClickTPKey.Name)
        end
    end)
end)

-- ฟัง Key ที่เซ็ตไว้ -> Toggle ClickTP
UserInputService.InputBegan:Connect(function(input,gp)
    if gp then return end
    if input.KeyCode == States.Misc.ClickTPKey then
        States.Misc.ClickTP = not States.Misc.ClickTP
        AddLog("ClickTP "..(States.Misc.ClickTP and "ON" or "OFF"))

        -- หา Button ของ ClickTP แล้วอัปเดตสี+ข้อความ
        for _,btn in ipairs(Content:GetChildren()) do
            if btn:IsA("TextButton") and string.find(btn.Text, "ClickTP") then
                btn.Text = "ClickTP: "..(States.Misc.ClickTP and "ON" or "OFF")
                btn.BackgroundColor3 = States.Misc.ClickTP and Color3.fromRGB(0,170,0) or Color3.fromRGB(170,0,0)
            end
        end
    end
end)

----------------------------------------------------------------
-- HIP HEIGHT
----------------------------------------------------------------
local defaultHipHeight = 0 -- ✅ Roblox default

local hipBtn = Instance.new("TextButton", Content)
hipBtn.Size = UDim2.new(1, -20, 0, 30)
hipBtn.BackgroundColor3 = States.Misc.HipHeightEnabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(170,0,0)
hipBtn.Text = "HipHeight: "..(States.Misc.HipHeightEnabled and "ON" or "OFF")
hipBtn.Font = Enum.Font.GothamBold
hipBtn.TextSize = 14
hipBtn.TextColor3 = Color3.fromRGB(255,255,255)
Instance.new("UICorner", hipBtn).CornerRadius = UDim.new(0,6)

hipBtn.MouseButton1Click:Connect(function()
    States.Misc.HipHeightEnabled = not States.Misc.HipHeightEnabled
    hipBtn.BackgroundColor3 = States.Misc.HipHeightEnabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(170,0,0)
    hipBtn.Text = "HipHeight: "..(States.Misc.HipHeightEnabled and "ON" or "OFF")

    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        if States.Misc.HipHeightEnabled then
            hum.HipHeight = States.Misc.HipHeight or defaultHipHeight
        else
            hum.HipHeight = defaultHipHeight
        end
    end
end)

CreateStepSlider(Content, 0, {0,2,4,6,8,10,20,30,40,50}, defaultHipHeight, function(v)
    States.Misc.HipHeight = v
    if States.Misc.HipHeightEnabled then
        local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.HipHeight = v end
    end
end)

    ----------------------------------------------------------------
    -- WALK SPEED
    ----------------------------------------------------------------
    local wsBtn = Instance.new("TextButton", Content)
    wsBtn.Size = UDim2.new(1, -20, 0, 30)
    wsBtn.BackgroundColor3 = States.Misc.WalkSpeedEnabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(170,0,0)
    wsB

-- 🔁 Auto Collect Rare/Ultra Rare Fruits + Compasses with ESP and Teleport
task.spawn(function()
    while task.wait(2) do
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("Tool") and obj:FindFirstChild("Handle") then
                local nameLower = obj.Name:lower()
                local rarityAttr = obj:FindFirstChild("Rarity")
                local color = obj.Handle.Color

                local isFruit = nameLower:find("fruit")
                local isCompass = nameLower:find("compass")
                local isRareByRarity = rarityAttr and (rarityAttr.Value:lower():find("rare") or rarityAttr.Value:lower():find("ultra"))
                local isRareByColor = color == Color3.fromRGB(255, 215, 0)

                if isCompass or (isFruit and (isRareByRarity or isRareByColor)) then
                    local hrp = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        if not obj:FindFirstChild("Highlight") then
                            local highlight = Instance.new("Highlight", obj)
                            highlight.FillColor = Color3.fromRGB(255, 215, 0)
                            highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                            highlight.FillTransparency = 0.25
                        end

                        hrp.CFrame = obj.Handle.CFrame + Vector3.new(0, 3, 0)
                        firetouchinterest(hrp, obj.Handle, 0)
                        firetouchinterest(hrp, obj.Handle, 1)
  -- 🔁 Auto Collect Rare/Ultra Rare Fruits + Compasses with ESP and Teleport
task.spawn(function()
    while task.wait(2) do
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("Tool") and obj:FindFirstChild("Handle") then
                local nameLower = obj.Name:lower()
                local rarityAttr = obj:FindFirstChild("Rarity")
                local color = obj.Handle.Color

                local isFruit = nameLower:find("fruit")
                local isCompass = nameLower:find("compass")
                local isRareByRarity = rarityAttr and (rarityAttr.Value:lower():find("rare") or rarityAttr.Value:lower():find("ultra"))
                local isRareByColor = color == Color3.fromRGB(255, 215, 0)

                if isCompass or (isFruit and (isRareByRarity or isRareByColor)) then
                    local hrp = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        if not obj:FindFirstChild("Highlight") then
                            local highlight = Instance.new("Highlight", obj)
                            highlight.FillColor = Color3.fromRGB(255, 215, 0)
                            highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                            highlight.FillTransparency = 0.25
                        end

                        hrp.CFrame = obj.Handle.CFrame + Vector3.new(0, 3, 0)
                        firetouchinterest(hrp, obj.Handle, 0)
                        firetouchinterest(hrp, obj.Handle, 1)
                        wait(0.5)
                    end
                end
            end
        end
    end
end)
'''