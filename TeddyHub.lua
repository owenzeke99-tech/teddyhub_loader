local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer

local MAIN_SCRIPT_URL = "https://raw.githubusercontent.com/teddyhubdev/diepvy/refs/heads/main/TeddyHub.lua"
local GET_KEY_LINK = "https://link4m.org/vfWLQ9p"
local KEY_SAVE_FILE = "TeddyHub_SavedKey.json"
local KEY_TTL_SECONDS = 86400
local DEFAULT_NOTICE = "Enter your key to continue"

local function isValidKey(key)
	if type(key) ~= "string" then
		return false
	end

	key = key:match("^%s*(.-)%s*$")
	if #key < (#"TeddyHub" + #"hsk") then
		return false
	end

	return key:sub(1, 8) == "TeddyHub" and key:sub(-3) == "hsk"
end

local function loadMainScript()
	local ok, err = pcall(function()
		local source = game:HttpGet(MAIN_SCRIPT_URL)
		local fn = loadstring(source)
		if not fn then
			error("Failed to compile main script.")
		end
		fn()
	end)

	if not ok then
		warn("[Teddy Hub] Load error:", err)
	end
end

-- Auto-check saved key within expiration window (if executor supports file APIs)
local function getSavedKey()
	if typeof(isfile) == "function" and typeof(readfile) == "function" then
		local ok, raw = pcall(function()
			if isfile(KEY_SAVE_FILE) then
				return readfile(KEY_SAVE_FILE)
			end
			return nil
		end)
		if ok and type(raw) == "string" and raw ~= "" then
			local decodedOk, data = pcall(function()
				return HttpService:JSONDecode(raw)
			end)
			if decodedOk and type(data) == "table" then
				local savedKey = data.key
				local expiresAt = tonumber(data.expiresAt)
				if expiresAt and os.time() < expiresAt and isValidKey(savedKey) then
					return savedKey
				end
			end
		end
	end
	return nil
end

local function saveKey(key)
	if typeof(writefile) == "function" then
		pcall(function()
			local payload = HttpService:JSONEncode({
				key = key,
				expiresAt = os.time() + KEY_TTL_SECONDS
			})
			writefile(KEY_SAVE_FILE, payload)
		end)
	end
end

local savedKey = getSavedKey()
if savedKey and isValidKey(savedKey) then
	loadMainScript()
	return
end

-- Remove old GUI if present
local playerGui = player:WaitForChild("PlayerGui")
if playerGui:FindFirstChild("TeddyHubKeyGui") then
	playerGui.TeddyHubKeyGui:Destroy()
end

-- Create ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "TeddyHubKeyGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

-- Main Frame (Transparent Purple Glass)
local basePos = UDim2.new(0.5, -190, 0.5, -125)
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 380, 0, 250)
frame.Position = basePos
frame.BackgroundColor3 = Color3.fromRGB(36, 18, 62)
frame.BackgroundTransparency = 0.28
frame.BorderSizePixel = 0
frame.ClipsDescendants = true
frame.Parent = screenGui

local frameCorner = Instance.new("UICorner")
frameCorner.CornerRadius = UDim.new(0, 18)
frameCorner.Parent = frame

local frameGradient = Instance.new("UIGradient")
frameGradient.Rotation = 135
frameGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(88, 38, 155)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(48, 22, 86)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(26, 12, 48))
})
frameGradient.Parent = frame

local frameStroke = Instance.new("UIStroke")
frameStroke.Color = Color3.fromRGB(196, 140, 255)
frameStroke.Transparency = 0.35
frameStroke.Thickness = 1.6
frameStroke.Parent = frame

-- Title
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -32, 0, 42)
title.Position = UDim2.new(0, 16, 0, 18)
title.BackgroundTransparency = 1
title.Text = "Teddy Hub"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 28
title.Font = Enum.Font.GothamBlack
title.TextXAlignment = Enum.TextXAlignment.Center
title.Parent = frame

local titleGradient = Instance.new("UIGradient")
titleGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(218, 175, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(172, 110, 255))
})
titleGradient.Parent = title

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -32, 0, 18)
subtitle.Position = UDim2.new(0, 16, 0, 56)
subtitle.BackgroundTransparency = 1
subtitle.Text = "KEY VERIFICATION"
subtitle.TextColor3 = Color3.fromRGB(210, 175, 255)
subtitle.TextTransparency = 0.25
subtitle.TextSize = 11
subtitle.Font = Enum.Font.GothamBold
subtitle.TextXAlignment = Enum.TextXAlignment.Center
subtitle.Parent = frame

-- Key Input Container (clean, no inner border around text)
local keyBox = Instance.new("TextBox")
keyBox.Size = UDim2.new(1, -40, 0, 44)
keyBox.Position = UDim2.new(0, 20, 0, 88)
keyBox.BackgroundColor3 = Color3.fromRGB(20, 10, 36)
keyBox.BackgroundTransparency = 0.35
keyBox.BorderSizePixel = 0
keyBox.TextColor3 = Color3.fromRGB(245, 236, 255)
keyBox.PlaceholderText = "Enter your key here..."
keyBox.PlaceholderColor3 = Color3.fromRGB(178, 148, 218)
keyBox.Text = ""
keyBox.ClearTextOnFocus = false
keyBox.TextSize = 15
keyBox.Font = Enum.Font.GothamMedium
keyBox.Parent = frame

local boxCorner = Instance.new("UICorner")
boxCorner.CornerRadius = UDim.new(0, 12)
boxCorner.Parent = keyBox

-- Modern In-Menu Notification Toast
local toast = Instance.new("Frame")
toast.Size = UDim2.new(1, -40, 0, 32)
toast.Position = UDim2.new(0, 20, 0, 140)
toast.BackgroundColor3 = Color3.fromRGB(28, 14, 48)
toast.BackgroundTransparency = 0.35
toast.BorderSizePixel = 0
toast.Parent = frame

local toastCorner = Instance.new("UICorner")
toastCorner.CornerRadius = UDim.new(0, 10)
toastCorner.Parent = toast

local toastDot = Instance.new("Frame")
toastDot.Size = UDim2.new(0, 8, 0, 8)
toastDot.Position = UDim2.new(0, 12, 0.5, -4)
toastDot.BackgroundColor3 = Color3.fromRGB(190, 130, 255)
toastDot.BorderSizePixel = 0
toastDot.Parent = toast

local dotCorner = Instance.new("UICorner")
dotCorner.CornerRadius = UDim.new(1, 0)
dotCorner.Parent = toastDot

local toastText = Instance.new("TextLabel")
toastText.Size = UDim2.new(1, -34, 1, 0)
toastText.Position = UDim2.new(0, 28, 0, 0)
toastText.BackgroundTransparency = 1
toastText.Text = DEFAULT_NOTICE
toastText.TextColor3 = Color3.fromRGB(220, 200, 248)
toastText.TextSize = 12
toastText.Font = Enum.Font.GothamMedium
toastText.TextXAlignment = Enum.TextXAlignment.Left
toastText.TextTruncate = Enum.TextTruncate.AtEnd
toastText.Parent = toast

local toastId = 0
local function showMenuNotice(message, noticeType)
	toastId += 1
	local currentId = toastId

	local dotColor = Color3.fromRGB(190, 130, 255)
	local textColor = Color3.fromRGB(225, 208, 250)
	local bgColor = Color3.fromRGB(28, 14, 48)

	if noticeType == "error" then
		dotColor = Color3.fromRGB(255, 95, 130)
		textColor = Color3.fromRGB(255, 190, 205)
		bgColor = Color3.fromRGB(68, 18, 36)
	elseif noticeType == "success" then
		dotColor = Color3.fromRGB(105, 245, 170)
		textColor = Color3.fromRGB(205, 255, 228)
		bgColor = Color3.fromRGB(18, 56, 42)
	elseif noticeType == "info" then
		dotColor = Color3.fromRGB(150, 195, 255)
		textColor = Color3.fromRGB(215, 232, 255)
		bgColor = Color3.fromRGB(26, 26, 68)
	end

	toastText.Text = message
	toastText.TextColor3 = textColor
	toastDot.BackgroundColor3 = dotColor

	toast.Position = UDim2.new(0, 20, 0, 144)
	toast.BackgroundTransparency = 0.65
	TweenService:Create(toast, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Position = UDim2.new(0, 20, 0, 140),
		BackgroundColor3 = bgColor,
		BackgroundTransparency = 0.28
	}):Play()

	if noticeType ~= "success" then
		task.delay(3.5, function()
			if toastId == currentId and toast.Parent then
				toastText.Text = DEFAULT_NOTICE
				TweenService:Create(toast, TweenInfo.new(0.3), {
					BackgroundColor3 = Color3.fromRGB(28, 14, 48),
					BackgroundTransparency = 0.35
				}):Play()
				TweenService:Create(toastDot, TweenInfo.new(0.3), {
					BackgroundColor3 = Color3.fromRGB(190, 130, 255)
				}):Play()
				TweenService:Create(toastText, TweenInfo.new(0.3), {
					TextColor3 = Color3.fromRGB(220, 200, 248)
				}):Play()
			end
		end)
	end
end

-- Check Key Button
local checkBtn = Instance.new("TextButton")
checkBtn.Size = UDim2.new(0.5, -26, 0, 44)
checkBtn.Position = UDim2.new(0, 20, 0, 184)
checkBtn.BackgroundColor3 = Color3.fromRGB(142, 74, 245)
checkBtn.BackgroundTransparency = 0.12
checkBtn.BorderSizePixel = 0
checkBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
checkBtn.Text = "Check Key"
checkBtn.TextSize = 15
checkBtn.Font = Enum.Font.GothamBold
checkBtn.AutoButtonColor = false
checkBtn.Parent = frame

local checkCorner = Instance.new("UICorner")
checkCorner.CornerRadius = UDim.new(0, 12)
checkCorner.Parent = checkBtn

-- Get Key Button
local getKeyBtn = Instance.new("TextButton")
getKeyBtn.Size = UDim2.new(0.5, -26, 0, 44)
getKeyBtn.Position = UDim2.new(0.5, 6, 0, 184)
getKeyBtn.BackgroundColor3 = Color3.fromRGB(72, 34, 122)
getKeyBtn.BackgroundTransparency = 0.25
getKeyBtn.BorderSizePixel = 0
getKeyBtn.TextColor3 = Color3.fromRGB(240, 224, 255)
getKeyBtn.Text = "Get Key"
getKeyBtn.TextSize = 15
getKeyBtn.Font = Enum.Font.GothamBold
getKeyBtn.AutoButtonColor = false
getKeyBtn.Parent = frame

local getCorner = Instance.new("UICorner")
getCorner.CornerRadius = UDim.new(0, 12)
getCorner.Parent = getKeyBtn

local getStroke = Instance.new("UIStroke")
getStroke.Color = Color3.fromRGB(185, 130, 255)
getStroke.Transparency = 0.55
getStroke.Thickness = 1.2
getStroke.Parent = getKeyBtn

-- Smooth Hover Effects
local function bindHover(btn, normalTrans, hoverTrans)
	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = hoverTrans
		}):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = normalTrans
		}):Play()
	end)
end

bindHover(checkBtn, 0.12, 0.0)
bindHover(getKeyBtn, 0.25, 0.1)

-- Slower, Smooth Shake + Clear Text Simultaneously
local isShaking = false
local function shakeAndClear()
	if isShaking then
		return
	end
	isShaking = true

	-- Clear input immediately when shake starts
	keyBox.Text = ""

	TweenService:Create(frameStroke, TweenInfo.new(0.18), {
		Color = Color3.fromRGB(255, 100, 135),
		Transparency = 0.2
	}):Play()

	local offsets = {-10, 10, -7, 7, -4, 4, -2, 2, 0}
	for _, ox in ipairs(offsets) do
		local tween = TweenService:Create(
			frame,
			TweenInfo.new(0.085, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
			{ Position = UDim2.new(basePos.X.Scale, basePos.X.Offset + ox, basePos.Y.Scale, basePos.Y.Offset) }
		)
		tween:Play()
		tween.Completed:Wait()
	end

	TweenService:Create(frameStroke, TweenInfo.new(0.35), {
		Color = Color3.fromRGB(196, 140, 255),
		Transparency = 0.35
	}):Play()

	isShaking = false
end

-- Smooth Open Animation
frame.BackgroundTransparency = 1
frame.Size = UDim2.new(0, 340, 0, 224)
frame.Position = UDim2.new(0.5, -170, 0.5, -112)
TweenService:Create(frame, TweenInfo.new(0.32, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
	BackgroundTransparency = 0.28,
	Size = UDim2.new(0, 380, 0, 250),
	Position = basePos
}):Play()

-- Get Key Button Click
getKeyBtn.MouseButton1Click:Connect(function()
	if typeof(setclipboard) == "function" then
		pcall(setclipboard, GET_KEY_LINK)
		showMenuNotice("Key link copied to clipboard!", "info")
	else
		showMenuNotice("Link: " .. GET_KEY_LINK, "info")
	end
end)

-- Check Key Button Click
checkBtn.MouseButton1Click:Connect(function()
	local inputKey = keyBox.Text
	if isValidKey(inputKey) then
		local cleanKey = inputKey:match("^%s*(.-)%s*$")
		saveKey(cleanKey)
		showMenuNotice("Key verified! Loading Teddy Hub...", "success")

		task.wait(0.6)
		local closeTween = TweenService:Create(frame, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 350, 0, 230),
			Position = UDim2.new(0.5, -175, 0.5, -115)
		})
		closeTween:Play()
		closeTween.Completed:Wait()
		screenGui:Destroy()
		loadMainScript()
	else
		showMenuNotice("Invalid key! Please try again.", "error")
		task.spawn(shakeAndClear)
	end
end)
