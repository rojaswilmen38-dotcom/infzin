--!strict
if not game:IsLoaded() then
	game.Loaded:Wait()
end
if game.GameId ~= 3164075108 and game.PlaceId ~= 16622617059 then
	return
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local execEnv: { [string]: any } = if type(getgenv) == "function" then getgenv() else {}
if type(execEnv.DSInfZeniUnload) == "function" then
	pcall(execEnv.DSInfZeniUnload)
end

local Remotes = require(ReplicatedStorage:WaitForChild("Remotes") :: ModuleScript) :: { [string]: any }
local active = false
local alive = true
local qiCls: { [string]: any }? = nil
local origPlay: any = nil
local origHot: any = nil
local wrapPlay: any = nil
local wrapHot: any = nil
local bowtieConn: RBXScriptConnection? = nil
local conns: { RBXScriptConnection } = {}

local function isLazyCop(holder: any): boolean
	if type(holder) ~= "table" then
		return false
	end
	local c = rawget(holder, "_AssetsCache")
	local g = if type(c) == "table" then rawget(c :: { [string]: any }, "Giver") else nil
	return typeof(g) == "Instance" and (g:GetAttribute("DisplayName") == "Lazy Cop" or g.Name == "Lazy Cop")
end

local function installGuard()
	if qiCls then
		return
	end
	local fgc = execEnv.filtergc
	if type(fgc) ~= "function" then
		return
	end
	local ok, list = pcall(fgc, "table", { Keys = { "Type", "PlayCutscene" } }, false)
	if not ok or type(list) ~= "table" then
		return
	end
	for _, vt in ipairs(list :: { { [string]: any } }) do
		if rawget(vt, "Type") == "QuestInteraction" and rawget(vt, "_Root") == nil then
			local pf = rawget(vt, "PlayCutscene")
			local hf = rawget(vt, "_HotwireCutscene")
			if type(pf) == "function" then
				qiCls, origPlay = vt, pf
				origHot = if type(hf) == "function" then hf else nil
				wrapPlay = function(selfObj: any, holder: any, ...: any): ...any
					if active and isLazyCop(holder) then
						return nil
					end
					return origPlay(selfObj, holder, ...)
				end
				rawset(vt, "PlayCutscene", wrapPlay)
				if origHot then
					wrapHot = function(selfObj: any, holder: any, ...: any): ...any
						if active and isLazyCop(holder) then
							return nil
						end
						return origHot(selfObj, holder, ...)
					end
					rawset(vt, "_HotwireCutscene", wrapHot)
				end
				break
			end
		end
	end
end

local function removeGuard()
	if not qiCls then
		return
	end
	if origPlay and rawget(qiCls, "PlayCutscene") == wrapPlay then
		rawset(qiCls, "PlayCutscene", origPlay)
	end
	if origHot and rawget(qiCls, "_HotwireCutscene") == wrapHot then
		rawset(qiCls, "_HotwireCutscene", origHot)
	end
	qiCls, origPlay, origHot, wrapPlay, wrapHot = nil, nil, nil, nil, nil
end

local function clearBowties()
	for _, ch in ipairs(Workspace:GetChildren()) do
		if ch.Name == "Bowtie" then
			pcall(ch.Destroy, ch)
		end
	end
end

local guiRoot: Instance = if type(gethui) == "function" then gethui() else CoreGui
local prevGui = guiRoot:FindFirstChild("DSInfZeniGui")
if prevGui then
	prevGui:Destroy()
end

local sg = Instance.new("ScreenGui")
sg.Name = "DSInfZeniGui"
sg.ResetOnSpawn = false
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg.Parent = guiRoot

local card = Instance.new("Frame")
card.Size = UDim2.fromOffset(220, 82)
card.Position = UDim2.new(0.5, -110, 0, 24)
card.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
card.BorderSizePixel = 0
card.Parent = sg
local cardCorner = Instance.new("UICorner")
cardCorner.CornerRadius = UDim.new(0, 8)
cardCorner.Parent = card
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(48, 54, 68)
stroke.Thickness = 1
stroke.Parent = card

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -36, 0, 28)
title.Position = UDim2.fromOffset(12, 4)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.Text = "Infinite Zeni"
title.TextColor3 = Color3.fromRGB(238, 241, 248)
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = card

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(24, 24)
closeBtn.Position = UDim2.new(1, -28, 0, 6)
closeBtn.BackgroundTransparency = 1
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(160, 168, 185)
closeBtn.TextSize = 13
closeBtn.Parent = card

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(1, -24, 0, 34)
toggleBtn.Position = UDim2.fromOffset(12, 38)
toggleBtn.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
toggleBtn.BorderSizePixel = 0
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.Text = "OFF"
toggleBtn.TextColor3 = Color3.fromRGB(220, 225, 236)
toggleBtn.TextSize = 13
toggleBtn.Parent = card
local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 6)
btnCorner.Parent = toggleBtn

local function setToggle(on: boolean)
	active = on
	toggleBtn.Text = if on then "ON" else "OFF"
	toggleBtn.BackgroundColor3 = if on then Color3.fromRGB(76, 141, 255) else Color3.fromRGB(34, 38, 48)
	if not on then
		if bowtieConn then
			bowtieConn:Disconnect()
			bowtieConn = nil
		end
		task.spawn(function()
			pcall(function()
				Remotes.MinigameRequest:FireServer({ MinigameID = "CleanUpGame", Payload = { Method = "Stop" } })
			end)
			task.wait(0.3)
			clearBowties()
			if not active then
				removeGuard()
			end
		end)
		return
	end
	installGuard()
	clearBowties()
	if not bowtieConn then
		bowtieConn = Workspace.ChildAdded:Connect(function(ch: Instance)
			if ch.Name == "Bowtie" then
				task.defer(function()
					pcall(ch.Destroy, ch)
				end)
			end
		end)
	end
	task.spawn(function()
		local tag = tostring(math.floor(os.clock() * 1000))
		local idx = 0
		while alive and active do
			idx += 1
			local pre = tag .. "_" .. tostring(idx) .. "_"
			pcall(function()
				Remotes.MinigameRequest:FireServer({ MinigameID = "CleanUpGame", Payload = { Method = "Start" } })
				for i = 1, 100 do
					Remotes.MinigameRequest:FireServer({
						MinigameID = "CleanUpGame",
						Payload = { Method = "RegisterFound", UniqueID = pre .. tostring(i) },
					})
				end
			end)
			task.wait()
			if not alive or not active then
				break
			end
			pcall(function()
				Remotes.MinigameRequest:FireServer({ MinigameID = "CleanUpGame", Payload = { Method = "Stop" } })
			end)
			task.wait(0.025)
		end
	end)
end

local function unload()
	if not alive then
		return
	end
	alive = false
	setToggle(false)
	removeGuard()
	clearBowties()
	for _, c in ipairs(conns) do
		pcall(function()
			c:Disconnect()
		end)
	end
	table.clear(conns)
	if sg.Parent then
		sg:Destroy()
	end
	if execEnv.DSInfZeniUnload == unload then
		execEnv.DSInfZeniUnload = nil
	end
end
execEnv.DSInfZeniUnload = unload
table.insert(conns, sg.Destroying:Connect(unload))

local dragging = false
local dragStart = Vector2.zero
local startPos = card.Position
table.insert(
	conns,
	title.InputBegan:Connect(function(inp: InputObject)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging, dragStart, startPos = true, Vector2.new(inp.Position.X, inp.Position.Y), card.Position
		end
	end)
)
table.insert(
	conns,
	UserInputService.InputChanged:Connect(function(inp: InputObject)
		if
			dragging
			and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch)
		then
			local d = Vector2.new(inp.Position.X, inp.Position.Y) - dragStart
			card.Position =
				UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
)
table.insert(
	conns,
	UserInputService.InputEnded:Connect(function(inp: InputObject)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
)
table.insert(
	conns,
	toggleBtn.Activated:Connect(function()
		setToggle(not active)
	end)
)
table.insert(conns, closeBtn.Activated:Connect(unload))
table.insert(
	conns,
	LocalPlayer.AncestryChanged:Connect(function(_, p: Instance?)
		if not p then
			unload()
		end
	end)
)
