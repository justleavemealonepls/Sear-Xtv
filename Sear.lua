if _G.SearGUILoaded then return end
_G.SearGUILoaded = true

local SearVersion = "b.939"
local GuiTitle = "Sear Xtv | Beta Version [" .. SearVersion .. "]"

cloneref = cloneref or function(o) return o end
getcustomasset = getcustomasset or getsynasset
gethiddengui = get_hidden_gui or gethui

local Debris = cloneref(game:GetService("Debris"))
local CoreGui = cloneref(game:GetService("CoreGui"))
local Players = cloneref(game:GetService("Players"))
local RunService = cloneref(game:GetService("RunService"))
local StarterGui = cloneref(game:GetService("StarterGui"))
local GuiService = cloneref(game:GetService("GuiService"))
local HttpService = cloneref(game:GetService("HttpService"))
local TextService = cloneref(game:GetService("TextService"))
local TweenService = cloneref(game:GetService("TweenService"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local MarketplaceService = cloneref(game:GetService("MarketplaceService"))

local Player = Players.LocalPlayer
local Camera = workspace.CurrentCamera
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	local newCamera = workspace.CurrentCamera
	if newCamera ~= nil then
		Camera = newCamera
	end
end)

local function isInLillaGame()
	local ok, info = pcall(function()
		return MarketplaceService:GetProductInfo(game.PlaceId)
	end)
	if ok and type(info) == "table" and type(info.Name) == "string" then
		if info.Name:lower():find("lilla", 1, true) then
			return true
		end
	end
	local gameNameOk, gameName = pcall(function()
		return game.Name
	end)
	if gameNameOk and type(gameName) == "string" and gameName:lower():find("lilla", 1, true) then
		return true
	end
	return false
end

local IsLillaGame = isInLillaGame()

local Util = {}
Util.RandomString = function(length)
	length = length or math.random(32, 256)
	local str = ""
	for _ = 1, length do
		str ..= string.char(math.random(32, 126))
	end
	return str
end
Util.Notify = function(text)
	StarterGui:SetCore("SendNotification", {
		Title = "Sear",
		Text = text,
		Duration = 5
	})
end
Util._scrsiz = Vector2.new(512, 512)
Util.GetScreenSize = function()
	if Camera ~= nil then
		Util._scrsiz = Camera.ViewportSize
	end
	return Util._scrsiz
end
Util.LoopedHSV = function(h, s, v)
	h %= 1
	s = math.clamp(s, 0, 1)
	v = math.clamp(v, 0, 1)
	return Color3.fromHSV(h, s, v)
end
Util.Instance = function(cl, p)
	local i = Instance.new(cl)
	i.Name = Util.RandomString()
	i.Parent = p
	return i
end
Util.LinkDestroyI2C = function(a, b)
	a.Destroying:Once(function()
		b:Disconnect()
	end)
end
Util.LinkDestroyI2I = function(a, b)
	Util.LinkDestroyI2C(b, a.Destroying:Once(function()
		task.defer(b.Destroy, b)
	end))
end
Util.IsGuiVisible = function(guiObject)
	if not guiObject or not guiObject:IsA("GuiObject") then return false end
	while guiObject do
		if not guiObject.Visible then
			return false
		end
		guiObject = guiObject:FindFirstAncestorWhichIsA("GuiObject")
	end
	return true
end
Util.UDim2ToVector2Scale = function(x)
	return Vector2.new(x.X.Scale, x.Y.Scale)
end
Util.UDim2ToVector2Offset = function(x)
	return Vector2.new(x.X.Offset, x.Y.Offset)
end
Util.Vector2ToUDim2Scale = function(x)
	return UDim2.fromScale(x.X, x.Y)
end
Util.Vector2ToUDim2Offset = function(x)
	return UDim2.fromOffset(x.X, x.Y)
end
Util.ForceTextSize = function(inst)
	if inst:IsA("TextLabel") then
		local original = inst.TextSize
		local conn
		conn = RunService.PreRender:Connect(function()
			local size = GuiService.PreferredTextSize.Name
			if size == "Medium" then
				inst.TextSize = original
			elseif size == "Large" then
				inst.TextSize = original - 4
			elseif size == "Larger" then
				inst.TextSize = original - 9
			elseif size == "Largest" then
				inst.TextSize = original - 14
			end
		end)
		Util.LinkDestroyI2C(inst, conn)
	end
end
Util.GetCDNAsset = function(filename)
	local path = "SearReanim/Assets/" .. filename
	local s, id = pcall(isfile, path)
	if s and id then
		s, id = pcall(getcustomasset, path)
		if s then return id end
	end
	return ""
end
Util.MakeTriforce = function(tris, color, dur)
	dur = dur or 8
	local function CreateTriangle(parent, radius, width, rotation, color)
		local height = (math.sqrt(3) / 2) * width
		local pivot = Util.Instance("Frame", parent)
		pivot.AnchorPoint = Vector2.new(0.5, 0.5)
		pivot.Position = UDim2.new(0.5, 0, 0.5, 0)
		pivot.Size = UDim2.new(1, 0, 1, 0)
		pivot.BackgroundTransparency = 1
		pivot.BorderSizePixel = 0
		pivot.Rotation = rotation
		local tri = Util.Instance("ImageLabel", pivot)
		tri.AnchorPoint = Vector2.new(0.5, 1)
		tri.Position = UDim2.new(0.5, 0, 0.5 - radius, 0)
		tri.Size = UDim2.new(width, 0, height, 0)
		tri.BackgroundTransparency = 1
		tri.BorderSizePixel = 0
		tri.Image = Util.GetCDNAsset("letriangul.graphic.png")
		local grey = math.max(color.R, color.G, color.B) * 0.5
		tri.ImageColor3 = Color3.new(grey, grey, grey)
		TweenService:Create(tri, TweenInfo.new(dur, Enum.EasingStyle.Linear), {
			ImageColor3 = color
		}):Play()
	end
	local radius = 0.1
	local pivot = Util.Instance("Frame")
	pivot.AnchorPoint = Vector2.new(0.5, 0.5)
	pivot.Position = UDim2.new(0.5, 0, 0.5, 0)
	pivot.BackgroundTransparency = 1
	pivot.BorderSizePixel = 0
	local width = 2 * radius * math.sin(math.pi / tris) * 2
	for i = 1, tris do
		CreateTriangle(pivot, radius, width, (i / tris) * 360, color)
	end
	return pivot
end
Util.MakeText = function(text)
	text = text:upper()
	local ls = "BCDEIKOPQRSTUVYZ\\_`N^MJ"
	local lt = ""
	lt ..= "DDDDD@DFF@@@@@FSFSFSF@@@@@@@@@@@@@@EMMUKKTDD@@@@@DEEEEEDDBBBBBD@@@@@@@@@@@@@@@@@@@DE@@@G@@@@@@@@@DABBDEEI"
	lt ..= "GJJJJJGDVDDDDSGJAGIISRAAGAARWJJSAAASIIRAARGIIRJJGSAABBDDGJJGJJGGJJHAAG"
	lt ..= "@DD@DD@@DD@DE@@BDEDB@@@G@G@@@EDBDE@GJABD@D@@@@@@@"
	lt ..= "DFJSJJJRJJRJJRGJIIIJGRJJJJJRSIIRIISSIIRIIIHIILJJHJJJSJJJGDDDDDGAAAAAJHJKMOMKJIIIIIISJQNJJJJJJPNLJJGJJJJJGRJJRIIIGJJJNGCRJJRMKJGJIGAJGSDDDDDDJJJJJJGJJJJJFDJJJNQJJJJFDFJJJJFDDDDSABDEIS"
	local pixs = {}
	local totalsize = 0
	for i = 0, 6 do
		local row = {}
		for j = 1, text:len() do
			local c = text:byte(j, j)
			local w = 0
			if c ~= 0x20 then
				local k = (c - 33) * 7 + i
				w = lt:byte(k + 1, k + 1)
				if w ~= nil and w > 64 then
					w = ls:byte(w - 64, w - 64) - 65
				else
					w = 0
				end
			end
			for k = 0, 5 do
				local h = (j - 1) * 6 + (4 - k)
				totalsize = math.max(totalsize, h + 1)
				local p = (w // math.pow(2, k)) % 2
				if p > 0 then
					row[h] = true
				end
			end
		end
		pixs[i] = row
	end
	local pivot = Util.Instance("Frame")
	pivot.AnchorPoint = Vector2.new(0.5, 0.5)
	pivot.Position = UDim2.new(0.5, 0, 0.5, 0)
	pivot.Size = UDim2.new(0, totalsize, 0, 7)
	pivot.BackgroundTransparency = 1
	pivot.BorderSizePixel = 0
	for i = 0, 6 do
		local row = pixs[i]
		local olde = nil
		local olds = 0
		for j = 0, totalsize - 1 do
			local pix = row[j]
			if pix == true then
				if olde ~= nil then
					olds += 1
					olde.Size = UDim2.new(olds / totalsize, 0, 1 / 7, 0)
				else
					olde = Util.Instance("Frame", pivot)
					olde.AnchorPoint = Vector2.new(0, 0)
					olde.Position = UDim2.new(j / totalsize, 0, i / 7, 0)
					olde.Size = UDim2.new(1 / totalsize, 0, 1 / 7, 0)
					olde.BackgroundTransparency = 1
					olde.BorderSizePixel = 0
					olds = 1
				end
			else
				olde = nil
				olds = 0
			end
		end
	end
	return pivot
end
Util.SetTextColor = function(text, color, tran)
	for _, v in text:GetChildren() do
		v.BackgroundColor3 = color
		v.BackgroundTransparency = tran
	end
end

local SCREENGUI = Util.Instance("ScreenGui")
SCREENGUI.IgnoreGuiInset = true
SCREENGUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
SCREENGUI.ClipToDeviceSafeArea = false
SCREENGUI.ResetOnSpawn = false
SCREENGUI.ScreenInsets = Enum.ScreenInsets.None
SCREENGUI.DisplayOrder = 2147483647
if gethiddengui then
	SCREENGUI.Parent = gethiddengui()
else
	SCREENGUI.Parent = CoreGui
end

local UIMainFrame = Util.Instance("Frame", SCREENGUI)
UIMainFrame.AnchorPoint = Vector2.new(0, 0)
UIMainFrame.Position = UDim2.new(0, 0, 0, 0)
UIMainFrame.Size = UDim2.new(1, 0, 1, 0)
UIMainFrame.BackgroundColor3 = Color3.new(0, 0, 0)
UIMainFrame.BackgroundTransparency = 1
UIMainFrame.BorderSizePixel = 0
UIMainFrame.ZIndex = 2147483647

local UISound = {}
UISound.Click = Util.Instance("Sound", UIMainFrame)
UISound.Click.SoundId = "rbxassetid://118806752369227"
UISound.Click.Volume = 1
UISound.Click.PlaybackSpeed = 1

local StylizedObjs = {}
local function Stylize(obj, options)
	options = options or {}
	Util.Instance("UICorner", obj).CornerRadius = UDim.new(0, 5)
	local Out = Util.Instance("UIStroke", obj)
	Out.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	Out.Color = Color3.new(1, 1, 1)
	Out.LineJoinMode = Enum.LineJoinMode.Round
	Out.Thickness = 1
	Out.Transparency = 0
	Out.Enabled = true
	obj.BackgroundColor3 = Color3.new(0, 0, 0)
	local Glos = {}
	if options.Glow == true then
		local GloF = Util.Instance("Frame", UIMainFrame)
		Util.LinkDestroyI2I(obj, GloF)
		GloF.Interactable = false
		GloF.BackgroundTransparency = 1
		local function update()
			GloF.AnchorPoint = obj.AnchorPoint
			GloF.Position = obj.Position - Util.Vector2ToUDim2Offset((obj.AnchorPoint * 2 - Vector2.one) * 5)
			GloF.Size = obj.Size - UDim2.fromOffset(10, 10)
			GloF.Visible = obj.Visible
			GloF.ZIndex = obj.ZIndex - 2
		end
		update()
		obj.Changed:Connect(update)
		local tex = Util.GetCDNAsset("lightinursoul.graphic.png")
		for x = 0, 2 do
			for y = 0, 2 do
				local Glo = Util.Instance("ImageLabel", GloF)
				Glo.AnchorPoint = Vector2.new(1 - math.min(x, 1), 1 - math.min(y, 1))
				Glo.Position = UDim2.fromScale(math.max(x - 1, 0), math.max(y - 1, 0))
				Glo.Size = UDim2.new(1 - math.abs(x - 1), x == 1 and 0 or 32, 1 - math.abs(y - 1), y == 1 and 0 or 32)
				Glo.BackgroundTransparency = 1
				Glo.Image = tex
				Glo.ImageRectOffset = Vector2.new(math.min(x, 1) * 256, math.min(y, 1) * 256)
				Glo.ImageRectSize = Vector2.new(x == 1 and 0 or 256, y == 1 and 0 or 256)
				table.insert(Glos, Glo)
			end
		end
	end
	table.insert(StylizedObjs, {
		obj = obj,
		Out = Out,
		Glos = Glos,
		options = options,
	})
end

local ForceUIColor = nil
local ForceUIBGColor = nil
local DarkThemeEnabled = false
local DarkBackdrop
local DarkLoopThread

local function GetUIColor(t)
	if DarkThemeEnabled then
		local pulse = 0.72 + math.sin(t * 2.2) * 0.22
		return Color3.fromRGB(
			math.clamp(math.floor(215 * pulse + 40), 0, 255),
			math.clamp(math.floor(225 * pulse + 30), 0, 255),
			math.clamp(math.floor(245 * pulse + 10), 0, 255)
		)
	end
	if ForceUIColor then
		local si = math.sin(math.pi * 2 * t / 10)
		local h, s, v = ForceUIColor:ToHSV()
		if s < 0.2 then
			v *= 0.8 + si * 0.2
		else
			h += si * 0.01
		end
		return Util.LoopedHSV(h, s, v)
	end
	return Util.LoopedHSV(t / 10, 0.8, 1)
end

local function GetUIBGColor(t)
	if DarkThemeEnabled then
		local drift = 6 + math.sin(t * 1.4) * 3
		return Color3.fromRGB(math.floor(drift), math.floor(drift), math.floor(drift + 3))
	end
	if ForceUIBGColor then
		local si = math.sin(math.pi * 2 * t / 10)
		local h, s, v = ForceUIBGColor:ToHSV()
		if s < 0.2 then
			if v > 0.5 then
				v *= 0.95 + si * 0.05
			else
				v *= 1.05 + si * 0.05
			end
		else
			h += si * 0.01
		end
		return Util.LoopedHSV(h, s, v)
	end
	return Color3.new(0, 0, 0)
end

local UITextColor = Util.Instance("Color3Value")
UITextColor.Value = Color3.new(1, 1, 1)

local function RegisterTextLabel(obj)
	if obj:IsA("TextLabel") or obj:IsA("TextButton") then
		obj.TextColor3 = UITextColor.Value
		Util.LinkDestroyI2C(obj, UITextColor.Changed:Connect(function(val)
			obj.TextColor3 = val
		end))
	end
end

local function UpdateGrads(t)
	local c = GetUIColor(t)
	local bgc = GetUIBGColor(t)
	local h, s, v = bgc:ToHSV()
	local bgcd = Color3.fromHSV(h, s, v * 0.9)
	local h2, s2, v2 = c:ToHSV()
	local glc = v > v2 and bgc or c
	for _, grad in StylizedObjs do
		local obj, Out, Glos, options = grad.obj, grad.Out, grad.Glos, grad.options
		Out.Color = c
		obj.BackgroundColor3 = options.Depthed and bgcd or bgc
		if DarkThemeEnabled and obj:IsA("GuiObject") and obj ~= UIMainFrame then
			obj.BackgroundTransparency = math.max(obj.BackgroundTransparency, 0.45)
		end
		for _, v in Glos do
			v.ImageColor3 = glc
		end
	end
end

local CracktroFrameText = GuiTitle
local UIMainWindow, WindowContent do
	UIMainWindow = Util.Instance("Frame", UIMainFrame)
	UIMainWindow.Active = true
	UIMainWindow.AnchorPoint = Vector2.new(0.5, 0.5)
	UIMainWindow.Position = UDim2.new(0.5, 0, 0.5, 0)
	UIMainWindow.Size = UDim2.new(0, 360, 0, 240)
	UIMainWindow.BackgroundTransparency = 0
	UIMainWindow.BackgroundColor3 = Color3.new(1, 1, 1)
	UIMainWindow.BorderSizePixel = 0
	Stylize(UIMainWindow, { Glow = true })

	DarkBackdrop = Util.Instance("VideoFrame", UIMainWindow)
	DarkBackdrop.Name = "DarkBackdrop"
	DarkBackdrop.AnchorPoint = Vector2.new(0.5, 0.5)
	DarkBackdrop.Position = UDim2.new(0.5, 0, 0.5, 0)
	DarkBackdrop.Size = UDim2.new(1, 0, 1, 0)
	DarkBackdrop.BackgroundColor3 = Color3.new(0, 0, 0)
	DarkBackdrop.BackgroundTransparency = 0
	DarkBackdrop.BorderSizePixel = 0
	DarkBackdrop.Looped = true
	DarkBackdrop.Volume = 0
	DarkBackdrop.Playing = false
	DarkBackdrop.Visible = false
	DarkBackdrop.ZIndex = -1
	Util.Instance("UICorner", DarkBackdrop).CornerRadius = UDim.new(0, 5)

	local _clicksndclicked = false
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			_clicksndclicked = false
		end
	end)
	local function _registerclicksnd(v)
		if v:GetAttribute("ClickSnd") then return end
		v:SetAttribute("ClickSnd", true)
		v.InputBegan:Connect(function(input)
			if _clicksndclicked then return end
			if input.UserInputState ~= Enum.UserInputState.Begin then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				UISound.Click:Play()
				_clicksndclicked = true
			end
		end)
	end
	_registerclicksnd(UIMainWindow)
	UIMainWindow.DescendantAdded:Connect(function(v)
		if v:IsA("GuiObject") then
			_registerclicksnd(v)
		end
	end)

	local TopBarFrame = Util.Instance("Frame", UIMainWindow)
	TopBarFrame.Position = UDim2.new(0, 0, 0, 0)
	TopBarFrame.Size = UDim2.new(1, 0, 0, 30)
	TopBarFrame.BackgroundTransparency = 0
	TopBarFrame.BackgroundColor3 = Color3.new(1, 1, 1)
	TopBarFrame.BorderSizePixel = 0
	TopBarFrame.ClipsDescendants = true
	TopBarFrame.ZIndex = 1
	Stylize(TopBarFrame)

	local TopBarText = Util.Instance("TextLabel", TopBarFrame)
	TopBarText.AnchorPoint = Vector2.new(0, 0.5)
	TopBarText.Position = UDim2.new(0, 8, 0.5, 0)
	TopBarText.Size = UDim2.new(1, -35, 1, 0)
	TopBarText.BackgroundTransparency = 1
	TopBarText.ClipsDescendants = true
	TopBarText.Font = Enum.Font.Code
	TopBarText.TextColor3 = Color3.new(1, 1, 1)
	TopBarText.TextSize = 20
	TopBarText.TextXAlignment = Enum.TextXAlignment.Left
	TopBarText.Text = GuiTitle
	TopBarText.RichText = true
	RegisterTextLabel(TopBarText)
	Util.ForceTextSize(TopBarText)

	local TopBarClose = Util.Instance("TextButton", TopBarFrame)
	TopBarClose.AnchorPoint = Vector2.new(1, 0)
	TopBarClose.Position = UDim2.new(1, 0, 0, 0)
	TopBarClose.Size = UDim2.new(0, 30, 1, 0)
	TopBarClose.BackgroundTransparency = 1
	TopBarClose.Text = ""
	do
		local A = Util.Instance("Frame", TopBarClose)
		A.AnchorPoint = Vector2.new(0.5, 0.5)
		A.Position = UDim2.new(0.5, 0, 0.5, 0)
		A.Size = UDim2.new(0, 16, 0, 2)
		A.BackgroundTransparency = 0
		A.BackgroundColor3 = UITextColor.Value
		A.BorderSizePixel = 0
		A.Name = "A"
		local B = Util.Instance("Frame", A)
		B.AnchorPoint = Vector2.new(0.5, 0.5)
		B.Position = UDim2.new(0.5, 0, 0.5, 0)
		B.Size = UDim2.new(0, 2, 0, 0)
		B.BackgroundTransparency = 0
		B.BackgroundColor3 = UITextColor.Value
		B.BorderSizePixel = 0
		B.Name = "B"
		UITextColor.Changed:Connect(function(val)
			A.BackgroundColor3 = val
			B.BackgroundColor3 = val
		end)
	end

	WindowContent = Util.Instance("Frame", UIMainWindow)
	WindowContent.Position = UDim2.new(0, 0, 0, 30)
	WindowContent.Size = UDim2.new(1, 0, 1, -35)
	WindowContent.BackgroundTransparency = 1
	WindowContent.ClipsDescendants = true
	WindowContent.ZIndex = 0

	local MainWindowClosed = false
	local MainWindowTweening = false
	local MainWindowPosOpen = nil
	local MainWindowPosClose = nil

	TopBarClose.Activated:Connect(function()
		if MainWindowTweening then return end
		MainWindowTweening = true
		MainWindowClosed = not MainWindowClosed
		if MainWindowClosed then
			MainWindowPosOpen = UIMainWindow.Position
			TweenService:Create(UIMainWindow, TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				Position = MainWindowPosClose or UIMainWindow.Position,
				Size = UDim2.fromOffset(112, 30)
			}):Play()
			TweenService:Create(TopBarClose.A, TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				Rotation = 180
			}):Play()
			TweenService:Create(TopBarClose.A.B, TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				Size = UDim2.new(0, 2, 0, 16)
			}):Play()
			task.delay(0.6, function()
				WindowContent.Visible = false
				MainWindowTweening = false
			end)
		else
			WindowContent.Visible = true
			MainWindowPosClose = UIMainWindow.Position
			TweenService:Create(UIMainWindow, TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				Position = MainWindowPosOpen,
				Size = UDim2.fromOffset(360, 240)
			}):Play()
			TweenService:Create(TopBarClose.A, TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				Rotation = 0
			}):Play()
			TweenService:Create(TopBarClose.A.B, TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				Size = UDim2.new(0, 2, 0, 0)
			}):Play()
			task.delay(0.6, function()
				MainWindowTweening = false
			end)
		end
		WindowContent.Active = not MainWindowClosed
		WindowContent.Interactable = not MainWindowClosed
	end)

	local dragref = nil
	local offset = Vector2.new(0, 0)
	TopBarFrame.InputBegan:Connect(function(input)
		if dragref then return end
		if input.UserInputState ~= Enum.UserInputState.Begin then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			WindowContent.Interactable = false
			local screen = Util.GetScreenSize()
			local ch = (Vector2.new(input.Position.X, input.Position.Y) + SCREENGUI.AbsolutePosition) / screen
			offset = Util.UDim2ToVector2Scale(UIMainWindow.Position) - ch
			dragref = input
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragref then
			if input.UserInputType == Enum.UserInputType.MouseMovement or (input.UserInputType == Enum.UserInputType.Touch and dragref == input) then
				local screen = Util.GetScreenSize()
				local ch = (Vector2.new(input.Position.X, input.Position.Y) + SCREENGUI.AbsolutePosition) / screen
				local pos = ch + offset
				local dowsize = Util.UDim2ToVector2Offset(UIMainWindow.Size)
				local imjollx = (dowsize.X * 0.5 - 100) / screen.X
				local imjolly = dowsize.Y * -0.5 / screen.Y
				local boxy = 31 / screen.Y
				pos = Vector2.new(
					math.clamp(pos.X, -imjollx, 1 + imjollx),
					math.clamp(pos.Y, -imjolly, 1 - imjolly - boxy)
				)
				UIMainWindow.Position = Util.Vector2ToUDim2Scale(pos)
			end
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if dragref and dragref == input then
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				WindowContent.Interactable = true
				dragref = nil
			end
		end
	end)
end

local _funcrefreshes = {}
local function AddToRenderStep(func, linkto)
	table.insert(_funcrefreshes, func)
	if linkto then
		linkto.Destroying:Connect(function()
			local i = table.find(_funcrefreshes, func)
			if i then
				table.remove(_funcrefreshes, i)
			end
		end)
	end
	return func
end

local _totalrendertime = 0
RunService:BindToRenderStep("Sear_Render" .. Util.RandomString(), Enum.RenderPriority.Last.Value - 69, function(dt)
	_totalrendertime += dt
	UpdateGrads(_totalrendertime)
	WindowContent.Visible = UIMainWindow.Size.Y.Offset > 35
	for _, func in _funcrefreshes do
		local s, e = pcall(func, _totalrendertime, dt)
		if not s then warn(e) end
	end
end)

local CracktroFrame = Util.Instance("Frame", WindowContent)
CracktroFrame.Active = true
CracktroFrame.AnchorPoint = Vector2.new(0.5, 0.5)
CracktroFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
CracktroFrame.Size = UDim2.new(0, 360, 0, 205)
CracktroFrame.BackgroundTransparency = 0
CracktroFrame.BackgroundColor3 = Color3.new(0, 0, 0)
CracktroFrame.BorderSizePixel = 1
CracktroFrame.BorderColor3 = Color3.new(1, 1, 1)
CracktroFrame.ZIndex = 10
CracktroFrame.ClipsDescendants = true
AddToRenderStep(function(t)
	CracktroFrame.BorderColor3 = GetUIColor(t)
	CracktroFrame.BackgroundColor3 = GetUIBGColor(t)
end, CracktroFrame)

do
	local TriforceClip = Util.Instance("CanvasGroup", CracktroFrame)
	TriforceClip.Position = UDim2.new(0, 0, 0, 0)
	TriforceClip.Size = UDim2.new(1, 0, 1, 0)
	TriforceClip.BackgroundTransparency = 1
	TriforceClip.ZIndex = 0

	local Glowy = Util.Instance("ImageLabel", CracktroFrame)
	Glowy.AnchorPoint = Vector2.new(0.5, 0.5)
	Glowy.Position = UDim2.new(0.5, 0, 0.5, 0)
	Glowy.Size = UDim2.new(0, 260, 0, 260)
	Glowy.BackgroundTransparency = 1
	Glowy.Image = Util.GetCDNAsset("lightinursoul.graphic.png")
	Glowy.ImageColor3 = UITextColor.Value
	Glowy.ImageTransparency = 0.7
	Glowy.ZIndex = -2

	local Triforce = Util.MakeTriforce(3, Color3.new(1, 0.7, 0), 0)
	Triforce.AnchorPoint = Vector2.new(0.5, 0.5)
	Triforce.Position = UDim2.new(0.5, 0, 0.5, 0)
	Triforce.Size = UDim2.new(0, 160, 0, 160)
	Triforce.Parent = TriforceClip

	local particles = {}
	local ps = 128
	local psc = Color3.new(1, 0.9, 0)
	for i = 1, ps do
		local r = (i / ps) * 2 * math.pi
		local p = Util.Instance("Frame", CracktroFrame)
		p.AnchorPoint = Vector2.new(0.5, 0.5)
		p.Size = UDim2.fromOffset(2, 2)
		p.BackgroundColor3 = psc
		p.BackgroundTransparency = 0
		p.BorderSizePixel = 0
		p.ZIndex = -1
		p.Visible = false
		table.insert(particles, {
			p, Vector2.new(math.sin(r), math.cos(r)) * 8,
			Vector2.new(math.random(-128, 128), math.random(-128, 128)),
			math.random() * 2 - 1, false, -1
		})
	end

	local trivel = 360
	local text = Util.MakeText(CracktroFrameText)
	text.AnchorPoint = Vector2.new(0.5, 1)
	text.Position = UDim2.new(0.5, 0, 1, -25)
	text.ZIndex = 3
	text.Parent = CracktroFrame

	local text0 = Util.MakeText("Lead-Dev/Creator: ALT4R | Dev: skoob")
	text0.AnchorPoint = Vector2.new(0.5, 1)
	text0.Position = UDim2.new(0.5, 0, 1, -17)
	text0.ZIndex = 3
	text0.Parent = CracktroFrame

	local text1 = Util.MakeText("Beta Version")
	text1.AnchorPoint = Vector2.new(0.5, 1)
	text1.Position = UDim2.new(0.5, 0, 1, -17)
	text1.ZIndex = 3
	text1.Parent = CracktroFrame

	local text2 = Util.MakeText("Click me to start!")
	text2.AnchorPoint = Vector2.new(0.5, 1)
	text2.Position = UDim2.new(0.5, 0, 1, -17)
	text2.ZIndex = 3
	text2.Parent = CracktroFrame

	Util.SetTextColor(text, UITextColor.Value, 0)
	Util.SetTextColor(text0, UITextColor.Value, 0)
	Util.SetTextColor(text1, UITextColor.Value, 0)
	Util.SetTextColor(text2, UITextColor.Value, 0)

	UITextColor.Changed:Connect(function(val)
		Util.SetTextColor(text, val, 0)
		Util.SetTextColor(text0, val, 0)
		Util.SetTextColor(text1, val, 0)
		Util.SetTextColor(text2, val, 0)
	end)

	AddToRenderStep(function(t, dt)
		if Util.IsGuiVisible(CracktroFrame) then
			local CracktroFrameAbsoluteSize = CracktroFrame.AbsoluteSize
			Glowy.ImageColor3 = UITextColor.Value
			Glowy.ImageTransparency = 0.75 + math.sin(((os.clock() / 10) % 2) * math.pi) * 0.05
			Triforce.Rotation = (Triforce.Rotation + trivel * dt) % 360
			local ring = CFrame.Angles(
				0,
				math.cos(((t / 5) % 2) * math.pi) * math.pi * 0.5,
				(1 - math.cos(((t / 7) % 2) * math.pi)) * math.pi * 0.5
			)
			local fov = 220
			for i, v in particles do
				local inst, pos, vel, zind, lvis, lzind = unpack(v)
				local a = i / ps
				local s = (a * 6) % 1
				local r = (a + s / 8) * 2 * math.pi + os.clock() * 2 + zind * math.pi * 0.125 * (1 - s)
				pos = Vector2.new(math.sin(r), math.cos(r)) * s * 100
				v[2] = pos
				local sp = ring:VectorToWorldSpace(Vector3.new(0, pos.Y, pos.X))
				local z = sp.Z
				local sc = fov / (z + fov)
				sp = Vector2.new(sp.X, sp.Y) * sc
				local nvis, nzind = lvis, lzind
				if z > 1 - fov then
					inst.Position = Util.Vector2ToUDim2Offset(sp + CracktroFrameAbsoluteSize / 2)
					inst.Size = UDim2.fromOffset(sc * 2.5, sc * 2.5)
					nvis = true
					nzind = z > 0 and -1 or 1
				else
					nvis = false
				end
				if lvis ~= nvis then
					inst.Visible = nvis
					v[5] = nvis
				end
				if lzind ~= nzind then
					inst.ZIndex = nzind
					v[6] = nzind
				end
			end
			local textsel = (t % 9) // 3
			text0.Visible = (textsel == 0)
			text1.Visible = (textsel == 1)
			text2.Visible = (textsel == 2)
		end
	end, CracktroFrame)
end

local UI = {}
function UI.CreatePage(parent)
	local Frame = Util.Instance("ScrollingFrame", parent)
	Frame.AnchorPoint = Vector2.new(0.5, 0.5)
	Frame.Position = UDim2.new(0.5, 0, 0.5, 0)
	Frame.Size = UDim2.new(1, 0, 1, 0)
	Frame.BackgroundTransparency = 0
	Frame.BackgroundColor3 = Color3.new(0, 0, 0)
	Frame.BorderSizePixel = 1
	Frame.BorderColor3 = Color3.new(1, 1, 1)
	Frame.Visible = true
	Frame.ZIndex = 0
	Frame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	Frame.CanvasSize = UDim2.new(0, 0, 0, 0)
	Frame.ClipsDescendants = true
	AddToRenderStep(function(t)
		Frame.BorderColor3 = GetUIColor(t)
		Frame.BackgroundColor3 = GetUIBGColor(t)
	end, Frame)
	Frame.ScrollingDirection = Enum.ScrollingDirection.Y
	Frame.ScrollBarThickness = 3
	Frame.ElasticBehavior = Enum.ElasticBehavior.Always
	Frame.TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
	Frame.MidImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
	Frame.BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png"
	Frame.ScrollBarImageTransparency = 0.5
	Frame.ScrollBarImageColor3 = UITextColor.Value
	Util.LinkDestroyI2C(Frame, UITextColor.Changed:Connect(function(val)
		Frame.ScrollBarImageColor3 = val
	end))
	local Padding = Util.Instance("UIPadding", Frame)
	Padding.PaddingTop = UDim.new(0, 5)
	Padding.PaddingBottom = UDim.new(0, 6)
	local UIList = Util.Instance("UIListLayout", Frame)
	UIList.FillDirection = Enum.FillDirection.Vertical
	UIList.HorizontalAlignment = Enum.HorizontalAlignment.Center
	UIList.VerticalAlignment = Enum.VerticalAlignment.Top
	UIList.Padding = UDim.new(0, 0)
	UIList.SortOrder = Enum.SortOrder.LayoutOrder
	return Frame
end

function UI.CreateText(parent, text, size, alignment)
	local margin = 5
	local Container = Util.Instance("Frame", parent)
	Container.AnchorPoint = Vector2.new(0.5, 0)
	Container.Size = UDim2.new(1, 0, 0, 65536)
	Container.BackgroundTransparency = 1
	Container.LayoutOrder = #parent:GetChildren()
	local Text = Util.Instance("TextLabel", Container)
	Text.Position = UDim2.new(0, margin, 0, 0)
	Text.Size = UDim2.new(1, margin * -2, 1, -margin + 1)
	Text.BackgroundTransparency = 1
	Text.RichText = true
	Text.Font = Enum.Font.Code
	Text.TextColor3 = Color3.new(1, 1, 1)
	Text.TextTransparency = 0
	Text.TextXAlignment = alignment
	Text.TextYAlignment = Enum.TextYAlignment.Top
	Text.TextWrapped = true
	Text.TextSize = size
	RegisterTextLabel(Text)
	local function update()
		local x = math.max(120, parent.AbsoluteSize.X)
		local sz = TextService:GetTextSize(Text.ContentText, Text.TextSize, Text.Font, Vector2.new(x - margin * 2, math.huge))
		Container.Size = UDim2.new(1, 0, 0, sz.Y + margin)
	end
	Text.Text = text
	update()
	Text.Changed:Connect(update)
	parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
	return Text
end

function UI.CreateSeparator(parent)
	local Container = Util.Instance("Frame", parent)
	Container.AnchorPoint = Vector2.new(0.5, 0)
	Container.Size = UDim2.new(1, 0, 0, 7)
	Container.BackgroundTransparency = 1
	Container.LayoutOrder = #parent:GetChildren()
	local Sep = Util.Instance("Frame", Container)
	Sep.AnchorPoint = Vector2.new(0.5, 0.5)
	Sep.Position = UDim2.new(0.5, 0, 0.5, 0)
	Sep.Size = UDim2.new(1, -8, 0, 1)
	Sep.BackgroundColor3 = UITextColor.Value
	Sep.BackgroundTransparency = 0.8
	Sep.BorderSizePixel = 0
	Util.LinkDestroyI2C(Sep, UITextColor.Changed:Connect(function(val)
		Sep.BackgroundColor3 = val
	end))
end

function UI.CreateButton(parent, text, size)
	local margin = 5
	local Container = Util.Instance("Frame", parent)
	Container.AnchorPoint = Vector2.new(0.5, 0)
	Container.Size = UDim2.new(1, 0, 0, 65536)
	Container.BackgroundTransparency = 1
	Container.LayoutOrder = #parent:GetChildren()
	local Button = Util.Instance("TextButton", Container)
	Button.AnchorPoint = Vector2.new(0, 0)
	Button.Position = UDim2.new(0, margin, 0, margin // 2)
	Button.Size = UDim2.new(1, margin * -2, 1, -margin)
	Button.BackgroundTransparency = 0
	Button.BackgroundColor3 = Color3.new(1, 1, 1)
	Button.BorderSizePixel = 0
	Button.Text = ""
	Button.AutoButtonColor = true
	local ButtonText = Util.Instance("TextLabel", Button)
	ButtonText.AnchorPoint = Vector2.new(0, 0.5)
	ButtonText.Position = UDim2.new(0, 0, 0.5, 0)
	ButtonText.Size = UDim2.new(1, 0, 1, -margin)
	ButtonText.BackgroundTransparency = 1
	ButtonText.RichText = true
	ButtonText.Font = Enum.Font.Code
	ButtonText.TextColor3 = Color3.new(1, 1, 1)
	ButtonText.TextTransparency = 0
	ButtonText.TextXAlignment = Enum.TextXAlignment.Center
	ButtonText.TextYAlignment = Enum.TextYAlignment.Center
	ButtonText.TextWrapped = true
	ButtonText.TextSize = size
	RegisterTextLabel(ButtonText)
	Stylize(Button)
	local function update()
		local x = math.max(120, parent.AbsoluteSize.X)
		local sz = TextService:GetTextSize(ButtonText.ContentText, ButtonText.TextSize, ButtonText.Font, Vector2.new(x - margin * 2, math.huge))
		Container.Size = UDim2.new(1, 0, 0, sz.Y + margin * 2)
	end
	ButtonText.Text = text
	update()
	ButtonText.Changed:Connect(update)
	parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
	return Button, ButtonText
end

local _loadedExternalSources = {}
local function runExternalScriptSource(rawInput, allowRepeat)
	local trimmed = tostring(rawInput or ""):match("^%s*(.-)%s*$")
	if trimmed == "" then
		Util.Notify("Paste a script URL or Lua snippet first.")
		return
	end
	if not allowRepeat and _loadedExternalSources[trimmed] then
		Util.Notify("Script source already executed in this session.")
		return
	end
	if type(loadstring) ~= "function" then
		Util.Notify("loadstring is unavailable in this environment.")
		return
	end

	local codeToRun = trimmed
	if trimmed:match("^https?://") then
		local httpOk, body = pcall(function()
			return game:HttpGet(trimmed)
		end)
		if not httpOk or type(body) ~= "string" or body == "" then
			Util.Notify("Failed to fetch URL: " .. tostring(body))
			warn("[Sear Loader] HttpGet error:", body)
			return
		end
		codeToRun = body
	end

	local compiled, compileErr = loadstring(codeToRun)
	if not compiled then
		Util.Notify("Compile error: " .. tostring(compileErr))
		warn("[Sear Loader] Compile error:", compileErr)
		return
	end

	_loadedExternalSources[trimmed] = true
	local runOk, runErr = pcall(compiled)
	if not runOk then
		Util.Notify("Runtime error: " .. tostring(runErr))
		warn("[Sear Loader] Runtime error:", runErr)
		return
	end

	Util.Notify("Executed script source.")
end

local _ultraInstinctLoaded = false
local function runUltraInstinct()
	if _ultraInstinctLoaded then
		return
	end
	_ultraInstinctLoaded = true

	local player = Players.LocalPlayer

	local instinctkey = Enum.KeyCode.F
	local instinctdetectdistance = 22
	local instinctoffset = 10
	local instincttime = 0.05
	local dodgeTargetMode = "BOTH"
	local detectNonCollidableParts = true
	local minProjectileSpeed = 6
	local minNonCollidableSpeed = 1
	local maxThreatSpeed = 220
	local fastThreatSpeedThreshold = 65
	local fastDodgeOffsetBoost = 1.35
	local fastDodgeDurationScale = 0.65
	local randomDodgeDuration = 2
	local randomDodgeInterval = 0.14
	local maxImpactTime = 0.65
	local dodgeHitRadius = 4.5
	local orbitEvadeRadius = 9.5
	local orbitMinSpeed = 12
	local playerEvadeRadius = 8.5
	local playerMinSpeed = 4
	local leftdodge = "rbxassetid://29517689"
	local rightdodge = "rbxassetid://29517689"
	local instinctSounds = {
		"rbxassetid://115523592797254",
		"rbxassetid://106887649554725",
		"rbxassetid://129561737395908",
		"rbxassetid://75787837073401",
	}

	local antiFallEnabled = false
	local antiFallDelay = 0.06
	local antiFallFallSpeedThreshold = -16
	local antiFallScanRadius = 60
	local antiFallCooldown = 0.15
	local vfxQuality = "HIGH"

	local dodgeEnabled = false
	local canAntiFall = true
	local antiFallPending = false
	local lastDodgeDirection = 1
	local activeDodgeTween
	local currentSoundIndex = 1
	local lastScanTime = 0
	local scanInterval = 0.012
	local lastVfxTime = 0
	local vfxMinInterval = 0.08
	local isAnimating = false
	local pulseConnection
	local randomDodgeEndTime = 0
	local randomDodgeBurstId = 0
	local syncDodgeState
	local applyVfxQuality

	local character
	local humanoid
	local hrp
	local leftTrack
	local rightTrack
	local dodgeSounds = {}
	local partPreviousPositions = {}
	local partEstimatedVelocities = {}
	local playerPreviousPositions = {}
	local playerEstimatedVelocities = {}
	local activeEmitters = {}

	local function playNextInstinctSound()
		local sound = dodgeSounds[currentSoundIndex]
		if sound then
			sound:Play()
			currentSoundIndex += 1
			if currentSoundIndex > #dodgeSounds then
				currentSoundIndex = 1
			end
		end
	end

	local function createinstinctParticle(parent, props)
		local emitter = Instance.new("ParticleEmitter")
		for property, value in pairs(props) do
			emitter[property] = value
		end
		emitter.Parent = parent
		return emitter
	end

	local function createinstinctParticle2(parent, props)
		local emitter = Instance.new("ParticleEmitter")
		for property, value in pairs(props) do
			emitter[property] = value
		end
		emitter.Parent = parent
		return emitter
	end

	local function emitDodgeVFX()
		if vfxQuality == "OFF" then
			return
		end

		local now = os.clock()
		if now - lastVfxTime < vfxMinInterval then
			return
		end
		lastVfxTime = now

		if not character then return end
		local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso") or hrp
		if not torso then return end

		local vfxAttachment = Instance.new("Attachment")
		vfxAttachment.Parent = torso
		vfxAttachment.Position = Vector3.new(0, 0, 0)
		vfxAttachment.CFrame = torso.CFrame:ToObjectSpace(CFrame.new(torso.Position))

		local emitter2 = createinstinctParticle(vfxAttachment, {
			Texture = "rbxassetid://12385813444",
			Color = ColorSequence.new(Color3.fromRGB(0, 187, 255)),
			Lifetime = NumberRange.new(0.2, 0.4),
			Rate = 0,
			Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(0),
			EmissionDirection = Enum.NormalId.Back,
			Speed = NumberRange.new(0.00124006),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.1, 1.51474),
				NumberSequenceKeypoint.new(0.2, 2.27743),
				NumberSequenceKeypoint.new(0.3, 2.64229),
				NumberSequenceKeypoint.new(0.4, 2.82439),
				NumberSequenceKeypoint.new(0.5, 2.91763),
				NumberSequenceKeypoint.new(0.6, 2.96482),
				NumberSequenceKeypoint.new(0.7, 2.98735),
				NumberSequenceKeypoint.new(0.8, 2.99675),
				NumberSequenceKeypoint.new(0.9, 2.99964),
				NumberSequenceKeypoint.new(1, 3),
				NumberSequenceKeypoint.new(1, 3)
			}),
			LightEmission = 0,
			Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
			SpreadAngle = Vector2.new(360, 360),
			Shape = Enum.ParticleEmitterShape.Box,
			ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
			Brightness = 10,
			ZOffset = 0,
			Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0) }),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.512055, 0.7375),
				NumberSequenceKeypoint.new(1, 1)
			}),
			FlipbookLayout = Enum.ParticleFlipbookLayout.None,
			FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
			VelocityInheritance = 0,
			LockedToPart = true,
			Enabled = false
		})
		emitter2:Emit(1)

		if vfxQuality == "HIGH" then
			local emitter3 = createinstinctParticle(vfxAttachment, {
				Texture = "rbxassetid://13712007548",
				Color = ColorSequence.new(Color3.fromRGB(164, 220, 255)),
				Lifetime = NumberRange.new(0.2, 0.4),
				Rate = 0,
				Rotation = NumberRange.new(0, 360),
				RotSpeed = NumberRange.new(0),
				EmissionDirection = Enum.NormalId.Back,
				Speed = NumberRange.new(0.00124006),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.1, 1.51474),
					NumberSequenceKeypoint.new(0.2, 2.27743),
					NumberSequenceKeypoint.new(0.3, 2.64229),
					NumberSequenceKeypoint.new(0.4, 2.82439),
					NumberSequenceKeypoint.new(0.5, 2.91763),
					NumberSequenceKeypoint.new(0.6, 2.96482),
					NumberSequenceKeypoint.new(0.7, 2.98735),
					NumberSequenceKeypoint.new(0.8, 2.99675),
					NumberSequenceKeypoint.new(0.9, 2.99964),
					NumberSequenceKeypoint.new(1, 3),
					NumberSequenceKeypoint.new(1, 3)
				}),
				LightEmission = 0,
				Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
				SpreadAngle = Vector2.new(360, 360),
				Shape = Enum.ParticleEmitterShape.Box,
				ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
				Brightness = 10,
				ZOffset = 0,
				Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0.5) }),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.504018, 0.4),
					NumberSequenceKeypoint.new(1, 1)
				}),
				FlipbookLayout = Enum.ParticleFlipbookLayout.None,
				FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
				VelocityInheritance = 0,
				LockedToPart = true,
				Enabled = false
			})
			emitter3:Emit(1)

			local emitter4 = createinstinctParticle(vfxAttachment, {
				Texture = "rbxassetid://8494150181",
				Color = ColorSequence.new(Color3.fromRGB(96, 216, 253)),
				Lifetime = NumberRange.new(0.2),
				Rate = 0,
				Rotation = NumberRange.new(30),
				RotSpeed = NumberRange.new(400),
				EmissionDirection = Enum.NormalId.Top,
				Speed = NumberRange.new(0.00135),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.1, 2.01965),
					NumberSequenceKeypoint.new(0.2, 3.03657),
					NumberSequenceKeypoint.new(0.3, 3.52305),
					NumberSequenceKeypoint.new(0.4, 3.76585),
					NumberSequenceKeypoint.new(0.5, 3.89017),
					NumberSequenceKeypoint.new(0.6, 3.9531),
					NumberSequenceKeypoint.new(0.7, 3.98314),
					NumberSequenceKeypoint.new(0.8, 3.99567),
					NumberSequenceKeypoint.new(0.9, 3.99952),
					NumberSequenceKeypoint.new(1, 4),
					NumberSequenceKeypoint.new(1, 4)
				}),
				LightEmission = 0,
				Orientation = Enum.ParticleOrientation.FacingCamera,
				SpreadAngle = Vector2.new(0, 0),
				Shape = Enum.ParticleEmitterShape.Box,
				ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
				Brightness = 4,
				ZOffset = 0,
				Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0) }),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.464983, 0.41875),
					NumberSequenceKeypoint.new(1, 1)
				}),
				FlipbookLayout = Enum.ParticleFlipbookLayout.None,
				FlipbookMode = Enum.ParticleFlipbookMode.Loop,
				VelocityInheritance = 0,
				LockedToPart = true,
				Enabled = false
			})
			emitter4:Emit(1)

			local emitter5 = createinstinctParticle(vfxAttachment, {
				Texture = "rbxassetid://16822259518",
				Color = ColorSequence.new(Color3.fromRGB(164, 238, 255)),
				Lifetime = NumberRange.new(0.2, 0.4),
				Rate = 0,
				Rotation = NumberRange.new(0, 400),
				RotSpeed = NumberRange.new(-100, 100),
				EmissionDirection = Enum.NormalId.Top,
				Speed = NumberRange.new(0.1),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.1, 1.51474),
					NumberSequenceKeypoint.new(0.2, 2.27743),
					NumberSequenceKeypoint.new(0.3, 2.64229),
					NumberSequenceKeypoint.new(0.4, 2.82439),
					NumberSequenceKeypoint.new(0.5, 2.91763),
					NumberSequenceKeypoint.new(0.6, 2.96482),
					NumberSequenceKeypoint.new(0.7, 2.98735),
					NumberSequenceKeypoint.new(0.8, 2.99675),
					NumberSequenceKeypoint.new(0.9, 2.99964),
					NumberSequenceKeypoint.new(1, 3),
					NumberSequenceKeypoint.new(1, 3)
				}),
				LightEmission = 0,
				Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
				SpreadAngle = Vector2.new(360, 360),
				Shape = Enum.ParticleEmitterShape.Box,
				ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
				Brightness = 5,
				ZOffset = 0,
				Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0) }),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				FlipbookLayout = Enum.ParticleFlipbookLayout.None,
				FlipbookMode = Enum.ParticleFlipbookMode.Random,
				VelocityInheritance = 0,
				LockedToPart = true,
				Enabled = false
			})
			emitter5:Emit(1)

			local emitter6 = createinstinctParticle(vfxAttachment, {
				Texture = "http://www.roblox.com/asset/?id=12800351103",
				Color = ColorSequence.new(Color3.fromRGB(146, 230, 255)),
				Lifetime = NumberRange.new(0.15, 0.2),
				Rate = 0,
				Rotation = NumberRange.new(-360, 360),
				RotSpeed = NumberRange.new(0),
				EmissionDirection = Enum.NormalId.Top,
				Speed = NumberRange.new(0.001),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 4.65798),
					NumberSequenceKeypoint.new(0.585366, 0),
					NumberSequenceKeypoint.new(1, 0)
				}),
				LightEmission = 1,
				Orientation = Enum.ParticleOrientation.FacingCamera,
				SpreadAngle = Vector2.new(0, 0),
				Shape = Enum.ParticleEmitterShape.Box,
				ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
				Brightness = 5,
				ZOffset = 1,
				Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0) }),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(1, 0)
				}),
				FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
				FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
				VelocityInheritance = 0,
				LockedToPart = true,
				Enabled = false
			})
			emitter6:Emit(1)

			local emitter8 = createinstinctParticle(vfxAttachment, {
				Texture = "rbxassetid://8700410994",
				Color = ColorSequence.new(Color3.fromRGB(176, 217, 255)),
				Lifetime = NumberRange.new(0.2, 0.4),
				Rate = 0,
				Rotation = NumberRange.new(-360, 360),
				RotSpeed = NumberRange.new(-30, 30),
				EmissionDirection = Enum.NormalId.Top,
				Speed = NumberRange.new(0.01),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.225, 4),
					NumberSequenceKeypoint.new(1, 0)
				}),
				LightEmission = 0,
				Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
				SpreadAngle = Vector2.new(-360, 360),
				Shape = Enum.ParticleEmitterShape.Box,
				ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
				Brightness = 5,
				ZOffset = -1,
				Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, -2), NumberSequenceKeypoint.new(1, 3) }),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0.3125),
					NumberSequenceKeypoint.new(1, 1)
				}),
				FlipbookLayout = Enum.ParticleFlipbookLayout.None,
				FlipbookMode = Enum.ParticleFlipbookMode.Loop,
				VelocityInheritance = 0,
				LockedToPart = true,
				Enabled = false
			})
			emitter8:Emit(1)

			local emitter9 = createinstinctParticle(vfxAttachment, {
				Texture = "http://www.roblox.com/asset/?id=9499725747",
				Color = ColorSequence.new(Color3.fromRGB(151, 245, 255)),
				Lifetime = NumberRange.new(0.5),
				Rate = 0,
				Rotation = NumberRange.new(0, 360),
				RotSpeed = NumberRange.new(0),
				EmissionDirection = Enum.NormalId.Top,
				Speed = NumberRange.new(20, 45),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.189702, 0.260587),
					NumberSequenceKeypoint.new(1, 0)
				}),
				LightEmission = 3,
				Orientation = Enum.ParticleOrientation.FacingCamera,
				SpreadAngle = Vector2.new(360, 360),
				Shape = Enum.ParticleEmitterShape.Box,
				ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
				Brightness = 5,
				ZOffset = 0,
				Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0) }),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(1, 0)
				}),
				FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
				FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
				VelocityInheritance = 0,
				LockedToPart = true,
				Enabled = false
			})
			emitter9:Emit(1)
		end

		task.delay(1.5, function()
			if vfxAttachment then
				vfxAttachment:Destroy()
			end
		end)
	end

	local function cleanupVFX()
		for _, emitters in pairs(activeEmitters) do
			for _, emitter in pairs(emitters) do
				if emitter and emitter.Parent then
					emitter:Destroy()
				end
			end
		end
		activeEmitters = {}
	end

	local function emitVFX(targetCharacter)
		cleanupVFX()
		if vfxQuality == "OFF" or not targetCharacter then return end

		local rateVal = (vfxQuality == "LOW") and 3 or 10

		for _, part in pairs(targetCharacter:GetDescendants()) do
			if part:IsA("BasePart") then
				activeEmitters[part] = activeEmitters[part] or {}

				local emitter1 = createinstinctParticle2(part, {
					Texture = "http://www.roblox.com/asset/?id=11534281007",
					Color = ColorSequence.new(Color3.fromRGB(48, 93, 255)),
					Lifetime = NumberRange.new(1),
					Rate = rateVal,
					Rotation = NumberRange.new(-360, 360),
					RotSpeed = NumberRange.new(-50, 50),
					EmissionDirection = Enum.NormalId.Top,
					Speed = NumberRange.new(0.5),
					Size = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(0.0951374, 0.0555551),
						NumberSequenceKeypoint.new(1, 0)
					}),
					LightEmission = 0.25,
					Orientation = Enum.ParticleOrientation.VelocityParallel,
					SpreadAngle = Vector2.new(-360, 360),
					Shape = Enum.ParticleEmitterShape.Box,
					ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward,
					Brightness = 15,
					ZOffset = -1.5,
					Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0) }),
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.499471, 0.010929),
						NumberSequenceKeypoint.new(1, 1)
					}),
					FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
					FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
					VelocityInheritance = 0,
					LockedToPart = true,
					Enabled = true
				})
				emitter1:Emit(1)
				table.insert(activeEmitters[part], emitter1)

				if vfxQuality == "HIGH" then
					local emitter2 = createinstinctParticle2(part, {
						Texture = "rbxassetid://12362600879",
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(222, 166, 255)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(111, 142, 255))
						}),
						Lifetime = NumberRange.new(1),
						Rate = 10,
						Rotation = NumberRange.new(-360, 360),
						RotSpeed = NumberRange.new(-500, 500),
						EmissionDirection = Enum.NormalId.Top,
						Speed = NumberRange.new(0.5),
						Size = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0),
							NumberSequenceKeypoint.new(0.096, 0.75),
							NumberSequenceKeypoint.new(1, 0)
						}),
						LightEmission = 0.25,
						Orientation = Enum.ParticleOrientation.VelocityParallel,
						SpreadAngle = Vector2.new(-360, 360),
						Shape = Enum.ParticleEmitterShape.Box,
						ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward,
						Brightness = 1,
						ZOffset = -1.5,
						Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0) }),
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.097479, 0.748634),
							NumberSequenceKeypoint.new(0.598319, 0.912568),
							NumberSequenceKeypoint.new(1, 1)
						}),
						FlipbookLayout = Enum.ParticleFlipbookLayout.None,
						FlipbookMode = Enum.ParticleFlipbookMode.Loop,
						VelocityInheritance = 0,
						LockedToPart = true,
						Enabled = true
					})
					emitter2:Emit(1)

					local emitter3 = createinstinctParticle2(part, {
						Texture = "rbxassetid://10205180639",
						Color = ColorSequence.new(Color3.fromRGB(173, 101, 255)),
						Lifetime = NumberRange.new(1),
						Rate = 10,
						Rotation = NumberRange.new(-360, 360),
						RotSpeed = NumberRange.new(-50, 50),
						EmissionDirection = Enum.NormalId.Top,
						Speed = NumberRange.new(0.75),
						Size = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0),
							NumberSequenceKeypoint.new(0.0930233, 0.388889),
							NumberSequenceKeypoint.new(1, 0)
						}),
						LightEmission = 1,
						Orientation = Enum.ParticleOrientation.FacingCamera,
						SpreadAngle = Vector2.new(-360, 360),
						Shape = Enum.ParticleEmitterShape.Box,
						ShapeInOut = Enum.ParticleEmitterShapeInOut.InAndOut,
						Brightness = 1,
						ZOffset = -1,
						Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0) }),
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.500529, 0),
							NumberSequenceKeypoint.new(1, 1)
						}),
						FlipbookLayout = Enum.ParticleFlipbookLayout.None,
						FlipbookMode = Enum.ParticleFlipbookMode.Loop,
						VelocityInheritance = 0,
						LockedToPart = true,
						Enabled = true
					})
					emitter3:Emit(1)

					local emitter4 = createinstinctParticle2(part, {
						Texture = "rbxassetid://17783339551",
						Color = ColorSequence.new(Color3.fromRGB(135, 105, 255)),
						Lifetime = NumberRange.new(4),
						Rate = 10,
						Rotation = NumberRange.new(-360, 360),
						RotSpeed = NumberRange.new(-15, 15),
						EmissionDirection = Enum.NormalId.Front,
						Speed = NumberRange.new(0.001),
						Size = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 2),
							NumberSequenceKeypoint.new(0.1, 1.67885),
							NumberSequenceKeypoint.new(0.2, 1.37565),
							NumberSequenceKeypoint.new(0.3, 1.09247),
							NumberSequenceKeypoint.new(0.4, 0.83188),
							NumberSequenceKeypoint.new(0.5, 0.597074),
							NumberSequenceKeypoint.new(0.6, 0.392151),
							NumberSequenceKeypoint.new(0.7, 0.22248),
							NumberSequenceKeypoint.new(0.8, 0.0952009),
							NumberSequenceKeypoint.new(0.9, 0.0194166),
							NumberSequenceKeypoint.new(1, 0),
							NumberSequenceKeypoint.new(1, 0)
						}),
						LightEmission = 1,
						Orientation = Enum.ParticleOrientation.FacingCamera,
						SpreadAngle = Vector2.new(180, 180),
						Shape = Enum.ParticleEmitterShape.Box,
						ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
						Brightness = 0.009999999776482582,
						ZOffset = 0.800000011920929,
						Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 0.2) }),
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.1, 0.202798),
							NumberSequenceKeypoint.new(0.2, 0.211875),
							NumberSequenceKeypoint.new(0.3, 0.227544),
							NumberSequenceKeypoint.new(0.4, 0.250668),
							NumberSequenceKeypoint.new(0.5, 0.282744),
							NumberSequenceKeypoint.new(0.6, 0.326222),
							NumberSequenceKeypoint.new(0.7, 0.385343),
							NumberSequenceKeypoint.new(0.8, 0.468469),
							NumberSequenceKeypoint.new(0.9, 0.597283),
							NumberSequenceKeypoint.new(1, 0.99974),
							NumberSequenceKeypoint.new(1, 1)
						}),
						FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
						FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
						VelocityInheritance = 0,
						LockedToPart = true,
						Enabled = true
					})
					emitter4:Emit(1)

					local emitter5 = createinstinctParticle2(part, {
						Texture = "rbxassetid://16867563190",
						Color = ColorSequence.new(Color3.fromRGB(135, 105, 255)),
						Lifetime = NumberRange.new(5, 6),
						Rate = 10,
						Rotation = NumberRange.new(-360, 360),
						RotSpeed = NumberRange.new(-15, 15),
						EmissionDirection = Enum.NormalId.Front,
						Speed = NumberRange.new(0.001),
						Size = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0.5),
							NumberSequenceKeypoint.new(0.1, 0.580287),
							NumberSequenceKeypoint.new(0.2, 0.656088),
							NumberSequenceKeypoint.new(0.3, 0.726882),
							NumberSequenceKeypoint.new(0.4, 0.79203),
							NumberSequenceKeypoint.new(0.5, 0.850732),
							NumberSequenceKeypoint.new(0.6, 0.901962),
							NumberSequenceKeypoint.new(0.7, 0.94438),
							NumberSequenceKeypoint.new(0.8, 0.9762),
							NumberSequenceKeypoint.new(0.9, 0.995146),
							NumberSequenceKeypoint.new(1, 1)
						}),
						LightEmission = 1,
						Orientation = Enum.ParticleOrientation.FacingCamera,
						SpreadAngle = Vector2.new(180, 180),
						Shape = Enum.ParticleEmitterShape.Box,
						ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
						Brightness = 0.009999999776482582,
						ZOffset = 0.800000011920929,
						Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 0.2) }),
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.126321, 0.4375),
							NumberSequenceKeypoint.new(0.2, 0.211875),
							NumberSequenceKeypoint.new(0.3, 0.227544),
							NumberSequenceKeypoint.new(0.4, 0.250668),
							NumberSequenceKeypoint.new(0.5, 0.282744),
							NumberSequenceKeypoint.new(0.6, 0.326222),
							NumberSequenceKeypoint.new(0.7, 0.385343),
							NumberSequenceKeypoint.new(0.8, 0.468469),
							NumberSequenceKeypoint.new(0.9, 0.597283),
							NumberSequenceKeypoint.new(1, 0.99974),
							NumberSequenceKeypoint.new(1, 1)
						}),
						FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
						FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
						VelocityInheritance = 0,
						LockedToPart = true,
						Enabled = true
					})
					emitter5:Emit(1)

					local emitter6 = createinstinctParticle2(part, {
						Texture = "rbxassetid://16843373901",
						Color = ColorSequence.new(Color3.fromRGB(107, 154, 255)),
						Lifetime = NumberRange.new(2.5, 3),
						Rate = 10,
						Rotation = NumberRange.new(-360, 360),
						RotSpeed = NumberRange.new(0),
						EmissionDirection = Enum.NormalId.Top,
						Speed = NumberRange.new(0.001),
						Size = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0),
							NumberSequenceKeypoint.new(0.1, 0.160575),
							NumberSequenceKeypoint.new(0.2, 0.312176),
							NumberSequenceKeypoint.new(0.3, 0.453764),
							NumberSequenceKeypoint.new(0.4, 0.58406),
							NumberSequenceKeypoint.new(0.5, 0.701463),
							NumberSequenceKeypoint.new(0.6, 0.803924),
							NumberSequenceKeypoint.new(0.7, 0.88876),
							NumberSequenceKeypoint.new(0.8, 0.9524),
							NumberSequenceKeypoint.new(0.9, 0.990292),
							NumberSequenceKeypoint.new(1, 1)
						}),
						LightEmission = 1,
						Orientation = Enum.ParticleOrientation.FacingCamera,
						SpreadAngle = Vector2.new(25, 25),
						Shape = Enum.ParticleEmitterShape.Box,
						ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
						Brightness = 0.10000000149011612,
						ZOffset = -1.2000000476837158,
						Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0) }),
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0),
							NumberSequenceKeypoint.new(0.1, 0.00349718),
							NumberSequenceKeypoint.new(0.2, 0.0148441),
							NumberSequenceKeypoint.new(0.3, 0.03443),
							NumberSequenceKeypoint.new(0.4, 0.0633354),
							NumberSequenceKeypoint.new(0.5, 0.10343),
							NumberSequenceKeypoint.new(0.6, 0.157778),
							NumberSequenceKeypoint.new(0.7, 0.231678),
							NumberSequenceKeypoint.new(0.8, 0.335586),
							NumberSequenceKeypoint.new(0.9, 0.496603),
							NumberSequenceKeypoint.new(1, 0.999674),
							NumberSequenceKeypoint.new(1, 1)
						}),
						FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
						FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
						VelocityInheritance = 0,
						LockedToPart = true,
						Enabled = true
					})
					emitter6:Emit(1)

					local emitter7 = createinstinctParticle2(part, {
						Texture = "rbxassetid://16846725471",
						Color = ColorSequence.new(Color3.fromRGB(44, 118, 255)),
						Lifetime = NumberRange.new(1.5, 2.5),
						Rate = 10,
						Rotation = NumberRange.new(-360, 360),
						RotSpeed = NumberRange.new(-15, 15),
						EmissionDirection = Enum.NormalId.Top,
						Speed = NumberRange.new(0.001),
						Size = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.1, 1.1124),
							NumberSequenceKeypoint.new(0.2, 1.21852),
							NumberSequenceKeypoint.new(0.3, 1.31763),
							NumberSequenceKeypoint.new(0.4, 1.40884),
							NumberSequenceKeypoint.new(0.5, 1.49102),
							NumberSequenceKeypoint.new(0.6, 1.56275),
							NumberSequenceKeypoint.new(0.7, 1.62213),
							NumberSequenceKeypoint.new(0.8, 1.66668),
							NumberSequenceKeypoint.new(0.9, 1.6932),
							NumberSequenceKeypoint.new(1, 1.7),
							NumberSequenceKeypoint.new(1, 1.7)
						}),
						LightEmission = 1,
						Orientation = Enum.ParticleOrientation.FacingCamera,
						SpreadAngle = Vector2.new(25, 25),
						Shape = Enum.ParticleEmitterShape.Box,
						ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
						Brightness = 0.10000000149011612,
						ZOffset = -1,
						Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 0.1) }),
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.103066, 0.75625),
							NumberSequenceKeypoint.new(0.2, 0.0148441),
							NumberSequenceKeypoint.new(0.3, 0.03443),
							NumberSequenceKeypoint.new(0.4, 0.0633354),
							NumberSequenceKeypoint.new(0.5, 0.10343),
							NumberSequenceKeypoint.new(0.6, 0.157778),
							NumberSequenceKeypoint.new(0.7, 0.231678),
							NumberSequenceKeypoint.new(0.8, 0.335586),
							NumberSequenceKeypoint.new(0.9, 0.496603),
							NumberSequenceKeypoint.new(1, 0.999674),
							NumberSequenceKeypoint.new(1, 1)
						}),
						FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
						FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
						VelocityInheritance = 0,
						LockedToPart = true,
						Enabled = true
					})

					local emitter8 = createinstinctParticle2(part, {
						Texture = "rbxassetid://16846725471",
						Color = ColorSequence.new(Color3.fromRGB(137, 34, 255)),
						Lifetime = NumberRange.new(1.5, 2.5),
						Rate = 10,
						Rotation = NumberRange.new(-360, 360),
						RotSpeed = NumberRange.new(-15, 15),
						EmissionDirection = Enum.NormalId.Top,
						Speed = NumberRange.new(0.001),
						Size = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.1, 1.1124),
							NumberSequenceKeypoint.new(0.2, 1.21852),
							NumberSequenceKeypoint.new(0.3, 1.31763),
							NumberSequenceKeypoint.new(0.4, 1.40884),
							NumberSequenceKeypoint.new(0.5, 1.49102),
							NumberSequenceKeypoint.new(0.6, 1.56275),
							NumberSequenceKeypoint.new(0.7, 1.62213),
							NumberSequenceKeypoint.new(0.8, 1.66668),
							NumberSequenceKeypoint.new(0.9, 1.6932),
							NumberSequenceKeypoint.new(1, 1.7),
							NumberSequenceKeypoint.new(1, 1.7)
						}),
						LightEmission = 1,
						Orientation = Enum.ParticleOrientation.FacingCamera,
						SpreadAngle = Vector2.new(25, 25),
						Shape = Enum.ParticleEmitterShape.Box,
						ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
						Brightness = 0.10000000149011612,
						ZOffset = -1,
						Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 0.1) }),
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.103066, 0.75625),
							NumberSequenceKeypoint.new(0.2, 0.0148441),
							NumberSequenceKeypoint.new(0.3, 0.03443),
							NumberSequenceKeypoint.new(0.4, 0.0633354),
							NumberSequenceKeypoint.new(0.5, 0.10343),
							NumberSequenceKeypoint.new(0.6, 0.157778),
							NumberSequenceKeypoint.new(0.7, 0.231678),
							NumberSequenceKeypoint.new(0.8, 0.335586),
							NumberSequenceKeypoint.new(0.9, 0.496603),
							NumberSequenceKeypoint.new(1, 0.999674),
							NumberSequenceKeypoint.new(1, 1)
						}),
						FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
						FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
						VelocityInheritance = 0,
						LockedToPart = true,
						Enabled = true
					})

					local emittersToAdd = { emitter2, emitter3, emitter4, emitter5, emitter6, emitter7, emitter8 }
					for _, e in ipairs(emittersToAdd) do
						table.insert(activeEmitters[part], e)
					end
				end
			end
		end
	end

	local function isPartWalkableGround(part)
		if not part or not part:IsA("BasePart") then
			return false
		end
		if not part.CanCollide then
			return false
		end
		if character and part:IsDescendantOf(character) then
			return false
		end
		local parent = part.Parent
		if parent and parent:IsA("Model") and parent:FindFirstChildOfClass("Humanoid") then
			return false
		end
		return true
	end

	local function findGroundStandPos(xzPos, maxDropDist, requireClearHead)
		local rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		if character then
			rayParams.FilterDescendantsInstances = { character }
		end

		local downOrigin = Vector3.new(xzPos.X, xzPos.Y + 6, xzPos.Z)
		local downHit = workspace:Raycast(downOrigin, Vector3.new(0, -(maxDropDist + 6), 0), rayParams)
		if not downHit then
			return nil
		end
		if not isPartWalkableGround(downHit.Instance) then
			return nil
		end
		if downHit.Normal.Y < 0.6 then
			return nil
		end

		local standPos = downHit.Position + Vector3.new(0, 3.1, 0)
		if requireClearHead then
			local headClear = workspace:Raycast(standPos, Vector3.new(0, 4.2, 0), rayParams)
			if headClear and isPartWalkableGround(headClear.Instance) then
				return nil
			end
		end

		return standPos
	end

	local function forceFaceDirection(directionVector, duration)
		if not humanoid or not hrp then return end
		humanoid.AutoRotate = false
		local flat = Vector3.new(directionVector.X, 0, directionVector.Z)
		if flat.Magnitude < 1e-4 then
			humanoid.AutoRotate = true
			return
		end
		local lookDir = flat.Unit
		hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + lookDir)
		task.delay(duration, function()
			if humanoid then
				humanoid.AutoRotate = true
			end
		end)
	end

	local function getSafeTargetPosFromVector(startPos, moveVec)
		local desiredPos = startPos + moveVec
		local rayOrigin = startPos + Vector3.new(0, 1, 0)
		local rayDelta = desiredPos - startPos
		if rayDelta.Magnitude > 0.1 then
			local rayParams = RaycastParams.new()
			rayParams.FilterType = Enum.RaycastFilterType.Exclude
			rayParams.FilterDescendantsInstances = { character }
			local hit = workspace:Raycast(rayOrigin, rayDelta, rayParams)
			if hit and isPartWalkableGround(hit.Instance) then
				local safeDist = math.max(1.5, (hit.Position - rayOrigin).Magnitude - 2.5)
				desiredPos = startPos + (rayDelta.Unit * safeDist)
			end
		end

		local groundedPos = findGroundStandPos(desiredPos, 16, false)
		if groundedPos then
			return groundedPos, true
		end

		for ratio = 0.75, 0.25, -0.25 do
			local stepPos = startPos + (moveVec * ratio)
			local stepGround = findGroundStandPos(stepPos, 12, false)
			if stepGround then
				return stepGround, true
			end
		end

		return desiredPos, false
	end

	local function dodgeToVector(moveVec, animDirection, customDuration, allowAirFallback)
		if not humanoid or not hrp or humanoid.Health <= 0 then return end

		local startCFrame = hrp.CFrame
		local targetPos, hasGround = getSafeTargetPosFromVector(startCFrame.Position, moveVec)
		if not targetPos or (not hasGround and not allowAirFallback) then
			return
		end

		emitDodgeVFX()

		if animDirection == -1 or animDirection == 1 then
			lastDodgeDirection = animDirection
		end

		local targetCFrame = CFrame.new(targetPos) * (startCFrame - startCFrame.Position)

		local track = animDirection == -1 and leftTrack or rightTrack
		if track then
			track:Play()
		end

		playNextInstinctSound()

		if activeDodgeTween then
			activeDodgeTween:Cancel()
			activeDodgeTween = nil
		end

		local tweenDuration = math.max(0.02, customDuration or instincttime)
		activeDodgeTween = TweenService:Create(
			hrp,
			TweenInfo.new(tweenDuration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ CFrame = targetCFrame }
		)
		activeDodgeTween:Play()

		task.delay(tweenDuration, function()
			if humanoid and hrp then
				if moveVec.Magnitude > 1e-3 then
					forceFaceDirection(-moveVec, 0.25)
				end
				if track and track.IsPlaying then
					track:Stop(0)
				end
			end
		end)
	end

	local function triggerRandomDodgeBurst()
		if not humanoid or not hrp or humanoid.Health <= 0 then return end

		randomDodgeBurstId += 1
		local currentBurstId = randomDodgeBurstId
		randomDodgeEndTime = os.clock() + randomDodgeDuration
		warn("Random Dodge Burst: 2s")

		task.spawn(function()
			while currentBurstId == randomDodgeBurstId and os.clock() < randomDodgeEndTime do
				if not humanoid or not hrp or humanoid.Health <= 0 then
					break
				end

				local rightVec = hrp.CFrame.RightVector
				local lookVec = hrp.CFrame.LookVector
				local flatRight = Vector3.new(rightVec.X, 0, rightVec.Z)
				flatRight = flatRight.Magnitude > 1e-4 and flatRight.Unit or Vector3.xAxis
				local flatLook = Vector3.new(lookVec.X, 0, lookVec.Z)
				flatLook = flatLook.Magnitude > 1e-4 and flatLook.Unit or Vector3.zAxis

				local angle = math.rad(math.random(0, 359))
				local dirVec = (flatRight * math.cos(angle) + flatLook * math.sin(angle))
				if dirVec.Magnitude > 1e-4 then
					dirVec = dirVec.Unit
				else
					dirVec = flatRight
				end

				local animDir = (dirVec:Dot(flatRight) < 0) and -1 or 1
				dodgeToVector(dirVec * instinctoffset, animDir, math.max(0.02, math.min(instincttime, randomDodgeInterval * 0.75)), false)

				task.wait(randomDodgeInterval)
			end
		end)
	end

	local function findNearestSafeSpot()
		if not hrp or not character then return nil end

		local originPos = hrp.Position
		local bestSpot = nil
		local bestDist = math.huge
		local step = 5

		for dx = -antiFallScanRadius, antiFallScanRadius, step do
			for dz = -antiFallScanRadius, antiFallScanRadius, step do
				local candidateXZ = Vector3.new(originPos.X + dx, originPos.Y, originPos.Z + dz)
				local standPos = findGroundStandPos(candidateXZ, 220, true)
				if standPos then
					local dist = (standPos - originPos).Magnitude
					if dist < bestDist then
						bestDist = dist
						bestSpot = standPos
					end
				end
			end
		end

		return bestSpot
	end

	local function performAntiFallSave()
		if not antiFallEnabled or not character or not hrp or not humanoid or humanoid.Health <= 0 then
			canAntiFall = true
			return
		end

		local safeSpot = findNearestSafeSpot()
		if safeSpot then
			playNextInstinctSound()
			emitDodgeVFX()
			if activeDodgeTween then
				activeDodgeTween:Cancel()
				activeDodgeTween = nil
			end
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
			hrp.CFrame = CFrame.new(safeSpot) * (hrp.CFrame - hrp.CFrame.Position)
		end

		task.delay(antiFallCooldown, function()
			canAntiFall = true
		end)
	end

	local function triggerAntiFall(fastPush)
		if not antiFallEnabled or not canAntiFall or antiFallPending then return end
		if not character or not hrp or not humanoid or humanoid.Health <= 0 then return end

		canAntiFall = false

		if fastPush then
			performAntiFallSave()
			return
		end

		antiFallPending = true
		task.delay(antiFallDelay, function()
			antiFallPending = false
			if not antiFallEnabled or not character or not hrp or not humanoid or humanoid.Health <= 0 then
				canAntiFall = true
				return
			end

			local state = humanoid:GetState()
			local stillFalling = (state == Enum.HumanoidStateType.Freefall) or (hrp.AssemblyLinearVelocity.Y < antiFallFallSpeedThreshold * 0.5)
			if not stillFalling then
				canAntiFall = true
				return
			end

			performAntiFallSave()
		end)
	end

	local function isPartBelongingToAnyCharacter(part)
		local current = part.Parent
		while current and current ~= workspace do
			if current:IsA("Model") then
				if current:FindFirstChildOfClass("Humanoid") or Players:GetPlayerFromCharacter(current) then
					return true
				end
			end
			current = current.Parent
		end
		return false
	end

	local function isExcludedObjectPart(part)
		if not part or not part:IsA("BasePart") then
			return true
		end
		if not part.CanCollide and not detectNonCollidableParts then
			return true
		end
		if character and part:IsDescendantOf(character) then
			return true
		end
		if isPartBelongingToAnyCharacter(part) then
			return true
		end
		local maxDim = math.max(part.Size.X, part.Size.Y, part.Size.Z)
		if maxDim > 25 then
			return true
		end
		return false
	end

	local function getPartVelocity(part, dt)
		local assemblyVel = part.AssemblyLinearVelocity
		local prevPos = partPreviousPositions[part]
		local prevVel = partEstimatedVelocities[part]
		local currentPos = part.Position

		local posVel
		if prevPos and dt > 1e-4 then
			posVel = (currentPos - prevPos) / dt
		end

		partPreviousPositions[part] = currentPos

		local chosenVel = Vector3.zero
		if not part.CanCollide then
			if posVel and posVel.Magnitude > 0.25 then
				chosenVel = posVel
			elseif assemblyVel.Magnitude > 0 then
				chosenVel = assemblyVel
			end
		else
			if posVel and assemblyVel.Magnitude > 1 then
				chosenVel = posVel.Magnitude > assemblyVel.Magnitude * 0.6 and posVel or assemblyVel
			elseif posVel then
				chosenVel = posVel
			elseif assemblyVel.Magnitude > 0 then
				chosenVel = assemblyVel
			end
		end

		if prevVel and chosenVel.Magnitude > 0 then
			chosenVel = prevVel:Lerp(chosenVel, 0.7)
		end
		partEstimatedVelocities[part] = chosenVel

		return chosenVel
	end

	local function getPlayerVelocity(otherPlayer, otherRoot, dt)
		local vel = otherRoot.AssemblyLinearVelocity
		local prevPos = playerPreviousPositions[otherPlayer]
		local prevVel = playerEstimatedVelocities[otherPlayer]
		local currentPos = otherRoot.Position

		if prevPos and dt > 1e-4 then
			local posVel = (currentPos - prevPos) / dt
			if posVel.Magnitude > vel.Magnitude * 0.6 then
				vel = posVel
			end
		end
		playerPreviousPositions[otherPlayer] = currentPos

		if prevVel and vel.Magnitude > 0 then
			vel = prevVel:Lerp(vel, 0.7)
		end
		playerEstimatedVelocities[otherPlayer] = vel

		return vel
	end

	local function evaluateProjectileThreat(part, vel, charCenter, charVel)
		local speed = vel.Magnitude
		if speed > maxThreatSpeed then
			return false, nil, nil
		end

		local partPos = part.Position
		local toChar = charCenter - partPos
		local dist = toChar.Magnitude
		if dist > instinctdetectdistance + 5 then
			return false, nil, nil
		end

		local partRadius = math.max(part.Size.X, part.Size.Y, part.Size.Z) * 0.5
		local minSpeed = (not part.CanCollide) and minNonCollidableSpeed or minProjectileSpeed

		if dist <= dodgeHitRadius + partRadius + 2.0 and (not part.CanCollide or speed >= minSpeed * 0.5) then
			return true, 0.04, partRadius
		end

		if speed < minSpeed then
			return false, nil, nil
		end

		if dist <= orbitEvadeRadius + partRadius and speed >= math.min(orbitMinSpeed, minSpeed * 1.5) then
			local tOrbit = math.clamp(dist / math.max(speed, 1), 0.02, maxImpactTime)
			return true, tOrbit, partRadius
		end

		local relVel = vel - charVel
		local relSpeed = relVel.Magnitude
		if relSpeed < minSpeed * 0.5 then
			return false, nil, nil
		end

		local relDir = relVel / relSpeed
		local dirToChar = toChar.Unit

		local alignment = relDir:Dot(dirToChar)
		if alignment < 0.3 then
			return false, nil, nil
		end

		local tClosest = toChar:Dot(relVel) / (relSpeed * relSpeed)
		if tClosest < 0 or tClosest > maxImpactTime then
			return false, nil, nil
		end

		local closestPoint = partPos + (relVel * tClosest)
		local missDistance = (charCenter - closestPoint).Magnitude

		local effectiveThreatRadius = dodgeHitRadius + math.min(partRadius, 5.0)
		if missDistance > effectiveThreatRadius then
			return false, nil, nil
		end

		local rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		local excludeList = {}
		if character then
			table.insert(excludeList, character)
		end
		table.insert(excludeList, part)
		rayParams.FilterDescendantsInstances = excludeList

		local rayDist = math.min(dist, (closestPoint - partPos).Magnitude)
		if rayDist > 1 then
			local wallHit = workspace:Raycast(partPos, relDir * rayDist, rayParams)
			if wallHit and wallHit.Instance and wallHit.Instance.CanCollide and not isPartBelongingToAnyCharacter(wallHit.Instance) then
				return false, nil, nil
			end
		end

		return true, tClosest, partRadius
	end

	local function evaluatePlayerThreat(otherPlayer, otherChar, otherRoot, vel, charCenter, charVel)
		local speed = vel.Magnitude
		if speed > maxThreatSpeed then
			return false, nil, nil, nil, nil
		end

		local rootPos = otherRoot.Position
		local toChar = charCenter - rootPos
		local dist = toChar.Magnitude
		if dist > math.max(instinctdetectdistance, playerEvadeRadius + 6) then
			return false, nil, nil, nil, nil
		end

		if dist <= playerEvadeRadius and speed >= playerMinSpeed then
			local tOrbit = math.clamp(dist / math.max(speed, 4), 0.04, maxImpactTime)
			return true, tOrbit, rootPos, vel - charVel, 2.5
		end

		local relVel = vel - charVel
		local relSpeed = relVel.Magnitude
		if relSpeed < playerMinSpeed then
			return false, nil, nil, nil, nil
		end

		local relDir = relVel / relSpeed
		local dirToChar = toChar.Unit
		local alignment = relDir:Dot(dirToChar)
		if alignment < 0.3 then
			return false, nil, nil, nil, nil
		end

		local tClosest = toChar:Dot(relVel) / (relSpeed * relSpeed)
		if tClosest < 0 or tClosest > maxImpactTime then
			return false, nil, nil, nil, nil
		end

		local closestPoint = rootPos + (relVel * tClosest)
		local missDistance = (charCenter - closestPoint).Magnitude
		if missDistance > dodgeHitRadius + 1.5 then
			return false, nil, nil, nil, nil
		end

		return true, tClosest, rootPos, relVel, 2.5
	end

	local function distPointToSegment(pt, segStart, segEnd)
		local segDelta = segEnd - segStart
		local lenSq = segDelta:Dot(segDelta)
		if lenSq < 1e-6 then
			return (pt - segStart).Magnitude
		end
		local t = math.clamp((pt - segStart):Dot(segDelta) / lenSq, 0, 1)
		local closest = segStart + (segDelta * t)
		return (pt - closest).Magnitude
	end

	local function scoreCandidatePoint(candidatePos, threats)
		local worstSafety = math.huge
		for _, threat in ipairs(threats) do
			local segStart = threat.partPos
			local segEnd = threat.partPos + (threat.relVel * threat.tClosest)
			local distToThreatPath = distPointToSegment(candidatePos, segStart, segEnd)
			local minSafeDist = threat.partRadius + 5.0
			local safetyMargin = distToThreatPath - minSafeDist
			if safetyMargin < worstSafety then
				worstSafety = safetyMargin
			end
		end
		return worstSafety
	end

	local function setupChar(char)
		character = char
		humanoid = char:WaitForChild("Humanoid")
		hrp = char:WaitForChild("HumanoidRootPart")
		canAntiFall = true
		antiFallPending = false
		randomDodgeEndTime = 0
		randomDodgeBurstId += 1
		table.clear(partPreviousPositions)
		table.clear(partEstimatedVelocities)

		local leftAnim = Instance.new("Animation")
		leftAnim.AnimationId = leftdodge
		local rightAnim = Instance.new("Animation")
		rightAnim.AnimationId = rightdodge
		leftTrack = humanoid:LoadAnimation(leftAnim)
		rightTrack = humanoid:LoadAnimation(rightAnim)

		for _, s in ipairs(dodgeSounds) do
			s:Destroy()
		end
		dodgeSounds = {}
		currentSoundIndex = 1

		for _, soundId in ipairs(instinctSounds) do
			local sound = Instance.new("Sound")
			sound.SoundId = soundId
			sound.Volume = 1
			sound.Parent = hrp
			table.insert(dodgeSounds, sound)
		end

		emitVFX(char)
	end

	if player.Character then
		player.Character:WaitForChild("HumanoidRootPart")
		setupChar(player.Character)
	end

	player.CharacterAdded:Connect(function(newCharacter)
		newCharacter:WaitForChild("HumanoidRootPart")
		setupChar(newCharacter)
	end)

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "AnimatedToggleButtonUI"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = player:WaitForChild("PlayerGui")

	local buttonContainer = Instance.new("Frame")
	buttonContainer.Size = UDim2.new(0, 80, 0, 80)
	buttonContainer.Position = UDim2.new(1, -110, 1, -385)
	buttonContainer.AnchorPoint = Vector2.new(0.5, 0.5)
	buttonContainer.BackgroundTransparency = 1
	buttonContainer.Parent = screenGui

	local randomDodgeBtn = Instance.new("TextButton")
	randomDodgeBtn.Name = "RandomDodgeButton"
	randomDodgeBtn.Size = UDim2.new(0, 84, 0, 28)
	randomDodgeBtn.Position = UDim2.new(0.5, 0, 0, -44)
	randomDodgeBtn.AnchorPoint = Vector2.new(0.5, 0.5)
	randomDodgeBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
	randomDodgeBtn.AutoButtonColor = false
	randomDodgeBtn.Text = "RND DODGE"
	randomDodgeBtn.Font = Enum.Font.GothamBold
	randomDodgeBtn.TextSize = 10
	randomDodgeBtn.TextColor3 = Color3.fromRGB(164, 220, 255)
	randomDodgeBtn.Parent = buttonContainer
	Instance.new("UICorner", randomDodgeBtn).CornerRadius = UDim.new(0, 8)

	local randomDodgeStroke = Instance.new("UIStroke")
	randomDodgeStroke.Color = Color3.fromRGB(0, 187, 255)
	randomDodgeStroke.Thickness = 1.5
	randomDodgeStroke.Transparency = 0.35
	randomDodgeStroke.Parent = randomDodgeBtn

	local outerGlow = Instance.new("Frame")
	outerGlow.Size = UDim2.new(1, 20, 1, 20)
	outerGlow.Position = UDim2.new(0.5, 0, 0.5, 0)
	outerGlow.AnchorPoint = Vector2.new(0.5, 0.5)
	outerGlow.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
	outerGlow.BackgroundTransparency = 0.7
	outerGlow.Parent = buttonContainer
	Instance.new("UICorner", outerGlow).CornerRadius = UDim.new(1, 0)

	local pulseRing = Instance.new("Frame")
	pulseRing.Size = UDim2.new(1, 0, 1, 0)
	pulseRing.Position = UDim2.new(0.5, 0, 0.5, 0)
	pulseRing.AnchorPoint = Vector2.new(0.5, 0.5)
	pulseRing.BackgroundTransparency = 1
	pulseRing.Parent = buttonContainer

	local pulseStroke = Instance.new("UIStroke")
	pulseStroke.Color = Color3.fromRGB(255, 50, 50)
	pulseStroke.Thickness = 3
	pulseStroke.Transparency = 0.5
	pulseStroke.Parent = pulseRing
	Instance.new("UICorner", pulseRing).CornerRadius = UDim.new(1, 0)

	local mainButton = Instance.new("ImageButton")
	mainButton.Size = UDim2.new(1, 0, 1, 0)
	mainButton.Position = UDim2.new(0.5, 0, 0.5, 0)
	mainButton.AnchorPoint = Vector2.new(0.5, 0.5)
	mainButton.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
	mainButton.AutoButtonColor = false
	mainButton.Parent = buttonContainer
	Instance.new("UICorner", mainButton).CornerRadius = UDim.new(1, 0)

	local buttonStroke = Instance.new("UIStroke")
	buttonStroke.Color = Color3.fromRGB(255, 50, 50)
	buttonStroke.Thickness = 3
	buttonStroke.Parent = mainButton

	local iconFrame = Instance.new("Frame")
	iconFrame.Size = UDim2.new(0.6, 0, 0.6, 0)
	iconFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	iconFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	iconFrame.BackgroundTransparency = 1
	iconFrame.Parent = mainButton

	local eyeOuter = Instance.new("Frame")
	eyeOuter.Size = UDim2.new(1, 0, 0.5, 0)
	eyeOuter.Position = UDim2.new(0.5, 0, 0.5, 0)
	eyeOuter.AnchorPoint = Vector2.new(0.5, 0.5)
	eyeOuter.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
	eyeOuter.Parent = iconFrame
	Instance.new("UICorner", eyeOuter).CornerRadius = UDim.new(1, 0)

	local eyeInner = Instance.new("Frame")
	eyeInner.Size = UDim2.new(0.4, 0, 0.8, 0)
	eyeInner.Position = UDim2.new(0.5, 0, 0.5, 0)
	eyeInner.AnchorPoint = Vector2.new(0.5, 0.5)
	eyeInner.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
	eyeInner.Parent = eyeOuter
	Instance.new("UICorner", eyeInner).CornerRadius = UDim.new(1, 0)

	local eyePupil = Instance.new("Frame")
	eyePupil.Size = UDim2.new(0.5, 0, 0.6, 0)
	eyePupil.Position = UDim2.new(0.5, 0, 0.5, 0)
	eyePupil.AnchorPoint = Vector2.new(0.5, 0.5)
	eyePupil.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
	eyePupil.Parent = eyeInner
	Instance.new("UICorner", eyePupil).CornerRadius = UDim.new(1, 0)

	local statusText = Instance.new("TextLabel")
	statusText.Size = UDim2.new(2, 0, 0, 20)
	statusText.Position = UDim2.new(0.5, 0, 1, 15)
	statusText.AnchorPoint = Vector2.new(0.5, 0)
	statusText.BackgroundTransparency = 1
	statusText.Text = dodgeEnabled and "ON" or "OFF"
	statusText.Font = Enum.Font.GothamBold
	statusText.TextSize = 14
	statusText.TextColor3 = dodgeEnabled and Color3.fromRGB(0, 200, 255) or Color3.fromRGB(255, 50, 50)
	statusText.Parent = buttonContainer

	local settingsButton = Instance.new("TextButton")
	settingsButton.Name = "SettingsButton"
	settingsButton.Size = UDim2.new(0, 84, 0, 28)
	settingsButton.Position = UDim2.new(0.5, 0, 1, 38)
	settingsButton.AnchorPoint = Vector2.new(0.5, 0)
	settingsButton.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
	settingsButton.AutoButtonColor = false
	settingsButton.Text = "SETTINGS"
	settingsButton.Font = Enum.Font.GothamBold
	settingsButton.TextSize = 11
	settingsButton.TextColor3 = Color3.fromRGB(164, 220, 255)
	settingsButton.Parent = buttonContainer
	Instance.new("UICorner", settingsButton).CornerRadius = UDim.new(0, 8)

	local settingsBtnStroke = Instance.new("UIStroke")
	settingsBtnStroke.Color = Color3.fromRGB(0, 187, 255)
	settingsBtnStroke.Thickness = 1.5
	settingsBtnStroke.Transparency = 0.35
	settingsBtnStroke.Parent = settingsButton

	local settingsPanel = Instance.new("Frame")
	settingsPanel.Name = "SettingsPanel"
	settingsPanel.Size = UDim2.new(0, 272, 0, 352)
	settingsPanel.Position = UDim2.new(1, -165, 1, -385)
	settingsPanel.AnchorPoint = Vector2.new(1, 0.5)
	settingsPanel.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
	settingsPanel.BorderSizePixel = 0
	settingsPanel.Visible = false
	settingsPanel.Parent = screenGui
	Instance.new("UICorner", settingsPanel).CornerRadius = UDim.new(0, 12)

	local panelStroke = Instance.new("UIStroke")
	panelStroke.Color = Color3.fromRGB(0, 200, 255)
	panelStroke.Thickness = 2
	panelStroke.Transparency = 0.25
	panelStroke.Parent = settingsPanel

	local panelHeader = Instance.new("Frame")
	panelHeader.Size = UDim2.new(1, 0, 0, 36)
	panelHeader.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
	panelHeader.BorderSizePixel = 0
	panelHeader.Parent = settingsPanel
	Instance.new("UICorner", panelHeader).CornerRadius = UDim.new(0, 12)

	local panelTitle = Instance.new("TextLabel")
	panelTitle.Size = UDim2.new(1, -44, 1, 0)
	panelTitle.Position = UDim2.new(0, 14, 0, 0)
	panelTitle.BackgroundTransparency = 1
	panelTitle.Text = "INSTINCT SETTINGS"
	panelTitle.TextXAlignment = Enum.TextXAlignment.Left
	panelTitle.Font = Enum.Font.GothamBold
	panelTitle.TextSize = 13
	panelTitle.TextColor3 = Color3.fromRGB(0, 200, 255)
	panelTitle.Parent = panelHeader

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.new(0, 28, 0, 28)
	closeBtn.Position = UDim2.new(1, -34, 0.5, 0)
	closeBtn.AnchorPoint = Vector2.new(0, 0.5)
	closeBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
	closeBtn.Text = "X"
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 12
	closeBtn.TextColor3 = Color3.fromRGB(255, 80, 80)
	closeBtn.Parent = panelHeader
	Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

	local tabBar = Instance.new("Frame")
	tabBar.Name = "TabBar"
	tabBar.Size = UDim2.new(1, -16, 0, 30)
	tabBar.Position = UDim2.new(0, 8, 0, 42)
	tabBar.BackgroundTransparency = 1
	tabBar.Parent = settingsPanel

	local dodgeTabBtn = Instance.new("TextButton")
	dodgeTabBtn.Name = "DodgeTab"
	dodgeTabBtn.Size = UDim2.new(0.5, -4, 1, 0)
	dodgeTabBtn.Position = UDim2.new(0, 0, 0, 0)
	dodgeTabBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
	dodgeTabBtn.Text = "DODGE"
	dodgeTabBtn.Font = Enum.Font.GothamBold
	dodgeTabBtn.TextSize = 11
	dodgeTabBtn.TextColor3 = Color3.fromRGB(20, 20, 25)
	dodgeTabBtn.AutoButtonColor = false
	dodgeTabBtn.Parent = tabBar
	Instance.new("UICorner", dodgeTabBtn).CornerRadius = UDim.new(0, 7)

	local extrasTabBtn = Instance.new("TextButton")
	extrasTabBtn.Name = "ExtrasTab"
	extrasTabBtn.Size = UDim2.new(0.5, -4, 1, 0)
	extrasTabBtn.Position = UDim2.new(0.5, 4, 0, 0)
	extrasTabBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
	extrasTabBtn.Text = "EXTRAS"
	extrasTabBtn.Font = Enum.Font.GothamBold
	extrasTabBtn.TextSize = 11
	extrasTabBtn.TextColor3 = Color3.fromRGB(164, 220, 255)
	extrasTabBtn.AutoButtonColor = false
	extrasTabBtn.Parent = tabBar
	Instance.new("UICorner", extrasTabBtn).CornerRadius = UDim.new(0, 7)

	local dodgeScroll = Instance.new("ScrollingFrame")
	dodgeScroll.Name = "DodgeContent"
	dodgeScroll.Size = UDim2.new(1, -16, 1, -82)
	dodgeScroll.Position = UDim2.new(0, 8, 0, 78)
	dodgeScroll.BackgroundTransparency = 1
	dodgeScroll.ScrollBarThickness = 3
	dodgeScroll.ScrollBarImageColor3 = Color3.fromRGB(0, 200, 255)
	dodgeScroll.CanvasSize = UDim2.new(0, 0, 0, 290)
	dodgeScroll.Visible = true
	dodgeScroll.Parent = settingsPanel

	local dodgeListLayout = Instance.new("UIListLayout")
	dodgeListLayout.Padding = UDim.new(0, 8)
	dodgeListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	dodgeListLayout.Parent = dodgeScroll

	local extrasScroll = Instance.new("ScrollingFrame")
	extrasScroll.Name = "ExtrasContent"
	extrasScroll.Size = UDim2.new(1, -16, 1, -82)
	extrasScroll.Position = UDim2.new(0, 8, 0, 78)
	extrasScroll.BackgroundTransparency = 1
	extrasScroll.ScrollBarThickness = 3
	extrasScroll.ScrollBarImageColor3 = Color3.fromRGB(0, 200, 255)
	extrasScroll.CanvasSize = UDim2.new(0, 0, 0, 140)
	extrasScroll.Visible = false
	extrasScroll.Parent = settingsPanel

	local extrasListLayout = Instance.new("UIListLayout")
	extrasListLayout.Padding = UDim.new(0, 8)
	extrasListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	extrasListLayout.Parent = extrasScroll

	local function setActiveTab(tabName)
		local isDodge = tabName == "dodge"
		dodgeScroll.Visible = isDodge
		extrasScroll.Visible = not isDodge

		dodgeTabBtn.BackgroundColor3 = isDodge and Color3.fromRGB(0, 200, 255) or Color3.fromRGB(30, 30, 35)
		dodgeTabBtn.TextColor3 = isDodge and Color3.fromRGB(20, 20, 25) or Color3.fromRGB(164, 220, 255)

		extrasTabBtn.BackgroundColor3 = (not isDodge) and Color3.fromRGB(0, 200, 255) or Color3.fromRGB(30, 30, 35)
		extrasTabBtn.TextColor3 = (not isDodge) and Color3.fromRGB(20, 20, 25) or Color3.fromRGB(164, 220, 255)
	end

	local autoRow = Instance.new("Frame")
	autoRow.Size = UDim2.new(1, 0, 0, 42)
	autoRow.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
	autoRow.LayoutOrder = 1
	autoRow.Parent = dodgeScroll
	Instance.new("UICorner", autoRow).CornerRadius = UDim.new(0, 8)

	local autoRowStroke = Instance.new("UIStroke")
	autoRowStroke.Color = Color3.fromRGB(55, 55, 68)
	autoRowStroke.Thickness = 1
	autoRowStroke.Parent = autoRow

	local autoLabel = Instance.new("TextLabel")
	autoLabel.Size = UDim2.new(0.58, 0, 1, 0)
	autoLabel.Position = UDim2.new(0, 10, 0, 0)
	autoLabel.BackgroundTransparency = 1
	autoLabel.Text = "Auto Dodge"
	autoLabel.TextXAlignment = Enum.TextXAlignment.Left
	autoLabel.Font = Enum.Font.GothamBold
	autoLabel.TextSize = 12
	autoLabel.TextColor3 = Color3.fromRGB(220, 235, 255)
	autoLabel.Parent = autoRow

	local autoToggleBtn = Instance.new("TextButton")
	autoToggleBtn.Size = UDim2.new(0, 76, 0, 28)
	autoToggleBtn.Position = UDim2.new(1, -86, 0.5, 0)
	autoToggleBtn.AnchorPoint = Vector2.new(0, 0.5)
	autoToggleBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
	autoToggleBtn.Text = "OFF"
	autoToggleBtn.Font = Enum.Font.GothamBold
	autoToggleBtn.TextSize = 12
	autoToggleBtn.TextColor3 = Color3.fromRGB(20, 20, 25)
	autoToggleBtn.Parent = autoRow
	Instance.new("UICorner", autoToggleBtn).CornerRadius = UDim.new(0, 6)

	local targetModeRow = Instance.new("Frame")
	targetModeRow.Size = UDim2.new(1, 0, 0, 42)
	targetModeRow.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
	targetModeRow.LayoutOrder = 2
	targetModeRow.Parent = dodgeScroll
	Instance.new("UICorner", targetModeRow).CornerRadius = UDim.new(0, 8)

	local targetModeStroke = Instance.new("UIStroke")
	targetModeStroke.Color = Color3.fromRGB(55, 55, 68)
	targetModeStroke.Thickness = 1
	targetModeStroke.Parent = targetModeRow

	local targetModeLabel = Instance.new("TextLabel")
	targetModeLabel.Size = UDim2.new(0.46, 0, 1, 0)
	targetModeLabel.Position = UDim2.new(0, 10, 0, 0)
	targetModeLabel.BackgroundTransparency = 1
	targetModeLabel.Text = "Dodge Target"
	targetModeLabel.TextXAlignment = Enum.TextXAlignment.Left
	targetModeLabel.Font = Enum.Font.GothamBold
	targetModeLabel.TextSize = 12
	targetModeLabel.TextColor3 = Color3.fromRGB(220, 235, 255)
	targetModeLabel.Parent = targetModeRow

	local targetModeBtn = Instance.new("TextButton")
	targetModeBtn.Size = UDim2.new(0, 104, 0, 28)
	targetModeBtn.Position = UDim2.new(1, -114, 0.5, 0)
	targetModeBtn.AnchorPoint = Vector2.new(0, 0.5)
	targetModeBtn.BackgroundColor3 = Color3.fromRGB(0, 187, 255)
	targetModeBtn.Text = dodgeTargetMode
	targetModeBtn.Font = Enum.Font.GothamBold
	targetModeBtn.TextSize = 11
	targetModeBtn.TextColor3 = Color3.fromRGB(20, 20, 25)
	targetModeBtn.Parent = targetModeRow
	Instance.new("UICorner", targetModeBtn).CornerRadius = UDim.new(0, 6)

	local targetModes = { "BOTH", "OBJECTS", "PLAYERS" }
	local function cycleDodgeTargetMode()
		local idx = table.find(targetModes, dodgeTargetMode) or 1
		idx = (idx % #targetModes) + 1
		dodgeTargetMode = targetModes[idx]
		targetModeBtn.Text = dodgeTargetMode
		warn("Dodge Target:", dodgeTargetMode)
	end

	local function createNumericSetting(parentContainer, order, labelText, minVal, maxVal, stepVal, initialVal, suffix, onChange)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 54)
		row.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
		row.LayoutOrder = order
		row.Parent = parentContainer
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

		local rowStroke = Instance.new("UIStroke")
		rowStroke.Color = Color3.fromRGB(55, 55, 68)
		rowStroke.Thickness = 1
		rowStroke.Parent = row

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0.62, 0, 0, 20)
		lbl.Position = UDim2.new(0, 10, 0, 4)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelText
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 11
		lbl.TextColor3 = Color3.fromRGB(220, 235, 255)
		lbl.Parent = row

		local box = Instance.new("TextBox")
		box.Size = UDim2.new(0, 68, 0, 20)
		box.Position = UDim2.new(1, -78, 0, 4)
		box.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
		box.Text = tostring(initialVal) .. suffix
		box.Font = Enum.Font.GothamBold
		box.TextSize = 11
		box.TextColor3 = Color3.fromRGB(0, 200, 255)
		box.ClearTextOnFocus = false
		box.Parent = row
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 5)

		local trackBg = Instance.new("Frame")
		trackBg.Size = UDim2.new(1, -20, 0, 8)
		trackBg.Position = UDim2.new(0, 10, 1, -16)
		trackBg.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
		trackBg.BorderSizePixel = 0
		trackBg.Parent = row
		Instance.new("UICorner", trackBg).CornerRadius = UDim.new(1, 0)

		local fill = Instance.new("Frame")
		fill.Size = UDim2.new(0, 0, 1, 0)
		fill.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
		fill.BorderSizePixel = 0
		fill.Parent = trackBg
		Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

		local knob = Instance.new("TextButton")
		knob.Size = UDim2.new(0, 18, 0, 18)
		knob.Position = UDim2.new(0, 0, 0.5, 0)
		knob.AnchorPoint = Vector2.new(0.5, 0.5)
		knob.BackgroundColor3 = Color3.fromRGB(164, 220, 255)
		knob.Text = ""
		knob.AutoButtonColor = false
		knob.Parent = trackBg
		Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

		local currentVal = initialVal
		local sliding = false

		local function roundToStep(v)
			local clamped = math.clamp(v, minVal, maxVal)
			local snapped = math.floor((clamped / stepVal) + 0.5) * stepVal
			return math.clamp(math.floor(snapped * 1000 + 0.5) / 1000, minVal, maxVal)
		end

		local function applyValue(v, updateBox)
			currentVal = roundToStep(v)
			local alpha = (maxVal > minVal) and ((currentVal - minVal) / (maxVal - minVal)) or 0
			fill.Size = UDim2.new(alpha, 0, 1, 0)
			knob.Position = UDim2.new(alpha, 0, 0.5, 0)
			if updateBox then
				box.Text = tostring(currentVal) .. suffix
			end
			onChange(currentVal)
		end

		local function updateFromX(screenX)
			local absPos = trackBg.AbsolutePosition.X
			local absSize = math.max(1, trackBg.AbsoluteSize.X)
			local rel = math.clamp((screenX - absPos) / absSize, 0, 1)
			applyValue(minVal + rel * (maxVal - minVal), true)
		end

		knob.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				sliding = true
				updateFromX(input.Position.X)
			end
		end)

		trackBg.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				sliding = true
				updateFromX(input.Position.X)
			end
		end)

		UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				sliding = false
			end
		end)

		UserInputService.InputChanged:Connect(function(input)
			if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				updateFromX(input.Position.X)
			end
		end)

		box.FocusLost:Connect(function()
			local cleaned = string.gsub(box.Text, "[^%d%.%-]", "")
			local parsed = tonumber(cleaned)
			if parsed then
				applyValue(parsed, true)
			else
				box.Text = tostring(currentVal) .. suffix
			end
		end)

		applyValue(initialVal, true)
	end

	createNumericSetting(dodgeScroll, 3, "Detection Range", 4, 45, 1, instinctdetectdistance, " st", function(v)
		instinctdetectdistance = v
	end)

	createNumericSetting(dodgeScroll, 4, "Dodge Distance", 2, 25, 0.5, instinctoffset, " st", function(v)
		instinctoffset = v
	end)

	createNumericSetting(dodgeScroll, 5, "Dodge Duration", 0.02, 0.5, 0.01, instincttime, "s", function(v)
		instincttime = v
	end)

	local antiFallRow = Instance.new("Frame")
	antiFallRow.Size = UDim2.new(1, 0, 0, 42)
	antiFallRow.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
	antiFallRow.LayoutOrder = 1
	antiFallRow.Parent = extrasScroll
	Instance.new("UICorner", antiFallRow).CornerRadius = UDim.new(0, 8)

	local antiFallRowStroke = Instance.new("UIStroke")
	antiFallRowStroke.Color = Color3.fromRGB(55, 55, 68)
	antiFallRowStroke.Thickness = 1
	antiFallRowStroke.Parent = antiFallRow

	local antiFallLabel = Instance.new("TextLabel")
	antiFallLabel.Size = UDim2.new(0.58, 0, 1, 0)
	antiFallLabel.Position = UDim2.new(0, 10, 0, 0)
	antiFallLabel.BackgroundTransparency = 1
	antiFallLabel.Text = "AntiFall"
	antiFallLabel.TextXAlignment = Enum.TextXAlignment.Left
	antiFallLabel.Font = Enum.Font.GothamBold
	antiFallLabel.TextSize = 12
	antiFallLabel.TextColor3 = Color3.fromRGB(220, 235, 255)
	antiFallLabel.Parent = antiFallRow

	local antiFallToggleBtn = Instance.new("TextButton")
	antiFallToggleBtn.Size = UDim2.new(0, 76, 0, 28)
	antiFallToggleBtn.Position = UDim2.new(1, -86, 0.5, 0)
	antiFallToggleBtn.AnchorPoint = Vector2.new(0, 0.5)
	antiFallToggleBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
	antiFallToggleBtn.Text = "OFF"
	antiFallToggleBtn.Font = Enum.Font.GothamBold
	antiFallToggleBtn.TextSize = 12
	antiFallToggleBtn.TextColor3 = Color3.fromRGB(20, 20, 25)
	antiFallToggleBtn.Parent = antiFallRow
	Instance.new("UICorner", antiFallToggleBtn).CornerRadius = UDim.new(0, 6)

	local vfxRow = Instance.new("Frame")
	vfxRow.Size = UDim2.new(1, 0, 0, 42)
	vfxRow.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
	vfxRow.LayoutOrder = 2
	vfxRow.Parent = extrasScroll
	Instance.new("UICorner", vfxRow).CornerRadius = UDim.new(0, 8)

	local vfxRowStroke = Instance.new("UIStroke")
	vfxRowStroke.Color = Color3.fromRGB(55, 55, 68)
	vfxRowStroke.Thickness = 1
	vfxRowStroke.Parent = vfxRow

	local vfxLabel = Instance.new("TextLabel")
	vfxLabel.Size = UDim2.new(0.46, 0, 1, 0)
	vfxLabel.Position = UDim2.new(0, 10, 0, 0)
	vfxLabel.BackgroundTransparency = 1
	vfxLabel.Text = "VFX Quality"
	vfxLabel.TextXAlignment = Enum.TextXAlignment.Left
	vfxLabel.Font = Enum.Font.GothamBold
	vfxLabel.TextSize = 12
	vfxLabel.TextColor3 = Color3.fromRGB(220, 235, 255)
	vfxLabel.Parent = vfxRow

	local vfxQualityBtn = Instance.new("TextButton")
	vfxQualityBtn.Size = UDim2.new(0, 92, 0, 28)
	vfxQualityBtn.Position = UDim2.new(1, -102, 0.5, 0)
	vfxQualityBtn.AnchorPoint = Vector2.new(0, 0.5)
	vfxQualityBtn.BackgroundColor3 = Color3.fromRGB(0, 187, 255)
	vfxQualityBtn.Text = vfxQuality
	vfxQualityBtn.Font = Enum.Font.GothamBold
	vfxQualityBtn.TextSize = 11
	vfxQualityBtn.TextColor3 = Color3.fromRGB(20, 20, 25)
	vfxQualityBtn.Parent = vfxRow
	Instance.new("UICorner", vfxQualityBtn).CornerRadius = UDim.new(0, 6)

	local vfxModes = { "HIGH", "LOW", "OFF" }
	applyVfxQuality = function(mode)
		vfxQuality = mode
		vfxQualityBtn.Text = vfxQuality
		if vfxQuality == "OFF" then
			vfxQualityBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
			vfxRowStroke.Color = Color3.fromRGB(255, 50, 50)
		elseif vfxQuality == "LOW" then
			vfxQualityBtn.BackgroundColor3 = Color3.fromRGB(255, 195, 50)
			vfxRowStroke.Color = Color3.fromRGB(255, 195, 50)
		else
			vfxQualityBtn.BackgroundColor3 = Color3.fromRGB(0, 187, 255)
			vfxRowStroke.Color = Color3.fromRGB(0, 187, 255)
		end
		if character then
			emitVFX(character)
		end
	end

	local function cycleVfxQuality()
		local idx = table.find(vfxModes, vfxQuality) or 1
		idx = (idx % #vfxModes) + 1
		applyVfxQuality(vfxModes[idx])
		warn("VFX Quality:", vfxQuality)
	end

	local function refreshAntiFallUI()
		antiFallToggleBtn.Text = antiFallEnabled and "ON" or "OFF"
		antiFallToggleBtn.BackgroundColor3 = antiFallEnabled and Color3.fromRGB(0, 200, 255) or Color3.fromRGB(255, 50, 50)
		antiFallRowStroke.Color = antiFallEnabled and Color3.fromRGB(0, 200, 255) or Color3.fromRGB(55, 55, 68)
	end

	local function startPulse()
		if pulseConnection then return end
		local t = 0
		pulseConnection = RunService.Heartbeat:Connect(function(dt)
			if not dodgeEnabled then return end
			t += dt
			local s = 1 + math.sin(t * 3) * 0.1
			pulseRing.Size = UDim2.new(s, 0, s, 0)
			pulseStroke.Transparency = 0.5 + math.sin(t * 3) * 0.3
		end)
	end

	local function stopPulse()
		if pulseConnection then
			pulseConnection:Disconnect()
			pulseConnection = nil
		end
		pulseRing.Size = UDim2.new(1, 0, 1, 0)
		pulseStroke.Transparency = 0.5
	end

	local function animateButtonToggle(state)
		if isAnimating then return end
		isAnimating = true
		local color = state and Color3.fromRGB(0, 200, 255) or Color3.fromRGB(255, 50, 50)
		TweenService:Create(mainButton, TweenInfo.new(0.1), { Size = UDim2.new(0.85, 0, 0.85, 0) }):Play()
		task.wait(0.1)
		TweenService:Create(mainButton, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Size = UDim2.new(1, 0, 1, 0) }):Play()
		TweenService:Create(buttonStroke, TweenInfo.new(0.15), { Color = color }):Play()
		TweenService:Create(outerGlow, TweenInfo.new(0.15), { BackgroundColor3 = color }):Play()
		TweenService:Create(pulseStroke, TweenInfo.new(0.15), { Color = color }):Play()
		TweenService:Create(eyeOuter, TweenInfo.new(0.15), { BackgroundColor3 = color }):Play()
		TweenService:Create(eyePupil, TweenInfo.new(0.15), { BackgroundColor3 = color }):Play()
		TweenService:Create(statusText, TweenInfo.new(0.15), { TextColor3 = color }):Play()
		statusText.Text = state and "ON" or "OFF"
		if state then
			startPulse()
		else
			stopPulse()
		end
		task.wait(0.25)
		isAnimating = false
	end

	local function refreshAutoToggleUI()
		autoToggleBtn.Text = dodgeEnabled and "ON" or "OFF"
		autoToggleBtn.BackgroundColor3 = dodgeEnabled and Color3.fromRGB(0, 200, 255) or Color3.fromRGB(255, 50, 50)
		autoRowStroke.Color = dodgeEnabled and Color3.fromRGB(0, 200, 255) or Color3.fromRGB(55, 55, 68)
	end

	syncDodgeState = function(newState, sourceLabel)
		dodgeEnabled = newState
		if not dodgeEnabled then
			table.clear(partPreviousPositions)
			table.clear(partEstimatedVelocities)
			table.clear(playerPreviousPositions)
			table.clear(playerEstimatedVelocities)
		end
		refreshAutoToggleUI()
		animateButtonToggle(dodgeEnabled)
		if sourceLabel then
			warn("Dodge " .. sourceLabel .. ":", dodgeEnabled and "ON" or "OFF")
		else
			warn("Dodge:", dodgeEnabled and "ON" or "OFF")
		end
	end

	refreshAutoToggleUI()
	refreshAntiFallUI()
	applyVfxQuality(vfxQuality)
	animateButtonToggle(dodgeEnabled)

	local draggingPanel = false
	local dragStartPos = Vector2.zero
	local panelStartPos = UDim2.zero

	panelHeader.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingPanel = true
			dragStartPos = input.Position
			panelStartPos = settingsPanel.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					draggingPanel = false
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if draggingPanel and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStartPos
			settingsPanel.Position = UDim2.new(
				panelStartPos.X.Scale,
				panelStartPos.X.Offset + delta.X,
				panelStartPos.Y.Scale,
				panelStartPos.Y.Offset + delta.Y
			)
		end
	end)

	mainButton.MouseEnter:Connect(function()
		TweenService:Create(buttonContainer, TweenInfo.new(0.2), { Size = UDim2.new(0, 88, 0, 88) }):Play()
	end)

	mainButton.MouseLeave:Connect(function()
		TweenService:Create(buttonContainer, TweenInfo.new(0.2), { Size = UDim2.new(0, 80, 0, 80) }):Play()
	end)

	mainButton.MouseButton1Click:Connect(function()
		syncDodgeState(not dodgeEnabled, "via Button")
	end)

	randomDodgeBtn.MouseButton1Click:Connect(triggerRandomDodgeBurst)

	autoToggleBtn.MouseButton1Click:Connect(function()
		syncDodgeState(not dodgeEnabled, "via Settings")
	end)

	targetModeBtn.MouseButton1Click:Connect(cycleDodgeTargetMode)

	antiFallToggleBtn.MouseButton1Click:Connect(function()
		antiFallEnabled = not antiFallEnabled
		if not antiFallEnabled then
			antiFallPending = false
		end
		refreshAntiFallUI()
		warn("AntiFall via Extras:", antiFallEnabled and "ON" or "OFF")
	end)

	vfxQualityBtn.MouseButton1Click:Connect(cycleVfxQuality)

	dodgeTabBtn.MouseButton1Click:Connect(function()
		setActiveTab("dodge")
	end)

	extrasTabBtn.MouseButton1Click:Connect(function()
		setActiveTab("extras")
	end)

	settingsButton.MouseButton1Click:Connect(function()
		settingsPanel.Visible = not settingsPanel.Visible
	end)

	closeBtn.MouseButton1Click:Connect(function()
		settingsPanel.Visible = false
	end)

	UserInputService.InputBegan:Connect(function(input, gp)
		if gp then return end
		if input.KeyCode == instinctkey then
			syncDodgeState(not dodgeEnabled, nil)
		end
	end)

	RunService.Heartbeat:Connect(function(deltaTime)
		if not character or not hrp or not humanoid or humanoid.Health <= 0 then
			return
		end

		if antiFallEnabled and canAntiFall and not antiFallPending then
			local state = humanoid:GetState()
			local vy = hrp.AssemblyLinearVelocity.Y
			local fastPushOff = vy < (antiFallFallSpeedThreshold * 1.4)
			if (state == Enum.HumanoidStateType.Freefall and vy < antiFallFallSpeedThreshold) or fastPushOff then
				triggerAntiFall(fastPushOff)
			end
		end

		if not dodgeEnabled then
			return
		end

		local now = os.clock()
		if now - lastScanTime < scanInterval then
			return
		end
		local dt = math.max(deltaTime, now - lastScanTime)
		lastScanTime = now

		local charCenter = hrp.Position + Vector3.new(0, 0.5, 0)
		local charVel = hrp.AssemblyLinearVelocity
		local searchHalfSize = instinctdetectdistance + 5
		local threats = {}

		local checkObjects = (dodgeTargetMode == "BOTH" or dodgeTargetMode == "OBJECTS")
		local checkPlayers = (dodgeTargetMode == "BOTH" or dodgeTargetMode == "PLAYERS")

		if checkObjects then
			local overlapParams = OverlapParams.new()
			overlapParams.FilterType = Enum.RaycastFilterType.Exclude
			overlapParams.FilterDescendantsInstances = { character }
			overlapParams.MaxParts = 400

			local parts = workspace:GetPartBoundsInBox(
				CFrame.new(charCenter),
				Vector3.new(searchHalfSize * 2, searchHalfSize * 2, searchHalfSize * 2),
				overlapParams
			)

			for _, part in ipairs(parts) do
				if not isExcludedObjectPart(part) then
					local vel = getPartVelocity(part, dt)
					local isThreat, tImpact, partRadius = evaluateProjectileThreat(part, vel, charCenter, charVel)
					if isThreat and tImpact then
						table.insert(threats, {
							partPos = part.Position,
							relVel = vel - charVel,
							tClosest = tImpact,
							partRadius = partRadius or 1,
							speed = vel.Magnitude,
						})
					end
				end
			end
		end

		if checkPlayers then
			for _, otherPlayer in ipairs(Players:GetPlayers()) do
				if otherPlayer ~= player then
					local otherChar = otherPlayer.Character
					local otherRoot = otherChar and otherChar:FindFirstChild("HumanoidRootPart")
					local otherHum = otherChar and otherChar:FindFirstChildOfClass("Humanoid")
					if otherRoot and otherHum and otherHum.Health > 0 then
						local vel = getPlayerVelocity(otherPlayer, otherRoot, dt)
						local isThreat, tImpact, rootPos, relVel, radius = evaluatePlayerThreat(otherPlayer, otherChar, otherRoot, vel, charCenter, charVel)
						if isThreat and tImpact then
							table.insert(threats, {
								partPos = rootPos,
								relVel = relVel,
								tClosest = tImpact,
								partRadius = radius or 2.5,
								speed = vel.Magnitude,
							})
						end
					end
				end
			end
		end

		for trackedPart, lastPos in pairs(partPreviousPositions) do
			if not trackedPart or not trackedPart.Parent or (lastPos - charCenter).Magnitude > searchHalfSize * 2.2 then
				partPreviousPositions[trackedPart] = nil
				partEstimatedVelocities[trackedPart] = nil
			end
		end

		if #threats > 0 then
			table.sort(threats, function(a, b)
				return a.tClosest < b.tClosest
			end)

			local anyFastThreat = false
			for _, threat in ipairs(threats) do
				if threat.speed >= fastThreatSpeedThreshold then
					anyFastThreat = true
					break
				end
			end

			local activeOffset = anyFastThreat and (instinctoffset * fastDodgeOffsetBoost) or instinctoffset
			local activeDuration = anyFastThreat and math.max(0.02, instincttime * fastDodgeDurationScale) or math.max(0.02, instincttime)

			local startPos = hrp.CFrame.Position
			local rightVec = hrp.CFrame.RightVector
			local lookVec = hrp.CFrame.LookVector
			local flatRight = Vector3.new(rightVec.X, 0, rightVec.Z)
			flatRight = flatRight.Magnitude > 1e-4 and flatRight.Unit or Vector3.xAxis
			local flatLook = Vector3.new(lookVec.X, 0, lookVec.Z)
			flatLook = flatLook.Magnitude > 1e-4 and flatLook.Unit or Vector3.zAxis

			local candidates = {
				{ vec = flatRight * activeOffset, animDir = 1 },
				{ vec = -flatRight * activeOffset, animDir = -1 },
				{ vec = flatLook * activeOffset, animDir = 1 },
				{ vec = -flatLook * activeOffset, animDir = -1 },
			}

			local bestGrounded = nil
			local bestGroundedScore = -math.huge
			local bestFallback = nil
			local bestFallbackScore = -math.huge

			for _, cand in ipairs(candidates) do
				local safePos, hasGround = getSafeTargetPosFromVector(startPos, cand.vec)
				if safePos then
					local score = scoreCandidatePoint(safePos, threats)
					if hasGround then
						if score > bestGroundedScore then
							bestGroundedScore = score
							bestGrounded = cand
						end
					elseif score > bestFallbackScore then
						bestFallbackScore = score
						bestFallback = cand
					end
				end
			end

			if bestGrounded then
				dodgeToVector(bestGrounded.vec, bestGrounded.animDir, activeDuration, false)
			elseif bestFallback then
				dodgeToVector(bestFallback.vec, bestFallback.animDir, activeDuration, true)
			end
		end
	end)
end

local _flingControlLoaded = false
local function runFlingControl()
	if _flingControlLoaded then
		return
	end
	_flingControlLoaded = true

	local player = Players.LocalPlayer
	local character = player.Character or player.CharacterAdded:Wait()
	local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
	local humanoid = character:WaitForChild("Humanoid")

	local E_FLING_FORCE = 70
	local E_UPWARD_FORCE = 50
	local E_FLING_DURATION = 0.4
	local E_SPIN_SPEED = 60

	local F_FLING_FORCE = 420
	local F_UPWARD_FORCE = 140
	local F_FLING_DURATION = 0.45
	local F_SPIN_SPEED = 240

	local Q_FLING_FORCE = 60
	local Q_UPWARD_FORCE = 40
	local Q_FLING_DURATION = 0.45
	local Q_SPIN_SPEED = 45

	local R_FLING_FORCE = 50
	local R_UPWARD_FORCE = 80
	local R_FLING_DURATION = 0.5
	local R_SPIN_SPEED = 70

	local function getCameraAimDirection()
		local cam = workspace.CurrentCamera
		if cam then
			local dir = cam.CFrame.LookVector
			if dir.Magnitude > 1e-4 then
				return dir.Unit
			end
		end
		if humanoidRootPart then
			return humanoidRootPart.CFrame.LookVector
		end
		return Vector3.new(0, 0, -1)
	end

	local function flingPlayerE()
		if humanoid and humanoid.Health > 0 and humanoidRootPart then
			local forwardDirection = humanoidRootPart.CFrame.LookVector
			local bodyVelocity = Instance.new("BodyVelocity")
			bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
			bodyVelocity.Velocity = (forwardDirection * E_FLING_FORCE) + Vector3.new(0, E_UPWARD_FORCE, 0)
			bodyVelocity.Parent = humanoidRootPart

			local bodyAngularVelocity = Instance.new("BodyAngularVelocity")
			bodyAngularVelocity.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
			bodyAngularVelocity.AngularVelocity = Vector3.new(
				math.random(-E_SPIN_SPEED, E_SPIN_SPEED),
				math.random(-E_SPIN_SPEED, E_SPIN_SPEED),
				math.random(-E_SPIN_SPEED, E_SPIN_SPEED)
			)
			bodyAngularVelocity.Parent = humanoidRootPart

			Debris:AddItem(bodyVelocity, E_FLING_DURATION)
			Debris:AddItem(bodyAngularVelocity, E_FLING_DURATION)
		end
	end

	local function flingPlayerF()
		if humanoid and humanoid.Health > 0 and humanoidRootPart then
			local aimDirection = getCameraAimDirection()
			local prevPlatformStand = humanoid.PlatformStand
			humanoid.PlatformStand = true

			humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
			humanoidRootPart.AssemblyAngularVelocity = Vector3.zero

			local bodyVelocity = Instance.new("BodyVelocity")
			bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
			bodyVelocity.Velocity = (aimDirection * F_FLING_FORCE) + Vector3.new(0, F_UPWARD_FORCE, 0)
			bodyVelocity.Parent = humanoidRootPart

			local bodyAngularVelocity = Instance.new("BodyAngularVelocity")
			bodyAngularVelocity.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
			bodyAngularVelocity.AngularVelocity = Vector3.new(
				math.random(-F_SPIN_SPEED, F_SPIN_SPEED),
				math.random(-F_SPIN_SPEED, F_SPIN_SPEED),
				math.random(-F_SPIN_SPEED, F_SPIN_SPEED)
			)
			bodyAngularVelocity.Parent = humanoidRootPart

			Debris:AddItem(bodyVelocity, F_FLING_DURATION)
			Debris:AddItem(bodyAngularVelocity, F_FLING_DURATION)

			task.delay(F_FLING_DURATION, function()
				if humanoid and humanoid.Parent then
					humanoid.PlatformStand = prevPlatformStand
				end
			end)
		end
	end

	local function flingPlayerQ()
		if humanoid and humanoid.Health > 0 and humanoidRootPart then
			local leftDirection = -humanoidRootPart.CFrame.RightVector
			local bodyVelocity = Instance.new("BodyVelocity")
			bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
			bodyVelocity.Velocity = (leftDirection * Q_FLING_FORCE) + Vector3.new(0, Q_UPWARD_FORCE, 0)
			bodyVelocity.Parent = humanoidRootPart

			local bodyAngularVelocity = Instance.new("BodyAngularVelocity")
			bodyAngularVelocity.MaxTorque = Vector3.new(0, 0, math.huge)
			bodyAngularVelocity.AngularVelocity = Vector3.new(0, 0, Q_SPIN_SPEED)
			bodyAngularVelocity.Parent = humanoidRootPart

			Debris:AddItem(bodyVelocity, Q_FLING_DURATION)
			Debris:AddItem(bodyAngularVelocity, Q_FLING_DURATION)
		end
	end

	local function flingPlayerR()
		if humanoid and humanoid.Health > 0 and humanoidRootPart then
			local forwardDirection = humanoidRootPart.CFrame.LookVector
			local bodyVelocity = Instance.new("BodyVelocity")
			bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
			bodyVelocity.Velocity = (forwardDirection * R_FLING_FORCE) + Vector3.new(0, R_UPWARD_FORCE, 0)
			bodyVelocity.Parent = humanoidRootPart

			local bodyAngularVelocity = Instance.new("BodyAngularVelocity")
			bodyAngularVelocity.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
			bodyAngularVelocity.AngularVelocity = Vector3.new(
				math.random(-R_SPIN_SPEED, R_SPIN_SPEED),
				math.random(-R_SPIN_SPEED, R_SPIN_SPEED),
				math.random(-R_SPIN_SPEED, R_SPIN_SPEED)
			)
			bodyAngularVelocity.Parent = humanoidRootPart

			Debris:AddItem(bodyVelocity, R_FLING_DURATION)
			Debris:AddItem(bodyAngularVelocity, R_FLING_DURATION)
		end
	end

	local function createGui()
		local playerGui = player:WaitForChild("PlayerGui")
		local oldGui = playerGui:FindFirstChild("FlingControlUI")
		if oldGui then
			oldGui:Destroy()
		end

		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = "FlingControlUI"
		screenGui.Parent = playerGui
		screenGui.ResetOnSpawn = false

		local frame = Instance.new("Frame")
		frame.Size = UDim2.new(0, 200, 0, 150)
		frame.Position = UDim2.new(0, 10, 0, 10)
		frame.BackgroundTransparency = 0.5
		frame.BackgroundColor3 = Color3.new(0, 0, 0)
		frame.Parent = screenGui

		local function createLabel(text, yPos)
			local label = Instance.new("TextLabel")
			label.Size = UDim2.new(1, 0, 0, 30)
			label.Position = UDim2.new(0, 0, 0, yPos)
			label.BackgroundTransparency = 1
			label.TextColor3 = Color3.new(1, 1, 1)
			label.Text = text
			label.TextSize = 16
			label.Font = Enum.Font.SourceSansBold
			label.Parent = frame
		end

		createLabel("E: main fling", 0)
		createLabel("F: super fling", 30)
		createLabel("Q: left fling", 60)
		createLabel("R: up fling", 90)

		local mobilePad = Instance.new("Frame")
		mobilePad.Name = "MobileFlingPad"
		mobilePad.Size = UDim2.new(0, 136, 0, 136)
		mobilePad.Position = UDim2.new(1, -185, 1, -245)
		mobilePad.AnchorPoint = Vector2.new(0.5, 0.5)
		mobilePad.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
		mobilePad.BackgroundTransparency = 0.35
		mobilePad.Active = true
		mobilePad.Draggable = true
		mobilePad.Parent = screenGui
		Instance.new("UICorner", mobilePad).CornerRadius = UDim.new(0, 12)

		local padStroke = Instance.new("UIStroke")
		padStroke.Color = Color3.fromRGB(0, 200, 255)
		padStroke.Thickness = 1.5
		padStroke.Transparency = 0.35
		padStroke.Parent = mobilePad

		local function createMobileBtn(labelText, xOffset, yOffset, bgColor, callback)
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(0, 58, 0, 58)
			btn.Position = UDim2.new(0, xOffset, 0, yOffset)
			btn.BackgroundColor3 = bgColor
			btn.Text = labelText
			btn.Font = Enum.Font.GothamBold
			btn.TextSize = 13
			btn.TextColor3 = Color3.new(1, 1, 1)
			btn.AutoButtonColor = true
			btn.Parent = mobilePad
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

			local btnStroke = Instance.new("UIStroke")
			btnStroke.Color = Color3.fromRGB(164, 220, 255)
			btnStroke.Thickness = 1
			btnStroke.Transparency = 0.4
			btnStroke.Parent = btn

			btn.Activated:Connect(callback)
			return btn
		end

		createMobileBtn("E\nMAIN", 8, 8, Color3.fromRGB(35, 45, 65), flingPlayerE)
		createMobileBtn("F\nSUPER", 70, 8, Color3.fromRGB(75, 30, 45), flingPlayerF)
		createMobileBtn("Q\nLEFT", 8, 70, Color3.fromRGB(30, 55, 65), flingPlayerQ)
		createMobileBtn("R\nUP", 70, 70, Color3.fromRGB(45, 35, 70), flingPlayerR)
	end

	createGui()

	UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
		if not gameProcessedEvent then
			if input.KeyCode == Enum.KeyCode.E then
				flingPlayerE()
			elseif input.KeyCode == Enum.KeyCode.F then
				flingPlayerF()
			elseif input.KeyCode == Enum.KeyCode.Q then
				flingPlayerQ()
			elseif input.KeyCode == Enum.KeyCode.R then
				flingPlayerR()
			end
		end
	end)

	player.CharacterAdded:Connect(function(newCharacter)
		character = newCharacter
		humanoidRootPart = character:WaitForChild("HumanoidRootPart")
		humanoid = character:WaitForChild("Humanoid")
		createGui()
	end)
end

local HubShell = Util.Instance("Frame", WindowContent)
HubShell.AnchorPoint = Vector2.new(0.5, 0.5)
HubShell.Position = UDim2.new(0.5, 0, 0.5, 0)
HubShell.Size = UDim2.new(0, 360, 0, 205)
HubShell.BackgroundTransparency = 0
HubShell.BackgroundColor3 = Color3.new(0, 0, 0)
HubShell.BorderSizePixel = 1
HubShell.BorderColor3 = Color3.new(1, 1, 1)
HubShell.Visible = true
HubShell.ZIndex = 0
HubShell.ClipsDescendants = true
HubShell.Interactable = false
AddToRenderStep(function(t)
	HubShell.BorderColor3 = GetUIColor(t)
	HubShell.BackgroundColor3 = GetUIBGColor(t)
end, HubShell)

local TabHeaderBar = Util.Instance("Frame", HubShell)
TabHeaderBar.Position = UDim2.new(0, 0, 0, 0)
TabHeaderBar.Size = UDim2.new(1, 0, 0, 28)
TabHeaderBar.BackgroundTransparency = 1
TabHeaderBar.BorderSizePixel = 0
TabHeaderBar.ZIndex = 2

local TabContentArea = Util.Instance("Frame", HubShell)
TabContentArea.Position = UDim2.new(0, 0, 0, 28)
TabContentArea.Size = UDim2.new(1, 0, 1, -28)
TabContentArea.BackgroundTransparency = 1
TabContentArea.BorderSizePixel = 0
TabContentArea.ZIndex = 1
TabContentArea.ClipsDescendants = true

local TabDefs = {
	{ id = "main", label = "Main" },
	{ id = "theme", label = "Theme" },
	{ id = "credits", label = "Credits" },
}
if IsLillaGame then
	table.insert(TabDefs, { id = "lilla", label = "Lilla" })
end

local PagesById = {}
local TabBtnsById = {}

for i, def in ipairs(TabDefs) do
	local btn = Util.Instance("TextButton", TabHeaderBar)
	local wScale = 1 / #TabDefs
	btn.Position = UDim2.new((i - 1) * wScale, 2, 0, 2)
	btn.Size = UDim2.new(wScale, -4, 1, -4)
	btn.BackgroundTransparency = 0
	btn.BackgroundColor3 = Color3.new(0, 0, 0)
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.Code
	btn.TextSize = 12
	btn.Text = def.label
	btn.ZIndex = 3
	RegisterTextLabel(btn)
	Stylize(btn)
	TabBtnsById[def.id] = btn

	local page = UI.CreatePage(TabContentArea)
	page.Visible = (i == 1)
	PagesById[def.id] = page
end

local function selectHubTab(tabId)
	for id, page in pairs(PagesById) do
		page.Visible = (id == tabId)
		local btn = TabBtnsById[id]
		if btn then
			btn.BackgroundTransparency = (id == tabId) and 0.25 or 0
		end
	end
end

for _, def in ipairs(TabDefs) do
	TabBtnsById[def.id].Activated:Connect(function()
		selectHubTab(def.id)
	end)
end

local function bindUrlButton(parent, labelText, url)
	local btn = UI.CreateButton(parent, labelText, 14)
	btn.Activated:Connect(function()
		runExternalScriptSource(url, false)
	end)
	return btn
end

local function setDarkTheme(enabled, videoPathOverride)
	DarkThemeEnabled = enabled
	if enabled then
		ForceUIColor = Color3.fromRGB(220, 230, 245)
		ForceUIBGColor = Color3.fromRGB(8, 8, 12)
		UITextColor.Value = Color3.fromRGB(235, 242, 255)
		HubShell.BackgroundTransparency = 0.55
		for _, page in pairs(PagesById) do
			page.BackgroundTransparency = 0.65
		end
		if DarkBackdrop then
			local chosenPath = tostring(videoPathOverride or "")
			if chosenPath == "" and type(isfile) == "function" and type(getcustomasset) == "function" then
				local candidates = {
					"SearReanim/Assets/video_1.mp4",
					"SearReanim/Assets/blackhole.mp4",
					"SearReanim/Assets/blackhole.webm",
					"video_1.mp4",
					"blackhole.mp4",
				}
				for _, p in ipairs(candidates) do
					local ok, exists = pcall(isfile, p)
					if ok and exists then
						local assetOk, assetId = pcall(getcustomasset, p)
						if assetOk and type(assetId) == "string" and assetId ~= "" then
							chosenPath = assetId
							break
						end
					end
				end
			end
			if chosenPath ~= "" then
				DarkBackdrop.Video = chosenPath
				DarkBackdrop.Visible = true
				DarkBackdrop.Playing = true
				pcall(function()
					DarkBackdrop:Play()
				end)
			else
				DarkBackdrop.Playing = false
				DarkBackdrop.Visible = false
			end
		end
		if not DarkLoopThread then
			DarkLoopThread = task.spawn(function()
				while DarkThemeEnabled do
					task.wait(0.25)
				end
				DarkLoopThread = nil
			end)
		end
	else
		ForceUIColor = nil
		ForceUIBGColor = nil
		UITextColor.Value = Color3.new(1, 1, 1)
		HubShell.BackgroundTransparency = 0
		for _, page in pairs(PagesById) do
			page.BackgroundTransparency = 0
		end
		if DarkBackdrop then
			DarkBackdrop.Playing = false
			pcall(function()
				DarkBackdrop:Pause()
			end)
			DarkBackdrop.Visible = false
		end
	end
end

-- MAIN TAB
do
	local pMain = PagesById.main
	UI.CreateText(pMain, "Main", 14, Enum.TextXAlignment.Left)
	UI.CreateSeparator(pMain)

	bindUrlButton(pMain, "Nameless Admin", "https://raw.githubusercontent.com/FilteringEnabled/NamelessAdmin/main/Source")
	bindUrlButton(pMain, "Infinite Yield", "https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source")
	bindUrlButton(pMain, "CMD-X", "https://raw.githubusercontent.com/CMD-X/CMD-X/master/Source")

	UI.CreateSeparator(pMain)

	UI.CreateButton(pMain, "Ultra Instinct", 15).Activated:Connect(function()
		runUltraInstinct()
	end)

	UI.CreateButton(pMain, "Fling Control", 15).Activated:Connect(function()
		runFlingControl()
	end)

	UI.CreateSeparator(pMain)
	UI.CreateButton(pMain, "< Back to cool scene", 16).Activated:Connect(function()
		CracktroFrame.Interactable = false
		CracktroFrame.Visible = true
		HubShell.Interactable = false
		local tween = TweenService:Create(CracktroFrame, TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), {
			Position = UDim2.new(0.5, 0, 0.5, 0),
		})
		tween:Play()
		tween.Completed:Connect(function()
			CracktroFrame.Interactable = true
		end)
	end)
end

-- THEME TAB
do
	local pTheme = PagesById.theme
	UI.CreateText(pTheme, "Backdrop & Tint", 14, Enum.TextXAlignment.Left)
	UI.CreateSeparator(pTheme)

	local _, toggleLabel = UI.CreateButton(pTheme, "Void Tint: OFF", 15)
	local videoBoxContainer = Util.Instance("Frame", pTheme)
	videoBoxContainer.AnchorPoint = Vector2.new(0.5, 0)
	videoBoxContainer.Size = UDim2.new(1, 0, 0, 44)
	videoBoxContainer.BackgroundTransparency = 1
	videoBoxContainer.LayoutOrder = #pTheme:GetChildren()

	local videoPathBox = Util.Instance("TextBox", videoBoxContainer)
	videoPathBox.AnchorPoint = Vector2.new(0.5, 0.5)
	videoPathBox.Position = UDim2.new(0.5, 0, 0.5, 0)
	videoPathBox.Size = UDim2.new(1, -10, 0, 34)
	videoPathBox.BackgroundColor3 = Color3.new(0, 0, 0)
	videoPathBox.BackgroundTransparency = 0
	videoPathBox.BorderSizePixel = 0
	videoPathBox.ClearTextOnFocus = false
	videoPathBox.TextWrapped = false
	videoPathBox.TextTruncate = Enum.TextTruncate.AtEnd
	videoPathBox.Font = Enum.Font.Code
	videoPathBox.TextSize = 13
	videoPathBox.PlaceholderText = "Optional video asset id or path..."
	videoPathBox.Text = ""
	RegisterTextLabel(videoPathBox)
	Stylize(videoPathBox)

	local toggleBtn = toggleLabel.Parent
	toggleBtn.Activated:Connect(function()
		local nextState = not DarkThemeEnabled
		local customVideo = tostring(videoPathBox.Text or ""):match("^%s*(.-)%s*$")
		setDarkTheme(nextState, customVideo)
		toggleLabel.Text = nextState and "Void Tint: ON" or "Void Tint: OFF"
	end)

	UI.CreateButton(pTheme, "Apply Video Backdrop", 14).Activated:Connect(function()
		local customVideo = tostring(videoPathBox.Text or ""):match("^%s*(.-)%s*$")
		setDarkTheme(true, customVideo)
		toggleLabel.Text = "Void Tint: ON"
	end)

	UI.CreateButton(pTheme, "Default Colors", 14).Activated:Connect(function()
		setDarkTheme(false, "")
		toggleLabel.Text = "Void Tint: OFF"
	end)
end

-- CREDITS TAB
do
	local pCredits = PagesById.credits
	UI.CreateText(pCredits, "Credits", 14, Enum.TextXAlignment.Left)
	UI.CreateSeparator(pCredits)
	UI.CreateText(pCredits, "ALT4R — Lead-Dev / Creator", 13, Enum.TextXAlignment.Left)
	UI.CreateText(pCredits, "skoob — Dev", 13, Enum.TextXAlignment.Left)
	UI.CreateSeparator(pCredits)
	UI.CreateText(pCredits, "Sear Xtv [" .. SearVersion .. "]", 12, Enum.TextXAlignment.Left)
end

-- LILLA TAB (ONLY WHEN IN LILLA)
if IsLillaGame and PagesById.lilla then
	local pLilla = PagesById.lilla
	UI.CreateText(pLilla, "Lilla", 14, Enum.TextXAlignment.Left)
	UI.CreateSeparator(pLilla)

	local ownerMenusEnabled = false
	local ownerTitleEnabled = false
	local currentTitleCode = "0"

	local titleOptions = {
		{ label = "No Title (0)", code = "0" },
		{ label = "Owner (1)", code = "1" },
		{ label = "VIP (2)", code = "2" },
		{ label = "Dev (3)", code = "3" },
	}

	local playOptions = {
		{ label = "ape", monsterValue = "" },
		{ label = "Grinner", monsterValue = "Grinner" },
		{ label = "robot", monsterValue = "Robot" },
		{ label = "pickaxe", monsterValue = "Pickaxe" },
	}

	local ownerMenusBtn, ownerMenusLabel = UI.CreateButton(pLilla, "owner menus: OFF", 15)
	ownerMenusBtn.ZIndex = 4

	-- Sliding container behind owner menus that slides down when owner menus is enabled
	local ownerTitleSlideClip = Util.Instance("Frame", pLilla)
	ownerTitleSlideClip.AnchorPoint = Vector2.new(0.5, 0)
	ownerTitleSlideClip.Size = UDim2.new(1, 0, 0, 0)
	ownerTitleSlideClip.BackgroundTransparency = 1
	ownerTitleSlideClip.ClipsDescendants = true
	ownerTitleSlideClip.LayoutOrder = #pLilla:GetChildren()

	local ownerTitleRowHeight = 40
	local ownerTitleBtn = Util.Instance("TextButton", ownerTitleSlideClip)
	ownerTitleBtn.AnchorPoint = Vector2.new(0, 0)
	ownerTitleBtn.Position = UDim2.new(0, 5, 0, -ownerTitleRowHeight)
	ownerTitleBtn.Size = UDim2.new(1, -10, 0, ownerTitleRowHeight - 4)
	ownerTitleBtn.BackgroundTransparency = 0
	ownerTitleBtn.BackgroundColor3 = Color3.new(0, 0, 0)
	ownerTitleBtn.BorderSizePixel = 0
	ownerTitleBtn.Text = ""
	ownerTitleBtn.AutoButtonColor = true
	ownerTitleBtn.ZIndex = 2
	Stylize(ownerTitleBtn)

	local ownerTitleText = Util.Instance("TextLabel", ownerTitleBtn)
	ownerTitleText.Size = UDim2.new(1, 0, 1, 0)
	ownerTitleText.BackgroundTransparency = 1
	ownerTitleText.Font = Enum.Font.Code
	ownerTitleText.TextSize = 14
	ownerTitleText.Text = "owner title: OFF"
	ownerTitleText.ZIndex = 3
	RegisterTextLabel(ownerTitleText)

	local titleDropdownBtn, titleDropdownLabel = UI.CreateButton(pLilla, "Title: No Title (0) v", 14)
	local titleDropdownList = Util.Instance("Frame", pLilla)
	titleDropdownList.AnchorPoint = Vector2.new(0.5, 0)
	titleDropdownList.Size = UDim2.new(1, -10, 0, #titleOptions * 30 + 6)
	titleDropdownList.BackgroundTransparency = 0
	titleDropdownList.BackgroundColor3 = Color3.new(0, 0, 0)
	titleDropdownList.BorderSizePixel = 0
	titleDropdownList.Visible = false
	titleDropdownList.LayoutOrder = #pLilla:GetChildren()
	Stylize(titleDropdownList)

	local titleListLayout = Util.Instance("UIListLayout", titleDropdownList)
	titleListLayout.FillDirection = Enum.FillDirection.Vertical
	titleListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	titleListLayout.Padding = UDim.new(0, 2)

	local function setPlayerTitleCode(code, customLabel)
		currentTitleCode = tostring(code or "0")
		if Player then
			Player:SetAttribute("title", currentTitleCode)
		end
		ownerTitleEnabled = (currentTitleCode == "1")
		ownerTitleText.Text = ownerTitleEnabled and "owner title: ON (1)" or ("owner title: OFF (" .. currentTitleCode .. ")")

		local foundLabel = customLabel
		if not foundLabel then
			for _, opt in ipairs(titleOptions) do
				if opt.code == currentTitleCode then
					foundLabel = opt.label
					break
				end
			end
		end
		titleDropdownLabel.Text = "Title: " .. (foundLabel or ("Code " .. currentTitleCode)) .. " v"
	end

	for _, opt in ipairs(titleOptions) do
		local itemBtn = Util.Instance("TextButton", titleDropdownList)
		itemBtn.Size = UDim2.new(1, -8, 0, 28)
		itemBtn.BackgroundTransparency = 0.2
		itemBtn.BackgroundColor3 = Color3.new(0, 0, 0)
		itemBtn.BorderSizePixel = 0
		itemBtn.Font = Enum.Font.Code
		itemBtn.TextSize = 13
		itemBtn.Text = opt.label
		RegisterTextLabel(itemBtn)
		Stylize(itemBtn)

		itemBtn.Activated:Connect(function()
			setPlayerTitleCode(opt.code, opt.label)
			titleDropdownList.Visible = false
		end)
	end

	titleDropdownBtn.Activated:Connect(function()
		titleDropdownList.Visible = not titleDropdownList.Visible
	end)

	local slideTween
	local function setOwnerTitleSlide(show)
		if slideTween then
			slideTween:Cancel()
		end
		local targetClipSize = show and UDim2.new(1, 0, 0, ownerTitleRowHeight) or UDim2.new(1, 0, 0, 0)
		local targetBtnPos = show and UDim2.new(0, 5, 0, 2) or UDim2.new(0, 5, 0, -ownerTitleRowHeight)

		if show then
			ownerTitleSlideClip.Visible = true
		end

		local clipTween = TweenService:Create(
			ownerTitleSlideClip,
			TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Size = targetClipSize }
		)
		local btnTween = TweenService:Create(
			ownerTitleBtn,
			TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Position = targetBtnPos }
		)
		slideTween = clipTween
		clipTween:Play()
		btnTween:Play()

		if not show then
			clipTween.Completed:Connect(function(playbackState)
				if playbackState == Enum.PlaybackState.Completed and not ownerMenusEnabled then
					ownerTitleSlideClip.Visible = false
				end
			end)
		end
	end

	local function applyOwnerMenusState(state)
		ownerMenusEnabled = state
		if Player then
			Player:SetAttribute("GillaOwner", ownerMenusEnabled)
		end
		ownerMenusLabel.Text = ownerMenusEnabled and "owner menus: ON" or "owner menus: OFF"

		if not ownerMenusEnabled then
			ownerTitleEnabled = false
			setPlayerTitleCode("0", "No Title (0)")
			setOwnerTitleSlide(false)
		else
			setOwnerTitleSlide(true)
		end
	end

	ownerMenusBtn.Activated:Connect(function()
		applyOwnerMenusState(not ownerMenusEnabled)
	end)

	ownerTitleBtn.Activated:Connect(function()
		if not ownerMenusEnabled then return end
		if ownerTitleEnabled then
			setPlayerTitleCode("0", "No Title (0)")
		else
			setPlayerTitleCode("1", "Owner (1)")
		end
	end)

	UI.CreateSeparator(pLilla)
	UI.CreateText(pLilla, "Play", 14, Enum.TextXAlignment.Left)

	local playDropdownBtn, playDropdownLabel = UI.CreateButton(pLilla, "Play: ape v", 14)
	local playDropdownList = Util.Instance("Frame", pLilla)
	playDropdownList.AnchorPoint = Vector2.new(0.5, 0)
	playDropdownList.Size = UDim2.new(1, -10, 0, #playOptions * 30 + 6)
	playDropdownList.BackgroundTransparency = 0
	playDropdownList.BackgroundColor3 = Color3.new(0, 0, 0)
	playDropdownList.BorderSizePixel = 0
	playDropdownList.Visible = false
	playDropdownList.LayoutOrder = #pLilla:GetChildren()
	Stylize(playDropdownList)

	local playListLayout = Util.Instance("UIListLayout", playDropdownList)
	playListLayout.FillDirection = Enum.FillDirection.Vertical
	playListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	playListLayout.Padding = UDim.new(0, 2)

	local function selectPlayOption(opt)
		if Player then
			Player:SetAttribute("MonsterNow", opt.monsterValue)
		end
		playDropdownLabel.Text = "Play: " .. opt.label .. " v"
		playDropdownList.Visible = false
	end

	for _, opt in ipairs(playOptions) do
		local itemBtn = Util.Instance("TextButton", playDropdownList)
		itemBtn.Size = UDim2.new(1, -8, 0, 28)
		itemBtn.BackgroundTransparency = 0.2
		itemBtn.BackgroundColor3 = Color3.new(0, 0, 0)
		itemBtn.BorderSizePixel = 0
		itemBtn.Font = Enum.Font.Code
		itemBtn.TextSize = 13
		itemBtn.Text = opt.label
		RegisterTextLabel(itemBtn)
		Stylize(itemBtn)

		itemBtn.Activated:Connect(function()
			selectPlayOption(opt)
		end)
	end

	playDropdownBtn.Activated:Connect(function()
		playDropdownList.Visible = not playDropdownList.Visible
	end)

	-- Initialize clean default state
	setPlayerTitleCode("0", "No Title (0)")
	ownerTitleSlideClip.Visible = false
	ownerTitleSlideClip.Size = UDim2.new(1, 0, 0, 0)
	ownerTitleBtn.Position = UDim2.new(0, 5, 0, -ownerTitleRowHeight)
end

CracktroFrame.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		if _totalrendertime < 1 then return end
		CracktroFrame.Interactable = false
		CracktroFrame.Visible = true
		HubShell.Interactable = false
		local tween = TweenService:Create(CracktroFrame, TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Position = UDim2.new(0.5, -362, 0.5, 0),
		})
		tween:Play()
		tween.Completed:Connect(function()
			CracktroFrame.Visible = false
			HubShell.Interactable = true
		end)
	end
end)
