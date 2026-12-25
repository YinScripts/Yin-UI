-- AurasPack2 (25/12): 12 efectos nuevos con las hojas propias del Pack 2 (repo Modelos3DGuia, generador/vfx_pack2). Mismo formato que AurasEfectos.
-- P = propiedades del ParticleEmitter que se ponen tal cual. En Roblox Size 1 mide 2 studs. Piso = y -2.9 desde la HumanoidRootPart.
-- Los bucles de 64 cuadros van a 32 por segundo (2 s) y nace uno cada 2 s: el nuevo empieza en el cuadro 0 justo cuando el otro vuelve a 0.
local T = {
	anillo_fuego = 116062513921636, fuego = 74543396321613, aura = 92891592351454, brillo = 76295759432088, brillos = 114889203505844, chispa = 120002636314935,
	runas = 121332714345793, c_runas = 110481974065491, c_estelar = 120582900481013, c_tecno = 115107464255132, c_yinyang = 120088235252068, yinyang = 73405697244579,
	rayos = 108977556277653, esfera = 76139482483848, grietas = 87484897180103, portal = 89479325814214, glitch = 139060888212474, copos = 133098265728219,
	esquirlas = 99839614607564, humo = 90357219868657, petalos = 91475774949617, notas = 107922101042598, corazones = 111186481395466, monedas = 104898911626150,
	halo = 135685133191461, luz = 70537303222447, remolino = 140419634241618, mariposa = 115680340785316,
}
local G8, G4 = Enum.ParticleFlipbookLayout.Grid8x8, Enum.ParticleFlipbookLayout.Grid4x4
local LOOP, AZAR = Enum.ParticleFlipbookMode.Loop, Enum.ParticleFlipbookMode.Random
local B = {255, 255, 255}
local ABAJO = Enum.NormalId.Bottom
local SIGUE = {0, 1, 0.2, 0, 0.8, 0, 1, 1} -- entra y sale justo mientras el siguiente la tapa
local function hoja(lay, modo, fps, azar) return {FlipbookLayout = lay, FlipbookMode = modo, FlipbookFramerate = NumberRange.new(fps or 1), FlipbookStartRandom = azar == true} end
-- hoja 4x4 que cae: con fps da vueltas en el aire, sin fps es un dibujo al azar
local function cae(fps)
	local p = fps and hoja(G4, LOOP, fps, true) or hoja(G4, AZAR)
	p.EmissionDirection = ABAJO
	return p
end
-- imagen animada fija (bucle de 64 cuadros sin salto)
local function bucle(en, N, t, C, size, z, extra)
	local d = {en = en, N = N, T = t, C = C, Br = 1.6, LE = 0.8, Z = z or 0, Lock = true, Rate = 0.5, Life = {2.5}, Spd = {0.001}, Size = size, Tr = SIGUE, P = hoja(G8, LOOP, 32)}
	for k, v in pairs(extra or {}) do d[k] = v end
	return d
end
-- circulo en el piso que gira "grados" por segundo (cada 2 s tiene que coincidir con su simetria)
local function piso(N, t, C, size, grados, extra)
	local d = {en = "Piso", N = N, T = t, C = C, Br = 2, LE = 0.8, O = "VPerp", Dir = "Top", Lock = true, Rate = 0.5, Life = {2.5}, Spd = {0.001}, Rot = {0}, RotS = {grados or 0}, Size = size, Tr = SIGUE}
	for k, v in pairs(extra or {}) do d[k] = v end
	return d
end
-- dibujos sueltos de una hoja 4x4
local function suelto(en, N, t, C, size, rate, life, spd, extra)
	local d = {en = en, N = N, T = t, C = C, Br = 1.5, LE = 0.6, Rate = rate, Life = life, Spd = spd, Spr = {180, 180}, Rot = {-180, 180}, Size = {0, 0, 0.2, size, 0.8, size, 1, 0}, Tr = {0, 0, 0.8, 0.1, 1, 1}, P = hoja(G4, AZAR)}
	for k, v in pairs(extra or {}) do d[k] = v end
	return d
end
local function luz(en, C) return {tipo = "Luz", N = "Luz", a0 = en, C = C} end
local function pt(n, x, y, z) return {n = n, pos = Vector3.new(x, y, z), destino = "HRP"} end
local PISO, CUERPO, ATRAS = pt("Piso", 0, -2.88, 0), pt("Cuerpo", 0, 0, 0), pt("Atras", 0, 0.6, 1.3)
local CIELO = pt("Cielo", 0, 3.6, 0)
local out = {}
local function aura(id, nombre, rareza, precio, icono, desc, atts, capas, extras)
	out[#out + 1] = {id = id, nombre = nombre, rareza = rareza, precio = precio, icono = icono, desc = desc, atts = atts, capas = capas, extras = extras or {}}
end

aura("infierno", "Infierno", "mystico", 25000, T.anillo_fuego, "Un anillo de fuego arde a tus pies y las llamas te siguen.", {PISO, pt("Llamas", 0, -0.7, 0.7), CUERPO}, {
	piso("Anillo", T.anillo_fuego, B, 4.6, 0, {P = hoja(G8, LOOP, 32)}),
	piso("Resplandor", T.brillo, {255, 90, 20}, 3.4, 0, {Tr = {0, 1, 0.2, 0.55, 0.8, 0.55, 1, 1}}),
	bucle("Llamas", "Fuego", T.fuego, B, 2.7, -0.6),
	suelto("Piso", "Ascuas", T.chispa, {255, 150, 50}, 0.28, 9, {0.9, 1.5}, {2, 4}, {Spr = {38, 38}, Dir = "Top", Acc = {0, 2, 0}, Drag = 1, LE = 1, Br = 3}),
}, {luz("Llamas", {255, 130, 50})})

aura("tormenta_voltaica", "Tormenta Voltaica", "mystico", 25000, T.esfera, "La electricidad te rodea y quiebra el piso donde pisás.", {PISO, CUERPO}, {
	suelto("Cuerpo", "Descargas", T.rayos, {120, 190, 255}, 1.7, 9, {0.1, 0.2}, {0.001}, {Lock = true, LE = 1, Br = 4, Z = 0.8, Size = 1.7, Tr = {0, 0, 0.6, 0.1, 1, 1}}),
	suelto("Cuerpo", "Esfera", T.esfera, {90, 150, 255}, 2.7, 5, {0.16, 0.26}, {0.001}, {Lock = true, LE = 1, Br = 2, Z = -0.5, Size = 2.8, Tr = {0, 0.2, 1, 1}}),
	piso("Grietas", T.grietas, {110, 180, 255}, 3.4, 0, {Rate = 2.5, Life = {0.6}, Rot = {-180, 180}, Br = 3, LE = 1, Tr = {0, 0.1, 1, 1}, P = hoja(G4, AZAR)}),
	piso("Resplandor", T.brillo, {50, 110, 255}, 3.2, 0, {Tr = {0, 1, 0.2, 0.6, 0.8, 0.6, 1, 1}}),
}, {luz("Cuerpo", {120, 180, 255})})

aura("portal_astral", "Portal Astral", "mystico", 25000, T.portal, "Un portal violeta gira a tu espalda entre estrellas.", {ATRAS, CUERPO}, {
	bucle("Atras", "Portal", T.portal, {165, 80, 255}, 3.3, 0, {O = "VPerp", Dir = "Back", Br = 2}),
	{en = "Atras", N = "Nucleo", T = T.brillo, C = {90, 20, 200}, Br = 2, LE = 0.6, Z = -0.2, Lock = true, Rate = 1, Life = {2}, Spd = {0.001}, Size = 3, Tr = {0, 1, 0.5, 0.45, 1, 1}},
	bucle("Cuerpo", "Estrellas", T.brillos, {225, 190, 255}, 3, 0.6, {LE = 1, Br = 3}),
}, {luz("Atras", {170, 90, 255})})

aura("taiji", "Yin Yang Eterno", "mystico", 25000, T.c_yinyang, "El sello del Yin Yang se dibuja en el piso y gira detrás de vos.", {PISO, ATRAS}, {
	piso("Sello", T.c_yinyang, B, 4, 0),
	{en = "Atras", N = "YinYang", T = T.yinyang, C = B, Br = 1.5, LE = 0.4, O = "VPerp", Dir = "Back", Lock = true, Rate = 0.5, Life = {2.5}, Spd = {0.001}, Rot = {0}, Size = 2.7, Tr = SIGUE, P = hoja(G4, LOOP, 8)},
	{en = "Piso", N = "HumoNegro", T = T.humo, C = {10, 10, 14}, Br = 1, LE = 0, Rate = 2.2, Life = {1.4, 2}, Spd = {0.6, 1.4}, Dir = "Top", Spr = {75, 75}, Rot = {-180, 180}, RotS = {-20, 20}, Size = {0, 0.6, 1, 1.5}, Tr = {0, 1, 0.25, 0.45, 1, 1}, P = hoja(G8, LOOP, 32, true)},
	{en = "Piso", N = "HumoBlanco", T = T.humo, C = B, Br = 1.4, LE = 0.5, Rate = 2.2, Life = {1.4, 2}, Spd = {0.6, 1.4}, Dir = "Top", Spr = {75, 75}, Rot = {-180, 180}, RotS = {-20, 20}, Size = {0, 0.5, 1, 1.3}, Tr = {0, 1, 0.25, 0.55, 1, 1}, P = hoja(G8, LOOP, 32, true)},
})

aura("aura_suprema", "Aura Suprema", "mystico", 25000, T.aura, "Tu energía se desborda en una llamarada dorada.", {pt("Base", 0, 0.5, 0.4), pt("Frente", 0, 0.3, -0.7), CUERPO, PISO}, {
	bucle("Base", "AuraFuerte", T.aura, {255, 205, 70}, 3.6, -0.6, {Br = 2.4, LE = 1}),
	bucle("Frente", "AuraSuave", T.aura, {255, 235, 150}, 3.2, 0.4, {LE = 1, Tr = {0, 1, 0.2, 0.72, 0.8, 0.72, 1, 1}}),
	suelto("Cuerpo", "Rayitos", T.rayos, {255, 240, 170}, 1.1, 5, {0.1, 0.18}, {0.001}, {Lock = true, LE = 1, Br = 4, Z = 0.8, Size = 1.1}),
	piso("Polvo", T.halo, {255, 210, 90}, 3.4, 0, {Rate = 1.4, Life = {0.9}, Size = {0, 0.8, 1, 4.2}, Tr = {0, 0.2, 1, 1}, LE = 1}),
}, {luz("Cuerpo", {255, 215, 100})})

aura("circulo_arcano", "Círculo Arcano", "legendario", 10000, T.c_runas, "Un círculo de invocación gira bajo tus pies y suelta runas.", {PISO, CUERPO}, {
	piso("Circulo", T.c_runas, {255, 190, 80}, 4, 30),
	piso("Luz", T.brillo, {255, 140, 40}, 3, 0, {Tr = {0, 1, 0.2, 0.65, 0.8, 0.65, 1, 1}}),
	suelto("Piso", "Runas", T.runas, {255, 215, 130}, 0.42, 5, {1.4, 2.2}, {1.6, 2.6}, {Spr = {42, 42}, Dir = "Top", Rot = {-15, 15}, Drag = 0.6, LE = 1, Br = 2.5}),
})

aura("sistema", "Sistema", "legendario", 10000, T.c_tecno, "Una interfaz futurista te escanea mientras la realidad falla.", {PISO, CUERPO}, {
	piso("Panel", T.c_tecno, {70, 230, 255}, 3.9, 0),
	suelto("Cuerpo", "Fallas", T.glitch, {90, 240, 255}, 1.6, 3.5, {0.08, 0.2}, {0.001}, {Lock = true, Rot = {0}, LE = 1, Z = 0.8, Size = 1.6, Tr = 0.1}),
	suelto("Cuerpo", "FallasRojas", T.glitch, {255, 60, 120}, 1.5, 2, {0.06, 0.14}, {0.001}, {Lock = true, Rot = {0}, LE = 1, Z = 0.7, Size = 1.5, Tr = 0.25}),
	piso("Escaneo", T.halo, {70, 230, 255}, 1.6, 0, {Lock = false, Rate = 0.8, Life = {1.3}, Spd = {4.2}, Size = 1.7, Tr = {0, 1, 0.15, 0.1, 0.8, 0.2, 1, 1}}),
})

aura("lluvia_monedas", "Lluvia de Monedas", "legendario", 10000, T.monedas, "Monedas de oro caen girando a tu alrededor.", {CIELO, PISO}, {
	suelto("Cielo", "Monedas", T.monedas, {255, 205, 60}, 0.36, 9, {1.1, 1.5}, {2.4, 4}, {Spr = {46, 46}, Acc = {0, -3, 0}, Rot = {-15, 15}, LE = 0.2, Br = 1.3, P = cae(18)}),
	suelto("Piso", "Brillo", T.chispa, {255, 235, 150}, 0.45, 4, {0.3, 0.5}, {0.5, 3}, {Spr = {85, 85}, Dir = "Top", Rot = {0}, LE = 1, Br = 3}),
	piso("Resplandor", T.brillo, {255, 190, 40}, 2.8, 0, {Tr = {0, 1, 0.2, 0.7, 0.8, 0.7, 1, 1}}),
})

aura("sakura", "Lluvia de Sakura", "epico", 4000, T.petalos, "Pétalos de cerezo caen y giran con el viento.", {CIELO, CUERPO}, {
	suelto("Cielo", "Petalos", T.petalos, {255, 170, 205}, 0.3, 10, {2.6, 3.4}, {1.5, 2.5}, {Spr = {50, 50}, Acc = {0.4, -0.2, 0}, RotS = {-60, 60}, LE = 0.25, Br = 1.4, P = cae(12)}),
	bucle("Cuerpo", "Brillos", T.brillos, {255, 200, 225}, 2.8, 0.5, {LE = 1}),
})

aura("ventisca", "Ventisca", "epico", 4000, T.copos, "Copos y cristales de hielo flotan en tu propia tormenta.", {CIELO, CUERPO, PISO}, {
	suelto("Cielo", "Copos", T.copos, {215, 240, 255}, 0.3, 10, {2.4, 3.2}, {1.5, 2.6}, {Spr = {50, 50}, Acc = {-0.5, -0.2, 0}, RotS = {-50, 50}, LE = 0.7, P = cae()}),
	suelto("Cuerpo", "Cristales", T.esquirlas, {150, 220, 255}, 0.34, 3, {1.2, 1.8}, {1.2, 2.2}, {RotS = {-90, 90}, Drag = 1.2, LE = 0.4}),
	{en = "Piso", N = "Niebla", T = T.humo, C = {200, 230, 255}, Br = 1.2, LE = 0.4, Rate = 2.4, Life = {1.6, 2.2}, Spd = {0.6, 1.4}, Dir = "Top", Spr = {82, 82}, Rot = {-180, 180}, Size = {0, 0.6, 1, 1.5}, Tr = {0, 1, 0.3, 0.7, 1, 1}, P = hoja(G8, LOOP, 32, true)},
})

aura("melodia", "Melodía", "raro", 1500, T.notas, "Notas de colores saltan a tu ritmo.", {CUERPO}, {
	suelto("Cuerpo", "NotasA", T.notas, {255, 110, 200, 120, 160, 255}, 0.38, 4, {1.2, 1.8}, {2.4, 4}, {Dir = "Top", Spr = {75, 75}, Rot = {-20, 20}, RotS = {-30, 30}, Drag = 0.8, LE = 0.8}),
	suelto("Cuerpo", "NotasB", T.notas, {90, 255, 190, 255, 230, 90}, 0.32, 4, {1.2, 1.8}, {2.4, 4}, {Dir = "Top", Spr = {75, 75}, Rot = {-20, 20}, RotS = {-30, 30}, Drag = 0.8, LE = 0.8}),
})

aura("enamorado", "Enamorado", "raro", 1500, T.corazones, "Corazones que suben y laten con vos.", {CUERPO, PISO}, {
	suelto("Cuerpo", "Corazones", T.corazones, {255, 70, 120}, 0.38, 6, {1.2, 1.9}, {2.2, 3.8}, {Dir = "Top", Spr = {72, 72}, Rot = {-18, 18}, Drag = 0.8, LE = 0.4}),
	piso("Latido", T.halo, {255, 90, 140}, 2, 0, {Rate = 1.2, Life = {0.8}, Size = {0, 0.5, 1, 2.6}, Tr = {0, 0.2, 1, 1}}),
})

return out
