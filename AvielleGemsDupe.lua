local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local UI = require(RS.Client.UI)
local UIKit = require(RS.Client.UIKit)

--// Offset & Formatter Hook Logic
local offset = 0

local function shown(real)
	return real + offset
end

local onData, origFmt = UI.OnData, UIKit.fmt

local function fakeFmt(n, ...)
	local d = UI.Data()
	if type(n) == "number" and d and n == d.gems then
		return origFmt(shown(n), ...)
	end
	return origFmt(n, ...)
end

for i = 1, 200 do
	local ok, a, b = pcall(debug.getupvalue, onData, i)
	if not ok then
		break
	end
	if a == origFmt or b == origFmt then
		debug.setupvalue(onData, i, fakeFmt)
		break
	end
end

local function refresh()
	pcall(UI.OnData, UI.Data())
end

--// GUI Setup
local gui = Instance.new("ScreenGui")
gui.Name = "AvielleGemsDupe"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local okp = pcall(function()
	gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
end)
if not okp or not gui.Parent then
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

--// Necromancer Palette — dark base + sickly glow accents
local PALETTE = {
	PureBlack = Color3.fromRGB(8, 7, 11),
	Obsidian = Color3.fromRGB(14, 12, 19),
	Graphite = Color3.fromRGB(22, 19, 28),
	GraphiteHover = Color3.fromRGB(32, 27, 40),
	Hairline = Color3.fromRGB(70, 55, 90),
	HairlineFocus = Color3.fromRGB(140, 80, 200),
	PureWhite = Color3.fromRGB(250, 250, 250),
	WhiteHover = Color3.fromRGB(228, 228, 231),
	DimText = Color3.fromRGB(120, 105, 135),
	MutedText = Color3.fromRGB(150, 130, 170),
	Ink = Color3.fromRGB(9, 9, 11),
	NecroGreen = Color3.fromRGB(80, 220, 110),
	NecroPurple = Color3.fromRGB(150, 60, 220),
}

local function playTween(instance, info, goals)
	local tween = TweenService:Create(instance, info, goals)
	tween:Play()
	return tween
end

local snappy = TweenInfo.new(0.14, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local smooth = TweenInfo.new(0.22, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)

--// Main Frame (Compact 252x152)
local frame = Instance.new("Frame")
frame.Name = "MainFrame"
frame.Size = UDim2.fromOffset(252, 152)
frame.Position = UDim2.new(0, 24, 0.5, -76)
frame.BackgroundColor3 = PALETTE.PureBlack
frame.BackgroundTransparency = 0.02
frame.BorderSizePixel = 0
frame.ClipsDescendants = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = PALETTE.NecroPurple
mainStroke.Thickness = 1.3
mainStroke.Transparency = 0.3
mainStroke.Parent = frame

--// Necromancer Anime Decorations (programmatic — no asset ID)
local function necroEmoji(txt, pos, size, rot, transp)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromOffset(size, size)
	l.Position = pos
	l.Rotation = rot or 0
	l.BackgroundTransparency = 1
	l.Text = txt
	l.TextScaled = true
	l.TextTransparency = transp or 0.55
	l.ZIndex = 0
	l.Parent = frame
	return l
end

necroEmoji("💀", UDim2.new(1, -34, 0, 6), 26, 8, 0.35)
necroEmoji("🦴", UDim2.new(0, 2, 1, -28), 20, -12, 0.45)
necroEmoji("👻", UDim2.new(1, -30, 1, -32), 22, 10, 0.5)
necroEmoji("🔮", UDim2.new(0, 4, 0, 4), 18, -6, 0.5)

-- ambient sickly-green glow pulse around the border
local glowStroke = Instance.new("UIStroke")
glowStroke.Color = PALETTE.NecroGreen
glowStroke.Thickness = 2
glowStroke.Transparency = 0.75
glowStroke.Parent = frame

task.spawn(function()
	while frame.Parent do
		playTween(glowStroke, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Transparency = 0.9})
		task.wait(1.4)
		playTween(glowStroke, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Transparency = 0.6})
		task.wait(1.4)
	end
end)

--// Header (Drag Handle)
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 38)
header.Position = UDim2.fromOffset(0, 2)
header.BackgroundTransparency = 1
header.Parent = frame

local indicator = Instance.new("Frame")
indicator.Size = UDim2.fromOffset(7, 7)
indicator.Position = UDim2.new(0, 14, 0.5, -3.5)
indicator.BackgroundColor3 = PALETTE.MutedText
indicator.BorderSizePixel = 0
indicator.Parent = header
Instance.new("UICorner", indicator).CornerRadius = UDim.new(1, 0)

local title = Instance.new("TextLabel")
title.Name = "BoostTitle"
title.Size = UDim2.new(1, -36, 1, 0)
title.Position = UDim2.fromOffset(28, 0)
title.BackgroundTransparency = 1
title.Text = "Avielle's Gems Dupe"
title.TextColor3 = PALETTE.PureWhite
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local divider = Instance.new("Frame")
divider.Size = UDim2.new(1, -28, 0, 1)
divider.Position = UDim2.fromOffset(14, 40)
divider.BackgroundColor3 = PALETTE.Hairline
divider.BackgroundTransparency = 0.55
divider.BorderSizePixel = 0
divider.Parent = frame

--// Input Field
local inputShell = Instance.new("Frame")
inputShell.Name = "InputShell"
inputShell.Size = UDim2.new(1, -28, 0, 36)
inputShell.Position = UDim2.fromOffset(14, 48)
inputShell.BackgroundColor3 = PALETTE.Graphite
inputShell.BorderSizePixel = 0
inputShell.Parent = frame
Instance.new("UICorner", inputShell).CornerRadius = UDim.new(0, 8)

local inputStroke = Instance.new("UIStroke")
inputStroke.Color = PALETTE.Hairline
inputStroke.Transparency = 0.35
inputStroke.Thickness = 1
inputStroke.Parent = inputShell

local box = Instance.new("TextBox")
box.Name = "AmountBox"
box.Size = UDim2.new(1, -20, 1, 0)
box.Position = UDim2.fromOffset(10, 0)
box.BackgroundTransparency = 1
box.Text = ""
box.PlaceholderText = "Amount to add..."
box.PlaceholderColor3 = PALETTE.DimText
box.TextColor3 = PALETTE.PureWhite
box.TextXAlignment = Enum.TextXAlignment.Left
box.ClearTextOnFocus = false
box.Font = Enum.Font.GothamMedium
box.TextSize = 13
box.Parent = inputShell

box.Focused:Connect(function()
	playTween(inputStroke, snappy, { Transparency = 0.05, Color = PALETTE.HairlineFocus })
	playTween(inputShell, snappy, { BackgroundColor3 = PALETTE.GraphiteHover })
end)

box.FocusLost:Connect(function(enterPressed)
	playTween(inputStroke, snappy, { Transparency = 0.35, Color = PALETTE.Hairline })
	playTween(inputShell, snappy, { BackgroundColor3 = PALETTE.Graphite })
	if enterPressed then
		add()
	end
end)

--// Action Buttons
local function buildButton(name, labelText, pos, size, idleColor, activeColor, textColor, borderColor)
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = size
	btn.Position = pos
	btn.BackgroundColor3 = idleColor
	btn.Text = labelText
	btn.TextColor3 = textColor
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.AutoButtonColor = false
	btn.BorderSizePixel = 0
	btn.Parent = frame
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

	if borderColor then
		local stroke = Instance.new("UIStroke")
		stroke.Color = borderColor
		stroke.Transparency = 0.35
		stroke.Thickness = 1
		stroke.Parent = btn
	end

	local scale = Instance.new("UIScale")
	scale.Scale = 1
	scale.Parent = btn

	btn.MouseEnter:Connect(function()
		playTween(btn, snappy, { BackgroundColor3 = activeColor })
	end)
	btn.MouseLeave:Connect(function()
		playTween(btn, snappy, { BackgroundColor3 = idleColor })
		playTween(scale, snappy, { Scale = 1 })
	end)
	btn.MouseButton1Down:Connect(function()
		playTween(scale, TweenInfo.new(0.07, Enum.EasingStyle.Quad), { Scale = 0.96 })
	end)
	btn.MouseButton1Up:Connect(function()
		playTween(scale, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
	end)

	return btn
end

local addBtn = buildButton(
	"AddButton",
	"Add",
	UDim2.fromOffset(14, 96),
	UDim2.fromOffset(144, 38),
	PALETTE.PureWhite,
	PALETTE.WhiteHover,
	PALETTE.Ink,
	nil
)

local resetBtn = buildButton(
	"ResetButton",
	"Reset",
	UDim2.fromOffset(166, 96),
	UDim2.fromOffset(72, 38),
	PALETTE.Obsidian,
	PALETTE.GraphiteHover,
	PALETTE.MutedText,
	PALETTE.Hairline
)

--// Dragging via UserInputService
do
	local dragging = false
	local dragOrigin, frameOrigin

	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragOrigin = input.Position
			frameOrigin = frame.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragOrigin
			frame.Position = UDim2.new(
				frameOrigin.X.Scale,
				frameOrigin.X.Offset + delta.X,
				frameOrigin.Y.Scale,
				frameOrigin.Y.Offset + delta.Y
			)
		end
	end)
end

--// Core Actions
local function setOffset(v)
	offset = v
	playTween(indicator, smooth, { BackgroundColor3 = v ~= 0 and PALETTE.NecroGreen or PALETTE.MutedText })
	refresh()
end

function add()
	local parsed = tonumber((box.Text:gsub("[,%s]", "")))
	if parsed then
		setOffset(offset + parsed)
	end
	box.Text = ""
end

addBtn.Activated:Connect(add)
resetBtn.Activated:Connect(function()
	setOffset(0)
end)

refresh()