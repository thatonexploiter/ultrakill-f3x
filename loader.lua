-- ULTRAKILL // SmileOS 2.1 LOADER
-- Repo: https://github.com/thatonexploiter/ultrakill-f3x

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G
local BASE_URL = "https://raw.githubusercontent.com/thatonexploiter/ultrakill-f3x/main/"
local REPO_URL = "https://github.com/thatonexploiter/ultrakill-f3x"

-- ============================================================================
-- CLEANUP PREVIOUS TERMINAL INSTANCE IF RE-EXECUTED
-- ============================================================================
if type(env.ULTRAKILL_TERMINAL_CLEANUP) == "function" then
	pcall(env.ULTRAKILL_TERMINAL_CLEANUP)
elseif type(_G.ULTRAKILL_TERMINAL_CLEANUP) == "function" then
	pcall(_G.ULTRAKILL_TERMINAL_CLEANUP)
end

-- ============================================================================
-- PALETTES: SMILEOS 2.1 CHROME (LOADER) + SHARED THEME (ANTIGRIEF BRIDGE)
-- ============================================================================
local SMILE = {
	WinFace = Color3.fromRGB(214, 210, 204),
	WinFaceAlt = Color3.fromRGB(198, 193, 186),
	BevelLight = Color3.fromRGB(250, 248, 244),
	BevelMid = Color3.fromRGB(162, 157, 150),
	BevelDark = Color3.fromRGB(78, 74, 72),
	BorderOuter = Color3.fromRGB(32, 28, 28),

	HeaderTop = Color3.fromRGB(204, 36, 36),
	HeaderBot = Color3.fromRGB(122, 16, 16),
	HeaderInactive = Color3.fromRGB(108, 104, 102),

	BtnFace = Color3.fromRGB(224, 220, 214),
	BtnHover = Color3.fromRGB(238, 234, 228),
	BtnPressedRed = Color3.fromRGB(182, 28, 28),
	BtnPressedRedDark = Color3.fromRGB(132, 18, 18),
	BtnLocked = Color3.fromRGB(184, 179, 173),

	InsetDeep = Color3.fromRGB(10, 9, 11),
	InsetDark = Color3.fromRGB(16, 14, 16),
	InsetMid = Color3.fromRGB(28, 24, 26),
	InsetLight = Color3.fromRGB(244, 241, 236),

	TextDark = Color3.fromRGB(24, 22, 22),
	TextMutedDark = Color3.fromRGB(98, 92, 88),
	TextLight = Color3.fromRGB(245, 242, 236),
	TextMutedLight = Color3.fromRGB(152, 142, 140),

	AccentRed = Color3.fromRGB(226, 42, 42),
	AccentCrimson = Color3.fromRGB(164, 22, 22),
	AccentGold = Color3.fromRGB(238, 182, 48),
	AccentCyan = Color3.fromRGB(92, 214, 242),
	SuccessGreen = Color3.fromRGB(78, 210, 98),
	InfoBlue = Color3.fromRGB(76, 156, 238),
	TaskbarBg = Color3.fromRGB(190, 185, 178),
}

-- Shared dark-well theme passed to Antigrief.lua so its dark panels remain legible
local THEME = {
	Bg = Color3.fromRGB(14, 13, 15),
	Panel = Color3.fromRGB(22, 20, 22),
	HeaderRed = Color3.fromRGB(180, 26, 26),
	AccentRed = Color3.fromRGB(220, 38, 38),
	AccentGold = Color3.fromRGB(235, 178, 48),
	SuccessGreen = Color3.fromRGB(68, 195, 88),
	InfoBlue = Color3.fromRGB(72, 148, 230),
	BorderWhite = Color3.fromRGB(230, 226, 220),
	BorderDim = Color3.fromRGB(82, 68, 68),
	TextMain = Color3.fromRGB(240, 235, 230),
	TextMuted = Color3.fromRGB(150, 138, 136),
	BtnIdle = Color3.fromRGB(28, 26, 28),
	BtnHover = Color3.fromRGB(145, 24, 24),
	BtnLocked = Color3.fromRGB(32, 26, 26),
}

local TIPS = {
	"PARRYING YOUR OWN SHOTGUN PELLETS MAKES THEM EXPLODE.",
	"AIRBORNE COINS CAN BE SHOT WITH ANY HITSCAN WEAPON.",
	"F3X PARTS MUST STAY ANCHORED & NON-COLLIDABLE TO PREVENT FLINGING.",
	"MANKIND IS DEAD. BLOOD IS FUEL. HELL IS FULL.",
	"USE [REBUILD] IF YOUR CHARACTER RESPAWNS OR DESYNCS.",
	"PRESS [X] AS MINOS PRIME TO UNLEASH PHASE 2.",
	"PRESS [RIGHT SHIFT] ANYTIME TO HIDE OR RESTORE THE TERMINAL.",
	"USE [CLR] AND [CPY] IN THE SYSTEM OUTPUT BAR TO MANAGE LOGS.",
}

local CHARACTERS = {
	{
		id = "v1",
		name = "V1",
		code = "MCH-V1",
		subtitle = "SUPREME MACHINE // MODEL V1",
		path = "characters/v1.lua",
		unlocked = true,
		accent = Color3.fromRGB(58, 132, 232),
		desc = "Blue combat chassis with 8 articulated wings, camera head, and backpack core.",
	},
	{
		id = "v2",
		name = "V2",
		code = "MCH-V2",
		subtitle = "SUPREME MACHINE // MODEL V2",
		path = "characters/v2.lua",
		unlocked = true,
		accent = Color3.fromRGB(218, 44, 44),
		desc = "Crimson-plated prototype built for durability.",
	},
	{
		id = "gabriel",
		name = "GABRIEL",
		code = "ANG-01",
		subtitle = "JUDGE OF HELL",
		path = "characters/gabriel.lua",
		unlocked = true,
		accent = Color3.fromRGB(240, 192, 68),
		desc = "The Judge of Hell. High-speed aerial combatant wielding Justice & Splendor, divine teleports, and spears of pure light.",
	},
	{
		id = "minos",
		name = "MINOS PRIME",
		code = "PRM-P1",
		subtitle = "KING OF LUST // PRIME SOUL",
		path = "characters/minos.lua",
		unlocked = true,
		accent = Color3.fromRGB(108, 224, 248),
		desc = "Translucent Prime Soul with exposed red heart, circulatory veins, hollow face void, prism crown, forearm serpents, and full P-1 moveset.",
	},
}

local LEGACY_CLEANUP_GLOBALS = {
	"F3XV1ReanimCleanup",
	"F3XV2ReanimCleanup",
	"F3XR6ReanimCleanup",
	"F3XMinosReanimCleanup",
	"F3XMayhemIdleCleanup",
}

local LEGACY_REBUILD_GLOBALS = {
	"F3XV1ReanimRebuild",
	"F3XV2ReanimRebuild",
	"F3XR6ReanimRebuild",
	"F3XMinosReanimRebuild",
}

local OWNER_USERNAMES = {
	estragnoffu = true,
	wuzreborn = true,
}
local IGNORE_SELF_OWNER = false

local FULL_WIDTH, FULL_HEIGHT = 600, 440
local COLLAPSED_HEIGHT = 30
local MAX_LOG_LINES = 150

-- ============================================================================
-- CENTRALIZED STATE & REFERENCES (avoids hitting Luau's 200-local limit)
-- ============================================================================
local State = {
	alive = true,
	closing = false,
	busy = false,
	minimized = false,
	sfxEnabled = true,
	startMenuOpen = false,
	bootRunning = false,
	bootSkipRequested = false,
	bootSplash = nil,
	bootRenderConn = nil,

	activeController = nil,
	activeCharId = nil,
	selectedChar = CHARACTERS[1],

	agController = nil,
	agLoading = false,
	agWindowOpen = false,
	agLoadFailed = false,

	logOrder = 0,
	logEntries = {},
	logStickyBottom = true,

	lastTipIndex = 0,
	f3xPresent = false,
	rainbowHue = 0,

	connections = {},
	containerConns = {},
	sfxInstances = {},
	sideButtons = {},
	activeOwnerVisuals = {},
	notifiedOwners = {},
	activeToasts = {},
	ownerToastObjects = {},
}

local UI = {}
local Actions = {}

-- ============================================================================
-- CORE UTILITIES, SFX & UI BUILDERS
-- ============================================================================
local function getGuiParent()
	local ok, hui = pcall(function()
		return gethui and gethui()
	end)
	if ok and hui then
		return hui, "gethui"
	end
	local okCore = pcall(function()
		local _ = CoreGui.Name
	end)
	if okCore then
		return CoreGui, "CoreGui"
	end
	return LocalPlayer:WaitForChild("PlayerGui"), "PlayerGui"
end

local guiParent, guiParentName = getGuiParent()
local existing = guiParent:FindFirstChild("ULTRAKILL_F3X_TERMINAL")
if existing then
	existing:Destroy()
end

local function trackConn(conn)
	if conn then
		table.insert(State.connections, conn)
	end
	return conn
end

local function copyToClipboard(text)
	local clipFn = setclipboard or toclipboard or (Clipboard and Clipboard.set)
	if type(clipFn) == "function" then
		local ok = pcall(clipFn, text)
		return ok
	end
	return false
end

local SFX_PRESETS = {
	hover = { id = "rbxasset://sounds/switch.wav", volume = 0.13, pitch = 1.48 },
	click = { id = "rbxasset://sounds/clickfast.wav", volume = 0.30, pitch = 1.06 },
	bootTick = { id = "rbxasset://sounds/switch.wav", volume = 0.18, pitch = 0.90 },
	bootScan = { id = "rbxasset://sounds/switch.wav", volume = 0.16, pitch = 1.28 },
	bootDone = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.32, pitch = 1.00 },
	deploy = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.38, pitch = 1.20 },
	warn = { id = "rbxasset://sounds/uuhhh.mp3", volume = 0.25, pitch = 1.15 },
}

local function playSfx(kind, pitchOverride, volOverride)
	if not State.alive or not State.sfxEnabled then return end
	local preset = SFX_PRESETS[kind]
	if not preset then return end

	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = preset.id
		s.Volume = volOverride or preset.volume
		s.PlaybackSpeed = pitchOverride or preset.pitch
		s.Parent = SoundService
		table.insert(State.sfxInstances, s)
		SoundService:PlayLocalSound(s)
		task.delay(1.6, function()
			if s and s.Parent then
				s:Destroy()
			end
			for i = #State.sfxInstances, 1, -1 do
				if State.sfxInstances[i] == s then
					table.remove(State.sfxInstances, i)
					break
				end
			end
		end)
	end)
end

local function playBootChime()
	playSfx("bootDone", 0.96, 0.24)
	task.delay(0.08, function()
		if State.alive then
			playSfx("bootDone", 1.24, 0.28)
		end
	end)
end

local function addOutline(parent, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color or SMILE.BorderOuter
	s.Thickness = thickness or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function createBevel(parent, inset, thickness)
	local t = thickness or 2
	local function edge(name, size, pos)
		local f = Instance.new("Frame")
		f.Name = name
		f.BorderSizePixel = 0
		f.Size = size
		f.Position = pos
		f.Active = false
		f.ZIndex = parent.ZIndex + 2
		f.Parent = parent
		return f
	end

	local top = edge("BevelTop", UDim2.new(1, 0, 0, t), UDim2.fromOffset(0, 0))
	local left = edge("BevelLeft", UDim2.new(0, t, 1, 0), UDim2.fromOffset(0, 0))
	local bottom = edge("BevelBottom", UDim2.new(1, 0, 0, t), UDim2.new(0, 0, 1, -t))
	local right = edge("BevelRight", UDim2.new(0, t, 1, 0), UDim2.new(1, -t, 0, 0))

	local function setPressed(isPressed)
		local tl = isPressed and SMILE.BevelDark or SMILE.BevelLight
		local br = isPressed and SMILE.BevelLight or SMILE.BevelDark
		top.BackgroundColor3 = tl
		left.BackgroundColor3 = tl
		bottom.BackgroundColor3 = br
		right.BackgroundColor3 = br
	end

	setPressed(inset == true)
	return {
		setPressed = setPressed,
		setColors = function(tlCol, brCol)
			top.BackgroundColor3 = tlCol
			left.BackgroundColor3 = tlCol
			bottom.BackgroundColor3 = brCol
			right.BackgroundColor3 = brCol
		end,
	}
end

local function addCornerBrackets(parent, color, armLen, thickness, pad, zIndex)
	local len = armLen or 10
	local th = thickness or 2
	local p = pad or 4
	local z = zIndex or (parent.ZIndex + 3)
	local col = color or SMILE.AccentRed

	local function piece(xScale, xOff, yScale, yOff, w, h)
		local f = Instance.new("Frame")
		f.Size = UDim2.fromOffset(w, h)
		f.Position = UDim2.new(xScale, xOff, yScale, yOff)
		f.BackgroundColor3 = col
		f.BorderSizePixel = 0
		f.Active = false
		f.ZIndex = z
		f.Parent = parent
		return f
	end

	return {
		piece(0, p, 0, p, len, th),
		piece(0, p, 0, p, th, len),
		piece(1, -(p + len), 0, p, len, th),
		piece(1, -(p + th), 0, p, th, len),
		piece(0, p, 1, -(p + th), len, th),
		piece(0, p, 1, -(p + len), th, len),
		piece(1, -(p + len), 1, -(p + th), len, th),
		piece(1, -(p + th), 1, -(p + len), th, len),
	}
end

local function addScanlines(parent, size, pos, zIndex, maxLines, transparency)
	local holder = Instance.new("Frame")
	holder.Name = "ScanlineOverlay"
	holder.Size = size or UDim2.fromScale(1, 1)
	holder.Position = pos or UDim2.fromOffset(0, 0)
	holder.BackgroundTransparency = 1
	holder.ClipsDescendants = true
	holder.Active = false
	holder.ZIndex = zIndex or (parent.ZIndex + 1)
	holder.Parent = parent

	local count = maxLines or 64
	local trans = transparency or 0.86
	for i = 0, count - 1 do
		local line = Instance.new("Frame")
		line.Size = UDim2.new(1, 0, 0, 1)
		line.Position = UDim2.fromOffset(0, i * 4)
		line.BackgroundColor3 = Color3.new(0, 0, 0)
		line.BackgroundTransparency = trans
		line.BorderSizePixel = 0
		line.Active = false
		line.ZIndex = holder.ZIndex
		line.Parent = holder
	end

	return holder
end

local function createSmileyIcon(parent, sizePx, pos, bgCol, faceCol, zOverride)
	local z = zOverride or (parent.ZIndex + 2)
	local box = Instance.new("Frame")
	box.Size = UDim2.fromOffset(sizePx, sizePx)
	box.Position = pos
	box.BackgroundColor3 = bgCol or SMILE.InsetLight
	box.BorderSizePixel = 0
	box.ZIndex = z
	box.Parent = parent
	addOutline(box, SMILE.BorderOuter, 1)

	local eyeSize = math.max(2, math.floor(sizePx * 0.14))
	local function part(name, size, p)
		local f = Instance.new("Frame")
		f.Name = name
		f.Size = size
		f.Position = p
		f.BackgroundColor3 = faceCol or SMILE.TextDark
		f.BorderSizePixel = 0
		f.ZIndex = z + 1
		f.Parent = box
		return f
	end

	part("EyeL", UDim2.fromOffset(eyeSize, eyeSize + 1), UDim2.fromScale(0.27, 0.27))
	part("EyeR", UDim2.fromOffset(eyeSize, eyeSize + 1), UDim2.fromScale(0.60, 0.27))
	part("MouthMid", UDim2.new(0.42, 0, 0, eyeSize), UDim2.fromScale(0.29, 0.66))
	part("MouthL", UDim2.fromOffset(eyeSize, eyeSize), UDim2.fromScale(0.20, 0.58))
	part("MouthR", UDim2.fromOffset(eyeSize, eyeSize), UDim2.fromScale(0.68, 0.58))

	return box
end

local function getScreenSize(gui)
	if gui and gui.AbsoluteSize.X > 0 and gui.AbsoluteSize.Y > 0 then
		return gui.AbsoluteSize
	end
	local cam = workspace.CurrentCamera
	return (cam and cam.ViewportSize) or Vector2.new(1280, 720)
end

local function clampWindowToScreen(window, gui)
	local vp = getScreenSize(gui)
	local absW, absH = window.AbsoluteSize.X, window.AbsoluteSize.Y
	local curX = window.Position.X.Scale * vp.X + window.Position.X.Offset
	local curY = window.Position.Y.Scale * vp.Y + window.Position.Y.Offset
	local maxX = math.max(0, vp.X - absW)
	local maxY = math.max(0, vp.Y - absH)
	window.Position = UDim2.fromOffset(math.clamp(curX, 0, maxX), math.clamp(curY, 0, maxY))
end

local function makeDraggable(handle, window, gui)
	local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
	local activeEndConn = nil

	local function disconnectEnd()
		if activeEndConn then
			pcall(function() activeEndConn:Disconnect() end)
			activeEndConn = nil
		end
	end

	trackConn(handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragInput = input
			dragStart = input.Position
			startPos = window.Position
			disconnectEnd()
			activeEndConn = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					disconnectEnd()
				end
			end)
		end
	end))

	trackConn(handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end))

	trackConn(UserInputService.InputEnded:Connect(function(input)
		if input == dragInput then
			dragging = false
			disconnectEnd()
		end
	end))

	trackConn(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input == dragInput or (dragInput and dragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)) then
			local delta = input.Position - dragStart
			local vp = getScreenSize(gui)
			local absW, absH = window.AbsoluteSize.X, window.AbsoluteSize.Y
			local baseX = startPos.X.Scale * vp.X + startPos.X.Offset + delta.X
			local baseY = startPos.Y.Scale * vp.Y + startPos.Y.Offset + delta.Y
			window.Position = UDim2.fromOffset(
				math.clamp(baseX, 0, math.max(0, vp.X - absW)),
				math.clamp(baseY, 0, math.max(0, vp.Y - absH))
			)
		end
	end))
end

local function makeBevelButton(parent, text, size, pos, opts)
	opts = opts or {}
	local baseCol = opts.baseCol or SMILE.BtnFace
	local hoverCol = opts.hoverCol or SMILE.BtnHover
	local txtCol = opts.txtCol or SMILE.TextDark
	local disabledCol = opts.disabledCol or SMILE.BtnLocked
	local disabledTxt = opts.disabledTxt or SMILE.TextMutedDark
	local font = opts.font or Enum.Font.GothamBold
	local textSize = opts.textSize or 12
	local z = opts.zIndex or (parent.ZIndex + 1)

	local btn = Instance.new("TextButton")
	btn.Size = size
	btn.Position = pos
	btn.BackgroundColor3 = baseCol
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.ZIndex = z
	btn.Parent = parent

	local bev = createBevel(btn, false, opts.bevelThickness or 2)
	addOutline(btn, opts.outlineColor or SMILE.BorderOuter, 1)

	local inner = Instance.new("TextLabel")
	inner.Size = UDim2.fromScale(1, 1)
	inner.Position = UDim2.fromOffset(0, 0)
	inner.BackgroundTransparency = 1
	inner.Font = font
	inner.TextSize = textSize
	inner.TextColor3 = txtCol
	inner.TextStrokeTransparency = opts.strokeTransparency or (txtCol == SMILE.TextLight and 0.72 or 1)
	inner.TextStrokeColor3 = Color3.new(0, 0, 0)
	inner.Text = text
	inner.ZIndex = z + 3
	inner.Parent = btn

	local isEnabled = true
	btn.MouseEnter:Connect(function()
		if not isEnabled then return end
		playSfx("hover")
		TweenService:Create(btn, TweenInfo.new(0.09), { BackgroundColor3 = hoverCol }):Play()
	end)
	btn.MouseLeave:Connect(function()
		bev.setPressed(false)
		inner.Position = UDim2.fromOffset(0, 0)
		TweenService:Create(btn, TweenInfo.new(0.09), { BackgroundColor3 = isEnabled and baseCol or disabledCol }):Play()
	end)
	btn.MouseButton1Down:Connect(function()
		if not isEnabled then return end
		bev.setPressed(true)
		inner.Position = UDim2.fromOffset(1, 1)
		playSfx("click")
	end)
	btn.MouseButton1Up:Connect(function()
		bev.setPressed(false)
		inner.Position = UDim2.fromOffset(0, 0)
	end)

	return {
		btn = btn,
		label = inner,
		bevel = bev,
		setEnabled = function(enabled)
			isEnabled = enabled
			btn.Active = enabled
			btn.BackgroundColor3 = enabled and baseCol or disabledCol
			inner.TextColor3 = enabled and txtCol or disabledTxt
			if not enabled then
				bev.setPressed(false)
				inner.Position = UDim2.fromOffset(0, 0)
			end
		end,
	}
end

-- ============================================================================
-- BUILD MAIN SMILEOS 2.1 WINDOW
-- ============================================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ULTRAKILL_F3X_TERMINAL"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
pcall(function()
	ScreenGui.ScreenInsets = Enum.ScreenInsets.None
end)
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = guiParent
UI.ScreenGui = ScreenGui

local function computeWindowScale()
	local vp = getScreenSize(ScreenGui)
	local isCompact = UserInputService.TouchEnabled or vp.X < 760 or vp.Y < 540
	local fitScale = math.min((vp.X - 24) / FULL_WIDTH, (vp.Y - 24) / FULL_HEIGHT)
	if isCompact then
		return math.clamp(fitScale, 0.46, 0.80)
	end
	return math.clamp(fitScale, 0.65, 1.0)
end

local MainFrame = Instance.new("Frame")
MainFrame.Name = "TerminalWindow"
MainFrame.Size = UDim2.fromOffset(FULL_WIDTH, 16)
MainFrame.BackgroundColor3 = SMILE.WinFace
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
UI.MainFrame = MainFrame

local MainScale = Instance.new("UIScale")
MainScale.Scale = computeWindowScale()
MainScale.Parent = MainFrame
UI.MainScale = MainScale

do
	local vp = getScreenSize(ScreenGui)
	MainFrame.Position = UDim2.fromOffset(
		math.max(0, math.floor((vp.X - FULL_WIDTH * MainScale.Scale) * 0.5)),
		math.max(0, math.floor((vp.Y - FULL_HEIGHT * MainScale.Scale) * 0.5))
	)
end

createBevel(MainFrame, false, 2)
addOutline(MainFrame, SMILE.BorderOuter, 1)

trackConn(ScreenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	if not State.alive or not MainScale.Parent then return end
	MainScale.Scale = computeWindowScale()
	task.defer(function()
		if State.alive and MainFrame.Parent then
			clampWindowToScreen(MainFrame, ScreenGui)
		end
	end)
end))

-- Title Bar
local function buildTitleBar()
	local bar = Instance.new("Frame")
	bar.Name = "TitleBar"
	bar.Size = UDim2.new(1, -4, 0, 26)
	bar.Position = UDim2.fromOffset(2, 2)
	bar.BackgroundColor3 = SMILE.HeaderTop
	bar.BorderSizePixel = 0
	bar.Active = true
	bar.ZIndex = 10
	bar.Parent = MainFrame

	local grad = Instance.new("UIGradient")
	grad.Rotation = 90
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(228, 60, 60)),
		ColorSequenceKeypoint.new(0.22, SMILE.HeaderTop),
		ColorSequenceKeypoint.new(1, SMILE.HeaderBot),
	})
	grad.Parent = bar

	createSmileyIcon(bar, 18, UDim2.fromOffset(5, 4), SMILE.InsetLight, SMILE.TextDark, 12)

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -170, 1, 0)
	title.Position = UDim2.fromOffset(29, 0)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.TextSize = 13
	title.TextColor3 = SMILE.TextLight
	title.TextStrokeTransparency = 0.65
	title.TextStrokeColor3 = Color3.new(0, 0, 0)
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Text = "SmileOS 2.1  -  ULTRAKILL TERMINAL"
	title.ZIndex = 12
	title.Parent = bar

	local verBadge = Instance.new("TextLabel")
	verBadge.Size = UDim2.fromOffset(48, 16)
	verBadge.Position = UDim2.new(1, -108, 0, 5)
	verBadge.BackgroundColor3 = SMILE.InsetDark
	verBadge.BorderSizePixel = 0
	verBadge.Font = Enum.Font.Code
	verBadge.TextSize = 10
	verBadge.TextColor3 = SMILE.AccentGold
	verBadge.Text = "F3X-OS"
	verBadge.ZIndex = 12
	verBadge.Parent = bar
	addOutline(verBadge, SMILE.BorderOuter, 1)

	local function captionBtn(text, offset, isClose)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(24, 20)
		btn.Position = UDim2.new(1, offset, 0, 3)
		btn.BackgroundColor3 = isClose and Color3.fromRGB(215, 58, 54) or SMILE.BtnFace
		btn.BorderSizePixel = 0
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 12
		btn.TextColor3 = isClose and SMILE.TextLight or SMILE.TextDark
		btn.Text = text
		btn.AutoButtonColor = false
		btn.ZIndex = 12
		btn.Parent = bar
		local bev = createBevel(btn, false, 1)
		addOutline(btn, SMILE.BorderOuter, 1)
		btn.MouseButton1Down:Connect(function()
			bev.setPressed(true)
			playSfx("click")
		end)
		btn.MouseButton1Up:Connect(function() bev.setPressed(false) end)
		btn.MouseLeave:Connect(function() bev.setPressed(false) end)
		return btn
	end

	UI.TitleBar = bar
	UI.MinBtn = captionBtn("_", -54, false)
	UI.CloseBtn = captionBtn("X", -27, true)
	makeDraggable(bar, MainFrame, ScreenGui)
end
buildTitleBar()

local Body = Instance.new("Frame")
Body.Name = "Body"
Body.Size = UDim2.new(1, -8, 1, -60)
Body.Position = UDim2.fromOffset(4, 30)
Body.BackgroundTransparency = 1
Body.ZIndex = 2
Body.Parent = MainFrame
UI.Body = Body

-- ============================================================================
-- LEFT SIDEBAR: MACHINES + ANTI-GRIEF CRT MODULE CARD
-- ============================================================================
local function buildSidebar()
	local sidebar = Instance.new("Frame")
	sidebar.Size = UDim2.new(0, 176, 1, -8)
	sidebar.Position = UDim2.fromOffset(4, 4)
	sidebar.BackgroundColor3 = SMILE.WinFaceAlt
	sidebar.BorderSizePixel = 0
	sidebar.ZIndex = 3
	sidebar.Parent = Body
	createBevel(sidebar, true, 2)

	local banner = Instance.new("Frame")
	banner.Size = UDim2.new(1, -8, 0, 24)
	banner.Position = UDim2.fromOffset(4, 4)
	banner.BackgroundColor3 = SMILE.HeaderBot
	banner.BorderSizePixel = 0
	banner.ZIndex = 4
	banner.Parent = sidebar
	createBevel(banner, false, 1)

	local header = Instance.new("TextLabel")
	header.Size = UDim2.new(1, -60, 1, 0)
	header.Position = UDim2.fromOffset(6, 0)
	header.BackgroundTransparency = 1
	header.Font = Enum.Font.GothamBold
	header.TextSize = 12
	header.TextColor3 = SMILE.TextLight
	header.TextXAlignment = Enum.TextXAlignment.Left
	header.Text = "MACHINES"
	header.ZIndex = 5
	header.Parent = banner

	local unlockedCount = 0
	for _, c in ipairs(CHARACTERS) do
		if c.unlocked then unlockedCount += 1 end
	end

	local countLbl = Instance.new("TextLabel")
	countLbl.Size = UDim2.new(1, -8, 1, 0)
	countLbl.BackgroundTransparency = 1
	countLbl.Font = Enum.Font.Code
	countLbl.TextSize = 11
	countLbl.TextColor3 = SMILE.AccentGold
	countLbl.TextXAlignment = Enum.TextXAlignment.Right
	countLbl.Text = string.format("%d/%d RDY", unlockedCount, #CHARACTERS)
	countLbl.ZIndex = 5
	countLbl.Parent = banner

	-- Clean ScrollingFrame with NO bevel children inside it
	local sideList = Instance.new("ScrollingFrame")
	sideList.Size = UDim2.new(1, -10, 1, -124)
	sideList.Position = UDim2.fromOffset(5, 32)
	sideList.BackgroundTransparency = 1
	sideList.BorderSizePixel = 0
	sideList.ScrollBarThickness = 4
	sideList.ScrollBarImageColor3 = SMILE.BevelDark
	sideList.CanvasSize = UDim2.new(0, 0, 0, 0)
	sideList.AutomaticCanvasSize = Enum.AutomaticSize.Y
	sideList.ZIndex = 4
	sideList.Parent = sidebar

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 5)
	layout.Parent = sideList
	UI.SideList = sideList

	local sep = Instance.new("Frame")
	sep.Size = UDim2.new(1, -12, 0, 2)
	sep.Position = UDim2.new(0, 6, 1, -90)
	sep.BackgroundColor3 = SMILE.BevelDark
	sep.BorderSizePixel = 0
	sep.ZIndex = 4
	sep.Parent = sidebar

	local sepLight = Instance.new("Frame")
	sepLight.Size = UDim2.new(1, 0, 0, 1)
	sepLight.Position = UDim2.fromOffset(0, 1)
	sepLight.BackgroundColor3 = SMILE.BevelLight
	sepLight.BorderSizePixel = 0
	sepLight.ZIndex = 4
	sepLight.Parent = sep

	-- Anti-Grief CRT Module Card
	local card = Instance.new("Frame")
	card.Name = "AntiGriefModuleCard"
	card.Size = UDim2.new(1, -10, 0, 79)
	card.Position = UDim2.new(0, 5, 1, -84)
	card.BackgroundColor3 = SMILE.InsetDark
	card.BorderSizePixel = 0
	card.ClipsDescendants = true
	card.ZIndex = 4
	card.Parent = sidebar
	createBevel(card, true, 2)
	addScanlines(card, UDim2.new(1, -4, 1, -22), UDim2.fromOffset(2, 20), 5, 16, 0.88)

	local agHeader = Instance.new("Frame")
	agHeader.Size = UDim2.new(1, -4, 0, 18)
	agHeader.Position = UDim2.fromOffset(2, 2)
	agHeader.BackgroundColor3 = SMILE.HeaderInactive
	agHeader.BorderSizePixel = 0
	agHeader.ZIndex = 6
	agHeader.Parent = card

	local agTitle = Instance.new("TextLabel")
	agTitle.Size = UDim2.new(1, -44, 1, 0)
	agTitle.Position = UDim2.fromOffset(6, 0)
	agTitle.BackgroundTransparency = 1
	agTitle.Font = Enum.Font.GothamBold
	agTitle.TextSize = 10
	agTitle.TextColor3 = SMILE.TextLight
	agTitle.TextXAlignment = Enum.TextXAlignment.Left
	agTitle.Text = "ANTI-GRIEF"
	agTitle.ZIndex = 7
	agTitle.Parent = agHeader

	local agBadge = Instance.new("TextLabel")
	agBadge.Size = UDim2.fromOffset(34, 12)
	agBadge.Position = UDim2.new(1, -37, 0.5, -6)
	agBadge.BackgroundColor3 = SMILE.InsetDark
	agBadge.BorderSizePixel = 0
	agBadge.Font = Enum.Font.Code
	agBadge.TextSize = 9
	agBadge.TextColor3 = SMILE.TextMutedLight
	agBadge.Text = "OFF"
	agBadge.ZIndex = 7
	agBadge.Parent = agHeader
	local agBadgeStroke = addOutline(agBadge, SMILE.BevelDark, 1)

	local agStatus = Instance.new("TextLabel")
	agStatus.Size = UDim2.new(1, -12, 0, 14)
	agStatus.Position = UDim2.fromOffset(6, 24)
	agStatus.BackgroundTransparency = 1
	agStatus.Font = Enum.Font.Code
	agStatus.TextSize = 10
	agStatus.TextColor3 = SMILE.TextMutedLight
	agStatus.TextXAlignment = Enum.TextXAlignment.Left
	agStatus.TextTruncate = Enum.TextTruncate.AtEnd
	agStatus.Text = "STATE: UNLOADED"
	agStatus.ZIndex = 7
	agStatus.Parent = card

	local agBtn = Instance.new("TextButton")
	agBtn.Name = "AntiGriefOption"
	agBtn.Size = UDim2.new(1, -12, 0, 28)
	agBtn.Position = UDim2.new(0, 6, 1, -34)
	agBtn.BackgroundColor3 = SMILE.BtnFace
	agBtn.BorderSizePixel = 0
	agBtn.Text = ""
	agBtn.AutoButtonColor = false
	agBtn.ZIndex = 7
	agBtn.Parent = card
	local agBev = createBevel(agBtn, false, 2)
	addOutline(agBtn, SMILE.BorderOuter, 1)

	local agDot = Instance.new("Frame")
	agDot.Size = UDim2.fromOffset(7, 7)
	agDot.Position = UDim2.new(0, 8, 0.5, -3)
	agDot.BackgroundColor3 = SMILE.BevelDark
	agDot.BorderSizePixel = 0
	agDot.ZIndex = 9
	agDot.Parent = agBtn
	addOutline(agDot, SMILE.BorderOuter, 1)

	local agBtnLbl = Instance.new("TextLabel")
	agBtnLbl.Size = UDim2.new(1, -22, 1, 0)
	agBtnLbl.Position = UDim2.fromOffset(18, 0)
	agBtnLbl.BackgroundTransparency = 1
	agBtnLbl.Font = Enum.Font.GothamBold
	agBtnLbl.TextSize = 11
	agBtnLbl.TextColor3 = SMILE.TextDark
	agBtnLbl.Text = "LAUNCH SHIELD"
	agBtnLbl.ZIndex = 9
	agBtnLbl.Parent = agBtn

	UI.AgHeader = agHeader
	UI.AgBadge = agBadge
	UI.AgBadgeStroke = agBadgeStroke
	UI.AgStatus = agStatus
	UI.AgBtn = agBtn
	UI.AgBevel = agBev
	UI.AgDot = agDot
	UI.AgBtnLabel = agBtnLbl
end
buildSidebar()

-- ============================================================================
-- RIGHT WORKSPACE: MACHINE INSPECTOR + FIXED CONSOLE + TIP OF THE DAY
-- ============================================================================
local RightArea = Instance.new("Frame")
RightArea.Size = UDim2.new(1, -188, 1, -8)
RightArea.Position = UDim2.fromOffset(184, 4)
RightArea.BackgroundTransparency = 1
RightArea.ZIndex = 3
RightArea.Parent = Body

-- Procedural geometric character emblems (zero external assets)
local function renderMachineEmblem(canvas, charData)
	for _, ch in ipairs(canvas:GetChildren()) do
		ch:Destroy()
	end
	local z = canvas.ZIndex + 1

	local function box(size, pos, col, rot, outlineCol, cornerScale)
		local f = Instance.new("Frame")
		f.Size = size
		f.Position = pos
		f.BackgroundColor3 = col
		f.BorderSizePixel = 0
		f.Rotation = rot or 0
		f.ZIndex = z
		f.Parent = canvas
		if outlineCol then addOutline(f, outlineCol, 1) end
		if cornerScale then
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(cornerScale, 0)
			c.Parent = f
		end
		return f
	end

	if charData.id == "v1" or charData.id == "v2" then
		local mainCol = (charData.id == "v1") and Color3.fromRGB(48, 118, 224) or Color3.fromRGB(196, 36, 36)
		local trimCol = (charData.id == "v1") and Color3.fromRGB(238, 192, 62) or Color3.fromRGB(238, 152, 48)
		local eyeCol = (charData.id == "v1") and Color3.fromRGB(255, 224, 92) or Color3.fromRGB(255, 196, 76)

		-- Articulated wing flares behind head
		box(UDim2.fromOffset(22, 5), UDim2.fromOffset(3, 18), trimCol, -28)
		box(UDim2.fromOffset(22, 5), UDim2.fromOffset(4, 30), trimCol, -12)
		box(UDim2.fromOffset(22, 5), UDim2.fromOffset(39, 18), trimCol, 28)
		box(UDim2.fromOffset(22, 5), UDim2.fromOffset(38, 30), trimCol, 12)

		-- Head chassis + camera eye
		local head = box(UDim2.fromOffset(26, 26), UDim2.fromOffset(19, 18), mainCol, 0, SMILE.BorderOuter)
		head.ZIndex = z + 2
		local lensFrame = box(UDim2.fromOffset(14, 14), UDim2.fromOffset(25, 24), SMILE.InsetDeep, 0, trimCol, 1)
		lensFrame.ZIndex = z + 3
		local eye = box(UDim2.fromOffset(8, 8), UDim2.fromOffset(28, 27), eyeCol, 0, nil, 1)
		eye.ZIndex = z + 4
		local neck = box(UDim2.fromOffset(18, 10), UDim2.fromOffset(23, 46), mainCol, 0, SMILE.BorderOuter)
		neck.ZIndex = z + 1
	elseif charData.id == "gabriel" then
		-- Golden Halo
		local halo = Instance.new("Frame")
		halo.Size = UDim2.fromOffset(40, 12)
		halo.Position = UDim2.fromOffset(12, 8)
		halo.BackgroundTransparency = 1
		halo.ZIndex = z + 1
		halo.Parent = canvas
		local hc = Instance.new("UICorner")
		hc.CornerRadius = UDim.new(1, 0)
		hc.Parent = halo
		addOutline(halo, Color3.fromRGB(246, 204, 82), 2)

		-- Crossed light blades behind
		box(UDim2.fromOffset(4, 42), UDim2.fromOffset(30, 14), Color3.fromRGB(164, 218, 255), 32)
		box(UDim2.fromOffset(4, 42), UDim2.fromOffset(30, 14), Color3.fromRGB(246, 216, 118), -32)

		-- Helmet + radiant cross visor
		local helm = box(UDim2.fromOffset(24, 28), UDim2.fromOffset(20, 22), Color3.fromRGB(238, 236, 230), 0, Color3.fromRGB(214, 168, 42))
		helm.ZIndex = z + 2
		local cv = box(UDim2.fromOffset(4, 18), UDim2.fromOffset(30, 27), Color3.fromRGB(242, 196, 56))
		cv.ZIndex = z + 3
		local ch = box(UDim2.fromOffset(16, 4), UDim2.fromOffset(24, 33), Color3.fromRGB(242, 196, 56))
		ch.ZIndex = z + 3
	elseif charData.id == "minos" then
		-- Prime Soul Aura
		local aura = box(UDim2.fromOffset(38, 42), UDim2.fromOffset(13, 15), Color3.fromRGB(118, 230, 252), 0, nil, 0.3)
		aura.BackgroundTransparency = 0.72
		aura.ZIndex = z

		-- Crown spires
		box(UDim2.fromOffset(4, 14), UDim2.fromOffset(19, 8), Color3.fromRGB(235, 248, 255), -14)
		box(UDim2.fromOffset(5, 18), UDim2.fromOffset(29, 4), Color3.fromRGB(255, 255, 255), 0)
		box(UDim2.fromOffset(4, 14), UDim2.fromOffset(40, 8), Color3.fromRGB(235, 248, 255), 14)

		-- Hollow head + black void + glowing crimson heart
		local head = box(UDim2.fromOffset(24, 26), UDim2.fromOffset(20, 18), Color3.fromRGB(186, 238, 252), 0, Color3.fromRGB(98, 206, 235))
		head.ZIndex = z + 1
		local void = box(UDim2.fromOffset(14, 16), UDim2.fromOffset(25, 23), SMILE.InsetDeep, 0, nil, 1)
		void.ZIndex = z + 2
		local chest = box(UDim2.fromOffset(26, 12), UDim2.fromOffset(19, 46), Color3.fromRGB(164, 224, 242), 0, nil, 0.25)
		chest.ZIndex = z + 1
		local heart = box(UDim2.fromOffset(8, 8), UDim2.fromOffset(28, 48), SMILE.AccentRed, 0, nil, 1)
		heart.ZIndex = z + 3
	end
end

local function buildInspector()
	local info = Instance.new("Frame")
	info.Size = UDim2.new(1, 0, 0, 152)
	info.BackgroundColor3 = SMILE.InsetDark
	info.BorderSizePixel = 0
	info.ZIndex = 4
	info.Parent = RightArea
	createBevel(info, true, 2)
	addScanlines(info, UDim2.new(1, -4, 1, -26), UDim2.fromOffset(2, 24), 5, 34, 0.89)

	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, -4, 0, 22)
	header.Position = UDim2.fromOffset(2, 2)
	header.BackgroundColor3 = SMILE.HeaderTop
	header.BorderSizePixel = 0
	header.ZIndex = 6
	header.Parent = info

	local hGrad = Instance.new("UIGradient")
	hGrad.Rotation = 90
	hGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, SMILE.HeaderTop),
		ColorSequenceKeypoint.new(1, SMILE.HeaderBot),
	})
	hGrad.Parent = header

	local selTitle = Instance.new("TextLabel")
	selTitle.Size = UDim2.new(1, -142, 1, 0)
	selTitle.Position = UDim2.fromOffset(8, 0)
	selTitle.BackgroundTransparency = 1
	selTitle.Font = Enum.Font.GothamBold
	selTitle.TextSize = 13
	selTitle.TextColor3 = SMILE.TextLight
	selTitle.TextXAlignment = Enum.TextXAlignment.Left
	selTitle.Text = "V1"
	selTitle.ZIndex = 7
	selTitle.Parent = header

	local activePill = Instance.new("TextLabel")
	activePill.Size = UDim2.fromOffset(54, 15)
	activePill.Position = UDim2.new(1, -130, 0, 3)
	activePill.BackgroundColor3 = SMILE.InsetDark
	activePill.BorderSizePixel = 0
	activePill.Font = Enum.Font.Code
	activePill.TextSize = 9
	activePill.TextColor3 = SMILE.TextMutedLight
	activePill.Text = "STANDBY"
	activePill.ZIndex = 7
	activePill.Parent = header
	local activePillStroke = addOutline(activePill, SMILE.BevelDark, 1)

	local codeBadge = Instance.new("TextLabel")
	codeBadge.Size = UDim2.fromOffset(66, 15)
	codeBadge.Position = UDim2.new(1, -70, 0, 3)
	codeBadge.BackgroundColor3 = SMILE.InsetDark
	codeBadge.BorderSizePixel = 0
	codeBadge.Font = Enum.Font.Code
	codeBadge.TextSize = 10
	codeBadge.TextColor3 = SMILE.AccentGold
	codeBadge.Text = "MCH-V1"
	codeBadge.ZIndex = 7
	codeBadge.Parent = header

	-- Procedural Emblem Box
	local emblemBox = Instance.new("Frame")
	emblemBox.Size = UDim2.fromOffset(64, 64)
	emblemBox.Position = UDim2.fromOffset(10, 34)
	emblemBox.BackgroundColor3 = SMILE.InsetDeep
	emblemBox.BorderSizePixel = 0
	emblemBox.ZIndex = 6
	emblemBox.Parent = info
	createBevel(emblemBox, true, 1)
	local emblemBrackets = addCornerBrackets(emblemBox, SMILE.AccentRed, 7, 1, 2, 8)

	local emblemCanvas = Instance.new("Frame")
	emblemCanvas.Size = UDim2.fromScale(1, 1)
	emblemCanvas.BackgroundTransparency = 1
	emblemCanvas.ZIndex = 6
	emblemCanvas.Parent = emblemBox

	local selSub = Instance.new("TextLabel")
	selSub.Size = UDim2.new(1, -92, 0, 16)
	selSub.Position = UDim2.fromOffset(82, 32)
	selSub.BackgroundTransparency = 1
	selSub.Font = Enum.Font.Code
	selSub.TextSize = 11
	selSub.TextColor3 = SMILE.AccentGold
	selSub.TextXAlignment = Enum.TextXAlignment.Left
	selSub.TextTruncate = Enum.TextTruncate.AtEnd
	selSub.Text = "SUPREME MACHINE // MODEL V1"
	selSub.ZIndex = 6
	selSub.Parent = info

	local selDesc = Instance.new("TextLabel")
	selDesc.Size = UDim2.new(1, -92, 0, 52)
	selDesc.Position = UDim2.fromOffset(82, 49)
	selDesc.BackgroundTransparency = 1
	selDesc.Font = Enum.Font.Code
	selDesc.TextSize = 11
	selDesc.TextColor3 = SMILE.TextLight
	selDesc.TextXAlignment = Enum.TextXAlignment.Left
	selDesc.TextYAlignment = Enum.TextYAlignment.Top
	selDesc.TextWrapped = true
	selDesc.Text = ""
	selDesc.ZIndex = 6
	selDesc.Parent = info

	local selectFlash = Instance.new("Frame")
	selectFlash.Size = UDim2.new(1, -4, 1, -26)
	selectFlash.Position = UDim2.fromOffset(2, 24)
	selectFlash.BackgroundColor3 = SMILE.AccentRed
	selectFlash.BackgroundTransparency = 1
	selectFlash.BorderSizePixel = 0
	selectFlash.Active = false
	selectFlash.ZIndex = 9
	selectFlash.Parent = info

	local actionRow = Instance.new("Frame")
	actionRow.Size = UDim2.new(1, -16, 0, 32)
	actionRow.Position = UDim2.new(0, 8, 1, -40)
	actionRow.BackgroundTransparency = 1
	actionRow.ZIndex = 6
	actionRow.Parent = info

	UI.SelectedTitle = selTitle
	UI.ActivePill = activePill
	UI.ActivePillStroke = activePillStroke
	UI.CodeBadge = codeBadge
	UI.EmblemCanvas = emblemCanvas
	UI.EmblemBrackets = emblemBrackets
	UI.SelectedSub = selSub
	UI.SelectedDesc = selDesc
	UI.SelectFlash = selectFlash

	UI.DeployAction = makeBevelButton(actionRow, "DEPLOY", UDim2.new(0.42, -4, 1, 0), UDim2.fromScale(0, 0), {
		baseCol = SMILE.BtnPressedRed,
		hoverCol = Color3.fromRGB(208, 42, 42),
		txtCol = SMILE.TextLight,
		zIndex = 6,
	})
	UI.RebuildAction = makeBevelButton(actionRow, "REBUILD", UDim2.new(0.30, -4, 1, 0), UDim2.new(0.42, 2, 0, 0), {
		zIndex = 6,
	})
	UI.UnloadAction = makeBevelButton(actionRow, "UNLOAD", UDim2.new(0.28, -2, 1, 0), UDim2.new(0.72, 2, 0, 0), {
		txtCol = SMILE.TextMutedDark,
		zIndex = 6,
	})
end
buildInspector()

-- ============================================================================
-- FIXED CONSOLE: OUTER BEVELED FRAME + CLEAN INNER SCROLLINGFRAME
-- (fixes the UIListLayout + createBevel overlap bug!)
-- ============================================================================
local function buildConsole()
	local headerBar = Instance.new("Frame")
	headerBar.Size = UDim2.new(1, 0, 0, 20)
	headerBar.Position = UDim2.fromOffset(0, 158)
	headerBar.BackgroundColor3 = SMILE.WinFaceAlt
	headerBar.BorderSizePixel = 0
	headerBar.ZIndex = 4
	headerBar.Parent = RightArea
	createBevel(headerBar, false, 1)

	local logHeader = Instance.new("TextLabel")
	logHeader.Size = UDim2.fromOffset(102, 20)
	logHeader.Position = UDim2.fromOffset(6, 0)
	logHeader.BackgroundTransparency = 1
	logHeader.Font = Enum.Font.GothamBold
	logHeader.TextSize = 10
	logHeader.TextColor3 = SMILE.TextDark
	logHeader.TextXAlignment = Enum.TextXAlignment.Left
	logHeader.Text = "SYSTEM OUTPUT"
	logHeader.ZIndex = 5
	logHeader.Parent = headerBar

	local logCountLbl = Instance.new("TextLabel")
	logCountLbl.Size = UDim2.fromOffset(44, 20)
	logCountLbl.Position = UDim2.fromOffset(104, 0)
	logCountLbl.BackgroundTransparency = 1
	logCountLbl.Font = Enum.Font.Code
	logCountLbl.TextSize = 10
	logCountLbl.TextColor3 = SMILE.TextMutedDark
	logCountLbl.TextXAlignment = Enum.TextXAlignment.Left
	logCountLbl.Text = "0 LN"
	logCountLbl.ZIndex = 5
	logCountLbl.Parent = headerBar

	local f3xBadge = Instance.new("TextLabel")
	f3xBadge.Size = UDim2.new(1, -236, 1, 0)
	f3xBadge.Position = UDim2.fromOffset(148, 0)
	f3xBadge.BackgroundTransparency = 1
	f3xBadge.Font = Enum.Font.Code
	f3xBadge.TextSize = 10
	f3xBadge.TextColor3 = SMILE.TextMutedDark
	f3xBadge.TextXAlignment = Enum.TextXAlignment.Right
	f3xBadge.TextTruncate = Enum.TextTruncate.AtEnd
	f3xBadge.Text = "F3X: SCANNING"
	f3xBadge.ZIndex = 5
	f3xBadge.Parent = headerBar

	local function miniToolBtn(label, xFromRight, width)
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(width, 16)
		b.Position = UDim2.new(1, xFromRight, 0, 2)
		b.BackgroundColor3 = SMILE.BtnFace
		b.BorderSizePixel = 0
		b.Font = Enum.Font.Code
		b.TextSize = 9
		b.TextColor3 = SMILE.TextDark
		b.Text = label
		b.AutoButtonColor = false
		b.ZIndex = 6
		b.Parent = headerBar
		local bev = createBevel(b, false, 1)
		addOutline(b, SMILE.BevelMid, 1)
		b.MouseButton1Down:Connect(function()
			bev.setPressed(true)
			playSfx("click")
		end)
		b.MouseButton1Up:Connect(function() bev.setPressed(false) end)
		b.MouseLeave:Connect(function() bev.setPressed(false) end)
		return b
	end

	UI.CopyLogBtn = miniToolBtn("CPY", -76, 34)
	UI.ClearLogBtn = miniToolBtn("CLR", -38, 34)
	UI.F3XBadge = f3xBadge
	UI.LogCountLbl = logCountLbl

	-- Outer framed container holds Bevel + CRT Scanlines
	local logFrame = Instance.new("Frame")
	logFrame.Name = "ConsoleFrame"
	logFrame.Size = UDim2.new(1, 0, 1, -237)
	logFrame.Position = UDim2.fromOffset(0, 179)
	logFrame.BackgroundColor3 = SMILE.InsetDark
	logFrame.BorderSizePixel = 0
	logFrame.ClipsDescendants = true
	logFrame.ZIndex = 4
	logFrame.Parent = RightArea
	createBevel(logFrame, true, 2)
	-- Scanlines sit BEHIND the scrolling text (ZIndex 5 < LogBox ZIndex 6) for crisp readability
	addScanlines(logFrame, UDim2.new(1, -4, 1, -4), UDim2.fromOffset(2, 2), 5, 42, 0.80)

	-- Inner ScrollingFrame: ONLY layout, padding, log rows, and cursor live inside!
	local logBox = Instance.new("ScrollingFrame")
	logBox.Name = "ConsoleScroll"
	logBox.Size = UDim2.new(1, -4, 1, -4)
	logBox.Position = UDim2.fromOffset(2, 2)
	logBox.BackgroundTransparency = 1
	logBox.BorderSizePixel = 0
	logBox.ScrollBarThickness = 5
	logBox.ScrollBarImageColor3 = SMILE.WinFace
	logBox.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
	logBox.CanvasSize = UDim2.fromOffset(0, 0)
	logBox.ScrollingDirection = Enum.ScrollingDirection.Y
	logBox.ZIndex = 6
	logBox.Parent = logFrame

	local logLayout = Instance.new("UIListLayout")
	logLayout.Padding = UDim.new(0, 2)
	logLayout.SortOrder = Enum.SortOrder.LayoutOrder
	logLayout.Parent = logBox

	local logPad = Instance.new("UIPadding")
	logPad.PaddingTop = UDim.new(0, 4)
	logPad.PaddingBottom = UDim.new(0, 5)
	logPad.PaddingLeft = UDim.new(0, 6)
	logPad.PaddingRight = UDim.new(0, 6)
	logPad.Parent = logBox

	local cursor = Instance.new("TextLabel")
	cursor.Name = "TerminalCursor"
	cursor.LayoutOrder = 9999999
	cursor.Size = UDim2.new(1, 0, 0, 14)
	cursor.BackgroundTransparency = 1
	cursor.Font = Enum.Font.Code
	cursor.TextSize = 11
	cursor.TextColor3 = SMILE.SuccessGreen
	cursor.TextXAlignment = Enum.TextXAlignment.Left
	cursor.Text = "> _"
	cursor.ZIndex = 7
	cursor.Parent = logBox

	-- Jump-to-bottom pill shown only when scrolled up
	local jumpBtn = Instance.new("TextButton")
	jumpBtn.Name = "JumpToBottom"
	jumpBtn.Size = UDim2.fromOffset(58, 16)
	jumpBtn.Position = UDim2.new(1, -68, 1, -22)
	jumpBtn.BackgroundColor3 = SMILE.BtnPressedRed
	jumpBtn.BorderSizePixel = 0
	jumpBtn.Font = Enum.Font.Code
	jumpBtn.TextSize = 9
	jumpBtn.TextColor3 = SMILE.TextLight
	jumpBtn.Text = "v NEW"
	jumpBtn.AutoButtonColor = false
	jumpBtn.Visible = false
	jumpBtn.ZIndex = 10
	jumpBtn.Parent = logFrame
	addOutline(jumpBtn, SMILE.BorderOuter, 1)

	UI.LogBox = logBox
	UI.LogLayout = logLayout
	UI.LogPad = logPad
	UI.LogCursor = cursor
	UI.JumpBottomBtn = jumpBtn
end
buildConsole()

-- Tip of the Day panel
local function buildTipPanel()
	local panel = Instance.new("Frame")
	panel.Size = UDim2.new(1, 0, 0, 52)
	panel.Position = UDim2.new(0, 0, 1, -52)
	panel.BackgroundColor3 = SMILE.InsetLight
	panel.BorderSizePixel = 0
	panel.ZIndex = 4
	panel.Parent = RightArea
	createBevel(panel, true, 2)

	local miniHdr = Instance.new("Frame")
	miniHdr.Size = UDim2.new(1, -4, 0, 16)
	miniHdr.Position = UDim2.fromOffset(2, 2)
	miniHdr.BackgroundColor3 = SMILE.HeaderBot
	miniHdr.BorderSizePixel = 0
	miniHdr.ZIndex = 5
	miniHdr.Parent = panel

	local badge = Instance.new("TextLabel")
	badge.Size = UDim2.fromOffset(14, 12)
	badge.Position = UDim2.fromOffset(3, 2)
	badge.BackgroundColor3 = SMILE.AccentGold
	badge.BorderSizePixel = 0
	badge.Font = Enum.Font.GothamBold
	badge.TextSize = 10
	badge.TextColor3 = SMILE.TextDark
	badge.Text = "!"
	badge.ZIndex = 6
	badge.Parent = miniHdr

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -70, 1, 0)
	title.Position = UDim2.fromOffset(21, 0)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.TextSize = 10
	title.TextColor3 = SMILE.TextLight
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Text = "TIP OF THE DAY"
	title.ZIndex = 6
	title.Parent = miniHdr

	local nextBtn = Instance.new("TextButton")
	nextBtn.Size = UDim2.fromOffset(40, 12)
	nextBtn.Position = UDim2.new(1, -43, 0, 2)
	nextBtn.BackgroundColor3 = SMILE.BtnFace
	nextBtn.BorderSizePixel = 0
	nextBtn.Font = Enum.Font.Code
	nextBtn.TextSize = 9
	nextBtn.TextColor3 = SMILE.TextDark
	nextBtn.Text = "NEXT"
	nextBtn.AutoButtonColor = false
	nextBtn.ZIndex = 6
	nextBtn.Parent = miniHdr
	addOutline(nextBtn, SMILE.BorderOuter, 1)

	local tipBar = Instance.new("TextLabel")
	tipBar.Size = UDim2.new(1, -14, 1, -22)
	tipBar.Position = UDim2.fromOffset(7, 20)
	tipBar.BackgroundTransparency = 1
	tipBar.Font = Enum.Font.Code
	tipBar.TextSize = 11
	tipBar.TextColor3 = SMILE.TextDark
	tipBar.TextXAlignment = Enum.TextXAlignment.Left
	tipBar.TextYAlignment = Enum.TextYAlignment.Center
	tipBar.TextWrapped = true
	tipBar.ZIndex = 5
	tipBar.Parent = panel

	UI.TipBar = tipBar
	UI.NextTipBtn = nextBtn
end
buildTipPanel()

-- ============================================================================
-- TASKBAR & START MENU
-- ============================================================================
local function buildTaskbarAndStartMenu()
	local taskbar = Instance.new("Frame")
	taskbar.Name = "Taskbar"
	taskbar.Size = UDim2.new(1, -4, 0, 26)
	taskbar.Position = UDim2.new(0, 2, 1, -28)
	taskbar.BackgroundColor3 = SMILE.TaskbarBg
	taskbar.BorderSizePixel = 0
	taskbar.ZIndex = 5
	taskbar.Parent = MainFrame
	createBevel(taskbar, false, 1)

	local startBtn = Instance.new("TextButton")
	startBtn.Size = UDim2.fromOffset(96, 20)
	startBtn.Position = UDim2.fromOffset(3, 3)
	startBtn.BackgroundColor3 = SMILE.BtnPressedRed
	startBtn.BorderSizePixel = 0
	startBtn.Text = ""
	startBtn.AutoButtonColor = false
	startBtn.ZIndex = 6
	startBtn.Parent = taskbar
	local startBev = createBevel(startBtn, false, 1)
	addOutline(startBtn, SMILE.BorderOuter, 1)

	createSmileyIcon(startBtn, 14, UDim2.fromOffset(4, 3), SMILE.InsetLight, SMILE.TextDark, 8)

	local startLbl = Instance.new("TextLabel")
	startLbl.Size = UDim2.new(1, -22, 1, 0)
	startLbl.Position = UDim2.fromOffset(22, 0)
	startLbl.BackgroundTransparency = 1
	startLbl.Font = Enum.Font.GothamBold
	startLbl.TextSize = 11
	startLbl.TextColor3 = SMILE.TextLight
	startLbl.TextXAlignment = Enum.TextXAlignment.Left
	startLbl.Text = "SmileOS"
	startLbl.ZIndex = 8
	startLbl.Parent = startBtn

	local pill = Instance.new("Frame")
	pill.Size = UDim2.fromOffset(122, 20)
	pill.Position = UDim2.fromOffset(104, 3)
	pill.BackgroundColor3 = SMILE.WinFaceAlt
	pill.BorderSizePixel = 0
	pill.ZIndex = 6
	pill.Parent = taskbar
	createBevel(pill, true, 1)

	local statusDot = Instance.new("Frame")
	statusDot.Size = UDim2.fromOffset(6, 6)
	statusDot.Position = UDim2.fromOffset(6, 7)
	statusDot.BackgroundColor3 = SMILE.AccentGold
	statusDot.BorderSizePixel = 0
	statusDot.ZIndex = 8
	statusDot.Parent = pill

	local pillLbl = Instance.new("TextLabel")
	pillLbl.Size = UDim2.new(1, -18, 1, 0)
	pillLbl.Position = UDim2.fromOffset(16, 0)
	pillLbl.BackgroundTransparency = 1
	pillLbl.Font = Enum.Font.Code
	pillLbl.TextSize = 10
	pillLbl.TextColor3 = SMILE.TextDark
	pillLbl.TextXAlignment = Enum.TextXAlignment.Left
	pillLbl.Text = "TERMINAL.EXE"
	pillLbl.ZIndex = 8
	pillLbl.Parent = pill

	local taskStatus = Instance.new("TextLabel")
	taskStatus.Size = UDim2.new(1, -372, 0, 20)
	taskStatus.Position = UDim2.fromOffset(232, 3)
	taskStatus.BackgroundTransparency = 1
	taskStatus.Font = Enum.Font.Code
	taskStatus.TextSize = 10
	taskStatus.TextColor3 = SMILE.TextMutedDark
	taskStatus.TextXAlignment = Enum.TextXAlignment.Left
	taskStatus.TextTruncate = Enum.TextTruncate.AtEnd
	taskStatus.Text = "BOOTING [RSHIFT]"
	taskStatus.ZIndex = 6
	taskStatus.Parent = taskbar

	local sfxBtn = Instance.new("TextButton")
	sfxBtn.Name = "SfxToggleBtn"
	sfxBtn.Size = UDim2.fromOffset(60, 20)
	sfxBtn.Position = UDim2.new(1, -135, 0, 3)
	sfxBtn.BackgroundColor3 = SMILE.BtnFace
	sfxBtn.BorderSizePixel = 0
	sfxBtn.Font = Enum.Font.Code
	sfxBtn.TextSize = 10
	sfxBtn.TextColor3 = SMILE.TextDark
	sfxBtn.Text = "SFX:ON"
	sfxBtn.AutoButtonColor = false
	sfxBtn.ZIndex = 6
	sfxBtn.Parent = taskbar
	local sfxBev = createBevel(sfxBtn, false, 1)
	addOutline(sfxBtn, SMILE.BevelMid, 1)

	local clockTray = Instance.new("Frame")
	clockTray.Size = UDim2.fromOffset(68, 20)
	clockTray.Position = UDim2.new(1, -71, 0, 3)
	clockTray.BackgroundColor3 = SMILE.WinFaceAlt
	clockTray.BorderSizePixel = 0
	clockTray.ZIndex = 6
	clockTray.Parent = taskbar
	createBevel(clockTray, true, 1)

	local clockTxt = Instance.new("TextLabel")
	clockTxt.Size = UDim2.fromScale(1, 1)
	clockTxt.BackgroundTransparency = 1
	clockTxt.Font = Enum.Font.Code
	clockTxt.TextSize = 10
	clockTxt.TextColor3 = SMILE.TextDark
	clockTxt.Text = os.date("%H:%M:%S")
	clockTxt.ZIndex = 7
	clockTxt.Parent = clockTray

	-- Start Menu popup (10 items -> 246px tall)
	local menu = Instance.new("Frame")
	menu.Name = "StartMenu"
	menu.Size = UDim2.fromOffset(196, 246)
	menu.Position = UDim2.new(0, 4, 1, -276)
	menu.BackgroundColor3 = SMILE.WinFace
	menu.BorderSizePixel = 0
	menu.Visible = false
	menu.Active = true
	menu.ZIndex = 30
	menu.Parent = MainFrame
	createBevel(menu, false, 2)
	addOutline(menu, SMILE.BorderOuter, 1)

	local strip = Instance.new("Frame")
	strip.Size = UDim2.new(0, 22, 1, -4)
	strip.Position = UDim2.fromOffset(2, 2)
	strip.BackgroundColor3 = SMILE.HeaderBot
	strip.BorderSizePixel = 0
	strip.ZIndex = 31
	strip.Parent = menu

	local sGrad = Instance.new("UIGradient")
	sGrad.Rotation = 90
	sGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, SMILE.HeaderTop),
		ColorSequenceKeypoint.new(1, SMILE.InsetDark),
	})
	sGrad.Parent = strip

	local brand = Instance.new("TextLabel")
	brand.Size = UDim2.fromOffset(200, 22)
	brand.Position = UDim2.new(0.5, -100, 0.5, -11)
	brand.Rotation = -90
	brand.BackgroundTransparency = 1
	brand.Font = Enum.Font.GothamBold
	brand.TextSize = 11
	brand.TextColor3 = SMILE.TextLight
	brand.Text = "SmileOS 2.1  //  F3X"
	brand.ZIndex = 32
	brand.Parent = strip

	local list = Instance.new("Frame")
	list.Size = UDim2.new(1, -28, 1, -8)
	list.Position = UDim2.fromOffset(26, 4)
	list.BackgroundTransparency = 1
	list.ZIndex = 31
	list.Parent = menu

	local lLayout = Instance.new("UIListLayout")
	lLayout.Padding = UDim.new(0, 2)
	lLayout.Parent = list

	UI.Taskbar = taskbar
	UI.StartBtn = startBtn
	UI.StartBevel = startBev
	UI.StatusDot = statusDot
	UI.TaskStatusLabel = taskStatus
	UI.SfxBtn = sfxBtn
	UI.SfxBevel = sfxBev
	UI.ClockText = clockTxt
	UI.StartMenu = menu
	UI.StartMenuList = list
end
buildTaskbarAndStartMenu()

-- ============================================================================
-- CONSOLE ENGINE (FIXED AUTO-SCROLL, RING BUFFER, TIMESTAMPS, TAGS)
-- ============================================================================
local function setStartMenuOpen(open)
	State.startMenuOpen = open
	UI.StartMenu.Visible = open
	UI.StartBevel.setPressed(open)
end

local function setStatus(text, color)
	if UI.TaskStatusLabel and UI.TaskStatusLabel.Parent then
		UI.TaskStatusLabel.Text = tostring(text) .. " [RSHIFT]"
		UI.TaskStatusLabel.TextColor3 = color or SMILE.TextMutedDark
	end
end

local function updateLogCanvas(forceScroll)
	local logBox = UI.LogBox
	if not logBox or not logBox.Parent then return end
	local padH = UI.LogPad.PaddingTop.Offset + UI.LogPad.PaddingBottom.Offset
	local contentY = UI.LogLayout.AbsoluteContentSize.Y + padH
	logBox.CanvasSize = UDim2.fromOffset(0, contentY)

	local maxScroll = math.max(0, contentY - logBox.AbsoluteWindowSize.Y)
	if forceScroll or State.logStickyBottom then
		logBox.CanvasPosition = Vector2.new(0, maxScroll)
		UI.JumpBottomBtn.Visible = false
	elseif maxScroll > 10 then
		UI.JumpBottomBtn.Visible = true
	end
end

local function inferTag(color)
	if color == SMILE.SuccessGreen then return "OK" end
	if color == SMILE.AccentRed then return "ERR" end
	if color == SMILE.AccentGold then return "WARN" end
	if color == SMILE.InfoBlue then return "INFO" end
	return "SYS"
end

local function logLine(msg, color, tag)
	if not State.alive or not UI.LogBox or not UI.LogBox.Parent then return end
	local resolvedColor = color or SMILE.TextLight
	local resolvedTag = tag or inferTag(resolvedColor)
	local stamp = os.date("%H:%M:%S")
	local plain = string.format("[%s] [%s] %s", stamp, resolvedTag, tostring(msg))

	State.logOrder += 1
	local lbl = Instance.new("TextLabel")
	lbl.LayoutOrder = State.logOrder
	lbl.Size = UDim2.new(1, 0, 0, 0)
	lbl.AutomaticSize = Enum.AutomaticSize.Y
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.Code
	lbl.TextSize = 11
	lbl.TextColor3 = resolvedColor
	lbl.TextTransparency = 1
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextYAlignment = Enum.TextYAlignment.Top
	lbl.TextWrapped = true
	lbl.Text = plain
	lbl.ZIndex = 7
	lbl.Parent = UI.LogBox

	table.insert(State.logEntries, { label = lbl, plain = plain })
	while #State.logEntries > MAX_LOG_LINES do
		local oldest = table.remove(State.logEntries, 1)
		if oldest and oldest.label and oldest.label.Parent then
			oldest.label:Destroy()
		end
	end
	UI.LogCountLbl.Text = tostring(#State.logEntries) .. " LN"

	TweenService:Create(lbl, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		TextTransparency = 0,
	}):Play()

	if State.logStickyBottom then
		task.defer(function()
			updateLogCanvas(false)
		end)
	end
end

local function clearConsole()
	for _, entry in ipairs(State.logEntries) do
		if entry.label and entry.label.Parent then
			entry.label:Destroy()
		end
	end
	table.clear(State.logEntries)
	State.logStickyBottom = true
	UI.LogCountLbl.Text = "0 LN"
	UI.JumpBottomBtn.Visible = false
	logLine("Console cleared.", SMILE.TextMutedLight, "SYS")
	task.defer(function()
		updateLogCanvas(true)
	end)
end

local function getConsoleText()
	local lines = {}
	for _, entry in ipairs(State.logEntries) do
		table.insert(lines, entry.plain)
	end
	return table.concat(lines, "\n")
end

trackConn(UI.LogLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	if State.alive then
		updateLogCanvas(false)
	end
end))

trackConn(UI.LogBox:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function()
	if State.alive then
		updateLogCanvas(false)
	end
end))

trackConn(UI.LogBox:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
	if not State.alive then return end
	local maxScroll = math.max(0, UI.LogBox.CanvasSize.Y.Offset - UI.LogBox.AbsoluteWindowSize.Y)
	local distFromBottom = maxScroll - UI.LogBox.CanvasPosition.Y
	State.logStickyBottom = distFromBottom <= 28
	UI.JumpBottomBtn.Visible = (not State.logStickyBottom) and (maxScroll > 10)
end))

UI.JumpBottomBtn.Activated:Connect(function()
	playSfx("click")
	State.logStickyBottom = true
	updateLogCanvas(true)
end)

UI.ClearLogBtn.Activated:Connect(clearConsole)

UI.CopyLogBtn.Activated:Connect(function()
	local txt = getConsoleText()
	if txt == "" then
		logLine("Console is empty.", SMILE.AccentGold, "WARN")
		return
	end
	if copyToClipboard(txt) then
		logLine("Copied " .. #State.logEntries .. " console line(s) to clipboard.", SMILE.SuccessGreen, "OK")
	else
		logLine("Clipboard API unavailable in this executor.", SMILE.AccentGold, "WARN")
	end
end)

-- Tip helper (never repeats same tip twice in a row)
local function cycleTip(silent)
	local idx = math.random(1, #TIPS)
	if #TIPS > 1 then
		while idx == State.lastTipIndex do
			idx = math.random(1, #TIPS)
		end
	end
	State.lastTipIndex = idx
	UI.TipBar.Text = TIPS[idx]
	if not silent then
		playSfx("click")
		logLine("Tip cycled.", SMILE.TextMutedLight, "TIP")
	end
end
cycleTip(true)
UI.NextTipBtn.Activated:Connect(function()
	cycleTip(false)
end)

-- ============================================================================
-- F3X DIAGNOSTICS + LIVE BACKPACK/CHARACTER WATCHER
-- ============================================================================
local function findF3XTool()
	local containers = {}
	if LocalPlayer.Character then
		table.insert(containers, LocalPlayer.Character)
	end
	local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
	if bp then
		table.insert(containers, bp)
	end

	for _, container in ipairs(containers) do
		for _, child in ipairs(container:GetChildren()) do
			if child:IsA("Tool") then
				local syncApi = child:FindFirstChild("SyncAPI")
				if syncApi and syncApi:FindFirstChild("ServerEndpoint") then
					return child, container.Name
				end
				if child.Name == "Building Tools" then
					return child, container.Name
				end
			end
		end
	end
	return nil, nil
end

local function checkF3XStatus(verbose)
	local tool, location = findF3XTool()
	if tool then
		State.f3xPresent = true
		UI.F3XBadge.Text = "F3X: OK (" .. string.upper(location) .. ")"
		UI.F3XBadge.TextColor3 = Color3.fromRGB(28, 128, 44)
		UI.StatusDot.BackgroundColor3 = SMILE.SuccessGreen
		if verbose then
			logLine("SyncAPI detected in " .. location .. " (" .. tool.Name .. ").", SMILE.SuccessGreen, "F3X")
		end
		return true
	else
		State.f3xPresent = false
		UI.F3XBadge.Text = "F3X: MISSING"
		UI.F3XBadge.TextColor3 = SMILE.AccentRed
		UI.StatusDot.BackgroundColor3 = SMILE.AccentGold
		if verbose then
			logLine("Building Tools (SyncAPI) not found in Backpack or Character.", SMILE.AccentGold, "F3X")
		end
		return false
	end
end

local function bindF3XWatcher(container)
	if not container then return end
	local function onChange(inst)
		if not State.alive then return end
		if inst:IsA("Tool") then
			task.defer(function()
				if State.alive then
					checkF3XStatus(false)
				end
			end)
		end
	end
	table.insert(State.containerConns, container.ChildAdded:Connect(onChange))
	table.insert(State.containerConns, container.ChildRemoved:Connect(onChange))
end

local function rebindF3XWatchers()
	for _, c in ipairs(State.containerConns) do
		pcall(function() c:Disconnect() end)
	end
	table.clear(State.containerConns)
	bindF3XWatcher(LocalPlayer.Character)
	bindF3XWatcher(LocalPlayer:FindFirstChildOfClass("Backpack"))
end

trackConn(LocalPlayer.CharacterAdded:Connect(function()
	task.defer(function()
		if State.alive then
			rebindF3XWatchers()
			checkF3XStatus(false)
		end
	end)
end))
rebindF3XWatchers()

-- ============================================================================
-- TOAST MANAGER & OWNER EASTER EGG (estragnoffu / WuzReborn)
-- ============================================================================
local function reflowToasts()
	for idx, entry in ipairs(State.activeToasts) do
		if entry.frame and entry.frame.Parent and not entry.dismissing then
			local targetY = 18 + (idx - 1) * 82
			TweenService:Create(entry.frame, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Position = UDim2.new(1, -(entry.width + 14), 0, targetY),
			}):Play()
		end
	end
end

local function showToast(headerText, messageText, subText, opts)
	if not State.alive or not ScreenGui.Parent then return nil end
	opts = opts or {}
	local W, H = 310, 74
	local toast = Instance.new("Frame")
	toast.Name = opts.name or "SmileOSToast"
	toast.Size = UDim2.fromOffset(W, H)
	toast.Position = UDim2.new(1, 20, 0, 18 + (#State.activeToasts * 82))
	toast.BackgroundColor3 = SMILE.WinFace
	toast.BorderSizePixel = 0
	toast.ClipsDescendants = true
	toast.Active = true
	toast.ZIndex = 70
	toast.Parent = ScreenGui
	createBevel(toast, false, 2)
	addOutline(toast, SMILE.BorderOuter, 1)

	local tHeader = Instance.new("Frame")
	tHeader.Size = UDim2.new(1, -4, 0, 20)
	tHeader.Position = UDim2.fromOffset(2, 2)
	tHeader.BackgroundColor3 = opts.headerColor or SMILE.HeaderTop
	tHeader.BorderSizePixel = 0
	tHeader.ZIndex = 71
	tHeader.Parent = toast

	local tHeaderLbl = Instance.new("TextLabel")
	tHeaderLbl.Size = UDim2.new(1, -30, 1, 0)
	tHeaderLbl.Position = UDim2.fromOffset(6, 0)
	tHeaderLbl.BackgroundTransparency = 1
	tHeaderLbl.Font = Enum.Font.GothamBold
	tHeaderLbl.TextSize = 11
	tHeaderLbl.TextColor3 = SMILE.TextLight
	tHeaderLbl.TextStrokeTransparency = 0.45
	tHeaderLbl.TextStrokeColor3 = Color3.new(0, 0, 0)
	tHeaderLbl.TextXAlignment = Enum.TextXAlignment.Left
	tHeaderLbl.TextTruncate = Enum.TextTruncate.AtEnd
	tHeaderLbl.Text = headerText
	tHeaderLbl.ZIndex = 72
	tHeaderLbl.Parent = tHeader

	local tClose = Instance.new("TextButton")
	tClose.Size = UDim2.fromOffset(18, 16)
	tClose.Position = UDim2.new(1, -20, 0, 2)
	tClose.BackgroundColor3 = SMILE.BtnFace
	tClose.BorderSizePixel = 0
	tClose.Font = Enum.Font.GothamBold
	tClose.TextSize = 10
	tClose.TextColor3 = SMILE.TextDark
	tClose.Text = "X"
	tClose.AutoButtonColor = false
	tClose.ZIndex = 72
	tClose.Parent = tHeader
	createBevel(tClose, false, 1)
	addOutline(tClose, SMILE.BorderOuter, 1)

	local tWell = Instance.new("Frame")
	tWell.Size = UDim2.new(1, -8, 1, -28)
	tWell.Position = UDim2.fromOffset(4, 24)
	tWell.BackgroundColor3 = SMILE.InsetDark
	tWell.BorderSizePixel = 0
	tWell.ZIndex = 71
	tWell.Parent = toast
	createBevel(tWell, true, 1)

	createSmileyIcon(tWell, 24, UDim2.fromOffset(7, 10), SMILE.WinFace, opts.faceColor or SMILE.AccentRed, 72)

	local tMsg = Instance.new("TextLabel")
	tMsg.Size = UDim2.new(1, -46, 0, 20)
	tMsg.Position = UDim2.fromOffset(39, 6)
	tMsg.BackgroundTransparency = 1
	tMsg.Font = Enum.Font.GothamBold
	tMsg.TextSize = 13
	tMsg.TextColor3 = SMILE.TextLight
	tMsg.TextXAlignment = Enum.TextXAlignment.Left
	tMsg.TextTruncate = Enum.TextTruncate.AtEnd
	tMsg.Text = messageText
	tMsg.ZIndex = 72
	tMsg.Parent = tWell

	local tSub = Instance.new("TextLabel")
	tSub.Size = UDim2.new(1, -46, 0, 14)
	tSub.Position = UDim2.fromOffset(39, 25)
	tSub.BackgroundTransparency = 1
	tSub.Font = Enum.Font.Code
	tSub.TextSize = 10
	tSub.TextColor3 = opts.subColor or SMILE.AccentGold
	tSub.TextXAlignment = Enum.TextXAlignment.Left
	tSub.TextTruncate = Enum.TextTruncate.AtEnd
	tSub.Text = subText or ""
	tSub.ZIndex = 72
	tSub.Parent = tWell

	local entry = {
		frame = toast,
		header = tHeader,
		sub = tSub,
		width = W,
		dismissing = false,
	}
	table.insert(State.activeToasts, entry)
	reflowToasts()

	local function dismiss()
		if entry.dismissing then return end
		entry.dismissing = true
		for i = #State.activeToasts, 1, -1 do
			if State.activeToasts[i] == entry then
				table.remove(State.activeToasts, i)
				break
			end
		end
		if opts.isOwner then
			for i = #State.ownerToastObjects, 1, -1 do
				if State.ownerToastObjects[i] == entry then
					table.remove(State.ownerToastObjects, i)
					break
				end
			end
		end
		reflowToasts()
		if toast.Parent then
			local curY = toast.Position.Y.Offset
			local outTw = TweenService:Create(toast, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
				Position = UDim2.new(1, 24, 0, curY),
			})
			outTw.Completed:Connect(function()
				if toast.Parent then toast:Destroy() end
			end)
			outTw:Play()
		end
	end

	tClose.Activated:Connect(dismiss)
	if opts.isOwner then
		table.insert(State.ownerToastObjects, entry)
	end
	task.delay(opts.duration or 5.5, dismiss)
	return entry
end

local function isOwnerPlayer(player)
	if not player or not player:IsA("Player") then return false end
	if IGNORE_SELF_OWNER and player == LocalPlayer then return false end
	return OWNER_USERNAMES[string.lower(player.Name)] == true
end

local function clearOwnerCharacterVisuals(entry)
	if not entry then return end
	if entry.highlight then
		pcall(function() entry.highlight:Destroy() end)
		entry.highlight = nil
	end
	if entry.billboard then
		pcall(function() entry.billboard:Destroy() end)
		entry.billboard = nil
	end
	entry.titleLabel = nil
end

local function attachOwnerVisuals(player, character)
	if not State.alive or not isOwnerPlayer(player) or not character then return end
	local entry = State.activeOwnerVisuals[player.UserId]
	if not entry then
		entry = { player = player }
		State.activeOwnerVisuals[player.UserId] = entry
	end
	clearOwnerCharacterVisuals(entry)

	local okHl, hl = pcall(function()
		local h = Instance.new("Highlight")
		h.Name = "SmileOS_OwnerHighlight"
		h.Adornee = character
		h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		h.FillTransparency = 0.72
		h.OutlineTransparency = 0
		h.FillColor = Color3.fromHSV(0, 0.9, 1)
		h.OutlineColor = Color3.fromHSV(0, 0.9, 1)
		h.Parent = character
		return h
	end)
	if okHl and hl then
		entry.highlight = hl
	end

	task.spawn(function()
		local targetPart = character:FindFirstChild("Head") or character:WaitForChild("Head", 4)
		if not targetPart then
			targetPart = character:FindFirstChild("HumanoidRootPart") or character:WaitForChild("HumanoidRootPart", 4)
		end
		if not State.alive or not targetPart or not character.Parent then return end
		if State.activeOwnerVisuals[player.UserId] ~= entry then return end

		local existingBb = targetPart:FindFirstChild("SmileOS_OwnerTitle")
		if existingBb then
			pcall(function() existingBb:Destroy() end)
		end

		local bb = Instance.new("BillboardGui")
		bb.Name = "SmileOS_OwnerTitle"
		bb.Adornee = targetPart
		bb.Size = UDim2.fromOffset(170, 48)
		bb.StudsOffset = Vector3.new(0, 2.75, 0)
		bb.AlwaysOnTop = true
		bb.LightInfluence = 0
		bb.MaxDistance = 300
		bb.Parent = targetPart

		local titleLbl = Instance.new("TextLabel")
		titleLbl.Name = "OwnerText"
		titleLbl.Size = UDim2.new(1, 0, 0, 28)
		titleLbl.BackgroundTransparency = 1
		titleLbl.Font = Enum.Font.GothamBold
		titleLbl.TextSize = 22
		titleLbl.TextColor3 = Color3.fromHSV(0, 0.95, 1)
		titleLbl.TextStrokeColor3 = Color3.new(0, 0, 0)
		titleLbl.TextStrokeTransparency = 0
		titleLbl.Text = "Owner"
		titleLbl.Parent = bb

		local subLbl = Instance.new("TextLabel")
		subLbl.Name = "OwnerHandle"
		subLbl.Size = UDim2.new(1, 0, 0, 16)
		subLbl.Position = UDim2.fromOffset(0, 26)
		subLbl.BackgroundTransparency = 1
		subLbl.Font = Enum.Font.Code
		subLbl.TextSize = 11
		subLbl.TextColor3 = SMILE.TextLight
		subLbl.TextStrokeColor3 = Color3.new(0, 0, 0)
		subLbl.TextStrokeTransparency = 0.2
		subLbl.Text = "@" .. player.Name
		subLbl.Parent = bb

		entry.billboard = bb
		entry.titleLabel = titleLbl
	end)
end

local function registerOwnerPlayer(player)
	if not State.alive or not isOwnerPlayer(player) then return end
	local entry = State.activeOwnerVisuals[player.UserId]
	if not entry then
		entry = { player = player }
		State.activeOwnerVisuals[player.UserId] = entry
	end
	if not entry.charConn then
		entry.charConn = trackConn(player.CharacterAdded:Connect(function(newChar)
			if State.alive then
				attachOwnerVisuals(player, newChar)
			end
		end))
	end
	if player.Character then
		attachOwnerVisuals(player, player.Character)
	end
	if not State.notifiedOwners[player.UserId] then
		State.notifiedOwners[player.UserId] = true
		playSfx("deploy")
		logLine("Wowzerzz you found meahh :OOO (" .. player.Name .. ")", SMILE.AccentGold, "EGG")
		showToast(
			"SmileOS 2.1  //  OWNER FOUND!",
			"Wowzerzz you found meahh :OOO",
			"OWNER: @" .. player.Name,
			{ name = "OwnerEasterEggToast", isOwner = true, duration = 6.5 }
		)
	end
end

local function unregisterOwnerPlayer(player)
	if not player then return end
	local entry = State.activeOwnerVisuals[player.UserId]
	if entry then
		clearOwnerCharacterVisuals(entry)
		if entry.charConn then
			pcall(function() entry.charConn:Disconnect() end)
			entry.charConn = nil
		end
		State.activeOwnerVisuals[player.UserId] = nil
	end
end

local function cleanupOwnerEasterEgg()
	for userId, entry in pairs(State.activeOwnerVisuals) do
		clearOwnerCharacterVisuals(entry)
		if entry.charConn then
			pcall(function() entry.charConn:Disconnect() end)
			entry.charConn = nil
		end
		State.activeOwnerVisuals[userId] = nil
	end
	for _, te in ipairs(State.activeToasts) do
		if te.frame and te.frame.Parent then
			pcall(function() te.frame:Destroy() end)
		end
	end
	table.clear(State.activeToasts)
	table.clear(State.ownerToastObjects)
end

trackConn(RunService.RenderStepped:Connect(function(dt)
	if not State.alive then return end
	if next(State.activeOwnerVisuals) == nil and #State.ownerToastObjects == 0 then return end

	State.rainbowHue = (State.rainbowHue + dt * 0.35) % 1
	local col = Color3.fromHSV(State.rainbowHue, 0.90, 1)
	local fillCol = Color3.fromHSV((State.rainbowHue + 0.08) % 1, 0.85, 1)

	for _, entry in pairs(State.activeOwnerVisuals) do
		if entry.highlight and entry.highlight.Parent then
			entry.highlight.OutlineColor = col
			entry.highlight.FillColor = fillCol
		end
		if entry.titleLabel and entry.titleLabel.Parent then
			entry.titleLabel.TextColor3 = col
		end
	end

	for _, te in ipairs(State.ownerToastObjects) do
		if te.header and te.header.Parent then
			te.header.BackgroundColor3 = Color3.fromHSV(State.rainbowHue, 0.78, 0.72)
		end
		if te.sub and te.sub.Parent then
			te.sub.TextColor3 = col
		end
	end
end))

trackConn(Players.PlayerAdded:Connect(registerOwnerPlayer))
trackConn(Players.PlayerRemoving:Connect(unregisterOwnerPlayer))

-- ============================================================================
-- REMOTE LOADER & ANTI-GRIEF BRIDGE + CONFIRM DIALOG
-- ============================================================================
local function refreshRigStateUI()
	local hasActiveRig = (State.activeController ~= nil) or (State.activeCharId ~= nil)
	UI.RebuildAction.setEnabled(hasActiveRig)
	UI.UnloadAction.setEnabled(hasActiveRig)

	local selIsRunning = (State.activeCharId ~= nil and State.selectedChar and State.selectedChar.id == State.activeCharId)
	UI.ActivePill.Text = selIsRunning and "ACTIVE" or "STANDBY"
	UI.ActivePill.TextColor3 = selIsRunning and SMILE.SuccessGreen or SMILE.TextMutedLight
	UI.ActivePillStroke.Color = selIsRunning and SMILE.SuccessGreen or SMILE.BevelDark

	for _, entry in ipairs(State.sideButtons) do
		entry.liveBadge.Visible = (State.activeCharId ~= nil and entry.data.id == State.activeCharId)
	end
end

local function fetchAndCompile(relPath)
	local cacheBuster = HttpService:GenerateGUID(false) .. "_" .. tostring(math.floor(os.clock() * 1000))
	local url = BASE_URL .. relPath .. "?t=" .. cacheBuster
	logLine("GET " .. relPath .. " ...", SMILE.TextMutedLight, "NET")

	local okHttp, source = pcall(function()
		return game:HttpGet(url, true)
	end)

	if not okHttp or type(source) ~= "string" or #source == 0 then
		return nil, "HTTP fetch failed: " .. tostring(source)
	end

	local head = source:sub(1, 64)
	if head:find("404: Not Found", 1, true) or head:find("400: Invalid", 1, true) then
		return nil, "Remote returned error: " .. head:sub(1, 32)
	end

	local fn, compileErr = loadstring(source)
	if not fn then
		return nil, "Compile error: " .. tostring(compileErr)
	end

	return fn, nil
end

local function refreshAntiGriefCardUI()
	if not UI.AgBtn or not UI.AgBtn.Parent then return end

	if State.agLoading then
		UI.AgHeader.BackgroundColor3 = SMILE.HeaderBot
		UI.AgBadge.Text = "BOOT"
		UI.AgBadge.TextColor3 = SMILE.AccentGold
		UI.AgBadgeStroke.Color = SMILE.AccentGold
		UI.AgStatus.Text = "STATE: BOOTING..."
		UI.AgStatus.TextColor3 = SMILE.AccentGold
		UI.AgBevel.setPressed(true)
		UI.AgBtn.BackgroundColor3 = SMILE.BtnLocked
		UI.AgBtnLabel.Text = "LOADING..."
		UI.AgBtnLabel.TextColor3 = SMILE.TextMutedDark
		UI.AgDot.BackgroundColor3 = SMILE.AccentGold
		return
	end

	if not State.agController then
		UI.AgHeader.BackgroundColor3 = State.agLoadFailed and SMILE.HeaderBot or SMILE.HeaderInactive
		UI.AgBadge.Text = State.agLoadFailed and "ERR" or "OFF"
		UI.AgBadge.TextColor3 = State.agLoadFailed and SMILE.AccentRed or SMILE.TextMutedLight
		UI.AgBadgeStroke.Color = State.agLoadFailed and SMILE.AccentRed or SMILE.BevelDark
		UI.AgStatus.Text = State.agLoadFailed and "STATE: LOAD ERROR" or "STATE: UNLOADED"
		UI.AgStatus.TextColor3 = State.agLoadFailed and SMILE.AccentRed or SMILE.TextMutedLight
		UI.AgBevel.setPressed(false)
		UI.AgBtn.BackgroundColor3 = SMILE.BtnFace
		UI.AgBtnLabel.Text = State.agLoadFailed and "RETRY SHIELD" or "LAUNCH SHIELD"
		UI.AgBtnLabel.TextColor3 = SMILE.TextDark
		UI.AgDot.BackgroundColor3 = State.agLoadFailed and SMILE.AccentRed or SMILE.BevelDark
		return
	end

	if State.agWindowOpen then
		UI.AgHeader.BackgroundColor3 = SMILE.HeaderTop
		UI.AgBadge.Text = "ON"
		UI.AgBadge.TextColor3 = SMILE.SuccessGreen
		UI.AgBadgeStroke.Color = SMILE.SuccessGreen
		UI.AgStatus.Text = "STATE: PANEL OPEN"
		UI.AgStatus.TextColor3 = SMILE.SuccessGreen
		UI.AgBevel.setPressed(true)
		UI.AgBtn.BackgroundColor3 = SMILE.BtnPressedRed
		UI.AgBtnLabel.Text = "HIDE SHIELD"
		UI.AgBtnLabel.TextColor3 = SMILE.TextLight
		UI.AgDot.BackgroundColor3 = SMILE.SuccessGreen
	else
		UI.AgHeader.BackgroundColor3 = SMILE.HeaderBot
		UI.AgBadge.Text = "RDY"
		UI.AgBadge.TextColor3 = SMILE.AccentGold
		UI.AgBadgeStroke.Color = SMILE.AccentGold
		UI.AgStatus.Text = "STATE: STANDBY"
		UI.AgStatus.TextColor3 = SMILE.TextLight
		UI.AgBevel.setPressed(false)
		UI.AgBtn.BackgroundColor3 = SMILE.BtnFace
		UI.AgBtnLabel.Text = "OPEN SHIELD"
		UI.AgBtnLabel.TextColor3 = SMILE.TextDark
		UI.AgDot.BackgroundColor3 = SMILE.AccentGold
	end
end

local function updateAntiGriefButtonVisual(isOpen)
	State.agWindowOpen = (isOpen == true)
	refreshAntiGriefCardUI()
end

local function loadAntiGrief(openAfterLoad)
	if State.agController or State.agLoading or not State.alive then
		return State.agController ~= nil
	end
	State.agLoading = true
	State.agLoadFailed = false
	refreshAntiGriefCardUI()

	local agFn, agErr = fetchAndCompile("Antigrief.lua")
	if not State.alive then
		State.agLoading = false
		return false
	end
	if not agFn then
		playSfx("warn")
		logLine("Antigrief.lua error: " .. tostring(agErr), SMILE.AccentRed, "ERR")
		State.agLoading = false
		State.agLoadFailed = true
		refreshAntiGriefCardUI()
		return false
	end

	local okMod, agModule = pcall(agFn)
	if not okMod then
		playSfx("warn")
		logLine("Error loading Antigrief.lua: " .. tostring(agModule), SMILE.AccentRed, "ERR")
		State.agLoading = false
		State.agLoadFailed = true
		refreshAntiGriefCardUI()
		return false
	end

	local ctx = {
		THEME = THEME,
		ScreenGui = ScreenGui,
		MainFrame = MainFrame,
		onStateChanged = updateAntiGriefButtonVisual,
	}

	local ctrl = agModule
	if type(agModule) == "function" then
		local okInit, initRes = pcall(agModule, ctx)
		if not okInit then
			playSfx("warn")
			logLine("Runtime error in Antigrief.lua: " .. tostring(initRes), SMILE.AccentRed, "ERR")
			State.agLoading = false
			State.agLoadFailed = true
			refreshAntiGriefCardUI()
			return false
		end
		ctrl = initRes
	elseif type(agModule) == "table" and type(agModule.init) == "function" then
		local okInit, initRes = pcall(agModule.init, ctx)
		if not okInit then
			playSfx("warn")
			logLine("Init error in Antigrief.lua: " .. tostring(initRes), SMILE.AccentRed, "ERR")
			State.agLoading = false
			State.agLoadFailed = true
			refreshAntiGriefCardUI()
			return false
		end
		ctrl = initRes or agModule
	end

	if not State.alive then
		if type(ctrl) == "table" and type(ctrl.cleanup) == "function" then
			pcall(ctrl.cleanup)
		end
		State.agLoading = false
		return false
	end

	State.agController = ctrl
	State.agLoading = false
	State.agLoadFailed = false
	playSfx("bootDone")
	logLine("Antigrief.lua online.", SMILE.SuccessGreen, "OK")

	if openAfterLoad and type(ctrl) == "table" and type(ctrl.setOpen) == "function" then
		ctrl.setOpen(true)
	else
		refreshAntiGriefCardUI()
	end
	return true
end

local function showAntiGriefConfirm()
	if not State.alive or not ScreenGui.Parent then return end
	if ScreenGui:FindFirstChild("AntiGriefConfirmDialog") then return end

	local DIALOG_W, DIALOG_H = 416, 232
	local function computeDialogScale()
		local vp = getScreenSize(ScreenGui)
		local isCompact = UserInputService.TouchEnabled or vp.X < 760 or vp.Y < 540
		local fitScale = math.min((vp.X - 24) / DIALOG_W, (vp.Y - 24) / DIALOG_H)
		return isCompact and math.clamp(fitScale, 0.52, 0.86) or math.clamp(fitScale, 0.70, 1.0)
	end

	local scaleVal = computeDialogScale()
	local vp = getScreenSize(ScreenGui)

	local dlg = Instance.new("Frame")
	dlg.Name = "AntiGriefConfirmDialog"
	dlg.Size = UDim2.fromOffset(DIALOG_W, 28)
	dlg.Position = UDim2.fromOffset(
		math.max(0, math.floor((vp.X - DIALOG_W * scaleVal) * 0.5)),
		math.max(0, math.floor((vp.Y - DIALOG_H * scaleVal) * 0.5))
	)
	dlg.BackgroundColor3 = SMILE.WinFace
	dlg.BorderSizePixel = 0
	dlg.Active = true
	dlg.ClipsDescendants = true
	dlg.ZIndex = 60
	dlg.Parent = ScreenGui

	local dlgScale = Instance.new("UIScale")
	dlgScale.Scale = scaleVal
	dlgScale.Parent = dlg
	createBevel(dlg, false, 2)
	addOutline(dlg, SMILE.BorderOuter, 1)

	local sizeConn = ScreenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if not dlg.Parent then return end
		dlgScale.Scale = computeDialogScale()
		task.defer(function()
			if dlg.Parent then clampWindowToScreen(dlg, ScreenGui) end
		end)
	end)

	local tBar = Instance.new("Frame")
	tBar.Size = UDim2.new(1, -4, 0, 26)
	tBar.Position = UDim2.fromOffset(2, 2)
	tBar.BackgroundColor3 = SMILE.HeaderTop
	tBar.BorderSizePixel = 0
	tBar.Active = true
	tBar.ZIndex = 62
	tBar.Parent = dlg

	local dGrad = Instance.new("UIGradient")
	dGrad.Rotation = 90
	dGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(224, 58, 58)),
		ColorSequenceKeypoint.new(0.18, SMILE.HeaderTop),
		ColorSequenceKeypoint.new(1, SMILE.HeaderBot),
	})
	dGrad.Parent = tBar

	createSmileyIcon(tBar, 18, UDim2.fromOffset(5, 4), SMILE.InsetLight, SMILE.TextDark, 63)

	local tTitle = Instance.new("TextLabel")
	tTitle.Size = UDim2.new(1, -60, 1, 0)
	tTitle.Position = UDim2.fromOffset(28, 0)
	tTitle.BackgroundTransparency = 1
	tTitle.Font = Enum.Font.GothamBold
	tTitle.TextSize = 13
	tTitle.TextColor3 = SMILE.TextLight
	tTitle.TextStrokeTransparency = 0.65
	tTitle.TextStrokeColor3 = Color3.new(0, 0, 0)
	tTitle.TextXAlignment = Enum.TextXAlignment.Left
	tTitle.TextTruncate = Enum.TextTruncate.AtEnd
	tTitle.Text = "SmileOS 2.1  -  ANTI-GRIEF WARNING"
	tTitle.ZIndex = 63
	tTitle.Parent = tBar

	local closeX = Instance.new("TextButton")
	closeX.Size = UDim2.fromOffset(24, 20)
	closeX.Position = UDim2.new(1, -27, 0, 3)
	closeX.BackgroundColor3 = Color3.fromRGB(215, 60, 56)
	closeX.BorderSizePixel = 0
	closeX.Font = Enum.Font.GothamBold
	closeX.TextSize = 12
	closeX.TextColor3 = SMILE.TextLight
	closeX.Text = "X"
	closeX.AutoButtonColor = false
	closeX.ZIndex = 63
	closeX.Parent = tBar
	local xBev = createBevel(closeX, false, 1)
	addOutline(closeX, SMILE.BorderOuter, 1)
	closeX.MouseButton1Down:Connect(function() xBev.setPressed(true); playSfx("click") end)
	closeX.MouseButton1Up:Connect(function() xBev.setPressed(false) end)
	closeX.MouseLeave:Connect(function() xBev.setPressed(false) end)

	makeDraggable(tBar, dlg, ScreenGui)

	local well = Instance.new("Frame")
	well.Size = UDim2.new(1, -16, 0, 146)
	well.Position = UDim2.fromOffset(8, 34)
	well.BackgroundColor3 = SMILE.InsetDark
	well.BorderSizePixel = 0
	well.ZIndex = 62
	well.Parent = dlg
	createBevel(well, true, 2)
	addScanlines(well, UDim2.new(1, -4, 1, -4), UDim2.fromOffset(2, 2), 63, 36, 0.86)

	local warnTag = Instance.new("TextLabel")
	warnTag.Size = UDim2.new(1, -18, 0, 18)
	warnTag.Position = UDim2.fromOffset(9, 7)
	warnTag.BackgroundTransparency = 1
	warnTag.Font = Enum.Font.Code
	warnTag.TextSize = 11
	warnTag.TextColor3 = SMILE.AccentGold
	warnTag.TextXAlignment = Enum.TextXAlignment.Left
	warnTag.Text = "[!] MODULE: Antigrief.lua  //  CONFIRM EXECUTION"
	warnTag.ZIndex = 64
	warnTag.Parent = well

	local bodyTxt = Instance.new("TextLabel")
	bodyTxt.Size = UDim2.new(1, -18, 1, -34)
	bodyTxt.Position = UDim2.fromOffset(9, 28)
	bodyTxt.BackgroundTransparency = 1
	bodyTxt.Font = Enum.Font.Code
	bodyTxt.TextSize = 12
	bodyTxt.TextColor3 = SMILE.TextLight
	bodyTxt.TextXAlignment = Enum.TextXAlignment.Left
	bodyTxt.TextYAlignment = Enum.TextYAlignment.Top
	bodyTxt.TextWrapped = true
	bodyTxt.Text = "Yo, this is a feature for making the hackers on f3x dont destroy the map and do a bunch of shit on it, yet the script is not perfect, so it can cause lags and unexpected actions, are you sure you wanna load it up?"
	bodyTxt.ZIndex = 64
	bodyTxt.Parent = well

	local btnRow = Instance.new("Frame")
	btnRow.Size = UDim2.new(1, -16, 0, 32)
	btnRow.Position = UDim2.new(0, 8, 1, -42)
	btnRow.BackgroundTransparency = 1
	btnRow.ZIndex = 62
	btnRow.Parent = dlg

	local confirm = makeBevelButton(btnRow, "CONFIRM", UDim2.new(0.5, -5, 1, 0), UDim2.fromOffset(0, 0), {
		baseCol = Color3.fromRGB(46, 156, 66),
		hoverCol = Color3.fromRGB(62, 184, 84),
		txtCol = SMILE.TextLight,
		zIndex = 62,
	})
	local cancel = makeBevelButton(btnRow, "CANCEL", UDim2.new(0.5, -5, 1, 0), UDim2.new(0.5, 5, 0, 0), {
		zIndex = 62,
	})

	playSfx("warn")
	TweenService:Create(dlg, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(DIALOG_W, DIALOG_H),
	}):Play()

	local closing = false
	local function closeDialog(onClosed)
		if closing or not dlg.Parent then return end
		closing = true
		confirm.btn.Active = false
		cancel.btn.Active = false
		closeX.Active = false
		if sizeConn then pcall(function() sizeConn:Disconnect() end) end
		for _, d in ipairs(dlg:GetDescendants()) do
			if d:IsA("TextLabel") then
				TweenService:Create(d, TweenInfo.new(0.14), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
			end
		end
		TweenService:Create(dlgScale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
			Scale = scaleVal * 0.85,
		}):Play()
		local tw = TweenService:Create(dlg, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
			Size = UDim2.fromOffset(DIALOG_W, 0),
			BackgroundTransparency = 1,
		})
		tw.Completed:Connect(function()
			if dlg.Parent then dlg:Destroy() end
			if type(onClosed) == "function" then onClosed() end
		end)
		tw:Play()
	end

	confirm.btn.Activated:Connect(function()
		closeDialog(function()
			task.spawn(function() loadAntiGrief(true) end)
		end)
	end)
	local function onCancel()
		closeDialog()
		logLine("Anti-Grief launch cancelled.", SMILE.TextMutedLight, "SYS")
	end
	cancel.btn.Activated:Connect(onCancel)
	closeX.Activated:Connect(onCancel)
end

local function triggerAntiGriefAction()
	if State.agLoading then
		logLine("Antigrief.lua is still loading...", SMILE.AccentGold, "WARN")
		return
	end
	if type(State.agController) == "table" and type(State.agController.toggle) == "function" then
		State.agController.toggle()
		return
	end
	showAntiGriefConfirm()
end

local function markRigDeployGrace(seconds)
	if type(State.agController) == "table" and type(State.agController.markRigDeployGrace) == "function" then
		pcall(State.agController.markRigDeployGrace, seconds)
	end
end

local function clearProtectedRig()
	if type(State.agController) == "table" and type(State.agController.clearProtectedRig) == "function" then
		pcall(State.agController.clearProtectedRig)
	end
end

UI.AgBtn.MouseEnter:Connect(function()
	if State.agLoading or State.agWindowOpen then return end
	playSfx("hover")
	TweenService:Create(UI.AgBtn, TweenInfo.new(0.09), { BackgroundColor3 = SMILE.BtnHover }):Play()
end)
UI.AgBtn.MouseLeave:Connect(function()
	if State.agLoading then return end
	UI.AgBevel.setPressed(State.agWindowOpen)
	UI.AgBtnLabel.Position = UDim2.fromOffset(18, 0)
	if not State.agWindowOpen then
		TweenService:Create(UI.AgBtn, TweenInfo.new(0.09), { BackgroundColor3 = SMILE.BtnFace }):Play()
	end
end)
UI.AgBtn.MouseButton1Down:Connect(function()
	if State.agLoading then return end
	UI.AgBevel.setPressed(true)
	UI.AgBtnLabel.Position = UDim2.fromOffset(19, 1)
	playSfx("click")
end)
UI.AgBtn.MouseButton1Up:Connect(function()
	if State.agLoading then return end
	UI.AgBevel.setPressed(State.agWindowOpen)
	UI.AgBtnLabel.Position = UDim2.fromOffset(18, 0)
end)
UI.AgBtn.Activated:Connect(triggerAntiGriefAction)

-- ============================================================================
-- RIG LOADER ENGINE (CORE -> CHARACTER(CORE) HANDOFF)
-- ============================================================================
local function getGlobalFn(name)
	if type(env[name]) == "function" then return env[name], env end
	if type(_G[name]) == "function" then return _G[name], _G end
	return nil, nil
end

local function cleanupActiveRig()
	local cleaned = 0

	if type(State.activeController) == "table" and type(State.activeController.cleanup) == "function" then
		local ok, err = pcall(State.activeController.cleanup)
		if ok then
			cleaned += 1
		else
			logLine("Controller cleanup error: " .. tostring(err), SMILE.AccentRed, "ERR")
		end
	elseif type(State.activeController) == "function" then
		pcall(State.activeController)
		cleaned += 1
	end
	State.activeController = nil
	State.activeCharId = nil

	for _, store in ipairs({ env, _G }) do
		if type(store.ULTRAKILL_F3X) == "table" and type(store.ULTRAKILL_F3X.cleanup) == "function" then
			pcall(store.ULTRAKILL_F3X.cleanup)
			store.ULTRAKILL_F3X = nil
			cleaned += 1
		end
	end

	for _, globalName in ipairs(LEGACY_CLEANUP_GLOBALS) do
		local fn, store = getGlobalFn(globalName)
		if fn then
			local ok, err = pcall(fn)
			if ok then
				cleaned += 1
			else
				logLine(globalName .. " error: " .. tostring(err), SMILE.AccentRed, "ERR")
			end
			if store then store[globalName] = nil end
		end
	end

	for _, globalName in ipairs(LEGACY_REBUILD_GLOBALS) do
		env[globalName] = nil
		_G[globalName] = nil
	end

	clearProtectedRig()
	refreshRigStateUI()

	if cleaned > 0 then
		logLine("Cleaned previous rig (" .. cleaned .. " hook(s)).", SMILE.TextMutedLight, "RIG")
	end
end

local function deployCharacter(charData)
	if State.busy or not State.alive then
		playSfx("warn")
		logLine("Terminal busy. Wait for current operation.", SMILE.AccentGold, "WARN")
		return
	end
	if not charData.unlocked or not charData.path then
		playSfx("warn")
		logLine(charData.name .. " is locked / not yet deployed.", SMILE.AccentGold, "WARN")
		return
	end

	State.busy = true
	UI.StatusDot.BackgroundColor3 = SMILE.AccentRed
	setStatus("DEPLOYING " .. charData.name, SMILE.HeaderBot)
	checkF3XStatus(true)
	markRigDeployGrace(4.5)
	cleanupActiveRig()

	local Core = {}
	local coreFn, coreErr = fetchAndCompile("core.lua")
	if not State.alive then State.busy = false; return end
	if coreFn then
		local okCore, loadedCore = pcall(coreFn)
		if okCore and type(loadedCore) == "table" then
			Core = loadedCore
			logLine("core.lua loaded.", SMILE.SuccessGreen, "OK")
		else
			logLine("core.lua invalid return; using fallback Core.", SMILE.AccentGold, "WARN")
		end
	else
		logLine("core.lua warning: " .. tostring(coreErr) .. " (fallback Core)", SMILE.AccentGold, "WARN")
	end

	local charFn, charErr = fetchAndCompile(charData.path)
	if not State.alive then State.busy = false; return end
	if not charFn then
		playSfx("warn")
		logLine(tostring(charErr), SMILE.AccentRed, "ERR")
		setStatus("FETCH ERROR", SMILE.AccentRed)
		checkF3XStatus(false)
		State.busy = false
		return
	end

	local okMod, charModule = pcall(charFn)
	if not State.alive then State.busy = false; return end
	if not okMod then
		playSfx("warn")
		logLine("Error loading " .. charData.path .. ": " .. tostring(charModule), SMILE.AccentRed, "ERR")
		setStatus("LOAD ERROR", SMILE.AccentRed)
		checkF3XStatus(false)
		State.busy = false
		return
	end

	local result = charModule
	markRigDeployGrace(4.0)
	if type(charModule) == "function" then
		logLine("Initializing " .. charData.name .. "(Core)...", SMILE.TextMutedLight, "RIG")
		local okInit, initRes = pcall(charModule, Core)
		if not okInit then
			playSfx("warn")
			logLine("Runtime error in " .. charData.path .. ": " .. tostring(initRes), SMILE.AccentRed, "ERR")
			setStatus("RUNTIME ERROR", SMILE.AccentRed)
			checkF3XStatus(false)
			State.busy = false
			return
		end
		result = initRes
	elseif type(charModule) == "table" and type(charModule.init) == "function" then
		local okInit, initRes = pcall(charModule.init, Core)
		if not okInit then
			playSfx("warn")
			logLine("Init error in " .. charData.path .. ": " .. tostring(initRes), SMILE.AccentRed, "ERR")
			setStatus("INIT ERROR", SMILE.AccentRed)
			checkF3XStatus(false)
			State.busy = false
			return
		end
		result = initRes or charModule
	end

	if not State.alive then
		if type(result) == "table" and type(result.cleanup) == "function" then
			pcall(result.cleanup)
		end
		State.busy = false
		return
	end

	State.activeController = result
	State.activeCharId = charData.id
	refreshRigStateUI()
	checkF3XStatus(false)
	playSfx("deploy")
	logLine("DEPLOYED: " .. charData.name .. " ACTIVE.", SMILE.SuccessGreen, "OK")
	setStatus(charData.name .. " ACTIVE", Color3.fromRGB(28, 128, 44))
	State.busy = false
end

local function triggerRebuild()
	if State.busy or not State.alive then
		playSfx("warn")
		logLine("Terminal busy. Wait for current operation.", SMILE.AccentGold, "WARN")
		return
	end
	if not State.activeController and not State.activeCharId then
		playSfx("warn")
		logLine("No active rig to rebuild.", SMILE.AccentGold, "WARN")
		return
	end

	markRigDeployGrace(3.5)
	setStatus("REBUILDING...", SMILE.HeaderBot)
	if type(State.activeController) == "table" and type(State.activeController.rebuild) == "function" then
		local ok, err = pcall(State.activeController.rebuild)
		playSfx(ok and "deploy" or "warn")
		logLine(ok and "Rebuild triggered via controller." or ("Rebuild error: " .. tostring(err)), ok and SMILE.SuccessGreen or SMILE.AccentRed, ok and "RIG" or "ERR")
		local label = State.activeCharId and string.upper(State.activeCharId) or State.selectedChar.name
		setStatus(ok and (label .. " ACTIVE") or "REBUILD ERROR", ok and Color3.fromRGB(28, 128, 44) or SMILE.AccentRed)
		return
	end

	for _, store in ipairs({ env, _G }) do
		if type(store.ULTRAKILL_F3X) == "table" and type(store.ULTRAKILL_F3X.rebuild) == "function" then
			local ok, err = pcall(store.ULTRAKILL_F3X.rebuild)
			playSfx(ok and "deploy" or "warn")
			logLine(ok and "Rebuild triggered via ULTRAKILL_F3X." or ("Rebuild error: " .. tostring(err)), ok and SMILE.SuccessGreen or SMILE.AccentRed, ok and "RIG" or "ERR")
			return
		end
	end

	for _, globalName in ipairs(LEGACY_REBUILD_GLOBALS) do
		local fn = getGlobalFn(globalName)
		if fn then
			local ok, err = pcall(fn)
			playSfx(ok and "deploy" or "warn")
			logLine(ok and ("Rebuild triggered (" .. globalName .. ").") or ("Rebuild error: " .. tostring(err)), ok and SMILE.SuccessGreen or SMILE.AccentRed, ok and "RIG" or "ERR")
			return
		end
	end

	logLine("No rebuild hook found. Redeploying " .. State.selectedChar.name .. "...", SMILE.AccentGold, "WARN")
	task.spawn(function() deployCharacter(State.selectedChar) end)
end

-- ============================================================================
-- POPULATE MACHINES, WIRE CONTROLS & START MENU
-- ============================================================================
local function selectCharacter(charData, skipFlash)
	State.selectedChar = charData
	UI.SelectedTitle.Text = charData.name
	UI.CodeBadge.Text = charData.code or "MCH"
	UI.SelectedSub.Text = charData.subtitle
	UI.SelectedDesc.Text = charData.desc
	UI.DeployAction.setEnabled(charData.unlocked == true)

	renderMachineEmblem(UI.EmblemCanvas, charData)
	for _, br in ipairs(UI.EmblemBrackets) do
		br.BackgroundColor3 = charData.accent or SMILE.AccentRed
	end
	refreshRigStateUI()

	if not skipFlash then
		UI.SelectFlash.BackgroundColor3 = charData.accent or SMILE.AccentRed
		UI.SelectFlash.BackgroundTransparency = 0.78
		TweenService:Create(UI.SelectFlash, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1,
		}):Play()
	end

	for _, entry in ipairs(State.sideButtons) do
		local isSel = (entry.data.id == charData.id)
		entry.bevel.setPressed(isSel)
		entry.arrow.Visible = isSel
		local targetBg = isSel and SMILE.BtnPressedRed or (entry.data.unlocked and SMILE.BtnFace or SMILE.BtnLocked)
		TweenService:Create(entry.btn, TweenInfo.new(0.14), { BackgroundColor3 = targetBg }):Play()
		entry.label.TextColor3 = isSel and SMILE.TextLight or (entry.data.unlocked and SMILE.TextDark or SMILE.TextMutedDark)
	end
end

for _, charData in ipairs(CHARACTERS) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 34)
	btn.BackgroundColor3 = charData.unlocked and SMILE.BtnFace or SMILE.BtnLocked
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.ZIndex = 5
	btn.Parent = UI.SideList
	local bev = createBevel(btn, false, 2)
	addOutline(btn, SMILE.BevelMid, 1)

	local accentBar = Instance.new("Frame")
	accentBar.Size = UDim2.new(0, 3, 1, -6)
	accentBar.Position = UDim2.fromOffset(3, 3)
	accentBar.BackgroundColor3 = charData.accent or SMILE.AccentRed
	accentBar.BorderSizePixel = 0
	accentBar.ZIndex = 7
	accentBar.Parent = btn

	local arrow = Instance.new("TextLabel")
	arrow.Size = UDim2.fromOffset(12, 34)
	arrow.Position = UDim2.fromOffset(8, 0)
	arrow.BackgroundTransparency = 1
	arrow.Font = Enum.Font.GothamBold
	arrow.TextSize = 12
	arrow.TextColor3 = SMILE.AccentGold
	arrow.Text = ">"
	arrow.Visible = false
	arrow.ZIndex = 7
	arrow.Parent = btn

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -54, 1, 0)
	lbl.Position = UDim2.fromOffset(21, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 12
	lbl.TextColor3 = charData.unlocked and SMILE.TextDark or SMILE.TextMutedDark
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Text = charData.unlocked and charData.name or (charData.name .. " [LOCK]")
	lbl.ZIndex = 7
	lbl.Parent = btn

	local liveBadge = Instance.new("TextLabel")
	liveBadge.Size = UDim2.fromOffset(26, 14)
	liveBadge.Position = UDim2.new(1, -30, 0.5, -7)
	liveBadge.BackgroundColor3 = SMILE.InsetDark
	liveBadge.BorderSizePixel = 0
	liveBadge.Font = Enum.Font.Code
	liveBadge.TextSize = 9
	liveBadge.TextColor3 = SMILE.SuccessGreen
	liveBadge.Text = "ON"
	liveBadge.Visible = false
	liveBadge.ZIndex = 7
	liveBadge.Parent = btn
	addOutline(liveBadge, SMILE.SuccessGreen, 1)

	table.insert(State.sideButtons, {
		data = charData,
		btn = btn,
		bevel = bev,
		arrow = arrow,
		label = lbl,
		liveBadge = liveBadge,
	})

	btn.MouseEnter:Connect(function()
		if State.selectedChar.id ~= charData.id and charData.unlocked then
			playSfx("hover")
			TweenService:Create(btn, TweenInfo.new(0.09), { BackgroundColor3 = SMILE.BtnHover }):Play()
		end
	end)
	btn.MouseLeave:Connect(function()
		if State.selectedChar.id ~= charData.id then
			TweenService:Create(btn, TweenInfo.new(0.09), {
				BackgroundColor3 = charData.unlocked and SMILE.BtnFace or SMILE.BtnLocked,
			}):Play()
		end
	end)
	btn.Activated:Connect(function()
		playSfx("click")
		selectCharacter(charData, false)
	end)
end

UI.DeployAction.btn.Activated:Connect(function()
	task.spawn(function() deployCharacter(State.selectedChar) end)
end)
UI.RebuildAction.btn.Activated:Connect(function()
	task.spawn(triggerRebuild)
end)
UI.UnloadAction.btn.Activated:Connect(function()
	if State.busy then
		playSfx("warn")
		logLine("Terminal busy. Wait for current operation.", SMILE.AccentGold, "WARN")
		return
	end
	cleanupActiveRig()
	setStatus("STANDBY", SMILE.TextMutedDark)
	logLine("All active rigs unloaded.", SMILE.AccentGold, "RIG")
end)

local function updateSfxVisual()
	UI.SfxBtn.Text = State.sfxEnabled and "SFX:ON" or "SFX:OFF"
	UI.SfxBtn.TextColor3 = State.sfxEnabled and SMILE.TextDark or SMILE.TextMutedDark
	UI.SfxBevel.setPressed(not State.sfxEnabled)
end

UI.SfxBtn.MouseButton1Down:Connect(function() UI.SfxBevel.setPressed(true) end)
UI.SfxBtn.MouseButton1Up:Connect(function() UI.SfxBevel.setPressed(not State.sfxEnabled) end)
UI.SfxBtn.Activated:Connect(function()
	State.sfxEnabled = not State.sfxEnabled
	updateSfxVisual()
	if State.sfxEnabled then playSfx("click") end
	logLine("Terminal SFX " .. (State.sfxEnabled and "ENABLED." or "MUTED."), SMILE.TextMutedLight, "SYS")
end)

UI.StartBtn.Activated:Connect(function()
	playSfx("click")
	setStartMenuOpen(not State.startMenuOpen)
end)

UI.MinBtn.Activated:Connect(function()
	if State.bootRunning or State.closing then return end
	setStartMenuOpen(false)
	State.minimized = not State.minimized
	if not State.minimized then
		Body.Visible = true
		UI.Taskbar.Visible = true
	end
	local tw = TweenService:Create(MainFrame, TweenInfo.new(0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Size = State.minimized and UDim2.fromOffset(FULL_WIDTH, COLLAPSED_HEIGHT) or UDim2.fromOffset(FULL_WIDTH, FULL_HEIGHT),
	})
	tw.Completed:Connect(function()
		if not State.alive then return end
		if State.minimized then
			Body.Visible = false
			UI.Taskbar.Visible = false
		end
		clampWindowToScreen(MainFrame, ScreenGui)
	end)
	tw:Play()
	UI.MinBtn.Text = State.minimized and "+" or "_"
end)

local function fullTerminalCleanup()
	if not State.alive and not ScreenGui.Parent then return end
	State.alive = false
	State.bootRunning = false

	if State.bootRenderConn then
		pcall(function() State.bootRenderConn:Disconnect() end)
		State.bootRenderConn = nil
	end
	cleanupOwnerEasterEgg()

	if type(State.agController) == "table" and type(State.agController.cleanup) == "function" then
		pcall(State.agController.cleanup)
	end
	State.agController = nil

	for _, conn in ipairs(State.containerConns) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(State.containerConns)

	for _, conn in ipairs(State.connections) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(State.connections)

	cleanupActiveRig()

	for _, s in ipairs(State.sfxInstances) do
		pcall(function() if s and s.Parent then s:Destroy() end end)
	end
	table.clear(State.sfxInstances)

	if ScreenGui and ScreenGui.Parent then
		ScreenGui:Destroy()
	end
end

env.ULTRAKILL_TERMINAL_CLEANUP = fullTerminalCleanup
_G.ULTRAKILL_TERMINAL_CLEANUP = fullTerminalCleanup

local function shutdownTerminal()
	if State.closing then return end
	State.closing = true
	setStartMenuOpen(false)
	local tw = TweenService:Create(MainFrame, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Size = UDim2.fromOffset(FULL_WIDTH, 0),
	})
	tw.Completed:Connect(fullTerminalCleanup)
	tw:Play()
end

UI.CloseBtn.Activated:Connect(shutdownTerminal)

-- Global hotkeys: RightShift toggles window, Space/Return skips boot screen
trackConn(UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not State.alive then return end
	if State.bootRunning and (input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.Return) then
		State.bootSkipRequested = true
		return
	end
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.RightShift then
		setStartMenuOpen(false)
		MainFrame.Visible = not MainFrame.Visible
		playSfx("click")
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 and State.startMenuOpen then
		task.defer(function()
			if not State.alive or not State.startMenuOpen then return end
			local pos = UserInputService:GetMouseLocation()
			local mPos, mSz = UI.StartMenu.AbsolutePosition, UI.StartMenu.AbsoluteSize
			local bPos, bSz = UI.StartBtn.AbsolutePosition, UI.StartBtn.AbsoluteSize
			local inMenu = pos.X >= mPos.X and pos.X <= mPos.X + mSz.X and pos.Y >= mPos.Y and pos.Y <= mPos.Y + mSz.Y
			local inStart = pos.X >= bPos.X and pos.X <= bPos.X + bSz.X and pos.Y >= bPos.Y and pos.Y <= bPos.Y + bSz.Y
			if not inMenu and not inStart then
				setStartMenuOpen(false)
			end
		end)
	end
end))

-- ============================================================================
-- REMADE CRT / BIOS POST BOOT SCREEN
-- ============================================================================
local function runBootSequence(isReplay)
	if State.bootRunning or not State.alive then return end
	State.bootRunning = true
	State.bootSkipRequested = false
	setStartMenuOpen(false)

	if State.minimized then
		State.minimized = false
		Body.Visible = true
		UI.Taskbar.Visible = true
		UI.MinBtn.Text = "_"
		MainFrame.Size = UDim2.fromOffset(FULL_WIDTH, FULL_HEIGHT)
	end

	if State.bootSplash and State.bootSplash.Parent then
		State.bootSplash:Destroy()
	end

	local splash = Instance.new("Frame")
	splash.Name = "BootSplash"
	splash.Size = UDim2.new(1, -4, 1, -30)
	splash.Position = UDim2.fromOffset(2, 28)
	splash.BackgroundColor3 = SMILE.InsetDeep
	splash.BorderSizePixel = 0
	splash.Active = true
	splash.ClipsDescendants = true
	splash.ZIndex = 40
	splash.Parent = MainFrame
	State.bootSplash = splash

	-- Subtle vignette borders
	local function vigEdge(size, pos, rot)
		local f = Instance.new("Frame")
		f.Size = size
		f.Position = pos
		f.BackgroundColor3 = Color3.new(0, 0, 0)
		f.BorderSizePixel = 0
		f.Active = false
		f.ZIndex = 48
		f.Parent = splash
		local g = Instance.new("UIGradient")
		g.Rotation = rot
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.35),
			NumberSequenceKeypoint.new(1, 1),
		})
		g.Parent = f
	end
	vigEdge(UDim2.new(1, 0, 0, 22), UDim2.fromOffset(0, 0), 90)
	vigEdge(UDim2.new(1, 0, 0, 22), UDim2.new(0, 0, 1, -22), -90)
	vigEdge(UDim2.new(0, 20, 1, 0), UDim2.fromOffset(0, 0), 0)
	vigEdge(UDim2.new(0, 20, 1, 0), UDim2.new(1, -20, 0, 0), 180)

	addScanlines(splash, UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), 47, 106, 0.84)

	-- Moving CRT sweep bar
	local sweepBar = Instance.new("Frame")
	sweepBar.Size = UDim2.new(1, 0, 0, 18)
	sweepBar.Position = UDim2.fromOffset(0, -18)
	sweepBar.BackgroundColor3 = SMILE.AccentRed
	sweepBar.BackgroundTransparency = 0.90
	sweepBar.BorderSizePixel = 0
	sweepBar.Active = false
	sweepBar.ZIndex = 46
	sweepBar.Parent = splash

	-- Initial CRT horizontal power-on flash line
	local powerFlash = Instance.new("Frame")
	powerFlash.Size = UDim2.new(1, 0, 0, 4)
	powerFlash.Position = UDim2.fromScale(0, 0.5)
	powerFlash.AnchorPoint = Vector2.new(0, 0.5)
	powerFlash.BackgroundColor3 = SMILE.TextLight
	powerFlash.BackgroundTransparency = 0.15
	powerFlash.BorderSizePixel = 0
	powerFlash.ZIndex = 52
	powerFlash.Parent = splash

	-- Top BIOS Header
	local biosHdr = Instance.new("Frame")
	biosHdr.Size = UDim2.new(1, -20, 0, 24)
	biosHdr.Position = UDim2.fromOffset(10, 6)
	biosHdr.BackgroundTransparency = 1
	biosHdr.ZIndex = 42
	biosHdr.Parent = splash

	local biosLeft = Instance.new("TextLabel")
	biosLeft.Size = UDim2.new(0.62, 0, 1, 0)
	biosLeft.BackgroundTransparency = 1
	biosLeft.Font = Enum.Font.Code
	biosLeft.TextSize = 11
	biosLeft.TextColor3 = SMILE.TextLight
	biosLeft.TextXAlignment = Enum.TextXAlignment.Left
	biosLeft.Text = "SMILEOS BIOS v2.1.0 // ULTRAKILL-F3X KERNEL"
	biosLeft.ZIndex = 43
	biosLeft.Parent = biosHdr

	local biosRight = Instance.new("TextLabel")
	biosRight.Size = UDim2.new(0.38, 0, 1, 0)
	biosRight.Position = UDim2.fromScale(0.62, 0)
	biosRight.BackgroundTransparency = 1
	biosRight.Font = Enum.Font.Code
	biosRight.TextSize = 10
	biosRight.TextColor3 = SMILE.AccentGold
	biosRight.TextXAlignment = Enum.TextXAlignment.Right
	biosRight.Text = "REV: P-1  |  MEM: 64MB"
	biosRight.ZIndex = 43
	biosRight.Parent = biosHdr

	local div = Instance.new("Frame")
	div.Size = UDim2.new(1, -20, 0, 2)
	div.Position = UDim2.fromOffset(10, 32)
	div.BackgroundColor3 = SMILE.AccentRed
	div.BorderSizePixel = 0
	div.ZIndex = 42
	div.Parent = splash

	local divGrad = Instance.new("UIGradient")
	divGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, SMILE.AccentRed),
		ColorSequenceKeypoint.new(0.6, SMILE.AccentGold),
		ColorSequenceKeypoint.new(1, SMILE.InsetMid),
	})
	divGrad.Parent = div

	-- LEFT PANEL: Tactical Reticle + Glitching SmileOS Emblem
	local emblemPanel = Instance.new("Frame")
	emblemPanel.Size = UDim2.fromOffset(186, 266)
	emblemPanel.Position = UDim2.fromOffset(10, 42)
	emblemPanel.BackgroundColor3 = SMILE.InsetDark
	emblemPanel.BorderSizePixel = 0
	emblemPanel.ZIndex = 41
	emblemPanel.Parent = splash
	createBevel(emblemPanel, true, 1)
	addCornerBrackets(emblemPanel, SMILE.AccentRed, 12, 2, 5, 44)

	local reticleHolder = Instance.new("Frame")
	reticleHolder.Size = UDim2.fromOffset(118, 118)
	reticleHolder.Position = UDim2.new(0.5, -59, 0, 30)
	reticleHolder.BackgroundTransparency = 1
	reticleHolder.ZIndex = 42
	reticleHolder.Parent = emblemPanel

	local outerRing = Instance.new("Frame")
	outerRing.Size = UDim2.fromOffset(92, 92)
	outerRing.Position = UDim2.fromScale(0.5, 0.5)
	outerRing.AnchorPoint = Vector2.new(0.5, 0.5)
	outerRing.BackgroundTransparency = 1
	outerRing.Rotation = 45
	outerRing.ZIndex = 42
	outerRing.Parent = reticleHolder
	addOutline(outerRing, SMILE.AccentCrimson, 2)

	local innerRing = Instance.new("Frame")
	innerRing.Size = UDim2.fromOffset(78, 78)
	innerRing.Position = UDim2.fromScale(0.5, 0.5)
	innerRing.AnchorPoint = Vector2.new(0.5, 0.5)
	innerRing.BackgroundTransparency = 1
	innerRing.Rotation = 0
	innerRing.ZIndex = 42
	innerRing.Parent = reticleHolder
	addOutline(innerRing, SMILE.AccentGold, 1)

	-- Chromatic glitch echoes behind central SmileOS emblem
	local ghostRed = createSmileyIcon(reticleHolder, 54, UDim2.new(0.5, -29, 0.5, -27), SMILE.InsetDark, SMILE.AccentRed, 43)
	ghostRed.BackgroundTransparency = 0.65
	local ghostCyan = createSmileyIcon(reticleHolder, 54, UDim2.new(0.5, -25, 0.5, -27), SMILE.InsetDark, SMILE.AccentCyan, 43)
	ghostCyan.BackgroundTransparency = 0.65
	local mainLogo = createSmileyIcon(reticleHolder, 54, UDim2.new(0.5, -27, 0.5, -27), SMILE.WinFace, SMILE.AccentRed, 44)

	-- Vertical scan laser sweeping across the logo
	local logoLaser = Instance.new("Frame")
	logoLaser.Size = UDim2.new(0, 68, 0, 2)
	logoLaser.Position = UDim2.new(0.5, -34, 0, 24)
	logoLaser.BackgroundColor3 = SMILE.AccentGold
	logoLaser.BorderSizePixel = 0
	logoLaser.ZIndex = 45
	logoLaser.Parent = reticleHolder

	local brandTitle = Instance.new("TextLabel")
	brandTitle.Size = UDim2.new(1, -16, 0, 26)
	brandTitle.Position = UDim2.fromOffset(8, 158)
	brandTitle.BackgroundTransparency = 1
	brandTitle.Font = Enum.Font.GothamBold
	brandTitle.TextSize = 20
	brandTitle.TextColor3 = SMILE.TextLight
	brandTitle.Text = "SmileOS 2.1"
	brandTitle.ZIndex = 43
	brandTitle.Parent = emblemPanel

	local brandSub = Instance.new("TextLabel")
	brandSub.Size = UDim2.new(1, -16, 0, 14)
	brandSub.Position = UDim2.fromOffset(8, 184)
	brandSub.BackgroundTransparency = 1
	brandSub.Font = Enum.Font.Code
	brandSub.TextSize = 10
	brandSub.TextColor3 = SMILE.AccentGold
	brandSub.Text = "ULTRAKILL // F3X LOADER"
	brandSub.ZIndex = 43
	brandSub.Parent = emblemPanel

	local statusPill = Instance.new("Frame")
	statusPill.Size = UDim2.fromOffset(116, 22)
	statusPill.Position = UDim2.new(0.5, -58, 0, 212)
	statusPill.BackgroundColor3 = SMILE.InsetMid
	statusPill.BorderSizePixel = 0
	statusPill.ZIndex = 43
	statusPill.Parent = emblemPanel
	local statusStroke = addOutline(statusPill, SMILE.AccentGold, 1)

	local statusDot = Instance.new("Frame")
	statusDot.Size = UDim2.fromOffset(7, 7)
	statusDot.Position = UDim2.new(0, 8, 0.5, -3)
	statusDot.BackgroundColor3 = SMILE.AccentGold
	statusDot.BorderSizePixel = 0
	statusDot.ZIndex = 44
	statusDot.Parent = statusPill

	local statusText = Instance.new("TextLabel")
	statusText.Size = UDim2.new(1, -22, 1, 0)
	statusText.Position = UDim2.fromOffset(20, 0)
	statusText.BackgroundTransparency = 1
	statusText.Font = Enum.Font.Code
	statusText.TextSize = 11
	statusText.TextColor3 = SMILE.AccentGold
	statusText.TextXAlignment = Enum.TextXAlignment.Left
	statusText.Text = "BOOTING..."
	statusText.ZIndex = 44
	statusText.Parent = statusPill

	local motto = Instance.new("TextLabel")
	motto.Size = UDim2.new(1, -12, 0, 14)
	motto.Position = UDim2.fromOffset(6, 242)
	motto.BackgroundTransparency = 1
	motto.Font = Enum.Font.Code
	motto.TextSize = 9
	motto.TextColor3 = SMILE.TextMutedLight
	motto.Text = "BLOOD IS FUEL // HELL IS FULL"
	motto.ZIndex = 43
	motto.Parent = emblemPanel

	-- RIGHT PANEL: Live BIOS / POST Diagnostic Log
	local postPanel = Instance.new("Frame")
	postPanel.Size = UDim2.fromOffset(382, 266)
	postPanel.Position = UDim2.fromOffset(204, 42)
	postPanel.BackgroundColor3 = SMILE.InsetDark
	postPanel.BorderSizePixel = 0
	postPanel.ZIndex = 41
	postPanel.Parent = splash
	createBevel(postPanel, true, 1)

	local postHdr = Instance.new("Frame")
	postHdr.Size = UDim2.new(1, -4, 0, 20)
	postHdr.Position = UDim2.fromOffset(2, 2)
	postHdr.BackgroundColor3 = SMILE.HeaderBot
	postHdr.BorderSizePixel = 0
	postHdr.ZIndex = 42
	postHdr.Parent = postPanel

	local postHdrLbl = Instance.new("TextLabel")
	postHdrLbl.Size = UDim2.new(1, -80, 1, 0)
	postHdrLbl.Position = UDim2.fromOffset(7, 0)
	postHdrLbl.BackgroundTransparency = 1
	postHdrLbl.Font = Enum.Font.GothamBold
	postHdrLbl.TextSize = 10
	postHdrLbl.TextColor3 = SMILE.TextLight
	postHdrLbl.TextXAlignment = Enum.TextXAlignment.Left
	postHdrLbl.Text = "POWER-ON SELF TEST (POST)"
	postHdrLbl.ZIndex = 43
	postHdrLbl.Parent = postHdr

	local postSubLbl = Instance.new("TextLabel")
	postSubLbl.Size = UDim2.fromOffset(74, 20)
	postSubLbl.Position = UDim2.new(1, -78, 0, 0)
	postSubLbl.BackgroundTransparency = 1
	postSubLbl.Font = Enum.Font.Code
	postSubLbl.TextSize = 9
	postSubLbl.TextColor3 = SMILE.AccentGold
	postSubLbl.TextXAlignment = Enum.TextXAlignment.Right
	postSubLbl.Text = "CH: PRIMARY"
	postSubLbl.ZIndex = 43
	postSubLbl.Parent = postHdr

	local postLogArea = Instance.new("Frame")
	postLogArea.Size = UDim2.new(1, -14, 1, -30)
	postLogArea.Position = UDim2.fromOffset(7, 26)
	postLogArea.BackgroundTransparency = 1
	postLogArea.ClipsDescendants = true
	postLogArea.ZIndex = 42
	postLogArea.Parent = postPanel

	local postLayout = Instance.new("UIListLayout")
	postLayout.Padding = UDim.new(0, 4)
	postLayout.SortOrder = Enum.SortOrder.LayoutOrder
	postLayout.Parent = postLogArea

	local postOrder = 0
	local function addPostLine(badgeText, badgeCol, bodyText, bodyCol)
		postOrder += 1
		local row = Instance.new("Frame")
		row.LayoutOrder = postOrder
		row.Size = UDim2.new(1, 0, 0, 16)
		row.BackgroundTransparency = 1
		row.ZIndex = 43
		row.Parent = postLogArea

		local b = Instance.new("TextLabel")
		b.Size = UDim2.fromOffset(50, 16)
		b.BackgroundTransparency = 1
		b.Font = Enum.Font.Code
		b.TextSize = 10
		b.TextColor3 = badgeCol
		b.TextXAlignment = Enum.TextXAlignment.Left
		b.Text = badgeText
		b.TextTransparency = 1
		b.ZIndex = 44
		b.Parent = row

		local t = Instance.new("TextLabel")
		t.Size = UDim2.new(1, -54, 1, 0)
		t.Position = UDim2.fromOffset(52, 0)
		t.BackgroundTransparency = 1
		t.Font = Enum.Font.Code
		t.TextSize = 10
		t.TextColor3 = bodyCol or SMILE.TextLight
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextTruncate = Enum.TextTruncate.AtEnd
		t.Text = bodyText
		t.TextTransparency = 1
		t.ZIndex = 44
		t.Parent = row

		TweenService:Create(b, TweenInfo.new(0.10), { TextTransparency = 0 }):Play()
		TweenService:Create(t, TweenInfo.new(0.10), { TextTransparency = 0 }):Play()
	end

	-- BOTTOM PANEL: 20-Segment LED Progress Bar + Hex Ticker + Skip
	local footPanel = Instance.new("Frame")
	footPanel.Size = UDim2.fromOffset(576, 84)
	footPanel.Position = UDim2.fromOffset(10, 316)
	footPanel.BackgroundColor3 = SMILE.InsetDark
	footPanel.BorderSizePixel = 0
	footPanel.ZIndex = 41
	footPanel.Parent = splash
	createBevel(footPanel, true, 1)

	local phaseLbl = Instance.new("TextLabel")
	phaseLbl.Size = UDim2.new(1, -100, 0, 18)
	phaseLbl.Position = UDim2.fromOffset(10, 8)
	phaseLbl.BackgroundTransparency = 1
	phaseLbl.Font = Enum.Font.Code
	phaseLbl.TextSize = 11
	phaseLbl.TextColor3 = SMILE.TextLight
	phaseLbl.TextXAlignment = Enum.TextXAlignment.Left
	phaseLbl.Text = "PHASE: INITIALIZING KERNEL..."
	phaseLbl.ZIndex = 43
	phaseLbl.Parent = footPanel

	local pctLbl = Instance.new("TextLabel")
	pctLbl.Size = UDim2.fromOffset(76, 20)
	pctLbl.Position = UDim2.new(1, -86, 0, 6)
	pctLbl.BackgroundTransparency = 1
	pctLbl.Font = Enum.Font.GothamBold
	pctLbl.TextSize = 15
	pctLbl.TextColor3 = SMILE.AccentGold
	pctLbl.TextXAlignment = Enum.TextXAlignment.Right
	pctLbl.Text = "00%"
	pctLbl.ZIndex = 43
	pctLbl.Parent = footPanel

	local segTrack = Instance.new("Frame")
	segTrack.Size = UDim2.new(1, -20, 0, 22)
	segTrack.Position = UDim2.fromOffset(10, 30)
	segTrack.BackgroundColor3 = SMILE.InsetDeep
	segTrack.BorderSizePixel = 0
	segTrack.ZIndex = 42
	segTrack.Parent = footPanel
	addOutline(segTrack, SMILE.BevelDark, 1)

	local segInner = Instance.new("Frame")
	segInner.Size = UDim2.new(1, -6, 1, -6)
	segInner.Position = UDim2.fromOffset(3, 3)
	segInner.BackgroundTransparency = 1
	segInner.ZIndex = 43
	segInner.Parent = segTrack

	local segLayout = Instance.new("UIListLayout")
	segLayout.FillDirection = Enum.FillDirection.Horizontal
	segLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	segLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	segLayout.Padding = UDim.new(0, 3)
	segLayout.Parent = segInner

	local SEG_COUNT = 20
	local segments = {}
	for i = 1, SEG_COUNT do
		local seg = Instance.new("Frame")
		seg.Size = UDim2.new(1 / SEG_COUNT, -3, 1, 0)
		seg.BackgroundColor3 = Color3.fromRGB(34, 24, 26)
		seg.BorderSizePixel = 0
		seg.ZIndex = 44
		seg.Parent = segInner
		segments[i] = seg
	end

	local function setProgress(frac, flashGreen)
		local pct = math.clamp(math.floor(frac * 100 + 0.5), 0, 100)
		pctLbl.Text = string.format("%02d%%", pct)
		local lit = math.floor(frac * SEG_COUNT + 0.001)
		for i = 1, SEG_COUNT do
			if flashGreen then
				segments[i].BackgroundColor3 = SMILE.SuccessGreen
			elseif i <= lit then
				if i == lit and lit < SEG_COUNT then
					segments[i].BackgroundColor3 = SMILE.AccentGold
				else
					local ratio = i / SEG_COUNT
					segments[i].BackgroundColor3 = Color3.fromRGB(
						math.floor(172 + ratio * 66),
						math.floor(24 + ratio * 38),
						math.floor(24 + ratio * 16)
					)
				end
			else
				segments[i].BackgroundColor3 = Color3.fromRGB(34, 24, 26)
			end
		end
	end

	local hexLbl = Instance.new("TextLabel")
	hexLbl.Size = UDim2.new(1, -110, 0, 16)
	hexLbl.Position = UDim2.fromOffset(10, 59)
	hexLbl.BackgroundTransparency = 1
	hexLbl.Font = Enum.Font.Code
	hexLbl.TextSize = 10
	hexLbl.TextColor3 = SMILE.TextMutedLight
	hexLbl.TextXAlignment = Enum.TextXAlignment.Left
	hexLbl.Text = "ADDR: 0x7FF4A000  //  LINK: STANDBY"
	hexLbl.ZIndex = 43
	hexLbl.Parent = footPanel

	local skipBtn = Instance.new("TextButton")
	skipBtn.Size = UDim2.fromOffset(82, 18)
	skipBtn.Position = UDim2.new(1, -92, 0, 58)
	skipBtn.BackgroundColor3 = SMILE.InsetMid
	skipBtn.BorderSizePixel = 0
	skipBtn.Font = Enum.Font.Code
	skipBtn.TextSize = 10
	skipBtn.TextColor3 = SMILE.TextMutedLight
	skipBtn.Text = "SKIP >>"
	skipBtn.AutoButtonColor = false
	skipBtn.ZIndex = 44
	skipBtn.Parent = footPanel
	addOutline(skipBtn, SMILE.BevelDark, 1)

	skipBtn.MouseEnter:Connect(function()
		skipBtn.TextColor3 = SMILE.AccentGold
		skipBtn.BackgroundColor3 = SMILE.AccentCrimson
	end)
	skipBtn.MouseLeave:Connect(function()
		skipBtn.TextColor3 = SMILE.TextMutedLight
		skipBtn.BackgroundColor3 = SMILE.InsetMid
	end)
	skipBtn.Activated:Connect(function()
		State.bootSkipRequested = true
	end)

	-- Center Access Banner shown briefly at 100%
	local accessBanner = Instance.new("Frame")
	accessBanner.Size = UDim2.new(1, -24, 0, 44)
	accessBanner.Position = UDim2.new(0, 12, 0.5, -22)
	accessBanner.BackgroundColor3 = SMILE.InsetDeep
	accessBanner.BackgroundTransparency = 1
	accessBanner.BorderSizePixel = 0
	accessBanner.Visible = false
	accessBanner.ZIndex = 50
	accessBanner.Parent = splash
	local accessStroke = addOutline(accessBanner, SMILE.SuccessGreen, 2)
	accessStroke.Transparency = 1

	local accessLbl = Instance.new("TextLabel")
	accessLbl.Size = UDim2.fromScale(1, 1)
	accessLbl.BackgroundTransparency = 1
	accessLbl.Font = Enum.Font.GothamBold
	accessLbl.TextSize = 18
	accessLbl.TextColor3 = SMILE.SuccessGreen
	accessLbl.TextTransparency = 1
	accessLbl.Text = "TERMINAL ONLINE  //  ACCESS GRANTED"
	accessLbl.ZIndex = 51
	accessLbl.Parent = accessBanner

	-- Live ambient boot animations (reticle spin, laser sweep, sweep bar, status pulse)
	local bootClock = 0
	local glitchTimer = 0
	if State.bootRenderConn then
		pcall(function() State.bootRenderConn:Disconnect() end)
	end
	State.bootRenderConn = RunService.RenderStepped:Connect(function(dt)
		if not State.alive or not splash.Parent then return end
		bootClock += dt
		outerRing.Rotation = (outerRing.Rotation + dt * 36) % 360
		innerRing.Rotation = (innerRing.Rotation - dt * 58) % 360

		local sweepY = ((bootClock * 130) % 428) - 18
		sweepBar.Position = UDim2.fromOffset(0, sweepY)

		local laserY = 24 + ((math.sin(bootClock * 4.2) * 0.5 + 0.5) * 68)
		logoLaser.Position = UDim2.new(0.5, -34, 0, laserY)

		if glitchTimer > 0 then
			glitchTimer -= dt
			local jx = math.random(-3, 3)
			ghostRed.Position = UDim2.new(0.5, -29 + jx, 0.5, -27)
			ghostCyan.Position = UDim2.new(0.5, -25 - jx, 0.5, -27)
			mainLogo.Position = UDim2.new(0.5, -27 + math.random(-1, 1), 0.5, -27)
		else
			ghostRed.Position = UDim2.new(0.5, -28, 0.5, -27)
			ghostCyan.Position = UDim2.new(0.5, -26, 0.5, -27)
			mainLogo.Position = UDim2.new(0.5, -27, 0.5, -27)
		end

		if statusText.Text == "BOOTING..." then
			statusDot.BackgroundTransparency = (math.sin(bootClock * 10) > 0) and 0 or 0.6
		else
			statusDot.BackgroundTransparency = 0
		end
	end)

	-- Animate window open (first boot) + CRT power flash line
	task.spawn(function()
		if not isReplay then
			TweenService:Create(MainFrame, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(FULL_WIDTH, FULL_HEIGHT),
			}):Play()
		end

		TweenService:Create(powerFlash, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
		}):Play()
		task.delay(0.24, function()
			if powerFlash and powerFlash.Parent then powerFlash:Destroy() end
		end)

		local hasHttp = pcall(function() return type(game.HttpGet) == "function" end)
		local hasLoadstring = (type(loadstring) == "function")
		local f3xOk = checkF3XStatus(false)
		local clipOk = (type(setclipboard or toclipboard or (Clipboard and Clipboard.set)) == "function")

		local steps = {
			{ pct = 0.08, wait = 0.14, badge = "[ OK ]", bCol = SMILE.SuccessGreen, txt = "MOUNTING SMILEOS 2.1 KERNEL", phase = "KERNEL INIT", hex = "0x7FF4A010  //  KERNEL_OK" },
			{ pct = 0.18, wait = 0.15, badge = "[INFO]", bCol = SMILE.InfoBlue, txt = "UI CONTAINER: " .. string.upper(guiParentName), phase = "DISPLAY MOUNT", hex = "0x7FF4B204  //  GUI_ATTACH" },
			{ pct = 0.30, wait = 0.14, badge = hasHttp and "[ OK ]" or "[WARN]", bCol = hasHttp and SMILE.SuccessGreen or SMILE.AccentGold, txt = "HTTP TRANSPORT (HttpGet): " .. (hasHttp and "READY" or "UNAVAILABLE"), phase = "NET CHECK", hex = "0x7FF4C088  //  NET_BUS" },
			{ pct = 0.42, wait = 0.14, badge = hasLoadstring and "[ OK ]" or "[ERR ]", bCol = hasLoadstring and SMILE.SuccessGreen or SMILE.AccentRed, txt = "LUAU COMPILER (loadstring): " .. (hasLoadstring and "ONLINE" or "MISSING"), phase = "VM VERIFY", hex = "0x7FF4C910  //  VM_READY" },
			{ pct = 0.56, wait = 0.17, badge = "[SCAN]", bCol = SMILE.AccentCyan, txt = "SCANNING BACKPACK & CHARACTER FOR F3X...", phase = "F3X SCAN", hex = "0x7FF4D440  //  SYNCAPI_PROBE" },
			{ pct = 0.66, wait = 0.16, badge = f3xOk and "[PASS]" or "[WARN]", bCol = f3xOk and SMILE.SuccessGreen or SMILE.AccentGold, txt = f3xOk and "BUILDING TOOLS SYNCAPI DETECTED" or "NO F3X TOOL EQUIPPED (STANDBY MODE)", phase = "F3X STATUS", hex = f3xOk and "0x7FF4D800  //  SYNC_OK" or "0x7FF4D800  //  SYNC_WAIT" },
			{ pct = 0.78, wait = 0.14, badge = "[ OK ]", bCol = SMILE.SuccessGreen, txt = string.format("INDEXED %d MACHINE MODULE(S)", #CHARACTERS), phase = "ROSTER LOAD", hex = "0x7FF4E120  //  V1/V2/G/M" },
			{ pct = 0.88, wait = 0.14, badge = "[ OK ]", bCol = SMILE.SuccessGreen, txt = "ANTI-GRIEF BRIDGE: STANDBY HOOK ARMED", phase = "SHIELD HOOK", hex = "0x7FF4E9A0  //  AG_BRIDGE" },
			{ pct = 0.94, wait = 0.12, badge = clipOk and "[ OK ]" or "[INFO]", bCol = clipOk and SMILE.SuccessGreen or SMILE.InfoBlue, txt = "CLIPBOARD API: " .. (clipOk and "AVAILABLE" or "UNAVAILABLE"), phase = "IO SUBSYSTEM", hex = "0x7FF4F104  //  IO_BIND" },
			{ pct = 1.00, wait = 0.22, badge = "[PASS]", bCol = SMILE.SuccessGreen, txt = "ALL SYSTEMS NOMINAL. LAUNCHING UI.", phase = "BOOT COMPLETE", hex = "0x7FF4FFFF  //  READY" },
		}

		for idx, st in ipairs(steps) do
			if not State.alive then return end
			phaseLbl.Text = "PHASE: " .. st.phase
			hexLbl.Text = "ADDR: " .. st.hex
			addPostLine(st.badge, st.bCol, st.txt, st.bCol == SMILE.AccentRed and SMILE.AccentRed or SMILE.TextLight)
			setProgress(st.pct, false)
			glitchTimer = (idx == 5 or idx == 10) and 0.14 or 0.06
			if not State.bootSkipRequested then
				playSfx((idx % 2 == 0) and "bootScan" or "bootTick")
				local waited = 0
				while waited < st.wait and not State.bootSkipRequested and State.alive do
					local step = task.wait(0.03)
					waited += step
				end
			else
				task.wait(0.015)
			end
		end

		if not State.alive then return end
		setProgress(1, true)
		statusText.Text = "ONLINE"
		statusText.TextColor3 = SMILE.SuccessGreen
		statusDot.BackgroundColor3 = SMILE.SuccessGreen
		statusStroke.Color = SMILE.SuccessGreen
		pctLbl.TextColor3 = SMILE.SuccessGreen

		accessBanner.Visible = true
		TweenService:Create(accessBanner, TweenInfo.new(0.14), { BackgroundTransparency = 0.08 }):Play()
		TweenService:Create(accessStroke, TweenInfo.new(0.14), { Transparency = 0 }):Play()
		TweenService:Create(accessLbl, TweenInfo.new(0.14), { TextTransparency = 0 }):Play()

		playBootChime()
		if not State.bootSkipRequested then
			task.wait(0.42)
		else
			task.wait(0.12)
		end

		if not State.alive then return end
		if State.bootRenderConn then
			pcall(function() State.bootRenderConn:Disconnect() end)
			State.bootRenderConn = nil
		end

		-- Fade out splash
		local fadeMain = TweenService:Create(splash, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1,
		})
		for _, d in ipairs(splash:GetDescendants()) do
			if d:IsA("TextLabel") or d:IsA("TextButton") then
				TweenService:Create(d, TweenInfo.new(0.20), { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
			elseif d:IsA("UIStroke") then
				TweenService:Create(d, TweenInfo.new(0.20), { Transparency = 1 }):Play()
			elseif d:IsA("Frame") then
				TweenService:Create(d, TweenInfo.new(0.20), { BackgroundTransparency = 1 }):Play()
			end
		end
		fadeMain.Completed:Connect(function()
			if splash and splash.Parent then splash:Destroy() end
			if State.bootSplash == splash then State.bootSplash = nil end
			State.bootRunning = false
		end)
		fadeMain:Play()

		task.wait(0.26)
		if not State.alive then return end
		State.bootRunning = false
		setStatus("READY", SMILE.TextMutedDark)

		if not isReplay then
			logLine("SmileOS 2.1 Terminal online.", SMILE.SuccessGreen, "OK")
			checkF3XStatus(true)
			logLine("Select a machine and press DEPLOY. [RightShift] hides UI.", SMILE.TextMutedLight, "SYS")
			logLine("Anti-Grief Shield on standby (click LAUNCH SHIELD to load).", SMILE.TextMutedLight, "SYS")
			for _, plr in ipairs(Players:GetPlayers()) do
				registerOwnerPlayer(plr)
			end
		else
			logLine("Boot sequence replay completed.", SMILE.SuccessGreen, "OK")
		end
	end)
end

-- Populate Start Menu
local function addStartMenuItem(labelText, onClick, isDanger)
	local item = Instance.new("TextButton")
	item.Size = UDim2.new(1, 0, 0, 22)
	item.BackgroundColor3 = SMILE.BtnFace
	item.BorderSizePixel = 0
	item.Font = Enum.Font.Code
	item.TextSize = 11
	item.TextColor3 = isDanger and SMILE.AccentRed or SMILE.TextDark
	item.TextXAlignment = Enum.TextXAlignment.Left
	item.Text = "  " .. labelText
	item.AutoButtonColor = false
	item.ZIndex = 32
	item.Parent = UI.StartMenuList

	item.MouseEnter:Connect(function()
		playSfx("hover")
		item.BackgroundColor3 = SMILE.BtnPressedRed
		item.TextColor3 = SMILE.TextLight
	end)
	item.MouseLeave:Connect(function()
		item.BackgroundColor3 = SMILE.BtnFace
		item.TextColor3 = isDanger and SMILE.AccentRed or SMILE.TextDark
	end)
	item.Activated:Connect(function()
		playSfx("click")
		setStartMenuOpen(false)
		onClick()
	end)
end

addStartMenuItem("Anti-Grief Shield", triggerAntiGriefAction)
addStartMenuItem("Replay Boot Screen", function() runBootSequence(true) end)
addStartMenuItem("Randomize Tip", function() cycleTip(false) end)
addStartMenuItem("Re-scan F3X Tool", function() checkF3XStatus(true) end)
addStartMenuItem("Clear Console", clearConsole)
addStartMenuItem("Copy Console Logs", function()
	local txt = getConsoleText()
	if txt ~= "" and copyToClipboard(txt) then
		logLine("Copied " .. #State.logEntries .. " console line(s).", SMILE.SuccessGreen, "OK")
	else
		logLine("Nothing to copy or clipboard unavailable.", SMILE.AccentGold, "WARN")
	end
end)
addStartMenuItem("Toggle SFX", function()
	State.sfxEnabled = not State.sfxEnabled
	updateSfxVisual()
	logLine("Terminal SFX " .. (State.sfxEnabled and "ENABLED." or "MUTED."), SMILE.TextMutedLight, "SYS")
end)
addStartMenuItem("Copy GitHub URL", function()
	if copyToClipboard(REPO_URL) then
		logLine("Copied repo URL to clipboard.", SMILE.SuccessGreen, "OK")
		showToast("SmileOS 2.1", "GitHub URL copied!", REPO_URL, { duration = 3.0 })
	else
		logLine("Repo: " .. REPO_URL, SMILE.InfoBlue, "INFO")
	end
end)
addStartMenuItem("Hide [RightShift]", function() MainFrame.Visible = false end)
addStartMenuItem("Shutdown Terminal", shutdownTerminal, true)

-- Live taskbar clock + blinking CRT block cursor loops
task.spawn(function()
	while State.alive do
		if UI.ClockText and UI.ClockText.Parent then
			UI.ClockText.Text = os.date("%H:%M:%S")
		end
		task.wait(1)
	end
end)

task.spawn(function()
	local blink = true
	while State.alive do
		if UI.LogCursor and UI.LogCursor.Parent then
			UI.LogCursor.Text = blink and "> _" or ">  "
		end
		blink = not blink
		task.wait(0.45)
	end
end)

-- ============================================================================
-- INITIALIZE UI & START BOOT SEQUENCE
-- ============================================================================
selectCharacter(CHARACTERS[1], true)
refreshRigStateUI()
updateSfxVisual()
refreshAntiGriefCardUI()
runBootSequence(false)