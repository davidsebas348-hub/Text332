-- ======================
-- TRACERS Trigger (Trap) con toggle
-- ======================

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Toggle global
if _G.TriggerTracerActive == nil then
    _G.TriggerTracerActive = false
end

-- Si ya estaba activo → desactivar
if _G.TriggerTracerActive then
    _G.TriggerTracerActive = false
    
    if _G._TriggerTracers then
        for _, line in pairs(_G._TriggerTracers) do
            if line then
                line:Remove()
            end
        end
        _G._TriggerTracers = nil
    end

    if _G._TriggerTracerConnection then
        _G._TriggerTracerConnection:Disconnect()
        _G._TriggerTracerConnection = nil
    end

    print("❌ TRACERS Trigger desactivado")
    return
end

-- Activar
_G.TriggerTracerActive = true
print("✅ TRACERS Trigger activado")
_G._TriggerTracers = {}

-- Crear Drawing Line
local function createTracer(part)
    if _G._TriggerTracers[part] then return end
    if not part:IsA("BasePart") then return end

    local line = Drawing.new("Line")
    line.Color = Color3.fromRGB(255, 0, 0)
    line.Thickness = 2
    line.Transparency = 1
    line.Visible = true

    _G._TriggerTracers[part] = line
end

-- Detectar triggers
local function processPart(obj)
    if obj:IsA("Part")
    and obj.Name == "Trigger"
    and obj.Parent
    and obj.Parent.Name == "Trap" then
        createTracer(obj)
    end
end

-- Inicializar existentes
for _, obj in pairs(Workspace:GetDescendants()) do
    processPart(obj)
end

-- Actualizar cada frame
_G._TriggerTracerConnection = RunService.RenderStepped:Connect(function()
    if not _G.TriggerTracerActive then return end

    local screenSize = Camera.ViewportSize
    local startPoint = Vector2.new(screenSize.X / 2, 0) -- centro superior

    for part, line in pairs(_G._TriggerTracers) do
        if part and part.Parent then
            local pos, onScreen = Camera:WorldToViewportPoint(part.Position)

            if onScreen then
                line.From = startPoint
                line.To = Vector2.new(pos.X, pos.Y)
                line.Visible = true
            else
                line.Visible = false
            end
        else
            line:Remove()
            _G._TriggerTracers[part] = nil
        end
    end
end)

-- Detectar nuevos triggers
Workspace.DescendantAdded:Connect(function(obj)
    if _G.TriggerTracerActive then
        processPart(obj)
    end
end)
