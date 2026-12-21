-- ULTRAKILL V2 MODULE (CLAIR DE LUNE // CLAIR DE SOLEIL — SCULPTED EDITION)
-- Escala oficial 1.16x | Knuckleblaster + Whiplash + Piercer / Marksman / Core Eject Shotgun / Overheat Nailgun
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
	local angles = Core.angles

	local S = 1.16 -- Escala oficial V2 (~16% maior e mais robusto que V1)

	-------------------------------------------------------------------
	-- PALETA DE CORES (V2 STANDARDIZED ARMOR + KNUCKLEBLASTER + WHIPLASH)
	-------------------------------------------------------------------
	local PALETTE = {
		-- Armadura V2 principal (vermelho mais encorpado que V1)
		RED_ARMOR        = Color3.fromRGB(172, 28, 34),
		LIGHT_RED_ARMOR  = Color3.fromRGB(214, 48, 52),
		DEEP_RED_ARMOR   = Color3.fromRGB(112, 16, 22),
		DARK_METAL       = Color3.fromRGB(28, 30, 38),
		GUN_STEEL        = Color3.fromRGB(76, 84, 98),
		SILVER_TRIM      = Color3.fromRGB(196, 204, 218),
		BLACK_TRIM       = Color3.fromRGB(14, 15, 20),
		BRASS_TRIM       = Color3.fromRGB(214, 172, 68),
		SHELL_RED        = Color3.fromRGB(220, 44, 38),

		-- Knuckleblaster (tom vermelho industrial modificado / mais escuro)
		KB_RED           = Color3.fromRGB(146, 22, 26),
		KB_DEEP          = Color3.fromRGB(94, 14, 18),

		-- Whiplash (4-4: braco verde-oliva reaproveitado de uma Sentry)
		WHIPLASH_GREEN   = Color3.fromRGB(104, 164, 58),
		WHIPLASH_DARK    = Color3.fromRGB(56, 88, 36),
		WHIPLASH_TIP     = Color3.fromRGB(175, 255, 102),

		-- Luzes e asas dinamicas (Gold / Blue / Green / Red)
		YELLOW_NEON      = Color3.fromRGB(255, 214, 38),
		GOLD_WING        = Color3.fromRGB(255, 208, 36),
		BLUE_WING        = Color3.fromRGB(72, 186, 255),
		GREEN_WING       = Color3.fromRGB(74, 255, 132),
		RED_WING         = Color3.fromRGB(255, 42, 48),
		ENRAGED_EYE      = Color3.fromRGB(255, 58, 36),

		-- Arsenal
		PIERCER_BLUE     = Color3.fromRGB(82, 218, 255),
		PIERCER_CORE     = Color3.fromRGB(220, 248, 255),
		MARKSMAN_GREEN   = Color3.fromRGB(98, 255, 152),
		MARKSMAN_GOLD    = Color3.fromRGB(255, 220, 64),
		SHOTGUN_ORANGE   = Color3.fromRGB(255, 142, 40),
		NAIL_AMBER       = Color3.fromRGB(255, 186, 48),
		NAIL_OVERHEAT    = Color3.fromRGB(255, 242, 196),
		KNUCKLE_BLAST    = Color3.fromRGB(255, 76, 32),
		NUKE_RED         = Color3.fromRGB(255, 56, 38),
		BEAM_CORE        = Color3.fromRGB(255, 255, 245),
		STONE_FALLBACK   = Color3.fromRGB(108, 104, 100),
		COIN_GOLD        = Color3.fromRGB(255, 212, 44),
		COIN_FLASH_RED   = Color3.fromRGB(255, 40, 46),
	}

	-------------------------------------------------------------------
	-- PROPORCOES ARTICULADAS (ALINHADAS AO CORE RIG GROUNDING)
	-------------------------------------------------------------------
	local V2_CHEST_OFFSET = 0.56 * S
	local V2_ABDOMEN_OFFSET = -0.22 * S
	local V2_PELVIS_OFFSET = -0.80 * S
	local V2_HIP_Y = -0.14 * S
	local V2_THIGH_LEN = 1.18 * S
	local V2_SHIN_LEN = 1.16 * S
	local V2_SOLE_DEPTH_FROM_ANKLE = 0.38 * S
	local V2_SOLE_DEPTH = math.abs(V2_PELVIS_OFFSET) + math.abs(V2_HIP_Y) + V2_THIGH_LEN + V2_SHIN_LEN + V2_SOLE_DEPTH_FROM_ANKLE
	local V2_UPPER_ARM_LEN = 1.04 * S
	local V2_FOREARM_LEN = 1.00 * S
	local V2_SHOULDER_X = 1.14 * S
	local V2_SHOULDER_Y = 0.24 * S
	local V2_HIP_X = 0.48 * S

	-- Offsets dos canos das armas no espaco local da mao (eixo -Y = frente do cano, -Z = topo)
	local GUN_MOUNT_REL = ID_CF
	local PIERCER_MUZZLE_LOCAL  = C(0, -1.78 * S, -0.30 * S)
	local MARKSMAN_MUZZLE_LOCAL = C(0, -1.80 * S, -0.30 * S)
	local SHOTGUN_MUZZLE_LOCAL  = C(0, -1.94 * S, -0.28 * S)
	local NAILGUN_MUZZLE_LOCAL  = C(0, -1.92 * S, -0.26 * S)
	local KB_BARREL_LOCAL       = C(0, -0.38 * S, -0.38 * S)
	local WL_PALM_LOCAL         = C(0, -0.46 * S, -0.16 * S)

	-------------------------------------------------------------------
	-- TUNING DE COMBATE
	-------------------------------------------------------------------
	local WEAPON_ORDER = { "piercer", "marksman", "shotgun", "nailgun" }

	local LMB_COOLDOWNS = {
		piercer  = 0.56, -- 3-round burst
		marksman = 0.36, -- snappy hitscan
		shotgun  = 0.72, -- 12-pellet buckshot
		nailgun  = 0.085, -- rapid fire nail barrage
	}
	local ALT_COOLDOWNS = {
		piercer  = 1.10, -- charged rail beam
		marksman = 0.48, -- 3-coin toss (red flash ricoshot)
		shotgun  = 1.05, -- core eject grenade
		nailgun  = 1.35, -- overheat molten volley
	}
	local KNUCKLE_COOLDOWN  = 0.78
	local WHIPLASH_COOLDOWN = 0.90

	local PIERCER_RANGE  = 130
	local MARKSMAN_RANGE = 125
	local SHOTGUN_RANGE  = 44
	local NAIL_SPEED     = 175
	local CORE_SPEED     = 66
	local KNUCKLE_RANGE  = 15.0
	local WHIPLASH_RANGE = 76

	local BURST_KB        = { speed = 26,  up = 10, spin = 5.0 }
	local PIERCER_KB      = { speed = 82,  up = 32, spin = 13.0 }
	local RICOSHOT_KB     = { speed = 96,  up = 38, spin = 15.0 }
	local SHOTGUN_KB      = { speed = 80,  up = 34, spin = 13.5 }
	local CORE_KB         = { speed = 92,  up = 42, spin = 15.0 }
	local CORE_NUKE_KB    = { speed = 128, up = 58, spin = 20.0 }
	local NAIL_KB         = { speed = 10,  up = 4,  spin = 1.5 }
	local OVERHEAT_KB     = { speed = 22,  up = 10, spin = 4.0 }
	local KNUCKLE_DIR_KB  = { speed = 102, up = 46, spin = 17.0 }
	local KNUCKLE_AOE_KB  = { speed = 68,  up = 38, spin = 12.0 }
	local SLAM_KB         = { speed = 84,  up = 48, spin = 14.0 }

	-------------------------------------------------------------------
	-- HOOK OPCIONAL DE AUDIO LOCAL DO EXECUTOR (SEM IDs FALSOS)
	-------------------------------------------------------------------
	local V2_LOCAL_AUDIO = {
		BOW       = { file = "v2_bow.mp3",       vol = 0.90, pitch = 1.0 },
		ENRAGED   = { file = "v2_enraged.mp3",   vol = 0.95, pitch = 1.0 },
		COIN      = { file = "v2_coin.mp3",      vol = 0.92, pitch = 1.0 },
		WHIPLASH  = { file = "v2_whiplash.mp3",  vol = 0.92, pitch = 1.0 },
		CORE_NUKE = { file = "v2_corenuke.mp3",  vol = 1.00, pitch = 1.0 },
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

	local function createOptionalAudio(STATE)
		local active = {}
		local preloaded = {}

		task.spawn(function()
			local list = {}
			for key, def in pairs(V2_LOCAL_AUDIO) do
				local custom = resolveExecutorAudio(def.file)
				if custom then
					local ok, s = pcall(function()
						local snd = Instance.new("Sound")
						snd.SoundId = custom
						snd.Volume = 0
						snd.Parent = SoundService
						return snd
					end)
					if ok and s then
						preloaded[key] = s
						list[#list + 1] = s
					end
				end
			end
			if #list > 0 then
				pcall(function() ContentProvider:PreloadAsync(list) end)
			end
		end)

		local function playLocal(key, pitchMul, volMul)
			local def = V2_LOCAL_AUDIO[key]
			local ref = preloaded[key]
			if not def or not ref then return false end
			local c = Core.getChar()
			local hrp = c and c:FindFirstChild("HumanoidRootPart")
			local ok, s = pcall(function()
				local snd = Instance.new("Sound")
				snd.SoundId = ref.SoundId
				snd.Volume = (def.vol or 0.9) * (volMul or 1.0)
				snd.PlaybackSpeed = (def.pitch or 1.0) * (pitchMul or 1.0)
				snd.RollOffMode = Enum.RollOffMode.InverseTapered
				snd.RollOffMinDistance = 16
				snd.RollOffMaxDistance = 150
				snd.Parent = hrp or SoundService
				snd:Play()
				return snd
			end)
			if ok and s then
				active[s] = true
				task.delay(4.5, function()
					active[s] = nil
					pcall(function() s:Destroy() end)
				end)
				return true
			end
			return false
		end

		STATE.custom.audioCleanup = function()
			for _, s in pairs(preloaded) do pcall(function() s:Destroy() end) end
			for s in pairs(active) do pcall(function() s:Destroy() end) end
			table.clear(preloaded)
			table.clear(active)
		end

		return playLocal
	end

	-------------------------------------------------------------------
	-- FX LOCAIS (MOEDAS, CORE EJECT, PREGOS, CAPSULAS, CABO WHIPLASH, DETRITOS)
	-------------------------------------------------------------------
	local FX_FOLDER_NAME = "F3XUltrakill_V2FX"

	local function getFXFolder()
		local cam = Workspace.CurrentCamera
		local parentTarget = cam or Workspace
		local folder = parentTarget:FindFirstChild(FX_FOLDER_NAME)
		if not folder then
			folder = Instance.new("Folder")
			folder.Name = FX_FOLDER_NAME
			folder.Parent = parentTarget
		end
		return folder
	end

	local function raycastSurface(origin, dir, extraIgnore)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local ignore = { getFXFolder() }
		local c = Core.getChar()
		if c then ignore[#ignore + 1] = c end
		local st = Core.getState()
		if st and st.proxyParts then
			for _, p in ipairs(st.proxyParts) do
				if p and p.Parent then ignore[#ignore + 1] = p end
			end
		end
		if extraIgnore then
			for _, inst in ipairs(extraIgnore) do
				if inst then ignore[#ignore + 1] = inst end
			end
		end
		params.FilterDescendantsInstances = ignore
		params.IgnoreWater = true
		return Workspace:Raycast(origin, dir, params)
	end

	local function makeFXPart(folder, size, color, mat, trans, partType)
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
		p.Name = "F3XUltrakill_V2FXPart"
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = false
		p.Size = size
		p.Color = color
		p.Material = mat
		p.Transparency = trans or 0
		p.Parent = folder
		return p
	end

	local function spawnBlastPillar(STATE, pos, color, radius, height, life)
		local folder = getFXFolder()
		local hit = raycastSurface(pos + V(0, 6, 0), V(0, -32, 0))
		local baseY = hit and hit.Position.Y or (pos.Y - 2.4)
		local basePos = V(pos.X, baseY, pos.Z)
		local now = os.clock()
		local list = STATE.custom.debris

		local outer = makeFXPart(folder, V(height, radius * 2, radius * 2), color, Enum.Material.Neon, 0.30, "Cylinder")
		local cf = C(basePos + V(0, height * 0.5, 0)) * angles(0, 0, 90)
		outer.CFrame = cf

		local inner = makeFXPart(folder, V(height * 1.04, radius * 0.85, radius * 0.85), PALETTE.BEAM_CORE, Enum.Material.Neon, 0.12, "Cylinder")
		inner.CFrame = cf

		list[#list + 1] = { part = outer, kind = "pillar", birth = now, life = life or 0.38, baseTrans = 0.30, baseSize = outer.Size, baseCF = cf }
		list[#list + 1] = { part = inner, kind = "pillar", birth = now, life = (life or 0.38) * 0.82, baseTrans = 0.12, baseSize = inner.Size, baseCF = cf }
	end

	local function spawnShellCasing(STATE, originCF, ejectDir, isRedShell)
		local folder = getFXFolder()
		local now = os.clock()
		local list = STATE.custom.debris
		local col = isRedShell and PALETTE.SHELL_RED or PALETTE.BRASS_TRIM
		local p = makeFXPart(folder, V(0.32 * S, 0.12 * S, 0.12 * S), col, Enum.Material.Metal, 0, "Cylinder")
		p.CFrame = originCF
		local startPos = originCF.Position
		local vel = ejectDir * (14 + math.random() * 8) + V(0, 12 + math.random() * 6, 0)
		list[#list + 1] = {
			part = p,
			kind = "ballistic",
			pos = startPos,
			vel = vel,
			rot = V(math.random(-180, 180), math.random(-180, 180), math.random(-180, 180)),
			rotVel = V(math.random(-720, 720), math.random(-720, 720), math.random(-720, 720)),
			groundY = startPos.Y - 3.6,
			birth = now,
			life = 1.65,
			baseTrans = 0,
		}
	end

	local function spawnCraterDebris(STATE, impactPos, radius, burstCount, glowColor)
		local folder = getFXFolder()
		local hit = raycastSurface(impactPos + V(0, 5.0, 0), V(0, -18.0, 0))
		local groundY = hit and hit.Position.Y or (impactPos.Y - 2.6)
		local gCol = (hit and hit.Instance and hit.Instance.Color) or PALETTE.STONE_FALLBACK
		local gMat = (hit and hit.Instance and hit.Instance.Material) or Enum.Material.Slate
		if gMat == Enum.Material.Air or gMat == Enum.Material.Water then gMat = Enum.Material.Slate end

		local center = V(impactPos.X, groundY, impactPos.Z)
		local now = os.clock()
		local list = STATE.custom.debris

		for i = 1, 8 do
			local ang = (i / 8) * math.pi * 2 + (math.random() - 0.5) * 0.25
			local r = radius * (0.82 + math.random() * 0.28)
			local outDir = V(math.cos(ang), 0, math.sin(ang))
			local sz = V(0.76 + math.random() * 0.55, 0.48 + math.random() * 0.40, 0.90 + math.random() * 0.58)
			local useGlow = (i % 3 == 0)
			local part = makeFXPart(folder, sz, useGlow and glowColor or gCol:Lerp(PALETTE.STONE_FALLBACK, 0.25), useGlow and Enum.Material.Neon or gMat, useGlow and 0.20 or 0, "Wedge")
			local sPos = center + outDir * r + V(0, -0.05, 0)
			-- Inclina a rampa para fora em direcao ao impacto
			part.CFrame = C(sPos, sPos - outDir) * angles(18 + math.random() * 14, (math.random() - 0.5) * 18, (math.random() - 0.5) * 16)
			list[#list + 1] = { part = part, kind = "static", birth = now, life = 1.45 + math.random() * 0.45, baseTrans = useGlow and 0.20 or 0 }
		end

		for i = 1, burstCount do
			local ang = math.random() * math.pi * 2
			local hSpd = 12 + math.random() * 26
			local uSpd = 18 + math.random() * 28
			local sz = V(0.26 + math.random() * 0.36, 0.22 + math.random() * 0.34, 0.32 + math.random() * 0.42)
			local isGlow = (i % 3 == 0)
			local part = makeFXPart(folder, sz, isGlow and glowColor or gCol:Lerp(PALETTE.DARK_METAL, math.random() * 0.3), isGlow and Enum.Material.Neon or gMat, isGlow and 0.08 or 0, (i % 2 == 1) and "Wedge" or "Normal")
			local startPos = center + V(math.cos(ang) * 0.8, 0.35, math.sin(ang) * 0.8)
			part.CFrame = C(startPos)
			list[#list + 1] = {
				part = part,
				kind = "ballistic",
				pos = startPos,
				vel = V(math.cos(ang) * hSpd, uSpd, math.sin(ang) * hSpd),
				rot = V(math.random(-360, 360), math.random(-360, 360), math.random(-360, 360)),
				rotVel = V(math.random(-460, 460), math.random(-460, 460), math.random(-460, 460)),
				groundY = groundY + sz.Y * 0.35,
				birth = now,
				life = 1.15 + math.random() * 0.45,
				baseTrans = isGlow and 0.08 or 0,
			}
		end
	end

	local function spawnCoin(STATE, startPos, vel, launchIdx)
		local coins = STATE.custom.coins
		if #coins >= 6 then
			local old = table.remove(coins, 1)
			if old.part then pcall(function() old.part:Destroy() end) end
		end
		local folder = getFXFolder()
		local p = makeFXPart(folder, V(0.11 * S, 0.56 * S, 0.56 * S), PALETTE.COIN_GOLD, Enum.Material.Neon, 0.04, "Cylinder")
		p.CFrame = C(startPos)
		coins[#coins + 1] = {
			part = p,
			pos = startPos,
			vel = vel,
			birth = os.clock(),
			life = 2.6,
			redFlashAt = os.clock() + 0.52 + (launchIdx - 1) * 0.05,
			autoFireAt = os.clock() + 0.88 + (launchIdx - 1) * 0.04,
			flashed = false,
			spin = math.random() * 360,
		}
	end

	local function spawnCoreProjectile(STATE, startPos, vel)
		local cores = STATE.custom.cores
		if #cores >= 4 then
			local old = table.remove(cores, 1)
			if old.part then pcall(function() old.part:Destroy() end) end
			if old.ring then pcall(function() old.ring:Destroy() end) end
		end
		local folder = getFXFolder()
		local p = makeFXPart(folder, V(0.62 * S, 0.62 * S, 0.62 * S), PALETTE.SHOTGUN_ORANGE, Enum.Material.Neon, 0.02, "Ball")
		local ring = makeFXPart(folder, V(0.22 * S, 0.82 * S, 0.82 * S), PALETTE.DARK_METAL, Enum.Material.Metal, 0, "Cylinder")
		p.CFrame = C(startPos)
		ring.CFrame = C(startPos)
		cores[#cores + 1] = {
			part = p,
			ring = ring,
			pos = startPos,
			vel = vel,
			birth = os.clock(),
			life = 2.6,
			spin = 0,
		}
	end

	local function spawnNail(STATE, startPos, dir, isOverheat)
		local nails = STATE.custom.nails
		if #nails >= 40 then
			local old = table.remove(nails, 1)
			if old.part then pcall(function() old.part:Destroy() end) end
		end
		local folder = getFXFolder()
		local col = isOverheat and PALETTE.SHOTGUN_ORANGE or PALETTE.NAIL_AMBER
		local sz = isOverheat and V(0.11 * S, 0.11 * S, 1.35 * S) or V(0.08 * S, 0.08 * S, 1.05 * S)
		local p = makeFXPart(folder, sz, col, Enum.Material.Neon, 0.05, "Normal")
		p.CFrame = C(startPos, startPos + dir)
		nails[#nails + 1] = {
			part = p,
			pos = startPos,
			vel = dir * (isOverheat and (NAIL_SPEED * 1.16) or NAIL_SPEED),
			birth = os.clock(),
			life = 0.72,
			overheat = isOverheat,
		}
	end

	-------------------------------------------------------------------
	-- BLUEPRINTS ESCULPIDOS — TODOS OS WEDGEPARTS COM NORMAL VERIFICADA
	-- Convencao WedgePart padrao: rampa voltada para (+Y, -Z), parede atras (+Z)
	--   UP+FWD   = angles(0, 0, 0)       | DN+FWD   = angles(0, 0, 180)
	--   UP+BCK   = angles(0, 180, 0)     | DN+BCK   = angles(180, 0, 0)
	--   UP+RIGHT = angles(0, -90, 0)     | UP+LEFT  = angles(0, 90, 0)
	--   DN+RIGHT = angles(0, -90, 180)   | DN+LEFT  = angles(0, 90, 180)
	--   FWD+R    = angles(0, 0, -90)     | FWD+L    = angles(0, 0, 90)
	-------------------------------------------------------------------

	local function getV2HeadSpecs()
		return {
			-- Pescoco hidraulico + pistoes inclinados laterais
			{ partType = "Cylinder", size = V(0.42, 0.30, 0.30) * S, color = PALETTE.DARK_METAL,      mat = Enum.Material.Metal,         relCF = C(0, -0.36 * S, 0.06 * S) * angles(0, 0, 90) },
			{ partType = "Cylinder", size = V(0.40, 0.11, 0.11) * S, color = PALETTE.SILVER_TRIM,     mat = Enum.Material.Metal,         relCF = C(-0.17 * S, -0.34 * S, -0.02 * S) * angles(12, 0, 80) },
			{ partType = "Cylinder", size = V(0.40, 0.11, 0.11) * S, color = PALETTE.SILVER_TRIM,     mat = Enum.Material.Metal,         relCF = C(0.17 * S, -0.34 * S, -0.02 * S) * angles(12, 0, 100) },

			-- Carcaca alongada tipo camera de seguranca (perfil hexagonal limpo)
			{ partType = "Normal",   size = V(0.76, 0.60, 1.18) * S, color = PALETTE.RED_ARMOR,       mat = Enum.Material.SmoothPlastic, relCF = C(0, 0.04 * S, 0.04 * S) * angles(-5, 0, 0) },
			-- Capuz/visor angular superior (slope UP+FWD) + aba saliente frontal mais esguia
			{ partType = "Wedge",    size = V(0.84, 0.20, 1.38) * S, color = PALETTE.LIGHT_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, 0.42 * S, -0.04 * S) * angles(-5, 0, 0) },
			{ partType = "Normal",   size = V(0.86, 0.07, 0.24) * S, color = PALETTE.RED_ARMOR,       mat = Enum.Material.SmoothPlastic, relCF = C(0, 0.32 * S, -0.66 * S) * angles(-10, 0, 0) },
			-- Crista dorsal de metal escuro
			{ partType = "Wedge",    size = V(0.16, 0.16, 0.94) * S, color = PALETTE.DARK_METAL,      mat = Enum.Material.Metal,         relCF = C(0, 0.56 * S, 0.16 * S) * angles(-5, 0, 0) },

			-- Bochechas chanfradas para fora (LEFT = +90 Y, RIGHT = -90 Y; tamanho X/Z invertidos!)
			{ partType = "Wedge",    size = V(0.98, 0.26, 0.16) * S, color = PALETTE.RED_ARMOR,       mat = Enum.Material.SmoothPlastic, relCF = C(-0.46 * S, 0.20 * S, 0.02 * S) * angles(-5, 90, 0) },
			{ partType = "Wedge",    size = V(0.98, 0.26, 0.16) * S, color = PALETTE.RED_ARMOR,       mat = Enum.Material.SmoothPlastic, relCF = C(0.46 * S, 0.20 * S, 0.02 * S) * angles(-5, -90, 0) },
			{ partType = "Wedge",    size = V(0.98, 0.28, 0.16) * S, color = PALETTE.DEEP_RED_ARMOR,  mat = Enum.Material.SmoothPlastic, relCF = C(-0.46 * S, -0.07 * S, 0.02 * S) * angles(-5, 90, 180) },
			{ partType = "Wedge",    size = V(0.98, 0.28, 0.16) * S, color = PALETTE.DEEP_RED_ARMOR,  mat = Enum.Material.SmoothPlastic, relCF = C(0.46 * S, -0.07 * S, 0.02 * S) * angles(-5, -90, 180) },

			-- Eixo/articulação lateral das orelhas (cilindro + tampas)
			{ partType = "Cylinder", size = V(1.06, 0.22, 0.22) * S, color = PALETTE.GUN_STEEL,       mat = Enum.Material.Metal,         relCF = C(0, 0.04 * S, 0.10 * S) },
			{ partType = "Cylinder", size = V(1.12, 0.12, 0.12) * S, color = PALETTE.DARK_METAL,      mat = Enum.Material.Metal,         relCF = C(0, 0.04 * S, 0.10 * S) },

			-- Traseira com dissipador de calor escalonado + aletas
			{ partType = "Wedge",    size = V(0.66, 0.24, 0.34) * S, color = PALETTE.DARK_METAL,      mat = Enum.Material.Metal,         relCF = C(0, 0.30 * S, 0.68 * S) * angles(0, 180, 0) },
			{ partType = "Normal",   size = V(0.66, 0.44, 0.28) * S, color = PALETTE.DARK_METAL,      mat = Enum.Material.Metal,         relCF = C(0, 0.02 * S, 0.69 * S) * angles(-5, 0, 0) },
			{ partType = "Normal",   size = V(0.50, 0.08, 0.10) * S, color = PALETTE.GUN_STEEL,       mat = Enum.Material.Metal,         relCF = C(0, 0.14 * S, 0.84 * S) * angles(-5, 0, 0) },
			{ partType = "Normal",   size = V(0.50, 0.08, 0.10) * S, color = PALETTE.GUN_STEEL,       mat = Enum.Material.Metal,         relCF = C(0, 0.00 * S, 0.84 * S) * angles(-5, 0, 0) },

			-- Chanfro inferior da mandibula (DN+FWD = angles(0, 0, 180) — CORRIGIDO!)
			{ partType = "Wedge",    size = V(0.62, 0.20, 0.88) * S, color = PALETTE.DARK_METAL,      mat = Enum.Material.Metal,         relCF = C(0, -0.26 * S, -0.14 * S) * angles(-5, 0, 180) },

			-- Cavidade frontal escura + anel da lente + 4 abas obturadoras + olho amarelo Neon
			{ partType = "Normal",   size = V(0.70, 0.52, 0.14) * S, color = PALETTE.BLACK_TRIM,      mat = Enum.Material.SmoothPlastic, relCF = C(0, 0.03 * S, -0.52 * S) * angles(-5, 0, 0) },
			{ partType = "Cylinder", size = V(0.14, 0.48, 0.48) * S, color = PALETTE.GUN_STEEL,       mat = Enum.Material.Metal,         relCF = C(0, 0.03 * S, -0.58 * S) * angles(-5, 90, 0) },
			{ partType = "Cylinder", size = V(0.16, 0.36, 0.36) * S, color = PALETTE.YELLOW_NEON,     mat = Enum.Material.Neon,          relCF = C(0, 0.03 * S, -0.60 * S) * angles(-5, 90, 0), light = true, lightColor = PALETTE.YELLOW_NEON, tag = "v2eye" },
			-- Abas obturadoras laterais da lente + detalhe de codigo de barras rente a bochecha esquerda (-X)
			{ partType = "Normal",   size = V(0.06, 0.30, 0.08) * S, color = PALETTE.GUN_STEEL,       mat = Enum.Material.Metal,         relCF = C(-0.26 * S, 0.03 * S, -0.58 * S) * angles(-5, 0, 0) },
			{ partType = "Normal",   size = V(0.06, 0.30, 0.08) * S, color = PALETTE.GUN_STEEL,       mat = Enum.Material.Metal,         relCF = C(0.26 * S, 0.03 * S, -0.58 * S) * angles(-5, 0, 0) },
			{ partType = "Normal",   size = V(0.02, 0.16, 0.07) * S, color = PALETTE.SILVER_TRIM,     mat = Enum.Material.SmoothPlastic, relCF = C(-0.47 * S, 0.14 * S, -0.18 * S) * angles(-5, 0, 0) },
			{ partType = "Normal",   size = V(0.02, 0.16, 0.035) * S, color = PALETTE.SILVER_TRIM,    mat = Enum.Material.SmoothPlastic, relCF = C(-0.47 * S, 0.14 * S, -0.28 * S) * angles(-5, 0, 0) },
		}
	end

	local function getV2ChestSpecs()
		return {
			-- Nucleo blindado mais robusto que V1
			{ partType = "Normal",   size = V(1.86, 0.84, 0.82) * S, color = PALETTE.RED_ARMOR,       mat = Enum.Material.SmoothPlastic, relCF = C(0, 0.12 * S, 0.04 * S) },
			-- Peitorais chanfrados em V (DN+FWD corrigido e rente ao torax!)
			{ partType = "Wedge",    size = V(0.84, 0.62, 0.24) * S, color = PALETTE.LIGHT_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(-0.49 * S, 0.16 * S, -0.44 * S) * angles(0, 12, 180) },
			{ partType = "Wedge",    size = V(0.84, 0.62, 0.24) * S, color = PALETTE.LIGHT_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0.49 * S, 0.16 * S, -0.44 * S) * angles(0, -12, 180) },
			-- Chanfros laterais das costelas (DN+LEFT / DN+RIGHT) para V-taper de verdade
			{ partType = "Wedge",    size = V(0.72, 0.42, 0.24) * S, color = PALETTE.DEEP_RED_ARMOR,  mat = Enum.Material.SmoothPlastic, relCF = C(-0.96 * S, -0.06 * S, 0.04 * S) * angles(0, 90, 180) },
			{ partType = "Wedge",    size = V(0.72, 0.42, 0.24) * S, color = PALETTE.DEEP_RED_ARMOR,  mat = Enum.Material.SmoothPlastic, relCF = C(0.96 * S, -0.06 * S, 0.04 * S) * angles(0, -90, 180) },
			-- Esterno central escuro + celula amarela luminosa
			{ partType = "Normal",   size = V(0.32, 0.78, 0.20) * S, color = PALETTE.DARK_METAL,      mat = Enum.Material.Metal,         relCF = C(0, 0.12 * S, -0.42 * S) },
			{ partType = "Normal",   size = V(0.11, 0.44, 0.08) * S, color = PALETTE.YELLOW_NEON,     mat = Enum.Material.Neon,          relCF = C(0, 0.16 * S, -0.50 * S), light = true, lightColor = PALETTE.YELLOW_NEON, tag = "v2coreGlow" },

			-- Dutos / entradas de ar peitorais (esquerda e direita)
			{ partType = "Normal",   size = V(0.44, 0.18, 0.12) * S, color = PALETTE.BLACK_TRIM,      mat = Enum.Material.SmoothPlastic, relCF = C(-0.56 * S, -0.06 * S, -0.44 * S) * angles(-10, 12, 0) },
			{ partType = "Normal",   size = V(0.44, 0.18, 0.12) * S, color = PALETTE.BLACK_TRIM,      mat = Enum.Material.SmoothPlastic, relCF = C(0.56 * S, -0.06 * S, -0.44 * S) * angles(-10, -12, 0) },
			{ partType = "Normal",   size = V(0.34, 0.06, 0.08) * S, color = PALETTE.YELLOW_NEON,     mat = Enum.Material.Neon,          relCF = C(-0.56 * S, -0.06 * S, -0.48 * S) * angles(-10, 12, 0), tag = "v2coreGlow" },
			{ partType = "Normal",   size = V(0.34, 0.06, 0.08) * S, color = PALETTE.YELLOW_NEON,     mat = Enum.Material.Neon,          relCF = C(0.56 * S, -0.06 * S, -0.48 * S) * angles(-10, -12, 0), tag = "v2coreGlow" },

			-- Placa stencil "V2" NO PEITORAL ESQUERDO DO V2 (-X; vendo de frente em -Z, +X eh esquerda da tela!)
			-- Todas as barras posicionadas com folga frontal fixa (-Z local) e livres da cunha peitoral
			{ partType = "Normal",   size = V(0.44, 0.26, 0.05) * S, color = PALETTE.BLACK_TRIM,      mat = Enum.Material.SmoothPlastic, relCF = C(-0.50 * S, 0.27 * S, -0.575 * S) * angles(0, 12, 0) },
			-- Letra "V" (lado ESQUERDO da placa = +X local; topo aberto para fora, base unida!)
			{ partType = "Normal",   size = V(0.036, 0.16, 0.03) * S, color = PALETTE.SILVER_TRIM,    mat = Enum.Material.SmoothPlastic, relCF = C(-0.50 * S, 0.27 * S, -0.575 * S) * angles(0, 12, 0) * C(0.125 * S, 0, -0.030 * S) * angles(0, 0, -18) },
			{ partType = "Normal",   size = V(0.036, 0.16, 0.03) * S, color = PALETTE.SILVER_TRIM,    mat = Enum.Material.SmoothPlastic, relCF = C(-0.50 * S, 0.27 * S, -0.575 * S) * angles(0, 12, 0) * C(0.065 * S, 0, -0.030 * S) * angles(0, 0, 18) },
			-- Algarismo "2" (lado DIREITO da placa = -X local; 5 barras completas!)
			{ partType = "Normal",   size = V(0.115, 0.032, 0.03) * S, color = PALETTE.SILVER_TRIM,   mat = Enum.Material.SmoothPlastic, relCF = C(-0.50 * S, 0.27 * S, -0.575 * S) * angles(0, 12, 0) * C(-0.08 * S, 0.064 * S, -0.030 * S) },
			{ partType = "Normal",   size = V(0.032, 0.072, 0.03) * S, color = PALETTE.SILVER_TRIM,   mat = Enum.Material.SmoothPlastic, relCF = C(-0.50 * S, 0.27 * S, -0.575 * S) * angles(0, 12, 0) * C(-0.122 * S, 0.032 * S, -0.030 * S) },
			{ partType = "Normal",   size = V(0.115, 0.032, 0.03) * S, color = PALETTE.SILVER_TRIM,   mat = Enum.Material.SmoothPlastic, relCF = C(-0.50 * S, 0.27 * S, -0.575 * S) * angles(0, 12, 0) * C(-0.08 * S, 0, -0.030 * S) },
			{ partType = "Normal",   size = V(0.032, 0.072, 0.03) * S, color = PALETTE.SILVER_TRIM,   mat = Enum.Material.SmoothPlastic, relCF = C(-0.50 * S, 0.27 * S, -0.575 * S) * angles(0, 12, 0) * C(-0.038 * S, -0.032 * S, -0.030 * S) },
			{ partType = "Normal",   size = V(0.115, 0.032, 0.03) * S, color = PALETTE.SILVER_TRIM,   mat = Enum.Material.SmoothPlastic, relCF = C(-0.50 * S, 0.27 * S, -0.575 * S) * angles(0, 12, 0) * C(-0.08 * S, -0.064 * S, -0.030 * S) },

			-- Trapezios inclinados PARA FORA (UP+LEFT / UP+RIGHT — CORRIGIDO!)
			{ partType = "Wedge",    size = V(0.76, 0.32, 0.48) * S, color = PALETTE.RED_ARMOR,       mat = Enum.Material.SmoothPlastic, relCF = C(-0.68 * S, 0.62 * S, 0.04 * S) * angles(0, 90, 0) },
			{ partType = "Wedge",    size = V(0.76, 0.32, 0.48) * S, color = PALETTE.RED_ARMOR,       mat = Enum.Material.SmoothPlastic, relCF = C(0.68 * S, 0.62 * S, 0.04 * S) * angles(0, -90, 0) },
			-- Gola blindada + base inferior + eixo dos ombros
			{ partType = "Normal",   size = V(0.92, 0.18, 0.72) * S, color = PALETTE.DARK_METAL,      mat = Enum.Material.Metal,         relCF = C(0, 0.58 * S, 0.04 * S) },
			{ partType = "Normal",   size = V(1.18, 0.30, 0.68) * S, color = PALETTE.DARK_METAL,      mat = Enum.Material.Metal,         relCF = C(0, -0.34 * S, 0.04 * S) },
			{ partType = "Cylinder", size = V(2.14, 0.38, 0.38) * S, color = PALETTE.BLACK_TRIM,      mat = Enum.Material.Metal,         relCF = C(0, 0.24 * S, 0.04 * S) },
		}
	end

	local function getV2AbdomenSpecs()
		return {
			{ partType = "Cylinder", size = V(0.86, 0.40, 0.40) * S, color = PALETTE.DARK_METAL,     mat = Enum.Material.Metal,         relCF = C(0, 0, 0.06 * S) * angles(0, 0, 90) },
			{ partType = "Normal",   size = V(0.74, 0.74, 0.50) * S, color = PALETTE.BLACK_TRIM,     mat = Enum.Material.SmoothPlastic, relCF = C(0, 0, 0.02 * S) },
			{ partType = "Normal",   size = V(0.84, 0.16, 0.56) * S, color = PALETTE.GUN_STEEL,      mat = Enum.Material.Metal,         relCF = C(0, 0.16 * S, 0.02 * S) },
			{ partType = "Normal",   size = V(0.78, 0.16, 0.52) * S, color = PALETTE.GUN_STEEL,      mat = Enum.Material.Metal,         relCF = C(0, -0.14 * S, 0.02 * S) },
			-- Pistoes frontais inclinados de cintura
			{ partType = "Cylinder", size = V(0.78, 0.13, 0.13) * S, color = PALETTE.SILVER_TRIM,    mat = Enum.Material.Metal,         relCF = C(-0.30 * S, 0, -0.20 * S) * angles(0, 0, 82) },
			{ partType = "Cylinder", size = V(0.78, 0.13, 0.13) * S, color = PALETTE.SILVER_TRIM,    mat = Enum.Material.Metal,         relCF = C(0.30 * S, 0, -0.20 * S) * angles(0, 0, 98) },
			-- Hastes obliquas laterais vermelhas
			{ partType = "Normal",   size = V(0.09, 0.58, 0.10) * S, color = PALETTE.DEEP_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(-0.44 * S, 0, -0.06 * S) * angles(0, 0, 14) },
			{ partType = "Normal",   size = V(0.09, 0.58, 0.10) * S, color = PALETTE.DEEP_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0.44 * S, 0, -0.06 * S) * angles(0, 0, -14) },
		}
	end

	local function getV2PelvisSpecs()
		return {
			{ partType = "Normal",   size = V(1.22, 0.34, 0.62) * S, color = PALETTE.RED_ARMOR,      mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.02 * S, 0) },
			-- Cota frontal chanfrada para baixo-frente (DN+FWD = angles(0, 0, 180) — CORRIGIDO!)
			{ partType = "Wedge",    size = V(0.62, 0.38, 0.30) * S, color = PALETTE.LIGHT_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.08 * S, -0.32 * S) * angles(0, 0, 180) },
			-- Contra-forte traseiro (DN+BCK = angles(180, 0, 0))
			{ partType = "Wedge",    size = V(0.72, 0.32, 0.24) * S, color = PALETTE.DEEP_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.06 * S, 0.32 * S) * angles(180, 0, 0) },
			-- Saias blindadas laterais inclinadas para fora sobre os quadris (DN+LEFT / DN+RIGHT)
			{ partType = "Wedge",    size = V(0.56, 0.38, 0.20) * S, color = PALETTE.DARK_METAL,     mat = Enum.Material.Metal,         relCF = C(-0.68 * S, -0.06 * S, 0) * angles(0, 90, 180) },
			{ partType = "Wedge",    size = V(0.56, 0.38, 0.20) * S, color = PALETTE.DARK_METAL,     mat = Enum.Material.Metal,         relCF = C(0.68 * S, -0.06 * S, 0) * angles(0, -90, 180) },
			-- Eixo central do quadril
			{ partType = "Cylinder", size = V(1.22, 0.30, 0.30) * S, color = PALETTE.GUN_STEEL,      mat = Enum.Material.Metal,         relCF = C(0, -0.14 * S, 0) },
		}
	end

	local function getV2CoreSpecs()
		-- Mochila V-Pack angular dorsal para ancoragem das 8 asas
		return {
			{ partType = "Normal",   size = V(0.64, 0.94, 0.32) * S, color = PALETTE.DARK_METAL,      mat = Enum.Material.Metal,         relCF = C(0, 0.14 * S, 0.58 * S) },
			-- Capsulas laterais em V anguladas para fora
			{ partType = "Normal",   size = V(0.36, 0.88, 0.34) * S, color = PALETTE.RED_ARMOR,       mat = Enum.Material.SmoothPlastic, relCF = C(-0.34 * S, 0.18 * S, 0.58 * S) * angles(0, 18, 12) },
			{ partType = "Normal",   size = V(0.36, 0.88, 0.34) * S, color = PALETTE.RED_ARMOR,       mat = Enum.Material.SmoothPlastic, relCF = C(0.34 * S, 0.18 * S, 0.58 * S) * angles(0, -18, -12) },
			-- Tomada superior inclinada para cima-tras (UP+BCK = angles(0, 180, 0))
			{ partType = "Wedge",    size = V(0.76, 0.30, 0.34) * S, color = PALETTE.LIGHT_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, 0.70 * S, 0.58 * S) * angles(0, 180, 0) },
			-- Espinha dorsal metalica + celula luminosa central
			{ partType = "Normal",   size = V(0.34, 0.86, 0.18) * S, color = PALETTE.GUN_STEEL,       mat = Enum.Material.Metal,         relCF = C(0, 0.14 * S, 0.78 * S) },
			{ partType = "Normal",   size = V(0.16, 0.66, 0.10) * S, color = PALETTE.YELLOW_NEON,     mat = Enum.Material.Neon,          relCF = C(0, 0.14 * S, 0.84 * S), light = true, lightColor = PALETTE.YELLOW_NEON, tag = "v2coreGlow" },
			-- Aletas laterais de ancoragem das asas
			{ partType = "Normal",   size = V(0.18, 0.80, 0.22) * S, color = PALETTE.BLACK_TRIM,      mat = Enum.Material.Metal,         relCF = C(-0.42 * S, 0.18 * S, 0.74 * S) * angles(0, 0, 14) },
			{ partType = "Normal",   size = V(0.18, 0.80, 0.22) * S, color = PALETTE.BLACK_TRIM,      mat = Enum.Material.Metal,         relCF = C(0.42 * S, 0.18 * S, 0.74 * S) * angles(0, 0, -14) },
			-- Bocal de exaustao inferior (thruster bell)
			{ partType = "Wedge",    size = V(0.60, 0.28, 0.34) * S, color = PALETTE.GUN_STEEL,       mat = Enum.Material.Metal,         relCF = C(0, -0.40 * S, 0.60 * S) * angles(180, 0, 0) },
			{ partType = "Normal",   size = V(0.36, 0.16, 0.24) * S, color = PALETTE.BLACK_TRIM,      mat = Enum.Material.Metal,         relCF = C(0, -0.46 * S, 0.68 * S) * angles(-16, 0, 0) },
		}
	end

	local function getV2WingSpecsForSide(side, wingIdx)
		-- 4 tamanhos escalonados para silhueta em leque dramatica (asa 1 mais longa -> asa 4 menor)
		local bladeLens = { 3.15, 2.75, 2.30, 1.80 }
		local tipLens   = { 1.48, 1.32, 1.15, 0.96 }
		local bladeLen = bladeLens[wingIdx] * S
		local tipLen   = tipLens[wingIdx] * S
		local yawUp    = (side == 1) and -90 or 90
		local xTipBase = 1.62 * S + bladeLen + tipLen * 0.5

		return {
			-- Articulacao cilindrica na mochila
			{ partType = "Cylinder", size = V(0.19, 0.24, 0.24) * S, color = PALETTE.GUN_STEEL,  mat = Enum.Material.Metal,         relCF = C(side * 0.06 * S, 0, 0) * angles(0, 90, 0) },
			-- Haste estrutural superior blindada em vermelho (slope para fora!)
			{ partType = "Wedge",    size = V(0.18, 0.26, 0.98) * S, color = PALETTE.RED_ARMOR,  mat = Enum.Material.SmoothPlastic, relCF = C(side * 0.88 * S, 0.08 * S, 0) * angles(0, yawUp, 0) },
			-- Longarina inferior escura
			{ partType = "Normal",   size = V(1.10, 0.12, 0.13) * S, color = PALETTE.BLACK_TRIM, mat = Enum.Material.SmoothPlastic, relCF = C(side * 0.92 * S, -0.05 * S, 0) },
			-- Bocal emissor da lamina energetica
			{ partType = "Normal",   size = V(0.40, 0.28, 0.16) * S, color = PALETTE.GUN_STEEL,  mat = Enum.Material.Metal,         relCF = C(side * 1.54 * S, 0.01 * S, 0) },
			-- Lamina principal luminosa Neon (muda de cor conforme movimento/enrage!)
			{ partType = "Normal",   size = V(bladeLen, 0.34 * S, 0.08 * S), color = PALETTE.GOLD_WING, mat = Enum.Material.Neon, relCF = C(side * (1.62 * S + bladeLen * 0.5), 0.01 * S, 0), tag = "wingNeon" },
			-- Ponta dupla chanfrada simetrica (lanca geometrica limpa — zero bloco reto!)
			{ partType = "Wedge",    size = V(0.08 * S, 0.17 * S, tipLen), color = PALETTE.GOLD_WING, mat = Enum.Material.Neon, relCF = C(side * xTipBase, 0.095 * S, 0) * angles(0, yawUp, 0), tag = "wingNeon" },
			{ partType = "Wedge",    size = V(0.08 * S, 0.17 * S, tipLen), color = PALETTE.GOLD_WING, mat = Enum.Material.Neon, relCF = C(side * xTipBase, -0.075 * S, 0) * angles(0, yawUp, 180), tag = "wingNeon" },
		}
	end

	-- Braco DIREITO padrao V2 (esguio, vermelho, mao de 5 dedos para armas)
	local function getV2RightUpperArmSpecs()
		return {
			{ partType = "Ball",     size = V(0.44, 0.44, 0.44) * S, color = PALETTE.DARK_METAL,      mat = Enum.Material.Metal,         relCF = ID_CF },
			-- Ombreira chanfrada para fora (UP+RIGHT = angles(0, -90, 0))
			{ partType = "Wedge",    size = V(0.62, 0.34, 0.56) * S, color = PALETTE.LIGHT_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0.16 * S, 0.06 * S, 0) * angles(0, -90, 0) },
			{ partType = "Normal",   size = V(0.44, 0.72, 0.46) * S, color = PALETTE.RED_ARMOR,       mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.50 * S, 0) },
			{ partType = "Normal",   size = V(0.18, 0.54, 0.22) * S, color = PALETTE.DARK_METAL,      mat = Enum.Material.Metal,         relCF = C(0, -0.52 * S, -0.18 * S) },
			{ partType = "Cylinder", size = V(0.38, 0.28, 0.28) * S, color = PALETTE.GUN_STEEL,       mat = Enum.Material.Metal,         relCF = C(0, -V2_UPPER_ARM_LEN, 0) },
		}
	end

	local function getV2RightForearmSpecs()
		return {
			{ partType = "Ball",     size = V(0.32, 0.32, 0.32) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal,         relCF = ID_CF },
			{ partType = "Normal",   size = V(0.44, 0.78, 0.46) * S, color = PALETTE.RED_ARMOR,  mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.46 * S, 0) },
			{ partType = "Wedge",    size = V(0.42, 0.52, 0.14) * S, color = PALETTE.LIGHT_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0.22 * S, -0.36 * S, 0) * angles(0, -90, 180) },
			{ partType = "Normal",   size = V(0.46, 0.20, 0.48) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal,         relCF = C(0, -0.84 * S, 0) },
			{ partType = "Cylinder", size = V(0.50, 0.13, 0.13) * S, color = PALETTE.GUN_STEEL,  mat = Enum.Material.Metal,         relCF = C(0, -0.46 * S, 0.22 * S) * angles(0, 0, 90) },
		}
	end

	local function getV2RightHandSpecs()
		return {
			{ partType = "Normal", size = V(0.38, 0.34, 0.40) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal,         relCF = C(0, -0.17 * S, 0) },
			{ partType = "Normal", size = V(0.42, 0.20, 0.44) * S, color = PALETTE.RED_ARMOR,  mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.34 * S, -0.02 * S) },
			{ partType = "Normal", size = V(0.18, 0.26, 0.20) * S, color = PALETTE.BLACK_TRIM, mat = Enum.Material.SmoothPlastic, relCF = C(-0.14 * S, -0.42 * S, -0.06 * S) * angles(-14, 0, 14) },
			{ partType = "Normal", size = V(0.16, 0.28, 0.18) * S, color = PALETTE.GUN_STEEL,  mat = Enum.Material.Metal,         relCF = C(0.08 * S, -0.44 * S, -0.06 * S) },
		}
	end

	-- Braco ESQUERDO Modo 1-4: KNUCKLEBLASTER (vermelho mais escuro, escapamentos duplos, cartuchos, garras com parafusos!)
	local function getKnuckleUpperArmSpecs()
		return {
			{ partType = "Ball",     size = V(0.50, 0.50, 0.50) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal,         relCF = ID_CF },
			-- Ombreira pesada em 2 camadas assentada rente ao ombro (-X)
			{ partType = "Wedge",    size = V(0.70, 0.36, 0.58) * S, color = PALETTE.KB_RED,     mat = Enum.Material.SmoothPlastic, relCF = C(-0.18 * S, 0.00 * S, 0) * angles(0, 90, 0) },
			{ partType = "Normal",   size = V(0.62, 0.22, 0.62) * S, color = PALETTE.KB_DEEP,    mat = Enum.Material.SmoothPlastic, relCF = C(-0.08 * S, -0.22 * S, 0) },
			{ partType = "Normal",   size = V(0.52, 0.72, 0.54) * S, color = PALETTE.KB_RED,     mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.52 * S, 0) },
			{ partType = "Cylinder", size = V(0.58, 0.16, 0.16) * S, color = PALETTE.GUN_STEEL,  mat = Enum.Material.Metal,         relCF = C(-0.26 * S, -0.56 * S, -0.10 * S) * angles(0, 0, 90) },
			{ partType = "Cylinder", size = V(0.44, 0.34, 0.34) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal,         relCF = C(0, -V2_UPPER_ARM_LEN, 0) },
		}
	end

	local function getKnuckleForearmSpecs()
		return {
			{ partType = "Ball",     size = V(0.40, 0.40, 0.40) * S, color = PALETTE.DARK_METAL,    mat = Enum.Material.Metal,         relCF = ID_CF },
			-- Blindagem robusta do antebraco
			{ partType = "Normal",   size = V(0.64, 0.90, 0.64) * S, color = PALETTE.KB_RED,        mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.48 * S, 0) },
			{ partType = "Normal",   size = V(0.68, 0.30, 0.68) * S, color = PALETTE.KB_DEEP,       mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.80 * S, -0.02 * S) },
			-- Pistao hidraulico prateado exposto na lateral externa
			{ partType = "Cylinder", size = V(0.76, 0.12, 0.12) * S, color = PALETTE.SILVER_TRIM,   mat = Enum.Material.Metal,         relCF = C(-0.34 * S, -0.50 * S, -0.04 * S) * angles(0, 0, 90) },
			-- Camara aberta com 2 cartuchos de escopeta visiveis + brilho laranja
			{ partType = "Normal",   size = V(0.32, 0.42, 0.14) * S, color = PALETTE.BLACK_TRIM,    mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.46 * S, -0.30 * S) },
			{ partType = "Cylinder", size = V(0.28, 0.11, 0.11) * S, color = PALETTE.SHELL_RED,     mat = Enum.Material.Neon,          relCF = C(-0.08 * S, -0.46 * S, -0.35 * S) * angles(0, 0, 90), tag = "knuckleShell" },
			{ partType = "Cylinder", size = V(0.28, 0.11, 0.11) * S, color = PALETTE.SHOTGUN_ORANGE, mat = Enum.Material.Neon,         relCF = C(0.08 * S, -0.46 * S, -0.35 * S) * angles(0, 0, 90), tag = "knuckleShell" },
			-- Escapamentos duplos gigantes inclinados no cotovelo + anel de fixacao!
			{ partType = "Cylinder", size = V(0.76, 0.19, 0.19) * S, color = PALETTE.GUN_STEEL,     mat = Enum.Material.Metal,         relCF = C(-0.16 * S, -0.10 * S, 0.44 * S) * angles(42, 0, 0) },
			{ partType = "Cylinder", size = V(0.76, 0.19, 0.19) * S, color = PALETTE.GUN_STEEL,     mat = Enum.Material.Metal,         relCF = C(0.16 * S, -0.10 * S, 0.44 * S) * angles(42, 0, 0) },
			{ partType = "Cylinder", size = V(0.16, 0.13, 0.13) * S, color = PALETTE.BLACK_TRIM,    mat = Enum.Material.Metal,         relCF = C(-0.16 * S, 0.14 * S, 0.68 * S) * angles(42, 0, 0) },
			{ partType = "Cylinder", size = V(0.16, 0.13, 0.13) * S, color = PALETTE.BLACK_TRIM,    mat = Enum.Material.Metal,         relCF = C(0.16 * S, 0.14 * S, 0.68 * S) * angles(42, 0, 0) },
		}
	end

	local function getKnuckleHandSpecs()
		return {
			{ partType = "Normal",   size = V(0.56, 0.36, 0.56) * S, color = PALETTE.DARK_METAL,    mat = Enum.Material.Metal, relCF = C(0, -0.18 * S, 0) },
			-- Suporte metalico cinza com 4 parafusos sobre o dorso da mao
			{ partType = "Normal",   size = V(0.62, 0.24, 0.60) * S, color = PALETTE.GUN_STEEL,     mat = Enum.Material.Metal, relCF = C(0, -0.34 * S, -0.02 * S) },
			{ partType = "Cylinder", size = V(0.08, 0.09, 0.09) * S, color = PALETTE.SILVER_TRIM,   mat = Enum.Material.Metal, relCF = C(-0.22 * S, -0.26 * S, -0.32 * S) * angles(0, 90, 0) },
			{ partType = "Cylinder", size = V(0.08, 0.09, 0.09) * S, color = PALETTE.SILVER_TRIM,   mat = Enum.Material.Metal, relCF = C(0.22 * S, -0.26 * S, -0.32 * S) * angles(0, 90, 0) },
			-- Dois canos de escopeta nos nos dos dedos + nucleo incandescente
			{ partType = "Cylinder", size = V(0.32, 0.18, 0.18) * S, color = PALETTE.SILVER_TRIM,   mat = Enum.Material.Metal, relCF = C(-0.15 * S, -0.34 * S, -0.34 * S) * angles(0, 90, 0) },
			{ partType = "Cylinder", size = V(0.32, 0.18, 0.18) * S, color = PALETTE.SILVER_TRIM,   mat = Enum.Material.Metal, relCF = C(0.15 * S, -0.34 * S, -0.34 * S) * angles(0, 90, 0) },
			{ partType = "Normal",   size = V(0.26, 0.12, 0.09) * S, color = PALETTE.KNUCKLE_BLAST, mat = Enum.Material.Neon,  relCF = C(0, -0.34 * S, -0.40 * S), tag = "knuckleGlow" },
			-- 3 dedos grossos em garra voltados para frente (DN+FWD = angles(0, 0, 180) — CORRIGIDO!)
			{ partType = "Wedge",    size = V(0.15, 0.44, 0.22) * S, color = PALETTE.GUN_STEEL,     mat = Enum.Material.Metal, relCF = C(-0.19 * S, -0.58 * S, -0.06 * S) * angles(0, 0, 180) },
			{ partType = "Wedge",    size = V(0.16, 0.48, 0.22) * S, color = PALETTE.GUN_STEEL,     mat = Enum.Material.Metal, relCF = C(0, -0.60 * S, -0.08 * S) * angles(0, 0, 180) },
			{ partType = "Wedge",    size = V(0.15, 0.44, 0.22) * S, color = PALETTE.GUN_STEEL,     mat = Enum.Material.Metal, relCF = C(0.19 * S, -0.58 * S, -0.06 * S) * angles(0, 0, 180) },
			-- Polegar pesado lateral
			{ partType = "Wedge",    size = V(0.15, 0.34, 0.18) * S, color = PALETTE.DARK_METAL,    mat = Enum.Material.Metal, relCF = C(0.29 * S, -0.42 * S, -0.14 * S) * angles(12, 0, 154) },
		}
	end

	-- Braco ESQUERDO Modo 4-4: WHIPLASH (verde-oliva Sentry + bobinas de cabo + arponete na palma!)
	local function getWhiplashUpperArmSpecs()
		return {
			{ partType = "Ball",     size = V(0.42, 0.42, 0.42) * S, color = PALETTE.DARK_METAL,     mat = Enum.Material.Metal,         relCF = ID_CF },
			{ partType = "Wedge",    size = V(0.56, 0.32, 0.48) * S, color = PALETTE.WHIPLASH_GREEN, mat = Enum.Material.SmoothPlastic, relCF = C(-0.14 * S, 0.06 * S, 0) * angles(0, 90, 0) },
			{ partType = "Normal",   size = V(0.40, 0.72, 0.42) * S, color = PALETTE.WHIPLASH_GREEN, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.50 * S, 0) },
			{ partType = "Normal",   size = V(0.18, 0.56, 0.20) * S, color = PALETTE.WHIPLASH_DARK,  mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.52 * S, -0.16 * S) },
			{ partType = "Cylinder", size = V(0.36, 0.28, 0.28) * S, color = PALETTE.GUN_STEEL,      mat = Enum.Material.Metal,         relCF = C(0, -V2_UPPER_ARM_LEN, 0) },
		}
	end

	local function getWhiplashForearmSpecs()
		return {
			{ partType = "Ball",     size = V(0.34, 0.34, 0.34) * S, color = PALETTE.WHIPLASH_DARK,  mat = Enum.Material.Metal,         relCF = ID_CF },
			{ partType = "Normal",   size = V(0.38, 0.80, 0.38) * S, color = PALETTE.WHIPLASH_GREEN, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.46 * S, 0) },
			-- Bobinas de cabo de aco enroladas visiveis ao redor do antebraco
			{ partType = "Cylinder", size = V(0.11, 0.49, 0.49) * S, color = PALETTE.BLACK_TRIM,     mat = Enum.Material.Metal,         relCF = C(0, -0.26 * S, 0) * angles(0, 0, 90) },
			{ partType = "Cylinder", size = V(0.11, 0.49, 0.49) * S, color = PALETTE.DARK_METAL,     mat = Enum.Material.Metal,         relCF = C(0, -0.46 * S, 0) * angles(0, 0, 90) },
			{ partType = "Cylinder", size = V(0.11, 0.49, 0.49) * S, color = PALETTE.BLACK_TRIM,     mat = Enum.Material.Metal,         relCF = C(0, -0.66 * S, 0) * angles(0, 0, 90) },
			{ partType = "Normal",   size = V(0.44, 0.18, 0.44) * S, color = PALETTE.GUN_STEEL,      mat = Enum.Material.Metal,         relCF = C(0, -0.84 * S, 0) },
		}
	end

	local function getWhiplashHandSpecs()
		return {
			{ partType = "Normal",   size = V(0.38, 0.30, 0.38) * S, color = PALETTE.DARK_METAL,     mat = Enum.Material.Metal,         relCF = C(0, -0.16 * S, 0) },
			{ partType = "Normal",   size = V(0.40, 0.16, 0.42) * S, color = PALETTE.WHIPLASH_GREEN, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.32 * S, 0) },
			-- Arponete / lanca do Whiplash acoplado na palma (esconde quando atirado!)
			{ partType = "Wedge",    size = V(0.10, 0.48, 0.24) * S, color = PALETTE.WHIPLASH_TIP,   mat = Enum.Material.Neon,          relCF = C(0, -0.58 * S, -0.09 * S) * angles(0, 0, 180), tag = "whiplashTip" },
			{ partType = "Wedge",    size = V(0.10, 0.48, 0.24) * S, color = PALETTE.WHIPLASH_TIP,   mat = Enum.Material.Neon,          relCF = C(0, -0.58 * S, 0.09 * S) * angles(180, 0, 0), tag = "whiplashTip" },
		}
	end

	-- Pernas espelhadas explicitamente por `side` (-1 esquerda, +1 direita)
	local function getV2ThighSpecs(side)
		local yawOut = (side == 1) and -90 or 90
		return {
			{ partType = "Ball",     size = V(0.46, 0.46, 0.46) * S, color = PALETTE.DARK_METAL,      mat = Enum.Material.Metal,         relCF = ID_CF },
			{ partType = "Normal",   size = V(0.60, 0.94, 0.62) * S, color = PALETTE.RED_ARMOR,       mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.56 * S, 0) },
			-- Placa frontal chanfrada para baixo-frente (DN+FWD corrigido!)
			{ partType = "Wedge",    size = V(0.52, 0.56, 0.20) * S, color = PALETTE.LIGHT_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.46 * S, -0.34 * S) * angles(0, 0, 180) },
			-- Asa/aleta lateral externa da coxa
			{ partType = "Wedge",    size = V(0.48, 0.66, 0.16) * S, color = PALETTE.DEEP_RED_ARMOR,  mat = Enum.Material.SmoothPlastic, relCF = C(side * 0.34 * S, -0.48 * S, 0) * angles(0, yawOut, 0) },
			{ partType = "Normal",   size = V(0.16, 0.64, 0.09) * S, color = PALETTE.BLACK_TRIM,      mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.60 * S, -0.31 * S) },
			{ partType = "Cylinder", size = V(0.42, 0.32, 0.32) * S, color = PALETTE.GUN_STEEL,       mat = Enum.Material.Metal,         relCF = C(0, -V2_THIGH_LEN, 0) },
		}
	end

	local function getV2ShinSpecs(side)
		local yawOut = (side == 1) and -90 or 90
		return {
			{ partType = "Ball",     size = V(0.36, 0.36, 0.36) * S, color = PALETTE.DARK_METAL,      mat = Enum.Material.Metal,         relCF = ID_CF },
			{ partType = "Normal",   size = V(0.50, 0.96, 0.52) * S, color = PALETTE.RED_ARMOR,       mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.56 * S, 0) },
			-- Joelheira angular (slope UP+FWD + bico inferior DN+FWD!)
			{ partType = "Wedge",    size = V(0.42, 0.36, 0.24) * S, color = PALETTE.LIGHT_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, 0.04 * S, -0.28 * S) * angles(0, 0, 0) },
			{ partType = "Wedge",    size = V(0.40, 0.30, 0.22) * S, color = PALETTE.RED_ARMOR,       mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.24 * S, -0.28 * S) * angles(0, 0, 180) },
			-- Protecao lateral externa da panturrilha
			{ partType = "Wedge",    size = V(0.38, 0.60, 0.14) * S, color = PALETTE.DEEP_RED_ARMOR,  mat = Enum.Material.SmoothPlastic, relCF = C(side * 0.28 * S, -0.54 * S, 0.04 * S) * angles(0, yawOut, 180) },
			-- Faixa preta central + pistao amortecedor traseiro da panturrilha
			{ partType = "Normal",   size = V(0.14, 0.68, 0.09) * S, color = PALETTE.BLACK_TRIM,      mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.62 * S, -0.26 * S) },
			{ partType = "Cylinder", size = V(0.68, 0.14, 0.14) * S, color = PALETTE.GUN_STEEL,       mat = Enum.Material.Metal,         relCF = C(0, -0.50 * S, 0.28 * S) * angles(0, 0, 90) },
			{ partType = "Cylinder", size = V(0.32, 0.26, 0.26) * S, color = PALETTE.GUN_STEEL,       mat = Enum.Material.Metal,         relCF = C(0, -V2_SHIN_LEN, 0) },
		}
	end

	local function getV2FootSpecs()
		-- Bota sem dedos (toe-less) oficial de V1/V2 com sola reta em -0.38 * S e espora traseira
		return {
			{ partType = "Normal", size = V(0.40, 0.20, 0.48) * S, color = PALETTE.DARK_METAL,      mat = Enum.Material.Metal,         relCF = C(0, -0.10 * S, -0.04 * S) },
			{ partType = "Normal", size = V(0.44, 0.14, 0.44) * S, color = PALETTE.RED_ARMOR,       mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.24 * S, -0.10 * S) },
			-- Bico chanfrado em cunha sem dedos (UP+FWD = angles(0, 0, 0))
			{ partType = "Wedge",  size = V(0.42, 0.22, 0.56) * S, color = PALETTE.LIGHT_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.21 * S, -0.54 * S) },
			-- Sola escura reta rente ao chao (-0.34 - 0.04 = -0.38 * S)
			{ partType = "Normal", size = V(0.42, 0.08, 0.84) * S, color = PALETTE.BLACK_TRIM,      mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.34 * S, -0.28 * S) },
			-- Espora estabilizadora de calcanhar
			{ partType = "Wedge",  size = V(0.28, 0.22, 0.34) * S, color = PALETTE.DARK_METAL,      mat = Enum.Material.Metal,         relCF = C(0, -0.23 * S, 0.28 * S) * angles(0, 180, 0) },
		}
	end

	-------------------------------------------------------------------
	-- BLUEPRINTS DO ARSENAL (4 ARMAS ESCULPIDAS — EIXO -Y = CANO, -Z = TOPO)
	-------------------------------------------------------------------
	local function getPiercerGunSpecs()
		return {
			{ partType = "Normal",   size = V(0.18, 0.26, 0.50) * S, color = PALETTE.BLACK_TRIM,   mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.22 * S, 0.08 * S) * angles(-16, 0, 0) },
			{ partType = "Normal",   size = V(0.21, 0.26, 0.10) * S, color = PALETTE.SILVER_TRIM,  mat = Enum.Material.Metal,         relCF = C(0, -0.14 * S, 0.34 * S) * angles(-16, 0, 0) },
			{ partType = "Normal",   size = V(0.22, 0.64, 0.24) * S, color = PALETTE.DARK_METAL,   mat = Enum.Material.Metal,         relCF = C(0, -0.46 * S, -0.16 * S) },
			{ partType = "Normal",   size = V(0.14, 0.18, 0.16) * S, color = PALETTE.SILVER_TRIM,  mat = Enum.Material.Metal,         relCF = C(0, -0.16 * S, -0.32 * S) * angles(24, 0, 0) },
			{ partType = "Cylinder", size = V(0.34, 0.32, 0.32) * S, color = PALETTE.GUN_STEEL,    mat = Enum.Material.Metal,         relCF = C(0, -0.58 * S, -0.28 * S) * angles(0, 0, 90) },
			{ partType = "Normal",   size = V(0.24, 0.98, 0.28) * S, color = PALETTE.GUN_STEEL,    mat = Enum.Material.Metal,         relCF = C(0, -1.20 * S, -0.30 * S) },
			{ partType = "Normal",   size = V(0.17, 0.92, 0.11) * S, color = PALETTE.RED_ARMOR,    mat = Enum.Material.SmoothPlastic, relCF = C(0, -1.18 * S, -0.46 * S) },
			{ partType = "Normal",   size = V(0.15, 0.78, 0.14) * S, color = PALETTE.BLACK_TRIM,   mat = Enum.Material.SmoothPlastic, relCF = C(0, -1.12 * S, -0.12 * S) },
			{ partType = "Cylinder", size = V(0.18, 0.19, 0.19) * S, color = PALETTE.BLACK_TRIM,   mat = Enum.Material.Metal,         relCF = C(0, -1.72 * S, -0.30 * S) * angles(0, 0, 90) },
			{ partType = "Normal",   size = V(0.27, 0.76, 0.06) * S, color = PALETTE.PIERCER_BLUE, mat = Enum.Material.Neon,          relCF = C(0, -1.20 * S, -0.30 * S) },
			{ partType = "Normal",   size = V(0.16, 0.06, 0.10) * S, color = PALETTE.PIERCER_CORE, mat = Enum.Material.Neon,          relCF = C(0, -0.26 * S, -0.36 * S) },
		}
	end

	local function getMarksmanGunSpecs()
		return {
			{ partType = "Normal",   size = V(0.18, 0.26, 0.50) * S, color = PALETTE.BLACK_TRIM,     mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.22 * S, 0.08 * S) * angles(-16, 0, 0) },
			{ partType = "Normal",   size = V(0.21, 0.26, 0.10) * S, color = PALETTE.BRASS_TRIM,     mat = Enum.Material.Metal,         relCF = C(0, -0.14 * S, 0.34 * S) * angles(-16, 0, 0) },
			{ partType = "Normal",   size = V(0.22, 0.64, 0.24) * S, color = PALETTE.DARK_METAL,     mat = Enum.Material.Metal,         relCF = C(0, -0.46 * S, -0.16 * S) },
			-- Cao dourado coin-flip
			{ partType = "Normal",   size = V(0.14, 0.20, 0.18) * S, color = PALETTE.MARKSMAN_GOLD,  mat = Enum.Material.Metal,         relCF = C(0, -0.16 * S, -0.34 * S) * angles(28, 0, 0) },
			{ partType = "Cylinder", size = V(0.36, 0.34, 0.34) * S, color = PALETTE.BRASS_TRIM,     mat = Enum.Material.Metal,         relCF = C(0, -0.58 * S, -0.28 * S) * angles(0, 0, 90) },
			{ partType = "Normal",   size = V(0.24, 1.00, 0.26) * S, color = PALETTE.GUN_STEEL,      mat = Enum.Material.Metal,         relCF = C(0, -1.20 * S, -0.30 * S) },
			{ partType = "Normal",   size = V(0.18, 0.90, 0.10) * S, color = PALETTE.DARK_METAL,     mat = Enum.Material.SmoothPlastic, relCF = C(0, -1.16 * S, -0.45 * S) },
			{ partType = "Cylinder", size = V(0.18, 0.20, 0.20) * S, color = PALETTE.SILVER_TRIM,    mat = Enum.Material.Metal,         relCF = C(0, -1.74 * S, -0.30 * S) * angles(0, 0, 90) },
			-- Trilho lateral verde-esmeralda neon
			{ partType = "Normal",   size = V(0.27, 0.78, 0.06) * S, color = PALETTE.MARKSMAN_GREEN, mat = Enum.Material.Neon,          relCF = C(0, -1.20 * S, -0.30 * S) },
			-- 3 pips dourados indicadores de moedas no topo
			{ partType = "Normal",   size = V(0.08, 0.12, 0.06) * S, color = PALETTE.MARKSMAN_GOLD,  mat = Enum.Material.Neon,          relCF = C(0, -0.82 * S, -0.52 * S) },
			{ partType = "Normal",   size = V(0.08, 0.12, 0.06) * S, color = PALETTE.MARKSMAN_GOLD,  mat = Enum.Material.Neon,          relCF = C(0, -1.04 * S, -0.52 * S) },
			{ partType = "Normal",   size = V(0.08, 0.12, 0.06) * S, color = PALETTE.MARKSMAN_GOLD,  mat = Enum.Material.Neon,          relCF = C(0, -1.26 * S, -0.52 * S) },
		}
	end

	local function getShotgunSpecs()
		return {
			{ partType = "Normal",   size = V(0.20, 0.28, 0.50) * S, color = PALETTE.BLACK_TRIM,     mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.22 * S, 0.06 * S) * angles(-14, 0, 0) },
			{ partType = "Normal",   size = V(0.34, 0.78, 0.36) * S, color = PALETTE.DARK_METAL,     mat = Enum.Material.Metal,         relCF = C(0, -0.60 * S, -0.16 * S) },
			{ partType = "Normal",   size = V(0.38, 0.44, 0.18) * S, color = PALETTE.RED_ARMOR,      mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.62 * S, -0.38 * S) },
			-- Dois canos paralelos pesados de aco + anel de boca
			{ partType = "Cylinder", size = V(1.06, 0.17, 0.17) * S, color = PALETTE.GUN_STEEL,      mat = Enum.Material.Metal,         relCF = C(-0.10 * S, -1.40 * S, -0.28 * S) * angles(0, 0, 90) },
			{ partType = "Cylinder", size = V(1.06, 0.17, 0.17) * S, color = PALETTE.GUN_STEEL,      mat = Enum.Material.Metal,         relCF = C(0.10 * S, -1.40 * S, -0.28 * S) * angles(0, 0, 90) },
			{ partType = "Normal",   size = V(0.36, 0.12, 0.22) * S, color = PALETTE.BLACK_TRIM,     mat = Enum.Material.Metal,         relCF = C(0, -1.88 * S, -0.28 * S) },
			-- Pump inferior com ranhuras + ponte de dissipacao
			{ partType = "Normal",   size = V(0.30, 0.64, 0.16) * S, color = PALETTE.BLACK_TRIM,     mat = Enum.Material.SmoothPlastic, relCF = C(0, -1.24 * S, -0.10 * S) },
			{ partType = "Normal",   size = V(0.28, 0.68, 0.08) * S, color = PALETTE.GUN_STEEL,      mat = Enum.Material.Metal,         relCF = C(0, -1.32 * S, -0.44 * S) },
			-- Camara do nucleo ejetavel incandescente + indicador traseiro
			{ partType = "Cylinder", size = V(0.58, 0.27, 0.27) * S, color = PALETTE.SHOTGUN_ORANGE, mat = Enum.Material.Neon,          relCF = C(0, -1.22 * S, -0.28 * S) * angles(0, 0, 90) },
			{ partType = "Normal",   size = V(0.18, 0.12, 0.08) * S, color = PALETTE.SHOTGUN_ORANGE, mat = Enum.Material.Neon,          relCF = C(0, -0.32 * S, -0.44 * S) },
		}
	end

	local function getNailgunSpecs()
		return {
			-- Corpo industrial pesado com empunhadura
			{ partType = "Normal",   size = V(0.20, 0.28, 0.48) * S, color = PALETTE.BLACK_TRIM,  mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.20 * S, 0.08 * S) * angles(-12, 0, 0) },
			{ partType = "Normal",   size = V(0.42, 0.84, 0.44) * S, color = PALETTE.DARK_METAL,  mat = Enum.Material.Metal,         relCF = C(0, -0.64 * S, -0.18 * S) },
			{ partType = "Normal",   size = V(0.46, 0.62, 0.22) * S, color = PALETTE.RED_ARMOR,   mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.68 * S, -0.42 * S) },
			-- Conjunto rotativo de 3 canos + colar frontal
			{ partType = "Cylinder", size = V(0.96, 0.13, 0.13) * S, color = PALETTE.GUN_STEEL,   mat = Enum.Material.Metal,         relCF = C(-0.10 * S, -1.46 * S, -0.24 * S) * angles(0, 0, 90) },
			{ partType = "Cylinder", size = V(0.96, 0.13, 0.13) * S, color = PALETTE.GUN_STEEL,   mat = Enum.Material.Metal,         relCF = C(0.10 * S, -1.46 * S, -0.24 * S) * angles(0, 0, 90) },
			{ partType = "Cylinder", size = V(0.96, 0.13, 0.13) * S, color = PALETTE.GUN_STEEL,   mat = Enum.Material.Metal,         relCF = C(0, -1.46 * S, -0.36 * S) * angles(0, 0, 90) },
			{ partType = "Cylinder", size = V(0.14, 0.36, 0.36) * S, color = PALETTE.BLACK_TRIM,  mat = Enum.Material.Metal,         relCF = C(0, -1.86 * S, -0.28 * S) * angles(0, 0, 90) },
			-- Tambor de pregos ambar sob os canos
			{ partType = "Cylinder", size = V(0.48, 0.44, 0.44) * S, color = PALETTE.NAIL_AMBER,  mat = Enum.Material.Metal,         relCF = C(0, -0.94 * S, 0.08 * S) * angles(0, 90, 0) },
			{ partType = "Cylinder", size = V(0.52, 0.22, 0.22) * S, color = PALETTE.BLACK_TRIM,  mat = Enum.Material.Metal,         relCF = C(0, -0.94 * S, 0.08 * S) * angles(0, 90, 0) },
			-- Alca superior rente ao corpo + dissipadores que aquecem no Overheat!
			{ partType = "Normal",   size = V(0.16, 0.62, 0.12) * S, color = PALETTE.GUN_STEEL,   mat = Enum.Material.Metal,         relCF = C(0, -0.82 * S, -0.50 * S) },
			{ partType = "Normal",   size = V(0.48, 0.64, 0.08) * S, color = PALETTE.NAIL_AMBER,  mat = Enum.Material.Neon,          relCF = C(0, -1.32 * S, -0.28 * S), tag = "nailHeat" },
		}
	end

	-------------------------------------------------------------------
	-- HELPERS DE MIRA, ALVO E SYNC DE COR EM LOTE
	-------------------------------------------------------------------
	local function findAimTarget(c, originPos, aimDir, maxRange)
		local bestPos, bestChar, bestDist = nil, nil, maxRange
		for _, model in ipairs(Core.getActiveTargetHumanoids(c)) do
			local tPart = model.Parent:FindFirstChild("Head") or Core.getTargetRoot(model.Parent)
			if tPart and tPart:IsA("BasePart") then
				local diff = tPart.Position - originPos
				local d = diff.Magnitude
				if d > 1.5 and d < bestDist and diff.Unit:Dot(aimDir) > 0.72 then
					bestDist, bestPos, bestChar = d, tPart.Position, model.Parent
				end
			end
		end
		if bestPos then return bestPos, bestChar end

		local res = raycastSurface(originPos, aimDir * maxRange)
		if res then return res.Position, nil end
		return originPos + aimDir * maxRange, nil
	end

	local function findNearestTargets(c, originPos, radius)
		local hits = {}
		for _, model in ipairs(Core.getActiveTargetHumanoids(c)) do
			local tHRP = Core.getTargetRoot(model.Parent)
			if tHRP and tHRP:IsA("BasePart") then
				local diff = tHRP.Position - originPos
				if diff.Magnitude <= radius then
					hits[#hits + 1] = { char = model.Parent, hrp = tHRP, dist = diff.Magnitude, dir = diff }
				end
			end
		end
		table.sort(hits, function(a, b) return a.dist < b.dist end)
		return hits
	end

	local function findNearestTarget(c, originPos, maxDist)
		local hits = findNearestTargets(c, originPos, maxDist)
		if #hits > 0 then
			return hits[1].char, hits[1].hrp, hits[1].dist
		end
		return nil, nil, maxDist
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

	local function getAimRay(c, hrp, inFP)
		local cam = Workspace.CurrentCamera
		if cam then
			local aimDir = cam.CFrame.LookVector
			local camOrigin = inFP and cam.CFrame.Position or (hrp.Position + V(0, 0.85 * S, 0) + aimDir * (1.2 * S))
			return camOrigin, aimDir
		end
		return hrp.Position + V(0, 0.85 * S, 0), hrp.CFrame.LookVector
	end

	local function getActiveMuzzlePos(STATE, hrp, wpn)
		local gunRoot = STATE.custom.lastGunRoot
		if gunRoot then
			local map = {
				piercer  = PIERCER_MUZZLE_LOCAL,
				marksman = MARKSMAN_MUZZLE_LOCAL,
				shotgun  = SHOTGUN_MUZZLE_LOCAL,
				nailgun  = NAILGUN_MUZZLE_LOCAL,
			}
			return (gunRoot * (map[wpn] or PIERCER_MUZZLE_LOCAL)).Position
		end
		return hrp.Position + V(0, 0.8 * S, 0) + hrp.CFrame.LookVector * (2.0 * S)
	end

	-------------------------------------------------------------------
	-- EXECUCAO DE TIROS, RICOSHOT EM MOEDAS & CORE NUKE
	-------------------------------------------------------------------
	local function detonateCore(STATE, c, coreObj, isNuke)
		local pos = coreObj.pos
		if coreObj.part then pcall(function() coreObj.part:Destroy() end) end
		if coreObj.ring then pcall(function() coreObj.ring:Destroy() end) end

		local radius = isNuke and 24 or 12.5
		local kb = isNuke and CORE_NUKE_KB or CORE_KB
		local col = isNuke and PALETTE.NUKE_RED or PALETTE.SHOTGUN_ORANGE

		Core.playSFX("PARRY", isNuke and 0.62 or 0.84, 1.0)
		Core.playSFX("SHATTER", isNuke and 0.68 or 0.90, 1.0, "PARRY")
		if isNuke then
			STATE.custom.playLocal("CORE_NUKE", 1.0, 1.0)
			STATE.camShake = math.max(STATE.camShake, 1.15)
			STATE.fovKick = math.max(STATE.fovKick, 16)
			Core.triggerHitstop(0.11, PALETTE.NUKE_RED)
			Core.spawnImpactFlash(pos, PALETTE.NUKE_RED, 2.8, 18.0, 0.42)
			Core.spawnShockwaveRing(pos, V(0, 1, 0), PALETTE.NUKE_RED, 2.2, 24.0, 0.44)
			Core.spawnShockwaveRing(pos + V(0, 0.4, 0), V(0, 1, 0), PALETTE.YELLOW_NEON, 1.5, 17.5, 0.36)
			spawnBlastPillar(STATE, pos, PALETTE.NUKE_RED, 4.2, 34, 0.50)
			spawnCraterDebris(STATE, pos, 7.2, 14, PALETTE.NUKE_RED)
			Core.addStyleBonus("+CORE NUKE!", 450, PALETTE.NUKE_RED)
		else
			STATE.camShake = math.max(STATE.camShake, 0.65)
			STATE.fovKick = math.max(STATE.fovKick, 9)
			Core.spawnImpactFlash(pos, PALETTE.SHOTGUN_ORANGE, 1.8, 10.5, 0.28)
			Core.spawnShockwaveRing(pos, V(0, 1, 0), PALETTE.SHOTGUN_ORANGE, 1.4, 13.5, 0.30)
			spawnCraterDebris(STATE, pos, 4.0, 7, PALETTE.SHOTGUN_ORANGE)
			Core.addStyleBonus("+CORE DETONATE", 210, PALETTE.SHOTGUN_ORANGE)
		end

		for _, hit in ipairs(findNearestTargets(c, pos, radius)) do
			Core.applyF3XKnockback(hit.char, hit.hrp.Position - pos, kb)
		end
	end

	local function tryInterceptCore(STATE, c, origin, aimDir, maxRange)
		local cores = STATE.custom.cores
		local bestIdx, bestDist = nil, maxRange
		for i, coreObj in ipairs(cores) do
			local toC = coreObj.pos - origin
			local proj = toC:Dot(aimDir)
			if proj > 0 and proj < bestDist then
				local closestPt = origin + aimDir * proj
				if (coreObj.pos - closestPt).Magnitude <= 3.6 then
					bestDist = proj
					bestIdx = i
				end
			end
		end
		if bestIdx then
			local coreObj = table.remove(cores, bestIdx)
			detonateCore(STATE, c, coreObj, true)
			return coreObj.pos, true
		end
		return nil, false
	end

	local function fireCoinChain(STATE, c, origin, colOuter, colInner, isCounter, isRedAuto)
		local coins = STATE.custom.coins
		if #coins == 0 then return false end

		local count = #coins
		local prevPos = origin
		for i = 1, count do
			local coin = coins[i]
			local mid = prevPos:Lerp(coin.pos, 0.5)
			Core.fireDualBeams(prevPos, mid, coin.pos, colOuter, colInner, 0.32, 0.22, false, 0.28)
			Core.spawnFlash(coin.pos, PALETTE.COIN_GOLD, 1.0, 3.8, 0.18)
			prevPos = coin.pos
			if coin.part then pcall(function() coin.part:Destroy() end) end
		end
		table.clear(coins)

		local targetChar, targetHRP = findNearestTarget(c, prevPos, 130)
		local finalPos
		if targetHRP then
			finalPos = targetHRP.Position
		else
			local cam = Workspace.CurrentCamera
			finalPos = prevPos + (cam and cam.CFrame.LookVector or V(0, 0, -1)) * 80
		end

		local midLast = prevPos:Lerp(finalPos, 0.5)
		Core.fireDualBeams(prevPos, midLast, finalPos, colOuter, colInner, 0.42, 0.34, false, 0.34)
		Core.playSFX("PARRY", 1.15 + math.min(count, 4) * 0.10, 1.0)
		Core.spawnImpactFlash(finalPos, colOuter, 1.8, 8.2, 0.28)
		STATE.camShake = math.max(STATE.camShake, 0.62)
		STATE.fovKick = math.max(STATE.fovKick, 10)

		if targetChar then
			Core.triggerHitstop(0.08, colOuter)
			local scaledKB = {
				speed = RICOSHOT_KB.speed + (count - 1) * 14,
				up = RICOSHOT_KB.up + (count - 1) * 6,
				spin = RICOSHOT_KB.spin,
			}
			Core.applyF3XKnockback(targetChar, finalPos - prevPos, scaledKB)
			local label = isCounter and ("+COUNTER RICOSHOT x" .. count) or (isRedAuto and ("+RED RICOSHOT x" .. count) or ("+RICOSHOT x" .. count))
			Core.addStyleBonus(label, 220 + count * 90, colOuter)
		end
		return true
	end

	local function executeRevolverShot(STATE, c, hrp, inFP, wpn, isCharged)
		local aimOrigin, aimDir = getAimRay(c, hrp, inFP)
		local muzzle = getActiveMuzzlePos(STATE, hrp, wpn)

		-- 1. Checa interceptacao de Core Eject -> CORE NUKE!
		local corePos, hitCore = tryInterceptCore(STATE, c, aimOrigin, aimDir, PIERCER_RANGE)
		if hitCore then
			local mid = muzzle:Lerp(corePos, 0.5)
			Core.fireDualBeams(muzzle, mid, corePos, PALETTE.PIERCER_BLUE, PALETTE.BEAM_CORE, 0.34, 0.38, false, 0.28)
			return
		end

		-- 2. Checa moedas aereas para Ricoshot / Counter Ricoshot!
		if #STATE.custom.coins > 0 then
			local anyFlashed = false
			for _, cn in ipairs(STATE.custom.coins) do
				if cn.flashed then anyFlashed = true break end
			end
			if isCharged or wpn == "marksman" or anyFlashed then
				fireCoinChain(
					STATE, c, muzzle,
					anyFlashed and PALETTE.COIN_FLASH_RED or (isCharged and PALETTE.PIERCER_BLUE or PALETTE.MARKSMAN_GOLD),
					PALETTE.BEAM_CORE,
					anyFlashed,
					false
				)
				return
			end
		end

		-- 3. Disparo padrao / Piercer Carregado
		local maxR = (wpn == "piercer") and PIERCER_RANGE or MARKSMAN_RANGE
		local targetPos, targetChar = findAimTarget(c, aimOrigin, aimDir, maxR)
		local mid = muzzle:Lerp(targetPos, 0.5)

		if isCharged then
			Core.fireDualBeams(muzzle, mid, targetPos, PALETTE.PIERCER_BLUE, PALETTE.PIERCER_CORE, 0.40, 0.46, false, 0.30)
			Core.playSFX("SHATTER", 0.92, 1.0, "PARRY")
			Core.spawnFlash(muzzle, PALETTE.PIERCER_BLUE, 1.2, 4.6, 0.18)
			Core.spawnImpactFlash(targetPos, PALETTE.PIERCER_BLUE, 1.6, 7.2, 0.26)
			Core.spawnShockwaveRing(muzzle, aimDir, PALETTE.PIERCER_BLUE, 0.6, 3.8, 0.18)
			STATE.camShake = math.max(STATE.camShake, 0.54)
			STATE.fovKick = math.max(STATE.fovKick, 9)
			if targetChar then
				Core.triggerHitstop(0.06, PALETTE.PIERCER_BLUE)
				Core.addStyleBonus("+PIERCER BEAM", 240, PALETTE.PIERCER_BLUE)
				Core.applyF3XKnockback(targetChar, targetPos - muzzle, PIERCER_KB)
			end
		else
			local bCol = (wpn == "marksman") and PALETTE.MARKSMAN_GREEN or PALETTE.YELLOW_NEON
			Core.fireDualBeams(muzzle, mid, targetPos, bCol, PALETTE.BEAM_CORE, 0.18, 0.18, false, 0.16)
			Core.playSFX("SHATTER", 1.28, 0.85, "PARRY")
			Core.spawnFlash(muzzle, bCol, 0.65, 2.4, 0.12)
			Core.spawnImpactFlash(targetPos, bCol, 0.75, 3.2, 0.16)
			STATE.camShake = math.max(STATE.camShake, 0.22)
			STATE.fovKick = math.max(STATE.fovKick, 3.5)
			if targetChar then
				Core.applyF3XKnockback(targetChar, targetPos - muzzle, BURST_KB)
				Core.addStyleBonus((wpn == "marksman") and "+QUICKDRAW" or "+REVOLVER BURST", 90, bCol)
			end
		end
	end

	local function executeShotgunBlast(STATE, c, hrp, inFP)
		local aimOrigin, aimDir = getAimRay(c, hrp, inFP)
		local muzzle = getActiveMuzzlePos(STATE, hrp, "shotgun")
		local targetPos, targetChar = findAimTarget(c, aimOrigin, aimDir, SHOTGUN_RANGE)

		-- Dispara 2 feixes em leque representando a rajada de 12 chumbos
		local right = hrp.CFrame.RightVector
		local spreadL = targetPos - right * 2.6 + V(0, 0.5, 0)
		local spreadR = targetPos + right * 2.6 - V(0, 0.5, 0)
		Core.fireDualBeams(muzzle, spreadL, spreadR, PALETTE.SHOTGUN_ORANGE, PALETTE.YELLOW_NEON, 0.44, 0.26, false, 0.22)
		Core.playSFX("PUNCH", 0.72, 1.15, "PARRY")
		Core.spawnFlash(muzzle, PALETTE.SHOTGUN_ORANGE, 1.4, 5.2, 0.18)
		Core.spawnImpactFlash(targetPos, PALETTE.SHOTGUN_ORANGE, 1.5, 6.8, 0.24)
		Core.spawnShockwaveRing(muzzle, aimDir, PALETTE.SHOTGUN_ORANGE, 0.6, 4.4, 0.18)
		spawnShellCasing(STATE, C(muzzle) * angles(0, 0, 0), right * 0.9 + V(0, 0.3, 0), true)

		STATE.camShake = math.max(STATE.camShake, 0.62)
		STATE.fovKick = math.max(STATE.fovKick, 10)
		if targetChar then
			Core.triggerHitstop(0.05, PALETTE.SHOTGUN_ORANGE)
			Core.addStyleBonus("+BUCKSHOT", 220, PALETTE.SHOTGUN_ORANGE)
			Core.applyF3XKnockback(targetChar, targetPos - muzzle, SHOTGUN_KB)
		else
			for _, hit in ipairs(findNearestTargets(c, targetPos, 9.0)) do
				Core.addStyleBonus("+PELLET SPLASH", 150, PALETTE.SHOTGUN_ORANGE)
				Core.applyF3XKnockback(hit.char, hit.hrp.Position - muzzle, SHOTGUN_KB)
			end
		end
	end

	-------------------------------------------------------------------
	-- MODULO EXPORTADO PARA O CORE
	-------------------------------------------------------------------
	Core.start({
		id = "v2",
		name = "V2",
		config = {
			RENDER_NAME = "F3X_V2_Reanim",
			HUD_RENDER_NAME = "F3X_V2_3DHUD",
			SCALE = S,
			SOLE_DEPTH = V2_SOLE_DEPTH,

			-- Mobilidade agil e pesada de V2
			WALK_SPEED = 18,
			SPRINT_SPEED = 37,
			ENABLE_AIR_MOVEMENT = true,
			JUMP_POWER = 54,
			AIR_GRAVITY_CANCEL = 0.32,
			GLIDE_GRAVITY_CANCEL = 0.60,
			GLIDE_MAX_FALL = 18,
			AIR_STRAFE_ACCEL = 48,
			AIR_DRAG = 0.34,
			DASH_JUMP_MULT = 1.00,
			WALL_JUMP_ENABLED = true,
			MAX_WALL_JUMPS = 3,
			WALL_JUMP_UP = 58,
			WALL_JUMP_PUSH = 50,
			SLAM_SPEED = 118,
			SLAM_STORAGE_JUMP = 118,

			HUD_UNIT_HEADER = "V2 // CLAIR DE LUNE UNIT",
			HUD_WEAPON_TITLE = "PIERCER REVOLVER",
			HUD_WEAPON_COLOR = PALETTE.PIERCER_BLUE,
			HUD_ARM_COLOR = PALETTE.KB_RED,
			HUD_KEY_HINT = "[LMB] FIRE  [E] ALT / COINS / CORE  [F] KNUCKLE / WHIPLASH  [R] SWAP  [G] 1-4 / 4-4 / ENRAGE",
			BGM_URL = "https://raw.githubusercontent.com/thatonexploiter/ultrakill-f3x/main/audio/versus.mp3",
			BGM_FILE = "v2_versus.mp3",
			BGM_FALLBACK_ID = "rbxassetid://5937551870",
			BGM_VOLUME = 0.45,
			HUD_PIP_COLOR = PALETTE.PIERCER_BLUE,
			MOBILE_PRIMARY_LABEL = "ALT",
			MOBILE_PRIMARY_COLOR = PALETTE.PIERCER_BLUE,
			MOBILE_SECONDARY_LABEL = "ARM",
			MOBILE_SECONDARY_COLOR = PALETTE.KNUCKLE_BLAST,
			MOBILE_TERTIARY_LABEL = "SWAP",
			MOBILE_TERTIARY_COLOR = PALETTE.SHOTGUN_ORANGE,
		},

		initState = function()
			local STATE = Core.getState()
			local playLocal = createOptionalAudio(STATE)

			STATE.custom.playLocal = playLocal
			STATE.custom.lastStepNow = os.clock()
			STATE.custom.form = "ACT1" -- "ACT1" (Knuckleblaster) | "ACT2" (Whiplash) | "ENRAGED"
			STATE.custom.autoEnraged = false
			STATE.custom.enragedUntil = 0
			STATE.custom.weapon = "piercer"
			STATE.custom.swapAt = 0

			-- Estados de combate
			STATE.custom.fireAttack = { active = false, lastUsed = 0, startTime = 0, weapon = "piercer", isAlt = false, recoilPeak = 24 }
			STATE.custom.burst = { remaining = 0, nextAt = 0 }
			STATE.custom.knuckleAttack = { active = false, lastUsed = 0, startTime = 0, hitTriggered = false, blastTriggered = false }
			STATE.custom.whiplash = { active = false, reeling = false, lastUsed = 0, startTime = 0, anchorPos = V(0, 0, 0), targetChar = nil, spearPos = V(0, 0, 0) }
			STATE.custom.nailHeat = 0
			STATE.custom.overheatUntil = 0
			STATE.custom.lastNailFire = 0
			STATE.custom.wasSlamming = false

			-- Cores dinamicas e cache
			STATE.custom.wingColorKey = "GOLD"
			STATE.custom.eyeColorKey = "NORMAL"
			STATE.custom.lastColorSyncAt = 0
			STATE.custom.lastGunRoot = nil
			STATE.custom.lastLeftHandCF = nil

			-- Pools de FX locais
			STATE.custom.coins = {}
			STATE.custom.cores = {}
			STATE.custom.nails = {}
			STATE.custom.debris = {}
			STATE.custom.whipCable = nil
			STATE.custom.whipHead = nil
			STATE.custom.enrageRing = nil

			-- Desconecta listeners antigos caso recarregue
			if STATE.custom.lmbConn then pcall(function() STATE.custom.lmbConn:Disconnect() end) end
			if STATE.custom.keyConn then pcall(function() STATE.custom.keyConn:Disconnect() end) end
			if STATE.custom.diedConn then pcall(function() STATE.custom.diedConn:Disconnect() end) end

			local function cleanupAll()
				if STATE.custom.lmbConn then pcall(function() STATE.custom.lmbConn:Disconnect() end) STATE.custom.lmbConn = nil end
				if STATE.custom.keyConn then pcall(function() STATE.custom.keyConn:Disconnect() end) STATE.custom.keyConn = nil end
				if STATE.custom.diedConn then pcall(function() STATE.custom.diedConn:Disconnect() end) STATE.custom.diedConn = nil end
				if STATE.custom.audioCleanup then STATE.custom.audioCleanup() end
				local cam = Workspace.CurrentCamera
				local f1 = cam and cam:FindFirstChild(FX_FOLDER_NAME)
				if f1 then pcall(function() f1:Destroy() end) end
				local f2 = Workspace:FindFirstChild(FX_FOLDER_NAME)
				if f2 then pcall(function() f2:Destroy() end) end
				table.clear(STATE.custom.coins)
				table.clear(STATE.custom.cores)
				table.clear(STATE.custom.nails)
				table.clear(STATE.custom.debris)
				STATE.custom.whipCable = nil
				STATE.custom.whipHead = nil
				STATE.custom.enrageRing = nil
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

			local function triggerPrimaryLMB()
				if not isAliveState() or STATE.isSettingUp then return end
				local c = Core.getChar()
				local hrp = c and c:FindFirstChild("HumanoidRootPart")
				if not hrp then return end

				local fa = STATE.custom.fireAttack
				local wpn = STATE.custom.weapon
				local now = os.clock()
				local isEnr = (STATE.custom.form == "ENRAGED" or now < STATE.custom.enragedUntil)
				local cdMult = isEnr and 0.76 or 1.0
				local cd = (LMB_COOLDOWNS[wpn] or 0.45) * cdMult
				if (now - fa.lastUsed) < cd then return end

				local cam = Workspace.CurrentCamera
				local headReal = c:FindFirstChild("Head")
				local inFP = cam and headReal and ((cam.CFrame.Position - headReal.Position).Magnitude < Core.getConfig().FIRST_PERSON_HIDE_DIST) or false

				fa.active, fa.lastUsed, fa.startTime, fa.weapon, fa.isAlt = true, now, now, wpn, false

				if wpn == "piercer" then
					fa.recoilPeak = 20
					-- Rajada de 3 disparos iconica de V2!
					executeRevolverShot(STATE, c, hrp, inFP, "piercer", false)
					STATE.custom.burst.remaining = 2
					STATE.custom.burst.nextAt = now + (isEnr and 0.075 or 0.095)
				elseif wpn == "marksman" then
					fa.recoilPeak = 22
					executeRevolverShot(STATE, c, hrp, inFP, "marksman", false)
				elseif wpn == "shotgun" then
					fa.recoilPeak = 40
					executeShotgunBlast(STATE, c, hrp, inFP)
				elseif wpn == "nailgun" then
					fa.recoilPeak = 8
					local aimOrigin, aimDir = getAimRay(c, hrp, inFP)
					local muzzle = getActiveMuzzlePos(STATE, hrp, "nailgun")
					local isOH = (now < STATE.custom.overheatUntil)
					local spread = isOH and 0.045 or 0.06
					local dir = (aimDir + V((math.random() - 0.5) * spread, (math.random() - 0.5) * spread, (math.random() - 0.5) * spread)).Unit
					spawnNail(STATE, muzzle, dir, isOH)
					STATE.custom.lastNailFire = now
					STATE.custom.nailHeat = clamp(STATE.custom.nailHeat + (isOH and 0.02 or 0.08), 0, 1)
					Core.playSFX("PUNCH", isOH and 1.45 or 1.25, 0.45, "PARRY")
					Core.spawnFlash(muzzle, isOH and PALETTE.SHOTGUN_ORANGE or PALETTE.NAIL_AMBER, 0.45, 1.8, 0.08)
				end
			end
			STATE.custom.triggerPrimaryLMB = triggerPrimaryLMB

			local function setForm(nextForm, isAuto)
				if STATE.custom.form == nextForm then return end
				STATE.custom.form = nextForm
				local c = Core.getChar()
				local hrp = c and c:FindFirstChild("HumanoidRootPart")

				-- Cancela animacao de braco esquerdo em andamento
				STATE.custom.knuckleAttack.active = false
				STATE.custom.whiplash.active = false
				STATE.custom.whiplash.reeling = false

				if nextForm == "ENRAGED" then
					STATE.custom.enragedUntil = os.clock() + 999
					playLocal("ENRAGED", 1.0, 1.0)
					Core.playSFX("PARRY", 0.68, 1.0)
					Core.playSFX("SHATTER", 0.72, 1.0, "PARRY")
					Core.addStyleBonus(isAuto and "+V2 ENRAGED!" or "+CLAIR DE SOLEIL // ENRAGE", 320, PALETTE.RED_WING)
					STATE.camShake = math.max(STATE.camShake, 0.85)
					STATE.fovKick = math.max(STATE.fovKick, 12)
					if hrp then
						Core.spawnShockwaveRing(hrp.Position, V(0, 1, 0), PALETTE.RED_WING, 1.6, 16.0, 0.36)
						Core.spawnImpactFlash(hrp.Position, PALETTE.RED_WING, 1.6, 8.6, 0.28)
					end
				elseif nextForm == "ACT2" then
					STATE.custom.enragedUntil = 0
					playLocal("BOW", 1.05, 0.90)
					Core.playSFX("COIN_FLIP", 1.20, 0.95, "PARRY")
					Core.addStyleBonus("+4-4: WHIPLASH EQUIPPED", 180, PALETTE.WHIPLASH_TIP)
					if hrp then
						Core.spawnShockwaveRing(hrp.Position, V(0, 1, 0), PALETTE.WHIPLASH_TIP, 1.0, 10.5, 0.26)
					end
				else
					STATE.custom.enragedUntil = 0
					playLocal("BOW", 0.96, 0.90)
					Core.playSFX("COIN_FLIP", 0.92, 0.95, "PARRY")
					Core.addStyleBonus("+1-4: KNUCKLEBLASTER", 160, PALETTE.GOLD_WING)
					if hrp then
						Core.spawnShockwaveRing(hrp.Position, V(0, 1, 0), PALETTE.GOLD_WING, 1.0, 10.0, 0.26)
					end
				end
			end
			STATE.custom.setForm = setForm

			-- [LMB] Disparo primario direto da arma ativa
			STATE.custom.lmbConn = UserInputService.InputBegan:Connect(function(input, gp)
				if not isAliveState() or gp or UserInputService:GetFocusedTextBox() or GuiService.MenuIsOpen or STATE.isSettingUp then return end
				if input.UserInputType == Enum.UserInputType.MouseButton1 then
					triggerPrimaryLMB()
				end
			end)

			-- [G] Alterna Encontro / Braco: ACT1 (Knuckleblaster) -> ACT2 (Whiplash) -> ENRAGED
			STATE.custom.keyConn = UserInputService.InputBegan:Connect(function(input, gp)
				if not isAliveState() or gp or UserInputService:GetFocusedTextBox() or GuiService.MenuIsOpen or STATE.isSettingUp then return end
				if input.KeyCode == Enum.KeyCode.G then
					local cur = STATE.custom.form
					if cur == "ACT1" then
						setForm("ACT2", false)
					elseif cur == "ACT2" then
						setForm("ENRAGED", false)
					else
						setForm("ACT1", false)
					end
				end
			end)
		end,

		onSetupComplete = function()
			local STATE = Core.getState()
			if not (STATE and STATE.alive) then return end
			if STATE.custom.diedConn then
				pcall(function() STATE.custom.diedConn:Disconnect() end)
				STATE.custom.diedConn = nil
			end
			local c = Core.getChar()
			local hum = c and c:FindFirstChildOfClass("Humanoid")
			if hum then
				STATE.custom.diedConn = hum.Died:Connect(function()
					if STATE.custom.cleanupAll then STATE.custom.cleanupAll() end
				end)
			end
		end,

		onDash = function()
			local STATE = Core.getState()
			if not (STATE and STATE.alive) then return end
			local c = Core.getChar()
			local hrp = c and c:FindFirstChild("HumanoidRootPart")
			if not hrp then return end
			local col = (STATE.custom.form == "ENRAGED" or os.clock() < STATE.custom.enragedUntil) and PALETTE.RED_WING or PALETTE.GREEN_WING
			local dest = hrp.Position + STATE.dash.dir * 6.5
			Core.fireDualBeams(hrp.Position, hrp.Position:Lerp(dest, 0.5), dest, col, PALETTE.BEAM_CORE, 0.16, 0.08, false, 0.16)
		end,

		buildModel = function(_, _, _, _, torsoInitCF)
			local specs = {}
			local chestCF = torsoInitCF * C(0, V2_CHEST_OFFSET, 0)
			local abdomenCF = torsoInitCF * C(0, V2_ABDOMEN_OFFSET, 0)
			local pelvisCF = torsoInitCF * C(0, V2_PELVIS_OFFSET, 0)
			local headInitCF = chestCF * C(0, 1.06 * S, -0.05 * S)

			local function addV2(kind, list, parentCF, key)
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

			addV2("v2head", getV2HeadSpecs(), headInitCF)
			addV2("v2chest", getV2ChestSpecs(), chestCF, "chest")
			addV2("v2chest", getV2AbdomenSpecs(), abdomenCF, "abdomen")
			addV2("v2chest", getV2PelvisSpecs(), pelvisCF, "pelvis")
			addV2("v2core", getV2CoreSpecs(), chestCF)

			local shoulderL = chestCF * C(-V2_SHOULDER_X, V2_SHOULDER_Y, 0)
			local shoulderR = chestCF * C(V2_SHOULDER_X, V2_SHOULDER_Y, 0)
			local elbowL, elbowR = shoulderL * C(0, -V2_UPPER_ARM_LEN, 0), shoulderR * C(0, -V2_UPPER_ARM_LEN, 0)
			local wristL, wristR = elbowL * C(0, -V2_FOREARM_LEN, 0), elbowR * C(0, -V2_FOREARM_LEN, 0)

			-- Braco direito fixo
			addV2("v2rArm", getV2RightUpperArmSpecs(), shoulderR, "rUpperArm")
			addV2("v2rArm", getV2RightForearmSpecs(), elbowR, "rForearm")
			addV2("v2rArm", getV2RightHandSpecs(), wristR, "rHand")

			-- Braco esquerdo A: Knuckleblaster (1-4)
			addV2("v2kbArm", getKnuckleUpperArmSpecs(), shoulderL, "lUpperArm")
			addV2("v2kbArm", getKnuckleForearmSpecs(), elbowL, "lForearm")
			addV2("v2kbArm", getKnuckleHandSpecs(), wristL, "lHand")

			-- Braco esquerdo B: Whiplash (4-4, estacionado ate [G])
			addV2("v2wlArm", getWhiplashUpperArmSpecs(), PARK_CF, "lUpperArm")
			addV2("v2wlArm", getWhiplashForearmSpecs(), PARK_CF, "lForearm")
			addV2("v2wlArm", getWhiplashHandSpecs(), PARK_CF, "lHand")

			-- Pernas com espelhamento explicito (-1 esquerda, +1 direita)
			local hipL = pelvisCF * C(-V2_HIP_X, V2_HIP_Y, 0)
			local hipR = pelvisCF * C(V2_HIP_X, V2_HIP_Y, 0)
			local kneeL, kneeR = hipL * C(0, -V2_THIGH_LEN, 0), hipR * C(0, -V2_THIGH_LEN, 0)
			local ankleL, ankleR = kneeL * C(0, -V2_SHIN_LEN, 0), kneeR * C(0, -V2_SHIN_LEN, 0)

			addV2("v2leg", getV2ThighSpecs(-1), hipL, "lThigh")
			addV2("v2leg", getV2ThighSpecs(1),  hipR, "rThigh")
			addV2("v2leg", getV2ShinSpecs(-1),  kneeL, "lShin")
			addV2("v2leg", getV2ShinSpecs(1),   kneeR, "rShin")
			addV2("v2leg", getV2FootSpecs(),    ankleL, "lFoot")
			addV2("v2leg", getV2FootSpecs(),    ankleR, "rFoot")

			-- 8 asas dinamicas escalonadas em leque
			for _, side in ipairs({ -1, 1 }) do
				for wingIdx = 1, 4 do
					for _, wp in ipairs(getV2WingSpecsForSide(side, wingIdx)) do
						specs[#specs + 1] = {
							kind = "v2wing",
							side = side,
							wingIdx = wingIdx,
							tag = wp.tag,
							partType = wp.partType,
							relCF = wp.relCF,
							origCF = chestCF * wp.relCF,
							origSize = wp.size,
							origColor = wp.color,
							origMaterial = wp.mat,
							origTrans = 0,
							origReflectance = 0,
						}
					end
				end
			end

			-- Arsenal (4 armas esculpidas — Piercer equipado no inicio)
			addV2("v2piercer",  getPiercerGunSpecs(),  wristR * GUN_MOUNT_REL)
			addV2("v2marksman", getMarksmanGunSpecs(), PARK_CF)
			addV2("v2shotgun",  getShotgunSpecs(),     PARK_CF)
			addV2("v2nailgun",  getNailgunSpecs(),     PARK_CF)

			return specs
		end,

		-- [E] ALT FIRE: PIERCER BEAM / MARKSMAN 3 COINS / CORE EJECT / OVERHEAT BURST
		onPrimary = function()
			local STATE = Core.getState()
			if not (STATE and STATE.alive) or STATE.isSettingUp then return end
			local fa = STATE.custom.fireAttack
			local wpn = STATE.custom.weapon
			local now = os.clock()
			local isEnr = (STATE.custom.form == "ENRAGED" or now < STATE.custom.enragedUntil)
			local cdMult = isEnr and 0.74 or 1.0
			local cd = (ALT_COOLDOWNS[wpn] or 0.90) * cdMult
			if (now - fa.lastUsed) < cd then return end

			local c = Core.getChar()
			local hrp = c and c:FindFirstChild("HumanoidRootPart")
			if not hrp then return end

			local cam = Workspace.CurrentCamera
			local headReal = c:FindFirstChild("Head")
			local inFP = cam and headReal and ((cam.CFrame.Position - headReal.Position).Magnitude < Core.getConfig().FIRST_PERSON_HIDE_DIST) or false
			local aimOrigin, aimDir = getAimRay(c, hrp, inFP)
			local muzzle = getActiveMuzzlePos(STATE, hrp, wpn)

			fa.active, fa.lastUsed, fa.startTime, fa.weapon, fa.isAlt = true, now, now, wpn, true

			if wpn == "piercer" then
				fa.recoilPeak = 34
				executeRevolverShot(STATE, c, hrp, inFP, "piercer", true)
			elseif wpn == "marksman" then
				fa.recoilPeak = 18
				-- Arremessa 3 moedas em arco frontal para Ricoshot vermelho!
				local right = cam and cam.CFrame.RightVector or hrp.CFrame.RightVector
				for i = 1, 3 do
					local fan = (i - 2) * 3.8
					local startP = hrp.Position + V(0, 1.5 * S, 0) + aimDir * (1.8 * S) + right * (fan * 0.25)
					local vel = aimDir * (30 + i * 2.5) + right * fan + V(0, 26 + i * 3.2, 0)
					spawnCoin(STATE, startP, vel, i)
				end
				STATE.custom.playLocal("COIN", 1.0, 0.9)
				Core.playSFX("COIN_FLIP", 1.25, 1.0, "PARRY")
				Core.spawnFlash(hrp.Position + V(0, 1.6 * S, 0) + aimDir * 1.6, PALETTE.COIN_GOLD, 0.7, 2.8, 0.14)
				Core.addStyleBonus("+COIN TOSS x3", 120, PALETTE.COIN_GOLD)
			elseif wpn == "shotgun" then
				fa.recoilPeak = 36
				-- Ejecta o Nucleo (Core Eject Grenade)! Atire nele com revolver para CORE NUKE!
				local launchVel = aimDir * CORE_SPEED + V(0, 16, 0)
				spawnCoreProjectile(STATE, muzzle, launchVel)
				Core.playSFX("SHATTER", 0.96, 1.0, "PARRY")
				Core.spawnFlash(muzzle, PALETTE.SHOTGUN_ORANGE, 1.2, 4.4, 0.18)
				spawnShellCasing(STATE, C(muzzle), hrp.CFrame.RightVector * 0.9 + V(0, 0.4, 0), true)
				STATE.camShake = math.max(STATE.camShake, 0.45)
				STATE.fovKick = math.max(STATE.fovKick, 7)
			elseif wpn == "nailgun" then
				fa.recoilPeak = 18
				STATE.custom.overheatUntil = now + 2.2
				STATE.custom.nailHeat = 1.0
				-- Rajada imediata de 8 pregos superaquecidos em leque
				for i = 1, 8 do
					local dir = (aimDir + V((math.random() - 0.5) * 0.11, (math.random() - 0.5) * 0.09, (math.random() - 0.5) * 0.11)).Unit
					spawnNail(STATE, muzzle, dir, true)
				end
				Core.playSFX("SHATTER", 1.36, 0.95, "PARRY")
				Core.spawnFlash(muzzle, PALETTE.NAIL_OVERHEAT, 1.3, 5.0, 0.22)
				Core.addStyleBonus("+OVERHEAT BURST", 190, PALETTE.SHOTGUN_ORANGE)
				STATE.camShake = math.max(STATE.camShake, 0.48)
			end
		end,

		-- [F] BRACO ESQUERDO: KNUCKLEBLASTER (1-4 / ENRAGED) OU WHIPLASH (4-4)
		onSecondary = function()
			local STATE = Core.getState()
			if not (STATE and STATE.alive) or STATE.isSettingUp then return end
			local now = os.clock()
			local c = Core.getChar()
			local hrp = c and c:FindFirstChild("HumanoidRootPart")
			if not hrp then return end

			if STATE.custom.form == "ACT2" then
				-- WHIPLASH GRAPPLE HOOK!
				local wl = STATE.custom.whiplash
				if wl.active or (now - wl.lastUsed) < WHIPLASH_COOLDOWN then return end
				local cam = Workspace.CurrentCamera
				local headReal = c:FindFirstChild("Head")
				local inFP = cam and headReal and ((cam.CFrame.Position - headReal.Position).Magnitude < Core.getConfig().FIRST_PERSON_HIDE_DIST) or false
				local aimOrigin, aimDir = getAimRay(c, hrp, inFP)

				local tPos, tChar = findAimTarget(c, aimOrigin, aimDir, WHIPLASH_RANGE)
				wl.active = true
				wl.reeling = false
				wl.lastUsed = now
				wl.startTime = now
				wl.anchorPos = tPos
				wl.targetChar = tChar
				wl.spearPos = hrp.Position + aimDir * 2.0

				STATE.custom.playLocal("WHIPLASH", 1.0, 1.0)
				Core.playSFX("COIN_FLIP", 1.40, 1.0, "PARRY")
				Core.spawnFlash(hrp.Position + V(0, 0.6 * S, 0) + aimDir * 1.4, PALETTE.WHIPLASH_TIP, 0.7, 3.2, 0.16)
			else
				-- KNUCKLEBLASTER PUNCH + SHOCKWAVE!
				local ka = STATE.custom.knuckleAttack
				if ka.active or (now - ka.lastUsed) < KNUCKLE_COOLDOWN then return end
				ka.active, ka.lastUsed, ka.startTime = true, now, now
				ka.hitTriggered, ka.blastTriggered = false, false
			end
		end,

		-- [R] TROCA DE ARMA (PIERCER -> MARKSMAN -> SHOTGUN -> NAILGUN)
		onTertiary = function()
			local STATE = Core.getState()
			if not (STATE and STATE.alive) or STATE.isSettingUp then return end
			local curIdx = 1
			for i, name in ipairs(WEAPON_ORDER) do
				if name == STATE.custom.weapon then curIdx = i break end
			end
			local nextIdx = (curIdx % #WEAPON_ORDER) + 1
			STATE.custom.weapon = WEAPON_ORDER[nextIdx]
			STATE.custom.swapAt = os.clock()
			STATE.custom.burst.remaining = 0
			Core.playSFX("COIN_FLIP", 0.88 + nextIdx * 0.08, 0.85, "PARRY")
		end,

		stepCharacter = function(_, c, hrp, hum, _, ctx)
			local STATE = Core.getState()
			local CONFIG = Core.getConfig()
			local now = ctx.now
			local inFP = ctx.inFP
			local cam = ctx.cam
			local isAir = ctx.isAir
			local sinW, cosW = ctx.sinW, ctx.cosW

			local dtStep = clamp(now - (STATE.custom.lastStepNow or now), 1 / 240, 0.05)
			STATE.custom.lastStepNow = now

			-- Enrage automatico ao atingir <= 45% HP
			if hum and hum.MaxHealth > 0 and hum.Health > 0 then
				if (hum.Health / hum.MaxHealth) <= 0.45 and not STATE.custom.autoEnraged then
					STATE.custom.autoEnraged = true
					if STATE.custom.form ~= "ENRAGED" then
						STATE.custom.setForm("ENRAGED", true)
					end
				end
			end

			local isEnraged = (STATE.custom.form == "ENRAGED" or now < STATE.custom.enragedUntil)
			local useWhiplash = (STATE.custom.form == "ACT2")
			local useWeapon = STATE.custom.weapon
			local t = STATE.time
			local idleWeight = clamp(1 - STATE.walkBlend, 0, 1) * (1 - STATE.airBlend)
			local realSoleDepth = (STATE.rigType == "R15") and (hum.HipHeight + hrp.Size.Y * 0.5) or 3.0
			local groundOffsetY = V2_SOLE_DEPTH - realSoleDepth

			-- Resfriamento gradual da Nailgun
			if now >= STATE.custom.overheatUntil then
				STATE.custom.nailHeat = clamp(STATE.custom.nailHeat - dtStep * 0.36, 0, 1)
			end

			-- Disparo automatico de rajada (Piercer 3-round burst)
			local br = STATE.custom.burst
			if br.remaining > 0 and now >= br.nextAt and useWeapon == "piercer" then
				br.remaining -= 1
				br.nextAt = now + (isEnraged and 0.075 or 0.095)
				executeRevolverShot(STATE, c, hrp, inFP, "piercer", false)
			end

			-- Segurar LMB dispara a Overheat Nailgun em fluxo continuo
			if useWeapon == "nailgun" and not STATE.isSettingUp and not UserInputService:GetFocusedTextBox() and not GuiService.MenuIsOpen then
				local okHeld, held = pcall(UserInputService.IsMouseButtonPressed, UserInputService, Enum.UserInputType.MouseButton1)
				if okHeld and held and (now - STATE.custom.lastNailFire) >= (isEnraged and 0.065 or 0.085) then
					STATE.custom.triggerPrimaryLMB()
				end
			end

			-- Passo de FX locais (detritos, capsulas, pilares)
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
						local shrink = clamp(1 - k * 0.72, 0.14, 1)
						d.part.Size = V(d.baseSize.X, d.baseSize.Y * shrink, d.baseSize.Z * shrink)
						d.part.Transparency = lerp(d.baseTrans, 1, k * k)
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
								d.vel = V(d.vel.X * 0.52, -d.vel.Y * 0.34, d.vel.Z * 0.52)
								d.rotVel = d.rotVel * 0.48
							end
							d.rot = d.rot + d.rotVel * dtStep
							d.part.CFrame = C(d.pos) * angles(d.rot.X, d.rot.Y, d.rot.Z)
						end
					end
				end
			end

			-- Passo das Moedas Marksman (gravidade + Red Flash + auto Red Ricoshot!)
			local coins = STATE.custom.coins
			local autoRedReady = false
			for i = #coins, 1, -1 do
				local cn = coins[i]
				local age = now - cn.birth
				if age >= cn.life or not cn.part or not cn.part.Parent then
					if cn.part then pcall(function() cn.part:Destroy() end) end
					table.remove(coins, i)
				else
					cn.vel = cn.vel + V(0, -34 * dtStep, 0)
					cn.pos = cn.pos + cn.vel * dtStep
					cn.spin = (cn.spin + 680 * dtStep) % 360
					cn.part.CFrame = C(cn.pos) * angles(cn.spin, cn.spin * 0.4, 90)
					if not cn.flashed and now >= cn.redFlashAt then
						cn.flashed = true
						cn.part.Color = PALETTE.COIN_FLASH_RED
						Core.playSFX("COIN_FLIP", 1.65, 0.90, "PARRY")
						Core.spawnFlash(cn.pos, PALETTE.COIN_FLASH_RED, 0.55, 2.2, 0.14)
					end
					if now >= cn.autoFireAt then
						autoRedReady = true
					end
				end
			end
			if autoRedReady and #coins > 0 then
				local muzzle = getActiveMuzzlePos(STATE, hrp, useWeapon)
				fireCoinChain(STATE, c, muzzle, PALETTE.COIN_FLASH_RED, PALETTE.BEAM_CORE, false, true)
			end

			-- Passo dos Nucleos Core Eject
			local cores = STATE.custom.cores
			for i = #cores, 1, -1 do
				local cr = cores[i]
				local age = now - cr.birth
				if age >= cr.life or not cr.part or not cr.part.Parent then
					table.remove(cores, i)
					detonateCore(STATE, c, cr, false)
				else
					cr.vel = cr.vel + V(0, -50 * dtStep, 0)
					local nextPos = cr.pos + cr.vel * dtStep
					local hitWall = raycastSurface(cr.pos, nextPos - cr.pos)
					local nearTarg = findNearestTargets(c, nextPos, 4.0)
					if hitWall or #nearTarg > 0 then
						cr.pos = hitWall and hitWall.Position or nearTarg[1].hrp.Position
						table.remove(cores, i)
						detonateCore(STATE, c, cr, false)
					else
						cr.pos = nextPos
						cr.spin = (cr.spin + 540 * dtStep) % 360
						cr.part.CFrame = C(cr.pos)
						cr.ring.CFrame = C(cr.pos) * angles(cr.spin, cr.spin * 0.7, 0)
					end
				end
			end

			-- Passo dos Pregos (Overheat Nailgun)
			local nails = STATE.custom.nails
			for i = #nails, 1, -1 do
				local nl = nails[i]
				local age = now - nl.birth
				if age >= nl.life or not nl.part or not nl.part.Parent then
					if nl.part then pcall(function() nl.part:Destroy() end) end
					table.remove(nails, i)
				else
					local stepVec = nl.vel * dtStep
					local hitWall = raycastSurface(nl.pos, stepVec)
					local hitTargs = findNearestTargets(c, nl.pos + stepVec * 0.5, 3.0)
					if #hitTargs > 0 then
						local targ = hitTargs[1]
						Core.spawnFlash(targ.hrp.Position, nl.overheat and PALETTE.SHOTGUN_ORANGE or PALETTE.NAIL_AMBER, 0.35, 1.4, 0.08)
						Core.applyF3XKnockback(targ.char, nl.vel, nl.overheat and OVERHEAT_KB or NAIL_KB)
						if nl.overheat then
							Core.addStyleBonus("+NAIL BURN", 45, PALETTE.SHOTGUN_ORANGE)
						end
						pcall(function() nl.part:Destroy() end)
						table.remove(nails, i)
					elseif hitWall then
						Core.spawnFlash(hitWall.Position, PALETTE.YELLOW_NEON, 0.25, 1.0, 0.07)
						pcall(function() nl.part:Destroy() end)
						table.remove(nails, i)
					else
						nl.pos = nl.pos + stepVec
						nl.part.CFrame = C(nl.pos, nl.pos + nl.vel)
					end
				end
			end

			-- Halo giratorio de ENRAGE sobre a cabeca (fiel ao ULTRAKILL!)
			if isEnraged then
				if not STATE.custom.enrageRing or not STATE.custom.enrageRing.Parent then
					STATE.custom.enrageRing = makeFXPart(getFXFolder(), V(0.10 * S, 2.55 * S, 2.55 * S), PALETTE.RED_WING, Enum.Material.Neon, 0.42, "Cylinder")
				end
				local ringPos = hrp.Position + V(0, 2.4 * S, 0)
				STATE.custom.enrageRing.CFrame = C(ringPos) * angles(90 + math.sin(t * 6) * 8, t * 180, 0)
			elseif STATE.custom.enrageRing then
				pcall(function() STATE.custom.enrageRing:Destroy() end)
				STATE.custom.enrageRing = nil
			end

			-- Calculo de postura e orientacao de camera
			local camPitch, camYawLocal = 0, 0
			if CONFIG.ENABLE_HEAD_AIM_TRACKING and cam then
				local camLocalLook = hrp.CFrame:VectorToObjectSpace(cam.CFrame.LookVector)
				camPitch = clamp(math.asin(clamp(camLocalLook.Y, -0.85, 0.85)) * 180 / math.pi, -45, 55)
				camYawLocal = clamp(math.atan2(-camLocalLook.X, -camLocalLook.Z) * 180 / math.pi, -35, 35)
			end

			local torsoY = groundOffsetY
				+ math.sin(t * (isEnraged and 4.0 or 2.5)) * 0.05 * idleWeight
				+ math.abs(sinW) * 0.16 * STATE.walkBlend * (1 + STATE.sprintBlend * 0.4)
				- STATE.landRecover * 0.30
			local idleYaw = 14 * idleWeight
			local walkTwist = cosW * (6 + STATE.sprintBlend * 7) * STATE.walkBlend
			local torsoPitch = -STATE.localFwd * (8 + STATE.sprintBlend * 11) + (STATE.landRecover * -12) + STATE.airBlend * clamp(-STATE.vertVel * 0.35, -14, 16)
			local torsoRoll = -STATE.localStrafe * 9 - STATE.turnRate * 1.4

			if STATE.slide.active and not isAir then
				torsoY -= 1.50
				torsoPitch = 38
			elseif STATE.slam.active and isAir then
				torsoPitch = -24
				torsoRoll = 0
			elseif STATE.isGliding and isAir then
				torsoPitch -= 8
			end

			local dashTilt, dashRoll = 0, 0
			if STATE.dash.active then
				local dEl = now - STATE.dash.startTime
				if dEl < CONFIG.DASH_DURATION then
					local envD = math.sin((dEl / CONFIG.DASH_DURATION) * math.pi)
					dashTilt, dashRoll = STATE.dash.localDir.Z * 26 * envD, -STATE.dash.localDir.X * 26 * envD
					torsoY -= 0.22 * envD
				end
			end

			-- Impacto de Slam com cratera e detritos reais!
			if STATE.custom.wasSlamming and not STATE.slam.active and not isAir then
				local impactPos = hrp.Position - V(0, 2.2, 0)
				Core.playSFX("PARRY", 0.72, 1.0)
				Core.playSFX("SHATTER", 0.76, 1.0, "PARRY")
				Core.spawnShockwaveRing(impactPos, V(0, 1, 0), PALETTE.RED_WING, 1.6, 16.5, 0.34)
				Core.spawnImpactFlash(impactPos, PALETTE.RED_WING, 1.6, 8.2, 0.26)
				spawnCraterDebris(STATE, hrp.Position, 4.8, 10, PALETTE.RED_WING)
				Core.addStyleBonus("+SLAM SHOCKWAVE", 190, PALETTE.RED_WING)
				STATE.camShake = math.max(STATE.camShake, 0.88)
				STATE.fovKick = math.max(STATE.fovKick, 12)
				for _, hit in ipairs(findNearestTargets(c, hrp.Position, 15.0)) do
					Core.applyF3XKnockback(hit.char, hit.hrp.Position - hrp.Position, SLAM_KB)
				end
			end
			STATE.custom.wasSlamming = STATE.slam.active

			local headRX = math.sin(t * 2.5 - 0.6) * 2.5 * idleWeight + camPitch * 0.68 - torsoPitch * 0.5
			local headRY = math.sin(t * 0.9) * 6.0 * idleWeight + camYawLocal * 0.65 - idleYaw * 0.5
			local headRZ = -torsoRoll * 0.4

			local lHipRX = (12 * idleWeight) + (sinW * (34 + STATE.sprintBlend * 22) * STATE.walkBlend * clamp(STATE.localFwd, -1, 1.4))
			local rHipRX = (-14 * idleWeight) - (sinW * (34 + STATE.sprintBlend * 22) * STATE.walkBlend * clamp(STATE.localFwd, -1, 1.4))
			local lHipRZ = (-5 * idleWeight) + (sinW * 24 * STATE.walkBlend * STATE.localStrafe)
			local rHipRZ = (5 * idleWeight) - (sinW * 24 * STATE.walkBlend * STATE.localStrafe)
			local lHipRY, rHipRY = 8 * idleWeight, -8 * idleWeight

			local lKneeRX = -8 - math.max(0, sinW) * (36 + STATE.sprintBlend * 20) * STATE.walkBlend
			local rKneeRX = -8 - math.max(0, -sinW) * (36 + STATE.sprintBlend * 20) * STATE.walkBlend
			local lAnkleRX = 4 + (sinW * 14 * STATE.walkBlend)
			local rAnkleRX = 4 - (sinW * 14 * STATE.walkBlend)

			if STATE.slide.active and not isAir then
				lHipRX, rHipRX = 64, -18
				lHipRZ, rHipRZ = -8, 12
				lKneeRX, rKneeRX = -18, -74
				lAnkleRX, rAnkleRX = -24, 18
			elseif STATE.airBlend > 0.01 then
				if STATE.slam.active then
					lHipRX, rHipRX = lerp(lHipRX, 64, STATE.airBlend), lerp(rHipRX, 70, STATE.airBlend)
					lHipRZ, rHipRZ = lerp(lHipRZ, -6, STATE.airBlend), lerp(rHipRZ, 6, STATE.airBlend)
					lKneeRX, rKneeRX = lerp(lKneeRX, -98, STATE.airBlend), lerp(rKneeRX, -106, STATE.airBlend)
					lAnkleRX, rAnkleRX = lerp(lAnkleRX, 28, STATE.airBlend), lerp(rAnkleRX, 28, STATE.airBlend)
				elseif STATE.isGliding then
					lHipRX, rHipRX = lerp(lHipRX, 16, STATE.airBlend), lerp(rHipRX, 26, STATE.airBlend)
					lHipRZ, rHipRZ = lerp(lHipRZ, -10, STATE.airBlend), lerp(rHipRZ, 10, STATE.airBlend)
					lKneeRX, rKneeRX = lerp(lKneeRX, -26, STATE.airBlend), lerp(rKneeRX, -44, STATE.airBlend)
					lAnkleRX, rAnkleRX = lerp(lAnkleRX, 22, STATE.airBlend), lerp(rAnkleRX, 22, STATE.airBlend)
				else
					local riseT = clamp((STATE.vertVel + 16) / 40, 0, 1)
					lHipRX = lerp(lHipRX, lerp(22, 42, riseT), STATE.airBlend)
					rHipRX = lerp(rHipRX, lerp(-16, -28, riseT), STATE.airBlend)
					lHipRZ, rHipRZ = lerp(lHipRZ, -8, STATE.airBlend), lerp(rHipRZ, 8, STATE.airBlend)
					lKneeRX = lerp(lKneeRX, lerp(-32, -74, riseT), STATE.airBlend)
					rKneeRX = lerp(rKneeRX, lerp(-20, -48, riseT), STATE.airBlend)
					lAnkleRX, rAnkleRX = lerp(lAnkleRX, 24, STATE.airBlend), lerp(rAnkleRX, 18, STATE.airBlend)
				end
			end

			local lArmRX = (-14 + math.sin(t * 2.5 + 0.5) * 3.5) * idleWeight - (sinW * (26 + STATE.sprintBlend * 24) * STATE.walkBlend)
			local lArmRY = 10 * idleWeight
			local lArmRZ = (-11 - math.sin(t * 1.8) * 1.5) * idleWeight - STATE.airBlend * 28

			local rArmRX = (78 + math.sin(t * 2.5) * 2.5) * idleWeight + (38 + cosW * 8) * STATE.walkBlend + (STATE.sprintBlend * 14) + camPitch * 0.72
			local rArmRY = (-10 * idleWeight) + camYawLocal * 0.35
			local rArmRZ = 6 * idleWeight + STATE.airBlend * 14
			local lElbowRX, rElbowRX = 26, 14
			local lWristRX, lWristRY, lWristRZ = 0, 0, 0
			local rWristRX, rWristRY, rWristRZ = 0, 0, 0
			local torsoYawMod = 0

			if STATE.isGliding and isAir then
				lArmRX, lArmRZ, lElbowRX = -16, -42, 16
			elseif STATE.slam.active and isAir then
				lArmRX, lArmRZ, lElbowRX = 48, -12, 64
				rArmRX, rElbowRX = 54 + camPitch * 0.4, 58
			end

			-- Animacao do KNUCKLEBLASTER (+ ejecao de cartuchos + onda de choque)
			local ka = STATE.custom.knuckleAttack
			if ka.active then
				local el = now - ka.startTime
				if el < 0.12 then
					local k = easeOutQuad(el / 0.12)
					lArmRX, lArmRY, lArmRZ = lerp(lArmRX, -48, k), lerp(lArmRY, 28, k), lerp(lArmRZ, -24, k)
					torsoYawMod -= 28 * k
				elseif el < 0.32 then
					local k = easeOutBack((el - 0.12) / 0.14)
					lArmRX, lArmRY, lArmRZ = lerp(-48, 98, k), lerp(28, -14, k), lerp(-24, 6, k)
					lElbowRX = lerp(lElbowRX, 4, k)
					lWristRX = lerp(lWristRX, 8, k)
					rArmRX = lerp(rArmRX, 18, k)
					torsoYawMod += 38 * k
					torsoPitch -= 16 * k

					if not ka.hitTriggered and el >= 0.15 then
						ka.hitTriggered = true
						local fistWorld = (hrp.CFrame * C(-1.0 * S, 0.5 * S, -2.7 * S)).Position
						local hits = findNearestTargets(c, fistWorld, KNUCKLE_RANGE)
						local blastOrigin = STATE.custom.lastLeftHandCF and (STATE.custom.lastLeftHandCF * KB_BARREL_LOCAL).Position or fistWorld
						Core.spawnImpactFlash(blastOrigin, PALETTE.KNUCKLE_BLAST, 1.5, 8.2, 0.28)
						Core.spawnShockwaveRing(blastOrigin, hrp.CFrame.LookVector, PALETTE.KNUCKLE_BLAST, 1.2, 11.5, 0.30)
						-- Ejeta 2 cartuchos vermelhos do antebraco!
						local ejectDir = (-hrp.CFrame.RightVector * 0.85 + hrp.CFrame.UpVector * 0.55).Unit
						spawnShellCasing(STATE, C(blastOrigin), ejectDir, true)
						spawnShellCasing(STATE, C(blastOrigin + V(0, 0.2, 0)), ejectDir + V(0, 0.2, 0), true)

						if #hits > 0 then
							STATE.custom.enragedUntil = math.max(STATE.custom.enragedUntil, now + 4.5)
							Core.playSFX("PARRY", 0.78, 1.15)
							Core.triggerHitstop(0.12, PALETTE.KNUCKLE_BLAST)
							Core.addStyleBonus("+KNUCKLEBLASTER", 300, PALETTE.KNUCKLE_BLAST)
							if not isAir then spawnCraterDebris(STATE, fistWorld, 3.8, 7, PALETTE.KNUCKLE_BLAST) end
							for i, h in ipairs(hits) do
								Core.applyF3XKnockback(h.char, h.hrp.Position - hrp.Position, (i == 1) and KNUCKLE_DIR_KB or KNUCKLE_AOE_KB)
							end
						else
							Core.playSFX("PUNCH", 0.76, 1.10, "PARRY")
						end
					end
				elseif el < 0.58 then
					local k = easeOutQuad((el - 0.32) / 0.26)
					lArmRX, lArmRY, lArmRZ = lerp(98, lArmRX, k), lerp(-14, lArmRY, k), lerp(6, lArmRZ, k)
					torsoYawMod += 38 * (1 - k)
					if not ka.blastTriggered and el >= 0.38 then
						ka.blastTriggered = true
						Core.playSFX("SHATTER", 0.88, 0.70, "COIN_FLIP")
					end
				else
					ka.active = false
				end
			end

			-- Animacao e fisica do WHIPLASH GRAPPLE
			local wl = STATE.custom.whiplash
			local hideWhipTipInHand = false
			if wl.active then
				hideWhipTipInHand = true
				local el = now - wl.startTime
				lArmRX, lElbowRX, lWristRX = 92 + camPitch * 0.65, 6, -6
				torsoPitch -= 10
				local palmCF = STATE.custom.lastLeftHandCF or (hrp.CFrame * C(-1.0, 0.5, -1.6))
				local palmPos = (palmCF * WL_PALM_LOCAL).Position
				local tHRP = wl.targetChar and Core.getTargetRoot(wl.targetChar)
				local destPos = tHRP and tHRP.Position or wl.anchorPos

				if not wl.reeling then
					local k = clamp(el / 0.14, 0, 1)
					wl.spearPos = palmPos:Lerp(destPos, k)
					if k >= 1 then
						wl.reeling = true
						Core.playSFX("PARRY", 1.28, 0.90)
						Core.spawnFlash(destPos, PALETTE.WHIPLASH_TIP, 0.9, 3.6, 0.16)
						if wl.targetChar then
							Core.addStyleBonus("+WHIPLASHED", 190, PALETTE.WHIPLASH_TIP)
						end
					end
				else
					wl.spearPos = destPos
					local toDest = destPos - hrp.Position
					if toDest.Magnitude <= 6.8 or el >= 0.85 then
						wl.active = false
						wl.reeling = false
						hrp.AssemblyLinearVelocity = hrp.AssemblyLinearVelocity * 0.4 + V(0, 18, 0)
					else
						hrp.AssemblyLinearVelocity = toDest.Unit * 98
					end
				end

				-- Cabo verde esticado + ponteira de lanca em FX local
				if not STATE.custom.whipCable or not STATE.custom.whipCable.Parent then
					STATE.custom.whipCable = makeFXPart(getFXFolder(), V(0.10 * S, 0.10 * S, 1), PALETTE.WHIPLASH_TIP, Enum.Material.Neon, 0.10, "Normal")
					STATE.custom.whipHead = makeFXPart(getFXFolder(), V(0.24 * S, 0.24 * S, 0.85 * S), PALETTE.WHIPLASH_TIP, Enum.Material.Neon, 0.00, "Normal")
				end
				local delta = wl.spearPos - palmPos
				local dist = math.max(0.2, delta.Magnitude)
				STATE.custom.whipCable.Size = V(0.09 * S, 0.09 * S, dist)
				STATE.custom.whipCable.CFrame = C(palmPos:Lerp(wl.spearPos, 0.5), wl.spearPos)
				STATE.custom.whipHead.CFrame = C(wl.spearPos, wl.spearPos + delta.Unit)
			elseif STATE.custom.whipCable then
				pcall(function() STATE.custom.whipCable:Destroy() end)
				pcall(function() STATE.custom.whipHead:Destroy() end)
				STATE.custom.whipCable = nil
				STATE.custom.whipHead = nil
			end

			-- Recuo de disparo & spin de troca de arma [R]
			local fa = STATE.custom.fireAttack
			local fpRecoil = 0
			if fa.active then
				local el = now - fa.startTime
				local totalDur = (fa.weapon == "shotgun") and 0.34 or (fa.weapon == "nailgun" and 0.12 or 0.24)
				if el < totalDur then
					local k = el / totalDur
					local peak = fa.recoilPeak or 24
					local rec = (k < 0.32) and (peak * easeOutQuad(k / 0.32)) or (peak * (1 - easeOutQuad((k - 0.32) / 0.68)))
					rArmRX = 90 + camPitch * 0.68 + rec
					rElbowRX = 12 + rec * 0.35
					fpRecoil = rec
				else
					fa.active = false
				end
			end

			local swapSpin = 0
			local swapAge = now - STATE.custom.swapAt
			if swapAge < 0.22 then
				swapSpin = (1 - easeOutQuad(swapAge / 0.22)) * 360
			end

			-- Hierarquia de CFrames em 3a pessoa
			local torsoCF = hrp.CFrame * C(0, torsoY, 0) * angles(torsoPitch + dashTilt, idleYaw + walkTwist + torsoYawMod, torsoRoll + dashRoll)
			local chestCF = torsoCF * C(0, V2_CHEST_OFFSET, 0)
			local abdomenCF = torsoCF * C(0, V2_ABDOMEN_OFFSET, 0) * angles(torsoPitch * 0.3, -walkTwist * 0.35, torsoRoll * 0.25)
			local pelvisCF = torsoCF * C(0, V2_PELVIS_OFFSET, 0) * angles(-torsoPitch * 0.18, 0, -torsoRoll * 0.35)

			local shoulderLCF = chestCF * C(-V2_SHOULDER_X, V2_SHOULDER_Y, 0) * angles(lArmRX, lArmRY, lArmRZ)
			local shoulderRCF = chestCF * C(V2_SHOULDER_X, V2_SHOULDER_Y, 0) * angles(rArmRX, rArmRY, rArmRZ)
			local elbowLCF = shoulderLCF * C(0, -V2_UPPER_ARM_LEN, 0) * angles(lElbowRX, 0, 0)
			local elbowRCF = shoulderRCF * C(0, -V2_UPPER_ARM_LEN, 0) * angles(rElbowRX, 0, 0)
			local wristLCF = elbowLCF * C(0, -V2_FOREARM_LEN, 0) * angles(lWristRX, lWristRY, lWristRZ)
			local wristRCF = elbowRCF * C(0, -V2_FOREARM_LEN, 0) * angles(rWristRX, rWristRY, rWristRZ)

			local hipLCF = pelvisCF * C(-V2_HIP_X, V2_HIP_Y, 0) * angles(lHipRX, lHipRY, lHipRZ)
			local hipRCF = pelvisCF * C(V2_HIP_X, V2_HIP_Y, 0) * angles(rHipRX, rHipRY, rHipRZ)
			local kneeLCF = hipLCF * C(0, -V2_THIGH_LEN, 0) * angles(lKneeRX, 0, 0)
			local kneeRCF = hipRCF * C(0, -V2_THIGH_LEN, 0) * angles(rKneeRX, 0, 0)
			local ankleLCF = kneeLCF * C(0, -V2_SHIN_LEN, 0) * angles(lAnkleRX, 0, 0)
			local ankleRCF = kneeRCF * C(0, -V2_SHIN_LEN, 0) * angles(rAnkleRX, 0, 0)

			-- VIEWMODEL DE 1a PESSOA CORRIGIDO (cano alinhado reto no centro da tela!)
			if inFP and cam and STATE.fpArms then
				local bobX = cosW * 0.03 * STATE.walkBlend
				local bobY = math.abs(sinW) * 0.04 * STATE.walkBlend

				-- Punho direito fixo no canto inferior direito apontando exatamente para -Z da camera
				local rGoalWrist = cam.CFrame * C(0.68 + bobX, -0.58 - bobY + fpRecoil * 0.004, -1.28 + fpRecoil * 0.008)
				wristRCF = rGoalWrist * angles(88 + fpRecoil * 0.85, 0, 0)
				elbowRCF = wristRCF * C(0, V2_FOREARM_LEN, 0) * angles(-24, 0, 0)
				shoulderRCF = elbowRCF * C(0, V2_UPPER_ARM_LEN, 0) * angles(-10, 0, 0)

				-- Braco esquerdo: estendido reto para frente no Knuckleblaster / Whiplash!
				local punchK = 0
				if ka.active then
					local el = now - ka.startTime
					if el < 0.12 then
						punchK = -0.55 * easeOutQuad(el / 0.12)
					elseif el < 0.32 then
						punchK = lerp(-0.55, 1.0, easeOutBack((el - 0.12) / 0.14))
					else
						punchK = 1.0 * (1 - clamp((el - 0.32) / 0.24, 0, 1))
					end
				elseif wl.active then
					punchK = 0.85
				end
				local lGoalWrist = cam.CFrame * C(
					lerp(-0.78, -0.20, math.max(0, punchK)) - bobX,
					lerp(-0.74, -0.24, math.max(0, punchK)) - bobY,
					lerp(-1.12, -2.05, punchK)
				)
				wristLCF = lGoalWrist * angles(90, 0, 0)
				elbowLCF = wristLCF * C(0, V2_FOREARM_LEN, 0) * angles(lerp(-32, -4, math.max(0, punchK)), 0, 0)
				shoulderLCF = elbowLCF * C(0, V2_UPPER_ARM_LEN, 0) * angles(-8, 0, 0)
			end

			STATE.custom.lastLeftHandCF = wristLCF

			local J = {
				lUpperArm = shoulderLCF, rUpperArm = shoulderRCF,
				lForearm = elbowLCF, rForearm = elbowRCF,
				lHand = wristLCF, rHand = wristRCF,
				lThigh = hipLCF, rThigh = hipRCF,
				lShin = kneeLCF, rShin = kneeRCF,
				lFoot = ankleLCF, rFoot = ankleRCF,
			}

			local headCF = chestCF * C(0, 1.06 * S, -0.05 * S) * angles(headRX, headRY, headRZ)
			local cfs = {
				chest = chestCF, abdomen = abdomenCF, pelvis = pelvisCF,
				["Torso"] = torsoCF,
				["Head"] = headCF,
				["Left Arm"] = wristLCF,
				["Right Arm"] = wristRCF,
				["Left Leg"] = ankleLCF,
				["Right Leg"] = ankleRCF,
			}

			local B = STATE.buckets
			local fpBodyHide = inFP and 1 or 0
			local armHide = (inFP and not STATE.fpArms) and 1 or 0

			-- Aplica cabeca, corpo, core
			for _, hp in ipairs(B.v2head or {}) do
				if hp.part and hp.part.Parent then
					hp.targetCF = headCF * hp.relCF
					hp.part.CFrame = hp.targetCF
					hp.part.LocalTransparencyModifier = fpBodyHide
				end
			end
			for _, cp in ipairs(B.v2chest or {}) do
				if cp.part and cp.part.Parent and cfs[cp.key] then
					cp.targetCF = cfs[cp.key] * cp.relCF
					cp.part.CFrame = cp.targetCF
					cp.part.LocalTransparencyModifier = fpBodyHide
				end
			end
			for _, cp in ipairs(B.v2core or {}) do
				if cp.part and cp.part.Parent then
					cp.targetCF = chestCF * cp.relCF
					cp.part.CFrame = cp.targetCF
					cp.part.LocalTransparencyModifier = fpBodyHide
				end
			end

			-- Braco direito + pernas
			for _, rp in ipairs(B.v2rArm or {}) do
				if rp.part and rp.part.Parent and J[rp.key] then
					rp.targetCF = J[rp.key] * rp.relCF
					rp.part.CFrame = rp.targetCF
					rp.part.LocalTransparencyModifier = armHide
				end
			end
			for _, lp in ipairs(B.v2leg or {}) do
				if lp.part and lp.part.Parent and J[lp.key] then
					lp.targetCF = J[lp.key] * lp.relCF
					lp.part.CFrame = lp.targetCF
					lp.part.LocalTransparencyModifier = fpBodyHide
				end
			end

			-- Alterna braco esquerdo: Knuckleblaster (ACT1 / ENRAGED) vs Whiplash (ACT2)
			for _, kp in ipairs(B.v2kbArm or {}) do
				if kp.part and kp.part.Parent and J[kp.key] then
					if useWhiplash then
						kp.targetCF = PARK_CF
						kp.part.CFrame = PARK_CF
					else
						kp.targetCF = J[kp.key] * kp.relCF
						kp.part.CFrame = kp.targetCF
						kp.part.LocalTransparencyModifier = armHide
					end
				end
			end
			for _, wp in ipairs(B.v2wlArm or {}) do
				if wp.part and wp.part.Parent and J[wp.key] then
					if not useWhiplash or (hideWhipTipInHand and wp.tag == "whiplashTip") then
						wp.targetCF = PARK_CF
						wp.part.CFrame = PARK_CF
					else
						wp.targetCF = J[wp.key] * wp.relCF
						wp.part.CFrame = wp.targetCF
						wp.part.LocalTransparencyModifier = armHide
					end
				end
			end

			-- Armas (apenas a ativa sai de PARK_CF)
			local gunRoot = wristRCF * GUN_MOUNT_REL * angles(swapSpin, 0, 0)
			STATE.custom.lastGunRoot = wristRCF * GUN_MOUNT_REL

			local weaponBuckets = {
				piercer  = B.v2piercer,
				marksman = B.v2marksman,
				shotgun  = B.v2shotgun,
				nailgun  = B.v2nailgun,
			}
			for wName, list in pairs(weaponBuckets) do
				local active = (wName == useWeapon)
				for _, gp in ipairs(list or {}) do
					if gp.part and gp.part.Parent then
						if active then
							gp.targetCF = gunRoot * gp.relCF
							gp.part.CFrame = gp.targetCF
							gp.part.LocalTransparencyModifier = armHide
						else
							gp.targetCF = PARK_CF
							gp.part.CFrame = PARK_CF
						end
					end
				end
			end

			-- Cor dinamica das asas + olho/core no Enrage + calor da Nailgun
			local wantedKey, wantedCol = "GOLD", PALETTE.GOLD_WING
			if isEnraged or (STATE.slam.active and isAir) or ka.active then
				wantedKey, wantedCol = "RED", PALETTE.RED_WING
			elseif STATE.dash.active or STATE.slide.active or STATE.isGliding or isAir or wl.active then
				wantedKey, wantedCol = "GREEN", PALETTE.GREEN_WING
			elseif math.abs(STATE.localStrafe) > 0.45 then
				wantedKey, wantedCol = "BLUE", PALETTE.BLUE_WING
			end
			local wantedEyeKey = isEnraged and "ENRAGE" or "NORMAL"

			if (wantedKey ~= STATE.custom.wingColorKey or wantedEyeKey ~= STATE.custom.eyeColorKey) and (now - STATE.custom.lastColorSyncAt) >= 0.14 then
				STATE.custom.wingColorKey = wantedKey
				STATE.custom.eyeColorKey = wantedEyeKey
				STATE.custom.lastColorSyncAt = now
				local colorBatch = {}
				for _, wp in ipairs(B.v2wing or {}) do
					if wp.tag == "wingNeon" and wp.part and wp.part.Parent then
						wp.part.Color = wantedCol
						colorBatch[#colorBatch + 1] = { Part = wp.part, Color = wantedCol, UnionColoring = true }
					end
				end
				local coreCol = isEnraged and PALETTE.ENRAGED_EYE or PALETTE.YELLOW_NEON
				for _, bucketName in ipairs({ "v2head", "v2chest", "v2core" }) do
					for _, e in ipairs(B[bucketName] or {}) do
						if (e.tag == "v2eye" or e.tag == "v2coreGlow") and e.part and e.part.Parent then
							e.part.Color = coreCol
							colorBatch[#colorBatch + 1] = { Part = e.part, Color = coreCol, UnionColoring = true }
						end
					end
				end
				if #colorBatch > 0 then chunkSyncColors(colorBatch) end
			end

			-- Atualizacao visual local de calor na Nailgun (sem spamar rede)
			local heatCol = PALETTE.NAIL_AMBER:Lerp(PALETTE.NAIL_OVERHEAT, STATE.custom.nailHeat)
			for _, gp in ipairs(B.v2nailgun or {}) do
				if gp.tag == "nailHeat" and gp.part and gp.part.Parent then
					gp.part.Color = heatCol
				end
			end

			-- Animacao das 8 asas em leque
			local baseFan = { 56, 26, -6, -38 }
			local glideFlare = (STATE.isGliding and isAir) and 28 or 0
			local slamFold = (STATE.slam.active and isAir) and -20 or 0
			local flare = STATE.sprintBlend * 16 + STATE.airBlend * 22 + glideFlare + slamFold + (ka.active and 18 or 0) + (fa.active and 10 or 0) + (isEnraged and 10 or 0)
			local sweepBack = 24 + STATE.walkBlend * 10 + STATE.sprintBlend * 24 + STATE.airBlend * 12 + (STATE.dash.active and 32 or 0) + ((STATE.isGliding and isAir) and -12 or 0) + ((STATE.slam.active and isAir) and 24 or 0)

			local wingRoots = {}
			for _, side in ipairs({ -1, 1 }) do
				wingRoots[side] = {}
				for idx = 1, 4 do
					local breath = (STATE.isGliding and isAir)
						and (math.sin(t * 22 - idx * 0.45) * 4.5)
						or (math.sin(t * (isEnraged and 5.6 or 2.8) - idx * 0.45) * (3.0 + STATE.walkBlend * 2.5))
					wingRoots[side][idx] = chestCF * C(side * 0.36 * S, (0.50 - (idx - 1) * 0.21) * S, 0.78 * S) * angles(0, -sweepBack * side, (baseFan[idx] + flare + breath) * side)
				end
			end
			for _, wp in ipairs(B.v2wing or {}) do
				if wp.part and wp.part.Parent then
					wp.targetCF = wingRoots[wp.side][wp.wingIdx] * wp.relCF
					wp.part.CFrame = wp.targetCF
					wp.part.LocalTransparencyModifier = fpBodyHide
				end
			end

			-- HUD Status
			local titleMap = {
				piercer  = "PIERCER REVOLVER",
				marksman = (#STATE.custom.coins > 0) and ("MARKSMAN [COINS: " .. #STATE.custom.coins .. "]") or "MARKSMAN REVOLVER",
				shotgun  = "CORE EJECT SHOTGUN",
				nailgun  = (now < STATE.custom.overheatUntil) and "OVERHEAT! NAILGUN" or string.format("NAILGUN [%.0f%%]", STATE.custom.nailHeat * 100),
			}
			local colMap = {
				piercer  = PALETTE.PIERCER_BLUE,
				marksman = PALETTE.MARKSMAN_GREEN,
				shotgun  = PALETTE.SHOTGUN_ORANGE,
				nailgun  = (now < STATE.custom.overheatUntil) and PALETTE.NUKE_RED or PALETTE.NAIL_AMBER,
			}
			local cdMult = isEnraged and 0.74 or 1.0
			local curCD = (ALT_COOLDOWNS[useWeapon] or 0.9) * cdMult
			local wTitle = titleMap[useWeapon] or "PIERCER REVOLVER"
			if isEnraged then wTitle = "ENRAGE // " .. wTitle end

			return {
				weaponTitle = wTitle,
				weaponColor = isEnraged and PALETTE.RED_WING or (colMap[useWeapon] or PALETTE.PIERCER_BLUE),
				chargeFrac = clamp((now - fa.lastUsed) / curCD, 0, 1),
				pipColor = isEnraged and PALETTE.RED_WING or (useWhiplash and PALETTE.WHIPLASH_TIP or PALETTE.GOLD_WING),
				pipDimColor = isEnraged and Color3.fromRGB(120, 28, 28) or Color3.fromRGB(96, 80, 32),
			}, cfs
		end,
	})
end