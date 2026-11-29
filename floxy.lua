
--========================================
-- FLOXY TRAIT FARMER
-- AUTO BUY + STANDSTILL
--========================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local PPS = game:GetService("ProximityPromptService")

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

local autoBuy = false
local standstill = false

local GREEN = Color3.fromRGB(35, 155, 75)
local DARK_GREEN = Color3.fromRGB(20, 85, 45)
local WHITE = Color3.fromRGB(245, 245, 245)

-- CLEAN OLD GUI
local old = pg:FindFirstChild("FloxyTraitFarmer")
if old then old:Destroy() end

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "FloxyTraitFarmer"
gui.ResetOnSpawn = false
gui.DisplayOrder = 50
gui.Parent = pg

local frame = Instance.new("Frame")
frame.Name = "Main"
frame.Size = UDim2.fromOffset(240, 165)
frame.Position = UDim2.new(0.5, -120, 0.35, 0)
frame.BackgroundColor3 = Color3.fromRGB(12, 18, 15)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = gui

Instance.new("UICorner", frame).CornerRadius =
    UDim.new(0, 12)

local stroke = Instance.new("UIStroke")
stroke.Color = GREEN
stroke.Thickness = 1.5
stroke.Parent = frame

-- TITLE
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 28)
title.Position = UDim2.fromOffset(10, 7)
title.BackgroundTransparency = 1
title.Text = "floxy trait farmer"
title.TextColor3 = WHITE
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.Parent = frame

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -20, 0, 16)
subtitle.Position = UDim2.fromOffset(10, 34)
subtitle.BackgroundTransparency = 1
subtitle.Text = "RightShift hide/show"
subtitle.TextColor3 = Color3.fromRGB(140, 165, 145)
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 10
subtitle.Parent = frame

-- BUTTON CREATOR
local function makeButton(name, y)
    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.Size = UDim2.new(1, -32, 0, 38)
    btn.Position = UDim2.fromOffset(16, y)
    btn.BackgroundColor3 = DARK_GREEN
    btn.Text = name .. ": OFF"
    btn.TextColor3 = WHITE
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.AutoButtonColor = true
    btn.Parent = frame

    Instance.new("UICorner", btn).CornerRadius =
        UDim.new(0, 8)

    local outline = Instance.new("UIStroke")
    outline.Color = GREEN
    outline.Transparency = 0.5
    outline.Parent = btn

    return btn
end

local autoBtn = makeButton("Auto Buy", 61)
local standBtn = makeButton("Standstill", 111)

local function refresh()
    autoBtn.Text = "Auto Buy: " ..
        (autoBuy and "ON" or "OFF")

    standBtn.Text = "Standstill: " ..
        (standstill and "ON" or "OFF")

    autoBtn.BackgroundColor3 =
        autoBuy and GREEN or DARK_GREEN

    standBtn.BackgroundColor3 =
        standstill and GREEN or DARK_GREEN
end

--========================================
-- AUTO BUY
--========================================

local function isBuyPrompt(prompt)
    if not prompt or not prompt.Parent then
        return false
    end

    local action = prompt.ActionText:lower()
    return action == "buy" or action == "purchase"
end

PPS.PromptShown:Connect(function(prompt)
    if not autoBuy then return end
    if not isBuyPrompt(prompt) then return end

    if typeof(fireproximityprompt) == "function" then
        pcall(function()
            fireproximityprompt(prompt)
        end)
    else
        task.spawn(function()
            pcall(function()
                prompt:InputHoldBegin()
                task.wait(prompt.HoldDuration)
                prompt:InputHoldEnd()
            end)
        end)
    end
end)

autoBtn.Activated:Connect(function()
    autoBuy = not autoBuy
    refresh()
end)

--========================================
-- STANDSTILL
--========================================

local function applyStandstill(on)
    local character = player.Character
    if not character then return end

    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    root.Anchored = on == true
end

standBtn.Activated:Connect(function()
    standstill = not standstill
    applyStandstill(standstill)
    refresh()
end)

-- KEEP ANCHORED
task.spawn(function()
    while gui.Parent do
        if standstill then
            applyStandstill(true)
        end
        task.wait(0.35)
    end
end)

-- RESPAWN SUPPORT
player.CharacterAdded:Connect(function()
    task.wait(0.5)
    if standstill then
        applyStandstill(true)
    end
end)

--========================================
-- RIGHT SHIFT HIDE / SHOW
--========================================

UIS.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.KeyCode == Enum.KeyCode.RightShift then
        frame.Visible = not frame.Visible
    end
end)

--========================================
-- MOBILE + PC DRAGGING
--========================================

local dragging = false
local dragStart
local startPos

frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPos = frame.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart

        frame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

refresh()

print("[FLOXY] Trait Farmer loaded")
