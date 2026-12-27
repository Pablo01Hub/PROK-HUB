--[[
    PROK HUB - UI Starter
    Pasang sebagai LocalScript di StarterPlayer > StarterPlayerScripts
    Ini adalah kerangka antarmuka untuk project Roblox Studio milik sendiri.
    Tidak berisi exploit, auto-farm, teleport pemain, atau bypass admin.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("PROK_HUB")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "PROK_HUB"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function corner(parent, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius)}, parent)
end

local function stroke(parent, color, thickness)
    return make("UIStroke", {
        Color = color, Thickness = thickness or 2,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, parent)
end

local screen = make("Frame", {
    Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(760, 455),
    BackgroundColor3 = Color3.fromRGB(12, 9, 5),
    BorderSizePixel = 0
}, gui)
corner(screen, 24)
local outerStroke = stroke(screen, Color3.fromRGB(255, 190, 0), 5)

local scale = make("UIScale", {Scale = 1}, screen)
local function resize()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local vp = camera.ViewportSize
    scale.Scale = math.min(1, (vp.X - 24) / 760, (vp.Y - 24) / 455)
end
resize()
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(resize)
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
end

local bg = make("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(42, 19, 4),
    BorderSizePixel = 0, ZIndex = 0
}, screen)
corner(bg, 22)
make("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(5, 5, 5)),
        ColorSequenceKeypoint.new(0.48, Color3.fromRGB(105, 47, 5)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 5, 5))
    }),
    Rotation = 0
}, bg)

local sidebar = make("Frame", {
    Position = UDim2.fromOffset(5, 8), Size = UDim2.new(0, 130, 1, -16),
    BackgroundColor3 = Color3.fromRGB(18, 12, 5), BackgroundTransparency = 0.12,
    BorderSizePixel = 0
}, screen)
corner(sidebar, 18)

local dividerV = make("Frame", {
    Position = UDim2.fromOffset(135, 8), Size = UDim2.new(0, 5, 1, -16),
    BackgroundColor3 = Color3.fromRGB(125, 255, 0), BorderSizePixel = 0
}, screen)
local dividerH = make("Frame", {
    Position = UDim2.fromOffset(7, 68), Size = UDim2.new(1, -14, 0, 5),
    BackgroundColor3 = Color3.fromRGB(125, 255, 0), BorderSizePixel = 0
}, screen)

local logo = make("TextButton", {
    Position = UDim2.fromOffset(14, 10), Size = UDim2.fromOffset(105, 52),
    Text = "⚡ P", TextColor3 = Color3.fromRGB(255, 230, 0),
    TextScaled = true, Font = Enum.Font.FredokaOne,
    BackgroundColor3 = Color3.fromRGB(220, 0, 0), BorderSizePixel = 0
}, sidebar)
corner(logo, 30)
stroke(logo, Color3.fromRGB(255, 190, 0), 2)

local title = make("TextLabel", {
    Position = UDim2.fromOffset(145, 5), Size = UDim2.new(1, -190, 0, 58),
    BackgroundTransparency = 1, Text = "PROK HUB",
    TextColor3 = Color3.fromRGB(255, 220, 0),
    TextStrokeColor3 = Color3.fromRGB(190, 0, 0), TextStrokeTransparency = 0,
    Font = Enum.Font.FredokaOne, TextScaled = true
}, screen)

local minimize = make("TextButton", {
    Position = UDim2.new(1, -48, 0, 14), Size = UDim2.fromOffset(32, 30),
    Text = "—", TextColor3 = Color3.new(1, 1, 1),
    TextScaled = true, Font = Enum.Font.GothamBold,
    BackgroundColor3 = Color3.fromRGB(145, 0, 0), BorderSizePixel = 0
}, screen)
corner(minimize, 8)

local content = make("ScrollingFrame", {
    Position = UDim2.fromOffset(150, 82), Size = UDim2.new(1, -165, 1, -96),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    ScrollBarThickness = 4, CanvasSize = UDim2.fromOffset(0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, screen)
make("UIListLayout", {
    Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder
}, content)
make("UIPadding", {
    PaddingTop = UDim.new(0, 5), PaddingRight = UDim.new(0, 8),
    PaddingBottom = UDim.new(0, 12)
}, content)

local pages = {}

-- Grafik lokal: simpan nilai awal agar dapat dikembalikan.
local graphicsLevel = 0
local graphicsOriginal = {}

local function saveAndSet(object, property, value)
    local ok, oldValue = pcall(function() return object[property] end)
    if not ok then return end
    graphicsOriginal[object] = graphicsOriginal[object] or {}
    if graphicsOriginal[object][property] == nil then
        graphicsOriginal[object][property] = oldValue
    end
    pcall(function() object[property] = value end)
end

local function restoreGraphics()
    for object, properties in pairs(graphicsOriginal) do
        if object and object.Parent then
            for property, oldValue in pairs(properties) do
                pcall(function() object[property] = oldValue end)
            end
        end
    end
    graphicsOriginal = {}
    graphicsLevel = 0
end

local function applyGraphicsLevel(level)
    level = math.clamp(math.floor(level), 1, 5)
    restoreGraphics()
    graphicsLevel = level
    local lighting = game:GetService("Lighting")

    -- Level 1: matikan efek pascapemrosesan.
    for _, effect in ipairs(lighting:GetChildren()) do
        if effect:IsA("PostEffect") then
            saveAndSet(effect, "Enabled", false)
        end
    end

    -- Level 2: bayangan dan dekorasi terrain.
    if level >= 2 then
        saveAndSet(lighting, "GlobalShadows", false)
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if terrain then saveAndSet(terrain, "Decoration", false) end
    end

    -- Level 3: material sederhana dan tanpa pantulan.
    if level >= 3 then
        for _, object in ipairs(workspace:GetDescendants()) do
            if object:IsA("BasePart") then
                saveAndSet(object, "Material", Enum.Material.SmoothPlastic)
                saveAndSet(object, "Reflectance", 0)
                saveAndSet(object, "CastShadow", false)
            end
        end
    end

    -- Level 4: hentikan partikel dan efek visual.
    if level >= 4 then
        for _, object in ipairs(workspace:GetDescendants()) do
            if object:IsA("ParticleEmitter") or object:IsA("Trail")
                or object:IsA("Beam") or object:IsA("Fire")
                or object:IsA("Smoke") or object:IsA("Sparkles") then
                saveAndSet(object, "Enabled", false)
            end
        end
    end

    -- Level 5: sembunyikan decal/tekstur dan sederhanakan mesh.
    if level >= 5 then
        for _, object in ipairs(workspace:GetDescendants()) do
            if object:IsA("Decal") or object:IsA("Texture") then
                saveAndSet(object, "Transparency", 1)
            elseif object:IsA("MeshPart") then
                saveAndSet(object, "RenderFidelity", Enum.RenderFidelity.Performance)
            end
        end
    end
end
local function clearContent()
    for _, child in ipairs(content:GetChildren()) do
        if child:IsA("GuiObject") and not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
            child:Destroy()
        end
    end
end

local function heading(text)
    make("TextLabel", {
        Size = UDim2.new(1, -5, 0, 30), BackgroundTransparency = 1,
        Text = text, TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = Color3.fromRGB(255, 70, 55),
        Font = Enum.Font.GothamBlack, TextSize = 20
    }, content)
end

local function info(text)
    local label = make("TextLabel", {
        Size = UDim2.new(1, -5, 0, 48), BackgroundColor3 = Color3.fromRGB(20, 15, 10),
        BackgroundTransparency = 0.12, Text = text, TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = Color3.fromRGB(245, 235, 220),
        Font = Enum.Font.Gotham, TextSize = 14
    }, content)
    corner(label, 8)
    make("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 8)}, label)
end

local function actionButton(text, callback)
    local b = make("TextButton", {
        Size = UDim2.new(1, -5, 0, 38), BackgroundColor3 = Color3.fromRGB(38, 20, 12),
        Text = text, TextColor3 = Color3.fromRGB(255, 75, 55),
        Font = Enum.Font.GothamBold, TextSize = 14,
        BorderSizePixel = 0, AutoButtonColor = true
    }, content)
    corner(b, 8)
    stroke(b, Color3.fromRGB(125, 255, 0), 1)
    b.MouseButton1Click:Connect(callback or function() end)
    return b
end

local function showPage(name)
    clearContent()
    if name == "MENU" then
        heading("MENU • FISCH")
        info("PROK HUB UI Starter. Hub ini hanya menyediakan antarmuka; hubungkan tombol ke sistem resmi dalam game milikmu sendiri.")
        actionButton("Auto Fish  •  belum dihubungkan", function()
            info("Auto Fish belum tersedia. Gunakan mekanik memancing resmi atau sistem yang kamu buat di Roblox Studio.")
        end)
        actionButton("Quest  •  buka daftar quest", function()
            info("Buat sistem quest melalui Script/ModuleScript server milik game sendiri.")
        end)
        actionButton("Info item & rod  •  katalog", function()
            info("Tambahkan data katalog item dan rod milik game sendiri ke ModuleScript.")
        end)
        actionButton("Lokasi NPC  •  panduan", function()
            info("Tambahkan koordinat NPC dari map game milikmu sendiri.")
        end)
    elseif name == "SETTING" then
        heading("SETTING")
        info("Pengaturan tampilan antarmuka PROK HUB.")
        actionButton("Ganti aksen RGB", function()
            local colors = {
                Color3.fromRGB(125,255,0), Color3.fromRGB(0,220,255),
                Color3.fromRGB(255,0,160), Color3.fromRGB(255,190,0)
            }
            local current = screen:GetAttribute("AccentIndex") or 1
            current = current % #colors + 1
            screen:SetAttribute("AccentIndex", current)
            dividerV.BackgroundColor3 = colors[current]
            dividerH.BackgroundColor3 = colors[current]
            outerStroke.Color = colors[current]
        end)
        actionButton("Reset posisi panel", function()
            screen.Position = UDim2.fromScale(0.5, 0.5)
        end)
    elseif name == "GRAFIK" then
        heading("GRAFIK • POTATO MODE")
        info("Semakin tinggi level, semakin sederhana tampilan visual lokal.")
        info("Level aktif: " .. (graphicsLevel == 0 and "NORMAL" or tostring(graphicsLevel) .. "/5"))
        actionButton("LEVEL 1 • LOW", function()
            applyGraphicsLevel(1)
            showPage("GRAFIK")
        end)
        actionButton("LEVEL 2 • LOWER", function()
            applyGraphicsLevel(2)
            showPage("GRAFIK")
        end)
        actionButton("LEVEL 3 • POTATO", function()
            applyGraphicsLevel(3)
            showPage("GRAFIK")
        end)
        actionButton("LEVEL 4 • VERY POTATO", function()
            applyGraphicsLevel(4)
            showPage("GRAFIK")
        end)
        actionButton("LEVEL 5 • MAX POTATO", function()
            applyGraphicsLevel(5)
            showPage("GRAFIK")
        end)
        actionButton("RESET • KEMBALIKAN GRAFIK", function()
            restoreGraphics()
            showPage("GRAFIK")
        end)
    elseif name == "PROFIL" then
        heading("PROFIL")
        info("Nama pemain: " .. player.DisplayName .. "  (@" .. player.Name .. ")")
        info("PROK HUB • UI Starter")
        info("Status: LocalScript Roblox Studio")
    end
end

local navItems = {"MENU", "SETTING", "GRAFIK", "PROFIL"}
for i, name in ipairs(navItems) do
    local btn = make("TextButton", {
        Position = UDim2.fromOffset(8, 82 + (i-1)*53),
        Size = UDim2.fromOffset(114, 42),
        Text = name, TextColor3 = Color3.fromRGB(245, 255, 245),
        TextStrokeColor3 = Color3.fromRGB(0, 220, 0), TextStrokeTransparency = 0.25,
        TextScaled = true, Font = Enum.Font.GothamBlack,
        BackgroundTransparency = 1
    }, sidebar)
    btn.MouseButton1Click:Connect(function() showPage(name) end)
end

local minimized = false
local miniButton
local function minimizeUI()
    if minimized then return end
    minimized = true
    screen.Visible = false
    miniButton = make("TextButton", {
        Name = "PROK_Logo", AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 18, 0.5, 0), Size = UDim2.fromOffset(58, 58),
        Text = "P", TextColor3 = Color3.fromRGB(255, 230, 0),
        TextStrokeColor3 = Color3.fromRGB(0, 0, 0), TextStrokeTransparency = 0,
        Font = Enum.Font.FredokaOne, TextScaled = true,
        BackgroundColor3 = Color3.fromRGB(230, 0, 0), BorderSizePixel = 0
    }, gui)
    corner(miniButton, 50)
    stroke(miniButton, Color3.fromRGB(255, 200, 0), 3)
    miniButton.MouseButton1Click:Connect(function()
        miniButton:Destroy()
        miniButton = nil
        minimized = false
        screen.Visible = true
    end)
end
minimize.MouseButton1Click:Connect(minimizeUI)

-- Drag panel dari area judul.
local dragging, dragStart, startPos
title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = screen.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        screen.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

showPage("MENU")
