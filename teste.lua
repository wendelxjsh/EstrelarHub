if not game:IsLoaded() then game.Loaded:Wait() end

local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")

local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Clean up existing GUIs
pcall(function()
    if CoreGui:FindFirstChild("EstrelarHub_Main") then
        CoreGui.EstrelarHub_Main:Destroy()
    end
    if playerGui:FindFirstChild("EstrelarHub_Main") then
        playerGui.EstrelarHub_Main:Destroy()
    end
    if CoreGui:FindFirstChild("NightHubRGB_Big") then
        CoreGui.NightHubRGB_Big:Destroy()
    end
end)

-- ==================== UI CREATION (PURPLE THEME) ====================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "EstrelarHub_Main"
screenGui.Parent = CoreGui
screenGui.ResetOnSpawn = false

local mainFrame = Instance.new("Frame", screenGui)
mainFrame.Size = UDim2.new(0, 380, 0, 230)
mainFrame.Position = UDim2.new(0.5, -190, 0.5, -115)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 10, 30) -- Deep Purple Background
mainFrame.BackgroundTransparency = 0.15
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 16)

local uiStroke = Instance.new("UIStroke", mainFrame)
uiStroke.Thickness = 3
uiStroke.Color = Color3.fromRGB(147, 51, 234) -- Purple theme
uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

-- Title
local title = Instance.new("TextLabel", mainFrame)
title.Size = UDim2.new(1, 0, 0, 40)
title.Position = UDim2.new(0, 0, 0, 15)
title.BackgroundTransparency = 1
title.Text = "ESTRELAR HUB"
title.Font = Enum.Font.GothamBold
title.TextSize = 28
title.TextColor3 = Color3.fromRGB(216, 180, 254)

local textStroke1 = Instance.new("UIStroke", title)
textStroke1.Color = Color3.fromRGB(0, 0, 0)
textStroke1.Thickness = 2

-- Status Label
local status = Instance.new("TextLabel", mainFrame)
status.Size = UDim2.new(1, 0, 0, 30)
status.Position = UDim2.new(0, 0, 0, 60)
status.BackgroundTransparency = 1
status.Text = "Kaitun Find Fruits (No Key)"
status.Font = Enum.Font.GothamBold
status.TextSize = 16
status.TextColor3 = Color3.fromRGB(192, 132, 252)

local textStroke2 = Instance.new("UIStroke", status)
textStroke2.Color = Color3.fromRGB(0, 0, 0)
textStroke2.Thickness = 2

-- Discord Copy Button
local discordBtn = Instance.new("TextButton", mainFrame)
discordBtn.Size = UDim2.new(0, 320, 0, 45)
discordBtn.Position = UDim2.new(0.5, -160, 0, 105)
discordBtn.BackgroundColor3 = Color3.fromRGB(126, 34, 206)
discordBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
discordBtn.Font = Enum.Font.GothamBold
discordBtn.TextSize = 16
discordBtn.Text = "🔗 Copy Discord Link"
discordBtn.AutoButtonColor = true
Instance.new("UICorner", discordBtn).CornerRadius = UDim.new(0, 10)

local btnStroke = Instance.new("UIStroke", discordBtn)
btnStroke.Color = Color3.fromRGB(216, 180, 254)
btnStroke.Thickness = 1.5

discordBtn.MouseButton1Click:Connect(function()
    if setclipboard then
        setclipboard("https://discord.gg/vNWPpQUVuV")
        discordBtn.Text = "✓ Copied Discord Link!"
        task.wait(2)
        discordBtn.Text = "🔗 Copy Discord Link"
    end
end)

-- Script running status footer
local runningLabel = Instance.new("TextLabel", mainFrame)
runningLabel.Size = UDim2.new(1, 0, 0, 30)
runningLabel.Position = UDim2.new(0, 0, 0, 175)
runningLabel.BackgroundTransparency = 1
runningLabel.Text = "Status: Script Running Successfully!"
runningLabel.Font = Enum.Font.GothamMedium
runningLabel.TextSize = 14
runningLabel.TextColor3 = Color3.fromRGB(168, 85, 247)

RunService.RenderStepped:Connect(function()
    local time = tick()
    uiStroke.Color = Color3.fromHSV((time * 0.2) % 1, 0.7, 1)
end)

-- ==================== MAIN SCRIPT (KAITUN FIND FRUITS) ====================
local function runMainScript()
    print("ESTRELAR HUB: Running Main Script...")

    local player = LocalPlayer
    local WEBHOOK_URL = (getgenv().Settings and getgenv().Settings.Webhook) or ""

    local function SendWebhook(NotificationName, FruitName)
        if WEBHOOK_URL == "" or WEBHOOK_URL == " " then return end
        
        local Data = {
            embeds = {
                {
                    title = NotificationName,
                    color = 8388736, -- Purple embed color
                    fields = {
                        {
                            name = "Name Fruit",
                            value = FruitName,
                            inline = true
                        },
                        {
                            name = "Job ID",
                            value = game.JobId,
                            inline = false
                        },
                        {
                            name = "Time",
                            value = os.date("%d/%m/%Y %H:%M:%S"),
                            inline = true
                        }
                    },
                    footer = {
                        text = "Estrelar Hub"
                    }
                }
            }
        }

        pcall(function()
            request({
                Url = WEBHOOK_URL,
                Method = "POST",
                Headers = {
                    ["Content-Type"] = "application/json"
                },
                Body = HttpService:JSONEncode(Data)
            })
        end)
    end

    local ReportedFruits = {}

    local function FindFruit()
        for _, fruit in ipairs(workspace:GetChildren()) do
            if (fruit:IsA("Tool") or fruit:IsA("Model")) and fruit.Name:find("Fruit") then
                local handle = fruit:FindFirstChild("Handle")
                if handle and handle:IsA("BasePart") then
                    if not ReportedFruits[fruit] then
                        ReportedFruits[fruit] = true
                        SendWebhook("🍎 Fruit found", fruit.Name)
                        fruit.Destroying:Connect(function()
                            ReportedFruits[fruit] = nil
                        end)
                    end
                    return fruit
                end
            end
        end
    end

    local function Hop()
        local success, data = pcall(function()
            return HttpService:JSONDecode(
                game:HttpGet(
                    "https://games.roblox.com/v1/games/"
                    .. game.PlaceId ..
                    "/servers/Public?sortOrder=Asc&limit=100"
                )
            )
        end)

        if not success or not data or not data.data then
            warn("Failed to get servers")
            return
        end

        local servers = {}
        for _, s in ipairs(data.data) do
            if s.id ~= game.JobId and s.playing > 0 and s.playing < s.maxPlayers then
                table.insert(servers, s)
            end
        end

        if #servers == 0 then return end

        while #servers > 0 do
            local index = math.random(1, #servers)
            local server = servers[index]

            local ok = pcall(function()
                game:GetService("ReplicatedStorage").__ServerBrowser:InvokeServer("teleport", server.id)
            end)

            if ok then return end
            table.remove(servers, index)
            task.wait(0.2)
        end
    end

    local Watching = {}
    local Notified = {}

    local function Store(tool)
        local EatRemote = tool:FindFirstChild("EatRemote", true)
        if not EatRemote then return end

        ReplicatedStorage.Remotes.CommF_:InvokeServer(
            "StoreFruit",
            EatRemote.Parent:GetAttribute("OriginalName"),
            tool
        )

        if not Watching[tool] then
            Watching[tool] = true
            task.spawn(function()
                local fruitName = tool.Name
                while tool.Parent do task.wait(0.1) end
                if not Notified[tool] then
                    Notified[tool] = true
                    SendWebhook("✅ Stored Successfully", fruitName)
                end
                Watching[tool] = nil
            end)
        end
    end

    task.spawn(function()
        while task.wait() do
            for _, tool in ipairs(player.Backpack:GetChildren()) do
                Store(tool)
            end
            if player.Character then
                for _, tool in ipairs(player.Character:GetChildren()) do
                    Store(tool)
                end
            end
        end
    end)

    local function AddLabel(part)
        if part:FindFirstChild("BillboardGui") then return end

        local billboard = Instance.new("BillboardGui")
        billboard.Name = "BillboardGui"
        billboard.Size = UDim2.new(0, 150, 0, 30)
        billboard.AlwaysOnTop = true

        local label = Instance.new("TextLabel")
        label.Size = UDim2.fromScale(1, 1)
        label.BackgroundTransparency = 1
        label.TextScaled = true
        label.TextColor3 = Color3.fromRGB(216, 180, 254)
        label.Parent = billboard

        billboard.Parent = part

        RunService.RenderStepped:Connect(function()
            if not part.Parent then return end
            local character = player.Character
            local hrp = character and character:FindFirstChild("HumanoidRootPart")
            if hrp then
                local distance = math.floor((hrp.Position - part.Position).Magnitude)
                label.Text = "Fruit [" .. distance .. "m]"
            end
        end)
    end

    local fruit = FindFruit()
    while not fruit do
        for i = 4, 1, -1 do
            runningLabel.Text = "No Fruit -> Hop Server " .. i
            task.wait(1)
        end
        Hop()
        task.wait(3)
        fruit = FindFruit()
    end

    pcall(function()
        local chosenTeam = (getgenv().Settings and getgenv().Settings.Team) or "Pirates"
        ReplicatedStorage.Remotes.CommF_:InvokeServer("SetTeam", chosenTeam)
    end)

    repeat task.wait() until player.Character and player.Character:FindFirstChild("HumanoidRootPart")

    local hrp = player.Character.HumanoidRootPart

    local function BodyVelocity(hrp)
        if not hrp:FindFirstChild("BodyVelocity") then
            local bv = Instance.new("BodyVelocity")
            bv.Parent = hrp
            bv.Velocity = Vector3.new(0, 0, 0)
            bv.MaxForce = Vector3.new(1/0, 1/0, 1/0)

            local bav = Instance.new("BodyAngularVelocity")
            bav.AngularVelocity = Vector3.new()
            bav.MaxTorque = Vector3.new(1/0, 1/0, 1/0)
            bav.Name = "bAV"
            bav.Parent = hrp
        end
    end

    local function NoClip()
        for _, b in pairs(workspace:GetChildren()) do
            if b.Name == player.Name then
                for _, v in pairs(workspace[player.Name]:GetChildren()) do
                    if v:IsA("BasePart") then
                        v.CanCollide = false
                    end
                end
            end
        end
    end

    local Speed = 300
    local function TweenTo(cf, pos)
        local distance = (hrp.Position - pos).Magnitude
        local timetw = math.max((distance - 150) / Speed, 0)

        BodyVelocity(hrp)
        NoClip()

        local tween = TweenService:Create(
            hrp,
            TweenInfo.new(timetw, Enum.EasingStyle.Linear),
            {CFrame = cf}
        )
        tween:Play()
        return tween
    end

    while true do
        local currentFruit = FindFruit()
        if currentFruit and currentFruit:FindFirstChild("Handle") then
            runningLabel.Text = "Collect Fruits"
            AddLabel(currentFruit.Handle)
            TweenTo(currentFruit.Handle.CFrame, currentFruit.Handle.Position)
            task.wait(0.5)
        else
            task.wait(2)
            for i = 7, 1, -1 do
                runningLabel.Text = "Hop Server " .. i
                task.wait(1)
            end
            Hop()
        end
    end
end

-- Run main script directly without any key check
runMainScript()
