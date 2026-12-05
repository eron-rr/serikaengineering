--[[
    ===========================================================================
    CORPORATE: BUSINESS EMPIRE — SERIKA ENGINEERING (v4.0 PURE QUANT)
    Built from scratch against [UPDATE] Corporate: Business Empire (47 Remotes)
    - Clean Single-File Modular Architecture (Zero-Deadlock · Low-Overhead)
    - 100% No-Debt Quant Engine + 3 Clean 1-Click Presets + Per-Account Config
    - Full Operations, Co-Location, Contracts, R&D ROI, Boardroom, Synergy 5/5,
      Subsidiaries (Group A-Z), Zero-Debt Bank, 7x Quant Stocks, Live Player
      Stock Sweep + Anti-Repeat Server Hop, Megaprojects & Legacy 0->100 Switch
    - Resizable/Draggable Modern Dark UI + Black-Screen AFK Visualizer
    ===========================================================================
]]

if not game:IsLoaded() then
    pcall(function() game.Loaded:Wait() end)
end

-- Cleanup previous instance cleanly on re-execute
local Env = (type(getgenv) == "function" and getgenv()) or _G
if type(Env.__NexusCorpHubCleanup) == "function" then
    pcall(Env.__NexusCorpHubCleanup)
end
Env.__NexusCorpHubLoadedJob = tostring(game.JobId or "")

-- ============================================================================
-- 1. SERVICES & CORE REFERENCES
-- ============================================================================
local Services = {
    Players = game:GetService("Players"),
    ReplicatedStorage = game:GetService("ReplicatedStorage"),
    RunService = game:GetService("RunService"),
    UserInputService = game:GetService("UserInputService"),
    HttpService = game:GetService("HttpService"),
    TeleportService = nil,
    CoreGui = game:GetService("CoreGui"),
    VirtualUser = nil,
}
pcall(function() Services.TeleportService = game:GetService("TeleportService") end)
pcall(function() Services.VirtualUser = game:GetService("VirtualUser") end)

local LocalPlayer = Services.Players.LocalPlayer
while not LocalPlayer do
    task.wait(0.1)
    LocalPlayer = Services.Players.LocalPlayer
end

local RemotesFolder = Services.ReplicatedStorage:WaitForChild("Remotes", 45)
if not RemotesFolder then
    warn("[Serika Engineering] ReplicatedStorage.Remotes tidak ditemukan.")
    return
end

-- ============================================================================
-- 2. GAMEDATA (LIVE SHARED MODULES + 1:1 VERIFIED FALLBACKS FROM UPDATE DUMP)
-- ============================================================================
local FallbackConfig = {
    TICK_SECONDS = 30, TICKS_PER_MONTH = 30, START_CASH = 50000,
    MAX_UNITS = 80, MAX_LEVEL = 5, LEVEL_OUTPUT = 0.25, UPGRADE_COST = 0.5,
    RESALE = 0.7, PROPERTY_SALE_FEE = 0.05, WAGE = 16,
    SPOT_PRICE = 0.5, NPC_STOCK_PRICE = 0.95, SHIPPING = 0.04,
    DEMAND_AT_REF = 0.9, REGION_POOL = 250000, BRAND_CAP = 0.3,
    PRICE_MIN = 0.5, PRICE_MAX = 2.5, PRICE_STEP = 0.05,
    LOAN_RATE = 0.002, LOAN_MAX_RATIO = 0.5, OVERDRAFT_RATE = 0.005,
    CONTRACT_SLOTS = 3, CONTRACT_PENALTY = 0.5, CONTRACT_BONUS = 0.1, CONTRACT_CANCEL_FEE = 0.15,
    TOTAL_SHARES = 1000000000, IPO_MIN_WORTH = 1000000, FLOAT_OPTIONS = { 0.1, 0.25, 0.5 },
    SHARE_FEE = 0.0025, MARKET_EPOCH = 1760000000,
    RESEARCH_MAX = 10, RESEARCH_GROWTH = 2.6, MARKETING_BRAND = 0.01, FINANCE_CREDIT = 0.03,
    SUB_SLOTS_AT = { 500000, 5000000, 50000000, 500000000 },
    SUB_MAX = 6, SUB_MIN_SEED = 100000, SUB_FEE = 25000,
    ACQUISITION_PREMIUM = 1.2, ACQUISITION_CAPITAL = 0.05,
    NAME_MIN = 3, NAME_MAX = 24,
    LOGOS = { "🏢", "🚀", "🌐", "⚡", "🦁", "💎", "🍔", "👟", "📱", "🛋️", "🌿", "🔥" },
    REGION_ORDER = { "NA", "EU", "AS", "SA", "ME" },
    Regions = {
        NA = { name = "North America",        demand = 1.15, material = 1.05, wage = 1.30, tax = 0.21 },
        EU = { name = "Europe",               demand = 1.10, material = 1.05, wage = 1.20, tax = 0.24 },
        AS = { name = "Asia-Pacific",         demand = 1.00, material = 0.85, wage = 0.80, tax = 0.20 },
        SA = { name = "South America",        demand = 0.85, material = 0.95, wage = 0.70, tax = 0.25 },
        ME = { name = "Middle East & Africa", demand = 0.80, material = 1.00, wage = 0.75, tax = 0.15 },
    },
    PRODUCT_ORDER = { "food", "apparel", "electronics", "furniture", "luxury", "auto", "pharma", "energy" },
    Products = {
        food        = { name = "Packaged Food",   ref = 8,     material = 0.35, elasticity = 1.8, market = 1,   unlock = 0 },
        apparel     = { name = "Clothing",        ref = 30,    material = 0.35, elasticity = 2.4, market = 1,   unlock = 0 },
        electronics = { name = "Electronics",     ref = 220,   material = 0.40, elasticity = 2.2, market = 1,   unlock = 0 },
        furniture   = { name = "Furniture",       ref = 340,   material = 0.36, elasticity = 2.6, market = 1,   unlock = 0 },
        luxury      = { name = "Luxury Goods",    ref = 3200,  material = 0.30, elasticity = 2.6, market = 4,   unlock = 500000 },
        auto        = { name = "Automobiles",     ref = 24000, material = 0.34, elasticity = 2.0, market = 16,  unlock = 3000000 },
        pharma      = { name = "Pharmaceuticals", ref = 160,   material = 0.24, elasticity = 1.4, market = 60,  unlock = 25000000 },
        energy      = { name = "Clean Energy",    ref = 1500,  material = 0.30, elasticity = 1.5, market = 250, unlock = 250000000 },
    },
    UnitKinds = {
        factory = { name = "Factory", usesProduct = true, tiers = {
            { name = "Workshop",              cost = 11000,     capacity = 2000,     staff = 5,     upkeep = 50,     unlock = 0 },
            { name = "Factory",               cost = 90000,     capacity = 15000,    staff = 30,    upkeep = 300,    unlock = 100000 },
            { name = "Industrial Plant",      cost = 700000,    capacity = 110000,   staff = 160,   upkeep = 1800,   unlock = 750000 },
            { name = "Megafactory",           cost = 5000000,   capacity = 750000,   staff = 850,   upkeep = 11000,  unlock = 5000000 },
            { name = "Gigafactory",           cost = 40000000,  capacity = 6200000,  staff = 4200,  upkeep = 85000,  unlock = 25000000 },
            { name = "Global Production Hub", cost = 320000000, capacity = 52000000, staff = 21000, upkeep = 650000, unlock = 250000000 },
        }},
        store = { name = "Store", usesProduct = true, tiers = {
            { name = "Corner Shop",          cost = 12000,     capacity = 2000,     staff = 3,     upkeep = 70,      unlock = 0 },
            { name = "Retail Store",         cost = 95000,     capacity = 15000,    staff = 18,    upkeep = 450,     unlock = 100000 },
            { name = "Department Store",     cost = 720000,    capacity = 110000,   staff = 100,   upkeep = 2800,    unlock = 750000 },
            { name = "Retail Chain",         cost = 5200000,   capacity = 750000,   staff = 550,   upkeep = 17000,   unlock = 5000000 },
            { name = "Hypermarket Group",    cost = 42000000,  capacity = 6200000,  staff = 2800,  upkeep = 130000,  unlock = 25000000 },
            { name = "Global Retail Empire", cost = 330000000, capacity = 52000000, staff = 14000, upkeep = 1000000, unlock = 250000000 },
        }},
        media = { name = "Media", usesProduct = false, tiers = {
            { name = "Blog Network",       cost = 8000,      revenue = 230,     brand = 0.02, staff = 2,     upkeep = 30,     unlock = 0 },
            { name = "Radio Station",      cost = 70000,     revenue = 1900,    brand = 0.04, staff = 12,    upkeep = 250,    unlock = 100000 },
            { name = "TV Channel",         cost = 550000,    revenue = 14500,   brand = 0.06, staff = 70,    upkeep = 1700,   unlock = 750000 },
            { name = "Media Empire",       cost = 4000000,   revenue = 100000,  brand = 0.08, staff = 380,   upkeep = 11000,  unlock = 5000000 },
            { name = "Streaming Platform", cost = 32000000,  revenue = 820000,  brand = 0.10, staff = 2000,  upkeep = 90000,  unlock = 25000000 },
            { name = "Media Conglomerate", cost = 260000000, revenue = 6900000, brand = 0.12, staff = 10000, upkeep = 700000, unlock = 250000000 },
        }},
        property = { name = "Real Estate", usesProduct = false, tiers = {
            { name = "Apartment",         cost = 30000,     rent = 260,     staff = 1,    upkeep = 26,     unlock = 0 },
            { name = "Office Building",   cost = 250000,    rent = 2100,    staff = 6,    upkeep = 210,    unlock = 100000 },
            { name = "Shopping Mall",     cost = 2000000,   rent = 16500,   staff = 40,   upkeep = 1650,   unlock = 750000 },
            { name = "Skyscraper",        cost = 15000000,  rent = 120000,  staff = 200,  upkeep = 12000,  unlock = 5000000 },
            { name = "Business District", cost = 120000000, rent = 1000000, staff = 900,  upkeep = 100000, unlock = 25000000 },
            { name = "Smart City",        cost = 950000000, rent = 8200000, staff = 4500, upkeep = 820000, unlock = 250000000 },
        }},
    },
    RESEARCH = {
        automation   = { per = 0.05, base = 250000 },
        lean         = { per = 0.03, base = 300000 },
        innovation   = { per = 0.04, base = 300000 },
        marketing    = { per = 0.06, base = 200000 },
        realestate   = { per = 0.05, base = 400000 },
        construction = { per = 0.07, base = 150000 },
        finance      = { per = 0.06, base = 150000 },
    },
    NPC_STOCKS = {
        { sym = "ATLS", name = "Atlas Motors",    base = 42,  vol = 0.12, yield = 0.00003 },
        { sym = "HLXP", name = "Helix Pharma",    base = 118, vol = 0.10, yield = 0.00004 },
        { sym = "NOVA", name = "Nova Systems",    base = 265, vol = 0.16, yield = 0.00001 },
        { sym = "GRDN", name = "Garden Foods",    base = 31,  vol = 0.07, yield = 0.00006 },
        { sym = "SKYL", name = "Skyline Air",     base = 18,  vol = 0.18, yield = 0 },
        { sym = "TERA", name = "Terra Energy",    base = 74,  vol = 0.11, yield = 0.00008 },
        { sym = "MRDN", name = "Meridian Bank",   base = 56,  vol = 0.08, yield = 0.00007 },
        { sym = "PIXL", name = "Pixel Media",     base = 23,  vol = 0.17, yield = 0.00002 },
        { sym = "ORBT", name = "Orbit Logistics", base = 37,  vol = 0.10, yield = 0.00005 },
        { sym = "LUXE", name = "Luxe Living",     base = 89,  vol = 0.09, yield = 0.00004 },
    },
    ACQUISITIONS = {
        { id = "sunrise",  name = "Sunrise Grocers",    unlock = 500000 },
        { id = "velvet",   name = "Velvet Threads",     unlock = 1500000 },
        { id = "circuit",  name = "Circuit Works",      unlock = 4000000 },
        { id = "hearth",   name = "Hearth & Home",      unlock = 10000000 },
        { id = "apex",     name = "Apex Autoworks",     unlock = 20000000 },
        { id = "vitalis",  name = "Vitalis Biotech",    unlock = 60000000 },
        { id = "lumen",    name = "Lumen Broadcasting", unlock = 80000000 },
        { id = "crescent", name = "Crescent Estates",   unlock = 150000000 },
        { id = "solaris",  name = "Solaris Power",      unlock = 400000000 },
        { id = "titan",    name = "Titan Conglomerate", unlock = 1500000000 },
    },
}

local FallbackBoardroom = {
    DIRECTORS = {
        { id = "g", name = "Victoria Hale",   role = "Growth Director",  initials = "VH" },
        { id = "p", name = "Marcus Chen",     role = "Finance Director", initials = "MC" },
        { id = "b", name = "Amara Okafor",    role = "Brand Director",   initials = "AO" },
        { id = "s", name = "Sofia Lindqvist", role = "Shareholder Rep",  initials = "SL" },
    },
    PERK_AT = 70, PERK_AT_CHAIRMAN = 50, PERK = 0.05,
    RIVAL_WAR_PRICE = 0.95, RIVAL_BUY_BOOST = 0.06, RIVAL_AD_HIT = 50,
    SYNERGY = 0.05, SYNERGY_MAX = 5, SYNERGY_BUY = 0.05, SYNERGY_KEEP = 0.02,
    DEAL_MIN_VALUE = 25000,
}

local FallbackEndgame = {
    MEGA_UNLOCK = 1e12, MEGA_LEVELS = 3, MEGA_GROWTH = 3,
    LEGACY_MIN = 1e12, LEGACY_MAX = 100, LEGACY_INCOME = 0.1,
    PROJECT_ORDER = { "satellite", "mining", "fusion", "arcology", "hyperloop", "elevator", "lunar", "mars" },
}

local FallbackExtras = {
    RACE = { origin = 345600, week = 604800, minBase = 1000000 },
}

local GameData = {
    Config = FallbackConfig,
    Boardroom = FallbackBoardroom,
    Endgame = FallbackEndgame,
    Extras = FallbackExtras,
    Ranks = {
        { worth = 0,    name = "Startup Founder" },
        { worth = 1e5,  name = "Business Owner" },
        { worth = 5e5,  name = "Executive" },
        { worth = 1e6,  name = "Millionaire" },
        { worth = 1e7,  name = "Tycoon" },
        { worth = 1e8,  name = "Mogul" },
        { worth = 1e9,  name = "Billionaire" },
        { worth = 1e10, name = "Magnate" },
        { worth = 1e12, name = "Trillionaire" },
        { worth = 1e14, name = "Global Titan" },
        { worth = 1e15, name = "Interplanetary CEO" },
    },
}

do
    local shared = Services.ReplicatedStorage:WaitForChild("Shared", 5)
    if shared then
        local function loadMod(name)
            local ok, mod = pcall(function()
                local obj = shared:FindFirstChild(name) or shared:WaitForChild(name, 3)
                return (obj and obj:IsA("ModuleScript")) and require(obj) or nil
            end)
            return (ok and type(mod) == "table") and mod or nil
        end
        local c = loadMod("Config")    if c and c.Products then GameData.Config = c end
        local b = loadMod("Boardroom") if b and b.DIRECTORS then GameData.Boardroom = b end
        local e = loadMod("Endgame")   if e and e.MEGA_UNLOCK then GameData.Endgame = e end
        local x = loadMod("Extras")    if x and x.RACE then GameData.Extras = x end
    end
end

-- ============================================================================
-- 3. SETTINGS & RUNTIME STATE
-- ============================================================================
local USER_TAG = tostring(LocalPlayer.UserId or "guest")
local CONFIG_PATH = "NexusCorpHub_" .. USER_TAG .. ".json"
local CUSTOM_PRESETS_PATH = "NexusCorpHub_CustomPresets_" .. USER_TAG .. ".json"
local VISITED_SERVERS_PATH = "NexusCorpHub_VisitedServers_" .. USER_TAG .. ".json"
local AUTOEXEC_PATH = "NexusCorpHub_AutoExec.lua"
local HOP_PENDING_PATH = "NexusCorpHub_HopPending.json"

local Settings = {
    -- Core & Freebies
    LoopDelay = 1.2,
    ReservePct = 0.00,
    AutoCreateCompany = false,
    AutoDailyGoals = true,
    AutoFreeRewards = true,
    BuffStackClubWarp = true,
    AutoAds = false,
    AutoDeclineDuel = true,
    AntiAFK = true,

    -- Operations & Pricing
    AutoBuild = false,
    AutoBuildMode = "Smart",          -- "Smart" | "Custom"
    AutoCoLocate = true,
    AutoReplaceOld = true,
    AutoUpgrade = false,
    AutoPropertyArbitrage = true,
    AutoPricing = false,
    PriceMode = "Auto",               -- "Auto" | 0.95 | 1.00 | 1.15 | 1.25 | 1.40
    SelKind = "factory",
    SelTier = 1,
    SelRegion = "AS",
    SelProd = "food",

    -- Contracts & R&D
    AutoContracts = false,
    SubContractMode = "SafeSurplus",  -- "SafeSurplus" | "CancelOnly" | "Full"
    AutoResearch = false,

    -- Boardroom
    AutoBoardroom = false,
    KeepDirectorMood = true,
    AutoRivalAction = true,

    -- Subsidiaries & Synergy
    AutoBuySubs = false,
    SubBuyMode = "AcquireAndFound",   -- "AcquireAndFound" | "Acquire" | "Found"
    AutoSynergyDeals = false,
    SynergyMaxBudgetPct = 0.50,
    AutoFundSubs = false,
    SubFundMode = "SmartScale",       -- "SmartScale" | "MaxedOverflow" | "Balanced"
    AutoCycleSubs = false,

    -- Bank (100% No Debt) & IPO
    AutoRepayLoan = true,
    AutoIPO = false,
    IPOFloatPct = 0.50,
    IPOTimingMode = "MaxValuation",   -- "Instant" | "MaxValuation" | "ProxyLowVal"

    -- Stock Market (Pure Quant Curve)
    AutoStocks = false,
    StockUseCurve = true,
    StockParkSavings = true,
    StockIdleSweep = true,
    SubAutoStocks = true,
    StockAllocPct = 0.55,
    StockBuyDipPct = 0.92,
    StockMinProfitPct = 0.025,
    AutoBuyProxy = false,
    ProxyWhitelist = "",
    ProxyAllocPct = 0.75,
    AutoSweepAllPlayers = false,
    ProxySkipBiggerThanSelf = true,

    -- Endgame & Prestige
    AutoMegaproject = false,
    AutoSellEmpire = false,
    AutoSellEmpireMode = "Fast1",     -- "Fast1" | "Fast2" | "Fast3" | "Max24"
    LegacyTargetPts = 100,
    AutoSwitchEndgameAtCap = true,
    AutoRaceReset = false,

    -- Performance & Persistence
    UIScaleMode = "Auto",             -- "Auto" | 1.0 | 1.2 | 1.35 | 1.5 | 1.75 | 2.0
    SaveConfig = true,
    AutoExecute = true,
    AutoExecUrl = "",
    UltraFPS = false,
    LowMotion = false,
}

local State = {
    Alive = true,
    Paused = false,
    VisualizerOpen = false,
    Latest = nil,
    LastStateAt = 0,
    SpentLocal = 0,
    SpentLocalCid = "",
    SpentMain = 0,
    MainMaxed = false,
    MainNeedsMegaCash = false,
    MainNextMegaCost = 0,
    MainSnap = nil,
    SavingFor = {},
    DirectorCashFloor = 0,
    DirectorReqCash = 0,
    DirectorNextIn = 99,
    DirectorNoDebt = false,
    DirectorSummary = "--",
    SubTelemetry = {},
    CompanyHoldings = {},
    StockRealizedProfit = 0,
    StockTradesSold = 0,
    StockWins = 0,
    TradeHistory = {},
    SellHistory = {},
    LastChartSampleAt = 0,
    CachedMarket = nil,
    CachedMarketAt = 0,
    CachedDeals = nil,
    CachedDealsAt = 0,
    RemoteCache = {},
    Connections = {},
    Cooldowns = {},
    Logs = {},
    ActivePreset = "Custom",
    CustomPresets = {},
    IsLoadingConfig = false,
    ConfigSavePending = false,
    AutoExecQueued = false,
    RenderingOff = false,
    SubNameIndex = 1,
    -- Projection tracking
    LastProjTick = nil,
    LastProjWorth = nil,
    EmaDelta = nil,
    ProjSamples = 0,
    -- Live activity
    PhaseText = "SIAP — Pilih Preset 1-Klik",
    PhaseColor = Color3.fromRGB(96, 175, 255),
    ActionText = "Menunggu aktivasi otomasi...",
    ProgressText = "Gate $1T: 0.0% · Main: 0/80 · Mega: 0/24",
    -- Callbacks
    OnStateUpdate = nil,
    OnLogUpdate = nil,
    OnPauseSync = nil,
    OnMasterStopSync = nil,
    OnVisRefresh = nil,
    MasterStopRunning = false,
    -- Server Hop & All-Player Sweep state
    JoinedServerAt = os.clock(),
    Hopping = false,
    HopAttempts = 0,
    SweepEmptyConfirms = 0,
    SweepLastCheckAt = 0,
    SweepBoughtThisServer = 0,
    SubNpcDrained = {},
    SweepSummary = "Siap — aktifkan untuk borong semua saham player + auto Server Hop",
}

-- Forward-declared namespaces (clean, < 30 top-level locals)
local Util = {}
local ConfigStore = {}
local Economy = {}
local Engine = {}
local Market = {}
local ServerHop = {}
local Presets = {}
local UI = {}
local Visualizer = {}
local Controls = {}

-- ============================================================================
-- 4. UTILITIES & REMOTE LAYER
-- ============================================================================
function Util.addConn(conn)
    if conn then table.insert(State.Connections, conn) end
    return conn
end

function Util.count(tbl)
    if type(tbl) ~= "table" then return 0 end
    local n = 0
    for _ in pairs(tbl) do n = n + 1 end
    return n
end

function Util.serverNow()
    local ok, t = pcall(function() return workspace:GetServerTimeNow() end)
    if ok and type(t) == "number" and t == t and t > 0 then return t end
    return os.time()
end

function Util.money(n)
    n = tonumber(n) or 0
    if n ~= n or n == math.huge or n == -math.huge then return "$0" end
    local sign = n < 0 and "-" or ""
    local a = math.abs(n)
    if a >= 1e24 then return string.format("%s$%.2fSp", sign, a / 1e24)
    elseif a >= 1e21 then return string.format("%s$%.2fSx", sign, a / 1e21)
    elseif a >= 1e18 then return string.format("%s$%.2fQi", sign, a / 1e18)
    elseif a >= 1e15 then return string.format("%s$%.2fQa", sign, a / 1e15)
    elseif a >= 1e12 then return string.format("%s$%.2fT", sign, a / 1e12)
    elseif a >= 1e9  then return string.format("%s$%.2fB", sign, a / 1e9)
    elseif a >= 1e6  then return string.format("%s$%.2fM", sign, a / 1e6)
    elseif a >= 1e3  then return string.format("%s$%.1fK", sign, a / 1e3)
    else return string.format("%s$%.0f", sign, a) end
end

function Util.sharePrice(n)
    n = tonumber(n) or 0
    if n ~= n or n == math.huge or n == -math.huge or n <= 0 then return "$0.00" end
    if n >= 1000 then return Util.money(n)
    elseif n >= 1 then return string.format("$%.2f", n)
    elseif n >= 0.01 then return string.format("$%.3f", n)
    else return string.format("$%.4f", n) end
end

function Util.durationFromTicks(ticks)
    local sec = math.max(0, (tonumber(ticks) or 0) * (GameData.Config.TICK_SECONDS or 30))
    if sec < 60 then return string.format("%ds", math.floor(sec))
    elseif sec < 3600 then return string.format("%.1fm", sec / 60)
    elseif sec < 86400 then return string.format("%.1fh", sec / 3600)
    else
        local d = sec / 86400
        return d > 99 and ">99d" or string.format("%.1fd", d)
    end
end

function Util.roundStep(val, step)
    step = step or 0.05
    return math.floor((val / step) + 0.5) * step
end

function Util.cid(st)
    return (type(st) == "table" and st.companyId ~= nil) and tostring(st.companyId) or "main"
end

function Util.rankFor(worth)
    worth = tonumber(worth) or 0
    local idx = 1
    for i, r in ipairs(GameData.Ranks) do
        if worth >= r.worth then idx = i end
    end
    return GameData.Ranks[idx], GameData.Ranks[idx + 1]
end

function Util.unitKindDef(kind)
    return (GameData.Config.UnitKinds and GameData.Config.UnitKinds[kind])
        or (FallbackConfig.UnitKinds and FallbackConfig.UnitKinds[kind])
end

function Util.onCooldown(key, sec)
    local now = os.clock()
    local exp = State.Cooldowns[key]
    if exp and now < exp then return true end
    State.Cooldowns[key] = now + (sec or 3)
    return false
end

function Util.setCooldown(key, sec)
    State.Cooldowns[key] = os.clock() + (sec or 8)
end

function Util.cdReady(key)
    local exp = State.Cooldowns[key]
    return (not exp) or (os.clock() >= exp)
end

function Util.getRemote(name)
    local cached = State.RemoteCache[name]
    if cached and cached.Parent then return cached end
    local obj = RemotesFolder:FindFirstChild(name)
    if obj then State.RemoteCache[name] = obj end
    return obj
end

function Util.invoke(name, ...)
    local rf = Util.getRemote(name)
    if not rf or not rf:IsA("RemoteFunction") then
        return false, "Remote tidak ditemukan: " .. tostring(name)
    end
    local args = table.pack(...)
    local ok, r1, r2, r3, r4 = pcall(function()
        return rf:InvokeServer(table.unpack(args, 1, args.n))
    end)
    if not ok then return false, tostring(r1) end
    return r1, r2, r3, r4
end

function Util.log(msg)
    local entry = string.format("[%s] %s", os.date("%H:%M:%S"), tostring(msg))
    table.insert(State.Logs, 1, entry)
    if #State.Logs > 20 then table.remove(State.Logs) end
    if type(State.OnLogUpdate) == "function" then pcall(State.OnLogUpdate) end
end

function Util.setActivity(text)
    if type(text) ~= "string" or text == "" or State.ActionText == text then return end
    State.ActionText = text
    if UI.ActivityAction and UI.ActivityAction.Parent then
        UI.ActivityAction.Text = text
    end
    if State.VisualizerOpen and type(Visualizer.updateActivity) == "function" then
        pcall(Visualizer.updateActivity)
    end
end

function Util.setPaused(paused, reason)
    local target = (paused == true)
    if not target and State.MasterStopRunning then
        Util.log("⏳ Tunggu MASTER STOP selesai jual semua saham dulu...")
        return
    end
    State.Paused = target
    Util.setActivity(target and "⏹ ENGINE PAUSED (Semua otomasi dihentikan)" or "▶ ENGINE AKTIF — Menjalankan otomasi...")
    if type(State.OnPauseSync) == "function" then pcall(State.OnPauseSync) end
    if State.VisualizerOpen and type(Visualizer.syncButtons) == "function" then pcall(Visualizer.syncButtons) end
    Util.log((target and "Engine PAUSED" or "Engine RESUMED") .. (reason and (" · " .. reason) or ""))
end

function Util.freshState()
    local st = State.Latest
    return (type(st) == "table" and st.hasCompany == true) and st or nil
end

function Util.waitState(prevAt, maxWait, expectedCid)
    local waited, cap = 0, maxWait or 0.55
    while State.Alive and waited < cap do
        local cur = State.Latest
        if State.LastStateAt > prevAt and type(cur) == "table" then
            if not expectedCid or tostring(cur.companyId) == expectedCid then return cur end
        end
        task.wait(0.05)
        waited = waited + 0.05
    end
    local cur = State.Latest
    if type(cur) == "table" and (not expectedCid or tostring(cur.companyId) == expectedCid) then
        return cur
    end
    return nil
end

function Util.trackSpend(st, amount, isMainCash)
    amount = tonumber(amount) or 0
    if amount <= 0 then return end
    local cid = Util.cid(st)
    if State.SpentLocalCid ~= cid then
        State.SpentLocalCid = cid
        State.SpentLocal = 0
    end
    if isMainCash then
        State.SpentMain = State.SpentMain + amount
        if type(st) == "table" and st.isSub ~= true then
            State.SpentLocal = State.SpentLocal + amount
        end
    else
        State.SpentLocal = State.SpentLocal + amount
        if type(st) == "table" and st.isSub ~= true then
            State.SpentMain = State.SpentMain + amount
        end
    end
end

function Util.spendableCash(st, useMainCash)
    if type(st) ~= "table" then return 0 end
    local cid = Util.cid(st)
    local raw = tonumber(st.cash) or 0
    local spent = (State.SpentLocalCid == cid) and State.SpentLocal or 0

    if useMainCash and type(st.group) == "table" and type(st.group.mainCash) == "number" then
        raw = st.group.mainCash
        spent = State.SpentMain
    end

    local effective = raw - spent
    if effective <= 0 then return 0 end

    local reserve = raw * math.clamp(tonumber(Settings.ReservePct) or 0, 0, 0.90)
    local cushion = 0
    if not useMainCash and type(st.pnl) == "table" then
        local net = tonumber(st.pnl.net) or 0
        if net < 0 then
            cushion = math.min(math.abs(net) * 2, raw * 0.20)
        elseif Settings.ReservePct > 0.001 then
            local wages = math.abs(tonumber(st.pnl.wages) or 0)
            local mats = math.abs(tonumber(st.pnl.materials) or 0)
            local upkeep = math.abs(tonumber(st.pnl.upkeep) or 0)
            cushion = (wages + mats + upkeep) * 0.25
        end
    end

    -- Anti-Overdraft Interest Shield (protect 3x tick loan interest so cash never dips < $0)
    local intShield = 0
    if not useMainCash and type(Economy.loanMetrics) == "function" then
        local d, _, _, r = Economy.loanMetrics(st)
        if d > 0 then
            intShield = math.min(math.ceil(d * math.max(0.0005, r) * 3), raw * 0.12)
        end
    end

    local dirFloor = (Settings.KeepDirectorMood and (useMainCash or st.isSub ~= true))
        and (tonumber(State.DirectorCashFloor) or 0) or 0

    return math.max(0, effective - math.max(reserve, cushion, intShield, dirFloor))
end

function Util.secondsToNextTick(st)
    local tickSec = tonumber(GameData.Config.TICK_SECONDS) or 30
    local attr = Services.ReplicatedStorage:GetAttribute("NextTick")
    if type(attr) == "number" then
        return math.clamp(attr - Util.serverNow(), 0, tickSec), true
    end
    st = st or State.Latest
    if type(st) == "table" then
        local elapsed = math.max(0, os.clock() - (State.LastStateAt or os.clock()))
        local nextTs = tonumber(st.nextTick) or tonumber(st.nextTickAt)
        if nextTs and nextTs > 1e9 then
            return math.clamp((nextTs - (tonumber(st.now) or os.time())) - elapsed, 0, tickSec), true
        end
        local rem = tonumber(st.tickLeft) or tonumber(st.untilTick)
        if rem and rem >= 0 and rem <= tickSec then
            return math.max(0, rem - elapsed), true
        end
    end
    return 15, false
end

function Util.applyUltraFPS(enabled, silent)
    Settings.UltraFPS = (enabled == true)
    State.RenderingOff = Settings.UltraFPS
    pcall(function() Services.RunService:Set3dRenderingEnabled(not Settings.UltraFPS) end)
    if not silent then
        Util.log(Settings.UltraFPS and "Ultra FPS: 3D Rendering OFF" or "Ultra FPS: 3D Rendering ON")
    end
    if State.VisualizerOpen and type(Visualizer.syncButtons) == "function" then
        pcall(Visualizer.syncButtons)
    end
end

function Util.applyLowMotion(enabled, silent)
    Settings.LowMotion = (enabled == true)
    Util.invoke("SaveSettings", { motion = Settings.LowMotion and "reduced" or "full", ticker = not Settings.LowMotion })
    if not silent then
        Util.log(Settings.LowMotion and "Game Motion: Reduced" or "Game Motion: Full")
    end
end

function Util.resetRunTrackers()
    table.clear(State.SavingFor)
    table.clear(State.SubTelemetry)
    table.clear(State.CompanyHoldings)
    table.clear(State.SubNpcDrained)
    for k in pairs(State.Cooldowns) do
        if type(k) == "string" and k:sub(1, 5) ~= "Free_" then
            State.Cooldowns[k] = nil
        end
    end
    State.DirectorCashFloor = 0
    State.DirectorReqCash = 0
    State.DirectorNextIn = 99
    State.DirectorNoDebt = false
    State.MainMaxed = false
    State.MainNeedsMegaCash = false
    State.MainNextMegaCost = 0
    State.MainSnap = nil
    State.SpentLocal = 0
    State.SpentMain = 0
    State.SubNameIndex = 1
    State.CachedDeals = nil
    State.CachedDealsAt = 0
    State.LastProjTick = nil
    State.LastProjWorth = nil
    State.EmaDelta = nil
    State.ProjSamples = 0
end

-- ============================================================================
-- 5. PER-ACCOUNT CONFIG PERSISTENCE & REDFINGER-PROOF AUTO-EXEC
-- ============================================================================
do
    local function extractHttpUrl(raw)
        if type(raw) ~= "string" or raw == "" then return "" end
        local u = raw:match("https?://[^\"'%s%)%>]+")
        if type(u) == "string" and #u >= 10 then
            return (u:gsub("[,;%s\r\n]+$", ""))
        end
        return ""
    end

    -- Pre-capture loader URL if user provided getgenv().SerikaAutoExecUrl / SerikaLoader / NexusCorpHubLoader
    do
        local bootUrl = extractHttpUrl(Env.SerikaAutoExecUrl)
        if bootUrl == "" then bootUrl = extractHttpUrl(Env.NexusCorpHubUrl) end
        if bootUrl == "" then bootUrl = extractHttpUrl(Env.SerikaLoader) end
        if bootUrl == "" then bootUrl = extractHttpUrl(Env.NexusCorpHubLoader) end
        if bootUrl ~= "" then
            Settings.AutoExecUrl = bootUrl
        end
    end

    local function getQueueTeleport()
        local checks = {
            function() return Env.queue_on_teleport end,
            function() return Env.queueonteleport end,
            function() return Env.queueteleport end,
            function() return Env.queue_teleport end,
            function() return queue_on_teleport end,
            function() return queueonteleport end,
            function() return queueteleport end,
            function() return queue_teleport end,
            function() return type(Env.syn) == "table" and Env.syn.queue_on_teleport or nil end,
            function() return type(syn) == "table" and syn.queue_on_teleport or nil end,
            function() return type(Env.fluxus) == "table" and Env.fluxus.queue_on_teleport or nil end,
            function() return type(fluxus) == "table" and fluxus.queue_on_teleport or nil end,
            function() return type(Env.krnl) == "table" and Env.krnl.queue_on_teleport or nil end,
            function() return type(krnl) == "table" and krnl.queue_on_teleport or nil end,
            function() return type(Env.delta) == "table" and Env.delta.queue_on_teleport or nil end,
            function() return type(Env.codex) == "table" and Env.codex.queue_on_teleport or nil end,
            function() return type(Env.arceus) == "table" and Env.arceus.queue_on_teleport or nil end,
        }
        for _, fn in ipairs(checks) do
            local ok, res = pcall(fn)
            if ok and type(res) == "function" then return res end
        end
        return nil
    end

    function ConfigStore.hasFileAPI()
        return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
    end

    function ConfigStore.extractUrl(raw)
        return extractHttpUrl(raw)
    end

    local cachingNow = false

    local function isValidLuaBody(body)
        if type(body) ~= "string" or #body < 20 then return false end
        if body:match("^%s*<") then return false end
        if type(loadstring) == "function" then
            local okC, fn = pcall(loadstring, body)
            return okC and type(fn) == "function"
        end
        return body:find("Remotes", 1, true) ~= nil
    end

    function ConfigStore.fetchHttpText(url)
        local clean = extractHttpUrl(url)
        if clean == "" then return nil end
        local okG, body = pcall(function() return game:HttpGet(clean) end)
        if okG and isValidLuaBody(body) then
            return body
        end
        local reqFn = (type(Env.request) == "function" and Env.request)
            or (type(request) == "function" and request)
            or (type(Env.http_request) == "function" and Env.http_request)
            or (type(http_request) == "function" and http_request)
            or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
            or (type(fluxus) == "table" and type(fluxus.request) == "function" and fluxus.request)
            or (type(http) == "table" and type(http.request) == "function" and http.request)
        if reqFn then
            local okQ, res = pcall(reqFn, { Url = clean, Method = "GET" })
            if okQ and type(res) == "table" and isValidLuaBody(res.Body) then
                return res.Body
            end
        end
        return nil
    end

    function ConfigStore.resolveAutoExecSource()
        local url = extractHttpUrl(Settings.AutoExecUrl)
        if url == "" then url = extractHttpUrl(Env.SerikaAutoExecUrl) end
        if url == "" then url = extractHttpUrl(Env.NexusCorpHubUrl) end
        if url == "" then url = extractHttpUrl(Env.SerikaLoader) end
        if url == "" then url = extractHttpUrl(Env.NexusCorpHubLoader) end

        local customLoader = ""
        if type(Env.SerikaLoader) == "string" and Env.SerikaLoader ~= "" and extractHttpUrl(Env.SerikaLoader) ~= Env.SerikaLoader then
            customLoader = Env.SerikaLoader
        elseif type(Env.NexusCorpHubLoader) == "string" and Env.NexusCorpHubLoader ~= "" and extractHttpUrl(Env.NexusCorpHubLoader) ~= Env.NexusCorpHubLoader then
            customLoader = Env.NexusCorpHubLoader
        end

        local localFile = ""
        if ConfigStore.hasFileAPI() then
            local candidates = {
                AUTOEXEC_PATH,
                "SerikaEngineering_AutoExec.lua",
                "CorporateEmpireHub.lua",
                "SerikaEngineering.lua",
                "../scripts/CorporateEmpireHub.lua",
                "../scripts/SerikaEngineering.lua",
                "../autoexec/CorporateEmpireHub.lua",
                "../autoexec/SerikaEngineering.lua",
            }
            for _, fp in ipairs(candidates) do
                local okEx, exists = pcall(isfile, fp)
                if okEx and exists then
                    local okR, raw = pcall(readfile, fp)
                    if okR and type(raw) == "string" and #raw >= 20 and not raw:match("^%s*<") then
                        localFile = fp
                        break
                    end
                end
            end
        end

        return { url = url, customLoader = customLoader, localFile = localFile }
    end

    function ConfigStore.updateAutoExecStatusUI()
        local qot = getQueueTeleport()
        local src = ConfigStore.resolveAutoExecSource()
        local colAmber = Color3.fromRGB(245, 178, 52)
        local colGreen = Color3.fromRGB(48, 208, 128)
        local msg, col
        if not qot then
            msg = "⚠️ Executor tidak punya queue_on_teleport (taruh script di folder autoexec Redfinger)"
            col = colAmber
        elseif src.localFile ~= "" or src.url ~= "" or src.customLoader ~= "" then
            local tags = {}
            if src.localFile ~= "" then table.insert(tags, "File:" .. src.localFile) end
            if src.url ~= "" then table.insert(tags, "URL OK") end
            if src.customLoader ~= "" then table.insert(tags, "Loader") end
            msg = string.format("✅ Auto-Exec SV Hop SIAP (%s%s)", table.concat(tags, " + "), State.AutoExecQueued and " · Armed" or "")
            col = colGreen
        else
            msg = "⚠️ Auto-Exec Redfinger BELUM SIAP: Paste Link Raw URL / loadstring di Tab System -> Link Auto-Exec (1x saja)!"
            col = colAmber
        end
        if UI.AutoExecStatus and UI.AutoExecStatus.Parent then
            UI.AutoExecStatus.Text = msg
            UI.AutoExecStatus.TextColor3 = col
        end
        if UI.SysAutoExecStatus and UI.SysAutoExecStatus.Parent then
            UI.SysAutoExecStatus.Text = msg
            UI.SysAutoExecStatus.TextColor3 = col
        end
    end

    function ConfigStore.cacheScriptFromUrl(url, silent)
        if cachingNow then return false end
        local clean = extractHttpUrl(url)
        if clean == "" then
            if not silent then Util.log("⚠️ Link Auto-Exec kosong/tidak valid (harus diawali https://)") end
            return false
        end
        if not ConfigStore.hasFileAPI() then
            if not silent then Util.log("Info: Executor tanpa File API — tetap pakai URL langsung via queue_on_teleport.") end
            ConfigStore.setupAutoExec(silent, true)
            return true
        end
        cachingNow = true
        local okCall, body = pcall(ConfigStore.fetchHttpText, clean)
        if not okCall or not body then
            cachingNow = false
            if not silent then Util.log("⚠️ Gagal cache script dari URL (tetap akan dicoba langsung saat SV Hop).") end
            ConfigStore.setupAutoExec(silent, true)
            return false
        end
        local okW, errW = pcall(writefile, AUTOEXEC_PATH, body)
        cachingNow = false
        if okW then
            if not silent then Util.log("✅ Script ter-cache di " .. AUTOEXEC_PATH .. " — Auto-Exec Redfinger 100% siap offline + URL!") end
            ConfigStore.setupAutoExec(true, true)
            ConfigStore.updateAutoExecStatusUI()
            return true
        end
        if not silent then Util.log("⚠️ Gagal tulis cache: " .. tostring(errW)) end
        return false
    end

    function ConfigStore.setStatus(msg)
        if UI.ConfigStatus and UI.ConfigStatus.Parent then
            UI.ConfigStatus.Text = tostring(msg)
        end
    end

    function ConfigStore.save(mainFrame, silent)
        if not ConfigStore.hasFileAPI() then
            if not silent then
                Util.log("Executor tidak mendukung writefile/readfile")
                ConfigStore.setStatus("Status: File API tidak tersedia")
            end
            return false
        end
        local payload = {
            version = 1,
            userId = USER_TAG,
            activePreset = State.ActivePreset,
            settings = {},
            panelSize = mainFrame and { mainFrame.Size.X.Offset, mainFrame.Size.Y.Offset } or nil,
        }
        for k, v in pairs(Settings) do
            local tv = type(v)
            if tv == "boolean" or tv == "number" or tv == "string" then
                payload.settings[k] = v
            end
        end
        local okEnc, encoded = pcall(Services.HttpService.JSONEncode, Services.HttpService, payload)
        if not okEnc or type(encoded) ~= "string" then return false end
        local okWrite, err = pcall(writefile, CONFIG_PATH, encoded)
        if okWrite then
            ConfigStore.setStatus("Tersimpan (" .. os.date("%H:%M:%S") .. ") · " .. CONFIG_PATH)
            if not silent then Util.log("Config disimpan: " .. CONFIG_PATH) end
            return true
        end
        if not silent then Util.log("Gagal simpan config: " .. tostring(err)) end
        return false
    end

    function ConfigStore.scheduleSave()
        if not Settings.SaveConfig or State.IsLoadingConfig or State.ConfigSavePending then return end
        State.ConfigSavePending = true
        task.delay(0.8, function()
            State.ConfigSavePending = false
            if State.Alive and Settings.SaveConfig then
                ConfigStore.save(UI.Main, true)
            end
        end)
    end

    function ConfigStore.setupAutoExec(silent, forceRequeue)
        if not Settings.AutoExecute and not forceRequeue then
            State.AutoExecQueued = false
            ConfigStore.updateAutoExecStatusUI()
            return false
        end
        local qot = getQueueTeleport()
        if not qot then
            if not silent then Util.log("Info AutoExec: executor tidak menyediakan queue_on_teleport") end
            ConfigStore.updateAutoExecStatusUI()
            return false
        end
        if forceRequeue == true or not State.AutoExecQueued then
            local targetPlaceId = tonumber(game.PlaceId) or 135166577352501
            local src = ConfigStore.resolveAutoExecSource()

            if src.url ~= "" then
                Env.SerikaAutoExecUrl = src.url
                -- Background cache to workspace/NexusCorpHub_AutoExec.lua so future hops on Redfinger load instantly!
                if src.localFile ~= AUTOEXEC_PATH and ConfigStore.hasFileAPI() and Util.cdReady("CacheAutoExec") then
                    Util.setCooldown("CacheAutoExec", 120)
                    task.spawn(function()
                        pcall(ConfigStore.cacheScriptFromUrl, src.url, true)
                    end)
                end
            end

            if src.localFile ~= "" or src.url ~= "" or src.customLoader ~= "" then
                local urlStr = (src.url:gsub("[\r\n]+", ""))
                local fileStr = (src.localFile:gsub("[\r\n]+", ""))
                local customStr = src.customLoader

                -- Ironclad Redfinger-Proof Multi-Fallback Same-Game AutoExec Payload:
                -- 1) Waits for game:IsLoaded + LocalPlayer + 2.5s Android settle
                -- 2) Strictly PlaceId-locked (never runs in other games) & non-empty JobId anti-double-run
                -- 3) Tries local cached file -> AUTOEXEC_PATH -> 3x HTTP URL retry (HttpGet + request) -> custom loader
                local guardedCode = string.format(
                    'task.spawn(function() '
                    .. 'if not game:IsLoaded() then pcall(function() game.Loaded:Wait() end) end; '
                    .. 'if tonumber(game.PlaceId) ~= %d then return end; '
                    .. 'local _P = game:GetService("Players"); local _t0 = os.clock(); '
                    .. 'while not _P.LocalPlayer and (os.clock() - _t0) < 25 do task.wait(0.25) end; '
                    .. 'task.wait(2.5); '
                    .. 'local _e = (type(getgenv) == "function" and getgenv()) or _G; '
                    .. 'local _j = tostring(game.JobId or ""); '
                    .. 'if _j ~= "" and _e.__NexusCorpHubLoadedJob == _j then return end; '
                    .. 'local _u = %q; local _f = %q; local _c = %q; '
                    .. 'if _u ~= "" then _e.SerikaAutoExecUrl = _u end; '
                    .. 'if _c ~= "" then _e.SerikaLoader = _c end; '
                    .. 'local function _tryFile(p) '
                    .. 'if p ~= "" and type(isfile) == "function" and type(readfile) == "function" then '
                    .. 'local okE, ex = pcall(isfile, p); '
                    .. 'if okE and ex then '
                    .. 'local okR, raw = pcall(readfile, p); '
                    .. 'if okR and type(raw) == "string" and #raw >= 20 and not raw:match("^%%s*<") then '
                    .. 'local fn = loadstring(raw); if type(fn) == "function" then local okX = pcall(fn); if okX then return true end end '
                    .. 'end end end; return false end; '
                    .. 'local function _tryUrl(u) '
                    .. 'if u == "" then return false end; '
                    .. 'for _a = 1, 3 do '
                    .. 'local okG, body = pcall(function() return game:HttpGet(u) end); '
                    .. 'if not okG or type(body) ~= "string" or #body < 20 or body:match("^%%s*<") then '
                    .. 'local req = (type(request) == "function" and request) or (type(http_request) == "function" and http_request) or (type(syn) == "table" and type(syn.request) == "function" and syn.request) or (type(fluxus) == "table" and type(fluxus.request) == "function" and fluxus.request) or (type(http) == "table" and type(http.request) == "function" and http.request); '
                    .. 'if req then local okQ, res = pcall(req, { Url = u, Method = "GET" }); if okQ and type(res) == "table" and type(res.Body) == "string" then body = res.Body; okG = true end end '
                    .. 'end; '
                    .. 'if okG and type(body) == "string" and #body >= 20 and not body:match("^%%s*<") then '
                    .. 'local fn = loadstring(body); if type(fn) == "function" then '
                    .. 'if type(writefile) == "function" then pcall(writefile, %q, body) end; '
                    .. 'local okX = pcall(fn); if okX then return true end end '
                    .. 'end; task.wait(2.5) end; return false end; '
                    .. 'if _tryFile(_f) then return end; '
                    .. 'if _f ~= %q and _tryFile(%q) then return end; '
                    .. 'if _tryUrl(_u) then return end; '
                    .. 'if _c ~= "" then local fn = loadstring(_c); if type(fn) == "function" then pcall(fn) end end '
                    .. 'end)',
                    targetPlaceId, urlStr, fileStr, customStr, AUTOEXEC_PATH, AUTOEXEC_PATH, AUTOEXEC_PATH
                )
                local okQ = pcall(qot, guardedCode)
                if okQ then
                    State.AutoExecQueued = true
                    local srcTag = (src.localFile ~= "" and src.localFile or "")
                        .. (src.localFile ~= "" and src.url ~= "" and " + " or "")
                        .. (src.url ~= "" and "URL" or "")
                        .. (src.localFile == "" and src.url == "" and "Loader" or "")
                    if not silent then Util.log("✅ Auto-Execute Redfinger/PC (PlaceId " .. tostring(targetPlaceId) .. ") aktif via " .. srcTag) end
                    ConfigStore.updateAutoExecStatusUI()
                    return true
                end
            elseif not silent then
                Util.log("⚠️ Auto-Execute belum punya sumber! Paste Link Raw URL loadstring di Tab System -> Link Auto-Exec (1x saja) agar otomatis jalan setelah SV Hop di Redfinger!")
            end
        end
        ConfigStore.updateAutoExecStatusUI()
        return State.AutoExecQueued == true
    end

    function ConfigStore.load(mainFrame, force)
        if not ConfigStore.hasFileAPI() then
            ConfigStore.setStatus("Status: Ready (File API tidak tersedia)")
            return false
        end
        local okEx, exists = pcall(isfile, CONFIG_PATH)
        if not okEx or not exists then
            ConfigStore.setStatus("Status: Belum ada config (" .. USER_TAG .. ")")
            return false
        end
        local okRead, raw = pcall(readfile, CONFIG_PATH)
        if not okRead or type(raw) ~= "string" or raw == "" then return false end
        local okDec, data = pcall(Services.HttpService.JSONDecode, Services.HttpService, raw)
        if not okDec or type(data) ~= "table" or type(data.settings) ~= "table" then return false end

        if not force and data.settings.AutoExecute == false then
            Settings.AutoExecute = false
            if Controls.AutoExecute then Controls.AutoExecute.set(false, false) end
            ConfigStore.setStatus("Config ditemukan (Auto-Load OFF)")
            return false
        end

        local keepBootUrl = extractHttpUrl(Settings.AutoExecUrl)
        State.IsLoadingConfig = true
        if type(data.activePreset) == "string" and data.activePreset ~= "" then
            State.ActivePreset = data.activePreset
        end
        for k, v in pairs(data.settings) do
            if Settings[k] ~= nil then
                -- Never wipe a valid loader-provided AutoExecUrl with an empty string from an older config!
                if k == "AutoExecUrl" and extractHttpUrl(v) == "" and keepBootUrl ~= "" then
                    v = keepBootUrl
                end
                local ctrl = Controls[k]
                if ctrl and type(ctrl.set) == "function" then ctrl.set(v, false) else Settings[k] = v end
            end
        end
        if keepBootUrl ~= "" and extractHttpUrl(Settings.AutoExecUrl) == "" then
            if Controls.AutoExecUrl then Controls.AutoExecUrl.set(keepBootUrl, false) else Settings.AutoExecUrl = keepBootUrl end
        end
        if mainFrame and type(data.panelSize) == "table" then
            local w, h = tonumber(data.panelSize[1]), tonumber(data.panelSize[2])
            if w and h then
                mainFrame.Size = UDim2.fromOffset(math.clamp(w, 420, 880), math.clamp(h, 380, 740))
            end
        end
        State.IsLoadingConfig = false

        Util.applyUltraFPS(Settings.UltraFPS, true)
        if Settings.LowMotion then task.spawn(Util.applyLowMotion, true, true) end
        if Settings.AutoExecute then ConfigStore.setupAutoExec(true, false) end
        ConfigStore.updateAutoExecStatusUI()
        if type(UI.syncPresetDropdown) == "function" then pcall(UI.syncPresetDropdown, State.ActivePreset) end
        if type(UI.applyScale) == "function" then pcall(UI.applyScale) end
        ConfigStore.setStatus(force and ("Dimuat (" .. os.date("%H:%M:%S") .. ")") or ("Auto-load OK · " .. CONFIG_PATH))
        Util.log(force and "Config dimuat!" or "Auto-load config sukses (" .. State.ActivePreset .. ")")
        return true
    end

    function ConfigStore.saveCustomPresets()
        if not ConfigStore.hasFileAPI() then return false end
        local list = {}
        for _, p in ipairs(State.CustomPresets) do
            if type(p) == "table" and type(p.name) == "string" and type(p.values) == "table" then
                local cleanVals = {}
                for k, v in pairs(p.values) do
                    local tv = type(v)
                    if Settings[k] ~= nil and (tv == "boolean" or tv == "number" or tv == "string") then
                        cleanVals[k] = v
                    end
                end
                table.insert(list, {
                    name = p.name,
                    short = tostring(p.short or "Preset custom buatan user"),
                    desc = tostring(p.desc or "Preset custom hasil tanya-jawab"),
                    openVis = (p.openVis == true),
                    isCustom = true,
                    values = cleanVals,
                })
            end
        end
        local okEnc, encoded = pcall(Services.HttpService.JSONEncode, Services.HttpService, list)
        if not okEnc or type(encoded) ~= "string" then return false end
        local okW = pcall(writefile, CUSTOM_PRESETS_PATH, encoded)
        return okW == true
    end

    function ConfigStore.loadCustomPresets()
        table.clear(State.CustomPresets)
        if not ConfigStore.hasFileAPI() then return false end
        local okHas, exists = pcall(isfile, CUSTOM_PRESETS_PATH)
        if not okHas or not exists then return false end
        local okRead, raw = pcall(readfile, CUSTOM_PRESETS_PATH)
        if not okRead or type(raw) ~= "string" or raw == "" then return false end
        local okDec, decoded = pcall(Services.HttpService.JSONDecode, Services.HttpService, raw)
        if not okDec or type(decoded) ~= "table" then return false end
        for _, p in ipairs(decoded) do
            if type(p) == "table" and type(p.name) == "string" and p.name ~= "" and type(p.values) == "table" then
                local cleanVals = {}
                for k, v in pairs(p.values) do
                    if Settings[k] ~= nil then cleanVals[k] = v end
                end
                table.insert(State.CustomPresets, {
                    name = p.name,
                    short = tostring(p.short or "Preset custom buatan user"),
                    desc = tostring(p.desc or "Preset custom hasil tanya-jawab"),
                    openVis = (p.openVis == true),
                    isCustom = true,
                    values = cleanVals,
                })
            end
        end
        if type(UI.rebuildPresetDropdown) == "function" then pcall(UI.rebuildPresetDropdown) end
        return #State.CustomPresets > 0
    end
end

-- ============================================================================
-- 6. ECONOMY ANALYZER & SNAPSHOT ENGINE
-- ============================================================================
Economy.ProductOrder = { "pharma", "energy", "auto", "luxury", "food", "electronics", "furniture", "apparel" }
Economy.RegionOrder = { "NA", "EU", "AS", "SA", "ME" }

function Economy.researchEntry(st, resId)
    if type(st) ~= "table" or type(st.research) ~= "table" then return nil end
    if type(st.research[resId]) == "table" then return st.research[resId] end
    for _, v in pairs(st.research) do
        if type(v) == "table" and v.id == resId then return v end
    end
    return nil
end

function Economy.researchLevel(st, resId)
    local e = Economy.researchEntry(st, resId)
    return (e and math.max(0, math.floor(tonumber(e.level) or 0))) or 0
end

function Economy.boost(st, key, fallback)
    if type(st) == "table" and type(st.boosts) == "table" then
        local v = tonumber(st.boosts[key])
        if v and v == v and v > 0 then return v end
    end
    return fallback or 1.0
end

function Economy.unlockWorth(st)
    return math.max(tonumber(st.unlockWorth) or 0, tonumber(st.groupWorth) or 0, tonumber(st.netWorth) or 0)
end

function Economy.isListed(st)
    if type(st) ~= "table" then return false end
    local cid = Util.cid(st)
    if st.listed ~= nil and tostring(st.listed) == cid then return true end
    if type(st.deals) == "table" and type(st.deals.listed) == "table" then
        return st.deals.listed.id ~= nil and tostring(st.deals.listed.id) == cid
    end
    return false
end

function Economy.isBuilding(u)
    return type(u) ~= "table" or (tonumber(u.build) or tonumber(u.buildLeft) or tonumber(u.building) or 0) > 0
end

function Economy.highestTier(kind, worth)
    local kd = Util.unitKindDef(kind)
    if not kd or type(kd.tiers) ~= "table" then return 1, nil end
    local bestIdx, bestDef = 1, kd.tiers[1]
    for i, t in ipairs(kd.tiers) do
        if (tonumber(t.unlock) or 0) <= worth then
            bestIdx, bestDef = i, t
        end
    end
    return bestIdx, bestDef
end

function Economy.debtAmount(st)
    if type(st) ~= "table" then return 0 end
    local d = (type(st.loan) == "table" and tonumber(st.loan.debt))
        or tonumber(st.debt)
        or (type(st.loan) == "table" and (tonumber(st.loan.balance) or tonumber(st.loan.amount)))
        or 0
    return math.max(0, d)
end

function Economy.loanMetrics(st)
    if type(st) ~= "table" then return 0, 0, 0, GameData.Config.LOAN_RATE or 0.002 end
    local debt = Economy.debtAmount(st)
    local lt = type(st.loan) == "table" and st.loan or nil
    local finLvl = Economy.researchLevel(st, "finance")
    local rate = (lt and tonumber(lt.rate)) or ((GameData.Config.LOAN_RATE or 0.002) * math.max(0.2, 1 - finLvl * 0.06))
    local lim = lt and (tonumber(lt.limit) or tonumber(lt.max) or tonumber(lt.maxLoan)) or nil
    local avl = lt and (tonumber(lt.available) or tonumber(lt.canBorrow) or tonumber(lt.remaining)) or nil
    if lim and lim > 0 then
        return debt, lim, avl and math.max(0, avl) or math.max(0, lim - debt), rate
    elseif avl and avl >= 0 then
        return debt, debt + avl, avl, rate
    end
    local ratio = (lt and tonumber(lt.limitRatio)) or ((GameData.Config.LOAN_MAX_RATIO or 0.5) + finLvl * (GameData.Config.FINANCE_CREDIT or 0.03))
    local estLim = math.floor(math.max(0, tonumber(st.netWorth) or 0) * ratio)
    return debt, estLim, math.max(0, estLim - debt), rate
end

function Economy.pnlPenalty(st)
    if type(st) ~= "table" or type(st.pnl) ~= "table" then return 0 end
    local p = st.pnl
    return math.abs(tonumber(p.penalties) or 0) + math.abs(tonumber(p.penalty) or 0)
        + math.abs(tonumber(p.contractPenalty) or 0) + math.abs(tonumber(p.fines) or 0)
end

function Economy.unitCapDollar(u, includeBuilding)
    if type(u) ~= "table" then return 0 end
    if not includeBuilding and Economy.isBuilding(u) then return 0 end
    local kd = Util.unitKindDef(u.kind)
    local td = kd and kd.tiers and kd.tiers[tonumber(u.tier) or 1]
    local base = (td and tonumber(td.capacity)) or 0
    local est = base * (1 + (math.max(1, tonumber(u.level) or 1) - 1) * (GameData.Config.LEVEL_OUTPUT or 0.25))
    local live = tonumber(u.capacity) or tonumber(u.maxOutput)
    if live and live > 0 and u.product then
        local ref = (GameData.Config.Products[u.product] and tonumber(GameData.Config.Products[u.product].ref)) or 1
        local liveDol = live * ref
        if est <= 0 or (liveDol >= est * 0.5 and liveDol <= est * 3.0) then return liveDol end
    end
    return est
end

function Economy.worldPoolCap(product)
    local prods = GameData.Config.Products or FallbackConfig.Products
    local regs = GameData.Config.Regions or FallbackConfig.Regions
    local basePool = tonumber(GameData.Config.REGION_POOL) or 250000
    local mkt = (product and prods[product] and tonumber(prods[product].market)) or 1
    local dSum = 0
    for _, reg in ipairs(Economy.RegionOrder) do
        dSum = dSum + ((regs[reg] and tonumber(regs[reg].demand)) or 1.0)
    end
    return basePool * mkt * dSum * 1.45
end

function Economy.bestStorePriceAndFill(st, snap, product, reg)
    local prods = GameData.Config.Products or FallbackConfig.Products
    local pMin = tonumber(GameData.Config.PRICE_MIN) or 0.50
    local pMax = tonumber(GameData.Config.PRICE_MAX) or 2.50
    local pStep = tonumber(GameData.Config.PRICE_STEP) or 0.05
    local spot = tonumber(GameData.Config.SPOT_PRICE) or 0.50
    local ship = tonumber(GameData.Config.SHIPPING) or 0.04
    local npcCost = tonumber(GameData.Config.NPC_STOCK_PRICE) or 0.95
    local e = math.max(0.5, (product and prods[product] and tonumber(prods[product].elasticity)) or 2.0)

    local facRegs = snap and snap.facRegByProd and product and snap.facRegByProd[product] or nil
    local hasLocal = facRegs and (facRegs[reg] or 0) > 0
    local unitStockCost = hasLocal and spot or (spot + ship)

    local availFac = math.max(0, ((snap and snap.facCapAct and snap.facCapAct[product]) or 0) - ((snap and snap.contractReq and snap.contractReq[product]) or 0))
    local actStore = (snap and snap.storeCapAct and snap.storeCapAct[product]) or 0
    local supRatio = (actStore > 0) and (availFac / actStore) or ((facRegs and next(facRegs) ~= nil) and 1.0 or 0)

    local rawDem = Economy.regionDemandRaw(st, snap, product, reg, 0)
    local monoNpcP = (e > 1.05) and ((e / (e - 1)) * npcCost) or pMax

    -- Exact Zero-Leak Monopoly Pricing:
    -- 1) If factories supply >= 95% of stores: 41-step exact grid search using true store stock cost (0.50 / 0.54)
    -- 2) If stores exceed factory capacity (supRatio < 0.95): push price to ownP so 0% leaks to expensive 0.95 NPC stock!
    -- 3) If no factory at all (supRatio <= 0.05): price at optimal NPC monopoly margin
    if supRatio >= 0.95 then
        local bestP, bestFill, bestProf = 1.00, math.min(1.0, rawDem), -math.huge
        local steps = math.floor(((pMax - pMin) / pStep) + 0.5)
        for idx = 0, steps do
            local candP = math.floor((pMin + idx * pStep) * 100 + 0.5) / 100
            local fill = math.min(1.0, rawDem * (candP ^ (-e)))
            local prof = fill * (candP - unitStockCost)
            if prof > bestProf + 1e-6 then
                bestProf, bestP, bestFill = prof, candP, fill
            end
        end
        bestP = math.clamp(math.max(bestP, 1.00), pMin, pMax)
        return bestP, math.min(1.0, rawDem * (bestP ^ (-e))), bestProf
    elseif supRatio > 0.05 then
        local monoOwnP = (e > 1.05) and ((e / (e - 1)) * unitStockCost) or pMax
        local ownP = (math.max(0.15, rawDem / supRatio)) ^ (1 / math.max(1.05, e))
        local targetP = math.clamp(math.min(math.max(ownP, monoOwnP), monoNpcP), 1.00, pMax)
        targetP = math.floor(Util.roundStep(targetP, pStep) * 100 + 0.5) / 100
        local fill = math.min(1.0, rawDem * (targetP ^ (-e)))
        return targetP, fill, fill * (targetP - unitStockCost)
    else
        local targetP = math.clamp(monoNpcP, 1.10, pMax)
        targetP = math.floor(Util.roundStep(targetP, pStep) * 100 + 0.5) / 100
        local fill = math.min(1.0, rawDem * (targetP ^ (-e)))
        return targetP, fill, fill * (targetP - npcCost)
    end
end

function Economy.optimalStoreRatio(product, st, snap)
    if type(Settings.PriceMode) == "number" then return 1.0 end
    if type(st) == "table" and type(snap) == "table" and product then
        local stRegs = snap.storeCapByProdReg and snap.storeCapByProdReg[product]
        local fillSum, capSum = 0, 0
        if type(stRegs) == "table" then
            for reg, cap in pairs(stRegs) do
                if cap > 0 then
                    local _, fill = Economy.bestStorePriceAndFill(st, snap, product, reg)
                    fillSum = fillSum + (fill * cap)
                    capSum = capSum + cap
                end
            end
        end
        local avgFill
        if capSum > 0 then
            avgFill = fillSum / capSum
        else
            local _, f = Economy.bestStorePriceAndFill(st, snap, product, "NA")
            avgFill = f
        end
        return math.clamp(1 / math.max(0.42, avgFill), 1.0, 2.2)
    end
    local prods = GameData.Config.Products or FallbackConfig.Products
    local e = (product and prods[product] and tonumber(prods[product].elasticity)) or 2.0
    return (e <= 1.6) and 1.6 or 1.0
end

function Economy.isProductViable(product, worth)
    local _, highStore = Economy.highestTier("store", worth)
    local cap = (highStore and tonumber(highStore.capacity)) or 2000
    return Economy.worldPoolCap(product) >= (cap * 0.75)
end

function Economy.bestProduct(worth, snap)
    local prods = GameData.Config.Products or FallbackConfig.Products
    for _, pId in ipairs(Economy.ProductOrder) do
        local def = prods[pId]
        if def and (tonumber(def.unlock) or 0) <= worth and Economy.isProductViable(pId, worth) then
            if not snap or (snap.storeCapTotal[pId] or 0) < (Economy.worldPoolCap(pId) * 0.92) then
                return pId
            end
        end
    end
    for _, pId in ipairs(Economy.ProductOrder) do
        local def = prods[pId]
        if def and (tonumber(def.unlock) or 0) <= worth then return pId end
    end
    return "food"
end

function Economy.regionDemandRaw(st, snap, product, reg, addCap)
    local prods = GameData.Config.Products or FallbackConfig.Products
    local regs = GameData.Config.Regions or FallbackConfig.Regions
    local rDem = (regs[reg] and tonumber(regs[reg].demand)) or 1.0
    local pMkt = (product and prods[product] and tonumber(prods[product].market)) or 1
    local pool = (tonumber(GameData.Config.REGION_POOL) or 250000) * rDem * pMkt
    local used = (snap and snap.storeCapByProdReg[product] and snap.storeCapByProdReg[product][reg]) or 0
    local crowd = 1 / (1 + ((used + (tonumber(addCap) or 0)) / math.max(1, pool)))
    local brand = (type(st) == "table" and type(st.brand) == "table" and tonumber(st.brand[reg])) or 0
    local dBoost = Economy.boost(st, "demand", 1 + Economy.researchLevel(st, "innovation") * 0.04)
    local rawDem = (tonumber(GameData.Config.DEMAND_AT_REF) or 0.9) * rDem * (1 + brand) * crowd * dBoost
    return rawDem, crowd
end

function Economy.regionFill(st, snap, product, reg, addCap)
    local rawDem, crowd = Economy.regionDemandRaw(st, snap, product, reg, addCap)
    return math.min(1.0, rawDem), crowd
end

function Economy.bestFactoryRegion(st, snap, product, tier)
    if not Settings.AutoCoLocate or not product then return "AS" end
    local prods = GameData.Config.Products or FallbackConfig.Products
    local regs = GameData.Config.Regions or FallbackConfig.Regions
    local matBase = (prods[product] and tonumber(prods[product].material)) or 0.35
    local matMult = (snap and snap.matMult) or Economy.boost(st, "materials", math.max(0.5, 1 - Economy.researchLevel(st, "lean") * 0.03))
    local ship = tonumber(GameData.Config.SHIPPING) or 0.04
    local wageMult = math.max(0.1, 1 - Economy.researchLevel(st, "automation") * 0.05)

    local kd = Util.unitKindDef("factory")
    local td = kd and kd.tiers and kd.tiers[tonumber(tier) or 1]
    local cap = math.max(1, (td and tonumber(td.capacity)) or 2000)
    local staff = (td and tonumber(td.staff)) or 5
    local wagePerDol = (staff * (tonumber(GameData.Config.WAGE) or 16) * wageMult) / cap

    local stByReg = (snap and snap.storeCapByProdReg[product]) or {}
    local fByReg = (snap and snap.facRegByProd[product]) or {}
    local ratio = Economy.optimalStoreRatio(product, st, snap)

    local bestReg, bestCost = "AS", math.huge
    for _, reg in ipairs(Economy.RegionOrder) do
        local rDef = regs[reg]
        if rDef then
            local matC = matBase * (tonumber(rDef.material) or 1.0) * matMult
            local wagC = wagePerDol * (tonumber(rDef.wage) or 1.0)
            local localNeed = (stByReg[reg] or 0) / math.max(1, ratio)
            local localHave = fByReg[reg] or 0
            local effShip = (localNeed > (localHave + 500)) and 0 or ship
            local total = matC + wagC + effShip
            if total < bestCost then bestCost, bestReg = total, reg end
        end
    end
    return bestReg
end

function Economy.bestStoreRegion(st, snap, product, addCap)
    local regs = GameData.Config.Regions or FallbackConfig.Regions
    local spot = tonumber(GameData.Config.SPOT_PRICE) or 0.50
    local ship = tonumber(GameData.Config.SHIPPING) or 0.04
    local npcP = tonumber(GameData.Config.NPC_STOCK_PRICE) or 0.95
    local facRegs = (snap and product and snap.facRegByProd[product]) or nil
    local hasFac = (facRegs ~= nil and next(facRegs) ~= nil)

    local estAdd = tonumber(addCap)
    if not estAdd or estAdd <= 0 then
        local _, stDef = Economy.highestTier("store", Economy.unlockWorth(st))
        estAdd = (stDef and tonumber(stDef.capacity)) or 2000
    end

    local bestReg, bestScore = "NA", -math.huge
    for _, reg in ipairs(Economy.RegionOrder) do
        local rWage = (regs[reg] and tonumber(regs[reg].wage)) or 1.0
        local fill = Economy.regionFill(st, snap, product, reg, estAdd)
        local stockCost = (facRegs and (facRegs[reg] or 0) > 0) and spot or (hasFac and (spot + ship) or npcP)
        local score = (fill * math.max(0.05, 1 - stockCost)) - (rWage * 0.008)
        if score > bestScore then bestScore, bestReg = score, reg end
    end
    return bestReg
end

function Economy.bestPropertyRegion(st)
    if not Settings.AutoPropertyArbitrage or type(st) ~= "table" or type(st.propertyIndex) ~= "table" then
        return "NA", 1.0
    end
    local regs = GameData.Config.Regions or FallbackConfig.Regions
    local bestReg, bestScore, bestIdx = "NA", -math.huge, 1.0
    for _, reg in ipairs(Economy.RegionOrder) do
        local idx = tonumber(st.propertyIndex[reg]) or 1.0
        local rDem = (regs[reg] and tonumber(regs[reg].demand)) or 1.0
        local score = (rDem / math.max(0.5, idx)) + ((1.0 - idx) * 1.2)
        if score > bestScore then bestScore, bestReg, bestIdx = score, reg, idx end
    end
    return bestReg, bestIdx
end

function Economy.bestMediaRegion(st, snap)
    local mktLvl = Economy.researchLevel(st, "marketing")
    local cap = (GameData.Config.BRAND_CAP or 0.3) + (mktLvl * (GameData.Config.MARKETING_BRAND or 0.01))
    local brand = type(st.brand) == "table" and st.brand or {}
    local bestReg, bestCap = nil, 0
    for _, reg in ipairs(Economy.RegionOrder) do
        local stCnt = snap.storeCountByReg[reg] or 0
        local stCap = snap.storeCapByReg[reg] or 0
        if stCnt >= 2 and stCap > bestCap then
            local cur = tonumber(brand[reg]) or 0
            if cur < (cap - 0.015) and (snap.mediaCountByReg[reg] or 0) < math.max(1, math.floor(stCnt / 2)) then
                bestCap, bestReg = stCap, reg
            end
        end
    end
    return bestReg
end

function Economy.contractMetrics(c, prodDef)
    if type(c) ~= "table" then return 0, 0, 0, false end
    local ref = math.max(0.01, (prodDef and tonumber(prodDef.ref)) or 1)
    local ticks = tonumber(c.left) or tonumber(c.ticksLeft) or tonumber(c.ticks) or 30
    local shortfall = (tonumber(c.missed) or tonumber(c.shortfall) or 0) > 0
        or (tonumber(c.penalty) or tonumber(c.penalties) or 0) > 0
        or c.failed == true
    local qty = tonumber(c.qty) or tonumber(c.perTick) or tonumber(c.amount) or 0
    local price = tonumber(c.price) or tonumber(c.priceMult) or 0
    local priceMult = (c.priceMult ~= nil) and (tonumber(c.priceMult) or 0.7)
        or ((price > 0 and price <= 2.6 and ref > 4) and price or (price / ref))
    local reqVal = tonumber(c.perTickValue) or (qty * ref)
    return reqVal, priceMult, ticks, shortfall
end

function Economy.snapshot(st)
    local prods = GameData.Config.Products or FallbackConfig.Products
    local regs = GameData.Config.Regions or FallbackConfig.Regions
    local matMult = Economy.boost(st, "materials", math.max(0.5, 1 - Economy.researchLevel(st, "lean") * 0.03))
    local maxLvl = GameData.Config.MAX_LEVEL or 5
    local worth = Economy.unlockWorth(st)
    local highFacT = Economy.highestTier("factory", worth)

    local snap = {
        facCapAct = {}, facCapTotal = {}, facRegByProd = {},
        storeCapAct = {}, storeCapTotal = {}, storeCapByProdReg = {},
        storeCountByReg = {}, storeCapByReg = {}, mediaCountByReg = {},
        npcLeakByProd = {}, facMatSum = {}, facMatW = {},
        contractReq = {}, activeByProd = {}, activeContracts = 0,
        matMult = matMult, totalUnits = 0, maxUnits = tonumber(st.maxUnits) or (GameData.Config.MAX_UNITS or 80),
        building = 0, totalProps = 0, maxOwnedTier = 0, minOwnedTier = 6,
        minWaveLvl = maxLvl, upgradable = 0, highFacT = highFacT,
        isFullyMaxed = false, pnlPenalty = Economy.pnlPenalty(st), debt = Economy.debtAmount(st),
    }

    local topActCnt, minActLvl, minTopLvl = 0, maxLvl, maxLvl
    if type(st.units) == "table" then
        for _, u in pairs(st.units) do
            if type(u) == "table" then
                local ut = tonumber(u.tier) or 1
                if ut > snap.maxOwnedTier then snap.maxOwnedTier = ut end
            end
        end
        for _, u in pairs(st.units) do
            if type(u) == "table" then
                snap.totalUnits = snap.totalUnits + 1
                local ut, ul = tonumber(u.tier) or 1, tonumber(u.level) or 1
                local bld = Economy.isBuilding(u)
                if bld then
                    snap.building = snap.building + 1
                else
                    if ul < minActLvl then minActLvl = ul end
                    if ut >= snap.maxOwnedTier then
                        topActCnt = topActCnt + 1
                        if ul < minTopLvl then minTopLvl = ul end
                    end
                end
                if ut < snap.minOwnedTier then snap.minOwnedTier = ut end
                if ul < maxLvl then snap.upgradable = snap.upgradable + 1 end

                local capTot = Economy.unitCapDollar(u, true)
                local capAct = bld and 0 or capTot
                local p, reg = u.product, tostring(u.region or "NA")

                if u.kind == "factory" and p then
                    snap.facCapTotal[p] = (snap.facCapTotal[p] or 0) + capTot
                    snap.facRegByProd[p] = snap.facRegByProd[p] or {}
                    snap.facRegByProd[p][reg] = (snap.facRegByProd[p][reg] or 0) + capTot
                    if capAct > 0 then
                        snap.facCapAct[p] = (snap.facCapAct[p] or 0) + capAct
                        local mBase = (prods[p] and tonumber(prods[p].material)) or 0.35
                        local rMat = (regs[reg] and tonumber(regs[reg].material)) or 1.0
                        snap.facMatSum[p] = (snap.facMatSum[p] or 0) + (mBase * rMat * matMult * capAct)
                        snap.facMatW[p] = (snap.facMatW[p] or 0) + capAct
                    end
                elseif u.kind == "store" then
                    snap.storeCountByReg[reg] = (snap.storeCountByReg[reg] or 0) + 1
                    snap.storeCapByReg[reg] = (snap.storeCapByReg[reg] or 0) + capTot
                    if p then
                        snap.storeCapTotal[p] = (snap.storeCapTotal[p] or 0) + capTot
                        snap.storeCapByProdReg[p] = snap.storeCapByProdReg[p] or {}
                        snap.storeCapByProdReg[p][reg] = (snap.storeCapByProdReg[p][reg] or 0) + capTot
                        if capAct > 0 then snap.storeCapAct[p] = (snap.storeCapAct[p] or 0) + capAct end
                        if type(u.last) == "table" and (tonumber(u.last.npc) or 0) > 0 then
                            local ref = (prods[p] and tonumber(prods[p].ref)) or 1
                            snap.npcLeakByProd[p] = (snap.npcLeakByProd[p] or 0) + ((tonumber(u.last.npc) or 0) * ref)
                        end
                    end
                elseif u.kind == "media" then
                    snap.mediaCountByReg[reg] = (snap.mediaCountByReg[reg] or 0) + 1
                elseif u.kind == "property" then
                    snap.totalProps = snap.totalProps + 1
                end
            end
        end
    end

    if snap.totalUnits == 0 then snap.minOwnedTier = 0 end
    snap.minWaveLvl = (topActCnt > 0) and minTopLvl or minActLvl

    if type(st.contracts) == "table" and type(st.contracts.active) == "table" then
        for k, c in pairs(st.contracts.active) do
            if type(c) == "table" then
                snap.activeContracts = snap.activeContracts + 1
                local p = c.product or c.prod or "_any"
                local reqVal, pm, ticks, shortf = Economy.contractMetrics(c, prods[p])
                snap.contractReq[p] = (snap.contractReq[p] or 0) + reqVal
                snap.activeByProd[p] = snap.activeByProd[p] or {}
                table.insert(snap.activeByProd[p], { id = c.id or k, product = p, reqVal = reqVal, priceMult = pm, ticks = ticks, shortfall = shortf })
            end
        end
    end

    snap.isFullyMaxed = (snap.totalUnits >= snap.maxUnits) and (snap.minOwnedTier >= 6) and (snap.upgradable == 0) and (snap.building == 0)
    if st.isSub ~= true then
        State.MainMaxed = snap.isFullyMaxed
        State.MainSnap = snap
    else
        local hasNpc, heldSyms = false, {}
        if type(st.holdings) == "table" then
            for _, h in ipairs(st.holdings) do
                if type(h) == "table" and h.kind == "npc" and (tonumber(h.shares) or 0) > 0 then
                    hasNpc = true
                    local s = (type(h.sym) == "string" and h.sym ~= "") and h.sym or tostring(h.key or ""):match("^npc:(.+)$")
                    if s and s ~= "" then heldSyms[s] = true end
                end
            end
        end
        State.SubTelemetry[Util.cid(st)] = {
            id = Util.cid(st), name = tostring(st.name or "Sub"),
            cash = tonumber(st.cash) or 0, netWorth = tonumber(st.netWorth) or 0,
            profit = (type(st.pnl) == "table" and tonumber(st.pnl.net)) or 0,
            totalUnits = snap.totalUnits, maxUnits = snap.maxUnits,
            isFullyMaxed = snap.isFullyMaxed, hasNpcHoldings = hasNpc, heldSyms = heldSyms, updatedAt = os.clock(),
        }
    end
    return snap
end

function Economy.matCost(snap, p)
    if snap.facMatW[p] and snap.facMatW[p] > 0 then return snap.facMatSum[p] / snap.facMatW[p] end
    local prods = GameData.Config.Products or FallbackConfig.Products
    return ((prods[p] and tonumber(prods[p].material)) or 0.35) * (snap.matMult or 1)
end

function Economy.coreRetailFull(worth, snap)
    local prods = GameData.Config.Products or FallbackConfig.Products
    local checked = false
    for _, pId in ipairs(Economy.ProductOrder) do
        local def = prods[pId]
        if def and (tonumber(def.unlock) or 0) <= worth and Economy.isProductViable(pId, worth) then
            checked = true
            local cap = Economy.worldPoolCap(pId)
            local usedS = snap.storeCapTotal[pId] or 0
            local usedF = snap.facCapTotal[pId] or 0
            local reqRatio = (Economy.optimalStoreRatio(pId) > 1.5) and 0.46 or 0.92
            if usedS < (cap * 0.90) or usedF < (usedS * reqRatio) then return false end
        end
    end
    return checked
end

function Economy.synergyInfo(st)
    local b = GameData.Boardroom
    local sMax = tonumber(b.SYNERGY_MAX) or 5
    local sBuy = tonumber(b.SYNERGY_BUY) or 0.05
    local out = { count = 0, max = sMax, needed = sMax, minPrice = 0, freeSlots = 0, canBuy = false }
    if type(st) ~= "table" then return out end
    local grpWorth = math.max(tonumber(st.groupWorth) or 0, tonumber(st.netWorth) or 0)
    local syn = type(st.boosts) == "table" and type(st.boosts.synergy) == "table" and st.boosts.synergy or nil
    if syn then
        out.count = math.max(0, math.floor(tonumber(syn.count) or 0))
        out.max = math.max(1, math.floor(tonumber(syn.max) or sMax))
    end
    out.needed = math.max(0, out.max - out.count)
    out.minPrice = math.ceil(grpWorth * sBuy)
    if type(st.group) == "table" then
        out.freeSlots = math.max(0, (tonumber(st.group.slots) or 0) - (tonumber(st.group.used) or 0))
    end
    local buying = type(st.deals) == "table" and type(st.deals.buying) == "table"
    out.canBuy = (st.isSub ~= true) and (out.needed > 0) and (out.freeSlots > 0) and (not buying)
    return out
end

function Economy.isBuffActive(st)
    if type(st) ~= "table" then return false, 1.0 end
    local rush = type(st.rush) == "table" and (tonumber(st.rush.ticks) or 0) > 0
    local perk = type(st.board) == "table" and st.board.perk == true
    local tot = Economy.boost(st, "total", 1.0)
    return (rush or (perk and tot >= 1.15) or tot >= 1.30), tot
end

function Economy.extractDirectors(st)
    local b = GameData.Boardroom
    local out = { formed = false, perk = false, perkAt = b.PERK_AT or 70, nextIn = 0, list = {}, summary = "--" }
    if type(st) ~= "table" or type(st.board) ~= "table" then return out end
    local brd = st.board
    out.formed = (brd.formed == true)
    out.perk = (brd.perk == true)
    local chair = type(st.chairman) == "table" and st.chairman.owned == true
    out.perkAt = tonumber(brd.perkAt) or (chair and (b.PERK_AT_CHAIRMAN or 50) or (b.PERK_AT or 70))
    out.nextIn = math.max(0, math.floor(tonumber(brd.nextIn) or 0))

    local metaMap = {}
    for _, d in ipairs(b.DIRECTORS or FallbackBoardroom.DIRECTORS) do metaMap[d.id] = d end
    local parts = {}
    for _, v in ipairs(type(brd.directors) == "table" and brd.directors or {}) do
        if type(v) == "table" and v.id and v.seated == true then
            local m = metaMap[v.id] or { initials = string.upper(tostring(v.id)) }
            local mood = math.clamp(math.floor(tonumber(v.mood) or 0), 0, 100)
            local req = type(v.req) == "table" and v.req or nil
            table.insert(out.list, { id = tostring(v.id), initials = m.initials, mood = mood, req = req, reqOpen = (req ~= nil and req.st == "o") })
            local mark = req and (req.st == "d" and "✓" or (req.st == "m" and "✗" or (req.st == "o" and "…" or ""))) or ""
            table.insert(parts, string.format("%s:%d%%%s", m.initials, mood, mark))
        end
    end
    if #parts > 0 then
        out.summary = table.concat(parts, " | ") .. (out.perk and " · Perk ON" or string.format(" · T-%d", out.nextIn))
        State.DirectorSummary = out.summary
    end
    return out
end

function Economy.parseMoney(raw)
    if type(raw) ~= "string" or raw == "" then return nil end
    local numStr, suf = (raw:gsub(",", "")):match("%$%s*(%d+%.?%d*)%s*([KkMmBbTtQq]?[AaIi]?)")
    local v = numStr and tonumber(numStr) or nil
    if not v then return nil end
    suf = string.lower(suf or "")
    if suf == "k" then return v * 1e3
    elseif suf == "m" then return v * 1e6
    elseif suf == "b" then return v * 1e9
    elseif suf == "t" then return v * 1e12
    elseif suf == "qa" then return v * 1e15
    elseif suf == "qi" then return v * 1e18 end
    return v
end

-- ============================================================================
-- 7. AUTOMATION ENGINES (VERIFIED AGAINST 47 REMOTES IN UPDATE DUMP)
-- ============================================================================

-- 7.1 Onboarding, Daily/Goals, Freebies, Buff-Stacked Club Warp & Duel Decline
function Engine.onboarding(st)
    if not Settings.AutoCreateCompany or State.Paused or type(st) ~= "table" or st.hasCompany == true then return false end
    if Util.onCooldown("CreateCompany", 12) then return false end

    local base = tostring(LocalPlayer.DisplayName or LocalPlayer.Name or "Serika")
    base = (base:gsub("[^%w%s%.%-&']", ""):gsub("%s+", " "):match("^%s*(.-)%s*$")) or "Serika"
    if #base > 13 then base = base:sub(1, 13):match("^%s*(.-)%s*$") or "Serika" end
    if #base < 3 then base = "Serika" end
    local name = (base .. " Eng"):sub(1, GameData.Config.NAME_MAX or 24)
    local logos = (type(GameData.Config.LOGOS) == "table" and #GameData.Config.LOGOS > 0) and GameData.Config.LOGOS or FallbackConfig.LOGOS
    local logo = logos[math.random(1, #logos)] or "🏢"
    local color = math.random(1, 6)

    local prev = State.LastStateAt
    Util.setActivity("Membuat perusahaan baru: " .. name .. " (HQ ME 15%)...")
    local ok, err = Util.invoke("CreateCompany", name, "ME", logo, color)
    if ok == true then
        Util.log("Auto-CreateCompany: " .. name .. " (HQ ME 15% Tax)")
        Util.waitState(prev, 1.2)
        return true
    end
    Util.setCooldown("CreateCompany", 25)
    if err then Util.log("CreateCompany: " .. tostring(err)) end
    return false
end

function Engine.freebies(st)
    if State.Paused or type(st) ~= "table" then return end

    if Settings.AutoDeclineDuel and type(st.duel) == "table" and st.duel.kind == "invite" and not Util.onCooldown("DeclineDuel", 4) then
        if Util.invoke("RespondDuel", false) == true then
            Util.log("Auto-Declined Duel invite")
        end
    end

    if Settings.AutoDailyGoals then
        if type(st.daily) == "table" and st.daily.canClaim == true and not Util.onCooldown("ClaimDaily", 10) then
            local ok, _, amt = Util.invoke("ClaimDaily")
            if ok == true then
                Util.log("Daily Bonus claimed!" .. ((tonumber(amt) and tonumber(amt) > 0) and (" +" .. Util.money(amt)) or ""))
            else
                Util.setCooldown("ClaimDaily", 30)
            end
        end
        if type(st.goals) == "table" then
            for k, g in pairs(st.goals) do
                if State.Paused or not State.Alive then break end
                if type(g) == "table" and g.done == true and not g.claimed then
                    local gid = g.id or k
                    if not Util.onCooldown("Goal_" .. tostring(gid), 15) then
                        if Util.invoke("ClaimGoal", gid) == true then
                            Util.log("Goal claimed: " .. tostring(g.name or gid))
                        end
                        task.wait(0.08)
                    end
                end
            end
        end
    end

    if Settings.AutoFreeRewards then
        local soc = type(st.social) == "table" and st.social or nil
        if soc then
            if soc.group ~= true and soc.inGroup == true and Util.cdReady("Free_Group") then
                local ok, _, amt = Util.invoke("CheckGroup")
                if ok == true then Util.log("Group Bonus claimed! +" .. Util.money(amt or 0)) end
                Util.setCooldown("Free_Group", ok == true and 60 or 300)
            end
            if soc.fav ~= true and Util.cdReady("Free_Fav") then
                local ok, _, amt = Util.invoke("ClaimFavorite")
                if ok == true then Util.log("Favorite Bonus claimed! +" .. Util.money(amt or 0)) end
                Util.setCooldown("Free_Fav", ok == true and 60 or 300)
            end
        end

        local club = type(st.club) == "table" and st.club or nil
        if club then
            if club.known ~= true and Util.cdReady("Free_Club") then
                Util.setCooldown("Free_Club", Util.invoke("CheckClub") == true and 120 or 300)
            end
            local tw, mw = math.floor(tonumber(club.tw) or 0), math.floor(tonumber(club.mw) or 0)
            local twA, mwA = tonumber(club.twAmount) or 0, tonumber(club.mwAmount) or 0
            if (mw > 0 and mwA >= 1) or (tw > 0 and twA >= 1) then
                local canWarp = true
                if Settings.BuffStackClubWarp then
                    local buffOn = Economy.isBuffActive(st)
                    local boardPending = type(st.board) == "table" and st.board.formed == true and st.board.perk ~= true
                    if not buffOn and boardPending and mw < 3 and tw < 5 then canWarp = false end
                end
                if canWarp and Util.cdReady("Free_Warp") then
                    if mw > 0 and mwA >= 1 then
                        local ok = Util.invoke("UseClubWarp", "mw") == true
                        if ok then Util.log("Club Mega Time Warp! +" .. Util.money(mwA)) end
                        Util.setCooldown("Free_Warp", ok and 30 or 120)
                    elseif tw > 0 and twA >= 1 then
                        local ok = Util.invoke("UseClubWarp", "tw") == true
                        if ok then Util.log("Club Time Warp! +" .. Util.money(twA)) end
                        Util.setCooldown("Free_Warp", ok and 30 or 120)
                    end
                end
            end
        end
    end
    if Settings.AutoAds and Util.cdReady("WatchAd") then
        local rush = type(st.rush) == "table" and st.rush or nil
        if rush and rush.offer == "ad" and (tonumber(rush.adsLeft) or 0) > 0 and (tonumber(rush.ticks) or 0) <= 0 and rush.showing ~= true then
            Util.setCooldown("WatchAd", 45)
            if Util.invoke("WatchAd") == true then
                Util.log("Profit Rush Ad (+50% Revenue) triggered!")
            end
        else
            local bAd = type(st.boardAd) == "table" and st.boardAd or nil
            if bAd and bAd.offer == "ad" and (tonumber(bAd.left) or 0) > 0 and bAd.showing ~= true then
                Util.setCooldown("WatchAd", 45)
                if Util.invoke("WatchBoardAd") == true then
                    Util.log("Boardroom Bonus Ad triggered!")
                end
            end
        end
    end
end

-- 7.2 Operations: Smart Bulk OpenUnit, Co-Location, Replace Old, Wave Upgrade & Property Arbitrage
function Engine.propertyArbitrage(st)
    if not Settings.AutoPropertyArbitrage or State.Paused or type(st) ~= "table" or Economy.isListed(st) then return false end
    if type(st.units) ~= "table" or type(st.propertyIndex) ~= "table" then return false end
    local cid = Util.cid(st)
    if Util.onCooldown("PropArb_" .. cid, 20) then return false end

    local bestReg, bestIdx = Economy.bestPropertyRegion(st)
    if bestIdx > 0.98 then return false end

    local fee = tonumber(GameData.Config.PROPERTY_SALE_FEE) or 0.05
    local pick = nil
    for k, u in pairs(st.units) do
        if type(u) == "table" and u.kind == "property" and not Economy.isBuilding(u) then
            local reg = tostring(u.region or "NA")
            local curIdx = tonumber(st.propertyIndex[reg]) or 1.0
            local buyIdx = math.max(0.05, tonumber(u.idx) or 1.0)
            local netGain = ((curIdx / buyIdx) * (1 - fee)) - 1
            if netGain >= 0.12 and reg ~= bestReg and (curIdx - bestIdx) >= 0.15 then
                if not pick or netGain > pick.netGain then
                    pick = { id = u.id or k, reg = reg, netGain = netGain, val = tonumber(u.value) or 0 }
                end
            end
        end
    end
    if not pick then return false end

    local prev = State.LastStateAt
    if Util.invoke("SellUnit", pick.id) == true then
        Util.log(string.format("Prop Arbitrage: Jual %s (+%.1f%% | %s) -> %s", pick.reg, pick.netGain * 100, Util.money(pick.val), bestReg))
        Util.waitState(prev, 0.55, cid)
        return true
    end
    return false
end

do
    local function computeBulkQty(st, snap, kind, tier, reg, prod, cost, spendable, freeSlots, urgent, reqCap)
        if freeSlots <= 1 or cost <= 0 then return 1 end
        local maxAff = math.min(10, freeSlots, math.floor(spendable / cost))
        if maxAff <= 1 then return 1 end
        if Settings.AutoBuildMode == "Custom" then return maxAff end

        local td = Util.unitKindDef(kind) and Util.unitKindDef(kind).tiers[tier]
        local tierCap = (td and tonumber(td.capacity)) or 0

        if kind == "media" then
            local brandCap = (GameData.Config.BRAND_CAP or 0.3) + (Economy.researchLevel(st, "marketing") * (GameData.Config.MARKETING_BRAND or 0.01))
            local curB = (type(st.brand) == "table" and tonumber(st.brand[reg])) or 0
            local perB = (td and tonumber(td.brand)) or 0.04
            local need = math.max(1, math.ceil(math.max(0, brandCap - curB) / math.max(0.01, perB)))
            local capSt = math.max(1, math.floor((snap.storeCountByReg[reg] or 0) / 2) - (snap.mediaCountByReg[reg] or 0))
            return math.clamp(math.min(need, capSt), 1, maxAff)
        elseif kind == "property" then
            return math.clamp(math.max(1, math.floor(snap.maxUnits * 0.40) - snap.totalProps), 1, maxAff)
        elseif kind == "store" and prod and tierCap > 0 then
            local want = (urgent and reqCap and reqCap > 0) and math.max(1, math.floor((reqCap / tierCap) + 0.35)) or 1
            local qCap = math.min(maxAff, want)
            local safeQ = 1
            for q = 2, qCap do
                local nextBest = Economy.bestStoreRegion(st, snap, prod, tierCap * q)
                local fill = Economy.regionFill(st, snap, prod, reg, tierCap * q)
                if nextBest == reg and fill >= 0.62 then safeQ = q else break end
            end
            return safeQ
        elseif kind == "factory" and prod and tierCap > 0 then
            if urgent and reqCap and reqCap > 0 then
                return math.clamp(math.max(1, math.ceil(reqCap / tierCap)), 1, maxAff)
            end
            local ratio = Economy.optimalStoreRatio(prod, st, snap)
            return math.clamp(math.max(1, math.floor(maxAff / (1 + ratio))), 1, math.min(5, maxAff))
        end
        return 1
    end

    local function shouldHoldForSubSlot(st, spendMain)
        if type(st) ~= "table" or st.isSub == true or not Settings.AutoBuySubs or Settings.SubBuyMode == "Acquire" then
            return false, 0
        end
        local grp = type(st.group) == "table" and st.group or nil
        if not grp then return false, 0 end
        local slots, used = tonumber(grp.slots) or 0, tonumber(grp.used) or 0
        if slots <= 0 or used >= slots then return false, 0 end
        local minSeed = math.max(100000, tonumber(grp.minSeed) or tonumber(GameData.Config.SUB_MIN_SEED) or 100000)
        local hasHold = type(st.passes) == "table" and st.passes.holding == true
        local fee = (grp.fee ~= nil) and math.max(0, tonumber(grp.fee) or 0) or (hasHold and 0 or (GameData.Config.SUB_FEE or 25000))
        local need = minSeed + fee
        if spendMain >= need then return Util.cdReady("BuySub"), need end
        local prof = (type(st.pnl) == "table" and tonumber(st.pnl.net)) or 0
        local ticks = (prof > 0) and ((need - spendMain) / prof) or math.huge
        if spendMain >= (need * 0.40) and ticks <= 3 then return true, need end
        return false, need
    end

    local function buildOnce(st)
        if type(st) ~= "table" or State.Paused or Economy.isListed(st) then return false end
        local cid = Util.cid(st)
        local compTag = (st.isSub == true) and ("[" .. tostring(st.name or "Sub") .. "] ") or ""
        State.SavingFor[cid] = nil

        local worth = Economy.unlockWorth(st)
        local profit = (type(st.pnl) == "table" and tonumber(st.pnl.net)) or 0
        local snap = Economy.snapshot(st)
        local spendable = Util.spendableCash(st, false)
        if st.isSub ~= true then
            local holdSub, subNeed = shouldHoldForSubSlot(st, Util.spendableCash(st, true))
            if holdSub then
                State.SavingFor[cid] = { tier = 0, cost = subNeed }
                Util.setActivity(string.format("Micro-Save Slot Sub (%s / %s)...", Util.money(spendable), Util.money(subNeed)))
                return false
            end
        end
        if spendable <= 0 then return false end
        local bestProd = Economy.bestProduct(worth, snap)

        -- Find lowest-tier unprotected unit if slots are full
        local bestSell = nil
        for k, u in pairs(type(st.units) == "table" and st.units or {}) do
            if type(u) == "table" and not Economy.isBuilding(u) then
                local ut, uk, up = tonumber(u.tier) or 1, u.kind, u.product
                local protected = false
                if uk == "factory" and up and (snap.contractReq[up] or 0) > 0 then
                    if ((snap.facCapAct[up] or 0) - Economy.unitCapDollar(u, false)) < ((snap.contractReq[up] or 0) * 1.05) then
                        protected = true
                    end
                end
                if not protected then
                    local pk = (up == bestProd or up == "pharma" or up == "energy") and 1 or 0
                    local kk = (uk == "property") and 3 or ((uk == "factory") and 2 or ((uk == "media") and 1 or 0))
                    if not bestSell or ut < bestSell.tier or (ut == bestSell.tier and pk < bestSell.pk)
                        or (ut == bestSell.tier and pk == bestSell.pk and kk < bestSell.kk) then
                        bestSell = { id = u.id or k, tier = ut, kind = uk, pk = pk, kk = kk }
                    end
                end
            end
        end

        local isFull = (snap.totalUnits >= snap.maxUnits)
        local kind, tier, reg, prod, urgent, reqCap = nil, nil, nil, nil, false, nil

        if Settings.AutoBuildMode == "Custom" then
            kind, tier, reg, prod = Settings.SelKind, Settings.SelTier, Settings.SelRegion, Settings.SelProd
        else
            local starvedProd, starvedDef = nil, 0
            for _, pId in ipairs(Economy.ProductOrder) do
                local ratio = Economy.optimalStoreRatio(pId, st, snap)
                local fCap = snap.facCapTotal[pId] or 0
                local stNeed = (snap.storeCapTotal[pId] or 0) / math.max(1, ratio)
                local def = math.max((stNeed + (snap.contractReq[pId] or 0)) - fCap, snap.npcLeakByProd[pId] or 0)
                if def > math.max(500, fCap * 0.10) and def > starvedDef then
                    starvedProd, starvedDef = pId, def
                end
            end

            local unpProd, unpGap = nil, 0
            if not starvedProd then
                for _, pId in ipairs(Economy.ProductOrder) do
                    if Economy.isProductViable(pId, worth) then
                        local ratio = Economy.optimalStoreRatio(pId, st, snap)
                        local freeF = math.max(0, (snap.facCapTotal[pId] or 0) - (snap.contractReq[pId] or 0))
                        local sCap = snap.storeCapTotal[pId] or 0
                        local gap = math.min((freeF * ratio) - sCap, Economy.worldPoolCap(pId) - sCap)
                        if gap > math.max(500, sCap * 0.08) and gap > unpGap then
                            unpProd, unpGap = pId, gap
                        end
                    end
                end
            end

            if starvedProd then
                kind, reg, prod, urgent, reqCap = "factory", Economy.bestFactoryRegion(st, snap, starvedProd, 6), starvedProd, true, starvedDef
            elseif unpProd then
                kind, reg, prod, urgent, reqCap = "store", Economy.bestStoreRegion(st, snap, unpProd), unpProd, true, unpGap
            else
                local mReg = Economy.bestMediaRegion(st, snap)
                if mReg then
                    kind, reg, prod = "media", mReg, nil
                else
                    local propT, propDef = Economy.highestTier("property", worth)
                    local propCost = (propDef and tonumber(propDef.cost)) or 950000000
                    if Economy.coreRetailFull(worth, snap) and propT >= 6 and spendable >= propCost
                        and snap.totalProps < math.floor(snap.maxUnits * 0.40) then
                        kind, reg, prod = "property", (Economy.bestPropertyRegion(st)), nil
                    else
                        kind, reg, prod = "factory", Economy.bestFactoryRegion(st, snap, bestProd, 6), bestProd
                    end
                end
            end

            if isFull then
                if not Settings.AutoReplaceOld or not bestSell then return false end
                if bestSell.tier >= Economy.highestTier(kind, worth) then return false end
            end

            local highT, highDef = Economy.highestTier(kind, worth)
            local tiers = (Util.unitKindDef(kind) and Util.unitKindDef(kind).tiers) or {}
            local floorT = isFull and bestSell and (bestSell.tier + 1)
                or (((profit > 0 or snap.building > 0) and snap.maxOwnedTier >= 2) and math.min(highT, math.max(2, math.max(snap.maxOwnedTier, highT - 1))) or 1)
            local minT = math.min(highT, floorT)
            if isFull and bestSell and (bestSell.tier + 1) > highT then return false end

            tier = highT
            if highDef and (tonumber(highDef.cost) or 0) > spendable then
                local highCost = tonumber(highDef.cost) or 0
                if snap.maxOwnedTier >= highT then
                    if Settings.StockParkSavings and type(Market.liquidateForGoal) == "function"
                        and Market.liquidateForGoal(st, highCost, "Build T" .. highT) then
                        return true
                    end
                    State.SavingFor[cid] = { tier = highT, cost = highCost }
                    if st.isSub ~= true then
                        Util.setActivity(string.format("Menabung T%d %s (%s / %s)", highT, kind, Util.money(spendable), Util.money(highCost)))
                    end
                    return false
                end
                local goalT = math.clamp(math.max(minT, snap.maxOwnedTier > 0 and (snap.maxOwnedTier + 1) or highT), minT, highT)
                local goalCost = (tiers[goalT] and tonumber(tiers[goalT].cost)) or highCost
                local ticksNeed = (profit > 0) and ((goalCost - spendable) / profit) or math.huge
                if (profit > 0 or snap.building > 0) and snap.maxOwnedTier > 0
                    and (isFull or snap.totalUnits >= (snap.maxUnits - 2) or spendable >= goalCost * 0.65 or ticksNeed <= 8) then
                    if Settings.StockParkSavings and type(Market.liquidateForGoal) == "function"
                        and Market.liquidateForGoal(st, goalCost, "Build T" .. goalT) then
                        return true
                    end
                    State.SavingFor[cid] = { tier = goalT, cost = goalCost }
                    return false
                end
                local picked = nil
                for t = goalT, minT, -1 do
                    local d = tiers[t]
                    if d and (tonumber(d.unlock) or 0) <= worth and (tonumber(d.cost) or 0) <= spendable then
                        picked = t; break
                    end
                end
                if not picked then
                    local fd = tiers[minT]
                    local fdCost = (fd and tonumber(fd.cost)) or 0
                    if fdCost > 0 and Settings.StockParkSavings and type(Market.liquidateForGoal) == "function"
                        and Market.liquidateForGoal(st, fdCost, "Build T" .. minT, false) then
                        return true
                    end
                    if fd then State.SavingFor[cid] = { tier = minT, cost = fdCost } end
                    return false
                end
                tier = picked
            end

            if kind == "store" and prod then
                reg = Economy.bestStoreRegion(st, snap, prod, tiers[tier] and tonumber(tiers[tier].capacity))
            elseif kind == "factory" and prod then
                reg = Economy.bestFactoryRegion(st, snap, prod, tier)
            end
        end

        local td = Util.unitKindDef(kind) and Util.unitKindDef(kind).tiers[tier]
        if not td then return false end
        local unitCost = tonumber(td.cost) or 0
        if (tonumber(td.unlock) or 0) > worth then return false end
        if unitCost > spendable then
            if Settings.StockParkSavings and type(Market.liquidateForGoal) == "function"
                and Market.liquidateForGoal(st, unitCost, "Build T" .. tostring(tier), false) then
                return true
            end
            State.SavingFor[cid] = { tier = tier, cost = unitCost }
            return false
        end

        if isFull then
            if Settings.AutoReplaceOld and bestSell and bestSell.tier < tier and not Util.onCooldown("Replace_" .. cid, 0.5) then
                local prev = State.LastStateAt
                if Util.invoke("SellUnit", bestSell.id) == true then
                    Util.log(string.format("%sReplace T%d %s -> T%d", compTag, bestSell.tier, tostring(bestSell.kind), tier))
                    Util.waitState(prev, 0.55, cid)
                    return true
                end
            end
            return false
        end

        local freeSlots = math.max(0, snap.maxUnits - snap.totalUnits)
        local qty = computeBulkQty(st, snap, kind, tier, reg, prod, unitCost, spendable, freeSlots, urgent, reqCap)
        local prodArg = (Util.unitKindDef(kind) and Util.unitKindDef(kind).usesProduct) and prod or nil
        local prev = State.LastStateAt
        Util.setActivity(string.format("%sBuild %s T%d%s (%s%s)", compTag, kind, tier, qty > 1 and (" x" .. qty) or "", reg, prodArg and (" " .. prodArg) or ""))

        local ok, err, opened = Util.invoke("OpenUnit", kind, tier, reg, prodArg, qty)
        if ok == true then
            local cnt = math.max(1, math.floor(tonumber(opened) or qty))
            Util.trackSpend(st, unitCost * cnt, false)
            Util.log(string.format("%sBuilt %s T%d%s (%s%s)", compTag, kind, tier, cnt > 1 and (" x" .. cnt) or "", reg, prodArg and (" " .. prodArg) or ""))
            Util.waitState(prev, 0.55, cid)
            return true
        end
        Util.setCooldown("Build_" .. cid, 5)
        if err then Util.log("OpenUnit: " .. tostring(err)) end
        return false
    end

    function Engine.build(st)
        if not Settings.AutoBuild or State.Paused or type(st) ~= "table" or Economy.isListed(st) then return end
        if st.isSub ~= true and State.MainNeedsMegaCash and Settings.AutoMegaproject then return end
        local cid = Util.cid(st)
        if Util.onCooldown("Build_" .. cid, Settings.ReservePct <= 0.001 and 0.9 or 2.0) then return end

        local cur = st
        local maxPasses = (Settings.ReservePct <= 0.001) and 5 or 2
        for _ = 1, maxPasses do
            if not State.Alive or State.Paused or not Settings.AutoBuild then break end
            if type(cur) ~= "table" or Util.cid(cur) ~= cid then break end
            local before = State.LastStateAt
            if not buildOnce(cur) then break end
            if State.LastStateAt <= before then break end
            local nxt = State.Latest
            if type(nxt) == "table" and Util.cid(nxt) == cid then cur = nxt else break end
        end
    end
end

function Engine.upgrade(st)
    if not Settings.AutoUpgrade or State.Paused or type(st) ~= "table" or type(st.units) ~= "table" or Economy.isListed(st) then return end
    if st.isSub ~= true and State.MainNeedsMegaCash and Settings.AutoMegaproject then return end
    local cid, spendable = Util.cid(st), Util.spendableCash(st, false)
    if spendable <= 0 or Util.onCooldown("Upgrade_" .. cid, 2.0) then return end

    local snap = Economy.snapshot(st)
    local maxLvl = GameData.Config.MAX_LEVEL or 5
    local expanding = Settings.AutoBuild and ((Settings.AutoBuildMode ~= "Custom" and snap.totalUnits < snap.maxUnits)
        or (Settings.AutoReplaceOld and snap.minOwnedTier < snap.highFacT))
    local waveCap = expanding and 1 or math.min(maxLvl, snap.minWaveLvl + 1)
    local minTier = (Settings.AutoBuild and Settings.AutoReplaceOld) and snap.highFacT
        or ((Settings.AutoBuild and snap.highFacT >= 3) and (snap.highFacT - 1) or 1)
    local saving = Settings.AutoBuild and (State.SavingFor[cid] ~= nil)

    local list, anyOverCap, cheapestMissing = {}, false, math.huge
    for k, u in pairs(st.units) do
        if type(u) == "table" and not Economy.isBuilding(u) then
            local ut, ul = tonumber(u.tier) or 1, tonumber(u.level) or 1
            local starved = false
            if u.kind == "factory" and u.product and ut >= snap.highFacT then
                local fAct = snap.facCapAct[u.product] or 0
                local stNeed = (snap.storeCapTotal[u.product] or 0) / math.max(1, Economy.optimalStoreRatio(u.product, st, snap))
                starved = math.max((stNeed + (snap.contractReq[u.product] or 0)) - fAct, snap.npcLeakByProd[u.product] or 0) > math.max(500, fAct * 0.10)
            end
            local cap = (starved and ut >= minTier) and maxLvl or waveCap
            if ul < maxLvl and ul >= cap then anyOverCap = true end
            if ut >= minTier and ul < cap and (not saving or starved) then
                local cost = tonumber(u.upgradeCost) or 0
                if cost <= 0 then
                    local td = Util.unitKindDef(u.kind) and Util.unitKindDef(u.kind).tiers[ut]
                    if td and td.cost then cost = td.cost * (GameData.Config.UPGRADE_COST or 0.5) * ul end
                end
                if cost > 0 and cost <= spendable then
                    table.insert(list, { id = u.id or k, cost = cost, lvl = ul, tier = ut, prio = starved and 2 or (u.kind == "factory" and 1 or 0) })
                elseif cost > spendable and cost < cheapestMissing then
                    cheapestMissing = cost
                end
            end
        end
    end
    if #list == 0 then
        if cheapestMissing < math.huge and not expanding and not saving and Settings.StockParkSavings and type(Market.liquidateForGoal) == "function" then
            Market.liquidateForGoal(st, cheapestMissing, "Upgrade Lv" .. tostring(waveCap), false)
        end
        return
    end

    local compTag = (st.isSub == true) and ("[" .. tostring(st.name or "Sub") .. "] ") or ""
    local net = (type(st.pnl) == "table" and tonumber(st.pnl.net)) or 0
    if not expanding and not saving and not anyOverCap and Settings.ReservePct <= 0.01 and net >= 0
        and (st.isSub == true or State.DirectorCashFloor <= 0) and snap.minOwnedTier >= minTier then
        local ok, _, cnt, spent = Util.invoke("UpgradeAll", nil)
        if ok == true then
            Util.trackSpend(st, math.min(tonumber(spent) or spendable, spendable), false)
            Util.log(string.format("%sUpgradeAll: %d unit -> Lv %d", compTag, tonumber(cnt) or #list, waveCap))
            return
        end
    end

    table.sort(list, function(a, b)
        if a.prio ~= b.prio then return a.prio > b.prio end
        if a.lvl ~= b.lvl then return a.lvl < b.lvl end
        if a.tier ~= b.tier then return a.tier > b.tier end
        return a.cost < b.cost
    end)

    local done = 0
    for i = 1, math.min(24, #list) do
        if State.Paused or not State.Alive then break end
        local it = list[i]
        if it.cost <= spendable then
            if Util.invoke("UpgradeUnit", it.id) == true then
                spendable = spendable - it.cost
                Util.trackSpend(st, it.cost, false)
                done = done + 1
            else break end
            task.wait(0.03)
        end
    end
    if done > 0 then
        Util.log(string.format("%sUpgraded %d unit(s) (<= Lv %d)", compTag, done, waveCap))
    end
end

-- 7.3 Exact 41-Step Global Profit-Maximizing Auto-Pricing (Unclamped Demand + Rival War)
function Engine.pricing(st)
    if not Settings.AutoPricing or State.Paused or type(st) ~= "table" or type(st.units) ~= "table" then return end
    local cid = Util.cid(st)
    if Util.onCooldown("Price_" .. cid, 6) then return end

    local prods = GameData.Config.Products or FallbackConfig.Products
    local pMin = tonumber(GameData.Config.PRICE_MIN) or 0.50
    local pMax = tonumber(GameData.Config.PRICE_MAX) or 2.50
    local pStep = tonumber(GameData.Config.PRICE_STEP) or 0.05
    local snap = Economy.snapshot(st)
    local rival = (st.isSub ~= true and type(st.board) == "table" and type(st.board.rival) == "table") and st.board.rival or nil
    local warPrice = tonumber(GameData.Boardroom.RIVAL_WAR_PRICE) or 0.95
    local changed = 0

    for k, u in pairs(st.units) do
        if State.Paused or not State.Alive then break end
        if type(u) == "table" and u.kind == "store" and u.product and not Economy.isBuilding(u) then
            local target
            if type(Settings.PriceMode) == "number" then
                target = Settings.PriceMode
            else
                local p = u.product
                local reg = tostring(u.region or "NA")
                local bestP = Economy.bestStorePriceAndFill(st, snap, p, reg)
                if rival and (tonumber(rival.strength) or 0) > 25 and (not rival.region or rival.region == reg) then
                    bestP = math.min(bestP, warPrice)
                end
                target = math.clamp(math.floor(bestP * 100 + 0.5) / 100, pMin, pMax)
            end

            local curP = tonumber(u.price) or tonumber(u.priceMult) or 1.0
            if math.abs(curP - target) >= 0.04 then
                if Util.invoke("SetPrice", u.id or k, target) == true then
                    changed = changed + 1
                end
                task.wait(0.04)
            end
        end
    end
    if changed > 0 then
        Util.log(string.format("Auto-Pricing (Exact Grid): %d toko -> max profit", changed))
    end
end

-- 7.4 Anti-Penalty Contracts
function Engine.contracts(st, forDirector)
    if (not Settings.AutoContracts and not forDirector) or State.Paused or type(st) ~= "table" then return false end
    local ct = st.contracts
    if type(ct) ~= "table" then return false end
    local active = type(ct.active) == "table" and ct.active or {}
    local offers = type(ct.offers) == "table" and ct.offers or {}
    local actCnt, offCnt = Util.count(active), Util.count(offers)
    if actCnt == 0 and offCnt == 0 then return false end

    local cid, isSub = Util.cid(st), (st.isSub == true)
    if not forDirector and Util.onCooldown("Contracts_" .. cid, 3.5) then return false end

    local prods = GameData.Config.Products or FallbackConfig.Products
    local snap = Economy.snapshot(st)
    local cancelFee = GameData.Config.CONTRACT_CANCEL_FEE or 0.15
    local penRate = GameData.Config.CONTRACT_PENALTY or 0.50
    local bonusRate = GameData.Config.CONTRACT_BONUS or 0.10

    -- Cancel penalty or losing contracts
    if actCnt > 0 and Util.cdReady("CancelCt_" .. cid) then
        for p, list in pairs(snap.activeByProd) do
            if p ~= "_any" then
                local fCap = snap.facCapAct[p] or 0
                local matC = Economy.matCost(snap, p)
                local totReq = snap.contractReq[p] or 0
                local anyShort = false
                for _, it in ipairs(list) do if it.shortfall then anyShort = true; break end end
                if fCap <= 0 or anyShort or (snap.pnlPenalty > 0 and totReq > fCap * 0.85) or totReq > fCap * 0.98 then
                    table.sort(list, function(a, b)
                        if a.shortfall ~= b.shortfall then return a.shortfall end
                        return a.priceMult < b.priceMult
                    end)
                    local w = list[1]
                    if w and w.ticks >= 1 then
                        local sr = (fCap <= 0) and 1.0 or math.clamp((totReq - fCap) / math.max(1, w.reqVal), 0.25, 1.0)
                        if w.shortfall or fCap <= 0 or (penRate * sr * w.reqVal * w.ticks) > (cancelFee * w.priceMult * w.reqVal * w.ticks) then
                            Util.setCooldown("CancelCt_" .. cid, 6)
                            if Util.invoke("CancelContract", w.id) == true then
                                Util.log("Cancel kontrak berisiko penalti: " .. tostring(p))
                                return true
                            end
                        end
                    end
                else
                    for _, it in ipairs(list) do
                        local loss = matC - it.priceMult
                        if loss > 0.02 and (loss * it.ticks) > (it.priceMult * it.ticks * cancelFee) and it.ticks >= 4 then
                            Util.setCooldown("CancelCt_" .. cid, 6)
                            if Util.invoke("CancelContract", it.id) == true then
                                Util.log("Cancel kontrak rugi: " .. tostring(p))
                                return true
                            end
                        end
                    end
                end
            end
        end
    end

    local maxC = tonumber(st.maxContracts) or (GameData.Config.CONTRACT_SLOTS or 3)
    if (isSub and Settings.SubContractMode == "CancelOnly") or actCnt >= maxC or offCnt == 0 then return false end

    local surplus = {}
    for p, fCap in pairs(snap.facCapAct) do
        if forDirector then
            surplus[p] = math.max(0, fCap - (snap.contractReq[p] or 0))
        else
            local stNeed = (snap.storeCapTotal[p] or 0) / math.max(1, Economy.optimalStoreRatio(p, st, snap))
            surplus[p] = fCap - stNeed - (snap.contractReq[p] or 0)
        end
    end

    local sf = forDirector and 0.90 or ((isSub and Settings.SubContractMode == "SafeSurplus") and 0.72 or 0.82)
    local minM = forDirector and 0.05 or (isSub and 0.16 or 0.12)
    local spotFloor = (GameData.Config.SPOT_PRICE or 0.50) + 0.08
    local valid = {}

    for k, off in pairs(offers) do
        if type(off) == "table" then
            local p = off.product or off.prod
            local fCap, surp = p and snap.facCapAct[p] or 0, p and surplus[p] or 0
            if p and fCap > 0 and surp > 0 then
                local reqVal, pm, ticks = Economy.contractMetrics(off, prods[p])
                local netM = pm - Economy.matCost(snap, p)
                if reqVal > 0 and reqVal <= (surp * sf) and pm >= spotFloor and netM >= minM then
                    local effM = netM + ((bonusRate * pm) / math.max(5, ticks))
                    table.insert(valid, { id = off.id or k, p = p, reqVal = reqVal, pm = pm, netM = netM, score = effM * reqVal })
                end
            end
        end
    end
    table.sort(valid, function(a, b) return a.score > b.score end)

    local acc, limit = 0, forDirector and 1 or (maxC - actCnt)
    for _, o in ipairs(valid) do
        if State.Paused or not State.Alive or acc >= limit then break end
        if o.reqVal <= ((surplus[o.p] or 0) * sf) then
            if Util.invoke("AcceptContract", o.id) == true then
                surplus[o.p] = (surplus[o.p] or 0) - o.reqVal
                acc = acc + 1
                Util.log(string.format("Signed contract %s (%.0f%% | +%.0f%%)", tostring(o.p), o.pm * 100, o.netM * 100))
            else
                Util.setCooldown("Contracts_" .. cid, 10); break
            end
            task.wait(0.08)
        end
    end
    return acc > 0
end

-- 7.5 Payback-Tick R&D Engine (Pure ROI, 100% No Debt)
function Engine.research(st)
    if not Settings.AutoResearch or State.Paused or type(st) ~= "table" or type(st.research) ~= "table" then return end
    if Util.onCooldown("Research", 4) then return end
    local spendable = Util.spendableCash(st, true)
    local npcVal = 0
    if st.isSub ~= true and Settings.StockParkSavings and type(st.holdings) == "table" then
        for _, h in ipairs(st.holdings) do
            if type(h) == "table" and h.kind == "npc" and (tonumber(h.shares) or 0) > 0 then
                npcVal = npcVal + math.max(0, tonumber(h.value) or 0)
            end
        end
    end
    local totalLiq = spendable + (npcVal * 0.98)
    if totalLiq <= 0 then return end

    local pnl = type(st.pnl) == "table" and st.pnl or {}
    local mainRev = math.max(1, tonumber(pnl.revenue) or 0)
    local grpRev = mainRev
    if type(st.group) == "table" and type(st.group.companies) == "table" then
        local sum = 0
        for _, c in ipairs(st.group.companies) do
            if type(c) == "table" then sum = sum + math.max(0, tonumber(c.revenue) or 0) end
        end
        if sum > mainRev then grpRev = sum end
    end
    local gScale = math.clamp(grpRev / mainRev, 1.0, 10.0)
    local snap = (st.isSub ~= true and State.MainSnap) or Economy.snapshot(st)
    local maxLvDefault = GameData.Config.RESEARCH_MAX or 10

    local cands, fallbacks = {}, {}
    for k, info in pairs(st.research) do
        if type(info) == "table" and type(info.cost) == "number" and info.cost > 0 and not info.maxed then
            local maxLv = tonumber(info.max) or maxLvDefault
            if (tonumber(info.level) or 0) < maxLv and info.cost <= totalLiq then
                local id = tostring(info.id or k)
                local low = string.lower(id)
                local resDef = GameData.Config.RESEARCH and GameData.Config.RESEARCH[id]
                local per = (type(resDef) == "table" and tonumber(resDef.per)) or 0.04
                local gain = 0
                if low == "automation" then gain = math.max(0, tonumber(pnl.wages) or 0) * gScale * per
                elseif low == "lean" then gain = math.max(0, tonumber(pnl.materials) or 0) * gScale * per
                elseif low == "innovation" then gain = math.max(0, tonumber(pnl.retail) or 0) * gScale * per * 0.52
                elseif low == "marketing" then gain = (math.max(0, tonumber(pnl.media) or 0) * per + math.max(0, tonumber(pnl.retail) or 0) * 0.0035) * gScale
                elseif low == "realestate" then gain = math.max(0, tonumber(pnl.rent) or 0) * gScale * per
                elseif low == "construction" then gain = (not snap.isFullyMaxed) and (grpRev * 0.018) or 0
                elseif low == "finance" then
                    gain = math.max(0, tonumber(pnl.interest) or 0) * gScale * per
                end

                if gain > 1 then
                    table.insert(cands, { id = id, name = tostring(info.name or id), cost = info.cost, payback = info.cost / gain, hasRoi = true })
                elseif low ~= "realestate" or mainRev <= 1 then
                    table.insert(fallbacks, { id = id, name = tostring(info.name or id), cost = info.cost, payback = info.cost, hasRoi = false })
                end
            end
        end
    end

    local pool = (#cands > 0) and cands or fallbacks
    if #pool == 0 then return end
    table.sort(pool, function(a, b) return a.payback < b.payback end)
    local pick = pool[1]
    if st.isSub ~= true and State.MainNeedsMegaCash and Settings.AutoMegaproject
        and (State.MainNextMegaCost or 0) > 0 and pick.cost > (State.MainNextMegaCost * 0.05) then
        return
    end
    if pick.cost > spendable then
        local worthLiq = (pick.hasRoi and pick.payback <= 120) or (pick.cost <= totalLiq * 0.35)
        if st.isSub ~= true and worthLiq and Settings.StockParkSavings and type(Market.liquidateForGoal) == "function" then
            if Market.liquidateForGoal(st, pick.cost, "R&D " .. pick.name, false) then
                st = Util.freshState() or st
                spendable = Util.spendableCash(st, true)
            end
        end
        if pick.cost > spendable then return end
    end
    if Util.invoke("BuyResearch", pick.id) == true then
        Util.trackSpend(st, pick.cost, true)
        Util.log(string.format("R&D: %s (%s)", pick.name, Util.money(pick.cost)))
    else
        Util.setCooldown("Research", 12)
    end
end

-- 7.6 Boardroom Inbox, Directors & Rival Handler
function Engine.boardroom(st)
    if State.Paused or type(st) ~= "table" or st.isSub == true then return end
    local brd = type(st.board) == "table" and st.board or nil
    if not brd then return end

    -- Smart T-1 Director Cash Floor: keep compounding in short-peak stocks until nextIn <= 1!
    local dirInfo = Economy.extractDirectors(st)
    local floor, reqCash, noDebt = 0, 0, false
    local nextIn = (dirInfo.formed and tonumber(dirInfo.nextIn)) or 99
    if Settings.KeepDirectorMood and dirInfo.formed then
        local rawCash = math.max(0, (tonumber(st.cash) or 0) - State.SpentMain)
        for _, d in ipairs(dirInfo.list) do
            if d.reqOpen and type(d.req) == "table" then
                local txt = tostring(d.req.text or "")
                local low = string.lower(txt)
                if (d.req.keep == true or low:find("keep") or low:find("hold") or low:find("reserve"))
                    and (low:find("cash") or low:find("reserve") or low:find("balance")) and nextIn <= 8 then
                    local reqAmt = Economy.parseMoney(txt)
                    if reqAmt and reqAmt > 0 then
                        reqCash = math.max(reqCash, reqAmt * 1.02)
                        if nextIn <= 1 and rawCash >= reqAmt * 0.40 then
                            floor = math.max(floor, math.min(reqAmt * 1.02, rawCash * 0.99))
                        end
                    end
                end
                if (low:find("debt") or low:find("loan")) and (low:find("no ") or low:find("zero") or low:find("free") or low:find("pay") or low:find("clear")) then
                    noDebt = true
                end
            end
        end
        -- At T-1 tick before Director check, liquidate parked NPC profit cleanly if cash is still short
        if nextIn <= 1 and reqCash > 0 and rawCash < reqCash and Settings.StockParkSavings and type(Market.liquidateForGoal) == "function" then
            if Market.liquidateForGoal(st, reqCash, "Director Reserve", false) then
                st = Util.freshState() or st
                rawCash = math.max(0, (tonumber(st.cash) or 0) - State.SpentMain)
                floor = math.max(floor, math.min(reqCash, rawCash * 0.99))
            end
        end
    end
    State.DirectorCashFloor, State.DirectorReqCash, State.DirectorNextIn, State.DirectorNoDebt = floor, reqCash, nextIn, noDebt

    -- Handle Rival (Buyout +6% demand or Ads -50 strength)
    if Settings.AutoRivalAction and type(brd.rival) == "table" and not Util.onCooldown("Rival", 10) then
        local riv = brd.rival
        local spend = Util.spendableCash(st, true)
        local buyC, adC, str = tonumber(riv.buyCost) or math.huge, tonumber(riv.adCost) or math.huge, tonumber(riv.strength) or 0
        if buyC > 0 and buyC <= spend * 0.55 then
            if Util.invoke("RivalAction", "buy") == true then
                Util.trackSpend(st, buyC, true)
                Util.log("Rival Buyout (+6% Demand): " .. tostring(riv.name or "OK"))
                return
            end
        elseif str > 35 and adC > 0 and adC <= spend * 0.20 then
            if Util.invoke("RivalAction", "ads") == true then
                Util.trackSpend(st, adC, true)
                Util.log("Rival Ad Campaign (-50 Str): " .. tostring(riv.name or "OK"))
                return
            end
        end
    end

    if not Settings.AutoBoardroom then return end

    -- Answer Boardroom Inbox Decision Cards intelligently (scores Opt 1 vs Opt 2 text + cost/cash ratio)
    local cards = type(brd.cards) == "table" and brd.cards or {}
    if #cards > 0 and not Util.onCooldown("BoardChoose", 3) then
        local spend = Util.spendableCash(st, true)
        local function scoreOptText(txt)
            local l = string.lower(tostring(txt or ""))
            local s = 0
            if l:find("boost") or l:find("invest") or l:find("expand") or l:find("bonus") or l:find("launch") or l:find("upgrade") or l:find("campaign") or l:find("approve") or l:find("accept") then s = s + 2 end
            if l:find("revenue") or l:find("demand") or l:find("brand") or l:find("profit") or l:find("growth") then s = s + 2 end
            if l:find("decline") or l:find("ignore") or l:find("pass") or l:find("skip") or l:find("cut") or l:find("delay") then s = s - 1 end
            if l:find("layoff") or l:find("scandal") or l:find("fine") or l:find("risk") then s = s - 3 end
            return s
        end
        for _, card in ipairs(cards) do
            if State.Paused or not State.Alive then break end
            if type(card) == "table" and card.id ~= nil then
                local body = tostring(card.body or "")
                local title = tostring(card.title or "")
                local opts = type(card.opts) == "table" and card.opts or {}
                local opt1Txt = tostring(opts[1] or "")
                local opt1Low = string.lower(opt1Txt)
                local cost = nil
                if not opt1Low:find("free") and not opt1Txt:find("%+%$") then
                    cost = Economy.parseMoney(opt1Txt)
                end
                if not cost and not body:find("%+%$") then
                    cost = Economy.parseMoney(body)
                end
                local s1 = scoreOptText(opt1Txt)
                local s2 = scoreOptText(opts[2])
                local choose = (s2 > s1) and 2 or 1
                if choose == 1 and cost and cost > spend * 0.60 then
                    choose = 2
                end
                local ok, _, resMsg = Util.invoke("BoardChoose", card.id, choose)
                if ok == true then
                    if choose == 1 and cost and cost <= spend then Util.trackSpend(st, cost, true) end
                    Util.log(string.format("Boardroom [%s] -> Opt %d (%s)", title ~= "" and title or tostring(card.id), choose, tostring(resMsg or "OK")))
                    break
                else
                    Util.setCooldown("BoardChoose", 10); break
                end
            end
        end
    end

    -- Fulfill Director requests (Zero-Debt, Research, Rival, Brand/Media, Upgrade, Build, Contract)
    if Settings.KeepDirectorMood and dirInfo.formed and not Util.onCooldown("DirReq", 7) then
        local spendMain = Util.spendableCash(st, true)
        local spendLoc = Util.spendableCash(st, false)
        local snap = Economy.snapshot(st)
        local worth = Economy.unlockWorth(st)
        local bestProd = Economy.bestProduct(worth, snap)
        local sortedDirs = {}
        for _, d in ipairs(dirInfo.list) do
            if d.reqOpen and type(d.req) == "table" and (tonumber(d.req.prog) or 0) < 1 then
                table.insert(sortedDirs, d)
            end
        end
        table.sort(sortedDirs, function(a, b) return a.mood < b.mood end)

        local megaCap = (State.MainNeedsMegaCash and Settings.AutoMegaproject and (State.MainNextMegaCost or 0) > 0)
            and (State.MainNextMegaCost * 0.05) or math.huge
        for _, d in ipairs(sortedDirs) do
            local low = string.lower(tostring(d.req.text or ""))
            local isCashHold = (d.req.keep == true or low:find("keep") or low:find("hold") or low:find("reserve"))
                and (low:find("cash") or low:find("reserve") or low:find("balance"))
            if not isCashHold then
                if State.DirectorNoDebt and Economy.debtAmount(st) > 0 then
                    Engine.repayLoan(st, true); break
                elseif low:find("research") or low:find("r&d") or low:find("tech") then
                    if type(st.research) == "table" and spendMain > 0 then
                        local bestR = nil
                        for k, info in pairs(st.research) do
                            if type(info) == "table" and not info.maxed and type(info.cost) == "number" and info.cost > 0 and info.cost <= spendMain and info.cost <= megaCap then
                                local maxLv = tonumber(info.max) or (GameData.Config.RESEARCH_MAX or 10)
                                if (tonumber(info.level) or 0) < maxLv and (not bestR or info.cost < bestR.cost) then
                                    bestR = { id = info.id or k, cost = info.cost }
                                end
                            end
                        end
                        if bestR and Util.invoke("BuyResearch", bestR.id) == true then
                            Util.trackSpend(st, bestR.cost, true)
                            Util.log("Director Req -> R&D: " .. tostring(bestR.id))
                            break
                        end
                    end
                elseif (low:find("rival") or low:find("competitor")) and type(brd.rival) == "table" then
                    local riv = brd.rival
                    local buyC, adC = tonumber(riv.buyCost) or math.huge, tonumber(riv.adCost) or math.huge
                    if buyC > 0 and buyC <= math.min(spendMain * 0.65, megaCap) and Util.invoke("RivalAction", "buy") == true then
                        Util.trackSpend(st, buyC, true); Util.log("Director Req -> Rival Buyout"); break
                    elseif adC > 0 and adC <= math.min(spendMain * 0.35, megaCap) and Util.invoke("RivalAction", "ads") == true then
                        Util.trackSpend(st, adC, true); Util.log("Director Req -> Rival Ads"); break
                    end
                elseif low:find("contract") then
                    if Engine.contracts(st, true) then break end
                elseif low:find("upgrade") and type(st.units) == "table" and spendLoc > 0 and not Economy.isListed(st) then
                    local pKind = low:find("factory") and "factory" or (low:find("store") and "store" or (low:find("media") and "media" or (low:find("property") and "property" or nil)))
                    local bestU = nil
                    for k, u in pairs(st.units) do
                        if type(u) == "table" and not Economy.isBuilding(u) and (tonumber(u.level) or 1) < (GameData.Config.MAX_LEVEL or 5) and (not pKind or u.kind == pKind) then
                            local cost = tonumber(u.upgradeCost) or 0
                            if cost <= 0 then
                                local td = Util.unitKindDef(u.kind) and Util.unitKindDef(u.kind).tiers[tonumber(u.tier) or 1]
                                if td and td.cost then cost = td.cost * (GameData.Config.UPGRADE_COST or 0.5) * (tonumber(u.level) or 1) end
                            end
                            if cost > 0 and cost <= spendLoc and cost <= megaCap and (not bestU or cost < bestU.cost) then
                                bestU = { id = u.id or k, cost = cost, kind = u.kind }
                            end
                        end
                    end
                    if bestU and Util.invoke("UpgradeUnit", bestU.id) == true then
                        Util.trackSpend(st, bestU.cost, false)
                        Util.log("Director Req -> Upgraded " .. tostring(bestU.kind))
                        break
                    end
                elseif (low:find("brand") or low:find("media") or low:find("open") or low:find("build") or low:find("property"))
                    and spendLoc > 0 and snap.totalUnits < snap.maxUnits and not Economy.isListed(st) then
                    local kind = (low:find("brand") or low:find("media")) and "media"
                        or ((low:find("property") or low:find("real estate")) and "property"
                        or ((low:find("store") or low:find("shop") or low:find("retail")) and "store" or "factory"))
                    local kd = Util.unitKindDef(kind)
                    if kd and type(kd.tiers) == "table" then
                        local highT = Economy.highestTier(kind, worth)
                        local chosen = nil
                        local buildCap = math.min(spendLoc * 0.45, megaCap)
                        for t = highT, 1, -1 do
                            local td = kd.tiers[t]
                            if td and (tonumber(td.unlock) or 0) <= worth and (tonumber(td.cost) or 0) <= buildCap then
                                chosen = t; break
                            end
                        end
                        if not chosen and kd.tiers[1] and (tonumber(kd.tiers[1].cost) or 0) <= math.min(spendLoc, megaCap) then chosen = 1 end
                        if chosen then
                            local prod = kd.usesProduct and bestProd or nil
                            local reg = (kind == "factory") and Economy.bestFactoryRegion(st, snap, prod, chosen)
                                or ((kind == "store") and Economy.bestStoreRegion(st, snap, prod)
                                or ((kind == "property") and (Economy.bestPropertyRegion(st)) or (Economy.bestMediaRegion(st, snap) or "NA")))
                            if Util.invoke("OpenUnit", kind, chosen, reg, prod, 1) == true then
                                Util.trackSpend(st, tonumber(kd.tiers[chosen].cost) or 0, false)
                                Util.log(string.format("Director Req -> Built %s T%d (%s)", kind, chosen, reg))
                                break
                            end
                        end
                    end
                end
            end
        end
    end
end

-- 7.7 Synergy Deals (5/5 = +25% Global Revenue), Subsidiaries & Group Cycling
function Engine.synergyDeals(st)
    if not Settings.AutoSynergyDeals or State.Paused or type(st) ~= "table" or st.isSub == true then return false end
    local syn = Economy.synergyInfo(st)
    if not syn.canBuy or Util.onCooldown("SynScan", 16) then return false end

    local now = os.clock()
    if type(State.CachedDeals) ~= "table" or (now - State.CachedDealsAt) >= 15 then
        local res = Util.invoke("GetDeals")
        State.CachedDealsAt = now
        if type(res) == "table" and type(res.list) == "table" then
            State.CachedDeals = res.list
        end
    end
    local list = State.CachedDeals
    if type(list) ~= "table" or #list == 0 then return false end

    local spend = Util.spendableCash(st, true)
    local npcVal = 0
    if Settings.StockParkSavings and type(st.holdings) == "table" then
        for _, h in ipairs(st.holdings) do
            if type(h) == "table" and h.kind == "npc" and (tonumber(h.shares) or 0) > 0 then
                npcVal = npcVal + (tonumber(h.value) or 0)
            end
        end
    end
    local totalLiq = spend + (npcVal * 0.98)
    local budget = math.floor(totalLiq * math.clamp(tonumber(Settings.SynergyMaxBudgetPct) or 0.50, 0.10, 1.00))
    if budget < syn.minPrice or budget < (GameData.Boardroom.DEAL_MIN_VALUE or 25000) then return false end

    local srvNow = tonumber(st.now) or os.time()
    local best = nil
    for _, item in ipairs(list) do
        if type(item) == "table" and item.mine ~= true then
            local seller = math.floor(tonumber(item.seller) or 0)
            local id = tostring(item.id or "")
            local price = math.floor(tonumber(item.price) or 0)
            local val = math.max(1, tonumber(item.value) or 0)
            local rem = (tonumber(item.ends) and tonumber(item.ends) > 0) and (tonumber(item.ends) - srvNow) or 3600
            if seller > 0 and id ~= "" and price >= syn.minPrice and price <= budget and rem > 15 and Util.cdReady("DealFail_" .. id) then
                local ratio = price / val
                if ratio <= 1.35 then
                    local score = (1.40 - ratio) * 100 + (1 - (price / math.max(1, budget))) * 40
                    if not best or score > best.score then
                        best = { seller = seller, id = id, name = tostring(item.name or id), price = price, ratio = ratio, score = score }
                    end
                end
            end
        end
    end
    if not best or Util.onCooldown("BuyDeal", 20) then return false end
    if best.price > spend then
        if Settings.StockParkSavings and type(Market.liquidateForGoal) == "function"
            and Market.liquidateForGoal(st, best.price, "Synergy " .. best.name) then
            st = Util.freshState() or st
            spend = Util.spendableCash(st, true)
        end
        if best.price > spend then return false end
    end

    local prev = State.LastStateAt
    local ok, err = Util.invoke("BuyCompany", best.seller, best.id, best.price)
    if ok == true then
        Util.trackSpend(st, best.price, true)
        State.CachedDealsAt = 0
        Util.log(string.format("Synergy %d/%d (+5%% Rev): Beli %s (%s · %.0f%% val)", syn.count + 1, syn.max, best.name, Util.money(best.price), best.ratio * 100))
        Util.waitState(prev, 0.85)
        return true
    end
    Util.setCooldown("DealFail_" .. best.id, 60)
    if err then Util.log("BuyCompany: " .. tostring(err)) end
    return false
end

function Engine.buySubsidiaries(st)
    if not Settings.AutoBuySubs or State.Paused or type(st) ~= "table" or st.isSub == true then return false end
    local grp = type(st.group) == "table" and st.group or nil
    if not grp then return false end
    local slots, used = tonumber(grp.slots) or 0, tonumber(grp.used) or 0
    if slots <= 0 or used >= slots then return false end
    if Util.onCooldown("BuySub", 10) then return false end

    local spend = Util.spendableCash(st, true)
    local npcVal = 0
    if Settings.StockParkSavings and type(st.holdings) == "table" then
        for _, h in ipairs(st.holdings) do
            if type(h) == "table" and h.kind == "npc" and (tonumber(h.shares) or 0) > 0 then
                npcVal = npcVal + (tonumber(h.value) or 0)
            end
        end
    end
    local totalLiq = spend + (npcVal * 0.98)
    local worth = Economy.unlockWorth(st)
    local mode = tostring(Settings.SubBuyMode or "AcquireAndFound")

    local megaSaving = State.MainNeedsMegaCash and Settings.AutoMegaproject and (State.MainNextMegaCost or 0) > 0
    local acqBudget = megaSaving and math.min(totalLiq, State.MainNextMegaCost * 0.10) or totalLiq

    -- Try best affordable Acquisition first (st.acquisitions is top-level on state!)
    if mode == "AcquireAndFound" or mode == "Acquire" then
        local acqs = (type(st.acquisitions) == "table" and #st.acquisitions > 0) and st.acquisitions
            or (type(grp.acquisitions) == "table" and grp.acquisitions or {})
        local bestAcq = nil
        for _, a in ipairs(acqs) do
            if type(a) == "table" and a.id and a.owned ~= true and a.locked ~= true then
                local unl = tonumber(a.unlock) or 0
                local price = tonumber(a.price) or tonumber(a.cost) or 0
                local estP = tonumber(a.estProfit) or 0
                if unl <= worth and price > 0 and price <= acqBudget and Util.cdReady("AcqFail_" .. tostring(a.id)) then
                    local score = (estP > 0) and (estP / math.max(1, price) * 1e6 + price * 0.0001) or price
                    if not bestAcq or score > bestAcq.score then
                        bestAcq = { id = tostring(a.id), name = tostring(a.name or a.id), price = price, score = score }
                    end
                end
            end
        end
        if bestAcq then
            if bestAcq.price > spend and Settings.StockParkSavings and type(Market.liquidateForGoal) == "function" then
                if Market.liquidateForGoal(st, bestAcq.price, "Acquire " .. bestAcq.name) then
                    st = Util.freshState() or st
                    spend = Util.spendableCash(st, true)
                end
            end
            if bestAcq.price <= spend then
                local prev = State.LastStateAt
                local ok, err = Util.invoke("Acquire", bestAcq.id)
                if ok == true then
                    Util.trackSpend(st, bestAcq.price, true)
                    Util.log(string.format("Acquired Subsidiary: %s (%s)", bestAcq.name, Util.money(bestAcq.price)))
                    Util.waitState(prev, 0.8)
                    return true
                end
                Util.setCooldown("AcqFail_" .. bestAcq.id, 60)
                if err then Util.log("Acquire: " .. tostring(err)) end
            end
        end
    end

    -- Found a fresh Subsidiary (HQ ME 15% tax) — reserve last slot for Synergy if deals are actively available
    if mode == "AcquireAndFound" or mode == "Found" then
        local syn = Economy.synergyInfo(st)
        if Settings.AutoSynergyDeals and syn.needed > 0 and (slots - used) == 1 and type(State.CachedDeals) == "table" and #State.CachedDeals > 0 then
            return false
        end
        local minSeed = math.max(100000, tonumber(grp.minSeed) or tonumber(GameData.Config.SUB_MIN_SEED) or 100000)
        local hasHold = type(st.passes) == "table" and st.passes.holding == true
        local fee = (grp.fee ~= nil) and math.max(0, tonumber(grp.fee) or 0) or (hasHold and 0 or (GameData.Config.SUB_FEE or 25000))
        if spend < (minSeed + fee) and totalLiq >= (minSeed + fee) and Settings.StockParkSavings and type(Market.liquidateForGoal) == "function" then
            if Market.liquidateForGoal(st, minSeed + fee, "Found Subsidiary") then
                st = Util.freshState() or st
                spend = Util.spendableCash(st, true)
            end
        end
        if spend >= (minSeed + fee) then
            local seed = megaSaving and minSeed or math.floor(math.clamp(spend * 0.25, minSeed, spend - fee))
            local usedNames = {}
            if type(grp.companies) == "table" then
                for _, c in ipairs(grp.companies) do
                    if type(c) == "table" and type(c.name) == "string" then
                        usedNames[string.lower(c.name)] = true
                    end
                end
            end
            local name = nil
            local pickedIdx = State.SubNameIndex
            for i = 1, 26 do
                local cand = "Group " .. string.char(64 + i)
                if not usedNames[string.lower(cand)] then
                    name = cand
                    pickedIdx = i
                    break
                end
            end
            if not name then
                local letter = string.char(65 + ((State.SubNameIndex - 1) % 26))
                local round = math.floor((State.SubNameIndex - 1) / 26) + 2
                name = string.format("Group %s%d", letter, round)
            end
            State.SubNameIndex = pickedIdx + 1
            local logos = (type(GameData.Config.LOGOS) == "table" and #GameData.Config.LOGOS > 0) and GameData.Config.LOGOS or FallbackConfig.LOGOS
            local logo = logos[((pickedIdx - 1) % #logos) + 1] or "🏢"
            local color = ((pickedIdx - 1) % 6) + 1
            local prev = State.LastStateAt
            local ok, err = Util.invoke("FoundSubsidiary", name, "ME", logo, color, seed)
            if ok == true then
                Util.trackSpend(st, seed + fee, true)
                Util.log(string.format("Founded Subsidiary: %s (Seed %s)", name, Util.money(seed)))
                Util.waitState(prev, 0.8)
                return true
            end
            Util.setCooldown("BuySub", 25)
            if err then Util.log("FoundSubsidiary: " .. tostring(err)) end
        end
    end
    return false
end

function Engine.fundSubsidiaries(st)
    if not Settings.AutoFundSubs or State.Paused or type(st) ~= "table" or st.isSub == true then return end
    local grp = type(st.group) == "table" and st.group or nil
    if not grp or type(grp.companies) ~= "table" then return end
    if Util.onCooldown("FundSubs", 8) then return end

    local mainId = Util.cid(st)
    -- If Main needs cash for Megaprojects, sweep excess cash (and maxed-Sub profitable NPC stocks) back to Main
    if State.MainNeedsMegaCash and Settings.AutoMegaproject then
        for _, c in ipairs(grp.companies) do
            if type(c) == "table" and c.id and c.isMain ~= true then
                local subId = tostring(c.id)
                local subCash = math.floor(tonumber(c.cash) or 0)
                local tel = State.SubTelemetry[subId]
                if subCash >= 5e7 and (not tel or tel.isFullyMaxed or subCash >= 5e9) then
                    local amt = math.floor(subCash * 0.90)
                    if Util.invoke("TransferCash", subId, mainId, amt) == true then
                        Util.log(string.format("Sweep %s -> Main untuk Megaproject (%s)", tostring(c.name or subId), Util.money(amt)))
                        return
                    end
                end
            end
        end
        -- If maxed Subsidiaries have billions parked in profitable NPC stocks (98% Quant), harvest profit cleanly for Mega!
        local megaNeed = math.max(0, (tonumber(State.MainNextMegaCost) or 0) - Util.spendableCash(st, true))
        if megaNeed > 0 and Settings.StockParkSavings and type(Market.liquidateForGoal) == "function" and Util.cdReady("MegaSubStockSweep") then
            for _, c in ipairs(grp.companies) do
                if type(c) == "table" and c.id and c.isMain ~= true then
                    local subId = tostring(c.id)
                    local tel = State.SubTelemetry[subId]
                    local ch = State.CompanyHoldings[subId]
                    if tel and tel.isFullyMaxed and ch and (ch.npcVal or 0) >= 1e9 and ((ch.npcVal or 0) - (ch.npcCost or 0)) > 0 then
                        Util.setCooldown("MegaSubStockSweep", 25)
                        local prevSw = State.LastStateAt
                        if Util.invoke("SwitchCompany", subId) == true then
                            local sSt = Util.waitState(prevSw, 0.75, subId)
                            local soldSub = false
                            if type(sSt) == "table" and Util.cid(sSt) == subId then
                                local subSpendNow = Util.spendableCash(sSt, false)
                                local fee = tonumber(GameData.Config.SHARE_FEE) or 0.0025
                                local profNpcVal = 0
                                if type(sSt.holdings) == "table" then
                                    for _, h in ipairs(sSt.holdings) do
                                        if type(h) == "table" and h.kind == "npc" and (tonumber(h.shares) or 0) > 0 then
                                            local hv = tonumber(h.value) or 0
                                            local hc = math.max(1, tonumber(h.cost) or 0)
                                            if hv > 100 and (((hv * (1 - fee)) / hc) - 1) >= 0.002 then
                                                profNpcVal = profNpcVal + (hv * (1 - fee))
                                            end
                                        end
                                    end
                                end
                                local harvest = math.min(megaNeed, profNpcVal * 0.95)
                                if harvest >= 1e8 then
                                    soldSub = Market.liquidateForGoal(sSt, subSpendNow + harvest, "Mega Sweep " .. tostring(c.name or subId), false)
                                end
                            end
                            local prevBack = State.LastStateAt
                            Util.invoke("SwitchCompany", mainId)
                            local mainBack = Util.waitState(prevBack, 0.75, mainId) or st
                            if soldSub and type(mainBack.group) == "table" and type(mainBack.group.companies) == "table" then
                                for _, sc in ipairs(mainBack.group.companies) do
                                    if type(sc) == "table" and tostring(sc.id) == subId then
                                        local avail = math.floor((tonumber(sc.cash) or 0) * 0.90)
                                        if avail >= 5e7 and Util.invoke("TransferCash", subId, mainId, avail) == true then
                                            Util.log(string.format("Sweep Saham %s -> Main untuk Megaproject (%s)", tostring(c.name or subId), Util.money(avail)))
                                        end
                                        break
                                    end
                                end
                            end
                        end
                        return
                    end
                end
            end
        end
        return
    end

    local mode = tostring(Settings.SubFundMode or "SmartScale")
    local worth = Economy.unlockWorth(st)
    local spend = Util.spendableCash(st, true)
    if spend < 150000 then return end

    if mode == "MaxedOverflow" and not State.MainMaxed then return end
    if mode == "SmartScale" and not State.MainMaxed then
        -- SmartScale: begin scaling Subsidiaries in parallel once Main reaches T4+ ($5M worth) and has healthy cash
        local mainSnap = State.MainSnap
        local mainHighReady = (worth >= 5000000) and ((mainSnap and mainSnap.totalUnits >= 20) or spend >= 10000000)
        if not mainHighReady then return end
    end

    local needy = {}
    for _, c in ipairs(grp.companies) do
        if type(c) == "table" and c.id and c.isMain ~= true then
            local sid = tostring(c.id)
            local tel = State.SubTelemetry[sid]
            local subCash = tonumber(c.cash) or 0
            if not tel or not tel.isFullyMaxed then
                table.insert(needy, { id = sid, name = tostring(c.name or sid), cash = subCash })
            end
        end
    end
    if #needy == 0 then return end
    table.sort(needy, function(a, b) return a.cash < b.cash end)

    local poolFrac = State.MainMaxed and 0.85 or (mode == "SmartScale" and 0.45 or 0.30)
    local share = math.floor((spend * poolFrac) / math.min(2, #needy))
    if share < 100000 then return end
    local target = needy[1]
    if Util.invoke("TransferCash", mainId, target.id, share) == true then
        Util.trackSpend(st, share, true)
        Util.log(string.format("Fund Sub (%s) %s: +%s", mode, target.name, Util.money(share)))
    end
end

function Engine.cycleSubsidiaries(st)
    if not Settings.AutoCycleSubs or State.Paused or type(st) ~= "table" or st.isSub == true then return end
    local grp = type(st.group) == "table" and st.group or nil
    if not grp or type(grp.companies) ~= "table" then return end

    -- Smart Quant Scheduler: fast-cycle (6s) when a Sub hits peak SELL OR holds >=12% idle cash with a rising NPC stock!
    local subStocksOn = Settings.AutoStocks and Settings.SubAutoStocks
    local subPeakReady = subStocksOn and type(Market.anySubHoldingAtPeak) == "function" and Market.anySubHoldingAtPeak()
    local subIdleCashReady = false
    if subStocksOn and not subPeakReady and type(Market.hasRisingNPC) == "function" and Market.hasRisingNPC() then
        for _, c in ipairs(grp.companies) do
            if type(c) == "table" and c.id and c.isMain ~= true then
                local sid = tostring(c.id)
                local subCash = tonumber(c.cash) or 0
                local ch = State.CompanyHoldings[sid]
                local subLiq = subCash + ((ch and ch.val) or 0)
                if subCash >= 10000 and (subLiq <= 0 or (subCash / subLiq) >= 0.12) then
                    subIdleCashReady = true
                    break
                end
            end
        end
    end
    local cdSec = (subPeakReady or subIdleCashReady) and 6.0 or 20.0
    if Util.onCooldown("CycleSubs", cdSec) then return end

    local mainId = Util.cid(st)
    local subs = {}
    for _, c in ipairs(grp.companies) do
        if type(c) == "table" and c.id and c.isMain ~= true then
            local sid = tostring(c.id)
            local tel = State.SubTelemetry[sid]
            local subCash = tonumber(c.cash) or 0
            local subNeedsPeakSell = subPeakReady and tel and tel.hasNpcHoldings == true
            local wantsTrade = Settings.AutoStocks and Settings.SubAutoStocks and (subCash >= 5000 or subNeedsPeakSell)
            local prio = (not tel or not tel.isFullyMaxed) and 2 or (wantsTrade and 1 or 0)
            if prio > 0 or not tel then
                table.insert(subs, { id = sid, name = tostring(c.name or sid), prio = prio, cash = subCash })
            end
        end
    end
    if #subs == 0 then return end
    table.sort(subs, function(a, b)
        if a.prio ~= b.prio then return a.prio > b.prio end
        return a.cash > b.cash
    end)

    for _, sub in ipairs(subs) do
        if not State.Alive or State.Paused or not Settings.AutoCycleSubs then break end
        local prev = State.LastStateAt
        Util.setActivity("Mengelola Subsidiary: " .. sub.name .. "...")
        if Util.invoke("SwitchCompany", sub.id) == true then
            local sSt = Util.waitState(prev, 0.75, sub.id)
            if type(sSt) == "table" and Util.cid(sSt) == sub.id then
                pcall(Engine.manageLoan, sSt)
                pcall(Engine.propertyArbitrage, sSt)
                pcall(Engine.build, sSt)
                sSt = Util.freshState() or sSt
                pcall(Engine.upgrade, sSt)
                pcall(Engine.pricing, sSt)
                pcall(Engine.contracts, sSt, false)
                if Settings.AutoStocks and Settings.SubAutoStocks and type(Market.tradeCycle) == "function" then
                    pcall(Market.tradeCycle, Util.freshState() or sSt)
                end
            end
            task.wait(0.10)
        end
    end

    -- Always switch back to Main cleanly
    if State.Alive then
        local prev = State.LastStateAt
        Util.invoke("SwitchCompany", mainId)
        Util.waitState(prev, 0.75, mainId)
    end
end

-- 7.8 Bank (100% Zero-Debt Auto Repay) & IPO
function Engine.repayLoan(st, forced)
    if State.Paused or type(st) ~= "table" then return end
    if not forced and not Settings.AutoRepayLoan then return end
    local debt = Economy.debtAmount(st)
    if debt <= 0 then return end
    local cid = Util.cid(st)
    if Util.onCooldown("Repay_" .. cid, forced and 2 or 5) then return end

    local spend = Util.spendableCash(st, false)
    local pay = math.floor(math.min(debt, spend))
    if pay < 100 then return end

    if Util.invoke("RepayLoan", pay) == true then
        Util.trackSpend(st, pay, false)
        Util.log(string.format("RepayLoan: %s (sisa %s)", Util.money(pay), Util.money(math.max(0, debt - pay))))
    else
        Util.setCooldown("Repay_" .. cid, 12)
    end
end

function Engine.manageLoan(st)
    if State.Paused or type(st) ~= "table" then return end
    local dirForce = (st.isSub ~= true and State.DirectorNoDebt == true)
    if Settings.AutoRepayLoan or dirForce then
        Engine.repayLoan(st, dirForce)
    end
end

function Engine.repayAllGroupDebt(st)
    if State.Paused or not State.Alive or type(st) ~= "table" or st.isSub == true then return false end
    local grp = type(st.group) == "table" and st.group or nil
    local mainId = Util.cid(st)
    local mainCash = tonumber(st.cash) or 0
    local repaidTotal = 0

    local mainDebt = Economy.debtAmount(st)
    if mainDebt > 0 and mainCash >= 100 then
        local pay = math.floor(math.min(mainDebt, mainCash))
        local prevMain = State.LastStateAt
        if Util.invoke("RepayLoan", pay) == true then
            repaidTotal = repaidTotal + pay
            mainCash = mainCash - pay
            Util.waitState(prevMain, 0.5, mainId)
        end
    end

    if grp and type(grp.companies) == "table" then
        for _, c in ipairs(grp.companies) do
            if not State.Alive or State.Paused then break end
            if type(c) == "table" and c.id and c.isMain ~= true and (tonumber(c.debt) or 0) > 0 then
                local cid = tostring(c.id)
                local need = math.max(0, math.ceil((tonumber(c.debt) or 0) - (tonumber(c.cash) or 0) + 100))
                if need > 0 and mainCash >= need then
                    if Util.invoke("TransferCash", mainId, cid, need) == true then
                        mainCash = mainCash - need
                        task.wait(0.08)
                    end
                end
                local prev = State.LastStateAt
                if Util.invoke("SwitchCompany", cid) == true then
                    local sSt = Util.waitState(prev, 0.70, cid)
                    if sSt then
                        local sd = Economy.debtAmount(sSt)
                        local sc = math.floor(tonumber(sSt.cash) or 0)
                        local pay = math.floor(math.min(sd, sc))
                        if pay >= 100 then
                            local prevPay = State.LastStateAt
                            if Util.invoke("RepayLoan", pay) == true then
                                repaidTotal = repaidTotal + pay
                                Util.waitState(prevPay, 0.45, cid)
                            end
                        end
                    end
                end
            end
        end
        local prev = State.LastStateAt
        Util.invoke("SwitchCompany", mainId)
        Util.waitState(prev, 0.70, mainId)
    end

    if repaidTotal > 0 then
        Util.log("🧹 Utang seluruh grup dilunasi: " .. Util.money(repaidTotal))
    else
        Util.log("🧹 Grup sudah 100% bebas utang!")
    end
    return repaidTotal > 0
end

function Engine.goPublic(st)
    if not Settings.AutoIPO or State.Paused or type(st) ~= "table" or st.isSub == true or st.ipo then return false end
    if type(st.group) == "table" and type(st.group.companies) == "table" then
        for _, c in ipairs(st.group.companies) do
            if type(c) == "table" and c.isMain == true and c.public == true then return false end
        end
    end
    local minW = tonumber(GameData.Config.IPO_MIN_WORTH) or 1000000
    local worth = tonumber(st.netWorth) or 0
    local val = tonumber(st.valuation) or 0
    if worth < minW or val <= 0 then return false end

    local mode = tostring(Settings.IPOTimingMode or "MaxValuation")
    if mode == "MaxValuation" then
        local buffOn = Economy.isBuffActive(st)
        local boardPending = type(st.board) == "table" and st.board.formed == true and st.board.perk ~= true
        if not buffOn and boardPending and worth < (minW * 3) then return false end
    end
    if Util.onCooldown("IPO", 15) then return false end

    local opts = GameData.Config.FLOAT_OPTIONS or FallbackConfig.FLOAT_OPTIONS
    local want = (mode == "ProxyLowVal") and 0.50 or (tonumber(Settings.IPOFloatPct) or 0.50)
    local bestF, bestD = 0.50, math.huge
    for _, o in ipairs(opts) do
        local d = math.abs((tonumber(o) or 0) - want)
        if d < bestD then bestD, bestF = d, tonumber(o) or 0.50 end
    end

    local prev = State.LastStateAt
    local ok, r2, r3 = Util.invoke("GoPublic", bestF)
    if ok == true then
        Util.log(string.format("IPO GoPublic (%.0f%% · %s)! +%s", bestF * 100, mode, Util.money(tonumber(r2) or tonumber(r3) or 0)))
        Util.waitState(prev, 0.7, Util.cid(st))
        return true
    end
    Util.setCooldown("IPO", 45)
    return false
end

-- 7.9 Endgame: Megaprojects (24/24) & Legacy 0->100 Auto-Switch
function Engine.megaprojects(st)
    if not Settings.AutoMegaproject or State.Paused or type(st) ~= "table" or st.isSub == true then return end
    local eg = type(st.endgame) == "table" and st.endgame or nil
    if not eg or eg.unlocked ~= true or type(eg.projects) ~= "table" then
        State.MainNeedsMegaCash, State.MainNextMegaCost = false, 0; return
    end

    local maxLvDef = tonumber(GameData.Endgame.MEGA_LEVELS) or 3
    local unmaxed = {}
    for _, proj in ipairs(eg.projects) do
        if type(proj) == "table" and type(proj.id) == "string" then
            local pMax = math.max(1, math.floor(tonumber(proj.max) or maxLvDef))
            local lvl = math.clamp(math.floor(tonumber(proj.level) or 0), 0, pMax)
            local cost = tonumber(proj.cost)
            if cost and cost > 0 and lvl < pMax and proj.building ~= true then
                table.insert(unmaxed, { id = proj.id, name = tostring(proj.name or proj.id), level = lvl, cost = cost })
            end
        end
    end
    if #unmaxed == 0 or type(eg.building) == "table" then
        State.MainNeedsMegaCash, State.MainNextMegaCost = false, 0; return
    end

    table.sort(unmaxed, function(a, b) return (a.cost ~= b.cost) and (a.cost < b.cost) or (a.level < b.level) end)
    local nxt = unmaxed[1]
    local spend = Util.spendableCash(st, true)
    local mainNpcVal = 0
    if type(st.holdings) == "table" then
        for _, h in ipairs(st.holdings) do
            if type(h) == "table" and h.kind == "npc" and (tonumber(h.shares) or 0) > 0 then
                mainNpcVal = mainNpcVal + math.max(0, tonumber(h.value) or 0)
            end
        end
    end
    local mainLiquid = spend + mainNpcVal
    local endgameFocus = (not Settings.AutoSellEmpire) or (Settings.AutoSellEmpireMode == "Max24")

    -- Check Mega cooldown BEFORE liquidating NPC stocks so we NEVER churn 0.5% fee during cooldown!
    if not Util.cdReady("Mega") then
        State.MainNeedsMegaCash = endgameFocus and (mainLiquid >= nxt.cost * 0.65)
        State.MainNextMegaCost = State.MainNeedsMegaCash and nxt.cost or 0
        return
    end

    if nxt.cost > spend and Settings.StockParkSavings and type(Market.liquidateForGoal) == "function" then
        if Market.liquidateForGoal(st, nxt.cost, "Megaproject " .. nxt.name) then
            st = Util.freshState() or st
            spend = Util.spendableCash(st, true)
        end
    end

    if nxt.cost > spend then
        State.MainNeedsMegaCash = endgameFocus and (mainLiquid >= nxt.cost * 0.65)
        State.MainNextMegaCost = State.MainNeedsMegaCash and nxt.cost or 0
        Util.setActivity(string.format("Kumpul Megaproject %s (%s / %s)", nxt.name, Util.money(mainLiquid), Util.money(nxt.cost)))
        return
    end

    State.MainNeedsMegaCash, State.MainNextMegaCost = false, 0
    Util.setCooldown("Mega", 6)
    local ok, err, newLv = Util.invoke("BuildMegaproject", nxt.id)
    if ok == true then
        Util.trackSpend(st, nxt.cost, true)
        Util.log(string.format("Megaproject %s Lv %d (%s)", nxt.name, tonumber(newLv) or (nxt.level + 1), Util.money(nxt.cost)))
    else
        Util.setCooldown("Mega", 18)
        if err then Util.log("BuildMegaproject: " .. tostring(err)) end
    end
end

function Engine.sellEmpire(st)
    if State.Paused or (not Settings.AutoSellEmpire and not Settings.AutoRaceReset) or type(st) ~= "table" or st.isSub == true then return false end
    local eg = type(st.endgame) == "table" and st.endgame or nil
    local leg = (eg and type(eg.legacy) == "table") and eg.legacy or nil
    if not leg then return false end

    local curPts = math.floor(tonumber(leg.points) or 0)
    local capPts = math.min(tonumber(GameData.Endgame.LEGACY_MAX) or 100, math.max(1, math.floor(tonumber(Settings.LegacyTargetPts) or 100)))

    -- Auto-switch cleanly to FULL QUANT SAHAM (Endgame, 100% No Debt) when Legacy cap is reached!
    if leg.maxed == true or curPts >= capPts then
        if Settings.AutoSellEmpire and Settings.AutoSwitchEndgameAtCap then
            local function setOpt(k, v)
                Settings[k] = v
                if Controls[k] and type(Controls[k].set) == "function" then pcall(Controls[k].set, v, false) end
            end
            setOpt("AutoSellEmpire", false)
            setOpt("AutoRaceReset", false)
            setOpt("AutoSellEmpireMode", "Max24")
            setOpt("AutoRepayLoan", true)
            setOpt("AutoMegaproject", true)
            setOpt("AutoStocks", true)
            setOpt("StockUseCurve", true)
            setOpt("StockParkSavings", true)
            setOpt("StockIdleSweep", true)
            setOpt("SubAutoStocks", true)
            setOpt("StockAllocPct", 0.95)
            setOpt("StockMinProfitPct", 0.025)
            setOpt("AutoSynergyDeals", true)
            State.MainNeedsMegaCash = false
            State.MainNextMegaCost = 0
            State.ActivePreset = "Preset 2: 📈 Endgame Full Quant Saham (No Legacy Farm)"
            if type(UI.syncPresetDropdown) == "function" then pcall(UI.syncPresetDropdown, State.ActivePreset) end
            Util.log(string.format("🏆 LEGACY %d/%d TERCAPAI! Auto-Switch -> FULL MAIN SAHAM QUANT (No Debt · 95%% 7x Compounding)!", curPts, capPts))
            ConfigStore.scheduleSave()
        end
        return false
    end

    if leg.canSell ~= true then return false end
    local earn = math.floor(tonumber(leg.earn) or 0)
    if earn < 1 then return false end

    local ready = false
    if Settings.AutoRaceReset then
        local race = GameData.Extras.RACE or FallbackExtras.RACE
        local origin, wk = tonumber(race.origin) or 345600, math.max(3600, tonumber(race.week) or 604800)
        local nowTs = tonumber(st.now) or os.time()
        local secLeft = (origin + ((math.floor((nowTs - origin) / wk) + 1) * wk)) - nowTs
        if secLeft > 0 and secLeft <= 300 then ready = true end
    end

    if not ready and Settings.AutoSellEmpire then
        local mode = tostring(Settings.AutoSellEmpireMode or "Fast1")
        local rem = capPts - curPts
        if mode == "Fast1" then ready = (earn >= 1)
        elseif mode == "Fast2" then ready = (earn >= math.min(2, rem))
        elseif mode == "Fast3" then ready = (earn >= math.min(3, rem))
        elseif mode == "Max24" then
            local totLv, maxLv = 0, 0
            for _, p in ipairs(type(eg.projects) == "table" and eg.projects or {}) do
                if type(p) == "table" and p.id then
                    local pm = math.max(1, math.floor(tonumber(p.max) or 3))
                    totLv = totLv + math.clamp(math.floor(tonumber(p.level) or 0), 0, pm)
                    maxLv = maxLv + pm
                end
            end
            ready = (maxLv > 0 and totLv >= maxLv and type(eg.building) ~= "table")
        end
    end

    if not ready or Util.onCooldown("SellEmpire", 5) then return false end
    local prev = State.LastStateAt
    local ok, err, ptsE, ptsT = Util.invoke("SellEmpire")
    if ok == true then
        Util.resetRunTrackers()
        Util.log(string.format("Prestige SellEmpire! +%d -> %d/%d Legacy", math.floor(tonumber(ptsE) or earn), math.floor(tonumber(ptsT) or (curPts + earn)), capPts))
        Util.waitState(prev, 1.0)
        return true
    end
    Util.setCooldown("SellEmpire", 15)
    if err then Util.log("SellEmpire: " .. tostring(err)) end
    return false
end

-- ============================================================================
-- 8. STOCK MARKET ENGINE (EXACT NPC PRICE CURVE + SAVINGS PARK + WHITELIST)
-- ============================================================================
do
    local phaseCache = {}
    local npcBySym = {}
    for _, s in ipairs(GameData.Config.NPC_STOCKS or FallbackConfig.NPC_STOCKS) do
        if type(s) == "table" and s.sym then npcBySym[s.sym] = s end
    end

    local function getPhases(sym)
        local p = phaseCache[sym]
        if not p then
            local h = 5381
            for i = 1, #sym do h = (h * 33 + string.byte(sym, i)) % 4294967296 end
            p = {
                (h % 1000) / 1000 * 6.283185307179586,
                (math.floor(h / 1000) % 1000) / 1000 * 6.283185307179586,
                (math.floor(h / 1000000) % 1000) / 1000 * 6.283185307179586,
                h % 65521,
            }
            phaseCache[sym] = p
        end
        return p
    end

    local function hash01(ix, seed)
        local v = (ix * 73856093 + seed * 19349663) % 4294967296
        v = bit32.bxor(v, bit32.rshift(v, 16))
        local lo = v % 65536
        v = (lo * 73244475 + ((v - lo) / 65536) * 73244475 % 65536 * 65536) % 4294967296
        v = bit32.bxor(v, bit32.rshift(v, 16))
        lo = v % 65536
        v = (lo * 73244475 + ((v - lo) / 65536) * 73244475 % 65536 * 65536) % 4294967296
        return bit32.bxor(v, bit32.rshift(v, 16)) / 4294967296
    end

    local function npcPriceAt(def, mTick)
        local ph = getPhases(def.sym)
        local wave = math.sin(mTick / 97 + ph[1]) * 0.6
            + math.sin(mTick / 23 + ph[2]) * 0.3
            + math.sin(mTick / 5.3 + ph[3]) * 0.1
        local nPos = mTick / 3
        local nIdx = math.floor(nPos)
        local f = nPos - nIdx
        f = f * f * (3 - 2 * f)
        local n0 = hash01(nIdx, ph[4]) * 2 - 1
        local n1 = hash01(nIdx + 1, ph[4]) * 2 - 1
        local signal = wave + (n0 + (n1 - n0) * f) * 0.25
        return def.base * math.exp(def.vol * 1.6 * signal)
    end

    function Market.currentMarketTick()
        local epoch = tonumber(GameData.Config.MARKET_EPOCH) or 1760000000
        local tickSec = tonumber(GameData.Config.TICK_SECONDS) or 30
        return (Util.serverNow() - epoch) / tickSec
    end

    local keyBySym = {}
    local livePriceBySym = {}
    local curveVerified = true
    local seenPlayerCap = {}

    local function symFromKey(k, explicitSym)
        if type(explicitSym) == "string" and explicitSym ~= "" then return explicitSym end
        if type(k) ~= "string" then return "" end
        local stripped = k:match("^npc:(.+)$")
        return stripped or k
    end

    local function trimStr(v)
        return (tostring(v or ""):gsub("^%s+", ""):gsub("%s+$", ""))
    end

    local function extractKeyUid(s)
        if type(s) ~= "table" then return "" end
        for _, fld in ipairs({ "userId", "ownerId", "playerId", "uid" }) do
            local val = trimStr(s[fld])
            if val ~= "" and val:match("^%d+$") then return val end
        end
        local k = trimStr(s.key or s.id)
        if k ~= "" then
            local numAfterColon = k:match("^[^:]+:(%d+)")
            if numAfterColon and #numAfterColon >= 4 then return numAfterColon end
            local numLead = k:match("^(%d+):")
            if numLead and #numLead >= 4 then return numLead end
            if k:match("^%d+$") and #k >= 4 then return k end
        end
        return ""
    end

    local function resolvePlayerUidByEntry(s)
        if type(s) ~= "table" then return "" end
        local directUid = extractKeyUid(s)
        if directUid ~= "" then return directUid end
        local cands = {}
        for _, fld in ipairs({ "owner", "ownerName", "playerName", "player", "username", "displayName", "name" }) do
            local low = string.lower(trimStr(s[fld]))
            if low ~= "" then cands[low] = true end
        end
        for _, plr in ipairs(Services.Players:GetPlayers()) do
            local pName = string.lower(tostring(plr.Name or ""))
            local pDisp = string.lower(tostring(plr.DisplayName or ""))
            if (pName ~= "" and cands[pName]) or (pDisp ~= "" and cands[pDisp]) then
                return tostring(plr.UserId or "")
            end
        end
        return ""
    end

    function Market.getPermanentToken(s)
        if type(s) ~= "table" then return "", "Key" end
        local uid = resolvePlayerUidByEntry(s)
        if uid ~= "" then return uid, "ID" end
        for _, fld in ipairs({ "owner", "ownerName", "playerName", "player", "username", "displayName" }) do
            local v = trimStr(s[fld])
            if v ~= "" then return v, "Owner" end
        end
        for _, fld in ipairs({ "name", "company" }) do
            local v = trimStr(s[fld])
            if v ~= "" then return v, "Nama" end
        end
        for _, fld in ipairs({ "sym", "ticker" }) do
            local v = trimStr(s[fld])
            if v ~= "" then return v, "Ticker" end
        end
        return trimStr(s.key or s.id), "Key"
    end

    function Market.isSelfMarketEntry(s, st)
        if type(s) ~= "table" then return true end
        if s.mine == true or s.isMine == true then return true end
        local lp = Services.Players.LocalPlayer
        local myUid = tostring((lp and lp.UserId) or "")
        local myName = string.lower(tostring((lp and lp.Name) or ""))
        local myDisp = string.lower(tostring((lp and lp.DisplayName) or ""))
        local keyUid = extractKeyUid(s)
        if myUid ~= "" and keyUid ~= "" and keyUid == myUid then return true end
        if type(st) == "table" then
            local cid = Util.cid(st)
            if s.companyId ~= nil and tostring(s.companyId) == cid then return true end
        end
        for _, fld in ipairs({ "owner", "ownerName", "playerName", "player", "username", "displayName" }) do
            local v = trimStr(s[fld])
            local low = string.lower(v)
            if v ~= "" and ((myUid ~= "" and v == myUid) or (myName ~= "" and low == myName) or (myDisp ~= "" and low == myDisp)) then
                return true
            end
        end
        return false
    end

    function Market.getMinOrderCash(price)
        local p = tonumber(price) or 0
        if p <= 0 then return 100 end
        return math.max(100, math.ceil(p * 1.005))
    end

    function Market.extractPlayerHoldings(st)
        local map, count, totalVal = {}, 0, 0
        if type(st) ~= "table" or type(st.holdings) ~= "table" then return map, 0, 0 end
        for _, h in ipairs(st.holdings) do
            if type(h) == "table" and h.kind ~= "npc" and (tonumber(h.shares) or 0) > 0 then
                local hk = trimStr(h.key or h.id)
                local hSym = trimStr(h.sym)
                local hName = trimStr(h.name)
                local val = tonumber(h.value) or 0
                count = count + 1
                totalVal = totalVal + val
                if hk ~= "" then map[hk] = h; map[string.lower(hk)] = h end
                if hSym ~= "" then map[hSym] = h; map[string.lower(hSym)] = h end
                if hName ~= "" then map[hName] = h; map[string.lower(hName)] = h end
            end
        end
        return map, count, totalVal
    end

    function Market.recordHoldings(st)
        if type(st) ~= "table" or st.hasCompany ~= true then return nil end
        local cid = Util.cid(st)
        if cid == "" then return nil end
        local count, npcCount, playerCount = 0, 0, 0
        local val, cost = 0, 0
        local npcVal, npcCost, playerVal, playerCost = 0, 0, 0, 0
        if type(st.holdings) == "table" then
            for _, h in ipairs(st.holdings) do
                if type(h) == "table" and (tonumber(h.shares) or 0) > 0 then
                    local hv = math.max(0, tonumber(h.value) or 0)
                    local rawC = tonumber(h.cost)
                    local hc = (rawC and rawC > 0) and rawC or hv
                    count = count + 1
                    val = val + hv
                    cost = cost + hc
                    if h.kind == "npc" then
                        npcCount = npcCount + 1
                        npcVal = npcVal + hv
                        npcCost = npcCost + hc
                    else
                        playerCount = playerCount + 1
                        playerVal = playerVal + hv
                        playerCost = playerCost + hc
                    end
                end
            end
        end
        local snap = {
            cid = cid,
            name = tostring(st.name or cid),
            isSub = (st.isSub == true),
            count = count,
            npcCount = npcCount,
            playerCount = playerCount,
            val = val,
            cost = cost,
            unrealized = val - cost,
            npcVal = npcVal,
            npcCost = npcCost,
            playerVal = playerVal,
            playerCost = playerCost,
            cash = math.max(0, tonumber(st.cash) or 0),
            updatedAt = os.clock(),
        }
        State.CompanyHoldings[cid] = snap
        return snap
    end

    function Market.getGroupStockSummary(st)
        if type(st) == "table" then Market.recordHoldings(st) end
        local activeCid = (type(st) == "table") and Util.cid(st) or ""
        local validIds, totalCompanies, groupCash = nil, 0, 0
        local grp = (type(st) == "table" and type(st.group) == "table") and st.group or nil
        if grp and type(grp.companies) == "table" and #grp.companies > 0 then
            validIds = {}
            for _, c in ipairs(grp.companies) do
                if type(c) == "table" and c.id then
                    local cid = tostring(c.id)
                    validIds[cid] = true
                    totalCompanies = totalCompanies + 1
                    if cid == activeCid and type(st) == "table" then
                        groupCash = groupCash + math.max(0, tonumber(st.cash) or 0)
                    else
                        groupCash = groupCash + math.max(0, tonumber(c.cash) or 0)
                    end
                end
            end
            for cid in pairs(State.CompanyHoldings) do
                if not validIds[cid] then State.CompanyHoldings[cid] = nil end
            end
        else
            totalCompanies = (type(st) == "table" and st.hasCompany == true) and 1 or 0
            groupCash = (type(st) == "table") and math.max(0, tonumber(st.cash) or 0) or 0
        end

        local totalCount, npcCount, playerCount = 0, 0, 0
        local totalVal, totalCost = 0, 0
        local npcVal, npcCost, playerVal, playerCost = 0, 0, 0, 0
        local activeWithStocks = 0
        for cid, h in pairs(State.CompanyHoldings) do
            if type(h) == "table" and (not validIds or validIds[cid]) then
                totalCount = totalCount + (h.count or 0)
                npcCount = npcCount + (h.npcCount or 0)
                playerCount = playerCount + (h.playerCount or 0)
                totalVal = totalVal + (h.val or 0)
                totalCost = totalCost + (h.cost or 0)
                npcVal = npcVal + (h.npcVal or 0)
                npcCost = npcCost + (h.npcCost or 0)
                playerVal = playerVal + (h.playerVal or 0)
                playerCost = playerCost + (h.playerCost or 0)
                if (h.count or 0) > 0 then activeWithStocks = activeWithStocks + 1 end
            end
        end

        local unrealized = totalVal - totalCost
        local unrealizedPct = (totalCost > 0) and ((unrealized / totalCost) * 100) or 0
        local realized = tonumber(State.StockRealizedProfit) or 0
        local totalProfit = unrealized + realized
        local totalLiquid = groupCash + totalVal
        local allocUsedPct = (totalLiquid > 0) and ((totalVal / totalLiquid) * 100) or 0

        local targetAllocPct = 0
        if Settings.AutoSweepAllPlayers then
            targetAllocPct = math.clamp(tonumber(Settings.ProxyAllocPct) or 1.00, 0.05, 1.00) * 100
        elseif Settings.AutoStocks then
            if Settings.StockIdleSweep and State.MainMaxed then
                targetAllocPct = 95
            else
                targetAllocPct = math.clamp(tonumber(Settings.StockAllocPct) or 0.55, 0.05, 0.95) * 100
            end
        elseif Settings.AutoBuyProxy then
            targetAllocPct = math.clamp(tonumber(Settings.ProxyAllocPct) or 1.00, 0.05, 1.00) * 100
        end

        return {
            totalCount = totalCount,
            npcCount = npcCount,
            playerCount = playerCount,
            totalVal = totalVal,
            totalCost = totalCost,
            unrealized = unrealized,
            unrealizedPct = unrealizedPct,
            realized = realized,
            tradesSold = tonumber(State.StockTradesSold) or 0,
            totalProfit = totalProfit,
            npcVal = npcVal,
            npcCost = npcCost,
            npcPnL = npcVal - npcCost,
            playerVal = playerVal,
            playerCost = playerCost,
            playerPnL = playerVal - playerCost,
            groupCash = groupCash,
            totalLiquid = totalLiquid,
            allocUsedPct = allocUsedPct,
            targetAllocPct = targetAllocPct,
            activeWithStocks = activeWithStocks,
            totalCompanies = math.max(totalCompanies, activeWithStocks),
            byCid = State.CompanyHoldings,
        }
    end

    function Market.recordTradeEvent(evType, sym, amount, profitDelta, st)
        local refSt = (type(st) == "table" and st) or State.Latest
        if type(refSt) ~= "table" or refSt.hasCompany ~= true then return end
        local stk = Market.getGroupStockSummary(refSt)
        local now = os.clock()
        local ev = tostring(evType or "LIVE")
        if ev == "LIVE" then
            local n = #State.TradeHistory
            if n > 0 then
                if (now - (State.LastChartSampleAt or 0)) < 15 then return end
                local prev = State.TradeHistory[n]
                if math.abs((prev.totalVal or 0) - stk.totalVal) < 1
                    and math.abs((prev.totalCost or 0) - stk.totalCost) < 1
                    and math.abs((prev.cumProfit or 0) - stk.totalProfit) < 1
                    and (now - (prev.ts or 0)) < 45 then
                    return
                end
            elseif stk.totalVal <= 0 and stk.realized == 0 then
                return
            end
            State.LastChartSampleAt = now
        end
        local rec = {
            ev = ev,
            sym = tostring(sym or "-"),
            amt = tonumber(amount) or 0,
            pnl = tonumber(profitDelta) or 0,
            totalVal = stk.totalVal,
            totalCost = stk.totalCost,
            unrealized = stk.unrealized,
            realized = stk.realized,
            cumProfit = stk.totalProfit,
            timeStr = os.date("%H:%M:%S"),
            ts = now,
        }
        table.insert(State.TradeHistory, rec)
        if #State.TradeHistory > 60 then table.remove(State.TradeHistory, 1) end
        if ev == "SELL" then
            if rec.pnl > 0 then State.StockWins = (State.StockWins or 0) + 1 end
            table.insert(State.SellHistory, rec)
            if #State.SellHistory > 40 then table.remove(State.SellHistory, 1) end
        end
    end

    local function parseRawWhitelistList()
        local raw = tostring(Settings.ProxyWhitelist or "")
        local out, seen = {}, {}
        for w in raw:gmatch("[^,;\r\n]+") do
            local clean = trimStr(w)
            local low = string.lower(clean)
            if clean ~= "" and not seen[low] then
                seen[low] = true
                table.insert(out, clean)
            end
        end
        return out
    end

    function Market.parseProxyTokens()
        local rawList = parseRawWhitelistList()
        local tokens, seen = {}, {}
        local function addTok(s)
            local clean = string.lower(trimStr(s))
            if clean ~= "" and not seen[clean] then
                seen[clean] = true
                table.insert(tokens, clean)
            end
        end
        for _, w in ipairs(rawList) do addTok(w) end
        if #tokens == 0 then return tokens, 0 end

        -- Resolve live Roblox Players: matching Username, DisplayName, or UserId
        -- automatically expands to ALL 3 so resets & company renames ALWAYS stay matched!
        local extra = {}
        for _, plr in ipairs(Services.Players:GetPlayers()) do
            local pName = string.lower(tostring(plr.Name or ""))
            local pDisp = string.lower(tostring(plr.DisplayName or ""))
            local pUid = tostring(plr.UserId or "")
            for _, tok in ipairs(tokens) do
                if (pName ~= "" and (pName == tok or pName:find(tok, 1, true)))
                    or (pDisp ~= "" and (pDisp == tok or pDisp:find(tok, 1, true)))
                    or (pUid ~= "" and pUid == tok) then
                    if pUid ~= "" then table.insert(extra, pUid) end
                    if pName ~= "" then table.insert(extra, pName) end
                    if pDisp ~= "" then table.insert(extra, pDisp) end
                    break
                end
            end
        end
        for _, ex in ipairs(extra) do addTok(ex) end
        return tokens, #rawList
    end

    function Market.stockMatchesTokens(s, tokens)
        if type(s) ~= "table" or #tokens == 0 then return false end
        local keyUid = string.lower(extractKeyUid(s))
        local resolvedUid = string.lower(resolvePlayerUidByEntry(s))
        local fields = {
            keyUid,
            resolvedUid,
            string.lower(trimStr(s.name)),
            string.lower(trimStr(s.company)),
            string.lower(trimStr(s.sym)),
            string.lower(trimStr(s.ticker)),
            string.lower(trimStr(s.key)),
            string.lower(trimStr(s.id)),
            string.lower(trimStr(s.owner)),
            string.lower(trimStr(s.ownerName)),
            string.lower(trimStr(s.playerName)),
            string.lower(trimStr(s.player)),
            string.lower(trimStr(s.username)),
            string.lower(trimStr(s.displayName)),
            string.lower(trimStr(s.userId)),
            string.lower(trimStr(s.ownerId)),
            string.lower(trimStr(s.playerId)),
        }
        local kLow = string.lower(trimStr(s.key or s.id))
        local stripped = kLow:match("^[^:]+:(.+)$")
        if stripped and stripped ~= "" then table.insert(fields, stripped) end

        for _, tok in ipairs(tokens) do
            local isPureNum = (tok:match("^%d+$") ~= nil)
            for _, fld in ipairs(fields) do
                if fld ~= "" then
                    if fld == tok then return true end
                    if not isPureNum and #tok >= 2 and fld:find(tok, 1, true) then
                        return true
                    end
                end
            end
        end
        return false
    end

    function Market.getProxySummary(st)
        local _, rawCnt = Market.parseProxyTokens()
        local _, heldCnt, heldVal = Market.extractPlayerHoldings(st or State.Latest)
        return rawCnt, heldCnt, heldVal
    end

    function Market.updateLiveProxyStatus(list)
        if not UI.ProxyStatus or not UI.ProxyStatus.Parent then return end
        list = list or State.CachedMarket or {}
        local tokens, rawCnt = Market.parseProxyTokens()
        local totalPlayers, matchedInfo = 0, {}
        local totalShares = tonumber(GameData.Config.TOTAL_SHARES) or 1e9
        for _, s in ipairs(list) do
            if type(s) == "table" and s.kind ~= "npc" and not Market.isSelfMarketEntry(s, State.Latest) then
                totalPlayers = totalPlayers + 1
                if #tokens > 0 and Market.stockMatchesTokens(s, tokens) then
                    local flPct = ((tonumber(s.floatLeft) or 0) / totalShares) * 100
                    local stTag = (s.unlisted == true) and "Unlisted" or (flPct <= 0.01 and "SoldOut" or string.format("Float %.1f%%", flPct))
                    local onTag = (s.online == true) and "ON" or "OFF"
                    table.insert(matchedInfo, string.format("%s [%s · %s · Cap %s]", tostring(s.name or s.key), onTag, stTag, Util.money(s.cap or 0)))
                end
            end
        end
        local _, heldCnt, heldVal = Market.extractPlayerHoldings(State.Latest)
        local holdTag = (heldCnt > 0) and string.format(" · Pegang %d (%s)", heldCnt, Util.money(heldVal)) or ""
        if #matchedInfo > 0 then
            UI.ProxyStatus.Text = string.format("Live (%d Player · %d Target%s): %s", totalPlayers, rawCnt, holdTag, table.concat(matchedInfo, " | "))
        elseif rawCnt > 0 then
            UI.ProxyStatus.Text = string.format("Live (%d Player · %d Target%s): Menunggu target IPO / reset...", totalPlayers, rawCnt, holdTag)
        else
            UI.ProxyStatus.Text = string.format("Live Market: %d saham player aktif%s — klik kartu di bawah untuk Auto-Follow / Beli Instan!", totalPlayers, holdTag)
        end
    end

    function Market.fetch(force)
        local now = os.clock()
        local ttl = Settings.AutoBuyProxy and 1.5 or 6.0
        if not force and type(State.CachedMarket) == "table" and (now - State.CachedMarketAt) < ttl then
            return State.CachedMarket
        end
        local res = Util.invoke("GetMarket")
        State.CachedMarketAt = now
        if type(res) == "table" then
            local list = type(res.stocks) == "table" and res.stocks or (type(res.list) == "table" and res.list or res)
            local clean = {}
            local tNow = Market.currentMarketTick()
            local modelOk = true
            for _, item in pairs(list) do
                if type(item) == "table" and type(item.key) == "string" and tonumber(item.price) then
                    table.insert(clean, item)
                    if item.kind == "npc" then
                        local sym = symFromKey(item.key, item.sym)
                        if sym ~= "" then
                            keyBySym[sym] = item.key
                            livePriceBySym[sym] = tonumber(item.price) or 0
                            local def = npcBySym[sym]
                            if def and livePriceBySym[sym] > 0 then
                                local pred = npcPriceAt(def, tNow)
                                if math.abs((pred / livePriceBySym[sym]) - 1) > 0.02 then
                                    modelOk = false
                                end
                            end
                        end
                    end
                end
            end
            curveVerified = modelOk
            State.CachedMarket = clean
            pcall(Market.updateLiveProxyStatus, clean)
            return clean
        end
        return State.CachedMarket or {}
    end

    function Market.toggleProxyTarget(item)
        if type(item) ~= "table" or type(item.raw) ~= "table" then return end
        local rawList = parseRawWhitelistList()
        local permTok, permKind = Market.getPermanentToken(item.raw)
        if permTok == "" then permTok = tostring(item.keyStr or "") end
        if permTok == "" then return end

        local wasTargeted = Market.stockMatchesTokens(item.raw, (Market.parseProxyTokens()))
        local newList = {}
        if wasTargeted then
            -- Remove any existing whitelist entry that matches this player stock
            for _, w in ipairs(rawList) do
                local wLow = string.lower(w)
                local testToks = { wLow }
                for _, plr in ipairs(Services.Players:GetPlayers()) do
                    local pn = string.lower(tostring(plr.Name or ""))
                    local pd = string.lower(tostring(plr.DisplayName or ""))
                    local pu = tostring(plr.UserId or "")
                    if (pn ~= "" and (pn == wLow or pn:find(wLow, 1, true)))
                        or (pd ~= "" and (pd == wLow or pd:find(wLow, 1, true)))
                        or (pu ~= "" and pu == wLow) then
                        if pu ~= "" then table.insert(testToks, pu) end
                        if pn ~= "" then table.insert(testToks, pn) end
                        if pd ~= "" then table.insert(testToks, pd) end
                    end
                end
                if not Market.stockMatchesTokens(item.raw, testToks) then
                    table.insert(newList, w)
                end
            end
            Util.log(string.format("[-] Target Player dihapus: %s", tostring(item.displayName or permTok)))
        else
            for _, w in ipairs(rawList) do table.insert(newList, w) end
            table.insert(newList, permTok)
            if not Settings.AutoBuyProxy then
                if Controls.AutoBuyProxy then Controls.AutoBuyProxy.set(true, true) else Settings.AutoBuyProxy = true end
            end
            Util.log(string.format("[✓ AUTO-FOLLOW] %s -> Kunci %s [%s] (Kebal Reset!)", tostring(item.displayName or permTok), permKind, permTok))
        end

        local joined = table.concat(newList, ", ")
        if Controls.ProxyWhitelist then
            Controls.ProxyWhitelist.set(joined, true)
        else
            Settings.ProxyWhitelist = joined
            ConfigStore.scheduleSave()
        end
        pcall(Market.updateLiveProxyStatus, State.CachedMarket)
        if type(Market.refreshProxyPicker) == "function" then
            pcall(Market.refreshProxyPicker, false, true)
        end
        if State.VisualizerOpen and type(Visualizer.refresh) == "function" then
            pcall(Visualizer.refresh, State.Latest)
        end
    end

    function Market.buyProxyInstant(item, btnRef)
        if type(item) ~= "table" then return false end
        local st = Util.freshState()
        if type(st) ~= "table" then
            Util.log("Beli Instan: menunggu state perusahaan...")
            return false
        end
        if st.isSub == true then
            Util.log("Switch ke Main Company dulu untuk beli saham Player!")
            return false
        end
        if item.unlisted or (item.floatLeft ~= nil and item.floatLeft < 1) then
            Util.log("Saham " .. tostring(item.displayName) .. " belum listed / float habis!")
            return false
        end

        local oldTxt = (btnRef and btnRef.Parent) and btnRef.Text or nil
        if btnRef and btnRef.Parent then btnRef.Text = "..." end

        local okBuy = false
        local alloc = math.clamp(tonumber(Settings.ProxyAllocPct) or 0.75, 0.10, 1.00)
        local price = tonumber(item.price) or 0
        local minOrder = Market.getMinOrderCash(price)
        local maxCost = (item.floatLeft and item.floatLeft > 0 and price > 0)
            and math.ceil(item.floatLeft * price * 1.01)
            or math.huge

        local spend = Util.spendableCash(st, false)
        local wantAmt = math.floor(math.min(spend * alloc, maxCost))

        -- Auto-liquidate parked NPC stocks if cash is parked and we need more to buy the player stock!
        if wantAmt < math.min(maxCost, minOrder) and Settings.StockParkSavings and type(Market.liquidateForGoal) == "function" then
            local goalNeed = math.min(maxCost, math.max(minOrder, spend + minOrder))
            if Market.liquidateForGoal(st, goalNeed, "Beli Instan " .. tostring(item.displayName)) then
                st = Util.freshState() or st
                spend = Util.spendableCash(st, false)
                wantAmt = math.floor(math.min(spend * alloc, maxCost))
            end
        end

        if wantAmt < minOrder then
            Util.log(string.format("Kas belum cukup utk %s (butuh min %s, spend %s)", tostring(item.displayName), Util.money(minOrder), Util.money(spend * alloc)))
        else
            local prev = State.LastStateAt
            local ok, err = Util.invoke("BuyShares", item.key, wantAmt)
            if ok == true then
                okBuy = true
                Util.trackSpend(st, wantAmt, false)
                Util.setActivity(string.format("⚡ Beli Instan %s (%s)...", tostring(item.displayName), Util.money(wantAmt)))
                Util.log(string.format("⚡ BELI INSTAN PLAYER: %s (%s @ %s) [HOLD]", tostring(item.displayName), Util.money(wantAmt), Util.sharePrice(price)))
                Util.waitState(prev, 0.50, Util.cid(st))
                pcall(Market.recordTradeEvent, "BUY", tostring(item.displayName or item.sym or "PLY"), wantAmt, 0, State.Latest or st)
                State.CachedMarketAt = 0
                task.delay(0.25, function()
                    if State.Alive and type(Market.refreshProxyPicker) == "function" then
                        pcall(Market.refreshProxyPicker, true, true)
                    end
                end)
            else
                Util.log("Beli Instan gagal (" .. tostring(item.displayName) .. "): " .. tostring(err or "unknown"))
            end
        end

        if btnRef and btnRef.Parent and oldTxt then btnRef.Text = oldTxt end
        return okBuy
    end

    function Market.buyPlayerTargets(st)
        if not Settings.AutoBuyProxy or State.Paused or type(st) ~= "table" or st.isSub == true then return false end
        local tokens = Market.parseProxyTokens()
        if #tokens == 0 then return false end
        if Util.onCooldown("ProxyScan", 1.5) then return false end

        local mkt = Market.fetch(false)
        if type(mkt) ~= "table" or #mkt == 0 then return false end

        local totalShares = tonumber(GameData.Config.TOTAL_SHARES) or 1e9
        local myWorth = math.max(tonumber(st.groupWorth) or 0, tonumber(st.netWorth) or 0)
        local matches = {}
        for _, s in ipairs(mkt) do
            if type(s) == "table" and s.kind ~= "npc" and type(s.key) == "string" and not Market.isSelfMarketEntry(s, st) then
                if Market.stockMatchesTokens(s, tokens) then
                    local cap = tonumber(s.cap) or 0
                    local price = tonumber(s.price) or 0
                    local effCap = (cap > 0) and cap or (price * totalShares)
                    local floatLeft = tonumber(s.floatLeft) or 0
                    local isListed = (s.unlisted ~= true) and (floatLeft >= 1) and (price > 0)
                    local retryKey = "ProxyBuyWait_" .. s.key

                    -- Skip players whose valuation is >= our own worth when ProxySkipBiggerThanSelf is ON
                    if Settings.ProxySkipBiggerThanSelf and myWorth > 0 and effCap >= myWorth then
                        Util.setCooldown(retryKey, 20)
                    else
                        -- Detect fresh reset / new IPO! Clear retry cooldown immediately!
                        local prevCap = seenPlayerCap[s.key]
                        if isListed and (prevCap == nil or (prevCap > 0 and cap > 0 and cap < prevCap * 0.25)) then
                            State.Cooldowns[retryKey] = nil
                            local flPct = (floatLeft / totalShares) * 100
                            Util.log(string.format("🎯 TARGET LIVE / RESET IPO: %s (Cap %s · Float %.1f%%)", tostring(s.name or s.key), Util.money(cap), flPct))
                        end
                        if isListed then
                            seenPlayerCap[s.key] = cap
                            if Util.cdReady(retryKey) then
                                table.insert(matches, {
                                    key = s.key,
                                    name = tostring(s.name or s.key),
                                    price = price,
                                    minOrder = Market.getMinOrderCash(price),
                                    floatLeft = floatLeft,
                                    cap = effCap,
                                    online = (s.online == true),
                                    maxCost = math.ceil(floatLeft * price * 1.01),
                                })
                            end
                        elseif s.unlisted == true then
                            -- Target reset & closed old listing; clear trackers so re-IPO triggers instantly!
                            seenPlayerCap[s.key] = nil
                            State.Cooldowns[retryKey] = nil
                        else
                            Util.setCooldown(retryKey, 15)
                        end
                    end
                end
            end
        end
        if #matches == 0 then return false end

        -- Prioritize online targets and lowest cap (cheapest post-reset IPO!)
        table.sort(matches, function(a, b)
            if a.online ~= b.online then return a.online end
            return a.cap < b.cap
        end)

        local alloc = math.clamp(tonumber(Settings.ProxyAllocPct) or 0.75, 0.10, 1.00)
        local boughtAny = false
        for _, t in ipairs(matches) do
            if State.Paused or not State.Alive then break end
            local spend = Util.spendableCash(st, false)
            local wantAmt = math.floor(math.min(spend * alloc, t.maxCost))

            -- If cash is parked in NPC stocks, liquidate NPC holdings to snipe the target's fresh IPO!
            if wantAmt < math.min(t.maxCost, t.minOrder) and Settings.StockParkSavings and type(Market.liquidateForGoal) == "function" then
                local needGoal = math.min(t.maxCost, math.max(t.minOrder, spend + t.minOrder))
                if Market.liquidateForGoal(st, needGoal, "Proxy IPO " .. t.name) then
                    st = Util.freshState() or st
                    spend = Util.spendableCash(st, false)
                    wantAmt = math.floor(math.min(spend * alloc, t.maxCost))
                end
            end

            if wantAmt >= t.minOrder then
                local prev = State.LastStateAt
                local ok, err = Util.invoke("BuyShares", t.key, wantAmt)
                if ok == true then
                    Util.trackSpend(st, wantAmt, false)
                    boughtAny = true
                    Util.setActivity(string.format("🤝 Auto-Buy Saham %s (%s)...", t.name, Util.money(wantAmt)))
                    Util.log(string.format("🤝 AUTO-BUY PLAYER [HOLD]: %s (%s · Cap %s)", t.name, Util.money(wantAmt), Util.money(t.cap)))
                    st = Util.waitState(prev, 0.45, Util.cid(st)) or st
                    pcall(Market.recordTradeEvent, "BUY", tostring(t.name or t.sym or "PLY"), wantAmt, 0, st)
                    State.CachedMarketAt = 0
                    if type(Market.refreshProxyPicker) == "function" then
                        pcall(Market.refreshProxyPicker, false, true)
                    end
                else
                    Util.setCooldown("ProxyBuyWait_" .. t.key, 8)
                    if err then Util.log("Proxy Buy wait (" .. t.name .. "): " .. tostring(err)) end
                end
            else
                Util.setCooldown("ProxyBuyWait_" .. t.key, 8)
            end
        end
        return boughtAny
    end

    function Market.evaluateNPC(sym)
        local def = npcBySym[sym]
        if not def then return nil end
        local t = Market.currentMarketTick()
        local liveP = livePriceBySym[sym]
        local useModel = Settings.StockUseCurve and curveVerified
        local pNow = (not useModel and liveP and liveP > 0) and liveP or npcPriceAt(def, t)
        local pNext1 = useModel and npcPriceAt(def, t + 1) or pNow
        local pNext4 = useModel and npcPriceAt(def, t + 4) or pNow
        local ratio = pNow / math.max(0.01, def.base)
        local slope1 = (pNext1 - pNow) / math.max(0.01, pNow)
        local slope4 = (pNext4 - pNow) / math.max(0.01, pNow)

        -- 15-tick forward peak search -> exact rate-of-return per tick (ror)
        local peakGain, peakTick = 0, 1
        if useModel then
            for step = 1, 15 do
                local g = (npcPriceAt(def, t + step) - pNow) / math.max(0.01, pNow)
                if g > peakGain then peakGain, peakTick = g, step end
            end
        end
        local ror = peakGain / math.max(1, peakTick)

        return {
            sym = sym, key = keyBySym[sym], price = pNow, base = def.base, ratio = ratio,
            slope1 = slope1, slope4 = slope4, peakGain = peakGain, peakTick = peakTick, ror = ror,
            useModel = useModel,
            score = useModel
                and ((ror * 10.0) + (slope1 * 3.0) + (peakGain * 0.8) + math.max(0, 1 - ratio) * 0.15)
                or (1.5 - ratio),
        }
    end

    local lastSellTick = {}

    -- Checks ONLY symbols currently held by Subsidiaries so we NEVER spam SwitchCompany!
    function Market.anySubHoldingAtPeak()
        if not (Settings.StockUseCurve and curveVerified) then return false end
        for _, tel in pairs(State.SubTelemetry) do
            if type(tel) == "table" and tel.hasNpcHoldings == true and type(tel.heldSyms) == "table" then
                for sym, _ in pairs(tel.heldSyms) do
                    local ev = Market.evaluateNPC(sym)
                    if ev and ev.useModel and ev.slope1 <= -0.001 then
                        return true
                    end
                end
            end
        end
        return false
    end

    -- Fast check: is any NPC stock currently eligible (Layer 1 or Layer 2 anti-idle) to deploy Subsidiary idle cash?
    function Market.hasRisingNPC()
        local dipCap = math.clamp(tonumber(Settings.StockBuyDipPct) or 0.90, 0.60, 1.25)
        for sym, _ in pairs(npcBySym) do
            local ev = Market.evaluateNPC(sym)
            if ev and type(ev.key) == "string" and ev.key ~= "" then
                if ev.useModel then
                    if ev.slope1 >= 0.0006 and ev.peakGain >= 0.0075 then return true end
                elseif ev.ratio <= dipCap then
                    return true
                end
            end
        end
        return false
    end

    -- Profit-First Smart Liquidation (anti-churn cooldown 3s, holds surging stocks 1-2 ticks for peak bonus!)
    function Market.liquidateForGoal(st, goalCost, label, allowLoss)
        if State.Paused or type(st) ~= "table" or type(st.holdings) ~= "table" then return false end
        local cid = Util.cid(st)
        local spend = Util.spendableCash(st, false)
        if spend >= goalCost then return false end
        if Util.onCooldown("Liq_" .. cid, 3.0) then return false end

        local fee = tonumber(GameData.Config.SHARE_FEE) or 0.0025
        local isUrgent = (allowLoss == true) or (label == "Director Reserve")
        local npcHoldings, totalVal = {}, 0
        for _, h in ipairs(st.holdings) do
            if type(h) == "table" and h.kind == "npc" and (tonumber(h.shares) or 0) > 0 then
                local hKey = tostring(h.key or h.id or h.sym or "")
                local sym = symFromKey(hKey, h.sym)
                local v = tonumber(h.value) or 0
                local c = math.max(1, tonumber(h.cost) or 0)
                local netProf = ((v * (1 - fee)) / c) - 1
                local ev = (not isUrgent and sym ~= "") and Market.evaluateNPC(sym) or nil
                local surging = (not isUrgent) and ev and ev.useModel and (ev.slope1 >= 0.005) and (netProf < 0.025)
                if hKey ~= "" and v > 100 and not surging and (allowLoss == true or netProf >= 0.002) then
                    totalVal = totalVal + (v * (1 - fee))
                    table.insert(npcHoldings, { key = hKey, sym = sym, shares = tonumber(h.shares) or 0, value = v, cost = c, netProf = netProf })
                end
            end
        end
        if totalVal <= 0 or (spend + totalVal) < goalCost then return false end

        table.sort(npcHoldings, function(a, b) return a.netProf > b.netProf end)
        local need = goalCost - spend
        local soldAny = false
        for _, h in ipairs(npcHoldings) do
            if need <= 0 or State.Paused or not State.Alive then break end
            local frac = (h.value <= need * 1.10) and 1 or math.clamp(need / h.value, 0.25, 1)
            local sendFrac = (frac >= 0.75) and 1 or ((frac >= 0.38) and 0.5 or 0.25)
            if sendFrac < 1 and math.floor(h.shares * sendFrac) < 1 then sendFrac = 1 end
            local prevSell = State.LastStateAt
            local ok = Util.invoke("SellShares", h.key, sendFrac)
            if ok == true then
                local netGain = (h.value * sendFrac * (1 - fee)) - ((h.cost or h.value) * sendFrac)
                State.StockRealizedProfit = (State.StockRealizedProfit or 0) + netGain
                State.StockTradesSold = (State.StockTradesSold or 0) + 1
                need = need - (h.value * sendFrac * (1 - fee))
                soldAny = true
                Util.log(string.format("Cairkan %s (%.0f%% · %+.1f%%) -> %s", h.sym, sendFrac * 100, h.netProf * 100, tostring(label or "target")))
                st = Util.waitState(prevSell, 0.45, cid) or st
                pcall(Market.recordTradeEvent, "SELL", h.sym, h.value * sendFrac, netGain, st)
                task.wait(0.05)
            end
        end
        return soldAny
    end

    -- Preset 3 / Auto-Borong: Jual 100% SEMUA saham NPC (Main + seluruh Subsidiary) & tarik kas Sub ke Main!
    -- TIDAK PERNAH menyentuh saham player (h.kind ~= "npc").
    function Market.liquidateAllNpcForSweep(st)
        if State.Paused or not State.Alive or type(st) ~= "table" or st.isSub == true then return false, st end
        local mainId = Util.cid(st)
        local fee = tonumber(GameData.Config.SHARE_FEE) or 0.0025
        local changed = false

        -- 1. Jual 100% SEMUA saham NPC di Main (langsung cair jadi kas buat borong saham player!)
        if type(st.holdings) == "table" and Util.cdReady("SweepNpcMain") then
            local soldMain = false
            for _, h in ipairs(st.holdings) do
                if State.Paused or not State.Alive or not Settings.AutoSweepAllPlayers then break end
                if type(h) == "table" and h.kind == "npc" and (tonumber(h.shares) or 0) > 0 then
                    local hKey = tostring(h.key or h.id or h.sym or "")
                    local sym = symFromKey(hKey, h.sym)
                    local val = tonumber(h.value) or 0
                    local cost = math.max(1, tonumber(h.cost) or val)
                    if hKey ~= "" then
                        local prevSell = State.LastStateAt
                        local ok = Util.invoke("SellShares", hKey, 1)
                        if ok == true then
                            local netGain = (val * (1 - fee)) - cost
                            State.StockRealizedProfit = (State.StockRealizedProfit or 0) + netGain
                            State.StockTradesSold = (State.StockTradesSold or 0) + 1
                            soldMain = true
                            changed = true
                            Util.setActivity(string.format("💰 Jual NPC %s (%s) -> kas borong player...", sym, Util.money(val)))
                            Util.log(string.format("💰 [BORONG] Jual SEMUA NPC %s (%s) -> kas buat borong saham player!", sym, Util.money(val)))
                            st = Util.waitState(prevSell, 0.45, mainId) or st
                            pcall(Market.recordTradeEvent, "SELL", sym, val, netGain, st)
                            task.wait(0.05)
                        end
                    end
                end
            end
            Util.setCooldown("SweepNpcMain", soldMain and 2.5 or 6.0)
        end

        -- 2. Jual SEMUA saham NPC di seluruh Subsidiary (Group A-Z) & tarik 98% kas Sub ke Main untuk nabung cepat!
        local grp = type(st.group) == "table" and st.group or nil
        if grp and type(grp.companies) == "table" and Util.cdReady("SweepDrainSubs") then
            local switchedAny = false
            for _, c in ipairs(grp.companies) do
                if State.Paused or not State.Alive or not Settings.AutoSweepAllPlayers then break end
                if type(c) == "table" and c.id and c.isMain ~= true then
                    local subId = tostring(c.id)
                    local subName = tostring(c.name or subId)
                    local ch = State.CompanyHoldings[subId]
                    local tel = State.SubTelemetry[subId]
                    local needsNpcCheck = (not State.SubNpcDrained[subId])
                        or (ch and (ch.npcCount or 0) > 0)
                        or (tel and tel.hasNpcHoldings == true)

                    if needsNpcCheck then
                        local prevSw = State.LastStateAt
                        if Util.invoke("SwitchCompany", subId) == true then
                            switchedAny = true
                            local sSt = Util.waitState(prevSw, 0.70, subId)
                            if type(sSt) == "table" and type(sSt.holdings) == "table" then
                                for _, h in ipairs(sSt.holdings) do
                                    if State.Paused or not State.Alive then break end
                                    if type(h) == "table" and h.kind == "npc" and (tonumber(h.shares) or 0) > 0 then
                                        local hKey = tostring(h.key or h.id or h.sym or "")
                                        local sym = symFromKey(hKey, h.sym)
                                        local val = tonumber(h.value) or 0
                                        local cost = math.max(1, tonumber(h.cost) or val)
                                        if hKey ~= "" then
                                            local prevSell = State.LastStateAt
                                            local ok = Util.invoke("SellShares", hKey, 1)
                                            if ok == true then
                                                local netGain = (val * (1 - fee)) - cost
                                                State.StockRealizedProfit = (State.StockRealizedProfit or 0) + netGain
                                                State.StockTradesSold = (State.StockTradesSold or 0) + 1
                                                changed = true
                                                Util.log(string.format("💰 [BORONG] Jual NPC %s di %s (%s) -> tarik ke Main!", sym, subName, Util.money(val)))
                                                sSt = Util.waitState(prevSell, 0.45, subId) or sSt
                                                pcall(Market.recordTradeEvent, "SELL", sym, val, netGain, sSt)
                                                task.wait(0.05)
                                            end
                                        end
                                    end
                                end
                            end
                            State.SubNpcDrained[subId] = true
                        end
                    end
                end
            end

            if switchedAny then
                local prevBack = State.LastStateAt
                if Util.invoke("SwitchCompany", mainId) == true then
                    st = Util.waitState(prevBack, 0.70, mainId) or st
                end
            end

            -- Tarik 98% kas dari seluruh Subsidiary ke Main agar tabungan borong saham player super cepat!
            local freshGrp = (type(st.group) == "table") and st.group or grp
            if freshGrp and type(freshGrp.companies) == "table" then
                local pulledTotal = 0
                local prevPull = State.LastStateAt
                for _, c in ipairs(freshGrp.companies) do
                    if State.Paused or not State.Alive or not Settings.AutoSweepAllPlayers then break end
                    if type(c) == "table" and c.id and c.isMain ~= true then
                        local subId = tostring(c.id)
                        local subCash = math.floor(tonumber(c.cash) or 0)
                        if subCash >= 25000 then
                            local amt = math.floor(subCash * 0.98)
                            if amt >= 10000 and Util.invoke("TransferCash", subId, mainId, amt) == true then
                                pulledTotal = pulledTotal + amt
                                changed = true
                                task.wait(0.05)
                            end
                        end
                    end
                end
                if pulledTotal > 0 then
                    Util.log(string.format("💰 [BORONG] Tarik kas Subsidiary -> Main: +%s untuk borong player!", Util.money(pulledTotal)))
                    st = Util.waitState(prevPull, 0.45, mainId) or st
                end
            end
            Util.setCooldown("SweepDrainSubs", 18)
        end

        return changed, st
    end

    -- MASTER STOP: Pause semua otomasi + jual 100% SEMUA saham NPC di Main & seluruh Subsidiary (2-pass verifikasi, 0 nyangkut!)
    -- Saham Player (h.kind ~= "npc") tetap aman [HOLD].
    function Market.masterStopSellAll()
        if not State.Alive then return false end
        if State.MasterStopRunning then
            Util.log("⏳ MASTER STOP sedang berjalan, tunggu sebentar...")
            return false
        end

        State.MasterStopRunning = true
        State.Hopping = false
        Util.setPaused(true, "MASTER STOP")
        if type(State.OnMasterStopSync) == "function" then pcall(State.OnMasterStopSync) end
        if type(Visualizer.syncButtons) == "function" then pcall(Visualizer.syncButtons) end
        Util.setActivity("⛔ MASTER STOP: Menjual 100% saham NPC di seluruh perusahaan...")
        Util.log("⛔ MASTER STOP aktif — menghentikan otomasi & menjual semua saham NPC (Main + Group A-Z)...")

        local soldCount, soldValue, playerKept = 0, 0, 0
        local fee = tonumber(GameData.Config.SHARE_FEE) or 0.0025

        local okRun, errRun = pcall(function()
            -- Tunggu sebentar agar remote dari loop utama yang sedang berjalan selesai dulu (anti race-condition)
            task.wait(0.25)

            local st = Util.invoke("GetState")
            if type(st) ~= "table" then st = State.Latest end
            if type(st) ~= "table" or st.hasCompany ~= true then return end
            Market.recordHoldings(st)

            local mainId = Util.cid(st)
            local companies = {}
            local grp = type(st.group) == "table" and st.group or nil
            if grp and type(grp.companies) == "table" and #grp.companies > 0 then
                for _, c in ipairs(grp.companies) do
                    if type(c) == "table" and c.id then
                        local entry = { id = tostring(c.id), name = tostring(c.name or c.id), isMain = (c.isMain == true) }
                        if entry.isMain then
                            mainId = entry.id
                            table.insert(companies, 1, entry)
                        else
                            table.insert(companies, entry)
                        end
                    end
                end
            else
                table.insert(companies, { id = mainId, name = tostring(st.name or "Main"), isMain = (st.isSub ~= true) })
            end

            local curSt = st
            for _, comp in ipairs(companies) do
                if not State.Alive then break end
                if Util.cid(curSt) ~= comp.id then
                    local prevSw = State.LastStateAt
                    if Util.invoke("SwitchCompany", comp.id) == true then
                        local swSt = Util.waitState(prevSw, 0.85, comp.id)
                        if type(swSt) ~= "table" or Util.cid(swSt) ~= comp.id then
                            local fetched = Util.invoke("GetState")
                            if type(fetched) == "table" and Util.cid(fetched) == comp.id then swSt = fetched end
                        end
                        if type(swSt) == "table" and Util.cid(swSt) == comp.id then
                            curSt = swSt
                            Market.recordHoldings(curSt)
                        end
                    end
                end

                if type(curSt) == "table" and Util.cid(curSt) == comp.id then
                    -- 2-pass verifikasi agar dijamin 0 saham NPC nyangkut!
                    for pass = 1, 2 do
                        if not State.Alive then break end
                        local npcList = {}
                        local pCntThisPass = 0
                        if type(curSt.holdings) == "table" then
                            for _, h in ipairs(curSt.holdings) do
                                if type(h) == "table" and (tonumber(h.shares) or 0) > 0 then
                                    if h.kind == "npc" then
                                        table.insert(npcList, h)
                                    elseif pass == 1 then
                                        pCntThisPass = pCntThisPass + 1
                                    end
                                end
                            end
                        end
                        if pass == 1 then playerKept = playerKept + pCntThisPass end
                        if #npcList == 0 then break end

                        for _, h in ipairs(npcList) do
                            if not State.Alive then break end
                            local hKey = tostring(h.key or h.id or h.sym or "")
                            local sym = symFromKey(hKey, h.sym)
                            local val = tonumber(h.value) or 0
                            local cost = math.max(1, tonumber(h.cost) or val)
                            if hKey ~= "" then
                                local prevSell = State.LastStateAt
                                Util.setActivity(string.format("⛔ MASTER STOP: Jual %s di %s (%s)...", sym, comp.name, Util.money(val)))
                                local ok = Util.invoke("SellShares", hKey, 1)
                                if ok == true then
                                    local netGain = (val * (1 - fee)) - cost
                                    State.StockRealizedProfit = (State.StockRealizedProfit or 0) + netGain
                                    State.StockTradesSold = (State.StockTradesSold or 0) + 1
                                    soldCount = soldCount + 1
                                    soldValue = soldValue + val
                                    Util.log(string.format("⛔ [STOP] Jual %s di %s (%s · %s)", sym, comp.name, Util.money(val), (netGain >= 0 and "+" or "") .. Util.money(netGain)))
                                    local afterSt = Util.waitState(prevSell, 0.55, comp.id)
                                    if type(afterSt) == "table" and Util.cid(afterSt) == comp.id then
                                        curSt = afterSt
                                    end
                                    Market.recordHoldings(curSt)
                                    pcall(Market.recordTradeEvent, "SELL", sym, val, netGain, curSt)
                                    task.wait(0.06)
                                end
                            end
                        end

                        -- Refresh state sekali sebelum pass verifikasi kedua
                        local checkSt = Util.invoke("GetState")
                        if type(checkSt) == "table" and Util.cid(checkSt) == comp.id then
                            curSt = checkSt
                            Market.recordHoldings(curSt)
                        end
                    end
                end
            end

            -- Kembalikan ke perusahaan Main dengan rapi
            if State.Alive and mainId ~= "" and Util.cid(curSt) ~= mainId then
                local prevBack = State.LastStateAt
                if Util.invoke("SwitchCompany", mainId) == true then
                    local backSt = Util.waitState(prevBack, 0.85, mainId)
                    if type(backSt) == "table" then curSt = backSt end
                end
            end
            local finalSt = Util.invoke("GetState")
            if type(finalSt) == "table" then
                State.Latest = finalSt
                State.LastStateAt = os.clock()
                Market.recordHoldings(finalSt)
                curSt = finalSt
            end
            if type(UI.refreshTelemetry) == "function" then pcall(UI.refreshTelemetry, curSt) end
            if State.VisualizerOpen and type(Visualizer.refresh) == "function" then pcall(Visualizer.refresh, curSt) end
        end)

        State.MasterStopRunning = false
        if type(State.OnMasterStopSync) == "function" then pcall(State.OnMasterStopSync) end
        if type(Visualizer.syncButtons) == "function" then pcall(Visualizer.syncButtons) end

        if not okRun then
            Util.log("⛔ MASTER STOP error: " .. tostring(errRun))
            return false
        end

        local keepTxt = (playerKept > 0) and string.format(" · 🛡️ %d saham Player tetap aman [HOLD]", playerKept) or ""
        local doneMsg = (soldCount > 0)
            and string.format("⛔ MASTER STOP SELESAI: %d saham NPC terjual (%s) · 0 nyangkut%s · PAUSED!", soldCount, Util.money(soldValue), keepTxt)
            or string.format("⛔ MASTER STOP SELESAI: 0 saham NPC nyangkut (sudah bersih)%s · PAUSED!", keepTxt)
        Util.setActivity(doneMsg)
        Util.log(doneMsg)
        return true
    end

    -- Zero-Loss, Zero-Churn Quant NPC Trader (7x Parallel Curve Compounding)
    function Market.tradeCycle(st)
        if not Settings.AutoStocks or State.Paused or type(st) ~= "table" then return end
        local cid = Util.cid(st)
        if Util.onCooldown("Stocks_" .. cid, 4.5) then return end

        local mkt = Market.fetch(false)
        local holdings = type(st.holdings) == "table" and st.holdings or {}
        local curTick = tonumber(st.tick) or 0
        local fee = tonumber(GameData.Config.SHARE_FEE) or 0.0025
        local minProf = math.max(fee * 2.2, tonumber(Settings.StockMinProfitPct) or 0.03)

        lastSellTick[cid] = lastSellTick[cid] or {}
        local book = lastSellTick[cid]

        -- 2-Layer Anti-Idle Ranking: Layer 1 (rocket >=1.5% peak) + Layer 2 (guaranteed net-profit >0.75% peak so cash never sits idle!)
        local risers, fallbackRisers = {}, {}
        local dipCap = math.clamp(tonumber(Settings.StockBuyDipPct) or 0.90, 0.60, 1.25)
        for sym, _ in pairs(npcBySym) do
            if book[sym] ~= curTick then
                local ev = Market.evaluateNPC(sym)
                if ev and type(ev.key) == "string" and ev.key ~= "" then
                    if ev.useModel then
                        if ev.slope1 >= 0.0018 and ev.peakGain >= 0.015 then
                            table.insert(risers, ev)
                        elseif ev.slope1 >= 0.0006 and ev.peakGain >= 0.0075 then
                            table.insert(fallbackRisers, ev)
                        end
                    elseif ev.ratio <= dipCap then
                        table.insert(risers, ev)
                    end
                end
            end
        end
        table.sort(risers, function(a, b) return a.score > b.score end)
        table.sort(fallbackRisers, function(a, b) return a.score > b.score end)
        local buyPool = (#risers > 0) and risers or fallbackRisers
        local topRiser = buyPool[1]

        -- 1. IRONCLAD ZERO-LOSS SELL: ONLY sell when net profit AFTER sell fee is positive!
        local soldAny = false
        for _, h in ipairs(holdings) do
            if State.Paused or not State.Alive then break end
            if type(h) == "table" and h.kind == "npc" and (tonumber(h.shares) or 0) > 0 then
                local hKey = tostring(h.key or h.id or h.sym or "")
                local sym = symFromKey(hKey, h.sym)
                if hKey ~= "" then
                    local cost = math.max(1, tonumber(h.cost) or 0)
                    local val = tonumber(h.value) or 0
                    local netProf = ((val * (1 - fee)) / cost) - 1
                    local ev = (sym ~= "") and Market.evaluateNPC(sym) or nil
                    local shouldSell, reason = false, "Profit"
                    if ev and ev.useModel then
                        if netProf >= 0.007 and ev.slope1 <= -0.001 then
                            shouldSell, reason = true, "Peak"
                        elseif netProf >= minProf and ev.slope1 <= 0.0005 then
                            shouldSell, reason = true, "Target"
                        elseif topRiser and topRiser.sym ~= sym and netProf >= 0.012 and (topRiser.ror > (ev.ror + 0.010)) then
                            shouldSell, reason = true, "Rotate->" .. topRiser.sym
                        end
                    else
                        if netProf >= minProf then shouldSell, reason = true, "Profit" end
                    end
                    if shouldSell then
                        local prevSell = State.LastStateAt
                        local ok = Util.invoke("SellShares", hKey, 1)
                        if ok == true then
                            local netGain = (val * (1 - fee)) - cost
                            State.StockRealizedProfit = (State.StockRealizedProfit or 0) + netGain
                            State.StockTradesSold = (State.StockTradesSold or 0) + 1
                            soldAny = true
                            book[sym] = curTick
                            Util.log(string.format("SELL %s [%s] (%s · %+.1f%% net)", sym, reason, Util.money(val), netProf * 100))
                            st = Util.waitState(prevSell, 0.45, cid) or st
                            pcall(Market.recordTradeEvent, "SELL", sym, val, netGain, st)
                            task.wait(0.05)
                        end
                    end
                end
            end
        end
        if soldAny then
            st = Util.freshState() or st
        end

        -- 2. Buy Fastest-Rising NPC Stock (98% Saving/Idle Deployment + Concentrated #1 All-In!)
        -- Exclude any stock just sold on this tick to guarantee 0% same-tick sell+rebuy fee churn!
        local activePool = {}
        for _, ev in ipairs(buyPool) do
            if book[ev.sym] ~= curTick then
                table.insert(activePool, ev)
            end
        end
        if #activePool == 0 then return end
        local spend = Util.spendableCash(st, false)
        if spend < 500 then return end

        -- Director Deadline Guard (T-8..T-0): prefer short-peak stocks at T-8..T-2, and NEVER spend DirectorReqCash at T-1..T-0!
        if st.isSub ~= true and Settings.KeepDirectorMood and (State.DirectorReqCash or 0) > 0 then
            local dNext = tonumber(State.DirectorNextIn) or 99
            if dNext <= 1 then
                local needHold = math.max(0, (State.DirectorReqCash or 0) - (State.DirectorCashFloor or 0))
                spend = math.max(0, spend - needHold)
                if spend < 500 then return end
            elseif dNext <= 8 then
                local shortPool = {}
                for _, ev in ipairs(activePool) do
                    if (not ev.useModel) or (tonumber(ev.peakTick) or 99) <= (dNext - 1) then
                        table.insert(shortPool, ev)
                    end
                end
                if #shortPool > 0 then
                    activePool = shortPool
                else
                    spend = math.max(0, spend - (State.DirectorReqCash or 0))
                    if spend < 500 then return end
                end
            end
        end

        local isSaving = (State.SavingFor[cid] ~= nil) or (st.isSub ~= true and State.MainNeedsMegaCash)
        local subTel = (st.isSub == true) and State.SubTelemetry[cid] or nil
        local isMaxedHere = (st.isSub ~= true and State.MainMaxed) or (subTel ~= nil and subTel.isFullyMaxed)
        local baseAlloc = math.clamp(tonumber(Settings.StockAllocPct) or 0.55, 0.05, 0.98)

        local alloc
        if isSaving then
            alloc = Settings.StockParkSavings and math.max(0.98, baseAlloc) or 0
        elseif Settings.StockIdleSweep and isMaxedHere then
            alloc = math.max(0.98, baseAlloc)
        else
            alloc = baseAlloc
        end
        if alloc <= 0 then return end

        local totalBudget = math.floor(spend * alloc)
        if totalBudget < 100 then return end

        -- Concentrated All-In on #1 fastest deterministic riser (only split if #2 is >= 90% as strong!)
        local picks = {}
        if #activePool >= 2 and totalBudget >= 2000 and activePool[2].score >= (activePool[1].score * 0.90) then
            table.insert(picks, { ev = activePool[1], amt = math.floor(totalBudget * 0.65) })
            table.insert(picks, { ev = activePool[2], amt = math.floor(totalBudget * 0.35) })
        else
            table.insert(picks, { ev = activePool[1], amt = totalBudget })
        end

        for _, pk in ipairs(picks) do
            if State.Paused or not State.Alive then break end
            if pk.amt >= Market.getMinOrderCash(pk.ev.price) then
                local prevBuy = State.LastStateAt
                local ok = Util.invoke("BuyShares", pk.ev.key, pk.amt)
                if ok == true then
                    Util.trackSpend(st, pk.amt, false)
                    Util.log(string.format("BUY %s (%s · %s)", pk.ev.sym, Util.money(pk.amt), pk.ev.useModel and string.format("peak +%0.1f%%/%dt", pk.ev.peakGain * 100, pk.ev.peakTick) or string.format("dip %.0f%%", pk.ev.ratio * 100)))
                    st = Util.waitState(prevBuy, 0.40, cid) or st
                    pcall(Market.recordTradeEvent, "BUY", pk.ev.sym, pk.amt, 0, st)
                    task.wait(0.05)
                end
            end
        end
    end
end

-- ============================================================================
-- 8.5 ALL-PLAYER FLOAT SWEEP & ANTI-REPEAT SERVER HOP ENGINE
-- ============================================================================
do
    local visitedMap = {}
    local visitedLoaded = false
    local pendingCandidates = {}
    local VISITED_TTL = 21600 -- 6 jam sebelum JobId lama dibersihkan otomatis
    local VISITED_MAX = 250

    local function httpGetJson(url)
        local reqFn = (type(request) == "function" and request)
            or (type(http_request) == "function" and http_request)
            or (type(http) == "table" and type(http.request) == "function" and http.request)
            or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
            or (type(fluxus) == "table" and type(fluxus.request) == "function" and fluxus.request)
            or nil

        local body, statusCode = nil, 0
        if reqFn then
            local ok, res = pcall(reqFn, { Url = url, Method = "GET", Headers = { ["Accept"] = "application/json" } })
            if ok and type(res) == "table" then
                statusCode = tonumber(res.StatusCode or res.statusCode or 200) or 200
                body = res.Body or res.body
            end
        end
        if type(body) ~= "string" or body == "" then
            local ok, res = pcall(function() return game:HttpGet(url) end)
            if ok and type(res) == "string" and res ~= "" then
                body = res
                statusCode = 200
            end
        end
        if statusCode == 429 then return nil, 429 end
        if type(body) ~= "string" or body == "" then return nil, statusCode end
        local okDec, decoded = pcall(Services.HttpService.JSONDecode, Services.HttpService, body)
        if okDec and type(decoded) == "table" then return decoded, statusCode end
        return nil, statusCode
    end

    local function pruneVisited()
        local nowTs = os.time()
        local entries = {}
        for jid, ts in pairs(visitedMap) do
            local t = tonumber(ts) or 0
            if type(jid) == "string" and jid ~= "" and (nowTs - t) < VISITED_TTL then
                table.insert(entries, { id = jid, ts = t })
            else
                visitedMap[jid] = nil
            end
        end
        if #entries > VISITED_MAX then
            table.sort(entries, function(a, b) return a.ts > b.ts end)
            visitedMap = {}
            for i = 1, VISITED_MAX do
                visitedMap[entries[i].id] = entries[i].ts
            end
        end
    end

    function ServerHop.saveVisited()
        pruneVisited()
        if not ConfigStore.hasFileAPI() then return false end
        local okEnc, encoded = pcall(Services.HttpService.JSONEncode, Services.HttpService, {
            updatedAt = os.time(),
            visited = visitedMap,
        })
        if not okEnc or type(encoded) ~= "string" then return false end
        local okW = pcall(writefile, VISITED_SERVERS_PATH, encoded)
        return okW == true
    end

    function ServerHop.loadVisited()
        if visitedLoaded then return visitedMap end
        visitedLoaded = true
        visitedMap = {}
        if ConfigStore.hasFileAPI() then
            local okEx, exists = pcall(isfile, VISITED_SERVERS_PATH)
            if okEx and exists then
                local okR, raw = pcall(readfile, VISITED_SERVERS_PATH)
                if okR and type(raw) == "string" and raw ~= "" then
                    local okD, data = pcall(Services.HttpService.JSONDecode, Services.HttpService, raw)
                    if okD and type(data) == "table" and type(data.visited) == "table" then
                        for k, v in pairs(data.visited) do
                            if type(k) == "string" and k ~= "" then
                                visitedMap[k] = tonumber(v) or os.time()
                            end
                        end
                    end
                end
            end
        end
        -- Always mark current JobId immediately so we NEVER hop back into this server!
        local curJob = tostring(game.JobId or "")
        if curJob ~= "" then
            visitedMap[curJob] = os.time()
        end
        ServerHop.saveVisited()
        return visitedMap
    end

    function ServerHop.visitedCount()
        ServerHop.loadVisited()
        local n = 0
        for _ in pairs(visitedMap) do n = n + 1 end
        return n
    end

    function ServerHop.resetVisited()
        visitedMap = {}
        visitedLoaded = true
        local curJob = tostring(game.JobId or "")
        if curJob ~= "" then visitedMap[curJob] = os.time() end
        ServerHop.saveVisited()
        Util.log("🔄 Riwayat Server Hop di-reset! Siap keliling semua server baru lagi.")
        ServerHop.updateStatusUI()
    end

    function ServerHop.updateStatusUI(extraMsg)
        local cnt = ServerHop.visitedCount()
        local modeTxt = Settings.AutoSweepAllPlayers and "AKTIF (Borong -> Hop)" or "OFF"
        local msg = extraMsg and tostring(extraMsg)
            or string.format("Mode: %s | Server unik dikunjungi: %d | Diborong di sv ini: %d", modeTxt, cnt, State.SweepBoughtThisServer or 0)
        State.SweepSummary = msg
        if UI.SweepStatus and UI.SweepStatus.Parent then
            UI.SweepStatus.Text = msg
        end
    end

    local function fetchUnvisitedCandidates()
        ServerHop.loadVisited()
        local placeId = tonumber(game.PlaceId) or 135166577352501
        local curJob = tostring(game.JobId or "")
        local activeRooms, fallbackRooms = {}, {}
        local seenId = {}

        local function scanOrder(sortOrder, maxPages)
            local cursor = ""
            for _ = 1, maxPages do
                local url = string.format(
                    "https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100%s",
                    placeId, sortOrder, (cursor ~= "" and ("&cursor=" .. Services.HttpService:UrlEncode(cursor)) or "")
                )
                local data, code = httpGetJson(url)
                if code == 429 then
                    task.wait(2.2)
                    data, code = httpGetJson(url)
                end
                if type(data) ~= "table" or type(data.data) ~= "table" then break end

                for _, srv in ipairs(data.data) do
                    if type(srv) == "table" and type(srv.id) == "string" and srv.id ~= "" then
                        local jid = srv.id
                        local playing = tonumber(srv.playing) or 0
                        local maxP = tonumber(srv.maxPlayers) or 0
                        if jid ~= curJob and not visitedMap[jid] and not seenId[jid] and maxP > 0 and playing < maxP then
                            seenId[jid] = true
                            if playing >= 2 then
                                table.insert(activeRooms, { id = jid, playing = playing, maxPlayers = maxP })
                            elseif playing >= 1 then
                                table.insert(fallbackRooms, { id = jid, playing = playing, maxPlayers = maxP })
                            end
                        end
                    end
                end

                if #activeRooms >= 15 then break end
                if type(data.nextPageCursor) == "string" and data.nextPageCursor ~= "" then
                    cursor = data.nextPageCursor
                    task.wait(0.25)
                else
                    break
                end
            end
        end

        scanOrder("Desc", 4)
        if #activeRooms == 0 and #fallbackRooms == 0 then
            scanOrder("Asc", 2)
        end

        -- Combine: prefer active servers (playing >= 2) shuffled among top candidates so multiple accounts don't collide!
        local pool = (#activeRooms > 0) and activeRooms or fallbackRooms
        for i = #pool, 2, -1 do
            local j = math.random(1, i)
            pool[i], pool[j] = pool[j], pool[i]
        end
        return pool
    end

    local function attemptTeleportCandidate(idx)
        if not State.Alive then State.Hopping = false; return false end
        local ts = Services.TeleportService
        if not ts then
            Util.log("Server Hop gagal: TeleportService tidak tersedia.")
            State.Hopping = false
            return false
        end
        local cand = pendingCandidates[idx]
        if not cand or type(cand.id) ~= "string" then
            Util.log("Server Hop: semua kandidat gagal/penuh, akan coba lagi nanti.")
            State.Hopping = false
            Util.setCooldown("ServerHopRetry", 15)
            ServerHop.updateStatusUI()
            return false
        end

        State.HopAttempts = idx
        local curJob = tostring(game.JobId or "")
        if curJob ~= "" then visitedMap[curJob] = os.time() end
        visitedMap[cand.id] = os.time()
        ServerHop.saveVisited()

        -- Persist settings, write HopPending marker (for autoexec fallback) & queue_on_teleport ONCE per hop!
        if Settings.AutoSweepAllPlayers then
            Settings.SaveConfig = true
            Settings.AutoExecute = true
            if Controls.AutoExecute and type(Controls.AutoExecute.set) == "function" then pcall(Controls.AutoExecute.set, true, false) end
        end
        pcall(ConfigStore.save, UI.Main, true)
        if ConfigStore.hasFileAPI() then
            pcall(function()
                local hopPayload = Services.HttpService:JSONEncode({
                    placeId = tonumber(game.PlaceId) or 135166577352501,
                    ts = os.time(),
                    fromJob = curJob,
                    toJob = cand.id,
                })
                writefile(HOP_PENDING_PATH, hopPayload)
            end)
        end
        if not State.AutoExecQueued then
            pcall(ConfigStore.setupAutoExec, false, true)
        end

        local msg = string.format("🌐 Hopping ke server baru #%d (%d/%d player · %d sv unik)...", idx, cand.playing, cand.maxPlayers, ServerHop.visitedCount())
        Util.setActivity(msg)
        Util.log(msg)
        ServerHop.updateStatusUI(msg)

        local okTp, errTp = pcall(function()
            ts:TeleportToPlaceInstance(game.PlaceId, cand.id, LocalPlayer)
        end)
        if not okTp then
            Util.log("Teleport gagal (" .. tostring(errTp) .. "), coba server berikutnya...")
            task.delay(1.5, function()
                if State.Alive and State.Hopping then
                    attemptTeleportCandidate(idx + 1)
                end
            end)
            return false
        end
        return true
    end

    -- Auto-recover if Roblox rejects teleport (server became full / restricted)
    if Services.TeleportService then
        pcall(function()
            Util.addConn(Services.TeleportService.TeleportInitFailed:Connect(function(plr, tpResult, errMsg)
                if plr ~= LocalPlayer or not State.Hopping or not State.Alive then return end
                Util.log(string.format("Teleport ditolak (%s: %s) -> pindah ke kandidat berikutnya...", tostring(tpResult), tostring(errMsg or "")))
                task.delay(1.8, function()
                    if State.Alive and State.Hopping then
                        if State.HopAttempts < 4 and pendingCandidates[State.HopAttempts + 1] then
                            attemptTeleportCandidate(State.HopAttempts + 1)
                        else
                            State.Hopping = false
                            Util.setCooldown("ServerHopRetry", 12)
                            ServerHop.updateStatusUI()
                        end
                    end
                end)
            end))
        end)
    end

    function ServerHop.hopNow(reason, isManual)
        if not State.Alive then return false end
        if State.Hopping then
            if isManual then Util.log("Server Hop sedang berjalan, tunggu sebentar...") end
            return false
        end
        if not isManual and not Util.cdReady("ServerHopRetry") then return false end

        State.Hopping = true
        State.HopAttempts = 0
        State.AutoExecQueued = false
        local rTxt = tostring(reason or "Manual Hop")
        ServerHop.updateStatusUI("🔍 Mencari server publik baru yang belum dikunjungi (" .. rTxt .. ")...")
        Util.setActivity("🌐 Mencari server publik baru (" .. rTxt .. ")...")

        local pool = fetchUnvisitedCandidates()
        if #pool == 0 then
            -- If every visible public server was already visited, reset history once & re-fetch!
            if ServerHop.visitedCount() > 1 then
                Util.log("🔄 Semua server di daftar sudah dikunjungi! Auto-reset riwayat & scan ulang...")
                ServerHop.resetVisited()
                pool = fetchUnvisitedCandidates()
            end
        end

        if #pool == 0 then
            State.Hopping = false
            Util.setCooldown("ServerHopRetry", 20)
            Util.log("Server Hop: belum menemukan server publik lain yang tersedia (coba lagi 20s).")
            ServerHop.updateStatusUI()
            return false
        end

        pendingCandidates = pool
        return attemptTeleportCandidate(1)
    end

    -- Borong SEMUA saham player lain (< worth sendiri) sampai float = 0, nabung jika kas kurang, lalu WAJIB Server Hop unik!
    function ServerHop.runSweep(st)
        if not Settings.AutoSweepAllPlayers or State.Paused or State.Hopping then return false end
        if type(st) ~= "table" or st.isSub == true then return false end

        -- Step 0 (Preset 3 / Mode Pure Borong): Jual 100% SEMUA saham NPC (Main + Sub) & tarik kas Sub -> dana borong player!
        if not Settings.AutoStocks and type(Market.liquidateAllNpcForSweep) == "function" then
            local didDump, newSt = Market.liquidateAllNpcForSweep(st)
            if type(newSt) == "table" then st = newSt end
            if didDump then
                st = Util.freshState() or st
            end
        end

        if not Util.cdReady("ServerHopRetry") then return false end

        -- Wait 4.5s after joining a new server so GetMarket() populates completely
        local sinceJoin = os.clock() - (State.JoinedServerAt or 0)
        if sinceJoin < 4.5 then
            ServerHop.updateStatusUI(string.format("⏳ Menunggu market server siap (%.0fs)...", math.max(1, math.ceil(4.5 - sinceJoin))))
            return false
        end
        if Util.onCooldown("AllPlayerSweep", 1.8) then return false end

        local mkt = Market.fetch(true)
        if type(mkt) ~= "table" then return false end

        local totalShares = tonumber(GameData.Config.TOTAL_SHARES) or 1e9
        local myWorth = math.max(tonumber(st.groupWorth) or 0, tonumber(st.netWorth) or 0)
        local buyable = {}
        local totalPlayersInServer = 0
        local skippedBigger = 0
        for _, s in ipairs(mkt) do
            if type(s) == "table" and s.kind ~= "npc" and type(s.key) == "string" and not Market.isSelfMarketEntry(s, st) then
                totalPlayersInServer = totalPlayersInServer + 1
                local floatLeft = tonumber(s.floatLeft) or 0
                local price = tonumber(s.price) or 0
                local cap = tonumber(s.cap) or 0
                local effCap = (cap > 0) and cap or (price * totalShares)
                if s.unlisted ~= true and floatLeft >= 1 and price > 0 then
                    if Settings.ProxySkipBiggerThanSelf and myWorth > 0 and effCap >= myWorth then
                        skippedBigger = skippedBigger + 1
                    else
                        table.insert(buyable, {
                            key = s.key,
                            name = tostring(s.name or s.key),
                            price = price,
                            minOrder = Market.getMinOrderCash(price),
                            floatLeft = floatLeft,
                            cap = effCap,
                            online = (s.online == true),
                            maxCost = math.ceil(floatLeft * price * 1.02),
                        })
                    end
                end
            end
        end

        -- Sort: online first, cheapest cap/price first so maximum players are swept clean!
        table.sort(buyable, function(a, b)
            if a.online ~= b.online then return a.online end
            if a.cap ~= b.cap then return a.cap < b.cap end
            return a.price < b.price
        end)

        if #buyable == 0 then
            State.SweepEmptyConfirms = (State.SweepEmptyConfirms or 0) + 1
            local skipTxt = (skippedBigger > 0) and string.format(" · Skip %d >= saham kita", skippedBigger) or ""
            ServerHop.updateStatusUI(string.format("✓ 0 target tersisa (%d player%s) · Konfirmasi %d/2 -> WAJIB SV Hop!", totalPlayersInServer, skipTxt, State.SweepEmptyConfirms))
            if State.SweepEmptyConfirms >= 2 then
                State.SweepEmptyConfirms = 0
                Util.log(string.format("🌐 Semua saham player < saham kita HABIS (%d diborong%s)! WAJIB Server Hop ke server baru...", State.SweepBoughtThisServer or 0, skipTxt))
                ServerHop.hopNow("Semua saham player < saham kita habis", false)
                return true
            end
            return false
        end

        State.SweepEmptyConfirms = 0
        local boughtAny = false
        local cantAffordAll = true
        local totalNeedLeft = 0
        local nextTarget = buyable[1]

        for _, t in ipairs(buyable) do
            if State.Paused or not State.Alive or not Settings.AutoSweepAllPlayers then break end

            -- Sweep this player up to 3 sub-passes until their float hits 0 or cash runs out
            for _ = 1, 3 do
                if State.Paused or not State.Alive then break end
                local spend = Util.spendableCash(st, false)
                local wantAmt = math.floor(math.min(spend, t.maxCost))

                -- If AutoStocks is ON with ParkSavings, liquidate parked NPC stocks to sweep full player float
                if wantAmt < t.maxCost and Settings.StockParkSavings and type(Market.liquidateForGoal) == "function" then
                    if Market.liquidateForGoal(st, t.maxCost, "Borong " .. t.name, true) then
                        st = Util.freshState() or st
                        spend = Util.spendableCash(st, false)
                        wantAmt = math.floor(math.min(spend, t.maxCost))
                    end
                end

                if wantAmt < t.minOrder then
                    break
                end

                cantAffordAll = false
                local prev = State.LastStateAt
                local ok, err = Util.invoke("BuyShares", t.key, wantAmt)
                if ok == true then
                    boughtAny = true
                    State.SweepBoughtThisServer = (State.SweepBoughtThisServer or 0) + 1
                    Util.trackSpend(st, wantAmt, false)
                    Util.setActivity(string.format("🌐 Borong %s (%s) — sisa %d player < saham kita...", t.name, Util.money(wantAmt), #buyable))
                    Util.log(string.format("🌐 BORONG PLAYER [HOLD]: %s (%s · Cap %s)", t.name, Util.money(wantAmt), Util.money(t.cap)))
                    st = Util.waitState(prev, 0.45, Util.cid(st)) or st
                    pcall(Market.recordTradeEvent, "BUY", tostring(t.name or t.sym or "PLY"), wantAmt, 0, st)
                    State.CachedMarketAt = 0
                    -- If we bought >= full maxCost, float for this player should be 0 now
                    if wantAmt >= (t.maxCost * 0.98) then
                        t.maxCost = 0
                        break
                    end
                    t.maxCost = math.max(0, t.maxCost - wantAmt)
                    if t.maxCost < t.minOrder then break end
                else
                    if err then Util.log("Borong skip (" .. t.name .. "): " .. tostring(err)) end
                    break
                end
            end
            totalNeedLeft = totalNeedLeft + math.max(0, t.maxCost or 0)
        end

        if boughtAny then
            if type(Market.refreshProxyPicker) == "function" then
                pcall(Market.refreshProxyPicker, true, true)
            end
            ServerHop.updateStatusUI(string.format("⚡ Baru borong (%d transaksi) · cek sisa float -> WAJIB SV Hop...", State.SweepBoughtThisServer or 0))
            return true
        end

        if cantAffordAll and nextTarget then
            local curSpend = Util.spendableCash(st, false)
            local saveGoal = math.max(nextTarget.minOrder, totalNeedLeft)
            local msg = string.format(
                "💰 NABUNG borong %s (%s / %s · %d target < saham kita) -> lalu WAJIB SV Hop",
                nextTarget.name, Util.money(curSpend), Util.money(saveGoal), #buyable
            )
            Util.setActivity(msg)
            ServerHop.updateStatusUI(msg)
        else
            ServerHop.updateStatusUI()
        end
        return false
    end

    -- Load & mark current server immediately on script boot
    pcall(ServerHop.loadVisited)
end

-- ============================================================================
-- 9. 3 ORIGINAL 1-CLICK QUANT PRESETS (100% NO DEBT · PURE QUANT)
-- ============================================================================
Presets = {
    {
        name = "Preset 1: 👑 Quant 0 -> 100 Legacy -> Full Saham",
        short = "100% NO DEBT: Farm cepat ke 100/100 Legacy + putar uang saham Quant -> mentok 100/100 otomatis switch FULL MAIN SAHAM!",
        desc = "Mode utama 100% bebas utang! Membangun 7 perusahaan (Group A-Z) dengan Zero-Leak Pricing, Early Synergy 5/5 (+25% rev), dan Zero-Loss Quant NPC Trader (55% + 90% parkir tabungan) untuk menembus 100/100 Legacy secepat mungkin. Begitu menyentuh 100/100 Legacy, otomatis berhenti prestige dan langsung switch ke FULL MAIN SAHAM QUANT (95% kas di 7 perusahaan paralel + 24/24 Mega)!",
        values = {
            LoopDelay = 1.2, ReservePct = 0.00,
            AutoCreateCompany = false, AutoDailyGoals = true, AutoFreeRewards = true, BuffStackClubWarp = true, AutoAds = false, AutoDeclineDuel = true, AntiAFK = true,
            AutoBuild = true, AutoBuildMode = "Smart", AutoCoLocate = true, AutoReplaceOld = true, AutoUpgrade = true, AutoPropertyArbitrage = true,
            AutoPricing = true, PriceMode = "Auto",
            AutoContracts = true, SubContractMode = "SafeSurplus", AutoResearch = true,
            AutoBoardroom = true, KeepDirectorMood = true, AutoRivalAction = true,
            AutoBuySubs = true, SubBuyMode = "AcquireAndFound", AutoSynergyDeals = true, SynergyMaxBudgetPct = 0.50,
            AutoFundSubs = true, SubFundMode = "SmartScale", AutoCycleSubs = true,
            AutoRepayLoan = true,
            AutoIPO = false, IPOFloatPct = 0.10, IPOTimingMode = "MaxValuation",
            AutoStocks = true, StockUseCurve = true, StockParkSavings = true, StockIdleSweep = true, SubAutoStocks = true, StockAllocPct = 0.55, StockBuyDipPct = 0.92, StockMinProfitPct = 0.025,
            AutoSweepAllPlayers = false,
            AutoMegaproject = true, AutoSellEmpire = true, AutoSellEmpireMode = "Fast1", LegacyTargetPts = 100, AutoSwitchEndgameAtCap = true, AutoRaceReset = false,
        },
    },
    {
        name = "Preset 2: 📈 Endgame Full Quant Saham (No Legacy Farm)",
        short = "KHUSUS ENDGAME (NO RESET): 100% No Debt · 95% Full Main Saham Quant 7x Paralel + 7 Prsh T6 + 24/24 Mega!",
        desc = "Khusus Endgame tanpa farm Legacy (AutoSellEmpire OFF, portofolio tidak pernah di-reset)! 100% bebas utang. Menggabungkan operasional 7 perusahaan (Group A-Z) T6 Lvl 5 + 5/5 Synergy + 24/24 Megaprojects dengan rotasi saham NPC Quant super agresif (95% alokasi kas di Main + 6 Subsidiary paralel, 0 jual rugi, jual tepat di puncak kurva 15-tick)!",
        values = {
            LoopDelay = 1.2, ReservePct = 0.00,
            AutoCreateCompany = false, AutoDailyGoals = true, AutoFreeRewards = true, BuffStackClubWarp = true, AutoAds = false, AutoDeclineDuel = true, AntiAFK = true,
            AutoBuild = true, AutoBuildMode = "Smart", AutoCoLocate = true, AutoReplaceOld = true, AutoUpgrade = true, AutoPropertyArbitrage = true,
            AutoPricing = true, PriceMode = "Auto",
            AutoContracts = true, SubContractMode = "SafeSurplus", AutoResearch = true,
            AutoBoardroom = true, KeepDirectorMood = true, AutoRivalAction = true,
            AutoBuySubs = true, SubBuyMode = "AcquireAndFound", AutoSynergyDeals = true, SynergyMaxBudgetPct = 0.50,
            AutoFundSubs = true, SubFundMode = "SmartScale", AutoCycleSubs = true,
            AutoRepayLoan = true,
            AutoIPO = false, IPOFloatPct = 0.10, IPOTimingMode = "MaxValuation",
            AutoStocks = true, StockUseCurve = true, StockParkSavings = true, StockIdleSweep = true, SubAutoStocks = true, StockAllocPct = 0.95, StockBuyDipPct = 0.92, StockMinProfitPct = 0.025,
            AutoSweepAllPlayers = false,
            AutoMegaproject = true, AutoSellEmpire = false, AutoSellEmpireMode = "Max24", LegacyTargetPts = 100, AutoSwitchEndgameAtCap = true, AutoRaceReset = false,
        },
    },
    {
        name = "Preset 3: 🌐 Khusus Borong Saham Player Aktif (+ SV Hop)",
        short = "JUAL SEMUA NPC + NABUNG 100%: Borong semua saham player (< saham kita) sampai float 0 -> WAJIB SV Hop unik!",
        desc = "Khusus 100% berburu & borong saham player aktif lintas server! Langsung menjual SEMUA saham NPC (Main + seluruh Subsidiary Group A-Z) & menarik kas Sub ke Main agar 100% dana tunai & tabungan dipakai memborong habis float semua saham player yang lebih kecil dari saham kita (lebih besar otomatis di-skip biar cepat). Jika kas kurang otomatis NABUNG (0 belanja lain), lalu begitu semua target habis WAJIB Server Hop unik ke server baru!",
        values = {
            LoopDelay = 1.2, ReservePct = 0.00,
            AutoCreateCompany = false, AutoDailyGoals = true, AutoFreeRewards = true, BuffStackClubWarp = true, AutoAds = false, AutoDeclineDuel = true, AntiAFK = true,
            AutoBuild = false, AutoBuildMode = "Smart", AutoCoLocate = true, AutoReplaceOld = false, AutoUpgrade = false, AutoPropertyArbitrage = false,
            AutoPricing = true, PriceMode = "Auto",
            AutoContracts = true, SubContractMode = "SafeSurplus", AutoResearch = false,
            AutoBoardroom = true, KeepDirectorMood = false, AutoRivalAction = false,
            AutoBuySubs = false, SubBuyMode = "AcquireAndFound", AutoSynergyDeals = false, SynergyMaxBudgetPct = 0.50,
            AutoFundSubs = false, SubFundMode = "SmartScale", AutoCycleSubs = false,
            AutoRepayLoan = true,
            AutoIPO = false, IPOFloatPct = 0.10, IPOTimingMode = "MaxValuation",
            AutoStocks = false, StockUseCurve = true, StockParkSavings = false, StockIdleSweep = false, SubAutoStocks = false, StockAllocPct = 0.55, StockBuyDipPct = 0.92, StockMinProfitPct = 0.025,
            AutoBuyProxy = true, ProxyAllocPct = 1.00, AutoSweepAllPlayers = true, ProxySkipBiggerThanSelf = true,
            AutoMegaproject = false, AutoSellEmpire = false, AutoSellEmpireMode = "Max24", LegacyTargetPts = 100, AutoSwitchEndgameAtCap = true, AutoRaceReset = false,
            SaveConfig = true, AutoExecute = true,
        },
    },
}

function UI.syncPostChange(changedKey)
    if not Settings.KeepDirectorMood then
        State.DirectorCashFloor = 0
        State.DirectorReqCash = 0
        State.DirectorNextIn = 99
        State.DirectorNoDebt = false
    end
    if not Settings.AutoMegaproject or (Settings.AutoSellEmpire and Settings.AutoSellEmpireMode ~= "Max24") then
        State.MainNeedsMegaCash = false
        State.MainNextMegaCost = 0
    end
    if type(ServerHop.updateStatusUI) == "function" then pcall(ServerHop.updateStatusUI) end
    if type(Visualizer.syncButtons) == "function" then pcall(Visualizer.syncButtons) end
    if State.Latest then
        if type(UI.refreshTelemetry) == "function" then pcall(UI.refreshTelemetry, State.Latest) end
    end
end

function UI.applyPreset(preset)
    if type(preset) ~= "table" or type(preset.values) ~= "table" then return end
    State.IsLoadingConfig = true
    State.SweepEmptyConfirms = 0
    table.clear(State.SubNpcDrained)
    State.ActivePreset = tostring(preset.name or "Custom")
    for k, v in pairs(preset.values) do
        if Settings[k] ~= nil then
            local ctrl = Controls[k]
            if ctrl and type(ctrl.set) == "function" then
                pcall(ctrl.set, v, false)
            else
                Settings[k] = v
            end
        end
    end
    State.IsLoadingConfig = false
    if preset.values.UltraFPS ~= nil then
        Util.applyUltraFPS(Settings.UltraFPS, true)
    end
    pcall(UI.syncPostChange)
    if Settings.AutoExecute then
        pcall(ConfigStore.setupAutoExec, false, true)
    else
        pcall(ConfigStore.updateAutoExecStatusUI)
    end
    if type(UI.syncPresetDropdown) == "function" then pcall(UI.syncPresetDropdown, State.ActivePreset) end
    if type(Visualizer.syncButtons) == "function" then pcall(Visualizer.syncButtons) end
    if preset.openVis == true and type(Visualizer.setOpen) == "function" then
        pcall(Visualizer.setOpen, true)
    elseif State.VisualizerOpen and type(Visualizer.refresh) == "function" then
        pcall(Visualizer.refresh, State.Latest)
    end
    ConfigStore.scheduleSave()
    Util.setActivity("Preset aktif: " .. State.ActivePreset)
    Util.log("Preset diterapkan (1-Klik): " .. State.ActivePreset)
end

-- ============================================================================
-- 10. MODERN RESIZABLE & DRAGGABLE UI + 1-CLICK PRESET CARD
-- ============================================================================
do
    local Theme = {
        Bg       = Color3.fromRGB(18, 20, 26),
        Header   = Color3.fromRGB(24, 27, 36),
        Card     = Color3.fromRGB(26, 30, 40),
        CardDark = Color3.fromRGB(20, 23, 31),
        Stroke   = Color3.fromRGB(54, 60, 78),
        Accent   = Color3.fromRGB(56, 130, 246),
        Green    = Color3.fromRGB(22, 185, 122),
        Amber    = Color3.fromRGB(245, 178, 36),
        Red      = Color3.fromRGB(232, 68, 78),
        Purple   = Color3.fromRGB(168, 112, 245),
        Text     = Color3.fromRGB(238, 242, 248),
        SubText  = Color3.fromRGB(156, 168, 190),
        Muted    = Color3.fromRGB(110, 122, 144),
    }

    local function getGuiParent()
        if type(gethui) == "function" then
            local ok, r = pcall(gethui)
            if ok and r then return r end
        end
        if type(cloneref) == "function" and Services.CoreGui then
            local ok, r = pcall(cloneref, Services.CoreGui)
            if ok and r then return r end
        end
        local okCg = pcall(function() return Services.CoreGui.Name end)
        if okCg and Services.CoreGui then return Services.CoreGui end
        return LocalPlayer:WaitForChild("PlayerGui")
    end

    local function mk(cls, props, parent)
        local obj = Instance.new(cls)
        for k, v in pairs(props or {}) do obj[k] = v end
        if parent then obj.Parent = parent end
        return obj
    end

    local function corner(p, r) return mk("UICorner", { CornerRadius = UDim.new(0, r or 8) }, p) end
    local function stroke(p, c, t) return mk("UIStroke", { Color = c or Theme.Stroke, Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, p) end
    local function pad(p, t, b, l, r)
        return mk("UIPadding", {
            PaddingTop = UDim.new(0, t or 8), PaddingBottom = UDim.new(0, b or t or 8),
            PaddingLeft = UDim.new(0, l or t or 8), PaddingRight = UDim.new(0, r or l or t or 8),
        }, p)
    end

    local guiParent = getGuiParent()
    local oldGui = guiParent:FindFirstChild("NexusCorpHub_UI")
    if oldGui then oldGui:Destroy() end

    local ScreenGui = mk("ScreenGui", {
        Name = "NexusCorpHub_UI", ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 50,
    }, guiParent)
    UI.ScreenGui = ScreenGui

    -- Compute automatic DPI scale (optimized for 1080p, 34" 2K/1440p & 4K monitors!)
    local function computeAutoScale()
        local cam = workspace.CurrentCamera
        local vpY = (cam and cam.ViewportSize.Y) or 1080
        if type(Settings.UIScaleMode) == "number" then
            return math.clamp(Settings.UIScaleMode, 0.85, 2.25)
        end
        if vpY >= 1900 then return 1.90
        elseif vpY >= 1300 then return 1.48
        elseif vpY >= 1000 then return 1.20
        else return 1.02 end
    end

    -- Main Resizable Frame (Centered with AnchorPoint 0.5, 0.5 + Auto-DPI UIScale)
    local Main = mk("Frame", {
        Name = "MainFrame", AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(620, 560),
        Position = UDim2.fromScale(0.5, 0.5),
        BackgroundColor3 = Theme.Bg, BorderSizePixel = 0, ClipsDescendants = true,
    }, ScreenGui)
    corner(Main, 10); stroke(Main, Theme.Stroke, 1.3)
    local MainScale = mk("UIScale", { Scale = computeAutoScale() }, Main)
    UI.Main = Main
    UI.MainScale = MainScale

    -- Draggable + Double-Click (Klik 2x) Minimized Dock Pill
    local DockBtn = mk("TextButton", {
        Name = "MinimizedDock", Visible = false, AutoButtonColor = true,
        Size = UDim2.fromOffset(250, 40), Position = UDim2.new(0, 24, 0.5, -20),
        BackgroundColor3 = Theme.Header, TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold, TextSize = 13, Text = "Serika Engineering · Drag / 2x Klik",
    }, ScreenGui)
    corner(DockBtn, 20); stroke(DockBtn, Theme.Accent, 1.5)
    local DockScale = mk("UIScale", { Scale = computeAutoScale() }, DockBtn)

    function UI.applyScale()
        local sc = computeAutoScale()
        MainScale.Scale = sc
        DockScale.Scale = sc
        if type(Visualizer.applyScale) == "function" then
            pcall(Visualizer.applyScale)
        end
    end

    -- Live viewport resize listener (adapts instantly on monitor/window resize)
    do
        local cam = workspace.CurrentCamera
        if cam then
            Util.addConn(cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
                if State.Alive then pcall(UI.applyScale) end
            end))
        end
    end

    -- Top Bar
    local TopBar = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = Theme.Header, BorderSizePixel = 0,
    }, Main)
    mk("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0 }, TopBar)

    local StatusDot = mk("Frame", {
        Size = UDim2.fromOffset(11, 11), Position = UDim2.fromOffset(12, 15),
        BackgroundColor3 = Theme.Green, BorderSizePixel = 0,
    }, TopBar)
    corner(StatusDot, 6)
    UI.StatusDot = StatusDot

    mk("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -372, 1, 0),
        Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "SERIKA ENGINEERING · v4.0 PURE QUANT (NO DEBT)",
    }, TopBar)

    local TopBtns = mk("Frame", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(344, 28),
    }, TopBar)
    mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 5) }, TopBtns)

    local function topBtn(txt, col, w, cb)
        local b = mk("TextButton", {
            Size = UDim2.fromOffset(w, 28), BackgroundColor3 = col, BorderSizePixel = 0,
            Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.new(1, 1, 1), Text = txt,
        }, TopBtns)
        corner(b, 6)
        Util.addConn(b.Activated:Connect(cb))
        return b
    end

    local MasterStopBtn = topBtn("⛔ MASTER STOP", Color3.fromRGB(205, 42, 58), 114, function()
        task.spawn(Market.masterStopSellAll)
    end)
    UI.MasterStopBtn = MasterStopBtn
    local PauseBtn = topBtn("⏸ PAUSE", Theme.Amber, 76, function() Util.setPaused(not State.Paused, "TopBar") end)
    UI.PauseBtn = PauseBtn
    topBtn("🖥 AFK", Theme.Purple, 60, function() if type(Visualizer.toggle) == "function" then Visualizer.toggle() end end)
    topBtn("—", Theme.Card, 28, function() Main.Visible = false; DockBtn.Visible = true end)
    local CloseBtn = topBtn("✕", Theme.Red, 28, function() end)
    UI.CloseBtn = CloseBtn

    -- Draggable + Double-Click (Klik 2x <= 0.40s tanpa geser) on Minimized Dock Pill
    do
        local dDragging, dMoved, dStartInp, dStartPos = false, false, nil, nil
        local lastClickAt = 0
        Util.addConn(DockBtn.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dDragging, dMoved, dStartInp, dStartPos = true, false, inp.Position, DockBtn.Position
            end
        end))
        Util.addConn(Services.UserInputService.InputChanged:Connect(function(inp)
            if dDragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                local rawD = inp.Position - dStartInp
                if math.abs(rawD.X) > 6 or math.abs(rawD.Y) > 6 then dMoved = true end
                if dMoved then
                    local sc = math.max(0.5, DockScale.Scale)
                    DockBtn.Position = UDim2.new(dStartPos.X.Scale, dStartPos.X.Offset + rawD.X / sc, dStartPos.Y.Scale, dStartPos.Y.Offset + rawD.Y / sc)
                end
            end
        end))
        Util.addConn(Services.UserInputService.InputEnded:Connect(function(inp)
            if dDragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
                dDragging = false
                if not dMoved then
                    local now = os.clock()
                    if (now - lastClickAt) <= 0.40 then
                        lastClickAt = 0
                        DockBtn.Visible = false
                        Main.Visible = true
                    else
                        lastClickAt = now
                    end
                end
            end
        end))
    end

    -- Scale-aware Dragging on TopBar
    do
        local dragging, dragStart, startPos = false, nil, nil
        Util.addConn(TopBar.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragging, dragStart, startPos = true, inp.Position, Main.Position
            end
        end))
        Util.addConn(Services.UserInputService.InputChanged:Connect(function(inp)
            if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                local d = inp.Position - dragStart
                local sc = math.max(0.5, MainScale.Scale)
                Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X / sc, startPos.Y.Scale, startPos.Y.Offset + d.Y / sc)
            end
        end))
        Util.addConn(Services.UserInputService.InputEnded:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end))
    end

    -- Scale-aware Resize Handle (Bottom-Right Corner)
    do
        local ResizeGrip = mk("TextButton", {
            AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -2, 1, -2),
            Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Theme.Muted, Text = "◢", ZIndex = 10,
        }, Main)
        local resizing, rStart, sSize = false, nil, nil
        Util.addConn(ResizeGrip.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                resizing, rStart, sSize = true, inp.Position, Main.Size
            end
        end))
        Util.addConn(Services.UserInputService.InputChanged:Connect(function(inp)
            if resizing and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                local d = inp.Position - rStart
                local sc = math.max(0.5, MainScale.Scale)
                Main.Size = UDim2.fromOffset(math.clamp(sSize.X.Offset + d.X / sc, 460, 960), math.clamp(sSize.Y.Offset + d.Y / sc, 420, 820))
            end
        end))
        Util.addConn(Services.UserInputService.InputEnded:Connect(function(inp)
            if resizing and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
                resizing = false
                ConfigStore.scheduleSave()
            end
        end))
    end

    -- Live Stats Strip (Larger Crisp Typography)
    local StatsBar = mk("Frame", {
        Position = UDim2.fromOffset(0, 42), Size = UDim2.new(1, 0, 0, 48),
        BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0,
    }, Main)
    mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }, StatsBar)
    pad(StatsBar, 6, 6, 12, 12)

    local function statCell(title, col)
        local f = mk("Frame", { Size = UDim2.new(0.25, -5, 1, 0), BackgroundTransparency = 1 }, StatsBar)
        mk("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Muted, TextXAlignment = Enum.TextXAlignment.Left, Text = title }, f)
        local v = mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 15), Size = UDim2.new(1, 0, 0, 20), Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = col, TextXAlignment = Enum.TextXAlignment.Left, Text = "--", TextTruncate = Enum.TextTruncate.AtEnd }, f)
        return v
    end

    UI.CashLbl   = statCell("CASH", Theme.Green)
    UI.WorthLbl  = statCell("GROUP WORTH", Theme.Accent)
    UI.ProfitLbl = statCell("NET / TICK", Theme.Amber)
    UI.TickLbl   = statCell("COMPANY · TICK", Theme.Text)

    -- Tab Bar
    local TabBar = mk("Frame", {
        Position = UDim2.fromOffset(0, 90), Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = Theme.Header, BorderSizePixel = 0,
    }, Main)
    mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4) }, TabBar)
    pad(TabBar, 4, 4, 8, 8)

    local ContentWrap = mk("Frame", {
        Position = UDim2.fromOffset(0, 126), Size = UDim2.new(1, 0, 1, -126),
        BackgroundTransparency = 1,
    }, Main)

    local tabDefs = {
        { id = "Overview", label = "Overview" },
        { id = "Ops",      label = "Operations" },
        { id = "Group",    label = "Group & Board" },
        { id = "Market",   label = "Bank & Market" },
        { id = "System",   label = "System" },
    }
    local tabButtons, tabPages = {}, {}
    local function selectTab(id)
        for tid, page in pairs(tabPages) do
            page.Visible = (tid == id)
            local b = tabButtons[tid]
            if b then
                b.BackgroundColor3 = (tid == id) and Theme.Accent or Theme.Card
                b.TextColor3 = (tid == id) and Color3.new(1, 1, 1) or Theme.SubText
            end
        end
        if id == "Market" and type(Market.refreshProxyPicker) == "function" then
            task.spawn(function() pcall(Market.refreshProxyPicker, true, true) end)
        end
    end

    for _, td in ipairs(tabDefs) do
        local b = mk("TextButton", {
            Size = UDim2.new(1 / #tabDefs, -4, 1, 0), BackgroundColor3 = Theme.Card, BorderSizePixel = 0,
            Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Theme.SubText, Text = td.label,
        }, TabBar)
        corner(b, 6)
        tabButtons[td.id] = b
        local pg = mk("ScrollingFrame", {
            Visible = false, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
            ScrollBarThickness = 5, ScrollBarImageColor3 = Theme.Stroke,
            AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0, 0, 0, 0),
        }, ContentWrap)
        mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 9) }, pg)
        pad(pg, 10, 16, 12, 12)
        tabPages[td.id] = pg
        Util.addConn(b.Activated:Connect(function() selectTab(td.id) end))
    end
    UI.TabPages = tabPages

    -- Reusable Control Builders (Larger Crisp Fonts for 2K/4K Clarity)
    local function addSection(parent, title)
        local c = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Theme.Card, BorderSizePixel = 0 }, parent)
        corner(c, 8); stroke(c, Theme.Stroke, 1)
        pad(c, 10, 10, 12, 12)
        mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 7) }, c)
        mk("TextLabel", {
            LayoutOrder = 0, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18),
            Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Theme.Accent,
            TextXAlignment = Enum.TextXAlignment.Left, Text = string.upper(title),
        }, c)
        return c
    end

    local function addToggle(parent, key, label, desc, onChanged)
        local row = mk("Frame", { Size = UDim2.new(1, 0, 0, desc and 40 or 28), BackgroundTransparency = 1 }, parent)
        mk("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, -64, 0, 18), Font = Enum.Font.GothamSemibold, TextSize = 13, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = label }, row)
        if desc then
            mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, -64, 0, 18), Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Left, Text = desc, TextTruncate = Enum.TextTruncate.AtEnd }, row)
        end
        local btn = mk("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(52, 24),
            BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.new(1, 1, 1),
        }, row)
        corner(btn, 12)

        local function set(val, saveNow)
            Settings[key] = (val == true)
            btn.BackgroundColor3 = Settings[key] and Theme.Green or Color3.fromRGB(58, 64, 80)
            btn.Text = Settings[key] and "ON" or "OFF"
            if onChanged then pcall(onChanged, Settings[key]) end
            if saveNow ~= false then UI.syncPostChange(key); ConfigStore.scheduleSave() end
        end
        Util.addConn(btn.Activated:Connect(function() set(not Settings[key], true) end))
        set(Settings[key], false)
        Controls[key] = { set = set }
        return Controls[key]
    end

    local function addCycle(parent, key, label, options, fmtFn, onChanged)
        local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1 }, parent)
        mk("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, -148, 1, 0), Font = Enum.Font.GothamSemibold, TextSize = 13, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = label }, row)
        local btn = mk("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(142, 24),
            BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0,
            Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Theme.Text,
        }, row)
        corner(btn, 6); stroke(btn, Theme.Stroke, 1)

        local curIdx = 1
        local function set(val, saveNow)
            for i, o in ipairs(options) do
                if o == val or (type(o) == "number" and type(val) == "number" and math.abs(o - val) < 1e-6) then
                    curIdx = i
                    break
                end
            end
            Settings[key] = options[curIdx]
            btn.Text = fmtFn and fmtFn(Settings[key]) or tostring(Settings[key])
            if onChanged then pcall(onChanged, Settings[key]) end
            if saveNow ~= false then UI.syncPostChange(); ConfigStore.scheduleSave() end
        end
        Util.addConn(btn.Activated:Connect(function()
            curIdx = (curIdx % #options) + 1
            set(options[curIdx], true)
        end))
        set(Settings[key], false)
        Controls[key] = { set = set }
        return Controls[key]
    end

    local function addTextInput(parent, key, label, placeholder, onChanged)
        local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1 }, parent)
        mk("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(0.42, 0, 1, 0), Font = Enum.Font.GothamSemibold, TextSize = 12, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = label }, row)
        local box = mk("TextBox", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0.56, 0, 0, 26),
            BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0, ClearTextOnFocus = false,
            Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Theme.Text, PlaceholderColor3 = Theme.Muted,
            PlaceholderText = placeholder or "", Text = tostring(Settings[key] or ""),
        }, row)
        corner(box, 6); stroke(box, Theme.Stroke, 1); pad(box, 2, 2, 8, 8)

        local function set(val, saveNow)
            Settings[key] = tostring(val or "")
            box.Text = Settings[key]
            if onChanged then pcall(onChanged, Settings[key]) end
            if saveNow ~= false then ConfigStore.scheduleSave() end
        end
        Util.addConn(box.FocusLost:Connect(function() set(box.Text, true) end))
        Controls[key] = { set = set }
        return Controls[key]
    end

    local function addButton(parent, label, color, cb)
        local b = mk("TextButton", {
            Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = color or Theme.Accent, BorderSizePixel = 0,
            Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.new(1, 1, 1), Text = label,
        }, parent)
        corner(b, 6)
        Util.addConn(b.Activated:Connect(cb))
        return b
    end

    -- ========================================================================
    -- TAB 1: CUSTOM PRESET WIZARD (8 LANGKAH · SEMUA MESIN) + PRESET DROPDOWN
    -- ========================================================================
    local PgOv = tabPages.Overview

    local function buildCustomPresetWizard(parent)
        local WIZ_STEPS = {
            {
                tag = "Unit",
                title = "1/8 · Bangun & Upgrade Unit (Operations)",
                q = "Bagaimana mesin harus menangani pembangunan & upgrade unit (Factory/Retail/Properti)?",
                opts = {
                    {
                        label = "🏗️ Full Smart Build + Upgrade T6 + Arbitrase",
                        sub = "Otomatis bangun unit terbaik, co-locate, ganti tier lama, upgrade sampai Lv5 & arbitrase properti.",
                        tag = "Unit Full T6",
                        vals = { AutoBuild = true, AutoBuildMode = "Smart", AutoCoLocate = true, AutoReplaceOld = true, AutoUpgrade = true, AutoPropertyArbitrage = true },
                    },
                    {
                        label = "⬆️ Upgrade & Co-Locate Saja (No Unit Baru)",
                        sub = "Hanya meng-upgrade unit yang sudah ada & co-locate, tidak belanja bangun unit baru.",
                        tag = "Upgrade Saja",
                        vals = { AutoBuild = false, AutoBuildMode = "Smart", AutoCoLocate = true, AutoReplaceOld = false, AutoUpgrade = true, AutoPropertyArbitrage = false },
                    },
                    {
                        label = "💰 Matikan Semua Belanja Unit (Hemat Kas 100%)",
                        sub = "0 belanja unit/upgrade/properti agar seluruh kas fokus ditabung atau ke saham.",
                        tag = "Unit OFF",
                        vals = { AutoBuild = false, AutoBuildMode = "Smart", AutoCoLocate = true, AutoReplaceOld = false, AutoUpgrade = false, AutoPropertyArbitrage = false },
                    },
                },
            },
            {
                tag = "Ops",
                title = "2/8 · Harga, Kontrak, R&D & Boardroom",
                q = "Bagaimana otomasi Pricing, Kontrak, Riset R&D, dan Boardroom/Director?",
                opts = {
                    {
                        label = "⚙️ Full Otomatis (Pricing + Kontrak + R&D + Boardroom + Mood + Rival)",
                        sub = "Zero-Leak Pricing, kontrak aman, R&D ROI terbaik, Boardroom, jaga mood Director (T-1) & kalahkan Rival.",
                        tag = "Ops+R&D Full",
                        vals = { AutoPricing = true, PriceMode = "Auto", AutoContracts = true, SubContractMode = "SafeSurplus", AutoResearch = true, AutoBoardroom = true, KeepDirectorMood = true, AutoRivalAction = true },
                    },
                    {
                        label = "💵 Cetak Uang Saja (Tanpa R&D & Tanpa Kunci Kas Mood)",
                        sub = "Tetap atur harga, kontrak & Boardroom buat cetak profit tick, tapi 0 belanja R&D/Rival & kas 100% bebas.",
                        tag = "Cetak Kas",
                        vals = { AutoPricing = true, PriceMode = "Auto", AutoContracts = true, SubContractMode = "SafeSurplus", AutoResearch = false, AutoBoardroom = true, KeepDirectorMood = false, AutoRivalAction = false },
                    },
                    {
                        label = "✋ Manual Semua (OFF)",
                        sub = "Matikan semua otomasi harga, kontrak, R&D, dan Boardroom.",
                        tag = "Ops OFF",
                        vals = { AutoPricing = false, PriceMode = "Auto", AutoContracts = false, SubContractMode = "SafeSurplus", AutoResearch = false, AutoBoardroom = false, KeepDirectorMood = false, AutoRivalAction = false },
                    },
                },
            },
            {
                tag = "Subs",
                title = "3/8 · Subsidiaries (Group A–Z) & Synergy 5/5",
                q = "Bagaimana mesin mengelola 6 Anak Perusahaan (Group A–Z) & Deal Synergy?",
                opts = {
                    {
                        label = "🏢 Full 7 Perusahaan (Group A–Z) + Synergy 5/5 + Fund & Cycle",
                        sub = "Beli/dirikan Group A–Z sampai penuh, kejar Synergy 5/5 (+25% rev), kirim modal & kelola rutin 7 perusahaan.",
                        tag = "7 Prsh+Syn",
                        vals = { AutoBuySubs = true, SubBuyMode = "AcquireAndFound", AutoSynergyDeals = true, SynergyMaxBudgetPct = 0.50, AutoFundSubs = true, SubFundMode = "SmartScale", AutoCycleSubs = true },
                    },
                    {
                        label = "🔄 Kelola Sub yang Ada + Synergy Saja (No Beli/Fund Baru)",
                        sub = "Tidak membeli anak perusahaan baru / tidak transfer modal keluar, hanya kelola Sub yang sudah ada.",
                        tag = "Cycle Sub",
                        vals = { AutoBuySubs = false, SubBuyMode = "AcquireAndFound", AutoSynergyDeals = true, SynergyMaxBudgetPct = 0.50, AutoFundSubs = false, SubFundMode = "SmartScale", AutoCycleSubs = true },
                    },
                    {
                        label = "🚫 Matikan Semua Subsidiary (Fokus Main Saja)",
                        sub = "Tidak beli, tidak kirim modal, dan tidak pindah-pindah ke anak perusahaan.",
                        tag = "Sub OFF",
                        vals = { AutoBuySubs = false, SubBuyMode = "AcquireAndFound", AutoSynergyDeals = false, SynergyMaxBudgetPct = 0.50, AutoFundSubs = false, SubFundMode = "SmartScale", AutoCycleSubs = false },
                    },
                },
            },
            {
                tag = "Bank",
                title = "4/8 · Bank (Zero-Debt), Cadangan Kas & IPO",
                q = "Pengaturan Zero-Debt, persentase cadangan kas, dan GoPublic (IPO)?",
                opts = {
                    {
                        label = "🛡️ 100% Zero-Debt + Private (Cadangan Kas 0%, IPO OFF)",
                        sub = "Auto lunasi sisa utang hingga $0, 100% kas bebas dipakai kerja, perusahaan tetap Private.",
                        tag = "NoDebt 0%",
                        vals = { AutoRepayLoan = true, AutoIPO = false, IPOFloatPct = 0.10, IPOTimingMode = "MaxValuation", ReservePct = 0.00 },
                    },
                    {
                        label = "🔔 Zero-Debt + Auto IPO MaxValuation (Float 10%)",
                        sub = "Otomatis GoPublic (IPO) saat valuasi puncak dengan float 10%, bebas utang & cadangan 0%.",
                        tag = "NoDebt+IPO",
                        vals = { AutoRepayLoan = true, AutoIPO = true, IPOFloatPct = 0.10, IPOTimingMode = "MaxValuation", ReservePct = 0.00 },
                    },
                    {
                        label = "🏦 Zero-Debt + Cadangan Kas Aman 15% (IPO OFF)",
                        sub = "Selalu sisakan 15% kas tunai sebagai bantalan aman & tetap lunasi semua utang.",
                        tag = "Reserve 15%",
                        vals = { AutoRepayLoan = true, AutoIPO = false, IPOFloatPct = 0.10, IPOTimingMode = "MaxValuation", ReservePct = 0.15 },
                    },
                },
            },
            {
                tag = "NPC",
                title = "5/8 · Mesin Saham NPC Quant (Kurva 15-Tick)",
                q = "Mau seberapa agresif bot memutar uang di saham NPC (Zero-Loss Quant)?",
                opts = {
                    {
                        label = "🚀 Full Quant 95–98% · 7 Prsh Paralel (Anti-Idle)",
                        sub = "Putar 95% (98% saat nabung/maxed) ke saham #1 tercepat di Main + 6 Sub, 0 jual rugi, TP tepat di puncak!",
                        tag = "Quant 98%",
                        vals = { AutoStocks = true, StockUseCurve = true, StockParkSavings = true, StockIdleSweep = true, SubAutoStocks = true, StockAllocPct = 0.95, StockBuyDipPct = 0.92, StockMinProfitPct = 0.025 },
                    },
                    {
                        label = "⚖️ Quant Seimbang 55% · 7 Prsh Paralel",
                        sub = "55% muter di saham NPC Quant (98% saat lagi nabung target) + kas tetap mengalir cepat buat bangun.",
                        tag = "Quant 55%",
                        vals = { AutoStocks = true, StockUseCurve = true, StockParkSavings = true, StockIdleSweep = true, SubAutoStocks = true, StockAllocPct = 0.55, StockBuyDipPct = 0.92, StockMinProfitPct = 0.025 },
                    },
                    {
                        label = "🛡️ Quant Santai 35% · Main Saja",
                        sub = "Hanya Main company yang trading saham NPC dengan alokasi 35% (Subsidiary tidak ikut trading).",
                        tag = "Quant 35%",
                        vals = { AutoStocks = true, StockUseCurve = true, StockParkSavings = true, StockIdleSweep = false, SubAutoStocks = false, StockAllocPct = 0.35, StockBuyDipPct = 0.92, StockMinProfitPct = 0.03 },
                    },
                    {
                        label = "🚫 Matikan Saham NPC (0 Trading NPC)",
                        sub = "Tidak beli saham NPC; jika Borong Player ON, semua saham NPC lama otomatis dijual jadi kas tunai.",
                        tag = "NPC OFF",
                        vals = { AutoStocks = false, StockUseCurve = true, StockParkSavings = false, StockIdleSweep = false, SubAutoStocks = false, StockAllocPct = 0.55, StockBuyDipPct = 0.92, StockMinProfitPct = 0.025 },
                    },
                },
            },
            {
                tag = "Player",
                title = "6/8 · Saham Player Aktif & Server Hop",
                q = "Bagaimana strategi kamu terhadap saham Player lain di server?",
                opts = {
                    {
                        label = "🌐 Borong Semua Player (< Saham Kita) + Wajib SV Hop Unik",
                        sub = "Borong habis semua saham player yang lebih kecil dari saham kita (lebih besar di-skip), nabung -> wajib SV Hop unik.",
                        tag = "Borong+Hop",
                        vals = { AutoSweepAllPlayers = true, ProxySkipBiggerThanSelf = true, AutoBuyProxy = true, ProxyAllocPct = 1.00 },
                    },
                    {
                        label = "🔥 Borong SEMUA Player (Tanpa Skip Ukuran) + Wajib SV Hop",
                        sub = "Borong semua saham player yang punya float berapa pun ukurannya, lalu SV Hop unik.",
                        tag = "Borong All",
                        vals = { AutoSweepAllPlayers = true, ProxySkipBiggerThanSelf = false, AutoBuyProxy = true, ProxyAllocPct = 1.00 },
                    },
                    {
                        label = "🎯 Snipe Whitelist Tab 4 Saja (Tanpa SV Hop)",
                        sub = "Hanya snipe 1.5s target player yang kamu pilih manual di Tab 4 (anti-reset, tidak pindah server).",
                        tag = "Snipe Only",
                        vals = { AutoSweepAllPlayers = false, ProxySkipBiggerThanSelf = true, AutoBuyProxy = true, ProxyAllocPct = 1.00 },
                    },
                    {
                        label = "❌ Matikan Semua Saham Player",
                        sub = "Tidak membeli saham player lain dan tidak Server Hop.",
                        tag = "Player OFF",
                        vals = { AutoSweepAllPlayers = false, ProxySkipBiggerThanSelf = true, AutoBuyProxy = false, ProxyAllocPct = 0.75 },
                    },
                },
            },
            {
                tag = "Endgame",
                title = "7/8 · Endgame Megaprojects & Legacy Prestige",
                q = "Apakah mau bangun Megaprojects dan/atau Farm Reset Legacy (SellEmpire)?",
                opts = {
                    {
                        label = "👑 Farm 0→100 Legacy (Fast1) + Auto-Switch Full Saham + Mega",
                        sub = "Prestige cepat ke 100/100 Legacy, begitu mentok otomatis berhenti reset & pindah Full Quant Saham!",
                        tag = "Farm Legacy",
                        vals = { AutoMegaproject = true, AutoSellEmpire = true, AutoSellEmpireMode = "Fast1", LegacyTargetPts = 100, AutoSwitchEndgameAtCap = true, AutoRaceReset = false },
                    },
                    {
                        label = "🏆 Kejar 24/24 Megaprojects (No Reset / Permanen)",
                        sub = "Bangun 24/24 Megaprojects tanpa pernah reset empire (AutoSellEmpire OFF).",
                        tag = "Mega NoReset",
                        vals = { AutoMegaproject = true, AutoSellEmpire = false, AutoSellEmpireMode = "Max24", LegacyTargetPts = 100, AutoSwitchEndgameAtCap = true, AutoRaceReset = false },
                    },
                    {
                        label = "🚫 Matikan Megaproject & SellEmpire (No Reset · 0 Belanja)",
                        sub = "Tidak bangun Megaproject dan tidak pernah reset empire (cocok untuk nabung / borong player).",
                        tag = "Endgame OFF",
                        vals = { AutoMegaproject = false, AutoSellEmpire = false, AutoSellEmpireMode = "Max24", LegacyTargetPts = 100, AutoSwitchEndgameAtCap = true, AutoRaceReset = false },
                    },
                    {
                        label = "🏁 Farm Legacy + Weekly Race Pre-Reset ON",
                        sub = "Sama seperti Farm 0→100 Legacy ditambah auto reset 5 menit sebelum Weekly Race berakhir.",
                        tag = "Legacy+Race",
                        vals = { AutoMegaproject = true, AutoSellEmpire = true, AutoSellEmpireMode = "Fast1", LegacyTargetPts = 100, AutoSwitchEndgameAtCap = true, AutoRaceReset = true },
                    },
                },
            },
            {
                tag = "AFK",
                title = "8/8 · Freebies, Kecepatan Loop, AFK & Simpan Preset",
                q = "Pilih kecepatan loop & mode AFK, lalu beri nama Preset buatanmu sendiri:",
                opts = {
                    {
                        label = "⚡ Cepat (1.2s) + AFK Layar Hitam (3D OFF + Auto Visualizer)",
                        sub = "Auto Daily/Freebies/Club Warp/Anti-AFK, matikan render 3D & langsung buka Visualizer Fullscreen.",
                        tag = "AFK 1.2s",
                        openVis = true,
                        vals = { LoopDelay = 1.2, AutoCreateCompany = false, AutoDailyGoals = true, AutoFreeRewards = true, BuffStackClubWarp = true, AutoAds = false, AutoDeclineDuel = true, AntiAFK = true, UltraFPS = true },
                    },
                    {
                        label = "⚡ Cepat (1.2s) + Tampilan Normal (3D ON)",
                        sub = "Auto Daily/Freebies/Club Warp/Anti-AFK, tetap tampilkan game 3D normal + panel utama.",
                        tag = "Normal 1.2s",
                        openVis = false,
                        vals = { LoopDelay = 1.2, AutoCreateCompany = false, AutoDailyGoals = true, AutoFreeRewards = true, BuffStackClubWarp = true, AutoAds = false, AutoDeclineDuel = true, AntiAFK = true, UltraFPS = false },
                    },
                    {
                        label = "🐢 Santai / Ping Tinggi (2.5s) + 3D OFF + Anti-AFK",
                        sub = "Loop lebih kalem (2.5s) agar stabil di koneksi lambat/VPS, tetap auto Freebies & 3D OFF.",
                        tag = "Safe 2.5s",
                        openVis = false,
                        vals = { LoopDelay = 2.5, AutoCreateCompany = false, AutoDailyGoals = true, AutoFreeRewards = true, BuffStackClubWarp = true, AutoAds = false, AutoDeclineDuel = true, AntiAFK = true, UltraFPS = true },
                    },
                },
            },
        }

        local totalSteps = #WIZ_STEPS
        local curStep = 1
        local picks = { 1, 1, 1, 1, 1, 4, 2, 2 }
        local isOpen = true

        local WizCard = mk("Frame", {
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.Header, BorderSizePixel = 0,
        }, parent)
        corner(WizCard, 8); stroke(WizCard, Theme.Purple, 1.3); pad(WizCard, 10, 10, 10, 10)
        mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, WizCard)

        local WizHdr = mk("Frame", { LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22) }, WizCard)
        mk("TextLabel", {
            BackgroundTransparency = 1, Size = UDim2.new(1, -92, 1, 0),
            Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Purple,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            Text = "🧙 BUAT PRESET SENDIRI (TANYA-JAWAB SEMUA MESIN)",
        }, WizHdr)
        local FoldBtn = mk("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.fromOffset(84, 22), BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0,
            Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Theme.Text, Text = "▾ Lipat",
        }, WizHdr)
        corner(FoldBtn, 5); stroke(FoldBtn, Theme.Stroke, 1)

        local WizBody = mk("Frame", {
            LayoutOrder = 2, BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        }, WizCard)
        mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, WizBody)

        local ProgBg = mk("Frame", { LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 5), BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0 }, WizBody)
        corner(ProgBg, 3)
        local ProgFill = mk("Frame", { Size = UDim2.fromScale(1 / totalSteps, 1), BackgroundColor3 = Theme.Purple, BorderSizePixel = 0 }, ProgBg)
        corner(ProgFill, 3)

        local StepTitle = mk("TextLabel", {
            LayoutOrder = 2, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16),
            Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Theme.Accent, TextXAlignment = Enum.TextXAlignment.Left, Text = "",
        }, WizBody)
        local StepQ = mk("TextLabel", {
            LayoutOrder = 3, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Theme.Text, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Text = "",
        }, WizBody)

        local OptsWrap = mk("Frame", {
            LayoutOrder = 4, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        }, WizBody)
        mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }, OptsWrap)

        -- 4 pooled answer buttons (zero GC/connection leaks across navigation)
        local optCards = {}
        local renderStepFn = nil
        for i = 1, 4 do
            local btn = mk("TextButton", {
                LayoutOrder = i, Visible = false, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0, Text = "",
            }, OptsWrap)
            corner(btn, 6); local stObj = stroke(btn, Theme.Stroke, 1); pad(btn, 6, 6, 8, 8)
            mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, btn)
            local l1 = mk("TextLabel", { LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 15), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "" }, btn)
            local l2 = mk("TextLabel", { LayoutOrder = 2, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = Theme.SubText, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Text = "" }, btn)
            Util.addConn(btn.Activated:Connect(function()
                picks[curStep] = i
                if renderStepFn then renderStepFn() end
            end))
            optCards[i] = { btn = btn, st = stObj, l1 = l1, l2 = l2 }
        end

        -- Final Step Save Box (Name Input + Live Summary + Conflict Warning)
        local FinalBox = mk("Frame", {
            LayoutOrder = 5, Visible = false, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0,
        }, WizBody)
        corner(FinalBox, 6); stroke(FinalBox, Theme.Green, 1); pad(FinalBox, 7, 7, 9, 9)
        mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5) }, FinalBox)

        mk("TextLabel", {
            LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14),
            Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Theme.Green,
            TextXAlignment = Enum.TextXAlignment.Left, Text = "NAMA PRESET BUATANMU (TERSIMPAN PERMANEN PER AKUN):",
        }, FinalBox)
        local NameInput = mk("TextBox", {
            LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = Theme.Bg, BorderSizePixel = 0,
            Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Text,
            PlaceholderText = "Contoh: Mode Sultan Malam Ku", PlaceholderColor3 = Theme.Muted,
            ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, Text = "",
        }, FinalBox)
        corner(NameInput, 5); stroke(NameInput, Theme.Stroke, 1); pad(NameInput, 0, 0, 8, 8)

        local SummaryLbl = mk("TextLabel", {
            LayoutOrder = 3, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            Font = Enum.Font.Code, TextSize = 10, TextColor3 = Theme.SubText, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Text = "",
        }, FinalBox)
        local WarnLbl = mk("TextLabel", {
            LayoutOrder = 4, Visible = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            Font = Enum.Font.GothamSemibold, TextSize = 10, TextColor3 = Theme.Amber, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Text = "",
        }, FinalBox)

        -- Navigation Bar
        local NavRow = mk("Frame", { LayoutOrder = 6, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28) }, WizBody)
        local BackBtn = mk("TextButton", {
            Position = UDim2.fromScale(0, 0), Size = UDim2.new(0.28, -4, 1, 0), BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0,
            Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Text, Text = "← Kembali",
        }, NavRow)
        corner(BackBtn, 6); stroke(BackBtn, Theme.Stroke, 1)
        local ResetWizBtn = mk("TextButton", {
            Position = UDim2.new(0.28, 2, 0, 0), Size = UDim2.new(0.22, -4, 1, 0), BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0,
            Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.SubText, Text = "↺ Ulangi",
        }, NavRow)
        corner(ResetWizBtn, 6); stroke(ResetWizBtn, Theme.Stroke, 1)
        local NextBtn = mk("TextButton", {
            Position = UDim2.new(0.50, 2, 0, 0), Size = UDim2.new(0.50, -2, 1, 0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0,
            Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.new(1, 1, 1), Text = "Lanjut →",
        }, NavRow)
        corner(NextBtn, 6)

        local function compileWizardPreset()
            local merged = {}
            local tags, descParts = {}, {}
            local openVis = false
            for sIdx, step in ipairs(WIZ_STEPS) do
                local chosenIdx = math.clamp(tonumber(picks[sIdx]) or 1, 1, #step.opts)
                local opt = step.opts[chosenIdx]
                for k, v in pairs(opt.vals) do
                    if Settings[k] ~= nil then merged[k] = v end
                end
                if opt.openVis == true then openVis = true end
                table.insert(tags, opt.tag)
                table.insert(descParts, step.tag .. ": " .. opt.tag)
            end
            local warnMsg = ""
            if merged.AutoSellEmpire == true and (merged.AutoSweepAllPlayers == true or merged.AutoBuyProxy == true) then
                warnMsg = "⚠️ Catatan: SellEmpire ON akan me-reset saham player! Jika ingin simpan saham player permanen, pilih No Reset di Langkah 7."
            elseif merged.AutoSweepAllPlayers == true and merged.AutoStocks == true then
                warnMsg = "ℹ️ Info: Saham NPC & Borong Player sama-sama ON — jika ingin 100% jual semua NPC buat borong player, pilih NPC OFF di Langkah 5."
            end
            local rawName = tostring(NameInput.Text or ""):match("^%s*(.-)%s*$") or ""
            if rawName == "" then
                rawName = string.format("Racikan #%d (%s)", #State.CustomPresets + 1, tags[5] or "Quant")
            end
            local fullName = (rawName:sub(1, 3) == "⭐") and rawName or ("⭐ [CUSTOM] " .. rawName)
            return {
                name = fullName,
                short = table.concat(tags, " · "),
                desc = "Preset buatanmu: " .. table.concat(descParts, " | "),
                openVis = openVis,
                isCustom = true,
                values = merged,
            }, warnMsg, descParts
        end

        local function renderStep()
            local step = WIZ_STEPS[curStep]
            ProgFill.Size = UDim2.fromScale(curStep / totalSteps, 1)
            StepTitle.Text = step.title
            StepQ.Text = step.q
            local sel = math.clamp(tonumber(picks[curStep]) or 1, 1, #step.opts)
            picks[curStep] = sel
            for i = 1, 4 do
                local card = optCards[i]
                local opt = step.opts[i]
                if opt then
                    card.btn.Visible = true
                    card.l1.Text = (sel == i and "● " or "○ ") .. opt.label
                    card.l2.Text = opt.sub
                    card.btn.BackgroundColor3 = (sel == i) and Color3.fromRGB(30, 42, 66) or Theme.CardDark
                    card.st.Color = (sel == i) and Theme.Accent or Theme.Stroke
                    card.l1.TextColor3 = (sel == i) and Color3.new(1, 1, 1) or Theme.Text
                else
                    card.btn.Visible = false
                end
            end
            BackBtn.Visible = (curStep > 1)
            if curStep == totalSteps then
                FinalBox.Visible = true
                local _, warnMsg, descParts = compileWizardPreset()
                SummaryLbl.Text = "Ringkasan 8 Mesin:\n" .. table.concat(descParts, " · ")
                WarnLbl.Visible = (warnMsg ~= "")
                WarnLbl.Text = warnMsg
                NextBtn.BackgroundColor3 = Theme.Green
                NextBtn.Text = "💾 SIMPAN & JALANKAN PRESET"
            else
                FinalBox.Visible = false
                NextBtn.BackgroundColor3 = Theme.Accent
                NextBtn.Text = string.format("Lanjut (%d/%d) →", curStep + 1, totalSteps)
            end
        end
        renderStepFn = renderStep
        renderStep()

        Util.addConn(FoldBtn.Activated:Connect(function()
            isOpen = not isOpen
            WizBody.Visible = isOpen
            FoldBtn.Text = isOpen and "▾ Lipat" or "▸ Buka"
        end))
        Util.addConn(BackBtn.Activated:Connect(function()
            if curStep > 1 then curStep = curStep - 1; renderStep() end
        end))
        Util.addConn(ResetWizBtn.Activated:Connect(function()
            curStep = 1
            picks = { 1, 1, 1, 1, 1, 4, 2, 2 }
            NameInput.Text = ""
            renderStep()
        end))
        Util.addConn(NextBtn.Activated:Connect(function()
            if curStep < totalSteps then
                curStep = curStep + 1
                renderStep()
            else
                local built = compileWizardPreset()
                local replaced = false
                for idx, ex in ipairs(State.CustomPresets) do
                    if ex.name == built.name then
                        State.CustomPresets[idx] = built
                        replaced = true
                        break
                    end
                end
                if not replaced then
                    table.insert(State.CustomPresets, built)
                end
                ConfigStore.saveCustomPresets()
                if type(UI.rebuildPresetDropdown) == "function" then pcall(UI.rebuildPresetDropdown) end
                UI.applyPreset(built)
                NameInput.Text = ""
                Util.log("🧙 Preset Custom disimpan & aktif: " .. built.name)
            end
        end))
    end

    buildCustomPresetWizard(PgOv)

    do
        local PresetCard = mk("Frame", {
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.Header, BorderSizePixel = 0,
        }, PgOv)
        corner(PresetCard, 8); stroke(PresetCard, Theme.Accent, 1.3); pad(PresetCard, 10, 10, 10, 10)
        mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 7) }, PresetCard)

        local PresetHdrLbl = mk("TextLabel", {
            LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16),
            Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Accent,
            TextXAlignment = Enum.TextXAlignment.Left, Text = "1-CLICK STRATEGY PRESETS (3 BAWAAN · 100% NO DEBT)",
        }, PresetCard)

        local selectedIdx = 1
        local DropTrigger = mk("TextButton", {
            LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0, Text = "",
        }, PresetCard)
        corner(DropTrigger, 6); stroke(DropTrigger, Theme.Stroke, 1)

        local SelectedLbl = mk("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -34, 1, 0),
            Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left,
            Text = Presets[1].name, TextTruncate = Enum.TextTruncate.AtEnd,
        }, DropTrigger)
        local ArrowLbl = mk("TextLabel", {
            BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.fromOffset(16, 16), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.SubText, Text = "▼",
        }, DropTrigger)

        local DropList = mk("Frame", {
            LayoutOrder = 3, Visible = false, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.Bg, BorderSizePixel = 0,
        }, PresetCard)
        corner(DropList, 6); stroke(DropList, Theme.Stroke, 1); pad(DropList, 5, 5, 5, 5)
        mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }, DropList)

        local DescBox = mk("Frame", {
            LayoutOrder = 4, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0,
        }, PresetCard)
        corner(DescBox, 6); pad(DescBox, 7, 7, 9, 9)
        local DescLbl = mk("TextLabel", {
            BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Theme.SubText, TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left, Text = Presets[1].desc,
        }, DescBox)

        local ActionRow = mk("Frame", { LayoutOrder = 5, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30) }, PresetCard)
        local ApplyBtn = mk("TextButton", {
            Position = UDim2.fromScale(0, 0), Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Green, BorderSizePixel = 0,
            Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.new(1, 1, 1), Text = "✓ TERAPKAN PRESET INI (1-KLIK)",
        }, ActionRow)
        corner(ApplyBtn, 6)
        local DelCustomBtn = mk("TextButton", {
            Visible = false, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0),
            Size = UDim2.new(0, 78, 1, 0), BackgroundColor3 = Theme.Red, BorderSizePixel = 0,
            Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.new(1, 1, 1), Text = "🗑️ Hapus",
        }, ActionRow)
        corner(DelCustomBtn, 6)

        function UI.getAllPresets()
            local all = {}
            for _, p in ipairs(Presets) do table.insert(all, p) end
            for _, cp in ipairs(State.CustomPresets) do table.insert(all, cp) end
            return all
        end

        local function setSelection(idx)
            local all = UI.getAllPresets()
            selectedIdx = math.clamp(idx, 1, math.max(1, #all))
            local p = all[selectedIdx] or Presets[1]
            SelectedLbl.Text = p.name
            DescLbl.Text = p.desc
            DropList.Visible = false
            ArrowLbl.Text = "▼"
            local isCust = (p.isCustom == true)
            DelCustomBtn.Visible = isCust
            ApplyBtn.Size = isCust and UDim2.new(1, -84, 1, 0) or UDim2.fromScale(1, 1)
        end

        function UI.rebuildPresetDropdown()
            for _, child in ipairs(DropList:GetChildren()) do
                if child:IsA("TextButton") then child:Destroy() end
            end
            local all = UI.getAllPresets()
            PresetHdrLbl.Text = (#State.CustomPresets > 0)
                and string.format("1-CLICK STRATEGY PRESETS (%d BAWAAN + %d CUSTOM KAMU)", #Presets, #State.CustomPresets)
                or "1-CLICK STRATEGY PRESETS (3 BAWAAN · 100% NO DEBT)"
            for idx, p in ipairs(all) do
                local opt = mk("TextButton", {
                    LayoutOrder = idx, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = (p.isCustom == true) and Color3.fromRGB(28, 34, 52) or Theme.Card, BorderSizePixel = 0, Text = "",
                }, DropList)
                corner(opt, 5); pad(opt, 6, 6, 8, 8)
                mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, opt)
                mk("TextLabel", { LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 15), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = (p.isCustom == true) and Theme.Purple or Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = p.name }, opt)
                mk("TextLabel", { LayoutOrder = 2, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = Theme.SubText, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Text = p.short }, opt)
                Util.addConn(opt.Activated:Connect(function() setSelection(idx) end))
            end
            setSelection(selectedIdx)
        end
        UI.rebuildPresetDropdown()

        Util.addConn(DropTrigger.Activated:Connect(function()
            DropList.Visible = not DropList.Visible
            ArrowLbl.Text = DropList.Visible and "▲" or "▼"
        end))
        Util.addConn(ApplyBtn.Activated:Connect(function()
            local all = UI.getAllPresets()
            local chosen = all[selectedIdx]
            if chosen then UI.applyPreset(chosen) end
        end))
        Util.addConn(DelCustomBtn.Activated:Connect(function()
            local all = UI.getAllPresets()
            local chosen = all[selectedIdx]
            if not chosen or chosen.isCustom ~= true then return end
            for i, cp in ipairs(State.CustomPresets) do
                if cp.name == chosen.name then
                    table.remove(State.CustomPresets, i)
                    break
                end
            end
            ConfigStore.saveCustomPresets()
            selectedIdx = 1
            UI.rebuildPresetDropdown()
            Util.log("🗑️ Preset Custom dihapus: " .. tostring(chosen.name))
        end))

        function UI.syncPresetDropdown(name)
            local all = UI.getAllPresets()
            for i, p in ipairs(all) do
                if p.name == name then setSelection(i); return end
            end
        end
    end

    -- Live Status & Rank Progress Card
    do
        local sc = addSection(PgOv, "Live Engine Status & Proyeksi")
        UI.PhaseLbl = mk("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Theme.Accent, TextXAlignment = Enum.TextXAlignment.Left, Text = State.PhaseText }, sc)
        UI.ActivityAction = mk("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 15), Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = State.ActionText, TextTruncate = Enum.TextTruncate.AtEnd }, sc)
        UI.ProgressLbl = mk("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14), Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Left, Text = State.ProgressText, TextTruncate = Enum.TextTruncate.AtEnd }, sc)
        UI.RankLbl = mk("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14), Font = Enum.Font.GothamSemibold, TextSize = 11, TextColor3 = Theme.Amber, TextXAlignment = Enum.TextXAlignment.Left, Text = "Rank: -- · Proyeksi 1 jam: --" }, sc)
        local barBg = mk("Frame", { Size = UDim2.new(1, 0, 0, 6), BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0 }, sc)
        corner(barBg, 3)
        UI.RankFill = mk("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.Green, BorderSizePixel = 0 }, barBg)
        corner(UI.RankFill, 3)
    end

    -- Activity Log Card
    do
        local lc = addSection(PgOv, "Log Aktivitas Terbaru")
        UI.LogLbl = mk("TextLabel", {
            BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            Font = Enum.Font.Code, TextSize = 11, TextColor3 = Theme.SubText,
            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
            TextWrapped = true, Text = "Siap — pilih preset lalu klik Terapkan Preset.",
        }, lc)
    end

    -- ========================================================================
    -- TAB 2: OPERATIONS & CONTRACTS
    -- ========================================================================
    local PgOps = tabPages.Ops
    do
        local s1 = addSection(PgOps, "Auto Build & Upgrade")
        addToggle(s1, "AutoBuild", "Auto Build (Bulk 1-10)", "Bangun pabrik/toko/media/properti sesuai rasio & tier tertinggi")
        addCycle(s1, "AutoBuildMode", "Build Mode", { "Smart", "Custom" })
        addToggle(s1, "AutoCoLocate", "Co-Location Factories", "Pilih region pabrik termurah (0% shipping ke toko lokal)")
        addToggle(s1, "AutoReplaceOld", "Auto Replace Tier Lama", "Ganti unit tier terendah saat slot penuh menuju full T6")
        addToggle(s1, "AutoUpgrade", "Wave Auto Upgrade", "Upgrade massal (UpgradeAll) secara bertahap tanpa buang kas T1")
        addToggle(s1, "AutoPropertyArbitrage", "Property Index Arbitrage", "Jual properti saat capital gain >= 12% & beli di index termurah")

        local s2 = addSection(PgOps, "Custom Build Target (Jika Mode = Custom)")
        addCycle(s2, "SelKind", "Unit Kind", { "factory", "store", "media", "property" })
        addCycle(s2, "SelTier", "Unit Tier", { 1, 2, 3, 4, 5, 6 }, function(v) return "Tier " .. tostring(v) end)
        addCycle(s2, "SelRegion", "Region", { "NA", "EU", "AS", "SA", "ME" })
        addCycle(s2, "SelProd", "Product", { "food", "apparel", "electronics", "furniture", "luxury", "auto", "pharma", "energy" })

        local s3 = addSection(PgOps, "Pricing & Contracts")
        addToggle(s3, "AutoPricing", "Exact Elasticity Auto-Pricing", "Hitung harga optimal per toko + proteksi Rival Price-War")
        addCycle(s3, "PriceMode", "Price Mode", { "Auto", 0.95, 1.00, 1.15, 1.25, 1.40 }, function(v) return type(v) == "number" and string.format("%.0f%%", v * 100) or "Auto Exact" end)
        addToggle(s3, "AutoContracts", "Anti-Penalty Auto Contracts", "Ambil kontrak dari kapasitas surplus nyata & cancel yang rugi")
        addCycle(s3, "SubContractMode", "Subsidiary Contracts", { "SafeSurplus", "CancelOnly", "Full" })
    end

    -- ========================================================================
    -- TAB 3: GROUP, BOARDROOM, R&D & ENDGAME
    -- ========================================================================
    local PgGrp = tabPages.Group
    do
        local s1 = addSection(PgGrp, "Research & Boardroom")
        addToggle(s1, "AutoResearch", "Payback-ROI Auto R&D", "Beli R&D dengan waktu balik modal (BEP tick) tercepat")
        addToggle(s1, "AutoBoardroom", "Auto Boardroom Decisions", "Jawab inbox card otomatis sesuai budget & dampak mood")
        addToggle(s1, "KeepDirectorMood", "Keep 4 Directors Happy", "Jaga cash floor & penuhi request agar Board Perk (+5%) aktif")
        addToggle(s1, "AutoRivalAction", "Auto Rival Buyout / Ads", "Buyout rival (+6% demand) atau tekan strength dengan Ads")
        UI.DirectorLbl = mk("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 15), Font = Enum.Font.Code, TextSize = 11, TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Left, Text = "Directors: --" }, s1)

        local s2 = addSection(PgGrp, "Subsidiaries & Synergy 5/5 (+25% Rev)")
        addToggle(s2, "AutoSynergyDeals", "Early Synergy 5/5 Hunter", "Pantau GetDeals & beli perusahaan murah untuk +25% revenue global")
        addCycle(s2, "SynergyMaxBudgetPct", "Max Budget Synergy", { 0.30, 0.40, 0.50, 0.60, 0.80 }, function(v) return string.format("%.0f%% Main Cash", v * 100) end)
        addToggle(s2, "AutoBuySubs", "Auto Acquire / Found Sub", "Otomatis isi seluruh slot subsidiary (HQ ME 15% tax)")
        addCycle(s2, "SubBuyMode", "Sub Acquisition Mode", { "AcquireAndFound", "Acquire", "Found" })
        addToggle(s2, "AutoFundSubs", "Auto Fund & Sweep Subs", "Kirim modal ke Sub (SmartScale/Overflow) & tarik surplus Megaproject")
        addCycle(s2, "SubFundMode", "Funding Strategy", { "SmartScale", "MaxedOverflow", "Balanced" })
        addToggle(s2, "AutoCycleSubs", "Auto Manage All Subsidiaries", "Rotasi SwitchCompany untuk build, upgrade, pricing & saham di Sub")

        local s3 = addSection(PgGrp, "Endgame: Megaprojects & Legacy 0 -> 100")
        addToggle(s3, "AutoMegaproject", "Auto Build Megaprojects", "Bangun 24/24 level Megaproject termurah secara berurutan")
        addToggle(s3, "AutoSellEmpire", "Auto Sell Empire (Prestige)", "Otomatis jual empire untuk kumpulkan Legacy Points")
        addCycle(s3, "AutoSellEmpireMode", "Sell Empire Mode", { "Fast1", "Fast2", "Fast3", "Max24" })
        addCycle(s3, "LegacyTargetPts", "Target Legacy Cap", { 10, 25, 50, 75, 100 }, function(v) return tostring(v) .. " / 100 Pts" end)
        addToggle(s3, "AutoSwitchEndgameAtCap", "Auto-Switch Endgame di Cap", "Matikan reset otomatis & lanjut ke 24/24 saat cap tercapai")
        addToggle(s3, "AutoRaceReset", "Weekly Race Pre-Reset", "Reset otomatis 5 menit sebelum Weekly Race berakhir jika layak")
    end

    -- ========================================================================
    -- TAB 4: BANK, IPO & STOCK MARKET
    -- ========================================================================
    local PgMkt = tabPages.Market
    do
        local s1 = addSection(PgMkt, "Bank (100% No Debt) & IPO")
        addToggle(s1, "AutoRepayLoan", "Zero-Debt Auto Repay (100% No Debt)", "Otomatis melunasi seluruh sisa utang bank hingga $0 (tanpa pinjaman)")
        addButton(s1, "🧹 Lunasi Utang Semua Perusahaan (100% Zero Debt)", Theme.CardDark, function()
            task.spawn(function()
                local st = Util.freshState()
                if st then Engine.repayAllGroupDebt(st) end
            end)
        end)
        addToggle(s1, "AutoIPO", "Auto GoPublic (IPO)", "GoPublic otomatis sesuai timing pilihan")
        addCycle(s1, "IPOTimingMode", "IPO Timing Mode", { "MaxValuation", "Instant", "ProxyLowVal" })
        addCycle(s1, "IPOFloatPct", "IPO Float %", { 0.10, 0.25, 0.50 }, function(v) return string.format("%.0f%% Float", v * 100) end)

        local s2 = addSection(PgMkt, "Quant Stock Market (15-Tick Curve + 7x Compounding)")
        addToggle(s2, "AutoStocks", "Auto Trade NPC Stocks (Quant)", "Beli Top-2 saham NPC tercepat naik & jual tepat di puncak tanpa pernah jual rugi")
        addToggle(s2, "StockUseCurve", "Use Exact 15-Tick Curve", "Cari puncak & rate-of-return/tick tertinggi (otomatis rotasi)")
        addToggle(s2, "StockParkSavings", "Park Savings & Auto-Cairkan", "Parkir kas menabung 90% ke saham naik & cairkan saat target siap")
        addToggle(s2, "StockIdleSweep", "95% Idle Cash Sweep (Maxed)", "Putar 95% kas menganggur di saham saat perusahaan sudah maxed")
        addToggle(s2, "SubAutoStocks", "Subsidiaries Also Trade (7x)", "Aktifkan trading saham NPC Quant di seluruh Subsidiary (Group A-Z)")
        addCycle(s2, "StockAllocPct", "Alokasi Kas Saham", { 0.20, 0.35, 0.55, 0.70, 0.85, 0.95 }, function(v) return string.format("%.0f%% Cash", v * 100) end)
        addCycle(s2, "StockMinProfitPct", "Min Profit Take", { 0.025, 0.03, 0.04, 0.05, 0.08 }, function(v) return string.format("+%.1f%%", v * 100) end)
        local s3 = addSection(PgMkt, "Saham Player Aktif (Live Picker & Anti-Reset Sniper)")
        addToggle(s3, "AutoBuyProxy", "Auto-Buy Saham Player (Snipe 1.5s & Kebal Reset)", "Tetap auto-beli sesuai nama/UserId walau target SellEmpire & ganti nama (jalan walau NPC OFF)", function()
            if type(Market.refreshProxyPicker) == "function" then task.spawn(function() pcall(Market.refreshProxyPicker, false, true) end) end
            if type(Visualizer.syncButtons) == "function" then pcall(Visualizer.syncButtons) end
        end)
        addToggle(s3, "AutoSweepAllPlayers", "Auto Borong Saham Semua Player", "Borong SEMUA saham player (< worth sendiri) sampai float = 0, lalu otomatis Server Hop unik!", function(on)
            State.SweepEmptyConfirms = 0
            if on then
                pcall(ConfigStore.setupAutoExec, true, true)
                Util.log("🌐 Auto Borong Saham Semua Player AKTIF! Borong habis -> otomatis Server Hop unik.")
            end
            pcall(ServerHop.updateStatusUI)
            if type(Visualizer.syncButtons) == "function" then pcall(Visualizer.syncButtons) end
        end)
        addToggle(s3, "ProxySkipBiggerThanSelf", "Skip Saham Player >= Worth Sendiri", "Hanya beli saham player yang valuasi/cap-nya lebih kecil dari worth sendiri biar SV Hop ngebut!", function()
            State.SweepEmptyConfirms = 0
            if type(Market.refreshProxyPicker) == "function" then task.spawn(function() pcall(Market.refreshProxyPicker, false, true) end) end
        end)
        UI.SweepStatus = mk("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.Code, TextSize = 11, TextColor3 = Theme.Green, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Text = State.SweepSummary }, s3)
        UI.AutoExecStatus = mk("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.GothamSemibold, TextSize = 10, TextColor3 = Theme.Amber, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Text = "Memeriksa status Auto-Exec SV Hop..." }, s3)
        local HopBtnRow = mk("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1 }, s3)
        mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }, HopBtnRow)
        local ManualHopBtn = mk("TextButton", {
            Size = UDim2.new(0.60, -3, 1, 0), BackgroundColor3 = Theme.Purple, BorderSizePixel = 0,
            Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.new(1, 1, 1),
            Text = "🌐 Server Hop Sekarang (Unik)",
        }, HopBtnRow)
        corner(ManualHopBtn, 6)
        local ResetHopBtn = mk("TextButton", {
            Size = UDim2.new(0.40, -3, 1, 0), BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0,
            Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Amber,
            Text = "🔄 Reset Riwayat SV",
        }, HopBtnRow)
        corner(ResetHopBtn, 6); stroke(ResetHopBtn, Theme.Stroke, 1)
        Util.addConn(ManualHopBtn.Activated:Connect(function()
            task.spawn(function() pcall(ServerHop.hopNow, "Manual tombol Server Hop", true) end)
        end))
        Util.addConn(ResetHopBtn.Activated:Connect(function()
            pcall(ServerHop.resetVisited)
        end))
        pcall(ServerHop.updateStatusUI)
        addTextInput(s3, "ProxyWhitelist", "Nama / Username / UserId", "Klik kartu di bawah atau ketik manual (koma)...", function()
            pcall(Market.updateLiveProxyStatus, State.CachedMarket)
            if type(Market.refreshProxyPicker) == "function" then task.spawn(function() pcall(Market.refreshProxyPicker, false, true) end) end
        end)
        addCycle(s3, "ProxyAllocPct", "Alokasi Kas Beli Player", { 0.25, 0.50, 0.75, 0.90, 1.00 }, function(v) return string.format("%.0f%% Cash", v * 100) end)
        UI.ProxyStatus = mk("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.Code, TextSize = 11, TextColor3 = Theme.Amber, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Text = "Live Market: klik Scan atau buka tab ini untuk cek saham player aktif" }, s3)

        local ProxyBtnRow = mk("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1 }, s3)
        mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }, ProxyBtnRow)
        local ScanProxyBtn = mk("TextButton", {
            Size = UDim2.new(0.62, -3, 1, 0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0,
            Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.new(1, 1, 1),
            Text = "🔄 Scan Saham Player Live",
        }, ProxyBtnRow)
        corner(ScanProxyBtn, 6)
        local ClearProxyBtn = mk("TextButton", {
            Size = UDim2.new(0.38, -3, 1, 0), BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0,
            Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Red,
            Text = "🗑️ Hapus Target",
        }, ProxyBtnRow)
        corner(ClearProxyBtn, 6); stroke(ClearProxyBtn, Theme.Stroke, 1)

        local PickerHeader = mk("TextLabel", {
            BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18),
            Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Green,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = "DAFTAR SAHAM PLAYER AKTIF DI SERVER (0) · Klik kartu = Auto-Follow",
        }, s3)

        local PickerList = mk("Frame", {
            BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
        }, s3)
        mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, PickerList)

        local lastPickerRebuildAt = 0
        local lastPickerSig = ""

        function Market.refreshProxyPicker(forceFetch, bypassThrottle)
            if not PickerList or not PickerList.Parent then return end
            local now = os.clock()
            if not forceFetch and not bypassThrottle and (now - lastPickerRebuildAt) < 2.5 then
                return
            end

            local rawMarket = Market.fetch(forceFetch == true)
            local st = State.Latest
            local tokens = Market.parseProxyTokens()
            local heldMap = Market.extractPlayerHoldings(st)
            local totalShares = tonumber(GameData.Config.TOTAL_SHARES) or 1e9

            local items = {}
            if type(rawMarket) == "table" then
                for _, v in ipairs(rawMarket) do
                    if type(v) == "table" and v.kind ~= "npc" and not Market.isSelfMarketEntry(v, st) then
                        local keyStr = tostring(v.key or v.id or "")
                        local price = tonumber(v.price) or 0
                        if keyStr ~= "" and (price > 0 or v.unlisted == true) then
                            local sym = tostring(v.sym or v.ticker or "")
                            local nm = tostring(v.name or v.company or sym or keyStr)
                            local ownRaw = v.owner or v.ownerName or v.playerName or v.player or v.username or v.displayName
                            local ownStr = (ownRaw ~= nil and tostring(ownRaw) ~= "") and tostring(ownRaw) or ""
                            local floatLeft = tonumber(v.floatLeft)
                            local unlisted = (v.unlisted == true)
                            local cap = tonumber(v.cap) or 0
                            local netPerTick = tonumber(v.net) or 0
                            local isOnline = (v.online == true)
                            local minOrder = Market.getMinOrderCash(price)
                            local permTok, permKind = Market.getPermanentToken(v)
                            local h = heldMap[keyStr] or heldMap[string.lower(keyStr)] or (sym ~= "" and heldMap[string.lower(sym)]) or heldMap[string.lower(nm)]
                            local disp = (sym ~= "" and sym ~= nm) and (nm .. " [" .. sym .. "]") or nm
                            local hasActiveFloat = (not unlisted) and (floatLeft == nil or floatLeft >= 1)

                            table.insert(items, {
                                raw = v, key = v.key or v.id, keyStr = keyStr,
                                displayName = disp, owner = ownStr, price = price,
                                floatLeft = floatLeft, unlisted = unlisted, cap = cap,
                                netPerTick = netPerTick, isOnline = isOnline,
                                minOrder = minOrder, hasActiveFloat = hasActiveFloat,
                                permToken = permTok, permKind = permKind,
                                heldVal = (h and tonumber(h.value)) or 0,
                                heldShares = (h and tonumber(h.shares)) or 0,
                                targeted = Market.stockMatchesTokens(v, tokens),
                            })
                        end
                    end
                end
            end

            table.sort(items, function(a, b)
                if a.targeted ~= b.targeted then return a.targeted end
                if a.hasActiveFloat ~= b.hasActiveFloat then return a.hasActiveFloat end
                if a.isOnline ~= b.isOnline then return a.isOnline end
                if a.price ~= b.price then return a.price < b.price end
                return string.lower(a.displayName) < string.lower(b.displayName)
            end)

            local myWorthNow = (type(st) == "table") and math.max(tonumber(st.groupWorth) or 0, tonumber(st.netWorth) or 0) or 0
            local sigParts = { tostring(#items), Settings.AutoBuyProxy and "1" or "0", Settings.ProxySkipBiggerThanSelf and "1" or "0" }
            for _, it in ipairs(items) do
                local effCap = (it.cap > 0) and it.cap or (it.price * totalShares)
                it.isBigger = (Settings.ProxySkipBiggerThanSelf == true and myWorthNow > 0 and effCap >= myWorthNow)
                table.insert(sigParts, string.format("%s|%s|%s|%s|%.5f|%s|%.0f|%.0f|%s",
                    it.keyStr, it.targeted and "1" or "0", it.isBigger and "B" or "S", it.unlisted and "U" or "L",
                    it.price, tostring(it.floatLeft or ""), it.heldVal, it.netPerTick, it.permToken))
            end
            local curSig = table.concat(sigParts, ";")
            if not bypassThrottle and curSig == lastPickerSig then
                lastPickerRebuildAt = now
                return
            end
            lastPickerSig = curSig
            lastPickerRebuildAt = now

            PickerHeader.Text = string.format("DAFTAR SAHAM PLAYER AKTIF DI SERVER (%d) · Klik kartu = Auto-Follow", #items)
            for _, ch in ipairs(PickerList:GetChildren()) do
                if not ch:IsA("UIListLayout") then ch:Destroy() end
            end

            if #items == 0 then
                local emptyBox = mk("TextLabel", {
                    BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, 42), Font = Enum.Font.GothamMedium,
                    Text = "Belum ada saham player lain yang public/IPO di server ini. Klik 🔄 Scan setelah target IPO.",
                    TextColor3 = Theme.Muted, TextSize = 11, TextWrapped = true,
                }, PickerList)
                corner(emptyBox, 6); stroke(emptyBox, Theme.Stroke, 1); pad(emptyBox, 4, 4, 8, 8)
                return
            end

            for idx, it in ipairs(items) do
                local soldOut = it.unlisted or (it.floatLeft ~= nil and it.floatLeft < 1)
                local row = mk("Frame", {
                    LayoutOrder = idx,
                    BackgroundColor3 = it.targeted and Color3.fromRGB(20, 46, 40) or Theme.CardDark,
                    BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 58),
                }, PickerList)
                corner(row, 6); stroke(row, it.targeted and Theme.Green or Theme.Stroke, 1)

                local selBtn = mk("TextButton", {
                    AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0,
                    Size = UDim2.new(1, -82, 1, 0), Text = "",
                }, row)

                local badge = it.targeted and "[✓ AUTO] " or (it.isBigger and "[SKIP >WORTH] " or "[+ TARGET] ")
                local onlineDot = it.isOnline and "● " or "○ "
                local ownSuffix = (it.owner ~= "") and (" · " .. it.owner) or ""
                mk("TextLabel", {
                    BackgroundTransparency = 1, Position = UDim2.fromOffset(9, 4), Size = UDim2.new(1, -12, 0, 18),
                    Font = Enum.Font.GothamBold, Text = badge .. onlineDot .. it.displayName .. ownSuffix,
                    TextColor3 = it.targeted and Theme.Green or (it.isBigger and Theme.Muted or Theme.Text), TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                }, selBtn)

                local extra = ""
                if it.unlisted then
                    extra = " · Unlisted"
                elseif it.floatLeft ~= nil and it.floatLeft < 1 then
                    extra = " · Habis (0)"
                elseif it.floatLeft ~= nil then
                    local flPct = (it.floatLeft / totalShares) * 100
                    extra = string.format(" · Sisa %s (%.1f%%)", Util.money(it.floatLeft * it.price), flPct)
                end
                local netTxt = (it.netPerTick > 0) and (" · Net " .. Util.money(it.netPerTick) .. "/t") or ""
                local capTxt = (it.cap > 0) and (" · Cap " .. Util.money(it.cap)) or ""
                mk("TextLabel", {
                    BackgroundTransparency = 1, Position = UDim2.fromOffset(9, 23), Size = UDim2.new(1, -12, 0, 15),
                    Font = Enum.Font.GothamMedium, Text = "Harga " .. Util.sharePrice(it.price) .. extra .. capTxt .. netTxt,
                    TextColor3 = Theme.SubText, TextSize = 10,
                    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                }, selBtn)

                local heldTxt = (it.heldVal > 0) and (" · Pegang " .. Util.money(it.heldVal)) or ""
                local followTxt = (it.permToken ~= "") and (" · Kunci[" .. it.permKind .. "]: " .. it.permToken) or ""
                mk("TextLabel", {
                    BackgroundTransparency = 1, Position = UDim2.fromOffset(9, 39), Size = UDim2.new(1, -12, 0, 14),
                    Font = Enum.Font.GothamSemibold,
                    Text = (it.targeted and "Kebal Reset (SellEmpire)" or "Klik utk Auto-Follow") .. followTxt .. heldTxt,
                    TextColor3 = it.targeted and Theme.Amber or Theme.Muted, TextSize = 10,
                    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                }, selBtn)

                local buyBtn = mk("TextButton", {
                    AutoButtonColor = not soldOut,
                    BackgroundColor3 = soldOut and Theme.Stroke or Theme.Amber, BorderSizePixel = 0,
                    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -7, 0.5, 0),
                    Size = UDim2.fromOffset(68, 38), Font = Enum.Font.GothamBold,
                    Text = it.unlisted and "Off" or (soldOut and "Habis" or "⚡ Beli"),
                    TextColor3 = soldOut and Theme.Muted or Color3.fromRGB(14, 18, 28), TextSize = 12,
                }, row)
                corner(buyBtn, 6)

                Util.addConn(selBtn.Activated:Connect(function() task.spawn(Market.toggleProxyTarget, it) end))
                Util.addConn(buyBtn.Activated:Connect(function()
                    if not soldOut then task.spawn(Market.buyProxyInstant, it, buyBtn) end
                end))
            end
        end

        Util.addConn(ScanProxyBtn.Activated:Connect(function()
            ScanProxyBtn.Text = "⏳ Scanning..."
            task.spawn(function()
                pcall(Market.refreshProxyPicker, true, true)
                pcall(Market.updateLiveProxyStatus, State.CachedMarket)
                if ScanProxyBtn and ScanProxyBtn.Parent then ScanProxyBtn.Text = "🔄 Scan Saham Player Live" end
            end)
        end))

        Util.addConn(ClearProxyBtn.Activated:Connect(function()
            if Controls.ProxyWhitelist then Controls.ProxyWhitelist.set("", true) else Settings.ProxyWhitelist = ""; ConfigStore.scheduleSave() end
            Util.log("Target Whitelist Saham Player dikosongkan.")
            pcall(Market.updateLiveProxyStatus, State.CachedMarket)
            pcall(Market.refreshProxyPicker, false, true)
        end))
    end

    -- ========================================================================
    -- TAB 5: SYSTEM, PERFORMANCE & CONFIG
    -- ========================================================================
    local PgSys = tabPages.System
    do
        local s1 = addSection(PgSys, "Onboarding, Freebies & Safety")
        addToggle(s1, "AutoCreateCompany", "Auto CreateCompany (HQ ME)", "Buat perusahaan otomatis saat belum punya (HQ ME 15% tax)")
        addToggle(s1, "AutoDailyGoals", "Auto Claim Daily & Goals", "Klaim bonus harian dan semua milestone goals otomatis")
        addToggle(s1, "AutoFreeRewards", "Auto Group, Fav & Club Warp", "Klaim bonus sosial & gunakan Club Time Warp")
        addToggle(s1, "BuffStackClubWarp", "Buff-Stack Club Warp", "Tahan Warp sebentar jika Board Perk / Buff segera aktif")
        addToggle(s1, "AutoAds", "Auto Profit Rush Ads (+50%)", "Trigger WatchAd / WatchBoardAd (opsional, memunculkan iklan video)")
        addToggle(s1, "AutoDeclineDuel", "Auto Decline Duel Invites", "Tolak undangan duel otomatis supaya AFK aman")
        addToggle(s1, "AntiAFK", "Anti-AFK Protection", "Cegah idle kick otomatis saat ditinggal AFK")

        local s2 = addSection(PgSys, "Engine Speed, Display Scale & Performance")
        addCycle(s2, "UIScaleMode", "UI & Visualizer Scale (2K/4K)", { "Auto", 1.0, 1.2, 1.35, 1.5, 1.75, 2.0 }, function(v)
            return type(v) == "number" and string.format("%.2fx", v) or "Auto (DPI)"
        end, function() if type(UI.applyScale) == "function" then UI.applyScale() end end)
        addCycle(s2, "LoopDelay", "Loop Interval", { 1.0, 1.2, 1.4, 1.6, 2.0, 3.0 }, function(v) return string.format("%.1fs", v) end)
        addCycle(s2, "ReservePct", "Cash Reserve Floor", { 0.00, 0.05, 0.10, 0.20, 0.30 }, function(v) return string.format("%.0f%%", v * 100) end)
        addToggle(s2, "UltraFPS", "Ultra FPS (3D Render OFF)", "Matikan render 3D untuk menghemat CPU/GPU saat AFK", function(v) Util.applyUltraFPS(v, false) end)
        addToggle(s2, "LowMotion", "Reduced Game Motion", "Kurangi animasi & ticker game via SaveSettings", function(v) task.spawn(Util.applyLowMotion, v, false) end)
        addButton(s2, "🖥 Buka Black-Screen AFK Visualizer", Theme.Purple, function() if type(Visualizer.toggle) == "function" then Visualizer.toggle() end end)

        local s3 = addSection(PgSys, "Per-Account Config & Redfinger Auto-Exec (" .. USER_TAG .. ")")
        addToggle(s3, "SaveConfig", "Auto-Save Config", "Simpan otomatis tiap perubahan setting ke file per UserId")
        addToggle(s3, "AutoExecute", "Auto-Load / Queue Teleport", "Muat config otomatis & auto-execute lagi setelah Server Hop (Redfinger/PC)", function(on)
            if not State.IsLoadingConfig then
                if on then pcall(ConfigStore.setupAutoExec, false, true) else State.AutoExecQueued = false end
                pcall(ConfigStore.updateAutoExecStatusUI)
            end
        end)
        addTextInput(s3, "AutoExecUrl", "Link Auto-Exec (Redfinger)", "Paste Raw URL atau loadstring(game:HttpGet(...))()", function(raw)
            local clean = ConfigStore.extractUrl(raw)
            if clean ~= "" then
                Settings.AutoExecUrl = clean
                Env.SerikaAutoExecUrl = clean
            end
            if not State.IsLoadingConfig then
                pcall(ConfigStore.setupAutoExec, false, true)
                pcall(ConfigStore.updateAutoExecStatusUI)
            end
        end)
        UI.SysAutoExecStatus = mk("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.GothamSemibold, TextSize = 10, TextColor3 = Theme.Amber, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Text = "Memeriksa status Auto-Exec..." }, s3)
        addButton(s3, "📥 Simpan & Cache Script Auto-Exec (Redfinger)", Theme.Green, function()
            task.spawn(function()
                local clean = ConfigStore.extractUrl(Settings.AutoExecUrl)
                if clean ~= "" then
                    Util.setCooldown("CacheAutoExec", 120)
                    Settings.AutoExecUrl = clean
                    Env.SerikaAutoExecUrl = clean
                    if Controls.AutoExecUrl and type(Controls.AutoExecUrl.set) == "function" then
                        pcall(Controls.AutoExecUrl.set, clean, false)
                    end
                    ConfigStore.save(Main, true)
                    ConfigStore.cacheScriptFromUrl(clean, false)
                else
                    ConfigStore.setupAutoExec(false, true)
                end
            end)
        end)
        UI.ConfigStatus = mk("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14), Font = Enum.Font.Code, TextSize = 10, TextColor3 = Theme.Muted, TextXAlignment = Enum.TextXAlignment.Left, Text = "Status: Ready" }, s3)
        addButton(s3, "💾 Simpan Config Sekarang", Theme.Accent, function() ConfigStore.save(Main, false) end)
        addButton(s3, "📂 Muat Config Tersimpan", Theme.CardDark, function() ConfigStore.load(Main, true) end)
    end

    selectTab("Overview")

    -- Telemetry & Projection Updater
    function UI.refreshTelemetry(st)
        if type(st) ~= "table" then return end
        local grpW = math.max(tonumber(st.groupWorth) or 0, tonumber(st.netWorth) or 0)
        local cash = tonumber(st.cash) or 0
        local net = (type(st.pnl) == "table" and tonumber(st.pnl.net)) or 0
        local secLeft = Util.secondsToNextTick(st)

        UI.CashLbl.Text = Util.money(cash)
        UI.WorthLbl.Text = Util.money(grpW)
        UI.ProfitLbl.Text = (net >= 0 and "+" or "") .. Util.money(net)
        UI.ProfitLbl.TextColor3 = net >= 0 and Theme.Green or Theme.Red
        UI.TickLbl.Text = string.format("%s · %ds", tostring(st.name or "Main"):sub(1, 12), math.floor(secLeft))

        -- Update EMA net worth velocity per tick
        local tick = tonumber(st.tick) or 0
        if State.LastProjTick and tick > State.LastProjTick and State.LastProjWorth then
            local delta = (grpW - State.LastProjWorth) / math.max(1, tick - State.LastProjTick)
            State.EmaDelta = State.EmaDelta and (State.EmaDelta * 0.70 + delta * 0.30) or delta
            State.ProjSamples = State.ProjSamples + 1
            State.LastProjTick, State.LastProjWorth = tick, grpW
        elseif not State.LastProjTick then
            State.LastProjTick, State.LastProjWorth = tick, grpW
        end

        local curRank, nextRank = Util.rankFor(grpW)
        local pct = nextRank and math.clamp((grpW - curRank.worth) / math.max(1, nextRank.worth - curRank.worth), 0, 1) or 1
        local rate = (State.EmaDelta and State.EmaDelta > 0) and State.EmaDelta or math.max(0, net)
        local proj1h = grpW + (rate * (3600 / (GameData.Config.TICK_SECONDS or 30)))
        UI.RankLbl.Text = string.format("Rank: %s%s · Est 1j: %s", curRank.name, nextRank and (" -> " .. nextRank.name) or " (MAX)", Util.money(proj1h))
        UI.RankFill.Size = UDim2.fromScale(pct, 1)

        -- Phase & Progress summary
        local eg = type(st.endgame) == "table" and st.endgame or nil
        local leg = (eg and type(eg.legacy) == "table") and eg.legacy or nil
        local gate = (eg and tonumber(eg.unlockAt)) or (GameData.Endgame.MEGA_UNLOCK or 1e12)
        local totLv, maxLv = 0, 24
        if eg and type(eg.projects) == "table" then
            maxLv = 0
            for _, p in ipairs(eg.projects) do
                if type(p) == "table" and p.id then
                    local pm = math.max(1, math.floor(tonumber(p.max) or 3))
                    totLv = totLv + math.clamp(math.floor(tonumber(p.level) or 0), 0, pm)
                    maxLv = maxLv + pm
                end
            end
            if maxLv == 0 then maxLv = 24 end
        end
        local snap = State.MainSnap
        local mUnits = (snap and snap.totalUnits) or (st.isSub ~= true and Util.count(st.units) or 0)
        local mMax = (snap and snap.maxUnits) or (tonumber(st.maxUnits) or 80)
        local syn = Economy.synergyInfo(st)

        if State.Paused then
            State.PhaseText, State.PhaseColor = "⏹ ENGINE PAUSED", Theme.Red
        elseif leg and leg.canSell == true and Settings.AutoSellEmpire then
            State.PhaseText, State.PhaseColor = string.format("⭐ PRESTIGE SIAP (+%d Legacy)", math.floor(tonumber(leg.earn) or 1)), Theme.Amber
        elseif eg and eg.unlocked == true then
            State.PhaseText, State.PhaseColor = string.format("🏛️ FASE ENDGAME (Mega %d/%d · Legacy %d)", totLv, maxLv, math.floor(tonumber(leg and leg.points) or 0)), Theme.Purple
        else
            State.PhaseText, State.PhaseColor = string.format("🚀 FASE EKSPANSI (Main %d/%d · Syn %d/%d)", mUnits, mMax, syn.count, syn.max), Theme.Accent
        end

        State.ProgressText = string.format("Gate %s: %.1f%% · Legacy: %d · Main: %d/%d · Mega: %d/%d",
            Util.money(gate), math.min(100, (grpW / math.max(1, gate)) * 100),
            math.floor(tonumber(leg and leg.points) or 0), mUnits, mMax, totLv, maxLv)

        UI.PhaseLbl.Text = State.PhaseText
        UI.PhaseLbl.TextColor3 = State.PhaseColor
        UI.ProgressLbl.Text = State.ProgressText
        UI.DirectorLbl.Text = "Directors: " .. tostring(State.DirectorSummary)
    end

    State.OnLogUpdate = function()
        if UI.LogLbl and UI.LogLbl.Parent then
            UI.LogLbl.Text = table.concat(State.Logs, "\n")
        end
        if State.VisualizerOpen and type(Visualizer.refresh) == "function" then
            pcall(Visualizer.refresh, State.Latest)
        end
    end

    State.OnPauseSync = function()
        StatusDot.BackgroundColor3 = State.Paused and Theme.Red or Theme.Green
        PauseBtn.BackgroundColor3 = State.Paused and Theme.Green or Theme.Amber
        PauseBtn.Text = State.Paused and "▶ START" or "⏸ PAUSE"
        if State.Latest then UI.refreshTelemetry(State.Latest) end
    end

    State.OnMasterStopSync = function()
        if State.MasterStopRunning then
            MasterStopBtn.BackgroundColor3 = Theme.Amber
            MasterStopBtn.Text = "⏳ JUAL SEMUA"
        else
            MasterStopBtn.BackgroundColor3 = Color3.fromRGB(205, 42, 58)
            MasterStopBtn.Text = "⛔ MASTER STOP"
        end
    end
end

-- ============================================================================
-- 10B. TRUE FULL-SCREEN BLACK-SCREEN AFK VISUALIZER (100% EDGE-TO-EDGE)
-- ============================================================================
do
    local guiParent = UI.ScreenGui and UI.ScreenGui.Parent or LocalPlayer:WaitForChild("PlayerGui")
    local oldVis = guiParent:FindFirstChild("NexusCorpHub_Vis")
    if oldVis then oldVis:Destroy() end

    local VisGui = Instance.new("ScreenGui")
    VisGui.Name = "NexusCorpHub_Vis"
    VisGui.ResetOnSpawn = false
    VisGui.IgnoreGuiInset = true
    pcall(function() VisGui.ScreenInsets = Enum.ScreenInsets.None end)
    VisGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    VisGui.DisplayOrder = 999999
    VisGui.Enabled = false
    VisGui.Parent = guiParent
    Visualizer.ScreenGui = VisGui

    local VC = {
        Bg     = Color3.fromRGB(5, 6, 9),
        Card   = Color3.fromRGB(13, 15, 22),
        Header = Color3.fromRGB(17, 20, 29),
        Stroke = Color3.fromRGB(44, 52, 70),
        Accent = Color3.fromRGB(86, 165, 255),
        Cyan   = Color3.fromRGB(56, 212, 232),
        Green  = Color3.fromRGB(28, 200, 134),
        Amber  = Color3.fromRGB(250, 186, 46),
        Red    = Color3.fromRGB(238, 76, 86),
        Purple = Color3.fromRGB(192, 132, 252),
        Text   = Color3.fromRGB(242, 246, 252),
        Sub    = Color3.fromRGB(168, 180, 202),
        Muted  = Color3.fromRGB(122, 134, 158),
    }

    local Root = Instance.new("Frame")
    Root.Size = UDim2.fromScale(1, 1)
    Root.Position = UDim2.fromScale(0, 0)
    Root.BackgroundColor3 = VC.Bg
    Root.BorderSizePixel = 0
    Root.Active = true
    Root.Parent = VisGui

    local RootPad = Instance.new("UIPadding")
    RootPad.PaddingTop = UDim.new(0, 16)
    RootPad.PaddingBottom = UDim.new(0, 16)
    RootPad.PaddingLeft = UDim.new(0, 18)
    RootPad.PaddingRight = UDim.new(0, 18)
    RootPad.Parent = Root

    local function styleCard(parent, bg)
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 12); c.Parent = parent
        local s = Instance.new("UIStroke"); s.Color = VC.Stroke; s.Thickness = 1.2; s.Parent = parent
        local p = Instance.new("UIPadding")
        p.PaddingTop = UDim.new(0, 12); p.PaddingBottom = UDim.new(0, 12)
        p.PaddingLeft = UDim.new(0, 16); p.PaddingRight = UDim.new(0, 16)
        p.Parent = parent
        parent.BackgroundColor3 = bg or VC.Card
        parent.BorderSizePixel = 0
    end

    local function addScaleConstraint(lbl, minSz, maxSz)
        lbl.TextScaled = true
        local tc = Instance.new("UITextSizeConstraint")
        tc.MinTextSize = minSz or 12
        tc.MaxTextSize = maxSz or 36
        tc.Parent = lbl
    end

    -- ========================================================================
    -- ROW 1: FULL-WIDTH HEADER BAR (Scales dynamically for 1080p / 2K / 4K!)
    -- ========================================================================
    local Header = Instance.new("Frame")
    Header.Position = UDim2.fromOffset(0, 0)
    Header.Size = UDim2.new(1, 0, 0, 86)
    Header.Parent = Root
    styleCard(Header, VC.Header)

    local TitleLbl = Instance.new("TextLabel")
    TitleLbl.BackgroundTransparency = 1
    TitleLbl.Position = UDim2.fromOffset(0, 0)
    TitleLbl.Size = UDim2.new(1, -460, 0.55, 0)
    TitleLbl.Font = Enum.Font.GothamBold
    TitleLbl.TextColor3 = VC.Text
    TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
    TitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    TitleLbl.Text = "SERIKA ENGINEERING · v4.0 PURE QUANT · 100% NO DEBT (AFK FULLSCREEN)"
    addScaleConstraint(TitleLbl, 18, 36)
    TitleLbl.Parent = Header

    local PresetLbl = Instance.new("TextLabel")
    PresetLbl.BackgroundTransparency = 1
    PresetLbl.Position = UDim2.fromScale(0, 0.56)
    PresetLbl.Size = UDim2.new(1, -460, 0.44, 0)
    PresetLbl.Font = Enum.Font.GothamSemibold
    PresetLbl.TextColor3 = VC.Accent
    PresetLbl.TextXAlignment = Enum.TextXAlignment.Left
    PresetLbl.TextTruncate = Enum.TextTruncate.AtEnd
    PresetLbl.Text = "Active Preset: Custom"
    addScaleConstraint(PresetLbl, 14, 24)
    PresetLbl.Parent = Header

    local BtnWrap = Instance.new("Frame")
    BtnWrap.BackgroundTransparency = 1
    BtnWrap.AnchorPoint = Vector2.new(1, 0.5)
    BtnWrap.Position = UDim2.new(1, 0, 0.5, 0)
    BtnWrap.Size = UDim2.fromOffset(440, 50)
    BtnWrap.Parent = Header
    local bl = Instance.new("UIListLayout")
    bl.FillDirection = Enum.FillDirection.Horizontal
    bl.HorizontalAlignment = Enum.HorizontalAlignment.Right
    bl.VerticalAlignment = Enum.VerticalAlignment.Center
    bl.Padding = UDim.new(0, 10)
    bl.Parent = BtnWrap

    local visButtons = {}
    local function visBtn(txt, col, w, cb)
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromOffset(w, 46)
        b.BackgroundColor3 = col
        b.BorderSizePixel = 0
        b.Font = Enum.Font.GothamBold
        b.TextSize = 18
        b.TextColor3 = Color3.new(1, 1, 1)
        b.Text = txt
        b.Parent = BtnWrap
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 9); c.Parent = b
        Util.addConn(b.Activated:Connect(cb))
        table.insert(visButtons, { btn = b, baseW = w })
        return b
    end

    local VisSweepBtn = visBtn("🌐 BORONG: OFF", Color3.fromRGB(48, 54, 70), 184, function()
        local nxt = not Settings.AutoSweepAllPlayers
        if Controls.AutoSweepAllPlayers then pcall(Controls.AutoSweepAllPlayers.set, nxt, true) else Settings.AutoSweepAllPlayers = nxt; ConfigStore.scheduleSave() end
        Visualizer.syncButtons()
        if State.VisualizerOpen then pcall(Visualizer.refresh, State.Latest) end
    end)
    local VisProxyBtn = visBtn("🤝 PROXY: OFF", VC.Stroke, 174, function()
        local nxt = not Settings.AutoBuyProxy
        if Controls.AutoBuyProxy then Controls.AutoBuyProxy.set(nxt, true) else Settings.AutoBuyProxy = nxt; ConfigStore.scheduleSave() end
        Visualizer.syncButtons()
        if State.VisualizerOpen then pcall(Visualizer.refresh, State.Latest) end
    end)
    local VisMasterStopBtn = visBtn("⛔ MASTER STOP", Color3.fromRGB(205, 42, 58), 186, function()
        task.spawn(Market.masterStopSellAll)
    end)
    local VisPauseBtn = visBtn("⏸ PAUSE", VC.Amber, 142, function() Util.setPaused(not State.Paused, "Visualizer") end)
    local VisFpsBtn = visBtn("3D: ON", VC.Accent, 134, function()
        Util.applyUltraFPS(not Settings.UltraFPS, false)
        if Controls.UltraFPS then Controls.UltraFPS.set(Settings.UltraFPS, false) end
        ConfigStore.scheduleSave()
    end)
    visBtn("✕ EXIT", VC.Red, 124, function() Visualizer.setOpen(false) end)

    -- ========================================================================
    -- BODY AREA (Fills 100% of remaining vertical height below Header!)
    -- ========================================================================
    local Body = Instance.new("Frame")
    Body.Position = UDim2.fromOffset(0, 100)
    Body.Size = UDim2.new(1, 0, 1, -100)
    Body.BackgroundTransparency = 1
    Body.Parent = Root

    -- ROW 2: 5 BIG PROPORTIONAL KPI CARDS (23% of Body height)
    local KpiRow = Instance.new("Frame")
    KpiRow.Position = UDim2.fromScale(0, 0)
    KpiRow.Size = UDim2.new(1, 0, 0.23, -8)
    KpiRow.BackgroundTransparency = 1
    KpiRow.Parent = Body
    local kl = Instance.new("UIListLayout")
    kl.FillDirection = Enum.FillDirection.Horizontal
    kl.Padding = UDim.new(0, 12)
    kl.Parent = KpiRow

    local function kpiCard(title, col)
        local card = Instance.new("Frame")
        card.Size = UDim2.new(0.20, -10, 1, 0)
        card.Parent = KpiRow
        styleCard(card, VC.Card)

        local t = Instance.new("TextLabel")
        t.BackgroundTransparency = 1
        t.Position = UDim2.fromScale(0, 0)
        t.Size = UDim2.new(1, 0, 0.22, 0)
        t.Font = Enum.Font.GothamBold
        t.TextColor3 = VC.Muted
        t.TextXAlignment = Enum.TextXAlignment.Left
        t.Text = title
        addScaleConstraint(t, 13, 22)
        t.Parent = card

        local val = Instance.new("TextLabel")
        val.BackgroundTransparency = 1
        val.Position = UDim2.fromScale(0, 0.23)
        val.Size = UDim2.new(1, 0, 0.49, 0)
        val.Font = Enum.Font.GothamBold
        val.TextColor3 = col
        val.TextXAlignment = Enum.TextXAlignment.Left
        val.Text = "--"
        addScaleConstraint(val, 22, 68)
        val.Parent = card

        local sub = Instance.new("TextLabel")
        sub.BackgroundTransparency = 1
        sub.Position = UDim2.fromScale(0, 0.74)
        sub.Size = UDim2.new(1, 0, 0.26, 0)
        sub.Font = Enum.Font.GothamSemibold
        sub.TextColor3 = VC.Sub
        sub.TextXAlignment = Enum.TextXAlignment.Left
        sub.TextTruncate = Enum.TextTruncate.AtEnd
        sub.Text = "--"
        addScaleConstraint(sub, 13, 22)
        sub.Parent = card

        return val, sub
    end

    local VWorth, VRank    = kpiCard("GROUP NET WORTH", VC.Accent)
    local VCash, VDebt     = kpiCard("ACTIVE CASH", VC.Green)
    local VNet, VTick      = kpiCard("NET PROFIT / TICK", VC.Amber)
    local VStock, VStockSub = kpiCard("TOTAL SAHAM", VC.Cyan)
    local VLeg, VMega      = kpiCard("LEGACY & MEGAPROJECTS", VC.Purple)

    -- ROW 3: LIVE ACTIVITY & PROGRESS BAR (19% of Body height)
    local ActBox = Instance.new("Frame")
    ActBox.Position = UDim2.new(0, 0, 0.23, 4)
    ActBox.Size = UDim2.new(1, 0, 0.19, -8)
    ActBox.Parent = Body
    styleCard(ActBox, VC.Card)

    local VPhase = Instance.new("TextLabel")
    VPhase.BackgroundTransparency = 1
    VPhase.Position = UDim2.fromScale(0, 0)
    VPhase.Size = UDim2.new(1, 0, 0.30, 0)
    VPhase.Font = Enum.Font.GothamBold
    VPhase.TextColor3 = State.PhaseColor
    VPhase.TextXAlignment = Enum.TextXAlignment.Left
    VPhase.Text = State.PhaseText
    addScaleConstraint(VPhase, 18, 36)
    VPhase.Parent = ActBox

    local VAction = Instance.new("TextLabel")
    VAction.BackgroundTransparency = 1
    VAction.Position = UDim2.fromScale(0, 0.32)
    VAction.Size = UDim2.new(1, 0, 0.26, 0)
    VAction.Font = Enum.Font.GothamSemibold
    VAction.TextColor3 = VC.Text
    VAction.TextXAlignment = Enum.TextXAlignment.Left
    VAction.TextTruncate = Enum.TextTruncate.AtEnd
    VAction.Text = State.ActionText
    addScaleConstraint(VAction, 16, 26)
    VAction.Parent = ActBox

    local VProg = Instance.new("TextLabel")
    VProg.BackgroundTransparency = 1
    VProg.Position = UDim2.fromScale(0, 0.59)
    VProg.Size = UDim2.new(1, 0, 0.22, 0)
    VProg.Font = Enum.Font.GothamSemibold
    VProg.TextColor3 = VC.Sub
    VProg.TextXAlignment = Enum.TextXAlignment.Left
    VProg.TextTruncate = Enum.TextTruncate.AtEnd
    VProg.Text = State.ProgressText
    addScaleConstraint(VProg, 14, 22)
    VProg.Parent = ActBox

    local VBarBg = Instance.new("Frame")
    VBarBg.Position = UDim2.fromScale(0, 0.85)
    VBarBg.Size = UDim2.new(1, 0, 0.15, 0)
    VBarBg.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
    VBarBg.BorderSizePixel = 0
    VBarBg.Parent = ActBox
    local bc1 = Instance.new("UICorner"); bc1.CornerRadius = UDim.new(0, 6); bc1.Parent = VBarBg
    local VBarFill = Instance.new("Frame")
    VBarFill.Size = UDim2.fromScale(0, 1)
    VBarFill.BackgroundColor3 = VC.Green
    VBarFill.BorderSizePixel = 0
    VBarFill.Parent = VBarBg
    local bc2 = Instance.new("UICorner"); bc2.CornerRadius = UDim.new(0, 6); bc2.Parent = VBarFill

    -- ROW 4: SPLIT BOTTOM AREA (58% of Body height -> fills all the way to bottom edge!)
    local BottomRow = Instance.new("Frame")
    BottomRow.Position = UDim2.new(0, 0, 0.42, 8)
    BottomRow.Size = UDim2.new(1, 0, 0.58, -8)
    BottomRow.BackgroundTransparency = 1
    BottomRow.Parent = Body

    -- Left Panel (50%): Group, Subsidiaries, Directors & Full Stock Portfolio Summary
    local GroupBox = Instance.new("Frame")
    GroupBox.Position = UDim2.fromScale(0, 0)
    GroupBox.Size = UDim2.new(0.50, -7, 1, 0)
    GroupBox.Parent = BottomRow
    styleCard(GroupBox, VC.Card)

    local GrpTitle = Instance.new("TextLabel")
    GrpTitle.BackgroundTransparency = 1
    GrpTitle.Size = UDim2.new(1, 0, 0, 30)
    GrpTitle.Font = Enum.Font.GothamBold
    GrpTitle.TextSize = 20
    GrpTitle.TextColor3 = VC.Accent
    GrpTitle.TextXAlignment = Enum.TextXAlignment.Left
    GrpTitle.Text = "GROUP EMPIRE · BOARDROOM · PORTFOLIO SAHAM"
    GrpTitle.Parent = GroupBox

    local GrpScroll = Instance.new("ScrollingFrame")
    GrpScroll.Position = UDim2.fromOffset(0, 36)
    GrpScroll.Size = UDim2.new(1, 0, 1, -36)
    GrpScroll.BackgroundTransparency = 1
    GrpScroll.BorderSizePixel = 0
    GrpScroll.ScrollBarThickness = 6
    GrpScroll.ScrollBarImageColor3 = VC.Stroke
    GrpScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    GrpScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    GrpScroll.Parent = GroupBox

    local VGroupInfo = Instance.new("TextLabel")
    VGroupInfo.BackgroundTransparency = 1
    VGroupInfo.Size = UDim2.new(1, -10, 0, 0)
    VGroupInfo.AutomaticSize = Enum.AutomaticSize.Y
    VGroupInfo.Font = Enum.Font.Code
    VGroupInfo.TextSize = 20
    VGroupInfo.TextColor3 = VC.Text
    VGroupInfo.TextXAlignment = Enum.TextXAlignment.Left
    VGroupInfo.TextYAlignment = Enum.TextYAlignment.Top
    VGroupInfo.TextWrapped = true
    VGroupInfo.Text = "Memuat data grup..."
    VGroupInfo.Parent = GrpScroll

    -- Right Column (50%): Top Interactive Trade History Chart (56%) + Bottom Live Logs (44%)
    local RightCol = Instance.new("Frame")
    RightCol.Position = UDim2.new(0.50, 7, 0, 0)
    RightCol.Size = UDim2.new(0.50, -7, 1, 0)
    RightCol.BackgroundTransparency = 1
    RightCol.Parent = BottomRow

    local ChartBox = Instance.new("Frame")
    ChartBox.Position = UDim2.fromScale(0, 0)
    ChartBox.Size = UDim2.new(1, 0, 0.56, -6)
    ChartBox.Parent = RightCol
    styleCard(ChartBox, VC.Card)

    local ChartHdr = Instance.new("Frame")
    ChartHdr.BackgroundTransparency = 1
    ChartHdr.Size = UDim2.new(1, 0, 0, 30)
    ChartHdr.Parent = ChartBox

    local ChartTitle = Instance.new("TextLabel")
    ChartTitle.BackgroundTransparency = 1
    ChartTitle.Size = UDim2.new(1, -260, 1, 0)
    ChartTitle.Font = Enum.Font.GothamBold
    ChartTitle.TextSize = 18
    ChartTitle.TextColor3 = VC.Cyan
    ChartTitle.TextXAlignment = Enum.TextXAlignment.Left
    ChartTitle.TextTruncate = Enum.TextTruncate.AtEnd
    ChartTitle.Text = "📈 GRAFIK HISTORY TRADE"
    ChartTitle.Parent = ChartHdr

    local ChartBtnWrap = Instance.new("Frame")
    ChartBtnWrap.BackgroundTransparency = 1
    ChartBtnWrap.AnchorPoint = Vector2.new(1, 0.5)
    ChartBtnWrap.Position = UDim2.new(1, 0, 0.5, 0)
    ChartBtnWrap.Size = UDim2.fromOffset(256, 26)
    ChartBtnWrap.Parent = ChartHdr
    local cbl = Instance.new("UIListLayout")
    cbl.FillDirection = Enum.FillDirection.Horizontal
    cbl.HorizontalAlignment = Enum.HorizontalAlignment.Right
    cbl.VerticalAlignment = Enum.VerticalAlignment.Center
    cbl.Padding = UDim.new(0, 6)
    cbl.Parent = ChartBtnWrap

    local chartMode = "PROFIT" -- "PROFIT" | "SAHAM" | "TRADES"
    local hoveredIdx = nil
    local chartButtons = {}
    local renderChartFn = nil

    local function makeChartBtn(modeKey, label, baseW, cb)
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromOffset(baseW, 24)
        b.BackgroundColor3 = Color3.fromRGB(32, 38, 52)
        b.BorderSizePixel = 0
        b.Font = Enum.Font.GothamBold
        b.TextSize = 12
        b.TextColor3 = VC.Text
        b.Text = label
        b.Parent = ChartBtnWrap
        local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(0, 6); cr.Parent = b
        Util.addConn(b.Activated:Connect(cb))
        table.insert(chartButtons, { key = modeKey, btn = b, baseW = baseW })
        return b
    end

    makeChartBtn("PROFIT", "PROFIT", 66, function()
        chartMode = "PROFIT"; hoveredIdx = nil
        if renderChartFn then renderChartFn() end
    end)
    makeChartBtn("SAHAM", "SAHAM", 66, function()
        chartMode = "SAHAM"; hoveredIdx = nil
        if renderChartFn then renderChartFn() end
    end)
    makeChartBtn("TRADES", "PER TRADE", 82, function()
        chartMode = "TRADES"; hoveredIdx = nil
        if renderChartFn then renderChartFn() end
    end)
    makeChartBtn("RESET", "↺", 28, function()
        table.clear(State.TradeHistory)
        table.clear(State.SellHistory)
        State.StockRealizedProfit = 0
        State.StockTradesSold = 0
        State.StockWins = 0
        State.LastChartSampleAt = 0
        hoveredIdx = nil
        if renderChartFn then renderChartFn() end
    end)

    local ChartStats = Instance.new("TextLabel")
    ChartStats.BackgroundTransparency = 1
    ChartStats.Position = UDim2.fromOffset(0, 32)
    ChartStats.Size = UDim2.new(1, 0, 0, 20)
    ChartStats.Font = Enum.Font.Code
    ChartStats.TextSize = 13
    ChartStats.TextColor3 = VC.Sub
    ChartStats.TextXAlignment = Enum.TextXAlignment.Left
    ChartStats.TextTruncate = Enum.TextTruncate.AtEnd
    ChartStats.Text = "Arahkan mouse / klik grafik untuk detail tiap trade..."
    ChartStats.Parent = ChartBox

    local ChartBody = Instance.new("Frame")
    ChartBody.BackgroundTransparency = 1
    ChartBody.Position = UDim2.fromOffset(0, 56)
    ChartBody.Size = UDim2.new(1, 0, 1, -76)
    ChartBody.Parent = ChartBox

    local YAxisCol = Instance.new("Frame")
    YAxisCol.BackgroundTransparency = 1
    YAxisCol.Size = UDim2.new(0, 74, 1, 0)
    YAxisCol.Parent = ChartBody

    local function makeAxisLbl(yScale, yAnchor)
        local l = Instance.new("TextLabel")
        l.BackgroundTransparency = 1
        l.AnchorPoint = Vector2.new(0, yAnchor)
        l.Position = UDim2.fromScale(0, yScale)
        l.Size = UDim2.new(1, -4, 0, 18)
        l.Font = Enum.Font.Code
        l.TextSize = 12
        l.TextColor3 = VC.Muted
        l.TextXAlignment = Enum.TextXAlignment.Right
        l.Text = "$0"
        l.Parent = YAxisCol
        return l
    end
    local YMaxLbl = makeAxisLbl(0.10, 0.5)
    local YMidLbl = makeAxisLbl(0.50, 0.5)
    local YMinLbl = makeAxisLbl(0.90, 0.5)

    local PlotArea = Instance.new("Frame")
    PlotArea.Position = UDim2.fromOffset(78, 0)
    PlotArea.Size = UDim2.new(1, -78, 1, 0)
    PlotArea.BackgroundColor3 = Color3.fromRGB(9, 11, 17)
    PlotArea.BorderSizePixel = 0
    PlotArea.ClipsDescendants = true
    PlotArea.Parent = ChartBody
    local plotC = Instance.new("UICorner"); plotC.CornerRadius = UDim.new(0, 8); plotC.Parent = PlotArea
    local plotS = Instance.new("UIStroke"); plotS.Color = Color3.fromRGB(32, 38, 54); plotS.Thickness = 1; plotS.Parent = PlotArea

    for _, gy in ipairs({ 0.10, 0.50, 0.90 }) do
        local gl = Instance.new("Frame")
        gl.Position = UDim2.fromScale(0, gy)
        gl.Size = UDim2.new(1, 0, 0, 1)
        gl.BackgroundColor3 = Color3.fromRGB(26, 32, 46)
        gl.BorderSizePixel = 0
        gl.ZIndex = 1
        gl.Parent = PlotArea
    end

    local ZeroLine = Instance.new("Frame")
    ZeroLine.Size = UDim2.new(1, 0, 0, 1)
    ZeroLine.BackgroundColor3 = Color3.fromRGB(108, 120, 146)
    ZeroLine.BackgroundTransparency = 0.25
    ZeroLine.BorderSizePixel = 0
    ZeroLine.ZIndex = 2
    ZeroLine.Visible = false
    ZeroLine.Parent = PlotArea

    local EmptyChartLbl = Instance.new("TextLabel")
    EmptyChartLbl.BackgroundTransparency = 1
    EmptyChartLbl.Size = UDim2.fromScale(1, 1)
    EmptyChartLbl.Font = Enum.Font.GothamSemibold
    EmptyChartLbl.TextSize = 14
    EmptyChartLbl.TextColor3 = VC.Muted
    EmptyChartLbl.Text = "Menunggu history trade saham... (otomatis terisi saat saham aktif)"
    EmptyChartLbl.ZIndex = 3
    EmptyChartLbl.Parent = PlotArea

    -- Object pools (60 segments/dots + 40 bars) for zero-lag 60 FPS rendering
    local linePool1, linePool2, dotPool, barPool = {}, {}, {}, {}
    local function getLine(pool, idx, z)
        local f = pool[idx]
        if not f then
            f = Instance.new("Frame")
            f.BorderSizePixel = 0
            f.AnchorPoint = Vector2.new(0.5, 0.5)
            f.ZIndex = z
            f.Parent = PlotArea
            pool[idx] = f
        end
        return f
    end
    local function getDot(idx)
        local d = dotPool[idx]
        if not d then
            d = Instance.new("Frame")
            d.BorderSizePixel = 0
            d.AnchorPoint = Vector2.new(0.5, 0.5)
            d.ZIndex = 6
            local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(1, 0); cr.Parent = d
            d.Parent = PlotArea
            dotPool[idx] = d
        end
        return d
    end
    local function getBar(idx)
        local b = barPool[idx]
        if not b then
            b = Instance.new("Frame")
            b.BorderSizePixel = 0
            b.ZIndex = 5
            local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(0, 3); cr.Parent = b
            b.Parent = PlotArea
            barPool[idx] = b
        end
        return b
    end

    local Crosshair = Instance.new("Frame")
    Crosshair.Size = UDim2.new(0, 1, 1, 0)
    Crosshair.BackgroundColor3 = Color3.fromRGB(190, 206, 235)
    Crosshair.BackgroundTransparency = 0.35
    Crosshair.BorderSizePixel = 0
    Crosshair.ZIndex = 12
    Crosshair.Visible = false
    Crosshair.Parent = PlotArea

    local FocusDot = Instance.new("Frame")
    FocusDot.Size = UDim2.fromOffset(10, 10)
    FocusDot.AnchorPoint = Vector2.new(0.5, 0.5)
    FocusDot.BackgroundColor3 = Color3.new(1, 1, 1)
    FocusDot.BorderSizePixel = 0
    FocusDot.ZIndex = 14
    FocusDot.Visible = false
    local fdc = Instance.new("UICorner"); fdc.CornerRadius = UDim.new(1, 0); fdc.Parent = FocusDot
    local fds = Instance.new("UIStroke"); fds.Color = VC.Cyan; fds.Thickness = 2; fds.Parent = FocusDot
    FocusDot.Parent = PlotArea

    local Tooltip = Instance.new("Frame")
    Tooltip.AutomaticSize = Enum.AutomaticSize.XY
    Tooltip.Size = UDim2.fromOffset(0, 0)
    Tooltip.BackgroundColor3 = Color3.fromRGB(16, 20, 30)
    Tooltip.BackgroundTransparency = 0.06
    Tooltip.BorderSizePixel = 0
    Tooltip.ZIndex = 18
    Tooltip.Visible = false
    Tooltip.Parent = PlotArea
    local ttc = Instance.new("UICorner"); ttc.CornerRadius = UDim.new(0, 7); ttc.Parent = Tooltip
    local tts = Instance.new("UIStroke"); tts.Color = VC.Cyan; tts.Thickness = 1.2; tts.Parent = Tooltip
    local ttp = Instance.new("UIPadding")
    ttp.PaddingTop = UDim.new(0, 5); ttp.PaddingBottom = UDim.new(0, 5)
    ttp.PaddingLeft = UDim.new(0, 8); ttp.PaddingRight = UDim.new(0, 8)
    ttp.Parent = Tooltip

    local TooltipLbl = Instance.new("TextLabel")
    TooltipLbl.BackgroundTransparency = 1
    TooltipLbl.AutomaticSize = Enum.AutomaticSize.XY
    TooltipLbl.Size = UDim2.fromOffset(0, 0)
    TooltipLbl.Font = Enum.Font.Code
    TooltipLbl.TextSize = 13
    TooltipLbl.TextColor3 = VC.Text
    TooltipLbl.TextXAlignment = Enum.TextXAlignment.Left
    TooltipLbl.TextYAlignment = Enum.TextYAlignment.Top
    TooltipLbl.ZIndex = 19
    TooltipLbl.Text = ""
    TooltipLbl.Parent = Tooltip

    local HitOverlay = Instance.new("TextButton")
    HitOverlay.BackgroundTransparency = 1
    HitOverlay.Size = UDim2.fromScale(1, 1)
    HitOverlay.Text = ""
    HitOverlay.AutoButtonColor = false
    HitOverlay.ZIndex = 20
    HitOverlay.Parent = PlotArea

    local TimeAxis = Instance.new("Frame")
    TimeAxis.BackgroundTransparency = 1
    TimeAxis.Position = UDim2.new(0, 78, 1, -18)
    TimeAxis.Size = UDim2.new(1, -78, 0, 18)
    TimeAxis.Parent = ChartBox

    local function makeTimeLbl(xScale, align)
        local l = Instance.new("TextLabel")
        l.BackgroundTransparency = 1
        l.Position = UDim2.fromScale(xScale, 0)
        l.Size = UDim2.new(0.34, 0, 1, 0)
        l.Font = Enum.Font.Code
        l.TextSize = 11
        l.TextColor3 = VC.Muted
        l.TextXAlignment = align
        l.Text = ""
        l.Parent = TimeAxis
        return l
    end
    local TStartLbl = makeTimeLbl(0, Enum.TextXAlignment.Left)
    local TMidLbl   = makeTimeLbl(0.33, Enum.TextXAlignment.Center)
    local TEndLbl   = makeTimeLbl(0.66, Enum.TextXAlignment.Right)

    local lastPlottedCoords = {}
    local function fmtSignedVal(n)
        n = tonumber(n) or 0
        return (n >= 0 and "+" or "") .. Util.money(n)
    end

    local function updateHoverOverlay()
        local item = hoveredIdx and lastPlottedCoords[hoveredIdx] or nil
        if not item then
            Crosshair.Visible = false
            FocusDot.Visible = false
            Tooltip.Visible = false
            return
        end
        local pw = math.max(1, PlotArea.AbsoluteSize.X)
        local ph = math.max(1, PlotArea.AbsoluteSize.Y)
        Crosshair.Position = UDim2.fromOffset(math.floor(item.x), 0)
        Crosshair.Visible = true
        FocusDot.Position = UDim2.fromOffset(math.floor(item.x), math.floor(item.y))
        FocusDot.Visible = true

        local r = item.rec
        local evTag = (r.ev == "SELL") and ("JUAL " .. r.sym)
            or ((r.ev == "BUY") and ("BELI " .. r.sym) or "HOLD / LIVE")
        local lines = { string.format("%s · %s", tostring(r.timeStr or "--"), evTag) }
        if r.ev == "SELL" then
            table.insert(lines, string.format("Hasil Trade : %s (Jual %s)", fmtSignedVal(r.pnl), Util.money(r.amt)))
        elseif r.ev == "BUY" then
            table.insert(lines, string.format("Beli Saham  : %s", Util.money(r.amt)))
        end
        table.insert(lines, string.format("Total Saham : %s", Util.money(r.totalVal)))
        table.insert(lines, string.format("Alokasi     : %s", Util.money(r.totalCost)))
        table.insert(lines, string.format("Untung Hold : %s | Cair: %s", fmtSignedVal(r.unrealized), fmtSignedVal(r.realized)))
        TooltipLbl.Text = table.concat(lines, "\n")

        local ttW = math.max(180, Tooltip.AbsoluteSize.X)
        local ttH = math.max(88, Tooltip.AbsoluteSize.Y)
        local flipLeft = (item.x + 12 + ttW) > (pw - 6)
        Tooltip.AnchorPoint = Vector2.new(flipLeft and 1 or 0, 0)
        local tx = flipLeft
            and math.clamp(item.x - 12, math.min(pw - 6, ttW + 6), pw - 6)
            or math.clamp(item.x + 12, 6, math.max(6, pw - ttW - 6))
        local ty = math.clamp(item.y - math.floor(ttH * 0.5), 6, math.max(6, ph - ttH - 6))
        Tooltip.Position = UDim2.fromOffset(math.floor(tx), math.floor(ty))
        Tooltip.Visible = true
    end

    local function scrubAtX(absX)
        local n = #lastPlottedCoords
        if n == 0 then return end
        local rx = absX - PlotArea.AbsolutePosition.X
        local bestIdx, bestDist = 1, math.huge
        for i = 1, n do
            local d = math.abs(lastPlottedCoords[i].x - rx)
            if d < bestDist then bestDist = d; bestIdx = i end
        end
        hoveredIdx = bestIdx
        updateHoverOverlay()
    end

    Util.addConn(HitOverlay.InputChanged:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseMovement then
            scrubAtX(inp.Position.X)
        end
    end))
    Util.addConn(HitOverlay.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            scrubAtX(inp.Position.X)
        end
    end))
    Util.addConn(HitOverlay.MouseLeave:Connect(function()
        hoveredIdx = nil
        updateHoverOverlay()
    end))

    local function hidePools()
        for _, f in ipairs(linePool1) do f.Visible = false end
        for _, f in ipairs(linePool2) do f.Visible = false end
        for _, f in ipairs(dotPool) do f.Visible = false end
        for _, f in ipairs(barPool) do f.Visible = false end
        ZeroLine.Visible = false
    end

    local function placeSeg(pool, idx, x1, y1, x2, y2, col, thick, z)
        local seg = getLine(pool, idx, z)
        local dx, dy = x2 - x1, y2 - y1
        local dist = math.sqrt(dx * dx + dy * dy)
        seg.Position = UDim2.fromOffset((x1 + x2) * 0.5, (y1 + y2) * 0.5)
        seg.Size = UDim2.fromOffset(math.max(2, dist + 1.5), thick)
        seg.Rotation = math.deg(math.atan2(dy, dx))
        seg.BackgroundColor3 = col
        seg.Visible = true
    end

    local function renderChart()
        for _, info in ipairs(chartButtons) do
            if info.key == "RESET" then
                info.btn.BackgroundColor3 = Color3.fromRGB(48, 36, 42)
                info.btn.TextColor3 = VC.Sub
            elseif info.key == chartMode then
                info.btn.BackgroundColor3 = (chartMode == "PROFIT") and VC.Green or ((chartMode == "SAHAM") and VC.Cyan or VC.Amber)
                info.btn.TextColor3 = Color3.fromRGB(10, 12, 18)
            else
                info.btn.BackgroundColor3 = Color3.fromRGB(28, 34, 48)
                info.btn.TextColor3 = VC.Sub
            end
        end

        hidePools()
        table.clear(lastPlottedCoords)

        local pw = PlotArea.AbsoluteSize.X
        local ph = PlotArea.AbsoluteSize.Y
        if pw < 30 or ph < 24 then return end

        local padX, padTop, padBot = 14, math.floor(ph * 0.10), math.floor(ph * 0.10)
        local usableW = math.max(10, pw - padX * 2)
        local usableH = math.max(10, ph - padTop - padBot)

        local data = (chartMode == "TRADES") and State.SellHistory or State.TradeHistory
        local n = #data
        if n == 0 then
            EmptyChartLbl.Visible = true
            EmptyChartLbl.Text = (chartMode == "TRADES")
                and "Belum ada transaksi SELL saham di sesi ini..."
                or "Menunggu history trade saham... (otomatis terisi saat saham aktif)"
            YMaxLbl.Text = "--"; YMidLbl.Text = "--"; YMinLbl.Text = "--"
            TStartLbl.Text = ""; TMidLbl.Text = ""; TEndLbl.Text = ""
            ChartStats.Text = "Arahkan mouse / klik grafik untuk detail tiap trade"
            ChartStats.TextColor3 = VC.Sub
            updateHoverOverlay()
            return
        end
        EmptyChartLbl.Visible = false

        TStartLbl.Text = tostring(data[1].timeStr or "")
        TMidLbl.Text = (n >= 3) and tostring(data[math.ceil(n / 2)].timeStr or "") or ""
        TEndLbl.Text = tostring(data[n].timeStr or "")

        local function yFromVal(v, minV, maxV)
            local span = math.max(1e-6, maxV - minV)
            local norm = math.clamp((v - minV) / span, 0, 1)
            return padTop + (1 - norm) * usableH
        end

        if chartMode == "TRADES" then
            -- Bar chart per SELL trade
            local minV, maxV = 0, 0
            local bestV, sumV, wins = -math.huge, 0, 0
            for i = 1, n do
                local p = tonumber(data[i].pnl) or 0
                if p < minV then minV = p end
                if p > maxV then maxV = p end
                if p > bestV then bestV = p end
                if p > 0 then wins = wins + 1 end
                sumV = sumV + p
            end
            if maxV == minV then maxV = maxV + 100 end
            local pad = (maxV - minV) * 0.12
            if minV < 0 then minV = minV - pad end
            if maxV > 0 then maxV = maxV + pad end
            YMaxLbl.Text = fmtSignedVal(maxV)
            YMidLbl.Text = fmtSignedVal((maxV + minV) * 0.5)
            YMinLbl.Text = fmtSignedVal(minV)

            local zeroY = yFromVal(0, minV, maxV)
            ZeroLine.Position = UDim2.fromOffset(0, math.floor(zeroY))
            ZeroLine.Visible = true

            local slotW = usableW / math.max(1, n)
            local barW = math.clamp(math.floor(slotW * 0.68), 4, 28)
            for i = 1, n do
                local rec = data[i]
                local p = tonumber(rec.pnl) or 0
                local cx = padX + (i - 0.5) * slotW
                local vy = yFromVal(p, minV, maxV)
                local topY = math.min(vy, zeroY)
                local h = math.max(3, math.abs(vy - zeroY))
                local bar = getBar(i)
                bar.Position = UDim2.fromOffset(math.floor(cx - barW * 0.5), math.floor(topY))
                bar.Size = UDim2.fromOffset(barW, math.floor(h))
                bar.BackgroundColor3 = (p >= 0) and VC.Green or VC.Red
                bar.Visible = true
                lastPlottedCoords[i] = { x = cx, y = vy, rec = rec }
            end
            local winPct = (n > 0) and (wins / n * 100) or 0
            ChartStats.Text = string.format(
                "Jual: %dx · Win %.0f%% · Total: %s · Terbaik: %s",
                n, winPct, fmtSignedVal(sumV), fmtSignedVal(bestV == -math.huge and 0 or bestV)
            )
            ChartStats.TextColor3 = (sumV >= 0) and VC.Green or VC.Red
        elseif chartMode == "SAHAM" then
            -- Dual line: Cyan = Total Saham, Amber = Total Alokasi
            local minV, maxV = math.huge, -math.huge
            for i = 1, n do
                local v1 = tonumber(data[i].totalVal) or 0
                local v2 = tonumber(data[i].totalCost) or 0
                if v1 < minV then minV = v1 end
                if v2 < minV then minV = v2 end
                if v1 > maxV then maxV = v1 end
                if v2 > maxV then maxV = v2 end
            end
            if minV == math.huge then minV, maxV = 0, 100 end
            if maxV <= minV then
                local bump = math.max(100, math.abs(maxV) * 0.10)
                minV = math.max(0, minV - bump)
                maxV = maxV + bump
            else
                local pad = (maxV - minV) * 0.08
                minV = math.max(0, minV - pad)
                maxV = maxV + pad
            end
            YMaxLbl.Text = Util.money(maxV)
            YMidLbl.Text = Util.money((maxV + minV) * 0.5)
            YMinLbl.Text = Util.money(minV)

            local px1, py1, px2, py2
            for i = 1, n do
                local rec = data[i]
                local x = (n == 1) and (padX + usableW * 0.5) or (padX + ((i - 1) / (n - 1)) * usableW)
                local yVal = yFromVal(tonumber(rec.totalVal) or 0, minV, maxV)
                local yCost = yFromVal(tonumber(rec.totalCost) or 0, minV, maxV)
                if i > 1 then
                    placeSeg(linePool2, i - 1, px2, py2, x, yCost, VC.Amber, 2, 4)
                    placeSeg(linePool1, i - 1, px1, py1, x, yVal, VC.Cyan, 2.5, 5)
                end
                local dot = getDot(i)
                local dSz = (rec.ev == "SELL" or rec.ev == "BUY" or i == n) and 7 or 4
                dot.Size = UDim2.fromOffset(dSz, dSz)
                dot.Position = UDim2.fromOffset(x, yVal)
                dot.BackgroundColor3 = (rec.ev == "SELL") and VC.Green or ((rec.ev == "BUY") and VC.Amber or VC.Cyan)
                dot.Visible = true
                lastPlottedCoords[i] = { x = x, y = yVal, rec = rec }
                px1, py1, px2, py2 = x, yVal, x, yCost
            end
            local last = data[n]
            ChartStats.Text = string.format(
                "Cyan Saham: %s · Kuning Alokasi: %s · Selisih: %s",
                Util.money(last.totalVal), Util.money(last.totalCost), fmtSignedVal(last.unrealized)
            )
            ChartStats.TextColor3 = VC.Sub
        else
            -- PROFIT mode: Cumulative Trade Profit Curve (Realized + Floating)
            local minV, maxV = math.huge, -math.huge
            for i = 1, n do
                local v = tonumber(data[i].cumProfit) or 0
                if v < minV then minV = v end
                if v > maxV then maxV = v end
            end
            if minV == math.huge then minV, maxV = 0, 100 end
            if maxV <= minV then
                local bump = math.max(100, math.abs(maxV) * 0.15)
                minV = minV - bump
                maxV = maxV + bump
            else
                local pad = (maxV - minV) * 0.10
                minV = minV - pad
                maxV = maxV + pad
            end
            YMaxLbl.Text = fmtSignedVal(maxV)
            YMidLbl.Text = fmtSignedVal((maxV + minV) * 0.5)
            YMinLbl.Text = fmtSignedVal(minV)

            if minV <= 0 and maxV >= 0 then
                ZeroLine.Position = UDim2.fromOffset(0, math.floor(yFromVal(0, minV, maxV)))
                ZeroLine.Visible = true
            end

            local lastVal = tonumber(data[n].cumProfit) or 0
            local curveCol = (lastVal >= 0) and VC.Green or VC.Red
            local prevX, prevY
            for i = 1, n do
                local rec = data[i]
                local v = tonumber(rec.cumProfit) or 0
                local x = (n == 1) and (padX + usableW * 0.5) or (padX + ((i - 1) / (n - 1)) * usableW)
                local y = yFromVal(v, minV, maxV)
                if i > 1 then
                    placeSeg(linePool1, i - 1, prevX, prevY, x, y, curveCol, 2.5, 5)
                end
                local dot = getDot(i)
                local isTrade = (rec.ev == "SELL" or rec.ev == "BUY")
                local dSz = isTrade and 7 or ((i == n) and 6 or 4)
                dot.Size = UDim2.fromOffset(dSz, dSz)
                dot.Position = UDim2.fromOffset(x, y)
                dot.BackgroundColor3 = (rec.ev == "SELL") and ((rec.pnl >= 0) and Color3.fromRGB(80, 255, 170) or VC.Red)
                    or ((rec.ev == "BUY") and VC.Amber or curveCol)
                dot.Visible = true
                lastPlottedCoords[i] = { x = x, y = y, rec = rec }
                prevX, prevY = x, y
            end
            local sold = tonumber(State.StockTradesSold) or 0
            local winPct = (sold > 0) and ((tonumber(State.StockWins) or 0) / sold * 100) or 0
            ChartStats.Text = string.format(
                "Total Profit: %s · Cair: %s (%dx · Win %.0f%%) · Hold: %s",
                fmtSignedVal(lastVal), fmtSignedVal(data[n].realized), sold, winPct, fmtSignedVal(data[n].unrealized)
            )
            ChartStats.TextColor3 = (lastVal >= 0) and VC.Green or VC.Red
        end
        updateHoverOverlay()
    end
    renderChartFn = renderChart
    Util.addConn(PlotArea:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        if State.VisualizerOpen then pcall(renderChart) end
    end))

    -- Bottom 44% of Right Column: Live Activity Logs
    local LogBox = Instance.new("Frame")
    LogBox.Position = UDim2.new(0, 0, 0.56, 6)
    LogBox.Size = UDim2.new(1, 0, 0.44, -6)
    LogBox.Parent = RightCol
    styleCard(LogBox, VC.Card)

    local LogTitle = Instance.new("TextLabel")
    LogTitle.BackgroundTransparency = 1
    LogTitle.Size = UDim2.new(1, 0, 0, 30)
    LogTitle.Font = Enum.Font.GothamBold
    LogTitle.TextSize = 20
    LogTitle.TextColor3 = VC.Green
    LogTitle.TextXAlignment = Enum.TextXAlignment.Left
    LogTitle.Text = "LIVE ACTIVITY LOGS (20 TERBARU)"
    LogTitle.Parent = LogBox

    local LogScroll = Instance.new("ScrollingFrame")
    LogScroll.Position = UDim2.fromOffset(0, 36)
    LogScroll.Size = UDim2.new(1, 0, 1, -36)
    LogScroll.BackgroundTransparency = 1
    LogScroll.BorderSizePixel = 0
    LogScroll.ScrollBarThickness = 6
    LogScroll.ScrollBarImageColor3 = VC.Stroke
    LogScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    LogScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    LogScroll.Parent = LogBox

    local VLog = Instance.new("TextLabel")
    VLog.BackgroundTransparency = 1
    VLog.Size = UDim2.new(1, -10, 0, 0)
    VLog.AutomaticSize = Enum.AutomaticSize.Y
    VLog.Font = Enum.Font.Code
    VLog.TextSize = 20
    VLog.TextColor3 = VC.Sub
    VLog.TextXAlignment = Enum.TextXAlignment.Left
    VLog.TextYAlignment = Enum.TextYAlignment.Top
    VLog.TextWrapped = true
    VLog.Text = "Belum ada log aktivitas..."
    VLog.Parent = LogScroll

    -- Dynamic 1080p / 2K (34" 1440p) / 4K DPI Scaler for Visualizer
    function Visualizer.applyScale()
        local cam = workspace.CurrentCamera
        local vpY = (cam and cam.ViewportSize.Y) or 1080
        local autoSc = math.clamp(vpY / 900, 1.0, 2.4)
        local sc = (type(Settings.UIScaleMode) == "number")
            and math.clamp(Settings.UIScaleMode * 1.08, 0.95, 2.4)
            or autoSc

        local hdrH = math.floor(68 * sc)
        Header.Size = UDim2.new(1, 0, 0, hdrH)
        Body.Position = UDim2.fromOffset(0, hdrH + 14)
        Body.Size = UDim2.new(1, 0, 1, -(hdrH + 14))

        local totalBtnW = 0
        local btnH = math.floor(34 * sc)
        local btnFont = math.floor(13 * sc)
        for _, info in ipairs(visButtons) do
            local w = math.floor(info.baseW * (sc / 1.35))
            info.btn.Size = UDim2.fromOffset(w, btnH)
            info.btn.TextSize = btnFont
            totalBtnW = totalBtnW + w + 10
        end
        BtnWrap.Size = UDim2.fromOffset(totalBtnW + 8, btnH + 4)
        TitleLbl.Size = UDim2.new(1, -(totalBtnW + 24), 0.55, 0)
        PresetLbl.Size = UDim2.new(1, -(totalBtnW + 24), 0.44, 0)

        local titleSz = math.floor(15 * sc)
        local bodySz = math.floor(15 * sc)
        local titleH = titleSz + 10
        GrpTitle.TextSize = titleSz
        GrpTitle.Size = UDim2.new(1, 0, 0, titleH)
        GrpScroll.Position = UDim2.fromOffset(0, titleH + 6)
        GrpScroll.Size = UDim2.new(1, 0, 1, -(titleH + 6))
        VGroupInfo.TextSize = bodySz

        LogTitle.TextSize = titleSz
        LogTitle.Size = UDim2.new(1, 0, 0, titleH)
        LogScroll.Position = UDim2.fromOffset(0, titleH + 6)
        LogScroll.Size = UDim2.new(1, 0, 1, -(titleH + 6))
        VLog.TextSize = bodySz

        local cHdrH = titleH + 4
        local cStatH = math.floor(14 * sc) + 4
        local cTimeH = math.floor(12 * sc) + 4
        local cBtnH = math.floor(20 * sc)
        local cBtnFont = math.floor(10.5 * sc)
        local cBtnTotalW = 0
        for _, info in ipairs(chartButtons) do
            local bw = math.floor(info.baseW * (sc / 1.15))
            info.btn.Size = UDim2.fromOffset(bw, cBtnH)
            info.btn.TextSize = cBtnFont
            cBtnTotalW = cBtnTotalW + bw + 6
        end
        ChartHdr.Size = UDim2.new(1, 0, 0, cHdrH)
        ChartBtnWrap.Size = UDim2.fromOffset(cBtnTotalW + 4, cBtnH + 2)
        ChartTitle.TextSize = titleSz
        ChartTitle.Size = UDim2.new(1, -(cBtnTotalW + 12), 1, 0)
        ChartStats.Position = UDim2.fromOffset(0, cHdrH + 2)
        ChartStats.Size = UDim2.new(1, 0, 0, cStatH)
        ChartStats.TextSize = math.floor(12 * sc)
        local bodyTop = cHdrH + cStatH + 6
        ChartBody.Position = UDim2.fromOffset(0, bodyTop)
        ChartBody.Size = UDim2.new(1, 0, 1, -(bodyTop + cTimeH + 2))
        local yAxisW = math.floor(68 * sc)
        YAxisCol.Size = UDim2.new(0, yAxisW, 1, 0)
        PlotArea.Position = UDim2.fromOffset(yAxisW + 4, 0)
        PlotArea.Size = UDim2.new(1, -(yAxisW + 4), 1, 0)
        TimeAxis.Position = UDim2.new(0, yAxisW + 4, 1, -cTimeH)
        TimeAxis.Size = UDim2.new(1, -(yAxisW + 4), 0, cTimeH)
        local axFont = math.floor(11 * sc)
        YMaxLbl.TextSize = axFont; YMidLbl.TextSize = axFont; YMinLbl.TextSize = axFont
        TStartLbl.TextSize = axFont; TMidLbl.TextSize = axFont; TEndLbl.TextSize = axFont
        TooltipLbl.TextSize = math.floor(12 * sc)
        EmptyChartLbl.TextSize = math.floor(13 * sc)
        if State.VisualizerOpen and renderChartFn then
            task.defer(function()
                if State.VisualizerOpen and renderChartFn then pcall(renderChartFn) end
            end)
        end
    end
    Visualizer.applyScale()

    function Visualizer.syncButtons()
        VisSweepBtn.BackgroundColor3 = Settings.AutoSweepAllPlayers and VC.Purple or Color3.fromRGB(48, 54, 70)
        VisSweepBtn.Text = Settings.AutoSweepAllPlayers and "🌐 BORONG: ON" or "🌐 BORONG: OFF"
        VisProxyBtn.BackgroundColor3 = Settings.AutoBuyProxy and VC.Amber or Color3.fromRGB(48, 54, 70)
        VisProxyBtn.Text = Settings.AutoBuyProxy and "🤝 PROXY: ON" or "🤝 PROXY: OFF"
        VisMasterStopBtn.BackgroundColor3 = State.MasterStopRunning and VC.Amber or Color3.fromRGB(205, 42, 58)
        VisMasterStopBtn.Text = State.MasterStopRunning and "⏳ JUAL SEMUA..." or "⛔ MASTER STOP"
        VisPauseBtn.BackgroundColor3 = State.Paused and VC.Green or VC.Amber
        VisPauseBtn.Text = State.Paused and "▶ START" or "⏸ PAUSE"
        VisFpsBtn.BackgroundColor3 = Settings.UltraFPS and VC.Green or VC.Accent
        VisFpsBtn.Text = Settings.UltraFPS and "3D: OFF" or "3D: ON"
    end

    function Visualizer.updateActivity()
        VPhase.Text = State.PhaseText
        VPhase.TextColor3 = State.PhaseColor
        VAction.Text = State.ActionText
        VProg.Text = State.ProgressText
    end

    function Visualizer.refresh(st)
        PresetLbl.Text = "Active Preset: " .. tostring(State.ActivePreset)
        VLog.Text = (#State.Logs > 0) and table.concat(State.Logs, "\n") or "Belum ada log aktivitas..."
        Visualizer.updateActivity()
        Visualizer.syncButtons()
        if type(st) ~= "table" then return end

        local grpW = math.max(tonumber(st.groupWorth) or 0, tonumber(st.netWorth) or 0)
        local cash = tonumber(st.cash) or 0
        local net = (type(st.pnl) == "table" and tonumber(st.pnl.net)) or 0
        local debt = Economy.debtAmount(st)
        local curRank, nextRank = Util.rankFor(grpW)
        local sec = Util.secondsToNextTick(st)
        local rate = (State.EmaDelta and State.EmaDelta > 0) and State.EmaDelta or math.max(0, net)
        local proj1h = grpW + (rate * (3600 / (GameData.Config.TICK_SECONDS or 30)))

        VWorth.Text = Util.money(grpW)
        VRank.Text = string.format("%s · Est 1j: %s", curRank.name, Util.money(proj1h))
        VCash.Text = Util.money(cash)
        VDebt.Text = string.format("Debt: %s · Spend: %s", Util.money(debt), Util.money(Util.spendableCash(st, false)))
        VNet.Text = (net >= 0 and "+" or "") .. Util.money(net)
        VNet.TextColor3 = net >= 0 and VC.Green or VC.Red
        VTick.Text = string.format("%s · Next tick: %ds", tostring(st.name or "Main"), math.floor(sec))

        local eg = type(st.endgame) == "table" and st.endgame or nil
        local leg = (eg and type(eg.legacy) == "table") and eg.legacy or nil
        local pts = math.floor(tonumber(leg and leg.points) or 0)
        local totLv, maxLv = 0, 24
        if eg and type(eg.projects) == "table" then
            maxLv = 0
            for _, p in ipairs(eg.projects) do
                if type(p) == "table" and p.id then
                    local pm = math.max(1, math.floor(tonumber(p.max) or 3))
                    totLv = totLv + math.clamp(math.floor(tonumber(p.level) or 0), 0, pm)
                    maxLv = maxLv + pm
                end
            end
            if maxLv == 0 then maxLv = 24 end
        end
        local syn = Economy.synergyInfo(st)
        VLeg.Text = string.format("%d / 100 Legacy", pts)
        VMega.Text = string.format("Mega: %d/%d · Income x%.1f · Syn %d/%d", totLv, maxLv, 1 + pts * (GameData.Endgame.LEGACY_INCOME or 0.1), syn.count, syn.max)

        -- Progress bar (Gate $1T before unlock, Rank progress after unlock)
        local gate = (eg and tonumber(eg.unlockAt)) or (GameData.Endgame.MEGA_UNLOCK or 1e12)
        local barPct = (grpW < gate)
            and math.clamp(grpW / math.max(1, gate), 0, 1)
            or (nextRank and math.clamp((grpW - curRank.worth) / math.max(1, nextRank.worth - curRank.worth), 0, 1) or 1)
        VBarFill.Size = UDim2.fromScale(barPct, 1)

        -- Group Stock Summary (Simpel & Jelas: Total Saham, Total Alokasi, Total Keuntungan)
        local function fmtSigned(n)
            n = tonumber(n) or 0
            return (n >= 0 and "+" or "") .. Util.money(n)
        end
        local stk = Market.getGroupStockSummary(st)
        VStock.Text = Util.money(stk.totalVal)
        VStock.TextColor3 = (stk.unrealized < 0) and VC.Red or ((stk.unrealized > 0) and VC.Green or VC.Cyan)
        VStockSub.Text = string.format(
            "Alokasi: %s · Untung: %s",
            Util.money(stk.totalCost), fmtSigned(stk.unrealized)
        )
        VStockSub.TextColor3 = (stk.unrealized > 0) and VC.Green or ((stk.unrealized < 0) and VC.Red or VC.Sub)

        -- Build crisp Group + Directors + Portfolio breakdown
        local infoLines = {}
        table.insert(infoLines, "BOARDROOM : " .. tostring(State.DirectorSummary))
        local wlCnt, pHeldCnt, pHeldVal = Market.getProxySummary(st)
        table.insert(infoLines, string.format("PROXY     : [%s] · %d target · Pegang %d (%s)", Settings.AutoBuyProxy and "SNIPE 1.5s" or "OFF", wlCnt, pHeldCnt, Util.money(pHeldVal)))
        table.insert(infoLines, string.format("BORONG SV : [%s] · %d sv unik · %d diborong", Settings.AutoSweepAllPlayers and "AUTO HOP" or "OFF", ServerHop.visitedCount(), State.SweepBoughtThisServer or 0))
        table.insert(infoLines, "-----------------------------------------")
        table.insert(infoLines, string.format("TOTAL SAHAM     : %s (%d saham)", Util.money(stk.totalVal), stk.totalCount))
        table.insert(infoLines, string.format("TOTAL ALOKASI   : %s", Util.money(stk.totalCost)))
        table.insert(infoLines, string.format("TOTAL KEUNTUNGAN: %s (%+.1f%%)", fmtSigned(stk.unrealized), stk.unrealizedPct))
        table.insert(infoLines, "-----------------------------------------")

        local grp = type(st.group) == "table" and st.group or nil
        if grp and type(grp.companies) == "table" and #grp.companies > 0 then
            table.insert(infoLines, string.format("PERUSAHAAN GRUP (%d/%d Sub Slots):", tonumber(grp.used) or 0, tonumber(grp.slots) or 0))
            for _, c in ipairs(grp.companies) do
                if type(c) == "table" and c.id then
                    local cid = tostring(c.id)
                    local tag = (c.isMain == true) and "[MAIN]" or "[SUB] "
                    local tel = (c.isMain == true) and State.MainSnap or State.SubTelemetry[cid]
                    local uStr = tel and string.format("%d/%d%s", tel.totalUnits or 0, tel.maxUnits or 80, tel.isFullyMaxed and " MAX" or "") or "--"
                    local cProf = tonumber(c.profit) or 0
                    local ch = stk.byCid[cid]
                    local shmStr = (ch and ch.val > 0)
                        and string.format("%s (%s)", Util.money(ch.val), fmtSigned(ch.unrealized))
                        or "$0"
                    table.insert(infoLines, string.format(
                        "%s %-10s | Cash %-7s | Shm %-16s | %s%s/t | %s",
                        tag, tostring(c.name or cid):sub(1, 10), Util.money(c.cash or 0), shmStr,
                        cProf >= 0 and "+" or "", Util.money(cProf), uStr
                    ))
                end
            end
        else
            local snap = State.MainSnap
            table.insert(infoLines, string.format("[MAIN] %s | Shm: %s (%s) | Units: %d/%d",
                tostring(st.name or "Main"), Util.money(stk.totalVal), fmtSigned(stk.unrealized),
                snap and snap.totalUnits or 0, snap and snap.maxUnits or 80))
        end
        VGroupInfo.Text = table.concat(infoLines, "\n")
        if renderChartFn then pcall(renderChartFn) end
    end

    function Visualizer.setOpen(open)
        State.VisualizerOpen = (open == true)
        VisGui.Enabled = State.VisualizerOpen
        if State.VisualizerOpen then
            Visualizer.applyScale()
            Visualizer.refresh(State.Latest)
            task.defer(function()
                if State.VisualizerOpen and renderChartFn then pcall(renderChartFn) end
            end)
        end
    end

    function Visualizer.toggle()
        Visualizer.setOpen(not State.VisualizerOpen)
    end
end

-- ============================================================================
-- 11. EVENT-DRIVEN STATE LISTENER, ANTI-AFK, MAIN LOOP & CLEAN TEARDOWN
-- ============================================================================
local function onServerState(newState)
    if not State.Alive or type(newState) ~= "table" then return end
    State.Latest = newState
    State.LastStateAt = os.clock()
    State.SpentLocal = 0
    State.SpentLocalCid = Util.cid(newState)
    if newState.isSub ~= true then
        State.SpentMain = 0
    end
    pcall(Market.recordHoldings, newState)
    pcall(Market.recordTradeEvent, "LIVE", "-", 0, 0, newState)
    pcall(UI.refreshTelemetry, newState)
    if State.VisualizerOpen then
        pcall(Visualizer.refresh, newState)
    end
end

-- Subscribe to real-time State RemoteEvent + fetch initial state
do
    local stateEv = Util.getRemote("State")
    if stateEv and stateEv:IsA("RemoteEvent") then
        Util.addConn(stateEv.OnClientEvent:Connect(onServerState))
    end
    task.spawn(function()
        local initSt = Util.invoke("GetState")
        if type(initSt) == "table" then onServerState(initSt) end
    end)
end

-- Anti-AFK Listener
Util.addConn(LocalPlayer.Idled:Connect(function()
    if State.Alive and Settings.AntiAFK and Services.VirtualUser then
        pcall(function()
            Services.VirtualUser:CaptureController()
            Services.VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end))

-- Auto-load per-account config if present & clear HopPending marker cleanly
task.defer(function()
    if State.Alive then
        if ConfigStore.hasFileAPI() then
            pcall(function()
                if isfile(HOP_PENDING_PATH) then
                    if type(delfile) == "function" then delfile(HOP_PENDING_PATH) else writefile(HOP_PENDING_PATH, "{}") end
                end
            end)
        end
        ConfigStore.loadCustomPresets()
        local loadedCfg = ConfigStore.load(UI.Main, false)
        if not loadedCfg and Settings.AutoExecute then
            pcall(ConfigStore.setupAutoExec, true, false)
        end
        pcall(ConfigStore.updateAutoExecStatusUI)
        if type(UI.syncPresetDropdown) == "function" then pcall(UI.syncPresetDropdown, State.ActivePreset) end
    end
end)

-- Smooth 1-second Next-Tick countdown updater
task.spawn(function()
    while State.Alive do
        local st = State.Latest
        if type(st) == "table" and st.hasCompany == true and UI.TickLbl and UI.TickLbl.Parent then
            local secLeft = Util.secondsToNextTick(st)
            UI.TickLbl.Text = string.format("%s · %ds", tostring(st.name or "Main"):sub(1, 12), math.floor(secLeft))
            if State.VisualizerOpen and type(Visualizer.refresh) == "function" then
                pcall(Visualizer.refresh, st)
            end
        end
        task.wait(1.0)
    end
end)

-- Main Automation Orchestrator Loop
task.spawn(function()
    while State.Alive do
        local delaySec = math.clamp(tonumber(Settings.LoopDelay) or 1.4, 0.8, 5.0)
        if not State.Paused then
            local st = State.Latest
            if type(st) ~= "table" then
                local fetched = Util.invoke("GetState")
                if type(fetched) == "table" then onServerState(fetched); st = fetched end
            end

            if type(st) == "table" then
                if st.hasCompany ~= true then
                    pcall(Engine.onboarding, st)
                else
                    -- Keep snapshot telemetry fresh even when AutoBuild is OFF
                    pcall(Economy.snapshot, st)
                    -- Ensure we run main-company engines when on Main
                    pcall(Engine.freebies, st)
                    if st.isSub ~= true then
                        local didPrestige = false
                        local okP, resP = pcall(Engine.sellEmpire, st)
                        if okP and resP == true then didPrestige = true end

                        if not didPrestige then
                            st = Util.freshState() or st
                            -- Priority 0: Auto Borong Saham Semua Player + Server Hop (if enabled)
                            if Settings.AutoSweepAllPlayers then
                                pcall(ServerHop.runSweep, st)
                                if State.Hopping then
                                    task.wait(delaySec)
                                    continue
                                end
                                st = Util.freshState() or st
                            end
                            -- Priority 1: Snipe live Player Whitelist stocks (works even if AutoStocks NPC is OFF & survives target reset!)
                            if Settings.AutoBuyProxy then
                                pcall(Market.buyPlayerTargets, st)
                                st = Util.freshState() or st
                            end
                            pcall(Engine.boardroom, st)
                            pcall(Engine.megaprojects, st)
                            pcall(Engine.goPublic, st)
                            pcall(Engine.manageLoan, st)
                            pcall(Engine.synergyDeals, st)
                            pcall(Engine.buySubsidiaries, st)
                            pcall(Engine.propertyArbitrage, st)
                            pcall(Engine.build, st)
                            st = Util.freshState() or st
                            pcall(Engine.upgrade, st)
                            pcall(Engine.research, st)
                            pcall(Engine.pricing, st)
                            pcall(Engine.contracts, st, false)
                            pcall(Engine.fundSubsidiaries, Util.freshState() or st)
                            pcall(Market.tradeCycle, Util.freshState() or st)
                            pcall(Engine.cycleSubsidiaries, Util.freshState() or st)
                        end
                    else
                        -- If user manually switched to a Sub, manage it cleanly
                        pcall(Engine.manageLoan, st)
                        pcall(Engine.propertyArbitrage, st)
                        pcall(Engine.build, st)
                        pcall(Engine.upgrade, Util.freshState() or st)
                        pcall(Engine.pricing, st)
                        pcall(Engine.contracts, st, false)
                        if Settings.AutoStocks and Settings.SubAutoStocks then pcall(Market.tradeCycle, Util.freshState() or st) end
                    end
                    pcall(UI.refreshTelemetry, Util.freshState() or st)
                    if UI.TabPages and UI.TabPages.Market and UI.TabPages.Market.Visible and type(Market.refreshProxyPicker) == "function" then
                        pcall(Market.refreshProxyPicker, false, false)
                    end
                    if State.VisualizerOpen then pcall(Visualizer.refresh, Util.freshState() or st) end
                end
            end
        end
        task.wait(delaySec)
    end
end)

-- Clean Shutdown / Re-execution Teardown
local function cleanup()
    if not State.Alive then return end
    State.Alive = false
    State.Paused = true
    State.VisualizerOpen = false
    if Settings.SaveConfig then pcall(ConfigStore.save, UI.Main, true) end
    if State.RenderingOff then pcall(function() Services.RunService:Set3dRenderingEnabled(true) end) end
    for _, conn in ipairs(State.Connections) do pcall(function() conn:Disconnect() end) end
    table.clear(State.Connections)
    if Visualizer.ScreenGui and Visualizer.ScreenGui.Parent then Visualizer.ScreenGui:Destroy() end
    if UI.ScreenGui and UI.ScreenGui.Parent then UI.ScreenGui:Destroy() end
end

Env.__NexusCorpHubCleanup = cleanup
Util.addConn(UI.CloseBtn.Activated:Connect(cleanup))
Util.log("Serika Engineering v4.0 PURE QUANT (100% No Debt) siap! Pilih Preset 1-3 di tab Overview.")
