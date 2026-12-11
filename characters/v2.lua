-- ULTRAKILL V2 MODULE (CLAIR DE LUNE - ESCALA 1.16x + KNUCKLEBLASTER + PIERCER / SHOTGUN + AERIAL MOVEMENT)
-- UPGRADED: armadura em camadas, knuckleblaster dinamico, troca de arma animada,
-- shotgun multi-pellet, idle de duelo, asas escalonadas, feedback de pouso/slam.
-- V3 FRENETICO: quick-swap cancel, Piercer Charged Beam, style meter contextual,
-- Core Blast, reverencia de 1-4, speedlines, fovKick dinamico e viewmodel cinetico.
-- Carregado dinamicamente pelo loader.lua recebendo Core

return function(Core)
	local C, V = Core.C, Core.V
	local ID_CF, PARK_CF = Core.ID_CF, Core.PARK_CF
	local clamp, lerp, easeOutQuad, easeOutBack = Core.clamp, Core.lerp, Core.easeOutQuad, Core.easeOutBack
	local angles, mirrorRelCF = Core.angles, Core.mirrorRelCF

	local S = 1.16 -- Escala oficial V2 (~16% maior que V1)

	local PALETTE = {
		RED_ARMOR = Color3.fromRGB(168, 28, 34),
		LIGHT_RED_ARMOR = Color3.fromRGB(205, 44, 50),
		DEEP_RED_ARMOR = Color3.fromRGB(115, 18, 24),
		DARK_METAL = Color3.fromRGB(28, 30, 36),
		GUN_STEEL = Color3.fromRGB(72, 78, 92),
		SILVER_TRIM = Color3.fromRGB(175, 184, 198),
		BLACK_TRIM = Color3.fromRGB(14, 15, 19),
		YELLOW_NEON = Color3.fromRGB(255, 208, 30),
		GOLD_WING = Color3.fromRGB(255, 205, 35),
		BLUE_WING = Color3.fromRGB(70, 175, 255),
		GREEN_WING = Color3.fromRGB(75, 255, 130),
		RED_WING = Color3.fromRGB(255, 42, 48),
		PIERCER_BLUE = Color3.fromRGB(80, 215, 255),
		SHOTGUN_ORANGE = Color3.fromRGB(255, 145, 45),
		KNUCKLE_BLAST = Color3.fromRGB(255, 75, 35),
		BEAM_CORE = Color3.fromRGB(255, 255, 255),
		BLOOD_RED = Color3.fromRGB(185, 26, 32),
	}

	-- Cores auxiliares (a PALETTE oficial fica intocada)
	local EXTRA = {
		RAGE_TRIM = Color3.fromRGB(255, 58, 44),
		HOT_WHITE = Color3.fromRGB(255, 244, 226),
		HEAT_DIM = Color3.fromRGB(18, 20, 26),
		THRUST_DIM = Color3.fromRGB(96, 48, 22),
		THRUST_HOT = Color3.fromRGB(255, 176, 70),
		THRUST_RAGE = Color3.fromRGB(255, 70, 50),
		KNUCKLE_DIM = Color3.fromRGB(92, 30, 18),
		KNUCKLE_HOT = Color3.fromRGB(255, 236, 205),
		SHELL_DIM = Color3.fromRGB(120, 66, 26),
		PIERCER_HOT = Color3.fromRGB(215, 248, 255),
		SHOTGUN_HOT = Color3.fromRGB(255, 236, 190),
	}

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

	local GUN_MOUNT_REL = ID_CF
	local PIERCER_MUZZLE_LOCAL = C(0, -1.76 * S, -0.29 * S)
	local SHOTGUN_MUZZLE_LOCAL = C(0, -1.86 * S, -0.28 * S)

	local PIERCER_COOLDOWN = 0.55
	local SHOTGUN_COOLDOWN = 0.72
	local KNUCKLE_COOLDOWN = 0.65
	local PIERCER_RANGE = 110
	local SHOTGUN_RANGE = 42
	local KNUCKLE_RANGE = 14.5
	local KNUCKLE_BLAST_RADIUS = 20
	local SWAP_DURATION = 0.36
	local SWAP_QUICK_DURATION = 0.22   -- troca cancelando a recuperacao do tiro anterior
	local SWAP_CANCEL_FRAC = 0.70      -- fracao do cooldown restante cancelada ao trocar
	local QUICKSWAP_WINDOW = 1.2       -- janela (s) para bonus ARSENAL / QUICKDRAW apos trocar
	local CHARGE_WINDOW = 0.80         -- janela (s) apos Dash/Slide para o Charged Beam
	local POINT_BLANK_DIST = 12
	local ENRAGE_CD_MULT = 0.80        -- furia reduz levemente a recuperacao dos disparos
	local CORE_BLAST_WINDOW = 0.90     -- tiro de shotgun logo apos o soco vira Core Blast
	local CORE_BLAST_RADIUS = 14
	local SLAM_RADIUS = 18
	local INTRO_DURATION = 1.1
	local SPEEDLINE_INTERVAL = 0.08

	local PIERCER_KB = { speed = 58, up = 26, spin = 10.0 }
	local SHOTGUN_KB = { speed = 78, up = 34, spin = 13.0 }
	local KNUCKLE_DIRECT_KB = { speed = 98, up = 44, spin = 16.0 }
	local KNUCKLE_AOE_KB = { speed = 64, up = 38, spin = 12.0 }
	local CHARGED_KB = { speed = 84, up = 36, spin = 13.0 }
	local CORE_BLAST_KB = { speed = 104, up = 46, spin = 17.0 }
	local SLAM_KB = { speed = 88, up = 52, spin = 14.0 }

	-------------------------------------------------------------------
	-- HELPERS
	-------------------------------------------------------------------
	local function dampK(rate, dt)
		return 1 - math.exp(-rate * dt)
	end

	local function smoothstep(p)
		p = clamp(p, 0, 1)
		return p * p * (3 - 2 * p)
	end

	-- sobe rapido e cai suave: 0 -> 1 em `rise`, 1 -> 0 em `fall`
	local function pulseEnv(el, rise, fall)
		if el <= 0 then return 0 end
		if el < rise then return easeOutQuad(el / rise) end
		return 1 - easeOutQuad(clamp((el - rise) / fall, 0, 1))
	end

	local function coneDir(axis, spreadDeg)
		local up = (math.abs(axis.Y) > 0.97) and Vector3.xAxis or Vector3.yAxis
		local basis = CFrame.lookAt(Vector3.zero, axis, up)
		local a = math.rad(spreadDeg) * math.sqrt(math.random())
		local r = math.random() * math.pi * 2
		return (basis * Vector3.new(math.sin(a) * math.cos(r), math.sin(a) * math.sin(r), -math.cos(a))).Unit
	end

	local function reflectDir(d, n)
		return (d - 2 * d:Dot(n) * n).Unit
	end

	local function append(list, extra)
		for _, e in ipairs(extra) do list[#list + 1] = e end
		return list
	end

	local function setColor(part, col)
		if part.Color ~= col then part.Color = col end
	end

	local function setLight(sp, brightness, col)
		if sp.lightObj == nil then
			sp.lightObj = sp.part:FindFirstChildWhichIsA("Light") or false
		end
		local l = sp.lightObj
		if l then
			if brightness ~= nil then l.Brightness = brightness end
			if col then l.Color = col end
		end
	end

	-- cores/brilho dinamicos locais (nao replicam; so estados discretos vao pelo syncPartColor)
	local function applyDyn(sp, d)
		local tag = sp.tag
		if not tag or not sp.part then return end
		local part = sp.part
		if tag == "eyeGlow" then
			setColor(part, d.eyeCol)
			setLight(sp, d.eyeBright, d.eyeCol)
		elseif tag == "accent" then
			setColor(part, d.accentCol)
			if sp.light then setLight(sp, nil, d.accentCol) end
		elseif tag == "thruster" then
			setColor(part, d.thrustCol)
		elseif tag == "knuckleGlow" then
			setColor(part, d.knGlowCol)
		elseif tag == "knuckleShell" then
			setColor(part, d.knShellCol)
		elseif tag == "heat" then
			local base = sp.origColor
			local dim = base:Lerp(EXTRA.HEAT_DIM, 0.72)
			setColor(part, dim:Lerp(base, d.charge):Lerp(sp.hot or EXTRA.HOT_WHITE, d.heat))
		end
	end

	-- offsets mecanicos do knuckleblaster (espaco da junta)
	local function knuckleOffset(tag, ext)
		if tag == "knPiston" then
			return C(0, -ext * 0.17 * S, 0)
		elseif tag == "knPlate" then
			return C(0, -ext * 0.07 * S, -ext * 0.05 * S)
		end
		return nil
	end

	local function gunPartCF(gp, gunRoot, d)
		if gp.tag == "pump" then
			return gunRoot * C(0, d.pump * 0.30 * S, 0) * gp.relCF
		elseif gp.spinBase then
			return gunRoot * gp.spinBase * angles(d.drumSpin, 0, 0) * gp.spinLocal
		end
		return gunRoot * gp.relCF
	end

	-------------------------------------------------------------------
	-- BLUEPRINTS DO MODELO V2 (ESCALA 1.16x + KNUCKLEBLASTER + SELO V2)
	-------------------------------------------------------------------
	local function getV2HeadSpecs()
		return {
			{ partType = "Cylinder", size = V(0.38, 0.30, 0.30) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0, -0.36 * S, 0.06 * S) * angles(0, 0, 90) },
			{ partType = "Cylinder", size = V(0.38, 0.13, 0.13) * S, color = PALETTE.SILVER_TRIM, mat = Enum.Material.Metal, relCF = C(-0.15 * S, -0.34 * S, -0.02 * S) * angles(10, 0, 82) },
			{ partType = "Cylinder", size = V(0.38, 0.13, 0.13) * S, color = PALETTE.SILVER_TRIM, mat = Enum.Material.Metal, relCF = C(0.15 * S, -0.34 * S, -0.02 * S) * angles(10, 0, 98) },
			{ partType = "Normal",   size = V(0.80, 0.65, 1.16) * S, color = PALETTE.RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, 0.04 * S, 0.05 * S) * angles(-6, 0, 0) },
			{ partType = "Wedge",    size = V(0.88, 0.22, 1.32) * S, color = PALETTE.RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, 0.44 * S, -0.02 * S) * angles(-5, 0, 0) },
			{ partType = "Normal",   size = V(0.90, 0.11, 0.44) * S, color = PALETTE.LIGHT_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, 0.37 * S, -0.58 * S) * angles(-12, 0, 0) },
			{ partType = "Wedge",    size = V(0.16, 0.16, 0.98) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0, 0.55 * S, 0.12 * S) * angles(-4, 0, 0) },
			{ partType = "Wedge",    size = V(0.16, 0.56, 1.00) * S, color = PALETTE.RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(-0.44 * S, 0, 0.02 * S) * angles(-6, -10, 6) },
			{ partType = "Wedge",    size = V(0.16, 0.56, 1.00) * S, color = PALETTE.RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0.44 * S, 0, 0.02 * S) * angles(-6, 10, -6) },
			{ partType = "Cylinder", size = V(0.96, 0.20, 0.20) * S, color = PALETTE.GUN_STEEL, mat = Enum.Material.Metal, relCF = C(0, 0.04 * S, 0.08 * S) },
			{ partType = "Normal",   size = V(0.64, 0.50, 0.28) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0, 0.06 * S, 0.67 * S) * angles(-6, 0, 0) },
			{ partType = "Normal",   size = V(0.46, 0.24, 0.12) * S, color = PALETTE.GUN_STEEL, mat = Enum.Material.Metal, relCF = C(0, 0.16 * S, 0.80 * S) * angles(-6, 0, 0) },
			{ partType = "Wedge",    size = V(0.64, 0.22, 0.76) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0, -0.27 * S, -0.14 * S) * angles(174, 0, 0) },
			{ partType = "Normal",   size = V(0.68, 0.50, 0.14) * S, color = PALETTE.BLACK_TRIM, mat = Enum.Material.SmoothPlastic, relCF = C(0, 0.03 * S, -0.51 * S) * angles(-6, 0, 0) },
			{ partType = "Cylinder", size = V(0.13, 0.46, 0.46) * S, color = PALETTE.GUN_STEEL, mat = Enum.Material.Metal, relCF = C(0, 0.03 * S, -0.56 * S) * angles(-6, 0, 0) * angles(0, 90, 0) },
			{ partType = "Cylinder", size = V(0.15, 0.36, 0.36) * S, color = PALETTE.YELLOW_NEON, mat = Enum.Material.Neon, relCF = C(0, 0.03 * S, -0.58 * S) * angles(-6, 0, 0) * angles(0, 90, 0), light = true, lightColor = PALETTE.YELLOW_NEON, tag = "eyeGlow" },
			-- sobrancelhas anguladas (olhar agressivo)
			{ partType = "Normal",   size = V(0.34, 0.07, 0.16) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(-0.20 * S, 0.19 * S, -0.58 * S) * angles(-6, 0, -16) },
			{ partType = "Normal",   size = V(0.34, 0.07, 0.16) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0.20 * S, 0.19 * S, -0.58 * S) * angles(-6, 0, 16) },
			-- trims neon laterais do visor (reagem ao enrage)
			{ partType = "Normal",   size = V(0.05, 0.30, 0.05) * S, color = PALETTE.YELLOW_NEON, mat = Enum.Material.Neon, relCF = C(-0.30 * S, 0.03 * S, -0.61 * S) * angles(-6, 0, 0), tag = "accent" },
			{ partType = "Normal",   size = V(0.05, 0.30, 0.05) * S, color = PALETTE.YELLOW_NEON, mat = Enum.Material.Neon, relCF = C(0.30 * S, 0.03 * S, -0.61 * S) * angles(-6, 0, 0), tag = "accent" },
			-- grades de ventilacao laterais
			{ partType = "Normal",   size = V(0.03, 0.28, 0.30) * S, color = PALETTE.BLACK_TRIM, mat = Enum.Material.SmoothPlastic, relCF = C(-0.53 * S, 0.02 * S, 0.22 * S) },
			{ partType = "Normal",   size = V(0.03, 0.28, 0.30) * S, color = PALETTE.BLACK_TRIM, mat = Enum.Material.SmoothPlastic, relCF = C(0.53 * S, 0.02 * S, 0.22 * S) },
			-- antena traseira
			{ partType = "Cylinder", size = V(0.48, 0.05, 0.05) * S, color = PALETTE.SILVER_TRIM, mat = Enum.Material.Metal, relCF = C(-0.30 * S, 0.50 * S, 0.46 * S) * angles(0, 0, 90) },
		}
	end

	local function getV2ChestSpecs()
		return {
			{ partType = "Normal",   size = V(1.88, 0.84, 0.84) * S, color = PALETTE.RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, 0.12 * S, 0.02 * S) },
			{ partType = "Wedge",    size = V(0.84, 0.66, 0.34) * S, color = PALETTE.LIGHT_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(-0.48 * S, 0.16 * S, -0.49 * S) * angles(0, 12, 180) },
			{ partType = "Wedge",    size = V(0.84, 0.66, 0.34) * S, color = PALETTE.LIGHT_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0.48 * S, 0.16 * S, -0.49 * S) * angles(0, -12, 180) },
			{ partType = "Normal",   size = V(0.36, 0.80, 0.26) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0, 0.10 * S, -0.41 * S) },
			-- selo V2: anel prata + duas hastes neon em "V" + barra inferior
			{ partType = "Cylinder", size = V(0.05, 0.46, 0.46) * S, color = PALETTE.SILVER_TRIM, mat = Enum.Material.Metal, relCF = C(0, 0.18 * S, -0.565 * S) * angles(0, 90, 0) },
			{ partType = "Normal",   size = V(0.07, 0.34, 0.05) * S, color = PALETTE.YELLOW_NEON, mat = Enum.Material.Neon, relCF = C(-0.065 * S, 0.21 * S, -0.62 * S) * angles(0, 0, 17), light = true, lightColor = PALETTE.YELLOW_NEON, tag = "accent" },
			{ partType = "Normal",   size = V(0.07, 0.34, 0.05) * S, color = PALETTE.YELLOW_NEON, mat = Enum.Material.Neon, relCF = C(0.065 * S, 0.21 * S, -0.62 * S) * angles(0, 0, -17), tag = "accent" },
			{ partType = "Normal",   size = V(0.26, 0.04, 0.05) * S, color = PALETTE.YELLOW_NEON, mat = Enum.Material.Neon, relCF = C(0, 0.01 * S, -0.62 * S), tag = "accent" },
			-- costuras escuras (paineis rebaixados)
			{ partType = "Normal",   size = V(0.03, 0.76, 0.03) * S, color = PALETTE.BLACK_TRIM, mat = Enum.Material.SmoothPlastic, relCF = C(-0.21 * S, 0.12 * S, -0.415 * S) },
			{ partType = "Normal",   size = V(0.03, 0.76, 0.03) * S, color = PALETTE.BLACK_TRIM, mat = Enum.Material.SmoothPlastic, relCF = C(0.21 * S, 0.12 * S, -0.415 * S) },
			{ partType = "Normal",   size = V(0.44, 0.19, 0.13) * S, color = PALETTE.BLACK_TRIM, mat = Enum.Material.SmoothPlastic, relCF = C(-0.55 * S, -0.06 * S, -0.48 * S) * angles(-10, 12, 0) },
			{ partType = "Normal",   size = V(0.44, 0.19, 0.13) * S, color = PALETTE.BLACK_TRIM, mat = Enum.Material.SmoothPlastic, relCF = C(0.55 * S, -0.06 * S, -0.48 * S) * angles(-10, -12, 0) },
			{ partType = "Normal",   size = V(0.34, 0.07, 0.09) * S, color = PALETTE.YELLOW_NEON, mat = Enum.Material.Neon, relCF = C(-0.55 * S, -0.06 * S, -0.52 * S) * angles(-10, 12, 0), tag = "accent" },
			{ partType = "Normal",   size = V(0.34, 0.07, 0.09) * S, color = PALETTE.YELLOW_NEON, mat = Enum.Material.Neon, relCF = C(0.55 * S, -0.06 * S, -0.52 * S) * angles(-10, -12, 0), tag = "accent" },
			{ partType = "Normal",   size = V(0.36, 0.24, 0.05) * S, color = PALETTE.BLACK_TRIM, mat = Enum.Material.SmoothPlastic, relCF = C(0.48 * S, 0.26 * S, -0.56 * S) * angles(-6, -12, 0) },
			{ partType = "Normal",   size = V(0.04, 0.16, 0.04) * S, color = PALETTE.SILVER_TRIM, mat = Enum.Material.Metal, relCF = C(0.38 * S, 0.26 * S, -0.58 * S) * angles(-6, -12, 16) },
			{ partType = "Normal",   size = V(0.04, 0.16, 0.04) * S, color = PALETTE.SILVER_TRIM, mat = Enum.Material.Metal, relCF = C(0.44 * S, 0.26 * S, -0.58 * S) * angles(-6, -12, -16) },
			{ partType = "Normal",   size = V(0.11, 0.035, 0.04) * S, color = PALETTE.SILVER_TRIM, mat = Enum.Material.Metal, relCF = C(0.55 * S, 0.32 * S, -0.58 * S) * angles(-6, -12, 0) },
			{ partType = "Normal",   size = V(0.11, 0.035, 0.04) * S, color = PALETTE.SILVER_TRIM, mat = Enum.Material.Metal, relCF = C(0.55 * S, 0.26 * S, -0.58 * S) * angles(-6, -12, 0) },
			{ partType = "Normal",   size = V(0.11, 0.035, 0.04) * S, color = PALETTE.SILVER_TRIM, mat = Enum.Material.Metal, relCF = C(0.55 * S, 0.20 * S, -0.58 * S) * angles(-6, -12, 0) },
			{ partType = "Wedge",    size = V(0.34, 0.38, 0.84) * S, color = PALETTE.RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(-0.66 * S, 0.64 * S, 0.02 * S) * angles(0, 0, -18) },
			{ partType = "Wedge",    size = V(0.34, 0.38, 0.84) * S, color = PALETTE.RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0.66 * S, 0.64 * S, 0.02 * S) * angles(0, 0, 18) },
			{ partType = "Normal",   size = V(0.92, 0.20, 0.74) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0, 0.58 * S, 0.04 * S) },
			{ partType = "Normal",   size = V(1.26, 0.34, 0.70) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0, -0.34 * S, 0.02 * S) },
			{ partType = "Cylinder", size = V(2.08, 0.38, 0.38) * S, color = PALETTE.BLACK_TRIM, mat = Enum.Material.Metal, relCF = C(0, 0.24 * S, 0.02 * S) },
		}
	end

	local function getV2AbdomenSpecs()
		return {
			{ partType = "Cylinder", size = V(0.88, 0.40, 0.40) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0, 0, 0.04 * S) * angles(0, 0, 90) },
			{ partType = "Normal",   size = V(0.76, 0.76, 0.52) * S, color = PALETTE.BLACK_TRIM, mat = Enum.Material.SmoothPlastic, relCF = C(0, 0, 0) },
			{ partType = "Normal",   size = V(0.84, 0.18, 0.56) * S, color = PALETTE.GUN_STEEL, mat = Enum.Material.Metal, relCF = C(0, 0.14 * S, 0) },
			{ partType = "Normal",   size = V(0.80, 0.18, 0.54) * S, color = PALETTE.GUN_STEEL, mat = Enum.Material.Metal, relCF = C(0, -0.14 * S, 0) },
			{ partType = "Cylinder", size = V(0.80, 0.16, 0.16) * S, color = PALETTE.SILVER_TRIM, mat = Enum.Material.Metal, relCF = C(-0.30 * S, 0, -0.20 * S) * angles(0, 0, 84) },
			{ partType = "Cylinder", size = V(0.80, 0.16, 0.16) * S, color = PALETTE.SILVER_TRIM, mat = Enum.Material.Metal, relCF = C(0.30 * S, 0, -0.20 * S) * angles(0, 0, 96) },
			{ partType = "Normal",   size = V(0.09, 0.58, 0.09) * S, color = PALETTE.DEEP_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(-0.44 * S, 0, -0.13 * S) * angles(0, 0, 10) },
			{ partType = "Normal",   size = V(0.09, 0.58, 0.09) * S, color = PALETTE.DEEP_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0.44 * S, 0, -0.13 * S) * angles(0, 0, -10) },
		}
	end

	local function getV2PelvisSpecs()
		return {
			{ partType = "Normal",   size = V(1.22, 0.36, 0.64) * S, color = PALETTE.RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.02 * S, 0) },
			{ partType = "Wedge",    size = V(0.64, 0.38, 0.40) * S, color = PALETTE.RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.06 * S, -0.28 * S) * angles(180, 0, 0) },
			{ partType = "Normal",   size = V(0.18, 0.40, 0.50) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(-0.67 * S, -0.06 * S, 0.02 * S) * angles(0, 0, 12) },
			{ partType = "Normal",   size = V(0.18, 0.40, 0.50) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0.67 * S, -0.06 * S, 0.02 * S) * angles(0, 0, -12) },
			{ partType = "Cylinder", size = V(1.18, 0.30, 0.30) * S, color = PALETTE.GUN_STEEL, mat = Enum.Material.Metal, relCF = C(0, -0.14 * S, 0) },
		}
	end

	local function getV2CoreSpecs()
		return {
			{ partType = "Normal",   size = V(0.94, 0.92, 0.42) * S, color = PALETTE.RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, 0.14 * S, 0.58 * S) },
			{ partType = "Wedge",    size = V(0.82, 0.30, 0.42) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0, 0.66 * S, 0.56 * S) * angles(16, 0, 0) },
			{ partType = "Normal",   size = V(0.56, 0.98, 0.28) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0, 0.12 * S, 0.72 * S) },
			{ partType = "Normal",   size = V(0.24, 0.90, 0.26) * S, color = PALETTE.GUN_STEEL, mat = Enum.Material.Metal, relCF = C(-0.38 * S, 0.18 * S, 0.76 * S) * angles(0, 0, 16) },
			{ partType = "Normal",   size = V(0.24, 0.90, 0.26) * S, color = PALETTE.GUN_STEEL, mat = Enum.Material.Metal, relCF = C(0.38 * S, 0.18 * S, 0.76 * S) * angles(0, 0, -16) },
			{ partType = "Normal",   size = V(0.18, 0.64, 0.14) * S, color = PALETTE.YELLOW_NEON, mat = Enum.Material.Neon, relCF = C(0, 0.14 * S, 0.84 * S), light = true, lightColor = PALETTE.YELLOW_NEON, tag = "accent" },
			{ partType = "Normal",   size = V(0.48, 0.24, 0.32) * S, color = PALETTE.BLACK_TRIM, mat = Enum.Material.Metal, relCF = C(0, -0.35 * S, 0.66 * S) * angles(-18, 0, 0) },
			-- bocais dos propulsores traseiros + brasa que reage a ar/dash/slam/enrage
			{ partType = "Cylinder", size = V(0.40, 0.30, 0.30) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(-0.30 * S, -0.50 * S, 0.74 * S) * angles(0, 0, 90) },
			{ partType = "Cylinder", size = V(0.40, 0.30, 0.30) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0.30 * S, -0.50 * S, 0.74 * S) * angles(0, 0, 90) },
			{ partType = "Cylinder", size = V(0.06, 0.20, 0.20) * S, color = EXTRA.THRUST_DIM, mat = Enum.Material.Neon, relCF = C(-0.30 * S, -0.71 * S, 0.74 * S) * angles(0, 0, 90), tag = "thruster" },
			{ partType = "Cylinder", size = V(0.06, 0.20, 0.20) * S, color = EXTRA.THRUST_DIM, mat = Enum.Material.Neon, relCF = C(0.30 * S, -0.71 * S, 0.74 * S) * angles(0, 0, 90), tag = "thruster" },
			-- grades de ventilacao do pack
			{ partType = "Normal",   size = V(0.56, 0.05, 0.04) * S, color = PALETTE.GUN_STEEL, mat = Enum.Material.Metal, relCF = C(0, 0.44 * S, 0.905 * S) },
			{ partType = "Normal",   size = V(0.56, 0.05, 0.04) * S, color = PALETTE.GUN_STEEL, mat = Enum.Material.Metal, relCF = C(0, 0.33 * S, 0.905 * S) },
			{ partType = "Normal",   size = V(0.56, 0.05, 0.04) * S, color = PALETTE.GUN_STEEL, mat = Enum.Material.Metal, relCF = C(0, 0.22 * S, 0.905 * S) },
		}
	end

	local function getV2SingleWingParts()
		return {
			{ partType = "Cylinder", size = V(0.19, 0.24, 0.24) * S, color = PALETTE.GUN_STEEL,  mat = Enum.Material.Metal, relCF = C(0.05 * S, 0, 0) * angles(0, 90, 0) },
			{ partType = "Normal",   size = V(0.74, 0.13, 0.15) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0.43 * S, 0, 0) },
			{ partType = "Wedge",    size = V(0.20, 0.28, 0.94) * S, color = PALETTE.RED_ARMOR,  mat = Enum.Material.SmoothPlastic, relCF = C(0.94 * S, 0.08 * S, 0) * angles(0, -90, 0) },
			{ partType = "Normal",   size = V(0.98, 0.12, 0.13) * S, color = PALETTE.BLACK_TRIM, mat = Enum.Material.SmoothPlastic, relCF = C(1.24 * S, -0.04 * S, 0) },
			{ partType = "Normal",   size = V(0.44, 0.24, 0.15) * S, color = PALETTE.GUN_STEEL,  mat = Enum.Material.Metal, relCF = C(1.70 * S, 0.01 * S, 0) },
			{ partType = "Normal",   size = V(2.60, 0.30, 0.07) * S, color = PALETTE.GOLD_WING,  mat = Enum.Material.Neon, relCF = C(3.00 * S, 0.01 * S, 0), tag = "wingNeon" },
			{ partType = "Wedge",    size = V(0.07, 0.30, 1.35) * S, color = PALETTE.GOLD_WING,  mat = Enum.Material.Neon, relCF = C(4.975 * S, 0.01 * S, 0) * angles(0, -90, 0), tag = "wingNeon" },
		}
	end

	-- ombreira em camadas; side = -1 (esquerdo) / 1 (direito) aponta para fora
	local function getPauldronSpecs(side, big)
		local k = big and 1.12 or 1
		return {
			{ partType = "Normal", size = V(0.76, 0.13, 0.74) * S * k, color = PALETTE.RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(side * 0.14 * S, 0.25 * S, 0) * angles(0, 0, -15 * side) },
			{ partType = "Normal", size = V(0.64, 0.10, 0.66) * S * k, color = PALETTE.DEEP_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(side * 0.24 * S, 0.13 * S, 0) * angles(0, 0, -27 * side) },
			{ partType = "Normal", size = V(0.72, 0.04, 0.07) * S * k, color = PALETTE.SILVER_TRIM, mat = Enum.Material.Metal, relCF = C(side * 0.14 * S, 0.32 * S, -0.35 * S * k) * angles(0, 0, -15 * side) },
		}
	end

	local function getV2UpperArmSpecs(isKnuckle, side)
		local list
		if isKnuckle then
			list = {
				{ partType = "Ball",     size = V(0.48, 0.48, 0.48) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0, 0, 0) },
				{ partType = "Wedge",    size = V(0.68, 0.42, 0.66) * S, color = PALETTE.DEEP_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(-0.04 * S, -0.08 * S, 0) * angles(0, 0, -18) },
				{ partType = "Normal",   size = V(0.50, 0.76, 0.52) * S, color = PALETTE.RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.50 * S, 0) },
				{ partType = "Normal",   size = V(0.22, 0.56, 0.26) * S, color = PALETTE.GUN_STEEL, mat = Enum.Material.Metal, relCF = C(-0.18 * S, -0.54 * S, -0.14 * S) },
				{ partType = "Cylinder", size = V(0.40, 0.30, 0.30) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0, -V2_UPPER_ARM_LEN, 0) },
			}
		else
			list = {
				{ partType = "Ball",     size = V(0.44, 0.44, 0.44) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0, 0, 0) },
				{ partType = "Wedge",    size = V(0.60, 0.36, 0.60) * S, color = PALETTE.RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.10 * S, 0) * angles(0, 0, 16) },
				{ partType = "Normal",   size = V(0.46, 0.74, 0.48) * S, color = PALETTE.RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.50 * S, 0) },
				{ partType = "Normal",   size = V(0.20, 0.56, 0.24) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0, -0.54 * S, -0.20 * S) },
				{ partType = "Cylinder", size = V(0.36, 0.28, 0.28) * S, color = PALETTE.GUN_STEEL, mat = Enum.Material.Metal, relCF = C(0, -V2_UPPER_ARM_LEN, 0) },
			}
		end
		return append(list, getPauldronSpecs(side, isKnuckle))
	end

	local function getV2ForearmSpecs(isKnuckle)
		if isKnuckle then
			return {
				{ partType = "Ball",     size = V(0.36, 0.36, 0.36) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0, 0, 0) },
				{ partType = "Normal",   size = V(0.60, 0.88, 0.62) * S, color = PALETTE.RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.48 * S, 0) },
				{ partType = "Normal",   size = V(0.64, 0.32, 0.66) * S, color = PALETTE.DEEP_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.78 * S, -0.02 * S) },
				{ partType = "Normal",   size = V(0.26, 0.42, 0.14) * S, color = PALETTE.BLACK_TRIM, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.44 * S, -0.28 * S) },
				{ partType = "Cylinder", size = V(0.34, 0.12, 0.12) * S, color = PALETTE.SHOTGUN_ORANGE, mat = Enum.Material.Neon, relCF = C(0, -0.44 * S, -0.32 * S) * angles(0, 0, 90), tag = "knuckleShell" },
				{ partType = "Cylinder", size = V(0.56, 0.16, 0.16) * S, color = PALETTE.GUN_STEEL, mat = Enum.Material.Metal, relCF = C(-0.14 * S, -0.18 * S, 0.38 * S) * angles(52, 0, 0) * angles(0, 0, 90), tag = "knPiston" },
				{ partType = "Cylinder", size = V(0.56, 0.16, 0.16) * S, color = PALETTE.GUN_STEEL, mat = Enum.Material.Metal, relCF = C(0.14 * S, -0.18 * S, 0.38 * S) * angles(52, 0, 0) * angles(0, 0, 90), tag = "knPiston" },
				{ partType = "Cylinder", size = V(0.12, 0.12, 0.12) * S, color = PALETTE.BLACK_TRIM, mat = Enum.Material.Metal, relCF = C(-0.14 * S, -0.02 * S, 0.56 * S) * angles(52, 0, 0) * angles(0, 0, 90) },
				{ partType = "Cylinder", size = V(0.12, 0.12, 0.12) * S, color = PALETTE.BLACK_TRIM, mat = Enum.Material.Metal, relCF = C(0.14 * S, -0.02 * S, 0.56 * S) * angles(52, 0, 0) * angles(0, 0, 90) },
				-- grade de ventilacao traseira (solta vapor/brilho apos o soco)
				{ partType = "Normal",   size = V(0.40, 0.30, 0.05) * S, color = PALETTE.BLACK_TRIM, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.42 * S, 0.34 * S) },
				{ partType = "Normal",   size = V(0.30, 0.04, 0.06) * S, color = PALETTE.SHOTGUN_ORANGE, mat = Enum.Material.Neon, relCF = C(0, -0.42 * S, 0.37 * S), tag = "knuckleShell" },
			}
		end
		return {
			{ partType = "Ball",     size = V(0.30, 0.30, 0.30) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0, 0, 0) },
			{ partType = "Normal",   size = V(0.44, 0.80, 0.46) * S, color = PALETTE.RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.48 * S, 0) },
			{ partType = "Normal",   size = V(0.48, 0.22, 0.50) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0, -0.84 * S, 0) },
			{ partType = "Cylinder", size = V(0.48, 0.15, 0.15) * S, color = PALETTE.GUN_STEEL, mat = Enum.Material.Metal, relCF = C(0, -0.46 * S, 0.22 * S) * angles(0, 0, 90) },
			{ partType = "Normal",   size = V(0.30, 0.04, 0.05) * S, color = PALETTE.YELLOW_NEON, mat = Enum.Material.Neon, relCF = C(0, -0.84 * S, -0.27 * S), tag = "accent" },
		}
	end

	local function getV2HandSpecs(isKnuckle)
		if isKnuckle then
			return {
				{ partType = "Normal",   size = V(0.52, 0.38, 0.54) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0, -0.18 * S, 0) },
				{ partType = "Normal",   size = V(0.58, 0.24, 0.58) * S, color = PALETTE.GUN_STEEL, mat = Enum.Material.Metal, relCF = C(0, -0.34 * S, -0.02 * S) },
				{ partType = "Cylinder", size = V(0.34, 0.16, 0.16) * S, color = PALETTE.SILVER_TRIM, mat = Enum.Material.Metal, relCF = C(-0.15 * S, -0.34 * S, -0.32 * S) * angles(0, 90, 0) },
				{ partType = "Cylinder", size = V(0.34, 0.16, 0.16) * S, color = PALETTE.SILVER_TRIM, mat = Enum.Material.Metal, relCF = C(0.15 * S, -0.34 * S, -0.32 * S) * angles(0, 90, 0) },
				{ partType = "Normal",   size = V(0.24, 0.12, 0.10) * S, color = PALETTE.KNUCKLE_BLAST, mat = Enum.Material.Neon, relCF = C(0, -0.34 * S, -0.38 * S), tag = "knuckleGlow" },
				{ partType = "Wedge",    size = V(0.13, 0.44, 0.22) * S, color = PALETTE.GUN_STEEL, mat = Enum.Material.Metal, relCF = C(-0.18 * S, -0.60 * S, -0.08 * S) * angles(165, 0, 0), tag = "knPlate" },
				{ partType = "Wedge",    size = V(0.14, 0.48, 0.22) * S, color = PALETTE.GUN_STEEL, mat = Enum.Material.Metal, relCF = C(0, -0.62 * S, -0.10 * S) * angles(165, 0, 0), tag = "knPlate" },
				{ partType = "Wedge",    size = V(0.13, 0.44, 0.22) * S, color = PALETTE.GUN_STEEL, mat = Enum.Material.Metal, relCF = C(0.18 * S, -0.60 * S, -0.08 * S) * angles(165, 0, 0), tag = "knPlate" },
				{ partType = "Wedge",    size = V(0.14, 0.34, 0.18) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0.28 * S, -0.42 * S, -0.14 * S) * angles(140, 0, -24) },
			}
		end
		return {
			{ partType = "Normal", size = V(0.38, 0.36, 0.42) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0, -0.18 * S, 0) },
			{ partType = "Normal", size = V(0.44, 0.22, 0.46) * S, color = PALETTE.RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.35 * S, -0.02 * S) },
			{ partType = "Normal", size = V(0.18, 0.28, 0.20) * S, color = PALETTE.BLACK_TRIM, mat = Enum.Material.SmoothPlastic, relCF = C(0.12 * S, -0.43 * S, -0.06 * S) },
		}
	end

	local function getV2ThighSpecs()
		return {
			{ partType = "Ball",     size = V(0.45, 0.45, 0.45) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0, 0, 0) },
			{ partType = "Normal",   size = V(0.64, 0.96, 0.64) * S, color = PALETTE.RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.56 * S, 0) },
			{ partType = "Wedge",    size = V(0.56, 0.40, 0.24) * S, color = PALETTE.LIGHT_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.42 * S, -0.35 * S) * angles(8, 0, 0) },
			{ partType = "Normal",   size = V(0.18, 0.62, 0.11) * S, color = PALETTE.BLACK_TRIM, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.60 * S, -0.31 * S) },
			{ partType = "Cylinder", size = V(0.40, 0.32, 0.32) * S, color = PALETTE.GUN_STEEL, mat = Enum.Material.Metal, relCF = C(0, -V2_THIGH_LEN, 0) },
			-- placa superior em camada + costura em anel
			{ partType = "Normal",   size = V(0.70, 0.26, 0.70) * S, color = PALETTE.DEEP_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.24 * S, 0) },
			{ partType = "Normal",   size = V(0.66, 0.03, 0.66) * S, color = PALETTE.BLACK_TRIM, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.40 * S, 0) },
		}
	end

	local function getV2ShinSpecs()
		return {
			{ partType = "Ball",     size = V(0.35, 0.35, 0.35) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0, 0, 0) },
			{ partType = "Normal",   size = V(0.54, 0.98, 0.54) * S, color = PALETTE.RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.56 * S, 0) },
			{ partType = "Wedge",    size = V(0.44, 0.50, 0.30) * S, color = PALETTE.LIGHT_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.14 * S, -0.28 * S) * angles(-14, 0, 0) },
			{ partType = "Normal",   size = V(0.16, 0.72, 0.11) * S, color = PALETTE.BLACK_TRIM, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.62 * S, -0.25 * S) },
			{ partType = "Cylinder", size = V(0.62, 0.15, 0.15) * S, color = PALETTE.GUN_STEEL, mat = Enum.Material.Metal, relCF = C(0, -0.54 * S, 0.28 * S) * angles(0, 0, 90) },
			{ partType = "Cylinder", size = V(0.30, 0.26, 0.26) * S, color = PALETTE.GUN_STEEL, mat = Enum.Material.Metal, relCF = C(0, -V2_SHIN_LEN, 0) },
			-- joelheira em camadas + manguito do tornozelo
			{ partType = "Normal",   size = V(0.50, 0.30, 0.18) * S, color = PALETTE.LIGHT_RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.02 * S, -0.32 * S) * angles(-10, 0, 0) },
			{ partType = "Normal",   size = V(0.54, 0.05, 0.20) * S, color = PALETTE.SILVER_TRIM, mat = Enum.Material.Metal, relCF = C(0, -0.19 * S, -0.34 * S) * angles(-10, 0, 0) },
			{ partType = "Normal",   size = V(0.60, 0.10, 0.60) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0, -0.99 * S, 0) },
		}
	end

	local function getV2FootSpecs()
		return {
			{ partType = "Normal", size = V(0.42, 0.20, 0.52) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0, -0.10 * S, -0.06 * S) },
			{ partType = "Normal", size = V(0.48, 0.18, 0.74) * S, color = PALETTE.RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.25 * S, -0.18 * S) },
			{ partType = "Wedge",  size = V(0.44, 0.18, 0.38) * S, color = PALETTE.RED_ARMOR, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.24 * S, -0.58 * S) },
			{ partType = "Normal", size = V(0.42, 0.08, 0.76) * S, color = PALETTE.BLACK_TRIM, mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.34 * S, -0.26 * S) },
			{ partType = "Normal", size = V(0.32, 0.20, 0.30) * S, color = PALETTE.DARK_METAL, mat = Enum.Material.Metal, relCF = C(0, -0.23 * S, 0.22 * S) * angles(20, 0, 0) },
		}
	end

	-- Piercer: cano longo com freio de boca, aletas de resfriamento, tambor giratorio e faixa de calor/carga
	local function getPiercerGunSpecs()
		local drumBase = C(0, -0.54 * S, -0.28 * S) * angles(0, 0, 90)
		local list = {
			{ partType = "Normal",   size = V(0.19, 0.25, 0.50) * S, color = PALETTE.BLACK_TRIM,   mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.24 * S, 0.04 * S) * angles(-16, 0, 0) },
			{ partType = "Normal",   size = V(0.22, 0.28, 0.10) * S, color = PALETTE.SILVER_TRIM,  mat = Enum.Material.Metal,         relCF = C(0, -0.16 * S, 0.28 * S) * angles(-16, 0, 0) },
			{ partType = "Normal",   size = V(0.23, 0.60, 0.21) * S, color = PALETTE.DARK_METAL,   mat = Enum.Material.Metal,         relCF = C(0, -0.46 * S, -0.14 * S) },
			{ partType = "Cylinder", size = V(0.34, 0.32, 0.32) * S, color = PALETTE.GUN_STEEL,    mat = Enum.Material.Metal,         relCF = drumBase, spinBase = drumBase, spinLocal = ID_CF },
			{ partType = "Normal",   size = V(0.23, 0.96, 0.25) * S, color = PALETTE.GUN_STEEL,    mat = Enum.Material.Metal,         relCF = C(0, -1.16 * S, -0.29 * S) },
			{ partType = "Normal",   size = V(0.17, 0.92, 0.10) * S, color = PALETTE.RED_ARMOR,    mat = Enum.Material.SmoothPlastic, relCF = C(0, -1.14 * S, -0.44 * S) },
			{ partType = "Normal",   size = V(0.16, 0.70, 0.13) * S, color = PALETTE.BLACK_TRIM,   mat = Enum.Material.SmoothPlastic, relCF = C(0, -1.06 * S, -0.14 * S) },
			{ partType = "Normal",   size = V(0.20, 0.14, 0.21) * S, color = PALETTE.BLACK_TRIM,   mat = Enum.Material.Metal,         relCF = C(0, -1.66 * S, -0.29 * S) },
			{ partType = "Cylinder", size = V(0.05, 0.25, 0.25) * S, color = PALETTE.SILVER_TRIM,  mat = Enum.Material.Metal,         relCF = C(0, -1.58 * S, -0.29 * S) * angles(0, 0, 90) },
			{ partType = "Normal",   size = V(0.31, 0.045, 0.33) * S, color = PALETTE.DARK_METAL,  mat = Enum.Material.Metal,         relCF = C(0, -0.76 * S, -0.29 * S) },
			{ partType = "Normal",   size = V(0.31, 0.045, 0.33) * S, color = PALETTE.DARK_METAL,  mat = Enum.Material.Metal,         relCF = C(0, -0.86 * S, -0.29 * S) },
			{ partType = "Normal",   size = V(0.31, 0.045, 0.33) * S, color = PALETTE.DARK_METAL,  mat = Enum.Material.Metal,         relCF = C(0, -0.96 * S, -0.29 * S) },
			{ partType = "Normal",   size = V(0.26, 0.60, 0.06) * S, color = PALETTE.PIERCER_BLUE, mat = Enum.Material.Neon,          relCF = C(0, -1.22 * S, -0.29 * S), gunNeon = true, tag = "heat", hot = EXTRA.PIERCER_HOT },
			{ partType = "Normal",   size = V(0.15, 0.05, 0.12) * S, color = PALETTE.PIERCER_BLUE, mat = Enum.Material.Neon,          relCF = C(0, -0.17 * S, -0.34 * S), gunNeon = true, tag = "heat", hot = EXTRA.PIERCER_HOT },
			{ partType = "Normal",   size = V(0.05, 0.12, 0.09) * S, color = PALETTE.SILVER_TRIM,  mat = Enum.Material.Metal,         relCF = C(0, -1.56 * S, -0.46 * S) },
		}
		for i = 0, 2 do
			local loc = angles(i * 120, 0, 0) * C(0, 0.165 * S, 0)
			list[#list + 1] = { partType = "Normal", size = V(0.30, 0.05, 0.08) * S, color = PALETTE.BLACK_TRIM, mat = Enum.Material.Metal, relCF = drumBase * loc, spinBase = drumBase, spinLocal = loc }
		end
		return list
	end

	-- Shotgun: canos duplos com cuffs, bomba animada, tubo inferior, slats de ventilacao e fios de calor
	local function getShotgunSpecs()
		return {
			{ partType = "Normal",   size = V(0.20, 0.26, 0.50) * S, color = PALETTE.BLACK_TRIM,     mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.24 * S, 0.04 * S) * angles(-14, 0, 0) },
			{ partType = "Normal",   size = V(0.32, 0.74, 0.36) * S, color = PALETTE.DARK_METAL,     mat = Enum.Material.Metal,         relCF = C(0, -0.58 * S, -0.16 * S) },
			{ partType = "Normal",   size = V(0.35, 0.42, 0.18) * S, color = PALETTE.RED_ARMOR,      mat = Enum.Material.SmoothPlastic, relCF = C(0, -0.62 * S, -0.36 * S) },
			{ partType = "Cylinder", size = V(0.96, 0.16, 0.16) * S, color = PALETTE.GUN_STEEL,      mat = Enum.Material.Metal,         relCF = C(-0.09 * S, -1.36 * S, -0.28 * S) * angles(0, 0, 90) },
			{ partType = "Cylinder", size = V(0.96, 0.16, 0.16) * S, color = PALETTE.GUN_STEEL,      mat = Enum.Material.Metal,         relCF = C(0.09 * S, -1.36 * S, -0.28 * S) * angles(0, 0, 90) },
			{ partType = "Normal",   size = V(0.28, 0.62, 0.16) * S, color = PALETTE.BLACK_TRIM,     mat = Enum.Material.SmoothPlastic, relCF = C(0, -1.24 * S, -0.12 * S), tag = "pump" },
			{ partType = "Normal",   size = V(0.36, 0.50, 0.10) * S, color = PALETTE.SHOTGUN_ORANGE, mat = Enum.Material.Neon,          relCF = C(0, -1.20 * S, -0.28 * S), gunNeon = true, tag = "heat", hot = EXTRA.SHOTGUN_HOT },
			{ partType = "Normal",   size = V(0.16, 0.10, 0.08) * S, color = PALETTE.SHOTGUN_ORANGE, mat = Enum.Material.Neon,          relCF = C(0, -0.32 * S, -0.40 * S), gunNeon = true, tag = "heat", hot = EXTRA.SHOTGUN_HOT },
			{ partType = "Cylinder", size = V(0.10, 0.21, 0.21) * S, color = PALETTE.BLACK_TRIM,     mat = Enum.Material.Metal,         relCF = C(-0.09 * S, -1.80 * S, -0.28 * S) * angles(0, 0, 90) },
			{ partType = "Cylinder", size = V(0.10, 0.21, 0.21) * S, color = PALETTE.BLACK_TRIM,     mat = Enum.Material.Metal,         relCF = C(0.09 * S, -1.80 * S, -0.28 * S) * angles(0, 0, 90) },
			{ partType = "Normal",   size = V(0.30, 0.05, 0.07) * S, color = PALETTE.BLACK_TRIM,     mat = Enum.Material.Metal,         relCF = C(0, -1.02 * S, -0.38 * S) },
			{ partType = "Normal",   size = V(0.30, 0.05, 0.07) * S, color = PALETTE.BLACK_TRIM,     mat = Enum.Material.Metal,         relCF = C(0, -1.14 * S, -0.38 * S) },
			{ partType = "Normal",   size = V(0.30, 0.05, 0.07) * S, color = PALETTE.BLACK_TRIM,     mat = Enum.Material.Metal,         relCF = C(0, -1.26 * S, -0.38 * S) },
			{ partType = "Cylinder", size = V(0.80, 0.11, 0.11) * S, color = PALETTE.GUN_STEEL,      mat = Enum.Material.Metal,         relCF = C(0, -1.30 * S, -0.02 * S) * angles(0, 0, 90) },
			{ partType = "Normal",   size = V(0.04, 0.60, 0.04) * S, color = PALETTE.SHOTGUN_ORANGE, mat = Enum.Material.Neon,          relCF = C(-0.09 * S, -1.50 * S, -0.37 * S), gunNeon = true, tag = "heat", hot = EXTRA.SHOTGUN_HOT },
			{ partType = "Normal",   size = V(0.04, 0.60, 0.04) * S, color = PALETTE.SHOTGUN_ORANGE, mat = Enum.Material.Neon,          relCF = C(0.09 * S, -1.50 * S, -0.37 * S), gunNeon = true, tag = "heat", hot = EXTRA.SHOTGUN_HOT },
		}
	end

	-------------------------------------------------------------------
	-- ORBE DE CARGA DO PIERCER (pre-alocado em buildModel, estacionado em PARK_CF quando inativo)
	-------------------------------------------------------------------
	local function getChargeOrbSpecs()
		return {
			{ partType = "Ball", size = V(0.30, 0.30, 0.30) * S, color = PALETTE.PIERCER_BLUE, mat = Enum.Material.Neon, relCF = ID_CF, trans = 0.35, tag = "orbShell", light = true, lightColor = PALETTE.PIERCER_BLUE },
			{ partType = "Ball", size = V(0.16, 0.16, 0.16) * S, color = PALETTE.BEAM_CORE, mat = Enum.Material.Neon, relCF = ID_CF, tag = "orbCore" },
		}
	end

	-------------------------------------------------------------------
	-- TARGETING
	-------------------------------------------------------------------
	local function buildWorldRayParams(c)
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		local ignore = { c }
		local st = Core.getState()
		for _, p in ipairs(st.proxyParts) do if p and p.Parent then ignore[#ignore + 1] = p end end
		rp.FilterDescendantsInstances = ignore
		return rp
	end

	local function resolveAimDir(cam, hrp, origin, maxRange, rp)
		if not cam then return hrp.CFrame.LookVector end
		local camPos = cam.CFrame.Position
		local camDir = cam.CFrame.LookVector
		local camRes = workspace:Raycast(camPos, camDir * (maxRange + (origin - camPos).Magnitude), rp)
		local worldPoint = camRes and camRes.Position or (camPos + camDir * (maxRange + 40))
		local toPoint = worldPoint - origin
		if toPoint.Magnitude > 0.5 and toPoint.Unit:Dot(camDir) > 0.25 then
			return toPoint.Unit
		end
		return camDir
	end

	local function findAimTarget(c, originPos, aimDir, maxRange, rp)
		rp = rp or buildWorldRayParams(c)
		local bestPos, bestChar, bestDist = nil, nil, maxRange
		for _, model in ipairs(Core.getActiveTargetHumanoids(c)) do
			local targetChar = model.Parent
			local tPart = targetChar and (targetChar:FindFirstChild("Head") or Core.getTargetRoot(targetChar))
			if tPart and tPart:IsA("BasePart") then
				local diff = tPart.Position - originPos
				local d = diff.Magnitude
				if d > 0.05 and d < bestDist and diff.Unit:Dot(aimDir) > 0.72 then
					-- garante linha de visao limpa (nao acerta inimigos atras de paredes)
					local los = workspace:Raycast(originPos, diff, rp)
					if not los or los.Instance:IsDescendantOf(targetChar) then
						bestDist, bestPos, bestChar = d, tPart.Position, targetChar
					end
				end
			end
		end
		if bestPos then return bestPos, bestChar, nil end

		local res = workspace:Raycast(originPos, aimDir * maxRange, rp)
		if res then return res.Position, nil, res.Normal end
		return originPos + aimDir * maxRange, nil, nil
	end

	local function findNearestMeleeTargets(c, originPos, radius)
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

	-- alvo esta fora do chao? (humanoid sem piso embaixo)
	local function isTargetAirborne(char)
		local h = char and char:FindFirstChildOfClass("Humanoid")
		return h ~= nil and h.FloorMaterial == Enum.Material.Air
	end

	-- bonus contextuais estilo ULTRAKILL (chamar ANTES do knockback, para ler o estado do alvo)
	local function awardContextBonuses(STATE, cu, now, targetChar, opts)
		opts = opts or {}
		if cu.airNow then
			Core.addStyleBonus("AIRSHOT", 120, PALETTE.GREEN_WING)
		end
		if targetChar and isTargetAirborne(targetChar) then
			Core.addStyleBonus("FIREWORKS", 150, PALETTE.GOLD_WING)
		end
		if STATE.slide.active then
			Core.addStyleBonus("SLIDE SHOT", 130, PALETTE.BLUE_WING)
		end
		if opts.pointBlank then
			Core.addStyleBonus("POINT BLANK", 200, PALETTE.SHOTGUN_ORANGE)
		end
		-- acerto logo apos trocar de arma: consome a janela uma unica vez
		if now < cu.swapBonusUntil then
			cu.swapBonusUntil = 0
			if cu.swapWasQuick then
				Core.addStyleBonus("QUICKDRAW", 220, PALETTE.PIERCER_BLUE)
			else
				Core.addStyleBonus("ARSENAL", 160, PALETTE.SHOTGUN_ORANGE)
			end
		end
	end

	-- ativa a furia; mostra ENRAGED so quando estava calmo
	local function triggerEnrage(cu, now)
		local wasCalm = now >= cu.enragedUntil
		cu.enragedUntil = now + 4.5
		if wasCalm then
			Core.addStyleBonus("ENRAGED", 200, PALETTE.RED_WING)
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
			WALK_SPEED = 17,
			SPRINT_SPEED = 35,
			ENABLE_AIR_MOVEMENT = true,
			JUMP_POWER = 52,
			AIR_GRAVITY_CANCEL = 0.30,
			GLIDE_GRAVITY_CANCEL = 0.56,
			GLIDE_MAX_FALL = 20,
			AIR_STRAFE_ACCEL = 44,
			AIR_DRAG = 0.36,
			DASH_JUMP_MULT = 0.96,
			WALL_JUMP_ENABLED = true,
			MAX_WALL_JUMPS = 3,
			WALL_JUMP_UP = 56,
			WALL_JUMP_PUSH = 48,
			SLAM_SPEED = 114,
			SLAM_STORAGE_JUMP = 116,
			HUD_UNIT_HEADER = "V2 // CLAIR DE LUNE UNIT",
			HUD_WEAPON_TITLE = "PIERCER REVOLVER",
			HUD_WEAPON_COLOR = PALETTE.PIERCER_BLUE,
			HUD_KEY_HINT = "[E] FIRE  [F] KNUCKLEBLASTER  [R] SWAP WEAPON",
			BGM_URL = "https://raw.githubusercontent.com/thatonexploiter/ultrakill-f3x/main/audio/versus.mp3",
			BGM_FILE = "v2_versus.mp3",
			BGM_FALLBACK_ID = "rbxassetid://5937551870",
			BGM_VOLUME = 0.45,
			HUD_PIP_COLOR = PALETTE.PIERCER_BLUE,
			MOBILE_PRIMARY_LABEL = "FIRE",
			MOBILE_PRIMARY_COLOR = PALETTE.PIERCER_BLUE,
			MOBILE_SECONDARY_LABEL = "BLAST",
			MOBILE_SECONDARY_COLOR = PALETTE.KNUCKLE_BLAST,
			MOBILE_TERTIARY_LABEL = "SWAP",
			MOBILE_TERTIARY_COLOR = PALETTE.SHOTGUN_ORANGE,
		},

		initState = function()
			local STATE = Core.getState()
			local cu = STATE.custom
			cu.weapon = "piercer"
			cu.fireAttack = { active = false, lastUsed = 0, startTime = 0, weapon = "piercer", charged = false, overcharge = false }
			cu.knuckleAttack = { active = false, lastUsed = 0, startTime = 0, hitTriggered = false, blastTriggered = false, ventTriggered = false, fistPos = nil, directChar = nil }
			cu.swap = { active = false, startTime = 0, target = "shotgun", flipped = false, duration = SWAP_DURATION }
			cu.enragedUntil = 0
			cu.wingColorKey = "GOLD"
			cu.accentKey = "CALM"
			cu.lastWingSyncAt = 0
			cu.heat = 0
			cu.pump = 0
			cu.drumSpin = 0
			cu.drumTarget = 0
			cu.rageSm = 0
			cu.wingKick = 0
			cu.fanSm = { 0, 0, 0, 0 }
			cu.sweepSm = { 24, 24, 24, 24 }
			cu.smPitch = 0
			cu.smYaw = 0
			cu.fpSway = 0
			cu.lastLandFx = 0
			cu.prevAir = false
			cu.prevSlam = false
			cu.prevVert = 0
			cu.lastStepT = nil
			cu.dyn = {}
			-- estado de combate frenetico
			cu.lastFire = { piercer = -10, shotgun = -10 } -- cooldown por arma (permite quick-swap cancel)
			cu.piercerCount = 0
			cu.chargeWindowUntil = 0
			cu.swapBonusUntil = 0
			cu.swapWasQuick = false
			cu.introUntil = 0
			cu.introStarted = false
			cu.introStartT = 0
			cu.airNow = false
			cu.lastSpeedline = 0
			cu.speedSide = 1
			cu.slideSm = 0
			cu.landKick = 0
			cu.wingPulsing = false
		end,

		buildModel = function(_, _, _, _, torsoInitCF)
			local specs = {}
			local chestCF = torsoInitCF * C(0, V2_CHEST_OFFSET, 0)
			local abdomenCF = torsoInitCF * C(0, V2_ABDOMEN_OFFSET, 0)
			local pelvisCF = torsoInitCF * C(0, V2_PELVIS_OFFSET, 0)
			local headInitCF = chestCF * C(0, 1.06 * S, -0.06 * S)

			local function push(kind, key, sp, origCF)
				specs[#specs + 1] = {
					kind = kind, key = key, partType = sp.partType, relCF = sp.relCF, origCF = origCF,
					origSize = sp.size, origColor = sp.color, origMaterial = sp.mat, origTrans = sp.trans or 0, origReflectance = 0,
					light = sp.light, lightColor = sp.lightColor, gunNeon = sp.gunNeon,
					tag = sp.tag, hot = sp.hot, spinBase = sp.spinBase, spinLocal = sp.spinLocal,
				}
			end

			for _, hp in ipairs(getV2HeadSpecs()) do
				push("v2head", nil, hp, headInitCF * hp.relCF)
			end

			local function addV2(kind, list, parentCF, key)
				for _, sp in ipairs(list) do
					push(kind, key, sp, parentCF * sp.relCF)
				end
			end

			addV2("v2chest", getV2ChestSpecs(), chestCF, "chest")
			addV2("v2chest", getV2AbdomenSpecs(), abdomenCF, "abdomen")
			addV2("v2chest", getV2PelvisSpecs(), pelvisCF, "pelvis")

			local shoulderL = chestCF * C(-1.12 * S, 0.24 * S, 0)
			local shoulderR = chestCF * C(1.12 * S, 0.24 * S, 0)
			local elbowL, elbowR = shoulderL * C(0, -V2_UPPER_ARM_LEN, 0), shoulderR * C(0, -V2_UPPER_ARM_LEN, 0)
			local wristL, wristR = elbowL * C(0, -V2_FOREARM_LEN, 0), elbowR * C(0, -V2_FOREARM_LEN, 0)

			addV2("v2upperArm", getV2UpperArmSpecs(true, -1), shoulderL, "lUpperArm")
			addV2("v2upperArm", getV2UpperArmSpecs(false, 1), shoulderR, "rUpperArm")
			addV2("v2forearm", getV2ForearmSpecs(true), elbowL, "lForearm")
			addV2("v2forearm", getV2ForearmSpecs(false), elbowR, "rForearm")
			addV2("v2hand", getV2HandSpecs(true), wristL, "lHand")
			addV2("v2hand", getV2HandSpecs(false), wristR, "rHand")

			local hipL = pelvisCF * C(-0.48 * S, V2_HIP_Y, 0)
			local hipR = pelvisCF * C(0.48 * S, V2_HIP_Y, 0)
			local kneeL, kneeR = hipL * C(0, -V2_THIGH_LEN, 0), hipR * C(0, -V2_THIGH_LEN, 0)
			local ankleL, ankleR = kneeL * C(0, -V2_SHIN_LEN, 0), kneeR * C(0, -V2_SHIN_LEN, 0)

			addV2("v2thigh", getV2ThighSpecs(), hipL, "lThigh")
			addV2("v2thigh", getV2ThighSpecs(), hipR, "rThigh")
			addV2("v2shin", getV2ShinSpecs(), kneeL, "lShin")
			addV2("v2shin", getV2ShinSpecs(), kneeR, "rShin")
			addV2("v2foot", getV2FootSpecs(), ankleL, "lFoot")
			addV2("v2foot", getV2FootSpecs(), ankleR, "rFoot")

			for _, cp in ipairs(getV2CoreSpecs()) do
				push("v2core", nil, cp, chestCF * cp.relCF)
			end

			local singleWing = getV2SingleWingParts()
			for _, side in ipairs({ -1, 1 }) do
				for wingIdx = 1, 4 do
					for _, wp in ipairs(singleWing) do
						local relCF = (side == -1) and mirrorRelCF(wp.relCF) or wp.relCF
						specs[#specs + 1] = {
							kind = "v2wing", side = side, wingIdx = wingIdx, partType = wp.partType, relCF = relCF,
							origCF = chestCF * relCF, origSize = wp.size, origColor = wp.color, origMaterial = wp.mat, origTrans = 0, origReflectance = 0,
							tag = wp.tag,
						}
					end
				end
			end

			for _, gp in ipairs(getPiercerGunSpecs()) do
				push("v2piercer", nil, gp, wristR * GUN_MOUNT_REL * gp.relCF)
			end

			for _, gp in ipairs(getShotgunSpecs()) do
				push("v2shotgun", nil, gp, PARK_CF)
			end

			-- orbe do Charged Beam: nasce estacionado em PARK_CF
			for _, op in ipairs(getChargeOrbSpecs()) do
				push("v2orb", nil, op, PARK_CF)
			end

			return specs
		end,

		onPrimary = function()
			local STATE = Core.getState()
			if not (STATE and STATE.alive) or STATE.isSettingUp then return end
			local cu = STATE.custom
			if cu.swap.active then return end
			local fa = cu.fireAttack
			local wpn = cu.weapon
			local now = os.clock()
			-- furia reduz levemente a recuperacao dos disparos
			local cdMul = (now < cu.enragedUntil) and ENRAGE_CD_MULT or 1
			local cd = ((wpn == "shotgun") and SHOTGUN_COOLDOWN or PIERCER_COOLDOWN) * cdMul
			-- cooldown por arma: o quick-swap cancela a recuperacao da arma anterior
			if fa.active or (now - cu.lastFire[wpn]) < cd then return end

			local c = Core.getChar()
			local hrp = c and c:FindFirstChild("HumanoidRootPart")
			if not hrp then return end

			cu.introUntil = 0
			fa.active, fa.lastUsed, fa.startTime, fa.weapon = true, now, now, wpn
			fa.charged, fa.overcharge = false, false
			cu.lastFire[wpn] = now

			local cam = workspace.CurrentCamera
			local rp = buildWorldRayParams(c)
			local maxRange = (wpn == "shotgun") and SHOTGUN_RANGE or PIERCER_RANGE
			local fallbackDir = (cam and cam.CFrame.LookVector) or hrp.CFrame.LookVector
			local origin = hrp.Position + V(0, 0.8 * S, 0) + fallbackDir * (1.8 * S)

			local gunRoot = cu.lastGunRoot
			if gunRoot then
				local muz = (wpn == "shotgun") and SHOTGUN_MUZZLE_LOCAL or PIERCER_MUZZLE_LOCAL
				origin = (gunRoot * muz).Position
			end

			local aimDir = resolveAimDir(cam, hrp, origin, maxRange, rp)

			if wpn == "piercer" then
				cu.piercerCount += 1
				-- Charged Beam: a cada 3o disparo ou logo apos Dash/Slide
				local charged = (cu.piercerCount % 3 == 0) or (now < cu.chargeWindowUntil)
				fa.charged = charged
				cu.chargeWindowUntil = 0

				local targetPos, targetChar, hitNormal = findAimTarget(c, origin, aimDir, PIERCER_RANGE, rp)
				local toTarget = targetPos - origin
				local shotDir = (toTarget.Magnitude > 0.1) and toTarget.Unit or aimDir
				local right = shotDir:Cross(Vector3.yAxis)
				right = (right.Magnitude > 0.05) and right.Unit or hrp.CFrame.RightVector

				local mid = origin:Lerp(targetPos, 0.5)
				if charged then
					-- feixe espesso azul + nucleo branco largo
					Core.fireDualBeams(origin, mid, targetPos, PALETTE.PIERCER_BLUE, PALETTE.PIERCER_BLUE, 0.62, 0.70, false, 0.34)
					Core.fireDualBeams(origin, targetPos + right * 0.30, targetPos - right * 0.30, PALETTE.BEAM_CORE, PALETTE.BEAM_CORE, 0.20, 0.20, false, 0.20)
				else
					Core.fireDualBeams(origin, mid, targetPos, PALETTE.PIERCER_BLUE, PALETTE.PIERCER_BLUE, 0.28, 0.34, false, 0.24)
					-- nucleo gemeo fino e branco convergindo no alvo
					Core.fireDualBeams(origin, targetPos + right * 0.22, targetPos - right * 0.22, PALETTE.BEAM_CORE, PALETTE.BEAM_CORE, 0.07, 0.07, false, 0.12)
				end

				-- ricochete / fagulhas no ponto de impacto
				local rl = charged and 1.6 or 1
				local rA, rB
				if hitNormal then
					local r = reflectDir(shotDir, hitNormal)
					rA, rB = coneDir(r, 7), coneDir(r, 16)
				else
					rA, rB = coneDir(-shotDir, 55), coneDir(-shotDir, 70)
				end
				Core.fireDualBeams(targetPos, targetPos + rA * 12 * rl, targetPos + rB * 7 * rl, PALETTE.PIERCER_BLUE, PALETTE.BEAM_CORE, 0.16, 0.10, false, 0.20)

				if charged then
					Core.playSFX("SHATTER", 1.2, 0.80, "PARRY")
					Core.playSFX("PUNCH", 0.55, 1.30, "PARRY")
					Core.spawnFlash(origin, PALETTE.BEAM_CORE, 1.2, 4.0, 0.10)
					Core.spawnFlash(origin, PALETTE.PIERCER_BLUE, 1.8, 6.4, 0.22)
					Core.spawnImpactFlash(targetPos, PALETTE.PIERCER_BLUE, 1.8, 8.0, 0.30)
					STATE.camShake = math.max(STATE.camShake, 0.50)
					STATE.fovKick = math.max(STATE.fovKick, 10)
					Core.triggerHitstop(targetChar and 0.09 or 0.05, PALETTE.PIERCER_BLUE)
				else
					Core.playSFX("SHATTER", 1.05, 0.95, "PARRY")
					Core.playSFX("PARRY", 0.45, 1.45)
					Core.spawnFlash(origin, PALETTE.BEAM_CORE, 0.7, 2.4, 0.07)
					Core.spawnFlash(origin, PALETTE.PIERCER_BLUE, 1.1, 4.0, 0.15)
					Core.spawnImpactFlash(targetPos, PALETTE.PIERCER_BLUE, 1.0, 4.8, 0.22)
					STATE.camShake = math.max(STATE.camShake, 0.35)
					STATE.fovKick = math.max(STATE.fovKick, 6)
				end
				cu.heat = math.max(cu.heat, charged and 1 or 0.85)
				cu.drumTarget += 60
				if targetChar then
					awardContextBonuses(STATE, cu, now, targetChar)
					if charged then
						Core.addStyleBonus("CHARGED BEAM", 320, PALETTE.PIERCER_BLUE)
						Core.applyF3XKnockback(targetChar, shotDir, CHARGED_KB)
					else
						Core.addStyleBonus("PIERCER BEAM", 210, PALETTE.PIERCER_BLUE)
						Core.applyF3XKnockback(targetChar, shotDir, PIERCER_KB)
					end
				end
			else
				local targetPos, targetChar = findAimTarget(c, origin, aimDir, SHOTGUN_RANGE, rp)
				local toTarget = targetPos - origin
				local baseDist = math.min(toTarget.Magnitude, SHOTGUN_RANGE)
				local shotDir = (toTarget.Magnitude > 0.1) and toTarget.Unit or aimDir
				local pointBlank = (targetChar ~= nil) and toTarget.Magnitude <= POINT_BLANK_DIST

				-- Core Blast / Overcharge: tiro logo apos o soco do Knuckleblaster ou durante Slam/mergulho
				local ka = cu.knuckleAttack
				local overcharge = STATE.slam.active or (ka.lastUsed > 0 and (ka.active or (now - ka.lastUsed) < CORE_BLAST_WINDOW))
				fa.overcharge = overcharge

				-- carga principal (par largo) + pares de pellets aleatorios dentro do cone
				local pelletLeft = targetPos + (hrp.CFrame.RightVector * -2.2)
				local pelletRight = targetPos + (hrp.CFrame.RightVector * 2.2)
				Core.fireDualBeams(origin, pelletLeft, pelletRight, PALETTE.SHOTGUN_ORANGE, PALETTE.YELLOW_NEON, overcharge and 0.52 or 0.34, overcharge and 0.32 or 0.20, false, 0.22)
				for i = 1, (overcharge and 5 or 3) do
					local spread = 6 + i * 1.8
					local dA, dB = coneDir(shotDir, spread), coneDir(shotDir, spread)
					local lenA = baseDist * (0.82 + math.random() * 0.22)
					local lenB = baseDist * (0.82 + math.random() * 0.22)
					Core.fireDualBeams(origin, origin + dA * lenA, origin + dB * lenB, PALETTE.SHOTGUN_ORANGE, PALETTE.YELLOW_NEON, 0.16, 0.12, false, 0.18)
				end

				Core.playSFX("PUNCH", 0.72, 1.15, "PARRY")
				Core.playSFX("SHATTER", 0.6, 0.7, "PARRY")
				if overcharge then
					Core.playSFX("SHATTER", 1.0, 0.55, "PARRY")
					Core.spawnFlash(origin, PALETTE.SHOTGUN_ORANGE, 2.2, 8.0, 0.26)
				else
					Core.spawnFlash(origin, PALETTE.SHOTGUN_ORANGE, 1.5, 5.6, 0.20)
				end
				Core.spawnFlash(origin + shotDir * (1.4 * S), PALETTE.YELLOW_NEON, 0.9, 3.4, 0.12)
				STATE.camShake = math.max(STATE.camShake, 0.62)
				STATE.fovKick = math.max(STATE.fovKick, 9)
				cu.heat = 1

				if overcharge then
					-- explosao laranja maior, aneis duplos, hitstop longo e knockback em area
					Core.spawnImpactFlash(targetPos, PALETTE.SHOTGUN_ORANGE, 3.0, 14.0, 0.36)
					Core.spawnShockwaveRing(targetPos, shotDir, PALETTE.SHOTGUN_ORANGE, 2.0, 20.0, 0.44)
					Core.spawnShockwaveRing(targetPos, V(0, 1, 0), PALETTE.YELLOW_NEON, 1.4, 16.0, 0.38)
					Core.triggerHitstop(0.16, PALETTE.SHOTGUN_ORANGE)
					STATE.fovKick = math.max(STATE.fovKick, 16)
					STATE.camShake = math.max(STATE.camShake, 1.0)
					local hitAny = false
					if targetChar then
						awardContextBonuses(STATE, cu, now, targetChar, { pointBlank = pointBlank })
						Core.applyF3XKnockback(targetChar, shotDir, CORE_BLAST_KB)
						hitAny = true
					end
					for _, hit in ipairs(findNearestMeleeTargets(c, targetPos, CORE_BLAST_RADIUS)) do
						if hit.char ~= targetChar then
							local dir = hit.hrp.Position - targetPos
							if dir.Magnitude < 0.1 then dir = shotDir end
							Core.applyF3XKnockback(hit.char, dir, SHOTGUN_KB)
							hitAny = true
						end
					end
					if hitAny then
						Core.addStyleBonus("CORE BLAST", 350, PALETTE.SHOTGUN_ORANGE)
					end
				else
					Core.spawnImpactFlash(targetPos, PALETTE.SHOTGUN_ORANGE, pointBlank and 2.2 or 1.4, pointBlank and 9.0 or 6.2, 0.24)
					if pointBlank then
						Core.triggerHitstop(0.09, PALETTE.SHOTGUN_ORANGE)
					end
					if targetChar then
						awardContextBonuses(STATE, cu, now, targetChar, { pointBlank = pointBlank })
						Core.addStyleBonus("CORE BUCKSHOT", 240, PALETTE.SHOTGUN_ORANGE)
						Core.applyF3XKnockback(targetChar, shotDir, SHOTGUN_KB)
					else
						local splashHits = findNearestMeleeTargets(c, targetPos, 8.5)
						if #splashHits > 0 then
							Core.addStyleBonus("CORE SPLASH", 160, PALETTE.SHOTGUN_ORANGE)
							for _, hit in ipairs(splashHits) do
								local dir = hit.hrp.Position - origin
								if dir.Magnitude < 0.1 then dir = shotDir end
								Core.applyF3XKnockback(hit.char, dir, SHOTGUN_KB)
							end
						end
					end
				end
			end
		end,

		onSecondary = function()
			local STATE = Core.getState()
			if not (STATE and STATE.alive) or STATE.isSettingUp then return end
			local cu = STATE.custom
			local ka = cu.knuckleAttack
			local now = os.clock()
			if ka.active or (now - ka.lastUsed) < KNUCKLE_COOLDOWN then return end
			cu.introUntil = 0
			ka.active, ka.lastUsed, ka.startTime = true, now, now
			ka.hitTriggered, ka.blastTriggered, ka.ventTriggered = false, false, false
			ka.fistPos, ka.directChar = nil, nil
		end,

		onTertiary = function()
			local STATE = Core.getState()
			if not (STATE and STATE.alive) or STATE.isSettingUp then return end
			local cu = STATE.custom
			if cu.swap.active then return end
			local now = os.clock()
			local fa = cu.fireAttack
			cu.introUntil = 0

			-- QUICK-SWAP CANCEL: trocar durante a recuperacao do tiro corta o cooldown restante
			local prev = cu.weapon
			local prevCD = ((prev == "shotgun") and SHOTGUN_COOLDOWN or PIERCER_COOLDOWN) * ((now < cu.enragedUntil) and ENRAGE_CD_MULT or 1)
			local quick = (prevCD - (now - cu.lastFire[prev])) > 0
			for w, baseCD in pairs({ piercer = PIERCER_COOLDOWN, shotgun = SHOTGUN_COOLDOWN }) do
				local remaining = baseCD * ((now < cu.enragedUntil) and ENRAGE_CD_MULT or 1) - (now - cu.lastFire[w])
				if remaining > 0 then
					cu.lastFire[w] -= remaining * SWAP_CANCEL_FRAC
				end
			end
			if quick then
				fa.active = false -- corta a animacao de recuo da arma anterior
			end

			local sw = cu.swap
			sw.active = true
			sw.startTime = now
			sw.flipped = false
			sw.duration = quick and SWAP_QUICK_DURATION or SWAP_DURATION
			sw.target = (prev == "piercer") and "shotgun" or "piercer"

			-- acerto logo apos a troca rende ARSENAL (ou QUICKDRAW se foi um quick-swap)
			cu.swapBonusUntil = now + sw.duration + QUICKSWAP_WINDOW
			cu.swapWasQuick = quick
			Core.playSFX("COIN_FLIP", 0.9, quick and 1.1 or 0.8, "PARRY")
		end,

		stepCharacter = function(_, c, hrp, hum, _, ctx)
			local STATE = Core.getState()
			local CONFIG = Core.getConfig()
			local cu = STATE.custom
			local now = ctx.now
			local inFP = ctx.inFP
			local cam = ctx.cam
			local isAir = ctx.isAir
			local sinW, cosW = ctx.sinW, ctx.cosW

			local t = STATE.time
			local dt = clamp(now - (cu.lastStepT or now), 0, 0.1)
			cu.lastStepT = now

			cu.airNow = isAir
			local vel = hrp.AssemblyLinearVelocity
			cu.landKick = math.max(cu.landKick - dt * 3, 0)
			cu.slideSm += (((STATE.slide.active and not isAir) and 1 or 0) - cu.slideSm) * dampK(9, dt)
			-- janela do Charged Beam: dash ou slide armam o proximo tiro do Piercer
			if STATE.dash.active or STATE.slide.active then
				cu.chargeWindowUntil = now + CHARGE_WINDOW
			end

			local idleWeight = clamp(1 - STATE.walkBlend, 0, 1) * (1 - STATE.airBlend)
			local realSoleDepth = (STATE.rigType == "R15") and (hum.HipHeight + hrp.Size.Y * 0.5) or 3.0
			local groundOffsetY = V2_SOLE_DEPTH - realSoleDepth

			-- rastreio de camera (bruto para o braco da arma, suavizado para a cabeca)
			local camPitch, camYawLocal = 0, 0
			if CONFIG.ENABLE_HEAD_AIM_TRACKING and cam then
				local camLocalLook = hrp.CFrame:VectorToObjectSpace(cam.CFrame.LookVector)
				camPitch = clamp(math.asin(clamp(camLocalLook.Y, -0.85, 0.85)) * 180 / math.pi, -45, 55)
				camYawLocal = clamp(math.atan2(-camLocalLook.X, -camLocalLook.Z) * 180 / math.pi, -35, 35)
			end
			cu.smPitch += (camPitch - cu.smPitch) * dampK(9, dt)
			cu.smYaw += (camYawLocal - cu.smYaw) * dampK(7, dt)
			local headPitch, headYaw = cu.smPitch, cu.smYaw

			-- reverencia de entrada (1-4: Clair de Lune): cancelada ao mover, pular, dar dash ou atacar
			if not cu.introStarted then
				cu.introStarted = true
				cu.introStartT = now
				cu.introUntil = now + INTRO_DURATION
			end
			local introW = 0
			if cu.introUntil > now then
				local moved = STATE.walkBlend > 0.08 or STATE.dash.active or STATE.slide.active
					or cu.knuckleAttack.active or cu.fireAttack.active or cu.swap.active
					or (isAir and (now - cu.introStartT) > 0.25)
				if moved then
					cu.introUntil = 0
				else
					local p = 1 - (cu.introUntil - now) / INTRO_DURATION
					introW = smoothstep(p / 0.35) * (1 - smoothstep((p - 0.65) / 0.35))
				end
			end

			-- troca de arma (flip no meio do giro)
			local sw = cu.swap
			local swapP = 0
			if sw.active then
				swapP = clamp((now - sw.startTime) / (sw.duration or SWAP_DURATION), 0, 1)
				if not sw.flipped and swapP >= 0.5 then
					sw.flipped = true
					cu.weapon = sw.target
					cu.swapFlash = true
				end
				if swapP >= 1 then sw.active = false end
			end
			local swapLift = math.sin(swapP * math.pi)

			-- estado de dash compartilhado (torso + asas)
			local dashEnv = 0
			if STATE.dash.active then
				local dEl = now - STATE.dash.startTime
				if dEl < CONFIG.DASH_DURATION then
					dashEnv = math.sin((dEl / CONFIG.DASH_DURATION) * math.pi)
				end
			end

			-- pulo extra / wall jump (impulso vertical subito no ar) e pouso
			local prevVert = cu.prevVert
			if isAir and cu.prevAir and (STATE.vertVel - prevVert) > 26 and not STATE.slam.active then
				cu.wingKick = 1
				Core.spawnFlash(hrp.Position, PALETTE.GREEN_WING, 0.8, 3.2, 0.14)
			end
			if cu.prevAir and not isAir and (now - cu.lastLandFx) > 0.30 then
				local feet = hrp.Position - V(0, math.max(realSoleDepth - 0.15, 0), 0)
				if cu.prevSlam then
					cu.lastLandFx = now
					Core.spawnImpactFlash(feet, PALETTE.KNUCKLE_BLAST, 2.4, 12.0, 0.30)
					Core.spawnShockwaveRing(feet, V(0, 1, 0), PALETTE.RED_WING, 1.6, 24.0, 0.42)
					Core.spawnShockwaveRing(feet, V(0, 1, 0), PALETTE.YELLOW_NEON, 1.0, 15.0, 0.34)
					STATE.camShake = math.max(STATE.camShake, 0.70)
					Core.triggerHitstop(0.07, PALETTE.RED_WING)
					cu.landKick = 1
					-- GROUND SLAM: onda radial arremessa os alvos proximos
					local slamHits = findNearestMeleeTargets(c, feet, SLAM_RADIUS)
					for _, h in ipairs(slamHits) do
						local dir = h.hrp.Position - feet
						if dir.Magnitude < 0.1 then dir = V(0, 1, 0) end
						Core.applyF3XKnockback(h.char, dir, SLAM_KB)
					end
					if #slamHits > 0 then
						Core.addStyleBonus("GROUND SLAM", 250, PALETTE.RED_WING)
						Core.addStyleBonus("LAUNCHED", 150, PALETTE.GOLD_WING)
					end
				elseif STATE.landRecover > 0.45 or prevVert < -58 then
					cu.lastLandFx = now
					Core.spawnImpactFlash(feet, PALETTE.SILVER_TRIM, 1.2, 6.0, 0.22)
					Core.spawnShockwaveRing(feet, V(0, 1, 0), PALETTE.SILVER_TRIM, 1.0, 11.0, 0.30)
					STATE.camShake = math.max(STATE.camShake, 0.30)
					cu.landKick = math.max(cu.landKick, 0.5)
				end
			end
			cu.prevAir = isAir
			cu.prevSlam = (STATE.slam.active and isAir) and true or false
			cu.prevVert = STATE.vertVel
			cu.wingKick = math.max(cu.wingKick - dt * 3.2, 0)

			-- estado de enrage suavizado + pulso
			local enraged = now < cu.enragedUntil
			cu.rageSm += ((enraged and 1 or 0) - cu.rageSm) * dampK(8, dt)
			local rageSm = cu.rageSm
			local pulse = 0.5 + 0.5 * math.sin(t * (4 + 14 * rageSm))

			-- aquecimento das armas / tambor
			local useShotgun = (cu.weapon == "shotgun")
			cu.heat = math.max(0, cu.heat - dt * (useShotgun and 0.55 or 0.9))
			cu.drumSpin += (cu.drumTarget - cu.drumSpin) * dampK(18, dt)

			-- ===== POSE BASE: duelo angulado + respiracao pesada =====
			local breathe = math.sin(t * 1.7)
			local weightShift = math.sin(t * 0.55)

			local torsoY = groundOffsetY + breathe * 0.04 * idleWeight + math.abs(sinW) * 0.16 * STATE.walkBlend * (1 + STATE.sprintBlend * 0.4) - STATE.landRecover * 0.30
			local idleYaw = (22 + weightShift * 2) * idleWeight
			local walkTwist = cosW * (6 + STATE.sprintBlend * 7) * STATE.walkBlend
			local torsoPitch = -STATE.localFwd * (8 + STATE.sprintBlend * 11) + (STATE.landRecover * -12) + STATE.airBlend * clamp(-STATE.vertVel * 0.35, -14, 16) - 3 * idleWeight + breathe * 0.8 * idleWeight
			local torsoRoll = -STATE.localStrafe * 9 - STATE.turnRate * 1.4 + (3 + weightShift * 1.8) * idleWeight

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
			if dashEnv > 0 then
				dashTilt, dashRoll = STATE.dash.localDir.Z * 26 * dashEnv, -STATE.dash.localDir.X * 26 * dashEnv
				torsoY -= 0.22 * dashEnv
			end

			local headRX = math.sin(t * 1.7 - 0.6) * 2.0 * idleWeight + headPitch * 0.70 - torsoPitch * 0.5
			local headRY = (math.sin(t * 0.9) * 5.0 + math.sin(t * 0.37) * 4.0) * idleWeight + headYaw * 0.75 - idleYaw * 0.70
			local headRZ = -torsoRoll * 0.4

			local stride = 34 + STATE.sprintBlend * 22
			local fwdC = clamp(STATE.localFwd, -1, 1.4)
			local lHipRX = (18 * idleWeight) + (sinW * stride * STATE.walkBlend * fwdC)
			local rHipRX = (-20 * idleWeight) - (sinW * stride * STATE.walkBlend * fwdC)
			local lHipRZ = (-6 * idleWeight) + (sinW * 24 * STATE.walkBlend * STATE.localStrafe)
			local rHipRZ = (7 * idleWeight) - (sinW * 24 * STATE.walkBlend * STATE.localStrafe)
			local lHipRY, rHipRY = 12 * idleWeight, -20 * idleWeight

			local lKneeRX = -8 - 8 * idleWeight - math.max(0, sinW) * (36 + STATE.sprintBlend * 20) * STATE.walkBlend
			local rKneeRX = -8 - 14 * idleWeight - math.max(0, -sinW) * (36 + STATE.sprintBlend * 20) * STATE.walkBlend
			local lAnkleRX = 4 + (sinW * 14 * STATE.walkBlend)
			local rAnkleRX = 4 - (sinW * 14 * STATE.walkBlend)

			if STATE.slide.active and not isAir then
				lHipRX, rHipRX = 64, -18
				lHipRZ, rHipRZ = -8, 12
				lKneeRX, rKneeRX = -18, -74
				lAnkleRX, rAnkleRX = -24, 18
			elseif STATE.airBlend > 0.01 then
				if STATE.slam.active then
					lHipRX = lerp(lHipRX, 64, STATE.airBlend)
					rHipRX = lerp(rHipRX, 70, STATE.airBlend)
					lHipRZ, rHipRZ = lerp(lHipRZ, -6, STATE.airBlend), lerp(rHipRZ, 6, STATE.airBlend)
					lKneeRX = lerp(lKneeRX, -98, STATE.airBlend)
					rKneeRX = lerp(rKneeRX, -106, STATE.airBlend)
					lAnkleRX, rAnkleRX = lerp(lAnkleRX, 28, STATE.airBlend), lerp(rAnkleRX, 28, STATE.airBlend)
				elseif STATE.isGliding then
					lHipRX = lerp(lHipRX, 16, STATE.airBlend)
					rHipRX = lerp(rHipRX, 26, STATE.airBlend)
					lHipRZ, rHipRZ = lerp(lHipRZ, -10, STATE.airBlend), lerp(rHipRZ, 10, STATE.airBlend)
					lKneeRX = lerp(lKneeRX, -26, STATE.airBlend)
					rKneeRX = lerp(rKneeRX, -44, STATE.airBlend)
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

			-- braco esquerdo (knuckleblaster) em guarda alta no idle; direito mira a arma
			local lArmRX = (30 + math.sin(t * 1.7 + 0.5) * 2.5) * idleWeight - (sinW * (26 + STATE.sprintBlend * 24) * STATE.walkBlend)
			local lArmRY = 14 * idleWeight
			local lArmRZ = (-12 - math.sin(t * 1.7) * 1.5) * idleWeight - STATE.airBlend * 28

			local rArmRX = (80 + math.sin(t * 1.7) * 2.0) * idleWeight + (34 + cosW * 8) * STATE.walkBlend + (STATE.sprintBlend * 14) + camPitch * 0.7
			local rArmRY = (-12 * idleWeight) + camYawLocal * 0.35
			local rArmRZ = 6 * idleWeight + STATE.airBlend * 16
			local lElbowRX, rElbowRX = lerp(26, 84, idleWeight), 18
			local lWristRX, lWristRY, lWristRZ = 0, 0, 0
			local rWristRX, rWristRY, rWristRZ = 0, 0, 0
			local torsoYawMod = 0

			if STATE.isGliding and isAir then
				lArmRX, lArmRZ, lElbowRX = -16, -42, 16
			elseif STATE.slam.active and isAir then
				lArmRX, lArmRZ, lElbowRX = 48, -12, 64
				rArmRX, rElbowRX = 54 + camPitch * 0.4, 58
			end

			-- animacao de troca de arma (braco levanta e dobra durante o giro)
			if swapLift > 0 then
				rArmRX += 14 * swapLift
				rElbowRX += 22 * swapLift
			end

			-- reverencia de entrada: torso inclinado, cabeca baixa, braco da arma recolhido no peito
			if introW > 0 then
				torsoPitch -= 24 * introW
				idleYaw *= (1 - 0.6 * introW)
				headRX -= 10 * introW
				headRZ += 5 * introW
				lArmRX = lerp(lArmRX, -30, introW)
				lArmRZ = lerp(lArmRZ, -4, introW)
				lElbowRX = lerp(lElbowRX, 40, introW)
				rArmRX = lerp(rArmRX, 50, introW)
				rArmRZ = lerp(rArmRZ, -25, introW)
				rElbowRX = lerp(rElbowRX, 105, introW)
				lHipRX, rHipRX = lerp(lHipRX, 4, introW), lerp(rHipRX, -4, introW)
				lHipRY, rHipRY = lerp(lHipRY, 0, introW), lerp(rHipRY, 0, introW)
			end

			-- ===== KNUCKLEBLASTER: pistoes + brilho =====
			local ka = cu.knuckleAttack
			local ekn = now - ka.lastUsed
			local knPiston, knGlow = 0, 0.22 + 0.06 * math.sin(t * 2.2)
			if ka.lastUsed > 0 then
				if ekn < 0.11 then
					local k = easeOutQuad(ekn / 0.11)
					knPiston, knGlow = -k, lerp(0.30, 0.80, k)
				elseif ekn < 0.30 then
					local k = easeOutQuad((ekn - 0.11) / 0.19)
					knPiston, knGlow = lerp(-1, 1.15, k), 1
				elseif ekn < 1.30 then
					local k = easeOutQuad((ekn - 0.30) / 1.00)
					knPiston, knGlow = lerp(1.15, 0, k), lerp(1, 0.22, k)
				end
			end

			if ka.active then
				local el = now - ka.startTime
				-- triggers garantidos mesmo sob queda de FPS
				if not ka.hitTriggered and el >= 0.14 then
					ka.hitTriggered = true
					local fistWorld = (hrp.CFrame * C(-1.1 * S, 0.5 * S, -2.6 * S)).Position
					ka.fistPos = fistWorld
					local hits = findNearestMeleeTargets(c, fistWorld, KNUCKLE_RANGE)
					if #hits > 0 then
						ka.directChar = hits[1].char
						triggerEnrage(cu, now)
						Core.playSFX("PARRY", 0.78, 1.15)
						Core.triggerHitstop(0.13, PALETTE.KNUCKLE_BLAST)
						Core.spawnImpactFlash(fistWorld, PALETTE.KNUCKLE_BLAST, 1.8, 9.0, 0.30)
						Core.spawnShockwaveRing(fistWorld, hrp.CFrame.LookVector, PALETTE.KNUCKLE_BLAST, 1.4, 12.0, 0.32)
						Core.addStyleBonus("KNUCKLEBLASTER", 300, PALETTE.KNUCKLE_BLAST)
						awardContextBonuses(STATE, cu, now, hits[1].char)
						for i, h in ipairs(hits) do
							local kbPower = (i == 1) and KNUCKLE_DIRECT_KB or KNUCKLE_AOE_KB
							local dir = h.hrp.Position - hrp.Position
							if dir.Magnitude < 0.1 then dir = hrp.CFrame.LookVector end
							Core.applyF3XKnockback(h.char, dir, kbPower)
						end
					else
						Core.playSFX("PUNCH", 0.75, 1.1, "PARRY")
						Core.spawnImpactFlash(fistWorld, PALETTE.KNUCKLE_BLAST, 1.2, 6.5, 0.24)
						Core.spawnShockwaveRing(fistWorld, hrp.CFrame.LookVector, PALETTE.KNUCKLE_BLAST, 1.0, 8.5, 0.26)
					end
				end

				if not ka.blastTriggered and el >= 0.36 then
					ka.blastTriggered = true
					local bp = ka.fistPos or (hrp.CFrame * C(-1.1 * S, 0.5 * S, -2.6 * S)).Position
					local fwd = hrp.CFrame.LookVector
					Core.playSFX("SHATTER", 0.85, 0.65, "COIN_FLIP")
					Core.spawnImpactFlash(bp, PALETTE.KNUCKLE_BLAST, 2.6, 14.0, 0.34)
					Core.spawnShockwaveRing(bp, fwd, PALETTE.KNUCKLE_BLAST, 2.2, 22.0, 0.46)
					Core.spawnShockwaveRing(bp, V(0, 1, 0), PALETTE.YELLOW_NEON, 1.4, 15.0, 0.38)
					STATE.camShake = math.max(STATE.camShake, 0.62)
					STATE.fovKick = math.max(STATE.fovKick, 7)
					local blasted = 0
					for _, h in ipairs(findNearestMeleeTargets(c, bp, KNUCKLE_BLAST_RADIUS)) do
						if h.char ~= ka.directChar then
							local dir = h.hrp.Position - bp
							if dir.Magnitude < 0.1 then dir = fwd end
							Core.applyF3XKnockback(h.char, dir, KNUCKLE_AOE_KB)
							blasted += 1
						end
					end
					if blasted > 0 then
						Core.addStyleBonus("SHOCKWAVE", 120 + 60 * math.min(blasted, 3), PALETTE.KNUCKLE_BLAST)
					end
				end

				if el < 0.11 then
					local k = easeOutQuad(el / 0.11)
					lArmRX, lArmRY, lArmRZ = lerp(lArmRX, -46, k), lerp(lArmRY, 28, k), lerp(lArmRZ, -26, k)
					torsoYawMod -= 26 * k
				elseif el < 0.30 then
					local k = easeOutBack(clamp((el - 0.11) / 0.19, 0, 1))
					lArmRX, lArmRY, lArmRZ = lerp(-46, 102, k), lerp(28, -16, k), lerp(-26, 8, k)
					lElbowRX = lerp(lElbowRX, 6, k)
					lWristRX = lerp(lWristRX, 14, k)
					rArmRX = lerp(rArmRX, 14, k)
					torsoYawMod += 36 * k
					torsoPitch -= 14 * k
				elseif el < 0.56 then
					local k = easeOutQuad((el - 0.30) / 0.26)
					lArmRX, lArmRY, lArmRZ = lerp(102, lArmRX, k), lerp(-16, lArmRY, k), lerp(8, lArmRZ, k)
					lElbowRX = lerp(6, lElbowRX, k)
					lWristRX = lerp(14, 0, k)
					rArmRX = lerp(14, rArmRX, k)
					torsoYawMod += 36 * (1 - k)
					torsoPitch -= 14 * (1 - k)
				else
					ka.active = false
				end
			end

			-- ===== DISPARO: recuo em duas fases (sem snap de entrada/saida) =====
			local fa = cu.fireAttack
			local fpRecoil = 0
			cu.pump = 0
			if fa.active then
				local el = now - fa.startTime
				local isShot = (fa.weapon == "shotgun")
				local totalDur = isShot and 0.36 or (fa.charged and 0.32 or 0.24)
				if el < totalDur then
					local fireBlend = pulseEnv(el, 0.04, totalDur - 0.04)
					local aimArmRX = 92 + camPitch * 0.65
					if isShot then
						local kick = pulseEnv(el, 0.07, 0.20)
						local rack = (el > 0.12) and math.sin(clamp((el - 0.12) / 0.22, 0, 1) * math.pi) or 0
						local om = fa.overcharge and 1.3 or 1
						rArmRX = lerp(rArmRX, aimArmRX, fireBlend) + 46 * kick * om
						rElbowRX = lerp(rElbowRX, 16, fireBlend) + 26 * kick * om + 18 * rack
						rWristRX = 22 * kick * om - 8 * rack
						torsoPitch += 6 * kick * om
						cu.pump = rack
						fpRecoil = 34 * kick * om + 8 * rack
					else
						local snap = pulseEnv(el, 0.045, 0.14)
						local cm = fa.charged and 1.45 or 1
						rArmRX = lerp(rArmRX, aimArmRX, fireBlend) + 18 * snap * cm
						rElbowRX = lerp(rElbowRX, 18, fireBlend) + 10 * snap * cm
						rWristRX = 34 * snap * cm
						fpRecoil = 24 * snap * cm
					end
				else
					fa.active = false
				end
			end

			-- ===== CADEIA DE CFRAMES =====
			local torsoCF = hrp.CFrame * C(0, torsoY, 0) * angles(torsoPitch + dashTilt, idleYaw + walkTwist + torsoYawMod, torsoRoll + dashRoll)
			local chestCF = torsoCF * C(0, V2_CHEST_OFFSET + breathe * 0.014 * S * idleWeight, 0) * angles(breathe * 1.1 * idleWeight, 0, 0)
			local abdomenCF = torsoCF * C(0, V2_ABDOMEN_OFFSET, 0) * angles(torsoPitch * 0.3, -walkTwist * 0.35, torsoRoll * 0.25)
			local pelvisCF = torsoCF * C(0, V2_PELVIS_OFFSET, 0) * angles(-torsoPitch * 0.18, 0, -torsoRoll * 0.35)

			local shoulderLCF = chestCF * C(-1.12 * S, 0.24 * S, 0) * angles(lArmRX, lArmRY, lArmRZ)
			local shoulderRCF = chestCF * C(1.12 * S, 0.24 * S, 0) * angles(rArmRX, rArmRY, rArmRZ)
			local elbowLCF = shoulderLCF * C(0, -V2_UPPER_ARM_LEN, 0) * angles(lElbowRX, 0, 0)
			local elbowRCF = shoulderRCF * C(0, -V2_UPPER_ARM_LEN, 0) * angles(rElbowRX, 0, 0)
			local wristLCF = elbowLCF * C(0, -V2_FOREARM_LEN, 0) * angles(lWristRX, lWristRY, lWristRZ)
			local wristRCF = elbowRCF * C(0, -V2_FOREARM_LEN, 0) * angles(rWristRX, rWristRY, rWristRZ)

			local hipLCF = pelvisCF * C(-0.48 * S, V2_HIP_Y, 0) * angles(lHipRX, lHipRY, lHipRZ)
			local hipRCF = pelvisCF * C(0.48 * S, V2_HIP_Y, 0) * angles(rHipRX, rHipRY, rHipRZ)
			local kneeLCF = hipLCF * C(0, -V2_THIGH_LEN, 0) * angles(lKneeRX, 0, 0)
			local kneeRCF = hipRCF * C(0, -V2_THIGH_LEN, 0) * angles(rKneeRX, 0, 0)
			local ankleLCF = kneeLCF * C(0, -V2_SHIN_LEN, 0) * angles(lAnkleRX, 0, 0)
			local ankleRCF = kneeRCF * C(0, -V2_SHIN_LEN, 0) * angles(rAnkleRX, 0, 0)

			-- ventilacao do knuckleblaster apos o impacto (inclusive se acabou de finalizar)
			if ka.lastUsed > 0 and not ka.ventTriggered and (now - ka.startTime) >= 0.40 then
				ka.ventTriggered = true
				local ventPos = (elbowLCF * C(0, -0.35 * S, 0.5 * S)).Position
				Core.spawnFlash(ventPos, EXTRA.HOT_WHITE, 0.5, 2.0, 0.22)
				Core.spawnFlash(ventPos, PALETTE.SHOTGUN_ORANGE, 0.8, 2.8, 0.30)
			end

			-- ===== VIEWMODEL EM PRIMEIRA PESSOA =====
			if inFP and cam and STATE.fpArms then
				local sprint = STATE.sprintBlend
				cu.fpSway += (clamp(-STATE.turnRate * 0.010, -0.10, 0.10) - cu.fpSway) * dampK(8, dt)
				local bobX = cosW * 0.035 * STATE.walkBlend
				local bobY = math.abs(sinW) * 0.045 * STATE.walkBlend
				local idleBreath = breathe * 0.012 * idleWeight
				local landDip = STATE.landRecover * 0.18

				-- recuo/balanco cinetico: dash empurra e inclina, slide deita de lado, slam amassa no pouso
				local dashX = STATE.dash.localDir.X
				local camBase = cam.CFrame
					* C(cu.fpSway - dashX * 0.06 * dashEnv,
						-0.98 * S - landDip + idleBreath - sprint * 0.05 - cu.slideSm * 0.07 - cu.landKick * 0.22,
						0.12 - sprint * 0.10 + dashEnv * 0.14 + cu.landKick * 0.10)
					* angles(-sprint * 6 + dashEnv * 4 + cu.landKick * 10, 0,
						sprint * 7 - cu.fpSway * 40 + cu.slideSm * 9 - dashX * 8 * dashEnv)

				-- envelope do soco: recua, projeta, volta
				local pr = 0
				if ka.active then
					local el = now - ka.startTime
					if el < 0.11 then
						pr = -0.4 * easeOutQuad(el / 0.11)
					elseif el < 0.30 then
						pr = lerp(-0.4, 1.0, easeOutBack(clamp((el - 0.11) / 0.19, 0, 1)))
					elseif el < 0.56 then
						pr = lerp(1.0, 0, easeOutQuad((el - 0.30) / 0.26))
					end
				end

				shoulderRCF = camBase * C(0.44 * S + bobX, 0.12 - bobY - 0.28 * swapLift, 0.22) * angles(58 + fpRecoil * 0.5 - 12 * swapLift, 26, -14)
				elbowRCF = shoulderRCF * C(0, -V2_UPPER_ARM_LEN, 0) * angles(52 + fpRecoil, 0, 6)
				wristRCF = elbowRCF * C(0, -V2_FOREARM_LEN, 0) * angles(-46 + fpRecoil * 0.4 + rWristRX * 0.5, 8, -10)

				shoulderLCF = camBase * C(-0.44 * S - bobX + 0.50 * pr, 0.10 - bobY + 0.42 * pr, 0.18 - 1.15 * pr) * angles(62 + 30 * pr, -24 + 26 * pr, 14 - 16 * pr)
				elbowLCF = shoulderLCF * C(0, -V2_UPPER_ARM_LEN, 0) * angles(46 - 42 * pr, 0, -8)
				wristLCF = elbowLCF * C(0, -V2_FOREARM_LEN, 0) * angles(-38 + 20 * pr, -6, 10)
			end

			local J = {
				lUpperArm = shoulderLCF, rUpperArm = shoulderRCF,
				lForearm = elbowLCF, rForearm = elbowRCF,
				lHand = wristLCF, rHand = wristRCF,
				lThigh = hipLCF, rThigh = hipRCF,
				lShin = kneeLCF, rShin = kneeRCF,
				lFoot = ankleLCF, rFoot = ankleRCF,
			}

			local cfs = {
				chest = chestCF, abdomen = abdomenCF, pelvis = pelvisCF,
				["Torso"] = torsoCF,
				["Head"] = chestCF * C(0, 1.06 * S, -0.06 * S) * angles(headRX, headRY, headRZ),
				["Left Arm"] = wristLCF,
				["Right Arm"] = wristRCF,
				["Left Leg"] = ankleLCF,
				["Right Leg"] = ankleRCF,
			}

			-- ===== CORES / BRILHOS DINAMICOS =====
			local d = cu.dyn
			local accentBase = PALETTE.YELLOW_NEON:Lerp(EXTRA.RAGE_TRIM, rageSm)
			d.accentCol = accentBase:Lerp(EXTRA.HOT_WHITE, 0.10 * pulse * (0.4 + rageSm))
			d.eyeCol = accentBase:Lerp(EXTRA.HOT_WHITE, 0.10 + 0.30 * pulse * (0.35 + 0.65 * rageSm))
			d.eyeBright = 1.1 + 0.5 * pulse + 2.2 * rageSm

			local thrustLevel = clamp(
				STATE.airBlend * 0.55 + STATE.sprintBlend * 0.35
				+ (STATE.dash.active and 0.8 or 0)
				+ ((STATE.slam.active and isAir) and 0.6 or 0)
				+ (STATE.slide.active and 0.4 or 0), 0, 1)
			d.thrustCol = EXTRA.THRUST_DIM:Lerp(EXTRA.THRUST_HOT:Lerp(EXTRA.THRUST_RAGE, rageSm), thrustLevel)

			d.knGlowCol = EXTRA.KNUCKLE_DIM:Lerp(PALETTE.KNUCKLE_BLAST, clamp(knGlow * 1.4, 0, 1)):Lerp(EXTRA.KNUCKLE_HOT, clamp((knGlow - 0.7) / 0.3, 0, 1))
			d.knShellCol = EXTRA.SHELL_DIM:Lerp(PALETTE.SHOTGUN_ORANGE, clamp(knGlow * 1.3, 0, 1)):Lerp(EXTRA.HOT_WHITE, clamp((knGlow - 0.8) / 0.2, 0, 1) * 0.8)

			local curCD = (useShotgun and SHOTGUN_COOLDOWN or PIERCER_COOLDOWN) * (enraged and ENRAGE_CD_MULT or 1)
			local chargeFrac = clamp((now - cu.lastFire[cu.weapon]) / curCD, 0, 1)
			d.charge = chargeFrac
			d.heat = cu.heat
			d.pump = cu.pump
			d.drumSpin = cu.drumSpin

			-- ===== APLICACAO NAS PARTES =====
			local B = STATE.buckets
			local fpBodyHide = inFP and 1 or 0

			for _, hp in ipairs(B.v2head or {}) do
				if hp.part and hp.part.Parent then
					hp.targetCF = cfs["Head"] * hp.relCF
					hp.part.CFrame = hp.targetCF
					hp.part.LocalTransparencyModifier = fpBodyHide
					if hp.tag then applyDyn(hp, d) end
				end
			end

			for _, cp in ipairs(B.v2chest or {}) do
				if cp.part and cp.part.Parent and cfs[cp.key] then
					cp.targetCF = cfs[cp.key] * cp.relCF
					cp.part.CFrame = cp.targetCF
					cp.part.LocalTransparencyModifier = fpBodyHide
					if cp.tag then applyDyn(cp, d) end
				end
			end

			for _, kind in ipairs({ "v2upperArm", "v2forearm", "v2hand", "v2thigh", "v2shin", "v2foot" }) do
				for _, jp in ipairs(B[kind] or {}) do
					if jp.part and jp.part.Parent and J[jp.key] then
						local joint = J[jp.key]
						local off = jp.tag and knuckleOffset(jp.tag, knPiston) or nil
						if off then joint = joint * off end
						jp.targetCF = joint * jp.relCF
						jp.part.CFrame = jp.targetCF
						local hide = false
						if inFP then
							if STATE.fpArms then
								local isArm = (jp.key == "rUpperArm" or jp.key == "rForearm" or jp.key == "rHand"
									or jp.key == "lUpperArm" or jp.key == "lForearm" or jp.key == "lHand")
								hide = not isArm
							else
								hide = true
							end
						end
						jp.part.LocalTransparencyModifier = hide and 1 or 0
						if jp.tag then applyDyn(jp, d) end
					end
				end
			end

			-- arma na mao (com giro de equipar durante a troca)
			local swapCF = ID_CF
			if swapP > 0 then
				local s = smoothstep(swapP)
				swapCF = C(0, 0, -0.30 * S * swapLift)
					* C(0, -0.70 * S, -0.20 * S) * angles(360 * s, 0, 0) * C(0, 0.70 * S, 0.20 * S)
			end
			local gunRoot = wristRCF * GUN_MOUNT_REL * swapCF
			cu.lastGunRoot = gunRoot
			local gunHide = (inFP and not STATE.fpArms) and 1 or 0

			if cu.swapFlash then
				cu.swapFlash = false
				Core.spawnFlash(gunRoot.Position, useShotgun and PALETTE.SHOTGUN_ORANGE or PALETTE.PIERCER_BLUE, 0.6, 2.4, 0.14)
			end

			for _, gp in ipairs(B.v2piercer or {}) do
				if gp.part and gp.part.Parent then
					if useShotgun then
						gp.targetCF = PARK_CF
						gp.part.CFrame = PARK_CF
					else
						gp.targetCF = gunPartCF(gp, gunRoot, d)
						gp.part.CFrame = gp.targetCF
						gp.part.LocalTransparencyModifier = gunHide
						if gp.tag then applyDyn(gp, d) end
					end
				end
			end

			for _, gp in ipairs(B.v2shotgun or {}) do
				if gp.part and gp.part.Parent then
					if useShotgun then
						gp.targetCF = gunPartCF(gp, gunRoot, d)
						gp.part.CFrame = gp.targetCF
						gp.part.LocalTransparencyModifier = gunHide
						if gp.tag then applyDyn(gp, d) end
					else
						gp.targetCF = PARK_CF
						gp.part.CFrame = PARK_CF
					end
				end
			end

			-- orbe azul do Charged Beam na ponta do cano (armado ou durante o disparo); senao PARK_CF
			local orbArmed = (not useShotgun) and swapP <= 0 and (now < cu.chargeWindowUntil or (cu.piercerCount + 1) % 3 == 0)
			local orbFlash = (fa.active and fa.charged) and pulseEnv(now - fa.startTime, 0.05, 0.18) or 0
			local orbLevel = math.max(orbArmed and (0.45 + 0.12 * math.sin(t * 14)) or 0, orbFlash)
			local orbCF = gunRoot * PIERCER_MUZZLE_LOCAL * C(0, -0.14 * S, 0)
			for _, op in ipairs(B.v2orb or {}) do
				if op.part and op.part.Parent then
					if orbLevel > 0.02 and not useShotgun then
						op.targetCF = orbCF
						op.part.CFrame = orbCF
						op.part.LocalTransparencyModifier = gunHide
						local k = (op.tag == "orbShell") and (0.55 + 1.5 * orbLevel) or (0.5 + 1.1 * orbLevel)
						local sz = op.origSize * k
						if (op.part.Size - sz).Magnitude > 0.01 then op.part.Size = sz end
						if op.tag == "orbShell" then
							setColor(op.part, PALETTE.PIERCER_BLUE:Lerp(PALETTE.BEAM_CORE, orbFlash * 0.6))
							setLight(op, 1 + 3 * orbLevel, nil)
						end
					else
						op.targetCF = PARK_CF
						op.part.CFrame = PARK_CF
						if op.tag == "orbShell" then
							setLight(op, 0, nil)
						end
					end
				end
			end

			for _, cp in ipairs(B.v2core or {}) do
				if cp.part and cp.part.Parent then
					cp.targetCF = chestCF * cp.relCF
					cp.part.CFrame = cp.targetCF
					cp.part.LocalTransparencyModifier = fpBodyHide
					if cp.tag then applyDyn(cp, d) end
				end
			end

			-- ===== COR DAS ASAS + TRIMS (sync discreto e com throttle) =====
			local wantedKey, wantedCol = "GOLD", PALETTE.GOLD_WING
			if enraged or (STATE.slam.active and isAir) then
				wantedKey, wantedCol = "RED", PALETTE.RED_WING
			elseif STATE.dash.active or STATE.slide.active or STATE.isGliding or isAir then
				wantedKey, wantedCol = "GREEN", PALETTE.GREEN_WING
			elseif math.abs(STATE.localStrafe) > 0.45 then
				wantedKey, wantedCol = "BLUE", PALETTE.BLUE_WING
			end
			local wantedAccent = enraged and "RAGE" or "CALM"

			if (wantedKey ~= cu.wingColorKey or wantedAccent ~= cu.accentKey) and (now - cu.lastWingSyncAt) >= 0.16 then
				cu.wingColorKey, cu.accentKey, cu.lastWingSyncAt = wantedKey, wantedAccent, now
				local colorPayload = {}
				for _, wp in ipairs(B.v2wing or {}) do
					if wp.tag == "wingNeon" and wp.part and wp.part.Parent then
						wp.part.Color = wantedCol
						colorPayload[#colorPayload + 1] = { Part = wp.part, Color = wantedCol, UnionColoring = true }
					end
				end
				local accCol = enraged and EXTRA.RAGE_TRIM or PALETTE.YELLOW_NEON
				for _, kindName in ipairs({ "v2head", "v2chest", "v2core", "v2forearm" }) do
					for _, sp in ipairs(B[kindName] or {}) do
						if (sp.tag == "accent" or sp.tag == "eyeGlow") and sp.part and sp.part.Parent then
							sp.part.Color = accCol
							colorPayload[#colorPayload + 1] = { Part = sp.part, Color = accCol, UnionColoring = true }
						end
					end
				end
				if #colorPayload > 0 then Core.syncPartColor(colorPayload) end
			end

			-- ===== ASAS: leque escalonado por pena =====
			local baseFan = { 48, 18, -14, -46 }
			local fanMul = { 0.85, 1.0, 1.15, 1.3 }
			local fanRate = { 15, 12, 9.5, 7.5 }
			local sweepRate = { 14, 11, 8.5, 6.5 }
			local glideActive = STATE.isGliding and isAir
			local slamActive = STATE.slam.active and isAir

			-- ===== SPEEDLINES (finas, curtas, com throttle) + FOV DINAMICO =====
			local speedMag = vel.Magnitude
			if (STATE.dash.active or cu.wingKick > 0.35 or slamActive) and speedMag > 14 and (now - cu.lastSpeedline) >= SPEEDLINE_INTERVAL then
				cu.lastSpeedline = now
				cu.speedSide = -cu.speedSide
				local back = -vel.Unit
				local src
				if slamActive then
					src = (cu.speedSide < 0) and ankleLCF.Position or ankleRCF.Position
				else
					src = (chestCF * C(cu.speedSide * 1.6 * S, 0.15 * S, 1.0 * S)).Position
				end
				local jitter = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 0.7
				local len1, len2 = 3.2 + math.random() * 2.4, 2.2 + math.random() * 2.0
				Core.fireDualBeams(src, src + back * len1 + jitter, src + back * len2 - jitter,
					slamActive and PALETTE.RED_WING or PALETTE.GREEN_WING, EXTRA.HOT_WHITE, 0.05, 0.04, false, 0.10)
			end

			if slamActive then
				STATE.fovKick = math.max(STATE.fovKick, 6 + clamp(math.abs(STATE.vertVel) / 120, 0, 1) * 4)
			elseif STATE.dash.active then
				STATE.fovKick = math.max(STATE.fovKick, 5 + dashEnv * 4)
			elseif STATE.slide.active and not isAir then
				STATE.fovKick = math.max(STATE.fovKick, 3 + clamp(speedMag / 60, 0, 1) * 1.5)
			elseif cu.wingKick > 0.3 then
				STATE.fovKick = math.max(STATE.fovKick, 4)
			end

			local flareTarget = STATE.sprintBlend * 16 + STATE.airBlend * 22
				+ (glideActive and 26 or 0) + (slamActive and -18 or 0)
				+ (ka.active and 16 or 0) + (fa.active and 10 or 0)
				+ dashEnv * 30 + (STATE.slide.active and -12 or 0)
				+ cu.wingKick * 34 + rageSm * (4 + 6 * pulse) + introW * 18
			local sweepTarget = 24 + STATE.walkBlend * 10 + STATE.sprintBlend * 24 + STATE.airBlend * 12
				+ dashEnv * 34 + (glideActive and -12 or 0) + (slamActive and 22 or 0)
				+ (STATE.slide.active and 30 or 0) - cu.wingKick * 16 - introW * 10

			local wingRoots = {}
			for idx = 1, 4 do
				cu.fanSm[idx] += (flareTarget * fanMul[idx] - cu.fanSm[idx]) * dampK(fanRate[idx], dt)
				cu.sweepSm[idx] += (sweepTarget - cu.sweepSm[idx]) * dampK(sweepRate[idx], dt)
			end
			for _, side in ipairs({ -1, 1 }) do
				wingRoots[side] = {}
				for idx = 1, 4 do
					local breath = glideActive
						and (math.sin(STATE.time * 22 - idx * 0.45) * 4.5)
						or (math.sin(STATE.time * 2.8 - idx * 0.45) * (3.0 + STATE.walkBlend * 2.5))
					wingRoots[side][idx] = chestCF * C(side * 0.38 * S, (0.50 - (idx - 1) * 0.21) * S, 0.78 * S)
						* angles(0, -cu.sweepSm[idx] * side, (baseFan[idx] + cu.fanSm[idx] + breath) * side)
				end
			end

			local wingRageCol = PALETTE.RED_WING:Lerp(EXTRA.HOT_WHITE, 0.22 * pulse)
			local pulseWings = enraged and cu.wingColorKey == "RED"
			-- saiu do enrage ainda com asas vermelhas (ex.: Slam): volta exatamente para RED_WING
			local restoreWings = (not pulseWings) and cu.wingPulsing and cu.wingColorKey == "RED"
			for _, wp in ipairs(B.v2wing or {}) do
				if wp.part and wp.part.Parent then
					wp.targetCF = wingRoots[wp.side][wp.wingIdx] * wp.relCF
					wp.part.CFrame = wp.targetCF
					wp.part.LocalTransparencyModifier = fpBodyHide
					if wp.tag == "wingNeon" then
						if pulseWings then
							setColor(wp.part, wingRageCol)
						elseif restoreWings then
							setColor(wp.part, PALETTE.RED_WING)
						end
					end
				end
			end
			if pulseWings then
				cu.wingPulsing = true
			elseif cu.wingPulsing then
				cu.wingPulsing = false
			end

			return {
				weaponTitle = useShotgun and "CORE EJECT SHOTGUN" or "PIERCER REVOLVER",
				weaponColor = useShotgun and PALETTE.SHOTGUN_ORANGE or PALETTE.PIERCER_BLUE,
				chargeFrac = chargeFrac,
				pipColor = useShotgun and PALETTE.SHOTGUN_ORANGE or PALETTE.PIERCER_BLUE,
				pipDimColor = useShotgun and Color3.fromRGB(130, 68, 22) or Color3.fromRGB(32, 95, 125),
			}, cfs
		end,
	})
end