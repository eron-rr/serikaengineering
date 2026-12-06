--// [Operation Z-Day] Universal Gym Optimizer (Compatible Semua Executor PC & Mobile)
--// - 0% UNC required: jalan di Solara, Xeno, Wave, Delta, Arceus X, Codex, Hydrogen, Vega X, dll.
--// - Autoexec-safe (tunggu game:IsLoaded + LocalPlayer), bebas error di semua executor
--// - Fallback otomatis jika require() / CoreGui / VirtualInputManager / VirtualUser dibatasi executor
--// - Database Hex Skill Tree tertanam lengkap (Auto-Skill tetap jalan walau executor tidak bisa require)
--// - Custom Drag PC + Touch Mobile + tombol [-] Minimize & [X] Close di panel
--// Hotkey: [F6] Auto Click | [F7] Auto Rebirth | [F8] Auto Skill | [F9] Anti-AFK | [RightAlt] Hide/Show

--// 1. Tunggu game & player siap (aman untuk autoexec)
if not game:IsLoaded() then
	pcall(function() game.Loaded:Wait() end)
end

local function safeGetService(name)
	local ok, svc = pcall(function()
		return game:GetService(name)
	end)
	return ok and svc or nil
end

local Players             = safeGetService("Players")
local ReplicatedStorage   = safeGetService("ReplicatedStorage")
local RunService          = safeGetService("RunService")
local UserInputService    = safeGetService("UserInputService")
local HttpService         = safeGetService("HttpService")
local VirtualInputManager = safeGetService("VirtualInputManager")
local VirtualUser         = safeGetService("VirtualUser")

if not Players or not ReplicatedStorage or not RunService or not UserInputService then
	return
end

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
	task.wait(0.1)
	LocalPlayer = Players.LocalPlayer
end

--// Helper lintas versi Lua/Luau
local clockFn = (os and os.clock) or tick
local spawnFn = (task and task.spawn) or spawn
local waitFn  = (task and task.wait) or wait
local delayFn = (task and task.delay) or delay

--// Global environment aman (getgenv fallback ke _G)
local env = _G
pcall(function()
	if typeof(getgenv) == "function" then
		local g = getgenv()
		if typeof(g) == "table" then
			env = g
		end
	end
end)

if typeof(env._ZDayGymCleanup) == "function" then
	pcall(env._ZDayGymCleanup)
end

--// =========================================================================
--// KONFIGURASI (SEMUA FITUR LANGSUNG ON SAAT EXECUTE)
--// =========================================================================
local CONFIG = {
	AutoClick = true,
	AutoRebirth = true,
	AutoSkill = true,
	AntiAFK = true,
	RebirthCooldown = 0.30,
	SkillSpendCooldown = 0.10,
	AwakePingInterval = 45,
}

local CLICK_MODES = {
	{ Name = "OPTIMAL (Server Cap+)", Spam = false },
	{ Name = "TEST SPAM (60/s)",      Spam = true  },
}
local currentClickModeIdx = 1

--// =========================================================================
--// FALLBACK DATABASE SKILL TREE (TETAP JALAN WALAU require() GAGAL DI EXECUTOR)
--// =========================================================================
local FALLBACK_SKILLS = {
	Conditioning   = { Max = 3, Cost = 1, Parent = nil },
	-- Weapons
	Firepower      = { Max = 5, Cost = 1, Parent = "Conditioning" },
	HairTrigger    = { Max = 5, Cost = 1, Parent = "Firepower" },
	QuickHands     = { Max = 5, Cost = 1, Parent = "Firepower" },
	Deadeye        = { Max = 5, Cost = 2, Parent = "HairTrigger" },
	DeepMags       = { Max = 5, Cost = 2, Parent = "QuickHands" },
	GiantSlayer    = { Max = 5, Cost = 3, Parent = "Deadeye" },
	FirstStrike    = { Max = 5, Cost = 3, Parent = "Deadeye" },
	FragRounds     = { Max = 5, Cost = 3, Parent = "DeepMags" },
	MetalJacket    = { Max = 5, Cost = 3, Parent = "FragRounds" },
	Scavenger      = { Max = 5, Cost = 2, Parent = "QuickHands" },
	-- Tactics
	Amplifier      = { Max = 5, Cost = 1, Parent = "Conditioning" },
	Focus          = { Max = 5, Cost = 1, Parent = "Amplifier" },
	FleetFoot      = { Max = 5, Cost = 1, Parent = "Amplifier" },
	Bloodrush      = { Max = 5, Cost = 2, Parent = "Focus" },
	Momentum       = { Max = 5, Cost = 2, Parent = "FleetFoot" },
	StaticField    = { Max = 5, Cost = 3, Parent = "Bloodrush" },
	BreachingBlade = { Max = 5, Cost = 3, Parent = "Bloodrush" },
	Rampage        = { Max = 5, Cost = 3, Parent = "Momentum" },
	Volatile       = { Max = 5, Cost = 3, Parent = "Rampage" },
	Executioner    = { Max = 5, Cost = 2, Parent = "FleetFoot" },
	-- Utility
	Gadgeteer      = { Max = 5, Cost = 1, Parent = "Conditioning" },
	Lifeline       = { Max = 5, Cost = 1, Parent = "Gadgeteer" },
	Overdrive      = { Max = 5, Cost = 1, Parent = "Gadgeteer" },
	FieldMedic     = { Max = 5, Cost = 2, Parent = "Lifeline" },
	Reflex         = { Max = 5, Cost = 2, Parent = "Overdrive" },
	Guardian       = { Max = 5, Cost = 3, Parent = "FieldMedic" },
	Rally          = { Max = 5, Cost = 3, Parent = "FieldMedic" },
	Stockpile      = { Max = 1, Cost = 3, Parent = "Reflex" },
	-- Rewards
	Bounty         = { Max = 5, Cost = 1, Parent = "Conditioning" },
	PowerClicks    = { Max = 5, Cost = 1, Parent = "Bounty" },
	Reroll         = { Max = 5, Cost = 1, Parent = "Bounty" },
	Payday         = { Max = 5, Cost = 2, Parent = "PowerClicks" },
	TreasureHunter = { Max = 5, Cost = 2, Parent = "Reroll" },
	Lucky          = { Max = 5, Cost = 3, Parent = "Payday" },
	GymRat         = { Max = 5, Cost = 3, Parent = "Payday" },
	DoubleDraft    = { Max = 5, Cost = 3, Parent = "TreasureHunter" },
	MuscleMemory   = { Max = 5, Cost = 3, Parent = "DoubleDraft" },
	Scholar        = { Max = 5, Cost = 2, Parent = "Reroll" },
	-- Survival
	Recovery       = { Max = 5, Cost = 1, Parent = "Conditioning" },
	Painkillers    = { Max = 5, Cost = 1, Parent = "Recovery" },
	LastBreath     = { Max = 5, Cost = 1, Parent = "Recovery" },
	Siphon         = { Max = 5, Cost = 2, Parent = "Painkillers" },
	StrongHeart    = { Max = 5, Cost = 2, Parent = "LastBreath" },
	Vampire        = { Max = 5, Cost = 3, Parent = "Siphon" },
	FirstAid       = { Max = 5, Cost = 3, Parent = "Siphon" },
	EscapeArtist   = { Max = 5, Cost = 3, Parent = "StrongHeart" },
	Adrenaline     = { Max = 5, Cost = 3, Parent = "EscapeArtist" },
	-- Character
	SecondWind     = { Max = 5, Cost = 1, Parent = "Conditioning" },
	Toughness      = { Max = 5, Cost = 1, Parent = "SecondWind" },
	SteadyHands    = { Max = 5, Cost = 1, Parent = "SecondWind" },
	BlastGuard     = { Max = 5, Cost = 2, Parent = "Toughness" },
	SureAim        = { Max = 5, Cost = 2, Parent = "SteadyHands" },
	TitanFrame     = { Max = 5, Cost = 3, Parent = "BlastGuard" },
	IronSkin       = { Max = 5, Cost = 3, Parent = "BlastGuard" },
	HardShell      = { Max = 5, Cost = 3, Parent = "SureAim" },
}

local PRESETS = {
	{
		Name = "GYM FARM",
		Steps = {
			{ id = "Conditioning",   mode = "OPEN" },
			{ id = "Bounty",         mode = "OPEN" },
			{ id = "PowerClicks",    mode = "MAX"  },
			{ id = "Payday",         mode = "OPEN" },
			{ id = "GymRat",         mode = "MAX"  },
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

--// =========================================================================
--// RESOLVER REMOTE & MODULE AMAN (MULTI-FALLBACK TANPA ERROR)
--// =========================================================================
local GymRemote = nil
local StrengthConfig = nil

local function findGymRemote()
	local sharedFolder = ReplicatedStorage:FindFirstChild("Shared")
	-- 1. Jalur resmi via Shared.Net
	if sharedFolder then
		local netMod = sharedFolder:FindFirstChild("Net")
		if netMod and netMod:IsA("ModuleScript") then
			local ok, netTbl = pcall(require, netMod)
			if ok and typeof(netTbl) == "table" and typeof(netTbl.get) == "function" then
				local okGet, rem = pcall(netTbl.get, "Gym")
				if okGet and typeof(rem) == "Instance" and rem:IsA("RemoteEvent") then
					return rem
				end
			end
		end
	end

	-- 2. Jalur folder langsung (jika executor memblokir require)
	for _, folderName in ipairs({ "Remotes", "Events", "Net", "Shared" }) do
		local folder = ReplicatedStorage:FindFirstChild(folderName)
		if folder then
			local direct = folder:FindFirstChild("Gym", true)
			if direct and direct:IsA("RemoteEvent") then
				return direct
			end
		end
	end

	-- 3. Pencarian penuh di ReplicatedStorage
	for _, desc in ipairs(ReplicatedStorage:GetDescendants()) do
		if desc:IsA("RemoteEvent") and desc.Name == "Gym" then
			return desc
		end
	end
	return nil
end

local function loadStrengthConfig()
	local sharedFolder = ReplicatedStorage:FindFirstChild("Shared")
	local cfgFolder = sharedFolder and sharedFolder:FindFirstChild("Config")
	local strMod = cfgFolder and cfgFolder:FindFirstChild("Strength")
	if strMod and strMod:IsA("ModuleScript") then
		local ok, data = pcall(require, strMod)
		if ok and typeof(data) == "table" then
			return data
		end
	end
	return nil
end

-- Tunggu sebentar jika baru masuk server
do
	local deadline = clockFn() + 8
	while clockFn() < deadline do
		GymRemote = findGymRemote()
		StrengthConfig = StrengthConfig or loadStrengthConfig()
		if GymRemote then break end
		waitFn(0.25)
	end
end

if not GymRemote then
	warn("[Z-Day Gym] RemoteEvent 'Gym' belum ditemukan di ReplicatedStorage.")
	return
end

local function safeFireGym(...)
	if not GymRemote or not GymRemote.Parent then
		GymRemote = findGymRemote()
		if not GymRemote then return false end
	end
	local args = { ... }
	local ok = pcall(function()
		GymRemote:FireServer(table.unpack(args))
	end)
	return ok
end

--// =========================================================================
--// STATE INTERNAL & LIVE SERVER CURL/S TRACKER
--// =========================================================================
local running = true
local isMinimized = false
local isRespeccing = false
local connections = {}
local lastClickTime = 0
local lastRebirthTry = 0
local lastSkillSpend = 0
local lastAwakePing = clockFn()
local curlHistory = {}

table.insert(connections, GymRemote.OnClientEvent:Connect(function(kind, payload)
	if kind == "Curl" then
		table.insert(curlHistory, { t = clockFn(), amt = tonumber(payload) or 0 })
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
--// ENGINE AUTO-SKILL UNIVERSAL (NATIVE MODULE + FULL FALLBACK)
--// =========================================================================
local function decodeSkills()
	local raw = LocalPlayer:GetAttribute("Skills")

	-- 1. Pakai decoder resmi Strength.decode jika tersedia
	if StrengthConfig and typeof(StrengthConfig.decode) == "function" then
		local ok, res = pcall(StrengthConfig.decode, raw)
		if ok and typeof(res) == "table" then
			return res
		end
	end

	-- 2. Fallback parser universal (JSON / "Skill:3,Skill2:5" / "Skill=3;Skill2=5")
	local out = {}
	if typeof(raw) == "table" then
		for k, v in pairs(raw) do
			out[tostring(k)] = tonumber(v) or 0
		end
		return out
	elseif typeof(raw) == "string" and raw ~= "" then
		if HttpService and raw:sub(1, 1) == "{" then
			local ok, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
			if ok and typeof(decoded) == "table" then
				for k, v in pairs(decoded) do
					out[tostring(k)] = tonumber(v) or 0
				end
				return out
			end
		end
		for id, rankStr in raw:gmatch("([%w_]+)%s*[:=]%s*(%d+)") do
			out[id] = tonumber(rankStr) or 0
		end
	end
	return out
end

local function skillExists(skillId)
	if StrengthConfig and typeof(StrengthConfig.Skills) == "table" then
		return StrengthConfig.Skills[skillId] ~= nil
	end
	return FALLBACK_SKILLS[skillId] ~= nil
end

local function getMaxRank(skillId)
	if StrengthConfig and typeof(StrengthConfig.ranksOf) == "function" then
		local ok, r = pcall(StrengthConfig.ranksOf, skillId)
		if ok and typeof(r) == "number" then return r end
	end
	local fb = FALLBACK_SKILLS[skillId]
	return (fb and fb.Max) or 5
end

local function getSkillCost(skillId)
	if StrengthConfig and typeof(StrengthConfig.cost) == "function" then
		local ok, c = pcall(StrengthConfig.cost, skillId)
		if ok and typeof(c) == "number" then return c end
	end
	local fb = FALLBACK_SKILLS[skillId]
	return (fb and fb.Cost) or 1
end

local function getSkillParent(skillId)
	if StrengthConfig and typeof(StrengthConfig.parent) == "function" then
		local ok, p = pcall(StrengthConfig.parent, skillId)
		if ok then return p end
	end
	local fb = FALLBACK_SKILLS[skillId]
	return fb and fb.Parent or nil
end

local function getOpenNeed(skillId)
	local openReq = (StrengthConfig and tonumber(StrengthConfig.Open)) or 3
	return math.min(openReq, getMaxRank(skillId))
end

local function isSkillOpen(skillId, decoded)
	if StrengthConfig and typeof(StrengthConfig.isOpen) == "function" then
		local ok, open = pcall(StrengthConfig.isOpen, skillId, decoded)
		if ok then return open == true end
	end
	local parentId = getSkillParent(skillId)
	if not parentId then return true end
	return (decoded[parentId] or 0) >= getOpenNeed(parentId)
end

local function resolveNeededSkill(skillId, decoded, depth)
	if (depth or 0) > 8 then return nil end
	if isSkillOpen(skillId, decoded) then
		return skillId
	end
	local parentId = getSkillParent(skillId)
	if parentId then
		return resolveNeededSkill(parentId, decoded, (depth or 0) + 1)
	end
	return nil
end

local function pickNextPresetSkill(sp)
	local preset = PRESETS[currentPresetIdx]
	if not preset then return nil, "-" end

	local decoded = decodeSkills()
	for _, step in ipairs(preset.Steps) do
		local id = step.id
		if skillExists(id) then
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
--// STATUS GYM & ANTI-AFK UNIVERSAL (PC + MOBILE, TANPA PUTUS CURLING)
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
	local str = tonumber(LocalPlayer:GetAttribute("Strength")) or 0
	local lvl = tonumber(LocalPlayer:GetAttribute("StrengthLevel"))
	if lvl == nil then
		if StrengthConfig and typeof(StrengthConfig.level) == "function" then
			local ok, calc = pcall(StrengthConfig.level, str)
			lvl = (ok and tonumber(calc)) or 0
		else
			lvl = 0
		end
	end

	local rebirthAt = tonumber(LocalPlayer:GetAttribute("RebirthAt"))
		or (StrengthConfig and tonumber(StrengthConfig.First))
		or 10
	local rebirths = tonumber(LocalPlayer:GetAttribute("Rebirths")) or 0
	local sp = tonumber(LocalPlayer:GetAttribute("SkillPoints")) or 0

	local canRebirth = true
	if StrengthConfig and typeof(StrengthConfig.canRebirth) == "function" then
		local ok, res = pcall(StrengthConfig.canRebirth, rebirths)
		if ok then canRebirth = (res == true) end
	end

	local maxClicks = (StrengthConfig and tonumber(StrengthConfig.Clicks)) or 8
	local clickMul = tonumber(LocalPlayer:GetAttribute("ClickMul")) or 1
	return str, lvl, rebirthAt, rebirths, sp, canRebirth, maxClicks, clickMul
end

local function fmtNum(n)
	n = tonumber(n) or 0
	if n >= 1e6 then return string.format("%.2fM", n / 1e6) end
	if n >= 1e3 then return string.format("%.1fK", n / 1e3) end
	return string.format("%.1f", n)
end

-- Anti-AFK Layer 1: Respon LocalPlayer.Idled
table.insert(connections, LocalPlayer.Idled:Connect(function()
	if not CONFIG.AntiAFK then return end
	if VirtualUser then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end
end))

-- Anti-AFK Layer 2: Ping onAwake Client.Gym tanpa gerak/lompat
local function sendHarmlessAwakeInput()
	local sent = false
	if VirtualInputManager then
		sent = pcall(function()
			VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.F13, false, game)
			waitFn(0.03)
			VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.F13, false, game)
		end)
	end
	if not sent and VirtualUser then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end
end

--// =========================================================================
--// GUI MOUNTING AMAN (gethui -> CoreGui -> PlayerGui, BERSIHKAN GHOST UI)
--// =========================================================================
local UI_NAME = "ZDayGymAutoUI"

local function cleanupOldUis()
	local candidates = {}
	pcall(function()
		if typeof(gethui) == "function" then
			local h = gethui()
			if typeof(h) == "Instance" then table.insert(candidates, h) end
		end
	end)
	local cg = safeGetService("CoreGui")
	if cg then table.insert(candidates, cg) end
	local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if pg then table.insert(candidates, pg) end

	for _, container in ipairs(candidates) do
		pcall(function()
			local old = container:FindFirstChild(UI_NAME)
			if old then old:Destroy() end
		end)
	end
end

local function mountScreenGui(gui)
	-- 1. Coba gethui()
	local mounted = false
	pcall(function()
		if typeof(gethui) == "function" then
			local h = gethui()
			if typeof(h) == "Instance" then
				gui.Parent = h
				mounted = (gui.Parent == h)
			end
		end
	end)
	if mounted then return true end

	-- 2. Coba CoreGui
	local cg = safeGetService("CoreGui")
	if cg then
		pcall(function()
			gui.Parent = cg
			mounted = (gui.Parent == cg)
		end)
		if mounted then return true end
	end

	-- 3. Fallback universal PlayerGui (100% jalan di semua executor)
	local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)
	if pg then
		pcall(function()
			gui.Parent = pg
			mounted = (gui.Parent == pg)
		end)
	end
	return mounted
end

cleanupOldUis()

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = UI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 105
mountScreenGui(ScreenGui)

local FULL_SIZE = UDim2.fromOffset(258, 326)
local MINI_SIZE = UDim2.fromOffset(258, 30)

local Main = Instance.new("Frame")
Main.Size = FULL_SIZE
Main.Position = UDim2.new(1, -276, 0.5, -163) -- sisi kanan agar tidak menimpa panel Combat di kiri
Main.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
Main.BorderSizePixel = 0
Main.Active = true
Main.ClipsDescendants = true
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 8)

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(215, 160, 50)
Stroke.Transparency = 0.35
Stroke.Thickness = 1
Stroke.Parent = Main

--// Header Bar (Custom Drag PC + Mobile Touch)
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 30)
Header.BackgroundTransparency = 1
Header.Active = true
Header.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -58, 1, 0)
Title.Position = UDim2.fromOffset(10, 0)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.GothamBold
Title.TextSize = 12
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.TextColor3 = Color3.fromRGB(255, 206, 84)
Title.Text = "Z-Day Gym  [RightAlt]"
Title.Parent = Header

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.fromOffset(22, 20)
MinBtn.Position = UDim2.new(1, -50, 0.5, -10)
MinBtn.BackgroundColor3 = Color3.fromRGB(45, 50, 62)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.TextColor3 = Color3.new(1, 1, 1)
MinBtn.Text = "-"
MinBtn.BorderSizePixel = 0
MinBtn.Parent = Header
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 5)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.fromOffset(22, 20)
CloseBtn.Position = UDim2.new(1, -25, 0.5, -10)
CloseBtn.BackgroundColor3 = Color3.fromRGB(185, 55, 50)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.TextColor3 = Color3.new(1, 1, 1)
CloseBtn.Text = "X"
CloseBtn.BorderSizePixel = 0
CloseBtn.Parent = Header
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 5)

-- Custom Universal Drag (Mouse + Touch)
do
	local dragging = false
	local dragInput = nil
	local dragStart = nil
	local startPos = nil

	table.insert(connections, Header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = Main.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end))

	table.insert(connections, Header.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end))

	table.insert(connections, UserInputService.InputChanged:Connect(function(input)
		if dragging and input == dragInput and dragStart and startPos then
			local delta = input.Position - dragStart
			Main.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end))
end

local Body = Instance.new("Frame")
Body.Size = UDim2.new(1, 0, 1, -30)
Body.Position = UDim2.fromOffset(0, 30)
Body.BackgroundTransparency = 1
Body.Parent = Main

MinBtn.MouseButton1Click:Connect(function()
	isMinimized = not isMinimized
	Body.Visible = not isMinimized
	Main.Size = isMinimized and MINI_SIZE or FULL_SIZE
	MinBtn.Text = isMinimized and "+" or "-"
end)

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -16, 0, 60)
StatusLabel.Position = UDim2.fromOffset(8, 2)
StatusLabel.BackgroundColor3 = Color3.fromRGB(28, 31, 38)
StatusLabel.BorderSizePixel = 0
StatusLabel.Font = Enum.Font.GothamMedium
StatusLabel.TextSize = 10
StatusLabel.TextWrapped = true
StatusLabel.TextColor3 = Color3.fromRGB(210, 218, 230)
StatusLabel.Text = "Memuat..."
StatusLabel.Parent = Body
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
	btn.Parent = Body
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

makeToggle(68,  "[F6] Auto Click",   "AutoClick")
makeToggle(98,  "[F7] Auto Rebirth", "AutoRebirth")
makeToggle(128, "[F8] Auto Skill",   "AutoSkill")
makeToggle(158, "[F9] Anti-AFK",     "AntiAFK")

local SpeedBtn = Instance.new("TextButton")
SpeedBtn.Size = UDim2.new(1, -16, 0, 28)
SpeedBtn.Position = UDim2.fromOffset(8, 190)
SpeedBtn.Font = Enum.Font.GothamBold
SpeedBtn.TextSize = 11
SpeedBtn.TextColor3 = Color3.new(1, 1, 1)
SpeedBtn.BorderSizePixel = 0
SpeedBtn.Parent = Body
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
PresetBtn.Position = UDim2.fromOffset(8, 224)
PresetBtn.BackgroundColor3 = Color3.fromRGB(64, 96, 165)
PresetBtn.Font = Enum.Font.GothamBold
PresetBtn.TextSize = 11
PresetBtn.TextColor3 = Color3.new(1, 1, 1)
PresetBtn.BorderSizePixel = 0
PresetBtn.Parent = Body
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
RespecBtn.Position = UDim2.fromOffset(8, 258)
RespecBtn.BackgroundColor3 = Color3.fromRGB(215, 158, 46)
RespecBtn.Font = Enum.Font.GothamBold
RespecBtn.TextSize = 11
RespecBtn.TextColor3 = Color3.fromRGB(18, 18, 18)
RespecBtn.Text = "Respec & Apply Preset (FREE)"
RespecBtn.BorderSizePixel = 0
RespecBtn.Parent = Body
Instance.new("UICorner", RespecBtn).CornerRadius = UDim.new(0, 6)

RespecBtn.MouseButton1Click:Connect(function()
	if isRespeccing then return end
	isRespeccing = true
	RespecBtn.Text = "Resetting -> Applying..."
	safeFireGym("Reset")
	CONFIG.AutoSkill = true
	buttons.AutoSkill()
	lastSkillSpend = clockFn() + 0.15
	delayFn(1.5, function()
		isRespeccing = false
		if RespecBtn and RespecBtn.Parent then
			RespecBtn.Text = "Respec & Apply Preset (FREE)"
		end
	end)
end)

table.insert(connections, UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	local kc = input.KeyCode
	if kc == Enum.KeyCode.F6 then
		CONFIG.AutoClick = not CONFIG.AutoClick
		buttons.AutoClick()
	elseif kc == Enum.KeyCode.F7 then
		CONFIG.AutoRebirth = not CONFIG.AutoRebirth
		buttons.AutoRebirth()
	elseif kc == Enum.KeyCode.F8 then
		CONFIG.AutoSkill = not CONFIG.AutoSkill
		buttons.AutoSkill()
	elseif kc == Enum.KeyCode.F9 then
		CONFIG.AntiAFK = not CONFIG.AntiAFK
		buttons.AntiAFK()
	elseif kc == Enum.KeyCode.RightAlt then
		Main.Visible = not Main.Visible
	end
end))

--// =========================================================================
--// HEARTBEAT: CLICKER PRESISI + REBIRTH INSTAN (100% PCALL GUARDED)
--// =========================================================================
table.insert(connections, RunService.Heartbeat:Connect(function()
	if not running then return end

	local now = clockFn()
	local curling = isCurling()
	local _, lvl, rebirthAt, _, _, canRebirth, maxClicks = getGymStats()

	if CONFIG.AutoRebirth and canRebirth and lvl >= rebirthAt then
		if (now - lastRebirthTry) >= CONFIG.RebirthCooldown then
			lastRebirthTry = now
			safeFireGym("Rebirth")
		end
		return
	end

	if CONFIG.AutoClick and curling and lvl < rebirthAt then
		local mode = CLICK_MODES[currentClickModeIdx]
		if mode.Spam then
			safeFireGym("Click")
		else
			local targetRate = math.max(1, maxClicks + 2)
			if (now - lastClickTime) >= (1 / targetRate) then
				lastClickTime = now
				safeFireGym("Click")
			end
		end
	end
end))

--// =========================================================================
--// LOOP STATUS UI + AUTO SKILL + ANTI-AFK
--// =========================================================================
spawnFn(function()
	while running do
		pcall(function()
			local now = clockFn()
			local curling = isCurling()
			local _, lvl, rebirthAt, rebirths, sp, canRebirth, maxClicks, clickMul = getGymStats()
			local realCurlsPerSec, realStrPerSec = getRealServerRate(now)
			local nextSkill, statusText = pickNextPresetSkill(sp)
			local passStr = hasPassAutoClick() and "PASS:ON" or "PASS:NO"
			local rbStr = canRebirth and ("RB " .. rebirths) or ("RB MAX")

			if StatusLabel and StatusLabel.Parent then
				StatusLabel.Text = string.format(
					"%s | LV %d/%d | %s | SP %d\nServer: %.2f curl/s (%s STR/s)\nCap:%d/s | Mul:%.2fx | %s | %s",
					curling and "CURLING" or "STANDBY",
					lvl, rebirthAt, rbStr, sp,
					realCurlsPerSec, fmtNum(realStrPerSec),
					maxClicks, clickMul, passStr,
					statusText or "-"
				)
				StatusLabel.TextColor3 = curling
					and Color3.fromRGB(110, 222, 122)
					or Color3.fromRGB(205, 212, 224)
			end

			if CONFIG.AutoSkill and nextSkill and (now - lastSkillSpend) >= CONFIG.SkillSpendCooldown then
				lastSkillSpend = now
				safeFireGym("Rank", nextSkill)
			end

			if CONFIG.AntiAFK and (now - lastAwakePing) >= CONFIG.AwakePingInterval then
				lastAwakePing = now
				sendHarmlessAwakeInput()
			end
		end)
		waitFn(0.1)
	end
end)

--// Cleanup bersih (dipanggil saat re-execute atau tombol [X])
local function cleanup()
	if not running then return end
	running = false
	for _, conn in ipairs(connections) do
		pcall(function() conn:Disconnect() end)
	end
	connections = {}
	if ScreenGui then
		pcall(function() ScreenGui:Destroy() end)
		ScreenGui = nil
	end
end

env._ZDayGymCleanup = cleanup
CloseBtn.MouseButton1Click:Connect(cleanup)
