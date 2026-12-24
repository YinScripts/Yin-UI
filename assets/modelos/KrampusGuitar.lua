-- Krampus Rockin' Stride (Evade, Navidad 2026): guitarra extraída del juego con sus texturas y efectos.
-- Creador del emote en Evade: WizardMaster29. Pensado para el ejecutor (crea las mallas por ID).
--
--   local K = loadstring(...)()
--   local modelo = K.Build()              -- la guitarra suelta (Model, pieza raíz "Handle")
--   local quitar = K.Attach(personaje)    -- la cuelga del brazo izquierdo R6 y prende los efectos; quitar() la saca
--
-- Animación R6: rbxassetid://111570274714712 · Canciones: 126689739383509 (Molten Wrath) y 1837657244 (Blowback)

local AssetService = game:GetService("AssetService")
local K = {}

local function NS(t) local k = {} for i, v in ipairs(t) do k[i] = NumberSequenceKeypoint.new(v[1], v[2], v[3]) end return NumberSequence.new(k) end
local function CS(t) local k = {} for i, v in ipairs(t) do k[i] = ColorSequenceKeypoint.new(v[1], Color3.fromRGB(v[2], v[3], v[4])) end return ColorSequence.new(k) end

-- nombre, malla, tamaño, centro respecto del Handle, mapas (color, normal, metal, rugosidad)
K.Parts = {
    { "Bottom", 132302209575305, Vector3.new(1.92598, 2.66107, 0.389006), Vector3.new(-0.0441588, -1.2974, -0.00201416), 98774750489520, 93984458851079, 87324382067366, 110598997595040 }, -- cuerpo con cuernos
    { "NurbsPath", 128234316089836, Vector3.new(2.02379, 5.25103, 0.513351), Vector3.new(-0.074172, -0.0337315, 0.0554962), 86010983057880, nil, nil, 79923120654860 },                      -- luces navideñas
    { "Top", 134522712030666, Vector3.new(0.548218, 4.78352, 0.284031), Vector3.new(-0.0375211, 0.428793, 0.00151062), 107019965855159, 125106288450649, 78736972770608, 127114705614371 },   -- mástil y pala
}
K.GripC0 = CFrame.new(0.0410614, -0.997284, 0.139328, 0, 0, 1, 1, 0, 0, 0, 1, 0) -- Left Arm -> Handle
K.GripC1 = CFrame.new(0, 1, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
K.FxOffset = CFrame.new(-0.0128021, -2.7934, -0.407959)                          -- HumanoidRootPart -> efectos (a los pies)

-- clase, nombre, adjuntos del Beam, propiedades (copiadas tal cual del juego)
local FX = {
  {"Beam","HologramBeam",{2,1},{Texture="rbxassetid://12781806168",TextureMode=Enum.TextureMode.Stretch,TextureLength=1,TextureSpeed=2,Width0=2,Width1=2,CurveSize0=3.75093,CurveSize1=-3.75093,Segments=10,FaceCamera=false,Color=CS{{0,255,15,47},{1,255,15,47}},Transparency=NS{{0,0.4,0},{1,0.4,0}},LightEmission=0,LightInfluence=0,Brightness=5,ZOffset=0.3}},
  {"Beam","HologramBeamDetail",{2,1},{Texture="rbxassetid://12781780964",TextureMode=Enum.TextureMode.Stretch,TextureLength=2,TextureSpeed=-3.5,Width0=2.2,Width1=2.2,CurveSize0=-3.75093,CurveSize1=3.75093,Segments=10,FaceCamera=false,Color=CS{{0,225,5,20},{1,225,5,20}},Transparency=NS{{0,0.4,0},{1,0.4,0}},LightEmission=0,LightInfluence=0,Brightness=0.1,ZOffset=-0.2}},
  {"Beam","HologramBeamDetail",{1,2},{Texture="rbxassetid://12781780964",TextureMode=Enum.TextureMode.Stretch,TextureLength=2,TextureSpeed=-3.5,Width0=2.2,Width1=2.2,CurveSize0=3.75093,CurveSize1=-3.75093,Segments=10,FaceCamera=false,Color=CS{{0,225,5,20},{1,225,5,20}},Transparency=NS{{0,0.4,0},{1,0.4,0}},LightEmission=0,LightInfluence=0,Brightness=0.1,ZOffset=-0.2}},
  {"Beam","HologramBeam",{1,2},{Texture="rbxassetid://12781806168",TextureMode=Enum.TextureMode.Stretch,TextureLength=1,TextureSpeed=2,Width0=2,Width1=2,CurveSize0=-3.75093,CurveSize1=3.75093,Segments=10,FaceCamera=false,Color=CS{{0,255,15,47},{1,255,15,47}},Transparency=NS{{0,0.4,0},{1,0.4,0}},LightEmission=0,LightInfluence=0,Brightness=5,ZOffset=0.3}},
  {"Beam","HologramBeamDetail",{2,1},{Texture="rbxassetid://1263079249",TextureMode=Enum.TextureMode.Stretch,TextureLength=1,TextureSpeed=-1.5,Width0=0.8,Width1=0.8,CurveSize0=-3.75093,CurveSize1=3.75093,Segments=10,FaceCamera=false,Color=CS{{0,255,1,18},{1,255,1,18}},Transparency=NS{{0,0.45,0},{1,0.45,0}},LightEmission=0,LightInfluence=0,Brightness=2,ZOffset=0}},
  {"Beam","HologramBeamDetail",{1,2},{Texture="rbxassetid://1263079249",TextureMode=Enum.TextureMode.Stretch,TextureLength=1,TextureSpeed=-1.5,Width0=0.8,Width1=0.8,CurveSize0=3.75093,CurveSize1=-3.75093,Segments=10,FaceCamera=false,Color=CS{{0,255,1,18},{1,255,1,18}},Transparency=NS{{0,0.45,0},{1,0.45,0}},LightEmission=0,LightInfluence=0,Brightness=2,ZOffset=0}},
  {"ParticleEmitter","Smoke",nil,{Texture="rbxassetid://13052525496",Rate=10,Lifetime=NumberRange.new(1.5,2),Speed=NumberRange.new(0.9,1.5),Size=NS{{0,1.2,0.24},{1,0.84,0.24}},Transparency=NS{{0,1,0},{0.39863,0,0},{0.6,0,0},{1,1,0}},Color=CS{{0,255,0,0},{0.456268,249,0,0},{0.584548,28,0,0},{1,21,0,0}},LightEmission=0.5,LightInfluence=0,Brightness=4,ZOffset=0,Rotation=NumberRange.new(-70,70),RotSpeed=NumberRange.new(-10,10),Acceleration=Vector3.new(0,0,0),Drag=1.5,SpreadAngle=Vector2.new(5,5),EmissionDirection=Enum.NormalId.Top,LockedToPart=false,VelocityInheritance=0,TimeScale=1,Orientation=Enum.ParticleOrientation.FacingCamera,Shape=Enum.ParticleEmitterShape.Disc,ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume,ShapeInOut=Enum.ParticleEmitterShapeInOut.Outward,ShapePartial=0,FlipbookLayout=Enum.ParticleFlipbookLayout.Grid4x4,FlipbookMode=Enum.ParticleFlipbookMode.OneShot,FlipbookFramerate=NumberRange.new(64,64),FlipbookStartRandom=false,Squash=NS{{0,-0.2,0},{1,-0.2,0}}}},
  {"ParticleEmitter","Spec1",nil,{Texture="rbxassetid://10753772078",Rate=4,Lifetime=NumberRange.new(1.2,1.5),Speed=NumberRange.new(4.8,6),Size=NS{{0,0.708588,0.0708588},{1,0.283435,0.0708588}},Transparency=NS{{0,1,0},{0.0478142,1,0},{0.254795,0,0},{0.70137,0,0},{1,1,0}},Color=CS{{0,110,255,212},{0.0484429,52,255,143},{0.0743945,18,255,76},{0.0951557,255,235,21},{0.117647,247,158,14},{0.136678,255,102,0},{0.204152,249,15,108},{0.358131,255,1,9},{1,255,0,4}},LightEmission=0,LightInfluence=0.8,Brightness=9,ZOffset=1.4,Rotation=NumberRange.new(-95,-85),RotSpeed=NumberRange.new(-10,10),Acceleration=Vector3.new(0,1.2,0),Drag=2,SpreadAngle=Vector2.new(30,30),EmissionDirection=Enum.NormalId.Top,LockedToPart=false,VelocityInheritance=0,TimeScale=1,Orientation=Enum.ParticleOrientation.VelocityParallel,Shape=Enum.ParticleEmitterShape.Disc,ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume,ShapeInOut=Enum.ParticleEmitterShapeInOut.Outward,ShapePartial=0,FlipbookLayout=Enum.ParticleFlipbookLayout.None,FlipbookMode=Enum.ParticleFlipbookMode.OneShot,FlipbookFramerate=NumberRange.new(1,1),FlipbookStartRandom=false,Squash=NS{{0,0.9,0.3},{1,0.6,0.15}}}},
  {"ParticleEmitter","Spec2",nil,{Texture="rbxassetid://17006091734",Rate=2,Lifetime=NumberRange.new(0.35,0.85),Speed=NumberRange.new(4.8,6),Size=NS{{0,0.625039,0.0625038},{1,0.250015,0.0625038}},Transparency=NS{{0,1,0},{0.0478142,1,0},{0.254795,0,0},{0.70137,0,0},{1,1,0}},Color=CS{{0,110,255,212},{0.0484429,52,255,143},{0.0743945,18,255,76},{0.0951557,255,235,21},{0.117647,247,158,14},{0.136678,255,102,0},{0.204152,249,15,108},{0.358131,255,1,9},{1,255,0,4}},LightEmission=0,LightInfluence=0.8,Brightness=9,ZOffset=1.4,Rotation=NumberRange.new(-95,-85),RotSpeed=NumberRange.new(-10,10),Acceleration=Vector3.new(0,3,0),Drag=2,SpreadAngle=Vector2.new(30,30),EmissionDirection=Enum.NormalId.Top,LockedToPart=false,VelocityInheritance=0,TimeScale=1,Orientation=Enum.ParticleOrientation.VelocityParallel,Shape=Enum.ParticleEmitterShape.Disc,ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume,ShapeInOut=Enum.ParticleEmitterShapeInOut.Outward,ShapePartial=0,FlipbookLayout=Enum.ParticleFlipbookLayout.Grid4x4,FlipbookMode=Enum.ParticleFlipbookMode.OneShot,FlipbookFramerate=NumberRange.new(1,1),FlipbookStartRandom=false,Squash=NS{{0,0.1,0.3},{1,-0.2,0.15}}}},
  {"ParticleEmitter","auralayer1",nil,{Texture="rbxassetid://13335693944",Rate=30,Lifetime=NumberRange.new(0.6,1),Speed=NumberRange.new(1.8,1.8),Size=NS{{0,0.72,0.12},{1,0.4,0.12}},Transparency=NS{{0,1,0},{0.0863014,0.01875,0},{0.431507,0.09375,0},{0.661644,0.1625,0},{0.864384,0.58125,0},{1,1,0}},Color=CS{{0,255,0,25},{1,255,0,25}},LightEmission=-3,LightInfluence=0,Brightness=15,ZOffset=0.125,Rotation=NumberRange.new(0,360),RotSpeed=NumberRange.new(-55,55),Acceleration=Vector3.new(0,0,0),Drag=0,SpreadAngle=Vector2.new(0,0),EmissionDirection=Enum.NormalId.Top,LockedToPart=false,VelocityInheritance=0,TimeScale=1,Orientation=Enum.ParticleOrientation.FacingCamera,Shape=Enum.ParticleEmitterShape.Disc,ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume,ShapeInOut=Enum.ParticleEmitterShapeInOut.Outward,ShapePartial=0,FlipbookLayout=Enum.ParticleFlipbookLayout.Grid8x8,FlipbookMode=Enum.ParticleFlipbookMode.OneShot,FlipbookFramerate=NumberRange.new(1,1),FlipbookStartRandom=false,Squash=NS{{0,0,0},{1,0,0}}}},
  {"ParticleEmitter","auralayer2",nil,{Texture="rbxassetid://16867530947",Rate=20,Lifetime=NumberRange.new(0.6,1),Speed=NumberRange.new(1.8,1.8),Size=NS{{0,0.72,0.12},{1,0.4,0.12}},Transparency=NS{{0,1,0},{0.0863014,0.01875,0},{0.431507,0.09375,0},{0.661644,0.1625,0},{0.864384,0.58125,0},{1,1,0}},Color=CS{{0,86,0,1},{1,86,0,1}},LightEmission=-0.25,LightInfluence=0,Brightness=2,ZOffset=0.085,Rotation=NumberRange.new(0,360),RotSpeed=NumberRange.new(0,0),Acceleration=Vector3.new(0,0,0),Drag=0,SpreadAngle=Vector2.new(0,0),EmissionDirection=Enum.NormalId.Top,LockedToPart=false,VelocityInheritance=0,TimeScale=1,Orientation=Enum.ParticleOrientation.FacingCamera,Shape=Enum.ParticleEmitterShape.Disc,ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume,ShapeInOut=Enum.ParticleEmitterShapeInOut.Outward,ShapePartial=0,FlipbookLayout=Enum.ParticleFlipbookLayout.Grid4x4,FlipbookMode=Enum.ParticleFlipbookMode.OneShot,FlipbookFramerate=NumberRange.new(1,1),FlipbookStartRandom=false,Squash=NS{{0,0,0},{1,0,0}}}},
  {"ParticleEmitter","auralayer3",nil,{Texture="rbxassetid://16859930558",Rate=20,Lifetime=NumberRange.new(0.8,1),Speed=NumberRange.new(1.8,1.8),Size=NS{{0,0.72,0.12},{1,0.4,0.12}},Transparency=NS{{0,1,0},{0.0863014,0.01875,0},{0.431507,0.09375,0},{0.661644,0.1625,0},{0.864384,0.58125,0},{1,1,0}},Color=CS{{0,0,0,0},{1,0,0,0}},LightEmission=0,LightInfluence=0,Brightness=0,ZOffset=-0.125,Rotation=NumberRange.new(0,360),RotSpeed=NumberRange.new(0,0),Acceleration=Vector3.new(0,0,0),Drag=0,SpreadAngle=Vector2.new(0,0),EmissionDirection=Enum.NormalId.Top,LockedToPart=false,VelocityInheritance=0,TimeScale=1,Orientation=Enum.ParticleOrientation.FacingCamera,Shape=Enum.ParticleEmitterShape.Disc,ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume,ShapeInOut=Enum.ParticleEmitterShapeInOut.Outward,ShapePartial=0,FlipbookLayout=Enum.ParticleFlipbookLayout.Grid4x4,FlipbookMode=Enum.ParticleFlipbookMode.OneShot,FlipbookFramerate=NumberRange.new(1,1),FlipbookStartRandom=false,Squash=NS{{0,0,0},{1,0,0}}}},
  {"ParticleEmitter","dots1",nil,{Texture="rbxassetid://15441262724",Rate=15,Lifetime=NumberRange.new(0.8,2),Speed=NumberRange.new(1.4,4),Size=NS{{0,0.489223,0.0815371},{1,0.326148,0.0815371}},Transparency=NS{{0,1,0},{0.0218579,1,0},{0.0532787,0,0},{0.538251,0.0875,0},{0.596995,0.34375,0},{0.657104,0.60625,0},{0.827869,0.9125,0},{0.889344,0.9625,0},{1,1,0}},Color=CS{{0,255,16,92},{0.228374,255,0,0},{0.572664,250,0,0},{0.773356,27,0,0},{1,25,0,0}},LightEmission=0.3,LightInfluence=0,Brightness=5,ZOffset=1,Rotation=NumberRange.new(0,360),RotSpeed=NumberRange.new(50,90),Acceleration=Vector3.new(0,9,0),Drag=5,SpreadAngle=Vector2.new(180,180),EmissionDirection=Enum.NormalId.Bottom,LockedToPart=false,VelocityInheritance=0,TimeScale=1,Orientation=Enum.ParticleOrientation.FacingCamera,Shape=Enum.ParticleEmitterShape.Disc,ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume,ShapeInOut=Enum.ParticleEmitterShapeInOut.Outward,ShapePartial=1,FlipbookLayout=Enum.ParticleFlipbookLayout.Grid8x8,FlipbookMode=Enum.ParticleFlipbookMode.OneShot,FlipbookFramerate=NumberRange.new(1,1),FlipbookStartRandom=false,Squash=NS{{0,0,0},{1,0,0}}}},
  {"ParticleEmitter","dots2",nil,{Texture="http://www.roblox.com/asset/?id=10763339649",Rate=5,Lifetime=NumberRange.new(0.5,1.7),Speed=NumberRange.new(3,5),Size=NS{{0,0.6,0.1},{1,0.4,0.1}},Transparency=NS{{0,1,0},{0.294521,0.2375,0},{0.59863,0.25625,0},{1,1,0}},Color=CS{{0,255,0,0},{0.454811,250,0,0},{0.620991,27,0,0},{1,25,0,0}},LightEmission=0.3,LightInfluence=0,Brightness=5,ZOffset=1,Rotation=NumberRange.new(-180,180),RotSpeed=NumberRange.new(-180,-180),Acceleration=Vector3.new(0,5,0),Drag=5,SpreadAngle=Vector2.new(180,180),EmissionDirection=Enum.NormalId.Bottom,LockedToPart=false,VelocityInheritance=0,TimeScale=1,Orientation=Enum.ParticleOrientation.FacingCamera,Shape=Enum.ParticleEmitterShape.Disc,ShapeStyle=Enum.ParticleEmitterShapeStyle.Volume,ShapeInOut=Enum.ParticleEmitterShapeInOut.Outward,ShapePartial=1,FlipbookLayout=Enum.ParticleFlipbookLayout.None,FlipbookMode=Enum.ParticleFlipbookMode.Loop,FlipbookFramerate=NumberRange.new(1,1),FlipbookStartRandom=false,Squash=NS{{0,-0.5,0.2},{0.2,0.5,0},{0.5,-0.5,0.2},{0.8,0.5,0},{1,-0.5,0.2}}}},
}

local function url(id) return "rbxassetid://" .. string.format("%d", id) end
local function limpia(p) p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, true end

function K.Build()
    local model = Instance.new("Model")
    model.Name = "EmoteModel"
    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = Vector3.new(0.2, 0.2, 0.2)
    handle.Transparency = 1
    limpia(handle)
    handle.Parent = model
    for _, d in ipairs(K.Parts) do
        local p = AssetService:CreateMeshPartAsync(Content.fromUri(url(d[2])), { CollisionFidelity = Enum.CollisionFidelity.Box })
        p.Name = d[1]
        p.Size = d[3]
        p.Color = Color3.fromRGB(163, 162, 165)
        limpia(p)
        local sa = Instance.new("SurfaceAppearance")
        local ok = pcall(function()
            sa.ColorMap = url(d[5])
            if d[6] then sa.NormalMap = url(d[6]) end
            if d[7] then sa.MetalnessMap = url(d[7]) end
            if d[8] then sa.RoughnessMap = url(d[8]) end
        end)
        if ok then sa.Parent = p else sa:Destroy() p.TextureID = url(d[5]) end
        local w = Instance.new("Weld")
        w.Part0, w.Part1, w.C0 = handle, p, CFrame.new(d[4])
        w.Parent = handle
        p.Parent = model
    end
    model.PrimaryPart = handle
    return model
end

function K.BuildFx()
    local part = Instance.new("Part")
    part.Name = "Particles"
    part.Size = Vector3.new(6, 0.4, 6)
    part.Transparency = 1
    limpia(part)
    local at = { Instance.new("Attachment"), Instance.new("Attachment") }
    at[1].Position, at[2].Position = Vector3.new(0, 0.208597, -2.81319), Vector3.new(0, 0.208597, 2.81318)
    at[1].Parent, at[2].Parent = part, part
    for _, d in ipairs(FX) do
        local e = Instance.new(d[1])
        e.Name = d[2]
        for k, v in pairs(d[4]) do e[k] = v end
        if d[3] then e.Attachment0, e.Attachment1 = at[d[3][1]], at[d[3][2]] end
        e.Parent = part
    end
    return part
end

function K.Attach(char)
    local arm = char:FindFirstChild("Left Arm", true)
    local root = char:FindFirstChild("HumanoidRootPart", true) or char:FindFirstChild("Torso", true)
    assert(arm and root, "Hace falta un cuerpo R6 (Left Arm y HumanoidRootPart o Torso)")
    local model = K.Build()
    local m = Instance.new("Motor6D")
    m.Name = "Handle"
    m.C0, m.C1 = K.GripC0, K.GripC1
    m.Part0, m.Part1 = arm, model.Handle
    m.Parent = model
    local fx = K.BuildFx()
    local w = Instance.new("Weld")
    w.Part0, w.Part1, w.C0 = root, fx, K.FxOffset
    w.Parent = fx
    fx.Parent = model
    model.Parent = char
    return function() model:Destroy() end, model
end

return K
