--// [Operation Z-Day] Gym Optimizer + Live Server Curl/s Meter + Auto-Rebirth + Preset Auto-Skill + Anti-AFK (.lua)
--// - Mengukur kecepatan RIIL dari server via event "Curl" (Curl/s & STR/s)
--// - Clicker presisi anti-jitter (tepat di batas server Strength.Clicks + opsi Uji Spam 60/s)
--// - Menampilkan nilai asli Cap, ClickMul, & PassAutoClick dari Shared.Config.Strength
--// - Fast Auto-Rebirth + Preset Auto-Skill (GYM FARM / COMBAT DPS / TANK + DPS) + Anti-AFK
--// Hotkey: [F6] Auto Click | [F7] Auto Rebirth | [F8] Auto Skill | [F9] Anti-AFK | [RightShift] Hide/Show

local env = (typeof(getgenv) == "function" and getgenv()) or _G
if env._ZDayGymCleanup then
	pcall(env._ZDayGymCleanup)
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer

local CONFIG = {
	AutoClick = true,
	AutoRebirth = true,
	AutoSkill = true,
	AntiAFK = true,
	RebirthCooldown = 0.30,
	SkillSpendCooldown = 0.08,
	AwakePingInterval = 45,
}

--// Mode Klik:
--// OPTIMAL: tepat di batas server (Clicks + 2/s buat nutup jitter ping, tanpa bikin lag)
--// SPAM 60/s: 1 klik tiap Heartbeat (buat tes langsung di meteran Curl/s apakah server terima lebih)
local CLICK_MODES = {
	{ Name = "OPTIMAL (Server Cap+)", Spam = false },
	{ Name = "TEST SPAM (60/s)",      Spam = true  },
}
local currentClickModeIdx = 1

--// =========================================================================
--// PRESET BUILD HEX SKILL TREE
--// =========================================================================
local PRESETS = {
	{
		Name = "GYM FARM",
		Steps = {
			{ id = "Conditioning",   mode = "OPEN" },
			{ id = "Bounty",         mode = "OPEN" },
			{ id = "PowerClicks",    mode = "MAX"  }, -- +15% ClickMul (resmi dihitung server!)
			{ id = "Payday",         mode = "OPEN" },
			{ id = "GymRat",         mode = "MAX"  }, -- +50% Strength/curl (resmi dihitung server!)
			{ id = "Reroll",         mode = "OPEN" },
			{ id = "Scholar",        mode = "MAX"  },
			{ id = "Conditioning",   mode = "MAX"  },
			{ id = "Bounty",         mode = "MAX"  },
			{ id = "Payday",         mode = "MAX"  },
			{ id = "TreasureHunter", mode = "OPEN" },
			{ id = "DoubleDraft",    mode = "OPEN" },
			{ id = "MuscleMemory",   mode = "MAX"  },
			{ id = "Firepower",      mode = "MAX"  },
			{ id = "HairTrigger",    mode = "MAX"  },
			{ id = "Deadeye",        mode = "MAX"  },
			{ id = "QuickHands",     mode = "MAX"  },
			{ id = "DeepMags",       mode = "MAX"  },
			{ id = "GiantSlayer",    mode = "MAX"  },
			{ id = "FirstStrike",    mode = "MAX"  },
			{ id = "FragRounds",     mode = "MAX"  },
			{ id = "MetalJacket",    mode = "MAX"  },
			{ id = "Scavenger",      mode = "MAX"  },
		},
	},
	{
		Name = "COMBAT DPS",
		Steps = {
			{ id = "Conditioning",   mode = "MAX"  },
			{ id = "Firepower",      mode = "MAX"  },
			{ id = "HairTrigger",    mode = "MAX"  },
			{ id = "Deadeye",        mode = "MAX"  },
			{ id = "GiantSlayer",    mode = "MAX"  },
			{ id = "QuickHands",     mode = "MAX"  },
			{ id = "DeepMags",       mode = "MAX"  },
			{ id = "FragRounds",     mode = "MAX"  },
			{ id = "MetalJacket",    mode = "MAX"  },
			{ id = "FirstStrike",    mode = "MAX"  },
			{ id = "Bounty",         mode = "OPEN" },
			{ id = "Reroll",         mode = "OPEN" },
			{ id = "TreasureHunter", mode = "OPEN" },
			{ id = "DoubleDraft",    mode = "OPEN" },
			{ id = "MuscleMemory",   mode = "MAX"  },
			{ id = "Amplifier",      mode = "OPEN" },
			{ id = "FleetFoot",      mode = "OPEN" },
			{ id = "Momentum",       mode = "OPEN" },
			{ id = "Rampage",        mode = "MAX"  },
			{ id = "Volatile",       mode = "MAX"  },
			{ id = "Executioner",    mode = "MAX"  },
			{ id = "Scavenger",      mode = "MAX"  },
			{ id = "SecondWind",     mode = "OPEN" },
			{ id = "SteadyHands",    mode = "MAX"  },
			{ id = "SureAim",        mode = "MAX"  },
		},
	},
	{
		Name = "TANK + DPS",
		Steps = {
			{ id = "Conditioning",   mode = "MAX"  },
			{ id = "Firepower",      mode = "MAX"  },
			{ id = "HairTrigger",    mode = "MAX"  },
			{ id = "Deadeye",        mode = "MAX"  },
			{ id = "GiantSlayer",    mode = "MAX"  },
			{ id = "Recovery",       mode = "OPEN" },
			{ id = "Painkillers",    mode = "OPEN" },
			{ id = "Siphon",         mode = "MAX"  },
			{ id = "Vampire",        mode = "MAX"  },
			{ id = "FirstAid",       mode = "MAX"  },
			{ id = "SecondWind",     mode = "MAX"  },
			{ id = "Toughness",      mode = "MAX"  },
			{ id = "BlastGuard",     mode = "MAX"  },
			{ id = "IronSkin",       mode = "MAX"  },
			{ id = "TitanFrame",     mode = "MAX"  },
			{ id = "QuickHands",     mode = "MAX"  },
			{ id = "DeepMags",       mode = "MAX"  },
			{ id = "FragRounds",     mode = "MAX"  },
			{ id = "MetalJacket",    mode = "MAX"  },
			{ id = "Bounty",         mode = "OPEN" },
			{ id = "Reroll",         mode = "OPEN" },
			{ id = "TreasureHunter", mode = "OPEN" },
			{ id = "DoubleDraft",    mode = "OPEN" },
			{ id = "MuscleMemory",   mode = "MAX"  },
		},
	},
}

local currentPresetIdx = 1

--// Muat Remote "Gym" & Config Strength
local Shared = ReplicatedStorage:WaitForChild("Shared", 10)
local GymRemote = nil
local StrengthConfig = nil

pcall(function()
	if Shared and Shared:FindFirstChild("Net") then
		local Net = require(Shared.Net)
		if Net and typeof(Net.get) == "function" then
			GymRemote = Net.get("Gym")
		end
	end
end)

if not GymRemote then
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	GymRemote = remotes and remotes:FindFirstChild("Gym")
end

pcall(function()
	local cfg = Shared and Shared:FindFirstChild("Config")
	if cfg and cfg:FindFirstChild("Strength") then
		StrengthConfig = require(cfg.Strength)
	end
end)

if not GymRemote then
	warn("[Z-Day Gym] RemoteEvent 'Gym' tidak ditemukan!")
	return
end

--// State Internal + Live Server Curl Tracker (5 detik rolling window)
local running = true
local connections = {}
local lastClickTime = 0
local lastRebirthTry = 0
local lastSkillSpend = 0
local lastAwakePing = os.clock()
local curlHistory = {} -- { { t = number, amt = number }, ... }

table.insert(connections, GymRemote.OnClientEvent:Connect(function(kind, payload)
	if kind == "Curl" then
		table.insert(curlHistory, { t = os.clock(), amt = tonumber(payload) or 0 })
	end
end))

local function getRealServerRate(now)
	local window = 5.0
	local count = 0
	local totalStr = 0
	local i = 1
	while i <= #curlHistory do
		if (now - curlHistory[i].t) > window then
			table.remove(curlHistory, i)
		else
			count = count + 1
			totalStr = totalStr + curlHistory[i].amt
			i = i + 1
		end
	end
	return count / window, totalStr / window
end

--// =========================================================================
--// ENGINE SMART AUTO-SKILL
--// =========================================================================
local function decodeSkills()
	if StrengthConfig and typeof(StrengthConfig.decode) == "function" then
		local ok, res = pcall(StrengthConfig.decode, LocalPlayer:GetAttribute("Skills"))
		if ok and typeof(res) == "table" then
			return res
		end
	end
	return {}
end

local function getMaxRank(skillId)
	if StrengthConfig and typeof(StrengthConfig.ranksOf) == "function" then
		return StrengthConfig.ranksOf(skillId)
	end
	return (StrengthConfig and StrengthConfig.Ranks) or 5
end

local function getSkillCost(skillId)
	if StrengthConfig and typeof(StrengthConfig.cost) == "function" then
		return StrengthConfig.cost(skillId)
	end
	return 1
end

local function isSkillOpen(skillId, decoded)
	if StrengthConfig and typeof(StrengthConfig.isOpen) == "function" then
		local ok, open = pcall(StrengthConfig.isOpen, skillId, decoded)
		return ok and open == true
	end
	return true
end

local function getOpenNeed(skillId)
	local openReq = (StrengthConfig and tonumber(StrengthConfig.Open)) or 3
	return math.min(openReq, getMaxRank(skillId))
end

local function resolveNeededSkill(skillId, decoded, depth)
	if (depth or 0) > 8 then return nil end
	if isSkillOpen(skillId, decoded) then
		return skillId
	end
	if StrengthConfig and typeof(StrengthConfig.parent) == "function" then
		local parentId = StrengthConfig.parent(skillId)
		if parentId then
			return resolveNeededSkill(parentId, decoded, (depth or 0) + 1)
		end
	end
	return nil
end

local function pickNextPresetSkill(sp)
	if not StrengthConfig or typeof(StrengthConfig.Skills) ~= "table" then
		return nil, "No Config"
	end

	local preset = PRESETS[currentPresetIdx]
	if not preset then return nil, "-" end

	local decoded = decodeSkills()

	for _, step in ipairs(preset.Steps) do
		local id = step.id
		if StrengthConfig.Skills[id] then
			local maxR = getMaxRank(id)
			local goalR = (step.mode == "OPEN") and getOpenNeed(id) or maxR
			local curR = decoded[id] or 0

			if curR < goalR then
				local targetId = resolveNeededSkill(id, decoded, 0)
				if targetId then
					local cost = getSkillCost(targetId)
					if sp >= cost then
						return targetId, string.format("UP %s (%dSP)", targetId, cost)
					else
						return nil, string.format("HOLD %s (%d/%dSP)", targetId, sp, cost)
					end
				end
			end
		end
	end

	return nil, "PRESET MAXED"
end

--// =========================================================================
--// HELPER STATUS GYM & ANTI-AFK
--// =========================================================================
local function isCurling()
	local char = LocalPlayer.Character
	return char ~= nil and char:GetAttribute("Curling") == true
end

local function hasPassAutoClick()
	return LocalPlayer:GetAttribute("PassAutoClick") == true
		and LocalPlayer:GetAttribute("AutoClickOff") ~= true
end

local function getGymStats()
	local str = LocalPlayer:GetAttribute("Strength") or 0
	local lvl = LocalPlayer:GetAttribute("StrengthLevel")
	if lvl == nil then
		if StrengthConfig and typeof(StrengthConfig.level) == "function" then
			lvl = StrengthConfig.level(str)
		else
			lvl = 0
		end
	end

	local rebirthAt = LocalPlayer:GetAttribute("RebirthAt")
		or (StrengthConfig and StrengthConfig.First)
		or 10
	local rebirths = LocalPlayer:GetAttribute("Rebirths") or 0
	local sp = LocalPlayer:GetAttribute("SkillPoints") or 0

	local canRebirth = true
	if StrengthConfig and typeof(StrengthConfig.canRebirth) == "function" then
		canRebirth = StrengthConfig.canRebirth(rebirths)
	end

	local maxClicks = (StrengthConfig and tonumber(StrengthConfig.Clicks)) or 8
	local clickMul = LocalPlayer:GetAttribute("ClickMul") or 1
	return str, lvl, rebirthAt, rebirths, sp, canRebirth, maxClicks, clickMul
end

local function fmtNum(n)
	if n >= 1e6 then return string.format("%.2fM", n / 1e6) end
	if n >= 1e3 then return string.format("%.1fK", n / 1e3) end
	return string.format("%.1f", n)
end

table.insert(connections, LocalPlayer.Idled:Connect(function()
	if not CONFIG.AntiAFK then return end
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new())
	end)
end))

local function sendHarmlessAwakeInput()
	pcall(function()
		VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.F13, false, game)
		task.wait(0.03)
		VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.F13, false, game)
	end)
end

--// =========================================================================
--// PANEL UI RINGKAS + LIVE SERVER BENCHMARK
--// =========================================================================
local guiParent = (typeof(gethui) == "function" and gethui())
	or (pcall(function() return game:GetService("CoreGui") end) and game:GetService("CoreGui"))
	or LocalPlayer:WaitForChild("PlayerGui")

local oldUi = guiParent:FindFirstChild("ZDayGymAutoUI")
if oldUi then oldUi:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ZDayGymAutoUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = guiParent

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(258, 326)
Main.Position = UDim2.new(0, 20, 0.5, 20)
Main.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 8)

local Stroke = Instance.new("UIStroke", Main)
Stroke.Color = Color3.fromRGB(215, 160, 50)
Stroke.Transparency = 0.35
Stroke.Thickness = 1

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -14, 0, 24)
Title.Position = UDim2.fromOffset(8, 5)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.GothamBold
Title.TextSize = 12
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.TextColor3 = Color3.fromRGB(255, 206, 84)
Title.Text = "Z-Day Gym Optimizer  [RightShift]"
Title.Parent = Main

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -16, 0, 62)
StatusLabel.Position = UDim2.fromOffset(8, 28)
StatusLabel.BackgroundColor3 = Color3.fromRGB(28, 31, 38)
StatusLabel.BorderSizePixel = 0
StatusLabel.Font = Enum.Font.GothamMedium
StatusLabel.TextSize = 10
StatusLabel.TextWrapped = true
StatusLabel.TextColor3 = Color3.fromRGB(210, 218, 230)
StatusLabel.Text = "Memuat..."
StatusLabel.Parent = Main
Instance.new("UICorner", StatusLabel).CornerRadius = UDim.new(0, 5)

local buttons = {}
local function makeToggle(yPos, label, key)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -16, 0, 26)
	btn.Position = UDim2.fromOffset(8, yPos)
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 12
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.BorderSizePixel = 0
	btn.Parent = Main
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

	local function refresh()
		local on = CONFIG[key]
		btn.BackgroundColor3 = on and Color3.fromRGB(46, 155, 92) or Color3.fromRGB(55, 60, 72)
		btn.Text = string.format("%s: %s", label, on and "ON" or "OFF")
	end

	btn.MouseButton1Click:Connect(function()
		CONFIG[key] = not CONFIG[key]
		refresh()
	end)

	refresh()
	buttons[key] = refresh
end

makeToggle(96,  "[F6] Auto Click",   "AutoClick")
makeToggle(126, "[F7] Auto Rebirth", "AutoRebirth")
makeToggle(156, "[F8] Auto Skill",   "AutoSkill")
makeToggle(186, "[F9] Anti-AFK",     "AntiAFK")

local SpeedBtn = Instance.new("TextButton")
SpeedBtn.Size = UDim2.new(1, -16, 0, 28)
SpeedBtn.Position = UDim2.fromOffset(8, 218)
SpeedBtn.Font = Enum.Font.GothamBold
SpeedBtn.TextSize = 11
SpeedBtn.TextColor3 = Color3.new(1, 1, 1)
SpeedBtn.BorderSizePixel = 0
SpeedBtn.Parent = Main
Instance.new("UICorner", SpeedBtn).CornerRadius = UDim.new(0, 6)

local function refreshSpeedBtn()
	local mode = CLICK_MODES[currentClickModeIdx]
	SpeedBtn.Text = "Click Mode: " .. mode.Name
	SpeedBtn.BackgroundColor3 = mode.Spam
		and Color3.fromRGB(190, 65, 50)
		or Color3.fromRGB(52, 132, 175)
end
refreshSpeedBtn()

SpeedBtn.MouseButton1Click:Connect(function()
	currentClickModeIdx = (currentClickModeIdx % #CLICK_MODES) + 1
	refreshSpeedBtn()
end)

local PresetBtn = Instance.new("TextButton")
PresetBtn.Size = UDim2.new(1, -16, 0, 28)
PresetBtn.Position = UDim2.fromOffset(8, 252)
PresetBtn.BackgroundColor3 = Color3.fromRGB(64, 96, 165)
PresetBtn.Font = Enum.Font.GothamBold
PresetBtn.TextSize = 11
PresetBtn.TextColor3 = Color3.new(1, 1, 1)
PresetBtn.BorderSizePixel = 0
PresetBtn.Parent = Main
Instance.new("UICorner", PresetBtn).CornerRadius = UDim.new(0, 6)

local function refreshPresetBtn()
	PresetBtn.Text = "Build Preset: " .. PRESETS[currentPresetIdx].Name
end
refreshPresetBtn()

PresetBtn.MouseButton1Click:Connect(function()
	currentPresetIdx = (currentPresetIdx % #PRESETS) + 1
	refreshPresetBtn()
end)

local RespecBtn = Instance.new("TextButton")
RespecBtn.Size = UDim2.new(1, -16, 0, 28)
RespecBtn.Position = UDim2.fromOffset(8, 286)
RespecBtn.BackgroundColor3 = Color3.fromRGB(215, 158, 46)
RespecBtn.Font = Enum.Font.GothamBold
RespecBtn.TextSize = 11
RespecBtn.TextColor3 = Color3.fromRGB(18, 18, 18)
RespecBtn.Text = "Respec & Apply Preset (FREE)"
RespecBtn.BorderSizePixel = 0
RespecBtn.Parent = Main
Instance.new("UICorner", RespecBtn).CornerRadius = UDim.new(0, 6)

RespecBtn.MouseButton1Click:Connect(function()
	RespecBtn.Text = "Resetting -> Applying..."
	pcall(function()
		GymRemote:FireServer("Reset")
	end)
	CONFIG.AutoSkill = true
	buttons.AutoSkill()
	lastSkillSpend = os.clock() + 0.12
	task.delay(1.5, function()
		if RespecBtn and RespecBtn.Parent then
			RespecBtn.Text = "Respec & Apply Preset (FREE)"
		end
	end)
end)

table.insert(connections, UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.F6 then
		CONFIG.AutoClick = not CONFIG.AutoClick
		buttons.AutoClick()
	elseif input.KeyCode == Enum.KeyCode.F7 then
		CONFIG.AutoRebirth = not CONFIG.AutoRebirth
		buttons.AutoRebirth()
	elseif input.KeyCode == Enum.KeyCode.F8 then
		CONFIG.AutoSkill = not CONFIG.AutoSkill
		buttons.AutoSkill()
	elseif input.KeyCode == Enum.KeyCode.F9 then
		CONFIG.AntiAFK = not CONFIG.AntiAFK
		buttons.AntiAFK()
	elseif input.KeyCode == Enum.KeyCode.RightShift then
		Main.Visible = not Main.Visible
	end
end))

--// =========================================================================
--// HEARTBEAT: CLICKER PRESISI + REBIRTH INSTAN
--// =========================================================================
table.insert(connections, RunService.Heartbeat:Connect(function()
	if not running then return end

	local now = os.clock()
	local curling = isCurling()
	local _, lvl, rebirthAt, _, _, canRebirth, maxClicks = getGymStats()

	if CONFIG.AutoRebirth and canRebirth and lvl >= rebirthAt then
		if (now - lastRebirthTry) >= CONFIG.RebirthCooldown then
			lastRebirthTry = now
			GymRemote:FireServer("Rebirth")
		end
		return
	end

	if CONFIG.AutoClick and curling and lvl < rebirthAt then
		local mode = CLICK_MODES[currentClickModeIdx]
		if mode.Spam then
			GymRemote:FireServer("Click")
		else
			-- Kirim tepat sedikit di atas batas server (maxClicks + 2/s) agar 0 jitter tanpa flood
			local targetRate = math.max(1, maxClicks + 2)
			if (now - lastClickTime) >= (1 / targetRate) then
				lastClickTime = now
				GymRemote:FireServer("Click")
			end
		end
	end
end))

--// =========================================================================
--// LOOP STATUS UI (LIVE SERVER CURL/S) + AUTO SKILL + ANTI-AFK
--// =========================================================================
task.spawn(function()
	while running do
		local now = os.clock()
		local curling = isCurling()
		local _, lvl, rebirthAt, rebirths, sp, _, maxClicks, clickMul = getGymStats()
		local realCurlsPerSec, realStrPerSec = getRealServerRate(now)
		local nextSkill, statusText = pickNextPresetSkill(sp)
		local passStr = hasPassAutoClick() and "PASS:ON" or "PASS:NO"

		StatusLabel.Text = string.format(
			"%s | LV %d/%d | RB %d | SP %d\nServer: %.2f curl/s (%s STR/s)\nCap:%d/s | Mul:%.2fx | %s | %s",
			curling and "CURLING" or "STANDBY",
			lvl, rebirthAt, rebirths, sp,
			realCurlsPerSec, fmtNum(realStrPerSec),
			maxClicks, clickMul, passStr,
			statusText or "-"
		)
		StatusLabel.TextColor3 = curling
			and Color3.fromRGB(110, 222, 122)
			or Color3.fromRGB(205, 212, 224)

		if CONFIG.AutoSkill and nextSkill and (now - lastSkillSpend) >= CONFIG.SkillSpendCooldown then
			lastSkillSpend = now
			pcall(function()
				GymRemote:FireServer("Rank", nextSkill)
			end)
		end

		if CONFIG.AntiAFK and (now - lastAwakePing) >= CONFIG.AwakePingInterval then
			lastAwakePing = now
			sendHarmlessAwakeInput()
		end

		task.wait(0.1)
	end
end)

env._ZDayGymCleanup = function()
	running = false
	for _, conn in ipairs(connections) do
		pcall(function() conn:Disconnect() end)
	end
	if ScreenGui then
		pcall(function() ScreenGui:Destroy() end)
	end
end
