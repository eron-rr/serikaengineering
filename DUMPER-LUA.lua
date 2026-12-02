--// ALL-IN-ONE GAME ARCHITECTURE & SCRIPT DUMPER (SINGLE .TXT - FINAL BUG-FREE)
--// 1 Tombol Utama | 1 File .txt Sesuai Nama Game | Anti-Crash & Zero FPS Drop
--// Kompatibel untuk semua Executor External (PC, Mobile & Emulator)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local Teams = game:GetService("Teams")
local StarterGui = game:GetService("StarterGui")
local StarterPack = game:GetService("StarterPack")
local StarterPlayer = game:GetService("StarterPlayer")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")

--// ==========================================
--// 0. AUTO-CLEANUP INSTANCE LAMA (ANTI LEAK)
--// ==========================================
local function getEnvTable()
	local ok, genv = pcall(function()
		return getgenv and getgenv()
	end)
	if ok and type(genv) == "table" then
		return genv
	end
	return nil
end

local globalEnv = getEnvTable()
if globalEnv and type(globalEnv.__SingleTxtDumperCleanup) == "function" then
	pcall(globalEnv.__SingleTxtDumperCleanup)
end

local connections = {}
local isDestroyed = false
local isRunning = false
local cancelFlag = false

--// ==========================================
--// 1. KONFIGURASI ANTI-CRASH & ANTI-FPS DROP
--// ==========================================
local Config = {
	IncludeProperties = true,
	IncludeDefaultRoblox = false,
	FrameBudget = 0.006,    -- Maks 6ms per frame agar FPS tetap mulus
	DecompileDelay = 0.10,  -- Jeda aman antar decompile (anti force close)
	StreamChunkSize = 45000 -- Flush ke disk tiap ~45KB (hemat RAM)
}

local DEFAULT_ROBLOX_NAMES = {
	PlayerModule = true,
	ChatScript = true,
	BubbleChat = true,
	RbxCharacterSounds = true,
	PlayerScriptsLoader = true,
	DefaultChatSystemChatEvents = true,
	Chat = true,
	Freecam = true,
}

local REMOTE_SET = {
	RemoteEvent = true,
	RemoteFunction = true,
	UnreliableRemoteEvent = true,
	BindableEvent = true,
	BindableFunction = true,
}

local SCRIPT_SET = {
	Script = true,
	LocalScript = true,
	ModuleScript = true,
}

local VALUE_CLASSES = {
	BoolValue = true,
	BrickColorValue = true,
	CFrameValue = true,
	Color3Value = true,
	IntValue = true,
	NumberValue = true,
	ObjectValue = true,
	RayValue = true,
	StringValue = true,
	Vector3Value = true,
}

local BASEPART_CLASSES = {
	Part = true,
	WedgePart = true,
	CornerWedgePart = true,
	TrussPart = true,
	Seat = true,
	VehicleSeat = true,
	SpawnLocation = true,
	UnionOperation = true,
	NegateOperation = true,
	IntersectOperation = true,
	PartOperation = true,
}

local RESERVED_WIN_NAMES = {
	CON = true, PRN = true, AUX = true, NUL = true,
	COM1 = true, COM2 = true, COM3 = true, COM4 = true, COM5 = true,
	COM6 = true, COM7 = true, COM8 = true, COM9 = true,
	LPT1 = true, LPT2 = true, LPT3 = true, LPT4 = true, LPT5 = true,
	LPT6 = true, LPT7 = true, LPT8 = true, LPT9 = true,
}

local indentCache = setmetatable({}, {
	__index = function(self, depth)
		local s = string.rep("  ", depth)
		rawset(self, depth, s)
		return s
	end,
})

--// ==========================================
--// 2. MULTI-EXECUTOR SAFE API WRAPPERS
--// ==========================================
local function getEnvFunc(name, directGetter)
	local okDirect, fn = pcall(directGetter)
	if okDirect and type(fn) == "function" then
		return fn
	end
	if globalEnv and type(globalEnv[name]) == "function" then
		return globalEnv[name]
	end
	return nil
end

local writeFileFunc = getEnvFunc("writefile", function() return writefile end)
local appendFileFunc = getEnvFunc("appendfile", function() return appendfile end)
local decompileFunc = getEnvFunc("decompile", function() return decompile end)
local getHuiFunc = getEnvFunc("gethui", function() return gethui end)

local function getLocalPlayer()
	return Players.LocalPlayer
end

local function safeGetName(inst)
	local ok, res = pcall(function()
		return inst.Name
	end)
	return ok and tostring(res) or "[Restricted]"
end

local function safeGetClass(inst)
	local ok, res = pcall(function()
		return inst.ClassName
	end)
	return ok and tostring(res) or "Unknown"
end

local function safeProp(inst, propName)
	local ok, res = pcall(function()
		return inst[propName]
	end)
	return ok and res or nil
end

local function safeGetChildren(inst)
	local ok, res = pcall(function()
		return inst:GetChildren()
	end)
	return (ok and type(res) == "table") and res or {}
end

local function safeGetAttributes(inst)
	local ok, res = pcall(function()
		return inst:GetAttributes()
	end)
	return (ok and type(res) == "table") and res or {}
end

local function safeGetTags(inst)
	local ok, res = pcall(function()
		return CollectionService:GetTags(inst)
	end)
	return (ok and type(res) == "table") and res or {}
end

local function safeGetPath(inst)
	local segments = {}
	local current = inst
	local guard = 0
	while current and current ~= game and guard < 128 do
		table.insert(segments, 1, safeGetName(current))
		local ok, parent = pcall(function()
			return current.Parent
		end)
		if not ok then
			break
		end
		current = parent
		guard += 1
	end
	return "game." .. table.concat(segments, ".")
end

local function sanitizeFileName(name)
	-- Ambil hanya karakter ASCII aman agar 100% kompatibel di semua OS & Executor
	local clean = tostring(name or ""):gsub("[^%w%-%._ ]", " ")
	clean = clean:gsub("%s+", "_"):gsub("_+", "_")
	clean = clean:gsub("^[%._%-]+", ""):gsub("[%._%-]+$", "")
	if #clean == 0 or RESERVED_WIN_NAMES[string.upper(clean)] then
		clean = "RobloxGame_" .. tostring(game.PlaceId)
	end
	if #clean > 75 then
		clean = string.sub(clean, 1, 75):gsub("[%._%-]+$", "")
	end
	if #clean == 0 then
		clean = "RobloxGame_" .. tostring(game.PlaceId)
	end
	return clean
end

local cachedGameName = nil
local cachedFileName = "RobloxGame_" .. tostring(game.PlaceId) .. ".txt"
local isResolvingName = false

local function resolveGameInfo()
	if cachedGameName then
		return cachedGameName, cachedFileName
	end
	while isResolvingName do
		task.wait(0.05)
		if cachedGameName then
			return cachedGameName, cachedFileName
		end
	end

	isResolvingName = true
	local ok, info = pcall(function()
		return MarketplaceService:GetProductInfo(game.PlaceId)
	end)
	if ok and type(info) == "table" and type(info.Name) == "string" and #info.Name > 0 then
		cachedGameName = info.Name
	else
		cachedGameName = "RobloxGame_" .. tostring(game.PlaceId)
	end
	cachedFileName = sanitizeFileName(cachedGameName) .. ".txt"
	isResolvingName = false

	return cachedGameName, cachedFileName
end

--// ==========================================
--// 3. FORMATTER & EXTRACTOR ENGINE
--// ==========================================
local function escapeSingleLine(str)
	local s = str:gsub("%z", "\\0"):gsub("\\", "\\\\"):gsub("\r", "\\r"):gsub("\n", "\\n"):gsub('"', '\\"')
	if #s > 180 then
		s = string.sub(s, 1, 180) .. "...(" .. #str .. " chars)"
	end
	return '"' .. s .. '"'
end

local function formatValue(val)
	local t = typeof(val)
	if t == "string" then
		return escapeSingleLine(val)
	elseif t == "number" then
		if val ~= val then
			return "nan"
		elseif val == math.huge then
			return "inf"
		elseif val == -math.huge then
			return "-inf"
		elseif val % 1 == 0 then
			return tostring(val)
		end
		return string.format("%.4f", val)
	elseif t == "boolean" then
		return tostring(val)
	elseif t == "Vector3" then
		return string.format("Vector3(%.2f, %.2f, %.2f)", val.X, val.Y, val.Z)
	elseif t == "Vector2" then
		return string.format("Vector2(%.2f, %.2f)", val.X, val.Y)
	elseif t == "CFrame" then
		local p = val.Position
		return string.format("CFrame(%.2f, %.2f, %.2f)", p.X, p.Y, p.Z)
	elseif t == "Color3" then
		return string.format("RGB(%d, %d, %d)", math.floor(val.R * 255), math.floor(val.G * 255), math.floor(val.B * 255))
	elseif t == "UDim2" then
		return string.format("UDim2({%.2f,%d},{%.2f,%d})", val.X.Scale, val.X.Offset, val.Y.Scale, val.Y.Offset)
	elseif t == "Instance" then
		return "Instance<" .. safeGetPath(val) .. ">"
	elseif t == "EnumItem" then
		return tostring(val)
	else
		return tostring(val)
	end
end

local function extractDetailedProperties(inst, className)
	local details = {}

	if VALUE_CLASSES[className] then
		local v = safeProp(inst, "Value")
		if v ~= nil then
			table.insert(details, "Value=" .. formatValue(v))
		end
	elseif className == "Sound" then
		table.insert(details, "SoundId=" .. tostring(safeProp(inst, "SoundId")))
		table.insert(details, "Volume=" .. formatValue(safeProp(inst, "Volume")))
		table.insert(details, "Looped=" .. tostring(safeProp(inst, "Looped")))
	elseif className == "MeshPart" then
		table.insert(details, "MeshId=" .. tostring(safeProp(inst, "MeshId")))
		table.insert(details, "TextureID=" .. tostring(safeProp(inst, "TextureID")))
		table.insert(details, "Size=" .. formatValue(safeProp(inst, "Size")))
	elseif BASEPART_CLASSES[className] then
		table.insert(details, "Size=" .. formatValue(safeProp(inst, "Size")))
		table.insert(details, "Pos=" .. formatValue(safeProp(inst, "Position")))
		table.insert(details, "Mat=" .. tostring(safeProp(inst, "Material")))
		table.insert(details, "Anchored=" .. tostring(safeProp(inst, "Anchored")))
	elseif className == "SpecialMesh" or className == "FileMesh" then
		table.insert(details, "MeshId=" .. tostring(safeProp(inst, "MeshId")))
		table.insert(details, "TextureId=" .. tostring(safeProp(inst, "TextureId")))
	elseif className == "Decal" or className == "Texture" then
		table.insert(details, "Texture=" .. tostring(safeProp(inst, "Texture")))
	elseif className == "Animation" then
		table.insert(details, "AnimationId=" .. tostring(safeProp(inst, "AnimationId")))
	elseif className == "TextLabel" or className == "TextButton" or className == "TextBox" then
		local txt = safeProp(inst, "Text")
		if type(txt) == "string" and txt ~= "" then
			table.insert(details, "Text=" .. escapeSingleLine(txt))
		end
	elseif className == "ImageLabel" or className == "ImageButton" then
		local img = safeProp(inst, "Image")
		if type(img) == "string" and img ~= "" then
			table.insert(details, "Image=" .. img)
		end
	elseif className == "ProximityPrompt" then
		table.insert(details, "Action=" .. formatValue(safeProp(inst, "ActionText")))
		table.insert(details, "Object=" .. formatValue(safeProp(inst, "ObjectText")))
	elseif className == "Humanoid" then
		table.insert(details, string.format("HP=%s/%s", formatValue(safeProp(inst, "Health")), formatValue(safeProp(inst, "MaxHealth"))))
		table.insert(details, "WalkSpeed=" .. formatValue(safeProp(inst, "WalkSpeed")))
	end

	local tags = safeGetTags(inst)
	if #tags > 0 then
		table.insert(details, "Tags=[" .. table.concat(tags, ", ") .. "]")
	end

	local attrs = safeGetAttributes(inst)
	if next(attrs) ~= nil then
		local aList = {}
		for k, v in pairs(attrs) do
			table.insert(aList, tostring(k) .. "=" .. formatValue(v))
		end
		table.sort(aList)
		table.insert(details, "Attrs={" .. table.concat(aList, ", ") .. "}")
	end

	return details
end

local function isClientRunnableScript(inst, className)
	if className == "LocalScript" or className == "ModuleScript" then
		return true
	end
	if className == "Script" then
		local runCtx = safeProp(inst, "RunContext")
		if runCtx == Enum.RunContext.Client then
			return true
		end
	end
	return false
end

local function extractSingleScriptSource(inst, className)
	local okParent, parent = pcall(function()
		return inst and inst.Parent
	end)
	if not okParent or not parent then
		return false, "-- [Objek script sudah dihapus/nil]", "Invalid", false
	end

	-- 1. Coba .Source langsung jika tersedia
	local okSrc, src = pcall(function()
		return inst.Source
	end)
	if okSrc and type(src) == "string" and #src > 0 then
		return true, src, "Source", false
	end

	-- 2. Hanya skip Server Script murni (Script dengan RunContext.Client tetap didecompile)
	if not isClientRunnableScript(inst, className) then
		return false, "-- [Server Script: bytecode tidak direplikasi ke client]", "ServerOnly", false
	end

	-- 3. Decompile LocalScript / ModuleScript / Client RunContext Script
	if decompileFunc then
		local okDec, decSrc = pcall(decompileFunc, inst)
		if okDec and type(decSrc) == "string" and #decSrc > 0 then
			return true, decSrc, "Decompile", true
		else
			return false, "-- [Decompile gagal/kosong: " .. tostring(decSrc) .. "]", "Failed", true
		end
	end

	return false, "-- [Fungsi decompile() tidak tersedia di executor ini]", "Unavailable", false
end

--// ==========================================
--// 4. DIRECT-TO-DISK STREAM WRITER (ANTI OOM)
--// ==========================================
local function createFileWriter(filePath)
	local writer = {
		path = filePath,
		useAppend = false,
		hasError = false,
		chunk = {},
		chunkBytes = 0,
		fallbackBuffer = {},
	}

	local okInit = pcall(writeFileFunc, filePath, "")
	if not okInit then
		return nil, "Gagal membuat file: " .. tostring(filePath)
	end

	-- Uji appendfile dengan newline ringan agar kompatibel di executor yg menolak string kosong
	if appendFileFunc then
		local okTest = pcall(appendFileFunc, filePath, "")
		if okTest then
			writer.useAppend = true
		end
	end

	function writer:flush()
		if #self.chunk == 0 then
			return true
		end
		local payload = table.concat(self.chunk):gsub("%z", "\\0")
		table.clear(self.chunk)
		self.chunkBytes = 0

		if self.useAppend then
			local ok = pcall(appendFileFunc, self.path, payload)
			if not ok then
				self.hasError = true
				return false
			end
		else
			table.insert(self.fallbackBuffer, payload)
		end
		return true
	end

	function writer:write(text)
		local safeText = tostring(text or "")
		table.insert(self.chunk, safeText)
		self.chunkBytes += #safeText
		if self.chunkBytes >= Config.StreamChunkSize then
			return self:flush()
		end
		return true
	end

	function writer:writeLine(line)
		return self:write(tostring(line or "") .. "\n")
	end

	function writer:close()
		local okFlush = self:flush()
		if not self.useAppend then
			local finalData = table.concat(self.fallbackBuffer):gsub("%z", "\\0")
			table.clear(self.fallbackBuffer)
			local okWrite = pcall(writeFileFunc, self.path, finalData)
			return okWrite and not self.hasError
		end
		return okFlush and not self.hasError
	end

	return writer
end

--// ==========================================
--// 5. ANTARMUKA UI STANDAR (RINGKAS & 1 TOMBOL)
--// ==========================================
local function getSafeGuiParent()
	if getHuiFunc then
		local okHui, hui = pcall(getHuiFunc)
		if okHui and hui then
			return hui
		end
	end
	local okCore, core = pcall(function()
		local cg = game:GetService("CoreGui")
		local probe = Instance.new("Folder")
		probe.Parent = cg
		probe:Destroy()
		return cg
	end)
	if okCore and core then
		return core
	end
	local lp = getLocalPlayer() or Players.PlayerAdded:Wait()
	if lp then
		return lp:WaitForChild("PlayerGui")
	end
	return StarterGui
end

local guiParent = getSafeGuiParent()
local oldGui = guiParent:FindFirstChild("SingleTxtGameDumperUI")
if oldGui then
	oldGui:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SingleTxtGameDumperUI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = guiParent

-- Tombol Melayang Saat Minimize
local restoreBtn = Instance.new("TextButton")
restoreBtn.Size = UDim2.new(0, 126, 0, 32)
restoreBtn.Position = UDim2.new(0, 16, 0.5, -16)
restoreBtn.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
restoreBtn.BorderSizePixel = 0
restoreBtn.Text = "Dumper [K]"
restoreBtn.TextColor3 = Color3.fromRGB(110, 210, 255)
restoreBtn.Font = Enum.Font.GothamBold
restoreBtn.TextSize = 12
restoreBtn.AutoButtonColor = false
restoreBtn.Visible = false
restoreBtn.Parent = screenGui
Instance.new("UICorner", restoreBtn).CornerRadius = UDim.new(0, 8)

local restoreStroke = Instance.new("UIStroke")
restoreStroke.Color = Color3.fromRGB(52, 62, 82)
restoreStroke.Thickness = 1.2
restoreStroke.Parent = restoreBtn

-- Panel Utama (Ringkas, Cocok PC / Mobile / Split-Screen)
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 310, 0, 160)
mainFrame.Position = UDim2.new(0.5, -155, 0.5, -80)
mainFrame.BackgroundColor3 = Color3.fromRGB(18, 21, 28)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(52, 62, 82)
mainStroke.Thickness = 1.5
mainStroke.Parent = mainFrame

-- TopBar
local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 34)
topBar.BackgroundColor3 = Color3.fromRGB(25, 30, 40)
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 10)

-- Area Drag Khusus Judul (tidak bentrok dengan tombol Minimize & Close)
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -66, 1, 0)
titleLabel.Position = UDim2.new(0, 0, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "   GAME DUMPER // ALL-IN-ONE"
titleLabel.TextColor3 = Color3.fromRGB(235, 242, 255)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 12
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
titleLabel.Active = true
titleLabel.Parent = topBar

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 26, 0, 22)
minBtn.Position = UDim2.new(1, -60, 0.5, -11)
minBtn.BackgroundColor3 = Color3.fromRGB(40, 48, 64)
minBtn.BorderSizePixel = 0
minBtn.Text = "-"
minBtn.TextColor3 = Color3.fromRGB(220, 230, 245)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 15
minBtn.Parent = topBar
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 26, 0, 22)
closeBtn.Position = UDim2.new(1, -30, 0.5, -11)
closeBtn.BackgroundColor3 = Color3.fromRGB(185, 55, 65)
closeBtn.BorderSizePixel = 0
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.Parent = topBar
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

-- Info Target File
local fileLabel = Instance.new("TextLabel")
fileLabel.Size = UDim2.new(1, -24, 0, 16)
fileLabel.Position = UDim2.new(0, 12, 0, 42)
fileLabel.BackgroundTransparency = 1
fileLabel.Text = "File: Memuat nama game..."
fileLabel.TextColor3 = Color3.fromRGB(125, 195, 255)
fileLabel.Font = Enum.Font.GothamMedium
fileLabel.TextSize = 11
fileLabel.TextXAlignment = Enum.TextXAlignment.Left
fileLabel.TextTruncate = Enum.TextTruncate.AtEnd
fileLabel.Parent = mainFrame

-- Status Proses
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -24, 0, 18)
statusLabel.Position = UDim2.new(0, 12, 0, 62)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Siap dump semua data ke 1 file .txt"
statusLabel.TextColor3 = Color3.fromRGB(165, 180, 205)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 11
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
statusLabel.Parent = mainFrame

-- Progress Bar
local progressTrack = Instance.new("Frame")
progressTrack.Size = UDim2.new(1, -24, 0, 8)
progressTrack.Position = UDim2.new(0, 12, 0, 86)
progressTrack.BackgroundColor3 = Color3.fromRGB(30, 36, 48)
progressTrack.BorderSizePixel = 0
progressTrack.ClipsDescendants = true
progressTrack.Parent = mainFrame
Instance.new("UICorner", progressTrack).CornerRadius = UDim.new(1, 0)

local progressFill = Instance.new("Frame")
progressFill.Size = UDim2.new(0, 0, 1, 0)
progressFill.BackgroundColor3 = Color3.fromRGB(52, 145, 235)
progressFill.BorderSizePixel = 0
progressFill.Parent = progressTrack
Instance.new("UICorner", progressFill).CornerRadius = UDim.new(1, 0)

-- 1 Tombol Utama
local dumpBtn = Instance.new("TextButton")
dumpBtn.Size = UDim2.new(1, -24, 0, 38)
dumpBtn.Position = UDim2.new(0, 12, 0, 108)
dumpBtn.BackgroundColor3 = Color3.fromRGB(35, 150, 95)
dumpBtn.BorderSizePixel = 0
dumpBtn.Text = "Simpan Semua (.TXT)"
dumpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
dumpBtn.Font = Enum.Font.GothamBold
dumpBtn.TextSize = 13
dumpBtn.Parent = mainFrame
Instance.new("UICorner", dumpBtn).CornerRadius = UDim.new(0, 8)

-- Helper Update UI Aman
local function updateUI(text, progress, barColor)
	if isDestroyed then
		return
	end
	if text then
		statusLabel.Text = text
	end
	if progress then
		progressFill.Size = UDim2.new(math.clamp(progress, 0, 1), 0, 1, 0)
	end
	if barColor then
		progressFill.BackgroundColor3 = barColor
	end
end

local function resetButtonState()
	if isDestroyed then
		return
	end
	dumpBtn.BackgroundColor3 = Color3.fromRGB(35, 150, 95)
	dumpBtn.Text = "Simpan Semua (.TXT)"
end

--// ==========================================
--// 6. MESIN DUMP ALL-IN-ONE (1 FILE .TXT)
--// ==========================================
local function executeDumpCore()
	if not writeFileFunc then
		updateUI("Error: Executor tidak mendukung writefile!", 1, Color3.fromRGB(205, 65, 75))
		return
	end

	local startTime = os.clock()
	local gameName, fileName = resolveGameInfo()
	if not isDestroyed then
		fileLabel.Text = "File: " .. fileName
	end

	updateUI("Tahap 1/3: Memindai struktur objek...", 0.05, Color3.fromRGB(52, 145, 235))

	local totalInstances = 0
	local classCounts = {}
	local serviceCounts = {}
	local fullTreeLines = {}
	local remoteList = {}
	local scriptList = {}
	local visitedInstances = {}

	local scanTargets = {
		{ Name = "Workspace", Ref = Workspace },
		{ Name = "ReplicatedStorage", Ref = ReplicatedStorage },
		{ Name = "ReplicatedFirst", Ref = ReplicatedFirst },
		{ Name = "StarterGui", Ref = StarterGui },
		{ Name = "StarterPack", Ref = StarterPack },
		{ Name = "StarterPlayer", Ref = StarterPlayer },
		{ Name = "Lighting", Ref = Lighting },
		{ Name = "SoundService", Ref = SoundService },
		{ Name = "Teams", Ref = Teams },
	}

	local lp = getLocalPlayer()
	if lp then
		local pGui = lp:FindFirstChildOfClass("PlayerGui") or lp:FindFirstChild("PlayerGui")
		if pGui then
			table.insert(scanTargets, { Name = "LocalPlayer.PlayerGui (Live UI)", Ref = pGui })
		end
		local pScripts = lp:FindFirstChild("PlayerScripts")
		if pScripts then
			table.insert(scanTargets, { Name = "LocalPlayer.PlayerScripts (Live Client)", Ref = pScripts })
		end
		local backpack = lp:FindFirstChildOfClass("Backpack") or lp:FindFirstChild("Backpack")
		if backpack then
			table.insert(scanTargets, { Name = "LocalPlayer.Backpack", Ref = backpack })
		end
		if lp.Character then
			table.insert(scanTargets, { Name = "LocalPlayer.Character", Ref = lp.Character })
		end
	end

	local lastYield = os.clock()
	local lastUiUpdate = 0

	local function checkFrameBudget(progressVal, statusText)
		local now = os.clock()
		if now - lastYield >= Config.FrameBudget then
			if statusText and (now - lastUiUpdate >= 0.15) then
				updateUI(statusText, progressVal)
				lastUiUpdate = now
			end
			task.wait()
			lastYield = os.clock()
		end
	end

	local function traverse(inst, depth, rootLabel, isUnderDefault, targetProgress)
		if cancelFlag or isDestroyed or depth > 60 or not inst or inst == screenGui then
			return
		end
		if visitedInstances[inst] then
			return
		end
		visitedInstances[inst] = true

		checkFrameBudget(targetProgress, string.format("Tahap 1/3: Scan %s (%d objek)...", rootLabel, totalInstances))
		if cancelFlag or isDestroyed then
			return
		end

		local instName = safeGetName(inst)
		local className = safeGetClass(inst)

		local underDefault = isUnderDefault or (DEFAULT_ROBLOX_NAMES[instName] == true)
		if underDefault and not Config.IncludeDefaultRoblox then
			if depth <= 2 then
				table.insert(fullTreeLines, string.format("%s├─ %s <%s> [Default Roblox]", indentCache[depth], instName, className))
			end
			return
		end

		totalInstances += 1
		classCounts[className] = (classCounts[className] or 0) + 1
		serviceCounts[rootLabel] = (serviceCounts[rootLabel] or 0) + 1

		local prefix = depth == 0 and "[ROOT] " or "├─ "
		local propStr = ""
		if Config.IncludeProperties then
			local props = extractDetailedProperties(inst, className)
			if #props > 0 then
				propStr = "  -->  " .. table.concat(props, " | ")
			end
		end

		table.insert(fullTreeLines, string.format("%s%s%s <%s>%s", indentCache[depth], prefix, instName, className, propStr))

		if REMOTE_SET[className] then
			table.insert(remoteList, {
				Class = className,
				Path = safeGetPath(inst),
			})
		end

		if SCRIPT_SET[className] then
			table.insert(scriptList, {
				Instance = inst,
				Class = className,
				Name = instName,
				Path = safeGetPath(inst),
			})
		end

		local children = safeGetChildren(inst)
		for i = 1, #children do
			if cancelFlag or isDestroyed then
				return
			end
			traverse(children[i], depth + 1, rootLabel, underDefault, targetProgress)
		end
	end

	-- Eksekusi Tahap 1: Scan Struktur
	local totalTargets = #scanTargets
	for idx, target in ipairs(scanTargets) do
		if cancelFlag or isDestroyed then
			break
		end
		if target.Ref and not visitedInstances[target.Ref] then
			serviceCounts[target.Name] = 0
			table.insert(fullTreeLines, "====================================================================")
			local targetPct = 0.05 + (idx / totalTargets) * 0.25
			traverse(target.Ref, 0, target.Name, false, targetPct)
			table.insert(fullTreeLines, "")
		end
	end

	table.clear(visitedInstances)

	if cancelFlag or isDestroyed then
		table.clear(fullTreeLines)
		updateUI("Dibatalkan saat scanning.", 0, Color3.fromRGB(205, 65, 75))
		return
	end

	local scanElapsed = os.clock() - startTime
	updateUI("Tahap 2/3: Menulis Ringkasan, Remotes & Peta...", 0.35, Color3.fromRGB(52, 145, 235))
	task.wait()

	-- Siapkan Writer 1 File .TXT
	local writer, errMsg = createFileWriter(fileName)
	if not writer then
		table.clear(fullTreeLines)
		updateUI(errMsg or "Gagal menulis file!", 1, Color3.fromRGB(205, 65, 75))
		return
	end

	local timestampOk, timestamp = pcall(os.date, "%Y-%m-%d %H:%M:%S")
	local dateStr = (timestampOk and timestamp) or "-"

	-- BAGIAN 1: RINGKASAN GAME
	writer:writeLine("====================================================================")
	writer:writeLine("  ALL-IN-ONE FULL GAME DUMP (.TXT)")
	writer:writeLine("====================================================================")
	writer:writeLine("Nama Game         : " .. tostring(gameName))
	writer:writeLine("Place ID          : " .. tostring(game.PlaceId))
	writer:writeLine("Game / Universe   : " .. tostring(game.GameId))
	writer:writeLine("Waktu Dump        : " .. tostring(dateStr))
	writer:writeLine(string.format("Pemain Aktif      : %d / %d", #Players:GetPlayers(), Players.MaxPlayers))
	writer:writeLine(string.format("Total Objek       : %d instances", totalInstances))
	writer:writeLine(string.format("Total Script      : %d", #scriptList))
	writer:writeLine(string.format("Total Remotes     : %d", #remoteList))
	writer:writeLine(string.format("Waktu Scan Peta   : %.3f detik", scanElapsed))
	writer:writeLine("Fungsi Decompile  : " .. (decompileFunc and "TERSEDIA" or "TIDAK TERSEDIA"))
	writer:writeLine("")
	writer:writeLine("--- DISTRIBUSI OBJEK PER SERVICE / ROOT ---")
	for _, target in ipairs(scanTargets) do
		writer:writeLine(string.format("• %-38s : %d objek", target.Name, serviceCounts[target.Name] or 0))
	end

	writer:writeLine("")
	writer:writeLine("--- SELURUH CLASS YANG DITEMUKAN ---")
	local sortedClasses = {}
	for cls, cnt in pairs(classCounts) do
		table.insert(sortedClasses, { Class = cls, Count = cnt })
	end
	table.sort(sortedClasses, function(a, b)
		return a.Count > b.Count
	end)
	for i, item in ipairs(sortedClasses) do
		writer:writeLine(string.format("%2d. %-26s : %d", i, item.Class, item.Count))
	end
	writer:writeLine("")

	-- BAGIAN 2: REMOTES & BINDABLES
	writer:writeLine("====================================================================")
	writer:writeLine(string.format("  BAGIAN 2: REMOTES & BINDABLES (%d Total)", #remoteList))
	writer:writeLine("====================================================================")
	table.sort(remoteList, function(a, b)
		return a.Path < b.Path
	end)
	for i, rem in ipairs(remoteList) do
		writer:writeLine(string.format("%d. [%s] %s", i, rem.Class, rem.Path))
	end
	writer:writeLine("")

	-- BAGIAN 3: HIERARKI SEMUA OBJEK & PROPERTIES (STREAMED)
	writer:writeLine("====================================================================")
	writer:writeLine(string.format("  BAGIAN 3: HIERARKI SEMUA OBJEK & PROPERTIES (%d Objek)", totalInstances))
	writer:writeLine("====================================================================")
	local totalTreeLines = #fullTreeLines
	lastYield = os.clock()
	for i = 1, totalTreeLines do
		if cancelFlag or isDestroyed then
			break
		end
		writer:writeLine(fullTreeLines[i])
		if i % 250 == 0 then
			local writePct = 0.35 + (i / math.max(totalTreeLines, 1)) * 0.15
			checkFrameBudget(writePct, string.format("Tahap 2/3: Menulis hierarki (%d/%d)...", i, totalTreeLines))
		end
	end
	table.clear(fullTreeLines)
	writer:flush()

	-- BAGIAN 4: SEMUA SOURCE SCRIPT & MODULE (STREAMED + THROTTLED)
	local totalScripts = #scriptList
	local successScripts = 0
	local processedScripts = 0

	if not cancelFlag and not isDestroyed then
		writer:writeLine("")
		writer:writeLine("====================================================================")
		writer:writeLine(string.format("  BAGIAN 4: SEMUA SCRIPT & MODULE (%d Total)", totalScripts))
		writer:writeLine("====================================================================")
		writer:writeLine("")

		table.sort(scriptList, function(a, b)
			return a.Path < b.Path
		end)

		for i, item in ipairs(scriptList) do
			if cancelFlag or isDestroyed then
				break
			end

			processedScripts = i
			local pct = 0.50 + (i / math.max(totalScripts, 1)) * 0.50
			updateUI(string.format("Tahap 3/3: Script [%d/%d] %s", i, totalScripts, item.Name), pct, Color3.fromRGB(220, 145, 45))

			local okSrc, src, method, didDecompile = extractSingleScriptSource(item.Instance, item.Class)
			if okSrc then
				successScripts += 1
			end

			writer:writeLine("--------------------------------------------------------------------")
			writer:writeLine(string.format("-- [%d/%d] %s", i, totalScripts, item.Path))
			writer:writeLine(string.format("-- Class: %s | Metode: %s", item.Class, method))
			writer:writeLine("--------------------------------------------------------------------")
			writer:writeLine(src)
			writer:writeLine("")
			writer:flush()

			if didDecompile then
				task.wait(Config.DecompileDelay)
			elseif i % 10 == 0 then
				task.wait()
			end
		end
	end

	local totalElapsed = os.clock() - startTime
	writer:writeLine("====================================================================")
	if cancelFlag then
		writer:writeLine(string.format("  DUMP DIBATALKAN PENGGUNA (%d/%d script diproses | %.2f detik)", processedScripts, totalScripts, totalElapsed))
	else
		writer:writeLine(string.format("  DUMP SELESAI 100%% (%d/%d script terekstrak | %.2f detik)", successScripts, totalScripts, totalElapsed))
	end
	writer:writeLine("====================================================================")

	local okClose = writer:close()
	if not okClose then
		updateUI("Error saat menulis ke file!", 1, Color3.fromRGB(205, 65, 75))
	elseif cancelFlag then
		updateUI(string.format("Batal. Tersimpan parsial: %s", fileName), 1, Color3.fromRGB(220, 145, 45))
	else
		updateUI(string.format("Selesai! %d script -> %s", successScripts, fileName), 1, Color3.fromRGB(40, 185, 115))
	end
end

local function startDumpSafe()
	isRunning = true
	cancelFlag = false
	if not isDestroyed then
		dumpBtn.BackgroundColor3 = Color3.fromRGB(185, 55, 65)
		dumpBtn.Text = "Stop / Batalkan"
	end

	task.spawn(function()
		local ok, err = xpcall(executeDumpCore, function(e)
			return tostring(e)
		end)
		isRunning = false
		resetButtonState()
		if not ok and not isDestroyed then
			updateUI("Error: " .. tostring(err), 1, Color3.fromRGB(205, 65, 75))
		end
	end)
end

--// ==========================================
--// 7. KONTROL TOMBOL, MINIMIZE & DRAG CLAMPED
--// ==========================================
table.insert(connections, dumpBtn.MouseButton1Click:Connect(function()
	if isRunning then
		cancelFlag = true
		dumpBtn.Text = "Menghentikan..."
		return
	end
	startDumpSafe()
end))

local function toggleMinimize(minimize)
	if isDestroyed then
		return
	end
	mainFrame.Visible = not minimize
	restoreBtn.Visible = minimize
end

table.insert(connections, minBtn.MouseButton1Click:Connect(function()
	toggleMinimize(true)
end))

table.insert(connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or isDestroyed then
		return
	end
	if input.KeyCode == Enum.KeyCode.K then
		toggleMinimize(mainFrame.Visible)
	end
end))

-- Dragging Universal (PC & Mobile + Clamp agar tidak keluar layar)
local function bindUniversalDrag(handle, targetFrame, onTapCallback)
	local dragging = false
	local dragInput = nil
	local dragStart = nil
	local startAbsPos = nil
	local moved = false

	table.insert(connections, handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragInput = input
			dragStart = input.Position
			startAbsPos = targetFrame.AbsolutePosition
			moved = false
		end
	end))

	table.insert(connections, UserInputService.InputChanged:Connect(function(input)
		if not dragging or not dragInput or isDestroyed then
			return
		end
		local isTracked = (input == dragInput)
			or (dragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
		if isTracked then
			local delta = input.Position - dragStart
			if math.abs(delta.X) > 6 or math.abs(delta.Y) > 6 then
				moved = true
			end

			local newX = startAbsPos.X + delta.X
			local newY = startAbsPos.Y + delta.Y

			local cam = Workspace.CurrentCamera
			if cam then
				local vp = cam.ViewportSize
				local sz = targetFrame.AbsoluteSize
				newX = math.clamp(newX, 0, math.max(0, vp.X - sz.X))
				newY = math.clamp(newY, 0, math.max(0, vp.Y - sz.Y))
			end

			targetFrame.Position = UDim2.fromOffset(newX, newY)
		end
	end))

	table.insert(connections, UserInputService.InputEnded:Connect(function(input)
		if not dragging then
			return
		end
		if input == dragInput or (dragInput and dragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1) then
			dragging = false
			dragInput = nil
			if not moved and onTapCallback then
				onTapCallback()
			end
		end
	end))
end

bindUniversalDrag(titleLabel, mainFrame, nil)
bindUniversalDrag(restoreBtn, restoreBtn, function()
	toggleMinimize(false)
end)

-- Cleanup Total (terpanggil saat klik X atau saat script di-re-execute)
local function destroyAll()
	if isDestroyed then
		return
	end
	isDestroyed = true
	cancelFlag = true
	for _, conn in ipairs(connections) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	table.clear(connections)
	if globalEnv and globalEnv.__SingleTxtDumperCleanup == destroyAll then
		globalEnv.__SingleTxtDumperCleanup = nil
	end
	if screenGui and screenGui.Parent then
		screenGui:Destroy()
	end
end

if globalEnv then
	globalEnv.__SingleTxtDumperCleanup = destroyAll
end

table.insert(connections, closeBtn.MouseButton1Click:Connect(destroyAll))
table.insert(connections, screenGui.Destroying:Connect(destroyAll))

-- Ambil nama game di background agar UI langsung muncul instan tanpa delay
task.spawn(function()
	local _, fName = resolveGameInfo()
	if not isDestroyed then
		fileLabel.Text = "File: " .. fName
	end
end)
