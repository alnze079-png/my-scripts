-- 6n5 HUB | نظام متكامل + نافذة اقتراح أو بلاغ + إرسال إلى دسكورد

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

if PlayerGui:FindFirstChild("6n5_Hub_System") then
	PlayerGui:FindFirstChild("6n5_Hub_System"):Destroy()
end

-- ==========================================
-- 1. الإعدادات العامة (قابلة للتعديل مباشرة)
-- ==========================================
local Config = {
	Language = nil, -- "ar" أو "en"
	DiscordWebhookURL = "https://discord.com/api/webhooks/1579521275846463721/EOVuD2LYpuhf5CG5yOiceIXWA07uohi3tabXKe4vkXFeE5oBOj3xyIm8g5rrMFKA1NFU",

	-- Aimbot & Aimlock
	AimbotEnabled = false,
	AimlockEnabled = false,
	FOVRadius = 155,
	ShowFOV = true,
	ShowSnapLine = true,
	TargetPartMode = "Head", -- "Head", "Torso", "Arms", "Legs", "HeadAndTorso", "ArmAndLeg"
	TeamCheck = false,

	-- Camera Fly
	FlyEnabled = false,
	FlySpeed = 65,

	-- ESP
	ESP_EditableEnabled = false,
	ESP_AllEnabled = false,
	ESP_Settings = {
		ShowNames = true,
		ShowDistance = true,
		ShowBoxes = true,
		MaxDistance = 2500,
		BoxColor = Color3.fromRGB(220, 38, 38),
		TextColor = Color3.fromRGB(245, 245, 250)
	}
}

-- ==========================================
-- 2. قاموس النصوص (عربي / إنجليزي)
-- ==========================================
local Texts = {
	ar = {
		hubTitle = "6n5 HUB  |  النسخة الفاخرة",
		welcomeMsg = "سكربت 6n5 يرحب بك",
		on = "مفعّل",
		off = "معطّل",
		aimbot = "إيم بوت (خط أحمر + دائرة)",
		aimlock = "إيم لوك (قفل على الجزء المختار)",
		fly = "طيران بالكاميرا (بدون أزرار)",
		espEdit = "كشف الأماكن (قابل للتعديل)",
		espAll = "كشف الكل مباشرة (بدون تعديل)",
		targetPrefix = "مكان التصويب: ",
		tpBtn = "التنقل (عرض لاعبي الماب)",
		tpTo = "انتقال إلى: ",
		reportBtn = "اقتراح أو بلاغ",
		reportPrompt = "اذا عندك اقتراح او بلاغ على مشكله بسكربت اكتبها هنا",
		inputPlaceholder = "اكتب اقتراحك أو البلاغ هنا...",
		sendBtn = "ارسال",
		emptyError = "اكتب رسالتك أولاً قبل الإرسال.",
		noWebhookError = "لم يتم ضبط رابط Webhook في السكربت.",
		sentSuccess = "تم إرسال رسالتك إلى دسكورد بنجاح!",
		sentFail = "تعذر الإرسال، تحقق من الرابط أو المنفذ.",
		parts = {
			Head = "الرأس",
			Torso = "البطن",
			Arms = "اليد",
			Legs = "الرجل",
			HeadAndTorso = "الرأس والبطن",
			ArmAndLeg = "اليد والرجل"
		}
	},
	en = {
		hubTitle = "6n5 HUB  |  LUXURY EDITION",
		welcomeMsg = "6n5 Script welcomes you",
		on = "ON",
		off = "OFF",
		aimbot = "Aimbot (Red Line + Circle)",
		aimlock = "Aimlock (Lock Selected Part)",
		fly = "Camera Fly (No Extra Buttons)",
		espEdit = "ESP (Editable Config)",
		espAll = "ESP All (Instant Map Scan)",
		targetPrefix = "Target Part: ",
		tpBtn = "Teleport (Map Players)",
		tpTo = "Teleport to: ",
		reportBtn = "Suggestion or Report",
		reportPrompt = "If you have a suggestion or report a script issue, write it here",
		inputPlaceholder = "Write your suggestion or issue here...",
		sendBtn = "Send",
		emptyError = "Please write your message before sending.",
		noWebhookError = "Discord Webhook URL is not set in the script.",
		sentSuccess = "Sent to Discord successfully!",
		sentFail = "Failed to send. Check Webhook URL or executor.",
		parts = {
			Head = "Head",
			Torso = "Torso",
			Arms = "Arm",
			Legs = "Leg",
			HeadAndTorso = "Head & Torso",
			ArmAndLeg = "Arm & Leg"
		}
	}
}

local function T()
	return Texts[Config.Language or "ar"]
end

-- ==========================================
-- 3. دالة الإرسال إلى دسكورد (Discord Webhook)
-- ==========================================
local function sendToDiscord(messageText)
	local url = Config.DiscordWebhookURL
	if not url or url == "" or url == "PUT_YOUR_DISCORD_WEBHOOK_URL_HERE" then
		return false, T().noWebhookError
	end

	local payload = HttpService:JSONEncode({
		username = "6n5 HUB Reports",
		embeds = {{
			title = "📩 اقتراح أو بلاغ جديد من سكربت 6n5",
			color = 14163484,
			fields = {
				{
					name = "اللاعب",
					value = string.format("%s (@%s) | ID: %d", LocalPlayer.DisplayName, LocalPlayer.Name, LocalPlayer.UserId),
					inline = false
				},
				{
					name = "الماب (Place ID)",
					value = tostring(game.PlaceId),
					inline = true
				},
				{
					name = "الرسالة",
					value = messageText,
					inline = false
				}
			},
			footer = {
				text = "6n5 Script Feedback System"
			}
		}}
	})

	local reqFunc = (syn and syn.request) or http_request or request or (fluxus and fluxus.request)
	if reqFunc then
		local ok, res = pcall(function()
			return reqFunc({
				Url = url,
				Method = "POST",
				Headers = {
					["Content-Type"] = "application/json"
				},
				Body = payload
			})
		end)
		if ok and res and (res.StatusCode == 200 or res.StatusCode == 204) then
			return true, T().sentSuccess
		else
			return false, T().sentFail
		end
	end

	local okHttp = pcall(function()
		HttpService:PostAsync(url, payload, Enum.HttpContentType.ApplicationJson)
	end)
	if okHttp then
		return true, T().sentSuccess
	end

	return false, T().sentFail
end

-- ==========================================
-- 4. أدوات الرسم (Drawing API) للدائرة والخط الأحمر
-- ==========================================
local FOVCircle = Drawing.new("Circle")
FOVCircle.Visible = false
FOVCircle.Thickness = 2
FOVCircle.NumSides = 64
FOVCircle.Radius = Config.FOVRadius
FOVCircle.Color = Color3.fromRGB(255, 255, 255)
FOVCircle.Filled = false

local SnapLine = Drawing.new("Line")
SnapLine.Visible = false
SnapLine.Thickness = 2.5
SnapLine.Color = Color3.fromRGB(255, 0, 0)

-- ==========================================
-- 5. اختيار أجزاء الجسم والبحث عن الأهداف داخل الدائرة
-- ==========================================
local function getCandidateParts(character)
	if not character then return {} end
	local parts = {}

	local head = character:FindFirstChild("Head")
	local root = character:FindFirstChild("HumanoidRootPart")
	local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso") or root
	local arm = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm") or character:FindFirstChild("LeftHand") or character:FindFirstChild("Left Arm")
	local leg = character:FindFirstChild("RightFoot") or character:FindFirstChild("Right Leg") or character:FindFirstChild("LeftFoot") or character:FindFirstChild("Left Leg")

	local mode = Config.TargetPartMode
	if mode == "Head" and head then
		table.insert(parts, head)
	elseif mode == "Torso" and torso then
		table.insert(parts, torso)
	elseif mode == "Arms" and arm then
		table.insert(parts, arm)
	elseif mode == "Legs" and leg then
		table.insert(parts, leg)
	elseif mode == "HeadAndTorso" then
		if head then table.insert(parts, head) end
		if torso then table.insert(parts, torso) end
	elseif mode == "ArmAndLeg" then
		if arm then table.insert(parts, arm) end
		if leg then table.insert(parts, leg) end
	end

	if #parts == 0 and (head or root) then
		table.insert(parts, head or root)
	end

	return parts
end

local function isValidTarget(player)
	if player == LocalPlayer then return false end
	if Config.TeamCheck and LocalPlayer.Team and player.Team == LocalPlayer.Team then
		return false
	end
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	return char and hum and hum.Health > 0 and root ~= nil
end

local function getClosestTargetInCircle()
	local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
	local closestPart = nil
	local shortestDist = Config.FOVRadius

	for _, player in ipairs(Players:GetPlayers()) do
		if isValidTarget(player) then
			local parts = getCandidateParts(player.Character)
			for _, part in ipairs(parts) do
				local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
				if onScreen then
					local screenPoint = Vector2.new(screenPos.X, screenPos.Y)
					local distFromCenter = (screenPoint - center).Magnitude
					if distFromCenter <= Config.FOVRadius and distFromCenter < shortestDist then
						shortestDist = distFromCenter
						closestPart = part
					end
				end
			end
		end
	end

	return closestPart
end

local LockedPart = nil

if hookmetamethod then
	local oldNamecall
	oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
		local method = getnamecallmethod()
		if Config.AimbotEnabled and LockedPart and (method == "FireServer" or method == "InvokeServer") then
			local args = {...}
			for i, v in ipairs(args) do
				if typeof(v) == "Vector3" then
					args[i] = LockedPart.Position
				elseif typeof(v) == "CFrame" then
					args[i] = CFrame.new(LockedPart.Position)
				end
			end
			return oldNamecall(self, unpack(args))
		end
		return oldNamecall(self, ...)
	end)
end

-- ==========================================
-- 6. نظام الطيران المعتمد على اتجاه الكاميرا والحركة (بدون أزرار)
-- ==========================================
local flyBodyVelocity = nil
local flyBodyGyro = nil

local function setFlying(state)
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")

	if state and char and hum and root then
		hum.PlatformStand = true

		if not flyBodyVelocity then
			flyBodyVelocity = Instance.new("BodyVelocity")
			flyBodyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
			flyBodyVelocity.Velocity = Vector3.zero
			flyBodyVelocity.Parent = root
		end

		if not flyBodyGyro then
			flyBodyGyro = Instance.new("BodyGyro")
			flyBodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
			flyBodyGyro.P = 1e4
			flyBodyGyro.CFrame = Camera.CFrame
			flyBodyGyro.Parent = root
		end
	else
		if flyBodyVelocity then flyBodyVelocity:Destroy(); flyBodyVelocity = nil end
		if flyBodyGyro then flyBodyGyro:Destroy(); flyBodyGyro = nil end
		if hum then
			hum.PlatformStand = false
			hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
	end
end

-- ==========================================
-- 7. نظام كشف الأماكن (ESP: وضع قابل للتعديل + وضع الكل مباشرة)
-- ==========================================
local ESPCache = {}

local function clearESP(player)
	if ESPCache[player] then
		for _, obj in pairs(ESPCache[player]) do
			if typeof(obj) == "Instance" then
				obj:Destroy()
			elseif obj and obj.Remove then
				obj:Remove()
			end
		end
		ESPCache[player] = nil
	end
end

local function updateESP()
	local anyESP = Config.ESP_EditableEnabled or Config.ESP_AllEnabled
	if not anyESP then
		for player in pairs(ESPCache) do
			clearESP(player)
		end
		return
	end

	local showNames = Config.ESP_AllEnabled and true or Config.ESP_Settings.ShowNames
	local showDist = Config.ESP_AllEnabled and true or Config.ESP_Settings.ShowDistance
	local showBoxes = Config.ESP_AllEnabled and true or Config.ESP_Settings.ShowBoxes
	local maxDist = Config.ESP_AllEnabled and 999999 or Config.ESP_Settings.MaxDistance
	local boxColor = Config.ESP_AllEnabled and Color3.fromRGB(255, 45, 45) or Config.ESP_Settings.BoxColor
	local textColor = Config.ESP_AllEnabled and Color3.fromRGB(255, 255, 255) or Config.ESP_Settings.TextColor

	local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			local char = player.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local head = char and char:FindFirstChild("Head")
			local hum = char and char:FindFirstChildOfClass("Humanoid")

			if char and root and head and hum and hum.Health > 0 then
				local dist = myRoot and (myRoot.Position - root.Position).Magnitude or 0
				local pos, onScreen = Camera:WorldToViewportPoint(root.Position)

				if onScreen and dist <= maxDist then
					if not ESPCache[player] then
						ESPCache[player] = {
							Box = Drawing.new("Square"),
							Label = Drawing.new("Text")
						}
						ESPCache[player].Box.Thickness = 1.6
						ESPCache[player].Box.Filled = false
						ESPCache[player].Label.Center = true
						ESPCache[player].Label.Outline = true
						ESPCache[player].Label.Size = 14
					end

					local box = ESPCache[player].Box
					local label = ESPCache[player].Label

					local height = math.clamp(2200 / math.max(pos.Z, 1), 24, 180)
					local width = height * 0.65

					box.Visible = showBoxes
					box.Color = boxColor
					box.Size = Vector2.new(width, height)
					box.Position = Vector2.new(pos.X - width / 2, pos.Y - height / 2)

					local infoParts = {}
					if showNames then table.insert(infoParts, player.DisplayName) end
					if showDist then table.insert(infoParts, math.floor(dist) .. "m") end

					label.Visible = (#infoParts > 0)
					label.Color = textColor
					label.Text = table.concat(infoParts, " | ")
					label.Position = Vector2.new(pos.X, pos.Y - height / 2 - 18)
				else
					clearESP(player)
				end
			else
				clearESP(player)
			end
		end
	end
end

Players.PlayerRemoving:Connect(clearESP)

-- ==========================================
-- 8. الحلقة الرئيسية (RenderStepped)
-- ==========================================
RunService.RenderStepped:Connect(function()
	local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

	FOVCircle.Radius = Config.FOVRadius
	FOVCircle.Position = center
	FOVCircle.Visible = Config.ShowFOV and (Config.AimbotEnabled or Config.AimlockEnabled)

	local targetPart = getClosestTargetInCircle()
	LockedPart = targetPart

	if Config.AimbotEnabled and Config.ShowSnapLine and targetPart then
		local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
		if onScreen then
			SnapLine.Visible = true
			SnapLine.From = center
			SnapLine.To = Vector2.new(screenPos.X, screenPos.Y)
		else
			SnapLine.Visible = false
		end
	else
		SnapLine.Visible = false
	end

	if Config.AimlockEnabled and targetPart then
		Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, targetPart.Position)
	end

	if Config.FlyEnabled then
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")

		if char and hum and root then
			if not flyBodyVelocity then setFlying(true) end

			local moveDir = hum.MoveDirection
			local desiredVelocity = Vector3.zero

			if moveDir.Magnitude > 0.05 then
				local camLook = Camera.CFrame.LookVector
				local camRight = Camera.CFrame.RightVector
				local relForward = root.CFrame.LookVector:Dot(moveDir)
				local relRight = root.CFrame.RightVector:Dot(moveDir)

				local dir = (camLook * relForward + camRight * relRight)
				if dir.Magnitude > 0 then
					desiredVelocity = dir.Unit * Config.FlySpeed
				end
			end

			flyBodyVelocity.Velocity = desiredVelocity
			flyBodyGyro.CFrame = CFrame.lookAt(root.Position, root.Position + Camera.CFrame.LookVector)
		end
	else
		if flyBodyVelocity or flyBodyGyro then
			setFlying(false)
		end
	end

	updateESP()
end)

-- ==========================================
-- 9. واجهة المستخدم الفخمة + الترحيب + الاقتراح/البلاغ
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "6n5_Hub_System"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local function addLuxuryStyle(guiObj, cornerRadius, strokeColor, strokeThickness)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, cornerRadius or 12)
	corner.Parent = guiObj

	if strokeColor then
		local stroke = Instance.new("UIStroke")
		stroke.Color = strokeColor
		stroke.Thickness = strokeThickness or 1.2
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = guiObj
	end
end

local function showCreepyWelcomeBox()
	local box = Instance.new("Frame")
	box.Size = UDim2.new(0, 195, 0, 145)
	box.Position = UDim2.new(1, -212, 1, -162)
	box.BackgroundColor3 = Color3.fromRGB(12, 10, 14)
	box.BorderSizePixel = 0
	box.Parent = ScreenGui
	addLuxuryStyle(box, 10, Color3.fromRGB(190, 20, 28), 2)

	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 10, 14)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 10, 12))
	})
	grad.Rotation = 45
	grad.Parent = box

	local tag = Instance.new("TextLabel")
	tag.Size = UDim2.new(1, -16, 0, 24)
	tag.Position = UDim2.new(0, 8, 0, 10)
	tag.BackgroundTransparency = 1
	tag.Text = "☠  6n5  ☠"
	tag.TextColor3 = Color3.fromRGB(220, 35, 45)
	tag.Font = Enum.Font.Arcade
	tag.TextSize = 15
	tag.Parent = box

	local msg = Instance.new("TextLabel")
	msg.Size = UDim2.new(1, -16, 1, -44)
	msg.Position = UDim2.new(0, 8, 0, 36)
	msg.BackgroundTransparency = 1
	msg.Text = T().welcomeMsg
	msg.TextColor3 = Color3.fromRGB(235, 225, 228)
	msg.Font = Enum.Font.GothamBold
	msg.TextSize = 15
	msg.TextWrapped = true
	msg.Parent = box

	task.spawn(function()
		for _ = 1, 3 do
			if not box.Parent then break end
			box.BackgroundColor3 = Color3.fromRGB(48, 8, 12)
			task.wait(0.11)
			box.BackgroundColor3 = Color3.fromRGB(12, 10, 14)
			task.wait(0.11)
		end
		task.wait(3.2)
		if box.Parent then
			local tween = TweenService:Create(box, TweenInfo.new(0.5), {Position = UDim2.new(1, 220, 1, -162)})
			tween:Play()
			tween.Completed:Wait()
			box:Destroy()
		end
	end)
end

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 290, 0, 425)
MainFrame.Position = UDim2.new(0.04, 0, 0.15, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Visible = false
MainFrame.Parent = ScreenGui
addLuxuryStyle(MainFrame, 16, Color3.fromRGB(115, 85, 210), 1.5)

local mainGrad = Instance.new("UIGradient")
mainGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 26, 38)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 15, 22))
})
mainGrad.Rotation = 90
mainGrad.Parent = MainFrame

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, -16, 0, 42)
Header.Position = UDim2.new(0, 8, 0, 8)
Header.BackgroundColor3 = Color3.fromRGB(28, 31, 44)
Header.BorderSizePixel = 0
Header.Parent = MainFrame
addLuxuryStyle(Header, 12, Color3.fromRGB(140, 105, 240), 1)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -12, 1, 0)
TitleLabel.Position = UDim2.new(0, 6, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = ""
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 14
TitleLabel.Parent = Header

local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -16, 1, -60)
Scroll.Position = UDim2.new(0, 8, 0, 56)
Scroll.BackgroundTransparency = 1
Scroll.ScrollBarThickness = 4
Scroll.ScrollBarImageColor3 = Color3.fromRGB(140, 105, 240)
Scroll.CanvasSize = UDim2.new(0, 0, 0, 680)
Scroll.Parent = MainFrame

local UIList = Instance.new("UIListLayout")
UIList.Padding = UDim.new(0, 8)
UIList.Parent = Scroll

local ReportModal = Instance.new("Frame")
ReportModal.Size = UDim2.new(0, 310, 0, 235)
ReportModal.Position = UDim2.new(0.5, -155, 0.5, -117.5)
ReportModal.BackgroundColor3 = Color3.fromRGB(18, 20, 30)
ReportModal.BorderSizePixel = 0
ReportModal.Visible = false
ReportModal.ZIndex = 20
ReportModal.Parent = ScreenGui
addLuxuryStyle(ReportModal, 16, Color3.fromRGB(165, 115, 255), 1.8)

local ReportPromptLabel = Instance.new("TextLabel")
ReportPromptLabel.Size = UDim2.new(1, -24, 0, 52)
ReportPromptLabel.Position = UDim2.new(0, 12, 0, 12)
ReportPromptLabel.BackgroundTransparency = 1
ReportPromptLabel.Text = ""
ReportPromptLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
ReportPromptLabel.Font = Enum.Font.GothamBold
ReportPromptLabel.TextSize = 13
ReportPromptLabel.TextWrapped = true
ReportPromptLabel.ZIndex = 21
ReportModal.Parent = ReportModal

local ReportInputBox = Instance.new("TextBox")
ReportInputBox.Size = UDim2.new(1, -24, 0, 88)
ReportInputBox.Position = UDim2.new(0, 12, 0, 72)
ReportInputBox.BackgroundColor3 = Color3.fromRGB(11, 13, 20)
ReportInputBox.Text = ""
ReportInputBox.PlaceholderText = ""
ReportInputBox.PlaceholderColor3 = Color3.fromRGB(130, 138, 165)
ReportInputBox.TextColor3 = Color3.fromRGB(255, 255, 255)
ReportInputBox.Font = Enum.Font.Gotham
ReportInputBox.TextSize = 12
ReportInputBox.MultiLine = true
ReportInputBox.ClearTextOnFocus = false
ReportInputBox.TextWrapped = true
ReportInputBox.TextYAlignment = Enum.TextYAlignment.Top
ReportInputBox.ZIndex = 21
ReportInputBox.Parent = ReportModal
addLuxuryStyle(ReportInputBox, 11, Color3.fromRGB(95, 105, 155), 1.2)

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -24, 0, 20)
StatusLabel.Position = UDim2.new(0, 12, 0, 164)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = ""
StatusLabel.TextColor3 = Color3.fromRGB(255, 180, 70)
StatusLabel.Font = Enum.Font.GothamSemibold
StatusLabel.TextSize = 11
StatusLabel.ZIndex = 21
ReportModal.Parent = ReportModal

local SendReportBtn = Instance.new("TextButton")
SendReportBtn.Size = UDim2.new(1, -24, 0, 36)
SendReportBtn.Position = UDim2.new(0, 12, 1, -46)
SendReportBtn.BackgroundColor3 = Color3.fromRGB(65, 125, 220)
SendReportBtn.Text = ""
SendReportBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SendReportBtn.Font = Enum.Font.GothamBold
SendReportBtn.TextSize = 13
SendReportBtn.ZIndex = 21
SendReportBtn.Parent = ReportModal
addLuxuryStyle(SendReportBtn, 11, Color3.fromRGB(130, 180, 255), 1.2)

local refreshAllLabels

local function createLuxuryToggle(getLabelFunc, initial, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 38)
	btn.BackgroundColor3 = initial and Color3.fromRGB(34, 128, 82) or Color3.fromRGB(32, 36, 50)
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 12
	btn.AutoButtonColor = true
	btn.Parent = Scroll
	addLuxuryStyle(btn, 11, initial and Color3.fromRGB(70, 210, 130) or Color3.fromRGB(75, 82, 110), 1)

	local state = initial
	local function refreshText()
		btn.BackgroundColor3 = state and Color3.fromRGB(34, 128, 82) or Color3.fromRGB(32, 36, 50)
		btn.Text = getLabelFunc() .. ": " .. (state and T().on or T().off)
	end

	btn.MouseButton1Click:Connect(function()
		state = not state
		refreshText()
		callback(state)
	end)

	return refreshText
end

local r1 = createLuxuryToggle(function() return T().aimbot end, Config.AimbotEnabled, function(v) Config.AimbotEnabled = v end)
local r2 = createLuxuryToggle(function() return T().aimlock end, Config.AimlockEnabled, function(v) Config.AimlockEnabled = v end)
local r3 = createLuxuryToggle(function() return T().fly end, Config.FlyEnabled, function(v) setFlying(v) end)
local r4 = createLuxuryToggle(function() return T().espEdit end, Config.ESP_EditableEnabled, function(v) Config.ESP_EditableEnabled = v end)
local r5 = createLuxuryToggle(function() return T().espAll end, Config.ESP_AllEnabled, function(v) Config.ESP_AllEnabled = v end)

local partOrder = {"Head", "Torso", "Arms", "Legs", "HeadAndTorso", "ArmAndLeg"}
local partIdx = 1

local PartBtn = Instance.new("TextButton")
PartBtn.Size = UDim2.new(1, 0, 0, 38)
PartBtn.BackgroundColor3 = Color3.fromRGB(48, 56, 92)
PartBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
PartBtn.Font = Enum.Font.GothamSemibold
PartBtn.TextSize = 12
PartBtn.Parent = Scroll
addLuxuryStyle(PartBtn, 11, Color3.fromRGB(110, 130, 220), 1)

local function refreshPartBtn()
	local key = partOrder[partIdx]
	PartBtn.Text = T().targetPrefix .. (T().parts[key] or key)
end

PartBtn.MouseButton1Click:Connect(function()
	partIdx = (partIdx % #partOrder) + 1
	Config.TargetPartMode = partOrder[partIdx]
	refreshPartBtn()
end)

local TpListFrame = Instance.new("Frame")
TpListFrame.Size = UDim2.new(1, 0, 0, 150)
TpListFrame.Visible = false
TpListFrame.BackgroundColor3 = Color3.fromRGB(14, 16, 23)
TpListFrame.Parent = Scroll
addLuxuryStyle(TpListFrame, 11, Color3.fromRGB(130, 85, 220), 1.2)

local TpScroll = Instance.new("ScrollingFrame")
TpScroll.Size = UDim2.new(1, -8, 1, -8)
TpScroll.Position = UDim2.new(0, 4, 0, 4)
TpScroll.BackgroundTransparency = 1
TpScroll.ScrollBarThickness = 3
TpScroll.Parent = TpListFrame

local TpLayout = Instance.new("UIListLayout")
TpLayout.Padding = UDim.new(0, 5)
TpLayout.Parent = TpScroll

local function refreshTeleportList()
	for _, child in ipairs(TpScroll:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end

	local count = 0
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			count += 1
			local pBtn = Instance.new("TextButton")
			pBtn.Size = UDim2.new(1, 0, 0, 30)
			pBtn.BackgroundColor3 = Color3.fromRGB(38, 42, 62)
			pBtn.Text = T().tpTo .. plr.DisplayName
			pBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			pBtn.Font = Enum.Font.Gotham
			pBtn.TextSize = 11
			pBtn.Parent = TpScroll
			addLuxuryStyle(pBtn, 8, Color3.fromRGB(95, 105, 150), 1)

			pBtn.MouseButton1Click:Connect(function()
				local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
				local targetRoot = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
				if myRoot and targetRoot then
					myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
				end
			end)
		end
	end
	TpScroll.CanvasSize = UDim2.new(0, 0, 0, count * 35)
end

local TpToggleBtn = Instance.new("TextButton")
TpToggleBtn.Size = UDim2.new(1, 0, 0, 40)
TpToggleBtn.BackgroundColor3 = Color3.fromRGB(85, 48, 145)
TpToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
TpToggleBtn.Font = Enum.Font.GothamBold
TpToggleBtn.TextSize = 12
TpToggleBtn.Parent = Scroll
addLuxuryStyle(TpToggleBtn, 11, Color3.fromRGB(165, 115, 255), 1.2)

TpToggleBtn.MouseButton1Click:Connect(function()
	TpListFrame.Visible = not TpListFrame.Visible
	if TpListFrame.Visible then
		refreshTeleportList()
	end
end)

local ReportOpenBtn = Instance.new("TextButton")
ReportOpenBtn.Size = UDim2.new(1, 0, 0, 40)
ReportOpenBtn.BackgroundColor3 = Color3.fromRGB(145, 45, 75)
ReportOpenBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ReportOpenBtn.Font = Enum.Font.GothamBold
ReportOpenBtn.TextSize = 12
ReportOpenBtn.Parent = Scroll
addLuxuryStyle(ReportOpenBtn, 11, Color3.fromRGB(240, 105, 145), 1.2)

ReportOpenBtn.MouseButton1Click:Connect(function()
	StatusLabel.Text = ""
	ReportInputBox.Text = ""
	MainFrame.Visible = false
	ReportModal.Visible = true
end)

SendReportBtn.MouseButton1Click:Connect(function()
	local text = ReportInputBox.Text
	if not text or text:match("^%s*$") then
		StatusLabel.TextColor3 = Color3.fromRGB(255, 95, 95)
		StatusLabel.Text = T().emptyError
		return
	end

	SendReportBtn.Active = false
	StatusLabel.TextColor3 = Color3.fromRGB(255, 200, 80)
	StatusLabel.Text = "..."

	local ok, resultMsg = sendToDiscord(text)
	SendReportBtn.Active = true

	if ok then
		StatusLabel.TextColor3 = Color3.fromRGB(90, 235, 140)
		StatusLabel.Text = resultMsg
		task.wait(0.8)
		ReportInputBox.Text = ""
		StatusLabel.Text = ""
		ReportModal.Visible = false
		MainFrame.Visible = true
	else
		StatusLabel.TextColor3 = Color3.fromRGB(255, 95, 95)
		StatusLabel.Text = resultMsg
	end
end)

refreshAllLabels = function()
	TitleLabel.Text = T().hubTitle
	TpToggleBtn.Text = T().tpBtn
	ReportOpenBtn.Text = T().reportBtn
	ReportPromptLabel.Text = T().reportPrompt
	ReportInputBox.PlaceholderText = T().inputPlaceholder
	SendReportBtn.Text = T().sendBtn
	r1()
	r2()
	r3()
	r4()
	r5()
	refreshPartBtn()
	if TpListFrame.Visible then
		refreshTeleportList()
	end
end

-- ==========================================
-- 10. شاشة اختيار اللغة عند بدء التشغيل (عربي / إنجليزي)
-- ==========================================
local LangBackdrop = Instance.new("Frame")
LangBackdrop.Size = UDim2.new(1, 0, 1, 0)
LangBackdrop.BackgroundColor3 = Color3.fromRGB(8, 9, 14)
LangBackdrop.BackgroundTransparency = 0.25
LangBackdrop.BorderSizePixel = 0
LangBackdrop.Parent = ScreenGui

local LangCard = Instance.new("Frame")
LangCard.Size = UDim2.new(0, 300, 0, 195)
LangCard.Position = UDim2.new(0.5, -150, 0.5, -97.5)
LangCard.BackgroundColor3 = Color3.fromRGB(20, 22, 32)
LangCard.BorderSizePixel = 0
LangCard.Parent = LangBackdrop
addLuxuryStyle(LangCard, 16, Color3.fromRGB(140, 105, 240), 1.8)

local LangTitle = Instance.new("TextLabel")
LangTitle.Size = UDim2.new(1, -20, 0, 55)
LangTitle.Position = UDim2.new(0, 10, 0, 12)
LangTitle.BackgroundTransparency = 1
LangTitle.Text = "اختر اللغة / Choose Language"
LangTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
LangTitle.Font = Enum.Font.GothamBold
LangTitle.TextSize = 16
LangTitle.Parent = LangCard

local ArBtn = Instance.new("TextButton")
ArBtn.Size = UDim2.new(0.44, 0, 0, 44)
ArBtn.Position = UDim2.new(0.04, 0, 0.58, 0)
ArBtn.BackgroundColor3 = Color3.fromRGB(45, 95, 185)
ArBtn.Text = "العربية"
ArBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ArBtn.Font = Enum.Font.GothamBold
ArBtn.TextSize = 14
ArBtn.Parent = LangCard
addLuxuryStyle(ArBtn, 12, Color3.fromRGB(110, 165, 255), 1.2)

local EnBtn = Instance.new("TextButton")
EnBtn.Size = UDim2.new(0.44, 0, 0, 44)
EnBtn.Position = UDim2.new(0.52, 0, 0.58, 0)
EnBtn.BackgroundColor3 = Color3.fromRGB(125, 45, 75)
EnBtn.Text = "English"
EnBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
EnBtn.Font = Enum.Font.GothamBold
EnBtn.TextSize = 14
EnBtn.Parent = LangCard
addLuxuryStyle(EnBtn, 12, Color3.fromRGB(235, 100, 140), 1.2)

local function selectLanguage(langCode)
	Config.Language = langCode
	refreshAllLabels()
	LangBackdrop:Destroy()
	MainFrame.Visible = true
	showCreepyWelcomeBox()
end

ArBtn.MouseButton1Click:Connect(function()
	selectLanguage("ar")
end)

EnBtn.MouseButton1Click:Connect(function()
	selectLanguage("en")
end)
