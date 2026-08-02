-- سكربت ESP متقدم ومحسن الأداء | ♕المطور عمر♕
-- الإصدار 2.2 | تلوين الجسم بالبنفسجي الشفاف + إطار أبيض شفاف (أداء محسن)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "ESP_Advanced"
gui.Parent = player.PlayerGui
gui.ResetOnSpawn = false

-- ================== الزر الجانبي (قابل للتحريك) ==================
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 55, 0, 55)
toggleBtn.Position = UDim2.new(0.95, -65, 0.5, -27)
toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 200)
toggleBtn.BorderSizePixel = 2
toggleBtn.BorderColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 16
toggleBtn.Text = "ESP"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Parent = gui
toggleBtn.Active = true
toggleBtn.Draggable = true

local devToggle = Instance.new("TextLabel")
devToggle.Size = UDim2.new(1, 0, 0, 20)
devToggle.Position = UDim2.new(0, 0, 0.7, 0)
devToggle.BackgroundTransparency = 1
devToggle.Font = Enum.Font.GothamBold
devToggle.Text = "♕عمر♕"
devToggle.TextColor3 = Color3.fromRGB(255, 215, 0)
devToggle.TextSize = 14
devToggle.Parent = toggleBtn

-- ================== الواجهة الرئيسية ==================
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 350, 0, 300)
frame.Position = UDim2.new(0.5, -175, 0.5, -150)
frame.BackgroundColor3 = Color3.fromRGB(0, 20, 40)
frame.BackgroundTransparency = 0.15
frame.BorderSizePixel = 2
frame.BorderColor3 = Color3.fromRGB(0, 150, 200)
frame.Active = true
frame.Draggable = true
frame.Visible = false
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 35)
title.Position = UDim2.new(0, 0, 0, 2)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.Text = "🔍 ESP Advanced"
title.TextColor3 = Color3.fromRGB(0, 200, 255)
title.TextSize = 22
title.Parent = frame

local devCorner = Instance.new("TextLabel")
devCorner.Size = UDim2.new(0.5, 0, 0, 25)
devCorner.Position = UDim2.new(0.5, 0, 0, 2)
devCorner.BackgroundTransparency = 1
devCorner.Font = Enum.Font.GothamBold
devCorner.Text = "♕المطور عمر♕"
devCorner.TextColor3 = Color3.fromRGB(255, 215, 0)
devCorner.TextSize = 16
devCorner.TextXAlignment = Enum.TextXAlignment.Right
devCorner.Parent = frame

local madeByLabel = Instance.new("TextLabel")
madeByLabel.Size = UDim2.new(1, 0, 0, 25)
madeByLabel.Position = UDim2.new(0, 0, 0.9, 0)
madeByLabel.BackgroundTransparency = 1
madeByLabel.Font = Enum.Font.GothamBold
madeByLabel.Text = "صنع بواسطة ♕عمر♕"
madeByLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
madeByLabel.TextSize = 16
madeByLabel.TextXAlignment = Enum.TextXAlignment.Left
madeByLabel.Parent = frame

-- أزرار التبويب
local tabs = {"ESP", "إعدادات", "معلومات"}
local tabButtons = {}
local currentTab = "ESP"

local contentFrame = Instance.new("Frame")
contentFrame.Size = UDim2.new(0.9, 0, 0.65, 0)
contentFrame.Position = UDim2.new(0.05, 0, 0.28, 0)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = frame

for i, tabName in ipairs(tabs) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.3, 0, 0, 25)
    btn.Position = UDim2.new(0.05 + (i-1) * 0.32, 0, 0.15, 0)
    btn.BackgroundColor3 = Color3.fromRGB(30, 50, 70)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    btn.Text = tabName
    btn.Parent = frame
    tabButtons[tabName] = btn
    
    btn.MouseButton1Click:Connect(function()
        currentTab = tabName
        for _, b in pairs(tabButtons) do
            b.BackgroundColor3 = Color3.fromRGB(30, 50, 70)
        end
        btn.BackgroundColor3 = Color3.fromRGB(0, 100, 150)
        updateContent(tabName)
    end)
end

-- ================== متغيرات التحكم ==================
local espEnabled = true
local showDistance = true
local showHealth = false
local espColor = Color3.fromRGB(128, 0, 255)
local outlineColor = Color3.fromRGB(255, 255, 255)
local espTransparency = 0.3

local frameColors = {
    Color3.fromRGB(0, 20, 40),
    Color3.fromRGB(180, 0, 0),
    Color3.fromRGB(0, 150, 0),
    Color3.fromRGB(0, 0, 180),
    Color3.fromRGB(180, 180, 0),
    Color3.fromRGB(128, 0, 180),
    Color3.fromRGB(0, 180, 180),
    Color3.fromRGB(180, 128, 0),
}
local frameColorIndex = 1

-- ================== نظام إدارة ESP ==================
local espObjects = {}

local function removeESP(plr)
    if espObjects[plr] then
        pcall(function()
            if espObjects[plr].innerBox then espObjects[plr].innerBox:Destroy() end
            if espObjects[plr].outerBox then espObjects[plr].outerBox:Destroy() end
            if espObjects[plr].highlight then espObjects[plr].highlight:Destroy() end
        end)
        espObjects[plr] = nil
    end
end

local function createESP(plr)
    if plr == player then return end
    removeESP(plr)

    local char = plr.Character
    if not char then return end
    local root = char:WaitForChild("HumanoidRootPart", 3)
    if not root then return end

    local innerBox = Instance.new("BoxHandleAdornment")
    innerBox.Size = Vector3.new(3.5, 5.5, 1.5)
    innerBox.CFrame = root.CFrame
    innerBox.Color3 = espColor
    innerBox.Transparency = espTransparency
    innerBox.AlwaysOnTop = true
    innerBox.ZIndex = 2
    innerBox.Parent = root

    local outerBox = Instance.new("BoxHandleAdornment")
    outerBox.Size = Vector3.new(4, 6, 2)
    outerBox.CFrame = root.CFrame
    outerBox.Color3 = outlineColor
    outerBox.Transparency = 0.4
    outerBox.AlwaysOnTop = true
    outerBox.ZIndex = 1
    outerBox.Parent = root

    local highlight = Instance.new("Highlight")
    highlight.Parent = char
    highlight.Enabled = espEnabled
    highlight.FillColor = espColor
    highlight.FillTransparency = espTransparency
    highlight.OutlineColor = outlineColor
    highlight.OutlineTransparency = 0.3

    espObjects[plr] = {
        innerBox = innerBox,
        outerBox = outerBox,
        highlight = highlight,
        root = root
    }
end

-- ================== ربط الأحداث المباشرة ==================
local function setupPlayer(plr)
    if plr == player then return end
    
    if plr.Character then
        createESP(plr)
    end
    
    plr.CharacterAdded:Connect(function()
        task.wait(0.5)
        if espEnabled then
            createESP(plr)
        end
    end)
    
    plr.CharacterRemoving:Connect(function()
        removeESP(plr)
    end)
end

for _, plr in ipairs(Players:GetPlayers()) do
    setupPlayer(plr)
end

Players.PlayerAdded:Connect(setupPlayer)
Players.PlayerRemoving:Connect(removeESP)

-- ================== تحديث الحركة بمعدل FPS اللعبة ==================
RunService.RenderStepped:Connect(function()
    for plr, data in pairs(espObjects) do
        if data.root and data.root.Parent then
            data.innerBox.CFrame = data.root.CFrame
            data.outerBox.CFrame = data.root.CFrame
            data.innerBox.Visible = espEnabled
            data.outerBox.Visible = espEnabled
            if data.highlight then
                data.highlight.Enabled = espEnabled
            end
        else
            removeESP(plr)
        end
    end
end)

-- ================== تحديث المحتوى حسب التبويب ==================
function updateContent(tab)
    for _, child in ipairs(contentFrame:GetChildren()) do
        child:Destroy()
    end

    if tab == "ESP" then
        local btnToggle = Instance.new("TextButton")
        btnToggle.Size = UDim2.new(0.8, 0, 0, 40)
        btnToggle.Position = UDim2.new(0.1, 0, 0.1, 0)
        btnToggle.BackgroundColor3 = espEnabled and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(150, 0, 0)
        btnToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
        btnToggle.Font = Enum.Font.GothamBold
        btnToggle.TextSize = 18
        btnToggle.Text = espEnabled and "✅ ESP مفعّل" or "❌ ESP معطّل"
        btnToggle.Parent = contentFrame
        
        btnToggle.MouseButton1Click:Connect(function()
            espEnabled = not espEnabled
            btnToggle.Text = espEnabled and "✅ ESP مفعّل" or "❌ ESP معطّل"
            btnToggle.BackgroundColor3 = espEnabled and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(150, 0, 0)
        end)

    elseif tab == "إعدادات" then
        local colorFrameBtn = Instance.new("TextButton")
        colorFrameBtn.Size = UDim2.new(0.8, 0, 0, 35)
        colorFrameBtn.Position = UDim2.new(0.1, 0, 0.2, 0)
        colorFrameBtn.BackgroundColor3 = Color3.fromRGB(100, 50, 150)
        colorFrameBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        colorFrameBtn.Font = Enum.Font.Gotham
        colorFrameBtn.TextSize = 16
        colorFrameBtn.Text = "🎨 تغيير لون الواجهة"
        colorFrameBtn.Parent = contentFrame
        
        colorFrameBtn.MouseButton1Click:Connect(function()
            frameColorIndex = frameColorIndex % #frameColors + 1
            frame.BackgroundColor3 = frameColors[frameColorIndex]
            colorFrameBtn.BackgroundColor3 = frameColors[frameColorIndex]
        end)

    elseif tab == "معلومات" then
        local info = Instance.new("TextLabel")
        info.Size = UDim2.new(0.9, 0, 0.8, 0)
        info.Position = UDim2.new(0.05, 0, 0.05, 0)
        info.BackgroundTransparency = 1
        info.Font = Enum.Font.Gotham
        info.Text = "🔍 ESP Advanced\n♕المطور عمر♕\n\nالإصدار: 2.2 (سلس وسريع)\n\nميزات:\n- تلوين الجسم بالبنفسجي الشفاف\n- إطار أبيض شفاف حول الجسم\n- أداء عالي بدون تقطيع (Smooth 60 FPS)\n- زر تغيير لون الواجهة\n\nصنع بواسطة ♕عمر♕"
        info.TextColor3 = Color3.fromRGB(255, 255, 255)
        info.TextSize = 14
        info.TextXAlignment = Enum.TextXAlignment.Left
        info.Parent = contentFrame
    end
end

-- ================== التحكم بالزر الجانبي ==================
local isOpen = false
toggleBtn.MouseButton1Click:Connect(function()
    isOpen = not isOpen
    frame.Visible = isOpen
    toggleBtn.Text = isOpen and "✕" or "ESP"
    if isOpen then
        updateContent(currentTab)
        tabButtons[currentTab].BackgroundColor3 = Color3.fromRGB(0, 100, 150)
    end
end)

-- تعيين التبويب الافتراضي
tabButtons["ESP"].BackgroundColor3 = Color3.fromRGB(0, 100, 150)
updateContent("ESP")

print("✅ ESP Advanced v2.2 تم التشغيل بنجاح | ♕المطور عمر♕")
