-- Build and Conquer: All-In-One City & Combat Panel (13 Tab Penuh + Anti-AFK)
-- Terstruktur dengan namespace table (R, D, S, UI, F) agar jauh di bawah batas 200 local Luau.
--   [1] Citizens Served (Dashboard + Rekomendasi + Sort + Kalkulator + Audit)
--   [2] Shop Upgrades (Semua Commercial Lv 0-10: Upgrade ALL +1, Max ALL Serve Citizens, Auto-Upg, Per-Tipe)
--   [3] Factory Bulk Manager (Start ALL Idle + Auto-Start Baru + Auto-Sell Penuh + Sell ALL + Upgrade ALL + Per-Pabrik)
--   [4] Trade Ports (Semua Port Lv 1-5: Upgrade ALL +1, Max ALL Lv5, Auto-Upgrade Port, Countdown Kapal, Fokus)
--   [5] Missle (Dropdown Pilih Misil & Drone Termurah->Termahal Bisa Diatur Saat Damai + Auto-Sebar Target + Volley + Auto-Fire + Harass Mainland SRBM)
--   [6] Air / Pesawat (Serang Unit Mainland & Plot Perang + Mainland Patrol Pantai & Dalam + Auto-Strike + Auto-RTB + Bulk Loadout)
--   [7] Air Defense / AD (Iron Dome, Patriot, Arrow 3, S-350, Mobile SAM: Reload ALL, Auto-Reload, Enable/Disable ALL)
--   [8] Rig Conquest (1 Kapal Terbaik: Rute Pesisir Plot -> 3 Oil Rig Terdekat, Tempur Aktif, Handover HP<=50% / Peluru+Torpedo Habis)
--   [9] Mainland Conquest / Land (Metode Helipad Shuttle Non-Stop + Pasukan Darat 100 Unit & Transport Kawal)
--  [10] Military HQ (Custom Order TextBox + Auto-Sebar Pabrik Tercepat + Auto-Lanjut Sisa + Clear Antrian)
--  [11] Research (Auto-Research Rank 1 -> Rank 8 + Checklist Funding Maksimal + Fund Max 1-Klik)
--  [12] Hancur / Repair (Scan Hancur/Jembatan/Kebakaran/Rusak + ESP Merah + Fokus Kamera + Repair ALL + Auto-Repair)
--  [13] City Dump (Ringkasan Payday/Cap + 1-Klik Dump lengkap ke Build_and_Conquer_City_Dump.txt)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")
local okVU, VirtualUser = pcall(function() return game:GetService("VirtualUser") end)
if not okVU then VirtualUser = nil end

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then return end

-- Namespaces (total top-level locals < 20, aman dari limit 200 register Luau!)
local R = {}  -- Modules & Remotes
local D = {}  -- Static Data & Caches
local S = {}  -- Live State
local UI = {} -- UI Elements
local F = {}  -- Functions

local C = {
    bg = Color3.fromRGB(11, 16, 27),
    sidebar = Color3.fromRGB(14, 21, 35),
    sidebarActive = Color3.fromRGB(24, 39, 66),
    card = Color3.fromRGB(20, 29, 46),
    cardAlt = Color3.fromRGB(27, 38, 59),
    header = Color3.fromRGB(15, 22, 37),
    border = Color3.fromRGB(43, 57, 82),
    text = Color3.fromRGB(241, 245, 249),
    muted = Color3.fromRGB(148, 163, 184),
    accent = Color3.fromRGB(59, 130, 246),
    good = Color3.fromRGB(34, 197, 94),
    warn = Color3.fromRGB(245, 158, 11),
    bad = Color3.fromRGB(239, 68, 68),
    purple = Color3.fromRGB(139, 92, 246),
}

-- ============================================================
-- MODULES & REMOTES
-- ============================================================
function F.safeRequire(name)
    local inst = ReplicatedStorage:FindFirstChild(name)
    if not inst then return nil end
    local ok, mod = pcall(require, inst)
    return ok and mod or nil
end

R.BuildCatalog = F.safeRequire("BuildCatalog")
R.ShopUpgrades = F.safeRequire("ShopUpgrades")
R.ProgressionConfig = F.safeRequire("ProgressionConfig")
R.FactoryOrders = F.safeRequire("FactoryOrders")
R.IndustryUpgrades = F.safeRequire("IndustryUpgrades")
R.TradeCatalog = F.safeRequire("TradeCatalog")
R.PlotUtil = F.safeRequire("PlotUtil")
R.VehicleKinds = F.safeRequire("VehicleKinds")
R.VehicleVisualState = F.safeRequire("VehicleVisualState")
R.IslandPads = F.safeRequire("IslandPads")
R.IslandGen = F.safeRequire("IslandGen")
R.HeliKinds = F.safeRequire("HeliKinds")
R.JetWeapons = F.safeRequire("JetWeapons")
R.ShipKinds = F.safeRequire("ShipKinds")
R.ResourceSiteCatalog = F.safeRequire("ResourceSiteCatalog")
R.SquadCatalog = F.safeRequire("SquadCatalog")
R.MissionCatalog = F.safeRequire("MissionCatalog")
R.CaptureZoneTypes = F.safeRequire("CaptureZoneTypes")
R.WeaponOrders = F.safeRequire("WeaponOrders")
R.WeaponResearch = F.safeRequire("WeaponResearch")
R.MilitaryPacks = F.safeRequire("MilitaryPacks")
R.CollectionService = game:GetService("CollectionService")
R.TweenService = game:GetService("TweenService")

do
    local fRem = ReplicatedStorage:FindFirstChild("FactoryRemotes")
    R.FactoryAction = fRem and fRem:FindFirstChild("FactoryAction")
    local sRem = ReplicatedStorage:FindFirstChild("ShopUpgradeRemotes")
    R.ShopUpgradeOne = sRem and sRem:FindFirstChild("Upgrade")
    R.ShopUpgradeAll = sRem and sRem:FindFirstChild("UpgradeAll")
    local tRem = ReplicatedStorage:FindFirstChild("TradeRemotes")
    R.TradeUpgrade = tRem and tRem:FindFirstChild("Upgrade")
    R.TradeResult = tRem and tRem:FindFirstChild("Result")
    local mRem = ReplicatedStorage:FindFirstChild("MissileRemotes")
    R.LaunchMissileVolley = mRem and mRem:FindFirstChild("LaunchMissileVolley")
    R.LaunchHimars = mRem and mRem:FindFirstChild("LaunchHimars")
    R.MissileResult = mRem and mRem:FindFirstChild("MissileResult")
    local hRem = ReplicatedStorage:FindFirstChild("HeliRemotes")
    R.HeliOrder = hRem and hRem:FindFirstChild("Order")
    R.HeliBase = hRem and hRem:FindFirstChild("Base")
    R.HeliResult = hRem and hRem:FindFirstChild("Result")
    local pRem = ReplicatedStorage:FindFirstChild("PatriotRemotes")
    R.PatriotToggle = pRem and pRem:FindFirstChild("ToggleBattery")
    R.PatriotReloadAll = pRem and pRem:FindFirstChild("ReloadAllBatteries")
    R.PatriotReloadResult = pRem and pRem:FindFirstChild("ReloadAllResult")
    local vadRem = ReplicatedStorage:FindFirstChild("VehicleAirDefenceRemotes")
    R.VehicleAdSwitch = vadRem and vadRem:FindFirstChild("Switch")
    local shRem = ReplicatedStorage:FindFirstChild("ShipRemotes")
    R.ShipOrder = shRem and shRem:FindFirstChild("Order")
    R.ShipSetDepth = shRem and shRem:FindFirstChild("SetDepth")
    local nvRem = ReplicatedStorage:FindFirstChild("NavalRemotes")
    R.NavalFire = nvRem and nvRem:FindFirstChild("Fire")
    R.NavalSetMode = nvRem and nvRem:FindFirstChild("SetMode")
    R.NavalReturn = nvRem and nvRem:FindFirstChild("ReturnToPort")
    R.NavalYardAction = nvRem and nvRem:FindFirstChild("NavalYardAction")
    local brkRem = ReplicatedStorage:FindFirstChild("BarracksRemotes")
    R.BarracksRecruit = brkRem and brkRem:FindFirstChild("RecruitSquad")
    R.BarracksAssignMission = brkRem and brkRem:FindFirstChild("AssignMission")
    local lndRem = ReplicatedStorage:FindFirstChild("LandingRemotes")
    R.LandingOrder = lndRem and lndRem:FindFirstChild("Order")
    R.LandingResult = lndRem and lndRem:FindFirstChild("Result")
    local tsRem = ReplicatedStorage:FindFirstChild("TankStorageRemotes")
    R.TankDeployBatch = tsRem and tsRem:FindFirstChild("DeployBatch")
    R.TankDeployResult = tsRem and tsRem:FindFirstChild("DeployResult")
    local rtsRem = ReplicatedStorage:FindFirstChild("RtsRemotes")
    R.RtsOrderUnits = rtsRem and rtsRem:FindFirstChild("OrderUnits")
    R.RtsOrderResult = rtsRem and rtsRem:FindFirstChild("OrderResult")
    local rRem = ReplicatedStorage:FindFirstChild("BuildingRepairRemotes")
    R.RepairBuilding = rRem and rRem:FindFirstChild("RepairBuilding")
    R.RepairAll = rRem and rRem:FindFirstChild("RepairAll")
    local bRem = ReplicatedStorage:FindFirstChild("BridgeRemotes")
    R.RepairBridge = bRem and bRem:FindFirstChild("Repair")
    local wRem = ReplicatedStorage:FindFirstChild("WarRemotes")
    R.WarAction = wRem and wRem:FindFirstChild("Action")
    R.WarState = wRem and wRem:FindFirstChild("State")
    local milRem = ReplicatedStorage:FindFirstChild("MilitaryRemotes")
    R.MilitaryAction = milRem and milRem:FindFirstChild("MilitaryAction")
    R.MilitaryActionResult = milRem and milRem:FindFirstChild("MilitaryActionResult")
    local rscRem = ReplicatedStorage:FindFirstChild("ResearchRemotes")
    R.ResearchAction = rscRem and rscRem:FindFirstChild("ResearchAction")
    R.ResearchResult = rscRem and rscRem:FindFirstChild("ResearchResult")
end

-- ============================================================
-- STATIC DATA & CONSTANTS
-- ============================================================
D.GUI_NAME = "BNC_AllInOnePanel"
D.ESP_TAG = "BNC_DestroyedESP"
D.PANEL_W = 850
D.PANEL_H = 615
D.MINI_H = 46
D.SIDEBAR_W = 172
D.HQ_FACTORY_TEMPLATES = {"LargeMilitaryFactory", "MilitaryFactory", "Shipyard Drydock"}
D.HQ_FACTORY_SET = {LargeMilitaryFactory = true, MilitaryFactory = true, ["Shipyard Drydock"] = true}
D.HQ_MAX_QUEUE = 50
D.HQ_MAX_BATCH = 5
D.HQ_CATEGORIES = {
    {id = "All", label = "Semua"},
    {id = "Firearms", label = "Firearms"},
    {id = "Vehicles", label = "Vehicles"},
    {id = "Artillery", label = "Artillery"},
    {id = "Drones", label = "Drones"},
    {id = "Missiles", label = "Missiles"},
    {id = "Interceptors", label = "Interceptors"},
    {id = "Helicopters", label = "Aircraft"},
    {id = "Naval", label = "Naval"},
}
D.hqCatalogById = {}
D.hqGuiThumbCache = {}
D.HQ_BUILTIN_CATALOG = {
    -- Firearms
    {id = "M16", displayName = "M16", category = "Firearms", kindLabel = "Firearms", thumbnailImage = "rbxassetid://73866758542239", moneyCost = 70, cycleTime = 6, inputs = {{displayName = "Steel", amount = 3}}, factoryTemplates = {MilitaryFactory = true, LargeMilitaryFactory = true}},
    {id = "M240", displayName = "M240 Machine Gun", category = "Firearms", kindLabel = "Machine Gun", thumbnailImage = "rbxassetid://112353609354236", moneyCost = 420, cycleTime = 12, inputs = {{displayName = "Steel", amount = 8}}, factoryTemplates = {MilitaryFactory = true, LargeMilitaryFactory = true}},
    {id = "M110", displayName = "M110 Rifle", category = "Firearms", kindLabel = "Marksman Rifle", thumbnailImage = "rbxassetid://88081897342292", moneyCost = 630, cycleTime = 14, inputs = {{displayName = "Steel", amount = 5}}, factoryTemplates = {MilitaryFactory = true, LargeMilitaryFactory = true}},
    {id = "AT4", displayName = "AT4", category = "Firearms", kindLabel = "Anti-Tank Rocket", thumbnailImage = "rbxassetid://125708058709226", moneyCost = 280, cycleTime = 8, inputs = {{displayName = "Steel", amount = 4}}, factoryTemplates = {MilitaryFactory = true, LargeMilitaryFactory = true}},
    {id = "Matador", displayName = "Matador", category = "Firearms", kindLabel = "Anti-Tank Rocket", thumbnailImage = "rbxassetid://123978449710989", moneyCost = 490, cycleTime = 10, inputs = {{displayName = "Steel", amount = 5}}, factoryTemplates = {MilitaryFactory = true, LargeMilitaryFactory = true}},
    {id = "Javelin", displayName = "Javelin Missile", category = "Firearms", kindLabel = "Anti-Tank Missile", thumbnailImage = "rbxassetid://80251865430196", moneyCost = 1750, cycleTime = 18, inputs = {{displayName = "Steel", amount = 6}, {displayName = "Fuel", amount = 4}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "TOWMissile", displayName = "TOW Missile", category = "Firearms", kindLabel = "Anti-Tank Missile", thumbnailImage = "rbxassetid://70392950617533", moneyCost = 1540, cycleTime = 16, inputs = {{displayName = "Steel", amount = 6}, {displayName = "Fuel", amount = 4}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Mortar60", displayName = "60 mm Mortar Rounds", category = "Firearms", kindLabel = "Mortar Rounds", thumbnailImage = "rbxassetid://121492856626178", moneyCost = 210, cycleTime = 10, inputs = {{displayName = "Steel", amount = 2}}, factoryTemplates = {MilitaryFactory = true, LargeMilitaryFactory = true}},
    {id = "Mortar81", displayName = "81 mm Mortar Rounds", category = "Firearms", kindLabel = "Mortar Rounds", thumbnailImage = "rbxassetid://137003210269627", moneyCost = 340, cycleTime = 12, inputs = {{displayName = "Steel", amount = 4}}, factoryTemplates = {MilitaryFactory = true, LargeMilitaryFactory = true}},
    {id = "ATMine", displayName = "Anti-Tank Mines", category = "Firearms", kindLabel = "Anti-Tank Mines", thumbnailImage = "rbxassetid://106870551705290", moneyCost = 420, cycleTime = 10, inputs = {{displayName = "Steel", amount = 8}}, factoryTemplates = {MilitaryFactory = true, LargeMilitaryFactory = true}},
    -- Drones
    {id = "Shahed", displayName = "Shahed-136", category = "Drones", kindLabel = "Drones", thumbnailImage = "rbxassetid://107734749810173", moneyCost = 1750, cycleTime = 20, inputs = {{displayName = "Steel", amount = 23}, {displayName = "Fuel", amount = 30}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Shahed236", displayName = "Shahed-236", category = "Drones", kindLabel = "Drones", moneyCost = 3500, cycleTime = 28, inputs = {{displayName = "Steel", amount = 35}, {displayName = "Fuel", amount = 45}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Karrar", displayName = "Karrar", category = "Drones", kindLabel = "Drones", moneyCost = 5250, cycleTime = 35, inputs = {{displayName = "Steel", amount = 45}, {displayName = "Fuel", amount = 60}}, factoryTemplates = {LargeMilitaryFactory = true}},
    -- Missiles
    {id = "SRBM", displayName = "SRBM", category = "Missiles", kindLabel = "Missiles", thumbnailImage = "rbxassetid://74108620456400", moneyCost = 5600, cycleTime = 35, inputs = {{displayName = "Steel", amount = 60}, {displayName = "Fuel", amount = 90}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "MRBM", displayName = "MRBM", category = "Missiles", kindLabel = "Missiles", thumbnailImage = "rbxassetid://83062802532666", moneyCost = 9100, cycleTime = 50, inputs = {{displayName = "Steel", amount = 90}, {displayName = "Fuel", amount = 150}, {displayName = "Chemicals", amount = 3}, {displayName = "Rare Metals", amount = 1}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "HeavyMRBM", displayName = "Heavy MRBM", category = "Missiles", kindLabel = "Missiles", thumbnailImage = "rbxassetid://109316813264674", moneyCost = 17500, cycleTime = 80, inputs = {{displayName = "Steel", amount = 150}, {displayName = "Fuel", amount = 250}, {displayName = "Chemicals", amount = 5}, {displayName = "Rare Metals", amount = 2}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "HypersonicBM", displayName = "Hypersonic BM", category = "Missiles", kindLabel = "Missiles", thumbnailImage = "rbxassetid://89809708395409", moneyCost = 18200, cycleTime = 100, inputs = {{displayName = "Steel", amount = 180}, {displayName = "Fuel", amount = 300}, {displayName = "Chemicals", amount = 6}, {displayName = "Semiconductors", amount = 2}, {displayName = "Rare Metals", amount = 3}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "ClusterBM", displayName = "Cluster BM", category = "Missiles", kindLabel = "Missiles", thumbnailImage = "rbxassetid://108306131082459", moneyCost = 10200, cycleTime = 55, inputs = {{displayName = "Steel", amount = 100}, {displayName = "Fuel", amount = 150}, {displayName = "Chemicals", amount = 4}, {displayName = "Rare Metals", amount = 1}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "SLBM", displayName = "SLBM", category = "Missiles", kindLabel = "Missiles", thumbnailImage = "rbxassetid://95244427332874", moneyCost = 18200, cycleTime = 100, inputs = {{displayName = "Steel", amount = 180}, {displayName = "Fuel", amount = 300}, {displayName = "Chemicals", amount = 6}, {displayName = "Semiconductors", amount = 2}, {displayName = "Rare Metals", amount = 3}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "GLCM", displayName = "GLCM Tomahawk", category = "Missiles", kindLabel = "Missiles", thumbnailImage = "rbxassetid://136532130347066", moneyCost = 7350, cycleTime = 42, inputs = {{displayName = "Steel", amount = 75}, {displayName = "Fuel", amount = 115}, {displayName = "Chemicals", amount = 3}, {displayName = "Rare Metals", amount = 1}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "GlideBomb", displayName = "JDAM-ER Glide Bomb", category = "Missiles", kindLabel = "Glide Bomb", thumbnailImage = "rbxassetid://137346001614215", researchId = "M16", moneyCost = 490, cycleTime = 10, inputs = {{displayName = "Steel", amount = 6}}, factoryTemplates = {MilitaryFactory = true, LargeMilitaryFactory = true}},
    {id = "Yakhont", displayName = "Yakhont", category = "Missiles", kindLabel = "Missiles", thumbnailImage = "rbxassetid://112733705096308", moneyCost = 15000, cycleTime = 70, inputs = {{displayName = "Steel", amount = 120}, {displayName = "Fuel", amount = 180}, {displayName = "Chemicals", amount = 4}, {displayName = "Rare Metals", amount = 1}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "ASBM", displayName = "ASBM", category = "Missiles", kindLabel = "Missiles", thumbnailImage = "rbxassetid://74108620456400", moneyCost = 30000, cycleTime = 60, inputs = {{displayName = "Steel", amount = 200}, {displayName = "Fuel", amount = 150}, {displayName = "Chemicals", amount = 6}, {displayName = "Semiconductors", amount = 2}, {displayName = "Rare Metals", amount = 3}}, factoryTemplates = {LargeMilitaryFactory = true}},
    -- Interceptors
    {id = "StingerMissile", displayName = "Stinger Missile", category = "Interceptors", kindLabel = "Interceptors", thumbnailImage = "rbxassetid://76631246069678", researchId = "M16", moneyCost = 210, cycleTime = 8, inputs = {{displayName = "Steel", amount = 2}}, factoryTemplates = {MilitaryFactory = true, LargeMilitaryFactory = true}},
    {id = "PAC2Interceptor", displayName = "PAC-2 Interceptor", category = "Interceptors", kindLabel = "Interceptors", thumbnailImage = "rbxassetid://131642972599917", moneyCost = 3850, cycleTime = 12, inputs = {{displayName = "Steel", amount = 13}, {displayName = "Fuel", amount = 12}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "PAC3Interceptor", displayName = "PAC-3 Interceptor", category = "Interceptors", kindLabel = "Interceptors", thumbnailImage = "rbxassetid://91105806227192", moneyCost = 5250, cycleTime = 16, inputs = {{displayName = "Steel", amount = 20}, {displayName = "Fuel", amount = 18}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "TamirInterceptor", displayName = "Tamir Interceptor", category = "Interceptors", kindLabel = "Interceptors", thumbnailImage = "rbxassetid://80201553828991", moneyCost = 2450, cycleTime = 14, inputs = {{displayName = "Steel", amount = 15}, {displayName = "Fuel", amount = 15}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "ArrowInterceptor", displayName = "Arrow Interceptor", category = "Interceptors", kindLabel = "Interceptors", thumbnailImage = "rbxassetid://103018507913014", moneyCost = 7700, cycleTime = 25, inputs = {{displayName = "Steel", amount = 40}, {displayName = "Fuel", amount = 45}, {displayName = "Semiconductors", amount = 1}, {displayName = "Rare Metals", amount = 1}}, factoryTemplates = {LargeMilitaryFactory = true}},
    -- Vehicles (core standard + pack variants)
    {id = "HumveeM2", displayName = "Humvee M2", category = "Vehicles", kindLabel = "Infantry Truck", moneyCost = 14000, cycleTime = 35, factoryTemplates = {MilitaryFactory = true, LargeMilitaryFactory = true}},
    {id = "HumveeTOW", displayName = "Humvee TOW", category = "Vehicles", kindLabel = "Anti-Tank Truck", moneyCost = 24500, cycleTime = 45, factoryTemplates = {MilitaryFactory = true, LargeMilitaryFactory = true}},
    {id = "LogisticsTruck", displayName = "Logistics Truck", category = "Vehicles", kindLabel = "Logistics Truck", moneyCost = 10500, cycleTime = 30, factoryTemplates = {MilitaryFactory = true, LargeMilitaryFactory = true}},
    {id = "Marder", displayName = "Marder IFV", category = "Vehicles", kindLabel = "Fighting Vehicle", moneyCost = 35000, cycleTime = 45, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Boxer", displayName = "Boxer APC", category = "Vehicles", kindLabel = "Armored Carrier", moneyCost = 42000, cycleTime = 55, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Leopard2A4", displayName = "Leopard 2A4", category = "Vehicles", kindLabel = "Tank", moneyCost = 70000, cycleTime = 75, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Leopard2A6", displayName = "Leopard 2A6", category = "Vehicles", kindLabel = "Tank", moneyCost = 105000, cycleTime = 90, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Leopard2A7", displayName = "Leopard 2A7", category = "Vehicles", kindLabel = "Tank", moneyCost = 140000, cycleTime = 105, inputs = {{displayName = "Rare Metals", amount = 1}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Excavator", displayName = "Excavator", category = "Vehicles", kindLabel = "Engineering Vehicle", moneyCost = 17500, cycleTime = 40, factoryTemplates = {MilitaryFactory = true, LargeMilitaryFactory = true}},
    {id = "Gepard", displayName = "Gepard SPAAG", category = "Vehicles", kindLabel = "Air Defence Vehicle", moneyCost = 56000, cycleTime = 70, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Avenger", displayName = "Avenger", category = "Vehicles", kindLabel = "Air Defence Vehicle", moneyCost = 45500, cycleTime = 60, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "MobilePatriot", displayName = "Mobile Patriot", category = "Vehicles", kindLabel = "Air Defence Vehicle", moneyCost = 112000, cycleTime = 100, inputs = {{displayName = "Rare Metals", amount = 2}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "JammerTruck", displayName = "Jammer Truck", category = "Vehicles", kindLabel = "Electronic Warfare", moneyCost = 49000, cycleTime = 75, factoryTemplates = {LargeMilitaryFactory = true}},
    -- Artillery & Rockets
    {id = "Himars", displayName = "HIMARS", category = "Artillery", kindLabel = "Rocket Artillery", moneyCost = 84000, cycleTime = 80, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "PzH2000", displayName = "PzH 2000", category = "Artillery", kindLabel = "Self-Propelled Artillery", moneyCost = 91000, cycleTime = 95, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Lars2", displayName = "LARS-2", category = "Artillery", kindLabel = "Rocket Artillery", moneyCost = 52500, cycleTime = 70, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "GMLRS", displayName = "GMLRS Rocket", category = "Artillery", kindLabel = "Artillery Ammunition", researchId = "Himars", moneyCost = 840, cycleTime = 12, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "LARSRocket", displayName = "LARS Rocket", category = "Artillery", kindLabel = "Artillery Ammunition", thumbnailImage = "rbxassetid://138238142583641", researchId = "Lars2", moneyCost = 320, cycleTime = 14, inputs = {{displayName = "Steel", amount = 6}, {displayName = "Fuel", amount = 8}}, factoryTemplates = {LargeMilitaryFactory = true}},
    -- Aircraft / Helicopters
    {id = "SeahawkUtility", displayName = "Seahawk Utility", category = "Helicopters", kindLabel = "Transport Helicopter", thumbnailImage = "rbxassetid://133955120064596", moneyCost = 175000, cycleTime = 120, inputs = {{displayName = "Steel", amount = 75}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "SeahawkAttack", displayName = "Seahawk Attack", category = "Helicopters", kindLabel = "Attack Helicopter", thumbnailImage = "rbxassetid://129158387319258", moneyCost = 265000, cycleTime = 150, inputs = {{displayName = "Steel", amount = 75}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "SeahawkASW", displayName = "Seahawk ASW", category = "Helicopters", kindLabel = "ASW Helicopter", thumbnailImage = "rbxassetid://97688979983381", moneyCost = 265000, cycleTime = 150, inputs = {{displayName = "Steel", amount = 75}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Viper", displayName = "AH-1Z Viper", category = "Helicopters", kindLabel = "Attack Helicopter", thumbnailImage = "rbxassetid://87414023321184", moneyCost = 390000, cycleTime = 200, inputs = {{displayName = "Steel", amount = 100}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "SuperStallion", displayName = "CH-53E Super Stallion", category = "Helicopters", kindLabel = "Transport Helicopter", thumbnailImage = "rbxassetid://91428751878681", moneyCost = 300000, cycleTime = 180, inputs = {{displayName = "Steel", amount = 115}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "MV22B", displayName = "MV-22B Osprey", category = "Helicopters", kindLabel = "Tiltrotor", thumbnailImage = "rbxassetid://96711874870117", moneyCost = 500000, cycleTime = 220, inputs = {{displayName = "Steel", amount = 145}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "MQ9", displayName = "MQ-9 Reaper", category = "Helicopters", kindLabel = "Attack Drone", thumbnailImage = "rbxassetid://115509983640609", moneyCost = 335000, cycleTime = 160, inputs = {{displayName = "Steel", amount = 65}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "A10", displayName = "A-10 Thunderbolt II", category = "Helicopters", kindLabel = "Attack Jet", thumbnailImage = "rbxassetid://87470218759533", moneyCost = 550000, cycleTime = 280, inputs = {{displayName = "Steel", amount = 210}, {displayName = "Electronics", amount = 2}, {displayName = "Bauxite", amount = 20}, {displayName = "Rare Metals", amount = 2}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "AV8B", displayName = "AV-8B Harrier II", category = "Helicopters", kindLabel = "Jump Jet", thumbnailImage = "rbxassetid://80367180783883", moneyCost = 600000, cycleTime = 300, inputs = {{displayName = "Steel", amount = 195}, {displayName = "Electronics", amount = 3}, {displayName = "Bauxite", amount = 18}, {displayName = "Rare Metals", amount = 3}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "F16V", displayName = "F-16V Viper", category = "Helicopters", kindLabel = "Fighter Jet", thumbnailImage = "rbxassetid://112047522515286", moneyCost = 750000, cycleTime = 320, inputs = {{displayName = "Steel", amount = 210}, {displayName = "Electronics", amount = 3}, {displayName = "Bauxite", amount = 15}, {displayName = "Rare Metals", amount = 3}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "F15E", displayName = "F-15E Strike Eagle", category = "Helicopters", kindLabel = "Fighter Jet", thumbnailImage = "rbxassetid://107915812536625", moneyCost = 900000, cycleTime = 380, inputs = {{displayName = "Steel", amount = 315}, {displayName = "Electronics", amount = 4}, {displayName = "Bauxite", amount = 25}, {displayName = "Rare Metals", amount = 4}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "F35B", displayName = "F-35B Lightning II", category = "Helicopters", kindLabel = "Fighter Jet", thumbnailImage = "rbxassetid://139866597250167", moneyCost = 1500000, cycleTime = 360, inputs = {{displayName = "Steel", amount = 280}, {displayName = "Electronics", amount = 4}, {displayName = "Bauxite", amount = 20}, {displayName = "Rare Metals", amount = 4}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "C130J", displayName = "C-130J Hercules", category = "Helicopters", kindLabel = "Transport Plane", thumbnailImage = "rbxassetid://122954203731317", moneyCost = 700000, cycleTime = 340, inputs = {{displayName = "Steel", amount = 350}}, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "A400M", displayName = "A400M Atlas", category = "Helicopters", kindLabel = "Transport Plane", thumbnailImage = "rbxassetid://125275393097746", moneyCost = 1000000, cycleTime = 420, inputs = {{displayName = "Steel", amount = 490}}, factoryTemplates = {LargeMilitaryFactory = true}},
    -- Naval
    {id = "Gunboat", displayName = "Gunboat", category = "Naval", kindLabel = "Patrol Boat", thumbnailImage = "rbxassetid://120536276999521", moneyCost = 220000, cycleTime = 90, inputs = {{displayName = "Steel", amount = 40}}, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "LCAC", displayName = "LCAC hovercraft", category = "Naval", kindLabel = "Landing Craft", thumbnailImage = "rbxassetid://95826181684620", moneyCost = 250000, cycleTime = 120, inputs = {{displayName = "Steel", amount = 60}}, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "MissileBoat", displayName = "Missile boat", category = "Naval", kindLabel = "Patrol Boat", thumbnailImage = "rbxassetid://128358999019313", moneyCost = 280000, cycleTime = 100, inputs = {{displayName = "Steel", amount = 50}}, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "MissileBoatTwin", displayName = "Twin missile boat", category = "Naval", kindLabel = "Patrol Boat", thumbnailImage = "rbxassetid://87354120107210", moneyCost = 330000, cycleTime = 110, inputs = {{displayName = "Steel", amount = 60}}, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "TigerClass", displayName = "Tiger class fast attack craft", category = "Naval", kindLabel = "Fast Attack Craft", thumbnailImage = "rbxassetid://121246621495203", moneyCost = 700000, cycleTime = 240, inputs = {{displayName = "Steel", amount = 200}}, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "FreedomClass", displayName = "Freedom class corvette", category = "Naval", kindLabel = "Corvette", thumbnailImage = "rbxassetid://92478831155083", moneyCost = 1250000, cycleTime = 420, inputs = {{displayName = "Steel", amount = 400}}, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "ArleighBurke", displayName = "Arleigh Burke destroyer", category = "Naval", kindLabel = "Destroyer", thumbnailImage = "rbxassetid://72840226351405", moneyCost = 2100000, cycleTime = 720, inputs = {{displayName = "Steel", amount = 1200}}, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "ArleighBurkeASW", displayName = "Arleigh Burke ASW destroyer", category = "Naval", kindLabel = "ASW Destroyer", thumbnailImage = "rbxassetid://72840226351405", moneyCost = 2300000, cycleTime = 780, inputs = {{displayName = "Steel", amount = 1300}}, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "Zumwalt", displayName = "Zumwalt destroyer", category = "Naval", kindLabel = "Destroyer", thumbnailImage = "rbxassetid://87174303996933", moneyCost = 8400000, cycleTime = 1080, inputs = {{displayName = "Steel", amount = 2000}}, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "Ticonderoga", displayName = "Ticonderoga cruiser", category = "Naval", kindLabel = "Cruiser", thumbnailImage = "rbxassetid://108448469283827", moneyCost = 2500000, cycleTime = 900, inputs = {{displayName = "Steel", amount = 1600}}, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "Moskva", displayName = "Moskva cruiser", category = "Naval", kindLabel = "Cruiser", thumbnailImage = "rbxassetid://85458544981731", moneyCost = 2600000, cycleTime = 900, inputs = {{displayName = "Steel", amount = 1600}}, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "VirginiaSub", displayName = "Virginia submarine", category = "Naval", kindLabel = "Submarine", thumbnailImage = "rbxassetid://139536275183335", moneyCost = 2800000, cycleTime = 600, inputs = {{displayName = "Steel", amount = 800}}, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "VirginiaBlockV", displayName = "Virginia Block V submarine", category = "Naval", kindLabel = "Submarine", thumbnailImage = "rbxassetid://110337799209065", moneyCost = 3200000, cycleTime = 720, inputs = {{displayName = "Steel", amount = 1000}}, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "Wasp", displayName = "Wasp assault ship", category = "Naval", kindLabel = "Assault Ship", thumbnailImage = "rbxassetid://103539096020042", moneyCost = 7000000, cycleTime = 1200, inputs = {{displayName = "Steel", amount = 2400}}, factoryTemplates = {["Shipyard Drydock"] = true}},
}
D.HQ_BUILTIN_BY_ID = {}
for _, bOrd in ipairs(D.HQ_BUILTIN_CATALOG) do
    D.HQ_BUILTIN_BY_ID[bOrd.id] = bOrd
end
D.AIR_LOADOUT_JETS = {"F15E", "F35B", "A10", "F16V", "AV8B"}
D.AIR_CURATED_PRESETS = {
    F35B = {
        best   = {[1]="Sidewinder",[2]="AMRAAM",[3]="ALBM",[4]="GlideBomb",[5]="AMRAAM",[6]="GunPod",[7]="AMRAAM",[8]="GlideBomb",[9]="ALBM",[10]="AMRAAM",[11]="Sidewinder"},
        eco    = {[1]="Sidewinder",[2]="AMRAAM",[3]="JDAM",[4]="JDAM",[5]="AMRAAM",[6]="GunPod",[7]="AMRAAM",[8]="JDAM",[9]="JDAM",[10]="AMRAAM",[11]="Sidewinder"},
        patrol = {[1]="Sidewinder",[2]="AMRAAM",[3]="GlideBomb",[4]="GlideBomb",[5]="AMRAAM",[6]="GunPod",[7]="AMRAAM",[8]="GlideBomb",[9]="GlideBomb",[10]="AMRAAM",[11]="Sidewinder"},
    },
    F15E = {
        best   = {[21]="AMRAAM",[22]="Sidewinder",[23]="GlideBomb",[24]="GlideBomb",[25]="GlideBomb",[26]="GlideBomb",[27]="GlideBomb",[28]="GlideBomb",[29]="GlideBomb",[30]="GlideBomb",[31]="GlideBomb",[32]="Sidewinder",[33]="AMRAAM",[34]="GunPod"},
        eco    = {[21]="AMRAAM",[22]="Sidewinder",[23]="GBU31",[24]="GBU31",[25]="GBU31",[26]="GBU31",[27]="GBU31",[28]="GBU31",[29]="GBU31",[30]="GBU31",[31]="GBU31",[32]="Sidewinder",[33]="AMRAAM",[34]="GunPod"},
        patrol = {[21]="AMRAAM",[22]="Sidewinder",[23]="GlideBomb",[24]="GBU31",[25]="GlideBomb",[26]="GBU31",[27]="GlideBomb",[28]="GBU31",[29]="GlideBomb",[30]="GBU31",[31]="GlideBomb",[32]="Sidewinder",[33]="AMRAAM",[34]="GunPod"},
    },
    A10 = {
        best   = {[41]="Sidewinder",[42]="GlideBomb",[43]="GBU31",[44]="GBU31",[45]="GlideBomb",[47]="GlideBomb",[48]="GBU31",[49]="GBU31",[50]="GlideBomb",[51]="Sidewinder",[52]="GunPod"},
        eco    = {[41]="Sidewinder",[42]="JDAM",[43]="GBU31",[44]="GBU31",[45]="JDAM",[47]="JDAM",[48]="GBU31",[49]="GBU31",[50]="JDAM",[51]="Sidewinder",[52]="GunPod"},
        patrol = {[41]="Sidewinder",[42]="GlideBomb",[43]="GBU31",[44]="GBU31",[45]="GlideBomb",[47]="GlideBomb",[48]="GBU31",[49]="GBU31",[50]="GlideBomb",[51]="Sidewinder",[52]="GunPod"},
    },
    F16V = {
        best   = {[61]="Sidewinder",[62]="AMRAAM",[63]="GBU31",[64]="GlideBomb",[66]="GlideBomb",[67]="GBU31",[68]="AMRAAM",[69]="Sidewinder",[70]="GunPod"},
        eco    = {[61]="Sidewinder",[62]="AMRAAM",[63]="GBU31",[64]="JDAM",[66]="JDAM",[67]="GBU31",[68]="AMRAAM",[69]="Sidewinder",[70]="GunPod"},
        patrol = {[61]="Sidewinder",[62]="AMRAAM",[63]="AMRAAM",[64]="GlideBomb",[66]="GlideBomb",[67]="AMRAAM",[68]="AMRAAM",[69]="Sidewinder",[70]="GunPod"},
    },
    AV8B = {
        best   = {[81]="Sidewinder",[82]="GlideBomb",[83]="GlideBomb",[84]="GBU31",[85]="GlideBomb",[86]="GlideBomb",[87]="Sidewinder",[88]="GunPod"},
        eco    = {[81]="Sidewinder",[82]="JDAM",[83]="JDAM",[84]="GBU31",[85]="JDAM",[86]="JDAM",[87]="Sidewinder",[88]="GunPod"},
        patrol = {[81]="Sidewinder",[82]="AMRAAM",[83]="GlideBomb",[84]="GBU31",[85]="GlideBomb",[86]="AMRAAM",[87]="Sidewinder",[88]="GunPod"},
    },
}
D.JET_MUNITION_CODES = {
    JDAM = "J", AMRAAM = "A", Sidewinder = "S", GunPod = "G",
    GBU31 = "K", GBU12 = "L", KAB500L = "M", AIM7 = "D",
    Skyflash = "E", Aspide = "F", R27R = "H", R77 = "I",
    Magic2 = "N", Mistral = "O", GlideBomb = "W", Cruise = "C", ALBM = "B",
}
D.JET_CODE_LABELS = {
    J = "JDAM", A = "AMRAAM", S = "AIM-9X", G = "Gun",
    K = "GBU-31", L = "GBU-12", M = "KAB-500L", D = "AIM-7",
    E = "Skyflash", F = "Aspide", H = "R-27R", I = "R-77",
    N = "Magic 2", O = "Mistral", W = "JDAM-ER", C = "Cruise", B = "ALBM",
}
D.AIR_BUILTIN_AIRFRAMES = {
    F35B = {stations = {1,2,3,4,5,6,7,8,9,10,11}, default = "2A3J4J5A6G7A8J9J10A", builtIn = {}},
    F15E = {stations = {21,22,23,24,25,26,27,28,29,30,31,32,33,34}, default = "21A22S24J25J26J28J29J30J32S33A34G", builtIn = {[34]=true}},
    A10  = {stations = {41,42,43,44,45,47,48,49,50,51,52}, default = "41S43J44J45L47L48J49J51S52G", builtIn = {[52]=true}},
    F16V = {stations = {61,62,63,64,66,67,68,69,70}, default = "61S62A63J64J66J67J68A69S70G", builtIn = {[70]=true}},
    AV8B = {stations = {81,82,83,84,85,86,87,88}, default = "81S82J83J85J86J87S88G", builtIn = {[88]=true}},
}
D.AIR_BUILTIN_FITS = {
    JDAM = {[3]=true,[4]=true,[8]=true,[9]=true,[23]=true,[24]=true,[25]=true,[26]=true,[27]=true,[28]=true,[29]=true,[30]=true,[31]=true,[42]=true,[43]=true,[44]=true,[45]=true,[47]=true,[48]=true,[49]=true,[50]=true,[63]=true,[64]=true,[66]=true,[67]=true,[82]=true,[83]=true,[84]=true,[85]=true,[86]=true},
    GlideBomb = {[3]=true,[4]=true,[8]=true,[9]=true,[23]=true,[24]=true,[25]=true,[26]=true,[27]=true,[28]=true,[29]=true,[30]=true,[31]=true,[42]=true,[43]=true,[44]=true,[45]=true,[47]=true,[48]=true,[49]=true,[50]=true,[63]=true,[64]=true,[66]=true,[67]=true,[82]=true,[83]=true,[84]=true,[85]=true,[86]=true},
    GBU31 = {[23]=true,[24]=true,[25]=true,[26]=true,[27]=true,[28]=true,[29]=true,[30]=true,[31]=true,[43]=true,[44]=true,[48]=true,[49]=true,[63]=true,[67]=true,[84]=true},
    AMRAAM = {[2]=true,[3]=true,[5]=true,[7]=true,[9]=true,[10]=true,[21]=true,[22]=true,[32]=true,[33]=true,[61]=true,[62]=true,[63]=true,[67]=true,[68]=true,[69]=true,[82]=true,[86]=true},
    Sidewinder = {[1]=true,[11]=true,[21]=true,[22]=true,[32]=true,[33]=true,[41]=true,[51]=true,[61]=true,[62]=true,[68]=true,[69]=true,[81]=true,[82]=true,[86]=true,[87]=true},
    GunPod = {[6]=true,[34]=true,[52]=true,[70]=true,[88]=true},
    Cruise = {[3]=true,[9]=true},
    ALBM = {[3]=true,[9]=true},
    R77 = {[21]=true,[22]=true,[32]=true,[33]=true},
}
D.LAND_HELI_RANK = {
    MV22B = 100,          -- Tercepat (speed 70) + 2 squad + 1400 HP (Helipad/Wasp)
    SuperStallion = 85,   -- Terkuat (1500 HP) + 2 squad + speed 40 (Helipad/Wasp)
    SeahawkUtility = 60,  -- 1 squad + speed 42 + 900 HP (Helipad)
}
D.LAND_GROUND_MAX_UNITS = 100
D.LAND_GROUND_BATCH_SIZE = 50
D.LAND_GROUND_COMBAT_RADIUS = 280
D.LAND_GROUND_CLUSTER_RADIUS = 220
D.LAND_GROUND_LOCK_SEC = 15
D.LAND_GROUND_STAGING_DIST = 170
D.LAND_GROUND_RALLY_TIMEOUT = 14
D.LAND_SQUAD_CHEAPEST = {
    "RifleSquad",          -- Termurah: 9 MP + 9 M16 saja (tanpa senjata spesial)
    "LightATTeam",         -- 4 MP + 4 M16 + 4 AT4
    "RangerTeam",          -- 5 MP + 4 M16 + 1 M110
    "StingerTeam",         -- 4 MP + 4 M16 + 4 Stinger
    "TOWTeam",             -- 4 MP + 4 M16 + 6 TOW
    "SapperSquad",         -- 9 MP + 9 M16 + 6 ATMine
    "LightMortarSection",  -- 6 MP + 6 M16 + 30 Mortar60
    "ReconSquad",          -- 9 MP + 8 M16 + 1 M110 + 1 AT4
    "HeavyATTeam",         -- 4 MP + 4 M16 + 4 Javelin + 2 Matador
    "MediumMortarSection", -- 9 MP + 9 M16 + 24 Mortar81
    "HeavyWeaponsSquad",   -- 10 MP + 8 M16 + 2 M240
}
D.LAND_ZONE_NAMES = {
    CaptureZone = "Uranium Mine Zone",
    CaptureZone2 = "Airport Zone",
    CaptureZone3 = "City Zone",
    CaptureZone4 = "Oil Field Zone",
    CaptureZone5 = "Mining Site Zone",
    CaptureZone6 = "Industrial Zone",
    CaptureZone7 = "Nuclear Plant Zone",
}
D.landZonePosCache = {}
D.RIG_ZONES = {
    CaptureZone10 = "Oil Rig 1",
    CaptureZone8 = "Oil Rig 2",
    CaptureZone9 = "Oil Rig 3",
}
D.RIG_SHIP_RANK = {
    Moskva = 100,
    Ticonderoga = 95,
    ArleighBurkeASW = 90,
    ArleighBurke = 85,
    Zumwalt = 80,
    VirginiaBlockV = 70,
    VirginiaSub = 65,
    FreedomClass = 55,
    TigerClass = 45,
    RackBoat = 35,
    CanisterBoat = 32,
    MissileBoatTwin = 30,
    MissileBoat = 25,
    RocketBoat = 22,
    Gunboat = 18,
    RHIB = 10,
    Wasp = 0,
    LCAC = 0,
}
D.RIG_ASHM_WEAPONS = {Vulkan = true, Harpoon = true, AShM = true, Rockets = true}
D.RIG_TORP_WEAPONS = {ASROC = true, Mk54 = true, Mk54ASW = true, Type53 = true, Mk48 = true}
D.MAX_IND_LV = (R.IndustryUpgrades and tonumber(R.IndustryUpgrades.MaxLevel)) or 5
D.MAX_SHOP_LV = (R.ShopUpgrades and tonumber(R.ShopUpgrades.MaxLevel)) or 10
D.MAX_PORT_LV = (R.TradeCatalog and tonumber(R.TradeCatalog.MaxLevel)) or 5

D.FALLBACK_ORDERS = {
    StandardFactory = {
        {id = "ConsumerGoods", displayName = "Consumer Goods", outputAttribute = "ConsumerGoodsStored", capacityAttribute = "ConsumerGoodsCapacity", defaultCapacity = 250, sellBatch = 10},
    },
    ["Car Factory"] = {
        {id = "CivilianCars", displayName = "Civilian Cars", outputAttribute = "CarsStored", capacityAttribute = "CarsStorageCapacity", defaultCapacity = 40, sellBatch = 5},
        {id = "ArmyTrucks", displayName = "Army Trucks", fleet = true},
    },
    ["Chemical Plant"] = {
        {id = "Chemicals", displayName = "Chemicals", outputAttribute = "ChemicalsStored", capacityAttribute = "ChemicalsStorageCapacity", defaultCapacity = 60, sellBatch = 10},
    },
    ["Aircraft Plant"] = {
        {id = "CivilianPlanes", displayName = "Civilian Planes", outputAttribute = "PlanesStored", capacityAttribute = "PlanesStorageCapacity", defaultCapacity = 10, sellBatch = 1},
    },
    ["Semiconductor Fabrication Plant"] = {
        {id = "Semiconductors", displayName = "Semiconductors", outputAttribute = "SemiconductorsStored", capacityAttribute = "SemiconductorsStorageCapacity", defaultCapacity = 40, sellBatch = 1},
    },
    ["Electronics Factory"] = {
        {id = "Electronics", displayName = "Electronics", outputAttribute = "ElectronicsStored", capacityAttribute = "ElectronicsStorageCapacity", defaultCapacity = 20, sellBatch = 1},
    },
    Foundry = {
        {id = "Silicon", displayName = "Silicon", outputAttribute = "SiliconStored", capacityAttribute = "SiliconStorageCapacity", defaultCapacity = 60, sellBatch = 10},
    },
    ["Motorparts Factory"] = {
        {id = "MotorParts", displayName = "Motor Parts", outputAttribute = "MotorPartsStored", capacityAttribute = "MotorPartsStorageCapacity", defaultCapacity = 60, sellBatch = 5},
    },
    ["Rubber Plant"] = {
        {id = "Rubber", displayName = "Rubber", outputAttribute = "RubberStored", capacityAttribute = "RubberStorageCapacity", defaultCapacity = 60, sellBatch = 10},
    },
    ["Plastics Manufactury"] = {
        {id = "Plastics", displayName = "Plastics", outputAttribute = "PlasticsStored", capacityAttribute = "PlasticsStorageCapacity", defaultCapacity = 60, sellBatch = 10},
    },
    ["Bauxite Mine"] = {
        {id = "Bauxite", displayName = "Bauxite", autoStart = true, outputAttribute = "BauxiteStored", capacityAttribute = "BauxiteStorageCapacity", defaultCapacity = 300, sellBatch = 25},
    },
    ["Copper Mine"] = {
        {id = "Copper", displayName = "Copper", autoStart = true, outputAttribute = "CopperStored", capacityAttribute = "CopperStorageCapacity", defaultCapacity = 300, sellBatch = 25},
    },
    ["Quartz Mine"] = {
        {id = "Quartz", displayName = "Quartz", autoStart = true, outputAttribute = "QuartzStored", capacityAttribute = "QuartzStorageCapacity", defaultCapacity = 300, sellBatch = 25},
    },
    ["Rare Metals Mine"] = {
        {id = "RareMetals", displayName = "Rare Metals", autoStart = true, outputAttribute = "RareMetalsStored", capacityAttribute = "RareMetalsStorageCapacity", defaultCapacity = 240, sellBatch = 5},
    },
    ["Gas Well"] = {
        {id = "NaturalGas", displayName = "Natural Gas", autoStart = true, outputAttribute = "NaturalGasStored", capacityAttribute = "NaturalGasStorageCapacity", defaultCapacity = 300, sellBatch = 25},
    },
}

D.FALLBACK_UPGRADEABLE = {
    SmallRefinery = true,
    MediumRefinery = true,
    Oilpump = true,
    ["Lumber Mill"] = true,
}

D.FALLBACK_PORT_NO_UPGRADE = {StarterDock = true, IslandContainerPort = true}
D.FALLBACK_PORT_NAMES = {
    SmallPort = "Small Port",
    MediumPort = "Medium Port",
    ContainerTerminal = "Container Port",
    StarterDock = "Wooden Dock",
    IslandContainerPort = "Island Container Port",
}
D.FALLBACK_PORT_RARE = {[3] = 30, [4] = 60, [5] = 120}
D.FALLBACK_PORT_COST_MULT = {[2] = 0.4, [3] = 0.8, [4] = 1.6, [5] = 3}

D.LAND_MISSILE_LAUNCHERS = {
    SRBMLauncher = true,
    IskanderLauncher = true,
    ["Hades Launcher"] = true,
    ["B-Strike1000Launcher"] = true,
    M270Launcher = true,
    ["ATACMS Cluster Launcher"] = true,
    ["Himars PrSM"] = true,
    ["Typhon Launcher"] = true,
    ["Blackbeard Launcher"] = true,
    ["B-STRIKE 2500 Launcher"] = true,
    ["B-STRIKE Hypersonic launcher"] = true,
    ["Dark Eagle Launcher"] = true,
    MRBMLauncher = true,
    HeavyMRBMLauncher = true,
    ["FP9 Pelican Launcher"] = true,
    ClusterBMLauncher = true,
    ["Hypersonic BM Launcher"] = true,
    ["Zircon Launcher"] = true,
    ["Shahed Launcher"] = true,
    ["Shahed-236 Launcher"] = true,
    ["Karrar Launcher"] = true,
    ["Geran-5 Launcher"] = true,
    ["Barracuda Launcher"] = true,
    ["Switchblade Launcher"] = true,
    ["LUCAS Launcher"] = true,
    ["Red Wolf Launcher"] = true,
    ["One Way Effector Rail"] = true,
    ["Veloce 330 Rail"] = true,
    ["Rodeur 330 Rail"] = true,
    ["GLCM Launcher"] = true,
    ["GLCM Ramp Launcher"] = true,
    ["FP-5 Flamingo Launcher"] = true,
    ["MdCN Launcher"] = true,
    ["AdminNuke Launcher"] = true,
    ["M51 Launcher"] = true,
    MissileSilo = true,
}

D.DRONE_LAUNCHERS = {
    ["Shahed Launcher"] = true,
    ["Shahed-236 Launcher"] = true,
    ["Karrar Launcher"] = true,
    ["Geran-5 Launcher"] = true,
    ["Barracuda Launcher"] = true,
    ["Switchblade Launcher"] = true,
    ["LUCAS Launcher"] = true,
    ["Red Wolf Launcher"] = true,
    ["One Way Effector Rail"] = true,
    ["Veloce 330 Rail"] = true,
    ["Rodeur 330 Rail"] = true,
}

D.SEPARATE_ENTRY_LAUNCHERS = {
    ["Typhon Launcher"] = true,
    ["Dark Eagle Launcher"] = true,
    ["Blackbeard Launcher"] = true,
    M270Launcher = true,
    ["ATACMS Cluster Launcher"] = true,
    ["Himars PrSM"] = true,
    ["GLCM Launcher"] = true,
}

D.DUAL_POINT2_LAUNCHERS = {
    ["Hades Launcher"] = true,
    ["B-Strike1000Launcher"] = true,
    ["B-STRIKE 2500 Launcher"] = true,
    ["B-STRIKE Hypersonic launcher"] = true,
    ["MdCN Launcher"] = true,
}

D.FALLBACK_WEAPON_COSTS = {
    -- Drones (Termurah -> Termahal)
    ["Shahed Launcher"] = 2200,
    ["Rodeur 330 Rail"] = 2200,
    ["Switchblade Launcher"] = 2200,
    ["LUCAS Launcher"] = 2200,
    ["Shahed-236 Launcher"] = 5000,
    ["Veloce 330 Rail"] = 5000,
    ["Red Wolf Launcher"] = 5000,
    ["Karrar Launcher"] = 8000,
    ["Geran-5 Launcher"] = 8000,
    ["Barracuda Launcher"] = 8000,
    ["One Way Effector Rail"] = 8000,
    -- Missiles (Termurah -> Termahal)
    SRBMLauncher = 12000,
    IskanderLauncher = 12000,
    ["GLCM Ramp Launcher"] = 15000,
    ["FP-5 Flamingo Launcher"] = 15000,
    MRBMLauncher = 18000,
    ["FP9 Pelican Launcher"] = 18000,
    ClusterBMLauncher = 20000,
    ["Hades Launcher"] = 24000,
    ["B-Strike1000Launcher"] = 24000,
    M270Launcher = 24000,
    ["MdCN Launcher"] = 30000,
    ["Himars PrSM"] = 36000,
    ["B-STRIKE 2500 Launcher"] = 36000,
    ["Hypersonic BM Launcher"] = 36000,
    ["Zircon Launcher"] = 36000,
    HeavyMRBMLauncher = 40000,
    ["ATACMS Cluster Launcher"] = 40000,
    ["GLCM Launcher"] = 60000,
    ["B-STRIKE Hypersonic launcher"] = 72000,
    ["Dark Eagle Launcher"] = 72000,
    MissileSilo = 120000,
    ["Typhon Launcher"] = 160000,
    ["Blackbeard Launcher"] = 160000,
    ["M51 Launcher"] = 250000,
    ["AdminNuke Launcher"] = 999999,
}

D.ordersCache = {}
D.upgradeableCache = {}
D.itemCache = {}
D.supportCatalog = {}
D.rigPosCache = {}

-- ============================================================
-- STATE
-- ============================================================
S.alive = true
S.minimized = false
S.sidebarCollapsed = false
S.uiScaleMode = "auto" -- "auto" | 0.55 | 0.68 | 0.82 | 1.0
S.uiCurrentScale = 1.0
S.toastSeq = 0
S.lastToastMsg = ""
S.lastToastAt = 0
S.mainTab = "served" -- "served" | "shop" | "factory" | "ports" | "combat" | "air" | "ad" | "rig" | "land" | "broken" | "dump"
S.srvSubTab = "rec"  -- "rec" | "own"
S.srvSortMode = "sup" -- "sup" | "cheap" | "worker"
S.shopOnlyUnmaxed = true
S.shopAutoEnabled = false
S.shopBusy = false
S.shopCancelReq = false
S.portOnlyUpgradeable = false
S.portAutoEnabled = false
S.portBusy = false
S.portCancelReq = false
S.portAutoCooldown = {}
S.cmbAutoEnabled = false
S.cmbBusy = false
S.cmbCancelReq = false
S.cmbTargetEnemyId = 0
S.cmbPriorityMode = "staged"   -- "staged" (Gudang->Pabrik->Industri) | "priority" | "power" | "spread"
S.cmbSelectMode = "all"        -- "all" | "drone" | "missile" | "custom"
S.cmbSelectedSet = {}          -- {[tpl] = true} untuk mode custom
S.cmbDropdownOpen = false
S.cmbDropdownOnlyOwned = false
S.cmbSpreadStuds = 24
S.cmbAutoCooldownUntil = 0
S.cmbLastServerReplyAt = 0
S.cmbPlotStreamAt = setmetatable({}, {__mode = "k"})
S.cmbHarassMainland = false
S.cmbHarassBusy = false
S.cmbHarassCooldownUntil = 0
S.cmbHarassStreamIdx = 1
S.cmbHarassLastStreamAt = 0
S.cmbHarassLastCount = 0
S.cmbHarassDrone = false
S.cmbHarassDroneBusy = false
S.cmbHarassDroneCooldownUntil = 0
S.cmbHarassDroneLastCount = 0
S.warStateEnemies = {}
S.warIncomingAttackers = {}
S.warIncomingCount = 0
S.warStateMobilising = false
S.warStateRaw = nil
S.warStateConnected = false
S.warLastReqAt = 0
S.warLastEnemyCount = 0
S.airSubTab = "strike"       -- "strike" | "loadout"
S.airZoneMode = "both"       -- "both" | "mainland" | "plot"
S.airTargetMode = "all"      -- "all" | "units" | "air"
S.airWeaponMode = "auto"     -- "auto" | "standoff" | "bomb" | "gun"
S.airAutoStrike = false
S.airMainlandPatrol = false
S.airPatrolMoveCd = setmetatable({}, {__mode = "k"})
S.airPatrolAttackCd = setmetatable({}, {__mode = "k"})
S.airPatrolReturnCd = setmetatable({}, {__mode = "k"})
S.airPatrolLastToggleAt = 0
S.airPatrolWpIdx = 0
S.airAutoRtb = true
S.airBusy = false
S.airCancelReq = false
S.airAutoCooldownUntil = 0
S.airRtbCooldownUntil = 0
S.airLastServerReplyAt = 0
S.airLoadoutKind = "F15E"
S.airCopiedLoadout = nil
S.airCopiedKind = nil
S.adAutoReload = false
S.adAutoMode = "empty" -- "empty" (0 ammo) | "any" (< max ammo)
S.adOnlyNeeds = false
S.adBusy = false
S.adCancelReq = false
S.adAutoCooldownUntil = 0
S.rigEnabled = false
S.rigAutoRepair = true
S.rigActiveShip = nil
S.rigReliefShip = nil
S.rigTargetZone = nil
S.rigManualZone = nil
S.rigPhase = "IDLE"
S.rigLastMoveAt = 0
S.rigLastReliefMoveAt = 0
S.rigLastFireAt = 0
S.rigLastModeAt = 0
S.rigBlockedCount = 0
S.rigReliefBlockedCount = 0
S.rigLastZoneId = nil
S.rigWeaponCooldown = setmetatable({}, {__mode = "k"})
S.rigDeployCooldown = setmetatable({}, {__mode = "k"})
S.rigReturningShips = setmetatable({}, {__mode = "k"})
S.rigShipLastPos = setmetatable({}, {__mode = "k"}) -- [shipModel] = {pos, at} (deteksi kapal macet/diam saat layar)
S.rigStreamScanning = false
S.rigLastStreamAt = 0
S.rigLastRenderAt = 0
S.rigStatusText = "Rig Conquest MATI. Aktifkan untuk mengirim 1 kapal terbaik ke 3 Oil Rig."
S.rigStatusColor = C.muted
S.landEnabled = false
S.landFilterMode = "all"       -- "all" | "deposits" | "zones"
S.landAutoRecruit = true       -- otomatis rekrut soldier termurah (RifleSquad) di Barracks
S.landHeliMission = setmetatable({}, {__mode = "k"})  -- [heliModel] = {siteId, pos, radius, dispatchedAt, hadAboard}
S.landHeliBoardCd = setmetatable({}, {__mode = "k"})   -- [heliModel] = nextBoardAt
S.landHeliWaitSince = setmetatable({}, {__mode = "k"}) -- [heliModel] = clock saat mulai tunggu squad ke-2
S.landHeliReturnCd = setmetatable({}, {__mode = "k"})  -- [heliModel] = nextReturnAt (anti-spam Return)
S.landHeliReturnTry = setmetatable({}, {__mode = "k"}) -- [heliModel] = hitungan percobaan Return/Land
S.landHeliDispatchCd = setmetatable({}, {__mode = "k"}) -- [heliModel] = nextUnloadAt (anti-spam Unload saat transisi Parked -> TakeOff)
S.landHeliLastPos = setmetatable({}, {__mode = "k"})    -- [heliModel] = {pos, at, distToBase} (deteksi heli kosong diam/hover di mode Flying)
S.landHeliHomeCache = setmetatable({}, {__mode = "k"})  -- [heliModel] = {base, spot, pos} (cache Helipad agar tidak hilang saat unstreamed)
S.landLastRenderAt = 0
S.landSquadPatrolCd = setmetatable({}, {__mode = "k"})    -- [squadModel] = nextPatrolAt
S.landSquadPatrolCycle = setmetatable({}, {__mode = "k"}) -- [squadModel] = hitungan siklus spiral (rotasi sudut)
S.landSquadLastPos = setmetatable({}, {__mode = "k"})     -- [squadModel] = {pos, at} (deteksi squad berhenti)
S.landRecentDrop = {}          -- [siteId] = expireClock (hindari 2 heli drop dobel di 1 titik)
S.landSiteLastDropAt = {}      -- [siteId] = clock terakhir kirim/drop (round-robin merata)
S.landSiteStreamCd = {}        -- [siteId] = nextStreamAt (anti-spam RequestStreamAroundAsync)
S.landZoneScanning = false
S.landLastZoneScanAt = 0
S.landManualSiteId = nil
S.landRecruitCd = 0
S.landOrderReqId = 90000
S.landStatusText = "Mainland Conquest (Helipad) MATI. Aktifkan untuk kirim heli (2 squad/heli) + keliling bunderan."
S.landStatusColor = C.muted
S.landSubTab = "heli"              -- "heli" | "ground"
S.landGroundEnabled = false        -- Sub-tab Pasukan Darat (maks 100 unit non-stop + rally 1 titik prioritas)
S.landTransportEnabled = true      -- Auto-Transport Laut (Besson-class / LCAC / RHIB) + Wajib Kawal (non-Wasp & non-Sub)
S.landGroundPhase = "IDLE"         -- "IDLE" | "COMBAT" | "RALLY" | "ASSAULT" | "CAPTURE" | "PATROL"
S.landGroundTargetKey = nil
S.landGroundTargetName = ""
S.landGroundTargetPos = nil
S.landGroundTargetPrio = 99
S.landGroundLockUntil = 0
S.landGroundRallyPos = nil
S.landGroundRallySince = 0
S.landGroundRallyPct = 0
S.landGroundEnemyCount = 0
S.landGroundPatrolIdx = 1
S.landGroundPatrolTickAt = 0
S.landGroundUnitHp = setmetatable({}, {__mode = "k"})         -- [model] = {hp, damagedUntil}
S.landGroundUnitOrderAt = setmetatable({}, {__mode = "k"})    -- [model] = {at, key, pos}
S.landGroundUnitLastPos = setmetatable({}, {__mode = "k"})    -- [model] = {pos, at}
S.landGroundUnitCycle = setmetatable({}, {__mode = "k"})      -- [model] = spiral cycle idx
S.landGroundUnitRingStep = setmetatable({}, {__mode = "k"})   -- [model] = step index 1..12 (anti-spam OrderUnits)
S.landGroundControlledSet = setmetatable({}, {__mode = "k"})  -- [model] = true saat dikendalikan Rally/Combat (anti-bentrok Helipad)
S.landGroundCount = 0
S.landGroundVehCount = 0
S.landGroundSqCount = 0
S.landGroundTotalMainland = 0
S.landGroundPlotCount = 0
S.landStorageStockTotal = 0
S.landTankDeployCd = 0
S.landLastOrderDiag = ""
S.landTransportState = setmetatable({}, {__mode = "k"})       -- [shipModel] = {phase, beachIdx, lastOrderAt, lastLoadAt, lastPos, lastPosAt, waitEscortSince}
S.landTransportBeachIdx = 1
S.landTransportCount = 0
S.landEscortCount = 0
S.landEscortOrderAt = setmetatable({}, {__mode = "k"})
S.landEscortLastPos = setmetatable({}, {__mode = "k"})
S.landEscortLastDest = setmetatable({}, {__mode = "k"})
S.landEscortPatrolAngle = 0
S.landBoardMissionCd = 0
S.landBeachStreamCd = 0
S.landGroundLastRenderAt = 0
S.landGroundStatusText = "Pasukan Darat Mainland MATI. Aktifkan untuk kontrol maks 100 unit non-stop + rally 1 titik + transport kawal kapal."
S.landGroundStatusColor = C.muted
S.autoStartEnabled = false
S.autoSellMode = "off" -- "off" | "factory" | "all"
S.autoSellKeepOne = false
S.autoSellCooldown = setmetatable({}, {__mode = "k"})
S.autoRepairEnabled = false
S.autoRepairCooldownUntil = 0
S.autoRepairModelCooldown = setmetatable({}, {__mode = "k"})
S.facBusy = false
S.facCancelReq = false
S.hqCategory = "All"
S.hqQtyText = "10"
S.hqSearchText = ""
S.hqPerItemQty = {}
S.hqAutoRemainEnabled = true
S.hqAutoQueue = {}
S.hqNextReqId = 1
S.hqPendingReqs = {}
S.hqAckQueues = setmetatable({}, {__mode = "k"})
S.hqBusy = false
S.hqCancelReq = false
S.hqClearConfirmUntil = 0
S.hqLastFailAt = 0
S.hqLastFailMsg = ""
S.hqFacFailAt = setmetatable({}, {__mode = "k"})
S.hqResultConnected = false
S.hqRefreshQueued = false
S.hqCatalogSource = ""
S.hqStatusText = "Each Order Goes To Whichever Of Your Factories Will Finish It First. Ketik angka di kotak produk -> otomatis antri!"
S.hqStatusColor = C.muted
S.rscAutoEnabled = false
S.rscMaxFunding = true
S.rscBusy = false
S.rscLastActionAt = 0
S.rscLastFundAt = 0
S.rscFilterMode = "all" -- "all" | "todo" | "done"
S.rscStatusText = "Siap. Aktifkan Auto-Research untuk riset otomatis dari Rank 1 sampai Rank 8."
S.rscStatusColor = C.muted
S.espEnabled = false
S.activeEsp = {}
S.connections = {}

-- ============================================================
-- GENERIC HELPERS
-- ============================================================
function F.getGuiParent()
    if type(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and hui then return hui end
    end
    local ok, core = pcall(function() return game:GetService("CoreGui") end)
    if ok and core then return core end
    return LocalPlayer:WaitForChild("PlayerGui")
end

function F.commas(n)
    local num = math.floor(tonumber(n) or 0)
    local s = tostring(num)
    local k
    repeat
        s, k = string.gsub(s, "^(-?%d+)(%d%d%d)", "%1,%2")
    until k == 0
    return s
end

function F.fmtVal(v)
    local t = typeof(v)
    if t == "Vector3" then
        return string.format("(%.1f, %.1f, %.1f)", v.X, v.Y, v.Z)
    elseif t == "number" then
        if v == math.floor(v) then return tostring(v) end
        return string.format("%.3f", v)
    end
    return tostring(v)
end

function F.sortedKeys(tbl)
    local keys = {}
    for k in pairs(tbl) do table.insert(keys, k) end
    table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
    return keys
end

function F.formatClock(sec)
    local s = math.max(0, math.floor(tonumber(sec) or 0))
    return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

function F.formatDuration(sec)
    local s = math.max(0, math.floor(tonumber(sec) or 0))
    if s < 60 then
        return tostring(s) .. "s"
    end
    local m = math.floor(s / 60)
    local r = s % 60
    if r == 0 then
        return tostring(m) .. "m"
    end
    return string.format("%dm %ds", m, r)
end

function F.make(className, props, parent)
    local inst = Instance.new(className)
    for k, v in pairs(props or {}) do inst[k] = v end
    if parent then inst.Parent = parent end
    return inst
end

function F.addCorner(p, r)
    return F.make("UICorner", {CornerRadius = UDim.new(0, r or 8)}, p)
end

function F.addStroke(p, col, th, tr)
    return F.make("UIStroke", {
        Color = col or Color3.fromRGB(55, 65, 81),
        Thickness = th or 1,
        Transparency = tr or 0,
    }, p)
end

function F.tween(obj, dur, props)
    if not obj or not R.TweenService then return end
    pcall(function()
        R.TweenService:Create(obj, TweenInfo.new(dur or 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
    end)
end

function F.makeBtn(parent, text, pos, size, bg, textSize)
    local b = F.make("TextButton", {
        Position = pos,
        Size = size,
        BackgroundColor3 = bg,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        TextSize = textSize or 11,
        TextColor3 = Color3.new(1, 1, 1),
        Text = text,
        AutoButtonColor = false,
        ClipsDescendants = true,
    }, parent)
    F.addCorner(b, 7)
    local st = F.addStroke(b, C.border, 1, 0.55)
    local ov = F.make("Frame", {
        Name = "_HoverOv",
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        ZIndex = b.ZIndex,
    }, b)
    F.addCorner(ov, 7)
    b:GetPropertyChangedSignal("ZIndex"):Connect(function()
        ov.ZIndex = b.ZIndex
    end)
    b.MouseEnter:Connect(function()
        F.tween(ov, 0.12, {BackgroundTransparency = 0.90})
        F.tween(st, 0.12, {Transparency = 0.15})
    end)
    b.MouseLeave:Connect(function()
        F.tween(ov, 0.14, {BackgroundTransparency = 1})
        F.tween(st, 0.14, {Transparency = 0.55})
    end)
    b.MouseButton1Down:Connect(function()
        F.tween(ov, 0.06, {BackgroundTransparency = 0.78})
    end)
    b.MouseButton1Up:Connect(function()
        F.tween(ov, 0.10, {BackgroundTransparency = 0.90})
    end)
    return b
end

function F.showToast(msg, col)
    if not S.alive or not UI.toastFrame or type(msg) ~= "string" or msg == "" then return end
    local now = os.clock()
    if msg == S.lastToastMsg and (now - S.lastToastAt) < 2.5 then return end
    S.lastToastMsg = msg
    S.lastToastAt = now
    S.toastSeq = S.toastSeq + 1
    local mySeq = S.toastSeq
    local accentCol = col or C.accent
    UI.toastLbl.Text = msg
    UI.toastBar.BackgroundColor3 = accentCol
    if UI.toastStroke then UI.toastStroke.Color = accentCol end
    UI.toastFrame.Visible = true
    UI.toastFrame.Position = UDim2.new(1, -12, 1, 44)
    F.tween(UI.toastFrame, 0.22, {Position = UDim2.new(1, -12, 1, -12)})
    task.delay(3.0, function()
        if S.alive and S.toastSeq == mySeq and UI.toastFrame then
            F.tween(UI.toastFrame, 0.22, {Position = UDim2.new(1, -12, 1, 48)})
            task.delay(0.24, function()
                if S.alive and S.toastSeq == mySeq and UI.toastFrame then
                    UI.toastFrame.Visible = false
                end
            end)
        end
    end)
end

function F.clearScroll(sf)
    for _, ch in ipairs(sf:GetChildren()) do
        if not ch:IsA("UIListLayout") then ch:Destroy() end
    end
end

-- ============================================================
-- GAME DATA LOOKUP HELPERS
-- ============================================================
function F.getItemInfo(tpl)
    local c = D.itemCache[tpl]
    if c ~= nil then return c ~= false and c or nil end
    local res = nil
    if R.BuildCatalog and R.BuildCatalog.GetItemByTemplateName then
        local ok, item = pcall(R.BuildCatalog.GetItemByTemplateName, tpl)
        if ok and item then res = item end
    end
    D.itemCache[tpl] = res or false
    return res
end

function F.getDisplayName(tpl)
    local it = F.getItemInfo(tpl)
    return (it and it.displayName) or tpl
end

function F.isShopUpgradeable(item)
    if not item or item.kind ~= "Building" or item.category ~= "Commercial" then
        return false
    end
    if R.ShopUpgrades and R.ShopUpgrades.IsUpgradeable then
        local ok, res = pcall(R.ShopUpgrades.IsUpgradeable, item)
        if ok then return res == true end
    end
    return item.effects ~= nil and (tonumber(item.effects.shopIncome) or 0) > 0
end

function F.getShopUpgradeCost(item, lv)
    if lv >= D.MAX_SHOP_LV or not item then return 0 end
    if R.ShopUpgrades and R.ShopUpgrades.Cost then
        local ok, c = pcall(R.ShopUpgrades.Cost, item, lv)
        if ok and type(c) == "number" then return c end
    end
    return math.max(math.floor((tonumber(item.cost) or 0) * 0.2 * ((lv + 1) ^ 1.35) / 5 + 0.5) * 5, 25)
end

function F.getShopTotalToMaxCost(item, lv)
    local sum = 0
    for l = lv, D.MAX_SHOP_LV - 1 do
        sum = sum + F.getShopUpgradeCost(item, l)
    end
    return sum
end

function F.getOrdersForTemplate(tpl)
    local cached = D.ordersCache[tpl]
    if cached ~= nil then return cached end
    local res = nil
    if R.FactoryOrders and R.FactoryOrders.ForTemplate then
        local ok, list = pcall(R.FactoryOrders.ForTemplate, tpl)
        if ok and type(list) == "table" and #list > 0 then res = list end
    end
    if not res then res = D.FALLBACK_ORDERS[tpl] or {} end
    D.ordersCache[tpl] = res
    return res
end

function F.getDefaultOrder(tpl)
    local list = F.getOrdersForTemplate(tpl)
    for _, ord in ipairs(list) do
        if not ord.autoStart and not ord.fleet then return ord end
    end
    for _, ord in ipairs(list) do
        if not ord.autoStart then return ord end
    end
    return nil
end

function F.isUpgradeableTemplate(tpl)
    local cached = D.upgradeableCache[tpl]
    if cached ~= nil then return cached end
    local res = false
    if R.IndustryUpgrades and R.IndustryUpgrades.IsUpgradeable then
        local ok, val = pcall(R.IndustryUpgrades.IsUpgradeable, tpl)
        if ok then res = val == true end
    else
        res = (D.FALLBACK_ORDERS[tpl] ~= nil) or (D.FALLBACK_UPGRADEABLE[tpl] == true)
    end
    D.upgradeableCache[tpl] = res
    return res
end

function F.getUpgradeLevel(model)
    return math.clamp(math.floor(tonumber(model:GetAttribute("IndustryUpgradeLevel")) or 0), 0, D.MAX_IND_LV)
end

function F.getOrderCapacity(model, ord)
    if not ord or not model then return 0 end
    local attrCap = ord.capacityAttribute and tonumber(model:GetAttribute(ord.capacityAttribute))
    if attrCap and attrCap > 0 then return attrCap end
    return tonumber(ord.defaultCapacity) or 0
end

function F.isOrderSellableFull(model, ord)
    if not model or not ord or ord.fleet or not ord.outputAttribute or not ord.sellBatch or ord.sellBatch <= 0 then
        return false, 0, 0
    end
    local stored = tonumber(model:GetAttribute(ord.outputAttribute)) or 0
    local cap = F.getOrderCapacity(model, ord)
    if cap <= 0 then return false, stored, cap end
    return (stored >= cap - 0.01 and stored >= ord.sellBatch), stored, cap
end

function F.getLauncherShotCount(model, tpl)
    if tpl == "MissileSilo" then
        return math.max(tonumber(model:GetAttribute("MirvWarheads")) or 4, 1)
    elseif tpl == "Typhon Launcher" or tpl == "Blackbeard Launcher" or tpl == "GLCM Launcher" then
        return math.clamp(tonumber(model:GetAttribute("RoundsLoadedStored")) or 4, 1, 4)
    elseif tpl == "M270Launcher" or tpl == "ATACMS Cluster Launcher" or tpl == "Himars PrSM" or tpl == "Dark Eagle Launcher" then
        return math.clamp(tonumber(model:GetAttribute("RoundsLoadedStored")) or 2, 1, 2)
    elseif D.DUAL_POINT2_LAUNCHERS[tpl] then
        return 2
    end
    return 1
end

-- Populate Citizens Served Catalog
do
    if R.BuildCatalog and type(R.BuildCatalog.Items) == "table" then
        for _, item in pairs(R.BuildCatalog.Items) do
            if type(item) == "table"
                and item.kind == "Building"
                and item.hiddenFromBuildMenu ~= true
                and item.effects
                and (tonumber(item.effects.citizenSupport) or 0) > 0 then
                local locked = R.ProgressionConfig and R.ProgressionConfig.IsDevelopmentLocked
                    and R.ProgressionConfig.IsDevelopmentLocked(LocalPlayer, item)
                if not locked then
                    local baseSup = tonumber(item.effects.citizenSupport) or 0
                    local canUp = R.ShopUpgrades and R.ShopUpgrades.IsUpgradeable and R.ShopUpgrades.IsUpgradeable(item) or false
                    local lv10Sup = (canUp and R.ShopUpgrades.Support) and R.ShopUpgrades.Support(item, D.MAX_SHOP_LV) or baseSup
                    table.insert(D.supportCatalog, {
                        id = item.id,
                        tpl = item.templateName or item.id,
                        name = item.displayName or item.id,
                        category = (item.category or "?") .. "/" .. (item.subcategory or "?"),
                        cost = tonumber(item.cost) or 0,
                        maint = tonumber(item.maintenanceCost) or 0,
                        workers = tonumber(item.workersRequired) or 0,
                        energy = tonumber(item.energyDemand) or 0,
                        minLvl = tonumber(item.minimumCityLevel) or 1,
                        baseSup = baseSup,
                        lv10Sup = lv10Sup,
                        canUp = canUp,
                        costPerSup = (tonumber(item.cost) or 0) / math.max(baseSup, 1),
                        item = item,
                    })
                end
            end
        end
    end
end

-- ============================================================
-- ESP & CAMERA HELPERS
-- ============================================================
function F.clearEsp()
    for _, inst in ipairs(S.activeEsp) do
        if inst and inst.Parent then pcall(function() inst:Destroy() end) end
    end
    table.clear(S.activeEsp)
    local pr = Workspace:FindFirstChild("PlacedRoads")
    if pr then
        for _, m in ipairs(pr:GetChildren()) do
            for _, ch in ipairs(m:GetChildren()) do
                if ch.Name == D.ESP_TAG then pcall(function() ch:Destroy() end) end
            end
        end
    end
end

function F.applyEsp(entries)
    F.clearEsp()
    if not S.espEnabled then return end
    for _, e in ipairs(entries) do
        local m = e.model
        if m and m.Parent then
            local col = (e.kind == "Destroyed" or e.kind == "BridgeDown") and C.bad
                or (e.kind == "OnFire") and Color3.fromRGB(249, 115, 22)
                or C.warn

            local hl = F.make("Highlight", {
                Name = D.ESP_TAG,
                Adornee = m,
                FillColor = col,
                OutlineColor = Color3.new(1, 1, 1),
                FillTransparency = 0.35,
                OutlineTransparency = 0,
                DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
            }, m)
            table.insert(S.activeEsp, hl)

            local bb = F.make("BillboardGui", {
                Name = D.ESP_TAG,
                Adornee = m,
                AlwaysOnTop = true,
                Size = UDim2.fromOffset(180, 44),
                StudsOffset = Vector3.new(0, 14, 0),
                MaxDistance = 5000,
            }, m)
            local lbl = F.make("TextLabel", {
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = Color3.fromRGB(15, 18, 25),
                BackgroundTransparency = 0.15,
                Font = Enum.Font.GothamBold,
                TextSize = 12,
                TextColor3 = col,
                Text = string.format("[%s]\n%s", e.label, e.name),
            }, bb)
            F.addCorner(lbl, 6)
            F.addStroke(lbl, col, 1.5, 0)
            table.insert(S.activeEsp, bb)
        end
    end
end

function F.focusPosition(pos)
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local rtsGui = pg and pg:FindFirstChild("RtsCameraGui")
    local focusEvt = rtsGui and rtsGui:FindFirstChild("FocusOn")
    if focusEvt and focusEvt:IsA("BindableEvent") then
        focusEvt:Fire(pos)
    end
    if LocalPlayer:GetAttribute("RtsCameraActive") ~= true then
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.CFrame = CFrame.new(pos + Vector3.new(0, 25, 18), pos)
        end
    end
end

function F.focusCameraOn(model)
    if not model or not model.Parent then return false end
    local ok, cf = pcall(function() return model:GetPivot() end)
    if not ok or not cf then return false end
    F.focusPosition(cf.Position)
    return true
end

-- ============================================================
-- BUILD MAIN WINDOW & ALL 7 PAGES (IN SEPARATE SCOPES)
-- ============================================================
do
    if type(getgenv) == "function" then
        local okEnv, env = pcall(getgenv)
        if okEnv and type(env) == "table" and type(env._BNC_ALLINONE_CLEANUP) == "function" then
            pcall(env._BNC_ALLINONE_CLEANUP)
        end
    end

    local parentGui = F.getGuiParent()
    for _, oldName in ipairs({D.GUI_NAME, "BNC_CitizensServedPanel", "BNC_FactoryBulkManager", "BNC_DestroyedFinder"}) do
        local prev = parentGui:FindFirstChild(oldName)
        if prev then pcall(function() prev:Destroy() end) end
    end

    UI.gui = F.make("ScreenGui", {
        Name = D.GUI_NAME,
        ResetOnSpawn = false,
        DisplayOrder = 50,
        IgnoreGuiInset = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, parentGui)

    -- Tombol Melayang (Floating Toggle Pill) untuk Mobile / Delta (pengganti RShift)
    UI.floatToggleBtn = F.make("TextButton", {
        Name = "BNC_FloatToggle",
        Position = UDim2.fromOffset(12, 54),
        Size = UDim2.fromOffset(58, 28),
        BackgroundColor3 = Color3.fromRGB(16, 25, 44),
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = C.text,
        Text = "BNC",
        AutoButtonColor = false,
        ZIndex = 100,
    }, UI.gui)
    F.addCorner(UI.floatToggleBtn, 14)
    F.addStroke(UI.floatToggleBtn, C.accent, 1.5, 0.15)

    UI.main = F.make("Frame", {
        Name = "Main",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(D.PANEL_W, D.PANEL_H),
        Position = UDim2.fromScale(0.5, 0.5),
        BackgroundColor3 = C.bg,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, UI.gui)
    F.addCorner(UI.main, 12)
    F.addStroke(UI.main, C.border, 1.2, 0.15)
    UI.mainScale = F.make("UIScale", {Name = "ResponsiveScale", Scale = 1}, UI.main)

    UI.header = F.make("Frame", {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, D.MINI_H),
        BackgroundColor3 = C.header,
        BorderSizePixel = 0,
    }, UI.main)
    F.addCorner(UI.header, 12)
    F.make("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(23, 34, 56)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(13, 20, 34)),
        }),
    }, UI.header)
    F.make("Frame", {
        Name = "HeaderLine",
        Position = UDim2.new(0, 0, 1, -1),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = C.border,
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
    }, UI.header)

    UI.sidebarToggleBtn = F.makeBtn(UI.header, "<", UDim2.new(0, 10, 0.5, -14), UDim2.fromOffset(28, 28), C.cardAlt, 13)

    UI.titleLbl = F.make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(46, 0),
        Size = UDim2.new(0, 240, 1, 0),
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Build & Conquer  v3.2",
    }, UI.header)

    UI.hdrPills = F.make("Frame", {
        Name = "HeaderPills",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 252, 0, 0),
        Size = UDim2.new(1, -372, 1, 0),
    }, UI.header)
    F.make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, UI.hdrPills)

    local function makeHdrPill(name, txt, col, width, order)
        local p = F.make("TextLabel", {
            Name = name,
            LayoutOrder = order,
            Size = UDim2.fromOffset(width, 24),
            BackgroundColor3 = Color3.fromRGB(16, 25, 42),
            BorderSizePixel = 0,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextColor3 = col,
            Text = txt,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, UI.hdrPills)
        F.addCorner(p, 6)
        F.addStroke(p, col, 1, 0.55)
        return p
    end

    UI.hdrMoneyPill = makeHdrPill("MoneyPill", "$0", C.good, 132, 1)
    UI.hdrWarPill = makeHdrPill("WarPill", "DAMAI", C.good, 96, 2)
    UI.hdrAfkPill = makeHdrPill("AfkPill", "AFK ON", Color3.fromRGB(56, 189, 248), 64, 3)

    UI.scaleBtn = F.makeBtn(UI.header, "Auto", UDim2.new(1, -114, 0.5, -14), UDim2.fromOffset(42, 28), C.cardAlt, 10)
    UI.minBtn = F.makeBtn(UI.header, "-", UDim2.new(1, -68, 0.5, -14), UDim2.fromOffset(28, 28), C.cardAlt, 15)
    UI.closeBtn = F.makeBtn(UI.header, "X", UDim2.new(1, -36, 0.5, -14), UDim2.fromOffset(28, 28), Color3.fromRGB(127, 29, 29), 14)

    UI.body = F.make("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, D.MINI_H),
        Size = UDim2.new(1, 0, 1, -D.MINI_H),
    }, UI.main)

    -- Left Vertical Sidebar Navigation (ke bawah sebelah kiri)
    UI.sidebar = F.make("Frame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, D.SIDEBAR_W, 1, 0),
        BackgroundColor3 = C.sidebar,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, UI.body)
    F.make("Frame", {
        Name = "SidebarDivider",
        Position = UDim2.new(1, -1, 0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = C.border,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
    }, UI.sidebar)

    UI.sidebarScroll = F.make("ScrollingFrame", {
        Name = "SidebarScroll",
        Position = UDim2.fromOffset(0, 6),
        Size = UDim2.new(1, -1, 1, -68),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = C.border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.fromOffset(0, 0),
    }, UI.sidebar)
    F.make("UIPadding", {
        PaddingLeft = UDim.new(0, 7),
        PaddingRight = UDim.new(0, 7),
        PaddingTop = UDim.new(0, 2),
        PaddingBottom = UDim.new(0, 8),
    }, UI.sidebarScroll)
    F.make("UIListLayout", {
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, UI.sidebarScroll)

    local function addSideCategory(title, order)
        return F.make("TextLabel", {
            LayoutOrder = order,
            Size = UDim2.new(1, 0, 0, 18),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold,
            TextSize = 9,
            TextColor3 = Color3.fromRGB(100, 116, 139),
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = "  " .. title,
        }, UI.sidebarScroll)
    end

    UI.navItems = {}
    local function makeSidebarBtn(tabKey, tagTxt, labelTxt, order)
        local b = F.make("TextButton", {
            Name = "Nav_" .. tabKey,
            LayoutOrder = order,
            Size = UDim2.new(1, 0, 0, 31),
            BackgroundColor3 = C.card,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ClipsDescendants = true,
        }, UI.sidebarScroll)
        F.addCorner(b, 7)
        local st = F.addStroke(b, C.border, 1, 0.72)

        local ov = F.make("Frame", {
            Name = "_HoverOv",
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.fromScale(1, 1),
        }, b)
        F.addCorner(ov, 7)

        local ind = F.make("Frame", {
            Name = "Indicator",
            Position = UDim2.new(0, 3, 0.5, -9),
            Size = UDim2.fromOffset(3, 18),
            BackgroundColor3 = C.accent,
            BorderSizePixel = 0,
            Visible = false,
        }, b)
        F.addCorner(ind, 2)

        local tagLbl = F.make("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(9, 0),
            Size = UDim2.new(0, 26, 1, 0),
            Font = Enum.Font.GothamBold,
            TextSize = 9,
            TextColor3 = C.muted,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = tagTxt,
        }, b)

        local lbl = F.make("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(36, 0),
            Size = UDim2.new(1, -82, 1, 0),
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextColor3 = C.muted,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = labelTxt,
        }, b)

        local badgeBg = F.make("Frame", {
            Name = "Badge",
            Position = UDim2.new(1, -44, 0.5, -9),
            Size = UDim2.fromOffset(39, 18),
            BackgroundColor3 = C.cardAlt,
            BorderSizePixel = 0,
            Visible = false,
        }, b)
        F.addCorner(badgeBg, 5)
        local badgeLbl = F.make("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Font = Enum.Font.GothamBold,
            TextSize = 9,
            TextColor3 = Color3.new(1, 1, 1),
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = "",
        }, badgeBg)

        b.MouseEnter:Connect(function()
            F.tween(ov, 0.12, {BackgroundTransparency = 0.91})
            if S.mainTab ~= tabKey then F.tween(st, 0.12, {Transparency = 0.30}) end
        end)
        b.MouseLeave:Connect(function()
            F.tween(ov, 0.14, {BackgroundTransparency = 1})
            if S.mainTab ~= tabKey then F.tween(st, 0.14, {Transparency = 0.72}) end
        end)
        b.MouseButton1Down:Connect(function()
            F.tween(ov, 0.06, {BackgroundTransparency = 0.80})
        end)
        b.MouseButton1Up:Connect(function()
            F.tween(ov, 0.10, {BackgroundTransparency = 0.91})
        end)

        UI.navItems[tabKey] = {
            btn = b, ind = ind, tagLbl = tagLbl, lbl = lbl,
            badgeBg = badgeBg, badgeLbl = badgeLbl, stroke = st,
        }
        return b
    end

    addSideCategory("EKONOMI", 1)
    UI.navServedBtn = makeSidebarBtn("served", "SRV", "Citizens", 2)
    UI.navShopBtn = makeSidebarBtn("shop", "SHP", "Shop Upg", 3)
    UI.navFactoryBtn = makeSidebarBtn("factory", "FAC", "Factory", 4)
    UI.navPortBtn = makeSidebarBtn("ports", "PRT", "Ports", 5)

    addSideCategory("MILITER & PERANG", 6)
    UI.navCombatBtn = makeSidebarBtn("combat", "MSL", "Missle", 7)
    UI.navAirBtn = makeSidebarBtn("air", "AIR", "Pesawat", 8)
    UI.navAdBtn = makeSidebarBtn("ad", "AD", "Air Def", 9)
    UI.navRigBtn = makeSidebarBtn("rig", "RIG", "Oil Rig", 10)
    UI.navLandBtn = makeSidebarBtn("land", "LND", "Mainland", 11)
    UI.navHqBtn = makeSidebarBtn("hq", "HQ", "Mil HQ", 12)
    UI.navRscBtn = makeSidebarBtn("research", "RSC", "Research", 13)

    addSideCategory("UTILITAS", 14)
    UI.navBrokenBtn = makeSidebarBtn("broken", "RSK", "Rusak", 15)
    UI.navDumpBtn = makeSidebarBtn("dump", "DMP", "City Dump", 16)

    -- Footer Sidebar (Live Auto Counter + 1-Klik Stop Semua Auto)
    UI.sidebarFooter = F.make("Frame", {
        Name = "SidebarFooter",
        Position = UDim2.new(0, 0, 1, -60),
        Size = UDim2.new(1, -1, 0, 60),
        BackgroundColor3 = Color3.fromRGB(10, 16, 28),
        BorderSizePixel = 0,
    }, UI.sidebar)
    F.make("Frame", {
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = C.border,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
    }, UI.sidebarFooter)
    UI.sidebarAutoLbl = F.make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(8, 5),
        Size = UDim2.new(1, -16, 0, 16),
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Auto Aktif: 0  |  RShift",
    }, UI.sidebarFooter)
    UI.stopAllAutoBtn = F.makeBtn(UI.sidebarFooter, "Stop Semua Auto", UDim2.fromOffset(8, 26), UDim2.new(1, -16, 0, 26), Color3.fromRGB(127, 29, 29), 10)

    -- Right Content Host (menampung seluruh 13 halaman secara utuh)
    UI.pagesHost = F.make("Frame", {
        Name = "PagesHost",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(D.SIDEBAR_W, 0),
        Size = UDim2.new(1, -D.SIDEBAR_W, 1, 0),
        ClipsDescendants = true,
    }, UI.body)

    local function makePage(name)
        return F.make("Frame", {Name = name, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false}, UI.pagesHost)
    end

    UI.pageServed = makePage("PageServed")
    UI.pageServed.Visible = true
    UI.pageShop = makePage("PageShop")
    UI.pageFactory = makePage("PageFactory")
    UI.pagePorts = makePage("PagePorts")
    UI.pageCombat = makePage("PageCombat")
    UI.pageAir = makePage("PageAir")
    UI.pageAd = makePage("PageAd")
    UI.pageRig = makePage("PageRig")
    UI.pageLand = makePage("PageLand")
    UI.pageHq = makePage("PageHq")
    UI.pageRsc = makePage("PageRsc")
    UI.pageBroken = makePage("PageBroken")
    UI.pageDump = makePage("PageDump")

    -- Floating Interactive Toast Notification (pojok kanan bawah)
    UI.toastFrame = F.make("Frame", {
        Name = "ToastNotification",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -12, 1, -12),
        Size = UDim2.fromOffset(330, 38),
        BackgroundColor3 = Color3.fromRGB(15, 23, 39),
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 60,
        ClipsDescendants = true,
    }, UI.main)
    F.addCorner(UI.toastFrame, 8)
    UI.toastStroke = F.addStroke(UI.toastFrame, C.accent, 1.2, 0.2)
    UI.toastBar = F.make("Frame", {
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, 4, 1, 0),
        BackgroundColor3 = C.accent,
        BorderSizePixel = 0,
        ZIndex = 61,
    }, UI.toastFrame)
    UI.toastLbl = F.make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 2),
        Size = UDim2.new(1, -18, 1, -4),
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
        TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "",
        ZIndex = 61,
    }, UI.toastFrame)
end

-- PAGE 1 UI: CITIZENS SERVED
do
    local card = F.make("Frame", {
        Position = UDim2.fromOffset(10, 4),
        Size = UDim2.new(1, -20, 0, 96),
        BackgroundColor3 = C.card,
        BorderSizePixel = 0,
    }, UI.pageServed)
    F.addCorner(card, 10)
    F.addStroke(card, C.border, 1, 0.4)

    local function makeStatBox(xScale, titleText)
        local box = F.make("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.new(xScale, 6, 0, 6),
            Size = UDim2.new(1 / 3, -12, 0, 52),
        }, card)
        F.make("TextLabel", {
            BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14),
            Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.muted,
            TextXAlignment = Enum.TextXAlignment.Left, Text = titleText,
        }, box)
        local val = F.make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 15), Size = UDim2.new(1, 0, 0, 20),
            Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = C.text,
            TextXAlignment = Enum.TextXAlignment.Left, Text = "-",
        }, box)
        local sub = F.make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 35), Size = UDim2.new(1, 0, 0, 14),
            Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.muted,
            TextXAlignment = Enum.TextXAlignment.Left, Text = "",
        }, box)
        return {val = val, sub = sub}
    end

    UI.statServed = makeStatBox(0, "SERVED / POP")
    UI.statShort = makeStatBox(1 / 3, "KURANG SERVED")
    UI.statHappy = makeStatBox(2 / 3, "HAPPINESS")

    local barBg = F.make("Frame", {
        Position = UDim2.new(0, 10, 1, -26), Size = UDim2.new(1, -20, 0, 10),
        BackgroundColor3 = Color3.fromRGB(15, 19, 26), BorderSizePixel = 0,
    }, card)
    F.addCorner(barBg, 5)
    UI.barFill = F.make("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.good, BorderSizePixel = 0}, barBg)
    F.addCorner(UI.barFill, 5)
    UI.barLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.new(0, 10, 1, -15), Size = UDim2.new(1, -20, 0, 13),
        Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left, Text = "Memuat data kota...",
    }, card)

    local subRow = F.make("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 106), Size = UDim2.new(1, -20, 0, 28)}, UI.pageServed)
    UI.srvRecBtn = F.makeBtn(subRow, "Bangunan Serve Citizens", UDim2.new(0, 0, 0, 0), UDim2.new(0.56, -3, 1, 0), C.accent, 11)
    UI.srvOwnBtn = F.makeBtn(subRow, "Punyamu (Audit)", UDim2.new(0.57, 0, 0, 0), UDim2.new(0.43, 0, 1, 0), C.card, 11)

    UI.srvSortRow = F.make("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 140), Size = UDim2.new(1, -20, 0, 24)}, UI.pageServed)
    F.make("TextLabel", {
        BackgroundTransparency = 1, Size = UDim2.fromOffset(52, 24),
        Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left, Text = "Urutkan:",
    }, UI.srvSortRow)
    UI.sortSupBtn = F.makeBtn(UI.srvSortRow, "Terbesar", UDim2.fromOffset(56, 0), UDim2.fromOffset(82, 24), C.accent, 11)
    UI.sortCheapBtn = F.makeBtn(UI.srvSortRow, "Termurah/Warga", UDim2.fromOffset(142, 0), UDim2.fromOffset(118, 24), C.card, 11)
    UI.sortWorkerBtn = F.makeBtn(UI.srvSortRow, "Hemat Worker", UDim2.fromOffset(264, 0), UDim2.fromOffset(104, 24), C.card, 11)

    UI.srvListFrame = F.make("ScrollingFrame", {
        Position = UDim2.fromOffset(10, 170), Size = UDim2.new(1, -20, 1, -180),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 5, ScrollBarImageColor3 = C.border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.fromOffset(0, 0),
    }, UI.pageServed)
    F.make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, UI.srvListFrame)
end

-- PAGE 2 UI: SHOP UPGRADES
do
    local card = F.make("Frame", {
        Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -20, 0, 92),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, UI.pageShop)
    F.addCorner(card, 10)
    F.addStroke(card, C.border, 1, 0.4)

    UI.shopSummaryLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18),
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left, Text = "Memindai toko & commercial...",
    }, card)
    UI.shopUpAllBtn = F.makeBtn(card, "Upgrade ALL +1 Lv", UDim2.new(0, 8, 0, 28), UDim2.new(0.5, -11, 0, 26), C.accent, 11)
    UI.shopMaxServedBtn = F.makeBtn(card, "Max ALL Serve Citizens", UDim2.new(0.5, 3, 0, 28), UDim2.new(0.5, -11, 0, 26), C.purple, 11)
    UI.shopFilterBtn = F.makeBtn(card, "Tampil: Belum Max", UDim2.new(0, 8, 0, 59), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)
    UI.shopAutoBtn = F.makeBtn(card, "Auto-Upg Served: OFF", UDim2.new(0.5, 3, 0, 59), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)

    local sBar = F.make("Frame", {
        Position = UDim2.fromOffset(10, 102), Size = UDim2.new(1, -20, 0, 26),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, UI.pageShop)
    F.addCorner(sBar, 7)
    UI.shopStatusLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -76, 1, 0),
        Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Siap. Semua Commercial belum Lv10 muncul di atas.",
    }, sBar)
    UI.shopCancelBtn = F.makeBtn(sBar, "Batal", UDim2.new(1, -62, 0.5, -10), UDim2.fromOffset(56, 20), C.bad, 10)
    UI.shopCancelBtn.Visible = false

    UI.shopListFrame = F.make("ScrollingFrame", {
        Position = UDim2.fromOffset(10, 134), Size = UDim2.new(1, -20, 1, -144),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 5, ScrollBarImageColor3 = C.border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.fromOffset(0, 0),
    }, UI.pageShop)
    F.make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, UI.shopListFrame)
end

-- PAGE 3 UI: FACTORY BULK MANAGER
do
    local card = F.make("Frame", {
        Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -20, 0, 123),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, UI.pageFactory)
    F.addCorner(card, 10)
    F.addStroke(card, C.border, 1, 0.4)

    UI.facSummaryLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18),
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left, Text = "Memindai pabrik...",
    }, card)
    UI.startAllBtn = F.makeBtn(card, "Start ALL Idle", UDim2.new(0, 8, 0, 28), UDim2.new(0.5, -11, 0, 26), C.accent, 11)
    UI.autoStartBtn = F.makeBtn(card, "Auto-Start Baru: OFF", UDim2.new(0.5, 3, 0, 28), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)
    UI.sellAllBtn = F.makeBtn(card, "Sell ALL Stok", UDim2.new(0, 8, 0, 59), UDim2.new(0.5, -11, 0, 26), Color3.fromRGB(22, 163, 74), 11)
    UI.upgAllBtn = F.makeBtn(card, "Upgrade ALL (+1 Lv)", UDim2.new(0.5, 3, 0, 59), UDim2.new(0.5, -11, 0, 26), C.purple, 11)
    UI.autoSellBtn = F.makeBtn(card, "Auto-Sell Penuh: OFF", UDim2.new(0, 8, 0, 90), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)
    UI.autoSellKeepBtn = F.makeBtn(card, "Mode: Habiskan (0)", UDim2.new(0.5, 3, 0, 90), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)

    local sBar = F.make("Frame", {
        Position = UDim2.fromOffset(10, 133), Size = UDim2.new(1, -20, 0, 26),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, UI.pageFactory)
    F.addCorner(sBar, 7)
    UI.facStatusLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -76, 1, 0),
        Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Siap. Klik tombol untuk jalankan massal.",
    }, sBar)
    UI.facCancelBtn = F.makeBtn(sBar, "Batal", UDim2.new(1, -62, 0.5, -10), UDim2.fromOffset(56, 20), C.bad, 10)
    UI.facCancelBtn.Visible = false

    UI.facListFrame = F.make("ScrollingFrame", {
        Position = UDim2.fromOffset(10, 165), Size = UDim2.new(1, -20, 1, -175),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 5, ScrollBarImageColor3 = C.border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.fromOffset(0, 0),
    }, UI.pageFactory)
    F.make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, UI.facListFrame)
end

-- PAGE 4 UI: TRADE PORTS
do
    local card = F.make("Frame", {
        Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -20, 0, 92),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, UI.pagePorts)
    F.addCorner(card, 10)
    F.addStroke(card, C.border, 1, 0.4)

    UI.portSummaryLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18),
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left, Text = "Memindai pelabuhan...",
    }, card)
    UI.portUpAllBtn = F.makeBtn(card, "Upgrade ALL +1 Lv", UDim2.new(0, 8, 0, 28), UDim2.new(0.5, -11, 0, 26), C.accent, 11)
    UI.portMaxAllBtn = F.makeBtn(card, "Max ALL Ports (Lv5)", UDim2.new(0.5, 3, 0, 28), UDim2.new(0.5, -11, 0, 26), C.purple, 11)
    UI.portFilterBtn = F.makeBtn(card, "Tampil: Semua Port", UDim2.new(0, 8, 0, 59), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)
    UI.portAutoBtn = F.makeBtn(card, "Auto-Upgrade Port: OFF", UDim2.new(0.5, 3, 0, 59), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)

    local sBar = F.make("Frame", {
        Position = UDim2.fromOffset(10, 102), Size = UDim2.new(1, -20, 0, 26),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, UI.pagePorts)
    F.addCorner(sBar, 7)
    UI.portStatusLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -76, 1, 0),
        Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Siap. Lv 3/4/5 butuh Rare Metals (30 / 60 / 120).",
    }, sBar)
    UI.portCancelBtn = F.makeBtn(sBar, "Batal", UDim2.new(1, -62, 0.5, -10), UDim2.fromOffset(56, 20), C.bad, 10)
    UI.portCancelBtn.Visible = false

    UI.portListFrame = F.make("ScrollingFrame", {
        Position = UDim2.fromOffset(10, 134), Size = UDim2.new(1, -20, 1, -144),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 5, ScrollBarImageColor3 = C.border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.fromOffset(0, 0),
    }, UI.pagePorts)
    F.make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, UI.portListFrame)
end

-- PAGE 5 UI: COMBAT MISSILES
do
    local card = F.make("Frame", {
        Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -20, 0, 185),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, UI.pageCombat)
    F.addCorner(card, 10)
    F.addStroke(card, C.bad, 1, 0.45)

    UI.cmbSummaryLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18),
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left, Text = "Memindai status perang & launcher...",
    }, card)
    UI.cmbFireBtn = F.makeBtn(card, "FIRE VOLLEY (Saat Perang)", UDim2.new(0, 8, 0, 28), UDim2.new(0.5, -11, 0, 26), C.bad, 11)
    UI.cmbAutoBtn = F.makeBtn(card, "Auto-Fire Perang: OFF", UDim2.new(0.5, 3, 0, 28), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)
    UI.cmbEnemyBtn = F.makeBtn(card, "Target: Semua Musuh", UDim2.new(0, 8, 0, 59), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)
    UI.cmbPrioBtn = F.makeBtn(card, "Prioritas: Gudang -> Pabrik -> Ind", UDim2.new(0.5, 3, 0, 59), UDim2.new(0.5, -11, 0, 26), C.accent, 11)
    UI.cmbFilterBtn = F.makeBtn(card, "Pilih Misil/Drone: Semua â–¼", UDim2.new(0, 8, 0, 90), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)
    UI.cmbSpreadBtn = F.makeBtn(card, "Sebar Target: 24 studs", UDim2.new(0.5, 3, 0, 90), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)
    UI.cmbHarassBtn = F.makeBtn(card, "Harass Mainland SRBM: OFF", UDim2.new(0, 8, 0, 121), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)
    UI.cmbHarassOnceBtn = F.makeBtn(card, "Volley SRBM Mainland (1x)", UDim2.new(0.5, 3, 0, 121), UDim2.new(0.5, -11, 0, 26), C.warn, 11)
    UI.cmbHarassDroneBtn = F.makeBtn(card, "Harass Mainland Drone: OFF", UDim2.new(0, 8, 0, 152), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)
    UI.cmbHarassDroneOnceBtn = F.makeBtn(card, "Volley Drone Mainland (1x)", UDim2.new(0.5, 3, 0, 152), UDim2.new(0.5, -11, 0, 26), Color3.fromRGB(217, 119, 6), 11)

    local sBar = F.make("Frame", {
        Position = UDim2.fromOffset(10, 195), Size = UDim2.new(1, -20, 0, 26),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, UI.pageCombat)
    F.addCorner(sBar, 7)
    UI.cmbStatusLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -76, 1, 0),
        Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Terkunci saat damai (Plot). Harass Mainland SRBM & Drone bisa jalan kapan saja.",
    }, sBar)
    UI.cmbCancelBtn = F.makeBtn(sBar, "Batal", UDim2.new(1, -62, 0.5, -10), UDim2.fromOffset(56, 20), C.bad, 10)
    UI.cmbCancelBtn.Visible = false

    UI.cmbListFrame = F.make("ScrollingFrame", {
        Position = UDim2.fromOffset(10, 227), Size = UDim2.new(1, -20, 1, -237),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 5, ScrollBarImageColor3 = C.border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.fromOffset(0, 0),
    }, UI.pageCombat)
    F.make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, UI.cmbListFrame)

    -- Dropdown Floating Panel: Pilih Misil & Drone (Termurah -> Termahal)
    UI.cmbDropdownPanel = F.make("Frame", {
        Name = "MissleDropdown",
        Position = UDim2.fromOffset(10, 124),
        Size = UDim2.new(1, -20, 1, -134),
        BackgroundColor3 = Color3.fromRGB(18, 23, 32),
        BorderSizePixel = 0,
        Active = true,
        Visible = false,
        ZIndex = 30,
    }, UI.pageCombat)
    F.addCorner(UI.cmbDropdownPanel, 10)
    F.addStroke(UI.cmbDropdownPanel, C.accent, 1.5, 0.1)

    local ddTop = F.make("Frame", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, 24), ZIndex = 31,
    }, UI.cmbDropdownPanel)
    UI.cmbDdAllBtn = F.makeBtn(ddTop, "Semua", UDim2.new(0, 0, 0, 0), UDim2.new(0.20, -3, 1, 0), C.accent, 10)
    UI.cmbDdDroneBtn = F.makeBtn(ddTop, "Drone", UDim2.new(0.20, 1, 0, 0), UDim2.new(0.20, -3, 1, 0), C.cardAlt, 10)
    UI.cmbDdMissileBtn = F.makeBtn(ddTop, "Misil", UDim2.new(0.40, 2, 0, 0), UDim2.new(0.20, -3, 1, 0), C.cardAlt, 10)
    UI.cmbDdNoneBtn = F.makeBtn(ddTop, "Kosong", UDim2.new(0.60, 3, 0, 0), UDim2.new(0.20, -3, 1, 0), C.cardAlt, 10)
    UI.cmbDdCloseBtn = F.makeBtn(ddTop, "Tutup â–²", UDim2.new(0.80, 4, 0, 0), UDim2.new(0.20, -4, 1, 0), C.bad, 10)
    UI.cmbDdAllBtn.ZIndex = 32; UI.cmbDdDroneBtn.ZIndex = 32; UI.cmbDdMissileBtn.ZIndex = 32
    UI.cmbDdNoneBtn.ZIndex = 32; UI.cmbDdCloseBtn.ZIndex = 32

    local ddSub = F.make("Frame", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 36), Size = UDim2.new(1, -16, 0, 22), ZIndex = 31,
    }, UI.cmbDropdownPanel)
    UI.cmbDdOwnedBtn = F.makeBtn(ddSub, "Tampil: Semua Tipe (Termurah -> Termahal)", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0), C.card, 10)
    UI.cmbDdOwnedBtn.ZIndex = 32

    UI.cmbDropdownScroll = F.make("ScrollingFrame", {
        Position = UDim2.fromOffset(8, 64), Size = UDim2.new(1, -16, 1, -72),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 5, ScrollBarImageColor3 = C.border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.fromOffset(0, 0), ZIndex = 31,
    }, UI.cmbDropdownPanel)
    F.make("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, UI.cmbDropdownScroll)
end

-- PAGE 6 UI: AIR / PESAWAT (STRIKE + LOADOUT MASSAL)
do
    local subBar = F.make("Frame", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -20, 0, 26),
    }, UI.pageAir)
    UI.airSubStrikeBtn = F.makeBtn(subBar, "Serang (Strike)", UDim2.new(0, 0, 0, 0), UDim2.new(0.5, -3, 1, 0), C.bad, 11)
    UI.airSubLoadoutBtn = F.makeBtn(subBar, "Loadout Massal", UDim2.new(0.5, 3, 0, 0), UDim2.new(0.5, -3, 1, 0), C.card, 11)

    -- Sub-page 1: Strike
    UI.airStrikeWrap = F.make("Frame", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, 0, 1, -34),
    }, UI.pageAir)
    local sCard = F.make("Frame", {
        Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 0, 186),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, UI.airStrikeWrap)
    F.addCorner(sCard, 10)
    F.addStroke(sCard, C.accent, 1, 0.45)

    UI.airSummaryLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18),
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Memindai skuadron pesawat & target musuh...",
    }, sCard)
    UI.airFireBtn = F.makeBtn(sCard, "SERANG SEKARANG", UDim2.new(0, 8, 0, 28), UDim2.new(0.5, -11, 0, 26), C.bad, 11)
    UI.airAutoBtn = F.makeBtn(sCard, "Auto-Strike: OFF", UDim2.new(0.5, 3, 0, 28), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)
    UI.airZoneBtn = F.makeBtn(sCard, "Zona: Mainland + Plot", UDim2.new(0, 8, 0, 59), UDim2.new(0.5, -11, 0, 26), C.accent, 11)
    UI.airTargetBtn = F.makeBtn(sCard, "Target: Unit + Plot", UDim2.new(0.5, 3, 0, 59), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)
    UI.airWeaponBtn = F.makeBtn(sCard, "Senjata: Otomatis", UDim2.new(0, 8, 0, 90), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)
    UI.airAutoRtbBtn = F.makeBtn(sCard, "Auto-RTB Habis: ON", UDim2.new(0.5, 3, 0, 90), UDim2.new(0.5, -11, 0, 26), C.good, 11)
    UI.airRtbAllBtn = F.makeBtn(sCard, "RTB Semua (Isi Ulang)", UDim2.new(0, 8, 0, 121), UDim2.new(0.5, -11, 0, 26), Color3.fromRGB(180, 83, 9), 11)
    UI.airAutoFireOnBtn = F.makeBtn(sCard, "AutoFire + Intercept ON", UDim2.new(0.5, 3, 0, 121), UDim2.new(0.5, -11, 0, 26), C.purple, 11)
    UI.airMainlandPatrolBtn = F.makeBtn(sCard, "Mainland Patrol (Pantai + Dalam): OFF", UDim2.new(0, 8, 0, 152), UDim2.new(1, -16, 0, 26), C.cardAlt, 11)

    local stBar = F.make("Frame", {
        Position = UDim2.fromOffset(10, 192), Size = UDim2.new(1, -20, 0, 26),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, UI.airStrikeWrap)
    F.addCorner(stBar, 7)
    UI.airStatusLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -76, 1, 0),
        Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Siap. Pesawat otomatis sebar target berbeda di Mainland & Plot perang.",
    }, stBar)
    UI.airCancelBtn = F.makeBtn(stBar, "Batal", UDim2.new(1, -62, 0.5, -10), UDim2.fromOffset(56, 20), C.bad, 10)
    UI.airCancelBtn.Visible = false

    UI.airListFrame = F.make("ScrollingFrame", {
        Position = UDim2.fromOffset(10, 224), Size = UDim2.new(1, -20, 1, -232),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 5, ScrollBarImageColor3 = C.border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.fromOffset(0, 0),
    }, UI.airStrikeWrap)
    F.make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, UI.airListFrame)

    -- Sub-page 2: Loadout Massal
    UI.airLoadoutWrap = F.make("Frame", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, 0, 1, -34),
        Visible = false,
    }, UI.pageAir)
    local lCard = F.make("Frame", {
        Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 0, 218),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, UI.airLoadoutWrap)
    F.addCorner(lCard, 10)
    F.addStroke(lCard, C.purple, 1, 0.45)

    UI.airLdSummaryLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18),
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Loadout Massal: hanya jet berstatus Parked yang bisa diubah.",
    }, lCard)
    UI.airLdKindBtn = F.makeBtn(lCard, "Tipe Jet: F-15E", UDim2.new(0, 8, 0, 28), UDim2.new(0.5, -11, 0, 26), C.accent, 11)
    UI.airLdRtbKindBtn = F.makeBtn(lCard, "RTB Semua Tipe Ini", UDim2.new(0.5, 3, 0, 28), UDim2.new(0.5, -11, 0, 26), Color3.fromRGB(180, 83, 9), 11)
    UI.airLdPresetGlideBtn = F.makeBtn(lCard, "Preset: Full JDAM-ER (1800)", UDim2.new(0, 8, 0, 59), UDim2.new(0.5, -11, 0, 26), C.good, 11)
    UI.airLdPresetHeavyBtn = F.makeBtn(lCard, "Preset: Heavy Bomb (GBU-31)", UDim2.new(0.5, 3, 0, 59), UDim2.new(0.5, -11, 0, 26), C.purple, 11)
    UI.airLdPresetAlbmBtn = F.makeBtn(lCard, "Preset: Standoff ALBM (F35B)", UDim2.new(0, 8, 0, 90), UDim2.new(0.5, -11, 0, 26), C.bad, 11)
    UI.airLdPresetCruiseBtn = F.makeBtn(lCard, "Preset: Standoff Cruise (F35B)", UDim2.new(0.5, 3, 0, 90), UDim2.new(0.5, -11, 0, 26), Color3.fromRGB(185, 28, 28), 11)
    UI.airLdPresetCapBtn = F.makeBtn(lCard, "Preset: Full Air-to-Air (CAP)", UDim2.new(0, 8, 0, 121), UDim2.new(0.5, -11, 0, 26), Color3.fromRGB(37, 99, 235), 11)
    UI.airLdPresetDefBtn = F.makeBtn(lCard, "Preset: Reset Default", UDim2.new(0.5, 3, 0, 121), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)
    UI.airLdCopyFirstBtn = F.makeBtn(lCard, "Copy Loadout Jet #1", UDim2.new(0, 8, 0, 152), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)
    UI.airLdApplyCopyBtn = F.makeBtn(lCard, "Apply Copy ke Semua Parkir", UDim2.new(0.5, 3, 0, 152), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)
    UI.airLdAllBestBtn = F.makeBtn(lCard, "SEMUA JET: Terbaik (Meta)", UDim2.new(0, 8, 0, 183), UDim2.new(0.34, -6, 0, 26), C.good, 10)
    UI.airLdAllEcoBtn = F.makeBtn(lCard, "SEMUA JET: Hemat (0 Stok)", UDim2.new(0.34, 2, 0, 183), UDim2.new(0.34, -4, 0, 26), C.accent, 10)
    UI.airLdAllPatrolBtn = F.makeBtn(lCard, "SEMUA JET: Patrol", UDim2.new(0.68, 2, 0, 183), UDim2.new(0.32, -10, 0, 26), C.purple, 10)

    local ldBar = F.make("Frame", {
        Position = UDim2.fromOffset(10, 224), Size = UDim2.new(1, -20, 0, 26),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, UI.airLoadoutWrap)
    F.addCorner(ldBar, 7)
    UI.airLdStatusLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -76, 1, 0),
        Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Pilih preset rekomendasi 1-klik (per jet / SEMUA JET) atau Copy loadout custom.",
    }, ldBar)
    UI.airLdCancelBtn = F.makeBtn(ldBar, "Batal", UDim2.new(1, -62, 0.5, -10), UDim2.fromOffset(56, 20), C.bad, 10)
    UI.airLdCancelBtn.Visible = false

    UI.airLoadoutListFrame = F.make("ScrollingFrame", {
        Position = UDim2.fromOffset(10, 256), Size = UDim2.new(1, -20, 1, -264),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 5, ScrollBarImageColor3 = C.border,
        AutomaticCanvasSize = Enum.AutomaticSize.None, CanvasSize = UDim2.fromOffset(0, 420),
        ClipsDescendants = true, Active = true,
    }, UI.airLoadoutWrap)
    F.make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, UI.airLoadoutListFrame)
end

-- PAGE 7 UI: AIR DEFENSE / INTERCEPTORS (IRON DOME, PATRIOT, ARROW 3, MOBILE SAM)
do
    local card = F.make("Frame", {
        Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -20, 0, 123),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, UI.pageAd)
    F.addCorner(card, 10)
    F.addStroke(card, C.good, 1, 0.45)

    UI.adSummaryLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18),
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Memindai baterai Air Defense (Iron Dome, Patriot, Arrow 3, dll.)...",
    }, card)
    UI.adReloadAllBtn = F.makeBtn(card, "Reload ALL Interceptors", UDim2.new(0, 8, 0, 28), UDim2.new(0.5, -11, 0, 26), C.good, 11)
    UI.adAutoReloadBtn = F.makeBtn(card, "Auto-Reload AD: OFF", UDim2.new(0.5, 3, 0, 28), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)
    UI.adEnableAllBtn = F.makeBtn(card, "Enable ALL Batteries", UDim2.new(0, 8, 0, 59), UDim2.new(0.5, -11, 0, 26), C.accent, 11)
    UI.adDisableAllBtn = F.makeBtn(card, "Disable ALL Batteries", UDim2.new(0.5, 3, 0, 59), UDim2.new(0.5, -11, 0, 26), C.bad, 11)
    UI.adAutoModeBtn = F.makeBtn(card, "Auto-Reload: Saat Kosong (0)", UDim2.new(0, 8, 0, 90), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)
    UI.adFilterBtn = F.makeBtn(card, "Tampil: Semua Baterai", UDim2.new(0.5, 3, 0, 90), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)

    local sBar = F.make("Frame", {
        Position = UDim2.fromOffset(10, 133), Size = UDim2.new(1, -20, 0, 26),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, UI.pageAd)
    F.addCorner(sBar, 7)
    UI.adStatusLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -76, 1, 0),
        Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Siap. Mencakup Iron Dome, Patriot, Arrow 3, S-350, SAMP/T & SAM Mobile.",
    }, sBar)
    UI.adCancelBtn = F.makeBtn(sBar, "Batal", UDim2.new(1, -62, 0.5, -10), UDim2.fromOffset(56, 20), C.bad, 10)
    UI.adCancelBtn.Visible = false

    UI.adListFrame = F.make("ScrollingFrame", {
        Position = UDim2.fromOffset(10, 165), Size = UDim2.new(1, -20, 1, -175),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 5, ScrollBarImageColor3 = C.border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.fromOffset(0, 0),
    }, UI.pageAd)
    F.make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, UI.adListFrame)
end

-- PAGE 6 UI: HANCUR / REPAIR
do
    local card = F.make("Frame", {
        Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -20, 0, 92),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, UI.pageBroken)
    F.addCorner(card, 10)
    F.addStroke(card, C.border, 1, 0.4)

    UI.brkSummaryLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18),
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left, Text = "Memindai...",
    }, card)
    UI.repairAllBtn = F.makeBtn(card, "Repair ALL", UDim2.new(0, 8, 0, 28), UDim2.new(0.46, -8, 0, 26), C.good, 11)
    UI.espBtn = F.makeBtn(card, "ESP Merah: OFF", UDim2.new(0.47, 0, 0, 28), UDim2.new(0.31, -4, 0, 26), C.cardAlt, 11)
    UI.brkRefreshBtn = F.makeBtn(card, "Scan", UDim2.new(0.79, 0, 0, 28), UDim2.new(0.21, -8, 0, 26), C.accent, 11)
    UI.autoRepairBtn = F.makeBtn(card, "Auto-Repair: OFF", UDim2.new(0, 8, 0, 59), UDim2.new(0.46, -8, 0, 26), C.cardAlt, 11)
    UI.brkAutoStatusLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.new(0.47, 2, 0, 59), Size = UDim2.new(0.53, -10, 0, 26),
        Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Auto-Repair mati.",
    }, card)

    UI.brkListFrame = F.make("ScrollingFrame", {
        Position = UDim2.fromOffset(10, 104), Size = UDim2.new(1, -20, 1, -114),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 5, ScrollBarImageColor3 = C.border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.fromOffset(0, 0),
    }, UI.pageBroken)
    F.make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, UI.brkListFrame)
end

-- PAGE 7 UI: CITY DUMP
do
    local card = F.make("Frame", {
        Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -20, 0, 72),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, UI.pageDump)
    F.addCorner(card, 10)
    F.addStroke(card, C.border, 1, 0.4)

    UI.dmpStatusLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18),
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left, Text = "Simpan kondisi kota lengkap ke Build_and_Conquer_City_Dump.txt",
    }, card)
    UI.dumpNowBtn = F.makeBtn(card, "Dump Kota ke File (.txt)", UDim2.new(0, 8, 0, 32), UDim2.new(1, -16, 0, 30), C.accent, 12)

    local infoCard = F.make("Frame", {
        Position = UDim2.fromOffset(10, 84), Size = UDim2.new(1, -20, 1, -94),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, UI.pageDump)
    F.addCorner(infoCard, 10)
    F.addStroke(infoCard, C.border, 1, 0.4)
    UI.dmpPreviewLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 10), Size = UDim2.new(1, -24, 1, -20),
        Font = Enum.Font.Code, TextSize = 12, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
        TextWrapped = true, Text = "Memuat ringkasan ekonomi...",
    }, infoCard)
end

-- PAGE 8 UI: RIG CONQUEST (1 KAPAL TERBAIK + RUTE PESISIR + HANDOVER HP<=50% / PELURU+TORPEDO HABIS)
do
    local card = F.make("Frame", {
        Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -20, 0, 114),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, UI.pageRig)
    F.addCorner(card, 10)
    F.addStroke(card, C.border, 1, 0.4)

    UI.rigSummaryLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18),
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Memindai Oil Rig & Armada Kapal...",
    }, card)
    UI.rigSubLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -20, 0, 16),
        Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Aturan: 1 kapal terbaik | Rute pesisir plot | Handover HP<=50% atau peluru+torpedo 0 | Auto-OFF jika tanpa pengganti",
    }, card)

    UI.rigToggleBtn = F.makeBtn(card, "Rig Conquest: OFF", UDim2.new(0, 8, 0, 46), UDim2.new(0.42, -8, 0, 28), C.cardAlt, 12)
    UI.rigAutoRepBtn = F.makeBtn(card, "Auto-Repair Port: ON", UDim2.new(0.43, 0, 0, 46), UDim2.new(0.32, -4, 0, 28), C.good, 10)
    UI.rigRecallBtn = F.makeBtn(card, "Recall Aktif", UDim2.new(0.76, 0, 0, 46), UDim2.new(0.24, -8, 0, 28), C.bad, 10)

    local sBar = F.make("Frame", {
        Position = UDim2.fromOffset(8, 80), Size = UDim2.new(1, -16, 0, 26),
        BackgroundColor3 = Color3.fromRGB(16, 20, 28), BorderSizePixel = 0,
    }, card)
    F.addCorner(sBar, 6)
    UI.rigStatusLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0),
        Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = S.rigStatusText,
    }, sBar)

    UI.rigListFrame = F.make("ScrollingFrame", {
        Position = UDim2.fromOffset(10, 124), Size = UDim2.new(1, -20, 1, -134),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 5, ScrollBarImageColor3 = C.border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.fromOffset(0, 0),
    }, UI.pageRig)
    F.make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, UI.rigListFrame)
end

-- PAGE 9 UI: MAINLAND CONQUEST (SUB-TAB 1: HELIPAD UDARA | SUB-TAB 2: PASUKAN DARAT 100 UNIT + TRANSPORT & KAWAL LAUT)
do
    local subBar = F.make("Frame", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -20, 0, 26),
    }, UI.pageLand)
    UI.landSubHeliBtn = F.makeBtn(subBar, "Helipad (Udara)", UDim2.new(0, 0, 0, 0), UDim2.new(0.5, -3, 1, 0), C.accent, 11)
    UI.landSubGroundBtn = F.makeBtn(subBar, "Pasukan Darat (100 Unit & Kawal)", UDim2.new(0.5, 3, 0, 0), UDim2.new(0.5, -3, 1, 0), C.card, 11)

    -- Sub-page 1: Helipad (Udara) — 100% utuh
    UI.landHeliWrap = F.make("Frame", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, 0, 1, -34),
        Visible = true,
    }, UI.pageLand)

    local card = F.make("Frame", {
        Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 0, 114),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, UI.landHeliWrap)
    F.addCorner(card, 10)
    F.addStroke(card, C.border, 1, 0.4)

    UI.landSummaryLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18),
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Memindai Mainland Deposits, Helipad & Barracks...",
    }, card)
    UI.landSubLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -20, 0, 16),
        Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Metode Helipad: Semua heli transport terbaik x2 soldier termurah -> belum diambil -> keliling bunderan + heli RTB",
    }, card)

    UI.landToggleBtn = F.makeBtn(card, "Mainland Helipad: OFF", UDim2.new(0, 8, 0, 46), UDim2.new(0.36, -6, 0, 28), C.cardAlt, 11)
    UI.landFilterBtn = F.makeBtn(card, "Target: Semua Mainland", UDim2.new(0.36, 2, 0, 46), UDim2.new(0.28, -4, 0, 28), C.accent, 10)
    UI.landAutoRecruitBtn = F.makeBtn(card, "Auto-Rekrut: ON", UDim2.new(0.64, 2, 0, 46), UDim2.new(0.20, -4, 0, 28), C.good, 10)
    UI.landRtbAllBtn = F.makeBtn(card, "RTB Heli", UDim2.new(0.84, 2, 0, 46), UDim2.new(0.16, -10, 0, 28), C.bad, 10)

    local sBar = F.make("Frame", {
        Position = UDim2.fromOffset(8, 80), Size = UDim2.new(1, -16, 0, 26),
        BackgroundColor3 = Color3.fromRGB(16, 20, 28), BorderSizePixel = 0,
    }, card)
    F.addCorner(sBar, 6)
    UI.landStatusLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0),
        Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = S.landStatusText,
    }, sBar)

    UI.landListFrame = F.make("ScrollingFrame", {
        Position = UDim2.fromOffset(10, 120), Size = UDim2.new(1, -20, 1, -128),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 5, ScrollBarImageColor3 = C.border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.fromOffset(0, 0),
    }, UI.landHeliWrap)
    F.make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, UI.landListFrame)

    -- Sub-page 2: Pasukan Darat (Maks 100 Unit Non-Stop + Rally 1 Titik Prioritas + Transport Besson/LCAC/RHIB + Kawal Non-Wasp/Non-Sub)
    UI.landGroundWrap = F.make("Frame", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, 0, 1, -34),
        Visible = false,
    }, UI.pageLand)

    local gCard = F.make("Frame", {
        Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 0, 140),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, UI.landGroundWrap)
    F.addCorner(gCard, 10)
    F.addStroke(gCard, C.good, 1, 0.45)

    UI.landGroundSummaryLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18),
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Memindai Pasukan Darat Mainland, Transport (Bensen Class/LCAC/RHIB) & Kapal Kawal...",
    }, gCard)
    UI.landGroundSubLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -20, 0, 16),
        Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Maks 100 unit non-stop | Gabung 1 titik prioritas saat baku hantam/musuh | Transport dikawal semua kapal kecuali Wasp & Sub",
    }, gCard)

    UI.landGroundToggleBtn = F.makeBtn(gCard, "Pasukan Darat: OFF", UDim2.new(0, 8, 0, 44), UDim2.new(0.34, -6, 0, 28), C.cardAlt, 11)
    UI.landTransportToggleBtn = F.makeBtn(gCard, "Transport + Kawal: ON", UDim2.new(0.34, 2, 0, 44), UDim2.new(0.32, -4, 0, 28), C.good, 10)
    UI.landGroundRallyNowBtn = F.makeBtn(gCard, "Paksa Rally", UDim2.new(0.66, 2, 0, 44), UDim2.new(0.17, -4, 0, 28), C.warn, 10)
    UI.landEscortRtbBtn = F.makeBtn(gCard, "RTB Kawal", UDim2.new(0.83, 2, 0, 44), UDim2.new(0.17, -10, 0, 28), C.bad, 10)

    local pBar = F.make("Frame", {
        Position = UDim2.fromOffset(8, 78), Size = UDim2.new(1, -16, 0, 24),
        BackgroundColor3 = Color3.fromRGB(20, 27, 40), BorderSizePixel = 0,
    }, gCard)
    F.addCorner(pBar, 6)
    F.addStroke(pBar, C.border, 1, 0.5)
    UI.landGroundPhaseLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0),
        Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.accent,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Fase: IDLE  |  Target Kunci: -  |  Musuh Darat Mainland: 0",
    }, pBar)

    local gsBar = F.make("Frame", {
        Position = UDim2.fromOffset(8, 108), Size = UDim2.new(1, -16, 0, 24),
        BackgroundColor3 = Color3.fromRGB(16, 20, 28), BorderSizePixel = 0,
    }, gCard)
    F.addCorner(gsBar, 6)
    UI.landGroundStatusLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0),
        Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = S.landGroundStatusText,
    }, gsBar)

    UI.landGroundListFrame = F.make("ScrollingFrame", {
        Position = UDim2.fromOffset(10, 146), Size = UDim2.new(1, -20, 1, -154),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 5, ScrollBarImageColor3 = C.border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.fromOffset(0, 0),
    }, UI.landGroundWrap)
    F.make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, UI.landGroundListFrame)
end

-- PAGE 12 UI: MILITARY HQ (MIRIP ORDERS IN-GAME + TEXTBOX ANGKA ONLY OTOMATIS ANTRI)
do
    local card = F.make("Frame", {
        Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -20, 0, 148),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, UI.pageHq)
    F.addCorner(card, 10)
    F.addStroke(card, C.border, 1, 0.4)

    UI.hqSummaryLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18),
        Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Military HQ  |  Memindai pabrik & antrian...",
    }, card)

    -- Row 1: Search Produk + Auto-Lanjut + Batal Sisa + Clear Antrian + Refresh
    UI.hqSearchBox = F.make("TextBox", {
        Name = "HqSearchBox",
        Position = UDim2.fromOffset(8, 28),
        Size = UDim2.new(0.42, -10, 0, 26),
        BackgroundColor3 = Color3.fromRGB(13, 19, 31),
        BorderSizePixel = 0,
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
        TextColor3 = C.text,
        PlaceholderColor3 = C.muted,
        PlaceholderText = "Cari nama produk (SRBM, PAC-2, Arrow...)",
        Text = "",
        ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, card)
    F.addCorner(UI.hqSearchBox, 6)
    F.addStroke(UI.hqSearchBox, C.border, 1, 0.45)
    F.make("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 6)}, UI.hqSearchBox)

    UI.hqAutoRemainBtn = F.makeBtn(card, "Auto-Lanjut: ON", UDim2.new(0.42, 2, 0, 28), UDim2.new(0.18, -4, 0, 26), C.good, 10)
    UI.hqStopAutoBtn = F.makeBtn(card, "Sisa: 0", UDim2.new(0.60, 2, 0, 28), UDim2.new(0.14, -4, 0, 26), C.cardAlt, 10)
    UI.hqClearAllBtn = F.makeBtn(card, "Clear Antrian", UDim2.new(0.74, 2, 0, 28), UDim2.new(0.15, -4, 0, 26), Color3.fromRGB(127, 29, 29), 10)
    UI.hqRefreshBtn = F.makeBtn(card, "Refresh", UDim2.new(0.89, 2, 0, 28), UDim2.new(0.11, -10, 0, 26), C.cardAlt, 10)

    -- Row 2: 8 Kategori Persis Military HQ In-Game (+ Semua)
    UI.hqCatBtns = {}
    local catWrap = F.make("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(8, 60),
        Size = UDim2.new(1, -16, 0, 52),
    }, card)
    for idx, cat in ipairs(D.HQ_CATEGORIES) do
        local isRow1 = (idx <= 5)
        local cols = isRow1 and 5 or 4
        local colIdx = isRow1 and (idx - 1) or (idx - 6)
        local yOff = isRow1 and 0 or 27
        local cb = F.makeBtn(
            catWrap,
            cat.label,
            UDim2.new(colIdx / cols, (colIdx == 0) and 0 or 2, 0, yOff),
            UDim2.new(1 / cols, (colIdx == 0) and -2 or -3, 0, 24),
            (cat.id == S.hqCategory) and C.accent or C.cardAlt,
            10
        )
        UI.hqCatBtns[cat.id] = cb
    end

    -- Row 3: Live Status / Hint Bar
    local sBar = F.make("Frame", {
        Position = UDim2.fromOffset(8, 117), Size = UDim2.new(1, -16, 0, 25),
        BackgroundColor3 = Color3.fromRGB(16, 20, 28), BorderSizePixel = 0,
    }, card)
    F.addCorner(sBar, 6)
    UI.hqStatusLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0),
        Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = S.hqStatusText,
    }, sBar)

    -- Scrollable Item List (reusable cached rows + explicit CanvasSize agar tidak pernah blank)
    UI.hqListFrame = F.make("ScrollingFrame", {
        Position = UDim2.fromOffset(10, 158), Size = UDim2.new(1, -20, 1, -164),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 5, ScrollBarImageColor3 = C.border,
        AutomaticCanvasSize = Enum.AutomaticSize.None, CanvasSize = UDim2.fromOffset(0, 0),
        ClipsDescendants = true, Active = true,
    }, UI.pageHq)
    UI.hqListLayout = F.make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, UI.hqListFrame)

    UI.hqEmptyLbl = F.make("TextLabel", {
        Name = "HqEmptyLbl",
        LayoutOrder = 999999,
        Size = UDim2.new(1, -6, 0, 36),
        BackgroundColor3 = C.card,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = C.muted,
        Text = "Tidak ada produk yang cocok dengan kategori / pencarian.",
        Visible = false,
    }, UI.hqListFrame)
    F.addCorner(UI.hqEmptyLbl, 7)

    UI.hqRows = {}
    UI.hqRowsBuilt = false
end

-- PAGE 13 UI: AUTO-RESEARCH (RANK 1 -> RANK 8 + CHECKLIST FUNDING MAKSIMAL)
do
    local card = F.make("Frame", {
        Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -20, 0, 152),
        BackgroundColor3 = C.card, BorderSizePixel = 0,
    }, UI.pageRsc)
    F.addCorner(card, 10)
    F.addStroke(card, C.purple, 1, 0.4)

    UI.rscSummaryLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18),
        Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Memindai Sloparms Research Office & pohon riset...",
    }, card)

    local barBg = F.make("Frame", {
        Position = UDim2.fromOffset(10, 27), Size = UDim2.new(1, -20, 0, 16),
        BackgroundColor3 = Color3.fromRGB(15, 20, 32), BorderSizePixel = 0,
    }, card)
    F.addCorner(barBg, 5)
    UI.rscBarFill = F.make("Frame", {
        Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.purple, BorderSizePixel = 0,
    }, barBg)
    F.addCorner(UI.rscBarFill, 5)
    UI.rscBarLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
        Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.text,
        Text = "Tidak ada riset berjalan",
    }, barBg)

    -- Row 1: Auto-Research Toggle + Checklist Funding Maksimal
    UI.rscAutoBtn = F.makeBtn(card, "Auto-Research (Awal->Akhir): OFF", UDim2.new(0, 8, 0, 49), UDim2.new(0.54, -10, 0, 28), C.cardAlt, 10)
    UI.rscFundCheckBtn = F.makeBtn(card, "[✓] Funding Maksimal: ON", UDim2.new(0.54, 2, 0, 49), UDim2.new(0.46, -10, 0, 28), C.good, 10)

    -- Row 2: Fund Max Sekarang + Filter + Refresh
    UI.rscFundNowBtn = F.makeBtn(card, "Fund Max Sekarang", UDim2.new(0, 8, 0, 82), UDim2.new(0.42, -6, 0, 26), C.purple, 10)
    UI.rscFilterBtn = F.makeBtn(card, "Tampil: Semua", UDim2.new(0.42, 2, 0, 82), UDim2.new(0.36, -4, 0, 26), C.cardAlt, 10)
    UI.rscRefreshBtn = F.makeBtn(card, "Refresh", UDim2.new(0.78, 2, 0, 82), UDim2.new(0.22, -10, 0, 26), C.cardAlt, 10)

    -- Row 3: Live Status Bar
    local sBar = F.make("Frame", {
        Position = UDim2.fromOffset(8, 114), Size = UDim2.new(1, -16, 0, 28),
        BackgroundColor3 = Color3.fromRGB(16, 20, 28), BorderSizePixel = 0,
    }, card)
    F.addCorner(sBar, 6)
    UI.rscStatusLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0),
        Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = S.rscStatusText,
    }, sBar)

    UI.rscListFrame = F.make("ScrollingFrame", {
        Position = UDim2.fromOffset(10, 162), Size = UDim2.new(1, -20, 1, -168),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 5, ScrollBarImageColor3 = C.border,
        AutomaticCanvasSize = Enum.AutomaticSize.None, CanvasSize = UDim2.fromOffset(0, 0),
        ClipsDescendants = true, Active = true,
    }, UI.pageRsc)
    F.make("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, UI.rscListFrame)
end

-- ============================================================
-- LIFECYCLE, ANTI-AFK, DRAGGING & REMOTE FEEDBACK
-- ============================================================
function F.setFacStatus(msg, col)
    UI.facStatusLbl.Text = msg; UI.facStatusLbl.TextColor3 = col or C.muted
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[Factory] " .. tostring(msg), col) end
end
function F.setShopStatus(msg, col)
    UI.shopStatusLbl.Text = msg; UI.shopStatusLbl.TextColor3 = col or C.muted
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[Shop] " .. tostring(msg), col) end
end
function F.setPortStatus(msg, col)
    UI.portStatusLbl.Text = msg; UI.portStatusLbl.TextColor3 = col or C.muted
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[Ports] " .. tostring(msg), col) end
end
function F.setCmbStatus(msg, col)
    UI.cmbStatusLbl.Text = msg; UI.cmbStatusLbl.TextColor3 = col or C.muted
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[Missle] " .. tostring(msg), col) end
end
function F.setAirStatus(msg, col)
    UI.airStatusLbl.Text = msg; UI.airStatusLbl.TextColor3 = col or C.muted
    UI.airLdStatusLbl.Text = msg; UI.airLdStatusLbl.TextColor3 = col or C.muted
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[Air] " .. tostring(msg), col) end
end
function F.setAdStatus(msg, col)
    UI.adStatusLbl.Text = msg; UI.adStatusLbl.TextColor3 = col or C.muted
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[AD] " .. tostring(msg), col) end
end
function F.setRigStatus(msg, col)
    S.rigStatusText = msg
    S.rigStatusColor = col or C.muted
    if UI.rigStatusLbl then
        UI.rigStatusLbl.Text = msg
        UI.rigStatusLbl.TextColor3 = col or C.muted
    end
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[Rig] " .. tostring(msg), col) end
end
function F.setLandStatus(msg, col)
    S.landStatusText = msg
    S.landStatusColor = col or C.muted
    if UI.landStatusLbl then
        UI.landStatusLbl.Text = msg
        UI.landStatusLbl.TextColor3 = col or C.muted
    end
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[Mainland] " .. tostring(msg), col) end
end
function F.setLandGroundStatus(msg, col)
    S.landGroundStatusText = msg
    S.landGroundStatusColor = col or C.muted
    if UI.landGroundStatusLbl then
        UI.landGroundStatusLbl.Text = msg
        UI.landGroundStatusLbl.TextColor3 = col or C.muted
    end
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[Darat] " .. tostring(msg), col) end
end
function F.setHqStatus(msg, col)
    S.hqStatusText = msg
    S.hqStatusColor = col or C.muted
    if UI.hqStatusLbl then
        UI.hqStatusLbl.Text = msg
        UI.hqStatusLbl.TextColor3 = col or C.muted
    end
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[Mil HQ] " .. tostring(msg), col) end
end
function F.setRscStatus(msg, col)
    S.rscStatusText = msg
    S.rscStatusColor = col or C.muted
    if UI.rscStatusLbl then
        UI.rscStatusLbl.Text = msg
        UI.rscStatusLbl.TextColor3 = col or C.muted
    end
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[Research] " .. tostring(msg), col) end
end

function F.cleanupAll()
    if not S.alive and not UI.gui then return end
    S.alive = false
    S.facCancelReq = true
    S.shopCancelReq = true
    S.portCancelReq = true
    S.cmbCancelReq = true
    S.cmbHarassMainland = false
    S.cmbHarassBusy = false
    S.airCancelReq = true
    S.adCancelReq = true
    S.hqCancelReq = true
    S.rscAutoEnabled = false
    S.rscBusy = false
    table.clear(S.hqAutoQueue)
    S.rigEnabled = false
    S.landEnabled = false
    S.landGroundEnabled = false
    S.airMainlandPatrol = false
    F.clearEsp()
    for _, c in ipairs(S.connections) do pcall(function() c:Disconnect() end) end
    table.clear(S.connections)
    if UI.gui then
        local g = UI.gui
        UI.gui = nil
        pcall(function() g:Destroy() end)
    end
end

if type(getgenv) == "function" then
    local okEnv, env = pcall(getgenv)
    if okEnv and type(env) == "table" then
        env._BNC_ALLINONE_CLEANUP = F.cleanupAll
    end
end

table.insert(S.connections, UI.gui.Destroying:Connect(function()
    F.cleanupAll()
end))

-- Anti-AFK otomatis aktif saat panel di-execute (tanpa tombol)
if VirtualUser then
    table.insert(S.connections, LocalPlayer.Idled:Connect(function()
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end))
end

if R.TradeResult then
    table.insert(S.connections, R.TradeResult.OnClientEvent:Connect(function(ok, msg)
        if type(msg) == "string" and msg ~= "" then
            F.setPortStatus("Server: " .. msg, ok == true and C.good or C.bad)
        end
    end))
end

if R.LandingResult then
    table.insert(S.connections, R.LandingResult.OnClientEvent:Connect(function(a1, a2)
        -- LandingResult di game mengirim (msgString, optionalShipModel)
        local msg = type(a1) == "string" and a1 or (type(a2) == "string" and a2 or "")
        local shipObj = typeof(a2) == "Instance" and a2 or (typeof(a1) == "Instance" and a1 or nil)
        if msg == "" then return end
        local lm = string.lower(msg)
        local isBeachFail = (string.find(lm, "beach", 1, true) or string.find(lm, "shore", 1, true) or string.find(lm, "land", 1, true))
            and (string.find(lm, "can't", 1, true) or string.find(lm, "cannot", 1, true) or string.find(lm, "no ", 1, true)
                or string.find(lm, "not ", 1, true) or string.find(lm, "block", 1, true) or string.find(lm, "fail", 1, true)
                or string.find(lm, "unable", 1, true) or string.find(lm, "too ", 1, true))
        if isBeachFail then
            local rotated = false
            if shipObj and S.landTransportState[shipObj] then
                local tst = S.landTransportState[shipObj]
                if tst.phase and string.find(tst.phase, "BASE", 1, true) then
                    tst.homeBeachIdx = ((tst.homeBeachIdx or 1) % 8) + 1
                    rotated = true
                else
                    tst.beachIdx = ((tst.beachIdx or 1) % 8) + 1
                    rotated = true
                end
            end
            if not rotated then
                S.landTransportBeachIdx = (S.landTransportBeachIdx % 8) + 1
            end
            if S.landGroundEnabled then
                F.setLandGroundStatus("Transport: " .. msg .. " (rotasi titik pantai)", C.warn)
            end
        elseif S.landGroundEnabled then
            local isErr = string.find(lm, "no ", 1, true) or string.find(lm, "not ", 1, true)
                or string.find(lm, "can't", 1, true) or string.find(lm, "cannot", 1, true) or string.find(lm, "need", 1, true)
            F.setLandGroundStatus("Transport: " .. msg, isErr and C.warn or C.accent)
        end
    end))
end

if R.TankDeployResult then
    table.insert(S.connections, R.TankDeployResult.OnClientEvent:Connect(function(ok, msg)
        local txt = tostring(msg or (ok and "Kendaraan dimuat ke transport!" or "Deploy storage ditolak"))
        if S.landGroundEnabled then
            F.setLandGroundStatus("Storage -> Transport: " .. txt, ok == true and C.good or C.warn)
        end
    end))
end

if R.RtsOrderResult then
    table.insert(S.connections, R.RtsOrderResult.OnClientEvent:Connect(function(res)
        if type(res) == "table" and S.landGroundEnabled then
            local mv = tonumber(res.moving) or 0
            local blk = tonumber(res.blocked) or 0
            local rsn = (type(res.reason) == "string" and res.reason ~= "") and (" (" .. res.reason .. ")") or ""
            S.landLastOrderDiag = string.format("Move:%d Blk:%d%s", mv, blk, rsn)
        end
    end))
end

if R.MissileResult then
    table.insert(S.connections, R.MissileResult.OnClientEvent:Connect(function(a1, a2)
        local msg = type(a2) == "string" and a2 or (type(a1) == "string" and a1 or nil)
        S.cmbLastServerReplyAt = os.clock()
        if msg and msg ~= "" then
            F.setCmbStatus("Server: " .. msg, (a1 == true) and C.good or C.bad)
            warn("[BNC_Combat] MissileResult:", tostring(a1), msg)
        end
    end))
end

if R.HeliResult then
    table.insert(S.connections, R.HeliResult.OnClientEvent:Connect(function(a1, a2)
        local msg = type(a2) == "string" and a2 or (type(a1) == "string" and a1 or nil)
        S.airLastServerReplyAt = os.clock()
        if msg and msg ~= "" then
            F.setAirStatus("Server: " .. msg, (a1 == true) and C.good or C.warn)
        end
    end))
end

if R.PatriotReloadResult then
    table.insert(S.connections, R.PatriotReloadResult.OnClientEvent:Connect(function(res)
        if type(res) ~= "table" then return end
        local started = tonumber(res.started) or 0
        if res.wait then
            F.setAdStatus("Server: Tunggu sebentar lalu coba reload lagi.", C.warn)
        elseif res.loading then
            F.setAdStatus("Server: Kota sedang sibuk, coba sebentar lagi.", C.warn)
        elseif started > 0 then
            F.setAdStatus(string.format("Server: Sedang reload %d baterai interceptor!", started), C.good)
        elseif (tonumber(res.waitingOnStock) or 0) > 0 then
            F.setAdStatus(string.format("Server: Stok interceptor kosong di gudang (%d baterai menunggu)!", tonumber(res.waitingOnStock)), C.bad)
        elseif (tonumber(res.busy) or 0) > 0 then
            F.setAdStatus(string.format("Server: %d baterai sedang dalam proses reload.", tonumber(res.busy)), C.accent)
        else
            F.setAdStatus("Server: Semua baterai interceptor sudah penuh!", C.good)
        end
    end))
end

function F.connectHqResult()
    if S.hqResultConnected or not R.MilitaryActionResult then return end
    S.hqResultConnected = true
    table.insert(S.connections, R.MilitaryActionResult.OnClientEvent:Connect(function(reqId, factory, ok, encodedQueue, msg)
        local req = S.hqPendingReqs[reqId]
        if not req then return end
        S.hqPendingReqs[reqId] = nil
        if typeof(factory) == "Instance" and req.factory == factory then
            S.hqAckQueues[factory] = {
                encoded = (typeof(encodedQueue) == "string") and encodedQueue or "",
                at = os.clock(),
            }
        end
        if not ok then
            local failMsg = (typeof(msg) == "string" and msg ~= "") and msg or "Order ditolak server"
            S.hqLastFailAt = os.clock()
            S.hqLastFailMsg = failMsg
            if typeof(factory) == "Instance" then
                S.hqFacFailAt[factory] = os.clock()
            end
            F.setHqStatus("Server: " .. failMsg, C.bad)
        elseif typeof(msg) == "string" and msg ~= "" then
            F.setHqStatus("Server: " .. msg, C.warn)
        end
        if S.alive and S.mainTab == "hq" and not S.hqRefreshQueued then
            S.hqRefreshQueued = true
            task.delay(0.2, function()
                S.hqRefreshQueued = false
                if S.alive and S.mainTab == "hq" then pcall(F.safeRender) end
            end)
        end
    end))
end
F.connectHqResult()

if R.ResearchResult then
    table.insert(S.connections, R.ResearchResult.OnClientEvent:Connect(function(ok, msg)
        if type(msg) == "string" and msg ~= "" then
            F.setRscStatus("Server: " .. msg, ok == true and C.good or C.bad)
        end
        if S.alive and S.mainTab == "research" then
            task.delay(0.15, function()
                if S.alive and S.mainTab == "research" then pcall(F.safeRender) end
            end)
        end
    end))
end

function F.resolvePlayerByWarName(rawName)
    if type(rawName) ~= "string" or rawName == "" then return nil end
    local needle = string.lower(rawName:match("^%s*(.-)%s*$") or "")
    if needle == "" then return nil end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local cn = string.lower(tostring(plr:GetAttribute("CountryName") or ""))
            local nm = string.lower(tostring(plr.Name or ""))
            local dn = string.lower(tostring(plr.DisplayName or ""))
            if (cn ~= "" and (cn == needle or string.find(needle, cn, 1, true)))
                or nm == needle or dn == needle
                or (nm ~= "" and string.find(needle, nm, 1, true)) then
                return plr
            end
        end
    end
    return nil
end

function F.requestWarStateIfNeeded(forceNow)
    F.ensureWarRemotes()
    if not R.WarAction then return end
    if Workspace:GetAttribute("WarMode") ~= "Wars" then return end
    local now = os.clock()
    local minGap = forceNow and 1.2 or 5.0
    if (now - (S.warLastReqAt or 0)) < minGap then return end
    S.warLastReqAt = now
    pcall(function() R.WarAction:FireServer("requestState") end)
end

function F.onWarSignalChanged(fromStateEvent)
    if not S.alive or not F.getWarEnemies then return end
    local enemies = F.getWarEnemies()
    local cnt = #enemies
    local prev = S.warLastEnemyCount or 0
    S.warLastEnemyCount = cnt

    local warLbl = string.upper(tostring(LocalPlayer:GetAttribute("WarRoomLabel") or ""))
    local warTone = string.lower(tostring(LocalPlayer:GetAttribute("WarRoomTone") or ""))
    if not fromStateEvent and Workspace:GetAttribute("WarMode") == "Wars" then
        if cnt == 0 and (warLbl == "AT WAR" or warLbl == "INCOMING" or warTone == "war") then
            F.requestWarStateIfNeeded(true)
        end
    end

    if cnt > 0 and prev == 0 then
        local names = {}
        for _, e in ipairs(enemies) do table.insert(names, e.name) end
        F.showToast("PERANG TERDETEKSI! Musuh: " .. table.concat(names, ", "), C.bad)
        S.cmbAutoCooldownUntil = 0
        if S.cmbAutoEnabled and not S.cmbBusy then
            task.spawn(function()
                if S.alive and S.cmbAutoEnabled and not S.cmbBusy then
                    pcall(F.fireCombatVolley, nil, true)
                end
            end)
        end
    elseif cnt > 0 and S.warIncomingCount > 0 and S.cmbAutoEnabled and not S.cmbBusy and os.clock() >= S.cmbAutoCooldownUntil then
        task.spawn(function()
            if S.alive and S.cmbAutoEnabled and not S.cmbBusy then
                pcall(F.fireCombatVolley, nil, true)
            end
        end)
    end
    pcall(F.safeRender)
end

function F.connectWarState()
    if S.warStateConnected or not R.WarState then return end
    S.warStateConnected = true
    table.insert(S.connections, R.WarState.OnClientEvent:Connect(function(payload)
        if type(payload) ~= "table" then return end
        S.warStateRaw = payload
        local list, mobilising = {}, false
        if type(payload.wars) == "table" then
            for _, w in pairs(payload.wars) do
                if type(w) == "table" then
                    local st = string.lower(tostring(w.state or ""))
                    if (st == "active" or st == "inprogress" or st == "ongoing") and type(w.sides) == "table" then
                        local wSideLow = string.lower(tostring(w.side or ""))
                        local oppKey = (wSideLow == "attacker") and "defender" or ((wSideLow == "defender") and "attacker" or nil)
                        if not oppKey then
                            -- Deteksi sisi lawan otomatis: cek sisi mana yang berisi LocalPlayer
                            local inAtk, inDef = false, false
                            local atkSide = w.sides.attacker or w.sides.Attacker
                            local defSide = w.sides.defender or w.sides.Defender
                            if type(atkSide) == "table" and type(atkSide.members) == "table" then
                                for _, mem in pairs(atkSide.members) do
                                    if type(mem) == "table" and tonumber(mem.userId or mem.id) == LocalPlayer.UserId then
                                        inAtk = true; break
                                    end
                                end
                            end
                            if not inAtk and type(defSide) == "table" and type(defSide.members) == "table" then
                                for _, mem in pairs(defSide.members) do
                                    if type(mem) == "table" and tonumber(mem.userId or mem.id) == LocalPlayer.UserId then
                                        inDef = true; break
                                    end
                                end
                            end
                            if inAtk then oppKey = "defender"
                            elseif inDef then oppKey = "attacker" end
                        end
                        local oppSide = oppKey and (w.sides[oppKey] or w.sides[oppKey == "attacker" and "Attacker" or "Defender"]) or nil
                        if type(oppSide) == "table" and type(oppSide.members) == "table" then
                            for _, mem in pairs(oppSide.members) do
                                if type(mem) == "table" then
                                    local uid = tonumber(mem.userId or mem.id)
                                    if uid and uid > 0 and uid ~= LocalPlayer.UserId then
                                        list[uid] = tostring(mem.name or ("Player #" .. uid))
                                    end
                                end
                            end
                        end
                    elseif st == "mobilising" or st == "regroup" then
                        mobilising = true
                    end
                end
            end
        end

        -- Tangkap penyerang langsung dari payload.incoming (RADAR WARNING misil musuh mengarah ke kita / sekutu!)
        local incCount = 0
        if type(payload.incoming) == "table" then
            local now = os.clock()
            for _, inc in pairs(payload.incoming) do
                if type(inc) == "table" then
                    incCount = incCount + 1
                    local uid = tonumber(inc.fromUserId or inc.attackerUserId or inc.senderUserId or inc.ownerUserId)
                    local fromName = tostring(inc.from or inc.attacker or "")
                    if (not uid or uid <= 0) and fromName ~= "" then
                        local matchedPlr = F.resolvePlayerByWarName(fromName)
                        if matchedPlr then uid = matchedPlr.UserId end
                    end
                    if uid and uid > 0 and uid ~= LocalPlayer.UserId then
                        S.warIncomingAttackers[uid] = {
                            name = (fromName ~= "" and fromName) or ("Player #" .. tostring(uid)),
                            expireAt = now + 180,
                        }
                    end
                end
            end
        end
        S.warIncomingCount = incCount
        S.warStateEnemies = list
        S.warStateMobilising = mobilising
        F.onWarSignalChanged(true)
    end))
end

function F.ensureWarRemotes()
    if not R.WarAction or not R.WarState then
        local wRem = ReplicatedStorage:FindFirstChild("WarRemotes")
        if wRem then
            if not R.WarAction then R.WarAction = wRem:FindFirstChild("Action") end
            if not R.WarState then R.WarState = wRem:FindFirstChild("State") end
        end
    end
    F.connectWarState()
end
F.ensureWarRemotes()

-- Live listeners atribut perang (0ms respon begitu perang mulai / diserang!)
do
    for _, attrName in ipairs({"WarEnemyUserIds", "WarRoomLabel", "WarRoomTone", "PvpEnabled"}) do
        table.insert(S.connections, LocalPlayer:GetAttributeChangedSignal(attrName):Connect(function()
            F.onWarSignalChanged(false)
        end))
    end
    table.insert(S.connections, Workspace:GetAttributeChangedSignal("WarMode"):Connect(function()
        F.requestWarStateIfNeeded(true)
        F.onWarSignalChanged(false)
    end))
    local function watchPlayerWarAttr(plr)
        if not plr or plr == LocalPlayer then return end
        table.insert(S.connections, plr:GetAttributeChangedSignal("WarEnemyUserIds"):Connect(function()
            F.onWarSignalChanged(false)
        end))
    end
    for _, plr in ipairs(Players:GetPlayers()) do watchPlayerWarAttr(plr) end
    table.insert(S.connections, Players.PlayerAdded:Connect(watchPlayerWarAttr))
end

function F.clampMainPosition()
    if not UI.main then return end
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    if vp.X <= 0 or vp.Y <= 0 then return end
    local sc = (UI.mainScale and UI.mainScale.Scale) or 1
    local curW = D.PANEL_W * sc
    local curH = (S.minimized and D.MINI_H or D.PANEL_H) * sc
    local p = UI.main.Position
    local cx = p.X.Scale * vp.X + p.X.Offset
    local cy = p.Y.Scale * vp.Y + p.Y.Offset
    local minX = math.min(vp.X * 0.5, curW * 0.5 + 6)
    local maxX = math.max(vp.X * 0.5, vp.X - curW * 0.5 - 6)
    local minY = math.min(vp.Y * 0.5, curH * 0.5 + 6)
    local maxY = math.max(vp.Y * 0.5, vp.Y - curH * 0.5 - 6)
    cx = math.clamp(cx, minX, maxX)
    cy = math.clamp(cy, minY, maxY)
    UI.main.Position = UDim2.fromOffset(math.floor(cx + 0.5), math.floor(cy + 0.5))
end

function F.updateResponsiveScale(recenter)
    if not UI.main or not UI.mainScale then return end
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    if vp.X <= 10 or vp.Y <= 10 then return end

    local isSmall = (vp.X < 940 or vp.Y < 680) or (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled)
    local marginX = isSmall and 24 or 36
    local marginY = isSmall and 26 or 40
    local fitW = math.max(vp.X - marginX, 240) / D.PANEL_W
    local fitH = math.max(vp.Y - marginY, 180) / D.PANEL_H
    local maxFit = math.clamp(math.min(fitW, fitH, 1.0), 0.36, 1.0)

    local targetScale
    if S.uiScaleMode == "auto" then
        -- Di HP / Delta, beri ruang bernapas ~92% agar tidak mentok tepi layar & mudah ditekan
        targetScale = isSmall and math.clamp(maxFit * 0.94, 0.36, 0.92) or maxFit
    else
        local desired = tonumber(S.uiScaleMode) or 0.75
        targetScale = math.clamp(math.min(desired, maxFit), 0.36, 1.0)
    end

    S.uiCurrentScale = targetScale
    UI.mainScale.Scale = targetScale
    if UI.scaleBtn then
        UI.scaleBtn.Text = (S.uiScaleMode == "auto")
            and string.format("A:%d%%", math.floor(targetScale * 100 + 0.5))
            or string.format("%d%%", math.floor(targetScale * 100 + 0.5))
    end

    if recenter then
        if isSmall then
            UI.main.Position = UDim2.fromOffset(math.floor(vp.X * 0.5), math.floor(vp.Y * 0.5))
        else
            local rightX = math.max(vp.X - (D.PANEL_W * targetScale * 0.5) - 20, D.PANEL_W * targetScale * 0.5 + 10)
            UI.main.Position = UDim2.fromOffset(math.floor(rightX), math.floor(vp.Y * 0.5))
        end
    else
        F.clampMainPosition()
    end
end

do
    local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
    table.insert(S.connections, UI.header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragInput = input
            dragStart = input.Position
            startPos = UI.main.Position
        end
    end))
    table.insert(S.connections, UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        local isMouseDrag = (dragInput and dragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
        local isTouchDrag = (dragInput and input == dragInput and input.UserInputType == Enum.UserInputType.Touch)
        if isMouseDrag or isTouchDrag then
            local delta = input.Position - dragStart
            UI.main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            F.clampMainPosition()
        end
    end))
    table.insert(S.connections, UserInputService.InputEnded:Connect(function(input)
        if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
            dragging = false
            dragInput = nil
        end
    end))

    -- Drag & Tap untuk Floating Toggle Pill (BNC) di Mobile/Delta & PC
    if UI.floatToggleBtn then
        local fDrag, fInput, fStart, fStartPos, fMoved = false, nil, nil, nil, false
        table.insert(S.connections, UI.floatToggleBtn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                fDrag = true
                fInput = input
                fStart = input.Position
                fStartPos = UI.floatToggleBtn.Position
                fMoved = false
            end
        end))
        table.insert(S.connections, UserInputService.InputChanged:Connect(function(input)
            if not fDrag then return end
            local isMouseDrag = (fInput and fInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
            local isTouchDrag = (fInput and input == fInput and input.UserInputType == Enum.UserInputType.Touch)
            if isMouseDrag or isTouchDrag then
                local delta = input.Position - fStart
                if math.abs(delta.X) > 6 or math.abs(delta.Y) > 6 then fMoved = true end
                if fMoved then
                    local cam = Workspace.CurrentCamera
                    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
                    local nx = math.clamp(fStartPos.X.Offset + delta.X, 4, math.max(4, vp.X - 64))
                    local ny = math.clamp(fStartPos.Y.Offset + delta.Y, 4, math.max(4, vp.Y - 34))
                    UI.floatToggleBtn.Position = UDim2.fromOffset(math.floor(nx), math.floor(ny))
                end
            end
        end))
        table.insert(S.connections, UserInputService.InputEnded:Connect(function(input)
            if fDrag and (input == fInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
                local wasTap = not fMoved
                fDrag = false
                fInput = nil
                if wasTap and UI.main then
                    UI.main.Visible = not UI.main.Visible
                    if UI.main.Visible then F.updateResponsiveScale(false) end
                end
            end
        end))
    end

    -- Auto-adapt ketika ukuran layar / orientasi HP berubah
    local camConn = nil
    local function bindCamViewport(cam)
        if camConn then pcall(function() camConn:Disconnect() end); camConn = nil end
        if cam then
            camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
                F.updateResponsiveScale(false)
            end)
            table.insert(S.connections, camConn)
        end
    end
    bindCamViewport(Workspace.CurrentCamera)
    table.insert(S.connections, Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
        bindCamViewport(Workspace.CurrentCamera)
        F.updateResponsiveScale(false)
    end))
    F.updateResponsiveScale(true)
end

-- ============================================================
-- SCANNERS: CITY, PORTS, COMBAT
-- ============================================================
function F.scanCity()
    local uid = LocalPlayer.UserId
    local ownedSupportMap, shopUpgGroups, factoryGroups, brokenEntries = {}, {}, {}, {}
    local repairableCount, repairAllCost = 0, 0
    local pr = Workspace:FindFirstChild("PlacedRoads")
    if not pr then return ownedSupportMap, shopUpgGroups, factoryGroups, brokenEntries, 0, 0 end

    for _, m in ipairs(pr:GetChildren()) do
        if m:IsA("Model") and m:GetAttribute("PlacementOwnerUserId") == uid then
            local tpl = m:GetAttribute("RoadTemplateName") or m.Name
            local item = F.getItemInfo(tpl)
            local underCon = m:GetAttribute("UnderConstruction") == true
            local destroyed = m:GetAttribute("Destroyed") == true
            local underRepair = m:GetAttribute("UnderRepair") == true
            local bridgeDown = m:GetAttribute("BridgeDown") == true
            local bridgeRepairAt = m:GetAttribute("BridgeRepairAt")
            local onFire = m:GetAttribute("OnFire") == true
            local hp = tonumber(m:GetAttribute("Health"))
            local maxHp = tonumber(m:GetAttribute("MaxHealth"))
            local damaged = (hp ~= nil and maxHp ~= nil and maxHp > 0 and hp < maxHp * 0.995)

            -- 1) Citizens Served & Shop Upgrades
            if item and item.kind == "Building" then
                local baseSup = item.effects and (tonumber(item.effects.citizenSupport) or 0) or 0
                if baseSup > 0 or item.category == "Commercial" then
                    local g = ownedSupportMap[tpl]
                    if not g then
                        g = {
                            tpl = tpl, name = item.displayName or tpl,
                            category = (item.category or "?") .. "/" .. (item.subcategory or "?"),
                            baseSup = baseSup, count = 0, okCount = 0, totalSup = 0, lvSum = 0,
                        }
                        ownedSupportMap[tpl] = g
                    end
                    local lv = tonumber(m:GetAttribute("ShopUpgradeLevel")) or 0
                    local active = not underCon and not destroyed and m:GetAttribute("Operational") ~= false
                    g.count = g.count + 1
                    g.lvSum = g.lvSum + lv
                    if active then
                        g.okCount = g.okCount + 1
                        local sup = baseSup
                        if baseSup > 0 and R.ShopUpgrades and R.ShopUpgrades.Support and R.ShopUpgrades.IsUpgradeable then
                            local okU, isU = pcall(R.ShopUpgrades.IsUpgradeable, item)
                            if okU and isU then
                                local okS, sv = pcall(R.ShopUpgrades.Support, item, lv)
                                if okS and type(sv) == "number" then sup = sv end
                            end
                        end
                        g.totalSup = g.totalSup + sup
                    end
                end

                if F.isShopUpgradeable(item) then
                    local sg = shopUpgGroups[tpl]
                    if not sg then
                        local maxLvSup = baseSup
                        if baseSup > 0 and R.ShopUpgrades and R.ShopUpgrades.Support then
                            local okM, mv = pcall(R.ShopUpgrades.Support, item, D.MAX_SHOP_LV)
                            if okM and type(mv) == "number" then maxLvSup = mv end
                        end
                        sg = {
                            tpl = tpl, item = item, name = item.displayName or tpl,
                            category = (item.category or "?") .. "/" .. (item.subcategory or "?"),
                            baseSup = baseSup, maxLvSup = maxLvSup,
                            count = 0, readyCount = 0, unmaxedCount = 0, minLv = D.MAX_SHOP_LV,
                            lvSum = 0, costNextStep = 0, costToMaxAll = 0,
                            sampleModel = nil, sampleUnmaxed = nil,
                        }
                        shopUpgGroups[tpl] = sg
                    end
                    sg.count = sg.count + 1
                    if not underCon and not destroyed then
                        sg.readyCount = sg.readyCount + 1
                        if not sg.sampleModel then sg.sampleModel = m end
                        local lv = math.clamp(math.floor(tonumber(m:GetAttribute("ShopUpgradeLevel")) or 0), 0, D.MAX_SHOP_LV)
                        sg.lvSum = sg.lvSum + lv
                        if lv < sg.minLv then sg.minLv = lv end
                        if lv < D.MAX_SHOP_LV then
                            sg.unmaxedCount = sg.unmaxedCount + 1
                            sg.costNextStep = sg.costNextStep + F.getShopUpgradeCost(item, lv)
                            sg.costToMaxAll = sg.costToMaxAll + F.getShopTotalToMaxCost(item, lv)
                            if not sg.sampleUnmaxed then sg.sampleUnmaxed = m end
                        end
                    end
                end
            end

            -- 2) Factories & Upgradeable Industries
            local orders = F.getOrdersForTemplate(tpl)
            local canUpg = F.isUpgradeableTemplate(tpl)
            if #orders > 0 or canUpg then
                local fg = factoryGroups[tpl]
                if not fg then
                    fg = {
                        tpl = tpl, name = F.getDisplayName(tpl), orders = orders,
                        defaultOrder = F.getDefaultOrder(tpl), canUpg = canUpg,
                        models = {}, readyModels = {}, idleModels = {}, upgradableModels = {},
                        runningCount = 0, buildingCount = 0, lvSum = 0,
                        storedTotal = 0, capacityTotal = 0, fullCount = 0,
                    }
                    factoryGroups[tpl] = fg
                end
                table.insert(fg.models, m)
                if underCon or destroyed then
                    fg.buildingCount = fg.buildingCount + 1
                else
                    table.insert(fg.readyModels, m)
                    local lv = F.getUpgradeLevel(m)
                    fg.lvSum = fg.lvSum + lv
                    if fg.canUpg and lv < D.MAX_IND_LV then table.insert(fg.upgradableModels, m) end
                    if fg.defaultOrder then
                        local activeOrd = m:GetAttribute("ActiveFactoryOrder") or ""
                        if activeOrd == "" then
                            table.insert(fg.idleModels, m)
                        else
                            fg.runningCount = fg.runningCount + 1
                        end
                    end
                    local primaryOrd = fg.orders[1]
                    if primaryOrd and primaryOrd.outputAttribute then
                        fg.storedTotal = fg.storedTotal + (tonumber(m:GetAttribute(primaryOrd.outputAttribute)) or 0)
                        fg.capacityTotal = fg.capacityTotal + F.getOrderCapacity(m, primaryOrd)
                    end
                    for _, ord in ipairs(fg.orders) do
                        local fullNow = F.isOrderSellableFull(m, ord)
                        if fullNow then
                            fg.fullCount = fg.fullCount + 1
                            break
                        end
                    end
                end
            end

            -- 3) Broken / Damaged / OnFire / BridgeDown
            if destroyed or bridgeDown or underRepair or onFire or damaged then
                local name = item and item.displayName or tpl
                local cost, kind, label, canRepair = 0, "Damaged", "", false
                if destroyed and not underRepair then
                    kind, label, canRepair = "Destroyed", "HANCUR", true
                    cost = item and math.floor((tonumber(item.cost) or 0) + 0.5) or 0
                    repairableCount = repairableCount + 1
                    repairAllCost = repairAllCost + cost
                elseif bridgeDown and bridgeRepairAt == nil then
                    kind, label, canRepair = "BridgeDown", "JEMBATAN PUTUS", true
                    cost = math.floor((tonumber(m:GetAttribute("BridgeRepairCost")) or 0) + 0.5)
                    repairableCount = repairableCount + 1
                    repairAllCost = repairAllCost + cost
                elseif underRepair or (bridgeDown and bridgeRepairAt ~= nil) then
                    kind, label = "Repairing", "SEDANG REPAIR"
                elseif onFire then
                    kind, label = "OnFire", "KEBAKARAN"
                else
                    kind, label = "Damaged", string.format("RUSAK %d%%", math.floor((hp / maxHp) * 100 + 0.5))
                end
                local posStr = "?"
                local okP, cf = pcall(function() return m:GetPivot() end)
                if okP and cf then posStr = string.format("(%.0f, %.0f)", cf.Position.X, cf.Position.Z) end
                table.insert(brokenEntries, {
                    model = m, tpl = tpl, name = name, kind = kind,
                    label = label, cost = cost, canRepair = canRepair, posStr = posStr,
                })
            end
        end
    end

    local prio = {Destroyed = 1, BridgeDown = 2, OnFire = 3, Repairing = 4, Damaged = 5}
    table.sort(brokenEntries, function(a, b)
        local pa, pb = prio[a.kind] or 9, prio[b.kind] or 9
        if pa ~= pb then return pa < pb end
        return a.name < b.name
    end)

    return ownedSupportMap, shopUpgGroups, factoryGroups, brokenEntries, repairableCount, repairAllCost
end

function F.scanPorts()
    local raw = LocalPlayer:GetAttribute("TradePorts")
    local decoded = {}
    if type(raw) == "string" and raw ~= "" then
        if R.TradeCatalog and R.TradeCatalog.DecodePorts then
            local ok, res = pcall(R.TradeCatalog.DecodePorts, raw)
            if ok and type(res) == "table" then decoded = res end
        else
            local ok, res = pcall(HttpService.JSONDecode, HttpService, raw)
            if ok and type(res) == "table" then decoded = res end
        end
    end

    local modelById = {}
    local pr = Workspace:FindFirstChild("PlacedRoads")
    if pr then
        local uid = LocalPlayer.UserId
        for _, m in ipairs(pr:GetChildren()) do
            if m:IsA("Model") and m:GetAttribute("PlacementOwnerUserId") == uid then
                local pid = m:GetAttribute("PlacementId")
                if type(pid) == "string" then modelById[pid] = m end
            end
        end
    end

    local seaEarned, totalShips = 0, 0
    local tsRaw = LocalPlayer:GetAttribute("TradeState")
    if type(tsRaw) == "string" and tsRaw ~= "" then
        local ok, ts = pcall(HttpService.JSONDecode, HttpService, tsRaw)
        if ok and type(ts) == "table" then
            seaEarned = tonumber(ts.sea) or 0
            totalShips = tonumber(ts.ships) or 0
        end
    end

    local ports = {}
    local upgCount, upgNextCostTotal, upgNextRareTotal = 0, 0, 0
    local nowSrv = Workspace:GetServerTimeNow()

    for _, p in ipairs(decoded) do
        local portDef = R.TradeCatalog and R.TradeCatalog.Ports and R.TradeCatalog.Ports[p.t] or nil
        local noUpg = (portDef and portDef.noUpgrade == true) or (D.FALLBACK_PORT_NO_UPGRADE[p.t] == true)
        local lv = tonumber(p.l) or 1
        local info = nil
        if R.TradeCatalog and R.TradeCatalog.PortInfo then
            local okI, iv = pcall(R.TradeCatalog.PortInfo, p.t, lv, p.q)
            if okI and type(iv) == "table" then info = iv end
        end
        local name = (info and info.name) or D.FALLBACK_PORT_NAMES[p.t] or F.getDisplayName(p.t)
        local item = F.getItemInfo(p.t)
        local baseCost = item and tonumber(item.cost) or (p.t == "SmallPort" and 25000 or 50000)

        local nextCost, nextRare = nil, 0
        local canUpg = (not noUpg) and (lv < D.MAX_PORT_LV) and (p.s ~= "building") and (p.s ~= "destroyed")
        if canUpg then
            if R.TradeCatalog and R.TradeCatalog.UpgradeCost then
                local ok, c = pcall(R.TradeCatalog.UpgradeCost, p.t, lv, baseCost)
                if ok and type(c) == "number" then nextCost = c end
            end
            if not nextCost then
                local mult = D.FALLBACK_PORT_COST_MULT[lv + 1] or 1
                nextCost = math.max(math.floor(baseCost * mult / 500 + 0.5) * 500, 500)
            end
            local rareTbl = (R.TradeCatalog and R.TradeCatalog.MainlandRareMetals) or D.FALLBACK_PORT_RARE
            nextRare = tonumber(rareTbl[lv + 1]) or 0
            upgCount = upgCount + 1
            upgNextCostTotal = upgNextCostTotal + nextCost
            upgNextRareTotal = upgNextRareTotal + nextRare
        end

        local statusMap = (R.TradeCatalog and R.TradeCatalog.StatusText) or {}
        local statusTxt = statusMap[p.s] or tostring(p.s or "?")
        if (p.s == "waiting" or p.s == "inbound" or p.s == "trading") and p.at then
            statusTxt = statusTxt .. " " .. F.formatClock(p.at - nowSrv)
        end

        table.insert(ports, {
            id = p.id, t = p.t, name = name, level = lv, status = p.s, statusTxt = statusTxt,
            noUpg = noUpg, canUpg = canUpg, nextCost = nextCost, nextRare = nextRare,
            containers = info and info.containers or 0, interval = info and info.interval or 0,
            model = modelById[p.id],
        })
    end

    table.sort(ports, function(a, b)
        if a.canUpg ~= b.canUpg then return a.canUpg end
        if a.noUpg ~= b.noUpg then return not a.noUpg end
        if a.level ~= b.level then return a.level < b.level end
        return a.name < b.name
    end)

    return ports, upgCount, upgNextCostTotal, upgNextRareTotal, seaEarned, totalShips
end

function F.findEnemyPlot(uid)
    local plotsFolder = Workspace:FindFirstChild("Plots")
    if not plotsFolder then return nil end
    for _, p in ipairs(plotsFolder:GetChildren()) do
        if p:IsA("BasePart") and p:GetAttribute("OwnerUserId") == uid then return p end
    end
    if R.PlotUtil and R.PlotUtil.GetOwnedPlot then
        local ok, pl = pcall(R.PlotUtil.GetOwnedPlot, uid)
        if ok and pl then return pl end
    end
    return nil
end

function F.getWarEnemies()
    F.ensureWarRemotes()
    local enemies, allied, seen = {}, {}, {}
    for idStr in string.gmatch(tostring(LocalPlayer:GetAttribute("AlliedUserIds") or ""), "%d+") do
        local n = tonumber(idStr)
        if n then allied[n] = true end
    end

    local function addEnemy(uid, plrObj, fallbackName)
        if not uid or uid <= 0 or uid == LocalPlayer.UserId or allied[uid] or seen[uid] then return end
        seen[uid] = true
        local plr = plrObj or Players:GetPlayerByUserId(uid)
        local country = plr and plr:GetAttribute("CountryName")
        local displayName = (type(country) == "string" and country ~= "")
            and (country .. " (" .. plr.Name .. ")")
            or (plr and plr.Name or fallbackName or ("Player #" .. tostring(uid)))
        table.insert(enemies, {userId = uid, name = displayName, player = plr, plot = F.findEnemyPlot(uid)})
    end

    -- 1. Sumber utama Wars: atribut WarEnemyUserIds pada LocalPlayer
    for idStr in string.gmatch(tostring(LocalPlayer:GetAttribute("WarEnemyUserIds") or ""), "%d+") do
        addEnemy(tonumber(idStr), nil, nil)
    end

    -- 2. Sumber WarRemotes.State (perang Active dari server WarRoom)
    for uid, name in pairs(S.warStateEnemies) do
        addEnemy(uid, nil, name)
    end

    -- 3. Sumber Incoming Missile Radar (penyerang aktif yang menembak ke kita / sekutu)
    local now = os.clock()
    for uid, info in pairs(S.warIncomingAttackers) do
        if type(info) == "table" and (info.expireAt or 0) > now then
            addEnemy(uid, nil, info.name)
        else
            S.warIncomingAttackers[uid] = nil
        end
    end

    -- 4. Cek balik atribut WarEnemyUserIds pada pemain lain (jika berisi UserId kita)
    local myIdStr = tostring(LocalPlayer.UserId)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local theirWar = tostring(plr:GetAttribute("WarEnemyUserIds") or "")
            if theirWar ~= "" then
                for idStr in string.gmatch(theirWar, "%d+") do
                    if idStr == myIdStr then
                        addEnemy(plr.UserId, plr, plr.Name)
                        break
                    end
                end
            end
        end
    end

    -- 5. Mode PvP (non-Wars): target setiap pemain PvP ON (sesuai client game: menembak otomatis aktifkan PvP kita)
    if Workspace:GetAttribute("WarMode") ~= "Wars" then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr:GetAttribute("PvpEnabled") == true then
                addEnemy(plr.UserId, plr, plr.Name)
            end
        end
    elseif #enemies == 0 then
        -- Jika label/tone WarRoom sudah AT WAR / INCOMING tapi daftar musuh masih kosong, paksa minta state ke server
        local wLbl = string.upper(tostring(LocalPlayer:GetAttribute("WarRoomLabel") or ""))
        local wTone = string.lower(tostring(LocalPlayer:GetAttribute("WarRoomTone") or ""))
        if wLbl == "AT WAR" or wLbl == "INCOMING" or wTone == "war" then
            F.requestWarStateIfNeeded(true)
        end
    end
    return enemies
end

function F.dumpCombatDebug()
    local lines = {}
    local function add(s) table.insert(lines, tostring(s)) end
    add("=== BNC COMBAT DEBUG DUMP ===")
    add("LocalPlayer : " .. LocalPlayer.Name .. " (" .. tostring(LocalPlayer.UserId) .. ")")
    add("WarMode     : " .. tostring(Workspace:GetAttribute("WarMode")))
    add("ColdFront   : Phase=" .. tostring(Workspace:GetAttribute("ColdFrontPhase"))
        .. " Alive=" .. tostring(Workspace:GetAttribute("ColdFrontEnemiesAlive"))
        .. " Participants=" .. tostring(Workspace:GetAttribute("ColdFrontParticipants")))
    add("WarRoomLabel: " .. tostring(LocalPlayer:GetAttribute("WarRoomLabel"))
        .. " | Tone=" .. tostring(LocalPlayer:GetAttribute("WarRoomTone")))
    add("WarEnemyIDs : '" .. tostring(LocalPlayer:GetAttribute("WarEnemyUserIds")) .. "'")
    add("AlliedIDs   : '" .. tostring(LocalPlayer:GetAttribute("AlliedUserIds")) .. "'")
    add("Self PvpOn  : " .. tostring(LocalPlayer:GetAttribute("PvpEnabled")))
    add("")
    add("--- LocalPlayer War/PvP/Combat Attrs ---")
    for _, k in ipairs(F.sortedKeys(LocalPlayer:GetAttributes())) do
        local kl = string.lower(k)
        if string.find(kl, "war", 1, true) or string.find(kl, "pvp", 1, true)
            or string.find(kl, "allied", 1, true) or string.find(kl, "enemy", 1, true)
            or string.find(kl, "missile", 1, true) or string.find(kl, "coldfront", 1, true) then
            add("  " .. k .. " = " .. tostring(LocalPlayer:GetAttribute(k)))
        end
    end
    add("")
    add("--- Players ---")
    for _, p in ipairs(Players:GetPlayers()) do
        local pl = F.findEnemyPlot(p.UserId)
        add(string.format("  %s (%d) | Country=%s | Pvp=%s | WarEnemyIDs='%s' | WarRoom=%s | Plot=%s",
            p.Name, p.UserId, tostring(p:GetAttribute("CountryName")),
            tostring(p:GetAttribute("PvpEnabled")), tostring(p:GetAttribute("WarEnemyUserIds")),
            tostring(p:GetAttribute("WarRoomLabel")), tostring(pl)))
    end
    add("")
    add("--- WarRemotes.State Raw ---")
    if S.warStateRaw then
        local okJ, j = pcall(function() return HttpService:JSONEncode(S.warStateRaw) end)
        add(okJ and j or tostring(S.warStateRaw))
    else
        add("(belum ada event WarRemotes.State diterima)")
    end
    add("")
    add("--- Detected Launchers ---")
    local groups, _, own, rdy, rdyShots = F.scanCombatLaunchers()
    add(string.format("TotalOwned=%d Ready=%d ReadyShots=%d", own, rdy, rdyShots))
    for k, g in pairs(groups) do
        add(string.format("  %s (%s): total=%d ready=%d shots=%d reload=%d noStock=%d",
            g.name, k, g.total, g.ready, g.shots, g.reloading, g.noStock))
    end
    local out = table.concat(lines, "\n")
    if type(writefile) == "function" then
        pcall(writefile, "Build_and_Conquer_Combat_Debug.txt", out)
    end
    print(out)
    return out
end

function F.getWeaponCost(tpl, isMobile, spec)
    if isMobile then
        if type(spec) == "table" and type(spec.production) == "table" and tonumber(spec.production.moneyCost) then
            return tonumber(spec.production.moneyCost)
        end
        return 18000
    end
    local it = F.getItemInfo(tpl)
    if it and tonumber(it.cost) and tonumber(it.cost) > 0 then
        return tonumber(it.cost)
    end
    return D.FALLBACK_WEAPON_COSTS[tpl] or 50000
end

function F.matchesWeaponFilter(tpl, isMobile)
    local mode = S.cmbSelectMode
    local isDrone = (not isMobile) and (D.DRONE_LAUNCHERS[tpl] == true)
    if mode == "all" then
        return isMobile or (D.LAND_MISSILE_LAUNCHERS[tpl] == true)
    elseif mode == "drone" then
        return isDrone
    elseif mode == "missile" then
        return (not isDrone) and (isMobile or D.LAND_MISSILE_LAUNCHERS[tpl] == true)
    else
        return S.cmbSelectedSet[tpl] == true
    end
end

function F.getWeaponCatalogLists(cmbGroups)
    local drones, missiles, seen = {}, {}, {}
    for tpl in pairs(D.LAND_MISSILE_LAUNCHERS) do
        seen[tpl] = true
        local g = cmbGroups and cmbGroups[tpl]
        local isDrone = D.DRONE_LAUNCHERS[tpl] == true
        local entry = {
            tpl = tpl,
            name = (g and g.name) or F.getDisplayName(tpl),
            cost = F.getWeaponCost(tpl, false, nil),
            isDrone = isDrone,
            isMobile = false,
            owned = g and g.total or 0,
            ready = g and g.ready or 0,
            shots = g and g.shots or 0,
        }
        if isDrone then table.insert(drones, entry) else table.insert(missiles, entry) end
    end
    -- Tambahkan Mobile Rocket Artillery yang terdeteksi (HIMARS / LARS-2 / dll.)
    if cmbGroups then
        for tpl, g in pairs(cmbGroups) do
            if not seen[tpl] and g.isMobile then
                seen[tpl] = true
                table.insert(missiles, {
                    tpl = tpl, name = g.name, cost = g.cost or 18000,
                    isDrone = false, isMobile = true,
                    owned = g.total or 0, ready = g.ready or 0, shots = g.shots or 0,
                })
            end
        end
    end
    local function sortCheap(a, b)
        if a.cost ~= b.cost then return a.cost < b.cost end
        return a.name < b.name
    end
    table.sort(drones, sortCheap)
    table.sort(missiles, sortCheap)
    return drones, missiles
end

function F.getFilterButtonSummary(cmbGroups)
    if S.cmbSelectMode == "all" then return "Pilih Misil/Drone: Semua"
    elseif S.cmbSelectMode == "drone" then return "Pilih: Semua Drone"
    elseif S.cmbSelectMode == "missile" then return "Pilih: Semua Misil" end
    local cnt, lastName = 0, nil
    for tpl, on in pairs(S.cmbSelectedSet) do
        if on then
            cnt = cnt + 1
            local g = cmbGroups and cmbGroups[tpl]
            lastName = (g and g.name) or F.getDisplayName(tpl)
        end
    end
    if cnt == 0 then return "Pilih Misil/Drone: (Kosong)"
    elseif cnt == 1 then return "Pilih: " .. tostring(lastName) end
    return "Pilih: " .. cnt .. " tipe dipilih"
end

function F.scanCombatLaunchers()
    local groups, readyList = {}, {}
    local totalOwned, totalReady, totalReadyShots, filteredReady, filteredShots = 0, 0, 0, 0, 0
    local uid = LocalPlayer.UserId
    local nowSrv = Workspace:GetServerTimeNow()

    -- 1. Stationary Missile & Drone Launchers (PlacedRoads -> LaunchMissileVolley)
    local pr = Workspace:FindFirstChild("PlacedRoads")
    if pr then
        for _, m in ipairs(pr:GetChildren()) do
            if m:IsA("Model") and m:GetAttribute("PlacementOwnerUserId") == uid then
                local tpl = m:GetAttribute("RoadTemplateName") or m.Name
                if D.LAND_MISSILE_LAUNCHERS[tpl] then
                    local underCon = m:GetAttribute("UnderConstruction") == true
                    local destroyed = m:GetAttribute("Destroyed") == true
                    local reloadUntil = tonumber(m:GetAttribute("ReloadingUntil"))
                    local loaded = m:GetAttribute("MissileLoaded") ~= false
                    local awaiting = m:GetAttribute("AwaitingMissileStock") == true
                    local isReady = (not underCon) and (not destroyed)
                        and (not reloadUntil or reloadUntil <= nowSrv)
                        and loaded and (not awaiting)

                    local shots = isReady and F.getLauncherShotCount(m, tpl) or 0
                    local g = groups[tpl]
                    if not g then
                        g = {
                            tpl = tpl, name = F.getDisplayName(tpl), isDrone = D.DRONE_LAUNCHERS[tpl] == true,
                            isMobile = false, cost = F.getWeaponCost(tpl, false, nil),
                            total = 0, ready = 0, reloading = 0, noStock = 0, shots = 0, readyModels = {},
                        }
                        groups[tpl] = g
                    end
                    g.total = g.total + 1
                    totalOwned = totalOwned + 1
                    if isReady then
                        g.ready = g.ready + 1
                        g.shots = g.shots + shots
                        local entry = {model = m, tpl = tpl, shots = shots, isMobile = false, cost = g.cost, isDrone = g.isDrone}
                        table.insert(g.readyModels, entry)
                        totalReady = totalReady + 1
                        totalReadyShots = totalReadyShots + shots
                        if F.matchesWeaponFilter(tpl, false) then
                            filteredReady = filteredReady + 1
                            filteredShots = filteredShots + shots
                            table.insert(readyList, entry)
                        end
                    elseif awaiting or not loaded then
                        g.noStock = g.noStock + 1
                    else
                        g.reloading = g.reloading + 1
                    end
                end
            end
        end
    end

    -- 2. Mobile Rocket Artillery (MilitaryTrucks: HIMARS / LARS-2 / dll -> LaunchHimars)
    local mt = Workspace:FindFirstChild("MilitaryTrucks")
    if mt and R.VehicleKinds and R.VehicleKinds.Find then
        for _, v in ipairs(mt:GetChildren()) do
            if v:IsA("Model") and v:GetAttribute("OwnerUserId") == uid and v:GetAttribute("Destroyed") ~= true then
                local vk = v:GetAttribute("VehicleKind")
                local okSpec, spec = pcall(R.VehicleKinds.Find, vk)
                if okSpec and type(spec) == "table" and type(spec.artillery) == "table" and not spec.gun then
                    local art = spec.artillery
                    local firing = v:GetAttribute("HimarsFiring") == true
                    local rawRockets = tonumber(v:GetAttribute("HimarsRockets"))
                    if rawRockets == nil then rawRockets = tonumber(art.rockets) or 1 end
                    local shots = art.area and math.min(rawRockets, 1) or rawRockets
                    local isReady = (not firing) and (shots > 0)
                    local key = "MOBILE:" .. tostring(vk)
                    local dispName = (spec.production and spec.production.displayName)
                        or (spec.testPanel and spec.testPanel.label) or tostring(vk)

                    local g = groups[key]
                    if not g then
                        g = {
                            tpl = key, name = dispName .. " [Mobile]", isDrone = false, isMobile = true,
                            cost = F.getWeaponCost(key, true, spec),
                            total = 0, ready = 0, reloading = 0, noStock = 0, shots = 0, readyModels = {},
                        }
                        groups[key] = g
                    end
                    g.total = g.total + 1
                    totalOwned = totalOwned + 1
                    if isReady then
                        g.ready = g.ready + 1
                        g.shots = g.shots + shots
                        local entry = {
                            model = v, tpl = key, shots = shots, isMobile = true,
                            cost = g.cost, isDrone = false,
                            range = tonumber(art.range) or 4000,
                            minRange = tonumber(art.minRange) or 0,
                        }
                        table.insert(g.readyModels, entry)
                        totalReady = totalReady + 1
                        totalReadyShots = totalReadyShots + shots
                        if F.matchesWeaponFilter(key, true) then
                            filteredReady = filteredReady + 1
                            filteredShots = filteredShots + shots
                            table.insert(readyList, entry)
                        end
                    elseif firing then
                        g.reloading = g.reloading + 1
                    else
                        g.noStock = g.noStock + 1
                    end
                end
            end
        end
    end

    -- Urutkan siap tembak dari Termurah -> Termahal (Drone dulu baru Misil)
    table.sort(readyList, function(a, b)
        if a.isDrone ~= b.isDrone then return a.isDrone end
        if (a.cost or 0) ~= (b.cost or 0) then return (a.cost or 0) < (b.cost or 0) end
        return tostring(a.tpl) < tostring(b.tpl)
    end)

    return groups, readyList, totalOwned, totalReady, totalReadyShots, filteredReady, filteredShots
end

function F.classifyTargetTier(tpl, item, priorityMode)
    local cat = item and item.category or ""
    local sub = item and item.subcategory or ""
    local low = string.lower(tostring(tpl or ""))

    local isDef = (sub == "AirDefense" or sub == "Missiles" or cat == "Military"
        or string.find(low, "patriot", 1, true) or string.find(low, "radar", 1, true)
        or string.find(low, "launcher", 1, true) or string.find(low, "silo", 1, true)
        or string.find(low, "s350", 1, true) or string.find(low, "sampt", 1, true)
        or string.find(low, "tamir", 1, true) or string.find(low, "arrow", 1, true)
        or string.find(low, "hq", 1, true))
    local isPow = (sub == "Energy" or sub == "Water"
        or string.find(low, "power", 1, true) or string.find(low, "nuclear", 1, true)
        or string.find(low, "substation", 1, true) or string.find(low, "water", 1, true))
    local isInd = (cat == "Industrial" or sub == "Naval" or sub == "Airport" or sub == "Government"
        or string.find(low, "refinery", 1, true) or string.find(low, "factory", 1, true)
        or string.find(low, "port", 1, true) or string.find(low, "city hall", 1, true))

    if priorityMode == "power" then
        return isPow and 1 or (isDef and 2 or (isInd and 3 or 4))
    elseif priorityMode == "spread" then
        return 1
    end
    return isDef and 1 or (isPow and 2 or (isInd and 3 or 4))
end

function F.classifyEnemyBuildingStage(model, tpl, item)
    local cat = item and tostring(item.category or "") or ""
    local disp = item and tostring(item.displayName or "") or ""
    local lowTpl = string.lower(tostring(tpl or ""))
    local lowDisp = string.lower(disp)
    local low = lowTpl .. " " .. lowDisp

    -- STAGE 1: GUDANG MILITER (Small/Medium/Large Military Warehouse + Military Car Storage / Armory)
    local isMilWarehouse = (tpl == "SmallMilitaryWarehouse" or tpl == "Medium Military Warehouse" or tpl == "MilitaryCarStorage")
        or (cat == "Military" and (string.find(low, "warehouse", 1, true) or string.find(low, "storage", 1, true) or string.find(low, "armory", 1, true)))
        or (string.find(low, "military", 1, true) and (string.find(low, "warehouse", 1, true) or string.find(low, "storage", 1, true) or string.find(low, "armory", 1, true)))
    if isMilWarehouse then
        local w = (string.find(low, "large", 1, true) and 300)
            or (string.find(low, "medium", 1, true) and 220)
            or (string.find(low, "small", 1, true) and 150)
            or 120
        return 1, w
    end

    -- STAGE 2: PABRIK MILITER (LargeMilitaryFactory, MilitaryFactory, Shipyard Drydock, dll. — dinamis via atribut queue!)
    local hasWeaponQueue = model and (model:GetAttribute("WeaponOrderQueue") ~= nil or model:GetAttribute("ActiveWeaponOrder") ~= nil or model:GetAttribute("WeaponProductionStatus") ~= nil)
    local isMilFactory = (tpl == "LargeMilitaryFactory" or tpl == "MilitaryFactory" or tpl == "Shipyard Drydock" or tpl == "EvilMilitaryFactory")
        or hasWeaponQueue
        or (string.find(low, "military", 1, true) and string.find(low, "factory", 1, true))
        or (string.find(low, "shipyard", 1, true) and string.find(low, "drydock", 1, true))
    if isMilFactory then
        local w = (tpl == "LargeMilitaryFactory" and 300)
            or (tpl == "Shipyard Drydock" and 240)
            or 180
        return 2, w
    end

    -- STAGE 3: SEMUA INDUSTRI (dinamis dari BuildCatalog, FactoryOrders, IndustryUpgrades, atribut pabrik, + fallback kata kunci)
    local hasIndAttr = model and (model:GetAttribute("ActiveFactoryOrder") ~= nil or model:GetAttribute("IndustryUpgradeLevel") ~= nil)
    local isIndCatalog = (cat == "Industrial" or cat == "Resources")
        or F.isUpgradeableTemplate(tpl)
        or (#F.getOrdersForTemplate(tpl) > 0)
        or hasIndAttr
    local isIndKeyword = string.find(low, "factory", 1, true)
        or string.find(low, "refinery", 1, true)
        or string.find(low, "steel", 1, true)
        or string.find(low, "oilpump", 1, true)
        or string.find(low, "oil pump", 1, true)
        or string.find(low, "oil storage", 1, true)
        or string.find(low, "fuel storage", 1, true)
        or string.find(low, "fuel depot", 1, true)
        or string.find(low, "chemical", 1, true)
        or string.find(low, "semiconductor", 1, true)
        or string.find(low, "electronic", 1, true)
        or string.find(low, "foundry", 1, true)
        or string.find(low, "motorparts", 1, true)
        or string.find(low, "rubber", 1, true)
        or string.find(low, "plastics", 1, true)
        or string.find(low, "mine", 1, true)
        or string.find(low, "gas well", 1, true)
        or string.find(low, "lumber mill", 1, true)
        or string.find(low, "aircraft plant", 1, true)
        or string.find(low, "car factory", 1, true)
        or string.find(low, "industrial", 1, true)
    -- Pastikan bukan bangunan sipil komersial yang kebetulan mengandung kata "steel" (misal Dark Steel Tower)
    if isIndCatalog or (isIndKeyword and cat ~= "Commercial" and cat ~= "Residential" and cat ~= "Services") then
        local w = (item and tonumber(item.cost)) or 100
        return 3, w
    end

    -- STAGE 4: BANGUNAN LAIN (Fallback hanya setelah Gudang Militer + Pabrik Militer + Industri hancur semua)
    local tier4 = F.classifyTargetTier(tpl, item, "priority")
    return 4, (5 - tier4) * 100000 + ((item and tonumber(item.cost)) or 0)
end

function F.streamEnemyPlotsForVolley(targetEnemies, forceStream)
    if not LocalPlayer.RequestStreamAroundAsync then return end
    local now = os.clock()
    for _, e in ipairs(targetEnemies) do
        local plot = e.plot or F.findEnemyPlot(e.userId)
        if plot and plot:IsA("BasePart") then
            local lastAt = S.cmbPlotStreamAt[plot] or 0
            if forceStream or (now - lastAt) >= 6.0 then
                S.cmbPlotStreamAt[plot] = now
                local pts = {plot.Position}
                local ox = math.max(plot.Size.X * 0.28, 60)
                local oz = math.max(plot.Size.Z * 0.28, 60)
                if plot.Size.X >= 180 or plot.Size.Z >= 180 then
                    table.insert(pts, (plot.CFrame * CFrame.new(ox, 0, oz)).Position)
                    table.insert(pts, (plot.CFrame * CFrame.new(-ox, 0, oz)).Position)
                    table.insert(pts, (plot.CFrame * CFrame.new(ox, 0, -oz)).Position)
                    table.insert(pts, (plot.CFrame * CFrame.new(-ox, 0, -oz)).Position)
                end
                for _, pt in ipairs(pts) do
                    if not S.alive or S.cmbCancelReq then return end
                    pcall(function() LocalPlayer:RequestStreamAroundAsync(pt, 0.85) end)
                end
            end
        end
    end
end

function F.collectEnemyTargets(targetEnemies, priorityMode, minSpacing, neededCount)
    local enemySet = {}
    for _, e in ipairs(targetEnemies) do enemySet[e.userId] = true end

    local candidates = {}
    local buckets = {[1] = {}, [2] = {}, [3] = {}, [4] = {}}
    local pr = Workspace:FindFirstChild("PlacedRoads")
    if pr then
        for _, m in ipairs(pr:GetChildren()) do
            if m:IsA("Model") and enemySet[m:GetAttribute("PlacementOwnerUserId")] then
                if m:GetAttribute("Destroyed") ~= true and m:GetAttribute("UnderConstruction") ~= true then
                    local tpl = m:GetAttribute("RoadTemplateName") or m.Name
                    local item = F.getItemInfo(tpl)
                    if not item or item.kind ~= "Road" then
                        local okP, cf = pcall(function() return m:GetPivot() end)
                        if okP and cf then
                            local stage, subW = F.classifyEnemyBuildingStage(m, tpl, item)
                            local hp = tonumber(m:GetAttribute("Health") or m:GetAttribute("CurrentHealth"))
                            local maxHp = tonumber(m:GetAttribute("MaxHealth"))
                            local hpRatio = (hp and maxHp and maxHp > 0) and math.clamp(hp / maxHp, 0, 1) or 1
                            local rec = {
                                model = m,
                                tpl = tpl,
                                pos = cf.Position,
                                stage = stage,
                                subWeight = subW or 0,
                                hpRatio = hpRatio,
                                tier = F.classifyTargetTier(tpl, item, priorityMode),
                                cost = item and tonumber(item.cost) or 0,
                            }
                            table.insert(candidates, rec)
                            table.insert(buckets[stage], rec)
                        end
                    end
                end
            end
        end
    end

    local stageNames = {
        [1] = "STAGE 1: GUDANG MILITER",
        [2] = "STAGE 2: PABRIK MILITER",
        [3] = "STAGE 3: INDUSTRI",
        [4] = "STAGE 4: LAINNYA",
    }
    local activeStage = (#buckets[1] > 0) and 1
        or ((#buckets[2] > 0) and 2
        or ((#buckets[3] > 0) and 3
        or ((#buckets[4] > 0) and 4 or 0)))
    local stageStats = {
        activeStage = activeStage,
        stageName = stageNames[activeStage] or "BELUM TER-STREAM",
        s1 = #buckets[1],
        s2 = #buckets[2],
        s3 = #buckets[3],
        s4 = #buckets[4],
    }

    local chosen = {}
    local function isFarEnough(pos, dist)
        local d2 = dist * dist
        for _, p in ipairs(chosen) do
            local dx, dz = p.X - pos.X, p.Z - pos.Z
            if (dx * dx + dz * dz) < d2 then return false end
        end
        return true
    end

    if #candidates > 0 then
        if priorityMode == "staged" then
            -- LOCK KETAT PER TAHAP: 100% hancurkan Stage 1 (Gudang Militer) dulu -> lalu Stage 2 (Pabrik Militer) -> lalu Stage 3 (Industri) -> baru Stage 4!
            -- Jika ada Gudang/Pabrik Militer selesai di-repair, scan live langsung melihat #buckets[1]>0 / #buckets[2]>0 dan otomatis balik mengunci ke sana!
            local activePool = buckets[activeStage] or {}
            table.sort(activePool, function(a, b)
                -- Habiskan dulu bangunan yang sudah mulai rusak agar cepat hancur lebur
                local aDmg = (a.hpRatio < 0.999)
                local bDmg = (b.hpRatio < 0.999)
                if aDmg ~= bDmg then return aDmg end
                if aDmg and bDmg and math.abs(a.hpRatio - b.hpRatio) > 0.01 then
                    return a.hpRatio < b.hpRatio
                end
                if a.subWeight ~= b.subWeight then return a.subWeight > b.subWeight end
                if a.cost ~= b.cost then return a.cost > b.cost end
                if math.abs(a.pos.X - b.pos.X) > 0.1 then return a.pos.X < b.pos.X end
                return a.pos.Z < b.pos.Z
            end)

            local poolN = #activePool
            if poolN > 0 then
                -- Pass 1..K: lock 1 per 1 seluruh bangunan di tahap aktif (tanpa skip bangunan bersebelahan!),
                -- jika jumlah rudal > jumlah bangunan tahap aktif, tembakan tambahan mengunci ulang tepat di atas bangunan tahap aktif tsb sampai hancur!
                local hitCounts = {}
                local targetCount = math.max(neededCount or 1, 1)
                for idx = 1, targetCount do
                    local bIdx = ((idx - 1) % poolN) + 1
                    local rec = activePool[bIdx]
                    local hc = hitCounts[bIdx] or 0
                    hitCounts[bIdx] = hc + 1
                    local pt = rec.pos
                    if hc > 0 then
                        local ang = hc * 2.39996
                        pt = Vector3.new(pt.X + math.cos(ang) * 1.8, pt.Y, pt.Z + math.sin(ang) * 1.8)
                    end
                    table.insert(chosen, pt)
                end
            end
        elseif priorityMode == "spread" then
            table.insert(chosen, candidates[1].pos)
            local used = {[1] = true}
            while #chosen < neededCount and #chosen < #candidates do
                local bestIdx, bestDist = nil, -1
                for i, c in ipairs(candidates) do
                    if not used[i] then
                        local minD = math.huge
                        for _, p in ipairs(chosen) do
                            local dx, dz = p.X - c.pos.X, p.Z - c.pos.Z
                            local d = dx * dx + dz * dz
                            if d < minD then minD = d end
                        end
                        if minD > bestDist then bestDist = minD; bestIdx = i end
                    end
                end
                if not bestIdx then break end
                used[bestIdx] = true
                table.insert(chosen, candidates[bestIdx].pos)
            end
        else
            table.sort(candidates, function(a, b)
                if a.tier ~= b.tier then return a.tier < b.tier end
                return a.cost > b.cost
            end)
            for _, spacing in ipairs({minSpacing, math.max(minSpacing * 0.4, 6), 1}) do
                if #chosen >= neededCount then break end
                for _, c in ipairs(candidates) do
                    if #chosen >= neededCount then break end
                    if isFarEnough(c.pos, spacing) then table.insert(chosen, c.pos) end
                end
            end
        end
    end

    if #chosen < neededCount then
        local rcParams = RaycastParams.new()
        rcParams.FilterType = Enum.RaycastFilterType.Exclude
        rcParams.FilterDescendantsInstances = {LocalPlayer.Character, Workspace:FindFirstChild("MissileFlights")}
        local islandsOn = Workspace:GetAttribute("IslandsEnabled") == true

        for _, e in ipairs(targetEnemies) do
            if #chosen >= neededCount then break end
            local plot = e.plot or F.findEnemyPlot(e.userId)
            if plot and plot:IsA("BasePart") then
                local islGround = nil
                if islandsOn and R.IslandPads and R.IslandPads.GroundFor then
                    local okG, gObj = pcall(R.IslandPads.GroundFor, plot)
                    if okG and gObj then islGround = gObj end
                end
                local sx = math.max(plot.Size.X - 30, 40)
                local sz = math.max(plot.Size.Z - 30, 40)
                local cols = math.max(math.ceil(math.sqrt(neededCount * 2)), 4)
                local rows = math.max(math.ceil((neededCount * 2) / cols), 4)
                for r = 1, rows do
                    for c = 1, cols do
                        if #chosen >= neededCount then break end
                        local lx = -sx * 0.5 + (c - 0.5) * (sx / cols)
                        local lz = -sz * 0.5 + (r - 0.5) * (sz / rows)
                        local isLand = true
                        if islGround and R.IslandGen and R.IslandGen.HeightAt then
                            local okH, h = pcall(R.IslandGen.HeightAt, islGround, lx, lz)
                            if okH and type(h) == "number" and h < 0 then isLand = false end
                        end
                        if isLand then
                            local worldPos = (plot.CFrame * CFrame.new(lx, plot.Size.Y * 0.5, lz)).Position
                            local hit = Workspace:Raycast(Vector3.new(worldPos.X, worldPos.Y + 450, worldPos.Z), Vector3.new(0, -900, 0), rcParams)
                            if hit and hit.Position then worldPos = hit.Position end
                            if isFarEnough(worldPos, math.max(minSpacing * 0.5, 10)) then
                                table.insert(chosen, worldPos)
                            end
                        end
                    end
                end
            end
        end
    end
    return chosen, #candidates, stageStats
end

function F.buildVolleyPayload(readyLaunchers, targets)
    local payload, mobileOrders = {}, {}
    local tIdx, tCount, totalMissiles = 1, #targets, 0
    if tCount == 0 then return payload, mobileOrders, 0 end

    local function nextTargetFor(originPos, minRange, maxRange)
        if not originPos or not maxRange then
            local p = targets[tIdx]
            tIdx = (tIdx % tCount) + 1
            return p
        end
        local minR = minRange or 0
        for _ = 1, tCount do
            local p = targets[tIdx]
            tIdx = (tIdx % tCount) + 1
            local dx, dz = p.X - originPos.X, p.Z - originPos.Z
            local d = math.sqrt(dx * dx + dz * dz)
            if d >= minR and d <= maxRange then return p end
        end
        return nil
    end

    for _, entry in ipairs(readyLaunchers) do
        local m, tpl, shots = entry.model, entry.tpl, math.max(entry.shots or 1, 1)
        if m and m.Parent then
            if entry.isMobile then
                local okP, piv = pcall(function() return m:GetPivot() end)
                local origin = okP and piv and piv.Position or nil
                local pts = {}
                for _ = 1, shots do
                    local p = nextTargetFor(origin, entry.minRange, entry.range)
                    if not p then break end
                    table.insert(pts, p)
                end
                if #pts > 0 then
                    table.insert(mobileOrders, {vehicle = m, points = pts})
                    totalMissiles = totalMissiles + #pts
                end
            else
                local maxRange = (tpl == "Typhon Launcher") and 17500 or nil
                local origin = nil
                if maxRange then
                    local okP, piv = pcall(function() return m:GetPivot() end)
                    origin = okP and piv and piv.Position or nil
                end
                if tpl == "MissileSilo" then
                    local pts = {}
                    for _ = 1, shots do
                        local p = nextTargetFor(origin, 0, maxRange)
                        if not p then break end
                        table.insert(pts, p)
                    end
                    if #pts > 0 then
                        table.insert(payload, {launcher = m, point = pts[1], points = pts, _cost = #pts})
                        totalMissiles = totalMissiles + #pts
                    end
                elseif D.SEPARATE_ENTRY_LAUNCHERS[tpl] then
                    for _ = 1, shots do
                        local p = nextTargetFor(origin, 0, maxRange)
                        if not p then break end
                        table.insert(payload, {launcher = m, point = p, _cost = 1})
                        totalMissiles = totalMissiles + 1
                    end
                elseif D.DUAL_POINT2_LAUNCHERS[tpl] and shots >= 2 then
                    local p1 = nextTargetFor(origin, 0, maxRange)
                    local p2 = nextTargetFor(origin, 0, maxRange)
                    if p1 and p2 then
                        table.insert(payload, {launcher = m, point = p1, point2 = p2, _cost = 2})
                        totalMissiles = totalMissiles + 2
                    elseif p1 then
                        table.insert(payload, {launcher = m, point = p1, _cost = 1})
                        totalMissiles = totalMissiles + 1
                    end
                else
                    local p = nextTargetFor(origin, 0, maxRange)
                    if p then
                        table.insert(payload, {launcher = m, point = p, _cost = 1})
                        totalMissiles = totalMissiles + 1
                    end
                end
            end
        end
    end
    return payload, mobileOrders, totalMissiles
end

-- ============================================================
-- AIR / PESAWAT: SCANNERS, STRIKE DISPATCH & BULK LOADOUT
-- ============================================================
function F.isPointInsideAnyPlotSafe(pos)
    if not pos then return false, nil end
    local plotsFolder = Workspace:FindFirstChild("Plots")
    if not plotsFolder then return false, nil end
    for _, p in ipairs(plotsFolder:GetChildren()) do
        if p:IsA("BasePart") then
            local loc = p.CFrame:PointToObjectSpace(pos)
            local hs = p.Size * 0.5
            if math.abs(loc.X) <= hs.X + 4 and math.abs(loc.Z) <= hs.Z + 4 then
                return true, p:GetAttribute("OwnerUserId")
            end
        end
    end
    return false, nil
end

function F.getAircraftAmmo(model, kindSpec)
    local a = {
        albm = 0, cruise = 0, glide = 0, bomb = 0,
        amraam = 0, sidewinder = 0, gun = 0, hellfire = 0, torpedo = 0,
        totalStrike = 0, totalAir = 0, totalCombat = 0,
    }
    if not model then return a end

    local loadoutStr = model:GetAttribute("JetLoadout")
    local decoded = nil
    if type(loadoutStr) == "string" and loadoutStr ~= "" and R.JetWeapons and R.JetWeapons.Decode then
        local okD, dec = pcall(R.JetWeapons.Decode, loadoutStr)
        if okD and type(dec) == "table" then decoded = dec end
    end

    if decoded and R.JetWeapons then
        local roundsTbl = nil
        local roundsStr = model:GetAttribute("JetRounds")
        if type(roundsStr) == "string" and R.JetWeapons.DecodeRounds then
            local okR, r = pcall(R.JetWeapons.DecodeRounds, decoded, roundsStr)
            if okR and type(r) == "table" then roundsTbl = r end
        end

        local function readMun(munId)
            local attrVal = tonumber(model:GetAttribute("Ammo_" .. munId))
            if attrVal ~= nil then return math.max(math.floor(attrVal), 0) end
            if roundsTbl and R.JetWeapons.Count then
                local okC, c = pcall(R.JetWeapons.Count, decoded, roundsTbl, munId)
                if okC and type(c) == "number" then return math.max(math.floor(c), 0) end
            end
            return 0
        end

        -- Per-family / per-order counts
        local counted = {}
        for _, munId in pairs(decoded) do
            if not counted[munId] then
                counted[munId] = true
                local mInfo = R.JetWeapons.Munitions and R.JetWeapons.Munitions[munId]
                local ord = mInfo and mInfo.order or ""
                local fam = mInfo and mInfo.family or munId
                local cnt = readMun(munId)
                if cnt == 0 and fam ~= munId and not counted["FAM:" .. fam] then
                    counted["FAM:" .. fam] = true
                    cnt = readMun(fam)
                end
                if ord == "Ballistic" then a.albm = a.albm + cnt
                elseif ord == "Cruise" then a.cruise = a.cruise + cnt
                elseif ord == "Glide" then a.glide = a.glide + cnt
                elseif ord == "Bomb" then a.bomb = a.bomb + cnt
                elseif ord == "Amraam" then a.amraam = a.amraam + cnt
                elseif ord == "Sidewinder" then a.sidewinder = a.sidewinder + cnt
                elseif ord == "Gun" then a.gun = a.gun + cnt end
            end
        end
    else
        -- Fallback langsung baca atribut Ammo_*
        a.albm = tonumber(model:GetAttribute("Ammo_ALBM")) or 0
        a.cruise = tonumber(model:GetAttribute("Ammo_Cruise")) or 0
        a.glide = tonumber(model:GetAttribute("Ammo_GlideBomb")) or 0
        a.bomb = tonumber(model:GetAttribute("Ammo_JDAM")) or 0
        a.amraam = tonumber(model:GetAttribute("Ammo_AMRAAM")) or 0
        a.sidewinder = tonumber(model:GetAttribute("Ammo_Sidewinder")) or 0
        a.gun = tonumber(model:GetAttribute("Ammo_GunPod")) or 0
    end

    a.hellfire = tonumber(model:GetAttribute("Ammo_Hellfire")) or 0
    a.torpedo = tonumber(model:GetAttribute("Ammo_Torpedo")) or 0
    if kindSpec and kindSpec.gun and a.gun == 0 then
        -- Helikopter dengan kanon internal (seperti AH-1Z Viper)
        a.gun = 1
    end

    a.totalStrike = a.albm + a.cruise + a.glide + a.bomb + a.hellfire + a.torpedo
    a.totalAir = a.amraam + a.sidewinder
    a.totalCombat = a.totalStrike + a.totalAir + a.gun
    return a
end

function F.scanOwnAircraft()
    local groups, allUnits = {}, {}
    local totalOwned, totalReady, totalParked, totalFlying, totalEmpty = 0, 0, 0, 0, 0
    local hf = Workspace:FindFirstChild("Helicopters")
    if not hf then return groups, allUnits, 0, 0, 0, 0, 0 end

    local uid = LocalPlayer.UserId
    for _, m in ipairs(hf:GetChildren()) do
        if m:IsA("Model") and m:GetAttribute("OwnerUserId") == uid
            and m:GetAttribute("Destroyed") ~= true
            and m:GetAttribute("HeliMode") ~= "Dead" then
            local kindId = tostring(m:GetAttribute("HeliKind") or m.Name)
            local spec = (R.HeliKinds and R.HeliKinds.Find) and R.HeliKinds.Find(kindId) or nil
            local dispName = (spec and spec.name) or kindId
            local mode = tostring(m:GetAttribute("HeliMode") or "Parked")
            local isParked = (mode == "Parked")
            local hasLoadout = (R.HeliKinds and R.HeliKinds.HasLoadout and spec) and R.HeliKinds.HasLoadout(spec) or false
            local ammo = F.getAircraftAmmo(m, spec)
            local isCombat = (spec == nil) or (spec.bombs ~= nil) or (spec.hellfire ~= nil) or (spec.torpedo ~= nil)
                or (spec.amraam ~= nil) or (spec.gun ~= nil) or hasLoadout
            local hb = m:FindFirstChild("HomeBase")
            local homeBase = (hb and hb:IsA("ObjectValue")) and hb.Value or nil
            local homeSpot = tonumber(m:GetAttribute("HomeSpot"))

            local entry = {
                model = m, kindId = kindId, name = dispName, spec = spec, mode = mode,
                isParked = isParked, hasLoadout = hasLoadout, isCombat = isCombat,
                ammo = ammo, loadout = tostring(m:GetAttribute("JetLoadout") or ""),
                homeBase = homeBase, homeSpot = homeSpot,
            }
            table.insert(allUnits, entry)

            local g = groups[kindId]
            if not g then
                g = {
                    kindId = kindId, name = dispName, hasLoadout = hasLoadout, isCombat = isCombat,
                    total = 0, ready = 0, parked = 0, flying = 0, empty = 0,
                    units = {}, readyUnits = {}, parkedUnits = {},
                    albm = 0, cruise = 0, glide = 0, bomb = 0, aa = 0, hellfire = 0, torpedo = 0, gun = 0,
                }
                groups[kindId] = g
            end
            g.total = g.total + 1
            table.insert(g.units, entry)
            g.albm = g.albm + ammo.albm
            g.cruise = g.cruise + ammo.cruise
            g.glide = g.glide + ammo.glide
            g.bomb = g.bomb + ammo.bomb
            g.aa = g.aa + ammo.totalAir
            g.hellfire = g.hellfire + ammo.hellfire
            g.torpedo = g.torpedo + ammo.torpedo
            g.gun = g.gun + ammo.gun

            if isParked then
                g.parked = g.parked + 1
                table.insert(g.parkedUnits, entry)
            else
                g.flying = g.flying + 1
            end

            if isCombat then
                totalOwned = totalOwned + 1
                if isParked then totalParked = totalParked + 1 else totalFlying = totalFlying + 1 end
                if ammo.totalCombat > 0 then
                    g.ready = g.ready + 1
                    table.insert(g.readyUnits, entry)
                    totalReady = totalReady + 1
                else
                    g.empty = g.empty + 1
                    totalEmpty = totalEmpty + 1
                end
            end
        end
    end

    return groups, allUnits, totalOwned, totalReady, totalParked, totalFlying, totalEmpty
end

function F.scanAirTargets(warEnemies, zoneMode, targetMode)
    local allied, enemySet = {}, {}
    for idStr in string.gmatch(tostring(LocalPlayer:GetAttribute("AlliedUserIds") or ""), "%d+") do
        local n = tonumber(idStr)
        if n then allied[n] = true end
    end
    for _, e in ipairs(warEnemies or {}) do enemySet[e.userId] = true end

    local warMode = Workspace:GetAttribute("WarMode")
    local uidSelf = LocalPlayer.UserId

    local function isValidHostile(inst, isBuilding)
        if not inst or not inst.Parent then return false end
        if inst:GetAttribute("Destroyed") == true then return false end
        if isBuilding then
            if inst:GetAttribute("UnderConstruction") == true then return false end
            local own = inst:GetAttribute("PlacementOwnerUserId")
            if typeof(own) ~= "number" or own <= 0 or own == uidSelf or allied[own] then return false end
            return enemySet[own] == true
        end
        if inst:GetAttribute("Faction") == "Hostile" then return true end
        local own = inst:GetAttribute("OwnerUserId")
        if typeof(own) ~= "number" or own <= 0 or own == uidSelf or allied[own] then return false end
        if enemySet[own] then return true end
        if warMode ~= "Wars" then
            local plr = Players:GetPlayerByUserId(own)
            if plr and plr:GetAttribute("PvpEnabled") == true then return true end
        end
        return false
    end

    local targets = {}
    local mainlandCount, plotCount, airCount, unitCount, buildingCount = 0, 0, 0, 0, 0

    local function consider(inst, category, label, prio, isSub)
        local okP, cf = pcall(function() return inst:GetPivot() end)
        if not okP or not cf then return end
        local pos = cf.Position
        local inPlot, plotOwner = F.isPointInsideAnyPlotSafe(pos)
        local zone = inPlot and "plot" or "mainland"

        -- Kunci plot: di dalam plot hanya boleh serang jika plotOwner termasuk musuh perang/PvP aktif
        if inPlot and plotOwner and plotOwner > 0 and plotOwner ~= uidSelf then
            if allied[plotOwner] then return end
            if not enemySet[plotOwner] and inst:GetAttribute("Faction") ~= "Hostile" then
                if warMode == "Wars" then return end
                local plr = Players:GetPlayerByUserId(plotOwner)
                if not plr or plr:GetAttribute("PvpEnabled") ~= true then return end
            end
        end

        if zoneMode == "mainland" and zone ~= "mainland" then return end
        if zoneMode == "plot" and zone ~= "plot" then return end
        if targetMode == "air" and category ~= "air" then return end
        if targetMode == "units" and category == "building" then return end

        if zone == "mainland" then mainlandCount = mainlandCount + 1 else plotCount = plotCount + 1 end
        if category == "air" then airCount = airCount + 1
        elseif category == "building" then buildingCount = buildingCount + 1
        else unitCount = unitCount + 1 end

        table.insert(targets, {
            instance = inst, pos = pos, category = category, zone = zone,
            label = label, prio = prio, isSub = isSub == true,
        })
    end

    -- 1. Pesawat / Helikopter Musuh
    local hf = Workspace:FindFirstChild("Helicopters")
    if hf then
        for _, m in ipairs(hf:GetChildren()) do
            if m:IsA("Model") and m:GetAttribute("HeliMode") ~= "Dead" and isValidHostile(m, false) then
                consider(m, "air", tostring(m:GetAttribute("HeliKind") or m.Name), 1, false)
            end
        end
    end

    if targetMode ~= "air" then
        -- 2. Kendaraan Tempur Musuh (Tank, SAM Mobile, HIMARS, Artileri, IFV)
        local mt = Workspace:FindFirstChild("MilitaryTrucks")
        if mt then
            for _, m in ipairs(mt:GetChildren()) do
                if m:IsA("Model") and isValidHostile(m, false) then
                    local vk = tostring(m:GetAttribute("VehicleKind") or m.Name)
                    local low = string.lower(vk)
                    local p = (string.find(low, "patriot", 1, true) or string.find(low, "sam", 1, true)
                        or string.find(low, "s350", 1, true) or string.find(low, "himars", 1, true)
                        or string.find(low, "gepard", 1, true) or string.find(low, "avenger", 1, true)) and 2 or 3
                    consider(m, "vehicle", vk, p, false)
                end
            end
        end

        -- 3. Kapal Musuh
        local sf = Workspace:FindFirstChild("Ships")
        if sf then
            for _, m in ipairs(sf:GetChildren()) do
                if m:IsA("Model") and m:GetAttribute("InWellDeck") ~= true and isValidHostile(m, false) then
                    local sk = tostring(m:GetAttribute("ShipKind") or m.Name)
                    consider(m, "ship", sk, 3, m:GetAttribute("Submarine") == true)
                end
            end
        end

        -- 4. Infanteri / Squad Musuh
        local sqf = Workspace:FindFirstChild("Squads")
        if sqf then
            for _, m in ipairs(sqf:GetChildren()) do
                if m:IsA("Model") and isValidHostile(m, false) then
                    consider(m, "squad", tostring(m:GetAttribute("SquadKind") or m.Name), 4, false)
                end
            end
        end

        -- 5. Bangunan Plot Musuh (hanya saat targetMode == "all" dan perang aktif)
        if targetMode == "all" and zoneMode ~= "mainland" and next(enemySet) ~= nil then
            local pr = Workspace:FindFirstChild("PlacedRoads")
            if pr then
                for _, m in ipairs(pr:GetChildren()) do
                    if m:IsA("Model") and isValidHostile(m, true) then
                        local tpl = m:GetAttribute("RoadTemplateName") or m.Name
                        local item = F.getItemInfo(tpl)
                        if not item or item.kind ~= "Road" then
                            local tier = F.classifyTargetTier(tpl, item, "priority")
                            consider(m, "building", (item and item.displayName) or tpl, 4 + tier, false)
                        end
                    end
                end
            end
        end
    end

    table.sort(targets, function(a, b)
        if a.prio ~= b.prio then return a.prio < b.prio end
        if a.zone ~= b.zone then return a.zone == "mainland" end
        return a.label < b.label
    end)

    return targets, mainlandCount, plotCount, airCount, unitCount, buildingCount
end

function F.rtbAircraft(onlyKind, onlyEmpty)
    if not R.HeliOrder then F.setAirStatus("HeliRemotes.Order tidak ditemukan!", C.bad); return 0 end
    local groups, allUnits = F.scanOwnAircraft()
    local source = onlyKind and ((groups[onlyKind] and groups[onlyKind].units) or {}) or allUnits
    local toRtb = {}
    for _, ac in ipairs(source) do
        if ac.model and ac.model.Parent and not ac.isParked and ac.mode ~= "Returning" and ac.mode ~= "Landing" then
            if (not onlyEmpty) or (ac.isCombat and ac.ammo.totalCombat == 0) then
                table.insert(toRtb, ac.model)
            end
        end
    end
    if #toRtb > 0 then
        R.HeliOrder:FireServer({action = "Return", units = toRtb})
        F.setAirStatus(string.format("RTB dikirim ke %d pesawat (%s).", #toRtb, onlyEmpty and "habis peluru" or "pulang markas"), C.warn)
    elseif not onlyEmpty then
        F.setAirStatus("Semua pesawat sudah parkir atau sedang pulang.", C.muted)
    end
    return #toRtb
end

function F.setAirToggles(enabled)
    if not R.HeliOrder then F.setAirStatus("HeliRemotes.Order tidak ditemukan!", C.bad); return end
    local _, allUnits = F.scanOwnAircraft()
    local afUnits, intUnits = {}, {}
    for _, ac in ipairs(allUnits) do
        if ac.model and ac.model.Parent and ac.isCombat then
            table.insert(afUnits, ac.model)
            if ac.model:GetAttribute("Intercept") ~= nil then
                table.insert(intUnits, ac.model)
            end
        end
    end
    if #afUnits > 0 then R.HeliOrder:FireServer({action = "AutoFire", units = afUnits, enabled = enabled}) end
    if #intUnits > 0 then R.HeliOrder:FireServer({action = "Intercept", units = intUnits, enabled = enabled}) end
    F.setAirStatus(string.format("AutoFire (%d) & Intercept (%d) -> %s!", #afUnits, #intUnits, enabled and "ON" or "OFF"), C.good)
end

function F.fireAirStrike(onlyKind, isAuto)
    if not R.HeliOrder then F.setAirStatus("HeliRemotes.Order tidak ditemukan!", C.bad); return end
    if S.airBusy then
        if not isAuto then F.setAirStatus("Masih mengirim perintah pesawat lain, tunggu / klik Batal.", C.warn) end
        return
    end

    local warEnemies = F.getWarEnemies()
    local groups, _, _, totalReady = F.scanOwnAircraft()
    local readyAc = {}
    if onlyKind then
        if groups[onlyKind] then
            for _, ac in ipairs(groups[onlyKind].readyUnits) do table.insert(readyAc, ac) end
        end
    else
        for _, g in pairs(groups) do
            if g.isCombat then
                for _, ac in ipairs(g.readyUnits) do table.insert(readyAc, ac) end
            end
        end
    end

    if #readyAc == 0 then
        if not isAuto then F.setAirStatus("Tidak ada pesawat tempur dengan amunisi siap (coba RTB isi ulang).", C.warn) end
        return
    end

    S.airBusy, S.airCancelReq = true, false
    UI.airCancelBtn.Visible = true
    UI.airLdCancelBtn.Visible = true
    if not isAuto then F.setAirStatus("Memindai target Mainland & Plot perang...", C.accent) end

    task.spawn(function()
        local ok, err = pcall(function()
            local startAt = os.clock()
            local targets = F.scanAirTargets(warEnemies, S.airZoneMode, S.airTargetMode)
            if #targets == 0 and S.airZoneMode ~= "mainland" and #warEnemies > 0 then
                for _, e in ipairs(warEnemies) do
                    local plot = e.plot or F.findEnemyPlot(e.userId)
                    if plot and LocalPlayer.RequestStreamAroundAsync then
                        pcall(function() LocalPlayer:RequestStreamAroundAsync(plot.Position, 1.5) end)
                    end
                end
                if not S.alive or S.airCancelReq then return end
                targets = F.scanAirTargets(warEnemies, S.airZoneMode, S.airTargetMode)
            end

            if #targets == 0 then
                if not isAuto then
                    F.setAirStatus("Tidak ada target musuh terdeteksi di zona " .. S.airZoneMode .. ".", C.warn)
                end
                return
            end

            local airTargets, subTargets, groundTargets, unitGroundTargets = {}, {}, {}, {}
            for _, t in ipairs(targets) do
                if t.category == "air" then
                    table.insert(airTargets, t)
                else
                    table.insert(groundTargets, t)
                    if t.category ~= "building" then table.insert(unitGroundTargets, t) end
                    if t.isSub then table.insert(subTargets, t) end
                end
            end

            local airIdx, subIdx, gndIdx, ugIdx = 1, 1, 1, 1
            local function pickNext(list, idx)
                if #list == 0 then return nil, idx end
                local item = list[idx]
                return item, (idx % #list) + 1
            end

            local sentCount, targetAssigned = 0, 0
            local wMode = S.airWeaponMode

            for _, ac in ipairs(readyAc) do
                if not S.alive or S.airCancelReq then break end
                if ac.model and ac.model.Parent then
                    local am = ac.ammo
                    local dispatched = false

                    -- 1. Anti-Kapal Selam (Torpedo)
                    if am.torpedo > 0 and #subTargets > 0 and wMode ~= "standoff" then
                        local t; t, subIdx = pickNext(subTargets, subIdx)
                        if t then
                            R.HeliOrder:FireServer({action = "Torpedo", units = {ac.model}, target = t.instance})
                            sentCount = sentCount + 1; targetAssigned = targetAssigned + 1; dispatched = true
                        end
                    end

                    -- 2. Anti-Udara (AMRAAM / Sidewinder)
                    if not dispatched and #airTargets > 0 and (S.airTargetMode == "air" or (am.totalAir > 0 and am.totalStrike == 0) or (am.totalAir > 0 and wMode == "auto" and #groundTargets == 0)) then
                        local t; t, airIdx = pickNext(airTargets, airIdx)
                        if t then
                            local act = (am.amraam > 0) and "Amraam" or ((am.sidewinder > 0) and "Sidewinder" or (am.gun > 0 and "Gun" or nil))
                            if act then
                                R.HeliOrder:FireServer({action = act, units = {ac.model}, target = t.instance})
                                sentCount = sentCount + 1; targetAssigned = targetAssigned + 1; dispatched = true
                            end
                        end
                    end

                    -- 3. Serangan Darat / Kapal / Plot
                    if not dispatched and #groundTargets > 0 then
                        -- Pilih urutan senjata sesuai mode
                        local act, queueMax = nil, 1
                        if wMode == "standoff" then
                            if am.albm > 0 then act = "Ballistic"
                            elseif am.cruise > 0 then act = "Cruise"
                            elseif am.glide > 0 then act, queueMax = "Glide", am.glide end
                        elseif wMode == "bomb" then
                            if am.glide > 0 then act, queueMax = "Glide", am.glide
                            elseif am.bomb > 0 then act, queueMax = "Bomb", am.bomb end
                        elseif wMode == "gun" then
                            if am.hellfire > 0 then act = "Attack"
                            elseif am.gun > 0 then act = "Gun" end
                        else
                            if am.albm > 0 then act = "Ballistic"
                            elseif am.cruise > 0 then act = "Cruise"
                            elseif am.glide > 0 then act, queueMax = "Glide", am.glide
                            elseif am.bomb > 0 then act, queueMax = "Bomb", am.bomb
                            elseif am.hellfire > 0 then act = "Attack"
                            elseif am.gun > 0 and #unitGroundTargets > 0 then act = "Gun" end
                        end

                        if act == "Glide" or act == "Bomb" then
                            -- Multi-target queue (tiap bom diarahkan ke unit/gedung berbeda!)
                            local qList = {}
                            local count = math.min(math.max(queueMax, 1), #groundTargets)
                            for _ = 1, count do
                                local t; t, gndIdx = pickNext(groundTargets, gndIdx)
                                if t then table.insert(qList, t.instance) end
                            end
                            if #qList > 0 then
                                R.HeliOrder:FireServer({action = act, units = {ac.model}, targets = qList})
                                sentCount = sentCount + 1; targetAssigned = targetAssigned + #qList; dispatched = true
                            end
                        elseif act == "Ballistic" or act == "Cruise" then
                            local t; t, gndIdx = pickNext(groundTargets, gndIdx)
                            if t then
                                R.HeliOrder:FireServer({action = act, units = {ac.model}, target = t.instance, rounds = 1})
                                sentCount = sentCount + 1; targetAssigned = targetAssigned + 1; dispatched = true
                            end
                        elseif act == "Attack" then
                            local src = (#unitGroundTargets > 0) and unitGroundTargets or groundTargets
                            local t
                            if src == unitGroundTargets then t, ugIdx = pickNext(unitGroundTargets, ugIdx)
                            else t, gndIdx = pickNext(groundTargets, gndIdx) end
                            if t then
                                R.HeliOrder:FireServer({action = "Attack", units = {ac.model}, target = t.instance, rounds = 2})
                                sentCount = sentCount + 1; targetAssigned = targetAssigned + 1; dispatched = true
                            end
                        elseif act == "Gun" and #unitGroundTargets > 0 then
                            local t; t, ugIdx = pickNext(unitGroundTargets, ugIdx)
                            if t then
                                R.HeliOrder:FireServer({action = "Gun", units = {ac.model}, target = t.instance})
                                sentCount = sentCount + 1; targetAssigned = targetAssigned + 1; dispatched = true
                            end
                        end
                    end

                    -- 4. Fallback kalau target udara masih ada & pesawat punya rudal AA
                    if not dispatched and #airTargets > 0 and am.totalAir > 0 then
                        local t; t, airIdx = pickNext(airTargets, airIdx)
                        if t then
                            local act = (am.amraam > 0) and "Amraam" or "Sidewinder"
                            R.HeliOrder:FireServer({action = act, units = {ac.model}, target = t.instance})
                            sentCount = sentCount + 1; targetAssigned = targetAssigned + 1; dispatched = true
                        end
                    end

                    if dispatched then task.wait(0.11) end
                end
            end

            S.airAutoCooldownUntil = os.clock() + 6
            task.wait(0.2)
            if S.airLastServerReplyAt < startAt then
                if sentCount > 0 then
                    F.setAirStatus(string.format("STRIKE DIKIRIM! %d pesawat -> %d target berbeda!", sentCount, targetAssigned), C.good)
                elseif not isAuto then
                    F.setAirStatus("Pesawat siap tidak cocok dengan filter senjata/target saat ini.", C.warn)
                end
            end
        end)
        S.airBusy = false
        UI.airCancelBtn.Visible = false
        UI.airLdCancelBtn.Visible = false
        if not ok then
            F.setAirStatus("AirErr: " .. tostring(err), C.bad)
            warn("[BNC_Air] Error:", err)
        end
        if S.alive then F.safeRender() end
    end)
end

-- ============================================================
-- AIR: MAINLAND PATROL (GARIS PANTAI MAINLAND + DALAM MAINLAND, NON-ALLY / MUSUH)
-- ============================================================
function F.getMainlandPatrolBounds()
    local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge
    local foundAny = false

    -- 1. Dari ResourceSiteCatalog (14 titik Mainland)
    local catSites = (R.ResourceSiteCatalog and R.ResourceSiteCatalog.Sites) or nil
    if type(catSites) == "table" then
        for _, s in ipairs(catSites) do
            if s.x and s.z then
                if s.x < minX then minX = s.x end
                if s.x > maxX then maxX = s.x end
                if s.z < minZ then minZ = s.z end
                if s.z > maxZ then maxZ = s.z end
                foundAny = true
            end
        end
    end

    -- 2. Perluas dengan MiddleIsland bounding box jika termuat
    local mi = Workspace:FindFirstChild("MiddleIsland")
    if mi and mi:IsA("Model") then
        local okB, cf, sz = pcall(function() return mi:GetBoundingBox() end)
        if okB and cf and sz then
            local hx, hz = sz.X * 0.5, sz.Z * 0.5
            if cf.Position.X - hx < minX then minX = cf.Position.X - hx end
            if cf.Position.X + hx > maxX then maxX = cf.Position.X + hx end
            if cf.Position.Z - hz < minZ then minZ = cf.Position.Z - hz end
            if cf.Position.Z + hz > maxZ then maxZ = cf.Position.Z + hz end
            foundAny = true
        end
    end

    if not foundAny then
        minX, maxX, minZ, maxZ = -2400, 2000, -1200, 3300
    end
    return minX, maxX, minZ, maxZ
end

function F.getMainlandPatrolWaypoints()
    local minX, maxX, minZ, maxZ = F.getMainlandPatrolBounds()
    local cx = (minX + maxX) * 0.5
    local cz = (minZ + maxZ) * 0.5
    local coastPad = 320
    local y = 12
    -- 8 titik melingkar garis pantai Mainland + 4 titik sapu bagian dalam Mainland
    return {
        Vector3.new(minX - coastPad, y, minZ - coastPad), -- Barat Laut (Pantai)
        Vector3.new(cx,              y, minZ - coastPad), -- Utara (Pantai)
        Vector3.new(maxX + coastPad, y, minZ - coastPad), -- Timur Laut (Pantai)
        Vector3.new(maxX + coastPad, y, cz),              -- Timur (Pantai)
        Vector3.new(maxX + coastPad, y, maxZ + coastPad), -- Tenggara (Pantai)
        Vector3.new(cx,              y, maxZ + coastPad), -- Selatan (Pantai)
        Vector3.new(minX - coastPad, y, maxZ + coastPad), -- Barat Daya (Pantai)
        Vector3.new(minX - coastPad, y, cz),              -- Barat (Pantai)
        Vector3.new(cx - (maxX - minX) * 0.22, y, cz - (maxZ - minZ) * 0.22), -- Dalam NW
        Vector3.new(cx + (maxX - minX) * 0.22, y, cz - (maxZ - minZ) * 0.22), -- Dalam NE
        Vector3.new(cx + (maxX - minX) * 0.22, y, cz + (maxZ - minZ) * 0.22), -- Dalam SE
        Vector3.new(cx - (maxX - minX) * 0.22, y, cz + (maxZ - minZ) * 0.22), -- Dalam SW
    }
end

function F.scanMainlandPatrolTargets()
    local minX, maxX, minZ, maxZ = F.getMainlandPatrolBounds()
    local coastMargin = 680 -- mencakup garis pantai & laut dekat pantai Mainland
    local cMinX, cMaxX = minX - coastMargin, maxX + coastMargin
    local cMinZ, cMaxZ = minZ - coastMargin, maxZ + coastMargin

    local uidSelf = LocalPlayer.UserId
    local allied = {}
    for idStr in string.gmatch(tostring(LocalPlayer:GetAttribute("AlliedUserIds") or ""), "%d+") do
        local n = tonumber(idStr)
        if n then allied[n] = true end
    end

    local function isNonAllyHostile(inst)
        if not inst or not inst.Parent or inst:GetAttribute("Destroyed") == true then return false end
        if inst:GetAttribute("Faction") == "Hostile" then return true end
        local own = inst:GetAttribute("OwnerUserId")
        if typeof(own) == "number" and own > 0 and own ~= uidSelf and not allied[own] then
            return true
        end
        return false
    end

    local targets = {}
    local function consider(inst, category, label, prio, isSub)
        local okP, cf = pcall(function() return inst:GetPivot() end)
        if not okP or not cf then return end
        local pos = cf.Position
        -- Wajib di luar plot pemain (khusus Mainland + garis pantainya saja!)
        if F.isPointInsideAnyPlotSafe(pos) then return end
        if pos.X < cMinX or pos.X > cMaxX or pos.Z < cMinZ or pos.Z > cMaxZ then return end
        table.insert(targets, {
            instance = inst, pos = pos, category = category, label = label, prio = prio, isSub = isSub == true,
        })
    end

    -- 1. Pesawat / Heli Non-Ally di atas Mainland & Pantai
    local hf = Workspace:FindFirstChild("Helicopters")
    if hf then
        for _, m in ipairs(hf:GetChildren()) do
            if m:IsA("Model") and m:GetAttribute("HeliMode") ~= "Dead" and isNonAllyHostile(m) then
                consider(m, "air", tostring(m:GetAttribute("HeliKind") or m.Name), 1, false)
            end
        end
    end

    -- 2. Kendaraan Tempur Non-Ally di dalam Mainland (SAM/AA/HIMARS prioritas utama, lalu Tank/IFV)
    local mt = Workspace:FindFirstChild("MilitaryTrucks")
    if mt then
        for _, m in ipairs(mt:GetChildren()) do
            if m:IsA("Model") and isNonAllyHostile(m) then
                local vk = tostring(m:GetAttribute("VehicleKind") or m.Name)
                local low = string.lower(vk)
                local p = (string.find(low, "patriot", 1, true) or string.find(low, "sam", 1, true)
                    or string.find(low, "s350", 1, true) or string.find(low, "himars", 1, true)
                    or string.find(low, "gepard", 1, true) or string.find(low, "avenger", 1, true)) and 2 or 3
                consider(m, "vehicle", vk, p, false)
            end
        end
    end

    -- 3. Kapal Perang & Kapal Pendarat Non-Ally di Garis Pantai Mainland
    local sf = Workspace:FindFirstChild("Ships")
    if sf then
        for _, m in ipairs(sf:GetChildren()) do
            if m:IsA("Model") and m:GetAttribute("InWellDeck") ~= true and isNonAllyHostile(m) then
                local hp = tonumber(m:GetAttribute("ShipHealth")) or 1
                if hp > 0 then
                    local sk = tostring(m:GetAttribute("ShipKind") or m.Name)
                    local isLanding = (sk == "LCAC" or sk == "RHIB" or sk == "Wasp")
                    local isSub = (m:GetAttribute("Submarine") == true) or ((tonumber(m:GetAttribute("Depth")) or 0) > 2)
                    consider(m, "ship", sk, isLanding and 2 or 3, isSub)
                end
            end
        end
    end

    -- 4. Infanteri / Squad Non-Ally di dalam Mainland
    local sqf = Workspace:FindFirstChild("Squads")
    if sqf then
        for _, m in ipairs(sqf:GetChildren()) do
            if m:IsA("Model") and isNonAllyHostile(m) then
                consider(m, "squad", tostring(m:GetAttribute("SquadKind") or m.Name), 4, false)
            end
        end
    end

    table.sort(targets, function(a, b)
        if a.prio ~= b.prio then return a.prio < b.prio end
        return a.label < b.label
    end)
    return targets
end

function F.tickAirMainlandPatrol()
    if not S.airMainlandPatrol or S.airBusy or not R.HeliOrder then return end
    local _, allUnits = F.scanOwnAircraft()
    local now = os.clock()

    -- Pisahkan pesawat tempur siap vs habis peluru (mengecualikan heli transport milik tab Land!)
    local readyCombat, emptyFlying, allCombatModels, allIntModels = {}, {}, {}, {}
    for _, ac in ipairs(allUnits) do
        if ac.model and ac.model.Parent and ac.isCombat then
            table.insert(allCombatModels, ac.model)
            if ac.model:GetAttribute("Intercept") ~= nil then
                table.insert(allIntModels, ac.model)
            end
            if ac.ammo.totalCombat > 0 then
                table.insert(readyCombat, ac)
            elseif not ac.isParked and ac.mode ~= "Returning" and ac.mode ~= "Return" and ac.mode ~= "Landing" then
                if now >= (S.airPatrolReturnCd[ac.model] or 0) then
                    S.airPatrolReturnCd[ac.model] = now + 7
                    table.insert(emptyFlying, ac.model)
                end
            end
        end
    end

    -- Auto-Return pesawat tempur yang habis peluru untuk isi ulang
    if #emptyFlying > 0 then
        pcall(function() R.HeliOrder:FireServer({action = "Return", units = emptyFlying}) end)
    end

    -- Pastikan AutoFire + Intercept aktif berkala
    if (now - S.airPatrolLastToggleAt) >= 10 then
        S.airPatrolLastToggleAt = now
        if #allCombatModels > 0 then
            pcall(function() R.HeliOrder:FireServer({action = "AutoFire", units = allCombatModels, enabled = true}) end)
        end
        if #allIntModels > 0 then
            pcall(function() R.HeliOrder:FireServer({action = "Intercept", units = allIntModels, enabled = true}) end)
        end
    end

    if #readyCombat == 0 then
        F.setAirStatus("Mainland Patrol: menunggu pesawat tempur selesai rearm di base...", C.warn)
        return
    end

    local targets = F.scanMainlandPatrolTargets()
    local airTargets, subTargets, surfaceTargets = {}, {}, {}
    for _, t in ipairs(targets) do
        if t.category == "air" then table.insert(airTargets, t)
        elseif t.isSub then table.insert(subTargets, t)
        else table.insert(surfaceTargets, t) end
    end

    local function pickNext(list, idx)
        if #list == 0 then return nil, idx end
        local i = (idx % #list) + 1
        return list[i], i
    end

    local airIdx, subIdx, surfIdx = 0, 0, 0
    local attackedNow, patrolledNow = 0, 0
    local wps = F.getMainlandPatrolWaypoints()

    for idx, ac in ipairs(readyCombat) do
        local am = ac.ammo
        local engaged = false

        -- A. Jika ada target non-ally di pantai/dalam Mainland -> langsung serang!
        if #targets > 0 and now >= (S.airPatrolAttackCd[ac.model] or 0) then
            -- 1. Pesawat/heli musuh di udara -> AMRAAM / Sidewinder
            if #airTargets > 0 and am.totalAir > 0 then
                local t; t, airIdx = pickNext(airTargets, airIdx)
                if t then
                    local act = (am.amraam > 0) and "Amraam" or "Sidewinder"
                    pcall(function() R.HeliOrder:FireServer({action = act, units = {ac.model}, target = t.instance}) end)
                    engaged = true
                end
            end

            -- 2. Kapal selam musuh di pantai -> Torpedo (ASW)
            if not engaged and #subTargets > 0 and am.torpedo > 0 then
                local t; t, subIdx = pickNext(subTargets, subIdx)
                if t then
                    pcall(function() R.HeliOrder:FireServer({action = "Torpedo", units = {ac.model}, target = t.instance}) end)
                    engaged = true
                end
            end

            -- 3. Tank / Kendaraan / Kapal Pantai / Squad musuh -> Glide / Bomb / Hellfire / Ballistic / Cruise / Gun
            if not engaged and #surfaceTargets > 0 then
                if am.glide > 0 or am.bomb > 0 then
                    local act = (am.glide > 0) and "Glide" or "Bomb"
                    local qMax = (act == "Glide") and am.glide or am.bomb
                    local qList = {}
                    local cnt = math.min(math.max(qMax, 1), #surfaceTargets)
                    for _ = 1, cnt do
                        local t; t, surfIdx = pickNext(surfaceTargets, surfIdx)
                        if t then table.insert(qList, t.instance) end
                    end
                    if #qList > 0 then
                        pcall(function() R.HeliOrder:FireServer({action = act, units = {ac.model}, targets = qList}) end)
                        engaged = true
                    end
                elseif am.hellfire > 0 then
                    local t; t, surfIdx = pickNext(surfaceTargets, surfIdx)
                    if t then
                        pcall(function() R.HeliOrder:FireServer({action = "Attack", units = {ac.model}, target = t.instance, rounds = 2}) end)
                        engaged = true
                    end
                elseif am.albm > 0 or am.cruise > 0 then
                    local act = (am.albm > 0) and "Ballistic" or "Cruise"
                    local t; t, surfIdx = pickNext(surfaceTargets, surfIdx)
                    if t then
                        pcall(function() R.HeliOrder:FireServer({action = act, units = {ac.model}, target = t.instance, rounds = 1}) end)
                        engaged = true
                    end
                elseif am.gun > 0 then
                    local t; t, surfIdx = pickNext(surfaceTargets, surfIdx)
                    if t then
                        pcall(function() R.HeliOrder:FireServer({action = "Gun", units = {ac.model}, target = t.instance}) end)
                        engaged = true
                    end
                end
            end

            if engaged then
                S.airPatrolAttackCd[ac.model] = now + 5.5
                attackedNow = attackedNow + 1
            end
        end

        -- B. Jika tidak sedang menyerang target -> patroli melingkar garis pantai + dalam Mainland!
        if not engaged and (ac.isParked or now >= (S.airPatrolMoveCd[ac.model] or 0)) then
            S.airPatrolWpIdx = (S.airPatrolWpIdx % #wps) + 1
            local baseIdx = ((S.airPatrolWpIdx + idx - 2) % #wps) + 1
            local p1 = wps[baseIdx]
            local p2 = wps[(baseIdx % #wps) + 1]
            local p3 = wps[((baseIdx + 1) % #wps) + 1]
            local p4 = wps[((baseIdx + 2) % #wps) + 1]
            pcall(function()
                R.HeliOrder:FireServer({action = "Move", orders = {{unit = ac.model, position = p1}}})
                R.HeliOrder:FireServer({action = "Queue", orders = {{unit = ac.model, position = p2}}})
                R.HeliOrder:FireServer({action = "Queue", orders = {{unit = ac.model, position = p3}}})
                R.HeliOrder:FireServer({action = "Queue", orders = {{unit = ac.model, position = p4}}})
            end)
            S.airPatrolMoveCd[ac.model] = now + 26
            patrolledNow = patrolledNow + 1
        end
    end

    if attackedNow > 0 then
        F.setAirStatus(string.format("Mainland Patrol: %d pesawat menghajar %d musuh (Pantai & Dalam Mainland)!", attackedNow, #targets), C.bad)
    elseif #targets > 0 then
        F.setAirStatus(string.format("Mainland Patrol: %d musuh terdeteksi di Mainland/Pantai (%d pesawat aktif).", #targets, #readyCombat), C.warn)
    elseif patrolledNow > 0 then
        F.setAirStatus(string.format("Mainland Patrol: %d pesawat menyapu garis pantai & dalam Mainland...", patrolledNow), C.good)
    else
        F.setAirStatus(string.format("Mainland Patrol AKTIF: %d pesawat patroli pantai & dalam Mainland (aman, 0 musuh).", #readyCombat), C.good)
    end
end

function F.getAllLoadoutJetIds()
    local ids, seen = {}, {}
    local function addId(k)
        if type(k) == "string" and k ~= "" and not seen[k] then
            seen[k] = true
            table.insert(ids, k)
        end
    end
    for _, k in ipairs(D.AIR_LOADOUT_JETS) do addId(k) end
    if R.HeliKinds and type(R.HeliKinds.List) == "table" then
        for _, spec in ipairs(R.HeliKinds.List) do
            if type(spec) == "table" and spec.id then
                local hasLd = false
                if R.HeliKinds.HasLoadout then
                    local okH, vH = pcall(R.HeliKinds.HasLoadout, spec)
                    if okH then hasLd = (vH == true) end
                elseif type(spec.jet) == "table" and not spec.jet.noStores then
                    hasLd = true
                end
                if hasLd then addId(spec.id) end
            end
        end
    end
    if R.JetWeapons and type(R.JetWeapons.Airframes) == "table" then
        local extra = {}
        for k in pairs(R.JetWeapons.Airframes) do
            if not seen[k] then table.insert(extra, k) end
        end
        table.sort(extra)
        for _, k in ipairs(extra) do addId(k) end
    end
    return ids
end

function F.buildJetPresetLoadout(kindId, presetId)
    local af = nil
    local useModule = (R.JetWeapons and R.JetWeapons.Airframe and R.JetWeapons.Encode and R.JetWeapons.Fits) and true or false
    if useModule then
        local okAf, resAf = pcall(R.JetWeapons.Airframe, kindId)
        if okAf and type(resAf) == "table" and type(resAf.stations) == "table" then
            af = resAf
        end
    end
    if not af then
        af = D.AIR_BUILTIN_AIRFRAMES[kindId] or D.AIR_BUILTIN_AIRFRAMES.F15E
        useModule = false
    end
    if not af or type(af.stations) ~= "table" then return nil, "Airframe tidak dikenal: " .. tostring(kindId) end
    if presetId == "default" then
        return af.default, "Default"
    end

    local tbl = {}
    local builtIn = (useModule and R.JetWeapons and type(R.JetWeapons.BuiltIn) == "table") and R.JetWeapons.BuiltIn or (af.builtIn or {})
    local function fitsStation(mun, st)
        if useModule then
            local okF, vF = pcall(R.JetWeapons.Fits, mun, st)
            if okF then return vF == true end
        end
        local map = D.AIR_BUILTIN_FITS[mun]
        return (map and map[st] == true) or false
    end
    local function tryFit(st, candidates)
        for _, mun in ipairs(candidates) do
            if fitsStation(mun, st) then
                tbl[st] = mun
                return true
            end
        end
        return false
    end

    local curated = D.AIR_CURATED_PRESETS[kindId] and D.AIR_CURATED_PRESETS[kindId][presetId] or nil
    for _, st in ipairs(af.stations) do
        if builtIn[st] then
            tbl[st] = "GunPod"
        elseif curated and curated[st] and fitsStation(curated[st], st) then
            tbl[st] = curated[st]
        elseif presetId == "best" then
            tryFit(st, {"ALBM", "GlideBomb", "GBU31", "JDAM", "AMRAAM", "R77", "Sidewinder", "GunPod"})
        elseif presetId == "eco" then
            tryFit(st, {"GBU31", "JDAM", "AMRAAM", "R77", "Sidewinder", "GunPod"})
        elseif presetId == "patrol" then
            tryFit(st, {"GlideBomb", "GBU31", "JDAM", "AMRAAM", "R77", "Sidewinder", "GunPod"})
        elseif presetId == "albm" then
            tryFit(st, {"ALBM", "GlideBomb", "AMRAAM", "Sidewinder", "GunPod"})
        elseif presetId == "cruise" then
            tryFit(st, {"Cruise", "GlideBomb", "AMRAAM", "Sidewinder", "GunPod"})
        elseif presetId == "glide" then
            tryFit(st, {"GlideBomb", "AMRAAM", "Sidewinder", "GunPod"})
        elseif presetId == "heavy" then
            tryFit(st, {"GBU31", "JDAM", "AMRAAM", "Sidewinder", "GunPod"})
        elseif presetId == "cap" then
            tryFit(st, {"AMRAAM", "Sidewinder", "GunPod"})
        end
    end
    if useModule then
        local okE, enc = pcall(R.JetWeapons.Encode, tbl)
        if okE and type(enc) == "string" and enc ~= "" then
            return enc, presetId
        end
    end
    -- Fallback encoder built-in (identik dengan JetWeapons.Encode)
    local stList = {}
    for st in pairs(tbl) do table.insert(stList, st) end
    table.sort(stList)
    local out = {}
    for _, st in ipairs(stList) do
        local code = D.JET_MUNITION_CODES[tbl[st]]
        if code then table.insert(out, tostring(st) .. code) end
    end
    return table.concat(out), presetId
end

function F.describeLoadout(encodedStr)
    if type(encodedStr) ~= "string" or encodedStr == "" then return "(Kosong / Default)" end
    if R.JetWeapons and R.JetWeapons.Decode then
        local ok, dec = pcall(R.JetWeapons.Decode, encodedStr)
        if ok and type(dec) == "table" then
            local counts, order = {}, {}
            for _, mun in pairs(dec) do
                if not counts[mun] then table.insert(order, mun); counts[mun] = 0 end
                counts[mun] = counts[mun] + 1
            end
            table.sort(order)
            local parts = {}
            for _, mun in ipairs(order) do
                local info = R.JetWeapons.Munitions and R.JetWeapons.Munitions[mun]
                local nm = (info and info.short) or mun
                table.insert(parts, string.format("%dx %s", counts[mun], nm))
            end
            if #parts > 0 then return table.concat(parts, ", ") end
        end
    end
    -- Fallback decoder built-in jika module JetWeapons tidak tersedia
    local counts, order = {}, {}
    for _, code in string.gmatch(encodedStr, "(%d+)(%u)") do
        local nm = D.JET_CODE_LABELS[code] or code
        if not counts[nm] then table.insert(order, nm); counts[nm] = 0 end
        counts[nm] = counts[nm] + 1
    end
    table.sort(order)
    local parts = {}
    for _, nm in ipairs(order) do
        table.insert(parts, string.format("%dx %s", counts[nm], nm))
    end
    return (#parts > 0) and table.concat(parts, ", ") or encodedStr
end

function F.applyBulkLoadout(kindId, encodedStr, label)
    if not R.HeliBase then F.setAirStatus("HeliRemotes.Base tidak ditemukan!", C.bad); return end
    if type(encodedStr) ~= "string" or encodedStr == "" then F.setAirStatus("Loadout tidak valid / kosong.", C.bad); return end
    if S.airBusy then F.setAirStatus("Masih jalanin proses pesawat lain, tunggu / klik Batal.", C.warn); return end

    local groups = F.scanOwnAircraft()
    local g = groups[kindId]
    if not g or #g.units == 0 then
        F.setAirStatus("Kamu tidak punya pesawat tipe " .. tostring(kindId) .. ".", C.warn)
        return
    end

    local targets, skippedSame, notParked = {}, 0, 0
    for _, ac in ipairs(g.units) do
        if not ac.isParked then
            notParked = notParked + 1
        elseif ac.loadout == encodedStr then
            skippedSame = skippedSame + 1
        elseif ac.homeBase and ac.homeSpot then
            table.insert(targets, ac)
        end
    end

    if #targets == 0 then
        F.setAirStatus(string.format("Tidak ada jet %s perlu diubah (sama=%d, terbang=%d).", g.name, skippedSame, notParked), C.good)
        return
    end

    S.airBusy, S.airCancelReq = true, false
    UI.airCancelBtn.Visible = true
    UI.airLdCancelBtn.Visible = true
    F.setAirStatus(string.format("Apply %s ke %d %s parkir...", label, #targets, g.name), C.purple)

    task.spawn(function()
        local ok, err = pcall(function()
            local done = 0
            for _, ac in ipairs(targets) do
                if not S.alive or S.airCancelReq then break end
                if ac.model and ac.model.Parent and ac.model:GetAttribute("HeliMode") == "Parked" and ac.homeBase and ac.homeSpot then
                    R.HeliBase:FireServer(ac.homeBase, "Loadout", ac.homeSpot, encodedStr)
                    done = done + 1
                    F.setAirStatus(string.format("Apply %s: %d / %d (%s)...", label, done, #targets, g.name), C.purple)
                    task.wait(0.38)
                end
            end
            F.setAirStatus(S.airCancelReq
                and ("Dibatalkan (" .. done .. " jet diubah)")
                or string.format("SELESAI! %d %s diubah ke %s%s.", done, g.name, label,
                    notParked > 0 and (" (" .. notParked .. " masih terbang)") or ""), C.good)
        end)
        S.airBusy = false
        UI.airCancelBtn.Visible = false
        UI.airLdCancelBtn.Visible = false
        if not ok then F.setAirStatus("LoadoutErr: " .. tostring(err), C.bad) end
        if S.alive then F.safeRender() end
    end)
end

function F.applyAllJetsPreset(presetId, label)
    if not R.HeliBase then F.setAirStatus("HeliRemotes.Base tidak ditemukan!", C.bad); return end
    if S.airBusy then F.setAirStatus("Masih jalanin proses pesawat lain, tunggu / klik Batal.", C.warn); return end

    local groups = F.scanOwnAircraft()
    local jetIds = F.getAllLoadoutJetIds()
    local seenId = {}
    for _, k in ipairs(jetIds) do seenId[k] = true end
    for k, g in pairs(groups) do
        if g.hasLoadout and not seenId[k] then
            seenId[k] = true
            table.insert(jetIds, k)
        end
    end

    local targets, skippedSame, notParked, kindCount = {}, 0, 0, 0
    for _, kId in ipairs(jetIds) do
        local g = groups[kId]
        if g and #g.units > 0 then
            local enc = F.buildJetPresetLoadout(kId, presetId)
            if type(enc) == "string" and enc ~= "" then
                local addedForKind = 0
                for _, ac in ipairs(g.units) do
                    if not ac.isParked then
                        notParked = notParked + 1
                    elseif ac.loadout == enc then
                        skippedSame = skippedSame + 1
                    elseif ac.homeBase and ac.homeSpot then
                        table.insert(targets, {ac = ac, enc = enc, kindName = g.name})
                        addedForKind = addedForKind + 1
                    end
                end
                if addedForKind > 0 then kindCount = kindCount + 1 end
            end
        end
    end

    if #targets == 0 then
        F.setAirStatus(string.format("Semua jet parkir sudah pakai %s (sama=%d, terbang=%d).", label, skippedSame, notParked), C.good)
        return
    end

    S.airBusy, S.airCancelReq = true, false
    UI.airCancelBtn.Visible = true
    UI.airLdCancelBtn.Visible = true
    F.setAirStatus(string.format("Apply %s ke %d jet (%d tipe)...", label, #targets, kindCount), C.purple)

    task.spawn(function()
        local ok, err = pcall(function()
            local done = 0
            for _, item in ipairs(targets) do
                if not S.alive or S.airCancelReq then break end
                local ac = item.ac
                if ac.model and ac.model.Parent and ac.model:GetAttribute("HeliMode") == "Parked" and ac.homeBase and ac.homeSpot then
                    R.HeliBase:FireServer(ac.homeBase, "Loadout", ac.homeSpot, item.enc)
                    done = done + 1
                    F.setAirStatus(string.format("Apply %s: %d / %d (%s)...", label, done, #targets, item.kindName), C.purple)
                    task.wait(0.38)
                end
            end
            F.setAirStatus(S.airCancelReq
                and ("Dibatalkan (" .. done .. " jet diubah)")
                or string.format("SELESAI! %d jet (%d tipe) disetel ke %s%s.", done, kindCount, label,
                    notParked > 0 and (" (" .. notParked .. " masih terbang)") or ""), C.good)
        end)
        S.airBusy = false
        UI.airCancelBtn.Visible = false
        UI.airLdCancelBtn.Visible = false
        if not ok then F.setAirStatus("AllPresetErr: " .. tostring(err), C.bad) end
        if S.alive then F.safeRender() end
    end)
end

-- ============================================================
-- RIG CONQUEST (1 KAPAL TERBAIK + RUTE PESISIR + HANDOVER HP<=50% / PELURU+TORPEDO)
-- ============================================================
function F.getRigZones()
    local zones, byId = {}, {}
    local uid = LocalPlayer.UserId
    local resStates = ReplicatedStorage:FindFirstChild("ResourceSiteStates")

    local function readZoneState(zoneName, inst)
        local stObj = resStates and resStates:FindFirstChild("rig_" .. zoneName)
        local ownerId = tonumber(inst and inst:GetAttribute("CaptureOwnerUserId"))
        if ownerId == nil and stObj then ownerId = tonumber(stObj:GetAttribute("CaptureOwnerUserId")) end
        ownerId = ownerId or 0

        local ownerName = (inst and tostring(inst:GetAttribute("CaptureOwnerName") or "")) or ""
        if ownerName == "" and stObj then ownerName = tostring(stObj:GetAttribute("CaptureOwnerName") or "") end

        local state = (inst and tostring(inst:GetAttribute("CaptureState") or "")) or ""
        if state == "" and stObj then state = tostring(stObj:GetAttribute("CaptureState") or "") end
        if state == "" then state = (ownerId > 0) and "Captured" or "Uncaptured" end
        return ownerId, ownerName, state
    end

    local function addCandidate(inst)
        if not inst or not inst.Parent then return end
        local label = D.RIG_ZONES[inst.Name]
        if not label or byId[inst.Name] then return end
        local pos, radius = nil, 70
        if inst:IsA("BasePart") then
            pos = inst.Position
            radius = math.max(inst.Size.X, inst.Size.Z) * 0.5
        elseif inst:IsA("Model") then
            local okCf, cf, sz = pcall(function() return inst:GetBoundingBox() end)
            if okCf and cf then
                pos = cf.Position
                if sz then radius = math.max(sz.X, sz.Z) * 0.5 end
            end
        end
        if pos then
            D.rigPosCache[inst.Name] = {pos = pos, radius = math.clamp(radius, 35, 160)}
        end
        local cached = D.rigPosCache[inst.Name]
        local finalPos = pos or (cached and cached.pos) or nil
        local finalRad = pos and math.clamp(radius, 35, 160) or (cached and cached.radius) or 70
        local ownerId, ownerName, state = readZoneState(inst.Name, inst)
        local entry = {
            id = inst.Name,
            name = label,
            inst = inst,
            pos = finalPos,
            radius = finalRad,
            ownerId = ownerId,
            ownerName = ownerName,
            state = state,
            isMine = (ownerId == uid) and (state == "Captured"),
            isContested = (state == "Contested"),
        }
        byId[inst.Name] = entry
        table.insert(zones, entry)
    end

    -- 1. Sumber resmi & instan O(1): CollectionService tag "CaptureZone"
    if R.CollectionService then
        local okTag, tagged = pcall(function() return R.CollectionService:GetTagged("CaptureZone") end)
        if okTag and type(tagged) == "table" then
            for _, inst in ipairs(tagged) do addCandidate(inst) end
        end
    end

    -- 2. Fallback NON-rekursif (instan, tidak pernah membekukan Workspace)
    if #zones < 3 then
        local checkFolders = {
            Workspace,
            Workspace:FindFirstChild("CaptureZones"),
            Workspace:FindFirstChild("Islands"),
            Workspace:FindFirstChild("MiddleIsland"),
        }
        for zoneName in pairs(D.RIG_ZONES) do
            if not byId[zoneName] then
                for _, f in ipairs(checkFolders) do
                    if f then
                        local direct = f:FindFirstChild(zoneName)
                        if direct then addCandidate(direct); break end
                    end
                end
            end
        end
    end

    -- 3. Tetap tampilkan status live 3 Oil Rig dari ResourceSiteStates walaupun part sedang streamed out
    for zoneName, label in pairs(D.RIG_ZONES) do
        if not byId[zoneName] then
            local ownerId, ownerName, state = readZoneState(zoneName, nil)
            local cached = D.rigPosCache[zoneName]
            local entry = {
                id = zoneName,
                name = label,
                inst = nil,
                pos = cached and cached.pos or nil,
                radius = cached and cached.radius or 70,
                ownerId = ownerId,
                ownerName = ownerName,
                state = state,
                isMine = (ownerId == uid) and (state == "Captured"),
                isContested = (state == "Contested"),
            }
            byId[zoneName] = entry
            table.insert(zones, entry)
        end
    end

    table.sort(zones, function(a, b) return a.name < b.name end)
    return zones, byId
end

function F.scanRigPositionsAsync()
    if S.rigStreamScanning then return end
    if (os.clock() - (S.rigLastStreamAt or 0)) < 15 then return end
    if not LocalPlayer.RequestStreamAroundAsync then return end

    local cachedCount = 0
    for zName in pairs(D.RIG_ZONES) do
        if D.rigPosCache[zName] and D.rigPosCache[zName].pos then
            cachedCount = cachedCount + 1
        end
    end
    if cachedCount >= 3 then return end

    S.rigStreamScanning = true
    S.rigLastStreamAt = os.clock()

    task.spawn(function()
        pcall(function()
            local seaY = (R.ShipKinds and tonumber(R.ShipKinds.SeaLevel)) or 0
            local minX, maxX, minZ, maxZ = F.getMainlandPatrolBounds()
            local cx = (minX + maxX) * 0.5
            local cz = (minZ + maxZ) * 0.5
            local hx = math.max((maxX - minX) * 0.5, 900)
            local hz = math.max((maxZ - minZ) * 0.5, 900)

            local probes = {}
            -- 1. Ring laut dalam & luar sekeliling MiddleIsland
            for _, pad in ipairs({750, 1650}) do
                local rx, rz = hx + pad, hz + pad
                for i = 0, 11 do
                    local ang = (i / 12) * math.pi * 2
                    table.insert(probes, Vector3.new(cx + math.cos(ang) * rx, seaY, cz + math.sin(ang) * rz))
                end
            end
            -- 2. Titik tengah antara setiap plot player dan MiddleIsland (jalur laut antar pulau)
            local plotsFolder = Workspace:FindFirstChild("Plots")
            if plotsFolder then
                for _, p in ipairs(plotsFolder:GetChildren()) do
                    if p:IsA("BasePart") then
                        local pp = p.Position
                        for _, frac in ipairs({0.45, 0.65}) do
                            table.insert(probes, Vector3.new(
                                pp.X + (cx - pp.X) * frac,
                                seaY,
                                pp.Z + (cz - pp.Z) * frac
                            ))
                        end
                    end
                end
            end

            -- Urutkan dari yang paling dekat dengan plot kita agar Oil Rig terdekat ketemu duluan
            local myPlotC = F.getPlotCoastalBounds()
            if myPlotC then
                table.sort(probes, function(a, b)
                    return (a - myPlotC).Magnitude < (b - myPlotC).Magnitude
                end)
            end

            for _, pt in ipairs(probes) do
                if not S.alive or not S.rigEnabled then break end
                local foundNow = 0
                for zName in pairs(D.RIG_ZONES) do
                    if D.rigPosCache[zName] and D.rigPosCache[zName].pos then
                        foundNow = foundNow + 1
                    end
                end
                if foundNow >= 3 then break end

                pcall(function() LocalPlayer:RequestStreamAroundAsync(pt, 1.0) end)
                pcall(F.getRigZones)

                foundNow = 0
                for zName in pairs(D.RIG_ZONES) do
                    if D.rigPosCache[zName] and D.rigPosCache[zName].pos then
                        foundNow = foundNow + 1
                    end
                end
                if S.rigPhase == "SCANNING" then
                    F.setRigStatus(string.format("Memindai posisi Oil Rig di laut... (%d/3 ketemu)", foundNow), C.accent)
                end
                if foundNow >= 3 then break end
                task.wait(0.05)
            end
        end)
        S.rigStreamScanning = false
        if S.alive then pcall(F.safeRender) end
    end)
end

function F.getShipPos(ship)
    if not ship or not ship.Parent then return nil end
    local st = ship:GetAttribute("ShipState")
    if typeof(st) == "Vector3" then
        local seaY = (R.ShipKinds and tonumber(R.ShipKinds.SeaLevel)) or 0
        return Vector3.new(st.X, seaY, st.Y)
    end
    local okP, cf = pcall(function() return ship:GetPivot() end)
    return (okP and cf) and cf.Position or nil
end

function F.getShipSpec(ship)
    if not ship or not ship.Parent then return nil end
    if R.ShipKinds and R.ShipKinds.Of then
        local ok, spec = pcall(R.ShipKinds.Of, ship)
        if ok and spec then return spec end
    end
    local kind = ship:GetAttribute("ShipKind")
    if R.ShipKinds and R.ShipKinds.ById and kind then
        return R.ShipKinds.ById[kind]
    end
    return nil
end

function F.getShipOrdnanceInfo(ship, spec)
    local info = {
        ashmCur = 0, ashmMax = 0,
        aswCur = 0, aswMax = 0,
        ordCur = 0, ordMax = 0,
        hasGun = false,
        ammoByWeapon = {},
        ashmWeapons = {},
        aswWeapons = {},
        gunWeapon = nil,
    }
    if not ship or not spec then return info end

    local function readAmmo(wKey, maxCnt)
        local attrName = (R.ShipKinds and R.ShipKinds.AmmoAttribute) and R.ShipKinds.AmmoAttribute(wKey) or ("Ammo_" .. wKey)
        local raw = ship:GetAttribute(attrName)
        local cur = (raw ~= nil) and math.max(tonumber(raw) or 0, 0) or maxCnt
        info.ammoByWeapon[wKey] = cur
        return cur
    end

    local seenW = {}
    if type(spec.vls) == "table" then
        for _, cell in ipairs(spec.vls) do
            if type(cell.loadout) == "table" then
                for _, pair in ipairs(cell.loadout) do
                    local wKey, cnt = pair[1], tonumber(pair[2]) or 0
                    if wKey and cnt > 0 then
                        if D.RIG_ASHM_WEAPONS[wKey] then
                            info.ashmMax = info.ashmMax + cnt
                            if not seenW[wKey] then
                                seenW[wKey] = true
                                info.ashmCur = info.ashmCur + readAmmo(wKey, cnt)
                                table.insert(info.ashmWeapons, wKey)
                            end
                        elseif D.RIG_TORP_WEAPONS[wKey] then
                            info.aswMax = info.aswMax + cnt
                            if not seenW[wKey] then
                                seenW[wKey] = true
                                info.aswCur = info.aswCur + readAmmo(wKey, cnt)
                                table.insert(info.aswWeapons, wKey)
                            end
                        end
                    end
                end
            end
        end
    end

    if type(spec.torpedo) == "table" and spec.torpedo.weapon then
        local wKey = spec.torpedo.weapon
        local cnt = tonumber(spec.torpedo.count) or 0
        if cnt > 0 then
            info.aswMax = info.aswMax + cnt
            if not seenW[wKey] then
                seenW[wKey] = true
                info.aswCur = info.aswCur + readAmmo(wKey, cnt)
                table.insert(info.aswWeapons, wKey)
            end
        end
    end

    if type(spec.rockets) == "table" and spec.rockets.weapon then
        local wKey = spec.rockets.weapon
        local cnt = tonumber(spec.rockets.count) or 0
        if cnt > 0 then
            info.ashmMax = info.ashmMax + cnt
            if not seenW[wKey] then
                seenW[wKey] = true
                info.ashmCur = info.ashmCur + readAmmo(wKey, cnt)
                table.insert(info.ashmWeapons, wKey)
            end
        end
    end

    if type(spec.gun) == "table" and spec.gun.weapon then
        info.hasGun = true
        info.gunWeapon = spec.gun.weapon
    end

    info.ordCur = info.ashmCur + info.aswCur
    info.ordMax = info.ashmMax + info.aswMax
    return info
end

function F.scanOwnShips()
    local list, byModel = {}, {}
    local shipsFolder = Workspace:FindFirstChild("Ships")
    if not shipsFolder then return list, byModel end
    local uid = LocalPlayer.UserId

    for _, m in ipairs(shipsFolder:GetChildren()) do
        if m:IsA("Model") and m:GetAttribute("OwnerUserId") == uid then
            local spec = F.getShipSpec(m)
            local kind = tostring(m:GetAttribute("ShipKind") or (spec and spec.id) or m.Name)
            local rank = D.RIG_SHIP_RANK[kind]
            if rank == nil then
                local isLandShip = (spec and spec.landing ~= nil) or (F.isLandingCraft and F.isLandingCraft(m, spec))
                rank = (not isLandShip and spec and (spec.gun or spec.torpedo or spec.vls)) and 15 or 0
            end
            local destroyed = (m:GetAttribute("Destroyed") == true)
            local readiness = (R.ShipKinds and R.ShipKinds.ReadinessOf) and R.ShipKinds.ReadinessOf(m) or tostring(m:GetAttribute("Readiness") or "Active")
            local repairing = (m:GetAttribute("Repairing") == true)
            local maxHp = tonumber(m:GetAttribute("ShipHealthMax")) or (spec and tonumber(spec.health)) or 1000
            local hp = tonumber(m:GetAttribute("ShipHealth"))
            if hp == nil then hp = maxHp end
            local hpPct = (maxHp > 0) and (hp / maxHp) or 1
            local order = tostring(m:GetAttribute("ShipOrder") or "")
            local pos = F.getShipPos(m)
            local ord = F.getShipOrdnanceInfo(m, spec)
            local hasAmmo = (ord.ordMax == 0) or (ord.ordCur > 0)
            local canOperate = (rank > 0) and (not destroyed) and (readiness == "Active") and (not repairing) and (pos ~= nil)
            local canStartOrRelieve = canOperate and (hpPct > 0.55) and hasAmmo

            local rec = {
                model = m,
                kind = kind,
                name = (spec and spec.name) or kind,
                rank = rank,
                spec = spec,
                hp = hp,
                maxHp = maxHp,
                hpPct = hpPct,
                order = order,
                isMoored = (order == "Moored"),
                isLeavingPort = (order == "Leaving port"),
                isIdle = (order == "" or order == "Idle" or order == "Hold" or order == "Holding"),
                isBlocked = (order == "Blocked"),
                isSub = (spec and spec.submarine == true) or false,
                readiness = readiness,
                repairing = repairing,
                destroyed = destroyed,
                pos = pos,
                ord = ord,
                hasAmmo = hasAmmo,
                canOperate = canOperate,
                canStartOrRelieve = canStartOrRelieve,
                homePort = m:GetAttribute("HomePort"),
                homeBerth = tonumber(m:GetAttribute("HomeBerth")),
            }
            table.insert(list, rec)
            byModel[m] = rec
        end
    end

    table.sort(list, function(a, b)
        if a.canStartOrRelieve ~= b.canStartOrRelieve then return a.canStartOrRelieve end
        if a.rank ~= b.rank then return a.rank > b.rank end
        if math.abs(a.hpPct - b.hpPct) > 0.05 then return a.hpPct > b.hpPct end
        return a.ord.ordCur > b.ord.ordCur
    end)
    return list, byModel
end

function F.findPortAndBerth(ship)
    if not ship or not ship.Parent then return nil, nil end
    local homePortId = ship:GetAttribute("HomePort")
    local rawBerth = tonumber(ship:GetAttribute("HomeBerth"))
    if not homePortId or not rawBerth then return nil, nil end
    local pr = Workspace:FindFirstChild("PlacedRoads")
    if not pr then return nil, nil end
    local uid = LocalPlayer.UserId
    local berthSlot = (R.ShipKinds and tonumber(R.ShipKinds.BerthSlot)) or 100
    local berthIdx = rawBerth % berthSlot
    if berthIdx <= 0 then berthIdx = rawBerth end
    for _, b in ipairs(pr:GetChildren()) do
        if b:IsA("Model") and b:GetAttribute("PlacementOwnerUserId") == uid then
            local pid = b:GetAttribute("PlacementId")
            if pid == homePortId or (pid ~= nil and tostring(pid) == tostring(homePortId)) then
                return b, berthIdx
            end
        end
    end
    return nil, nil
end

function F.deployShipIfMoored(ship)
    if not ship or not ship.Parent or not R.NavalYardAction then return false, "NavalYardAction tidak ditemukan" end
    if ship:GetAttribute("ShipOrder") ~= "Moored" then return false, nil end
    local now = os.clock()
    if now < (S.rigDeployCooldown[ship] or 0) then return false, nil end
    local portBld, berthIdx = F.findPortAndBerth(ship)
    if not portBld or not berthIdx then return false, "Port/Berth kapal tidak ditemukan" end
    S.rigDeployCooldown[ship] = now + 3.5
    local ok, resOk, resMsg = pcall(function() return R.NavalYardAction:InvokeServer("Deploy", portBld, berthIdx) end)
    if not ok then
        return false, tostring(resOk)
    end
    if resOk == false then
        return false, tostring(resMsg or "Deploy ditolak server")
    end
    return true, nil
end

function F.repairShipIfMoored(ship)
    if not ship or not ship.Parent or not R.NavalYardAction then return false end
    if ship:GetAttribute("ShipOrder") ~= "Moored" then return false end
    if ship:GetAttribute("Repairing") == true then return false end
    local spec = F.getShipSpec(ship)
    local maxHp = tonumber(ship:GetAttribute("ShipHealthMax")) or (spec and tonumber(spec.health)) or 1000
    local hp = tonumber(ship:GetAttribute("ShipHealth")) or maxHp
    if hp >= maxHp - 1 then return false end
    local portBld, berthIdx = F.findPortAndBerth(ship)
    if not portBld or not berthIdx then return false end
    local ok = pcall(function() R.NavalYardAction:InvokeServer("Repair", portBld, berthIdx) end)
    return ok
end

function F.getPlotCoastalBounds()
    local plot = F.findEnemyPlot(LocalPlayer.UserId)
    if not plot then return nil, 250 end
    local seaY = (R.ShipKinds and tonumber(R.ShipKinds.SeaLevel)) or 0
    if plot:IsA("BasePart") then
        local r = math.max(plot.Size.X, plot.Size.Z) * 0.5
        return Vector3.new(plot.Position.X, seaY, plot.Position.Z), math.clamp(r, 120, 900)
    elseif plot:IsA("Model") then
        local ok, cf, sz = pcall(function() return plot:GetBoundingBox() end)
        if ok and cf and sz then
            local r = math.max(sz.X, sz.Z) * 0.5
            return Vector3.new(cf.Position.X, seaY, cf.Position.Z), math.clamp(r, 120, 900)
        end
    end
    return nil, 250
end

function F.isWaterPointSafe(x, z, clearance)
    local seaY = (R.ShipKinds and R.ShipKinds.SeaLevel) or 0
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    local ex = {}
    for _, n in ipairs({"Ships", "Helicopters", "NavalFx", "NavalTorpedoes", "GroupOrderMarkers"}) do
        local f = Workspace:FindFirstChild(n)
        if f then table.insert(ex, f) end
    end
    if R.CollectionService then
        local okT, cz = pcall(function() return R.CollectionService:GetTagged("CaptureZone") end)
        if okT and type(cz) == "table" then
            for _, p in ipairs(cz) do table.insert(ex, p) end
        end
    end
    if LocalPlayer.Character then table.insert(ex, LocalPlayer.Character) end
    rp.FilterDescendantsInstances = ex

    local function checkOne(px, pz)
        local hit = Workspace:Raycast(Vector3.new(px, seaY + 140, pz), Vector3.new(0, -165, 0), rp)
        if not hit then return true end
        if hit.Material == Enum.Material.Water then return true end
        if hit.Position.Y <= seaY - 2.5 then return true end
        return false
    end

    if not checkOne(x, z) then return false end
    local c = clearance or 20
    if c > 0 then
        if not checkOne(x + c, z) or not checkOne(x - c, z) or not checkOne(x, z + c) or not checkOne(x, z - c) then
            return false
        end
    end
    return true
end

function F.isWaterLineClear(p1, p2, clearance)
    local dx, dz = p2.X - p1.X, p2.Z - p1.Z
    local dist = math.sqrt(dx * dx + dz * dz)
    if dist < 40 then return true end
    local steps = math.clamp(math.floor(dist / 65), 2, 24)
    for i = 1, steps - 1 do
        local t = i / steps
        if not F.isWaterPointSafe(p1.X + dx * t, p1.Z + dz * t, clearance or 16) then
            return false
        end
    end
    return true
end

function F.buildCoastalRoute(startPos, targetPos, blockedBump)
    local seaY = (R.ShipKinds and R.ShipKinds.SeaLevel) or 0
    local bump = math.max(tonumber(blockedBump) or 0, 0)
    local dst = Vector3.new(targetPos.X, seaY, targetPos.Z)
    local src = Vector3.new(startPos.X, seaY, startPos.Z)
    local waypoints = {}

    local plotCenter, plotRadius = F.getPlotCoastalBounds()
    local nearOwnPlot = false
    if plotCenter then
        local dPlot = (Vector3.new(src.X, 0, src.Z) - Vector3.new(plotCenter.X, 0, plotCenter.Z)).Magnitude
        nearOwnPlot = (dPlot <= plotRadius + 260)
    end

    -- 1. Jika berangkat dekat plot kita atau garis lurus terhalang daratan, susuri garis pantai plot kita
    if plotCenter and (nearOwnPlot or not F.isWaterLineClear(src, dst, 18)) then
        local aStart = math.atan2(src.Z - plotCenter.Z, src.X - plotCenter.X)
        local aEnd = math.atan2(dst.Z - plotCenter.Z, dst.X - plotCenter.X)
        local diff = aEnd - aStart
        while diff > math.pi do diff = diff - 2 * math.pi end
        while diff < -math.pi do diff = diff + 2 * math.pi end

        local baseRing = plotRadius + 85 + bump * 45
        local arcSteps = math.clamp(math.ceil(math.abs(diff) / (math.pi / 6)), 1, 5)
        local curPt = src
        for i = 1, arcSteps do
            local ang = aStart + diff * (i / arcSteps)
            local chosen = nil
            for extra = 0, 260, 45 do
                local r = baseRing + extra
                local cx = plotCenter.X + math.cos(ang) * r
                local cz = plotCenter.Z + math.sin(ang) * r
                if F.isWaterPointSafe(cx, cz, 20) then
                    chosen = Vector3.new(cx, seaY, cz)
                    break
                end
            end
            if chosen then
                table.insert(waypoints, chosen)
                curPt = chosen
                if F.isWaterLineClear(curPt, dst, 18) then break end
            end
        end
    end

    -- 2. Jika segmen terakhir ke rig masih terhalang pulau/daratan, cari detour laut terbuka kiri/kanan
    local lastPt = (#waypoints > 0) and waypoints[#waypoints] or src
    if not F.isWaterLineClear(lastPt, dst, 18) then
        local dir = Vector3.new(dst.X - lastPt.X, 0, dst.Z - lastPt.Z)
        local len = dir.Magnitude
        if len > 1 then
            local perp = Vector3.new(-dir.Z / len, 0, dir.X / len)
            local mid = Vector3.new((lastPt.X + dst.X) * 0.5, seaY, (lastPt.Z + dst.Z) * 0.5)
            local bestMid = nil
            for _, off in ipairs({180 + bump * 55, 340 + bump * 65, 520 + bump * 75, 760}) do
                for _, side in ipairs({1, -1}) do
                    local cand = mid + perp * (off * side)
                    if F.isWaterPointSafe(cand.X, cand.Z, 22) and F.isWaterLineClear(lastPt, cand, 16) and F.isWaterLineClear(cand, dst, 16) then
                        bestMid = Vector3.new(cand.X, seaY, cand.Z)
                        break
                    end
                end
                if bestMid then break end
            end
            if bestMid then table.insert(waypoints, bestMid) end
        end
    end

    table.insert(waypoints, dst)
    return waypoints
end

function F.sendShipRoute(ship, waypoints)
    if not ship or not ship.Parent or not R.ShipOrder or #waypoints == 0 then return false end
    pcall(function()
        R.ShipOrder:FireServer({
            action = "Move",
            orders = {{unit = ship, position = waypoints[1]}},
        })
    end)
    for i = 2, #waypoints do
        local wp = waypoints[i]
        pcall(function()
            R.ShipOrder:FireServer({
                action = "Queue",
                orders = {{unit = ship, position = wp}},
            })
        end)
    end
    return true
end

function F.ensureShipCombatModes(ship)
    if not ship or not ship.Parent or not R.NavalSetMode then return end
    if ship:GetAttribute("AutoFire") ~= true then
        pcall(function() R.NavalSetMode:FireServer({ship}, "fire", true) end)
    end
    if ship:GetAttribute("AutoAir") ~= true then
        pcall(function() R.NavalSetMode:FireServer({ship}, "air", true) end)
    end
end

function F.engageRigEnemies(shipRec, rigPos)
    if not shipRec or not shipRec.model or not shipRec.model.Parent or not R.NavalFire then return 0, false end
    local ship = shipRec.model
    local spec = shipRec.spec
    if not spec then return 0, false end
    local myPos = shipRec.pos
    if not myPos then return 0, false end

    local uid = LocalPlayer.UserId
    local allied = {}
    for idStr in string.gmatch(tostring(LocalPlayer:GetAttribute("AlliedUserIds") or ""), "%d+") do
        local n = tonumber(idStr)
        if n then allied[n] = true end
    end

    local hostiles = {}
    local enemySubNear = false
    local shipsFolder = Workspace:FindFirstChild("Ships")
    if shipsFolder then
        for _, m in ipairs(shipsFolder:GetChildren()) do
            if m ~= ship and m:IsA("Model") and m:GetAttribute("Destroyed") ~= true then
                local owner = tonumber(m:GetAttribute("OwnerUserId")) or 0
                local fac = tostring(m:GetAttribute("Faction") or "")
                local isHostile = (fac == "Hostile") or (owner > 0 and owner ~= uid and not allied[owner])
                if isHostile then
                    local hp = tonumber(m:GetAttribute("ShipHealth")) or 1
                    if hp > 0 then
                        local ePos = F.getShipPos(m)
                        if ePos then
                            local dShip = (ePos - myPos).Magnitude
                            local dRig = rigPos and (ePos - rigPos).Magnitude or dShip
                            if dShip <= 4100 then
                                local eSpec = F.getShipSpec(m)
                                local isSub = (eSpec and eSpec.submarine == true) or ((tonumber(m:GetAttribute("Depth")) or 0) > 2)
                                local submerged = (tonumber(m:GetAttribute("Depth")) or 0) > 3
                                if isSub and (dShip <= 1600 or dRig <= 900) then enemySubNear = true end
                                -- Prioritas tinggi jika di dekat rig atau dekat kapal kita
                                local score = dShip
                                if dRig <= 700 then score = score - 1200 end
                                if dShip <= 900 then score = score - 600 end
                                table.insert(hostiles, {
                                    model = m, pos = ePos, dist = dShip, dRig = dRig,
                                    isSub = isSub, submerged = submerged, score = score,
                                })
                            end
                        end
                    end
                end
            end
        end
    end

    if #hostiles == 0 then return 0, false end
    table.sort(hostiles, function(a, b) return a.score < b.score end)

    local cdMap = S.rigWeaponCooldown[ship]
    if not cdMap then cdMap = {}; S.rigWeaponCooldown[ship] = cdMap end
    local now = os.clock()
    local weaponsTbl = (R.ShipKinds and R.ShipKinds.Weapons) or {}
    local ord = shipRec.ord
    local firedCount = 0

    local function tryFireWeapon(wKey, allowSub, allowSurface, isUnlimited)
        if not wKey then return end
        local wDef = weaponsTbl[wKey]
        if not wDef then return end
        if now < (cdMap[wKey] or 0) then return end
        if not isUnlimited and (ord.ammoByWeapon[wKey] or 0) <= 0 then return end
        local maxR = tonumber(wDef.range) or 600
        local minR = tonumber(wDef.minRange) or 0
        for _, t in ipairs(hostiles) do
            if t.dist <= maxR and t.dist >= minR then
                local okType = (t.submerged and allowSub) or (not t.submerged and ((t.isSub and allowSub) or allowSurface))
                if okType then
                    local okF = pcall(function()
                        R.NavalFire:FireServer({
                            ships = {ship},
                            weapon = wKey,
                            target = t.model,
                            rounds = 1,
                        })
                    end)
                    if okF then
                        local cd = tonumber(wDef.ripple) or tonumber(wDef.reload) or 1.4
                        cdMap[wKey] = now + math.max(cd, 0.9)
                        firedCount = firedCount + 1
                    end
                    return
                end
            end
        end
    end

    -- 1. Anti-ship missiles (Vulkan, Harpoon, AShM) & Rockets -> kapal permukaan
    for _, wKey in ipairs(ord.ashmWeapons) do
        tryFireWeapon(wKey, false, true, false)
    end
    -- 2. ASROC & Torpedo -> kapal selam (dan kapal permukaan untuk Mk48/Type53)
    for _, wKey in ipairs(ord.aswWeapons) do
        local wDef = weaponsTbl[wKey]
        local subOnly = (wDef and wDef.antiSubmarine == true) or false
        tryFireWeapon(wKey, true, not subOnly, false)
    end
    -- 3. Meriam utama (selalu aktif pada jarak tembak, termasuk 1-hit small boats)
    if ord.hasGun and ord.gunWeapon then
        tryFireWeapon(ord.gunWeapon, false, true, true)
    end

    return firedCount, enemySubNear
end

function F.pickBestShipCandidate(shipList, excludeModel, preferHealthy)
    local best, fallback = nil, nil
    for _, rec in ipairs(shipList) do
        if rec.model ~= excludeModel and rec.canStartOrRelieve then
            if rec.hpPct >= (preferHealthy or 0.75) then
                best = rec
                break
            elseif not fallback then
                fallback = rec
            end
        end
    end
    return best or fallback
end

function F.tickRigConquest()
    local shipList, byModel = F.scanOwnShips()
    local rigZones, rigById = F.getRigZones()

    -- Auto-repair kapal yang baru pulang ke pelabuhan (Moored)
    if S.rigAutoRepair then
        for retShip in pairs(S.rigReturningShips) do
            if not retShip or not retShip.Parent then
                S.rigReturningShips[retShip] = nil
            else
                local rec = byModel[retShip]
                if not rec or rec.destroyed then
                    S.rigReturningShips[retShip] = nil
                elseif rec.isMoored then
                    if rec.hp >= rec.maxHp - 1 then
                        S.rigReturningShips[retShip] = nil
                    elseif not rec.repairing then
                        F.repairShipIfMoored(retShip)
                    end
                end
            end
        end
    end

    if not S.rigEnabled then
        S.rigPhase = "IDLE"
        return
    end

    -- 1. Validasi kapal aktif
    local activeRec = S.rigActiveShip and byModel[S.rigActiveShip] or nil
    if activeRec and (activeRec.destroyed or activeRec.readiness ~= "Active" or activeRec.repairing) then
        activeRec = nil
        S.rigActiveShip = nil
    end

    if not activeRec then
        -- Jika kapal pengganti sedang jalan, promosikan langsung!
        local relRec = S.rigReliefShip and byModel[S.rigReliefShip] or nil
        if relRec and relRec.canOperate then
            S.rigActiveShip = relRec.model
            S.rigReliefShip = nil
            activeRec = relRec
            F.setRigStatus(string.format("Kapal pengganti %s langsung naik jadi Kapal Aktif!", relRec.name), C.accent)
        else
            local pick = F.pickBestShipCandidate(shipList, nil, 0.70)
            if not pick then
                S.rigEnabled = false
                S.rigActiveShip = nil
                S.rigReliefShip = nil
                S.rigPhase = "IDLE"
                F.setRigStatus("Rig Conquest OFF otomatis: tidak ada kapal tempur siap (HP>55% & berpeluru)!", C.bad)
                return
            end
            S.rigActiveShip = pick.model
            activeRec = pick
            S.rigBlockedCount = 0
            S.rigLastMoveAt = 0
            F.setRigStatus(string.format("Kapal terbaik dipilih: %s (HP %.0f%% | Msl:%d Torp:%d)",
                pick.name, pick.hpPct * 100, pick.ord.ashmCur, pick.ord.aswCur), C.good)
        end
    end

    -- Pastikan AutoFire + AutoAir ON pada kapal aktif
    local now = os.clock()
    if now - S.rigLastModeAt >= 3 then
        S.rigLastModeAt = now
        F.ensureShipCombatModes(activeRec.model)
        if S.rigReliefShip and S.rigReliefShip.Parent then
            F.ensureShipCombatModes(S.rigReliefShip)
        end
    end

    -- 2. Pilih target Oil Rig (pastikan rig saat ini benar-benar sudah keambil sebelum pindah)
    local targetRig = nil
    if S.rigManualZone and rigById[S.rigManualZone] then
        local mr = rigById[S.rigManualZone]
        if mr.pos and (not mr.isMine or mr.isContested) then
            targetRig = mr
        elseif mr.isMine and not mr.isContested then
            S.rigManualZone = nil
        end
    end
    if not targetRig and S.rigTargetZone and rigById[S.rigTargetZone] then
        local curRig = rigById[S.rigTargetZone]
        if curRig.pos and (not curRig.isMine or curRig.isContested) then
            targetRig = curRig
        end
    end

    local refPos = activeRec.pos
    if activeRec.isMoored then
        local plotC = F.getPlotCoastalBounds()
        if plotC then refPos = plotC end
    end

    if not targetRig then
        -- Cari rig terdekat yang BELUM kita kuasai / sedang contested (dan koordinatnya termuat)
        local bestDist = math.huge
        for _, z in ipairs(rigZones) do
            if z.pos and (not z.isMine or z.isContested) then
                local d = refPos and (z.pos - refPos).Magnitude or 0
                if d < bestDist then
                    bestDist = d
                    targetRig = z
                end
            end
        end
        -- Jika 3/3 sudah milik kita, jaga rig terdekat dari kapal aktif
        if not targetRig and #rigZones > 0 then
            local bestHold = math.huge
            for _, z in ipairs(rigZones) do
                if z.pos then
                    local d = refPos and (z.pos - refPos).Magnitude or 0
                    if d < bestHold then
                        bestHold = d
                        targetRig = z
                    end
                end
            end
        end
        S.rigTargetZone = targetRig and targetRig.id or nil
        if S.rigTargetZone ~= S.rigLastZoneId then
            S.rigLastZoneId = S.rigTargetZone
            S.rigLastMoveAt = 0
            S.rigBlockedCount = 0
        end
    end

    -- 3. Tempur aktif (nembak terus selama perjalanan & di zona rig)
    local _, enemySubNear = F.engageRigEnemies(activeRec, targetRig and targetRig.pos or nil)

    -- 4. Cek syarat ganti kapal: HP <= 50% ATAU peluru+torpedo habis (atau torpedo habis saat ada kapal selam)
    local needsSwap, swapReason = false, nil
    if activeRec.hpPct <= 0.50 then
        needsSwap = true
        swapReason = string.format("HP %.0f%% (<=50%%)", activeRec.hpPct * 100)
    elseif activeRec.ord.ordMax > 0 and activeRec.ord.ordCur <= 0 then
        needsSwap = true
        swapReason = "Peluru & Torpedo habis (0)"
    elseif activeRec.ord.aswMax > 0 and activeRec.ord.aswCur <= 0 and enemySubNear then
        needsSwap = true
        swapReason = "Torpedo habis vs kapal selam"
    end

    local function isShipStalled(shipModel, curPos)
        if not shipModel or not curPos then return false end
        local prev = S.rigShipLastPos[shipModel]
        if not prev then
            S.rigShipLastPos[shipModel] = {pos = curPos, at = now}
            return false
        end
        if (now - prev.at) >= 5.0 then
            local moved = (Vector3.new(curPos.X - prev.pos.X, 0, curPos.Z - prev.pos.Z)).Magnitude
            S.rigShipLastPos[shipModel] = {pos = curPos, at = now}
            return moved < 12
        end
        return false
    end

    if needsSwap then
        local relRec = S.rigReliefShip and byModel[S.rigReliefShip] or nil
        if relRec and (not relRec.canOperate or relRec.hpPct <= 0.50 or not relRec.hasAmmo) then
            relRec = nil
            S.rigReliefShip = nil
        end
        if not relRec then
            relRec = F.pickBestShipCandidate(shipList, activeRec.model, 0.70)
            if relRec then
                S.rigReliefShip = relRec.model
                S.rigLastReliefMoveAt = 0
                S.rigReliefBlockedCount = 0
            end
        end

        -- TIDAK ADA KAPAL PENGGANTI -> OFF OTOMATIS + TARIK PULANG KAPAL AKTIF AGAR TIDAK MATI SIA-SIA!
        if not relRec then
            if R.NavalReturn then
                pcall(function() R.NavalReturn:FireServer({activeRec.model}) end)
            end
            S.rigReturningShips[activeRec.model] = true
            S.rigEnabled = false
            S.rigActiveShip = nil
            S.rigReliefShip = nil
            S.rigPhase = "IDLE"
            F.setRigStatus(string.format("OFF otomatis: %s (%s) & tidak ada pengganti -> %s ditarik pulang!",
                activeRec.name, swapReason, activeRec.name), C.bad)
            return
        end

        -- Ada kapal pengganti: aktifkan & kirim menyusul ke dekat kapal aktif; kapal aktif TETAP bertahan dulu!
        S.rigPhase = "HANDOVER"
        F.ensureShipCombatModes(relRec.model)
        F.engageRigEnemies(relRec, activeRec.pos)

        local distReliefToActive = (relRec.pos - activeRec.pos).Magnitude
        local distReliefToRig = targetRig and (relRec.pos - targetRig.pos).Magnitude or distReliefToActive
        local handoffReady = (not relRec.isMoored) and (not relRec.isLeavingPort) and (
            distReliefToActive <= 200
            or (targetRig ~= nil and distReliefToRig <= math.max(targetRig.radius + 35, 150))
        )

        if handoffReady then
            -- SERAH TERIMA! Baru sekarang kapal lama di-ReturnToPort
            local oldModel = activeRec.model
            local oldName = activeRec.name
            if R.NavalReturn then
                pcall(function() R.NavalReturn:FireServer({oldModel}) end)
            end
            S.rigReturningShips[oldModel] = true
            S.rigActiveShip = relRec.model
            S.rigReliefShip = nil
            S.rigBlockedCount = 0
            S.rigLastMoveAt = 0
            S.rigShipLastPos[relRec.model] = nil
            activeRec = relRec
            F.setRigStatus(string.format("Handover sukses! %s ambil alih, %s (%s) pulang ke port.",
                relRec.name, oldName, swapReason), C.good)
        elseif relRec.isMoored then
            S.rigLastReliefMoveAt = 0
            S.rigShipLastPos[relRec.model] = nil
            local _, relDepErr = F.deployShipIfMoored(relRec.model)
            F.setRigStatus(relDepErr
                and ("HANDOVER Deploy gagal (" .. relRec.name .. "): " .. relDepErr)
                or string.format("HANDOVER (%s): Deploy pengganti %s dari port...", swapReason, relRec.name), C.warn)
        elseif relRec.isLeavingPort then
            S.rigLastReliefMoveAt = 0
            S.rigShipLastPos[relRec.model] = nil
            F.setRigStatus(string.format("HANDOVER (%s): Pengganti %s sedang keluar dermaga...", swapReason, relRec.name), C.warn)
        else
            local relStalled = isShipStalled(relRec.model, relRec.pos)
            if relRec.isBlocked or relStalled then S.rigReliefBlockedCount = (S.rigReliefBlockedCount + 1) % 5 end
            if S.rigLastReliefMoveAt == 0 or relRec.isBlocked or relRec.isIdle or relStalled or (now - S.rigLastReliefMoveAt >= 18.0) then
                S.rigLastReliefMoveAt = now
                local destPos = activeRec.pos or (targetRig and targetRig.pos)
                if destPos then
                    local wp = F.buildCoastalRoute(relRec.pos, destPos, S.rigReliefBlockedCount)
                    F.sendShipRoute(relRec.model, wp)
                end
            end
            F.setRigStatus(string.format("HANDOVER (%s): %s bertahan, pengganti %s menuju lokasi (%.0f studs)...",
                swapReason, activeRec.name, relRec.name, distReliefToActive), C.warn)
        end
    else
        -- Tidak butuh swap; jika sebelumnya ada relief ship yang belum jadi dipakai, biarkan tidak dipakai
        if S.rigReliefShip and S.rigReliefShip ~= activeRec.model then
            S.rigReliefShip = nil
        end
    end

    -- 5. Gerakkan kapal aktif ke target rig lewat rute pesisir plot kita
    if not targetRig then
        S.rigPhase = "SCANNING"
        F.scanRigPositionsAsync()
        F.setRigStatus("Memindai posisi 3 Oil Rig di laut (StreamingEnabled)...", C.accent)
        return
    end

    if activeRec.isMoored then
        S.rigPhase = "DEPLOY"
        S.rigLastMoveAt = 0
        S.rigShipLastPos[activeRec.model] = nil
        local _, depErr = F.deployShipIfMoored(activeRec.model)
        if depErr then
            F.setRigStatus("Deploy " .. activeRec.name .. " gagal: " .. depErr, C.warn)
        else
            F.setRigStatus(string.format("Deploy %s dari port menuju %s...", activeRec.name, targetRig.name), C.accent)
        end
        return
    end

    if activeRec.isLeavingPort then
        S.rigPhase = "DEPLOY"
        S.rigLastMoveAt = 0
        S.rigShipLastPos[activeRec.model] = nil
        F.setRigStatus(string.format("%s sedang keluar dermaga menuju %s...", activeRec.name, targetRig.name), C.accent)
        return
    end

    local distToRig = (activeRec.pos - targetRig.pos).Magnitude
    local capHoldRadius = math.max(targetRig.radius * 0.65, 55)

    if distToRig > capHoldRadius then
        if S.rigPhase ~= "HANDOVER" then S.rigPhase = "SAILING" end
        local stalled = isShipStalled(activeRec.model, activeRec.pos)
        if activeRec.isBlocked or stalled then
            S.rigBlockedCount = (S.rigBlockedCount + 1) % 6
        end
        if S.rigLastMoveAt == 0 or activeRec.isBlocked or activeRec.isIdle or stalled or (now - S.rigLastMoveAt >= 20.0) then
            S.rigLastMoveAt = now
            local wp = F.buildCoastalRoute(activeRec.pos, targetRig.pos, S.rigBlockedCount)
            F.sendShipRoute(activeRec.model, wp)
        end
        if S.rigPhase ~= "HANDOVER" then
            F.setRigStatus(string.format("%s berlayar pesisir -> %s (%.0f studs | HP %.0f%% | Msl:%d Torp:%d)",
                activeRec.name, targetRig.name, distToRig, activeRec.hpPct * 100, activeRec.ord.ashmCur, activeRec.ord.aswCur), C.accent)
        end
    else
        S.rigShipLastPos[activeRec.model] = nil
        if not targetRig.isMine or targetRig.isContested then
            if S.rigPhase ~= "HANDOVER" then S.rigPhase = "CAPTURING" end
            if S.rigPhase ~= "HANDOVER" then
                F.setRigStatus(string.format("%s merebut %s [%s] (HP %.0f%% | Msl:%d Torp:%d)",
                    activeRec.name, targetRig.name, targetRig.state, activeRec.hpPct * 100, activeRec.ord.ashmCur, activeRec.ord.aswCur), C.warn)
            end
        else
            if S.rigPhase ~= "HANDOVER" then S.rigPhase = "HOLDING" end
            if S.rigPhase ~= "HANDOVER" then
                F.setRigStatus(string.format("3/3 Rig dikuasai! %s siaga jaga %s (HP %.0f%% | Msl:%d Torp:%d)",
                    activeRec.name, targetRig.name, activeRec.hpPct * 100, activeRec.ord.ashmCur, activeRec.ord.aswCur), C.good)
            end
        end
    end
end

-- ============================================================
-- MAINLAND CONQUEST (METODE HELIPAD: SEMUA HELI TRANSPORT x2 SOLDIER TERMURAH + KELILING BUNDERAN)
-- ============================================================
function F.getMainlandSites()
    local sites, byId = {}, {}
    local uid = LocalPlayer.UserId
    local resStates = ReplicatedStorage:FindFirstChild("ResourceSiteStates")

    -- 1. 14 Resource Deposits dari ResourceSiteCatalog (koordinat & status live selalu ada!)
    local catSites = (R.ResourceSiteCatalog and R.ResourceSiteCatalog.Sites) or {}
    for _, s in ipairs(catSites) do
        if s.enabled ~= false and s.id and s.x and s.z then
            local stObj = resStates and resStates:FindFirstChild(s.id)
            local ownerId = tonumber(stObj and stObj:GetAttribute("CaptureOwnerUserId")) or 0
            local ownerName = tostring((stObj and stObj:GetAttribute("CaptureOwnerName")) or "")
            local state = tostring((stObj and stObj:GetAttribute("CaptureState")) or "")
            if state == "" then state = (ownerId > 0) and "Captured" or "Uncaptured" end
            local shares = tostring((stObj and stObj:GetAttribute("Shares")) or "")
            local givesParts = {}
            if type(s.gives) == "table" then
                for _, g in ipairs(s.gives) do
                    table.insert(givesParts, tostring(g[2] or "") .. " " .. tostring(g[1] or ""))
                end
            end
            local entry = {
                id = s.id,
                name = s.name or s.id,
                kind = "deposit",
                pos = Vector3.new(s.x, tonumber(s.y) or 0, s.z),
                radius = math.clamp(tonumber(s.radius) or 40, 28, 70),
                ownerId = ownerId,
                ownerName = ownerName,
                state = state,
                shares = shares,
                detail = table.concat(givesParts, ", "),
                isMine = (ownerId == uid) and (state == "Captured"),
                isContested = (state == "Contested"),
            }
            byId[entry.id] = entry
            table.insert(sites, entry)
        end
    end

    -- 2. 7 Strategic Mainland Capture Zones (CaptureZone .. CaptureZone7) via CollectionService (O(1))
    local seenZones = {}
    if R.CollectionService then
        local okT, tagged = pcall(function() return R.CollectionService:GetTagged("CaptureZone") end)
        if okT and type(tagged) == "table" then
            for _, inst in ipairs(tagged) do
                if inst and inst.Parent and D.LAND_ZONE_NAMES[inst.Name] and not seenZones[inst.Name] then
                    seenZones[inst.Name] = inst
                    local pos, rad = nil, 55
                    if inst:IsA("BasePart") then
                        pos = inst.Position
                        rad = math.max(inst.Size.X, inst.Size.Z) * 0.5
                    elseif inst:IsA("Model") then
                        local okCf, cf, sz = pcall(function() return inst:GetBoundingBox() end)
                        if okCf and cf then
                            pos = cf.Position
                            if sz then rad = math.max(sz.X, sz.Z) * 0.5 end
                        end
                    end
                    if pos then
                        D.landZonePosCache[inst.Name] = {pos = pos, radius = math.clamp(rad, 35, 110)}
                    end
                end
            end
        end
    end

    for zName, zLabel in pairs(D.LAND_ZONE_NAMES) do
        local inst = seenZones[zName]
        local cached = D.landZonePosCache[zName]
        local pos = cached and cached.pos or nil
        local rad = cached and cached.radius or 55
        if inst then
            local ownerId = tonumber(inst:GetAttribute("CaptureOwnerUserId")) or 0
            local ownerName = tostring(inst:GetAttribute("CaptureOwnerName") or "")
            local state = tostring(inst:GetAttribute("CaptureState") or "")
            if state == "" then state = (ownerId > 0) and "Captured" or "Uncaptured" end
            local zInfo = (R.CaptureZoneTypes and R.CaptureZoneTypes.Get) and R.CaptureZoneTypes.Get(zName) or nil
            local entry = {
                id = zName,
                name = (zInfo and zInfo.title) or zLabel,
                kind = "zone",
                pos = pos,
                radius = rad,
                ownerId = ownerId,
                ownerName = ownerName,
                state = state,
                shares = "",
                detail = (zInfo and zInfo.summary) or "Strategic Zone",
                isMine = (ownerId == uid) and (state == "Captured"),
                isContested = (state == "Contested"),
            }
            byId[entry.id] = entry
            table.insert(sites, entry)
        elseif cached then
            local entry = {
                id = zName,
                name = zLabel,
                kind = "zone",
                pos = pos,
                radius = rad,
                ownerId = 0,
                ownerName = "",
                state = "Uncaptured",
                shares = "",
                detail = "Strategic Zone (cached)",
                isMine = false,
                isContested = false,
            }
            byId[entry.id] = entry
            table.insert(sites, entry)
        end
    end

    local plotC = F.getPlotCoastalBounds()
    table.sort(sites, function(a, b)
        if a.isMine ~= b.isMine then return not a.isMine end
        if plotC and a.pos and b.pos then
            return (a.pos - plotC).Magnitude < (b.pos - plotC).Magnitude
        end
        return a.name < b.name
    end)
    return sites, byId
end

function F.scanHelipadTransports()
    local list, byModel = {}, {}
    local hf = Workspace:FindFirstChild("Helicopters")
    if not hf then return list, byModel end
    local uid = LocalPlayer.UserId

    for _, m in ipairs(hf:GetChildren()) do
        if m:IsA("Model") and m:GetAttribute("OwnerUserId") == uid
            and m:GetAttribute("Destroyed") ~= true
            and m:GetAttribute("HeliMode") ~= "Dead" then
            local kindId = tostring(m:GetAttribute("HeliKind") or m.Name)
            local rank = D.LAND_HELI_RANK[kindId] or 0
            local spec = (R.HeliKinds and R.HeliKinds.Find) and R.HeliKinds.Find(kindId) or nil
            if rank == 0 and spec and spec.troops and not spec.runwayOnly and not spec.jet then
                rank = 50
            end
            if rank > 0 then
                local slots = (R.HeliKinds and R.HeliKinds.TroopSlots and spec) and R.HeliKinds.TroopSlots(spec)
                    or (spec and (type(spec.troops) == "number" and spec.troops or (spec.troops and 1 or 0))) or 1
                local aboard = (R.HeliKinds and R.HeliKinds.Aboard) and R.HeliKinds.Aboard(m)
                    or tonumber(m:GetAttribute("TroopsAboard")) or 0
                local mode = tostring(m:GetAttribute("HeliMode") or "Parked")
                local hb = m:FindFirstChild("HomeBase")
                local homeBase = (hb and hb:IsA("ObjectValue")) and hb.Value or nil
                local homeSpot = tonumber(m:GetAttribute("HomeSpot"))
                local rotor = tonumber(m:GetAttribute("Rotor")) or 0
                local pos = nil
                local hState = m:GetAttribute("HeliState")
                if typeof(hState) == "Vector3" then
                    pos = hState
                else
                    local okP, cf = pcall(function() return m:GetPivot() end)
                    pos = (okP and cf) and cf.Position or nil
                end
                local hMot = m:GetAttribute("HeliMotion")
                local vel = (typeof(hMot) == "Vector3") and hMot or Vector3.new(0, 0, 0)
                local speed = Vector3.new(vel.X, 0, vel.Z).Magnitude

                -- Cache HomeBase & posisinya agar tidak hilang saat kamera di Mainland (unstreamed)
                local basePos = nil
                if homeBase and homeBase.Parent then
                    local okBP, bcf = pcall(function() return homeBase:GetPivot() end)
                    if okBP and bcf then basePos = bcf.Position end
                    S.landHeliHomeCache[m] = {base = homeBase, spot = homeSpot, pos = basePos}
                else
                    local cached = S.landHeliHomeCache[m]
                    if cached then
                        if cached.base and cached.base.Parent then homeBase = cached.base end
                        if not homeSpot then homeSpot = cached.spot end
                        basePos = cached.pos
                    end
                    if not basePos and mode == "Parked" and pos then
                        basePos = pos
                        S.landHeliHomeCache[m] = {base = homeBase, spot = homeSpot, pos = basePos}
                    end
                end

                local rec = {
                    model = m,
                    kindId = kindId,
                    name = (spec and spec.name) or kindId,
                    rank = rank,
                    slots = slots,
                    targetLoad = math.min(slots, 2), -- 2 squad per heli (atau 1 untuk MH-60S)
                    aboard = aboard,
                    mode = mode,
                    isParked = (mode == "Parked"),
                    homeBase = homeBase,
                    homeSpot = homeSpot,
                    basePos = basePos,
                    pos = pos,
                    vel = vel,
                    speed = speed,
                    rotor = rotor,
                }
                table.insert(list, rec)
                byModel[m] = rec
            end
        end
    end

    table.sort(list, function(a, b)
        if a.rank ~= b.rank then return a.rank > b.rank end
        if a.isParked ~= b.isParked then return a.isParked end
        return a.aboard > b.aboard
    end)
    return list, byModel
end

function F.findOwnBarracks()
    local pr = Workspace:FindFirstChild("PlacedRoads")
    if not pr then return nil end
    local uid = LocalPlayer.UserId
    for _, b in ipairs(pr:GetChildren()) do
        if b:IsA("Model") and b:GetAttribute("PlacementOwnerUserId") == uid
            and b:GetAttribute("Destroyed") ~= true and b:GetAttribute("UnderConstruction") ~= true then
            local tpl = tostring(b:GetAttribute("RoadTemplateName") or b:GetAttribute("TemplateName") or b.Name)
            if string.find(string.lower(tpl), "barrack", 1, true) then
                return b
            end
        end
    end
    return nil
end

function F.countBarracksSquads()
    local total = 0
    for _, sid in ipairs(D.LAND_SQUAD_CHEAPEST) do
        total = total + (tonumber(LocalPlayer:GetAttribute("Squad_" .. sid)) or 0)
    end
    return total
end

function F.pickCheapestReadySquad()
    for _, sid in ipairs(D.LAND_SQUAD_CHEAPEST) do
        local cnt = tonumber(LocalPlayer:GetAttribute("Squad_" .. sid)) or 0
        if cnt > 0 then return sid, cnt end
    end
    return nil, 0
end

function F.tryRecruitCheapestSquad(reqCount)
    if not S.landAutoRecruit or not R.BarracksRecruit then return false, nil, "Auto-Rekrut OFF", 0 end
    local now = os.clock()
    if now < S.landRecruitCd then return false, nil, nil, 0 end
    local brk = F.findOwnBarracks()
    if not brk then return false, nil, "Barracks tidak ditemukan di kota!", 0 end

    local want = math.clamp(math.floor(tonumber(reqCount) or 1), 1, 4)

    -- Di game: manpower dicek dari leaderstats.WorkersAvailable, senjata dicek dari *Total (misal M16Total)
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    local workers = ls and ls:FindFirstChild("WorkersAvailable") and tonumber(ls.WorkersAvailable.Value) or 9999

    local items = (R.SquadCatalog and R.SquadCatalog.Items) or nil
    local lastReason = "Stok Workers/Senjata kurang"
    for _, sid in ipairs(D.LAND_SQUAD_CHEAPEST) do
        local canCnt = want
        if items and items[sid] then
            local it = items[sid]
            local needMp = tonumber(it.manpowerCost) or 0
            if needMp > 0 then
                local maxByMp = math.floor(workers / needMp)
                if maxByMp < 1 then
                    canCnt = 0
                    lastReason = string.format("WorkersAvailable kurang (%d/%d)", workers, needMp)
                elseif maxByMp < canCnt then
                    canCnt = maxByMp
                end
            end
            if canCnt > 0 and type(it.weaponCost) == "table" then
                for attr, need in pairs(it.weaponCost) do
                    if need > 0 then
                        local totalAttr = string.gsub(attr, "Stored$", "Total")
                        local have = tonumber(LocalPlayer:GetAttribute(totalAttr))
                        if have == nil then have = tonumber(LocalPlayer:GetAttribute(attr)) end
                        if have ~= nil then
                            local maxByW = math.floor(have / need)
                            if maxByW < 1 then
                                canCnt = 0
                                lastReason = string.format("Stok %s kurang (%d/%d)", totalAttr, have, need)
                                break
                            elseif maxByW < canCnt then
                                canCnt = maxByW
                            end
                        end
                    end
                end
            end
            if canCnt > 0 and type(it.loads) == "table" then
                for _, ld in ipairs(it.loads) do
                    local need = tonumber(ld.count) or 1
                    if need > 0 then
                        local totalAttr = string.gsub(tostring(ld.stored or ""), "Stored$", "Total")
                        local have = tonumber(LocalPlayer:GetAttribute(totalAttr))
                        if have == nil then have = tonumber(LocalPlayer:GetAttribute(ld.stored)) end
                        if have ~= nil then
                            local maxByL = math.floor(have / need)
                            if maxByL < 1 then
                                canCnt = 0
                                lastReason = string.format("Stok %s kurang (%d/%d)", totalAttr, have, need)
                                break
                            elseif maxByL < canCnt then
                                canCnt = maxByL
                            end
                        end
                    end
                end
            end
        end
        if canCnt > 0 then
            S.landRecruitCd = now + 0.45
            local firedCnt = 0
            for _ = 1, canCnt do
                local okF = pcall(function() R.BarracksRecruit:FireServer(brk, sid) end)
                if okF then firedCnt = firedCnt + 1 end
            end
            return firedCnt > 0, sid, nil, firedCnt
        end
    end
    return false, nil, lastReason, 0
end

function F.getGroundYAt(x, z, fallbackY)
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    local ex = {}
    for _, n in ipairs({"Ships", "Helicopters", "Squads", "MilitaryTrucks", "PlacedRoads", "NavalFx", "GroupOrderMarkers", "DroneFlights", "MissileFlights"}) do
        local f = Workspace:FindFirstChild(n)
        if f then table.insert(ex, f) end
    end
    if LocalPlayer.Character then table.insert(ex, LocalPlayer.Character) end
    rp.FilterDescendantsInstances = ex
    local hit = Workspace:Raycast(Vector3.new(x, (fallbackY or 0) + 180, z), Vector3.new(0, -320, 0), rp)
    if hit then return hit.Position.Y + 0.5 end
    return fallbackY or 0
end

function F.sendSquadCirclePatrol(squadModel, centerPos, radius, dirSign, phaseOffset, innerFirst)
    if not squadModel or not squadModel.Parent or not R.RtsOrderUnits or not centerPos then return false end
    local rad = math.clamp(tonumber(radius) or 40, 28, 75)
    local sign = (dirSign == -1) and -1 or 1
    local baseAng = phaseOffset or 0
    local wps = {}

    local function pushRing(r, count, extraAng)
        for i = 0, count - 1 do
            local ang = baseAng + (extraAng or 0) + sign * (i * (2 * math.pi / count))
            local wx = centerPos.X + math.cos(ang) * r
            local wz = centerPos.Z + math.sin(ang) * r
            local wy = F.getGroundYAt(wx, wz, centerPos.Y)
            table.insert(wps, Vector3.new(wx, wy, wz))
        end
    end

    local centerPt = Vector3.new(centerPos.X, F.getGroundYAt(centerPos.X, centerPos.Z, centerPos.Y), centerPos.Z)
    if innerFirst then
        -- Squad #2 menyapu dari pusat -> tengah -> luar (berlawanan arah dgn Squad #1 agar >50% sel cepat ter-capture!)
        table.insert(wps, centerPt)
        pushRing(rad * 0.22, 3, 0)
        pushRing(rad * 0.52, 6, math.pi / 6)
        pushRing(rad * 0.84, 8, 0)
    else
        -- Squad #1 menyapu dari luar -> tengah -> dalam -> pusat
        pushRing(rad * 0.84, 8, 0)
        pushRing(rad * 0.52, 6, math.pi / 6)
        pushRing(rad * 0.22, 3, 0)
        table.insert(wps, centerPt)
    end

    S.landOrderReqId = (S.landOrderReqId % 2000000000) + 1
    pcall(function()
        R.RtsOrderUnits:FireServer({
            requestId = S.landOrderReqId,
            action = "Move",
            orders = {{unit = squadModel, position = wps[1]}},
        })
    end)
    for i = 2, #wps do
        S.landOrderReqId = (S.landOrderReqId % 2000000000) + 1
        local wp = wps[i]
        pcall(function()
            R.RtsOrderUnits:FireServer({
                requestId = S.landOrderReqId,
                action = "Queue",
                orders = {{unit = squadModel, position = wp}},
            })
        end)
    end
    return true
end

function F.patrolMainlandSquads(sites)
    local sf = Workspace:FindFirstChild("Squads")
    if not sf or not R.RtsOrderUnits then return 0 end
    local uid = LocalPlayer.UserId
    local now = os.clock()
    local siteSquadIdx = {}
    local patrolled = 0

    for _, sq in ipairs(sf:GetChildren()) do
        if sq:IsA("Model") and sq:GetAttribute("OwnerUserId") == uid
            and sq:GetAttribute("Faction") ~= "Hostile"
            and sq:GetAttribute("Destroyed") ~= true
            and not (S.landGroundEnabled and S.landGroundControlledSet[sq]) then
            local pos = nil
            local hb = sq:FindFirstChild("SquadSelectionHitbox")
            if hb and hb:IsA("BasePart") then
                pos = hb.Position
            else
                local okP, cf = pcall(function() return sq:GetPivot() end)
                pos = (okP and cf) and cf.Position or nil
            end
            if pos then
                -- Cari titik mainland terdekat yang BELUM kita kuasai (radius + 115 studs)
                local bestSite, bestD = nil, math.huge
                for _, site in ipairs(sites) do
                    if site.pos and (not site.isMine or site.isContested) then
                        local d = (Vector3.new(pos.X, 0, pos.Z) - Vector3.new(site.pos.X, 0, site.pos.Z)).Magnitude
                        if d <= site.radius + 115 and d < bestD then
                            bestD = d
                            bestSite = site
                        end
                    end
                end
                if bestSite then
                    local idx = (siteSquadIdx[bestSite.id] or 0) + 1
                    siteSquadIdx[bestSite.id] = idx

                    -- Deteksi jika squad berhenti lebih cepat (selesai antrian) supaya langsung lanjut spiral sudut baru
                    local isSquadIdle = false
                    local prevPos = S.landSquadLastPos[sq]
                    if not prevPos then
                        S.landSquadLastPos[sq] = {pos = pos, at = now}
                    elseif (now - prevPos.at) >= 6.0 then
                        local moved = (Vector3.new(pos.X - prevPos.pos.X, 0, pos.Z - prevPos.pos.Z)).Magnitude
                        isSquadIdle = (moved < 4)
                        S.landSquadLastPos[sq] = {pos = pos, at = now}
                    end

                    local nextAt = S.landSquadPatrolCd[sq]
                    local shouldOrder = (nextAt == nil)
                        or (now >= nextAt)
                        or (isSquadIdle and now >= (nextAt - 43))

                    if shouldOrder then
                        -- Squad #1 spiral luar->dalam CW, Squad #2 spiral dalam->luar CCW; sudut dirotasi tiap siklus!
                        local cyc = (S.landSquadPatrolCycle[sq] or 0) + 1
                        S.landSquadPatrolCycle[sq] = cyc
                        local dirSign = (idx % 2 == 1) and 1 or -1
                        local phase = ((idx % 2 == 1) and 0 or math.pi) + (cyc - 1) * 0.7
                        local innerFirst = (idx % 2 == 0)
                        if F.sendSquadCirclePatrol(sq, bestSite.pos, bestSite.radius, dirSign, phase, innerFirst) then
                            S.landSquadPatrolCd[sq] = now + 55
                            patrolled = patrolled + 1
                        end
                    end
                end
            end
        end
    end
    return patrolled
end

function F.streamMainlandPointAsync(siteId, pos)
    if not siteId or not pos or not LocalPlayer.RequestStreamAroundAsync then return end
    local now = os.clock()
    if now < (S.landSiteStreamCd[siteId] or 0) then return end
    S.landSiteStreamCd[siteId] = now + 20
    task.spawn(function()
        pcall(function() LocalPlayer:RequestStreamAroundAsync(pos, 1.0) end)
        task.wait(0.25)
        if S.alive and S.landEnabled then
            pcall(function()
                local sites = F.getMainlandSites()
                F.patrolMainlandSquads(sites)
            end)
        end
    end)
end

function F.scanMainlandZonesAsync()
    if S.landZoneScanning then return end
    if (os.clock() - (S.landLastZoneScanAt or 0)) < 25 then return end
    if not LocalPlayer.RequestStreamAroundAsync then return end

    local cachedZones = 0
    for zName in pairs(D.LAND_ZONE_NAMES) do
        if D.landZonePosCache[zName] and D.landZonePosCache[zName].pos then
            cachedZones = cachedZones + 1
        end
    end
    if cachedZones >= 7 then return end

    S.landZoneScanning = true
    S.landLastZoneScanAt = os.clock()

    task.spawn(function()
        pcall(function()
            local probes = {}
            local catSites = (R.ResourceSiteCatalog and R.ResourceSiteCatalog.Sites) or {}
            for _, s in ipairs(catSites) do
                if s.enabled ~= false and s.x and s.z then
                    table.insert(probes, Vector3.new(s.x, tonumber(s.y) or 10, s.z))
                end
            end
            local minX, maxX, minZ, maxZ = F.getMainlandPatrolBounds()
            for ix = 0, 2 do
                for iz = 0, 2 do
                    local px = minX + (maxX - minX) * ((ix + 0.5) / 3)
                    local pz = minZ + (maxZ - minZ) * ((iz + 0.5) / 3)
                    table.insert(probes, Vector3.new(px, 20, pz))
                end
            end

            for _, pt in ipairs(probes) do
                if not S.alive or (not S.landEnabled and not S.landGroundEnabled) then break end
                local cnt = 0
                for zName in pairs(D.LAND_ZONE_NAMES) do
                    if D.landZonePosCache[zName] and D.landZonePosCache[zName].pos then cnt = cnt + 1 end
                end
                if cnt >= 7 then break end
                pcall(function() LocalPlayer:RequestStreamAroundAsync(pt, 0.8) end)
                pcall(F.getMainlandSites)
                task.wait(0.08)
            end
        end)
        S.landZoneScanning = false
        if S.alive and S.mainTab == "land" then pcall(F.safeRender) end
    end)
end

function F.tickMainlandConquest()
    if not S.landEnabled then return end
    local sites, byId = F.getMainlandSites()
    local helis = F.scanHelipadTransports()
    local now = os.clock()

    -- Pastikan 7 Strategic Zones ikut ter-stream di background jika filter mencakup zones
    if S.landFilterMode ~= "deposits" then
        local zCnt = 0
        for zName in pairs(D.LAND_ZONE_NAMES) do
            if D.landZonePosCache[zName] and D.landZonePosCache[zName].pos then zCnt = zCnt + 1 end
        end
        if zCnt < 7 then
            F.scanMainlandZonesAsync()
        end
    end

    -- 1. Pasukan yang sudah mendarat di bunderan yang belum terambil -> otomatis keliling bunderan!
    local patrolled = F.patrolMainlandSquads(sites)

    -- 2. Filter daftar target yang BELUM diambil sesuai mode filter
    local unclaimed = {}
    for _, s in ipairs(sites) do
        local matchKind = (S.landFilterMode == "all")
            or (S.landFilterMode == "deposits" and s.kind == "deposit")
            or (S.landFilterMode == "zones" and s.kind == "zone")
        if matchKind and s.pos and (not s.isMine or s.isContested) then
            table.insert(unclaimed, s)
        end
    end

    -- Kelola misi & kepulangan heli: begitu pasukan turun (aboard == 0), JANGAN DIAM di Mainland — langsung Return ke Helipad!
    local assignedSites = {}
    local function getBasePos(h)
        if h and h.basePos then return h.basePos end
        if not h or not h.homeBase then return nil end
        local okP, cf = pcall(function() return h.homeBase:GetPivot() end)
        return (okP and cf) and cf.Position or nil
    end

    local function computeDropPos(sitePos, radius, attemptIdx)
        local ang = (attemptIdx or 0) * 1.2566 -- rotasi 72 derajat tiap retry agar hindari pohon/lereng/halangan
        local rOff = ((attemptIdx or 0) == 0) and 0 or math.min(math.max(radius * 0.45, 18), 38)
        local tx = sitePos.X + math.cos(ang) * rOff
        local tz = sitePos.Z + math.sin(ang) * rOff
        local ty = F.getGroundYAt(tx, tz, sitePos.Y)
        return Vector3.new(tx, ty, tz)
    end

    local function sendHeliHome(h, forceImmediate)
        if not R.HeliOrder then return end
        if not forceImmediate and now < (S.landHeliReturnCd[h.model] or 0) then return end
        S.landHeliReturnCd[h.model] = now + 2.5
        S.landHeliReturnTry[h.model] = (S.landHeliReturnTry[h.model] or 0) + 1
        -- Selalu pakai action = "Return" (perintah resmi tombol RETURN game — jangan bolak-balik "Land" yg bisa batal/ditolak!)
        pcall(function() R.HeliOrder:FireServer({action = "Return", units = {h.model}}) end)
    end

    for _, h in ipairs(helis) do
        local msn = S.landHeliMission[h.model]
        local basePos = getBasePos(h)
        local distToBase = (h.pos and basePos)
            and (Vector3.new(h.pos.X - basePos.X, 0, h.pos.Z - basePos.Z)).Magnitude or nil
        local nearHome = (distToBase ~= nil and distToBase < 95)

        if h.isParked then
            -- Sudah sampai di Helipad -> reset cooldown pulang & tracker posisi
            S.landHeliReturnCd[h.model] = nil
            S.landHeliReturnTry[h.model] = nil
            S.landHeliLastPos[h.model] = nil
            if msn then
                -- Jika sudah kosong, atau masih Parked dengan Rotor mati >3.5 detik (Unload gagal/ditolak), segera bersihkan agar bisa retry!
                local age = now - (msn.dispatchedAt or 0)
                if (msn.hadAboard and h.aboard == 0) or age > 7.5 or (age > 3.5 and (h.rotor or 0) <= 0.05) then
                    S.landHeliMission[h.model] = nil
                    S.landHeliDispatchCd[h.model] = nil
                else
                    -- Baru saja diberi order Unload dan sedang spin-up dari Parked -> tahan target & jangan spam Unload lagi
                    assignedSites[msn.siteId] = true
                end
            end
        else
            -- Sudah lepas dari Helipad -> bersihkan guard dispatch
            S.landHeliDispatchCd[h.model] = nil

            -- Pantau apakah heli kosong sedang bergerak pulang atau diam/hover di Mainland
            local isHeadingHome = false
            local isStuckEmpty = false
            if h.aboard == 0 then
                if h.pos and basePos and h.vel and h.speed >= 6 then
                    local toBase = Vector3.new(basePos.X - h.pos.X, 0, basePos.Z - h.pos.Z)
                    local toBaseLen = toBase.Magnitude
                    if toBaseLen > 1 then
                        local dot = (h.vel.X * toBase.X + h.vel.Z * toBase.Z) / (toBaseLen * math.max(h.speed, 0.01))
                        if dot > 0.45 then isHeadingHome = true end
                    end
                end
                local prev = S.landHeliLastPos[h.model]
                if not prev then
                    S.landHeliLastPos[h.model] = {pos = h.pos, at = now, distToBase = distToBase}
                elseif (now - prev.at) >= 2.2 then
                    local moved = (h.pos and prev.pos)
                        and (Vector3.new(h.pos.X - prev.pos.X, 0, h.pos.Z - prev.pos.Z)).Magnitude or 0
                    local closer = (distToBase and prev.distToBase) and (prev.distToBase - distToBase) or 0
                    isStuckEmpty = (not nearHome) and ((moved < 10) or (distToBase ~= nil and distToBase > 100 and closer < 8))
                    S.landHeliLastPos[h.model] = {pos = h.pos, at = now, distToBase = distToBase}
                end
            else
                S.landHeliLastPos[h.model] = nil
            end

            if msn then
                if h.aboard > 0 then
                    msn.hadAboard = true
                    -- Anti-macet untuk heli yg masih bawa pasukan tapi hover/landed diam di Mainland (misal titik drop terhalang!)
                    local mPrevPos = msn.lastPos
                    if not mPrevPos or not h.pos then
                        msn.lastPos = h.pos
                        msn.lastMoveAt = now
                    else
                        local dMove = Vector3.new(h.pos.X - mPrevPos.X, 0, h.pos.Z - mPrevPos.Z).Magnitude
                        if dMove >= 10 then
                            msn.lastPos = h.pos
                            msn.lastMoveAt = now
                        end
                    end
                    local stalledLoaded = (h.mode ~= "TakeOff" and h.mode ~= "Landing")
                        and ((h.mode == "Hover" or h.mode == "Landed" or h.speed < 3) and (now - (msn.lastMoveAt or now)) >= 4.0)
                    local missionExpired = (now - (msn.dispatchedAt or now)) >= 45
                    if stalledLoaded or missionExpired then
                        -- Retry Unload di titik offset berbeda pada lingkaran capture (atau lepas misi kalau sudah gagal 3x)
                        local retries = (msn.retryCount or 0) + 1
                        if retries <= 3 and R.HeliOrder then
                            local newDrop = computeDropPos(msn.sitePos or msn.pos, msn.radius or 50, retries)
                            msn.pos = newDrop
                            msn.retryCount = retries
                            msn.lastMoveAt = now
                            msn.dispatchedAt = now
                            pcall(function()
                                R.HeliOrder:FireServer({action = "Unload", units = {h.model}, target = newDrop})
                            end)
                            assignedSites[msn.siteId] = true
                        else
                            -- Ganti target lain di siklus ini agar tidak bengong di Mainland
                            S.landHeliMission[h.model] = nil
                        end
                    else
                        assignedSites[msn.siteId] = true
                    end
                elseif h.aboard == 0 and msn.hadAboard then
                    -- Pasukan baru saja turun di Mainland -> catat drop, stream titik drop agar pasukan langsung patroli, & heli LANGSUNG Return ke Helipad!
                    S.landRecentDrop[msn.siteId] = now + 75
                    S.landSiteLastDropAt[msn.siteId] = now
                    F.streamMainlandPointAsync(msn.siteId, msn.pos)
                    S.landHeliMission[h.model] = nil
                    S.landHeliReturnCd[h.model] = nil
                    sendHeliHome(h, true)
                else
                    S.landHeliMission[h.model] = nil
                    sendHeliHome(h, true)
                end
            elseif h.aboard == 0 then
                -- Jangan ganggu heli yang sudah dekat Helipad dan sedang mendarat (Landing) atau sudah aktif terbang menuju Helipad!
                if nearHome and (h.mode == "Landing" or isHeadingHome) then
                    -- Biarkan mendarat mulus di Helipad
                elseif h.mode == "TakeOff" and isHeadingHome then
                    -- Sudah lepas landas menuju Helipad
                elseif h.mode == "Landed" or h.mode == "Hover" or h.mode == "Idle"
                    or (not nearHome and h.mode == "Landing")
                    or isStuckEmpty
                    or (not isHeadingHome and h.speed < 5)
                    or (S.landHeliReturnTry[h.model] or 0) == 0 then
                    sendHeliHome(h, false)
                end
            end
        end
    end

    if #helis == 0 then
        F.setLandStatus("Tidak ada heli transport di Helipad (MV-22B / CH-53E / MH-60S Utility)!", C.warn)
        return
    end

    if #unclaimed == 0 then
        -- Semua titik sudah dikuasai -> pulangkan semua heli yang masih di luar Helipad agar tidak diam di Mainland
        for _, h in ipairs(helis) do
            if not h.isParked then
                S.landHeliMission[h.model] = nil
                sendHeliHome(h, false)
            end
        end
        F.setLandStatus(string.format("Semua titik Mainland target sudah dikuasai! %d heli siaga di Helipad.", #helis), C.good)
        return
    end

    -- Hitung squad yang sudah berdiri di tiap titik agar tidak kirim heli ganda ke titik yg sedang disapu pasukan kita
    local squadsNearSite = {}
    local sf = Workspace:FindFirstChild("Squads")
    if sf then
        local uid = LocalPlayer.UserId
        for _, sq in ipairs(sf:GetChildren()) do
            if sq:IsA("Model") and sq:GetAttribute("OwnerUserId") == uid and sq:GetAttribute("Destroyed") ~= true then
                local okP, cf = pcall(function() return sq:GetPivot() end)
                if okP and cf then
                    for _, s in ipairs(unclaimed) do
                        if (Vector3.new(cf.Position.X, 0, cf.Position.Z) - Vector3.new(s.pos.X, 0, s.pos.Z)).Magnitude <= s.radius + 90 then
                            squadsNearSite[s.id] = (squadsNearSite[s.id] or 0) + 1
                        end
                    end
                end
            end
        end
    end

    local function pickNextTargetForHeli(heliPos)
        -- Prioritaskan manual target jika belum dikuasai & belum ada heli menuju sana
        if S.landManualSiteId and byId[S.landManualSiteId] then
            local ms = byId[S.landManualSiteId]
            if ms.pos and (not ms.isMine or ms.isContested) and not assignedSites[ms.id] then
                return ms
            elseif ms.isMine and not ms.isContested then
                S.landManualSiteId = nil
            end
        end
        local bestFree, bestFreeD = nil, math.huge
        local bestFallback, bestFbAge, bestFbD = nil, math.huge, math.huge
        for _, s in ipairs(unclaimed) do
            if not assignedSites[s.id] then
                local d = heliPos and (s.pos - heliPos).Magnitude or 0
                local lastDrop = S.landSiteLastDropAt[s.id] or 0
                local busyDrop = ((S.landRecentDrop[s.id] or 0) > now)
                    or (lastDrop > 0 and (now - lastDrop) < 90)
                    or ((squadsNearSite[s.id] or 0) >= 2)
                if not busyDrop and d < bestFreeD then
                    bestFreeD = d; bestFree = s
                elseif (lastDrop < bestFbAge) or (lastDrop == bestFbAge and d < bestFbD) then
                    bestFbAge = lastDrop; bestFbD = d; bestFallback = s
                end
            end
        end
        return bestFree or bestFallback
    end

    -- 3. Operasikan SEMUA heli transport di Helipad (plus heli yang sudah terlanjur bawa pasukan di udara!)
    -- Snapshot stok squad lokal per tick agar beberapa heli parkir tidak berebut 1 squad yang sama
    local availStock = {}
    for _, sid in ipairs(D.LAND_SQUAD_CHEAPEST) do
        availStock[sid] = tonumber(LocalPlayer:GetAttribute("Squad_" .. sid)) or 0
    end
    local function takeCheapestLocalSquad()
        for _, sid in ipairs(D.LAND_SQUAD_CHEAPEST) do
            if (availStock[sid] or 0) > 0 then
                availStock[sid] = availStock[sid] - 1
                return sid
            end
        end
        return nil
    end

    local dispatchedNow, boardingNow, recruitingNow, missingSquads = 0, 0, 0, 0
    local recruitWarn = nil
    for _, h in ipairs(helis) do
        if h.isParked and h.homeBase and h.homeSpot then
            -- Guard anti-spam Unload: jika heli baru saja dikirim Unload dan masih transisi Parked -> TakeOff, jangan timpa ordernya
            local waitingTakeoff = (S.landHeliMission[h.model] ~= nil) or (now < (S.landHeliDispatchCd[h.model] or 0))
            if not waitingTakeoff then
                local needMore = (h.aboard < h.targetLoad)
                if needMore then
                    -- Muat semua slot squad yg dibutuhkan sekaligus (misal 2 squad langsung) agar heli segera terbang!
                    if now >= (S.landHeliBoardCd[h.model] or 0) and R.HeliBase then
                        local slotsLeft = math.max(0, h.targetLoad - h.aboard)
                        local boardedThisHeli = 0
                        for _ = 1, slotsLeft do
                            local sqId = takeCheapestLocalSquad()
                            if sqId then
                                pcall(function() R.HeliBase:FireServer(h.homeBase, "Board", h.homeSpot, sqId) end)
                                boardedThisHeli = boardedThisHeli + 1
                                boardingNow = boardingNow + 1
                            else
                                break
                            end
                        end
                        if boardedThisHeli > 0 then
                            S.landHeliBoardCd[h.model] = now + 0.65
                            S.landHeliWaitSince[h.model] = now
                            local remNeed = math.max(0, slotsLeft - boardedThisHeli)
                            if remNeed > 0 then missingSquads = missingSquads + remNeed end
                        else
                            missingSquads = missingSquads + slotsLeft
                            if not S.landHeliWaitSince[h.model] then S.landHeliWaitSince[h.model] = now end
                            -- Jika sudah bawa 1 squad & menunggu >=5 detik tanpa stok baru, langsung berangkatkan saja!
                            if h.aboard > 0 and (now - S.landHeliWaitSince[h.model]) >= 5 then
                                needMore = false
                            end
                        end
                    end
                end

                if not needMore and h.aboard > 0 and R.HeliOrder then
                    local tgt = pickNextTargetForHeli(h.pos)
                    if tgt and tgt.pos then
                        assignedSites[tgt.id] = true
                        S.landSiteLastDropAt[tgt.id] = now
                        S.landRecentDrop[tgt.id] = now + 75
                        S.landHeliWaitSince[h.model] = nil
                        local dropPos = computeDropPos(tgt.pos, tgt.radius or 50, 0)
                        F.streamMainlandPointAsync(tgt.id, tgt.pos)
                        pcall(function()
                            R.HeliOrder:FireServer({
                                action = "Unload",
                                units = {h.model},
                                target = dropPos,
                            })
                        end)
                        S.landHeliMission[h.model] = {
                            siteId = tgt.id,
                            siteName = tgt.name,
                            sitePos = tgt.pos,
                            pos = dropPos,
                            radius = tgt.radius,
                            dispatchedAt = now,
                            lastMoveAt = now,
                            lastPos = h.pos,
                            retryCount = 0,
                            hadAboard = true,
                        }
                        S.landHeliDispatchCd[h.model] = now + 6.0
                        dispatchedNow = dispatchedNow + 1
                    end
                end
            end
        elseif (not h.isParked) and h.aboard > 0 and (not S.landHeliMission[h.model]) and R.HeliOrder then
            -- Heli sudah terlanjur di udara membawa pasukan tapi belum ada misi -> langsung kirim Unload!
            local tgt = pickNextTargetForHeli(h.pos)
            if tgt and tgt.pos then
                assignedSites[tgt.id] = true
                S.landSiteLastDropAt[tgt.id] = now
                S.landRecentDrop[tgt.id] = now + 75
                local dropPos = computeDropPos(tgt.pos, tgt.radius or 50, 0)
                F.streamMainlandPointAsync(tgt.id, tgt.pos)
                pcall(function()
                    R.HeliOrder:FireServer({
                        action = "Unload",
                        units = {h.model},
                        target = dropPos,
                    })
                end)
                S.landHeliMission[h.model] = {
                    siteId = tgt.id,
                    siteName = tgt.name,
                    sitePos = tgt.pos,
                    pos = dropPos,
                    radius = tgt.radius,
                    dispatchedAt = now,
                    lastMoveAt = now,
                    lastPos = h.pos,
                    retryCount = 0,
                    hadAboard = true,
                }
                dispatchedNow = dispatchedNow + 1
            end
        end
    end

    if missingSquads > 0 then
        local okRec, _, recErr, recCnt = F.tryRecruitCheapestSquad(math.min(missingSquads, 4))
        if okRec then
            recruitingNow = recruitingNow + (recCnt or 1)
        elseif recErr then
            recruitWarn = recErr
        end
    end

    if dispatchedNow > 0 then
        F.setLandStatus(string.format("Mengirim %d heli (2 squad/heli) ke titik belum diambil! (Sisa %d titik)", dispatchedNow, #unclaimed), C.good)
    elseif boardingNow > 0 or recruitingNow > 0 then
        F.setLandStatus(string.format("Menyiapkan pasukan termurah (Board:%d | Rekrut:%d) | Sisa %d titik belum diambil...", boardingNow, recruitingNow, #unclaimed), C.accent)
    elseif recruitWarn then
        F.setLandStatus("Gagal rekrut: " .. recruitWarn, C.warn)
    elseif patrolled > 0 then
        F.setLandStatus(string.format("%d squad diperintahkan keliling bunderan untuk capture! (Sisa %d titik)", patrolled, #unclaimed), C.good)
    else
        local flyingCnt = 0
        for _, h in ipairs(helis) do if not h.isParked then flyingCnt = flyingCnt + 1 end end
        F.setLandStatus(string.format("Aktif: %d heli terbang | %d titik belum diambil | Pasukan patroli bunderan aktif.", flyingCnt, #unclaimed), C.accent)
    end
end

-- ============================================================
-- MAINLAND CONQUEST SUB-TAB 2: PASUKAN DARAT (MAKS 100 UNIT NON-STOP + RALLY 1 TITIK + TRANSPORT BESSON/LCAC/RHIB + KAWAL NON-WASP/NON-SUB)
-- ============================================================
function F.getAlliedUserMap()
    local allied = {}
    for idStr in string.gmatch(tostring(LocalPlayer:GetAttribute("AlliedUserIds") or ""), "%d+") do
        local n = tonumber(idStr)
        if n then allied[n] = true end
    end
    return allied
end

function F.isPointOnOwnPlot(pos)
    if not pos then return false end
    local plot = F.findEnemyPlot(LocalPlayer.UserId)
    if not plot then return false end
    if plot:IsA("BasePart") then
        local loc = plot.CFrame:PointToObjectSpace(pos)
        local hs = plot.Size * 0.5
        if math.abs(loc.X) <= (hs.X + 140) and math.abs(loc.Z) <= (hs.Z + 140) then
            return true
        end
        local r = math.max(plot.Size.X, plot.Size.Z) * 0.5 + 160
        local d = (Vector3.new(pos.X - plot.Position.X, 0, pos.Z - plot.Position.Z)).Magnitude
        return d <= r
    elseif plot:IsA("Model") then
        local okB, cf, sz = pcall(function() return plot:GetBoundingBox() end)
        if okB and cf and sz then
            local loc = cf:PointToObjectSpace(pos)
            if math.abs(loc.X) <= (sz.X * 0.5 + 140) and math.abs(loc.Z) <= (sz.Z * 0.5 + 140) then
                return true
            end
            local r = math.max(sz.X, sz.Z) * 0.5 + 160
            local d = (Vector3.new(pos.X - cf.Position.X, 0, pos.Z - cf.Position.Z)).Magnitude
            return d <= r
        end
    end
    return false
end

function F.isPointOnMainland(pos)
    if not pos then return false end
    if math.abs(pos.X) > 15000 or math.abs(pos.Z) > 15000 then return false end
    if F.isPointInsideAnyPlotSafe(pos) then return false end
    if F.isPointOnOwnPlot(pos) then return false end
    return true
end

function F.getGroundUnitPos(m, isVehicle)
    if not m or not m.Parent then return nil end
    if isVehicle and R.VehicleVisualState and R.VehicleVisualState.Sample then
        local okS, sPos = pcall(function()
            return R.VehicleVisualState.Sample(m, Workspace:GetServerTimeNow())
        end)
        if okS and typeof(sPos) == "Vector3" then return sPos end
    end
    if not isVehicle then
        local hb = m:FindFirstChild("SquadSelectionHitbox")
        if hb and hb:IsA("BasePart") then return hb.Position end
        local chM = m:FindFirstChildWhichIsA("Model")
        if chM then
            local okC, cfC = pcall(function() return chM:GetPivot() end)
            if okC and cfC then return cfC.Position end
        end
    end
    local okP, cf = pcall(function() return m:GetPivot() end)
    return (okP and cf) and cf.Position or nil
end

function F.getGroundUnitHealth(m, isVehicle)
    if not m or not m.Parent then return 0, 100 end
    if isVehicle then
        local maxHp = tonumber(m:GetAttribute("VehicleHealthMax")) or tonumber(m:GetAttribute("MaxHealth")) or 100
        local hp = tonumber(m:GetAttribute("VehicleHealth"))
        if hp == nil then hp = tonumber(m:GetAttribute("Health")) end
        if hp == nil then hp = maxHp end
        return hp, math.max(maxHp, 1)
    end
    local maxHp = tonumber(m:GetAttribute("SquadHealthMax")) or tonumber(m:GetAttribute("MaxHealth")) or 100
    local hp = tonumber(m:GetAttribute("SquadHealth")) or tonumber(m:GetAttribute("Health"))
    if hp == nil then
        local sumHp, sumMax = 0, 0
        for _, ch in ipairs(m:GetChildren()) do
            if ch:IsA("Model") then
                local hum = ch:FindFirstChildOfClass("Humanoid")
                if hum then
                    sumHp = sumHp + math.max(hum.Health, 0)
                    sumMax = sumMax + math.max(hum.MaxHealth, 1)
                end
            elseif ch:IsA("Humanoid") then
                sumHp = sumHp + math.max(ch.Health, 0)
                sumMax = sumMax + math.max(ch.MaxHealth, 1)
            end
        end
        if sumMax > 0 then return sumHp, sumMax end
        hp = maxHp
    end
    return hp, math.max(maxHp, 1)
end

function F.getGroundUnitRank(m, isVehicle)
    if not isVehicle then return 40 end
    local kindId = tostring(m:GetAttribute("VehicleKind") or m.Name)
    local spec = (R.VehicleKinds and R.VehicleKinds.Find) and R.VehicleKinds.Find(kindId) or nil
    local role = tostring((spec and spec.combatRole) or "")
    local lr = string.lower(role .. " " .. kindId)
    if role == "Tank" or string.find(lr, "abrams", 1, true) or string.find(lr, "leopard", 1, true)
        or string.find(lr, "t90", 1, true) or string.find(lr, "tank", 1, true) then
        return 100
    elseif role == "IFV" or string.find(lr, "bradley", 1, true) or string.find(lr, "marder", 1, true) or string.find(lr, "puma", 1, true) then
        return 80
    elseif role == "AA" or role == "AirDefense" or string.find(lr, "gepard", 1, true) or string.find(lr, "avenger", 1, true)
        or string.find(lr, "patriot", 1, true) or string.find(lr, "s350", 1, true) or string.find(lr, "sampt", 1, true) then
        return 75
    elseif role == "Artillery" or string.find(lr, "pzh", 1, true) or string.find(lr, "m109", 1, true)
        or string.find(lr, "msta", 1, true) or string.find(lr, "smerch", 1, true) or string.find(lr, "mortar", 1, true) then
        return 70
    elseif string.find(lr, "truck", 1, true) or string.find(lr, "excavator", 1, true) then
        return 30
    end
    return 55
end

function F.isLandingCraft(ship, spec)
    if not ship or not ship.Parent then return false, 0, 0 end
    local kind = tostring(ship:GetAttribute("ShipKind") or (spec and spec.id) or ship.Name)
    local nameStr = tostring((spec and spec.name) or ship.Name)
    local lk = string.lower(kind .. " " .. nameStr)
    local isLand = false
    local tonnesCap = 0
    local squadCap = 0

    if spec and spec.landing then
        isLand = true
        tonnesCap = tonumber(spec.landing.deck and spec.landing.deck.tonnes) or 0
        squadCap = tonumber(spec.landing.squads) or 0
    end
    if not isLand and R.ShipKinds and R.ShipKinds.SizeClass then
        local okSc, sc = pcall(function() return R.ShipKinds.SizeClass(kind) end)
        if okSc and sc == "Landing" then isLand = true end
    end
    if not isLand then
        if ship:GetAttribute("LandingState") ~= nil
            or ship:GetAttribute("LandingVehicles") ~= nil
            or ship:GetAttribute("LandingSquads") ~= nil then
            isLand = true
        end
    end
    if not isLand then
        if string.find(lk, "besson", 1, true) or string.find(lk, "benson", 1, true) or string.find(lk, "bensen", 1, true)
            or string.find(lk, "lcac", 1, true) or string.find(lk, "rhib", 1, true)
            or string.find(lk, "landing", 1, true) or string.find(lk, "lsv", 1, true) or string.find(lk, "lst", 1, true) then
            -- Pastikan bukan Wasp amphibious assault ship
            if not string.find(lk, "wasp", 1, true) and not (spec and spec.wellDeck) then
                isLand = true
            end
        end
    end

    if isLand then
        if tonnesCap <= 0 then
            if string.find(lk, "bensen", 1, true) or string.find(lk, "benson", 1, true) or string.find(lk, "besson", 1, true) or string.find(lk, "lsv", 1, true) then
                -- Bensen Class: 6 tanks (360t) / 10 IFVs (340t) + 6 squads
                tonnesCap = 360
                if squadCap <= 0 then squadCap = 6 end
            elseif string.find(lk, "lcac", 1, true) then
                tonnesCap = 160
                if squadCap <= 0 then squadCap = 5 end
            elseif string.find(lk, "rhib", 1, true) then
                tonnesCap = 0
                if squadCap <= 0 then squadCap = 1 end
            else
                tonnesCap = 200
                if squadCap <= 0 then squadCap = 4 end
            end
        end
    end
    return isLand, tonnesCap, squadCap
end

function F.isWaspOrSub(ship, spec)
    if not ship or not ship.Parent then return true end
    local kind = tostring(ship:GetAttribute("ShipKind") or (spec and spec.id) or ship.Name)
    local nameStr = tostring((spec and spec.name) or ship.Name)
    local lk = string.lower(kind .. " " .. nameStr)
    if (spec and spec.wellDeck ~= nil) or kind == "Wasp" or string.find(lk, "wasp", 1, true) then
        return true
    end
    if (spec and spec.submarine == true) or ship:GetAttribute("Submarine") == true
        or string.find(lk, "sub", 1, true) or string.find(lk, "virginia", 1, true) or string.find(lk, "yasen", 1, true) then
        return true
    end
    return false
end

function F.isEscortEligibleShip(shipRec)
    if not shipRec or not shipRec.model or not shipRec.model.Parent then return false end
    if shipRec.destroyed or shipRec.repairing or shipRec.readiness ~= "Active" or not shipRec.pos then return false end
    local isLand = F.isLandingCraft(shipRec.model, shipRec.spec)
    if isLand then return false end
    if F.isWaspOrSub(shipRec.model, shipRec.spec) then return false end
    if S.rigEnabled or next(S.rigReturningShips) ~= nil then
        if shipRec.model == S.rigActiveShip or shipRec.model == S.rigReliefShip or S.rigReturningShips[shipRec.model] then
            return false
        end
    end
    return true
end

function F.scanGroundUnits()
    local uid = LocalPlayer.UserId
    local allied = F.getAlliedUserMap()
    local coldFrontJoined = (LocalPlayer:GetAttribute("ColdFrontJoined") == true)
    local now = os.clock()
    local ownMainland, ownPlot, hostiles = {}, {}, {}

    local function inspectFolder(folderName, isVehicle)
        local folder = Workspace:FindFirstChild(folderName)
        if not folder then return end
        for _, m in ipairs(folder:GetChildren()) do
            if m:IsA("Model") and m:GetAttribute("Destroyed") ~= true and m:GetAttribute("Embarking") == nil then
                local owner = tonumber(m:GetAttribute("OwnerUserId")) or 0
                local fac = tostring(m:GetAttribute("Faction") or "")
                local isColdFront = (m:GetAttribute("ColdFrontGarrison") == true)
                local pos = F.getGroundUnitPos(m, isVehicle)
                if pos then
                    local isMineUnit = (owner == uid and fac ~= "Hostile") or (isColdFront and coldFrontJoined)
                    if isMineUnit then
                        local hp, maxHp = F.getGroundUnitHealth(m, isVehicle)
                        if hp > 0 then
                            local hpRec = S.landGroundUnitHp[m]
                            local takingFire = false
                            if hpRec then
                                if hp < (hpRec.hp - 0.5) then
                                    hpRec.damagedUntil = now + 8.0
                                end
                                hpRec.hp = hp
                                takingFire = (hpRec.damagedUntil or 0) > now
                            else
                                S.landGroundUnitHp[m] = {hp = hp, damagedUntil = 0}
                            end
                            local rec = {
                                model = m,
                                isVehicle = isVehicle,
                                kind = tostring(m:GetAttribute(isVehicle and "VehicleKind" or "SquadKind") or m.Name),
                                pos = pos,
                                hp = hp,
                                maxHp = maxHp,
                                rank = F.getGroundUnitRank(m, isVehicle),
                                takingFire = takingFire,
                            }
                            if F.isPointOnOwnPlot(pos) then
                                table.insert(ownPlot, rec)
                            elseif F.isPointOnMainland(pos) then
                                table.insert(ownMainland, rec)
                            end
                        end
                    elseif fac == "Hostile" or (isColdFront and not coldFrontJoined) or (owner > 0 and owner ~= uid and not allied[owner]) then
                        if F.isPointOnMainland(pos) then
                            local hp = F.getGroundUnitHealth(m, isVehicle)
                            if hp > 0 then
                                table.insert(hostiles, {
                                    model = m,
                                    isVehicle = isVehicle,
                                    kind = tostring(m:GetAttribute(isVehicle and "VehicleKind" or "SquadKind") or m.Name),
                                    pos = pos,
                                    hp = hp,
                                })
                            end
                        end
                    end
                end
            end
        end
    end

    inspectFolder("MilitaryTrucks", true)
    inspectFolder("Squads", false)

    table.sort(ownMainland, function(a, b)
        if a.rank ~= b.rank then return a.rank > b.rank end
        return a.hp > b.hp
    end)
    table.sort(ownPlot, function(a, b)
        if a.rank ~= b.rank then return a.rank > b.rank end
        return a.hp > b.hp
    end)

    local active100 = {}
    local vehCnt, sqCnt = 0, 0
    local cap = math.min(#ownMainland, D.LAND_GROUND_MAX_UNITS)
    for i = 1, cap do
        local rec = ownMainland[i]
        active100[i] = rec
        if rec.isVehicle then vehCnt = vehCnt + 1 else sqCnt = sqCnt + 1 end
    end
    S.landGroundVehCount = vehCnt
    S.landGroundSqCount = sqCnt
    return active100, #ownMainland, ownPlot, hostiles
end

function F.sendGroundOrdersBatch(orderList, action)
    if not R.RtsOrderUnits or not orderList or #orderList == 0 then return 0 end
    local act = action or "AttackMove"
    local batchSz = D.LAND_GROUND_BATCH_SIZE or 50
    local sent = 0
    local i = 1
    while i <= #orderList do
        local chunk = {}
        local lim = math.min(i + batchSz - 1, #orderList)
        for j = i, lim do
            table.insert(chunk, orderList[j])
        end
        S.landOrderReqId = (S.landOrderReqId % 2000000000) + 1
        local reqId = S.landOrderReqId
        local ok = pcall(function()
            R.RtsOrderUnits:FireServer({
                requestId = reqId,
                action = act,
                orders = chunk,
            })
        end)
        if ok then sent = sent + #chunk end
        i = lim + 1
        if i <= #orderList then task.wait(0.18) end
    end
    return sent
end

function F.getNextRingSweepPoint(unitModel, unitPos, centerPos, radius, idx, forceAdvance)
    local rBase = math.clamp(tonumber(radius) or 42, 24, 68)
    local dir = (idx % 2 == 1) and 1 or -1
    local phase = (idx * 0.65)
    local rOuter = math.max(rBase * 0.80, 18)
    local rMid = math.max(rBase * 0.48, 12)
    local rInner = math.max(rBase * 0.20, 6)
    local step = S.landGroundUnitRingStep[unitModel]
    if not step or step < 1 or step > 12 then
        step = ((idx - 1) % 12) + 1
        S.landGroundUnitRingStep[unitModel] = step
    end

    local function pointForStep(s)
        local wx, wz
        if s <= 6 then
            local ang = phase + dir * ((s - 1) * (math.pi * 2 / 6))
            wx, wz = centerPos.X + math.cos(ang) * rOuter, centerPos.Z + math.sin(ang) * rOuter
        elseif s <= 10 then
            local ang = phase + 0.5 + dir * ((s - 7) * (math.pi * 2 / 4))
            wx, wz = centerPos.X + math.cos(ang) * rMid, centerPos.Z + math.sin(ang) * rMid
        elseif s == 11 then
            local ang = phase + 1.0
            wx, wz = centerPos.X + math.cos(ang) * rInner, centerPos.Z + math.sin(ang) * rInner
        else
            wx, wz = centerPos.X, centerPos.Z
        end
        return Vector3.new(wx, F.getGroundYAt(wx, wz, centerPos.Y), wz)
    end

    local pt = pointForStep(step)
    local dCur = unitPos and (Vector3.new(unitPos.X - pt.X, 0, unitPos.Z - pt.Z)).Magnitude or 999
    if forceAdvance or dCur <= 26 then
        step = (step % 12) + 1
        S.landGroundUnitRingStep[unitModel] = step
        pt = pointForStep(step)
    end
    return pt, step
end

function F.findOwnTankStorage()
    local pr = Workspace:FindFirstChild("PlacedRoads")
    if not pr then return nil end
    local uid = LocalPlayer.UserId
    for _, b in ipairs(pr:GetChildren()) do
        if b:IsA("Model") and b:GetAttribute("PlacementOwnerUserId") == uid
            and b:GetAttribute("Destroyed") ~= true and b:GetAttribute("UnderConstruction") ~= true then
            local tpl = tostring(b:GetAttribute("RoadTemplateName") or b:GetAttribute("TemplateName") or b.Name)
            if tpl == "MilitaryCarStorage" or string.find(string.lower(tpl), "militarycarstorage", 1, true) then
                return b
            end
        end
    end
    return nil
end

function F.getTankStorageStock()
    local items = {}
    local totalCombat = 0
    if not R.VehicleKinds or not R.VehicleKinds.GetDeployable then return items, 0 end
    local okG, list = pcall(R.VehicleKinds.GetDeployable)
    if not okG or type(list) ~= "table" then return items, 0 end

    for _, vk in ipairs(list) do
        if type(vk) == "table" and vk.id and vk.deployment and vk.deployment.totalAttribute and not vk.deployment.fleet then
            local stock = math.max(math.floor(tonumber(LocalPlayer:GetAttribute(vk.deployment.totalAttribute)) or 0), 0)
            if stock > 0 then
                local role = tostring(vk.combatRole or "")
                local lid = string.lower(tostring(vk.id) .. " " .. role)
                local rank = 55
                if role == "Tank" or string.find(lid, "abrams", 1, true) or string.find(lid, "leopard", 1, true) or string.find(lid, "t90", 1, true) then
                    rank = 100
                elseif role == "IFV" or string.find(lid, "bradley", 1, true) or string.find(lid, "marder", 1, true) or string.find(lid, "puma", 1, true) then
                    rank = 80
                elseif role == "AA" or role == "AirDefense" or string.find(lid, "gepard", 1, true) or string.find(lid, "patriot", 1, true) then
                    rank = 75
                elseif role == "Artillery" or string.find(lid, "pzh", 1, true) or string.find(lid, "m109", 1, true) or string.find(lid, "smerch", 1, true) then
                    rank = 70
                elseif string.find(lid, "excavator", 1, true) or string.find(lid, "truck", 1, true) then
                    rank = 15
                end
                local tonnes = (R.ShipKinds and R.ShipKinds.TonnesOf) and tonumber(R.ShipKinds.TonnesOf(vk)) or ((role == "Tank") and 60 or 34)
                if not tonnes or tonnes <= 0 then tonnes = 34 end
                table.insert(items, {
                    id = vk.id,
                    name = (vk.deployment and vk.deployment.displayName) or vk.unitName or vk.id,
                    stock = stock,
                    rank = rank,
                    tonnes = tonnes,
                })
                if rank >= 25 then totalCombat = totalCombat + stock end
            end
        end
    end

    table.sort(items, function(a, b)
        if a.rank ~= b.rank then return a.rank > b.rank end
        return a.tonnes > b.tonnes
    end)
    return items, totalCombat
end

function F.deployStorageVehiclesForTransport(tr, maxAddUnits)
    if not tr or not R.TankDeployBatch then return 0 end
    local now = os.clock()
    if now < (S.landTankDeployCd or 0) then return 0 end
    local storage = F.findOwnTankStorage()
    if not storage then return 0 end

    local items = F.getTankStorageStock()
    if #items == 0 then return 0 end

    local deckTonnes = math.max(tonumber(tr.tonnesCap) or 0, 0)
    if deckTonnes <= 0 then return 0 end
    local estUsedTonnes = (tr.cargoVeh or 0) * 60
    local freeTonnes = math.max(deckTonnes - estUsedTonnes, 0)
    if freeTonnes < 6 and (tr.cargoVeh or 0) > 0 then return 0 end

    local maxBatch = math.clamp(math.floor(tonumber(maxAddUnits) or 10), 1, 10)
    local batchList = {}
    local pickedTotal = 0
    local remTonnes = (freeTonnes > 0) and freeTonnes or deckTonnes

    for _, it in ipairs(items) do
        if pickedTotal >= maxBatch then break end
        if it.rank >= 25 and it.stock > 0 then
            local canFit = math.floor(remTonnes / math.max(it.tonnes, 6))
            if canFit <= 0 and pickedTotal == 0 and (tr.cargoVeh or 0) == 0 then
                canFit = 1
            end
            local take = math.min(it.stock, canFit, maxBatch - pickedTotal)
            if take > 0 then
                table.insert(batchList, {kindId = it.id, count = take})
                pickedTotal = pickedTotal + take
                remTonnes = math.max(remTonnes - take * it.tonnes, 0)
            end
        end
    end

    if #batchList == 0 then return 0 end
    S.landTankDeployCd = now + 3.0
    local ok = pcall(function()
        R.TankDeployBatch:FireServer(storage, batchList)
    end)
    return ok and pickedTotal or 0
end

function F.isDryLandPos(pos)
    if not pos then return false, nil end
    local seaY = (R.ShipKinds and tonumber(R.ShipKinds.SeaLevel)) or 0
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local excl = {}
    for _, fn in ipairs({"Ships", "MilitaryTrucks", "Squads", "Helicopters"}) do
        local f = Workspace:FindFirstChild(fn)
        if f then table.insert(excl, f) end
    end
    params.FilterDescendantsInstances = excl
    local ok, res = pcall(function()
        return Workspace:Raycast(Vector3.new(pos.X, 320, pos.Z), Vector3.new(0, -400, 0), params)
    end)
    if ok and res and res.Position and res.Position.Y > (seaY + 1.5) then
        return true, res.Position
    end
    return false, nil
end

function F.computeSafeStagingPoint(targetPos, centroidPos, sites)
    if not targetPos then return nil end
    local minX, maxX, minZ, maxZ = F.getMainlandPatrolBounds()
    local dx = (centroidPos and (centroidPos.X - targetPos.X)) or 0
    local dz = (centroidPos and (centroidPos.Z - targetPos.Z)) or 0
    local mag = math.sqrt(dx * dx + dz * dz)
    if mag < 10 then
        local cx = (minX + maxX) * 0.5
        local cz = (minZ + maxZ) * 0.5
        dx, dz = cx - targetPos.X, cz - targetPos.Z
        mag = math.sqrt(dx * dx + dz * dz)
    end
    if mag < 1 then dx, dz, mag = 1, 0, 1 end
    local baseAng = math.atan2(dz, dx)
    local dist = D.LAND_GROUND_STAGING_DIST or 170
    local offsets = {0, 0.42, -0.42, 0.85, -0.85, 1.3, -1.3}

    for _, off in ipairs(offsets) do
        local ang = baseAng + off
        local px = math.clamp(targetPos.X + math.cos(ang) * dist, minX + 30, maxX - 30)
        local pz = math.clamp(targetPos.Z + math.sin(ang) * dist, minZ + 30, maxZ - 30)
        local okDry, hitPos = F.isDryLandPos(Vector3.new(px, targetPos.Y, pz))
        if okDry and hitPos then
            return hitPos
        end
    end

    -- Fallback ke interpolasi dari titik Mainland darat terdekat (pasti di daratan!)
    local bestSite, bestD = nil, math.huge
    for _, s in ipairs(sites or {}) do
        if s.pos then
            local d = (Vector3.new(s.pos.X - targetPos.X, 0, s.pos.Z - targetPos.Z)).Magnitude
            if d > 80 and d < bestD then
                bestD = d; bestSite = s
            end
        end
    end
    if bestSite and bestSite.pos then
        local t = math.clamp(dist / math.max(bestD, 1), 0.15, 0.75)
        local p = targetPos:Lerp(bestSite.pos, t)
        return Vector3.new(p.X, F.getGroundYAt(p.X, p.Z, targetPos.Y), p.Z)
    end
    local fx = math.clamp(targetPos.X + (dx / mag) * dist, minX + 30, maxX - 30)
    local fz = math.clamp(targetPos.Z + (dz / mag) * dist, minZ + 30, maxZ - 30)
    return Vector3.new(fx, F.getGroundYAt(fx, fz, targetPos.Y), fz)
end

function F.pickMainlandBeachPos(plotPos, anchorPos, sites, beachIdx, slotIdx)
    local seaY = (R.ShipKinds and tonumber(R.ShipKinds.SeaLevel)) or 0
    local minX, maxX, minZ, maxZ = F.getMainlandPatrolBounds()
    local mCx, mCz = (minX + maxX) * 0.5, (minZ + maxZ) * 0.5
    local refPos = plotPos or Vector3.new(mCx, seaY, minZ - 900)

    -- 1. Cari titik daratan Mainland yang PALING DEKAT dengan plot kita!
    local nearestSite, nearestD = nil, math.huge
    for _, s in ipairs(sites or {}) do
        if s.pos then
            local d = (Vector3.new(s.pos.X - refPos.X, 0, s.pos.Z - refPos.Z)).Magnitude
            if d < nearestD then
                nearestD = d; nearestSite = s
            end
        end
    end
    local startX = nearestSite and nearestSite.pos.X or mCx
    local startZ = nearestSite and nearestSite.pos.Z or mCz

    -- Arah lurus dari daratan Mainland terdekat langsung menuju plot kita (bibir pantai paling dekat!)
    local baseAng = math.atan2(refPos.Z - startZ, refPos.X - startX)
    local rotOffsets = {0, 0.28, -0.28, 0.58, -0.58, 0.95, -0.95, 1.35}
    local idx = ((math.floor(tonumber(beachIdx) or 1) - 1) % #rotOffsets) + 1
    local ang = baseAng + rotOffsets[idx]
    local dirX, dirZ = math.cos(ang), math.sin(ang)
    local dirOut = Vector3.new(dirX, 0, dirZ)

    -- Melangkah dari daratan Mainland terdekat ke arah plot sampai keluar dari darat ke air -> mundur 14 studs tepat di bibir pantai!
    local baseBeach = nil
    local lastDry = nil
    local maxStep = math.min(math.max(nearestD, 600), 1200)
    for step = 0, maxStep, 30 do
        local px = startX + dirX * step
        local pz = startZ + dirZ * step
        local isDry, hitPos = F.isDryLandPos(Vector3.new(px, seaY + 25, pz))
        if isDry and hitPos then
            lastDry = hitPos
        elseif lastDry then
            baseBeach = Vector3.new(lastDry.X - dirX * 14, seaY + 2, lastDry.Z - dirZ * 14)
            break
        end
    end

    if not baseBeach then
        -- Fallback bila terrain pantai belum ter-stream: titik di tepi nearestSite menghadap plot kita
        local offsetDist = nearestSite and 95 or (math.max((maxX - minX) * 0.5, 400) + 40)
        baseBeach = Vector3.new(startX + dirX * offsetDist, seaY + 2, startZ + dirZ * offsetDist)
    end

    local now = os.clock()
    if LocalPlayer.RequestStreamAroundAsync and now >= (S.landBeachStreamCd or 0) then
        S.landBeachStreamCd = now + 12
        task.spawn(function() pcall(function() LocalPlayer:RequestStreamAroundAsync(baseBeach, 1.0) end) end)
    end

    -- Multi-transport slot sejajar di sepanjang bibir pantai (jarak 75 studs antar kapal agar banyak transport tidak tabrakan!)
    local sIdx = math.max(math.floor(tonumber(slotIdx) or 1), 1)
    if sIdx > 1 then
        local perpX, perpZ = -dirZ, dirX
        local sideSign = (sIdx % 2 == 0) and 1 or -1
        local tier = math.floor(sIdx / 2)
        local latOff = sideSign * tier * 75
        local sx = baseBeach.X + perpX * latOff
        local sz = baseBeach.Z + perpZ * latOff
        -- Re-snap ringan ke bibir pantai di jalur paralel bila terrain sudah termuat
        local slotLastDry = nil
        for step = -90, 150, 30 do
            local px = sx + dirX * step
            local pz = sz + dirZ * step
            local isDry, hitPos = F.isDryLandPos(Vector3.new(px, seaY + 25, pz))
            if isDry and hitPos then
                slotLastDry = hitPos
            elseif slotLastDry then
                return Vector3.new(slotLastDry.X - dirX * 14, seaY + 2, slotLastDry.Z - dirZ * 14), dirOut
            end
        end
        return Vector3.new(sx, seaY + 2, sz), dirOut
    end

    return baseBeach, dirOut
end

function F.pickHomePlotBeachPos(plotCenter, plotRadius, mCenter, beachIdx)
    local seaY = (R.ShipKinds and tonumber(R.ShipKinds.SeaLevel)) or 0
    if not plotCenter then
        return Vector3.new(0, seaY + 2, 0), Vector3.new(0, seaY + 4, 0)
    end
    local rPlot = math.clamp(tonumber(plotRadius) or 250, 120, 900)
    local refDir = mCenter and Vector3.new(mCenter.X - plotCenter.X, 0, mCenter.Z - plotCenter.Z) or Vector3.new(0, 0, 1)
    local baseAng = (refDir.Magnitude > 1) and math.atan2(refDir.Z, refDir.X) or 0
    local rotOffsets = {0, 0.35, -0.35, 0.78, -0.78, 1.3, -1.3, math.pi}
    local idx = ((math.floor(tonumber(beachIdx) or 1) - 1) % #rotOffsets) + 1
    local ang = baseAng + rotOffsets[idx]
    local dirX, dirZ = math.cos(ang), math.sin(ang)

    local lastDry = nil
    local maxStep = rPlot + 220
    for step = 0, maxStep, 35 do
        local px = plotCenter.X + dirX * step
        local pz = plotCenter.Z + dirZ * step
        local isDry, hitPos = F.isDryLandPos(Vector3.new(px, seaY + 25, pz))
        if isDry and hitPos then
            lastDry = hitPos
        elseif lastDry then
            local bx = lastDry.X - dirX * 12
            local bz = lastDry.Z - dirZ * 12
            local rx = lastDry.X - dirX * 42
            local rz = lastDry.Z - dirZ * 42
            local beachPt = Vector3.new(bx, seaY + 2, bz)
            local rampDryPt = Vector3.new(rx, F.getGroundYAt(rx, rz, lastDry.Y), rz)
            return beachPt, rampDryPt
        end
    end

    local bx = plotCenter.X + dirX * math.max(rPlot - 12, 60)
    local bz = plotCenter.Z + dirZ * math.max(rPlot - 12, 60)
    local rx = plotCenter.X + dirX * math.max(rPlot - 55, 40)
    local rz = plotCenter.Z + dirZ * math.max(rPlot - 55, 40)
    return Vector3.new(bx, seaY + 2, bz), Vector3.new(rx, F.getGroundYAt(rx, rz, seaY + 4), rz)
end

function F.scanMainlandNavalFleets()
    local allShips = F.scanOwnShips()
    local transports, escorts = {}, {}
    for _, sh in ipairs(allShips) do
        if not sh.destroyed and sh.readiness == "Active" and not sh.repairing and sh.pos then
            local isLand, tonnesCap, squadCap = F.isLandingCraft(sh.model, sh.spec)
            if isLand then
                if sh.model:GetAttribute("InWellDeck") ~= true then
                    sh.isLanding = true
                    sh.tonnesCap = tonnesCap
                    sh.squadCap = squadCap
                    sh.cargoVeh = tonumber(sh.model:GetAttribute("LandingVehicles")) or 0
                    sh.cargoSq = tonumber(sh.model:GetAttribute("LandingSquads")) or 0
                    sh.cargoTotal = sh.cargoVeh + sh.cargoSq
                    sh.landingState = tostring(sh.model:GetAttribute("LandingState") or "")
                    sh.capScore = tonnesCap * 10 + squadCap * 5
                    table.insert(transports, sh)
                end
            elseif F.isEscortEligibleShip(sh) then
                table.insert(escorts, sh)
            end
        end
    end
    -- Urutkan transport kapasitas terbesar dulu: Besson-class > LCAC > RHIB
    table.sort(transports, function(a, b)
        if a.capScore ~= b.capScore then return a.capScore > b.capScore end
        return a.hpPct > b.hpPct
    end)
    return transports, escorts
end

function F.tickMainlandTransportAndEscort(sites, mainlandCount, plotUnits)
    local now = os.clock()
    local seaY = (R.ShipKinds and tonumber(R.ShipKinds.SeaLevel)) or 0
    local transports, escorts = F.scanMainlandNavalFleets()
    S.landTransportCount = #transports
    S.landEscortCount = #escorts

    local plotCenter, plotRadius = F.getPlotCoastalBounds()
    local minX, maxX, minZ, maxZ = F.getMainlandPatrolBounds()
    local mCenter = Vector3.new((minX + maxX) * 0.5, seaY, (minZ + maxZ) * 0.5)
    local needMoreOnMainland = (mainlandCount < D.LAND_GROUND_MAX_UNITS)
    local readyBarracksSq = F.countBarracksSquads()
    local _, storageTotal = F.getTankStorageStock()
    S.landStorageStockTotal = storageTotal
    local haveStorageOrBarracks = (storageTotal > 0) or (readyBarracksSq > 0)
    local havePlotCargo = haveStorageOrBarracks or (#plotUnits > 0)

    -- 1. Operasikan Transport Laut DULU (Bensen Class, LCAC, RHIB):
    --    URUTAN WAJIB: Isi di port sampai penuh -> Keluar port -> LANGSUNG Land di bibir pantai Mainland terdekat dari plot -> Unload -> Balik port isi ulang!
    --    Pengawal baru keluar MENYUSUL setelah ada transport bermuatan keluar port (TIDAK terbalik & TIDAK muter-muter!).
    local hasActiveLoadedTransport = false
    local convoySumX, convoySumZ, convoyCount = 0, 0, 0
    local convoyDir = Vector3.new(0, 0, 1)
    local landingSlotCounter = 0
    local plotStageOrders = {}
    local stagedUnitIdx = 1

    for _, tr in ipairs(transports) do
        local st = S.landTransportState[tr.model]
        if not st then
            st = {
                phase = "IDLE",
                homeBeachIdx = 1,
                beachIdx = S.landTransportBeachIdx,
                lastOrderAt = 0,
                lastLoadAt = 0,
                lastCargo = tr.cargoTotal,
                lastCargoAt = now,
                lastPos = tr.pos,
                lastPosAt = now,
                waitEscortSince = 0,
            }
            S.landTransportState[tr.model] = st
        end

        -- Lacak pertumbuhan muatan agar Bensen Class (6 tank / 10 IFV + 6 squad) & LCAC sempat penuh di port sebelum keluar!
        if tr.cargoTotal ~= (st.lastCargo or 0) then
            st.lastCargo = tr.cargoTotal
            st.lastCargoAt = now
        end

        local distToPlot = plotCenter and (Vector3.new(tr.pos.X - plotCenter.X, 0, tr.pos.Z - plotCenter.Z)).Magnitude or math.huge
        local distToMainland = (Vector3.new(tr.pos.X - mCenter.X, 0, tr.pos.Z - mCenter.Z)).Magnitude
        local nearHome = plotCenter and (distToPlot <= (plotRadius + 380)) or false
        local onMainlandCoast = (not nearHome) and (distToMainland < distToPlot)

        local isStalled = false
        if st.lastPos and (now - (st.lastPosAt or 0)) >= 12.0 then
            local moved = (Vector3.new(tr.pos.X - st.lastPos.X, 0, tr.pos.Z - st.lastPos.Z)).Magnitude
            isStalled = (moved < 6)
            st.lastPos = tr.pos
            st.lastPosAt = now
        end

        local maxVehSlots = ((tr.tonnesCap or 0) > 0) and math.max(math.floor((tr.tonnesCap or 0) / 34), 2) or 0
        local maxCargoSlots = math.max(maxVehSlots + (tr.squadCap or 0), 1)
        local canFitMoreVeh = ((tr.tonnesCap or 0) > 0) and (storageTotal > 0) and ((tr.cargoVeh or 0) < maxVehSlots)
        local canFitMoreSq = ((tr.squadCap or 0) > 0) and (readyBarracksSq > 0) and ((tr.cargoSq or 0) < (tr.squadCap or 0))

        local stillLoadingAtPort = (tr.cargoTotal > 0)
            and tr.isMoored
            and needMoreOnMainland
            and (canFitMoreVeh or canFitMoreSq)
            and ((tr.cargoTotal + mainlandCount) < D.LAND_GROUND_MAX_UNITS)
            and ((now - (st.lastCargoAt or now)) < 5.5)

        local stillLoadingAtHome = (tr.cargoTotal > 0)
            and nearHome
            and (tr.landingState == "Beached")
            and needMoreOnMainland
            and (#plotUnits > 0)
            and (tr.cargoTotal < maxCargoSlots)
            and ((tr.cargoTotal + mainlandCount) < D.LAND_GROUND_MAX_UNITS)
            and ((now - (st.lastCargoAt or now)) < 6.0)

        if tr.cargoTotal == 0 or stillLoadingAtPort or stillLoadingAtHome then
            st.waitEscortSince = 0
            if not (needMoreOnMainland and havePlotCargo) and tr.cargoTotal == 0 then
                if tr.isMoored or nearHome then
                    st.phase = "STANDBY"
                else
                    st.phase = "BALIK PORT (STANDBY)"
                    if R.NavalReturn and (now - (st.lastOrderAt or 0)) >= 7.0 then
                        st.lastOrderAt = now
                        pcall(function() R.NavalReturn:FireServer({tr.model}) end)
                    end
                end
            elseif haveStorageOrBarracks and (tr.isMoored or not (nearHome and tr.landingState == "Beached")) then
                -- TAHAP 1: ISI TRANSPORT DULU DI DALAM PORT (DeployBatch dari MilitaryCarStorage + AssignMission dari Barracks)
                if tr.isMoored then
                    st.phase = string.format("ISI DI PORT (%d Veh + %d Sq | Stok:%d)", tr.cargoVeh or 0, tr.cargoSq or 0, storageTotal)
                    if canFitMoreVeh then
                        local roomLeft = math.max(D.LAND_GROUND_MAX_UNITS - mainlandCount - tr.cargoTotal, 1)
                        local deployed = F.deployStorageVehiclesForTransport(tr, math.min(roomLeft, 10))
                        if deployed > 0 then
                            st.lastCargoAt = now
                        end
                    end
                    if canFitMoreSq and R.BarracksAssignMission and now >= (S.landBoardMissionCd or 0) then
                        local brk = F.findOwnBarracks()
                        local sqId = F.pickCheapestReadySquad()
                        local mId = nil
                        if R.MissionCatalog and R.MissionCatalog.GetOrderedItems then
                            local okM, itemsM = pcall(function() return R.MissionCatalog.GetOrderedItems() end)
                            if okM and type(itemsM) == "table" and itemsM[1] and itemsM[1].id then
                                mId = itemsM[1].id
                            end
                        end
                        if brk and sqId and mId then
                            S.landBoardMissionCd = now + 2.0
                            pcall(function() R.BarracksAssignMission:FireServer(brk, mId, sqId) end)
                            st.lastCargoAt = now
                        end
                    end
                else
                    -- Transport kosong di laut / habis Unload di Mainland -> langsung balik ke port agar Moored & diisi ulang!
                    st.phase = "BALIK PORT (ISI ULANG)"
                    if R.NavalReturn and (now - (st.lastOrderAt or 0)) >= 7.0 then
                        st.lastOrderAt = now
                        pcall(function() R.NavalReturn:FireServer({tr.model}) end)
                    end
                end
            else
                -- Fallback sekunder bila stok Storage = 0 & ada unit darat di plot kita
                local homeBeachPos, homeRampDryPos = F.pickHomePlotBeachPos(plotCenter, plotRadius, mCenter, st.homeBeachIdx or 1)
                if tr.isMoored then
                    st.phase = "DEPLOY KE PANTAI BASE"
                    if #plotUnits > 0 and (tr.tonnesCap or 0) > 0 then
                        F.deployShipIfMoored(tr.model)
                    end
                elseif tr.isLeavingPort then
                    st.phase = "LEAVING PORT"
                elseif nearHome and tr.landingState == "Beached" then
                    st.phase = string.format("MUAT DI PANTAI BASE (%d Veh + %d Sq)", tr.cargoVeh or 0, tr.cargoSq or 0)
                    local rampDry = homeRampDryPos
                    if plotCenter then
                        local vIn = Vector3.new(plotCenter.X - tr.pos.X, 0, plotCenter.Z - tr.pos.Z)
                        if vIn.Magnitude > 1 then
                            local uIn = vIn.Unit
                            local rx = tr.pos.X + uIn.X * 36
                            local rz = tr.pos.Z + uIn.Z * 36
                            rampDry = Vector3.new(rx, F.getGroundYAt(rx, rz, seaY + 4), rz)
                        end
                    end
                    if #plotUnits > 0 and (now - (st.lastLoadAt or 0)) >= 2.5 then
                        local assigned = 0
                        while stagedUnitIdx <= #plotUnits and assigned < 12 do
                            local pu = plotUnits[stagedUnitIdx]
                            stagedUnitIdx = stagedUnitIdx + 1
                            if pu and pu.model and pu.model.Parent then
                                local d = (Vector3.new(pu.pos.X - rampDry.X, 0, pu.pos.Z - rampDry.Z)).Magnitude
                                if d > 28 then
                                    table.insert(plotStageOrders, {unit = pu.model, position = rampDry})
                                end
                                assigned = assigned + 1
                            end
                        end
                    end
                    if R.LandingOrder and (now - (st.lastLoadAt or 0)) >= 2.5 then
                        st.lastLoadAt = now
                        pcall(function() R.LandingOrder:FireServer(tr.model, "Load") end)
                    end
                else
                    st.phase = "KE PANTAI BASE (MUAT)"
                    if #plotUnits > 0 and (now - (st.lastLoadAt or 0)) >= 4.5 then
                        st.lastLoadAt = now
                        local assigned = 0
                        while stagedUnitIdx <= #plotUnits and assigned < 12 do
                            local pu = plotUnits[stagedUnitIdx]
                            stagedUnitIdx = stagedUnitIdx + 1
                            if pu and pu.model and pu.model.Parent then
                                local d = (Vector3.new(pu.pos.X - homeRampDryPos.X, 0, pu.pos.Z - homeRampDryPos.Z)).Magnitude
                                if d > 38 then
                                    table.insert(plotStageOrders, {unit = pu.model, position = homeRampDryPos})
                                end
                                assigned = assigned + 1
                            end
                        end
                    end
                    local shouldHomeLand = (tr.landingState ~= "Approaching") or isStalled or tr.isIdle or tr.isBlocked
                    if shouldHomeLand and R.LandingOrder and (now - (st.lastOrderAt or 0)) >= 8.5 then
                        st.lastOrderAt = now
                        if isStalled or tr.isBlocked then
                            st.homeBeachIdx = ((st.homeBeachIdx or 1) % 8) + 1
                            homeBeachPos, homeRampDryPos = F.pickHomePlotBeachPos(plotCenter, plotRadius, mCenter, st.homeBeachIdx)
                        end
                        pcall(function() R.LandingOrder:FireServer(tr.model, "Land", homeBeachPos) end)
                    end
                end
            end
        else
            -- TAHAP 2: TRANSPORT SUDAH TERISI -> KELUAR PORT DULU -> LANGSUNG LANDING DI BIBIR PANTAI MAINLAND TERDEKAT DARI PLOT!
            hasActiveLoadedTransport = true
            if tr.isMoored then
                st.phase = "KELUAR PORT (BERMUATAN)"
                F.deployShipIfMoored(tr.model)
            elseif tr.isLeavingPort then
                st.phase = "LEAVING PORT"
            elseif tr.landingState == "Beached" and onMainlandCoast then
                -- Sudah tiba di bibir pantai Mainland -> langsung Unload kendaraan & pasukan!
                st.phase = "UNLOAD DI PANTAI MAINLAND"
                if R.LandingOrder and (now - (st.lastOrderAt or 0)) >= 2.5 then
                    st.lastOrderAt = now
                    pcall(function() R.LandingOrder:FireServer(tr.model, "Unload") end)
                end
            else
                -- Begitu keluar port dengan muatan -> LANGSUNG LANDING KE BIBIR PANTAI MAINLAND TERDEKAT DARI PLOT (TANPA holdPt / TANPA MUTER2!)
                landingSlotCounter = landingSlotCounter + 1
                local slotBeach = F.pickMainlandBeachPos(plotCenter, nil, sites, st.beachIdx or S.landTransportBeachIdx, landingSlotCounter)
                st.phase = "LANDING PANTAI MAINLAND TERDEKAT"

                -- Sekali statusnya sudah "Approaching", JANGAN ditimpa ordernya lagi (hanya ulang bila Idle / Blocked / macet > 12d!)
                local shouldSendLand = (tr.landingState ~= "Approaching") or isStalled or tr.isIdle or tr.isBlocked
                if shouldSendLand and R.LandingOrder and (now - (st.lastOrderAt or 0)) >= 9.0 then
                    st.lastOrderAt = now
                    if isStalled or tr.isBlocked then
                        st.beachIdx = ((st.beachIdx or 1) % 8) + 1
                        slotBeach = F.pickMainlandBeachPos(plotCenter, nil, sites, st.beachIdx, landingSlotCounter)
                    end
                    pcall(function() R.LandingOrder:FireServer(tr.model, "Land", slotBeach) end)
                end

                convoySumX = convoySumX + tr.pos.X
                convoySumZ = convoySumZ + tr.pos.Z
                convoyCount = convoyCount + 1
                if slotBeach then
                    local v = Vector3.new(slotBeach.X - tr.pos.X, 0, slotBeach.Z - tr.pos.Z)
                    if v.Magnitude > 1 then convoyDir = v.Unit end
                end
            end
        end
    end

    if #plotStageOrders > 0 then
        F.sendGroundOrdersBatch(plotStageOrders, "Move")
    end

    -- TAHAP 3: BARU DISUSUL SEMUA KAPAL PENGAWAL (KECUALI Wasp & Kapal Selam) DENGAN FORMASI LEBAR ANTI-MUTER!
    local deployedEscorts = {}
    for _, esc in ipairs(escorts) do
        if esc.isMoored then
            -- Pengawal HANYA keluar dari port SETELAH ada transport bermuatan yang mulai keluar/berlayar!
            if hasActiveLoadedTransport then
                F.deployShipIfMoored(esc.model)
            end
        elseif not esc.isLeavingPort then
            F.ensureShipCombatModes(esc.model)
            table.insert(deployedEscorts, esc)
        end
    end

    if #deployedEscorts > 0 then
        local nearestBeach, offshoreDir = F.pickMainlandBeachPos(plotCenter, nil, sites, S.landTransportBeachIdx, 1)
        offshoreDir = (offshoreDir and offshoreDir.Magnitude > 0.1) and offshoreDir.Unit or Vector3.new(0, 0, -1)

        -- Tentukan titik tengah barisan pengawal:
        --   (A) Saat konvoi transport menyeberang -> 240 studs di depan konvoi (tidak melewati lepas pantai Mainland)
        --   (B) Saat transport sedang unload / balik port -> DIAM SIAGA di garis blokade lepas pantai Mainland (ZERO muter-muter!)
        local screenCenter, screenFwd
        local coastalLinePos = Vector3.new(nearestBeach.X + offshoreDir.X * 290, seaY, nearestBeach.Z + offshoreDir.Z * 290)
        if convoyCount > 0 then
            local cPos = Vector3.new(convoySumX / convoyCount, seaY, convoySumZ / convoyCount)
            local distConvoyToBeach = (Vector3.new(nearestBeach.X - cPos.X, 0, nearestBeach.Z - cPos.Z)).Magnitude
            if distConvoyToBeach > 520 then
                screenCenter = Vector3.new(cPos.X + convoyDir.X * 240, seaY, cPos.Z + convoyDir.Z * 240)
                screenFwd = convoyDir
            else
                screenCenter = coastalLinePos
                screenFwd = Vector3.new(-offshoreDir.X, 0, -offshoreDir.Z)
            end
        else
            screenCenter = coastalLinePos
            screenFwd = Vector3.new(-offshoreDir.X, 0, -offshoreDir.Z)
        end

        local perp = Vector3.new(-screenFwd.Z, 0, screenFwd.X)
        local nEsc = #deployedEscorts
        local perRow = 6
        local colSpacing = 90
        local rowSpacing = 105

        for idx, esc in ipairs(deployedEscorts) do
            -- Aktif menembak semua ancaman kapal permukaan & kapal selam musuh
            pcall(function() F.engageRigEnemies(esc, screenCenter) end)

            -- Barisan lebar multi-lapis (jarak aman 90 studs antar kapal -> anti tabrakan untuk armada pengawal banyak!)
            local rowIdx = math.floor((idx - 1) / perRow)
            local colIdx = (idx - 1) % perRow
            local shipsInThisRow = math.min(perRow, nEsc - rowIdx * perRow)
            local colOffset = (colIdx - (shipsInThisRow - 1) * 0.5) * colSpacing
            local rowOffset = -rowIdx * rowSpacing

            local stX = screenCenter.X + perp.X * colOffset + screenFwd.X * rowOffset
            local stZ = screenCenter.Z + perp.Z * colOffset + screenFwd.Z * rowOffset

            -- Pastikan titik jaga berada di laut aman (dorong ke arah laut lepas bila terlalu dekat pulau)
            if not F.isWaterPointSafe(stX, stZ, 24) then
                for push = 1, 3 do
                    local candX = stX + offshoreDir.X * (push * 90)
                    local candZ = stZ + offshoreDir.Z * (push * 90)
                    if F.isWaterPointSafe(candX, candZ, 24) then
                        stX, stZ = candX, candZ
                        break
                    end
                end
            end

            local stationPos = Vector3.new(stX, seaY, stZ)
            local dSt = (Vector3.new(esc.pos.X - stationPos.X, 0, esc.pos.Z - stationPos.Z)).Magnitude
            local lastOrd = S.landEscortOrderAt[esc.model] or 0
            local lastDest = S.landEscortLastDest[esc.model]
            local destShift = lastDest and (Vector3.new(stationPos.X - lastDest.X, 0, stationPos.Z - lastDest.Z)).Magnitude or math.huge

            local lastP = S.landEscortLastPos[esc.model]
            local escStalled = false
            if not lastP then
                S.landEscortLastPos[esc.model] = {pos = esc.pos, at = now}
            elseif (now - lastP.at) >= 10.0 then
                escStalled = ((Vector3.new(esc.pos.X - lastP.pos.X, 0, esc.pos.Z - lastP.pos.Z)).Magnitude < 5)
                S.landEscortLastPos[esc.model] = {pos = esc.pos, at = now}
            end

            -- ANTI-MUTER GATE: jangan timpa order kapal besar tiap beberapa detik! Hanya kirim kalau tujuan bergeser >180 studs & >=12d, atau benar-benar Idle/Blocked!
            local needOrder = (lastDest == nil and dSt > 70)
                or (destShift > 180 and dSt > 90 and (now - lastOrd) >= 12.0)
                or ((esc.isIdle or esc.isBlocked or escStalled) and dSt > 85 and (now - lastOrd) >= 10.0)
            if needOrder then
                S.landEscortOrderAt[esc.model] = now
                S.landEscortLastDest[esc.model] = stationPos
                F.sendShipRoute(esc.model, {stationPos})
            end
        end
    end
end

function F.tickMainlandGroundArmy()
    if not S.landGroundEnabled then return end
    local now = os.clock()
    local sites, byId = F.getMainlandSites()
    local allied = F.getAlliedUserMap()

    -- Pastikan 7 Strategic Zones ikut ter-stream di background
    local zCnt = 0
    for zName in pairs(D.LAND_ZONE_NAMES) do
        if D.landZonePosCache[zName] and D.landZonePosCache[zName].pos then zCnt = zCnt + 1 end
    end
    if zCnt < 7 then
        F.scanMainlandZonesAsync()
    end

    local active100, totalMainland, plotUnits, hostiles = F.scanGroundUnits()
    S.landGroundCount = #active100
    S.landGroundTotalMainland = totalMainland
    S.landGroundPlotCount = #plotUnits
    S.landGroundEnemyCount = #hostiles

    -- Jalankan Transport Laut (Besson/LCAC/RHIB) + Kawal Kapal (Non-Wasp & Non-Sub) non-stop jika aktif
    if S.landTransportEnabled then
        pcall(function() F.tickMainlandTransportAndEscort(sites, #active100, plotUnits) end)
    end

    if #active100 == 0 then
        S.landGroundPhase = "WAIT_UNITS"
        S.landGroundTargetKey = nil
        S.landGroundTargetName = "Menunggu unit darat di Mainland"
        table.clear(S.landGroundControlledSet)
        F.setLandGroundStatus(string.format("Mainland: 0/100 unit darat | Plot siap: %d unit | Transport:%d | Kawal:%d (menyeberangkan...)",
            #plotUnits, S.landTransportCount, S.landEscortCount), C.warn)
        return
    end

    -- Hitung pusat massa (centroid) pasukan darat kita di Mainland
    local sumX, sumY, sumZ = 0, 0, 0
    for _, u in ipairs(active100) do
        sumX = sumX + u.pos.X
        sumY = sumY + u.pos.Y
        sumZ = sumZ + u.pos.Z
    end
    local centroidPos = Vector3.new(sumX / #active100, sumY / #active100, sumZ / #active100)

    -- Bangun klaster musuh darat (radius 220 studs) secara deterministik
    local clusters = {}
    local clusterRad = D.LAND_GROUND_CLUSTER_RADIUS or 220
    local combatRad = D.LAND_GROUND_COMBAT_RADIUS or 280
    for _, e in ipairs(hostiles) do
        local placed = false
        for _, cl in ipairs(clusters) do
            local d = (Vector3.new(e.pos.X - cl.center.X, 0, e.pos.Z - cl.center.Z)).Magnitude
            if d <= clusterRad then
                cl.sumX = cl.sumX + e.pos.X
                cl.sumY = cl.sumY + e.pos.Y
                cl.sumZ = cl.sumZ + e.pos.Z
                cl.count = cl.count + 1
                cl.center = Vector3.new(cl.sumX / cl.count, cl.sumY / cl.count, cl.sumZ / cl.count)
                placed = true
                break
            end
        end
        if not placed then
            table.insert(clusters, {
                sumX = e.pos.X, sumY = e.pos.Y, sumZ = e.pos.Z,
                center = e.pos, count = 1,
                hasTakingFire = false, minDistToFriendly = math.huge,
                distToCentroid = 0, score = 0,
            })
        end
    end

    for _, cl in ipairs(clusters) do
        cl.distToCentroid = (Vector3.new(cl.center.X - centroidPos.X, 0, cl.center.Z - centroidPos.Z)).Magnitude
        for _, u in ipairs(active100) do
            local d = (Vector3.new(u.pos.X - cl.center.X, 0, u.pos.Z - cl.center.Z)).Magnitude
            if d < cl.minDistToFriendly then cl.minDistToFriendly = d end
            if u.takingFire and d <= (combatRad + 140) then
                cl.hasTakingFire = true
            end
        end
        cl.score = (cl.hasTakingFire and 10000 or 0) + cl.count * 120 - cl.distToCentroid * 0.45
    end

    -- Evaluasi 4 Tingkat Prioritas Deterministik
    local candPrio, candKey, candName, candPos, candSite = 99, nil, "", nil, nil

    -- PRIORITAS 1: Baku Hantam Aktif (HP turun / kontak musuh <= 280 studs)
    local bestCombatCl = nil
    for _, cl in ipairs(clusters) do
        if cl.hasTakingFire or cl.minDistToFriendly <= combatRad then
            if not bestCombatCl or cl.score > bestCombatCl.score then
                bestCombatCl = cl
            end
        end
    end
    if bestCombatCl then
        candPrio = 1
        candKey = string.format("COMBAT:%d:%d", math.floor(bestCombatCl.center.X / 150), math.floor(bestCombatCl.center.Z / 150))
        candName = string.format("BAKU HANTAM (%d musuh)", bestCombatCl.count)
        candPos = bestCombatCl.center
    end

    -- PRIORITAS 2: Titik Mainland Dikuasai Musuh / Contested (pilih 1 terdekat centroid)
    if candPrio > 2 then
        local bestEnemySite, bestScore = nil, math.huge
        for _, s in ipairs(sites) do
            if s.pos then
                local isEnemyOwned = (s.ownerId > 0 and not s.isMine and not allied[s.ownerId])
                if s.isContested or isEnemyOwned then
                    local d = (Vector3.new(s.pos.X - centroidPos.X, 0, s.pos.Z - centroidPos.Z)).Magnitude
                    local sc = d - (s.isContested and 350 or 0)
                    if sc < bestScore then
                        bestScore = sc; bestEnemySite = s
                    end
                end
            end
        end
        if bestEnemySite then
            candPrio = 2
            candKey = "SITE:" .. bestEnemySite.id
            candName = (bestEnemySite.isContested and "[CONTESTED] " or "[MUSUH] ") .. bestEnemySite.name
            candPos = bestEnemySite.pos
            candSite = bestEnemySite
        end
    end

    -- PRIORITAS 3: Musuh Darat Liar di Mainland (klaster terdekat centroid)
    if candPrio > 3 and #clusters > 0 then
        local bestCl, bestD = nil, math.huge
        for _, cl in ipairs(clusters) do
            if cl.distToCentroid < bestD then
                bestD = cl.distToCentroid; bestCl = cl
            end
        end
        if bestCl then
            candPrio = 3
            candKey = string.format("ROAM:%d:%d", math.floor(bestCl.center.X / 180), math.floor(bestCl.center.Z / 180))
            candName = string.format("Musuh Darat (%d unit)", bestCl.count)
            candPos = bestCl.center
        end
    end

    -- Cek Target Lock (Hysteresis 15 detik agar anti ping-pong!)
    local keepLocked = false
    if S.landGroundTargetKey and S.landGroundTargetPrio <= 3 and now < (S.landGroundLockUntil or 0) then
        if candPrio >= S.landGroundTargetPrio then
            if string.sub(S.landGroundTargetKey, 1, 5) == "SITE:" then
                local sid = string.sub(S.landGroundTargetKey, 6)
                local ls = byId[sid]
                if ls and ls.pos and (ls.isContested or (ls.ownerId > 0 and not ls.isMine and not allied[ls.ownerId])) then
                    keepLocked = true
                    candPrio = 2
                    candKey = S.landGroundTargetKey
                    candName = (ls.isContested and "[CONTESTED] " or "[MUSUH] ") .. ls.name
                    candPos = ls.pos
                    candSite = ls
                end
            elseif S.landGroundTargetPos then
                -- Cek apakah masih ada musuh di sekitar titik kunci lama
                local nearestStill, bestStillD = nil, math.huge
                for _, cl in ipairs(clusters) do
                    local d = (Vector3.new(cl.center.X - S.landGroundTargetPos.X, 0, cl.center.Z - S.landGroundTargetPos.Z)).Magnitude
                    if d <= 360 and d < bestStillD then
                        bestStillD = d; nearestStill = cl
                    end
                end
                if nearestStill then
                    keepLocked = true
                    candPrio = S.landGroundTargetPrio
                    candKey = S.landGroundTargetKey
                    candName = string.format("%s (%d musuh)", candPrio == 1 and "BAKU HANTAM" or "Musuh Darat", nearestStill.count)
                    candPos = nearestStill.center
                end
            end
        end
    end

    -- EKSEKUSI PRIORITAS 1 / 2 / 3 -> GABUNG 1 TITIK TERPUSAT!
    if candPrio <= 3 and candPos then
        if not keepLocked and candKey ~= S.landGroundTargetKey then
            S.landGroundTargetKey = candKey
            S.landGroundTargetPrio = candPrio
            S.landGroundTargetName = candName
            S.landGroundTargetPos = candPos
            S.landGroundLockUntil = now + (D.LAND_GROUND_LOCK_SEC or 15)
            S.landGroundRallySince = now
            S.landGroundRallyPos = F.computeSafeStagingPoint(candPos, centroidPos, sites)
            if LocalPlayer.RequestStreamAroundAsync then
                task.spawn(function() pcall(function() LocalPlayer:RequestStreamAroundAsync(candPos, 0.8) end) end)
            end
        else
            S.landGroundTargetName = candName
            S.landGroundTargetPos = candPos
            S.landGroundTargetPrio = candPrio
            if not S.landGroundRallyPos then
                S.landGroundRallyPos = F.computeSafeStagingPoint(candPos, centroidPos, sites)
            end
        end

        -- Tandai semua unit dalam active100 agar sub-tab Helipad tidak menarik balik squad saat baku hantam/rally!
        table.clear(S.landGroundControlledSet)
        for _, u in ipairs(active100) do
            S.landGroundControlledSet[u.model] = true
        end

        local rallyPt = S.landGroundRallyPos or candPos
        local gathered, sumDisp = 0, 0
        for _, u in ipairs(active100) do
            local dR = (Vector3.new(u.pos.X - rallyPt.X, 0, u.pos.Z - rallyPt.Z)).Magnitude
            local dT = (Vector3.new(u.pos.X - candPos.X, 0, u.pos.Z - candPos.Z)).Magnitude
            local dC = (Vector3.new(u.pos.X - centroidPos.X, 0, u.pos.Z - centroidPos.Z)).Magnitude
            sumDisp = sumDisp + dC
            if dR <= 165 or dT <= 250 then
                gathered = gathered + 1
            end
        end
        local gatheredRatio = gathered / math.max(#active100, 1)
        local avgDisp = sumDisp / math.max(#active100, 1)
        S.landGroundRallyPct = math.floor(gatheredRatio * 100 + 0.5)

        local phase
        local moveAnchor
        if candPrio == 1 then
            phase = "COMBAT"
            moveAnchor = candPos
        elseif gatheredRatio < 0.70 and (now - (S.landGroundRallySince or now)) < (D.LAND_GROUND_RALLY_TIMEOUT or 14) and avgDisp > 260 then
            phase = "RALLY"
            moveAnchor = rallyPt
        else
            phase = "ASSAULT"
            moveAnchor = candPos
        end
        S.landGroundPhase = phase

        local ordersToSend = {}
        local nU = #active100
        local swept = 0
        for idx, u in ipairs(active100) do
            -- Deteksi stall per unit
            local lp = S.landGroundUnitLastPos[u.model]
            local isStalled = false
            if not lp then
                S.landGroundUnitLastPos[u.model] = {pos = u.pos, at = now}
            elseif (now - lp.at) >= 6.0 then
                isStalled = ((Vector3.new(u.pos.X - lp.pos.X, 0, u.pos.Z - lp.pos.Z)).Magnitude < 4.5)
                S.landGroundUnitLastPos[u.model] = {pos = u.pos, at = now}
            end

            -- Jika fase ASSAULT di titik site musuh & unit sudah masuk radius site & musuh dekat habis -> sapu bunderan!
            local enemyNearUnit = false
            for _, e in ipairs(hostiles) do
                if (Vector3.new(e.pos.X - u.pos.X, 0, e.pos.Z - u.pos.Z)).Magnitude <= 190 then
                    enemyNearUnit = true
                    break
                end
            end

            local uOrd = S.landGroundUnitOrderAt[u.model]
            local ordTag = phase .. ":" .. candKey
            if phase == "ASSAULT" and candSite and not enemyNearUnit then
                local dSite = (Vector3.new(u.pos.X - candSite.pos.X, 0, u.pos.Z - candSite.pos.Z)).Magnitude
                if dSite <= (candSite.radius + 95) then
                    local forceAdv = (uOrd and (now - uOrd.at) >= 11.0) or isStalled
                    local swPt, swStep = F.getNextRingSweepPoint(u.model, u.pos, candSite.pos, candSite.radius, idx, forceAdv)
                    local swTag = "SWEEP:" .. candSite.id .. ":" .. tostring(swStep)
                    if (not uOrd) or (uOrd.key ~= swTag) or ((now - uOrd.at) >= 9.0) or isStalled then
                        table.insert(ordersToSend, {unit = u.model, position = swPt})
                        S.landGroundUnitOrderAt[u.model] = {at = now, key = swTag, pos = swPt}
                        swept = swept + 1
                    end
                else
                    local spreadR = (phase == "RALLY") and 22 or 16
                    local ang = (idx / math.max(nU, 1)) * math.pi * 2
                    local ring = (idx % 3 == 0) and 1.35 or ((idx % 3 == 1) and 0.9 or 0.5)
                    local tx = moveAnchor.X + math.cos(ang) * (spreadR * ring)
                    local tz = moveAnchor.Z + math.sin(ang) * (spreadR * ring)
                    local tPos = Vector3.new(tx, F.getGroundYAt(tx, tz, moveAnchor.Y), tz)
                    local dGoal = (Vector3.new(u.pos.X - tPos.X, 0, u.pos.Z - tPos.Z)).Magnitude
                    if (not uOrd) or (uOrd.key ~= ordTag) or ((now - uOrd.at) >= 8.0 and dGoal > 38) or (isStalled and dGoal > 30) then
                        table.insert(ordersToSend, {unit = u.model, position = tPos})
                        S.landGroundUnitOrderAt[u.model] = {at = now, key = ordTag, pos = tPos}
                    end
                end
            else
                local spreadR = (phase == "RALLY") and 24 or 16
                local ang = (idx / math.max(nU, 1)) * math.pi * 2
                local ring = (idx % 3 == 0) and 1.35 or ((idx % 3 == 1) and 0.9 or 0.5)
                local tx = moveAnchor.X + math.cos(ang) * (spreadR * ring)
                local tz = moveAnchor.Z + math.sin(ang) * (spreadR * ring)
                local tPos = Vector3.new(tx, F.getGroundYAt(tx, tz, moveAnchor.Y), tz)
                local dGoal = (Vector3.new(u.pos.X - tPos.X, 0, u.pos.Z - tPos.Z)).Magnitude
                if (not uOrd) or (uOrd.key ~= ordTag) or ((now - uOrd.at) >= 8.0 and dGoal > 38) or (isStalled and dGoal > 30) then
                    table.insert(ordersToSend, {unit = u.model, position = tPos})
                    S.landGroundUnitOrderAt[u.model] = {at = now, key = ordTag, pos = tPos}
                end
            end
        end

        if #ordersToSend > 0 then
            F.sendGroundOrdersBatch(ordersToSend, "AttackMove")
        end

        local phaseTxt = (phase == "COMBAT") and "DARURAT BAKU HANTAM -> GABUNG 1 TITIK"
            or ((phase == "RALLY") and string.format("RALLY KUMPUL (%d%%) -> %s", S.landGroundRallyPct, candName)
            or ("SERBU SERENTAK 1 TITIK -> " .. candName))
        F.setLandGroundStatus(string.format("%s | %d/100 unit | Musuh:%d | Transport:%d Kawal:%d",
            phaseTxt, #active100, #hostiles, S.landTransportCount, S.landEscortCount),
            (phase == "COMBAT") and C.bad or ((phase == "RALLY") and C.warn or C.accent))
        return
    end

    -- PRIORITAS 4: KONDISI AMAN -> CAPTURE UNCAPTURED & PATROLI NON-STOP 24/7!
    S.landGroundTargetKey = nil
    S.landGroundTargetPrio = 4
    S.landGroundLockUntil = 0
    S.landGroundRallyPos = nil
    S.landGroundRallyPct = 100
    table.clear(S.landGroundControlledSet)

    local uncaptured = {}
    for _, s in ipairs(sites) do
        if s.pos and not s.isMine then
            table.insert(uncaptured, s)
        end
    end

    if #uncaptured > 0 then
        S.landGroundPhase = "CAPTURE"
        S.landGroundTargetName = string.format("Capture %d titik Uncaptured", #uncaptured)
        local ordersToSend = {}
        for idx, u in ipairs(active100) do
            local tgtSite = uncaptured[((idx - 1) % #uncaptured) + 1]
            local dSite = (Vector3.new(u.pos.X - tgtSite.pos.X, 0, u.pos.Z - tgtSite.pos.Z)).Magnitude
            local lp = S.landGroundUnitLastPos[u.model]
            local isStalled = false
            if not lp then
                S.landGroundUnitLastPos[u.model] = {pos = u.pos, at = now}
            elseif (now - lp.at) >= 6.0 then
                isStalled = ((Vector3.new(u.pos.X - lp.pos.X, 0, u.pos.Z - lp.pos.Z)).Magnitude < 4.5)
                S.landGroundUnitLastPos[u.model] = {pos = u.pos, at = now}
            end
            local uOrd = S.landGroundUnitOrderAt[u.model]
            if dSite <= (tgtSite.radius + 95) then
                local forceAdv = (uOrd and (now - uOrd.at) >= 11.0) or isStalled
                local swPt, swStep = F.getNextRingSweepPoint(u.model, u.pos, tgtSite.pos, tgtSite.radius, idx, forceAdv)
                local swKey = "CAPSWEEP:" .. tgtSite.id .. ":" .. tostring(swStep)
                if (not uOrd) or (uOrd.key ~= swKey) or ((now - uOrd.at) >= 9.0) or isStalled then
                    table.insert(ordersToSend, {unit = u.model, position = swPt})
                    S.landGroundUnitOrderAt[u.model] = {at = now, key = swKey, pos = swPt}
                end
            else
                local mvKey = "CAPMOVE:" .. tgtSite.id
                if (not uOrd) or (uOrd.key ~= mvKey) or (now - uOrd.at) >= 12 or isStalled then
                    local ang = idx * 0.85
                    local tx = tgtSite.pos.X + math.cos(ang) * math.min(tgtSite.radius * 0.55, 22)
                    local tz = tgtSite.pos.Z + math.sin(ang) * math.min(tgtSite.radius * 0.55, 22)
                    local tPos = Vector3.new(tx, F.getGroundYAt(tx, tz, tgtSite.pos.Y), tz)
                    table.insert(ordersToSend, {unit = u.model, position = tPos})
                    S.landGroundUnitOrderAt[u.model] = {at = now, key = mvKey, pos = tPos}
                end
            end
        end
        if #ordersToSend > 0 then
            F.sendGroundOrdersBatch(ordersToSend, "AttackMove")
        end
        F.setLandGroundStatus(string.format("Patroli Capture Non-Stop: %d/100 unit sebar ke %d titik Uncaptured | Transport:%d Kawal:%d",
            #active100, #uncaptured, S.landTransportCount, S.landEscortCount), C.good)
    else
        -- SEMUA TITIK SUDAH 100% MILIK KITA -> JALAN TERUS TANPA HENTI PATROLI KELILING MAINLAND!
        S.landGroundPhase = "PATROL"
        local patrolPts = {}
        for _, s in ipairs(sites) do
            if s.pos then table.insert(patrolPts, {name = s.name, pos = s.pos}) end
        end
        if #patrolPts == 0 then
            local wps = F.getMainlandPatrolWaypoints()
            for k, wp in ipairs(wps) do table.insert(patrolPts, {name = "Patrol #" .. k, pos = wp}) end
        end
        if #patrolPts > 0 then
            if (now - (S.landGroundPatrolTickAt or 0)) >= 24 then
                S.landGroundPatrolTickAt = now
                S.landGroundPatrolIdx = (S.landGroundPatrolIdx % #patrolPts) + 1
            end
            local numGroups = math.min(4, #patrolPts)
            S.landGroundTargetName = string.format("Patroli Non-Stop (%d grup)", numGroups)
            local ordersToSend = {}
            for idx, u in ipairs(active100) do
                local grp = (idx - 1) % numGroups
                local ptIdx = ((S.landGroundPatrolIdx - 1 + grp * math.max(1, math.floor(#patrolPts / numGroups))) % #patrolPts) + 1
                local pt = patrolPts[ptIdx]
                local pKey = "PATROL:" .. tostring(ptIdx)
                local uOrd = S.landGroundUnitOrderAt[u.model]
                local lp = S.landGroundUnitLastPos[u.model]
                local isStalled = false
                if not lp then
                    S.landGroundUnitLastPos[u.model] = {pos = u.pos, at = now}
                elseif (now - lp.at) >= 7.0 then
                    isStalled = ((Vector3.new(u.pos.X - lp.pos.X, 0, u.pos.Z - lp.pos.Z)).Magnitude < 4.5)
                    S.landGroundUnitLastPos[u.model] = {pos = u.pos, at = now}
                end
                local dPt = (Vector3.new(u.pos.X - pt.pos.X, 0, u.pos.Z - pt.pos.Z)).Magnitude
                if (not uOrd) or (uOrd.key ~= pKey) or (isStalled and dPt > 55) or ((now - uOrd.at) >= 20 and dPt > 65) then
                    local ang = idx * 0.7
                    local tx = pt.pos.X + math.cos(ang) * 24
                    local tz = pt.pos.Z + math.sin(ang) * 24
                    local tPos = Vector3.new(tx, F.getGroundYAt(tx, tz, pt.pos.Y), tz)
                    table.insert(ordersToSend, {unit = u.model, position = tPos})
                    S.landGroundUnitOrderAt[u.model] = {at = now, key = pKey, pos = tPos}
                end
            end
            if #ordersToSend > 0 then
                F.sendGroundOrdersBatch(ordersToSend, "AttackMove")
            end
        end
        F.setLandGroundStatus(string.format("Mainland 100%% Dikuasai! %d/100 unit PATROLI NON-STOP (siaga serbu musuh) | Kawal:%d",
            #active100, S.landEscortCount), C.good)
    end
end

-- ============================================================
-- AIR DEFENSE / INTERCEPTORS (IRON DOME, PATRIOT, ARROW 3, MOBILE SAM)
-- ============================================================
function F.scanAirDefense()
    local groups, allUnits = {}, {}
    local totalUnits, totalAmmo, totalMag, emptyCount, lowCount, reloadingCount, disabledCount = 0, 0, 0, 0, 0, 0, 0
    local uid = LocalPlayer.UserId
    local nowSrv = Workspace:GetServerTimeNow()

    local function inspectModel(m, isMobile)
        if not m or not m:IsA("Model") then return end
        if m:GetAttribute("Destroyed") == true or m:GetAttribute("UnderConstruction") == true then return end
        if m:GetAttribute("Faction") == "Hostile" then return end

        local isBattery = (m:GetAttribute("PatriotMagazine") ~= nil or m:GetAttribute("PatriotEnabled") ~= nil)
        if not isBattery and isMobile and R.VehicleKinds and R.VehicleKinds.Find and R.VehicleKinds.HasAirDefence then
            local okF, spec = pcall(R.VehicleKinds.Find, m:GetAttribute("VehicleKind"))
            if okF and spec then
                local okH, hasAd = pcall(R.VehicleKinds.HasAirDefence, spec)
                if okH and hasAd then isBattery = true end
            end
        end
        if not isBattery then return end

        local tpl = isMobile
            and ("MOBILE:" .. tostring(m:GetAttribute("VehicleKind") or m.Name))
            or tostring(m:GetAttribute("RoadTemplateName") or m:GetAttribute("PatriotType") or m.Name)

        local dispName
        if isMobile then
            local vk = m:GetAttribute("VehicleKind")
            local okF, spec = (R.VehicleKinds and R.VehicleKinds.Find) and pcall(R.VehicleKinds.Find, vk) or false, nil
            dispName = (okF and type(spec) == "table" and ((spec.production and spec.production.displayName) or (spec.testPanel and spec.testPanel.label)))
                or tostring(vk or m.Name)
            dispName = dispName .. " [Mobile]"
        else
            local it = F.getItemInfo(tpl)
            dispName = (it and it.displayName)
                or (tpl == "Iron Dome" and "Iron Dome")
                or (tpl == "Arrow3" and "Arrow 3")
                or tpl
        end

        local mag = tonumber(m:GetAttribute("PatriotMagazine")) or 0
        local ammo = tonumber(m:GetAttribute("PatriotAmmo")) or 0
        local enabled = (m:GetAttribute("PatriotEnabled") ~= false) and (m:GetAttribute("AirDefenceOff") ~= true)
        local readyAt = tonumber(m:GetAttribute("PatriotReadyAt")) or 0
        local isReloading = (readyAt > nowSrv) or (m:GetAttribute("PatriotResupplying") == true)
        local isEmpty = (mag > 0 and ammo <= 0 and not isReloading)
        local isLow = (mag > 0 and ammo < mag and not isReloading)

        local entry = {
            model = m, key = tpl, name = dispName, isMobile = isMobile,
            ammo = ammo, mag = mag, enabled = enabled, isReloading = isReloading,
            isEmpty = isEmpty, isLow = isLow,
        }
        table.insert(allUnits, entry)

        local g = groups[tpl]
        if not g then
            g = {
                key = tpl, name = dispName, isMobile = isMobile,
                total = 0, ammoSum = 0, magSum = 0, empty = 0, low = 0, reloading = 0,
                enabledCount = 0, disabledCount = 0, units = {}, sampleFocus = nil,
            }
            groups[tpl] = g
        end
        g.total = g.total + 1
        g.ammoSum = g.ammoSum + ammo
        g.magSum = g.magSum + mag
        table.insert(g.units, entry)

        totalUnits = totalUnits + 1
        totalAmmo = totalAmmo + ammo
        totalMag = totalMag + mag

        if not enabled then
            g.disabledCount = g.disabledCount + 1
            disabledCount = disabledCount + 1
            if not g.sampleFocus then g.sampleFocus = m end
        else
            g.enabledCount = g.enabledCount + 1
        end
        if isReloading then
            g.reloading = g.reloading + 1
            reloadingCount = reloadingCount + 1
        elseif isEmpty then
            g.empty = g.empty + 1
            emptyCount = emptyCount + 1
            g.sampleFocus = m
        elseif isLow then
            g.low = g.low + 1
            lowCount = lowCount + 1
            if not g.sampleFocus then g.sampleFocus = m end
        end
        if not g.sampleFocus then g.sampleFocus = m end
    end

    local pr = Workspace:FindFirstChild("PlacedRoads")
    if pr then
        for _, m in ipairs(pr:GetChildren()) do
            if m:IsA("Model") and m:GetAttribute("PlacementOwnerUserId") == uid then
                inspectModel(m, false)
            end
        end
    end
    local mt = Workspace:FindFirstChild("MilitaryTrucks")
    if mt then
        for _, m in ipairs(mt:GetChildren()) do
            if m:IsA("Model") and m:GetAttribute("OwnerUserId") == uid then
                inspectModel(m, true)
            end
        end
    end

    return groups, allUnits, totalUnits, totalAmmo, totalMag, emptyCount, lowCount, reloadingCount, disabledCount
end

function F.reloadAllInterceptors(isAuto)
    if not R.PatriotReloadAll then
        if not isAuto then F.setAdStatus("PatriotRemotes.ReloadAllBatteries tidak ditemukan!", C.bad) end
        return
    end
    R.PatriotReloadAll:FireServer()
    S.adAutoCooldownUntil = os.clock() + 5
    if not isAuto then
        F.setAdStatus("Mengirim Reload ALL Interceptors ke server...", C.accent)
    end
end

function F.setAirDefenseEnabled(onlyKey, targetEnable)
    if S.adBusy then F.setAdStatus("Masih memproses toggle baterai lain, tunggu / klik Batal.", C.warn); return end
    local groups, allUnits = F.scanAirDefense()
    local src = onlyKey and ((groups[onlyKey] and groups[onlyKey].units) or {}) or allUnits

    local statToToggle, mobToSwitch = {}, {}
    for _, u in ipairs(src) do
        if u.model and u.model.Parent and u.enabled ~= targetEnable then
            if u.isMobile then
                table.insert(mobToSwitch, u.model)
            else
                table.insert(statToToggle, u.model)
            end
        end
    end

    if #statToToggle == 0 and #mobToSwitch == 0 then
        F.setAdStatus(targetEnable and "Semua baterai sudah AKTIF!" or "Semua baterai sudah MATI!", C.good)
        return
    end

    S.adBusy, S.adCancelReq = true, false
    UI.adCancelBtn.Visible = true
    local tag = targetEnable and "Enable" or "Disable"
    F.setAdStatus(string.format("%s %d baterai AD...", tag, #statToToggle + #mobToSwitch), targetEnable and C.good or C.bad)

    task.spawn(function()
        local ok, err = pcall(function()
            local done = 0
            if #mobToSwitch > 0 and R.VehicleAdSwitch then
                R.VehicleAdSwitch:FireServer(mobToSwitch, targetEnable)
                done = done + #mobToSwitch
            end
            if #statToToggle > 0 and R.PatriotToggle then
                for _, m in ipairs(statToToggle) do
                    if not S.alive or S.adCancelReq then break end
                    if m and m.Parent then
                        local curEn = (m:GetAttribute("PatriotEnabled") ~= false) and (m:GetAttribute("AirDefenceOff") ~= true)
                        if curEn ~= targetEnable then
                            R.PatriotToggle:FireServer(m)
                            done = done + 1
                            F.setAdStatus(string.format("%s AD: %d / %d...", tag, done, #statToToggle + #mobToSwitch), C.accent)
                            task.wait(0.06)
                        end
                    end
                end
            end
            F.setAdStatus(S.adCancelReq
                and ("Dibatalkan (" .. done .. " baterai diubah)")
                or string.format("SELESAI! %d baterai berhasil di-%s.", done, string.lower(tag)), C.good)
        end)
        S.adBusy = false
        UI.adCancelBtn.Visible = false
        if not ok then F.setAdStatus("ADErr: " .. tostring(err), C.bad) end
        if S.alive then F.safeRender() end
    end)
end

-- ============================================================
-- BATCH RUNNERS: SHOP, PORTS, COMBAT, FACTORIES, DUMP
-- ============================================================
function F.runShopBatch(label, fn)
    if not R.ShopUpgradeAll then F.setShopStatus("ShopUpgradeRemotes.UpgradeAll tidak ditemukan!", C.bad); return end
    if S.shopBusy then F.setShopStatus("Masih jalanin upgrade toko lain, tunggu atau klik Batal.", C.warn); return end
    S.shopBusy, S.shopCancelReq = true, false
    UI.shopCancelBtn.Visible = true
    F.setShopStatus(label .. "...", C.accent)
    task.spawn(function()
        local ok, err = pcall(fn)
        S.shopBusy = false
        UI.shopCancelBtn.Visible = false
        if not ok then F.setShopStatus("Error: " .. tostring(err), C.bad) end
        if S.alive then F.safeRender() end
    end)
end

function F.doShopUpgradeOneStep(targetTemplates, tag)
    F.runShopBatch("Upgrade +1 " .. tag, function()
        local _, shopUpgGroups = F.scanCity()
        local done = 0
        for _, tpl in ipairs(targetTemplates) do
            if not S.alive or S.shopCancelReq then break end
            local sg = shopUpgGroups[tpl]
            if sg and sg.unmaxedCount > 0 and sg.sampleUnmaxed and sg.sampleUnmaxed.Parent then
                R.ShopUpgradeAll:FireServer(sg.sampleUnmaxed)
                done = done + 1
                F.setShopStatus(string.format("Upgrade +1 %s: %d/%d tipe...", tag, done, #targetTemplates), C.accent)
                task.wait(0.42)
            end
        end
        F.setShopStatus(S.shopCancelReq and ("Dibatalkan (" .. done .. " tipe)") or ("Selesai upgrade +1 (" .. done .. " tipe)!"), C.good)
    end)
end

function F.doShopUpgradeToMax(targetTemplates, tag)
    F.runShopBatch("Max Lv10 " .. tag, function()
        local totalCalls = 0
        for _, tpl in ipairs(targetTemplates) do
            if not S.alive or S.shopCancelReq then break end
            local stuckCount = 0
            for step = 1, D.MAX_SHOP_LV do
                if not S.alive or S.shopCancelReq then break end
                local _, shopUpgGroups = F.scanCity()
                local sg = shopUpgGroups[tpl]
                if not sg or sg.unmaxedCount == 0 or not sg.sampleUnmaxed or not sg.sampleUnmaxed.Parent then break end
                local beforeSum = sg.lvSum
                R.ShopUpgradeAll:FireServer(sg.sampleUnmaxed)
                totalCalls = totalCalls + 1
                F.setShopStatus(string.format("Max %s: %s (sisa %d belum Lv%d, step %d)...",
                    tag, sg.name, sg.unmaxedCount, D.MAX_SHOP_LV, step), C.purple)
                task.wait(0.48)
                local _, afterGroups = F.scanCity()
                local ag = afterGroups[tpl]
                if ag and ag.lvSum <= beforeSum then
                    stuckCount = stuckCount + 1
                    if stuckCount >= 2 then
                        F.setShopStatus("Berhenti di " .. sg.name .. " (uang kurang / cooldown).", C.warn)
                        break
                    end
                else
                    stuckCount = 0
                end
            end
        end
        F.setShopStatus(S.shopCancelReq and ("Dibatalkan (" .. totalCalls .. "x)") or ("Selesai Max Lv" .. D.MAX_SHOP_LV .. " (" .. totalCalls .. "x)!"), C.good)
    end)
end

function F.findPortById(ports, id)
    for _, p in ipairs(ports) do if p.id == id then return p end end
    return nil
end

function F.runPortBatch(label, fn)
    if not R.TradeUpgrade then F.setPortStatus("TradeRemotes.Upgrade tidak ditemukan!", C.bad); return end
    if S.portBusy then F.setPortStatus("Masih jalanin upgrade port lain, tunggu atau klik Batal.", C.warn); return end
    S.portBusy, S.portCancelReq = true, false
    UI.portCancelBtn.Visible = true
    F.setPortStatus(label .. "...", C.accent)
    task.spawn(function()
        local ok, err = pcall(fn)
        S.portBusy = false
        UI.portCancelBtn.Visible = false
        if not ok then F.setPortStatus("Error: " .. tostring(err), C.bad) end
        if S.alive then F.safeRender() end
    end)
end

function F.doPortUpgradeOneStep(portIds, tag)
    F.runPortBatch("Upgrade +1 " .. tag, function()
        local done = 0
        for _, pid in ipairs(portIds) do
            if not S.alive or S.portCancelReq then break end
            local ports = F.scanPorts()
            local p = F.findPortById(ports, pid)
            if p and p.canUpg then
                R.TradeUpgrade:FireServer(pid)
                done = done + 1
                F.setPortStatus(string.format("Upgrade +1 %s: %d/%d port...", tag, done, #portIds), C.accent)
                task.wait(0.55)
            end
        end
        F.setPortStatus(S.portCancelReq and ("Dibatalkan (" .. done .. " port)") or ("Selesai upgrade +1 (" .. done .. " port)!"), C.good)
    end)
end

function F.doPortUpgradeToMax(portIds, tag)
    F.runPortBatch("Max Lv" .. D.MAX_PORT_LV .. " " .. tag, function()
        local totalDone = 0
        for _, pid in ipairs(portIds) do
            if not S.alive or S.portCancelReq then break end
            local stuck = 0
            for _ = 1, D.MAX_PORT_LV do
                if not S.alive or S.portCancelReq then break end
                local ports = F.scanPorts()
                local p = F.findPortById(ports, pid)
                if not p or not p.canUpg then break end
                local beforeLv = p.level
                R.TradeUpgrade:FireServer(pid)
                F.setPortStatus(string.format("Max %s: %s (Lv%d -> Lv%d)...", tag, p.name, beforeLv, beforeLv + 1), C.purple)
                task.wait(0.65)
                local afterPorts = F.scanPorts()
                local ap = F.findPortById(afterPorts, pid)
                if ap and ap.level > beforeLv then
                    totalDone = totalDone + 1
                    stuck = 0
                else
                    stuck = stuck + 1
                    if stuck >= 2 then
                        F.setPortStatus("Berhenti di " .. p.name .. " Lv" .. beforeLv .. " (uang / Rare Metals kurang).", C.warn)
                        break
                    end
                end
            end
        end
        if not S.portCancelReq and totalDone > 0 then
            F.setPortStatus("Selesai Max Port (" .. totalDone .. " level naik)!", C.good)
        end
    end)
end

function F.fireCombatVolley(onlyTemplate, isAuto)
    if not R.LaunchMissileVolley and not R.LaunchHimars then
        F.setCmbStatus("MissileRemotes tidak ditemukan!", C.bad)
        return
    end
    if S.cmbBusy then
        if not isAuto then F.setCmbStatus("Sedang meluncurkan volley lain, tunggu atau klik Batal.", C.warn) end
        return
    end
    local enemies = F.getWarEnemies()
    if #enemies == 0 then
        local warMode = tostring(Workspace:GetAttribute("WarMode") or "nil")
        local warLbl = tostring(LocalPlayer:GetAttribute("WarRoomLabel") or "PEACE")
        if R.WarAction then pcall(function() R.WarAction:FireServer("requestState") end) end
        if not isAuto then
            pcall(F.dumpCombatDebug)
            F.setCmbStatus(string.format("TERKUNCI: Mode=%s | Room=%s | IDs='%s' (Debug tersimpan!)",
                warMode, warLbl, tostring(LocalPlayer:GetAttribute("WarEnemyUserIds") or "")), C.warn)
        end
        return
    end

    local targetEnemies = enemies
    if S.cmbTargetEnemyId ~= 0 then
        local filtered = {}
        for _, e in ipairs(enemies) do
            if e.userId == S.cmbTargetEnemyId then table.insert(filtered, e); break end
        end
        if #filtered > 0 then targetEnemies = filtered else S.cmbTargetEnemyId = 0 end
    end

    local groups, readyList = F.scanCombatLaunchers()
    local launchersToFire = onlyTemplate and ((groups[onlyTemplate] and groups[onlyTemplate].readyModels) or {}) or readyList
    if #launchersToFire == 0 then
        if not isAuto then F.setCmbStatus("Tidak ada launcher/roket siap tembak (reload / habis stok / filter).", C.warn) end
        return
    end

    local neededShots = 0
    for _, l in ipairs(launchersToFire) do neededShots = neededShots + (l.shots or 1) end

    S.cmbBusy, S.cmbCancelReq = true, false
    UI.cmbCancelBtn.Visible = true
    F.setCmbStatus("Menyiapkan target berbeda untuk " .. neededShots .. " rudal...", C.accent)

    task.spawn(function()
        local ok, err = pcall(function()
            local fireStartAt = os.clock()
            local _, preCount = F.collectEnemyTargets(targetEnemies, S.cmbPriorityMode, S.cmbSpreadStuds, 1)
            -- Selalu stream plot musuh (tengah + 4 kuadran) agar 100% Gudang Militer, Pabrik Militer, dan Industri musuh terbaca!
            F.streamEnemyPlotsForVolley(targetEnemies, preCount == 0)
            if not S.alive or S.cmbCancelReq then return end
            if #F.getWarEnemies() == 0 then F.setCmbStatus("Perang berakhir, peluncuran dibatalkan.", C.warn); return end

            local targets, streamedCount, stageStats = F.collectEnemyTargets(targetEnemies, S.cmbPriorityMode, S.cmbSpreadStuds, neededShots)
            if #targets == 0 then
                F.setCmbStatus("Plot / bangunan musuh tidak ditemukan (belum ter-stream).", C.bad)
                warn("[BNC_Combat] 0 targets found! enemies=", #targetEnemies, "plot1=", tostring(targetEnemies[1] and targetEnemies[1].plot))
                return
            end

            local fullPayload, mobileOrders, totalMissiles = F.buildVolleyPayload(launchersToFire, targets)
            if #fullPayload == 0 and #mobileOrders == 0 then
                F.setCmbStatus("Target di luar jarak tembak (out of range).", C.warn)
                warn("[BNC_Combat] 0 payloads built (out of range?). targets=", #targets, "launchers=", #launchersToFire)
                return
            end

            -- 1. Kirim Stationary Missile Launchers (chunk maksimal 80 warhead agar aman di bawah limit 100 server)
            local MAX_WARHEADS_PER_CHUNK, chunksSent = 80, 0
            if #fullPayload > 0 and R.LaunchMissileVolley then
                local chunk, chunkWarheads = {}, 0
                local function flushChunk()
                    if #chunk == 0 then return end
                    R.LaunchMissileVolley:FireServer(chunk)
                    chunksSent = chunksSent + 1
                    chunk, chunkWarheads = {}, 0
                end
                for _, item in ipairs(fullPayload) do
                    if not S.alive or S.cmbCancelReq or #F.getWarEnemies() == 0 then break end
                    local cost = item._cost or 1
                    if chunkWarheads + cost > MAX_WARHEADS_PER_CHUNK and #chunk > 0 then
                        flushChunk()
                        task.wait(0.35)
                    end
                    local cleanItem = {launcher = item.launcher, point = item.point}
                    if item.points then cleanItem.points = item.points end
                    if item.point2 then cleanItem.point2 = item.point2 end
                    table.insert(chunk, cleanItem)
                    chunkWarheads = chunkWarheads + cost
                end
                flushChunk()
            end

            -- 2. Kirim Mobile Rocket Artillery (HIMARS / LARS-2 -> LaunchHimars)
            local mobileSent = 0
            if #mobileOrders > 0 and R.LaunchHimars then
                for _, mo in ipairs(mobileOrders) do
                    if not S.alive or S.cmbCancelReq or #F.getWarEnemies() == 0 then break end
                    if mo.vehicle and mo.vehicle.Parent and #mo.points > 0 then
                        R.LaunchHimars:FireServer(mo.vehicle, mo.points)
                        mobileSent = mobileSent + 1
                        task.wait(0.08)
                    end
                end
            end

            S.cmbAutoCooldownUntil = os.clock() + 4
            local stageTag = (S.cmbPriorityMode == "staged" and stageStats and stageStats.activeStage > 0)
                and string.format(" [%s | G:%d P:%d I:%d]", stageStats.stageName, stageStats.s1, stageStats.s2, stageStats.s3)
                or (streamedCount == 0 and " [grid]" or "")
            print(string.format("[BNC_Combat] Fired: warheads=%d targets=%d (streamed=%d)%s stationaryChunks=%d mobile=%d",
                totalMissiles, #targets, streamedCount, stageTag, chunksSent, mobileSent))

            -- Tunggu sebentar agar pesan penolakan server (MissileResult) tidak tertimpa
            task.wait(0.25)
            if S.cmbLastServerReplyAt < fireStartAt then
                F.setCmbStatus(string.format("VOLLEY TERKIRIM! %d rudal%s (%d batch, %d mobile).",
                    totalMissiles, stageTag, chunksSent, mobileSent), C.good)
            end
        end)
        S.cmbBusy = false
        UI.cmbCancelBtn.Visible = false
        if not ok then
            F.setCmbStatus("CombatErr: " .. tostring(err), C.bad)
            warn("[BNC_Combat] Error:", err)
        end
        if S.alive then F.safeRender() end
    end)
end

-- ============================================================
-- HARASS MAINLAND (KHUSUS SRBMLauncher ONLY - FULL VOLLEY - NON-ALLY)
-- ============================================================
function F.scanMainlandHarassTargets()
    local allied = F.getAlliedUserMap()
    local uidSelf = LocalPlayer.UserId
    local targets = {}

    local function isNonAllyUnit(inst)
        if not inst or not inst.Parent then return false end
        if inst:GetAttribute("Destroyed") == true then return false end
        if inst:GetAttribute("Faction") == "Hostile" then return true end
        local own = inst:GetAttribute("OwnerUserId")
        if typeof(own) ~= "number" or own <= 0 or own == uidSelf then return false end
        if allied[own] then return false end
        return true
    end

    -- 1. Kendaraan darat musuh/non-ally di Mainland (posisi live via VehicleVisualState.Sample)
    local mt = Workspace:FindFirstChild("MilitaryTrucks")
    if mt then
        for _, m in ipairs(mt:GetChildren()) do
            if m:IsA("Model") and isNonAllyUnit(m) then
                local pos = F.getGroundUnitPos(m, true)
                if pos and F.isPointOnMainland(pos) then
                    local hp = F.getGroundUnitHealth(m, true)
                    if hp > 0 then
                        local vk = tostring(m:GetAttribute("VehicleKind") or m.Name)
                        local low = string.lower(vk)
                        local prio = 3
                        if string.find(low, "patriot", 1, true) or string.find(low, "sam", 1, true)
                            or string.find(low, "s350", 1, true) or string.find(low, "gepard", 1, true)
                            or string.find(low, "avenger", 1, true) or string.find(low, "shilka", 1, true)
                            or string.find(low, "himars", 1, true) or string.find(low, "smerch", 1, true)
                            or string.find(low, "pzh", 1, true) or string.find(low, "caesar", 1, true)
                            or string.find(low, "msta", 1, true) or string.find(low, "lars", 1, true)
                            or string.find(low, "grad", 1, true) or string.find(low, "thundart", 1, true)
                            or string.find(low, "jammer", 1, true) then
                            prio = 1
                        elseif string.find(low, "leopard", 1, true) or string.find(low, "leclerc", 1, true)
                            or string.find(low, "t72", 1, true) or string.find(low, "t90", 1, true)
                            or string.find(low, "m1a", 1, true) or string.find(low, "abrams", 1, true) then
                            prio = 2
                        end
                        table.insert(targets, {
                            pos = pos, prio = prio, cluster = 1, label = vk, kind = "vehicle", model = m,
                        })
                    end
                end
            end
        end
    end

    -- 2. Squad infanteri musuh/non-ally di Mainland
    local sqf = Workspace:FindFirstChild("Squads")
    if sqf then
        for _, m in ipairs(sqf:GetChildren()) do
            if m:IsA("Model") and isNonAllyUnit(m) then
                local pos = F.getGroundUnitPos(m, false)
                if pos and F.isPointOnMainland(pos) then
                    local hp = F.getGroundUnitHealth(m, false)
                    if hp > 0 then
                        table.insert(targets, {
                            pos = pos, prio = 4, cluster = 1, label = tostring(m:GetAttribute("SquadKind") or m.Name), kind = "squad", model = m,
                        })
                    end
                end
            end
        end
    end

    -- 3. Kapal permukaan musuh/non-ally di garis pantai / perairan Mainland (termasuk transport landing)
    local sf = Workspace:FindFirstChild("Ships")
    if sf then
        for _, m in ipairs(sf:GetChildren()) do
            if m:IsA("Model") and m:GetAttribute("InWellDeck") ~= true
                and m:GetAttribute("Submarine") ~= true
                and m:GetAttribute("ShipState") ~= "Sunk"
                and isNonAllyUnit(m) then
                local okP, cf = pcall(function() return m:GetPivot() end)
                local pos = (okP and cf) and cf.Position or nil
                if pos and F.isPointOnMainland(pos) then
                    local sk = tostring(m:GetAttribute("ShipKind") or m.Name)
                    table.insert(targets, {
                        pos = pos, prio = 3, cluster = 1, label = sk, kind = "ship", model = m,
                    })
                end
            end
        end
    end

    -- Hitung kepadatan gerombolan (radius 48 studs) agar splash SRBM mengutamakan target berkerumun + AD/Artileri/Tank
    local n = #targets
    for i = 1, n do
        local ti = targets[i]
        local c = 1
        for j = 1, n do
            if i ~= j then
                local dx = ti.pos.X - targets[j].pos.X
                local dz = ti.pos.Z - targets[j].pos.Z
                if (dx * dx + dz * dz) <= (48 * 48) then
                    c = c + 1
                end
            end
        end
        ti.cluster = c
    end

    table.sort(targets, function(a, b)
        local aHigh = (a.prio <= 2) and 1 or 0
        local bHigh = (b.prio <= 2) and 1 or 0
        if aHigh ~= bHigh then return aHigh > bHigh end
        if a.cluster ~= b.cluster then return a.cluster > b.cluster end
        if a.prio ~= b.prio then return a.prio < b.prio end
        return a.label < b.label
    end)

    return targets
end

function F.streamMainlandForHarass(forceAll)
    if not LocalPlayer.RequestStreamAroundAsync then return end
    local now = os.clock()
    if not forceAll and (now - (S.cmbHarassLastStreamAt or 0)) < 2.2 then return end
    S.cmbHarassLastStreamAt = now

    local sites = F.getMainlandSites()
    if #sites == 0 then return end

    -- Urutkan titik yang dikuasai musuh/non-ally lebih dulu agar langsung ketemu unit musuh di Mainland
    local allied = F.getAlliedUserMap()
    local uidSelf = LocalPlayer.UserId
    local ordered = {}
    for _, s in ipairs(sites) do
        if s.pos then
            local own = tonumber(s.ownerId) or 0
            local isEnemySite = (own > 0 and own ~= uidSelf and not allied[own])
            table.insert(ordered, {pos = s.pos, enemy = isEnemySite})
        end
    end
    table.sort(ordered, function(a, b)
        if a.enemy ~= b.enemy then return a.enemy end
        return false
    end)

    if #ordered == 0 then return end

    if forceAll then
        local maxTries = math.min(#ordered, 5)
        for i = 1, maxTries do
            if not S.alive or S.cmbCancelReq then break end
            pcall(function() LocalPlayer:RequestStreamAroundAsync(ordered[i].pos, 1.2) end)
            task.wait(0.12)
            local found = F.scanMainlandHarassTargets()
            if #found > 0 then break end
        end
    else
        local tries = math.min(#ordered, 2)
        for _ = 1, tries do
            if not S.alive then break end
            if S.cmbHarassStreamIdx > #ordered then S.cmbHarassStreamIdx = 1 end
            local pt = ordered[S.cmbHarassStreamIdx].pos
            S.cmbHarassStreamIdx = S.cmbHarassStreamIdx + 1
            pcall(function() LocalPlayer:RequestStreamAroundAsync(pt, 0.9) end)
        end
    end
end

function F.fireSrbmMainlandHarass(isAuto)
    if not R.LaunchMissileVolley then
        if not isAuto then F.setCmbStatus("MissileRemotes.LaunchMissileVolley tidak ditemukan!", C.bad) end
        return
    end
    if S.cmbBusy or S.cmbHarassBusy then
        if not isAuto then F.setCmbStatus("Sedang meluncurkan volley lain, tunggu atau klik Batal.", C.warn) end
        return
    end

    local groups = F.scanCombatLaunchers()
    local srbmGroup = groups and groups["SRBMLauncher"]
    local srbmReady = (srbmGroup and srbmGroup.readyModels) or {}
    if #srbmReady == 0 then
        if not isAuto then
            local totalOwned = srbmGroup and srbmGroup.total or 0
            F.setCmbStatus(string.format("Tidak ada SRBMLauncher siap tembak (Punya: %d | Reload/Stok SRBM kosong).", totalOwned), C.warn)
        end
        return
    end

    S.cmbHarassBusy = true
    S.cmbCancelReq = false
    if not isAuto and UI.cmbCancelBtn then UI.cmbCancelBtn.Visible = true end
    if not isAuto then
        F.setCmbStatus(string.format("Memindai musuh/non-ally di Mainland untuk %d SRBMLauncher...", #srbmReady), C.accent)
    end

    task.spawn(function()
        local ok, err = pcall(function()
            local fireStartAt = os.clock()
            local targets = F.scanMainlandHarassTargets()
            if #targets == 0 then
                F.streamMainlandForHarass(not isAuto)
                if not S.alive or S.cmbCancelReq then return end
                targets = F.scanMainlandHarassTargets()
            end
            S.cmbHarassLastCount = #targets

            if #targets == 0 then
                S.cmbHarassCooldownUntil = os.clock() + 3
                if not isAuto then
                    F.setCmbStatus("Standby: Tidak ada unit musuh/non-ally terdeteksi di Mainland.", C.warn)
                end
                return
            end

            -- Bangun Full Volley KHUSUS SRBMLauncher: sebar ke semua target non-ally di Mainland (round-robin jika roket > target)
            local fullPayload = {}
            local hitCounts = {}
            for idx, entry in ipairs(srbmReady) do
                if entry.model and entry.model.Parent and entry.tpl == "SRBMLauncher" then
                    local tIdx = ((idx - 1) % #targets) + 1
                    local tgt = targets[tIdx]
                    local hc = hitCounts[tIdx] or 0
                    hitCounts[tIdx] = hc + 1
                    -- Ambil ulang posisi live terbaru jika model masih ada
                    local pt = tgt.pos
                    if tgt.model and tgt.model.Parent then
                        if tgt.kind == "vehicle" then
                            pt = F.getGroundUnitPos(tgt.model, true) or pt
                        elseif tgt.kind == "squad" then
                            pt = F.getGroundUnitPos(tgt.model, false) or pt
                        else
                            local okP, cf = pcall(function() return tgt.model:GetPivot() end)
                            if okP and cf then pt = cf.Position end
                        end
                    end
                    -- Jika target yang sama kena >1 SRBM, beri sedikit offset melingkar 4 studs (masih dalam radius ledak SRBM)
                    if hc > 0 then
                        local ang = hc * 2.39996
                        pt = Vector3.new(pt.X + math.cos(ang) * 4, pt.Y, pt.Z + math.sin(ang) * 4)
                    end
                    table.insert(fullPayload, {launcher = entry.model, point = pt})
                end
            end

            if #fullPayload == 0 then
                S.cmbHarassCooldownUntil = os.clock() + 3
                return
            end

            local MAX_WARHEADS_PER_CHUNK, chunksSent, totalSent = 80, 0, 0
            local chunk = {}
            local function flushChunk()
                if #chunk == 0 then return end
                R.LaunchMissileVolley:FireServer(chunk)
                chunksSent = chunksSent + 1
                totalSent = totalSent + #chunk
                chunk = {}
            end

            for _, item in ipairs(fullPayload) do
                if not S.alive or S.cmbCancelReq then break end
                if #chunk >= MAX_WARHEADS_PER_CHUNK then
                    flushChunk()
                    task.wait(0.35)
                end
                table.insert(chunk, item)
            end
            flushChunk()

            S.cmbHarassCooldownUntil = os.clock() + 4
            print(string.format("[BNC_SRBM_Harass] Fired FULL VOLLEY: srbm=%d -> mainlandTargets=%d chunks=%d",
                totalSent, math.min(#targets, totalSent), chunksSent))

            task.wait(0.25)
            if S.cmbLastServerReplyAt < fireStartAt then
                F.setCmbStatus(string.format("HARASS MAINLAND SRBM! %d SRBMLauncher -> %d target non-ally (%d batch)!",
                    totalSent, math.min(#targets, totalSent), chunksSent), C.good)
            end
        end)

        S.cmbHarassBusy = false
        if UI.cmbCancelBtn and not S.cmbBusy and not S.cmbHarassDroneBusy then UI.cmbCancelBtn.Visible = false end
        if not ok then
            F.setCmbStatus("HarassErr: " .. tostring(err), C.bad)
            warn("[BNC_SRBM_Harass] Error:", err)
        end
        if S.alive then pcall(F.safeRender) end
    end)
end

function F.fireDroneMainlandHarass(isAuto)
    if not R.LaunchMissileVolley then
        if not isAuto then F.setCmbStatus("MissileRemotes.LaunchMissileVolley tidak ditemukan!", C.bad) end
        return
    end
    if S.cmbBusy or S.cmbHarassDroneBusy then
        if not isAuto then F.setCmbStatus("Sedang meluncurkan volley drone / misil lain, tunggu atau klik Batal.", C.warn) end
        return
    end

    local groups = F.scanCombatLaunchers()
    local droneReady, totalOwnedDrones, readyTypes = {}, 0, 0
    if type(groups) == "table" then
        for tpl, g in pairs(groups) do
            if D.DRONE_LAUNCHERS[tpl] then
                totalOwnedDrones = totalOwnedDrones + (g.total or 0)
                if type(g.readyModels) == "table" and #g.readyModels > 0 then
                    readyTypes = readyTypes + 1
                    for _, entry in ipairs(g.readyModels) do
                        table.insert(droneReady, entry)
                    end
                end
            end
        end
    end

    if #droneReady == 0 then
        if not isAuto then
            F.setCmbStatus(string.format("Tidak ada Drone Launcher siap tembak (Punya: %d | Reload/Stok Drone kosong).", totalOwnedDrones), C.warn)
        end
        return
    end

    -- Urutkan dari Drone termurah -> termahal agar peluncuran rapi
    table.sort(droneReady, function(a, b)
        if (a.cost or 0) ~= (b.cost or 0) then return (a.cost or 0) < (b.cost or 0) end
        return tostring(a.tpl) < tostring(b.tpl)
    end)

    S.cmbHarassDroneBusy = true
    S.cmbCancelReq = false
    if not isAuto and UI.cmbCancelBtn then UI.cmbCancelBtn.Visible = true end
    if not isAuto then
        F.setCmbStatus(string.format("Memindai musuh/non-ally di Mainland untuk %d Drone Launcher (%d tipe)...", #droneReady, readyTypes), C.accent)
    end

    task.spawn(function()
        local ok, err = pcall(function()
            local fireStartAt = os.clock()
            local targets = F.scanMainlandHarassTargets()
            if #targets == 0 then
                F.streamMainlandForHarass(not isAuto)
                if not S.alive or S.cmbCancelReq then return end
                targets = F.scanMainlandHarassTargets()
            end
            S.cmbHarassDroneLastCount = #targets

            if #targets == 0 then
                S.cmbHarassDroneCooldownUntil = os.clock() + 3
                if not isAuto then
                    F.setCmbStatus("Standby Drone: Tidak ada unit musuh/non-ally terdeteksi di Mainland.", C.warn)
                end
                return
            end

            -- Bangun Full Volley SEMUA DRONE: sebar ke semua target non-ally di Mainland (round-robin + 4 studs offset)
            local fullPayload = {}
            local hitCounts = {}
            for idx, entry in ipairs(droneReady) do
                if entry.model and entry.model.Parent and D.DRONE_LAUNCHERS[entry.tpl] then
                    local tIdx = ((idx - 1) % #targets) + 1
                    local tgt = targets[tIdx]
                    local hc = hitCounts[tIdx] or 0
                    hitCounts[tIdx] = hc + 1
                    local pt = tgt.pos
                    if tgt.model and tgt.model.Parent then
                        if tgt.kind == "vehicle" then
                            pt = F.getGroundUnitPos(tgt.model, true) or pt
                        elseif tgt.kind == "squad" then
                            pt = F.getGroundUnitPos(tgt.model, false) or pt
                        else
                            local okP, cf = pcall(function() return tgt.model:GetPivot() end)
                            if okP and cf then pt = cf.Position end
                        end
                    end
                    if hc > 0 then
                        local ang = hc * 2.39996
                        pt = Vector3.new(pt.X + math.cos(ang) * 4, pt.Y, pt.Z + math.sin(ang) * 4)
                    end
                    table.insert(fullPayload, {launcher = entry.model, point = pt})
                end
            end

            if #fullPayload == 0 then
                S.cmbHarassDroneCooldownUntil = os.clock() + 3
                return
            end

            local MAX_WARHEADS_PER_CHUNK, chunksSent, totalSent = 80, 0, 0
            local chunk = {}
            local function flushChunk()
                if #chunk == 0 then return end
                R.LaunchMissileVolley:FireServer(chunk)
                chunksSent = chunksSent + 1
                totalSent = totalSent + #chunk
                chunk = {}
            end

            for _, item in ipairs(fullPayload) do
                if not S.alive or S.cmbCancelReq then break end
                if #chunk >= MAX_WARHEADS_PER_CHUNK then
                    flushChunk()
                    task.wait(0.35)
                end
                table.insert(chunk, item)
            end
            flushChunk()

            S.cmbHarassDroneCooldownUntil = os.clock() + 4
            print(string.format("[BNC_Drone_Harass] Fired FULL VOLLEY: drones=%d (%d types) -> mainlandTargets=%d chunks=%d",
                totalSent, readyTypes, math.min(#targets, totalSent), chunksSent))

            task.wait(0.25)
            if S.cmbLastServerReplyAt < fireStartAt then
                F.setCmbStatus(string.format("HARASS MAINLAND DRONE! %d Drone (%d tipe) -> %d target non-ally (%d batch)!",
                    totalSent, readyTypes, math.min(#targets, totalSent), chunksSent), C.good)
            end
        end)

        S.cmbHarassDroneBusy = false
        if UI.cmbCancelBtn and not S.cmbBusy and not S.cmbHarassBusy then UI.cmbCancelBtn.Visible = false end
        if not ok then
            F.setCmbStatus("DroneHarassErr: " .. tostring(err), C.bad)
            warn("[BNC_Drone_Harass] Error:", err)
        end
        if S.alive then pcall(F.safeRender) end
    end)
end

function F.runFacBatch(label, fn)
    if not R.FactoryAction then F.setFacStatus("FactoryRemotes.FactoryAction tidak ditemukan!", C.bad); return end
    if S.facBusy then F.setFacStatus("Masih jalanin proses lain, tunggu atau klik Batal.", C.warn); return end
    S.facBusy, S.facCancelReq = true, false
    UI.facCancelBtn.Visible = true
    F.setFacStatus(label .. "...", C.accent)
    task.spawn(function()
        local ok, err = pcall(fn)
        S.facBusy = false
        UI.facCancelBtn.Visible = false
        if not ok then F.setFacStatus("Error: " .. tostring(err), C.bad) end
        if S.alive then F.safeRender() end
    end)
end

function F.doStartOrders(models, orderId, tag)
    F.runFacBatch("Start " .. tag, function()
        local done, total = 0, #models
        for _, m in ipairs(models) do
            if not S.alive or S.facCancelReq then break end
            if m and m.Parent and m:GetAttribute("UnderConstruction") ~= true and m:GetAttribute("Destroyed") ~= true then
                if (m:GetAttribute("ActiveFactoryOrder") or "") ~= orderId then
                    R.FactoryAction:FireServer("SetOrder", m, orderId)
                    done = done + 1
                    F.setFacStatus(string.format("Start %s: %d / %d", tag, done, total), C.accent)
                    task.wait(0.06)
                end
            end
        end
        F.setFacStatus(S.facCancelReq and ("Dibatalkan (" .. done .. " selesai)") or ("Selesai! " .. done .. " pabrik di-start."), C.good)
    end)
end

function F.doStopOrders(models, tag)
    F.runFacBatch("Stop " .. tag, function()
        local done = 0
        for _, m in ipairs(models) do
            if not S.alive or S.facCancelReq then break end
            if m and m.Parent and (m:GetAttribute("ActiveFactoryOrder") or "") ~= "" then
                R.FactoryAction:FireServer("SetOrder", m, "")
                done = done + 1
                F.setFacStatus(string.format("Stop %s: %d", tag, done), C.warn)
                task.wait(0.06)
            end
        end
        F.setFacStatus("Selesai stop " .. done .. " pabrik.", C.good)
    end)
end

function F.doSellGoods(models, orders, tag)
    F.runFacBatch("Sell " .. tag, function()
        local clicks = 0
        for _, m in ipairs(models) do
            if not S.alive or S.facCancelReq then break end
            if m and m.Parent and m:GetAttribute("UnderConstruction") ~= true and m:GetAttribute("Destroyed") ~= true then
                for _, ord in ipairs(orders) do
                    if not ord.fleet and ord.outputAttribute and ord.sellBatch then
                        local stored = tonumber(m:GetAttribute(ord.outputAttribute)) or 0
                        local batches = math.floor(stored / ord.sellBatch)
                        for _ = 1, batches do
                            if not S.alive or S.facCancelReq then break end
                            R.FactoryAction:FireServer("SellGoods", m, ord.id)
                            clicks = clicks + 1
                            F.setFacStatus(string.format("Sell %s: %d batch terjual...", tag, clicks), C.good)
                            task.wait(0.06)
                        end
                    end
                end
            end
        end
        F.setFacStatus("Selesai jual " .. clicks .. " batch barang.", C.good)
    end)
end

function F.doUpgradeModels(models, toMax, tag)
    F.runFacBatch("Upgrade " .. tag, function()
        local done = 0
        local maxPasses = toMax and D.MAX_IND_LV or 1
        for pass = 1, maxPasses do
            if not S.alive or S.facCancelReq then break end
            local upgradedThisPass = 0
            for _, m in ipairs(models) do
                if not S.alive or S.facCancelReq then break end
                if m and m.Parent and m:GetAttribute("UnderConstruction") ~= true and m:GetAttribute("Destroyed") ~= true then
                    if F.getUpgradeLevel(m) < D.MAX_IND_LV then
                        R.FactoryAction:FireServer("Upgrade", m, "")
                        done = done + 1
                        upgradedThisPass = upgradedThisPass + 1
                        F.setFacStatus(string.format("Upgrade %s (Pass %d): %d klik...", tag, pass, done), C.purple)
                        task.wait(0.20)
                    end
                end
            end
            if upgradedThisPass == 0 then break end
            if toMax then task.wait(0.35) end
        end
        F.setFacStatus(S.facCancelReq and ("Dibatalkan (" .. done .. " upgrade)") or ("Selesai upgrade (" .. done .. "x)!"), C.good)
    end)
end

function F.runFullCityDump()
    local lines = {}
    local function add(t) table.insert(lines, tostring(t or "")) end
    local pAttrs = LocalPlayer:GetAttributes()
    local ls = LocalPlayer:FindFirstChild("leaderstats")

    add("============================================================")
    add("BUILD AND CONQUER - CITY & PROFIT DUMP")
    add("============================================================")
    add("Player     : " .. LocalPlayer.Name .. " (" .. tostring(LocalPlayer.UserId) .. ")")
    add("Time (UTC) : " .. os.date("!%Y-%m-%d %H:%M:%S"))
    add("ServerTime : " .. string.format("%.1f", Workspace:GetServerTimeNow()))
    add("")
    add("[1] LEADERSTATS")
    if ls then
        local ch = ls:GetChildren()
        table.sort(ch, function(a, b) return a.Name < b.Name end)
        for _, c in ipairs(ch) do
            if c:IsA("ValueBase") then add(string.format("  %-26s = %s", c.Name, F.fmtVal(c.Value))) end
        end
    end
    add("")
    add("[2] LOCALPLAYER ATTRIBUTES")
    for _, k in ipairs(F.sortedKeys(pAttrs)) do
        add(string.format("  %-34s = %s", k, F.fmtVal(pAttrs[k])))
    end
    add("")

    local pr = Workspace:FindFirstChild("PlacedRoads")
    local byTpl, uid, bCount, rCount = {}, LocalPlayer.UserId, 0, 0
    if pr then
        for _, m in ipairs(pr:GetChildren()) do
            if m:IsA("Model") and m:GetAttribute("PlacementOwnerUserId") == uid then
                local tpl = m:GetAttribute("RoadTemplateName") or m.Name
                local item = F.getItemInfo(tpl)
                local kind = item and item.kind or "Unknown"
                if kind == "Road" then
                    rCount = rCount + 1
                else
                    bCount = bCount + 1
                    local g = byTpl[tpl]
                    if not g then
                        g = {
                            name = item and item.displayName or tpl,
                            cat = (item and item.category or "?") .. "/" .. (item and item.subcategory or "?"),
                            count = 0, ok = 0, wA = 0, wR = 0, shop = 0, maint = 0,
                        }
                        byTpl[tpl] = g
                    end
                    g.count = g.count + 1
                    if m:GetAttribute("UnderConstruction") ~= true and m:GetAttribute("Destroyed") ~= true and m:GetAttribute("Operational") ~= false then
                        g.ok = g.ok + 1
                    end
                    g.wA = g.wA + (tonumber(m:GetAttribute("WorkersAssigned")) or 0)
                    g.wR = g.wR + (item and tonumber(item.workersRequired) or 0)
                    g.maint = g.maint + (item and tonumber(item.maintenanceCost) or 0)
                    local baseInc = item and item.effects and tonumber(item.effects.shopIncome) or 0
                    if baseInc > 0 then
                        local lv = tonumber(m:GetAttribute("ShopUpgradeLevel")) or 0
                        g.shop = g.shop + ((R.ShopUpgrades and R.ShopUpgrades.Income) and R.ShopUpgrades.Income(item, lv) or baseInc)
                    end
                end
            end
        end
    end

    add(string.format("[3] BANGUNAN MILIK PLAYER (Buildings=%d, Roads=%d)", bCount, rCount))
    local list = {}
    for _, g in pairs(byTpl) do table.insert(list, g) end
    table.sort(list, function(a, b) if a.cat ~= b.cat then return a.cat < b.cat end return a.name < b.name end)
    for _, g in ipairs(list) do
        add(string.format("  [%s] %s x%d (OK:%d) | Workers:%d/%d | ShopInc:$%d | Upkeep:$%d",
            g.cat, g.name, g.count, g.ok, g.wA, g.wR, g.shop, g.maint))
    end

    local out = table.concat(lines, "\n")
    local fname = "Build_and_Conquer_City_Dump.txt"
    if type(writefile) == "function" then
        writefile(fname, out)
        UI.dmpStatusLbl.Text = "Sukses! Tersimpan di " .. fname .. " (" .. F.commas(#out) .. " bytes)"
        UI.dmpStatusLbl.TextColor3 = C.good
    elseif type(setclipboard) == "function" then
        setclipboard(out)
        UI.dmpStatusLbl.Text = "writefile tidak ada -> disalin ke clipboard!"
        UI.dmpStatusLbl.TextColor3 = C.warn
    else
        UI.dmpStatusLbl.Text = "writefile & setclipboard tidak tersedia."
        UI.dmpStatusLbl.TextColor3 = C.bad
    end
end

-- ============================================================
-- PER-TAB RENDERERS (TERPISAH PER FUNGSI, ZERO COMPACTING)
-- ============================================================
function F.renderServedTab(ctx)
    local svcPen = 0
    local wbRaw = LocalPlayer:GetAttribute("Wellbeing")
    if type(wbRaw) == "string" and wbRaw ~= "" then
        local ok, wb = pcall(HttpService.JSONDecode, HttpService, wbRaw)
        if ok and type(wb) == "table" and tonumber(wb.services) then svcPen = tonumber(wb.services) end
    end

    local pct = ctx.pop > 0 and math.clamp(ctx.served / ctx.pop, 0, 1) or 1
    local isShort = ctx.short > 0

    UI.statServed.val.Text = F.commas(ctx.served)
    UI.statServed.val.TextColor3 = isShort and C.warn or C.good
    UI.statServed.sub.Text = "dari " .. F.commas(ctx.pop) .. " warga"
    UI.statShort.val.Text = isShort and ("-" .. F.commas(ctx.short)) or "0"
    UI.statShort.val.TextColor3 = isShort and C.bad or C.good
    UI.statShort.sub.Text = isShort and "belum terlayani" or "Semua terlayani!"
    UI.statHappy.val.Text = tostring(ctx.happy)
    UI.statHappy.val.TextColor3 = (svcPen < 0) and C.warn or C.good
    UI.statHappy.sub.Text = (svcPen < 0) and ("Services " .. tostring(svcPen)) or "Services 0"

    UI.barFill.Size = UDim2.fromScale(pct, 1)
    UI.barFill.BackgroundColor3 = isShort and ((pct >= 0.8) and C.warn or C.bad) or C.good
    UI.barLbl.Text = string.format("Cakupan: %.1f%%  |  Surplus/Defisit: %s%s warga",
        pct * 100, (ctx.served >= ctx.pop) and "+" or "", F.commas(ctx.served - ctx.pop))

    UI.srvRecBtn.BackgroundColor3 = (S.srvSubTab == "rec") and C.accent or C.card
    UI.srvRecBtn.TextColor3 = (S.srvSubTab == "rec") and Color3.new(1, 1, 1) or C.muted
    UI.srvOwnBtn.BackgroundColor3 = (S.srvSubTab == "own") and C.accent or C.card
    UI.srvOwnBtn.TextColor3 = (S.srvSubTab == "own") and Color3.new(1, 1, 1) or C.muted

    UI.srvSortRow.Visible = (S.srvSubTab == "rec")
    UI.srvListFrame.Position = UDim2.fromOffset(10, (S.srvSubTab == "rec") and 170 or 142)
    UI.srvListFrame.Size = UDim2.new(1, -20, 1, (S.srvSubTab == "rec") and -180 or -152)
    UI.sortSupBtn.BackgroundColor3 = (S.srvSortMode == "sup") and C.accent or C.card
    UI.sortCheapBtn.BackgroundColor3 = (S.srvSortMode == "cheap") and C.accent or C.card
    UI.sortWorkerBtn.BackgroundColor3 = (S.srvSortMode == "worker") and C.accent or C.card

    F.clearScroll(UI.srvListFrame)
    if S.srvSubTab == "rec" then
        local items = {}
        for _, it in ipairs(D.supportCatalog) do table.insert(items, it) end
        table.sort(items, function(a, b)
            if S.srvSortMode == "cheap" then
                if a.costPerSup ~= b.costPerSup then return a.costPerSup < b.costPerSup end
                return a.baseSup > b.baseSup
            elseif S.srvSortMode == "worker" then
                if a.workers ~= b.workers then return a.workers < b.workers end
                return a.baseSup > b.baseSup
            end
            if a.baseSup ~= b.baseSup then return a.baseSup > b.baseSup end
            return a.cost < b.cost
        end)

        for idx, it in ipairs(items) do
            local owned = ctx.ownedSupportMap[it.tpl]
            local ownedCount = owned and owned.count or 0
            local needLv0 = (ctx.short > 0) and math.ceil(ctx.short / it.baseSup) or 0
            local needLv10 = (ctx.short > 0) and math.ceil(ctx.short / it.lv10Sup) or 0
            local lockedLvl = it.minLvl > ctx.cityLvl

            local row = F.make("Frame", {
                LayoutOrder = idx, Size = UDim2.new(1, -6, 0, 62),
                BackgroundColor3 = (idx % 2 == 1) and C.card or C.cardAlt, BorderSizePixel = 0,
            }, UI.srvListFrame)
            F.addCorner(row, 8)
            F.addStroke(row, C.border, 1, 0.55)

            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -145, 0, 18),
                Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = lockedLvl and C.muted or C.text,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                Text = it.name .. (lockedLvl and (" [Lv" .. it.minLvl .. "]") or ""),
            }, row)
            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.new(1, -140, 0, 5), Size = UDim2.fromOffset(130, 18),
                Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.good, TextXAlignment = Enum.TextXAlignment.Right,
                Text = it.canUp and string.format("+%d -> +%d Lv10", it.baseSup, it.lv10Sup) or string.format("+%d served", it.baseSup),
            }, row)
            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -20, 0, 15),
                Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.muted,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                Text = string.format("%s  |  $%s  |  Upkeep $%d  |  %d workers  |  %d power",
                    it.category, F.commas(it.cost), it.maint, it.workers, it.energy),
            }, row)

            local needText, needColor
            if ctx.short <= 0 then
                needText, needColor = "Sudah cukup (0 kurang)", C.good
            elseif it.canUp then
                needText, needColor = string.format("Butuh: +%d unit (Lv0) / +%d unit (Lv10)", needLv0, needLv10), C.warn
            else
                needText, needColor = string.format("Butuh: +%d unit (Total biaya $%s)", needLv0, F.commas(needLv0 * it.cost)), C.accent
            end
            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 41), Size = UDim2.fromOffset(92, 16),
                Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.text,
                TextXAlignment = Enum.TextXAlignment.Left, Text = "Punya: " .. tostring(ownedCount),
            }, row)
            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(102, 41), Size = UDim2.new(1, -112, 0, 16),
                Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = needColor,
                TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, Text = needText,
            }, row)
        end
    else
        local ownedList = {}
        for _, g in pairs(ctx.ownedSupportMap) do table.insert(ownedList, g) end
        table.sort(ownedList, function(a, b)
            if (a.totalSup > 0) ~= (b.totalSup > 0) then return a.totalSup > b.totalSup end
            if a.totalSup ~= b.totalSup then return a.totalSup > b.totalSup end
            return a.count > b.count
        end)
        for idx, g in ipairs(ownedList) do
            local row = F.make("Frame", {
                LayoutOrder = idx, Size = UDim2.new(1, -6, 0, 46),
                BackgroundColor3 = (idx % 2 == 1) and C.card or C.cardAlt, BorderSizePixel = 0,
            }, UI.srvListFrame)
            F.addCorner(row, 8)
            F.addStroke(row, (g.baseSup == 0) and C.bad or C.border, 1, (g.baseSup == 0) and 0.65 or 0.55)
            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -155, 0, 18),
                Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                Text = string.format("%s  x%d", g.name, g.count),
            }, row)
            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.new(1, -150, 0, 5), Size = UDim2.fromOffset(140, 18),
                Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = (g.baseSup > 0) and C.good or C.bad,
                TextXAlignment = Enum.TextXAlignment.Right,
                Text = (g.baseSup > 0) and ("+" .. F.commas(g.totalSup) .. " served") or "0 (Serves no citizens)",
            }, row)
            local avgLv = g.count > 0 and (g.lvSum / g.count) or 0
            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -20, 0, 16),
                Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left,
                Text = string.format("%s  |  Aktif: %d/%d  |  Rata2 Lv: %.1f", g.category, g.okCount, g.count, avgLv),
            }, row)
        end
    end
end

function F.renderShopTab(ctx)
    UI.shopSummaryLbl.Text = string.format("Commercial: %d/%d Max Lv%d  |  Belum Max: %d (Served: %d)",
        ctx.shopTotalReady - ctx.shopUnmaxedTotal, ctx.shopTotalReady, D.MAX_SHOP_LV, ctx.shopUnmaxedTotal, ctx.shopServedUnmaxed)
    UI.shopSummaryLbl.TextColor3 = (ctx.shopUnmaxedTotal > 0) and C.warn or C.good
    UI.shopUpAllBtn.Text = (ctx.shopUnmaxedTotal > 0) and ("Upgrade ALL +1  $" .. F.commas(ctx.shopNextStepCost)) or "Semua Sudah Max"
    UI.shopUpAllBtn.BackgroundColor3 = (ctx.shopUnmaxedTotal > 0) and C.accent or C.cardAlt
    UI.shopMaxServedBtn.Text = (ctx.shopServedUnmaxed > 0) and ("Max ALL Served (" .. ctx.shopServedUnmaxed .. ")") or "Semua Served Max!"
    UI.shopMaxServedBtn.BackgroundColor3 = (ctx.shopServedUnmaxed > 0) and C.purple or C.cardAlt
    UI.shopFilterBtn.Text = S.shopOnlyUnmaxed and "Tampil: Belum Max" or "Tampil: Semua"
    UI.shopAutoBtn.Text = "Auto-Upg Served: " .. (S.shopAutoEnabled and "ON" or "OFF")
    UI.shopAutoBtn.BackgroundColor3 = S.shopAutoEnabled and C.good or C.cardAlt

    table.sort(ctx.shopGroupList, function(a, b)
        if (a.unmaxedCount > 0) ~= (b.unmaxedCount > 0) then return a.unmaxedCount > 0 end
        if (a.baseSup > 0) ~= (b.baseSup > 0) then return a.baseSup > 0 end
        if a.unmaxedCount ~= b.unmaxedCount then return a.unmaxedCount > b.unmaxedCount end
        return a.name < b.name
    end)

    F.clearScroll(UI.shopListFrame)
    local shown = 0
    for _, sg in ipairs(ctx.shopGroupList) do
        if not S.shopOnlyUnmaxed or sg.unmaxedCount > 0 then
            shown = shown + 1
            local isUnmaxed = sg.unmaxedCount > 0
            local row = F.make("Frame", {
                LayoutOrder = shown, Size = UDim2.new(1, -6, 0, 72),
                BackgroundColor3 = (shown % 2 == 1) and C.card or C.cardAlt, BorderSizePixel = 0,
            }, UI.shopListFrame)
            F.addCorner(row, 8)
            F.addStroke(row, isUnmaxed and C.warn or C.border, 1, isUnmaxed and 0.35 or 0.55)

            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -155, 0, 18),
                Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.text,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                Text = string.format("%s  x%d", sg.name, sg.count),
            }, row)
            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.new(1, -150, 0, 5), Size = UDim2.fromOffset(140, 18),
                Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = isUnmaxed and C.warn or C.good,
                TextXAlignment = Enum.TextXAlignment.Right,
                Text = isUnmaxed and string.format("BELUM MAX: %d", sg.unmaxedCount) or ("ALL LV " .. D.MAX_SHOP_LV),
            }, row)

            local avgLv = (sg.readyCount > 0) and (sg.lvSum / sg.readyCount) or 0
            local supInfo = (sg.baseSup > 0) and string.format("Served +%d->+%d", sg.baseSup, sg.maxLvSup) or "No citizen support"
            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -20, 0, 14),
                Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.muted,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                Text = string.format("Min Lv:%d  |  Rata2:%.1f/%d  |  %s", sg.minLv, avgLv, D.MAX_SHOP_LV, supInfo),
            }, row)

            if isUnmaxed then
                local up1B = F.makeBtn(row, "Up +1 All  $" .. F.commas(sg.costNextStep), UDim2.fromOffset(8, 43), UDim2.fromOffset(180, 22), C.accent, 11)
                up1B.MouseButton1Click:Connect(function() F.doShopUpgradeOneStep({sg.tpl}, sg.name) end)
                local maxB = F.makeBtn(row, "Max Lv10  $" .. F.commas(sg.costToMaxAll), UDim2.fromOffset(194, 43), UDim2.fromOffset(186, 22), C.purple, 11)
                maxB.MouseButton1Click:Connect(function() F.doShopUpgradeToMax({sg.tpl}, sg.name) end)
                local focB = F.makeBtn(row, "Fokus", UDim2.fromOffset(386, 43), UDim2.fromOffset(72, 22), C.cardAlt, 11)
                focB.MouseButton1Click:Connect(function() if sg.sampleUnmaxed then F.focusCameraOn(sg.sampleUnmaxed) end end)
            else
                F.make("TextLabel", {
                    BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 44), Size = UDim2.new(1, -20, 0, 18),
                    Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.good,
                    TextXAlignment = Enum.TextXAlignment.Left, Text = "Semua unit sudah Max Level " .. D.MAX_SHOP_LV .. "!",
                }, row)
            end
        end
    end
    if shown == 0 then
        F.make("TextLabel", {
            Size = UDim2.new(1, -6, 0, 50), BackgroundTransparency = 1, Font = Enum.Font.GothamBold,
            TextSize = 13, TextColor3 = C.good, Text = "Semua bangunan Commercial kamu sudah Max Lv" .. D.MAX_SHOP_LV .. "!",
        }, UI.shopListFrame)
    end
end

function F.renderFactoryTab(ctx)
    table.sort(ctx.facGroupList, function(a, b)
        local aScore = (#a.idleModels > 0 and 3 or (a.defaultOrder and 2 or 1))
        local bScore = (#b.idleModels > 0 and 3 or (b.defaultOrder and 2 or 1))
        if aScore ~= bScore then return aScore > bScore end
        if #a.models ~= #b.models then return #a.models > #b.models end
        return tostring(a.name) < tostring(b.name)
    end)

    UI.facSummaryLbl.Text = string.format("Pabrik: %d aktif | Idle: %d | Penuh: %d | Upg: %d",
        ctx.totalFactories - ctx.totalIdle, ctx.totalIdle, ctx.totalFull, ctx.totalUpg)
    UI.facSummaryLbl.TextColor3 = (ctx.totalIdle > 0 or ctx.totalFull > 0) and C.warn or C.good
    UI.startAllBtn.Text = string.format("Start ALL Idle (%d)", ctx.totalIdle)
    UI.startAllBtn.BackgroundColor3 = (ctx.totalIdle > 0) and C.accent or C.cardAlt
    UI.autoStartBtn.Text = "Auto-Start Baru: " .. (S.autoStartEnabled and "ON" or "OFF")
    UI.autoStartBtn.BackgroundColor3 = S.autoStartEnabled and C.good or C.cardAlt
    UI.upgAllBtn.Text = string.format("Upgrade ALL +1 (%d)", ctx.totalUpg)
    UI.upgAllBtn.BackgroundColor3 = (ctx.totalUpg > 0) and C.purple or C.cardAlt

    if S.autoSellMode == "factory" then
        UI.autoSellBtn.Text = "Auto-Sell Penuh: PABRIK"; UI.autoSellBtn.BackgroundColor3 = C.good
    elseif S.autoSellMode == "all" then
        UI.autoSellBtn.Text = "Auto-Sell Penuh: SEMUA"; UI.autoSellBtn.BackgroundColor3 = C.warn
    else
        UI.autoSellBtn.Text = "Auto-Sell Penuh: OFF"; UI.autoSellBtn.BackgroundColor3 = C.cardAlt
    end
    UI.autoSellKeepBtn.Text = S.autoSellKeepOne and "Mode: Sisakan 1 Batch" or "Mode: Habiskan (0)"
    UI.autoSellKeepBtn.BackgroundColor3 = S.autoSellKeepOne and C.accent or C.cardAlt

    F.clearScroll(UI.facListFrame)
    if #ctx.facGroupList == 0 then
        F.make("TextLabel", {
            Size = UDim2.new(1, -6, 0, 40), BackgroundTransparency = 1, Font = Enum.Font.Gotham,
            TextSize = 12, TextColor3 = C.muted, Text = "Belum ada pabrik / industri ditemukan.",
        }, UI.facListFrame)
        return
    end

    for idx, g in ipairs(ctx.facGroupList) do
        local hasManualOrder = g.defaultOrder ~= nil
        local manualOrders = {}
        for _, ord in ipairs(g.orders) do if not ord.autoStart then table.insert(manualOrders, ord) end end
        local cardH = (#manualOrders > 1) and 96 or 70

        local row = F.make("Frame", {
            LayoutOrder = idx, Size = UDim2.new(1, -6, 0, cardH),
            BackgroundColor3 = (idx % 2 == 1) and C.card or C.cardAlt, BorderSizePixel = 0,
        }, UI.facListFrame)
        F.addCorner(row, 8)
        F.addStroke(row, (#g.idleModels > 0) and C.warn or C.border, 1, (#g.idleModels > 0) and 0.35 or 0.55)

        F.make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -145, 0, 18),
            Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.text,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            Text = string.format("%s  x%d", g.name, #g.models),
        }, row)

        local rightStatus, rightColor
        if hasManualOrder then
            rightStatus = (#g.idleModels > 0) and string.format("IDLE: %d / %d", #g.idleModels, #g.readyModels)
                or string.format("JALAN: %d / %d", g.runningCount, #g.readyModels)
            rightColor = (#g.idleModels > 0) and C.warn or C.good
        else
            rightStatus, rightColor = "Auto-Run (" .. #g.readyModels .. " aktif)", C.muted
        end
        F.make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.new(1, -140, 0, 5), Size = UDim2.fromOffset(130, 18),
            Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = rightColor,
            TextXAlignment = Enum.TextXAlignment.Right, Text = rightStatus,
        }, row)

        local avgLv = (#g.readyModels > 0) and (g.lvSum / #g.readyModels) or 0
        local stokText = (g.capacityTotal > 0)
            and string.format("%s/%s (Penuh:%d)", F.commas(g.storedTotal), F.commas(g.capacityTotal), g.fullCount or 0)
            or F.commas(g.storedTotal)
        F.make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 23), Size = UDim2.new(1, -20, 0, 14),
            Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = ((g.fullCount or 0) > 0) and C.warn or C.muted,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = string.format("Rata2 Lv: %.1f/%d  |  Stok: %s  |  Konstruksi: %d", avgLv, D.MAX_IND_LV, stokText, g.buildingCount),
        }, row)

        local bx, by = 8, 41
        if #manualOrders == 1 then
            local ord = manualOrders[1]
            local startB = F.makeBtn(row, "Start " .. ord.displayName, UDim2.fromOffset(bx, by), UDim2.fromOffset(162, 22), C.accent, 11)
            startB.MouseButton1Click:Connect(function() F.doStartOrders(g.readyModels, ord.id, g.name) end)
            bx = bx + 167
            local stopB = F.makeBtn(row, "Stop", UDim2.fromOffset(bx, by), UDim2.fromOffset(46, 22), Color3.fromRGB(100, 116, 139), 11)
            stopB.MouseButton1Click:Connect(function() F.doStopOrders(g.readyModels, g.name) end)
            bx = bx + 51
        elseif #manualOrders > 1 then
            local ox = 8
            for _, ord in ipairs(manualOrders) do
                local b = F.makeBtn(row, "Start: " .. ord.displayName, UDim2.fromOffset(ox, by), UDim2.fromOffset(150, 22), C.accent, 11)
                b.MouseButton1Click:Connect(function() F.doStartOrders(g.readyModels, ord.id, ord.displayName) end)
                ox = ox + 155
            end
            local stopB = F.makeBtn(row, "Stop", UDim2.fromOffset(ox, by), UDim2.fromOffset(48, 22), Color3.fromRGB(100, 116, 139), 11)
            stopB.MouseButton1Click:Connect(function() F.doStopOrders(g.readyModels, g.name) end)
            by = 67; bx = 8
        end
        if #g.orders > 0 then
            local sellB = F.makeBtn(row, "Sell", UDim2.fromOffset(bx, by), UDim2.fromOffset(52, 22), Color3.fromRGB(22, 163, 74), 11)
            sellB.MouseButton1Click:Connect(function() F.doSellGoods(g.readyModels, g.orders, g.name) end)
            bx = bx + 57
        end
        if g.canUpg then
            local up1B = F.makeBtn(row, "Up +1 (" .. #g.upgradableModels .. ")", UDim2.fromOffset(bx, by), UDim2.fromOffset(82, 22), C.purple, 11)
            up1B.MouseButton1Click:Connect(function() F.doUpgradeModels(g.upgradableModels, false, g.name) end)
            bx = bx + 87
            local maxB = F.makeBtn(row, "Max Lv" .. D.MAX_IND_LV, UDim2.fromOffset(bx, by), UDim2.fromOffset(68, 22), Color3.fromRGB(109, 40, 217), 11)
            maxB.MouseButton1Click:Connect(function() F.doUpgradeModels(g.upgradableModels, true, g.name .. " MAX") end)
        end
    end
end

function F.renderPortsTab(ctx)
    UI.portSummaryLbl.Text = string.format("Ports: %d | Bisa Upg: %d | Sea: $%s (%d ships)",
        #ctx.portList, ctx.portUpgCount, F.commas(ctx.seaEarned), ctx.totalShips)
    UI.portSummaryLbl.TextColor3 = (ctx.portUpgCount > 0) and C.warn or C.good
    UI.portUpAllBtn.Text = (ctx.portUpgCount > 0)
        and ("Upgrade ALL +1  $" .. F.commas(ctx.portNextCost) .. (ctx.portNextRare > 0 and (" +" .. ctx.portNextRare .. "R") or ""))
        or "Semua Port Max!"
    UI.portUpAllBtn.BackgroundColor3 = (ctx.portUpgCount > 0) and C.accent or C.cardAlt
    UI.portMaxAllBtn.Text = (ctx.portUpgCount > 0) and ("Max ALL Ports (" .. ctx.portUpgCount .. ")") or "Semua Port Max!"
    UI.portMaxAllBtn.BackgroundColor3 = (ctx.portUpgCount > 0) and C.purple or C.cardAlt
    UI.portFilterBtn.Text = S.portOnlyUpgradeable and "Tampil: Bisa Upgrade" or "Tampil: Semua Port"
    UI.portAutoBtn.Text = "Auto-Upgrade Port: " .. (S.portAutoEnabled and "ON" or "OFF")
    UI.portAutoBtn.BackgroundColor3 = S.portAutoEnabled and C.good or C.cardAlt

    F.clearScroll(UI.portListFrame)
    local shown = 0
    for idx, p in ipairs(ctx.portList) do
        if not S.portOnlyUpgradeable or p.canUpg then
            shown = shown + 1
            local row = F.make("Frame", {
                LayoutOrder = shown, Size = UDim2.new(1, -6, 0, 72),
                BackgroundColor3 = (shown % 2 == 1) and C.card or C.cardAlt, BorderSizePixel = 0,
            }, UI.portListFrame)
            F.addCorner(row, 8)
            F.addStroke(row, p.canUpg and C.accent or C.border, 1, p.canUpg and 0.35 or 0.55)

            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -145, 0, 18),
                Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.text,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                Text = string.format("%s #%d", p.name, idx),
            }, row)

            local lvTxt, lvCol = string.format("Trade Lv %d / %d", p.level, D.MAX_PORT_LV), C.warn
            if p.noUpg then lvTxt, lvCol = "Fixed (No Upg)", C.muted
            elseif p.level >= D.MAX_PORT_LV then lvTxt, lvCol = "MAX LV " .. D.MAX_PORT_LV, C.good end
            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.new(1, -140, 0, 5), Size = UDim2.fromOffset(130, 18),
                Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = lvCol,
                TextXAlignment = Enum.TextXAlignment.Right, Text = lvTxt,
            }, row)

            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -20, 0, 14),
                Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.muted,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                Text = string.format("%d kontainer / %s  |  %s", p.containers, F.formatClock(p.interval), p.statusTxt),
            }, row)

            local bx = 8
            if p.canUpg then
                local costTxt = "$" .. F.commas(p.nextCost or 0) .. (p.nextRare > 0 and (" +" .. p.nextRare .. " Rare") or "")
                local upB = F.makeBtn(row, "Up Lv" .. (p.level + 1) .. "  " .. costTxt, UDim2.fromOffset(bx, 43), UDim2.fromOffset(220, 22), C.accent, 11)
                upB.MouseButton1Click:Connect(function() F.doPortUpgradeOneStep({p.id}, p.name) end)
                bx = bx + 226
                local maxB = F.makeBtn(row, "Max Lv" .. D.MAX_PORT_LV, UDim2.fromOffset(bx, 43), UDim2.fromOffset(92, 22), C.purple, 11)
                maxB.MouseButton1Click:Connect(function() F.doPortUpgradeToMax({p.id}, p.name) end)
                bx = bx + 98
            else
                F.make("TextLabel", {
                    BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 44), Size = UDim2.fromOffset(310, 18),
                    Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = p.noUpg and C.muted or C.good,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Text = p.noUpg and "Tipe port ini tidak punya upgrade level." or "Sudah Trade Level maksimal!",
                }, row)
                bx = 332
            end
            if p.model then
                local focB = F.makeBtn(row, "Fokus", UDim2.fromOffset(bx, 43), UDim2.fromOffset(72, 22), C.cardAlt, 11)
                focB.MouseButton1Click:Connect(function() F.focusCameraOn(p.model) end)
            end
        end
    end
    if shown == 0 then
        F.make("TextLabel", {
            Size = UDim2.new(1, -6, 0, 50), BackgroundTransparency = 1, Font = Enum.Font.GothamBold,
            TextSize = 13, TextColor3 = C.good, Text = "Tidak ada pelabuhan yang perlu di-upgrade!",
        }, UI.portListFrame)
    end
end

function F.renderCombatTab(ctx)
    local atWar = #ctx.warEnemies > 0
    local targetName = "Semua Musuh (" .. #ctx.warEnemies .. ")"
    if S.cmbTargetEnemyId ~= 0 then
        local found = nil
        for _, e in ipairs(ctx.warEnemies) do if e.userId == S.cmbTargetEnemyId then found = e; break end end
        if found then targetName = found.name else S.cmbTargetEnemyId = 0 end
    end

    if atWar then
        UI.cmbSummaryLbl.Text = string.format("PERANG (%d musuh) | Dipilih Siap: %d launcher (%d rudal)",
            #ctx.warEnemies, ctx.cmbFiltReady, ctx.cmbFiltShots)
        UI.cmbSummaryLbl.TextColor3 = C.bad
    else
        local wm = tostring(Workspace:GetAttribute("WarMode") or "PvP")
        local lockTag = (wm == "Wars")
            and (S.warStateMobilising and "MOBILISING" or "DAMAI (Wars)")
            or (LocalPlayer:GetAttribute("PvpEnabled") == true and "PvP ON (Belum Ada Musuh)" or "DAMAI (PvP OFF)")
        UI.cmbSummaryLbl.Text = string.format("%s | Dipilih: %d rudal (Total siap: %d/%d)",
            lockTag, ctx.cmbFiltShots, ctx.cmbReadyShots, ctx.cmbOwned)
        UI.cmbSummaryLbl.TextColor3 = S.warStateMobilising and C.warn or C.good
    end

    UI.cmbFireBtn.Text = atWar and string.format("FIRE VOLLEY (%d Rudal)", ctx.cmbFiltShots)
        or string.format("TERKUNCI (Damai | Dipilih: %d)", ctx.cmbFiltShots)
    UI.cmbFireBtn.BackgroundColor3 = (atWar and ctx.cmbFiltShots > 0) and C.bad or C.cardAlt
    UI.cmbAutoBtn.Text = "Auto-Fire Perang: " .. (S.cmbAutoEnabled and "ON" or "OFF")
    UI.cmbAutoBtn.BackgroundColor3 = S.cmbAutoEnabled and (atWar and C.bad or C.good) or C.cardAlt
    UI.cmbEnemyBtn.Text = atWar and ("Target: " .. targetName) or "Target: (Belum Perang)"
    UI.cmbPrioBtn.Text = (S.cmbPriorityMode == "staged") and "Prioritas: Gudang -> Pabrik -> Ind"
        or ((S.cmbPriorityMode == "power") and "Prioritas: Power & Water"
        or ((S.cmbPriorityMode == "spread") and "Prioritas: Sebar Merata" or "Prioritas: AD/Mil -> Power"))
    UI.cmbFilterBtn.Text = F.getFilterButtonSummary(ctx.cmbGroups) .. (S.cmbDropdownOpen and " â–²" or " â–¼")
    UI.cmbFilterBtn.BackgroundColor3 = S.cmbDropdownOpen and C.accent or C.cardAlt
    UI.cmbSpreadBtn.Text = "Sebar Target: " .. tostring(S.cmbSpreadStuds) .. " studs"

    local srbmG = ctx.cmbGroups and ctx.cmbGroups["SRBMLauncher"]
    local srbmReadyCnt = srbmG and srbmG.ready or 0
    if UI.cmbHarassBtn then
        UI.cmbHarassBtn.Text = "Harass Mainland SRBM: " .. (S.cmbHarassMainland and "ON" or "OFF")
        UI.cmbHarassBtn.BackgroundColor3 = S.cmbHarassMainland and C.good or C.cardAlt
    end
    if UI.cmbHarassOnceBtn then
        UI.cmbHarassOnceBtn.Text = string.format("Volley SRBM Mainland (%d siap)", srbmReadyCnt)
        UI.cmbHarassOnceBtn.BackgroundColor3 = (srbmReadyCnt > 0) and C.warn or C.cardAlt
    end

    local droneReadyCnt = 0
    if ctx.cmbGroups then
        for tpl, dg in pairs(ctx.cmbGroups) do
            if D.DRONE_LAUNCHERS[tpl] then
                droneReadyCnt = droneReadyCnt + (dg.ready or 0)
            end
        end
    end
    if UI.cmbHarassDroneBtn then
        UI.cmbHarassDroneBtn.Text = "Harass Mainland Drone: " .. (S.cmbHarassDrone and "ON" or "OFF")
        UI.cmbHarassDroneBtn.BackgroundColor3 = S.cmbHarassDrone and C.good or C.cardAlt
    end
    if UI.cmbHarassDroneOnceBtn then
        UI.cmbHarassDroneOnceBtn.Text = string.format("Volley Drone Mainland (%d siap)", droneReadyCnt)
        UI.cmbHarassDroneOnceBtn.BackgroundColor3 = (droneReadyCnt > 0) and Color3.fromRGB(217, 119, 6) or C.cardAlt
    end

    -- Render Dropdown Panel (jika terbuka)
    UI.cmbDropdownPanel.Visible = S.cmbDropdownOpen
    if S.cmbDropdownOpen then
        UI.cmbDdAllBtn.BackgroundColor3 = (S.cmbSelectMode == "all") and C.accent or C.cardAlt
        UI.cmbDdDroneBtn.BackgroundColor3 = (S.cmbSelectMode == "drone") and C.accent or C.cardAlt
        UI.cmbDdMissileBtn.BackgroundColor3 = (S.cmbSelectMode == "missile") and C.accent or C.cardAlt
        UI.cmbDdOwnedBtn.Text = S.cmbDropdownOnlyOwned
            and "Tampil: Yg Dipunya Saja (Termurah -> Termahal)"
            or "Tampil: Semua Tipe (Termurah -> Termahal)"
        UI.cmbDdOwnedBtn.BackgroundColor3 = S.cmbDropdownOnlyOwned and C.good or C.card

        local prevDdScrollY = UI.cmbDropdownScroll.CanvasPosition.Y
        F.clearScroll(UI.cmbDropdownScroll)
        local drones, missiles = F.getWeaponCatalogLists(ctx.cmbGroups)
        local ddIdx = 0

        local function addDdHeader(title, col)
            ddIdx = ddIdx + 1
            local h = F.make("TextLabel", {
                LayoutOrder = ddIdx, Size = UDim2.new(1, -6, 0, 20), BackgroundTransparency = 1,
                Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = col,
                TextXAlignment = Enum.TextXAlignment.Left, Text = title, ZIndex = 32,
            }, UI.cmbDropdownScroll)
            return h
        end

        local function addDdSection(title, col, items)
            local shownItems = {}
            for _, it in ipairs(items) do
                if not S.cmbDropdownOnlyOwned or it.owned > 0 then
                    table.insert(shownItems, it)
                end
            end
            if #shownItems == 0 then return end
            addDdHeader(title, col)
            for _, it in ipairs(shownItems) do
                ddIdx = ddIdx + 1
                local checked = F.matchesWeaponFilter(it.tpl, it.isMobile)
                local bg = checked and Color3.fromRGB(30, 58, 95) or C.card
                local b = F.makeBtn(UI.cmbDropdownScroll, "", UDim2.fromOffset(0, 0), UDim2.new(1, -6, 0, 26), bg, 11)
                b.LayoutOrder = ddIdx
                b.ZIndex = 32
                F.addStroke(b, checked and C.accent or C.border, 1, checked and 0.2 or 0.65)

                local leftLbl = F.make("TextLabel", {
                    BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -155, 1, 0),
                    Font = checked and Enum.Font.GothamBold or Enum.Font.Gotham, TextSize = 11,
                    TextColor3 = (it.owned > 0) and C.text or C.muted,
                    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = string.format("[%s] %s", checked and "✓" or " ", it.name), ZIndex = 33,
                }, b)
                local _ = leftLbl
                F.make("TextLabel", {
                    BackgroundTransparency = 1, Position = UDim2.new(1, -148, 0, 0), Size = UDim2.fromOffset(140, 26),
                    Font = Enum.Font.GothamMedium, TextSize = 10,
                    TextColor3 = (it.ready > 0) and C.good or ((it.owned > 0) and C.warn or C.muted),
                    TextXAlignment = Enum.TextXAlignment.Right,
                    Text = string.format("$%s | Siap:%d", F.commas(it.cost), it.shots), ZIndex = 33,
                }, b)

                b.MouseButton1Click:Connect(function()
                    -- Jika sebelumnya bukan custom, salin set aktif dulu lalu toggle item ini
                    if S.cmbSelectMode ~= "custom" then
                        local newSet = {}
                        local dAll, mAll = F.getWeaponCatalogLists(ctx.cmbGroups)
                        for _, x in ipairs(dAll) do if F.matchesWeaponFilter(x.tpl, x.isMobile) then newSet[x.tpl] = true end end
                        for _, x in ipairs(mAll) do if F.matchesWeaponFilter(x.tpl, x.isMobile) then newSet[x.tpl] = true end end
                        S.cmbSelectedSet = newSet
                        S.cmbSelectMode = "custom"
                    end
                    S.cmbSelectedSet[it.tpl] = not (S.cmbSelectedSet[it.tpl] == true)
                    if not S.cmbSelectedSet[it.tpl] then S.cmbSelectedSet[it.tpl] = nil end
                    F.safeRender()
                end)
            end
        end

        addDdSection("--- DRONE (Termurah -> Termahal) ---", C.warn, drones)
        addDdSection("--- MISIL & ROKET (Termurah -> Termahal) ---", C.bad, missiles)
        if ddIdx == 0 then
            ddIdx = ddIdx + 1
            F.make("TextLabel", {
                LayoutOrder = ddIdx, Size = UDim2.new(1, -6, 0, 32), BackgroundTransparency = 1,
                Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.muted, ZIndex = 32,
                Text = "Tidak ada item yang cocok dengan filter.",
            }, UI.cmbDropdownScroll)
        end
        task.defer(function()
            if UI.cmbDropdownScroll and UI.cmbDropdownScroll.Parent then
                UI.cmbDropdownScroll.CanvasPosition = Vector2.new(0, prevDdScrollY)
            end
        end)
    end

    F.clearScroll(UI.cmbListFrame)
    local orderIdx = 0

    if atWar then
        for _, e in ipairs(ctx.warEnemies) do
            orderIdx = orderIdx + 1
            local _, bCount, stInfo = F.collectEnemyTargets({e}, S.cmbPriorityMode, S.cmbSpreadStuds, 1)
            local row = F.make("Frame", {
                LayoutOrder = orderIdx, Size = UDim2.new(1, -6, 0, 52),
                BackgroundColor3 = Color3.fromRGB(48, 20, 26), BorderSizePixel = 0,
            }, UI.cmbListFrame)
            F.addCorner(row, 8)
            F.addStroke(row, C.bad, 1, 0.25)

            local lockTag = (stInfo and stInfo.activeStage > 0) and ("  |  LOCK: " .. stInfo.stageName) or ""
            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -180, 0, 18),
                Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                Text = "[MUSUH] " .. e.name .. lockTag,
            }, row)
            local detailTxt = (stInfo and bCount > 0)
                and string.format("Gudang Mil: %d | Pabrik Mil: %d | Industri: %d | Lain: %d", stInfo.s1, stInfo.s2, stInfo.s3, stInfo.s4)
                or string.format("Bangunan ter-stream: %d | Plot: %s (otomatis stream saat tembak)", bCount, e.plot and "Ketemu" or "Belum")
            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 26), Size = UDim2.new(1, -180, 0, 16),
                Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = (stInfo and (stInfo.s1 > 0 or stInfo.s2 > 0)) and C.warn or C.muted,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                Text = detailTxt,
            }, row)
            if e.plot then
                local focB = F.makeBtn(row, "Fokus Plot", UDim2.new(1, -166, 0.5, -11), UDim2.fromOffset(80, 22), C.cardAlt, 10)
                focB.MouseButton1Click:Connect(function() F.focusPosition(e.plot.Position) end)
            end
            local pickB = F.makeBtn(row, (S.cmbTargetEnemyId == e.userId) and "Dipilih" or "Lock",
                UDim2.new(1, -80, 0.5, -11), UDim2.fromOffset(72, 22),
                (S.cmbTargetEnemyId == e.userId) and C.bad or C.accent, 10)
            pickB.MouseButton1Click:Connect(function()
                S.cmbTargetEnemyId = (S.cmbTargetEnemyId == e.userId) and 0 or e.userId
                F.safeRender()
            end)
        end
    end

    local groupList = {}
    for _, g in pairs(ctx.cmbGroups) do table.insert(groupList, g) end
    -- Urutkan dari Drone (Termurah -> Termahal) lalu Misil (Termurah -> Termahal)
    table.sort(groupList, function(a, b)
        if a.isDrone ~= b.isDrone then return a.isDrone end
        if (a.cost or 0) ~= (b.cost or 0) then return (a.cost or 0) < (b.cost or 0) end
        return a.name < b.name
    end)

    if #groupList == 0 then
        orderIdx = orderIdx + 1
        F.make("TextLabel", {
            LayoutOrder = orderIdx, Size = UDim2.new(1, -6, 0, 46), BackgroundTransparency = 1,
            Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.muted,
            Text = "Belum ada Missile Launcher / Drone Launcher darat di kotamu.",
        }, UI.cmbListFrame)
        return
    end

    for _, g in ipairs(groupList) do
        orderIdx = orderIdx + 1
        local selected = F.matchesWeaponFilter(g.tpl, g.isMobile)
        local row = F.make("Frame", {
            LayoutOrder = orderIdx, Size = UDim2.new(1, -6, 0, 52),
            BackgroundColor3 = (orderIdx % 2 == 1) and C.card or C.cardAlt, BorderSizePixel = 0,
        }, UI.cmbListFrame)
        F.addCorner(row, 8)
        F.addStroke(row, (selected and g.ready > 0) and C.good or (selected and C.accent or C.border), 1, (g.ready > 0) and 0.45 or 0.65)

        F.make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -186, 0, 18),
            Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = selected and C.text or C.muted,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            Text = string.format("%s%s  x%d  ($%s)%s", selected and "[âœ“] " or "[ ] ", g.name, g.total, F.commas(g.cost or 0), g.isDrone and " [Drone]" or ""),
        }, row)
        F.make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 26), Size = UDim2.new(1, -186, 0, 16),
            Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = (g.ready > 0) and C.good or C.muted,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = string.format("Siap: %d/%d (%d rudal)  |  Reload: %d  |  Habis stok: %d",
                g.ready, g.total, g.shots, g.reloading, g.noStock),
        }, row)

        -- Tombol pilih/centang langsung (bisa diatur kapan saja, saat damai maupun perang!)
        local selOneB = F.makeBtn(row, selected and "âœ“ Pilih" or "Off",
            UDim2.new(1, -176, 0.5, -12), UDim2.fromOffset(58, 24),
            selected and C.accent or C.cardAlt, 10)
        selOneB.MouseButton1Click:Connect(function()
            if S.cmbSelectMode ~= "custom" then
                local newSet = {}
                local dAll, mAll = F.getWeaponCatalogLists(ctx.cmbGroups)
                for _, x in ipairs(dAll) do if F.matchesWeaponFilter(x.tpl, x.isMobile) then newSet[x.tpl] = true end end
                for _, x in ipairs(mAll) do if F.matchesWeaponFilter(x.tpl, x.isMobile) then newSet[x.tpl] = true end end
                S.cmbSelectedSet = newSet
                S.cmbSelectMode = "custom"
            end
            S.cmbSelectedSet[g.tpl] = not (S.cmbSelectedSet[g.tpl] == true)
            if not S.cmbSelectedSet[g.tpl] then S.cmbSelectedSet[g.tpl] = nil end
            F.setCmbStatus((S.cmbSelectedSet[g.tpl] and "Dipilih: " or "Dilepas: ") .. g.name .. " (siap untuk perang).", C.accent)
            F.safeRender()
        end)

        local fireOneB = F.makeBtn(row, (atWar and g.ready > 0) and ("Fire (" .. g.shots .. ")") or ("Siap: " .. g.shots),
            UDim2.new(1, -112, 0.5, -12), UDim2.fromOffset(104, 24),
            (atWar and g.ready > 0) and C.bad or C.cardAlt, 11)
        fireOneB.MouseButton1Click:Connect(function() F.fireCombatVolley(g.tpl, false) end)
    end
end

function F.renderBrokenTab(ctx)
    UI.brkSummaryLbl.Text = (#ctx.brokenEntries > 0)
        and string.format("Ditemukan %d bangunan bermasalah (%d bisa repair)", #ctx.brokenEntries, ctx.repCount)
        or "AMAN! Tidak ada bangunan hancur / rusak."
    UI.brkSummaryLbl.TextColor3 = (#ctx.brokenEntries > 0) and C.bad or C.good
    UI.repairAllBtn.Text = (ctx.repCount > 0) and ("Repair ALL $" .. F.commas(ctx.repCost)) or "Tidak Ada Repair"
    UI.repairAllBtn.BackgroundColor3 = (ctx.repCount > 0) and C.good or C.cardAlt
    UI.espBtn.Text = "ESP Merah: " .. (S.espEnabled and "ON" or "OFF")
    UI.espBtn.BackgroundColor3 = S.espEnabled and C.bad or C.cardAlt
    UI.autoRepairBtn.Text = "Auto-Repair: " .. (S.autoRepairEnabled and "ON" or "OFF")
    UI.autoRepairBtn.BackgroundColor3 = S.autoRepairEnabled and C.good or C.cardAlt

    F.clearScroll(UI.brkListFrame)
    if #ctx.brokenEntries == 0 then
        F.make("TextLabel", {
            Size = UDim2.new(1, -6, 0, 50), BackgroundTransparency = 1, Font = Enum.Font.GothamBold,
            TextSize = 13, TextColor3 = C.good, Text = "Semua bangunanmu utuh!",
        }, UI.brkListFrame)
        return
    end

    for idx, e in ipairs(ctx.brokenEntries) do
        local row = F.make("Frame", {
            LayoutOrder = idx, Size = UDim2.new(1, -6, 0, 62),
            BackgroundColor3 = (idx % 2 == 1) and C.card or C.cardAlt, BorderSizePixel = 0,
        }, UI.brkListFrame)
        F.addCorner(row, 8)
        F.addStroke(row, (e.kind == "Destroyed" or e.kind == "BridgeDown") and C.bad or C.warn, 1, 0.35)

        F.make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -135, 0, 18),
            Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.text,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = e.name,
        }, row)
        F.make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.new(1, -130, 0, 5), Size = UDim2.fromOffset(120, 18),
            Font = Enum.Font.GothamBold, TextSize = 11,
            TextColor3 = (e.kind == "Destroyed" or e.kind == "BridgeDown") and C.bad or C.warn,
            TextXAlignment = Enum.TextXAlignment.Right, Text = e.label,
        }, row)
        F.make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -20, 0, 14),
            Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left,
            Text = "Posisi: " .. e.posStr .. (e.cost > 0 and ("  |  Biaya Repair: $" .. F.commas(e.cost)) or ""),
        }, row)

        local focusB = F.makeBtn(row, "Fokus Kamera", UDim2.fromOffset(10, 39), UDim2.fromOffset(120, 20), C.accent, 11)
        focusB.MouseButton1Click:Connect(function() F.focusCameraOn(e.model) end)
        if e.canRepair then
            local repB = F.makeBtn(row, "Repair $" .. F.commas(e.cost), UDim2.fromOffset(138, 39), UDim2.fromOffset(145, 20), C.good, 11)
            repB.MouseButton1Click:Connect(function()
                if e.kind == "BridgeDown" and R.RepairBridge then R.RepairBridge:FireServer(e.model)
                elseif R.RepairBuilding then R.RepairBuilding:FireServer(e.model) end
                task.delay(0.4, function() if S.alive then F.safeRender() end end)
            end)
        end
    end
end

function F.renderAirTab(ctx)
    local isStrike = (S.airSubTab == "strike")
    UI.airStrikeWrap.Visible = isStrike
    UI.airLoadoutWrap.Visible = not isStrike
    UI.airSubStrikeBtn.BackgroundColor3 = isStrike and C.bad or C.card
    UI.airSubLoadoutBtn.BackgroundColor3 = (not isStrike) and C.purple or C.card

    local okAirTab, errAirTab = pcall(function()
    if isStrike then
        local targets, mlCnt, plCnt, airCnt, unitCnt, bldCnt = F.scanAirTargets(ctx.warEnemies, S.airZoneMode, S.airTargetMode)
        UI.airSummaryLbl.Text = string.format("Pesawat Siap: %d/%d | Target: %d (Mainland:%d, Plot:%d)",
            ctx.airReady, ctx.airOwned, #targets, mlCnt, plCnt)
        UI.airSummaryLbl.TextColor3 = (#targets > 0 and ctx.airReady > 0) and C.bad or C.text

        UI.airFireBtn.Text = (#targets > 0 and ctx.airReady > 0)
            and string.format("SERANG (%d Pesawat -> %d Target)", ctx.airReady, #targets)
            or "SERANG SEKARANG"
        UI.airFireBtn.BackgroundColor3 = (#targets > 0 and ctx.airReady > 0) and C.bad or C.cardAlt
        UI.airAutoBtn.Text = "Auto-Strike: " .. (S.airAutoStrike and "ON" or "OFF")
        UI.airAutoBtn.BackgroundColor3 = S.airAutoStrike and C.bad or C.cardAlt
        UI.airZoneBtn.Text = (S.airZoneMode == "mainland") and "Zona: Mainland Saja"
            or (S.airZoneMode == "plot") and "Zona: Plot Perang Saja" or "Zona: Mainland + Plot"
        UI.airTargetBtn.Text = (S.airTargetMode == "units") and "Target: Unit Musuh Saja"
            or (S.airTargetMode == "air") and "Target: Pesawat Musuh Saja" or "Target: Unit + Bangunan Plot"
        UI.airWeaponBtn.Text = (S.airWeaponMode == "standoff") and "Senjata: Standoff (ALBM/Glide)"
            or (S.airWeaponMode == "bomb") and "Senjata: Bom & Glide Saja"
            or (S.airWeaponMode == "gun") and "Senjata: Hellfire & Gun Saja" or "Senjata: Otomatis (Standoff dulu)"
        UI.airAutoRtbBtn.Text = "Auto-RTB Habis: " .. (S.airAutoRtb and "ON" or "OFF")
        UI.airAutoRtbBtn.BackgroundColor3 = S.airAutoRtb and C.good or C.cardAlt
        UI.airMainlandPatrolBtn.Text = "Mainland Patrol (Pantai + Dalam): " .. (S.airMainlandPatrol and "ON" or "OFF")
        UI.airMainlandPatrolBtn.BackgroundColor3 = S.airMainlandPatrol and C.good or C.cardAlt

        F.clearScroll(UI.airListFrame)
        local orderIdx = 0

        -- Ringkasan target terdeteksi
        if #targets > 0 then
            orderIdx = orderIdx + 1
            local tRow = F.make("Frame", {
                LayoutOrder = orderIdx, Size = UDim2.new(1, -6, 0, 46),
                BackgroundColor3 = Color3.fromRGB(48, 20, 26), BorderSizePixel = 0,
            }, UI.airListFrame)
            F.addCorner(tRow, 8)
            F.addStroke(tRow, C.bad, 1, 0.25)
            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -100, 0, 18),
                Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
                Text = string.format("[TARGET MUSUH] Total: %d (Udara:%d | Unit:%d | Gedung:%d)", #targets, airCnt, unitCnt, bldCnt),
            }, tRow)
            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -100, 0, 16),
                Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = string.format("Prioritas #1: %s [%s]", targets[1].label, targets[1].zone == "mainland" and "Mainland" or "Plot"),
            }, tRow)
            local focT = F.makeBtn(tRow, "Fokus #1", UDim2.new(1, -86, 0.5, -11), UDim2.fromOffset(78, 22), C.accent, 10)
            local firstPos = targets[1].pos
            focT.MouseButton1Click:Connect(function() F.focusPosition(firstPos) end)
        end

        local list = {}
        for _, g in pairs(ctx.airGroups) do
            if g.isCombat then table.insert(list, g) end
        end
        table.sort(list, function(a, b)
            if (a.ready > 0) ~= (b.ready > 0) then return a.ready > 0 end
            return a.name < b.name
        end)

        if #list == 0 then
            orderIdx = orderIdx + 1
            F.make("TextLabel", {
                LayoutOrder = orderIdx, Size = UDim2.new(1, -6, 0, 46), BackgroundTransparency = 1,
                Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.muted,
                Text = "Belum ada pesawat / helikopter tempur milikmu di map (spawn di bandara / Wasp).",
            }, UI.airListFrame)
            return
        end

        for _, g in ipairs(list) do
            orderIdx = orderIdx + 1
            local row = F.make("Frame", {
                LayoutOrder = orderIdx, Size = UDim2.new(1, -6, 0, 58),
                BackgroundColor3 = (orderIdx % 2 == 1) and C.card or C.cardAlt, BorderSizePixel = 0,
            }, UI.airListFrame)
            F.addCorner(row, 8)
            F.addStroke(row, (g.ready > 0) and C.good or C.border, 1, (g.ready > 0) and 0.45 or 0.6)

            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -180, 0, 18),
                Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                Text = string.format("%s  x%d  (Siap:%d | Parkir:%d | Terbang:%d)", g.name, g.total, g.ready, g.parked, g.flying),
            }, row)

            local ammoParts = {}
            if g.albm > 0 then table.insert(ammoParts, "ALBM:" .. g.albm) end
            if g.cruise > 0 then table.insert(ammoParts, "Cruise:" .. g.cruise) end
            if g.glide > 0 then table.insert(ammoParts, "Glide:" .. g.glide) end
            if g.bomb > 0 then table.insert(ammoParts, "Bom:" .. g.bomb) end
            if g.aa > 0 then table.insert(ammoParts, "AA:" .. g.aa) end
            if g.hellfire > 0 then table.insert(ammoParts, "HF:" .. g.hellfire) end
            if g.torpedo > 0 then table.insert(ammoParts, "Torp:" .. g.torpedo) end
            if g.gun > 0 then table.insert(ammoParts, "Gun:" .. g.gun) end
            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 26), Size = UDim2.new(1, -180, 0, 26),
                Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = (#ammoParts > 0) and C.good or C.warn,
                TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
                Text = (#ammoParts > 0) and ("Amunisi: " .. table.concat(ammoParts, " | ")) or "Amunisi kosong (perlu RTB isi ulang)",
            }, row)

            local atkB = F.makeBtn(row, "Serang", UDim2.new(1, -158, 0.5, -12), UDim2.fromOffset(80, 24),
                (g.ready > 0 and #targets > 0) and C.bad or C.cardAlt, 11)
            atkB.MouseButton1Click:Connect(function() F.fireAirStrike(g.kindId, false) end)

            local rtbB = F.makeBtn(row, "RTB", UDim2.new(1, -72, 0.5, -12), UDim2.fromOffset(64, 24),
                (g.flying > 0) and Color3.fromRGB(180, 83, 9) or C.cardAlt, 11)
            rtbB.MouseButton1Click:Connect(function() F.rtbAircraft(g.kindId, false) end)
        end
        UI.airListFrame.CanvasSize = UDim2.fromOffset(0, math.max(orderIdx * 64 + 16, 48))
    else
        -- Sub-tab 2: Loadout Massal
        local kindId = S.airLoadoutKind or "F15E"
        local g = (ctx and ctx.airGroups) and ctx.airGroups[kindId] or nil
        local spec = nil
        if R.HeliKinds and R.HeliKinds.Find then
            local okSp, spVal = pcall(R.HeliKinds.Find, kindId)
            if okSp then spec = spVal end
        end
        local kindName = (g and g.name) or (spec and spec.name) or kindId
        local totalK = g and g.total or 0
        local parkedK = g and g.parked or 0

        UI.airLdSummaryLbl.Text = string.format("Tipe: %s | Total: %d | Parkir (Siap Setting): %d | Terbang: %d",
            kindName, totalK, parkedK, totalK - parkedK)
        UI.airLdKindBtn.Text = "Tipe Jet: " .. kindName
        UI.airLdPresetAlbmBtn.BackgroundColor3 = (kindId == "F35B") and C.bad or C.cardAlt
        UI.airLdPresetCruiseBtn.BackgroundColor3 = (kindId == "F35B") and Color3.fromRGB(185, 28, 28) or C.cardAlt
        UI.airLdApplyCopyBtn.Text = (S.airCopiedLoadout and S.airCopiedKind == kindId)
            and ("Apply Copy (" .. kindId .. ") -> Semua Parkir")
            or "Apply Copy ke Semua Parkir"
        UI.airLdApplyCopyBtn.BackgroundColor3 = (S.airCopiedLoadout and S.airCopiedKind == kindId and parkedK > 0) and C.good or C.cardAlt

        F.clearScroll(UI.airLoadoutListFrame)
        local ldOrd = 0
        local ldHeight = 12

        -- Bagian 1: Kartu Preset Rekomendasi 1-Klik untuk SEMUA Tipe Pesawat
        ldOrd = ldOrd + 1
        ldHeight = ldHeight + 24
        F.make("TextLabel", {
            LayoutOrder = ldOrd, Size = UDim2.new(1, -6, 0, 18), BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.good,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = "--- PRESET REKOMENDASI SEMUA PESAWAT (1-KLIK PER TIPE) ---",
        }, UI.airLoadoutListFrame)

        local allJetIds = F.getAllLoadoutJetIds()
        for _, jId in ipairs(allJetIds) do
            ldOrd = ldOrd + 1
            ldHeight = ldHeight + 58
            local jg = (ctx and ctx.airGroups) and ctx.airGroups[jId] or nil
            local jSpec = nil
            if R.HeliKinds and R.HeliKinds.Find then
                local okJs, jsVal = pcall(R.HeliKinds.Find, jId)
                if okJs then jSpec = jsVal end
            end
            local jName = (jg and jg.name) or (jSpec and jSpec.name) or jId
            local jTot = jg and jg.total or 0
            local jPark = jg and jg.parked or 0
            local okBp, bestEnc = pcall(F.buildJetPresetLoadout, jId, "best")
            if not okBp then bestEnc = nil end
            local bestDesc = bestEnc and F.describeLoadout(bestEnc) or "-"
            local isSel = (jId == kindId)

            local pRow = F.make("Frame", {
                LayoutOrder = ldOrd, Size = UDim2.new(1, -6, 0, 52),
                BackgroundColor3 = isSel and Color3.fromRGB(28, 38, 58) or C.card, BorderSizePixel = 0,
            }, UI.airLoadoutListFrame)
            F.addCorner(pRow, 8)
            F.addStroke(pRow, isSel and C.accent or (jPark > 0 and C.good or C.border), isSel and 1.5 or 1, isSel and 0.15 or 0.55)

            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -206, 0, 17),
                Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = jTot > 0 and C.text or C.muted,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                Text = string.format("%s  |  Parkir: %d / Total: %d", jName, jPark, jTot),
            }, pRow)
            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 22), Size = UDim2.new(1, -206, 0, 26),
                Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.muted,
                TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
                Text = "Terbaik: " .. bestDesc,
            }, pRow)

            local bBest = F.makeBtn(pRow, "Terbaik", UDim2.new(1, -196, 0.5, -11), UDim2.fromOffset(60, 22), jPark > 0 and C.good or C.cardAlt, 10)
            bBest.MouseButton1Click:Connect(function()
                S.airLoadoutKind = jId
                local enc, errMsg = F.buildJetPresetLoadout(jId, "best")
                if not enc then F.setAirStatus(tostring(errMsg), C.bad); return end
                F.applyBulkLoadout(jId, enc, "Terbaik (" .. jId .. ")")
            end)

            local bEco = F.makeBtn(pRow, "Hemat", UDim2.new(1, -132, 0.5, -11), UDim2.fromOffset(60, 22), jPark > 0 and C.accent or C.cardAlt, 10)
            bEco.MouseButton1Click:Connect(function()
                S.airLoadoutKind = jId
                local enc, errMsg = F.buildJetPresetLoadout(jId, "eco")
                if not enc then F.setAirStatus(tostring(errMsg), C.bad); return end
                F.applyBulkLoadout(jId, enc, "Hemat 0-Stok (" .. jId .. ")")
            end)

            local bPat = F.makeBtn(pRow, "Patrol", UDim2.new(1, -68, 0.5, -11), UDim2.fromOffset(60, 22), jPark > 0 and C.purple or C.cardAlt, 10)
            bPat.MouseButton1Click:Connect(function()
                S.airLoadoutKind = jId
                local enc, errMsg = F.buildJetPresetLoadout(jId, "patrol")
                if not enc then F.setAirStatus(tostring(errMsg), C.bad); return end
                F.applyBulkLoadout(jId, enc, "Patrol (" .. jId .. ")")
            end)
        end

        -- Bagian 2: Daftar Unit Individual Tipe Terpilih (Copy & Fokus 100% utuh)
        ldOrd = ldOrd + 1
        ldHeight = ldHeight + 24
        F.make("TextLabel", {
            LayoutOrder = ldOrd, Size = UDim2.new(1, -6, 0, 18), BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.accent,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = string.format("--- DAFTAR UNIT: %s (%d unit) ---", kindName, totalK),
        }, UI.airLoadoutListFrame)

        if not g or #g.units == 0 then
            ldOrd = ldOrd + 1
            ldHeight = ldHeight + 40
            F.make("TextLabel", {
                LayoutOrder = ldOrd, Size = UDim2.new(1, -6, 0, 34), BackgroundTransparency = 1, Font = Enum.Font.Gotham,
                TextSize = 11, TextColor3 = C.muted,
                Text = "Belum ada jet tipe " .. kindName .. ". Klik 'Tipe Jet' atau tombol preset pada tipe pesawat yang kamu punya.",
            }, UI.airLoadoutListFrame)
        else
            for idx, ac in ipairs(g.units) do
                ldOrd = ldOrd + 1
                ldHeight = ldHeight + 62
                local row = F.make("Frame", {
                    LayoutOrder = ldOrd, Size = UDim2.new(1, -6, 0, 56),
                    BackgroundColor3 = (idx % 2 == 1) and C.card or C.cardAlt, BorderSizePixel = 0,
                }, UI.airLoadoutListFrame)
                F.addCorner(row, 8)
                F.addStroke(row, ac.isParked and C.purple or C.border, 1, ac.isParked and 0.4 or 0.6)

                local baseName = (ac.homeBase and ac.homeBase.Parent) and tostring(ac.homeBase:GetAttribute("UnitName") or ac.homeBase.Name) or "?"
                F.make("TextLabel", {
                    BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -155, 0, 18),
                    Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text,
                    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = string.format("#%d %s  [%s]  Spot:%s (%s)", idx, ac.name, ac.isParked and "PARKED" or ac.mode, tostring(ac.homeSpot or "?"), baseName),
                }, row)
                F.make("TextLabel", {
                    BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 25), Size = UDim2.new(1, -155, 0, 26),
                    Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.muted,
                    TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
                    Text = "Loadout: " .. F.describeLoadout(ac.loadout),
                }, row)

                local copyB = F.makeBtn(row, "Copy", UDim2.new(1, -142, 0.5, -11), UDim2.fromOffset(64, 22), C.accent, 10)
                copyB.MouseButton1Click:Connect(function()
                    if ac.loadout == "" then
                        F.setAirStatus("Jet #" .. idx .. " belum punya string JetLoadout.", C.warn)
                        return
                    end
                    S.airCopiedLoadout = ac.loadout
                    S.airCopiedKind = ac.kindId
                    F.setAirStatus("Copied loadout #" .. idx .. ": " .. F.describeLoadout(ac.loadout), C.good)
                    F.safeRender()
                end)

                local focB = F.makeBtn(row, "Fokus", UDim2.new(1, -72, 0.5, -11), UDim2.fromOffset(64, 22), C.cardAlt, 10)
                focB.MouseButton1Click:Connect(function() F.focusCameraOn(ac.model) end)
            end
        end
        UI.airLoadoutListFrame.CanvasSize = UDim2.fromOffset(0, math.max(ldHeight + 12, 80))
    end
    end)
    if not okAirTab then
        F.setAirStatus("AirRenderErr: " .. tostring(errAirTab), C.bad)
        warn("[BNC_AllInOne] AirRenderErr:", errAirTab)
    end
end

function F.renderAdTab(ctx)
    local needReload = ctx.adEmpty + ctx.adLow
    UI.adSummaryLbl.Text = string.format("AD: %d baterai | Interceptors: %s/%s | Kosong:%d | Mati:%d",
        ctx.adTotal, F.commas(ctx.adAmmo), F.commas(ctx.adMag), ctx.adEmpty, ctx.adDisabled)
    UI.adSummaryLbl.TextColor3 = (ctx.adEmpty > 0) and C.bad or ((needReload > 0) and C.warn or C.good)

    UI.adReloadAllBtn.Text = (needReload > 0)
        and string.format("Reload ALL Interceptors (%d butuh)", needReload)
        or "Reload ALL Interceptors (Penuh)"
    UI.adReloadAllBtn.BackgroundColor3 = (needReload > 0) and C.good or C.cardAlt
    UI.adAutoReloadBtn.Text = "Auto-Reload AD: " .. (S.adAutoReload and "ON" or "OFF")
    UI.adAutoReloadBtn.BackgroundColor3 = S.adAutoReload and C.good or C.cardAlt
    UI.adEnableAllBtn.Text = (ctx.adDisabled > 0) and ("Enable ALL (" .. ctx.adDisabled .. " mati)") or "Enable ALL Batteries"
    UI.adEnableAllBtn.BackgroundColor3 = (ctx.adDisabled > 0) and C.accent or C.cardAlt
    UI.adDisableAllBtn.Text = (ctx.adTotal - ctx.adDisabled > 0) and ("Disable ALL (" .. (ctx.adTotal - ctx.adDisabled) .. " aktif)") or "Disable ALL Batteries"
    UI.adDisableAllBtn.BackgroundColor3 = (ctx.adTotal - ctx.adDisabled > 0) and C.bad or C.cardAlt
    UI.adAutoModeBtn.Text = (S.adAutoMode == "any") and "Auto-Reload: Saat Berkurang (<100%)" or "Auto-Reload: Saat Kosong (0)"
    UI.adFilterBtn.Text = S.adOnlyNeeds and "Tampil: Kosong / Mati Saja" or "Tampil: Semua Baterai"

    F.clearScroll(UI.adListFrame)
    local list = {}
    for _, g in pairs(ctx.adGroups) do
        local needs = (g.empty > 0) or (g.low > 0) or (g.disabledCount > 0)
        if not S.adOnlyNeeds or needs then
            table.insert(list, g)
        end
    end
    table.sort(list, function(a, b)
        if (a.empty > 0) ~= (b.empty > 0) then return a.empty > 0 end
        if (a.disabledCount > 0) ~= (b.disabledCount > 0) then return a.disabledCount > 0 end
        if a.low ~= b.low then return a.low > b.low end
        return a.name < b.name
    end)

    if #list == 0 then
        F.make("TextLabel", {
            Size = UDim2.new(1, -6, 0, 50), BackgroundTransparency = 1, Font = Enum.Font.GothamBold,
            TextSize = 13, TextColor3 = (ctx.adTotal == 0) and C.muted or C.good,
            Text = (ctx.adTotal == 0)
                and "Belum ada baterai Air Defense (Iron Dome / Patriot / Arrow 3 / SAM) di kotamu."
                or "Semua baterai Air Defense aktif & penuh interceptors!",
        }, UI.adListFrame)
        return
    end

    for idx, g in ipairs(list) do
        local row = F.make("Frame", {
            LayoutOrder = idx, Size = UDim2.new(1, -6, 0, 62),
            BackgroundColor3 = (idx % 2 == 1) and C.card or C.cardAlt, BorderSizePixel = 0,
        }, UI.adListFrame)
        F.addCorner(row, 8)
        local strokeCol = (g.empty > 0) and C.bad or ((g.low > 0 or g.disabledCount > 0) and C.warn or C.good)
        F.addStroke(row, strokeCol, 1, 0.45)

        F.make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -145, 0, 18),
            Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            Text = string.format("%s  x%d", g.name, g.total),
        }, row)
        F.make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.new(1, -140, 0, 5), Size = UDim2.fromOffset(130, 18),
            Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = strokeCol,
            TextXAlignment = Enum.TextXAlignment.Right,
            Text = string.format("%s / %s", F.commas(g.ammoSum), F.commas(g.magSum)),
        }, row)
        F.make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 23), Size = UDim2.new(1, -20, 0, 14),
            Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.muted,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            Text = string.format("Aktif:%d | Mati:%d | Kosong:%d | Kurang:%d | Reloading:%d",
                g.enabledCount, g.disabledCount, g.empty, g.low, g.reloading),
        }, row)

        local bx = 10
        if g.disabledCount > 0 then
            local enB = F.makeBtn(row, "Enable (" .. g.disabledCount .. ")", UDim2.fromOffset(bx, 39), UDim2.fromOffset(96, 20), C.good, 10)
            enB.MouseButton1Click:Connect(function() F.setAirDefenseEnabled(g.key, true) end)
            bx = bx + 102
        end
        if g.enabledCount > 0 then
            local disB = F.makeBtn(row, "Disable (" .. g.enabledCount .. ")", UDim2.fromOffset(bx, 39), UDim2.fromOffset(98, 20), C.bad, 10)
            disB.MouseButton1Click:Connect(function() F.setAirDefenseEnabled(g.key, false) end)
            bx = bx + 104
        end
        if g.empty > 0 or g.low > 0 then
            local relB = F.makeBtn(row, "Reload ALL", UDim2.fromOffset(bx, 39), UDim2.fromOffset(82, 20), C.accent, 10)
            relB.MouseButton1Click:Connect(function() F.reloadAllInterceptors(false) end)
            bx = bx + 88
        end
        if g.sampleFocus then
            local focB = F.makeBtn(row, "Fokus", UDim2.fromOffset(bx, 39), UDim2.fromOffset(64, 20), C.cardAlt, 10)
            focB.MouseButton1Click:Connect(function() F.focusCameraOn(g.sampleFocus) end)
        end
    end
end

function F.renderRigTab(ctx)
    local rigs = ctx.rigZones or {}
    local ships = ctx.rigShips or {}
    local byModel = ctx.rigByModel or {}
    local ownedRigCount = ctx.rigOwnedCount or 0
    local activeRec = S.rigActiveShip and byModel[S.rigActiveShip] or nil
    local reliefRec = S.rigReliefShip and byModel[S.rigReliefShip] or nil

    local readyBackups = 0
    for _, sh in ipairs(ships) do
        if sh.canStartOrRelieve and sh.model ~= S.rigActiveShip then
            readyBackups = readyBackups + 1
        end
    end

    UI.rigSummaryLbl.Text = string.format("Oil Rig: %d/3 Dikuasai | Fase: %s | Kapal Siap Cadangan: %d",
        ownedRigCount, tostring(S.rigPhase), readyBackups)
    if activeRec then
        local relTxt = ""
        if reliefRec then
            local dRel = (reliefRec.pos and activeRec.pos) and (reliefRec.pos - activeRec.pos).Magnitude or 0
            relTxt = string.format(" | Pengganti: %s (%.0f st)", reliefRec.name, dRel)
        end
        UI.rigSubLbl.Text = string.format("Aktif: %s (HP %.0f%% | Msl:%d/%d | Torp:%d/%d)%s",
            activeRec.name, activeRec.hpPct * 100, activeRec.ord.ashmCur, activeRec.ord.ashmMax,
            activeRec.ord.aswCur, activeRec.ord.aswMax, relTxt)
        UI.rigSubLbl.TextColor3 = (activeRec.hpPct <= 0.50) and C.bad or C.good
    else
        UI.rigSubLbl.Text = "Aturan: 1 kapal terbaik | Rute pesisir plot | Handover HP<=50% / peluru+torpedo 0 | Auto-OFF jika tanpa pengganti"
        UI.rigSubLbl.TextColor3 = C.muted
    end

    UI.rigToggleBtn.Text = S.rigEnabled and "Rig Conquest: ON" or "Rig Conquest: OFF"
    UI.rigToggleBtn.BackgroundColor3 = S.rigEnabled and C.good or C.cardAlt
    UI.rigAutoRepBtn.Text = S.rigAutoRepair and "Auto-Repair Port: ON" or "Auto-Repair Port: OFF"
    UI.rigAutoRepBtn.BackgroundColor3 = S.rigAutoRepair and C.good or C.cardAlt
    UI.rigStatusLbl.Text = S.rigStatusText
    UI.rigStatusLbl.TextColor3 = S.rigStatusColor

    F.clearScroll(UI.rigListFrame)
    local orderIdx = 0

    -- Bagian 1: Status 3 Oil Rig
    orderIdx = orderIdx + 1
    F.make("TextLabel", {
        LayoutOrder = orderIdx, Size = UDim2.new(1, -6, 0, 18), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.accent,
        TextXAlignment = Enum.TextXAlignment.Left, Text = "--- 3 OIL RIG DI MAP (525 Oil/mnt per Rig) ---",
    }, UI.rigListFrame)

    if #rigs == 0 then
        orderIdx = orderIdx + 1
        F.make("TextLabel", {
            LayoutOrder = orderIdx, Size = UDim2.new(1, -6, 0, 26), BackgroundTransparency = 1,
            Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.muted,
            Text = "Oil Rig belum terdeteksi di Workspace.",
        }, UI.rigListFrame)
    else
        for _, z in ipairs(rigs) do
            orderIdx = orderIdx + 1
            local isTarget = (S.rigTargetZone == z.id)
            local stCol = z.isMine and C.good or (z.isContested and C.warn or (z.ownerId > 0 and C.bad or C.muted))
            local stText = z.isMine and "MILIK KITA"
                or (z.isContested and ("CONTESTED (" .. (z.ownerName ~= "" and z.ownerName or "Netral") .. ")")
                or (z.ownerId > 0 and ("MUSUH: " .. (z.ownerName ~= "" and z.ownerName or tostring(z.ownerId))) or "KOSONG"))
            local dStr = (z.pos and activeRec and activeRec.pos) and string.format(" | Jarak: %.0f studs", (z.pos - activeRec.pos).Magnitude)
                or (not z.pos and " | (Posisi belum termuat - geser kamera ke laut)" or "")

            local row = F.make("Frame", {
                LayoutOrder = orderIdx, Size = UDim2.new(1, -6, 0, 48),
                BackgroundColor3 = isTarget and Color3.fromRGB(28, 44, 68) or C.card, BorderSizePixel = 0,
            }, UI.rigListFrame)
            F.addCorner(row, 8)
            F.addStroke(row, isTarget and C.accent or stCol, isTarget and 1.5 or 1, isTarget and 0.1 or 0.45)

            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -150, 0, 18),
                Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text,
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = string.format("%s%s  (%s)", z.name, isTarget and "  [TARGET]" or "", z.id),
            }, row)
            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -150, 0, 16),
                Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = stCol,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                Text = stText .. dStr,
            }, row)

            local focBtn = F.makeBtn(row, "Fokus", UDim2.new(1, -138, 0.5, -12), UDim2.fromOffset(58, 24), z.pos and C.cardAlt or C.card, 10)
            focBtn.MouseButton1Click:Connect(function()
                if z.pos then F.focusPosition(z.pos)
                else F.setRigStatus(z.name .. " belum termuat di kamera (streamed out).", C.warn) end
            end)
            local tgtBtn = F.makeBtn(row, "Target", UDim2.new(1, -74, 0.5, -12), UDim2.fromOffset(66, 24), isTarget and C.accent or C.good, 10)
            tgtBtn.MouseButton1Click:Connect(function()
                S.rigManualZone = z.id
                S.rigTargetZone = z.id
                S.rigLastMoveAt = 0
                F.setRigStatus("Target prioritas diubah ke " .. z.name .. ".", C.accent)
                F.safeRender()
            end)
        end
    end

    -- Bagian 2: Daftar Armada Kapal Tempur (urut ranking terbaik)
    orderIdx = orderIdx + 1
    F.make("TextLabel", {
        LayoutOrder = orderIdx, Size = UDim2.new(1, -6, 0, 20), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.warn,
        TextXAlignment = Enum.TextXAlignment.Left, Text = string.format("--- ARMADA KAPAL KAMU (%d unit, urut Terbaik) ---", #ships),
    }, UI.rigListFrame)

    if #ships == 0 then
        orderIdx = orderIdx + 1
        F.make("TextLabel", {
            LayoutOrder = orderIdx, Size = UDim2.new(1, -6, 0, 28), BackgroundTransparency = 1,
            Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.muted,
            Text = "Belum ada kapal di Workspace.Ships. Bangun kapal di Naval Yard terlebih dahulu.",
        }, UI.rigListFrame)
    else
        for _, sh in ipairs(ships) do
            orderIdx = orderIdx + 1
            local isAct = (sh.model == S.rigActiveShip)
            local isRel = (sh.model == S.rigReliefShip)
            local tag = isAct and "[AKTIF]"
                or (isRel and "[PENGGANTI]"
                or (sh.rank <= 0 and "[NON-TEMPUR]"
                or (sh.destroyed and "[SUNK]"
                or (sh.repairing and "[REPAIR]"
                or (sh.readiness ~= "Active" and ("[" .. sh.readiness .. "]")
                or (not sh.hasAmmo and "[AMMO 0]"
                or (sh.hpPct <= 0.55 and "[LOW HP]" or "[SIAP]")))))))
            local col = isAct and C.good
                or (isRel and C.warn
                or (sh.canStartOrRelieve and C.accent or C.muted))

            local row = F.make("Frame", {
                LayoutOrder = orderIdx, Size = UDim2.new(1, -6, 0, 50),
                BackgroundColor3 = isAct and Color3.fromRGB(22, 48, 34) or (isRel and Color3.fromRGB(54, 40, 18) or C.card),
                BorderSizePixel = 0,
            }, UI.rigListFrame)
            F.addCorner(row, 8)
            F.addStroke(row, col, (isAct or isRel) and 1.5 or 1, (isAct or isRel) and 0.1 or 0.5)

            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -84, 0, 18),
                Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                Text = string.format("%s %s  (Rank %d)", tag, sh.name, sh.rank),
            }, row)
            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 25), Size = UDim2.new(1, -84, 0, 18),
                Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = (sh.hpPct <= 0.50 or not sh.hasAmmo) and C.bad or C.muted,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                Text = string.format("HP: %s/%s (%.0f%%) | Msl: %d/%d | Torp: %d/%d | %s",
                    F.commas(sh.hp), F.commas(sh.maxHp), sh.hpPct * 100,
                    sh.ord.ashmCur, sh.ord.ashmMax, sh.ord.aswCur, sh.ord.aswMax,
                    sh.order ~= "" and sh.order or "Idle"),
            }, row)

            local focBtn = F.makeBtn(row, "Fokus", UDim2.new(1, -72, 0.5, -12), UDim2.fromOffset(62, 24), C.cardAlt, 10)
            focBtn.MouseButton1Click:Connect(function() F.focusCameraOn(sh.model) end)
        end
    end
end

function F.renderLandTab(ctx)
    if UI.landHeliWrap then UI.landHeliWrap.Visible = (S.landSubTab == "heli") end
    if UI.landGroundWrap then UI.landGroundWrap.Visible = (S.landSubTab == "ground") end

    local sites = ctx.landSites or {}
    local helis = ctx.landHelis or {}
    local ownedCnt, totalCnt = ctx.landOwnedCount or 0, #sites

    if S.landSubTab == "ground" then
        local active100, totalMainland, plotUnits, hostiles = F.scanGroundUnits()
        local transports, escorts = F.scanMainlandNavalFleets()
        S.landGroundCount = #active100
        S.landGroundTotalMainland = totalMainland
        S.landGroundPlotCount = #plotUnits
        S.landGroundEnemyCount = #hostiles
        S.landTransportCount = #transports
        S.landEscortCount = #escorts

        local _, stTot = F.getTankStorageStock()
        S.landStorageStockTotal = stTot
        UI.landGroundSummaryLbl.Text = string.format("Mainland: %d/%d | Unit: %d/100 (Veh:%d Sq:%d) | Storage:%d | Transport:%d | Kawal:%d",
            ownedCnt, totalCnt, #active100, S.landGroundVehCount or 0, S.landGroundSqCount or 0, stTot, #transports, #escorts)
        local phCol = (S.landGroundPhase == "COMBAT") and C.bad
            or ((S.landGroundPhase == "RALLY") and C.warn
            or ((S.landGroundPhase == "ASSAULT") and C.purple
            or ((S.landGroundPhase == "CAPTURE" or S.landGroundPhase == "PATROL") and C.good or C.accent)))
        local diagStr = (S.landLastOrderDiag ~= "" and ("  |  " .. S.landLastOrderDiag) or "")
        UI.landGroundPhaseLbl.Text = string.format("Fase: %s  |  Target: %s  |  Rally: %d%%  |  Musuh: %d%s",
            tostring(S.landGroundPhase),
            (S.landGroundTargetName ~= "" and S.landGroundTargetName or "-"),
            S.landGroundRallyPct or 0,
            #hostiles, diagStr)
        UI.landGroundPhaseLbl.TextColor3 = phCol
        UI.landGroundStatusLbl.Text = S.landGroundStatusText
        UI.landGroundStatusLbl.TextColor3 = S.landGroundStatusColor

        F.clearScroll(UI.landGroundListFrame)
        local gOrder = 0
        local allied = F.getAlliedUserMap()

        -- Bagian 1: Prioritas Target Mainland (Titik Musuh / Contested / Uncaptured)
        local enemySites, uncapSites = {}, {}
        for _, s in ipairs(sites) do
            if s.pos then
                local isEnemyOwned = (s.ownerId > 0 and not s.isMine and not allied[s.ownerId])
                if s.isContested or isEnemyOwned then
                    table.insert(enemySites, s)
                elseif not s.isMine then
                    table.insert(uncapSites, s)
                end
            end
        end

        gOrder = gOrder + 1
        F.make("TextLabel", {
            LayoutOrder = gOrder, Size = UDim2.new(1, -6, 0, 18), BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = (#enemySites > 0 or #hostiles > 0) and C.bad or C.good,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = string.format("--- ANCAMAN & TARGET MAINLAND (Musuh Darat:%d | Titik Musuh:%d | Uncaptured:%d) ---",
                #hostiles, #enemySites, #uncapSites),
        }, UI.landGroundListFrame)

        if #enemySites == 0 and #uncapSites == 0 and #hostiles == 0 then
            gOrder = gOrder + 1
            F.make("TextLabel", {
                LayoutOrder = gOrder, Size = UDim2.new(1, -6, 0, 24), BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.good,
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = "Semua titik Mainland 100% milik kita & aman. Mode Patroli Non-Stop terus berjalan 24/7.",
            }, UI.landGroundListFrame)
        else
            for _, s in ipairs(enemySites) do
                gOrder = gOrder + 1
                local isLocked = (S.landGroundTargetKey == ("SITE:" .. s.id))
                local col = s.isContested and C.warn or C.bad
                local row = F.make("Frame", {
                    LayoutOrder = gOrder, Size = UDim2.new(1, -6, 0, 42),
                    BackgroundColor3 = isLocked and Color3.fromRGB(54, 24, 28) or C.card, BorderSizePixel = 0,
                }, UI.landGroundListFrame)
                F.addCorner(row, 8)
                F.addStroke(row, isLocked and C.bad or col, isLocked and 1.5 or 1, isLocked and 0.1 or 0.45)

                F.make("TextLabel", {
                    BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -84, 0, 17),
                    Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text,
                    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = string.format("[%s] %s%s", s.isContested and "CONTESTED" or "MUSUH", s.name, isLocked and " [TARGET RALLY 1 TITIK]" or ""),
                }, row)
                F.make("TextLabel", {
                    BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 22), Size = UDim2.new(1, -84, 0, 15),
                    Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = col,
                    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = "Pemilik: " .. (s.ownerName ~= "" and s.ownerName or tostring(s.ownerId)) .. (s.detail ~= "" and ("  |  " .. s.detail) or ""),
                }, row)
                local focB = F.makeBtn(row, "Fokus", UDim2.new(1, -72, 0.5, -11), UDim2.fromOffset(62, 22), C.cardAlt, 10)
                focB.MouseButton1Click:Connect(function() if s.pos then F.focusPosition(s.pos) end end)
            end
            for _, s in ipairs(uncapSites) do
                gOrder = gOrder + 1
                local row = F.make("Frame", {
                    LayoutOrder = gOrder, Size = UDim2.new(1, -6, 0, 38),
                    BackgroundColor3 = C.card, BorderSizePixel = 0,
                }, UI.landGroundListFrame)
                F.addCorner(row, 8)
                F.addStroke(row, C.muted, 1, 0.6)
                F.make("TextLabel", {
                    BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 3), Size = UDim2.new(1, -84, 0, 16),
                    Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text,
                    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = "[UNCAPTURED] " .. s.name,
                }, row)
                F.make("TextLabel", {
                    BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 20), Size = UDim2.new(1, -84, 0, 14),
                    Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted,
                    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = (s.detail ~= "" and s.detail or "Titik Mainland bebas (disapu saat aman)"),
                }, row)
                local focB = F.makeBtn(row, "Fokus", UDim2.new(1, -72, 0.5, -11), UDim2.fromOffset(62, 22), C.cardAlt, 10)
                focB.MouseButton1Click:Connect(function() if s.pos then F.focusPosition(s.pos) end end)
            end
        end

        -- Bagian 2: Armada Transport Laut (Dinamis: Besson-class > LCAC > RHIB)
        gOrder = gOrder + 1
        F.make("TextLabel", {
            LayoutOrder = gOrder, Size = UDim2.new(1, -6, 0, 18), BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.accent,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = string.format("--- TRANSPORT LAUT DINAMIS (%d kapal: Bensen Class > LCAC > RHIB) ---", #transports),
        }, UI.landGroundListFrame)

        if #transports == 0 then
            gOrder = gOrder + 1
            F.make("TextLabel", {
                LayoutOrder = gOrder, Size = UDim2.new(1, -6, 0, 24), BackgroundTransparency = 1,
                Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.muted,
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = "Belum ada kapal transport aktif di luar well-deck (bangun Bensen Class, LCAC, atau RHIB di Port).",
            }, UI.landGroundListFrame)
        else
            for _, tr in ipairs(transports) do
                gOrder = gOrder + 1
                local tst = S.landTransportState[tr.model]
                local ph = (tst and tst.phase) or (tr.isMoored and "MOORED" or tr.order)
                local col = (tr.cargoTotal > 0) and C.good or C.accent
                local row = F.make("Frame", {
                    LayoutOrder = gOrder, Size = UDim2.new(1, -6, 0, 42),
                    BackgroundColor3 = (tr.cargoTotal > 0) and Color3.fromRGB(22, 46, 36) or C.card, BorderSizePixel = 0,
                }, UI.landGroundListFrame)
                F.addCorner(row, 8)
                F.addStroke(row, col, 1, 0.4)
                F.make("TextLabel", {
                    BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -84, 0, 17),
                    Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text,
                    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = string.format("%s  |  Muatan: %d Veh + %d Sq  |  HP: %d%%",
                        tr.name, tr.cargoVeh or 0, tr.cargoSq or 0, math.floor(tr.hpPct * 100 + 0.5)),
                }, row)
                F.make("TextLabel", {
                    BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 22), Size = UDim2.new(1, -84, 0, 15),
                    Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = col,
                    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = string.format("Fase: %s  |  Order: %s  |  Cap: %dt / %d sq",
                        tostring(ph), (tr.landingState ~= "" and tr.landingState or tr.order), tr.tonnesCap or 0, tr.squadCap or 0),
                }, row)
                local focB = F.makeBtn(row, "Fokus", UDim2.new(1, -72, 0.5, -11), UDim2.fromOffset(62, 22), C.cardAlt, 10)
                focB.MouseButton1Click:Connect(function() F.focusCameraOn(tr.model) end)
            end
        end

        -- Bagian 3: Armada Kapal Kawal (SEMUA Kapal Tempur KECUALI Wasp, Kapal Selam & Rig Aktif)
        gOrder = gOrder + 1
        F.make("TextLabel", {
            LayoutOrder = gOrder, Size = UDim2.new(1, -6, 0, 18), BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.good,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = string.format("--- ARMADA KAWAL WAJIB (%d kapal | Wasp & Kapal Selam DIKECUALIKAN) ---", #escorts),
        }, UI.landGroundListFrame)

        if #escorts == 0 then
            gOrder = gOrder + 1
            F.make("TextLabel", {
                LayoutOrder = gOrder, Size = UDim2.new(1, -6, 0, 24), BackgroundTransparency = 1,
                Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.warn,
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = "Tidak ada kapal tempur permukaan non-Wasp/non-Sub yang tersedia (atau semua sedang repair/tugas Rig).",
            }, UI.landGroundListFrame)
        else
            for _, esc in ipairs(escorts) do
                gOrder = gOrder + 1
                local col = esc.isMoored and C.muted or C.good
                local row = F.make("Frame", {
                    LayoutOrder = gOrder, Size = UDim2.new(1, -6, 0, 38),
                    BackgroundColor3 = C.card, BorderSizePixel = 0,
                }, UI.landGroundListFrame)
                F.addCorner(row, 8)
                F.addStroke(row, col, 1, 0.5)
                F.make("TextLabel", {
                    BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 3), Size = UDim2.new(1, -84, 0, 16),
                    Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text,
                    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = string.format("%s  |  HP: %d%%  |  %s", esc.name, math.floor(esc.hpPct * 100 + 0.5), esc.isMoored and "Di Port" or "Mengawal"),
                }, row)
                F.make("TextLabel", {
                    BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 20), Size = UDim2.new(1, -84, 0, 14),
                    Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = col,
                    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = string.format("Order: %s  |  Amunisi: %d/%d", esc.order ~= "" and esc.order or "Siaga", esc.ord.ordCur, esc.ord.ordMax),
                }, row)
                local focB = F.makeBtn(row, "Fokus", UDim2.new(1, -72, 0.5, -11), UDim2.fromOffset(62, 22), C.cardAlt, 10)
                focB.MouseButton1Click:Connect(function() F.focusCameraOn(esc.model) end)
            end
        end
        return
    end

    -- Sub-Tab 1: Helipad (Udara) — 100% utuh
    local readySquads = F.countBarracksSquads()
    local parkedHelis, flyingHelis = 0, 0
    for _, h in ipairs(helis) do
        if h.isParked then parkedHelis = parkedHelis + 1 else flyingHelis = flyingHelis + 1 end
    end

    UI.landSummaryLbl.Text = string.format("Mainland: %d/%d Dikuasai | Heli Transport: %d (Parkir:%d Terbang:%d) | Stok Barracks: %d squad",
        ownedCnt, totalCnt, #helis, parkedHelis, flyingHelis, readySquads)
    UI.landSubLbl.Text = "Metode Helipad: Semua heli transport terbaik x2 soldier termurah (RifleSquad) -> belum diambil -> keliling bunderan + heli RTB"
    UI.landStatusLbl.Text = S.landStatusText
    UI.landStatusLbl.TextColor3 = S.landStatusColor

    F.clearScroll(UI.landListFrame)
    local orderIdx = 0

    -- Bagian 1: Armada Heli Transport Helipad
    orderIdx = orderIdx + 1
    F.make("TextLabel", {
        LayoutOrder = orderIdx, Size = UDim2.new(1, -6, 0, 18), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.accent,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = string.format("--- HELI TRANSPORT HELIPAD (%d unit: MV-22B > CH-53E > MH-60S) ---", #helis),
    }, UI.landListFrame)

    if #helis == 0 then
        orderIdx = orderIdx + 1
        F.make("TextLabel", {
            LayoutOrder = orderIdx, Size = UDim2.new(1, -6, 0, 26), BackgroundTransparency = 1,
            Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.muted,
            Text = "Belum ada heli transport di Helipad (bangun MV-22B Osprey, CH-53E Super Stallion, atau MH-60S Utility).",
        }, UI.landListFrame)
    else
        for _, h in ipairs(helis) do
            orderIdx = orderIdx + 1
            local msn = S.landHeliMission[h.model]
            local col = msn and C.good or (h.isParked and C.accent or C.warn)
            local msnTxt = msn and ("Misi -> " .. tostring(msn.siteName or msn.siteId))
                or (h.isParked and "Standby di Helipad" or ("Status: " .. h.mode))

            local row = F.make("Frame", {
                LayoutOrder = orderIdx, Size = UDim2.new(1, -6, 0, 44),
                BackgroundColor3 = msn and Color3.fromRGB(22, 46, 36) or C.card, BorderSizePixel = 0,
            }, UI.landListFrame)
            F.addCorner(row, 8)
            F.addStroke(row, col, 1, 0.4)

            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -84, 0, 17),
                Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                Text = string.format("%s  |  Muatan: %d/%d squad", h.name, h.aboard, h.targetLoad),
            }, row)
            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 22), Size = UDim2.new(1, -84, 0, 16),
                Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = col,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                Text = msnTxt,
            }, row)

            local focB = F.makeBtn(row, "Fokus", UDim2.new(1, -72, 0.5, -11), UDim2.fromOffset(62, 22), C.cardAlt, 10)
            focB.MouseButton1Click:Connect(function() F.focusCameraOn(h.model) end)
        end
    end

    -- Bagian 2: Daftar Titik Mainland (Belum Diambil di atas, Sudah Milik Kita di bawah)
    orderIdx = orderIdx + 1
    F.make("TextLabel", {
        LayoutOrder = orderIdx, Size = UDim2.new(1, -6, 0, 20), BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.warn,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = string.format("--- TITIK MAINLAND (%d belum diambil / %d total) ---", totalCnt - ownedCnt, totalCnt),
    }, UI.landListFrame)

    for _, s in ipairs(sites) do
        local matchKind = (S.landFilterMode == "all")
            or (S.landFilterMode == "deposits" and s.kind == "deposit")
            or (S.landFilterMode == "zones" and s.kind == "zone")
        if matchKind then
            orderIdx = orderIdx + 1
            local isManual = (S.landManualSiteId == s.id)
            local stCol = s.isMine and C.good or (s.isContested and C.warn or (s.ownerId > 0 and C.bad or C.muted))
            local stText = s.isMine and "MILIK KITA (Dilewati)"
                or (s.isContested and "CONTESTED"
                or (s.ownerId > 0 and ("MUSUH: " .. (s.ownerName ~= "" and s.ownerName or tostring(s.ownerId))) or "BELUM DIAMBIL"))

            local row = F.make("Frame", {
                LayoutOrder = orderIdx, Size = UDim2.new(1, -6, 0, 46),
                BackgroundColor3 = isManual and Color3.fromRGB(28, 44, 68) or C.card, BorderSizePixel = 0,
            }, UI.landListFrame)
            F.addCorner(row, 8)
            F.addStroke(row, isManual and C.accent or stCol, isManual and 1.5 or 1, isManual and 0.1 or 0.5)

            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -148, 0, 18),
                Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = s.isMine and C.muted or C.text,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                Text = string.format("[%s] %s%s", s.kind == "zone" and "ZONE" or "DEP", s.name, isManual and " [PRIORITAS]" or ""),
            }, row)
            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 23), Size = UDim2.new(1, -148, 0, 16),
                Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = stCol,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                Text = stText .. (s.detail ~= "" and ("  |  " .. s.detail) or ""),
            }, row)

            local focB = F.makeBtn(row, "Fokus", UDim2.new(1, -136, 0.5, -11), UDim2.fromOffset(58, 22), C.cardAlt, 10)
            focB.MouseButton1Click:Connect(function()
                if s.pos then F.focusPosition(s.pos) end
            end)
            local priB = F.makeBtn(row, s.isMine and "Sudah" or "Incar",
                UDim2.new(1, -72, 0.5, -11), UDim2.fromOffset(64, 22),
                s.isMine and C.card or (isManual and C.accent or C.good), 10)
            priB.MouseButton1Click:Connect(function()
                if s.isMine then
                    F.setLandStatus(s.name .. " sudah milik kita (otomatis dilewati).", C.good)
                else
                    S.landManualSiteId = s.id
                    F.setLandStatus("Prioritas Mainland di-set ke " .. s.name .. ".", C.accent)
                    F.safeRender()
                end
            end)
        end
    end
end

-- ============================================================
-- MILITARY HQ CUSTOM ORDER ENGINE & RENDERER
-- ============================================================
function F.parseHqQty(rawText)
    local clean = tostring(rawText or ""):gsub("[^%d]", "")
    if clean == "" then return nil end
    local n = math.floor(tonumber(clean) or 0)
    if n < 1 then return nil end
    if n > 10000 then n = 10000 end
    return n
end

function F.ensureHqModules()
    if not R.WeaponOrders then R.WeaponOrders = F.safeRequire("WeaponOrders") end
    if not R.WeaponResearch then R.WeaponResearch = F.safeRequire("WeaponResearch") end
    if not R.MilitaryPacks then R.MilitaryPacks = F.safeRequire("MilitaryPacks") end
    if not R.VehicleKinds then R.VehicleKinds = F.safeRequire("VehicleKinds") end
    if not R.MilitaryAction or not R.MilitaryActionResult then
        local milRem = ReplicatedStorage:FindFirstChild("MilitaryRemotes")
        if milRem then
            if not R.MilitaryAction then R.MilitaryAction = milRem:FindFirstChild("MilitaryAction") end
            if not R.MilitaryActionResult then R.MilitaryActionResult = milRem:FindFirstChild("MilitaryActionResult") end
        end
    end
    F.connectHqResult()
end

function F.refreshHqGuiThumbCache()
    pcall(function()
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        local hqGui = pg and pg:FindFirstChild("MilitaryHqGui")
        local panel = hqGui and hqGui:FindFirstChild("MilitaryHqPanel")
        local content = panel and panel:FindFirstChild("Content")
        local ordersPage = content and content:FindFirstChild("OrdersPage")
        local orderList = ordersPage and ordersPage:FindFirstChild("OrderList")
        if not orderList then return end
        for _, child in ipairs(orderList:GetChildren()) do
            if child:IsA("Frame") and string.sub(child.Name, 1, 5) == "Order" then
                local oid = string.sub(child.Name, 6)
                if oid ~= "" and not D.hqGuiThumbCache[oid] then
                    local pic = child:FindFirstChild("Picture")
                    local imgObj = pic and pic:FindFirstChild("Image")
                    if imgObj and imgObj:IsA("ImageLabel") and type(imgObj.Image) == "string" and imgObj.Image ~= "" then
                        D.hqGuiThumbCache[oid] = imgObj.Image
                    end
                end
            end
        end
    end)
end

function F.hqLookupOrder(id)
    if not id then return nil end
    if R.WeaponOrders then
        if R.WeaponOrders.Get then
            local ok, ord = pcall(R.WeaponOrders.Get, id)
            if ok and type(ord) == "table" then return ord end
        end
        if type(R.WeaponOrders.Items) == "table" and type(R.WeaponOrders.Items[id]) == "table" then
            return R.WeaponOrders.Items[id]
        end
    end
    return D.hqCatalogById[id]
end

function F.hqSupportsFactory(order, tpl)
    if not order or type(tpl) ~= "string" then return false end
    if R.WeaponOrders and R.WeaponOrders.SupportsFactory then
        local okS, res = pcall(R.WeaponOrders.SupportsFactory, order, tpl)
        if okS then return res == true end
    end
    if type(order.factoryTemplates) == "table" then
        if order.factoryTemplates[tpl] == true then return true end
        for _, v in ipairs(order.factoryTemplates) do
            if v == tpl then return true end
        end
    end
    return false
end

function F.hqIsResearched(order)
    if not order or not order.id then return true end
    if R.WeaponResearch and R.WeaponResearch.IsResearched then
        local okR, res = pcall(R.WeaponResearch.IsResearched, LocalPlayer, order.id)
        if okR then return res == true end
    end
    local rid = order.researchId or order.id
    local attrVal = LocalPlayer:GetAttribute("Research_" .. tostring(rid))
    if attrVal ~= nil then return attrVal == true end
    return true
end

function F.collectHqCatalog()
    F.ensureHqModules()
    local items = {}
    local seen = {}
    local sources = {}

    local function hasValidFactory(ord)
        if type(ord) ~= "table" or type(ord.id) ~= "string" or ord.id == "" then return false end
        if type(ord.factoryTemplates) == "table" then
            return next(ord.factoryTemplates) ~= nil
        end
        return false
    end

    local function addOrder(ord)
        if type(ord) ~= "table" or type(ord.id) ~= "string" or ord.id == "" then return end
        if seen[ord.id] then return end
        seen[ord.id] = true
        D.hqCatalogById[ord.id] = ord
        table.insert(items, ord)
    end

    -- Tier 1: Live ReplicatedStorage.WeaponOrders
    local liveCount = 0
    if type(R.WeaponOrders) == "table" then
        local ordered = nil
        if type(R.WeaponOrders.GetOrderedItems) == "function" then
            local ok, list = pcall(R.WeaponOrders.GetOrderedItems)
            if ok and type(list) == "table" and #list > 0 then ordered = list end
        end
        if not ordered and type(R.WeaponOrders.Order) == "table" and type(R.WeaponOrders.Items) == "table" then
            ordered = {}
            for _, oid in ipairs(R.WeaponOrders.Order) do
                local it = R.WeaponOrders.Items[oid]
                if it then table.insert(ordered, it) end
            end
        end
        if not ordered and type(R.WeaponOrders.Items) == "table" then
            ordered = {}
            for _, it in pairs(R.WeaponOrders.Items) do
                if type(it) == "table" then table.insert(ordered, it) end
            end
            table.sort(ordered, function(a, b) return tostring(a.id) < tostring(b.id) end)
        end
        if ordered then
            for _, ord in ipairs(ordered) do
                if hasValidFactory(ord) then
                    addOrder(ord)
                    liveCount = liveCount + 1
                end
            end
        end
    end
    if liveCount > 0 then
        table.insert(sources, "Live")
    end

    -- Tier 2: Built-in verified catalog + live VehicleKinds.Items (jika WeaponOrders gagal require di executor)
    if liveCount == 0 then
        for _, ord in ipairs(D.HQ_BUILTIN_CATALOG) do
            addOrder(ord)
        end
        if type(R.VehicleKinds) == "table" and type(R.VehicleKinds.Items) == "table" then
            local vehList = {}
            for _, veh in pairs(R.VehicleKinds.Items) do
                if type(veh) == "table" and type(veh.production) == "table" then
                    table.insert(vehList, {veh = veh, rec = veh.production})
                end
            end
            table.sort(vehList, function(a, b) return (tonumber(a.rec.order) or 0) < (tonumber(b.rec.order) or 0) end)
            for _, pair in ipairs(vehList) do
                local veh, rec = pair.veh, pair.rec
                local oid = rec.orderId or veh.id
                if oid and not seen[oid] and type(rec.factoryTemplates) == "table" and next(rec.factoryTemplates) ~= nil then
                    addOrder({
                        id = oid,
                        displayName = rec.displayName or veh.unitName or oid,
                        category = rec.category or "Vehicles",
                        subcategory = rec.subcategory,
                        kindLabel = rec.kindLabel,
                        moneyCost = rec.moneyCost or 0,
                        cycleTime = rec.cycleTime or 60,
                        totalAttribute = rec.totalAttribute or (oid .. "Total"),
                        inputs = rec.inputs or {},
                        factoryTemplates = rec.factoryTemplates,
                        researchId = rec.researchId,
                        militaryPack = veh.militaryPack,
                    })
                end
            end
        end
        table.insert(sources, "Built-in")
    end

    -- Tier 3: Live scan PlayerGui.MilitaryHqGui OrderList (tangkap unit baru dari update game, misal BensenClass!)
    local guiAdded = 0
    pcall(function()
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        local hqGui = pg and pg:FindFirstChild("MilitaryHqGui")
        local panel = hqGui and hqGui:FindFirstChild("MilitaryHqPanel")
        local content = panel and panel:FindFirstChild("Content")
        local ordersPage = content and content:FindFirstChild("OrdersPage")
        local orderList = ordersPage and ordersPage:FindFirstChild("OrderList")
        if not orderList then return end
        for _, child in ipairs(orderList:GetChildren()) do
            if child:IsA("Frame") and string.sub(child.Name, 1, 5) == "Order" then
                local oid = string.sub(child.Name, 6)
                if oid ~= "" then
                    -- Tangkap thumbnail asli dari MilitaryHqGui untuk SEMUA item (Live / Built-in / GUI)
                    local pic = child:FindFirstChild("Picture")
                    local imgObj = pic and pic:FindFirstChild("Image")
                    if imgObj and imgObj:IsA("ImageLabel") and type(imgObj.Image) == "string" and imgObj.Image ~= "" then
                        D.hqGuiThumbCache[oid] = imgObj.Image
                    end
                end
                if oid ~= "" and not seen[oid] then
                    local kindLbl = child:FindFirstChild("Kind")
                    local nameLbl = child:FindFirstChild("Name")
                    local kindTxt = (kindLbl and kindLbl:IsA("TextLabel")) and tostring(kindLbl.Text) or ""
                    local rawName = (nameLbl and nameLbl:IsA("TextLabel") and nameLbl.Text ~= "Label" and nameLbl.Text ~= "") and nameLbl.Text or oid
                    local lk = string.lower(kindTxt)
                    local cat = "Vehicles"
                    local ft = {LargeMilitaryFactory = true}
                    if string.find(lk, "patrol", 1, true) or string.find(lk, "corvette", 1, true) or string.find(lk, "destroyer", 1, true)
                        or string.find(lk, "cruiser", 1, true) or string.find(lk, "submarine", 1, true) or string.find(lk, "carrier", 1, true)
                        or string.find(lk, "warship", 1, true) or string.find(lk, "landing", 1, true) or string.find(lk, "naval", 1, true)
                        or string.find(lk, "frigate", 1, true) or string.find(lk, "amphib", 1, true) then
                        cat = "Naval"
                        ft = {["Shipyard Drydock"] = true}
                    elseif string.find(lk, "helicopter", 1, true) or string.find(lk, "jet", 1, true) or string.find(lk, "plane", 1, true)
                        or string.find(lk, "tiltrotor", 1, true) or string.find(lk, "attack drone", 1, true) then
                        cat = "Helicopters"
                    elseif string.find(lk, "interceptor", 1, true) then
                        cat = "Interceptors"
                    elseif string.find(lk, "missile", 1, true) or string.find(lk, "glide bomb", 1, true) then
                        cat = "Missiles"
                    elseif string.find(lk, "drone", 1, true) then
                        cat = "Drones"
                    elseif string.find(lk, "artillery", 1, true) or string.find(lk, "self-propelled", 1, true) then
                        cat = "Artillery"
                    elseif string.find(lk, "firearm", 1, true) or string.find(lk, "rifle", 1, true) or string.find(lk, "machine gun", 1, true)
                        or string.find(lk, "mortar", 1, true) or string.find(lk, "anti-tank", 1, true) then
                        cat = "Firearms"
                        ft = {MilitaryFactory = true, LargeMilitaryFactory = true}
                    end
                    addOrder({
                        id = oid,
                        displayName = rawName,
                        category = cat,
                        kindLabel = kindTxt,
                        thumbnailImage = D.hqGuiThumbCache[oid] or "",
                        moneyCost = 0,
                        cycleTime = 60,
                        totalAttribute = oid .. "Total",
                        inputs = {},
                        factoryTemplates = ft,
                    })
                    guiAdded = guiAdded + 1
                end
            end
        end
    end)
    if guiAdded > 0 then
        table.insert(sources, "GUI+" .. guiAdded)
    end

    S.hqCatalogSource = table.concat(sources, "+")
    return items
end

function F.getHqPackView()
    if not R.MilitaryPacks then return nil end
    local okV, view = pcall(R.MilitaryPacks.GetView, LocalPlayer)
    if not okV then return R.MilitaryPacks.Default end
    if R.MilitaryPacks.Owns then
        local okO, owns = pcall(R.MilitaryPacks.Owns, LocalPlayer, view)
        if not okO or not owns then return R.MilitaryPacks.Default end
    end
    return view
end

function F.getHqDisplayName(order, view)
    if not order then return "?" end
    if R.MilitaryPacks and R.MilitaryPacks.Skin and view ~= nil then
        local ok, sk = pcall(R.MilitaryPacks.Skin, view, order.id)
        if ok and type(sk) == "table" and type(sk.displayName) == "string" and sk.displayName ~= "" then
            return sk.displayName
        end
    end
    return tostring(order.displayName or order.id or "?")
end

function F.getHqThumbnail(order, view)
    if not order then return "" end
    if R.MilitaryPacks and R.MilitaryPacks.Skin and view ~= nil then
        local ok, sk = pcall(R.MilitaryPacks.Skin, view, order.id)
        if ok and type(sk) == "table" and type(sk.thumbnailImage) == "string" and sk.thumbnailImage ~= "" then
            return sk.thumbnailImage
        end
    end
    if type(order.thumbnailImage) == "string" and order.thumbnailImage ~= "" then
        return order.thumbnailImage
    end
    local bOrd = D.HQ_BUILTIN_BY_ID and D.HQ_BUILTIN_BY_ID[order.id]
    if bOrd and type(bOrd.thumbnailImage) == "string" and bOrd.thumbnailImage ~= "" then
        return bOrd.thumbnailImage
    end
    local cached = D.hqGuiThumbCache[order.id]
    if type(cached) == "string" and cached ~= "" then
        return cached
    end
    return ""
end

function F.getHqKindLine(order)
    if not order then return "" end
    local kStr = order.kindLabel
    if type(kStr) ~= "string" or kStr == "" then
        if order.category == "Vehicles" then
            if order.subcategory == "Air defence" then kStr = "Air Defence Vehicle"
            elseif order.subcategory == "IFVs" then kStr = "Fighting Vehicle"
            else kStr = "Tank" end
        elseif order.category == "Artillery" then
            kStr = order.researchId and "Artillery Ammunition" or "Rocket Artillery"
        elseif order.category == "Naval" then
            kStr = order.subcategory or "Warship"
        elseif order.category == "Helicopters" then
            kStr = "Aircraft"
        else
            kStr = tostring(order.category or "Firearms")
        end
    end
    local baseLine
    if string.find(kStr, "Per Unit", 1, true) then
        baseLine = kStr
    else
        baseLine = string.format("%s, %s Per Unit", kStr, F.formatDuration(order.cycleTime or 0))
    end
    local upkeep = (R.HeliKinds and type(R.HeliKinds.Upkeep) == "table") and tonumber(R.HeliKinds.Upkeep[order.id]) or nil
    if upkeep and upkeep > 0 then
        baseLine = baseLine .. string.format(", Upkeep $%s/Payday", F.commas(upkeep))
    end
    return baseLine
end

function F.getHqAutoRemainTotal()
    local total = 0
    for _, item in ipairs(S.hqAutoQueue) do
        total = total + math.max(0, tonumber(item.remaining) or 0)
    end
    return total
end

function F.getHqAutoRemainFor(orderId)
    local total = 0
    for _, item in ipairs(S.hqAutoQueue) do
        if item.orderId == orderId then
            total = total + math.max(0, tonumber(item.remaining) or 0)
        end
    end
    return total
end

function F.scanHqFactories()
    local now = os.clock()
    for reqId, info in pairs(S.hqPendingReqs) do
        if (now - (info.at or 0)) > 10 then
            S.hqPendingReqs[reqId] = nil
        end
    end

    local pr = Workspace:FindFirstChild("PlacedRoads")
    if not pr then return {} end

    local buckets = {}
    for _, tpl in ipairs(D.HQ_FACTORY_TEMPLATES) do
        buckets[tpl] = {}
    end

    for _, m in ipairs(pr:GetChildren()) do
        if m:GetAttribute("PlacementOwnerUserId") == LocalPlayer.UserId then
            local tpl = m:GetAttribute("RoadTemplateName")
            if tpl and D.HQ_FACTORY_SET[tpl] and buckets[tpl] then
                table.insert(buckets[tpl], m)
            end
        end
    end

    local result = {}
    for _, tpl in ipairs(D.HQ_FACTORY_TEMPLATES) do
        local list = buckets[tpl]
        table.sort(list, function(a, b)
            return tostring(a:GetAttribute("PlacementId")) < tostring(b:GetAttribute("PlacementId"))
        end)
        for _, m in ipairs(list) do
            table.insert(result, m)
        end
    end
    return result
end

function F.getHqEffectiveQueue(factory)
    local ack = S.hqAckQueues[factory]
    local encoded = (ack and (os.clock() - (ack.at or 0)) < 1.5 and ack.encoded)
        or factory:GetAttribute("WeaponOrderQueue") or ""
    local q = {}
    if type(encoded) == "string" and encoded ~= "" then
        for id in string.gmatch(encoded, "[^|]+") do
            table.insert(q, id)
        end
    end

    local reqIds = {}
    for reqId, info in pairs(S.hqPendingReqs) do
        if info.factory == factory then
            table.insert(reqIds, reqId)
        end
    end
    table.sort(reqIds)

    for _, reqId in ipairs(reqIds) do
        local info = S.hqPendingReqs[reqId]
        if info then
            if info.clear then
                table.clear(q)
            else
                local cnt = tonumber(info.count) or 0
                for _ = 1, cnt do
                    table.insert(q, info.orderId)
                end
            end
        end
    end
    return q
end

function F.getHqQueueSeconds(factory, queueList)
    local prog = math.clamp(tonumber(factory:GetAttribute("WeaponOrderProgress")) or 0, 0, 1)
    local sec = 0
    for idx, id in ipairs(queueList) do
        local ord = F.hqLookupOrder(id)
        local ct = ord and tonumber(ord.cycleTime) or 30
        if idx == 1 then
            ct = ct * (1 - prog)
        end
        sec = sec + ct
    end
    return sec
end

function F.sendHqAction(factory, action, orderId, count)
    F.ensureHqModules()
    if not R.MilitaryAction then return nil end
    S.hqNextReqId = S.hqNextReqId + 1
    local reqId = 1073741824 + S.hqNextReqId
    S.hqPendingReqs[reqId] = {
        factory = factory,
        orderId = orderId,
        count = count or 0,
        clear = (action == "ClearQueue"),
        at = os.clock(),
    }
    R.MilitaryAction:FireServer(action, factory, orderId, reqId, count or 0)
    return reqId
end

function F.getHqOrderBlockedReason(order, factories)
    if not order then return "Order invalid", 0, 0, 0 end
    if R.MilitaryPacks and R.MilitaryPacks.IsLockedFor then
        local okL, locked = pcall(R.MilitaryPacks.IsLockedFor, LocalPlayer, order)
        if okL and locked then
            local packLabel = "Militer"
            if R.MilitaryPacks.Get and order.militaryPack then
                local okP, pk = pcall(R.MilitaryPacks.Get, order.militaryPack)
                if okP and type(pk) == "table" and pk.label then packLabel = tostring(pk.label) end
            end
            return "Butuh Pack " .. packLabel, 0, 0, 0
        end
    end
    if R.WeaponOrders and R.WeaponOrders.IsDevelopmentLocked then
        local okD, devLocked = pcall(R.WeaponOrders.IsDevelopmentLocked, LocalPlayer, order)
        if okD and devLocked then
            return "Terkunci (Research)", 0, 0, 0
        end
    end
    if not F.hqIsResearched(order) then
        return "Riset Dulu", 0, 0, 0
    end

    local totalMatch, readyMatch, freeSlots = 0, 0, 0
    for _, fac in ipairs(factories or {}) do
        local tpl = fac:GetAttribute("RoadTemplateName")
        if F.hqSupportsFactory(order, tpl) then
            totalMatch = totalMatch + 1
            if fac:GetAttribute("UnderConstruction") ~= true then
                readyMatch = readyMatch + 1
                local eff = F.getHqEffectiveQueue(fac)
                freeSlots = freeSlots + math.max(0, D.HQ_MAX_QUEUE - #eff)
            end
        end
    end

    if readyMatch == 0 then
        if totalMatch > 0 then
            return "Pabrik Dibangun", totalMatch, 0, 0
        end
        local ft = order.factoryTemplates or {}
        if ft["Shipyard Drydock"] then
            return "Butuh Shipyard Drydock", 0, 0, 0
        elseif ft.MilitaryFactory then
            return "Butuh Military Factory", 0, 0, 0
        else
            return "Butuh Large Military Factory", 0, 0, 0
        end
    end
    return nil, totalMatch, readyMatch, freeSlots
end

function F.removeHqAutoRemainder(orderId)
    local removed = 0
    for idx = #S.hqAutoQueue, 1, -1 do
        local entry = S.hqAutoQueue[idx]
        if entry and entry.orderId == orderId then
            removed = removed + (tonumber(entry.remaining) or 0)
            table.remove(S.hqAutoQueue, idx)
        end
    end
    return removed
end

function F.addHqAutoRemainder(orderId, displayName, count)
    if count <= 0 then return end
    for _, entry in ipairs(S.hqAutoQueue) do
        if entry.orderId == orderId then
            entry.remaining = entry.remaining + count
            entry.displayName = displayName
            return
        end
    end
    table.insert(S.hqAutoQueue, {
        orderId = orderId,
        displayName = displayName,
        remaining = count,
    })
end

function F.placeMilitaryHqOrder(order, reqQty, isAutoTopup)
    F.ensureHqModules()
    if not R.MilitaryAction then
        if not isAutoTopup then F.setHqStatus("Remote MilitaryRemotes.MilitaryAction tidak ditemukan!", C.bad) end
        return 0, 0
    end
    if not order or not reqQty or reqQty < 1 then
        if not isAutoTopup then F.setHqStatus("Masukkan angka order valid (>= 1)!", C.warn) end
        return 0, 0
    end

    local factories = F.scanHqFactories()
    local view = F.getHqPackView()
    local dispName = F.getHqDisplayName(order, view)

    local blockedReason = F.getHqOrderBlockedReason(order, factories)
    if blockedReason then
        if not isAutoTopup then
            F.setHqStatus("Tidak bisa order " .. dispName .. ": " .. blockedReason, C.bad)
        end
        return 0, 0
    end

    local candidates = {}
    local totalFreeSlots = 0
    for _, fac in ipairs(factories) do
        local tpl = fac:GetAttribute("RoadTemplateName")
        if F.hqSupportsFactory(order, tpl) and fac:GetAttribute("UnderConstruction") ~= true then
            local eff = F.getHqEffectiveQueue(fac)
            local pen = 0
            if fac:GetAttribute("Operational") ~= true or fac:GetAttribute("Destroyed") == true then
                pen = pen + 10000000
            end
            local stTxt = string.lower(tostring(fac:GetAttribute("WeaponProductionStatus") or ""))
            if string.find(stTxt, "storage full", 1, true) then
                pen = pen + 1000000
            end
            local free = math.max(0, D.HQ_MAX_QUEUE - #eff)
            totalFreeSlots = totalFreeSlots + free
            table.insert(candidates, {
                factory = fac,
                length = #eff,
                adding = 0,
                seconds = F.getHqQueueSeconds(fac, eff) + pen,
            })
        end
    end

    local cycleTime = tonumber(order.cycleTime) or 1
    local toAssign = math.min(reqQty, totalFreeSlots)
    local assigned = 0
    for _ = 1, toAssign do
        local best = nil
        for _, cand in ipairs(candidates) do
            if (cand.length + cand.adding) < D.HQ_MAX_QUEUE then
                if not best or cand.seconds < best.seconds then
                    best = cand
                end
            end
        end
        if not best then break end
        best.adding = best.adding + 1
        best.seconds = best.seconds + cycleTime
        assigned = assigned + 1
    end

    local remainder = reqQty - assigned
    if assigned == 0 then
        if remainder > 0 and S.hqAutoRemainEnabled and not isAutoTopup then
            F.addHqAutoRemainder(order.id, dispName, remainder)
            F.setHqStatus(string.format("Antrian penuh — %s %s masuk Auto-Lanjut Sisa!", F.commas(remainder), dispName), C.warn)
            pcall(F.safeRender)
        elseif not isAutoTopup then
            F.setHqStatus("Semua pabrik untuk " .. dispName .. " antriannya penuh (maks 50/pabrik)!", C.bad)
        end
        return 0, 0
    end

    local dispatchList = {}
    local maxRounds = 0
    for _, cand in ipairs(candidates) do
        if cand.adding > 0 then
            local rounds = math.ceil(cand.adding / D.HQ_MAX_BATCH)
            if rounds > maxRounds then maxRounds = rounds end
            table.insert(dispatchList, {factory = cand.factory, remaining = cand.adding})
        end
    end

    local facCount = #dispatchList
    if remainder > 0 and S.hqAutoRemainEnabled and not isAutoTopup then
        F.addHqAutoRemainder(order.id, dispName, remainder)
    end

    if maxRounds <= 1 then
        for _, d in ipairs(dispatchList) do
            local batch = d.remaining
            if batch > 0 then
                local act = (batch > 1) and "QueueMany" or "QueueOrder"
                F.sendHqAction(d.factory, act, order.id, batch)
            end
        end
        if not isAutoTopup then
            local remStr = (remainder > 0)
                and (S.hqAutoRemainEnabled and string.format(" (+%s Auto-Lanjut)", F.commas(remainder))
                    or string.format(" (sisa %s tidak muat)", F.commas(remainder)))
                or ""
            F.setHqStatus(string.format("Order %s %s ke %d pabrik!%s", F.commas(assigned), dispName, facCount, remStr), C.good)
        end
        pcall(F.safeRender)
        return assigned, facCount
    end

    -- Multi-round dispatch (safe chunks of <= 5 per factory per round)
    if S.hqBusy and not isAutoTopup then
        F.setHqStatus("Sedang mengirim batch order sebelumnya, tunggu sebentar...", C.warn)
        return 0, 0
    end

    local startAt = os.clock()
    S.hqBusy = true
    S.hqCancelReq = false
    if not isAutoTopup then
        local remStr = (remainder > 0)
            and (S.hqAutoRemainEnabled and string.format(" (+%s Auto-Lanjut)", F.commas(remainder))
                or string.format(" (sisa %s tidak muat)", F.commas(remainder)))
            or ""
        F.setHqStatus(string.format("Mengirim %s %s ke %d pabrik...%s", F.commas(assigned), dispName, facCount, remStr), C.accent)
    end

    local function runRounds()
        local sentTotal = 0
        local unplaced = 0
        for r = 1, maxRounds do
            if not S.alive or S.hqCancelReq then break end
            local anySent = false
            for _, d in ipairs(dispatchList) do
                if d.remaining > 0 then
                    if (S.hqFacFailAt[d.factory] or 0) >= startAt then
                        unplaced = unplaced + d.remaining
                        d.remaining = 0
                    else
                        local batch = math.min(d.remaining, D.HQ_MAX_BATCH)
                        local act = (batch > 1) and "QueueMany" or "QueueOrder"
                        F.sendHqAction(d.factory, act, order.id, batch)
                        d.remaining = d.remaining - batch
                        sentTotal = sentTotal + batch
                        anySent = true
                    end
                end
            end
            if not anySent then break end
            if r < maxRounds then
                task.wait(0.10)
            end
        end
        if unplaced > 0 and S.hqAutoRemainEnabled and not S.hqCancelReq then
            F.addHqAutoRemainder(order.id, dispName, unplaced)
        end
        S.hqBusy = false
        if not isAutoTopup then
            local totalAuto = remainder + unplaced
            if S.hqCancelReq then
                F.setHqStatus(string.format("Dibatalkan (terkirim %s %s).", F.commas(sentTotal), dispName), C.warn)
            else
                local remStr = (totalAuto > 0)
                    and (S.hqAutoRemainEnabled and string.format(" (+%s Auto-Lanjut)", F.commas(totalAuto))
                        or string.format(" (sisa %s tidak muat)", F.commas(totalAuto)))
                    or ""
                F.setHqStatus(string.format("Antri %s %s ke %d pabrik!%s", F.commas(sentTotal), dispName, facCount, remStr), C.good)
            end
        end
        if S.alive then pcall(F.safeRender) end
    end

    if isAutoTopup then
        runRounds()
    else
        task.spawn(runRounds)
    end
    return assigned, facCount
end

function F.clearAllMilitaryHqQueues()
    if not R.MilitaryAction then
        F.setHqStatus("MilitaryRemotes tidak ditemukan!", C.bad)
        return
    end
    local factories = F.scanHqFactories()
    local cleared = 0
    for _, fac in ipairs(factories) do
        local eff = F.getHqEffectiveQueue(fac)
        if #eff > 0 then
            F.sendHqAction(fac, "ClearQueue", "", 0)
            cleared = cleared + 1
        end
    end
    S.hqCancelReq = true
    table.clear(S.hqAutoQueue)
    if cleared > 0 then
        F.setHqStatus(string.format("Clear antrian di %d pabrik militer + hapus Auto-Lanjut!", cleared), C.warn)
    else
        F.setHqStatus("Semua pabrik militer sudah kosong (Auto-Lanjut dibersihkan).", C.muted)
    end
    pcall(F.safeRender)
end

function F.tickHqAutoQueue()
    if not S.hqAutoRemainEnabled or #S.hqAutoQueue == 0 or S.hqBusy then return end
    F.ensureHqModules()
    if not R.MilitaryAction then return end

    local factories = F.scanHqFactories()
    local idx = 1
    while idx <= #S.hqAutoQueue do
        local entry = S.hqAutoQueue[idx]
        if not entry or (tonumber(entry.remaining) or 0) <= 0 then
            table.remove(S.hqAutoQueue, idx)
        else
            local ord = F.hqLookupOrder(entry.orderId)
            if not ord then
                table.remove(S.hqAutoQueue, idx)
            else
                local blocked, _, _, freeSlots = F.getHqOrderBlockedReason(ord, factories)
                if not blocked and freeSlots > 0 then
                    local take = math.min(entry.remaining, freeSlots)
                    local placed, facCnt = F.placeMilitaryHqOrder(ord, take, true)
                    if placed > 0 then
                        entry.remaining = math.max(0, entry.remaining - placed)
                        if entry.remaining <= 0 then
                            table.remove(S.hqAutoQueue, idx)
                            F.setHqStatus(string.format("Auto-Lanjut selesai untuk %s! (+%s ke %d pabrik)", tostring(entry.displayName), F.commas(placed), facCnt), C.good)
                        else
                            F.setHqStatus(string.format("Auto-Lanjut %s: +%s ke %d pabrik (sisa %s)", tostring(entry.displayName), F.commas(placed), facCnt, F.commas(entry.remaining)), C.accent)
                        end
                    end
                    return
                end
                idx = idx + 1
            end
        end
    end
end

function F.syncHqRowButtonLabels()
    -- No-op kompatibilitas: tiap produk memakai TextBox angka-only yang langsung otomatis antri saat diinput.
end

function F.ensureHqRows()
    if UI.hqRowsBuilt and next(UI.hqRows) ~= nil then return end
    local ordered = F.collectHqCatalog()
    if type(ordered) ~= "table" or #ordered == 0 then return end

    local catalogIdx = 0
    for _, ord in ipairs(ordered) do
        if type(ord) == "table" and ord.id and not UI.hqRows[ord.id] then
            catalogIdx = catalogIdx + 1
            local rowFrame = F.make("Frame", {
                Name = "HqRow_" .. tostring(ord.id),
                LayoutOrder = catalogIdx,
                Size = UDim2.new(1, -8, 0, 88),
                BackgroundColor3 = C.card,
                BorderSizePixel = 0,
                Visible = true,
            }, UI.hqListFrame)
            F.addCorner(rowFrame, 9)
            local stroke = F.addStroke(rowFrame, C.border, 1, 0.52)

            -- Thumbnail 64x64 di kiri (sesuai katalog in-game Military HQ)
            local thumbBox = F.make("Frame", {
                Name = "Picture",
                Position = UDim2.fromOffset(10, 12),
                Size = UDim2.fromOffset(64, 64),
                BackgroundColor3 = Color3.fromRGB(28, 39, 59),
                BorderSizePixel = 0,
                ClipsDescendants = true,
            }, rowFrame)
            F.addCorner(thumbBox, 8)
            F.addStroke(thumbBox, C.border, 1, 0.45)

            local thumbImg = F.make("ImageLabel", {
                Name = "ThumbImg",
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(4, 4),
                Size = UDim2.new(1, -8, 1, -8),
                ScaleType = Enum.ScaleType.Fit,
                Image = F.getHqThumbnail(ord, nil),
            }, thumbBox)

            local glyphLbl = F.make("TextLabel", {
                Name = "Glyph",
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Font = Enum.Font.GothamBold,
                TextSize = 10,
                TextColor3 = C.muted,
                TextWrapped = true,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = tostring(ord.id),
                Visible = (thumbImg.Image == ""),
            }, thumbBox)

            -- Kolom Tengah (4 baris persis katalog Military HQ in-game)
            local nameLbl = F.make("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(84, 7),
                Size = UDim2.new(1, -246, 0, 19),
                Font = Enum.Font.GothamBold,
                TextSize = 12,
                TextColor3 = C.text,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = tostring(ord.displayName or ord.id),
            }, rowFrame)

            local kindLbl = F.make("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(84, 26),
                Size = UDim2.new(1, -246, 0, 15),
                Font = Enum.Font.GothamMedium,
                TextSize = 10,
                TextColor3 = C.muted,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = F.getHqKindLine(ord),
            }, rowFrame)

            local costLbl = F.make("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(84, 43),
                Size = UDim2.new(1, -246, 0, 18),
                Font = Enum.Font.GothamBold,
                TextSize = 10,
                TextColor3 = C.text,
                RichText = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = "",
            }, rowFrame)

            local stockLbl = F.make("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(84, 64),
                Size = UDim2.new(1, -246, 0, 15),
                Font = Enum.Font.GothamMedium,
                TextSize = 10,
                TextColor3 = C.muted,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = "",
            }, rowFrame)

            -- Kanan Atas: "X Buildings Can Build It"
            local whereLbl = F.make("TextLabel", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -10, 0, 9),
                Size = UDim2.fromOffset(152, 16),
                Font = Enum.Font.GothamMedium,
                TextSize = 10,
                TextColor3 = C.muted,
                TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = "",
            }, rowFrame)

            -- Kanan Bawah: 1 TextBox ANGKA ONLY (pengganti +1 / +5) -> otomatis antri begitu diinput!
            local cancelAutoBtn = F.makeBtn(
                rowFrame,
                "X",
                UDim2.new(1, -152, 0, 41),
                UDim2.fromOffset(26, 34),
                C.bad,
                11
            )
            cancelAutoBtn.Visible = false

            local qtyBox = F.make("TextBox", {
                Name = "RowQtyBox",
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -10, 0, 41),
                Size = UDim2.fromOffset(142, 34),
                BackgroundColor3 = Color3.fromRGB(14, 22, 38),
                BorderSizePixel = 0,
                Font = Enum.Font.GothamBold,
                TextSize = 12,
                TextColor3 = C.text,
                PlaceholderColor3 = C.muted,
                PlaceholderText = "Jumlah (angka)...",
                Text = "",
                ClearTextOnFocus = false,
                TextXAlignment = Enum.TextXAlignment.Center,
            }, rowFrame)
            F.addCorner(qtyBox, 7)
            local qtyStroke = F.addStroke(qtyBox, C.accent, 1.2, 0.30)

            local blockedLbl = F.make("TextLabel", {
                BackgroundColor3 = C.cardAlt,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -10, 0, 41),
                Size = UDim2.fromOffset(146, 34),
                Font = Enum.Font.GothamBold,
                TextSize = 9,
                TextColor3 = C.muted,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = "",
                Visible = false,
            }, rowFrame)
            F.addCorner(blockedLbl, 7)

            local rowObj = {
                order = ord,
                catalogIdx = catalogIdx,
                frame = rowFrame,
                stroke = stroke,
                thumbImg = thumbImg,
                glyphLbl = glyphLbl,
                nameLbl = nameLbl,
                kindLbl = kindLbl,
                costLbl = costLbl,
                stockLbl = stockLbl,
                whereLbl = whereLbl,
                qtyBox = qtyBox,
                qtyStroke = qtyStroke,
                cancelAutoBtn = cancelAutoBtn,
                blockedLbl = blockedLbl,
            }
            UI.hqRows[ord.id] = rowObj

            local thisOrd = ord
            local sanitizing = false
            local lastSubmitAt = 0

            -- Strict ANGKA ONLY saat mengetik (langsung hapus huruf/spasi/simbol real-time)
            table.insert(S.connections, qtyBox:GetPropertyChangedSignal("Text"):Connect(function()
                if sanitizing then return end
                local raw = qtyBox.Text or ""
                local clean = raw:gsub("[^%d]", "")
                if #clean > 5 then clean = string.sub(clean, 1, 5) end
                if clean ~= raw then
                    sanitizing = true
                    qtyBox.Text = clean
                    sanitizing = false
                end
            end))

            -- Begitu selesai input (Enter ATAU klik luar kotak), OTOMATIS langsung antri bikin sebanyak angka itu!
            table.insert(S.connections, qtyBox.FocusLost:Connect(function()
                local raw = (qtyBox.Text or ""):gsub("[^%d]", "")
                if raw == "" then
                    sanitizing = true
                    qtyBox.Text = ""
                    sanitizing = false
                    return
                end
                local q = F.parseHqQty(raw)
                sanitizing = true
                qtyBox.Text = ""
                sanitizing = false
                if not q or q < 1 then return end
                local now = os.clock()
                if (now - lastSubmitAt) < 0.25 then return end
                lastSubmitAt = now
                F.placeMilitaryHqOrder(thisOrd, q, false)
            end))

            table.insert(S.connections, cancelAutoBtn.MouseButton1Click:Connect(function()
                local rem = F.removeHqAutoRemainder(thisOrd.id)
                local nm = F.getHqDisplayName(thisOrd, F.getHqPackView())
                if rem > 0 then
                    F.setHqStatus(string.format("Batal sisa Auto-Lanjut %s (%s unit).", nm, F.commas(rem)), C.warn)
                end
                pcall(F.safeRender)
            end))
        end
    end
    if catalogIdx > 0 then
        UI.hqRowsBuilt = true
    end
end

function F.renderHqTab(ctx)
    local okAll, errAll = pcall(function()
        F.ensureHqModules()
        F.refreshHqGuiThumbCache()
        F.ensureHqRows()
        local factories = (ctx and ctx.hqFactories) or F.scanHqFactories()
        local view = F.getHqPackView()

        local ls = LocalPlayer:FindFirstChild("leaderstats")
        local money = (ctx and ctx.money) or (ls and ls:FindFirstChild("Money") and tonumber(ls.Money.Value) or 0)

        local queuedByItem = {}
        local totalQueued, totalFree, activeFacs = 0, 0, 0
        for _, fac in ipairs(factories) do
            if fac:GetAttribute("UnderConstruction") ~= true then
                local okE, eff = pcall(F.getHqEffectiveQueue, fac)
                eff = (okE and type(eff) == "table") and eff or {}
                totalQueued = totalQueued + #eff
                totalFree = totalFree + math.max(0, D.HQ_MAX_QUEUE - #eff)
                if #eff > 0 and fac:GetAttribute("Operational") == true and fac:GetAttribute("Destroyed") ~= true then
                    activeFacs = activeFacs + 1
                end
                for _, qid in ipairs(eff) do
                    queuedByItem[qid] = (queuedByItem[qid] or 0) + 1
                end
            end
        end

        local totalRows = 0
        for _ in pairs(UI.hqRows) do totalRows = totalRows + 1 end

        -- Pre-check pack visibility agar tidak pernah memfilter habis seluruh katalog
        local packPassCount = 0
        local packPassMap = {}
        for orderId, row in pairs(UI.hqRows) do
            local pv = true
            if R.MilitaryPacks and R.MilitaryPacks.OrderVisible and view ~= nil then
                local okV, vis = pcall(R.MilitaryPacks.OrderVisible, row.order, view)
                if okV then pv = (vis == true) end
            end
            packPassMap[orderId] = pv
            if pv then packPassCount = packPassCount + 1 end
        end
        local ignorePackFilter = (totalRows > 0 and packPassCount == 0)

        local searchNeedle = string.lower(tostring(S.hqSearchText or ""):match("^%s*(.-)%s*$") or "")
        local visibleCount = 0

        for orderId, row in pairs(UI.hqRows) do
            local ord = row.order
            local catOk = (S.hqCategory == "All") or ((ord.category or "Firearms") == S.hqCategory)
            local packVis = ignorePackFilter or (packPassMap[orderId] ~= false)
            local dispName = F.getHqDisplayName(ord, view)
            local searchOk = true
            if searchNeedle ~= "" then
                local hay = string.lower(dispName .. " " .. tostring(ord.id) .. " " .. tostring(ord.category or "") .. " " .. tostring(ord.kindLabel or ""))
                searchOk = (string.find(hay, searchNeedle, 1, true) ~= nil)
            end

            local show = catOk and packVis and searchOk
            row.frame.Visible = show
            if show then
                visibleCount = visibleCount + 1
                local okB, blockedReason, totalMatch, readyMatch, itemFree = pcall(F.getHqOrderBlockedReason, ord, factories)
                if not okB then
                    blockedReason, totalMatch, readyMatch, itemFree = nil, #factories, #factories, totalFree
                end
                local orderable = (blockedReason == nil)

                -- Orderable items sorted first, preserving catalog order
                row.frame.LayoutOrder = (orderable and 0 or 10000) + row.catalogIdx

                -- Thumbnail asli (skin pack / WeaponOrders / Built-in / MilitaryHqGui)
                local thumbUrl = F.getHqThumbnail(ord, view)
                if row.thumbImg then
                    if row.thumbImg.Image ~= thumbUrl then row.thumbImg.Image = thumbUrl end
                    row.thumbImg.ImageTransparency = orderable and 0 or 0.45
                end
                if row.glyphLbl then
                    row.glyphLbl.Visible = (thumbUrl == "")
                end

                local qCnt = queuedByItem[orderId] or 0
                local autoCnt = F.getHqAutoRemainFor(orderId)
                local badges = ""
                if autoCnt > 0 then badges = badges .. string.format("  [Auto: +%s]", F.commas(autoCnt)) end
                row.nameLbl.Text = dispName .. badges
                row.nameLbl.TextColor3 = orderable and C.text or C.muted

                if row.kindLbl then
                    row.kindLbl.Text = F.getHqKindLine(ord)
                end

                local cost = tonumber(ord.moneyCost) or 0
                if R.WeaponOrders and R.WeaponOrders.MoneyCostFor then
                    local okC, cVal = pcall(R.WeaponOrders.MoneyCostFor, LocalPlayer, ord)
                    if okC and type(cVal) == "number" then cost = cVal end
                end
                local costStr = (cost > 0) and ("$" .. F.commas(cost)) or "$0"
                local moneyTag = (cost > money)
                    and string.format('<font color="#ef4444">%s</font>', costStr)
                    or string.format('<font color="#f8fafc">%s</font>', costStr)
                local costParts = {moneyTag}
                local inpList = (type(ord.inputs) == "table" and #ord.inputs > 0) and ord.inputs
                    or (D.HQ_BUILTIN_BY_ID and D.HQ_BUILTIN_BY_ID[orderId] and D.HQ_BUILTIN_BY_ID[orderId].inputs)
                if type(inpList) == "table" then
                    for _, inp in ipairs(inpList) do
                        if type(inp) == "table" then
                            local inpName = tostring(inp.displayName or "")
                            local colHex = "#cbd5e1"
                            local lowN = string.lower(inpName)
                            if string.find(lowN, "steel", 1, true) then colHex = "#94a3b8"
                            elseif string.find(lowN, "fuel", 1, true) then colHex = "#fbbf24"
                            elseif string.find(lowN, "chemical", 1, true) then colHex = "#a78bfa"
                            elseif string.find(lowN, "semiconductor", 1, true) then colHex = "#38bdf8"
                            elseif string.find(lowN, "electronic", 1, true) then colHex = "#60a5fa"
                            elseif string.find(lowN, "rare", 1, true) then colHex = "#f472b6"
                            elseif string.find(lowN, "bauxite", 1, true) then colHex = "#fb923c" end
                            table.insert(costParts, string.format('<font color="%s">%s %s</font>', colHex, F.commas(inp.amount or 0), inpName))
                        end
                    end
                end
                if row.costLbl then
                    row.costLbl.Text = table.concat(costParts, "   ")
                end

                local totalAttr = ord.totalAttribute or (orderId .. "Total")
                local stock = tonumber(LocalPlayer:GetAttribute(totalAttr)) or 0
                local stockExtra = ""
                if qCnt > 0 then stockExtra = stockExtra .. string.format(", %s Queued", F.commas(qCnt)) end
                if autoCnt > 0 then stockExtra = stockExtra .. string.format(", +%s Auto", F.commas(autoCnt)) end
                row.stockLbl.Text = string.format("%s In Stock Nationwide%s", F.commas(stock), stockExtra)
                row.stockLbl.TextColor3 = (qCnt > 0 or autoCnt > 0) and C.accent or C.muted

                if row.whereLbl then
                    local bldCnt = totalMatch or 0
                    if bldCnt > 0 then
                        row.whereLbl.Text = string.format("%d %s Can Build It", bldCnt, (bldCnt == 1) and "Building" or "Buildings")
                        row.whereLbl.TextColor3 = ((itemFree or 0) > 0) and C.muted or C.warn
                    else
                        row.whereLbl.Text = ""
                    end
                end

                row.qtyBox.Visible = orderable
                row.blockedLbl.Visible = not orderable
                if row.cancelAutoBtn then
                    row.cancelAutoBtn.Visible = orderable and (autoCnt > 0)
                end
                if orderable then
                    row.qtyBox.Size = (autoCnt > 0) and UDim2.fromOffset(112, 34) or UDim2.fromOffset(142, 34)
                    row.qtyBox.PlaceholderText = (autoCnt > 0)
                        and ("+Tambah (Auto:" .. F.commas(autoCnt) .. ")")
                        or "Ketik angka..."
                    if row.qtyStroke then
                        row.qtyStroke.Color = (autoCnt > 0) and C.warn or C.accent
                    end
                    row.stroke.Color = (autoCnt > 0) and C.warn or ((qCnt > 0) and C.accent or C.border)
                else
                    row.blockedLbl.Text = blockedReason or "Terkunci"
                    row.stroke.Color = C.border
                end
            end
        end

        local autoRemTotal = F.getHqAutoRemainTotal()
        UI.hqSummaryLbl.Text = string.format(
            "Military HQ  |  %s Orders Queued Across %d Buildings  |  Produk: %d  |  $%s",
            F.commas(totalQueued), #factories, visibleCount, F.commas(money)
        )

        if UI.hqStatusLbl then
            UI.hqStatusLbl.Text = S.hqStatusText
            UI.hqStatusLbl.TextColor3 = S.hqStatusColor or C.muted
        end

        if UI.hqClearAllBtn then
            if os.clock() < (S.hqClearConfirmUntil or 0) then
                UI.hqClearAllBtn.Text = "Yakin Clear?"
                UI.hqClearAllBtn.BackgroundColor3 = C.bad
            else
                UI.hqClearAllBtn.Text = "Clear Antrian"
                UI.hqClearAllBtn.BackgroundColor3 = Color3.fromRGB(127, 29, 29)
            end
        end

        if UI.hqEmptyLbl then
            UI.hqEmptyLbl.Visible = (visibleCount == 0)
            if visibleCount == 0 then
                UI.hqEmptyLbl.Text = string.format(
                    "Tidak ada produk cocok (Total: %d, Sumber: %s, Kat: %s, Cari: '%s'). Klik Refresh atau pilih 'Semua'.",
                    totalRows, tostring(S.hqCatalogSource), tostring(S.hqCategory), tostring(S.hqSearchText)
                )
            end
        end
        if UI.hqStopAutoBtn then
            UI.hqStopAutoBtn.Text = "Sisa: " .. F.commas(autoRemTotal)
            UI.hqStopAutoBtn.BackgroundColor3 = (autoRemTotal > 0) and C.bad or C.cardAlt
        end

        -- Explicit CanvasSize agar ScrollingFrame selalu tampil dan bisa di-scroll 100%
        if UI.hqListFrame then
            local contentH = (visibleCount > 0) and (visibleCount * 94 + 16) or 48
            UI.hqListFrame.CanvasSize = UDim2.fromOffset(0, contentH)
        end
    end)

    if not okAll then
        local msg = "HqRenderErr: " .. tostring(errAll)
        F.setHqStatus(msg, C.bad)
        if UI.hqEmptyLbl then
            UI.hqEmptyLbl.Visible = true
            UI.hqEmptyLbl.Text = msg
            UI.hqEmptyLbl.TextColor3 = C.bad
        end
        if UI.hqListFrame then
            UI.hqListFrame.CanvasSize = UDim2.fromOffset(0, 60)
        end
        warn("[BNC_AllInOne]", msg)
    end
end

-- ============================================================
-- AUTO-RESEARCH (RANK 1 -> RANK 8 + CHECKLIST FUNDING MAKSIMAL)
-- ============================================================
function F.ensureResearchModules()
    if not R.WeaponResearch then R.WeaponResearch = F.safeRequire("WeaponResearch") end
    if not R.MilitaryPacks then R.MilitaryPacks = F.safeRequire("MilitaryPacks") end
    if not R.ResearchAction or not R.ResearchResult then
        local rscRem = ReplicatedStorage:FindFirstChild("ResearchRemotes")
        if rscRem then
            if not R.ResearchAction then R.ResearchAction = rscRem:FindFirstChild("ResearchAction") end
            if not R.ResearchResult then R.ResearchResult = rscRem:FindFirstChild("ResearchResult") end
        end
    end
end

function F.findBestResearchOffice()
    local pr = Workspace:FindFirstChild("PlacedRoads")
    if not pr then return nil, 0, nil end
    local uid = LocalPlayer.UserId
    local tiers = (R.WeaponResearch and R.WeaponResearch.OfficeTiers) or {
        ["Small Sloparms Office"] = 1,
        ["Medium Sloparms Office"] = 2,
        ["Sloparms Office"] = 3,
    }
    local bestModel, bestTier, bestTpl = nil, 0, nil
    for _, m in ipairs(pr:GetChildren()) do
        if m:IsA("Model") and m:GetAttribute("PlacementOwnerUserId") == uid
            and m:GetAttribute("UnderConstruction") ~= true
            and m:GetAttribute("Destroyed") ~= true then
            local tpl = m:GetAttribute("RoadTemplateName")
            local t = tpl and tiers[tpl] or 0
            if t > bestTier then
                bestTier = t
                bestModel = m
                bestTpl = tpl
            end
        end
    end
    return bestModel, bestTier, bestTpl
end

function F.getResearchCatalog()
    F.ensureResearchModules()
    if not R.WeaponResearch or not R.WeaponResearch.GetOrderedItems then return {} end
    local ok, raw = pcall(R.WeaponResearch.GetOrderedItems)
    if not ok or type(raw) ~= "table" then return {} end
    local list = {}
    for _, item in ipairs(raw) do
        if type(item) == "table" and item.id then
            table.insert(list, item)
        end
    end
    -- Urutkan ketat dari terawal -> terakhir: Rank 1..8, lalu biaya termurah, lalu kolom
    table.sort(list, function(a, b)
        local ra, rb = tonumber(a.rank) or 99, tonumber(b.rank) or 99
        if ra ~= rb then return ra < rb end
        local ca, cb = tonumber(a.cost) or 0, tonumber(b.cost) or 0
        if ca ~= cb then return ca < cb end
        local cla, clb = tonumber(a.column) or 99, tonumber(b.column) or 99
        if cla ~= clb then return cla < clb end
        return tostring(a.id) < tostring(b.id)
    end)
    return list
end

function F.getResearchItemStatus(item, officeTpl, officeTier)
    if not item or not item.id then return "locked", "Invalid" end
    local activeId = tostring(LocalPlayer:GetAttribute("ResearchActive") or "")
    local isDone = false
    if R.WeaponResearch and R.WeaponResearch.IsResearched then
        local okR, r = pcall(R.WeaponResearch.IsResearched, LocalPlayer, item.id)
        if okR then isDone = (r == true) end
    else
        isDone = (LocalPlayer:GetAttribute("Research_" .. tostring(item.id)) == true)
    end
    if isDone then return "done", "Selesai" end
    if activeId == item.id then return "active", "Sedang Riset" end

    if R.MilitaryPacks and R.MilitaryPacks.IsLockedFor then
        local okP, locked = pcall(R.MilitaryPacks.IsLockedFor, LocalPlayer, item)
        if okP and locked then return "locked", "Butuh Pack Militer" end
    end
    if R.WeaponResearch and R.WeaponResearch.IsDevelopmentLocked then
        local okD, devLock = pcall(R.WeaponResearch.IsDevelopmentLocked, LocalPlayer, item)
        if okD and devLock then return "locked", "Terkunci Quest/Event" end
    end
    if officeTier <= 0 then
        return "locked", "Bangun Sloparms Office"
    end
    if R.WeaponResearch and R.WeaponResearch.TierAllows then
        local okT, allowed = pcall(R.WeaponResearch.TierAllows, officeTier, item)
        if okT and not allowed then
            local reqT = (R.WeaponResearch.RequiredOfficeTier and R.WeaponResearch.RequiredOfficeTier(item)) or 3
            return "locked", "Butuh Office Tier " .. tostring(reqT)
        end
    end
    if R.WeaponResearch and R.WeaponResearch.MissingBuilding then
        local okB, missBld = pcall(R.WeaponResearch.MissingBuilding, LocalPlayer, item)
        if okB and missBld then
            return "locked", "Butuh " .. tostring(missBld)
        end
    end
    if R.WeaponResearch and R.WeaponResearch.MissingPrerequisites then
        local okM, missing = pcall(R.WeaponResearch.MissingPrerequisites, LocalPlayer, item)
        if okM and type(missing) == "table" and #missing > 0 then
            return "prereq", "Syarat: " .. table.concat(missing, ", ")
        end
    end
    return "ready", "Siap Riset"
end

function F.getNextFundingClickCost(activeItem)
    if not activeItem or not activeItem.id then return 0, 0, 0 end
    local cost = tonumber(activeItem.cost) or 0
    local curFund = tonumber(LocalPlayer:GetAttribute("ResearchFunding")) or 0
    local remain = math.max(0, cost - curFund)
    if remain <= 0 then return 0, curFund, cost end
    local clicks = tonumber(LocalPlayer:GetAttribute("ResearchFundCount_" .. tostring(activeItem.id))) or 0
    local stepCost = (R.WeaponResearch and R.WeaponResearch.GetFundingCost)
        and R.WeaponResearch.GetFundingCost(activeItem.id, clicks)
        or (clicks * 250 * (clicks + 1) + 1000)
    return math.min(stepCost, remain), curFund, cost
end

function F.fundActiveResearchToMax(isAuto)
    F.ensureResearchModules()
    if not R.ResearchAction then
        if not isAuto then F.setRscStatus("ResearchRemotes.ResearchAction tidak ditemukan!", C.bad) end
        return 0
    end
    if S.rscBusy then return 0 end

    local office, officeTier = F.findBestResearchOffice()
    if not office or officeTier <= 0 then
        if not isAuto then F.setRscStatus("Bangun Sloparms Research Office dulu!", C.warn) end
        return 0
    end

    local activeId = tostring(LocalPlayer:GetAttribute("ResearchActive") or "")
    if activeId == "" then
        if not isAuto then F.setRscStatus("Tidak ada riset yang sedang berjalan untuk di-fund.", C.warn) end
        return 0
    end

    local activeItem = (R.WeaponResearch and R.WeaponResearch.Get) and R.WeaponResearch.Get(activeId) or nil
    if not activeItem then return 0 end

    local nextCost, curFund, maxCost = F.getNextFundingClickCost(activeItem)
    if nextCost <= 0 then
        if not isAuto then F.setRscStatus("Funding untuk " .. tostring(activeItem.displayName or activeId) .. " sudah MAKSIMAL 100%!", C.good) end
        return 0
    end

    local ls = LocalPlayer:FindFirstChild("leaderstats")
    local money = ls and ls:FindFirstChild("Money") and tonumber(ls.Money.Value) or 0
    if money < nextCost then
        if not isAuto then
            F.setRscStatus(string.format("Uang kurang untuk Fund (butuh $%s, punya $%s).", F.commas(nextCost), F.commas(money)), C.warn)
        end
        return 0
    end

    S.rscBusy = true
    local fired = 0
    local function doFundLoop()
        pcall(function()
            local maxIter = 80
            for _ = 1, maxIter do
                if not S.alive then break end
                if isAuto and (not S.rscAutoEnabled or not S.rscMaxFunding) then break end
                if tostring(LocalPlayer:GetAttribute("ResearchActive") or "") ~= activeId then break end
                local stepNeed = F.getNextFundingClickCost(activeItem)
                if stepNeed <= 0 then break end
                local lsNow = LocalPlayer:FindFirstChild("leaderstats")
                local moneyNow = lsNow and lsNow:FindFirstChild("Money") and tonumber(lsNow.Money.Value) or 0
                if moneyNow < stepNeed then break end
                R.ResearchAction:FireServer("FundResearch", office, activeId)
                fired = fired + 1
                task.wait(0.12)
            end
        end)
        S.rscBusy = false
        S.rscLastFundAt = os.clock()
        if fired > 0 then
            local _, fNow, fMax = F.getNextFundingClickCost(activeItem)
            local isMax = (fNow >= fMax and fMax > 0)
            F.setRscStatus(string.format("Funding %s: $%s / $%s (%s, +%dx fund)",
                tostring(activeItem.displayName or activeId), F.commas(fNow), F.commas(fMax),
                isMax and "MAX 100%" or "uang menipis", fired), isMax and C.good or C.accent)
            if S.alive and S.mainTab == "research" then pcall(F.safeRender) end
        end
    end

    if isAuto then
        task.spawn(doFundLoop)
    else
        task.spawn(doFundLoop)
    end
    return fired
end

function F.startResearchItem(item, isAuto)
    F.ensureResearchModules()
    if not R.ResearchAction then
        if not isAuto then F.setRscStatus("ResearchRemotes.ResearchAction tidak ditemukan!", C.bad) end
        return false
    end
    local office, officeTier, officeTpl = F.findBestResearchOffice()
    if not office or officeTier <= 0 then
        if not isAuto then F.setRscStatus("Bangun Sloparms Research Office dulu!", C.warn) end
        return false
    end
    local activeId = tostring(LocalPlayer:GetAttribute("ResearchActive") or "")
    if activeId ~= "" then
        if not isAuto then F.setRscStatus("Masih ada riset berjalan (" .. activeId .. "), tunggu selesai dulu.", C.warn) end
        return false
    end
    local st, reason = F.getResearchItemStatus(item, officeTpl, officeTier)
    if st ~= "ready" then
        if not isAuto then F.setRscStatus("Tidak bisa mulai " .. tostring(item.displayName or item.id) .. ": " .. tostring(reason), C.warn) end
        return false
    end

    S.rscLastActionAt = os.clock()
    R.ResearchAction:FireServer("StartResearch", office, item.id)
    F.setRscStatus(string.format("Memulai riset [Rank %d] %s...", tonumber(item.rank) or 1, tostring(item.displayName or item.id)), C.good)
    if S.rscMaxFunding then
        task.delay(0.45, function()
            if S.alive and S.rscMaxFunding and tostring(LocalPlayer:GetAttribute("ResearchActive") or "") == item.id then
                pcall(F.fundActiveResearchToMax, isAuto)
            end
        end)
    end
    if S.alive and S.mainTab == "research" then
        task.delay(0.25, function() if S.alive then pcall(F.safeRender) end end)
    end
    return true
end

function F.tickAutoResearch()
    if not S.rscAutoEnabled or S.rscBusy then return end
    F.ensureResearchModules()
    if not R.ResearchAction or not R.WeaponResearch then return end

    local office, officeTier, officeTpl = F.findBestResearchOffice()
    if not office or officeTier <= 0 then return end

    local activeId = tostring(LocalPlayer:GetAttribute("ResearchActive") or "")
    if activeId ~= "" then
        -- Jika checklist Funding Maksimal aktif, otomatis fund sampai mentok 100%!
        if S.rscMaxFunding and (os.clock() - (S.rscLastFundAt or 0)) >= 2.0 then
            local activeItem = R.WeaponResearch.Get and R.WeaponResearch.Get(activeId) or nil
            if activeItem then
                local nextCost = F.getNextFundingClickCost(activeItem)
                if nextCost > 0 then
                    local ls = LocalPlayer:FindFirstChild("leaderstats")
                    local money = ls and ls:FindFirstChild("Money") and tonumber(ls.Money.Value) or 0
                    if money >= nextCost then
                        F.fundActiveResearchToMax(true)
                    end
                end
            end
        end
        return
    end

    -- Tidak ada riset berjalan -> cari item paling awal (Rank 1 -> Rank 8) yang siap diriset!
    if (os.clock() - (S.rscLastActionAt or 0)) < 2.0 then return end
    local catalog = F.getResearchCatalog()
    for _, item in ipairs(catalog) do
        local st = F.getResearchItemStatus(item, officeTpl, officeTier)
        if st == "ready" then
            F.startResearchItem(item, true)
            return
        end
    end
end

function F.renderResearchTab(ctx)
    F.ensureResearchModules()
    local office, officeTier, officeTpl = F.findBestResearchOffice()
    local catalog = F.getResearchCatalog()
    local activeId = tostring(LocalPlayer:GetAttribute("ResearchActive") or "")
    local progress = math.clamp(tonumber(LocalPlayer:GetAttribute("ResearchProgress")) or 0, 0, 1)
    local curFund = tonumber(LocalPlayer:GetAttribute("ResearchFunding")) or 0

    local doneCount, readyCount = 0, 0
    local activeItem = nil
    local rowsData = {}
    for _, item in ipairs(catalog) do
        local st, reason = F.getResearchItemStatus(item, officeTpl, officeTier)
        if st == "done" then doneCount = doneCount + 1
        elseif st == "ready" then readyCount = readyCount + 1
        elseif st == "active" then activeItem = item end
        table.insert(rowsData, {item = item, st = st, reason = reason})
    end

    local officeTxt = officeTpl and (tostring(officeTpl) .. " (Tier " .. officeTier .. ")") or "BELUM ADA OFFICE!"
    UI.rscSummaryLbl.Text = string.format("Riset: %d / %d Selesai (Siap: %d)  |  Office: %s",
        doneCount, #catalog, readyCount, officeTxt)
    UI.rscSummaryLbl.TextColor3 = (officeTier > 0) and C.text or C.warn

    if activeItem then
        local maxCost = tonumber(activeItem.cost) or 0
        local fundPct = (maxCost > 0) and math.clamp(math.floor((curFund / maxCost) * 100 + 0.5), 0, 100) or 100
        local progPct = math.floor(progress * 100 + 0.5)
        UI.rscBarFill.Size = UDim2.fromScale(math.clamp(progress, 0.02, 1), 1)
        UI.rscBarFill.BackgroundColor3 = (fundPct >= 100) and C.good or C.purple
        UI.rscBarLbl.Text = string.format("Aktif: [R%d] %s  |  Progres: %d%%  |  Funding: $%s / $%s (%d%%)",
            tonumber(activeItem.rank) or 1, tostring(activeItem.displayName or activeId),
            progPct, F.commas(curFund), F.commas(maxCost), fundPct)
    else
        UI.rscBarFill.Size = UDim2.fromScale((#catalog > 0) and math.clamp(doneCount / #catalog, 0, 1) or 0, 1)
        UI.rscBarFill.BackgroundColor3 = (doneCount >= #catalog and #catalog > 0) and C.good or C.accent
        UI.rscBarLbl.Text = (doneCount >= #catalog and #catalog > 0)
            and "SEMUA RISET SELESAI 100%!"
            or "Tidak ada riset berjalan — aktifkan Auto-Research atau klik Mulai."
    end

    if UI.rscStatusLbl then
        UI.rscStatusLbl.Text = S.rscStatusText
        UI.rscStatusLbl.TextColor3 = S.rscStatusColor or C.muted
    end
    if UI.rscFilterBtn then
        UI.rscFilterBtn.Text = (S.rscFilterMode == "todo") and "Tampil: Belum Selesai"
            or ((S.rscFilterMode == "done") and "Tampil: Sudah Selesai" or "Tampil: Semua")
    end

    -- Urutkan tampilan: Aktif -> Siap (Rank 1..8) -> Prereq/Terkunci (Rank 1..8) -> Selesai (Rank 1..8)
    local stOrd = {active = 1, ready = 2, prereq = 3, locked = 4, done = 5}
    table.sort(rowsData, function(a, b)
        local sa, sb = stOrd[a.st] or 9, stOrd[b.st] or 9
        if sa ~= sb then return sa < sb end
        local ra, rb = tonumber(a.item.rank) or 99, tonumber(b.item.rank) or 99
        if ra ~= rb then return ra < rb end
        return (tonumber(a.item.cost) or 0) < (tonumber(b.item.cost) or 0)
    end)

    F.clearScroll(UI.rscListFrame)
    local shown = 0
    for _, entry in ipairs(rowsData) do
        local st = entry.st
        local passFilter = (S.rscFilterMode == "all")
            or (S.rscFilterMode == "todo" and st ~= "done")
            or (S.rscFilterMode == "done" and st == "done")
        if passFilter then
            shown = shown + 1
            local it = entry.item
            local row = F.make("Frame", {
                LayoutOrder = shown, Size = UDim2.new(1, -8, 0, 56),
                BackgroundColor3 = (st == "active") and Color3.fromRGB(28, 36, 62) or C.card,
                BorderSizePixel = 0,
            }, UI.rscListFrame)
            F.addCorner(row, 8)
            local borderCol = (st == "active") and C.purple or ((st == "ready") and C.accent or ((st == "done") and C.good or C.border))
            F.addStroke(row, borderCol, 1, (st == "active" or st == "ready") and 0.25 or 0.6)

            local titleCol = (st == "done") and C.good or ((st == "active" or st == "ready") and C.text or C.muted)
            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -125, 0, 18),
                Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = titleCol,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                Text = string.format("[Rank %d] %s", tonumber(it.rank) or 1, tostring(it.displayName or it.id)),
            }, row)

            local catTxt = (it.category == "Helicopters") and "Aircraft" or tostring(it.category or "Firearms")
            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -125, 0, 14),
                Font = Enum.Font.GothamMedium, TextSize = 9, TextColor3 = C.muted,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                Text = string.format("%s  |  Max Fund: $%s  |  Waktu: %s",
                    catTxt, F.commas(it.cost or 0), F.formatClock(it.time or 0)),
            }, row)

            local subCol = (st == "active") and C.purple or ((st == "ready") and C.accent or ((st == "done") and C.good or C.warn))
            F.make("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 39), Size = UDim2.new(1, -125, 0, 14),
                Font = Enum.Font.GothamMedium, TextSize = 9, TextColor3 = subCol,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                Text = tostring(entry.reason or ""),
            }, row)

            if st == "ready" and activeId == "" then
                local startB = F.makeBtn(row, "Mulai", UDim2.new(1, -96, 0.5, -13), UDim2.fromOffset(88, 26), C.accent, 10)
                local thisIt = it
                startB.MouseButton1Click:Connect(function()
                    F.startResearchItem(thisIt, false)
                end)
            elseif st == "active" then
                local fundB = F.makeBtn(row, "Fund Max", UDim2.new(1, -96, 0.5, -13), UDim2.fromOffset(88, 26), C.purple, 10)
                fundB.MouseButton1Click:Connect(function()
                    F.fundActiveResearchToMax(false)
                end)
            else
                local badgeTxt = (st == "done") and "SELESAI" or ((st == "ready") and "ANTRI" or "TERKUNCI")
                local badgeCol = (st == "done") and Color3.fromRGB(22, 101, 52) or C.cardAlt
                local tag = F.make("TextLabel", {
                    Position = UDim2.new(1, -96, 0.5, -12), Size = UDim2.fromOffset(88, 24),
                    BackgroundColor3 = badgeCol, BorderSizePixel = 0,
                    Font = Enum.Font.GothamBold, TextSize = 9,
                    TextColor3 = (st == "done") and Color3.new(1, 1, 1) or C.muted,
                    Text = badgeTxt,
                }, row)
                F.addCorner(tag, 6)
            end
        end
    end

    if shown == 0 then
        F.make("TextLabel", {
            Size = UDim2.new(1, -8, 0, 42), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium,
            TextSize = 11, TextColor3 = C.muted, Text = "Tidak ada item riset pada filter ini.",
        }, UI.rscListFrame)
    end
    UI.rscListFrame.CanvasSize = UDim2.fromOffset(0, math.max(shown * 61 + 12, 48))
end

function F.renderDumpTab(ctx)
    local maint = math.max(tonumber(LocalPlayer:GetAttribute("MaintenancePerCycle")) or 0, 0)
    local incCycle = tonumber(LocalPlayer:GetAttribute("IncomePerCycle")) or 0
    local offLost = tonumber(LocalPlayer:GetAttribute("OfficeIncomeLost")) or 0
    local airInc = tonumber(LocalPlayer:GetAttribute("AirportIncomePerCycle")) or 0
    local railInc = tonumber(LocalPlayer:GetAttribute("RailIncomePerCycle")) or 0
    local taper = tonumber(LocalPlayer:GetAttribute("PassiveIncomeTaper")) or 1
    local polMoney = tonumber(LocalPlayer:GetAttribute("Politics_Money")) or 1
    local resGross = math.floor(ctx.pop * (math.max(ctx.happy, 0) / 100 + 1)) + ctx.resBonus
    local grossBase = resGross + ctx.shopInc + airInc + railInc
    local capLimit = ((R.ProgressionConfig and R.ProgressionConfig.PassiveFullUpTo) or 14000) + math.floor(maint)

    UI.dmpPreviewLbl.Text = table.concat({
        "RINGKASAN EKONOMI LIVE",
        "----------------------------------------",
        string.format("City Level      : %d", ctx.cityLvl),
        string.format("Population      : %s  (Happiness: %d)", F.commas(ctx.pop), ctx.happy),
        string.format("Citizens Served : %s  (Kurang: %s)", F.commas(ctx.served), F.commas(ctx.short)),
        "",
        string.format("Residences      : +$%s", F.commas(resGross)),
        string.format("Shops+Off+Hotel : +$%s", F.commas(ctx.shopInc)),
        string.format("Airport + Rail  : +$%s + $%s", F.commas(airInc), F.commas(railInc)),
        string.format("Gross Base      : $%s (Politics %.2fx)", F.commas(grossBase), polMoney),
        string.format("Upkeep/Cycle    : -$%s", F.commas(maint)),
        string.format("Passive Cap     : $%s (%s)", F.commas(capLimit), grossBase > capLimit and "OVER CAP -> 10%" or "AMAN"),
        string.format("Taper Ratio     : %.3f", taper),
        string.format("IncomePerCycle  : $%s", F.commas(incCycle)),
        string.format("Net Payday      : %s$%s", (incCycle - maint >= 0) and "+" or "-", F.commas(math.abs(incCycle - maint))),
        string.format("OfficeLost      : -$%s", F.commas(offLost)),
        "",
        string.format("Shop Belum Max  : %d / %d", ctx.shopUnmaxedTotal, ctx.shopTotalReady),
        string.format("Port Bisa Upg   : %d / %d (Sea: $%s)", ctx.portUpgCount, #ctx.portList, F.commas(ctx.seaEarned)),
        string.format("Pabrik Idle     : %d / %d (Penuh: %d)", ctx.totalIdle, ctx.totalFactories, ctx.totalFull),
        string.format("Missle Status   : %s (Siap: %d rudal)", #ctx.warEnemies > 0 and "PERANG" or "DAMAI", ctx.cmbReadyShots),
        string.format("Skuadron Air    : %d / %d siap tempur (Parkir: %d)", ctx.airReady, ctx.airOwned, ctx.airParked),
        string.format("Air Defense     : %d baterai (%s/%s, Kosong: %d, Mati: %d)", ctx.adTotal, F.commas(ctx.adAmmo), F.commas(ctx.adMag), ctx.adEmpty, ctx.adDisabled),
        string.format("Oil Rigs        : %d/3 dikuasai (Rig Conquest: %s | Fase: %s)", ctx.rigOwnedCount or 0, S.rigEnabled and "ON" or "OFF", tostring(S.rigPhase)),
        string.format("Mainland Sites  : %d/%d dikuasai (Helipad: %s | Darat: %s [%d/100, %s])",
            ctx.landOwnedCount or 0, #(ctx.landSites or {}),
            S.landEnabled and "ON" or "OFF",
            S.landGroundEnabled and "ON" or "OFF",
            S.landGroundCount or 0, tostring(S.landGroundPhase)),
        string.format("Military HQ     : %d pabrik (Antrian: %s | Slot Kosong: %s | Auto-Sisa: %s)",
            #(ctx.hqFactories or {}), F.commas(ctx.hqQueuedTotal or 0), F.commas(ctx.hqFreeSlots or 0), F.commas(ctx.hqAutoRemainTotal or 0)),
        string.format("Research        : Auto=%s | MaxFund=%s | Aktif=%s",
            S.rscAutoEnabled and "ON" or "OFF", S.rscMaxFunding and "ON" or "OFF",
            tostring(LocalPlayer:GetAttribute("ResearchActive") or "-")),
        string.format("Bangunan Rusak  : %d (%d bisa repair)", #ctx.brokenEntries, ctx.repCount),
    }, "\n")
end

-- ============================================================
-- INSTANT TOGGLE BUTTON SYNC (0ms, TANPA TUNGGU SCANNER)
-- ============================================================
function F.setNavBadge(tabKey, badgeTxt, badgeCol, isActive, activeCol)
    local item = UI.navItems and UI.navItems[tabKey]
    if not item then return end
    local col = activeCol or C.accent
    if isActive then
        item.btn.BackgroundColor3 = C.sidebarActive
        item.ind.Visible = true
        item.ind.BackgroundColor3 = col
        item.lbl.TextColor3 = C.text
        item.tagLbl.TextColor3 = col
        item.stroke.Color = col
        item.stroke.Transparency = 0.25
    else
        item.btn.BackgroundColor3 = C.card
        item.ind.Visible = false
        item.lbl.TextColor3 = C.muted
        item.tagLbl.TextColor3 = C.muted
        item.stroke.Color = C.border
        item.stroke.Transparency = 0.72
    end
    if badgeTxt and badgeTxt ~= "" then
        item.badgeBg.Visible = true
        item.badgeBg.BackgroundColor3 = badgeCol or C.cardAlt
        item.badgeLbl.Text = badgeTxt
        item.badgeLbl.TextColor3 = Color3.new(1, 1, 1)
    else
        item.badgeBg.Visible = false
    end
end

function F.syncToggleButtons()
    if UI.shopAutoBtn then
        UI.shopAutoBtn.Text = "Auto-Upg Served: " .. (S.shopAutoEnabled and "ON" or "OFF")
        UI.shopAutoBtn.BackgroundColor3 = S.shopAutoEnabled and C.good or C.cardAlt
    end
    if UI.autoStartBtn then
        UI.autoStartBtn.Text = "Auto-Start Baru: " .. (S.autoStartEnabled and "ON" or "OFF")
        UI.autoStartBtn.BackgroundColor3 = S.autoStartEnabled and C.good or C.cardAlt
    end
    if UI.autoSellBtn then
        if S.autoSellMode == "factory" then
            UI.autoSellBtn.Text = "Auto-Sell Penuh: PABRIK"; UI.autoSellBtn.BackgroundColor3 = C.good
        elseif S.autoSellMode == "all" then
            UI.autoSellBtn.Text = "Auto-Sell Penuh: SEMUA"; UI.autoSellBtn.BackgroundColor3 = C.warn
        else
            UI.autoSellBtn.Text = "Auto-Sell Penuh: OFF"; UI.autoSellBtn.BackgroundColor3 = C.cardAlt
        end
    end
    if UI.autoSellKeepBtn then
        UI.autoSellKeepBtn.Text = S.autoSellKeepOne and "Mode: Sisakan 1 Batch" or "Mode: Habiskan (0)"
        UI.autoSellKeepBtn.BackgroundColor3 = S.autoSellKeepOne and C.accent or C.cardAlt
    end
    if UI.portAutoBtn then
        UI.portAutoBtn.Text = "Auto-Upgrade Port: " .. (S.portAutoEnabled and "ON" or "OFF")
        UI.portAutoBtn.BackgroundColor3 = S.portAutoEnabled and C.good or C.cardAlt
    end
    if UI.cmbAutoBtn then
        UI.cmbAutoBtn.Text = "Auto-Fire Perang: " .. (S.cmbAutoEnabled and "ON" or "OFF")
        UI.cmbAutoBtn.BackgroundColor3 = S.cmbAutoEnabled and C.good or C.cardAlt
    end
    if UI.cmbHarassBtn then
        UI.cmbHarassBtn.Text = "Harass Mainland SRBM: " .. (S.cmbHarassMainland and "ON" or "OFF")
        UI.cmbHarassBtn.BackgroundColor3 = S.cmbHarassMainland and C.good or C.cardAlt
    end
    if UI.cmbHarassDroneBtn then
        UI.cmbHarassDroneBtn.Text = "Harass Mainland Drone: " .. (S.cmbHarassDrone and "ON" or "OFF")
        UI.cmbHarassDroneBtn.BackgroundColor3 = S.cmbHarassDrone and C.good or C.cardAlt
    end
    if UI.cmbDropdownPanel then
        UI.cmbDropdownPanel.Visible = S.cmbDropdownOpen
    end
    if UI.airSubStrikeBtn then
        UI.airSubStrikeBtn.BackgroundColor3 = (S.airSubTab == "strike") and C.bad or C.card
    end
    if UI.airSubLoadoutBtn then
        UI.airSubLoadoutBtn.BackgroundColor3 = (S.airSubTab == "loadout") and C.purple or C.card
    end
    if UI.airStrikeWrap then UI.airStrikeWrap.Visible = (S.airSubTab == "strike") end
    if UI.airLoadoutWrap then UI.airLoadoutWrap.Visible = (S.airSubTab == "loadout") end
    if UI.airAutoBtn then
        UI.airAutoBtn.Text = "Auto-Strike: " .. (S.airAutoStrike and "ON" or "OFF")
        UI.airAutoBtn.BackgroundColor3 = S.airAutoStrike and C.bad or C.cardAlt
    end
    if UI.airAutoRtbBtn then
        UI.airAutoRtbBtn.Text = "Auto-RTB Habis: " .. (S.airAutoRtb and "ON" or "OFF")
        UI.airAutoRtbBtn.BackgroundColor3 = S.airAutoRtb and C.good or C.cardAlt
    end
    if UI.airMainlandPatrolBtn then
        UI.airMainlandPatrolBtn.Text = "Mainland Patrol (Pantai + Dalam): " .. (S.airMainlandPatrol and "ON" or "OFF")
        UI.airMainlandPatrolBtn.BackgroundColor3 = S.airMainlandPatrol and C.good or C.cardAlt
    end
    if UI.adAutoReloadBtn then
        UI.adAutoReloadBtn.Text = "Auto-Reload AD: " .. (S.adAutoReload and "ON" or "OFF")
        UI.adAutoReloadBtn.BackgroundColor3 = S.adAutoReload and C.good or C.cardAlt
    end
    if UI.adAutoModeBtn then
        UI.adAutoModeBtn.Text = (S.adAutoMode == "any") and "Auto-Reload: Saat Berkurang (<100%)" or "Auto-Reload: Saat Kosong (0)"
    end
    if UI.rigToggleBtn then
        UI.rigToggleBtn.Text = S.rigEnabled and "Rig Conquest: ON" or "Rig Conquest: OFF"
        UI.rigToggleBtn.BackgroundColor3 = S.rigEnabled and C.good or C.cardAlt
    end
    if UI.rigAutoRepBtn then
        UI.rigAutoRepBtn.Text = S.rigAutoRepair and "Auto-Repair Port: ON" or "Auto-Repair Port: OFF"
        UI.rigAutoRepBtn.BackgroundColor3 = S.rigAutoRepair and C.good or C.cardAlt
    end
    if UI.landSubHeliBtn then
        UI.landSubHeliBtn.BackgroundColor3 = (S.landSubTab == "heli") and C.accent or C.card
    end
    if UI.landSubGroundBtn then
        UI.landSubGroundBtn.BackgroundColor3 = (S.landSubTab == "ground") and C.good or C.card
    end
    if UI.landHeliWrap then UI.landHeliWrap.Visible = (S.landSubTab == "heli") end
    if UI.landGroundWrap then UI.landGroundWrap.Visible = (S.landSubTab == "ground") end
    if UI.landToggleBtn then
        UI.landToggleBtn.Text = S.landEnabled and "Mainland Helipad: ON" or "Mainland Helipad: OFF"
        UI.landToggleBtn.BackgroundColor3 = S.landEnabled and C.good or C.cardAlt
    end
    if UI.landGroundToggleBtn then
        UI.landGroundToggleBtn.Text = S.landGroundEnabled and "Pasukan Darat: ON" or "Pasukan Darat: OFF"
        UI.landGroundToggleBtn.BackgroundColor3 = S.landGroundEnabled and C.good or C.cardAlt
    end
    if UI.landTransportToggleBtn then
        UI.landTransportToggleBtn.Text = S.landTransportEnabled and "Transport + Kawal: ON" or "Transport + Kawal: OFF"
        UI.landTransportToggleBtn.BackgroundColor3 = S.landTransportEnabled and C.good or C.cardAlt
    end
    if UI.landFilterBtn then
        UI.landFilterBtn.Text = (S.landFilterMode == "deposits") and "Target: Deposits (14)"
            or ((S.landFilterMode == "zones") and "Target: Zones (7)" or "Target: Semua Mainland")
    end
    if UI.landAutoRecruitBtn then
        UI.landAutoRecruitBtn.Text = S.landAutoRecruit and "Auto-Rekrut: ON" or "Auto-Rekrut: OFF"
        UI.landAutoRecruitBtn.BackgroundColor3 = S.landAutoRecruit and C.good or C.cardAlt
    end
    if UI.espBtn then
        UI.espBtn.Text = "ESP Merah: " .. (S.espEnabled and "ON" or "OFF")
        UI.espBtn.BackgroundColor3 = S.espEnabled and C.bad or C.cardAlt
    end
    if UI.autoRepairBtn then
        UI.autoRepairBtn.Text = "Auto-Repair: " .. (S.autoRepairEnabled and "ON" or "OFF")
        UI.autoRepairBtn.BackgroundColor3 = S.autoRepairEnabled and C.good or C.cardAlt
    end
    if UI.hqAutoRemainBtn then
        UI.hqAutoRemainBtn.Text = "Auto-Lanjut: " .. (S.hqAutoRemainEnabled and "ON" or "OFF")
        UI.hqAutoRemainBtn.BackgroundColor3 = S.hqAutoRemainEnabled and C.good or C.cardAlt
    end
    if UI.hqStopAutoBtn then
        local remCnt = F.getHqAutoRemainTotal()
        UI.hqStopAutoBtn.Text = "Sisa: " .. F.commas(remCnt)
        UI.hqStopAutoBtn.BackgroundColor3 = (remCnt > 0) and C.bad or C.cardAlt
    end
    if UI.hqCatBtns then
        for catId, btn in pairs(UI.hqCatBtns) do
            btn.BackgroundColor3 = (S.hqCategory == catId) and C.accent or C.cardAlt
        end
    end
    if UI.rscAutoBtn then
        UI.rscAutoBtn.Text = "Auto-Research (Awal->Akhir): " .. (S.rscAutoEnabled and "ON" or "OFF")
        UI.rscAutoBtn.BackgroundColor3 = S.rscAutoEnabled and C.good or C.cardAlt
    end
    if UI.rscFundCheckBtn then
        UI.rscFundCheckBtn.Text = (S.rscMaxFunding and "[✓] Funding Maksimal: ON" or "[ ] Funding Maksimal: OFF")
        UI.rscFundCheckBtn.BackgroundColor3 = S.rscMaxFunding and C.good or C.cardAlt
    end

    -- Sinkronkan highlight tab aktif di sidebar & jumlah modul auto aktif secara instan (0ms)
    if UI.navItems then
        for k, it in pairs(UI.navItems) do
            local act = (S.mainTab == k)
            it.btn.BackgroundColor3 = act and C.sidebarActive or C.card
            it.ind.Visible = act
            it.lbl.TextColor3 = act and C.text or C.muted
            it.tagLbl.TextColor3 = act and it.ind.BackgroundColor3 or C.muted
            it.stroke.Transparency = act and 0.25 or 0.72
            if not act then it.stroke.Color = C.border end
        end
    end
    if UI.sidebarAutoLbl then
        local activeAuto = 0
        if S.shopAutoEnabled then activeAuto = activeAuto + 1 end
        if S.autoStartEnabled then activeAuto = activeAuto + 1 end
        if S.autoSellMode ~= "off" then activeAuto = activeAuto + 1 end
        if S.portAutoEnabled then activeAuto = activeAuto + 1 end
        if S.cmbAutoEnabled then activeAuto = activeAuto + 1 end
        if S.cmbHarassMainland then activeAuto = activeAuto + 1 end
        if S.cmbHarassDrone then activeAuto = activeAuto + 1 end
        if S.airAutoStrike then activeAuto = activeAuto + 1 end
        if S.airMainlandPatrol then activeAuto = activeAuto + 1 end
        if S.adAutoReload then activeAuto = activeAuto + 1 end
        if S.rigEnabled then activeAuto = activeAuto + 1 end
        if S.landEnabled then activeAuto = activeAuto + 1 end
        if S.landGroundEnabled then activeAuto = activeAuto + 1 end
        if #S.hqAutoQueue > 0 then activeAuto = activeAuto + 1 end
        if S.rscAutoEnabled then activeAuto = activeAuto + 1 end
        if S.autoRepairEnabled then activeAuto = activeAuto + 1 end
        local hintKey = (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled) and "Tap BNC" or "RShift"
        UI.sidebarAutoLbl.Text = string.format("Auto Aktif: %d  |  %s", activeAuto, hintKey)
        UI.sidebarAutoLbl.TextColor3 = (activeAuto > 0) and C.good or C.muted
    end
end

-- ============================================================
-- MASTER RENDER
-- ============================================================
function F.render()
    if not S.alive then return end

    -- Selalu sinkronkan tombol ON/OFF & halaman aktif PALING DULU agar teks tombol tidak pernah tertinggal!
    pcall(F.syncToggleButtons)
    if not S.minimized then
        UI.pageServed.Visible = (S.mainTab == "served")
        UI.pageShop.Visible = (S.mainTab == "shop")
        UI.pageFactory.Visible = (S.mainTab == "factory")
        UI.pagePorts.Visible = (S.mainTab == "ports")
        UI.pageCombat.Visible = (S.mainTab == "combat")
        UI.pageAir.Visible = (S.mainTab == "air")
        UI.pageAd.Visible = (S.mainTab == "ad")
        UI.pageRig.Visible = (S.mainTab == "rig")
        UI.pageLand.Visible = (S.mainTab == "land")
        UI.pageHq.Visible = (S.mainTab == "hq")
        UI.pageRsc.Visible = (S.mainTab == "research")
        UI.pageBroken.Visible = (S.mainTab == "broken")
        UI.pageDump.Visible = (S.mainTab == "dump")
    end

    local okCity, ownedSupportMap, shopUpgGroups, factoryGroups, brokenEntries, repCount, repCost = pcall(F.scanCity)
    if not okCity then
        warn("[BNC_AllInOne] scanCity err:", ownedSupportMap)
        ownedSupportMap, shopUpgGroups, factoryGroups, brokenEntries, repCount, repCost = {}, {}, {}, {}, 0, 0
    end
    local okPort, portList, portUpgCount, portNextCost, portNextRare, seaEarned, totalShips = pcall(F.scanPorts)
    if not okPort then
        warn("[BNC_AllInOne] scanPorts err:", portList)
        portList, portUpgCount, portNextCost, portNextRare, seaEarned, totalShips = {}, 0, 0, 0, 0, 0
    end
    local okWar, warEnemies = pcall(F.getWarEnemies)
    if not okWar then
        warn("[BNC_AllInOne] getWarEnemies err:", warEnemies)
        warEnemies = {}
    end
    local okCmb, cmbGroups, _, cmbOwned, cmbReady, cmbReadyShots, cmbFiltReady, cmbFiltShots = pcall(F.scanCombatLaunchers)
    if not okCmb then
        warn("[BNC_AllInOne] scanCombatLaunchers err:", cmbGroups)
        cmbGroups, cmbOwned, cmbReady, cmbReadyShots, cmbFiltReady, cmbFiltShots = {}, 0, 0, 0, 0, 0
    end
    local okAir, airGroups, _, airOwned, airReady, airParked, airFlying, airEmpty = pcall(F.scanOwnAircraft)
    if not okAir then
        warn("[BNC_AllInOne] scanOwnAircraft err:", airGroups)
        airGroups, airOwned, airReady, airParked, airFlying, airEmpty = {}, 0, 0, 0, 0, 0
    end
    local okAd, adGroups, _, adTotal, adAmmo, adMag, adEmpty, adLow, adReloading, adDisabled = pcall(F.scanAirDefense)
    if not okAd then
        warn("[BNC_AllInOne] scanAirDefense err:", adGroups)
        adGroups, adTotal, adAmmo, adMag, adEmpty, adLow, adReloading, adDisabled = {}, 0, 0, 0, 0, 0, 0, 0
    end
    local okRigZ, rigZones = pcall(F.getRigZones)
    if not okRigZ then rigZones = {} end
    local okRigS, rigShips, rigByModel = pcall(F.scanOwnShips)
    if not okRigS then rigShips, rigByModel = {}, {} end
    local rigOwnedCount = 0
    for _, rz in ipairs(rigZones) do if rz.isMine then rigOwnedCount = rigOwnedCount + 1 end end
    local okLandS, landSites = pcall(F.getMainlandSites)
    if not okLandS then landSites = {} end
    local okLandH, landHelis = pcall(F.scanHelipadTransports)
    if not okLandH then landHelis = {} end
    local landOwnedCount = 0
    for _, lsItem in ipairs(landSites) do if lsItem.isMine then landOwnedCount = landOwnedCount + 1 end end
    local okHq, hqFactories = pcall(F.scanHqFactories)
    if not okHq or type(hqFactories) ~= "table" then hqFactories = {} end
    local hqQueuedTotal, hqFreeSlots = 0, 0
    for _, hf in ipairs(hqFactories) do
        if hf:GetAttribute("UnderConstruction") ~= true then
            local okE, eff = pcall(F.getHqEffectiveQueue, hf)
            eff = (okE and type(eff) == "table") and eff or {}
            hqQueuedTotal = hqQueuedTotal + #eff
            hqFreeSlots = hqFreeSlots + math.max(0, D.HQ_MAX_QUEUE - #eff)
        end
    end
    local hqAutoRemainTotal = F.getHqAutoRemainTotal()
    pcall(F.applyEsp, brokenEntries)

    local ls = LocalPlayer:FindFirstChild("leaderstats")
    local pop = ls and ls:FindFirstChild("Population") and tonumber(ls.Population.Value) or 0
    local happy = ls and ls:FindFirstChild("Happiness") and tonumber(ls.Happiness.Value) or 0
    local shopInc = ls and ls:FindFirstChild("ShopIncome") and tonumber(ls.ShopIncome.Value) or 0
    local resBonus = ls and ls:FindFirstChild("ResidenceIncomeBonus") and tonumber(ls.ResidenceIncomeBonus.Value) or 0
    local cityLvl = ls and ls:FindFirstChild("CityLevel") and tonumber(ls.CityLevel.Value)
        or tonumber(LocalPlayer:GetAttribute("HighestCityLevel")) or 5
    local served = tonumber(LocalPlayer:GetAttribute("CitizenSupportCapacity")) or 0
    local short = tonumber(LocalPlayer:GetAttribute("UnsupportedCitizens"))
    if short == nil then short = math.max(pop - served, 0) end

    local shopTotalReady, shopUnmaxedTotal, shopNextStepCost, shopServedUnmaxed = 0, 0, 0, 0
    local shopGroupList = {}
    for _, sg in pairs(shopUpgGroups) do
        table.insert(shopGroupList, sg)
        shopTotalReady = shopTotalReady + sg.readyCount
        shopUnmaxedTotal = shopUnmaxedTotal + sg.unmaxedCount
        shopNextStepCost = shopNextStepCost + sg.costNextStep
        if sg.baseSup > 0 then shopServedUnmaxed = shopServedUnmaxed + sg.unmaxedCount end
    end

    local totalFactories, totalIdle, totalUpg, totalFull = 0, 0, 0, 0
    local facGroupList = {}
    for _, g in pairs(factoryGroups) do
        table.insert(facGroupList, g)
        if g.defaultOrder then
            totalFactories = totalFactories + #g.readyModels
            totalIdle = totalIdle + #g.idleModels
        end
        totalUpg = totalUpg + #g.upgradableModels
        totalFull = totalFull + (g.fullCount or 0)
    end

    local money = ls and ls:FindFirstChild("Money") and tonumber(ls.Money.Value) or 0
    if S.minimized then
        if UI.hdrPills then UI.hdrPills.Visible = false end
        UI.titleLbl.Size = UDim2.new(1, -168, 1, 0)
        UI.titleLbl.Text = string.format("Srv:%s | Shop:%d | Fac:%d | %s | Air:%d | AD:%d | Rig:%d/3 | Lnd:%d/%d | Rsk:%d",
            (short > 0) and ("-" .. F.commas(short)) or "OK", shopUnmaxedTotal, totalIdle,
            (#warEnemies > 0) and ("WAR:" .. cmbFiltShots) or "PEACE", airReady, adEmpty, rigOwnedCount, landOwnedCount, #landSites, #brokenEntries)
        return
    else
        if UI.hdrPills then UI.hdrPills.Visible = true end
        UI.titleLbl.Size = UDim2.new(0, 200, 1, 0)
        UI.titleLbl.Text = "Build & Conquer  v3.9.1"
        if UI.hdrMoneyPill then
            UI.hdrMoneyPill.Text = "$" .. F.commas(money)
        end
        if UI.hdrWarPill then
            local inWar = #warEnemies > 0
            local hasInc = (S.warIncomingCount or 0) > 0
            UI.hdrWarPill.Text = hasInc and ("INCOMING (" .. math.max(#warEnemies, 1) .. ")")
                or (inWar and ("PERANG (" .. #warEnemies .. ")") or (S.warStateMobilising and "MOBILISING" or "DAMAI"))
            UI.hdrWarPill.TextColor3 = (inWar or hasInc) and C.bad or (S.warStateMobilising and C.warn or C.good)
            local stW = UI.hdrWarPill:FindFirstChildOfClass("UIStroke")
            if stW then stW.Color = (inWar or hasInc) and C.bad or (S.warStateMobilising and C.warn or C.good) end
        end
    end

    F.setNavBadge("served", (short > 0) and ("-" .. F.commas(short)) or "OK", (short > 0) and C.warn or C.good, S.mainTab == "served", C.accent)
    F.setNavBadge("shop", (shopUnmaxedTotal > 0) and tostring(shopUnmaxedTotal) or (S.shopAutoEnabled and "ON" or ""),
        (shopUnmaxedTotal > 0) and C.purple or C.good, S.mainTab == "shop", C.purple)
    F.setNavBadge("factory", (totalIdle > 0) and tostring(totalIdle) or ((S.autoStartEnabled or S.autoSellMode ~= "off") and "AUTO" or ""),
        (totalIdle > 0) and C.warn or C.good, S.mainTab == "factory", C.accent)
    F.setNavBadge("ports", (portUpgCount > 0) and tostring(portUpgCount) or (S.portAutoEnabled and "AUTO" or ""),
        (portUpgCount > 0) and C.accent or C.good, S.mainTab == "ports", C.accent)
    local cmbHarassTag = (S.cmbHarassMainland and S.cmbHarassDrone) and "S+D"
        or (S.cmbHarassMainland and "SRBM" or (S.cmbHarassDrone and "DRN" or nil))
    local cmbBadgeTxt = (#warEnemies > 0) and ("W:" .. cmbFiltShots)
        or (cmbHarassTag or (S.cmbAutoEnabled and "AUTO" or tostring(cmbFiltShots)))
    local cmbBadgeCol = (#warEnemies > 0) and C.bad
        or (cmbHarassTag and C.warn or (S.cmbAutoEnabled and C.good or C.cardAlt))
    F.setNavBadge("combat", cmbBadgeTxt, cmbBadgeCol, S.mainTab == "combat", C.bad)
    F.setNavBadge("air", (S.airMainlandPatrol or S.airAutoStrike) and "ON" or ((airReady > 0) and tostring(airReady) or ""),
        (S.airMainlandPatrol or S.airAutoStrike) and C.good or C.accent, S.mainTab == "air", C.accent)
    F.setNavBadge("ad", (adEmpty > 0) and ("!" .. adEmpty) or ((adLow > 0) and tostring(adLow) or (S.adAutoReload and "ON" or "")),
        (adEmpty > 0) and C.bad or ((adLow > 0) and C.warn or C.good), S.mainTab == "ad", C.good)
    F.setNavBadge("rig", (S.rigPhase == "HANDOVER") and "SWAP" or (rigOwnedCount .. "/3"),
        (S.rigPhase == "HANDOVER") and C.warn or (S.rigEnabled and ((rigOwnedCount >= 3) and C.good or C.accent) or C.cardAlt),
        S.mainTab == "rig", C.accent)
    local landAnyOn = S.landEnabled or S.landGroundEnabled
    local landBadgeTxt = (#landSites > 0) and (landOwnedCount .. "/" .. #landSites) or (landAnyOn and "ON" or "")
    local landBadgeCol = landAnyOn and ((#landSites > 0 and landOwnedCount >= #landSites) and C.good or C.accent) or C.cardAlt
    if S.landGroundEnabled then
        if S.landGroundPhase == "COMBAT" then
            landBadgeTxt = "WAR"; landBadgeCol = C.bad
        elseif S.landGroundPhase == "RALLY" then
            landBadgeTxt = "RLY"; landBadgeCol = C.warn
        elseif S.landGroundPhase == "ASSAULT" then
            landBadgeTxt = "ATT"; landBadgeCol = C.purple
        end
    end
    F.setNavBadge("land", landBadgeTxt, landBadgeCol, S.mainTab == "land", C.accent)
    local hqBadgeTxt = (hqAutoRemainTotal > 0) and ("+" .. F.commas(hqAutoRemainTotal)) or ((hqQueuedTotal > 0) and F.commas(hqQueuedTotal) or "")
    local hqBadgeCol = (hqAutoRemainTotal > 0) and C.warn or ((hqQueuedTotal > 0) and C.accent or C.cardAlt)
    F.setNavBadge("hq", hqBadgeTxt, hqBadgeCol, S.mainTab == "hq", C.accent)
    local rscAct = tostring(LocalPlayer:GetAttribute("ResearchActive") or "")
    local rscBadgeTxt = (rscAct ~= "") and (math.floor((tonumber(LocalPlayer:GetAttribute("ResearchProgress")) or 0) * 100 + 0.5) .. "%")
        or (S.rscAutoEnabled and "ON" or "")
    local rscBadgeCol = (rscAct ~= "") and C.purple or (S.rscAutoEnabled and C.good or C.cardAlt)
    F.setNavBadge("research", rscBadgeTxt, rscBadgeCol, S.mainTab == "research", C.purple)
    F.setNavBadge("broken", (#brokenEntries > 0) and tostring(#brokenEntries) or (S.autoRepairEnabled and "ON" or "OK"),
        (#brokenEntries > 0) and C.bad or C.good, S.mainTab == "broken", C.bad)
    F.setNavBadge("dump", "", C.cardAlt, S.mainTab == "dump", C.accent)

    local ctx = {
        pop = pop, happy = happy, shopInc = shopInc, resBonus = resBonus, cityLvl = cityLvl,
        served = served, short = short, ownedSupportMap = ownedSupportMap,
        shopGroupList = shopGroupList, shopTotalReady = shopTotalReady, shopUnmaxedTotal = shopUnmaxedTotal,
        shopNextStepCost = shopNextStepCost, shopServedUnmaxed = shopServedUnmaxed,
        facGroupList = facGroupList, totalFactories = totalFactories, totalIdle = totalIdle, totalUpg = totalUpg, totalFull = totalFull,
        portList = portList, portUpgCount = portUpgCount, portNextCost = portNextCost, portNextRare = portNextRare,
        seaEarned = seaEarned, totalShips = totalShips,
        warEnemies = warEnemies, cmbGroups = cmbGroups, cmbOwned = cmbOwned, cmbReady = cmbReady,
        cmbReadyShots = cmbReadyShots, cmbFiltReady = cmbFiltReady, cmbFiltShots = cmbFiltShots,
        airGroups = airGroups, airOwned = airOwned, airReady = airReady, airParked = airParked, airFlying = airFlying, airEmpty = airEmpty,
        adGroups = adGroups, adTotal = adTotal, adAmmo = adAmmo, adMag = adMag, adEmpty = adEmpty, adLow = adLow, adReloading = adReloading, adDisabled = adDisabled,
        rigZones = rigZones, rigShips = rigShips, rigByModel = rigByModel, rigOwnedCount = rigOwnedCount,
        landSites = landSites, landHelis = landHelis, landOwnedCount = landOwnedCount,
        hqFactories = hqFactories, hqQueuedTotal = hqQueuedTotal, hqFreeSlots = hqFreeSlots, hqAutoRemainTotal = hqAutoRemainTotal, money = money,
        brokenEntries = brokenEntries, repCount = repCount, repCost = repCost,
    }

    if S.mainTab == "served" then F.renderServedTab(ctx)
    elseif S.mainTab == "shop" then F.renderShopTab(ctx)
    elseif S.mainTab == "factory" then F.renderFactoryTab(ctx)
    elseif S.mainTab == "ports" then F.renderPortsTab(ctx)
    elseif S.mainTab == "combat" then F.renderCombatTab(ctx)
    elseif S.mainTab == "air" then F.renderAirTab(ctx)
    elseif S.mainTab == "ad" then F.renderAdTab(ctx)
    elseif S.mainTab == "rig" then F.renderRigTab(ctx)
    elseif S.mainTab == "land" then F.renderLandTab(ctx)
    elseif S.mainTab == "hq" then F.renderHqTab(ctx)
    elseif S.mainTab == "research" then F.renderResearchTab(ctx)
    elseif S.mainTab == "broken" then F.renderBrokenTab(ctx)
    elseif S.mainTab == "dump" then F.renderDumpTab(ctx) end
end

function F.safeRender()
    local ok, err = pcall(F.render)
    if not ok then
        local msg = "RenderErr: " .. tostring(err)
        pcall(function() UI.titleLbl.Text = msg end)
        pcall(function() UI.barLbl.Text = msg end)
        pcall(F.setFacStatus, msg, C.bad)
        pcall(F.setCmbStatus, msg, C.bad)
        pcall(F.setAirStatus, msg, C.bad)
        pcall(F.setHqStatus, msg, C.bad)
        pcall(F.setRscStatus, msg, C.bad)
        warn("[BNC_AllInOne]", msg)
    end
end

-- ============================================================
-- BUTTON HANDLERS
-- ============================================================
do
    local function onClick(btn, fn)
        table.insert(S.connections, btn.MouseButton1Click:Connect(fn))
    end

    -- Nav
    onClick(UI.navServedBtn, function() S.mainTab = "served"; S.cmbDropdownOpen = false; F.safeRender() end)
    onClick(UI.navShopBtn, function() S.mainTab = "shop"; S.cmbDropdownOpen = false; F.safeRender() end)
    onClick(UI.navFactoryBtn, function() S.mainTab = "factory"; S.cmbDropdownOpen = false; F.safeRender() end)
    onClick(UI.navPortBtn, function() S.mainTab = "ports"; S.cmbDropdownOpen = false; F.safeRender() end)
    onClick(UI.navCombatBtn, function() S.mainTab = "combat"; F.safeRender() end)
    onClick(UI.navAirBtn, function() S.mainTab = "air"; S.cmbDropdownOpen = false; F.safeRender() end)
    onClick(UI.navAdBtn, function() S.mainTab = "ad"; S.cmbDropdownOpen = false; F.safeRender() end)
    onClick(UI.navRigBtn, function() S.mainTab = "rig"; S.cmbDropdownOpen = false; F.safeRender() end)
    onClick(UI.navLandBtn, function() S.mainTab = "land"; S.cmbDropdownOpen = false; F.safeRender() end)
    onClick(UI.navHqBtn, function() S.mainTab = "hq"; S.cmbDropdownOpen = false; F.safeRender() end)
    onClick(UI.navRscBtn, function() S.mainTab = "research"; S.cmbDropdownOpen = false; F.safeRender() end)
    onClick(UI.navBrokenBtn, function() S.mainTab = "broken"; S.cmbDropdownOpen = false; S.espEnabled = true; F.safeRender() end)
    onClick(UI.navDumpBtn, function() S.mainTab = "dump"; S.cmbDropdownOpen = false; F.safeRender() end)

    -- Served
    onClick(UI.srvRecBtn, function() S.srvSubTab = "rec"; F.safeRender() end)
    onClick(UI.srvOwnBtn, function() S.srvSubTab = "own"; F.safeRender() end)
    onClick(UI.sortSupBtn, function() S.srvSortMode = "sup"; F.safeRender() end)
    onClick(UI.sortCheapBtn, function() S.srvSortMode = "cheap"; F.safeRender() end)
    onClick(UI.sortWorkerBtn, function() S.srvSortMode = "worker"; F.safeRender() end)

    -- Shop Upgrades
    onClick(UI.shopUpAllBtn, function()
        local _, shopUpgGroups = F.scanCity()
        local tpls = {}
        for tpl, sg in pairs(shopUpgGroups) do if sg.unmaxedCount > 0 then table.insert(tpls, tpl) end end
        if #tpls == 0 then F.setShopStatus("Semua Commercial sudah Max Lv" .. D.MAX_SHOP_LV .. "!", C.good); return end
        F.doShopUpgradeOneStep(tpls, "ALL Commercial")
    end)
    onClick(UI.shopMaxServedBtn, function()
        local _, shopUpgGroups = F.scanCity()
        local tpls = {}
        for tpl, sg in pairs(shopUpgGroups) do if sg.unmaxedCount > 0 and sg.baseSup > 0 then table.insert(tpls, tpl) end end
        if #tpls == 0 then F.setShopStatus("Semua bangunan Serve Citizens sudah Max Lv" .. D.MAX_SHOP_LV .. "!", C.good); return end
        F.doShopUpgradeToMax(tpls, "ALL Served")
    end)
    onClick(UI.shopFilterBtn, function() S.shopOnlyUnmaxed = not S.shopOnlyUnmaxed; F.safeRender() end)
    onClick(UI.shopAutoBtn, function()
        S.shopAutoEnabled = not S.shopAutoEnabled
        F.setShopStatus("Auto-Upgrade Served baru: " .. (S.shopAutoEnabled and "AKTIF" or "MATI"), S.shopAutoEnabled and C.good or C.muted)
        F.safeRender()
    end)
    onClick(UI.shopCancelBtn, function() S.shopCancelReq = true; F.setShopStatus("Membatalkan...", C.warn) end)

    -- Factories
    onClick(UI.startAllBtn, function()
        local _, _, factoryGroups = F.scanCity()
        local pairsToStart = {}
        for _, g in pairs(factoryGroups) do
            if g.defaultOrder then
                for _, m in ipairs(g.idleModels) do table.insert(pairsToStart, {model = m, orderId = g.defaultOrder.id}) end
            end
        end
        if #pairsToStart == 0 then F.setFacStatus("Semua pabrik sudah jalan! Tidak ada yang idle.", C.good); return end
        F.runFacBatch("Start ALL Idle", function()
            local done = 0
            for _, entry in ipairs(pairsToStart) do
                if not S.alive or S.facCancelReq then break end
                local m = entry.model
                if m and m.Parent and (m:GetAttribute("ActiveFactoryOrder") or "") == "" then
                    R.FactoryAction:FireServer("SetOrder", m, entry.orderId)
                    done = done + 1
                    F.setFacStatus(string.format("Start ALL Idle: %d / %d", done, #pairsToStart), C.accent)
                    task.wait(0.06)
                end
            end
            F.setFacStatus("Selesai! " .. done .. " pabrik idle berhasil di-start.", C.good)
        end)
    end)
    onClick(UI.autoStartBtn, function()
        S.autoStartEnabled = not S.autoStartEnabled
        F.setFacStatus("Auto-Start pabrik baru: " .. (S.autoStartEnabled and "AKTIF" or "MATI"), S.autoStartEnabled and C.good or C.muted)
        F.safeRender()
    end)
    onClick(UI.autoSellBtn, function()
        if S.autoSellMode == "off" then
            S.autoSellMode = "factory"
            F.setFacStatus("Auto-Sell Penuh: PABRIK aktif (tambang mentah aman).", C.good)
        elseif S.autoSellMode == "factory" then
            S.autoSellMode = "all"
            F.setFacStatus("Auto-Sell Penuh: SEMUA aktif (pabrik + tambang penuh ikut dijual).", C.warn)
        else
            S.autoSellMode = "off"
            F.setFacStatus("Auto-Sell Penuh: MATI.", C.muted)
        end
        F.safeRender()
    end)
    onClick(UI.autoSellKeepBtn, function()
        S.autoSellKeepOne = not S.autoSellKeepOne
        F.setFacStatus(S.autoSellKeepOne
            and "Mode Auto-Sell: Sisakan 1 batch (jaga bonus happiness in stock)."
            or "Mode Auto-Sell: Jual habis sampai 0 saat penuh.", C.accent)
        F.safeRender()
    end)
    onClick(UI.sellAllBtn, function()
        local _, _, factoryGroups = F.scanCity()
        F.runFacBatch("Sell ALL", function()
            local clicks = 0
            for _, g in pairs(factoryGroups) do
                if not S.alive or S.facCancelReq then break end
                if #g.orders > 0 then
                    for _, m in ipairs(g.readyModels) do
                        if not S.alive or S.facCancelReq then break end
                        if m and m.Parent then
                            for _, ord in ipairs(g.orders) do
                                if not ord.fleet and ord.outputAttribute and ord.sellBatch then
                                    local stored = tonumber(m:GetAttribute(ord.outputAttribute)) or 0
                                    for _ = 1, math.floor(stored / ord.sellBatch) do
                                        if not S.alive or S.facCancelReq then break end
                                        R.FactoryAction:FireServer("SellGoods", m, ord.id)
                                        clicks = clicks + 1
                                        F.setFacStatus(string.format("Sell ALL: %d batch terjual...", clicks), C.good)
                                        task.wait(0.06)
                                    end
                                end
                            end
                        end
                    end
                end
            end
            F.setFacStatus("Selesai Sell ALL (" .. clicks .. " batch terjual).", C.good)
        end)
    end)
    onClick(UI.upgAllBtn, function()
        local _, _, factoryGroups = F.scanCity()
        local list = {}
        for _, g in pairs(factoryGroups) do for _, m in ipairs(g.upgradableModels) do table.insert(list, m) end end
        if #list == 0 then F.setFacStatus("Semua pabrik/industri sudah Max Lv" .. D.MAX_IND_LV .. "!", C.good); return end
        F.doUpgradeModels(list, false, "ALL")
    end)
    onClick(UI.facCancelBtn, function() S.facCancelReq = true; F.setFacStatus("Membatalkan...", C.warn) end)

    -- Ports
    onClick(UI.portUpAllBtn, function()
        local ports = F.scanPorts()
        local ids = {}
        for _, p in ipairs(ports) do if p.canUpg then table.insert(ids, p.id) end end
        if #ids == 0 then F.setPortStatus("Semua port yang bisa di-upgrade sudah Max Lv" .. D.MAX_PORT_LV .. "!", C.good); return end
        F.doPortUpgradeOneStep(ids, "ALL Ports")
    end)
    onClick(UI.portMaxAllBtn, function()
        local ports = F.scanPorts()
        local ids = {}
        for _, p in ipairs(ports) do if p.canUpg then table.insert(ids, p.id) end end
        if #ids == 0 then F.setPortStatus("Semua port sudah Max Lv" .. D.MAX_PORT_LV .. "!", C.good); return end
        F.doPortUpgradeToMax(ids, "ALL Ports")
    end)
    onClick(UI.portFilterBtn, function() S.portOnlyUpgradeable = not S.portOnlyUpgradeable; F.safeRender() end)
    onClick(UI.portAutoBtn, function()
        S.portAutoEnabled = not S.portAutoEnabled
        table.clear(S.portAutoCooldown)
        F.setPortStatus("Auto-Upgrade Port: " .. (S.portAutoEnabled and "AKTIF" or "MATI"), S.portAutoEnabled and C.good or C.muted)
        F.safeRender()
    end)
    onClick(UI.portCancelBtn, function() S.portCancelReq = true; F.setPortStatus("Membatalkan...", C.warn) end)

    -- Combat
    onClick(UI.cmbFireBtn, function() F.fireCombatVolley(nil, false) end)
    onClick(UI.cmbAutoBtn, function()
        S.cmbAutoEnabled = not S.cmbAutoEnabled
        S.cmbAutoCooldownUntil = 0
        F.syncToggleButtons()
        F.setCmbStatus(S.cmbAutoEnabled and "Auto-Fire Perang AKTIF (Gudang Militer -> Pabrik Militer -> Industri, otomatis tembak saat perang!)." or "Auto-Fire Perang MATI.",
            S.cmbAutoEnabled and C.good or C.muted)
        if S.cmbAutoEnabled then
            F.requestWarStateIfNeeded(true)
            task.spawn(function()
                if S.alive and S.cmbAutoEnabled and not S.cmbBusy and #F.getWarEnemies() > 0 then
                    pcall(F.fireCombatVolley, nil, true)
                end
            end)
        end
        F.safeRender()
    end)
    onClick(UI.cmbEnemyBtn, function()
        local enemies = F.getWarEnemies()
        if #enemies == 0 then S.cmbTargetEnemyId = 0; F.setCmbStatus("Belum ada musuh perang aktif.", C.muted); F.safeRender(); return end
        if S.cmbTargetEnemyId == 0 then
            S.cmbTargetEnemyId = enemies[1].userId
        else
            local nextIdx = 0
            for i, e in ipairs(enemies) do if e.userId == S.cmbTargetEnemyId then nextIdx = i + 1; break end end
            S.cmbTargetEnemyId = (nextIdx >= 1 and nextIdx <= #enemies) and enemies[nextIdx].userId or 0
        end
        F.safeRender()
    end)
    onClick(UI.cmbPrioBtn, function()
        S.cmbPriorityMode = (S.cmbPriorityMode == "staged") and "priority"
            or ((S.cmbPriorityMode == "priority") and "power"
            or ((S.cmbPriorityMode == "power") and "spread" or "staged"))
        F.safeRender()
    end)
    onClick(UI.cmbFilterBtn, function()
        S.cmbDropdownOpen = not S.cmbDropdownOpen
        if UI.cmbDropdownPanel then UI.cmbDropdownPanel.Visible = S.cmbDropdownOpen end
        F.safeRender()
    end)
    onClick(UI.cmbDdAllBtn, function()
        S.cmbSelectMode = "all"
        table.clear(S.cmbSelectedSet)
        F.setCmbStatus("Filter Missle: Semua Misil & Drone dipilih.", C.accent)
        F.safeRender()
    end)
    onClick(UI.cmbDdDroneBtn, function()
        S.cmbSelectMode = "drone"
        table.clear(S.cmbSelectedSet)
        F.setCmbStatus("Filter Missle: Semua Drone saja (Termurah -> Termahal).", C.warn)
        F.safeRender()
    end)
    onClick(UI.cmbDdMissileBtn, function()
        S.cmbSelectMode = "missile"
        table.clear(S.cmbSelectedSet)
        F.setCmbStatus("Filter Missle: Semua Misil & Roket saja (Termurah -> Termahal).", C.bad)
        F.safeRender()
    end)
    onClick(UI.cmbDdNoneBtn, function()
        S.cmbSelectMode = "custom"
        table.clear(S.cmbSelectedSet)
        F.setCmbStatus("Pilihan dikosongkan. Centang misil/drone yang mau ditembakkan.", C.muted)
        F.safeRender()
    end)
    onClick(UI.cmbDdCloseBtn, function()
        S.cmbDropdownOpen = false
        F.safeRender()
    end)
    onClick(UI.cmbDdOwnedBtn, function()
        S.cmbDropdownOnlyOwned = not S.cmbDropdownOnlyOwned
        F.safeRender()
    end)
    onClick(UI.cmbSpreadBtn, function()
        S.cmbSpreadStuds = (S.cmbSpreadStuds == 24) and 40 or ((S.cmbSpreadStuds == 40) and 12 or 24)
        F.safeRender()
    end)
    onClick(UI.cmbHarassBtn, function()
        S.cmbHarassMainland = not S.cmbHarassMainland
        S.cmbHarassCooldownUntil = 0
        F.syncToggleButtons()
        F.setCmbStatus(S.cmbHarassMainland
            and "Harass Mainland SRBM AKTIF! Full Volley khusus SRBMLauncher ke musuh/non-ally di Mainland."
            or "Harass Mainland SRBM MATI.",
            S.cmbHarassMainland and C.good or C.muted)
        if S.cmbHarassMainland then
            task.spawn(function() pcall(F.fireSrbmMainlandHarass, true) end)
        end
        F.safeRender()
    end)
    onClick(UI.cmbHarassOnceBtn, function()
        F.fireSrbmMainlandHarass(false)
    end)
    onClick(UI.cmbHarassDroneBtn, function()
        S.cmbHarassDrone = not S.cmbHarassDrone
        S.cmbHarassDroneCooldownUntil = 0
        F.syncToggleButtons()
        F.setCmbStatus(S.cmbHarassDrone
            and "Harass Mainland Drone AKTIF! Full Volley SEMUA Drone ke musuh/non-ally di Mainland."
            or "Harass Mainland Drone MATI.",
            S.cmbHarassDrone and C.good or C.muted)
        if S.cmbHarassDrone then
            task.spawn(function() pcall(F.fireDroneMainlandHarass, true) end)
        end
        F.safeRender()
    end)
    onClick(UI.cmbHarassDroneOnceBtn, function()
        F.fireDroneMainlandHarass(false)
    end)
    onClick(UI.cmbCancelBtn, function() S.cmbCancelReq = true; F.setCmbStatus("Membatalkan volley...", C.warn) end)

    -- Air / Pesawat (Strike + Loadout Massal)
    onClick(UI.airSubStrikeBtn, function()
        S.airSubTab = "strike"
        F.syncToggleButtons()
        F.safeRender()
    end)
    onClick(UI.airSubLoadoutBtn, function()
        S.airSubTab = "loadout"
        F.syncToggleButtons()
        -- Otomatis pilih tipe jet yang dimiliki player jika tipe aktif kosong (aman dengan pcall)
        local okSc, groups = pcall(F.scanOwnAircraft)
        if okSc and type(groups) == "table" then
            if not groups[S.airLoadoutKind] or groups[S.airLoadoutKind].total == 0 then
                for _, k in ipairs(D.AIR_LOADOUT_JETS) do
                    if groups[k] and groups[k].total > 0 then S.airLoadoutKind = k; break end
                end
            end
        end
        if UI.airLoadoutListFrame then UI.airLoadoutListFrame.CanvasPosition = Vector2.zero end
        F.safeRender()
    end)
    onClick(UI.airFireBtn, function() F.fireAirStrike(nil, false) end)
    onClick(UI.airAutoBtn, function()
        S.airAutoStrike = not S.airAutoStrike
        S.airAutoCooldownUntil = 0
        F.setAirStatus(S.airAutoStrike and "Auto-Strike Pesawat AKTIF!" or "Auto-Strike Pesawat MATI.", S.airAutoStrike and C.good or C.muted)
        F.safeRender()
    end)
    onClick(UI.airZoneBtn, function()
        S.airZoneMode = (S.airZoneMode == "both") and "mainland" or ((S.airZoneMode == "mainland") and "plot" or "both")
        F.safeRender()
    end)
    onClick(UI.airTargetBtn, function()
        S.airTargetMode = (S.airTargetMode == "all") and "units" or ((S.airTargetMode == "units") and "air" or "all")
        F.safeRender()
    end)
    onClick(UI.airWeaponBtn, function()
        S.airWeaponMode = (S.airWeaponMode == "auto") and "standoff"
            or ((S.airWeaponMode == "standoff") and "bomb" or ((S.airWeaponMode == "bomb") and "gun" or "auto"))
        F.safeRender()
    end)
    onClick(UI.airAutoRtbBtn, function()
        S.airAutoRtb = not S.airAutoRtb
        F.setAirStatus("Auto-RTB saat habis peluru: " .. (S.airAutoRtb and "ON" or "OFF"), S.airAutoRtb and C.good or C.muted)
        F.safeRender()
    end)
    onClick(UI.airRtbAllBtn, function() F.rtbAircraft(nil, false) end)
    onClick(UI.airAutoFireOnBtn, function() F.setAirToggles(true) end)
    onClick(UI.airMainlandPatrolBtn, function()
        S.airMainlandPatrol = not S.airMainlandPatrol
        if S.airMainlandPatrol then
            S.airPatrolLastToggleAt = 0
            F.setAirStatus("Mainland Patrol AKTIF! Pesawat tempur menyapu garis pantai & dalam Mainland (hajar semua non-ally)...", C.good)
            F.syncToggleButtons()
            task.spawn(function() pcall(F.tickAirMainlandPatrol); F.safeRender() end)
        else
            F.setAirStatus("Mainland Patrol dimatikan.", C.muted)
            F.syncToggleButtons()
            F.safeRender()
        end
    end)
    onClick(UI.airCancelBtn, function() S.airCancelReq = true; F.setAirStatus("Membatalkan...", C.warn) end)
    onClick(UI.airLdCancelBtn, function() S.airCancelReq = true; F.setAirStatus("Membatalkan...", C.warn) end)

    onClick(UI.airLdKindBtn, function()
        local ids = F.getAllLoadoutJetIds()
        local idx = 1
        for i, k in ipairs(ids) do if k == S.airLoadoutKind then idx = i; break end end
        S.airLoadoutKind = ids[(idx % math.max(#ids, 1)) + 1] or "F15E"
        F.safeRender()
    end)
    onClick(UI.airLdRtbKindBtn, function() F.rtbAircraft(S.airLoadoutKind, false) end)
    onClick(UI.airLdAllBestBtn, function() F.applyAllJetsPreset("best", "Preset Terbaik (Meta)") end)
    onClick(UI.airLdAllEcoBtn, function() F.applyAllJetsPreset("eco", "Preset Hemat (0 Stok)") end)
    onClick(UI.airLdAllPatrolBtn, function() F.applyAllJetsPreset("patrol", "Preset Mainland Patrol") end)
    local function applyPresetClick(presetId, label)
        if (presetId == "albm" or presetId == "cruise") and S.airLoadoutKind ~= "F35B" then
            F.setAirStatus("ALBM & Cruise hanya tersedia untuk F-35B! Ubah Tipe Jet ke F-35B dulu.", C.warn)
            return
        end
        local enc, errMsg = F.buildJetPresetLoadout(S.airLoadoutKind, presetId)
        if not enc then F.setAirStatus(tostring(errMsg), C.bad); return end
        F.applyBulkLoadout(S.airLoadoutKind, enc, label)
    end
    onClick(UI.airLdPresetGlideBtn, function() applyPresetClick("glide", "Full JDAM-ER") end)
    onClick(UI.airLdPresetHeavyBtn, function() applyPresetClick("heavy", "Heavy GBU-31") end)
    onClick(UI.airLdPresetAlbmBtn, function() applyPresetClick("albm", "Standoff ALBM") end)
    onClick(UI.airLdPresetCruiseBtn, function() applyPresetClick("cruise", "Standoff Cruise") end)
    onClick(UI.airLdPresetCapBtn, function() applyPresetClick("cap", "Air-to-Air CAP") end)
    onClick(UI.airLdPresetDefBtn, function() applyPresetClick("default", "Default") end)
    onClick(UI.airLdCopyFirstBtn, function()
        local groups = F.scanOwnAircraft()
        local g = groups[S.airLoadoutKind]
        if not g or #g.units == 0 then F.setAirStatus("Belum ada jet " .. S.airLoadoutKind .. " untuk di-copy.", C.warn); return end
        local src = g.units[1]
        if src.loadout == "" then F.setAirStatus("Jet #1 belum punya string loadout.", C.warn); return end
        S.airCopiedLoadout = src.loadout
        S.airCopiedKind = src.kindId
        F.setAirStatus("Copied loadout Jet #1: " .. F.describeLoadout(src.loadout), C.good)
        F.safeRender()
    end)
    onClick(UI.airLdApplyCopyBtn, function()
        if not S.airCopiedLoadout or S.airCopiedKind ~= S.airLoadoutKind then
            F.setAirStatus("Klik 'Copy' pada 1 jet " .. S.airLoadoutKind .. " dulu sebelum Apply!", C.warn)
            return
        end
        F.applyBulkLoadout(S.airLoadoutKind, S.airCopiedLoadout, "Custom Copy")
    end)

    -- Air Defense / Interceptors
    onClick(UI.adReloadAllBtn, function() F.reloadAllInterceptors(false) end)
    onClick(UI.adAutoReloadBtn, function()
        S.adAutoReload = not S.adAutoReload
        S.adAutoCooldownUntil = 0
        F.setAdStatus("Auto-Reload Interceptors: " .. (S.adAutoReload and "AKTIF!" or "MATI."), S.adAutoReload and C.good or C.muted)
        F.safeRender()
    end)
    onClick(UI.adEnableAllBtn, function() F.setAirDefenseEnabled(nil, true) end)
    onClick(UI.adDisableAllBtn, function() F.setAirDefenseEnabled(nil, false) end)
    onClick(UI.adAutoModeBtn, function()
        S.adAutoMode = (S.adAutoMode == "empty") and "any" or "empty"
        F.setAdStatus(S.adAutoMode == "any"
            and "Auto-Reload AD: Langsung reload begitu peluru berkurang (<100%)."
            or "Auto-Reload AD: Reload otomatis saat ada baterai kosong (0).", C.accent)
        F.safeRender()
    end)
    onClick(UI.adFilterBtn, function() S.adOnlyNeeds = not S.adOnlyNeeds; F.safeRender() end)
    onClick(UI.adCancelBtn, function() S.adCancelReq = true; F.setAdStatus("Membatalkan...", C.warn) end)

    -- Rig Conquest
    onClick(UI.rigToggleBtn, function()
        S.rigEnabled = not S.rigEnabled
        if S.rigEnabled then
            S.rigLastMoveAt = 0
            S.rigLastReliefMoveAt = 0
            S.rigBlockedCount = 0
            S.rigReliefBlockedCount = 0
            S.rigLastStreamAt = 0
            S.rigShipLastPos = setmetatable({}, {__mode = "k"})
            F.setRigStatus("Rig Conquest AKTIF! Memilih 1 kapal terbaik...", C.good)
            F.syncToggleButtons()
            task.spawn(function() pcall(F.tickRigConquest); F.safeRender() end)
        else
            S.rigPhase = "IDLE"
            S.rigReliefShip = nil
            F.setRigStatus("Rig Conquest dimatikan oleh user.", C.muted)
            F.syncToggleButtons()
            F.safeRender()
        end
    end)
    onClick(UI.rigAutoRepBtn, function()
        S.rigAutoRepair = not S.rigAutoRepair
        F.setRigStatus("Auto-Repair kapal pulang di port: " .. (S.rigAutoRepair and "ON" or "OFF"), S.rigAutoRepair and C.good or C.muted)
        F.syncToggleButtons()
        F.safeRender()
    end)
    onClick(UI.rigRecallBtn, function()
        local recalled = 0
        if S.rigActiveShip and S.rigActiveShip.Parent and R.NavalReturn then
            pcall(function() R.NavalReturn:FireServer({S.rigActiveShip}) end)
            S.rigReturningShips[S.rigActiveShip] = true
            recalled = recalled + 1
        end
        if S.rigReliefShip and S.rigReliefShip.Parent and R.NavalReturn then
            pcall(function() R.NavalReturn:FireServer({S.rigReliefShip}) end)
            S.rigReturningShips[S.rigReliefShip] = true
            recalled = recalled + 1
        end
        S.rigEnabled = false
        S.rigActiveShip = nil
        S.rigReliefShip = nil
        S.rigPhase = "IDLE"
        F.setRigStatus(recalled > 0 and ("Recall dikirim ke " .. recalled .. " kapal & Rig Conquest dimatikan.") or "Tidak ada kapal aktif untuk di-recall.", C.warn)
        F.syncToggleButtons()
        F.safeRender()
    end)

    -- Mainland Conquest Sub-Tab Switcher & Pasukan Darat (100 Unit Non-Stop + Transport & Kawal)
    onClick(UI.landSubHeliBtn, function()
        S.landSubTab = "heli"
        F.syncToggleButtons()
        F.safeRender()
    end)
    onClick(UI.landSubGroundBtn, function()
        S.landSubTab = "ground"
        F.syncToggleButtons()
        F.safeRender()
    end)
    onClick(UI.landGroundToggleBtn, function()
        S.landGroundEnabled = not S.landGroundEnabled
        if S.landGroundEnabled then
            S.landGroundPhase = "IDLE"
            S.landGroundTargetKey = nil
            S.landGroundTargetName = ""
            S.landGroundTargetPos = nil
            S.landGroundTargetPrio = 99
            S.landGroundLockUntil = 0
            S.landGroundRallyPos = nil
            S.landGroundRallySince = 0
            S.landGroundUnitOrderAt = setmetatable({}, {__mode = "k"})
            S.landGroundUnitLastPos = setmetatable({}, {__mode = "k"})
            S.landTransportState = setmetatable({}, {__mode = "k"})
            S.landEscortOrderAt = setmetatable({}, {__mode = "k"})
            S.landEscortLastPos = setmetatable({}, {__mode = "k"})
            S.landEscortLastDest = setmetatable({}, {__mode = "k"})
            table.clear(S.landGroundControlledSet)
            S.landLastZoneScanAt = 0
            F.setLandGroundStatus("Pasukan Darat NON-STOP AKTIF! Mengontrol maks 100 unit + rally 1 titik prioritas + transport kawal kapal...", C.good)
            F.syncToggleButtons()
            task.spawn(function() pcall(F.tickMainlandGroundArmy); F.safeRender() end)
        else
            S.landGroundPhase = "IDLE"
            S.landGroundTargetKey = nil
            table.clear(S.landGroundControlledSet)
            F.setLandGroundStatus("Pasukan Darat Mainland dimatikan.", C.muted)
            F.syncToggleButtons()
            F.safeRender()
        end
    end)
    onClick(UI.landTransportToggleBtn, function()
        S.landTransportEnabled = not S.landTransportEnabled
        F.setLandGroundStatus("Transport Laut (Bensen Class/LCAC/RHIB) + Kawal Non-Wasp/Non-Sub: " .. (S.landTransportEnabled and "ON" or "OFF"),
            S.landTransportEnabled and C.good or C.muted)
        F.syncToggleButtons()
        F.safeRender()
    end)
    onClick(UI.landGroundRallyNowBtn, function()
        S.landGroundLockUntil = 0
        S.landGroundRallySince = 0
        S.landGroundTargetKey = nil
        S.landGroundUnitOrderAt = setmetatable({}, {__mode = "k"})
        if S.landGroundEnabled then
            F.setLandGroundStatus("Evaluasi ulang prioritas & Paksa Rally 1 titik sekarang...", C.warn)
            task.spawn(function() pcall(F.tickMainlandGroundArmy); F.safeRender() end)
        else
            F.setLandGroundStatus("Aktifkan Pasukan Darat: ON terlebih dulu untuk Rally.", C.warn)
        end
    end)
    onClick(UI.landEscortRtbBtn, function()
        local _, escorts = F.scanMainlandNavalFleets()
        local outList = {}
        for _, esc in ipairs(escorts) do
            if not esc.isMoored then table.insert(outList, esc.model) end
        end
        S.landTransportEnabled = false
        if #outList > 0 and R.NavalReturn then
            pcall(function() R.NavalReturn:FireServer(outList) end)
            F.setLandGroundStatus("RTB dikirim ke " .. #outList .. " kapal kawal (non-Wasp/non-Sub) & Transport+Kawal dimatikan.", C.warn)
        else
            F.setLandGroundStatus("Semua kapal kawal sudah di port & Transport+Kawal dimatikan.", C.muted)
        end
        F.syncToggleButtons()
        F.safeRender()
    end)

    -- Mainland Conquest (Metode Helipad)
    onClick(UI.landToggleBtn, function()
        S.landEnabled = not S.landEnabled
        if S.landEnabled then
            S.landHeliMission = setmetatable({}, {__mode = "k"})
            S.landHeliBoardCd = setmetatable({}, {__mode = "k"})
            S.landHeliWaitSince = setmetatable({}, {__mode = "k"})
            S.landHeliReturnCd = setmetatable({}, {__mode = "k"})
            S.landHeliReturnTry = setmetatable({}, {__mode = "k"})
            S.landHeliDispatchCd = setmetatable({}, {__mode = "k"})
            S.landHeliLastPos = setmetatable({}, {__mode = "k"})
            S.landSquadPatrolCycle = setmetatable({}, {__mode = "k"})
            S.landSquadLastPos = setmetatable({}, {__mode = "k"})
            table.clear(S.landSiteLastDropAt)
            table.clear(S.landSiteStreamCd)
            table.clear(S.landRecentDrop)
            S.landLastZoneScanAt = 0
            S.landRecruitCd = 0
            F.setLandStatus("Mainland Conquest (Helipad) AKTIF! Menyiapkan semua heli transport (2 squad/heli)...", C.good)
            F.syncToggleButtons()
            task.spawn(function() pcall(F.tickMainlandConquest); F.safeRender() end)
        else
            F.setLandStatus("Mainland Conquest (Helipad) dimatikan.", C.muted)
            F.syncToggleButtons()
            F.safeRender()
        end
    end)
    onClick(UI.landFilterBtn, function()
        S.landFilterMode = (S.landFilterMode == "all") and "deposits"
            or ((S.landFilterMode == "deposits") and "zones" or "all")
        F.setLandStatus("Filter target Mainland: " .. S.landFilterMode, C.accent)
        F.syncToggleButtons()
        F.safeRender()
    end)
    onClick(UI.landAutoRecruitBtn, function()
        S.landAutoRecruit = not S.landAutoRecruit
        F.setLandStatus("Auto-Rekrut soldier termurah (RifleSquad): " .. (S.landAutoRecruit and "ON" or "OFF"), S.landAutoRecruit and C.good or C.muted)
        F.syncToggleButtons()
        F.safeRender()
    end)
    onClick(UI.landRtbAllBtn, function()
        local helis = F.scanHelipadTransports()
        local flying = {}
        for _, h in ipairs(helis) do
            if not h.isParked then table.insert(flying, h.model) end
            S.landHeliMission[h.model] = nil
        end
        if #flying > 0 and R.HeliOrder then
            pcall(function() R.HeliOrder:FireServer({action = "Return", units = flying}) end)
            F.setLandStatus("Return dikirim ke " .. #flying .. " heli transport & Mainland Conquest dimatikan.", C.warn)
        else
            F.setLandStatus("Semua heli transport sudah parkir di Helipad.", C.muted)
        end
        S.landEnabled = false
        F.syncToggleButtons()
        F.safeRender()
    end)

    -- Military HQ Custom Order (TextBox Angka-Only Otomatis Antri)
    table.insert(S.connections, UI.hqSearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        S.hqSearchText = UI.hqSearchBox.Text
        if S.mainTab == "hq" then
            pcall(F.renderHqTab)
        end
    end))
    for catId, cb in pairs(UI.hqCatBtns) do
        onClick(cb, function()
            S.hqCategory = catId
            if UI.hqListFrame then UI.hqListFrame.CanvasPosition = Vector2.zero end
            F.safeRender()
        end)
    end
    onClick(UI.hqAutoRemainBtn, function()
        S.hqAutoRemainEnabled = not S.hqAutoRemainEnabled
        F.setHqStatus(S.hqAutoRemainEnabled and "Auto-Lanjut Sisa AKTIF (otomatis isi pabrik saat slot antrian kosong)." or "Auto-Lanjut Sisa MATI.", S.hqAutoRemainEnabled and C.good or C.muted)
        F.safeRender()
    end)
    onClick(UI.hqStopAutoBtn, function()
        S.hqCancelReq = true
        local prevRem = F.getHqAutoRemainTotal()
        table.clear(S.hqAutoQueue)
        F.setHqStatus(prevRem > 0 and ("Batal " .. F.commas(prevRem) .. " sisa order Auto-Lanjut.") or "Tidak ada sisa Auto-Lanjut.", C.warn)
        F.safeRender()
    end)
    onClick(UI.hqClearAllBtn, function()
        local now = os.clock()
        if now < (S.hqClearConfirmUntil or 0) then
            S.hqClearConfirmUntil = 0
            F.clearAllMilitaryHqQueues()
        else
            S.hqClearConfirmUntil = now + 4.0
            F.setHqStatus("Klik sekali lagi dalam 4 detik untuk CLEAR semua antrian pabrik militer!", C.warn)
            F.safeRender()
        end
    end)
    onClick(UI.hqRefreshBtn, F.safeRender)

    -- Research (Auto-Research + Checklist Funding Maksimal)
    onClick(UI.rscAutoBtn, function()
        S.rscAutoEnabled = not S.rscAutoEnabled
        S.rscLastActionAt = 0
        S.rscLastFundAt = 0
        F.syncToggleButtons()
        F.setRscStatus(S.rscAutoEnabled
            and ("Auto-Research AKTIF (Rank 1 -> Rank 8" .. (S.rscMaxFunding and " + Funding Maksimal)" or ", tanpa funding)"))
            or "Auto-Research MATI.",
            S.rscAutoEnabled and C.good or C.muted)
        if S.rscAutoEnabled then
            task.spawn(function() pcall(F.tickAutoResearch) end)
        end
        F.safeRender()
    end)
    onClick(UI.rscFundCheckBtn, function()
        S.rscMaxFunding = not S.rscMaxFunding
        S.rscLastFundAt = 0
        F.syncToggleButtons()
        F.setRscStatus(S.rscMaxFunding
            and "Checklist [✓] Funding Maksimal AKTIF! Riset berjalan akan otomatis didanai 100%."
            or "Checklist [ ] Funding Maksimal MATI (riset berjalan tanpa funding).",
            S.rscMaxFunding and C.good or C.muted)
        if S.rscMaxFunding and S.rscAutoEnabled then
            task.spawn(function() pcall(F.tickAutoResearch) end)
        end
        F.safeRender()
    end)
    onClick(UI.rscFundNowBtn, function()
        F.fundActiveResearchToMax(false)
    end)
    onClick(UI.rscFilterBtn, function()
        S.rscFilterMode = (S.rscFilterMode == "all") and "todo"
            or ((S.rscFilterMode == "todo") and "done" or "all")
        F.safeRender()
    end)
    onClick(UI.rscRefreshBtn, F.safeRender)

    -- Broken / Repair
    onClick(UI.repairAllBtn, function()
        if R.RepairAll then R.RepairAll:FireServer(); task.delay(0.5, F.safeRender) end
    end)
    onClick(UI.espBtn, function() S.espEnabled = not S.espEnabled; F.safeRender() end)
    onClick(UI.brkRefreshBtn, F.safeRender)
    onClick(UI.autoRepairBtn, function()
        S.autoRepairEnabled = not S.autoRepairEnabled
        S.autoRepairCooldownUntil = 0
        UI.brkAutoStatusLbl.Text = S.autoRepairEnabled and "Auto-Repair AKTIF (pantau gedung & jembatan)." or "Auto-Repair mati."
        UI.brkAutoStatusLbl.TextColor3 = S.autoRepairEnabled and C.good or C.muted
        F.safeRender()
    end)

    -- Dump
    onClick(UI.dumpNowBtn, function()
        local ok, err = pcall(F.runFullCityDump)
        if not ok then UI.dmpStatusLbl.Text = "Dump Error: " .. tostring(err); UI.dmpStatusLbl.TextColor3 = C.bad end
    end)

    -- Window controls & Interactive Sidebar / Hotkey
    onClick(UI.sidebarToggleBtn, function()
        S.sidebarCollapsed = not S.sidebarCollapsed
        UI.sidebarToggleBtn.Text = S.sidebarCollapsed and ">" or "<"
        local sideW = S.sidebarCollapsed and 0 or D.SIDEBAR_W
        F.tween(UI.sidebar, 0.18, {Size = UDim2.new(0, sideW, 1, 0)})
        F.tween(UI.pagesHost, 0.18, {Position = UDim2.fromOffset(sideW, 0), Size = UDim2.new(1, -sideW, 1, 0)})
    end)
    onClick(UI.stopAllAutoBtn, function()
        S.shopAutoEnabled = false
        S.autoStartEnabled = false
        S.autoSellMode = "off"
        S.portAutoEnabled = false
        S.cmbAutoEnabled = false
        S.cmbHarassMainland = false
        S.cmbHarassDrone = false
        S.airAutoStrike = false
        S.airMainlandPatrol = false
        S.adAutoReload = false
        S.rigEnabled = false
        S.rigPhase = "IDLE"
        S.rigReliefShip = nil
        S.landEnabled = false
        S.landGroundEnabled = false
        S.landGroundPhase = "IDLE"
        table.clear(S.landGroundControlledSet)
        S.hqCancelReq = true
        table.clear(S.hqAutoQueue)
        S.rscAutoEnabled = false
        S.autoRepairEnabled = false
        F.syncToggleButtons()
        F.showToast("Semua modul Auto dimatikan!", C.warn)
        F.safeRender()
    end)
    onClick(UI.scaleBtn, function()
        local modes = {"auto", 0.55, 0.68, 0.82, 1.0}
        local idx = 1
        for i, m in ipairs(modes) do
            if S.uiScaleMode == m then idx = i; break end
        end
        S.uiScaleMode = modes[(idx % #modes) + 1]
        F.updateResponsiveScale(false)
        F.showToast("Skala Panel: " .. (UI.scaleBtn and UI.scaleBtn.Text or tostring(S.uiScaleMode)), C.accent)
    end)
    onClick(UI.minBtn, function()
        S.minimized = not S.minimized
        UI.body.Visible = not S.minimized
        if UI.hdrPills then UI.hdrPills.Visible = not S.minimized end
        F.tween(UI.main, 0.18, {Size = UDim2.fromOffset(D.PANEL_W, S.minimized and D.MINI_H or D.PANEL_H)})
        UI.minBtn.Text = S.minimized and "+" or "-"
        task.delay(0.20, function() if S.alive then F.clampMainPosition() end end)
        F.safeRender()
    end)
    onClick(UI.closeBtn, function()
        F.cleanupAll()
    end)
    table.insert(S.connections, UserInputService.InputBegan:Connect(function(inp, gameProcessed)
        if not gameProcessed and S.alive and inp.KeyCode == Enum.KeyCode.RightShift and UI.main then
            UI.main.Visible = not UI.main.Visible
        end
    end))
end

-- ============================================================
-- BACKGROUND AUTOMATION LOOP
-- ============================================================
task.spawn(function()
    while S.alive do
        task.wait(2)
        if not S.alive then break end

        -- 0. Military HQ Auto-Lanjut Sisa Order & Auto-Research
        if S.hqAutoRemainEnabled and #S.hqAutoQueue > 0 and not S.hqBusy then
            pcall(F.tickHqAutoQueue)
        end
        if S.rscAutoEnabled and not S.rscBusy then
            pcall(F.tickAutoResearch)
        end

        -- 1. Auto-Start Pabrik Baru
        if S.autoStartEnabled and not S.facBusy and R.FactoryAction then
            pcall(function()
                local _, _, factoryGroups = F.scanCity()
                local started = 0
                for _, g in pairs(factoryGroups) do
                    if g.defaultOrder then
                        for _, m in ipairs(g.idleModels) do
                            if not S.alive or not S.autoStartEnabled or S.facBusy then break end
                            if m and m.Parent and (m:GetAttribute("ActiveFactoryOrder") or "") == "" then
                                R.FactoryAction:FireServer("SetOrder", m, g.defaultOrder.id)
                                started = started + 1
                                task.wait(0.06)
                            end
                        end
                    end
                end
                if started > 0 then F.setFacStatus("Auto-Start menjalankan " .. started .. " pabrik baru!", C.good) end
            end)
        end

        -- 2. Auto-Sell Pabrik Penuh
        if S.autoSellMode ~= "off" and not S.facBusy and R.FactoryAction then
            pcall(function()
                local _, _, factoryGroups = F.scanCity()
                local totalBatches, factoriesSold, now = 0, 0, os.clock()
                for _, g in pairs(factoryGroups) do
                    if not S.alive or S.autoSellMode == "off" or S.facBusy then break end
                    if #g.orders > 0 then
                        for _, m in ipairs(g.readyModels) do
                            if not S.alive or S.autoSellMode == "off" or S.facBusy then break end
                            if m and m.Parent and now >= (S.autoSellCooldown[m] or 0) then
                                local soldThisModel = false
                                for _, ord in ipairs(g.orders) do
                                    if not S.alive or S.autoSellMode == "off" or S.facBusy then break end
                                    if (S.autoSellMode == "all") or (not ord.autoStart) then
                                        local isFull, stored = F.isOrderSellableFull(m, ord)
                                        if isFull then
                                            local batches = math.floor(stored / ord.sellBatch)
                                            local toSell = (S.autoSellKeepOne and batches > 1) and (batches - 1) or batches
                                            for _ = 1, toSell do
                                                if not S.alive or S.autoSellMode == "off" or S.facBusy or not m or not m.Parent then break end
                                                R.FactoryAction:FireServer("SellGoods", m, ord.id)
                                                totalBatches = totalBatches + 1
                                                task.wait(0.06)
                                            end
                                            if toSell > 0 then soldThisModel = true end
                                        end
                                    end
                                end
                                if soldThisModel then
                                    factoriesSold = factoriesSold + 1
                                    S.autoSellCooldown[m] = os.clock() + 3.5
                                    F.setFacStatus(string.format("Auto-Sell Penuh: %d batch terjual (%d pabrik)...", totalBatches, factoriesSold), C.good)
                                end
                            end
                        end
                    end
                end
                if totalBatches > 0 then
                    F.setFacStatus(string.format("Auto-Sell selesai: %d batch dari %d pabrik penuh!", totalBatches, factoriesSold), C.good)
                end
            end)
        end

        -- 3. Auto-Upgrade Served Shops
        if S.shopAutoEnabled and not S.shopBusy and R.ShopUpgradeAll then
            pcall(function()
                local _, shopUpgGroups = F.scanCity()
                local upgraded = 0
                for _, sg in pairs(shopUpgGroups) do
                    if not S.alive or not S.shopAutoEnabled then break end
                    if sg.baseSup > 0 and sg.unmaxedCount > 0 and sg.sampleUnmaxed and sg.sampleUnmaxed.Parent then
                        R.ShopUpgradeAll:FireServer(sg.sampleUnmaxed)
                        upgraded = upgraded + 1
                        task.wait(0.45)
                    end
                end
                if upgraded > 0 then F.setShopStatus("Auto-Upgrade menaikkan " .. upgraded .. " tipe toko!", C.good) end
            end)
        end

        -- 4. Auto-Repair
        if S.autoRepairEnabled and os.clock() >= S.autoRepairCooldownUntil then
            pcall(function()
                local _, _, _, brokenEntries, repCount, repCost = F.scanCity()
                if repCount > 0 then
                    local ls = LocalPlayer:FindFirstChild("leaderstats")
                    local money = ls and ls:FindFirstChild("Money") and tonumber(ls.Money.Value) or 0
                    if R.RepairAll and money >= repCost then
                        R.RepairAll:FireServer()
                        S.autoRepairCooldownUntil = os.clock() + 4
                        UI.brkAutoStatusLbl.Text = string.format("Auto-Repair: Repair ALL (%d unit, $%s)!", repCount, F.commas(repCost))
                        UI.brkAutoStatusLbl.TextColor3 = C.good
                    else
                        local now, candidates = os.clock(), {}
                        for _, e in ipairs(brokenEntries) do
                            if e.canRepair and e.model and e.model.Parent and now >= (S.autoRepairModelCooldown[e.model] or 0) then
                                table.insert(candidates, e)
                            end
                        end
                        table.sort(candidates, function(a, b) return a.cost < b.cost end)
                        local remaining, repaired = money, 0
                        for _, e in ipairs(candidates) do
                            if not S.alive or not S.autoRepairEnabled then break end
                            if remaining >= e.cost then
                                if e.kind == "BridgeDown" and R.RepairBridge then
                                    R.RepairBridge:FireServer(e.model)
                                    remaining = remaining - e.cost; repaired = repaired + 1
                                    S.autoRepairModelCooldown[e.model] = os.clock() + 4; task.wait(0.15)
                                elseif e.kind == "Destroyed" and R.RepairBuilding then
                                    R.RepairBuilding:FireServer(e.model)
                                    remaining = remaining - e.cost; repaired = repaired + 1
                                    S.autoRepairModelCooldown[e.model] = os.clock() + 4; task.wait(0.15)
                                end
                            else
                                break
                            end
                        end
                        if repaired > 0 then
                            S.autoRepairCooldownUntil = os.clock() + 3.5
                            UI.brkAutoStatusLbl.Text = string.format("Auto-Repair: %d/%d unit direpair.", repaired, repCount)
                            UI.brkAutoStatusLbl.TextColor3 = C.good
                        elseif #candidates > 0 then
                            S.autoRepairCooldownUntil = os.clock() + 3
                            UI.brkAutoStatusLbl.Text = string.format("Uang kurang (min $%s).", F.commas(candidates[1].cost))
                            UI.brkAutoStatusLbl.TextColor3 = C.warn
                        end
                    end
                end
            end)
        end

        -- 5. Auto-Upgrade Ports
        if S.portAutoEnabled and not S.portBusy and R.TradeUpgrade then
            pcall(function()
                local ports = F.scanPorts()
                local now = os.clock()
                for _, p in ipairs(ports) do
                    if not S.alive or not S.portAutoEnabled or S.portBusy then break end
                    if p.canUpg and now >= (S.portAutoCooldown[p.id] or 0) then
                        local ls = LocalPlayer:FindFirstChild("leaderstats")
                        local money = ls and ls:FindFirstChild("Money") and tonumber(ls.Money.Value) or 0
                        if money >= (p.nextCost or 0) then
                            local beforeLv = p.level
                            R.TradeUpgrade:FireServer(p.id)
                            task.wait(0.6)
                            local ap = F.findPortById(F.scanPorts(), p.id)
                            if ap and ap.level > beforeLv then
                                F.setPortStatus(string.format("Auto-Upgrade: %s naik ke Lv%d!", p.name, ap.level), C.good)
                                S.portAutoCooldown[p.id] = os.clock() + 1.5
                            else
                                S.portAutoCooldown[p.id] = os.clock() + 8
                            end
                        else
                            S.portAutoCooldown[p.id] = os.clock() + 5
                        end
                    end
                end
            end)
        end

        -- 6. Sinkronisasi Status Perang Real-Time & Auto-Fire Missiles (KHUSUS SAAT PERANG)
        pcall(function()
            if Workspace:GetAttribute("WarMode") == "Wars" then
                local wLbl = string.upper(tostring(LocalPlayer:GetAttribute("WarRoomLabel") or ""))
                local wTone = string.lower(tostring(LocalPlayer:GetAttribute("WarRoomTone") or ""))
                local urgent = (wLbl == "AT WAR" or wLbl == "INCOMING" or wTone == "war" or S.warStateMobilising)
                if urgent or (os.clock() - (S.warLastReqAt or 0)) >= 8.0 then
                    F.requestWarStateIfNeeded(urgent)
                end
            end
        end)
        if S.cmbAutoEnabled and not S.cmbBusy and (R.LaunchMissileVolley or R.LaunchHimars) and os.clock() >= S.cmbAutoCooldownUntil then
            pcall(function()
                if #F.getWarEnemies() > 0 then
                    local _, _, _, _, _, filtReady = F.scanCombatLaunchers()
                    if filtReady > 0 then F.fireCombatVolley(nil, true) end
                end
            end)
        end

        -- 6b. Harass Mainland SRBM Only (Full Volley ke musuh/non-ally di Mainland, jalan saat damai maupun perang)
        if S.cmbHarassMainland and not S.cmbBusy and not S.cmbHarassBusy and R.LaunchMissileVolley and os.clock() >= S.cmbHarassCooldownUntil then
            pcall(F.fireSrbmMainlandHarass, true)
        end

        -- 6c. Harass Mainland Drone (Full Volley SEMUA Drone ke musuh/non-ally di Mainland, jalan saat damai maupun perang)
        if S.cmbHarassDrone and not S.cmbBusy and not S.cmbHarassDroneBusy and R.LaunchMissileVolley and os.clock() >= S.cmbHarassDroneCooldownUntil then
            pcall(F.fireDroneMainlandHarass, true)
        end

        -- 7. Air Auto-RTB (habis peluru -> pulang isi ulang) & Auto-Strike
        if S.airAutoRtb and not S.airBusy and R.HeliOrder and os.clock() >= S.airRtbCooldownUntil then
            pcall(function()
                local sent = F.rtbAircraft(nil, true)
                if sent > 0 then S.airRtbCooldownUntil = os.clock() + 8 end
            end)
        end
        if S.airAutoStrike and not S.airBusy and R.HeliOrder and os.clock() >= S.airAutoCooldownUntil then
            pcall(function()
                local _, _, _, airReady = F.scanOwnAircraft()
                if airReady > 0 then
                    local targets = F.scanAirTargets(F.getWarEnemies(), S.airZoneMode, S.airTargetMode)
                    if #targets > 0 then F.fireAirStrike(nil, true) end
                end
            end)
        end

        -- 8. Auto-Reload Air Defense Interceptors (Iron Dome, Patriot, Arrow 3, dll.)
        if S.adAutoReload and R.PatriotReloadAll and os.clock() >= S.adAutoCooldownUntil then
            pcall(function()
                local _, _, _, _, _, adEmpty, adLow = F.scanAirDefense()
                local trigger = (S.adAutoMode == "any") and ((adEmpty + adLow) > 0) or (adEmpty > 0)
                if trigger then F.reloadAllInterceptors(true) end
            end)
        end

        if not S.facBusy and not S.shopBusy and not S.portBusy and not S.cmbBusy and not S.airBusy and not S.adBusy then
            F.safeRender()
        end
    end
end)

-- Cache otomatis koordinat Oil Rig & Mainland Zone begitu streamed-in (instan, tanpa rekursif Workspace)
if R.CollectionService then
    pcall(function()
        table.insert(S.connections, R.CollectionService:GetInstanceAddedSignal("CaptureZone"):Connect(function(inst)
            if not inst then return end
            local pos, rad = nil, 70
            if inst:IsA("BasePart") then
                pos = inst.Position
                rad = math.clamp(math.max(inst.Size.X, inst.Size.Z) * 0.5, 35, 160)
            elseif inst:IsA("Model") then
                local okCf, cf, sz = pcall(function() return inst:GetBoundingBox() end)
                if okCf and cf then
                    pos = cf.Position
                    rad = sz and math.clamp(math.max(sz.X, sz.Z) * 0.5, 35, 160) or 70
                end
            end
            if pos then
                if D.RIG_ZONES[inst.Name] then D.rigPosCache[inst.Name] = {pos = pos, radius = rad}
                elseif D.LAND_ZONE_NAMES[inst.Name] then D.landZonePosCache[inst.Name] = {pos = pos, radius = math.clamp(rad, 35, 110)} end
            end
        end))
    end)
end

-- Dedicated fast loop (1.0s) untuk Rig Conquest (tempur aktif, pantau HP/torpedo, handover real-time)
task.spawn(function()
    while S.alive do
        task.wait(1)
        if not S.alive then break end
        if S.rigEnabled or next(S.rigReturningShips) ~= nil then
            local okR, errR = pcall(F.tickRigConquest)
            if not okR then
                warn("[BNC_AllInOne] tickRigConquest err:", errR)
                F.setRigStatus("RigErr: " .. tostring(errR), C.bad)
            end
            if S.mainTab == "rig" and (os.clock() - (S.rigLastRenderAt or 0)) >= 2.0 then
                S.rigLastRenderAt = os.clock()
                pcall(F.safeRender)
            end
        end
    end
end)

-- Dedicated fast loop (1.5s) untuk Mainland Conquest (Sub-Tab 1: Helipad + Sub-Tab 2: Pasukan Darat 100 Unit Non-Stop & Kawal Laut)
task.spawn(function()
    while S.alive do
        task.wait(1.5)
        if not S.alive then break end
        if S.landEnabled then
            local okL, errL = pcall(F.tickMainlandConquest)
            if not okL then
                warn("[BNC_AllInOne] tickMainlandConquest err:", errL)
                F.setLandStatus("LandErr: " .. tostring(errL), C.bad)
            end
            if S.mainTab == "land" and S.landSubTab == "heli" and (os.clock() - (S.landLastRenderAt or 0)) >= 2.0 then
                S.landLastRenderAt = os.clock()
                pcall(F.safeRender)
            end
        end
        if S.landGroundEnabled then
            local okG, errG = pcall(F.tickMainlandGroundArmy)
            if not okG then
                warn("[BNC_AllInOne] tickMainlandGroundArmy err:", errG)
                F.setLandGroundStatus("GroundErr: " .. tostring(errG), C.bad)
            end
            if S.mainTab == "land" and S.landSubTab == "ground" and (os.clock() - (S.landGroundLastRenderAt or 0)) >= 2.0 then
                S.landGroundLastRenderAt = os.clock()
                pcall(F.safeRender)
            end
        end
    end
end)

-- Dedicated fast loop (2.0s) untuk Air Mainland Patrol (patroli garis pantai & dalam Mainland + hajar non-ally)
task.spawn(function()
    while S.alive do
        task.wait(2)
        if not S.alive then break end
        if S.airMainlandPatrol and not S.airBusy then
            local okP, errP = pcall(F.tickAirMainlandPatrol)
            if not okP then
                warn("[BNC_AllInOne] tickAirMainlandPatrol err:", errP)
                F.setAirStatus("PatrolErr: " .. tostring(errP), C.bad)
            end
        end
    end
end)

-- Minta state perang terbaru saat startup agar perang yang sudah berjalan langsung terdeteksi
if R.WarAction and Workspace:GetAttribute("WarMode") == "Wars" then
    pcall(function() R.WarAction:FireServer("requestState") end)
end

F.safeRender()
print("[BNC_AllInOne] Aktif v3.9! Sidebar Kiri Interaktif + 13 Tab lengkap: Served, Shop, Fac, Ports, Missle (Deteksi Perang 5-Sumber Real-Time + Lock Bertahap: Gudang Militer -> Pabrik Militer -> Industri + Re-Destroy Saat Repair + Harass SRBM & Semua Drone), Air (+Mainland Patrol + Loadout Massal Instant 0ms), AD, Rig, Land (Helipad Shuttle + Pasukan Darat 100 Unit & Kawal), Mil HQ (Mirip Orders + TextBox Angka-Only Otomatis Antri), Research, Rusak, Dump (+ Anti-AFK, RShift Hide/Show).")
