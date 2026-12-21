-- ULTRAKILL // SmileOS 2.0 LOADER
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
-- PALETTES: SMILEOS 2.0 CHROME (LOADER) + SHARED THEME (ANTIGRIEF BRIDGE)
-- ============================================================================
local SMILE = {
	-- Classic SmileOS 2.0 light-gray / crimson / CRT-inset palette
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

	InsetDark = Color3.fromRGB(16, 14, 16),
	InsetMid = Color3.fromRGB(28, 24, 26),
	InsetLight = Color3.fromRGB(244, 241, 236),

	TextDark = Color3.fromRGB(24, 22, 22),
	TextMutedDark = Color3.fromRGB(98, 92, 88),
	TextLight = Color3.fromRGB(245, 242, 236),
	TextMutedLight = Color3.fromRGB(152, 142, 140),

	AccentRed = Color3.fromRGB(218, 38, 38),
	AccentGold = Color3.fromRGB(235, 178, 48),
	SuccessGreen = Color3.fromRGB(78, 204, 96),
	InfoBlue = Color3.fromRGB(72, 148, 232),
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
}

-- ============================================================================
-- CHARACTER ROSTER
-- ============================================================================
local CHARACTERS = {
	{
		id = "v1",
		name = "V1",
		code = "MCH-V1",
		subtitle = "SUPREME MACHINE // MODEL V1",
		path = "characters/v1.lua",
		unlocked = true,
		desc = "Blue combat chassis with 8 articulated wings, camera head, and backpack core.",
	},
	{
		id = "v2",
		name = "V2",
		code = "MCH-V2",
		subtitle = "SUPREME MACHINE // MODEL V2",
		path = "characters/v2.lua",
		unlocked = true,
		desc = "Crimson-plated prototype built for durability.",
	},
	{
		id = "gabriel",
		name = "GABRIEL",
		code = "ANG-01",
		subtitle = "JUDGE OF HELL",
		path = "characters/gabriel.lua",
		unlocked = true,
		desc = "The Judge of Hell. High-speed aerial combatant wielding Justice & Splendor, divine teleports, and spears of pure light.",
	},
	{
		id = "minos",
		name = "MINOS PRIME",
		code = "PRM-P1",
		subtitle = "KING OF LUST // PRIME SOUL",
		path = "characters/minos.lua",
		unlocked = true,
		desc = "Translucent Prime Soul with exposed red heart, circulatory veins, hollow face void, prism crown, forearm serpents, and full P-1 moveset.",
	},
}

-- ============================================================================
-- GLOBAL CONTROLLER & CLEANUP HOOKS (matches core.lua env)
-- ============================================================================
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

local function getGuiParent()
	local ok, hui = pcall(function()
		return gethui and gethui()
	end)
	if ok and hui then
		return hui
	end
	local okCore = pcall(function()
		local _ = CoreGui.Name
	end)
	if okCore then
		return CoreGui
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local guiParent = getGuiParent()
local existing = guiParent:FindFirstChild("ULTRAKILL_F3X_TERMINAL")
if existing then
	existing:Destroy()
end

-- ============================================================================
-- LIFECYCLE, SFX ENGINE & UI HELPERS
-- ============================================================================
local terminalAlive = true
local connections = {}
local sfxInstances = {}
local sfxEnabled = true

local function trackConn(conn)
	table.insert(connections, conn)
	return conn
end

local SFX_PRESETS = {
	hover = { id = "rbxasset://sounds/switch.wav", volume = 0.14, pitch = 1.45 },
	click = { id = "rbxasset://sounds/clickfast.wav", volume = 0.32, pitch = 1.05 },
	bootTick = { id = "rbxasset://sounds/switch.wav", volume = 0.22, pitch = 0.92 },
	bootDone = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.35, pitch = 1.0 },
	deploy = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.42, pitch = 1.18 },
	warn = { id = "rbxasset://sounds/uuhhh.mp3", volume = 0.28, pitch = 1.15 },
}

local function playSfx(kind)
	if not terminalAlive or not sfxEnabled then return end
	local preset = SFX_PRESETS[kind]
	if not preset then return end

	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = preset.id
		s.Volume = preset.volume
		s.PlaybackSpeed = preset.pitch
		s.Parent = SoundService
		table.insert(sfxInstances, s)
		SoundService:PlayLocalSound(s)
		task.delay(1.5, function()
			if s and s.Parent then
				s:Destroy()
			end
		end)
	end)
end

local function createBevel(parent, inset, thickness)
	local t = thickness or 2
	local function edge(name, size, pos)
		local f = Instance.new("Frame")
		f.Name = name
		f.BorderSizePixel = 0
		f.Size = size
		f.Position = pos
		f.ZIndex = parent.ZIndex + 2
		f.Parent = parent
		return f
	end

	local top = edge("BevelTop", UDim2.new(1, 0, 0, t), UDim2.fromOffset(0, 0))
	local left = edge("BevelLeft", UDim2.new(0, t, 1, 0), UDim2.fromOffset(0, 0))
	local bottom = edge("BevelBottom", UDim2.new(1, 0, 0, t), UDim2.new(0, 0, 1, -t))
	local right = edge("BevelRight", UDim2.new(0, t, 1, 0), UDim2.new(1, -t, 0, 0))

	local function setPressed(isPressed)
		if isPressed then
			top.BackgroundColor3 = SMILE.BevelDark
			left.BackgroundColor3 = SMILE.BevelDark
			bottom.BackgroundColor3 = SMILE.BevelLight
			right.BackgroundColor3 = SMILE.BevelLight
		else
			top.BackgroundColor3 = SMILE.BevelLight
			left.BackgroundColor3 = SMILE.BevelLight
			bottom.BackgroundColor3 = SMILE.BevelDark
			right.BackgroundColor3 = SMILE.BevelDark
		end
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

local function addOutline(parent, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color or SMILE.BorderOuter
	s.Thickness = thickness or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

-- Subtle non-blocking CRT scanline overlay for dark inset panels
local function addScanlines(parent, size, pos, zIndex, maxLines)
	local holder = Instance.new("Frame")
	holder.Name = "ScanlineOverlay"
	holder.Size = size or UDim2.fromScale(1, 1)
	holder.Position = pos or UDim2.fromOffset(0, 0)
	holder.BackgroundTransparency = 1
	holder.ClipsDescendants = true
	holder.Active = false
	holder.ZIndex = zIndex or (parent.ZIndex + 4)
	holder.Parent = parent

	local count = maxLines or 64
	for i = 0, count - 1 do
		local line = Instance.new("Frame")
		line.Size = UDim2.new(1, 0, 0, 1)
		line.Position = UDim2.fromOffset(0, i * 4)
		line.BackgroundColor3 = Color3.new(0, 0, 0)
		line.BackgroundTransparency = 0.84
		line.BorderSizePixel = 0
		line.Active = false
		line.ZIndex = holder.ZIndex
		line.Parent = holder
	end

	return holder
end

-- Pixel-built SmileOS ":)" face icon so no external asset IDs can break
local function createSmileyIcon(parent, sizePx, pos, bgCol, faceCol)
	local box = Instance.new("Frame")
	box.Size = UDim2.fromOffset(sizePx, sizePx)
	box.Position = pos
	box.BackgroundColor3 = bgCol or SMILE.InsetLight
	box.BorderSizePixel = 0
	box.ZIndex = parent.ZIndex + 2
	box.Parent = parent
	addOutline(box, SMILE.BorderOuter, 1)

	local eyeSize = math.max(2, math.floor(sizePx * 0.14))
	local eyeL = Instance.new("Frame")
	eyeL.Size = UDim2.fromOffset(eyeSize, eyeSize + 1)
	eyeL.Position = UDim2.fromScale(0.27, 0.28)
	eyeL.BackgroundColor3 = faceCol or SMILE.TextDark
	eyeL.BorderSizePixel = 0
	eyeL.ZIndex = box.ZIndex + 1
	eyeL.Parent = box

	local eyeR = Instance.new("Frame")
	eyeR.Size = UDim2.fromOffset(eyeSize, eyeSize + 1)
	eyeR.Position = UDim2.fromScale(0.60, 0.28)
	eyeR.BackgroundColor3 = faceCol or SMILE.TextDark
	eyeR.BorderSizePixel = 0
	eyeR.ZIndex = box.ZIndex + 1
	eyeR.Parent = box

	local mouthMid = Instance.new("Frame")
	mouthMid.Size = UDim2.new(0.42, 0, 0, eyeSize)
	mouthMid.Position = UDim2.fromScale(0.29, 0.66)
	mouthMid.BackgroundColor3 = faceCol or SMILE.TextDark
	mouthMid.BorderSizePixel = 0
	mouthMid.ZIndex = box.ZIndex + 1
	mouthMid.Parent = box

	local mouthL = Instance.new("Frame")
	mouthL.Size = UDim2.fromOffset(eyeSize, eyeSize)
	mouthL.Position = UDim2.fromScale(0.20, 0.58)
	mouthL.BackgroundColor3 = faceCol or SMILE.TextDark
	mouthL.BorderSizePixel = 0
	mouthL.ZIndex = box.ZIndex + 1
	mouthL.Parent = box

	local mouthR = Instance.new("Frame")
	mouthR.Size = UDim2.fromOffset(eyeSize, eyeSize)
	mouthR.Position = UDim2.fromScale(0.68, 0.58)
	mouthR.BackgroundColor3 = faceCol or SMILE.TextDark
	mouthR.BorderSizePixel = 0
	mouthR.ZIndex = box.ZIndex + 1
	mouthR.Parent = box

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
	trackConn(handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragInput = input
			dragStart = input.Position
			startPos = window.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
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
		end
	end))
	trackConn(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input == dragInput or (dragInput and dragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)) then
			local delta = input.Position - dragStart
			local vp = getScreenSize(gui)
			local absW, absH = window.AbsoluteSize.X, window.AbsoluteSize.Y
			local baseX = startPos.X.Scale * vp.X + startPos.X.Offset + delta.X
			local baseY = startPos.Y.Scale * vp.Y + startPos.Y.Offset + delta.Y
			local clampedX = math.clamp(baseX, 0, math.max(0, vp.X - absW))
			local clampedY = math.clamp(baseY, 0, math.max(0, vp.Y - absH))
			window.Position = UDim2.fromOffset(clampedX, clampedY)
		end
	end))
end

-- ============================================================================
-- BUILD MAIN SMILEOS 2.0 WINDOW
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

local FULL_WIDTH, FULL_HEIGHT = 560, 412
local COLLAPSED_HEIGHT = 30

local function computeWindowScale()
	local vp = getScreenSize(ScreenGui)
	local isCompact = UserInputService.TouchEnabled or vp.X < 760 or vp.Y < 540
	local fitScale = math.min((vp.X - 24) / FULL_WIDTH, (vp.Y - 24) / FULL_HEIGHT)
	if isCompact then
		return math.clamp(fitScale, 0.48, 0.80)
	end
	return math.clamp(fitScale, 0.65, 1.0)
end

local initialScale = computeWindowScale()
local initialVp = getScreenSize(ScreenGui)

local MainFrame = Instance.new("Frame")
MainFrame.Name = "TerminalWindow"
MainFrame.Size = UDim2.fromOffset(FULL_WIDTH, 16)
MainFrame.Position = UDim2.fromOffset(
	math.max(0, math.floor((initialVp.X - FULL_WIDTH * initialScale) * 0.5)),
	math.max(0, math.floor((initialVp.Y - FULL_HEIGHT * initialScale) * 0.5))
)
MainFrame.BackgroundColor3 = SMILE.WinFace
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local MainScale = Instance.new("UIScale")
MainScale.Scale = initialScale
MainScale.Parent = MainFrame

createBevel(MainFrame, false, 2)
addOutline(MainFrame, SMILE.BorderOuter, 1)

trackConn(ScreenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	if not terminalAlive or not MainScale or not MainScale.Parent then return end
	MainScale.Scale = computeWindowScale()
	task.defer(function()
		if terminalAlive and MainFrame and MainFrame.Parent then
			clampWindowToScreen(MainFrame, ScreenGui)
		end
	end)
end))

-- Title Bar (XP-style SmileOS 2.0 Crimson Gradient)
local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, -4, 0, 26)
TitleBar.Position = UDim2.fromOffset(2, 2)
TitleBar.BackgroundColor3 = SMILE.HeaderTop
TitleBar.BorderSizePixel = 0
TitleBar.Active = true
TitleBar.ZIndex = 3
TitleBar.Parent = MainFrame

local titleGrad = Instance.new("UIGradient")
titleGrad.Rotation = 90
titleGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(224, 58, 58)),
	ColorSequenceKeypoint.new(0.18, SMILE.HeaderTop),
	ColorSequenceKeypoint.new(1, SMILE.HeaderBot),
})
titleGrad.Parent = TitleBar

createSmileyIcon(TitleBar, 18, UDim2.fromOffset(5, 4), SMILE.InsetLight, SMILE.TextDark)

local TitleText = Instance.new("TextLabel")
TitleText.Size = UDim2.new(1, -110, 1, 0)
TitleText.Position = UDim2.fromOffset(28, 0)
TitleText.BackgroundTransparency = 1
TitleText.Font = Enum.Font.GothamBold
TitleText.TextSize = 13
TitleText.TextColor3 = SMILE.TextLight
TitleText.TextStrokeTransparency = 0.65
TitleText.TextStrokeColor3 = Color3.new(0, 0, 0)
TitleText.TextXAlignment = Enum.TextXAlignment.Left
TitleText.Text = "SmileOS 2.0  -  TERMINAL"
TitleText.ZIndex = 4
TitleText.Parent = TitleBar

-- Classic OS Caption Buttons (_, X)
local function makeCaptionButton(text, posOffset, isClose)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(24, 20)
	btn.Position = UDim2.new(1, posOffset, 0, 3)
	btn.BackgroundColor3 = isClose and Color3.fromRGB(215, 60, 56) or SMILE.BtnFace
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.TextColor3 = isClose and SMILE.TextLight or SMILE.TextDark
	btn.Text = text
	btn.AutoButtonColor = false
	btn.ZIndex = 4
	btn.Parent = TitleBar
	local bev = createBevel(btn, false, 1)
	addOutline(btn, SMILE.BorderOuter, 1)

	btn.MouseButton1Down:Connect(function()
		bev.setPressed(true)
		playSfx("click")
	end)
	btn.MouseButton1Up:Connect(function()
		bev.setPressed(false)
	end)
	btn.MouseLeave:Connect(function()
		bev.setPressed(false)
	end)
	return btn
end

local MinBtn = makeCaptionButton("_", -54, false)
local CloseBtn = makeCaptionButton("X", -27, true)

-- Body Container
local Body = Instance.new("Frame")
Body.Name = "Body"
Body.Size = UDim2.new(1, -8, 1, -60)
Body.Position = UDim2.fromOffset(4, 30)
Body.BackgroundTransparency = 1
Body.ZIndex = 2
Body.Parent = MainFrame

-- ============================================================================
-- BOOT SPLASH OVERLAY (STEPPED RETRO BOOT SEQUENCE)
-- ============================================================================
local BootSplash = Instance.new("Frame")
BootSplash.Name = "BootSplash"
BootSplash.Size = UDim2.new(1, -4, 1, -30)
BootSplash.Position = UDim2.fromOffset(2, 28)
BootSplash.BackgroundColor3 = SMILE.InsetDark
BootSplash.BorderSizePixel = 0
BootSplash.ZIndex = 30
BootSplash.Parent = MainFrame

addScanlines(BootSplash, UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), 33, 98)

local bootLogo = createSmileyIcon(BootSplash, 44, UDim2.new(0.5, -22, 0.28, -22), SMILE.WinFace, SMILE.AccentRed)
bootLogo.ZIndex = 31

local BootTitle = Instance.new("TextLabel")
BootTitle.Size = UDim2.new(1, -40, 0, 26)
BootTitle.Position = UDim2.new(0, 20, 0.48, 0)
BootTitle.BackgroundTransparency = 1
BootTitle.Font = Enum.Font.GothamBold
BootTitle.TextSize = 20
BootTitle.TextColor3 = SMILE.TextLight
BootTitle.Text = "SmileOS 2.0"
BootTitle.ZIndex = 31
BootTitle.Parent = BootSplash

local BootSub = Instance.new("TextLabel")
BootSub.Size = UDim2.new(1, -40, 0, 16)
BootSub.Position = UDim2.new(0, 20, 0.56, 2)
BootSub.BackgroundTransparency = 1
BootSub.Font = Enum.Font.Code
BootSub.TextSize = 11
BootSub.TextColor3 = SMILE.AccentGold
BootSub.Text = "INITIALIZING F3X TERMINAL INTERFACE..."
BootSub.ZIndex = 31
BootSub.Parent = BootSplash

local BootBarTrack = Instance.new("Frame")
BootBarTrack.Size = UDim2.fromOffset(240, 14)
BootBarTrack.Position = UDim2.new(0.5, -120, 0.67, 0)
BootBarTrack.BackgroundColor3 = SMILE.WinFace
BootBarTrack.BorderSizePixel = 0
BootBarTrack.ZIndex = 31
BootBarTrack.Parent = BootSplash
createBevel(BootBarTrack, true, 2)

local BootBarFill = Instance.new("Frame")
BootBarFill.Size = UDim2.new(0, 0, 1, -4)
BootBarFill.Position = UDim2.fromOffset(2, 2)
BootBarFill.BackgroundColor3 = SMILE.AccentRed
BootBarFill.BorderSizePixel = 0
BootBarFill.ZIndex = 32
BootBarFill.Parent = BootBarTrack

-- ============================================================================
-- LEFT SIDEBAR: MACHINES + REDESIGNED ANTI-GRIEF MODULE CARD
-- ============================================================================
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 174, 1, -8)
Sidebar.Position = UDim2.fromOffset(4, 4)
Sidebar.BackgroundColor3 = SMILE.WinFaceAlt
Sidebar.BorderSizePixel = 0
Sidebar.ZIndex = 3
Sidebar.Parent = Body
createBevel(Sidebar, true, 2)

local SideBanner = Instance.new("Frame")
SideBanner.Size = UDim2.new(1, -8, 0, 24)
SideBanner.Position = UDim2.fromOffset(4, 4)
SideBanner.BackgroundColor3 = SMILE.HeaderBot
SideBanner.BorderSizePixel = 0
SideBanner.ZIndex = 4
SideBanner.Parent = Sidebar
createBevel(SideBanner, false, 1)

local SideHeader = Instance.new("TextLabel")
SideHeader.Size = UDim2.new(1, -10, 1, 0)
SideHeader.Position = UDim2.fromOffset(6, 0)
SideHeader.BackgroundTransparency = 1
SideHeader.Font = Enum.Font.GothamBold
SideHeader.TextSize = 12
SideHeader.TextColor3 = SMILE.TextLight
SideHeader.TextXAlignment = Enum.TextXAlignment.Left
SideHeader.Text = "MACHINES"
SideHeader.ZIndex = 5
SideHeader.Parent = SideBanner

local unlockedCount = 0
for _, c in ipairs(CHARACTERS) do
	if c.unlocked then
		unlockedCount += 1
	end
end

local SideCountLbl = Instance.new("TextLabel")
SideCountLbl.Size = UDim2.new(1, -8, 1, 0)
SideCountLbl.BackgroundTransparency = 1
SideCountLbl.Font = Enum.Font.Code
SideCountLbl.TextSize = 11
SideCountLbl.TextColor3 = SMILE.AccentGold
SideCountLbl.TextXAlignment = Enum.TextXAlignment.Right
SideCountLbl.Text = string.format("%d/%d RDY", unlockedCount, #CHARACTERS)
SideCountLbl.ZIndex = 5
SideCountLbl.Parent = SideBanner

local SideList = Instance.new("ScrollingFrame")
SideList.Size = UDim2.new(1, -10, 1, -124)
SideList.Position = UDim2.fromOffset(5, 32)
SideList.BackgroundTransparency = 1
SideList.BorderSizePixel = 0
SideList.ScrollBarThickness = 4
SideList.ScrollBarImageColor3 = SMILE.BevelDark
SideList.CanvasSize = UDim2.new(0, 0, 0, 0)
SideList.AutomaticCanvasSize = Enum.AutomaticSize.Y
SideList.ZIndex = 4
SideList.Parent = Sidebar

local SideLayout = Instance.new("UIListLayout")
SideLayout.Padding = UDim.new(0, 5)
SideLayout.Parent = SideList

local SideSep = Instance.new("Frame")
SideSep.Size = UDim2.new(1, -12, 0, 2)
SideSep.Position = UDim2.new(0, 6, 1, -88)
SideSep.BackgroundColor3 = SMILE.BevelDark
SideSep.BorderSizePixel = 0
SideSep.ZIndex = 4
SideSep.Parent = Sidebar

local SideSepLight = Instance.new("Frame")
SideSepLight.Size = UDim2.new(1, 0, 0, 1)
SideSepLight.Position = UDim2.fromOffset(0, 1)
SideSepLight.BackgroundColor3 = SMILE.BevelLight
SideSepLight.BorderSizePixel = 0
SideSepLight.ZIndex = 4
SideSepLight.Parent = SideSep

-- Redesigned Anti-Grief CRT Module Card
local AntiGriefCard = Instance.new("Frame")
AntiGriefCard.Name = "AntiGriefModuleCard"
AntiGriefCard.Size = UDim2.new(1, -10, 0, 77)
AntiGriefCard.Position = UDim2.new(0, 5, 1, -82)
AntiGriefCard.BackgroundColor3 = SMILE.InsetDark
AntiGriefCard.BorderSizePixel = 0
AntiGriefCard.ClipsDescendants = true
AntiGriefCard.ZIndex = 4
AntiGriefCard.Parent = Sidebar
createBevel(AntiGriefCard, true, 2)
addScanlines(AntiGriefCard, UDim2.new(1, -4, 1, -22), UDim2.fromOffset(2, 20), 5, 16)

local AgCardHeader = Instance.new("Frame")
AgCardHeader.Size = UDim2.new(1, -4, 0, 18)
AgCardHeader.Position = UDim2.fromOffset(2, 2)
AgCardHeader.BackgroundColor3 = SMILE.HeaderInactive
AgCardHeader.BorderSizePixel = 0
AgCardHeader.ZIndex = 5
AgCardHeader.Parent = AntiGriefCard

local AgHeaderTitle = Instance.new("TextLabel")
AgHeaderTitle.Size = UDim2.new(1, -44, 1, 0)
AgHeaderTitle.Position = UDim2.fromOffset(6, 0)
AgHeaderTitle.BackgroundTransparency = 1
AgHeaderTitle.Font = Enum.Font.GothamBold
AgHeaderTitle.TextSize = 10
AgHeaderTitle.TextColor3 = SMILE.TextLight
AgHeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
AgHeaderTitle.Text = "ANTI-GRIEF"
AgHeaderTitle.ZIndex = 6
AgHeaderTitle.Parent = AgCardHeader

local AgStateBadge = Instance.new("TextLabel")
AgStateBadge.Size = UDim2.fromOffset(34, 12)
AgStateBadge.Position = UDim2.new(1, -37, 0.5, -6)
AgStateBadge.BackgroundColor3 = SMILE.InsetDark
AgStateBadge.BorderSizePixel = 0
AgStateBadge.Font = Enum.Font.Code
AgStateBadge.TextSize = 9
AgStateBadge.TextColor3 = SMILE.TextMutedLight
AgStateBadge.Text = "OFF"
AgStateBadge.ZIndex = 6
AgStateBadge.Parent = AgCardHeader
local agBadgeStroke = addOutline(AgStateBadge, SMILE.BevelDark, 1)

local AgStatusText = Instance.new("TextLabel")
AgStatusText.Size = UDim2.new(1, -12, 0, 14)
AgStatusText.Position = UDim2.fromOffset(6, 23)
AgStatusText.BackgroundTransparency = 1
AgStatusText.Font = Enum.Font.Code
AgStatusText.TextSize = 10
AgStatusText.TextColor3 = SMILE.TextMutedLight
AgStatusText.TextXAlignment = Enum.TextXAlignment.Left
AgStatusText.TextTruncate = Enum.TextTruncate.AtEnd
AgStatusText.Text = "STATE: UNLOADED"
AgStatusText.ZIndex = 6
AgStatusText.Parent = AntiGriefCard

local AntiGriefBtn = Instance.new("TextButton")
AntiGriefBtn.Name = "AntiGriefOption"
AntiGriefBtn.Size = UDim2.new(1, -12, 0, 28)
AntiGriefBtn.Position = UDim2.new(0, 6, 1, -34)
AntiGriefBtn.BackgroundColor3 = SMILE.BtnFace
AntiGriefBtn.BorderSizePixel = 0
AntiGriefBtn.Text = ""
AntiGriefBtn.AutoButtonColor = false
AntiGriefBtn.ZIndex = 6
AntiGriefBtn.Parent = AntiGriefCard
local agBtnBevel = createBevel(AntiGriefBtn, false, 2)
addOutline(AntiGriefBtn, SMILE.BorderOuter, 1)

local agDot = Instance.new("Frame")
agDot.Size = UDim2.fromOffset(7, 7)
agDot.Position = UDim2.new(0, 8, 0.5, -3)
agDot.BackgroundColor3 = SMILE.BevelDark
agDot.BorderSizePixel = 0
agDot.ZIndex = 8
agDot.Parent = AntiGriefBtn
addOutline(agDot, SMILE.BorderOuter, 1)

local AgBtnLabel = Instance.new("TextLabel")
AgBtnLabel.Size = UDim2.new(1, -22, 1, 0)
AgBtnLabel.Position = UDim2.fromOffset(18, 0)
AgBtnLabel.BackgroundTransparency = 1
AgBtnLabel.Font = Enum.Font.GothamBold
AgBtnLabel.TextSize = 11
AgBtnLabel.TextColor3 = SMILE.TextDark
AgBtnLabel.TextXAlignment = Enum.TextXAlignment.Center
AgBtnLabel.Text = "LAUNCH SHIELD"
AgBtnLabel.ZIndex = 8
AgBtnLabel.Parent = AntiGriefBtn

-- ============================================================================
-- RIGHT WORKSPACE: MACHINE INSPECTOR + CONSOLE + TIP OF THE DAY
-- ============================================================================
local RightArea = Instance.new("Frame")
RightArea.Size = UDim2.new(1, -186, 1, -8)
RightArea.Position = UDim2.fromOffset(182, 4)
RightArea.BackgroundTransparency = 1
RightArea.ZIndex = 3
RightArea.Parent = Body

-- Machine Info Card (Sub-panel with crimson SmileOS header strip)
local InfoWindow = Instance.new("Frame")
InfoWindow.Size = UDim2.new(1, 0, 0, 146)
InfoWindow.BackgroundColor3 = SMILE.InsetDark
InfoWindow.BorderSizePixel = 0
InfoWindow.ZIndex = 4
InfoWindow.Parent = RightArea
createBevel(InfoWindow, true, 2)
addScanlines(InfoWindow, UDim2.new(1, -4, 1, -26), UDim2.fromOffset(2, 24), 4, 30)

local InfoHeader = Instance.new("Frame")
InfoHeader.Size = UDim2.new(1, -4, 0, 22)
InfoHeader.Position = UDim2.fromOffset(2, 2)
InfoHeader.BackgroundColor3 = SMILE.HeaderTop
InfoHeader.BorderSizePixel = 0
InfoHeader.ZIndex = 5
InfoHeader.Parent = InfoWindow

local infoGrad = Instance.new("UIGradient")
infoGrad.Rotation = 90
infoGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, SMILE.HeaderTop),
	ColorSequenceKeypoint.new(1, SMILE.HeaderBot),
})
infoGrad.Parent = InfoHeader

local SelectedTitle = Instance.new("TextLabel")
SelectedTitle.Size = UDim2.new(1, -86, 1, 0)
SelectedTitle.Position = UDim2.fromOffset(8, 0)
SelectedTitle.BackgroundTransparency = 1
SelectedTitle.Font = Enum.Font.GothamBold
SelectedTitle.TextSize = 13
SelectedTitle.TextColor3 = SMILE.TextLight
SelectedTitle.TextXAlignment = Enum.TextXAlignment.Left
SelectedTitle.Text = "V1"
SelectedTitle.ZIndex = 6
SelectedTitle.Parent = InfoHeader

local CodeBadge = Instance.new("TextLabel")
CodeBadge.Size = UDim2.fromOffset(66, 16)
CodeBadge.Position = UDim2.new(1, -70, 0, 3)
CodeBadge.BackgroundColor3 = SMILE.InsetDark
CodeBadge.BorderSizePixel = 0
CodeBadge.Font = Enum.Font.Code
CodeBadge.TextSize = 10
CodeBadge.TextColor3 = SMILE.AccentGold
CodeBadge.Text = "MCH-V1"
CodeBadge.ZIndex = 6
CodeBadge.Parent = InfoHeader

local SelectedSub = Instance.new("TextLabel")
SelectedSub.Size = UDim2.new(1, -16, 0, 16)
SelectedSub.Position = UDim2.fromOffset(8, 28)
SelectedSub.BackgroundTransparency = 1
SelectedSub.Font = Enum.Font.Code
SelectedSub.TextSize = 11
SelectedSub.TextColor3 = SMILE.AccentGold
SelectedSub.TextXAlignment = Enum.TextXAlignment.Left
SelectedSub.Text = "SUPREME MACHINE // MODEL V1"
SelectedSub.ZIndex = 5
SelectedSub.Parent = InfoWindow

local SelectedDesc = Instance.new("TextLabel")
SelectedDesc.Size = UDim2.new(1, -16, 0, 46)
SelectedDesc.Position = UDim2.fromOffset(8, 46)
SelectedDesc.BackgroundTransparency = 1
SelectedDesc.Font = Enum.Font.Code
SelectedDesc.TextSize = 11
SelectedDesc.TextColor3 = SMILE.TextLight
SelectedDesc.TextXAlignment = Enum.TextXAlignment.Left
SelectedDesc.TextYAlignment = Enum.TextYAlignment.Top
SelectedDesc.TextWrapped = true
SelectedDesc.Text = ""
SelectedDesc.ZIndex = 5
SelectedDesc.Parent = InfoWindow

-- Scanline flash overlay for smooth selection feedback
local SelectFlash = Instance.new("Frame")
SelectFlash.Size = UDim2.new(1, -4, 1, -26)
SelectFlash.Position = UDim2.fromOffset(2, 24)
SelectFlash.BackgroundColor3 = SMILE.AccentRed
SelectFlash.BackgroundTransparency = 1
SelectFlash.BorderSizePixel = 0
SelectFlash.ZIndex = 7
SelectFlash.Parent = InfoWindow

-- Action Row inside InfoWindow
local ActionRow = Instance.new("Frame")
ActionRow.Size = UDim2.new(1, -16, 0, 32)
ActionRow.Position = UDim2.new(0, 8, 1, -40)
ActionRow.BackgroundTransparency = 1
ActionRow.ZIndex = 6
ActionRow.Parent = InfoWindow

local function makeSmileActionButton(parent, text, size, pos, isPrimary, accentTextColor)
	local baseCol = isPrimary and SMILE.BtnPressedRed or SMILE.BtnFace
	local hoverCol = isPrimary and Color3.fromRGB(205, 40, 40) or SMILE.BtnHover
	local txtCol = isPrimary and SMILE.TextLight or (accentTextColor or SMILE.TextDark)
	local disabledCol = SMILE.BtnLocked
	local disabledTxt = SMILE.TextMutedDark

	local btn = Instance.new("TextButton")
	btn.Size = size
	btn.Position = pos
	btn.BackgroundColor3 = baseCol
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.ZIndex = 6
	btn.Parent = parent

	local bev = createBevel(btn, false, 2)
	addOutline(btn, SMILE.BorderOuter, 1)

	local textLabelPos = UDim2.fromOffset(0, 0)
	local inner = Instance.new("TextLabel")
	inner.Size = UDim2.fromScale(1, 1)
	inner.Position = textLabelPos
	inner.BackgroundTransparency = 1
	inner.Font = Enum.Font.GothamBold
	inner.TextSize = 12
	inner.TextColor3 = txtCol
	inner.Text = text
	inner.ZIndex = 8
	inner.Parent = btn

	local isEnabled = true

	btn.MouseEnter:Connect(function()
		if not isEnabled then return end
		playSfx("hover")
		TweenService:Create(btn, TweenInfo.new(0.1), { BackgroundColor3 = hoverCol }):Play()
	end)
	btn.MouseLeave:Connect(function()
		bev.setPressed(false)
		inner.Position = textLabelPos
		TweenService:Create(btn, TweenInfo.new(0.1), { BackgroundColor3 = isEnabled and baseCol or disabledCol }):Play()
	end)
	btn.MouseButton1Down:Connect(function()
		if not isEnabled then return end
		bev.setPressed(true)
		inner.Position = UDim2.fromOffset(1, 1)
		playSfx("click")
	end)
	btn.MouseButton1Up:Connect(function()
		bev.setPressed(false)
		inner.Position = textLabelPos
	end)

	return {
		btn = btn,
		setEnabled = function(enabled)
			isEnabled = enabled
			btn.Active = enabled
			btn.BackgroundColor3 = enabled and baseCol or disabledCol
			inner.TextColor3 = enabled and txtCol or disabledTxt
			if not enabled then
				bev.setPressed(false)
				inner.Position = textLabelPos
			end
		end,
	}
end

local DeployAction = makeSmileActionButton(ActionRow, "DEPLOY", UDim2.new(0.40, -4, 1, 0), UDim2.fromScale(0, 0), true)
local RebuildAction = makeSmileActionButton(ActionRow, "REBUILD", UDim2.new(0.32, -4, 1, 0), UDim2.new(0.40, 2, 0, 0), false)
local UnloadAction = makeSmileActionButton(ActionRow, "UNLOAD", UDim2.new(0.28, 0, 1, 0), UDim2.new(0.72, 4, 0, 0), false, SMILE.TextMutedDark)

local DeployBtn = DeployAction.btn
local RebuildBtn = RebuildAction.btn
local UnloadBtn = UnloadAction.btn

-- Terminal Output Box (Inset OS Log Well)
local LogHeaderBar = Instance.new("Frame")
LogHeaderBar.Size = UDim2.new(1, 0, 0, 18)
LogHeaderBar.Position = UDim2.fromOffset(0, 152)
LogHeaderBar.BackgroundColor3 = SMILE.WinFaceAlt
LogHeaderBar.BorderSizePixel = 0
LogHeaderBar.ZIndex = 4
LogHeaderBar.Parent = RightArea
createBevel(LogHeaderBar, false, 1)

local LogHeader = Instance.new("TextLabel")
LogHeader.Size = UDim2.new(0.6, -10, 1, 0)
LogHeader.Position = UDim2.fromOffset(6, 0)
LogHeader.BackgroundTransparency = 1
LogHeader.Font = Enum.Font.GothamBold
LogHeader.TextSize = 10
LogHeader.TextColor3 = SMILE.TextDark
LogHeader.TextXAlignment = Enum.TextXAlignment.Left
LogHeader.Text = "SYSTEM OUTPUT"
LogHeader.ZIndex = 5
LogHeader.Parent = LogHeaderBar

local F3XHeaderBadge = Instance.new("TextLabel")
F3XHeaderBadge.Size = UDim2.new(0.4, -6, 1, 0)
F3XHeaderBadge.Position = UDim2.new(0.6, 0, 0, 0)
F3XHeaderBadge.BackgroundTransparency = 1
F3XHeaderBadge.Font = Enum.Font.Code
F3XHeaderBadge.TextSize = 10
F3XHeaderBadge.TextColor3 = SMILE.TextMutedDark
F3XHeaderBadge.TextXAlignment = Enum.TextXAlignment.Right
F3XHeaderBadge.Text = "F3X: SCANNING"
F3XHeaderBadge.ZIndex = 5
F3XHeaderBadge.Parent = LogHeaderBar

local LogBox = Instance.new("ScrollingFrame")
LogBox.Size = UDim2.new(1, 0, 1, -228)
LogBox.Position = UDim2.fromOffset(0, 171)
LogBox.BackgroundColor3 = SMILE.InsetDark
LogBox.BorderSizePixel = 0
LogBox.ScrollBarThickness = 4
LogBox.ScrollBarImageColor3 = SMILE.WinFace
LogBox.CanvasSize = UDim2.new(0, 0, 0, 0)
LogBox.AutomaticCanvasSize = Enum.AutomaticSize.Y
LogBox.ZIndex = 4
LogBox.Parent = RightArea
createBevel(LogBox, true, 2)

-- Non-blocking CRT scanline overlay anchored over LogBox
addScanlines(RightArea, UDim2.new(1, -4, 1, -232), UDim2.fromOffset(2, 173), 6, 36)

local LogLayout = Instance.new("UIListLayout")
LogLayout.Padding = UDim.new(0, 2)
LogLayout.SortOrder = Enum.SortOrder.LayoutOrder
LogLayout.Parent = LogBox

local LogPad = Instance.new("UIPadding")
LogPad.PaddingTop = UDim.new(0, 5)
LogPad.PaddingBottom = UDim.new(0, 5)
LogPad.PaddingLeft = UDim.new(0, 7)
LogPad.PaddingRight = UDim.new(0, 7)
LogPad.Parent = LogBox

-- Blinking terminal cursor always pinned at the bottom of SYSTEM OUTPUT
local LogCursor = Instance.new("TextLabel")
LogCursor.Name = "TerminalCursor"
LogCursor.LayoutOrder = 999999
LogCursor.Size = UDim2.new(1, 0, 0, 13)
LogCursor.BackgroundTransparency = 1
LogCursor.Font = Enum.Font.Code
LogCursor.TextSize = 11
LogCursor.TextColor3 = SMILE.SuccessGreen
LogCursor.TextXAlignment = Enum.TextXAlignment.Left
LogCursor.Text = "> _"
LogCursor.ZIndex = 5
LogCursor.Parent = LogBox

-- Signature SmileOS 2.0 "Tip of the Day" Inset Box
local TipPanel = Instance.new("Frame")
TipPanel.Size = UDim2.new(1, 0, 0, 52)
TipPanel.Position = UDim2.new(0, 0, 1, -52)
TipPanel.BackgroundColor3 = SMILE.InsetLight
TipPanel.BorderSizePixel = 0
TipPanel.ZIndex = 4
TipPanel.Parent = RightArea
createBevel(TipPanel, true, 2)

local TipMiniHeader = Instance.new("Frame")
TipMiniHeader.Size = UDim2.new(1, -4, 0, 16)
TipMiniHeader.Position = UDim2.fromOffset(2, 2)
TipMiniHeader.BackgroundColor3 = SMILE.HeaderBot
TipMiniHeader.BorderSizePixel = 0
TipMiniHeader.ZIndex = 5
TipMiniHeader.Parent = TipPanel

local TipBadge = Instance.new("TextLabel")
TipBadge.Size = UDim2.fromOffset(14, 12)
TipBadge.Position = UDim2.fromOffset(3, 2)
TipBadge.BackgroundColor3 = SMILE.AccentGold
TipBadge.BorderSizePixel = 0
TipBadge.Font = Enum.Font.GothamBold
TipBadge.TextSize = 10
TipBadge.TextColor3 = SMILE.TextDark
TipBadge.Text = "!"
TipBadge.ZIndex = 6
TipBadge.Parent = TipMiniHeader

local TipTitle = Instance.new("TextLabel")
TipTitle.Size = UDim2.new(1, -24, 1, 0)
TipTitle.Position = UDim2.fromOffset(21, 0)
TipTitle.BackgroundTransparency = 1
TipTitle.Font = Enum.Font.GothamBold
TipTitle.TextSize = 10
TipTitle.TextColor3 = SMILE.TextLight
TipTitle.TextXAlignment = Enum.TextXAlignment.Left
TipTitle.Text = "TIP OF THE DAY"
TipTitle.ZIndex = 6
TipTitle.Parent = TipMiniHeader

local TipBar = Instance.new("TextLabel")
TipBar.Size = UDim2.new(1, -14, 1, -22)
TipBar.Position = UDim2.fromOffset(7, 20)
TipBar.BackgroundTransparency = 1
TipBar.Font = Enum.Font.Code
TipBar.TextSize = 11
TipBar.TextColor3 = SMILE.TextDark
TipBar.TextXAlignment = Enum.TextXAlignment.Left
TipBar.TextYAlignment = Enum.TextYAlignment.Center
TipBar.TextWrapped = true
TipBar.Text = TIPS[math.random(1, #TIPS)]
TipBar.ZIndex = 5
TipBar.Parent = TipPanel

-- ============================================================================
-- BOTTOM SMILEOS 2.0 TASKBAR & START MENU
-- ============================================================================
local Taskbar = Instance.new("Frame")
Taskbar.Name = "Taskbar"
Taskbar.Size = UDim2.new(1, -4, 0, 26)
Taskbar.Position = UDim2.new(0, 2, 1, -28)
Taskbar.BackgroundColor3 = SMILE.TaskbarBg
Taskbar.BorderSizePixel = 0
Taskbar.ZIndex = 5
Taskbar.Parent = MainFrame
createBevel(Taskbar, false, 1)

local StartBtn = Instance.new("TextButton")
StartBtn.Size = UDim2.fromOffset(96, 20)
StartBtn.Position = UDim2.fromOffset(3, 3)
StartBtn.BackgroundColor3 = SMILE.BtnPressedRed
StartBtn.BorderSizePixel = 0
StartBtn.Text = ""
StartBtn.AutoButtonColor = false
StartBtn.ZIndex = 6
StartBtn.Parent = Taskbar
local startBevel = createBevel(StartBtn, false, 1)
addOutline(StartBtn, SMILE.BorderOuter, 1)

createSmileyIcon(StartBtn, 14, UDim2.fromOffset(4, 3), SMILE.InsetLight, SMILE.TextDark)

local StartLabel = Instance.new("TextLabel")
StartLabel.Size = UDim2.new(1, -22, 1, 0)
StartLabel.Position = UDim2.fromOffset(22, 0)
StartLabel.BackgroundTransparency = 1
StartLabel.Font = Enum.Font.GothamBold
StartLabel.TextSize = 11
StartLabel.TextColor3 = SMILE.TextLight
StartLabel.TextXAlignment = Enum.TextXAlignment.Left
StartLabel.Text = "SmileOS"
StartLabel.ZIndex = 7
StartLabel.Parent = StartBtn

local TaskTermPill = Instance.new("Frame")
TaskTermPill.Size = UDim2.fromOffset(118, 20)
TaskTermPill.Position = UDim2.fromOffset(104, 3)
TaskTermPill.BackgroundColor3 = SMILE.WinFaceAlt
TaskTermPill.BorderSizePixel = 0
TaskTermPill.ZIndex = 6
TaskTermPill.Parent = Taskbar
createBevel(TaskTermPill, true, 1)

local TaskTermLabel = Instance.new("TextLabel")
TaskTermLabel.Size = UDim2.new(1, -10, 1, 0)
TaskTermLabel.Position = UDim2.fromOffset(6, 0)
TaskTermLabel.BackgroundTransparency = 1
TaskTermLabel.Font = Enum.Font.Code
TaskTermLabel.TextSize = 11
TaskTermLabel.TextColor3 = SMILE.TextDark
TaskTermLabel.TextXAlignment = Enum.TextXAlignment.Left
TaskTermLabel.Text = "TERMINAL.EXE"
TaskTermLabel.ZIndex = 7
TaskTermLabel.Parent = TaskTermPill

local TaskStatusLabel = Instance.new("TextLabel")
TaskStatusLabel.Size = UDim2.new(1, -366, 0, 20)
TaskStatusLabel.Position = UDim2.fromOffset(228, 3)
TaskStatusLabel.BackgroundTransparency = 1
TaskStatusLabel.Font = Enum.Font.Code
TaskStatusLabel.TextSize = 10
TaskStatusLabel.TextColor3 = SMILE.TextMutedDark
TaskStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
TaskStatusLabel.TextTruncate = Enum.TextTruncate.AtEnd
TaskStatusLabel.Text = "READY [RSHIFT]"
TaskStatusLabel.ZIndex = 6
TaskStatusLabel.Parent = Taskbar

local SfxBtn = Instance.new("TextButton")
SfxBtn.Name = "SfxToggleBtn"
SfxBtn.Size = UDim2.fromOffset(58, 20)
SfxBtn.Position = UDim2.new(1, -131, 0, 3)
SfxBtn.BackgroundColor3 = SMILE.BtnFace
SfxBtn.BorderSizePixel = 0
SfxBtn.Font = Enum.Font.Code
SfxBtn.TextSize = 10
SfxBtn.TextColor3 = SMILE.TextDark
SfxBtn.Text = "SFX:ON"
SfxBtn.AutoButtonColor = false
SfxBtn.ZIndex = 6
SfxBtn.Parent = Taskbar
local sfxBev = createBevel(SfxBtn, false, 1)
addOutline(SfxBtn, SMILE.BevelMid, 1)

local ClockTray = Instance.new("Frame")
ClockTray.Size = UDim2.fromOffset(66, 20)
ClockTray.Position = UDim2.new(1, -69, 0, 3)
ClockTray.BackgroundColor3 = SMILE.WinFaceAlt
ClockTray.BorderSizePixel = 0
ClockTray.ZIndex = 6
ClockTray.Parent = Taskbar
createBevel(ClockTray, true, 1)

local ClockText = Instance.new("TextLabel")
ClockText.Size = UDim2.fromScale(1, 1)
ClockText.BackgroundTransparency = 1
ClockText.Font = Enum.Font.Code
ClockText.TextSize = 11
ClockText.TextColor3 = SMILE.TextDark
ClockText.Text = os.date("%H:%M")
ClockText.ZIndex = 7
ClockText.Parent = ClockTray

-- Classic SmileOS 2.0 Start Menu Popup (anchored inside MainFrame above StartBtn)
local StartMenu = Instance.new("Frame")
StartMenu.Name = "StartMenu"
StartMenu.Size = UDim2.fromOffset(186, 198)
StartMenu.Position = UDim2.new(0, 4, 1, -228)
StartMenu.BackgroundColor3 = SMILE.WinFace
StartMenu.BorderSizePixel = 0
StartMenu.Visible = false
StartMenu.Active = true
StartMenu.ZIndex = 24
StartMenu.Parent = MainFrame
createBevel(StartMenu, false, 2)
addOutline(StartMenu, SMILE.BorderOuter, 1)

local StartMenuStrip = Instance.new("Frame")
StartMenuStrip.Size = UDim2.new(0, 22, 1, -4)
StartMenuStrip.Position = UDim2.fromOffset(2, 2)
StartMenuStrip.BackgroundColor3 = SMILE.HeaderBot
StartMenuStrip.BorderSizePixel = 0
StartMenuStrip.ZIndex = 25
StartMenuStrip.Parent = StartMenu

local stripGrad = Instance.new("UIGradient")
stripGrad.Rotation = 90
stripGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, SMILE.HeaderTop),
	ColorSequenceKeypoint.new(1, SMILE.InsetDark),
})
stripGrad.Parent = StartMenuStrip

local StartMenuBrand = Instance.new("TextLabel")
StartMenuBrand.Size = UDim2.fromOffset(160, 22)
StartMenuBrand.Position = UDim2.new(0.5, -80, 0.5, -11)
StartMenuBrand.Rotation = -90
StartMenuBrand.BackgroundTransparency = 1
StartMenuBrand.Font = Enum.Font.GothamBold
StartMenuBrand.TextSize = 11
StartMenuBrand.TextColor3 = SMILE.TextLight
StartMenuBrand.Text = "SmileOS 2.0"
StartMenuBrand.ZIndex = 26
StartMenuBrand.Parent = StartMenuStrip

local StartMenuList = Instance.new("Frame")
StartMenuList.Size = UDim2.new(1, -28, 1, -8)
StartMenuList.Position = UDim2.fromOffset(26, 4)
StartMenuList.BackgroundTransparency = 1
StartMenuList.ZIndex = 25
StartMenuList.Parent = StartMenu

local StartMenuLayout = Instance.new("UIListLayout")
StartMenuLayout.Padding = UDim.new(0, 2)
StartMenuLayout.Parent = StartMenuList

local startMenuOpen = false
local function setStartMenuOpen(open)
	startMenuOpen = open
	StartMenu.Visible = open
	startBevel.setPressed(open)
end

-- ============================================================================
-- TERMINAL LOGGING, F3X DIAGNOSTICS & WINDOW CONTROLS
-- ============================================================================
local logOrder = 0

local function setStatus(text, color)
	if TaskStatusLabel and TaskStatusLabel.Parent then
		TaskStatusLabel.Text = tostring(text) .. " [RSHIFT]"
		TaskStatusLabel.TextColor3 = color or SMILE.TextMutedDark
	end
end

local function logLine(msg, color)
	if not LogBox or not LogBox.Parent then return end
	logOrder += 1
	local lbl = Instance.new("TextLabel")
	lbl.LayoutOrder = logOrder
	lbl.Size = UDim2.new(1, 0, 0, 0)
	lbl.AutomaticSize = Enum.AutomaticSize.Y
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.Code
	lbl.TextSize = 11
	lbl.TextColor3 = color or SMILE.TextLight
	lbl.TextTransparency = 1
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextWrapped = true
	lbl.Text = "> " .. tostring(msg)
	lbl.ZIndex = 5
	lbl.Parent = LogBox

	TweenService:Create(lbl, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		TextTransparency = 0,
	}):Play()

	task.defer(function()
		if LogBox and LogBox.Parent then
			LogBox.CanvasPosition = Vector2.new(0, LogBox.AbsoluteCanvasSize.Y)
		end
	end)
end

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
		F3XHeaderBadge.Text = "F3X: OK (" .. string.upper(location) .. ")"
		F3XHeaderBadge.TextColor3 = Color3.fromRGB(28, 128, 44)
		if verbose then
			logLine("F3X SyncAPI detected in " .. location .. " (" .. tool.Name .. ").", SMILE.SuccessGreen)
		end
		return true
	else
		F3XHeaderBadge.Text = "F3X: NOT FOUND"
		F3XHeaderBadge.TextColor3 = SMILE.AccentRed
		if verbose then
			logLine("WARNING: Building Tools (SyncAPI) not found in Backpack or Character.", SMILE.AccentGold)
		end
		return false
	end
end

local function updateSfxVisual()
	SfxBtn.Text = sfxEnabled and "SFX:ON" or "SFX:OFF"
	SfxBtn.TextColor3 = sfxEnabled and SMILE.TextDark or SMILE.TextMutedDark
	sfxBev.setPressed(not sfxEnabled)
end

SfxBtn.MouseButton1Down:Connect(function()
	sfxBev.setPressed(true)
end)
SfxBtn.MouseButton1Up:Connect(function()
	sfxBev.setPressed(not sfxEnabled)
end)
SfxBtn.Activated:Connect(function()
	sfxEnabled = not sfxEnabled
	updateSfxVisual()
	if sfxEnabled then
		playSfx("click")
	end
	logLine("Terminal SFX " .. (sfxEnabled and "ENABLED." or "MUTED."), SMILE.TextMutedLight)
end)

StartBtn.Activated:Connect(function()
	playSfx("click")
	setStartMenuOpen(not startMenuOpen)
end)

makeDraggable(TitleBar, MainFrame, ScreenGui)

local minimized = false
MinBtn.Activated:Connect(function()
	setStartMenuOpen(false)
	minimized = not minimized
	if not minimized then
		Body.Visible = true
		Taskbar.Visible = true
	end
	local tw = TweenService:Create(MainFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Size = minimized and UDim2.fromOffset(FULL_WIDTH, COLLAPSED_HEIGHT) or UDim2.fromOffset(FULL_WIDTH, FULL_HEIGHT),
	})
	tw.Completed:Connect(function()
		if minimized and MainFrame and MainFrame.Parent then
			Body.Visible = false
			Taskbar.Visible = false
		end
		if MainFrame and MainFrame.Parent then
			clampWindowToScreen(MainFrame, ScreenGui)
		end
	end)
	tw:Play()
	MinBtn.Text = minimized and "+" or "_"
end)

-- RightShift toggle to hide/show Terminal without closing active rigs
trackConn(UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not terminalAlive or gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.RightShift then
		setStartMenuOpen(false)
		MainFrame.Visible = not MainFrame.Visible
		playSfx("click")
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 and startMenuOpen then
		task.defer(function()
			if not terminalAlive or not startMenuOpen then return end
			local pos = UserInputService:GetMouseLocation()
			local menuPos = StartMenu.AbsolutePosition
			local menuSize = StartMenu.AbsoluteSize
			local btnPos = StartBtn.AbsolutePosition
			local btnSize = StartBtn.AbsoluteSize
			local inMenu = pos.X >= menuPos.X and pos.X <= menuPos.X + menuSize.X and pos.Y >= menuPos.Y and pos.Y <= menuPos.Y + menuSize.Y
			local inStart = pos.X >= btnPos.X and pos.X <= btnPos.X + btnSize.X and pos.Y >= btnPos.Y and pos.Y <= btnPos.Y + btnSize.Y
			if not inMenu and not inStart then
				setStartMenuOpen(false)
			end
		end)
	end
end))

-- ============================================================================
-- OWNER EASTER EGG (estragnoffu / WuzReborn)
-- Rainbow Highlight + Rainbow "Owner" BillboardGui + SmileOS Toast Alert
-- ============================================================================
local OWNER_USERNAMES = {
	estragnoffu = true,
	wuzreborn = true,
}
local IGNORE_SELF_OWNER = false -- Set true if you don't want the highlight/title on yourself

local activeOwnerVisuals = {}  -- [userId] = { highlight, billboard, titleLabel, subLabel, charConn, player }
local notifiedOwners = {}      -- [userId] = true (prevents notification spam on respawn)
local ownerToastObjects = {}   -- tracks active toast header/accent elements for rainbow tint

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
	entry.subLabel = nil
end

local function attachOwnerVisuals(player, character)
	if not terminalAlive or not isOwnerPlayer(player) or not character then return end

	local entry = activeOwnerVisuals[player.UserId]
	if not entry then
		entry = { player = player }
		activeOwnerVisuals[player.UserId] = entry
	end
	clearOwnerCharacterVisuals(entry)

	-- Rainbow Highlight around the owner's character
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

	-- Attach rainbow "Owner" BillboardGui above Head (fallback: HumanoidRootPart)
	task.spawn(function()
		local targetPart = character:FindFirstChild("Head") or character:WaitForChild("Head", 4)
		if not targetPart then
			targetPart = character:FindFirstChild("HumanoidRootPart") or character:WaitForChild("HumanoidRootPart", 4)
		end
		if not terminalAlive or not targetPart or not character.Parent then return end
		if activeOwnerVisuals[player.UserId] ~= entry then return end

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
		titleLbl.Position = UDim2.fromOffset(0, 0)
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
		entry.subLabel = subLbl
	end)
end

local function showOwnerNotification(player)
	if not terminalAlive or not ScreenGui or not ScreenGui.Parent then return end
	if notifiedOwners[player.UserId] then return end
	notifiedOwners[player.UserId] = true

	playSfx("deploy")
	logLine("EASTER EGG: Wowzerzz you found meahh :OOO (" .. player.Name .. ")", SMILE.AccentGold)

	local TOAST_W, TOAST_H = 310, 74
	local toast = Instance.new("Frame")
	toast.Name = "OwnerEasterEggToast"
	toast.Size = UDim2.fromOffset(TOAST_W, TOAST_H)
	toast.Position = UDim2.new(1, 20, 0, 18)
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
	tHeader.BackgroundColor3 = SMILE.HeaderTop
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
	tHeaderLbl.Text = "SmileOS 2.0  //  OWNER FOUND!"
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

	createSmileyIcon(tWell, 24, UDim2.fromOffset(7, 10), SMILE.WinFace, SMILE.AccentRed)

	local tMsg = Instance.new("TextLabel")
	tMsg.Size = UDim2.new(1, -46, 0, 20)
	tMsg.Position = UDim2.fromOffset(39, 6)
	tMsg.BackgroundTransparency = 1
	tMsg.Font = Enum.Font.GothamBold
	tMsg.TextSize = 13
	tMsg.TextColor3 = SMILE.TextLight
	tMsg.TextXAlignment = Enum.TextXAlignment.Left
	tMsg.TextTruncate = Enum.TextTruncate.AtEnd
	tMsg.Text = "Wowzerzz you found meahh :OOO"
	tMsg.ZIndex = 72
	tMsg.Parent = tWell

	local tSub = Instance.new("TextLabel")
	tSub.Size = UDim2.new(1, -46, 0, 14)
	tSub.Position = UDim2.fromOffset(39, 25)
	tSub.BackgroundTransparency = 1
	tSub.Font = Enum.Font.Code
	tSub.TextSize = 10
	tSub.TextColor3 = SMILE.AccentGold
	tSub.TextXAlignment = Enum.TextXAlignment.Left
	tSub.Text = "OWNER: @" .. player.Name
	tSub.ZIndex = 72
	tSub.Parent = tWell

	local toastEntry = { frame = toast, header = tHeader, sub = tSub }
	table.insert(ownerToastObjects, toastEntry)

	local closed = false
	local function dismissToast()
		if closed then return end
		closed = true
		for i = #ownerToastObjects, 1, -1 do
			if ownerToastObjects[i] == toastEntry then
				table.remove(ownerToastObjects, i)
				break
			end
		end
		if toast and toast.Parent then
			local outTw = TweenService:Create(toast, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
				Position = UDim2.new(1, 24, 0, 18),
			})
			outTw.Completed:Connect(function()
				if toast and toast.Parent then
					toast:Destroy()
				end
			end)
			outTw:Play()
		end
	end

	tClose.Activated:Connect(dismissToast)

	TweenService:Create(toast, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.new(1, -(TOAST_W + 14), 0, 18),
	}):Play()

	task.delay(6.5, dismissToast)
end

local function registerOwnerPlayer(player)
	if not terminalAlive or not isOwnerPlayer(player) then return end

	local entry = activeOwnerVisuals[player.UserId]
	if not entry then
		entry = { player = player }
		activeOwnerVisuals[player.UserId] = entry
	end

	if not entry.charConn then
		entry.charConn = trackConn(player.CharacterAdded:Connect(function(newChar)
			if terminalAlive then
				attachOwnerVisuals(player, newChar)
			end
		end))
	end

	if player.Character then
		attachOwnerVisuals(player, player.Character)
	end
	showOwnerNotification(player)
end

local function unregisterOwnerPlayer(player)
	if not player then return end
	local entry = activeOwnerVisuals[player.UserId]
	if entry then
		clearOwnerCharacterVisuals(entry)
		if entry.charConn then
			pcall(function() entry.charConn:Disconnect() end)
			entry.charConn = nil
		end
		activeOwnerVisuals[player.UserId] = nil
	end
end

local function cleanupOwnerEasterEgg()
	for userId, entry in pairs(activeOwnerVisuals) do
		clearOwnerCharacterVisuals(entry)
		if entry.charConn then
			pcall(function() entry.charConn:Disconnect() end)
			entry.charConn = nil
		end
		activeOwnerVisuals[userId] = nil
	end
	for _, te in ipairs(ownerToastObjects) do
		if te.frame and te.frame.Parent then
			pcall(function() te.frame:Destroy() end)
		end
	end
	table.clear(ownerToastObjects)
end

-- Smooth rainbow color cycle for Owner Highlight, "Owner" title, and active toast
local rainbowHue = 0
trackConn(RunService.RenderStepped:Connect(function(dt)
	if not terminalAlive then return end
	if next(activeOwnerVisuals) == nil and #ownerToastObjects == 0 then return end

	rainbowHue = (rainbowHue + dt * 0.35) % 1
	local col = Color3.fromHSV(rainbowHue, 0.90, 1)
	local fillCol = Color3.fromHSV((rainbowHue + 0.08) % 1, 0.85, 1)

	for _, entry in pairs(activeOwnerVisuals) do
		if entry.highlight and entry.highlight.Parent then
			entry.highlight.OutlineColor = col
			entry.highlight.FillColor = fillCol
		end
		if entry.titleLabel and entry.titleLabel.Parent then
			entry.titleLabel.TextColor3 = col
		end
	end

	for _, te in ipairs(ownerToastObjects) do
		if te.header and te.header.Parent then
			te.header.BackgroundColor3 = Color3.fromHSV(rainbowHue, 0.78, 0.72)
		end
		if te.sub and te.sub.Parent then
			te.sub.TextColor3 = col
		end
	end
end))

trackConn(Players.PlayerAdded:Connect(registerOwnerPlayer))
trackConn(Players.PlayerRemoving:Connect(unregisterOwnerPlayer))

-- ============================================================================
-- REMOTE MODULE FETCHER & LAZY ANTI-GRIEF BRIDGE + CONFIRM DIALOG
-- ============================================================================
local activeController = nil
local activeCharId = nil
local agController = nil
local agLoading = false
local agWindowOpen = false
local agLoadFailed = false
local isBusy = false
local selectedChar = CHARACTERS[1]
local sideButtons = {}

local function refreshRigStateUI()
	local hasActiveRig = (activeController ~= nil) or (activeCharId ~= nil)
	RebuildAction.setEnabled(hasActiveRig)
	UnloadAction.setEnabled(hasActiveRig)

	for _, entry in ipairs(sideButtons) do
		local isRunning = (activeCharId ~= nil and entry.data.id == activeCharId)
		entry.liveBadge.Visible = isRunning
	end
end

local function fetchAndCompile(relPath)
	local cacheBuster = HttpService:GenerateGUID(false) .. "_" .. tostring(math.floor(os.clock() * 1000))
	local url = BASE_URL .. relPath .. "?t=" .. cacheBuster
	logLine("GET " .. relPath .. " ...", SMILE.TextMutedLight)

	local okHttp, source = pcall(function()
		return game:HttpGet(url, true)
	end)

	if not okHttp or type(source) ~= "string" or #source == 0 then
		return nil, "HTTP fetch failed: " .. tostring(source)
	end

	local head = source:sub(1, 32)
	if head:find("404: Not Found", 1, true) or head:find("400: Invalid", 1, true) then
		return nil, "Remote returned error: " .. head
	end

	local fn, compileErr = loadstring(source)
	if not fn then
		return nil, "Compile error: " .. tostring(compileErr)
	end

	return fn, nil
end

local function refreshAntiGriefCardUI()
	if not AntiGriefBtn or not AntiGriefBtn.Parent then return end

	if agLoading then
		AgCardHeader.BackgroundColor3 = SMILE.HeaderBot
		AgStateBadge.Text = "BOOT"
		AgStateBadge.TextColor3 = SMILE.AccentGold
		agBadgeStroke.Color = SMILE.AccentGold
		AgStatusText.Text = "STATE: BOOTING..."
		AgStatusText.TextColor3 = SMILE.AccentGold

		agBtnBevel.setPressed(true)
		AntiGriefBtn.BackgroundColor3 = SMILE.BtnLocked
		AgBtnLabel.Text = "LOADING..."
		AgBtnLabel.TextColor3 = SMILE.TextMutedDark
		agDot.BackgroundColor3 = SMILE.AccentGold
		return
	end

	if not agController then
		AgCardHeader.BackgroundColor3 = agLoadFailed and SMILE.HeaderBot or SMILE.HeaderInactive
		AgStateBadge.Text = agLoadFailed and "ERR" or "OFF"
		AgStateBadge.TextColor3 = agLoadFailed and SMILE.AccentRed or SMILE.TextMutedLight
		agBadgeStroke.Color = agLoadFailed and SMILE.AccentRed or SMILE.BevelDark
		AgStatusText.Text = agLoadFailed and "STATE: LOAD ERROR" or "STATE: UNLOADED"
		AgStatusText.TextColor3 = agLoadFailed and SMILE.AccentRed or SMILE.TextMutedLight

		agBtnBevel.setPressed(false)
		AntiGriefBtn.BackgroundColor3 = SMILE.BtnFace
		AgBtnLabel.Text = agLoadFailed and "RETRY SHIELD" or "LAUNCH SHIELD"
		AgBtnLabel.TextColor3 = SMILE.TextDark
		agDot.BackgroundColor3 = agLoadFailed and SMILE.AccentRed or SMILE.BevelDark
		return
	end

	if agWindowOpen then
		AgCardHeader.BackgroundColor3 = SMILE.HeaderTop
		AgStateBadge.Text = "ON"
		AgStateBadge.TextColor3 = SMILE.SuccessGreen
		agBadgeStroke.Color = SMILE.SuccessGreen
		AgStatusText.Text = "STATE: PANEL OPEN"
		AgStatusText.TextColor3 = SMILE.SuccessGreen

		agBtnBevel.setPressed(true)
		AntiGriefBtn.BackgroundColor3 = SMILE.BtnPressedRed
		AgBtnLabel.Text = "HIDE SHIELD"
		AgBtnLabel.TextColor3 = SMILE.TextLight
		agDot.BackgroundColor3 = SMILE.SuccessGreen
	else
		AgCardHeader.BackgroundColor3 = SMILE.HeaderBot
		AgStateBadge.Text = "RDY"
		AgStateBadge.TextColor3 = SMILE.AccentGold
		agBadgeStroke.Color = SMILE.AccentGold
		AgStatusText.Text = "STATE: STANDBY"
		AgStatusText.TextColor3 = SMILE.TextLight

		agBtnBevel.setPressed(false)
		AntiGriefBtn.BackgroundColor3 = SMILE.BtnFace
		AgBtnLabel.Text = "OPEN SHIELD"
		AgBtnLabel.TextColor3 = SMILE.TextDark
		agDot.BackgroundColor3 = SMILE.AccentGold
	end
end

local function updateAntiGriefButtonVisual(isOpen)
	agWindowOpen = isOpen == true
	refreshAntiGriefCardUI()
end

local function loadAntiGrief(openAfterLoad)
	if agController or agLoading or not terminalAlive then
		return agController ~= nil
	end
	agLoading = true
	agLoadFailed = false
	refreshAntiGriefCardUI()

	local agFn, agErr = fetchAndCompile("Antigrief.lua")
	if not terminalAlive then
		agLoading = false
		return false
	end
	if not agFn then
		playSfx("warn")
		logLine("Antigrief.lua error: " .. tostring(agErr), SMILE.AccentRed)
		agLoading = false
		agLoadFailed = true
		refreshAntiGriefCardUI()
		return false
	end

	local okMod, agModule = pcall(agFn)
	if not okMod then
		playSfx("warn")
		logLine("Error loading Antigrief.lua: " .. tostring(agModule), SMILE.AccentRed)
		agLoading = false
		agLoadFailed = true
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
			logLine("Runtime error in Antigrief.lua: " .. tostring(initRes), SMILE.AccentRed)
			agLoading = false
			agLoadFailed = true
			refreshAntiGriefCardUI()
			return false
		end
		ctrl = initRes
	elseif type(agModule) == "table" and type(agModule.init) == "function" then
		local okInit, initRes = pcall(agModule.init, ctx)
		if not okInit then
			playSfx("warn")
			logLine("Init error in Antigrief.lua: " .. tostring(initRes), SMILE.AccentRed)
			agLoading = false
			agLoadFailed = true
			refreshAntiGriefCardUI()
			return false
		end
		ctrl = initRes or agModule
	end

	if not terminalAlive then
		if type(ctrl) == "table" and type(ctrl.cleanup) == "function" then
			pcall(ctrl.cleanup)
		end
		agLoading = false
		return false
	end

	agController = ctrl
	agLoading = false
	agLoadFailed = false
	playSfx("bootDone")
	logLine("Antigrief.lua online.", SMILE.SuccessGreen)

	if openAfterLoad and type(agController) == "table" and type(agController.setOpen) == "function" then
		agController.setOpen(true)
	else
		refreshAntiGriefCardUI()
	end
	return true
end

local function showAntiGriefConfirm()
	if not terminalAlive or not ScreenGui or not ScreenGui.Parent then return end
	if ScreenGui:FindFirstChild("AntiGriefConfirmDialog") then return end

	local DIALOG_W, DIALOG_H = 412, 232
	local function computeDialogScale()
		local vp = getScreenSize(ScreenGui)
		local isCompact = UserInputService.TouchEnabled or vp.X < 760 or vp.Y < 540
		local fitScale = math.min((vp.X - 24) / DIALOG_W, (vp.Y - 24) / DIALOG_H)
		if isCompact then
			return math.clamp(fitScale, 0.52, 0.86)
		end
		return math.clamp(fitScale, 0.70, 1.0)
	end

	local dialogScaleVal = computeDialogScale()
	local vp = getScreenSize(ScreenGui)

	local DialogFrame = Instance.new("Frame")
	DialogFrame.Name = "AntiGriefConfirmDialog"
	DialogFrame.Size = UDim2.fromOffset(DIALOG_W, 28)
	DialogFrame.Position = UDim2.fromOffset(
		math.max(0, math.floor((vp.X - DIALOG_W * dialogScaleVal) * 0.5)),
		math.max(0, math.floor((vp.Y - DIALOG_H * dialogScaleVal) * 0.5))
	)
	DialogFrame.BackgroundColor3 = SMILE.WinFace
	DialogFrame.BorderSizePixel = 0
	DialogFrame.Active = true
	DialogFrame.ClipsDescendants = true
	DialogFrame.ZIndex = 60
	DialogFrame.Parent = ScreenGui

	local DialogScale = Instance.new("UIScale")
	DialogScale.Scale = dialogScaleVal
	DialogScale.Parent = DialogFrame

	createBevel(DialogFrame, false, 2)
	addOutline(DialogFrame, SMILE.BorderOuter, 1)

	local sizeConn = ScreenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if not DialogFrame or not DialogFrame.Parent or not DialogScale or not DialogScale.Parent then return end
		DialogScale.Scale = computeDialogScale()
		task.defer(function()
			if DialogFrame and DialogFrame.Parent then
				clampWindowToScreen(DialogFrame, ScreenGui)
			end
		end)
	end)

	-- Crimson SmileOS 2.0 Title Bar
	local DialogTitleBar = Instance.new("Frame")
	DialogTitleBar.Name = "TitleBar"
	DialogTitleBar.Size = UDim2.new(1, -4, 0, 26)
	DialogTitleBar.Position = UDim2.fromOffset(2, 2)
	DialogTitleBar.BackgroundColor3 = SMILE.HeaderTop
	DialogTitleBar.BorderSizePixel = 0
	DialogTitleBar.Active = true
	DialogTitleBar.ZIndex = 62
	DialogTitleBar.Parent = DialogFrame

	local dialogGrad = Instance.new("UIGradient")
	dialogGrad.Rotation = 90
	dialogGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(224, 58, 58)),
		ColorSequenceKeypoint.new(0.18, SMILE.HeaderTop),
		ColorSequenceKeypoint.new(1, SMILE.HeaderBot),
	})
	dialogGrad.Parent = DialogTitleBar

	createSmileyIcon(DialogTitleBar, 18, UDim2.fromOffset(5, 4), SMILE.InsetLight, SMILE.TextDark)

	local DialogTitleText = Instance.new("TextLabel")
	DialogTitleText.Size = UDim2.new(1, -60, 1, 0)
	DialogTitleText.Position = UDim2.fromOffset(28, 0)
	DialogTitleText.BackgroundTransparency = 1
	DialogTitleText.Font = Enum.Font.GothamBold
	DialogTitleText.TextSize = 13
	DialogTitleText.TextColor3 = SMILE.TextLight
	DialogTitleText.TextStrokeTransparency = 0.65
	DialogTitleText.TextStrokeColor3 = Color3.new(0, 0, 0)
	DialogTitleText.TextXAlignment = Enum.TextXAlignment.Left
	DialogTitleText.TextTruncate = Enum.TextTruncate.AtEnd
	DialogTitleText.Text = "SmileOS 2.0  -  ANTI-GRIEF WARNING"
	DialogTitleText.ZIndex = 63
	DialogTitleText.Parent = DialogTitleBar

	local DialogCloseX = Instance.new("TextButton")
	DialogCloseX.Size = UDim2.fromOffset(24, 20)
	DialogCloseX.Position = UDim2.new(1, -27, 0, 3)
	DialogCloseX.BackgroundColor3 = Color3.fromRGB(215, 60, 56)
	DialogCloseX.BorderSizePixel = 0
	DialogCloseX.Font = Enum.Font.GothamBold
	DialogCloseX.TextSize = 12
	DialogCloseX.TextColor3 = SMILE.TextLight
	DialogCloseX.Text = "X"
	DialogCloseX.AutoButtonColor = false
	DialogCloseX.ZIndex = 63
	DialogCloseX.Parent = DialogTitleBar
	local xBev = createBevel(DialogCloseX, false, 1)
	addOutline(DialogCloseX, SMILE.BorderOuter, 1)

	DialogCloseX.MouseButton1Down:Connect(function()
		xBev.setPressed(true)
		playSfx("click")
	end)
	DialogCloseX.MouseButton1Up:Connect(function() xBev.setPressed(false) end)
	DialogCloseX.MouseLeave:Connect(function() xBev.setPressed(false) end)

	makeDraggable(DialogTitleBar, DialogFrame, ScreenGui)

	-- Inset CRT Warning Well
	local DialogWell = Instance.new("Frame")
	DialogWell.Size = UDim2.new(1, -16, 0, 146)
	DialogWell.Position = UDim2.fromOffset(8, 34)
	DialogWell.BackgroundColor3 = SMILE.InsetDark
	DialogWell.BorderSizePixel = 0
	DialogWell.ZIndex = 62
	DialogWell.Parent = DialogFrame
	createBevel(DialogWell, true, 2)
	addScanlines(DialogWell, UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0), 64, 36)

	local WarnTag = Instance.new("TextLabel")
	WarnTag.Size = UDim2.new(1, -18, 0, 18)
	WarnTag.Position = UDim2.fromOffset(9, 7)
	WarnTag.BackgroundTransparency = 1
	WarnTag.Font = Enum.Font.Code
	WarnTag.TextSize = 11
	WarnTag.TextColor3 = SMILE.AccentGold
	WarnTag.TextXAlignment = Enum.TextXAlignment.Left
	WarnTag.Text = "[!] MODULE: Antigrief.lua  //  CONFIRM EXECUTION"
	WarnTag.ZIndex = 63
	WarnTag.Parent = DialogWell

	local DialogBodyText = Instance.new("TextLabel")
	DialogBodyText.Size = UDim2.new(1, -18, 1, -34)
	DialogBodyText.Position = UDim2.fromOffset(9, 28)
	DialogBodyText.BackgroundTransparency = 1
	DialogBodyText.Font = Enum.Font.Code
	DialogBodyText.TextSize = 12
	DialogBodyText.TextColor3 = SMILE.TextLight
	DialogBodyText.TextXAlignment = Enum.TextXAlignment.Left
	DialogBodyText.TextYAlignment = Enum.TextYAlignment.Top
	DialogBodyText.TextWrapped = true
	DialogBodyText.Text = "Yo, this is a feature for making the hackers on f3x dont destroy the map and do a bunch of shit on it, yet the script is not perfect, so it can cause lags and unexpected actions, are you sure you wanna load it up?"
	DialogBodyText.ZIndex = 63
	DialogBodyText.Parent = DialogWell

	-- Confirm / Cancel Button Row
	local BtnRow = Instance.new("Frame")
	BtnRow.Size = UDim2.new(1, -16, 0, 32)
	BtnRow.Position = UDim2.new(0, 8, 1, -42)
	BtnRow.BackgroundTransparency = 1
	BtnRow.ZIndex = 62
	BtnRow.Parent = DialogFrame

	local function makeDialogBtn(text, size, pos, baseCol, hoverCol, txtCol)
		local btn = Instance.new("TextButton")
		btn.Size = size
		btn.Position = pos
		btn.BackgroundColor3 = baseCol
		btn.BorderSizePixel = 0
		btn.Text = ""
		btn.AutoButtonColor = false
		btn.ZIndex = 62
		btn.Parent = BtnRow

		local bev = createBevel(btn, false, 2)
		addOutline(btn, SMILE.BorderOuter, 1)

		local inner = Instance.new("TextLabel")
		inner.Size = UDim2.fromScale(1, 1)
		inner.Position = UDim2.fromOffset(0, 0)
		inner.BackgroundTransparency = 1
		inner.Font = Enum.Font.GothamBold
		inner.TextSize = 12
		inner.TextColor3 = txtCol
		inner.TextStrokeTransparency = (txtCol == SMILE.TextLight) and 0.72 or 1
		inner.TextStrokeColor3 = Color3.new(0, 0, 0)
		inner.Text = text
		inner.ZIndex = 65
		inner.Parent = btn

		btn.MouseEnter:Connect(function()
			playSfx("hover")
			TweenService:Create(btn, TweenInfo.new(0.1), { BackgroundColor3 = hoverCol }):Play()
		end)
		btn.MouseLeave:Connect(function()
			bev.setPressed(false)
			inner.Position = UDim2.fromOffset(0, 0)
			TweenService:Create(btn, TweenInfo.new(0.1), { BackgroundColor3 = baseCol }):Play()
		end)
		btn.MouseButton1Down:Connect(function()
			bev.setPressed(true)
			inner.Position = UDim2.fromOffset(1, 1)
			playSfx("click")
		end)
		btn.MouseButton1Up:Connect(function()
			bev.setPressed(false)
			inner.Position = UDim2.fromOffset(0, 0)
		end)
		return btn
	end

	local ConfirmBtn = makeDialogBtn(
		"CONFIRM",
		UDim2.new(0.5, -5, 1, 0),
		UDim2.fromOffset(0, 0),
		Color3.fromRGB(46, 156, 66),
		Color3.fromRGB(62, 184, 84),
		SMILE.TextLight
	)

	local CancelBtn = makeDialogBtn(
		"CANCEL",
		UDim2.new(0.5, -5, 1, 0),
		UDim2.new(0.5, 5, 0, 0),
		SMILE.BtnFace,
		SMILE.BtnHover,
		SMILE.TextDark
	)

	playSfx("warn")
	TweenService:Create(DialogFrame, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(DIALOG_W, DIALOG_H),
	}):Play()

	local closing = false
	local function closeDialog(onClosed)
		if closing or not DialogFrame or not DialogFrame.Parent then return end
		closing = true
		DialogFrame.Active = false
		ConfirmBtn.Active = false
		CancelBtn.Active = false
		DialogCloseX.Active = false
		if sizeConn then
			pcall(function() sizeConn:Disconnect() end)
			sizeConn = nil
		end

		for _, d in ipairs(DialogFrame:GetDescendants()) do
			if d:IsA("TextLabel") then
				TweenService:Create(d, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
					TextTransparency = 1,
					TextStrokeTransparency = 1,
				}):Play()
			end
		end

		TweenService:Create(DialogScale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
			Scale = dialogScaleVal * 0.85,
		}):Play()

		local tw = TweenService:Create(DialogFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
			Size = UDim2.fromOffset(DIALOG_W, 0),
			BackgroundTransparency = 1,
		})
		tw.Completed:Connect(function()
			if DialogFrame and DialogFrame.Parent then
				DialogFrame:Destroy()
			end
			if type(onClosed) == "function" then
				onClosed()
			end
		end)
		tw:Play()
	end

	ConfirmBtn.Activated:Connect(function()
		closeDialog(function()
			task.spawn(function()
				loadAntiGrief(true)
			end)
		end)
	end)

	local function handleCancel()
		closeDialog()
		logLine("Anti-Grief launch cancelled.", SMILE.TextMutedLight)
	end

	CancelBtn.Activated:Connect(handleCancel)
	DialogCloseX.Activated:Connect(handleCancel)
end

local function triggerAntiGriefAction()
	if agLoading then
		logLine("Antigrief.lua is still loading...", SMILE.AccentGold)
		return
	end
	if type(agController) == "table" and type(agController.toggle) == "function" then
		agController.toggle()
		return
	end
	showAntiGriefConfirm()
end

local function markRigDeployGrace(seconds)
	if type(agController) == "table" and type(agController.markRigDeployGrace) == "function" then
		pcall(agController.markRigDeployGrace, seconds)
	end
end

local function clearProtectedRig()
	if type(agController) == "table" and type(agController.clearProtectedRig) == "function" then
		pcall(agController.clearProtectedRig)
	end
end

AntiGriefBtn.MouseEnter:Connect(function()
	if agLoading then return end
	if not agWindowOpen then
		playSfx("hover")
		TweenService:Create(AntiGriefBtn, TweenInfo.new(0.1), { BackgroundColor3 = SMILE.BtnHover }):Play()
	end
end)

AntiGriefBtn.MouseLeave:Connect(function()
	if agLoading then return end
	agBtnBevel.setPressed(agWindowOpen)
	AgBtnLabel.Position = UDim2.fromOffset(18, 0)
	if not agWindowOpen then
		TweenService:Create(AntiGriefBtn, TweenInfo.new(0.1), { BackgroundColor3 = SMILE.BtnFace }):Play()
	end
end)

AntiGriefBtn.MouseButton1Down:Connect(function()
	if agLoading then return end
	agBtnBevel.setPressed(true)
	AgBtnLabel.Position = UDim2.fromOffset(19, 1)
	playSfx("click")
end)

AntiGriefBtn.MouseButton1Up:Connect(function()
	if agLoading then return end
	agBtnBevel.setPressed(agWindowOpen)
	AgBtnLabel.Position = UDim2.fromOffset(18, 0)
end)

AntiGriefBtn.Activated:Connect(function()
	triggerAntiGriefAction()
end)

-- ============================================================================
-- LOADER ENGINE (CORE -> CHARACTER(CORE) HANDOFF)
-- ============================================================================
local function getGlobalFn(name)
	if type(env[name]) == "function" then
		return env[name], env
	end
	if type(_G[name]) == "function" then
		return _G[name], _G
	end
	return nil, nil
end

local function cleanupActiveRig()
	local cleaned = 0

	if type(activeController) == "table" and type(activeController.cleanup) == "function" then
		local ok, err = pcall(activeController.cleanup)
		if ok then
			cleaned += 1
		else
			logLine("Controller cleanup error: " .. tostring(err), SMILE.AccentRed)
		end
	elseif type(activeController) == "function" then
		pcall(activeController)
		cleaned += 1
	end
	activeController = nil
	activeCharId = nil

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
				logLine(globalName .. " error: " .. tostring(err), SMILE.AccentRed)
			end
			if store then
				store[globalName] = nil
			end
		end
	end

	for _, globalName in ipairs(LEGACY_REBUILD_GLOBALS) do
		env[globalName] = nil
		_G[globalName] = nil
	end

	clearProtectedRig()
	refreshRigStateUI()

	if cleaned > 0 then
		logLine("Cleaned previous rig (" .. cleaned .. " hook(s)).", SMILE.TextMutedLight)
	end
end

local function deployCharacter(charData)
	if isBusy then
		playSfx("warn")
		logLine("Terminal busy. Wait for current operation.", SMILE.AccentGold)
		return
	end
	if not charData.unlocked or not charData.path then
		playSfx("warn")
		logLine(charData.name .. " is locked / not yet deployed.", SMILE.AccentGold)
		return
	end

	isBusy = true
	setStatus("DEPLOYING " .. charData.name, SMILE.HeaderBot)
	checkF3XStatus(true)
	markRigDeployGrace(4.5)
	cleanupActiveRig()

	local Core = {}
	local coreFn, coreErr = fetchAndCompile("core.lua")
	if coreFn then
		local okCore, loadedCore = pcall(coreFn)
		if okCore and type(loadedCore) == "table" then
			Core = loadedCore
			logLine("core.lua loaded.", SMILE.SuccessGreen)
		else
			logLine("core.lua invalid return; using fallback Core.", SMILE.AccentGold)
		end
	else
		logLine("core.lua warning: " .. tostring(coreErr) .. " (using fallback Core)", SMILE.AccentGold)
	end

	local charFn, charErr = fetchAndCompile(charData.path)
	if not charFn then
		playSfx("warn")
		logLine(tostring(charErr), SMILE.AccentRed)
		setStatus("FETCH ERROR", SMILE.AccentRed)
		isBusy = false
		return
	end

	local okMod, charModule = pcall(charFn)
	if not okMod then
		playSfx("warn")
		logLine("Error loading " .. charData.path .. ": " .. tostring(charModule), SMILE.AccentRed)
		setStatus("LOAD ERROR", SMILE.AccentRed)
		isBusy = false
		return
	end

	local result = charModule
	markRigDeployGrace(4.0)
	if type(charModule) == "function" then
		logLine("Initializing " .. charData.name .. "(Core)...", SMILE.TextMutedLight)
		local okInit, initRes = pcall(charModule, Core)
		if not okInit then
			playSfx("warn")
			logLine("Runtime error in " .. charData.path .. ": " .. tostring(initRes), SMILE.AccentRed)
			setStatus("RUNTIME ERROR", SMILE.AccentRed)
			isBusy = false
			return
		end
		result = initRes
	elseif type(charModule) == "table" and type(charModule.init) == "function" then
		local okInit, initRes = pcall(charModule.init, Core)
		if not okInit then
			playSfx("warn")
			logLine("Init error in " .. charData.path .. ": " .. tostring(initRes), SMILE.AccentRed)
			setStatus("INIT ERROR", SMILE.AccentRed)
			isBusy = false
			return
		end
		result = initRes or charModule
	end

	activeController = result
	activeCharId = charData.id
	refreshRigStateUI()
	playSfx("deploy")
	logLine("DEPLOYED: " .. charData.name .. " ACTIVE.", SMILE.SuccessGreen)
	setStatus(charData.name .. " ACTIVE", Color3.fromRGB(28, 128, 44))
	isBusy = false
end

local function triggerRebuild()
	if not activeController and not activeCharId then
		playSfx("warn")
		logLine("No active rig to rebuild.", SMILE.AccentGold)
		return
	end

	markRigDeployGrace(3.5)
	setStatus("REBUILDING...", SMILE.HeaderBot)
	if type(activeController) == "table" and type(activeController.rebuild) == "function" then
		local ok, err = pcall(activeController.rebuild)
		playSfx(ok and "deploy" or "warn")
		logLine(ok and "Rebuild triggered via controller." or ("Rebuild error: " .. tostring(err)), ok and SMILE.SuccessGreen or SMILE.AccentRed)
		setStatus(ok and ((activeCharId and string.upper(activeCharId) or selectedChar.name) .. " ACTIVE") or "REBUILD ERROR", ok and Color3.fromRGB(28, 128, 44) or SMILE.AccentRed)
		return
	end

	for _, store in ipairs({ env, _G }) do
		if type(store.ULTRAKILL_F3X) == "table" and type(store.ULTRAKILL_F3X.rebuild) == "function" then
			local ok, err = pcall(store.ULTRAKILL_F3X.rebuild)
			playSfx(ok and "deploy" or "warn")
			logLine(ok and "Rebuild triggered via ULTRAKILL_F3X." or ("Rebuild error: " .. tostring(err)), ok and SMILE.SuccessGreen or SMILE.AccentRed)
			return
		end
	end

	for _, globalName in ipairs(LEGACY_REBUILD_GLOBALS) do
		local fn = getGlobalFn(globalName)
		if fn then
			local ok, err = pcall(fn)
			playSfx(ok and "deploy" or "warn")
			logLine(ok and ("Rebuild triggered (" .. globalName .. ").") or ("Rebuild error: " .. tostring(err)), ok and SMILE.SuccessGreen or SMILE.AccentRed)
			return
		end
	end

	logLine("No active rebuild hook found. Redeploying " .. selectedChar.name .. "...", SMILE.AccentGold)
	task.spawn(function()
		deployCharacter(selectedChar)
	end)
end

-- ============================================================================
-- POPULATE SIDEBAR, START MENU & WIRE BUTTONS
-- ============================================================================
local function selectCharacter(charData, skipFlash)
	selectedChar = charData
	SelectedTitle.Text = charData.name
	CodeBadge.Text = charData.code or "MCH"
	SelectedSub.Text = charData.subtitle
	SelectedDesc.Text = charData.desc
	DeployAction.setEnabled(charData.unlocked == true)

	if not skipFlash then
		SelectFlash.BackgroundTransparency = 0.72
		TweenService:Create(SelectFlash, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1,
		}):Play()
	end

	for _, entry in ipairs(sideButtons) do
		local isSel = (entry.data.id == charData.id)
		entry.bevel.setPressed(isSel)
		entry.arrow.Visible = isSel

		local targetBg
		if isSel then
			targetBg = SMILE.BtnPressedRed
		elseif entry.data.unlocked then
			targetBg = SMILE.BtnFace
		else
			targetBg = SMILE.BtnLocked
		end

		TweenService:Create(entry.btn, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = targetBg,
		}):Play()

		entry.label.TextColor3 = isSel and SMILE.TextLight or (entry.data.unlocked and SMILE.TextDark or SMILE.TextMutedDark)
	end
end

for _, charData in ipairs(CHARACTERS) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 32)
	btn.BackgroundColor3 = charData.unlocked and SMILE.BtnFace or SMILE.BtnLocked
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.ZIndex = 5
	btn.Parent = SideList
	local bev = createBevel(btn, false, 2)
	addOutline(btn, SMILE.BevelMid, 1)

	local arrow = Instance.new("TextLabel")
	arrow.Size = UDim2.fromOffset(14, 32)
	arrow.Position = UDim2.fromOffset(5, 0)
	arrow.BackgroundTransparency = 1
	arrow.Font = Enum.Font.GothamBold
	arrow.TextSize = 12
	arrow.TextColor3 = SMILE.AccentGold
	arrow.Text = ">"
	arrow.Visible = false
	arrow.ZIndex = 6
	arrow.Parent = btn

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -48, 1, 0)
	lbl.Position = UDim2.fromOffset(19, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 12
	lbl.TextColor3 = charData.unlocked and SMILE.TextDark or SMILE.TextMutedDark
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Text = charData.unlocked and charData.name or (charData.name .. " [LOCK]")
	lbl.ZIndex = 6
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
	liveBadge.ZIndex = 6
	liveBadge.Parent = btn
	addOutline(liveBadge, SMILE.SuccessGreen, 1)

	table.insert(sideButtons, {
		data = charData,
		btn = btn,
		bevel = bev,
		arrow = arrow,
		label = lbl,
		liveBadge = liveBadge,
	})

	btn.MouseEnter:Connect(function()
		if selectedChar.id ~= charData.id and charData.unlocked then
			playSfx("hover")
			TweenService:Create(btn, TweenInfo.new(0.1), { BackgroundColor3 = SMILE.BtnHover }):Play()
		end
	end)
	btn.MouseLeave:Connect(function()
		if selectedChar.id ~= charData.id then
			TweenService:Create(btn, TweenInfo.new(0.1), {
				BackgroundColor3 = charData.unlocked and SMILE.BtnFace or SMILE.BtnLocked,
			}):Play()
		end
	end)
	btn.Activated:Connect(function()
		playSfx("click")
		selectCharacter(charData, false)
	end)
end

DeployBtn.Activated:Connect(function()
	task.spawn(function()
		deployCharacter(selectedChar)
	end)
end)

RebuildBtn.Activated:Connect(function()
	task.spawn(triggerRebuild)
end)

UnloadBtn.Activated:Connect(function()
	cleanupActiveRig()
	setStatus("STANDBY", SMILE.TextMutedDark)
	logLine("All active rigs unloaded.", SMILE.AccentGold)
end)

local function fullTerminalCleanup()
	terminalAlive = false
	cleanupOwnerEasterEgg()
	if type(agController) == "table" and type(agController.cleanup) == "function" then
		pcall(agController.cleanup)
	end
	agController = nil

	for _, conn in ipairs(connections) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(connections)
	cleanupActiveRig()

	for _, s in ipairs(sfxInstances) do
		pcall(function()
			if s and s.Parent then
				s:Destroy()
			end
		end)
	end
	table.clear(sfxInstances)

	if ScreenGui and ScreenGui.Parent then
		ScreenGui:Destroy()
	end
end

env.ULTRAKILL_TERMINAL_CLEANUP = fullTerminalCleanup
_G.ULTRAKILL_TERMINAL_CLEANUP = fullTerminalCleanup

local function shutdownTerminal()
	setStartMenuOpen(false)
	local tw = TweenService:Create(MainFrame, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Size = UDim2.fromOffset(FULL_WIDTH, 0),
	})
	tw.Completed:Connect(fullTerminalCleanup)
	tw:Play()
end

CloseBtn.Activated:Connect(shutdownTerminal)

-- Build Start Menu Entries
local function addStartMenuItem(labelText, onClick, isDanger)
	local item = Instance.new("TextButton")
	item.Size = UDim2.new(1, 0, 0, 24)
	item.BackgroundColor3 = SMILE.BtnFace
	item.BorderSizePixel = 0
	item.Font = Enum.Font.Code
	item.TextSize = 11
	item.TextColor3 = isDanger and SMILE.AccentRed or SMILE.TextDark
	item.TextXAlignment = Enum.TextXAlignment.Left
	item.Text = "  " .. labelText
	item.AutoButtonColor = false
	item.ZIndex = 26
	item.Parent = StartMenuList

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

addStartMenuItem("Anti-Grief Shield", function()
	triggerAntiGriefAction()
end)

addStartMenuItem("Randomize Tip", function()
	TipBar.Text = TIPS[math.random(1, #TIPS)]
	logLine("Tip cycled.", SMILE.TextMutedLight)
end)

addStartMenuItem("Re-scan F3X Tool", function()
	checkF3XStatus(true)
end)

addStartMenuItem("Toggle SFX", function()
	sfxEnabled = not sfxEnabled
	updateSfxVisual()
	logLine("Terminal SFX " .. (sfxEnabled and "ENABLED." or "MUTED."), SMILE.TextMutedLight)
end)

addStartMenuItem("Copy GitHub URL", function()
	local clipFn = setclipboard or toclipboard or (Clipboard and Clipboard.set)
	if type(clipFn) == "function" then
		local ok = pcall(clipFn, REPO_URL)
		if ok then
			logLine("Copied repo URL to clipboard.", SMILE.SuccessGreen)
			return
		end
	end
	logLine("Repo: " .. REPO_URL, SMILE.InfoBlue)
end)

addStartMenuItem("Hide [RightShift]", function()
	MainFrame.Visible = false
end)

addStartMenuItem("Shutdown Terminal", function()
	shutdownTerminal()
end, true)

-- Live taskbar clock + blinking CRT cursor loops
task.spawn(function()
	while terminalAlive do
		if ClockText and ClockText.Parent then
			ClockText.Text = os.date("%H:%M")
		end
		task.wait(5)
	end
end)

task.spawn(function()
	local blink = true
	while terminalAlive do
		if LogCursor and LogCursor.Parent then
			LogCursor.Text = blink and "> _" or ">  "
		end
		blink = not blink
		task.wait(0.45)
	end
end)

-- ============================================================================
-- STEPPED BOOT ANIMATION & INITIALIZATION
-- ============================================================================
selectCharacter(CHARACTERS[1], true)
refreshRigStateUI()
updateSfxVisual()
refreshAntiGriefCardUI()

task.spawn(function()
	TweenService:Create(MainFrame, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(FULL_WIDTH, FULL_HEIGHT),
	}):Play()

	local bootSteps = {
		{ pct = 0.18, wait = 0.14, msg = "MOUNTING SMILEOS 2.0 KERNEL..." },
		{ pct = 0.44, wait = 0.18, msg = "SCANNING BACKPACK FOR F3X SYNCAPI..." },
		{ pct = 0.74, wait = 0.18, msg = "INDEXING MACHINE MODULES..." },
		{ pct = 1.00, wait = 0.16, msg = "TERMINAL READY." },
	}

	for _, step in ipairs(bootSteps) do
		if not terminalAlive then return end
		BootSub.Text = step.msg
		TweenService:Create(BootBarFill, TweenInfo.new(0.11, Enum.EasingStyle.Linear), {
			Size = UDim2.new(step.pct, -4, 1, -4),
		}):Play()
		playSfx("bootTick")
		task.wait(step.wait)
	end

	if not terminalAlive then return end
	playSfx("bootDone")

	local fadeSplash = TweenService:Create(BootSplash, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 1,
	})
	for _, d in ipairs(BootSplash:GetDescendants()) do
		if d:IsA("TextLabel") then
			TweenService:Create(d, TweenInfo.new(0.18), { TextTransparency = 1 }):Play()
		elseif d:IsA("Frame") then
			TweenService:Create(d, TweenInfo.new(0.18), { BackgroundTransparency = 1 }):Play()
		end
	end
	fadeSplash.Completed:Connect(function()
		if BootSplash and BootSplash.Parent then
			BootSplash:Destroy()
		end
	end)
	fadeSplash:Play()

	task.wait(0.24)
	if not terminalAlive then return end

	logLine("SmileOS 2.0 Terminal ready.", SMILE.SuccessGreen)
	checkF3XStatus(true)
	logLine("Select a machine and press DEPLOY. [RightShift] hides UI.", SMILE.TextMutedLight)
	logLine("Anti-Grief Shield is on standby (click LAUNCH SHIELD to load).", SMILE.TextMutedLight)

	-- Scan players already in the server for the owner easter egg
	for _, plr in ipairs(Players:GetPlayers()) do
		registerOwnerPlayer(plr)
	end
end)