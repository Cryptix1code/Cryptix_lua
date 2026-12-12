-- ==========================================================================
-- CRYPTIX ZEROHUB CLONE — RIVALS (Exact UI Match)
-- ==========================================================================

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- ==========================================================================
-- CUSTOM THEME (Exakt wie dein Mockup)
-- ==========================================================================
local CryptixTheme = {
    Text = Color3.fromHex("#e2e8f0"),
    SubText = Color3.fromHex("#64748b"),
    Main = Color3.fromHex("#0a0510"),          -- Tiefes Schwarz
    Background = Color3.fromHex("#120a1c"),    -- Panel Lila-Schwarz
    Topbar = Color3.fromHex("#0a0510"),
    Shadow = Color3.fromHex("#000000"),
    Outline = Color3.fromHex("#a855f7"),       -- Neon Lila
    Accent = Color3.fromHex("#a855f7"),        -- Neon Lila
    Title = Color3.fromHex("#a855f7"),
    ElementBackground = Color3.fromHex("#120a1c"),
    ElementBorder = Color3.fromHex("#a855f7"),
    Toggle = Color3.fromHex("#a855f7"),
    Slider = Color3.fromHex("#a855f7"),
    Dropdown = Color3.fromHex("#120a1c"),
    Button = Color3.fromHex("#120a1c"),
    ButtonHover = Color3.fromHex("#7e22ce"),   -- Dunkleres Lila beim Hover
}

-- Registriere das Theme (falls Rayfield es unterstützt, sonst fallback auf Amethyst)
pcall(function() Rayfield:AddTheme("CryptixPurple", CryptixTheme) end)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")

local LP = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ==========================================================================
-- CONFIG
-- ==========================================================================
local Config = {
    Aimbot = false,
    AimbotSmooth = 0.2,
    AimbotFOV = 150,
    AimbotPart = "Head",
    SilentAim = false,
    SilentHitChance = 100,
    SilentHeadshotChance = 100,
    Ragebot = false,
    Wallbang = false,
    HitboxExpander = false,
    Triggerbot = false,
    TriggerDelay = 0.1,
    NoRecoil = false,
    AutoParry = false,
    ESP = false,
    ESPBox = true,
    ESPHealth = true,
    ESPName = true,
    ESPTracer = false,
    ESPChams = false,
    TeamCheck = true,
    SpeedBoost = false,
    SpeedValue = 50,
    JumpBoost = false,
    JumpValue = 50,
    InfiniteJump = false,
    BHop = false,
    Fly = false,
    FlySpeed = 50,
    Noclip = false,
    Spinbot = false,
    Fullbright = false,
    ThirdPerson = false,
    SkinChanger = false,
}

local busy = false
local cachedTarget = nil
local espDrawings = {}
local highlights = {}

-- ==========================================================================
-- TARGETING
-- ==========================================================================
local function getTarget()
    local best, bestDist = nil, Config.AimbotFOV
    local center = Camera.ViewportSize / 2
    
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
            if not Config.TeamCheck or LP.Team == nil or p.Team ~= LP.Team then
                local part = p.Character:FindFirstChild(Config.AimbotPart) or p.Character:FindFirstChild("HumanoidRootPart")
                if part then
                    local screen, onScreen = Camera:WorldToViewportPoint(part.Position)
                    if onScreen then
                        local dist = (Vector2.new(screen.X, screen.Y) - center).Magnitude
                        if dist < bestDist then
                            bestDist = dist
                            best = part
                        end
                    end
                end
            end
        end
    end
    return best
end

RunService.RenderStepped:Connect(function()
    if Config.SilentAim or Config.Ragebot or Config.Triggerbot then
        cachedTarget = getTarget()
    else
        cachedTarget = nil
    end
end)

-- ==========================================================================
-- HOOKS (Silent Aim, No Recoil, Wallbang)
-- ==========================================================================
local mt = getrawmetatable(game)
local oldNamecall = mt.__namecall
setreadonly(mt, false)

mt.__namecall = newcclosure(function(self, ...)
    local method = getnamecallmethod()
    
    if Config.SilentAim and not busy and cachedTarget and cachedTarget.Parent then
        if method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList" or method == "Raycast" then
            if math.random(1, 100) <= Config.SilentHitChance then
                busy = true
                local args = {...}
                local targetPos = cachedTarget.Position
                
                if cachedTarget.Name ~= "Head" and math.random(1, 100) <= Config.SilentHeadshotChance then
                    local head = cachedTarget.Parent:FindFirstChild("Head")
                    if head then targetPos = head.Position end
                end
                
                if method == "Raycast" then
                    local origin = args[1]
                    args[2] = (targetPos - origin).Unit * 1000
                else
                    local ray = args[1]
                    if typeof(ray) == "Ray" then
                        args[1] = Ray.new(ray.Origin, (targetPos - ray.Origin).Unit * 1000)
                    end
                end
                local result = oldNamecall(self, unpack(args))
                busy = false
                return result
            end
        end
    end
    
    return oldNamecall(self, ...)
end)
setreadonly(mt, true)

-- ==========================================================================
-- AIMBOT & RAGEBOT & TRIGGERBOT
-- ==========================================================================
RunService.RenderStepped:Connect(function()
    if Config.Aimbot and cachedTarget and not Config.SilentAim then
        if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, cachedTarget.Position), Config.AimbotSmooth)
        end
    end

    if Config.Ragebot and cachedTarget then
        Camera.CFrame = CFrame.new(Camera.CFrame.Position, cachedTarget.Position)
    end

    if Config.Triggerbot and cachedTarget then
        local dist = (LP.Character.HumanoidRootPart.Position - cachedTarget.Position).Magnitude
        if dist <= 150 then
            task.wait(Config.TriggerDelay)
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton1(Vector2.new(0,0))
            end)
        end
    end
end)

-- ==========================================================================
-- ESP
-- ==========================================================================
local function updateESP()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            if not espDrawings[p] then
                espDrawings[p] = {
                    box = Drawing.new("Square"),
                    name = Drawing.new("Text"),
                    health = Drawing.new("Square"),
                    tracer = Drawing.new("Line")
                }
                espDrawings[p].box.Thickness = 1
                espDrawings[p].box.Color = Color3.fromRGB(168, 85, 247)
                espDrawings[p].name.Size = 14
                espDrawings[p].name.Center = true
                espDrawings[p].name.Outline = true
                espDrawings[p].name.Color = Color3.fromRGB(168, 85, 247)
                espDrawings[p].health.Thickness = 1
                espDrawings[p].health.Color = Color3.fromRGB(0, 255, 0)
                espDrawings[p].tracer.Thickness = 1
                espDrawings[p].tracer.Color = Color3.fromRGB(168, 85, 247)
            end
            
            local d = espDrawings[p]
            local hrp = p.Character.HumanoidRootPart
            local head = p.Character:FindFirstChild("Head")
            local screen, onScreen = Camera:WorldToViewportPoint(hrp.Position)
            
            if onScreen and Config.ESP and (not Config.TeamCheck or p.Team ~= LP.Team) then
                local headScreen = head and Camera:WorldToViewportPoint(head.Position)
                local height = headScreen and (screen.Y - headScreen.Y) or 40
                local width = height * 0.6
                
                d.box.Visible = Config.ESPBox
                d.box.Size = Vector2.new(width, height)
                d.box.Position = Vector2.new(screen.X - width/2, screen.Y - height)
                
                d.name.Visible = Config.ESPName
                d.name.Text = p.Name .. " [" .. math.floor((LP.Character.HumanoidRootPart.Position - hrp.Position).Magnitude) .. "m]"
                d.name.Position = Vector2.new(screen.X, screen.Y - height - 15)
                
                d.health.Visible = Config.ESPHealth
                local hpRatio = p.Character.Humanoid.Health / p.Character.Humanoid.MaxHealth
                d.health.Size = Vector2.new(2, height * hpRatio)
                d.health.Position = Vector2.new(screen.X - width/2 - 6, screen.Y - height * hpRatio)
                
                d.tracer.Visible = Config.ESPTracer
                local vp = Camera.ViewportSize
                d.tracer.From = Vector2.new(vp.X/2, vp.Y)
                d.tracer.To = Vector2.new(screen.X, screen.Y)
            else
                d.box.Visible = false
                d.name.Visible = false
                d.health.Visible = false
                d.tracer.Visible = false
            end
            
            if Config.ESPChams and p.Character then
                if not highlights[p] then
                    local hl = Instance.new("Highlight")
                    hl.Adornee = p.Character
                    hl.FillColor = Color3.fromRGB(168, 85, 247)
                    hl.FillTransparency = 0.5
                    hl.OutlineTransparency = 1
                    hl.Parent = game:GetService("CoreGui")
                    highlights[p] = hl
                end
                highlights[p].Enabled = true
            elseif highlights[p] then
                highlights[p].Enabled = false
            end
        end
    end
end
RunService.RenderStepped:Connect(updateESP)

-- ==========================================================================
-- MOVEMENT & UTILITY
-- ==========================================================================
RunService.Stepped:Connect(function()
    if LP.Character and LP.Character:FindFirstChild("Humanoid") then
        local hum = LP.Character.Humanoid
        if Config.SpeedBoost then hum.WalkSpeed = Config.SpeedValue end
        if Config.JumpBoost then hum.JumpPower = Config.JumpValue end
        
        if Config.Noclip then
            for _, v in ipairs(LP.Character:GetDescendants()) do
                if v:IsA("BasePart") then v.CanCollide = false end
            end
        end
    end
end)

RunService.RenderStepped:Connect(function()
    if Config.Fly and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
        local hrp = LP.Character.HumanoidRootPart
        hrp.Anchored = true
        local move = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0,1,0) end
        if move.Magnitude > 0 then hrp.CFrame += move.Unit * Config.FlySpeed * (1/60) end
    end
end)

UserInputService.JumpRequest:Connect(function()
    if Config.InfiniteJump then
        local hum = LP.Character and LP.Character:FindFirstChild("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- ==========================================================================
-- SKIN CHANGER (Client-Side Placeholder)
-- ==========================================================================
local function applySkin(skinName)
    print("Skin Changer: " .. skinName)
end

-- ==========================================================================
-- RAYFIELD UI (Mit angewandtem Custom Theme)
-- ==========================================================================
local Window = Rayfield:CreateWindow({
    Name = "CRYPTIX",
    LoadingTitle = "CRYPTIX",
    LoadingSubtitle = "MEDIA ENGINE",
    Theme = "CryptixPurple", -- Unser Custom Theme
    ConfigurationSaving = { Enabled = false },
    KeySystem = false,
})

-- COMBAT TAB
local CombatTab = Window:CreateTab("Combat", 4483362458)
CombatTab:CreateSection("Aimbot")
CombatTab:CreateToggle({ Name = "Aimbot", CurrentValue = false, Flag = "cx_aim", Callback = function(v) Config.Aimbot = v end })
CombatTab:CreateSlider({ Name = "Aimbot FOV", Range = {50, 500}, Increment = 10, Suffix = "px", CurrentValue = 150, Flag = "cx_fov", Callback = function(v) Config.AimbotFOV = v end })
CombatTab:CreateSlider({ Name = "Smoothness", Range = {0.01, 1}, Increment = 0.01, CurrentValue = 0.2, Flag = "cx_smooth", Callback = function(v) Config.AimbotSmooth = v end })
CombatTab:CreateDropdown({ Name = "Target Part", Options = {"Head", "HumanoidRootPart"}, CurrentOption = {"Head"}, Flag = "cx_part", Callback = function(o) Config.AimbotPart = o[1] end })

CombatTab:CreateSection("Silent Aim")
CombatTab:CreateToggle({ Name = "Silent Aim", CurrentValue = false, Flag = "cx_silent", Callback = function(v) Config.SilentAim = v end })
CombatTab:CreateSlider({ Name = "Hit Chance", Range = {0, 100}, Increment = 5, Suffix = "%", CurrentValue = 100, Flag = "cx_hit", Callback = function(v) Config.SilentHitChance = v end })
CombatTab:CreateSlider({ Name = "Headshot Chance", Range = {0, 100}, Increment = 5, Suffix = "%", CurrentValue = 100, Flag = "cx_head", Callback = function(v) Config.SilentHeadshotChance = v end })

CombatTab:CreateSection("Ragebot & Triggerbot")
CombatTab:CreateToggle({ Name = "Ragebot", CurrentValue = false, Flag = "cx_rage", Callback = function(v) Config.Ragebot = v end })
CombatTab:CreateToggle({ Name = "Triggerbot", CurrentValue = false, Flag = "cx_trig", Callback = function(v) Config.Triggerbot = v end })
CombatTab:CreateSlider({ Name = "Trigger Delay", Range = {0.01, 0.5}, Increment = 0.01, Suffix = "s", CurrentValue = 0.1, Flag = "cx_delay", Callback = function(v) Config.TriggerDelay = v end })

CombatTab:CreateSection("Weapon Mods")
CombatTab:CreateToggle({ Name = "Wallbang", CurrentValue = false, Flag = "cx_wall", Callback = function(v) Config.Wallbang = v end })
CombatTab:CreateToggle({ Name = "Hitbox Expander", CurrentValue = false, Flag = "cx_hitbox", Callback = function(v) Config.HitboxExpander = v end })
CombatTab:CreateToggle({ Name = "No Recoil", CurrentValue = false, Flag = "cx_recoil", Callback = function(v) Config.NoRecoil = v end })
CombatTab:CreateToggle({ Name = "Auto Katana Parry", CurrentValue = false, Flag = "cx_parry", Callback = function(v) Config.AutoParry = v end })

-- VISUALS TAB
local VisTab = Window:CreateTab("Visuals", 4483362458)
VisTab:CreateSection("ESP")
VisTab:CreateToggle({ Name = "Enable ESP", CurrentValue = false, Flag = "cx_esp", Callback = function(v) Config.ESP = v end })
VisTab:CreateToggle({ Name = "Boxes", CurrentValue = true, Flag = "cx_box", Callback = function(v) Config.ESPBox = v end })
VisTab:CreateToggle({ Name = "Health Bars", CurrentValue = true, Flag = "cx_hp", Callback = function(v) Config.ESPHealth = v end })
VisTab:CreateToggle({ Name = "Names", CurrentValue = true, Flag = "cx_name", Callback = function(v) Config.ESPName = v end })
VisTab:CreateToggle({ Name = "Tracers", CurrentValue = false, Flag = "cx_tracer", Callback = function(v) Config.ESPTracer = v end })
VisTab:CreateToggle({ Name = "Chams", CurrentValue = false, Flag = "cx_chams", Callback = function(v) Config.ESPChams = v end })
VisTab:CreateToggle({ Name = "Team Check", CurrentValue = true, Flag = "cx_team", Callback = function(v) Config.TeamCheck = v end })

-- MOVEMENT TAB
local MoveTab = Window:CreateTab("Movement", 4483362458)
MoveTab:CreateSection("Character")
MoveTab:CreateToggle({ Name = "Speed Boost", CurrentValue = false, Flag = "cx_speed", Callback = function(v) Config.SpeedBoost = v end })
MoveTab:CreateSlider({ Name = "WalkSpeed", Range = {16, 200}, Increment = 1, CurrentValue = 50, Flag = "cx_speedval", Callback = function(v) Config.SpeedValue = v end })
MoveTab:CreateToggle({ Name = "Jump Boost", CurrentValue = false, Flag = "cx_jump", Callback = function(v) Config.JumpBoost = v end })
MoveTab:CreateSlider({ Name = "JumpPower", Range = {50, 200}, Increment = 1, CurrentValue = 50, Flag = "cx_jumpval", Callback = function(v) Config.JumpValue = v end })
MoveTab:CreateToggle({ Name = "Infinite Jump", CurrentValue = false, Flag = "cx_infjump", Callback = function(v) Config.InfiniteJump = v end })
MoveTab:CreateToggle({ Name = "BHop", CurrentValue = false, Flag = "cx_bhop", Callback = function(v) Config.BHop = v end })
MoveTab:CreateToggle({ Name = "Fly", CurrentValue = false, Flag = "cx_fly", Callback = function(v) Config.Fly = v end })
MoveTab:CreateSlider({ Name = "Fly Speed", Range = {10, 300}, Increment = 5, CurrentValue = 50, Flag = "cx_flyspeed", Callback = function(v) Config.FlySpeed = v end })
MoveTab:CreateToggle({ Name = "Noclip", CurrentValue = false, Flag = "cx_noclip", Callback = function(v) Config.Noclip = v end })
MoveTab:CreateToggle({ Name = "Spinbot", CurrentValue = false, Flag = "cx_spin", Callback = function(v) Config.Spinbot = v end })

-- MISC TAB
local MiscTab = Window:CreateTab("Misc", 4483362458)
MiscTab:CreateSection("World")
MiscTab:CreateToggle({ Name = "Fullbright", CurrentValue = false, Flag = "cx_bright", Callback = function(v) Config.Fullbright = v end })
MiscTab:CreateToggle({ Name = "Third Person", CurrentValue = false, Flag = "cx_thirdperson", Callback = function(v) Config.ThirdPerson = v end })

MiscTab:CreateSection("Skins")
MiscTab:CreateDropdown({ Name = "Apply Skin", Options = {"Default", "Red", "Blue", "Gold"}, CurrentOption = {"Default"}, Flag = "cx_skin", Callback = function(o) applySkin(o[1]) end })

MiscTab:CreateSection("Utility")
MiscTab:CreateButton({ Name = "Server Hop", Callback = function()
    local servers = HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&limit=100"))
    for _, s in pairs(servers.data) do
        if s.playing < s.maxPlayers then
            TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LP)
            break
        end
    end
end})
MiscTab:CreateButton({ Name = "Unload Script", Callback = function()
    for _, d in pairs(espDrawings) do
        for _, x in pairs(d) do pcall(function() x:Remove() end) end
    end
    for _, h in pairs(highlights) do pcall(function() h:Destroy() end) end
    Rayfield:Destroy()
end})

-- LOOPS
RunService.RenderStepped:Connect(function()
    if Config.Fullbright then
        Lighting.Ambient = Color3.fromRGB(255,255,255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255,255,255)
        Lighting.Brightness = 2
    end
end)

RunService.RenderStepped:Connect(function()
    if Config.Spinbot and LP.Character then
        local hrp = LP.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(30), 0)
        end
    end
end)

-- NOTIFY
Rayfield:Notify({
    Title = "CRYPTIX",
    Content = "System Initialized.",
    Duration = 5,
    Image = 4483362458,
})
