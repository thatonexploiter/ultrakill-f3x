-- ULTRAKILL GABRIEL MODULE (JUDGE OF HELL // APOSTATE OF HATE — REWORKED SCULPTED EDITION)
-- Carregado dinamicamente pelo loader.lua recebendo Core

return function(Core)
	local UserInputService = game:GetService("UserInputService")
	local GuiService = game:GetService("GuiService")
	local SoundService = game:GetService("SoundService")
	local ContentProvider = game:GetService("ContentProvider")
	local Workspace = game:GetService("Workspace")

	local C, V = Core.C, Core.V
	local ID_CF, PARK_CF = Core.ID_CF, Core.PARK_CF
	local clamp, lerp, easeOutQuad, easeOutBack = Core.clamp, Core.lerp, Core.easeOutQuad, Core.easeOutBack
	local angles, mirrorRelCF = Core.angles, Core.mirrorRelCF

	-------------------------------------------------------------------
	-- PALETAS (JUDGE OF HELL / ENRAGED / APOSTATE ECSTASY)
	-------------------------------------------------------------------
	local PALETTE = {
		-- Judge of Hell (Padrão Ato I)
		ARMOR_SILVER     = Color3.fromRGB(234, 238, 246),
		ARMOR_SHADE      = Color3.fromRGB(186, 195, 212),
		GOLD_BRIGHT      = Color3.fromRGB(248, 200, 64),
		GOLD_DEEP        = Color3.fromRGB(186, 134, 28),
		UNDERSUIT_BLACK  = Color3.fromRGB(18, 18, 24),
		SKIRT_CHARCOAL   = Color3.fromRGB(26, 26, 34),
		LOINCLOTH_TEAL   = Color3.fromRGB(48, 118, 128),
		SCABBARD_BLACK   = Color3.fromRGB(14, 14, 18),
		VENT_DARK        = Color3.fromRGB(8, 8, 12),

		-- Enraged (Ato I Fase 2 / Ato II Fase 1)
		ENRAGED_ARMOR    = Color3.fromRGB(218, 34, 38),
		ENRAGED_SHADE    = Color3.fromRGB(142, 18, 24),
		ENRAGED_GOLD     = Color3.fromRGB(255, 212, 74),
		ENRAGED_GOLD_DIM = Color3.fromRGB(184, 114, 24),
		ENRAGED_WING_OUT = Color3.fromRGB(255, 178, 36),
		ENRAGED_WING_IN  = Color3.fromRGB(255, 102, 22),

		-- Luz Sagrada & Armas
		WING_CYAN        = Color3.fromRGB(92, 226, 255),
		WING_CYAN_DEEP   = Color3.fromRGB(44, 168, 236),
		HALO_CYAN        = Color3.fromRGB(115, 238, 255),
		LIGHT_GOLD       = Color3.fromRGB(255, 224, 72),
		LIGHT_CORE       = Color3.fromRGB(255, 250, 216),
		JUSTICE_BLADE    = Color3.fromRGB(68, 206, 255),
		JUSTICE_EDGE     = Color3.fromRGB(210, 248, 255),
		SPLENDOR_BLADE   = Color3.fromRGB(255, 204, 52),
		SPLENDOR_EDGE    = Color3.fromRGB(255, 246, 188),
		STONE_FALLBACK   = Color3.fromRGB(96, 100, 110),
	}

	local FORM_COLORS = {
		JUDGE = {
			armor      = PALETTE.ARMOR_SILVER,
			armorShade = PALETTE.ARMOR_SHADE,
			gold       = PALETTE.GOLD_BRIGHT,
			goldDeep   = PALETTE.GOLD_DEEP,
			wingOut    = PALETTE.WING_CYAN,
			wingIn     = PALETTE.WING_CYAN_DEEP,
			haloOut    = PALETTE.HALO_CYAN,
			haloIn     = PALETTE.LIGHT_CORE,
			emissive   = PALETTE.WING_CYAN,
			hudColor   = PALETTE.WING_CYAN,
			pipColor   = PALETTE.LIGHT_GOLD,
			pipDim     = Color3.fromRGB(125, 98, 28),
		},
		ENRAGED = {
			armor      = PALETTE.ENRAGED_ARMOR,
			armorShade = PALETTE.ENRAGED_SHADE,
			gold       = PALETTE.ENRAGED_GOLD,
			goldDeep   = PALETTE.ENRAGED_GOLD_DIM,
			wingOut    = PALETTE.ENRAGED_WING_OUT,
			wingIn     = PALETTE.ENRAGED_WING_IN,
			haloOut    = PALETTE.ENRAGED_WING_OUT,
			haloIn     = PALETTE.LIGHT_CORE,
			emissive   = PALETTE.ENRAGED_WING_IN,
			hudColor   = PALETTE.ENRAGED_ARMOR,
			pipColor   = PALETTE.ENRAGED_WING_OUT,
			pipDim     = Color3.fromRGB(130, 52, 20),
		},
		ECSTASY = {
			armor      = PALETTE.ARMOR_SILVER,
			armorShade = PALETTE.ARMOR_SHADE,
			gold       = PALETTE.GOLD_BRIGHT,
			goldDeep   = PALETTE.GOLD_DEEP,
			wingOut    = PALETTE.WING_CYAN,       -- Penas externas azul-celeste translúcidas
			wingIn     = PALETTE.LIGHT_GOLD,      -- Nervura/brilho dourado radiante (T_WingsEcstasy)
			haloOut    = PALETTE.HALO_CYAN,
			haloIn     = PALETTE.LIGHT_GOLD,
			emissive   = PALETTE.LIGHT_GOLD,
			hudColor   = PALETTE.LIGHT_GOLD,
			pipColor   = PALETTE.WING_CYAN,
			pipDim     = Color3.fromRGB(48, 106, 132),
		},
	}

	-------------------------------------------------------------------
	-- PROPORÇÕES ALINHADAS AO SOLO DO CORE (GABRIEL_SOLE_DEPTH = 3.84)
	-------------------------------------------------------------------
	local GAB_CHEST_OFFSET = 0.62
	local GAB_ABDOMEN_OFFSET = -0.22
	local GAB_PELVIS_OFFSET = -0.84
	local GAB_HIP_Y = -0.14
	local GAB_THIGH_LEN = 1.24
	local GAB_SHIN_LEN = 1.24
	local GAB_SOLE_DEPTH_FROM_ANKLE = 0.38
	local GAB_SOLE_DEPTH = math.abs(GAB_PELVIS_OFFSET) + math.abs(GAB_HIP_Y) + GAB_THIGH_LEN + GAB_SHIN_LEN + GAB_SOLE_DEPTH_FROM_ANKLE -- 3.84
	local GAB_UPPER_ARM_LEN = 1.10
	local GAB_FOREARM_LEN = 1.04

	-------------------------------------------------------------------
	-- CONFIGURAÇÃO DE COMBATE
	-------------------------------------------------------------------
	local COMBO_COOLDOWN = 0.18
	local COMBO_RANGE = 13.5
	local SPEAR_COOLDOWN = 1.18
	local SPEAR_RANGE = 88
	local SPEAR_SPEED = 104
	local THROW_COOLDOWN = 1.05
	local THROW_RANGE = 98
	local AXE_SPEED = 86
	local SWORD_THROW_SPEED = 94
	local SPIRAL_COOLDOWN = 2.60
	local SPIRAL_DURATION = 6.40
	local SPIRAL_RADIUS = 5.4

	local SLASH_KB       = { speed = 22,  up = 10,  spin = 4.5 }
	local SCISSOR_KB     = { speed = 42,  up = 18,  spin = 9.0 }
	local UPPERCUT_KB    = { speed = 16,  up = 58,  spin = 8.0 }
	local SPEAR_DIVE_KB  = { speed = 64,  up = 34,  spin = 12.0 }
	local SPEAR_THROW_KB = { speed = 94,  up = 32,  spin = 16.0 }
	local AXE_KB         = { speed = 82,  up = 28,  spin = 14.0 }
	local SWORD_WHEEL_KB = { speed = 108, up = 38,  spin = 18.0 }
	local FINISHER_KB    = { speed = 112, up = 44,  spin = 18.0 }
	local SPIRAL_KB      = { speed = 76,  up = 36,  spin = 14.0 }
	local SLAM_SPEAR_KB  = { speed = 88,  up = 54,  spin = 16.0 }

	-------------------------------------------------------------------
	-- ÁUDIO VERIFICADO DO ROBLOX + HOOK DE ARQUIVO LOCAL DO EXECUTOR
	-------------------------------------------------------------------
	local GABRIEL_AUDIO = {
		BEHOLD = {
			ids = { "rbxassetid://78095677543221" },
			file = "gabriel_behold.mp3",
			vol = 0.96,
			pitch = 1.0,
		},
		SCRAP = {
			ids = { "rbxassetid://89672861377061", "rbxassetid://89707765914199" },
			file = "gabriel_scrap.mp3",
			vol = 0.95,
			pitch = 1.0,
		},
		ACT1_TAUNT = {
			ids = { "rbxassetid://79320625979357", "rbxassetid://17837105249" },
			file = "gabriel_taunt1.mp3",
			vol = 0.92,
			pitch = 1.0,
		},
		ACT2_TAUNT = {
			ids = { "rbxassetid://116173581636270", "rbxassetid://140432118301849" },
			file = "gabriel_taunt2.mp3",
			vol = 0.96,
			pitch = 1.0,
		},
		ENOUGH = {
			ids = { "rbxassetid://116173581636270", "rbxassetid://78095677543221" },
			file = "gabriel_enough.mp3",
			vol = 1.0,
			pitch = 0.98,
		},
		ECSTASY = {
			ids = { "rbxassetid://140432118301849", "rbxassetid://79320625979357" },
			file = "gabriel_ecstasy.mp3",
			vol = 1.0,
			pitch = 1.03,
		},
		DEATH = {
			ids = { "rbxassetid://89672861377061" },
			file = "gabriel_death.mp3",
			vol = 0.92,
			pitch = 0.92,
		},
	}

	local function resolveExecutorAudio(filename)
		if not filename or filename == "" then return nil end
		if type(isfile) == "function" and type(getcustomasset) == "function" then
			for _, candidate in ipairs({ filename, "ultrakill_f3x_audio/" .. filename }) do
				local okExists, exists = pcall(isfile, candidate)
				if okExists and exists then
					local okAsset, asset = pcall(getcustomasset, candidate)
					if okAsset and asset and asset ~= "" then
						return asset
					end
				end
			end
		end
		return nil
	end

	local function createAudioPlayer(STATE)
		local preloaded = {}
		local activeSounds = {}

		task.spawn(function()
			local instances = {}
			for key, def in pairs(GABRIEL_AUDIO) do
				preloaded[key] = {}
				for _, assetId in ipairs(def.ids) do
					local ok, snd = pcall(function()
						local s = Instance.new("Sound")
						s.SoundId = assetId
						s.Volume = 0
						s.Parent = SoundService
						return s
					end)
					if ok and snd then
						preloaded[key][#preloaded[key] + 1] = snd
						instances[#instances + 1] = snd
					end
				end
			end
			if #instances > 0 then
				pcall(function()
					ContentProvider:PreloadAsync(instances)
				end)
			end
		end)

		local function pickAssetId(key)
			local def = GABRIEL_AUDIO[key]
			local custom = resolveExecutorAudio(def and def.file)
			if custom then return custom end
			local list = preloaded[key]
			if list then
				for _, s in ipairs(list) do
					if s and s.Parent and (s.TimeLength > 0 or s.IsLoaded) then
						return s.SoundId
					end
				end
			end
			return (def and def.ids and def.ids[1]) or nil
		end

		local function playVoice(key, pitchMul, volMul)
			local def = GABRIEL_AUDIO[key]
			if not def then return false end
			local assetId = pickAssetId(key)
			if not assetId then return false end

			local c = Core.getChar()
			local hrp = c and c:FindFirstChild("HumanoidRootPart")
			local ok, snd = pcall(function()
				local s = Instance.new("Sound")
				s.SoundId = assetId
				s.Volume = (def.vol or 0.9) * (volMul or 1.0)
				s.PlaybackSpeed = (def.pitch or 1.0) * (pitchMul or 1.0)
				s.RollOffMode = Enum.RollOffMode.InverseTapered
				s.RollOffMinDistance = 16
				s.RollOffMaxDistance = 150
				s.Parent = hrp or SoundService
				s:Play()
				return s
			end)
			if ok and snd then
				activeSounds[snd] = true
				task.delay(6.5, function()
					activeSounds[snd] = nil
					pcall(function() snd:Destroy() end)
				end)
				return true
			end
			return false
		end

		local function cleanup()
			for _, list in pairs(preloaded) do
				for _, s in ipairs(list) do
					pcall(function() s:Destroy() end)
				end
			end
			for s in pairs(activeSounds) do
				pcall(function() s:Destroy() end)
			end
			table.clear(preloaded)
			table.clear(activeSounds)
		end

		STATE.custom.audioCleanup = cleanup
		return playVoice
	end

	-------------------------------------------------------------------
	-- DETRITOS DE IMPACTO LOCAIS, PILARES DE LUZ E ARCOS DE CORTE
	-------------------------------------------------------------------
	local function raycastSurface(origin, dir, excludeList)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = excludeList or {}
		params.IgnoreWater = true
		return Workspace:Raycast(origin, dir, params)
	end

	local function getDebrisFolder()
		local cam = Workspace.CurrentCamera
		local parentTarget = cam or Workspace
		local folder = parentTarget:FindFirstChild("Gabriel_HolyDebris")
		if not folder then
			folder = Instance.new("Folder")
			folder.Name = "Gabriel_HolyDebris"
			folder.Parent = parentTarget
		end
		return folder
	end

	local function makeDebrisPart(folder, size, color, material, trans, partType)
		local p
		if partType == "Wedge" then
			p = Instance.new("WedgePart")
		else
			p = Instance.new("Part")
			if partType == "Cylinder" then
				p.Shape = Enum.PartType.Cylinder
			elseif partType == "Ball" then
				p.Shape = Enum.PartType.Ball
			end
		end
		p.Name = "GabFX"
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = false
		p.Size = size
		p.Color = color
		p.Material = material
		p.Transparency = trans or 0
		p.Parent = folder
		return p
	end

	local function spawnHolyPillar(STATE, c, pos, color, radius, height, life)
		local folder = getDebrisFolder()
		local col = color or PALETTE.LIGHT_GOLD
		local now = os.clock()
		local list = STATE.custom.debris

		-- Ancora o pilar no chão abaixo da posição do impacto (evita pilares flutuando no ar)
		local hit = raycastSurface(pos + V(0, 4.0, 0), V(0, -32.0, 0), { c, folder })
		local basePos = hit and hit.Position or pos

		local outer = makeDebrisPart(folder, V(height, radius * 2, radius * 2), col, Enum.Material.Neon, 0.35, "Cylinder")
		local outerCF = C(basePos + V(0, height * 0.48, 0)) * angles(0, 0, 90)
		outer.CFrame = outerCF

		local inner = makeDebrisPart(folder, V(height * 1.05, radius * 0.9, radius * 0.9), PALETTE.LIGHT_CORE, Enum.Material.Neon, 0.12, "Cylinder")
		inner.CFrame = outerCF

		list[#list + 1] = {
			part = outer,
			kind = "pillar",
			birth = now,
			life = life or 0.36,
			baseTrans = 0.35,
			baseSize = outer.Size,
			baseCF = outerCF,
		}
		list[#list + 1] = {
			part = inner,
			kind = "pillar",
			birth = now,
			life = (life or 0.36) * 0.85,
			baseTrans = 0.12,
			baseSize = inner.Size,
			baseCF = outerCF,
		}
	end

	local function spawnSlashArc(STATE, cf, color, width, length, life)
		local folder = getDebrisFolder()
		local now = os.clock()
		local list = STATE.custom.debris
		local col = color or PALETTE.LIGHT_GOLD

		local arc = makeDebrisPart(folder, V(width or 5.4, 0.12, length or 1.4), col, Enum.Material.Neon, 0.14, "Normal")
		arc.CFrame = cf
		local edge = makeDebrisPart(folder, V((width or 5.4) * 0.86, 0.08, (length or 1.4) * 0.55), PALETTE.LIGHT_CORE, Enum.Material.Neon, 0.05, "Normal")
		edge.CFrame = cf * C(0, 0, -0.25)

		list[#list + 1] = {
			part = arc,
			kind = "arc",
			birth = now,
			life = life or 0.22,
			baseTrans = 0.14,
			baseSize = arc.Size,
			baseCF = cf,
		}
		list[#list + 1] = {
			part = edge,
			kind = "arc",
			birth = now,
			life = (life or 0.22) * 0.85,
			baseTrans = 0.05,
			baseSize = edge.Size,
			baseCF = edge.CFrame,
		}
	end

	local function spawnGroundCraterDebris(STATE, c, impactPos, radius, burstCount, accentColor)
		local folder = getDebrisFolder()
		local hit = raycastSurface(impactPos + V(0, 4.0, 0), V(0, -16.0, 0), { c, folder })
		local groundY = hit and hit.Position.Y or (impactPos.Y - 2.6)
		local groundColor = hit and hit.Instance and hit.Instance.Color or PALETTE.STONE_FALLBACK
		local groundMat = hit and hit.Instance and hit.Instance.Material or Enum.Material.Slate
		if groundMat == Enum.Material.Air or groundMat == Enum.Material.Water then
			groundMat = Enum.Material.Slate
		end

		local centerPos = V(impactPos.X, groundY, impactPos.Z)
		local now = os.clock()
		local list = STATE.custom.debris
		local glowCol = accentColor or PALETTE.LIGHT_GOLD

		for i = 1, 8 do
			local ang = (i / 8) * math.pi * 2 + (math.random() - 0.5) * 0.24
			local r = radius * (0.85 + math.random() * 0.26)
			local outDir = V(math.cos(ang), 0, math.sin(ang))
			local stonePos = centerPos + outDir * r + V(0, -0.06, 0)
			local sz = V(0.75 + math.random() * 0.55, 0.50 + math.random() * 0.42, 0.88 + math.random() * 0.60)
			local useGlow = (i % 2 == 0)
			local col = useGlow and glowCol or groundColor:Lerp(PALETTE.STONE_FALLBACK, 0.25)
			local mat = useGlow and Enum.Material.Neon or groundMat
			local part = makeDebrisPart(folder, sz, col, mat, useGlow and 0.18 or 0, "Wedge")
			local cf = C(stonePos, stonePos - outDir) * angles(-28 - math.random() * 16, (math.random() - 0.5) * 18, (math.random() - 0.5) * 20)
			part.CFrame = cf

			list[#list + 1] = {
				part = part,
				kind = "static",
				birth = now,
				life = 1.45 + math.random() * 0.40,
				baseTrans = useGlow and 0.18 or 0,
			}
		end

		for i = 1, burstCount do
			local ang = math.random() * math.pi * 2
			local horizSpeed = 12 + math.random() * 22
			local upSpeed = 20 + math.random() * 24
			local vel = V(math.cos(ang) * horizSpeed, upSpeed, math.sin(ang) * horizSpeed)
			local sz = V(0.28 + math.random() * 0.36, 0.22 + math.random() * 0.36, 0.34 + math.random() * 0.44)
			local isEnergy = (i % 3 == 0)
			local col = isEnergy and glowCol or groundColor:Lerp(Color3.new(0.25, 0.25, 0.28), math.random() * 0.25)
			local mat = isEnergy and Enum.Material.Neon or groundMat
			local part = makeDebrisPart(folder, sz, col, mat, isEnergy and 0.10 or 0, (i % 2 == 1) and "Wedge" or "Normal")
			local startPos = centerPos + V(math.cos(ang) * 0.7, 0.35, math.sin(ang) * 0.7)
			part.CFrame = C(startPos) * angles(math.random(0, 360), math.random(0, 360), math.random(0, 360))

			list[#list + 1] = {
				part = part,
				kind = "ballistic",
				pos = startPos,
				vel = vel,
				rot = V(math.random(-360, 360), math.random(-360, 360), math.random(-360, 360)),
				rotVel = V(math.random(-420, 420), math.random(-420, 420), math.random(-420, 420)),
				groundY = groundY + sz.Y * 0.35,
				birth = now,
				life = 1.05 + math.random() * 0.50,
				baseTrans = isEnergy and 0.10 or 0,
			}
		end
	end

	-------------------------------------------------------------------
	-- MODELAGEM ESCULPIDA DO GABRIEL (ELMO SALLET, AURÉOLA PONTA DE FLECHA,
	-- ARMADURA V-TAPERED, ASAS DUPLAS E ESPADAS JUSTICE & SPLENDOR)
	-- Convenção de WedgePart no Roblox (sempre verificada):
	--   angles(0, 0, 0)    -> rampa voltada para (+Y, -Z) [cima + frente]
	--   angles(0, 0, 180)  -> rampa voltada para (-Y, -Z) [baixo + frente]
	--   angles(0, 180, 0)  -> rampa voltada para (+Y, +Z) [cima + trás]
	--   angles(180, 0, 0)  -> rampa voltada para (-Y, +Z) [baixo + trás]
	-------------------------------------------------------------------
	local function getGabrielHeadSpecs()
		return {
			-- Pescoço & Gola/Gorgel Dourada em V
			{ partType = "Cylinder", tag = "Gab_static",     size = V(0.56, 0.34, 0.34), color = PALETTE.UNDERSUIT_BLACK, mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.44, 0.04) * angles(0, 0, 90) },
			{ partType = "Cylinder", tag = "Gab_gold",       size = V(0.14, 0.56, 0.56), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.52, 0.02) * angles(0, 0, 90) },
			{ partType = "Wedge",    tag = "Gab_gold",       size = V(0.32, 0.22, 0.20), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.48, -0.22) * angles(0, 0, 180) },

			-- Núcleo interno do crânio (preenche ângulos sem vazar nas laterais)
			{ partType = "Normal",   tag = "Gab_armorShade", size = V(0.62, 0.62, 0.64), color = PALETTE.ARMOR_SHADE,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0.04, 0.06) },

			-- Viseira Sallet Facetada em Ângulo Agudo (planos esquerdo & direito convergindo no centro)
			{ partType = "Normal",   tag = "Gab_armor",      size = V(0.38, 0.56, 0.14), color = PALETTE.ARMOR_SILVER,    mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.16, 0.04, -0.30) * angles(0, 22, 0) },
			{ partType = "Normal",   tag = "Gab_armor",      size = V(0.38, 0.56, 0.14), color = PALETTE.ARMOR_SILVER,    mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.16, 0.04, -0.30) * angles(0, -22, 0) },
			-- Laterais esculpidas do elmo + occipital inclinado para trás
			{ partType = "Normal",   tag = "Gab_armorShade", size = V(0.14, 0.58, 0.50), color = PALETTE.ARMOR_SHADE,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.34, 0.04, 0.04) * angles(0, -8, 0) },
			{ partType = "Normal",   tag = "Gab_armorShade", size = V(0.14, 0.58, 0.50), color = PALETTE.ARMOR_SHADE,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.34, 0.04, 0.04) * angles(0, 8, 0) },
			{ partType = "Wedge",    tag = "Gab_armorShade", size = V(0.64, 0.56, 0.24), color = PALETTE.ARMOR_SHADE,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0.06, 0.36) * angles(0, 180, 0) },

			-- Topo/Testa inclinada do elmo + nuca traseira pontuda (Sallet)
			{ partType = "Wedge",    tag = "Gab_armor",      size = V(0.64, 0.24, 0.34), color = PALETTE.ARMOR_SILVER,    mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0.40, -0.18) },
			{ partType = "Wedge",    tag = "Gab_armor",      size = V(0.64, 0.24, 0.38), color = PALETTE.ARMOR_SILVER,    mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0.40, 0.18) * angles(0, 180, 0) },

			-- Protetor de Queixo Triangular em V (angles(0, 0, 180) -> ponta voltada para baixo e frente!)
			{ partType = "Wedge",    tag = "Gab_armor",      size = V(0.34, 0.26, 0.24), color = PALETTE.ARMOR_SILVER,    mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.12, -0.28, -0.24) * angles(0, 22, 180) },
			{ partType = "Wedge",    tag = "Gab_armor",      size = V(0.34, 0.26, 0.24), color = PALETTE.ARMOR_SILVER,    mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.12, -0.28, -0.24) * angles(0, -22, 180) },
			{ partType = "Wedge",    tag = "Gab_gold",       size = V(0.16, 0.20, 0.14), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.32, -0.34) * angles(0, 0, 180) },

			-- Cruz Dourada (Árvore da Vida) embutida na crista frontal sem olhos
			{ partType = "Normal",   tag = "Gab_gold",       size = V(0.10, 0.72, 0.08), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0.06, -0.39) },
			{ partType = "Normal",   tag = "Gab_gold",       size = V(0.28, 0.10, 0.08), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.14, 0.13, -0.35) * angles(0, 22, 0) },
			{ partType = "Normal",   tag = "Gab_gold",       size = V(0.28, 0.10, 0.08), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.14, 0.13, -0.35) * angles(0, -22, 0) },
			{ partType = "Normal",   tag = "Gab_gold",       size = V(0.14, 0.14, 0.10), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0.13, -0.41) * angles(0, 0, 45) },

			-- 3 Fendas de Respiração por Bochecha (alinhadas ao plano de ±22°)
			{ partType = "Normal",   tag = "Gab_static",     size = V(0.15, 0.032, 0.05), color = PALETTE.VENT_DARK,      mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.19, -0.04, -0.34) * angles(0, 22, -12) },
			{ partType = "Normal",   tag = "Gab_static",     size = V(0.13, 0.032, 0.05), color = PALETTE.VENT_DARK,      mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.18, -0.11, -0.34) * angles(0, 22, -12) },
			{ partType = "Normal",   tag = "Gab_static",     size = V(0.11, 0.032, 0.05), color = PALETTE.VENT_DARK,      mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.17, -0.18, -0.33) * angles(0, 22, -12) },
			{ partType = "Normal",   tag = "Gab_static",     size = V(0.15, 0.032, 0.05), color = PALETTE.VENT_DARK,      mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.19, -0.04, -0.34) * angles(0, -22, 12) },
			{ partType = "Normal",   tag = "Gab_static",     size = V(0.13, 0.032, 0.05), color = PALETTE.VENT_DARK,      mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.18, -0.11, -0.34) * angles(0, -22, 12) },
			{ partType = "Normal",   tag = "Gab_static",     size = V(0.11, 0.032, 0.05), color = PALETTE.VENT_DARK,      mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.17, -0.18, -0.33) * angles(0, -22, 12) },

			-- Coroa / Faixa Craniana Ornamentada + Crista Dorsal
			{ partType = "Normal",   tag = "Gab_gold",       size = V(0.10, 0.11, 0.68), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.36, 0.25, 0.04) * angles(0, -8, 0) },
			{ partType = "Normal",   tag = "Gab_gold",       size = V(0.10, 0.11, 0.68), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.36, 0.25, 0.04) * angles(0, 8, 0) },
			{ partType = "Normal",   tag = "Gab_gold",       size = V(0.68, 0.11, 0.10), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0.25, 0.36) },
			{ partType = "Normal",   tag = "Gab_gold",       size = V(0.10, 0.18, 0.72), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0.50, 0.00) },
		}
	end

	local function getGabrielHaloSpecs()
		-- Auréola Pontiaguda em Forma de Ponta de Flecha (grande e nítida atrás da cabeça/ombros)
		return {
			-- Braços diagonais externos (brilho translúcido) + espinhas internas nítidas
			{ partType = "Normal", tag = "Gab_haloOut", size = V(0.16, 2.38, 0.10), color = PALETTE.HALO_CYAN,   mat = Enum.Material.Neon, trans = 0.22, relCF = C(-0.56, 0.24, 0) * angles(0, 0, -25), light = true, lightColor = PALETTE.HALO_CYAN },
			{ partType = "Normal", tag = "Gab_haloOut", size = V(0.16, 2.38, 0.10), color = PALETTE.HALO_CYAN,   mat = Enum.Material.Neon, trans = 0.22, relCF = C(0.56, 0.24, 0) * angles(0, 0, 25) },
			{ partType = "Normal", tag = "Gab_haloIn",  size = V(0.07, 2.28, 0.06), color = PALETTE.LIGHT_CORE,  mat = Enum.Material.Neon, trans = 0.02, relCF = C(-0.56, 0.24, -0.02) * angles(0, 0, -25) },
			{ partType = "Normal", tag = "Gab_haloIn",  size = V(0.07, 2.28, 0.06), color = PALETTE.LIGHT_CORE,  mat = Enum.Material.Neon, trans = 0.02, relCF = C(0.56, 0.24, -0.02) * angles(0, 0, 25) },

			-- Ápice pontiagudo superior da ponta de flecha
			{ partType = "Normal", tag = "Gab_haloIn",  size = V(0.18, 0.36, 0.08), color = PALETTE.LIGHT_CORE,  mat = Enum.Material.Neon, trans = 0.02, relCF = C(0, 1.38, -0.01) * angles(0, 0, 45) },
			-- Pontas inferiores externas abertas (serifas da flecha)
			{ partType = "Normal", tag = "Gab_haloOut", size = V(0.32, 0.12, 0.09), color = PALETTE.HALO_CYAN,   mat = Enum.Material.Neon, trans = 0.14, relCF = C(-1.08, -0.82, 0) * angles(0, 0, 18) },
			{ partType = "Normal", tag = "Gab_haloOut", size = V(0.32, 0.12, 0.09), color = PALETTE.HALO_CYAN,   mat = Enum.Material.Neon, trans = 0.14, relCF = C(1.08, -0.82, 0) * angles(0, 0, -18) },

			-- Barra horizontal inferior com runas angélicas + losango central
			{ partType = "Normal", tag = "Gab_haloOut", size = V(2.04, 0.12, 0.09), color = PALETTE.HALO_CYAN,   mat = Enum.Material.Neon, trans = 0.14, relCF = C(0, -0.62, 0) },
			{ partType = "Normal", tag = "Gab_haloIn",  size = V(1.94, 0.05, 0.06), color = PALETTE.LIGHT_CORE,  mat = Enum.Material.Neon, trans = 0.02, relCF = C(0, -0.62, -0.02) },
			{ partType = "Normal", tag = "Gab_haloIn",  size = V(0.24, 0.24, 0.07), color = PALETTE.LIGHT_CORE,  mat = Enum.Material.Neon, trans = 0.00, relCF = C(0, -0.06, -0.02) * angles(0, 0, 45) },
			-- Marcas rúnicas verticais ao longo da base
			{ partType = "Normal", tag = "Gab_emissive",size = V(0.05, 0.18, 0.08), color = PALETTE.GOLD_BRIGHT, mat = Enum.Material.Neon, trans = 0.04, relCF = C(-0.58, -0.62, -0.01) },
			{ partType = "Normal", tag = "Gab_emissive",size = V(0.05, 0.14, 0.08), color = PALETTE.GOLD_BRIGHT, mat = Enum.Material.Neon, trans = 0.04, relCF = C(-0.28, -0.62, -0.01) },
			{ partType = "Normal", tag = "Gab_emissive",size = V(0.05, 0.22, 0.08), color = PALETTE.GOLD_BRIGHT, mat = Enum.Material.Neon, trans = 0.04, relCF = C(0.00, -0.62, -0.01) },
			{ partType = "Normal", tag = "Gab_emissive",size = V(0.05, 0.14, 0.08), color = PALETTE.GOLD_BRIGHT, mat = Enum.Material.Neon, trans = 0.04, relCF = C(0.28, -0.62, -0.01) },
			{ partType = "Normal", tag = "Gab_emissive",size = V(0.05, 0.18, 0.08), color = PALETTE.GOLD_BRIGHT, mat = Enum.Material.Neon, trans = 0.04, relCF = C(0.58, -0.62, -0.01) },
		}
	end

	local function getGabrielChestSpecs()
		return {
			-- Núcleo da couraça V-tapered + chanfros peitorais com inclinação correta para baixo/frente
			{ partType = "Normal",   tag = "Gab_armor",      size = V(1.66, 0.84, 0.72), color = PALETTE.ARMOR_SILVER, mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0.14, 0.02) },
			{ partType = "Wedge",    tag = "Gab_armor",      size = V(0.76, 0.56, 0.24), color = PALETTE.ARMOR_SILVER, mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.42, 0.16, -0.34) * angles(0, 14, 180) },
			{ partType = "Wedge",    tag = "Gab_armor",      size = V(0.76, 0.56, 0.24), color = PALETTE.ARMOR_SILVER, mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.42, 0.16, -0.34) * angles(0, -14, 180) },
			-- Trapézio superior ligando pescoço aos ombros
			{ partType = "Wedge",    tag = "Gab_armorShade", size = V(0.56, 0.26, 0.62), color = PALETTE.ARMOR_SHADE,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.56, 0.60, 0.02) * angles(0, 90, 0) },
			{ partType = "Wedge",    tag = "Gab_armorShade", size = V(0.56, 0.26, 0.62), color = PALETTE.ARMOR_SHADE,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.56, 0.60, 0.02) * angles(0, -90, 0) },
			-- Laterais inclinadas da caixa torácica afunilando para o abdômen (sem degrau quadrado!)
			{ partType = "Wedge",    tag = "Gab_armorShade", size = V(0.68, 0.76, 0.30), color = PALETTE.ARMOR_SHADE,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.84, 0.08, 0.02) * angles(0, 90, 180) },
			{ partType = "Wedge",    tag = "Gab_armorShade", size = V(0.68, 0.76, 0.30), color = PALETTE.ARMOR_SHADE,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.84, 0.08, 0.02) * angles(0, -90, 180) },
			-- Placa dorsal afunilada para trás/baixo
			{ partType = "Wedge",    tag = "Gab_armorShade", size = V(1.36, 0.66, 0.24), color = PALETTE.ARMOR_SHADE,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0.12, 0.42) * angles(180, 0, 0) },

			-- Medalhão Circular Angélico no Peito + Filigrana em Cruz
			{ partType = "Cylinder", tag = "Gab_gold",       size = V(0.10, 0.60, 0.60), color = PALETTE.GOLD_BRIGHT,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0.20, -0.39) * angles(0, 90, 0) },
			{ partType = "Cylinder", tag = "Gab_goldDeep",   size = V(0.12, 0.42, 0.42), color = PALETTE.GOLD_DEEP,    mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0.20, -0.40) * angles(0, 90, 0) },
			{ partType = "Cylinder", tag = "Gab_emissive",   size = V(0.14, 0.20, 0.20), color = PALETTE.WING_CYAN,    mat = Enum.Material.Neon,          trans = 0.04, relCF = C(0, 0.20, -0.41) * angles(0, 90, 0) },
			{ partType = "Normal",   tag = "Gab_gold",       size = V(0.09, 0.80, 0.08), color = PALETTE.GOLD_BRIGHT,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0.16, -0.42) },

			-- Colarinho Dourado + Suporte Dorsal das Asas em V
			{ partType = "Normal",   tag = "Gab_gold",       size = V(0.88, 0.12, 0.62), color = PALETTE.GOLD_BRIGHT,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0.56, 0.02) },
			{ partType = "Normal",   tag = "Gab_gold",       size = V(0.46, 0.68, 0.16), color = PALETTE.GOLD_BRIGHT,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0.18, 0.46) },
			{ partType = "Wedge",    tag = "Gab_gold",       size = V(0.18, 0.46, 0.26), color = PALETTE.GOLD_BRIGHT,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.30, 0.28, 0.48) * angles(0, 90, -14) },
			{ partType = "Wedge",    tag = "Gab_gold",       size = V(0.18, 0.46, 0.26), color = PALETTE.GOLD_BRIGHT,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.30, 0.28, 0.48) * angles(0, -90, 14) },

			-- Seis Tassetas / Pingentes Sob o Peitoral (3 Esq, 3 Dir) com pontas angulares corretas
			{ partType = "Wedge",    tag = "Gab_gold",       size = V(0.16, 0.36, 0.08), color = PALETTE.GOLD_BRIGHT,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.28, -0.34, -0.32) * angles(-10, 8, 180) },
			{ partType = "Wedge",    tag = "Gab_armor",      size = V(0.16, 0.40, 0.08), color = PALETTE.ARMOR_SILVER, mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.50, -0.36, -0.28) * angles(-10, 16, 180) },
			{ partType = "Wedge",    tag = "Gab_gold",       size = V(0.16, 0.34, 0.08), color = PALETTE.GOLD_BRIGHT,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.70, -0.32, -0.18) * angles(-8, 28, 180) },
			{ partType = "Wedge",    tag = "Gab_gold",       size = V(0.16, 0.36, 0.08), color = PALETTE.GOLD_BRIGHT,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.28, -0.34, -0.32) * angles(-10, -8, 180) },
			{ partType = "Wedge",    tag = "Gab_armor",      size = V(0.16, 0.40, 0.08), color = PALETTE.ARMOR_SILVER, mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.50, -0.36, -0.28) * angles(-10, -16, 180) },
			{ partType = "Wedge",    tag = "Gab_gold",       size = V(0.16, 0.34, 0.08), color = PALETTE.GOLD_BRIGHT,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.70, -0.32, -0.18) * angles(-8, -28, 180) },
		}
	end

	local function getGabrielAbdomenSpecs()
		return {
			-- Abdômen atlético preto com laterais chanfradas + filigrana dourada 3D
			{ partType = "Normal", tag = "Gab_static",   size = V(1.08, 0.84, 0.56), color = PALETTE.UNDERSUIT_BLACK, mat = Enum.Material.SmoothPlastic, trans = 0, relCF = ID_CF },
			{ partType = "Wedge",  tag = "Gab_static",   size = V(0.54, 0.82, 0.18), color = PALETTE.UNDERSUIT_BLACK, mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.56, 0, 0) * angles(0, 90, 0) },
			{ partType = "Wedge",  tag = "Gab_static",   size = V(0.54, 0.82, 0.18), color = PALETTE.UNDERSUIT_BLACK, mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.56, 0, 0) * angles(0, -90, 0) },
			{ partType = "Normal", tag = "Gab_gold",     size = V(0.09, 0.80, 0.08), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0.02, -0.27) },
			{ partType = "Normal", tag = "Gab_gold",     size = V(0.42, 0.07, 0.08), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.22, 0.18, -0.26) * angles(0, 0, -24) },
			{ partType = "Normal", tag = "Gab_gold",     size = V(0.42, 0.07, 0.08), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.22, 0.18, -0.26) * angles(0, 0, 24) },
			{ partType = "Normal", tag = "Gab_gold",     size = V(0.38, 0.07, 0.08), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.20, -0.06, -0.26) * angles(0, 0, -24) },
			{ partType = "Normal", tag = "Gab_gold",     size = V(0.38, 0.07, 0.08), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.20, -0.06, -0.26) * angles(0, 0, 24) },
			{ partType = "Normal", tag = "Gab_gold",     size = V(0.11, 0.78, 0.08), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0.02, 0.27) },
			{ partType = "Normal", tag = "Gab_goldDeep", size = V(0.46, 0.08, 0.08), color = PALETTE.GOLD_DEEP,       mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.10, 0.27) },
		}
	end

	local function getGabrielPelvisSpecs()
		return {
			-- Cinto Dourado com Fivela Elipsoide & Núcleo Brilhante
			{ partType = "Normal", tag = "Gab_static",     size = V(1.18, 0.44, 0.62), color = PALETTE.UNDERSUIT_BLACK, mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0.02, 0) },
			{ partType = "Normal", tag = "Gab_gold",       size = V(1.26, 0.17, 0.68), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0.14, 0) },
			{ partType = "Ball",   tag = "Gab_gold",       size = V(0.38, 0.24, 0.14), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0.14, -0.34) },
			{ partType = "Ball",   tag = "Gab_emissive",   size = V(0.18, 0.12, 0.10), color = PALETTE.WING_CYAN,       mat = Enum.Material.Neon,          trans = 0.04, relCF = C(0, 0.14, -0.37) },

			-- Tanga / Estola Azul-Petróleo (Frente & Verso com ponta em V correta)
			{ partType = "Normal", tag = "Gab_static",     size = V(0.46, 0.84, 0.07), color = PALETTE.LOINCLOTH_TEAL,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.32, -0.35) * angles(-7, 0, 0) },
			{ partType = "Wedge",  tag = "Gab_static",     size = V(0.46, 0.26, 0.07), color = PALETTE.LOINCLOTH_TEAL,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.86, -0.41) * angles(-7, 0, 180) },
			{ partType = "Normal", tag = "Gab_gold",       size = V(0.06, 0.82, 0.08), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.32, -0.36) * angles(-7, 0, 0) },
			{ partType = "Normal", tag = "Gab_gold",       size = V(0.48, 0.06, 0.08), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.72, -0.39) * angles(-7, 0, 0) },
			{ partType = "Normal", tag = "Gab_static",     size = V(0.52, 0.92, 0.07), color = PALETTE.LOINCLOTH_TEAL,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.36, 0.35) * angles(8, 0, 0) },
			{ partType = "Wedge",  tag = "Gab_static",     size = V(0.52, 0.24, 0.07), color = PALETTE.LOINCLOTH_TEAL,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.92, 0.42) * angles(188, 0, 0) },

			-- Saia de Batalha Plissada em 360° (frente-lateral, laterais, trás-lateral sem frestas)
			{ partType = "Normal", tag = "Gab_static",     size = V(0.38, 0.72, 0.07), color = PALETTE.SKIRT_CHARCOAL,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.44, -0.26, -0.28) * angles(-8, 28, -10) },
			{ partType = "Normal", tag = "Gab_static",     size = V(0.38, 0.72, 0.07), color = PALETTE.SKIRT_CHARCOAL,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.44, -0.26, -0.28) * angles(-8, -28, 10) },
			{ partType = "Normal", tag = "Gab_static",     size = V(0.52, 0.74, 0.07), color = PALETTE.SKIRT_CHARCOAL,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.62, -0.26, 0.02) * angles(0, 90, 12) },
			{ partType = "Normal", tag = "Gab_static",     size = V(0.52, 0.74, 0.07), color = PALETTE.SKIRT_CHARCOAL,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.62, -0.26, 0.02) * angles(0, -90, -12) },
			{ partType = "Normal", tag = "Gab_static",     size = V(0.42, 0.74, 0.07), color = PALETTE.SKIRT_CHARCOAL,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.44, -0.26, 0.30) * angles(8, -26, -10) },
			{ partType = "Normal", tag = "Gab_static",     size = V(0.42, 0.74, 0.07), color = PALETTE.SKIRT_CHARCOAL,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.44, -0.26, 0.30) * angles(8, 26, 10) },

			-- Escarcelas / Faulds Metálicas Prateadas e Douradas sobre os Quadris
			{ partType = "Wedge",  tag = "Gab_armor",      size = V(0.46, 0.56, 0.14), color = PALETTE.ARMOR_SILVER,    mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.66, -0.14, 0.00) * angles(0, 90, 168) },
			{ partType = "Wedge",  tag = "Gab_armor",      size = V(0.46, 0.56, 0.14), color = PALETTE.ARMOR_SILVER,    mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.66, -0.14, 0.00) * angles(0, -90, 192) },
			{ partType = "Normal", tag = "Gab_gold",       size = V(0.08, 0.50, 0.44), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.68, -0.12, 0.00) * angles(0, 0, -12) },
			{ partType = "Normal", tag = "Gab_gold",       size = V(0.08, 0.50, 0.44), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.68, -0.12, 0.00) * angles(0, 0, 12) },

			-- Bainhas Gêmeas Retangulares no Quadril Direito ("Justice is Splendor" / "Splendor is Justice")
			{ partType = "Normal", tag = "Gab_static",     size = V(0.11, 0.20, 2.02), color = PALETTE.SCABBARD_BLACK,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.76, -0.22, 0.38) * angles(-22, -10, 0) },
			{ partType = "Normal", tag = "Gab_gold",       size = V(0.13, 0.06, 1.88), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.77, -0.22, 0.38) * angles(-22, -10, 0) },
			{ partType = "Normal", tag = "Gab_static",     size = V(0.11, 0.20, 2.02), color = PALETTE.SCABBARD_BLACK,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.72, -0.38, 0.46) * angles(-32, -8, 0) },
			{ partType = "Normal", tag = "Gab_gold",       size = V(0.13, 0.06, 1.88), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.73, -0.38, 0.46) * angles(-32, -8, 0) },
		}
	end

	local function getGabrielScabbardHiltSpecs()
		return {
			-- Empunhaduras de Justice & Splendor saindo das bainhas (ocultas quando sacadas em Enraged/Ecstasy)
			{ partType = "Normal", tag = "Gab_gold",     size = V(0.09, 0.14, 0.44), color = PALETTE.GOLD_BRIGHT,    mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.76, 0.14, -0.60) * angles(-22, -10, 0) },
			{ partType = "Normal", tag = "Gab_gold",     size = V(0.10, 0.44, 0.10), color = PALETTE.GOLD_BRIGHT,    mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.76, 0.10, -0.46) * angles(-22, -10, 0) },
			{ partType = "Normal", tag = "Gab_emissive", size = V(0.12, 0.12, 0.12), color = PALETTE.JUSTICE_BLADE,  mat = Enum.Material.Neon,          trans = 0.04, relCF = C(0.76, 0.24, -0.84) * angles(-22, -10, 0) },

			{ partType = "Normal", tag = "Gab_emissive", size = V(0.09, 0.14, 0.44), color = PALETTE.JUSTICE_BLADE,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.72, 0.12, -0.46) * angles(-32, -8, 0) },
			{ partType = "Normal", tag = "Gab_gold",     size = V(0.10, 0.44, 0.10), color = PALETTE.GOLD_BRIGHT,    mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.72, 0.06, -0.32) * angles(-32, -8, 0) },
			{ partType = "Normal", tag = "Gab_gold",     size = V(0.12, 0.12, 0.12), color = PALETTE.SPLENDOR_BLADE, mat = Enum.Material.Neon,          trans = 0.04, relCF = C(0.72, 0.26, -0.66) * angles(-32, -8, 0) },
		}
	end

	local function getGabrielUpperArmSpecs(side)
		-- Lado Direito (side = 1); espelhado automaticamente para a Esquerda
		local rightSpecs = {
			-- Ombreira Dourada Alada em 3 Camadas
			{ partType = "Normal", tag = "Gab_gold",       size = V(0.64, 0.42, 0.68), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.10, 0.04, 0) * angles(0, 0, -10) },
			{ partType = "Wedge",  tag = "Gab_gold",       size = V(0.58, 0.44, 0.56), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.24, 0.34, 0) * angles(0, -90, 22) },
			{ partType = "Wedge",  tag = "Gab_armor",      size = V(0.52, 0.28, 0.42), color = PALETTE.ARMOR_SILVER,    mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.14, 0.22, 0) * angles(0, -90, 10) },
			{ partType = "Normal", tag = "Gab_goldDeep",   size = V(0.56, 0.16, 0.60), color = PALETTE.GOLD_DEEP,       mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.08, -0.20, 0) * angles(0, 0, -12) },

			-- Bíceps do Traje Preto + Bracelete Dourado + Cotoveleira Pontuda
			{ partType = "Cylinder", tag = "Gab_static",   size = V(0.96, 0.40, 0.40), color = PALETTE.UNDERSUIT_BLACK, mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.54, 0) * angles(0, 0, 90) },
			{ partType = "Cylinder", tag = "Gab_gold",     size = V(0.14, 0.44, 0.44), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.58, 0) * angles(0, 0, 90) },
			{ partType = "Ball",   tag = "Gab_gold",       size = V(0.36, 0.36, 0.36), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -GAB_UPPER_ARM_LEN, 0.04) },
			{ partType = "Wedge",  tag = "Gab_armor",      size = V(0.30, 0.28, 0.22), color = PALETTE.ARMOR_SILVER,    mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.04, -GAB_UPPER_ARM_LEN + 0.08, 0.16) * angles(0, 180, 0) },
		}
		if side == 1 then return rightSpecs end
		local leftSpecs = {}
		for _, sp in ipairs(rightSpecs) do
			leftSpecs[#leftSpecs + 1] = {
				partType = sp.partType, tag = sp.tag, size = sp.size, color = sp.color, mat = sp.mat, trans = sp.trans,
				relCF = mirrorRelCF(sp.relCF),
			}
		end
		return leftSpecs
	end

	local function getGabrielForearmSpecs(side)
		local rightSpecs = {
			-- Manopla Dourada Esculpida até o Cotovelo + Lâmina Lateral do Braçal (voltada para fora!)
			{ partType = "Normal",   tag = "Gab_gold",     size = V(0.38, 0.94, 0.40), color = PALETTE.GOLD_BRIGHT,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.50, 0) },
			{ partType = "Normal",   tag = "Gab_armor",    size = V(0.22, 0.74, 0.44), color = PALETTE.ARMOR_SILVER, mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.02, -0.50, 0) },
			{ partType = "Wedge",    tag = "Gab_gold",     size = V(0.24, 0.80, 0.16), color = PALETTE.GOLD_BRIGHT,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.22, -0.44, 0.02) * angles(0, -90, 0) },
			{ partType = "Normal",   tag = "Gab_goldDeep", size = V(0.42, 0.14, 0.44), color = PALETTE.GOLD_DEEP,    mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.94, 0) },
			{ partType = "Normal",   tag = "Gab_emissive", size = V(0.07, 0.56, 0.07), color = PALETTE.WING_CYAN,    mat = Enum.Material.Neon,          trans = 0.04, relCF = C(0.18, -0.50, -0.10) },
		}
		if side == 1 then return rightSpecs end
		local leftSpecs = {}
		for _, sp in ipairs(rightSpecs) do
			leftSpecs[#leftSpecs + 1] = {
				partType = sp.partType, tag = sp.tag, size = sp.size, color = sp.color, mat = sp.mat, trans = sp.trans,
				relCF = mirrorRelCF(sp.relCF),
			}
		end
		return leftSpecs
	end

	local function getGabrielHandSpecs(side)
		local rightSpecs = {
			{ partType = "Normal", tag = "Gab_gold",   size = V(0.30, 0.24, 0.32), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.14, 0) },
			{ partType = "Normal", tag = "Gab_armor",  size = V(0.32, 0.10, 0.34), color = PALETTE.ARMOR_SILVER,    mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.02, -0.22, -0.02) },
			{ partType = "Normal", tag = "Gab_gold",   size = V(0.28, 0.12, 0.18), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.30, -0.10) * angles(-26, 0, 0) },
			{ partType = "Normal", tag = "Gab_static", size = V(0.10, 0.20, 0.11), color = PALETTE.UNDERSUIT_BLACK, mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(-0.16, -0.20, -0.13) * angles(-34, 0, 26) },
		}
		if side == 1 then return rightSpecs end
		local leftSpecs = {}
		for _, sp in ipairs(rightSpecs) do
			leftSpecs[#leftSpecs + 1] = {
				partType = sp.partType, tag = sp.tag, size = sp.size, color = sp.color, mat = sp.mat, trans = sp.trans,
				relCF = mirrorRelCF(sp.relCF),
			}
		end
		return leftSpecs
	end

	local function getGabrielThighSpecs(side)
		local rightSpecs = {
			-- Coxa do traje preto + placa frontal da coxa (cuisse) apontando corretamente para baixo/frente
			{ partType = "Cylinder", tag = "Gab_static",   size = V(1.16, 0.50, 0.50), color = PALETTE.UNDERSUIT_BLACK, mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.58, 0) * angles(0, 0, 90) },
			{ partType = "Normal",   tag = "Gab_gold",     size = V(0.08, 0.94, 0.50), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.22, -0.56, 0) },
			{ partType = "Wedge",    tag = "Gab_armor",    size = V(0.42, 0.70, 0.18), color = PALETTE.ARMOR_SILVER,    mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.78, -0.22) * angles(0, 0, 180) },
			{ partType = "Cylinder", tag = "Gab_goldDeep", size = V(0.14, 0.52, 0.52), color = PALETTE.GOLD_DEEP,       mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -1.06, 0) * angles(0, 0, 90) },
			{ partType = "Ball",     tag = "Gab_gold",     size = V(0.36, 0.36, 0.36), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -GAB_THIGH_LEN, 0) },
		}
		if side == 1 then return rightSpecs end
		local leftSpecs = {}
		for _, sp in ipairs(rightSpecs) do
			leftSpecs[#leftSpecs + 1] = {
				partType = sp.partType, tag = sp.tag, size = sp.size, color = sp.color, mat = sp.mat, trans = sp.trans,
				relCF = mirrorRelCF(sp.relCF),
			}
		end
		return leftSpecs
	end

	local function getGabrielShinSpecs(side)
		local rightSpecs = {
			-- Joelheira Alada Dourada + Caneleira Esculpida (greaves)
			{ partType = "Wedge",    tag = "Gab_gold",     size = V(0.32, 0.28, 0.22), color = PALETTE.GOLD_BRIGHT,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0.08, -0.22) },
			{ partType = "Wedge",    tag = "Gab_gold",     size = V(0.32, 0.24, 0.22), color = PALETTE.GOLD_BRIGHT,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.18, -0.22) * angles(0, 0, 180) },
			{ partType = "Wedge",    tag = "Gab_gold",     size = V(0.22, 0.36, 0.14), color = PALETTE.GOLD_BRIGHT,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0.22, 0.08, 0) * angles(0, -90, 16) },
			{ partType = "Normal",   tag = "Gab_gold",     size = V(0.42, 1.12, 0.44), color = PALETTE.GOLD_BRIGHT,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.60, 0) },
			{ partType = "Wedge",    tag = "Gab_armor",    size = V(0.24, 0.96, 0.18), color = PALETTE.ARMOR_SILVER, mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.62, -0.22) * angles(0, 0, 180) },
			{ partType = "Wedge",    tag = "Gab_goldDeep", size = V(0.28, 0.62, 0.20), color = PALETTE.GOLD_DEEP,    mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.44, 0.22) * angles(180, 0, 0) },
			{ partType = "Normal",   tag = "Gab_gold",     size = V(0.46, 0.14, 0.48), color = PALETTE.GOLD_BRIGHT,  mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -GAB_SHIN_LEN + 0.06, 0) },
		}
		if side == 1 then return rightSpecs end
		local leftSpecs = {}
		for _, sp in ipairs(rightSpecs) do
			leftSpecs[#leftSpecs + 1] = {
				partType = sp.partType, tag = sp.tag, size = sp.size, color = sp.color, mat = sp.mat, trans = sp.trans,
				relCF = mirrorRelCF(sp.relCF),
			}
		end
		return leftSpecs
	end

	local function getGabrielFootSpecs()
		return {
			-- Sabaton Angélico Pontiagudo (sola alinhada exatamente em Y = -0.38)
			{ partType = "Normal", tag = "Gab_gold",   size = V(0.36, 0.18, 0.46), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.10, -0.02) },
			{ partType = "Wedge",  tag = "Gab_armor",  size = V(0.34, 0.20, 0.44), color = PALETTE.ARMOR_SILVER,    mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.18, -0.36) },
			{ partType = "Wedge",  tag = "Gab_gold",   size = V(0.28, 0.14, 0.34), color = PALETTE.GOLD_BRIGHT,     mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.31, -0.64) },
			{ partType = "Normal", tag = "Gab_static", size = V(0.36, 0.07, 0.72), color = PALETTE.UNDERSUIT_BLACK, mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.345, -0.22) },
		}
	end

	local function getGabrielWingSpecs()
		-- 6 Plumas de Luz Translúcidas de Grande Envergadura (~10.5 studs) + Longarina Dourada/Ciano
		-- Cada pena é esculpida com dupla cunha (espigão afiado na base e na ponta!) + nervura central luminosa
		local wingDefs = {
			{ key = "wingL1", side = -1, len = 5.40, width = 0.76, hasSpar = true },
			{ key = "wingL2", side = -1, len = 4.60, width = 0.64, hasSpar = false },
			{ key = "wingL3", side = -1, len = 3.55, width = 0.52, hasSpar = false },
			{ key = "wingR1", side = 1,  len = 5.40, width = 0.76, hasSpar = true },
			{ key = "wingR2", side = 1,  len = 4.60, width = 0.64, hasSpar = false },
			{ key = "wingR3", side = 1,  len = 3.55, width = 0.52, hasSpar = false },
		}
		local specs = {}
		for _, w in ipairs(wingDefs) do
			local halfW = w.width * 0.5
			-- Borda superior da pena (afunila para trás +Z e para cima +Y? Não: flat bottom em y=0, inclinando até a ponta +Z!)
			specs[#specs + 1] = {
				key = w.key,
				partType = "Wedge",
				tag = "Gab_wingOut",
				size = V(0.07, halfW, w.len),
				color = PALETTE.WING_CYAN,
				mat = Enum.Material.Neon,
				trans = 0.30,
				relCF = C(0, halfW * 0.5, w.len * 0.5) * angles(0, 180, 0),
			}
			-- Borda inferior simétrica da pena (encontra exatamente na linha central y = 0 formando ponta de espada!)
			specs[#specs + 1] = {
				key = w.key,
				partType = "Wedge",
				tag = "Gab_wingOut",
				size = V(0.07, halfW, w.len),
				color = PALETTE.WING_CYAN,
				mat = Enum.Material.Neon,
				trans = 0.30,
				relCF = C(0, -halfW * 0.5, w.len * 0.5) * angles(180, 0, 0),
			}
			-- Nervura Central Brilhante (muda para DOURADO no modo Ecstasy!)
			specs[#specs + 1] = {
				key = w.key,
				partType = "Normal",
				tag = "Gab_wingIn",
				size = V(0.10, w.width * 0.16, w.len * 0.86),
				color = PALETTE.WING_CYAN_DEEP,
				mat = Enum.Material.Neon,
				trans = 0.06,
				relCF = C(0, 0, w.len * 0.44),
			}
			-- Ombro/Longarina luminosa da asa superior principal
			if w.hasSpar then
				specs[#specs + 1] = {
					key = w.key,
					partType = "Normal",
					tag = "Gab_wingIn",
					size = V(0.14, 0.22, w.len * 0.48),
					color = PALETTE.WING_CYAN_DEEP,
					mat = Enum.Material.Neon,
					trans = 0.04,
					relCF = C(0, halfW * 0.55, w.len * 0.22) * angles(-6, 0, 0),
				}
			end
		end
		return specs
	end

	local function getLightRapierSpecs()
		-- Florete / Sabre de Luz Dourado (usado no combo LMB de Judge of Hell sem sacar Justice & Splendor!)
		return {
			{ key = "rapier", partType = "Cylinder", tag = "Gab_static", size = V(0.68, 0.09, 0.09), color = PALETTE.LIGHT_GOLD, mat = Enum.Material.Neon, trans = 0.04, relCF = C(0, 0, 0.12) * angles(0, 90, 0) },
			{ key = "rapier", partType = "Ball",     tag = "Gab_static", size = V(0.18, 0.18, 0.18), color = PALETTE.LIGHT_CORE, mat = Enum.Material.Neon, trans = 0.00, relCF = C(0, 0, 0.48) },
			-- Guarda em arco curvo + lâmina fina e ponta dupla simétrica
			{ partType = "Normal", key = "rapier", tag = "Gab_static", size = V(0.12, 0.62, 0.12), color = PALETTE.LIGHT_GOLD, mat = Enum.Material.Neon, trans = 0.04, relCF = C(0, 0, -0.22) },
			{ partType = "Normal", key = "rapier", tag = "Gab_static", size = V(0.06, 0.16, 2.55), color = PALETTE.LIGHT_GOLD, mat = Enum.Material.Neon, trans = 0.12, relCF = C(0, 0, -1.52) },
			{ partType = "Normal", key = "rapier", tag = "Gab_static", size = V(0.08, 0.07, 2.45), color = PALETTE.LIGHT_CORE, mat = Enum.Material.Neon, trans = 0.00, relCF = C(0, 0, -1.48) },
			{ partType = "Wedge",  key = "rapier", tag = "Gab_static", size = V(0.06, 0.08, 0.72), color = PALETTE.LIGHT_CORE, mat = Enum.Material.Neon, trans = 0.00, relCF = C(0, 0.04, -3.15) },
			{ partType = "Wedge",  key = "rapier", tag = "Gab_static", size = V(0.06, 0.08, 0.72), color = PALETTE.LIGHT_CORE, mat = Enum.Material.Neon, trans = 0.00, relCF = C(0, -0.04, -3.15) * angles(0, 0, 180) },
		}
	end

	local function getSwordSpecs(keyName, bladeCol, edgeCol, guardCol)
		-- Justice & Splendor (Ato II): punho com pomo em gancho, guarda espiral e lâmina dupla biselada
		return {
			{ key = keyName, partType = "Cylinder", tag = "Gab_static", size = V(0.68, 0.10, 0.10), color = PALETTE.SCABBARD_BLACK, mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0, 0.12) * angles(0, 90, 0) },
			-- Pomo em gancho (hooked pommel)
			{ key = keyName, partType = "Wedge",    tag = "Gab_gold",   size = V(0.12, 0.24, 0.26), color = PALETTE.GOLD_BRIGHT,    mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0.06, 0.56) * angles(0, 180, 0) },
			-- Guarda em espiral esculpida (spiral crossguard)
			{ key = keyName, partType = "Normal",   tag = "Gab_static", size = V(0.12, 0.78, 0.12), color = guardCol,               mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0, -0.24) * angles(12, 0, 0) },
			{ key = keyName, partType = "Wedge",    tag = "Gab_static", size = V(0.12, 0.24, 0.24), color = guardCol,               mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, 0.38, -0.34) },
			{ key = keyName, partType = "Wedge",    tag = "Gab_static", size = V(0.12, 0.24, 0.24), color = guardCol,               mat = Enum.Material.SmoothPlastic, trans = 0, relCF = C(0, -0.38, -0.14) * angles(180, 0, 0) },
			-- Lâmina radiante + canal central brilhante + ponta dupla simétrica
			{ key = keyName, partType = "Normal",   tag = "Gab_static", size = V(0.07, 0.26, 2.74), color = bladeCol,               mat = Enum.Material.Neon,          trans = 0.06, relCF = C(0, 0, -1.66) },
			{ key = keyName, partType = "Normal",   tag = "Gab_static", size = V(0.09, 0.10, 2.58), color = edgeCol,                mat = Enum.Material.Neon,          trans = 0.00, relCF = C(0, 0, -1.58) },
			{ key = keyName, partType = "Wedge",    tag = "Gab_static", size = V(0.07, 0.13, 0.72), color = edgeCol,                mat = Enum.Material.Neon,          trans = 0.00, relCF = C(0, 0.065, -3.38) },
			{ key = keyName, partType = "Wedge",    tag = "Gab_static", size = V(0.07, 0.13, 0.72), color = edgeCol,                mat = Enum.Material.Neon,          trans = 0.00, relCF = C(0, -0.065, -3.38) * angles(0, 0, 180) },
		}
	end

	local function getSpearSpecs()
		return {
			{ key = "spear", partType = "Cylinder", tag = "Gab_static", size = V(6.60, 0.14, 0.14), color = PALETTE.LIGHT_GOLD, mat = Enum.Material.Neon, trans = 0.06, relCF = C(0, 0, -1.40) * angles(0, 90, 0), light = true, lightColor = PALETTE.LIGHT_GOLD },
			{ key = "spear", partType = "Normal",   tag = "Gab_static", size = V(0.22, 0.22, 5.20), color = PALETTE.LIGHT_CORE, mat = Enum.Material.Neon, trans = 0.18, relCF = C(0, 0, -1.40) },
			-- Ponta dupla simétrica da Lança de Luz
			{ key = "spear", partType = "Wedge",    tag = "Gab_static", size = V(0.11, 0.26, 1.48), color = PALETTE.LIGHT_CORE, mat = Enum.Material.Neon, trans = 0.00, relCF = C(0, 0.13, -5.24) },
			{ key = "spear", partType = "Wedge",    tag = "Gab_static", size = V(0.11, 0.26, 1.48), color = PALETTE.LIGHT_CORE, mat = Enum.Material.Neon, trans = 0.00, relCF = C(0, -0.13, -5.24) * angles(0, 0, 180) },
			{ key = "spear", partType = "Normal",   tag = "Gab_static", size = V(0.96, 0.14, 0.22), color = PALETTE.LIGHT_GOLD, mat = Enum.Material.Neon, trans = 0.04, relCF = C(0, 0, -4.38) * angles(0, 0, 45) },
			{ key = "spear", partType = "Normal",   tag = "Gab_static", size = V(0.16, 0.56, 0.22), color = PALETTE.WING_CYAN,  mat = Enum.Material.Neon, trans = 0.08, relCF = C(0, 0, -4.38) },
		}
	end

	local function getGreatswordSpecs()
		return {
			{ key = "gs", partType = "Cylinder", tag = "Gab_static", size = V(1.00, 0.14, 0.14), color = PALETTE.LIGHT_GOLD, mat = Enum.Material.Neon, trans = 0.05, relCF = C(0, 0, 0.16) * angles(0, 90, 0) },
			{ key = "gs", partType = "Normal",   tag = "Gab_static", size = V(0.18, 1.38, 0.20), color = PALETTE.LIGHT_GOLD, mat = Enum.Material.Neon, trans = 0.04, relCF = C(0, 0, -0.34) },
			{ key = "gs", partType = "Normal",   tag = "Gab_static", size = V(0.10, 0.58, 4.15), color = PALETTE.LIGHT_GOLD, mat = Enum.Material.Neon, trans = 0.10, relCF = C(0, 0, -2.48), light = true, lightColor = PALETTE.LIGHT_GOLD },
			{ key = "gs", partType = "Normal",   tag = "Gab_static", size = V(0.13, 0.24, 3.96), color = PALETTE.LIGHT_CORE, mat = Enum.Material.Neon, trans = 0.00, relCF = C(0, 0, -2.42) },
			-- Ponta dupla simétrica do Montante de Luz
			{ key = "gs", partType = "Wedge",    tag = "Gab_static", size = V(0.10, 0.29, 0.96), color = PALETTE.LIGHT_CORE, mat = Enum.Material.Neon, trans = 0.00, relCF = C(0, 0.145, -5.02) },
			{ key = "gs", partType = "Wedge",    tag = "Gab_static", size = V(0.10, 0.29, 0.96), color = PALETTE.LIGHT_CORE, mat = Enum.Material.Neon, trans = 0.00, relCF = C(0, -0.145, -5.02) * angles(0, 0, 180) },
		}
	end

	local function getAxeSpecs(keyName)
		return {
			{ key = keyName, partType = "Cylinder", tag = "Gab_static", size = V(3.00, 0.12, 0.12), color = PALETTE.LIGHT_GOLD, mat = Enum.Material.Neon, trans = 0.06, relCF = C(0, 0, -0.78) * angles(0, 90, 0) },
			{ key = keyName, partType = "Wedge",    tag = "Gab_static", size = V(0.11, 0.98, 1.18), color = PALETTE.LIGHT_GOLD, mat = Enum.Material.Neon, trans = 0.08, relCF = C(0, 0.44, -2.02) * angles(180, 0, 0) },
			{ key = keyName, partType = "Wedge",    tag = "Gab_static", size = V(0.11, 0.98, 1.18), color = PALETTE.LIGHT_GOLD, mat = Enum.Material.Neon, trans = 0.08, relCF = C(0, -0.44, -2.02) },
			{ key = keyName, partType = "Normal",   tag = "Gab_static", size = V(0.14, 1.62, 0.24), color = PALETTE.LIGHT_CORE, mat = Enum.Material.Neon, trans = 0.02, relCF = C(0, 0, -2.50) },
		}
	end

	local function getCombinedThrownSwordsSpecs()
		return {
			-- Justice + Splendor entrelaçadas em roda giratória de luz divina
			{ key = "wheel", partType = "Normal",   tag = "Gab_static", size = V(0.09, 0.26, 3.00), color = PALETTE.JUSTICE_BLADE,  mat = Enum.Material.Neon, trans = 0.02, relCF = C(0, 0, -1.65), light = true, lightColor = PALETTE.WING_CYAN },
			{ key = "wheel", partType = "Wedge",    tag = "Gab_static", size = V(0.09, 0.13, 0.68), color = PALETTE.JUSTICE_EDGE,   mat = Enum.Material.Neon, trans = 0.00, relCF = C(0, 0.065, -3.48) },
			{ key = "wheel", partType = "Wedge",    tag = "Gab_static", size = V(0.09, 0.13, 0.68), color = PALETTE.JUSTICE_EDGE,   mat = Enum.Material.Neon, trans = 0.00, relCF = C(0, -0.065, -3.48) * angles(0, 0, 180) },
			{ key = "wheel", partType = "Normal",   tag = "Gab_static", size = V(0.09, 0.26, 3.00), color = PALETTE.SPLENDOR_BLADE, mat = Enum.Material.Neon, trans = 0.02, relCF = C(0, 0, 1.65) },
			{ key = "wheel", partType = "Wedge",    tag = "Gab_static", size = V(0.09, 0.13, 0.68), color = PALETTE.SPLENDOR_EDGE,  mat = Enum.Material.Neon, trans = 0.00, relCF = C(0, 0.065, 3.48) * angles(0, 180, 0) },
			{ key = "wheel", partType = "Wedge",    tag = "Gab_static", size = V(0.09, 0.13, 0.68), color = PALETTE.SPLENDOR_EDGE,  mat = Enum.Material.Neon, trans = 0.00, relCF = C(0, -0.065, 3.48) * angles(180, 0, 0) },
			{ key = "wheel", partType = "Normal",   tag = "Gab_static", size = V(0.86, 0.16, 0.26), color = PALETTE.GOLD_BRIGHT,    mat = Enum.Material.Neon, trans = 0.02, relCF = ID_CF },
			{ key = "wheel", partType = "Cylinder", tag = "Gab_static", size = V(0.08, 6.40, 6.40), color = PALETTE.LIGHT_CORE,     mat = Enum.Material.Neon, trans = 0.68, relCF = angles(0, 0, 90) },
		}
	end

	local function getSpiralSwordsSpecs()
		local specs = {}
		for i = 1, 8 do
			local key = "spiral" .. i
			local col = (i % 2 == 0) and PALETTE.LIGHT_GOLD or PALETTE.WING_CYAN
			specs[#specs + 1] = {
				key = key,
				partType = "Normal",
				tag = "Gab_spiral",
				size = V(0.08, 0.16, 1.95),
				color = col,
				mat = Enum.Material.Neon,
				trans = 0.04,
				relCF = C(0, 0, -0.72),
				light = (i == 1),
				lightColor = PALETTE.LIGHT_GOLD,
			}
			specs[#specs + 1] = {
				key = key,
				partType = "Wedge",
				tag = "Gab_spiral",
				size = V(0.08, 0.16, 0.56),
				color = PALETTE.LIGHT_CORE,
				mat = Enum.Material.Neon,
				trans = 0.00,
				relCF = C(0, 0, -1.96),
			}
			specs[#specs + 1] = {
				key = key,
				partType = "Normal",
				tag = "Gab_spiral",
				size = V(0.46, 0.10, 0.12),
				color = PALETTE.LIGHT_CORE,
				mat = Enum.Material.Neon,
				trans = 0.02,
				relCF = C(0, 0, 0.28),
			}
		end
		return specs
	end

	-------------------------------------------------------------------
	-- AUXILIARES DE ALVO E ORIENTAÇÃO
	-------------------------------------------------------------------
	local function findTargetsInRadius(c, originPos, radius)
		local hits = {}
		for _, model in ipairs(Core.getActiveTargetHumanoids(c)) do
			local tHRP = Core.getTargetRoot(model.Parent)
			if tHRP and tHRP:IsA("BasePart") then
				local d = (tHRP.Position - originPos).Magnitude
				if d <= radius then
					hits[#hits + 1] = { char = model.Parent, hrp = tHRP, dist = d }
				end
			end
		end
		table.sort(hits, function(a, b) return a.dist < b.dist end)
		return hits
	end

	local function findNearestTarget(c, originPos, maxDist, forwardLook)
		local bestChar, bestHRP, bestDist = nil, nil, maxDist
		for _, model in ipairs(Core.getActiveTargetHumanoids(c)) do
			local tHRP = Core.getTargetRoot(model.Parent)
			if tHRP and tHRP:IsA("BasePart") then
				local diff = tHRP.Position - originPos
				local d = diff.Magnitude
				if d > 0.2 and d < bestDist then
					if not forwardLook or diff.Unit:Dot(forwardLook) > -0.45 or d < 8.5 then
						bestDist, bestChar, bestHRP = d, model.Parent, tHRP
					end
				end
			end
		end
		return bestChar, bestHRP, bestDist
	end

	local function getLookAimPos(cam, hrp, range)
		if cam then
			return cam.CFrame.Position + cam.CFrame.LookVector * range
		end
		return hrp.Position + hrp.CFrame.LookVector * range
	end

	local function snapTurnTowards(hrp, targetPos, inFP)
		if inFP or not hrp or not targetPos then return end
		local flat = V(targetPos.X - hrp.Position.X, 0, targetPos.Z - hrp.Position.Z)
		if flat.Magnitude > 0.25 then
			hrp.CFrame = C(hrp.Position, hrp.Position + flat.Unit)
		end
	end

	local function chunkSyncColors(items)
		if #items == 0 then return end
		for i = 1, #items, 85 do
			local sub = {}
			for j = i, math.min(i + 84, #items) do
				sub[#sub + 1] = items[j]
			end
			Core.syncPartColor(sub)
		end
	end

	local function applyFormPalette(STATE, syncToServer)
		local formName = STATE.custom.form or "JUDGE"
		local fc = FORM_COLORS[formName] or FORM_COLORS.JUDGE
		local colorBatch = {}

		local tagMap = {
			Gab_armor      = fc.armor,
			Gab_armorShade = fc.armorShade,
			Gab_gold       = fc.gold,
			Gab_goldDeep   = fc.goldDeep,
			Gab_wingOut    = fc.wingOut,
			Gab_wingIn     = fc.wingIn,
			Gab_haloOut    = fc.haloOut,
			Gab_haloIn     = fc.haloIn,
			Gab_emissive   = fc.emissive,
		}

		for _, e in ipairs(STATE.modelEntries) do
			if e and e.part and e.part.Parent and e.tag then
				local nextCol = tagMap[e.tag]
				if nextCol and e.part.Color ~= nextCol then
					e.part.Color = nextCol
					colorBatch[#colorBatch + 1] = { Part = e.part, Color = nextCol, UnionColoring = true }
				end
			end
		end

		if syncToServer and #colorBatch > 0 then
			chunkSyncColors(colorBatch)
		end
	end

	-------------------------------------------------------------------
	-- MÓDULO EXPORTADO PARA O CORE
	-------------------------------------------------------------------
	Core.start({
		id = "gabriel",
		name = "GABRIEL",
		config = {
			RENDER_NAME = "F3X_Gabriel_Reanim",
			HUD_RENDER_NAME = "F3X_Gabriel_3DHUD",
			SCALE = 1.12,
			SOLE_DEPTH = GAB_SOLE_DEPTH,

			-- Mobilidade aérea angélica ágil
			WALK_SPEED = 21,
			SPRINT_SPEED = 40,
			JUMP_POWER = 60,
			AIR_GRAVITY_CANCEL = 0.36,
			GLIDE_GRAVITY_CANCEL = 0.68,
			GLIDE_MAX_FALL = 14,
			AIR_STRAFE_ACCEL = 64,
			AIR_DRAG = 0.18,
			SLAM_STORAGE_JUMP = 114,

			HUD_UNIT_HEADER = "ANG-01 // JUDGE OF HELL",
			HUD_WEAPON_TITLE = "LIGHT CONSTRUCT",
			HUD_WEAPON_COLOR = PALETTE.WING_CYAN,
			HUD_ARM_COLOR = PALETTE.GOLD_BRIGHT,
			HUD_KEY_HINT = "[LMB] COMBO  [E] SPEAR DIVE  [F] AXES / SWORDS  [R] SPIRAL SWORDS  [G] ENRAGE / ECSTASY",
			BGM_URL = "https://raw.githubusercontent.com/thatonexploiter/ultrakill-f3x/main/audio/divine_intervention.mp3",
			BGM_FILE = "gabriel_divine_intervention.mp3",
			BGM_FALLBACK_ID = "",
			BGM_VOLUME = 0.44,
			HUD_PIP_COLOR = PALETTE.LIGHT_GOLD,
			MOBILE_PRIMARY_LABEL = "SPEAR",
			MOBILE_PRIMARY_COLOR = PALETTE.LIGHT_GOLD,
			MOBILE_SECONDARY_LABEL = "THROW",
			MOBILE_SECONDARY_COLOR = PALETTE.WING_CYAN,
			MOBILE_TERTIARY_LABEL = "SPIRAL",
			MOBILE_TERTIARY_COLOR = PALETTE.GOLD_BRIGHT,
		},

		initState = function()
			local STATE = Core.getState()
			local playVoice = createAudioPlayer(STATE)

			STATE.custom.playVoice = playVoice
			STATE.custom.lastStepNow = os.clock()
			STATE.custom.form = "JUDGE" -- "JUDGE" -> "ENRAGED" -> "ECSTASY"
			STATE.custom.autoEnraged = false
			STATE.custom.autoEcstasy = false
			STATE.custom.wasSlamming = false
			STATE.custom.debris = {}
			STATE.custom.cleanedUp = false

			-- Combo LMB (Florete/Montante em Judge | Justice & Splendor em Enraged/Ecstasy)
			STATE.custom.combo = {
				active = false,
				step = 0,
				lastUsed = 0,
				startTime = 0,
				hitDone = false,
				lungeDone = false,
				arcDone = false,
				uppercut = false,
				slamDown = false,
			}

			-- [E] Lança de Luz (Teleporte + Mergulho/Investida + Arremesso)
			STATE.custom.spear = {
				active = false,
				phase = 0, -- 0 parado, 1 pairando, 2 mergulho, 4 preparo arremesso, 5 voando
				lastUsed = 0,
				startTime = 0,
				divePos = V(0, 0, 0),
				diveDir = V(0, -1, 0),
				divesDone = 0,
				diveHit = false,
				thrown = false,
				projActive = false,
				projPos = V(0, 0, 0),
				projVel = V(0, 0, 0),
				projOrigin = V(0, 0, 0),
				projStart = 0,
				targetChar = nil,
				cf = PARK_CF,
				trailTick = 0,
			}

			-- [F] Machados Gêmeos (Judge) ou Roda Justice & Splendor + Reteleporte (Enraged/Ecstasy)
			STATE.custom.throwMove = {
				active = false,
				mode = "AXES",
				lastUsed = 0,
				startTime = 0,
				launched = false,
				projActive = false,
				rethrowDone = false,
				projStart = 0,
				originPos = V(0, 0, 0),
				targetChar = nil,
				axeLPos = V(0, 0, 0),
				axeRPos = V(0, 0, 0),
				axeLVel = V(0, 0, 0),
				axeRVel = V(0, 0, 0),
				wheelPos = V(0, 0, 0),
				wheelVel = V(0, 0, 0),
				trailTick = 0,
			}

			-- Projétil do Montante giratório lançado no 4º golpe do combo Judge
			STATE.custom.gsProj = {
				active = false,
				startTime = 0,
				pos = V(0, 0, 0),
				vel = V(0, 0, 0),
				originPos = V(0, 0, 0),
				targetChar = nil,
				rethrowDone = false,
				trailTick = 0,
			}

			-- [R] Anel de Espadas Espirais (8 lâminas orbitando -> convergir no 2º toque)
			STATE.custom.spiral = {
				active = false,
				converging = false,
				convergePaused = false,
				lastUsed = 0,
				startTime = 0,
				convergeStart = 0,
				targetChar = nil,
				centerPos = V(0, 0, 0),
				swords = {},
			}
			for i = 1, 8 do
				STATE.custom.spiral.swords[i] = { alive = false, pos = PARK_CF.Position, cf = PARK_CF }
			end

			local function summonSpiralSwords()
				local c = Core.getChar()
				local hrp = c and c:FindFirstChild("HumanoidRootPart")
				if not hrp then return end
				local sp = STATE.custom.spiral
				sp.active = true
				sp.converging = false
				sp.convergePaused = false
				sp.startTime = os.clock()
				sp.lastUsed = os.clock()
				sp.targetChar = nil
				for i = 1, 8 do
					sp.swords[i].alive = true
					sp.swords[i].hitAt = 0
				end
				Core.playSFX("COIN_FLIP", 1.28, 1.0, "PARRY")
				Core.spawnFlash(hrp.Position + V(0, 0.5, 0), PALETTE.LIGHT_CORE, 1.4, 6.2, 0.24)
				Core.spawnRing(hrp.Position, PALETTE.LIGHT_GOLD, 1.0, 7.6, 0.26)
				Core.addStyleBonus("+SPIRAL SWORDS", 180, PALETTE.LIGHT_GOLD)
			end
			STATE.custom.summonSpiralSwords = summonSpiralSwords

			local function setForm(nextForm, isAuto)
				local cur = STATE.custom.form
				if cur == nextForm then return end
				STATE.custom.form = nextForm

				local c = Core.getChar()
				local hrp = c and c:FindFirstChild("HumanoidRootPart")
				applyFormPalette(STATE, true)

				if nextForm == "ENRAGED" then
					playVoice("ENOUGH", 1.0, 1.0)
					Core.playSFX("PARRY", 0.72, 1.0)
					Core.playSFX("SHATTER", 0.78, 1.0, "PARRY")
					Core.addStyleBonus(isAuto and "+ENOUGH! // ENRAGED" or "+APOSTATE // ENRAGED", 320, PALETTE.ENRAGED_ARMOR)
					STATE.camShake = math.max(STATE.camShake, 0.85)
					STATE.fovKick = math.max(STATE.fovKick, 12)
					if hrp then
						Core.spawnRing(hrp.Position, PALETTE.ENRAGED_ARMOR, 1.4, 15.5, 0.36)
						Core.spawnFlash(hrp.Position, PALETTE.ENRAGED_WING_OUT, 1.5, 8.2, 0.28)
						spawnHolyPillar(STATE, c, hrp.Position, PALETTE.ENRAGED_WING_IN, 2.2, 26, 0.42)
					end
				elseif nextForm == "ECSTASY" then
					playVoice("ECSTASY", 1.02, 1.0)
					Core.playSFX("PARRY", 0.90, 1.0)
					Core.playSFX("SHATTER", 0.92, 1.0, "PARRY")
					Core.addStyleBonus("+WORTHY OF GOD'S WILL!", 400, PALETTE.LIGHT_GOLD)
					STATE.camShake = math.max(STATE.camShake, 0.90)
					STATE.fovKick = math.max(STATE.fovKick, 14)
					if hrp then
						Core.spawnRing(hrp.Position, PALETTE.WING_CYAN, 1.6, 17.0, 0.38)
						Core.spawnRing(hrp.Position + V(0, 0.4, 0), PALETTE.LIGHT_GOLD, 1.2, 13.0, 0.32)
						Core.spawnFlash(hrp.Position, PALETTE.LIGHT_CORE, 1.8, 9.0, 0.30)
						spawnHolyPillar(STATE, c, hrp.Position, PALETTE.WING_CYAN, 2.6, 30, 0.46)
					end
					summonSpiralSwords()
				else
					playVoice("BEHOLD", 1.0, 0.92)
					Core.playSFX("COIN_FLIP", 0.82, 0.9, "PARRY")
					if hrp then
						Core.spawnRing(hrp.Position, PALETTE.WING_CYAN, 1.0, 9.0, 0.28)
					end
				end
			end
			STATE.custom.setForm = setForm

			if STATE.custom.lmbConn then pcall(function() STATE.custom.lmbConn:Disconnect() end) end
			if STATE.custom.keyConn then pcall(function() STATE.custom.keyConn:Disconnect() end) end
			if STATE.custom.diedConn then pcall(function() STATE.custom.diedConn:Disconnect() end) end

			local function cleanupAll()
				if STATE.custom.cleanedUp then return end
				STATE.custom.cleanedUp = true
				if STATE.custom.lmbConn then pcall(function() STATE.custom.lmbConn:Disconnect() end) STATE.custom.lmbConn = nil end
				if STATE.custom.keyConn then pcall(function() STATE.custom.keyConn:Disconnect() end) STATE.custom.keyConn = nil end
				if STATE.custom.diedConn then pcall(function() STATE.custom.diedConn:Disconnect() end) STATE.custom.diedConn = nil end
				if STATE.custom.audioCleanup then STATE.custom.audioCleanup() end
				if STATE.custom.debris then
					for _, d in ipairs(STATE.custom.debris) do
						if d.part then pcall(function() d.part:Destroy() end) end
					end
					table.clear(STATE.custom.debris)
				end
				local cam = Workspace.CurrentCamera
				local f1 = cam and cam:FindFirstChild("Gabriel_HolyDebris")
				if f1 then pcall(function() f1:Destroy() end) end
				local f2 = Workspace:FindFirstChild("Gabriel_HolyDebris")
				if f2 then pcall(function() f2:Destroy() end) end
			end
			STATE.custom.cleanupAll = cleanupAll

			local function isAliveState()
				local cur = Core.getState()
				if cur ~= STATE or not cur.alive then
					cleanupAll()
					return false
				end
				return true
			end

			-- Combo Adaptativo LMB (Florete+Montante em Judge | Justice & Splendor em Enraged/Ecstasy)
			STATE.custom.lmbConn = UserInputService.InputBegan:Connect(function(input, gp)
				if not isAliveState() or gp or UserInputService:GetFocusedTextBox() or GuiService.MenuIsOpen or STATE.isSettingUp then return end
				if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end

				local sp = STATE.custom.spear
				local tm = STATE.custom.throwMove
				local cb = STATE.custom.combo
				local now = os.clock()
				local cdMult = (STATE.custom.form == "ECSTASY" and 0.66) or (STATE.custom.form == "ENRAGED" and 0.74) or 1.0

				if sp.active or (tm.active and not tm.launched) then return end
				if cb.active and (now - cb.startTime) < (0.14 * cdMult) then return end
				if (now - cb.lastUsed) < (COMBO_COOLDOWN * cdMult) then return end

				local resetChain = (now - cb.lastUsed) > 1.15
				cb.step = resetChain and 1 or ((cb.step % 4) + 1)
				cb.active = true
				cb.lastUsed = now
				cb.startTime = now
				cb.hitDone = false
				cb.lungeDone = false
				cb.arcDone = false
				cb.uppercut = false
				cb.slamDown = false

				local c = Core.getChar()
				local hrp = c and c:FindFirstChild("HumanoidRootPart")
				local hum = c and c:FindFirstChildOfClass("Humanoid")
				if hrp then
					local _, tHRP = findNearestTarget(c, hrp.Position, COMBO_RANGE + 5, hrp.CFrame.LookVector)
					if tHRP and (tHRP.Position.Y - hrp.Position.Y) > 3.8 then
						cb.uppercut = true
					elseif hum and hum.FloorMaterial == Enum.Material.Air and cb.step == 4 then
						cb.slamDown = true
					end
				end

				if cb.step == 4 and STATE.custom.form ~= "JUDGE" then
					playVoice("SCRAP", 1.04, 0.85)
				end
				Core.playSFX("PUNCH", cb.step == 4 and 0.86 or (1.10 + cb.step * 0.08), 0.90, "PARRY")
			end)

			-- [G] Alternar Estados Divinos: JUDGE -> ENRAGED -> ECSTASY -> JUDGE
			STATE.custom.keyConn = UserInputService.InputBegan:Connect(function(input, gp)
				if not isAliveState() or gp or UserInputService:GetFocusedTextBox() or GuiService.MenuIsOpen or STATE.isSettingUp then return end
				if input.KeyCode == Enum.KeyCode.G then
					local cur = STATE.custom.form
					if cur == "JUDGE" then
						setForm("ENRAGED", false)
					elseif cur == "ENRAGED" then
						setForm("ECSTASY", false)
					else
						setForm("JUDGE", false)
					end
				end
			end)
		end,

		onSetupComplete = function()
			local STATE = Core.getState()
			if not (STATE and STATE.alive) then return end

			applyFormPalette(STATE, true)

			if STATE.custom.diedConn then
				pcall(function() STATE.custom.diedConn:Disconnect() end)
				STATE.custom.diedConn = nil
			end
			local c = Core.getChar()
			local hum = c and c:FindFirstChildOfClass("Humanoid")
			if hum then
				STATE.custom.diedConn = hum.Died:Connect(function()
					if STATE.custom.playVoice then
						STATE.custom.playVoice("DEATH", 0.94, 1.0)
					end
					Core.playSFX("SHATTER", 0.65, 1.0, "PARRY")
					local hrp = c:FindFirstChild("HumanoidRootPart")
					if hrp then
						Core.spawnRing(hrp.Position, PALETTE.LIGHT_GOLD, 1.6, 18.0, 0.45)
						Core.spawnFlash(hrp.Position, PALETTE.LIGHT_CORE, 2.0, 9.5, 0.35)
					end
					if STATE.custom.cleanupAll then
						task.delay(2.0, STATE.custom.cleanupAll)
					end
				end)
			end
		end,

		onDash = function()
			local STATE = Core.getState()
			if not (STATE and STATE.alive) then return end
			local c = Core.getChar()
			local hrp = c and c:FindFirstChild("HumanoidRootPart")
			if not hrp then return end
			local fc = FORM_COLORS[STATE.custom.form or "JUDGE"]
			local origin = hrp.Position
			local dest = origin + STATE.dash.dir * 6.0
			Core.fireDualBeams(origin, (origin + dest) * 0.5, dest, fc.wingOut, fc.wingIn, 0.16, 0.08, false, 0.16)
		end,

		buildModel = function(_, _, _, _, torsoInitCF)
			local specs = {}
			local chestCF = torsoInitCF * C(0, GAB_CHEST_OFFSET, 0)
			local abdomenCF = torsoInitCF * C(0, GAB_ABDOMEN_OFFSET, 0)
			local pelvisCF = torsoInitCF * C(0, GAB_PELVIS_OFFSET, 0)
			local headInitCF = chestCF * C(0, 1.08, -0.02)

			local function addParts(kind, list, parentCF, key)
				for _, sp in ipairs(list) do
					specs[#specs + 1] = {
						kind = kind,
						key = sp.key or key,
						tag = sp.tag,
						partType = sp.partType,
						relCF = sp.relCF,
						origCF = (parentCF == PARK_CF) and PARK_CF or (parentCF * sp.relCF),
						origSize = sp.size,
						origColor = sp.color,
						origMaterial = sp.mat,
						origTrans = sp.trans or 0,
						origReflectance = 0,
						light = sp.light,
						lightColor = sp.lightColor,
					}
				end
			end

			addParts("gabHead", getGabrielHeadSpecs(), headInitCF)
			addParts("gabHalo", getGabrielHaloSpecs(), headInitCF * C(0, 0.56, 0.56))
			addParts("gabBody", getGabrielChestSpecs(), chestCF, "chest")
			addParts("gabBody", getGabrielAbdomenSpecs(), abdomenCF, "abdomen")
			addParts("gabBody", getGabrielPelvisSpecs(), pelvisCF, "pelvis")
			addParts("gabScabbardHilts", getGabrielScabbardHiltSpecs(), pelvisCF, "pelvis")

			local shoulderL = chestCF * C(-1.12, 0.28, 0)
			local shoulderR = chestCF * C(1.12, 0.28, 0)
			local elbowL, elbowR = shoulderL * C(0, -GAB_UPPER_ARM_LEN, 0), shoulderR * C(0, -GAB_UPPER_ARM_LEN, 0)
			local wristL, wristR = elbowL * C(0, -GAB_FOREARM_LEN, 0), elbowR * C(0, -GAB_FOREARM_LEN, 0)

			addParts("gabUpperArm", getGabrielUpperArmSpecs(-1), shoulderL, "lUpperArm")
			addParts("gabUpperArm", getGabrielUpperArmSpecs(1), shoulderR, "rUpperArm")
			addParts("gabForearm", getGabrielForearmSpecs(-1), elbowL, "lForearm")
			addParts("gabForearm", getGabrielForearmSpecs(1), elbowR, "rForearm")
			addParts("gabHand", getGabrielHandSpecs(-1), wristL, "lHand")
			addParts("gabHand", getGabrielHandSpecs(1), wristR, "rHand")

			local hipL = pelvisCF * C(-0.44, GAB_HIP_Y, 0)
			local hipR = pelvisCF * C(0.44, GAB_HIP_Y, 0)
			local kneeL, kneeR = hipL * C(0, -GAB_THIGH_LEN, 0), hipR * C(0, -GAB_THIGH_LEN, 0)
			local ankleL, ankleR = kneeL * C(0, -GAB_SHIN_LEN, 0), kneeR * C(0, -GAB_SHIN_LEN, 0)

			addParts("gabThigh", getGabrielThighSpecs(-1), hipL, "lThigh")
			addParts("gabThigh", getGabrielThighSpecs(1), hipR, "rThigh")
			addParts("gabShin", getGabrielShinSpecs(-1), kneeL, "lShin")
			addParts("gabShin", getGabrielShinSpecs(1), kneeR, "rShin")
			addParts("gabFoot", getGabrielFootSpecs(), ankleL, "lFoot")
			addParts("gabFoot", getGabrielFootSpecs(), ankleR, "rFoot")

			-- 6 Grupos Articulados de Asas de Luz (Dupla Cunha + Nervura)
			addParts("gabWings", getGabrielWingSpecs(), chestCF)

			-- Armas & Projéteis (estacionados até equipar/invocar)
			addParts("gabLightRapier", getLightRapierSpecs(), PARK_CF)
			addParts("gabJustice", getSwordSpecs("justice", PALETTE.JUSTICE_BLADE, PALETTE.JUSTICE_EDGE, PALETTE.GOLD_BRIGHT), PARK_CF)
			addParts("gabSplendor", getSwordSpecs("splendor", PALETTE.SPLENDOR_BLADE, PALETTE.SPLENDOR_EDGE, PALETTE.JUSTICE_BLADE), PARK_CF)
			addParts("gabSpear", getSpearSpecs(), PARK_CF)
			addParts("gabGreatsword", getGreatswordSpecs(), PARK_CF)
			addParts("gabAxes", getAxeSpecs("axeL"), PARK_CF)
			addParts("gabAxes", getAxeSpecs("axeR"), PARK_CF)
			addParts("gabThrownSwords", getCombinedThrownSwordsSpecs(), PARK_CF)
			addParts("gabSpiralSwords", getSpiralSwordsSpecs(), PARK_CF)

			return specs
		end,

		-- [E] LANÇA DE LUZ (Teleporte Mergulho / Blitz Lateral + Arremesso)
		onPrimary = function()
			local STATE = Core.getState()
			if not (STATE and STATE.alive) or STATE.isSettingUp then return end
			local sp = STATE.custom.spear
			local tm = STATE.custom.throwMove
			local now = os.clock()
			local cdMult = (STATE.custom.form == "ECSTASY" and 0.66) or (STATE.custom.form == "ENRAGED" and 0.74) or 1.0
			if sp.active or (tm.active and not tm.launched) or (now - sp.lastUsed) < (SPEAR_COOLDOWN * cdMult) then return end

			local c = Core.getChar()
			local hrp = c and c:FindFirstChild("HumanoidRootPart")
			if not hrp then return end

			STATE.custom.combo.active = false
			sp.active = true
			sp.phase = 1
			sp.lastUsed = now
			sp.startTime = now
			sp.divesDone = 0
			sp.diveHit = false
			sp.thrown = false
			sp.projActive = false

			local tChar, tHRP = findNearestTarget(c, hrp.Position, SPEAR_RANGE, nil)
			sp.targetChar = tChar

			local originPos = hrp.Position
			local destPos
			if tHRP then
				local toTarg = (tHRP.Position - originPos)
				local flatDist = V(toTarg.X, 0, toTarg.Z).Magnitude
				local ceilCheck = raycastSurface(tHRP.Position, V(0, 17, 0), { c, tChar, getDebrisFolder() })
				if ceilCheck or flatDist < 8 then
					local flatDir = (flatDist > 0.2) and V(toTarg.X, 0, toTarg.Z).Unit or hrp.CFrame.LookVector
					destPos = tHRP.Position - flatDir * 11.5 + V(0, 4.5, 0)
					sp.diveDir = (tHRP.Position - destPos).Unit
				else
					destPos = tHRP.Position + V(0, 14.5, 0)
					sp.diveDir = V(0, -1, 0)
				end
				hrp.CFrame = C(destPos, V(tHRP.Position.X, destPos.Y, tHRP.Position.Z))
			else
				local cam = Workspace.CurrentCamera
				local aimDir = (cam and cam.CFrame.LookVector or hrp.CFrame.LookVector)
				destPos = originPos + V(0, 12, 0) + V(aimDir.X, 0, aimDir.Z).Unit * 8
				sp.diveDir = (aimDir + V(0, -0.85, 0)).Unit
				hrp.CFrame = C(destPos, destPos + V(aimDir.X, 0, aimDir.Z))
			end
			hrp.AssemblyLinearVelocity = Vector3.zero
			sp.divePos = destPos

			local fc = FORM_COLORS[STATE.custom.form or "JUDGE"]
			Core.fireDualBeams(originPos, (originPos + destPos) * 0.5 + V(0, 2, 0), destPos, fc.wingOut, PALETTE.LIGHT_GOLD, 0.28, 0.18, false, 0.24)
			STATE.custom.playVoice("BEHOLD", STATE.custom.form == "JUDGE" and 1.0 or 1.06, 0.94)
			Core.playSFX("COIN_FLIP", 1.18, 1.0, "PARRY")
			Core.spawnFlash(destPos, PALETTE.LIGHT_GOLD, 1.1, 5.2, 0.20)
			Core.spawnRing(destPos, fc.wingOut, 0.9, 5.8, 0.22)
		end,

		-- [F] MACHADOS GÊMEOS (Judge) / RODA JUSTICE & SPLENDOR + RE-ARREMESSO (Enraged/Ecstasy)
		onSecondary = function()
			local STATE = Core.getState()
			if not (STATE and STATE.alive) or STATE.isSettingUp then return end
			local tm = STATE.custom.throwMove
			local sp = STATE.custom.spear
			local now = os.clock()
			local cdMult = (STATE.custom.form == "ECSTASY" and 0.66) or (STATE.custom.form == "ENRAGED" and 0.74) or 1.0
			if sp.active or (tm.active and not tm.launched) or (now - tm.lastUsed) < (THROW_COOLDOWN * cdMult) then return end

			local c = Core.getChar()
			local hrp = c and c:FindFirstChild("HumanoidRootPart")
			if not hrp then return end

			STATE.custom.combo.active = false
			tm.active = true
			tm.mode = (STATE.custom.form == "JUDGE") and "AXES" or "SWORDS"
			tm.lastUsed = now
			tm.startTime = now
			tm.launched = false
			tm.projActive = false
			tm.rethrowDone = false
			tm.trailTick = 0

			local tChar, tHRP = findNearestTarget(c, hrp.Position, THROW_RANGE, nil)
			tm.targetChar = tChar
			if tHRP then
				snapTurnTowards(hrp, tHRP.Position, false)
			end

			if tm.mode == "AXES" then
				STATE.custom.playVoice("ACT1_TAUNT", 1.04, 0.90)
				Core.playSFX("COIN_FLIP", 0.96, 0.96, "PARRY")
			else
				STATE.custom.playVoice("ACT2_TAUNT", 1.04, 0.94)
				Core.playSFX("COIN_FLIP", 1.24, 1.0, "PARRY")
			end
			Core.spawnFlash(hrp.Position + V(0, 1.0, 0), PALETTE.LIGHT_GOLD, 0.8, 3.8, 0.16)
		end,

		-- [R] ANEL DE ESPADAS ESPIRAIS (Invoca 8 Lâminas / 2º Toque: Converge!)
		onTertiary = function()
			local STATE = Core.getState()
			if not (STATE and STATE.alive) or STATE.isSettingUp then return end
			local sps = STATE.custom.spiral
			local now = os.clock()
			local cdMult = (STATE.custom.form == "ECSTASY" and 0.66) or (STATE.custom.form == "ENRAGED" and 0.74) or 1.0

			local c = Core.getChar()
			local hrp = c and c:FindFirstChild("HumanoidRootPart")
			if not hrp then return end

			if sps.active and not sps.converging then
				local tChar, tHRP = findNearestTarget(c, hrp.Position, 86, nil)
				local cam = Workspace.CurrentCamera
				local targetCenter = tHRP and tHRP.Position or getLookAimPos(cam, hrp, 28)
				sps.converging = true
				sps.convergePaused = true
				sps.convergeStart = now
				sps.targetChar = tChar
				sps.centerPos = targetCenter
				local aliveIdx = 0
				for i = 1, 8 do
					if sps.swords[i].alive then
						aliveIdx += 1
						local ang = ((i - 1) / 8) * math.pi * 2
						local ringPos = targetCenter + V(math.cos(ang) * 7.5, 0.4, math.sin(ang) * 7.5)
						sps.swords[i].startPos = ringPos
						sps.swords[i].pos = ringPos
					end
				end
				if aliveIdx > 0 then
					Core.playSFX("COIN_FLIP", 1.38, 1.0, "PARRY")
					Core.spawnRing(targetCenter, PALETTE.LIGHT_GOLD, 7.5, 1.0, 0.28)
					Core.addStyleBonus("+BLADE CONVERGENCE", 210, PALETTE.LIGHT_GOLD)
					return
				end
			end

			if sps.active or (now - sps.lastUsed) < (SPIRAL_COOLDOWN * cdMult) then return end
			STATE.custom.playVoice("SCRAP", 1.0, 0.92)
			STATE.custom.summonSpiralSwords()
		end,

		stepCharacter = function(_, c, hrp, hum, _, ctx)
			local STATE = Core.getState()
			if not (STATE and STATE.alive) then
				if STATE and STATE.custom and STATE.custom.cleanupAll then
					STATE.custom.cleanupAll()
				end
				return
			end

			local CONFIG = Core.getConfig()
			local now = ctx.now
			local inFP = ctx.inFP
			local cam = ctx.cam
			local isAir = ctx.isAir
			local sinW, cosW = ctx.sinW, ctx.cosW

			local dtStep = clamp(now - (STATE.custom.lastStepNow or now), 1 / 240, 0.05)
			STATE.custom.lastStepNow = now

			-- Atualiza detritos, pilares sagrados e arcos de corte
			local debrisList = STATE.custom.debris
			for i = #debrisList, 1, -1 do
				local d = debrisList[i]
				local age = now - d.birth
				if age >= d.life or not d.part or not d.part.Parent then
					if d.part then pcall(function() d.part:Destroy() end) end
					table.remove(debrisList, i)
				else
					local k = age / d.life
					if d.kind == "pillar" then
						local shrink = clamp(1 - k * 0.72, 0.12, 1)
						d.part.Size = V(d.baseSize.X, d.baseSize.Y * shrink, d.baseSize.Z * shrink)
						d.part.Transparency = lerp(d.baseTrans, 1, k * k)
					elseif d.kind == "arc" then
						d.part.Size = V(d.baseSize.X * (1 + k * 0.35), d.baseSize.Y, d.baseSize.Z * (1 + k * 0.25))
						d.part.Transparency = lerp(d.baseTrans, 1, k)
					else
						local fadeStart = d.life * 0.56
						if age > fadeStart then
							d.part.Transparency = lerp(d.baseTrans, 1, (age - fadeStart) / (d.life - fadeStart))
						end
						if d.kind == "ballistic" then
							d.vel = d.vel + V(0, -68 * dtStep, 0)
							d.pos = d.pos + d.vel * dtStep
							if d.pos.Y <= d.groundY and d.vel.Y < 0 then
								d.pos = V(d.pos.X, d.groundY, d.pos.Z)
								d.vel = V(d.vel.X * 0.56, -d.vel.Y * 0.35, d.vel.Z * 0.56)
								d.rotVel = d.rotVel * 0.52
							end
							d.rot = d.rot + d.rotVel * dtStep
							d.part.CFrame = C(d.pos) * angles(d.rot.X, d.rot.Y, d.rot.Z)
						end
					end
				end
			end

			-- Escalonamento Automático de Fase por HP
			if hum and hum.MaxHealth > 0 and hum.Health > 0 then
				local hpFrac = hum.Health / hum.MaxHealth
				if hpFrac <= 0.60 and not STATE.custom.autoEnraged then
					STATE.custom.autoEnraged = true
					if STATE.custom.form == "JUDGE" then
						STATE.custom.setForm("ENRAGED", true)
					end
				elseif hpFrac <= 0.30 and not STATE.custom.autoEcstasy then
					STATE.custom.autoEcstasy = true
					if STATE.custom.form ~= "ECSTASY" then
						STATE.custom.setForm("ECSTASY", true)
					end
				end
			end

			local formName = STATE.custom.form or "JUDGE"
			local fc = FORM_COLORS[formName] or FORM_COLORS.JUDGE
			local isEnraged = (formName == "ENRAGED")
			local isEcstasy = (formName == "ECSTASY")
			local hasSwordsDrawn = (formName ~= "JUDGE")
			local speedScale = isEcstasy and 1.32 or (isEnraged and 1.24 or 1.0)

			local t = STATE.time
			local idleWeight = clamp(1 - STATE.walkBlend, 0, 1) * (1 - STATE.airBlend)
			local realSoleDepth = (STATE.rigType == "R15") and (hum.HipHeight + hrp.Size.Y * 0.5) or 3.0
			local groundOffsetY = GAB_SOLE_DEPTH - realSoleDepth

			local camPitch, camYawLocal = 0, 0
			if CONFIG.ENABLE_HEAD_AIM_TRACKING and cam then
				local camLocalLook = hrp.CFrame:VectorToObjectSpace(cam.CFrame.LookVector)
				camPitch = clamp(math.asin(clamp(camLocalLook.Y, -0.85, 0.85)) * 180 / math.pi, -45, 55)
				camYawLocal = clamp(math.atan2(-camLocalLook.X, -camLocalLook.Z) * 180 / math.pi, -38, 38)
			end

			-- Postura Angélica Régia Flutuante
			local hoverPulse = math.sin(t * (isEnraged and 4.4 or 2.8))
			local torsoY = groundOffsetY
				+ (hoverPulse * 0.11 + 0.14) * idleWeight
				+ math.abs(sinW) * 0.14 * STATE.walkBlend * (1 + STATE.sprintBlend * 0.4)
				- STATE.landRecover * 0.32

			local pelvisPitch = (-STATE.localFwd * (5 + STATE.sprintBlend * 6) - STATE.landRecover * 7) + (isEnraged and -6 * idleWeight or 2 * idleWeight)
			local pelvisYaw = (isEnraged and 22 or 14) * idleWeight - cosW * (5 + STATE.sprintBlend * 7) * STATE.walkBlend
			local pelvisRoll = -STATE.localStrafe * 8 - STATE.turnRate * 1.6

			local torsoPitch = (-STATE.localFwd * (8 + STATE.sprintBlend * 10) - STATE.landRecover * 9) + STATE.airBlend * clamp(-STATE.vertVel * 0.30, -16, 16) + (isEnraged and -10 * idleWeight or 0)
			local torsoYaw = (isEnraged and -14 or -6) * idleWeight + cosW * (10 + STATE.sprintBlend * 10) * STATE.walkBlend
			local torsoRoll = -STATE.localStrafe * 6 - STATE.turnRate * 1.4

			local lShoulderOff = V(0, 0, 0)
			local rShoulderOff = V(0, 0, 0)

			local lUpperPitch, lUpperYaw, lUpperRoll = lerp(-8, hasSwordsDrawn and 26 or 10, idleWeight) + sinW * 30 * STATE.walkBlend, -14 * idleWeight, (hasSwordsDrawn and 26 or 16) + STATE.airBlend * 16
			local lForePitch = lerp(24, hasSwordsDrawn and 42 or 28, idleWeight) + math.max(0, sinW) * 20 * STATE.walkBlend
			local lHandPitch, lHandYaw, lHandRoll = -12 * idleWeight, 14 * idleWeight, -10 * idleWeight

			local rUpperPitch, rUpperYaw, rUpperRoll = lerp(-10, hasSwordsDrawn and 22 or 12, idleWeight) - sinW * 30 * STATE.walkBlend, 14 * idleWeight, (hasSwordsDrawn and -26 or -16) - STATE.airBlend * 16
			local rForePitch = lerp(24, hasSwordsDrawn and 46 or 30, idleWeight) + math.max(0, -sinW) * 20 * STATE.walkBlend
			local rHandPitch, rHandYaw, rHandRoll = -12 * idleWeight, -14 * idleWeight, 10 * idleWeight

			local lThighP, rThighP = 12 * idleWeight, -10 * idleWeight
			local lThighY, rThighY = 8 * idleWeight, -8 * idleWeight
			local lShinP, rShinP = -18 * idleWeight, -10 * idleWeight
			local lFootP, rFootP = 8 * idleWeight, 18 * idleWeight

			if STATE.walkBlend > 0.01 then
				local stride = 38 + STATE.sprintBlend * 22
				lThighP = lerp(lThighP, sinW * stride, STATE.walkBlend)
				rThighP = lerp(rThighP, -sinW * stride, STATE.walkBlend)
				lShinP = lerp(lShinP, -math.max(0, -cosW) * (50 + STATE.sprintBlend * 24) - 6, STATE.walkBlend)
				rShinP = lerp(rShinP, -math.max(0, cosW) * (50 + STATE.sprintBlend * 24) - 6, STATE.walkBlend)
				lFootP = lerp(lFootP, cosW * 18, STATE.walkBlend)
				rFootP = lerp(rFootP, -cosW * 18, STATE.walkBlend)
			end

			local showHandLightRapier = false
			local showHandSpear = false
			local showHandGreatsword = false
			local showHandAxes = false
			local showHandJustice = hasSwordsDrawn
			local showHandSplendor = hasSwordsDrawn

			if STATE.airBlend > 0.01 then
				local airTuckL, airTuckR = 20, 42
				local shinTuckL, shinTuckR = -32, -64
				if STATE.slam.active then
					showHandSpear = true
					pelvisPitch = -24
					torsoPitch = -30
					airTuckL, airTuckR = 32, 22
					shinTuckL, shinTuckR = -44, -30
					lUpperPitch, lUpperRoll, lForePitch = -36, 46, 22
					rUpperPitch, rUpperRoll, rForePitch = 132, -14, 18
					rHandPitch = -82
				elseif STATE.isGliding then
					airTuckL, airTuckR = 12, 24
					shinTuckL, shinTuckR = -18, -42
					lUpperRoll, rUpperRoll = 30, -30
				end
				lThighP = lerp(lThighP, airTuckL, STATE.airBlend)
				rThighP = lerp(rThighP, airTuckR, STATE.airBlend)
				lShinP = lerp(lShinP, shinTuckL, STATE.airBlend)
				rShinP = lerp(rShinP, shinTuckR, STATE.airBlend)
			end

			if STATE.slide.active and not isAir then
				torsoY -= 1.38
				pelvisPitch = 38
				torsoPitch = 8
				pelvisYaw = 20
				torsoRoll = -STATE.localStrafe * 12
				lThighP, rThighP = 40, -28
				lShinP, rShinP = -8, -82
				lFootP, rFootP = -18, 22
				lUpperPitch, lUpperRoll, lForePitch = -26, 36, 18
				rUpperPitch, rUpperRoll, rForePitch = 30, -18, 68
			end

			if STATE.dash.active then
				local dK = 1 - clamp((now - STATE.dash.startTime) / math.max(0.01, CONFIG.DASH_DURATION), 0, 1)
				local ld = STATE.dash.localDir
				pelvisPitch += ld.Z * 18 * dK
				torsoPitch += ld.Z * 20 * dK
				pelvisRoll -= ld.X * 16 * dK
				torsoRoll -= ld.X * 16 * dK
				lUpperPitch = lerp(lUpperPitch, -42, dK * 0.85)
				rUpperPitch = lerp(rUpperPitch, -42, dK * 0.85)
				lUpperRoll = lerp(lUpperRoll, 36, dK * 0.85)
				rUpperRoll = lerp(rUpperRoll, -36, dK * 0.85)
			end

			-------------------------------------------------------------------
			-- [C] IMPACTO METEORO DA LANÇA SAGRADA
			-------------------------------------------------------------------
			if STATE.slam.active and not STATE.custom.wasSlamming then
				Core.playSFX("COIN_FLIP", 0.92, 0.95, "PARRY")
				Core.spawnFlash(hrp.Position, PALETTE.LIGHT_GOLD, 1.0, 4.8, 0.20)
			elseif STATE.custom.wasSlamming and not STATE.slam.active and not isAir then
				local impactPos = hrp.Position - V(0, 2.2, 0)
				Core.playSFX("PARRY", 0.76, 1.0)
				Core.playSFX("SHATTER", 0.78, 1.0, "PARRY")
				Core.spawnRing(impactPos, PALETTE.LIGHT_GOLD, 1.8, 17.5, 0.36)
				Core.spawnRing(impactPos + V(0, 0.3, 0), fc.wingOut, 1.2, 13.0, 0.30)
				Core.spawnFlash(impactPos, PALETTE.LIGHT_CORE, 1.6, 8.6, 0.26)
				spawnHolyPillar(STATE, c, impactPos, PALETTE.LIGHT_GOLD, 2.4, 28, 0.38)
				spawnGroundCraterDebris(STATE, c, hrp.Position, 5.2, 10, PALETTE.LIGHT_GOLD)
				Core.addStyleBonus("+DIVINE JUDGEMENT", 240, PALETTE.LIGHT_GOLD)
				STATE.camShake = math.max(STATE.camShake, 0.92)
				STATE.fovKick = math.max(STATE.fovKick, 12)
				for _, hit in ipairs(findTargetsInRadius(c, hrp.Position, 16.5)) do
					Core.applyF3XKnockback(hit.char, hit.hrp.Position - hrp.Position, SLAM_SPEAR_KB)
				end
			end
			STATE.custom.wasSlamming = STATE.slam.active

			-------------------------------------------------------------------
			-- GOLPE 1: [LMB] COMBO ADAPTATIVO
			-- (Judge: Florete de Luz 1-3 -> Montante 4 | Enraged/Ecstasy: Justice & Splendor)
			-------------------------------------------------------------------
			local cb = STATE.custom.combo
			local gsProj = STATE.custom.gsProj
			local wingFlareBonus = 0

			if cb.active then
				local cEl = (now - cb.startTime) * speedScale
				local dur = (cb.step == 4) and 0.44 or 0.28
				if cEl < dur then
					wingFlareBonus = 20
					if not hasSwordsDrawn then
						-- JUDGE OF HELL: Florete de Luz na mão direita/esquerda mantendo Justice & Splendor embainhadas!
						if cb.step <= 3 then
							showHandLightRapier = true
							if cb.uppercut then
								local k = easeOutBack(clamp(cEl / 0.16, 0, 1))
								torsoPitch = lerp(torsoPitch, 18 * (1 - k) - 20 * k, 1)
								torsoYaw = lerp(torsoYaw, -42, k)
								rUpperPitch = lerp(rUpperPitch, 148, k)
								rForePitch = lerp(rForePitch, 16, k)
								rHandPitch = lerp(rHandPitch, -48, k)
							elseif cb.step == 1 then
								local k = easeOutBack(clamp(cEl / 0.13, 0, 1))
								torsoYaw = lerp(torsoYaw, -44, k)
								pelvisYaw = lerp(pelvisYaw, -24, k)
								rUpperPitch = lerp(rUpperPitch, 86 + camPitch * 0.6, k)
								rUpperYaw = lerp(rUpperYaw, -48, k)
								rForePitch = lerp(rForePitch, 14, k)
								rHandPitch = lerp(rHandPitch, -64, k)
							elseif cb.step == 2 then
								local k = easeOutBack(clamp(cEl / 0.13, 0, 1))
								torsoYaw = lerp(torsoYaw, 48, k)
								pelvisYaw = lerp(pelvisYaw, 28, k)
								rUpperPitch = lerp(rUpperPitch, 88 + camPitch * 0.6, k)
								rUpperYaw = lerp(rUpperYaw, 54, k)
								rForePitch = lerp(rForePitch, 12, k)
								rHandPitch = lerp(rHandPitch, -64, k)
							else
								local k = easeOutBack(clamp(cEl / 0.14, 0, 1))
								torsoPitch = lerp(torsoPitch, -20, k)
								torsoYaw = lerp(torsoYaw, 36, k)
								rShoulderOff = V(0, 0.06 * k, -0.34 * k)
								rUpperPitch = lerp(rUpperPitch, 96 + camPitch * 0.6, k)
								rForePitch = lerp(rForePitch, 4, k)
								rHandPitch = lerp(rHandPitch, -84, k)
							end
						else
							-- Passo 4 em Judge: Corte de Montante + Lançamento Giratório
							if not gsProj.active then showHandGreatsword = true end
							if cEl < 0.16 then
								local w = easeOutQuad(cEl / 0.16)
								torsoPitch = lerp(torsoPitch, 22, w)
								rUpperPitch = lerp(rUpperPitch, 158, w)
								rForePitch = lerp(rForePitch, 28, w)
								lUpperPitch = lerp(lUpperPitch, 62, w)
							else
								local k = easeOutBack(clamp((cEl - 0.16) / 0.12, 0, 1))
								torsoPitch = lerp(22, -32, k)
								torsoYaw = lerp(torsoYaw, 46, k)
								rUpperPitch = lerp(158, 36, k)
								rForePitch = lerp(28, 12, k)
								rHandPitch = lerp(0, -68, k)
							end
						end
					else
						-- ENRAGED / ECSTASY: Coreografia Dupla Completa de Justice & Splendor
						showHandJustice = true
						showHandSplendor = true
						if cb.uppercut then
							local k = easeOutBack(clamp(cEl / 0.16, 0, 1))
							torsoPitch = lerp(torsoPitch, -24, k)
							rUpperPitch = lerp(rUpperPitch, 154, k)
							lUpperPitch = lerp(lUpperPitch, 154, k)
							rForePitch, lForePitch = lerp(rForePitch, 18, k), lerp(lForePitch, 18, k)
							rHandPitch, lHandPitch = -56 * k, -56 * k
						elseif cb.step == 1 then
							local k = easeOutBack(clamp(cEl / 0.13, 0, 1))
							torsoYaw = lerp(torsoYaw, 46, k)
							lUpperPitch = lerp(lUpperPitch, 96, k)
							lUpperYaw = lerp(lUpperYaw, 52, k)
							lForePitch = lerp(lForePitch, 16, k)
							lHandPitch = -68 * k
						elseif cb.step == 2 then
							local k = easeOutBack(clamp(cEl / 0.13, 0, 1))
							torsoYaw = lerp(torsoYaw, -48, k)
							rUpperPitch = lerp(rUpperPitch, 98, k)
							rUpperYaw = lerp(rUpperYaw, -54, k)
							rForePitch = lerp(rForePitch, 16, k)
							rHandPitch = -68 * k
						elseif cb.step == 3 then
							local k = easeOutBack(clamp(cEl / 0.14, 0, 1))
							torsoPitch = lerp(torsoPitch, -18, k)
							lUpperPitch, rUpperPitch = lerp(lUpperPitch, 92, k), lerp(rUpperPitch, 92, k)
							lUpperYaw, rUpperYaw = lerp(lUpperYaw, 48, k), lerp(rUpperYaw, -48, k)
							lForePitch, rForePitch = lerp(lForePitch, 14, k), lerp(rForePitch, 14, k)
							lHandRoll, rHandRoll = -65 * k, 65 * k
						else
							if cEl < 0.15 then
								local w = easeOutQuad(cEl / 0.15)
								torsoY += 0.34 * w
								torsoPitch = lerp(torsoPitch, 24, w)
								lUpperPitch, rUpperPitch = lerp(lUpperPitch, 164, w), lerp(rUpperPitch, 164, w)
								lForePitch, rForePitch = lerp(lForePitch, 22, w), lerp(rForePitch, 22, w)
							else
								local k = easeOutBack(clamp((cEl - 0.15) / 0.11, 0, 1))
								torsoY -= 0.56 * k
								torsoPitch = lerp(24, -34, k)
								lUpperPitch, rUpperPitch = lerp(164, 34, k), lerp(164, 34, k)
								lUpperYaw, rUpperYaw = lerp(0, -24, k), lerp(0, 24, k)
								lHandPitch, rHandPitch = -64 * k, -64 * k
							end
						end
					end

					if not cb.lungeDone and cEl >= 0.03 then
						cb.lungeDone = true
						local _, tHRP = findNearestTarget(c, hrp.Position, COMBO_RANGE + 8, nil)
						if tHRP then
							snapTurnTowards(hrp, tHRP.Position, inFP)
							local d = (tHRP.Position - hrp.Position).Magnitude
							if d > 4.2 and d < 20.0 then
								local dir = V(tHRP.Position.X - hrp.Position.X, 0, tHRP.Position.Z - hrp.Position.Z).Unit
								hrp.AssemblyLinearVelocity = dir * (cb.step == 4 and 42 or 26)
							end
						else
							hrp.AssemblyLinearVelocity = hrp.AssemblyLinearVelocity + hrp.CFrame.LookVector * 18
						end
					end

					local hitTime = (cb.step == 4) and 0.19 or 0.08
					if not cb.arcDone and cEl >= (hitTime - 0.02) then
						cb.arcDone = true
						local slashRoll = (cb.step == 1 and 26) or (cb.step == 2 and -26) or (cb.step == 3 and 0) or 90
						local slashCF = hrp.CFrame * C(0, 0.35, -2.9) * angles(0, 0, slashRoll)
						if hasSwordsDrawn then
							spawnSlashArc(STATE, slashCF, PALETTE.JUSTICE_BLADE, 5.4, 1.5, 0.22)
							spawnSlashArc(STATE, slashCF * angles(0, 0, -slashRoll * 2), PALETTE.SPLENDOR_BLADE, 5.4, 1.5, 0.22)
						else
							spawnSlashArc(STATE, slashCF, PALETTE.LIGHT_GOLD, cb.step == 4 and 6.8 or 5.0, cb.step == 4 and 1.9 or 1.3, 0.22)
						end
					end

					if not cb.hitDone and cEl >= hitTime then
						cb.hitDone = true
						local impactSpot = (hrp.CFrame * C(0, 0.2, -3.4)).Position
						local hits = findTargetsInRadius(c, impactSpot, cb.step == 4 and 9.5 or 7.2)

						if not hasSwordsDrawn and cb.step == 4 and not cb.uppercut then
							showHandGreatsword = false
							gsProj.active = true
							gsProj.startTime = now
							gsProj.originPos = impactSpot
							gsProj.pos = impactSpot
							gsProj.rethrowDone = false
							gsProj.trailTick = 0
							local tChar, tHRP = findNearestTarget(c, impactSpot, THROW_RANGE, nil)
							gsProj.targetChar = tChar
							local aimPos = tHRP and tHRP.Position or getLookAimPos(cam, hrp, THROW_RANGE)
							local dir = (aimPos - impactSpot)
							dir = (dir.Magnitude > 0.1) and dir.Unit or hrp.CFrame.LookVector
							gsProj.vel = dir * 78
							Core.playSFX("SHATTER", 1.12, 0.96, "PARRY")
							Core.spawnRing(impactSpot, PALETTE.LIGHT_GOLD, 1.0, 7.2, 0.24)
						end

						if cb.step == 4 then
							Core.playSFX("PARRY", 0.84, 1.0)
							Core.spawnRing(impactSpot, hasSwordsDrawn and fc.wingOut or PALETTE.LIGHT_GOLD, 1.2, 10.5, 0.28)
							Core.spawnFlash(impactSpot, PALETTE.LIGHT_CORE, 1.4, 6.8, 0.22)
							if cb.slamDown or hasSwordsDrawn then
								spawnHolyPillar(STATE, c, impactSpot, hasSwordsDrawn and fc.wingOut or PALETTE.LIGHT_GOLD, 1.8, 22, 0.34)
								spawnGroundCraterDebris(STATE, c, impactSpot, 4.0, 8, PALETTE.LIGHT_GOLD)
							end
						end

						for _, hit in ipairs(hits) do
							local kb = cb.uppercut and UPPERCUT_KB or (cb.step == 4 and FINISHER_KB or (cb.step == 3 and SCISSOR_KB or SLASH_KB))
							if cb.uppercut then
								hrp.AssemblyLinearVelocity = V(hrp.AssemblyLinearVelocity.X * 0.4, 58, hrp.AssemblyLinearVelocity.Z * 0.4)
							end
							Core.playSFX("PARRY", 1.05 + cb.step * 0.05, 0.92)
							Core.triggerHitstop(cb.step == 4 and 0.08 or 0.035, PALETTE.LIGHT_GOLD)
							Core.spawnFlash(hit.hrp.Position, hasSwordsDrawn and PALETTE.SPLENDOR_BLADE or PALETTE.LIGHT_GOLD, 0.9, 4.4, 0.18)
							Core.applyF3XKnockback(hit.char, hit.hrp.Position - hrp.Position, kb)
							Core.addStyleBonus(cb.step == 4 and "+HEAVENLY CLEAVE" or "+ANGELIC SLASH", cb.step == 4 and 190 or 85, PALETTE.LIGHT_GOLD)
						end
					end
				else
					cb.active = false
				end
			end

			-------------------------------------------------------------------
			-- PROJÉTIL DO MONTANTE GIRATÓRIO + RE-ARREMESSO EM FASE 2
			-------------------------------------------------------------------
			local gsCF = nil
			if gsProj.active then
				local gEl = now - gsProj.startTime
				gsProj.pos = gsProj.pos + gsProj.vel * dtStep
				local spinYaw = (gEl * 1080) % 360
				gsCF = C(gsProj.pos) * angles(0, spinYaw, 10)

				gsProj.trailTick += dtStep
				if gsProj.trailTick >= 0.14 then
					gsProj.trailTick = 0
					Core.spawnRing(gsProj.pos, PALETTE.LIGHT_GOLD, 0.6, 2.8, 0.14)
				end

				local hitDetected = false
				local hitPos = gsProj.pos
				for _, hit in ipairs(findTargetsInRadius(c, gsProj.pos, 5.8)) do
					hitDetected = true
					hitPos = hit.hrp.Position
					Core.playSFX("PARRY", 1.0, 0.96)
					Core.triggerHitstop(0.07, PALETTE.LIGHT_GOLD)
					Core.spawnFlash(hitPos, PALETTE.LIGHT_GOLD, 1.3, 6.2, 0.22)
					Core.applyF3XKnockback(hit.char, gsProj.vel, FINISHER_KB)
					Core.addStyleBonus("+GREATSWORD THROW", 210, PALETTE.LIGHT_GOLD)
					break
				end

				if not hitDetected and not gsProj.rethrowDone and gEl >= 0.58 and formName ~= "JUDGE" then
					gsProj.rethrowDone = true
					local prevPos = hrp.Position
					hrp.CFrame = C(gsProj.pos)
					hrp.AssemblyLinearVelocity = Vector3.zero
					local _, newHRP = findNearestTarget(c, gsProj.pos, THROW_RANGE, nil)
					local nextDir = newHRP and (newHRP.Position - gsProj.pos).Unit or (cam and cam.CFrame.LookVector or hrp.CFrame.LookVector)
					gsProj.vel = nextDir * 94
					Core.fireDualBeams(prevPos, (prevPos + gsProj.pos) * 0.5, gsProj.pos, fc.wingOut, PALETTE.LIGHT_GOLD, 0.22, 0.14, false, 0.20)
					Core.playSFX("COIN_FLIP", 1.25, 0.96, "PARRY")
				elseif hitDetected or gEl >= 1.45 then
					gsProj.active = false
					Core.spawnRing(hitPos, PALETTE.LIGHT_GOLD, 0.9, 6.8, 0.22)
				end
			end

			-------------------------------------------------------------------
			-- GOLPE 2: [E] LANÇA DE LUZ (Teleporte Mergulho / Blitz + Arremesso)
			-------------------------------------------------------------------
			local sp = STATE.custom.spear
			local spearCF = nil
			if sp.active then
				wingFlareBonus = math.max(wingFlareBonus, 26)
				local sEl = (now - sp.startTime) * speedScale
				local doTwoDives = (formName ~= "JUDGE")

				if sp.phase == 1 then
					showHandSpear = true
					local tHRP = sp.targetChar and Core.getTargetRoot(sp.targetChar)
					if tHRP then
						sp.diveDir = (tHRP.Position - hrp.Position).Unit
						snapTurnTowards(hrp, tHRP.Position, inFP)
					end
					hrp.AssemblyLinearVelocity = V(0, 2, 0)
					torsoPitch = -18
					rUpperPitch = 148
					rForePitch = 16
					rHandPitch = -86
					lUpperRoll = 36
					if sEl >= 0.22 then
						sp.phase = 2
						sp.startTime = now
						sp.diveHit = false
						Core.playSFX("DASH", 1.28, 1.0, "PARRY")
					end
				elseif sp.phase == 2 then
					showHandSpear = true
					hrp.AssemblyLinearVelocity = sp.diveDir * 102
					torsoPitch = -36
					rUpperPitch = 136
					rForePitch = 8
					rHandPitch = -88
					lUpperPitch = -42

					if not sp.diveHit then
						local tipPos = (hrp.CFrame * C(0.6, 0, -4.0)).Position
						local hits = findTargetsInRadius(c, tipPos, 7.6)
						local hitFloor = (not isAir and sEl > 0.08)
						if #hits > 0 or hitFloor or sEl >= 0.26 then
							sp.diveHit = true
							sp.divesDone += 1
							local blastPos = (#hits > 0) and hits[1].hrp.Position or tipPos
							Core.playSFX("PARRY", 0.88, 1.0)
							Core.spawnRing(blastPos, PALETTE.LIGHT_GOLD, 1.4, 10.5, 0.28)
							Core.spawnFlash(blastPos, PALETTE.LIGHT_CORE, 1.3, 6.4, 0.22)
							spawnHolyPillar(STATE, c, blastPos, PALETTE.LIGHT_GOLD, 1.9, 24, 0.34)
							if hitFloor then
								spawnGroundCraterDebris(STATE, c, blastPos, 4.2, 8, PALETTE.LIGHT_GOLD)
							end
							for _, hit in ipairs(hits) do
								Core.triggerHitstop(0.06, PALETTE.LIGHT_GOLD)
								Core.applyF3XKnockback(hit.char, sp.diveDir, SPEAR_DIVE_KB)
								Core.addStyleBonus("+SPEAR IMPALE", 175, PALETTE.LIGHT_GOLD)
							end

							if doTwoDives and sp.divesDone < 2 then
								local oldPos = hrp.Position
								local nChar, nHRP = findNearestTarget(c, oldPos, SPEAR_RANGE, nil)
								sp.targetChar = nChar
								if nHRP then
									local sideAng = (math.random() * math.pi * 2)
									local flankPos = nHRP.Position + V(math.cos(sideAng) * 12, 5.5, math.sin(sideAng) * 12)
									sp.diveDir = (nHRP.Position - flankPos).Unit
									hrp.CFrame = C(flankPos, nHRP.Position)
									hrp.AssemblyLinearVelocity = Vector3.zero
									Core.fireDualBeams(oldPos, (oldPos + flankPos) * 0.5, flankPos, fc.wingOut, PALETTE.LIGHT_GOLD, 0.24, 0.14, false, 0.20)
									Core.playSFX("COIN_FLIP", 1.24, 0.96, "PARRY")
									sp.phase = 1
									sp.startTime = now
								else
									sp.phase = 4
									sp.startTime = now
								end
							else
								sp.phase = 4
								sp.startTime = now
								hrp.AssemblyLinearVelocity = (-hrp.CFrame.LookVector * 28) + V(0, 26, 0)
							end
						end
					end
				elseif sp.phase == 4 then
					if not sp.thrown then
						showHandSpear = true
						local w = clamp(sEl / 0.18, 0, 1)
						torsoYaw = lerp(torsoYaw, 46, w)
						rUpperPitch = lerp(rUpperPitch, 146, w)
						rForePitch = lerp(rForePitch, 32, w)
						rHandPitch = -82
						if sEl >= 0.18 then
							sp.thrown = true
							sp.projActive = true
							sp.projStart = now
							sp.trailTick = 0
							local launchPos = (hrp.CFrame * C(0.9, 0.8, -2.4)).Position
							local tChar, tHRP = findNearestTarget(c, launchPos, SPEAR_RANGE, nil)
							sp.targetChar = tChar
							local aimPos = tHRP and tHRP.Position or getLookAimPos(cam, hrp, SPEAR_RANGE)
							local dir = (aimPos - launchPos)
							dir = (dir.Magnitude > 0.1) and dir.Unit or hrp.CFrame.LookVector
							sp.projOrigin = launchPos
							sp.projPos = launchPos
							sp.projVel = dir * SPEAR_SPEED
							Core.playSFX("SHATTER", 1.18, 1.0, "PARRY")
							Core.spawnRing(launchPos, PALETTE.LIGHT_GOLD, 0.8, 4.6, 0.20)
						end
					else
						local k = easeOutBack(clamp((sEl - 0.18) / 0.14, 0, 1))
						torsoYaw = lerp(46, -34, k)
						rUpperPitch = lerp(146, 82, k)
						rForePitch = lerp(32, 8, k)
						if sEl >= 0.42 then
							sp.phase = 5
						end
					end
				end

				if sp.projActive then
					local pEl = now - sp.projStart
					local tHRP = sp.targetChar and Core.getTargetRoot(sp.targetChar)
					if tHRP and pEl < 0.45 then
						local desired = (tHRP.Position - sp.projPos)
						if desired.Magnitude > 0.1 then
							sp.projVel = sp.projVel.Unit:Lerp(desired.Unit, 0.08).Unit * SPEAR_SPEED
						end
					end
					sp.projPos = sp.projPos + sp.projVel * dtStep
					local dir = (sp.projVel.Magnitude > 0.1) and sp.projVel.Unit or V(0, 0, -1)
					spearCF = C(sp.projPos, sp.projPos + dir)

					sp.trailTick += dtStep
					if sp.trailTick >= 0.12 then
						sp.trailTick = 0
						Core.spawnRing(sp.projPos, PALETTE.LIGHT_GOLD, 0.45, 2.2, 0.14)
					end

					local hitDetected = false
					local hitPos = sp.projPos
					local hitChar = nil
					for _, hit in ipairs(findTargetsInRadius(c, sp.projPos, 6.2)) do
						hitDetected = true
						hitPos = hit.hrp.Position
						hitChar = hit.char
						break
					end
					if not hitDetected then
						local wallHit = raycastSurface(sp.projPos - dir * 1.5, dir * 3.5, { c, getDebrisFolder() })
						if wallHit then
							hitDetected = true
							hitPos = wallHit.Position
						end
					end

					if hitDetected or pEl >= 1.55 then
						sp.projActive = false
						sp.active = false
						sp.phase = 0
						Core.playSFX("PARRY", 0.92, 1.0)
						Core.spawnRing(hitPos, PALETTE.LIGHT_GOLD, 1.2, 11.5, 0.30)
						Core.spawnFlash(hitPos, PALETTE.LIGHT_CORE, 1.6, 7.6, 0.24)
						spawnHolyPillar(STATE, c, hitPos, PALETTE.LIGHT_GOLD, 2.0, 26, 0.36)
						if hitChar then
							Core.triggerHitstop(0.09, PALETTE.LIGHT_GOLD)
							Core.fireDualBeams(sp.projOrigin, (sp.projOrigin + hitPos) * 0.5 + V(0, 2, 0), hitPos, PALETTE.LIGHT_GOLD, PALETTE.LIGHT_CORE, 0.22, 0.36, false, 0.24)
							Core.applyF3XKnockback(hitChar, sp.projVel, SPEAR_THROW_KB)
							Core.addStyleBonus("+SPEAR OF LIGHT!", 230, PALETTE.LIGHT_GOLD)
						end
					end
				elseif sp.phase == 5 then
					sp.active = false
					sp.phase = 0
				end
			end

			-------------------------------------------------------------------
			-- GOLPE 3: [F] MACHADOS GÊMEOS (Judge) OU RODA JUSTICE & SPLENDOR (Enraged/Ecstasy)
			-------------------------------------------------------------------
			local tm = STATE.custom.throwMove
			local axeLCF, axeRCF, wheelCF = nil, nil, nil
			if tm.active then
				local tEl = (now - tm.startTime) * speedScale
				if not tm.launched then
					wingFlareBonus = math.max(wingFlareBonus, 20)
					if tm.mode == "AXES" then
						showHandAxes = true
						local w = easeOutQuad(clamp(tEl / 0.20, 0, 1))
						torsoPitch = lerp(torsoPitch, 18, w)
						lUpperPitch, rUpperPitch = lerp(lUpperPitch, 112, w), lerp(rUpperPitch, 112, w)
						lUpperYaw, rUpperYaw = lerp(lUpperYaw, -46, w), lerp(rUpperYaw, 46, w)
						lForePitch, rForePitch = lerp(lForePitch, 32, w), lerp(rForePitch, 32, w)
					else
						if not isEcstasy then
							showHandJustice = false
							showHandSplendor = false
						end
						local w = easeOutQuad(clamp(tEl / 0.22, 0, 1))
						torsoPitch = lerp(torsoPitch, 20, w)
						lUpperPitch, rUpperPitch = lerp(lUpperPitch, 152, w), lerp(rUpperPitch, 152, w)
						lUpperRoll, rUpperRoll = lerp(lUpperRoll, -24, w), lerp(rUpperRoll, 24, w)
						wheelCF = hrp.CFrame * C(0, 2.55, -0.35) * angles(0, (tEl * 720) % 360, 0)
					end

					if tEl >= 0.22 then
						tm.launched = true
						tm.projActive = true
						tm.projStart = now
						local launchPos = (hrp.CFrame * C(0, 0.8, -2.2)).Position
						local tChar, tHRP = findNearestTarget(c, launchPos, THROW_RANGE, nil)
						tm.targetChar = tChar
						local aimPos = tHRP and tHRP.Position or getLookAimPos(cam, hrp, THROW_RANGE)
						local dir = (aimPos - launchPos)
						dir = (dir.Magnitude > 0.1) and dir.Unit or hrp.CFrame.LookVector
						local right = dir:Cross(V(0, 1, 0))
						right = (right.Magnitude > 0.05) and right.Unit or hrp.CFrame.RightVector
						tm.originPos = launchPos

						if tm.mode == "AXES" then
							tm.axeLPos = launchPos - right * 1.4
							tm.axeRPos = launchPos + right * 1.4
							tm.axeLVel = (dir - right * 0.28).Unit * AXE_SPEED
							tm.axeRVel = (dir + right * 0.28).Unit * AXE_SPEED
						else
							tm.wheelPos = launchPos
							tm.wheelVel = dir * SWORD_THROW_SPEED
						end
						Core.playSFX("SHATTER", 1.15, 1.0, "PARRY")
						Core.spawnRing(launchPos, tm.mode == "AXES" and PALETTE.LIGHT_GOLD or fc.wingOut, 0.8, 4.8, 0.20)
					end
				elseif tEl < 0.36 then
					local fK = easeOutBack(clamp((tEl - 0.22) / 0.14, 0, 1))
					torsoPitch = lerp(20, -24, fK)
					lUpperPitch, rUpperPitch = lerp(142, 46, fK), lerp(142, 46, fK)
				end

				if tm.projActive then
					local pEl = now - tm.projStart
					local tHRP = tm.targetChar and Core.getTargetRoot(tm.targetChar)
					if not tHRP then
						local nc, nh = findNearestTarget(c, tm.mode == "AXES" and ((tm.axeLPos + tm.axeRPos) * 0.5) or tm.wheelPos, 74, nil)
						tm.targetChar = nc
						tHRP = nh
					end

					if tm.mode == "AXES" then
						if tHRP then
							local dL = (tHRP.Position - tm.axeLPos)
							local dR = (tHRP.Position - tm.axeRPos)
							if dL.Magnitude > 0.2 then tm.axeLVel = tm.axeLVel.Unit:Lerp(dL.Unit, clamp(0.05 + pEl * 0.16, 0.05, 0.24)).Unit * AXE_SPEED end
							if dR.Magnitude > 0.2 then tm.axeRVel = tm.axeRVel.Unit:Lerp(dR.Unit, clamp(0.05 + pEl * 0.16, 0.05, 0.24)).Unit * AXE_SPEED end
						end
						tm.axeLPos = tm.axeLPos + tm.axeLVel * dtStep
						tm.axeRPos = tm.axeRPos + tm.axeRVel * dtStep
						local spinDeg = (pEl * 1440) % 360
						axeLCF = C(tm.axeLPos, tm.axeLPos + tm.axeLVel) * angles(spinDeg, 0, 18)
						axeRCF = C(tm.axeRPos, tm.axeRPos + tm.axeRVel) * angles(spinDeg, 0, -18)

						local hitDetected, hitPos, hitChar = false, (tm.axeLPos + tm.axeRPos) * 0.5, nil
						for _, pPos in ipairs({ tm.axeLPos, tm.axeRPos }) do
							for _, hit in ipairs(findTargetsInRadius(c, pPos, 5.6)) do
								hitDetected = true
								hitPos = hit.hrp.Position
								hitChar = hit.char
								break
							end
							if hitDetected then break end
						end

						if hitDetected or pEl >= 1.65 then
							tm.projActive = false
							tm.active = false
							Core.playSFX("SHATTER", 0.96, 1.0, "PARRY")
							Core.spawnRing(hitPos, PALETTE.LIGHT_GOLD, 1.2, 9.6, 0.28)
							Core.spawnFlash(hitPos, PALETTE.LIGHT_GOLD, 1.5, 6.8, 0.24)
							if hitChar then
								Core.playSFX("PARRY", 1.08, 0.96)
								Core.triggerHitstop(0.08, PALETTE.LIGHT_GOLD)
								Core.fireDualBeams(tm.originPos, (tm.originPos + hitPos) * 0.5 + V(0, 2, 0), hitPos, PALETTE.LIGHT_GOLD, PALETTE.LIGHT_CORE, 0.20, 0.34, false, 0.22)
								Core.applyF3XKnockback(hitChar, tm.axeLVel + tm.axeRVel, AXE_KB)
								Core.addStyleBonus("+TWIN AXES", 200, PALETTE.LIGHT_GOLD)
							end
						end
					else
						if not isEcstasy then
							showHandJustice = false
							showHandSplendor = false
						end
						if tHRP then
							local des = (tHRP.Position - tm.wheelPos)
							if des.Magnitude > 0.2 then
								tm.wheelVel = tm.wheelVel.Unit:Lerp(des.Unit, clamp(0.06 + pEl * 0.14, 0.06, 0.22)).Unit * SWORD_THROW_SPEED
							end
						end
						tm.wheelPos = tm.wheelPos + tm.wheelVel * dtStep
						wheelCF = C(tm.wheelPos) * angles(0, (pEl * 1620) % 360, 0)

						tm.trailTick += dtStep
						if tm.trailTick >= 0.13 then
							tm.trailTick = 0
							Core.spawnRing(tm.wheelPos, fc.wingOut, 0.7, 3.6, 0.15)
						end

						local hitDetected, hitPos, hitChar = false, tm.wheelPos, nil
						for _, hit in ipairs(findTargetsInRadius(c, tm.wheelPos, 6.4)) do
							hitDetected = true
							hitPos = hit.hrp.Position
							hitChar = hit.char
							break
						end

						if not hitDetected and not tm.rethrowDone and pEl >= 0.62 then
							tm.rethrowDone = true
							local oldPos = hrp.Position
							hrp.CFrame = C(tm.wheelPos)
							hrp.AssemblyLinearVelocity = Vector3.zero
							local nc, nh = findNearestTarget(c, tm.wheelPos, THROW_RANGE, nil)
							tm.targetChar = nc
							local dir = nh and (nh.Position - tm.wheelPos).Unit or (cam and cam.CFrame.LookVector or hrp.CFrame.LookVector)
							tm.wheelVel = dir * (SWORD_THROW_SPEED + 12)
							Core.fireDualBeams(oldPos, (oldPos + tm.wheelPos) * 0.5, tm.wheelPos, PALETTE.JUSTICE_BLADE, PALETTE.SPLENDOR_BLADE, 0.26, 0.18, false, 0.22)
							Core.playSFX("COIN_FLIP", 1.32, 0.98, "PARRY")
						elseif hitDetected or pEl >= 1.55 then
							tm.projActive = false
							tm.active = false
							Core.playSFX("SHATTER", 0.88, 1.0, "PARRY")
							Core.spawnRing(hitPos, PALETTE.JUSTICE_BLADE, 1.4, 12.0, 0.30)
							Core.spawnRing(hitPos + V(0, 0.3, 0), PALETTE.SPLENDOR_BLADE, 1.0, 9.0, 0.24)
							Core.spawnFlash(hitPos, PALETTE.LIGHT_CORE, 1.7, 8.2, 0.26)
							if hitChar then
								Core.playSFX("PARRY", 0.94, 1.0)
								Core.triggerHitstop(0.10, PALETTE.SPLENDOR_BLADE)
								Core.fireDualBeams(tm.originPos, (tm.originPos + hitPos) * 0.5 + V(0, 2.2, 0), hitPos, PALETTE.JUSTICE_BLADE, PALETTE.SPLENDOR_BLADE, 0.24, 0.40, false, 0.24)
								Core.applyF3XKnockback(hitChar, tm.wheelVel, SWORD_WHEEL_KB)
								Core.addStyleBonus("+SPLENDOR IS JUSTICE!", 280, PALETTE.SPLENDOR_BLADE)
							end
						end
					end
				elseif tm.launched and tEl >= 0.40 then
					tm.active = false
				end
			end

			-------------------------------------------------------------------
			-- GOLPE 4: [R] ESPADAS ESPIRAIS (8 Escudos Orbitantes -> Convergência)
			-------------------------------------------------------------------
			local sps = STATE.custom.spiral
			local spiralMap = {}
			if sps.active then
				local anyAlive = false
				if not sps.converging then
					local spEl = now - sps.startTime
					if spEl >= SPIRAL_DURATION then
						sps.active = false
					else
						local orbitCenter = hrp.Position + V(0, 0.4, 0)
						local baseSpin = t * 4.2
						for i = 1, 8 do
							local sw = sps.swords[i]
							if sw.alive then
								anyAlive = true
								local ang = baseSpin + ((i - 1) / 8) * math.pi * 2
								local pos = orbitCenter + V(math.cos(ang) * SPIRAL_RADIUS, math.sin(t * 5 + i) * 0.35, math.sin(ang) * SPIRAL_RADIUS)
								local tangent = V(-math.sin(ang), 0, math.cos(ang))
								sw.pos = pos
								sw.cf = C(pos, pos + tangent)
								spiralMap["spiral" .. i] = sw.cf

								for _, hit in ipairs(findTargetsInRadius(c, pos, 3.6)) do
									sw.alive = false
									Core.playSFX("PARRY", 1.18, 0.92)
									Core.spawnFlash(hit.hrp.Position, PALETTE.LIGHT_GOLD, 1.0, 4.4, 0.18)
									Core.applyF3XKnockback(hit.char, hit.hrp.Position - orbitCenter, SPIRAL_KB)
									Core.addStyleBonus("+SPIRAL PIERCE", 130, PALETTE.LIGHT_GOLD)
									break
								end
							else
								spiralMap["spiral" .. i] = PARK_CF
							end
						end
						if not anyAlive then sps.active = false end
					end
				else
					local cEl = now - sps.convergeStart
					local tHRP = sps.targetChar and Core.getTargetRoot(sps.targetChar)
					local targetCenter = tHRP and tHRP.Position or sps.centerPos

					if cEl < 0.28 then
						for i = 1, 8 do
							local sw = sps.swords[i]
							if sw.alive then
								anyAlive = true
								local ang = ((i - 1) / 8) * math.pi * 2
								local pos = targetCenter + V(math.cos(ang) * 7.5, 0.3, math.sin(ang) * 7.5)
								sw.startPos = pos
								sw.pos = pos
								sw.cf = C(pos, targetCenter)
								spiralMap["spiral" .. i] = sw.cf
							else
								spiralMap["spiral" .. i] = PARK_CF
							end
						end
					elseif cEl < 0.56 then
						if sps.convergePaused then
							sps.convergePaused = false
							Core.playSFX("SHATTER", 1.32, 1.0, "PARRY")
							Core.spawnFlash(targetCenter, PALETTE.LIGHT_GOLD, 1.2, 6.2, 0.20)
						end
						local k = clamp((cEl - 0.28) / 0.24, 0, 1)
						for i = 1, 8 do
							local sw = sps.swords[i]
							if sw.alive then
								anyAlive = true
								local pos = sw.startPos:Lerp(targetCenter, k)
								sw.pos = pos
								sw.cf = C(pos, targetCenter)
								spiralMap["spiral" .. i] = sw.cf
								for _, hit in ipairs(findTargetsInRadius(c, pos, 3.8)) do
									sw.alive = false
									Core.playSFX("PARRY", 1.15, 0.96)
									Core.spawnFlash(hit.hrp.Position, PALETTE.LIGHT_GOLD, 1.3, 5.8, 0.20)
									Core.applyF3XKnockback(hit.char, targetCenter - sw.startPos, SPIRAL_KB)
									Core.addStyleBonus("+JUDGEMENT BLADES!", 240, PALETTE.LIGHT_GOLD)
									break
								end
							else
								spiralMap["spiral" .. i] = PARK_CF
							end
						end
					else
						sps.active = false
					end
					if not anyAlive then sps.active = false end
				end
			else
				for i = 1, 8 do
					spiralMap["spiral" .. i] = PARK_CF
				end
			end

			-------------------------------------------------------------------
			-- MONTAGEM FINAL DA HIERARQUIA DE CFRAMES & APLICAÇÃO NOS BUCKETS
			-------------------------------------------------------------------
			local rootCenterCF = hrp.CFrame * C(0, torsoY, 0)
			local pelvisBaseCF = rootCenterCF * C(0, GAB_PELVIS_OFFSET, 0) * angles(pelvisPitch, pelvisYaw, pelvisRoll)
			local abdomenCF = pelvisBaseCF * C(0, GAB_ABDOMEN_OFFSET - GAB_PELVIS_OFFSET, 0) * angles(torsoPitch * 0.45, torsoYaw * 0.45, torsoRoll * 0.45)
			local chestCF = abdomenCF * C(0, GAB_CHEST_OFFSET - GAB_ABDOMEN_OFFSET, 0) * angles(torsoPitch * 0.55, torsoYaw * 0.55, torsoRoll * 0.55)
			local torsoCF = abdomenCF

			local headPitch = camPitch * 0.85 - (pelvisPitch + torsoPitch) * 0.42 + hoverPulse * 2.2 * idleWeight
			local headYaw = camYawLocal * 0.78 - (pelvisYaw + torsoYaw) * 0.32
			local headCF = chestCF * C(0, 1.08, -0.02) * angles(headPitch, headYaw, -(pelvisRoll + torsoRoll) * 0.35)

			-- Auréola Pontiaguda Flutuando Atrás da Cabeça e Ombros
			local haloCF = headCF * C(0, 0.56 + math.sin(t * 2.4) * 0.05, 0.56) * angles(-10 + math.sin(t * 2.0) * 2.5, 0, math.cos(t * 1.8) * 2.0)

			local shoulderL = chestCF * C(-1.12, 0.28, 0) * C(lShoulderOff)
			local shoulderR = chestCF * C(1.12, 0.28, 0) * C(rShoulderOff)
			if STATE.fpArms and cam then
				shoulderL = cam.CFrame * C(-1.08, -0.82, -0.88) * angles(-camPitch * 0.2, 0, 0) * C(lShoulderOff)
				shoulderR = cam.CFrame * C(1.06, -0.82, -0.90) * angles(-camPitch * 0.2, 0, 0) * C(rShoulderOff)
			end

			local lUpperCF = shoulderL * angles(lUpperPitch, lUpperYaw, lUpperRoll)
			local lForeCF = lUpperCF * C(0, -GAB_UPPER_ARM_LEN, 0) * angles(lForePitch, 0, 0)
			local lHandCF = lForeCF * C(0, -GAB_FOREARM_LEN, 0) * angles(lHandPitch, lHandYaw, lHandRoll)

			local rUpperCF = shoulderR * angles(rUpperPitch, rUpperYaw, rUpperRoll)
			local rForeCF = rUpperCF * C(0, -GAB_UPPER_ARM_LEN, 0) * angles(rForePitch, 0, 0)
			local rHandCF = rForeCF * C(0, -GAB_FOREARM_LEN, 0) * angles(rHandPitch, rHandYaw, rHandRoll)

			local hipL = pelvisBaseCF * C(-0.44, GAB_HIP_Y, 0)
			local hipR = pelvisBaseCF * C(0.44, GAB_HIP_Y, 0)
			local lThighCF = hipL * angles(lThighP, lThighY, -4)
			local rThighCF = hipR * angles(rThighP, rThighY, 4)
			local lShinCF = lThighCF * C(0, -GAB_THIGH_LEN, 0) * angles(lShinP, 0, 0)
			local rShinCF = rThighCF * C(0, -GAB_THIGH_LEN, 0) * angles(rShinP, 0, 0)
			local lFootCF = lShinCF * C(0, -GAB_SHIN_LEN, 0) * angles(lFootP, 0, 0)
			local rFootCF = rShinCF * C(0, -GAB_SHIN_LEN, 0) * angles(rFootP, 0, 0)

			-- 6 Grupos de Asas de Luz Majestosas (~10.5 studs abertas)
			local wingFlap = math.sin(t * (isEnraged and 5.4 or 2.8)) * (4.8 + STATE.airBlend * 4.4)
			local dashTuck = STATE.dash.active and 24 or 0
			local sprintSweep = STATE.sprintBlend * 14
			local flare = wingFlareBonus + (STATE.isGliding and 18 or 0)

			local wingBaseCF = chestCF * C(0, 0.26, 0.50)
			local wingMap = {
				wingL1 = wingBaseCF * C(-0.24, 0.26, 0)    * angles(-30 - wingFlap * 0.4, -56 - flare * 0.35 + sprintSweep + dashTuck, 18 - wingFlap * 0.5),
				wingL2 = wingBaseCF * C(-0.22, 0.04, 0.04) * angles(-6 - wingFlap * 0.3,  -62 - flare * 0.35 + sprintSweep + dashTuck, 10 - wingFlap * 0.4),
				wingL3 = wingBaseCF * C(-0.18, -0.20, 0.08)* angles(16 - wingFlap * 0.2,  -66 - flare * 0.30 + sprintSweep + dashTuck, 2 - wingFlap * 0.3),
				wingR1 = wingBaseCF * C(0.24, 0.26, 0)     * angles(-30 - wingFlap * 0.4, 56 + flare * 0.35 - sprintSweep - dashTuck, -18 + wingFlap * 0.5),
				wingR2 = wingBaseCF * C(0.22, 0.04, 0.04)  * angles(-6 - wingFlap * 0.3,  62 + flare * 0.35 - sprintSweep - dashTuck, -10 + wingFlap * 0.4),
				wingR3 = wingBaseCF * C(0.18, -0.20, 0.08) * angles(16 - wingFlap * 0.2,  66 + flare * 0.30 - sprintSweep - dashTuck, -2 + wingFlap * 0.3),
			}

			local function applyBucket(bucketName, parentMap, hideInFP)
				local list = STATE.buckets[bucketName]
				if not list then return end
				for _, e in ipairs(list) do
					local baseCF = e.key and parentMap[e.key] or parentMap
					if not baseCF or baseCF == PARK_CF then
						e.targetCF = PARK_CF
					else
						e.targetCF = baseCF * e.relCF
					end
					e.part.CFrame = e.targetCF
					e.part.LocalTransparencyModifier = (hideInFP and inFP) and 1 or 0
				end
			end

			applyBucket("gabHead", headCF, true)
			applyBucket("gabHalo", haloCF, true)
			applyBucket("gabBody", { chest = chestCF, abdomen = abdomenCF, pelvis = pelvisBaseCF }, true)
			applyBucket("gabScabbardHilts", { pelvis = hasSwordsDrawn and PARK_CF or pelvisBaseCF }, true)
			applyBucket("gabUpperArm", { lUpperArm = lUpperCF, rUpperArm = rUpperCF }, not STATE.fpArms)
			applyBucket("gabForearm", { lForearm = lForeCF, rForearm = rForeCF }, not STATE.fpArms)
			applyBucket("gabHand", { lHand = lHandCF, rHand = rHandCF }, not STATE.fpArms)
			applyBucket("gabThigh", { lThigh = lThighCF, rThigh = rThighCF }, true)
			applyBucket("gabShin", { lShin = lShinCF, rShin = rShinCF }, true)
			applyBucket("gabFoot", { lFoot = lFootCF, rFoot = rFootCF }, true)
			applyBucket("gabWings", wingMap, true)

			-- Empunhadura & Armas Arremessadas
			local gripRapierCF = rHandCF * C(0, -0.24, -0.06) * angles(-10, 0, 0)
			local gripJusticeCF = lHandCF * C(0, -0.24, -0.06) * angles(-10, 0, 0)
			local gripSplendorCF = rHandCF * C(0, -0.24, -0.06) * angles(-10, 0, 0)
			local gripSpearCF = rHandCF * C(0, -0.24, -0.10) * angles(-84, 0, 0)
			local gripGsCF = rHandCF * C(0, -0.24, -0.08) * angles(-10, 0, 0)
			local gripAxeLCF = lHandCF * C(0, -0.24, -0.08) * angles(-10, 0, 0)
			local gripAxeRCF = rHandCF * C(0, -0.24, -0.08) * angles(-10, 0, 0)

			local hideWeaponInFP = not STATE.fpArms
			applyBucket("gabLightRapier", { rapier = showHandLightRapier and gripRapierCF or PARK_CF }, hideWeaponInFP)
			applyBucket("gabJustice", { justice = showHandJustice and gripJusticeCF or PARK_CF }, hideWeaponInFP)
			applyBucket("gabSplendor", { splendor = showHandSplendor and gripSplendorCF or PARK_CF }, hideWeaponInFP)
			applyBucket("gabSpear", { spear = spearCF or (showHandSpear and gripSpearCF or PARK_CF) }, (spearCF == nil) and hideWeaponInFP or false)
			applyBucket("gabGreatsword", { gs = gsCF or (showHandGreatsword and gripGsCF or PARK_CF) }, (gsCF == nil) and hideWeaponInFP or false)
			applyBucket("gabAxes", {
				axeL = axeLCF or (showHandAxes and gripAxeLCF or PARK_CF),
				axeR = axeRCF or (showHandAxes and gripAxeRCF or PARK_CF),
			}, (axeLCF == nil) and hideWeaponInFP or false)
			applyBucket("gabThrownSwords", { wheel = wheelCF or PARK_CF }, false)
			applyBucket("gabSpiralSwords", spiralMap, false)

			-------------------------------------------------------------------
			-- STATUS DO HUD & EXPORTAÇÃO DE CFRAMES PARA O CORE
			-------------------------------------------------------------------
			local cdMult = isEcstasy and 0.66 or (isEnraged and 0.74 or 1.0)
			local spearCharge = clamp((now - sp.lastUsed) / (SPEAR_COOLDOWN * cdMult), 0, 1)
			local throwCharge = clamp((now - tm.lastUsed) / (THROW_COOLDOWN * cdMult), 0, 1)
			local spiralCharge = clamp((now - sps.lastUsed) / (SPIRAL_COOLDOWN * cdMult), 0, 1)
			local hudCharge = math.min(spearCharge, throwCharge)

			local titleText = isEcstasy and "APOSTATE // ECSTASY" or (isEnraged and "ENOUGH! // ENRAGED" or "JUDGE OF HELL // LIGHT")
			local titleColor = fc.hudColor
			if sp.active then
				titleText = "SPEAR OF LIGHT"
				titleColor = PALETTE.LIGHT_GOLD
			elseif tm.active then
				titleText = (tm.mode == "AXES") and "TWIN AXES" or "JUSTICE & SPLENDOR"
				titleColor = (tm.mode == "AXES") and PALETTE.LIGHT_GOLD or PALETTE.SPLENDOR_BLADE
			elseif sps.active then
				titleText = sps.converging and "BLADE CONVERGENCE!" or string.format("SPIRAL SWORDS [%.0f%%]", spiralCharge * 100)
				titleColor = PALETTE.LIGHT_GOLD
			elseif cb.active then
				titleText = hasSwordsDrawn and "SPLENDOR & JUSTICE" or (cb.step == 4 and "GREATSWORD" or "LIGHT RAPIER")
				titleColor = hasSwordsDrawn and PALETTE.SPLENDOR_BLADE or PALETTE.LIGHT_GOLD
			end

			local hudStatus = {
				weaponTitle = titleText,
				weaponColor = titleColor,
				chargeFrac = hudCharge,
				pipColor = fc.pipColor,
				pipDimColor = fc.pipDim,
			}

			local cfs = {
				["Head"] = headCF,
				["Torso"] = torsoCF,
				["Left Arm"] = lForeCF,
				["Right Arm"] = rForeCF,
				["Left Leg"] = lShinCF,
				["Right Leg"] = rShinCF,
			}

			return hudStatus, cfs
		end,
	})
end
