-- Prueba del modo 3D de Yin Yang (prototipo, 20/12)
-- Pasa la ventana de Yin Yang que tengas abierta a un panel 3D delante de la camara.
-- Arriba aparece un cartel con los toques que recibe la ventana y un boton para volver a 2D.
local G = (getgenv and getgenv()) or _G
local RS = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

if G.YY3D_Off then pcall(G.YY3D_Off) end

-- buscar la ventana de Yin Yang: ScreenGui con un hijo "Main" que tenga "BackgroundArt" adentro
local function findWindow()
    local roots = {}
    if gethui then table.insert(roots, gethui()) end
    table.insert(roots, game:GetService("CoreGui"))
    table.insert(roots, game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui"))
    for _, root in ipairs(roots) do
        local ok, list = pcall(function() return root:GetDescendants() end)
        if ok then
            for _, sg in ipairs(list) do
                if sg:IsA("ScreenGui") then
                    local main = sg:FindFirstChild("Main")
                    if main and main:IsA("GuiObject") and main:FindFirstChild("BackgroundArt", true) then
                        return sg, main
                    end
                end
            end
        end
    end
end

local sg, main = findWindow()
if not sg then
    warn("[YY 3D] No encontre la ventana de Yin Yang. Ejecuta Yin Yang primero.")
    return
end

local PPS = 100
local w, h = main.AbsoluteSize.X, main.AbsoluteSize.Y
local part = Instance.new("Part")
part.Name = "YY3DPanel"
part.Anchored = true
part.CanCollide = false
part.CanQuery = false
part.CanTouch = false
part.CastShadow = false
part.Transparency = 1
part.Size = Vector3.new(w / PPS, h / PPS, 0.05)
part.Parent = workspace.CurrentCamera

local surf = Instance.new("SurfaceGui")
surf.Name = "YY3D"
surf.Adornee = part
surf.Face = Enum.NormalId.Back
surf.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
surf.PixelsPerStud = PPS
surf.AlwaysOnTop = true
surf.LightInfluence = 0
surf.ZIndexBehavior = sg.ZIndexBehavior
surf.ResetOnSpawn = false
surf.Parent = sg.Parent

local oldPos = main.Position
main.Position = UDim2.fromScale(0.5, 0.5)
main.Parent = surf

local conn = RS.RenderStepped:Connect(function()
    local cam = workspace.CurrentCamera
    if not cam then return end
    if part.Parent ~= cam then part.Parent = cam end
    local d = part.Size.Y * cam.ViewportSize.Y / (h * 2 * math.tan(math.rad(cam.FieldOfView / 2)))
    local mp = UIS:GetMouseLocation()
    local vp = cam.ViewportSize
    local tx = math.clamp((mp.X / vp.X - 0.5) * 2, -1, 1)
    local ty = math.clamp((mp.Y / vp.Y - 0.5) * 2, -1, 1)
    part.CFrame = cam.CFrame * CFrame.new(0, 0, -d) * CFrame.Angles(math.rad(-ty * 6), math.rad(-tx * 8), 0)
end)

-- cartel de prueba (2D) con el contador de toques y el boton de volver
local hud = Instance.new("ScreenGui")
hud.Name = "YY3DTest"
hud.ResetOnSpawn = false
hud.DisplayOrder = 999
hud.Parent = sg.Parent
local lbl = Instance.new("TextLabel")
lbl.Size = UDim2.fromOffset(260, 30)
lbl.Position = UDim2.new(0.5, -170, 0, 4)
lbl.BackgroundColor3 = Color3.new(0, 0, 0)
lbl.BackgroundTransparency = 0.3
lbl.TextColor3 = Color3.new(1, 1, 1)
lbl.TextScaled = true
lbl.Text = "PRUEBA 3D: toques recibidos 0"
lbl.Parent = hud
local back = Instance.new("TextButton")
back.Size = UDim2.fromOffset(80, 30)
back.Position = UDim2.new(0.5, 94, 0, 4)
back.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
back.TextColor3 = Color3.new(1, 1, 1)
back.TextScaled = true
back.Text = "Volver 2D"
back.Parent = hud

local hits = 0
local hitConns = {}
for _, o in ipairs(main:GetDescendants()) do
    if o:IsA("GuiButton") then
        table.insert(hitConns, o.Activated:Connect(function()
            hits = hits + 1
            lbl.Text = "PRUEBA 3D: toques recibidos " .. hits .. " (" .. o.Name .. ")"
        end))
    end
end

G.YY3D_Off = function()
    pcall(function() conn:Disconnect() end)
    for _, c in ipairs(hitConns) do pcall(function() c:Disconnect() end) end
    pcall(function()
        main.Parent = sg
        main.Position = oldPos
    end)
    pcall(function() surf:Destroy() end)
    pcall(function() part:Destroy() end)
    pcall(function() hud:Destroy() end)
    G.YY3D_Off = nil
end
back.Activated:Connect(function() G.YY3D_Off() end)
print("[YY 3D] Modo 3D activado. Toca 'Volver 2D' para salir.")
