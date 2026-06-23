-- ==========================================================
-- 💎 NAGI-HUB SUPREME V13: NO-CLICK REMOTE MACRO 💎
-- ==========================================================
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

if getgenv().NagiHubExecuted then return end
getgenv().NagiHubExecuted = true

getgenv().Nagi = {
    Recording = false,
    Playing = false,
    SavedRemotes = {}, -- Сюда будем сохранять перехваченные пакеты
    LoopSpeed = 0.5 -- Скорость спавна (в секундах)
}

-- ==========================================================
-- 🛡️ ПЕРЕХВАТЧИК ПАКЕТОВ (REMOTE SPY ENGINE)
-- ==========================================================
local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    local args = {...}
    
    -- Если включена запись и сигнал отправляет сама игра (не наш эксплойт)
    if getgenv().Nagi.Recording and not checkcaller() then
        -- Ловим только отправку данных на сервер
        if method == "FireServer" or method == "InvokeServer" then
            -- Игнорируем частые мусорные ремоуты (например, шаги или движение камеры)
            local remoteName = self.Name:lower()
            if not remoteName:find("mouse") and not remoteName:find("move") and not remoteName:find("camera") then
                table.insert(getgenv().Nagi.SavedRemotes, {
                    Remote = self,
                    Method = method,
                    Args = args
                })
            end
        end
    end
    
    return oldNamecall(self, ...)
end)

-- ==========================================================
-- 🎨 МИНИ-ИНТЕРФЕЙС
-- ==========================================================
local UI = Instance.new("ScreenGui", CoreGui)
UI.Name = "NagiRemoteHub"

local function ShowToast(text)
    local toast = Instance.new("TextLabel", UI)
    toast.Size = UDim2.new(0, 250, 0, 40)
    toast.Position = UDim2.new(0.5, -125, 0.1, 0)
    toast.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    toast.TextColor3 = Color3.new(1, 1, 1)
    toast.Text = text
    toast.Font = Enum.Font.GothamBold
    toast.TextSize = 14
    Instance.new("UICorner", toast).CornerRadius = UDim.new(0, 8)
    
    task.spawn(function()
        task.wait(2)
        toast:Destroy()
    end)
end

local MainFrame = Instance.new("Frame", UI)
MainFrame.Size = UDim2.new(0, 260, 0, 320)
MainFrame.Position = UDim2.new(0.6, 0, 0.3, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
MainFrame.Active = true
MainFrame.Draggable = true
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)
Instance.new("UIStroke", MainFrame).Color = Color3.fromRGB(0, 255, 150)

local Layout = Instance.new("UIListLayout", MainFrame)
Layout.Padding = UDim.new(0, 10)
Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center

local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundTransparency = 1
Title.Text = "NAGI REMOTE MACRO"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 16

-- ==========================================================
-- 🔘 КНОПКИ УПРАВЛЕНИЯ
-- ==========================================================
local function CreateButton(name, color, callback)
    local Btn = Instance.new("TextButton", MainFrame)
    Btn.Size = UDim2.new(0.9, 0, 0, 45)
    Btn.BackgroundColor3 = color
    Btn.Text = name
    Btn.TextColor3 = Color3.new(1, 1, 1)
    Btn.Font = Enum.Font.GothamBold
    Btn.TextSize = 14
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 8)
    Btn.MouseButton1Click:Connect(callback)
    return Btn
end

local RecBtn = CreateButton("🔴 НАЧАТЬ ЗАПИСЬ", Color3.fromRGB(80, 20, 20), function()
    getgenv().Nagi.Recording = not getgenv().Nagi.Recording
    if getgenv().Nagi.Recording then
        getgenv().Nagi.SavedRemotes = {} -- Очищаем старые записи
        ShowToast("⏺ Запись! Поставь 1 юнита СЕЙЧАС")
    else
        ShowToast("✅ Запись остановлена. Поймано: " .. #getgenv().Nagi.SavedRemotes)
    end
end)

local PlayBtn = CreateButton("▶ ВОСПРОИЗВЕСТИ", Color3.fromRGB(20, 80, 20), function()
    if #getgenv().Nagi.SavedRemotes == 0 then
        ShowToast("❌ Ошибка: Сначала запиши установку!")
        return
    end
    getgenv().Nagi.Playing = not getgenv().Nagi.Playing
    if getgenv().Nagi.Playing then
        ShowToast("🚀 Авто-установка запущена!")
    else
        ShowToast("⏸ Остановлено")
    end
end)

CreateButton("🗑 ОЧИСТИТЬ ПАМЯТЬ", Color3.fromRGB(60, 60, 70), function()
    getgenv().Nagi.Recording = false
    getgenv().Nagi.Playing = false
    getgenv().Nagi.SavedRemotes = {}
    ShowToast("🧹 Память очищена")
end)

-- ==========================================================
-- ⚙️ ЦИКЛ АВТО-УСТАНОВКИ (В ОБХОД МЫШИ)
-- ==========================================================
task.spawn(function()
    while true do
        task.wait(getgenv().Nagi.LoopSpeed)
        
        if getgenv().Nagi.Playing and #getgenv().Nagi.SavedRemotes > 0 then
            for _, data in ipairs(getgenv().Nagi.SavedRemotes) do
                if not getgenv().Nagi.Playing then break end
                
                -- Отправляем тот самый пакет напрямую на сервер
                pcall(function()
                    if data.Method == "FireServer" then
                        data.Remote:FireServer(unpack(data.Args))
                    elseif data.Method == "InvokeServer" then
                        -- InvokeServer ждет ответа от сервера, оборачиваем в task.spawn чтобы не зависало
                        task.spawn(function()
                            data.Remote:InvokeServer(unpack(data.Args))
                        end)
                    end
                end)
            end
        end
    end
end)
