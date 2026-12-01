--// SERIKA ENGINEERING - FULL GAME ARCHITECTURE & CONTENT DUMPER v3.0 (ANTI-CRASH EDITION)
--// Fix Force Close pada Delta Executor (PC & Mobile) & Roblox Studio
--// 1. Zero blind require() loop (penyebab utama native C++ crash)
--// 2. Throttled Batch Decompile + Direct-to-Disk streaming (anti OOM / RAM spike)
--// 3. Individual Script & Module Inspector (klik & baca satuan atau batch aman)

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

local LocalPlayer = Players.LocalPlayer
local connections = {}
local isDestroyed = false
local isBatchRunning = false
local cancelBatchFlag = false

--// ==========================================
--// 1. KONFIGURASI AMAN
--// ==========================================
local Config = {
	IncludeProperties = true,
	IncludeDefaultRoblox = false,
	BatchDelay = 0.12, -- Jeda antar script saat batch decompile agar Delta tidak force close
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

--// ==========================================
--// 2. SAFE API & EXECUTOR WRAPPERS
--// ==========================================
local decompileFunc = nil
pcall(function()
	if type(decompile) == "function" then
		decompileFunc = decompile
	elseif getgenv and type(getgenv().decompile) == "function" then
		decompileFunc = getgenv().decompile
	end
end)

local function safeWriteFile(path, content)
	if not writefile then
		return false
	end
	local ok = pcall(writefile, path, content)
	return ok
end

local function safeMakeFolder(path)
	if not makefolder then
		return false
	end
	local ok = pcall(makefolder, path)
	return ok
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
	if ok then
		return res
	end
	return nil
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
	local clean = tostring(name):gsub('[\\/:*?"<>|%c]', "_")
	if #clean == 0 then
		clean = "Unnamed"
	end
	if #clean > 65 then
		clean = string.sub(clean, 1, 65)
	end
	return clean
end

local function formatValue(val)
	local t = typeof(val)
	if t == "string" then
		local escaped = val:gsub("\n", "\\n"):gsub("\r", "")
		if #escaped > 180 then
			escaped = string.sub(escaped, 1, 180) .. "...(" .. #val .. " chars)"
		end
		return string.format("%q", escaped)
	elseif t == "number" then
		if val % 1 == 0 then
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

local function serializeLuaValue(val, depth, visited)
	depth = depth or 0
	visited = visited or {}
	local t = typeof(val)

	if t == "table" then
		if visited[val] then
			return "{ --[[Cyclic Reference]] }"
		end
		if depth > 6 then
			return "{ --[[Max Depth 6]] }"
		end
		visited[val] = true

		local lines = { "{" }
		local indent = string.rep("  ", depth + 1)
		local closeIndent = string.rep("  ", depth)
		local keys = {}
		for k in pairs(val) do
			table.insert(keys, k)
		end
		table.sort(keys, function(a, b)
			return tostring(a) < tostring(b)
		end)

		local count = 0
		for _, k in ipairs(keys) do
			count += 1
			if count > 250 then
				table.insert(lines, indent .. string.format("-- ... (%d item lainnya)", #keys - 250))
				break
			end
			local keyStr
			if type(k) == "string" and k:match("^[%a_][%w_]*$") then
				keyStr = k
			else
				keyStr = "[" .. formatValue(k) .. "]"
			end
			local vStr = serializeLuaValue(val[k], depth + 1, visited)
			table.insert(lines, string.format("%s%s = %s,", indent, keyStr, vStr))
		end

		visited[val] = nil
		if #lines == 1 then
			return "{}"
		end
		table.insert(lines, closeIndent .. "}")
		return table.concat(lines, "\n")
	elseif t == "string" then
		return string.format("%q", val)
	elseif t == "function" then
		local infoOk, name = pcall(function()
			return debug.info(val, "n")
		end)
		if infoOk and name and name ~= "" then
			return "function " .. tostring(name) .. "()"
		end
		return "function()"
	else
		return formatValue(val)
	end
end

local function extractSingleScriptSource(inst)
	if not inst or not inst.Parent then
		return false, "-- [Objek script sudah dihapus/nil]", "Invalid"
	end

	-- 1. Coba Studio .Source dulu
	local okSrc, src = pcall(function()
		return inst.Source
	end)
	if okSrc and type(src) == "string" and #src > 0 then
		return true, src, "Studio.Source"
	end

	-- 2. Coba decompile() executor
	if decompileFunc then
		local okDec, decSrc = pcall(decompileFunc, inst)
		if okDec and type(decSrc) == "string" and #decSrc > 0 then
			return true, decSrc, "Executor.Decompile"
		else
			return false, "-- [Decompile gagal/kosong: " .. tostring(decSrc) .. "]", "Failed"
		end
	end

	return false, "-- [Tidak ada akses .Source maupun decompile()]", "Unavailable"
end

local function extractDetailedProperties(inst, className)
	local details = {}

	if inst:IsA("ValueBase") then
		local v = safeProp(inst, "Value")
		if v ~= nil then
			table.insert(details, "Value=" .. formatValue(v))
		end
	end

	if className == "Sound" then
		table.insert(details, "SoundId=" .. tostring(safeProp(inst, "SoundId")))
		table.insert(details, "Volume=" .. formatValue(safeProp(inst, "Volume")))
		table.insert(details, "Looped=" .. tostring(safeProp(inst, "Looped")))
	elseif className == "MeshPart" then
		table.insert(details, "MeshId=" .. tostring(safeProp(inst, "MeshId")))
		table.insert(details, "TextureID=" .. tostring(safeProp(inst, "TextureID")))
		table.insert(details, "Size=" .. formatValue(safeProp(inst, "Size")))
	elseif inst:IsA("BasePart") then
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
		if txt and txt ~= "" then
			table.insert(details, "Text=" .. formatValue(txt))
		end
	elseif className == "ImageLabel" or className == "ImageButton" then
		local img = safeProp(inst, "Image")
		if img and img ~= "" then
			table.insert(details, "Image=" .. tostring(img))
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

--// ==========================================
--// 3. FAST STRUCTURE SCANNER (0.01s ANTI-CRASH)
--// ==========================================
local cachedReports = {
	Summary = "",
	Hierarchy = "",
	Remotes = "",
}
local discoveredScripts = {}

local function scanStructureOnly()
	local startTime = os.clock()
	local totalInstances = 0
	local classCounts = {}
	local serviceCounts = {}

	local fullTreeLines = {}
	local remoteList = {}
	local scriptList = {}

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

	if LocalPlayer then
		local pGui = LocalPlayer:FindFirstChild("PlayerGui")
		if pGui then
			table.insert(scanTargets, { Name = "LocalPlayer.PlayerGui (Live UI)", Ref = pGui })
		end
		local pScripts = LocalPlayer:FindFirstChild("PlayerScripts")
		if pScripts then
			table.insert(scanTargets, { Name = "LocalPlayer.PlayerScripts (Live Client)", Ref = pScripts })
		end
		local backpack = LocalPlayer:FindFirstChild("Backpack")
		if backpack then
			table.insert(scanTargets, { Name = "LocalPlayer.Backpack", Ref = backpack })
		end
		if LocalPlayer.Character then
			table.insert(scanTargets, { Name = "LocalPlayer.Character", Ref = LocalPlayer.Character })
		end
	end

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

	local function traverse(inst, depth, rootLabel, isUnderDefault)
		if depth > 60 then
			return
		end

		local instName = safeGetName(inst)
		local className = safeGetClass(inst)

		local underDefault = isUnderDefault or (DEFAULT_ROBLOX_NAMES[instName] == true)
		if underDefault and not Config.IncludeDefaultRoblox then
			if depth <= 2 then
				local indent = string.rep("  ", depth)
				table.insert(fullTreeLines, string.format("%s├─ %s <%s> [Default Roblox]", indent, instName, className))
			end
			return
		end

		totalInstances += 1
		classCounts[className] = (classCounts[className] or 0) + 1
		serviceCounts[rootLabel] = (serviceCounts[rootLabel] or 0) + 1

		local path = safeGetPath(inst)
		local indent = string.rep("  ", depth)
		local prefix = depth == 0 and "[ROOT] " or "├─ "

		local propStr = ""
		if Config.IncludeProperties then
			local props = extractDetailedProperties(inst, className)
			if #props > 0 then
				propStr = "  -->  " .. table.concat(props, " | ")
			end
		end

		table.insert(fullTreeLines, string.format("%s%s%s <%s>%s", indent, prefix, instName, className, propStr))

		if REMOTE_SET[className] then
			table.insert(remoteList, {
				Class = className,
				Path = path,
			})
		end

		if SCRIPT_SET[className] then
			table.insert(scriptList, {
				Instance = inst,
				Class = className,
				Name = instName,
				Path = path,
			})
		end

		local children = safeGetChildren(inst)
		for i = 1, #children do
			traverse(children[i], depth + 1, rootLabel, underDefault)
		end
	end

	for _, target in ipairs(scanTargets) do
		if target.Ref then
			serviceCounts[target.Name] = 0
			table.insert(fullTreeLines, "====================================================================")
			traverse(target.Ref, 0, target.Name, false)
			table.insert(fullTreeLines, "")
		end
	end

	local elapsed = os.clock() - startTime

	local summaryLines = {
		"====================================================================",
		"  LAPORAN ARSITEKTUR GAME ROBLOX (v3.0 ANTI-CRASH EDITION)",
		"====================================================================",
		string.format("Place ID          : %s", tostring(game.PlaceId)),
		string.format("Game / Universe   : %s", tostring(game.GameId)),
		string.format("Pemain Aktif      : %d / %d", #Players:GetPlayers(), Players.MaxPlayers),
		string.format("Total Objek       : %d instances (Semua Kedalaman)", totalInstances),
		string.format("Total Script      : %d (Klik Tab '3. Scripts & Modules' untuk baca isinya)", #scriptList),
		string.format("Total Remotes     : %d", #remoteList),
		string.format("Waktu Scan Peta   : %.3f detik (100%% Aman Tanpa Freeze)", elapsed),
		string.format("Fungsi Decompile  : %s", decompileFunc and "TERSEDIA" or "TIDAK TERSEDIA (Gunakan Studio)"),
		"",
		"--- DISTRIBUSI OBJEK PER SERVICE / ROOT ---",
	}

	for _, target in ipairs(scanTargets) do
		table.insert(summaryLines, string.format("• %-38s : %d objek", target.Name, serviceCounts[target.Name] or 0))
	end

	table.insert(summaryLines, "")
	table.insert(summaryLines, "--- SELURUH CLASS YANG DITEMUKAN ---")
	local sortedClasses = {}
	for cls, cnt in pairs(classCounts) do
		table.insert(sortedClasses, { Class = cls, Count = cnt })
	end
	table.sort(sortedClasses, function(a, b)
		return a.Count > b.Count
	end)
	for i, item in ipairs(sortedClasses) do
		table.insert(summaryLines, string.format("%2d. %-26s : %d", i, item.Class, item.Count))
	end

	local remoteLines = {
		"====================================================================",
		string.format("  DAFTAR LENGKAP REMOTES & BINDABLES (%d Total)", #remoteList),
		"====================================================================",
		"",
	}
	table.sort(remoteList, function(a, b)
		return a.Path < b.Path
	end)
	for i, rem in ipairs(remoteList) do
		table.insert(remoteLines, string.format("%d. [%s] %s", i, rem.Class, rem.Path))
	end

	cachedReports.Summary = table.concat(summaryLines, "\n")
	cachedReports.Hierarchy = table.concat(fullTreeLines, "\n")
	cachedReports.Remotes = table.concat(remoteLines, "\n")
	discoveredScripts = scriptList
end

--// ==========================================
--// 4. PEMBUATAN ANTARMUKA PENGGUNA (UI)
--// ==========================================
local function getSafeGuiParent()
	local okHui, hui = pcall(function()
		return gethui and gethui()
	end)
	if okHui and hui then
		return hui
	end
	local okCore, core = pcall(function()
		local cg = game:GetService("CoreGui")
		local test = Instance.new("Folder")
		test.Parent = cg
		test:Destroy()
		return cg
	end)
	if okCore and core then
		return core
	end
	if LocalPlayer then
		return LocalPlayer:WaitForChild("PlayerGui")
	end
	return StarterGui
end

local guiParent = getSafeGuiParent()
local oldGui = guiParent:FindFirstChild("SerikaDumperV3UI")
if oldGui then
	oldGui:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SerikaDumperV3UI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = guiParent

local restoreBtn = Instance.new("TextButton")
restoreBtn.Size = UDim2.new(0, 155, 0, 34)
restoreBtn.Position = UDim2.new(0, 16, 0.5, -17)
restoreBtn.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
restoreBtn.BorderSizePixel = 0
restoreBtn.Text = "Buka Analyzer [K]"
restoreBtn.TextColor3 = Color3.fromRGB(110, 210, 255)
restoreBtn.Font = Enum.Font.GothamBold
restoreBtn.TextSize = 12
restoreBtn.Visible = false
restoreBtn.Parent = screenGui
Instance.new("UICorner", restoreBtn).CornerRadius = UDim.new(0, 8)

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 680, 0, 470)
mainFrame.Position = UDim2.new(0.5, -340, 0.5, -235)
mainFrame.BackgroundColor3 = Color3.fromRGB(18, 21, 28)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)

local ms = Instance.new("UIStroke")
ms.Color = Color3.fromRGB(52, 62, 82)
ms.Thickness = 1.5
ms.Parent = mainFrame

-- TopBar
local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 38)
topBar.BackgroundColor3 = Color3.fromRGB(25, 30, 40)
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 10)

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -110, 1, 0)
titleLabel.Position = UDim2.new(0, 14, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "GAME ANALYZER & SCRIPT INSPECTOR v3.0 // ANTI-CRASH"
titleLabel.TextColor3 = Color3.fromRGB(235, 242, 255)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 13
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = topBar

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 30, 0, 26)
minBtn.Position = UDim2.new(1, -68, 0.5, -13)
minBtn.BackgroundColor3 = Color3.fromRGB(40, 48, 64)
minBtn.BorderSizePixel = 0
minBtn.Text = "-"
minBtn.TextColor3 = Color3.fromRGB(220, 230, 245)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 16
minBtn.Parent = topBar
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 26)
closeBtn.Position = UDim2.new(1, -34, 0.5, -13)
closeBtn.BackgroundColor3 = Color3.fromRGB(185, 55, 65)
closeBtn.BorderSizePixel = 0
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.Parent = topBar
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

-- Tab Bar (4 Tab Utama)
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -20, 0, 32)
tabBar.Position = UDim2.new(0, 10, 0, 44)
tabBar.BackgroundTransparency = 1
tabBar.Parent = mainFrame

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 6)
tabLayout.Parent = tabBar

local activeTabKey = "Summary"
local tabButtons = {}
local TABS = {
	{ Key = "Summary", Label = "1. Ringkasan" },
	{ Key = "Hierarchy", Label = "2. Semua Objek" },
	{ Key = "Scripts", Label = "3. Scripts & Modules" },
	{ Key = "Remotes", Label = "4. Remotes" },
}

-- Toolbar: Search + Action Buttons
local toolBar = Instance.new("Frame")
toolBar.Size = UDim2.new(1, -20, 0, 32)
toolBar.Position = UDim2.new(0, 10, 0, 82)
toolBar.BackgroundTransparency = 1
toolBar.Parent = mainFrame

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -230, 1, 0)
searchBox.BackgroundColor3 = Color3.fromRGB(26, 31, 42)
searchBox.BorderSizePixel = 0
searchBox.PlaceholderText = "Filter kata kunci (nama script, objek, remote)..."
searchBox.PlaceholderColor3 = Color3.fromRGB(120, 132, 155)
searchBox.Text = ""
searchBox.TextColor3 = Color3.fromRGB(235, 240, 250)
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 12
searchBox.TextXAlignment = Enum.TextXAlignment.Left
searchBox.ClearTextOnFocus = false
searchBox.Parent = toolBar
Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 6)

local sp = Instance.new("UIPadding")
sp.PaddingLeft = UDim.new(0, 10)
sp.Parent = searchBox

local scanBtn = Instance.new("TextButton")
scanBtn.Size = UDim2.new(0, 96, 1, 0)
scanBtn.Position = UDim2.new(1, -222, 0, 0)
scanBtn.BackgroundColor3 = Color3.fromRGB(42, 115, 195)
scanBtn.BorderSizePixel = 0
scanBtn.Text = "Scan Ulang"
scanBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
scanBtn.Font = Enum.Font.GothamBold
scanBtn.TextSize = 12
scanBtn.Parent = toolBar
Instance.new("UICorner", scanBtn).CornerRadius = UDim.new(0, 6)

local exportBtn = Instance.new("TextButton")
exportBtn.Size = UDim2.new(0, 120, 1, 0)
exportBtn.Position = UDim2.new(1, -120, 0, 0)
exportBtn.BackgroundColor3 = Color3.fromRGB(35, 150, 95)
exportBtn.BorderSizePixel = 0
exportBtn.Text = "Simpan Peta"
exportBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
exportBtn.Font = Enum.Font.GothamBold
exportBtn.TextSize = 12
exportBtn.Parent = toolBar
Instance.new("UICorner", exportBtn).CornerRadius = UDim.new(0, 6)

-- Container 1: Text Output (Untuk Tab Summary, Hierarchy, Remotes)
local textOutputContainer = Instance.new("Frame")
textOutputContainer.Size = UDim2.new(1, -20, 1, -154)
textOutputContainer.Position = UDim2.new(0, 10, 0, 120)
textOutputContainer.BackgroundColor3 = Color3.fromRGB(13, 15, 20)
textOutputContainer.BorderSizePixel = 0
textOutputContainer.Parent = mainFrame
Instance.new("UICorner", textOutputContainer).CornerRadius = UDim.new(0, 8)

local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(1, -8, 1, -8)
scrollFrame.Position = UDim2.new(0, 4, 0, 4)
scrollFrame.BackgroundTransparency = 1
scrollFrame.BorderSizePixel = 0
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
scrollFrame.ScrollBarThickness = 6
scrollFrame.ScrollBarImageColor3 = Color3.fromRGB(80, 120, 180)
scrollFrame.Parent = textOutputContainer

local reportBox = Instance.new("TextBox")
reportBox.Size = UDim2.new(1, -10, 0, 0)
reportBox.AutomaticSize = Enum.AutomaticSize.Y
reportBox.BackgroundTransparency = 1
reportBox.Text = ""
reportBox.TextColor3 = Color3.fromRGB(215, 225, 240)
reportBox.Font = Enum.Font.Code
reportBox.TextSize = 12
reportBox.TextXAlignment = Enum.TextXAlignment.Left
reportBox.TextYAlignment = Enum.TextYAlignment.Top
reportBox.MultiLine = true
reportBox.TextWrapped = true
reportBox.ClearTextOnFocus = false
reportBox.TextEditable = true
reportBox.Parent = scrollFrame

local bp = Instance.new("UIPadding")
bp.PaddingTop = UDim.new(0, 6)
bp.PaddingBottom = UDim.new(0, 6)
bp.PaddingLeft = UDim.new(0, 6)
bp.PaddingRight = UDim.new(0, 6)
bp.Parent = reportBox

-- Container 2: Interactive Script & Module Inspector (Khusus Tab 3)
local scriptBrowserContainer = Instance.new("Frame")
scriptBrowserContainer.Size = UDim2.new(1, -20, 1, -154)
scriptBrowserContainer.Position = UDim2.new(0, 10, 0, 120)
scriptBrowserContainer.BackgroundTransparency = 1
scriptBrowserContainer.Visible = false
scriptBrowserContainer.Parent = mainFrame

-- Panel Kiri: Daftar Script & Tombol Batch Aman
local leftPanel = Instance.new("Frame")
leftPanel.Size = UDim2.new(0.42, -4, 1, 0)
leftPanel.BackgroundColor3 = Color3.fromRGB(13, 15, 20)
leftPanel.BorderSizePixel = 0
leftPanel.Parent = scriptBrowserContainer
Instance.new("UICorner", leftPanel).CornerRadius = UDim.new(0, 8)

local batchDumpBtn = Instance.new("TextButton")
batchDumpBtn.Size = UDim2.new(1, -12, 0, 28)
batchDumpBtn.Position = UDim2.new(0, 6, 0, 6)
batchDumpBtn.BackgroundColor3 = Color3.fromRGB(180, 105, 30)
batchDumpBtn.BorderSizePixel = 0
batchDumpBtn.Text = "Dump Semua Script ke File (Aman)"
batchDumpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
batchDumpBtn.Font = Enum.Font.GothamBold
batchDumpBtn.TextSize = 11
batchDumpBtn.Parent = leftPanel
Instance.new("UICorner", batchDumpBtn).CornerRadius = UDim.new(0, 6)

local scriptListScroll = Instance.new("ScrollingFrame")
scriptListScroll.Size = UDim2.new(1, -8, 1, -44)
scriptListScroll.Position = UDim2.new(0, 4, 0, 40)
scriptListScroll.BackgroundTransparency = 1
scriptListScroll.BorderSizePixel = 0
scriptListScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scriptListScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scriptListScroll.ScrollBarThickness = 5
scriptListScroll.ScrollBarImageColor3 = Color3.fromRGB(80, 120, 180)
scriptListScroll.Parent = leftPanel

local scriptListLayout = Instance.new("UIListLayout")
scriptListLayout.Padding = UDim.new(0, 4)
scriptListLayout.Parent = scriptListScroll

-- Panel Kanan: Viewer Source Code & Require Table Satuan
local rightPanel = Instance.new("Frame")
rightPanel.Size = UDim2.new(0.58, -4, 1, 0)
rightPanel.Position = UDim2.new(0.42, 4, 0, 0)
rightPanel.BackgroundColor3 = Color3.fromRGB(13, 15, 20)
rightPanel.BorderSizePixel = 0
rightPanel.Parent = scriptBrowserContainer
Instance.new("UICorner", rightPanel).CornerRadius = UDim.new(0, 8)

local selectedHeader = Instance.new("TextLabel")
selectedHeader.Size = UDim2.new(1, -175, 0, 28)
selectedHeader.Position = UDim2.new(0, 8, 0, 6)
selectedHeader.BackgroundTransparency = 1
selectedHeader.Text = "Pilih script di kiri..."
selectedHeader.TextColor3 = Color3.fromRGB(145, 205, 255)
selectedHeader.Font = Enum.Font.GothamBold
selectedHeader.TextSize = 11
selectedHeader.TextXAlignment = Enum.TextXAlignment.Left
selectedHeader.TextTruncate = Enum.TextTruncate.AtEnd
selectedHeader.Parent = rightPanel

local requireOneBtn = Instance.new("TextButton")
requireOneBtn.Size = UDim2.new(0, 82, 0, 26)
requireOneBtn.Position = UDim2.new(1, -168, 0, 7)
requireOneBtn.BackgroundColor3 = Color3.fromRGB(70, 90, 165)
requireOneBtn.BorderSizePixel = 0
requireOneBtn.Text = "Baca Tabel"
requireOneBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
requireOneBtn.Font = Enum.Font.GothamBold
requireOneBtn.TextSize = 10
requireOneBtn.Visible = false
requireOneBtn.Parent = rightPanel
Instance.new("UICorner", requireOneBtn).CornerRadius = UDim.new(0, 5)

local saveOneBtn = Instance.new("TextButton")
saveOneBtn.Size = UDim2.new(0, 76, 0, 26)
saveOneBtn.Position = UDim2.new(1, -82, 0, 7)
saveOneBtn.BackgroundColor3 = Color3.fromRGB(35, 145, 95)
saveOneBtn.BorderSizePixel = 0
saveOneBtn.Text = "Simpan .LUA"
saveOneBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
saveOneBtn.Font = Enum.Font.GothamBold
saveOneBtn.TextSize = 10
saveOneBtn.Parent = rightPanel
Instance.new("UICorner", saveOneBtn).CornerRadius = UDim.new(0, 5)

local codeScroll = Instance.new("ScrollingFrame")
codeScroll.Size = UDim2.new(1, -8, 1, -44)
codeScroll.Position = UDim2.new(0, 4, 0, 40)
codeScroll.BackgroundTransparency = 1
codeScroll.BorderSizePixel = 0
codeScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
codeScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
codeScroll.ScrollBarThickness = 5
codeScroll.ScrollBarImageColor3 = Color3.fromRGB(80, 120, 180)
codeScroll.Parent = rightPanel

local codeBox = Instance.new("TextBox")
codeBox.Size = UDim2.new(1, -10, 0, 0)
codeBox.AutomaticSize = Enum.AutomaticSize.Y
codeBox.BackgroundTransparency = 1
codeBox.Text = "-- Klik salah satu LocalScript / ModuleScript di daftar kiri untuk membaca source code-nya secara aman tanpa membuat client crash."
codeBox.TextColor3 = Color3.fromRGB(215, 230, 245)
codeBox.Font = Enum.Font.Code
codeBox.TextSize = 12
codeBox.TextXAlignment = Enum.TextXAlignment.Left
codeBox.TextYAlignment = Enum.TextYAlignment.Top
codeBox.MultiLine = true
codeBox.TextWrapped = true
codeBox.ClearTextOnFocus = false
codeBox.TextEditable = true
codeBox.Parent = codeScroll

-- Bottom Bar: Status + Pagination
local bottomBar = Instance.new("Frame")
bottomBar.Size = UDim2.new(1, -20, 0, 24)
bottomBar.Position = UDim2.new(0, 10, 1, -28)
bottomBar.BackgroundTransparency = 1
bottomBar.Parent = mainFrame

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -185, 1, 0)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Siap."
statusLabel.TextColor3 = Color3.fromRGB(140, 160, 190)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 11
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
statusLabel.Parent = bottomBar

local prevBtn = Instance.new("TextButton")
prevBtn.Size = UDim2.new(0, 52, 1, 0)
prevBtn.Position = UDim2.new(1, -180, 0, 0)
prevBtn.BackgroundColor3 = Color3.fromRGB(32, 38, 52)
prevBtn.BorderSizePixel = 0
prevBtn.Text = "< Prev"
prevBtn.TextColor3 = Color3.fromRGB(220, 230, 245)
prevBtn.Font = Enum.Font.GothamBold
prevBtn.TextSize = 11
prevBtn.Parent = bottomBar
Instance.new("UICorner", prevBtn).CornerRadius = UDim.new(0, 5)

local pageLabel = Instance.new("TextLabel")
pageLabel.Size = UDim2.new(0, 70, 1, 0)
pageLabel.Position = UDim2.new(1, -125, 0, 0)
pageLabel.BackgroundTransparency = 1
pageLabel.Text = "Hal 1/1"
pageLabel.TextColor3 = Color3.fromRGB(190, 205, 225)
pageLabel.Font = Enum.Font.GothamBold
pageLabel.TextSize = 11
pageLabel.Parent = bottomBar

local nextBtn = Instance.new("TextButton")
nextBtn.Size = UDim2.new(0, 52, 1, 0)
nextBtn.Position = UDim2.new(1, -52, 0, 0)
nextBtn.BackgroundColor3 = Color3.fromRGB(32, 38, 52)
nextBtn.BorderSizePixel = 0
nextBtn.Text = "Next >"
nextBtn.TextColor3 = Color3.fromRGB(220, 230, 245)
nextBtn.Font = Enum.Font.GothamBold
nextBtn.TextSize = 11
nextBtn.Parent = bottomBar
Instance.new("UICorner", nextBtn).CornerRadius = UDim.new(0, 5)

--// ==========================================
--// 5. LOGIKA NAVIGASI, INSPECTOR & BATCH AMAN
--// ==========================================
local currentPages = { "" }
local currentPageIdx = 1
local currentDisplayText = ""
local isProgrammaticUpdate = false
local PAGE_CHAR_SIZE = 13000

local selectedScriptItem = nil
local currentCodeText = ""
local isCodeProgrammatic = false

local function setCodeDisplay(txt)
	currentCodeText = txt
	isCodeProgrammatic = true
	codeBox.Text = txt
	isCodeProgrammatic = false
	codeScroll.CanvasPosition = Vector2.new(0, 0)
end

table.insert(connections, codeBox:GetPropertyChangedSignal("Text"):Connect(function()
	if isCodeProgrammatic then
		return
	end
	if codeBox.Text ~= currentCodeText then
		isCodeProgrammatic = true
		codeBox.Text = currentCodeText
		isCodeProgrammatic = false
	end
end))

local function renderCurrentPage()
	local total = #currentPages
	if currentPageIdx < 1 then
		currentPageIdx = 1
	end
	if currentPageIdx > total then
		currentPageIdx = total
	end

	pageLabel.Text = string.format("Hal %d/%d", currentPageIdx, total)
	local textToShow = currentPages[currentPageIdx] or ""

	currentDisplayText = textToShow
	isProgrammaticUpdate = true
	reportBox.Text = textToShow
	isProgrammaticUpdate = false
	scrollFrame.CanvasPosition = Vector2.new(0, 0)
end

local function setReportWithPagination(rawText)
	local query = string.lower(searchBox.Text or "")
	local processed = rawText

	if query ~= "" then
		local matched = {}
		for line in string.gmatch(rawText, "([^\n]+)") do
			if string.find(string.lower(line), query, 1, true) then
				table.insert(matched, line)
			end
		end
		if #matched == 0 then
			processed = string.format("[Filter: '%s'] Tidak ada hasil pada tab ini.", searchBox.Text)
		else
			processed = string.format("[Filter: '%s' | %d baris cocok]\n\n%s", searchBox.Text, #matched, table.concat(matched, "\n"))
		end
	end

	local pages = {}
	local len = #processed
	if len == 0 then
		pages = { "(Kosong)" }
	else
		local pos = 1
		while pos <= len do
			local endPos = math.min(pos + PAGE_CHAR_SIZE - 1, len)
			if endPos < len then
				local lastNewline = processed:sub(pos, endPos):match(".*()\n")
				if lastNewline and lastNewline > 2000 then
					endPos = pos + lastNewline - 1
				end
			end
			table.insert(pages, processed:sub(pos, endPos))
			pos = endPos + 1
		end
	end

	currentPages = pages
	currentPageIdx = 1
	renderCurrentPage()
end

table.insert(connections, reportBox:GetPropertyChangedSignal("Text"):Connect(function()
	if isProgrammaticUpdate then
		return
	end
	if reportBox.Text ~= currentDisplayText then
		isProgrammaticUpdate = true
		reportBox.Text = currentDisplayText
		isProgrammaticUpdate = false
	end
end))

table.insert(connections, prevBtn.MouseButton1Click:Connect(function()
	if currentPageIdx > 1 then
		currentPageIdx -= 1
		renderCurrentPage()
	end
end))

table.insert(connections, nextBtn.MouseButton1Click:Connect(function()
	if currentPageIdx < #currentPages then
		currentPageIdx += 1
		renderCurrentPage()
	end
end))

-- Bangun Daftar Script di Tab 3
local function populateScriptBrowser()
	for _, child in ipairs(scriptListScroll:GetChildren()) do
		if child:IsA("TextButton") or child:IsA("TextLabel") then
			child:Destroy()
		end
	end

	local query = string.lower(searchBox.Text or "")
	local shownCount = 0

	for idx, item in ipairs(discoveredScripts) do
		if query == "" or string.find(string.lower(item.Path), query, 1, true) or string.find(string.lower(item.Class), query, 1, true) then
			shownCount += 1
			if shownCount > 350 then
				local warnLbl = Instance.new("TextLabel")
				warnLbl.Size = UDim2.new(1, -6, 0, 26)
				warnLbl.BackgroundTransparency = 1
				warnLbl.Text = "... Gunakan kotak Filter di atas untuk menyaring script lainnya ..."
				warnLbl.TextColor3 = Color3.fromRGB(220, 175, 80)
				warnLbl.Font = Enum.Font.Gotham
				warnLbl.TextSize = 10
				warnLbl.Parent = scriptListScroll
				break
			end

			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(1, -6, 0, 34)
			btn.BackgroundColor3 = Color3.fromRGB(24, 29, 40)
			btn.BorderSizePixel = 0
			btn.TextXAlignment = Enum.TextXAlignment.Left
			btn.Font = Enum.Font.Gotham
			btn.TextSize = 11
			btn.TextTruncate = Enum.TextTruncate.AtEnd

			local tag = item.Class == "ModuleScript" and "[MOD]" or (item.Class == "LocalScript" and "[LOC]" or "[SRV]")
			btn.TextColor3 = item.Class == "ModuleScript" and Color3.fromRGB(130, 210, 255) or Color3.fromRGB(150, 240, 175)
			btn.Text = string.format(" %s %s", tag, item.Name)
			btn.Parent = scriptListScroll
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)

			btn.MouseButton1Click:Connect(function()
				selectedScriptItem = item
				selectedHeader.Text = item.Name .. " (" .. item.Class .. ")"
				requireOneBtn.Visible = (item.Class == "ModuleScript")
				statusLabel.Text = "Membaca source: " .. item.Path
				setCodeDisplay("-- Memuat source code dari " .. item.Path .. " ...")
				task.wait()

				local _, src, method = extractSingleScriptSource(item.Instance)
				local header = string.format("-- Path: %s\n-- Class: %s | Metode: %s\n\n", item.Path, item.Class, method)
				setCodeDisplay(header .. src)
				statusLabel.Text = "Selesai membaca: " .. item.Path
			end)
		end
	end
end

-- Tombol "Baca Tabel" khusus 1 ModuleScript yang sedang dipilih (Aman dari crash!)
table.insert(connections, requireOneBtn.MouseButton1Click:Connect(function()
	if not selectedScriptItem or selectedScriptItem.Class ~= "ModuleScript" then
		return
	end
	statusLabel.Text = "Menjalankan require() pada: " .. selectedScriptItem.Name .. " ..."
	task.wait()

	local ok, result = pcall(require, selectedScriptItem.Instance)
	if ok then
		local serialized = serializeLuaValue(result, 0, {})
		local header = string.format("-- ISI DATA RETURN DARI MODULE: %s\n-- Tipe: %s\n\n", selectedScriptItem.Path, typeof(result))
		setCodeDisplay(header .. serialized)
		statusLabel.Text = "Berhasil membaca tabel ModuleScript: " .. selectedScriptItem.Name
	else
		setCodeDisplay("-- Gagal require module ini:\n-- " .. tostring(result))
		statusLabel.Text = "Module mengembalikan error saat di-require."
	end
end))

-- Tombol "Simpan .LUA" untuk 1 script yang sedang dibuka
table.insert(connections, saveOneBtn.MouseButton1Click:Connect(function()
	if not selectedScriptItem then
		statusLabel.Text = "Pilih salah satu script di sebelah kiri terlebih dahulu."
		return
	end
	if not writefile then
		statusLabel.Text = "Mode Studio: Klik area kode lalu tekan Ctrl+A & Ctrl+C untuk menyalin."
		return
	end

	local folderName = "FullGameDump_" .. tostring(game.PlaceId)
	safeMakeFolder(folderName)
	local fileName = string.format("%s/%s_%s.lua", folderName, selectedScriptItem.Class, sanitizeFileName(selectedScriptItem.Name))
	if safeWriteFile(fileName, currentCodeText) then
		statusLabel.Text = "Tersimpan: workspace/" .. fileName
	else
		statusLabel.Text = "Gagal menulis file ke executor."
	end
end))

-- Tombol "Dump Semua Script ke File (Aman)" dengan Throttling Anti-Crash
table.insert(connections, batchDumpBtn.MouseButton1Click:Connect(function()
	if isBatchRunning then
		cancelBatchFlag = true
		batchDumpBtn.Text = "Membatalkan..."
		return
	end

	if not writefile then
		statusLabel.Text = "Fungsi writefile tidak tersedia di Roblox Studio."
		return
	end

	isBatchRunning = true
	cancelBatchFlag = false
	batchDumpBtn.BackgroundColor3 = Color3.fromRGB(185, 55, 65)
	batchDumpBtn.Text = "Stop Dump (" .. #discoveredScripts .. ")"

	task.spawn(function()
		local baseFolder = "FullGameDump_" .. tostring(game.PlaceId)
		local scriptsFolder = baseFolder .. "/Scripts"
		safeMakeFolder(baseFolder)
		safeMakeFolder(scriptsFolder)

		local total = #discoveredScripts
		local saved = 0

		for i, item in ipairs(discoveredScripts) do
			if cancelBatchFlag or isDestroyed then
				break
			end

			statusLabel.Text = string.format("Decompile aman [%d/%d]: %s", i, total, item.Name)
			local okSrc, src, method = extractSingleScriptSource(item.Instance)
			local fileContent = string.format("-- Path: %s\n-- Class: %s | Metode: %s\n\n%s", item.Path, item.Class, method, src)
			local fileName = string.format("%s/%03d_%s_%s.lua", scriptsFolder, i, item.Class, sanitizeFileName(item.Name))

			if safeWriteFile(fileName, fileContent) and okSrc then
				saved += 1
			end

			-- Jeda wajib agar memori C++ / Decompiler Delta tidak meluap (Anti Force Close)
			task.wait(Config.BatchDelay)
		end

		isBatchRunning = false
		batchDumpBtn.BackgroundColor3 = Color3.fromRGB(180, 105, 30)
		batchDumpBtn.Text = "Dump Semua Script ke File (Aman)"
		if cancelBatchFlag then
			statusLabel.Text = string.format("Dibatalkan. %d script sudah tersimpan di workspace/%s", saved, scriptsFolder)
		else
			statusLabel.Text = string.format("Selesai 100%%! %d/%d script tersimpan di workspace/%s", saved, total, scriptsFolder)
		end
	end)
end))

local function updateTabVisuals()
	for key, btn in pairs(tabButtons) do
		if key == activeTabKey then
			btn.BackgroundColor3 = Color3.fromRGB(52, 120, 205)
			btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		else
			btn.BackgroundColor3 = Color3.fromRGB(28, 34, 46)
			btn.TextColor3 = Color3.fromRGB(165, 180, 205)
		end
	end

	if activeTabKey == "Scripts" then
		textOutputContainer.Visible = false
		scriptBrowserContainer.Visible = true
		prevBtn.Visible = false
		nextBtn.Visible = false
		pageLabel.Visible = false
		populateScriptBrowser()
	else
		textOutputContainer.Visible = true
		scriptBrowserContainer.Visible = false
		prevBtn.Visible = true
		nextBtn.Visible = true
		pageLabel.Visible = true
		setReportWithPagination(cachedReports[activeTabKey] or "")
	end
end

for _, tabInfo in ipairs(TABS) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.25, -5, 1, 0)
	btn.BackgroundColor3 = Color3.fromRGB(28, 34, 46)
	btn.BorderSizePixel = 0
	btn.Text = tabInfo.Label
	btn.TextColor3 = Color3.fromRGB(165, 180, 205)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.Parent = tabBar
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

	tabButtons[tabInfo.Key] = btn
	table.insert(connections, btn.MouseButton1Click:Connect(function()
		activeTabKey = tabInfo.Key
		updateTabVisuals()
	end))
end

table.insert(connections, searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	if activeTabKey == "Scripts" then
		populateScriptBrowser()
	else
		setReportWithPagination(cachedReports[activeTabKey] or "")
	end
end))

table.insert(connections, scanBtn.MouseButton1Click:Connect(function()
	statusLabel.Text = "Memindai ulang struktur game..."
	task.wait()
	scanStructureOnly()
	updateTabVisuals()
	statusLabel.Text = "Scan struktur selesai!"
end))

table.insert(connections, exportBtn.MouseButton1Click:Connect(function()
	if not writefile then
		statusLabel.Text = "Mode Studio: Gunakan navigasi Halaman & Ctrl+A / Ctrl+C."
		return
	end

	local baseFolder = "FullGameDump_" .. tostring(game.PlaceId)
	safeMakeFolder(baseFolder)

	local saved = 0
	if safeWriteFile(baseFolder .. "/00_RINGKASAN.txt", cachedReports.Summary) then
		saved += 1
	end
	if safeWriteFile(baseFolder .. "/01_SEMUA_OBJEK_DAN_PROPERTIES.txt", cachedReports.Hierarchy) then
		saved += 1
	end
	if safeWriteFile(baseFolder .. "/02_REMOTES_NETWORK.txt", cachedReports.Remotes) then
		saved += 1
	end

	statusLabel.Text = string.format("Tersimpan %d file peta struktur ke workspace/%s/", saved, baseFolder)
end))

-- Minimize & Restore
local function toggleMinimize(state)
	mainFrame.Visible = not state
	restoreBtn.Visible = state
end

table.insert(connections, minBtn.MouseButton1Click:Connect(function()
	toggleMinimize(true)
end))

table.insert(connections, restoreBtn.MouseButton1Click:Connect(function()
	toggleMinimize(false)
end))

table.insert(connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or isDestroyed then
		return
	end
	if input.KeyCode == Enum.KeyCode.K then
		toggleMinimize(mainFrame.Visible)
	end
end))

-- Dragging Window
local dragging = false
local dragInput, dragStart, startPos

table.insert(connections, topBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = mainFrame.Position
	end
end))

table.insert(connections, topBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end))

table.insert(connections, UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		if input.UserInputState == Enum.UserInputState.End then
			dragging = false
		else
			local delta = input.Position - dragStart
			mainFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end
end))

table.insert(connections, UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end))

-- Close & Cleanup
table.insert(connections, closeBtn.MouseButton1Click:Connect(function()
	isDestroyed = true
	cancelBatchFlag = true
	for _, conn in ipairs(connections) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	table.clear(connections)
	if screenGui then
		screenGui:Destroy()
	end
end))

-- Inisialisasi Cepat & Aman
scanStructureOnly()
updateTabVisuals()
statusLabel.Text = "Siap! Klik 'Simpan Peta' untuk struktur lengkap, atau buka Tab 3 untuk baca/dump script."
