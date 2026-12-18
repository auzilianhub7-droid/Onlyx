--[[
    Auzilian UI v1.0
    Biblioteca leve de interface para scripts Lua no Roblox.
    Uso:
      local Auzilian = loadstring(game:HttpGet("RAW_URL"))()
      local Window = Auzilian:CreateWindow({Name = "Meu Hub"})
      local Tab = Window:CreateTab("Main")
      Tab:CreateButton({Name = "Aviso", Callback = function() Auzilian:Notify("Olá!") end})
]]

local Auzilian = {}
Auzilian.__index = Auzilian

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local COLORS = {
    Background = Color3.fromRGB(20, 21, 27),
    Panel = Color3.fromRGB(29, 31, 40),
    Element = Color3.fromRGB(39, 42, 53),
    Accent = Color3.fromRGB(125, 92, 255),
    Text = Color3.fromRGB(245, 245, 250),
    Muted = Color3.fromRGB(160, 163, 177),
    Green = Color3.fromRGB(65, 190, 125)
}

local function make(className, props, parent)
    local object = Instance.new(className)
    for key, value in pairs(props or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius or 8)}, parent)
end

local function padding(parent, amount)
    make("UIPadding", {
        PaddingLeft = UDim.new(0, amount),
        PaddingRight = UDim.new(0, amount),
        PaddingTop = UDim.new(0, amount),
        PaddingBottom = UDim.new(0, amount)
    }, parent)
end

local function tween(object, properties, duration)
    TweenService:Create(object, TweenInfo.new(duration or 0.18), properties):Play()
end

function Auzilian:Notify(message, duration)
    duration = duration or 3
    local gui = self.Gui
    if not gui or not gui.Parent then return end

    local note = make("Frame", {
        Name = "Notification",
        Size = UDim2.new(0, 260, 0, 58),
        Position = UDim2.new(1, 280, 1, -78),
        BackgroundColor3 = COLORS.Panel,
        BorderSizePixel = 0
    }, gui)
    corner(note, 9)
    make("Frame", {
        Size = UDim2.new(0, 4, 1, -14),
        Position = UDim2.new(0, 0, 0, 7),
        BackgroundColor3 = COLORS.Accent,
        BorderSizePixel = 0
    }, note)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 14, 0, 0),
        Size = UDim2.new(1, -22, 1, 0),
        Font = Enum.Font.Gotham,
        Text = tostring(message),
        TextColor3 = COLORS.Text,
        TextSize = 13,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left
    }, note)

    tween(note, {Position = UDim2.new(1, -275, 1, -78)})
    task.delay(duration, function()
        if note and note.Parent then
            tween(note, {Position = UDim2.new(1, 280, 1, -78)})
            task.wait(0.2)
            note:Destroy()
        end
    end)
end

function Auzilian:CreateWindow(options)
    options = options or {}
    local player = Players.LocalPlayer
    local parent

    local ok = pcall(function()
        parent = gethui()
    end)
    if not ok or not parent then
        parent = CoreGui
    end

    local old = parent:FindFirstChild("AuzilianUI")
    if old then old:Destroy() end

    local gui = make("ScreenGui", {
        Name = "AuzilianUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    }, parent)

    local main = make("Frame", {
        Name = "Main",
        Size = UDim2.new(0, 540, 0, 370),
        Position = UDim2.new(0.5, -270, 0.5, -185),
        BackgroundColor3 = COLORS.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true
    }, gui)
    corner(main, 12)
    make("UIStroke", {Color = Color3.fromRGB(55, 57, 72), Transparency = 0.25, Thickness = 1}, main)

    local top = make("Frame", {
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundColor3 = COLORS.Panel,
        BorderSizePixel = 0
    }, main)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 16, 0, 0),
        Size = UDim2.new(1, -65, 1, 0),
        Font = Enum.Font.GothamBold,
        Text = tostring(options.Name or "Auzilian Hub"),
        TextColor3 = COLORS.Text,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left
    }, top)

    local close = make("TextButton", {
        Size = UDim2.new(0, 34, 0, 30),
        Position = UDim2.new(1, -42, 0, 9),
        BackgroundColor3 = COLORS.Element,
        Text = "×",
        Font = Enum.Font.GothamBold,
        TextSize = 20,
        TextColor3 = COLORS.Text,
        BorderSizePixel = 0
    }, top)
    corner(close, 7)
    close.MouseButton1Click:Connect(function() gui:Destroy() end)

    local tabsBar = make("ScrollingFrame", {
        Position = UDim2.new(0, 12, 0, 60),
        Size = UDim2.new(0, 125, 1, -72),
        BackgroundColor3 = COLORS.Panel,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        CanvasSize = UDim2.new(0, 0, 0, 0)
    }, main)
    corner(tabsBar, 8)
    padding(tabsBar, 7)
    local tabsLayout = make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, tabsBar)
    tabsLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        tabsBar.CanvasSize = UDim2.new(0, 0, 0, tabsLayout.AbsoluteContentSize.Y + 14)
    end)

    local pages = make("Frame", {
        Position = UDim2.new(0, 148, 0, 60),
        Size = UDim2.new(1, -160, 1, -72),
        BackgroundTransparency = 1
    }, main)

    -- Arrastar a janela pelo cabeçalho.
    local dragging, dragStart, startPosition
    top.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = main.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    local window = {Gui = gui, Main = main, Pages = pages, TabsBar = tabsBar, Tabs = {}, Library = self}
    self.Gui = gui
    self.Window = window
    self:Notify("Auzilian UI carregada", 2)

    function window:CreateTab(tabName)
        local page = make("ScrollingFrame", {
            Name = tostring(tabName),
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            Visible = #self.Tabs == 0,
            CanvasSize = UDim2.new(0, 0, 0, 0)
        }, self.Pages)
        padding(page, 4)
        local layout = make("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, page)
        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 12)
        end)

        local tabButton = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = #self.Tabs == 0 and COLORS.Accent or COLORS.Element,
            Text = tostring(tabName),
            TextColor3 = COLORS.Text,
            Font = Enum.Font.GothamSemibold,
            TextSize = 12,
            BorderSizePixel = 0
        }, self.TabsBar)
        corner(tabButton, 7)

        local tab = {Page = page, Button = tabButton, Library = self.Library}
        table.insert(self.Tabs, tab)

        tabButton.MouseButton1Click:Connect(function()
            for _, other in ipairs(self.Tabs) do
                other.Page.Visible = false
                tween(other.Button, {BackgroundColor3 = COLORS.Element})
            end
            page.Visible = true
            tween(tabButton, {BackgroundColor3 = COLORS.Accent})
        end)

        local function createRow(height)
            local row = make("Frame", {
                Size = UDim2.new(1, -8, 0, height),
                BackgroundColor3 = COLORS.Panel,
                BorderSizePixel = 0
            }, page)
            corner(row, 8)
            return row
        end

        function tab:CreateSection(title)
            local section = make("TextLabel", {
                Size = UDim2.new(1, -8, 0, 25),
                BackgroundTransparency = 1,
                Text = tostring(title),
                TextColor3 = COLORS.Accent,
                Font = Enum.Font.GothamBold,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left
            }, page)
            return section
        end

        function tab:CreateLabel(text)
            local row = createRow(38)
            make("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 12, 0, 0),
                Size = UDim2.new(1, -24, 1, 0),
                Text = tostring(text),
                TextColor3 = COLORS.Muted,
                Font = Enum.Font.Gotham,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left
            }, row)
            return row
        end

        function tab:CreateButton(config)
            config = config or {}
            local row = createRow(42)
            local button = make("TextButton", {
                Position = UDim2.new(0, 7, 0, 6),
                Size = UDim2.new(1, -14, 1, -12),
                BackgroundColor3 = COLORS.Element,
                Text = tostring(config.Name or "Button"),
                TextColor3 = COLORS.Text,
                Font = Enum.Font.GothamSemibold,
                TextSize = 12,
                BorderSizePixel = 0
            }, row)
            corner(button, 6)
            button.MouseButton1Click:Connect(function()
                if config.Callback then
                    local success, err = pcall(config.Callback)
                    if not success then self.Library:Notify("Erro: " .. tostring(err), 4) end
                end
            end)
            return button
        end

        function tab:CreateToggle(config)
            config = config or {}
            local row = createRow(44)
            local state = config.CurrentValue == true
            make("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 12, 0, 0),
                Size = UDim2.new(1, -85, 1, 0),
                Text = tostring(config.Name or "Toggle"),
                TextColor3 = COLORS.Text,
                Font = Enum.Font.Gotham,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left
            }, row)
            local toggle = make("TextButton", {
                Position = UDim2.new(1, -58, 0.5, -11),
                Size = UDim2.new(0, 46, 0, 22),
                BackgroundColor3 = state and COLORS.Green or COLORS.Element,
                Text = state and "ON" or "OFF",
                TextColor3 = COLORS.Text,
                Font = Enum.Font.GothamBold,
                TextSize = 10,
                BorderSizePixel = 0
            }, row)
            corner(toggle, 11)
            local control = {}
            function control:Set(value)
                state = value == true
                toggle.Text = state and "ON" or "OFF"
                tween(toggle, {BackgroundColor3 = state and COLORS.Green or COLORS.Element})
                if config.Callback then config.Callback(state) end
            end
            function control:Get() return state end
            toggle.MouseButton1Click:Connect(function() control:Set(not state) end)
            return control
        end

        function tab:CreateSlider(config)
            config = config or {}
            local min = tonumber(config.Range and config.Range[1]) or 0
            local max = tonumber(config.Range and config.Range[2]) or 100
            if max <= min then max = min + 1 end
            local value = math.clamp(tonumber(config.CurrentValue) or min, min, max)
            local row = createRow(58)
            local label = make("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 12, 0, 4),
                Size = UDim2.new(1, -24, 0, 20),
                Text = tostring(config.Name or "Slider") .. ": " .. tostring(value),
                TextColor3 = COLORS.Text,
                Font = Enum.Font.Gotham,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left
            }, row)
            local bar = make("Frame", {
                Position = UDim2.new(0, 12, 0, 34),
                Size = UDim2.new(1, -24, 0, 8),
                BackgroundColor3 = COLORS.Element,
                BorderSizePixel = 0
            }, row)
            corner(bar, 5)
            local fill = make("Frame", {
                Size = UDim2.new((value - min) / (max - min), 0, 1, 0),
                BackgroundColor3 = COLORS.Accent,
                BorderSizePixel = 0
            }, bar)
            corner(fill, 5)
            local control = {}
            function control:Set(newValue)
                value = math.clamp(tonumber(newValue) or min, min, max)
                label.Text = tostring(config.Name or "Slider") .. ": " .. tostring(math.floor(value))
                tween(fill, {Size = UDim2.new((value - min) / (max - min), 0, 1, 0)})
                if config.Callback then config.Callback(value) end
            end
            function control:Get() return value end
            local function update(input)
                local percent = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
                control:Set(min + (max - min) * percent)
            end
            local sliding = false
            bar.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    sliding = true
                    update(input)
                end
            end)
            UserInputService.InputChanged:Connect(function(input)
                if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then update(input) end
            end)
            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then sliding = false end
            end)
            return control
        end

        function tab:CreateInput(config)
            config = config or {}
            local row = createRow(44)
            local box = make("TextBox", {
                Position = UDim2.new(0, 7, 0, 6),
                Size = UDim2.new(1, -14, 1, -12),
                BackgroundColor3 = COLORS.Element,
                Text = tostring(config.Default or ""),
                PlaceholderText = tostring(config.PlaceholderText or config.Name or "Digite aqui..."),
                TextColor3 = COLORS.Text,
                PlaceholderColor3 = COLORS.Muted,
                Font = Enum.Font.Gotham,
                TextSize = 12,
                ClearTextOnFocus = false,
                BorderSizePixel = 0
            }, row)
            corner(box, 6)
            box.FocusLost:Connect(function(enterPressed)
                if config.Callback then config.Callback(box.Text, enterPressed) end
            end)
            return box
        end

        return tab
    end

    return window
end

return setmetatable(Auzilian, Auzilian)
