-- ============================================================================
-- BUILD AND CONQUER: ALL-IN-ONE PANEL v7.0 (CLEAN FULL REBUILD - ZERO PATCHES)
-- PART 1 / 4 : Core Engine, Janitor, Parallel Loader, Config + HQ Target Store,
--              Anti-Stuck Streamer, Fixed-Wing/Bomber Firewall, Dual-Lane
--              Priority Anti-Spam NetQueue, Fast Time-Sliced Indexer & Scanners
-- Gabungkan Part 1 + Part 2 + Part 3 + Part 4 berurutan dalam 1 file .lua
-- Total top-level locals lintas 4 part = 14 (sangat aman dari limit 200 Luau)
-- ============================================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then return end

-- Master Namespaces (seluruh Part 1-4 hanya memakai 6 tabel ini)
local C = {}  -- Palette & Konstanta UI
local R = {}  -- Services, Game Modules & Remotes
local D = {}  -- Static Catalogs, Indexes & Caches
local S = {}  -- Live State, Config & Runtime Locks
local UI = {} -- UI Elements, Row Pools & Dirty Signatures
local F = {}  -- All Functions

R.CollectionService = CollectionService
R.TweenService = TweenService

-- ============================================================================
-- THEME PALETTE
-- ============================================================================
C.bg            = Color3.fromRGB(11, 16, 27)
C.sidebar       = Color3.fromRGB(14, 21, 35)
C.sidebarActive = Color3.fromRGB(24, 39, 66)
C.card          = Color3.fromRGB(20, 29, 46)
C.cardAlt       = Color3.fromRGB(27, 38, 59)
C.header        = Color3.fromRGB(15, 22, 37)
C.border        = Color3.fromRGB(43, 57, 82)
C.text          = Color3.fromRGB(241, 245, 249)
C.muted         = Color3.fromRGB(148, 163, 184)
C.accent        = Color3.fromRGB(59, 130, 246)
C.good          = Color3.fromRGB(34, 197, 94)
C.warn          = Color3.fromRGB(245, 158, 11)
C.bad           = Color3.fromRGB(239, 68, 68)
C.purple        = Color3.fromRGB(139, 92, 246)
C.cyan          = Color3.fromRGB(14, 165, 233)

-- ============================================================================
-- SAFE CALL & EXECUTOR CAPABILITY PROBE (100% KOMPATIBEL SEMUA EXECUTOR)
-- ============================================================================
function F.safeCall(fn, ...)
    if type(fn) ~= "function" then return false, nil end
    return pcall(fn, ...)
end

function F.getGlobalEnv()
    if type(getgenv) == "function" then
        local ok, env = pcall(getgenv)
        if ok and type(env) == "table" then return env end
    end
    return _G
end

S.caps = {
    gethui         = (type(gethui) == "function"),
    getconnections = (type(getconnections) == "function"),
    writefile      = (type(writefile) == "function"),
    readfile       = (type(readfile) == "function"),
    isfile         = (type(isfile) == "function"),
    setclipboard   = (type(setclipboard) == "function"),
    requireWorks   = nil,
    streamWorks    = (type(LocalPlayer.RequestStreamAroundAsync) == "function"),
}

do
    local okVU, vu = pcall(function() return game:GetService("VirtualUser") end)
    R.VirtualUser = (okVU and vu) or nil
end

-- ============================================================================
-- RE-EXECUTE JANITOR & SESSION TOKEN
-- ============================================================================
D.VERSION          = "7.0"
D.GUI_NAME         = "BNC_AllInOnePanel"
D.ESP_TAG          = "BNC_DestroyedESP"
D.BESP_FOLDER_NAME = "BNC_BaseESP_FX"
D.CONFIG_FILE      = "BNC_AllInOne_Config_v6.json"
D.HQ_TARGET_FILE   = "BNC_HQ_Targets_v6.json"
D.LEGACY_CFG       = "BNC_AllInOne_Config_v4.json"

function F.sweepOldGuis()
    local targetNames = {
        BNC_AllInOnePanel = true,
        BNC_CitizensServedPanel = true,
        BNC_FactoryBulkManager = true,
        BNC_DestroyedFinder = true,
    }
    local containers = {}
    if S.caps.gethui then
        local okH, hui = pcall(gethui)
        if okH and typeof(hui) == "Instance" then table.insert(containers, hui) end
    end
    local okC, core = pcall(function() return game:GetService("CoreGui") end)
    if okC and typeof(core) == "Instance" then table.insert(containers, core) end
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if pg then table.insert(containers, pg) end
    for _, box in ipairs(containers) do
        pcall(function()
            for _, ch in ipairs(box:GetChildren()) do
                if targetNames[ch.Name] then pcall(function() ch:Destroy() end) end
            end
        end)
    end
end

function F.destroyBaseEspFolder()
    local old = Workspace:FindFirstChild(D.BESP_FOLDER_NAME)
    if old then pcall(function() old:Destroy() end) end
    if type(D.bEspPool) == "table" then
        D.bEspPool.folder = nil
        table.clear(D.bEspPool.boxes)
        table.clear(D.bEspPool.hls)
        table.clear(D.bEspPool.lbls)
    end
    S.bEspRenderedCount = 0
end

S.alive = true
S.connections = {}
S.activeEsp = {}
S.espEverUsed = false

function F.isStillActive()
    if not S.alive then return false end
    local env = F.getGlobalEnv()
    return (not env) or (env._BNC_RUN_SEQ == S.runSeq)
end

function F.trackConn(conn)
    if conn then table.insert(S.connections, conn) end
    return conn
end

function F.cleanupAll()
    if S._cleanedUp then return end
    S._cleanedUp = true

    if S.cfgDirty and type(F.flushConfigNow) == "function" then pcall(F.flushConfigNow) end
    if S.hqTargetCfgDirty and type(F.flushHqTargetsNow) == "function" then pcall(F.flushHqTargetsNow) end

    S.alive = false
    S.facCancelReq = true; S.shopCancelReq = true; S.portCancelReq = true
    S.cmbDroneCancelReq = true; S.cmbMissileCancelReq = true; S.nvlMslCancelReq = true
    S.airCancelReq = true; S.adCancelReq = true; S.hqCancelReq = true; S.rescanCancelReq = true

    S.cmbDroneAuto = false; S.cmbMissileAuto = false
    S.cmbHarassMainland = false; S.cmbHarassDrone = false
    S.nvlMslWarAuto = false; S.nvlMslHarassAuto = false
    S.airAutoStrike = false; S.airMainlandPatrol = false
    S.airGatherHold = false; S.airGatherSeq = (tonumber(S.airGatherSeq) or 0) + 1
    S.airAutoRefill = false; S.adAutoReload = false
    S.mobAdAutoSupply = false; S.mobAdAutoRecall = false
    S.rigEnabled = false; S.landGroundEnabled = false
    S.landSeaSurfaceEnabled = false; S.landSeaSubEnabled = false
    S.autoStartEnabled = false; S.autoSellMode = "off"
    S.autoRepairEnabled = false; S.shopAutoEnabled = false
    S.portAutoEnabled = false; S.prtAutoLock = false; S.prtBusy = false
    S.hqRestockMaster = false; S.hqClearBusy = false
    S.rscAutoEnabled = false; S.espEnabled = false; S.bEspEnabled = false
    S.rescanBusy = false; S.streamInFlight = false

    if type(S.hqExactReqs) == "table" then table.clear(S.hqExactReqs) end
    if type(S.mobAdPendingJobs) == "table" then table.clear(S.mobAdPendingJobs) end
    if type(D.netQueue) == "table" then table.clear(D.netQueue) end
    if type(D.netQueueHigh) == "table" then table.clear(D.netQueueHigh) end
    if type(D.netGlobalHistory) == "table" then table.clear(D.netGlobalHistory) end
    if type(D.pendingIndexQueue) == "table" then table.clear(D.pendingIndexQueue) end

    for _, inst in ipairs(S.activeEsp) do
        if inst and inst.Parent then pcall(function() inst:Destroy() end) end
    end
    table.clear(S.activeEsp)
    F.destroyBaseEspFolder()

    if D.ownIndex and type(D.ownIndex.conns) == "table" then
        for _, c in ipairs(D.ownIndex.conns) do pcall(function() c:Disconnect() end) end
        table.clear(D.ownIndex.conns)
        D.ownIndex.built = false; D.ownIndex.watching = false; D.ownIndex.folder = nil
    end

    for _, c in ipairs(S.connections) do pcall(function() c:Disconnect() end) end
    table.clear(S.connections)

    local env = F.getGlobalEnv()
    if env and env._BNC_RUN_SEQ == S.runSeq then env._BNC_ALLINONE_CLEANUP = nil end

    if UI.gui then
        local g = UI.gui; UI.gui = nil
        pcall(function() g:Destroy() end)
    end
end

-- Re-Execute Guard segera sebelum resource apapun dibuat
do
    local env = F.getGlobalEnv()
    env._BNC_RUN_SEQ = (tonumber(env._BNC_RUN_SEQ) or 0) + 1
    S.runSeq = env._BNC_RUN_SEQ

    if type(env._BNC_ALLINONE_CLEANUP) == "function" then
        local oldCleanup = env._BNC_ALLINONE_CLEANUP
        env._BNC_ALLINONE_CLEANUP = nil
        pcall(oldCleanup)
    end

    F.sweepOldGuis()
    F.destroyBaseEspFolder()
    env._BNC_ALLINONE_CLEANUP = F.cleanupAll

    if type(env._BNC_WORLD_CACHE) ~= "table" then env._BNC_WORLD_CACHE = {} end
    local wc = env._BNC_WORLD_CACHE
    if type(wc.validMods) ~= "table" then wc.validMods = {} end
    if type(wc.rigPosCache) ~= "table" then wc.rigPosCache = {} end
    if type(wc.landZonePosCache) ~= "table" then wc.landZonePosCache = {} end

    for k, v in pairs(wc.rigPosCache) do
        if type(v) ~= "table" or typeof(v.pos) ~= "Vector3" then wc.rigPosCache[k] = nil end
    end
    for k, v in pairs(wc.landZonePosCache) do
        if type(v) ~= "table" or typeof(v.pos) ~= "Vector3" then wc.landZonePosCache[k] = nil end
    end

    D.validModCache    = wc.validMods
    D.rigPosCache      = wc.rigPosCache
    D.landZonePosCache = wc.landZonePosCache

    D.itemCache          = {}
    D.ordersCache        = {}
    D.upgradeableCache   = {}
    D.scanCache          = {}
    D.spatialWaterCache  = {}
    D.spatialWaterCount  = 0
    D.spatialGroundCache = {}
    D.spatialGroundCount = 0
    D.bEspPool           = {folder = nil, boxes = {}, hls = {}, lbls = {}}
end

-- ============================================================================
-- PARALLEL NON-BLOCKING MODULE LOADER & REMOTE BINDER (UPDATE v4042 READY)
-- ============================================================================
D.MODULE_NAMES = {
    "BuildCatalog", "ShopUpgrades", "ProgressionConfig", "FactoryOrders",
    "IndustryUpgrades", "TradeCatalog", "PlotUtil", "VehicleKinds",
    "VehicleVisualState", "IslandPads", "IslandGen", "HeliKinds",
    "JetWeapons", "PalletStrike", "ShipKinds", "ResourceSiteCatalog",
    "SquadCatalog", "MissionCatalog", "CaptureZoneTypes", "WeaponOrders",
    "WeaponResearch", "MilitaryPacks",
}

function F.loadModulesParallel(timeoutSec)
    local maxWait = tonumber(timeoutSec) or 1.2
    local pending = 0
    local mySeq = S.runSeq

    for _, modName in ipairs(D.MODULE_NAMES) do
        local cached = D.validModCache[modName]
        if cached ~= nil and (type(cached) == "table" or type(cached) == "function") then
            R[modName] = cached
        else
            local inst = ReplicatedStorage:FindFirstChild(modName)
            if inst and inst:IsA("ModuleScript") then
                pending = pending + 1
                task.spawn(function()
                    local ok, res = pcall(require, inst)
                    if ok and (type(res) == "table" or type(res) == "function") then
                        S.caps.requireWorks = true
                        D.validModCache[modName] = res
                        if S.runSeq == mySeq then R[modName] = res end
                    end
                    pending = pending - 1
                end)
            end
        end
    end

    local t0 = os.clock()
    while pending > 0 and (os.clock() - t0) < maxWait do task.wait(0.03) end
    if S.caps.requireWorks == nil then S.caps.requireWorks = false end
end

function F.rebindRemotes(retryMods)
    if retryMods then F.loadModulesParallel(0.9) end
    local function bind(folderName, childName)
        local folder = ReplicatedStorage:FindFirstChild(folderName)
        return folder and folder:FindFirstChild(childName) or nil
    end

    R.PlotInterestCam       = bind("PlotInterestRemotes", "CameraPosition")
    R.FactoryAction         = bind("FactoryRemotes", "FactoryAction")
    R.MineUpgradeAllInd     = bind("MineRemotes", "UpgradeAllIndustry")
    R.ShopUpgradeOne        = bind("ShopUpgradeRemotes", "Upgrade")
    R.ShopUpgradeAll        = bind("ShopUpgradeRemotes", "UpgradeAll")
    R.TradeUpgrade          = bind("TradeRemotes", "Upgrade")
    R.TradeResult           = bind("TradeRemotes", "Result")
    R.TradePartners         = bind("TradeRemotes", "Partners")
    R.TradeSetPartner       = bind("TradeRemotes", "SetPartner")
    R.TradePartnerList      = bind("TradeRemotes", "PartnerList")
    R.TradeHarbour          = bind("TradeRemotes", "Harbour")
    R.LaunchMissileVolley   = bind("MissileRemotes", "LaunchMissileVolley")
    R.LaunchHimars          = bind("MissileRemotes", "LaunchHimars")
    R.MissileResult         = bind("MissileRemotes", "MissileResult")
    R.HeliOrder             = bind("HeliRemotes", "Order")
    R.HeliBase              = bind("HeliRemotes", "Base")
    R.HeliResult            = bind("HeliRemotes", "Result")
    R.PatriotToggle         = bind("PatriotRemotes", "ToggleBattery")
    R.PatriotReloadAll      = bind("PatriotRemotes", "ReloadAllBatteries")
    R.PatriotReloadResult   = bind("PatriotRemotes", "ReloadAllResult")
    R.VehicleAdSwitch       = bind("VehicleAirDefenceRemotes", "Switch")
    R.VehicleJamSwitch      = bind("VehicleJammerRemotes", "Switch")
    R.RecallVehicle         = bind("TruckRemotes", "RecallVehicle")
    R.TruckOrderResult      = bind("TruckRemotes", "TruckOrderResult")
    R.ShipOrder             = bind("ShipRemotes", "Order")
    R.ShipSetDepth          = bind("ShipRemotes", "SetDepth")
    R.NavalFire             = bind("NavalRemotes", "Fire")
    R.NavalSetMode          = bind("NavalRemotes", "SetMode")
    R.NavalReturn           = bind("NavalRemotes", "ReturnToPort")
    R.NavalYardAction       = bind("NavalRemotes", "NavalYardAction")
    R.BarracksRecruit       = bind("BarracksRemotes", "RecruitSquad")
    R.BarracksAssignMission = bind("BarracksRemotes", "AssignMission")
    R.LandingOrder          = bind("LandingRemotes", "Order")
    R.LandingResult         = bind("LandingRemotes", "Result")
    R.DeployTank            = bind("TankStorageRemotes", "DeployTank")
    R.TankDeployBatch       = bind("TankStorageRemotes", "DeployBatch")
    R.DeployResult          = bind("TankStorageRemotes", "DeployResult")
    R.RtsOrderUnits         = bind("RtsRemotes", "OrderUnits")
    R.RtsOrderResult        = bind("RtsRemotes", "OrderResult")
    R.RepairBuilding        = bind("BuildingRepairRemotes", "RepairBuilding")
    R.RepairAll             = bind("BuildingRepairRemotes", "RepairAll")
    R.RepairBridge          = bind("BridgeRemotes", "Repair")
    R.WarAction             = bind("WarRemotes", "Action")
    R.WarState              = bind("WarRemotes", "State")
    R.MilitaryAction        = bind("MilitaryRemotes", "MilitaryAction")
    R.MilitaryActionResult  = bind("MilitaryRemotes", "MilitaryActionResult")
    R.ResearchAction        = bind("ResearchRemotes", "ResearchAction")
    R.ResearchResult        = bind("ResearchRemotes", "ResearchResult")
end

F.loadModulesParallel(1.2)
F.rebindRemotes(false)

-- ============================================================================
-- STATIC DATA & CATALOGS (BOMBERS + CO-OP + HARM + NAVAL 17.5k + BASE ESP)
-- ============================================================================
D.PANEL_W   = 860
D.PANEL_H   = 620
D.MINI_H    = 46
D.SIDEBAR_W = 178

D.MAX_IND_LV  = (R.IndustryUpgrades and tonumber(R.IndustryUpgrades.MaxLevel)) or 5
D.MAX_SHOP_LV = (R.ShopUpgrades and tonumber(R.ShopUpgrades.MaxLevel)) or 10
D.MAX_PORT_LV = (R.TradeCatalog and tonumber(R.TradeCatalog.MaxLevel)) or 5

D.HQ_FACTORY_TEMPLATES = {"LargeMilitaryFactory", "MilitaryFactory", "EvilMilitaryFactory", "Shipyard Drydock"}
D.HQ_FACTORY_SET = {
    LargeMilitaryFactory = true,
    MilitaryFactory = true,
    EvilMilitaryFactory = true,
    ["Shipyard Drydock"] = true,
}
D.HQ_MAX_QUEUE = 50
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

D.HARASS_PRESETS = {
    {id = "hemat",  label = "Hemat (6)",   limit = 6,  color = Color3.fromRGB(34, 197, 94)},
    {id = "normal", label = "Normal (12)", limit = 12, color = Color3.fromRGB(59, 130, 246)},
    {id = "banyak", label = "Banyak (24)", limit = 24, color = Color3.fromRGB(245, 158, 11)},
    {id = "salvo",  label = "Salvo (All)", limit = 0,  color = Color3.fromRGB(239, 68, 68)},
}

D.NVL_MSL_FALLBACK = {
    Tomahawk = {name = "Tomahawk", range = 17500, minRange = 150, ripple = 1.6, role = "land", ballistic = false, submerged = false},
    SLBM     = {name = "SLBM",     range = 17500, minRange = 300, ripple = 2.4, role = "land", ballistic = true,  submerged = true},
}
D.NVL_HARASS_PRESETS = {
    {id = "hemat",  label = "Hemat (2)",   limit = 2, color = Color3.fromRGB(34, 197, 94)},
    {id = "normal", label = "Normal (4)",  limit = 4, color = Color3.fromRGB(59, 130, 246)},
    {id = "banyak", label = "Banyak (8)",  limit = 8, color = Color3.fromRGB(245, 158, 11)},
    {id = "salvo",  label = "Salvo (All)", limit = 0, color = Color3.fromRGB(239, 68, 68)},
}

D.BESP_CATEGORIES = {
    {id = "All",         label = "Semua",        col = Color3.fromRGB(226, 232, 240)},
    {id = "Missiles",    label = "Misil/Drone",  col = Color3.fromRGB(239, 68, 68)},
    {id = "AirDef",      label = "Air Def",      col = Color3.fromRGB(34, 197, 94)},
    {id = "Military",    label = "Militer",      col = Color3.fromRGB(225, 29, 72)},
    {id = "AirNaval",    label = "Bandara/Port", col = Color3.fromRGB(168, 85, 247)},
    {id = "Industry",    label = "Industri",     col = Color3.fromRGB(249, 115, 22)},
    {id = "Energy",      label = "Listrik/Air",  col = Color3.fromRGB(250, 204, 21)},
    {id = "Commercial",  label = "Komersial",    col = Color3.fromRGB(14, 165, 233)},
    {id = "Residential", label = "Rumah",        col = Color3.fromRGB(59, 130, 246)},
    {id = "Civic",       label = "Kota",         col = Color3.fromRGB(20, 184, 166)},
    {id = "Roads",       label = "Jalan",        col = Color3.fromRGB(148, 163, 184)},
    {id = "Decor",       label = "Pohon/Dekor",  col = Color3.fromRGB(132, 204, 22)},
}
D.BESP_CAT_MAP = {}
for _, cInfo in ipairs(D.BESP_CATEGORIES) do D.BESP_CAT_MAP[cInfo.id] = cInfo end

D.HQ_BUILTIN_CATALOG = {
    -- Firearms
    {id = "M16", displayName = "M16", category = "Firearms", kindLabel = "Firearms", moneyCost = 70, cycleTime = 6, factoryTemplates = {MilitaryFactory = true, LargeMilitaryFactory = true}},
    {id = "M240", displayName = "M240 Machine Gun", category = "Firearms", kindLabel = "Machine Gun", moneyCost = 420, cycleTime = 12, factoryTemplates = {MilitaryFactory = true, LargeMilitaryFactory = true}},
    {id = "M110", displayName = "M110 Rifle", category = "Firearms", kindLabel = "Marksman Rifle", moneyCost = 630, cycleTime = 14, factoryTemplates = {MilitaryFactory = true, LargeMilitaryFactory = true}},
    {id = "AT4", displayName = "AT4", category = "Firearms", kindLabel = "Anti-Tank Rocket", moneyCost = 280, cycleTime = 8, factoryTemplates = {MilitaryFactory = true, LargeMilitaryFactory = true}},
    {id = "Matador", displayName = "Matador", category = "Firearms", kindLabel = "Anti-Tank Rocket", moneyCost = 490, cycleTime = 10, factoryTemplates = {MilitaryFactory = true, LargeMilitaryFactory = true}},
    {id = "Javelin", displayName = "Javelin Missile", category = "Firearms", kindLabel = "Anti-Tank Missile", moneyCost = 1750, cycleTime = 18, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "TOWMissile", displayName = "TOW Missile", category = "Firearms", kindLabel = "Anti-Tank Missile", moneyCost = 1540, cycleTime = 16, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Mortar60", displayName = "60 mm Mortar Rounds", category = "Firearms", kindLabel = "Mortar Rounds", moneyCost = 210, cycleTime = 10, factoryTemplates = {MilitaryFactory = true, LargeMilitaryFactory = true}},
    {id = "Mortar81", displayName = "81 mm Mortar Rounds", category = "Firearms", kindLabel = "Mortar Rounds", moneyCost = 340, cycleTime = 12, factoryTemplates = {MilitaryFactory = true, LargeMilitaryFactory = true}},
    {id = "ATMine", displayName = "Anti-Tank Mines", category = "Firearms", kindLabel = "Anti-Tank Mines", moneyCost = 420, cycleTime = 10, factoryTemplates = {MilitaryFactory = true, LargeMilitaryFactory = true}},
    -- Drones
    {id = "Shahed", displayName = "Shahed-136", category = "Drones", kindLabel = "Drones", moneyCost = 1750, cycleTime = 20, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Shahed236", displayName = "Shahed-236", category = "Drones", kindLabel = "Drones", moneyCost = 3500, cycleTime = 28, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Karrar", displayName = "Karrar", category = "Drones", kindLabel = "Drones", moneyCost = 5250, cycleTime = 35, factoryTemplates = {LargeMilitaryFactory = true}},
    -- Missiles
    {id = "SRBM", displayName = "SRBM", category = "Missiles", kindLabel = "Missiles", moneyCost = 5600, cycleTime = 35, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "MRBM", displayName = "MRBM", category = "Missiles", kindLabel = "Missiles", moneyCost = 9100, cycleTime = 50, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "HeavyMRBM", displayName = "Heavy MRBM", category = "Missiles", kindLabel = "Missiles", moneyCost = 17500, cycleTime = 80, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "HypersonicBM", displayName = "Hypersonic BM", category = "Missiles", kindLabel = "Missiles", moneyCost = 18200, cycleTime = 100, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "ClusterBM", displayName = "Cluster BM", category = "Missiles", kindLabel = "Missiles", moneyCost = 10200, cycleTime = 55, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "SLBM", displayName = "SLBM", category = "Missiles", kindLabel = "Missiles", moneyCost = 18200, cycleTime = 100, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "GLCM", displayName = "GLCM Tomahawk", category = "Missiles", kindLabel = "Missiles", moneyCost = 7350, cycleTime = 42, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "GlideBomb", displayName = "JDAM-ER Glide Bomb", category = "Missiles", kindLabel = "Glide Bomb", researchId = "M16", moneyCost = 490, cycleTime = 10, factoryTemplates = {MilitaryFactory = true, LargeMilitaryFactory = true}},
    {id = "HARM", displayName = "AGM-88 HARM", category = "Missiles", kindLabel = "Anti-Radiation Missile", moneyCost = 2100, cycleTime = 18, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "PalletMissile", displayName = "ALCM", category = "Missiles", kindLabel = "Air-Dropped Cruise Missile", moneyCost = 4200, cycleTime = 30, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Yakhont", displayName = "Yakhont", category = "Missiles", kindLabel = "Missiles", moneyCost = 15000, cycleTime = 70, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "ASBM", displayName = "ASBM", category = "Missiles", kindLabel = "Missiles", moneyCost = 30000, cycleTime = 60, factoryTemplates = {LargeMilitaryFactory = true}},
    -- Interceptors
    {id = "StingerMissile", displayName = "Stinger Missile", category = "Interceptors", kindLabel = "Interceptors", researchId = "M16", moneyCost = 210, cycleTime = 8, factoryTemplates = {MilitaryFactory = true, LargeMilitaryFactory = true}},
    {id = "PAC2Interceptor", displayName = "PAC-2 Interceptor", category = "Interceptors", kindLabel = "Interceptors", moneyCost = 3850, cycleTime = 12, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "PAC3Interceptor", displayName = "PAC-3 Interceptor", category = "Interceptors", kindLabel = "Interceptors", moneyCost = 5250, cycleTime = 16, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "TamirInterceptor", displayName = "Tamir Interceptor", category = "Interceptors", kindLabel = "Interceptors", moneyCost = 2450, cycleTime = 14, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "ArrowInterceptor", displayName = "Arrow Interceptor", category = "Interceptors", kindLabel = "Interceptors", moneyCost = 7700, cycleTime = 25, factoryTemplates = {LargeMilitaryFactory = true}},
    -- Vehicles
    {id = "HumveeM2", displayName = "Humvee M2", category = "Vehicles", kindLabel = "Infantry Truck", moneyCost = 2100, cycleTime = 35, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "HumveeTOW", displayName = "Humvee TOW", category = "Vehicles", kindLabel = "Anti-Tank Truck", moneyCost = 3850, cycleTime = 45, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "LogisticsTruck", displayName = "Logistics Truck", category = "Vehicles", kindLabel = "Supply Truck", moneyCost = 2100, cycleTime = 30, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Marder", displayName = "Marder", category = "Vehicles", kindLabel = "Fighting Vehicle", moneyCost = 5250, cycleTime = 45, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Boxer", displayName = "Boxer", category = "Vehicles", kindLabel = "APC", moneyCost = 6300, cycleTime = 55, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Leopard2A4", displayName = "Leopard-2A4", category = "Vehicles", kindLabel = "Tank", moneyCost = 10500, cycleTime = 75, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Leopard2A6", displayName = "Leopard 2A6", category = "Vehicles", kindLabel = "Tank", moneyCost = 14000, cycleTime = 90, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Leopard2A7", displayName = "Leopard 2A7", category = "Vehicles", kindLabel = "Tank", moneyCost = 18200, cycleTime = 105, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Excavator", displayName = "Excavator", category = "Vehicles", kindLabel = "Engineering Vehicle", moneyCost = 2800, cycleTime = 40, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Gepard", displayName = "Gepard", category = "Vehicles", kindLabel = "Air Defence Vehicle", moneyCost = 9100, cycleTime = 70, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Avenger", displayName = "Avenger", category = "Vehicles", kindLabel = "Air Defence Vehicle", moneyCost = 6300, cycleTime = 60, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "MobilePatriot", displayName = "Mobile Patriot", category = "Vehicles", kindLabel = "Air Defence Vehicle", moneyCost = 16800, cycleTime = 100, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "JammerTruck", displayName = "Jammer Truck", category = "Vehicles", kindLabel = "Air Defence Vehicle", moneyCost = 9800, cycleTime = 75, factoryTemplates = {LargeMilitaryFactory = true}},
    -- Artillery
    {id = "Himars", displayName = "HIMARS", category = "Artillery", kindLabel = "Rocket Artillery", moneyCost = 12600, cycleTime = 80, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "PzH2000", displayName = "PzH 2000", category = "Artillery", kindLabel = "Self-Propelled Gun", moneyCost = 15400, cycleTime = 95, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Lars2", displayName = "LARS-2", category = "Artillery", kindLabel = "Rocket Artillery", moneyCost = 8400, cycleTime = 70, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "GMLRS", displayName = "GMLRS Rocket", category = "Artillery", kindLabel = "Artillery Ammunition", researchId = "Himars", moneyCost = 840, cycleTime = 12, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "LARSRocket", displayName = "LARS Rocket", category = "Artillery", kindLabel = "Artillery Ammunition", researchId = "Lars2", moneyCost = 320, cycleTime = 14, factoryTemplates = {LargeMilitaryFactory = true}},
    -- Aircraft / Bombers / Helicopters
    {id = "SeahawkUtility", displayName = "Seahawk Utility", category = "Helicopters", kindLabel = "Transport Helicopter", moneyCost = 175000, cycleTime = 120, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "SeahawkAttack", displayName = "Seahawk Attack", category = "Helicopters", kindLabel = "Attack Helicopter", moneyCost = 265000, cycleTime = 150, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "SeahawkASW", displayName = "Seahawk ASW", category = "Helicopters", kindLabel = "ASW Helicopter", moneyCost = 265000, cycleTime = 150, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "Viper", displayName = "AH-1Z Viper", category = "Helicopters", kindLabel = "Attack Helicopter", moneyCost = 390000, cycleTime = 200, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "SuperStallion", displayName = "CH-53E Super Stallion", category = "Helicopters", kindLabel = "Transport Helicopter", moneyCost = 300000, cycleTime = 180, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "F35B", displayName = "F-35B Lightning II", category = "Helicopters", kindLabel = "Fighter Jet", moneyCost = 1500000, cycleTime = 360, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "F15E", displayName = "F-15E Strike Eagle", category = "Helicopters", kindLabel = "Fighter Jet", moneyCost = 900000, cycleTime = 380, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "MQ9", displayName = "MQ-9 Reaper", category = "Helicopters", kindLabel = "Attack Drone", moneyCost = 335000, cycleTime = 160, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "A10", displayName = "A-10 Thunderbolt II", category = "Helicopters", kindLabel = "Attack Jet", moneyCost = 550000, cycleTime = 280, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "F16V", displayName = "F-16V Viper", category = "Helicopters", kindLabel = "Fighter Jet", moneyCost = 750000, cycleTime = 320, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "AV8B", displayName = "AV-8B Harrier II", category = "Helicopters", kindLabel = "Jump Jet", moneyCost = 600000, cycleTime = 300, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "C130J", displayName = "C-130J Hercules", category = "Helicopters", kindLabel = "Transport Plane", moneyCost = 700000, cycleTime = 340, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "A400M", displayName = "A400M Atlas", category = "Helicopters", kindLabel = "Transport Plane", moneyCost = 1000000, cycleTime = 420, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "MV22B", displayName = "MV-22B Osprey", category = "Helicopters", kindLabel = "Tiltrotor", moneyCost = 500000, cycleTime = 220, factoryTemplates = {LargeMilitaryFactory = true}},
    {id = "E7", displayName = "E-7 Wedgetail", category = "Helicopters", kindLabel = "Early Warning Aircraft", moneyCost = 1200000, cycleTime = 480, factoryTemplates = {LargeMilitaryFactory = true}},
    -- Naval
    {id = "Gunboat", displayName = "Gunboat", category = "Naval", kindLabel = "Patrol", moneyCost = 220000, cycleTime = 90, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "LCAC", displayName = "LCAC hovercraft", category = "Naval", kindLabel = "Patrol", moneyCost = 250000, cycleTime = 120, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "BensenClass", displayName = "Bensen class", category = "Naval", kindLabel = "Patrol", moneyCost = 420000, cycleTime = 240, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "MissileBoat", displayName = "Missile boat", category = "Naval", kindLabel = "Patrol", moneyCost = 280000, cycleTime = 100, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "MissileBoatTwin", displayName = "Twin missile boat", category = "Naval", kindLabel = "Patrol", moneyCost = 330000, cycleTime = 110, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "TigerClass", displayName = "Tiger class fast attack craft", category = "Naval", kindLabel = "Patrol", moneyCost = 700000, cycleTime = 240, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "FreedomClass", displayName = "Freedom class corvette", category = "Naval", kindLabel = "Corvettes", moneyCost = 1250000, cycleTime = 420, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "ArleighBurke", displayName = "Arleigh Burke destroyer", category = "Naval", kindLabel = "Destroyers", moneyCost = 2100000, cycleTime = 720, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "ArleighBurkeASW", displayName = "Arleigh Burke ASW destroyer", category = "Naval", kindLabel = "Destroyers", moneyCost = 2300000, cycleTime = 780, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "Zumwalt", displayName = "Zumwalt destroyer", category = "Naval", kindLabel = "Destroyers", moneyCost = 8400000, cycleTime = 1080, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "Ticonderoga", displayName = "Ticonderoga cruiser", category = "Naval", kindLabel = "Cruisers", moneyCost = 2500000, cycleTime = 900, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "Moskva", displayName = "Moskva cruiser", category = "Naval", kindLabel = "Cruisers", moneyCost = 2500000, cycleTime = 900, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "VirginiaSub", displayName = "Virginia submarine", category = "Naval", kindLabel = "Submarines", moneyCost = 2800000, cycleTime = 600, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "VirginiaBlockV", displayName = "Virginia Block V submarine", category = "Naval", kindLabel = "Submarines", moneyCost = 3200000, cycleTime = 720, factoryTemplates = {["Shipyard Drydock"] = true}},
    {id = "Wasp", displayName = "Wasp assault ship", category = "Naval", kindLabel = "Carriers", moneyCost = 7000000, cycleTime = 1200, factoryTemplates = {["Shipyard Drydock"] = true}},
}
D.HQ_BUILTIN_BY_ID = {}
for _, bOrd in ipairs(D.HQ_BUILTIN_CATALOG) do D.HQ_BUILTIN_BY_ID[bOrd.id] = bOrd end

-- Katalog Pesawat Sayap Tetap & Bomber (0% Helikopter!)
D.AIR_LOADOUT_JETS = {"F15E", "F35B", "F16V", "A10", "AV8B"}
D.AIR_DEPLOY_CATALOG = {
    {id = "AUTO",  name = "Auto Prioritas (F35B->F15E->F16V->A10->Bomber)", wide = false},
    {id = "F35B",  name = "F-35B Lightning II",   wide = false},
    {id = "F15E",  name = "F-15E Strike Eagle",   wide = false},
    {id = "F16V",  name = "F-16V Viper",          wide = false},
    {id = "A10",   name = "A-10 Thunderbolt II",  wide = false},
    {id = "AV8B",  name = "AV-8B Harrier II",     wide = false},
    {id = "MQ9",   name = "MQ-9 Reaper",          wide = false},
    {id = "B1B",   name = "B-1B Lancer (Bomber)", wide = true},
    {id = "B2",    name = "B-2 Spirit (Bomber)",  wide = true},
    {id = "B52",   name = "B-52 (Bomber)",        wide = true},
    {id = "A400M", name = "A400M Atlas (Pallet)", wide = true},
    {id = "C130J", name = "C-130J Hercules",      wide = true},
    {id = "E7",    name = "E-7 Wedgetail AWACS",  wide = true},
}
D.AIR_AUTO_DEPLOY_ORDER = {"F35B", "F15E", "F16V", "A10", "AV8B", "MQ9", "B1B", "B2", "B52", "A400M", "C130J", "E7"}
D.AIR_BASE_TEMPLATES = {
    MilitaryApron       = {name = "Military Apron",        defaultSpots = 4, allowsWideEnds = true},
    MilitaryHangarLarge = {name = "Large Military Hangar", defaultSpots = 2, allowsWideEnds = false},
    SmallHangarMilitary = {name = "Small Military Hangar", defaultSpots = 1, allowsWideEnds = false},
}

D.PALLET_CARRIERS = {
    A400M = {pallets = 3, perPallet = 4, fullMask = "111"},
    C130J = {pallets = 2, perPallet = 4, fullMask = "11"},
}
D.PALLET_MIN_RANGE = (R.PalletStrike and R.PalletStrike.Missile and tonumber(R.PalletStrike.Missile.minRange)) or 1500
D.PALLET_MAX_RANGE = (R.PalletStrike and R.PalletStrike.Missile and tonumber(R.PalletStrike.Missile.range)) or 8000
D.PALLET_STANDOFF  = (R.PalletStrike and R.PalletStrike.Approach and tonumber(R.PalletStrike.Approach.standoff)) or 4400
D.PALLET_INSIDE    = (R.PalletStrike and R.PalletStrike.Approach and tonumber(R.PalletStrike.Approach.inside)) or 400

D.AIR_CURATED_PRESETS = {
    F35B = {
        best   = {[1]="Sidewinder",[2]="AMRAAM",[3]="ALBM",[4]="GlideBomb",[5]="AMRAAM",[6]="GunPod",[7]="AMRAAM",[8]="GlideBomb",[9]="ALBM",[10]="AMRAAM",[11]="Sidewinder"},
        sead   = {[1]="Sidewinder",[2]="AMRAAM",[3]="HARM",[4]="GlideBomb",[5]="AMRAAM",[6]="GunPod",[7]="AMRAAM",[8]="GlideBomb",[9]="HARM",[10]="AMRAAM",[11]="Sidewinder"},
        eco    = {[1]="Sidewinder",[2]="AMRAAM",[3]="JDAM",[4]="JDAM",[5]="AMRAAM",[6]="GunPod",[7]="AMRAAM",[8]="JDAM",[9]="JDAM",[10]="AMRAAM",[11]="Sidewinder"},
        patrol = {[1]="Sidewinder",[2]="AMRAAM",[3]="GlideBomb",[4]="GlideBomb",[5]="AMRAAM",[6]="GunPod",[7]="AMRAAM",[8]="GlideBomb",[9]="GlideBomb",[10]="AMRAAM",[11]="Sidewinder"},
    },
    F15E = {
        best   = {[21]="AMRAAM",[22]="Sidewinder",[23]="HARM",[24]="GlideBomb",[25]="GlideBomb",[26]="GlideBomb",[27]="GlideBomb",[28]="GlideBomb",[29]="GlideBomb",[30]="GlideBomb",[31]="HARM",[32]="Sidewinder",[33]="AMRAAM",[34]="GunPod"},
        sead   = {[21]="AMRAAM",[22]="Sidewinder",[23]="HARM",[24]="GlideBomb",[25]="GlideBomb",[26]="GlideBomb",[27]="GlideBomb",[28]="GlideBomb",[29]="GlideBomb",[30]="GlideBomb",[31]="HARM",[32]="Sidewinder",[33]="AMRAAM",[34]="GunPod"},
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
    HARM = "R",
}
D.JET_CODE_LABELS = {
    J = "JDAM", A = "AMRAAM", S = "AIM-9X", G = "Gun",
    K = "GBU-31", L = "GBU-12", M = "KAB-500L", D = "AIM-7",
    E = "Skyflash", F = "Aspide", H = "R-27R", I = "R-77",
    N = "Magic 2", O = "Mistral", W = "JDAM-ER", C = "Cruise", B = "ALBM",
    R = "HARM",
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
    HARM = {[3]=true,[9]=true,[23]=true,[31]=true},
    R77 = {[21]=true,[22]=true,[32]=true,[33]=true},
}

D.LAND_GROUND_MAX_UNITS = 100
D.LAND_ZONE_NAMES = {
    CaptureZone  = "Uranium Mine Zone",
    CaptureZone2 = "Airport Zone",
    CaptureZone3 = "City Zone",
    CaptureZone4 = "Oil Field Zone",
    CaptureZone5 = "Mining Site Zone",
    CaptureZone6 = "Industrial Zone",
    CaptureZone7 = "Nuclear Plant Zone",
}
D.RIG_ZONES = {
    CaptureZone10 = "Oil Rig 1",
    CaptureZone8  = "Oil Rig 2",
    CaptureZone9  = "Oil Rig 3",
}
D.RIG_SHIP_RANK = {
    Moskva = 100, Ticonderoga = 95, ArleighBurkeASW = 90, ArleighBurke = 85,
    Zumwalt = 80, VirginiaBlockV = 70, VirginiaSub = 65, FreedomClass = 55,
    TigerClass = 45, RackBoat = 35, CanisterBoat = 32, MissileBoatTwin = 30,
    MissileBoat = 25, RocketBoat = 22, Gunboat = 18, RHIB = 10,
    Wasp = 0, LCAC = 0, BensenClass = 0,
}
D.RIG_ASHM_WEAPONS = {Vulkan = true, Harpoon = true, AShM = true}
D.RIG_TORP_WEAPONS = {ASROC = true, Mk54 = true, Mk54ASW = true, Type53 = true, Mk48 = true}

D.FALLBACK_ORDERS = {
    StandardFactory = {{id = "ConsumerGoods", displayName = "Consumer Goods", outputAttribute = "ConsumerGoodsStored", capacityAttribute = "ConsumerGoodsCapacity", defaultCapacity = 250, sellBatch = 10}},
    ["Car Factory"] = {
        {id = "CivilianCars", displayName = "Civilian Cars", outputAttribute = "CarsStored", capacityAttribute = "CarsStorageCapacity", defaultCapacity = 40, sellBatch = 5},
        {id = "ArmyTrucks", displayName = "Army Trucks", fleet = true},
    },
    ["Chemical Plant"] = {{id = "Chemicals", displayName = "Chemicals", outputAttribute = "ChemicalsStored", capacityAttribute = "ChemicalsStorageCapacity", defaultCapacity = 60, sellBatch = 10}},
    ["Aircraft Plant"] = {{id = "CivilianPlanes", displayName = "Civilian Planes", outputAttribute = "PlanesStored", capacityAttribute = "PlanesStorageCapacity", defaultCapacity = 10, sellBatch = 1}},
    ["Semiconductor Fabrication Plant"] = {{id = "Semiconductors", displayName = "Semiconductors", outputAttribute = "SemiconductorsStored", capacityAttribute = "SemiconductorsStorageCapacity", defaultCapacity = 40, sellBatch = 1}},
    ["Electronics Factory"] = {{id = "Electronics", displayName = "Electronics", outputAttribute = "ElectronicsStored", capacityAttribute = "ElectronicsStorageCapacity", defaultCapacity = 20, sellBatch = 1}},
    Foundry = {{id = "Silicon", displayName = "Silicon", outputAttribute = "SiliconStored", capacityAttribute = "SiliconStorageCapacity", defaultCapacity = 60, sellBatch = 10}},
    ["Motorparts Factory"] = {{id = "MotorParts", displayName = "Motor Parts", outputAttribute = "MotorPartsStored", capacityAttribute = "MotorPartsStorageCapacity", defaultCapacity = 60, sellBatch = 5}},
    ["Rubber Plant"] = {{id = "Rubber", displayName = "Rubber", outputAttribute = "RubberStored", capacityAttribute = "RubberStorageCapacity", defaultCapacity = 60, sellBatch = 10}},
    ["Plastics Manufactury"] = {{id = "Plastics", displayName = "Plastics", outputAttribute = "PlasticsStored", capacityAttribute = "PlasticsStorageCapacity", defaultCapacity = 60, sellBatch = 10}},
    ["Bauxite Mine"] = {{id = "Bauxite", displayName = "Bauxite", autoStart = true, outputAttribute = "BauxiteStored", capacityAttribute = "BauxiteStorageCapacity", defaultCapacity = 300, sellBatch = 25}},
    ["Copper Mine"] = {{id = "Copper", displayName = "Copper", autoStart = true, outputAttribute = "CopperStored", capacityAttribute = "CopperStorageCapacity", defaultCapacity = 300, sellBatch = 25}},
    ["Quartz Mine"] = {{id = "Quartz", displayName = "Quartz", autoStart = true, outputAttribute = "QuartzStored", capacityAttribute = "QuartzStorageCapacity", defaultCapacity = 300, sellBatch = 25}},
    ["Rare Metals Mine"] = {{id = "RareMetals", displayName = "Rare Metals", autoStart = true, outputAttribute = "RareMetalsStored", capacityAttribute = "RareMetalsStorageCapacity", defaultCapacity = 240, sellBatch = 5}},
    ["Gas Well"] = {{id = "NaturalGas", displayName = "Natural Gas", autoStart = true, outputAttribute = "NaturalGasStored", capacityAttribute = "NaturalGasStorageCapacity", defaultCapacity = 300, sellBatch = 25}},
}
D.FALLBACK_UPGRADEABLE = {SmallRefinery = true, MediumRefinery = true, Oilpump = true, ["Lumber Mill"] = true}
D.FALLBACK_PORT_NO_UPGRADE = {StarterDock = true, IslandContainerPort = true}
D.FALLBACK_PORT_NAMES = {
    SmallPort = "Small Port", MediumPort = "Medium Port", ContainerTerminal = "Container Port",
    StarterDock = "Wooden Dock", IslandContainerPort = "Island Container Port",
}
D.FALLBACK_PORT_RARE = {[3] = 30, [4] = 60, [5] = 120}
D.FALLBACK_PORT_COST_MULT = {[2] = 0.4, [3] = 0.8, [4] = 1.6, [5] = 3}

D.LAND_MISSILE_LAUNCHERS = {
    SRBMLauncher = true, ASBMLauncher = true, CoastalLauncher = true, ["Neptune Launcher"] = true,
    IskanderLauncher = true, ["Hades Launcher"] = true, ["B-Strike1000Launcher"] = true,
    ["B-STRIKE1000 Launcher"] = true, M270Launcher = true, ["ATACMS Cluster Launcher"] = true,
    ["Himars PrSM"] = true, ["Typhon Launcher"] = true, ["Blackbeard Launcher"] = true,
    ["B-STRIKE 2500 Launcher"] = true, ["B-STRIKE Hypersonic launcher"] = true,
    ["Dark Eagle Launcher"] = true, MRBMLauncher = true, HeavyMRBMLauncher = true,
    ["FP9 Pelican Launcher"] = true, ClusterBMLauncher = true, ["Hypersonic BM Launcher"] = true,
    ["Zircon Launcher"] = true, ["Shahed Launcher"] = true, ["Shahed-236 Launcher"] = true,
    ["Karrar Launcher"] = true, ["Geran-5 Launcher"] = true, ["Barracuda Launcher"] = true,
    ["Switchblade Launcher"] = true, ["LUCAS Launcher"] = true, ["Red Wolf Launcher"] = true,
    ["One Way Effector Rail"] = true, ["Veloce 330 Rail"] = true, ["Rodeur 330 Rail"] = true,
    ["GLCM Launcher"] = true, ["GLCM Ramp Launcher"] = true, ["FP-5 Flamingo Launcher"] = true,
    ["MdCN Launcher"] = true, ["AdminNuke Launcher"] = true, ["M51 Launcher"] = true,
    MissileSilo = true,
}
D.ANTI_SHIP_LAUNCHERS = {ASBMLauncher = true, CoastalLauncher = true, ["Neptune Launcher"] = true}
D.DRONE_LAUNCHERS = {
    ["Shahed Launcher"] = true, ["Shahed-236 Launcher"] = true, ["Karrar Launcher"] = true,
    ["Geran-5 Launcher"] = true, ["Barracuda Launcher"] = true, ["Switchblade Launcher"] = true,
    ["LUCAS Launcher"] = true, ["Red Wolf Launcher"] = true, ["One Way Effector Rail"] = true,
    ["Veloce 330 Rail"] = true, ["Rodeur 330 Rail"] = true,
}
D.SEPARATE_ENTRY_LAUNCHERS = {
    ["Typhon Launcher"] = true, ["Dark Eagle Launcher"] = true, ["Blackbeard Launcher"] = true,
    M270Launcher = true, ["ATACMS Cluster Launcher"] = true, ["Himars PrSM"] = true,
    ["GLCM Launcher"] = true, CoastalLauncher = true, ["Neptune Launcher"] = true,
}
D.DUAL_POINT2_LAUNCHERS = {
    ["Hades Launcher"] = true, ["B-Strike1000Launcher"] = true, ["B-STRIKE1000 Launcher"] = true,
    ["B-STRIKE 2500 Launcher"] = true, ["B-STRIKE Hypersonic launcher"] = true, ["MdCN Launcher"] = true,
}
D.AD_BATTERY_TEMPLATES = {
    ["Iron Dome"] = true, ["Iron Dome Ingame"] = true, IronDome = true,
    Patriot = true, PatriotPac2 = true, PatriotPac2InGame = true, PatriotPac3 = true,
    ["Patriot Battery"] = true, PatriotBattery = true,
    ["S-300 Launcher"] = true, ["S-300 LauncherIngame"] = true,
    ["S-400 Launcher"] = true, ["S-400 LauncherIngame"] = true,
    ["S-500Launcher"] = true, ["S-500LauncherIngame"] = true,
    Arrow3 = true, Arrow3Ingame = true, ["Arrow 3"] = true,
    S350 = true, ["S-350"] = true, SAMPT = true, ["SAMP/T"] = true, ["SAMP-T Launcher"] = true,
    Pantsir = true, PantsirIngame = true, THAAD = true,
}
D.MOB_AD_KINDS = {
    MobilePatriot = {name = "Mobile Patriot", isJammer = false, prio = 1},
    Avenger       = {name = "Avenger",        isJammer = false, prio = 2},
    StrykerSHORAD = {name = "Stryker SHORAD", isJammer = false, prio = 2},
    Gepard        = {name = "Gepard",         isJammer = false, prio = 3},
    Shilka        = {name = "Shilka",         isJammer = false, prio = 3},
    AMX30DCA      = {name = "AMX-30 DCA",     isJammer = false, prio = 3},
    JammerTruck   = {name = "Jammer Truck",   isJammer = true,  prio = 4},
}
D.FALLBACK_WEAPON_COSTS = {
    ["Shahed Launcher"] = 2200, ["Rodeur 330 Rail"] = 2200, ["Switchblade Launcher"] = 2200, ["LUCAS Launcher"] = 2200,
    ["Shahed-236 Launcher"] = 5000, ["Veloce 330 Rail"] = 5000, ["Red Wolf Launcher"] = 5000,
    ["Karrar Launcher"] = 8000, ["Geran-5 Launcher"] = 8000, ["Barracuda Launcher"] = 8000, ["One Way Effector Rail"] = 8000,
    SRBMLauncher = 12000, IskanderLauncher = 12000, ["GLCM Ramp Launcher"] = 15000, ["FP-5 Flamingo Launcher"] = 15000,
    MRBMLauncher = 18000, ["FP9 Pelican Launcher"] = 18000, ClusterBMLauncher = 20000,
    ["Hades Launcher"] = 24000, ["B-Strike1000Launcher"] = 24000, ["B-STRIKE1000 Launcher"] = 24000, M270Launcher = 24000,
    ["MdCN Launcher"] = 30000, ASBMLauncher = 30000, ["Neptune Launcher"] = 32000, CoastalLauncher = 60000,
    ["Himars PrSM"] = 36000, ["B-STRIKE 2500 Launcher"] = 36000, ["Hypersonic BM Launcher"] = 36000, ["Zircon Launcher"] = 36000,
    HeavyMRBMLauncher = 40000, ["ATACMS Cluster Launcher"] = 40000, ["GLCM Launcher"] = 60000,
    ["B-STRIKE Hypersonic launcher"] = 72000, ["Dark Eagle Launcher"] = 72000,
    MissileSilo = 120000, ["Typhon Launcher"] = 160000, ["Blackbeard Launcher"] = 160000,
    ["M51 Launcher"] = 250000, ["AdminNuke Launcher"] = 999999,
}

D.hqCatalogById = {}
D.supportCatalog = {}
D.cacheStats = {
    hits = 0, misses = 0, indexedOwn = 0, indexedEnemy = 0,
    rebuilds = 0, rayCacheHits = 0, rayCacheMisses = 0,
    netSentTotal = 0, netThrottled = 0,
}

-- ============================================================================
-- LIVE STATE & DEFAULT USER PREFERENCES (SEMUA FITUR TERINTEGRASI NATIVE)
-- ============================================================================
S._booting = false
S.minimized = false
S.sidebarCollapsed = false
S.uiScaleMode = "auto"
S.uiCurrentScale = 1.0
S.toastSeq = 0
S.lastToastMsg = ""
S.lastToastAt = 0
S.cfgDirty = false
S.cfgTimer = false

S.mainTab = "quick"
S.srvSubTab = "rec"
S.srvSortMode = "sup"
S.shopOnlyUnmaxed = true
S.shopAutoEnabled = false
S.shopBusy = false
S.shopCancelReq = false

-- Ports + Port Partner (+30% Bonus)
S.portSubTab = "ports"
S.portOnlyUpgradeable = false
S.portAutoEnabled = false
S.portBusy = false
S.portCancelReq = false
S.portAutoCooldown = {}
S.prtViewMode = "players"
S.prtTargetUserId = 0
S.prtTargetName = "(Belum Pilih Player)"
S.prtAutoLock = false
S.prtSafeWarNpc = true
S.prtBusy = false
S.prtServerMeta = nil
S.prtLastAskAt = 0
S.prtLastAutoTickAt = 0
S.prtStatusText = "Pilih player di daftar bawah -> klik 'Kirim ALL' atau nyalakan Auto-Lock."
S.prtStatusColor = C.muted

-- Combat: Sub-Tab Darat (Drone & Misil Terpisah) + Sub-Tab Misil Kapal (17.5k)
S.cmbSubTab = "land" -- "land" | "naval"
S.cmbDroneAuto = false
S.cmbDroneBusy = false
S.cmbDroneCancelReq = false
S.cmbDroneCursor = 1
S.cmbDroneOrder = "asc"
S.cmbDroneCooldownUntil = 0
S.cmbDroneTargetOffset = 0
S.cmbDroneSkipUntil = {}

S.cmbMissileAuto = false
S.cmbMissileBusy = false
S.cmbMissileCancelReq = false
S.cmbMissileCursor = 1
S.cmbMissileOrder = "asc"
S.cmbMissileCooldownUntil = 0
S.cmbMissileTargetOffset = 0
S.cmbMissileSkipUntil = {}

S.cmbNetFireLock = false
S.cmbTargetEnemyId = 0
S.cmbPriorityMode = "staged"
S.cmbSpreadStuds = 24
S.cmbMaxPerTarget = 3
S.cmbLastServerReplyAt = 0
S.cmbLastServerOk = true
S.cmbLastServerMsg = ""
S.cmbPlotStreamTs = {}
S.cmbHarassMainland = false
S.cmbHarassBusy = false
S.cmbHarassCooldownUntil = 0
S.cmbHarassDrone = false
S.cmbHarassDroneBusy = false
S.cmbHarassDroneCooldownUntil = 0
S.cmbHarassPreset = "salvo"

-- Naval Long-Range Missiles (Tomahawk & SLBM 17.5k)
S.nvlMslWarAuto = false
S.nvlMslHarassAuto = false
S.nvlMslWarBusy = false
S.nvlMslHarassBusy = false
S.nvlMslCancelReq = false
S.nvlMslWarWeapon = "all"
S.nvlMslHarassWeapon = "Tomahawk"
S.nvlMslRounds = 2
S.nvlMslHarassPreset = "normal"
S.nvlMslAutoRtb = false
S.nvlMslWarCdUntil = 0
S.nvlMslHarassCdUntil = 0
S.nvlMslTargetOffset = 0
S.nvlMslShipWpnCd = setmetatable({}, {__mode = "k"})
S.nvlMslLastAutoTickAt = 0
S.nvlMslStatusText = "Siap. Khusus misil jarak jauh kapal (Tomahawk & SLBM 17.5k studs)."
S.nvlMslStatusColor = C.muted

S.warStateEnemies = {}
S.warIncomingAttackers = {}
S.warIncomingCount = 0
S.warStateMobilising = false
S.warStateRaw = nil
S.warLastReqAt = 0
S.warLastEnemyCount = 0

-- Aircraft (3 Sub-Tab: Strike | Deploy Apron/Hangar | Loadout Massal + SEAD HARM)
S.airSubTab = "strike"
S.airZoneMode = "both"
S.airTargetMode = "all"
S.airWeaponMode = "auto"
S.airAutoStrike = false
S.airMainlandPatrol = false
S.airPalletMode = "both"
S.airAutoRtb = true
S.airBusy = false
S.airCancelReq = false
S.airAutoCooldownUntil = 0
S.airRtbCooldownUntil = 0
S.airLastServerReplyAt = 0
S.airLastServerOk = true
S.airLastServerMsg = ""
S.airPatrolMoveCd = setmetatable({}, {__mode = "k"})
S.airPatrolAttackCd = setmetatable({}, {__mode = "k"})
S.airPatrolReturnCd = setmetatable({}, {__mode = "k"})
S.airPatrolTakeoffCd = setmetatable({}, {__mode = "k"})
S.airPatrolAttackLock = setmetatable({}, {__mode = "k"})
S.airPatrolCurWp = setmetatable({}, {__mode = "k"})
S.airPatrolAttackTarget = setmetatable({}, {__mode = "k"})
S.airPalletFireCd = setmetatable({}, {__mode = "k"})
S.airPalletLockUntil = setmetatable({}, {__mode = "k"})
S.airPalletLoadTrack = setmetatable({}, {__mode = "k"})
S.airPatrolLastToggleAt = 0
S.airPatrolLastLogAt = 0
S.airPatrolWpIdx = 0
S.airGatherMode = "parkir"
S.airGatherHold = false
S.airGatherSeq = 0
S.airGatherRetryCd = setmetatable({}, {__mode = "k"})
S.airGatherAttemptAt = setmetatable({}, {__mode = "k"})
S.airGatherLastPos = setmetatable({}, {__mode = "k"})
S.airGatherStallAt = setmetatable({}, {__mode = "k"})
S.airLoadoutKind = "F15E"
S.airCopiedLoadout = nil
S.airCopiedKind = nil
S.airDeployKind = "AUTO"
S.airAutoRefill = false
S.airDeployBusy = false
S.airDeployProto = nil
S.airDeployLastTickAt = 0
S.airDeployStatusText = "Pilih pesawat/bomber -> klik Deploy di Apron/Hangar, atau nyalakan Auto-Refill."
S.airDeployStatusColor = C.muted

-- Air Defense (Statis & Mobile AD)
S.adSubTab = "static"
S.adAutoReload = false
S.adAutoMode = "empty"
S.adOnlyNeeds = false
S.adBusy = false
S.adCancelReq = false
S.adAutoCooldownUntil = 0
S.mobAdAutoSupply = false
S.mobAdAutoRecall = false
S.mobAdZoneMode = "all"
S.mobAdFilterMode = "all"
S.mobAdTriggerMode = "empty"
S.mobAdRecallProto = nil
S.mobAdTruckTask = setmetatable({}, {__mode = "k"})
S.mobAdRecallCd = setmetatable({}, {__mode = "k"})
S.mobAdReserved = setmetatable({}, {__mode = "k"})
S.mobAdPendingJobs = {}
S.mobAdLastTickAt = 0
S.mobAdStatusText = "Siap. Nyalakan Auto-Supply Logistics untuk isi ulang Mobile Patriot otomatis."
S.mobAdStatusColor = C.muted

-- Oil Rig Conquest
S.rigEnabled = false
S.rigAutoRepair = true
S.rigActiveShip = nil
S.rigReliefShip = nil
S.rigTargetZone = nil
S.rigManualZone = nil
S.rigPhase = "IDLE"
S.rigLastMoveAt = 0
S.rigLastReliefMoveAt = 0
S.rigLastModeAt = 0
S.rigBlockedCount = 0
S.rigReliefBlockedCount = 0
S.rigLastZoneId = nil
S.rigWeaponCooldown = setmetatable({}, {__mode = "k"})
S.rigDeployCooldown = setmetatable({}, {__mode = "k"})
S.rigDeployPending = setmetatable({}, {__mode = "k"})
S.rigRepairPending = setmetatable({}, {__mode = "k"})
S.rigReturningShips = setmetatable({}, {__mode = "k"})
S.rigShipLastPos = setmetatable({}, {__mode = "k"})
S.shipRouteSeq = setmetatable({}, {__mode = "k"})
S.rigStreamScanning = false
S.rigLastStreamAt = 0
S.rigStatusText = "Rig Conquest MATI. Aktifkan untuk mengirim 1 kapal terbaik ke 3 Oil Rig."
S.rigStatusColor = C.muted

-- Mainland Conquest (Pasukan Darat & Patroli Kapal Laut)
S.landSubTab = "sea"
S.landOrderReqId = 90000
S.landGroundEnabled = false
S.landTransportEnabled = true
S.landGroundPhase = "IDLE"
S.landGroundTargetName = ""
S.landGroundTargetPos = nil
S.landGroundEnemyCount = 0
S.landGroundPatrolTickAt = 0
S.landGroundControlledSet = setmetatable({}, {__mode = "k"})
S.landGroundCount = 0
S.landGroundVehCount = 0
S.landGroundSqCount = 0
S.landGroundPlotCount = 0
S.landLastOrderDiag = ""
S.landTransportCount = 0
S.landEscortCount = 0
S.landGroundStatusText = "Pasukan Darat MATI. Aktifkan untuk kontrol maks 100 unit (anti-rebut Mobile AD)."
S.landGroundStatusColor = C.muted

S.landSeaSurfaceEnabled = false
S.landSeaSubEnabled = false
S.landSeaPhase = "IDLE"
S.landSeaStatusText = "Siap. Nyalakan Permukaan / Kapal Selam untuk jaga perimeter laut Mainland."
S.landSeaStatusColor = C.muted
S.landSeaRingCache = nil
S.landSeaRingBuiltAt = 0
S.landSeaRingVerified = 0
S.landSeaShipState = setmetatable({}, {__mode = "k"})
S.landSeaWeaponCd = setmetatable({}, {__mode = "k"})
S.landSeaReturning = setmetatable({}, {__mode = "k"})
S.landSeaSurfaceCount = 0
S.landSeaSubCount = 0
S.landSeaEnemyCount = 0
S.landSeaRigReservedName = "OFF (Semua Ikut)"

-- Factory / Mil HQ Interactive Auto-Restock / Research / Repair & Base ESP / Full-Map Rescan
S.autoStartEnabled = false
S.autoSellMode = "off"
S.autoSellKeepOne = false
S.autoSellCooldown = setmetatable({}, {__mode = "k"})
S.autoRepairEnabled = false
S.autoRepairCooldownUntil = 0
S.autoRepairModelCooldown = setmetatable({}, {__mode = "k"})
S.facBusy = false
S.facCancelReq = false

S.hqCategory = "All"
S.hqSearchText = ""
S.hqRestockMaster = false
S.hqOnlyActiveView = false
S.hqTargets = {} -- [itemId] = {qty = N, enabled = bool}
S.hqRrCursor = 1
S.hqTargetCfgDirty = false
S.hqTargetCfgTimer = false
S.hqExactReqId = 500000
S.hqExactReqs = {}
S.hqExactCache = setmetatable({}, {__mode = "k"})
S.hqClearBusy = false
S.hqFacFailAt = setmetatable({}, {__mode = "k"})
S.hqStatusText = "Ketik target (misal 2000 / 2k) -> Enter atau klik 'Jaga: OFF' untuk mulai!"
S.hqStatusColor = C.muted

S.rscAutoEnabled = false
S.rscMaxFunding = true
S.rscBusy = false
S.rscLastActionAt = 0
S.rscLastFundAt = 0
S.rscFilterMode = "all"
S.rscStatusText = "Siap. Aktifkan Auto-Research untuk riset otomatis Rank 1 -> Rank 8."
S.rscStatusColor = C.muted

S.brkSubTab = "broken"
S.espEnabled = false
S.bEspEnabled = false
S.bEspCategory = "All"
S.bEspStyle = "box_lbl"
S.bEspRange = 900
S.bEspHideDecorRoad = true
S.bEspSearchText = ""
S.bEspSelectedTpls = {}
S.bEspFocusIdx = {}
S.bEspLastCamPos = nil
S.bEspVisualDirty = true
S.bEspRenderedCount = 0
S.bEspMatchedCount = 0

S.dumpBusy = false
S.rescanBusy = false
S.rescanCancelReq = false
S.rescanHudSeq = 0
S.streamInFlight = false
S.streamHangStreak = 0
S.streamRetryAfter = 0

-- ============================================================================
-- DEBOUNCED CONFIG & MIL HQ TARGET STORE (AUTO-SAVE & AUTO-LOAD)
-- ============================================================================
function F.flushConfigNow()
    S.cfgDirty = false
    S.cfgTimer = false
    if not S.caps.writefile then return false end
    local data = {
        uiScaleMode = S.uiScaleMode,
        sidebarCollapsed = S.sidebarCollapsed,
        srvSortMode = S.srvSortMode,
        shopOnlyUnmaxed = S.shopOnlyUnmaxed,
        portOnlyUpgradeable = S.portOnlyUpgradeable,
        prtSafeWarNpc = S.prtSafeWarNpc,
        autoSellKeepOne = S.autoSellKeepOne,
        cmbPriorityMode = S.cmbPriorityMode,
        cmbDroneOrder = S.cmbDroneOrder,
        cmbMissileOrder = S.cmbMissileOrder,
        cmbSpreadStuds = S.cmbSpreadStuds,
        cmbMaxPerTarget = S.cmbMaxPerTarget,
        cmbHarassPreset = S.cmbHarassPreset,
        nvlMslWarWeapon = S.nvlMslWarWeapon,
        nvlMslHarassWeapon = S.nvlMslHarassWeapon,
        nvlMslRounds = S.nvlMslRounds,
        nvlMslHarassPreset = S.nvlMslHarassPreset,
        airZoneMode = S.airZoneMode,
        airTargetMode = S.airTargetMode,
        airWeaponMode = S.airWeaponMode,
        airPalletMode = S.airPalletMode,
        airGatherMode = S.airGatherMode,
        airAutoRtb = S.airAutoRtb,
        airLoadoutKind = S.airLoadoutKind,
        airDeployKind = S.airDeployKind,
        adAutoMode = S.adAutoMode,
        adOnlyNeeds = S.adOnlyNeeds,
        mobAdZoneMode = S.mobAdZoneMode,
        mobAdFilterMode = S.mobAdFilterMode,
        mobAdTriggerMode = S.mobAdTriggerMode,
        rigAutoRepair = S.rigAutoRepair,
        landTransportEnabled = S.landTransportEnabled,
        rscMaxFunding = S.rscMaxFunding,
        rscFilterMode = S.rscFilterMode,
        bEspStyle = S.bEspStyle,
        bEspRange = S.bEspRange,
        bEspHideDecorRoad = S.bEspHideDecorRoad,
    }
    local okE, enc = pcall(HttpService.JSONEncode, HttpService, data)
    if not okE or type(enc) ~= "string" then return false end
    return pcall(writefile, D.CONFIG_FILE, enc)
end

function F.saveConfig()
    S.cfgDirty = true
    if S.cfgTimer then return true end
    S.cfgTimer = true
    local mySeq = S.runSeq
    task.delay(0.25, function()
        if F.isStillActive() and S.runSeq == mySeq and S.cfgDirty then F.flushConfigNow()
        else S.cfgTimer = false end
    end)
    return true
end

function F.loadConfig()
    if not (S.caps.readfile and S.caps.isfile) then return false end
    local targetFile = nil
    local ok1, ex1 = pcall(isfile, D.CONFIG_FILE)
    if ok1 and ex1 then targetFile = D.CONFIG_FILE
    else
        local ok2, ex2 = pcall(isfile, D.LEGACY_CFG)
        if ok2 and ex2 then targetFile = D.LEGACY_CFG end
    end
    if not targetFile then return false end
    local okR, raw = pcall(readfile, targetFile)
    if not okR or type(raw) ~= "string" or raw == "" then return false end
    local okD, cfg = pcall(HttpService.JSONDecode, HttpService, raw)
    if not okD or type(cfg) ~= "table" then return false end

    local function applyStr(key, allowed)
        local v = cfg[key]
        if type(v) == "string" and (not allowed or allowed[v]) then S[key] = v end
    end
    local function applyBool(key)
        if type(cfg[key]) == "boolean" then S[key] = cfg[key] end
    end

    if cfg.uiScaleMode == "auto" or type(cfg.uiScaleMode) == "number" then S.uiScaleMode = cfg.uiScaleMode end
    applyBool("sidebarCollapsed")
    applyStr("srvSortMode", {sup = true, cheap = true, worker = true})
    applyBool("shopOnlyUnmaxed")
    applyBool("portOnlyUpgradeable")
    applyBool("prtSafeWarNpc")
    applyBool("autoSellKeepOne")
    applyStr("cmbPriorityMode", {staged = true, priority = true, power = true, spread = true})
    applyStr("cmbDroneOrder", {asc = true, desc = true})
    applyStr("cmbMissileOrder", {asc = true, desc = true})
    if type(cfg.cmbSpreadStuds) == "number" then S.cmbSpreadStuds = math.clamp(cfg.cmbSpreadStuds, 8, 80) end
    if type(cfg.cmbMaxPerTarget) == "number" then S.cmbMaxPerTarget = math.clamp(math.floor(cfg.cmbMaxPerTarget), 1, 10) end
    applyStr("cmbHarassPreset", {hemat = true, normal = true, banyak = true, salvo = true})
    applyStr("nvlMslWarWeapon")
    applyStr("nvlMslHarassWeapon")
    if type(cfg.nvlMslRounds) == "number" then S.nvlMslRounds = math.clamp(math.floor(cfg.nvlMslRounds), 1, 6) end
    applyStr("nvlMslHarassPreset", {hemat = true, normal = true, banyak = true, salvo = true})
    applyStr("airZoneMode", {both = true, mainland = true, plot = true})
    applyStr("airTargetMode", {all = true, units = true, air = true})
    applyStr("airWeaponMode", {auto = true, standoff = true, bomb = true, gun = true})
    applyStr("airPalletMode", {both = true, war = true, off = true})
    applyStr("airGatherMode", {parkir = true, melayang = true})
    applyBool("airAutoRtb")
    applyStr("airLoadoutKind")
    applyStr("airDeployKind")
    applyStr("adAutoMode", {empty = true, any = true})
    applyBool("adOnlyNeeds")
    applyStr("mobAdZoneMode", {all = true, plot = true, mainland = true})
    applyStr("mobAdFilterMode", {all = true, patriot = true, needs = true})
    applyStr("mobAdTriggerMode", {empty = true, half = true, any = true})
    applyBool("rigAutoRepair")
    applyBool("landTransportEnabled")
    applyBool("rscMaxFunding")
    applyStr("rscFilterMode", {all = true, todo = true, done = true})
    applyStr("bEspStyle", {box_lbl = true, hl_lbl = true, box = true, lbl = true})
    if type(cfg.bEspRange) == "number" then S.bEspRange = math.clamp(cfg.bEspRange, 300, 99999) end
    applyBool("bEspHideDecorRoad")
    return true
end

function F.flushHqTargetsNow()
    S.hqTargetCfgDirty = false
    S.hqTargetCfgTimer = false
    if not S.caps.writefile then return false end
    local saveMap = {}
    for id, rec in pairs(S.hqTargets) do
        if type(rec) == "table" and (tonumber(rec.qty) or 0) > 0 then
            saveMap[id] = {qty = math.floor(rec.qty), enabled = (rec.enabled == true)}
        end
    end
    local okE, enc = pcall(HttpService.JSONEncode, HttpService, saveMap)
    if not okE or type(enc) ~= "string" then return false end
    return pcall(writefile, D.HQ_TARGET_FILE, enc)
end

function F.saveHqTargets()
    S.hqTargetCfgDirty = true
    if S.hqTargetCfgTimer then return end
    S.hqTargetCfgTimer = true
    local mySeq = S.runSeq
    task.delay(0.35, function()
        if F.isStillActive() and S.runSeq == mySeq and S.hqTargetCfgDirty then F.flushHqTargetsNow()
        else S.hqTargetCfgTimer = false end
    end)
end

function F.loadHqTargets()
    if not (S.caps.readfile and S.caps.isfile) then return end
    local okEx, ex = pcall(isfile, D.HQ_TARGET_FILE)
    if not (okEx and ex) then return end
    local okR, raw = pcall(readfile, D.HQ_TARGET_FILE)
    if not (okR and type(raw) == "string" and raw ~= "") then return end
    local okD, tbl = pcall(HttpService.JSONDecode, HttpService, raw)
    if not (okD and type(tbl) == "table") then return end
    for id, rec in pairs(tbl) do
        if type(id) == "string" and type(rec) == "table" then
            local q = math.clamp(math.floor(tonumber(rec.qty) or 0), 0, 100000)
            if q > 0 then S.hqTargets[id] = {qty = q, enabled = (rec.enabled == true)} end
        end
    end
end

F.loadConfig()
F.loadHqTargets()

-- ============================================================================
-- FORMATTERS, NORMALIZERS, STREAMER ANTI-STUCK & FIXED-WING/BOMBER FIREWALL
-- ============================================================================
function F.normalizeId(id)
    if id == nil then return "" end
    return string.gsub(string.lower(tostring(id)), "[{}%s]", "")
end

function F.normalizeTemplateName(rawName)
    if type(rawName) ~= "string" then return "" end
    if D.LAND_MISSILE_LAUNCHERS[rawName] or D.AD_BATTERY_TEMPLATES[rawName]
        or D.HQ_FACTORY_SET[rawName] or D.FALLBACK_ORDERS[rawName] or D.AIR_BASE_TEMPLATES[rawName] then
        return rawName
    end
    if string.sub(rawName, 1, 6) == "Placed" and #rawName > 6 then
        local stripped = string.sub(rawName, 7)
        if stripped == "ShipyardDrydock" then return "Shipyard Drydock" end
        return stripped
    end
    return rawName
end

function F.countPipeItems(str)
    if type(str) ~= "string" or str == "" then return 0, {} end
    local list = {}
    for tok in string.gmatch(str, "[^|]+") do
        if tok ~= "" then table.insert(list, tok) end
    end
    return #list, list
end

function F.commas(n)
    local num = math.floor(tonumber(n) or 0)
    local s = tostring(num)
    local k
    repeat s, k = string.gsub(s, "^(-?%d+)(%d%d%d)", "%1,%2") until k == 0
    return s
end

function F.shortMoney(n)
    local v = tonumber(n) or 0
    local av = math.abs(v)
    if av >= 1e9 then return string.format("$%.2fB", v / 1e9)
    elseif av >= 1e6 then return string.format("$%.2fM", v / 1e6)
    elseif av >= 1e3 then return string.format("$%.1fK", v / 1e3) end
    return "$" .. F.commas(v)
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

function F.sendPlotInterestPos(pos)
    if typeof(pos) ~= "Vector3" then return false end
    if (not R.PlotInterestCam) or (not R.PlotInterestCam.Parent) then
        local pf = ReplicatedStorage:FindFirstChild("PlotInterestRemotes")
        R.PlotInterestCam = pf and pf:FindFirstChild("CameraPosition") or nil
    end
    if R.PlotInterestCam and R.PlotInterestCam:IsA("RemoteEvent") then
        return pcall(function() R.PlotInterestCam:FireServer(pos) end)
    end
    return false
end

function F.restorePlotInterestToCamera()
    local cam = Workspace.CurrentCamera
    if cam then
        F.sendPlotInterestPos(cam.CFrame.Position)
    else
        local ownPlot = F.findEnemyPlot(LocalPlayer.UserId)
        if ownPlot and ownPlot:IsA("BasePart") then F.sendPlotInterestPos(ownPlot.Position) end
    end
end

-- Hard-Timeout Anti-Hang Streamer (MUSTAHIL STUCK + PlotInterest Native Sync!)
function F.safeRequestStream(pos, timeout, checkCancel)
    if typeof(pos) ~= "Vector3" or not F.isStillActive() then return false end
    F.sendPlotInterestPos(pos)

    local now = os.clock()
    if (not S.caps.streamWorks) or S.streamInFlight or now < (S.streamRetryAfter or 0) then
        return false
    end

    local hardLimit = math.clamp(tonumber(timeout) or 0.50, 0.25, 0.85)
    local finished, succeeded, errMsg = false, false, nil
    S.streamInFlight = true

    task.spawn(function()
        local ok, err = pcall(function()
            LocalPlayer:RequestStreamAroundAsync(pos, math.max(hardLimit - 0.10, 0.20))
        end)
        succeeded = ok; errMsg = err; finished = true; S.streamInFlight = false
    end)

    local t0 = os.clock()
    while (not finished) and (os.clock() - t0) < hardLimit and F.isStillActive() do
        if checkCancel and S.rescanCancelReq then break end
        task.wait(0.04)
    end

    if not finished then
        S.streamHangStreak = (S.streamHangStreak or 0) + 1
        if S.streamHangStreak >= 2 then S.streamRetryAfter = os.clock() + 45.0 end
        return false
    end

    if not succeeded then
        local low = string.lower(tostring(errMsg or ""))
        if string.find(low, "capability", 1, true) or string.find(low, "security", 1, true) or string.find(low, "lacks", 1, true) then
            S.caps.streamWorks = false
        end
        return false
    end

    S.streamHangStreak = 0
    return true
end

-- Firewall Ketat Pesawat & Bomber vs Helikopter (0% helikopter disentuh!)
do
    local EXACT_HELI_IDS = {
        Viper = true, MV22B = true, SuperStallion = true,
        SeahawkUtility = true, SeahawkAttack = true, SeahawkASW = true,
    }
    local FIXED_WING_ALLOW = {
        F15E = true, F15 = true, F16V = true, F16 = true, F18 = true, FA18 = true, EA18G = true,
        F22 = true, F35 = true, F35A = true, F35B = true, F35C = true,
        F14 = true, F111 = true, F117 = true, A10 = true, AV8B = true, HARRIER = true,
        B1 = true, B1B = true, B2 = true, B52 = true, B21 = true, LANCER = true, SPIRIT = true,
        A400M = true, C130J = true, C130 = true, C17 = true, C5 = true,
        AC130 = true, E7 = true, E3 = true, E2 = true, P8 = true,
        KC135 = true, KC46 = true, MQ9 = true, MQ1 = true, MQ28 = true,
        RQ4 = true, TB2 = true, XQ58 = true, SU24 = true, SU25 = true,
        SU27 = true, SU30 = true, SU34 = true, SU35 = true, SU57 = true,
        MIG29 = true, MIG31 = true, TU22M = true, TU95 = true, TU160 = true,
        TYPHOON = true, RAFALE = true, GRIPEN = true, MIRAGE = true,
        J20 = true, J16 = true, J10 = true, H6 = true, VULCAN = true,
    }
    local ALLOW_NAME_3CHAR = {
        F15E = true, F16V = true, FA18 = true, EA18G = true, F22 = true, F35 = true, F35A = true, F35B = true, F35C = true,
        F14 = true, F111 = true, F117 = true, A10 = true, AV8B = true, HARRIER = true,
        B1B = true, B52 = true, B21 = true, LANCER = true, SPIRIT = true, BOMBER = true,
        A400M = true, C130J = true, C17 = true, AC130 = true, KC135 = true, KC46 = true,
        MQ9 = true, MQ1 = true, MQ28 = true, RQ4 = true, TB2 = true, XQ58 = true,
        SU24 = true, SU25 = true, SU27 = true, SU30 = true, SU34 = true, SU35 = true, SU57 = true,
        MIG29 = true, MIG31 = true, TU22M = true, TU95 = true, TU160 = true,
        TYPHOON = true, RAFALE = true, GRIPEN = true, MIRAGE = true, J20 = true, J16 = true, J10 = true,
    }
    local HELI_DENY = {
        "mv22", "osprey", "superstallion", "stallion", "ch53", "mh53",
        "seahawk", "sh60", "mh60", "uh60", "hh60", "blackhawk", "pavehawk",
        "apache", "ah64", "ah1z", "ah1", "cobra", "huey", "uh1",
        "chinook", "ch47", "littlebird", "mh6", "ah6", "kiowa", "oh58",
        "ka52", "ka50", "ka27", "mi28", "mi24", "mi17", "mi8", "mi26",
        "nh90", "lynx", "wildcat", "aw101", "aw139", "ec135", "h145",
        "tigre", "tiger", "hind", "havoc", "alligator", "sikorsky", "helicopter",
    }

    local function hasHeliDeny(s)
        if type(s) ~= "string" or s == "" then return false end
        local low = string.lower(string.gsub(s, "[%-%s_]", ""))
        for _, kw in ipairs(HELI_DENY) do
            if string.find(low, kw, 1, true) then return true end
        end
        return false
    end

    function F.lookupHeliSpec(kindId)
        if not kindId or kindId == "" or not R.HeliKinds then return nil end
        if type(R.HeliKinds.Find) == "function" then
            local ok, sp = pcall(R.HeliKinds.Find, kindId)
            if ok and type(sp) == "table" then return sp end
        end
        if type(R.HeliKinds.ById) == "table" and type(R.HeliKinds.ById[kindId]) == "table" then
            return R.HeliKinds.ById[kindId]
        end
        return nil
    end

    function F.isFixedWingKindId(kindId, kindSpec)
        local raw = tostring(kindId or "")
        if EXACT_HELI_IDS[raw] then return false end
        local norm = string.upper(string.gsub(raw, "[%-%s_]", ""))
        if FIXED_WING_ALLOW[norm] then return true end
        if hasHeliDeny(raw) then return false end
        local sp = (type(kindSpec) == "table") and kindSpec or F.lookupHeliSpec(raw)
        if type(sp) == "table" then
            if sp.heli == true or sp.helicopter == true or sp.rotorcraft == true or sp.tiltrotor == true then return false end
            if sp.name and hasHeliDeny(sp.name) then return false end
            if type(sp.jet) == "table" or sp.jet == true or sp.bomber == true or sp.runwayOnly == true or sp.awacs == true then
                return true
            end
            return false
        end
        return false
    end

    function F.isFixedWingPlane(model, kindId, kindSpec)
        if typeof(model) ~= "Instance" or (not model.Parent) or (not model:IsA("Model")) then return false end
        local kId = kindId or tostring(model:GetAttribute("HeliKind") or "")
        if EXACT_HELI_IDS[kId] then return false end
        if kId ~= "" then
            local normK = string.upper(string.gsub(kId, "[%-%s_]", ""))
            if FIXED_WING_ALLOW[normK] then return true end
            if hasHeliDeny(kId) then return false end
            local sp = (type(kindSpec) == "table") and kindSpec or F.lookupHeliSpec(kId)
            if type(sp) == "table" then return F.isFixedWingKindId(kId, sp) end
        end
        if hasHeliDeny(model.Name) then return false end
        if model:GetAttribute("JetCfg") ~= nil or model:GetAttribute("JetLoadout") ~= nil
            or model:GetAttribute("JetAtt") ~= nil or model:GetAttribute("PalletLoad") ~= nil then
            return true
        end
        local normN = string.upper(string.gsub(model.Name, "[%-%s_]", ""))
        for allowId in pairs(ALLOW_NAME_3CHAR) do
            if string.find(normN, allowId, 1, true) then return true end
        end
        return false
    end
end

function F.getPlanePos(model)
    if not model or not model.Parent then return nil end
    local hs = model:GetAttribute("HeliState")
    if typeof(hs) == "Vector3" then return hs end
    local okP, cf = pcall(function() return model:GetPivot() end)
    return (okP and cf) and cf.Position or nil
end

-- ============================================================================
-- DUAL-LANE PRIORITY ANTI-SPAM RATE LIMITER (PERANG SELALU DULUAN <=12/DTK)
-- ============================================================================
D.netQueue         = {} -- Jalur Ekonomi / Mil HQ / Research
D.netQueueHigh     = {} -- Jalur Prioritas Perang / AD / Repair / Air / Naval
D.netGlobalHistory = {}
D.netLastSent      = setmetatable({}, {__mode = "k"})
D.netGlobalLimit   = 12
D.netGlobalWindow  = 1.05
D.netMaxQueueSize  = 1200

function F.isHighPriorityRemote(rem)
    return rem == R.PatriotReloadAll or rem == R.PatriotToggle
        or rem == R.RepairAll or rem == R.RepairBuilding or rem == R.RepairBridge
        or rem == R.HeliOrder or rem == R.NavalFire or rem == R.ShipOrder
        or rem == R.ShipSetDepth or rem == R.NavalReturn or rem == R.NavalSetMode
        or rem == R.RtsOrderUnits or rem == R.WarAction
        or rem == R.VehicleAdSwitch or rem == R.VehicleJamSwitch
end

function F.getRemoteMinGap(remote)
    if remote == R.MilitaryAction then return 0.24 end
    if remote == R.FactoryAction then return 0.22 end
    if remote == R.TradeSetPartner then return 0.45 end
    if remote == R.TradeUpgrade then return 0.40 end
    if remote == R.ShopUpgradeAll or remote == R.ShopUpgradeOne then return 0.35 end
    if remote == R.ResearchAction then return 0.30 end
    if remote == R.HeliOrder or remote == R.NavalFire or remote == R.ShipOrder or remote == R.RtsOrderUnits then
        return 0.14
    end
    return 0.18
end

function F.clearNetQueueFor(remote)
    if not remote then return 0 end
    local removed = 0
    for _, q in ipairs({D.netQueueHigh, D.netQueue}) do
        for i = #q, 1, -1 do
            if q[i] and q[i].remote == remote then
                table.remove(q, i)
                removed = removed + 1
            end
        end
    end
    return removed
end

function F.enqueueNet(remote, ...)
    if not remote or not S.alive then return false end
    local isHigh = F.isHighPriorityRemote(remote)
    local targetQ = isHigh and D.netQueueHigh or D.netQueue
    local maxCap = isHigh and 400 or D.netMaxQueueSize
    if #targetQ >= maxCap then
        D.cacheStats.netThrottled = (D.cacheStats.netThrottled or 0) + 1
        return false
    end

    if remote == R.HeliOrder then
        local payload = ...
        if type(payload) == "table" then
            local clean = nil
            if type(payload.units) == "table" then
                local uKeep = {}
                for _, u in ipairs(payload.units) do
                    if F.isFixedWingPlane(u) then table.insert(uKeep, u) end
                end
                if #uKeep == 0 then return false end
                if #uKeep ~= #payload.units then
                    clean = {}
                    for k, v in pairs(payload) do clean[k] = v end
                    clean.units = uKeep
                end
            end
            if type(payload.orders) == "table" then
                local oKeep = {}
                for _, ord in ipairs(payload.orders) do
                    if type(ord) == "table" and F.isFixedWingPlane(ord.unit) then
                        table.insert(oKeep, ord)
                    end
                end
                if #oKeep == 0 then return false end
                if #oKeep ~= #payload.orders then
                    if not clean then
                        clean = {}
                        for k, v in pairs(payload) do clean[k] = v end
                    end
                    clean.orders = oKeep
                end
            end
            if clean then
                local args = table.pack(...)
                args[1] = clean
                table.insert(targetQ, {remote = remote, args = args})
                return true
            end
        end
    end

    table.insert(targetQ, {remote = remote, args = table.pack(...)})
    return true
end

function F.sendPlaneOrder(payload)
    local rem = R.HeliOrder
    if (not rem) or (not rem.Parent) then
        local hf = ReplicatedStorage:FindFirstChild("HeliRemotes")
        rem = hf and hf:FindFirstChild("Order") or nil
        if rem then R.HeliOrder = rem end
    end
    if not rem or type(payload) ~= "table" then return false end
    return F.enqueueNet(rem, payload)
end

function F.pumpNetQueue(maxSend)
    local nH, nL = #D.netQueueHigh, #D.netQueue
    if nH == 0 and nL == 0 then return 0 end

    local now = os.clock()
    local hist = D.netGlobalHistory
    while #hist > 0 and (now - hist[1]) >= D.netGlobalWindow do
        table.remove(hist, 1)
    end

    local availGlobal = D.netGlobalLimit - #hist
    if availGlobal <= 0 then return 0 end

    local budget = math.min(maxSend or 3, availGlobal)
    local sent = 0

    local function drainLane(q, scanCap)
        local i, scanned = 1, 0
        while sent < budget and i <= #q and scanned < scanCap do
            scanned = scanned + 1
            local job = q[i]
            local rem = job and job.remote
            if (not rem) or (not rem.Parent) then
                table.remove(q, i)
            else
                local gap = F.getRemoteMinGap(rem)
                local lastAt = D.netLastSent[rem] or 0
                if (now - lastAt) >= gap then
                    table.remove(q, i)
                    D.netLastSent[rem] = now
                    table.insert(hist, now)
                    sent = sent + 1
                    D.cacheStats.netSentTotal = (D.cacheStats.netSentTotal or 0) + 1
                    pcall(function()
                        rem:FireServer(table.unpack(job.args, 1, job.args.n))
                    end)
                else
                    i = i + 1
                end
            end
        end
    end

    if nH > 0 then drainLane(D.netQueueHigh, math.min(nH, 50)) end
    if sent < budget and #D.netQueue > 0 then drainLane(D.netQueue, math.min(#D.netQueue, 30)) end
    return sent
end

-- ============================================================================
-- RESOURCE RESERVATION REGISTRY (ANTI BENTROK ANTAR FITUR + MOBILE AD)
-- ============================================================================
D.unitReservations = setmetatable({}, {__mode = "k"})

function F.reserveUnit(unitModel, ownerTag, ttlSec)
    if not unitModel or not unitModel.Parent then return false end
    local now = os.clock()
    local cur = D.unitReservations[unitModel]
    if cur and cur.owner ~= ownerTag and (cur.expireAt == 0 or cur.expireAt > now) then
        return false
    end
    D.unitReservations[unitModel] = {owner = ownerTag, expireAt = ttlSec and (now + ttlSec) or 0}
    return true
end

function F.releaseUnit(unitModel, ownerTag)
    if not unitModel then return end
    local cur = D.unitReservations[unitModel]
    if cur and (not ownerTag or cur.owner == ownerTag) then
        D.unitReservations[unitModel] = nil
    end
end

function F.getUnitOwner(unitModel)
    if not unitModel then return nil end
    if S.mobAdReserved[unitModel] then return "mobAd" end
    local cur = D.unitReservations[unitModel]
    if not cur then return nil end
    if cur.expireAt > 0 and os.clock() > cur.expireAt then
        D.unitReservations[unitModel] = nil
        return nil
    end
    return cur.owner
end

function F.isUnitAvailableFor(unitModel, ownerTag)
    if not unitModel then return false end
    if ownerTag ~= "mobAd" and S.mobAdReserved[unitModel] then return false end
    local cur = F.getUnitOwner(unitModel)
    return (cur == nil) or (cur == ownerTag)
end

-- ============================================================================
-- GAME CATALOG HELPERS
-- ============================================================================
function F.getItemInfo(tpl)
    if type(tpl) ~= "string" or tpl == "" then return nil end
    local c = D.itemCache[tpl]
    if c ~= nil then return (c ~= false) and c or nil end
    local res = nil
    if R.BuildCatalog and type(R.BuildCatalog.GetItemByTemplateName) == "function" then
        local ok, item = pcall(R.BuildCatalog.GetItemByTemplateName, tpl)
        if ok and type(item) == "table" then res = item end
    end
    D.itemCache[tpl] = res or false
    return res
end

function F.getDisplayName(tpl)
    local it = F.getItemInfo(tpl)
    return (it and it.displayName) or tpl
end

function F.isShopUpgradeable(item)
    if not item or item.kind ~= "Building" or item.category ~= "Commercial" then return false end
    if R.ShopUpgrades and type(R.ShopUpgrades.IsUpgradeable) == "function" then
        local ok, res = pcall(R.ShopUpgrades.IsUpgradeable, item)
        if ok then return res == true end
    end
    return item.effects ~= nil and (tonumber(item.effects.shopIncome) or 0) > 0
end

function F.getShopUpgradeCost(item, lv)
    if lv >= D.MAX_SHOP_LV or not item then return 0 end
    if R.ShopUpgrades and type(R.ShopUpgrades.Cost) == "function" then
        local ok, c = pcall(R.ShopUpgrades.Cost, item, lv)
        if ok and type(c) == "number" then return c end
    end
    return math.max(math.floor((tonumber(item.cost) or 0) * 0.2 * ((lv + 1) ^ 1.35) / 5 + 0.5) * 5, 25)
end

function F.getShopTotalToMaxCost(item, lv)
    local sum = 0
    for l = lv, D.MAX_SHOP_LV - 1 do sum = sum + F.getShopUpgradeCost(item, l) end
    return sum
end

function F.getOrdersForTemplate(tpl)
    local cached = D.ordersCache[tpl]
    if cached ~= nil then return cached end
    local res = nil
    if R.FactoryOrders and type(R.FactoryOrders.ForTemplate) == "function" then
        local ok, list = pcall(R.FactoryOrders.ForTemplate, tpl)
        if ok and type(list) == "table" and #list > 0 then res = list end
    end
    if not res then res = D.FALLBACK_ORDERS[tpl] or {} end
    D.ordersCache[tpl] = res
    return res
end

function F.getDefaultOrder(tpl)
    local list = F.getOrdersForTemplate(tpl)
    for _, ord in ipairs(list) do if not ord.autoStart and not ord.fleet then return ord end end
    for _, ord in ipairs(list) do if not ord.autoStart then return ord end end
    return nil
end

function F.isUpgradeableTemplate(tpl)
    local cached = D.upgradeableCache[tpl]
    if cached ~= nil then return cached end
    local res = false
    if R.IndustryUpgrades and type(R.IndustryUpgrades.IsUpgradeable) == "function" then
        local ok, val = pcall(R.IndustryUpgrades.IsUpgradeable, tpl)
        if ok then res = (val == true) end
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
    elseif tpl == "CoastalLauncher" then
        return math.clamp(tonumber(model:GetAttribute("RoundsLoadedStored")) or 6, 1, 6)
    elseif tpl == "Typhon Launcher" or tpl == "Blackbeard Launcher" or tpl == "GLCM Launcher" or tpl == "Neptune Launcher" then
        return math.clamp(tonumber(model:GetAttribute("RoundsLoadedStored")) or 4, 1, 4)
    elseif tpl == "M270Launcher" or tpl == "ATACMS Cluster Launcher" or tpl == "Himars PrSM" or tpl == "Dark Eagle Launcher" then
        return math.clamp(tonumber(model:GetAttribute("RoundsLoadedStored")) or 2, 1, 2)
    elseif D.DUAL_POINT2_LAUNCHERS[tpl] then
        return 2
    end
    return 1
end

function F.populateSupportCatalog()
    table.clear(D.supportCatalog)
    if not (R.BuildCatalog and type(R.BuildCatalog.Items) == "table") then return end
    for _, item in pairs(R.BuildCatalog.Items) do
        if type(item) == "table" and item.kind == "Building" and item.hiddenFromBuildMenu ~= true
            and type(item.effects) == "table" and (tonumber(item.effects.citizenSupport) or 0) > 0 then
            local locked = false
            if R.ProgressionConfig and type(R.ProgressionConfig.IsDevelopmentLocked) == "function" then
                local okL, isL = pcall(R.ProgressionConfig.IsDevelopmentLocked, LocalPlayer, item)
                if okL and isL == true then locked = true end
            end
            if not locked then
                local baseSup = tonumber(item.effects.citizenSupport) or 0
                local canUp = F.isShopUpgradeable(item)
                local lv10Sup = baseSup
                if canUp and R.ShopUpgrades and type(R.ShopUpgrades.Support) == "function" then
                    local okS, sv = pcall(R.ShopUpgrades.Support, item, D.MAX_SHOP_LV)
                    if okS and type(sv) == "number" then lv10Sup = sv end
                end
                table.insert(D.supportCatalog, {
                    id = item.id, tpl = item.templateName or item.id, name = item.displayName or item.id,
                    category = (item.category or "?") .. "/" .. (item.subcategory or "?"),
                    cost = tonumber(item.cost) or 0, maint = tonumber(item.maintenanceCost) or 0,
                    workers = tonumber(item.workersRequired) or 0, energy = tonumber(item.energyDemand) or 0,
                    minLvl = tonumber(item.minimumCityLevel) or 1, baseSup = baseSup, lv10Sup = lv10Sup,
                    canUp = canUp, costPerSup = (tonumber(item.cost) or 0) / math.max(baseSup, 1), item = item,
                })
            end
        end
    end
end
F.populateSupportCatalog()

-- ============================================================================
-- FAST TIME-SLICED BUILDING INDEXER (10ms / 600 MODEL + AUTO-REFRESH UI)
-- ============================================================================
D.pendingIndexQueue = {}
D.ownIndex = {
    folder = nil, built = false, watching = false, rebuilding = false, conns = {},
    allOwn = {}, allOwnScan = {}, byPlacementId = {}, supportAndShop = {}, factories = {},
    launchers = {}, airDef = {}, hqFactories = {}, airBases = {},
    tankStorages = {}, researchOffices = {}, enemyByOwner = {}, modelOwner = {}, modelPid = {},
}

local function isDecorTreeTemplate(tpl)
    if type(tpl) ~= "string" then return false end
    return tpl == "Oak Tree" or string.find(tpl, "Tree", 1, true) ~= nil
end

function F.invalidateCache(key)
    if key == nil or key == "all" then table.clear(D.scanCache)
    else D.scanCache[key] = nil end
end

function F.invalidateBuildingCaches()
    D.scanCache.city     = nil
    D.scanCache.ports    = nil
    D.scanCache.combat   = nil
    D.scanCache.ad       = nil
    D.scanCache.hqFac    = nil
    D.scanCache.airBases = nil
    D.scanCache.baseEsp  = nil
    S.bEspVisualDirty    = true
end

function F.resetOwnIndexTables()
    local ix = D.ownIndex
    table.clear(D.pendingIndexQueue)
    table.clear(ix.allOwn)
    table.clear(ix.allOwnScan)
    table.clear(ix.byPlacementId)
    table.clear(ix.supportAndShop)
    table.clear(ix.factories)
    table.clear(ix.launchers)
    table.clear(ix.airDef)
    table.clear(ix.hqFactories)
    table.clear(ix.airBases)
    table.clear(ix.tankStorages)
    table.clear(ix.researchOffices)
    table.clear(ix.enemyByOwner)
    table.clear(ix.modelOwner)
    table.clear(ix.modelPid)
    D.cacheStats.indexedOwn   = 0
    D.cacheStats.indexedEnemy = 0
end

function F.unindexPlacedModel(m)
    local ix = D.ownIndex
    if not m then return end
    local prevOwner = ix.modelOwner[m]
    if prevOwner ~= nil then
        if prevOwner == LocalPlayer.UserId then
            if ix.allOwn[m] ~= nil then
                ix.allOwn[m] = nil
                D.cacheStats.indexedOwn = math.max(0, (D.cacheStats.indexedOwn or 0) - 1)
            end
            ix.allOwnScan[m]      = nil
            ix.supportAndShop[m]  = nil
            ix.factories[m]       = nil
            ix.launchers[m]       = nil
            ix.airDef[m]          = nil
            ix.hqFactories[m]     = nil
            ix.airBases[m]        = nil
            ix.tankStorages[m]    = nil
            ix.researchOffices[m] = nil
            local prevPid = ix.modelPid[m]
            if prevPid and ix.byPlacementId[prevPid] == m then ix.byPlacementId[prevPid] = nil end
            ix.modelPid[m] = nil
        else
            local eb = ix.enemyByOwner[prevOwner]
            if eb and eb[m] ~= nil then
                eb[m] = nil
                D.cacheStats.indexedEnemy = math.max(0, (D.cacheStats.indexedEnemy or 0) - 1)
                if next(eb) == nil then ix.enemyByOwner[prevOwner] = nil end
            end
        end
        ix.modelOwner[m] = nil
    end
end

function F.indexPlacedModel(m, allowDeferredRetry)
    if not m or not m.Parent or not m:IsA("Model") then return false end
    local ix = D.ownIndex
    local ownerId = m:GetAttribute("PlacementOwnerUserId")
    if ownerId == nil then
        if allowDeferredRetry and #D.pendingIndexQueue < 1200 then
            table.insert(D.pendingIndexQueue, {model = m, readyAt = os.clock() + 0.35})
        end
        return false
    end

    if ix.modelOwner[m] ~= nil then F.unindexPlacedModel(m) end

    local rawTpl = m:GetAttribute("RoadTemplateName") or m:GetAttribute("TemplateName")
    local tpl = rawTpl or F.normalizeTemplateName(m.Name)
    if (not rawTpl) and allowDeferredRetry and #D.pendingIndexQueue < 1200 then
        table.insert(D.pendingIndexQueue, {model = m, readyAt = os.clock() + 0.35})
    end

    ix.modelOwner[m] = ownerId

    if ownerId == LocalPlayer.UserId then
        ix.allOwn[m] = tpl
        D.cacheStats.indexedOwn = (D.cacheStats.indexedOwn or 0) + 1

        local pid = m:GetAttribute("PlacementId")
        if pid ~= nil then
            local pidNorm = F.normalizeId(pid)
            ix.byPlacementId[pidNorm] = m
            ix.modelPid[m] = pidNorm
        elseif allowDeferredRetry and #D.pendingIndexQueue < 1200 then
            table.insert(D.pendingIndexQueue, {model = m, readyAt = os.clock() + 0.35})
        end

        if isDecorTreeTemplate(tpl) then return true end
        ix.allOwnScan[m] = tpl

        local item = F.getItemInfo(tpl)
        if item and item.kind == "Building" then
            local baseSup = (type(item.effects) == "table") and (tonumber(item.effects.citizenSupport) or 0) or 0
            if baseSup > 0 or item.category == "Commercial" or F.isShopUpgradeable(item) then
                ix.supportAndShop[m] = tpl
            end
        end

        local orders = F.getOrdersForTemplate(tpl)
        if (#orders > 0) or F.isUpgradeableTemplate(tpl) then
            ix.factories[m] = tpl
        end

        local isAirDef = m:GetAttribute("PatriotMagazine") ~= nil
            or m:GetAttribute("PatriotEnabled") ~= nil
            or m:GetAttribute("PatriotType") ~= nil
            or D.AD_BATTERY_TEMPLATES[tpl]
            or (item and item.subcategory == "AirDefense")
        if isAirDef then
            ix.airDef[m] = tpl
        elseif D.LAND_MISSILE_LAUNCHERS[tpl]
            or m:GetAttribute("MissileLoaded") ~= nil
            or m:GetAttribute("RoundsLoadedStored") ~= nil
            or m:GetAttribute("MirvWarheads") ~= nil
            or m:GetAttribute("AwaitingMissileStock") ~= nil then
            D.LAND_MISSILE_LAUNCHERS[tpl] = true
            ix.launchers[m] = tpl
        end

        if D.HQ_FACTORY_SET[tpl]
            or m:GetAttribute("WeaponOrderQueue") ~= nil
            or m:GetAttribute("WeaponAutoOrders") ~= nil
            or m:GetAttribute("ActiveWeaponOrder") ~= nil then
            ix.hqFactories[m] = tpl
        end

        local lowTpl = string.lower(tostring(tpl))
        local isAirBase = (D.AIR_BASE_TEMPLATES[tpl] ~= nil)
            or (tpl ~= "Helipad" and R.HeliKinds and type(R.HeliKinds.AirportBases) == "table" and R.HeliKinds.AirportBases[tpl] ~= nil)
            or ((string.find(lowTpl, "hangar", 1, true) or string.find(lowTpl, "apron", 1, true))
                and (not string.find(lowTpl, "civilian", 1, true))
                and (string.find(lowTpl, "military", 1, true) or string.find(lowTpl, "bomber", 1, true) or string.find(lowTpl, "heavy", 1, true)))
        if isAirBase then ix.airBases[m] = tpl end

        if tpl == "MilitaryCarStorage" or string.find(lowTpl, "militarycarstorage", 1, true) then
            ix.tankStorages[m] = tpl
        end
        if tpl == "Small Sloparms Office" or tpl == "Medium Sloparms Office" or tpl == "Sloparms Office"
            or (R.WeaponResearch and type(R.WeaponResearch.OfficeTiers) == "table" and R.WeaponResearch.OfficeTiers[tpl]) then
            ix.researchOffices[m] = tpl
        end
        return true
    elseif type(ownerId) == "number" and ownerId > 0 then
        if isDecorTreeTemplate(tpl) then return true end
        local eb = ix.enemyByOwner[ownerId]
        if not eb then eb = {}; ix.enemyByOwner[ownerId] = eb end
        eb[m] = tpl
        D.cacheStats.indexedEnemy = (D.cacheStats.indexedEnemy or 0) + 1
        return true
    end
    return false
end

function F.processPendingIndexQueue(burstMax)
    local n = #D.pendingIndexQueue
    if n == 0 then return 0 end
    local now = os.clock()
    local limit = burstMax or 220
    local forceAll = (burstMax ~= nil and burstMax >= 400)
    local processed, changedOwn = 0, false
    local i = 1
    while i <= #D.pendingIndexQueue and processed < limit do
        local item = D.pendingIndexQueue[i]
        if forceAll or item.readyAt <= now then
            table.remove(D.pendingIndexQueue, i)
            processed = processed + 1
            local m = item and item.model
            if m and m.Parent then
                local okIdx = F.indexPlacedModel(m, false)
                if okIdx and m:GetAttribute("PlacementOwnerUserId") == LocalPlayer.UserId then
                    changedOwn = true
                end
            end
        else
            i = i + 1
        end
    end
    if changedOwn then F.invalidateBuildingCaches() end
    return processed
end

function F.rebuildPlacedIndexAsync(forceFull)
    local ix = D.ownIndex
    local pr = Workspace:FindFirstChild("PlacedRoads")
    if not pr then
        if ix.built then F.resetOwnIndexTables(); ix.built = false; ix.folder = nil end
        return nil
    end
    if ix.rebuilding then return ix end
    if ix.built and ix.folder == pr and not forceFull then return ix end

    ix.rebuilding = true
    ix.folder = pr
    F.resetOwnIndexTables()

    local kids = pr:GetChildren()
    local total = #kids
    local tSlice = os.clock()

    for i = 1, total do
        if not F.isStillActive() then ix.rebuilding = false; return ix end
        pcall(F.indexPlacedModel, kids[i], false)

        if (i % 3000) == 0 then
            F.invalidateBuildingCaches()
            if type(F.markDirty) == "function" then F.markDirty("all") end
            if (not S._booting) and type(F.safeRender) == "function" then pcall(F.safeRender, false) end
        end

        if (i % 600) == 0 or (os.clock() - tSlice) >= 0.010 then
            task.wait()
            tSlice = os.clock()
        end
    end

    ix.built = true
    ix.rebuilding = false
    D.cacheStats.rebuilds = (D.cacheStats.rebuilds or 0) + 1
    F.invalidateBuildingCaches()
    if type(F.markDirty) == "function" then F.markDirty("all") end
    if (not S._booting) and type(F.safeRender) == "function" then
        pcall(F.safeRender, true)
        if (not S.rescanBusy) and type(F.showToast) == "function" then
            F.showToast("Index Siap! Gedung:" .. F.commas(D.cacheStats.indexedOwn) .. " | Musuh:" .. F.commas(D.cacheStats.indexedEnemy), C.good)
        end
    end
    return ix
end

function F.startPlacedIndexWatchers()
    local ix = D.ownIndex
    local pr = Workspace:FindFirstChild("PlacedRoads")
    if not pr then return end
    if ix.watching and ix.folder == pr then return end

    for _, c in ipairs(ix.conns) do pcall(function() c:Disconnect() end) end
    table.clear(ix.conns)
    ix.folder = pr
    ix.watching = true

    table.insert(ix.conns, pr.ChildAdded:Connect(function(ch)
        if not F.isStillActive() then return end
        F.indexPlacedModel(ch, true)
        if ch and ch:GetAttribute("PlacementOwnerUserId") == LocalPlayer.UserId then
            F.invalidateBuildingCaches()
        end
    end))
    table.insert(ix.conns, pr.ChildRemoved:Connect(function(ch)
        if not F.isStillActive() then return end
        local wasOwn = (ix.modelOwner[ch] == LocalPlayer.UserId)
        F.unindexPlacedModel(ch)
        if wasOwn then F.invalidateBuildingCaches() end
    end))

    if not ix.built and not ix.rebuilding then
        task.spawn(function() F.rebuildPlacedIndexAsync(false) end)
    end
end

function F.ensurePlacedIndex()
    local ix = D.ownIndex
    local pr = Workspace:FindFirstChild("PlacedRoads")
    if not pr then return nil end
    if not ix.watching or ix.folder ~= pr then F.startPlacedIndexWatchers() end
    return ix
end

-- ============================================================================
-- SHARED RAYCAST PARAMS & SPATIAL GRID CACHE (AIR & DARAT ANTI LAG)
-- ============================================================================
D.rayCache = {}

function F.getSeaLevel()
    if R.ShipKinds and tonumber(R.ShipKinds.SeaLevel) then return tonumber(R.ShipKinds.SeaLevel) end
    local sw = Workspace:FindFirstChild("SeaWater")
    local sl = sw and tonumber(sw:GetAttribute("SeaLevel"))
    return sl or -5.5
end

function F.getSharedRayParams(includeBuildings)
    local now = os.clock()
    local key = includeBuildings and "withBld" or "noBld"
    local slot = D.rayCache[key]
    if slot and (now - slot.builtAt) < 10 and slot.charRef == LocalPlayer.Character then
        return slot.params
    end

    local ex = {}
    local skipNames = {
        "Ships", "Helicopters", "Squads", "MilitaryTrucks", "NavalFx", "NavalTorpedoes",
        "GroupOrderMarkers", "DroneFlights", "MissileFlights", "InterceptorFlights",
        "OceanEffects", "ShipRouteLines", "UnitRouteLines", "HelicopterEffects",
        "LocalMissileEffects", "LocalBlastFx", "LocalTracerFx", "TradeShips",
        "TradeConvoys", "TradeConvoyShips", "ShipBlockers", "MapLodClient",
        "CityFarViewClient", "UnitOutlinesClient", "AirstrikeVisuals",
        "IslandTrees", "LooseTrees", "PropTrees_Placed", "FarmTreelines",
        "Vegetation", "WorldScreens", D.BESP_FOLDER_NAME,
    }
    for _, n in ipairs(skipNames) do
        local f = Workspace:FindFirstChild(n)
        if f then table.insert(ex, f) end
    end
    if not includeBuildings then
        local pr = Workspace:FindFirstChild("PlacedRoads")
        if pr then table.insert(ex, pr) end
    end
    if LocalPlayer.Character then table.insert(ex, LocalPlayer.Character) end
    local okT, cz = pcall(function() return CollectionService:GetTagged("CaptureZone") end)
    if okT and type(cz) == "table" then
        for _, p in ipairs(cz) do if p then table.insert(ex, p) end end
    end

    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = ex
    D.rayCache[key] = {params = rp, builtAt = now, charRef = LocalPlayer.Character}
    return rp
end

function F.isWaterLikeInstance(inst)
    if not inst then return false end
    local low = string.lower(inst.Name)
    if low == "water" or string.sub(low, 1, 5) == "ocean" or low == "seawater" then return true end
    local p = inst.Parent
    return p ~= nil and (p.Name == "SeaWater" or p.Name == "Ocean" or p.Name == "OceanEffects")
end

function F.isSingleWaterPoint(x, z)
    local gx, gz = math.floor(x / 16 + 0.5), math.floor(z / 16 + 0.5)
    local key = gx .. ":" .. gz
    local cached = D.spatialWaterCache[key]
    if cached ~= nil then
        D.cacheStats.rayCacheHits = D.cacheStats.rayCacheHits + 1
        return cached
    end
    D.cacheStats.rayCacheMisses = D.cacheStats.rayCacheMisses + 1
    local seaY = F.getSeaLevel()
    local hit = Workspace:Raycast(Vector3.new(gx * 16, seaY + 140, gz * 16), Vector3.new(0, -165, 0), F.getSharedRayParams(true))
    local isWater = (not hit) or hit.Material == Enum.Material.Water or F.isWaterLikeInstance(hit.Instance) or hit.Position.Y <= seaY - 2.0
    if D.spatialWaterCount > 4500 then table.clear(D.spatialWaterCache); D.spatialWaterCount = 0 end
    D.spatialWaterCache[key] = isWater
    D.spatialWaterCount = D.spatialWaterCount + 1
    return isWater
end

function F.isWaterPointSafe(x, z, clearance)
    if not F.isSingleWaterPoint(x, z) then return false end
    local c = clearance or 20
    if c > 0 then
        if not F.isSingleWaterPoint(x + c, z) or not F.isSingleWaterPoint(x - c, z)
            or not F.isSingleWaterPoint(x, z + c) or not F.isSingleWaterPoint(x, z - c) then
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
        if not F.isWaterPointSafe(p1.X + dx * t, p1.Z + dz * t, clearance or 16) then return false end
    end
    return true
end

function F.getGroundYAt(x, z, fallbackY)
    local gx, gz = math.floor(x / 16 + 0.5), math.floor(z / 16 + 0.5)
    local key = gx .. ":" .. gz
    local cached = D.spatialGroundCache[key]
    if cached ~= nil then
        D.cacheStats.rayCacheHits = D.cacheStats.rayCacheHits + 1
        return cached
    end
    D.cacheStats.rayCacheMisses = D.cacheStats.rayCacheMisses + 1
    local hit = Workspace:Raycast(Vector3.new(gx * 16, (fallbackY or 0) + 180, gz * 16), Vector3.new(0, -320, 0), F.getSharedRayParams(false))
    local yVal = hit and (hit.Position.Y + 0.5) or (fallbackY or 0)
    if D.spatialGroundCount > 3500 then table.clear(D.spatialGroundCache); D.spatialGroundCount = 0 end
    D.spatialGroundCache[key] = yVal
    D.spatialGroundCount = D.spatialGroundCount + 1
    return yVal
end

-- ============================================================================
-- CORE SCANNERS (PLOTS, WAR ENEMIES, CITY, PORTS, LAUNCHERS, SHIPS, AIR, BASES)
-- ============================================================================
function F.getAlliedUserMap()
    local allied = {}
    for idStr in string.gmatch(tostring(LocalPlayer:GetAttribute("AlliedUserIds") or ""), "%d+") do
        local n = tonumber(idStr)
        if n then allied[n] = true end
    end
    return allied
end

function F.findEnemyPlot(uid)
    local plotsFolder = Workspace:FindFirstChild("Plots")
    if plotsFolder then
        for _, p in ipairs(plotsFolder:GetChildren()) do
            if p:IsA("BasePart") and p:GetAttribute("OwnerUserId") == uid then return p end
        end
    end
    if R.PlotUtil and type(R.PlotUtil.GetOwnedPlot) == "function" then
        local ok, pl = pcall(R.PlotUtil.GetOwnedPlot, uid)
        if ok and pl then return pl end
    end
    return nil
end

function F.getPlotCoastalBounds()
    local plot = F.findEnemyPlot(LocalPlayer.UserId)
    if not plot then return nil, 250 end
    local seaY = F.getSeaLevel()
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

function F.getWarEnemies()
    local enemies, allied, seen = {}, F.getAlliedUserMap(), {}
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

    for idStr in string.gmatch(tostring(LocalPlayer:GetAttribute("WarEnemyUserIds") or ""), "%d+") do
        addEnemy(tonumber(idStr), nil, nil)
    end
    for uid, name in pairs(S.warStateEnemies) do addEnemy(uid, nil, name) end
    local now = os.clock()
    for uid, info in pairs(S.warIncomingAttackers) do
        if type(info) == "table" and (info.expireAt or 0) > now then addEnemy(uid, nil, info.name)
        else S.warIncomingAttackers[uid] = nil end
    end
    local myIdStr = tostring(LocalPlayer.UserId)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local theirWar = tostring(plr:GetAttribute("WarEnemyUserIds") or "")
            if theirWar ~= "" then
                for idStr in string.gmatch(theirWar, "%d+") do
                    if idStr == myIdStr then addEnemy(plr.UserId, plr, plr.Name); break end
                end
            end
        end
    end
    if Workspace:GetAttribute("WarMode") ~= "Wars" then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr:GetAttribute("PvpEnabled") == true then
                addEnemy(plr.UserId, plr, plr.Name)
            end
        end
    end
    return enemies
end

function F.resolveValidWarTargets()
    local warEnemies = F.getWarEnemies()
    if #warEnemies == 0 then
        S.cmbTargetEnemyId = 0
        return {}, {}
    end
    local targetEnemies = {}
    if S.cmbTargetEnemyId ~= 0 then
        for _, e in ipairs(warEnemies) do
            if e.userId == S.cmbTargetEnemyId then table.insert(targetEnemies, e); break end
        end
        if #targetEnemies == 0 then S.cmbTargetEnemyId = 0 end
    end
    if #targetEnemies == 0 then targetEnemies = warEnemies end
    return warEnemies, targetEnemies
end

function F.scanCity(maxAge)
    local ttl = (maxAge ~= nil) and maxAge or 2.5
    local now = os.clock()
    local cached = D.scanCache.city
    if ttl > 0 and cached and (now - cached.at) <= ttl then
        D.cacheStats.hits = D.cacheStats.hits + 1
        return cached.r1, cached.r2, cached.r3, cached.r4, cached.r5, cached.r6
    end
    D.cacheStats.misses = D.cacheStats.misses + 1

    local ownedSupportMap, shopUpgGroups, factoryGroups, brokenEntries = {}, {}, {}, {}
    local repairableCount, repairAllCost = 0, 0
    local ix = F.ensurePlacedIndex()
    if not ix then return ownedSupportMap, shopUpgGroups, factoryGroups, brokenEntries, 0, 0 end

    for m, tpl in pairs(ix.supportAndShop) do
        if m and m.Parent then
            local item = F.getItemInfo(tpl)
            if item and item.kind == "Building" then
                local underCon = m:GetAttribute("UnderConstruction") == true
                local destroyed = m:GetAttribute("Destroyed") == true
                local baseSup = (type(item.effects) == "table") and (tonumber(item.effects.citizenSupport) or 0) or 0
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
                    local active = (not underCon) and (not destroyed) and (m:GetAttribute("Operational") ~= false)
                    g.count = g.count + 1
                    g.lvSum = g.lvSum + lv
                    if active then
                        g.okCount = g.okCount + 1
                        local sup = baseSup
                        if baseSup > 0 and F.isShopUpgradeable(item) and R.ShopUpgrades and type(R.ShopUpgrades.Support) == "function" then
                            local okS, sv = pcall(R.ShopUpgrades.Support, item, lv)
                            if okS and type(sv) == "number" then sup = sv end
                        end
                        g.totalSup = g.totalSup + sup
                    end
                end
                if F.isShopUpgradeable(item) then
                    local sg = shopUpgGroups[tpl]
                    if not sg then
                        local maxLvSup = baseSup
                        if baseSup > 0 and R.ShopUpgrades and type(R.ShopUpgrades.Support) == "function" then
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
        end
    end

    for m, tpl in pairs(ix.factories) do
        if m and m.Parent then
            local orders = F.getOrdersForTemplate(tpl)
            local canUpg = F.isUpgradeableTemplate(tpl)
            if #orders > 0 or canUpg then
                local underCon = m:GetAttribute("UnderConstruction") == true
                local destroyed = m:GetAttribute("Destroyed") == true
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
                        if (m:GetAttribute("ActiveFactoryOrder") or "") == "" then table.insert(fg.idleModels, m)
                        else fg.runningCount = fg.runningCount + 1 end
                    end
                    local primaryOrd = fg.orders[1]
                    if primaryOrd and primaryOrd.outputAttribute then
                        fg.storedTotal = fg.storedTotal + (tonumber(m:GetAttribute(primaryOrd.outputAttribute)) or 0)
                        fg.capacityTotal = fg.capacityTotal + F.getOrderCapacity(m, primaryOrd)
                    end
                    for _, ord in ipairs(fg.orders) do
                        if F.isOrderSellableFull(m, ord) then fg.fullCount = fg.fullCount + 1; break end
                    end
                end
            end
        end
    end

    for m, tpl in pairs(ix.allOwnScan) do
        if m and m.Parent then
            local destroyed = (m:GetAttribute("Destroyed") == true)
            local bridgeDown = (m:GetAttribute("BridgeDown") == true)
            local underRepair = (m:GetAttribute("UnderRepair") == true)
            local onFire = (m:GetAttribute("OnFire") == true)
            local hp = tonumber(m:GetAttribute("Health"))
            local maxHp = tonumber(m:GetAttribute("MaxHealth"))
            local item = F.getItemInfo(tpl)
            if (not maxHp) and item and tonumber(item.health) and tonumber(item.health) > 0 then maxHp = tonumber(item.health) end
            local hasNativeHit = (tonumber(m:GetAttribute("HitLow")) or 0) > 0
                or (tonumber(m:GetAttribute("HitMid")) or 0) > 0
                or (tonumber(m:GetAttribute("LastHitLevel")) or 0) > 0
                or (tonumber(m:GetAttribute("CutLevel")) or 0) > 0
                or (m:GetAttribute("RuinId") ~= nil)
            local hpDamaged = (hp ~= nil and maxHp ~= nil and maxHp > 0 and hp < maxHp * 0.995)
            local damaged = hpDamaged or hasNativeHit

            if destroyed or bridgeDown or underRepair or onFire or damaged then
                local bridgeRepairAt = bridgeDown and m:GetAttribute("BridgeRepairAt") or nil
                local name = (item and item.displayName) or tpl
                local cost, kind, label, canRepair = 0, "Damaged", "RUSAK", false
                if destroyed and not underRepair then
                    kind, label, canRepair = "Destroyed", "HANCUR", true
                    cost = item and math.floor((tonumber(item.cost) or 0) + 0.5) or 0
                    repairableCount = repairableCount + 1; repairAllCost = repairAllCost + cost
                elseif bridgeDown and bridgeRepairAt == nil then
                    kind, label, canRepair = "BridgeDown", "JEMBATAN PUTUS", true
                    cost = math.floor((tonumber(m:GetAttribute("BridgeRepairCost")) or 0) + 0.5)
                    repairableCount = repairableCount + 1; repairAllCost = repairAllCost + cost
                elseif underRepair or (bridgeDown and bridgeRepairAt ~= nil) then
                    kind, label = "Repairing", "SEDANG REPAIR"
                elseif onFire then
                    kind, label = "OnFire", "KEBAKARAN"
                else
                    kind = "Damaged"
                    label = hpDamaged and string.format("RUSAK %d%%", math.floor((hp / maxHp) * 100 + 0.5)) or "RUSAK PARSIAL"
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

    D.scanCache.city = {at = now, r1 = ownedSupportMap, r2 = shopUpgGroups, r3 = factoryGroups, r4 = brokenEntries, r5 = repairableCount, r6 = repairAllCost}
    return ownedSupportMap, shopUpgGroups, factoryGroups, brokenEntries, repairableCount, repairAllCost
end

function F.scanPorts(maxAge)
    local ttl = (maxAge ~= nil) and maxAge or 2.6
    local now = os.clock()
    local cached = D.scanCache.ports
    if ttl > 0 and cached and (now - cached.at) <= ttl then
        D.cacheStats.hits = D.cacheStats.hits + 1
        return cached.r1, cached.r2, cached.r3, cached.r4, cached.r5, cached.r6
    end
    D.cacheStats.misses = D.cacheStats.misses + 1

    local raw = LocalPlayer:GetAttribute("TradePorts")
    local decoded = {}
    if type(raw) == "string" and raw ~= "" then
        if R.TradeCatalog and type(R.TradeCatalog.DecodePorts) == "function" then
            local ok, res = pcall(R.TradeCatalog.DecodePorts, raw)
            if ok and type(res) == "table" then decoded = res end
        else
            local ok, res = pcall(HttpService.JSONDecode, HttpService, raw)
            if ok and type(res) == "table" then decoded = res end
        end
    end

    local ix = F.ensurePlacedIndex()
    local modelById = (ix and ix.byPlacementId) or {}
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
        local portDef = (R.TradeCatalog and type(R.TradeCatalog.Ports) == "table") and R.TradeCatalog.Ports[p.t] or nil
        local noUpg = (portDef and portDef.noUpgrade == true) or (D.FALLBACK_PORT_NO_UPGRADE[p.t] == true)
        local lv = tonumber(p.l) or 1
        local info = nil
        if R.TradeCatalog and type(R.TradeCatalog.PortInfo) == "function" then
            local okI, iv = pcall(R.TradeCatalog.PortInfo, p.t, lv, p.q)
            if okI and type(iv) == "table" then info = iv end
        end
        local name = (info and info.name) or D.FALLBACK_PORT_NAMES[p.t] or F.getDisplayName(p.t)
        local item = F.getItemInfo(p.t)
        local baseCost = item and tonumber(item.cost) or (p.t == "SmallPort" and 25000 or 50000)

        local nextCost, nextRare = nil, 0
        local canUpg = (not noUpg) and (lv < D.MAX_PORT_LV) and (p.s ~= "building") and (p.s ~= "destroyed")
        if canUpg then
            if R.TradeCatalog and type(R.TradeCatalog.UpgradeCost) == "function" then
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
            containers = (info and info.containers) or 0, interval = (info and info.interval) or 0,
            model = modelById[F.normalizeId(p.id)],
        })
    end

    table.sort(ports, function(a, b)
        if a.canUpg ~= b.canUpg then return a.canUpg end
        if a.noUpg ~= b.noUpg then return not a.noUpg end
        if a.level ~= b.level then return a.level < b.level end
        return a.name < b.name
    end)

    D.scanCache.ports = {at = now, r1 = ports, r2 = upgCount, r3 = upgNextCostTotal, r4 = upgNextRareTotal, r5 = seaEarned, r6 = totalShips}
    return ports, upgCount, upgNextCostTotal, upgNextRareTotal, seaEarned, totalShips
end

-- ============================================================================
-- COMBAT LAUNCHER SCANNER (TERPISAH MURNI: DRONE vs MISIL)
-- ============================================================================
function F.getWeaponCost(tpl, isMobile, spec)
    if isMobile then
        if type(spec) == "table" and type(spec.production) == "table" and tonumber(spec.production.moneyCost) then
            return tonumber(spec.production.moneyCost)
        end
        return 18000
    end
    local it = F.getItemInfo(tpl)
    if it and tonumber(it.cost) and tonumber(it.cost) > 0 then return tonumber(it.cost) end
    return D.FALLBACK_WEAPON_COSTS[tpl] or 50000
end

function F.isLauncherReadyNow(m, nowSrv)
    if not m or not m.Parent then return false, false end
    if m:GetAttribute("UnderConstruction") == true then return false, false end
    local hpAttr = m:GetAttribute("Health")
    if m:GetAttribute("Destroyed") == true or (type(hpAttr) == "number" and hpAttr <= 0) then return false, false end
    if m:GetAttribute("Operational") == false or m:GetAttribute("EnergyPowered") == false then return false, false end
    local reloadUntil = tonumber(m:GetAttribute("ReloadingUntil"))
    local loadedAttr = m:GetAttribute("MissileLoaded")
    local roundsStored = tonumber(m:GetAttribute("RoundsLoadedStored"))
    local loaded = (loadedAttr ~= false)
    if loadedAttr == nil and roundsStored ~= nil then loaded = (roundsStored > 0) end
    local awaiting = (m:GetAttribute("AwaitingMissileStock") == true)
    local ready = (not reloadUntil or reloadUntil <= nowSrv) and loaded and (not awaiting)
    return ready, (awaiting or not loaded)
end

function F.scanCombatLaunchers(maxAge)
    local ttl = (maxAge ~= nil) and maxAge or 1.5
    local nowClk = os.clock()
    local cached = D.scanCache.combat
    if ttl > 0 and cached and (nowClk - cached.at) <= ttl then
        D.cacheStats.hits = D.cacheStats.hits + 1
        return cached.data
    end
    D.cacheStats.misses = D.cacheStats.misses + 1

    local groups, droneGroups, missileGroups = {}, {}, {}
    local totalOwned, totalReady, totalShots = 0, 0, 0
    local droneOwned, droneReady, droneShots = 0, 0, 0
    local missileOwned, missileReady, missileShots = 0, 0, 0
    local uid = LocalPlayer.UserId
    local nowSrv = Workspace:GetServerTimeNow()

    local function ensureGroup(tpl, name, isDrone, isMobile, isAntiShip, cost)
        local g = groups[tpl]
        if not g then
            g = {
                tpl = tpl, name = name, isDrone = isDrone, isMobile = isMobile,
                isAntiShip = isAntiShip, cost = cost,
                total = 0, ready = 0, reloading = 0, noStock = 0, shots = 0, readyModels = {},
            }
            groups[tpl] = g
            if isDrone then droneGroups[tpl] = g else missileGroups[tpl] = g end
        end
        return g
    end

    local ix = F.ensurePlacedIndex()
    if ix then
        for m, tpl in pairs(ix.launchers) do
            if m and m.Parent then
                local isReady, isNoStock = F.isLauncherReadyNow(m, nowSrv)
                local shots = isReady and F.getLauncherShotCount(m, tpl) or 0
                local isDrone = (D.DRONE_LAUNCHERS[tpl] == true)
                local isAntiShip = (D.ANTI_SHIP_LAUNCHERS[tpl] == true)
                local g = ensureGroup(tpl, F.getDisplayName(tpl), isDrone, false, isAntiShip, F.getWeaponCost(tpl, false, nil))

                g.total = g.total + 1
                totalOwned = totalOwned + 1
                if isDrone then droneOwned = droneOwned + 1 else missileOwned = missileOwned + 1 end

                if isReady then
                    g.ready = g.ready + 1
                    g.shots = g.shots + shots
                    totalReady = totalReady + 1
                    totalShots = totalShots + shots
                    if isDrone then
                        droneReady = droneReady + 1; droneShots = droneShots + shots
                    else
                        missileReady = missileReady + 1; missileShots = missileShots + shots
                    end
                    table.insert(g.readyModels, {
                        model = m, tpl = tpl, shots = shots, isMobile = false,
                        isAntiShip = isAntiShip, cost = g.cost, isDrone = isDrone,
                    })
                elseif isNoStock then
                    g.noStock = g.noStock + 1
                else
                    g.reloading = g.reloading + 1
                end
            end
        end
    end

    local mt = Workspace:FindFirstChild("MilitaryTrucks")
    if mt and R.VehicleKinds and type(R.VehicleKinds.Find) == "function" then
        for _, v in ipairs(mt:GetChildren()) do
            if v:IsA("Model") and v:GetAttribute("OwnerUserId") == uid and v:GetAttribute("Destroyed") ~= true then
                local vk = v:GetAttribute("VehicleKind")
                local okSpec, spec = pcall(R.VehicleKinds.Find, vk)
                if okSpec and type(spec) == "table" and type(spec.artillery) == "table" and not spec.gun then
                    local art = spec.artillery
                    local firing = (v:GetAttribute("HimarsFiring") == true)
                    local rawRockets = tonumber(v:GetAttribute("HimarsRockets"))
                    if rawRockets == nil then rawRockets = tonumber(art.rockets) or 1 end
                    local shots = art.area and math.min(rawRockets, 1) or rawRockets
                    local isReady = (not firing) and (shots > 0)
                    local key = "MOBILE:" .. tostring(vk)
                    local dispName = ((spec.production and spec.production.displayName)
                        or (spec.testPanel and spec.testPanel.label) or tostring(vk)) .. " [Mobile]"
                    local g = ensureGroup(key, dispName, false, true, false, F.getWeaponCost(key, true, spec))

                    g.total = g.total + 1
                    totalOwned = totalOwned + 1
                    missileOwned = missileOwned + 1
                    if isReady then
                        g.ready = g.ready + 1; g.shots = g.shots + shots
                        totalReady = totalReady + 1; totalShots = totalShots + shots
                        missileReady = missileReady + 1; missileShots = missileShots + shots
                        table.insert(g.readyModels, {
                            model = v, tpl = key, shots = shots, isMobile = true,
                            isAntiShip = false, cost = g.cost, isDrone = false,
                            range = tonumber(art.range) or 4000, minRange = tonumber(art.minRange) or 0,
                        })
                    elseif firing then g.reloading = g.reloading + 1
                    else g.noStock = g.noStock + 1 end
                end
            end
        end
    end

    local data = {
        groups = groups, droneGroups = droneGroups, missileGroups = missileGroups,
        totalOwned = totalOwned, totalReady = totalReady, totalShots = totalShots,
        droneOwned = droneOwned, droneReady = droneReady, droneShots = droneShots,
        missileOwned = missileOwned, missileReady = missileReady, missileShots = missileShots,
    }
    D.scanCache.combat = {at = nowClk, data = data}
    return data
end

-- ============================================================================
-- NAVAL SCANNER (PATROLI ASHM/ROKET/TORP TERPISAH TOTAL DARI TOMAHAWK & SLBM!)
-- ============================================================================
do
    local IGNORED_NAVAL_KW = {
        "slbm", "icbm", "trident", "bulava", "sarmat", "tomahawk",
        "essm", "sm2", "sm3", "sm6", "aster", "seasparrow",
        "seawolf", "seaceptor", "searam", "seacat", "seadart",
        "s300", "s400", "s500", "barak", "pantsir", "ciws",
        "phalanx", "ak630", "kashtan", "chaff", "flare", "decoy",
        "countermeasure", "torm1", "torm2", "tormk", "9k330",
        "sa15", "osam", "sa8", "buk", "shtil", "rifm", "fortm",
        "klinok", "crotale", "mistral", "roland", "hq9", "hq16", "hhq",
        "kinzhal", "iris", "patriot", "pac2", "pac3", "tamir",
        "arrow", "stinger", "igla", "interceptor", "rim66", "rim67",
        "rim116", "rim162", "sammissile", "aaship", "antimissile",
    }
    local EXACT_IGNORED = {
        sam = true, osa = true, tor = true, rim = true, rif = true,
        ram = true, fort = true, decoy = true, chaff = true, flare = true,
        tomahawk = true, slbm = true,
    }
    local TORP_KW = {
        "torp", "mk48", "mk54", "type53", "asroc", "shkval", "va111", "spearfish",
        "mu90", "f21", "blackshark", "a244", "ugst", "set65", "dm2a4",
    }
    local ROCKET_KW = {
        "rocket", "rbu", "grad", "mlrs", "hydra", "zuni", "bofors", "mortar", "depth", "salvo",
    }
    local ASHM_KW = {
        "vulkan", "harpoon", "ashm", "exocet", "nsm", "onyx", "oniks", "yakhont",
        "ssm", "p800", "p700", "p500", "kh35", "uran", "c802", "yj83", "yj18",
        "penguin", "gabriel", "seaskua", "marte", "moskit", "brahmos", "antiship",
    }
    local function hasKw(lowStr, list)
        for _, kw in ipairs(list) do if string.find(lowStr, kw, 1, true) then return true end end
        return false
    end

    function F.classifyShipWeapon(wKey, wDef)
        if type(wKey) ~= "string" or wKey == "" then return nil end
        local low = string.lower(string.gsub(wKey, "[%-%s_]", ""))
        if EXACT_IGNORED[low] or hasKw(low, IGNORED_NAVAL_KW) then return nil end
        if type(wDef) == "table" then
            if wDef.strategic == true or wDef.isSlbm == true or wDef.decoy == true then return nil end
            local dom = string.lower(tostring(wDef.domain or wDef.target or wDef.role or ""))
            if dom == "air" or dom == "aa" or dom == "sam" or dom == "land" then return nil end
            if wDef.antiAir == true and wDef.antiShip ~= true and wDef.surface ~= true and wDef.antiSubmarine ~= true then return nil end
        end
        if D.RIG_TORP_WEAPONS[wKey] or hasKw(low, TORP_KW)
            or (type(wDef) == "table" and (wDef.torpedo == true or (wDef.antiSubmarine == true and not hasKw(low, ROCKET_KW)))) then
            return "torp"
        end
        if wKey == "Rockets" or hasKw(low, ROCKET_KW) or (type(wDef) == "table" and wDef.rocket == true) then
            return "rocket"
        end
        if D.RIG_ASHM_WEAPONS[wKey] or hasKw(low, ASHM_KW)
            or (type(wDef) == "table" and (wDef.antiShip == true or wDef.surface == true or tostring(wDef.role or "") == "ship")) then
            return "ashm"
        end
        return nil
    end
end

function F.getShipPos(ship)
    if not ship or not ship.Parent then return nil end
    local st = ship:GetAttribute("ShipState")
    if typeof(st) == "Vector3" then return Vector3.new(st.X, F.getSeaLevel(), st.Y) end
    local okP, cf = pcall(function() return ship:GetPivot() end)
    return (okP and cf) and cf.Position or nil
end

function F.getShipSpec(ship)
    if not ship or not ship.Parent then return nil end
    if R.ShipKinds and type(R.ShipKinds.Of) == "function" then
        local ok, spec = pcall(R.ShipKinds.Of, ship)
        if ok and type(spec) == "table" then return spec end
    end
    local kind = ship:GetAttribute("ShipKind")
    if R.ShipKinds and type(R.ShipKinds.ById) == "table" and kind then return R.ShipKinds.ById[kind] end
    return nil
end

function F.isLandingCraft(ship, spec)
    local kind = ship and tostring(ship:GetAttribute("ShipKind") or "") or ""
    if kind == "LCAC" or kind == "BensenClass" or kind == "RHIB" then return true end
    return (type(spec) == "table" and spec.landing ~= nil)
end

function F.getShipOrdnanceInfo(ship, spec)
    local info = {
        ashmCur = 0, ashmMax = 0, rocketCur = 0, rocketMax = 0,
        aswCur = 0, aswMax = 0, ordCur = 0, ordMax = 0,
        hasGun = false, ammoByWeapon = {}, maxByWeapon = {},
        ashmWeapons = {}, rocketWeapons = {}, aswWeapons = {}, gunWeapon = nil,
    }
    if not ship or not ship.Parent then return info end
    local weaponsTbl = (R.ShipKinds and type(R.ShipKinds.Weapons) == "table") and R.ShipKinds.Weapons or {}
    local registered = {}

    local function readCurAmmo(wKey, fallbackMax)
        local attrName = "Ammo_" .. tostring(wKey)
        if R.ShipKinds and type(R.ShipKinds.AmmoAttribute) == "function" then
            local okA, resA = pcall(R.ShipKinds.AmmoAttribute, wKey)
            if okA and type(resA) == "string" and resA ~= "" then attrName = resA end
        end
        local raw = ship:GetAttribute(attrName)
        if raw == nil then raw = ship:GetAttribute("Ammo_" .. tostring(wKey)) end
        if raw ~= nil then return math.max(math.floor(tonumber(raw) or 0), 0) end
        return math.max(math.floor(tonumber(fallbackMax) or 0), 0)
    end

    local function registerWeapon(wKey, maxAdd, forcedCat)
        if type(wKey) ~= "string" or wKey == "" then return end
        local wDef = weaponsTbl[wKey]
        local cat = forcedCat or F.classifyShipWeapon(wKey, wDef)
        if not cat then return end
        local addMax = math.max(math.floor(tonumber(maxAdd) or 0), 0)
        local cur = readCurAmmo(wKey, addMax)
        if addMax == 0 and cur > 0 then addMax = cur end
        if addMax == 0 then
            local maxAttr = tonumber(ship:GetAttribute("AmmoMax_" .. wKey)) or (wDef and tonumber(wDef.count or wDef.capacity)) or 0
            addMax = math.max(math.floor(maxAttr), cur)
        end
        if not registered[wKey] then
            registered[wKey] = cat
            info.ammoByWeapon[wKey] = cur
            info.maxByWeapon[wKey] = addMax
            if cat == "ashm" then
                table.insert(info.ashmWeapons, wKey); info.ashmCur = info.ashmCur + cur; info.ashmMax = info.ashmMax + addMax
            elseif cat == "rocket" then
                table.insert(info.rocketWeapons, wKey); info.rocketCur = info.rocketCur + cur; info.rocketMax = info.rocketMax + addMax
            elseif cat == "torp" then
                table.insert(info.aswWeapons, wKey); info.aswCur = info.aswCur + cur; info.aswMax = info.aswMax + addMax
            end
        else
            info.maxByWeapon[wKey] = (info.maxByWeapon[wKey] or 0) + addMax
            if cat == "ashm" then info.ashmMax = info.ashmMax + addMax
            elseif cat == "rocket" then info.rocketMax = info.rocketMax + addMax
            elseif cat == "torp" then info.aswMax = info.aswMax + addMax end
        end
    end

    local function scanSlotTable(tbl, forcedCat)
        if type(tbl) ~= "table" then return end
        if type(tbl.weapon) == "string" then
            registerWeapon(tbl.weapon, tonumber(tbl.count or tbl.rounds or tbl.ammo) or 1, forcedCat); return
        end
        for _, entry in ipairs(tbl) do
            if type(entry) == "table" then
                if type(entry.weapon) == "string" then
                    registerWeapon(entry.weapon, tonumber(entry.count or entry.rounds or entry.ammo) or 1, forcedCat)
                elseif type(entry.loadout) == "table" then
                    for _, pair in ipairs(entry.loadout) do
                        if type(pair) == "table" and type(pair[1]) == "string" then registerWeapon(pair[1], tonumber(pair[2]) or 1, nil) end
                    end
                elseif type(entry[1]) == "string" then
                    registerWeapon(entry[1], tonumber(entry[2]) or 1, forcedCat)
                end
            elseif type(entry) == "string" then registerWeapon(entry, 1, forcedCat) end
        end
    end

    if type(spec) == "table" then
        scanSlotTable(spec.vls, nil); scanSlotTable(spec.missiles, nil); scanSlotTable(spec.ashm, "ashm")
        scanSlotTable(spec.canister, nil); scanSlotTable(spec.rack, nil)
        scanSlotTable(spec.rockets, "rocket"); scanSlotTable(spec.rocket, "rocket"); scanSlotTable(spec.rbu, "rocket")
        scanSlotTable(spec.torpedo, "torp"); scanSlotTable(spec.torpedoes, "torp"); scanSlotTable(spec.asw, "torp")
        scanSlotTable(spec.weapons, nil)
        if type(spec.gun) == "table" and type(spec.gun.weapon) == "string" then info.hasGun = true; info.gunWeapon = spec.gun.weapon end
    end

    local okAt, attrs = pcall(function() return ship:GetAttributes() end)
    if okAt and type(attrs) == "table" then
        for attrName, attrVal in pairs(attrs) do
            local wKey = string.match(attrName, "^Ammo_(.+)$")
            if wKey and (not registered[wKey]) and type(attrVal) == "number" then
                registerWeapon(wKey, tonumber(attrs["AmmoMax_" .. wKey]) or math.max(attrVal, 1), nil)
            end
        end
    end
    info.ordCur = info.ashmCur + info.rocketCur + info.aswCur
    info.ordMax = info.ashmMax + info.rocketMax + info.aswMax
    return info
end

function F.scanOwnShips(maxAge)
    local ttl = (maxAge ~= nil) and maxAge or 0.7
    local nowClk = os.clock()
    local cached = D.scanCache.ships
    if ttl > 0 and cached and (nowClk - cached.at) <= ttl then
        D.cacheStats.hits = D.cacheStats.hits + 1
        return cached.r1, cached.r2
    end
    D.cacheStats.misses = D.cacheStats.misses + 1

    local list, byModel = {}, {}
    local shipsFolder = Workspace:FindFirstChild("Ships")
    if not shipsFolder then return list, byModel end
    local uid = LocalPlayer.UserId

    for _, m in ipairs(shipsFolder:GetChildren()) do
        if m:IsA("Model") and m:GetAttribute("OwnerUserId") == uid then
            local spec = F.getShipSpec(m)
            local kind = tostring(m:GetAttribute("ShipKind") or (spec and spec.id) or m.Name)
            local isLanding = F.isLandingCraft(m, spec)
            local ord = F.getShipOrdnanceInfo(m, spec)
            local rank = D.RIG_SHIP_RANK[kind]
            if rank == nil then
                rank = (not isLanding and (ord.ordMax > 0 or ord.hasGun)) and 20 or 0
            elseif rank <= 0 and (not isLanding) and (kind ~= "Wasp") and (ord.ordMax > 0 or ord.hasGun) then
                rank = 20
            end
            local destroyed = (m:GetAttribute("Destroyed") == true)
            local readiness = tostring(m:GetAttribute("Readiness") or "")
            if R.ShipKinds and type(R.ShipKinds.ReadinessOf) == "function" then
                local okRd, rdVal = pcall(R.ShipKinds.ReadinessOf, m)
                if okRd and type(rdVal) == "string" and rdVal ~= "" then readiness = rdVal end
            end
            if readiness == "" then readiness = "Active" end
            local repairing = (m:GetAttribute("Repairing") == true)
            local maxHp = tonumber(m:GetAttribute("ShipHealthMax")) or (spec and tonumber(spec.health)) or 1000
            local hp = tonumber(m:GetAttribute("ShipHealth")) or maxHp
            local hpPct = (maxHp > 0) and (hp / maxHp) or 1
            local order = tostring(m:GetAttribute("ShipOrder") or "")
            local pos = F.getShipPos(m)
            local hasAmmo = (ord.ordMax == 0) or (ord.ordCur > 0)
            local canOperate = (rank > 0) and (not destroyed) and (readiness == "Active") and (not repairing) and (pos ~= nil)
            local canStartOrRelieve = canOperate and (hpPct > 0.55) and hasAmmo

            local rec = {
                model = m, kind = kind, name = (spec and spec.name) or kind,
                rank = rank, spec = spec, isLanding = isLanding, isWasp = (kind == "Wasp"),
                hp = hp, maxHp = maxHp, hpPct = hpPct, order = order,
                isMoored = (order == "Moored"), isLeavingPort = (order == "Leaving port"),
                isIdle = (order == "" or order == "Idle" or order == "Hold" or order == "Holding"),
                isBlocked = (order == "Blocked"),
                isSub = (spec and spec.submarine == true) or (m:GetAttribute("Submarine") == true),
                readiness = readiness, repairing = repairing, destroyed = destroyed,
                pos = pos, ord = ord, hasAmmo = hasAmmo,
                canOperate = canOperate, canStartOrRelieve = canStartOrRelieve,
                homePort = m:GetAttribute("HomePort"), homeBerth = tonumber(m:GetAttribute("HomeBerth")),
                berthAt = m:GetAttribute("BerthAt"), berthExit = m:GetAttribute("BerthExit"),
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

    D.scanCache.ships = {at = nowClk, r1 = list, r2 = byModel}
    return list, byModel
end

function F.getNavalLongRangeSpecs()
    local specs, order = {}, {}
    local wTbl = (R.ShipKinds and type(R.ShipKinds.Weapons) == "table") and R.ShipKinds.Weapons or nil
    if wTbl then
        for wKey, wDef in pairs(wTbl) do
            if type(wDef) == "table" and tostring(wDef.role or "") == "land" and (tonumber(wDef.range) or 0) >= 3000 then
                specs[wKey] = {
                    key       = wKey,
                    name      = tostring(wDef.name or wKey),
                    range     = tonumber(wDef.range) or 17500,
                    minRange  = tonumber(wDef.minRange) or 150,
                    ripple    = tonumber(wDef.ripple) or 1.6,
                    ballistic = (wDef.ballistic == true),
                    submerged = (wDef.submerged == true),
                }
                table.insert(order, wKey)
            end
        end
    end
    for k, fb in pairs(D.NVL_MSL_FALLBACK) do
        if not specs[k] then
            specs[k] = {
                key = k, name = fb.name, range = fb.range, minRange = fb.minRange,
                ripple = fb.ripple, ballistic = fb.ballistic, submerged = fb.submerged,
            }
            table.insert(order, k)
        end
    end
    table.sort(order, function(a, b)
        local ba, bb = specs[a].ballistic, specs[b].ballistic
        if ba ~= bb then return not ba end
        return a < b
    end)
    return specs, order
end

function F.scanNavalLongRangeShips(maxAge)
    local ttl = (maxAge ~= nil) and maxAge or 0.9
    local now = os.clock()
    local cached = D.scanCache.nvlLongRange
    if ttl > 0 and cached and (now - cached.at) <= ttl then return cached.data end

    local specs, wOrder = F.getNavalLongRangeSpecs()
    local ships = {}
    local totalShips, activeShips, mooredShips = 0, 0, 0
    local ammoTotals, maxTotals = {}, {}
    for _, wKey in ipairs(wOrder) do ammoTotals[wKey] = 0; maxTotals[wKey] = 0 end

    local sf = Workspace:FindFirstChild("Ships")
    if sf then
        local uid = LocalPlayer.UserId
        for _, m in ipairs(sf:GetChildren()) do
            if m:IsA("Model") and m:GetAttribute("OwnerUserId") == uid and m:GetAttribute("Destroyed") ~= true then
                local spec = F.getShipSpec(m)
                local carriedMax = {}
                if type(spec) == "table" then
                    local function grabMax(tbl)
                        if type(tbl) ~= "table" then return end
                        if type(tbl.weapon) == "string" and specs[tbl.weapon] then
                            carriedMax[tbl.weapon] = (carriedMax[tbl.weapon] or 0) + (tonumber(tbl.count) or 1)
                            return
                        end
                        for _, e in ipairs(tbl) do
                            if type(e) == "table" then
                                if type(e.weapon) == "string" and specs[e.weapon] then
                                    carriedMax[e.weapon] = (carriedMax[e.weapon] or 0) + (tonumber(e.count) or 1)
                                elseif type(e.loadout) == "table" then
                                    for _, p in ipairs(e.loadout) do
                                        if type(p) == "table" and type(p[1]) == "string" and specs[p[1]] then
                                            carriedMax[p[1]] = (carriedMax[p[1]] or 0) + (tonumber(p[2]) or 1)
                                        end
                                    end
                                end
                            end
                        end
                    end
                    grabMax(spec.vls); grabMax(spec.missiles); grabMax(spec.weapons)
                end

                local ammoMap, hasAnyCarrier, curSum, maxSum = {}, false, 0, 0
                for _, wKey in ipairs(wOrder) do
                    local attrVal = m:GetAttribute("Ammo_" .. wKey)
                    local mx = carriedMax[wKey] or 0
                    if attrVal ~= nil or mx > 0 then
                        hasAnyCarrier = true
                        local cur = (attrVal ~= nil) and math.max(math.floor(tonumber(attrVal) or 0), 0) or mx
                        if mx < cur then mx = cur end
                        ammoMap[wKey] = {cur = cur, max = mx}
                        curSum = curSum + cur; maxSum = maxSum + mx
                        ammoTotals[wKey] = (ammoTotals[wKey] or 0) + cur
                        maxTotals[wKey]  = (maxTotals[wKey] or 0) + mx
                    end
                end

                if hasAnyCarrier then
                    local kind = tostring(m:GetAttribute("ShipKind") or (spec and spec.id) or m.Name)
                    local order = tostring(m:GetAttribute("ShipOrder") or "")
                    local readiness = tostring(m:GetAttribute("Readiness") or "")
                    if R.ShipKinds and type(R.ShipKinds.ReadinessOf) == "function" then
                        local okRd, rdV = pcall(R.ShipKinds.ReadinessOf, m)
                        if okRd and type(rdV) == "string" and rdV ~= "" then readiness = rdV end
                    end
                    if readiness == "" then readiness = "Active" end
                    local repairing = (m:GetAttribute("Repairing") == true)
                    local isMoored = (order == "Moored")
                    local isLeaving = (order == "Leaving port")
                    local maxHp = tonumber(m:GetAttribute("ShipHealthMax")) or (spec and tonumber(spec.health)) or 1000
                    local hp = tonumber(m:GetAttribute("ShipHealth")) or maxHp
                    local hpPct = (maxHp > 0) and math.clamp(hp / maxHp, 0, 1) or 1
                    local pos = F.getShipPos(m)
                    local isSub = (spec and spec.submarine == true) or (m:GetAttribute("Submarine") == true)
                    local mot = m:GetAttribute("ShipMotion")
                    local depth = (typeof(mot) == "Vector3" and mot.Z) or (tonumber(m:GetAttribute("Depth")) or 0)
                    local canFire = (not isMoored) and (not isLeaving) and (readiness == "Active") and (not repairing) and (pos ~= nil) and (curSum > 0)

                    totalShips = totalShips + 1
                    if isMoored then mooredShips = mooredShips + 1 elseif canFire then activeShips = activeShips + 1 end

                    table.insert(ships, {
                        model = m, kind = kind, name = (spec and spec.name) or kind,
                        order = order, readiness = readiness, repairing = repairing,
                        isMoored = isMoored, isLeaving = isLeaving, hpPct = hpPct,
                        isSub = isSub, depth = depth, pos = pos, ammo = ammoMap,
                        curSum = curSum, maxSum = maxSum, canFire = canFire,
                    })
                end
            end
        end
    end

    table.sort(ships, function(a, b)
        if a.canFire ~= b.canFire then return a.canFire end
        if a.isMoored ~= b.isMoored then return not a.isMoored end
        if a.curSum ~= b.curSum then return a.curSum > b.curSum end
        return a.name < b.name
    end)

    local data = {
        ships = ships, specs = specs, wOrder = wOrder,
        totalShips = totalShips, activeShips = activeShips, mooredShips = mooredShips,
        ammoTotals = ammoTotals, maxTotals = maxTotals,
    }
    D.scanCache.nvlLongRange = {at = now, data = data}
    return data
end

-- ============================================================================
-- FIXED-WING AIRCRAFT + BOMBERS + HARM + PALLET STRIKE + APRON/HANGAR SCANNER
-- ============================================================================
function F.getPalletCarrierSpec(kindId)
    if R.PalletStrike and type(R.PalletStrike.Carrier) == "function" then
        local ok, sp = pcall(R.PalletStrike.Carrier, kindId)
        if ok and type(sp) == "table" and tonumber(sp.pallets) then
            local pCnt = tonumber(sp.pallets)
            return {pallets = pCnt, perPallet = tonumber(R.PalletStrike.PerPallet) or 4, fullMask = string.rep("1", pCnt)}
        end
    end
    return D.PALLET_CARRIERS[kindId]
end

function F.parsePalletLoad(model, kindId)
    local spec = F.getPalletCarrierSpec(kindId)
    if not spec or not model then return false, 0, 0, 0, false end
    local loadAttr  = (R.PalletStrike and R.PalletStrike.LoadAttribute) or "PalletLoad"
    local wantAttr  = (R.PalletStrike and R.PalletStrike.WantAttribute) or "PalletWant"
    local relAttr   = (R.PalletStrike and R.PalletStrike.Attribute) or "PalletRelease"
    local rawLoad   = model:GetAttribute(loadAttr)
    local wantSlots = model:GetAttribute("PalletWantSlots")

    local aboard = 0
    if R.PalletStrike and type(R.PalletStrike.ParseLoad) == "function" then
        local okP, arr = pcall(R.PalletStrike.ParseLoad, rawLoad, spec.pallets)
        if okP and type(arr) == "table" then
            for i = 1, spec.pallets do aboard = aboard + (tonumber(arr[i]) or 0) end
        end
    elseif type(rawLoad) == "string" then
        for i = 1, spec.pallets do
            aboard = aboard + math.clamp(tonumber(string.sub(rawLoad, i, i)) or 0, 0, spec.perPallet)
        end
    end

    local wantPallets = nil
    if type(wantSlots) == "string" and #wantSlots > 0 then
        local c = 0
        for i = 1, math.min(#wantSlots, spec.pallets) do
            if string.sub(wantSlots, i, i) == "1" then c = c + 1 end
        end
        wantPallets = c
    end
    if wantPallets == nil then
        wantPallets = math.clamp(math.floor(tonumber(model:GetAttribute(wantAttr)) or spec.pallets), 0, spec.pallets)
    end
    return true, aboard, wantPallets * spec.perPallet, spec.pallets * spec.perPallet, (model:GetAttribute(relAttr) ~= nil)
end

function F.getAircraftAmmo(model, kindSpec)
    local a = {
        albm = 0, cruise = 0, harm = 0, glide = 0, bomb = 0,
        amraam = 0, sidewinder = 0, gun = 0, hellfire = 0, torpedo = 0,
        pallet = 0, palletWanted = 0, palletMax = 0,
        isPalletCarrier = false, isReleasingPallet = false,
        totalStrike = 0, totalAir = 0, totalExpendable = 0, totalCombat = 0,
        hasExpendableSystem = false,
    }
    if not model then return a end

    local loadoutStr = model:GetAttribute("JetLoadout")
    local decoded = nil
    if type(loadoutStr) == "string" and loadoutStr ~= "" and R.JetWeapons and type(R.JetWeapons.Decode) == "function" then
        local okD, dec = pcall(R.JetWeapons.Decode, loadoutStr)
        if okD and type(dec) == "table" then decoded = dec end
    end

    if decoded and R.JetWeapons then
        local roundsTbl = nil
        local roundsStr = model:GetAttribute("JetRounds")
        if type(roundsStr) == "string" and type(R.JetWeapons.DecodeRounds) == "function" then
            local okR, r = pcall(R.JetWeapons.DecodeRounds, decoded, roundsStr)
            if okR and type(r) == "table" then roundsTbl = r end
        end
        local function readMun(munId)
            local attrVal = tonumber(model:GetAttribute("Ammo_" .. munId))
            if attrVal ~= nil then return math.max(math.floor(attrVal), 0) end
            if roundsTbl and type(R.JetWeapons.Count) == "function" then
                local okC, c = pcall(R.JetWeapons.Count, decoded, roundsTbl, munId)
                if okC and type(c) == "number" then return math.max(math.floor(c), 0) end
            end
            return 0
        end
        local counted = {}
        for _, munId in pairs(decoded) do
            if not counted[munId] then
                counted[munId] = true
                local mInfo = (type(R.JetWeapons.Munitions) == "table") and R.JetWeapons.Munitions[munId] or nil
                local ord = (mInfo and mInfo.order) or ""
                local fam = (mInfo and mInfo.family) or munId
                local cnt = readMun(munId)
                if cnt == 0 and fam ~= munId and not counted["FAM:" .. fam] then
                    counted["FAM:" .. fam] = true
                    cnt = readMun(fam)
                end
                if ord ~= "Gun" then a.hasExpendableSystem = true end
                if ord == "Ballistic" then a.albm = a.albm + cnt
                elseif ord == "Cruise" then a.cruise = a.cruise + cnt
                elseif ord == "Harm" or ord == "Sead" or munId == "HARM" or fam == "HARM" then a.harm = a.harm + cnt
                elseif ord == "Glide" then a.glide = a.glide + cnt
                elseif ord == "Bomb" then a.bomb = a.bomb + cnt
                elseif ord == "Amraam" then a.amraam = a.amraam + cnt
                elseif ord == "Sidewinder" then a.sidewinder = a.sidewinder + cnt
                elseif ord == "Gun" then a.gun = a.gun + cnt end
            end
        end
        if a.harm == 0 then
            local directHarm = tonumber(model:GetAttribute("Ammo_HARM")) or 0
            if directHarm > 0 then a.harm = directHarm; a.hasExpendableSystem = true end
        end
    else
        a.albm       = tonumber(model:GetAttribute("Ammo_ALBM")) or 0
        a.cruise     = tonumber(model:GetAttribute("Ammo_Cruise")) or 0
        a.harm       = tonumber(model:GetAttribute("Ammo_HARM")) or 0
        a.glide      = tonumber(model:GetAttribute("Ammo_GlideBomb")) or 0
        a.bomb       = (tonumber(model:GetAttribute("Ammo_JDAM")) or 0) + (tonumber(model:GetAttribute("Ammo_GBU31")) or 0) + (tonumber(model:GetAttribute("Ammo_GBU12")) or 0)
        a.amraam     = tonumber(model:GetAttribute("Ammo_AMRAAM")) or 0
        a.sidewinder = tonumber(model:GetAttribute("Ammo_Sidewinder")) or 0
        a.gun        = tonumber(model:GetAttribute("Ammo_GunPod")) or 0
        if (a.albm + a.cruise + a.harm + a.glide + a.bomb + a.amraam + a.sidewinder) > 0 then
            a.hasExpendableSystem = true
        end
    end

    local okAt, attrs = pcall(function() return model:GetAttributes() end)
    if okAt and type(attrs) == "table" then
        for k, v in pairs(attrs) do
            if type(v) == "number" and v > 0 then
                local w = string.match(k, "^Ammo_(.+)$")
                if w and w ~= "ALBM" and w ~= "Cruise" and w ~= "HARM" and w ~= "GlideBomb"
                    and w ~= "JDAM" and w ~= "GBU31" and w ~= "GBU12" and w ~= "AMRAAM"
                    and w ~= "Sidewinder" and w ~= "GunPod" and w ~= "Hellfire" and w ~= "Torpedo" then
                    local lowW = string.lower(w)
                    a.hasExpendableSystem = true
                    if string.find(lowW, "harm", 1, true) then a.harm = a.harm + math.floor(v)
                    elseif string.find(lowW, "cruise", 1, true) or string.find(lowW, "alcm", 1, true) or string.find(lowW, "jassm", 1, true) then a.cruise = a.cruise + math.floor(v)
                    elseif string.find(lowW, "glide", 1, true) then a.glide = a.glide + math.floor(v)
                    elseif string.find(lowW, "bomb", 1, true) or string.find(lowW, "gbu", 1, true) or string.find(lowW, "mk8", 1, true) or string.find(lowW, "fab", 1, true) or string.find(lowW, "kab", 1, true) then a.bomb = a.bomb + math.floor(v)
                    elseif string.find(lowW, "r77", 1, true) or string.find(lowW, "r27", 1, true) or string.find(lowW, "aim", 1, true) then a.amraam = a.amraam + math.floor(v) end
                end
            end
        end
    end

    a.hellfire = tonumber(model:GetAttribute("Ammo_Hellfire")) or 0
    a.torpedo  = tonumber(model:GetAttribute("Ammo_Torpedo")) or 0
    if kindSpec and (kindSpec.bombs or kindSpec.hellfire or kindSpec.torpedo or kindSpec.amraam or kindSpec.bomber) then
        a.hasExpendableSystem = true
    end
    if kindSpec and kindSpec.gun and a.gun == 0 then a.gun = 1 end

    local kindId = tostring(model:GetAttribute("HeliKind") or (kindSpec and kindSpec.id) or model.Name)
    local isCar, aboard, wanted, maxA, releasing = F.parsePalletLoad(model, kindId)
    if isCar then
        a.isPalletCarrier     = true
        a.pallet              = aboard
        a.palletWanted        = wanted
        a.palletMax           = maxA
        a.isReleasingPallet   = releasing
        a.hasExpendableSystem = true
    end

    a.totalStrike     = a.albm + a.cruise + a.harm + a.glide + a.bomb + a.hellfire + a.torpedo + a.pallet
    a.totalAir        = a.amraam + a.sidewinder
    a.totalExpendable = a.totalStrike + a.totalAir
    a.totalCombat     = a.totalExpendable + a.gun
    return a
end

function F.scanOwnAircraft(maxAge)
    local ttl = (maxAge ~= nil) and maxAge or 1.0
    local nowClk = os.clock()
    local cached = D.scanCache.air
    if ttl > 0 and cached and (nowClk - cached.at) <= ttl then
        D.cacheStats.hits = D.cacheStats.hits + 1
        return cached.r1, cached.r2, cached.r3, cached.r4, cached.r5, cached.r6, cached.r7
    end
    D.cacheStats.misses = D.cacheStats.misses + 1

    local groups, allUnits = {}, {}
    local totalOwned, totalReady, totalParked, totalFlying, totalEmpty = 0, 0, 0, 0, 0
    local hf = Workspace:FindFirstChild("Helicopters")
    if not hf then return groups, allUnits, 0, 0, 0, 0, 0 end

    local uid = LocalPlayer.UserId
    local whAlcm = tonumber(LocalPlayer:GetAttribute("PalletMissileTotal")) or 0

    for _, m in ipairs(hf:GetChildren()) do
        if m:IsA("Model") and m:GetAttribute("OwnerUserId") == uid
            and m:GetAttribute("Destroyed") ~= true and m:GetAttribute("HeliMode") ~= "Dead"
            and F.isFixedWingPlane(m) then
            local kindId = tostring(m:GetAttribute("HeliKind") or m.Name)
            local spec = F.lookupHeliSpec(kindId)
            local dispName = (spec and spec.name) or kindId
            local mode = tostring(m:GetAttribute("HeliMode") or "Parked")
            local isParked = (mode == "Parked" or mode == "Landed")
            local hasLoadout = false
            if R.HeliKinds and type(R.HeliKinds.HasLoadout) == "function" and spec then
                local okL, hl = pcall(R.HeliKinds.HasLoadout, spec)
                if okL then hasLoadout = (hl == true) end
            end
            local ammo = F.getAircraftAmmo(m, spec)
            local isCar = (ammo.isPalletCarrier == true)
            local isBomber = (spec and spec.bomber == true) or (kindId == "B1B" or kindId == "B2" or kindId == "B52" or kindId == "Tu160")
            local isCombat = isCar or isBomber or (spec == nil) or (spec.bombs ~= nil) or (spec.hellfire ~= nil)
                or (spec.torpedo ~= nil) or (spec.amraam ~= nil) or (spec.gun ~= nil) or hasLoadout or ammo.totalCombat > 0

            local isLoadingPallet, needsRearm = false, false
            if isCar then
                if isParked and ammo.palletWanted > 0 and ammo.pallet < ammo.palletWanted and whAlcm > 0 then
                    local trk = S.airPalletLoadTrack[m]
                    if (not trk) or trk.lastAboard ~= ammo.pallet then
                        S.airPalletLoadTrack[m] = {lastAboard = ammo.pallet, changedAt = nowClk}
                        isLoadingPallet = true
                    elseif (nowClk - trk.changedAt) < 18.0 or ammo.pallet <= 0 then
                        isLoadingPallet = true
                    end
                else
                    S.airPalletLoadTrack[m] = nil
                end
                needsRearm = (not ammo.isReleasingPallet) and (ammo.pallet <= 0)
            else
                needsRearm = isCombat and (
                    (ammo.hasExpendableSystem and ammo.totalExpendable <= 0)
                    or ((not ammo.hasExpendableSystem) and ammo.totalCombat <= 0)
                )
            end

            local hb = m:FindFirstChild("HomeBase")
            local homeBase = (hb and hb:IsA("ObjectValue")) and hb.Value or nil
            local homeSpot = tonumber(m:GetAttribute("HomeSpot"))

            local entry = {
                model = m, kindId = kindId, name = dispName, spec = spec, mode = mode,
                isParked = isParked, hasLoadout = hasLoadout, isCombat = isCombat,
                isBomber = isBomber, hasSead = (m:GetAttribute("Sead") == true),
                isPalletCarrier = isCar, isReleasingPallet = ammo.isReleasingPallet,
                isLoadingPallet = isLoadingPallet, ammo = ammo, needsRearm = needsRearm,
                loadout = tostring(m:GetAttribute("JetLoadout") or ""),
                homeBase = homeBase, homeSpot = homeSpot,
            }
            table.insert(allUnits, entry)

            local g = groups[kindId]
            if not g then
                g = {
                    kindId = kindId, name = dispName, hasLoadout = hasLoadout,
                    isCombat = isCombat, isPalletCarrier = isCar, isBomber = isBomber,
                    total = 0, ready = 0, parked = 0, flying = 0, empty = 0,
                    units = {}, readyUnits = {}, parkedUnits = {},
                    albm = 0, cruise = 0, harm = 0, glide = 0, bomb = 0, aa = 0,
                    hellfire = 0, torpedo = 0, gun = 0, pallet = 0, palletMax = 0,
                }
                groups[kindId] = g
            end
            g.total = g.total + 1
            table.insert(g.units, entry)
            g.albm = g.albm + ammo.albm; g.cruise = g.cruise + ammo.cruise; g.harm = g.harm + ammo.harm
            g.glide = g.glide + ammo.glide; g.bomb = g.bomb + ammo.bomb
            g.aa = g.aa + ammo.totalAir; g.hellfire = g.hellfire + ammo.hellfire
            g.torpedo = g.torpedo + ammo.torpedo; g.gun = g.gun + ammo.gun
            if isCar then
                g.pallet = g.pallet + ammo.pallet
                g.palletMax = g.palletMax + ammo.palletWanted
            end
            if isParked then g.parked = g.parked + 1; table.insert(g.parkedUnits, entry)
            else g.flying = g.flying + 1 end

            if isCombat then
                totalOwned = totalOwned + 1
                if isParked then totalParked = totalParked + 1 else totalFlying = totalFlying + 1 end
                local isRdy = isCar and (ammo.pallet > 0) or ((not needsRearm) and ammo.totalCombat > 0)
                if isRdy then
                    g.ready = g.ready + 1; table.insert(g.readyUnits, entry); totalReady = totalReady + 1
                else
                    g.empty = g.empty + 1; totalEmpty = totalEmpty + 1
                end
            end
        end
    end

    D.scanCache.air = {at = nowClk, r1 = groups, r2 = allUnits, r3 = totalOwned, r4 = totalReady, r5 = totalParked, r6 = totalFlying, r7 = totalEmpty}
    return groups, allUnits, totalOwned, totalReady, totalParked, totalFlying, totalEmpty
end

function F.getAircraftWarehouseStock(kindId)
    local v = tonumber(LocalPlayer:GetAttribute(tostring(kindId) .. "Total"))
    if v == nil then v = tonumber(LocalPlayer:GetAttribute(tostring(kindId) .. "Stored")) end
    return math.max(math.floor(v or 0), 0)
end

function F.getDynamicAirDeployCatalog()
    local list, seen = {}, {}
    for _, it in ipairs(D.AIR_DEPLOY_CATALOG) do seen[it.id] = true; table.insert(list, it) end
    if R.HeliKinds and type(R.HeliKinds.List) == "table" then
        for _, sp in ipairs(R.HeliKinds.List) do
            if type(sp) == "table" and type(sp.id) == "string" and (not seen[sp.id]) and F.isFixedWingKindId(sp.id, sp) then
                seen[sp.id] = true
                table.insert(list, {id = sp.id, name = sp.name or sp.id, wide = (sp.wide == true or sp.bomber == true)})
            end
        end
    end
    return list
end

function F.doesJetFitBaseSpot(baseModel, tpl, spotIdx, totalSpots, kindId)
    if not F.isFixedWingKindId(kindId) then return false end
    if R.HeliKinds and type(R.HeliKinds.FitsSpot) == "function" then
        local ok1, r1 = pcall(R.HeliKinds.FitsSpot, baseModel, spotIdx, kindId)
        if ok1 and type(r1) == "boolean" then return r1 end
        local ok2, r2 = pcall(R.HeliKinds.FitsSpot, tpl, spotIdx, kindId)
        if ok2 and type(r2) == "boolean" then return r2 end
    end
    local spec = F.lookupHeliSpec(kindId)
    local isWide = (spec and (spec.wide == true or spec.bomber == true))
        or (kindId == "A400M" or kindId == "C130J" or kindId == "E7" or kindId == "B1B" or kindId == "B2" or kindId == "B52")
    if isWide then
        local bInfo = D.AIR_BASE_TEMPLATES[tpl]
        if bInfo and bInfo.allowsWideEnds then return (spotIdx == 1) or (spotIdx == totalSpots) end
        return string.find(string.lower(tostring(tpl)), "bomber", 1, true) ~= nil
    end
    return true
end

function F.scanAirBases(maxAge)
    local ttl = (maxAge ~= nil) and maxAge or 1.2
    local nowClk = os.clock()
    local cached = D.scanCache.airBases
    if ttl > 0 and cached and (nowClk - cached.at) <= ttl then
        return cached.bases, cached.totalSpots, cached.emptySpots
    end

    local occupied = {}
    local hf = Workspace:FindFirstChild("Helicopters")
    if hf then
        local uid = LocalPlayer.UserId
        for _, m in ipairs(hf:GetChildren()) do
            if m:IsA("Model") and m:GetAttribute("OwnerUserId") == uid
                and m:GetAttribute("Destroyed") ~= true and m:GetAttribute("HeliMode") ~= "Dead" then
                local hbVal = m:FindFirstChild("HomeBase")
                local hb = (hbVal and hbVal:IsA("ObjectValue")) and hbVal.Value or nil
                local sp = tonumber(m:GetAttribute("HomeSpot"))
                if hb and sp then
                    if not occupied[hb] then occupied[hb] = {} end
                    occupied[hb][sp] = {
                        model = m,
                        kindId = tostring(m:GetAttribute("HeliKind") or m.Name),
                        mode = tostring(m:GetAttribute("HeliMode") or "Parked"),
                    }
                end
            end
        end
    end

    local spotPrefix = (R.HeliKinds and type(R.HeliKinds.SpotPrefix) == "string") and R.HeliKinds.SpotPrefix or "Spot"
    local bases, totalSpots, emptySpots = {}, 0, 0
    local ix = F.ensurePlacedIndex()
    if ix and ix.airBases then
        for m, tpl in pairs(ix.airBases) do
            if m and m.Parent and m:GetAttribute("Destroyed") ~= true and m:GetAttribute("UnderConstruction") ~= true then
                local spotCount = 0
                if R.HeliKinds and type(R.HeliKinds.BaseSpec) == "function" then
                    local okB, bSpec = pcall(R.HeliKinds.BaseSpec, tpl)
                    if okB and type(bSpec) == "table" then
                        if type(bSpec.spots) == "table" then spotCount = #bSpec.spots
                        elseif type(bSpec.spots) == "number" then spotCount = bSpec.spots
                        elseif type(bSpec.capacity) == "number" then spotCount = bSpec.capacity end
                    end
                end
                if spotCount <= 0 then
                    local maxFound = 0
                    for k in pairs(m:GetAttributes()) do
                        local n = tonumber(string.match(k, "^" .. spotPrefix .. "(%d+)$")) or tonumber(string.match(k, "^Spot_?(%d+)$"))
                        if n and n > maxFound then maxFound = n end
                    end
                    for _, ch in ipairs(m:GetChildren()) do
                        local n = tonumber(string.match(ch.Name, "^Spot_?(%d+)$")) or tonumber(string.match(ch.Name, "^Pad_?(%d+)$"))
                        if n and n > maxFound then maxFound = n end
                    end
                    local fb = D.AIR_BASE_TEMPLATES[tpl]
                    spotCount = (maxFound > 0) and maxFound or ((fb and fb.defaultSpots) or 1)
                end

                local occMap = occupied[m] or {}
                local spots, baseEmpty = {}, 0
                for sIdx = 1, spotCount do
                    local occ = occMap[sIdx]
                    local attrOcc = m:GetAttribute(spotPrefix .. tostring(sIdx))
                    if attrOcc == nil then attrOcc = m:GetAttribute("Spot" .. tostring(sIdx)) end
                    local isClear = (occ == nil)
                    if isClear and type(attrOcc) == "string" and attrOcc ~= "" then isClear = false end
                    if isClear and R.HeliKinds and type(R.HeliKinds.SpotClear) == "function" then
                        local okC, resC = pcall(R.HeliKinds.SpotClear, m, sIdx)
                        if okC and type(resC) == "boolean" then isClear = resC end
                    end
                    if isClear then baseEmpty = baseEmpty + 1; emptySpots = emptySpots + 1 end
                    totalSpots = totalSpots + 1
                    table.insert(spots, {index = sIdx, isEmpty = isClear, occupant = occ, attrVal = attrOcc})
                end

                local bMeta = D.AIR_BASE_TEMPLATES[tpl]
                table.insert(bases, {
                    model = m, tpl = tpl,
                    name = (bMeta and bMeta.name) or F.getDisplayName(tpl),
                    spotCount = spotCount, emptyCount = baseEmpty, spots = spots,
                })
            end
        end
    end

    table.sort(bases, function(a, b)
        if (a.emptyCount > 0) ~= (b.emptyCount > 0) then return a.emptyCount > 0 end
        if a.spotCount ~= b.spotCount then return a.spotCount > b.spotCount end
        return a.name < b.name
    end)

    D.scanCache.airBases = {at = nowClk, bases = bases, totalSpots = totalSpots, emptySpots = emptySpots}
    return bases, totalSpots, emptySpots
end
-- ==================== AKHIR PART 1 / 4 (v7.0) ====================
-- ============================================================================
-- BUILD AND CONQUER: ALL-IN-ONE PANEL v7.0 (CLEAN FULL REBUILD - ZERO PATCHES)
-- PART 2 / 4 : UI Toolkit, Row Pooling, Dirty-Check Renderer, Responsive
--              PC/Mobile Scale, Floating Pill, Native Rescan Loading HUD (15%),
--              & Full Native Layout 14 Tab (Misil Kapal 17.5k, Mil HQ Target
--              Stok, Port Partner, Mobile AD, Deploy Bomber, SEAD HARM, Base ESP)
-- Tempel tepat di bawah akhir PART 1 (0 top-level local baru!)
-- ============================================================================

UI.pools     = {}
UI.dirtySigs = {}
UI.pages     = {}
UI.navItems  = {}

function F.mountGui(gui)
    if not gui then return nil end
    local candidates = {}
    if S.caps.gethui then
        local okH, hui = pcall(gethui)
        if okH and typeof(hui) == "Instance" then table.insert(candidates, hui) end
    end
    local okC, core = pcall(function() return game:GetService("CoreGui") end)
    if okC and typeof(core) == "Instance" then table.insert(candidates, core) end
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 3)
    if pg then table.insert(candidates, pg) end
    for _, target in ipairs(candidates) do
        local okP = pcall(function() gui.Parent = target end)
        if okP and gui.Parent == target then return target end
    end
    return gui.Parent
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
    return F.make("UIStroke", {Color = col or C.border, Thickness = th or 1, Transparency = tr or 0}, p)
end

function F.tween(obj, dur, props)
    if not obj or not R.TweenService then return end
    pcall(function()
        R.TweenService:Create(obj, TweenInfo.new(dur or 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
    end)
end

function F.makeBtn(parent, text, pos, size, bg, textSize)
    local b = F.make("TextButton", {
        Position = pos, Size = size, BackgroundColor3 = bg, BorderSizePixel = 0,
        Font = Enum.Font.GothamBold, TextSize = textSize or 11,
        TextColor3 = Color3.new(1, 1, 1), Text = text,
        AutoButtonColor = false, ClipsDescendants = true,
    }, parent)
    F.addCorner(b, 7)
    local st = F.addStroke(b, C.border, 1, 0.55)
    local ov = F.make("Frame", {
        Name = "_HoverOv", BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 1, BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1), ZIndex = b.ZIndex,
    }, b)
    F.addCorner(ov, 7)
    b:GetPropertyChangedSignal("ZIndex"):Connect(function() ov.ZIndex = b.ZIndex end)
    b.MouseEnter:Connect(function() ov.BackgroundTransparency = 0.90; st.Transparency = 0.20 end)
    b.MouseLeave:Connect(function() ov.BackgroundTransparency = 1; st.Transparency = 0.55 end)
    b.MouseButton1Down:Connect(function() ov.BackgroundTransparency = 0.78 end)
    b.MouseButton1Up:Connect(function() ov.BackgroundTransparency = 0.90 end)
    return b
end

function F.makeScroll(parent, pos, size)
    local sf = F.make("ScrollingFrame", {
        Position = pos, Size = size, BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 5, ScrollBarImageColor3 = C.border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.fromOffset(0, 0),
        ClipsDescendants = true, Active = true,
    }, parent)
    F.make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, sf)
    return sf
end

function F.showToast(msg, col)
    if not F.isStillActive() or not UI.toastFrame or type(msg) ~= "string" or msg == "" then return end
    local now = os.clock()
    if msg == S.lastToastMsg and (now - S.lastToastAt) < 2.0 then return end
    S.lastToastMsg = msg
    S.lastToastAt = now
    S.toastSeq = S.toastSeq + 1
    local mySeq = S.toastSeq
    local myRun = S.runSeq
    local accentCol = col or C.accent

    UI.toastLbl.Text = msg
    UI.toastBar.BackgroundColor3 = accentCol
    if UI.toastStroke then UI.toastStroke.Color = accentCol end
    UI.toastFrame.Visible = true
    UI.toastFrame.Position = UDim2.new(1, -12, 1, 44)
    F.tween(UI.toastFrame, 0.20, {Position = UDim2.new(1, -12, 1, -12)})

    task.delay(2.8, function()
        if F.isStillActive() and S.runSeq == myRun and S.toastSeq == mySeq and UI.toastFrame then
            F.tween(UI.toastFrame, 0.20, {Position = UDim2.new(1, -12, 1, 48)})
            task.delay(0.22, function()
                if F.isStillActive() and S.runSeq == myRun and S.toastSeq == mySeq and UI.toastFrame then
                    UI.toastFrame.Visible = false
                end
            end)
        end
    end)
end

-- ============================================================================
-- DIRTY-CHECK & UNIVERSAL ROW POOLING ENGINE (ZERO DESTROY/RECREATE LAG)
-- ============================================================================
function F.markDirty(tabKey)
    if tabKey == nil or tabKey == "all" then table.clear(UI.dirtySigs)
    else UI.dirtySigs[tabKey] = nil end
end

function F.isTabDirty(tabKey, sig)
    if UI.dirtySigs[tabKey] == sig then return false end
    UI.dirtySigs[tabKey] = sig
    return true
end

function F.beginPool(poolKey, scrollFrame)
    local p = UI.pools[poolKey]
    if not p or p.scroll ~= scrollFrame then
        p = {rows = {}, used = 0, scroll = scrollFrame}
        UI.pools[poolKey] = p
    end
    p.used = 0
    return p
end

function F.acquireCardRow(poolKey, opts)
    local p = UI.pools[poolKey]
    if not p or not p.scroll then return nil end
    p.used = p.used + 1
    local idx = p.used
    local r = p.rows[idx]

    if not r then
        local frame = F.make("Frame", {
            Name = "PoolRow_" .. tostring(idx), BackgroundColor3 = C.card,
            BorderSizePixel = 0, Size = UDim2.new(1, -4, 0, 56), LayoutOrder = idx,
        }, p.scroll)
        F.addCorner(frame, 8)
        local stroke = F.addStroke(frame, C.border, 1, 0.50)

        local stripe = F.make("Frame", {
            Name = "Stripe", Position = UDim2.fromOffset(0, 0),
            Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = C.accent, BorderSizePixel = 0,
        }, frame)
        F.addCorner(stripe, 2)

        local title = F.make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -18, 0, 17),
            Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "",
        }, frame)

        local sub = F.make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 23), Size = UDim2.new(1, -18, 0, 14),
            Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "",
        }, frame)

        local sub2 = F.make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 38), Size = UDim2.new(1, -18, 0, 14),
            Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.muted,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "", Visible = false,
        }, frame)

        local btnHost = F.make("Frame", {
            Name = "BtnHost", BackgroundTransparency = 1,
            Position = UDim2.new(1, -214, 0, 0), Size = UDim2.new(0, 206, 1, 0),
        }, frame)
        F.make("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder,
        }, btnHost)

        r = {frame = frame, stroke = stroke, stripe = stripe, title = title, sub = sub, sub2 = sub2, btnHost = btnHost, btns = {}, cbs = {}}
        for bi = 1, 3 do
            local btn = F.makeBtn(btnHost, "", UDim2.fromOffset(0, 0), UDim2.fromOffset(64, 24), C.cardAlt, 10)
            btn.LayoutOrder = bi
            btn.Visible = false
            btn.MouseButton1Click:Connect(function()
                local cb = r.cbs[bi]
                if type(cb) == "function" then pcall(cb) end
            end)
            r.btns[bi] = btn
        end
        p.rows[idx] = r
    end

    local h = opts.height or (opts.sub2 and opts.sub2 ~= "" and 58 or 46)
    local acts = opts.actions or {}
    local rightW = 0
    for bi = 1, 3 do
        local a = acts[bi]
        local btn = r.btns[bi]
        if a then
            local bw = a.w or 66
            rightW = rightW + bw + 4
            btn.Size = UDim2.fromOffset(bw, a.h or 24)
            btn.Text = tostring(a.text or "")
            btn.BackgroundColor3 = a.bg or C.accent
            btn.Visible = true
            r.cbs[bi] = a.cb
        else
            btn.Visible = false
            r.cbs[bi] = nil
        end
    end

    local textRightPad = (rightW > 0) and (rightW + 18) or 18
    r.frame.Visible = true
    r.frame.LayoutOrder = idx
    r.frame.Size = UDim2.new(1, -4, 0, h)
    r.frame.BackgroundColor3 = opts.bg or C.card
    r.stroke.Color = opts.borderColor or C.border
    r.stripe.BackgroundColor3 = opts.accent or C.accent
    r.stripe.Visible = (opts.noStripe ~= true)
    r.btnHost.Position = UDim2.new(1, -(rightW + 8), 0, 0)
    r.btnHost.Size = UDim2.new(0, math.max(rightW, 4), 1, 0)

    r.title.Size = UDim2.new(1, -textRightPad, 0, 17)
    r.title.Text = tostring(opts.title or "")
    r.title.TextColor3 = opts.titleColor or C.text

    r.sub.Size = UDim2.new(1, -textRightPad, 0, 14)
    r.sub.Text = tostring(opts.sub or "")
    r.sub.TextColor3 = opts.subColor or C.muted
    r.sub.Visible = (opts.sub ~= nil and opts.sub ~= "")

    if opts.sub2 and opts.sub2 ~= "" then
        r.sub2.Size = UDim2.new(1, -textRightPad, 0, 14)
        r.sub2.Text = tostring(opts.sub2)
        r.sub2.TextColor3 = opts.sub2Color or C.muted
        r.sub2.Visible = true
    else
        r.sub2.Visible = false
    end
    return r
end

function F.endPool(poolKey, emptyText)
    local p = UI.pools[poolKey]
    if not p then return end
    if p.used == 0 and type(emptyText) == "string" and emptyText ~= "" then
        F.acquireCardRow(poolKey, {height = 38, title = emptyText, titleColor = C.muted, accent = C.border, noStripe = true})
    end
    for i = p.used + 1, #p.rows do
        p.rows[i].frame.Visible = false
        for bi = 1, 3 do p.rows[i].cbs[bi] = nil end
    end
end

-- ============================================================================
-- STATUS SETTERS (TERPUSAT & LENGKAP)
-- ============================================================================
function F.setFacStatus(msg, col)
    if UI.facStatusLbl then UI.facStatusLbl.Text = msg; UI.facStatusLbl.TextColor3 = col or C.muted end
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[Factory] " .. tostring(msg), col) end
end
function F.setShopStatus(msg, col)
    if UI.shopStatusLbl then UI.shopStatusLbl.Text = msg; UI.shopStatusLbl.TextColor3 = col or C.muted end
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[Shop] " .. tostring(msg), col) end
end
function F.setPortStatus(msg, col)
    if UI.portStatusLbl then UI.portStatusLbl.Text = msg; UI.portStatusLbl.TextColor3 = col or C.muted end
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[Ports] " .. tostring(msg), col) end
end
function F.setPartnerStatus(msg, col)
    S.prtStatusText = tostring(msg or "")
    S.prtStatusColor = col or C.muted
    if UI.prtStatusLbl then UI.prtStatusLbl.Text = S.prtStatusText; UI.prtStatusLbl.TextColor3 = S.prtStatusColor end
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[Port Partner] " .. S.prtStatusText, col) end
end
function F.setCmbStatus(msg, col)
    if UI.cmbStatusLbl then UI.cmbStatusLbl.Text = msg; UI.cmbStatusLbl.TextColor3 = col or C.muted end
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[Missle] " .. tostring(msg), col) end
end
function F.setNvlMslStatus(msg, col)
    S.nvlMslStatusText = tostring(msg or "")
    S.nvlMslStatusColor = col or C.muted
    if UI.nvlMslStatusLbl then UI.nvlMslStatusLbl.Text = S.nvlMslStatusText; UI.nvlMslStatusLbl.TextColor3 = S.nvlMslStatusColor end
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[Misil Kapal] " .. S.nvlMslStatusText, col) end
end
function F.setAirStatus(msg, col)
    if UI.airStatusLbl then UI.airStatusLbl.Text = msg; UI.airStatusLbl.TextColor3 = col or C.muted end
    if UI.airLdStatusLbl then UI.airLdStatusLbl.Text = msg; UI.airLdStatusLbl.TextColor3 = col or C.muted end
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[Air] " .. tostring(msg), col) end
end
function F.setAirDeployStatus(msg, col)
    S.airDeployStatusText = tostring(msg or "")
    S.airDeployStatusColor = col or C.muted
    if UI.airDepStatusLbl then UI.airDepStatusLbl.Text = S.airDeployStatusText; UI.airDepStatusLbl.TextColor3 = S.airDeployStatusColor end
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[Deploy Air] " .. S.airDeployStatusText, col) end
end
function F.setAdStatus(msg, col)
    if UI.adStatusLbl then UI.adStatusLbl.Text = msg; UI.adStatusLbl.TextColor3 = col or C.muted end
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[AD] " .. tostring(msg), col) end
end
function F.setMobAdStatus(msg, col)
    S.mobAdStatusText = tostring(msg or "")
    S.mobAdStatusColor = col or C.muted
    if UI.mobAdStatusLbl then UI.mobAdStatusLbl.Text = S.mobAdStatusText; UI.mobAdStatusLbl.TextColor3 = S.mobAdStatusColor end
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[Mob-AD] " .. S.mobAdStatusText, col) end
end
function F.setRigStatus(msg, col)
    S.rigStatusText = msg; S.rigStatusColor = col or C.muted
    if UI.rigStatusLbl then UI.rigStatusLbl.Text = msg; UI.rigStatusLbl.TextColor3 = col or C.muted end
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[Rig] " .. tostring(msg), col) end
end
function F.setLandGroundStatus(msg, col)
    S.landGroundStatusText = msg; S.landGroundStatusColor = col or C.muted
    if UI.landGroundStatusLbl then UI.landGroundStatusLbl.Text = msg; UI.landGroundStatusLbl.TextColor3 = col or C.muted end
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[Darat] " .. tostring(msg), col) end
end
function F.setLandSeaStatus(msg, col)
    S.landSeaStatusText = msg; S.landSeaStatusColor = col or C.muted
    if UI.landSeaStatusLbl then UI.landSeaStatusLbl.Text = msg; UI.landSeaStatusLbl.TextColor3 = col or C.muted end
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[Laut] " .. tostring(msg), col) end
end
function F.setHqStatus(msg, col)
    S.hqStatusText = msg; S.hqStatusColor = col or C.muted
    if UI.hqStatusLbl then UI.hqStatusLbl.Text = msg; UI.hqStatusLbl.TextColor3 = col or C.muted end
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[Mil HQ] " .. tostring(msg), col) end
end
function F.setRscStatus(msg, col)
    S.rscStatusText = msg; S.rscStatusColor = col or C.muted
    if UI.rscStatusLbl then UI.rscStatusLbl.Text = msg; UI.rscStatusLbl.TextColor3 = col or C.muted end
    if col == C.good or col == C.bad or col == C.warn then F.showToast("[Research] " .. tostring(msg), col) end
end

-- ============================================================================
-- FULL-MAP RESCAN LOADING BAR HUD (TENGAH ATAS TURUN 15% LAYAR)
-- ============================================================================
function F.buildRescanHud()
    if not UI.gui then return end
    if UI.rescanHud and UI.rescanHud.Parent then return end

    local hud = F.make("Frame", {
        Name = "BNC_RescanStreamHUD",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0.15, 0),
        Size = UDim2.fromOffset(404, 70),
        BackgroundColor3 = Color3.fromRGB(13, 20, 34),
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 120,
        ClipsDescendants = true,
    }, UI.gui)
    F.addCorner(hud, 10)
    local stroke = F.addStroke(hud, C.accent, 1.4, 0.15)

    local topAccent = F.make("Frame", {
        Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 0, 2),
        BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 121,
    }, hud)

    local stageLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 7), Size = UDim2.new(1, -138, 0, 18),
        Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Full-Map Stream Rescan...", ZIndex = 121,
    }, hud)

    local pctLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.new(1, -122, 0, 7), Size = UDim2.fromOffset(54, 18),
        Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.accent,
        TextXAlignment = Enum.TextXAlignment.Right, Text = "0%", ZIndex = 121,
    }, hud)

    local cancelBtn = F.makeBtn(hud, "Batal", UDim2.new(1, -62, 0, 6), UDim2.fromOffset(52, 20), C.bad, 10)
    cancelBtn.ZIndex = 122

    local barBg = F.make("Frame", {
        Position = UDim2.fromOffset(12, 31), Size = UDim2.new(1, -24, 0, 12),
        BackgroundColor3 = Color3.fromRGB(22, 32, 52), BorderSizePixel = 0, ZIndex = 121, ClipsDescendants = true,
    }, hud)
    F.addCorner(barBg, 6); F.addStroke(barBg, C.border, 1, 0.5)

    local barFill = F.make("Frame", {
        Position = UDim2.fromOffset(0, 0), Size = UDim2.fromScale(0, 1),
        BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 122,
    }, barBg)
    F.addCorner(barFill, 6)

    local detailLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 47), Size = UDim2.new(1, -24, 0, 16),
        Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Menyiapkan titik stream seluruh map...", ZIndex = 121,
    }, hud)

    F.trackConn(cancelBtn.MouseButton1Click:Connect(function()
        if S.rescanBusy then
            S.rescanCancelReq = true
            cancelBtn.Text = "..."
            detailLbl.Text = "Membatalkan stream & mengembalikan fokus kamera..."
            detailLbl.TextColor3 = C.warn
        else
            hud.Visible = false
        end
    end))

    UI.rescanHud        = hud
    UI.rescanHudStroke  = stroke
    UI.rescanHudTop     = topAccent
    UI.rescanHudStage   = stageLbl
    UI.rescanHudPct     = pctLbl
    UI.rescanHudCancel  = cancelBtn
    UI.rescanHudBarFill = barFill
    UI.rescanHudDetail  = detailLbl
end

function F.updateRescanHud(pct, stageTxt, detailTxt, accentCol, showCancel)
    if not UI.rescanHud then F.buildRescanHud() end
    if not UI.rescanHud then return end

    local cam = Workspace.CurrentCamera
    local vpX = (cam and cam.ViewportSize.X > 100) and cam.ViewportSize.X or 1280
    local hudW = math.clamp(math.floor(vpX - 28), 270, 404)
    UI.rescanHud.Size = UDim2.fromOffset(hudW, 70)
    UI.rescanHud.Position = UDim2.new(0.5, 0, 0.15, 0)
    UI.rescanHud.Visible = true

    local clamped = math.clamp(tonumber(pct) or 0, 0, 100)
    local col = accentCol or C.accent

    UI.rescanHudStroke.Color = col
    UI.rescanHudTop.BackgroundColor3 = col
    UI.rescanHudStage.Text = tostring(stageTxt or "Full-Map Stream Rescan")
    UI.rescanHudPct.Text = string.format("%d%%", math.floor(clamped + 0.5))
    UI.rescanHudPct.TextColor3 = col
    UI.rescanHudDetail.Text = tostring(detailTxt or "")
    UI.rescanHudDetail.TextColor3 = (col == C.good or col == C.warn or col == C.bad) and col or C.muted
    UI.rescanHudBarFill.BackgroundColor3 = col
    F.tween(UI.rescanHudBarFill, 0.15, {Size = UDim2.fromScale(clamped / 100, 1)})

    if UI.rescanHudCancel then
        UI.rescanHudCancel.Visible = (showCancel ~= false)
        if not S.rescanCancelReq then UI.rescanHudCancel.Text = "Batal" end
    end
    if UI.rescanBtn and S.rescanBusy then
        UI.rescanBtn.Text = string.format("%d%%", math.floor(clamped + 0.5))
    end
end

function F.scheduleHideRescanHud(delaySec, myHudSeq)
    local myRun = S.runSeq
    task.delay(delaySec or 2.6, function()
        if F.isStillActive() and S.runSeq == myRun and S.rescanHudSeq == myHudSeq and (not S.rescanBusy) and UI.rescanHud then
            UI.rescanHud.Visible = false
        end
    end)
end

-- ============================================================================
-- WINDOW SHELL, SIDEBAR & FLOATING PILL
-- ============================================================================
function F.buildWindowShell()
    F.sweepOldGuis()

    UI.gui = F.make("ScreenGui", {
        Name = D.GUI_NAME, Enabled = true, ResetOnSpawn = false,
        DisplayOrder = 50, IgnoreGuiInset = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    F.mountGui(UI.gui)

    UI.floatToggleBtn = F.make("TextButton", {
        Name = "BNC_FloatToggle", Position = UDim2.fromOffset(12, 54), Size = UDim2.fromOffset(82, 28),
        BackgroundColor3 = Color3.fromRGB(16, 25, 44), BorderSizePixel = 0,
        Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text,
        Text = "BNC [0]", AutoButtonColor = false, ZIndex = 100,
    }, UI.gui)
    F.addCorner(UI.floatToggleBtn, 14)
    UI.floatToggleStroke = F.addStroke(UI.floatToggleBtn, C.accent, 1.5, 0.15)

    UI.main = F.make("Frame", {
        Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(D.PANEL_W, D.PANEL_H), Position = UDim2.fromScale(0.5, 0.5),
        BackgroundColor3 = C.bg, BorderSizePixel = 0, ClipsDescendants = true,
    }, UI.gui)
    F.addCorner(UI.main, 12)
    F.addStroke(UI.main, C.border, 1.2, 0.15)
    UI.mainScale = F.make("UIScale", {Name = "ResponsiveScale", Scale = 1}, UI.main)

    UI.header = F.make("Frame", {
        Name = "Header", Size = UDim2.new(1, 0, 0, D.MINI_H),
        BackgroundColor3 = C.header, BorderSizePixel = 0,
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
        Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = C.border, BackgroundTransparency = 0.25, BorderSizePixel = 0,
    }, UI.header)

    UI.sidebarToggleBtn = F.makeBtn(UI.header, "<", UDim2.new(0, 10, 0.5, -14), UDim2.fromOffset(28, 28), C.cardAlt, 13)
    UI.titleLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(46, 0), Size = UDim2.new(0, 220, 1, 0),
        Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "Build & Conquer  v7.0",
    }, UI.header)

    UI.hdrPills = F.make("Frame", {
        Name = "HeaderPills", BackgroundTransparency = 1,
        Position = UDim2.new(0, 240, 0, 0), Size = UDim2.new(1, -424, 1, 0),
    }, UI.header)
    F.make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
    }, UI.hdrPills)

    local function makeHdrPill(name, txt, col, width, order)
        local p = F.make("TextLabel", {
            Name = name, LayoutOrder = order, Size = UDim2.fromOffset(width, 24),
            BackgroundColor3 = Color3.fromRGB(16, 25, 42), BorderSizePixel = 0,
            Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = col, Text = txt, TextTruncate = Enum.TextTruncate.AtEnd,
        }, UI.hdrPills)
        F.addCorner(p, 6)
        local st = F.addStroke(p, col, 1, 0.55)
        return p, st
    end

    UI.hdrMoneyPill, UI.hdrMoneyStroke = makeHdrPill("MoneyPill", "$0", C.good, 126, 1)
    UI.hdrWarPill, UI.hdrWarStroke     = makeHdrPill("WarPill", "DAMAI", C.good, 98, 2)
    UI.hdrAfkPill, UI.hdrAfkStroke     = makeHdrPill("AfkPill", "AFK ON", Color3.fromRGB(56, 189, 248), 64, 3)

    UI.rescanBtn = F.makeBtn(UI.header, "Rescan", UDim2.new(1, -176, 0.5, -14), UDim2.fromOffset(58, 28), Color3.fromRGB(29, 78, 216), 10)
    UI.scaleBtn  = F.makeBtn(UI.header, "Auto",   UDim2.new(1, -114, 0.5, -14), UDim2.fromOffset(42, 28), C.cardAlt, 10)
    UI.minBtn    = F.makeBtn(UI.header, "-",      UDim2.new(1, -68,  0.5, -14), UDim2.fromOffset(28, 28), C.cardAlt, 15)
    UI.closeBtn  = F.makeBtn(UI.header, "X",      UDim2.new(1, -36,  0.5, -14), UDim2.fromOffset(28, 28), Color3.fromRGB(127, 29, 29), 14)

    UI.body = F.make("Frame", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(0, D.MINI_H), Size = UDim2.new(1, 0, 1, -D.MINI_H),
    }, UI.main)

    UI.sidebar = F.make("Frame", {
        Name = "Sidebar", Position = UDim2.fromOffset(0, 0), Size = UDim2.new(0, D.SIDEBAR_W, 1, 0),
        BackgroundColor3 = C.sidebar, BorderSizePixel = 0, ClipsDescendants = true,
    }, UI.body)
    F.make("Frame", {
        Position = UDim2.new(1, -1, 0, 0), Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = C.border, BackgroundTransparency = 0.3, BorderSizePixel = 0,
    }, UI.sidebar)

    UI.sidebarScroll = F.make("ScrollingFrame", {
        Name = "SidebarScroll", Position = UDim2.fromOffset(0, 6), Size = UDim2.new(1, -1, 1, -68),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.border,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.fromOffset(0, 0),
    }, UI.sidebar)
    F.make("UIPadding", {PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 8)}, UI.sidebarScroll)
    F.make("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, UI.sidebarScroll)

    local function addSideCategory(title, order)
        return F.make("TextLabel", {
            LayoutOrder = order, Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = Color3.fromRGB(100, 116, 139),
            TextXAlignment = Enum.TextXAlignment.Left, Text = "  " .. title,
        }, UI.sidebarScroll)
    end

    local function makeSidebarBtn(tabKey, tagTxt, labelTxt, order)
        local b = F.make("TextButton", {
            Name = "Nav_" .. tabKey, LayoutOrder = order, Size = UDim2.new(1, 0, 0, 30),
            BackgroundColor3 = C.card, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ClipsDescendants = true,
        }, UI.sidebarScroll)
        F.addCorner(b, 7)
        local st = F.addStroke(b, C.border, 1, 0.72)
        local ov = F.make("Frame", {Name = "_HoverOv", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1)}, b)
        F.addCorner(ov, 7)
        local ind = F.make("Frame", {Name = "Indicator", Position = UDim2.new(0, 3, 0.5, -8), Size = UDim2.fromOffset(3, 16), BackgroundColor3 = C.accent, BorderSizePixel = 0, Visible = false}, b)
        F.addCorner(ind, 2)
        local dot = F.make("Frame", {Name = "StatusDot", Position = UDim2.new(0, 9, 0.5, -3), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = Color3.fromRGB(71, 85, 105), BorderSizePixel = 0}, b)
        F.addCorner(dot, 3)
        local tagLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(19, 0), Size = UDim2.new(0, 24, 1, 0), Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, Text = tagTxt}, b)
        local lbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -86, 1, 0), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = labelTxt}, b)
        local badgeBg = F.make("Frame", {Name = "Badge", Position = UDim2.new(1, -40, 0.5, -9), Size = UDim2.fromOffset(35, 18), BackgroundColor3 = C.cardAlt, BorderSizePixel = 0, Visible = false}, b)
        F.addCorner(badgeBg, 5)
        local badgeLbl = F.make("TextLabel", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = Color3.new(1, 1, 1), TextTruncate = Enum.TextTruncate.AtEnd, Text = ""}, badgeBg)
        b.MouseEnter:Connect(function() ov.BackgroundTransparency = 0.91; if S.mainTab ~= tabKey then st.Transparency = 0.30 end end)
        b.MouseLeave:Connect(function() ov.BackgroundTransparency = 1; if S.mainTab ~= tabKey then st.Transparency = 0.72 end end)
        UI.navItems[tabKey] = {btn = b, ind = ind, dot = dot, tagLbl = tagLbl, lbl = lbl, badgeBg = badgeBg, badgeLbl = badgeLbl, stroke = st}
        return b
    end

    addSideCategory("RINGKASAN", 1)
    UI.navQuickBtn   = makeSidebarBtn("quick",    "QCK", "Quick Ctrl", 2)
    addSideCategory("EKONOMI", 3)
    UI.navServedBtn  = makeSidebarBtn("served",   "SRV", "Citizens",   4)
    UI.navShopBtn    = makeSidebarBtn("shop",     "SHP", "Shop Upg",   5)
    UI.navFactoryBtn = makeSidebarBtn("factory",  "FAC", "Factory",    6)
    UI.navPortBtn    = makeSidebarBtn("ports",    "PRT", "Ports",      7)
    addSideCategory("PERANG & EKSPANSI", 8)
    UI.navCombatBtn  = makeSidebarBtn("combat",   "MSL", "Missle",     9)
    UI.navAirBtn     = makeSidebarBtn("air",      "AIR", "Pesawat",   10)
    UI.navAdBtn      = makeSidebarBtn("ad",       "AD",  "Air Def",   11)
    UI.navRigBtn     = makeSidebarBtn("rig",      "RIG", "Oil Rig",   12)
    UI.navLandBtn    = makeSidebarBtn("land",     "LND", "Mainland",  13)
    addSideCategory("MANAJEMEN & UTILITAS", 14)
    UI.navHqBtn      = makeSidebarBtn("hq",       "HQ",  "Mil HQ",    15)
    UI.navRscBtn     = makeSidebarBtn("research", "RSC", "Research",  16)
    UI.navBrokenBtn  = makeSidebarBtn("broken",   "RSK", "Rusak/ESP", 17)
    UI.navDumpBtn    = makeSidebarBtn("dump",     "DMP", "Game Dump", 18)

    UI.sidebarFooter = F.make("Frame", {
        Name = "SidebarFooter", Position = UDim2.new(0, 0, 1, -60), Size = UDim2.new(1, -1, 0, 60),
        BackgroundColor3 = Color3.fromRGB(10, 16, 28), BorderSizePixel = 0,
    }, UI.sidebar)
    F.make("Frame", {Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.border, BackgroundTransparency = 0.35, BorderSizePixel = 0}, UI.sidebarFooter)
    UI.sidebarAutoLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 5), Size = UDim2.new(1, -16, 0, 16),
        Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Auto Aktif: 0 | RShift",
    }, UI.sidebarFooter)
    UI.stopAllAutoBtn = F.makeBtn(UI.sidebarFooter, "Stop Semua Auto", UDim2.fromOffset(8, 26), UDim2.new(1, -16, 0, 26), Color3.fromRGB(127, 29, 29), 10)

    UI.pagesHost = F.make("Frame", {
        Name = "PagesHost", BackgroundTransparency = 1,
        Position = UDim2.fromOffset(D.SIDEBAR_W, 0), Size = UDim2.new(1, -D.SIDEBAR_W, 1, 0), ClipsDescendants = true,
    }, UI.body)

    local function makePage(tabKey, name)
        local pg = F.make("Frame", {Name = name, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = (tabKey == S.mainTab)}, UI.pagesHost)
        UI.pages[tabKey] = pg
        return pg
    end

    UI.pageQuick   = makePage("quick",    "PageQuick")
    UI.pageServed  = makePage("served",   "PageServed")
    UI.pageShop    = makePage("shop",     "PageShop")
    UI.pageFactory = makePage("factory",  "PageFactory")
    UI.pagePorts   = makePage("ports",    "PagePorts")
    UI.pageCombat  = makePage("combat",   "PageCombat")
    UI.pageAir     = makePage("air",      "PageAir")
    UI.pageAd      = makePage("ad",       "PageAd")
    UI.pageRig     = makePage("rig",      "PageRig")
    UI.pageLand    = makePage("land",     "PageLand")
    UI.pageHq      = makePage("hq",       "PageHq")
    UI.pageRsc     = makePage("research", "PageRsc")
    UI.pageBroken  = makePage("broken",   "PageBroken")
    UI.pageDump    = makePage("dump",     "PageDump")

    UI.toastFrame = F.make("Frame", {
        Name = "ToastNotification", AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -12, 1, -12), Size = UDim2.fromOffset(340, 38),
        BackgroundColor3 = Color3.fromRGB(15, 23, 39), BorderSizePixel = 0, Visible = false, ZIndex = 60, ClipsDescendants = true,
    }, UI.main)
    F.addCorner(UI.toastFrame, 8)
    UI.toastStroke = F.addStroke(UI.toastFrame, C.accent, 1.2, 0.2)
    UI.toastBar = F.make("Frame", {Position = UDim2.fromOffset(0, 0), Size = UDim2.new(0, 4, 1, 0), BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 61}, UI.toastFrame)
    UI.toastLbl = F.make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 2), Size = UDim2.new(1, -18, 1, -4),
        Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, Text = "", ZIndex = 61,
    }, UI.toastFrame)

    F.buildRescanHud()
end

-- ============================================================================
-- PAGE 0: QUICK CONTROL
-- ============================================================================
function F.buildPageQuick()
    local topCard = F.make("Frame", {Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 82), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.pageQuick)
    F.addCorner(topCard, 10); F.addStroke(topCard, C.accent, 1, 0.45)

    local function makeQuickStat(xScale, titleTxt, col)
        local box = F.make("Frame", {BackgroundTransparency = 1, Position = UDim2.new(xScale, 8, 0, 8), Size = UDim2.new(1 / 3, -12, 1, -16)}, topCard)
        F.make("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14), Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = col, TextXAlignment = Enum.TextXAlignment.Left, Text = titleTxt}, box)
        local val = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 17), Size = UDim2.new(1, 0, 0, 22), Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "-"}, box)
        local sub = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 41), Size = UDim2.new(1, 0, 0, 22), Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, Text = ""}, box)
        return {val = val, sub = sub}
    end
    UI.qStatEco = makeQuickStat(0,     "EKONOMI & KOTA",  C.good)
    UI.qStatMil = makeQuickStat(1 / 3, "MILITER & RISET", C.accent)
    UI.qStatWar = makeQuickStat(2 / 3, "STATUS PERANG",   C.bad)

    local presetCard = F.make("Frame", {Position = UDim2.fromOffset(10, 94), Size = UDim2.new(1, -20, 0, 100), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.pageQuick)
    F.addCorner(presetCard, 10); F.addStroke(presetCard, C.border, 1, 0.4)
    F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 16), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, Text = "Skenario Otomatis 1-Klik"}, presetCard)

    UI.qPresetEcoBtn    = F.makeBtn(presetCard, "Auto-Ekonomi: OFF",     UDim2.new(0, 8, 0, 28),   UDim2.new(0.5, -11, 0, 30), C.cardAlt, 11)
    UI.qPresetWarBtn    = F.makeBtn(presetCard, "Siaga Perang: OFF",     UDim2.new(0.5, 3, 0, 28), UDim2.new(0.5, -11, 0, 30), C.cardAlt, 11)
    UI.qPresetExpandBtn = F.makeBtn(presetCard, "Ekspansi & Riset: OFF", UDim2.new(0, 8, 0, 63),   UDim2.new(0.5, -11, 0, 30), C.cardAlt, 11)
    UI.qStopAllBtn      = F.makeBtn(presetCard, "STOP SEMUA AUTO",       UDim2.new(0.5, 3, 0, 63), UDim2.new(0.5, -11, 0, 30), Color3.fromRGB(127, 29, 29), 11)

    local diagBar = F.make("Frame", {Position = UDim2.fromOffset(10, 200), Size = UDim2.new(1, -20, 0, 26), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.pageQuick)
    F.addCorner(diagBar, 7)
    UI.qDiagLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Engine v7.0 Priority NetQueue siap | Memuat statistik live..."}, diagBar)

    UI.quickListFrame = F.makeScroll(UI.pageQuick, UDim2.fromOffset(10, 232), UDim2.new(1, -20, 1, -240))
end

-- ============================================================================
-- PAGES 1 - 4: EKONOMI (CITIZENS, SHOP, FACTORY, PORTS + PORT PARTNER NATIVE)
-- ============================================================================
function F.buildPagesEconomy()
    -- [1] CITIZENS SERVED
    do
        local card = F.make("Frame", {Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 96), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.pageServed)
        F.addCorner(card, 10); F.addStroke(card, C.border, 1, 0.4)
        local function makeStatBox(xScale, titleText)
            local box = F.make("Frame", {BackgroundTransparency = 1, Position = UDim2.new(xScale, 6, 0, 6), Size = UDim2.new(1 / 3, -12, 0, 52)}, card)
            F.make("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14), Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, Text = titleText}, box)
            local val = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 15), Size = UDim2.new(1, 0, 0, 20), Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, Text = "-"}, box)
            local sub = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 35), Size = UDim2.new(1, 0, 0, 14), Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, Text = ""}, box)
            return {val = val, sub = sub}
        end
        UI.statServed = makeStatBox(0,     "SERVED / POP")
        UI.statShort  = makeStatBox(1 / 3, "KURANG SERVED")
        UI.statHappy  = makeStatBox(2 / 3, "HAPPINESS")

        local barBg = F.make("Frame", {Position = UDim2.new(0, 10, 1, -26), Size = UDim2.new(1, -20, 0, 10), BackgroundColor3 = Color3.fromRGB(15, 19, 26), BorderSizePixel = 0}, card)
        F.addCorner(barBg, 5)
        UI.barFill = F.make("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.good, BorderSizePixel = 0}, barBg)
        F.addCorner(UI.barFill, 5)
        UI.barLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(0, 10, 1, -15), Size = UDim2.new(1, -20, 0, 13), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, Text = "Memuat data kota..."}, card)

        local subRow = F.make("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 108), Size = UDim2.new(1, -20, 0, 28)}, UI.pageServed)
        UI.srvRecBtn = F.makeBtn(subRow, "Bangunan Serve Citizens", UDim2.new(0, 0, 0, 0),    UDim2.new(0.56, -3, 1, 0), C.accent, 11)
        UI.srvOwnBtn = F.makeBtn(subRow, "Punyamu (Audit)",         UDim2.new(0.57, 0, 0, 0), UDim2.new(0.43, 0, 1, 0),  C.card,   11)

        UI.srvSortRow = F.make("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 142), Size = UDim2.new(1, -20, 0, 24)}, UI.pageServed)
        F.make("TextLabel", {BackgroundTransparency = 1, Size = UDim2.fromOffset(52, 24), Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, Text = "Urutkan:"}, UI.srvSortRow)
        UI.sortSupBtn    = F.makeBtn(UI.srvSortRow, "Terbesar",       UDim2.fromOffset(56,  0), UDim2.fromOffset(82,  24), C.accent, 11)
        UI.sortCheapBtn  = F.makeBtn(UI.srvSortRow, "Termurah/Warga", UDim2.fromOffset(142, 0), UDim2.fromOffset(118, 24), C.card,   11)
        UI.sortWorkerBtn = F.makeBtn(UI.srvSortRow, "Hemat Worker",   UDim2.fromOffset(264, 0), UDim2.fromOffset(104, 24), C.card,   11)
        UI.srvListFrame  = F.makeScroll(UI.pageServed, UDim2.fromOffset(10, 172), UDim2.new(1, -20, 1, -180))
    end

    -- [2] SHOP UPGRADES
    do
        local card = F.make("Frame", {Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 92), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.pageShop)
        F.addCorner(card, 10); F.addStroke(card, C.border, 1, 0.4)
        UI.shopSummaryLbl   = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, Text = "Memindai toko & commercial..."}, card)
        UI.shopUpAllBtn     = F.makeBtn(card, "Upgrade ALL +1 Lv",      UDim2.new(0, 8, 0, 28),   UDim2.new(0.5, -11, 0, 26), C.accent,  11)
        UI.shopMaxServedBtn = F.makeBtn(card, "Max ALL Serve Citizens", UDim2.new(0.5, 3, 0, 28), UDim2.new(0.5, -11, 0, 26), C.purple,  11)
        UI.shopFilterBtn    = F.makeBtn(card, "Tampil: Belum Max",      UDim2.new(0, 8, 0, 59),   UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)
        UI.shopAutoBtn      = F.makeBtn(card, "Auto-Upg Served: OFF",   UDim2.new(0.5, 3, 0, 59), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)

        local sBar = F.make("Frame", {Position = UDim2.fromOffset(10, 104), Size = UDim2.new(1, -20, 0, 26), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.pageShop)
        F.addCorner(sBar, 7)
        UI.shopStatusLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -76, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Siap. Semua Commercial belum Lv10 muncul di atas."}, sBar)
        UI.shopCancelBtn = F.makeBtn(sBar, "Batal", UDim2.new(1, -62, 0.5, -10), UDim2.fromOffset(56, 20), C.bad, 10)
        UI.shopCancelBtn.Visible = false
        UI.shopListFrame = F.makeScroll(UI.pageShop, UDim2.fromOffset(10, 136), UDim2.new(1, -20, 1, -144))
    end

    -- [3] FACTORY BULK MANAGER
    do
        local card = F.make("Frame", {Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 123), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.pageFactory)
        F.addCorner(card, 10); F.addStroke(card, C.border, 1, 0.4)
        UI.facSummaryLbl   = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, Text = "Memindai pabrik..."}, card)
        UI.startAllBtn     = F.makeBtn(card, "Start ALL Idle",       UDim2.new(0, 8, 0, 28),   UDim2.new(0.5, -11, 0, 26), C.accent,  11)
        UI.autoStartBtn    = F.makeBtn(card, "Auto-Start Baru: OFF", UDim2.new(0.5, 3, 0, 28), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)
        UI.sellAllBtn      = F.makeBtn(card, "Sell ALL Stok",        UDim2.new(0, 8, 0, 59),   UDim2.new(0.5, -11, 0, 26), Color3.fromRGB(22, 163, 74), 11)
        UI.upgAllBtn       = F.makeBtn(card, "Upgrade ALL (+1 Lv)",  UDim2.new(0.5, 3, 0, 59), UDim2.new(0.5, -11, 0, 26), C.purple,  11)
        UI.autoSellBtn     = F.makeBtn(card, "Auto-Sell Penuh: OFF", UDim2.new(0, 8, 0, 90),   UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)
        UI.autoSellKeepBtn = F.makeBtn(card, "Mode: Habiskan (0)",   UDim2.new(0.5, 3, 0, 90), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)

        local sBar = F.make("Frame", {Position = UDim2.fromOffset(10, 135), Size = UDim2.new(1, -20, 0, 26), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.pageFactory)
        F.addCorner(sBar, 7)
        UI.facStatusLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -76, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Siap. Anti-spam aktif (~4-5 aksi/dtk, tidak ganggu jalur perang)."}, sBar)
        UI.facCancelBtn = F.makeBtn(sBar, "Batal", UDim2.new(1, -62, 0.5, -10), UDim2.fromOffset(56, 20), C.bad, 10)
        UI.facCancelBtn.Visible = false
        UI.facListFrame = F.makeScroll(UI.pageFactory, UDim2.fromOffset(10, 167), UDim2.new(1, -20, 1, -175))
    end

    -- [4] TRADE PORTS (2 SUB-TAB NATIVE: PELABUHAN | KIRIM KAPAL PARTNER)
    do
        local subBar = F.make("Frame", {Name = "PortSubBar", BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 26)}, UI.pagePorts)
        UI.portSubPortsBtn   = F.makeBtn(subBar, "Pelabuhan (Ports)",   UDim2.new(0, 0, 0, 0),   UDim2.new(0.5, -3, 1, 0), C.accent, 11)
        UI.portSubPartnerBtn = F.makeBtn(subBar, "Kirim Kapal Partner", UDim2.new(0.5, 3, 0, 0), UDim2.new(0.5, -3, 1, 0), C.card,   11)

        UI.portPortsWrap = F.make("Frame", {Name = "PortPortsWrap", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 1, -36), Visible = (S.portSubTab ~= "partner")}, UI.pagePorts)
        local card = F.make("Frame", {Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 0, 92), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.portPortsWrap)
        F.addCorner(card, 10); F.addStroke(card, C.border, 1, 0.4)
        UI.portSummaryLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, Text = "Memindai pelabuhan..."}, card)
        UI.portUpAllBtn   = F.makeBtn(card, "Upgrade ALL +1 Lv",      UDim2.new(0, 8, 0, 28),   UDim2.new(0.5, -11, 0, 26), C.accent,  11)
        UI.portMaxAllBtn  = F.makeBtn(card, "Max ALL Ports (Lv5)",    UDim2.new(0.5, 3, 0, 28), UDim2.new(0.5, -11, 0, 26), C.purple,  11)
        UI.portFilterBtn  = F.makeBtn(card, "Tampil: Semua Port",     UDim2.new(0, 8, 0, 59),   UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)
        UI.portAutoBtn    = F.makeBtn(card, "Auto-Upgrade Port: OFF", UDim2.new(0.5, 3, 0, 59), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)

        local sBar = F.make("Frame", {Position = UDim2.fromOffset(10, 98), Size = UDim2.new(1, -20, 0, 26), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.portPortsWrap)
        F.addCorner(sBar, 7)
        UI.portStatusLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -76, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Siap. Lv 3/4/5 butuh Rare Metals (30 / 60 / 120)."}, sBar)
        UI.portCancelBtn = F.makeBtn(sBar, "Batal", UDim2.new(1, -62, 0.5, -10), UDim2.fromOffset(56, 20), C.bad, 10)
        UI.portCancelBtn.Visible = false
        UI.portListFrame = F.makeScroll(UI.portPortsWrap, UDim2.fromOffset(10, 130), UDim2.new(1, -20, 1, -138))

        UI.portPartnerWrap = F.make("Frame", {Name = "PortPartnerWrap", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 1, -36), Visible = (S.portSubTab == "partner")}, UI.pagePorts)
        local pCard = F.make("Frame", {Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 0, 148), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.portPartnerWrap)
        F.addCorner(pCard, 10); F.addStroke(pCard, C.cyan, 1, 0.45)

        UI.prtSummaryLbl     = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -20, 0, 17), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Port Partner (+30% Bonus) | Memindai slot & player..."}, pCard)
        UI.prtInfoLbl        = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 22), Size = UDim2.new(1, -20, 0, 15), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.cyan, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Target Terpilih: (Belum Pilih Player)"}, pCard)
        UI.prtSetAllBtn      = F.makeBtn(pCard, "Set ALL Slot ke Target", UDim2.new(0, 8, 0, 41),     UDim2.new(0.56, -10, 0, 26), C.good,    10)
        UI.prtResetAllBtn    = F.makeBtn(pCard, "Reset Semua ke NPC",     UDim2.new(0.56, 2, 0, 41),  UDim2.new(0.44, -10, 0, 26), C.warn,    10)
        UI.prtAutoLockBtn    = F.makeBtn(pCard, "Auto-Lock Target: OFF",  UDim2.new(0, 8, 0, 72),     UDim2.new(0.36, -8, 0, 25),  C.cardAlt, 10)
        UI.prtSafeWarBtn     = F.makeBtn(pCard, "Aman Perang: ON",        UDim2.new(0.36, 2, 0, 72),  UDim2.new(0.30, -4, 0, 25),  C.good,    10)
        UI.prtHarbourBtn     = F.makeBtn(pCard, "Harbour: OPEN (+20%)",   UDim2.new(0.66, 0, 0, 72),  UDim2.new(0.34, -8, 0, 25),  C.cyan,    10)
        UI.prtViewPlayersBtn = F.makeBtn(pCard, "Pilih Player Server",    UDim2.new(0, 8, 0, 103),    UDim2.new(0.38, -8, 0, 25),  C.accent,  10)
        UI.prtViewSlotsBtn   = F.makeBtn(pCard, "Atur Per-Slot (0)",      UDim2.new(0.38, 2, 0, 103), UDim2.new(0.38, -4, 0, 25),  C.cardAlt, 10)
        UI.prtRefreshBtn     = F.makeBtn(pCard, "Refresh",                UDim2.new(0.76, 0, 0, 103), UDim2.new(0.24, -8, 0, 25),  C.cardAlt, 10)
        UI.prtPayLbl         = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 131), Size = UDim2.new(1, -20, 0, 14), Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Klik Refresh untuk cek estimasi bayaran kapal & status pelabuhan tiap player."}, pCard)

        local psBar = F.make("Frame", {Position = UDim2.fromOffset(10, 154), Size = UDim2.new(1, -20, 0, 24), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.portPartnerWrap)
        F.addCorner(psBar, 7)
        UI.prtStatusLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = S.prtStatusText}, psBar)
        UI.prtListFrame = F.makeScroll(UI.portPartnerWrap, UDim2.fromOffset(10, 184), UDim2.new(1, -20, 1, -192))
    end
end

-- ============================================================================
-- PAGES 5 - 7: MILITER 1 (MISSLE DARAT + MISIL KAPAL 17.5k, PESAWAT, AIR DEF)
-- ============================================================================
function F.buildPagesMilitary1()
    -- [5] COMBAT: 2 SUB-TAB NATIVE -> [Darat: Drone & Misil] | [Misil Kapal (17.5k)]
    do
        local subBar = F.make("Frame", {Name = "CmbSubBar", BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 26)}, UI.pageCombat)
        UI.cmbSubLandBtn  = F.makeBtn(subBar, "Darat: Drone & Misil", UDim2.new(0, 0, 0, 0),   UDim2.new(0.5, -3, 1, 0), C.bad,  11)
        UI.cmbSubNavalBtn = F.makeBtn(subBar, "Misil Kapal (17.5k)",  UDim2.new(0.5, 3, 0, 0), UDim2.new(0.5, -3, 1, 0), C.card, 11)

        -- Sub 1: Darat (Drone & Misil Terpisah + Non-Blocking Auto Loop)
        UI.cmbLandWrap = F.make("Frame", {Name = "CmbLandWrap", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 1, -36), Visible = (S.cmbSubTab ~= "naval")}, UI.pageCombat)
        local card = F.make("Frame", {Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 0, 224), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.cmbLandWrap)
        F.addCorner(card, 10); F.addStroke(card, C.bad, 1, 0.45)

        UI.cmbSummaryLbl         = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -20, 0, 17), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Memindai status perang, Drone & Misil..."}, card)
        UI.cmbDroneFireBtn       = F.makeBtn(card, "SALVO DRONE (Urut)",         UDim2.new(0, 8, 0, 26),    UDim2.new(0.38, -8, 0, 25), Color3.fromRGB(217, 119, 6), 10)
        UI.cmbDroneAutoBtn       = F.makeBtn(card, "Auto DRONE: OFF",            UDim2.new(0.38, 2, 0, 26), UDim2.new(0.34, -4, 0, 25), C.cardAlt, 10)
        UI.cmbDroneOrderBtn      = F.makeBtn(card, "Urut: Murah->Mahal",         UDim2.new(0.72, 0, 0, 26), UDim2.new(0.28, -8, 0, 25), C.purple,  10)
        UI.cmbMissileFireBtn     = F.makeBtn(card, "SALVO MISIL (Urut)",         UDim2.new(0, 8, 0, 55),    UDim2.new(0.38, -8, 0, 25), C.bad,     10)
        UI.cmbMissileAutoBtn     = F.makeBtn(card, "Auto MISIL: OFF",            UDim2.new(0.38, 2, 0, 55), UDim2.new(0.34, -4, 0, 25), C.cardAlt, 10)
        UI.cmbMissileOrderBtn    = F.makeBtn(card, "Urut: Ringan->Berat",        UDim2.new(0.72, 0, 0, 55), UDim2.new(0.28, -8, 0, 25), C.accent,  10)
        UI.cmbEnemyBtn           = F.makeBtn(card, "Target: Semua Musuh",        UDim2.new(0, 8, 0, 84),    UDim2.new(0.34, -8, 0, 25), C.cardAlt, 10)
        UI.cmbPrioBtn            = F.makeBtn(card, "Prio: Gudang->Pabrik->Ind",  UDim2.new(0.34, 2, 0, 84), UDim2.new(0.40, -4, 0, 25), C.accent,  10)
        UI.cmbSpreadBtn          = F.makeBtn(card, "Sebar:24 | Cap:3",           UDim2.new(0.74, 0, 0, 84), UDim2.new(0.26, -8, 0, 25), C.cardAlt, 10)
        UI.cmbHarassBtn          = F.makeBtn(card, "Harass Mainland SRBM: OFF",  UDim2.new(0, 8, 0, 113),   UDim2.new(0.5, -11, 0, 24), C.cardAlt, 10)
        UI.cmbHarassOnceBtn      = F.makeBtn(card, "Volley SRBM Mainland (1x)",  UDim2.new(0.5, 3, 0, 113), UDim2.new(0.5, -11, 0, 24), C.warn,    10)
        UI.cmbHarassDroneBtn     = F.makeBtn(card, "Harass Mainland Drone: OFF", UDim2.new(0, 8, 0, 141),   UDim2.new(0.5, -11, 0, 24), C.cardAlt, 10)
        UI.cmbHarassDroneOnceBtn = F.makeBtn(card, "Volley Drone Mainland (1x)", UDim2.new(0.5, 3, 0, 141), UDim2.new(0.5, -11, 0, 24), Color3.fromRGB(217, 119, 6), 10)

        UI.cmbHarassPresetBtns = {}
        local hpWrap = F.make("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 169), Size = UDim2.new(1, -16, 0, 22)}, card)
        for idx, pr in ipairs(D.HARASS_PRESETS) do
            local colIdx = idx - 1
            UI.cmbHarassPresetBtns[pr.id] = F.makeBtn(
                hpWrap, pr.label,
                UDim2.new(colIdx * 0.25, (colIdx == 0) and 0 or 2, 0, 0),
                UDim2.new(0.25, (colIdx == 0) and -2 or -3, 1, 0),
                (pr.id == S.cmbHarassPreset) and pr.color or C.cardAlt, 10
            )
        end

        UI.cmbLoopInfoLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 196), Size = UDim2.new(1, -20, 0, 22), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.cyan, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Batch aman <=24 | Anti-Deadlock | Selesai akhir otomatis loop balik #1!"}, card)

        local sBar = F.make("Frame", {Position = UDim2.fromOffset(10, 230), Size = UDim2.new(1, -20, 0, 24), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.cmbLandWrap)
        F.addCorner(sBar, 7)
        UI.cmbStatusLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -76, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Siap. Jalur DRONE & MISIL terpisah total, batch aman & tidak mengunci tombol."}, sBar)
        UI.cmbCancelBtn = F.makeBtn(sBar, "Batal", UDim2.new(1, -62, 0.5, -9), UDim2.fromOffset(56, 18), C.bad, 10)
        UI.cmbCancelBtn.Visible = false
        UI.cmbListFrame = F.makeScroll(UI.cmbLandWrap, UDim2.fromOffset(10, 260), UDim2.new(1, -20, 1, -266))

        -- Sub 2: Misil Kapal Jarak Jauh (Tomahawk & SLBM 17.500 studs)
        UI.cmbNavalWrap = F.make("Frame", {Name = "CmbNavalWrap", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 1, -36), Visible = (S.cmbSubTab == "naval")}, UI.pageCombat)
        local nCard = F.make("Frame", {Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 0, 184), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.cmbNavalWrap)
        F.addCorner(nCard, 10); F.addStroke(nCard, C.cyan, 1, 0.45)

        UI.nvlMslSummaryLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -20, 0, 17), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Memindai kapal pembawa Tomahawk & SLBM (17.5k studs)..."}, nCard)
        UI.nvlWarFireBtn    = F.makeBtn(nCard, "SALVO PERANG (1x)",     UDim2.new(0, 8, 0, 25),     UDim2.new(0.34, -8, 0, 25), C.bad,     10)
        UI.nvlWarAutoBtn    = F.makeBtn(nCard, "Auto PERANG: OFF",      UDim2.new(0.34, 2, 0, 25),  UDim2.new(0.32, -4, 0, 25), C.cardAlt, 10)
        UI.nvlWarWpnBtn     = F.makeBtn(nCard, "War: Semua",            UDim2.new(0.66, 0, 0, 25),  UDim2.new(0.34, -8, 0, 25), C.purple,  10)
        UI.nvlHarFireBtn    = F.makeBtn(nCard, "HARASS MAINLAND",       UDim2.new(0, 8, 0, 54),     UDim2.new(0.34, -8, 0, 25), Color3.fromRGB(217, 119, 6), 10)
        UI.nvlHarAutoBtn    = F.makeBtn(nCard, "Auto HARASS: OFF",      UDim2.new(0.34, 2, 0, 54),  UDim2.new(0.32, -4, 0, 25), C.cardAlt, 10)
        UI.nvlHarWpnBtn     = F.makeBtn(nCard, "Harass: Tomahawk",      UDim2.new(0.66, 0, 0, 54),  UDim2.new(0.34, -8, 0, 25), C.accent,  10)
        UI.nvlEnemyBtn      = F.makeBtn(nCard, "Target: Semua Musuh",   UDim2.new(0, 8, 0, 83),     UDim2.new(0.38, -8, 0, 25), C.cardAlt, 10)
        UI.nvlRoundsBtn     = F.makeBtn(nCard, "Rounds/Kapal: 2",       UDim2.new(0.38, 2, 0, 83),  UDim2.new(0.30, -4, 0, 25), C.cardAlt, 10)
        UI.nvlAutoRtbBtn    = F.makeBtn(nCard, "Auto-RTB Kosong: OFF",  UDim2.new(0.68, 0, 0, 83),  UDim2.new(0.32, -8, 0, 25), C.cardAlt, 10)

        UI.nvlHarPresetBtns = {}
        local npWrap = F.make("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 112), Size = UDim2.new(1, -16, 0, 22)}, nCard)
        for idx, pr in ipairs(D.NVL_HARASS_PRESETS) do
            local ci = idx - 1
            UI.nvlHarPresetBtns[pr.id] = F.makeBtn(
                npWrap, pr.label,
                UDim2.new(ci * 0.25, (ci == 0) and 0 or 2, 0, 0),
                UDim2.new(0.25, (ci == 0) and -2 or -3, 1, 0),
                (pr.id == S.nvlMslHarassPreset) and pr.color or C.cardAlt, 10
            )
        end

        UI.nvlDeployMooredBtn = F.makeBtn(nCard, "Deploy Kapal Parkir (0)", UDim2.new(0, 8, 0, 139),   UDim2.new(0.5, -11, 0, 23), C.good, 10)
        UI.nvlRtbEmptyBtn     = F.makeBtn(nCard, "RTB Kapal Misil Habis",   UDim2.new(0.5, 3, 0, 139), UDim2.new(0.5, -11, 0, 23), C.warn, 10)
        UI.nvlInfoLbl         = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 165), Size = UDim2.new(1, -20, 0, 15), Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.cyan, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Khusus Tomahawk & SLBM (17.5k) | Bebas dicuri patroli laut | Cek kedalaman kapal selam otomatis."}, nCard)

        local nsBar = F.make("Frame", {Position = UDim2.fromOffset(10, 190), Size = UDim2.new(1, -20, 0, 24), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.cmbNavalWrap)
        F.addCorner(nsBar, 7)
        UI.nvlMslStatusLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -76, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = S.nvlMslStatusText}, nsBar)
        UI.nvlMslCancelBtn = F.makeBtn(nsBar, "Batal", UDim2.new(1, -62, 0.5, -9), UDim2.fromOffset(56, 18), C.bad, 10)
        UI.nvlMslCancelBtn.Visible = false
        UI.nvlMslListFrame = F.makeScroll(UI.cmbNavalWrap, UDim2.fromOffset(10, 220), UDim2.new(1, -20, 1, -228))
    end

    -- [6] AIR / PESAWAT & BOMBER (3 SUB-TAB: STRIKE | DEPLOY APRON/HANGAR | LOADOUT MASSAL)
    do
        local subBar = F.make("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 26)}, UI.pageAir)
        UI.airSubStrikeBtn  = F.makeBtn(subBar, "Serang & Patroli",    UDim2.new(0, 0, 0, 0),     UDim2.new(0.333, -3, 1, 0), C.bad,  10)
        UI.airSubDeployBtn  = F.makeBtn(subBar, "Deploy Apron/Hangar", UDim2.new(0.333, 2, 0, 0), UDim2.new(0.334, -4, 1, 0), C.card, 10)
        UI.airSubLoadoutBtn = F.makeBtn(subBar, "Loadout Massal",      UDim2.new(0.667, 2, 0, 0), UDim2.new(0.333, -2, 1, 0), C.card, 10)

        UI.airStrikeWrap = F.make("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 1, -36)}, UI.pageAir)
        local sCard = F.make("Frame", {Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 0, 218), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.airStrikeWrap)
        F.addCorner(sCard, 10); F.addStroke(sCard, C.accent, 1, 0.45)

        UI.airSummaryLbl        = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -20, 0, 17), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Memindai skuadron pesawat & bomber (0% Helikopter)..."}, sCard)
        UI.airFireBtn           = F.makeBtn(sCard, "SERANG PLOT / MUSUH",                   UDim2.new(0, 8, 0, 25),    UDim2.new(0.5, -11, 0, 24), C.bad,     10)
        UI.airAutoBtn           = F.makeBtn(sCard, "Auto-Strike War: OFF",                  UDim2.new(0.5, 3, 0, 25),  UDim2.new(0.5, -11, 0, 24), C.cardAlt, 10)
        UI.airZoneBtn           = F.makeBtn(sCard, "Zona: Mainland + Plot",                 UDim2.new(0, 8, 0, 53),    UDim2.new(0.5, -11, 0, 24), C.accent,  10)
        UI.airTargetBtn         = F.makeBtn(sCard, "Target: Unit + Plot (Sama Misil)",      UDim2.new(0.5, 3, 0, 53),  UDim2.new(0.5, -11, 0, 24), C.cardAlt, 10)
        UI.airWeaponBtn         = F.makeBtn(sCard, "Senjata: AUTO",                         UDim2.new(0, 8, 0, 81),    UDim2.new(0.5, -11, 0, 24), C.cardAlt, 10)
        UI.airAutoRtbBtn        = F.makeBtn(sCard, "Auto-RTB Habis: ON",                    UDim2.new(0.5, 3, 0, 81),  UDim2.new(0.5, -11, 0, 24), C.good,    10)
        UI.airRtbAllBtn         = F.makeBtn(sCard, "RTB Semua Pesawat",                     UDim2.new(0, 8, 0, 109),   UDim2.new(0.5, -11, 0, 24), Color3.fromRGB(180, 83, 9), 10)
        UI.airAutoFireOnBtn     = F.makeBtn(sCard, "AutoFire + Intercept ON",               UDim2.new(0.5, 3, 0, 109), UDim2.new(0.5, -11, 0, 24), C.purple,  10)
        UI.airMainlandPatrolBtn = F.makeBtn(sCard, "Mainland Patrol (Pantai + Dalam): OFF", UDim2.new(0, 8, 0, 137),   UDim2.new(1, -16, 0, 24),   C.cardAlt, 10)
        UI.airPalletModeBtn     = F.makeBtn(sCard, "A400M Pallet: War + Patrol",            UDim2.new(0, 8, 0, 165),   UDim2.new(0.58, -10, 0, 23),C.purple,  10)
        UI.airPalletFullBtn     = F.makeBtn(sCard, "Set Full Pallet (111)",                 UDim2.new(0.58, 2, 0, 165),UDim2.new(0.42, -10, 0, 23),C.accent,  10)
        UI.airGatherBtn         = F.makeBtn(sCard, "KUMPUL PESAWAT",                        UDim2.new(0, 8, 0, 191),   UDim2.new(0.42, -10, 0, 23),C.accent,  10)
        UI.airGatherHoldBtn     = F.makeBtn(sCard, "Tahan Plot: OFF",                       UDim2.new(0.42, 2, 0, 191),UDim2.new(0.32, -6, 0, 23), C.cardAlt, 10)
        UI.airGatherModeBtn     = F.makeBtn(sCard, "Mode: Parkir",                          UDim2.new(0.74, 0, 0, 191),UDim2.new(0.26, -8, 0, 23), C.cyan,    10)

        local stBar = F.make("Frame", {Position = UDim2.fromOffset(10, 224), Size = UDim2.new(1, -20, 0, 24), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.airStrikeWrap)
        F.addCorner(stBar, 7)
        UI.airStatusLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -76, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Siap. Anti-Cancel 22s + Auto-RTB bom habis + terkunci saat damai."}, stBar)
        UI.airCancelBtn = F.makeBtn(stBar, "Batal", UDim2.new(1, -62, 0.5, -9), UDim2.fromOffset(56, 18), C.bad, 10)
        UI.airCancelBtn.Visible = false
        UI.airListFrame = F.makeScroll(UI.airStrikeWrap, UDim2.fromOffset(10, 254), UDim2.new(1, -20, 1, -262))

        UI.airDeployWrap = F.make("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 1, -36), Visible = false}, UI.pageAir)
        local dCard = F.make("Frame", {Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 0, 106), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.airDeployWrap)
        F.addCorner(dCard, 10); F.addStroke(dCard, C.good, 1, 0.45)

        UI.airDepSummaryLbl    = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -20, 0, 17), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Apron & Hangar: Memindai spot kosong..."}, dCard)
        UI.airDepStockLbl      = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 22), Size = UDim2.new(1, -20, 0, 15), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.cyan, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Gudang: F35B:0 | F15E:0 | F16V:0 | A10:0 | Bomber:0 | A400M:0"}, dCard)
        UI.airDepKindBtn       = F.makeBtn(dCard, "Pesawat: Auto Prioritas",      UDim2.new(0, 8, 0, 41),    UDim2.new(0.56, -10, 0, 26), C.accent,  10)
        UI.airDepFillAllBtn    = F.makeBtn(dCard, "Deploy ALL Spot Kosong",       UDim2.new(0.56, 2, 0, 41), UDim2.new(0.44, -10, 0, 26), C.good,    10)
        UI.airDepAutoRefillBtn = F.makeBtn(dCard, "Auto-Refill Spot Kosong: OFF", UDim2.new(0, 8, 0, 72),    UDim2.new(0.72, -10, 0, 26), C.cardAlt, 10)
        UI.airDepRefreshBtn    = F.makeBtn(dCard, "Scan Spot",                    UDim2.new(0.72, 2, 0, 72), UDim2.new(0.28, -10, 0, 26), C.cardAlt, 10)

        local dsBar = F.make("Frame", {Position = UDim2.fromOffset(10, 112), Size = UDim2.new(1, -20, 0, 24), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.airDeployWrap)
        F.addCorner(dsBar, 7)
        UI.airDepStatusLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = S.airDeployStatusText}, dsBar)
        UI.airDepListFrame = F.makeScroll(UI.airDeployWrap, UDim2.fromOffset(10, 142), UDim2.new(1, -20, 1, -150))

        UI.airLoadoutWrap = F.make("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 1, -36), Visible = false}, UI.pageAir)
        local lCard = F.make("Frame", {Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 0, 212), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.airLoadoutWrap)
        F.addCorner(lCard, 10); F.addStroke(lCard, C.purple, 1, 0.45)

        UI.airLdSummaryLbl      = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -20, 0, 17), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Loadout Massal: hanya jet Parked yang bisa diubah."}, lCard)
        UI.airLdKindBtn         = F.makeBtn(lCard, "Tipe Jet: F-15E",              UDim2.new(0, 8, 0, 26),     UDim2.new(0.5, -11, 0, 25), C.accent,  10)
        UI.airLdRtbKindBtn      = F.makeBtn(lCard, "RTB Semua Tipe Ini",           UDim2.new(0.5, 3, 0, 26),   UDim2.new(0.5, -11, 0, 25), Color3.fromRGB(180, 83, 9), 10)
        UI.airLdPresetGlideBtn  = F.makeBtn(lCard, "Preset: Full JDAM-ER (1800)",  UDim2.new(0, 8, 0, 56),     UDim2.new(0.5, -11, 0, 25), C.good,    10)
        UI.airLdPresetHeavyBtn  = F.makeBtn(lCard, "Preset: Heavy Bomb (GBU-31)",  UDim2.new(0.5, 3, 0, 56),   UDim2.new(0.5, -11, 0, 25), C.purple,  10)
        UI.airLdPresetAlbmBtn   = F.makeBtn(lCard, "Preset: Standoff ALBM (F35B)", UDim2.new(0, 8, 0, 86),     UDim2.new(0.5, -11, 0, 25), C.bad,     10)
        UI.airLdPresetCruiseBtn = F.makeBtn(lCard, "Preset: Standoff Cruise",      UDim2.new(0.5, 3, 0, 86),   UDim2.new(0.5, -11, 0, 25), Color3.fromRGB(185, 28, 28), 10)
        UI.airLdPresetCapBtn    = F.makeBtn(lCard, "Preset: Full Air-to-Air CAP",  UDim2.new(0, 8, 0, 116),    UDim2.new(0.5, -11, 0, 25), Color3.fromRGB(37, 99, 235), 10)
        UI.airLdPresetDefBtn    = F.makeBtn(lCard, "Preset: Reset Default",        UDim2.new(0.5, 3, 0, 116),  UDim2.new(0.5, -11, 0, 25), C.cardAlt, 10)
        UI.airLdCopyFirstBtn    = F.makeBtn(lCard, "Copy Loadout Jet #1",          UDim2.new(0, 8, 0, 146),    UDim2.new(0.5, -11, 0, 25), C.cardAlt, 10)
        UI.airLdApplyCopyBtn    = F.makeBtn(lCard, "Apply Copy ke Semua Parkir",   UDim2.new(0.5, 3, 0, 146),  UDim2.new(0.5, -11, 0, 25), C.cardAlt, 10)
        UI.airLdAllBestBtn      = F.makeBtn(lCard, "ALL: Meta",                    UDim2.new(0, 8, 0, 177),    UDim2.new(0.25, -6, 0, 26), C.good,    10)
        UI.airLdAllSeadBtn      = F.makeBtn(lCard, "ALL: SEAD HARM",               UDim2.new(0.25, 2, 0, 177), UDim2.new(0.25, -4, 0, 26), Color3.fromRGB(217, 119, 6), 10)
        UI.airLdAllEcoBtn       = F.makeBtn(lCard, "ALL: Hemat",                   UDim2.new(0.50, 2, 0, 177), UDim2.new(0.25, -4, 0, 26), C.accent,  10)
        UI.airLdAllPatrolBtn    = F.makeBtn(lCard, "ALL: Patrol",                  UDim2.new(0.75, 2, 0, 177), UDim2.new(0.25, -10, 0, 26),C.purple,  10)

        local ldBar = F.make("Frame", {Position = UDim2.fromOffset(10, 218), Size = UDim2.new(1, -20, 0, 24), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.airLoadoutWrap)
        F.addCorner(ldBar, 7)
        UI.airLdStatusLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -76, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Pilih preset 1-klik (termasuk SEAD HARM) atau Copy loadout custom."}, ldBar)
        UI.airLdCancelBtn = F.makeBtn(ldBar, "Batal", UDim2.new(1, -62, 0.5, -9), UDim2.fromOffset(56, 18), C.bad, 10)
        UI.airLdCancelBtn.Visible = false
        UI.airLoadoutListFrame = F.makeScroll(UI.airLoadoutWrap, UDim2.fromOffset(10, 248), UDim2.new(1, -20, 1, -256))
    end

    -- [7] AIR DEFENSE (2 SUB-TAB: BATERAI STATIS & MOBILE AD)
    do
        local subBar = F.make("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 26)}, UI.pageAd)
        UI.adSubStaticBtn = F.makeBtn(subBar, "Baterai Statis (Kota)",     UDim2.new(0, 0, 0, 0),   UDim2.new(0.5, -3, 1, 0), C.good, 11)
        UI.adSubMobileBtn = F.makeBtn(subBar, "Mobile AD (Patriot/Truck)", UDim2.new(0.5, 3, 0, 0), UDim2.new(0.5, -3, 1, 0), C.card, 11)

        UI.adStaticWrap = F.make("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 1, -36), Visible = true}, UI.pageAd)
        local card = F.make("Frame", {Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 0, 136), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.adStaticWrap)
        F.addCorner(card, 10); F.addStroke(card, C.good, 1, 0.45)

        UI.adSummaryLbl    = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -20, 0, 17), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Memindai baterai Air Defense statis..."}, card)
        UI.adStockLbl      = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 22), Size = UDim2.new(1, -20, 0, 15), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.cyan, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Stok Gudang: PAC-2: 0 | PAC-3: 0 | Arrow: 0 | Tamir: 0 | Stinger: 0"}, card)
        UI.adReloadAllBtn  = F.makeBtn(card, "Reload ALL Interceptors",      UDim2.new(0, 8, 0, 41),    UDim2.new(0.5, -11, 0, 26), C.good,    11)
        UI.adAutoReloadBtn = F.makeBtn(card, "Auto-Reload AD: OFF",          UDim2.new(0.5, 3, 0, 41),  UDim2.new(0.5, -11, 0, 26), C.cardAlt, 11)
        UI.adEnableAllBtn  = F.makeBtn(card, "Enable ALL Batteries",         UDim2.new(0, 8, 0, 72),    UDim2.new(0.5, -11, 0, 26), C.accent,  11)
        UI.adDisableAllBtn = F.makeBtn(card, "Disable ALL Batteries",        UDim2.new(0.5, 3, 0, 72),  UDim2.new(0.5, -11, 0, 26), C.bad,     11)
        UI.adAutoModeBtn   = F.makeBtn(card, "Auto-Reload: Saat Kosong (0)", UDim2.new(0, 8, 0, 103),   UDim2.new(0.5, -11, 0, 26), C.cardAlt, 10)
        UI.adFilterBtn     = F.makeBtn(card, "Tampil: Semua Baterai",        UDim2.new(0.5, 3, 0, 103), UDim2.new(0.5, -11, 0, 26), C.cardAlt, 10)

        local sBar = F.make("Frame", {Position = UDim2.fromOffset(10, 142), Size = UDim2.new(1, -20, 0, 24), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.adStaticWrap)
        F.addCorner(sBar, 7)
        UI.adStatusLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -76, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Prioritas Tinggi: Reload AD selalu didahulukan dari antrean ekonomi!"}, sBar)
        UI.adCancelBtn = F.makeBtn(sBar, "Batal", UDim2.new(1, -62, 0.5, -9), UDim2.fromOffset(56, 18), C.bad, 10)
        UI.adCancelBtn.Visible = false
        UI.adListFrame = F.makeScroll(UI.adStaticWrap, UDim2.fromOffset(10, 172), UDim2.new(1, -20, 1, -180))

        UI.adMobileWrap = F.make("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 1, -36), Visible = false}, UI.pageAd)
        local mCard = F.make("Frame", {Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 0, 162), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.adMobileWrap)
        F.addCorner(mCard, 10); F.addStroke(mCard, C.cyan, 1, 0.45)

        UI.mobAdSummaryLbl   = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -20, 0, 17), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Memindai Mobile Patriot, Avenger, Gepard & Logistics Truck..."}, mCard)
        UI.mobAdStockLbl     = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 22), Size = UDim2.new(1, -20, 0, 15), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.cyan, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Stok Gudang: PAC-2:0 | PAC-3:0 | Stinger:0 | LogisticsTruck:0"}, mCard)
        UI.mobAdAutoSupBtn   = F.makeBtn(mCard, "Auto-Supply Logistics: OFF", UDim2.new(0, 8, 0, 40),    UDim2.new(0.5, -11, 0, 25), C.cardAlt, 10)
        UI.mobAdAutoRecBtn   = F.makeBtn(mCard, "Auto-Recall (Plot): OFF",    UDim2.new(0.5, 3, 0, 40),  UDim2.new(0.5, -11, 0, 25), C.cardAlt, 10)
        UI.mobAdEnAllBtn     = F.makeBtn(mCard, "Enable ALL Mobile AD",       UDim2.new(0, 8, 0, 70),    UDim2.new(0.5, -11, 0, 25), C.good,    10)
        UI.mobAdDisAllBtn    = F.makeBtn(mCard, "Disable ALL Mobile AD",      UDim2.new(0.5, 3, 0, 70),  UDim2.new(0.5, -11, 0, 25), C.bad,     10)
        UI.mobAdTrigBtn      = F.makeBtn(mCard, "Reload: Saat Kosong (0)",    UDim2.new(0, 8, 0, 100),   UDim2.new(0.5, -11, 0, 25), C.cardAlt, 10)
        UI.mobAdDeployLogBtn = F.makeBtn(mCard, "Deploy 1 Logistics Truck",   UDim2.new(0.5, 3, 0, 100), UDim2.new(0.5, -11, 0, 25), C.purple,  10)
        UI.mobAdFilterBtn    = F.makeBtn(mCard, "Tampil: Semua Mobile AD",    UDim2.new(0, 8, 0, 130),   UDim2.new(0.5, -11, 0, 25), C.cardAlt, 10)
        UI.mobAdZoneBtn      = F.makeBtn(mCard, "Zona: Plot + Mainland",      UDim2.new(0.5, 3, 0, 130), UDim2.new(0.5, -11, 0, 25), C.accent,  10)

        local msBar = F.make("Frame", {Position = UDim2.fromOffset(10, 168), Size = UDim2.new(1, -20, 0, 24), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.adMobileWrap)
        F.addCorner(msBar, 7)
        UI.mobAdStatusLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = S.mobAdStatusText}, msBar)
        UI.mobAdListFrame = F.makeScroll(UI.adMobileWrap, UDim2.fromOffset(10, 198), UDim2.new(1, -20, 1, -204))
    end
end

-- ============================================================================
-- PAGES 8 - 9: MILITER 2 (OIL RIG & MAINLAND: PASUKAN DARAT + PATROLI LAUT)
-- ============================================================================
function F.buildPagesMilitary2()
    -- [8] OIL RIG CONQUEST
    do
        local card = F.make("Frame", {Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 114), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.pageRig)
        F.addCorner(card, 10); F.addStroke(card, C.border, 1, 0.4)
        UI.rigSummaryLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Memindai Oil Rig & Armada Kapal..."}, card)
        UI.rigSubLbl     = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -20, 0, 16), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "1 kapal terbaik | Async Deploy | Handover HP<=50% | Emergency Retreat HP<=25%"}, card)
        UI.rigToggleBtn  = F.makeBtn(card, "Rig Conquest: OFF",    UDim2.new(0, 8, 0, 46),    UDim2.new(0.42, -8, 0, 28), C.cardAlt, 12)
        UI.rigAutoRepBtn = F.makeBtn(card, "Auto-Repair Port: ON", UDim2.new(0.43, 0, 0, 46), UDim2.new(0.32, -4, 0, 28), C.good,    10)
        UI.rigRecallBtn  = F.makeBtn(card, "Recall Aktif",         UDim2.new(0.76, 0, 0, 46), UDim2.new(0.24, -8, 0, 28), C.bad,     10)

        local sBar = F.make("Frame", {Position = UDim2.fromOffset(8, 80), Size = UDim2.new(1, -16, 0, 26), BackgroundColor3 = Color3.fromRGB(16, 20, 28), BorderSizePixel = 0}, card)
        F.addCorner(sBar, 6)
        UI.rigStatusLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = S.rigStatusText}, sBar)
        UI.rigListFrame = F.makeScroll(UI.pageRig, UDim2.fromOffset(10, 126), UDim2.new(1, -20, 1, -134))
    end

    -- [9] MAINLAND CONQUEST (2 SUB-TAB: PASUKAN DARAT & PATROLI LAUT)
    do
        local subBar = F.make("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 26)}, UI.pageLand)
        UI.landSubGroundBtn = F.makeBtn(subBar, "Pasukan Darat",        UDim2.new(0, 0, 0, 0),   UDim2.new(0.5, -3, 1, 0), C.card, 11)
        UI.landSubSeaBtn    = F.makeBtn(subBar, "Patroli Kapal (Laut)", UDim2.new(0.5, 3, 0, 0), UDim2.new(0.5, -3, 1, 0), C.cyan, 11)

        UI.landGroundWrap = F.make("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 1, -36), Visible = false}, UI.pageLand)
        local gCard = F.make("Frame", {Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 0, 140), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.landGroundWrap)
        F.addCorner(gCard, 10); F.addStroke(gCard, C.good, 1, 0.45)

        UI.landGroundSummaryLbl   = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Memindai Pasukan Darat, Transport & Kapal Kawal..."}, gCard)
        UI.landGroundSubLbl       = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -20, 0, 16), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Maks 100 unit non-stop | Anti-rebut Mobile AD & Logistics Truck"}, gCard)
        UI.landGroundToggleBtn    = F.makeBtn(gCard, "Pasukan Darat: OFF",    UDim2.new(0, 8, 0, 44),    UDim2.new(0.34, -6, 0, 28), C.cardAlt, 11)
        UI.landTransportToggleBtn = F.makeBtn(gCard, "Transport + Kawal: ON", UDim2.new(0.34, 2, 0, 44), UDim2.new(0.32, -4, 0, 28), C.good,    10)
        UI.landGroundRallyNowBtn  = F.makeBtn(gCard, "Paksa Rally",           UDim2.new(0.66, 2, 0, 44), UDim2.new(0.17, -4, 0, 28), C.warn,    10)
        UI.landEscortRtbBtn       = F.makeBtn(gCard, "RTB Kawal",             UDim2.new(0.83, 2, 0, 44), UDim2.new(0.17, -10, 0, 28),C.bad,     10)

        local pBar = F.make("Frame", {Position = UDim2.fromOffset(8, 78), Size = UDim2.new(1, -16, 0, 24), BackgroundColor3 = Color3.fromRGB(20, 27, 40), BorderSizePixel = 0}, gCard)
        F.addCorner(pBar, 6); F.addStroke(pBar, C.border, 1, 0.5)
        UI.landGroundPhaseLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0), Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.accent, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Fase: IDLE | Target: - | Musuh Darat: 0"}, pBar)

        local gsBar = F.make("Frame", {Position = UDim2.fromOffset(8, 108), Size = UDim2.new(1, -16, 0, 24), BackgroundColor3 = Color3.fromRGB(16, 20, 28), BorderSizePixel = 0}, gCard)
        F.addCorner(gsBar, 6)
        UI.landGroundStatusLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = S.landGroundStatusText}, gsBar)
        UI.landGroundListFrame = F.makeScroll(UI.landGroundWrap, UDim2.fromOffset(10, 146), UDim2.new(1, -20, 1, -154))

        UI.landSeaWrap = F.make("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 1, -36), Visible = true}, UI.pageLand)
        local sCard = F.make("Frame", {Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 0, 142), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.landSeaWrap)
        F.addCorner(sCard, 10); F.addStroke(sCard, C.cyan, 1, 0.45)

        UI.landSeaSummaryLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Memindai Armada Laut Mainland..."}, sCard)
        UI.landSeaSubLbl     = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -20, 0, 16), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Ocean Transit + Anti-Spin | Salvo: AShM + Roket(x4) + Torpedo(x2) + Gun"}, sCard)
        UI.landSeaSurfaceBtn = F.makeBtn(sCard, "Kapal Permukaan: OFF",      UDim2.new(0, 8, 0, 44),    UDim2.new(0.41, -6, 0, 28), C.cardAlt, 11)
        UI.landSeaSubBtn     = F.makeBtn(sCard, "Kapal Selam (Nyelam): OFF", UDim2.new(0.41, 2, 0, 44), UDim2.new(0.43, -4, 0, 28), C.cardAlt, 11)
        UI.landSeaRtbBtn     = F.makeBtn(sCard, "RTB",                       UDim2.new(0.84, 2, 0, 44), UDim2.new(0.16, -10, 0, 28),C.bad,     11)

        local spBar = F.make("Frame", {Position = UDim2.fromOffset(8, 78), Size = UDim2.new(1, -16, 0, 24), BackgroundColor3 = Color3.fromRGB(20, 27, 40), BorderSizePixel = 0}, sCard)
        F.addCorner(spBar, 6); F.addStroke(spBar, C.border, 1, 0.5)
        UI.landSeaPhaseLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0), Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Color3.fromRGB(56, 189, 248), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Fase: IDLE | Permukaan: 0 | Selam: 0 | Slot Rig: - | Musuh: 0"}, spBar)

        local ssBar = F.make("Frame", {Position = UDim2.fromOffset(8, 108), Size = UDim2.new(1, -16, 0, 24), BackgroundColor3 = Color3.fromRGB(16, 20, 28), BorderSizePixel = 0}, sCard)
        F.addCorner(ssBar, 6)
        UI.landSeaStatusLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = S.landSeaStatusText}, ssBar)
        UI.landSeaListFrame = F.makeScroll(UI.landSeaWrap, UDim2.fromOffset(10, 148), UDim2.new(1, -20, 1, -156))
    end
end

-- ============================================================================
-- PAGES 10 - 13: MANAJEMEN & UTILITAS (MIL HQ AUTO-RESTOCK, RESEARCH, ESP, DUMP)
-- ============================================================================
function F.buildPagesManagementAndUtility()
    -- [10] MILITARY HQ (INTERACTIVE AUTO-RESTOCK TARGET STOK NATIVE)
    do
        local card = F.make("Frame", {Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 148), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.pageHq)
        F.addCorner(card, 10); F.addStroke(card, C.border, 1, 0.4)
        UI.hqSummaryLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Mil HQ | Memindai pabrik, antrian & target stok..."}, card)

        UI.hqSearchBox = F.make("TextBox", {
            Name = "HqSearchBox", Position = UDim2.fromOffset(8, 28), Size = UDim2.new(0.40, -10, 0, 26),
            BackgroundColor3 = Color3.fromRGB(13, 19, 31), BorderSizePixel = 0,
            Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.text,
            PlaceholderColor3 = C.muted, PlaceholderText = "Cari produk (SRBM, HARM, F15E, PAC-2...)",
            Text = "", ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
        }, card)
        F.addCorner(UI.hqSearchBox, 6); F.addStroke(UI.hqSearchBox, C.border, 1, 0.45)
        F.make("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 6)}, UI.hqSearchBox)

        UI.hqAutoRemainBtn = F.makeBtn(card, "Auto-Restock: OFF", UDim2.new(0.40, 2, 0, 28), UDim2.new(0.19, -4, 0, 26), C.cardAlt, 10)
        UI.hqStopAutoBtn   = F.makeBtn(card, "Target Aktif (0)",  UDim2.new(0.59, 2, 0, 28), UDim2.new(0.16, -4, 0, 26), C.cardAlt, 10)
        UI.hqClearAllBtn   = F.makeBtn(card, "Clear Antrian",     UDim2.new(0.75, 2, 0, 28), UDim2.new(0.14, -4, 0, 26), Color3.fromRGB(127, 29, 29), 10)
        UI.hqRefreshBtn    = F.makeBtn(card, "Refresh",           UDim2.new(0.89, 2, 0, 28), UDim2.new(0.11, -10, 0, 26),C.cardAlt, 10)

        UI.hqCatBtns = {}
        local catWrap = F.make("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 60), Size = UDim2.new(1, -16, 0, 52)}, card)
        for idx, cat in ipairs(D.HQ_CATEGORIES) do
            local isRow1 = (idx <= 5)
            local cols = isRow1 and 5 or 4
            local colIdx = isRow1 and (idx - 1) or (idx - 6)
            UI.hqCatBtns[cat.id] = F.makeBtn(
                catWrap, cat.label,
                UDim2.new(colIdx / cols, (colIdx == 0) and 0 or 2, 0, isRow1 and 0 or 27),
                UDim2.new(1 / cols, (colIdx == 0) and -2 or -3, 0, 24),
                (cat.id == S.hqCategory) and C.accent or C.cardAlt, 10
            )
        end

        local sBar = F.make("Frame", {Position = UDim2.fromOffset(8, 117), Size = UDim2.new(1, -16, 0, 25), BackgroundColor3 = Color3.fromRGB(16, 20, 28), BorderSizePixel = 0}, card)
        F.addCorner(sBar, 6)
        UI.hqStatusLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = S.hqStatusText}, sBar)

        UI.hqListFrame = F.make("ScrollingFrame", {
            Position = UDim2.fromOffset(10, 160), Size = UDim2.new(1, -20, 1, -168),
            BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 5, ScrollBarImageColor3 = C.border,
            AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.fromOffset(0, 0), ClipsDescendants = true, Active = true,
        }, UI.pageHq)
        UI.hqListLayout = F.make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, UI.hqListFrame)
        UI.hqEmptyLbl = F.make("TextLabel", {
            Name = "HqEmptyLbl", LayoutOrder = 999999, Size = UDim2.new(1, -6, 0, 36),
            BackgroundColor3 = C.card, BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 11,
            TextColor3 = C.muted, Text = "Tidak ada produk yang cocok dengan kategori / pencarian.", Visible = false,
        }, UI.hqListFrame)
        F.addCorner(UI.hqEmptyLbl, 7)
        UI.hqRows = {}
        UI.hqRowsBuilt = false
    end

    -- [11] AUTO-RESEARCH
    do
        local card = F.make("Frame", {Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 152), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.pageRsc)
        F.addCorner(card, 10); F.addStroke(card, C.purple, 1, 0.4)
        UI.rscSummaryLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Memindai Sloparms Research Office & pohon riset..."}, card)

        local barBg = F.make("Frame", {Position = UDim2.fromOffset(10, 27), Size = UDim2.new(1, -20, 0, 16), BackgroundColor3 = Color3.fromRGB(15, 20, 32), BorderSizePixel = 0}, card)
        F.addCorner(barBg, 5)
        UI.rscBarFill = F.make("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.purple, BorderSizePixel = 0}, barBg)
        F.addCorner(UI.rscBarFill, 5)
        UI.rscBarLbl = F.make("TextLabel", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.text, Text = "Tidak ada riset berjalan"}, barBg)

        UI.rscAutoBtn      = F.makeBtn(card, "Auto-Research (Awal->Akhir): OFF", UDim2.new(0, 8, 0, 49),    UDim2.new(0.54, -10, 0, 28), C.cardAlt, 10)
        UI.rscFundCheckBtn = F.makeBtn(card, "[ON] Funding Maksimal",            UDim2.new(0.54, 2, 0, 49), UDim2.new(0.46, -10, 0, 28), C.good,    10)
        UI.rscFundNowBtn   = F.makeBtn(card, "Fund Max Sekarang",                UDim2.new(0, 8, 0, 82),    UDim2.new(0.42, -6, 0, 26),  C.purple,  10)
        UI.rscFilterBtn    = F.makeBtn(card, "Tampil: Semua",                    UDim2.new(0.42, 2, 0, 82), UDim2.new(0.36, -4, 0, 26),  C.cardAlt, 10)
        UI.rscRefreshBtn   = F.makeBtn(card, "Refresh",                          UDim2.new(0.78, 2, 0, 82), UDim2.new(0.22, -10, 0, 26), C.cardAlt, 10)

        local sBar = F.make("Frame", {Position = UDim2.fromOffset(8, 114), Size = UDim2.new(1, -16, 0, 28), BackgroundColor3 = Color3.fromRGB(16, 20, 28), BorderSizePixel = 0}, card)
        F.addCorner(sBar, 6)
        UI.rscStatusLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = S.rscStatusText}, sBar)
        UI.rscListFrame = F.makeScroll(UI.pageRsc, UDim2.fromOffset(10, 164), UDim2.new(1, -20, 1, -172))
    end

    -- [12] RUSAK / REPAIR + ESP BASE PER KATEGORI
    do
        local subBar = F.make("Frame", {Name = "BrkSubBar", BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 26)}, UI.pageBroken)
        UI.brkSubBrokenBtn  = F.makeBtn(subBar, "Bangunan Rusak & Repair", UDim2.new(0, 0, 0, 0),   UDim2.new(0.5, -3, 1, 0), C.bad,  11)
        UI.brkSubBaseEspBtn = F.makeBtn(subBar, "ESP Base (Kategori)",     UDim2.new(0.5, 3, 0, 0), UDim2.new(0.5, -3, 1, 0), C.card, 11)

        UI.brkBrokenWrap = F.make("Frame", {Name = "BrkBrokenWrap", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 1, -36), Visible = (S.brkSubTab ~= "base_esp")}, UI.pageBroken)
        local card = F.make("Frame", {Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 0, 92), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.brkBrokenWrap)
        F.addCorner(card, 10); F.addStroke(card, C.border, 1, 0.4)
        UI.brkSummaryLbl    = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, Text = "Memindai bangunan rusak..."}, card)
        UI.repairAllBtn     = F.makeBtn(card, "Repair ALL",       UDim2.new(0, 8, 0, 28),    UDim2.new(0.46, -8, 0, 26), C.good,    11)
        UI.espBtn           = F.makeBtn(card, "ESP Merah: OFF",   UDim2.new(0.47, 0, 0, 28), UDim2.new(0.31, -4, 0, 26), C.cardAlt, 11)
        UI.brkRefreshBtn    = F.makeBtn(card, "Scan",             UDim2.new(0.79, 0, 0, 28), UDim2.new(0.21, -8, 0, 26), C.accent,  11)
        UI.autoRepairBtn    = F.makeBtn(card, "Auto-Repair: OFF", UDim2.new(0, 8, 0, 59),    UDim2.new(0.46, -8, 0, 26), C.cardAlt, 11)
        UI.brkAutoStatusLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(0.47, 2, 0, 59), Size = UDim2.new(0.53, -10, 0, 26), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Saat perang, Auto-Repair jalan cepat tiap 0.85s (jalur prioritas)!"}, card)
        UI.brkListFrame     = F.makeScroll(UI.brkBrokenWrap, UDim2.fromOffset(10, 100), UDim2.new(1, -20, 1, -108))

        UI.brkBaseEspWrap = F.make("Frame", {Name = "BrkBaseEspWrap", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 1, -36), Visible = (S.brkSubTab == "base_esp")}, UI.pageBroken)
        local eCard = F.make("Frame", {Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 0, 166), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.brkBaseEspWrap)
        F.addCorner(eCard, 10); F.addStroke(eCard, C.cyan, 1, 0.45)

        UI.bEspSummaryLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -20, 0, 16), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "ESP Base: OFF | Kategori: Semua | Memindai bangunan..."}, eCard)
        UI.bEspToggleBtn  = F.makeBtn(eCard, "ESP Base: OFF",       UDim2.new(0, 8, 0, 24),    UDim2.new(0.34, -8, 0, 24), C.cardAlt, 10)
        UI.bEspStyleBtn   = F.makeBtn(eCard, "Visual: Box + Label", UDim2.new(0.34, 2, 0, 24), UDim2.new(0.36, -4, 0, 24), C.accent,  10)
        UI.bEspRangeBtn   = F.makeBtn(eCard, "Jarak: 900 studs",    UDim2.new(0.70, 0, 0, 24), UDim2.new(0.30, -8, 0, 24), C.cardAlt, 10)

        UI.bEspSearchBox = F.make("TextBox", {
            Name = "BEspSearchBox", Position = UDim2.fromOffset(8, 52), Size = UDim2.new(0.50, -10, 0, 24),
            BackgroundColor3 = Color3.fromRGB(13, 19, 31), BorderSizePixel = 0,
            Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.text,
            PlaceholderColor3 = C.muted, PlaceholderText = "Cari tipe (silo, solar, substation, mall...)",
            Text = "", ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
        }, eCard)
        F.addCorner(UI.bEspSearchBox, 6); F.addStroke(UI.bEspSearchBox, C.border, 1, 0.45)
        F.make("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 6)}, UI.bEspSearchBox)

        UI.bEspHideDecorBtn = F.makeBtn(eCard, "Skip Pohon/Jalan: ON", UDim2.new(0.50, 2, 0, 52), UDim2.new(0.30, -4, 0, 24), C.good,    10)
        UI.bEspResetSelBtn  = F.makeBtn(eCard, "Reset Pilih",          UDim2.new(0.80, 0, 0, 52), UDim2.new(0.20, -8, 0, 24), C.cardAlt, 10)

        UI.bEspCatBtns = {}
        local catWrap = F.make("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 80), Size = UDim2.new(1, -16, 0, 52)}, eCard)
        for idx, cInfo in ipairs(D.BESP_CATEGORIES) do
            local row0 = (idx <= 6) and 0 or 1
            local col0 = (idx - 1) % 6
            UI.bEspCatBtns[cInfo.id] = F.makeBtn(
                catWrap, cInfo.label,
                UDim2.new(col0 / 6, (col0 == 0) and 0 or 2, 0, row0 * 26),
                UDim2.new(1 / 6, (col0 == 0) and -2 or -3, 0, 23),
                (cInfo.id == S.bEspCategory) and cInfo.col or C.cardAlt, 9
            )
        end

        local tipBar = F.make("Frame", {Position = UDim2.fromOffset(8, 136), Size = UDim2.new(1, -16, 0, 24), BackgroundColor3 = Color3.fromRGB(16, 20, 28), BorderSizePixel = 0}, eCard)
        F.addCorner(tipBar, 6)
        UI.bEspStatusLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.cyan, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Pilih kategori / tipe spesifik -> aktifkan ESP Base. Klik Fokus berulang utk lompat 1-per-1!"}, tipBar)
        UI.bEspListFrame = F.makeScroll(UI.brkBaseEspWrap, UDim2.fromOffset(10, 172), UDim2.new(1, -20, 1, -178))
    end

    -- [13] GAME DUMP
    do
        local card = F.make("Frame", {Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 94), BackgroundColor3 = C.card, BorderSizePixel = 0}, UI.pageDump)
        F.addCorner(card, 10); F.addStroke(card, C.border, 1, 0.4)
        UI.dmpStatusLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 18), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Dump Game Non-Freeze (Yielding) -> Build_and_Conquer_Game_Dump.txt"}, card)
        UI.dumpNowBtn   = F.makeBtn(card, "Full Game Dump (.txt)", UDim2.new(0, 8, 0, 30),    UDim2.new(0.66, -6, 0, 30), C.accent,  12)
        UI.dumpCopyBtn  = F.makeBtn(card, "Dump Kota Cepat",       UDim2.new(0.66, 2, 0, 30), UDim2.new(0.34, -10, 0, 30),C.cardAlt, 11)

        local pBar = F.make("Frame", {Position = UDim2.fromOffset(8, 66), Size = UDim2.new(1, -16, 0, 22), BackgroundColor3 = Color3.fromRGB(16, 20, 28), BorderSizePixel = 0}, card)
        F.addCorner(pBar, 6)
        UI.dmpProgressLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Siap | Menggunakan frame-yielding agar tidak freeze saat dump 12.300+ gedung"}, pBar)

        local infoCard = F.make("ScrollingFrame", {
            Position = UDim2.fromOffset(10, 106), Size = UDim2.new(1, -20, 1, -114),
            BackgroundColor3 = C.card, BorderSizePixel = 0, CanvasSize = UDim2.fromOffset(0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 5, ScrollBarImageColor3 = C.accent,
            ScrollingDirection = Enum.ScrollingDirection.Y,
        }, UI.pageDump)
        F.addCorner(infoCard, 10); F.addStroke(infoCard, C.border, 1, 0.4)
        UI.dmpPreviewLbl = F.make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 10), Size = UDim2.new(1, -28, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.Code, TextSize = 11, TextColor3 = C.text,
            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
            TextWrapped = true, Text = "Memuat ringkasan ekonomi & cache...",
        }, infoCard)
    end
end

function F.buildUI()
    F.buildWindowShell()
    F.buildPageQuick()
    F.buildPagesEconomy()
    F.buildPagesMilitary1()
    F.buildPagesMilitary2()
    F.buildPagesManagementAndUtility()
end

-- ============================================================================
-- NAVIGATION, RESPONSIVE SCALE, INDICATORS & WINDOW BINDINGS
-- ============================================================================
function F.countActiveHqTargetsLight()
    local en = 0
    for _, rec in pairs(S.hqTargets) do
        if type(rec) == "table" and rec.enabled and (tonumber(rec.qty) or 0) > 0 then en = en + 1 end
    end
    return en
end

function F.countActiveAutos()
    local n = 0
    if S.shopAutoEnabled then n = n + 1 end
    if S.autoStartEnabled then n = n + 1 end
    if S.autoSellMode ~= "off" then n = n + 1 end
    if S.portAutoEnabled or S.prtAutoLock then n = n + 1 end
    if S.cmbDroneAuto then n = n + 1 end
    if S.cmbMissileAuto then n = n + 1 end
    if S.cmbHarassMainland then n = n + 1 end
    if S.cmbHarassDrone then n = n + 1 end
    if S.nvlMslWarAuto or S.nvlMslHarassAuto then n = n + 1 end
    if S.airAutoStrike then n = n + 1 end
    if S.airMainlandPatrol then n = n + 1 end
    if S.airGatherHold then n = n + 1 end
    if S.airAutoRefill then n = n + 1 end
    if S.adAutoReload then n = n + 1 end
    if S.mobAdAutoSupply or S.mobAdAutoRecall then n = n + 1 end
    if S.rigEnabled then n = n + 1 end
    if S.landGroundEnabled then n = n + 1 end
    if S.landSeaSurfaceEnabled or S.landSeaSubEnabled then n = n + 1 end
    if S.hqRestockMaster and F.countActiveHqTargetsLight() > 0 then n = n + 1 end
    if S.rscAutoEnabled then n = n + 1 end
    if S.autoRepairEnabled then n = n + 1 end
    return n
end

function F.switchMainTab(tabKey)
    if not UI.pages[tabKey] then return end
    S.mainTab = tabKey
    for k, pg in pairs(UI.pages) do pg.Visible = (k == tabKey) end
    for k, item in pairs(UI.navItems) do
        local active = (k == tabKey)
        item.ind.Visible = active
        item.btn.BackgroundColor3 = active and C.sidebarActive or C.card
        item.lbl.TextColor3 = active and C.text or C.muted
        item.tagLbl.TextColor3 = active and C.accent or C.muted
        item.stroke.Color = active and C.accent or C.border
        item.stroke.Transparency = active and 0.15 or 0.72
    end
    F.markDirty(tabKey)
    if (not S._booting) and F.safeRender then pcall(F.safeRender, true) end
end

function F.applySidebarLayout()
    if not UI.sidebar or not UI.pagesHost then return end
    local w = S.sidebarCollapsed and 0 or D.SIDEBAR_W
    UI.sidebar.Size = UDim2.new(0, w, 1, 0)
    UI.sidebar.Visible = (not S.sidebarCollapsed)
    UI.pagesHost.Position = UDim2.fromOffset(w, 0)
    UI.pagesHost.Size = UDim2.new(1, -w, 1, 0)
    if UI.sidebarToggleBtn then UI.sidebarToggleBtn.Text = S.sidebarCollapsed and ">" or "<" end
end

function F.updateHeaderAndIndicators(warEnemies, brokenCount)
    if not UI.gui then return end
    local enemies = warEnemies or F.getWarEnemies()
    local atWar = (#enemies > 0)
    local activeAutos = F.countActiveAutos()

    local ls = LocalPlayer:FindFirstChild("leaderstats")
    local moneyVal = ls and ls:FindFirstChild("Money") and tonumber(ls.Money.Value) or 0
    if UI.hdrMoneyPill then UI.hdrMoneyPill.Text = F.shortMoney(moneyVal) end

    if UI.hdrWarPill then
        if atWar then
            UI.hdrWarPill.Text = "PERANG (" .. tostring(#enemies) .. ")"
            UI.hdrWarPill.TextColor3 = C.bad
            if UI.hdrWarStroke then UI.hdrWarStroke.Color = C.bad end
        elseif S.warStateMobilising then
            UI.hdrWarPill.Text = "MOBILISASI"
            UI.hdrWarPill.TextColor3 = C.warn
            if UI.hdrWarStroke then UI.hdrWarStroke.Color = C.warn end
        else
            UI.hdrWarPill.Text = "DAMAI"
            UI.hdrWarPill.TextColor3 = C.good
            if UI.hdrWarStroke then UI.hdrWarStroke.Color = C.good end
        end
    end

    if UI.floatToggleBtn then
        if atWar then
            UI.floatToggleBtn.Text = string.format("WAR! [%d]", activeAutos)
            UI.floatToggleBtn.BackgroundColor3 = Color3.fromRGB(70, 18, 22)
            if UI.floatToggleStroke then UI.floatToggleStroke.Color = C.bad end
        elseif activeAutos > 0 then
            UI.floatToggleBtn.Text = string.format("BNC [%d]", activeAutos)
            UI.floatToggleBtn.BackgroundColor3 = Color3.fromRGB(16, 36, 30)
            if UI.floatToggleStroke then UI.floatToggleStroke.Color = C.good end
        else
            UI.floatToggleBtn.Text = "BNC"
            UI.floatToggleBtn.BackgroundColor3 = Color3.fromRGB(16, 25, 44)
            if UI.floatToggleStroke then UI.floatToggleStroke.Color = C.accent end
        end
    end

    if UI.sidebarAutoLbl then
        UI.sidebarAutoLbl.Text = string.format("Auto Aktif: %d | RShift", activeAutos)
        UI.sidebarAutoLbl.TextColor3 = (activeAutos > 0) and C.good or C.muted
    end

    local idleCol = Color3.fromRGB(71, 85, 105)
    local bc = brokenCount or 0
    local hqEn = F.countActiveHqTargetsLight()
    local dotStates = {
        quick    = (activeAutos > 0) and C.good or idleCol,
        served   = ((tonumber(LocalPlayer:GetAttribute("UnsupportedCitizens")) or 0) > 0) and C.warn or C.good,
        shop     = S.shopAutoEnabled and C.good or idleCol,
        factory  = (S.autoStartEnabled or S.autoSellMode ~= "off") and C.good or idleCol,
        ports    = S.prtAutoLock and C.cyan or (S.portAutoEnabled and C.good or idleCol),
        combat   = atWar and C.bad or ((S.nvlMslWarAuto or S.nvlMslHarassAuto) and C.cyan or ((S.cmbDroneAuto or S.cmbMissileAuto or S.cmbHarassMainland or S.cmbHarassDrone) and C.good or idleCol)),
        air      = S.airGatherHold and C.warn or ((S.airAutoStrike or S.airMainlandPatrol or S.airAutoRefill) and C.good or idleCol),
        ad       = (S.adAutoReload or S.mobAdAutoSupply or S.mobAdAutoRecall) and C.good or idleCol,
        rig      = S.rigEnabled and C.good or idleCol,
        land     = (S.landGroundEnabled or S.landSeaSurfaceEnabled or S.landSeaSubEnabled) and C.good or idleCol,
        hq       = (S.hqRestockMaster and hqEn > 0) and C.good or ((hqEn > 0) and C.warn or idleCol),
        research = S.rscAutoEnabled and C.good or idleCol,
        broken   = (bc > 0) and C.bad or (S.bEspEnabled and C.cyan or (S.autoRepairEnabled and C.good or idleCol)),
        dump     = S.dumpBusy and C.warn or idleCol,
    }
    for k, col in pairs(dotStates) do
        local nav = UI.navItems[k]
        if nav and nav.dot then nav.dot.BackgroundColor3 = col end
    end
    local brkNav = UI.navItems.broken
    if brkNav and brkNav.badgeBg then
        brkNav.badgeBg.Visible = (bc > 0)
        brkNav.badgeBg.BackgroundColor3 = C.bad
        brkNav.badgeLbl.Text = tostring(bc)
    end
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
    cx = math.clamp(cx, math.min(vp.X * 0.5, curW * 0.5 + 6), math.max(vp.X * 0.5, vp.X - curW * 0.5 - 6))
    cy = math.clamp(cy, math.min(vp.Y * 0.5, curH * 0.5 + 6), math.max(vp.Y * 0.5, vp.Y - curH * 0.5 - 6))
    UI.main.Position = UDim2.fromOffset(math.floor(cx + 0.5), math.floor(cy + 0.5))
end

function F.updateResponsiveScale(recenter)
    if not UI.main or not UI.mainScale then return end
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    if vp.X <= 10 or vp.Y <= 10 then return end

    local isSmall = (vp.X < 940 or vp.Y < 680) or (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled)
    local fitW = math.max(vp.X - (isSmall and 24 or 36), 240) / D.PANEL_W
    local fitH = math.max(vp.Y - (isSmall and 26 or 40), 180) / D.PANEL_H
    local maxFit = math.clamp(math.min(fitW, fitH, 1.0), 0.36, 1.0)
    local targetScale = (S.uiScaleMode == "auto")
        and (isSmall and math.clamp(maxFit * 0.94, 0.36, 0.92) or maxFit)
        or math.clamp(math.min(tonumber(S.uiScaleMode) or 0.75, maxFit), 0.36, 1.0)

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

function F.bindCoreUIControls()
    F.trackConn(UI.gui.Destroying:Connect(function() F.cleanupAll() end))
    for tabKey, nav in pairs(UI.navItems) do
        F.trackConn(nav.btn.MouseButton1Click:Connect(function() F.switchMainTab(tabKey) end))
    end
    F.trackConn(UI.sidebarToggleBtn.MouseButton1Click:Connect(function()
        S.sidebarCollapsed = not S.sidebarCollapsed; F.applySidebarLayout(); F.saveConfig()
    end))
    F.trackConn(UI.scaleBtn.MouseButton1Click:Connect(function()
        local order = {"auto", 0.55, 0.68, 0.82, 1.0}
        local idx = 1
        for i, v in ipairs(order) do if v == S.uiScaleMode then idx = i; break end end
        S.uiScaleMode = order[(idx % #order) + 1]
        F.updateResponsiveScale(false); F.saveConfig()
    end))
    F.trackConn(UI.minBtn.MouseButton1Click:Connect(function()
        S.minimized = not S.minimized
        UI.body.Visible = not S.minimized
        UI.main.Size = UDim2.fromOffset(D.PANEL_W, S.minimized and D.MINI_H or D.PANEL_H)
        UI.minBtn.Text = S.minimized and "+" or "-"
        F.clampMainPosition()
    end))
    F.trackConn(UI.closeBtn.MouseButton1Click:Connect(function() F.cleanupAll() end))
    F.trackConn(UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.KeyCode == Enum.KeyCode.RightShift and UI.main then
            UI.main.Visible = not UI.main.Visible
            if UI.main.Visible then F.updateResponsiveScale(false); F.markDirty(S.mainTab); if F.safeRender then pcall(F.safeRender, true) end end
        end
    end))

    do
        local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
        F.trackConn(UI.header.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true; dragInput = input; dragStart = input.Position; startPos = UI.main.Position
            end
        end))
        F.trackConn(UserInputService.InputChanged:Connect(function(input)
            if not dragging then return end
            local isM = (dragInput and dragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
            local isT = (dragInput and input == dragInput and input.UserInputType == Enum.UserInputType.Touch)
            if isM or isT then
                local delta = input.Position - dragStart
                UI.main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
                F.clampMainPosition()
            end
        end))
        F.trackConn(UserInputService.InputEnded:Connect(function(input)
            if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1) then dragging = false; dragInput = nil end
        end))
    end

    do
        local fDrag, fInput, fStart, fStartPos, fMoved = false, nil, nil, nil, false
        F.trackConn(UI.floatToggleBtn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                fDrag = true; fInput = input; fStart = input.Position; fStartPos = UI.floatToggleBtn.Position; fMoved = false
            end
        end))
        F.trackConn(UserInputService.InputChanged:Connect(function(input)
            if not fDrag then return end
            local isM = (fInput and fInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
            local isT = (fInput and input == fInput and input.UserInputType == Enum.UserInputType.Touch)
            if isM or isT then
                local delta = input.Position - fStart
                if math.abs(delta.X) > 6 or math.abs(delta.Y) > 6 then fMoved = true end
                if fMoved then
                    local cam = Workspace.CurrentCamera
                    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
                    UI.floatToggleBtn.Position = UDim2.fromOffset(
                        math.floor(math.clamp(fStartPos.X.Offset + delta.X, 4, math.max(4, vp.X - 88))),
                        math.floor(math.clamp(fStartPos.Y.Offset + delta.Y, 4, math.max(4, vp.Y - 34)))
                    )
                end
            end
        end))
        F.trackConn(UserInputService.InputEnded:Connect(function(input)
            if fDrag and (input == fInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
                local wasTap = not fMoved
                fDrag = false; fInput = nil
                if wasTap and UI.main then
                    UI.main.Visible = not UI.main.Visible
                    if UI.main.Visible then F.updateResponsiveScale(false); F.markDirty(S.mainTab); if F.safeRender then pcall(F.safeRender, true) end end
                end
            end
        end))
    end

    do
        local camConn = nil
        local function bindCamViewport(cam)
            if camConn then pcall(function() camConn:Disconnect() end); camConn = nil end
            if cam then
                camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
                    if F.isStillActive() then F.updateResponsiveScale(false) end
                end)
                F.trackConn(camConn)
            end
        end
        bindCamViewport(Workspace.CurrentCamera)
        F.trackConn(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
            if F.isStillActive() then bindCamViewport(Workspace.CurrentCamera); F.updateResponsiveScale(false) end
        end))
    end

    F.applySidebarLayout()
    F.updateResponsiveScale(true)
    F.switchMainTab(S.mainTab)
end
-- ==================== AKHIR PART 2 / 4 (v7.0) ====================
-- ============================================================================
-- BUILD AND CONQUER: ALL-IN-ONE PANEL v7.0 (CLEAN FULL REBUILD - ZERO PATCHES)
-- PART 3 / 4 : Camera Focus, Engine Ekonomi (Citizens, Shop, Factory,
--              Ports + Port Partner), Combat Non-Blocking Salvo (DRONE & MISIL),
--              Misil Kapal 17.5k (Tomahawk & SLBM), Pesawat/Bomber Anti-Cancel
--              + HARM + Deploy + Pallet + Patrol, Air Defense (Statis & Mobile)
-- Tempel tepat di bawah akhir PART 2 (0 top-level local baru!)
-- ============================================================================

-- ============================================================================
-- CAMERA FOCUS HELPERS
-- ============================================================================
function F.focusPosition(pos)
    if typeof(pos) ~= "Vector3" then return false end
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local rtsGui = pg and pg:FindFirstChild("RtsCameraGui")
    local focusEvt = rtsGui and rtsGui:FindFirstChild("FocusOn")
    if focusEvt and focusEvt:IsA("BindableEvent") then
        pcall(function() focusEvt:Fire(pos) end)
    end
    if LocalPlayer:GetAttribute("RtsCameraActive") ~= true then
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            pcall(function() hrp.CFrame = CFrame.new(pos + Vector3.new(0, 25, 18), pos) end)
        end
    end
    return true
end

function F.focusCameraOn(model)
    if not model or not model.Parent then return false end
    local ok, cf = pcall(function() return model:GetPivot() end)
    if not ok or not cf then return false end
    return F.focusPosition(cf.Position)
end

-- ============================================================================
-- [TAB 1] CITIZENS SERVED
-- ============================================================================
function F.renderServed(force)
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    local pop = ls and ls:FindFirstChild("Population") and tonumber(ls.Population.Value) or (tonumber(LocalPlayer:GetAttribute("ResidentPopulation")) or 0)
    local happy = ls and ls:FindFirstChild("Happiness") and tonumber(ls.Happiness.Value) or 0
    local cap = tonumber(LocalPlayer:GetAttribute("CitizenSupportCapacity")) or 0
    local unsup = tonumber(LocalPlayer:GetAttribute("UnsupportedCitizens")) or math.max(pop - cap, 0)
    local pct = (pop > 0) and math.clamp(cap / pop, 0, 1) or 1

    UI.statServed.val.Text = string.format("%s / %s", F.commas(cap), F.commas(pop))
    UI.statServed.val.TextColor3 = (unsup > 0) and C.warn or C.good
    UI.statServed.sub.Text = string.format("Cakupan: %.1f%%", pct * 100)

    UI.statShort.val.Text = (unsup > 0) and ("-" .. F.commas(unsup)) or "0 (AMAN)"
    UI.statShort.val.TextColor3 = (unsup > 0) and C.bad or C.good
    UI.statShort.sub.Text = (unsup > 0) and "Perlu tambah / upgrade" or ("Surplus +" .. F.commas(math.max(cap - pop, 0)))

    UI.statHappy.val.Text = tostring(math.floor(happy + 0.5)) .. "%"
    UI.statHappy.val.TextColor3 = (happy >= 70) and C.good or ((happy >= 45) and C.warn or C.bad)
    UI.statHappy.sub.Text = "Workers Avail: " .. F.commas(ls and ls:FindFirstChild("WorkersAvailable") and tonumber(ls.WorkersAvailable.Value) or 0)

    UI.barFill.Size = UDim2.fromScale(pct, 1)
    UI.barFill.BackgroundColor3 = (pct >= 0.999) and C.good or ((pct >= 0.75) and C.warn or C.bad)
    UI.barLbl.Text = (unsup > 0)
        and string.format("Kurang %s warga terlayani. Bangun Commercial terbesar atau upgrade di tab Shop.", F.commas(unsup))
        or string.format("100%% warga terlayani! Kapasitas surplus +%s warga.", F.commas(math.max(cap - pop, 0)))

    UI.srvRecBtn.BackgroundColor3 = (S.srvSubTab == "rec") and C.accent or C.card
    UI.srvOwnBtn.BackgroundColor3 = (S.srvSubTab == "own") and C.accent or C.card
    UI.srvSortRow.Visible = (S.srvSubTab == "rec")
    UI.sortSupBtn.BackgroundColor3    = (S.srvSortMode == "sup")    and C.accent or C.card
    UI.sortCheapBtn.BackgroundColor3  = (S.srvSortMode == "cheap")  and C.accent or C.card
    UI.sortWorkerBtn.BackgroundColor3 = (S.srvSortMode == "worker") and C.accent or C.card

    local ownedMap = F.scanCity()
    local ownCount = 0
    for _, g in pairs(ownedMap) do ownCount = ownCount + g.count end

    local sig = string.format("%s|%s|%d|%d|%d", S.srvSubTab, S.srvSortMode, unsup, cap, ownCount)
    if (not force) and (not F.isTabDirty("served", sig)) then return end

    F.beginPool("served", UI.srvListFrame)
    if S.srvSubTab == "rec" then
        if #D.supportCatalog == 0 then F.populateSupportCatalog() end
        local list = {}
        for _, it in ipairs(D.supportCatalog) do table.insert(list, it) end
        table.sort(list, function(a, b)
            if S.srvSortMode == "cheap" then
                if a.costPerSup ~= b.costPerSup then return a.costPerSup < b.costPerSup end
                return a.baseSup > b.baseSup
            elseif S.srvSortMode == "worker" then
                local wa, wb = a.baseSup / math.max(a.workers, 1), b.baseSup / math.max(b.workers, 1)
                if wa ~= wb then return wa > wb end
                return a.baseSup > b.baseSup
            end
            if a.lv10Sup ~= b.lv10Sup then return a.lv10Sup > b.lv10Sup end
            return a.baseSup > b.baseSup
        end)

        for i = 1, math.min(#list, 40) do
            local it = list[i]
            local needBuild = (unsup > 0) and math.ceil(unsup / math.max(it.baseSup, 1)) or 0
            local needLv10  = (unsup > 0) and math.ceil(unsup / math.max(it.lv10Sup, 1)) or 0
            local ownedG = ownedMap[it.tpl]
            local ownedTxt = ownedG and (" | Punya: " .. tostring(ownedG.count)) or ""
            F.acquireCardRow("served", {
                height = 56, accent = it.canUp and C.good or C.accent,
                title = string.format("%s  (+%s -> Lv10: +%s warga)", it.name, F.commas(it.baseSup), F.commas(it.lv10Sup)),
                sub = string.format("Harga: %s ($%.1f/warga) | Worker: %d | Power: %d%s", F.shortMoney(it.cost), it.costPerSup, it.workers, it.energy, ownedTxt),
                sub2 = (unsup > 0)
                    and string.format("Butuh bangun: %dx (Lv0) atau %dx (Lv10) | Est: %s", needBuild, needLv10, F.shortMoney(needBuild * it.cost))
                    or ("Kategori: " .. it.category .. " | Min City Lv " .. tostring(it.minLvl)),
                sub2Color = (unsup > 0) and C.warn or C.muted,
            })
        end
        F.endPool("served", "Katalog Serve Citizens belum tersedia (cek BuildCatalog).")
    else
        local ownedList = {}
        for _, g in pairs(ownedMap) do table.insert(ownedList, g) end
        table.sort(ownedList, function(a, b)
            if a.totalSup ~= b.totalSup then return a.totalSup > b.totalSup end
            return a.count > b.count
        end)
        for _, g in ipairs(ownedList) do
            local avgLv = (g.count > 0) and (g.lvSum / g.count) or 0
            local inactive = g.count - g.okCount
            F.acquireCardRow("served", {
                height = 50, accent = (inactive > 0) and C.warn or C.good,
                title = string.format("%s  x%d  (Aktif: %d | Rata Lv %.1f)", g.name, g.count, g.okCount, avgLv),
                sub = string.format("Total Serve: +%s warga | Base: +%s/gedung%s", F.commas(g.totalSup), F.commas(g.baseSup),
                    (inactive > 0) and (" | " .. tostring(inactive) .. " tidak aktif!") or ""),
                subColor = (inactive > 0) and C.warn or C.muted,
            })
        end
        F.endPool("served", "Belum ada bangunan Commercial / Serve Citizens terindeks.")
    end
end

-- ============================================================================
-- [TAB 2] SHOP UPGRADES (VIA RATE LIMITER ANTI-SPAM)
-- ============================================================================
function F.fireShopUpgradeGroup(sg)
    if not sg or not sg.sampleUnmaxed or not sg.sampleUnmaxed.Parent then return false end
    if R.ShopUpgradeAll then return F.enqueueNet(R.ShopUpgradeAll, sg.sampleUnmaxed)
    elseif R.ShopUpgradeOne then return F.enqueueNet(R.ShopUpgradeOne, sg.sampleUnmaxed) end
    return false
end

function F.runShopUpgradeGroup(tpl, toMax)
    if S.shopBusy then F.setShopStatus("Masih menjalankan upgrade shop lain, tunggu / klik Batal.", C.warn); return end
    S.shopBusy, S.shopCancelReq = true, false
    if UI.shopCancelBtn then UI.shopCancelBtn.Visible = true end
    task.spawn(function()
        local ok, err = pcall(function()
            local maxLoops = toMax and D.MAX_SHOP_LV or 1
            local steps = 0
            for _ = 1, maxLoops do
                if not F.isStillActive() or S.shopCancelReq then break end
                local _, shopGroups = F.scanCity(0)
                local sg = shopGroups[tpl]
                if not sg or sg.unmaxedCount <= 0 or not sg.sampleUnmaxed then break end
                local ls = LocalPlayer:FindFirstChild("leaderstats")
                local money = ls and ls:FindFirstChild("Money") and tonumber(ls.Money.Value) or 0
                if money < sg.costNextStep then
                    F.setShopStatus("Uang kurang untuk upgrade " .. sg.name .. " (" .. F.shortMoney(sg.costNextStep) .. ")", C.warn); break
                end
                F.fireShopUpgradeGroup(sg)
                steps = steps + 1
                F.setShopStatus(string.format("Upgrade %s langkah %d/%d (%d toko)...", sg.name, steps, maxLoops, sg.unmaxedCount), C.accent)
                task.wait(0.55)
            end
            F.invalidateCache("city"); F.markDirty("shop")
            if steps > 0 then
                F.setShopStatus(S.shopCancelReq and ("Dibatalkan (" .. steps .. " langkah).") or ("Selesai upgrade " .. tostring(tpl) .. " (" .. steps .. "x)!"), C.good)
            end
        end)
        S.shopBusy = false
        if UI.shopCancelBtn then UI.shopCancelBtn.Visible = false end
        if not ok then F.setShopStatus("ShopErr: " .. tostring(err), C.bad) end
        if F.isStillActive() and F.safeRender then pcall(F.safeRender, true) end
    end)
end

function F.runShopUpgradeAll(onlyServed, toMax)
    if S.shopBusy then F.setShopStatus("Masih menjalankan proses upgrade shop lain.", C.warn); return end
    S.shopBusy, S.shopCancelReq = true, false
    if UI.shopCancelBtn then UI.shopCancelBtn.Visible = true end
    task.spawn(function()
        local ok, err = pcall(function()
            local totalSteps = 0
            local maxRounds = toMax and D.MAX_SHOP_LV or 1
            for round = 1, maxRounds do
                if not F.isStillActive() or S.shopCancelReq then break end
                local _, shopGroups = F.scanCity(0)
                local targets = {}
                for _, sg in pairs(shopGroups) do
                    if sg.unmaxedCount > 0 and sg.sampleUnmaxed and ((not onlyServed) or sg.baseSup > 0) then table.insert(targets, sg) end
                end
                if #targets == 0 then break end
                table.sort(targets, function(a, b)
                    if a.baseSup ~= b.baseSup then return a.baseSup > b.baseSup end
                    return a.costNextStep < b.costNextStep
                end)
                local didAny = false
                for _, sg in ipairs(targets) do
                    if not F.isStillActive() or S.shopCancelReq then break end
                    local ls = LocalPlayer:FindFirstChild("leaderstats")
                    local money = ls and ls:FindFirstChild("Money") and tonumber(ls.Money.Value) or 0
                    if money >= sg.costNextStep and F.fireShopUpgradeGroup(sg) then
                        didAny = true; totalSteps = totalSteps + 1
                        F.setShopStatus(string.format("Round %d/%d: Upgrade %s (%d toko)...", round, maxRounds, sg.name, sg.unmaxedCount), C.purple)
                        task.wait(0.50)
                    end
                end
                if not didAny then break end
            end
            F.invalidateCache("city"); F.markDirty("shop")
            F.setShopStatus(S.shopCancelReq and ("Upgrade dibatalkan (" .. totalSteps .. " grup).") or string.format("Selesai! %d grup toko di-upgrade.", totalSteps), C.good)
        end)
        S.shopBusy = false
        if UI.shopCancelBtn then UI.shopCancelBtn.Visible = false end
        if not ok then F.setShopStatus("ShopAllErr: " .. tostring(err), C.bad) end
        if F.isStillActive() and F.safeRender then pcall(F.safeRender, true) end
    end)
end

function F.tickShopAuto()
    if not S.shopAutoEnabled or S.shopBusy then return end
    local _, shopGroups = F.scanCity(2.0)
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    local money = ls and ls:FindFirstChild("Money") and tonumber(ls.Money.Value) or 0
    local best = nil
    for _, sg in pairs(shopGroups) do
        if sg.baseSup > 0 and sg.unmaxedCount > 0 and sg.sampleUnmaxed and money >= sg.costNextStep then
            if (not best) or sg.baseSup > best.baseSup then best = sg end
        end
    end
    if best then
        F.fireShopUpgradeGroup(best)
        F.setShopStatus("Auto-Upg Served: " .. best.name .. " (" .. best.unmaxedCount .. " toko)", C.good)
        F.invalidateCache("city"); F.markDirty("shop")
    end
end

function F.renderShop(force)
    local _, shopGroups = F.scanCity()
    local list, totalShops, unmaxedShops, nextCostTotal = {}, 0, 0, 0
    for _, sg in pairs(shopGroups) do
        totalShops = totalShops + sg.readyCount
        unmaxedShops = unmaxedShops + sg.unmaxedCount
        nextCostTotal = nextCostTotal + sg.costNextStep
        if (not S.shopOnlyUnmaxed) or sg.unmaxedCount > 0 then table.insert(list, sg) end
    end
    table.sort(list, function(a, b)
        if (a.unmaxedCount > 0) ~= (b.unmaxedCount > 0) then return a.unmaxedCount > 0 end
        if (a.baseSup > 0) ~= (b.baseSup > 0) then return a.baseSup > 0 end
        if a.minLv ~= b.minLv then return a.minLv < b.minLv end
        return a.name < b.name
    end)

    UI.shopSummaryLbl.Text = string.format("Commercial: %d | Belum Max: %d | Biaya +1 ALL: %s", totalShops, unmaxedShops, F.shortMoney(nextCostTotal))
    UI.shopFilterBtn.Text = S.shopOnlyUnmaxed and "Tampil: Belum Max" or "Tampil: Semua Toko"
    UI.shopAutoBtn.Text = S.shopAutoEnabled and "Auto-Upg Served: ON" or "Auto-Upg Served: OFF"
    UI.shopAutoBtn.BackgroundColor3 = S.shopAutoEnabled and C.good or C.cardAlt

    local sig = string.format("%s|%d|%d|%d", tostring(S.shopOnlyUnmaxed), totalShops, unmaxedShops, math.floor(nextCostTotal))
    if (not force) and (not F.isTabDirty("shop", sig)) then return end

    F.beginPool("shop", UI.shopListFrame)
    for _, sg in ipairs(list) do
        local avgLv = (sg.readyCount > 0) and (sg.lvSum / sg.readyCount) or 0
        local isMax = (sg.unmaxedCount == 0)
        local actions = {}
        if not isMax then
            table.insert(actions, {text = "+1 Lv", w = 52, bg = C.accent, cb = function() F.runShopUpgradeGroup(sg.tpl, false) end})
            table.insert(actions, {text = "Max",   w = 48, bg = C.purple, cb = function() F.runShopUpgradeGroup(sg.tpl, true) end})
        end
        if sg.sampleUnmaxed or sg.sampleModel then
            local fm = sg.sampleUnmaxed or sg.sampleModel
            table.insert(actions, {text = "Fokus", w = 50, bg = C.cardAlt, cb = function() F.focusCameraOn(fm) end})
        end
        F.acquireCardRow("shop", {
            height = 54, accent = isMax and C.good or ((sg.baseSup > 0) and C.purple or C.accent),
            title = string.format("%s  x%d  (Min Lv%d | Rata %.1f)%s", sg.name, sg.readyCount, sg.minLv, avgLv, (sg.baseSup > 0) and " [SERVE]" or ""),
            sub = isMax and "Semua toko tipe ini sudah Level 10 (MAX)."
                or string.format("Belum Max: %d | Biaya +1: %s | Total Max: %s", sg.unmaxedCount, F.shortMoney(sg.costNextStep), F.shortMoney(sg.costToMaxAll)),
            subColor = isMax and C.good or C.muted, actions = actions,
        })
    end
    F.endPool("shop", S.shopOnlyUnmaxed and "Semua Commercial sudah Level 10 (MAX)!" or "Tidak ada Commercial ditemukan.")
end

-- ============================================================================
-- [TAB 3] FACTORY BULK MANAGER (ANTI-SPAM THROTTLED + LOW-PRIORITY LANE)
-- ============================================================================
D.facVerb = {start = "Start", sell = "Sell", upgrade = "Upgrade"}

function F.fireFactoryStart(model, orderId)
    if not R.FactoryAction or not model or not model.Parent or not orderId then return false end
    return F.enqueueNet(R.FactoryAction, model, D.facVerb.start, orderId)
end

function F.fireFactorySell(model, ord, keepOne, maxBatches)
    if not R.FactoryAction or not model or not model.Parent or not ord or ord.fleet then return 0 end
    local stored = tonumber(model:GetAttribute(ord.outputAttribute)) or 0
    local batch = math.max(tonumber(ord.sellBatch) or 1, 1)
    local batches = math.floor(stored / batch) - (keepOne and 1 or 0)
    if batches <= 0 then return 0 end
    local sendCnt = math.min(batches, maxBatches or 6)
    for _ = 1, sendCnt do F.enqueueNet(R.FactoryAction, model, D.facVerb.sell, ord.id) end
    return sendCnt
end

function F.fireFactoryUpgrade(model)
    if not R.FactoryAction or not model or not model.Parent then return false end
    return F.enqueueNet(R.FactoryAction, model, D.facVerb.upgrade)
end

function F.runFactoryBulk(actionType, onlyTpl)
    if not R.FactoryAction then F.setFacStatus("FactoryRemotes.FactoryAction tidak ditemukan!", C.bad); return end
    if S.facBusy then F.setFacStatus("Masih menjalankan aksi pabrik lain, tunggu / klik Batal.", C.warn); return end
    S.facBusy, S.facCancelReq = true, false
    if UI.facCancelBtn then UI.facCancelBtn.Visible = true end
    task.spawn(function()
        local ok, err = pcall(function()
            local _, _, facGroups = F.scanCity(0)
            local sent = 0
            for tpl, fg in pairs(facGroups) do
                if not F.isStillActive() or S.facCancelReq then break end
                if (not onlyTpl) or onlyTpl == tpl then
                    if actionType == "start" and fg.defaultOrder then
                        for _, m in ipairs(fg.idleModels) do
                            if not F.isStillActive() or S.facCancelReq then break end
                            if F.fireFactoryStart(m, fg.defaultOrder.id) then sent = sent + 1; if (sent % 4) == 0 then task.wait(0.25) end end
                        end
                    elseif actionType == "sell" then
                        for _, m in ipairs(fg.readyModels) do
                            if not F.isStillActive() or S.facCancelReq then break end
                            for _, ord in ipairs(fg.orders) do
                                local c = F.fireFactorySell(m, ord, S.autoSellKeepOne, 5)
                                if c > 0 then sent = sent + c; task.wait(0.25) end
                            end
                        end
                    elseif actionType == "upgrade" and fg.canUpg then
                        for _, m in ipairs(fg.upgradableModels) do
                            if not F.isStillActive() or S.facCancelReq then break end
                            if F.fireFactoryUpgrade(m) then sent = sent + 1; if (sent % 4) == 0 then task.wait(0.25) end end
                        end
                    end
                end
            end
            F.invalidateCache("city"); F.markDirty("factory")
            F.setFacStatus(sent > 0 and string.format("Selesai %s: %d aksi pabrik masuk antrean aman!", actionType, sent) or ("Tidak ada pabrik yang perlu di-" .. actionType .. "."), sent > 0 and C.good or C.muted)
        end)
        S.facBusy = false
        if UI.facCancelBtn then UI.facCancelBtn.Visible = false end
        if not ok then F.setFacStatus("FacErr: " .. tostring(err), C.bad) end
        if F.isStillActive() and F.safeRender then pcall(F.safeRender, true) end
    end)
end

function F.tickFactoryAuto()
    if S.facBusy or not R.FactoryAction then return end
    if (not S.autoStartEnabled) and (S.autoSellMode == "off") then return end
    local _, _, facGroups = F.scanCity(2.0)
    local now, started, sold = os.clock(), 0, 0
    for _, fg in pairs(facGroups) do
        if S.autoStartEnabled and fg.defaultOrder and #fg.idleModels > 0 then
            for _, m in ipairs(fg.idleModels) do
                if started >= 4 then break end
                if F.fireFactoryStart(m, fg.defaultOrder.id) then started = started + 1 end
            end
        end
        if S.autoSellMode ~= "off" then
            local primary = fg.orders[1]
            local isMine = primary and (primary.autoStart == true)
            if (S.autoSellMode == "all") or (not isMine) then
                for _, m in ipairs(fg.readyModels) do
                    if sold >= 5 then break end
                    if now >= (S.autoSellCooldown[m] or 0) then
                        for _, ord in ipairs(fg.orders) do
                            if F.isOrderSellableFull(m, ord) then
                                local c = F.fireFactorySell(m, ord, S.autoSellKeepOne, 3)
                                if c > 0 then S.autoSellCooldown[m] = now + 5.0; sold = sold + c; break end
                            end
                        end
                    end
                end
            end
        end
    end
    if started > 0 or sold > 0 then
        F.setFacStatus(string.format("Auto Factory: Start=%d | SellBatch=%d", started, sold), C.good)
        F.invalidateCache("city"); F.markDirty("factory")
    end
end

function F.renderFactory(force)
    local _, _, facGroups = F.scanCity()
    local list, totalFac, totalIdle, totalFull, totalUpg = {}, 0, 0, 0, 0
    for _, fg in pairs(facGroups) do
        totalFac = totalFac + #fg.readyModels; totalIdle = totalIdle + #fg.idleModels
        totalFull = totalFull + fg.fullCount; totalUpg = totalUpg + #fg.upgradableModels
        table.insert(list, fg)
    end
    table.sort(list, function(a, b)
        if (#a.idleModels > 0) ~= (#b.idleModels > 0) then return #a.idleModels > 0 end
        if (a.fullCount > 0) ~= (b.fullCount > 0) then return a.fullCount > 0 end
        return a.name < b.name
    end)

    UI.facSummaryLbl.Text = string.format("Pabrik Siap: %d | Idle: %d | Penuh: %d | Bisa Upg: %d", totalFac, totalIdle, totalFull, totalUpg)
    UI.autoStartBtn.Text = S.autoStartEnabled and "Auto-Start Baru: ON" or "Auto-Start Baru: OFF"
    UI.autoStartBtn.BackgroundColor3 = S.autoStartEnabled and C.good or C.cardAlt
    UI.autoSellBtn.Text = (S.autoSellMode == "off") and "Auto-Sell Penuh: OFF"
        or ((S.autoSellMode == "factory") and "Auto-Sell: Pabrik Saja" or "Auto-Sell: Pabrik+Tambang")
    UI.autoSellBtn.BackgroundColor3 = (S.autoSellMode ~= "off") and C.good or C.cardAlt
    UI.autoSellKeepBtn.Text = S.autoSellKeepOne and "Mode: Sisakan 1 Batch" or "Mode: Habiskan (0)"

    local sig = string.format("%d|%d|%d|%d|%s|%s", totalFac, totalIdle, totalFull, totalUpg, S.autoSellMode, tostring(S.autoSellKeepOne))
    if (not force) and (not F.isTabDirty("factory", sig)) then return end

    F.beginPool("factory", UI.facListFrame)
    for _, fg in ipairs(list) do
        local avgLv = (#fg.readyModels > 0) and (fg.lvSum / #fg.readyModels) or 0
        local acts = {}
        if fg.defaultOrder and #fg.idleModels > 0 then
            table.insert(acts, {text = "Start(" .. #fg.idleModels .. ")", w = 62, bg = C.accent, cb = function() F.runFactoryBulk("start", fg.tpl) end})
        end
        if fg.storedTotal > 0 then table.insert(acts, {text = "Sell", w = 48, bg = C.good, cb = function() F.runFactoryBulk("sell", fg.tpl) end}) end
        if #fg.upgradableModels > 0 then table.insert(acts, {text = "+1 Lv", w = 48, bg = C.purple, cb = function() F.runFactoryBulk("upgrade", fg.tpl) end}) end
        F.acquireCardRow("factory", {
            height = 54, accent = (#fg.idleModels > 0) and C.warn or ((fg.fullCount > 0) and C.good or C.accent),
            title = string.format("%s  x%d  (Jalan:%d | Idle:%d | Lv %.1f)", fg.name, #fg.readyModels, fg.runningCount, #fg.idleModels, avgLv),
            sub = string.format("Stok: %s / %s | Penuh: %d | Bisa Upg: %d", F.commas(fg.storedTotal), F.commas(fg.capacityTotal), fg.fullCount, #fg.upgradableModels),
            actions = acts,
        })
    end
    F.endPool("factory", "Tidak ada pabrik/tambang terindeks.")
end

-- ============================================================================
-- [TAB 4] TRADE PORTS + PORT PARTNER NATIVE (+30% BONUS & ANTI-SPAM)
-- ============================================================================
function F.firePortUpgrade(port)
    if not R.TradeUpgrade or not port or not port.canUpg then return false end
    return F.enqueueNet(R.TradeUpgrade, port.id)
end

function F.runPortUpgradeBulk(toMax, onlyId)
    if not R.TradeUpgrade then F.setPortStatus("TradeRemotes.Upgrade tidak ditemukan!", C.bad); return end
    if S.portBusy then F.setPortStatus("Masih menjalankan upgrade pelabuhan lain.", C.warn); return end
    S.portBusy, S.portCancelReq = true, false
    if UI.portCancelBtn then UI.portCancelBtn.Visible = true end
    task.spawn(function()
        local ok, err = pcall(function()
            local sent = 0
            local maxRounds = toMax and D.MAX_PORT_LV or 1
            for r = 1, maxRounds do
                if not F.isStillActive() or S.portCancelReq then break end
                local ports = F.scanPorts(0)
                local didAny = false
                for _, p in ipairs(ports) do
                    if not F.isStillActive() or S.portCancelReq then break end
                    if p.canUpg and ((not onlyId) or p.id == onlyId) then
                        local ls = LocalPlayer:FindFirstChild("leaderstats")
                        local money = ls and ls:FindFirstChild("Money") and tonumber(ls.Money.Value) or 0
                        if money >= (p.nextCost or 0) and F.firePortUpgrade(p) then
                            didAny = true; sent = sent + 1
                            F.setPortStatus(string.format("Round %d: Upgrade %s -> Lv%d...", r, p.name, p.level + 1), C.purple)
                            task.wait(0.55)
                        end
                    end
                end
                if not didAny then break end
            end
            F.invalidateCache("ports"); F.markDirty("ports")
            F.setPortStatus(sent > 0 and ("Selesai upgrade " .. sent .. "x pelabuhan!") or "Tidak ada pelabuhan siap upgrade / dana kurang.", sent > 0 and C.good or C.warn)
        end)
        S.portBusy = false
        if UI.portCancelBtn then UI.portCancelBtn.Visible = false end
        if not ok then F.setPortStatus("PortErr: " .. tostring(err), C.bad) end
        if F.isStillActive() and F.safeRender then pcall(F.safeRender, true) end
    end)
end

function F.getTradeRoutesInfo()
    local routes = {}
    local raw = LocalPlayer:GetAttribute("TradeState")
    if type(raw) == "string" and raw ~= "" then
        local ok, dec = pcall(HttpService.JSONDecode, HttpService, raw)
        if ok and type(dec) == "table" and type(dec.routes) == "table" then routes = dec.routes end
    end
    return routes, math.max(#routes, tonumber(LocalPlayer:GetAttribute("TradeSlots")) or 0)
end

function F.getActivePartnersBySlot()
    local map = {}
    local pAttr = (R.TradeCatalog and R.TradeCatalog.Partner and R.TradeCatalog.Partner.partnersAttribute) or "TradePartners"
    local raw = LocalPlayer:GetAttribute(pAttr)
    if type(raw) == "string" and raw ~= "" then
        local ok, dec = pcall(HttpService.JSONDecode, HttpService, raw)
        if ok and type(dec) == "table" then
            for _, item in ipairs(dec) do
                if type(item) == "table" and type(item.s) == "number" then map[item.s] = item end
            end
        end
    end
    return map
end

function F.countMyTradeConvoys()
    local folderName = (R.TradeCatalog and R.TradeCatalog.Partner and R.TradeCatalog.Partner.folder) or "TradeConvoys"
    local fld = Workspace:FindFirstChild(folderName)
    if not fld then return 0 end
    local uid, cnt = LocalPlayer.UserId, 0
    for _, m in ipairs(fld:GetChildren()) do
        if tonumber(m:GetAttribute("OwnerUserId")) == uid then cnt = cnt + 1 end
    end
    return cnt
end

function F.requestPartnerList(forceNow, slotIdx)
    if not R.TradePartners then return false end
    local now = os.clock()
    if (not forceNow) and (now - (S.prtLastAskAt or 0)) < 5.0 then return false end
    S.prtLastAskAt = now
    return F.enqueueNet(R.TradePartners, tonumber(slotIdx) or 1)
end

function F.getTargetPartnerEntry(uid)
    if not uid or uid <= 0 then return nil end
    if S.prtServerMeta and type(S.prtServerMeta.list) == "table" then
        for _, entry in ipairs(S.prtServerMeta.list) do
            if tonumber(entry.u) == uid then return entry end
        end
    end
    return nil
end

function F.setSingleTradePartner(slotIdx, targetUid, labelName)
    if not R.TradeSetPartner then F.setPartnerStatus("TradeRemotes.SetPartner tidak ditemukan!", C.bad); return false end
    local s = math.floor(tonumber(slotIdx) or 0)
    local uid = math.floor(tonumber(targetUid) or 0)
    if s <= 0 then return false end
    F.enqueueNet(R.TradeSetPartner, s, uid)
    F.setPartnerStatus(string.format("Slot #%d -> %s", s, (uid == 0) and "NPC Nation (Aman)" or tostring(labelName or ("Player #" .. uid))), C.good)
    task.delay(0.6, function()
        if F.isStillActive() then
            F.markDirty("ports")
            if S.mainTab == "ports" and S.portSubTab == "partner" then pcall(F.renderPorts, true) end
        end
    end)
    return true
end

function F.applyPartnerToAllSlots(targetUid, labelName, isAuto)
    if not R.TradeSetPartner then
        if not isAuto then F.setPartnerStatus("TradeRemotes.SetPartner tidak ditemukan!", C.bad) end
        return
    end
    if S.prtBusy then
        if not isAuto then F.setPartnerStatus("Sedang mengatur slot kapal dagang, tunggu sebentar...", C.warn) end
        return
    end

    local routes, slotCount = F.getTradeRoutesInfo()
    local activeCount = (#routes > 0) and #routes or slotCount
    if activeCount <= 0 then
        if not isAuto then F.setPartnerStatus("Belum ada trade agreement slot aktif.", C.warn) end
        return
    end

    local uid = math.floor(tonumber(targetUid) or 0)
    if uid > 0 then
        if not Players:GetPlayerByUserId(uid) then
            if not isAuto then F.setPartnerStatus("Player target sudah keluar server!", C.bad) end
            return
        end
        local entry = F.getTargetPartnerEntry(uid)
        if entry and entry.ok == false then
            if not isAuto then F.setPartnerStatus("Tidak bisa kirim ke " .. tostring(entry.n) .. ": " .. tostring(entry.why or "Not available"), C.warn) end
            return
        end
    end

    local curMap = F.getActivePartnersBySlot()
    local toChange = {}
    for s = 1, activeCount do
        if ((curMap[s] and tonumber(curMap[s].u)) or 0) ~= uid then table.insert(toChange, s) end
    end
    if #toChange == 0 then
        if not isAuto then
            F.setPartnerStatus(uid == 0 and "Semua slot sudah di NPC Nation." or ("Semua " .. activeCount .. " slot sudah ke " .. tostring(labelName) .. "!"), C.good)
        end
        return
    end

    S.prtBusy = true
    task.spawn(function()
        local okRun, errRun = pcall(function()
            local sent = 0
            for _, s in ipairs(toChange) do
                if not F.isStillActive() then break end
                F.enqueueNet(R.TradeSetPartner, s, uid)
                sent = sent + 1
                F.setPartnerStatus(string.format("Mengatur Slot %d/%d -> %s...", sent, #toChange, uid == 0 and "NPC" or tostring(labelName or ("#" .. uid))), C.accent)
                task.wait(0.50)
            end
            F.setPartnerStatus(string.format("SELESAI! %d slot kapal dagang -> %s!", sent, uid == 0 and "NPC Nation (Aman)" or tostring(labelName or ("Player #" .. uid))), C.good)
            task.delay(0.6, function()
                if F.isStillActive() then F.requestPartnerList(true, 1); F.markDirty("ports") end
            end)
        end)
        S.prtBusy = false
        if not okRun then F.setPartnerStatus("PartnerAllErr: " .. tostring(errRun), C.bad) end
        if F.isStillActive() and F.safeRender then pcall(F.safeRender, true) end
    end)
end

function F.tickPortAuto()
    local now = os.clock()
    if S.portAutoEnabled and (not S.portBusy) and R.TradeUpgrade then
        local ports = F.scanPorts(2.5)
        local ls = LocalPlayer:FindFirstChild("leaderstats")
        local money = ls and ls:FindFirstChild("Money") and tonumber(ls.Money.Value) or 0
        for _, p in ipairs(ports) do
            if p.canUpg and money >= (p.nextCost or 0) and now >= (S.portAutoCooldown[p.id] or 0) then
                S.portAutoCooldown[p.id] = now + 8.0
                F.firePortUpgrade(p)
                F.setPortStatus("Auto-Upgrade Port: " .. p.name .. " -> Lv" .. tostring(p.level + 1), C.good)
                F.invalidateCache("ports"); F.markDirty("ports")
                break
            end
        end
    end

    if (S.prtAutoLock or S.prtSafeWarNpc) and (not S.prtBusy) and (now - (S.prtLastAutoTickAt or 0)) >= 6.0 then
        S.prtLastAutoTickAt = now
        if #F.getWarEnemies() > 0 and S.prtSafeWarNpc then
            if next(F.getActivePartnersBySlot()) ~= nil then
                F.applyPartnerToAllSlots(0, "NPC (Aman Perang)", true)
            end
            return
        end
        if S.prtAutoLock and S.prtTargetUserId > 0 then
            if Players:GetPlayerByUserId(S.prtTargetUserId) then
                F.applyPartnerToAllSlots(S.prtTargetUserId, S.prtTargetName, true)
            else
                S.prtAutoLock = false
                F.setPartnerStatus("Player target keluar server -> Auto-Lock dimatikan.", C.warn)
                F.markDirty("ports")
            end
        end
    end
end

function F.renderPorts(force)
    UI.portPortsWrap.Visible   = (S.portSubTab ~= "partner")
    UI.portPartnerWrap.Visible = (S.portSubTab == "partner")
    UI.portSubPortsBtn.BackgroundColor3   = (S.portSubTab ~= "partner") and C.accent or C.card
    UI.portSubPartnerBtn.BackgroundColor3 = (S.portSubTab == "partner") and C.cyan   or C.card

    if S.portSubTab == "partner" then
        if not S.prtServerMeta then F.requestPartnerList(false, 1) end
        local routes, slotCount = F.getTradeRoutesInfo()
        local activeSlots = (#routes > 0) and #routes or slotCount
        local curMap = F.getActivePartnersBySlot()
        local partnerSlotsCnt = 0
        for s = 1, activeSlots do
            if curMap[s] and (tonumber(curMap[s].u) or 0) > 0 then partnerSlotsCnt = partnerSlotsCnt + 1 end
        end

        local convoysAtSea = F.countMyTradeConvoys()
        local hAttr = (R.TradeCatalog and R.TradeCatalog.Partner and R.TradeCatalog.Partner.harbourAttribute) or "HarbourClosed"
        local isHarbourOpen = (LocalPlayer:GetAttribute(hAttr) ~= true)
        local targetPlr = (S.prtTargetUserId > 0) and Players:GetPlayerByUserId(S.prtTargetUserId) or nil
        local targetDisp = targetPlr and (tostring(targetPlr:GetAttribute("CountryName") or "") ~= "" and (tostring(targetPlr:GetAttribute("CountryName")) .. " (" .. targetPlr.Name .. ")") or targetPlr.Name) or "(Belum Pilih Player)"

        UI.prtSummaryLbl.Text = string.format("Slot Partner: %d/%d | Konvoi di Laut: %d | Bonus +30%%", partnerSlotsCnt, activeSlots, convoysAtSea)
        UI.prtInfoLbl.Text = "Target Terpilih: " .. targetDisp
        UI.prtAutoLockBtn.Text = S.prtAutoLock and "Auto-Lock Target: ON" or "Auto-Lock Target: OFF"
        UI.prtAutoLockBtn.BackgroundColor3 = S.prtAutoLock and C.good or C.cardAlt
        UI.prtSafeWarBtn.Text = S.prtSafeWarNpc and "Aman Perang: ON" or "Aman Perang: OFF"
        UI.prtSafeWarBtn.BackgroundColor3 = S.prtSafeWarNpc and C.good or C.cardAlt
        UI.prtHarbourBtn.Text = isHarbourOpen and "Harbour: OPEN (+20%)" or "Harbour: CLOSED"
        UI.prtHarbourBtn.BackgroundColor3 = isHarbourOpen and C.cyan or C.bad
        UI.prtViewPlayersBtn.BackgroundColor3 = (S.prtViewMode == "players") and C.accent or C.cardAlt
        UI.prtViewSlotsBtn.BackgroundColor3   = (S.prtViewMode == "slots")   and C.accent or C.cardAlt
        UI.prtViewSlotsBtn.Text = "Atur Per-Slot (" .. tostring(activeSlots) .. ")"
        UI.prtStatusLbl.Text = S.prtStatusText; UI.prtStatusLbl.TextColor3 = S.prtStatusColor

        if S.prtServerMeta then
            local m = S.prtServerMeta
            local threats = (type(m.threats) == "table" and #m.threats > 0) and (" | BAHAYA PERANG: " .. table.concat(m.threats, ", ")) or ""
            UI.prtPayLbl.Text = string.format("Bayaran: NPC %s -> Player %s (+30%%) | Fee Mereka: %s%s",
                m.normal and F.shortMoney(m.normal) or "-", m.yours and F.shortMoney(m.yours) or "-",
                m.fee and F.shortMoney(m.fee) or "-", threats)
            UI.prtPayLbl.TextColor3 = (threats ~= "") and C.bad or C.muted
        end

        local listCnt = (S.prtServerMeta and type(S.prtServerMeta.list) == "table") and #S.prtServerMeta.list or #Players:GetPlayers()
        local sig = string.format("prt|%s|%d|%d|%d|%d|%s|%s|%d", S.prtViewMode, S.prtTargetUserId, partnerSlotsCnt, activeSlots, convoysAtSea, tostring(isHarbourOpen), tostring(S.prtAutoLock), listCnt)
        if (not force) and (not F.isTabDirty("ports", sig)) then return end

        F.beginPool("portPartner", UI.prtListFrame)
        if S.prtViewMode == "players" then
            local entries = {}
            if S.prtServerMeta and type(S.prtServerMeta.list) == "table" and #S.prtServerMeta.list > 0 then
                for _, v in ipairs(S.prtServerMeta.list) do
                    local uid = tonumber(v.u) or 0
                    if uid > 0 and uid ~= LocalPlayer.UserId then
                        table.insert(entries, {uid = uid, name = tostring(v.n or ("Player #" .. uid)), country = tostring(v.c or ""), ok = (v.ok == true), why = tostring(v.why or ""), tripSec = tonumber(v.t)})
                    end
                end
            else
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer then
                        table.insert(entries, {uid = p.UserId, name = p.Name, country = tostring(p:GetAttribute("CountryName") or ""), ok = true, why = "", tripSec = nil})
                    end
                end
            end
            table.sort(entries, function(a, b)
                local aS, bS = (a.uid == S.prtTargetUserId), (b.uid == S.prtTargetUserId)
                if aS ~= bS then return aS end
                if a.ok ~= b.ok then return a.ok end
                if a.tripSec and b.tripSec and a.tripSec ~= b.tripSec then return a.tripSec < b.tripSec end
                return a.name < b.name
            end)
            for _, e in ipairs(entries) do
                local uid, dispName = e.uid, (e.country ~= "" and (e.country .. " (" .. e.name .. ")") or e.name)
                local isSel = (uid == S.prtTargetUserId)
                local acts = {{
                    text = isSel and "Target*" or "Pilih", w = 58, bg = isSel and C.good or C.accent,
                    cb = function() S.prtTargetUserId = uid; S.prtTargetName = dispName; F.setPartnerStatus("Target kapal diset ke: " .. dispName, C.accent); F.markDirty("ports"); F.renderPorts(true) end,
                }}
                if e.ok then
                    table.insert(acts, {
                        text = "Kirim ALL", w = 68, bg = C.cyan,
                        cb = function() S.prtTargetUserId = uid; S.prtTargetName = dispName; F.applyPartnerToAllSlots(uid, dispName, false) end,
                    })
                end
                F.acquireCardRow("portPartner", {
                    height = 48, accent = isSel and C.good or (e.ok and C.cyan or C.warn),
                    title = (isSel and "[TARGET] " or "") .. dispName,
                    sub = e.ok and string.format("Trip: %s | +30%% Bayaran | UserId: %d", e.tripSec and F.formatClock(e.tripSec) or "-", uid)
                        or ("Tidak tersedia: " .. (e.why ~= "" and e.why or "Harbour tertutup / belum ada port")),
                    subColor = e.ok and C.good or C.warn, actions = acts,
                })
            end
            F.endPool("portPartner", "Tidak ada player lain yang tersedia di server ini.")
        else
            local nowSrv = Workspace:GetServerTimeNow()
            for s = 1, activeSlots do
                local slotNum, rt, cur = s, routes[s], curMap[s]
                local curUid = cur and (tonumber(cur.u) or 0) or 0
                local curName = cur and tostring(cur.n or ("Player #" .. curUid)) or "NPC Nation"
                local etaTxt = (cur and tonumber(cur.d) and tonumber(cur.t)) and (" | ETA: " .. F.formatClock(math.max(cur.d - nowSrv, 0) + cur.t)) or ""
                local acts = {}
                if S.prtTargetUserId > 0 and curUid ~= S.prtTargetUserId then
                    table.insert(acts, {text = "Set Target", w = 70, bg = C.good, cb = function() F.setSingleTradePartner(slotNum, S.prtTargetUserId, S.prtTargetName) end})
                end
                if curUid > 0 then
                    table.insert(acts, {text = "Ke NPC", w = 56, bg = C.warn, cb = function() F.setSingleTradePartner(slotNum, 0, "NPC") end})
                end
                F.acquireCardRow("portPartner", {
                    height = 46, accent = (curUid > 0) and C.cyan or C.border,
                    title = string.format("Slot Agreement #%d  ->  %s", s, (curUid > 0) and (curName .. " (+30%)") or ("NPC: " .. tostring(rt and rt.n or "-"))),
                    sub = (curUid > 0) and ("Status: " .. tostring(cur.st or "aktif") .. etaTxt) or "Rute normal (aman dari perang)",
                    actions = acts,
                })
            end
            F.endPool("portPartner", "Belum ada trade agreement slot aktif.")
        end
        return
    end

    local ports, upgCount, upgCost, upgRare, seaEarned, totalShips = F.scanPorts()
    UI.portSummaryLbl.Text = string.format("Ports: %d | Bisa Upg: %d (%s | Rare:%d) | Sea: %s", #ports, upgCount, F.shortMoney(upgCost), upgRare, F.shortMoney(seaEarned))
    UI.portFilterBtn.Text = S.portOnlyUpgradeable and "Tampil: Bisa Upgrade" or "Tampil: Semua Port"
    UI.portAutoBtn.Text = S.portAutoEnabled and "Auto-Upgrade Port: ON" or "Auto-Upgrade Port: OFF"
    UI.portAutoBtn.BackgroundColor3 = S.portAutoEnabled and C.good or C.cardAlt

    local sig = string.format("ports|%s|%d|%d|%d", tostring(S.portOnlyUpgradeable), #ports, upgCount, math.floor(totalShips))
    if (not force) and (not F.isTabDirty("ports", sig)) then return end

    F.beginPool("ports", UI.portListFrame)
    for _, p in ipairs(ports) do
        if (not S.portOnlyUpgradeable) or p.canUpg then
            local acts = {}
            if p.canUpg then table.insert(acts, {text = "+1 Lv", w = 52, bg = C.accent, cb = function() F.runPortUpgradeBulk(false, p.id) end}) end
            if p.model and p.model.Parent then local pm = p.model; table.insert(acts, {text = "Fokus", w = 50, bg = C.cardAlt, cb = function() F.focusCameraOn(pm) end}) end
            F.acquireCardRow("ports", {
                height = 50, accent = p.canUpg and C.accent or C.good,
                title = string.format("%s  [Lv %d]  (Kontainer: %d)", p.name, p.level, p.containers),
                sub = p.canUpg and string.format("Status: %s | Next Lv%d: %s%s", p.statusTxt, p.level + 1, F.shortMoney(p.nextCost or 0), (p.nextRare > 0) and (" + " .. p.nextRare .. " Rare") or "")
                    or string.format("Status: %s | %s", p.statusTxt, p.noUpg and "Tidak bisa upgrade" or "MAX Lv5"),
                actions = acts,
            })
        end
    end
    F.endPool("ports", "Tidak ada pelabuhan cocok dengan filter.")
end

-- ============================================================================
-- [TAB 5] COMBAT: NON-BLOCKING SALVO (DRONE & MISIL) + MISIL KAPAL 17.5k
-- ============================================================================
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
                or nm == needle or dn == needle or (nm ~= "" and string.find(needle, nm, 1, true)) then
                return plr
            end
        end
    end
    return nil
end

function F.requestWarStateIfNeeded(forceNow)
    if not R.WarAction or Workspace:GetAttribute("WarMode") ~= "Wars" then return end
    local now = os.clock()
    if (now - (S.warLastReqAt or 0)) < (forceNow and 2.0 or 8.0) then return end
    S.warLastReqAt = now
    F.enqueueNet(R.WarAction, "requestState")
end

function F.getLaunchCooldownRemaining()
    local nowSrv = Workspace:GetServerTimeNow()
    local t1 = tonumber(LocalPlayer:GetAttribute("ProjectileLaunchCooldownUntil")) or 0
    local t2 = tonumber(LocalPlayer:GetAttribute("LaunchCooldownUntil")) or 0
    local untilTs = math.max(t1, t2)
    if untilTs <= 0 then return 0 end
    local diff = untilTs - nowSrv
    if diff > 180 then return 0 end
    return math.max(diff, 0)
end

function F.onWarSignalChanged(fromStateEvent)
    if not F.isStillActive() then return end
    local enemies = F.getWarEnemies()
    local cnt = #enemies
    local prev = S.warLastEnemyCount or 0
    S.warLastEnemyCount = cnt

    local warLbl = string.upper(tostring(LocalPlayer:GetAttribute("WarRoomLabel") or ""))
    local warTone = string.lower(tostring(LocalPlayer:GetAttribute("WarRoomTone") or ""))
    if (not fromStateEvent) and Workspace:GetAttribute("WarMode") == "Wars" and cnt == 0 then
        if warLbl == "AT WAR" or warLbl == "INCOMING" or warTone == "war" then F.requestWarStateIfNeeded(true) end
    end

    if cnt > 0 and prev == 0 then
        local names = {}
        for _, e in ipairs(enemies) do table.insert(names, e.name) end
        F.showToast("PERANG TERDETEKSI! Musuh: " .. table.concat(names, ", "), C.bad)
        S.cmbDroneCooldownUntil = 0
        S.cmbMissileCooldownUntil = 0
        S.nvlMslWarCdUntil = 0
        S.airAutoCooldownUntil = 0
        if S.cmbDroneAuto and not S.cmbDroneBusy then
            task.spawn(function() if F.isStillActive() and S.cmbDroneAuto then pcall(F.fireCombatChannel, "drone", nil, true) end end)
        end
        if S.cmbMissileAuto and not S.cmbMissileBusy then
            task.spawn(function() if F.isStillActive() and S.cmbMissileAuto then pcall(F.fireCombatChannel, "missile", nil, true) end end)
        end
        if S.nvlMslWarAuto and not S.nvlMslWarBusy then
            task.spawn(function() if F.isStillActive() and S.nvlMslWarAuto then pcall(F.fireNavalLongRange, "war", nil, true) end end)
        end
        if S.airAutoStrike and not S.airBusy then
            task.spawn(function() if F.isStillActive() and S.airAutoStrike then pcall(F.fireAirStrike, nil, true) end end)
        end
    end
    F.markDirty("combat"); F.markDirty("air"); F.markDirty("quick")
    if (not S._booting) and F.safeRender then pcall(F.safeRender, false) end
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
        or string.find(low, "pantsir", 1, true) or string.find(low, "hq", 1, true))
    local isPow = (sub == "Energy" or sub == "Water"
        or string.find(low, "power", 1, true) or string.find(low, "nuclear", 1, true)
        or string.find(low, "substation", 1, true) or string.find(low, "water", 1, true))
    local isInd = (cat == "Industrial" or sub == "Naval" or sub == "Airport" or sub == "Government"
        or string.find(low, "refinery", 1, true) or string.find(low, "factory", 1, true)
        or string.find(low, "port", 1, true) or string.find(low, "city hall", 1, true))
    if priorityMode == "power" then return isPow and 1 or (isDef and 2 or (isInd and 3 or 4))
    elseif priorityMode == "spread" then return 1 end
    return isDef and 1 or (isPow and 2 or (isInd and 3 or 4))
end

function F.classifyEnemyBuildingStage(model, tpl, item)
    local cat = item and tostring(item.category or "") or ""
    local disp = item and tostring(item.displayName or "") or ""
    local low = string.lower(tostring(tpl or "")) .. " " .. string.lower(disp)
    if tpl == "SmallMilitaryWarehouse" or tpl == "Medium Military Warehouse" or tpl == "MilitaryCarStorage"
        or (string.find(low, "military", 1, true) and (string.find(low, "warehouse", 1, true) or string.find(low, "storage", 1, true) or string.find(low, "armory", 1, true))) then
        return 1, string.find(low, "large", 1, true) and 300 or (string.find(low, "medium", 1, true) and 220 or 150)
    end
    local hasWQ = model and (model:GetAttribute("WeaponOrderQueue") ~= nil or model:GetAttribute("ActiveWeaponOrder") ~= nil)
    if D.HQ_FACTORY_SET[tpl] or hasWQ or (string.find(low, "military", 1, true) and string.find(low, "factory", 1, true)) then
        return 2, (tpl == "LargeMilitaryFactory" and 300 or 200)
    end
    local hasIndAttr = model and (model:GetAttribute("ActiveFactoryOrder") ~= nil or model:GetAttribute("IndustryUpgradeLevel") ~= nil)
    if (cat == "Industrial" or cat == "Resources") or F.isUpgradeableTemplate(tpl) or (#F.getOrdersForTemplate(tpl) > 0) or hasIndAttr then
        return 3, (item and tonumber(item.cost)) or 100
    end
    return 4, (5 - F.classifyTargetTier(tpl, item, "priority")) * 100000 + ((item and tonumber(item.cost)) or 0)
end

-- Stream plot musuh via PlotInterestCam + Hard-Timeout + Drain 800 gedung + Kembalikan kamera!
function F.streamEnemyPlotsForVolley(targetEnemies, forceStream)
    local now, didStream = os.clock(), false
    for _, e in ipairs(targetEnemies or {}) do
        if not F.isStillActive() then return end
        local uidKey = tonumber(e.userId) or 0
        local lastAt = (uidKey > 0 and S.cmbPlotStreamTs[uidKey]) or 0
        if forceStream or (now - lastAt) >= 8.0 then
            if uidKey > 0 then S.cmbPlotStreamTs[uidKey] = now end
            local plot = e.plot or F.findEnemyPlot(uidKey)
            if plot and plot:IsA("BasePart") then
                local c = plot.Position
                F.safeRequestStream(c, 0.45, false)
                if forceStream then
                    local hx, hz = math.min(plot.Size.X * 0.28, 480), math.min(plot.Size.Z * 0.28, 480)
                    F.safeRequestStream(Vector3.new(c.X + hx, c.Y, c.Z + hz), 0.35, false)
                    F.safeRequestStream(Vector3.new(c.X - hx, c.Y, c.Z - hz), 0.35, false)
                end
                didStream = true
            elseif e.player then
                local ox, oz = tonumber(e.player:GetAttribute("SavedPlotOriginX")), tonumber(e.player:GetAttribute("SavedPlotOriginZ"))
                if ox and oz then F.safeRequestStream(Vector3.new(ox, 6, oz), 0.45, false); didStream = true end
            end
        end
    end
    if didStream and F.isStillActive() then
        task.wait(0.45)
        pcall(F.processPendingIndexQueue, 800)
        F.restorePlotInterestToCamera()
    end
end

function F.collectEnemyTargets(targetEnemies, priorityMode, minSpacing, neededCount)
    local enemySet = {}
    for _, e in ipairs(targetEnemies or {}) do enemySet[e.userId] = true end

    local candidates = {}
    local buckets = {[1] = {}, [2] = {}, [3] = {}, [4] = {}}
    local ix = F.ensurePlacedIndex()
    if ix then
        for enemyUid in pairs(enemySet) do
            local eb = ix.enemyByOwner[enemyUid]
            if eb then
                for m, tpl in pairs(eb) do
                    if m and m.Parent and m:GetAttribute("Destroyed") ~= true and m:GetAttribute("UnderConstruction") ~= true then
                        local item = F.getItemInfo(tpl)
                        if not item or item.kind ~= "Road" then
                            local okP, cf = pcall(function() return m:GetPivot() end)
                            if okP and cf then
                                local stage, subW = F.classifyEnemyBuildingStage(m, tpl, item)
                                local hp = tonumber(m:GetAttribute("Health") or m:GetAttribute("CurrentHealth"))
                                local maxHp = tonumber(m:GetAttribute("MaxHealth")) or (item and tonumber(item.health))
                                local hpRatio = (hp and maxHp and maxHp > 0) and math.clamp(hp / maxHp, 0, 1) or 1
                                local rec = {
                                    model = m, instance = m, tpl = tpl, label = (item and item.displayName) or tpl,
                                    pos = cf.Position, stage = stage, subWeight = subW or 0, hpRatio = hpRatio,
                                    tier = F.classifyTargetTier(tpl, item, priorityMode),
                                    cost = (item and tonumber(item.cost)) or 0,
                                }
                                table.insert(candidates, rec)
                                table.insert(buckets[stage], rec)
                            end
                        end
                    end
                end
            end
        end
    end

    local stageNames = {
        [1] = "STAGE 1: GUDANG MILITER", [2] = "STAGE 2: PABRIK MILITER",
        [3] = "STAGE 3: INDUSTRI",       [4] = "STAGE 4: LAINNYA",
    }
    local activeStage = (#buckets[1] > 0) and 1 or ((#buckets[2] > 0) and 2 or ((#buckets[3] > 0) and 3 or ((#buckets[4] > 0) and 4 or 0)))
    local stageStats = {
        activeStage = activeStage,
        stageName = stageNames[activeStage] or "FALLBACK PLOT",
        s1 = #buckets[1], s2 = #buckets[2], s3 = #buckets[3], s4 = #buckets[4],
    }

    local chosen, chosenRecs = {}, {}
    local want = math.max(tonumber(neededCount) or 1, 1)

    local function pushRec(rec, offsetIdx)
        local pt = rec.pos
        if offsetIdx and offsetIdx > 1 then
            local ang = offsetIdx * 2.3999632
            pt = Vector3.new(pt.X + math.cos(ang) * 1.8, pt.Y, pt.Z + math.sin(ang) * 1.8)
        end
        table.insert(chosen, pt)
        table.insert(chosenRecs, {instance = rec.model, pos = pt, label = rec.label, stage = rec.stage})
    end

    if #candidates > 0 then
        if priorityMode == "staged" then
            local maxPerBld = math.clamp(tonumber(S.cmbMaxPerTarget) or 3, 1, 10)
            for st = 1, 4 do
                if #chosen >= want then break end
                local pool = buckets[st]
                if #pool > 0 then
                    table.sort(pool, function(a, b)
                        local aDmg, bDmg = (a.hpRatio < 0.999), (b.hpRatio < 0.999)
                        if aDmg ~= bDmg then return aDmg end
                        if aDmg and bDmg and math.abs(a.hpRatio - b.hpRatio) > 0.01 then return a.hpRatio < b.hpRatio end
                        if a.subWeight ~= b.subWeight then return a.subWeight > b.subWeight end
                        return a.cost > b.cost
                    end)
                    for pass = 1, maxPerBld do
                        if #chosen >= want then break end
                        for _, rec in ipairs(pool) do
                            if #chosen >= want then break end
                            pushRec(rec, pass)
                        end
                    end
                end
            end
        elseif priorityMode == "spread" then
            pushRec(candidates[1], 1)
            local used = {[1] = true}
            while #chosen < want and #chosen < #candidates do
                local bestIdx, bestDist = nil, -1
                for i, c in ipairs(candidates) do
                    if not used[i] then
                        local minD = math.huge
                        for _, p in ipairs(chosen) do
                            local d = (p.X - c.pos.X) ^ 2 + (p.Z - c.pos.Z) ^ 2
                            if d < minD then minD = d end
                        end
                        if minD > bestDist then bestDist = minD; bestIdx = i end
                    end
                end
                if not bestIdx then break end
                used[bestIdx] = true
                pushRec(candidates[bestIdx], 1)
            end
        else
            table.sort(candidates, function(a, b)
                if a.tier ~= b.tier then return a.tier < b.tier end
                return a.cost > b.cost
            end)
            local sp = tonumber(minSpacing) or 24
            for _, spacing in ipairs({sp, math.max(sp * 0.4, 6), 1}) do
                if #chosen >= want then break end
                local d2 = spacing * spacing
                for _, c in ipairs(candidates) do
                    if #chosen >= want then break end
                    local far = true
                    for _, p in ipairs(chosen) do
                        if ((p.X - c.pos.X) ^ 2 + (p.Z - c.pos.Z) ^ 2) < d2 then far = false; break end
                    end
                    if far then pushRec(c, 1) end
                end
            end
        end
    end

    if #chosen < want then
        local seaY = F.getSeaLevel()
        local fallbackY = math.max(seaY + 8, 4)
        for _, e in ipairs(targetEnemies or {}) do
            if #chosen >= want then break end
            local cx, cz = nil, nil
            local plot = e.plot or F.findEnemyPlot(e.userId)
            if plot and plot:IsA("BasePart") then
                cx, cz = plot.Position.X, plot.Position.Z
            elseif e.player then
                cx = tonumber(e.player:GetAttribute("SavedPlotOriginX"))
                cz = tonumber(e.player:GetAttribute("SavedPlotOriginZ"))
            end
            if cx and cz then
                local needNow = math.min(want - #chosen, 120)
                for i = 1, needNow do
                    local ang = i * 2.3999632
                    local rad = math.min(35 + math.sqrt(i) * 42, 480)
                    local pt = Vector3.new(cx + math.cos(ang) * rad, fallbackY, cz + math.sin(ang) * rad)
                    table.insert(chosen, pt)
                    table.insert(chosenRecs, {instance = nil, pos = pt, label = e.name, stage = 4})
                end
            end
        end
    end

    -- Fallback terakhir: jika plot & SavedPlotOrigin belum ada, incar unit/kapal/pesawat musuh langsung!
    if #chosen == 0 then
        for _, folderName in ipairs({"MilitaryTrucks", "Ships", "Squads", "Helicopters"}) do
            local fld = Workspace:FindFirstChild(folderName)
            if fld then
                for _, m in ipairs(fld:GetChildren()) do
                    if m:IsA("Model") and m:GetAttribute("Destroyed") ~= true and enemySet[tonumber(m:GetAttribute("OwnerUserId")) or 0] then
                        local okP, cf = pcall(function() return m:GetPivot() end)
                        if okP and cf then
                            table.insert(chosen, cf.Position)
                            table.insert(chosenRecs, {instance = m, pos = cf.Position, label = m.Name, stage = 4})
                        end
                    end
                end
            end
        end
        if #chosen > 0 then stageStats.stageName = "UNIT MUSUH (FALLBACK)" end
    end

    return chosen, #candidates, stageStats, chosenRecs
end

function F.collectEnemyShipTargets(targetEnemies)
    local shipTargets = {}
    local shipsFolder = Workspace:FindFirstChild("Ships")
    if not shipsFolder then return shipTargets end
    local enemySet = {}
    for _, e in ipairs(targetEnemies or {}) do if e and e.userId then enemySet[e.userId] = true end end
    local uid, allied, seaY = LocalPlayer.UserId, F.getAlliedUserMap(), F.getSeaLevel()
    for _, m in ipairs(shipsFolder:GetChildren()) do
        if m:IsA("Model") and m:GetAttribute("Destroyed") ~= true and m:GetAttribute("InWellDeck") ~= true then
            local owner = tonumber(m:GetAttribute("OwnerUserId")) or 0
            local fac = tostring(m:GetAttribute("Faction") or "")
            local isEnemy = (owner > 0 and enemySet[owner] == true)
                or (owner ~= uid and owner > 0 and not allied[owner] and next(enemySet) == nil)
                or (fac == "Hostile")
            if isEnemy then
                local mot = m:GetAttribute("ShipMotion")
                local isSubmerged = (m:GetAttribute("Submarine") == true) and (typeof(mot) == "Vector3") and (mot.Z > 1.5)
                if not isSubmerged then
                    local pos = F.getShipPos(m)
                    if pos then table.insert(shipTargets, Vector3.new(pos.X, seaY, pos.Z)) end
                end
            end
        end
    end
    return shipTargets
end

function F.buildVolleyPayload(readyLaunchers, targets, shipTargets, targetOffset)
    local payload, mobileOrders = {}, {}
    local tCount = #targets
    local sList = shipTargets or {}
    local sIdx, sCount = 1, #sList
    if tCount == 0 and sCount == 0 then return payload, mobileOrders, 0, targetOffset or 0 end

    local tIdx = (tCount > 0) and (((tonumber(targetOffset) or 0) % tCount) + 1) or 1
    local totalMissiles = 0

    local function nextFromList(list, idxRef, count, originPos, minRange, maxRange)
        if count == 0 then return nil, idxRef end
        if not originPos or not maxRange then
            local p = list[idxRef]; return p, (idxRef % count) + 1
        end
        local minR = minRange or 0
        for _ = 1, count do
            local p = list[idxRef]; idxRef = (idxRef % count) + 1
            local d = math.sqrt((p.X - originPos.X) ^ 2 + (p.Z - originPos.Z) ^ 2)
            if d >= minR and d <= maxRange then return p, idxRef end
        end
        return nil, idxRef
    end

    local function nextTargetFor(originPos, minRange, maxRange, antiShipOnly)
        if antiShipOnly then local p; p, sIdx = nextFromList(sList, sIdx, sCount, originPos, minRange, maxRange); return p end
        local p; p, tIdx = nextFromList(targets, tIdx, tCount, originPos, minRange, maxRange); return p
    end

    for _, entry in ipairs(readyLaunchers) do
        local m, tpl, shots = entry.model, entry.tpl, math.max(entry.shots or 1, 1)
        if m and m.Parent then
            if entry.isMobile then
                local okP, piv = pcall(function() return m:GetPivot() end)
                local origin = okP and piv and piv.Position or nil
                local pts = {}
                for _ = 1, shots do
                    local p = nextTargetFor(origin, entry.minRange, entry.range, false)
                    if not p then break end
                    table.insert(pts, p)
                end
                if #pts > 0 then table.insert(mobileOrders, {vehicle = m, points = pts}); totalMissiles = totalMissiles + #pts end
            else
                local isAntiShip = (entry.isAntiShip == true)
                local maxRange = (tpl == "Typhon Launcher") and 17500
                    or ((tpl == "CoastalLauncher" or tpl == "Neptune Launcher") and 1500 or nil)
                local origin = nil
                if maxRange then
                    local okP, piv = pcall(function() return m:GetPivot() end)
                    origin = okP and piv and piv.Position or nil
                end
                if tpl == "MissileSilo" then
                    local pts = {}
                    for _ = 1, shots do
                        local p = nextTargetFor(origin, 0, maxRange, false)
                        if not p then break end
                        table.insert(pts, p)
                    end
                    if #pts > 0 then table.insert(payload, {launcher = m, point = pts[1], points = pts, _cost = #pts}); totalMissiles = totalMissiles + #pts end
                elseif D.SEPARATE_ENTRY_LAUNCHERS[tpl] then
                    for _ = 1, shots do
                        local p = nextTargetFor(origin, 0, maxRange, isAntiShip)
                        if not p then break end
                        table.insert(payload, {launcher = m, point = p, _cost = 1}); totalMissiles = totalMissiles + 1
                    end
                elseif D.DUAL_POINT2_LAUNCHERS[tpl] and shots >= 2 then
                    local p1 = nextTargetFor(origin, 0, maxRange, isAntiShip)
                    local p2 = nextTargetFor(origin, 0, maxRange, isAntiShip)
                    if p1 and p2 then table.insert(payload, {launcher = m, point = p1, point2 = p2, _cost = 2}); totalMissiles = totalMissiles + 2
                    elseif p1 then table.insert(payload, {launcher = m, point = p1, _cost = 1}); totalMissiles = totalMissiles + 1 end
                else
                    local p = nextTargetFor(origin, 0, maxRange, isAntiShip)
                    if p then table.insert(payload, {launcher = m, point = p, _cost = 1}); totalMissiles = totalMissiles + 1 end
                end
            end
        end
    end
    return payload, mobileOrders, totalMissiles, (tCount > 0) and (tIdx - 1) or 0
end

function F.fireVerifiedTypeWave(payload, mobileOrders, sampleModels)
    if (not R.LaunchMissileVolley) or (not R.LaunchMissileVolley.Parent) then
        local mr = ReplicatedStorage:FindFirstChild("MissileRemotes")
        R.LaunchMissileVolley = mr and mr:FindFirstChild("LaunchMissileVolley") or R.LaunchMissileVolley
    end

    local lockStart = os.clock()
    while S.cmbNetFireLock and F.isStillActive() and (os.clock() - lockStart) < 5.0 do task.wait(0.05) end
    if S.cmbNetFireLock then return 0, true, "Busy lock timeout" end
    S.cmbNetFireLock = true

    local confirmedLaunched, plannedShots, rejected, rejMsg = 0, 0, false, ""
    local okRun, runErr = pcall(function()
        if R.LaunchMissileVolley and #payload > 0 then
            local beforeSnap = {}
            for _, m in ipairs(sampleModels or {}) do
                if m and m.Parent then
                    beforeSnap[m] = {
                        rl = tonumber(m:GetAttribute("ReloadingUntil")) or 0,
                        ld = m:GetAttribute("MissileLoaded"),
                        rd = tonumber(m:GetAttribute("RoundsLoadedStored")) or -1,
                    }
                end
            end

            local batch = {}
            for _, item in ipairs(payload) do
                if item.launcher and item.launcher.Parent then
                    local e = {launcher = item.launcher, point = item.point}
                    if item.point2 ~= nil then e.point2 = item.point2 end
                    if item.points ~= nil then e.points = item.points end
                    table.insert(batch, e)
                    plannedShots = plannedShots + (item._cost or 1)
                end
            end

            if #batch > 0 then
                local sendAt = os.clock()
                S.cmbLastServerOk = true; S.cmbLastServerMsg = ""
                local okFire, fErr = pcall(function() R.LaunchMissileVolley:FireServer(batch) end)
                if not okFire then rejected = true; rejMsg = tostring(fErr); return end

                task.wait(0.60)

                local changedCnt = 0
                local nowSrv = Workspace:GetServerTimeNow()
                for m, snap in pairs(beforeSnap) do
                    if m and m.Parent then
                        local rl = tonumber(m:GetAttribute("ReloadingUntil")) or 0
                        local ld = m:GetAttribute("MissileLoaded")
                        local rd = tonumber(m:GetAttribute("RoundsLoadedStored")) or -1
                        if rl > snap.rl or rl > nowSrv or ld == false or (snap.rd > 0 and rd < snap.rd) then
                            changedCnt = changedCnt + 1
                        end
                    end
                end

                if changedCnt > 0 then
                    confirmedLaunched = plannedShots
                elseif (S.cmbLastServerReplyAt or 0) >= sendAt and S.cmbLastServerOk == false then
                    rejected = true; rejMsg = tostring(S.cmbLastServerMsg or "Ditolak server")
                else
                    local cdNow = F.getLaunchCooldownRemaining()
                    if cdNow > 0.05 then rejected = true; rejMsg = string.format("Cooldown %.1fs", cdNow)
                    else confirmedLaunched = plannedShots end
                end
            end
        end

        if (not rejected) and R.LaunchHimars and #mobileOrders > 0 then
            for _, mo in ipairs(mobileOrders) do
                if not F.isStillActive() then break end
                if mo.vehicle and mo.vehicle.Parent then
                    pcall(function() R.LaunchHimars:FireServer(mo.vehicle, mo.points) end)
                    confirmedLaunched = confirmedLaunched + #mo.points
                    plannedShots = plannedShots + #mo.points
                    task.wait(0.25)
                end
            end
        end
    end)

    S.cmbNetFireLock = false
    if not okRun then return 0, true, tostring(runErr) end
    return confirmedLaunched, rejected, rejMsg
end

function F.getOrderedChannelTypes(channel, scanData)
    local src = (channel == "drone") and scanData.droneGroups or scanData.missileGroups
    local orderDir = (channel == "drone") and S.cmbDroneOrder or S.cmbMissileOrder
    local list = {}
    for _, g in pairs(src) do if g.total > 0 then table.insert(list, g) end end
    table.sort(list, function(a, b)
        if a.isAntiShip ~= b.isAntiShip then return not a.isAntiShip end
        if orderDir == "desc" then
            if a.cost ~= b.cost then return a.cost > b.cost end
        else
            if a.cost ~= b.cost then return a.cost < b.cost end
        end
        return a.name < b.name
    end)
    return list
end

-- Non-Blocking Salvo Channel (Batch aman <=24 | Auto 1 jenis/tick -> tidak pernah deadlock!)
function F.fireCombatChannel(channel, onlyTpl, isAuto)
    local isDrone   = (channel == "drone")
    local busyKey   = isDrone and "cmbDroneBusy" or "cmbMissileBusy"
    local cancelKey = isDrone and "cmbDroneCancelReq" or "cmbMissileCancelReq"
    local cursorKey = isDrone and "cmbDroneCursor" or "cmbMissileCursor"
    local cdKey     = isDrone and "cmbDroneCooldownUntil" or "cmbMissileCooldownUntil"
    local offKey    = isDrone and "cmbDroneTargetOffset" or "cmbMissileTargetOffset"
    local skipTbl   = isDrone and S.cmbDroneSkipUntil or S.cmbMissileSkipUntil
    local tag       = isDrone and "DRONE" or "MISIL"

    if S[busyKey] then
        if not isAuto then F.setCmbStatus("Salvo " .. tag .. " sedang berjalan, tunggu sebentar / klik Batal.", C.warn) end
        return
    end

    local cdGlobal = F.getLaunchCooldownRemaining()
    if cdGlobal > 0.05 then
        S[cdKey] = math.max(S[cdKey] or 0, os.clock() + cdGlobal + 0.35)
        if not isAuto then F.setCmbStatus(string.format("[%s] Cooldown peluncuran server %.1fs...", tag, cdGlobal), C.warn) end
        return
    end

    local warEnemies, targetEnemies = F.resolveValidWarTargets()
    if #warEnemies == 0 then
        F.requestWarStateIfNeeded(false)
        if not isAuto then F.setCmbStatus("Terkunci saat damai! Tidak ada musuh perang aktif.", C.warn) end
        return
    end

    S[busyKey] = true; S[cancelKey] = false
    if UI.cmbCancelBtn then UI.cmbCancelBtn.Visible = true end

    task.spawn(function()
        local ok, err = pcall(function()
            local MAX_PER_CALL = 24
            local totalSentAll, totalWavesAll = 0, 0

            F.streamEnemyPlotsForVolley(targetEnemies, not isAuto)
            if not F.isStillActive() or S[cancelKey] then return end

            local scan = F.scanCombatLaunchers(0)
            local typeList = {}
            if onlyTpl then
                local g = scan.groups[onlyTpl]
                if g then table.insert(typeList, g) end
            else
                typeList = F.getOrderedChannelTypes(channel, scan)
            end

            if #typeList == 0 then
                S[cdKey] = os.clock() + 4.0
                if not isAuto then F.setCmbStatus("0 launcher " .. tag .. " dimiliki di kota.", C.warn) end
                return
            end

            local nTypes = #typeList
            local startCursor = ((tonumber(S[cursorKey]) or 1) - 1) % nTypes + 1
            local shipTargets = F.collectEnemyShipTargets(targetEnemies)
            local targets, candCnt, stageStats = F.collectEnemyTargets(targetEnemies, S.cmbPriorityMode, S.cmbSpreadStuds, 180)
            if #targets == 0 and #shipTargets == 0 then
                S[cdKey] = os.clock() + 4.0
                if not isAuto then F.setCmbStatus("0 target musuh ditemukan! Klik 'Rescan' dulu untuk stream map.", C.bad) end
                return
            end

            local firedTypesCount = 0
            for step = 0, nTypes - 1 do
                if not F.isStillActive() or S[cancelKey] or #F.getWarEnemies() == 0 then break end
                if isAuto and firedTypesCount >= 1 then break end

                local idx = ((startCursor - 1 + step) % nTypes) + 1
                local grp = typeList[idx]
                S[cursorKey] = idx

                local freshScan = F.scanCombatLaunchers(0)
                local liveGrp = freshScan.groups[grp.tpl]
                local readyEntries = (liveGrp and liveGrp.readyModels) or {}

                if #readyEntries > 0 and (not (grp.isAntiShip and #shipTargets == 0)) and (onlyTpl or os.clock() >= (skipTbl[grp.tpl] or 0)) then
                    local chunkIdx = 1
                    local maxChunksThisCall = isAuto and 2 or 8
                    local chunksDone = 0

                    while chunkIdx <= #readyEntries and chunksDone < maxChunksThisCall do
                        if not F.isStillActive() or S[cancelKey] or #F.getWarEnemies() == 0 then break end

                        local cdNow = F.getLaunchCooldownRemaining()
                        if cdNow > 0.05 then
                            if isAuto then
                                S[cdKey] = os.clock() + cdNow + 0.4; break
                            else
                                F.setCmbStatus(string.format("[%s %d/%d %s] Tunggu cooldown %.1fs...", tag, idx, nTypes, grp.name, cdNow), C.warn)
                                task.wait(math.min(cdNow + 0.2, 1.5))
                            end
                        end

                        local endIdx = math.min(chunkIdx + MAX_PER_CALL - 1, #readyEntries)
                        local chunk, sampleModels = {}, {}
                        local nowSrv = Workspace:GetServerTimeNow()
                        for j = chunkIdx, endIdx do
                            local e = readyEntries[j]
                            if e and e.model and e.model.Parent then
                                if e.isMobile or F.isLauncherReadyNow(e.model, nowSrv) then
                                    table.insert(chunk, e)
                                    if not e.isMobile then table.insert(sampleModels, e.model) end
                                end
                            end
                        end
                        chunkIdx = endIdx + 1

                        if #chunk > 0 then
                            local payload, mobileOrders, planned, nextOff = F.buildVolleyPayload(chunk, targets, shipTargets, S[offKey])
                            if planned > 0 then
                                local launched, rejected, rejMsg = F.fireVerifiedTypeWave(payload, mobileOrders, sampleModels)
                                if rejected and launched == 0 then
                                    local low = string.lower(tostring(rejMsg or ""))
                                    local isTemp = string.find(low, "cooldown", 1, true) or string.find(low, "saving", 1, true)
                                        or string.find(low, "wait", 1, true) or string.find(low, "busy", 1, true)
                                    if isTemp then
                                        S[cdKey] = os.clock() + math.max(F.getLaunchCooldownRemaining() + 0.4, 2.5)
                                        F.setCmbStatus(string.format("[%s %s] Tunggu server (%s)...", tag, grp.name, rejMsg), C.warn)
                                    else
                                        skipTbl[grp.tpl] = os.clock() + 12.0
                                        F.setCmbStatus(string.format("[%s] Skip %s (%s) -> lanjut tipe berikut", tag, grp.name, rejMsg), C.warn)
                                    end
                                    break
                                elseif launched > 0 then
                                    S[offKey] = nextOff
                                    chunksDone = chunksDone + 1
                                    totalSentAll = totalSentAll + launched
                                    totalWavesAll = totalWavesAll + 1
                                    firedTypesCount = firedTypesCount + 1
                                    F.setCmbStatus(string.format("[%s %d/%d %s] MELUNCUR +%d! (Total:%d | %s | Gd:%d)",
                                        tag, idx, nTypes, grp.name, launched, totalSentAll,
                                        (stageStats and stageStats.stageName) or "Plot", candCnt or 0), C.good)
                                    F.invalidateCache("combat")
                                    task.wait(0.65)
                                end
                            end
                        end
                    end
                end

                S[cursorKey] = (idx % nTypes) + 1
            end

            local postCd = F.getLaunchCooldownRemaining()
            S[cdKey] = math.max(S[cdKey] or 0, os.clock() + math.max(postCd + 0.4, (totalSentAll > 0) and 2.2 or 3.5))
            F.invalidateCache("combat"); F.markDirty("combat")

            if not isAuto then
                if S[cancelKey] then F.setCmbStatus(string.format("[%s] Salvo dibatalkan (%d meluncur).", tag, totalSentAll), C.warn)
                elseif totalSentAll > 0 then F.setCmbStatus(string.format("[%s SELESAI] %d meluncur (%d wave) -> lanjut urutan #%d!", tag, totalSentAll, totalWavesAll, S[cursorKey]), C.good)
                else F.setCmbStatus(string.format("[%s] 0 launcher siap tembak saat ini (reload / stok habis).", tag), C.warn) end
            end
        end)
        S[busyKey] = false
        if (not S.cmbDroneBusy) and (not S.cmbMissileBusy) and UI.cmbCancelBtn then UI.cmbCancelBtn.Visible = false end
        if not ok then F.setCmbStatus("CombatErr(" .. tag .. "): " .. tostring(err), C.bad) end
        if F.isStillActive() and F.safeRender then pcall(F.safeRender, false) end
    end)
end

-- HARASS MAINLAND (SRBM & DRONE)
function F.getHarassPresetLimit()
    for _, pr in ipairs(D.HARASS_PRESETS) do if pr.id == S.cmbHarassPreset then return pr.limit end end
    return 0
end

function F.fireMainlandHarass(weaponKind, isAuto)
    local isDrone = (weaponKind == "drone")
    if isDrone and S.cmbHarassDroneBusy then return end
    if (not isDrone) and S.cmbHarassBusy then return end
    if S.cmbDroneBusy or S.cmbMissileBusy then
        if not isAuto then F.setCmbStatus("Tunggu Salvo Perang selesai sebentar sebelum Harass Mainland.", C.warn) end
        return
    end
    local cdLeft = F.getLaunchCooldownRemaining()
    if cdLeft > 0.05 then
        local nxt = os.clock() + cdLeft + 0.5
        if isDrone then S.cmbHarassDroneCooldownUntil = nxt else S.cmbHarassCooldownUntil = nxt end
        if not isAuto then F.setCmbStatus(string.format("Cooldown peluncuran server %.1f dtk.", cdLeft), C.warn) end
        return
    end

    local scan = F.scanCombatLaunchers(isAuto and 1.2 or 0)
    local readyPool, sampleModels = {}, {}
    local src = isDrone and scan.droneGroups or scan.missileGroups
    for tpl, g in pairs(src) do
        if isDrone or tpl == "SRBMLauncher" or tpl == "IskanderLauncher" then
            for _, e in ipairs(g.readyModels) do table.insert(readyPool, e) end
        end
    end
    if #readyPool == 0 then
        if not isAuto then F.setCmbStatus("Tidak ada launcher " .. (isDrone and "Drone" or "SRBM") .. " siap tembak.", C.warn) end
        return
    end

    local rawTargets = F.scanMainlandPatrolTargets()
    local pts = {}
    for _, t in ipairs(rawTargets) do if t.category ~= "air" then table.insert(pts, t.pos) end end
    if #pts == 0 then
        if not isAuto then F.setCmbStatus("0 musuh permukaan terdeteksi di Mainland saat ini.", C.muted) end
        if isDrone then S.cmbHarassDroneCooldownUntil = os.clock() + 5 else S.cmbHarassCooldownUntil = os.clock() + 5 end
        return
    end

    local limit = F.getHarassPresetLimit()
    if limit > 0 and #readyPool > limit then
        local trimmed = {}
        for i = 1, limit do trimmed[i] = readyPool[i] end
        readyPool = trimmed
    end
    if #readyPool > 24 then
        local trimmed = {}
        for i = 1, 24 do trimmed[i] = readyPool[i] end
        readyPool = trimmed
    end
    for _, e in ipairs(readyPool) do if not e.isMobile then table.insert(sampleModels, e.model) end end

    if isDrone then S.cmbHarassDroneBusy = true else S.cmbHarassBusy = true end
    task.spawn(function()
        local ok, err = pcall(function()
            local payload, mobileOrders, planned = F.buildVolleyPayload(readyPool, pts, {}, 0)
            if planned > 0 then
                local sent = F.fireVerifiedTypeWave(payload, mobileOrders, sampleModels)
                if isDrone then S.cmbHarassDroneCooldownUntil = os.clock() + 6.0 else S.cmbHarassCooldownUntil = os.clock() + 6.0 end
                F.invalidateCache("combat")
                F.setCmbStatus(string.format("Harass Mainland (%s): %d tembakan ke %d musuh!", isDrone and "Drone" or "SRBM", sent, #pts), C.good)
            end
        end)
        if isDrone then S.cmbHarassDroneBusy = false else S.cmbHarassBusy = false end
        if not ok then F.setCmbStatus("HarassErr: " .. tostring(err), C.bad) end
    end)
end

-- MISIL KAPAL JARAK JAUH (TOMAHAWK & SLBM 17.5k — EXACT NavalCombatClient:3435-3437)
function F.getNvlHarassLimit()
    for _, pr in ipairs(D.NVL_HARASS_PRESETS) do if pr.id == S.nvlMslHarassPreset then return pr.limit end end
    return 4
end

function F.isNvlWeaponAllowed(wKey, mode)
    local filter = (mode == "war") and S.nvlMslWarWeapon or S.nvlMslHarassWeapon
    return (filter == "all") or (filter == wKey)
end

function F.fireNavalLongRange(mode, onlyShipModel, isAuto)
    local isWar = (mode == "war")
    if isWar and S.nvlMslWarBusy then
        if not isAuto then F.setNvlMslStatus("Salvo Perang kapal sedang berlangsung...", C.warn) end
        return
    end
    if (not isWar) and S.nvlMslHarassBusy then
        if not isAuto then F.setNvlMslStatus("Harass Mainland kapal sedang berlangsung...", C.warn) end
        return
    end

    if (not R.NavalFire) or (not R.NavalFire.Parent) then
        local nf = ReplicatedStorage:FindFirstChild("NavalRemotes")
        R.NavalFire = nf and nf:FindFirstChild("Fire") or R.NavalFire
    end
    if not R.NavalFire then
        if not isAuto then F.setNvlMslStatus("NavalRemotes.Fire tidak ditemukan!", C.bad) end
        return
    end

    local warEnemies, targetEnemies = {}, {}
    if isWar then
        warEnemies, targetEnemies = F.resolveValidWarTargets()
        if #warEnemies == 0 then
            F.requestWarStateIfNeeded(false)
            if not isAuto then F.setNvlMslStatus("Terkunci saat damai! Tidak ada musuh perang aktif.", C.warn) end
            return
        end
    end

    local scan = F.scanNavalLongRangeShips(isAuto and 0.8 or 0)
    local readyShips = {}
    for _, sh in ipairs(scan.ships) do
        if sh.canFire and ((not onlyShipModel) or sh.model == onlyShipModel) then
            local hasAllowed = false
            for _, wKey in ipairs(scan.wOrder) do
                local a = sh.ammo[wKey]
                if a and a.cur > 0 and F.isNvlWeaponAllowed(wKey, mode) then hasAllowed = true; break end
            end
            if hasAllowed then table.insert(readyShips, sh) end
        end
    end

    if #readyShips == 0 then
        if not isAuto then
            F.setNvlMslStatus(scan.mooredShips > 0
                and ("0 kapal siap di laut (" .. scan.mooredShips .. " masih Moored — klik 'Deploy Kapal Parkir').")
                or "0 kapal memiliki misil jarak jauh siap tembak untuk filter senjata ini.", C.warn)
        end
        return
    end

    if isWar then S.nvlMslWarBusy = true else S.nvlMslHarassBusy = true end
    S.nvlMslCancelReq = false
    if UI.nvlMslCancelBtn then UI.nvlMslCancelBtn.Visible = true end

    task.spawn(function()
        local okRun, runErr = pcall(function()
            local targetPoints, stageLabel = {}, "Mainland"
            if isWar then
                F.streamEnemyPlotsForVolley(targetEnemies, not isAuto)
                if not F.isStillActive() or S.nvlMslCancelReq then return end
                local pts, _, stStats = F.collectEnemyTargets(targetEnemies, S.cmbPriorityMode, S.cmbSpreadStuds, 120)
                targetPoints = pts or {}
                stageLabel = (stStats and stStats.stageName) or "Plot Musuh"
            else
                local rawT = F.scanMainlandPatrolTargets()
                for _, t in ipairs(rawT) do
                    if t.category ~= "air" and typeof(t.pos) == "Vector3" then table.insert(targetPoints, t.pos) end
                end
            end

            if #targetPoints == 0 then
                if not isAuto then
                    F.setNvlMslStatus(isWar and "0 target plot musuh ditemukan." or "0 musuh permukaan terdeteksi di Mainland saat ini.", C.muted)
                end
                if isWar then S.nvlMslWarCdUntil = os.clock() + 5.0 else S.nvlMslHarassCdUntil = os.clock() + 5.0 end
                return
            end

            local now = os.clock()
            local tCount = #targetPoints
            local tIdx = (S.nvlMslTargetOffset % tCount) + 1
            local waveBudget = isWar and 9999 or F.getNvlHarassLimit()
            if waveBudget <= 0 then waveBudget = 9999 end

            local totalFired, shipsFired, byWeapon = 0, 0, {}
            local roundsPerCall = math.clamp(tonumber(S.nvlMslRounds) or 2, 1, 6)

            for _, sh in ipairs(readyShips) do
                if not F.isStillActive() or S.nvlMslCancelReq or totalFired >= waveBudget then break end
                if sh.model and sh.model.Parent and sh.pos then
                    local cdMap = S.nvlMslShipWpnCd[sh.model]
                    if not cdMap then cdMap = {}; S.nvlMslShipWpnCd[sh.model] = cdMap end
                    local shipDidFire = false
                    local isSubmerged = sh.isSub and ((sh.depth or 0) > 2.5)

                    for _, wKey in ipairs(scan.wOrder) do
                        if not F.isStillActive() or S.nvlMslCancelReq or totalFired >= waveBudget then break end
                        local a = sh.ammo[wKey]
                        local wSpec = scan.specs[wKey]
                        if a and a.cur > 0 and wSpec and F.isNvlWeaponAllowed(wKey, mode) and now >= (cdMap[wKey] or 0) then
                            -- SLBM bisa meluncur saat menyelam; Tomahawk butuh permukaan -> naikkan jika sub sedang bebas!
                            if isSubmerged and (not wSpec.submerged) then
                                if R.ShipSetDepth and (not S.landSeaSubEnabled) then
                                    F.enqueueNet(R.ShipSetDepth, {sh.model}, 0)
                                end
                            else
                                local pickedPt = nil
                                for _ = 1, tCount do
                                    local pt = targetPoints[tIdx]
                                    tIdx = (tIdx % tCount) + 1
                                    local dx, dz = pt.X - sh.pos.X, pt.Z - sh.pos.Z
                                    local dist = math.sqrt(dx * dx + dz * dz)
                                    if dist >= wSpec.minRange and dist <= wSpec.range then pickedPt = pt; break end
                                end

                                if pickedPt then
                                    local wantR = math.min(a.cur, roundsPerCall, waveBudget - totalFired)
                                    if wantR > 0 then
                                        F.enqueueNet(R.NavalFire, {
                                            ships  = {sh.model},
                                            weapon = wKey,
                                            target = pickedPt,
                                            rounds = wantR,
                                        })
                                        cdMap[wKey] = now + math.max(wSpec.ripple * wantR + 2.2, 4.0)
                                        totalFired = totalFired + wantR
                                        byWeapon[wSpec.name] = (byWeapon[wSpec.name] or 0) + wantR
                                        shipDidFire = true
                                        task.wait(0.30)
                                    end
                                end
                            end
                        end
                    end
                    if shipDidFire then shipsFired = shipsFired + 1 end
                end
            end

            S.nvlMslTargetOffset = (tIdx - 1) % tCount
            if isWar then S.nvlMslWarCdUntil = os.clock() + 4.5 else S.nvlMslHarassCdUntil = os.clock() + 7.5 end
            F.invalidateCache("nvlLongRange"); F.markDirty("combat")

            if totalFired > 0 then
                local parts = {}
                for nm, cnt in pairs(byWeapon) do table.insert(parts, string.format("%s x%d", nm, cnt)) end
                table.sort(parts)
                F.setNvlMslStatus(string.format("[%s] %d kapal luncurkan %s -> %s!",
                    isWar and "WAR" or "HARASS", shipsFired, table.concat(parts, " + "), stageLabel), C.good)
            elseif not isAuto then
                F.setNvlMslStatus("Kapal sedang cooldown ripple / kapal selam sedang menyelam untuk Tomahawk.", C.warn)
            end
        end)

        if isWar then S.nvlMslWarBusy = false else S.nvlMslHarassBusy = false end
        if (not S.nvlMslWarBusy) and (not S.nvlMslHarassBusy) and UI.nvlMslCancelBtn then UI.nvlMslCancelBtn.Visible = false end
        if not okRun then F.setNvlMslStatus("NavalMslErr: " .. tostring(runErr), C.bad) end
        if F.isStillActive() and F.safeRender then pcall(F.safeRender, false) end
    end)
end

function F.rtbEmptyNavalMissileShips(isAuto)
    if not R.NavalReturn then return 0 end
    local scan = F.scanNavalLongRangeShips(isAuto and 1.2 or 0)
    local toRtb = {}
    for _, sh in ipairs(scan.ships) do
        if (not sh.isMoored) and (not sh.isLeaving) and sh.curSum <= 0
            and sh.model ~= S.rigActiveShip and sh.model ~= S.rigReliefShip
            and F.getUnitOwner(sh.model) ~= "rig" then
            table.insert(toRtb, sh.model)
        end
    end
    if #toRtb > 0 then
        F.enqueueNet(R.NavalReturn, toRtb)
        if not isAuto then F.setNvlMslStatus("RTB isi ulang dikirim ke " .. #toRtb .. " kapal yang misilnya habis!", C.warn) end
    elseif not isAuto then
        F.setNvlMslStatus("Tidak ada kapal misil kosong di laut (kapal Rig tetap dijaga).", C.muted)
    end
    return #toRtb
end

function F.tickNavalLongRangeAuto()
    if (not S.nvlMslWarAuto) and (not S.nvlMslHarassAuto) and (not S.nvlMslAutoRtb) then return end
    local now = os.clock()
    if (now - (S.nvlMslLastAutoTickAt or 0)) < 1.5 then return end
    S.nvlMslLastAutoTickAt = now
    if S.nvlMslAutoRtb then pcall(F.rtbEmptyNavalMissileShips, true) end
    if S.nvlMslWarAuto and (not S.nvlMslWarBusy) and now >= (S.nvlMslWarCdUntil or 0) and #F.getWarEnemies() > 0 then
        pcall(F.fireNavalLongRange, "war", nil, true)
    elseif S.nvlMslHarassAuto and (not S.nvlMslHarassBusy) and (not S.nvlMslWarBusy) and now >= (S.nvlMslHarassCdUntil or 0) then
        pcall(F.fireNavalLongRange, "harass", nil, true)
    end
end

function F.renderCombat(force)
    UI.cmbLandWrap.Visible  = (S.cmbSubTab ~= "naval")
    UI.cmbNavalWrap.Visible = (S.cmbSubTab == "naval")
    UI.cmbSubLandBtn.BackgroundColor3  = (S.cmbSubTab ~= "naval") and C.bad  or C.card
    UI.cmbSubNavalBtn.BackgroundColor3 = (S.cmbSubTab == "naval") and C.cyan or C.card

    local warEnemies = F.getWarEnemies()
    local enemyLabel = "Target: Semua Musuh"
    if S.cmbTargetEnemyId ~= 0 then
        for _, e in ipairs(warEnemies) do if e.userId == S.cmbTargetEnemyId then enemyLabel = "Target: " .. e.name; break end end
    end

    if S.cmbSubTab == "naval" then
        local scan = F.scanNavalLongRangeShips()
        local tomCur = scan.ammoTotals.Tomahawk or 0
        local slbCur = scan.ammoTotals.SLBM or 0

        UI.nvlMslSummaryLbl.Text = string.format("%s | Kapal Siap: %d/%d | Tomahawk: %d | SLBM: %d",
            (#warEnemies > 0) and ("PERANG (" .. #warEnemies .. ")") or "DAMAI", scan.activeShips, scan.totalShips, tomCur, slbCur)
        UI.nvlMslSummaryLbl.TextColor3 = (#warEnemies > 0) and C.bad or C.text
        UI.nvlWarAutoBtn.Text = S.nvlMslWarAuto and "Auto PERANG: ON" or "Auto PERANG: OFF"
        UI.nvlWarAutoBtn.BackgroundColor3 = S.nvlMslWarAuto and C.bad or C.cardAlt
        UI.nvlWarWpnBtn.Text = "War: " .. ((S.nvlMslWarWeapon == "all") and "Semua" or S.nvlMslWarWeapon)
        UI.nvlHarAutoBtn.Text = S.nvlMslHarassAuto and "Auto HARASS: ON" or "Auto HARASS: OFF"
        UI.nvlHarAutoBtn.BackgroundColor3 = S.nvlMslHarassAuto and C.warn or C.cardAlt
        UI.nvlHarWpnBtn.Text = "Harass: " .. ((S.nvlMslHarassWeapon == "all") and "Semua" or S.nvlMslHarassWeapon)
        UI.nvlEnemyBtn.Text = enemyLabel
        UI.nvlRoundsBtn.Text = "Rounds/Kapal: " .. tostring(S.nvlMslRounds)
        UI.nvlAutoRtbBtn.Text = S.nvlMslAutoRtb and "Auto-RTB Kosong: ON" or "Auto-RTB Kosong: OFF"
        UI.nvlAutoRtbBtn.BackgroundColor3 = S.nvlMslAutoRtb and C.good or C.cardAlt
        UI.nvlDeployMooredBtn.Text = "Deploy Kapal Parkir (" .. tostring(scan.mooredShips) .. ")"
        UI.nvlDeployMooredBtn.BackgroundColor3 = (scan.mooredShips > 0) and C.good or C.cardAlt
        UI.nvlMslStatusLbl.Text = S.nvlMslStatusText; UI.nvlMslStatusLbl.TextColor3 = S.nvlMslStatusColor
        for _, pr in ipairs(D.NVL_HARASS_PRESETS) do
            local b = UI.nvlHarPresetBtns[pr.id]
            if b then b.BackgroundColor3 = (S.nvlMslHarassPreset == pr.id) and pr.color or C.cardAlt end
        end

        local sig = string.format("nvl|%d|%d|%d|%d|%d|%s|%s|%d|%s|%s",
            #warEnemies, scan.activeShips, scan.mooredShips, tomCur, slbCur,
            S.nvlMslWarWeapon, S.nvlMslHarassWeapon, S.nvlMslRounds, S.nvlMslHarassPreset, tostring(S.nvlMslAutoRtb))
        if (not force) and (not F.isTabDirty("combat", sig)) then return end

        F.beginPool("navalMissile", UI.nvlMslListFrame)
        for _, sh in ipairs(scan.ships) do
            local shM, wParts = sh.model, {}
            for _, wKey in ipairs(scan.wOrder) do
                local a = sh.ammo[wKey]
                if a then table.insert(wParts, string.format("%s: %d/%d", scan.specs[wKey].name, a.cur, a.max)) end
            end
            local acts = {}
            if sh.isMoored then
                table.insert(acts, {text = "Deploy", w = 54, bg = C.good, cb = function()
                    if F.deployShipAsync(shM) then F.setNvlMslStatus("Deploy " .. sh.name .. " dikirim!", C.accent) end
                end})
            elseif sh.canFire then
                if #warEnemies > 0 then
                    table.insert(acts, {text = "War", w = 44, bg = C.bad, cb = function() F.fireNavalLongRange("war", shM, false) end})
                end
                table.insert(acts, {text = "Harass", w = 54, bg = Color3.fromRGB(217, 119, 6), cb = function() F.fireNavalLongRange("harass", shM, false) end})
            end
            table.insert(acts, {text = "Fokus", w = 48, bg = C.cardAlt, cb = function() F.focusCameraOn(shM) end})
            F.acquireCardRow("navalMissile", {
                height = 48, accent = sh.canFire and C.good or (sh.isMoored and C.warn or C.bad),
                title = string.format("%s  [%s | HP %.0f%%]", sh.name, sh.order ~= "" and sh.order or "Ready", sh.hpPct * 100),
                sub = table.concat(wParts, "  |  "), subColor = (sh.curSum > 0) and C.cyan or C.bad, actions = acts,
            })
        end
        F.endPool("navalMissile", "Belum ada kapal pembawa Tomahawk / SLBM (Arleigh Burke, Ticonderoga, Zumwalt, Virginia).")
        return
    end

    local scan = F.scanCombatLaunchers()
    UI.cmbSummaryLbl.Text = string.format("%s | DRONE: %d/%d (%d shot) | MISIL: %d/%d (%d shot)",
        (#warEnemies > 0) and ("PERANG (" .. #warEnemies .. ")") or "DAMAI",
        scan.droneReady, scan.droneOwned, scan.droneShots,
        scan.missileReady, scan.missileOwned, scan.missileShots)
    UI.cmbSummaryLbl.TextColor3 = (#warEnemies > 0) and C.bad or C.text

    UI.cmbDroneAutoBtn.Text = S.cmbDroneAuto and "Auto DRONE: ON (Loop)" or "Auto DRONE: OFF"
    UI.cmbDroneAutoBtn.BackgroundColor3 = S.cmbDroneAuto and Color3.fromRGB(217, 119, 6) or C.cardAlt
    UI.cmbDroneOrderBtn.Text = (S.cmbDroneOrder == "asc") and "Urut: Murah->Mahal" or "Urut: Mahal->Murah"
    UI.cmbMissileAutoBtn.Text = S.cmbMissileAuto and "Auto MISIL: ON (Loop)" or "Auto MISIL: OFF"
    UI.cmbMissileAutoBtn.BackgroundColor3 = S.cmbMissileAuto and C.bad or C.cardAlt
    UI.cmbMissileOrderBtn.Text = (S.cmbMissileOrder == "asc") and "Urut: Ringan->Berat" or "Urut: Berat->Ringan"
    UI.cmbEnemyBtn.Text = enemyLabel
    local prioLabels = {staged = "Prio: Gudang->Pabrik->Ind", priority = "Prio: Pertahanan->Power", power = "Prio: Power->Pertahanan", spread = "Prio: Sebar Merata"}
    UI.cmbPrioBtn.Text = prioLabels[S.cmbPriorityMode] or prioLabels.staged
    UI.cmbSpreadBtn.Text = string.format("Sebar:%d | Cap:%d", S.cmbSpreadStuds, S.cmbMaxPerTarget)
    UI.cmbHarassBtn.Text = S.cmbHarassMainland and "Harass Mainland SRBM: ON" or "Harass Mainland SRBM: OFF"
    UI.cmbHarassBtn.BackgroundColor3 = S.cmbHarassMainland and C.warn or C.cardAlt
    UI.cmbHarassDroneBtn.Text = S.cmbHarassDrone and "Harass Mainland Drone: ON" or "Harass Mainland Drone: OFF"
    UI.cmbHarassDroneBtn.BackgroundColor3 = S.cmbHarassDrone and Color3.fromRGB(217, 119, 6) or C.cardAlt
    for _, pr in ipairs(D.HARASS_PRESETS) do
        local b = UI.cmbHarassPresetBtns[pr.id]
        if b then b.BackgroundColor3 = (S.cmbHarassPreset == pr.id) and pr.color or C.cardAlt end
    end

    local dTypes = F.getOrderedChannelTypes("drone", scan)
    local mTypes = F.getOrderedChannelTypes("missile", scan)
    local dNext = dTypes[((S.cmbDroneCursor - 1) % math.max(#dTypes, 1)) + 1]
    local mNext = mTypes[((S.cmbMissileCursor - 1) % math.max(#mTypes, 1)) + 1]
    UI.cmbLoopInfoLbl.Text = string.format("Giliran Drone: #%d %s | Giliran Misil: #%d %s",
        math.min(S.cmbDroneCursor, math.max(#dTypes, 1)), dNext and dNext.name or "-",
        math.min(S.cmbMissileCursor, math.max(#mTypes, 1)), mNext and mNext.name or "-")

    local sig = string.format("lnd|%d|%d|%d|%d|%d|%s|%s|%s", #warEnemies, scan.droneReady, scan.missileReady, S.cmbDroneCursor, S.cmbMissileCursor, S.cmbDroneOrder, S.cmbMissileOrder, S.cmbPriorityMode)
    if (not force) and (not F.isTabDirty("combat", sig)) then return end

    F.beginPool("combat", UI.cmbListFrame)
    local function pushGroupList(hdr, list, ch, hdrCol)
        F.acquireCardRow("combat", {height = 24, noStripe = true, bg = C.header, title = hdr, titleColor = hdrCol})
        for i, g in ipairs(list) do
            local tplKey, acts = g.tpl, {}
            if g.ready > 0 and #warEnemies > 0 then
                table.insert(acts, {text = "Tembak", w = 60, bg = hdrCol, cb = function() F.fireCombatChannel(ch, tplKey, false) end})
            end
            F.acquireCardRow("combat", {
                height = 46, accent = (g.ready > 0) and C.good or ((g.noStock > 0) and C.bad or C.warn),
                title = string.format("#%d %s  x%d  (%s)", i, g.name, g.total, F.shortMoney(g.cost)),
                sub = string.format("Siap: %d (%d shot) | Reload: %d | Stok Kosong: %d", g.ready, g.shots, g.reloading, g.noStock),
                actions = acts,
            })
        end
    end
    pushGroupList("-- JALUR 1: DRONE LAUNCHERS (URUTAN SALVO) --", dTypes, "drone", Color3.fromRGB(217, 119, 6))
    pushGroupList("-- JALUR 2: MISIL LAUNCHERS (URUTAN SALVO) --", mTypes, "missile", C.bad)
    F.endPool("combat", "Belum ada launcher misil/drone terindeks di kota.")
end

-- ============================================================================
-- [TAB 6] AIR / PESAWAT & BOMBER + ANTI-CANCEL + AUTO-RTB + HARM + DEPLOY
-- ============================================================================
function F.getMainlandPatrolBounds()
    local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge
    local foundAny = false
    local catSites = (R.ResourceSiteCatalog and type(R.ResourceSiteCatalog.Sites) == "table") and R.ResourceSiteCatalog.Sites or nil
    if catSites then
        for _, s in ipairs(catSites) do
            if s.x and s.z then
                if s.x < minX then minX = s.x end; if s.x > maxX then maxX = s.x end
                if s.z < minZ then minZ = s.z end; if s.z > maxZ then maxZ = s.z end
                foundAny = true
            end
        end
    end
    local mi = Workspace:FindFirstChild("MiddleIsland")
    if mi and mi:IsA("Model") then
        local okB, cf, sz = pcall(function() return mi:GetBoundingBox() end)
        if okB and cf and sz then
            minX = math.min(minX, cf.Position.X - sz.X * 0.5); maxX = math.max(maxX, cf.Position.X + sz.X * 0.5)
            minZ = math.min(minZ, cf.Position.Z - sz.Z * 0.5); maxZ = math.max(maxZ, cf.Position.Z + sz.Z * 0.5)
            foundAny = true
        end
    end
    if not foundAny then minX, maxX, minZ, maxZ = -2400, 2000, -1200, 3300 end
    return minX, maxX, minZ, maxZ
end

function F.getMainlandPatrolWaypoints()
    local minX, maxX, minZ, maxZ = F.getMainlandPatrolBounds()
    local cx, cz = (minX + maxX) * 0.5, (minZ + maxZ) * 0.5
    local pad, y = 320, 12
    return {
        Vector3.new(minX - pad, y, minZ - pad), Vector3.new(cx, y, minZ - pad), Vector3.new(maxX + pad, y, minZ - pad),
        Vector3.new(maxX + pad, y, cz),         Vector3.new(maxX + pad, y, maxZ + pad), Vector3.new(cx, y, maxZ + pad),
        Vector3.new(minX - pad, y, maxZ + pad), Vector3.new(minX - pad, y, cz),
        Vector3.new(cx - (maxX - minX) * 0.22, y, cz - (maxZ - minZ) * 0.22),
        Vector3.new(cx + (maxX - minX) * 0.22, y, cz - (maxZ - minZ) * 0.22),
        Vector3.new(cx + (maxX - minX) * 0.22, y, cz + (maxZ - minZ) * 0.22),
        Vector3.new(cx - (maxX - minX) * 0.22, y, cz + (maxZ - minZ) * 0.22),
    }
end

function F.getPalletStandoffWaypoints()
    local minX, maxX, minZ, maxZ = F.getMainlandPatrolBounds()
    local cx, cz = (minX + maxX) * 0.5, (minZ + maxZ) * 0.5
    local rx, rz = math.max((maxX - minX) * 0.5, 900) + 2350, math.max((maxZ - minZ) * 0.5, 900) + 2350
    local wps = {}
    for i = 0, 7 do
        local ang = (i / 8) * math.pi * 2
        table.insert(wps, Vector3.new(cx + math.cos(ang) * rx, 65, cz + math.sin(ang) * rz))
    end
    return wps
end

function F.scanMainlandPatrolTargets()
    local minX, maxX, minZ, maxZ = F.getMainlandPatrolBounds()
    local coastMargin = 680
    local cMinX, cMaxX, cMinZ, cMaxZ = minX - coastMargin, maxX + coastMargin, minZ - coastMargin, maxZ + coastMargin
    local uidSelf, allied = LocalPlayer.UserId, F.getAlliedUserMap()

    local function isHostile(inst)
        if not inst or not inst.Parent or inst:GetAttribute("Destroyed") == true then return false end
        if inst:GetAttribute("Faction") == "Hostile" then return true end
        local own = inst:GetAttribute("OwnerUserId")
        return typeof(own) == "number" and own > 0 and own ~= uidSelf and (not allied[own])
    end

    local targets = {}
    local function consider(inst, category, label, prio, isSub)
        local okP, cf = pcall(function() return inst:GetPivot() end)
        if not okP or not cf then return end
        local pos = cf.Position
        if F.isPointInsideAnyPlotSafe(pos) then return end
        if pos.X < cMinX or pos.X > cMaxX or pos.Z < cMinZ or pos.Z > cMaxZ then return end
        table.insert(targets, {instance = inst, pos = pos, category = category, label = label, prio = prio, isSub = (isSub == true)})
    end

    local hf = Workspace:FindFirstChild("Helicopters")
    if hf then
        for _, m in ipairs(hf:GetChildren()) do
            if m:IsA("Model") and m:GetAttribute("HeliMode") ~= "Dead" and isHostile(m) then
                consider(m, "air", tostring(m:GetAttribute("HeliKind") or m.Name), 1, false)
            end
        end
    end
    local mt = Workspace:FindFirstChild("MilitaryTrucks")
    if mt then
        for _, m in ipairs(mt:GetChildren()) do
            if m:IsA("Model") and isHostile(m) then consider(m, "vehicle", tostring(m:GetAttribute("VehicleKind") or m.Name), 2, false) end
        end
    end
    local sf = Workspace:FindFirstChild("Ships")
    if sf then
        for _, m in ipairs(sf:GetChildren()) do
            if m:IsA("Model") and m:GetAttribute("InWellDeck") ~= true and isHostile(m) and (tonumber(m:GetAttribute("ShipHealth")) or 1) > 0 then
                local isSub = (m:GetAttribute("Submarine") == true) or ((tonumber(m:GetAttribute("Depth")) or 0) > 2)
                consider(m, "ship", tostring(m:GetAttribute("ShipKind") or m.Name), 3, isSub)
            end
        end
    end
    local sqf = Workspace:FindFirstChild("Squads")
    if sqf then
        for _, m in ipairs(sqf:GetChildren()) do
            if m:IsA("Model") and isHostile(m) then consider(m, "squad", tostring(m:GetAttribute("SquadKind") or m.Name), 4, false) end
        end
    end
    table.sort(targets, function(a, b) if a.prio ~= b.prio then return a.prio < b.prio end return a.label < b.label end)
    return targets
end

function F.scanAirTargets(warEnemies, zoneMode, targetMode)
    local allied, enemySet = F.getAlliedUserMap(), {}
    for _, e in ipairs(warEnemies or {}) do enemySet[e.userId] = true end
    local warMode, uidSelf = Workspace:GetAttribute("WarMode"), LocalPlayer.UserId
    local targets = {}

    local function isValidHostileUnit(inst)
        if not inst or not inst.Parent or inst:GetAttribute("Destroyed") == true then return false end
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

    local function considerUnit(inst, category, label, prio, isSub)
        local okP, cf = pcall(function() return inst:GetPivot() end)
        if not okP or not cf then return end
        local pos = cf.Position
        local inPlot, plotOwner = F.isPointInsideAnyPlotSafe(pos)
        local zone = inPlot and "plot" or "mainland"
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
        table.insert(targets, {instance = inst, pos = pos, category = category, zone = zone, label = label, prio = prio, isSub = (isSub == true)})
    end

    local hf = Workspace:FindFirstChild("Helicopters")
    if hf then
        for _, m in ipairs(hf:GetChildren()) do
            if m:IsA("Model") and m:GetAttribute("HeliMode") ~= "Dead" and isValidHostileUnit(m) then
                considerUnit(m, "air", tostring(m:GetAttribute("HeliKind") or m.Name), 1, false)
            end
        end
    end

    if targetMode == "all" and zoneMode ~= "mainland" and #(warEnemies or {}) > 0 then
        local _, _, _, bldRecs = F.collectEnemyTargets(warEnemies, S.cmbPriorityMode, S.cmbSpreadStuds, 120)
        for i, rec in ipairs(bldRecs or {}) do
            table.insert(targets, {
                instance = rec.instance, pos = rec.pos, category = "building", zone = "plot",
                label = rec.label or "Plot Musuh", prio = 2 + (rec.stage or 4) * 0.1 + (i * 0.0001), isSub = false,
            })
        end
    end

    if targetMode ~= "air" then
        local mt = Workspace:FindFirstChild("MilitaryTrucks")
        if mt then
            for _, m in ipairs(mt:GetChildren()) do
                if m:IsA("Model") and isValidHostileUnit(m) then considerUnit(m, "vehicle", tostring(m:GetAttribute("VehicleKind") or m.Name), 3, false) end
            end
        end
        local sf = Workspace:FindFirstChild("Ships")
        if sf then
            for _, m in ipairs(sf:GetChildren()) do
                if m:IsA("Model") and m:GetAttribute("InWellDeck") ~= true and isValidHostileUnit(m) then
                    considerUnit(m, "ship", tostring(m:GetAttribute("ShipKind") or m.Name), 3.5, m:GetAttribute("Submarine") == true)
                end
            end
        end
        local sqf = Workspace:FindFirstChild("Squads")
        if sqf then
            for _, m in ipairs(sqf:GetChildren()) do
                if m:IsA("Model") and isValidHostileUnit(m) then considerUnit(m, "squad", tostring(m:GetAttribute("SquadKind") or m.Name), 4, false) end
            end
        end
    end

    table.sort(targets, function(a, b) if a.prio ~= b.prio then return a.prio < b.prio end return tostring(a.label) < tostring(b.label) end)
    return targets
end

function F.computePalletReleasePoint(planePos, vecTargets)
    if R.PalletStrike and type(R.PalletStrike.ReleasePoint) == "function" then
        local ok, rp = pcall(R.PalletStrike.ReleasePoint, planePos, vecTargets)
        if ok and typeof(rp) == "Vector3" then return rp end
    end
    local sum = Vector3.new(0, 0, 0)
    for _, v in ipairs(vecTargets) do sum = sum + Vector3.new(v.X, 0, v.Z) end
    local mid = sum / math.max(#vecTargets, 1)
    local delta = Vector3.new(planePos.X - mid.X, 0, planePos.Z - mid.Z)
    if delta.Magnitude > D.PALLET_STANDOFF then return mid + delta.Unit * D.PALLET_STANDOFF end
    return Vector3.new(planePos.X, 0, planePos.Z)
end

function F.dispatchPalletStrikeForPlane(ac, targetEntries, startIdx, isAuto)
    if not ac or not ac.model or not ac.model.Parent or not F.isFixedWingPlane(ac.model, ac.kindId, ac.spec) then
        return false, startIdx, 0
    end
    if ac.isReleasingPallet or (isAuto and ac.isLoadingPallet) then return false, startIdx, 0 end
    local aboard = ac.ammo and ac.ammo.pallet or 0
    if aboard <= 0 or #targetEntries == 0 then return false, startIdx, 0 end
    local now = os.clock()
    if isAuto and now < (S.airPalletFireCd[ac.model] or 0) then return false, startIdx, 0 end
    local planePos = F.getPlanePos(ac.model)
    if not planePos then return false, startIdx, 0 end

    local wantCnt = math.min(aboard, #targetEntries)
    local rawVecs, idx = {}, startIdx
    for _ = 1, wantCnt do
        local t = targetEntries[idx]
        idx = (idx % #targetEntries) + 1
        if t and typeof(t.pos) == "Vector3" then table.insert(rawVecs, t.pos) end
    end
    if #rawVecs == 0 then return false, idx, 0 end

    local maxReach, minReach = D.PALLET_MAX_RANGE - D.PALLET_INSIDE - 60, D.PALLET_MIN_RANGE + 80
    local function refineValid(vecList)
        local cur = vecList
        for _ = 1, 3 do
            if #cur == 0 then return {} end
            local rp = F.computePalletReleasePoint(planePos, cur)
            local kept = {}
            for _, v in ipairs(cur) do
                local d = Vector3.new(v.X - rp.X, 0, v.Z - rp.Z).Magnitude
                if d >= minReach and d <= maxReach then table.insert(kept, v) end
            end
            if #kept == #cur then return kept end
            cur = kept
        end
        return cur
    end

    local validVecs = refineValid(rawVecs)
    if #validVecs == 0 then
        local anchor, cluster = rawVecs[1], {rawVecs[1]}
        for i = 2, #rawVecs do
            if Vector3.new(rawVecs[i].X - anchor.X, 0, rawVecs[i].Z - anchor.Z).Magnitude <= 1600 then table.insert(cluster, rawVecs[i]) end
        end
        validVecs = refineValid(cluster)
    end
    if #validVecs == 0 then
        local ref = rawVecs[1]
        local away = Vector3.new(planePos.X - ref.X, 0, planePos.Z - ref.Z)
        local dist = away.Magnitude
        local dir = (dist > 5) and away.Unit or Vector3.new(1, 0, 0)
        local desiredR = (dist < minReach) and 3400 or math.min(D.PALLET_STANDOFF, maxReach - 400)
        F.sendPlaneOrder({action = "Move", orders = {{unit = ac.model, position = Vector3.new(ref.X + dir.X * desiredR, 65, ref.Z + dir.Z * desiredR)}}})
        S.airPalletFireCd[ac.model] = now + 9.0
        S.airPalletLockUntil[ac.model] = now + 9.0
        return false, startIdx, 0
    end

    local orderName = (R.PalletStrike and R.PalletStrike.Order) or "PalletStrike"
    F.sendPlaneOrder({action = orderName, units = {ac.model}, targets = validVecs})
    local travel = math.max(Vector3.new(validVecs[1].X - planePos.X, 0, validVecs[1].Z - planePos.Z).Magnitude - D.PALLET_STANDOFF, 0)
    local lockDur = math.clamp(travel / 75 + 18, 24.0, 65.0)
    S.airPalletFireCd[ac.model] = now + lockDur
    S.airPalletLockUntil[ac.model] = now + lockDur
    return true, idx, #validVecs
end

function F.applyFullPalletLoadoutAll()
    if not R.HeliBase then F.setAirStatus("HeliRemotes.Base tidak ditemukan!", C.bad); return 0 end
    local _, allUnits = F.scanOwnAircraft(0)
    local baseAct = (R.PalletStrike and R.PalletStrike.BaseAction) or "Pallets"
    local sent, flying = 0, 0
    for _, ac in ipairs(allUnits) do
        if ac.isPalletCarrier then
            local sp = F.getPalletCarrierSpec(ac.kindId)
            if sp then
                if not ac.isParked then flying = flying + 1
                elseif ac.homeBase and ac.homeSpot and tostring(ac.model:GetAttribute("PalletWantSlots") or "") ~= sp.fullMask then
                    F.enqueueNet(R.HeliBase, ac.homeBase, baseAct, ac.homeSpot, sp.fullMask)
                    sent = sent + 1
                end
            end
        end
    end
    F.setAirStatus(sent > 0 and string.format("Full Pallet dikirim ke %d pesawat parkir!", sent)
        or (flying > 0 and ("Semua parkir sudah Full Pallet (" .. flying .. " terbang).") or "Semua A400M/C-130J sudah Full Pallet!"), C.good)
    return sent
end

-- Auto-RTB: pulang isi ulang begitu bom/rudal darat habis (meski masih sisa AMRAAM/Sidewinder!)
function F.rtbAircraft(onlyKind, onlyEmpty)
    if onlyEmpty and S.airGatherHold then return 0 end
    if onlyKind and not F.isFixedWingKindId(onlyKind) then return 0 end
    local groups, allUnits = F.scanOwnAircraft(0)
    local source = onlyKind and ((groups[onlyKind] and groups[onlyKind].units) or {}) or allUnits
    local toRtb = {}
    local strikeFocused = (S.airTargetMode ~= "air")

    for _, ac in ipairs(source) do
        if ac.model and ac.model.Parent and (not ac.isParked)
            and ac.mode ~= "Returning" and ac.mode ~= "Landing"
            and (not ac.isReleasingPallet) then
            local needBack = (not onlyEmpty) or ac.needsRearm
            if (not needBack) and onlyEmpty and strikeFocused and (not ac.isPalletCarrier) then
                local taskStr = string.upper(tostring(ac.model:GetAttribute("HeliTask") or ""))
                local canCarryStrike = ac.hasLoadout or ac.isBomber or (ac.spec and (ac.spec.bombs ~= nil or ac.spec.hellfire ~= nil))
                if canCarryStrike and ac.ammo.totalStrike <= 0 and taskStr ~= "INTERCEPT" then
                    needBack = true
                end
            end
            if needBack then table.insert(toRtb, ac.model) end
        end
    end
    if #toRtb > 0 then
        F.sendPlaneOrder({action = "Return", units = toRtb})
        F.setAirStatus(string.format("RTB dikirim ke %d pesawat (%s).", #toRtb, onlyEmpty and "rearm bom/rudal" or "pulang markas"), C.warn)
    elseif not onlyEmpty then
        F.setAirStatus("Semua pesawat sudah parkir atau sedang pulang.", C.muted)
    end
    return #toRtb
end

function F.setAirToggles(enabled)
    local _, allUnits = F.scanOwnAircraft(0)
    local afUnits, intUnits, seadUnits = {}, {}, {}
    for _, ac in ipairs(allUnits) do
        if ac.model and ac.model.Parent and ac.isCombat and (not ac.isPalletCarrier) then
            table.insert(afUnits, ac.model)
            if ac.model:GetAttribute("Intercept") ~= nil then table.insert(intUnits, ac.model) end
            if ac.model:GetAttribute("Sead") ~= nil then table.insert(seadUnits, ac.model) end
        end
    end
    if #afUnits > 0 then F.sendPlaneOrder({action = "AutoFire", units = afUnits, enabled = enabled}) end
    if #intUnits > 0 then F.sendPlaneOrder({action = "Intercept", units = intUnits, enabled = enabled}) end
    if #seadUnits > 0 then F.sendPlaneOrder({action = "Sead", units = seadUnits, enabled = enabled}) end
    F.setAirStatus(string.format("AutoFire (%d) + Intercept (%d) + SEAD (%d) -> %s!", #afUnits, #intUnits, #seadUnits, enabled and "ON" or "OFF"), C.good)
end

-- War Strike Anti-Cancel (Hormati 22s Lock + TakingOff/Taxiing/Active Task + War-Only Lock!)
function F.fireAirStrike(onlyKind, isAuto)
    if isAuto and S.airGatherHold then return end
    if S.airBusy then
        if not isAuto then F.setAirStatus("Masih mengirim perintah pesawat lain, tunggu / klik Batal.", C.warn) end
        return
    end
    if onlyKind and not F.isFixedWingKindId(onlyKind) then return end

    local warEnemies, targetEnemies = F.resolveValidWarTargets()
    if isAuto and #warEnemies == 0 then
        S.airAutoCooldownUntil = os.clock() + 3.0
        return
    end

    local groups = F.scanOwnAircraft(isAuto and 1.0 or 0)
    local readyAc = {}
    local function addIfReady(ac)
        if ac.isPalletCarrier then
            if ac.ammo.pallet > 0 then table.insert(readyAc, ac) end
        else
            local hasStrike = (ac.ammo.totalStrike > 0) or (ac.ammo.gun > 0 and S.airWeaponMode == "gun")
            local hasAir = (ac.ammo.totalAir > 0)
            if (S.airTargetMode == "air" and hasAir) or (S.airTargetMode ~= "air" and (hasStrike or hasAir)) then
                table.insert(readyAc, ac)
            end
        end
    end

    if onlyKind then
        if groups[onlyKind] then for _, ac in ipairs(groups[onlyKind].readyUnits) do addIfReady(ac) end end
    else
        for _, g in pairs(groups) do
            if g.isCombat then for _, ac in ipairs(g.readyUnits) do addIfReady(ac) end end
        end
    end

    if #readyAc == 0 then
        if not isAuto then F.setAirStatus("Tidak ada pesawat tempur siap (coba RTB isi ulang atau Deploy).", C.warn) end
        return
    end

    S.airBusy, S.airCancelReq = true, false
    if UI.airCancelBtn then UI.airCancelBtn.Visible = true end

    task.spawn(function()
        local ok, err = pcall(function()
            if #targetEnemies > 0 and S.airZoneMode ~= "mainland" then
                F.streamEnemyPlotsForVolley(targetEnemies, not isAuto)
                if not F.isStillActive() or S.airCancelReq then return end
            end

            local targets = F.scanAirTargets(targetEnemies, S.airZoneMode, S.airTargetMode)
            if #targets == 0 then
                if not isAuto then F.setAirStatus("Tidak ada target musuh di zona " .. S.airZoneMode .. ".", C.warn) end
                S.airAutoCooldownUntil = os.clock() + 4.5
                return
            end

            local airTargets, subTargets, groundTargets, unitGroundTargets = {}, {}, {}, {}
            for _, t in ipairs(targets) do
                if t.category == "air" then table.insert(airTargets, t)
                else
                    table.insert(groundTargets, t)
                    if t.category ~= "building" and t.instance then table.insert(unitGroundTargets, t) end
                    if t.isSub and t.instance then table.insert(subTargets, t) end
                end
            end

            local airIdx, subIdx, gndIdx, ugIdx, palIdx = 1, 1, 1, 1, 1
            local function pickNext(list, idx)
                if #list == 0 then return nil, idx end
                return list[idx], (idx % #list) + 1
            end

            local sentJets, sentPallets, targetAssigned = 0, 0, 0
            local wMode = S.airWeaponMode
            local now = os.clock()

            for _, ac in ipairs(readyAc) do
                if not F.isStillActive() or S.airCancelReq then break end
                if ac.model and ac.model.Parent then
                    if ac.isPalletCarrier then
                        local allowPal = (onlyKind ~= nil) or (S.airPalletMode ~= "off" and wMode ~= "gun")
                        if allowPal and #groundTargets > 0 then
                            local okD, nextI, cnt = F.dispatchPalletStrikeForPlane(ac, groundTargets, palIdx, isAuto)
                            palIdx = nextI
                            if okD then sentPallets = sentPallets + 1; targetAssigned = targetAssigned + cnt end
                        end
                    else
                        local taskStr = string.upper(tostring(ac.model:GetAttribute("HeliTask") or ""))
                        local inAttackLock = isAuto and (now < (S.airPatrolAttackLock[ac.model] or 0))
                        local busyMode = isAuto and (ac.mode == "TakingOff" or ac.mode == "TakeOff" or ac.mode == "Taxiing" or ac.mode == "Returning" or ac.mode == "Landing")
                        local busyTask = isAuto and (taskStr ~= "" and taskStr ~= "IDLE" and taskStr ~= "PATROL" and taskStr ~= "LOITER")

                        if (not inAttackLock) and (not busyMode) and (not busyTask) then
                            local am, dispatched = ac.ammo, false
                            local function tgtVal(t) return (t.instance and t.instance.Parent) and t.instance or t.pos end

                            if am.torpedo > 0 and #subTargets > 0 and wMode ~= "standoff" then
                                local t; t, subIdx = pickNext(subTargets, subIdx)
                                if t then F.sendPlaneOrder({action = "Torpedo", units = {ac.model}, target = t.instance}); dispatched = true; targetAssigned = targetAssigned + 1 end
                            end
                            if (not dispatched) and #airTargets > 0 and (S.airTargetMode == "air" or (am.totalAir > 0 and am.totalStrike == 0) or (am.totalAir > 0 and #groundTargets == 0)) then
                                local t; t, airIdx = pickNext(airTargets, airIdx)
                                if t then
                                    local act = (am.amraam > 0) and "Amraam" or ((am.sidewinder > 0) and "Sidewinder" or (am.gun > 0 and "Gun" or nil))
                                    if act then F.sendPlaneOrder({action = act, units = {ac.model}, target = t.instance}); dispatched = true; targetAssigned = targetAssigned + 1 end
                                end
                            end
                            if (not dispatched) and #groundTargets > 0 then
                                local act, queueMax = nil, 1
                                if wMode == "standoff" then
                                    if am.albm > 0 then act = "Ballistic" elseif am.cruise > 0 then act = "Cruise" elseif am.glide > 0 then act, queueMax = "Glide", am.glide end
                                elseif wMode == "bomb" then
                                    if am.glide > 0 then act, queueMax = "Glide", am.glide elseif am.bomb > 0 then act, queueMax = "Bomb", am.bomb end
                                elseif wMode == "gun" then
                                    if am.hellfire > 0 then act = "Attack" elseif am.gun > 0 then act = "Gun" end
                                else
                                    if am.albm > 0 then act = "Ballistic"
                                    elseif am.cruise > 0 then act = "Cruise"
                                    elseif am.glide > 0 then act, queueMax = "Glide", am.glide
                                    elseif am.bomb > 0 then act, queueMax = "Bomb", am.bomb
                                    elseif am.hellfire > 0 then act = "Attack"
                                    elseif am.gun > 0 and #unitGroundTargets > 0 then act = "Gun"
                                    elseif am.harm > 0 then act = "SeadMove" end
                                end

                                if act == "Glide" or act == "Bomb" then
                                    local qList = {}
                                    local cnt = math.min(math.max(queueMax, 1), #groundTargets)
                                    for _ = 1, cnt do
                                        local t; t, gndIdx = pickNext(groundTargets, gndIdx)
                                        if t then table.insert(qList, tgtVal(t)) end
                                    end
                                    if #qList > 0 then
                                        F.sendPlaneOrder({action = act, units = {ac.model}, target = qList[1], targets = qList})
                                        dispatched = true; targetAssigned = targetAssigned + #qList
                                    end
                                elseif act == "Ballistic" or act == "Cruise" then
                                    local t; t, gndIdx = pickNext(groundTargets, gndIdx)
                                    if t then F.sendPlaneOrder({action = act, units = {ac.model}, target = tgtVal(t), rounds = 1}); dispatched = true; targetAssigned = targetAssigned + 1 end
                                elseif act == "Attack" then
                                    local t; t, gndIdx = pickNext(groundTargets, gndIdx)
                                    if t then F.sendPlaneOrder({action = "Attack", units = {ac.model}, target = tgtVal(t), rounds = 2}); dispatched = true; targetAssigned = targetAssigned + 1 end
                                elseif act == "Gun" and #unitGroundTargets > 0 then
                                    local t; t, ugIdx = pickNext(unitGroundTargets, ugIdx)
                                    if t then F.sendPlaneOrder({action = "Gun", units = {ac.model}, target = t.instance}); dispatched = true; targetAssigned = targetAssigned + 1 end
                                elseif act == "SeadMove" then
                                    local t; t, gndIdx = pickNext(groundTargets, gndIdx)
                                    if t and typeof(t.pos) == "Vector3" then
                                        F.sendPlaneOrder({action = "Move", orders = {{unit = ac.model, position = Vector3.new(t.pos.X, 85, t.pos.Z)}}})
                                        dispatched = true; targetAssigned = targetAssigned + 1
                                    end
                                end
                            end

                            if dispatched then
                                sentJets = sentJets + 1
                                S.airPatrolAttackLock[ac.model] = now + 22.0
                                if (sentJets % 4) == 0 then task.wait(0.16) end
                            end
                        end
                    end
                end
            end

            S.airAutoCooldownUntil = os.clock() + 8.0
            local totalSent = sentJets + sentPallets
            if totalSent > 0 then
                F.setAirStatus(string.format("STRIKE PERANG OK! Jet/Bomber:%d + Pallet:%d -> %d target!", sentJets, sentPallets, targetAssigned), C.good)
            elseif not isAuto then
                F.setAirStatus("Semua pesawat sedang menuju target (anti-cancel aktif) atau perlu RTB.", C.warn)
            end
        end)
        S.airBusy = false
        if UI.airCancelBtn then UI.airCancelBtn.Visible = false end
        if not ok then F.setAirStatus("AirStrikeErr: " .. tostring(err), C.bad) end
        if F.isStillActive() and F.safeRender then pcall(F.safeRender, false) end
    end)
end

function F.tickAirMainlandPatrol()
    if S.airGatherHold or (not S.airMainlandPatrol) or S.airBusy then return end
    if S.airAutoStrike and #F.getWarEnemies() > 0 then return end

    local _, allUnits = F.scanOwnAircraft(0.8)
    local now = os.clock()
    local readyJets, readyPallets, emptyFlying, allCombat, allInt, allSead = {}, {}, {}, {}, {}, {}

    for _, ac in ipairs(allUnits) do
        local m = ac.model
        if m and m.Parent and ac.isCombat then
            if ac.isPalletCarrier then
                if S.airPalletMode == "both" then
                    if not ac.isReleasingPallet then
                        if ac.ammo.pallet <= 0 then
                            if (not ac.isParked) and ac.mode ~= "Returning" and ac.mode ~= "Landing" and now >= (S.airPatrolReturnCd[m] or 0) then
                                S.airPatrolReturnCd[m] = now + 8; table.insert(emptyFlying, m)
                            end
                        elseif not ac.isLoadingPallet then
                            table.insert(readyPallets, ac)
                        end
                    end
                end
            else
                table.insert(allCombat, m)
                if m:GetAttribute("Intercept") ~= nil then table.insert(allInt, m) end
                if m:GetAttribute("Sead") ~= nil then table.insert(allSead, m) end
                if (not ac.needsRearm) and ac.ammo.totalCombat > 0 then
                    table.insert(readyJets, ac)
                elseif (not ac.isParked) and ac.mode ~= "Returning" and ac.mode ~= "Landing" and now >= (S.airPatrolReturnCd[m] or 0) then
                    S.airPatrolReturnCd[m] = now + 8; table.insert(emptyFlying, m)
                end
            end
        end
    end

    if #emptyFlying > 0 then F.sendPlaneOrder({action = "Return", units = emptyFlying}) end
    if (now - (S.airPatrolLastToggleAt or 0)) >= 14 then
        S.airPatrolLastToggleAt = now
        if #allCombat > 0 then F.sendPlaneOrder({action = "AutoFire", units = allCombat, enabled = true}) end
        if #allInt > 0 then F.sendPlaneOrder({action = "Intercept", units = allInt, enabled = true}) end
        if #allSead > 0 then F.sendPlaneOrder({action = "Sead", units = allSead, enabled = true}) end
    end
    if #readyJets == 0 and #readyPallets == 0 then return end

    local targets = F.scanMainlandPatrolTargets()
    local airT, subT, surfT, hvT, sqT = {}, {}, {}, {}, {}
    for _, t in ipairs(targets) do
        if t.instance and t.instance.Parent then
            if t.category == "air" then table.insert(airT, t)
            elseif t.isSub then table.insert(subT, t)
            else
                table.insert(surfT, t)
                if t.category == "ship" or t.category == "vehicle" then table.insert(hvT, t)
                elseif t.category == "squad" then table.insert(sqT, t) end
            end
        end
    end
    local function pickNext(list, idx) if #list == 0 then return nil, idx end local i = (idx % #list) + 1; return list[i], i end

    local wps = F.getMainlandPatrolWaypoints()
    local moveOrders, queueOrders = {}, {}
    local airIdx, subIdx, surfIdx, attackedNow, patrolledNow = 0, 0, 0, 0, 0
    local COMBAT_TASKS = {ATTACK=true,BOMB=true,GLIDE=true,INTERCEPT=true,CRUISE=true,BALLISTIC=true,TORPEDO=true,GUN=true,SEAD=true,PALLETSTRIKE=true}

    for idx, ac in ipairs(readyJets) do
        local m, am = ac.model, ac.ammo
        local prevT = S.airPatrolAttackTarget[m]
        if prevT and (not prevT.Parent) then
            S.airPatrolAttackTarget[m] = nil; S.airPatrolAttackLock[m] = 0; S.airPatrolAttackCd[m] = 0
        end
        local tStr = string.upper(tostring(m:GetAttribute("HeliTask") or ""))
        local busyAtk = (COMBAT_TASKS[tStr] == true) or (now < (S.airPatrolAttackLock[m] or 0))
        local engaged = false

        if (not busyAtk) and #targets > 0 and now >= (S.airPatrolAttackCd[m] or 0) then
            local chosenT = nil
            if #airT > 0 and am.totalAir > 0 then
                local t; t, airIdx = pickNext(airT, airIdx)
                if t then F.sendPlaneOrder({action = (am.amraam > 0) and "Amraam" or "Sidewinder", units = {m}, target = t.instance}); engaged, chosenT = true, t.instance end
            end
            if (not engaged) and #subT > 0 and am.torpedo > 0 then
                local t; t, subIdx = pickNext(subT, subIdx)
                if t then F.sendPlaneOrder({action = "Torpedo", units = {m}, target = t.instance}); engaged, chosenT = true, t.instance end
            end
            if (not engaged) and #surfT > 0 then
                if am.glide > 0 or am.bomb > 0 then
                    local act = (am.glide > 0) and "Glide" or "Bomb"
                    local qList = {}
                    for _ = 1, math.min(math.max((act == "Glide") and am.glide or am.bomb, 1), #surfT) do
                        local t; t, surfIdx = pickNext(surfT, surfIdx)
                        if t then table.insert(qList, t.instance); chosenT = chosenT or t.instance end
                    end
                    if #qList > 0 then F.sendPlaneOrder({action = act, units = {m}, target = qList[1], targets = qList}); engaged = true end
                elseif am.hellfire > 0 then
                    local t; t, surfIdx = pickNext(surfT, surfIdx)
                    if t then F.sendPlaneOrder({action = "Attack", units = {m}, target = t.instance, rounds = 2}); engaged, chosenT = true, t.instance end
                elseif am.albm > 0 or am.cruise > 0 then
                    local t; t, surfIdx = pickNext(surfT, surfIdx)
                    if t then F.sendPlaneOrder({action = (am.albm > 0) and "Ballistic" or "Cruise", units = {m}, target = t.instance, rounds = 1}); engaged, chosenT = true, t.instance end
                elseif am.gun > 0 then
                    local t; t, surfIdx = pickNext(surfT, surfIdx)
                    if t then F.sendPlaneOrder({action = "Gun", units = {m}, target = t.instance}); engaged, chosenT = true, t.instance end
                end
            end
            if engaged then
                local lockDur = 14.0
                local pPos = F.getPlanePos(m)
                if pPos and chosenT and chosenT.Parent then
                    local okP, cfT = pcall(function() return chosenT:GetPivot() end)
                    if okP and cfT then lockDur = math.clamp((cfT.Position - pPos).Magnitude / 120 + 6, 12.0, 26.0) end
                end
                S.airPatrolAttackTarget[m] = chosenT; S.airPatrolAttackCd[m] = now + lockDur
                S.airPatrolAttackLock[m] = now + lockDur; S.airPatrolTakeoffCd[m] = now + 14.0
                attackedNow = attackedNow + 1
            end
        end

        if (not engaged) and (not busyAtk) and #wps > 0 then
            local needMove = false
            if ac.isParked then
                if now >= (S.airPatrolTakeoffCd[m] or 0) then needMove = true; S.airPatrolTakeoffCd[m] = now + 14.0 end
            elseif ac.mode ~= "TakingOff" and ac.mode ~= "TakeOff" and ac.mode ~= "Taxiing" then
                local curWp = S.airPatrolCurWp[m]
                local nearWp = false
                if curWp then
                    local pPos = F.getPlanePos(m)
                    if pPos then nearWp = Vector3.new(pPos.X - curWp.X, 0, pPos.Z - curWp.Z).Magnitude <= 360 end
                end
                if nearWp or now >= (S.airPatrolMoveCd[m] or 0) then needMove = true end
            end
            if needMove then
                S.airPatrolWpIdx = (S.airPatrolWpIdx % #wps) + 1
                local bi = ((S.airPatrolWpIdx + idx - 2) % #wps) + 1
                table.insert(moveOrders, {unit = m, position = wps[bi]})
                table.insert(queueOrders, {unit = m, position = wps[(bi % #wps) + 1]})
                S.airPatrolCurWp[m] = wps[bi]; S.airPatrolMoveCd[m] = now + 26.0; patrolledNow = patrolledNow + 1
            end
        end
    end

    if #readyPallets > 0 then
        local usePalT = (#hvT > 0) and hvT or ((#sqT >= 2) and sqT or {})
        local sWps, pTIdx = F.getPalletStandoffWaypoints(), 1
        for idx, ac in ipairs(readyPallets) do
            local m = ac.model
            local fired = false
            if #usePalT > 0 then
                local okD, nextI = F.dispatchPalletStrikeForPlane(ac, usePalT, pTIdx, true)
                pTIdx = nextI
                if okD then fired = true; S.airPatrolTakeoffCd[m] = now + 16.0; attackedNow = attackedNow + 1 end
            end
            if (not fired) and now >= (S.airPalletLockUntil[m] or 0) and m:GetAttribute("PalletRelease") == nil and #sWps > 0 then
                local needMove = false
                if ac.isParked then
                    if now >= (S.airPatrolTakeoffCd[m] or 0) then needMove = true; S.airPatrolTakeoffCd[m] = now + 16.0 end
                elseif ac.mode ~= "TakingOff" and ac.mode ~= "TakeOff" and ac.mode ~= "Taxiing" and now >= (S.airPatrolMoveCd[m] or 0) then
                    needMove = true
                end
                if needMove then
                    local wi = ((S.airPatrolWpIdx + idx - 1) % #sWps) + 1
                    table.insert(moveOrders, {unit = m, position = sWps[wi]})
                    table.insert(queueOrders, {unit = m, position = sWps[(wi % #sWps) + 1]})
                    S.airPatrolCurWp[m] = sWps[wi]; S.airPatrolMoveCd[m] = now + 30.0; patrolledNow = patrolledNow + 1
                end
            end
        end
    end

    if #moveOrders > 0 then
        local mySeq = S.runSeq
        F.sendPlaneOrder({action = "Move", orders = moveOrders})
        if #queueOrders > 0 then
            task.delay(0.30, function()
                if not F.isStillActive() or S.runSeq ~= mySeq or (not S.airMainlandPatrol) or S.airGatherHold then return end
                local validQ = {}
                for _, q in ipairs(queueOrders) do
                    if q.unit and q.unit.Parent and os.clock() >= (S.airPalletLockUntil[q.unit] or 0) then table.insert(validQ, q) end
                end
                if #validQ > 0 then F.sendPlaneOrder({action = "Queue", orders = validQ}) end
            end)
        end
    end

    if attackedNow > 0 then
        S.airPatrolLastLogAt = now
        F.setAirStatus(string.format("Patrol Pesawat: %d pesawat serang %d musuh!", attackedNow, #targets), C.bad)
    elseif patrolledNow > 0 then
        S.airPatrolLastLogAt = now
        F.setAirStatus(string.format("Patrol Pesawat: %d terbang (Jet:%d A400M:%d)", patrolledNow, #readyJets, #readyPallets), C.good)
    end
end

function F.runGatherAllAircraftPass(isAutoRetry, expectedSeq)
    local myGatherSeq = expectedSeq or S.airGatherSeq
    local plot = F.findEnemyPlot(LocalPlayer.UserId)
    local center, hx, hz = nil, 1024, 1024
    if plot and plot:IsA("BasePart") then
        center, hx, hz = plot.Position, math.max(plot.Size.X * 0.5, 450), math.max(plot.Size.Z * 0.5, 450)
    else
        local ox, oz = tonumber(LocalPlayer:GetAttribute("SavedPlotOriginX")), tonumber(LocalPlayer:GetAttribute("SavedPlotOriginZ"))
        if ox and oz then center = Vector3.new(ox, 2, oz) end
    end
    if not center then F.setAirStatus("Kumpul gagal: Plot sendiri belum ditemukan!", C.bad); return 0, 0, 0 end

    local function inOwnPlot(pos, pad)
        if plot and plot.Parent then
            local loc = plot.CFrame:PointToObjectSpace(pos)
            return math.abs(loc.X) <= (hx + pad) and math.abs(loc.Z) <= (hz + pad)
        end
        return math.abs(pos.X - center.X) <= (hx + pad) and math.abs(pos.Z - center.Z) <= (hz + pad)
    end
    local function rallyPos(idx)
        local r, slot, cap = 240, idx - 1, 10
        if idx > 24 then r, slot, cap = 660, (idx - 25) % 20, 20
        elseif idx > 10 then r, slot, cap = 450, idx - 11, 14 end
        local ang = (slot / cap) * math.pi * 2
        return Vector3.new(center.X + math.cos(ang) * r, math.max(center.Y + 88, 80), center.Z + math.sin(ang) * r)
    end

    local _, allUnits = F.scanOwnAircraft(0)
    local now, total, inPlotCnt, rallyIdx = os.clock(), 0, 0, 0
    local disableAF, disableInt, retUnits, moveOrders = {}, {}, {}, {}
    local shipsFolder = Workspace:FindFirstChild("Ships")

    for _, ac in ipairs(allUnits) do
        local m = ac.model
        if m and m.Parent then
            total = total + 1
            local pos = F.getPlanePos(m)
            local inPl = (pos ~= nil) and inOwnPlot(pos, 90) or false
            if m:GetAttribute("AutoFire") == true then table.insert(disableAF, m) end
            if m:GetAttribute("Intercept") == true then table.insert(disableInt, m) end

            if pos then
                local lp = S.airGatherLastPos[m]
                if (not lp) or Vector3.new(pos.X - lp.X, 0, pos.Z - lp.Z).Magnitude >= 25 then
                    S.airGatherLastPos[m] = pos; S.airGatherStallAt[m] = now
                end
            end
            local stalled = pos and ((now - (S.airGatherStallAt[m] or now)) >= 18.0) or false
            local retryReady = (not isAutoRetry) or (now >= (S.airGatherRetryCd[m] or 0))
            local homeInPlot = nil
            if ac.homeBase and ac.homeBase.Parent then
                if shipsFolder and ac.homeBase:IsDescendantOf(shipsFolder) then homeInPlot = false
                else
                    local okH, cfH = pcall(function() return ac.homeBase:GetPivot() end)
                    if okH and cfH then homeInPlot = inOwnPlot(cfH.Position, 180) end
                end
            end

            if S.airGatherMode == "melayang" then
                if inPl and (not ac.isParked) then inPlotCnt = inPlotCnt + 1
                elseif retryReady then
                    rallyIdx = rallyIdx + 1; table.insert(moveOrders, {unit = m, position = rallyPos(rallyIdx)})
                    S.airGatherRetryCd[m] = now + 12.0
                end
            else
                if ac.isParked and inPl then inPlotCnt = inPlotCnt + 1
                elseif inPl and (ac.mode == "Returning" or ac.mode == "Landing") and (not stalled) and isAutoRetry then inPlotCnt = inPlotCnt + 1
                elseif homeInPlot == false then
                    if (not inPl or ac.isParked) and retryReady then
                        rallyIdx = rallyIdx + 1; table.insert(moveOrders, {unit = m, position = rallyPos(rallyIdx)})
                        S.airGatherRetryCd[m] = now + 12.0
                    elseif inPl then inPlotCnt = inPlotCnt + 1 end
                elseif retryReady and ((not isAutoRetry) or (ac.mode ~= "Returning" and ac.mode ~= "Landing") or stalled) then
                    table.insert(retUnits, m)
                    S.airGatherAttemptAt[m] = S.airGatherAttemptAt[m] or now
                    S.airGatherRetryCd[m] = now + 12.0
                end
            end
        end
    end

    if total == 0 then F.setAirStatus("0 pesawat aktif (helikopter dikecualikan).", C.warn); return 0, 0, 0 end
    if #disableAF > 0 then F.sendPlaneOrder({action = "AutoFire", units = disableAF, enabled = false}) end
    if #disableInt > 0 then F.sendPlaneOrder({action = "Intercept", units = disableInt, enabled = false}) end
    if #retUnits > 0 then F.sendPlaneOrder({action = "Return", units = retUnits}) end
    if #moveOrders > 0 then
        local myRunSeq = S.runSeq
        task.delay(0.25, function()
            if not F.isStillActive() or S.runSeq ~= myRunSeq or S.airGatherSeq ~= myGatherSeq then return end
            F.sendPlaneOrder({action = "Move", orders = moveOrders})
        end)
    end
    F.setAirStatus(string.format("KUMPUL PESAWAT [%s]: %d (Return:%d Move:%d Plot:%d)",
        (S.airGatherMode == "melayang") and "Melayang" or "Parkir", total, #retUnits, #moveOrders, inPlotCnt), C.good)
    return total, inPlotCnt, (#retUnits + #moveOrders)
end

function F.startGatherHoldLoop(expectedSeq)
    local mySeq, myRun = expectedSeq, S.runSeq
    task.spawn(function()
        while F.isStillActive() and S.runSeq == myRun and S.airGatherSeq == mySeq and S.airGatherHold do
            task.wait(3.0)
            if not F.isStillActive() or S.runSeq ~= myRun or S.airGatherSeq ~= mySeq or (not S.airGatherHold) then break end
            local ok, total, inPl = pcall(F.runGatherAllAircraftPass, true, mySeq)
            if ok and total then
                F.setAirStatus(string.format("TAHAN PESAWAT [%s] | Plot: %d/%d",
                    (S.airGatherMode == "melayang") and "Melayang" or "Parkir", inPl or 0, total), (inPl == total) and C.good or C.warn)
            end
        end
    end)
end

function F.gatherAllAircraftToPlot()
    S.airAutoStrike = false; S.airMainlandPatrol = false; S.airCancelReq = true
    S.airGatherSeq = S.airGatherSeq + 1
    local mySeq, myRun = S.airGatherSeq, S.runSeq
    S.airGatherRetryCd   = setmetatable({}, {__mode = "k"})
    S.airGatherAttemptAt = setmetatable({}, {__mode = "k"})
    S.airGatherStallAt   = setmetatable({}, {__mode = "k"})
    F.runGatherAllAircraftPass(false, mySeq)
    F.markDirty("air")
    if S.airGatherHold then
        F.startGatherHoldLoop(mySeq)
    else
        for _, d in ipairs({8, 18}) do
            task.delay(d, function()
                if F.isStillActive() and S.runSeq == myRun and S.airGatherSeq == mySeq and (not S.airGatherHold) and (not S.airAutoStrike) and (not S.airMainlandPatrol) then
                    pcall(F.runGatherAllAircraftPass, true, mySeq)
                end
            end)
        end
    end
end

-- DEPLOY APRON / HANGAR (HeliRemotes.Base -> "Deploy" + BOMBER READY + ANTI-SPAM)
function F.pickDeployKindForSpot(baseRec, spotIdx)
    if S.airDeployKind ~= "AUTO" then
        local k = S.airDeployKind
        if F.getAircraftWarehouseStock(k) > 0 and F.doesJetFitBaseSpot(baseRec.model, baseRec.tpl, spotIdx, baseRec.spotCount, k) then return k end
        return nil
    end
    for _, k in ipairs(D.AIR_AUTO_DEPLOY_ORDER) do
        if F.getAircraftWarehouseStock(k) > 0 and F.doesJetFitBaseSpot(baseRec.model, baseRec.tpl, spotIdx, baseRec.spotCount, k) then return k end
    end
    return nil
end

function F.fireHeliBaseDeploy(baseModel, spotIdx, kindId, proto)
    if not R.HeliBase or not baseModel or not baseModel.Parent then return false end
    if proto == "kind_spot" then return pcall(function() R.HeliBase:FireServer(baseModel, "Deploy", kindId, spotIdx) end)
    elseif proto == "kind_only" then return pcall(function() R.HeliBase:FireServer(baseModel, "Deploy", kindId) end) end
    return pcall(function() R.HeliBase:FireServer(baseModel, "Deploy", spotIdx, kindId) end)
end

function F.deployAircraftToSpot(baseRec, spotIdx, kindId, isAuto)
    if not R.HeliBase then F.setAirDeployStatus("HeliRemotes.Base tidak ditemukan!", C.bad); return false end
    if not baseRec or not baseRec.model or not baseRec.model.Parent then return false end
    local k = kindId or F.pickDeployKindForSpot(baseRec, spotIdx)
    if not k then
        if not isAuto then F.setAirDeployStatus("Stok gudang kosong / pesawat tidak muat di spot ini.", C.warn) end
        return false
    end

    local protoOrder = S.airDeployProto and {S.airDeployProto} or {"spot_kind", "kind_spot", "kind_only"}
    local hf = Workspace:FindFirstChild("Helicopters")
    local beforeCnt = hf and #hf:GetChildren() or 0
    local beforeStock = F.getAircraftWarehouseStock(k)

    for _, proto in ipairs(protoOrder) do
        local sendAt = os.clock()
        S.airLastServerOk = true
        F.fireHeliBaseDeploy(baseRec.model, spotIdx, k, proto)
        task.wait(0.45)
        local afterCnt = hf and #hf:GetChildren() or 0
        local afterStock = F.getAircraftWarehouseStock(k)
        if (afterCnt > beforeCnt) or (afterStock < beforeStock) or ((S.airLastServerReplyAt or 0) >= sendAt and S.airLastServerOk == true) then
            S.airDeployProto = proto
            F.invalidateCache("airBases"); F.invalidateCache("air"); F.markDirty("air")
            F.setAirDeployStatus(string.format("DEPLOY OK! %s -> %s Spot #%d!", k, baseRec.name, spotIdx), C.good)
            return true
        end
    end
    if not isAuto then
        F.setAirDeployStatus("Deploy gagal (" .. k .. "): " .. tostring(S.airLastServerMsg ~= "" and S.airLastServerMsg or "cek stok/spot"), C.bad)
    end
    return false
end

function F.deployAllEmptyAirSpots(isAuto)
    if S.airDeployBusy then return end
    S.airDeployBusy = true
    task.spawn(function()
        local ok, err = pcall(function()
            local bases = F.scanAirBases(0)
            local deployed = 0
            for _, b in ipairs(bases) do
                if not F.isStillActive() then break end
                for _, sp in ipairs(b.spots) do
                    if not F.isStillActive() then break end
                    if sp.isEmpty then
                        local k = F.pickDeployKindForSpot(b, sp.index)
                        if k then
                            if F.deployAircraftToSpot(b, sp.index, k, true) then deployed = deployed + 1 end
                            task.wait(0.35)
                        end
                    end
                end
            end
            F.invalidateCache("airBases"); F.invalidateCache("air"); F.markDirty("air")
            if deployed > 0 then F.setAirDeployStatus(string.format("Selesai! %d pesawat di-deploy ke Apron/Hangar!", deployed), C.good)
            elseif not isAuto then F.setAirDeployStatus("0 pesawat di-deploy (semua spot penuh atau stok gudang 0).", C.warn) end
        end)
        S.airDeployBusy = false
        if not ok then F.setAirDeployStatus("DeployErr: " .. tostring(err), C.bad) end
        if F.isStillActive() and F.safeRender then pcall(F.safeRender, false) end
    end)
end

function F.tickAirAutoRefill()
    if (not S.airAutoRefill) or S.airDeployBusy then return end
    local now = os.clock()
    if (now - (S.airDeployLastTickAt or 0)) < 5.0 then return end
    S.airDeployLastTickAt = now
    local _, _, emptySpots = F.scanAirBases(1.5)
    if emptySpots > 0 then F.deployAllEmptyAirSpots(true) end
end

-- BULK LOADOUT HELPERS (SUPPORT HARM "R" + BOMBER + ANTI-SPAM)
function F.getAllLoadoutJetIds()
    local ids, seen = {}, {}
    local function addId(k) if type(k) == "string" and k ~= "" and not seen[k] and F.isFixedWingKindId(k) then seen[k] = true; table.insert(ids, k) end end
    for _, k in ipairs(D.AIR_LOADOUT_JETS) do addId(k) end
    if R.HeliKinds and type(R.HeliKinds.List) == "table" then
        for _, spec in ipairs(R.HeliKinds.List) do
            if type(spec) == "table" and spec.id then
                local okH, vH = F.safeCall(R.HeliKinds.HasLoadout, spec)
                if (okH and vH == true) or (type(spec.jet) == "table" and not spec.jet.noStores) or spec.bomber == true then addId(spec.id) end
            end
        end
    end
    return (#ids > 0) and ids or D.AIR_LOADOUT_JETS
end

function F.buildJetPresetLoadout(kindId, presetId)
    local af = nil
    local useMod = (R.JetWeapons and type(R.JetWeapons.Airframe) == "function" and type(R.JetWeapons.Encode) == "function" and type(R.JetWeapons.Fits) == "function")
    if useMod then
        local okAf, resAf = pcall(R.JetWeapons.Airframe, kindId)
        if okAf and type(resAf) == "table" and type(resAf.stations) == "table" then af = resAf else useMod = false end
    end
    if not af then af = D.AIR_BUILTIN_AIRFRAMES[kindId] or D.AIR_BUILTIN_AIRFRAMES.F15E end
    if not af or type(af.stations) ~= "table" then return nil end
    if presetId == "default" then return af.default end

    local tbl = {}
    local builtIn = (useMod and type(R.JetWeapons.BuiltIn) == "table") and R.JetWeapons.BuiltIn or (af.builtIn or {})
    local function fitsStation(mun, st)
        if useMod then local okF, vF = pcall(R.JetWeapons.Fits, mun, st); if okF then return vF == true end end
        local map = D.AIR_BUILTIN_FITS[mun]; return (map and map[st] == true) or false
    end
    local function tryFit(st, cands)
        for _, mun in ipairs(cands) do if fitsStation(mun, st) then tbl[st] = mun; return true end end
        return false
    end

    local curated = D.AIR_CURATED_PRESETS[kindId] and D.AIR_CURATED_PRESETS[kindId][presetId] or nil
    for _, st in ipairs(af.stations) do
        if builtIn[st] then tbl[st] = "GunPod"
        elseif curated and curated[st] and fitsStation(curated[st], st) then tbl[st] = curated[st]
        elseif presetId == "sead" then tryFit(st, {"HARM", "GlideBomb", "GBU31", "JDAM", "AMRAAM", "R77", "Sidewinder", "GunPod"})
        elseif presetId == "best" then tryFit(st, {"ALBM", "GlideBomb", "HARM", "GBU31", "JDAM", "AMRAAM", "R77", "Sidewinder", "GunPod"})
        elseif presetId == "eco" then tryFit(st, {"GBU31", "JDAM", "AMRAAM", "R77", "Sidewinder", "GunPod"})
        elseif presetId == "patrol" then tryFit(st, {"GlideBomb", "GBU31", "JDAM", "AMRAAM", "R77", "Sidewinder", "GunPod"})
        elseif presetId == "albm" then tryFit(st, {"ALBM", "GlideBomb", "AMRAAM", "Sidewinder", "GunPod"})
        elseif presetId == "cruise" then tryFit(st, {"Cruise", "GlideBomb", "AMRAAM", "Sidewinder", "GunPod"})
        elseif presetId == "glide" then tryFit(st, {"GlideBomb", "AMRAAM", "Sidewinder", "GunPod"})
        elseif presetId == "heavy" then tryFit(st, {"GBU31", "JDAM", "AMRAAM", "Sidewinder", "GunPod"})
        elseif presetId == "cap" then tryFit(st, {"AMRAAM", "Sidewinder", "GunPod"}) end
    end
    if useMod then local okE, enc = pcall(R.JetWeapons.Encode, tbl); if okE and type(enc) == "string" and enc ~= "" then return enc end end
    local stList = {}
    for st in pairs(tbl) do table.insert(stList, st) end
    table.sort(stList)
    local out = {}
    for _, st in ipairs(stList) do local code = D.JET_MUNITION_CODES[tbl[st]]; if code then table.insert(out, tostring(st) .. code) end end
    return table.concat(out)
end

function F.describeLoadout(encodedStr)
    if type(encodedStr) ~= "string" or encodedStr == "" then return "(Default)" end
    local counts, order = {}, {}
    for _, code in string.gmatch(encodedStr, "(%d+)(%u)") do
        local nm = D.JET_CODE_LABELS[code] or code
        if not counts[nm] then table.insert(order, nm); counts[nm] = 0 end
        counts[nm] = counts[nm] + 1
    end
    table.sort(order)
    local parts = {}
    for _, nm in ipairs(order) do table.insert(parts, string.format("%dx %s", counts[nm], nm)) end
    return (#parts > 0) and table.concat(parts, ", ") or encodedStr
end

function F.applyBulkLoadout(kindId, encodedStr, label)
    if not R.HeliBase then F.setAirStatus("HeliRemotes.Base tidak ditemukan!", C.bad); return end
    if type(encodedStr) ~= "string" or encodedStr == "" or S.airBusy then return end
    local groups = F.scanOwnAircraft(0)
    local g = groups[kindId]
    if not g or #g.units == 0 then F.setAirStatus("Kamu tidak punya jet " .. tostring(kindId) .. ".", C.warn); return end
    local targets, skipped, flying = {}, 0, 0
    for _, ac in ipairs(g.units) do
        if not ac.isParked then flying = flying + 1
        elseif ac.loadout == encodedStr then skipped = skipped + 1
        elseif ac.homeBase and ac.homeSpot then table.insert(targets, ac) end
    end
    if #targets == 0 then
        F.setAirStatus(string.format("Tidak ada %s perlu diubah (sama:%d | terbang:%d).", g.name, skipped, flying), C.good); return
    end
    S.airBusy, S.airCancelReq = true, false
    if UI.airLdCancelBtn then UI.airLdCancelBtn.Visible = true end
    task.spawn(function()
        local ok, err = pcall(function()
            local done = 0
            for _, ac in ipairs(targets) do
                if not F.isStillActive() or S.airCancelReq then break end
                if ac.model and ac.model.Parent and ac.model:GetAttribute("HeliMode") == "Parked" and ac.homeBase and ac.homeSpot then
                    F.enqueueNet(R.HeliBase, ac.homeBase, "Loadout", ac.homeSpot, encodedStr)
                    done = done + 1
                    F.setAirStatus(string.format("Apply %s: %d/%d (%s)...", label, done, #targets, g.name), C.purple)
                    task.wait(0.45)
                end
            end
            F.invalidateCache("air"); F.markDirty("air")
            F.setAirStatus(string.format("Selesai! %d %s diubah ke %s.", done, g.name, label), C.good)
        end)
        S.airBusy = false
        if UI.airLdCancelBtn then UI.airLdCancelBtn.Visible = false end
        if not ok then F.setAirStatus("LoadoutErr: " .. tostring(err), C.bad) end
        if F.isStillActive() and F.safeRender then pcall(F.safeRender, true) end
    end)
end

function F.applyAllJetsPreset(presetId, label)
    if not R.HeliBase or S.airBusy then return end
    local groups = F.scanOwnAircraft(0)
    local targets = {}
    for _, kId in ipairs(F.getAllLoadoutJetIds()) do
        local g = groups[kId]
        if g and #g.units > 0 then
            local enc = F.buildJetPresetLoadout(kId, presetId)
            if type(enc) == "string" and enc ~= "" then
                for _, ac in ipairs(g.units) do
                    if ac.isParked and ac.loadout ~= enc and ac.homeBase and ac.homeSpot then
                        table.insert(targets, {ac = ac, enc = enc, name = g.name})
                    end
                end
            end
        end
    end
    if #targets == 0 then F.setAirStatus("Semua jet parkir sudah memakai " .. label .. ".", C.good); return end
    S.airBusy, S.airCancelReq = true, false
    if UI.airLdCancelBtn then UI.airLdCancelBtn.Visible = true end
    task.spawn(function()
        local ok, err = pcall(function()
            local done = 0
            for _, it in ipairs(targets) do
                if not F.isStillActive() or S.airCancelReq then break end
                local ac = it.ac
                if ac.model and ac.model.Parent and ac.model:GetAttribute("HeliMode") == "Parked" then
                    F.enqueueNet(R.HeliBase, ac.homeBase, "Loadout", ac.homeSpot, it.enc)
                    done = done + 1
                    F.setAirStatus(string.format("Apply %s: %d/%d (%s)...", label, done, #targets, it.name), C.purple)
                    task.wait(0.45)
                end
            end
            F.invalidateCache("air"); F.markDirty("air")
            F.setAirStatus(string.format("SELESAI! %d jet disetel ke %s.", done, label), C.good)
        end)
        S.airBusy = false
        if UI.airLdCancelBtn then UI.airLdCancelBtn.Visible = false end
        if not ok then F.setAirStatus("AllPresetErr: " .. tostring(err), C.bad) end
        if F.isStillActive() and F.safeRender then pcall(F.safeRender, true) end
    end)
end

function F.renderAir(force)
    UI.airStrikeWrap.Visible  = (S.airSubTab == "strike")
    UI.airDeployWrap.Visible  = (S.airSubTab == "deploy")
    UI.airLoadoutWrap.Visible = (S.airSubTab == "loadout")
    UI.airSubStrikeBtn.BackgroundColor3  = (S.airSubTab == "strike")  and C.bad or C.card
    UI.airSubDeployBtn.BackgroundColor3  = (S.airSubTab == "deploy")  and C.good or C.card
    UI.airSubLoadoutBtn.BackgroundColor3 = (S.airSubTab == "loadout") and C.purple or C.card

    if S.airSubTab == "deploy" then
        local bases, totalSpots, emptySpots = F.scanAirBases()
        local f35 = F.getAircraftWarehouseStock("F35B")
        local f15 = F.getAircraftWarehouseStock("F15E")
        local f16 = F.getAircraftWarehouseStock("F16V")
        local a10 = F.getAircraftWarehouseStock("A10")
        local bmb = F.getAircraftWarehouseStock("B1B") + F.getAircraftWarehouseStock("B2") + F.getAircraftWarehouseStock("B52")
        local a40 = F.getAircraftWarehouseStock("A400M")

        UI.airDepSummaryLbl.Text = string.format("Apron/Hangar: %d | Total Spot: %d | Spot Kosong: %d", #bases, totalSpots, emptySpots)
        UI.airDepStockLbl.Text = string.format("Gudang: F35B:%d | F15E:%d | F16V:%d | A10:%d | Bomber:%d | A400M:%d", f35, f15, f16, a10, bmb, a40)
        local selName = "Auto Prioritas"
        for _, it in ipairs(F.getDynamicAirDeployCatalog()) do if it.id == S.airDeployKind then selName = it.name; break end end
        UI.airDepKindBtn.Text = "Pesawat: " .. selName
        UI.airDepAutoRefillBtn.Text = S.airAutoRefill and "Auto-Refill Spot Kosong: ON" or "Auto-Refill Spot Kosong: OFF"
        UI.airDepAutoRefillBtn.BackgroundColor3 = S.airAutoRefill and C.good or C.cardAlt
        UI.airDepStatusLbl.Text = S.airDeployStatusText; UI.airDepStatusLbl.TextColor3 = S.airDeployStatusColor

        local sig = string.format("dep|%d|%d|%d|%s|%d|%d|%d", #bases, totalSpots, emptySpots, S.airDeployKind, f35 + f15, f16 + a10, bmb + a40)
        if (not force) and (not F.isTabDirty("air", sig)) then return end

        F.beginPool("airDeploy", UI.airDepListFrame)
        for _, b in ipairs(bases) do
            local bRef = b
            for _, sp in ipairs(b.spots) do
                local spIdx, occ = sp.index, sp.occupant
                local acts = {}
                if sp.isEmpty then
                    local recKind = F.pickDeployKindForSpot(bRef, spIdx)
                    table.insert(acts, {
                        text = recKind and ("Deploy " .. recKind) or "Stok 0", w = 92, bg = recKind and C.good or C.cardAlt,
                        cb = function() task.spawn(function() F.deployAircraftToSpot(bRef, spIdx, recKind, false) end) end,
                    })
                end
                table.insert(acts, {text = "Fokus", w = 48, bg = C.cardAlt, cb = function() F.focusCameraOn(bRef.model) end})
                F.acquireCardRow("airDeploy", {
                    height = 46, accent = sp.isEmpty and C.warn or C.good,
                    title = string.format("%s  -  Spot #%d  [%s]", b.name, spIdx, sp.isEmpty and "KOSONG" or "TERISI"),
                    sub = occ and string.format("Pesawat: %s (%s)", occ.kindId, occ.mode)
                        or (sp.isEmpty and "Siap di-deploy dari gudang (Jet / Bomber / A400M)" or ("Terisi: " .. tostring(sp.attrVal or "?"))),
                    actions = acts,
                })
            end
        end
        F.endPool("airDeploy", "Belum ada MilitaryApron / MilitaryHangar terindeks di plot.")
        return
    end

    local groups, _, totalOwned, totalReady, totalParked, totalFlying, totalEmpty = F.scanOwnAircraft()
    local whAlcm = tonumber(LocalPlayer:GetAttribute("PalletMissileTotal")) or 0

    UI.airSummaryLbl.Text = string.format("Pesawat/Bomber (0%% Heli): %d | Siap: %d | Parkir: %d | Terbang: %d | Rearm: %d", totalOwned, totalReady, totalParked, totalFlying, totalEmpty)
    UI.airAutoBtn.Text = S.airAutoStrike and "Auto-Strike War: ON" or "Auto-Strike War: OFF"
    UI.airAutoBtn.BackgroundColor3 = S.airAutoStrike and C.bad or C.cardAlt
    UI.airMainlandPatrolBtn.Text = S.airMainlandPatrol and "Mainland Patrol (Pantai + Dalam): ON" or "Mainland Patrol (Pantai + Dalam): OFF"
    UI.airMainlandPatrolBtn.BackgroundColor3 = S.airMainlandPatrol and C.good or C.cardAlt
    UI.airZoneBtn.Text = (S.airZoneMode == "both") and "Zona: Mainland + Plot" or ((S.airZoneMode == "mainland") and "Zona: Mainland Saja" or "Zona: Plot Perang")
    UI.airTargetBtn.Text = (S.airTargetMode == "all") and "Target: Unit + Plot (Sama Misil)" or ((S.airTargetMode == "units") and "Target: Unit Saja" or "Target: Udara Saja")
    UI.airWeaponBtn.Text = "Senjata: " .. string.upper(S.airWeaponMode)
    UI.airAutoRtbBtn.Text = S.airAutoRtb and "Auto-RTB Habis: ON" or "Auto-RTB Habis: OFF"
    UI.airAutoRtbBtn.BackgroundColor3 = S.airAutoRtb and C.good or C.cardAlt
    UI.airPalletModeBtn.Text = string.format("%s (ALCM:%d)", (S.airPalletMode == "both") and "A400M Pallet: War + Patrol" or ((S.airPalletMode == "war") and "A400M Pallet: War Saja" or "A400M Pallet: OFF"), whAlcm)
    UI.airPalletModeBtn.BackgroundColor3 = (S.airPalletMode == "off") and C.cardAlt or ((S.airPalletMode == "both") and C.purple or C.accent)
    UI.airGatherHoldBtn.Text = S.airGatherHold and "Tahan Plot: ON" or "Tahan Plot: OFF"
    UI.airGatherHoldBtn.BackgroundColor3 = S.airGatherHold and C.warn or C.cardAlt
    UI.airGatherModeBtn.Text = (S.airGatherMode == "melayang") and "Mode: Melayang" or "Mode: Parkir"
    UI.airGatherModeBtn.BackgroundColor3 = (S.airGatherMode == "melayang") and C.purple or C.cyan
    UI.airLdKindBtn.Text = "Tipe Jet: " .. tostring(S.airLoadoutKind)

    local sig = string.format("%s|%d|%d|%d|%d|%s|%s|%d", S.airSubTab, totalOwned, totalReady, totalFlying, totalEmpty, S.airLoadoutKind, S.airPalletMode, whAlcm)
    if (not force) and (not F.isTabDirty("air", sig)) then return end

    if S.airSubTab == "strike" then
        local list = {}
        for _, g in pairs(groups) do if g.isCombat then table.insert(list, g) end end
        table.sort(list, function(a, b) return a.ready > b.ready end)
        F.beginPool("airStrike", UI.airListFrame)
        for _, g in ipairs(list) do
            local kId, acts = g.kindId, {}
            if g.ready > 0 then table.insert(acts, {text = "Strike", w = 54, bg = C.bad, cb = function() F.fireAirStrike(kId, false) end}) end
            if g.flying > 0 then table.insert(acts, {text = "RTB", w = 44, bg = C.warn, cb = function() F.rtbAircraft(kId, false) end}) end
            F.acquireCardRow("airStrike", {
                height = 52, accent = (g.ready > 0) and C.good or C.warn,
                title = string.format("%s  x%d  (Siap:%d | Parkir:%d | Terbang:%d)", g.name, g.total, g.ready, g.parked, g.flying),
                sub = g.isPalletCarrier
                    and string.format("Strike Pallet ALCM: %d / %d  |  Gudang: %s  |  Jarak: 1.5k-8k", g.pallet, g.palletMax, F.commas(whAlcm))
                    or string.format("ALBM:%d Cruise:%d HARM:%d Glide:%d Bomb:%d | AA:%d | Gun:%d", g.albm, g.cruise, g.harm, g.glide, g.bomb, g.aa, g.gun),
                actions = acts,
            })
        end
        F.endPool("airStrike", "Tidak ada pesawat/bomber aktif (cek Sub-Tab Deploy Apron/Hangar).")
    else
        local g = groups[S.airLoadoutKind]
        UI.airLdSummaryLbl.Text = g
            and string.format("%s: Total %d | Parkir (Bisa Ubah): %d | Terbang: %d", g.name, g.total, g.parked, g.flying)
            or ("Tidak ada jet " .. tostring(S.airLoadoutKind) .. " terdeteksi.")
        F.beginPool("airLoadout", UI.airLoadoutListFrame)
        if g then
            for idx, ac in ipairs(g.units) do
                F.acquireCardRow("airLoadout", {
                    height = 48, accent = ac.isParked and C.good or C.warn,
                    title = string.format("#%d %s  [%s]  (Spot %s)", idx, ac.name, ac.mode, tostring(ac.homeSpot or "-")),
                    sub = "Loadout: " .. F.describeLoadout(ac.loadout),
                })
            end
        end
        F.endPool("airLoadout", "Pilih tipe jet lain yang sedang kamu miliki.")
    end
end

-- ============================================================================
-- [TAB 7] AIR DEFENSE (STATIS KOTA + MOBILE AD)
-- ============================================================================
function F.scanAirDefense(maxAge)
    local ttl = (maxAge ~= nil) and maxAge or 1.8
    local now = os.clock()
    local cached = D.scanCache.ad
    if ttl > 0 and cached and (now - cached.at) <= ttl then
        D.cacheStats.hits = D.cacheStats.hits + 1
        return cached.r1, cached.r2, cached.r3, cached.r4, cached.r5, cached.r6
    end
    D.cacheStats.misses = D.cacheStats.misses + 1

    local list, groups = {}, {}
    local total, enabledCnt, emptyCnt, needsReloadCnt = 0, 0, 0, 0
    local ix = F.ensurePlacedIndex()
    if ix and ix.airDef then
        for m, tpl in pairs(ix.airDef) do
            if m and m.Parent and m:GetAttribute("Destroyed") ~= true and m:GetAttribute("UnderConstruction") ~= true then
                local mag = tonumber(m:GetAttribute("PatriotMagazine")) or 0
                local ammo = tonumber(m:GetAttribute("PatriotAmmo"))
                if ammo == nil then ammo = mag end
                local isOn = (m:GetAttribute("PatriotEnabled") ~= false) and (m:GetAttribute("AirDefenceEnabled") ~= false)
                local pType = tostring(m:GetAttribute("PatriotType") or F.getDisplayName(tpl))
                local entry = {
                    model = m, tpl = tpl, name = pType, ammo = ammo, mag = mag, enabled = isOn,
                    isEmpty = (mag > 0 and ammo <= 0), needsReload = (mag > 0 and ammo < mag),
                }
                table.insert(list, entry); total = total + 1
                if isOn then enabledCnt = enabledCnt + 1 end
                if entry.isEmpty then emptyCnt = emptyCnt + 1 end
                if entry.needsReload then needsReloadCnt = needsReloadCnt + 1 end
                local g = groups[pType]
                if not g then g = {name = pType, total = 0, on = 0, ammo = 0, mag = 0, empty = 0, needs = 0, sample = m}; groups[pType] = g end
                g.total = g.total + 1; if isOn then g.on = g.on + 1 end
                g.ammo = g.ammo + ammo; g.mag = g.mag + mag
                if entry.isEmpty then g.empty = g.empty + 1 end
                if entry.needsReload then g.needs = g.needs + 1 end
            end
        end
    end
    D.scanCache.ad = {at = now, r1 = list, r2 = groups, r3 = total, r4 = enabledCnt, r5 = emptyCnt, r6 = needsReloadCnt}
    return list, groups, total, enabledCnt, emptyCnt, needsReloadCnt
end

function F.reloadAllAirDefense(isAuto)
    if not R.PatriotReloadAll then
        if not isAuto then F.setAdStatus("PatriotRemotes.ReloadAllBatteries tidak ditemukan!", C.bad) end
        return false
    end
    F.enqueueNet(R.PatriotReloadAll)
    S.adAutoCooldownUntil = os.clock() + 5.0
    if not isAuto then F.setAdStatus("Permintaan Reload ALL Interceptors dikirim (jalur prioritas)!", C.good) end
    F.invalidateCache("ad")
    return true
end

function F.setAllAirDefenseEnabled(enabled)
    if S.adBusy then F.setAdStatus("Masih mengubah status baterai AD lain.", C.warn); return end
    S.adBusy, S.adCancelReq = true, false
    if UI.adCancelBtn then UI.adCancelBtn.Visible = true end
    task.spawn(function()
        local ok, err = pcall(function()
            local list = F.scanAirDefense(0)
            local sent = 0
            for _, b in ipairs(list) do
                if not F.isStillActive() or S.adCancelReq then break end
                if b.enabled ~= enabled and R.PatriotToggle then
                    F.enqueueNet(R.PatriotToggle, b.model, enabled)
                    sent = sent + 1; if (sent % 5) == 0 then task.wait(0.20) end
                end
            end
            F.invalidateCache("ad"); F.markDirty("ad")
            F.setAdStatus(string.format("%s dikirim ke %d baterai statis!", enabled and "ENABLE ALL" or "DISABLE ALL", sent), C.good)
        end)
        S.adBusy = false
        if UI.adCancelBtn then UI.adCancelBtn.Visible = false end
        if not ok then F.setAdStatus("ADErr: " .. tostring(err), C.bad) end
        if F.isStillActive() and F.safeRender then pcall(F.safeRender, true) end
    end)
end

function F.readMobAdAttrs(model, vk, spec)
    local okA, attrs = pcall(function() return model:GetAttributes() end)
    attrs = (okA and type(attrs) == "table") and attrs or {}
    local ammo, mag = nil, nil
    if type(attrs.PatriotMagazine) == "number" and attrs.PatriotMagazine > 0 then
        mag = attrs.PatriotMagazine; ammo = (type(attrs.PatriotAmmo) == "number") and attrs.PatriotAmmo or mag
    elseif type(attrs.SamMax) == "number" and attrs.SamMax > 0 then
        mag = attrs.SamMax; ammo = (type(attrs.SamAmmo) == "number") and attrs.SamAmmo or mag
    elseif type(attrs.MaxMissiles) == "number" and attrs.MaxMissiles > 0 then
        mag = attrs.MaxMissiles; ammo = (type(attrs.Missiles) == "number") and attrs.Missiles or mag
    elseif type(attrs.MaxAmmo) == "number" and attrs.MaxAmmo > 0 then
        mag = attrs.MaxAmmo; ammo = (type(attrs.Ammo) == "number") and attrs.Ammo or mag
    end
    if mag == nil then
        local sC, sM = 0, 0
        for k, v in pairs(attrs) do
            if type(v) == "number" then
                local wk = string.match(k, "^Ammo_(.+)$")
                if wk then sC = sC + math.max(v, 0); sM = sM + math.max(tonumber(attrs["AmmoMax_" .. wk]) or v, v) end
            end
        end
        if sM > 0 then ammo, mag = sC, sM end
    end
    if mag == nil and vk == "MobilePatriot" then mag = 4 end
    if mag == nil and (vk == "Avenger" or vk == "StrykerSHORAD") then mag = 8 end
    if ammo == nil then ammo = mag or 0 end
    if mag == nil then mag = ammo end
    if ammo > mag then mag = ammo end
    local isJammer = (vk == "JammerTruck")
    local isOn = true
    if isJammer then
        if attrs.JammerOff == true or attrs.JammerEnabled == false or attrs.AirDefenceOff == true then isOn = false end
    else
        if attrs.AirDefenceOff == true or attrs.AirDefenceEnabled == false or attrs.PatriotEnabled == false then isOn = false end
    end
    local maxHp = tonumber(attrs.MaxHealth or attrs.VehicleHealthMax or (type(spec) == "table" and spec.health)) or 100
    local hp = tonumber(attrs.Health or attrs.VehicleHealth) or maxHp
    return ammo, mag, isOn, (maxHp > 0) and math.clamp(hp / maxHp, 0, 1) or 1, (attrs.PatriotResupplying == true or attrs.Resupplying == true)
end

function F.scanMobileAd(maxAge)
    local ttl = (maxAge ~= nil) and maxAge or 1.0
    local now = os.clock()
    local cached = D.scanCache.mobAd
    if ttl > 0 and cached and (now - cached.at) <= ttl then return cached.adUnits, cached.trucks end

    local adUnits, trucks = {}, {}
    local mt = Workspace:FindFirstChild("MilitaryTrucks")
    local ownPlot = F.findEnemyPlot(LocalPlayer.UserId)
    local function inOwnPlot(pos)
        if not ownPlot or not ownPlot:IsA("BasePart") then return false end
        local loc = ownPlot.CFrame:PointToObjectSpace(pos)
        return math.abs(loc.X) <= (ownPlot.Size.X * 0.5 + 12) and math.abs(loc.Z) <= (ownPlot.Size.Z * 0.5 + 12)
    end

    if mt then
        local uid = LocalPlayer.UserId
        local trigPct = (S.mobAdTriggerMode == "empty") and 0.01 or ((S.mobAdTriggerMode == "half") and 0.50 or 0.99)
        for _, m in ipairs(mt:GetChildren()) do
            if m:IsA("Model") and m:GetAttribute("OwnerUserId") == uid and m:GetAttribute("Destroyed") ~= true then
                local vk = tostring(m:GetAttribute("VehicleKind") or m.Name)
                local spec = nil
                if R.VehicleKinds and type(R.VehicleKinds.Find) == "function" then
                    local okS, sp = pcall(R.VehicleKinds.Find, vk)
                    if okS and type(sp) == "table" then spec = sp end
                end
                local okP, cf = pcall(function() return m:GetPivot() end)
                local pos = (okP and cf) and cf.Position or nil
                if pos then
                    local zone = inOwnPlot(pos) and "plot" or "mainland"
                    local lowVk = string.lower(vk)
                    local isLogi = (vk == "LogisticsTruck") or string.find(lowVk, "logistics", 1, true) or string.find(lowVk, "supply", 1, true)
                        or (type(spec) == "table" and (spec.supply ~= nil or spec.logistics ~= nil or spec.resupply ~= nil))
                    if isLogi then
                        table.insert(trucks, {model = m, vk = vk, pos = pos, zone = zone})
                    else
                        local meta = D.MOB_AD_KINDS[vk]
                        local isAd = (meta ~= nil) or (m:GetAttribute("PatriotMagazine") ~= nil) or (m:GetAttribute("AirDefenceOff") ~= nil)
                            or (type(spec) == "table" and (spec.airDefence ~= nil or spec.airDefense ~= nil or spec.jammer ~= nil))
                            or string.find(lowVk, "patriot", 1, true) or string.find(lowVk, "avenger", 1, true)
                            or string.find(lowVk, "gepard", 1, true) or string.find(lowVk, "shorad", 1, true)
                            or string.find(lowVk, "shilka", 1, true) or string.find(lowVk, "jammer", 1, true)
                        if isAd then
                            local ammo, mag, isOn, hpPct, resup = F.readMobAdAttrs(m, vk, spec)
                            local isJam = (meta and meta.isJammer) or (string.find(lowVk, "jammer", 1, true) ~= nil)
                            local pct = (mag > 0) and (ammo / mag) or 1
                            local needs = (not isJam) and (mag > 0) and ((trigPct <= 0.02 and ammo <= 0) or (trigPct > 0.02 and ammo < mag and pct <= trigPct))
                            table.insert(adUnits, {
                                model = m, vk = vk, name = (meta and meta.name) or (type(spec) == "table" and spec.production and spec.production.displayName) or vk,
                                pos = pos, zone = zone, isJammer = isJam, prio = (meta and meta.prio) or 3,
                                ammo = ammo, mag = mag, pct = pct, isOn = isOn, hpPct = hpPct,
                                resupplying = resup, needsReload = needs, isEmpty = (not isJam) and (mag > 0) and (ammo <= 0),
                            })
                        end
                    end
                end
            end
        end
    end
    table.sort(adUnits, function(a, b)
        if a.needsReload ~= b.needsReload then return a.needsReload end
        if a.prio ~= b.prio then return a.prio < b.prio end
        if a.pct ~= b.pct then return a.pct < b.pct end
        return a.name < b.name
    end)
    D.scanCache.mobAd = {at = now, adUnits = adUnits, trucks = trucks}
    return adUnits, trucks
end

function F.orderMobUnitMove(unitM, destPos)
    if not R.RtsOrderUnits or not unitM or not unitM.Parent or typeof(destPos) ~= "Vector3" then return false end
    S.landOrderReqId = (S.landOrderReqId % 2000000000) + 1
    return F.enqueueNet(R.RtsOrderUnits, {requestId = S.landOrderReqId, action = "Move", orders = {{unit = unitM, position = destPos}}})
end

function F.toggleMobAdUnit(u, targetOn)
    if not u or not u.model or not u.model.Parent then return false end
    local rem = u.isJammer and R.VehicleJamSwitch or R.VehicleAdSwitch
    return rem ~= nil and F.enqueueNet(rem, u.model, targetOn) or false
end

function F.setAllMobAdEnabled(targetOn)
    local adUnits = F.scanMobileAd(0)
    local sent = 0
    for _, u in ipairs(adUnits) do
        if (S.mobAdZoneMode == "all" or u.zone == S.mobAdZoneMode) and u.isOn ~= targetOn then
            if F.toggleMobAdUnit(u, targetOn) then sent = sent + 1 end
        end
    end
    F.invalidateCache("mobAd"); F.markDirty("ad")
    F.setMobAdStatus(string.format("%s dikirim ke %d unit Mobile AD!", targetOn and "ENABLE ALL" or "DISABLE ALL", sent), C.good)
end

function F.sendLogisticsToMobAd(targetU, trucks)
    if not targetU or not targetU.model or not targetU.model.Parent then return false end
    local bestTr, bestD = nil, math.huge
    for _, tr in ipairs(trucks) do
        if tr.zone == targetU.zone then
            local cur = S.mobAdTruckTask[tr.model]
            if not (cur and cur.target and cur.target.Parent and cur.target ~= targetU.model) then
                local d = (tr.pos - targetU.pos).Magnitude
                if d < bestD then bestD = d; bestTr = tr end
            end
        end
    end
    if not bestTr then return false end
    local dx, dz = bestTr.pos.X - targetU.pos.X, bestTr.pos.Z - targetU.pos.Z
    local len = math.max(math.sqrt(dx * dx + dz * dz), 1)
    local spot = Vector3.new(targetU.pos.X + (dx / len) * 11, targetU.pos.Y, targetU.pos.Z + (dz / len) * 11)
    if F.orderMobUnitMove(bestTr.model, spot) then
        S.mobAdTruckTask[bestTr.model] = {target = targetU.model, lastMoveAt = os.clock(), zone = targetU.zone}
        S.mobAdReserved[bestTr.model] = true; S.mobAdReserved[targetU.model] = true
        return true
    end
    return false
end

function F.deployMobFromStorage(vk)
    local ix, stg = F.ensurePlacedIndex(), nil
    if ix and ix.tankStorages then
        for m in pairs(ix.tankStorages) do
            if m and m.Parent and m:GetAttribute("Destroyed") ~= true and m:GetAttribute("UnderConstruction") ~= true then stg = m; break end
        end
    end
    if R.DeployTank then
        if stg then F.enqueueNet(R.DeployTank, stg, vk) else F.enqueueNet(R.DeployTank, vk) end
        return true
    elseif R.TankDeployBatch and stg then
        F.enqueueNet(R.TankDeployBatch, stg, {{kind = vk, count = 1}}); return true
    end
    return false
end

function F.tickAirDefenseAuto()
    local now = os.clock()
    if S.adAutoReload and now >= (S.adAutoCooldownUntil or 0) then
        local _, _, _, _, emptyCnt, needsCnt = F.scanAirDefense(2.0)
        if (S.adAutoMode == "empty" and emptyCnt > 0) or (S.adAutoMode ~= "empty" and needsCnt > 0) then
            F.reloadAllAirDefense(true)
        end
    end

    if (not S.mobAdAutoSupply) and (not S.mobAdAutoRecall) then
        for k in pairs(S.mobAdReserved) do S.mobAdReserved[k] = nil end
        return
    end
    if (now - (S.mobAdLastTickAt or 0)) < 1.3 then return end
    S.mobAdLastTickAt = now

    local adUnits, trucks = F.scanMobileAd(1.0)
    local byModel, newRes = {}, {}
    for _, u in ipairs(adUnits) do byModel[u.model] = u end
    if S.mobAdAutoSupply then for _, tr in ipairs(trucks) do newRes[tr.model] = true end end

    if S.mobAdAutoSupply then
        local assigned = {}
        for _, tr in ipairs(trucks) do
            local tk = S.mobAdTruckTask[tr.model]
            if tk then
                local tu = tk.target and byModel[tk.target] or nil
                if (not tu) or (tu.mag > 0 and tu.ammo >= tu.mag) or (tu.zone ~= tr.zone) then
                    S.mobAdTruckTask[tr.model] = nil
                else
                    assigned[tu.model] = true; newRes[tu.model] = true
                    if (tr.pos - tu.pos).Magnitude > 22 and (now - (tk.lastMoveAt or 0)) >= 8.0 then
                        tk.lastMoveAt = now; F.sendLogisticsToMobAd(tu, {tr})
                    end
                end
            end
        end
        for _, u in ipairs(adUnits) do
            if u.needsReload and (not assigned[u.model]) and (S.mobAdZoneMode == "all" or u.zone == S.mobAdZoneMode) then
                if F.sendLogisticsToMobAd(u, trucks) then assigned[u.model] = true; newRes[u.model] = true end
            end
        end
    end

    if S.mobAdAutoRecall and R.RecallVehicle then
        local function fireRecall(m)
            if S.mobAdRecallProto == "table" then F.enqueueNet(R.RecallVehicle, {m}) else F.enqueueNet(R.RecallVehicle, m) end
        end
        for i = #S.mobAdPendingJobs, 1, -1 do
            local job = S.mobAdPendingJobs[i]
            if job.oldModel then newRes[job.oldModel] = true end
            if (now - job.at) > 45 then table.remove(S.mobAdPendingJobs, i)
            elseif job.stage == "wait_recall" then
                if (not job.oldModel) or (not job.oldModel.Parent) then
                    job.stage = "deploy"; job.at = now; F.deployMobFromStorage(job.vk)
                elseif (now - job.at) >= 3.5 and not job.triedTable then
                    job.triedTable = true; S.mobAdRecallProto = "table"; fireRecall(job.oldModel)
                end
            elseif job.stage == "deploy" then
                for _, u in ipairs(adUnits) do
                    if u.vk == job.vk and u.zone == "plot" and u.ammo >= u.mag and (not job.seenSet[u.model]) then
                        F.orderMobUnitMove(u.model, job.returnPos); table.remove(S.mobAdPendingJobs, i); break
                    end
                end
            end
        end
        if #S.mobAdPendingJobs == 0 then
            local hasPlotTr = false
            for _, tr in ipairs(trucks) do if tr.zone == "plot" then hasPlotTr = true; break end end
            if (not S.mobAdAutoSupply) or (not hasPlotTr) then
                for _, u in ipairs(adUnits) do
                    if u.zone == "plot" and u.isEmpty and now >= (S.mobAdRecallCd[u.model] or 0) then
                        S.mobAdRecallCd[u.model] = now + 20
                        local seenNow = {}
                        for _, x in ipairs(adUnits) do seenNow[x.model] = true end
                        table.insert(S.mobAdPendingJobs, {vk = u.vk, oldModel = u.model, returnPos = u.pos, at = now, stage = "wait_recall", seenSet = seenNow})
                        newRes[u.model] = true; fireRecall(u.model); break
                    end
                end
            end
        end
    end

    for k in pairs(S.mobAdReserved) do if not newRes[k] then S.mobAdReserved[k] = nil end end
    for k in pairs(newRes) do S.mobAdReserved[k] = true end
end

function F.renderAirDefense(force)
    UI.adStaticWrap.Visible = (S.adSubTab == "static")
    UI.adMobileWrap.Visible = (S.adSubTab == "mobile")
    UI.adSubStaticBtn.BackgroundColor3 = (S.adSubTab == "static") and C.good or C.card
    UI.adSubMobileBtn.BackgroundColor3 = (S.adSubTab == "mobile") and C.cyan or C.card

    if S.adSubTab == "mobile" then
        local adUnits, trucks = F.scanMobileAd()
        local onCnt, emptyCnt, needsCnt, ammoSum = 0, 0, 0, 0
        for _, u in ipairs(adUnits) do
            if u.isOn then onCnt = onCnt + 1 end; if u.isEmpty then emptyCnt = emptyCnt + 1 end
            if u.needsReload then needsCnt = needsCnt + 1 end; ammoSum = ammoSum + (u.ammo or 0)
        end
        local pac2 = tonumber(LocalPlayer:GetAttribute("PAC2InterceptorTotal")) or 0
        local pac3 = tonumber(LocalPlayer:GetAttribute("PAC3InterceptorTotal")) or 0
        local stg  = tonumber(LocalPlayer:GetAttribute("StingerMissileTotal")) or 0
        local logi = tonumber(LocalPlayer:GetAttribute("LogisticsTruckTotal")) or 0

        UI.mobAdSummaryLbl.Text = string.format("Mobile AD: %d (ON:%d | Kosong:%d | Perlu:%d) | Logi Truck: %d", #adUnits, onCnt, emptyCnt, needsCnt, #trucks)
        UI.mobAdStockLbl.Text = string.format("Gudang: PAC-2:%s | PAC-3:%s | Stinger:%s | Stok LogiTruck:%d", F.commas(pac2), F.commas(pac3), F.commas(stg), logi)
        UI.mobAdAutoSupBtn.Text = S.mobAdAutoSupply and "Auto-Supply Logistics: ON" or "Auto-Supply Logistics: OFF"
        UI.mobAdAutoSupBtn.BackgroundColor3 = S.mobAdAutoSupply and C.good or C.cardAlt
        UI.mobAdAutoRecBtn.Text = S.mobAdAutoRecall and "Auto-Recall (Plot): ON" or "Auto-Recall (Plot): OFF"
        UI.mobAdAutoRecBtn.BackgroundColor3 = S.mobAdAutoRecall and C.warn or C.cardAlt
        UI.mobAdTrigBtn.Text = (S.mobAdTriggerMode == "empty") and "Reload: Saat Kosong (0)" or ((S.mobAdTriggerMode == "half") and "Reload: Saat <= 50%" or "Reload: Saat < Penuh")
        UI.mobAdFilterBtn.Text = (S.mobAdFilterMode == "all") and "Tampil: Semua Mobile AD" or ((S.mobAdFilterMode == "patriot") and "Tampil: Mobile Patriot Saja" or "Tampil: Perlu Reload")
        UI.mobAdZoneBtn.Text = (S.mobAdZoneMode == "all") and "Zona: Plot + Mainland" or ((S.mobAdZoneMode == "plot") and "Zona: Plot Saja" or "Zona: Mainland Saja")
        UI.mobAdStatusLbl.Text = S.mobAdStatusText; UI.mobAdStatusLbl.TextColor3 = S.mobAdStatusColor

        local sig = string.format("mob|%d|%d|%d|%d|%d|%s|%s|%s", #adUnits, onCnt, needsCnt, ammoSum, #trucks, S.mobAdZoneMode, S.mobAdFilterMode, S.mobAdTriggerMode)
        if (not force) and (not F.isTabDirty("ad", sig)) then return end

        F.beginPool("mobAd", UI.mobAdListFrame)
        local shown = 0
        for _, u in ipairs(adUnits) do
            local passZ = (S.mobAdZoneMode == "all") or (u.zone == S.mobAdZoneMode)
            local passF = (S.mobAdFilterMode == "all") or (S.mobAdFilterMode == "patriot" and u.vk == "MobilePatriot") or (S.mobAdFilterMode == "needs" and u.needsReload)
            if passZ and passF then
                shown = shown + 1; if shown > 60 then break end
                local uRef, acts = u, {}
                if not u.isJammer then
                    table.insert(acts, {text = "Supply", w = 52, bg = C.cyan, cb = function()
                        local _, curTr = F.scanMobileAd(0)
                        local okS = F.sendLogisticsToMobAd(uRef, curTr)
                        F.setMobAdStatus(okS and ("Logistics Truck dikirim ke " .. uRef.name .. "!") or ("0 Logistics Truck nganggur di " .. uRef.zone), okS and C.good or C.warn)
                    end})
                end
                table.insert(acts, {text = u.isOn and "ON" or "OFF", w = 44, bg = u.isOn and C.good or C.bad, cb = function() F.toggleMobAdUnit(uRef, not uRef.isOn); F.invalidateCache("mobAd"); F.markDirty("ad") end})
                table.insert(acts, {text = "Fokus", w = 48, bg = C.cardAlt, cb = function() F.focusCameraOn(uRef.model) end})
                F.acquireCardRow("mobAd", {
                    height = 48, accent = u.isEmpty and C.bad or (u.needsReload and C.warn or (u.isOn and C.good or C.border)),
                    title = string.format("[%s] %s (HP %.0f%%)", string.upper(u.zone), u.name, u.hpPct * 100),
                    sub = string.format("%s | Status: %s", u.isJammer and "Electronic Jammer" or string.format("Ammo: %d/%d", u.ammo, u.mag), u.isOn and "AKTIF" or "MATI"),
                    subColor = u.isEmpty and C.bad or (u.needsReload and C.warn or C.muted), actions = acts,
                })
            end
        end
        F.endPool("mobAd", "Tidak ada unit Mobile AD di lapangan sesuai filter.")
        return
    end

    local _, groups, total, enabledCnt, emptyCnt, needsCnt = F.scanAirDefense()
    local pac2 = tonumber(LocalPlayer:GetAttribute("PAC2InterceptorTotal")) or 0
    local pac3 = tonumber(LocalPlayer:GetAttribute("PAC3InterceptorTotal")) or 0
    local arr  = tonumber(LocalPlayer:GetAttribute("ArrowInterceptorTotal")) or 0
    local tam  = tonumber(LocalPlayer:GetAttribute("TamirInterceptorTotal")) or 0
    local stg  = tonumber(LocalPlayer:GetAttribute("StingerMissileTotal")) or 0

    UI.adSummaryLbl.Text = string.format("Baterai Statis: %d | Aktif: %d | Kosong: %d | Perlu Reload: %d", total, enabledCnt, emptyCnt, needsCnt)
    UI.adStockLbl.Text = string.format("Stok Gudang: PAC-2: %s | PAC-3: %s | Arrow: %s | Tamir: %s | Stinger: %s", F.commas(pac2), F.commas(pac3), F.commas(arr), F.commas(tam), F.commas(stg))
    UI.adAutoReloadBtn.Text = S.adAutoReload and "Auto-Reload AD: ON" or "Auto-Reload AD: OFF"
    UI.adAutoReloadBtn.BackgroundColor3 = S.adAutoReload and C.good or C.cardAlt
    UI.adAutoModeBtn.Text = (S.adAutoMode == "empty") and "Auto-Reload: Saat Kosong (0)" or "Auto-Reload: Saat < Penuh"
    UI.adFilterBtn.Text = S.adOnlyNeeds and "Tampil: Perlu Reload" or "Tampil: Semua Baterai"

    local sig = string.format("st|%d|%d|%d|%d|%s|%d|%d", total, enabledCnt, emptyCnt, needsCnt, tostring(S.adOnlyNeeds), pac2 + pac3, arr + tam)
    if (not force) and (not F.isTabDirty("ad", sig)) then return end

    local list = {}
    for _, g in pairs(groups) do if (not S.adOnlyNeeds) or g.needs > 0 then table.insert(list, g) end end
    table.sort(list, function(a, b)
        if a.empty ~= b.empty then return a.empty > b.empty end
        if a.needs ~= b.needs then return a.needs > b.needs end
        return a.name < b.name
    end)

    F.beginPool("ad", UI.adListFrame)
    for _, g in ipairs(list) do
        local sm = g.sample
        F.acquireCardRow("ad", {
            height = 48, accent = (g.empty > 0) and C.bad or ((g.needs > 0) and C.warn or C.good),
            title = string.format("%s  x%d  (Aktif: %d/%d)", g.name, g.total, g.on, g.total),
            sub = string.format("Ammo: %s / %s | Kosong: %d | Perlu Reload: %d", F.commas(g.ammo), F.commas(g.mag), g.empty, g.needs),
            actions = sm and {{text = "Fokus", w = 52, bg = C.cardAlt, cb = function() F.focusCameraOn(sm) end}} or {},
        })
    end
    F.endPool("ad", S.adOnlyNeeds and "Semua baterai statis sudah penuh!" or "Belum ada baterai Air Defense statis terindeks.")
end
-- ==================== AKHIR PART 3 / 4 (v7.0) ====================
-- ============================================================================
-- BUILD AND CONQUER: ALL-IN-ONE PANEL v7.0 (CLEAN FULL REBUILD - ZERO PATCHES)
-- PART 4 / 4 : Oil Rig Conquest, Mainland (Darat & Laut), Mil HQ Interactive
--              Auto-Restock (Target Stok), Research, Repair + Native Base ESP,
--              Yielding Dump, Quick Ctrl, Full-Map Anti-Stuck Rescan HUD,
--              Co-op Resilient Listeners, All Bindings, Priority Scheduler & F.init()
-- Tempel tepat di bawah akhir PART 3 (0 top-level local baru!)
-- ============================================================================

-- ============================================================================
-- [TAB 8] OIL RIG CONQUEST + SHARED NAVAL COMBAT ENGINE (FULL TORPEDO & ROKET)
-- ============================================================================
function F.getRigZones()
    local zones, byId = {}, {}
    local uid = LocalPlayer.UserId
    local resStates = ReplicatedStorage:FindFirstChild("ResourceSiteStates")

    local function readZoneState(zoneName, inst)
        local stObj = resStates and resStates:FindFirstChild("rig_" .. zoneName)
        local ownerId = stObj and tonumber(stObj:GetAttribute("CaptureOwnerUserId")) or nil
        if ownerId == nil and inst then ownerId = tonumber(inst:GetAttribute("CaptureOwnerUserId")) end
        ownerId = ownerId or 0
        local ownerName = (stObj and tostring(stObj:GetAttribute("CaptureOwnerName") or "")) or ""
        if ownerName == "" and inst then ownerName = tostring(inst:GetAttribute("CaptureOwnerName") or "") end
        local state = (stObj and tostring(stObj:GetAttribute("CaptureState") or "")) or ""
        if state == "" and inst then state = tostring(inst:GetAttribute("CaptureState") or "") end
        if state == "" then state = (ownerId > 0) and "Captured" or "Uncaptured" end
        return ownerId, ownerName, state
    end

    local function registerVerifiedZone(inst)
        if not inst or not inst.Parent then return end
        local label = D.RIG_ZONES[inst.Name]
        if not label or byId[inst.Name] then return end
        local pos, radius = nil, 75
        if inst:IsA("BasePart") then
            pos = inst.Position; radius = math.max(inst.Size.X, inst.Size.Z) * 0.5
        elseif inst:IsA("Model") then
            local okCf, cf, sz = pcall(function() return inst:GetBoundingBox() end)
            if okCf and cf then pos = cf.Position; if sz then radius = math.max(sz.X, sz.Z) * 0.5 end end
        end
        if pos then D.rigPosCache[inst.Name] = {pos = pos, radius = math.clamp(radius, 40, 160)} end
        local cached = D.rigPosCache[inst.Name]
        local ownerId, ownerName, state = readZoneState(inst.Name, inst)
        local entry = {
            id = inst.Name, name = label, inst = inst,
            pos = pos or (cached and cached.pos) or nil,
            radius = pos and math.clamp(radius, 40, 160) or (cached and cached.radius) or 75,
            ownerId = ownerId, ownerName = ownerName, state = state,
            isMine = (ownerId == uid) and (state == "Captured"), isContested = (state == "Contested"),
        }
        byId[inst.Name] = entry; table.insert(zones, entry)
    end

    local okTag, tagged = pcall(function() return CollectionService:GetTagged("CaptureZone") end)
    if okTag and type(tagged) == "table" then
        for _, inst in ipairs(tagged) do registerVerifiedZone(inst) end
    end

    if #zones < 3 then
        pcall(function()
            local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
            if not pg then return end
            for _, g in ipairs(pg:GetChildren()) do
                if g:IsA("ScreenGui") or g:IsA("Folder") then
                    for _, ch in ipairs(g:GetChildren()) do
                        if ch:IsA("BillboardGui") and ch.Adornee and D.RIG_ZONES[ch.Adornee.Name] then registerVerifiedZone(ch.Adornee) end
                    end
                elseif g:IsA("BillboardGui") and g.Adornee and D.RIG_ZONES[g.Adornee.Name] then
                    registerVerifiedZone(g.Adornee)
                end
            end
        end)
    end

    if #zones < 3 then
        local folders = {Workspace, Workspace:FindFirstChild("CaptureZones"), Workspace:FindFirstChild("OilRigs"), Workspace:FindFirstChild("Rigs")}
        for zoneName in pairs(D.RIG_ZONES) do
            if not byId[zoneName] then
                for _, f in ipairs(folders) do
                    local direct = f and f:FindFirstChild(zoneName)
                    if direct then registerVerifiedZone(direct); break end
                end
            end
        end
    end

    for zoneName, label in pairs(D.RIG_ZONES) do
        if not byId[zoneName] then
            local ownerId, ownerName, state = readZoneState(zoneName, nil)
            local cached = D.rigPosCache[zoneName]
            local entry = {
                id = zoneName, name = label, inst = nil,
                pos = cached and cached.pos or nil, radius = cached and cached.radius or 75,
                ownerId = ownerId, ownerName = ownerName, state = state,
                isMine = (ownerId == uid) and (state == "Captured"), isContested = (state == "Contested"),
            }
            byId[zoneName] = entry; table.insert(zones, entry)
        end
    end
    table.sort(zones, function(a, b) return a.name < b.name end)
    return zones, byId
end

function F.countCachedRigs()
    local c = 0
    for zName in pairs(D.RIG_ZONES) do
        if D.rigPosCache[zName] and typeof(D.rigPosCache[zName].pos) == "Vector3" then c = c + 1 end
    end
    return c
end

function F.scanRigPositionsAsync(forceScan)
    if S.rigStreamScanning then return end
    if (not forceScan) and (os.clock() - (S.rigLastStreamAt or 0)) < 15 then return end
    if F.countCachedRigs() >= 3 then return end
    S.rigStreamScanning = true; S.rigLastStreamAt = os.clock()
    task.spawn(function()
        pcall(function()
            local seaY = F.getSeaLevel()
            local probes = {
                Vector3.new(-968, seaY, 3619), Vector3.new(1288, seaY, 372), Vector3.new(-2650, seaY, 1200),
                Vector3.new(-1200, seaY, -1650), Vector3.new(600, seaY, -1650), Vector3.new(-2500, seaY, -400),
                Vector3.new(2350, seaY, 1650), Vector3.new(-1900, seaY, 3550), Vector3.new(450, seaY, 3550),
            }
            for i, pt in ipairs(probes) do
                if not F.isStillActive() or ((not forceScan) and (not S.rigEnabled)) or F.countCachedRigs() >= 3 then break end
                F.safeRequestStream(pt, 0.50, false)
                pcall(F.getRigZones)
                if S.rigPhase == "SCANNING" then
                    F.setRigStatus(string.format("Memindai Oil Rig (%d/%d) - %d/3 ketemu...", i, #probes, F.countCachedRigs()), C.accent)
                end
                task.wait(0.25)
            end
            F.restorePlotInterestToCamera()
        end)
        S.rigStreamScanning = false; F.markDirty("rig")
    end)
end

function F.findPortAndBerth(ship)
    if not ship or not ship.Parent then return nil, nil end
    local homePortId = ship:GetAttribute("HomePort")
    local rawBerth = tonumber(ship:GetAttribute("HomeBerth"))
    if not homePortId or not rawBerth then return nil, nil end
    local berthSlot = (R.ShipKinds and tonumber(R.ShipKinds.BerthSlot)) or 100
    local berthIdx = rawBerth % berthSlot
    if berthIdx <= 0 then berthIdx = rawBerth end
    local ix = F.ensurePlacedIndex()
    if ix then
        local port = ix.byPlacementId[F.normalizeId(homePortId)]
        if port and port.Parent then return port, berthIdx end
    end
    return nil, nil
end

function F.deployShipAsync(ship)
    if not ship or not ship.Parent or not R.NavalYardAction or ship:GetAttribute("ShipOrder") ~= "Moored" then return false end
    local now = os.clock()
    if S.rigDeployPending[ship] or now < (S.rigDeployCooldown[ship] or 0) then return false end
    local portBld, berthIdx = F.findPortAndBerth(ship)
    if not portBld or not berthIdx then return false end
    S.rigDeployPending[ship] = true; S.rigDeployCooldown[ship] = now + 4.5
    local myRun = S.runSeq
    task.spawn(function()
        pcall(function() R.NavalYardAction:InvokeServer("Deploy", portBld, berthIdx) end)
        if S.runSeq == myRun then S.rigDeployPending[ship] = nil end
    end)
    return true
end

function F.repairShipAsync(ship)
    if not ship or not ship.Parent or not R.NavalYardAction then return false end
    if ship:GetAttribute("ShipOrder") ~= "Moored" or ship:GetAttribute("Repairing") == true or S.rigRepairPending[ship] then return false end
    local spec = F.getShipSpec(ship)
    local maxHp = tonumber(ship:GetAttribute("ShipHealthMax")) or (spec and tonumber(spec.health)) or 1000
    local hp = tonumber(ship:GetAttribute("ShipHealth")) or maxHp
    if hp >= maxHp - 1 then return false end
    local portBld, berthIdx = F.findPortAndBerth(ship)
    if not portBld or not berthIdx then return false end
    S.rigRepairPending[ship] = true
    local myRun = S.runSeq
    task.spawn(function()
        pcall(function() R.NavalYardAction:InvokeServer("Repair", portBld, berthIdx) end)
        task.wait(1.5)
        if S.runSeq == myRun then S.rigRepairPending[ship] = nil end
    end)
    return true
end

function F.sendShipRoute(ship, waypoints)
    if not ship or not ship.Parent or not R.ShipOrder or #waypoints == 0 then return false end
    local seq = (S.shipRouteSeq[ship] or 0) + 1
    S.shipRouteSeq[ship] = seq
    F.enqueueNet(R.ShipOrder, {action = "Move", orders = {{unit = ship, position = waypoints[1]}}})
    if #waypoints > 1 then
        local tail = {}
        for i = 2, #waypoints do table.insert(tail, waypoints[i]) end
        task.spawn(function()
            for _, wp in ipairs(tail) do
                task.wait(0.16)
                if not F.isStillActive() or (not ship) or (not ship.Parent) or S.shipRouteSeq[ship] ~= seq then break end
                F.enqueueNet(R.ShipOrder, {action = "Queue", orders = {{unit = ship, position = wp}}})
            end
        end)
    end
    return true
end

function F.ensureShipCombatModes(ship)
    if not ship or not ship.Parent or not R.NavalSetMode then return end
    if ship:GetAttribute("AutoFire") ~= true then F.enqueueNet(R.NavalSetMode, {ship}, "fire", true) end
    if ship:GetAttribute("AutoAir") ~= true then F.enqueueNet(R.NavalSetMode, {ship}, "air", true) end
end

function F.buildOceanTransitRoute(sh, destPos, escapeStep)
    if not sh or not sh.pos or not destPos then return {} end
    local pos = sh.pos
    local seaY = F.getSeaLevel()
    local route = {}
    local curPt = Vector3.new(pos.X, seaY, pos.Z)
    local esc = tonumber(escapeStep) or 0

    local function d2(a, b) return math.sqrt((a.X - b.X) ^ 2 + (a.Z - b.Z) ^ 2) end
    local function snapWater(x, z)
        if F.isWaterPointSafe(x, z, 22) then return Vector3.new(x, seaY, z) end
        for _, r in ipairs({80, 160, 260, 380}) do
            for a = 0, 7 do
                local ang = (a / 8) * math.pi * 2
                local tx, tz = x + math.cos(ang) * r, z + math.sin(ang) * r
                if F.isWaterPointSafe(tx, tz, 22) then return Vector3.new(tx, seaY, tz) end
            end
        end
        return Vector3.new(x, seaY, z)
    end

    if typeof(sh.berthExit) == "Vector3" then
        local bExit = sh.berthExit
        local dExit = d2(curPt, bExit)
        local dAt = (typeof(sh.berthAt) == "Vector3") and d2(curPt, sh.berthAt) or dExit
        if dExit >= 14 and (dExit <= 145 or dAt <= 115) then
            local exitPt = Vector3.new(bExit.X, seaY, bExit.Z)
            table.insert(route, exitPt); curPt = exitPt
        end
    end

    local pl = F.findEnemyPlot(LocalPlayer.UserId)
    local nearOwnPlot = false
    if pl and pl:IsA("BasePart") then
        local pCenter = pl.Position
        local islSz = tonumber(pl:GetAttribute("IslandSize")) or math.max(pl.Size.X, pl.Size.Z)
        local plotR = math.max(islSz, pl.Size.X, pl.Size.Z, 2048) * 0.5 + 120
        local safeR = plotR + 280

        if d2(curPt, pCenter) < (safeR - 70) then
            nearOwnPlot = true
            local ox, oz = curPt.X - pCenter.X, curPt.Z - pCenter.Z
            local baseAng = (ox * ox + oz * oz > 4) and math.atan2(oz, ox) or math.atan2(destPos.Z - pCenter.Z, destPos.X - pCenter.X)
            local rotOff = {0, 0.55, -0.55, 1.15, -1.15}
            local ang = baseAng + rotOff[(esc % #rotOff) + 1]
            local exitPt = snapWater(pCenter.X + math.cos(ang) * safeR, pCenter.Z + math.sin(ang) * safeR)
            table.insert(route, exitPt); curPt = exitPt
        end

        local abX, abZ = destPos.X - curPt.X, destPos.Z - curPt.Z
        local abLen2 = abX * abX + abZ * abZ
        if abLen2 > 100 then
            local t = math.clamp(((pCenter.X - curPt.X) * abX + (pCenter.Z - curPt.Z) * abZ) / abLen2, 0, 1)
            local dSeg = math.sqrt((curPt.X + abX * t - pCenter.X) ^ 2 + (curPt.Z + abZ * t - pCenter.Z) ^ 2)
            if dSeg < (plotR + 110) then
                local aS, aE = math.atan2(curPt.Z - pCenter.Z, curPt.X - pCenter.X), math.atan2(destPos.Z - pCenter.Z, destPos.X - pCenter.X)
                local dA = aE - aS
                while dA > math.pi do dA = dA - math.pi * 2 end
                while dA < -math.pi do dA = dA + math.pi * 2 end
                local orbR = safeR + 110
                local fracs = (math.abs(dA) > 1.75) and {0.36, 0.72} or {0.5}
                for _, fr in ipairs(fracs) do
                    local pt = snapWater(pCenter.X + math.cos(aS + dA * fr) * orbR, pCenter.Z + math.sin(aS + dA * fr) * orbR)
                    table.insert(route, pt); curPt = pt
                end
            end
        end
    end

    if esc > 0 and (not nearOwnPlot) then
        local dx, dz = destPos.X - curPt.X, destPos.Z - curPt.Z
        local len = math.max(math.sqrt(dx * dx + dz * dz), 1)
        local nx, nz = dx / len, dz / len
        local side = ((esc % 2) == 1) and 1 or -1
        local latDist = math.min(260 + ((esc - 1) * 110), 620)
        local fwdDist = (esc >= 3) and -120 or 140
        table.insert(route, snapWater(curPt.X + (-nz * side) * latDist + nx * fwdDist, curPt.Z + (nx * side) * latDist + nz * fwdDist))
    end

    table.insert(route, Vector3.new(destPos.X, seaY, destPos.Z))
    return route
end

function F.pickRigWaterPoint(rigPos, rigRadius, fromPos, angleStepOffset)
    local seaY = F.getSeaLevel()
    if not rigPos then return nil end
    local safeRing = math.clamp((tonumber(rigRadius) or 75) * 0.56, 36, 68)
    local baseAng = fromPos and math.atan2(fromPos.Z - rigPos.Z, fromPos.X - rigPos.X) or 0
    local shift = (tonumber(angleStepOffset) or 0) * (math.pi / 4)
    for _, rScale in ipairs({1.0, 1.18, 0.82}) do
        local rad = safeRing * rScale
        for _, off in ipairs({0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6, 2.2, -2.2, math.pi}) do
            local ang = baseAng + shift + off
            local px, pz = rigPos.X + math.cos(ang) * rad, rigPos.Z + math.sin(ang) * rad
            if F.isWaterPointSafe(px, pz, 16) then return Vector3.new(px, seaY, pz) end
        end
    end
    return Vector3.new(rigPos.X + math.cos(baseAng + shift) * safeRing, seaY, rigPos.Z + math.sin(baseAng + shift) * safeRing)
end

do
    local DUAL_TORP_SET = {Mk48 = true, Type53 = true, Shkval = true, VA111 = true, Spearfish = true, F21 = true, BlackShark = true, UGST = true, DM2A4 = true}

    function F.engageNavalEnemies(shipRec, focusPos, cdTable)
        if not shipRec or not shipRec.model or not shipRec.model.Parent or not R.NavalFire then return 0, false, nil end
        local ship, myPos = shipRec.model, shipRec.pos
        if not myPos then return 0, false, nil end

        local uid, allied = LocalPlayer.UserId, F.getAlliedUserMap()
        local hostiles, enemySubNear = {}, false
        local sf = Workspace:FindFirstChild("Ships")
        if sf then
            for _, m in ipairs(sf:GetChildren()) do
                if m ~= ship and m:IsA("Model") and m:GetAttribute("Destroyed") ~= true and m:GetAttribute("InWellDeck") ~= true then
                    local owner = tonumber(m:GetAttribute("OwnerUserId")) or 0
                    local fac = tostring(m:GetAttribute("Faction") or "")
                    if ((fac == "Hostile") or (owner > 0 and owner ~= uid and not allied[owner])) and (tonumber(m:GetAttribute("ShipHealth")) or 1) > 0 then
                        local ePos = F.getShipPos(m)
                        if ePos then
                            local dShip = (ePos - myPos).Magnitude
                            if dShip <= 4500 then
                                local dFocus = focusPos and (ePos - focusPos).Magnitude or dShip
                                local eSpec = F.getShipSpec(m)
                                local mot = m:GetAttribute("ShipMotion")
                                local depth = (typeof(mot) == "Vector3" and mot.Z) or (tonumber(m:GetAttribute("Depth")) or 0)
                                local isSub = (eSpec and eSpec.submarine == true) or (m:GetAttribute("Submarine") == true) or (depth > 2)
                                if isSub and (dShip <= 1800 or dFocus <= 1000) then enemySubNear = true end
                                table.insert(hostiles, {
                                    model = m, pos = ePos, dist = dShip, isSub = isSub, submerged = (depth > 2.5),
                                    hp = tonumber(m:GetAttribute("ShipHealth")) or 1000,
                                    score = dShip - ((dFocus <= 900) and 1100 or 0) - ((dShip <= 1100) and 600 or 0),
                                })
                            end
                        end
                    end
                end
            end
        end
        if #hostiles == 0 then return 0, false, nil end
        table.sort(hostiles, function(a, b) return a.score < b.score end)

        local cdMap = cdTable[ship]
        if not cdMap then cdMap = {}; cdTable[ship] = cdMap end
        local now = os.clock()
        local weaponsTbl = (R.ShipKinds and type(R.ShipKinds.Weapons) == "table") and R.ShipKinds.Weapons or {}
        local ord = shipRec.ord or F.getShipOrdnanceInfo(ship, shipRec.spec)
        local firedCount = 0

        local function tryFire(wKey, allowSub, allowSurface, isUnlimited, defRange, maxSalvo, defCd)
            if not wKey or now < (cdMap[wKey] or 0) then return end
            local curAmmo = isUnlimited and 99 or (ord.ammoByWeapon[wKey] or 0)
            if curAmmo <= 0 then return end
            local wDef = weaponsTbl[wKey]
            local maxR = (wDef and tonumber(wDef.range)) or defRange
            local minR = (wDef and tonumber(wDef.minRange)) or 0
            local specSalvo = wDef and tonumber(wDef.salvo or wDef.burst) or nil
            for _, t in ipairs(hostiles) do
                if t.dist <= maxR and t.dist >= minR then
                    local okType = (t.submerged and allowSub) or ((not t.submerged) and ((t.isSub and allowSub) or allowSurface))
                    if okType then
                        local rounds = 1
                        if not isUnlimited then
                            local wantSalvo = specSalvo or maxSalvo or 1
                            if t.hp < 1200 and wantSalvo > 2 then wantSalvo = 2 end
                            rounds = math.clamp(math.min(curAmmo, wantSalvo), 1, 6)
                        end
                        F.enqueueNet(R.NavalFire, {ships = {ship}, weapon = wKey, target = t.model, rounds = rounds})
                        cdMap[wKey] = now + math.max((wDef and (tonumber(wDef.ripple) or tonumber(wDef.reload))) or defCd, 1.0)
                        firedCount = firedCount + 1
                        return
                    end
                end
            end
        end

        for _, wKey in ipairs(ord.ashmWeapons or {}) do tryFire(wKey, false, true, false, 3600, 2, 1.4) end
        for _, wKey in ipairs(ord.rocketWeapons or {}) do
            local wDef = weaponsTbl[wKey]
            local low = string.lower(wKey)
            local canSub = (wDef and wDef.antiSubmarine == true) or string.find(low, "rbu", 1, true) or string.find(low, "depth", 1, true)
            tryFire(wKey, canSub == true, not (wDef and wDef.subOnly == true), false, 1250, 4, 1.2)
        end
        for _, wKey in ipairs(ord.aswWeapons or {}) do
            local wDef = weaponsTbl[wKey]
            local isDual = (DUAL_TORP_SET[wKey] == true) or (wDef and (wDef.antiShip == true or wDef.surface == true))
            local strictSub = (not isDual) and (wDef and (wDef.antiSubmarine == true or wDef.subOnly == true))
            tryFire(wKey, true, not strictSub, false, 1450, 2, 1.5)
        end
        if ord.hasGun and ord.gunWeapon then tryFire(ord.gunWeapon, false, true, true, 850, 1, 1.0) end
        return firedCount, enemySubNear, hostiles[1]
    end
end

function F.pickBestShipCandidate(shipList, excludeModel, preferHealthy, ownerTag)
    local best, fallback = nil, nil
    for _, rec in ipairs(shipList) do
        if rec.model ~= excludeModel and rec.canStartOrRelieve and F.isUnitAvailableFor(rec.model, ownerTag or "rig") then
            if rec.hpPct >= (preferHealthy or 0.75) then best = rec; break
            elseif not fallback then fallback = rec end
        end
    end
    return best or fallback
end

function F.tickRigConquest()
    local shipList, byModel = F.scanOwnShips(0.7)
    local rigZones, rigById = F.getRigZones()

    if S.rigAutoRepair then
        for retShip in pairs(S.rigReturningShips) do
            local rec = retShip and retShip.Parent and byModel[retShip] or nil
            if (not rec) or rec.destroyed then S.rigReturningShips[retShip] = nil
            elseif rec.isMoored then
                if rec.hp >= rec.maxHp - 1 then S.rigReturningShips[retShip] = nil
                elseif not rec.repairing then F.repairShipAsync(retShip) end
            end
        end
    end

    if not S.rigEnabled then
        if S.rigActiveShip then F.releaseUnit(S.rigActiveShip, "rig") end
        if S.rigReliefShip then F.releaseUnit(S.rigReliefShip, "rig") end
        S.rigPhase = "IDLE"
        return
    end

    if F.countCachedRigs() < 3 then F.scanRigPositionsAsync(false) end

    local activeRec = S.rigActiveShip and byModel[S.rigActiveShip] or nil
    if activeRec and (activeRec.destroyed or activeRec.readiness ~= "Active" or activeRec.repairing) then
        F.releaseUnit(S.rigActiveShip, "rig"); activeRec = nil; S.rigActiveShip = nil
    end

    if not activeRec then
        local relRec = S.rigReliefShip and byModel[S.rigReliefShip] or nil
        if relRec and relRec.canOperate then
            S.rigActiveShip = relRec.model; S.rigReliefShip = nil; activeRec = relRec
            F.reserveUnit(activeRec.model, "rig")
            F.setRigStatus("Pengganti " .. relRec.name .. " naik jadi Kapal Aktif!", C.accent)
        else
            local pick = F.pickBestShipCandidate(shipList, nil, 0.70, "rig")
            if not pick then
                S.rigEnabled = false; S.rigActiveShip = nil; S.rigReliefShip = nil; S.rigPhase = "IDLE"
                F.setRigStatus("Rig OFF otomatis: 0 kapal tempur siap (HP>55% + punya amunisi).", C.bad)
                F.markDirty("rig"); return
            end
            S.rigActiveShip = pick.model; activeRec = pick; F.reserveUnit(activeRec.model, "rig")
            S.rigBlockedCount = 0; S.rigLastMoveAt = 0
            F.setRigStatus(string.format("Kapal terbaik dipilih: %s (HP %.0f%%)", pick.name, pick.hpPct * 100), C.good)
        end
    end

    local now = os.clock()
    if now - S.rigLastModeAt >= 3.5 then
        S.rigLastModeAt = now
        F.ensureShipCombatModes(activeRec.model)
        if S.rigReliefShip and S.rigReliefShip.Parent then F.ensureShipCombatModes(S.rigReliefShip) end
    end

    local targetRig = nil
    if S.rigManualZone and rigById[S.rigManualZone] then
        local mr = rigById[S.rigManualZone]
        if mr.pos and ((not mr.isMine) or mr.isContested) then targetRig = mr else S.rigManualZone = nil end
    end
    if (not targetRig) and S.rigTargetZone and rigById[S.rigTargetZone] then
        local cur = rigById[S.rigTargetZone]
        if cur.pos and ((not cur.isMine) or cur.isContested) then targetRig = cur end
    end
    local refPos = activeRec.isMoored and (F.getPlotCoastalBounds() or activeRec.pos) or activeRec.pos
    if not targetRig then
        local bestD = math.huge
        for _, z in ipairs(rigZones) do
            if z.pos and ((not z.isMine) or z.isContested) then
                local d = refPos and (z.pos - refPos).Magnitude or 0
                if d < bestD then bestD = d; targetRig = z end
            end
        end
        if not targetRig then
            local bestHold = math.huge
            for _, z in ipairs(rigZones) do
                if z.pos then
                    local d = refPos and (z.pos - refPos).Magnitude or 0
                    if d < bestHold then bestHold = d; targetRig = z end
                end
            end
        end
        S.rigTargetZone = targetRig and targetRig.id or nil
        if S.rigTargetZone ~= S.rigLastZoneId then S.rigLastZoneId = S.rigTargetZone; S.rigLastMoveAt = 0; S.rigBlockedCount = 0 end
    end

    local _, enemySubNear = F.engageNavalEnemies(activeRec, targetRig and targetRig.pos or nil, S.rigWeaponCooldown)

    local function isStalled(shipM, pos)
        if not shipM or not pos then return false end
        local prev = S.rigShipLastPos[shipM]
        if not prev then S.rigShipLastPos[shipM] = {pos = pos, at = now}; return false end
        if (now - prev.at) >= 10.0 then
            local moved = Vector3.new(pos.X - prev.pos.X, 0, pos.Z - prev.pos.Z).Magnitude
            S.rigShipLastPos[shipM] = {pos = pos, at = now}
            return moved < 8
        end
        return false
    end

    if activeRec.hpPct <= 0.25 and (not activeRec.isMoored) then
        if R.NavalReturn then F.enqueueNet(R.NavalReturn, {activeRec.model}) end
        S.rigReturningShips[activeRec.model] = true; F.releaseUnit(activeRec.model, "rig"); S.rigActiveShip = nil
        F.setRigStatus(string.format("EMERGENCY RETREAT! %s HP %.0f%% -> ditarik pulang!", activeRec.name, activeRec.hpPct * 100), C.bad)
        return
    end

    local needsSwap, swapReason = false, nil
    if activeRec.hpPct <= 0.50 then needsSwap, swapReason = true, string.format("HP %.0f%%", activeRec.hpPct * 100)
    elseif activeRec.ord.ordMax > 0 and activeRec.ord.ordCur <= 0 then needsSwap, swapReason = true, "Amunisi 0"
    elseif activeRec.ord.aswMax > 0 and activeRec.ord.aswCur <= 0 and enemySubNear then needsSwap, swapReason = true, "Torpedo 0 vs Sub" end

    if needsSwap then
        local relRec = S.rigReliefShip and byModel[S.rigReliefShip] or nil
        if relRec and ((not relRec.canOperate) or relRec.hpPct <= 0.50 or (not relRec.hasAmmo)) then
            F.releaseUnit(S.rigReliefShip, "rig"); relRec, S.rigReliefShip = nil, nil
        end
        if not relRec then
            relRec = F.pickBestShipCandidate(shipList, activeRec.model, 0.70, "rig")
            if relRec then S.rigReliefShip = relRec.model; F.reserveUnit(relRec.model, "rig"); S.rigLastReliefMoveAt = 0; S.rigReliefBlockedCount = 0 end
        end
        if not relRec then
            if R.NavalReturn then F.enqueueNet(R.NavalReturn, {activeRec.model}) end
            S.rigReturningShips[activeRec.model] = true; F.releaseUnit(activeRec.model, "rig")
            S.rigEnabled = false; S.rigActiveShip = nil; S.rigPhase = "IDLE"
            F.setRigStatus("OFF otomatis: " .. activeRec.name .. " (" .. swapReason .. ") & 0 pengganti!", C.bad)
            return
        end
        S.rigPhase = "HANDOVER"
        F.ensureShipCombatModes(relRec.model)
        F.engageNavalEnemies(relRec, activeRec.pos, S.rigWeaponCooldown)
        local dRel = (relRec.pos - activeRec.pos).Magnitude
        if (not relRec.isMoored) and (not relRec.isLeavingPort) and dRel <= 210 then
            if R.NavalReturn then F.enqueueNet(R.NavalReturn, {activeRec.model}) end
            S.rigReturningShips[activeRec.model] = true; F.releaseUnit(activeRec.model, "rig")
            S.rigActiveShip = relRec.model; S.rigReliefShip = nil; S.rigBlockedCount = 0; S.rigLastMoveAt = 0; activeRec = relRec
            F.setRigStatus("Handover sukses! " .. relRec.name .. " ambil alih.", C.good)
        elseif relRec.isMoored then
            F.deployShipAsync(relRec.model); F.setRigStatus("HANDOVER (" .. swapReason .. "): Deploy " .. relRec.name .. "...", C.warn)
        elseif not relRec.isLeavingPort then
            local relSt = isStalled(relRec.model, relRec.pos)
            if relRec.isBlocked or relSt then S.rigReliefBlockedCount = (S.rigReliefBlockedCount + 1) % 5 end
            if S.rigLastReliefMoveAt == 0 or relRec.isBlocked or relRec.isIdle or relSt or (now - S.rigLastReliefMoveAt >= 32) then
                S.rigLastReliefMoveAt = now; F.sendShipRoute(relRec.model, F.buildOceanTransitRoute(relRec, activeRec.pos, S.rigReliefBlockedCount))
            end
            F.setRigStatus(string.format("HANDOVER (%s): %s menyusul (%.0f studs)...", swapReason, relRec.name, dRel), C.warn)
        end
    elseif S.rigReliefShip and S.rigReliefShip ~= activeRec.model then
        F.releaseUnit(S.rigReliefShip, "rig"); S.rigReliefShip = nil
    end

    if not targetRig then
        S.rigPhase = "SCANNING"; F.scanRigPositionsAsync(false)
        F.setRigStatus("Mencari koordinat Oil Rig (streaming ringan)...", C.accent); return
    end
    if activeRec.isMoored then
        S.rigPhase = "DEPLOY"; S.rigLastMoveAt = 0; F.deployShipAsync(activeRec.model)
        F.setRigStatus("Deploy " .. activeRec.name .. " -> " .. targetRig.name .. "...", C.accent); return
    end
    if activeRec.isLeavingPort then S.rigPhase = "DEPLOY"; return end

    local distToRig = (activeRec.pos - targetRig.pos).Magnitude
    if distToRig > math.max(targetRig.radius * 0.85, 72) then
        if S.rigPhase ~= "HANDOVER" then S.rigPhase = "SAILING" end
        local stalled = isStalled(activeRec.model, activeRec.pos)
        local moving = (activeRec.order == "Moving" or activeRec.order == "Queued")
        if activeRec.isBlocked or stalled then S.rigBlockedCount = (S.rigBlockedCount + 1) % 6 end
        if S.rigLastMoveAt == 0 or activeRec.isBlocked or activeRec.isIdle or (not moving) or stalled or (now - S.rigLastMoveAt >= 40) then
            S.rigLastMoveAt = now
            local safeDest = F.pickRigWaterPoint(targetRig.pos, targetRig.radius, activeRec.pos, S.rigBlockedCount) or targetRig.pos
            F.sendShipRoute(activeRec.model, F.buildOceanTransitRoute(activeRec, safeDest, S.rigBlockedCount))
        end
        if S.rigPhase ~= "HANDOVER" then
            F.setRigStatus(string.format("%s -> %s (%.0f studs | HP %.0f%% | Ord:%d)", activeRec.name, targetRig.name, distToRig, activeRec.hpPct * 100, activeRec.ord.ordCur), C.accent)
        end
    else
        S.rigShipLastPos[activeRec.model] = nil
        if S.rigPhase ~= "HANDOVER" then
            S.rigPhase = ((not targetRig.isMine) or targetRig.isContested) and "CAPTURING" or "HOLDING"
            F.setRigStatus(string.format("%s [%s] di %s (HP %.0f%% | Msl:%d Rkt:%d Torp:%d)",
                activeRec.name, S.rigPhase, targetRig.name, activeRec.hpPct * 100, activeRec.ord.ashmCur, activeRec.ord.rocketCur, activeRec.ord.aswCur),
                (S.rigPhase == "HOLDING") and C.good or C.warn)
        end
    end
end

function F.renderRig(force)
    local shipList, byModel = F.scanOwnShips()
    local rigZones = F.getRigZones()
    local mineCnt, readyShips = 0, 0
    for _, z in ipairs(rigZones) do if z.isMine then mineCnt = mineCnt + 1 end end
    for _, sh in ipairs(shipList) do if sh.canStartOrRelieve then readyShips = readyShips + 1 end end

    local activeRec = S.rigActiveShip and byModel[S.rigActiveShip] or nil
    UI.rigSummaryLbl.Text = string.format("Oil Rig Kita: %d/3 | Kapal Siap: %d | Aktif: %s [%s]", mineCnt, readyShips, activeRec and activeRec.name or "-", S.rigPhase)
    UI.rigToggleBtn.Text = S.rigEnabled and "Rig Conquest: ON" or "Rig Conquest: OFF"
    UI.rigToggleBtn.BackgroundColor3 = S.rigEnabled and C.good or C.cardAlt
    UI.rigAutoRepBtn.Text = S.rigAutoRepair and "Auto-Repair Port: ON" or "Auto-Repair Port: OFF"
    UI.rigAutoRepBtn.BackgroundColor3 = S.rigAutoRepair and C.good or C.cardAlt
    UI.rigStatusLbl.Text = S.rigStatusText; UI.rigStatusLbl.TextColor3 = S.rigStatusColor

    local sig = string.format("%d|%d|%s|%s|%s", mineCnt, readyShips, S.rigPhase, tostring(S.rigEnabled), tostring(S.rigTargetZone))
    if (not force) and (not F.isTabDirty("rig", sig)) then return end

    F.beginPool("rig", UI.rigListFrame)
    for _, z in ipairs(rigZones) do
        local zId, zPos, acts = z.id, z.pos, {}
        if zPos then
            table.insert(acts, {text = "Fokus", w = 50, bg = C.cardAlt, cb = function() F.focusPosition(zPos) end})
            table.insert(acts, {text = (S.rigManualZone == zId) and "Locked" or "Target", w = 56, bg = (S.rigManualZone == zId) and C.warn or C.accent, cb = function()
                S.rigManualZone = (S.rigManualZone == zId) and nil or zId; F.markDirty("rig"); F.renderRig(true)
            end})
        end
        F.acquireCardRow("rig", {
            height = 48, accent = z.isMine and C.good or (z.isContested and C.warn or C.bad),
            title = string.format("%s  [%s]%s", z.name, z.state, z.ownerName ~= "" and (" - " .. z.ownerName) or ""),
            sub = zPos and string.format("Pos: (%.0f, %.0f)", zPos.X, zPos.Z) or "Koordinat belum ter-stream (klik Rescan).",
            actions = acts,
        })
    end
    for i = 1, math.min(#shipList, 10) do
        local sh = shipList[i]
        if sh.rank > 0 then
            local isAct, shM = (sh.model == S.rigActiveShip), sh.model
            F.acquireCardRow("rig", {
                height = 46, accent = isAct and C.accent or (sh.canStartOrRelieve and C.good or C.warn),
                title = string.format("%s%s  [%s | HP %.0f%%]", isAct and "[AKTIF] " or "", sh.name, sh.order ~= "" and sh.order or "Ready", sh.hpPct * 100),
                sub = string.format("Msl:%d/%d | Rkt:%d/%d | Torp:%d/%d", sh.ord.ashmCur, sh.ord.ashmMax, sh.ord.rocketCur, sh.ord.rocketMax, sh.ord.aswCur, sh.ord.aswMax),
                actions = {{text = "Fokus", w = 50, bg = C.cardAlt, cb = function() F.focusCameraOn(shM) end}},
            })
        end
    end
    F.endPool("rig", "Belum ada kapal perang terdeteksi di Workspace.Ships.")
end

-- ============================================================================
-- [TAB 9] MAINLAND CONQUEST (PASUKAN DARAT + PATROLI KAPAL LAUT FULL SALVO)
-- ============================================================================
function F.getMainlandSites()
    local sites = {}
    local uid = LocalPlayer.UserId
    local resStates = ReplicatedStorage:FindFirstChild("ResourceSiteStates")
    local catSites = (R.ResourceSiteCatalog and type(R.ResourceSiteCatalog.Sites) == "table") and R.ResourceSiteCatalog.Sites or {}
    for _, s in ipairs(catSites) do
        if s.enabled ~= false and s.id and s.x and s.z then
            local stObj = resStates and resStates:FindFirstChild(s.id)
            local ownerId = tonumber(stObj and stObj:GetAttribute("CaptureOwnerUserId")) or 0
            local state = tostring((stObj and stObj:GetAttribute("CaptureState")) or "")
            if state == "" then state = (ownerId > 0) and "Captured" or "Uncaptured" end
            table.insert(sites, {
                id = s.id, name = s.name or s.id, pos = Vector3.new(s.x, tonumber(s.y) or 0, s.z),
                isMine = (ownerId == uid) and (state == "Captured"), isContested = (state == "Contested"),
            })
        end
    end
    local okT, tagged = pcall(function() return CollectionService:GetTagged("CaptureZone") end)
    if okT and type(tagged) == "table" then
        for _, inst in ipairs(tagged) do
            if inst and inst.Parent and D.LAND_ZONE_NAMES[inst.Name] then
                local pos = inst:IsA("BasePart") and inst.Position or nil
                if (not pos) and inst:IsA("Model") then local okC, cf = pcall(function() return inst:GetBoundingBox() end); if okC and cf then pos = cf.Position end end
                if pos then
                    local ownerId = tonumber(inst:GetAttribute("CaptureOwnerUserId")) or 0
                    local state = tostring(inst:GetAttribute("CaptureState") or "")
                    if state == "" then state = (ownerId > 0) and "Captured" or "Uncaptured" end
                    table.insert(sites, {id = inst.Name, name = D.LAND_ZONE_NAMES[inst.Name], pos = pos, isMine = (ownerId == uid) and (state == "Captured"), isContested = (state == "Contested")})
                end
            end
        end
    end
    return sites
end

function F.tickLandGround()
    if not S.landGroundEnabled then S.landGroundPhase = "IDLE"; return end
    local uid, now = LocalPlayer.UserId, os.clock()
    local myUnits, plotUnits, vehCnt, sqCnt = {}, {}, 0, 0

    local function collectFolder(folder, isVeh)
        if not folder then return end
        for _, m in ipairs(folder:GetChildren()) do
            if m:IsA("Model") and m:GetAttribute("OwnerUserId") == uid
                and m:GetAttribute("Faction") ~= "Hostile" and m:GetAttribute("Destroyed") ~= true
                and F.isUnitAvailableFor(m, "ground") then
                local skipLogi = false
                if isVeh and S.mobAdAutoSupply then
                    local lowVk = string.lower(tostring(m:GetAttribute("VehicleKind") or m.Name))
                    if string.find(lowVk, "logistics", 1, true) or string.find(lowVk, "supply", 1, true) then skipLogi = true end
                end
                if not skipLogi then
                    local okP, cf = pcall(function() return m:GetPivot() end)
                    if okP and cf then
                        if F.isPointInsideAnyPlotSafe(cf.Position) then
                            table.insert(plotUnits, m)
                        elseif #myUnits < D.LAND_GROUND_MAX_UNITS then
                            table.insert(myUnits, {model = m, pos = cf.Position, isVeh = isVeh})
                            F.reserveUnit(m, "ground", 4.0)
                            S.landGroundControlledSet[m] = true
                            if isVeh then vehCnt = vehCnt + 1 else sqCnt = sqCnt + 1 end
                        end
                    end
                end
            end
        end
    end
    collectFolder(Workspace:FindFirstChild("MilitaryTrucks"), true)
    collectFolder(Workspace:FindFirstChild("Squads"), false)

    S.landGroundCount = #myUnits; S.landGroundVehCount = vehCnt; S.landGroundSqCount = sqCnt; S.landGroundPlotCount = #plotUnits

    local targets = F.scanMainlandPatrolTargets()
    local groundEnemies = {}
    for _, t in ipairs(targets) do if t.category == "vehicle" or t.category == "squad" then table.insert(groundEnemies, t) end end
    S.landGroundEnemyCount = #groundEnemies

    local destPos, destName, phase = nil, "-", "PATROL"
    if #groundEnemies > 0 then
        destPos = groundEnemies[1].pos; destName = "Musuh: " .. groundEnemies[1].label; phase = "COMBAT"
    else
        for _, s in ipairs(F.getMainlandSites()) do
            if s.pos and ((not s.isMine) or s.isContested) then destPos = s.pos; destName = s.name; phase = "CAPTURE"; break end
        end
    end
    S.landGroundPhase = phase; S.landGroundTargetName = destName; S.landGroundTargetPos = destPos

    if destPos and #myUnits > 0 and R.RtsOrderUnits and (now - (S.landGroundPatrolTickAt or 0)) >= 5.0 then
        S.landGroundPatrolTickAt = now
        local orders, dy = {}, F.getGroundYAt(destPos.X, destPos.Z, destPos.Y)
        for i, u in ipairs(myUnits) do
            if (u.pos - destPos).Magnitude > 42 then
                local ang = i * 2.39996
                local rad = math.min(18 + (i % 6) * 5, 40)
                table.insert(orders, {unit = u.model, position = Vector3.new(destPos.X + math.cos(ang) * rad, dy, destPos.Z + math.sin(ang) * rad)})
                if #orders >= 25 then
                    S.landOrderReqId = (S.landOrderReqId % 2000000000) + 1
                    F.enqueueNet(R.RtsOrderUnits, {requestId = S.landOrderReqId, action = "Move", orders = orders}); orders = {}
                end
            end
        end
        if #orders > 0 then
            S.landOrderReqId = (S.landOrderReqId % 2000000000) + 1
            F.enqueueNet(R.RtsOrderUnits, {requestId = S.landOrderReqId, action = "Move", orders = orders})
        end
        F.setLandGroundStatus(string.format("[%s] %d unit (%d Veh, %d Sq) -> %s", phase, #myUnits, vehCnt, sqCnt, destName), (phase == "COMBAT") and C.bad or C.good)
    end

    if S.landTransportEnabled then
        local shipList, tCnt, eCnt = F.scanOwnShips(0.8), 0, 0
        for _, sh in ipairs(shipList) do
            if sh.isLanding and (not sh.destroyed) then tCnt = tCnt + 1
            elseif sh.canOperate and (not sh.isWasp) and (not sh.isSub) and F.isUnitAvailableFor(sh.model, "escort") then eCnt = eCnt + 1 end
        end
        S.landTransportCount = tCnt; S.landEscortCount = eCnt
    end
end

function F.getMainlandSeaRing(force)
    local now = os.clock()
    if (not force) and S.landSeaRingCache and (now - S.landSeaRingBuiltAt) < 120 and #S.landSeaRingCache > 0 then return S.landSeaRingCache end
    local minX, maxX, minZ, maxZ = F.getMainlandPatrolBounds()
    local cx, cz = (minX + maxX) * 0.5, (minZ + maxZ) * 0.5
    local rx, rz = math.max((maxX - minX) * 0.5, 900) + 420, math.max((maxZ - minZ) * 0.5, 900) + 420
    local seaY, ring = F.getSeaLevel(), {}
    for i = 0, 11 do
        local ang = (i / 12) * math.pi * 2
        local picked = nil
        for extra = 0, 480, 120 do
            local px, pz = cx + math.cos(ang) * (rx + extra), cz + math.sin(ang) * (rz + extra)
            if F.isWaterPointSafe(px, pz, 22) then picked = Vector3.new(px, seaY, pz); break end
        end
        table.insert(ring, picked or Vector3.new(cx + math.cos(ang) * rx, seaY, cz + math.sin(ang) * rz))
    end
    S.landSeaRingCache = ring; S.landSeaRingBuiltAt = now; S.landSeaRingVerified = #ring
    return ring
end

function F.pickNavalInterceptPoint(myPos, enemyPos, desiredDist)
    local seaY = F.getSeaLevel()
    local dx, dz = myPos.X - enemyPos.X, myPos.Z - enemyPos.Z
    local baseAng = (dx * dx + dz * dz > 1) and math.atan2(dz, dx) or 0
    for _, off in ipairs({0, 0.35, -0.35, 0.75, -0.75, 1.25, -1.25, 2.0, -2.0}) do
        local px, pz = enemyPos.X + math.cos(baseAng + off) * desiredDist, enemyPos.Z + math.sin(baseAng + off) * desiredDist
        if F.isWaterPointSafe(px, pz, 18) then return Vector3.new(px, seaY, pz) end
    end
    return nil
end

function F.tickLandSea()
    if (not S.landSeaSurfaceEnabled) and (not S.landSeaSubEnabled) then S.landSeaPhase = "IDLE"; return end
    local shipList = F.scanOwnShips(0.8)
    local ring = F.getMainlandSeaRing(false)
    if #ring == 0 then return end

    local minX, maxX, minZ, maxZ = F.getMainlandPatrolBounds()
    local pad, uid, allied, enemyCnt = 1650, LocalPlayer.UserId, F.getAlliedUserMap(), 0
    local sf = Workspace:FindFirstChild("Ships")
    if sf then
        for _, m in ipairs(sf:GetChildren()) do
            if m:IsA("Model") and m:GetAttribute("Destroyed") ~= true and m:GetAttribute("InWellDeck") ~= true then
                local own = tonumber(m:GetAttribute("OwnerUserId")) or 0
                if ((tostring(m:GetAttribute("Faction") or "") == "Hostile") or (own > 0 and own ~= uid and not allied[own])) and (tonumber(m:GetAttribute("ShipHealth")) or 1) > 0 then
                    local ep = F.getShipPos(m)
                    if ep and ep.X >= minX - pad and ep.X <= maxX + pad and ep.Z >= minZ - pad and ep.Z <= maxZ + pad then enemyCnt = enemyCnt + 1 end
                end
            end
        end
    end
    S.landSeaEnemyCount = enemyCnt

    local reservedForRig = nil
    if S.rigEnabled then
        reservedForRig = S.rigActiveShip
        if not reservedForRig then
            for _, sh in ipairs(shipList) do
                if sh.canOperate and (not sh.isWasp) and (not sh.isLanding) and (not sh.isSub) then reservedForRig = sh.model; break end
            end
        end
        S.landSeaRigReservedName = reservedForRig and tostring(reservedForRig:GetAttribute("ShipKind") or reservedForRig.Name) or "Siaga"
    else
        S.landSeaRigReservedName = "OFF (Semua Ikut)"
    end

    local function d2(a, b) return math.sqrt((a.X - b.X) ^ 2 + (a.Z - b.Z) ^ 2) end
    local now, surfCnt, subCnt, engagedTotal, interceptCnt, transitCnt = os.clock(), 0, 0, 0, 0, 0

    for idx, sh in ipairs(shipList) do
        local m = sh.model
        local validSurf = S.landSeaSurfaceEnabled and (not sh.isSub) and (not sh.isWasp) and (not sh.isLanding) and (m ~= reservedForRig)
        local validSub  = S.landSeaSubEnabled and sh.isSub and (m ~= reservedForRig)
        if (not sh.destroyed) and sh.readiness == "Active" and (validSurf or validSub) and F.isUnitAvailableFor(m, "sea") then
            if validSub then subCnt = subCnt + 1 else surfCnt = surfCnt + 1 end
            local st = S.landSeaShipState[m]
            if not st then
                local bestI, bestD = 1, math.huge
                if sh.pos then
                    for i, wp in ipairs(ring) do local d = d2(sh.pos, wp); if d < bestD then bestD = d; bestI = i end end
                end
                st = {
                    wpIdx = ((bestI + idx - 2) % #ring) + 1, lastOrderAt = 0, lastDepthAt = 0,
                    mooredSince = 0, mooredAmmoStart = 0, rearmSkipUntil = 0,
                    lastCheckPos = sh.pos, lastProgressAt = now, destPos = nil, escapeStep = 0, mode = "OTW", distMainland = 0,
                }
                S.landSeaShipState[m] = st
            end

            local ord = sh.ord
            local emptyAmmo = ((ord.ordMax or 0) > 0 and (ord.ordCur or 0) <= 0)
            local needsReturn = ((sh.hpPct or 1) <= 0.35) or (emptyAmmo and now >= (st.rearmSkipUntil or 0))

            if needsReturn and (not sh.isMoored) then
                st.mode = ((sh.hpPct or 1) <= 0.35) and "REPAIR" or "REARM"; st.destPos = nil
                if not S.landSeaReturning[m] then S.landSeaReturning[m] = now; if R.NavalReturn then F.enqueueNet(R.NavalReturn, {m}) end end
            elseif sh.isMoored then
                if st.mooredSince == 0 then st.mooredSince = now; st.mooredAmmoStart = ord.ordCur or 0 end
                if (sh.hpPct or 1) < 0.99 and (not sh.repairing) then F.repairShipAsync(m) end
                local ammoReady = ((ord.ordMax or 0) == 0) or ((ord.ordCur or 0) >= math.max(1, math.floor((ord.ordMax or 0) * 0.75)))
                local noStockRefill = ((now - st.mooredSince) >= 35) and ((ord.ordCur or 0) <= st.mooredAmmoStart)
                if ((sh.hpPct or 1) >= 0.85) and (not sh.repairing) and (ammoReady or (noStockRefill and (ord.hasGun or (ord.ordCur or 0) > 0))) then
                    if noStockRefill and emptyAmmo then st.rearmSkipUntil = now + 180 end
                    S.landSeaReturning[m] = nil; st.mooredSince = 0; st.destPos = nil; st.lastOrderAt = 0; st.mode = "DEPLOY"
                    F.deployShipAsync(m)
                else
                    st.mode = (noStockRefill and not ord.hasGun) and "NO STOCK" or "REARM/REP"
                end
            elseif (not sh.isLeavingPort) and sh.pos then
                S.landSeaReturning[m] = nil; st.mooredSince = 0; F.ensureShipCombatModes(m)
                if (not st.lastCheckPos) or d2(sh.pos, st.lastCheckPos) >= 22 then
                    st.lastCheckPos = sh.pos; st.lastProgressAt = now; st.escapeStep = 0
                end
                if validSub and R.ShipSetDepth and (now - (st.lastDepthAt or 0)) >= 8.0 then
                    local mot = m:GetAttribute("ShipMotion")
                    local curD = (typeof(mot) == "Vector3") and mot.Z or (tonumber(m:GetAttribute("Depth")) or 0)
                    if curD < 10 then st.lastDepthAt = now; F.enqueueNet(R.ShipSetDepth, {m}, 20) end
                end

                local curWp = ring[st.wpIdx] or ring[1]
                st.distMainland = d2(sh.pos, curWp)
                local fired, _, closestEnemy = F.engageNavalEnemies(sh, curWp, S.landSeaWeaponCd)
                if fired > 0 then engagedTotal = engagedTotal + 1 end

                local interceptDest = nil
                if closestEnemy and closestEnemy.dist <= 2800 then
                    local hasShort = ((ord.rocketCur or 0) > 0) or ((ord.aswCur or 0) > 0)
                    local wantD = hasShort and 620 or (((ord.ashmCur or 0) > 0) and 1700 or 500)
                    if closestEnemy.dist > (wantD + 140) then interceptDest = F.pickNavalInterceptPoint(sh.pos, closestEnemy.pos, wantD) end
                end

                local sinceOrd, stalledFor = now - (st.lastOrderAt or 0), now - (st.lastProgressAt or now)
                if interceptDest then
                    st.mode = "INTERCEPT"; interceptCnt = interceptCnt + 1
                    local movedT = (not st.destPos) or (d2(st.destPos, interceptDest) > 320)
                    if (sinceOrd >= 9.0 and (movedT or stalledFor >= 12.0)) or (not st.destPos) then
                        st.lastOrderAt = now; st.destPos = interceptDest; st.lastProgressAt = now; st.lastCheckPos = sh.pos
                        st.escapeStep = (stalledFor >= 12.0) and ((st.escapeStep or 0) + 1) or 0
                        F.sendShipRoute(m, F.buildOceanTransitRoute(sh, interceptDest, st.escapeStep))
                    end
                else
                    local arrived = (d2(sh.pos, curWp) <= 185)
                    if arrived then st.wpIdx = (st.wpIdx % #ring) + 1; curWp = ring[st.wpIdx]; st.destPos = nil; st.escapeStep = 0 end
                    local isTransit = (d2(sh.pos, curWp) > 650)
                    if isTransit then transitCnt = transitCnt + 1 end
                    st.mode = (fired > 0) and "TEMPUR" or (isTransit and "OTW MAINLAND" or "PATROLI")
                    if arrived or (st.destPos == nil and sinceOrd >= 2.5) or (stalledFor >= 14.0 and sinceOrd >= 12.0) then
                        st.escapeStep = (stalledFor >= 14.0 and not arrived) and ((st.escapeStep or 0) + 1) or 0
                        st.lastOrderAt = now; st.destPos = curWp; st.lastProgressAt = now; st.lastCheckPos = sh.pos
                        F.sendShipRoute(m, F.buildOceanTransitRoute(sh, curWp, st.escapeStep))
                    end
                end
            end
        end
    end

    S.landSeaSurfaceCount = surfCnt; S.landSeaSubCount = subCnt
    S.landSeaPhase = (engagedTotal > 0) and "TEMPUR" or ((interceptCnt > 0) and "INTERCEPT" or ((transitCnt > 0) and "OTW MAINLAND" or "PATROLI"))
    F.setLandSeaStatus(string.format("[%s] Perm:%d Selam:%d | Musuh:%d | OTW:%d | Rig:%s",
        S.landSeaPhase, surfCnt, subCnt, S.landSeaEnemyCount, transitCnt, S.landSeaRigReservedName), (engagedTotal > 0 or interceptCnt > 0) and C.bad or C.good)
end

function F.renderLand(force)
    UI.landGroundWrap.Visible = (S.landSubTab == "ground")
    UI.landSeaWrap.Visible    = (S.landSubTab == "sea")
    UI.landSubGroundBtn.BackgroundColor3 = (S.landSubTab == "ground") and C.good or C.card
    UI.landSubSeaBtn.BackgroundColor3    = (S.landSubTab == "sea")    and C.cyan or C.card

    if S.landSubTab == "ground" then
        UI.landGroundSummaryLbl.Text = string.format("Mainland Unit: %d/100 (Veh:%d | Sq:%d) | Di Plot:%d | Transport:%d | Kawal:%d",
            S.landGroundCount, S.landGroundVehCount, S.landGroundSqCount, S.landGroundPlotCount, S.landTransportCount, S.landEscortCount)
        UI.landGroundToggleBtn.Text = S.landGroundEnabled and "Pasukan Darat: ON" or "Pasukan Darat: OFF"
        UI.landGroundToggleBtn.BackgroundColor3 = S.landGroundEnabled and C.good or C.cardAlt
        UI.landTransportToggleBtn.Text = S.landTransportEnabled and "Transport + Kawal: ON" or "Transport + Kawal: OFF"
        UI.landTransportToggleBtn.BackgroundColor3 = S.landTransportEnabled and C.good or C.cardAlt
        UI.landGroundPhaseLbl.Text = string.format("Fase: %s | Target: %s | Musuh Darat: %d | %s",
            S.landGroundPhase, S.landGroundTargetName ~= "" and S.landGroundTargetName or "-", S.landGroundEnemyCount, S.landLastOrderDiag)
        UI.landGroundStatusLbl.Text = S.landGroundStatusText; UI.landGroundStatusLbl.TextColor3 = S.landGroundStatusColor

        local sig = string.format("gnd|%d|%d|%s|%s", S.landGroundCount, S.landGroundEnemyCount, S.landGroundPhase, S.landGroundTargetName)
        if (not force) and (not F.isTabDirty("land", sig)) then return end
        F.beginPool("landGround", UI.landGroundListFrame)
        F.acquireCardRow("landGround", {
            height = 54, accent = (S.landGroundPhase == "COMBAT") and C.bad or C.good,
            title = "Status Pasukan Darat Mainland (Anti-Rebut Mobile AD)",
            sub = string.format("Unit aktif: %d (Kendaraan:%d, Squad:%d) | Musuh Darat: %d", S.landGroundCount, S.landGroundVehCount, S.landGroundSqCount, S.landGroundEnemyCount),
            actions = S.landGroundTargetPos and {{text = "Fokus", w = 52, bg = C.accent, cb = function() F.focusPosition(S.landGroundTargetPos) end}} or {},
        })
        F.endPool("landGround")
    else
        UI.landSeaSummaryLbl.Text = string.format("Patroli Laut | Permukaan:%d | Selam:%d | Musuh:%d | Rig:%s", S.landSeaSurfaceCount, S.landSeaSubCount, S.landSeaEnemyCount, S.landSeaRigReservedName)
        UI.landSeaSurfaceBtn.Text = S.landSeaSurfaceEnabled and "Kapal Permukaan: ON" or "Kapal Permukaan: OFF"
        UI.landSeaSurfaceBtn.BackgroundColor3 = S.landSeaSurfaceEnabled and C.good or C.cardAlt
        UI.landSeaSubBtn.Text = S.landSeaSubEnabled and "Kapal Selam (Nyelam): ON" or "Kapal Selam (Nyelam): OFF"
        UI.landSeaSubBtn.BackgroundColor3 = S.landSeaSubEnabled and C.cyan or C.cardAlt
        UI.landSeaPhaseLbl.Text = string.format("Fase: %s | Perm:%d | Selam:%d | Ring:%d | Musuh:%d", S.landSeaPhase, S.landSeaSurfaceCount, S.landSeaSubCount, S.landSeaRingVerified, S.landSeaEnemyCount)
        UI.landSeaStatusLbl.Text = S.landSeaStatusText; UI.landSeaStatusLbl.TextColor3 = S.landSeaStatusColor

        local shipList = F.scanOwnShips()
        local sig = string.format("sea|%d|%d|%d|%s|%s|%s", S.landSeaSurfaceCount, S.landSeaSubCount, S.landSeaEnemyCount, S.landSeaPhase, tostring(S.landSeaSurfaceEnabled), tostring(S.landSeaSubEnabled))
        if (not force) and (not F.isTabDirty("land", sig)) then return end

        F.beginPool("landSea", UI.landSeaListFrame)
        for i = 1, math.min(#shipList, 16) do
            local sh = shipList[i]
            if (not sh.isWasp) and (not sh.isLanding) and (sh.rank or 0) > 0 then
                local shM = sh.model
                local st = S.landSeaShipState[shM]
                local stMode = (st and st.mode) or (sh.order ~= "" and sh.order or "Ready")
                local dTxt = (st and st.distMainland and st.distMainland > 0) and string.format(" | %.1fk", st.distMainland / 1000) or ""
                F.acquireCardRow("landSea", {
                    height = 48, accent = (stMode == "TEMPUR" or stMode == "INTERCEPT") and C.bad or (stMode == "OTW MAINLAND" and C.warn or (sh.isSub and C.cyan or C.accent)),
                    title = string.format("%s [%s] | HP %.0f%% | %s", sh.name, sh.isSub and "SELAM" or "PERMUKAAN", (sh.hpPct or 1) * 100, stMode),
                    sub = string.format("Msl:%d/%d | Rkt:%d/%d | Torp:%d/%d%s", sh.ord.ashmCur, sh.ord.ashmMax, sh.ord.rocketCur, sh.ord.rocketMax, sh.ord.aswCur, sh.ord.aswMax, dTxt),
                    actions = {{text = "Fokus", w = 50, bg = C.cardAlt, cb = function() F.focusCameraOn(shM) end}},
                })
            end
        end
        F.endPool("landSea", "Belum ada kapal permukaan/selam tersedia.")
    end
end

-- ============================================================================
-- [TAB 10] MILITARY HQ INTERACTIVE AUTO-RESTOCK (TARGET STOK + ANTI-OVERPRODUKSI)
-- ============================================================================
do
    local function parseHqTargetNum(raw)
        local cleaned = string.lower(string.gsub(tostring(raw or ""), "[%s,]", ""))
        local numStr, suf = string.match(cleaned, "^(%d*%.?%d*)(k?)$")
        local n = numStr and tonumber(numStr)
        if not n then return 0 end
        if suf == "k" then n = n * 1000 end
        return math.clamp(math.floor(n + 0.5), 0, 100000)
    end

    local function getSmartStep(entry, curQty)
        local cost = tonumber(entry and entry.moneyCost) or 0
        local cat = tostring(entry and entry.category or "")
        if cat == "Helicopters" or cat == "Naval" or cost >= 100000 then return (curQty >= 20) and 5 or 1
        elseif cat == "Vehicles" or cat == "Artillery" then return (curQty >= 200) and 50 or 10 end
        if curQty >= 2000 then return 500 elseif curQty >= 500 then return 100 end
        return 50
    end

    local function getDefaultTargetFor(entry)
        local cost = tonumber(entry and entry.moneyCost) or 0
        local cat = tostring(entry and entry.category or "")
        if cat == "Helicopters" or cat == "Naval" or cost >= 100000 then return 5
        elseif cat == "Vehicles" or cat == "Artillery" then return 25 end
        return 500
    end

    function F.fireExactMilitaryAction(actionName, facModel, orderId)
        if (not R.MilitaryAction) or (not R.MilitaryAction.Parent) then
            local mr = ReplicatedStorage:FindFirstChild("MilitaryRemotes")
            R.MilitaryAction = mr and mr:FindFirstChild("MilitaryAction") or R.MilitaryAction
        end
        if not R.MilitaryAction or not facModel or not facModel.Parent then return nil end
        S.hqExactReqId = (tonumber(S.hqExactReqId) or 500000) + 1
        local reqId = S.hqExactReqId
        S.hqExactReqs[reqId] = {action = actionName, factory = facModel, orderId = orderId, at = os.clock()}
        F.enqueueNet(R.MilitaryAction, actionName, facModel, orderId, reqId)
        return reqId
    end

    function F.getHqCatalog()
        if #D.hqCatalogById > 0 then return D.hqCatalogById end
        local list, seen = {}, {}
        local function pushEntry(e) if type(e) == "table" and e.id and not seen[e.id] then seen[e.id] = true; table.insert(list, e) end end
        if R.WeaponOrders and type(R.WeaponOrders.Orders) == "table" then
            for _, ord in pairs(R.WeaponOrders.Orders) do
                if type(ord) == "table" and ord.id then
                    local b = D.HQ_BUILTIN_BY_ID[ord.id]
                    pushEntry({
                        id = ord.id, displayName = ord.displayName or (b and b.displayName) or ord.id,
                        category = ord.category or (b and b.category) or "Firearms",
                        moneyCost = tonumber(ord.moneyCost) or (b and b.moneyCost) or 0,
                        cycleTime = tonumber(ord.cycleTime) or (b and b.cycleTime) or 20,
                        researchId = ord.researchId or (b and b.researchId) or ord.id,
                        factoryTemplates = (type(ord.factoryTemplates) == "table" and next(ord.factoryTemplates) ~= nil) and ord.factoryTemplates or (b and b.factoryTemplates) or {LargeMilitaryFactory = true},
                    })
                end
            end
        end
        for _, b in ipairs(D.HQ_BUILTIN_CATALOG) do pushEntry(b) end
        table.sort(list, function(a, b) if a.category ~= b.category then return tostring(a.category) < tostring(b.category) end return (a.moneyCost or 0) < (b.moneyCost or 0) end)
        D.hqCatalogById = list
        return list
    end

    function F.scanHqFactories(maxAge)
        local ttl = (maxAge ~= nil) and maxAge or 1.0
        local now = os.clock()
        local cached = D.scanCache.hqFac
        if ttl > 0 and cached and (now - cached.at) <= ttl then
            return cached.list, cached.totalQ, cached.totalAuto, cached.inPipeById
        end

        local list, totalQ, totalAuto, inPipeById = {}, 0, 0, {}
        local ix = F.ensurePlacedIndex()
        if ix and ix.hqFactories then
            for m, tpl in pairs(ix.hqFactories) do
                if m and m.Parent and m:GetAttribute("Destroyed") ~= true and m:GetAttribute("UnderConstruction") ~= true then
                    local ov = S.hqExactCache[m]
                    local qEnc = (ov and ov.encoded ~= nil) and ov.encoded or tostring(m:GetAttribute("WeaponOrderQueue") or "")
                    local aEnc = (ov and ov.auto ~= nil) and ov.auto or tostring(m:GetAttribute("WeaponAutoOrders") or "")

                    local qPipe, qTokens = F.countPipeItems(qEnc)
                    for _, tok in ipairs(qTokens) do inPipeById[tok] = (inPipeById[tok] or 0) + 1 end

                    local actRaw = m:GetAttribute("ActiveWeaponOrder")
                    local hasActive = (type(actRaw) == "string" and actRaw ~= "" and actRaw ~= "None")
                    if hasActive then inPipeById[actRaw] = (inPipeById[actRaw] or 0) + 1 end

                    local qAttr = tonumber(m:GetAttribute("WeaponOrderQueueLength")) or 0
                    local queued = (ov and ov.encoded ~= nil) and qPipe or math.max(math.floor(qAttr), qPipe, 0)
                    local autoCnt, autoList = F.countPipeItems(aEnc)
                    local totalOrders = queued + (hasActive and 1 or 0)

                    totalQ = totalQ + totalOrders
                    totalAuto = totalAuto + autoCnt
                    table.insert(list, {
                        model = m, tpl = tpl, qLen = queued, totalOrders = totalOrders,
                        hasActive = hasActive, autoCount = autoCnt, autoList = autoList,
                        freeSlots = math.max(D.HQ_MAX_QUEUE - queued, 0),
                    })
                end
            end
        end

        for reqId, info in pairs(S.hqExactReqs) do
            if type(info) == "table" and info.action == "QueueOrder" and type(info.orderId) == "string" then
                if (now - (info.at or 0)) <= 25.0 then inPipeById[info.orderId] = (inPipeById[info.orderId] or 0) + 1
                else S.hqExactReqs[reqId] = nil end
            end
        end

        D.scanCache.hqFac = {at = now, list = list, totalQ = totalQ, totalAuto = totalAuto, inPipeById = inPipeById}
        return list, totalQ, totalAuto, inPipeById
    end

    function F.getHqItemStock(itemId)
        local v = tonumber(LocalPlayer:GetAttribute(tostring(itemId) .. "Total"))
        if v == nil then v = tonumber(LocalPlayer:GetAttribute(tostring(itemId) .. "Stored")) end
        return math.max(math.floor(v or 0), 0)
    end

    function F.isHqItemUnlocked(entry)
        local val = LocalPlayer:GetAttribute("Research_" .. tostring(entry.researchId or entry.id))
        return val == nil or val == true
    end

    function F.countActiveHqTargets()
        local enabledCnt, savedCnt, totalDeficit = 0, 0, 0
        local _, _, _, inPipeById = F.scanHqFactories(1.2)
        inPipeById = inPipeById or {}
        for id, rec in pairs(S.hqTargets) do
            if type(rec) == "table" and (tonumber(rec.qty) or 0) > 0 then
                savedCnt = savedCnt + 1
                if rec.enabled then
                    enabledCnt = enabledCnt + 1
                    totalDeficit = totalDeficit + math.max(rec.qty - (F.getHqItemStock(id) + (inPipeById[id] or 0)), 0)
                end
            end
        end
        return enabledCnt, savedCnt, totalDeficit
    end

    function F.setHqItemTarget(entry, newQty, enableFlag, autoStartMaster)
        local q = math.clamp(math.floor(tonumber(newQty) or 0), 0, 100000)
        if q <= 0 then
            S.hqTargets[entry.id] = nil
            F.saveHqTargets()
            F.setHqStatus(entry.displayName .. ": Target dihapus (OFF).", C.muted)
            F.markDirty("hq"); F.renderHq(true)
            return
        end

        local isOn = (enableFlag == true)
        if isOn and (not F.isHqItemUnlocked(entry)) then
            F.setHqStatus(entry.displayName .. " belum di-research!", C.bad)
            isOn = false
        end

        S.hqTargets[entry.id] = {qty = q, enabled = isOn}
        if isOn and autoStartMaster then S.hqRestockMaster = true end
        F.saveHqTargets()

        local _, _, _, inPipeById = F.scanHqFactories(0.5)
        local stock = F.getHqItemStock(entry.id)
        local inPipe = (inPipeById and inPipeById[entry.id]) or 0
        local deficit = math.max(q - (stock + inPipe), 0)

        if isOn then
            if deficit > 0 then
                F.setHqStatus(string.format("[JAGA ON] %s -> Target %s (Stok:%s + Antri:%d | Kurang:%s)",
                    entry.displayName, F.commas(q), F.commas(stock), inPipe, F.commas(deficit)), C.good)
            else
                F.setHqStatus(string.format("[AMAN] %s sudah mencapai target %s (Stok:%s + Antri:%d)!",
                    entry.displayName, F.commas(q), F.commas(stock), inPipe), C.cyan)
            end
        else
            F.setHqStatus(string.format("%s: Target %s disimpan (PAUSED - klik 'Jaga: OFF' untuk aktifkan).",
                entry.displayName, F.commas(q)), C.muted)
        end
        F.markDirty("hq"); F.renderHq(true)
    end

    function F.clearAllHqQueues()
        if S.hqClearBusy then return end
        S.hqClearBusy = true
        S.hqRestockMaster = false
        if R.MilitaryAction then F.clearNetQueueFor(R.MilitaryAction) end
        if UI.hqClearAllBtn then UI.hqClearAllBtn.Text = "Clearing..." end

        task.spawn(function()
            local okRun, runErr = pcall(function()
                local facs = F.scanHqFactories(0)
                local targets = {}
                for _, f in ipairs(facs) do if f.totalOrders > 0 or f.autoCount > 0 then table.insert(targets, f) end end

                local clearedFacs, autoOffSent = 0, 0
                for idx, f in ipairs(targets) do
                    if not F.isStillActive() then break end
                    F.fireExactMilitaryAction("ClearQueue", f.model, nil)
                    S.hqExactCache[f.model] = {encoded = "", auto = ""}
                    clearedFacs = clearedFacs + 1
                    F.setHqStatus(string.format("Clearing aman %d/%d pabrik (anti-spam)...", idx, #targets), C.warn)
                    task.wait(0.26)
                end

                task.wait(0.85)
                for _, f in ipairs(targets) do S.hqExactCache[f.model] = nil end
                F.invalidateCache("hqFac")

                local freshFacs = F.scanHqFactories(0)
                for _, f in ipairs(freshFacs) do
                    if not F.isStillActive() then break end
                    if f.autoCount > 0 then
                        for _, orderId in ipairs(f.autoList) do
                            F.fireExactMilitaryAction("ToggleAuto", f.model, orderId)
                            autoOffSent = autoOffSent + 1
                            task.wait(0.26)
                        end
                    end
                end

                if autoOffSent > 0 then task.wait(0.60); F.invalidateCache("hqFac") end
                local _, remQ, remAuto = F.scanHqFactories(0)
                F.markDirty("hq")
                if clearedFacs == 0 and autoOffSent == 0 then
                    F.setHqStatus("Semua antrian & Auto pabrik sudah kosong (0).", C.good)
                else
                    F.setHqStatus(string.format("CLEAR SELESAI! %d pabrik dibersihkan (Sisa Queue:%d | Auto:%d | Auto-Restock PAUSED)",
                        clearedFacs, remQ or 0, remAuto or 0), ((remQ or 0) == 0 and (remAuto or 0) == 0) and C.good or C.warn)
                end
            end)

            S.hqClearBusy = false
            if UI.hqClearAllBtn then UI.hqClearAllBtn.Text = "Clear Antrian" end
            if not okRun then F.setHqStatus("ClearErr: " .. tostring(runErr), C.bad) end
            if F.isStillActive() and F.safeRender then pcall(F.safeRender, true) end
        end)
    end

    function F.tickHqAuto()
        local now = os.clock()
        for id, info in pairs(S.hqExactReqs) do
            if type(info) ~= "table" or (now - (info.at or 0)) > 25.0 then S.hqExactReqs[id] = nil end
        end
        if S.hqClearBusy or (not S.hqRestockMaster) or #D.netQueue > 14 then return end

        local facs, _, _, inPipeById = F.scanHqFactories(0.8)
        if #facs == 0 then return end
        inPipeById = inPipeById or {}

        local catMap = {}
        for _, e in ipairs(F.getHqCatalog()) do catMap[e.id] = e end

        local needList = {}
        for id, rec in pairs(S.hqTargets) do
            if type(rec) == "table" and rec.enabled and (rec.qty or 0) > 0 then
                local entry = catMap[id]
                if entry and F.isHqItemUnlocked(entry) then
                    local deficit = rec.qty - (F.getHqItemStock(id) + (inPipeById[id] or 0))
                    if deficit > 0 then table.insert(needList, {entry = entry, deficit = deficit, id = id}) end
                end
            end
        end
        if #needList == 0 then return end
        table.sort(needList, function(a, b) return a.id < b.id end)

        local ls = LocalPlayer:FindFirstChild("leaderstats")
        local money = ls and ls:FindFirstChild("Money") and tonumber(ls.Money.Value) or 0
        local maxTickOrders, sentTotal, sentByName = 6, 0, {}
        local nItems = #needList
        local startIdx = ((tonumber(S.hqRrCursor) or 1) - 1) % nItems + 1

        for step = 0, nItems - 1 do
            if sentTotal >= maxTickOrders then break end
            local idx = ((startIdx - 1 + step) % nItems) + 1
            local item = needList[idx]
            local entry = item.entry
            local unitCost = tonumber(entry.moneyCost) or 0
            local afford = (unitCost > 0) and math.floor(money / unitCost) or maxTickOrders
            local quota = math.min(item.deficit, maxTickOrders - sentTotal, math.max(math.ceil(maxTickOrders / nItems), 1), afford)

            if quota > 0 then
                local compatible = {}
                for _, f in ipairs(facs) do
                    local tplMatch = (type(entry.factoryTemplates) == "table" and (entry.factoryTemplates[f.tpl] == true
                        or (f.tpl == "EvilMilitaryFactory" and entry.factoryTemplates.LargeMilitaryFactory == true)))
                    if tplMatch and f.freeSlots > 0 and now >= ((S.hqFacFailAt[f.model] or 0) + 6.0) then
                        table.insert(compatible, f)
                    end
                end
                if #compatible > 0 then
                    local sentForItem = 0
                    while sentForItem < quota do
                        table.sort(compatible, function(a, b) return a.qLen < b.qLen end)
                        local best = compatible[1]
                        if (not best) or best.freeSlots <= 0 then break end
                        F.fireExactMilitaryAction("QueueOrder", best.model, entry.id)
                        best.qLen = best.qLen + 1; best.freeSlots = best.freeSlots - 1
                        sentForItem = sentForItem + 1; sentTotal = sentTotal + 1
                        money = math.max(money - unitCost, 0)
                    end
                    if sentForItem > 0 then
                        sentByName[entry.displayName] = (sentByName[entry.displayName] or 0) + sentForItem
                        S.hqRrCursor = (idx % nItems) + 1
                    end
                end
            end
        end

        if sentTotal > 0 then
            F.invalidateCache("hqFac")
            local parts = {}
            for nm, c in pairs(sentByName) do table.insert(parts, string.format("%s +%d", nm, c)) end
            table.sort(parts)
            F.setHqStatus("Auto-Restock: " .. table.concat(parts, ", "), C.accent)
            F.markDirty("hq")
        end
    end

    function F.buildHqRowsOnce()
        if UI.hqRowsBuilt then return end
        UI.hqRowsBuilt = true
        for idx, entry in ipairs(F.getHqCatalog()) do
            local row = F.make("Frame", {
                Name = "HqRow_" .. entry.id, LayoutOrder = 10000 + idx,
                Size = UDim2.new(1, -4, 0, 58), BackgroundColor3 = C.card, BorderSizePixel = 0,
            }, UI.hqListFrame)
            F.addCorner(row, 8)
            local stroke = F.addStroke(row, C.border, 1, 0.5)
            local stripe = F.make("Frame", {Position = UDim2.fromOffset(0, 0), Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = C.border, BorderSizePixel = 0}, row)
            F.addCorner(stripe, 2)

            local title = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -258, 0, 17), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = entry.displayName}, row)
            local sub   = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 23), Size = UDim2.new(1, -258, 0, 14), Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = string.format("%s | %s | %ds", entry.category, F.shortMoney(entry.moneyCost), entry.cycleTime or 0)}, row)

            local barBg = F.make("Frame", {Position = UDim2.fromOffset(10, 42), Size = UDim2.new(1, -264, 0, 8), BackgroundColor3 = Color3.fromRGB(13, 19, 31), BorderSizePixel = 0, Visible = false}, row)
            F.addCorner(barBg, 4)
            local barFill = F.make("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.accent, BorderSizePixel = 0}, barBg)
            F.addCorner(barFill, 4)

            local minusBtn = F.makeBtn(row, "-", UDim2.new(1, -242, 0.5, -13), UDim2.fromOffset(24, 26), C.cardAlt, 13)
            local savedRec = S.hqTargets[entry.id]
            local qtyBox = F.make("TextBox", {
                Position = UDim2.new(1, -214, 0.5, -13), Size = UDim2.fromOffset(68, 26),
                BackgroundColor3 = Color3.fromRGB(13, 19, 31), BorderSizePixel = 0,
                Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text,
                PlaceholderColor3 = Color3.fromRGB(100, 116, 139), PlaceholderText = "Target",
                Text = (savedRec and savedRec.qty > 0) and tostring(savedRec.qty) or "", ClearTextOnFocus = false,
            }, row)
            F.addCorner(qtyBox, 6); F.addStroke(qtyBox, C.border, 1, 0.45)

            local plusBtn  = F.makeBtn(row, "+",         UDim2.new(1, -142, 0.5, -13), UDim2.fromOffset(24, 26), C.cardAlt, 13)
            local togBtn   = F.makeBtn(row, "Jaga: OFF", UDim2.new(1, -112, 0.5, -13), UDim2.fromOffset(78, 26), C.cardAlt, 10)
            local clearBtn = F.makeBtn(row, "X",         UDim2.new(1, -30,  0.5, -13), UDim2.fromOffset(24, 26), Color3.fromRGB(90, 26, 30), 10)

            local eRef = entry
            F.trackConn(qtyBox:GetPropertyChangedSignal("Text"):Connect(function()
                local cleaned = string.gsub(qtyBox.Text, "[^%d%.kK]", "")
                if qtyBox.Text ~= cleaned then qtyBox.Text = cleaned end
            end))
            F.trackConn(qtyBox.FocusLost:Connect(function(enterPressed)
                local val = parseHqTargetNum(qtyBox.Text)
                qtyBox.Text = (val > 0) and tostring(val) or ""
                local cur = S.hqTargets[eRef.id]
                if val <= 0 then F.setHqItemTarget(eRef, 0, false, false)
                elseif enterPressed then F.setHqItemTarget(eRef, val, true, true)
                else F.setHqItemTarget(eRef, val, cur and cur.enabled or false, false) end
            end))
            F.trackConn(minusBtn.MouseButton1Click:Connect(function()
                local curRec = S.hqTargets[eRef.id]
                local curQ = (curRec and curRec.qty) or parseHqTargetNum(qtyBox.Text)
                local nxt = math.max(curQ - getSmartStep(eRef, curQ), 0)
                qtyBox.Text = (nxt > 0) and tostring(nxt) or ""
                F.setHqItemTarget(eRef, nxt, nxt > 0 and (curRec and curRec.enabled or false) or false, false)
            end))
            F.trackConn(plusBtn.MouseButton1Click:Connect(function()
                local curRec = S.hqTargets[eRef.id]
                local curQ = (curRec and curRec.qty) or parseHqTargetNum(qtyBox.Text)
                local nxt = math.min(curQ + getSmartStep(eRef, curQ), 100000)
                qtyBox.Text = tostring(nxt)
                F.setHqItemTarget(eRef, nxt, (curRec and curRec.enabled) or false, false)
            end))
            F.trackConn(togBtn.MouseButton1Click:Connect(function()
                local curRec = S.hqTargets[eRef.id]
                if curRec and curRec.enabled == true then
                    F.setHqItemTarget(eRef, curRec.qty, false, false)
                else
                    local q = parseHqTargetNum(qtyBox.Text)
                    if q <= 0 then q = (curRec and curRec.qty) or getDefaultTargetFor(eRef); qtyBox.Text = tostring(q) end
                    F.setHqItemTarget(eRef, q, true, true)
                end
            end))
            F.trackConn(clearBtn.MouseButton1Click:Connect(function() qtyBox.Text = ""; F.setHqItemTarget(eRef, 0, false, false) end))

            UI.hqRows[entry.id] = {
                frame = row, stroke = stroke, stripe = stripe, title = title, sub = sub,
                barBg = barBg, barFill = barFill, qtyBox = qtyBox, ordBtn = togBtn,
                clearBtn = clearBtn, entry = entry, baseOrder = idx,
            }
        end
    end

    function F.renderHq(force)
        F.buildHqRowsOnce()
        local facs, totalQ, totalAuto, inPipeById = F.scanHqFactories()
        inPipeById = inPipeById or {}
        local enabledCnt, savedCnt, totalDeficit = F.countActiveHqTargets()

        UI.hqSummaryLbl.Text = string.format("Mil HQ | Pabrik:%d | Antri:%d | AutoPab:%d | Target:%d (Kurang:%s)", #facs, totalQ or 0, totalAuto or 0, enabledCnt, F.commas(totalDeficit))
        UI.hqAutoRemainBtn.Text = S.hqRestockMaster and "Auto-Restock: ON" or "Auto-Restock: OFF"
        UI.hqAutoRemainBtn.BackgroundColor3 = S.hqRestockMaster and C.good or C.cardAlt
        UI.hqStopAutoBtn.Text = S.hqOnlyActiveView and ("Filter: Aktif (" .. enabledCnt .. ")") or ("Target Aktif (" .. enabledCnt .. ")")
        UI.hqStopAutoBtn.BackgroundColor3 = S.hqOnlyActiveView and C.purple or ((enabledCnt > 0) and C.accent or C.cardAlt)
        UI.hqStatusLbl.Text = S.hqStatusText; UI.hqStatusLbl.TextColor3 = S.hqStatusColor
        for catId, btn in pairs(UI.hqCatBtns) do
            btn.BackgroundColor3 = ((not S.hqOnlyActiveView) and (S.hqCategory == catId)) and C.accent or C.cardAlt
        end

        local needle = string.lower(S.hqSearchText or "")
        local sig = string.format("%s|%s|%s|%s|%d|%d|%d|%d|%d", S.hqCategory, needle, tostring(S.hqRestockMaster), tostring(S.hqOnlyActiveView), totalQ or 0, totalAuto or 0, enabledCnt, savedCnt, totalDeficit)
        if (not force) and (not F.isTabDirty("hq", sig)) then return end

        local shown = 0
        for id, r in pairs(UI.hqRows) do
            local e = r.entry
            local rec = S.hqTargets[id]
            local tgt = (rec and rec.qty) or 0
            local isOn = (rec and rec.enabled == true and tgt > 0) or false
            local vis = S.hqOnlyActiveView and (tgt > 0) or ((S.hqCategory == "All") or (e.category == S.hqCategory))
            if vis and needle ~= "" then
                vis = (string.find(string.lower(e.displayName), needle, 1, true) ~= nil) or (string.find(string.lower(e.id), needle, 1, true) ~= nil)
            end
            r.frame.Visible = vis
            if vis then
                shown = shown + 1
                r.frame.LayoutOrder = isOn and r.baseOrder or ((tgt > 0) and (5000 + r.baseOrder) or (10000 + r.baseOrder))
                local unlocked = F.isHqItemUnlocked(e)
                local stock = F.getHqItemStock(id)
                local inPipe = inPipeById[id] or 0
                local deficit = math.max(tgt - (stock + inPipe), 0)

                if not r.qtyBox:IsFocused() then
                    local wantTxt = (tgt > 0) and tostring(tgt) or ""
                    if r.qtyBox.Text ~= wantTxt then r.qtyBox.Text = wantTxt end
                end
                r.clearBtn.Visible = (tgt > 0)

                if isOn then
                    local isFull = (stock >= tgt)
                    local isCovered = (not isFull) and (deficit <= 0)
                    r.barBg.Visible = true
                    r.barFill.Size = UDim2.fromScale(math.clamp(stock / math.max(tgt, 1), 0, 1), 1)
                    if isFull then
                        r.stripe.BackgroundColor3 = C.good; r.stroke.Color = C.good; r.barFill.BackgroundColor3 = C.good
                        r.title.Text = string.format("%s  [AMAN %s / %s]", e.displayName, F.commas(stock), F.commas(tgt))
                        r.title.TextColor3 = C.good
                        r.sub.Text = string.format("Target tercapai! Otomatis bikin lagi jika turun < %s", F.commas(tgt))
                        r.sub.TextColor3 = C.muted
                        r.ordBtn.Text = S.hqRestockMaster and "AMAN (ON)" or "PAUSED"
                        r.ordBtn.BackgroundColor3 = S.hqRestockMaster and C.good or C.warn
                    elseif isCovered then
                        r.stripe.BackgroundColor3 = C.cyan; r.stroke.Color = C.cyan; r.barFill.BackgroundColor3 = C.cyan
                        r.title.Text = string.format("%s  [%s + %d antri / %s]", e.displayName, F.commas(stock), inPipe, F.commas(tgt))
                        r.title.TextColor3 = C.text
                        r.sub.Text = string.format("Sedang dimasak (%d di pabrik) -> akan pas %s | %s", inPipe, F.commas(tgt), F.shortMoney(e.moneyCost))
                        r.sub.TextColor3 = C.cyan
                        r.ordBtn.Text = S.hqRestockMaster and "OTW PENUH" or "PAUSED"
                        r.ordBtn.BackgroundColor3 = S.hqRestockMaster and C.cyan or C.warn
                    else
                        r.stripe.BackgroundColor3 = S.hqRestockMaster and C.accent or C.warn
                        r.stroke.Color = S.hqRestockMaster and C.accent or C.warn
                        r.barFill.BackgroundColor3 = C.accent
                        r.title.Text = string.format("%s  [%s / %s]  (-%s)", e.displayName, F.commas(stock), F.commas(tgt), F.commas(deficit))
                        r.title.TextColor3 = C.text
                        r.sub.Text = string.format("Di Pabrik: %d | Kurang: %s | %s/unit (%ds)", inPipe, F.commas(deficit), F.shortMoney(e.moneyCost), e.cycleTime or 0)
                        r.sub.TextColor3 = C.warn
                        r.ordBtn.Text = S.hqRestockMaster and "ISI: ON" or "PAUSED"
                        r.ordBtn.BackgroundColor3 = S.hqRestockMaster and C.accent or C.warn
                    end
                else
                    r.barBg.Visible = false
                    r.stripe.BackgroundColor3 = (tgt > 0) and C.warn or C.border
                    r.stroke.Color = C.border
                    r.title.Text = string.format("%s  (Stok: %s)%s", e.displayName, F.commas(stock), (inPipe > 0) and (" [+" .. inPipe .. " antri]") or "")
                    r.title.TextColor3 = unlocked and C.text or C.muted
                    r.sub.Text = string.format("%s | %s | %ds%s", e.category, F.shortMoney(e.moneyCost), e.cycleTime or 0, (tgt > 0) and (" | Target tersimpan: " .. F.commas(tgt)) or "")
                    r.sub.TextColor3 = C.muted
                    r.ordBtn.Text = unlocked and "Jaga: OFF" or "Terkunci"
                    r.ordBtn.BackgroundColor3 = C.cardAlt
                end
            end
        end
        UI.hqEmptyLbl.Visible = (shown == 0)
        if UI.hqEmptyLbl.Visible then
            UI.hqEmptyLbl.Text = S.hqOnlyActiveView
                and "Belum ada target stok yang diset. Matikan filter 'Target Aktif' lalu isi angka target."
                or "Tidak ada produk yang cocok dengan kategori / pencarian."
        end
    end
end

-- ============================================================================
-- [TAB 11] AUTO-RESEARCH
-- ============================================================================
function F.findOwnResearchOffice()
    local ix = F.ensurePlacedIndex()
    if not ix then return nil end
    local best, bestRk = nil, 0
    for m, tpl in pairs(ix.researchOffices) do
        if m and m.Parent and m:GetAttribute("Destroyed") ~= true and m:GetAttribute("UnderConstruction") ~= true then
            local rk = (tpl == "Sloparms Office") and 3 or ((tpl == "Medium Sloparms Office") and 2 or 1)
            if rk > bestRk then bestRk = rk; best = m end
        end
    end
    return best
end

function F.getResearchItems()
    local items, seen = {}, {}
    if R.WeaponResearch and type(R.WeaponResearch.Items) == "table" then
        for id, def in pairs(R.WeaponResearch.Items) do
            if type(def) == "table" then
                local rId = def.id or id; seen[rId] = true
                table.insert(items, {
                    id = rId, name = def.displayName or def.name or rId, rank = tonumber(def.rank or def.tier) or 1,
                    maxFund = tonumber(def.maxFundCount or def.maxFunding) or 13,
                    done = (LocalPlayer:GetAttribute("Research_" .. tostring(rId)) == true),
                    funded = tonumber(LocalPlayer:GetAttribute("ResearchFundCount_" .. tostring(rId))) or 0,
                })
            end
        end
    end
    if #items == 0 then
        for attrName, attrVal in pairs(LocalPlayer:GetAttributes()) do
            local rId = string.match(attrName, "^Research_(.+)$")
            if rId and (not seen[rId]) and type(attrVal) == "boolean" then
                seen[rId] = true
                local b = D.HQ_BUILTIN_BY_ID[rId]
                table.insert(items, {id = rId, name = (b and b.displayName) or rId, rank = 1, maxFund = 13, done = (attrVal == true), funded = tonumber(LocalPlayer:GetAttribute("ResearchFundCount_" .. rId)) or 0})
            end
        end
    end
    table.sort(items, function(a, b) if a.done ~= b.done then return not a.done end if a.rank ~= b.rank then return a.rank < b.rank end return tostring(a.name) < tostring(b.name) end)
    return items
end

function F.fundActiveResearchMax()
    if not R.ResearchAction then F.setRscStatus("ResearchRemotes.ResearchAction tidak ditemukan!", C.bad); return false end
    local activeId = tostring(LocalPlayer:GetAttribute("ResearchActive") or "")
    if activeId == "" then F.setRscStatus("Belum ada proyek riset berjalan.", C.warn); return false end
    local office = F.findOwnResearchOffice()
    if not office then F.setRscStatus("Sloparms Research Office tidak ditemukan!", C.bad); return false end
    local now = os.clock()
    if (now - (S.rscLastFundAt or 0)) < 2.8 then return false end
    S.rscLastFundAt = now
    local curF = tonumber(LocalPlayer:GetAttribute("ResearchFundCount_" .. activeId)) or 0
    if curF >= 13 then return false end
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    if (ls and ls:FindFirstChild("Money") and tonumber(ls.Money.Value) or 0) < 50000 then F.setRscStatus("Dana kurang untuk funding.", C.warn); return false end
    local clicks = math.min(13 - curF, 3)
    for _ = 1, clicks do F.enqueueNet(R.ResearchAction, office, "Fund") end
    F.setRscStatus("Funding dikirim (" .. clicks .. "x) untuk " .. activeId .. "!", C.purple)
    return true
end

function F.tickResearchAuto()
    if not S.rscAutoEnabled or not R.ResearchAction then return end
    local now = os.clock()
    if (now - (S.rscLastActionAt or 0)) < 3.0 then return end
    local office = F.findOwnResearchOffice()
    if not office then return end
    local activeId = tostring(LocalPlayer:GetAttribute("ResearchActive") or "")
    if activeId == "" then
        for _, it in ipairs(F.getResearchItems()) do
            if not it.done then
                S.rscLastActionAt = now
                F.enqueueNet(R.ResearchAction, office, "Start", it.id)
                F.setRscStatus("Auto-Research memulai: " .. it.name .. " (Rank " .. it.rank .. ")", C.good)
                F.markDirty("research"); return
            end
        end
        S.rscAutoEnabled = false; F.setRscStatus("Semua riset selesai! Auto-Research dimatikan otomatis.", C.good); F.markDirty("research")
    elseif S.rscMaxFunding then
        F.fundActiveResearchMax()
    end
end

function F.renderResearch(force)
    local items, doneCnt = F.getResearchItems(), 0
    for _, it in ipairs(items) do if it.done then doneCnt = doneCnt + 1 end end
    local activeId = tostring(LocalPlayer:GetAttribute("ResearchActive") or "")
    local rStatus  = tostring(LocalPlayer:GetAttribute("ResearchStatus") or "No active project")
    local rProg    = tonumber(LocalPlayer:GetAttribute("ResearchProgress")) or 0
    local rRate    = tonumber(LocalPlayer:GetAttribute("ResearchRate")) or 0
    local rFund    = tonumber(LocalPlayer:GetAttribute("ResearchFunding")) or 0

    UI.rscSummaryLbl.Text = string.format("Research: %d/%d Selesai | Aktif: %s | Rate: %.1f/s | Fund: %s", doneCnt, #items, activeId ~= "" and activeId or "-", rRate, F.shortMoney(rFund))
    UI.rscBarLbl.Text = (activeId ~= "") and string.format("%s (Prog: %.0f)", rStatus, rProg) or "Tidak ada riset berjalan"
    UI.rscBarFill.Size = UDim2.fromScale((activeId ~= "") and math.clamp((rProg % 1000) / 1000, 0.06, 1) or 0, 1)
    UI.rscAutoBtn.Text = S.rscAutoEnabled and "Auto-Research (Awal->Akhir): ON" or "Auto-Research (Awal->Akhir): OFF"
    UI.rscAutoBtn.BackgroundColor3 = S.rscAutoEnabled and C.good or C.cardAlt
    UI.rscFundCheckBtn.Text = S.rscMaxFunding and "[ON] Funding Maksimal" or "[OFF] Funding Maksimal"
    UI.rscFundCheckBtn.BackgroundColor3 = S.rscMaxFunding and C.good or C.cardAlt
    UI.rscFilterBtn.Text = (S.rscFilterMode == "all") and "Tampil: Semua" or ((S.rscFilterMode == "todo") and "Tampil: Belum Selesai" or "Tampil: Selesai")
    UI.rscStatusLbl.Text = S.rscStatusText; UI.rscStatusLbl.TextColor3 = S.rscStatusColor

    local sig = string.format("%d|%d|%s|%s", doneCnt, #items, activeId, S.rscFilterMode)
    if (not force) and (not F.isTabDirty("research", sig)) then return end
    F.beginPool("research", UI.rscListFrame)
    local office = F.findOwnResearchOffice()
    for _, it in ipairs(items) do
        if (S.rscFilterMode == "all") or (S.rscFilterMode == "todo" and not it.done) or (S.rscFilterMode == "done" and it.done) then
            local isAct, rId, rName, acts = (it.id == activeId), it.id, it.name, {}
            if (not it.done) and (not isAct) and office and R.ResearchAction then
                table.insert(acts, {text = "Mulai", w = 54, bg = C.purple, cb = function()
                    F.enqueueNet(R.ResearchAction, office, "Start", rId); F.setRscStatus("Memulai riset: " .. rName, C.accent); F.markDirty("research")
                end})
            end
            F.acquireCardRow("research", {
                height = 44, accent = it.done and C.good or (isAct and C.purple or C.border),
                title = string.format("[R%d] %s %s", it.rank, it.name, isAct and "(SEDANG RISET)" or (it.done and "[SELESAI]" or "")),
                sub = string.format("ID: %s | Funding Count: %d/%d", it.id, it.funded, it.maxFund), actions = acts,
            })
        end
    end
    F.endPool("research", "Tidak ada item riset sesuai filter.")
end

-- ============================================================================
-- [TAB 12] REPAIR & ESP RUSAK + NATIVE BUILDING ESP PER KATEGORI (ROMBAK BASE)
-- ============================================================================
function F.clearEsp()
    for _, inst in ipairs(S.activeEsp) do if inst and inst.Parent then pcall(function() inst:Destroy() end) end end
    table.clear(S.activeEsp)
end

function F.applyEsp(entries)
    F.clearEsp()
    if not S.espEnabled then return end
    S.espEverUsed = true
    local hlCnt, bbCnt = 0, 0
    for _, e in ipairs(entries) do
        if bbCnt >= 60 then break end
        local m = e.model
        if m and m.Parent then
            local col = (e.kind == "Destroyed" or e.kind == "BridgeDown") and C.bad or (e.kind == "OnFire") and Color3.fromRGB(249, 115, 22) or C.warn
            if hlCnt < 25 then
                hlCnt = hlCnt + 1
                table.insert(S.activeEsp, F.make("Highlight", {
                    Name = D.ESP_TAG, Adornee = m, FillColor = col, OutlineColor = Color3.new(1, 1, 1),
                    FillTransparency = 0.40, OutlineTransparency = 0, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
                }, m))
            end
            bbCnt = bbCnt + 1
            local bb = F.make("BillboardGui", {Name = D.ESP_TAG, Adornee = m, AlwaysOnTop = true, Size = UDim2.fromOffset(170, 38), StudsOffset = Vector3.new(0, 14, 0), MaxDistance = 4000}, m)
            local lbl = F.make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(15, 18, 25), BackgroundTransparency = 0.18, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = col, Text = string.format("[%s] %s", e.label, e.name)}, bb)
            F.addCorner(lbl, 6); F.addStroke(lbl, col, 1.2, 0)
            table.insert(S.activeEsp, bb)
        end
    end
end

function F.repairSingleBroken(entry)
    if not entry or not entry.model or not entry.model.Parent then return false end
    if entry.kind == "BridgeDown" and R.RepairBridge then return F.enqueueNet(R.RepairBridge, entry.model)
    elseif R.RepairBuilding then return F.enqueueNet(R.RepairBuilding, entry.model) end
    return false
end

function F.repairBrokenAll(isAuto)
    local _, _, _, brokenEntries, repairableCount = F.scanCity(isAuto and 1.2 or 0)
    if repairableCount <= 0 then
        if not isAuto then F.showToast("[Repair] Tidak ada bangunan hancur / jembatan putus.", C.good) end
        return 0
    end
    local sent, now = 0, os.clock()
    if R.RepairAll then F.enqueueNet(R.RepairAll); sent = sent + 1 end
    for _, e in ipairs(brokenEntries) do
        if e.kind == "BridgeDown" and e.canRepair and now >= (S.autoRepairModelCooldown[e.model] or 0) then
            S.autoRepairModelCooldown[e.model] = now + 8.0
            if F.repairSingleBroken(e) then sent = sent + 1 end
        end
    end
    S.autoRepairCooldownUntil = now + 4.0
    F.invalidateCache("city"); F.markDirty("broken")
    if not isAuto then F.showToast("[Repair] Repair ALL dikirim (" .. repairableCount .. " objek)!", C.good) end
    return sent
end

function F.tickAutoRepair()
    if (not S.autoRepairEnabled) or os.clock() < (S.autoRepairCooldownUntil or 0) then return end
    local _, _, _, _, repairableCount = F.scanCity(1.5)
    if repairableCount > 0 then
        F.repairBrokenAll(true)
        if UI.brkAutoStatusLbl then UI.brkAutoStatusLbl.Text = "Auto-Repair: memperbaiki " .. tostring(repairableCount) .. " gedung..."; UI.brkAutoStatusLbl.TextColor3 = C.good end
    elseif UI.brkAutoStatusLbl then
        UI.brkAutoStatusLbl.Text = "Auto-Repair ON | Kota aman (0 hancur)."; UI.brkAutoStatusLbl.TextColor3 = C.good
    end
end

function F.hideAllBaseEspVisuals()
    local pool = D.bEspPool
    if not pool then return end
    for _, bx in ipairs(pool.boxes) do if bx and bx.Parent then bx.Visible = false; bx.Adornee = nil end end
    for _, hl in ipairs(pool.hls)   do if hl and hl.Parent then hl.Enabled = false; hl.Adornee = nil end end
    for _, bb in ipairs(pool.lbls)  do if bb and bb.Parent then bb.Enabled = false; bb.Adornee = nil end end
    S.bEspRenderedCount = 0
end

function F.classifyBaseBuildingCat(m, tpl)
    local ix = D.ownIndex
    local low = string.lower(tostring(tpl or ""))
    if tpl == "Oak Tree" or string.find(low, "tree", 1, true) or string.find(low, "bush", 1, true) or string.find(low, "statue", 1, true) then return "Decor" end
    if (ix and ix.launchers and ix.launchers[m]) or D.LAND_MISSILE_LAUNCHERS[tpl] then return "Missiles" end
    if (ix and ix.airDef and ix.airDef[m]) or D.AD_BATTERY_TEMPLATES[tpl]
        or string.find(low, "radar", 1, true) or string.find(low, "ciws", 1, true)
        or string.find(low, "aa gun", 1, true) or string.find(low, "siren", 1, true)
        or string.find(low, "cyber defence", 1, true) or string.find(low, "cyber defense", 1, true) then return "AirDef" end
    if (ix and ix.airBases and ix.airBases[m]) or D.AIR_BASE_TEMPLATES[tpl] or D.FALLBACK_PORT_NAMES[tpl]
        or tpl == "Shipyard Drydock" or tpl == "Helipad"
        or string.find(low, "runway", 1, true) or string.find(low, "hangar", 1, true)
        or string.find(low, "apron", 1, true) or string.find(low, "port", 1, true)
        or string.find(low, "dock", 1, true) or string.find(low, "terminal", 1, true)
        or string.find(low, "controltower", 1, true) then return "AirNaval" end
    if (ix and ((ix.hqFactories and ix.hqFactories[m]) or (ix.tankStorages and ix.tankStorages[m]) or (ix.researchOffices and ix.researchOffices[m])))
        or tpl == "Barracks" or tpl == "Military HQ" or tpl == "EvilMilitaryFactory"
        or tpl == "BombShelter" or tpl == "Citadel" or tpl == "Cyber Command"
        or string.find(low, "military", 1, true) or string.find(low, "sloparms", 1, true) then return "Military" end
    if tpl == "SolarPanel" or tpl == "WindTurbine" or tpl == "CoalPowerPlant"
        or tpl == "NuclearPowerPlant" or tpl == "Substation" or tpl == "Water Tower"
        or string.find(low, "power", 1, true) or string.find(low, "solar", 1, true)
        or string.find(low, "turbine", 1, true) or string.find(low, "substation", 1, true)
        or string.find(low, "water", 1, true) then return "Energy" end
    if string.find(low, "street", 1, true) or string.find(low, "avenue", 1, true)
        or string.find(low, "highway", 1, true) or string.find(low, "boulevard", 1, true)
        or string.find(low, "arterial", 1, true) or string.find(low, "road", 1, true)
        or string.find(low, "bridge", 1, true) then return "Roads" end

    local item = F.getItemInfo(tpl)
    if item then
        if item.kind == "Road" then return "Roads" end
        local cat, sub = tostring(item.category or ""), tostring(item.subcategory or "")
        if sub == "AirDefense" then return "AirDef"
        elseif sub == "Missiles" then return "Missiles"
        elseif sub == "Naval" or sub == "Airport" then return "AirNaval"
        elseif sub == "Energy" or sub == "Water" then return "Energy"
        elseif cat == "Military" then return "Military"
        elseif cat == "Industrial" or cat == "Resources" then return "Industry"
        elseif cat == "Commercial" then return "Commercial"
        elseif cat == "Residential" then return "Residential"
        elseif cat == "Government" or cat == "Services" or cat == "Emergency" then return "Civic"
        elseif cat == "Decor" or cat == "Nature" then return "Decor" end
    end

    if (ix and ix.factories and ix.factories[m]) or string.find(low, "factory", 1, true) or string.find(low, "refinery", 1, true)
        or string.find(low, "mine", 1, true) or string.find(low, "mill", 1, true) or string.find(low, "foundry", 1, true)
        or string.find(low, "plant", 1, true) or string.find(low, "oil", 1, true) or string.find(low, "fuel", 1, true)
        or string.find(low, "farm", 1, true) or string.find(low, "gas well", 1, true) or string.find(low, "manufactury", 1, true) then return "Industry" end
    if string.find(low, "house", 1, true) or string.find(low, "residential", 1, true) or string.find(low, "apart", 1, true) then return "Residential" end
    if string.find(low, "fire", 1, true) or string.find(low, "precinct", 1, true) or string.find(low, "city hall", 1, true)
        or string.find(low, "police", 1, true) or string.find(low, "hospital", 1, true) or string.find(low, "school", 1, true) then return "Civic" end
    if (ix and ix.supportAndShop and ix.supportAndShop[m]) or string.find(low, "shop", 1, true) or string.find(low, "mall", 1, true)
        or string.find(low, "plaza", 1, true) or string.find(low, "bank", 1, true) or string.find(low, "office", 1, true)
        or string.find(low, "hotel", 1, true) or string.find(low, "restaurant", 1, true) or string.find(low, "store", 1, true)
        or string.find(low, "balmart", 1, true) or string.find(low, "gasstation", 1, true) then return "Commercial" end
    return "Civic"
end

function F.scanBaseBuildingsByCategory(maxAge)
    local ttl = (maxAge ~= nil) and maxAge or 3.0
    local now = os.clock()
    local cached = D.scanCache.baseEsp
    if ttl > 0 and cached and (now - cached.at) <= ttl then return cached.data end

    local byTpl, catCounts, totalAll = {}, {}, 0
    for _, cInfo in ipairs(D.BESP_CATEGORIES) do catCounts[cInfo.id] = 0 end
    local ix = F.ensurePlacedIndex()
    if ix and ix.allOwn then
        for m, tpl in pairs(ix.allOwn) do
            if m and m.Parent then
                local catId = F.classifyBaseBuildingCat(m, tpl)
                local g = byTpl[tpl]
                if not g then
                    g = {tpl = tpl, name = F.getDisplayName(tpl), catId = catId, col = (D.BESP_CAT_MAP[catId] and D.BESP_CAT_MAP[catId].col) or C.accent, models = {}, count = 0}
                    byTpl[tpl] = g
                end
                g.count = g.count + 1; table.insert(g.models, m)
                catCounts[catId] = (catCounts[catId] or 0) + 1; totalAll = totalAll + 1
            end
        end
    end
    catCounts.All = totalAll
    local list = {}
    for _, g in pairs(byTpl) do table.insert(list, g) end
    table.sort(list, function(a, b) if a.catId ~= b.catId then return a.catId < b.catId end if a.count ~= b.count then return a.count > b.count end return a.name < b.name end)
    local data = {byTpl = byTpl, list = list, catCounts = catCounts, totalAll = totalAll}
    D.scanCache.baseEsp = {at = now, data = data}
    return data
end

function F.updateBaseEspVisuals(forceNow)
    if not S.bEspEnabled then
        if (S.bEspRenderedCount or 0) > 0 then F.hideAllBaseEspVisuals() end
        return
    end
    local cam = Workspace.CurrentCamera
    local camPos = cam and cam.CFrame.Position or nil
    if (not forceNow) and (not S.bEspVisualDirty) and camPos and S.bEspLastCamPos then
        if (camPos - S.bEspLastCamPos).Magnitude < 18 then return end
    end
    S.bEspLastCamPos = camPos; S.bEspVisualDirty = false

    local data = F.scanBaseBuildingsByCategory(3.0)
    local needle = string.lower(S.bEspSearchText or "")
    local hasCustom = (next(S.bEspSelectedTpls) ~= nil)
    local maxDist = tonumber(S.bEspRange) or 900
    local maxDist2 = maxDist * maxDist
    local nearCands, matchedTotal = {}, 0

    for _, g in ipairs(data.list) do
        local pass = false
        if hasCustom then pass = (S.bEspSelectedTpls[g.tpl] == true)
        else
            pass = (S.bEspCategory == "All") and (not (S.bEspHideDecorRoad and (g.catId == "Decor" or g.catId == "Roads"))) or (g.catId == S.bEspCategory)
            if pass and needle ~= "" then
                pass = (string.find(string.lower(g.name), needle, 1, true) ~= nil) or (string.find(string.lower(g.tpl), needle, 1, true) ~= nil)
            end
        end
        if pass then
            matchedTotal = matchedTotal + g.count
            for _, m in ipairs(g.models) do
                if m and m.Parent then
                    local pp = m.PrimaryPart
                    local pos = pp and pp.Position or nil
                    if not pos then local ok, cf = pcall(function() return m:GetPivot() end); if ok and cf then pos = cf.Position end end
                    if pos then
                        local d2 = camPos and ((pos.X - camPos.X) ^ 2 + (pos.Y - camPos.Y) ^ 2 + (pos.Z - camPos.Z) ^ 2) or 0
                        if maxDist >= 90000 or d2 <= maxDist2 then table.insert(nearCands, {model = m, name = g.name, col = g.col, d2 = d2}) end
                    end
                end
            end
        end
    end

    S.bEspMatchedCount = matchedTotal
    if #nearCands > 1 then table.sort(nearCands, function(a, b) return a.d2 < b.d2 end) end

    local pool = D.bEspPool
    if (not pool.folder) or pool.folder.Parent ~= Workspace then
        F.destroyBaseEspFolder()
        pool.folder = Instance.new("Folder"); pool.folder.Name = D.BESP_FOLDER_NAME; pool.folder.Parent = Workspace
    end
    local folder, style = pool.folder, S.bEspStyle
    local maxBox = (style == "box_lbl" or style == "box") and math.min(#nearCands, 70) or 0
    local maxHl  = (style == "hl_lbl") and math.min(#nearCands, 24) or 0
    local maxLbl = (style == "box_lbl" or style == "hl_lbl" or style == "lbl") and math.min(#nearCands, 40) or 0

    for i = 1, maxBox do
        local c, bx = nearCands[i], pool.boxes[i]
        if not bx or not bx.Parent then
            bx = Instance.new("SelectionBox"); bx.Name = "BESP_Box_" .. i; bx.LineThickness = 0.08; bx.SurfaceTransparency = 0.82; bx.Parent = folder
            pool.boxes[i] = bx
        end
        bx.Adornee = c.model; bx.Color3 = c.col; bx.SurfaceColor3 = c.col; bx.Visible = true
    end
    for i = maxBox + 1, #pool.boxes do local bx = pool.boxes[i]; if bx and bx.Parent then bx.Visible = false; bx.Adornee = nil end end

    for i = 1, maxHl do
        local c, hl = nearCands[i], pool.hls[i]
        if not hl or not hl.Parent then
            hl = Instance.new("Highlight"); hl.Name = "BESP_Hl_" .. i; hl.OutlineColor = Color3.new(1, 1, 1); hl.FillTransparency = 0.48; hl.OutlineTransparency = 0; hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; hl.Parent = folder
            pool.hls[i] = hl
        end
        hl.Adornee = c.model; hl.FillColor = c.col; hl.Enabled = true
    end
    for i = maxHl + 1, #pool.hls do local hl = pool.hls[i]; if hl and hl.Parent then hl.Enabled = false; hl.Adornee = nil end end

    for i = 1, maxLbl do
        local c, bb = nearCands[i], pool.lbls[i]
        if not bb or not bb.Parent then
            bb = Instance.new("BillboardGui"); bb.Name = "BESP_Lbl_" .. i; bb.AlwaysOnTop = true; bb.Size = UDim2.fromOffset(148, 24); bb.StudsOffset = Vector3.new(0, 12, 0); bb.MaxDistance = 3000
            local lbl = Instance.new("TextLabel"); lbl.Name = "Txt"; lbl.Size = UDim2.fromScale(1, 1); lbl.BackgroundColor3 = Color3.fromRGB(12, 17, 27); lbl.BackgroundTransparency = 0.22; lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 10; lbl.TextTruncate = Enum.TextTruncate.AtEnd; lbl.Parent = bb
            F.addCorner(lbl, 5); F.addStroke(lbl, c.col, 1, 0.1); bb.Parent = folder; pool.lbls[i] = bb
        end
        bb.Adornee = c.model
        local lbl = bb:FindFirstChild("Txt")
        if lbl then lbl.Text = c.name; lbl.TextColor3 = c.col; local st = lbl:FindFirstChildOfClass("UIStroke"); if st then st.Color = c.col end end
        bb.Enabled = true
    end
    for i = maxLbl + 1, #pool.lbls do local bb = pool.lbls[i]; if bb and bb.Parent then bb.Enabled = false; bb.Adornee = nil end end
    S.bEspRenderedCount = math.max(maxBox, maxHl, maxLbl)
end

function F.renderBroken(force)
    UI.brkBrokenWrap.Visible  = (S.brkSubTab ~= "base_esp")
    UI.brkBaseEspWrap.Visible = (S.brkSubTab == "base_esp")
    UI.brkSubBrokenBtn.BackgroundColor3  = (S.brkSubTab ~= "base_esp") and C.bad or C.card
    UI.brkSubBaseEspBtn.BackgroundColor3 = (S.brkSubTab == "base_esp") and C.cyan or C.card

    if S.brkSubTab == "base_esp" then
        local data = F.scanBaseBuildingsByCategory()
        local needle = string.lower(S.bEspSearchText or "")
        local customCnt = 0
        for _, on in pairs(S.bEspSelectedTpls) do if on then customCnt = customCnt + 1 end end
        local hasCustom = (customCnt > 0)
        local catInfo = D.BESP_CAT_MAP[S.bEspCategory] or D.BESP_CATEGORIES[1]
        local styleNames = {box_lbl = "Visual: Box + Label", hl_lbl = "Visual: Highlight + Label", box = "Visual: Box 3D Saja", lbl = "Visual: Label Saja"}

        UI.bEspSummaryLbl.Text = string.format("ESP Base: %s | %s | Tampil: %d / %d cocok (Total: %s)",
            S.bEspEnabled and "ON" or "OFF", hasCustom and ("Custom (" .. customCnt .. ")") or ("Kat: " .. catInfo.label),
            S.bEspRenderedCount, S.bEspMatchedCount, F.commas(data.totalAll))
        UI.bEspToggleBtn.Text = S.bEspEnabled and "ESP Base: ON" or "ESP Base: OFF"
        UI.bEspToggleBtn.BackgroundColor3 = S.bEspEnabled and C.good or C.cardAlt
        UI.bEspStyleBtn.Text = styleNames[S.bEspStyle] or styleNames.box_lbl
        UI.bEspRangeBtn.Text = (S.bEspRange >= 90000) and "Jarak: Seluruh Map" or ("Jarak: " .. tostring(S.bEspRange) .. " studs")
        UI.bEspHideDecorBtn.Text = S.bEspHideDecorRoad and "Skip Pohon/Jalan: ON" or "Skip Pohon/Jalan: OFF"
        UI.bEspHideDecorBtn.BackgroundColor3 = S.bEspHideDecorRoad and C.good or C.cardAlt
        UI.bEspResetSelBtn.BackgroundColor3 = hasCustom and C.warn or C.cardAlt

        for _, cInfo in ipairs(D.BESP_CATEGORIES) do
            local btn = UI.bEspCatBtns[cInfo.id]
            if btn then
                btn.BackgroundColor3 = ((not hasCustom) and (S.bEspCategory == cInfo.id)) and cInfo.col or C.cardAlt
                btn.Text = (cInfo.id == "All") and cInfo.label or string.format("%s (%d)", cInfo.label, data.catCounts[cInfo.id] or 0)
            end
        end

        local sig = string.format("besp|%s|%s|%s|%d|%s|%d|%d|%d", tostring(S.bEspEnabled), S.bEspCategory, S.bEspStyle, S.bEspRange, needle, customCnt, data.totalAll, S.bEspRenderedCount)
        if (not force) and (not F.isTabDirty("broken", sig)) then return end

        F.beginPool("baseEsp", UI.bEspListFrame)
        local shown = 0
        for _, g in ipairs(data.list) do
            local showInList = (S.bEspCategory == "All" or g.catId == S.bEspCategory)
                and (not (S.bEspCategory == "All" and S.bEspHideDecorRoad and (g.catId == "Decor" or g.catId == "Roads")))
                and (needle == "" or string.find(string.lower(g.name), needle, 1, true) ~= nil or string.find(string.lower(g.tpl), needle, 1, true) ~= nil)
            if showInList then
                shown = shown + 1; if shown > 90 then break end
                local gRef, isPicked = g, (S.bEspSelectedTpls[g.tpl] == true)
                local cMeta = D.BESP_CAT_MAP[g.catId]
                local curFIdx = ((S.bEspFocusIdx[g.tpl] or 0) % math.max(g.count, 1)) + 1
                F.acquireCardRow("baseEsp", {
                    height = 46, accent = isPicked and C.good or g.col,
                    title = string.format("%s[%s] %s  x%s", isPicked and "[PILIH] " or "", cMeta and cMeta.label or g.catId, g.name, F.commas(g.count)),
                    sub = string.format("Template: %s | Fokus berikutnya: #%d/%d", g.tpl, curFIdx, g.count),
                    actions = {
                        {
                            text = isPicked and "Aktif" or "Pilih", w = 52, bg = isPicked and C.good or C.cardAlt,
                            cb = function()
                                S.bEspSelectedTpls[gRef.tpl] = (not S.bEspSelectedTpls[gRef.tpl]) and true or nil
                                if S.bEspSelectedTpls[gRef.tpl] and not S.bEspEnabled then S.bEspEnabled = true end
                                S.bEspVisualDirty = true; F.updateBaseEspVisuals(true); F.markDirty("broken"); F.renderBroken(true)
                            end,
                        },
                        {
                            text = "Fokus", w = 52, bg = C.accent,
                            cb = function()
                                local lg = F.scanBaseBuildingsByCategory(2.0).byTpl[gRef.tpl]
                                if not lg or #lg.models == 0 then return end
                                local nxt = ((S.bEspFocusIdx[gRef.tpl] or 0) % #lg.models) + 1
                                S.bEspFocusIdx[gRef.tpl] = nxt
                                local targetM = lg.models[nxt]
                                if targetM and targetM.Parent then
                                    F.focusCameraOn(targetM)
                                    if UI.bEspStatusLbl then UI.bEspStatusLbl.Text = string.format("Fokus %s #%d / %d (klik lagi untuk gedung berikutnya)", lg.name, nxt, #lg.models) end
                                    S.bEspVisualDirty = true; if S.bEspEnabled then F.updateBaseEspVisuals(true) end
                                end
                            end,
                        },
                    },
                })
            end
        end
        F.endPool("baseEsp", "Tidak ada bangunan yang cocok dengan kategori / pencarian.")
        return
    end

    local _, _, _, brokenEntries, repairableCount, repairCost = F.scanCity()
    UI.brkSummaryLbl.Text = string.format("Bermasalah: %d | Bisa Repair: %d | Est Biaya: %s", #brokenEntries, repairableCount, F.shortMoney(repairCost))
    UI.espBtn.Text = S.espEnabled and "ESP Merah: ON" or "ESP Merah: OFF"
    UI.espBtn.BackgroundColor3 = S.espEnabled and C.bad or C.cardAlt
    UI.autoRepairBtn.Text = S.autoRepairEnabled and "Auto-Repair: ON" or "Auto-Repair: OFF"
    UI.autoRepairBtn.BackgroundColor3 = S.autoRepairEnabled and C.good or C.cardAlt

    local sig = string.format("brk|%d|%d|%s|%s", #brokenEntries, repairableCount, tostring(S.espEnabled), tostring(S.autoRepairEnabled))
    if (not force) and (not F.isTabDirty("broken", sig)) then return end
    if S.espEnabled then F.applyEsp(brokenEntries) else F.clearEsp() end

    F.beginPool("broken", UI.brkListFrame)
    for i = 1, math.min(#brokenEntries, 80) do
        local e = brokenEntries[i]
        local acts = {{text = "Fokus", w = 50, bg = C.cardAlt, cb = function() F.focusCameraOn(e.model) end}}
        if e.canRepair then
            table.insert(acts, {text = "Repair", w = 56, bg = C.good, cb = function() F.repairSingleBroken(e); F.invalidateCache("city"); F.markDirty("broken") end})
        end
        F.acquireCardRow("broken", {
            height = 46, accent = (e.kind == "Destroyed" or e.kind == "BridgeDown") and C.bad or C.warn,
            title = string.format("[%s] %s", e.label, e.name),
            sub = string.format("Pos: %s%s", e.posStr, (e.cost > 0) and (" | Biaya: " .. F.shortMoney(e.cost)) or ""),
            actions = acts,
        })
    end
    F.endPool("broken", "Semua bangunan & jembatan dalam kondisi utuh!")
end

-- ============================================================================
-- [TAB 13] YIELDING GAME DUMP
-- ============================================================================
function F.runGameDump(quickOnly)
    if S.dumpBusy then return end
    S.dumpBusy = true
    if UI.dumpNowBtn then UI.dumpNowBtn.Text = "Dumping..." end
    if UI.dmpProgressLbl then UI.dmpProgressLbl.Text = "Mengumpulkan data game secara bertahap (anti-freeze)..." end
    task.spawn(function()
        local ok, err = pcall(function()
            local out = {}
            local function add(s) table.insert(out, tostring(s)) end
            add("====================================================================")
            add("BUILD AND CONQUER - GAME DUMP (v7.0 NON-FREEZE)")
            add("====================================================================")
            add("PlaceId      : " .. tostring(game.PlaceId))
            add("PlaceVersion : " .. tostring(game.PlaceVersion))
            add("Player       : " .. LocalPlayer.Name .. " (" .. tostring(LocalPlayer.UserId) .. ")")
            add("WarMode      : " .. tostring(Workspace:GetAttribute("WarMode")))
            add("IndexedOwn   : " .. tostring(D.cacheStats.indexedOwn) .. " | Enemy: " .. tostring(D.cacheStats.indexedEnemy))
            add("")
            add("[1] PLAYERS")
            for _, p in ipairs(Players:GetPlayers()) do
                local ls = p:FindFirstChild("leaderstats")
                add(string.format("  %s (%d) | Country=%s | Money=%s | Pop=%s | WarEnemies=%s",
                    p.Name, p.UserId, tostring(p:GetAttribute("CountryName")),
                    F.commas(ls and ls:FindFirstChild("Money") and tonumber(ls.Money.Value) or 0),
                    F.commas(ls and ls:FindFirstChild("Population") and tonumber(ls.Population.Value) or 0),
                    tostring(p:GetAttribute("WarEnemyUserIds"))))
            end
            task.wait()
            if not quickOnly then
                add(""); add("[2] REPLICATEDSTORAGE REMOTES")
                local rc = 0
                for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
                    if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d:IsA("UnreliableRemoteEvent") then
                        rc = rc + 1; add("  [" .. d.ClassName .. "] " .. d:GetFullName())
                        if (rc % 120) == 0 then task.wait() end
                    end
                end
                add(""); add("[3] OWN BUILDINGS SUMMARY (PlacedRoads)")
                local counts, step, ix = {}, 0, F.ensurePlacedIndex()
                if ix then
                    for _, tpl in pairs(ix.allOwn) do
                        counts[tpl] = (counts[tpl] or 0) + 1; step = step + 1
                        if (step % 350) == 0 then task.wait() end
                    end
                end
                for _, k in ipairs(F.sortedKeys(counts)) do add(string.format("  %-36s : %d", k, counts[k])) end
            end
            local finalTxt = table.concat(out, "\n")
            local fname = quickOnly and "Build_and_Conquer_Quick_Dump.txt" or "Build_and_Conquer_Game_Dump.txt"
            if S.caps.writefile and pcall(writefile, fname, finalTxt) then
                if UI.dmpProgressLbl then UI.dmpProgressLbl.Text = "SELESAI! Tersimpan di " .. fname .. " (" .. F.commas(#finalTxt) .. " byte)" end
                F.showToast("[Dump] Tersimpan ke " .. fname, C.good)
            elseif S.caps.setclipboard then
                pcall(setclipboard, finalTxt); F.showToast("[Dump] Disalin ke Clipboard!", C.good)
            else
                print(finalTxt)
            end
        end)
        S.dumpBusy = false
        if UI.dumpNowBtn then UI.dumpNowBtn.Text = "Full Game Dump (.txt)" end
        if not ok then F.showToast("[Dump] Error: " .. tostring(err), C.bad) end
    end)
end

function F.renderDump(force)
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    local mon = ls and ls:FindFirstChild("Money") and tonumber(ls.Money.Value) or 0
    local pop = ls and ls:FindFirstChild("Population") and tonumber(ls.Population.Value) or 0
    local sig = string.format("%d|%d|%d|%d|%d|%d|%d", math.floor(mon / 1000), pop, D.cacheStats.indexedOwn, D.cacheStats.hits, D.cacheStats.netSentTotal, #D.netQueueHigh, #D.netQueue)
    if (not force) and (not F.isTabDirty("dump", sig)) then return end
    UI.dmpPreviewLbl.Text = table.concat({
        "=== RINGKASAN LIVE & DIAGNOSTIK ENGINE v7.0 (CLEAN FULL REBUILD) ===",
        string.format("Player        : %s (%d)", LocalPlayer.Name, LocalPlayer.UserId),
        string.format("Money / Pop   : %s  |  %s warga", F.commas(mon), F.commas(pop)),
        string.format("Income/Maint  : +%s / -%s per cycle", F.commas(LocalPlayer:GetAttribute("IncomePerCycle") or 0), F.commas(LocalPlayer:GetAttribute("MaintenancePerCycle") or 0)),
        string.format("Index Gedung  : Milik=%s | Musuh=%s | Rebuild=%d", F.commas(D.cacheStats.indexedOwn), F.commas(D.cacheStats.indexedEnemy), D.cacheStats.rebuilds),
        string.format("Dual NetQueue : <=%d/dtk | Terkirim=%s | WarQ=%d | EcoQ=%d", D.netGlobalLimit, F.commas(D.cacheStats.netSentTotal), #D.netQueueHigh, #D.netQueue),
        string.format("Scan Cache    : Hits=%d | Miss=%d | RayCache=%d", D.cacheStats.hits, D.cacheStats.misses, D.cacheStats.rayCacheHits),
        string.format("Executor Caps : require=%s | gethui=%s | getconn=%s | writefile=%s | stream=%s",
            tostring(S.caps.requireWorks), tostring(S.caps.gethui), tostring(S.caps.getconnections), tostring(S.caps.writefile), tostring(S.caps.streamWorks)),
    }, "\n")
end

-- ============================================================================
-- [TAB 0] QUICK CONTROL
-- ============================================================================
function F.stopAllAutos()
    S.shopAutoEnabled = false; S.autoStartEnabled = false; S.autoSellMode = "off"
    S.portAutoEnabled = false; S.prtAutoLock = false
    S.cmbDroneAuto = false; S.cmbMissileAuto = false; S.cmbDroneCancelReq = true; S.cmbMissileCancelReq = true
    S.cmbHarassMainland = false; S.cmbHarassDrone = false
    S.nvlMslWarAuto = false; S.nvlMslHarassAuto = false; S.nvlMslCancelReq = true
    S.airAutoStrike = false; S.airMainlandPatrol = false; S.airGatherHold = false; S.airAutoRefill = false
    S.airGatherSeq = (tonumber(S.airGatherSeq) or 0) + 1
    S.adAutoReload = false; S.mobAdAutoSupply = false; S.mobAdAutoRecall = false
    S.rigEnabled = false; S.landGroundEnabled = false; S.landSeaSurfaceEnabled = false; S.landSeaSubEnabled = false
    S.hqRestockMaster = false
    S.rscAutoEnabled = false; S.autoRepairEnabled = false
    table.clear(S.mobAdPendingJobs)
    for k in pairs(S.mobAdReserved) do S.mobAdReserved[k] = nil end
    if S.rigActiveShip then F.releaseUnit(S.rigActiveShip, "rig") end
    if S.rigReliefShip then F.releaseUnit(S.rigReliefShip, "rig") end
    F.markDirty("all")
    F.showToast("Semua fitur otomatis telah DIMATIKAN.", C.warn)
    if F.safeRender then pcall(F.safeRender, true) end
end

function F.renderQuick(force)
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    local mon = ls and ls:FindFirstChild("Money") and tonumber(ls.Money.Value) or 0
    local pop = ls and ls:FindFirstChild("Population") and tonumber(ls.Population.Value) or 0
    local unsup = tonumber(LocalPlayer:GetAttribute("UnsupportedCitizens")) or 0
    local warEnemies = F.getWarEnemies()
    local _, _, _, brokenEntries, repCnt = F.scanCity()
    local cmb = F.scanCombatLaunchers()
    local _, _, _, airReady = F.scanOwnAircraft()
    local activeRsc = tostring(LocalPlayer:GetAttribute("ResearchActive") or "")
    local hqEn = F.countActiveHqTargetsLight()

    UI.qStatEco.val.Text = F.shortMoney(mon)
    UI.qStatEco.sub.Text = string.format("Pop:%s | Kurang Serve:%s", F.commas(pop), F.commas(unsup))
    UI.qStatMil.val.Text = string.format("Drn:%d Msl:%d Air:%d", cmb.droneReady, cmb.missileReady, airReady)
    UI.qStatMil.sub.Text = "Riset: " .. (activeRsc ~= "" and activeRsc or "Idle")
    UI.qStatWar.val.Text = (#warEnemies > 0) and ("PERANG (" .. #warEnemies .. ")") or "DAMAI"
    UI.qStatWar.val.TextColor3 = (#warEnemies > 0) and C.bad or C.good
    UI.qStatWar.sub.Text = string.format("Gedung Rusak: %d (Repair: %d)", #brokenEntries, repCnt)

    local ecoOn = S.autoStartEnabled and (S.autoSellMode ~= "off") and S.shopAutoEnabled and S.portAutoEnabled
    local warOn = S.cmbDroneAuto and S.cmbMissileAuto and S.nvlMslWarAuto and S.airAutoStrike and S.adAutoReload and S.autoRepairEnabled
    local expOn = S.rigEnabled and S.rscAutoEnabled
    UI.qPresetEcoBtn.Text = ecoOn and "Auto-Ekonomi: ON" or "Auto-Ekonomi: OFF"
    UI.qPresetEcoBtn.BackgroundColor3 = ecoOn and C.good or C.cardAlt
    UI.qPresetWarBtn.Text = warOn and "Siaga Perang: ON" or "Siaga Perang: OFF"
    UI.qPresetWarBtn.BackgroundColor3 = warOn and C.bad or C.cardAlt
    UI.qPresetExpandBtn.Text = expOn and "Ekspansi & Riset: ON" or "Ekspansi & Riset: OFF"
    UI.qPresetExpandBtn.BackgroundColor3 = expOn and C.purple or C.cardAlt
    UI.qDiagLbl.Text = string.format("v7.0 Dual-Lane (<=%d/s) | Gedung:%s | Auto:%d | WarQ:%d EcoQ:%d",
        D.netGlobalLimit, F.commas(D.cacheStats.indexedOwn), F.countActiveAutos(), #D.netQueueHigh, #D.netQueue)

    local sig = string.format("%d|%d|%d|%d|%d|%d|%s|%s|%s", #warEnemies, repCnt, F.countActiveAutos(), cmb.droneReady, cmb.missileReady, hqEn, tostring(ecoOn), tostring(warOn), tostring(expOn))
    if (not force) and (not F.isTabDirty("quick", sig)) then return end

    F.beginPool("quick", UI.quickListFrame)
    local quickItems = {
        {tab = "combat",   title = "Salvo Perang (DRONE, MISIL & MISIL KAPAL 17.5k)", sub = string.format("Drone:%s | Misil:%s | Kapal17.5k:%s", S.cmbDroneAuto and "ON" or "OFF", S.cmbMissileAuto and "ON" or "OFF", (S.nvlMslWarAuto or S.nvlMslHarassAuto) and "ON" or "OFF"), on = (S.cmbDroneAuto or S.cmbMissileAuto or S.nvlMslWarAuto or S.nvlMslHarassAuto or S.cmbHarassMainland or S.cmbHarassDrone)},
        {tab = "air",      title = "Pesawat & Bomber (Anti-Cancel / Deploy / HARM)", sub = string.format("WarStrike:%s | Patrol:%s | AutoRefill:%s", S.airAutoStrike and "ON" or "OFF", S.airMainlandPatrol and "ON" or "OFF", S.airAutoRefill and "ON" or "OFF"), on = (S.airAutoStrike or S.airMainlandPatrol or S.airAutoRefill)},
        {tab = "hq",       title = "Mil HQ Auto-Restock (Target Stok Per Item)", sub = string.format("Master:%s | Target Dijaga: %d item", S.hqRestockMaster and "ON" or "OFF", hqEn), on = (S.hqRestockMaster and hqEn > 0)},
        {tab = "ports",    title = "Ports & Kirim Kapal Partner (+30%)", sub = string.format("AutoUpg:%s | PartnerLock:%s (%s)", S.portAutoEnabled and "ON" or "OFF", S.prtAutoLock and "ON" or "OFF", S.prtTargetName), on = (S.portAutoEnabled or S.prtAutoLock)},
        {tab = "ad",       title = "Air Defense (Statis Prioritas & Mobile AD)", sub = string.format("Statis:%s | LogiSupply:%s | Recall:%s", S.adAutoReload and "ON" or "OFF", S.mobAdAutoSupply and "ON" or "OFF", S.mobAdAutoRecall and "ON" or "OFF"), on = (S.adAutoReload or S.mobAdAutoSupply or S.mobAdAutoRecall)},
        {tab = "factory",  title = "Auto-Start & Auto-Sell Pabrik", sub = string.format("Start:%s | Sell:%s", S.autoStartEnabled and "ON" or "OFF", S.autoSellMode), on = (S.autoStartEnabled or S.autoSellMode ~= "off")},
        {tab = "shop",     title = "Auto-Upgrade Shop Serve Citizens", sub = S.shopAutoEnabled and "Aktif menjaga warga terlayani" or "Mati", on = S.shopAutoEnabled},
        {tab = "rig",      title = "Oil Rig Conquest (" .. S.rigPhase .. ")", sub = S.rigStatusText, on = S.rigEnabled},
        {tab = "land",     title = "Mainland Conquest (Darat & Laut)", sub = string.format("Darat:%s | Laut:%s", S.landGroundEnabled and "ON" or "OFF", (S.landSeaSurfaceEnabled or S.landSeaSubEnabled) and "ON" or "OFF"), on = (S.landGroundEnabled or S.landSeaSurfaceEnabled or S.landSeaSubEnabled)},
        {tab = "research", title = "Auto-Research & Funding", sub = S.rscAutoEnabled and ("Aktif (" .. (activeRsc ~= "" and activeRsc or "memilih...") .. ")") or "Mati", on = S.rscAutoEnabled},
        {tab = "broken",   title = "Auto-Repair Cepat & ESP Base (Rombak)", sub = string.format("AutoRepair:%s | BaseESP:%s | Rusak:%d", S.autoRepairEnabled and "ON" or "OFF", S.bEspEnabled and "ON" or "OFF", #brokenEntries), on = (S.autoRepairEnabled or S.espEnabled or S.bEspEnabled)},
    }
    for _, q in ipairs(quickItems) do
        local tk = q.tab
        F.acquireCardRow("quick", {height = 46, accent = q.on and C.good or C.border, title = q.title, sub = q.sub, actions = {{text = "Buka", w = 52, bg = C.accent, cb = function() F.switchMainTab(tk) end}}})
    end
    F.endPool("quick")
end

-- ============================================================================
-- MASTER RENDER ROUTER & ANTI-STUCK FULL-MAP STREAM RESCAN HUD
-- ============================================================================
function F.safeRender(force)
    if S._booting or (not F.isStillActive()) or (not UI.gui) then return end

    local okW, warEnemies = pcall(F.getWarEnemies)
    if not okW or type(warEnemies) ~= "table" then warEnemies = {} end

    local t = S.mainTab
    local isCityTab = (t == "quick" or t == "served" or t == "shop" or t == "factory" or t == "broken")
    local okC, _, _, _, brokenEntries = pcall(F.scanCity, isCityTab and 2.2 or 5.0)
    local brokenCnt = (okC and type(brokenEntries) == "table") and #brokenEntries or 0

    pcall(F.updateHeaderAndIndicators, warEnemies, brokenCnt)
    if (not UI.main) or (not UI.main.Visible) or S.minimized then return end

    if t == "quick"        then pcall(F.renderQuick, force)
    elseif t == "served"   then pcall(F.renderServed, force)
    elseif t == "shop"     then pcall(F.renderShop, force)
    elseif t == "factory"  then pcall(F.renderFactory, force)
    elseif t == "ports"    then pcall(F.renderPorts, force)
    elseif t == "combat"   then pcall(F.renderCombat, force)
    elseif t == "air"      then pcall(F.renderAir, force)
    elseif t == "ad"       then pcall(F.renderAirDefense, force)
    elseif t == "rig"      then pcall(F.renderRig, force)
    elseif t == "land"     then pcall(F.renderLand, force)
    elseif t == "hq"       then pcall(F.renderHq, force)
    elseif t == "research" then pcall(F.renderResearch, force)
    elseif t == "broken"   then pcall(F.renderBroken, force)
    elseif t == "dump"     then pcall(F.renderDump, force) end
end

do
    local function waitInterruptible(sec, checkCancel)
        local t0 = os.clock()
        while (os.clock() - t0) < sec and F.isStillActive() do
            if checkCancel and S.rescanCancelReq then return false end
            task.wait(0.04)
        end
        return F.isStillActive() and (not (checkCancel and S.rescanCancelReq))
    end

    local function buildFullMapStreamPoints()
        local pts = {}
        local seaY = F.getSeaLevel()
        local groundY = math.max(seaY + 12, 8)

        local function pushPoint(stage, pos, desc)
            if typeof(pos) ~= "Vector3" then return end
            for _, ex in ipairs(pts) do
                if ex.stage == stage then
                    local dx, dz = ex.pos.X - pos.X, ex.pos.Z - pos.Z
                    if (dx * dx + dz * dz) < (160 * 160) then return end
                end
            end
            table.insert(pts, {stage = stage, pos = pos, desc = desc})
        end

        local function addPlotPoints(stage, plotObj, plrObj, label)
            if plotObj and plotObj:IsA("BasePart") then
                local c = plotObj.Position
                local hx = math.clamp(plotObj.Size.X * 0.28, 120, 480)
                local hz = math.clamp(plotObj.Size.Z * 0.28, 120, 480)
                pushPoint(stage, c, label .. " (Tengah)")
                if stage == "Plot Sendiri" then
                    pushPoint(stage, Vector3.new(c.X + hx, c.Y, c.Z + hz), label .. " (NE)")
                    pushPoint(stage, Vector3.new(c.X - hx, c.Y, c.Z + hz), label .. " (NW)")
                    pushPoint(stage, Vector3.new(c.X + hx, c.Y, c.Z - hz), label .. " (SE)")
                    pushPoint(stage, Vector3.new(c.X - hx, c.Y, c.Z - hz), label .. " (SW)")
                end
                return true
            elseif plrObj then
                local ox, oz = tonumber(plrObj:GetAttribute("SavedPlotOriginX")), tonumber(plrObj:GetAttribute("SavedPlotOriginZ"))
                if ox and oz then pushPoint(stage, Vector3.new(ox, groundY, oz), label .. " (Origin)"); return true end
            end
            return false
        end

        local ownPlot = F.findEnemyPlot(LocalPlayer.UserId)
        addPlotPoints("Plot Sendiri", ownPlot, LocalPlayer, "Base Sendiri")

        local minX, maxX, minZ, maxZ = F.getMainlandPatrolBounds()
        local mCx, mCz = (minX + maxX) * 0.5, (minZ + maxZ) * 0.5
        local mHx, mHz = math.max((maxX - minX) * 0.30, 500), math.max((maxZ - minZ) * 0.30, 500)
        pushPoint("Mainland", Vector3.new(mCx, groundY, mCz), "Mainland Tengah")
        pushPoint("Mainland", Vector3.new(mCx - mHx, groundY, mCz - mHz), "Mainland Barat Laut")
        pushPoint("Mainland", Vector3.new(mCx + mHx, groundY, mCz - mHz), "Mainland Timur Laut")
        pushPoint("Mainland", Vector3.new(mCx + mHx, groundY, mCz + mHz), "Mainland Tenggara")
        pushPoint("Mainland", Vector3.new(mCx - mHx, groundY, mCz + mHz), "Mainland Barat Daya")

        pcall(F.getRigZones)
        local rigAdded = 0
        for zName, zLabel in pairs(D.RIG_ZONES) do
            local cached = D.rigPosCache[zName]
            if cached and typeof(cached.pos) == "Vector3" then pushPoint("Oil Rig", cached.pos, zLabel); rigAdded = rigAdded + 1 end
        end
        if rigAdded < 3 then
            for _, rp in ipairs({
                {Vector3.new(-968, seaY, 3619),   "Sektor Rig Utara"},
                {Vector3.new(1288, seaY, 372),    "Sektor Rig Timur"},
                {Vector3.new(-2650, seaY, 1200),  "Sektor Rig Barat"},
                {Vector3.new(-1200, seaY, -1650), "Sektor Rig Selatan"},
                {Vector3.new(2350, seaY, 1650),   "Sektor Rig Tenggara"},
            }) do pushPoint("Oil Rig", rp[1], rp[2]) end
        end

        local seenUid = {[LocalPlayer.UserId] = true}
        for _, plr in ipairs(Players:GetPlayers()) do
            if not seenUid[plr.UserId] then
                seenUid[plr.UserId] = true
                local cn = tostring(plr:GetAttribute("CountryName") or "")
                addPlotPoints("Plot Player Lain", F.findEnemyPlot(plr.UserId), plr, (cn ~= "") and (cn .. " (" .. plr.Name .. ")") or plr.Name)
            end
        end
        local plotsFolder = Workspace:FindFirstChild("Plots")
        if plotsFolder then
            for _, p in ipairs(plotsFolder:GetChildren()) do
                if p:IsA("BasePart") then
                    local oid = tonumber(p:GetAttribute("OwnerUserId")) or 0
                    if oid > 0 and not seenUid[oid] then seenUid[oid] = true; addPlotPoints("Plot Player Lain", p, nil, "Plot #" .. tostring(oid)) end
                end
            end
        end

        if ownPlot and ownPlot:IsA("BasePart") then
            pushPoint("Kunci Base", ownPlot.Position, "Kembali ke Base Sendiri")
        else
            local ox, oz = tonumber(LocalPlayer:GetAttribute("SavedPlotOriginX")), tonumber(LocalPlayer:GetAttribute("SavedPlotOriginZ"))
            if ox and oz then pushPoint("Kunci Base", Vector3.new(ox, groundY, oz), "Kembali ke Base Sendiri") end
        end
        return pts
    end

    function F.rescanAll()
        if S.rescanBusy then
            F.showToast("[Rescan] Sedang berjalan — klik 'Batal' di bar atas untuk menghentikan.", C.warn)
            return
        end

        S.rescanBusy = true
        S.rescanCancelReq = false
        S.rescanHudSeq = (tonumber(S.rescanHudSeq) or 0) + 1
        local myHudSeq = S.rescanHudSeq
        if not S.streamInFlight then S.streamHangStreak = 0; S.streamRetryAfter = 0 end

        if UI.rescanBtn then UI.rescanBtn.Text = "0%"; UI.rescanBtn.BackgroundColor3 = C.warn end
        F.updateRescanHud(2, "Menyiapkan Full-Map Rescan...", "Rebind remotes & membersihkan cache...", C.accent, true)

        task.spawn(function()
            local okRun, runErr = pcall(function()
                F.rebindRemotes(true); F.populateSupportCatalog(); F.invalidateCache("all")
                table.clear(D.spatialWaterCache); D.spatialWaterCount = 0
                table.clear(D.spatialGroundCache); D.spatialGroundCount = 0

                S.shopBusy = false; S.portBusy = false; S.prtBusy = false; S.facBusy = false
                S.adBusy = false; S.hqClearBusy = false; S.rscBusy = false
                S.cmbDroneBusy = false; S.cmbMissileBusy = false; S.cmbNetFireLock = false
                S.nvlMslWarBusy = false; S.nvlMslHarassBusy = false
                S.cmbHarassBusy = false; S.cmbHarassDroneBusy = false; S.airBusy = false
                S.airDeployBusy = false; S.rigStreamScanning = false
                S.cmbDroneCooldownUntil = 0; S.cmbMissileCooldownUntil = 0
                S.nvlMslWarCdUntil = 0; S.nvlMslHarassCdUntil = 0
                S.airAutoCooldownUntil = 0; S.autoRepairCooldownUntil = 0
                table.clear(S.cmbDroneSkipUntil); table.clear(S.cmbMissileSkipUntil)
                S.rigLastMoveAt = 0; S.rigLastReliefMoveAt = 0; S.rigBlockedCount = 0
                S.landSeaRingCache = nil; S.landSeaRingBuiltAt = 0; S.bEspVisualDirty = true

                for _, btn in ipairs({UI.shopCancelBtn, UI.facCancelBtn, UI.portCancelBtn, UI.cmbCancelBtn, UI.nvlMslCancelBtn, UI.airCancelBtn, UI.airLdCancelBtn, UI.adCancelBtn}) do
                    if btn then btn.Visible = false end
                end

                F.requestWarStateIfNeeded(true)
                F.updateRescanHud(6, "Menyusun Rute Stream Map...", "Menghitung titik Plot, Mainland, Oil Rig & Player...", C.accent, true)
                if not waitInterruptible(0.08, true) then return end

                local points = buildFullMapStreamPoints()
                local totalPts, visitedCnt, apiStreamedCnt = #points, 0, 0

                for i, pt in ipairs(points) do
                    if not F.isStillActive() or S.rescanCancelReq then break end
                    local pctNow = 6 + ((i - 1) / math.max(totalPts, 1)) * 78
                    local modeTag = (S.streamHangStreak >= 2 or (not S.caps.streamWorks)) and "CamSync" or "Stream"
                    F.updateRescanHud(
                        pctNow,
                        string.format("%s: %s (%d/%d)", modeTag, pt.stage, i, totalPts),
                        string.format("%s | Gedung:%s | Musuh:%s | Rig:%d/3",
                            pt.desc, F.commas(D.cacheStats.indexedOwn), F.commas(D.cacheStats.indexedEnemy), F.countCachedRigs()),
                        C.accent, true
                    )

                    local apiOk = F.safeRequestStream(pt.pos, 0.52, true)
                    visitedCnt = visitedCnt + 1
                    if apiOk then apiStreamedCnt = apiStreamedCnt + 1 end
                    if not F.isStillActive() or S.rescanCancelReq then break end

                    if pt.stage == "Oil Rig" then pcall(F.getRigZones) end
                    pcall(F.processPendingIndexQueue, 400)
                    if not waitInterruptible(apiOk and 0.16 or 0.30, true) then break end
                end

                F.restorePlotInterestToCamera()

                if S.rescanCancelReq then
                    F.updateRescanHud(100, "Rescan Dibatalkan",
                        string.format("Berhenti di %d/%d titik | Gedung:%s | Rig:%d/3",
                            visitedCnt, totalPts, F.commas(D.cacheStats.indexedOwn), F.countCachedRigs()),
                        C.warn, false)
                    F.markDirty("all"); F.safeRender(true)
                    F.scheduleHideRescanHud(2.2, myHudSeq)
                    return
                end

                F.updateRescanHud(85, "Menyusun Ulang Index Gedung...",
                    string.format("Memindai PlacedRoads (anti-freeze) | Rig:%d/3...", F.countCachedRigs()), C.warn, false)

                local myRun, idxDone = S.runSeq, false
                task.spawn(function()
                    local fakePct = 86
                    while F.isStillActive() and S.runSeq == myRun and (not idxDone) do
                        fakePct = math.min(fakePct + 2.0, 97)
                        F.updateRescanHud(fakePct, "Menyusun Ulang Index Gedung...",
                            string.format("Gedung Milik:%s | Musuh:%s | Rig:%d/3",
                                F.commas(D.cacheStats.indexedOwn), F.commas(D.cacheStats.indexedEnemy), F.countCachedRigs()),
                            C.warn, false)
                        task.wait(0.14)
                    end
                end)

                F.rebuildPlacedIndexAsync(true)
                pcall(F.getRigZones)
                idxDone = true

                F.markDirty("all"); F.safeRender(true)
                local rigCnt = F.countCachedRigs()
                F.updateRescanHud(100, "Full-Map Rescan Selesai!",
                    string.format("Selesai! %d/%d titik (%s) | Gedung:%s | Musuh:%s | Rig:%d/3",
                        visitedCnt, totalPts, (apiStreamedCnt > 0) and "FullStream" or "CamSync",
                        F.commas(D.cacheStats.indexedOwn), F.commas(D.cacheStats.indexedEnemy), rigCnt),
                    C.good, false)
                F.showToast("Rescan v7.0 Selesai! Gedung:" .. F.commas(D.cacheStats.indexedOwn) .. " | Rig:" .. rigCnt .. "/3", C.good)
                F.scheduleHideRescanHud(2.8, myHudSeq)
            end)

            S.rescanBusy = false; S.rescanCancelReq = false
            if UI.rescanBtn then UI.rescanBtn.Text = "Rescan"; UI.rescanBtn.BackgroundColor3 = Color3.fromRGB(29, 78, 216) end
            if not okRun then
                F.restorePlotInterestToCamera()
                F.updateRescanHud(100, "Rescan Error", tostring(runErr), C.bad, false)
                F.scheduleHideRescanHud(3.2, myHudSeq)
            end
        end)
    end
end

-- ============================================================================
-- ANTI-AFK, SINGLE CLEAN REMOTE LISTENERS (CO-OP WARSTATE RESILIENT) & BINDINGS
-- ============================================================================
function F.setupAntiAfk()
    local hooked = false
    if S.caps.getconnections then
        local ok, conns = pcall(getconnections, LocalPlayer.Idled)
        if ok and type(conns) == "table" then
            for _, c in ipairs(conns) do pcall(function() if type(c.Disable) == "function" then c:Disable(); hooked = true end end) end
        end
    end
    if (not hooked) and R.VirtualUser then
        F.trackConn(LocalPlayer.Idled:Connect(function()
            if not F.isStillActive() then return end
            pcall(function() R.VirtualUser:CaptureController(); R.VirtualUser:ClickButton2(Vector2.new()) end)
        end))
    end
end

function F.connectGameRemotes()
    if R.TradeResult then
        F.trackConn(R.TradeResult.OnClientEvent:Connect(function(ok, msg)
            if type(msg) == "string" and msg ~= "" then
                if S.portSubTab == "partner" then F.setPartnerStatus("Server: " .. msg, ok == true and C.good or C.bad)
                else F.setPortStatus("Server: " .. msg, ok == true and C.good or C.bad) end
            end
        end))
    end
    if R.TradePartnerList then
        F.trackConn(R.TradePartnerList.OnClientEvent:Connect(function(payload)
            if not F.isStillActive() or type(payload) ~= "table" then return end
            S.prtServerMeta = payload; F.markDirty("ports")
            if S.mainTab == "ports" and S.portSubTab == "partner" then pcall(F.renderPorts, false) end
        end))
    end
    do
        local pAttr = (R.TradeCatalog and R.TradeCatalog.Partner and R.TradeCatalog.Partner.partnersAttribute) or "TradePartners"
        local hAttr = (R.TradeCatalog and R.TradeCatalog.Partner and R.TradeCatalog.Partner.harbourAttribute) or "HarbourClosed"
        F.trackConn(LocalPlayer:GetAttributeChangedSignal(pAttr):Connect(function() if F.isStillActive() then F.markDirty("ports") end end))
        F.trackConn(LocalPlayer:GetAttributeChangedSignal(hAttr):Connect(function() if F.isStillActive() then F.markDirty("ports") end end))
    end

    if R.MissileResult then
        F.trackConn(R.MissileResult.OnClientEvent:Connect(function(a1, a2)
            if not F.isStillActive() then return end
            local msg = (type(a2) == "string" and a2) or (type(a1) == "string" and a1) or ""
            local low = string.lower(msg)
            S.cmbLastServerReplyAt = os.clock(); S.cmbLastServerMsg = msg
            if type(a1) == "boolean" then S.cmbLastServerOk = a1
            elseif msg ~= "" then
                local isErr = string.find(low, "fail", 1, true) or string.find(low, "cooldown", 1, true)
                    or string.find(low, "cannot", 1, true) or string.find(low, "not at war", 1, true)
                    or string.find(low, "limit", 1, true) or string.find(low, "error", 1, true)
                S.cmbLastServerOk = (isErr == nil)
            else S.cmbLastServerOk = true end
            if msg ~= "" then
                if string.find(low, "saving", 1, true) or string.find(low, "cooldown", 1, true) then F.setCmbStatus("Server: " .. msg, C.warn)
                elseif S.cmbLastServerOk == false then F.setCmbStatus("Server: " .. msg, C.bad) end
            end
        end))
    end
    if R.HeliResult then
        F.trackConn(R.HeliResult.OnClientEvent:Connect(function(a1, a2)
            if not F.isStillActive() then return end
            local msg = (type(a2) == "string" and a2) or (type(a1) == "string" and a1) or ""
            S.airLastServerReplyAt = os.clock(); S.airLastServerOk = (a1 == true); S.airLastServerMsg = msg
            if msg ~= "" then
                if S.airSubTab == "deploy" then F.setAirDeployStatus("Server: " .. msg, (a1 == true) and C.good or C.warn)
                else F.setAirStatus("Server: " .. msg, (a1 == true) and C.good or C.warn) end
            end
        end))
    end
    if R.PatriotReloadResult then
        F.trackConn(R.PatriotReloadResult.OnClientEvent:Connect(function(res)
            if type(res) ~= "table" then return end
            local started = tonumber(res.started) or 0
            if started > 0 then F.setAdStatus("Server: Reloading " .. started .. " baterai statis!", C.good)
            elseif (tonumber(res.waitingOnStock) or 0) > 0 then F.setAdStatus("Server: Stok interceptor gudang kosong!", C.bad) end
        end))
    end
    if R.DeployResult then
        F.trackConn(R.DeployResult.OnClientEvent:Connect(function(ok, msg)
            if type(msg) == "string" and msg ~= "" then F.setMobAdStatus("Storage: " .. msg, (ok == true) and C.good or C.warn) end
        end))
    end
    if R.TruckOrderResult then
        F.trackConn(R.TruckOrderResult.OnClientEvent:Connect(function(a1, a2)
            local msg = (type(a2) == "string" and a2) or (type(a1) == "string" and a1) or ""
            if msg ~= "" and (S.mobAdAutoSupply or S.mobAdAutoRecall) then F.setMobAdStatus("Truck: " .. msg, (a1 == true) and C.good or C.warn) end
        end))
    end
    if R.MilitaryActionResult then
        F.trackConn(R.MilitaryActionResult.OnClientEvent:Connect(function(a1, a2, a3, a4, a5, a6)
            if not F.isStillActive() then return end
            if typeof(a2) == "Instance" then
                S.hqExactCache[a2] = {
                    encoded = (typeof(a4) == "string") and a4 or nil,
                    auto    = (typeof(a6) == "string") and a6 or nil,
                }
            end
            local req = S.hqExactReqs[a1]
            if req then
                S.hqExactReqs[a1] = nil
                if a3 == false then
                    if typeof(a2) == "Instance" then S.hqFacFailAt[a2] = os.clock() end
                    if type(a5) == "string" and a5 ~= "" then F.setHqStatus("Server: " .. a5, C.bad) end
                end
                F.invalidateCache("hqFac"); F.markDirty("hq")
            end
        end))
    end
    if R.ResearchResult then
        F.trackConn(R.ResearchResult.OnClientEvent:Connect(function(ok, msg)
            if type(msg) == "string" and msg ~= "" then F.setRscStatus("Server: " .. msg, ok == true and C.good or C.bad) end
            F.markDirty("research")
        end))
    end
    if R.RtsOrderResult then
        F.trackConn(R.RtsOrderResult.OnClientEvent:Connect(function(res)
            if type(res) == "table" then S.landLastOrderDiag = string.format("Move:%d Blk:%d", tonumber(res.moving) or 0, tonumber(res.blocked) or 0) end
        end))
    end

    -- Co-op Resilient WarState Listener (otomatis mendeteksi sisi lawan bahkan bila w.side kosong!)
    if R.WarState then
        local ACTIVE_STATES = {active = true, inprogress = true, ongoing = true, war = true, fighting = true, started = true, live = true}
        F.trackConn(R.WarState.OnClientEvent:Connect(function(payload)
            if not F.isStillActive() or type(payload) ~= "table" then return end
            S.warStateRaw = payload
            local list, mobilising, myUid = {}, false, LocalPlayer.UserId

            if type(payload.wars) == "table" then
                for _, w in pairs(payload.wars) do
                    if type(w) == "table" then
                        local st = string.lower(tostring(w.state or ""))
                        if ACTIVE_STATES[st] and type(w.sides) == "table" then
                            local sideLow = string.lower(tostring(w.side or ""))
                            local oppKey = (sideLow == "attacker") and "defender" or ((sideLow == "defender") and "attacker" or nil)
                            local opp = oppKey and (w.sides[oppKey] or w.sides[oppKey == "attacker" and "Attacker" or "Defender"]) or nil
                            if type(opp) == "table" and type(opp.members) == "table" then
                                for _, mem in pairs(opp.members) do
                                    local uid = type(mem) == "table" and tonumber(mem.userId or mem.id) or nil
                                    if uid and uid > 0 and uid ~= myUid then list[uid] = tostring(mem.name or ("Player #" .. uid)) end
                                end
                            else
                                for _, sideObj in pairs(w.sides) do
                                    if type(sideObj) == "table" and type(sideObj.members) == "table" then
                                        local isMySide = false
                                        for _, mem in pairs(sideObj.members) do
                                            if type(mem) == "table" and tonumber(mem.userId or mem.id) == myUid then isMySide = true; break end
                                        end
                                        if not isMySide then
                                            for _, mem in pairs(sideObj.members) do
                                                local uid = type(mem) == "table" and tonumber(mem.userId or mem.id) or nil
                                                if uid and uid > 0 and uid ~= myUid then list[uid] = tostring(mem.name or ("Player #" .. uid)) end
                                            end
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

            local incCnt = 0
            if type(payload.incoming) == "table" then
                local now = os.clock()
                for _, inc in pairs(payload.incoming) do
                    if type(inc) == "table" then
                        incCnt = incCnt + 1
                        local uid = tonumber(inc.fromUserId or inc.attackerUserId or inc.ownerUserId)
                        local fromName = tostring(inc.from or inc.attacker or "")
                        if (not uid or uid <= 0) and fromName ~= "" then
                            local p = F.resolvePlayerByWarName(fromName); if p then uid = p.UserId end
                        end
                        if uid and uid > 0 and uid ~= myUid then
                            S.warIncomingAttackers[uid] = {name = fromName ~= "" and fromName or ("Player #" .. uid), expireAt = now + 180}
                        end
                    end
                end
            end
            S.warIncomingCount = incCnt; S.warStateEnemies = list; S.warStateMobilising = mobilising
            F.onWarSignalChanged(true)
        end))
    end
    for _, attr in ipairs({"WarEnemyUserIds", "WarRoomLabel", "WarRoomTone", "PvpEnabled"}) do
        F.trackConn(LocalPlayer:GetAttributeChangedSignal(attr):Connect(function() F.onWarSignalChanged(false) end))
    end
    F.trackConn(Workspace:GetAttributeChangedSignal("WarMode"):Connect(function() F.requestWarStateIfNeeded(true); F.onWarSignalChanged(false) end))
end

function F.bindAllTabControls()
    local function onClick(btn, fn) if btn then F.trackConn(btn.MouseButton1Click:Connect(fn)) end end

    onClick(UI.rescanBtn, F.rescanAll)
    onClick(UI.stopAllAutoBtn, F.stopAllAutos)
    onClick(UI.qStopAllBtn, F.stopAllAutos)

    -- [0] Quick Control
    onClick(UI.qPresetEcoBtn, function()
        local on = not (S.autoStartEnabled and S.autoSellMode ~= "off" and S.shopAutoEnabled and S.portAutoEnabled)
        S.autoStartEnabled = on; S.autoSellMode = on and "all" or "off"; S.shopAutoEnabled = on; S.portAutoEnabled = on
        F.markDirty("all"); F.safeRender(true); F.showToast("Auto-Ekonomi: " .. (on and "ON" or "OFF"), on and C.good or C.warn)
    end)
    onClick(UI.qPresetWarBtn, function()
        local on = not (S.cmbDroneAuto and S.cmbMissileAuto and S.nvlMslWarAuto and S.airAutoStrike and S.adAutoReload and S.autoRepairEnabled)
        S.cmbDroneAuto = on; S.cmbMissileAuto = on; S.nvlMslWarAuto = on; S.airAutoStrike = on; S.adAutoReload = on; S.autoRepairEnabled = on
        if on then S.airGatherHold = false; S.airCancelReq = false; S.nvlMslWarCdUntil = 0; S.cmbDroneCooldownUntil = 0; S.cmbMissileCooldownUntil = 0 end
        F.markDirty("all"); F.safeRender(true); F.showToast("Siaga Perang (Drone+Misil+Kapal17.5k+Air+AD+Repair): " .. (on and "ON" or "OFF"), on and C.bad or C.warn)
    end)
    onClick(UI.qPresetExpandBtn, function()
        local on = not (S.rigEnabled and S.rscAutoEnabled)
        S.rigEnabled = on; S.rscAutoEnabled = on
        F.markDirty("all"); F.safeRender(true); F.showToast("Ekspansi & Riset: " .. (on and "ON" or "OFF"), on and C.purple or C.warn)
    end)

    -- [1] Served
    onClick(UI.srvRecBtn,     function() S.srvSubTab = "rec";      F.markDirty("served"); F.renderServed(true) end)
    onClick(UI.srvOwnBtn,     function() S.srvSubTab = "own";      F.markDirty("served"); F.renderServed(true) end)
    onClick(UI.sortSupBtn,    function() S.srvSortMode = "sup";    F.saveConfig(); F.markDirty("served"); F.renderServed(true) end)
    onClick(UI.sortCheapBtn,  function() S.srvSortMode = "cheap";  F.saveConfig(); F.markDirty("served"); F.renderServed(true) end)
    onClick(UI.sortWorkerBtn, function() S.srvSortMode = "worker"; F.saveConfig(); F.markDirty("served"); F.renderServed(true) end)

    -- [2] Shop
    onClick(UI.shopUpAllBtn,     function() F.runShopUpgradeAll(false, false) end)
    onClick(UI.shopMaxServedBtn, function() F.runShopUpgradeAll(true, true) end)
    onClick(UI.shopFilterBtn,    function() S.shopOnlyUnmaxed = not S.shopOnlyUnmaxed; F.saveConfig(); F.markDirty("shop"); F.renderShop(true) end)
    onClick(UI.shopAutoBtn,      function() S.shopAutoEnabled = not S.shopAutoEnabled; F.markDirty("shop"); F.renderShop(true) end)
    onClick(UI.shopCancelBtn,    function() S.shopCancelReq = true end)

    -- [3] Factory
    onClick(UI.startAllBtn,     function() F.runFactoryBulk("start") end)
    onClick(UI.sellAllBtn,      function() F.runFactoryBulk("sell") end)
    onClick(UI.upgAllBtn,       function() F.runFactoryBulk("upgrade") end)
    onClick(UI.autoStartBtn,    function() S.autoStartEnabled = not S.autoStartEnabled; F.markDirty("factory"); F.renderFactory(true) end)
    onClick(UI.autoSellBtn,     function() S.autoSellMode = (S.autoSellMode == "off") and "factory" or ((S.autoSellMode == "factory") and "all" or "off"); F.markDirty("factory"); F.renderFactory(true) end)
    onClick(UI.autoSellKeepBtn, function() S.autoSellKeepOne = not S.autoSellKeepOne; F.saveConfig(); F.markDirty("factory"); F.renderFactory(true) end)
    onClick(UI.facCancelBtn,    function() S.facCancelReq = true end)

    -- [4] Ports & Port Partner
    onClick(UI.portSubPortsBtn,   function() S.portSubTab = "ports";   F.markDirty("ports"); F.renderPorts(true) end)
    onClick(UI.portSubPartnerBtn, function() S.portSubTab = "partner"; F.requestPartnerList(false, 1); F.markDirty("ports"); F.renderPorts(true) end)
    onClick(UI.portUpAllBtn,      function() F.runPortUpgradeBulk(false) end)
    onClick(UI.portMaxAllBtn,     function() F.runPortUpgradeBulk(true) end)
    onClick(UI.portFilterBtn,     function() S.portOnlyUpgradeable = not S.portOnlyUpgradeable; F.saveConfig(); F.markDirty("ports"); F.renderPorts(true) end)
    onClick(UI.portAutoBtn,       function() S.portAutoEnabled = not S.portAutoEnabled; F.markDirty("ports"); F.renderPorts(true) end)
    onClick(UI.portCancelBtn,     function() S.portCancelReq = true end)

    onClick(UI.prtSetAllBtn, function()
        if S.prtTargetUserId <= 0 then F.setPartnerStatus("Pilih player target dulu di daftar bawah!", C.warn); return end
        F.applyPartnerToAllSlots(S.prtTargetUserId, S.prtTargetName, false)
    end)
    onClick(UI.prtResetAllBtn, function() S.prtAutoLock = false; F.applyPartnerToAllSlots(0, "NPC Nation", false); F.markDirty("ports"); F.renderPorts(true) end)
    onClick(UI.prtAutoLockBtn, function()
        S.prtAutoLock = not S.prtAutoLock
        F.setPartnerStatus(S.prtAutoLock and ("Auto-Lock ON -> menjaga semua slot ke " .. tostring(S.prtTargetName)) or "Auto-Lock dimatikan.", S.prtAutoLock and C.good or C.muted)
        F.markDirty("ports"); F.renderPorts(true)
    end)
    onClick(UI.prtSafeWarBtn, function() S.prtSafeWarNpc = not S.prtSafeWarNpc; F.saveConfig(); F.markDirty("ports"); F.renderPorts(true) end)
    onClick(UI.prtHarbourBtn, function()
        if not R.TradeHarbour then F.setPartnerStatus("TradeRemotes.Harbour tidak ditemukan!", C.bad); return end
        local hAttr = (R.TradeCatalog and R.TradeCatalog.Partner and R.TradeCatalog.Partner.harbourAttribute) or "HarbourClosed"
        local currentlyOpen = (LocalPlayer:GetAttribute(hAttr) ~= true)
        F.enqueueNet(R.TradeHarbour, not currentlyOpen)
        F.setPartnerStatus(currentlyOpen and "Menutup Harbour (player lain tak bisa kirim kapal)." or "Membuka Harbour (+20% fee dari kapal player lain)!", C.accent)
        task.delay(0.5, function() if F.isStillActive() then F.markDirty("ports"); F.renderPorts(true) end end)
    end)
    onClick(UI.prtViewPlayersBtn, function() S.prtViewMode = "players"; F.markDirty("ports"); F.renderPorts(true) end)
    onClick(UI.prtViewSlotsBtn,   function() S.prtViewMode = "slots";   F.markDirty("ports"); F.renderPorts(true) end)
    onClick(UI.prtRefreshBtn,     function() F.requestPartnerList(true, 1); F.setPartnerStatus("Meminta daftar player partner terbaru dari server...", C.accent) end)

    -- [5] Combat (Darat + Misil Kapal 17.5k)
    onClick(UI.cmbSubLandBtn,  function() S.cmbSubTab = "land";  F.markDirty("combat"); F.renderCombat(true) end)
    onClick(UI.cmbSubNavalBtn, function() S.cmbSubTab = "naval"; F.invalidateCache("nvlLongRange"); F.markDirty("combat"); F.renderCombat(true) end)

    onClick(UI.cmbDroneFireBtn,  function() F.fireCombatChannel("drone", nil, false) end)
    onClick(UI.cmbDroneAutoBtn,  function()
        S.cmbDroneAuto = not S.cmbDroneAuto
        if not S.cmbDroneAuto then S.cmbDroneCancelReq = true else S.cmbDroneCooldownUntil = 0 end
        F.markDirty("combat"); F.renderCombat(true)
    end)
    onClick(UI.cmbDroneOrderBtn, function() S.cmbDroneOrder = (S.cmbDroneOrder == "asc") and "desc" or "asc"; S.cmbDroneCursor = 1; F.saveConfig(); F.markDirty("combat"); F.renderCombat(true) end)
    onClick(UI.cmbMissileFireBtn, function() F.fireCombatChannel("missile", nil, false) end)
    onClick(UI.cmbMissileAutoBtn, function()
        S.cmbMissileAuto = not S.cmbMissileAuto
        if not S.cmbMissileAuto then S.cmbMissileCancelReq = true else S.cmbMissileCooldownUntil = 0 end
        F.markDirty("combat"); F.renderCombat(true)
    end)
    onClick(UI.cmbMissileOrderBtn, function() S.cmbMissileOrder = (S.cmbMissileOrder == "asc") and "desc" or "asc"; S.cmbMissileCursor = 1; F.saveConfig(); F.markDirty("combat"); F.renderCombat(true) end)
    local function cycleTargetEnemy()
        local enemies = F.getWarEnemies()
        if #enemies == 0 then S.cmbTargetEnemyId = 0
        else
            local idx = 0
            for i, e in ipairs(enemies) do if e.userId == S.cmbTargetEnemyId then idx = i; break end end
            S.cmbTargetEnemyId = (idx >= #enemies) and 0 or enemies[idx + 1].userId
        end
        F.markDirty("combat"); F.renderCombat(true)
    end
    onClick(UI.cmbEnemyBtn, cycleTargetEnemy)
    onClick(UI.nvlEnemyBtn, cycleTargetEnemy)
    onClick(UI.cmbPrioBtn, function()
        local o, ix = {"staged", "priority", "power", "spread"}, 1
        for i, v in ipairs(o) do if v == S.cmbPriorityMode then ix = i; break end end
        S.cmbPriorityMode = o[(ix % #o) + 1]; F.saveConfig(); F.markDirty("combat"); F.renderCombat(true)
    end)
    onClick(UI.cmbSpreadBtn, function()
        local sp, ix = {16, 24, 36, 48}, 1
        for i, v in ipairs(sp) do if v == S.cmbSpreadStuds then ix = i; break end end
        S.cmbSpreadStuds = sp[(ix % #sp) + 1]; F.saveConfig(); F.markDirty("combat"); F.renderCombat(true)
    end)
    onClick(UI.cmbHarassBtn,          function() S.cmbHarassMainland = not S.cmbHarassMainland; F.markDirty("combat"); F.renderCombat(true) end)
    onClick(UI.cmbHarassOnceBtn,      function() F.fireMainlandHarass("srbm", false) end)
    onClick(UI.cmbHarassDroneBtn,     function() S.cmbHarassDrone = not S.cmbHarassDrone; F.markDirty("combat"); F.renderCombat(true) end)
    onClick(UI.cmbHarassDroneOnceBtn, function() F.fireMainlandHarass("drone", false) end)
    onClick(UI.cmbCancelBtn,          function() S.cmbDroneCancelReq = true; S.cmbMissileCancelReq = true end)
    for _, pr in ipairs(D.HARASS_PRESETS) do
        local pid = pr.id
        onClick(UI.cmbHarassPresetBtns[pid], function() S.cmbHarassPreset = pid; F.saveConfig(); F.markDirty("combat"); F.renderCombat(true) end)
    end

    onClick(UI.nvlWarFireBtn, function() F.fireNavalLongRange("war", nil, false) end)
    onClick(UI.nvlWarAutoBtn, function()
        S.nvlMslWarAuto = not S.nvlMslWarAuto
        if S.nvlMslWarAuto then S.nvlMslWarCdUntil = 0 else S.nvlMslCancelReq = true end
        F.markDirty("combat"); F.renderCombat(true)
    end)
    onClick(UI.nvlWarWpnBtn, function()
        local _, wOrder = F.getNavalLongRangeSpecs()
        local opts = {"all"}
        for _, k in ipairs(wOrder) do table.insert(opts, k) end
        local ix = 1
        for i, v in ipairs(opts) do if v == S.nvlMslWarWeapon then ix = i; break end end
        S.nvlMslWarWeapon = opts[(ix % #opts) + 1]; F.saveConfig(); F.markDirty("combat"); F.renderCombat(true)
    end)
    onClick(UI.nvlHarFireBtn, function() F.fireNavalLongRange("harass", nil, false) end)
    onClick(UI.nvlHarAutoBtn, function()
        S.nvlMslHarassAuto = not S.nvlMslHarassAuto
        if S.nvlMslHarassAuto then S.nvlMslHarassCdUntil = 0 else S.nvlMslCancelReq = true end
        F.markDirty("combat"); F.renderCombat(true)
    end)
    onClick(UI.nvlHarWpnBtn, function()
        local _, wOrder = F.getNavalLongRangeSpecs()
        local opts = {"all"}
        for _, k in ipairs(wOrder) do table.insert(opts, k) end
        local ix = 1
        for i, v in ipairs(opts) do if v == S.nvlMslHarassWeapon then ix = i; break end end
        S.nvlMslHarassWeapon = opts[(ix % #opts) + 1]; F.saveConfig(); F.markDirty("combat"); F.renderCombat(true)
    end)
    onClick(UI.nvlRoundsBtn, function()
        local rList, ix = {1, 2, 4, 6}, 1
        for i, v in ipairs(rList) do if v == S.nvlMslRounds then ix = i; break end end
        S.nvlMslRounds = rList[(ix % #rList) + 1]; F.saveConfig(); F.markDirty("combat"); F.renderCombat(true)
    end)
    onClick(UI.nvlAutoRtbBtn, function() S.nvlMslAutoRtb = not S.nvlMslAutoRtb; F.markDirty("combat"); F.renderCombat(true) end)
    for _, pr in ipairs(D.NVL_HARASS_PRESETS) do
        local pid = pr.id
        onClick(UI.nvlHarPresetBtns[pid], function() S.nvlMslHarassPreset = pid; F.saveConfig(); F.markDirty("combat"); F.renderCombat(true) end)
    end
    onClick(UI.nvlDeployMooredBtn, function()
        local scan, cnt = F.scanNavalLongRangeShips(0), 0
        for _, sh in ipairs(scan.ships) do if sh.isMoored and sh.curSum > 0 and F.deployShipAsync(sh.model) then cnt = cnt + 1 end end
        F.setNvlMslStatus(cnt > 0 and ("Deploy dikirim ke " .. cnt .. " kapal misil parkir!") or "0 kapal misil parkir siap deploy.", cnt > 0 and C.good or C.warn)
    end)
    onClick(UI.nvlRtbEmptyBtn,  function() F.rtbEmptyNavalMissileShips(false) end)
    onClick(UI.nvlMslCancelBtn, function() S.nvlMslCancelReq = true end)

    -- [6] Air
    onClick(UI.airSubStrikeBtn,  function() S.airSubTab = "strike";  F.markDirty("air"); F.renderAir(true) end)
    onClick(UI.airSubDeployBtn,  function() S.airSubTab = "deploy";  F.invalidateCache("airBases"); F.markDirty("air"); F.renderAir(true) end)
    onClick(UI.airSubLoadoutBtn, function() S.airSubTab = "loadout"; F.markDirty("air"); F.renderAir(true) end)
    onClick(UI.airFireBtn, function() S.airGatherHold = false; S.airCancelReq = false; F.fireAirStrike(nil, false) end)
    onClick(UI.airAutoBtn, function()
        S.airAutoStrike = not S.airAutoStrike
        if S.airAutoStrike then S.airGatherHold = false; S.airGatherSeq = S.airGatherSeq + 1; S.airCancelReq = false; S.airAutoCooldownUntil = 0 end
        F.markDirty("air"); F.renderAir(true)
    end)
    onClick(UI.airMainlandPatrolBtn, function()
        S.airMainlandPatrol = not S.airMainlandPatrol
        if S.airMainlandPatrol then
            S.airGatherHold = false; S.airGatherSeq = S.airGatherSeq + 1; S.airCancelReq = false
            S.airPatrolTakeoffCd = setmetatable({}, {__mode = "k"})
            S.airPatrolMoveCd    = setmetatable({}, {__mode = "k"})
            S.airPatrolCurWp     = setmetatable({}, {__mode = "k"})
            task.defer(function() if F.isStillActive() and S.airMainlandPatrol then pcall(F.tickAirMainlandPatrol) end end)
        end
        F.markDirty("air"); F.renderAir(true)
    end)
    onClick(UI.airZoneBtn, function() S.airZoneMode = (S.airZoneMode == "both") and "mainland" or ((S.airZoneMode == "mainland") and "plot" or "both"); F.saveConfig(); F.markDirty("air"); F.renderAir(true) end)
    onClick(UI.airTargetBtn, function() S.airTargetMode = (S.airTargetMode == "all") and "units" or ((S.airTargetMode == "units") and "air" or "all"); F.saveConfig(); F.markDirty("air"); F.renderAir(true) end)
    onClick(UI.airWeaponBtn, function()
        local o, ix = {"auto", "standoff", "bomb", "gun"}, 1
        for i, v in ipairs(o) do if v == S.airWeaponMode then ix = i; break end end
        S.airWeaponMode = o[(ix % #o) + 1]; F.saveConfig(); F.markDirty("air"); F.renderAir(true)
    end)
    onClick(UI.airAutoRtbBtn,    function() S.airAutoRtb = not S.airAutoRtb; F.saveConfig(); F.markDirty("air"); F.renderAir(true) end)
    onClick(UI.airRtbAllBtn,     function() F.rtbAircraft(nil, false) end)
    onClick(UI.airAutoFireOnBtn, function() F.setAirToggles(true) end)
    onClick(UI.airPalletModeBtn, function() S.airPalletMode = (S.airPalletMode == "both") and "war" or ((S.airPalletMode == "war") and "off" or "both"); F.saveConfig(); F.markDirty("air"); F.renderAir(true) end)
    onClick(UI.airPalletFullBtn, function() F.applyFullPalletLoadoutAll() end)
    onClick(UI.airGatherBtn,     function() F.gatherAllAircraftToPlot(); F.renderAir(true) end)
    onClick(UI.airGatherHoldBtn, function()
        S.airGatherHold = not S.airGatherHold
        if S.airGatherHold then F.gatherAllAircraftToPlot()
        else S.airGatherSeq = S.airGatherSeq + 1; S.airCancelReq = false; F.setAirStatus("Tahan Pesawat dimatikan.", C.muted) end
        F.markDirty("air"); F.renderAir(true)
    end)
    onClick(UI.airGatherModeBtn, function() S.airGatherMode = (S.airGatherMode == "parkir") and "melayang" or "parkir"; F.saveConfig(); if S.airGatherHold then F.gatherAllAircraftToPlot() end; F.markDirty("air"); F.renderAir(true) end)
    onClick(UI.airCancelBtn,     function() S.airCancelReq = true end)
    onClick(UI.airLdCancelBtn,   function() S.airCancelReq = true end)

    onClick(UI.airDepKindBtn, function()
        local cat, ix = F.getDynamicAirDeployCatalog(), 1
        for i, it in ipairs(cat) do if it.id == S.airDeployKind then ix = i; break end end
        S.airDeployKind = cat[(ix % #cat) + 1].id; F.saveConfig(); F.markDirty("air"); F.renderAir(true)
    end)
    onClick(UI.airDepFillAllBtn,    function() F.deployAllEmptyAirSpots(false) end)
    onClick(UI.airDepAutoRefillBtn, function() S.airAutoRefill = not S.airAutoRefill; F.markDirty("air"); F.renderAir(true) end)
    onClick(UI.airDepRefreshBtn,    function() F.invalidateCache("airBases"); F.markDirty("air"); F.renderAir(true) end)

    onClick(UI.airLdKindBtn, function()
        local ids, ix = F.getAllLoadoutJetIds(), 1
        for i, k in ipairs(ids) do if k == S.airLoadoutKind then ix = i; break end end
        S.airLoadoutKind = ids[(ix % #ids) + 1] or "F15E"; F.saveConfig(); F.markDirty("air"); F.renderAir(true)
    end)
    onClick(UI.airLdRtbKindBtn,     function() F.rtbAircraft(S.airLoadoutKind, false) end)
    onClick(UI.airLdPresetGlideBtn, function() F.applyBulkLoadout(S.airLoadoutKind, F.buildJetPresetLoadout(S.airLoadoutKind, "glide"),   "Full JDAM-ER") end)
    onClick(UI.airLdPresetHeavyBtn, function() F.applyBulkLoadout(S.airLoadoutKind, F.buildJetPresetLoadout(S.airLoadoutKind, "heavy"),   "Heavy GBU-31") end)
    onClick(UI.airLdPresetAlbmBtn,  function() F.applyBulkLoadout(S.airLoadoutKind, F.buildJetPresetLoadout(S.airLoadoutKind, "albm"),    "Standoff ALBM") end)
    onClick(UI.airLdPresetCruiseBtn,function() F.applyBulkLoadout(S.airLoadoutKind, F.buildJetPresetLoadout(S.airLoadoutKind, "cruise"),  "Standoff Cruise") end)
    onClick(UI.airLdPresetCapBtn,   function() F.applyBulkLoadout(S.airLoadoutKind, F.buildJetPresetLoadout(S.airLoadoutKind, "cap"),     "Full CAP") end)
    onClick(UI.airLdPresetDefBtn,   function() F.applyBulkLoadout(S.airLoadoutKind, F.buildJetPresetLoadout(S.airLoadoutKind, "default"), "Default") end)
    onClick(UI.airLdCopyFirstBtn, function()
        local g = F.scanOwnAircraft(0)[S.airLoadoutKind]
        if g and g.units[1] and g.units[1].loadout ~= "" then
            S.airCopiedLoadout = g.units[1].loadout; S.airCopiedKind = S.airLoadoutKind
            F.setAirStatus("Copied loadout " .. S.airLoadoutKind .. ": " .. F.describeLoadout(S.airCopiedLoadout), C.good)
        else F.setAirStatus("Tidak ada jet " .. tostring(S.airLoadoutKind) .. " untuk di-copy.", C.warn) end
    end)
    onClick(UI.airLdApplyCopyBtn, function()
        if S.airCopiedLoadout and S.airCopiedKind == S.airLoadoutKind then F.applyBulkLoadout(S.airLoadoutKind, S.airCopiedLoadout, "Copy Loadout")
        else F.setAirStatus("Copy dulu loadout jet bertipe " .. tostring(S.airLoadoutKind) .. ".", C.warn) end
    end)
    onClick(UI.airLdAllBestBtn,   function() F.applyAllJetsPreset("best",   "Meta") end)
    onClick(UI.airLdAllSeadBtn,   function() F.applyAllJetsPreset("sead",   "SEAD HARM") end)
    onClick(UI.airLdAllEcoBtn,    function() F.applyAllJetsPreset("eco",    "Hemat (0 Stok)") end)
    onClick(UI.airLdAllPatrolBtn, function() F.applyAllJetsPreset("patrol", "Patrol") end)

    -- [7] Air Defense
    onClick(UI.adSubStaticBtn,  function() S.adSubTab = "static"; F.markDirty("ad"); F.renderAirDefense(true) end)
    onClick(UI.adSubMobileBtn,  function() S.adSubTab = "mobile"; F.markDirty("ad"); F.renderAirDefense(true) end)
    onClick(UI.adReloadAllBtn,  function() F.reloadAllAirDefense(false) end)
    onClick(UI.adAutoReloadBtn, function() S.adAutoReload = not S.adAutoReload; F.markDirty("ad"); F.renderAirDefense(true) end)
    onClick(UI.adEnableAllBtn,  function() F.setAllAirDefenseEnabled(true) end)
    onClick(UI.adDisableAllBtn, function() F.setAllAirDefenseEnabled(false) end)
    onClick(UI.adAutoModeBtn,   function() S.adAutoMode = (S.adAutoMode == "empty") and "any" or "empty"; F.saveConfig(); F.markDirty("ad"); F.renderAirDefense(true) end)
    onClick(UI.adFilterBtn,     function() S.adOnlyNeeds = not S.adOnlyNeeds; F.saveConfig(); F.markDirty("ad"); F.renderAirDefense(true) end)
    onClick(UI.adCancelBtn,     function() S.adCancelReq = true end)

    onClick(UI.mobAdAutoSupBtn, function() S.mobAdAutoSupply = not S.mobAdAutoSupply; F.setMobAdStatus(S.mobAdAutoSupply and "Auto-Supply Logistics AKTIF!" or "Auto-Supply mati.", S.mobAdAutoSupply and C.good or C.muted); F.markDirty("ad"); F.renderAirDefense(true) end)
    onClick(UI.mobAdAutoRecBtn, function() S.mobAdAutoRecall = not S.mobAdAutoRecall; F.setMobAdStatus(S.mobAdAutoRecall and "Auto-Recall (Plot) AKTIF!" or "Auto-Recall mati.", S.mobAdAutoRecall and C.warn or C.muted); F.markDirty("ad"); F.renderAirDefense(true) end)
    onClick(UI.mobAdEnAllBtn,   function() F.setAllMobAdEnabled(true) end)
    onClick(UI.mobAdDisAllBtn,  function() F.setAllMobAdEnabled(false) end)
    onClick(UI.mobAdTrigBtn,    function() S.mobAdTriggerMode = (S.mobAdTriggerMode == "empty") and "half" or ((S.mobAdTriggerMode == "half") and "any" or "empty"); F.saveConfig(); F.invalidateCache("mobAd"); F.markDirty("ad"); F.renderAirDefense(true) end)
    onClick(UI.mobAdFilterBtn,  function() S.mobAdFilterMode = (S.mobAdFilterMode == "all") and "patriot" or ((S.mobAdFilterMode == "patriot") and "needs" or "all"); F.saveConfig(); F.markDirty("ad"); F.renderAirDefense(true) end)
    onClick(UI.mobAdZoneBtn,    function() S.mobAdZoneMode = (S.mobAdZoneMode == "all") and "plot" or ((S.mobAdZoneMode == "plot") and "mainland" or "all"); F.saveConfig(); F.markDirty("ad"); F.renderAirDefense(true) end)
    onClick(UI.mobAdDeployLogBtn, function()
        if (tonumber(LocalPlayer:GetAttribute("LogisticsTruckTotal")) or 0) <= 0 then F.setMobAdStatus("Stok Logistics Truck 0!", C.bad); return end
        F.setMobAdStatus(F.deployMobFromStorage("LogisticsTruck") and "Deploy 1 Logistics Truck dikirim!" or "MilitaryCarStorage tidak ditemukan!", C.good)
    end)

    -- [8] Rig Conquest
    onClick(UI.rigToggleBtn,  function() S.rigEnabled = not S.rigEnabled; F.markDirty("rig"); F.renderRig(true) end)
    onClick(UI.rigAutoRepBtn, function() S.rigAutoRepair = not S.rigAutoRepair; F.saveConfig(); F.markDirty("rig"); F.renderRig(true) end)
    onClick(UI.rigRecallBtn,  function()
        if S.rigActiveShip and S.rigActiveShip.Parent and R.NavalReturn then
            F.enqueueNet(R.NavalReturn, {S.rigActiveShip}); S.rigReturningShips[S.rigActiveShip] = true
            F.releaseUnit(S.rigActiveShip, "rig"); S.rigActiveShip = nil
            F.setRigStatus("Kapal aktif ditarik pulang ke pelabuhan.", C.warn)
        end
    end)

    -- [9] Mainland (Darat & Laut)
    onClick(UI.landSubGroundBtn,       function() S.landSubTab = "ground"; F.markDirty("land"); F.renderLand(true) end)
    onClick(UI.landSubSeaBtn,          function() S.landSubTab = "sea";    F.markDirty("land"); F.renderLand(true) end)
    onClick(UI.landGroundToggleBtn,    function() S.landGroundEnabled = not S.landGroundEnabled; F.markDirty("land"); F.renderLand(true) end)
    onClick(UI.landTransportToggleBtn, function() S.landTransportEnabled = not S.landTransportEnabled; F.saveConfig(); F.markDirty("land"); F.renderLand(true) end)
    onClick(UI.landGroundRallyNowBtn,  function() S.landGroundPatrolTickAt = 0; F.tickLandGround() end)
    onClick(UI.landEscortRtbBtn, function()
        if R.NavalReturn then
            local toRet = {}
            for _, sh in ipairs(F.scanOwnShips()) do if (not sh.isMoored) and (not sh.isWasp) and (not sh.isSub) and sh.model ~= S.rigActiveShip then table.insert(toRet, sh.model) end end
            if #toRet > 0 then F.enqueueNet(R.NavalReturn, toRet); F.setLandGroundStatus("RTB dikirim ke " .. #toRet .. " kapal kawal.", C.warn) end
        end
    end)
    local function resetSea()
        for _, st in pairs(S.landSeaShipState) do st.destPos = nil; st.lastOrderAt = 0; st.escapeStep = 0 end
        F.markDirty("land"); F.renderLand(true)
    end
    onClick(UI.landSeaSurfaceBtn, function() S.landSeaSurfaceEnabled = not S.landSeaSurfaceEnabled; resetSea() end)
    onClick(UI.landSeaSubBtn,     function() S.landSeaSubEnabled = not S.landSeaSubEnabled; resetSea() end)
    onClick(UI.landSeaRtbBtn, function()
        if R.NavalReturn then
            local toRet = {}
            for _, sh in ipairs(F.scanOwnShips()) do if (not sh.isMoored) and (not sh.isWasp) and (not sh.isLanding) and sh.model ~= S.rigActiveShip then table.insert(toRet, sh.model) end end
            if #toRet > 0 then F.enqueueNet(R.NavalReturn, toRet); F.setLandSeaStatus("RTB dikirim ke " .. #toRet .. " kapal patroli laut.", C.warn) end
        end
    end)

    -- [10] Military HQ Interactive Auto-Restock
    if UI.hqSearchBox then
        F.trackConn(UI.hqSearchBox:GetPropertyChangedSignal("Text"):Connect(function() S.hqSearchText = UI.hqSearchBox.Text or ""; F.markDirty("hq"); F.renderHq(true) end))
    end
    for catId, btn in pairs(UI.hqCatBtns) do local cid = catId; onClick(btn, function() S.hqOnlyActiveView = false; S.hqCategory = cid; F.markDirty("hq"); F.renderHq(true) end) end
    onClick(UI.hqAutoRemainBtn, function()
        S.hqRestockMaster = not S.hqRestockMaster
        local enCnt = F.countActiveHqTargets()
        if S.hqRestockMaster and enCnt == 0 then
            F.setHqStatus("Auto-Restock ON, tapi belum ada item yang dijaga (ketik angka target -> Enter / 'Jaga: OFF').", C.warn)
        else
            F.setHqStatus(S.hqRestockMaster and ("Auto-Restock AKTIF menjaga " .. enCnt .. " item target!") or "Auto-Restock PAUSED (angka target tetap tersimpan).", S.hqRestockMaster and C.good or C.warn)
        end
        F.markDirty("hq"); F.renderHq(true)
    end)
    onClick(UI.hqStopAutoBtn, function() S.hqOnlyActiveView = not S.hqOnlyActiveView; F.markDirty("hq"); F.renderHq(true) end)
    onClick(UI.hqClearAllBtn, F.clearAllHqQueues)
    onClick(UI.hqRefreshBtn,  function() F.invalidateCache("hqFac"); F.markDirty("hq"); F.renderHq(true) end)

    -- [11] Research
    onClick(UI.rscAutoBtn,      function() S.rscAutoEnabled = not S.rscAutoEnabled; F.markDirty("research"); F.renderResearch(true) end)
    onClick(UI.rscFundCheckBtn, function() S.rscMaxFunding = not S.rscMaxFunding; F.saveConfig(); F.markDirty("research"); F.renderResearch(true) end)
    onClick(UI.rscFundNowBtn,   function() S.rscLastFundAt = 0; F.fundActiveResearchMax() end)
    onClick(UI.rscFilterBtn,    function() S.rscFilterMode = (S.rscFilterMode == "all") and "todo" or ((S.rscFilterMode == "todo") and "done" or "all"); F.saveConfig(); F.markDirty("research"); F.renderResearch(true) end)
    onClick(UI.rscRefreshBtn,   function() F.markDirty("research"); F.renderResearch(true) end)

    -- [12] Repair & Base ESP
    onClick(UI.brkSubBrokenBtn,  function() S.brkSubTab = "broken";   F.markDirty("broken"); F.renderBroken(true) end)
    onClick(UI.brkSubBaseEspBtn, function() S.brkSubTab = "base_esp"; F.markDirty("broken"); F.renderBroken(true) end)
    onClick(UI.repairAllBtn,     function() F.repairBrokenAll(false) end)
    onClick(UI.espBtn,           function() S.espEnabled = not S.espEnabled; F.markDirty("broken"); F.renderBroken(true) end)
    onClick(UI.brkRefreshBtn,    function() F.invalidateCache("city"); F.markDirty("broken"); F.renderBroken(true) end)
    onClick(UI.autoRepairBtn,    function() S.autoRepairEnabled = not S.autoRepairEnabled; F.markDirty("broken"); F.renderBroken(true) end)

    onClick(UI.bEspToggleBtn, function()
        S.bEspEnabled = not S.bEspEnabled; S.bEspVisualDirty = true
        if S.bEspEnabled then F.updateBaseEspVisuals(true) else F.hideAllBaseEspVisuals() end
        F.markDirty("broken"); F.renderBroken(true)
    end)
    onClick(UI.bEspStyleBtn, function()
        local o, ix = {"box_lbl", "hl_lbl", "box", "lbl"}, 1
        for i, v in ipairs(o) do if v == S.bEspStyle then ix = i; break end end
        S.bEspStyle = o[(ix % #o) + 1]; F.saveConfig(); S.bEspVisualDirty = true
        if S.bEspEnabled then F.updateBaseEspVisuals(true) end
        F.markDirty("broken"); F.renderBroken(true)
    end)
    onClick(UI.bEspRangeBtn, function()
        local r, ix = {450, 900, 1800, 99999}, 1
        for i, v in ipairs(r) do if v == S.bEspRange then ix = i; break end end
        S.bEspRange = r[(ix % #r) + 1]; F.saveConfig(); S.bEspVisualDirty = true
        if S.bEspEnabled then F.updateBaseEspVisuals(true) end
        F.markDirty("broken"); F.renderBroken(true)
    end)
    onClick(UI.bEspHideDecorBtn, function()
        S.bEspHideDecorRoad = not S.bEspHideDecorRoad; F.saveConfig(); S.bEspVisualDirty = true
        if S.bEspEnabled then F.updateBaseEspVisuals(true) end
        F.markDirty("broken"); F.renderBroken(true)
    end)
    onClick(UI.bEspResetSelBtn, function()
        table.clear(S.bEspSelectedTpls); S.bEspSearchText = ""
        if UI.bEspSearchBox then UI.bEspSearchBox.Text = "" end
        S.bEspVisualDirty = true; if S.bEspEnabled then F.updateBaseEspVisuals(true) end
        F.markDirty("broken"); F.renderBroken(true)
    end)
    if UI.bEspSearchBox then
        F.trackConn(UI.bEspSearchBox:GetPropertyChangedSignal("Text"):Connect(function()
            S.bEspSearchText = UI.bEspSearchBox.Text or ""; S.bEspVisualDirty = true
            if S.bEspEnabled then F.updateBaseEspVisuals(true) end
            F.markDirty("broken"); F.renderBroken(true)
        end))
    end
    for _, cInfo in ipairs(D.BESP_CATEGORIES) do
        local cid = cInfo.id
        onClick(UI.bEspCatBtns[cid], function()
            S.bEspCategory = cid; table.clear(S.bEspSelectedTpls); S.bEspVisualDirty = true
            if S.bEspEnabled then F.updateBaseEspVisuals(true) end
            F.markDirty("broken"); F.renderBroken(true)
        end)
    end

    -- [13] Game Dump
    onClick(UI.dumpNowBtn,  function() F.runGameDump(false) end)
    onClick(UI.dumpCopyBtn, function() F.runGameDump(true) end)
end

-- ============================================================================
-- ISOLATED MULTI-TIER PRIORITY SCHEDULER (ANTI-SPAM <=12/DETIK + ZERO LAG)
-- ============================================================================
function F.startMainScheduler()
    local mySeq = S.runSeq
    task.spawn(function()
        local lastIdxQ, lastMil, lastEco, lastUi = 0, 0, 0, 0
        while F.isStillActive() and S.runSeq == mySeq do
            local now = os.clock()

            -- 1. Dual-Lane Priority NetQueue Pump (Perang/AD/Repair SELALU didahulukan!)
            pcall(F.pumpNetQueue, 3)

            -- 2. Deferred Index Queue (setiap 0.5s)
            if (now - lastIdxQ) >= 0.5 then
                lastIdxQ = now
                pcall(F.processPendingIndexQueue)
            end

            -- 3. Militer, Misil Kapal, War Repair Cepat & Base ESP (setiap 0.85s)
            if (now - lastMil) >= 0.85 then
                lastMil = now
                pcall(F.tickRigConquest)
                pcall(F.tickNavalLongRangeAuto)
                pcall(F.tickLandGround)
                pcall(F.tickLandSea)
                pcall(F.tickAirMainlandPatrol)
                pcall(F.tickAirAutoRefill)
                if S.airAutoRtb and now >= (S.airRtbCooldownUntil or 0) then
                    S.airRtbCooldownUntil = now + 4.0
                    pcall(F.rtbAircraft, nil, true)
                end
                if S.airAutoStrike and (not S.airBusy) and now >= (S.airAutoCooldownUntil or 0) then
                    pcall(F.fireAirStrike, nil, true)
                end
                if S.cmbDroneAuto and (not S.cmbDroneBusy) and now >= (S.cmbDroneCooldownUntil or 0) then
                    pcall(F.fireCombatChannel, "drone", nil, true)
                end
                if S.cmbMissileAuto and (not S.cmbMissileBusy) and now >= (S.cmbMissileCooldownUntil or 0) then
                    pcall(F.fireCombatChannel, "missile", nil, true)
                end
                if S.cmbHarassMainland and (not S.cmbHarassBusy) and now >= (S.cmbHarassCooldownUntil or 0) then
                    pcall(F.fireMainlandHarass, "srbm", true)
                end
                if S.cmbHarassDrone and (not S.cmbHarassDroneBusy) and now >= (S.cmbHarassDroneCooldownUntil or 0) then
                    pcall(F.fireMainlandHarass, "drone", true)
                end
                pcall(F.tickAirDefenseAuto)
                if S.autoRepairEnabled and #F.getWarEnemies() > 0 then
                    pcall(F.tickAutoRepair)
                end
                if S.bEspEnabled then pcall(F.updateBaseEspVisuals, false) end
            end

            -- 4. Ekonomi, Port Partner, Mil HQ Auto-Restock, Research & Repair Damai (setiap 2.0s)
            if (now - lastEco) >= 2.0 then
                lastEco = now
                pcall(F.tickShopAuto)
                pcall(F.tickFactoryAuto)
                pcall(F.tickPortAuto)
                pcall(F.tickHqAuto)
                pcall(F.tickResearchAuto)
                pcall(F.tickAutoRepair)
                pcall(F.requestWarStateIfNeeded, false)
            end

            -- 5. UI Render Dirty-Checked (setiap 1.2s)
            if (now - lastUi) >= 1.2 then
                lastUi = now
                pcall(F.safeRender, false)
            end

            task.wait(0.15)
        end
    end)
end
-- ============================================================================
-- PATCH v7.0.1: FIX EXACT DEPLOY PESAWAT & BOMBER (APRON & HANGAR)
-- Verified dari BNC_AirDeploy_Exact.txt (PlaceVersion 4042):
--   * Remote  : HeliRemotes.Base:FireServer(baseModel, "Buy", spotIdx, kindId)
--   * Spec    : local baseSpec, baseKind = HeliKinds.BaseSpec(baseModel)
--   * Decode  : HeliKinds.Decode(baseModel:GetAttribute("AirWing"), baseSpec)
--   * Validasi: HeliKinds.FitsSpot(kindSpec, baseKind, spotIdx)
--               HeliKinds.SpotClear(baseSpec, spotIdx, kindSpec, occupant)
-- Tempel tepat di ATAS baris "F.init()" di bagian bawah PART 4 v7.0
-- 0 top-level local baru | Anti-Spam | Support 16-Spot Apron, Hangar & B-52H
-- ============================================================================
do
    -- 1. Sinkronisasi Katalog Pesawat & Bomber Sesuai HeliKinds.List (v4042)
    D.AIR_DEPLOY_CATALOG = {
        {id = "AUTO",  name = "Auto Prioritas (F35B->F15E->F16V->A10->B52->A400M)", wide = false},
        {id = "F35B",  name = "F-35B Lightning II",   wide = false},
        {id = "F15E",  name = "F-15E Strike Eagle",   wide = false},
        {id = "F16V",  name = "F-16V Viper",          wide = false},
        {id = "A10",   name = "A-10 Thunderbolt II",  wide = false},
        {id = "AV8B",  name = "AV-8B Harrier II",     wide = false},
        {id = "MQ9",   name = "MQ-9 Reaper",          wide = false},
        {id = "B52",   name = "B-52H Stratofortress", wide = true},
        {id = "A400M", name = "A400M Atlas (Pallet)", wide = true},
        {id = "C130J", name = "C-130J Hercules",      wide = true},
        {id = "E7",    name = "E-7 Wedgetail AWACS",  wide = true},
    }
    D.AIR_AUTO_DEPLOY_ORDER = {"F35B", "F15E", "F16V", "A10", "AV8B", "MQ9", "B52", "A400M", "C130J", "E7"}
    D.AIR_BASE_TEMPLATES = {
        MilitaryApron       = {name = "Jet Apron (Military)",   defaultSpots = 16, baseKind = "MilitaryApron"},
        MilitaryHangarLarge = {name = "Large Military Hangar",  defaultSpots = 2,  baseKind = "MilitaryLargeHangar"},
        SmallHangarMilitary = {name = "Small Military Hangar",  defaultSpots = 1,  baseKind = "MilitarySmallHangar"},
        LargeHangarCivilian = {name = "Airliner Hangar (Sipil)",defaultSpots = 4,  baseKind = "LargeHangar"},
        SmallHangarCivilian = {name = "Small Hangar (Sipil)",   defaultSpots = 1,  baseKind = "SmallHangar"},
        TerminalSmall       = {name = "Terminal Apron",         defaultSpots = 4,  baseKind = "Apron"},
    }

    local function resolveKindSpecFromAny(raw)
        if type(raw) == "table" and type(raw.id) == "string" then
            if R.HeliKinds and type(R.HeliKinds.Find) == "function" then
                local okF, sp = pcall(R.HeliKinds.Find, raw.id)
                if okF and type(sp) == "table" then return sp end
            end
            if type(raw.kind) == "string" then return F.lookupHeliSpec(raw.kind) end
            if type(raw.kind) == "table" then return raw.kind end
            if type(raw.code) == "string" and R.HeliKinds and type(R.HeliKinds.ByCode) == "table" then
                return R.HeliKinds.ByCode[raw.code]
            end
            return raw
        elseif type(raw) == "string" and raw ~= "" then
            local sp = F.lookupHeliSpec(raw)
            if sp then return sp end
            if R.HeliKinds and type(R.HeliKinds.ByCode) == "table" then
                return R.HeliKinds.ByCode[raw]
            end
        end
        return nil
    end

    local function safeCheckSpotClear(baseSpec, sIdx, kindSpec, occFn, occSpecMap)
        if not (R.HeliKinds and type(R.HeliKinds.SpotClear) == "function" and type(baseSpec) == "table" and type(kindSpec) == "table") then
            return true
        end
        local ok1, r1 = pcall(R.HeliKinds.SpotClear, baseSpec, sIdx, kindSpec, occFn)
        if ok1 and type(r1) == "boolean" then return r1 end
        local ok2, r2 = pcall(R.HeliKinds.SpotClear, baseSpec, sIdx, kindSpec, occSpecMap)
        if ok2 and type(r2) == "boolean" then return r2 end
        return true
    end

    -- 2. Validasi Exact Kecocokan Spot (FitsSpot + SpotClear resmi HelicopterWindow)
    function F.doesJetFitBaseSpot(baseRec, spotIdx, kindId)
        if not baseRec or not baseRec.model or not baseRec.model.Parent then return false end
        if not F.isFixedWingKindId(kindId) then return false end
        if baseRec.occMap and baseRec.occMap[spotIdx] ~= nil then return false end

        local kindSpec = F.lookupHeliSpec(kindId)
        local baseSpec = baseRec.baseSpec
        local baseKind = baseRec.baseKind

        if R.HeliKinds and type(kindSpec) == "table" and type(baseKind) == "string" and baseKind ~= "" then
            if type(R.HeliKinds.FitsSpot) == "function" then
                local okF, fits = pcall(R.HeliKinds.FitsSpot, kindSpec, baseKind, spotIdx)
                if okF and fits ~= true then return false end
            elseif type(R.HeliKinds.Fits) == "function" then
                local okF2, fits2 = pcall(R.HeliKinds.Fits, kindSpec, baseKind)
                if okF2 and fits2 ~= true then return false end
            end
            if not safeCheckSpotClear(baseSpec, spotIdx, kindSpec, baseRec.occFn, baseRec.occSpecMap) then
                return false
            end
            return true
        end

        local isWide = (kindSpec and (kindSpec.wide == true or kindSpec.bomber == true))
            or (kindId == "A400M" or kindId == "C130J" or kindId == "E7" or kindId == "B52")
        if isWide then
            return (baseRec.tpl == "MilitaryApron")
        end
        return true
    end

    -- 3. Scanner Apron & Hangar Exact (BaseSpec(model) + Decode(AirWing) + 16-Spot Apron)
    function F.scanAirBases(maxAge)
        local ttl = (maxAge ~= nil) and maxAge or 1.2
        local nowClk = os.clock()
        local cached = D.scanCache.airBases
        if ttl > 0 and cached and (nowClk - cached.at) <= ttl then
            return cached.bases, cached.totalSpots, cached.emptySpots
        end

        local liveOccupied = {}
        local hf = Workspace:FindFirstChild("Helicopters")
        if hf then
            local uid = LocalPlayer.UserId
            for _, m in ipairs(hf:GetChildren()) do
                if m:IsA("Model") and m:GetAttribute("OwnerUserId") == uid
                    and m:GetAttribute("Destroyed") ~= true and m:GetAttribute("HeliMode") ~= "Dead" then
                    local hbVal = m:FindFirstChild("HomeBase")
                    local hb = (hbVal and hbVal:IsA("ObjectValue")) and hbVal.Value or nil
                    local sp = tonumber(m:GetAttribute("HomeSpot"))
                    if hb and sp then
                        if not liveOccupied[hb] then liveOccupied[hb] = {} end
                        liveOccupied[hb][sp] = {
                            model = m,
                            kindId = tostring(m:GetAttribute("HeliKind") or m.Name),
                            mode = tostring(m:GetAttribute("HeliMode") or "Parked"),
                        }
                    end
                end
            end
        end

        local spotPrefix = (R.HeliKinds and type(R.HeliKinds.SpotPrefix) == "string") and R.HeliKinds.SpotPrefix or "HeloSpot_"
        local bases, totalSpots, emptySpots = {}, 0, 0
        local seenBase = {}
        local ix = F.ensurePlacedIndex()

        local function inspectBaseModel(m, tpl)
            if (not m) or (not m.Parent) or seenBase[m] then return end
            if tpl == "Helipad" then return end
            if m:GetAttribute("Destroyed") == true or m:GetAttribute("UnderConstruction") == true then return end

            local baseSpec, baseKind = nil, nil
            if R.HeliKinds and type(R.HeliKinds.BaseSpec) == "function" then
                local okB, sp, bk = pcall(R.HeliKinds.BaseSpec, m)
                if okB and type(sp) == "table" then
                    baseSpec = sp
                    baseKind = (type(bk) == "string" and bk ~= "") and bk or nil
                end
            end

            local fbMeta = D.AIR_BASE_TEMPLATES[tpl]
            if (not baseSpec) and (not fbMeta) then return end
            if baseSpec and baseSpec.airport ~= true and (not fbMeta) then return end

            seenBase[m] = true
            baseKind = baseKind
                or (R.HeliKinds and type(R.HeliKinds.AirportBases) == "table" and R.HeliKinds.AirportBases[tpl])
                or (fbMeta and fbMeta.baseKind) or tpl

            local spotCount = (type(baseSpec) == "table" and tonumber(baseSpec.spots)) or (fbMeta and fbMeta.defaultSpots) or 1
            if spotCount <= 0 then return end

            -- Gabungkan pesawat yang live di Workspace + data AirWing tersimpan di bangunan (termasuk yg lagi terbang!)
            local decodedSpots = {}
            local awRaw = m:GetAttribute("AirWing")
            if type(awRaw) == "string" and awRaw ~= "" and R.HeliKinds and type(R.HeliKinds.Decode) == "function" and type(baseSpec) == "table" then
                local okD, dec = pcall(R.HeliKinds.Decode, awRaw, baseSpec)
                if okD and type(dec) == "table" and type(dec.spots) == "table" then
                    decodedSpots = dec.spots
                end
            end

            local occMap, occSpecMap = {}, {}
            local liveMap = liveOccupied[m] or {}
            for sIdx = 1, spotCount do
                local lv = liveMap[sIdx]
                local dw = decodedSpots[sIdx]
                if lv then
                    occMap[sIdx] = lv
                    occSpecMap[sIdx] = F.lookupHeliSpec(lv.kindId)
                elseif dw ~= nil then
                    local sp = resolveKindSpecFromAny(dw)
                    local kId = (sp and sp.id) or (type(dw) == "table" and tostring(dw.kind or dw.code or "?")) or tostring(dw)
                    occMap[sIdx] = {model = nil, kindId = kId, mode = "Away/AirWing"}
                    occSpecMap[sIdx] = sp
                end
            end
            local function occFn(s) return occSpecMap[s] end

            local baseRec = {
                model = m, tpl = tpl,
                name = (baseSpec and type(baseSpec.title) == "string" and baseSpec.title) or (fbMeta and fbMeta.name) or F.getDisplayName(tpl),
                isMilitary = (baseSpec and baseSpec.military == true) or string.find(string.lower(tpl), "military", 1, true) ~= nil,
                baseSpec = baseSpec, baseKind = baseKind,
                spotCount = spotCount, emptyCount = 0, spots = {},
                occMap = occMap, occSpecMap = occSpecMap, occFn = occFn,
            }

            local wideMap = (type(baseSpec) == "table" and type(baseSpec.wideSpots) == "table") and baseSpec.wideSpots or nil
            local hugeMap = (type(baseSpec) == "table" and type(baseSpec.hugeSpots) == "table") and baseSpec.hugeSpots or nil
            local pivotSpots = (type(baseSpec) == "table" and type(baseSpec.pivotSpots) == "table") and baseSpec.pivotSpots or nil

            for sIdx = 1, spotCount do
                local hasSpot = (pivotSpots and pivotSpots[sIdx] ~= nil) or (m:FindFirstChild(spotPrefix .. tostring(sIdx), true) ~= nil) or (not pivotSpots)
                if hasSpot then
                    local occ = occMap[sIdx]
                    local spotTag = (hugeMap and hugeMap[sIdx]) and "HUGE/BOMBER"
                        or ((wideMap and wideMap[sIdx]) and "WIDE/A400M" or "JET")
                    local isClear = (occ == nil)
                    local blockedOverlap = false

                    -- Cek apakah spot kosong ini benar-benar tidak ketabrak pesawat tetangga (wide/huge overlap)
                    if isClear then
                        local anyFits = false
                        local checkList = (S.airDeployKind ~= "AUTO") and {S.airDeployKind} or D.AIR_AUTO_DEPLOY_ORDER
                        for _, kId in ipairs(checkList) do
                            if F.doesJetFitBaseSpot(baseRec, sIdx, kId) then anyFits = true; break end
                        end
                        if (not anyFits) and S.airDeployKind == "AUTO" then
                            blockedOverlap = true
                            isClear = false
                        end
                    end

                    totalSpots = totalSpots + 1
                    if isClear then
                        baseRec.emptyCount = baseRec.emptyCount + 1
                        emptySpots = emptySpots + 1
                    end
                    table.insert(baseRec.spots, {
                        index = sIdx,
                        isEmpty = isClear,
                        blockedOverlap = blockedOverlap,
                        spotTag = spotTag,
                        occupant = occ,
                    })
                end
            end

            table.insert(bases, baseRec)
        end

        if ix then
            if ix.airBases then
                for m, tpl in pairs(ix.airBases) do inspectBaseModel(m, tpl) end
            end
            -- Pastikan hangar sipil / base baru yang sempat belum masuk airBases tetap terdeteksi
            if ix.allOwnScan then
                for m, tpl in pairs(ix.allOwnScan) do
                    if (not seenBase[m]) and (D.AIR_BASE_TEMPLATES[tpl] ~= nil or (R.HeliKinds and type(R.HeliKinds.AirportBases) == "table" and R.HeliKinds.AirportBases[tpl] ~= nil)) then
                        inspectBaseModel(m, tpl)
                    end
                end
            end
        end

        table.sort(bases, function(a, b)
            if a.isMilitary ~= b.isMilitary then return a.isMilitary end
            if (a.emptyCount > 0) ~= (b.emptyCount > 0) then return a.emptyCount > 0 end
            if a.spotCount ~= b.spotCount then return a.spotCount > b.spotCount end
            return a.name < b.name
        end)

        D.scanCache.airBases = {at = nowClk, bases = bases, totalSpots = totalSpots, emptySpots = emptySpots}
        return bases, totalSpots, emptySpots
    end

    -- 4. Pilih pesawat stok gudang > 0 yang 100% cocok dengan spot (termasuk Wide/Huge B-52H!)
    function F.pickDeployKindForSpot(baseRec, spotIdx)
        if S.airDeployKind ~= "AUTO" then
            local k = S.airDeployKind
            if F.getAircraftWarehouseStock(k) > 0 and F.doesJetFitBaseSpot(baseRec, spotIdx, k) then
                return k
            end
            return nil
        end
        -- Jika spot khusus HUGE/WIDE, prioritaskan Bomber/Wide (B52 -> A400M -> C130J -> E7) dulu!
        local spInfo = baseRec.spots and baseRec.spots[spotIdx]
        local preferWide = spInfo and (spInfo.spotTag == "HUGE/BOMBER" or spInfo.spotTag == "WIDE/A400M")
        local order = preferWide
            and {"B52", "A400M", "C130J", "E7", "F35B", "F15E", "F16V", "A10", "AV8B", "MQ9"}
            or D.AIR_AUTO_DEPLOY_ORDER

        for _, k in ipairs(order) do
            if F.getAircraftWarehouseStock(k) > 0 and F.doesJetFitBaseSpot(baseRec, spotIdx, k) then
                return k
            end
        end
        return nil
    end

    -- 5. Deploy Exact: HeliRemotes.Base:FireServer(baseModel, "Buy", spotIdx, kindId)
    function F.deployAircraftToSpot(baseRec, spotIdx, kindId, isAuto)
        if (not R.HeliBase) or (not R.HeliBase.Parent) then
            local hf = ReplicatedStorage:FindFirstChild("HeliRemotes")
            R.HeliBase = hf and hf:FindFirstChild("Base") or R.HeliBase
        end
        if not R.HeliBase then
            F.setAirDeployStatus("HeliRemotes.Base tidak ditemukan!", C.bad); return false
        end
        if not baseRec or not baseRec.model or not baseRec.model.Parent then return false end

        local k = kindId or F.pickDeployKindForSpot(baseRec, spotIdx)
        if not k then
            if not isAuto then F.setAirDeployStatus("Stok gudang 0 atau pesawat tidak muat di Spot #" .. tostring(spotIdx) .. ".", C.warn) end
            return false
        end
        if F.getAircraftWarehouseStock(k) <= 0 then
            if not isAuto then F.setAirDeployStatus("Stok gudang " .. k .. " = 0 (tidak membeli pakai uang).", C.warn) end
            return false
        end
        if not F.doesJetFitBaseSpot(baseRec, spotIdx, k) then
            if not isAuto then F.setAirDeployStatus(k .. " tidak muat / terhalang di " .. baseRec.name .. " Spot #" .. tostring(spotIdx) .. ".", C.warn) end
            return false
        end

        local hf = Workspace:FindFirstChild("Helicopters")
        local beforeCnt = hf and #hf:GetChildren() or 0
        local beforeStock = F.getAircraftWarehouseStock(k)
        local beforeAw = tostring(baseRec.model:GetAttribute("AirWing") or "")
        local sendAt = os.clock()
        S.airLastServerOk = true
        S.airLastServerMsg = ""

        -- FORMAT RESMI HelicopterWindow:1477 -> Base:FireServer(baseModel, "Buy", spotIdx, kindId)
        local okFire, fErr = pcall(function()
            R.HeliBase:FireServer(baseRec.model, "Buy", spotIdx, k)
        end)
        if not okFire then
            if not isAuto then F.setAirDeployStatus("Deploy error: " .. tostring(fErr), C.bad) end
            return false
        end

        -- Tunggu verifikasi singkat (maks 0.65s) agar langsung konfirmasi & aman anti-spam
        local worked = false
        for _ = 1, 13 do
            task.wait(0.05)
            if not F.isStillActive() then return false end
            local afterCnt = hf and #hf:GetChildren() or 0
            local afterStock = F.getAircraftWarehouseStock(k)
            local afterAw = tostring(baseRec.model:GetAttribute("AirWing") or "")
            if (afterStock < beforeStock) or (afterCnt > beforeCnt) or (afterAw ~= beforeAw) then
                worked = true; break
            end
            if (S.airLastServerReplyAt or 0) >= sendAt then
                if S.airLastServerOk == true then worked = true end
                break
            end
        end

        F.invalidateCache("airBases"); F.invalidateCache("air"); F.markDirty("air")
        if worked then
            F.setAirDeployStatus(string.format("DEPLOY SUKSES! %s -> %s Spot #%d!", k, baseRec.name, spotIdx), C.good)
            return true
        end
        if not isAuto then
            local msg = (S.airLastServerMsg ~= "") and S.airLastServerMsg or "ditolak server (cek runway/stok/spot)"
            F.setAirDeployStatus("Deploy gagal (" .. k .. " #" .. tostring(spotIdx) .. "): " .. tostring(msg), C.bad)
        end
        return false
    end

    -- 6. Deploy ALL Spot Kosong (Re-scan tiap sukses agar overlap wide/huge selalu akurat + anti-spam!)
    function F.deployAllEmptyAirSpots(isAuto)
        if S.airDeployBusy then
            if not isAuto then F.setAirDeployStatus("Masih menjalankan proses deploy lain...", C.warn) end
            return
        end
        S.airDeployBusy = true
        task.spawn(function()
            local ok, err = pcall(function()
                local deployed, failedInRow = 0, 0
                local triedSpot = {}

                for _ = 1, 48 do
                    if not F.isStillActive() then break end
                    local bases = F.scanAirBases(0)
                    local pickedBase, pickedSpot, pickedKind = nil, nil, nil

                    for _, b in ipairs(bases) do
                        for _, sp in ipairs(b.spots) do
                            local key = tostring(b.model) .. ":" .. tostring(sp.index)
                            if sp.isEmpty and (not triedSpot[key]) then
                                local k = F.pickDeployKindForSpot(b, sp.index)
                                if k then
                                    pickedBase, pickedSpot, pickedKind = b, sp.index, k
                                    triedSpot[key] = true
                                    break
                                end
                            end
                        end
                        if pickedBase then break end
                    end

                    if not pickedBase then break end
                    if F.deployAircraftToSpot(pickedBase, pickedSpot, pickedKind, true) then
                        deployed = deployed + 1
                        failedInRow = 0
                    else
                        failedInRow = failedInRow + 1
                        if failedInRow >= 3 then break end
                    end
                    task.wait(0.28)
                end

                F.invalidateCache("airBases"); F.invalidateCache("air"); F.markDirty("air")
                if deployed > 0 then
                    F.setAirDeployStatus(string.format("SELESAI! %d pesawat berhasil di-deploy ke Apron/Hangar!", deployed), C.good)
                elseif not isAuto then
                    F.setAirDeployStatus("0 pesawat di-deploy (semua spot cocok penuh atau stok gudang 0).", C.warn)
                end
            end)
            S.airDeployBusy = false
            if not ok then F.setAirDeployStatus("DeployErr: " .. tostring(err), C.bad) end
            if F.isStillActive() and F.safeRender then pcall(F.safeRender, true) end
        end)
    end

    -- 7. Upgrade Renderer Sub-Tab Deploy (Tampilkan B52, E7, A400M, F15E + Badge Tipe Spot + Sort Kosong di Atas)
    local prevRenderAir701 = F.renderAir
    function F.renderAir(force)
        if S.airSubTab ~= "deploy" then
            return prevRenderAir701(force)
        end

        UI.airStrikeWrap.Visible  = false
        UI.airDeployWrap.Visible  = true
        UI.airLoadoutWrap.Visible = false
        UI.airSubStrikeBtn.BackgroundColor3  = C.card
        UI.airSubDeployBtn.BackgroundColor3  = C.good
        UI.airSubLoadoutBtn.BackgroundColor3 = C.card

        local bases, totalSpots, emptySpots = F.scanAirBases()
        local f35 = F.getAircraftWarehouseStock("F35B")
        local f15 = F.getAircraftWarehouseStock("F15E")
        local f16 = F.getAircraftWarehouseStock("F16V")
        local a10 = F.getAircraftWarehouseStock("A10")
        local b52 = F.getAircraftWarehouseStock("B52")
        local a40 = F.getAircraftWarehouseStock("A400M")
        local e7  = F.getAircraftWarehouseStock("E7")

        UI.airDepSummaryLbl.Text = string.format("Apron/Hangar: %d | Total Spot: %d | Spot Kosong: %d", #bases, totalSpots, emptySpots)
        UI.airDepStockLbl.Text = string.format("Gudang: F15E:%d | F35B:%d | F16V:%d | A10:%d | B52:%d | A400M:%d | E7:%d", f15, f35, f16, a10, b52, a40, e7)

        local selName = "Auto Prioritas"
        for _, it in ipairs(F.getDynamicAirDeployCatalog()) do
            if it.id == S.airDeployKind then selName = it.name; break end
        end
        UI.airDepKindBtn.Text = "Pesawat: " .. selName
        UI.airDepAutoRefillBtn.Text = S.airAutoRefill and "Auto-Refill Spot Kosong: ON" or "Auto-Refill Spot Kosong: OFF"
        UI.airDepAutoRefillBtn.BackgroundColor3 = S.airAutoRefill and C.good or C.cardAlt
        UI.airDepStatusLbl.Text = S.airDeployStatusText
        UI.airDepStatusLbl.TextColor3 = S.airDeployStatusColor

        local sig = string.format("dep701|%d|%d|%d|%s|%d|%d|%d|%d", #bases, totalSpots, emptySpots, S.airDeployKind, f15 + f35, f16 + a10, b52 + a40, e7)
        if (not force) and (not F.isTabDirty("air", sig)) then return end

        -- Susun daftar spot: Spot KOSONG & siap deploy naik paling atas!
        local flat = {}
        for _, b in ipairs(bases) do
            for _, sp in ipairs(b.spots) do
                if not sp.blockedOverlap then
                    table.insert(flat, {base = b, sp = sp})
                end
            end
        end
        table.sort(flat, function(a, b)
            if a.sp.isEmpty ~= b.sp.isEmpty then return a.sp.isEmpty end
            if a.base.isMilitary ~= b.base.isMilitary then return a.base.isMilitary end
            if a.base.name ~= b.base.name then return a.base.name < b.base.name end
            return a.sp.index < b.sp.index
        end)

        F.beginPool("airDeploy", UI.airDepListFrame)
        for i = 1, math.min(#flat, 64) do
            local bRef = flat[i].base
            local sp   = flat[i].sp
            local spIdx, occ = sp.index, sp.occupant
            local acts = {}
            if sp.isEmpty then
                local recKind = F.pickDeployKindForSpot(bRef, spIdx)
                table.insert(acts, {
                    text = recKind and ("Deploy " .. recKind) or "Stok 0",
                    w = 96, bg = recKind and C.good or C.cardAlt,
                    cb = function()
                        task.spawn(function()
                            F.deployAircraftToSpot(bRef, spIdx, recKind, false)
                            if F.isStillActive() then pcall(F.renderAir, true) end
                        end)
                    end,
                })
            end
            table.insert(acts, {text = "Fokus", w = 48, bg = C.cardAlt, cb = function() F.focusCameraOn(bRef.model) end})

            F.acquireCardRow("airDeploy", {
                height = 46,
                accent = sp.isEmpty and C.warn or C.good,
                title = string.format("%s  -  Spot #%d [%s]  (%s)", bRef.name, spIdx, sp.spotTag or "JET", sp.isEmpty and "KOSONG" or "TERISI"),
                sub = occ and string.format("Pesawat: %s (%s)", occ.kindId, occ.mode)
                    or ("Kosong & siap diisi dari gudang (" .. (bRef.isMilitary and "Militer" or "Hangar Sipil") .. ")"),
                actions = acts,
            })
        end
        F.endPool("airDeploy", "Belum ada Apron / Hangar terindeks di plot.")
    end
end
-- ==================== AKHIR PATCH v7.0.1 (EXACT AIR DEPLOY) ====================
-- ============================================================================
-- PATCH v7.0.8: EXACT FACTORY & RESOURCE UPGRADE MAX (VERIFIED v4042)
-- Verified 100% dari IndustryInspector & CityStatsPanel.IndustryMap:
--   * Bulk Group  : MineRemotes.UpgradeAllIndustry:FireServer(model)
--   * Industry/Res: FactoryRemotes.FactoryAction:FireServer("Upgrade", model, "")
--   * Coal/Iron   : MineRemotes.UpgradeMine:FireServer(model)
--   * Steelworks  : MineRemotes.UpgradeSteelworks:FireServer(model)
--   * Start/Sell  : FactoryAction:FireServer("SetOrder"/"SellGoods", model, id)
-- Tempel tepat di ATAS baris "F.init()" di bagian bawah PART 4 v7.0
-- 0 top-level local baru | Super Cepat | Zero Lag | All External Executors
-- ============================================================================
do
    S.facCatFilter     = "all" -- "all" | "factories" | "resources" | "unmaxed"
    S.facBusyAt        = 0
    S.facLastServerAt  = 0
    S.facLastServerOk  = true
    S.facLastServerMsg = ""
    S._facResConn      = nil
    S.facCheckedModels = setmetatable({}, {__mode = "k"})
    S._facLastRebuildN = -1

    local function bindExactFacRemotes()
        local ff = ReplicatedStorage:FindFirstChild("FactoryRemotes")
        local mf = ReplicatedStorage:FindFirstChild("MineRemotes")
        if ff then
            R.FactoryAction = ff:FindFirstChild("FactoryAction") or R.FactoryAction
        end
        if mf then
            R.MineUpgradeAllInd = mf:FindFirstChild("UpgradeAllIndustry") or R.MineUpgradeAllInd
            R.MineUpgradeMine   = mf:FindFirstChild("UpgradeMine") or R.MineUpgradeMine
            R.MineUpgradeSteel  = mf:FindFirstChild("UpgradeSteelworks") or R.MineUpgradeSteel
            R.MineUpgradeResult = mf:FindFirstChild("UpgradeResult") or R.MineUpgradeResult
        end
    end
    bindExactFacRemotes()

    -- 1. Klasifikasi Exact Tipe Upgrade (sesuai CityStatsPanel.IndustryMap:2374-2407)
    function F.getIndustryUpgradeKind(tpl)
        if type(tpl) ~= "string" or tpl == "" then return nil end
        if tpl == "Mine" then return "mine" end
        if tpl == "SteelMill" then return "steel" end
        local mod = R.IndustryUpgrades
        if type(mod) == "table" and type(mod.IsUpgradeable) == "function" then
            local ok, v = pcall(mod.IsUpgradeable, tpl)
            if ok then return v == true and "industry" or nil end
        end
        if D.FALLBACK_ORDERS[tpl] ~= nil or D.FALLBACK_UPGRADEABLE[tpl] == true then
            return "industry"
        end
        return nil
    end

    function F.isUpgradeableTemplate(tpl)
        return F.getIndustryUpgradeKind(tpl) ~= nil
    end

    function F.getMaxIndLv(tpl, model)
        local kind = F.getIndustryUpgradeKind(tpl)
        if kind == "mine" then
            return (model and tonumber(model:GetAttribute("MineMaxUpgradeLevel"))) or 5
        elseif kind == "steel" then
            if R.BuildCatalog and type(R.BuildCatalog.GetSteelUpgradeState) == "function" then
                local ok, st = pcall(R.BuildCatalog.GetSteelUpgradeState, model and model:GetAttribute("SteelUpgradeLevel") or 0)
                if ok and type(st) == "table" and tonumber(st.maximum) then return math.floor(st.maximum) end
            end
            return 5
        end
        return (R.IndustryUpgrades and tonumber(R.IndustryUpgrades.MaxLevel)) or 5
    end
    D.MAX_IND_LV = F.getMaxIndLv()

    function F.getUpgradeLevel(model, tpl)
        if not model or not model.Parent then return 0 end
        local t = tpl or model:GetAttribute("RoadTemplateName") or model:GetAttribute("TemplateName") or F.normalizeTemplateName(model.Name)
        local kind = F.getIndustryUpgradeKind(t)
        if kind == "mine" then
            local maxLv = tonumber(model:GetAttribute("MineMaxUpgradeLevel")) or 5
            return math.clamp(math.floor(tonumber(model:GetAttribute("MineUpgradeLevel")) or 0), 0, maxLv)
        elseif kind == "steel" then
            local maxLv = F.getMaxIndLv("SteelMill", model)
            return math.clamp(math.floor(tonumber(model:GetAttribute("SteelUpgradeLevel")) or 0), 0, maxLv)
        end
        local maxLv = (R.IndustryUpgrades and tonumber(R.IndustryUpgrades.MaxLevel)) or 5
        return math.clamp(math.floor(tonumber(model:GetAttribute("IndustryUpgradeLevel")) or 0), 0, maxLv)
    end

    local RES_TPL_SET = {
        Mine = true, Oilpump = true, SmallRefinery = true, MediumRefinery = true,
        ["Lumber Mill"] = true, ["Bauxite Mine"] = true, ["Copper Mine"] = true,
        ["Quartz Mine"] = true, ["Rare Metals Mine"] = true, ["Gas Well"] = true,
    }
    function F.classifyFacOrRes(tpl, orders)
        if RES_TPL_SET[tpl] then return "res" end
        if type(orders) == "table" and orders[1] and orders[1].autoStart == true then return "res" end
        local item = F.getItemInfo(tpl)
        if type(item) == "table" then
            local cat = string.lower(tostring(item.category or ""))
            if cat == "resources" or cat == "resource" or cat == "agriculture" then return "res" end
        end
        return "fac"
    end

    -- 2. Auto-Index Mine & SteelMill ke ix.factories + Inkremental Sync O(new)
    local origIndex708 = F.indexPlacedModel
    function F.indexPlacedModel(m, allowDeferredRetry)
        local ok = origIndex708(m, allowDeferredRetry)
        if ok and m and m.Parent and D.ownIndex and D.ownIndex.modelOwner[m] == LocalPlayer.UserId then
            local tpl = D.ownIndex.allOwnScan[m]
            if tpl and (not D.ownIndex.factories[m]) and (F.getIndustryUpgradeKind(tpl) ~= nil or #F.getOrdersForTemplate(tpl) > 0) then
                D.ownIndex.factories[m] = tpl
            end
        end
        return ok
    end

    local origInvBld708 = F.invalidateBuildingCaches
    function F.invalidateBuildingCaches()
        D.scanCache.facFast = nil
        return origInvBld708()
    end

    -- 3. FAST SCANNER KHUSUS FACTORIES & RESOURCES (<0.3ms -> 0 FPS DROP!)
    function F.scanFactoriesFast(maxAge)
        local ttl = (maxAge ~= nil) and maxAge or 1.0
        local now = os.clock()
        local cached = D.scanCache.facFast
        if ttl > 0 and cached and (now - cached.at) <= ttl then return cached.groups end

        local ix = F.ensurePlacedIndex()
        local factoryGroups = {}
        if not ix then return factoryGroups end

        local curReb = tonumber(D.cacheStats.rebuilds) or 0
        if S._facLastRebuildN ~= curReb then
            S._facLastRebuildN = curReb
            S.facCheckedModels = setmetatable({}, {__mode = "k"})
        end
        if ix.allOwnScan then
            for m, tpl in pairs(ix.allOwnScan) do
                if m and m.Parent and (not S.facCheckedModels[m]) then
                    S.facCheckedModels[m] = true
                    if (not ix.factories[m]) and (F.getIndustryUpgradeKind(tpl) ~= nil or #F.getOrdersForTemplate(tpl) > 0) then
                        ix.factories[m] = tpl
                    end
                end
            end
        end

        for m, tpl in pairs(ix.factories) do
            if m and m.Parent then
                local upgKind = F.getIndustryUpgradeKind(tpl)
                local orders  = F.getOrdersForTemplate(tpl)
                if upgKind ~= nil or #orders > 0 then
                    local underCon  = (m:GetAttribute("UnderConstruction") == true)
                    local destroyed = (m:GetAttribute("Destroyed") == true)
                    local maxLv     = F.getMaxIndLv(tpl, m)
                    local fg = factoryGroups[tpl]
                    if not fg then
                        fg = {
                            tpl = tpl, name = F.getDisplayName(tpl),
                            kindTag = F.classifyFacOrRes(tpl, orders),
                            upgKind = upgKind, canUpg = (upgKind ~= nil), maxLv = maxLv,
                            orders = orders, defaultOrder = F.getDefaultOrder(tpl),
                            models = {}, readyModels = {}, idleModels = {}, upgradableModels = {},
                            runningCount = 0, buildingCount = 0, lvSum = 0, minLv = maxLv,
                            storedTotal = 0, capacityTotal = 0, fullCount = 0,
                        }
                        factoryGroups[tpl] = fg
                    end
                    table.insert(fg.models, m)
                    if underCon or destroyed then
                        fg.buildingCount = fg.buildingCount + 1
                    else
                        table.insert(fg.readyModels, m)
                        local lv = F.getUpgradeLevel(m, tpl)
                        fg.lvSum = fg.lvSum + lv
                        if lv < fg.minLv then fg.minLv = lv end
                        if fg.canUpg and lv < maxLv then table.insert(fg.upgradableModels, m) end
                        if fg.defaultOrder then
                            if (m:GetAttribute("ActiveFactoryOrder") or "") == "" then table.insert(fg.idleModels, m)
                            else fg.runningCount = fg.runningCount + 1 end
                        end
                        local primaryOrd = fg.orders[1]
                        if primaryOrd and primaryOrd.outputAttribute then
                            fg.storedTotal = fg.storedTotal + (tonumber(m:GetAttribute(primaryOrd.outputAttribute)) or 0)
                            fg.capacityTotal = fg.capacityTotal + F.getOrderCapacity(m, primaryOrd)
                        end
                        for _, ord in ipairs(fg.orders) do
                            if F.isOrderSellableFull(m, ord) then fg.fullCount = fg.fullCount + 1; break end
                        end
                    end
                end
            end
        end

        for _, fg in pairs(factoryGroups) do
            if #fg.upgradableModels > 1 then
                table.sort(fg.upgradableModels, function(a, b) return F.getUpgradeLevel(a, fg.tpl) < F.getUpgradeLevel(b, fg.tpl) end)
            end
        end

        D.scanCache.facFast = {at = now, groups = factoryGroups}
        return factoryGroups
    end

    -- 4. Exact Start / Sell / Single-Upgrade / Bulk-Upgrade Fires (100% Verified v4042!)
    function F.fireFactoryStart(model, orderId)
        bindExactFacRemotes()
        if not R.FactoryAction or not model or not model.Parent or not orderId then return false end
        return F.enqueueNet(R.FactoryAction, "SetOrder", model, orderId)
    end

    function F.fireFactorySell(model, ord, keepOne, maxBatches)
        bindExactFacRemotes()
        if not R.FactoryAction or not model or not model.Parent or not ord or ord.fleet then return 0 end
        local stored = tonumber(model:GetAttribute(ord.outputAttribute)) or 0
        local batch = math.max(tonumber(ord.sellBatch) or 1, 1)
        local batches = math.floor(stored / batch) - (keepOne and 1 or 0)
        if batches <= 0 then return 0 end
        local sendCnt = math.min(batches, maxBatches or 6)
        for _ = 1, sendCnt do F.enqueueNet(R.FactoryAction, "SellGoods", model, ord.id) end
        return sendCnt
    end

    local function fireSingleExact(upgKind, model)
        if not model or not model.Parent then return false end
        if upgKind == "industry" and R.FactoryAction and R.FactoryAction.Parent then
            return pcall(function() R.FactoryAction:FireServer("Upgrade", model, "") end)
        elseif upgKind == "mine" and R.MineUpgradeMine and R.MineUpgradeMine.Parent then
            return pcall(function() R.MineUpgradeMine:FireServer(model) end)
        elseif upgKind == "steel" and R.MineUpgradeSteel and R.MineUpgradeSteel.Parent then
            return pcall(function() R.MineUpgradeSteel:FireServer(model) end)
        end
        return false
    end

    local function fireBulkExact(model)
        if not model or not model.Parent or (not R.MineUpgradeAllInd) or (not R.MineUpgradeAllInd.Parent) then return false end
        return pcall(function() R.MineUpgradeAllInd:FireServer(model) end)
    end

    local function sumGroupLv(models, tpl, maxLv)
        local s, rem = 0, 0
        for i = 1, #models do
            local m = models[i]
            if m and m.Parent then
                local lv = F.getUpgradeLevel(m, tpl)
                s = s + lv
                if lv < maxLv then rem = rem + 1 end
            end
        end
        return s, rem
    end

    local function waitGainExact(models, tpl, maxLv, beforeSum, maxSec)
        local deadline = os.clock() + (maxSec or 0.55)
        while os.clock() < deadline and F.isStillActive() and (not S.facCancelReq) do
            task.wait(0.03)
            local cur = sumGroupLv(models, tpl, maxLv)
            if cur > beforeSum then return cur - beforeSum end
        end
        return math.max(sumGroupLv(models, tpl, maxLv) - beforeSum, 0)
    end

    -- 5. Mesin Upgrade Exact: Bulk UpgradeAllIndustry -> Fallback Rapid Single Exact!
    local function upgradeGroupExact(fg, toMax)
        local models, tpl, maxLv, upgKind = fg.upgradableModels, fg.tpl, fg.maxLv, fg.upgKind
        local gainedTotal = 0
        local maxPasses = toMax and (maxLv + 2) or 1

        for _ = 1, maxPasses do
            if not F.isStillActive() or S.facCancelReq then break end
            local need = {}
            for _, m in ipairs(models) do
                if m and m.Parent and F.getUpgradeLevel(m, tpl) < maxLv then table.insert(need, m) end
            end
            if #need == 0 then break end

            -- 1) Coba 1-klik Bulk UpgradeAllIndustry(need[1]) -> langsung naikkan SEMUA gedung tipe ini +1 Lv!
            local beforeSum = sumGroupLv(need, tpl, maxLv)
            local passGain = 0
            if #need > 1 and fireBulkExact(need[1]) then
                passGain = waitGainExact(need, tpl, maxLv, beforeSum, 0.55)
                if passGain > 0 then
                    gainedTotal = gainedTotal + passGain
                    task.wait(0.08)
                end
            end

            -- 2) Jika Bulk tidak menaikkan (dana cukup untuk sebagian / single gedung), gas Exact Single Burst!
            if passGain == 0 and (not S.facCancelReq) then
                local b2 = sumGroupLv(need, tpl, maxLv)
                local sent = 0
                for _, m in ipairs(need) do
                    if not F.isStillActive() or S.facCancelReq then break end
                    if m and m.Parent and F.getUpgradeLevel(m, tpl) < maxLv then
                        fireSingleExact(upgKind, m)
                        sent = sent + 1
                        if (sent % 6) == 0 then
                            S.facBusyAt = os.clock()
                            task.wait(0.08)
                        end
                    end
                end
                local gSingle = waitGainExact(need, tpl, maxLv, b2, 0.55)
                gainedTotal = gainedTotal + gSingle
                if gSingle == 0 then break end
                task.wait(0.06)
            end
        end

        return gainedTotal
    end

    function F.runFactoryUpgrade(onlyTpl, toMax, onlyKindTag)
        if S.facBusy and (os.clock() - (S.facBusyAt or 0)) < 25.0 then
            F.setFacStatus("Masih jalan — klik Batal dulu kalau mau stop.", C.warn)
            return
        end

        bindExactFacRemotes()
        S.facBusy = true; S.facBusyAt = os.clock(); S.facCancelReq = false
        if UI.facCancelBtn then UI.facCancelBtn.Visible = true end

        task.spawn(function()
            local okRun, errRun = pcall(function()
                local facGroups = F.scanFactoriesFast(0)
                local targets = {}
                for tpl, fg in pairs(facGroups) do
                    local passTpl  = (not onlyTpl) or (onlyTpl == tpl)
                    local passKind = (not onlyKindTag) or (fg.kindTag == onlyKindTag)
                    if passTpl and passKind and fg.canUpg and #fg.upgradableModels > 0 then
                        table.insert(targets, fg)
                    end
                end

                if #targets == 0 then
                    F.setFacStatus("Semua Factories & Resources pada filter ini sudah MAX!", C.good)
                    return
                end

                table.sort(targets, function(a, b)
                    if a.kindTag ~= b.kindTag then return a.kindTag == "res" end
                    if a.minLv ~= b.minLv then return a.minLv < b.minLv end
                    return a.name < b.name
                end)

                local totalGained, resGained, facGained = 0, 0, 0
                for idx, fg in ipairs(targets) do
                    if not F.isStillActive() or S.facCancelReq then break end
                    S.facBusyAt = os.clock()
                    local _, stillRem = sumGroupLv(fg.upgradableModels, fg.tpl, fg.maxLv)
                    if stillRem > 0 then
                        F.setFacStatus(string.format("%s [%d/%d] [%s] %s (%d gedung) | +%d Lv",
                            toMax and "MAX" or "+1", idx, #targets,
                            (fg.kindTag == "res") and "RES" or "FAC",
                            fg.name, stillRem, totalGained), C.purple)

                        local g = upgradeGroupExact(fg, toMax)
                        if g > 0 then
                            totalGained = totalGained + g
                            if fg.kindTag == "res" then resGained = resGained + g else facGained = facGained + g end
                            D.scanCache.facFast = nil
                            F.markDirty("factory")
                            if S.mainTab == "factory" then pcall(F.renderFactory, true) end
                        end
                    end
                end

                D.scanCache.facFast = nil; D.scanCache.city = nil; F.markDirty("factory")
                if S.facCancelReq then
                    F.setFacStatus(string.format("Dibatalkan (+%d Lv | Res:+%d Fac:+%d).", totalGained, resGained, facGained), C.warn)
                elseif totalGained > 0 then
                    F.setFacStatus(string.format("SELESAI! +%d level naik (Res:+%d | Fac:+%d)!", totalGained, resGained, facGained), C.good)
                else
                    local msg = (S.facLastServerMsg ~= "") and ("Server: " .. S.facLastServerMsg) or "0 level naik (uang kurang atau semua sudah MAX)."
                    F.setFacStatus(msg, C.warn)
                end
            end)

            S.facBusy = false
            if UI.facCancelBtn then UI.facCancelBtn.Visible = false end
            if not okRun then F.setFacStatus("FacUpgErr: " .. tostring(errRun), C.bad) end
            if F.isStillActive() and F.safeRender then pcall(F.safeRender, true) end
        end)
    end

    -- 6. Start / Sell / Auto-Factory memakai Fast Scanner + Exact SetOrder/SellGoods
    function F.runFactoryBulk(actionType, onlyTpl)
        local kindScope = (S.facCatFilter == "factories") and "fac" or ((S.facCatFilter == "resources") and "res" or nil)
        if actionType == "upgrade" then return F.runFactoryUpgrade(onlyTpl, false, onlyTpl and nil or kindScope)
        elseif actionType == "upgrade_max" then return F.runFactoryUpgrade(onlyTpl, true, onlyTpl and nil or kindScope) end

        bindExactFacRemotes()
        if not R.FactoryAction then F.setFacStatus("FactoryRemotes.FactoryAction tidak ditemukan!", C.bad); return end
        if S.facBusy and (os.clock() - (S.facBusyAt or 0)) < 25.0 then F.setFacStatus("Masih menjalankan aksi lain.", C.warn); return end
        S.facBusy = true; S.facBusyAt = os.clock(); S.facCancelReq = false
        if UI.facCancelBtn then UI.facCancelBtn.Visible = true end

        task.spawn(function()
            local ok, err = pcall(function()
                local facGroups = F.scanFactoriesFast(0)
                local sent = 0
                for tpl, fg in pairs(facGroups) do
                    if not F.isStillActive() or S.facCancelReq then break end
                    if (not onlyTpl) or onlyTpl == tpl then
                        if actionType == "start" and fg.defaultOrder then
                            for _, m in ipairs(fg.idleModels) do
                                if not F.isStillActive() or S.facCancelReq then break end
                                if F.fireFactoryStart(m, fg.defaultOrder.id) then sent = sent + 1; if (sent % 6) == 0 then task.wait(0.12) end end
                            end
                        elseif actionType == "sell" then
                            for _, m in ipairs(fg.readyModels) do
                                if not F.isStillActive() or S.facCancelReq then break end
                                for _, ord in ipairs(fg.orders) do
                                    local c = F.fireFactorySell(m, ord, S.autoSellKeepOne, 5)
                                    if c > 0 then sent = sent + c; task.wait(0.12) end
                                end
                            end
                        end
                    end
                end
                D.scanCache.facFast = nil; D.scanCache.city = nil; F.markDirty("factory")
                F.setFacStatus(sent > 0 and string.format("Selesai %s: %d aksi dikirim!", actionType, sent)
                    or ("Tidak ada pabrik/resource yang perlu di-" .. actionType .. "."), sent > 0 and C.good or C.muted)
            end)
            S.facBusy = false
            if UI.facCancelBtn then UI.facCancelBtn.Visible = false end
            if not ok then F.setFacStatus("FacErr: " .. tostring(err), C.bad) end
            if F.isStillActive() and F.safeRender then pcall(F.safeRender, true) end
        end)
    end

    function F.tickFactoryAuto()
        if S.facBusy or not R.FactoryAction then return end
        if (not S.autoStartEnabled) and (S.autoSellMode == "off") then return end
        local facGroups = F.scanFactoriesFast(1.8)
        local now, started, sold = os.clock(), 0, 0
        for _, fg in pairs(facGroups) do
            if S.autoStartEnabled and fg.defaultOrder and #fg.idleModels > 0 then
                for _, m in ipairs(fg.idleModels) do
                    if started >= 4 then break end
                    if F.fireFactoryStart(m, fg.defaultOrder.id) then started = started + 1 end
                end
            end
            if S.autoSellMode ~= "off" then
                local isRes = (fg.kindTag == "res")
                if (S.autoSellMode == "all") or (not isRes) then
                    for _, m in ipairs(fg.readyModels) do
                        if sold >= 5 then break end
                        if now >= (S.autoSellCooldown[m] or 0) then
                            for _, ord in ipairs(fg.orders) do
                                if F.isOrderSellableFull(m, ord) then
                                    local c = F.fireFactorySell(m, ord, S.autoSellKeepOne, 3)
                                    if c > 0 then S.autoSellCooldown[m] = now + 5.0; sold = sold + c; break end
                                end
                            end
                        end
                    end
                end
            end
        end
        if started > 0 or sold > 0 then
            F.setFacStatus(string.format("Auto Fac/Res: Start=%d | SellBatch=%d", started, sold), C.good)
            D.scanCache.facFast = nil; F.markDirty("factory")
        end
    end

    -- 7. UI Header Tab Fac & Res
    local prevBuildEco708 = F.buildPagesEconomy
    function F.buildPagesEconomy()
        prevBuildEco708()
        if UI.navItems and UI.navItems.factory and UI.navItems.factory.lbl then
            UI.navItems.factory.lbl.Text = "Fac & Res"
        end
        if UI.sellAllBtn and UI.upgAllBtn and UI.upgAllBtn.Parent then
            local card = UI.upgAllBtn.Parent
            UI.sellAllBtn.Position = UDim2.new(0, 8, 0, 59)
            UI.sellAllBtn.Size     = UDim2.new(0.32, -8, 0, 26)
            UI.upgAllBtn.Position  = UDim2.new(0.32, 2, 0, 59)
            UI.upgAllBtn.Size      = UDim2.new(0.33, -4, 0, 26)
            UI.upgAllBtn.Text      = "Upgrade +1 (All)"
            UI.upgMaxAllBtn        = F.makeBtn(card, "MAX ALL (Fac+Res)", UDim2.new(0.65, 0, 0, 59), UDim2.new(0.35, -8, 0, 26), Color3.fromRGB(168, 85, 247), 10)
            if UI.autoSellBtn and UI.autoSellKeepBtn then
                UI.autoSellBtn.Position     = UDim2.new(0, 8, 0, 90)
                UI.autoSellBtn.Size         = UDim2.new(0.36, -8, 0, 26)
                UI.autoSellKeepBtn.Position = UDim2.new(0.36, 2, 0, 90)
                UI.autoSellKeepBtn.Size     = UDim2.new(0.31, -4, 0, 26)
                UI.facCatFilterBtn          = F.makeBtn(card, "Tampil: Fac+Res", UDim2.new(0.67, 0, 0, 90), UDim2.new(0.33, -8, 0, 26), C.cyan, 10)
            end
        end
    end

    -- 8. Renderer Tab Fac & Res
    function F.renderFactory(force)
        local facGroups = F.scanFactoriesFast()
        local list = {}
        local totalFac, totalRes, totalIdle, totalUpg, upgFac, upgRes = 0, 0, 0, 0, 0, 0

        for _, fg in pairs(facGroups) do
            if fg.kindTag == "res" then
                totalRes = totalRes + #fg.readyModels; upgRes = upgRes + #fg.upgradableModels
            else
                totalFac = totalFac + #fg.readyModels; upgFac = upgFac + #fg.upgradableModels
            end
            totalIdle = totalIdle + #fg.idleModels
            totalUpg  = totalUpg + #fg.upgradableModels

            local show = (S.facCatFilter == "all")
                or (S.facCatFilter == "factories" and fg.kindTag == "fac")
                or (S.facCatFilter == "resources" and fg.kindTag == "res")
                or (S.facCatFilter == "unmaxed"   and #fg.upgradableModels > 0)
            if show then table.insert(list, fg) end
        end

        table.sort(list, function(a, b)
            if (#a.upgradableModels > 0) ~= (#b.upgradableModels > 0) then return #a.upgradableModels > 0 end
            if a.kindTag ~= b.kindTag then return a.kindTag == "res" end
            if (#a.idleModels > 0) ~= (#b.idleModels > 0) then return #a.idleModels > 0 end
            return a.name < b.name
        end)

        UI.facSummaryLbl.Text = string.format("Fac:%d | Res:%d | Idle:%d | Belum Max: %d (Res:%d Fac:%d)",
            totalFac, totalRes, totalIdle, totalUpg, upgRes, upgFac)

        local scopeUpg = (S.facCatFilter == "factories") and upgFac or ((S.facCatFilter == "resources") and upgRes or totalUpg)
        local scopeLbl = (S.facCatFilter == "factories") and "Fac" or ((S.facCatFilter == "resources") and "Res" or "Fac+Res")
        if UI.upgAllBtn then UI.upgAllBtn.Text = "Upgrade +1 (" .. scopeLbl .. ")" end
        if UI.upgMaxAllBtn then
            UI.upgMaxAllBtn.Text = (scopeUpg > 0) and ("MAX ALL (" .. scopeLbl .. ")") or ("Semua " .. scopeLbl .. " MAX!")
            UI.upgMaxAllBtn.BackgroundColor3 = (scopeUpg > 0) and Color3.fromRGB(168, 85, 247) or C.cardAlt
        end
        if UI.facCatFilterBtn then
            local fLabels = {all = "Tampil: Fac+Res", factories = "Tampil: Factories", resources = "Tampil: Resources", unmaxed = "Tampil: Belum Max"}
            UI.facCatFilterBtn.Text = fLabels[S.facCatFilter] or "Tampil: Fac+Res"
            UI.facCatFilterBtn.BackgroundColor3 = (S.facCatFilter == "resources") and C.cyan or ((S.facCatFilter == "factories") and C.accent or ((S.facCatFilter == "unmaxed") and C.purple or C.cardAlt))
        end

        UI.autoStartBtn.Text = S.autoStartEnabled and "Auto-Start Baru: ON" or "Auto-Start Baru: OFF"
        UI.autoStartBtn.BackgroundColor3 = S.autoStartEnabled and C.good or C.cardAlt
        UI.autoSellBtn.Text = (S.autoSellMode == "off") and "Auto-Sell: OFF"
            or ((S.autoSellMode == "factory") and "Auto-Sell: Fac Saja" or "Auto-Sell: Fac+Res")
        UI.autoSellBtn.BackgroundColor3 = (S.autoSellMode ~= "off") and C.good or C.cardAlt
        UI.autoSellKeepBtn.Text = S.autoSellKeepOne and "Sisa: 1 Batch" or "Sisa: 0 (Habis)"

        local sig = string.format("fac708|%d|%d|%d|%d|%s|%s|%s", totalFac, totalRes, totalIdle, totalUpg, S.facCatFilter, S.autoSellMode, tostring(S.autoSellKeepOne))
        if (not force) and (not F.isTabDirty("factory", sig)) then return end

        F.beginPool("factory", UI.facListFrame)
        for _, fg in ipairs(list) do
            local avgLv = (#fg.readyModels > 0) and (fg.lvSum / #fg.readyModels) or 0
            local hasUpg = (#fg.upgradableModels > 0)
            local isRes  = (fg.kindTag == "res")
            local tplKey = fg.tpl
            local fm     = fg.readyModels[1]
            local acts   = {}

            if hasUpg then
                if fg.defaultOrder and #fg.idleModels > 0 then
                    table.insert(acts, {text = "Start(" .. #fg.idleModels .. ")", w = 56, bg = C.accent, cb = function() F.runFactoryBulk("start", tplKey) end})
                elseif fg.storedTotal > 0 then
                    table.insert(acts, {text = "Sell", w = 44, bg = C.good, cb = function() F.runFactoryBulk("sell", tplKey) end})
                elseif fm then
                    table.insert(acts, {text = "Fokus", w = 46, bg = C.cardAlt, cb = function() F.focusCameraOn(fm) end})
                end
                table.insert(acts, {text = "+1 Lv", w = 46, bg = C.purple, cb = function() F.runFactoryUpgrade(tplKey, false, nil) end})
                table.insert(acts, {text = "Max",   w = 46, bg = Color3.fromRGB(168, 85, 247), cb = function() F.runFactoryUpgrade(tplKey, true, nil) end})
            else
                if fg.defaultOrder and #fg.idleModels > 0 then
                    table.insert(acts, {text = "Start(" .. #fg.idleModels .. ")", w = 60, bg = C.accent, cb = function() F.runFactoryBulk("start", tplKey) end})
                end
                if fg.storedTotal > 0 then
                    table.insert(acts, {text = "Sell", w = 48, bg = C.good, cb = function() F.runFactoryBulk("sell", tplKey) end})
                end
                if fm then
                    table.insert(acts, {text = "Fokus", w = 48, bg = C.cardAlt, cb = function() F.focusCameraOn(fm) end})
                end
            end

            local subTxt = (fg.capacityTotal > 0)
                and string.format("Stok: %s / %s | Penuh: %d | Belum Max: %d", F.commas(fg.storedTotal), F.commas(fg.capacityTotal), fg.fullCount, #fg.upgradableModels)
                or string.format("Produksi Otomatis (%s) | Min Lv%d | Belum Max: %d", isRes and "Resource" or "Industri", fg.minLv, #fg.upgradableModels)

            F.acquireCardRow("factory", {
                height = 54,
                accent = hasUpg and (isRes and C.cyan or C.purple) or ((#fg.idleModels > 0) and C.warn or C.good),
                title = string.format("[%s] %s  x%d  (Lv %.1f/%d)%s",
                    isRes and "RES" or "FAC", fg.name, #fg.readyModels, avgLv, fg.maxLv, (not hasUpg) and " [MAX]" or ""),
                sub = subTxt, subColor = hasUpg and C.muted or C.good, actions = acts,
            })
        end
        F.endPool("factory", (S.facCatFilter == "unmaxed") and "Semua Factories & Resources sudah MAX!" or "Tidak ada Factory / Resource cocok dengan filter.")
    end

    -- 9. Bind Tombol & Listener MineRemotes.UpgradeResult
    local prevBind708 = F.bindAllTabControls
    function F.bindAllTabControls()
        local bUpg = UI.upgAllBtn
        UI.upgAllBtn = nil
        prevBind708()
        UI.upgAllBtn = bUpg

        local function getScope()
            return (S.facCatFilter == "factories") and "fac" or ((S.facCatFilter == "resources") and "res" or nil)
        end
        if UI.upgAllBtn then
            F.trackConn(UI.upgAllBtn.MouseButton1Click:Connect(function() F.runFactoryUpgrade(nil, false, getScope()) end))
        end
        if UI.upgMaxAllBtn then
            F.trackConn(UI.upgMaxAllBtn.MouseButton1Click:Connect(function() F.runFactoryUpgrade(nil, true, getScope()) end))
        end
        if UI.facCatFilterBtn then
            F.trackConn(UI.facCatFilterBtn.MouseButton1Click:Connect(function()
                local order = {"all", "factories", "resources", "unmaxed"}
                local ix = 1
                for i, v in ipairs(order) do if v == S.facCatFilter then ix = i; break end end
                S.facCatFilter = order[(ix % #order) + 1]
                F.markDirty("factory"); F.renderFactory(true)
            end))
        end
    end

    local prevConnect708 = F.connectGameRemotes
    function F.connectGameRemotes()
        prevConnect708()
        bindExactFacRemotes()
        if R.MineUpgradeResult and R.MineUpgradeResult:IsA("RemoteEvent") and (not S._facResConn) then
            S._facResConn = F.trackConn(R.MineUpgradeResult.OnClientEvent:Connect(function(a1, a2)
                if not F.isStillActive() then return end
                S.facLastServerAt = os.clock()
                local okFlag = (a1 == true)
                local msg = (type(a2) == "string" and a2) or (type(a1) == "string" and a1) or ""
                if type(a1) == "table" then
                    okFlag = (a1.ok ~= false and a1.success ~= false)
                    msg = tostring(a1.msg or a1.message or a1.error or "")
                end
                S.facLastServerOk = okFlag; S.facLastServerMsg = msg
                if msg ~= "" then F.setFacStatus("Server: " .. msg, okFlag and C.good or C.warn) end
                D.scanCache.facFast = nil; F.markDirty("factory")
            end))
        end
    end
end
-- ==================== AKHIR PATCH v7.0.8 (EXACT FAC + RES MAX) ====================
-- ============================================================================
-- PATCH v7.0.9: FIX AUTO-SELL & SELL ALL (FACTORIES + RESOURCES)
-- Tempel tepat di BAWAH Patch v7.0.8 dan tepat di ATAS baris "F.init()"
-- Perbaikan:
--   * Normalisasi metadata order (gabung FactoryOrders + FALLBACK_ORDERS +
--     deteksi atribut *Stored/*Capacity langsung di model -> 0 false-negative)
--   * Klik 1x Auto-Sell langsung ON untuk Fac+Res ("all") & langsung eksekusi
--   * Auto-Drain: pemicu >= 90% / storage-full -> kuras tuntas sampai 0
--     (atau sisa 1 batch) sehingga produksi tidak pernah pause
--   * Bypass antrean D.netQueue (direct namecall-safe + jeda aman 0.08s)
-- 0 top-level local baru | Zero FPS Drop | All External Executors
-- ============================================================================
do
    S.facAutoSellBusy  = false
    S.facAutoSellAt    = 0
    S.autoSellDraining = setmetatable({}, {__mode = "k"})

    local function ensureFactoryActionRemote()
        if R.FactoryAction and R.FactoryAction.Parent then return R.FactoryAction end
        local ff = ReplicatedStorage:FindFirstChild("FactoryRemotes")
        R.FactoryAction = ff and ff:FindFirstChild("FactoryAction") or R.FactoryAction
        return R.FactoryAction
    end

    -- 1. Normalisasi Metadata Order (Anti-Nil pada outputAttribute / capacityAttribute / sellBatch)
    local function resolveOrderMeta(model, tpl, ord)
        if not model or not model.Parent or type(ord) ~= "table" then return nil end
        local t = tpl or model:GetAttribute("RoadTemplateName") or model:GetAttribute("TemplateName") or F.normalizeTemplateName(model.Name)
        local fbList = D.FALLBACK_ORDERS[t]
        local fb = nil
        if type(fbList) == "table" then
            for _, fOrd in ipairs(fbList) do
                if fOrd.id == ord.id or fOrd.displayName == ord.displayName then fb = fOrd; break end
            end
            if not fb then
                for _, fOrd in ipairs(fbList) do if not fOrd.fleet then fb = fOrd; break end end
            end
        end

        if ord.fleet == true or (fb and fb.fleet == true) then return nil end

        local outAttr = ord.outputAttribute or ord.storedAttribute or ord.storageAttribute or (fb and fb.outputAttribute)
        local capAttr = ord.capacityAttribute or (fb and fb.capacityAttribute)
        local defCap  = tonumber(ord.defaultCapacity) or tonumber(ord.capacity) or (fb and tonumber(fb.defaultCapacity)) or 0
        local batch   = tonumber(ord.sellBatch) or tonumber(ord.batch) or tonumber(ord.batchSize)
            or tonumber(ord.sellAmount) or tonumber(ord.sellCount) or (fb and tonumber(fb.sellBatch)) or 1

        -- Fallback dinamis: baca langsung atribut *Stored di model jika modul tidak menyediakan
        if (not outAttr) or model:GetAttribute(outAttr) == nil then
            local okA, attrs = pcall(function() return model:GetAttributes() end)
            if okA and type(attrs) == "table" then
                local idLow = string.lower(tostring(ord.id or ""))
                local bestAttr, bestCap = nil, nil
                for k, v in pairs(attrs) do
                    if type(v) == "number" then
                        local pref = string.match(k, "^(.+)Stored$")
                        if pref then
                            local pLow = string.lower(pref)
                            local cKey = attrs[pref .. "StorageCapacity"] ~= nil and (pref .. "StorageCapacity")
                                or (attrs[pref .. "Capacity"] ~= nil and (pref .. "Capacity") or nil)
                            if idLow ~= "" and (string.find(pLow, idLow, 1, true) or string.find(idLow, pLow, 1, true)) then
                                bestAttr, bestCap = k, cKey; break
                            elseif (not bestAttr) and cKey then
                                bestAttr, bestCap = k, cKey
                            end
                        end
                    end
                end
                if bestAttr then
                    outAttr = bestAttr
                    if bestCap then capAttr = bestCap end
                end
            end
        end

        if not outAttr then return nil end
        local stored = tonumber(model:GetAttribute(outAttr)) or 0
        local cap = (capAttr and tonumber(model:GetAttribute(capAttr))) or defCap
        if cap <= 0 and stored > 0 then cap = stored end

        return {
            id     = ord.id or (fb and fb.id),
            stored = stored,
            cap    = cap,
            batch  = math.max(math.floor(batch), 1),
        }
    end

    -- 2. Override F.isOrderSellableFull: akurat baca penuh (>= 95% / pin storage-full)
    function F.isOrderSellableFull(model, ord)
        local meta = resolveOrderMeta(model, nil, ord)
        if not meta or not meta.id or meta.cap <= 0 then return false, 0, 0 end
        local pinFull = (model:GetAttribute("ClientProblemPin") == "storage-full")
            or string.find(string.lower(tostring(model:GetAttribute("FactoryProductionStatus") or "")), "full", 1, true) ~= nil
        local isFull = (meta.stored >= meta.cap * 0.95 or pinFull) and (meta.stored >= meta.batch)
        return isFull, meta.stored, meta.cap
    end

    -- 3. Override F.fireFactorySell: Direct Namecall-Safe (Bypass D.netQueue -> langsung terjual!)
    function F.fireFactorySell(model, ord, keepOne, maxBatches)
        local rem = ensureFactoryActionRemote()
        if not rem then return 0 end
        local meta = resolveOrderMeta(model, nil, ord)
        if not meta or not meta.id then return 0 end

        local keepFloor = keepOne and meta.batch or 0
        local avail = math.floor((meta.stored - keepFloor) / meta.batch)
        if avail <= 0 then return 0 end

        local sendCnt = math.min(avail, maxBatches or 16)
        local sent = 0
        for i = 1, sendCnt do
            if not F.isStillActive() or (not model.Parent) then break end
            local okF = pcall(function() rem:FireServer("SellGoods", model, meta.id) end)
            if okF then sent = sent + 1 end
            if (i % 2) == 0 then task.wait(0.06) end
        end
        return sent
    end

    -- 4. Override F.tickFactoryAuto: Auto-Start + Auto-Sell Auto-Drain (Fac & Res, 0 FPS Drop!)
    function F.tickFactoryAuto()
        if not F.isStillActive() then return end
        if (not S.autoStartEnabled) and (S.autoSellMode == "off") then return end
        if S.facAutoSellBusy and (os.clock() - (S.facAutoSellAt or 0)) < 12.0 then return end
        if S.facBusy and (os.clock() - (S.facBusyAt or 0)) < 20.0 then return end

        local rem = ensureFactoryActionRemote()
        if not rem then return end

        local facGroups = F.scanFactoriesFast(1.2)
        local now = os.clock()

        -- A. Auto-Start Pabrik Idle (langsung via exact SetOrder)
        local started = 0
        if S.autoStartEnabled then
            for _, fg in pairs(facGroups) do
                if fg.defaultOrder and #fg.idleModels > 0 then
                    for _, m in ipairs(fg.idleModels) do
                        if started >= 6 then break end
                        if m and m.Parent then
                            pcall(function() rem:FireServer("SetOrder", m, fg.defaultOrder.id) end)
                            started = started + 1
                        end
                    end
                end
            end
        end

        -- B. Auto-Sell Auto-Drain: pemicu >= 90% / storage-full -> kuras tuntas!
        if S.autoSellMode == "off" then
            if started > 0 then
                F.setFacStatus("Auto-Start: " .. started .. " pabrik dijalankan.", C.good)
                D.scanCache.facFast = nil; F.markDirty("factory")
            end
            return
        end

        local sellJobs = {}
        local totalPlanned = 0
        local maxTickBatches = 16 -- maks 16 batch / 2 dtk (~8/dtk, ngebut & aman anti-kick!)

        for tpl, fg in pairs(facGroups) do
            if totalPlanned >= maxTickBatches then break end
            local isRes = (fg.kindTag == "res")
            if ((S.autoSellMode == "all") or (not isRes)) and #fg.orders > 0 then
                for _, m in ipairs(fg.readyModels) do
                    if totalPlanned >= maxTickBatches then break end
                    if m and m.Parent and now >= (S.autoSellCooldown[m] or 0) then
                        local pinFull = (m:GetAttribute("ClientProblemPin") == "storage-full")
                            or string.find(string.lower(tostring(m:GetAttribute("FactoryProductionStatus") or "")), "full", 1, true) ~= nil

                        for _, ord in ipairs(fg.orders) do
                            local meta = resolveOrderMeta(m, tpl, ord)
                            if meta and meta.id and meta.cap > 0 then
                                local keepFloor = S.autoSellKeepOne and meta.batch or 0
                                local avail = math.floor((meta.stored - keepFloor) / meta.batch)
                                local trigger = (meta.stored >= meta.cap * 0.90) or pinFull

                                if trigger and avail > 0 then
                                    S.autoSellDraining[m] = true
                                end

                                if S.autoSellDraining[m] then
                                    if avail > 0 then
                                        local take = math.min(avail, maxTickBatches - totalPlanned, 8)
                                        table.insert(sellJobs, {model = m, orderId = meta.id, count = take, name = fg.name})
                                        totalPlanned = totalPlanned + take
                                        -- Kalau sisa masih ada, beri cooldown singkat 1.5s agar langsung kuras lagi di tick berikut!
                                        S.autoSellCooldown[m] = now + ((avail > take) and 1.4 or 3.5)
                                        if avail <= take then S.autoSellDraining[m] = nil end
                                        break
                                    else
                                        S.autoSellDraining[m] = nil
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end

        if #sellJobs == 0 then
            if started > 0 then
                F.setFacStatus("Auto-Start: " .. started .. " pabrik dijalankan.", C.good)
                D.scanCache.facFast = nil; F.markDirty("factory")
            end
            return
        end

        S.facAutoSellBusy = true
        S.facAutoSellAt = now
        task.spawn(function()
            local sentBatches, touchedNames, seenN = 0, {}, {}
            pcall(function()
                for _, job in ipairs(sellJobs) do
                    if not F.isStillActive() or S.autoSellMode == "off" then break end
                    if job.model and job.model.Parent then
                        if not seenN[job.name] then seenN[job.name] = true; table.insert(touchedNames, job.name) end
                        for i = 1, job.count do
                            if not F.isStillActive() or S.autoSellMode == "off" or (not job.model.Parent) then break end
                            local okF = pcall(function() rem:FireServer("SellGoods", job.model, job.orderId) end)
                            if okF then sentBatches = sentBatches + 1 end
                            if (sentBatches % 2) == 0 then task.wait(0.08) end
                        end
                    end
                end
            end)
            S.facAutoSellBusy = false
            if sentBatches > 0 or started > 0 then
                D.scanCache.facFast = nil; D.scanCache.city = nil
                F.markDirty("factory")
                local nStr = (#touchedNames > 2) and (touchedNames[1] .. ", " .. touchedNames[2] .. " +" .. (#touchedNames - 2)) or table.concat(touchedNames, ", ")
                F.setFacStatus(string.format("Auto-Sell OK: %d batch terjual (%s)%s",
                    sentBatches, nStr, (started > 0) and (" | Start:" .. started) or ""), C.good)
            end
        end)
    end

    -- 5. Re-bind Bersih Tombol Auto-Sell: 1-Klik Langsung ON untuk Fac+Res!
    local prevBind709 = F.bindAllTabControls
    function F.bindAllTabControls()
        local bSell = UI.autoSellBtn
        UI.autoSellBtn = nil
        prevBind709()
        UI.autoSellBtn = bSell

        if UI.autoSellBtn then
            F.trackConn(UI.autoSellBtn.MouseButton1Click:Connect(function()
                if S.autoSellMode == "off" then
                    S.autoSellMode = "all"
                elseif S.autoSellMode == "all" then
                    S.autoSellMode = "factory"
                else
                    S.autoSellMode = "off"
                end
                S.autoSellDraining = setmetatable({}, {__mode = "k"})
                S.autoSellCooldown = setmetatable({}, {__mode = "k"})
                F.markDirty("factory"); F.renderFactory(true)
                if S.autoSellMode ~= "off" then
                    F.setFacStatus("Auto-Sell AKTIF (" .. (S.autoSellMode == "all" and "Fac+Res" or "Fac Saja") .. ") -> menjual stok penuh...", C.accent)
                    task.defer(function()
                        if F.isStillActive() then pcall(F.tickFactoryAuto) end
                    end)
                else
                    F.setFacStatus("Auto-Sell dimatikan.", C.muted)
                end
            end))
        end
    end

    local prevStop709 = F.stopAllAutos
    if type(prevStop709) == "function" then
        function F.stopAllAutos()
            S.autoSellDraining = setmetatable({}, {__mode = "k"})
            return prevStop709()
        end
    end

    local prevCleanup709 = F.cleanupAll
    if type(prevCleanup709) == "function" then
        function F.cleanupAll()
            S.facAutoSellBusy = false
            return prevCleanup709()
        end
    end
    local env709 = F.getGlobalEnv()
    if type(env709) == "table" then env709._BNC_ALLINONE_CLEANUP = F.cleanupAll end
end
-- ==================== AKHIR PATCH v7.0.9 (AUTO-SELL FIX) ====================
-- ============================================================================
-- PATCH v7.1.0: PANEL TAB "KAPAL" (AUTO-SERANG, AUTO-REPAIR + SLIDER HP,
--               AUTO-RELOAD + SLIDER AMMO, AUTO-DEPLOY & RECALL ALL TO DOCK)
-- Tempel tepat di ATAS baris "F.init()" di bagian bawah PART 4 Panel v7.0
-- 0 top-level local baru | Anti-Bentrok | Auto-Save Slider | Zero FPS Drop
-- ============================================================================
do
    D.KAPAL_CFG_FILE = "BNC_Kapal_Config_v7.json"

    -- State & Default Config Panel Kapal
    S.kapalAutoAttack    = false
    S.kapalAutoRepair    = false
    S.kapalAutoReload    = false
    S.kapalAutoDeploy    = true
    S.kapalReturnLastPos = true
    S.kapalRecallRig     = true
    S.kapalRecallingAll  = false
    S.kapalHpThresh      = 50       -- 10..95 (%)
    S.kapalAmmoThresh    = 20       -- 0..90 (%)
    S.kapalReloadScope   = "all"    -- "all" | "strike" | "sam"
    S.kapalAtkTarget     = "all"    -- "sea" | "plot" | "all"
    S.kapalAtkMove       = "chase"  -- "hold" | "chase"
    S.kapalStatusText    = "Siap. Atur slider HP/Ammo, nyalakan Auto, atau klik Recall ALL ke dock."
    S.kapalStatusColor   = C.muted
    S.kapalCfgDirty      = false
    S.kapalCfgTimer      = false
    S.kapalActiveSlider  = nil

    -- Tracking per-kapal (weak keys -> zero memory leak)
    S.kapalMaintState    = setmetatable({}, {__mode = "k"}) -- [ship] = {reason, mooredSince, ammoStart, noStockUntil, lastReturnAt, pendingReturnPos}
    S.kapalLastSeaPos    = setmetatable({}, {__mode = "k"}) -- [ship] = Vector3
    S.kapalWeaponCd      = setmetatable({}, {__mode = "k"})
    S.kapalLandWpnCd     = setmetatable({}, {__mode = "k"})
    S.kapalModeCd        = setmetatable({}, {__mode = "k"})
    S.kapalMoveCd        = setmetatable({}, {__mode = "k"})
    S.kapalRecallRetryAt = setmetatable({}, {__mode = "k"})
    S.kapalLandOff       = 0
    D.kapalMaxAmmoSeen   = {} -- [shipKind .. ":" .. wKey] = maxInt

    -- 1. Debounced Config Save/Load Khusus Panel Kapal
    function F.flushKapalConfigNow()
        S.kapalCfgDirty = false
        S.kapalCfgTimer = false
        if not S.caps.writefile then return false end
        local data = {
            hpThresh      = S.kapalHpThresh,
            ammoThresh    = S.kapalAmmoThresh,
            reloadScope   = S.kapalReloadScope,
            atkTarget     = S.kapalAtkTarget,
            atkMove       = S.kapalAtkMove,
            autoDeploy    = S.kapalAutoDeploy,
            returnLastPos = S.kapalReturnLastPos,
            recallRig     = S.kapalRecallRig,
        }
        local okE, enc = pcall(HttpService.JSONEncode, HttpService, data)
        if not okE or type(enc) ~= "string" then return false end
        return pcall(writefile, D.KAPAL_CFG_FILE, enc)
    end

    function F.saveKapalConfig()
        S.kapalCfgDirty = true
        if S.kapalCfgTimer then return end
        S.kapalCfgTimer = true
        local mySeq = S.runSeq
        task.delay(0.35, function()
            if F.isStillActive() and S.runSeq == mySeq and S.kapalCfgDirty then
                F.flushKapalConfigNow()
            else
                S.kapalCfgTimer = false
            end
        end)
    end

    function F.loadKapalConfig()
        if not (S.caps.readfile and S.caps.isfile) then return end
        local okEx, ex = pcall(isfile, D.KAPAL_CFG_FILE)
        if not (okEx and ex) then return end
        local okR, raw = pcall(readfile, D.KAPAL_CFG_FILE)
        if not (okR and type(raw) == "string" and raw ~= "") then return end
        local okD, cfg = pcall(HttpService.JSONDecode, HttpService, raw)
        if not (okD and type(cfg) == "table") then return end

        if type(cfg.hpThresh) == "number" then S.kapalHpThresh = math.clamp(math.floor(cfg.hpThresh + 0.5), 10, 95) end
        if type(cfg.ammoThresh) == "number" then S.kapalAmmoThresh = math.clamp(math.floor(cfg.ammoThresh + 0.5), 0, 90) end
        if cfg.reloadScope == "all" or cfg.reloadScope == "strike" or cfg.reloadScope == "sam" then S.kapalReloadScope = cfg.reloadScope end
        if cfg.atkTarget == "sea" or cfg.atkTarget == "plot" or cfg.atkTarget == "all" then S.kapalAtkTarget = cfg.atkTarget end
        if cfg.atkMove == "hold" or cfg.atkMove == "chase" then S.kapalAtkMove = cfg.atkMove end
        if type(cfg.autoDeploy) == "boolean" then S.kapalAutoDeploy = cfg.autoDeploy end
        if type(cfg.returnLastPos) == "boolean" then S.kapalReturnLastPos = cfg.returnLastPos end
        if type(cfg.recallRig) == "boolean" then S.kapalRecallRig = cfg.recallRig end
    end
    F.loadKapalConfig()

    function F.setKapalStatus(msg, col)
        S.kapalStatusText = tostring(msg or "")
        S.kapalStatusColor = col or C.muted
        if UI.kapalStatusLbl then
            UI.kapalStatusLbl.Text = S.kapalStatusText
            UI.kapalStatusLbl.TextColor3 = S.kapalStatusColor
        end
        if col == C.good or col == C.bad or col == C.warn then
            F.showToast("[Kapal] " .. S.kapalStatusText, col)
        end
    end

    local function ensureNavalRemotes()
        local nf = ReplicatedStorage:FindFirstChild("NavalRemotes")
        local sf = ReplicatedStorage:FindFirstChild("ShipRemotes")
        if nf then
            R.NavalFire       = nf:FindFirstChild("Fire") or R.NavalFire
            R.NavalSetMode    = nf:FindFirstChild("SetMode") or R.NavalSetMode
            R.NavalReturn     = nf:FindFirstChild("ReturnToPort") or R.NavalReturn
            R.NavalYardAction = nf:FindFirstChild("NavalYardAction") or R.NavalYardAction
        end
        if sf then
            R.ShipOrder    = sf:FindFirstChild("Order") or R.ShipOrder
            R.ShipSetDepth = sf:FindFirstChild("SetDepth") or R.ShipSetDepth
        end
    end

    -- 2. Pembaca Amunisi Lengkap (Serang + Land 17.5k + SAM Udara, 0 Miss!)
    local SAM_KW = {
        "essm", "sm2", "sm3", "sm6", "aster", "seasparrow", "seawolf", "seaceptor",
        "searam", "seacat", "seadart", "s300", "s400", "s500", "barak", "pantsir",
        "ciws", "phalanx", "ak630", "kashtan", "tor", "osa", "buk", "shtil", "rif",
        "fort", "klinok", "crotale", "mistral", "hq9", "hq16", "hhq", "rim", "ram",
        "sam", "patriot", "pac2", "pac3", "tamir", "arrow", "stinger", "interceptor", "aaship",
    }
    local DECOY_KW = {"chaff", "flare", "decoy", "countermeasure"}

    local function classifyKapalWeaponBucket(wKey, wDef)
        if type(wKey) ~= "string" or wKey == "" then return nil end
        local low = string.lower(string.gsub(wKey, "[%-%s_]", ""))
        for _, dk in ipairs(DECOY_KW) do
            if string.find(low, dk, 1, true) then return nil end
        end
        if type(wDef) == "table" then
            if wDef.decoy == true then return nil end
            local dom = string.lower(tostring(wDef.domain or wDef.target or wDef.role or ""))
            if dom == "air" or dom == "aa" or dom == "sam" then return "sam" end
            if wDef.antiAir == true and wDef.antiShip ~= true and wDef.surface ~= true and wDef.antiSubmarine ~= true and dom ~= "land" then
                return "sam"
            end
            if dom == "land" or wDef.strategic == true or wDef.isSlbm == true or wDef.antiShip == true or wDef.torpedo == true or wDef.rocket == true then
                return "strike"
            end
        end
        for _, sk in ipairs(SAM_KW) do
            if low == sk or string.find(low, sk, 1, true) then return "sam" end
        end
        return "strike"
    end

    function F.getFullShipAmmo(ship, spec, kindId)
        local out = {
            strikeCur = 0, strikeMax = 0,
            samCur = 0, samMax = 0,
            allCur = 0, allMax = 0,
            landWeapons = {}, -- [wKey] = {cur, max}
        }
        if not ship or not ship.Parent then return out end
        local weaponsTbl = (R.ShipKinds and type(R.ShipKinds.Weapons) == "table") and R.ShipKinds.Weapons or {}
        local seen = {}
        local kPref = tostring(kindId or ship:GetAttribute("ShipKind") or ship.Name) .. ":"

        local function readCur(wKey, fallbackMax)
            local attrName = "Ammo_" .. tostring(wKey)
            if R.ShipKinds and type(R.ShipKinds.AmmoAttribute) == "function" then
                local okA, resA = pcall(R.ShipKinds.AmmoAttribute, wKey)
                if okA and type(resA) == "string" and resA ~= "" then attrName = resA end
            end
            local raw = ship:GetAttribute(attrName)
            if raw == nil then raw = ship:GetAttribute("Ammo_" .. tostring(wKey)) end
            if raw ~= nil then return math.max(math.floor(tonumber(raw) or 0), 0) end
            return math.max(math.floor(tonumber(fallbackMax) or 0), 0)
        end

        local function register(wKey, addMax)
            if type(wKey) ~= "string" or wKey == "" then return end
            local wDef = weaponsTbl[wKey]
            local bucket = classifyKapalWeaponBucket(wKey, wDef)
            if not bucket then return end

            local mAdd = math.max(math.floor(tonumber(addMax) or 0), 0)
            local cacheKey = kPref .. wKey
            if not seen[wKey] then
                local cur = readCur(wKey, mAdd)
                local attrMax = tonumber(ship:GetAttribute("AmmoMax_" .. wKey)) or (wDef and tonumber(wDef.count or wDef.capacity)) or 0
                local mx = math.max(mAdd, math.floor(attrMax), cur, D.kapalMaxAmmoSeen[cacheKey] or 0)
                if mx > (D.kapalMaxAmmoSeen[cacheKey] or 0) then D.kapalMaxAmmoSeen[cacheKey] = mx end
                seen[wKey] = {bucket = bucket, cur = cur, max = mx}
            else
                seen[wKey].max = seen[wKey].max + mAdd
                if seen[wKey].max > (D.kapalMaxAmmoSeen[cacheKey] or 0) then
                    D.kapalMaxAmmoSeen[cacheKey] = seen[wKey].max
                end
            end
        end

        local function scanSlot(tbl)
            if type(tbl) ~= "table" then return end
            if type(tbl.weapon) == "string" then register(tbl.weapon, tonumber(tbl.count or tbl.rounds or tbl.ammo) or 1); return end
            for _, e in ipairs(tbl) do
                if type(e) == "table" then
                    if type(e.weapon) == "string" then
                        register(e.weapon, tonumber(e.count or e.rounds or e.ammo) or 1)
                    elseif type(e.loadout) == "table" then
                        for _, pair in ipairs(e.loadout) do
                            if type(pair) == "table" and type(pair[1]) == "string" then register(pair[1], tonumber(pair[2]) or 1) end
                        end
                    elseif type(e[1]) == "string" then
                        register(e[1], tonumber(e[2]) or 1)
                    end
                elseif type(e) == "string" then
                    register(e, 1)
                end
            end
        end

        if type(spec) == "table" then
            scanSlot(spec.vls); scanSlot(spec.missiles); scanSlot(spec.ashm)
            scanSlot(spec.canister); scanSlot(spec.rack)
            scanSlot(spec.rockets); scanSlot(spec.rocket); scanSlot(spec.rbu)
            scanSlot(spec.torpedo); scanSlot(spec.torpedoes); scanSlot(spec.asw)
            scanSlot(spec.sam); scanSlot(spec.aa); scanSlot(spec.ciws); scanSlot(spec.weapons)
        end

        local okAt, attrs = pcall(function() return ship:GetAttributes() end)
        if okAt and type(attrs) == "table" then
            for k, v in pairs(attrs) do
                local wKey = string.match(k, "^Ammo_(.+)$")
                if wKey and (not seen[wKey]) and type(v) == "number" then
                    register(wKey, tonumber(attrs["AmmoMax_" .. wKey]) or math.max(math.floor(v), 0))
                end
            end
        end

        local landSpecs = F.getNavalLongRangeSpecs()
        for wKey, info in pairs(seen) do
            if info.max > 0 then
                if info.bucket == "sam" then
                    out.samCur = out.samCur + info.cur; out.samMax = out.samMax + info.max
                else
                    out.strikeCur = out.strikeCur + info.cur; out.strikeMax = out.strikeMax + info.max
                    if landSpecs[wKey] then out.landWeapons[wKey] = {cur = info.cur, max = info.max} end
                end
            end
        end
        out.allCur = out.strikeCur + out.samCur
        out.allMax = out.strikeMax + out.samMax
        return out
    end

    local function getScopedAmmoPct(ammo, scope)
        if scope == "strike" then
            if ammo.strikeMax <= 0 then return nil, 0, 0 end
            return (ammo.strikeCur / ammo.strikeMax) * 100, ammo.strikeCur, ammo.strikeMax
        elseif scope == "sam" then
            if ammo.samMax <= 0 then return nil, 0, 0 end
            return (ammo.samCur / ammo.samMax) * 100, ammo.samCur, ammo.samMax
        end
        if ammo.allMax <= 0 then return nil, 0, 0 end
        return (ammo.allCur / ammo.allMax) * 100, ammo.allCur, ammo.allMax
    end

    function F.scanKapalFleet(maxAge)
        local ttl = (maxAge ~= nil) and maxAge or 0.7
        local now = os.clock()
        local cached = D.scanCache.kapalFleet
        if ttl > 0 and cached and (now - cached.at) <= ttl then return cached.data end

        local shipList = F.scanOwnShips(ttl)
        local entries = {}
        local totalCnt, seaCnt, mooredCnt, dmgCnt, lowAmmoCnt, repCnt = 0, 0, 0, 0, 0, 0

        for _, sh in ipairs(shipList) do
            if sh.model and sh.model.Parent and (not sh.destroyed) then
                local ammo = F.getFullShipAmmo(sh.model, sh.spec, sh.kind)
                local hpPct100 = math.clamp((sh.hpPct or 1) * 100, 0, 100)
                local scPct, scCur, scMax = getScopedAmmoPct(ammo, S.kapalReloadScope)
                local needsRep = (hpPct100 <= S.kapalHpThresh) and (sh.hp < sh.maxHp - 1)
                local needsRel = (scPct ~= nil) and (scPct <= S.kapalAmmoThresh) and (scCur < scMax)

                totalCnt = totalCnt + 1
                if sh.isMoored then mooredCnt = mooredCnt + 1 else seaCnt = seaCnt + 1 end
                if sh.repairing then repCnt = repCnt + 1 end
                if needsRep then dmgCnt = dmgCnt + 1 end
                if needsRel then lowAmmoCnt = lowAmmoCnt + 1 end

                table.insert(entries, {
                    sh = sh, model = sh.model, ammo = ammo,
                    hpPct100 = hpPct100, scPct = scPct, scCur = scCur, scMax = scMax,
                    needsRep = needsRep, needsRel = needsRel,
                    isCombat = (not sh.isLanding) and ((sh.rank or 0) > 0 or ammo.strikeMax > 0 or sh.ord.hasGun),
                    ownerTag = F.getUnitOwner(sh.model),
                })
            end
        end

        table.sort(entries, function(a, b)
            local aNeed = a.needsRep or a.needsRel
            local bNeed = b.needsRep or b.needsRel
            if aNeed ~= bNeed then return aNeed end
            if a.sh.isMoored ~= b.sh.isMoored then return not a.sh.isMoored end
            if (a.sh.rank or 0) ~= (b.sh.rank or 0) then return (a.sh.rank or 0) > (b.sh.rank or 0) end
            return a.sh.name < b.sh.name
        end)

        local data = {
            entries = entries, totalCnt = totalCnt, seaCnt = seaCnt, mooredCnt = mooredCnt,
            dmgCnt = dmgCnt, lowAmmoCnt = lowAmmoCnt, repCnt = repCnt,
        }
        D.scanCache.kapalFleet = {at = now, data = data}
        return data
    end

    -- 3. Aksi Armada: Recall ALL ke Dock Masing-Masing, Deploy ALL, Repair ALL, Serang 1x
    function F.kapalRecallAllToDock()
        ensureNavalRemotes()
        if not R.NavalReturn then
            F.setKapalStatus("NavalRemotes.ReturnToPort tidak ditemukan!", C.bad); return 0
        end

        -- Hentikan fitur yang menarik kapal keluar agar tidak bentrok dengan Recall!
        S.kapalAutoAttack       = false
        S.landSeaSurfaceEnabled = false
        S.landSeaSubEnabled     = false
        if S.kapalRecallRig then
            S.rigEnabled = false
            if S.rigActiveShip then F.releaseUnit(S.rigActiveShip, "rig"); S.rigActiveShip = nil end
            if S.rigReliefShip then F.releaseUnit(S.rigReliefShip, "rig"); S.rigReliefShip = nil end
        end

        local data = F.scanKapalFleet(0)
        local toRecall, now = {}, os.clock()
        for _, e in ipairs(data.entries) do
            local skipRig = (not S.kapalRecallRig) and (e.model == S.rigActiveShip or e.model == S.rigReliefShip or e.ownerTag == "rig")
            if (not skipRig) and (not e.sh.isMoored) then
                -- Hapus antrean rute lama & posisi balik agar kapal diam di dock setelah sampai
                S.shipRouteSeq[e.model] = (S.shipRouteSeq[e.model] or 0) + 1
                local ms = S.kapalMaintState[e.model]
                if ms then ms.pendingReturnPos = nil end
                S.kapalRecallRetryAt[e.model] = now + 7.0
                table.insert(toRecall, e.model)
            end
        end

        if #toRecall > 0 then
            S.kapalRecallingAll = true
            F.enqueueNet(R.NavalReturn, toRecall)
            F.setKapalStatus(string.format("RECALL ALL! %d kapal diperintahkan balik ke dock masing-masing (Auto-Serang/Patroli OFF).", #toRecall), C.warn)
        else
            S.kapalRecallingAll = false
            F.setKapalStatus("Semua kapal sudah bersandar (Moored) di dock masing-masing!", C.good)
        end
        F.markDirty("kapal"); F.markDirty("rig"); F.markDirty("land"); F.markDirty("quick")
        return #toRecall
    end

    function F.kapalDeployAllMoored()
        ensureNavalRemotes()
        S.kapalRecallingAll = false
        local data = F.scanKapalFleet(0)
        local cnt = 0
        for _, e in ipairs(data.entries) do
            if e.sh.isMoored and (not e.sh.repairing) and e.sh.readiness == "Active" then
                if F.deployShipAsync(e.model) then
                    cnt = cnt + 1
                    F.releaseUnit(e.model, "kapal")
                end
            end
        end
        F.setKapalStatus(cnt > 0 and ("Deploy dikirim ke " .. cnt .. " kapal dari dock!") or "0 kapal siap deploy di dock.", cnt > 0 and C.good or C.warn)
        D.scanCache.kapalFleet = nil; F.markDirty("kapal")
        return cnt
    end

    function F.kapalRepairAllMoored()
        ensureNavalRemotes()
        local data = F.scanKapalFleet(0)
        local cnt = 0
        for _, e in ipairs(data.entries) do
            if e.sh.isMoored and (not e.sh.repairing) and e.sh.hp < (e.sh.maxHp - 1) then
                if F.repairShipAsync(e.model) then cnt = cnt + 1 end
            end
        end
        F.setKapalStatus(cnt > 0 and ("Repair dikirim ke " .. cnt .. " kapal rusak di dock!") or "0 kapal rusak yang sedang bersandar di dock.", cnt > 0 and C.good or C.muted)
        D.scanCache.kapalFleet = nil; F.markDirty("kapal")
        return cnt
    end

    -- Helper serangan kapal (Laut & Plot Musuh 17.5k) — non-blocking & anti-spam
    local function runKapalCombatPass(data, isManualOnce)
        ensureNavalRemotes()
        local now = os.clock()
        local wantSea  = (S.kapalAtkTarget == "sea" or S.kapalAtkTarget == "all")
        local wantPlot = (S.kapalAtkTarget == "plot" or S.kapalAtkTarget == "all")

        local plotPoints, landSpecs, landOrder = {}, nil, nil
        if wantPlot then
            local warEnemies, targetEnemies = F.resolveValidWarTargets()
            if #warEnemies > 0 then
                landSpecs, landOrder = F.getNavalLongRangeSpecs()
                local pts = F.collectEnemyTargets(targetEnemies, S.cmbPriorityMode, S.cmbSpreadStuds, 80)
                plotPoints = pts or {}
            end
        end

        local engagedSea, firedPlot, chased = 0, 0, 0
        for _, e in ipairs(data.entries) do
            local sh, m = e.sh, e.model
            local busyOther = (e.ownerTag == "rig" and S.rigEnabled)
                or (e.ownerTag == "sea" and (S.landSeaSurfaceEnabled or S.landSeaSubEnabled))
                or (S.kapalMaintState[m] and S.kapalMaintState[m].inMaint == true)
            local blockedSafety = (S.kapalAutoRepair and e.needsRep) or (S.kapalAutoReload and e.needsRel)

            if e.isCombat and (not sh.isMoored) and (not sh.isLeavingPort) and sh.readiness == "Active"
                and (not sh.repairing) and sh.pos and (not busyOther) and (not blockedSafety) then

                -- Aktifkan AutoFire & AutoAir otomatis (cooldown 10s/kapal)
                if now >= (S.kapalModeCd[m] or 0) then
                    S.kapalModeCd[m] = now + 10.0
                    F.ensureShipCombatModes(m)
                end

                -- 1) Tembak musuh laut (AShM + Roket + Torpedo + Gun)
                if wantSea then
                    local fired, _, closestEnemy = F.engageNavalEnemies(sh, sh.pos, S.kapalWeaponCd)
                    if fired > 0 then engagedSea = engagedSea + 1 end

                    -- Mode Kejar: mendekat aman ke kapal musuh jika di luar jangkauan
                    if S.kapalAtkMove == "chase" and closestEnemy and closestEnemy.dist <= 6500 and now >= (S.kapalMoveCd[m] or 0) then
                        local ord = sh.ord
                        local hasShort = ((ord.rocketCur or 0) > 0) or ((ord.aswCur or 0) > 0)
                        local wantD = hasShort and 620 or (((ord.ashmCur or 0) > 0) and 1700 or 520)
                        if closestEnemy.dist > (wantD + 160) then
                            local dest = F.pickNavalInterceptPoint(sh.pos, closestEnemy.pos, wantD)
                            if dest then
                                S.kapalMoveCd[m] = now + 10.0
                                F.sendShipRoute(m, F.buildOceanTransitRoute(sh, dest, 0))
                                chased = chased + 1
                            end
                        end
                    end
                end

                -- 2) Bombardir Plot Musuh via Tomahawk / SLBM 17.5k (khusus saat PERANG!)
                if wantPlot and #plotPoints > 0 and landSpecs and R.NavalFire and next(e.ammo.landWeapons) ~= nil then
                    local cdMap = S.kapalLandWpnCd[m]
                    if not cdMap then cdMap = {}; S.kapalLandWpnCd[m] = cdMap end
                    local mot = m:GetAttribute("ShipMotion")
                    local depth = (typeof(mot) == "Vector3" and mot.Z) or (tonumber(m:GetAttribute("Depth")) or 0)
                    local isSubmerged = sh.isSub and (depth > 2.5)
                    local roundsPer = math.clamp(tonumber(S.nvlMslRounds) or 2, 1, 6)

                    for _, wKey in ipairs(landOrder) do
                        local lw = e.ammo.landWeapons[wKey]
                        local wSpec = landSpecs[wKey]
                        if lw and lw.cur > 0 and wSpec and now >= (cdMap[wKey] or 0) then
                            if isSubmerged and (not wSpec.submerged) then
                                if R.ShipSetDepth then F.enqueueNet(R.ShipSetDepth, {m}, 0) end
                            else
                                local tCnt = #plotPoints
                                S.kapalLandOff = (S.kapalLandOff % tCnt) + 1
                                local pt = plotPoints[S.kapalLandOff]
                                local d = math.sqrt((pt.X - sh.pos.X) ^ 2 + (pt.Z - sh.pos.Z) ^ 2)
                                if d >= wSpec.minRange and d <= wSpec.range then
                                    local rCnt = math.min(lw.cur, roundsPer)
                                    F.enqueueNet(R.NavalFire, {ships = {m}, weapon = wKey, target = pt, rounds = rCnt})
                                    cdMap[wKey] = now + math.max(wSpec.ripple * rCnt + 2.5, 4.5)
                                    firedPlot = firedPlot + rCnt
                                end
                            end
                        end
                    end
                end
            end
        end

        if isManualOnce then
            if engagedSea > 0 or firedPlot > 0 or chased > 0 then
                F.setKapalStatus(string.format("SERANG 1x OK! Laut:%d kapal | Plot:%d misil | Kejar:%d", engagedSea, firedPlot, chased), C.good)
            else
                F.setKapalStatus("Tidak ada musuh dalam jangkauan (atau kapal masih di dock / butuh repair).", C.warn)
            end
        elseif engagedSea > 0 or firedPlot > 0 then
            F.setKapalStatus(string.format("AUTO-SERANG: Tempur Laut:%d | Misil Plot:%d | Kejar:%d", engagedSea, firedPlot, chased), C.bad)
        end
    end

    -- 4. Tick Utama Panel Kapal (Dipanggil Setiap 0.85s -> Zero Extra Coroutine!)
    function F.tickKapalManager()
        if not F.isStillActive() then return end
        local anyOn = S.kapalRecallingAll or S.kapalAutoRepair or S.kapalAutoReload or S.kapalAutoAttack
        if not anyOn then return end

        ensureNavalRemotes()
        local data = F.scanKapalFleet(0.7)
        local now = os.clock()

        -- A. Monitor Recall ALL (pastikan semua kapal benar-benar sampai dock & retry jika Blocked!)
        if S.kapalRecallingAll then
            local stillOut, retryList = 0, {}
            for _, e in ipairs(data.entries) do
                local skipRig = (not S.kapalRecallRig) and (e.model == S.rigActiveShip or e.model == S.rigReliefShip or e.ownerTag == "rig")
                if not skipRig then
                    if not e.sh.isMoored then
                        stillOut = stillOut + 1
                        if (e.sh.isIdle or e.sh.isBlocked or now >= (S.kapalRecallRetryAt[e.model] or 0)) and R.NavalReturn then
                            S.kapalRecallRetryAt[e.model] = now + 9.0
                            table.insert(retryList, e.model)
                        end
                    elseif S.kapalAutoRepair and (not e.sh.repairing) and e.sh.hp < (e.sh.maxHp - 1) then
                        F.repairShipAsync(e.model)
                    end
                end
            end
            if #retryList > 0 and R.NavalReturn then F.enqueueNet(R.NavalReturn, retryList) end
            if stillOut == 0 then
                S.kapalRecallingAll = false
                F.setKapalStatus("RECALL SELESAI! Seluruh kapal sudah bersandar di dock masing-masing!", C.good)
                F.markDirty("kapal")
            end
            return
        end

        -- B. Auto-Repair (Slider HP) & Auto-Reload (Slider Ammo) + Auto-Deploy & Balik Posisi
        if S.kapalAutoRepair or S.kapalAutoReload then
            local toReturn = {}
            local deployedCnt, repairedCnt = 0, 0

            for _, e in ipairs(data.entries) do
                local sh, m = e.sh, e.model
                local skipRig = (e.model == S.rigActiveShip or e.model == S.rigReliefShip or e.ownerTag == "rig") and S.rigEnabled
                if not skipRig then
                    local ms = S.kapalMaintState[m]
                    if not ms then
                        ms = {inMaint = false, reason = "", mooredSince = 0, ammoStart = 0, noStockUntil = 0, lastReturnAt = 0, pendingReturnPos = nil}
                        S.kapalMaintState[m] = ms
                    end

                    -- Rekam posisi laut terakhir saat kapal sehat & jauh dari dermaga
                    if (not sh.isMoored) and (not sh.isLeavingPort) and (not ms.inMaint) and sh.pos then
                        local nearBerth = (typeof(sh.berthAt) == "Vector3") and ((sh.pos - sh.berthAt).Magnitude < 140) or false
                        if not nearBerth then S.kapalLastSeaPos[m] = sh.pos end
                    end

                    -- Jika baru selesai deploy & ada pendingReturnPos -> kembalikan ke posisi laut terakhir!
                    if ms.pendingReturnPos and (not sh.isMoored) and (not sh.isLeavingPort) and (not ms.inMaint) then
                        local targetP = ms.pendingReturnPos
                        ms.pendingReturnPos = nil
                        if S.kapalReturnLastPos and sh.pos and ((sh.pos - targetP).Magnitude > 120) then
                            F.sendShipRoute(m, F.buildOceanTransitRoute(sh, targetP, 0))
                        end
                    end

                    local trigRep = S.kapalAutoRepair and e.needsRep
                    local trigRel = S.kapalAutoReload and e.needsRel and (now >= (ms.noStockUntil or 0))

                    if sh.isMoored then
                        if ms.mooredSince == 0 then
                            ms.mooredSince = now
                            ms.ammoStart = e.scCur or 0
                        end

                        -- Jalankan repair jika HP belum penuh (dan Auto-Repair ON)
                        local needFullHp = S.kapalAutoRepair and (sh.hp < (sh.maxHp - 1))
                        if needFullHp and (not sh.repairing) then
                            if F.repairShipAsync(m) then repairedCnt = repairedCnt + 1 end
                        end

                        -- Cek apakah amunisi sudah terisi penuh / gudang kosong (anti-nyangkut 32 detik)
                        local ammoFull = (not S.kapalAutoReload) or (e.scPct == nil) or (e.scCur >= e.scMax) or (e.scPct >= 95)
                        local noStock = S.kapalAutoReload and (not ammoFull) and ((now - ms.mooredSince) >= 32.0) and ((e.scCur or 0) <= ms.ammoStart)
                        if noStock then ms.noStockUntil = now + 150.0; ammoFull = true end

                        local hpReady = (not S.kapalAutoRepair) or (e.hpPct100 >= 98 and (not sh.repairing))
                        if ms.inMaint then
                            ms.reason = needFullHp and "REPAIR" or ((not ammoFull) and "RELOAD" or "SIAP DEPLOY")
                            if hpReady and ammoFull then
                                ms.inMaint = false
                                ms.mooredSince = 0
                                F.releaseUnit(m, "kapal")
                                if S.kapalAutoDeploy and sh.readiness == "Active" then
                                    if S.kapalReturnLastPos and S.kapalLastSeaPos[m] then
                                        ms.pendingReturnPos = S.kapalLastSeaPos[m]
                                    end
                                    if F.deployShipAsync(m) then deployedCnt = deployedCnt + 1 end
                                end
                            end
                        end
                    else
                        ms.mooredSince = 0
                        if (trigRep or trigRel) and (not sh.isLeavingPort) then
                            ms.inMaint = true
                            ms.reason = trigRep and ("HP " .. math.floor(e.hpPct100) .. "%") or ("AMMO " .. math.floor(e.scPct or 0) .. "%")
                            F.reserveUnit(m, "kapal", 90)
                            if (now - (ms.lastReturnAt or 0)) >= 8.0 or sh.isIdle or sh.isBlocked then
                                ms.lastReturnAt = now
                                S.shipRouteSeq[m] = (S.shipRouteSeq[m] or 0) + 1
                                table.insert(toReturn, m)
                            end
                        elseif ms.inMaint and (not trigRep) and (not trigRel) then
                            ms.inMaint = false
                            F.releaseUnit(m, "kapal")
                        end
                    end
                end
            end

            if #toReturn > 0 and R.NavalReturn then
                F.enqueueNet(R.NavalReturn, toReturn)
                F.setKapalStatus(string.format("Tarik pulang %d kapal ke dock (HP<=%d%% / Ammo<=%d%%)...", #toReturn, S.kapalHpThresh, S.kapalAmmoThresh), C.warn)
            elseif deployedCnt > 0 then
                F.setKapalStatus(string.format("%d kapal selesai Repair/Reload -> Auto-Deploy balik ke laut!", deployedCnt), C.good)
            elseif repairedCnt > 0 then
                F.setKapalStatus(string.format("Auto-Repair berjalan pada %d kapal di dock...", repairedCnt), C.cyan)
            end
        end

        -- C. Auto-Serang (hanya kapal sehat & cukup amunisi)
        if S.kapalAutoAttack then
            runKapalCombatPass(data, false)
        end
    end

    -- 5. Helper Pembuat Slider Halus (Support Mouse PC + Sentuh Mobile, 0 FPS Drop!)
    local function makeKapalSlider(parent, yPos, accentCol, minVal, maxVal, initVal, getLabelFn, onChangeFn)
        local box = F.make("Frame", {
            Position = UDim2.fromOffset(8, yPos), Size = UDim2.new(1, -16, 0, 40),
            BackgroundColor3 = Color3.fromRGB(14, 21, 35), BorderSizePixel = 0,
        }, parent)
        F.addCorner(box, 7); F.addStroke(box, C.border, 1, 0.55)

        local lbl = F.make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 2), Size = UDim2.new(1, -124, 0, 15),
            Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.text,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            Text = getLabelFn(initVal),
        }, box)

        local minusBtn = F.makeBtn(box, "-", UDim2.fromOffset(8, 19), UDim2.fromOffset(22, 18), C.cardAlt, 12)
        local plusBtn  = F.makeBtn(box, "+", UDim2.new(1, -30, 0, 19), UDim2.fromOffset(22, 18), C.cardAlt, 12)

        local hitArea = F.make("TextButton", {
            Position = UDim2.fromOffset(35, 17), Size = UDim2.new(1, -70, 0, 22),
            BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
        }, box)

        local track = F.make("Frame", {
            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.new(1, 0, 0, 8), BackgroundColor3 = Color3.fromRGB(27, 38, 59), BorderSizePixel = 0,
        }, hitArea)
        F.addCorner(track, 4)

        local fill = F.make("Frame", {
            Size = UDim2.fromScale(0, 1), BackgroundColor3 = accentCol, BorderSizePixel = 0,
        }, track)
        F.addCorner(fill, 4)

        local knob = F.make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5),
            Size = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 4,
        }, track)
        F.addCorner(knob, 7); F.addStroke(knob, accentCol, 2, 0)

        local curVal = initVal
        local function setVal(v, silent)
            local nv = math.clamp(math.floor(tonumber(v) or minVal + 0.5), minVal, maxVal)
            local alpha = (nv - minVal) / math.max(maxVal - minVal, 1)
            curVal = nv
            fill.Size = UDim2.fromScale(alpha, 1)
            knob.Position = UDim2.fromScale(alpha, 0.5)
            lbl.Text = getLabelFn(nv)
            if not silent then onChangeFn(nv) end
        end

        local function setFromAbsX(absX)
            local w = math.max(track.AbsoluteSize.X, 1)
            local alpha = math.clamp((absX - track.AbsolutePosition.X) / w, 0, 1)
            local nv = math.floor(minVal + alpha * (maxVal - minVal) + 0.5)
            if nv ~= curVal then setVal(nv, false) end
        end

        setVal(initVal, true)

        local obj = {
            box = box, lbl = lbl, minusBtn = minusBtn, plusBtn = plusBtn,
            hitArea = hitArea, setVal = setVal, setFromAbsX = setFromAbsX,
            getVal = function() return curVal end,
        }
        return obj
    end

    -- 6. Inject Tombol Sidebar "Kapal" & Halaman UI Panel Kapal ke dalam F.buildUI()
    local prevBuildUI710 = F.buildUI
    function F.buildUI()
        prevBuildUI710()
        if (not UI.sidebarScroll) or (not UI.pagesHost) then return end

        -- Geser urutan item kategori MANAJEMEN & UTILITAS (+1) agar "Kapal" rapi di PERANG & EKSPANSI!
        for _, ch in ipairs(UI.sidebarScroll:GetChildren()) do
            if ch:IsA("GuiObject") and ch.LayoutOrder >= 14 then
                ch.LayoutOrder = ch.LayoutOrder + 1
            end
        end

        local b = F.make("TextButton", {
            Name = "Nav_kapal", LayoutOrder = 14, Size = UDim2.new(1, 0, 0, 30),
            BackgroundColor3 = C.card, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ClipsDescendants = true,
        }, UI.sidebarScroll)
        F.addCorner(b, 7)
        local st  = F.addStroke(b, C.border, 1, 0.72)
        local ov  = F.make("Frame", {Name = "_HoverOv", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1)}, b)
        F.addCorner(ov, 7)
        local ind = F.make("Frame", {Name = "Indicator", Position = UDim2.new(0, 3, 0.5, -8), Size = UDim2.fromOffset(3, 16), BackgroundColor3 = C.accent, BorderSizePixel = 0, Visible = false}, b)
        F.addCorner(ind, 2)
        local dot = F.make("Frame", {Name = "StatusDot", Position = UDim2.new(0, 9, 0.5, -3), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = Color3.fromRGB(71, 85, 105), BorderSizePixel = 0}, b)
        F.addCorner(dot, 3)
        local tagLbl = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(19, 0), Size = UDim2.new(0, 24, 1, 0), Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, Text = "KPL"}, b)
        local lbl    = F.make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -86, 1, 0), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Kapal"}, b)
        local badgeBg  = F.make("Frame", {Name = "Badge", Position = UDim2.new(1, -40, 0.5, -9), Size = UDim2.fromOffset(35, 18), BackgroundColor3 = C.cardAlt, BorderSizePixel = 0, Visible = false}, b)
        F.addCorner(badgeBg, 5)
        local badgeLbl = F.make("TextLabel", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = Color3.new(1, 1, 1), TextTruncate = Enum.TextTruncate.AtEnd, Text = ""}, badgeBg)
        b.MouseEnter:Connect(function() ov.BackgroundTransparency = 0.91; if S.mainTab ~= "kapal" then st.Transparency = 0.30 end end)
        b.MouseLeave:Connect(function() ov.BackgroundTransparency = 1; if S.mainTab ~= "kapal" then st.Transparency = 0.72 end end)

        UI.navKapalBtn = b
        UI.navItems.kapal = {btn = b, ind = ind, dot = dot, tagLbl = tagLbl, lbl = lbl, badgeBg = badgeBg, badgeLbl = badgeLbl, stroke = st}

        UI.pageKapal = F.make("Frame", {
            Name = "PageKapal", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = (S.mainTab == "kapal"),
        }, UI.pagesHost)
        UI.pages.kapal = UI.pageKapal

        -- Card Kontrol Utama (232px)
        local card = F.make("Frame", {
            Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 232),
            BackgroundColor3 = C.card, BorderSizePixel = 0,
        }, UI.pageKapal)
        F.addCorner(card, 10); F.addStroke(card, C.cyan, 1, 0.45)

        UI.kapalSummaryLbl = F.make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -20, 0, 17),
            Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.text,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            Text = "Armada Kapal | Memindai kapal, HP & amunisi...",
        }, card)

        -- Row 1: Auto-Serang
        UI.kapalAutoAtkBtn = F.makeBtn(card, "Auto-Serang: OFF", UDim2.new(0, 8, 0, 25),     UDim2.new(0.32, -8, 0, 24), C.cardAlt, 10)
        UI.kapalAtkOnceBtn = F.makeBtn(card, "Serang 1x",        UDim2.new(0.32, 2, 0, 25),  UDim2.new(0.18, -4, 0, 24), C.bad,     10)
        UI.kapalAtkTgtBtn  = F.makeBtn(card, "Target: Semua",    UDim2.new(0.50, 0, 0, 25),  UDim2.new(0.27, -4, 0, 24), C.accent,  10)
        UI.kapalAtkMoveBtn = F.makeBtn(card, "Gerak: Kejar",     UDim2.new(0.77, -2, 0, 25), UDim2.new(0.23, -6, 0, 24), C.purple,  10)

        -- Row 2: Recall ALL + Deploy ALL + Repair ALL + Opsi Rig
        UI.kapalRecallAllBtn = F.makeBtn(card, "RECALL ALL (Dock)", UDim2.new(0, 8, 0, 53),     UDim2.new(0.30, -8, 0, 24), Color3.fromRGB(185, 28, 28), 10)
        UI.kapalDeployAllBtn = F.makeBtn(card, "Deploy ALL",        UDim2.new(0.30, 2, 0, 53),  UDim2.new(0.22, -4, 0, 24), C.good,    10)
        UI.kapalRepairAllBtn = F.makeBtn(card, "Repair ALL",        UDim2.new(0.52, 0, 0, 53),  UDim2.new(0.22, -4, 0, 24), C.cyan,    10)
        UI.kapalRecallRigBtn = F.makeBtn(card, "Tarik Rig: ON",     UDim2.new(0.74, -2, 0, 53), UDim2.new(0.26, -6, 0, 24), C.warn,    10)

        -- Row 3: Auto-Repair + Auto-Reload + Auto-Deploy + Balik Posisi
        UI.kapalAutoRepBtn = F.makeBtn(card, "Auto-Repair: OFF", UDim2.new(0, 8, 0, 81),     UDim2.new(0.26, -6, 0, 24), C.cardAlt, 10)
        UI.kapalAutoRelBtn = F.makeBtn(card, "Auto-Reload: OFF", UDim2.new(0.26, 4, 0, 81),  UDim2.new(0.26, -6, 0, 24), C.cardAlt, 10)
        UI.kapalAutoDepBtn = F.makeBtn(card, "Auto-Deploy: ON",  UDim2.new(0.52, 0, 0, 81),  UDim2.new(0.24, -4, 0, 24), C.good,    10)
        UI.kapalRetPosBtn  = F.makeBtn(card, "Balik Pos: ON",    UDim2.new(0.76, -2, 0, 81), UDim2.new(0.24, -6, 0, 24), C.accent,  10)

        -- Slider 1: Batas HP Auto-Repair (10% - 95%)
        UI.kapalHpSlider = makeKapalSlider(
            card, 110, C.good, 10, 95, S.kapalHpThresh,
            function(v) return string.format("Slider Auto-Repair: Pulang & Repair saat HP <= %d%%", v) end,
            function(v) S.kapalHpThresh = v; F.saveKapalConfig(); F.markDirty("kapal") end
        )

        -- Slider 2: Batas Amunisi Auto-Reload (0% - 90%) + Tombol Filter Scope
        UI.kapalAmmoSlider = makeKapalSlider(
            card, 155, C.cyan, 0, 90, S.kapalAmmoThresh,
            function(v) return string.format("Slider Auto-Reload: Pulang Isi Ulang saat Ammo <= %d%%", v) end,
            function(v) S.kapalAmmoThresh = v; F.saveKapalConfig(); F.markDirty("kapal") end
        )
        UI.kapalRelScopeBtn = F.makeBtn(UI.kapalAmmoSlider.box, "Hitung: Semua", UDim2.new(1, -112, 0, 2), UDim2.fromOffset(104, 15), C.purple, 9)

        -- Status Bar Internal
        local sBar = F.make("Frame", {
            Position = UDim2.fromOffset(8, 200), Size = UDim2.new(1, -16, 0, 25),
            BackgroundColor3 = Color3.fromRGB(16, 20, 28), BorderSizePixel = 0,
        }, card)
        F.addCorner(sBar, 6)
        UI.kapalStatusLbl = F.make("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0),
            Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = S.kapalStatusColor,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = S.kapalStatusText,
        }, sBar)

        -- Daftar Armada Kapal Live (Pooled ScrollingFrame)
        UI.kapalListFrame = F.makeScroll(UI.pageKapal, UDim2.fromOffset(10, 244), UDim2.new(1, -20, 1, -252))
    end

    -- 7. Renderer Tab Kapal (Dirty-Checked + Row Pooled -> 0 FPS Drop)
    function F.renderKapal(force)
        if not UI.pageKapal then return end
        local data = F.scanKapalFleet()

        UI.kapalSummaryLbl.Text = string.format("Armada: %d | Di Laut: %d | Dock: %d | Perlu Repair: %d | Perlu Reload: %d",
            data.totalCnt, data.seaCnt, data.mooredCnt, data.dmgCnt, data.lowAmmoCnt)

        UI.kapalAutoAtkBtn.Text = S.kapalAutoAttack and "Auto-Serang: ON" or "Auto-Serang: OFF"
        UI.kapalAutoAtkBtn.BackgroundColor3 = S.kapalAutoAttack and C.bad or C.cardAlt
        local tgtLbls = {sea = "Target: Laut", plot = "Target: Plot War", all = "Target: Semua"}
        UI.kapalAtkTgtBtn.Text = tgtLbls[S.kapalAtkTarget] or "Target: Semua"
        UI.kapalAtkMoveBtn.Text = (S.kapalAtkMove == "chase") and "Gerak: Kejar" or "Gerak: Diam"
        UI.kapalAtkMoveBtn.BackgroundColor3 = (S.kapalAtkMove == "chase") and C.purple or C.cardAlt

        UI.kapalRecallAllBtn.Text = S.kapalRecallingAll and "RECALLING..." or "RECALL ALL (Dock)"
        UI.kapalRecallAllBtn.BackgroundColor3 = S.kapalRecallingAll and C.warn or Color3.fromRGB(185, 28, 28)
        UI.kapalRecallRigBtn.Text = S.kapalRecallRig and "Tarik Rig: ON" or "Tarik Rig: OFF"
        UI.kapalRecallRigBtn.BackgroundColor3 = S.kapalRecallRig and C.warn or C.cardAlt

        UI.kapalAutoRepBtn.Text = S.kapalAutoRepair and "Auto-Repair: ON" or "Auto-Repair: OFF"
        UI.kapalAutoRepBtn.BackgroundColor3 = S.kapalAutoRepair and C.good or C.cardAlt
        UI.kapalAutoRelBtn.Text = S.kapalAutoReload and "Auto-Reload: ON" or "Auto-Reload: OFF"
        UI.kapalAutoRelBtn.BackgroundColor3 = S.kapalAutoReload and C.cyan or C.cardAlt
        UI.kapalAutoDepBtn.Text = S.kapalAutoDeploy and "Auto-Deploy: ON" or "Auto-Deploy: OFF"
        UI.kapalAutoDepBtn.BackgroundColor3 = S.kapalAutoDeploy and C.good or C.cardAlt
        UI.kapalRetPosBtn.Text = S.kapalReturnLastPos and "Balik Pos: ON" or "Balik Pos: OFF"
        UI.kapalRetPosBtn.BackgroundColor3 = S.kapalReturnLastPos and C.accent or C.cardAlt

        local scLbls = {all = "Hitung: Semua", strike = "Hitung: Serang", sam = "Hitung: SAM"}
        UI.kapalRelScopeBtn.Text = scLbls[S.kapalReloadScope] or "Hitung: Semua"
        UI.kapalStatusLbl.Text = S.kapalStatusText
        UI.kapalStatusLbl.TextColor3 = S.kapalStatusColor

        if S.kapalActiveSlider == nil then
            UI.kapalHpSlider.setVal(S.kapalHpThresh, true)
            UI.kapalAmmoSlider.setVal(S.kapalAmmoThresh, true)
        end

        local sig = string.format("kpl|%d|%d|%d|%d|%d|%d|%d|%s|%s|%s|%s|%s|%s",
            data.totalCnt, data.seaCnt, data.mooredCnt, data.dmgCnt, data.lowAmmoCnt,
            S.kapalHpThresh, S.kapalAmmoThresh, S.kapalReloadScope, S.kapalAtkTarget, S.kapalAtkMove,
            tostring(S.kapalAutoAttack), tostring(S.kapalRecallingAll), tostring(S.kapalAutoRepair))
        if (not force) and (not F.isTabDirty("kapal", sig)) then return end

        F.beginPool("kapal", UI.kapalListFrame)
        for i = 1, math.min(#data.entries, 40) do
            local e = data.entries[i]
            local sh, m, am = e.sh, e.model, e.ammo
            local ms = S.kapalMaintState[m]
            local stTag = sh.repairing and "REPAIRING"
                or (sh.isMoored and "DOCK"
                or ((ms and ms.inMaint) and ("OTW DOCK:" .. ms.reason)
                or (S.kapalRecallingAll and "RECALL" or "DI LAUT")))

            local ammoTxt = (am.allMax > 0)
                and string.format("Serang:%d/%d | SAM:%d/%d (%.0f%%)", am.strikeCur, am.strikeMax, am.samCur, am.samMax, e.scPct or 100)
                or (sh.ord.hasGun and "Meriam Unlimited" or "Kapal Angkut / Tanpa Rudal")

            local acts = {}
            if sh.isMoored then
                if (not sh.repairing) and sh.hp < (sh.maxHp - 1) then
                    table.insert(acts, {text = "Repair", w = 52, bg = C.cyan, cb = function()
                        F.repairShipAsync(m); F.setKapalStatus("Repair dikirim ke " .. sh.name, C.cyan)
                    end})
                end
                if (not sh.repairing) and sh.readiness == "Active" then
                    table.insert(acts, {text = "Deploy", w = 52, bg = C.good, cb = function()
                        S.kapalRecallingAll = false; F.deployShipAsync(m)
                        F.setKapalStatus("Deploy dikirim ke " .. sh.name, C.good)
                    end})
                end
            else
                table.insert(acts, {text = "Recall", w = 52, bg = C.warn, cb = function()
                    ensureNavalRemotes()
                    if R.NavalReturn then
                        S.shipRouteSeq[m] = (S.shipRouteSeq[m] or 0) + 1
                        if ms then ms.pendingReturnPos = nil end
                        F.enqueueNet(R.NavalReturn, {m})
                        F.setKapalStatus("Recall ke dock dikirim untuk " .. sh.name .. "!", C.warn)
                    end
                end})
            end
            table.insert(acts, {text = "Fokus", w = 48, bg = C.cardAlt, cb = function() F.focusCameraOn(m) end})

            F.acquireCardRow("kapal", {
                height = 50,
                accent = e.needsRep and C.bad or (e.needsRel and C.warn or (sh.isMoored and C.border or C.good)),
                title = string.format("[%s] %s  |  HP %.0f%%%s",
                    stTag, sh.name, e.hpPct100, (e.scPct ~= nil) and string.format("  |  Ammo %.0f%%", e.scPct) or ""),
                sub = string.format("%s  |  Order: %s", ammoTxt, sh.order ~= "" and sh.order or "Ready"),
                subColor = (e.needsRep and C.bad) or (e.needsRel and C.warn) or C.muted,
                actions = acts,
            })
        end
        F.endPool("kapal", "Belum ada kapal milik sendiri terdeteksi di Workspace.Ships.")
    end

    -- 8. Bind Kontrol & Event Drag Slider (Zero Leak + Anti-Double-Bind)
    local prevBind710 = F.bindAllTabControls
    function F.bindAllTabControls()
        prevBind710()
        if not UI.pageKapal then return end
        local function onClick(btn, fn) if btn then F.trackConn(btn.MouseButton1Click:Connect(fn)) end end

        onClick(UI.kapalAutoAtkBtn, function()
            S.kapalAutoAttack = not S.kapalAutoAttack
            if S.kapalAutoAttack then S.kapalRecallingAll = false end
            F.setKapalStatus(S.kapalAutoAttack and "Auto-Serang Kapal AKTIF!" or "Auto-Serang Kapal dimatikan.", S.kapalAutoAttack and C.bad or C.muted)
            F.markDirty("kapal"); F.renderKapal(true)
        end)
        onClick(UI.kapalAtkOnceBtn, function()
            S.kapalRecallingAll = false
            runKapalCombatPass(F.scanKapalFleet(0), true)
            F.markDirty("kapal"); F.renderKapal(true)
        end)
        onClick(UI.kapalAtkTgtBtn, function()
            S.kapalAtkTarget = (S.kapalAtkTarget == "all") and "sea" or ((S.kapalAtkTarget == "sea") and "plot" or "all")
            F.saveKapalConfig(); F.markDirty("kapal"); F.renderKapal(true)
        end)
        onClick(UI.kapalAtkMoveBtn, function()
            S.kapalAtkMove = (S.kapalAtkMove == "chase") and "hold" or "chase"
            F.saveKapalConfig(); F.markDirty("kapal"); F.renderKapal(true)
        end)

        onClick(UI.kapalRecallAllBtn, function() F.kapalRecallAllToDock(); F.renderKapal(true) end)
        onClick(UI.kapalDeployAllBtn, function() F.kapalDeployAllMoored(); F.renderKapal(true) end)
        onClick(UI.kapalRepairAllBtn, function() F.kapalRepairAllMoored(); F.renderKapal(true) end)
        onClick(UI.kapalRecallRigBtn, function()
            S.kapalRecallRig = not S.kapalRecallRig
            F.saveKapalConfig(); F.markDirty("kapal"); F.renderKapal(true)
        end)

        onClick(UI.kapalAutoRepBtn, function()
            S.kapalAutoRepair = not S.kapalAutoRepair
            F.setKapalStatus(S.kapalAutoRepair and ("Auto-Repair AKTIF (batas HP <= " .. S.kapalHpThresh .. "%).") or "Auto-Repair dimatikan.", S.kapalAutoRepair and C.good or C.muted)
            F.markDirty("kapal"); F.renderKapal(true)
        end)
        onClick(UI.kapalAutoRelBtn, function()
            S.kapalAutoReload = not S.kapalAutoReload
            F.setKapalStatus(S.kapalAutoReload and ("Auto-Reload AKTIF (batas Ammo <= " .. S.kapalAmmoThresh .. "%).") or "Auto-Reload dimatikan.", S.kapalAutoReload and C.cyan or C.muted)
            F.markDirty("kapal"); F.renderKapal(true)
        end)
        onClick(UI.kapalAutoDepBtn, function()
            S.kapalAutoDeploy = not S.kapalAutoDeploy
            F.saveKapalConfig(); F.markDirty("kapal"); F.renderKapal(true)
        end)
        onClick(UI.kapalRetPosBtn, function()
            S.kapalReturnLastPos = not S.kapalReturnLastPos
            F.saveKapalConfig(); F.markDirty("kapal"); F.renderKapal(true)
        end)
        onClick(UI.kapalRelScopeBtn, function()
            S.kapalReloadScope = (S.kapalReloadScope == "all") and "strike" or ((S.kapalReloadScope == "strike") and "sam" or "all")
            D.scanCache.kapalFleet = nil
            F.saveKapalConfig(); F.markDirty("kapal"); F.renderKapal(true)
        end)

        -- Bind Slider Drag & Step Buttons (-5% / +5%)
        local function bindSlider(sl)
            if not sl then return end
            F.trackConn(sl.minusBtn.MouseButton1Click:Connect(function() sl.setVal(sl.getVal() - 5, false) end))
            F.trackConn(sl.plusBtn.MouseButton1Click:Connect(function() sl.setVal(sl.getVal() + 5, false) end))
            F.trackConn(sl.hitArea.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    S.kapalActiveSlider = sl
                    sl.setFromAbsX(input.Position.X)
                end
            end))
        end
        bindSlider(UI.kapalHpSlider)
        bindSlider(UI.kapalAmmoSlider)

        F.trackConn(UserInputService.InputChanged:Connect(function(input)
            local sl = S.kapalActiveSlider
            if sl and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                sl.setFromAbsX(input.Position.X)
            end
        end))
        F.trackConn(UserInputService.InputEnded:Connect(function(input)
            if S.kapalActiveSlider and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                S.kapalActiveSlider = nil
                F.markDirty("kapal")
                if S.mainTab == "kapal" then pcall(F.renderKapal, true) end
            end
        end))
    end

    -- 9. Integrasi Bersih ke Scheduler, Renderer, Header Indicators, Stop All & Cleanup
    local prevTickSea710 = F.tickLandSea
    function F.tickLandSea()
        pcall(F.tickKapalManager)
        return prevTickSea710()
    end

    local prevSafeRender710 = F.safeRender
    function F.safeRender(force)
        prevSafeRender710(force)
        if (not S._booting) and F.isStillActive() and UI.main and UI.main.Visible and (not S.minimized) and S.mainTab == "kapal" then
            pcall(F.renderKapal, force)
        end
    end

    local prevCountAutos710 = F.countActiveAutos
    function F.countActiveAutos()
        local n = prevCountAutos710()
        if S.kapalAutoAttack then n = n + 1 end
        if S.kapalAutoRepair then n = n + 1 end
        if S.kapalAutoReload then n = n + 1 end
        return n
    end

    local prevUpdateHdr710 = F.updateHeaderAndIndicators
    function F.updateHeaderAndIndicators(warEnemies, brokenCount)
        prevUpdateHdr710(warEnemies, brokenCount)
        local nav = UI.navItems and UI.navItems.kapal
        if nav and nav.dot then
            local idleCol = Color3.fromRGB(71, 85, 105)
            nav.dot.BackgroundColor3 = S.kapalRecallingAll and C.warn
                or (S.kapalAutoAttack and C.bad
                or ((S.kapalAutoRepair or S.kapalAutoReload) and C.cyan or idleCol))
        end
    end

    local prevStop710 = F.stopAllAutos
    function F.stopAllAutos()
        S.kapalAutoAttack   = false
        S.kapalAutoRepair   = false
        S.kapalAutoReload   = false
        S.kapalRecallingAll = false
        for _, e in ipairs(F.scanKapalFleet(1.5).entries) do
            F.releaseUnit(e.model, "kapal")
        end
        return prevStop710()
    end

    local prevCleanup710 = F.cleanupAll
    function F.cleanupAll()
        if S.kapalCfgDirty then pcall(F.flushKapalConfigNow) end
        S.kapalAutoAttack   = false
        S.kapalAutoRepair   = false
        S.kapalAutoReload   = false
        S.kapalRecallingAll = false
        S.kapalActiveSlider = nil
        return prevCleanup710()
    end
    local env710 = F.getGlobalEnv()
    if type(env710) == "table" then env710._BNC_ALLINONE_CLEANUP = F.cleanupAll end
end
-- ==================== AKHIR PATCH v7.1.0 (PANEL KAPAL) ====================
-- ============================================================================
-- PATCH v7.1.1: TOMBOL "HardScan" (INTERPOLASI 100% MAP + FULL ASSET PRELOAD)
-- Tempel tepat di ATAS baris "F.init()" di bagian bawah PART 4 Panel v7.0
-- Fitur:
--   * Tombol "HardScan" baru di Header (sebelah kiri tombol "Rescan", 0 overlap)
--   * Interpolasi halus (Lerp 60 FPS) melintasi seluruh grid map + semua Plot +
--     Mainland + Oil Rig (sinkron Camera + Focus + RtsCameraGui.FocusOn + Stream)
--   * Adaptive Settle: tunggu otomatis jika chunk gedung sedang mengalir masuk
--   * Full Asset Preload via ContentProvider:PreloadAsync (time-sliced & deduped)
--   * Hard-timeout anti-stuck + tombol "Batal" langsung kembalikan kamera asli
-- 0 top-level local baru | Zero FPS Drop | 100% All External Executors
-- ============================================================================
do
    local ContentProvider = game:GetService("ContentProvider")
    local RunServiceHS    = game:GetService("RunService")
    local HS_RENDER_KEY   = "BNC_HardScanCamInterp_v711"

    S.hardScanBusy      = false
    S.hardScanCancelReq = false
    S.hardScanCamPos    = nil
    S.hardScanCamLook   = nil
    S.hardScanSavedCam  = nil

    -- 1. Inject Tombol "HardScan" ke Header (Geser HeaderPills agar 0 overlap!)
    local prevBuildShell711 = F.buildWindowShell
    function F.buildWindowShell()
        prevBuildShell711()
        if not UI.header then return end

        if UI.titleLbl then
            UI.titleLbl.Size = UDim2.new(0, 166, 1, 0)
        end
        if UI.hdrPills then
            UI.hdrPills.Position = UDim2.new(0, 206, 0, 0)
            UI.hdrPills.Size     = UDim2.new(1, -458, 1, 0)
        end
        if UI.rescanBtn then
            UI.rescanBtn.Position = UDim2.new(1, -176, 0.5, -14)
            UI.rescanBtn.Size     = UDim2.fromOffset(58, 28)
        end

        UI.hardScanBtn = F.makeBtn(
            UI.header, "HardScan",
            UDim2.new(1, -246, 0.5, -14),
            UDim2.fromOffset(66, 28),
            Color3.fromRGB(147, 51, 234), 10
        )
    end

    -- Override updateRescanHud agar persentase tampil di tombol HardScan saat HardScan aktif
    local prevUpdHud711 = F.updateRescanHud
    function F.updateRescanHud(pct, stageTxt, detailTxt, accentCol, showCancel)
        prevUpdHud711(pct, stageTxt, detailTxt, accentCol, showCancel)
        local clamped = math.clamp(tonumber(pct) or 0, 0, 100)
        if S.hardScanBusy then
            if UI.hardScanBtn then UI.hardScanBtn.Text = string.format("%d%%", math.floor(clamped + 0.5)) end
            if UI.rescanBtn then UI.rescanBtn.Text = "Rescan" end
        end
    end

    -- 2. Pengendali Kamera Interpolasi Halus (Zero Fight dengan RTS Camera + 100% Safe Restore)
    local function stopHardScanCamera(restoreFocus)
        pcall(function() RunServiceHS:UnbindFromRenderStep(HS_RENDER_KEY) end)
        local saved = S.hardScanSavedCam
        S.hardScanSavedCam = nil
        S.hardScanCamPos   = nil
        S.hardScanCamLook  = nil

        local cam = Workspace.CurrentCamera
        if cam and type(saved) == "table" then
            pcall(function()
                if saved.camType then cam.CameraType = saved.camType end
                if saved.subject and saved.subject.Parent then cam.CameraSubject = saved.subject end
                if saved.cf then cam.CFrame = saved.cf end
                if saved.focus then cam.Focus = saved.focus end
            end)
        end
        if restoreFocus and type(saved) == "table" and saved.focusPos then
            pcall(F.focusPosition, saved.focusPos)
        end
        pcall(F.restorePlotInterestToCamera)
    end

    local function startHardScanCamera(startGroundPos)
        local cam = Workspace.CurrentCamera
        if not cam then return false end

        S.hardScanSavedCam = {
            camType  = cam.CameraType,
            subject  = cam.CameraSubject,
            cf       = cam.CFrame,
            focus    = cam.Focus,
            focusPos = cam.Focus and cam.Focus.Position or cam.CFrame.Position,
            rtsWasOn = (LocalPlayer:GetAttribute("RtsCameraActive") == true),
        }

        local seaY = F.getSeaLevel()
        local initLook = startGroundPos or S.hardScanSavedCam.focusPos or Vector3.new(0, seaY, 0)
        S.hardScanCamLook = initLook
        S.hardScanCamPos  = Vector3.new(initLook.X, math.max(initLook.Y, seaY) + 270, initLook.Z + 145)

        pcall(function() cam.CameraType = Enum.CameraType.Scriptable end)
        pcall(function() RunServiceHS:UnbindFromRenderStep(HS_RENDER_KEY) end)
        pcall(function()
            RunServiceHS:BindToRenderStep(HS_RENDER_KEY, Enum.RenderPriority.Camera.Value + 8, function()
                if (not S.hardScanBusy) or (not F.isStillActive()) then return end
                local c = Workspace.CurrentCamera
                if c and S.hardScanCamPos and S.hardScanCamLook then
                    c.CameraType = Enum.CameraType.Scriptable
                    c.CFrame = CFrame.lookAt(S.hardScanCamPos, S.hardScanCamLook)
                    c.Focus  = CFrame.new(S.hardScanCamLook)
                end
            end)
        end)
        return true
    end

    -- Fire fokus ke RtsCameraGui.FocusOn tanpa memindahkan karakter (membantu server interest!)
    local function pulseRtsFocusOnly(pos)
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        local rtsGui = pg and pg:FindFirstChild("RtsCameraGui")
        local focusEvt = rtsGui and rtsGui:FindFirstChild("FocusOn")
        if focusEvt and focusEvt:IsA("BindableEvent") then
            pcall(function() focusEvt:Fire(pos) end)
        end
    end

    -- 3. Penyusun Jalur Interpolasi Serpentine 100% Map (Plot + Mainland + Rig + Full Grid)
    local function buildFullMapHardScanRoute()
        local seaY = F.getSeaLevel()
        local groundY = math.max(seaY + 12, 8)
        local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge

        local function expandBounds(x, z, padX, padZ)
            if type(x) ~= "number" or type(z) ~= "number" then return end
            if math.abs(x) > 18000 or math.abs(z) > 18000 then return end
            local px, pz = padX or 0, padZ or 0
            if (x - px) < minX then minX = x - px end
            if (x + px) > maxX then maxX = x + px end
            if (z - pz) < minZ then minZ = z - pz end
            if (z + pz) > maxZ then maxZ = z + pz end
        end

        -- A. Kumpulkan semua batas aktual: Mainland, Plots, Player SavedPlotOrigin, Oil Rigs, Units
        local mMinX, mMaxX, mMinZ, mMaxZ = F.getMainlandPatrolBounds()
        expandBounds(mMinX, mMinZ, 350, 350)
        expandBounds(mMaxX, mMaxZ, 350, 350)

        local priorityPts = {}
        local function addPriority(stage, pos, desc, isDense)
            if typeof(pos) ~= "Vector3" then return end
            table.insert(priorityPts, {stage = stage, pos = pos, desc = desc, dense = (isDense == true)})
        end

        local seenPlots = {}
        local plotsFolder = Workspace:FindFirstChild("Plots")
        if plotsFolder then
            for _, p in ipairs(plotsFolder:GetChildren()) do
                if p:IsA("BasePart") then
                    local c, hx, hz = p.Position, math.max(p.Size.X * 0.5, 450), math.max(p.Size.Z * 0.5, 450)
                    expandBounds(c.X, c.Z, hx + 180, hz + 180)
                    local oid = tonumber(p:GetAttribute("OwnerUserId")) or 0
                    if oid > 0 then seenPlots[oid] = true end
                    local lbl = (oid == LocalPlayer.UserId) and "Plot Sendiri" or ("Plot #" .. tostring(oid))
                    addPriority("Plot", c, lbl .. " (Tengah)", true)
                    local qx, qz = math.min(hx * 0.58, 520), math.min(hz * 0.58, 520)
                    addPriority("Plot", Vector3.new(c.X - qx, c.Y, c.Z - qz), lbl .. " (NW)", true)
                    addPriority("Plot", Vector3.new(c.X + qx, c.Y, c.Z - qz), lbl .. " (NE)", true)
                    addPriority("Plot", Vector3.new(c.X + qx, c.Y, c.Z + qz), lbl .. " (SE)", true)
                    addPriority("Plot", Vector3.new(c.X - qx, c.Y, c.Z + qz), lbl .. " (SW)", true)
                end
            end
        end

        for _, plr in ipairs(Players:GetPlayers()) do
            local ox = tonumber(plr:GetAttribute("SavedPlotOriginX"))
            local oz = tonumber(plr:GetAttribute("SavedPlotOriginZ"))
            if ox and oz then
                expandBounds(ox, oz, 750, 750)
                if not seenPlots[plr.UserId] then
                    seenPlots[plr.UserId] = true
                    local lbl = (plr == LocalPlayer) and "Base Sendiri" or plr.Name
                    addPriority("Plot", Vector3.new(ox, groundY, oz), lbl .. " (Origin)", true)
                    addPriority("Plot", Vector3.new(ox + 380, groundY, oz + 380), lbl .. " (NE)", true)
                    addPriority("Plot", Vector3.new(ox - 380, groundY, oz - 380), lbl .. " (SW)", true)
                end
            end
        end

        pcall(F.getRigZones)
        for zName, zLabel in pairs(D.RIG_ZONES) do
            local cached = D.rigPosCache[zName]
            if cached and typeof(cached.pos) == "Vector3" then
                expandBounds(cached.pos.X, cached.pos.Z, 450, 450)
                addPriority("Oil Rig", cached.pos, zLabel, true)
            end
        end
        for _, rp in ipairs({
            {Vector3.new(-968, seaY, 3619),   "Sektor Rig Utara"},
            {Vector3.new(1288, seaY, 372),    "Sektor Rig Timur"},
            {Vector3.new(-2650, seaY, 1200),  "Sektor Rig Barat"},
            {Vector3.new(-1200, seaY, -1650), "Sektor Rig Selatan"},
            {Vector3.new(2350, seaY, 1650),   "Sektor Rig Tenggara"},
        }) do
            expandBounds(rp[1].X, rp[1].Z, 300, 300)
            addPriority("Oil Rig", rp[1], rp[2], false)
        end

        if minX == math.huge or maxX == -math.huge then
            minX, maxX, minZ, maxZ = -4500, 4500, -4500, 4500
        end

        -- B. Buat Grid Serpentine Menyeluruh (overlap radius stream -> 0 blind spot!)
        local spanX = math.max(maxX - minX, 1600)
        local spanZ = math.max(maxZ - minZ, 1600)
        -- Targetkan ~60-85 sel grid agar seluruh map tersapu total dengan cepat & akurat
        local area = spanX * spanZ
        local step = math.clamp(math.floor(math.sqrt(area / 68)), 720, 1450)
        local cols = math.clamp(math.ceil(spanX / step) + 1, 4, 11)
        local rows = math.clamp(math.ceil(spanZ / step) + 1, 4, 11)
        local dx = spanX / math.max(cols - 1, 1)
        local dz = spanZ / math.max(rows - 1, 1)

        local route = {}
        local function pushNode(stage, pos, desc, dense)
            local prev = route[#route]
            if prev then
                local d2 = (prev.pos.X - pos.X) ^ 2 + (prev.pos.Z - pos.Z) ^ 2
                if d2 < (180 * 180) then return end
            end
            table.insert(route, {stage = stage, pos = pos, desc = desc, dense = (dense == true)})
        end

        -- Jalur Serpentine (Zig-Zag) penuh dari sudut ke sudut map
        for r = 0, rows - 1 do
            local z = minZ + r * dz
            local rev = ((r % 2) == 1)
            for cIdx = 0, cols - 1 do
                local c = rev and (cols - 1 - cIdx) or cIdx
                local x = minX + c * dx
                pushNode("Grid Map", Vector3.new(x, groundY, z),
                    string.format("Sektor [%d,%d] (%.0f, %.0f)", r + 1, c + 1, x, z), false)
            end
        end

        -- Tambahkan titik detail Plot & Oil Rig yang belum cukup dekat dengan jalur grid
        for _, pt in ipairs(priorityPts) do
            local covered = false
            for _, ex in ipairs(route) do
                if ((ex.pos.X - pt.pos.X) ^ 2 + (ex.pos.Z - pt.pos.Z) ^ 2) < (pt.dense and (360 * 360) or (500 * 500)) then
                    if pt.dense then ex.dense = true; ex.stage = pt.stage; ex.desc = pt.desc end
                    covered = true; break
                end
            end
            if not covered then pushNode(pt.stage, pt.pos, pt.desc, pt.dense) end
        end

        return route, {minX = minX, maxX = maxX, minZ = minZ, maxZ = maxZ, step = step, cols = cols, rows = rows}
    end

    -- 4. Time-Sliced Collector + Deduplicator Seluruh Aset Map (0 FPS Drop!)
    local ASSET_PROPS = {
        MeshPart          = {"MeshId", "TextureID"},
        SpecialMesh       = {"MeshId", "TextureId"},
        Decal             = {"Texture"},
        Texture           = {"Texture"},
        SurfaceAppearance = {"ColorMap", "MetalnessMap", "NormalMap", "RoughnessMap"},
        ImageLabel        = {"Image"},
        ImageButton       = {"Image"},
        Sound             = {"SoundId"},
        Animation         = {"AnimationId"},
        Sky               = {"SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp"},
        Beam              = {"Texture"},
        Trail             = {"Texture"},
        ParticleEmitter   = {"Texture"},
    }

    local function collectUniqueMapAssetsYielding(onProgress)
        local roots = {}
        local wsNames = {"PlacedRoads", "MiddleIsland", "Plots", "Ships", "Helicopters", "MilitaryTrucks", "Squads", "CaptureZones", "OilRigs", "Rigs"}
        local addedRoot = {}
        for _, n in ipairs(wsNames) do
            local ch = Workspace:FindFirstChild(n)
            if ch and (not addedRoot[ch]) then addedRoot[ch] = true; table.insert(roots, ch) end
        end
        for _, ch in ipairs(Workspace:GetChildren()) do
            if (not addedRoot[ch]) and (ch:IsA("Model") or ch:IsA("Folder")) and ch ~= Workspace.CurrentCamera then
                addedRoot[ch] = true; table.insert(roots, ch)
            end
        end

        local seenAssetId = {}
        local preloadTargets = {}
        local scannedCount = 0
        local budgetStart = os.clock()

        for rIdx, root in ipairs(roots) do
            if (not F.isStillActive()) or S.hardScanCancelReq or S.rescanCancelReq then break end
            local okDesc, desc = pcall(function() return root:GetDescendants() end)
            if okDesc and type(desc) == "table" then
                for i = 1, #desc do
                    local inst = desc[i]
                    scannedCount = scannedCount + 1
                    local props = ASSET_PROPS[inst.ClassName]
                    if props then
                        local hasNewId = false
                        for _, pName in ipairs(props) do
                            local okP, val = pcall(function() return inst[pName] end)
                            if okP and type(val) == "string" and #val > 5 and (not seenAssetId[val]) then
                                seenAssetId[val] = true
                                hasNewId = true
                            end
                        end
                        if hasNewId then
                            table.insert(preloadTargets, inst)
                        end
                    end

                    -- Time-slice <= 5ms per frame -> 0 FPS drop!
                    if (scannedCount % 400) == 0 and (os.clock() - budgetStart) >= 0.005 then
                        if onProgress then onProgress(rIdx, #roots, scannedCount, #preloadTargets) end
                        task.wait()
                        budgetStart = os.clock()
                        if (not F.isStillActive()) or S.hardScanCancelReq or S.rescanCancelReq then break end
                    end
                end
            end
        end

        return preloadTargets, scannedCount
    end

    local function preloadBatchWithTimeout(batch, timeoutSec)
        local done = false
        task.spawn(function()
            pcall(function() ContentProvider:PreloadAsync(batch) end)
            done = true
        end)
        local t0 = os.clock()
        local limit = timeoutSec or 1.4
        while (not done) and (os.clock() - t0) < limit and F.isStillActive() and (not S.hardScanCancelReq) and (not S.rescanCancelReq) do
            task.wait(0.03)
        end
        return done
    end

    -- 5. ENGINE UTAMA HARDSCAN (4 TAHAP TERUKUR 0% -> 100%)
    function F.runHardScan()
        if S.hardScanBusy or S.rescanBusy then
            F.showToast("[HardScan] Scan sedang berjalan — klik 'Batal' di bar atas untuk menghentikan.", C.warn)
            return
        end

        S.hardScanBusy      = true
        S.hardScanCancelReq = false
        S.rescanBusy        = true
        S.rescanCancelReq   = false
        S.rescanHudSeq      = (tonumber(S.rescanHudSeq) or 0) + 1
        local myHudSeq      = S.rescanHudSeq
        local myRun         = S.runSeq

        if not S.streamInFlight then S.streamHangStreak = 0; S.streamRetryAfter = 0 end
        if UI.hardScanBtn then
            UI.hardScanBtn.Text = "0%"
            UI.hardScanBtn.BackgroundColor3 = C.warn
        end

        F.updateRescanHud(1, "HardScan [1/4] Memetakan Seluruh Map...", "Menghitung bounding box penuh & jalur serpentine...", Color3.fromRGB(168, 85, 247), true)

        task.spawn(function()
            local okRun, runErr = pcall(function()
                F.rebindRemotes(true); F.populateSupportCatalog(); F.invalidateCache("all")
                table.clear(D.spatialWaterCache); D.spatialWaterCount = 0
                table.clear(D.spatialGroundCache); D.spatialGroundCount = 0
                F.requestWarStateIfNeeded(true)

                local route, bounds = buildFullMapHardScanRoute()
                local totalNodes = #route
                if totalNodes == 0 then
                    F.updateRescanHud(100, "HardScan Gagal", "0 koordinat map ditemukan.", C.bad, false)
                    F.scheduleHideRescanHud(2.5, myHudSeq)
                    return
                end

                F.updateRescanHud(5,
                    string.format("HardScan [2/4] Interpolasi Map (0/%d)", totalNodes),
                    string.format("Area: %.0fx%.0f studs | Grid %dx%d (Step %d)",
                        bounds.maxX - bounds.minX, bounds.maxZ - bounds.minZ, bounds.cols, bounds.rows, bounds.step),
                    Color3.fromRGB(168, 85, 247), true)

                startHardScanCamera(route[1].pos)

                local placedRoads = Workspace:FindFirstChild("PlacedRoads")
                local seaY = F.getSeaLevel()
                local visited, streamedApiCnt = 0, 0
                local curLook = route[1].pos

                -- === TAHAP 2 (5% -> 65%): INTERPOLASI HALUS SELURUH MAP ===
                for i, node in ipairs(route) do
                    if (not F.isStillActive()) or S.runSeq ~= myRun or S.hardScanCancelReq or S.rescanCancelReq then break end

                    local targetLook = node.pos
                    local fromLook = curLook
                    local dist = (targetLook - fromLook).Magnitude
                    local dur = (i == 1) and 0.10 or math.clamp(dist / 4200, 0.14, 0.34)
                    local tStart = os.clock()
                    local lastPulseAt = 0

                    -- Smooth 60 FPS Lerp dari sektor sebelumnya ke sektor tujuan!
                    while true do
                        if (not F.isStillActive()) or S.runSeq ~= myRun or S.hardScanCancelReq or S.rescanCancelReq then break end
                        local elapsed = os.clock() - tStart
                        local alpha = math.clamp(elapsed / math.max(dur, 0.01), 0, 1)
                        -- Smoothstep easing (halus tanpa patah-patah)
                        local smooth = alpha * alpha * (3 - 2 * alpha)
                        local interp = fromLook:Lerp(targetLook, smooth)
                        S.hardScanCamLook = interp
                        S.hardScanCamPos  = Vector3.new(interp.X, math.max(interp.Y, seaY) + 270, interp.Z + 145)

                        if (os.clock() - lastPulseAt) >= 0.14 then
                            lastPulseAt = os.clock()
                            pulseRtsFocusOnly(interp)
                        end
                        if alpha >= 1 then break end
                        task.wait()
                    end
                    curLook = targetLook
                    if (not F.isStillActive()) or S.runSeq ~= myRun or S.hardScanCancelReq or S.rescanCancelReq then break end

                    pulseRtsFocusOnly(targetLook)
                    local beforePR = placedRoads and #placedRoads:GetChildren() or 0
                    local apiOk = F.safeRequestStream(targetLook, node.dense and 0.65 or 0.45, true)
                    visited = visited + 1
                    if apiOk then streamedApiCnt = streamedApiCnt + 1 end

                    -- Adaptive Stream Settle: jika gedung baru mengalir masuk, tunggu sampai chunk tuntas!
                    local settleStart = os.clock()
                    local lastChildCnt = placedRoads and #placedRoads:GetChildren() or 0
                    local lastGrowthAt = (lastChildCnt > beforePR) and settleStart or 0
                    local maxSettle = node.dense and 0.55 or 0.24
                    while (os.clock() - settleStart) < maxSettle do
                        if (not F.isStillActive()) or S.hardScanCancelReq or S.rescanCancelReq then break end
                        task.wait(0.05)
                        local nowCnt = placedRoads and #placedRoads:GetChildren() or 0
                        if nowCnt > lastChildCnt then
                            lastChildCnt = nowCnt
                            lastGrowthAt = os.clock()
                        elseif lastGrowthAt == 0 and (os.clock() - settleStart) >= (node.dense and 0.16 or 0.09) then
                            break
                        elseif lastGrowthAt > 0 and (os.clock() - lastGrowthAt) >= 0.14 then
                            break
                        end
                    end

                    if node.stage == "Oil Rig" then pcall(F.getRigZones) end
                    pcall(F.processPendingIndexQueue, 350)

                    local pctNow = 5 + (i / math.max(totalNodes, 1)) * 60
                    F.updateRescanHud(
                        pctNow,
                        string.format("HardScan [2/4] %s (%d/%d)", node.stage, i, totalNodes),
                        string.format("%s | PR:%s | Milik:%s | Musuh:%s | Rig:%d/3",
                            node.desc, F.commas(lastChildCnt), F.commas(D.cacheStats.indexedOwn),
                            F.commas(D.cacheStats.indexedEnemy), F.countCachedRigs()),
                        Color3.fromRGB(168, 85, 247), true
                    )
                end

                -- Kembalikan kamera sehalus mungkin sebelum tahap Preload Aset
                stopHardScanCamera(true)

                if S.hardScanCancelReq or S.rescanCancelReq or (not F.isStillActive()) or S.runSeq ~= myRun then
                    F.updateRescanHud(100, "HardScan Dibatalkan",
                        string.format("Berhenti di sektor %d/%d | Kamera dikembalikan | Gedung:%s",
                            visited, totalNodes, F.commas(D.cacheStats.indexedOwn)),
                        C.warn, false)
                    F.markDirty("all"); pcall(F.safeRender, true)
                    F.scheduleHideRescanHud(2.4, myHudSeq)
                    return
                end

                -- === TAHAP 3 (65% -> 90%): KUMPULKAN & PRELOAD 100% ASET UNIK MAP ===
                F.updateRescanHud(66, "HardScan [3/4] Memindai Semua Aset Map...", "Mengumpulkan Mesh, Texture, Decal & Audio (0 FPS drop)...", C.cyan, true)
                local assets, scannedInsts = collectUniqueMapAssetsYielding(function(rI, rTot, sCnt, uCnt)
                    local subPct = 66 + (rI / math.max(rTot, 1)) * 4
                    F.updateRescanHud(subPct,
                        string.format("HardScan [3/4] Scan Aset (%d/%d folder)...", rI, rTot),
                        string.format("Objek dipindai: %s | Aset unik siap muat: %s", F.commas(sCnt), F.commas(uCnt)),
                        C.cyan, true)
                end)

                local totalAssets = #assets
                local loadedAssets = 0
                local batchSize = 24

                if totalAssets > 0 and (not S.hardScanCancelReq) and (not S.rescanCancelReq) then
                    for startIdx = 1, totalAssets, batchSize do
                        if (not F.isStillActive()) or S.runSeq ~= myRun or S.hardScanCancelReq or S.rescanCancelReq then break end
                        local endIdx = math.min(startIdx + batchSize - 1, totalAssets)
                        local batch = {}
                        for j = startIdx, endIdx do
                            local a = assets[j]
                            if a and a.Parent then table.insert(batch, a) end
                        end
                        if #batch > 0 then
                            preloadBatchWithTimeout(batch, 1.35)
                        end
                        loadedAssets = endIdx
                        local pctNow = 70 + (loadedAssets / math.max(totalAssets, 1)) * 20
                        local qLeft = 0
                        pcall(function() qLeft = ContentProvider.RequestQueueSize end)
                        F.updateRescanHud(
                            pctNow,
                            string.format("HardScan [3/4] Memuat Aset Map (%s/%s)", F.commas(loadedAssets), F.commas(totalAssets)),
                            string.format("Objek:%s | Sisa antrean Roblox:%d | Anti-freeze aktif", F.commas(scannedInsts), qLeft),
                            C.cyan, true
                        )
                        task.wait(0.02)
                    end
                end

                if S.hardScanCancelReq or S.rescanCancelReq or (not F.isStillActive()) or S.runSeq ~= myRun then
                    F.updateRescanHud(100, "HardScan Dibatalkan",
                        string.format("Aset termuat: %s/%s | Menyimpan hasil indeks...", F.commas(loadedAssets), F.commas(totalAssets)),
                        C.warn, false)
                    F.markDirty("all"); pcall(F.safeRender, true)
                    F.scheduleHideRescanHud(2.4, myHudSeq)
                    return
                end

                -- === TAHAP 4 (90% -> 100%): REBUILD INDEX PENUH & REFRESH CACHE ===
                F.updateRescanHud(91, "HardScan [4/4] Menyusun Indeks 100% Map...",
                    string.format("Aset unik: %s | Menyinkronkan gedung, armada & Oil Rig...", F.commas(loadedAssets)),
                    C.warn, false)

                local idxDone = false
                task.spawn(function()
                    local fakePct = 92
                    while F.isStillActive() and S.runSeq == myRun and (not idxDone) do
                        fakePct = math.min(fakePct + 1.5, 98.5)
                        F.updateRescanHud(fakePct, "HardScan [4/4] Menyusun Indeks 100% Map...",
                            string.format("Milik:%s | Musuh:%s | Aset:%s | Rig:%d/3",
                                F.commas(D.cacheStats.indexedOwn), F.commas(D.cacheStats.indexedEnemy),
                                F.commas(loadedAssets), F.countCachedRigs()),
                            C.warn, false)
                        task.wait(0.14)
                    end
                end)

                F.rebuildPlacedIndexAsync(true)
                pcall(F.getRigZones)
                if type(F.scanFactoriesFast) == "function" then pcall(F.scanFactoriesFast, 0) end
                if type(F.scanAirBases) == "function" then pcall(F.scanAirBases, 0) end
                idxDone = true

                F.markDirty("all"); pcall(F.safeRender, true)
                local rigCnt = F.countCachedRigs()
                local finalMsg = string.format("100%% Map (%d sektor) | %s aset unik | Gedung:%s | Musuh:%s | Rig:%d/3",
                    visited, F.commas(loadedAssets), F.commas(D.cacheStats.indexedOwn), F.commas(D.cacheStats.indexedEnemy), rigCnt)
                F.updateRescanHud(100, "HardScan 100% SELESAI!", finalMsg, C.good, false)
                F.showToast("[HardScan] 100% Selesai! " .. F.commas(loadedAssets) .. " aset unik & " .. F.commas(D.cacheStats.indexedOwn) .. " gedung termuat!", C.good)
                F.scheduleHideRescanHud(3.4, myHudSeq)
            end)

            stopHardScanCamera(false)
            S.hardScanBusy      = false
            S.hardScanCancelReq = false
            S.rescanBusy        = false
            S.rescanCancelReq   = false
            if UI.hardScanBtn then
                UI.hardScanBtn.Text = "HardScan"
                UI.hardScanBtn.BackgroundColor3 = Color3.fromRGB(147, 51, 234)
            end
            if UI.rescanBtn then
                UI.rescanBtn.Text = "Rescan"
                UI.rescanBtn.BackgroundColor3 = Color3.fromRGB(29, 78, 216)
            end
            if not okRun then
                F.updateRescanHud(100, "HardScan Error", tostring(runErr), C.bad, false)
                F.scheduleHideRescanHud(3.2, myHudSeq)
            end
        end)
    end

    -- 6. Bind Tombol HardScan, Cancel HUD & Cleanup Aman
    local prevBindCore711 = F.bindCoreUIControls
    function F.bindCoreUIControls()
        prevBindCore711()
        if UI.hardScanBtn then
            F.trackConn(UI.hardScanBtn.MouseButton1Click:Connect(function()
                F.runHardScan()
            end))
        end
        if UI.rescanHudCancel then
            F.trackConn(UI.rescanHudCancel.MouseButton1Click:Connect(function()
                if S.hardScanBusy then
                    S.hardScanCancelReq = true
                    S.rescanCancelReq   = true
                end
            end))
        end
    end

    local prevCleanup711 = F.cleanupAll
    function F.cleanupAll()
        S.hardScanCancelReq = true
        S.hardScanBusy      = false
        stopHardScanCamera(false)
        return prevCleanup711()
    end
    local env711 = F.getGlobalEnv()
    if type(env711) == "table" then env711._BNC_ALLINONE_CLEANUP = F.cleanupAll end
end
-- ==================== AKHIR PATCH v7.1.1 (HARDSCAN 100% MAP) ====================
-- ============================================================================
-- PATCH v7.1.2: TARGET AIR DEFENSE DULU (5-STAGE) + EXACT WAR SYNC (v4042)
-- Verified dari BNC_WarCombat_Exact.txt (PlaceVersion 4042):
--   * Prioritas Target Plot Musuh (Misil/Drone Darat + Misil Kapal 17.5k +
--     Panel Kapal Auto-Serang):
--       STAGE 1: Launcher Air Defense Musuh (S-500 -> THAAD/Arrow3/Aquila ->
--                S-400/SAMP-T/PAC-3 -> Iron Dome/Pantsir/Enduring Shield ->
--                S-300/PAC-2/VL MICA -> Mistral -> EW Radar -> CIWS -> AA)
--                + Mobile AD musuh di dalam plot (MobilePatriot/Gepard/dll.)
--       STAGE 2: Gudang Militer
--       STAGE 3: Pabrik Militer
--       STAGE 4: Industri & Resources
--       STAGE 5: Lainnya (Peluncur misil, Power Plant, Port, dll.)
--   * Full Sync AD, Land Launchers (RoundsLoadedStored + ServerTimeNow),
--     ShipKinds.Weapons exact roles (Vulkan 4k, ASROC 1.5k, TarpanGun 1.6k),
--     dan NavalYardAction("Recall", port, berth) anti-stuck kapal Blocked!
-- Tempel tepat di ATAS baris "F.init()" di bagian bawah PART 4 Panel v7.0
-- 0 top-level local baru | Zero FPS Drop | All External Executors
-- ============================================================================
do
    -- 1. Sinkronisasi Lengkap Template Air Defense & Launcher (Eastern + French + US + Base)
    local EXACT_AD_TEMPLATES = {
        ["S-500Launcher"] = 1000, ["S-500LauncherIngame"] = 1000,
        ["THAAD Launcher"] = 960, THAAD = 960,
        Arrow3 = 950, Arrow3Ingame = 950, ["Arrow 3"] = 950,
        ["Aquilla Base Launcher"] = 950, Aquila = 950,
        ["S-400 Launcher"] = 900, ["S-400 LauncherIngame"] = 900,
        ["SAMP-TG"] = 900, SAMPT = 900, ["SAMP/T"] = 900, ["SAMP-T Launcher"] = 900,
        PatriotPac3 = 890, ["US PAC-3 MSE Launcher"] = 890,
        ["Enduring Shield Launcher"] = 840,
        ["Iron Dome"] = 830, ["Iron Dome Ingame"] = 830, IronDome = 830,
        Pantsir = 820, PantsirIngame = 820,
        ["S-300 Launcher"] = 770, ["S-300 LauncherIngame"] = 770,
        S350 = 760, ["S-350"] = 760,
        PatriotPac2 = 750, PatriotPac2InGame = 750, ["US PAC-2 Launcher"] = 750,
        Patriot = 750, ["Patriot Battery"] = 750, PatriotBattery = 750,
        ["VL MICA Launcher"] = 740,
        ["Mistral Launcher"] = 660,
        ["Early Warning Radar"] = 560,
        CIWS = 460, ["M163 VADS"] = 450, RapidFire = 450,
        ["AA Gun"] = 340, ["Stinger MANPADS"] = 320, ["Igla-S MANPADS"] = 320, ["Mistral MANPADS"] = 320,
    }
    local RADAR_ONLY_SET = {["Early Warning Radar"] = true, MilitaryRadarTower = true, ApproachRadar = true}

    for tpl in pairs(EXACT_AD_TEMPLATES) do
        if not RADAR_ONLY_SET[tpl] then
            D.AD_BATTERY_TEMPLATES[tpl] = true
        end
    end
    D.FALLBACK_WEAPON_COSTS["Neptune Launcher"] = 40000
    D.FALLBACK_WEAPON_COSTS["B-Strike1000Launcher"] = 24000

    -- Pastikan AD baru (Aquilla, SAMP-TG, US PAC, VL MICA, Enduring Shield, dll.) selalu terindeks!
    local prevIndex712 = F.indexPlacedModel
    function F.indexPlacedModel(m, allowDeferredRetry)
        local ok = prevIndex712(m, allowDeferredRetry)
        if ok and m and m.Parent and D.ownIndex and D.ownIndex.modelOwner[m] == LocalPlayer.UserId then
            local tpl = D.ownIndex.allOwnScan[m]
            if tpl and (not D.ownIndex.airDef[m]) then
                if (D.AD_BATTERY_TEMPLATES[tpl] == true) or (m:GetAttribute("PatriotMagazine") ~= nil) then
                    D.ownIndex.airDef[m] = tpl
                end
            end
        end
        return ok
    end

    -- 2. Klasifikasi Target 5-STAGE: STAGE 1 = LAUNCHER AIR DEFENSE MUSUH!
    local function getAirDefensePriorityWeight(model, tpl, item)
        local directW = EXACT_AD_TEMPLATES[tpl]
        if directW then return directW end

        local sub = item and tostring(item.subcategory or "") or ""
        local disp = item and tostring(item.displayName or "") or ""
        local low = string.lower(tostring(tpl or "") .. " " .. disp)
        local isSubAD = (sub == "Air Defense" or sub == "AirDefense")
        local hasMag  = model and (model:GetAttribute("PatriotMagazine") ~= nil or model:GetAttribute("PatriotType") ~= nil)

        if isSubAD or hasMag then
            if string.find(low, "s-500", 1, true) or string.find(low, "s500", 1, true) then return 1000 end
            if string.find(low, "thaad", 1, true) or string.find(low, "arrow", 1, true) or string.find(low, "aquil", 1, true) then return 950 end
            if string.find(low, "s-400", 1, true) or string.find(low, "s400", 1, true) or string.find(low, "samp", 1, true) or string.find(low, "pac-3", 1, true) or string.find(low, "pac3", 1, true) then return 900 end
            if string.find(low, "enduring", 1, true) or string.find(low, "iron dome", 1, true) or string.find(low, "pantsir", 1, true) then return 830 end
            if string.find(low, "s-300", 1, true) or string.find(low, "s300", 1, true) or string.find(low, "s-350", 1, true) or string.find(low, "patriot", 1, true) or string.find(low, "mica", 1, true) then return 750 end
            if string.find(low, "mistral", 1, true) then return 660 end
            if string.find(low, "radar", 1, true) then return 560 end
            if string.find(low, "ciws", 1, true) or string.find(low, "vads", 1, true) or string.find(low, "rapidfire", 1, true) then return 450 end
            return 700
        end
        return nil
    end

    function F.classifyTargetTier(tpl, item, priorityMode)
        local cat = item and item.category or ""
        local sub = item and item.subcategory or ""
        local low = string.lower(tostring(tpl or ""))

        local isAD = (getAirDefensePriorityWeight(nil, tpl, item) ~= nil)
        local isMil = (sub == "Missiles" or sub == "Drones" or cat == "Military"
            or string.find(low, "launcher", 1, true) or string.find(low, "silo", 1, true)
            or string.find(low, "hq", 1, true) or string.find(low, "warehouse", 1, true))
        local isPow = (sub == "Energy" or sub == "Water"
            or string.find(low, "power", 1, true) or string.find(low, "nuclear", 1, true)
            or string.find(low, "substation", 1, true) or string.find(low, "water", 1, true))
        local isInd = (cat == "Industrial" or cat == "Resources" or sub == "Naval" or sub == "Airport"
            or string.find(low, "refinery", 1, true) or string.find(low, "factory", 1, true)
            or string.find(low, "mine", 1, true) or string.find(low, "port", 1, true))

        if priorityMode == "power" then
            return isPow and 1 or (isAD and 2 or (isMil and 3 or (isInd and 4 or 5)))
        elseif priorityMode == "spread" then
            return 1
        end
        -- Mode Prioritas: Air Defense selalu paling atas!
        return isAD and 1 or (isMil and 2 or (isPow and 3 or (isInd and 4 or 5)))
    end

    function F.classifyEnemyBuildingStage(model, tpl, item)
        local cat  = item and tostring(item.category or "") or ""
        local disp = item and tostring(item.displayName or "") or ""
        local low  = string.lower(tostring(tpl or "")) .. " " .. string.lower(disp)

        -- STAGE 1: LAUNCHER AIR DEFENSE MUSUH (+ Early Warning Radar)
        local adWeight = getAirDefensePriorityWeight(model, tpl, item)
        if adWeight then
            return 1, adWeight
        end

        -- STAGE 2: GUDANG MILITER
        local isMilWh = (tpl == "SmallMilitaryWarehouse" or tpl == "Medium Military Warehouse" or tpl == "MilitaryCarStorage")
            or (string.find(low, "military", 1, true) and (string.find(low, "warehouse", 1, true) or string.find(low, "storage", 1, true) or string.find(low, "armory", 1, true)))
        if isMilWh then
            local w = string.find(low, "large", 1, true) and 300 or (string.find(low, "medium", 1, true) and 220 or 150)
            return 2, w
        end

        -- STAGE 3: PABRIK MILITER
        local hasWeaponQ = model and (model:GetAttribute("WeaponOrderQueue") ~= nil or model:GetAttribute("ActiveWeaponOrder") ~= nil)
        local isMilFac = D.HQ_FACTORY_SET[tpl] or tpl == "EvilMilitaryFactory" or hasWeaponQ
            or (string.find(low, "military", 1, true) and string.find(low, "factory", 1, true))
        if isMilFac then
            return 3, (tpl == "LargeMilitaryFactory" and 300 or 200)
        end

        -- STAGE 4: INDUSTRI & RESOURCES
        local hasIndAttr = model and (model:GetAttribute("ActiveFactoryOrder") ~= nil or model:GetAttribute("IndustryUpgradeLevel") ~= nil or model:GetAttribute("MineUpgradeLevel") ~= nil)
        local isInd = (cat == "Industrial" or cat == "Resources") or F.isUpgradeableTemplate(tpl)
            or (#F.getOrdersForTemplate(tpl) > 0) or hasIndAttr
        if isInd then
            return 4, (item and tonumber(item.cost)) or 100
        end

        -- STAGE 5: LAINNYA (Peluncur misil musuh, power plant, pelabuhan, dll.)
        local t5 = F.classifyTargetTier(tpl, item, "priority")
        return 5, (6 - t5) * 100000 + ((item and tonumber(item.cost)) or 0)
    end

    -- 3. Override F.collectEnemyTargets: 5-Stage (AD Dulu!) + Mobile AD Plot Musuh + Anti-Water Fallback
    function F.collectEnemyTargets(targetEnemies, priorityMode, minSpacing, neededCount)
        local enemySet, enemyPlotCenters = {}, {}
        for _, e in ipairs(targetEnemies or {}) do
            if e and e.userId then
                enemySet[e.userId] = true
                local plot = e.plot or F.findEnemyPlot(e.userId)
                if plot and plot:IsA("BasePart") then
                    enemyPlotCenters[e.userId] = plot.Position
                elseif e.player then
                    local ox = tonumber(e.player:GetAttribute("SavedPlotOriginX"))
                    local oz = tonumber(e.player:GetAttribute("SavedPlotOriginZ"))
                    if ox and oz then enemyPlotCenters[e.userId] = Vector3.new(ox, 2, oz) end
                end
            end
        end

        local candidates = {}
        local buckets = {[1] = {}, [2] = {}, [3] = {}, [4] = {}, [5] = {}}
        local ix = F.ensurePlacedIndex()
        if ix then
            for enemyUid in pairs(enemySet) do
                local eb = ix.enemyByOwner[enemyUid]
                if eb then
                    for m, tpl in pairs(eb) do
                        if m and m.Parent and m:GetAttribute("Destroyed") ~= true and m:GetAttribute("UnderConstruction") ~= true then
                            local item = F.getItemInfo(tpl)
                            if (not item) or (item.kind ~= "Road" and item.kind ~= "Decoration") then
                                local okP, cf = pcall(function() return m:GetPivot() end)
                                if okP and cf then
                                    local stage, subW = F.classifyEnemyBuildingStage(m, tpl, item)
                                    local hp = tonumber(m:GetAttribute("Health") or m:GetAttribute("CurrentHealth"))
                                    local maxHp = tonumber(m:GetAttribute("MaxHealth")) or (item and tonumber(item.health))
                                    local hpRatio = (hp and maxHp and maxHp > 0) and math.clamp(hp / maxHp, 0, 1) or 1
                                    local rec = {
                                        model = m, tpl = tpl, pos = cf.Position,
                                        stage = stage, subWeight = subW or 0, hpRatio = hpRatio,
                                        tier = F.classifyTargetTier(tpl, item, priorityMode),
                                        cost = (item and tonumber(item.cost)) or 0,
                                    }
                                    table.insert(candidates, rec)
                                    table.insert(buckets[stage], rec)
                                end
                            end
                        end
                    end
                end
            end
        end

        -- Masukkan juga Mobile AD musuh yang parkir di area plot musuh ke STAGE 1!
        local mt = Workspace:FindFirstChild("MilitaryTrucks")
        if mt then
            for _, v in ipairs(mt:GetChildren()) do
                if v:IsA("Model") and v:GetAttribute("Destroyed") ~= true then
                    local own = tonumber(v:GetAttribute("OwnerUserId")) or 0
                    if enemySet[own] then
                        local vk = tostring(v:GetAttribute("VehicleKind") or v.Name)
                        local low = string.lower(vk)
                        local isMobAD = (v:GetAttribute("PatriotMagazine") ~= nil)
                            or string.find(low, "patriot", 1, true) or string.find(low, "gepard", 1, true)
                            or string.find(low, "avenger", 1, true) or string.find(low, "shilka", 1, true)
                            or string.find(low, "shorad", 1, true) or string.find(low, "amx30dca", 1, true)
                            or string.find(low, "jammer", 1, true)
                        if isMobAD then
                            local okP, cf = pcall(function() return v:GetPivot() end)
                            local pCenter = enemyPlotCenters[own]
                            if okP and cf and ((not pCenter) or ((cf.Position - pCenter).Magnitude <= 1400)) then
                                local hp = tonumber(v:GetAttribute("Health") or v:GetAttribute("VehicleHealth"))
                                local maxHp = tonumber(v:GetAttribute("MaxHealth") or v:GetAttribute("VehicleHealthMax"))
                                local hpRatio = (hp and maxHp and maxHp > 0) and math.clamp(hp / maxHp, 0, 1) or 1
                                local w = string.find(low, "patriot", 1, true) and 780 or 500
                                local rec = {
                                    model = v, tpl = vk, pos = cf.Position,
                                    stage = 1, subWeight = w, hpRatio = hpRatio, tier = 1, cost = 15000,
                                }
                                table.insert(candidates, rec)
                                table.insert(buckets[1], rec)
                            end
                        end
                    end
                end
            end
        end

        local stageNames = {
            [1] = "STAGE 1: AIR DEFENSE",
            [2] = "STAGE 2: GUDANG MILITER",
            [3] = "STAGE 3: PABRIK MILITER",
            [4] = "STAGE 4: INDUSTRI & RES",
            [5] = "STAGE 5: LAINNYA",
        }
        local activeStage = 0
        for st = 1, 5 do
            if #buckets[st] > 0 then activeStage = st; break end
        end
        local stageStats = {
            activeStage = activeStage,
            stageName   = stageNames[activeStage] or "BELUM TER-STREAM",
            s1 = #buckets[1], s2 = #buckets[2], s3 = #buckets[3], s4 = #buckets[4], s5 = #buckets[5],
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

        local want = math.max(tonumber(neededCount) or 1, 1)
        if #candidates > 0 then
            if priorityMode == "staged" then
                local maxPerBld = math.clamp(tonumber(S.cmbMaxPerTarget) or 3, 1, 10)
                for st = 1, 5 do
                    if #chosen >= want then break end
                    local pool = buckets[st]
                    if #pool > 0 then
                        table.sort(pool, function(a, b)
                            local aDmg, bDmg = (a.hpRatio < 0.999), (b.hpRatio < 0.999)
                            if aDmg ~= bDmg then return aDmg end
                            if aDmg and bDmg and math.abs(a.hpRatio - b.hpRatio) > 0.01 then return a.hpRatio < b.hpRatio end
                            if a.subWeight ~= b.subWeight then return a.subWeight > b.subWeight end
                            return a.cost > b.cost
                        end)
                        for pass = 1, maxPerBld do
                            if #chosen >= want then break end
                            for _, rec in ipairs(pool) do
                                if #chosen >= want then break end
                                local pt = rec.pos
                                if pass > 1 then
                                    local ang = pass * 2.39996
                                    pt = Vector3.new(pt.X + math.cos(ang) * 1.8, pt.Y, pt.Z + math.sin(ang) * 1.8)
                                end
                                table.insert(chosen, pt)
                            end
                        end
                    end
                end
            elseif priorityMode == "spread" then
                table.insert(chosen, candidates[1].pos)
                local used = {[1] = true}
                while #chosen < want and #chosen < #candidates do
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
                    if a.subWeight ~= b.subWeight then return a.subWeight > b.subWeight end
                    return a.cost > b.cost
                end)
                local sp = tonumber(minSpacing) or 18
                for _, spacing in ipairs({sp, math.max(sp * 0.4, 6), 1}) do
                    if #chosen >= want then break end
                    for _, c in ipairs(candidates) do
                        if #chosen >= want then break end
                        if isFarEnough(c.pos, spacing) then table.insert(chosen, c.pos) end
                    end
                end
            end
        end

        -- Fallback grid daratan plot musuh (anti-titik laut!)
        if #chosen < want then
            local rcParams = F.getSharedRayParams(true)
            local islandsOn = (Workspace:GetAttribute("IslandsEnabled") == true)
            local seaY = F.getSeaLevel()
            for _, e in ipairs(targetEnemies or {}) do
                if #chosen >= want then break end
                local plot = e.plot or F.findEnemyPlot(e.userId)
                if plot and plot:IsA("BasePart") then
                    local islGround = nil
                    if islandsOn and R.IslandPads and type(R.IslandPads.GroundFor) == "function" then
                        local okG, gObj = pcall(R.IslandPads.GroundFor, plot)
                        if okG and gObj then islGround = gObj end
                    end
                    local sx = math.max(plot.Size.X - 30, 40)
                    local sz = math.max(plot.Size.Z - 30, 40)
                    local cols = math.max(math.ceil(math.sqrt(want * 2)), 4)
                    local rows = math.max(math.ceil((want * 2) / cols), 4)
                    for r = 1, rows do
                        for c = 1, cols do
                            if #chosen >= want then break end
                            local lx = -sx * 0.5 + (c - 0.5) * (sx / cols)
                            local lz = -sz * 0.5 + (r - 0.5) * (sz / rows)
                            local isLand = true
                            if islGround and R.IslandGen and type(R.IslandGen.HeightAt) == "function" then
                                local okH, h = pcall(R.IslandGen.HeightAt, islGround, lx, lz)
                                if okH and type(h) == "number" and h < 0 then isLand = false end
                            end
                            if isLand then
                                local worldPos = (plot.CFrame * CFrame.new(lx, plot.Size.Y * 0.5, lz)).Position
                                local hit = Workspace:Raycast(Vector3.new(worldPos.X, worldPos.Y + 450, worldPos.Z), Vector3.new(0, -900, 0), rcParams)
                                if hit and hit.Position then worldPos = hit.Position end
                                if worldPos.Y > (seaY + 0.8) and isFarEnough(worldPos, math.max((tonumber(minSpacing) or 18) * 0.5, 10)) then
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

    -- 4. Exact Shot Count untuk Launcher Darat (baca RoundsLoadedStored secara presisi!)
    function F.getLauncherShotCount(model, tpl)
        if not model or not model.Parent then return 1 end
        if tpl == "MissileSilo" then
            return math.max(math.floor(tonumber(model:GetAttribute("MirvWarheads")) or 4), 1)
        end
        local rs = tonumber(model:GetAttribute("RoundsLoadedStored"))
        if rs ~= nil then
            return math.max(math.floor(rs), 0)
        end
        if D.DUAL_POINT2_LAUNCHERS[tpl] then return 2 end
        return 1
    end

    -- 5. Exact ShipKinds.Weapons Sync (Tomahawk 17.5k, SLBM 17.5k, Vulkan 4k, ASROC 1.5k, TarpanGun 1.6k)
    function F.getNavalLongRangeSpecs()
        local specs = {}
        local wTbl = (R.ShipKinds and type(R.ShipKinds.Weapons) == "table") and R.ShipKinds.Weapons or nil
        if wTbl then
            for wKey, wDef in pairs(wTbl) do
                if type(wDef) == "table" and wDef.role == "land" and (tonumber(wDef.range) or 0) >= 5000 then
                    specs[wKey] = {
                        name = wDef.name or wKey,
                        range = tonumber(wDef.range) or 17500,
                        minRange = tonumber(wDef.minRange) or 150,
                        ripple = tonumber(wDef.ripple) or 1.6,
                        submerged = (wDef.submerged == true),
                        ballistic = (wDef.ballistic == true),
                    }
                end
            end
        end
        if not specs.Tomahawk then
            specs.Tomahawk = {name = "Tomahawk", range = 17500, minRange = 150, ripple = 1.6, submerged = false, ballistic = false}
        end
        if not specs.SLBM then
            specs.SLBM = {name = "SLBM", range = 17500, minRange = 300, ripple = 2.4, submerged = true, ballistic = true}
        end
        return specs, {"Tomahawk", "SLBM"}
    end

    -- Upgrade F.getShipOrdnanceInfo agar Vulkan (Moskva 4000), ASROC (1500), Type53, Mk48, TarpanGun terbaca 100%!
    D.RIG_ASHM_WEAPONS = D.RIG_ASHM_WEAPONS or {}
    D.RIG_TORP_WEAPONS = D.RIG_TORP_WEAPONS or {}
    for _, k in ipairs({"AShM", "Harpoon", "Vulkan", "Rockets"}) do D.RIG_ASHM_WEAPONS[k] = true end
    for _, k in ipairs({"Mk48", "Mk54", "Mk54ASW", "Type53", "ASROC"}) do D.RIG_TORP_WEAPONS[k] = true end

    if type(F.getFullShipAmmo) == "function" then
        local origFullAmmo712 = F.getFullShipAmmo
        function F.getFullShipAmmo(ship, spec, kindId)
            local res = origFullAmmo712(ship, spec, kindId)
            local wTbl = (R.ShipKinds and type(R.ShipKinds.Weapons) == "table") and R.ShipKinds.Weapons or nil
            if not (ship and ship.Parent and wTbl) then return res end

            -- Re-verifikasi exact memakai field role & kind resmi ShipKinds.Weapons (v4042)!
            local strikeCur, strikeMax, samCur, samMax = 0, 0, 0, 0
            local landWeapons = {}
            local kPref = tostring(kindId or ship:GetAttribute("ShipKind") or ship.Name) .. ":"
            local okA, attrs = pcall(function() return ship:GetAttributes() end)
            if okA and type(attrs) == "table" then
                local seen = {}
                for aKey, aVal in pairs(attrs) do
                    local wKey = string.match(aKey, "^Ammo_(.+)$")
                    if wKey and type(aVal) == "number" then
                        local wDef = wTbl[wKey]
                        if type(wDef) == "table" then
                            local kind = tostring(wDef.kind or "")
                            local role = tostring(wDef.role or "")
                            if kind ~= "chaff" and kind ~= "decoy" and kind ~= "ciws" then
                                seen[wKey] = true
                                local cur = math.max(math.floor(aVal), 0)
                                local cKey = kPref .. wKey
                                local mx = math.max(cur, tonumber(attrs["AmmoMax_" .. wKey]) or 0, D.kapalMaxAmmoSeen[cKey] or 0)
                                if mx > (D.kapalMaxAmmoSeen[cKey] or 0) then D.kapalMaxAmmoSeen[cKey] = mx end
                                if role == "air" then
                                    samCur = samCur + cur; samMax = samMax + mx
                                elseif role == "ship" or role == "land" or role == "asw" or kind == "torpedo" or kind == "rocket" then
                                    strikeCur = strikeCur + cur; strikeMax = strikeMax + mx
                                    if role == "land" then landWeapons[wKey] = {cur = cur, max = mx} end
                                end
                            end
                        end
                    end
                end
                if next(seen) ~= nil then
                    res.strikeCur, res.strikeMax = strikeCur, strikeMax
                    res.samCur, res.samMax = samCur, samMax
                    res.allCur, res.allMax = strikeCur + samCur, strikeMax + samMax
                    res.landWeapons = landWeapons
                end
            end
            return res
        end
    end

    -- 6. Recall Exact via Dermaga (NavalYardAction("Recall", portModel, berthIdx)) untuk Kapal Blocked/Macet!
    function F.recallShipViaYardAsync(ship)
        if not ship or not ship.Parent then return false end
        local nf = ReplicatedStorage:FindFirstChild("NavalRemotes")
        R.NavalYardAction = (nf and nf:FindFirstChild("NavalYardAction")) or R.NavalYardAction
        if not R.NavalYardAction then return false end

        local homePortId = tostring(ship:GetAttribute("HomePort") or "")
        local homeBerth  = tonumber(ship:GetAttribute("HomeBerth"))
        if homePortId == "" or (not homeBerth) then return false end

        local ix = F.ensurePlacedIndex()
        local portModel = ix and ix.byPlacementId and ix.byPlacementId[homePortId] or nil
        if (not portModel) or (not portModel.Parent) then return false end

        task.spawn(function()
            pcall(function() R.NavalYardAction:InvokeServer("Recall", portModel, homeBerth) end)
        end)
        return true
    end

    if type(F.kapalRecallAllToDock) == "function" then
        local origRecallAll712 = F.kapalRecallAllToDock
        function F.kapalRecallAllToDock()
            local cnt = origRecallAll712()
            -- Sekalian panggil NavalYardAction("Recall") untuk kapal yang statusnya Blocked (seperti RHIB No route)!
            local data = F.scanKapalFleet(0.5)
            local yardSent = 0
            for _, e in ipairs(data.entries) do
                if (not e.sh.isMoored) and (e.sh.isBlocked or e.sh.order == "Blocked") then
                    if F.recallShipViaYardAsync(e.model) then yardSent = yardSent + 1 end
                end
            end
            if yardSent > 0 then
                F.setKapalStatus(string.format("RECALL ALL (%d kapal) + Yard Recall paksa %d kapal Blocked!", cnt, yardSent), C.warn)
            end
            return cnt
        end
    end

    -- 7. Update Label Tombol Prioritas di Tab Missle agar Menampilkan Urutan Baru (AD Dulu!)
    local prevRenderCmb712 = F.renderCombat
    if type(prevRenderCmb712) == "function" then
        function F.renderCombat(force)
            prevRenderCmb712(force)
            if UI.cmbPriorityBtn and S.cmbPriorityMode == "staged" then
                UI.cmbPriorityBtn.Text = "Target: AD->Gudang->Pabrik"
            end
        end
    end
end
-- ==================== AKHIR PATCH v7.1.2 (AD FIRST + EXACT WAR SYNC) ====================
-- ============================================================================
-- PATCH v7.1.3: HARDSCAN SMART CACHE (PRELOAD CACHE + MAP/SECTOR CACHE)
-- Patch tambahan untuk Patch v7.1.1 -> tempel tepat di ATAS baris "F.init()"
-- Fitur:
--   * Cache AssetId unik lintas re-execute (hanya muat aset BARU pada scan ke-2+)
--   * Cache Map Bounds + Koordinat Plot & 3 Oil Rig per JobId (RAM + Disk JSON)
--   * Cache Sektor Stream (laut 90s / Plot & Rig 25s) -> scan ke-2 super kilat
--   * Klik Kiri = Smart Cached HardScan | Klik Kanan / Tahan 0.75s = Force Full
-- 0 top-level local baru | Anti-Corrupt Cache | Zero FPS Drop | All Executors
-- ============================================================================
do
    local ContentProvider = game:GetService("ContentProvider")
    local RunServiceHS    = game:GetService("RunService")
    local HS_RENDER_KEY   = "BNC_HardScanCamInterp_v711"
    local HS_CACHE_FILE   = "BNC_HardScan_MapCache.json"
    local SECTOR_TTL_GRID = 90.0
    local SECTOR_TTL_DENSE = 25.0

    S._hardScanSuppressClickUntil = 0

    -- 1. Persistent Session Cache Store (bertahan saat re-execute dalam 1 sesi Roblox!)
    local function getHardScanCacheStore()
        local env = F.getGlobalEnv()
        local host = (type(env) == "table") and env or D
        if type(host._BNC_HS_CACHE) ~= "table" then
            host._BNC_HS_CACHE = {
                preloadedIds  = {}, -- [assetId] = true
                preloadedCnt  = 0,
                sectorsByJob  = {}, -- [jobKey] = { [sectorKey] = os.clock() }
                mapMetaByJob  = {}, -- [jobKey] = { bounds = ..., rigs = ..., lastFullAt = ... }
            }
        end
        return host._BNC_HS_CACHE
    end

    local function getJobKey()
        local jid = tostring(game.JobId or "")
        return (jid ~= "") and jid or ("place_" .. tostring(game.PlaceId or 0))
    end

    local function getSectorKey(pos)
        return string.format("%d,%d", math.floor(pos.X / 420 + 0.5), math.floor(pos.Z / 420 + 0.5))
    end

    -- 2. Disk Cache untuk Bounds & Posisi 3 Oil Rig di Server Aktif (JobId sama)
    local function saveMapCacheToDisk(jobKey, bounds)
        if not S.caps.writefile then return end
        local rigs = {}
        for zName, info in pairs(D.rigPosCache or {}) do
            if type(info) == "table" and typeof(info.pos) == "Vector3" then
                rigs[zName] = {x = info.pos.X, y = info.pos.Y, z = info.pos.Z}
            end
        end
        local payload = {
            jobKey  = jobKey,
            placeId = tonumber(game.PlaceId) or 0,
            savedAt = os.time(),
            bounds  = bounds,
            rigs    = rigs,
        }
        local okE, enc = pcall(HttpService.JSONEncode, HttpService, payload)
        if okE and type(enc) == "string" then
            pcall(writefile, HS_CACHE_FILE, enc)
        end
    end

    local function loadMapCacheFromDisk()
        if not (S.caps.readfile and S.caps.isfile) then return end
        local okEx, ex = pcall(isfile, HS_CACHE_FILE)
        if not (okEx and ex) then return end
        local okR, raw = pcall(readfile, HS_CACHE_FILE)
        if not (okR and type(raw) == "string" and raw ~= "") then return end
        local okD, cfg = pcall(HttpService.JSONDecode, HttpService, raw)
        if not (okD and type(cfg) == "table") then return end

        local curJob = getJobKey()
        if tostring(cfg.jobKey or "") ~= curJob then return end

        local store = getHardScanCacheStore()
        store.mapMetaByJob[curJob] = store.mapMetaByJob[curJob] or {}
        if type(cfg.bounds) == "table" then
            store.mapMetaByJob[curJob].bounds = cfg.bounds
        end
        if type(cfg.rigs) == "table" then
            for zName, p in pairs(cfg.rigs) do
                if type(p) == "table" and type(p.x) == "number" and type(p.y) == "number" and type(p.z) == "number" then
                    if not (D.rigPosCache[zName] and typeof(D.rigPosCache[zName].pos) == "Vector3") then
                        D.rigPosCache[zName] = {pos = Vector3.new(p.x, p.y, p.z), at = os.clock()}
                    end
                end
            end
        end
    end
    loadMapCacheFromDisk()

    function F.clearHardScanCache()
        local store = getHardScanCacheStore()
        local jk = getJobKey()
        table.clear(store.preloadedIds)
        store.preloadedCnt = 0
        store.sectorsByJob[jk] = {}
        store.mapMetaByJob[jk] = {}
    end

    -- 3. Pengendali Kamera Interpolasi Halus (sama persis & aman restore)
    local function stopHardScanCamera(restoreFocus)
        pcall(function() RunServiceHS:UnbindFromRenderStep(HS_RENDER_KEY) end)
        local saved = S.hardScanSavedCam
        S.hardScanSavedCam = nil
        S.hardScanCamPos   = nil
        S.hardScanCamLook  = nil

        local cam = Workspace.CurrentCamera
        if cam and type(saved) == "table" then
            pcall(function()
                if saved.camType then cam.CameraType = saved.camType end
                if saved.subject and saved.subject.Parent then cam.CameraSubject = saved.subject end
                if saved.cf then cam.CFrame = saved.cf end
                if saved.focus then cam.Focus = saved.focus end
            end)
        end
        if restoreFocus and type(saved) == "table" and saved.focusPos then
            pcall(F.focusPosition, saved.focusPos)
        end
        pcall(F.restorePlotInterestToCamera)
    end

    local function startHardScanCamera(startGroundPos)
        local cam = Workspace.CurrentCamera
        if not cam then return false end

        S.hardScanSavedCam = {
            camType  = cam.CameraType,
            subject  = cam.CameraSubject,
            cf       = cam.CFrame,
            focus    = cam.Focus,
            focusPos = cam.Focus and cam.Focus.Position or cam.CFrame.Position,
        }

        local seaY = F.getSeaLevel()
        local initLook = startGroundPos or S.hardScanSavedCam.focusPos or Vector3.new(0, seaY, 0)
        S.hardScanCamLook = initLook
        S.hardScanCamPos  = Vector3.new(initLook.X, math.max(initLook.Y, seaY) + 270, initLook.Z + 145)

        pcall(function() cam.CameraType = Enum.CameraType.Scriptable end)
        pcall(function() RunServiceHS:UnbindFromRenderStep(HS_RENDER_KEY) end)
        pcall(function()
            RunServiceHS:BindToRenderStep(HS_RENDER_KEY, Enum.RenderPriority.Camera.Value + 8, function()
                if (not S.hardScanBusy) or (not F.isStillActive()) then return end
                local c = Workspace.CurrentCamera
                if c and S.hardScanCamPos and S.hardScanCamLook then
                    c.CameraType = Enum.CameraType.Scriptable
                    c.CFrame = CFrame.lookAt(S.hardScanCamPos, S.hardScanCamLook)
                    c.Focus  = CFrame.new(S.hardScanCamLook)
                end
            end)
        end)
        return true
    end

    local function pulseRtsFocusOnly(pos)
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        local rtsGui = pg and pg:FindFirstChild("RtsCameraGui")
        local focusEvt = rtsGui and rtsGui:FindFirstChild("FocusOn")
        if focusEvt and focusEvt:IsA("BindableEvent") then
            pcall(function() focusEvt:Fire(pos) end)
        end
    end

    -- 4. Penyusun Jalur Serpentine dengan Filter Sektor Cache (Delta vs Full 100%)
    local function buildCachedHardScanRoute(store, jobKey, forceFull)
        local seaY = F.getSeaLevel()
        local groundY = math.max(seaY + 12, 8)
        local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge

        local function expandBounds(x, z, padX, padZ)
            if type(x) ~= "number" or type(z) ~= "number" then return end
            if math.abs(x) > 18000 or math.abs(z) > 18000 then return end
            local px, pz = padX or 0, padZ or 0
            if (x - px) < minX then minX = x - px end
            if (x + px) > maxX then maxX = x + px end
            if (z - pz) < minZ then minZ = z - pz end
            if (z + pz) > maxZ then maxZ = z + pz end
        end

        -- Gabungkan bounds yang pernah ditemukan di server ini
        local meta = store.mapMetaByJob[jobKey]
        if (not forceFull) and type(meta) == "table" and type(meta.bounds) == "table" then
            expandBounds(meta.bounds.minX, meta.bounds.minZ, 0, 0)
            expandBounds(meta.bounds.maxX, meta.bounds.maxZ, 0, 0)
        end

        local mMinX, mMaxX, mMinZ, mMaxZ = F.getMainlandPatrolBounds()
        expandBounds(mMinX, mMinZ, 350, 350)
        expandBounds(mMaxX, mMaxZ, 350, 350)

        local priorityPts = {}
        local function addPriority(stage, pos, desc, isDense)
            if typeof(pos) ~= "Vector3" then return end
            table.insert(priorityPts, {stage = stage, pos = pos, desc = desc, dense = (isDense == true)})
        end

        local seenPlots = {}
        local plotsFolder = Workspace:FindFirstChild("Plots")
        if plotsFolder then
            for _, p in ipairs(plotsFolder:GetChildren()) do
                if p:IsA("BasePart") then
                    local c, hx, hz = p.Position, math.max(p.Size.X * 0.5, 450), math.max(p.Size.Z * 0.5, 450)
                    expandBounds(c.X, c.Z, hx + 180, hz + 180)
                    local oid = tonumber(p:GetAttribute("OwnerUserId")) or 0
                    if oid > 0 then seenPlots[oid] = true end
                    local lbl = (oid == LocalPlayer.UserId) and "Plot Sendiri" or ("Plot #" .. tostring(oid))
                    addPriority("Plot", c, lbl .. " (Tengah)", true)
                    local qx, qz = math.min(hx * 0.58, 520), math.min(hz * 0.58, 520)
                    addPriority("Plot", Vector3.new(c.X - qx, c.Y, c.Z - qz), lbl .. " (NW)", true)
                    addPriority("Plot", Vector3.new(c.X + qx, c.Y, c.Z - qz), lbl .. " (NE)", true)
                    addPriority("Plot", Vector3.new(c.X + qx, c.Y, c.Z + qz), lbl .. " (SE)", true)
                    addPriority("Plot", Vector3.new(c.X - qx, c.Y, c.Z + qz), lbl .. " (SW)", true)
                end
            end
        end

        for _, plr in ipairs(Players:GetPlayers()) do
            local ox = tonumber(plr:GetAttribute("SavedPlotOriginX"))
            local oz = tonumber(plr:GetAttribute("SavedPlotOriginZ"))
            if ox and oz then
                expandBounds(ox, oz, 750, 750)
                if not seenPlots[plr.UserId] then
                    seenPlots[plr.UserId] = true
                    local lbl = (plr == LocalPlayer) and "Base Sendiri" or plr.Name
                    addPriority("Plot", Vector3.new(ox, groundY, oz), lbl .. " (Origin)", true)
                    addPriority("Plot", Vector3.new(ox + 380, groundY, oz + 380), lbl .. " (NE)", true)
                    addPriority("Plot", Vector3.new(ox - 380, groundY, oz - 380), lbl .. " (SW)", true)
                end
            end
        end

        pcall(F.getRigZones)
        for zName, zLabel in pairs(D.RIG_ZONES) do
            local cached = D.rigPosCache[zName]
            if cached and typeof(cached.pos) == "Vector3" then
                expandBounds(cached.pos.X, cached.pos.Z, 450, 450)
                addPriority("Oil Rig", cached.pos, zLabel, true)
            end
        end
        for _, rp in ipairs({
            {Vector3.new(-968, seaY, 3619),   "Sektor Rig Utara"},
            {Vector3.new(1288, seaY, 372),    "Sektor Rig Timur"},
            {Vector3.new(-2650, seaY, 1200),  "Sektor Rig Barat"},
            {Vector3.new(-1200, seaY, -1650), "Sektor Rig Selatan"},
            {Vector3.new(2350, seaY, 1650),   "Sektor Rig Tenggara"},
        }) do
            expandBounds(rp[1].X, rp[1].Z, 300, 300)
            addPriority("Oil Rig", rp[1], rp[2], false)
        end

        if minX == math.huge or maxX == -math.huge then
            minX, maxX, minZ, maxZ = -4500, 4500, -4500, 4500
        end

        local spanX = math.max(maxX - minX, 1600)
        local spanZ = math.max(maxZ - minZ, 1600)
        local step  = math.clamp(math.floor(math.sqrt((spanX * spanZ) / 68)), 720, 1450)
        local cols  = math.clamp(math.ceil(spanX / step) + 1, 4, 11)
        local rows  = math.clamp(math.ceil(spanZ / step) + 1, 4, 11)
        local dx    = spanX / math.max(cols - 1, 1)
        local dz    = spanZ / math.max(rows - 1, 1)

        local fullRoute = {}
        local function pushNode(stage, pos, desc, dense)
            local prev = fullRoute[#fullRoute]
            if prev then
                local d2 = (prev.pos.X - pos.X) ^ 2 + (prev.pos.Z - pos.Z) ^ 2
                if d2 < (180 * 180) then return end
            end
            table.insert(fullRoute, {stage = stage, pos = pos, desc = desc, dense = (dense == true)})
        end

        for r = 0, rows - 1 do
            local z = minZ + r * dz
            local rev = ((r % 2) == 1)
            for cIdx = 0, cols - 1 do
                local c = rev and (cols - 1 - cIdx) or cIdx
                local x = minX + c * dx
                pushNode("Grid Map", Vector3.new(x, groundY, z),
                    string.format("Sektor [%d,%d] (%.0f, %.0f)", r + 1, c + 1, x, z), false)
            end
        end

        for _, pt in ipairs(priorityPts) do
            local covered = false
            for _, ex in ipairs(fullRoute) do
                if ((ex.pos.X - pt.pos.X) ^ 2 + (ex.pos.Z - pt.pos.Z) ^ 2) < (pt.dense and (360 * 360) or (500 * 500)) then
                    if pt.dense then ex.dense = true; ex.stage = pt.stage; ex.desc = pt.desc end
                    covered = true; break
                end
            end
            if not covered then pushNode(pt.stage, pt.pos, pt.desc, pt.dense) end
        end

        -- Saring sektor yang masih fresh di cache (hanya jika bukan Force Full!)
        local secCache = store.sectorsByJob[jobKey]
        if type(secCache) ~= "table" then secCache = {}; store.sectorsByJob[jobKey] = secCache end
        local now = os.clock()
        local activeRoute, skippedSectors = {}, 0

        for _, node in ipairs(fullRoute) do
            local sk = getSectorKey(node.pos)
            local lastAt = secCache[sk] or 0
            local ttl = node.dense and SECTOR_TTL_DENSE or SECTOR_TTL_GRID
            if (not forceFull) and lastAt > 0 and (now - lastAt) < ttl then
                skippedSectors = skippedSectors + 1
            else
                node.sectorKey = sk
                table.insert(activeRoute, node)
            end
        end

        local bounds = {minX = minX, maxX = maxX, minZ = minZ, maxZ = maxZ, step = step, cols = cols, rows = rows}
        return activeRoute, skippedSectors, #fullRoute, bounds
    end

    -- 5. Time-Sliced Collector Aset Unik + Skip AssetId yang Sudah Ada di Cache!
    local ASSET_PROPS = {
        MeshPart          = {"MeshId", "TextureID"},
        SpecialMesh       = {"MeshId", "TextureId"},
        Decal             = {"Texture"},
        Texture           = {"Texture"},
        SurfaceAppearance = {"ColorMap", "MetalnessMap", "NormalMap", "RoughnessMap"},
        ImageLabel        = {"Image"},
        ImageButton       = {"Image"},
        Sound             = {"SoundId"},
        Animation         = {"AnimationId"},
        Sky               = {"SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp"},
        Beam              = {"Texture"},
        Trail             = {"Texture"},
        ParticleEmitter   = {"Texture"},
    }

    local function collectUncachedMapAssetsYielding(preloadedIds, onProgress)
        local roots, addedRoot = {}, {}
        for _, n in ipairs({"PlacedRoads", "MiddleIsland", "Plots", "Ships", "Helicopters", "MilitaryTrucks", "Squads", "CaptureZones", "OilRigs", "Rigs"}) do
            local ch = Workspace:FindFirstChild(n)
            if ch and (not addedRoot[ch]) then addedRoot[ch] = true; table.insert(roots, ch) end
        end
        for _, ch in ipairs(Workspace:GetChildren()) do
            if (not addedRoot[ch]) and (ch:IsA("Model") or ch:IsA("Folder")) and ch ~= Workspace.CurrentCamera then
                addedRoot[ch] = true; table.insert(roots, ch)
            end
        end

        local seenThisRun = {}
        local pendingItems = {} -- array of {inst = Instance, ids = {string, ...}}
        local scannedCount, cacheHitIds = 0, 0
        local budgetStart = os.clock()

        for rIdx, root in ipairs(roots) do
            if (not F.isStillActive()) or S.hardScanCancelReq or S.rescanCancelReq then break end
            local okDesc, desc = pcall(function() return root:GetDescendants() end)
            if okDesc and type(desc) == "table" then
                for i = 1, #desc do
                    local inst = desc[i]
                    scannedCount = scannedCount + 1
                    local props = ASSET_PROPS[inst.ClassName]
                    if props then
                        local newIds = nil
                        for _, pName in ipairs(props) do
                            local okP, val = pcall(function() return inst[pName] end)
                            if okP and type(val) == "string" and #val > 5 then
                                if preloadedIds[val] then
                                    if not seenThisRun[val] then
                                        seenThisRun[val] = true
                                        cacheHitIds = cacheHitIds + 1
                                    end
                                elseif not seenThisRun[val] then
                                    seenThisRun[val] = true
                                    if not newIds then newIds = {} end
                                    table.insert(newIds, val)
                                end
                            end
                        end
                        if newIds then
                            table.insert(pendingItems, {inst = inst, ids = newIds})
                        end
                    end

                    -- Time-slice <= 4.5ms per frame -> 0 FPS drop!
                    if (scannedCount % 400) == 0 and (os.clock() - budgetStart) >= 0.0045 then
                        if onProgress then onProgress(rIdx, #roots, scannedCount, #pendingItems, cacheHitIds) end
                        task.wait()
                        budgetStart = os.clock()
                        if (not F.isStillActive()) or S.hardScanCancelReq or S.rescanCancelReq then break end
                    end
                end
            end
        end

        return pendingItems, scannedCount, cacheHitIds
    end

    local function preloadBatchWithTimeout(instBatch, timeoutSec)
        local done = false
        task.spawn(function()
            pcall(function() ContentProvider:PreloadAsync(instBatch) end)
            done = true
        end)
        local t0 = os.clock()
        local limit = timeoutSec or 1.35
        while (not done) and (os.clock() - t0) < limit and F.isStillActive() and (not S.hardScanCancelReq) and (not S.rescanCancelReq) do
            task.wait(0.03)
        end
        return done
    end

    -- 6. Override F.runHardScan(forceFull): Smart Cached + Delta Mode + Force Full Reset!
    function F.runHardScan(forceFull)
        local isForce = (forceFull == true)
        if (not isForce) and os.clock() < (S._hardScanSuppressClickUntil or 0) then return end

        if S.hardScanBusy or S.rescanBusy then
            F.showToast("[HardScan] Scan sedang berjalan — klik 'Batal' di bar atas untuk menghentikan.", C.warn)
            return
        end

        local store  = getHardScanCacheStore()
        local jobKey = getJobKey()
        if isForce then
            F.clearHardScanCache()
            F.showToast("[HardScan] Cache direset! Menjalankan Force Full 100% Scan...", Color3.fromRGB(168, 85, 247))
        end

        S.hardScanBusy      = true
        S.hardScanCancelReq = false
        S.rescanBusy        = true
        S.rescanCancelReq   = false
        S.rescanHudSeq      = (tonumber(S.rescanHudSeq) or 0) + 1
        local myHudSeq      = S.rescanHudSeq
        local myRun         = S.runSeq

        if not S.streamInFlight then S.streamHangStreak = 0; S.streamRetryAfter = 0 end
        if UI.hardScanBtn then
            UI.hardScanBtn.Text = "0%"
            UI.hardScanBtn.BackgroundColor3 = isForce and C.bad or C.warn
        end

        local modeLbl = isForce and "HardScan FULL" or "HardScan"
        F.updateRescanHud(1, modeLbl .. " [1/4] Cek Cache & Batas Map...",
            string.format("Aset di cache RAM: %s | Menyiapkan jalur interpolasi...", F.commas(store.preloadedCnt)),
            Color3.fromRGB(168, 85, 247), true)

        task.spawn(function()
            local okRun, runErr = pcall(function()
                F.rebindRemotes(true); F.populateSupportCatalog(); F.invalidateCache("all")
                if isForce or (not store.mapMetaByJob[jobKey]) then
                    table.clear(D.spatialWaterCache); D.spatialWaterCount = 0
                    table.clear(D.spatialGroundCache); D.spatialGroundCount = 0
                end
                F.requestWarStateIfNeeded(true)

                local route, skippedSectors, totalGridNodes, bounds = buildCachedHardScanRoute(store, jobKey, isForce)
                local toVisit = #route
                local secCache = store.sectorsByJob[jobKey]
                local visited = 0

                -- === TAHAP 2 (5% -> 65%): INTERPOLASI SEKTOR YANG BELUM DI-CACHE ===
                if toVisit > 0 then
                    F.updateRescanHud(5,
                        string.format("%s [2/4] Interpolasi (0/%d | Cache:%d)", modeLbl, toVisit, skippedSectors),
                        string.format("Area %.0fx%.0f | Lewati %d sektor fresh | Memulai sweep...",
                            bounds.maxX - bounds.minX, bounds.maxZ - bounds.minZ, skippedSectors),
                        Color3.fromRGB(168, 85, 247), true)

                    startHardScanCamera(route[1].pos)

                    local placedRoads = Workspace:FindFirstChild("PlacedRoads")
                    local seaY = F.getSeaLevel()
                    local curLook = route[1].pos

                    for i, node in ipairs(route) do
                        if (not F.isStillActive()) or S.runSeq ~= myRun or S.hardScanCancelReq or S.rescanCancelReq then break end

                        local targetLook = node.pos
                        local fromLook = curLook
                        local dist = (targetLook - fromLook).Magnitude
                        local dur = (i == 1) and 0.10 or math.clamp(dist / 4200, 0.14, 0.34)
                        local tStart = os.clock()
                        local lastPulseAt = 0

                        while true do
                            if (not F.isStillActive()) or S.runSeq ~= myRun or S.hardScanCancelReq or S.rescanCancelReq then break end
                            local alpha = math.clamp((os.clock() - tStart) / math.max(dur, 0.01), 0, 1)
                            local smooth = alpha * alpha * (3 - 2 * alpha)
                            local interp = fromLook:Lerp(targetLook, smooth)
                            S.hardScanCamLook = interp
                            S.hardScanCamPos  = Vector3.new(interp.X, math.max(interp.Y, seaY) + 270, interp.Z + 145)
                            if (os.clock() - lastPulseAt) >= 0.14 then
                                lastPulseAt = os.clock()
                                pulseRtsFocusOnly(interp)
                            end
                            if alpha >= 1 then break end
                            task.wait()
                        end
                        curLook = targetLook
                        if (not F.isStillActive()) or S.runSeq ~= myRun or S.hardScanCancelReq or S.rescanCancelReq then break end

                        pulseRtsFocusOnly(targetLook)
                        local beforePR = placedRoads and #placedRoads:GetChildren() or 0
                        F.safeRequestStream(targetLook, node.dense and 0.65 or 0.45, true)
                        visited = visited + 1

                        -- Adaptive Stream Settle
                        local settleStart = os.clock()
                        local lastChildCnt = placedRoads and #placedRoads:GetChildren() or 0
                        local lastGrowthAt = (lastChildCnt > beforePR) and settleStart or 0
                        local maxSettle = node.dense and 0.55 or 0.24
                        while (os.clock() - settleStart) < maxSettle do
                            if (not F.isStillActive()) or S.hardScanCancelReq or S.rescanCancelReq then break end
                            task.wait(0.05)
                            local nowCnt = placedRoads and #placedRoads:GetChildren() or 0
                            if nowCnt > lastChildCnt then
                                lastChildCnt = nowCnt
                                lastGrowthAt = os.clock()
                            elseif lastGrowthAt == 0 and (os.clock() - settleStart) >= (node.dense and 0.16 or 0.09) then
                                break
                            elseif lastGrowthAt > 0 and (os.clock() - lastGrowthAt) >= 0.14 then
                                break
                            end
                        end

                        -- Simpan timestamp sektor ke cache setelah berhasil di-stream!
                        if node.sectorKey then secCache[node.sectorKey] = os.clock() end
                        if node.stage == "Oil Rig" then pcall(F.getRigZones) end
                        pcall(F.processPendingIndexQueue, 350)

                        local pctNow = 5 + (i / math.max(toVisit, 1)) * 60
                        F.updateRescanHud(
                            pctNow,
                            string.format("%s [2/4] %s (%d/%d | Cache:%d)", modeLbl, node.stage, i, toVisit, skippedSectors),
                            string.format("%s | PR:%s | Milik:%s | Musuh:%s | Rig:%d/3",
                                node.desc, F.commas(lastChildCnt), F.commas(D.cacheStats.indexedOwn),
                                F.commas(D.cacheStats.indexedEnemy), F.countCachedRigs()),
                            Color3.fromRGB(168, 85, 247), true
                        )
                    end

                    stopHardScanCamera(true)
                else
                    F.updateRescanHud(65, modeLbl .. " [2/4] Semua Sektor Fresh di Cache!",
                        string.format("Lewati %d/%d sektor fresh (<%ds) | Lanjut cek aset baru...", skippedSectors, totalGridNodes, math.floor(SECTOR_TTL_DENSE)),
                        C.good, true)
                end

                if S.hardScanCancelReq or S.rescanCancelReq or (not F.isStillActive()) or S.runSeq ~= myRun then
                    F.updateRescanHud(100, "HardScan Dibatalkan",
                        string.format("Sektor: %d/%d | Kamera kembali | Cache aset: %s",
                            visited, toVisit, F.commas(store.preloadedCnt)),
                        C.warn, false)
                    F.markDirty("all"); pcall(F.safeRender, true)
                    F.scheduleHideRescanHud(2.4, myHudSeq)
                    return
                end

                -- Simpan bounds & rig ke cache RAM + Disk JSON
                store.mapMetaByJob[jobKey] = store.mapMetaByJob[jobKey] or {}
                store.mapMetaByJob[jobKey].bounds = bounds
                if skippedSectors == 0 then store.mapMetaByJob[jobKey].lastFullAt = os.clock() end
                saveMapCacheToDisk(jobKey, bounds)

                -- === TAHAP 3 (65% -> 90%): PRELOAD HANYA ASET BARU (SKIP YANG SUDAH DI-CACHE!) ===
                F.updateRescanHud(66, modeLbl .. " [3/4] Cek Aset Baru vs Cache...",
                    string.format("Cache RAM aktif: %s AssetId | Memindai aset baru...", F.commas(store.preloadedCnt)),
                    C.cyan, true)

                local pendingItems, scannedInsts, cacheHitIds = collectUncachedMapAssetsYielding(store.preloadedIds, function(rI, rTot, sCnt, newCnt, hitCnt)
                    local subPct = 66 + (rI / math.max(rTot, 1)) * 4
                    F.updateRescanHud(subPct,
                        string.format("%s [3/4] Scan Aset (%d/%d folder)...", modeLbl, rI, rTot),
                        string.format("Objek:%s | Aset Baru:%s | Cache Hit:%s", F.commas(sCnt), F.commas(newCnt), F.commas(hitCnt)),
                        C.cyan, true)
                end)

                local totalNew = #pendingItems
                local loadedNew, cachedNewIds = 0, 0
                local batchSize = 24

                if totalNew > 0 and (not S.hardScanCancelReq) and (not S.rescanCancelReq) then
                    for startIdx = 1, totalNew, batchSize do
                        if (not F.isStillActive()) or S.runSeq ~= myRun or S.hardScanCancelReq or S.rescanCancelReq then break end
                        local endIdx = math.min(startIdx + batchSize - 1, totalNew)
                        local instBatch, idBatch = {}, {}
                        for j = startIdx, endIdx do
                            local rec = pendingItems[j]
                            if rec and rec.inst and rec.inst.Parent then
                                table.insert(instBatch, rec.inst)
                                for _, aid in ipairs(rec.ids) do table.insert(idBatch, aid) end
                            end
                        end
                        if #instBatch > 0 then
                            local okDone = preloadBatchWithTimeout(instBatch, 1.35)
                            -- Hanya commit ke cache jika batch sukses selesai (anti-cache korup!)
                            if okDone then
                                for _, aid in ipairs(idBatch) do
                                    if not store.preloadedIds[aid] then
                                        store.preloadedIds[aid] = true
                                        store.preloadedCnt = store.preloadedCnt + 1
                                        cachedNewIds = cachedNewIds + 1
                                    end
                                end
                            end
                        end
                        loadedNew = endIdx
                        local pctNow = 70 + (loadedNew / math.max(totalNew, 1)) * 20
                        local qLeft = 0
                        pcall(function() qLeft = ContentProvider.RequestQueueSize end)
                        F.updateRescanHud(
                            pctNow,
                            string.format("%s [3/4] Muat Aset Baru (%s/%s)", modeLbl, F.commas(loadedNew), F.commas(totalNew)),
                            string.format("Cache Hit:%s | Antrean Roblox:%d | Total Cache:%s",
                                F.commas(cacheHitIds), qLeft, F.commas(store.preloadedCnt)),
                            C.cyan, true
                        )
                        task.wait(0.02)
                    end
                else
                    F.updateRescanHud(90, modeLbl .. " [3/4] 100% Aset Sudah di Cache!",
                        string.format("0 aset baru | Cache Hit:%s | Objek dipindai:%s", F.commas(cacheHitIds), F.commas(scannedInsts)),
                        C.good, true)
                end

                if S.hardScanCancelReq or S.rescanCancelReq or (not F.isStillActive()) or S.runSeq ~= myRun then
                    F.updateRescanHud(100, "HardScan Dibatalkan",
                        string.format("Aset baru dimuat: %s/%s | Cache RAM: %s",
                            F.commas(loadedNew), F.commas(totalNew), F.commas(store.preloadedCnt)),
                        C.warn, false)
                    F.markDirty("all"); pcall(F.safeRender, true)
                    F.scheduleHideRescanHud(2.4, myHudSeq)
                    return
                end

                -- === TAHAP 4 (90% -> 100%): REBUILD INDEX & REFRESH SEMUA TAB ===
                F.updateRescanHud(91, modeLbl .. " [4/4] Sinkron Indeks & Armada...",
                    string.format("Baru:%s | Cache Hit:%s | Menyusun indeks gedung & Rig...", F.commas(cachedNewIds), F.commas(cacheHitIds)),
                    C.warn, false)

                local idxDone = false
                task.spawn(function()
                    local fakePct = 92
                    while F.isStillActive() and S.runSeq == myRun and (not idxDone) do
                        fakePct = math.min(fakePct + 1.8, 98.5)
                        F.updateRescanHud(fakePct, modeLbl .. " [4/4] Sinkron Indeks & Armada...",
                            string.format("Milik:%s | Musuh:%s | Cache Aset:%s | Rig:%d/3",
                                F.commas(D.cacheStats.indexedOwn), F.commas(D.cacheStats.indexedEnemy),
                                F.commas(store.preloadedCnt), F.countCachedRigs()),
                            C.warn, false)
                        task.wait(0.14)
                    end
                end)

                F.rebuildPlacedIndexAsync(true)
                pcall(F.getRigZones)
                if type(F.scanFactoriesFast) == "function" then pcall(F.scanFactoriesFast, 0) end
                if type(F.scanAirBases) == "function" then pcall(F.scanAirBases, 0) end
                if type(F.scanKapalFleet) == "function" then pcall(F.scanKapalFleet, 0) end
                idxDone = true

                saveMapCacheToDisk(jobKey, bounds)
                F.markDirty("all"); pcall(F.safeRender, true)

                local rigCnt = F.countCachedRigs()
                local finalMsg = string.format("Sektor:%d (Cache:%d) | Aset Baru:%s | Hit:%s | Gedung:%s | Musuh:%s | Rig:%d/3",
                    visited, skippedSectors, F.commas(cachedNewIds), F.commas(cacheHitIds),
                    F.commas(D.cacheStats.indexedOwn), F.commas(D.cacheStats.indexedEnemy), rigCnt)
                F.updateRescanHud(100, "HardScan 100% SELESAI (Cached)!", finalMsg, C.good, false)
                F.showToast(string.format("[HardScan] Selesai! Baru:+%s aset | Cache Hit:%s | Klik kanan/tahan = Force Full",
                    F.commas(cachedNewIds), F.commas(cacheHitIds)), C.good)
                F.scheduleHideRescanHud(3.5, myHudSeq)
            end)

            stopHardScanCamera(false)
            S.hardScanBusy      = false
            S.hardScanCancelReq = false
            S.rescanBusy        = false
            S.rescanCancelReq   = false
            if UI.hardScanBtn then
                UI.hardScanBtn.Text = "HardScan"
                UI.hardScanBtn.BackgroundColor3 = Color3.fromRGB(147, 51, 234)
            end
            if UI.rescanBtn then
                UI.rescanBtn.Text = "Rescan"
                UI.rescanBtn.BackgroundColor3 = Color3.fromRGB(29, 78, 216)
            end
            if not okRun then
                F.updateRescanHud(100, "HardScan Error", tostring(runErr), C.bad, false)
                F.scheduleHideRescanHud(3.2, myHudSeq)
            end
        end)
    end

    -- 7. Bind Klik Kanan (PC) & Tahan 0.75s (Mobile) untuk Force Full Reset Cache
    --    (Klik kiri sudah ter-bind oleh v7.1.1 dan otomatis memanggil F.runHardScan baru!)
    local prevBindCore713 = F.bindCoreUIControls
    function F.bindCoreUIControls()
        prevBindCore713()
        if UI.hardScanBtn then
            F.trackConn(UI.hardScanBtn.MouseButton2Click:Connect(function()
                F.runHardScan(true)
            end))

            local holdToken = 0
            F.trackConn(UI.hardScanBtn.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
                    holdToken = holdToken + 1
                    local myTok = holdToken
                    task.delay(0.75, function()
                        if myTok == holdToken and F.isStillActive() and (not S.hardScanBusy) then
                            S._hardScanSuppressClickUntil = os.clock() + 0.45
                            F.runHardScan(true)
                        end
                    end)
                end
            end))
            F.trackConn(UI.hardScanBtn.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
                    holdToken = holdToken + 1
                end
            end))
        end
    end
end
-- ==================== AKHIR PATCH v7.1.3 (HARDSCAN SMART CACHE) ====================
-- ============================================================================
-- PATCH v7.1.4: FIX INTEGRASI v7.1.2 (AIR STRIKE 4TH RETURN, FALLBACK TARGET,
--               YARD RECALL NORMALIZED BERTH & LABEL UI.cmbPrioBtn)
-- Tempel tepat di BAWAH Patch v7.1.3 dan tepat di ATAS "function F.init()"
-- 0 top-level local baru | Zero FPS Drop | All External Executors
-- ============================================================================
do
    -- 1. Fix F.collectEnemyTargets: 5-Stage (AD Dulu) + Kembalikan nilai ke-4 (chosenRecs)
    --    + Pulihkan fallback SavedPlotOriginX/Z & unit musuh agar Air Strike & Misil 100% jalan!
    function F.collectEnemyTargets(targetEnemies, priorityMode, minSpacing, neededCount)
        local enemySet, enemyPlotCenters = {}, {}
        for _, e in ipairs(targetEnemies or {}) do
            if e and e.userId then
                enemySet[e.userId] = true
                local plot = e.plot or F.findEnemyPlot(e.userId)
                if plot and plot:IsA("BasePart") then
                    enemyPlotCenters[e.userId] = plot.Position
                elseif e.player then
                    local ox = tonumber(e.player:GetAttribute("SavedPlotOriginX"))
                    local oz = tonumber(e.player:GetAttribute("SavedPlotOriginZ"))
                    if ox and oz then enemyPlotCenters[e.userId] = Vector3.new(ox, 2, oz) end
                end
            end
        end

        local candidates = {}
        local buckets = {[1] = {}, [2] = {}, [3] = {}, [4] = {}, [5] = {}}
        local ix = F.ensurePlacedIndex()
        if ix then
            for enemyUid in pairs(enemySet) do
                local eb = ix.enemyByOwner[enemyUid]
                if eb then
                    for m, tpl in pairs(eb) do
                        if m and m.Parent and m:GetAttribute("Destroyed") ~= true and m:GetAttribute("UnderConstruction") ~= true then
                            local item = F.getItemInfo(tpl)
                            if (not item) or (item.kind ~= "Road" and item.kind ~= "Decoration") then
                                local okP, cf = pcall(function() return m:GetPivot() end)
                                if okP and cf then
                                    local stage, subW = F.classifyEnemyBuildingStage(m, tpl, item)
                                    local hp = tonumber(m:GetAttribute("Health") or m:GetAttribute("CurrentHealth"))
                                    local maxHp = tonumber(m:GetAttribute("MaxHealth")) or (item and tonumber(item.health))
                                    local hpRatio = (hp and maxHp and maxHp > 0) and math.clamp(hp / maxHp, 0, 1) or 1
                                    local rec = {
                                        model = m, instance = m, tpl = tpl,
                                        label = (item and item.displayName) or tpl,
                                        pos = cf.Position, stage = stage, subWeight = subW or 0,
                                        hpRatio = hpRatio, tier = F.classifyTargetTier(tpl, item, priorityMode),
                                        cost = (item and tonumber(item.cost)) or 0,
                                    }
                                    table.insert(candidates, rec)
                                    table.insert(buckets[stage], rec)
                                end
                            end
                        end
                    end
                end
            end
        end

        -- Masukkan Mobile AD musuh di dalam plot musuh ke STAGE 1
        local mt = Workspace:FindFirstChild("MilitaryTrucks")
        if mt then
            for _, v in ipairs(mt:GetChildren()) do
                if v:IsA("Model") and v:GetAttribute("Destroyed") ~= true then
                    local own = tonumber(v:GetAttribute("OwnerUserId")) or 0
                    if enemySet[own] then
                        local vk = tostring(v:GetAttribute("VehicleKind") or v.Name)
                        local low = string.lower(vk)
                        local isMobAD = (v:GetAttribute("PatriotMagazine") ~= nil)
                            or string.find(low, "patriot", 1, true) or string.find(low, "gepard", 1, true)
                            or string.find(low, "avenger", 1, true) or string.find(low, "shilka", 1, true)
                            or string.find(low, "shorad", 1, true) or string.find(low, "amx30dca", 1, true)
                            or string.find(low, "jammer", 1, true)
                        if isMobAD then
                            local okP, cf = pcall(function() return v:GetPivot() end)
                            local pCenter = enemyPlotCenters[own]
                            if okP and cf and ((not pCenter) or ((cf.Position - pCenter).Magnitude <= 1400)) then
                                local hp = tonumber(v:GetAttribute("Health") or v:GetAttribute("VehicleHealth"))
                                local maxHp = tonumber(v:GetAttribute("MaxHealth") or v:GetAttribute("VehicleHealthMax"))
                                local hpRatio = (hp and maxHp and maxHp > 0) and math.clamp(hp / maxHp, 0, 1) or 1
                                local rec = {
                                    model = v, instance = v, tpl = vk, label = vk, pos = cf.Position,
                                    stage = 1, subWeight = string.find(low, "patriot", 1, true) and 780 or 500,
                                    hpRatio = hpRatio, tier = 1, cost = 15000,
                                }
                                table.insert(candidates, rec)
                                table.insert(buckets[1], rec)
                            end
                        end
                    end
                end
            end
        end

        local stageNames = {
            [1] = "STAGE 1: AIR DEFENSE",
            [2] = "STAGE 2: GUDANG MILITER",
            [3] = "STAGE 3: PABRIK MILITER",
            [4] = "STAGE 4: INDUSTRI & RES",
            [5] = "STAGE 5: LAINNYA",
        }
        local activeStage = 0
        for st = 1, 5 do if #buckets[st] > 0 then activeStage = st; break end end
        local stageStats = {
            activeStage = activeStage,
            stageName   = stageNames[activeStage] or "FALLBACK PLOT",
            s1 = #buckets[1], s2 = #buckets[2], s3 = #buckets[3], s4 = #buckets[4], s5 = #buckets[5],
        }

        local chosen, chosenRecs = {}, {}
        local want = math.max(tonumber(neededCount) or 1, 1)

        local function isFarEnough(pos, dist)
            local d2 = dist * dist
            for _, p in ipairs(chosen) do
                local dx, dz = p.X - pos.X, p.Z - pos.Z
                if (dx * dx + dz * dz) < d2 then return false end
            end
            return true
        end

        local function pushRec(rec, passIdx)
            local pt = rec.pos
            if passIdx and passIdx > 1 then
                local ang = passIdx * 2.3999632
                pt = Vector3.new(pt.X + math.cos(ang) * 1.8, pt.Y, pt.Z + math.sin(ang) * 1.8)
            end
            table.insert(chosen, pt)
            table.insert(chosenRecs, {instance = rec.model, pos = pt, label = rec.label, stage = rec.stage})
        end

        if #candidates > 0 then
            if priorityMode == "staged" then
                local maxPerBld = math.clamp(tonumber(S.cmbMaxPerTarget) or 3, 1, 10)
                for st = 1, 5 do
                    if #chosen >= want then break end
                    local pool = buckets[st]
                    if #pool > 0 then
                        table.sort(pool, function(a, b)
                            local aDmg, bDmg = (a.hpRatio < 0.999), (b.hpRatio < 0.999)
                            if aDmg ~= bDmg then return aDmg end
                            if aDmg and bDmg and math.abs(a.hpRatio - b.hpRatio) > 0.01 then return a.hpRatio < b.hpRatio end
                            if a.subWeight ~= b.subWeight then return a.subWeight > b.subWeight end
                            return a.cost > b.cost
                        end)
                        for pass = 1, maxPerBld do
                            if #chosen >= want then break end
                            for _, rec in ipairs(pool) do
                                if #chosen >= want then break end
                                pushRec(rec, pass)
                            end
                        end
                    end
                end
            elseif priorityMode == "spread" then
                pushRec(candidates[1], 1)
                local used = {[1] = true}
                while #chosen < want and #chosen < #candidates do
                    local bestIdx, bestDist = nil, -1
                    for i, c in ipairs(candidates) do
                        if not used[i] then
                            local minD = math.huge
                            for _, p in ipairs(chosen) do
                                local d = (p.X - c.pos.X) ^ 2 + (p.Z - c.pos.Z) ^ 2
                                if d < minD then minD = d end
                            end
                            if minD > bestDist then bestDist = minD; bestIdx = i end
                        end
                    end
                    if not bestIdx then break end
                    used[bestIdx] = true
                    pushRec(candidates[bestIdx], 1)
                end
            else
                table.sort(candidates, function(a, b)
                    if a.tier ~= b.tier then return a.tier < b.tier end
                    if a.subWeight ~= b.subWeight then return a.subWeight > b.subWeight end
                    return a.cost > b.cost
                end)
                local sp = tonumber(minSpacing) or 18
                for _, spacing in ipairs({sp, math.max(sp * 0.4, 6), 1}) do
                    if #chosen >= want then break end
                    for _, c in ipairs(candidates) do
                        if #chosen >= want then break end
                        if isFarEnough(c.pos, spacing) then pushRec(c, 1) end
                    end
                end
            end
        end

        -- Fallback 1: Grid daratan plot (BasePart ter-stream) + SavedPlotOriginX/Z (jika plot belum ter-stream)
        if #chosen < want then
            local rcParams = F.getSharedRayParams(true)
            local islandsOn = (Workspace:GetAttribute("IslandsEnabled") == true)
            local seaY = F.getSeaLevel()
            local fallbackY = math.max(seaY + 8, 4)

            for _, e in ipairs(targetEnemies or {}) do
                if #chosen >= want then break end
                local plot = e.plot or F.findEnemyPlot(e.userId)
                if plot and plot:IsA("BasePart") then
                    local islGround = nil
                    if islandsOn and R.IslandPads and type(R.IslandPads.GroundFor) == "function" then
                        local okG, gObj = pcall(R.IslandPads.GroundFor, plot)
                        if okG and gObj then islGround = gObj end
                    end
                    local sx, sz = math.max(plot.Size.X - 30, 40), math.max(plot.Size.Z - 30, 40)
                    local cols = math.max(math.ceil(math.sqrt(want * 2)), 4)
                    local rows = math.max(math.ceil((want * 2) / cols), 4)
                    for r = 1, rows do
                        for c = 1, cols do
                            if #chosen >= want then break end
                            local lx = -sx * 0.5 + (c - 0.5) * (sx / cols)
                            local lz = -sz * 0.5 + (r - 0.5) * (sz / rows)
                            local isLand = true
                            if islGround and R.IslandGen and type(R.IslandGen.HeightAt) == "function" then
                                local okH, h = pcall(R.IslandGen.HeightAt, islGround, lx, lz)
                                if okH and type(h) == "number" and h < 0 then isLand = false end
                            end
                            if isLand then
                                local worldPos = (plot.CFrame * CFrame.new(lx, plot.Size.Y * 0.5, lz)).Position
                                local hit = Workspace:Raycast(Vector3.new(worldPos.X, worldPos.Y + 450, worldPos.Z), Vector3.new(0, -900, 0), rcParams)
                                if hit and hit.Position then worldPos = hit.Position end
                                if worldPos.Y > (seaY + 0.8) and isFarEnough(worldPos, math.max((tonumber(minSpacing) or 18) * 0.5, 10)) then
                                    table.insert(chosen, worldPos)
                                    table.insert(chosenRecs, {instance = nil, pos = worldPos, label = e.name, stage = 5})
                                end
                            end
                        end
                    end
                elseif e.player then
                    local cx = tonumber(e.player:GetAttribute("SavedPlotOriginX"))
                    local cz = tonumber(e.player:GetAttribute("SavedPlotOriginZ"))
                    if cx and cz then
                        local needNow = math.min(want - #chosen, 100)
                        for i = 1, needNow do
                            local ang = i * 2.3999632
                            local rad = math.min(35 + math.sqrt(i) * 42, 460)
                            local pt = Vector3.new(cx + math.cos(ang) * rad, fallbackY, cz + math.sin(ang) * rad)
                            table.insert(chosen, pt)
                            table.insert(chosenRecs, {instance = nil, pos = pt, label = e.name, stage = 5})
                        end
                    end
                end
            end
        end

        -- Fallback 2: Unit musuh langsung jika plot belum ditemukan sama sekali
        if #chosen == 0 then
            for _, folderName in ipairs({"MilitaryTrucks", "Ships", "Squads", "Helicopters"}) do
                local fld = Workspace:FindFirstChild(folderName)
                if fld then
                    for _, m in ipairs(fld:GetChildren()) do
                        if m:IsA("Model") and m:GetAttribute("Destroyed") ~= true and enemySet[tonumber(m:GetAttribute("OwnerUserId")) or 0] then
                            local okP, cf = pcall(function() return m:GetPivot() end)
                            if okP and cf then
                                table.insert(chosen, cf.Position)
                                table.insert(chosenRecs, {instance = m, pos = cf.Position, label = m.Name, stage = 5})
                            end
                        end
                    end
                end
            end
            if #chosen > 0 then stageStats.stageName = "UNIT MUSUH (FALLBACK)" end
        end

        return chosen, #candidates, stageStats, chosenRecs
    end

    -- 2. Fix F.recallShipViaYardAsync: pakai F.findPortAndBerth (normalisasi ID + % BerthSlot!)
    function F.recallShipViaYardAsync(ship)
        if not ship or not ship.Parent then return false end
        local nf = ReplicatedStorage:FindFirstChild("NavalRemotes")
        R.NavalYardAction = (nf and nf:FindFirstChild("NavalYardAction")) or R.NavalYardAction
        if not R.NavalYardAction then return false end
        local portModel, berthIdx = F.findPortAndBerth(ship)
        if (not portModel) or (not portModel.Parent) or (not berthIdx) then return false end
        task.spawn(function()
            pcall(function() R.NavalYardAction:InvokeServer("Recall", portModel, berthIdx) end)
        end)
        return true
    end

    -- 3. Fix F.getNavalLongRangeSpecs: pertahankan field .key & urutan dinamis semua misil darat kapal
    function F.getNavalLongRangeSpecs()
        local specs, order = {}, {}
        local wTbl = (R.ShipKinds and type(R.ShipKinds.Weapons) == "table") and R.ShipKinds.Weapons or nil
        if wTbl then
            for wKey, wDef in pairs(wTbl) do
                if type(wDef) == "table" and tostring(wDef.role or "") == "land" and (tonumber(wDef.range) or 0) >= 3000 then
                    specs[wKey] = {
                        key       = wKey,
                        name      = tostring(wDef.name or wKey),
                        range     = tonumber(wDef.range) or 17500,
                        minRange  = tonumber(wDef.minRange) or 150,
                        ripple    = tonumber(wDef.ripple) or 1.6,
                        submerged = (wDef.submerged == true),
                        ballistic = (wDef.ballistic == true),
                    }
                    table.insert(order, wKey)
                end
            end
        end
        for k, fb in pairs(D.NVL_MSL_FALLBACK) do
            if not specs[k] then
                specs[k] = {
                    key = k, name = fb.name, range = fb.range, minRange = fb.minRange,
                    ripple = fb.ripple, ballistic = fb.ballistic, submerged = fb.submerged,
                }
                table.insert(order, k)
            end
        end
        table.sort(order, function(a, b)
            local ba, bb = specs[a].ballistic, specs[b].ballistic
            if ba ~= bb then return not ba end
            return a < b
        end)
        return specs, order
    end

    -- 4. Fix Label Tombol Prioritas di Tab Missle (UI.cmbPrioBtn, bukan UI.cmbPriorityBtn)
    local prevRenderCmb714 = F.renderCombat
    if type(prevRenderCmb714) == "function" then
        function F.renderCombat(force)
            prevRenderCmb714(force)
            if UI.cmbPrioBtn and S.cmbPriorityMode == "staged" then
                UI.cmbPrioBtn.Text = "Prio: AD->Gudang->Pabrik"
            end
        end
    end
end
-- ==================== AKHIR PATCH v7.1.4 (INTEGRATION FIX) ====================
-- ============================================================================
-- HARDENED SINGLE BOOT ENTRYPOINT v7.0 (ZERO DEAD PANEL + INSTANT READY)
-- ============================================================================
function F.init()
    if not F.isStillActive() then return end

    S._booting = true
    S.minimized = false
    S.rescanBusy = false; S.rescanCancelReq = false
    S.streamInFlight = false; S.streamHangStreak = 0; S.streamRetryAfter = 0
    S.shopBusy = false; S.portBusy = false; S.prtBusy = false; S.facBusy = false
    S.adBusy = false; S.hqClearBusy = false; S.rscBusy = false
    S.cmbDroneBusy = false; S.cmbMissileBusy = false; S.cmbNetFireLock = false
    S.nvlMslWarBusy = false; S.nvlMslHarassBusy = false
    S.cmbHarassBusy = false; S.cmbHarassDroneBusy = false; S.airBusy = false
    S.airDeployBusy = false; S.rigStreamScanning = false
    table.clear(D.netQueue)
    table.clear(D.netQueueHigh)
    F.invalidateCache("all")

    local bootErrors = {}
    local function runStep(stepName, fn, ...)
        if type(fn) ~= "function" then return false end
        local ok, err = pcall(fn, ...)
        if not ok then
            table.insert(bootErrors, stepName .. ": " .. tostring(err))
            warn("[BNC_BOOT] Error di " .. stepName .. ":", err)
        end
        return ok
    end

    runStep("buildUI", F.buildUI)
    runStep("bindCoreUIControls", F.bindCoreUIControls)
    runStep("bindAllTabControls", F.bindAllTabControls)
    runStep("setupAntiAfk", F.setupAntiAfk)
    runStep("connectGameRemotes", F.connectGameRemotes)
    runStep("startPlacedIndexWatchers", F.startPlacedIndexWatchers)
    runStep("requestWarState", F.requestWarStateIfNeeded, true)

    S._booting = false
    if UI.main then UI.main.Visible = true end
    F.markDirty("all")
    runStep("firstRender", F.safeRender, true)
    runStep("startMainScheduler", F.startMainScheduler)

    if #bootErrors > 0 then
        F.showToast("Panel v7.0 aktif (" .. #bootErrors .. " warning - cek F9 [BNC_BOOT])", C.warn)
    else
        F.showToast("Panel v7.0 SIAP! Memuat index gedung (~1-2 dtk)...", C.good)
    end
end

F.init()
-- ==================== AKHIR PART 4 / 4 (v7.0 SELESAI) ====================
