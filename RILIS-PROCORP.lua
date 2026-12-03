--[[
    CORPORATE: Business Empire - Full Auto Manager Hub + Black-Screen Interactive Visualizer
    PART 1 / 4 (V5.4 FINAL — AUDITED ZERO-BUG · 0->100 LEGACY -> 7x ∞ PUMP EDITION)
- Gabungkan berurutan: PART 1 -> PART 2 -> PART 3 -> PART 4 dalam 1 file .lua
- Zero FPS Drop · Kompatibel 100% Semua Executor External Roblox · Panel UI Lawas 100% Utuh
]]

if not game:IsLoaded() then
    pcall(function() game.Loaded:Wait() end)
end

-- Cleanup previous instance if re-executed
local Env = (type(getgenv) == "function" and getgenv()) or _G
if type(Env.__CorporateHubCleanup) == "function" then
    pcall(Env.__CorporateHubCleanup)
end

-- Services
local S = {
    Players = game:GetService("Players"),
    ReplicatedStorage = game:GetService("ReplicatedStorage"),
    RunService = game:GetService("RunService"),
    UserInputService = game:GetService("UserInputService"),
    GuiService = game:GetService("GuiService"),
    HttpService = game:GetService("HttpService"),
    CoreGui = game:GetService("CoreGui"),
    VirtualUser = nil,
    VirtualInputManager = nil,
}
pcall(function() S.VirtualUser = game:GetService("VirtualUser") end)
pcall(function() S.VirtualInputManager = game:GetService("VirtualInputManager") end)

local LocalPlayer = S.Players.LocalPlayer
while not LocalPlayer do
    task.wait(0.1)
    LocalPlayer = S.Players.LocalPlayer
end

local RemotesFolder = S.ReplicatedStorage:WaitForChild("Remotes", 20)
if not RemotesFolder then
    warn("[CorporateHub] ReplicatedStorage.Remotes tidak ditemukan.")
    return
end

-- 1:1 Exact Fallback (Shared.Config, Shared.Boardroom, Shared.Endgame & Shared.Extras)
local FallbackConfig = {
    TICK_SECONDS = 30, TICKS_PER_MONTH = 30, MARKET_EPOCH = 1760000000,
    MAX_UNITS = 80, MAX_LEVEL = 5, LEVEL_OUTPUT = 0.25,
    UPGRADE_COST = 0.5, RESALE = 0.7, SPOT_PRICE = 0.5, PRICE_MIN = 0.5,
    PRICE_MAX = 2.5, PRICE_STEP = 0.05, NPC_STOCK_PRICE = 0.95, SHIPPING = 0.04,
    DEMAND_AT_REF = 0.9, REGION_POOL = 250000, BRAND_CAP = 0.3, MARKETING_BRAND = 0.01,
    FINANCE_CREDIT = 0.03, LOAN_RATE = 0.002, LOAN_MAX_RATIO = 0.5, OVERDRAFT_RATE = 0.005,
    TOTAL_SHARES = 1000000000, SHARE_FEE = 0.0025, IPO_MIN_WORTH = 1000000,
    FLOAT_OPTIONS = { 0.1, 0.25, 0.5 }, NPC_IPO_TAKE = 0.3, CONTRACT_PENALTY = 0.5,
    CONTRACT_CANCEL_FEE = 0.15, CONTRACT_BONUS = 0.1, BROKER_PRICE = 1.15, CONTRACT_SLOTS = 3,
    RESEARCH_MAX = 10, RESEARCH_GROWTH = 2.6, SUB_SLOTS_AT = { 500000, 5000000, 50000000, 500000000 },
    SUB_MAX = 6, SUB_MIN_SEED = 100000, SUB_FEE = 25000, WAGE = 16, PROPERTY_SALE_FEE = 0.05,
    ACQUISITION_PREMIUM = 1.2, ACQUISITION_CAPITAL = 0.05,
    LOGOS = { "🏢", "🚀", "🌐", "⚡", "🦁", "💎", "🍔", "👟", "📱", "🛋️", "🌿", "🔥" },
    REGION_ORDER = { "NA", "EU", "AS", "SA", "ME" },
    Regions = {
        NA = { name = "North America", demand = 1.15, material = 1.05, wage = 1.30, tax = 0.21 },
        EU = { name = "Europe",        demand = 1.10, material = 1.05, wage = 1.20, tax = 0.24 },
        AS = { name = "Asia-Pacific",  demand = 1.00, material = 0.85, wage = 0.80, tax = 0.20 },
        SA = { name = "South America", demand = 0.85, material = 0.95, wage = 0.70, tax = 0.25 },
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
    UNIT_KIND_ORDER = { "factory", "store", "media", "property" },
    UnitKinds = {
        factory = { name = "Factory", usesProduct = true, tiers = {
            { name = "Workshop", cost = 11000, capacity = 2000, staff = 5, upkeep = 50, unlock = 0 },
            { name = "Factory", cost = 90000, capacity = 15000, staff = 30, upkeep = 300, unlock = 100000 },
            { name = "Industrial Plant", cost = 700000, capacity = 110000, staff = 160, upkeep = 1800, unlock = 750000 },
            { name = "Megafactory", cost = 5000000, capacity = 750000, staff = 850, upkeep = 11000, unlock = 5000000 },
            { name = "Gigafactory", cost = 40000000, capacity = 6200000, staff = 4200, upkeep = 85000, unlock = 25000000 },
            { name = "Global Production Hub", cost = 320000000, capacity = 52000000, staff = 21000, upkeep = 650000, unlock = 250000000 },
        }},
        store = { name = "Store", usesProduct = true, tiers = {
            { name = "Corner Shop", cost = 12000, capacity = 2000, staff = 3, upkeep = 70, unlock = 0 },
            { name = "Retail Store", cost = 95000, capacity = 15000, staff = 18, upkeep = 450, unlock = 100000 },
            { name = "Department Store", cost = 720000, capacity = 110000, staff = 100, upkeep = 2800, unlock = 750000 },
            { name = "Retail Chain", cost = 5200000, capacity = 750000, staff = 550, upkeep = 17000, unlock = 5000000 },
            { name = "Hypermarket Group", cost = 42000000, capacity = 6200000, staff = 2800, upkeep = 130000, unlock = 25000000 },
            { name = "Global Retail Empire", cost = 330000000, capacity = 52000000, staff = 14000, upkeep = 1000000, unlock = 250000000 },
        }},
        media = { name = "Media", usesProduct = false, tiers = {
            { name = "Blog Network", cost = 8000, revenue = 230, brand = 0.02, staff = 2, upkeep = 30, unlock = 0 },
            { name = "Radio Station", cost = 70000, revenue = 1900, brand = 0.04, staff = 12, upkeep = 250, unlock = 100000 },
            { name = "TV Channel", cost = 550000, revenue = 14500, brand = 0.06, staff = 70, upkeep = 1700, unlock = 750000 },
            { name = "Media Empire", cost = 4000000, revenue = 100000, brand = 0.08, staff = 380, upkeep = 11000, unlock = 5000000 },
            { name = "Streaming Platform", cost = 32000000, revenue = 820000, brand = 0.10, staff = 2000, upkeep = 90000, unlock = 25000000 },
            { name = "Media Conglomerate", cost = 260000000, revenue = 6900000, brand = 0.12, staff = 10000, upkeep = 700000, unlock = 250000000 },
        }},
        property = { name = "Real Estate", usesProduct = false, tiers = {
            { name = "Apartment", cost = 30000, rent = 260, staff = 1, upkeep = 26, unlock = 0 },
            { name = "Office Building", cost = 250000, rent = 2100, staff = 6, upkeep = 210, unlock = 100000 },
            { name = "Shopping Mall", cost = 2000000, rent = 16500, staff = 40, upkeep = 1650, unlock = 750000 },
            { name = "Skyscraper", cost = 15000000, rent = 120000, staff = 200, upkeep = 12000, unlock = 5000000 },
            { name = "Business District", cost = 120000000, rent = 1000000, staff = 900, upkeep = 100000, unlock = 25000000 },
            { name = "Smart City", cost = 950000000, rent = 8200000, staff = 4500, upkeep = 820000, unlock = 250000000 },
        }},
    },
    ACQUISITIONS = {
        { id = "sunrise",  name = "Sunrise Grocers",    unlock = 500000,     units = { { kind = "factory", tier = 2, level = 2, count = 2 }, { kind = "store", tier = 2, level = 2, count = 2 } } },
        { id = "velvet",   name = "Velvet Threads",     unlock = 1500000,    units = { { kind = "factory", tier = 3, level = 1, count = 1 }, { kind = "store", tier = 3, level = 1, count = 2 }, { kind = "media", tier = 2, level = 2, count = 1 } } },
        { id = "circuit",  name = "Circuit Works",      unlock = 4000000,    units = { { kind = "factory", tier = 3, level = 3, count = 2 }, { kind = "store", tier = 3, level = 2, count = 2 } } },
        { id = "hearth",   name = "Hearth & Home",      unlock = 10000000,   units = { { kind = "factory", tier = 4, level = 1, count = 1 }, { kind = "store", tier = 4, level = 1, count = 1 }, { kind = "property", tier = 3, level = 2, count = 1 } } },
        { id = "apex",     name = "Apex Autoworks",     unlock = 20000000,   units = { { kind = "factory", tier = 4, level = 2, count = 2 }, { kind = "store", tier = 4, level = 2, count = 2 }, { kind = "media", tier = 3, level = 1, count = 1 } } },
        { id = "vitalis",  name = "Vitalis Biotech",    unlock = 60000000,   units = { { kind = "factory", tier = 5, level = 1, count = 1 }, { kind = "store", tier = 5, level = 1, count = 1 } } },
        { id = "lumen",    name = "Lumen Broadcasting", unlock = 80000000,   units = { { kind = "media", tier = 5, level = 2, count = 1 }, { kind = "media", tier = 5, level = 1, count = 1 }, { kind = "media", tier = 4, level = 3, count = 1 } } },
        { id = "crescent", name = "Crescent Estates",   unlock = 150000000,  units = { { kind = "property", tier = 5, level = 2, count = 1 }, { kind = "property", tier = 5, level = 1, count = 1 } } },
        { id = "solaris",  name = "Solaris Power",      unlock = 400000000,  units = { { kind = "factory", tier = 6, level = 1, count = 1 }, { kind = "store", tier = 6, level = 1, count = 1 } } },
        { id = "titan",    name = "Titan Conglomerate", unlock = 1500000000, units = { { kind = "factory", tier = 6, level = 2, count = 1 }, { kind = "store", tier = 6, level = 2, count = 1 }, { kind = "media", tier = 6, level = 1, count = 1 }, { kind = "property", tier = 6, level = 1, count = 1 } } },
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
}

local FallbackBoardroom = {
    DIRECTORS = {
        { id = "g", name = "Victoria Hale",   role = "Growth Director",  initials = "VH", color = "primary" },
        { id = "p", name = "Marcus Chen",     role = "Finance Director", initials = "MC", color = "green" },
        { id = "b", name = "Amara Okafor",    role = "Brand Director",   initials = "AO", color = "purple" },
        { id = "s", name = "Sofia Lindqvist", role = "Shareholder Rep",  initials = "SL", color = "orange" },
    },
    PERK_AT = 70, PERK_AT_CHAIRMAN = 50, PERK = 0.05,
    MOOD_WIN = 12, MOOD_MISS = 10, RIVAL_WAR_PRICE = 0.95,
    RIVAL_BUY_BOOST = 0.06, RIVAL_BUY_TICKS = 30, RIVAL_AD_HIT = 50,
    MEETING_EVERY = 10, SYNERGY = 0.05, SYNERGY_MAX = 5,
    SYNERGY_BUY = 0.05, SYNERGY_KEEP = 0.02, SELLER_BUILDS = 2,
    PREMIUM_AFTER = 60, PREMIUM_CAP = 1,
    DEAL_MIN_PCT = 80, DEAL_MAX_PCT = 150, DEAL_STEP_PCT = 5,
    DEAL_MIN_TICKS = 60, DEAL_MIN_UNITS = 3, DEAL_MIN_VALUE = 25000,
}

local FallbackEndgame = {
    MEGA_UNLOCK = 1e12, MEGA_LEVELS = 3, MEGA_GROWTH = 3, MEGA_BUILD_GROWTH = 1.5,
    LEGACY_MIN = 1e12, LEGACY_MAX = 100, LEGACY_INCOME = 0.1, LEGACY_CASH = 50000,
    PROJECT_ORDER = { "satellite", "mining", "fusion", "arcology", "hyperloop", "elevator", "lunar", "mars" },
}

local FallbackExtras = {
    RACE = { origin = 345600, week = 604800, minBase = 1000000 },
}

local GameConfig, BoardroomConfig, EndgameConfig, ExtrasConfig = FallbackConfig, FallbackBoardroom, FallbackEndgame, FallbackExtras
do
    local shared = S.ReplicatedStorage:WaitForChild("Shared", 5)
    if shared then
        local function tryRequire(name)
            local ok, mod = pcall(function()
                local o = shared:WaitForChild(name, 5)
                return (o and o:IsA("ModuleScript")) and require(o) or nil
            end)
            return (ok and type(mod) == "table") and mod or nil
        end
        local modC = tryRequire("Config")
        if modC and modC.Products then GameConfig = modC end
        local modB = tryRequire("Boardroom")
        if modB and type(modB.DIRECTORS) == "table" then BoardroomConfig = modB end
        local modE = tryRequire("Endgame")
        if modE and tonumber(modE.MEGA_UNLOCK) then EndgameConfig = modE end
        local modX = tryRequire("Extras")
        if modX and type(modX.RACE) == "table" then ExtrasConfig = modX end
    end
end

local RankMilestones = {
    { worth = 0,    name = "🌱 Startup Founder" },
    { worth = 1e5,  name = "💼 Business Owner" },
    { worth = 5e5,  name = "👔 Executive" },
    { worth = 1e6,  name = "💎 Millionaire" },
    { worth = 1e7,  name = "🎩 Tycoon" },
    { worth = 1e8,  name = "🌐 Mogul" },
    { worth = 1e9,  name = "🏛️ Billionaire" },
    { worth = 1e10, name = "🏙️ Magnate" },
    { worth = 1e12, name = "🌍 Trillionaire" },
    { worth = 1e14, name = "🪐 Global Titan" },
    { worth = 1e15, name = "🚀 Interplanetary CEO" },
}

local USER_ID_TAG = tostring((LocalPlayer and LocalPlayer.UserId) or "default")
local CONFIG_FILE = "CorporateHub_Config_" .. USER_ID_TAG .. ".json"
local AUTOEXEC_FILE = "CorporateHub_AutoExec.lua"
local EMPIRE_START_WORTH = tonumber(EndgameConfig.MEGA_UNLOCK) or 1e12

local Runtime = {
    Alive = true,
    BotPaused = false,
    VisualizerOpen = false,
    LatestState = nil,
    LastStateTime = 0,
    LocalSpentCash = 0,
    LocalSpentMain = 0,
    LocalSpentCid = "",
    MainIsMaxed = false,
    MainNeedsEmpireCash = false,
    MainNextMegaCost = 0,
    MainSnapshot = nil,
    SavingForTier = {},
    DirectorCashFloor = {},
    DirectorNoDebtHold = false,
    LastGradualRepayTick = {},
    DebtHighWaterLimit = {},
    StockState = {},
    CachedRawMarket = nil,
    CachedMarket = nil,
    CachedMarketTime = 0,
    OracleVerified = true,
    OracleCheckedAt = 0,
    CachedDeals = nil,
    CachedDealsTime = 0,
    DealsMember = false,
    DealsHidden = 0,
    DealsInsider = 600,
    SubTelemetry = {},
    DirectorSummary = "",
    ActivePresetName = "Custom",
    OnStateRefreshed = nil,
    OnVisualizerRefresh = nil,
    OnLogUpdated = nil,
    OnMasterEngineSync = nil,
    KiteActive = false,
    KiteLastSummary = "Siap (butuh >=3 prsh & Finance Lv1+)",
    KitePhase = "IDLE",
    RemoteCache = {},
    Connections = {},
    Cooldowns = {},
    Logs = {},
    AdTracker = setmetatable({}, { __mode = "k" }),
    AdCurrentlyOpen = false,
    SubCreatedAt = {},
    SubLossStreak = {},
    SubLossLastTick = {},
    OpenUnitSig = 0,
    BulkOpenSupported = true,
    TakeLoanSig = 0,
    RepaySig = 0,
    CancelContractSig = 0,
    GroupNameIdx = 1,
    RenderingDisabled = false,
    IsCyclingSubs = false,
    LastProjTick = nil,
    LastProjWorth = nil,
    LastProjTime = 0,
    EmaDeltaPerTick = nil,
    SampleCount = 0,
    ConfigSavePending = false,
    AutoExecQueued = false,
    IsLoadingConfig = false,
    BotActivity = {
        phaseText = "🚀 FASE EKSPANSI (< $1T)",
        phaseColor = Color3.fromRGB(96, 175, 255),
        actionText = "Menunggu siklus otomasi V5.4 (0->100 Legacy -> 7x ∞ Pump)...",
        progressText = "Gate $1T: 0.0% · Main: 0/80 · Mega: 0/24",
    },
}

-- 100% Backward-Compatible V5.4 Settings Schema (7-Meta + Debt-Kiting Blitz + 7x Parallel ∞ Pump)
local Settings = {
    LoopDelay = 1.5,
    ReservePct = 0,
    AutoDailyGoals = true,
    AutoFreeRewards = true,
    BuffStackClubWarp = true,
    AutoDeclineDuel = true,
    AutoCreateCompany = false,
    AutoAds = false,
    AutoCloseAd = true,
    AutoBuild = false,
    AutoBuildMode = "Smart",
    AutoCoLocateFactories = true,
    AutoPropertyArbitrage = true,
    AutoReplaceOld = false,
    AutoContracts = false,
    SubContractMode = "SafeSurplus",
    AutoUpgrade = false,
    AutoResearch = false,
    AutoMegaproject = false,
    AutoIPO = false,
    IPOFloatPct = 0.50,
    IPOTimingMode = "Instant",
    AutoSellEmpire = false,
    AutoSellEmpireMode = "Fast1",
    LegacyTargetPts = 100,             -- Stop spam reset otomatis di 100/100 Legacy (11x Income)
    AutoSwitchEndgameAtCap = true,     -- Otomatis pindah ke 7x ∞ Pumping saat cap tercapai
    AutoRaceReset = false,
    AutoBoardroom = false,
    KeepDirectorMood = true,
    DirectorMoodTarget = 80,
    AutoRepayLoan = false,
    AutoTakeLoan = false,
    LoanTargetPct = 1.00,
    SmartGradualRepay = false,
    GradualRepayPct = 0.20,
    GradualRepayEveryTicks = 8,
    -- === V5.4 DEBT-KITING BLITZ & 7x ∞ PUMP ENGINE ===
    AutoDebtKite = false,
    KiteTargetCash = 25000000000,          -- Smart Cap default: $25B (hingga $1Qi)
    KiteShellCushionPct = 0.015,           -- Anti-Overdraft Shield: 1.5% utang ditinggal di tiap cangkang
    KiteAutoFinance = true,                -- Auto-Snowball Finance R&D ke Lv 10 selama kiting
    KiteAutoOracleCombo = true,            -- Combo Debt-Kited Oracle: parkir hasil kiting ke saham NPC slope tinggi
    KiteInflatedIPO = false,               -- Combo Mega-Inflated Main IPO (Gate 85% kas + 72% worth & valuation)
    KiteAutoUnwind = true,                 -- Auto-Unwind & Instant Full Unwind pasca Mega-IPO
    KiteInfinitePump = false,              -- Pumping tak terbatas pasca 100/100 Legacy (Interplanetary CEO -> ∞)
    SubInfiniteSweep = true,               -- 7x Parallel Oracle Sweep: 6 Sub maxed tahan $750B utk trading 100% serentak
    EndgameMegaIPOCap = 10000000000000000, -- Target kas kiting Mega-IPO saat Legacy mentok 100/100 ($10Qa)
    -- === SUBSIDIARIES & MARKET ===
    AutoCycleSubs = false,
    AutoFundSubs = false,
    SubFundMode = "MaxedOverflow",
    SubFundPct = 1.00,
    AutoBuySubs = false,
    SubBuyMode = "AcquireAndFound",
    AutoSynergyDeals = false,
    SynergyMaxBudgetPct = 0.50,
    AutoFlipSubs = false,
    AutoSellSubs = false,
    SubSellMode = "UpgradeSlot",
    AutoPricing = false,
    PriceMode = "Auto",
    SelKind = "factory",
    SelTier = 1,
    SelRegion = "AS",
    SelProd = "food",
    AutoStocks = false,
    StockUseOracle = true,
    StockParkSavings = true,
    SubAutoStocks = true,
    StockAllocPct = 0.20,
    StockBuyDipPct = 0.90,
    StockSellMinProfitPct = 0.05,
    AutoBuyProxy = false,
    ProxyWhitelist = "",
    ProxyAllocPct = 0.80,
    ProjMode = "Linear",
    ProjCustomTicks = 100,
    AntiAFK = true,
    SaveConfig = true,
    AutoExecute = true,
    UltraFPS = false,
    LowMotion = false,
}

local UI = {
    LogLabel = nil, CashLabel = nil, WorthLabel = nil, ProfitLabel = nil,
    TickLabel = nil, MarketInfoLabel = nil, MarketSubLabel = nil,
    ProxyStatusLabel = nil, DirectorMoodLabel = nil, StatusDot = nil,
    ConfigStatusLabel = nil, SynergyStatusLabel = nil,
    MasterStopBtn = nil, KiteStatusLabel = nil,
    Proj = {
        CurrentWorth = nil, RatePerTick = nil, RateSource = nil,
        RankHeader = nil, RankMeta = nil, RankBarFill = nil, Rows = {},
        CustomTitle = nil, CustomWorth = nil, CustomDetail = nil,
        ActivityPhase = nil, ActivityAction = nil, ActivityProgress = nil,
    },
}

-- Shared Top-Level Namespaces (Total top-level locals = 29 / 200)
local U = {}
local ConfigMgr = {}
local LogicHelper = {}
local Auto = {}
local Stock = {}
local Kite = {}
local Vis = {}
local UIControls = {}
local scheduleConfigSave = nil

-- ==========================================
-- UTILITIES, MASTER ENGINE STOP/START & LIVE ACTIVITY REPORTER
-- ==========================================
function U.getUnitKindDef(kind)
    return (GameConfig.UnitKinds and GameConfig.UnitKinds[kind])
        or (FallbackConfig.UnitKinds and FallbackConfig.UnitKinds[kind])
end

function U.addConn(conn)
    if conn then table.insert(Runtime.Connections, conn) end
    return conn
end

function U.countEntries(tbl)
    if type(tbl) ~= "table" then return 0 end
    local n = 0
    for _ in pairs(tbl) do n = n + 1 end
    return n
end

function U.getServerNow()
    local ok, t = pcall(function() return workspace:GetServerTimeNow() end)
    if ok and type(t) == "number" and t == t and t > 0 then return t end
    return os.time()
end

function U.formatMoney(n)
    n = tonumber(n) or 0
    if n ~= n or n == math.huge or n == -math.huge then return "$0" end
    local sign = n < 0 and "-" or ""
    local abs = math.abs(n)
    if abs >= 1e27 then return string.format("%s$%.2e", sign, abs)
    elseif abs >= 1e24 then return string.format("%s$%.2fSp", sign, abs / 1e24)
    elseif abs >= 1e21 then return string.format("%s$%.2fSx", sign, abs / 1e21)
    elseif abs >= 1e18 then return string.format("%s$%.2fQi", sign, abs / 1e18)
    elseif abs >= 1e15 then return string.format("%s$%.2fQa", sign, abs / 1e15)
    elseif abs >= 1e12 then return string.format("%s$%.2fT", sign, abs / 1e12)
    elseif abs >= 1e9 then return string.format("%s$%.2fB", sign, abs / 1e9)
    elseif abs >= 1e6 then return string.format("%s$%.2fM", sign, abs / 1e6)
    elseif abs >= 1e3 then return string.format("%s$%.1fK", sign, abs / 1e3)
    else return string.format("%s$%.0f", sign, abs) end
end

function U.getSplitFactor(rawPrice)
    local p = tonumber(rawPrice) or 0
    if p == p and p > 500 and p ~= math.huge then
        return (p / 500) ^ 0.75
    end
    return 1
end

function U.formatSharePrice(p)
    p = tonumber(p) or 0
    if p ~= p or p == math.huge or p == -math.huge then return "$0.00" end
    local shown = p / U.getSplitFactor(p)
    if shown >= 1e6 then return U.formatMoney(shown)
    elseif shown >= 1 then return string.format("$%.2f", shown)
    elseif shown >= 0.01 then return string.format("$%.3f", shown)
    elseif shown >= 0.0001 then return string.format("$%.5f", shown)
    elseif shown > 0 then return string.format("$%.7f", shown)
    else return "$0.00" end
end

function U.formatDurationFromTicks(ticks)
    local sec = math.max(0, (tonumber(ticks) or 0) * (GameConfig.TICK_SECONDS or 30))
    if sec < 60 then return string.format("%d dtk", math.floor(sec))
    elseif sec < 3600 then
        local m = sec / 60
        return (m == math.floor(m)) and string.format("%d mnt", m) or string.format("%.1f mnt", m)
    elseif sec < 86400 then
        local h = sec / 3600
        return (math.abs(h - math.floor(h)) < 0.05) and string.format("%d jam", math.floor(h + 0.5)) or string.format("%.1f jam", h)
    else
        local d = sec / 86400
        return (d > 99) and ">99 hari" or string.format("%.1f hari", d)
    end
end

function U.getRankInfo(worth)
    worth = tonumber(worth) or 0
    local idx = 1
    for i, r in ipairs(RankMilestones) do
        if worth >= r.worth then idx = i end
    end
    return RankMilestones[idx], RankMilestones[idx + 1]
end

function U.getCid(state)
    return (type(state) == "table" and state.companyId ~= nil) and tostring(state.companyId) or "main"
end

function U.roundStep(val, step)
    step = step or 0.05
    return math.floor((val / step) + 0.5) * step
end

function U.onCooldown(key, duration)
    local now = os.clock()
    local expiry = Runtime.Cooldowns[key]
    if expiry and now < expiry then return true end
    Runtime.Cooldowns[key] = now + (duration or 3)
    return false
end

function U.setCooldown(key, duration)
    Runtime.Cooldowns[key] = os.clock() + (duration or 10)
end

function U.isCooldownReady(key)
    local expiry = Runtime.Cooldowns[key]
    return (not expiry) or (os.clock() >= expiry)
end

function U.getRemote(name)
    local cached = Runtime.RemoteCache[name]
    if cached and cached.Parent then return cached end
    local obj = RemotesFolder:FindFirstChild(name)
    if obj then Runtime.RemoteCache[name] = obj end
    return obj
end

function U.safeInvoke(name, ...)
    local rf = U.getRemote(name)
    if not rf or not rf:IsA("RemoteFunction") then
        return false, "Remote tidak ditemukan: " .. tostring(name)
    end
    local args = table.pack(...)
    local ok, r1, r2, r3, r4, r5 = pcall(function()
        return rf:InvokeServer(table.unpack(args, 1, args.n))
    end)
    if not ok then return false, tostring(r1) end
    return r1, r2, r3, r4, r5
end

function U.pushLog(msg)
    local stamp = os.date("%H:%M:%S")
    table.insert(Runtime.Logs, 1, string.format("[%s] %s", stamp, tostring(msg)))
    if #Runtime.Logs > 12 then table.remove(Runtime.Logs) end
    if UI.LogLabel and UI.LogLabel.Parent then
        UI.LogLabel.Text = table.concat(Runtime.Logs, "\n")
    end
    if type(Runtime.OnLogUpdated) == "function" then
        pcall(Runtime.OnLogUpdated)
    end
end

-- Master Stop / Resume Engine (sinkron tombol STOP MESIN di atas panel, StatusDot & Visualizer)
function U.setMasterEnginePaused(paused, sourceTag)
    local target = (paused == true)
    if Runtime.BotPaused == target then
        if type(Runtime.OnMasterEngineSync) == "function" then pcall(Runtime.OnMasterEngineSync) end
        return
    end
    Runtime.BotPaused = target
    if target then
        Runtime.KiteActive = false
        Runtime.KitePhase = "STOPPED"
        U.setBotActivity("⏹ MESIN DIHENTIKAN (Semua otomasi & kiting berhenti)")
    else
        Runtime.KitePhase = "IDLE"
        U.setBotActivity("▶ MESIN AKTIF — Melanjutkan otomasi V5.4...")
    end
    U.refreshBotActivity(Runtime.LatestState)
    if type(Runtime.OnMasterEngineSync) == "function" then pcall(Runtime.OnMasterEngineSync) end
    if Runtime.VisualizerOpen and type(Vis.syncButtons) == "function" then pcall(Vis.syncButtons) end
    local src = sourceTag and (" (" .. tostring(sourceTag) .. ")") or ""
    U.pushLog(target and ("⏹ STOP MESIN AKTIF" .. src) or ("▶ MESIN DIJALANKAN KEMBALI" .. src))
end

function U.getFreshState()
    local st = Runtime.LatestState
    return (type(st) == "table" and st.hasCompany == true) and st or nil
end

function U.waitForStateUpdate(prevTime, maxWait, expectedCid)
    local waited, cap = 0, maxWait or 0.55
    while Runtime.Alive and waited < cap do
        local cur = Runtime.LatestState
        if Runtime.LastStateTime > prevTime and type(cur) == "table" then
            if not expectedCid or tostring(cur.companyId) == expectedCid then return cur end
        end
        task.wait(0.05)
        waited = waited + 0.05
    end
    local cur = Runtime.LatestState
    if type(cur) == "table" and (not expectedCid or tostring(cur.companyId) == expectedCid) then
        return cur
    end
    return nil
end

function U.trackSpend(state, amount, isMainCash)
    amount = tonumber(amount) or 0
    if amount <= 0 then return end
    local cid = U.getCid(state)
    if Runtime.LocalSpentCid ~= cid then
        Runtime.LocalSpentCid = cid
        Runtime.LocalSpentCash = 0
    end
    if isMainCash then
        Runtime.LocalSpentMain = Runtime.LocalSpentMain + amount
        if type(state) == "table" and state.isSub ~= true then
            Runtime.LocalSpentCash = Runtime.LocalSpentCash + amount
        end
    else
        Runtime.LocalSpentCash = Runtime.LocalSpentCash + amount
        if type(state) == "table" and state.isSub ~= true then
            Runtime.LocalSpentMain = Runtime.LocalSpentMain + amount
        end
    end
end

function U.getOperatingCushion(state)
    if type(state) ~= "table" then return 0 end
    local unitCount = type(state.units) == "table" and U.countEntries(state.units) or 0
    if unitCount < 2 then return 0 end

    local rawCash = tonumber(state.cash) or 0
    local pnl = type(state.pnl) == "table" and state.pnl or nil
    local netProfit = (pnl and tonumber(pnl.net)) or 0

    if Settings.ReservePct <= 0.001 then
        if netProfit >= 0 then return 0 end
        return math.min(math.abs(netProfit) * 2, math.max(0, rawCash * 0.15))
    end

    local opCost = 0
    if pnl then
        local wages = math.abs(tonumber(pnl.wages) or 0)
        local mats = math.abs(tonumber(pnl.materials) or tonumber(pnl.material) or 0)
        local upkeep = math.abs(tonumber(pnl.upkeep) or tonumber(pnl.overhead) or 0)
        local expenses = math.abs(tonumber(pnl.costs) or tonumber(pnl.expenses) or 0)
        opCost = math.max(expenses, wages + mats + upkeep)
    end
    if state.isSub == true then
        return math.min(math.max(opCost * 0.65, math.min(rawCash * 0.05, 50000)), math.max(0, rawCash * 0.25))
    end
    return opCost * 0.25
end

function U.getSpendableCash(state, useMainCash)
    if type(state) ~= "table" then return 0 end
    local cid = U.getCid(state)
    local rawCash = tonumber(state.cash) or 0
    local spent = (Runtime.LocalSpentCid == cid) and Runtime.LocalSpentCash or 0

    if useMainCash and type(state.group) == "table" and type(state.group.mainCash) == "number" then
        rawCash = state.group.mainCash
        spent = Runtime.LocalSpentMain
    end

    local effectiveCash = rawCash - spent
    if effectiveCash <= 0 then return 0 end
    local reserveFloor = rawCash * Settings.ReservePct
    local cushion = (not useMainCash) and U.getOperatingCushion(state) or 0
    local dirFloor = (Settings.KeepDirectorMood and (useMainCash or state.isSub ~= true))
        and (tonumber(Runtime.DirectorCashFloor.main) or 0) or 0

    -- Lindungi bantalan bunga Anti-Overdraft saat utang kiting masih ada (berlaku utk local & mainCash)
    local debtCushion = 0
    if Settings.AutoDebtKite and ((not useMainCash) or (state.isSub ~= true)) then
        local myDebt = LogicHelper.getDebtAmount(state)
        if myDebt > 0 then
            debtCushion = math.floor(myDebt * math.clamp(tonumber(Settings.KiteShellCushionPct) or 0.015, 0.005, 0.05))
            if debtCushion > effectiveCash * 0.25 then debtCushion = math.floor(effectiveCash * 0.15) end
        end
    end
    return math.max(0, effectiveCash - math.max(reserveFloor, cushion, dirFloor, debtCushion))
end

function U.getSecondsToNextTick(state)
    local tickSec = tonumber(GameConfig.TICK_SECONDS) or 30
    local attrTick = S.ReplicatedStorage:GetAttribute("NextTick")
    if type(attrTick) == "number" then
        return math.clamp(attrTick - U.getServerNow(), 0, tickSec), true
    end
    state = state or Runtime.LatestState
    if type(state) == "table" then
        local elapsed = math.max(0, os.clock() - (Runtime.LastStateTime or os.clock()))
        local nextTs = tonumber(state.nextTick) or tonumber(state.nextTickAt)
        if nextTs and nextTs > 1e9 then
            return math.clamp((nextTs - (tonumber(state.now) or os.time())) - elapsed, 0, tickSec), true
        end
        local rem = tonumber(state.tickLeft) or tonumber(state.untilTick)
        if rem and rem >= 0 and rem <= tickSec then
            return math.max(0, rem - elapsed), true
        end
    end
    return 15, false
end

function U.isPreTickGuardWindow(state)
    local secLeft, isValid = U.getSecondsToNextTick(state)
    return (isValid and secLeft <= 4.0), secLeft
end

function U.setBotActivity(actionText)
    if type(actionText) ~= "string" or actionText == "" then return end
    local act = Runtime.BotActivity
    if act.actionText == actionText then return end
    act.actionText = actionText
    if UI.Proj and UI.Proj.ActivityAction and UI.Proj.ActivityAction.Parent then
        UI.Proj.ActivityAction.Text = actionText
    end
    if Runtime.VisualizerOpen and type(Vis.updateActivityOnly) == "function" then
        pcall(Vis.updateActivityOnly)
    end
end

function U.refreshBotActivity(state)
    state = state or Runtime.LatestState
    local act = Runtime.BotActivity
    if Runtime.BotPaused then
        act.phaseText = "⏹ MESIN BERHENTI (STOPPED)"
        act.phaseColor = Color3.fromRGB(239, 68, 68)
    elseif Runtime.KiteActive then
        act.phaseText = "⚡ DEBT-KITING BLITZ AKTIF (" .. tostring(Runtime.KitePhase) .. ")"
        act.phaseColor = Color3.fromRGB(251, 191, 36)
    elseif type(state) ~= "table" or state.hasCompany ~= true then
        act.phaseText = "⏳ MENUNGGU PERUSAHAAN"
        act.phaseColor = Color3.fromRGB(178, 193, 212)
        act.progressText = "Belum ada perusahaan aktif"
    else
        local grpWorth = math.max(tonumber(state.groupWorth) or 0, tonumber(state.netWorth) or 0)
        local eg = type(state.endgame) == "table" and state.endgame or nil
        local leg = (eg and type(eg.legacy) == "table") and eg.legacy or nil
        local gateWorth = math.max(1, (eg and tonumber(eg.unlockAt)) or EMPIRE_START_WORTH)
        local maxProjLvl = tonumber(EndgameConfig.MEGA_LEVELS) or 3

        local totalLv, maxLv = 0, 24
        if eg and type(eg.projects) == "table" then
            maxLv = 0
            for _, proj in ipairs(eg.projects) do
                if type(proj) == "table" and type(proj.id) == "string" then
                    local pMax = math.max(1, math.floor(tonumber(proj.max) or maxProjLvl))
                    totalLv = totalLv + math.clamp(math.floor(tonumber(proj.level) or 0), 0, pMax)
                    maxLv = maxLv + pMax
                end
            end
            if maxLv == 0 then maxLv = 24 end
        end

        local mainSnap = Runtime.MainSnapshot
        local mainUnits = (mainSnap and mainSnap.totalUnits)
            or (state.isSub ~= true and type(state.units) == "table" and U.countEntries(state.units)) or 0
        local mainMax = (mainSnap and mainSnap.maxUnits) or (tonumber(state.maxUnits) or (GameConfig.MAX_UNITS or 80))

        local subTotal, subMaxedCnt = 0, 0
        if type(state.group) == "table" and type(state.group.companies) == "table" then
            for _, comp in ipairs(state.group.companies) do
                if type(comp) == "table" and comp.id and comp.isMain ~= true then
                    subTotal = subTotal + 1
                    local t = Runtime.SubTelemetry[tostring(comp.id)]
                    if t and t.isFullyMaxed then subMaxedCnt = subMaxedCnt + 1 end
                end
            end
        end

        local syn = LogicHelper.getSynergyMetrics(state)
        local synStr = (syn.count > 0) and string.format(" · Syn %d/%d", syn.count, syn.max) or ""
        local inf7x = LogicHelper.isGroupInfSweepReady(state)

        local canSellNow = Settings.AutoSellEmpire and leg and leg.maxed ~= true and leg.canSell == true and (tonumber(leg.earn) or 0) >= 1
        local empireUnlocked = (eg and eg.unlocked == true) or (grpWorth >= gateWorth)
        if canSellNow then
            act.phaseText = string.format("⭐ FASE PRESTIGE (+%d Legacy Siap Jual)", math.floor(tonumber(leg.earn) or 1))
            act.phaseColor = Color3.fromRGB(251, 191, 36)
        elseif inf7x then
            act.phaseText = string.format("🚀 FASE 7x ∞ PUMP (Interplanetary CEO · %d/%d Lv)", totalLv, maxLv)
            act.phaseColor = Color3.fromRGB(251, 191, 36)
        elseif Settings.KiteInfinitePump and not Settings.AutoSellEmpire and grpWorth >= 1e15 then
            act.phaseText = string.format("🚀 FASE ∞ PUMP (Interplanetary CEO · %d/%d Lv)", totalLv, maxLv)
            act.phaseColor = Color3.fromRGB(251, 191, 36)
        elseif empireUnlocked and Settings.AutoMegaproject then
            act.phaseText = string.format("🏛️ FASE EMPIRE (>= %s · %d/%d Lv)", U.formatMoney(gateWorth), totalLv, maxLv)
            act.phaseColor = Color3.fromRGB(192, 132, 252)
        elseif mainUnits >= mainMax and not Runtime.MainIsMaxed then
            act.phaseText = string.format("⬆️ FASE UPGRADE GELOMBANG (%d/%d Penuh)", mainUnits, mainMax)
            act.phaseColor = Color3.fromRGB(22, 185, 122)
        else
            act.phaseText = string.format("🚀 FASE EKSPANSI (< %s · Isi %d Slot T6)", U.formatMoney(gateWorth), mainMax)
            act.phaseColor = Color3.fromRGB(96, 175, 255)
        end

        local gatePct = math.min(100, (grpWorth / gateWorth) * 100)
        local subStr = (subTotal > 0) and string.format(" · Subs: %d/%d Max", subMaxedCnt, subTotal) or ""
        act.progressText = string.format(
            "Gate %s: %.1f%% (%s)%s%s · Main: %d/%d · Mega: %d/%d",
            U.formatMoney(gateWorth), gatePct, U.formatMoney(grpWorth), subStr, synStr, mainUnits, mainMax, totalLv, maxLv
        )
    end

    if UI.Proj then
        if UI.Proj.ActivityPhase and UI.Proj.ActivityPhase.Parent then
            UI.Proj.ActivityPhase.Text = act.phaseText
            UI.Proj.ActivityPhase.TextColor3 = act.phaseColor
        end
        if UI.Proj.ActivityAction and UI.Proj.ActivityAction.Parent then
            UI.Proj.ActivityAction.Text = act.actionText
        end
        if UI.Proj.ActivityProgress and UI.Proj.ActivityProgress.Parent then
            UI.Proj.ActivityProgress.Text = act.progressText
        end
    end
    if Runtime.VisualizerOpen and type(Vis.updateActivityOnly) == "function" then
        pcall(Vis.updateActivityOnly)
    end
end

function U.applyUltraFPS(enabled, silent)
    Settings.UltraFPS = enabled == true
    Runtime.RenderingDisabled = Settings.UltraFPS
    pcall(function() S.RunService:Set3dRenderingEnabled(not Settings.UltraFPS) end)
    if not silent then U.pushLog(Settings.UltraFPS and "3D Rendering OFF (Ultra FPS)" or "3D Rendering ON") end
    if Runtime.VisualizerOpen and type(Vis.syncButtons) == "function" then pcall(Vis.syncButtons) end
end

function U.applyLowMotion(enabled, silent)
    Settings.LowMotion = enabled == true
    U.safeInvoke("SaveSettings", { motion = Settings.LowMotion and "reduced" or "full", ticker = not Settings.LowMotion })
    if not silent then U.pushLog(Settings.LowMotion and "Game motion reduced" or "Game motion restored") end
end

function U.resetRunTrackersForPrestige()
    table.clear(Runtime.SavingForTier)
    table.clear(Runtime.SubTelemetry)
    table.clear(Runtime.LastGradualRepayTick)
    table.clear(Runtime.DebtHighWaterLimit)
    table.clear(Runtime.StockState)
    table.clear(Runtime.SubCreatedAt)
    table.clear(Runtime.SubLossStreak)
    table.clear(Runtime.SubLossLastTick)
    for k in pairs(Runtime.Cooldowns) do
        if type(k) == "string" and k:sub(1, 11) ~= "FreeReward_" then Runtime.Cooldowns[k] = nil end
    end
    Runtime.DirectorCashFloor.main = 0
    Runtime.DirectorNoDebtHold = false
    Runtime.MainIsMaxed = false
    Runtime.MainNeedsEmpireCash = false
    Runtime.MainNextMegaCost = 0
    Runtime.MainSnapshot = nil
    Runtime.LocalSpentCash = 0
    Runtime.LocalSpentMain = 0
    Runtime.GroupNameIdx = 1
    Runtime.CachedDeals = nil
    Runtime.CachedDealsTime = 0
    Runtime.LastProjTick = nil
    Runtime.LastProjWorth = nil
    Runtime.EmaDeltaPerTick = nil
    Runtime.SampleCount = 0
    Runtime.KiteActive = false
    Runtime.KitePhase = Runtime.BotPaused and "STOPPED" or "IDLE"
    U.setBotActivity("⭐ Prestige baru dimulai! Membangun ulang dari awal...")
end

-- ==========================================
-- PER-ACCOUNT CONFIG MANAGER (ISOLATED BY USERID · 100% BACKWARD COMPATIBLE)
-- ==========================================
do
    local function getQueueOnTeleport()
        if type(queue_on_teleport) == "function" then return queue_on_teleport end
        if type(queueonteleport) == "function" then return queueonteleport end
        if type(syn) == "table" and type(syn.queue_on_teleport) == "function" then return syn.queue_on_teleport end
        if type(fluxus) == "table" and type(fluxus.queue_on_teleport) == "function" then return fluxus.queue_on_teleport end
        return nil
    end

    function ConfigMgr.hasFileAPI()
        return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
    end

    function ConfigMgr.setStatus(msg, color)
        if UI.ConfigStatusLabel and UI.ConfigStatusLabel.Parent then
            UI.ConfigStatusLabel.Text = tostring(msg)
            if color then UI.ConfigStatusLabel.TextColor3 = color end
        end
    end

    function ConfigMgr.save(mainFrame, silent)
        if not ConfigMgr.hasFileAPI() then
            if not silent then
                U.pushLog("Save Config: executor tidak support writefile")
                ConfigMgr.setStatus("Status: Executor tidak mendukung file save")
            end
            return false
        end
        local payload = {
            version = 28, userId = USER_ID_TAG, activePreset = Runtime.ActivePresetName, settings = {},
            panelSize = mainFrame and { mainFrame.Size.X.Offset, mainFrame.Size.Y.Offset } or nil,
        }
        for k, v in pairs(Settings) do
            local tv = type(v)
            if tv == "boolean" or tv == "number" or tv == "string" then payload.settings[k] = v end
        end
        local okEnc, encoded = pcall(S.HttpService.JSONEncode, S.HttpService, payload)
        if not okEnc or type(encoded) ~= "string" then return false end
        local okWrite, err = pcall(writefile, CONFIG_FILE, encoded)
        if okWrite then
            ConfigMgr.setStatus("Status: Tersimpan (" .. os.date("%H:%M:%S") .. ") · " .. CONFIG_FILE)
            if not silent then U.pushLog("Config per-akun disimpan: " .. CONFIG_FILE) end
            return true
        end
        if not silent then U.pushLog("Save Config err: " .. tostring(err)) end
        return false
    end

    function ConfigMgr.setupAutoExecute(silent)
        if not Settings.AutoExecute then Runtime.AutoExecQueued = false return false end
        local qot = getQueueOnTeleport()
        if qot and not Runtime.AutoExecQueued then
            local code = (type(Env.CorporateHubLoader) == "string" and Env.CorporateHubLoader ~= "") and Env.CorporateHubLoader or nil
            if not code and ConfigMgr.hasFileAPI() then
                local okEx, exists = pcall(isfile, AUTOEXEC_FILE)
                if okEx and exists then
                    code = string.format('if isfile and isfile(%q) then loadstring(readfile(%q))() end', AUTOEXEC_FILE, AUTOEXEC_FILE)
                end
            end
            if code and pcall(qot, code) then
                Runtime.AutoExecQueued = true
                if not silent then U.pushLog("Auto Execute: aktif untuk teleport/rejoin!") end
                return true
            end
        end
        if not silent then U.pushLog("Auto Execute: Auto-Load Config per-akun aktif!") end
        return true
    end

    function ConfigMgr.load(uiControls, mainFrame, updateScaleFn, forceLoad)
        if not ConfigMgr.hasFileAPI() then
            ConfigMgr.setStatus("Status: Ready (File API tidak tersedia)")
            return false
        end
        local okEx, exists = pcall(isfile, CONFIG_FILE)
        if not okEx or not exists then
            ConfigMgr.setStatus("Status: Belum ada config (" .. USER_ID_TAG .. ")")
            return false
        end
        local okRead, raw = pcall(readfile, CONFIG_FILE)
        if not okRead or type(raw) ~= "string" or raw == "" then return false end
        local okDec, data = pcall(S.HttpService.JSONDecode, S.HttpService, raw)
        if not okDec or type(data) ~= "table" or type(data.settings) ~= "table" then return false end

        if not forceLoad and data.settings.AutoExecute == false then
            Settings.AutoExecute = false
            if uiControls.AutoExecute then uiControls.AutoExecute.set(false, false) end
            ConfigMgr.setStatus("Status: Config ada (Auto Execute OFF - klik Muat Config)")
            return false
        end

        Runtime.IsLoadingConfig = true
        if type(data.activePreset) == "string" and data.activePreset ~= "" then
            Runtime.ActivePresetName = data.activePreset
        end
        for key, val in pairs(data.settings) do
            if Settings[key] ~= nil then
                local ctrl = uiControls[key]
                if ctrl and type(ctrl.set) == "function" then ctrl.set(val, false) else Settings[key] = val end
            end
        end
        if mainFrame and type(data.panelSize) == "table" then
            local w, h = tonumber(data.panelSize[1]), tonumber(data.panelSize[2])
            if w and h then
                mainFrame.Size = UDim2.fromOffset(math.clamp(w, 400, 920), math.clamp(h, 365, 760))
                if updateScaleFn then updateScaleFn() end
            end
        end
        Runtime.IsLoadingConfig = false

        U.applyUltraFPS(Settings.UltraFPS, true)
        if Settings.LowMotion then task.spawn(U.applyLowMotion, true, true) end
        if Settings.AutoExecute then ConfigMgr.setupAutoExecute(true) end
        ConfigMgr.setStatus(forceLoad and ("Status: Dimuat (" .. os.date("%H:%M:%S") .. ")") or ("Status: Auto-load sukses · " .. CONFIG_FILE))
        U.pushLog(forceLoad and "Config per-akun dimuat!" or "Auto Execute: Config per-akun dimuat!")
        return true
    end
end

-- ==========================================
-- V5.4 EXACT-MATH LOGIC HELPERS (ALL 7-META + 7x ∞ SWEEP + EARLY SPRINT + KITING)
-- ==========================================
LogicHelper.BestProductPriority = { "pharma", "energy", "auto", "luxury", "food", "electronics", "furniture", "apparel" }
LogicHelper.StoreRegionPriority = { "NA", "EU", "AS", "SA", "ME" }

function LogicHelper.getResearchEntry(state, resId)
    if type(state) ~= "table" or type(state.research) ~= "table" or type(resId) ~= "string" then return nil end
    local res = state.research
    if type(res[resId]) == "table" then return res[resId] end
    for _, info in pairs(res) do
        if type(info) == "table" and info.id == resId then return info end
    end
    return nil
end

function LogicHelper.getResearchLevel(state, resId)
    local entry = LogicHelper.getResearchEntry(state, resId)
    return (entry and math.max(0, math.floor(tonumber(entry.level) or 0))) or 0
end

function LogicHelper.getBoostValue(state, key, fallback)
    if type(state) == "table" and type(state.boosts) == "table" then
        local v = tonumber(state.boosts[key])
        if v and v == v and v > 0 then return v end
    end
    return fallback or 1.0
end

function LogicHelper.isCompanyListed(state)
    if type(state) ~= "table" then return false end
    local cid = U.getCid(state)
    if state.listed ~= nil and tostring(state.listed) == cid then return true end
    if type(state.deals) == "table" and type(state.deals.listed) == "table" then
        return state.deals.listed.id ~= nil and tostring(state.deals.listed.id) == cid
    end
    return false
end

function LogicHelper.getUnlockWorth(state)
    return math.max(tonumber(state.unlockWorth) or 0, tonumber(state.groupWorth) or 0, tonumber(state.netWorth) or 0)
end

function LogicHelper.getHighestUnlockedTier(kind, worth)
    local kindDef = U.getUnitKindDef(kind)
    if not kindDef or type(kindDef.tiers) ~= "table" then return 1, nil end
    local bestIdx, bestDef = 1, kindDef.tiers[1]
    for i, t in ipairs(kindDef.tiers) do
        if (tonumber(t.unlock) or 0) <= worth then bestIdx, bestDef = i, t end
    end
    return bestIdx, bestDef
end

-- V5.4 Debt-Kiting Mathematical Metrics (cek syarat r > 1/(k-1), total debt, target cap & highest-debt shell)
function LogicHelper.getDebtKiteMetrics(state)
    local out = {
        compCount = 0, finLvl = 0, creditRatio = 0.50, minRatio = 1.0,
        canExplode = false, totalCash = 0, totalDebt = 0, maxCashComp = nil,
        highestDebtComp = nil, mainId = nil, targetCash = tonumber(Settings.KiteTargetCash) or 25000000000,
        companies = {},
    }
    if type(state) ~= "table" then return out end

    out.finLvl = LogicHelper.getResearchLevel(state, "finance")
    local baseRatio = tonumber(GameConfig.LOAN_MAX_RATIO) or 0.50
    local perFin = tonumber(GameConfig.FINANCE_CREDIT) or 0.03
    out.creditRatio = baseRatio + (out.finLvl * perFin)

    local grp = type(state.group) == "table" and state.group or nil
    if grp and type(grp.companies) == "table" then
        for _, c in ipairs(grp.companies) do
            if type(c) == "table" and c.id then
                local cid = tostring(c.id)
                local cash = math.max(0, tonumber(c.cash) or 0)
                local debt = math.max(0, tonumber(c.debt) or 0)
                local worth = tonumber(c.netWorth) or 0
                local profit = tonumber(c.profit) or 0
                local isMain = (c.isMain == true)
                if isMain then out.mainId = cid end

                local isListed = (state.listed ~= nil and tostring(state.listed) == cid)
                if not isListed then
                    local entry = {
                        id = cid, name = tostring(c.name or cid), isMain = isMain,
                        cash = cash, debt = debt, worth = worth, profit = profit,
                    }
                    table.insert(out.companies, entry)
                    out.totalCash = out.totalCash + cash
                    out.totalDebt = out.totalDebt + debt
                    if not out.maxCashComp or cash > out.maxCashComp.cash then out.maxCashComp = entry end
                    if debt > 0 and (not out.highestDebtComp or debt > out.highestDebtComp.debt) then
                        out.highestDebtComp = entry
                    end
                end
            end
        end
    end

    if #out.companies == 0 and state.hasCompany == true then
        local cid = U.getCid(state)
        local cash = math.max(0, tonumber(state.cash) or 0)
        local debt = LogicHelper.getDebtAmount(state)
        local entry = {
            id = cid, name = tostring(state.name or cid), isMain = (state.isSub ~= true),
            cash = cash, debt = debt, worth = tonumber(state.netWorth) or 0,
            profit = (type(state.pnl) == "table" and tonumber(state.pnl.net)) or 0,
        }
        table.insert(out.companies, entry)
        out.totalCash, out.totalDebt, out.maxCashComp = cash, debt, entry
        if entry.isMain then out.mainId = cid end
        if debt > 0 then out.highestDebtComp = entry end
    end

    out.compCount = #out.companies
    out.minRatio = (out.compCount >= 2) and (1 / (out.compCount - 1)) or 1.0
    out.canExplode = (out.compCount >= 3) and (out.creditRatio > (out.minRatio + 0.005))
    return out
end

-- V5.4 Helper: Deteksi apakah grup siap menjalankan 7-Company Parallel ∞ Oracle Sweep ($5.25T aktif)
function LogicHelper.isGroupInfSweepReady(state)
    if not Settings.KiteInfinitePump or not Settings.SubInfiniteSweep or Settings.AutoSellEmpire then
        return false
    end
    if type(state) ~= "table" or state.hasCompany ~= true then return false end

    local mainPub = (state.isSub ~= true and state.ipo ~= nil and state.ipo ~= false)
    local mainCash = (state.isSub ~= true and (tonumber(state.cash) or 0)) or 0
    local grp = type(state.group) == "table" and state.group or nil

    if grp then
        if type(grp.mainCash) == "number" and grp.mainCash > mainCash then
            mainCash = grp.mainCash
        end
        if type(grp.companies) == "table" then
            for _, c in ipairs(grp.companies) do
                if type(c) == "table" and c.isMain == true then
                    if c.public == true then mainPub = true end
                    local cc = tonumber(c.cash) or 0
                    if cc > mainCash then mainCash = cc end
                    break
                end
            end
        end
    end

    if not mainPub or mainCash < 5e12 then return false end
    local km = LogicHelper.getDebtKiteMetrics(state)
    return (km.totalDebt <= 1e9) or (mainCash >= (km.totalDebt * 2 + 5e12))
end

-- V5.4 Helper: Fase Sprint Awal ($50K -> $5M) sebelum 3 perusahaan & Finance Lv1+ siap untuk Blitz
function LogicHelper.isEarlySprintPhase(state)
    if not Settings.AutoDebtKite or type(state) ~= "table" or state.hasCompany ~= true then return false end
    if state.isSub == true or (state.ipo ~= nil and state.ipo ~= false) then return false end
    local km = LogicHelper.getDebtKiteMetrics(state)
    return not km.canExplode
end

function LogicHelper.getWeeklyRaceInfo(state)
    local raceCfg = (type(ExtrasConfig.RACE) == "table") and ExtrasConfig.RACE or FallbackExtras.RACE
    local origin = tonumber(raceCfg.origin) or 345600
    local week = math.max(3600, tonumber(raceCfg.week) or 604800)
    local nowTs = (type(state) == "table" and tonumber(state.now)) or os.time()
    local wk = math.floor((nowTs - origin) / week)
    local weekEnd = origin + ((wk + 1) * week)
    local secLeft = math.max(0, weekEnd - nowTs)
    return wk, secLeft, weekEnd
end

function LogicHelper.isBuffStackActive(state)
    if type(state) ~= "table" then return false, 1.0 end
    local rushOn = (type(state.rush) == "table" and (tonumber(state.rush.ticks) or 0) > 0)
    local boardPerk = (type(state.board) == "table" and state.board.perk == true)
    local boostTot = LogicHelper.getBoostValue(state, "total", 1.0)
    return (rushOn or (boardPerk and boostTot >= 1.15) or boostTot >= 1.35), boostTot
end

function LogicHelper.getSynergyMetrics(state)
    local synMax = tonumber(BoardroomConfig.SYNERGY_MAX) or 5
    local synPer = tonumber(BoardroomConfig.SYNERGY) or 0.05
    local synBuyPct = tonumber(BoardroomConfig.SYNERGY_BUY) or 0.05
    local synKeepPct = tonumber(BoardroomConfig.SYNERGY_KEEP) or 0.02
    local out = {
        count = 0, max = synMax, needed = synMax, pct = 0,
        minBuyPrice = 0, keepMinWorth = 0, freeSlots = 0,
        buyingInProgress = false, canBuyMore = false,
    }
    if type(state) ~= "table" then return out end

    local grpWorth = math.max(tonumber(state.groupWorth) or 0, tonumber(state.netWorth) or 0)
    local synTbl = (type(state.boosts) == "table" and type(state.boosts.synergy) == "table") and state.boosts.synergy or nil
    if synTbl then
        out.count = math.max(0, math.floor(tonumber(synTbl.count) or 0))
        out.max = math.max(1, math.floor(tonumber(synTbl.max) or synMax))
        out.pct = tonumber(synTbl.pct) or (out.count * synPer)
    end
    out.needed = math.max(0, out.max - out.count)
    out.minBuyPrice = math.ceil(grpWorth * synBuyPct)
    out.keepMinWorth = math.ceil(grpWorth * synKeepPct)

    local grp = type(state.group) == "table" and state.group or nil
    if grp then
        out.freeSlots = math.max(0, (tonumber(grp.slots) or 0) - (tonumber(grp.used) or 0))
    end
    local deals = type(state.deals) == "table" and state.deals or nil
    out.buyingInProgress = (deals ~= nil and type(deals.buying) == "table")
    out.canBuyMore = (state.isSub ~= true) and (out.needed > 0) and (out.freeSlots > 0) and (not out.buyingInProgress)
    return out
end

function LogicHelper.calcRegionFill(state, snap, product, reg, addCap)
    local prodsCfg = GameConfig.Products or FallbackConfig.Products
    local regsCfg = GameConfig.Regions or FallbackConfig.Regions
    local rDef = regsCfg[reg]
    local pDef = product and prodsCfg[product] or nil
    local rDem = (rDef and tonumber(rDef.demand)) or 1.0
    local pMkt = (pDef and tonumber(pDef.market)) or 1
    local basePool = (tonumber(GameConfig.REGION_POOL) or 250000) * rDem * pMkt

    local usedInReg = (snap and snap.storeCapByProdReg and snap.storeCapByProdReg[product] and snap.storeCapByProdReg[product][reg]) or 0
    local crowding = 1 / (1 + ((usedInReg + (tonumber(addCap) or 0)) / math.max(1, basePool)))

    local brand = 0
    if type(state) == "table" and type(state.brand) == "table" then
        brand = tonumber(state.brand[reg]) or 0
    end
    local innovLvl = LogicHelper.getResearchLevel(state, "innovation")
    local demandBoost = LogicHelper.getBoostValue(state, "demand", 1 + (innovLvl * 0.04))
    local fill = math.min(1.0, (tonumber(GameConfig.DEMAND_AT_REF) or 0.9) * rDem * (1 + brand) * crowding * demandBoost)
    return fill, crowding, basePool
end

function LogicHelper.pickBestFactoryRegion(state, snap, product, tier)
    if not Settings.AutoCoLocateFactories or not product then return "AS" end
    local prodsCfg = GameConfig.Products or FallbackConfig.Products
    local regsCfg = GameConfig.Regions or FallbackConfig.Regions
    local pDef = prodsCfg[product]
    local matBase = (pDef and tonumber(pDef.material)) or 0.35
    local matMult = (snap and snap.leanMult) or LogicHelper.getBoostValue(state, "materials", math.max(0.5, 1 - LogicHelper.getResearchLevel(state, "lean") * 0.03))
    local shipCost = tonumber(GameConfig.SHIPPING) or 0.04
    local autoLvl = LogicHelper.getResearchLevel(state, "automation")
    local wageMult = math.max(0.1, 1 - autoLvl * 0.05)

    local facKind = U.getUnitKindDef("factory")
    local tDef = facKind and facKind.tiers and facKind.tiers[tonumber(tier) or 1]
    local cap = math.max(1, (tDef and tonumber(tDef.capacity)) or 2000)
    local staff = (tDef and tonumber(tDef.staff)) or 5
    local baseWagePerCap = (staff * (tonumber(GameConfig.WAGE) or 16) * wageMult) / cap

    local storeByReg = (snap and snap.storeCapByProdReg and snap.storeCapByProdReg[product]) or {}
    local facByReg = (snap and snap.facRegionsByProd and snap.facRegionsByProd[product]) or {}
    local optRatio = LogicHelper.getOptimalStoreRatio(product)

    local bestReg, bestCost = "AS", math.huge
    for _, reg in ipairs(LogicHelper.StoreRegionPriority) do
        local rDef = regsCfg[reg]
        if rDef then
            local matCost = matBase * (tonumber(rDef.material) or 1.0) * matMult
            local wCost = baseWagePerCap * (tonumber(rDef.wage) or 1.0)
            local localStoreNeed = (storeByReg[reg] or 0) / math.max(1.0, optRatio)
            local localFacHave = facByReg[reg] or 0
            local effShip = (localStoreNeed > (localFacHave + 500)) and 0 or shipCost
            local totalCostPerDollar = matCost + wCost + effShip
            if totalCostPerDollar < bestCost then
                bestCost, bestReg = totalCostPerDollar, reg
            end
        end
    end
    return bestReg
end

function LogicHelper.pickBestPropertyRegion(state)
    if not Settings.AutoPropertyArbitrage or type(state) ~= "table" or type(state.propertyIndex) ~= "table" then
        return "NA", 1.0
    end
    local regsCfg = GameConfig.Regions or FallbackConfig.Regions
    local bestReg, bestScore, bestIdx = "NA", -math.huge, 1.0
    for _, reg in ipairs(LogicHelper.StoreRegionPriority) do
        local idx = tonumber(state.propertyIndex[reg]) or 1.0
        local rDem = (regsCfg[reg] and tonumber(regsCfg[reg].demand)) or 1.0
        local score = (rDem / math.max(0.5, idx)) + ((1.0 - idx) * 1.2)
        if score > bestScore then
            bestScore, bestReg, bestIdx = score, reg, idx
        end
    end
    return bestReg, bestIdx
end

function LogicHelper.getWorldProductPoolCap(product)
    local prodsCfg = GameConfig.Products or FallbackConfig.Products
    local regsCfg = GameConfig.Regions or FallbackConfig.Regions
    local basePool = tonumber(GameConfig.REGION_POOL) or 250000
    local marketMult = (product and prodsCfg[product] and tonumber(prodsCfg[product].market)) or 1
    local demandSum = 0
    for _, reg in ipairs(LogicHelper.StoreRegionPriority) do
        local rDef = regsCfg[reg]
        demandSum = demandSum + ((rDef and tonumber(rDef.demand)) or 1.0)
    end
    return basePool * marketMult * demandSum * 1.45
end

function LogicHelper.isProductViableForTier(product, worth)
    local _, highStoreDef = LogicHelper.getHighestUnlockedTier("store", worth)
    local highStoreCap = (highStoreDef and tonumber(highStoreDef.capacity)) or 2000
    return LogicHelper.getWorldProductPoolCap(product) >= (highStoreCap * 0.75)
end

function LogicHelper.getOptimalStoreRatio(product)
    if type(Settings.PriceMode) == "number" then return 1.0 end
    local prodsCfg = GameConfig.Products or FallbackConfig.Products
    local e = (product and prodsCfg[product] and tonumber(prodsCfg[product].elasticity)) or 2.0
    if e <= 1.6 then return 2.0 end
    return 1.0
end

function LogicHelper.areCoreRetailPoolsFull(worth, snap)
    if type(snap) ~= "table" then return false end
    local prods = GameConfig.Products or FallbackConfig.Products
    local checkedAny = false
    for _, pId in ipairs(LogicHelper.BestProductPriority) do
        local def = prods[pId]
        if def and (tonumber(def.unlock) or 0) <= worth and LogicHelper.isProductViableForTier(pId, worth) then
            checkedAny = true
            local worldCap = LogicHelper.getWorldProductPoolCap(pId)
            local usedStore = snap.storeCapTotal[pId] or 0
            local usedFac = snap.facCapTotal[pId] or 0
            local reqFacRatio = (LogicHelper.getOptimalStoreRatio(pId) > 1.5) and 0.46 or 0.92
            if usedStore < (worldCap * 0.90) or usedFac < (usedStore * reqFacRatio) then return false end
        end
    end
    return checkedAny
end

function LogicHelper.getBestUnlockedProduct(worth, snap)
    local prods = GameConfig.Products or FallbackConfig.Products
    for _, pId in ipairs(LogicHelper.BestProductPriority) do
        local def = prods[pId]
        if def and (tonumber(def.unlock) or 0) <= worth and LogicHelper.isProductViableForTier(pId, worth) then
            if not snap or not snap.storeCapTotal then return pId end
            if (snap.storeCapTotal[pId] or 0) < (LogicHelper.getWorldProductPoolCap(pId) * 0.92) then return pId end
        end
    end
    if prods.pharma and (tonumber(prods.pharma.unlock) or 0) <= worth then return "pharma" end
    if prods.energy and (tonumber(prods.energy.unlock) or 0) <= worth then return "energy" end
    for _, pId in ipairs(LogicHelper.BestProductPriority) do
        local def = prods[pId]
        if def and (tonumber(def.unlock) or 0) <= worth then return pId end
    end
    return "food"
end

function LogicHelper.getDebtAmount(state)
    if type(state) ~= "table" then return 0 end
    local debt = (type(state.loan) == "table" and tonumber(state.loan.debt))
        or tonumber(state.debt)
        or (type(state.loan) == "table" and (tonumber(state.loan.balance) or tonumber(state.loan.amount)))
        or 0
    return math.max(0, debt)
end

function LogicHelper.getLoanMetrics(state)
    if type(state) ~= "table" then return 0, 0, 0, GameConfig.LOAN_RATE or 0.002, true end
    local debt = LogicHelper.getDebtAmount(state)
    local loanTbl = type(state.loan) == "table" and state.loan or nil
    local finLvl = LogicHelper.getResearchLevel(state, "finance")
    local effRate = (loanTbl and tonumber(loanTbl.rate)) or ((GameConfig.LOAN_RATE or 0.002) * math.max(0.2, 1 - finLvl * 0.06))

    local sAvl = loanTbl and (tonumber(loanTbl.available) or tonumber(loanTbl.canBorrow) or tonumber(loanTbl.remaining) or tonumber(loanTbl.headroom)) or nil
    local sLim = loanTbl and (tonumber(loanTbl.limit) or tonumber(loanTbl.max) or tonumber(loanTbl.maxLoan) or tonumber(loanTbl.creditLine) or tonumber(loanTbl.cap)) or nil

    if sLim and sLim > 0 then
        return debt, sLim, sAvl and math.max(0, sAvl) or math.max(0, sLim - debt), effRate, false
    elseif sAvl and sAvl >= 0 then
        return debt, debt + sAvl, sAvl, effRate, false
    end

    local ratio = (loanTbl and tonumber(loanTbl.limitRatio))
        or ((GameConfig.LOAN_MAX_RATIO or 0.5) + finLvl * (GameConfig.FINANCE_CREDIT or 0.03))
    local limit = math.floor(math.max(0, tonumber(state.netWorth) or 0) * ratio)
    return debt, limit, math.max(0, limit - debt), effRate, true
end

function LogicHelper.getPnlPenalty(state)
    if type(state) ~= "table" or type(state.pnl) ~= "table" then return 0 end
    local p = state.pnl
    return math.abs(tonumber(p.penalties) or 0) + math.abs(tonumber(p.penalty) or 0)
        + math.abs(tonumber(p.contractPenalty) or 0) + math.abs(tonumber(p.fines) or 0) + math.abs(tonumber(p.shortfall) or 0)
end

function LogicHelper.isUnitBuilding(u)
    if type(u) ~= "table" then return true end
    return (tonumber(u.build) or tonumber(u.buildLeft) or tonumber(u.building) or 0) > 0
end

function LogicHelper.getUnitCapacityValue(u, includeBuilding)
    if type(u) ~= "table" then return 0 end
    if not includeBuilding and LogicHelper.isUnitBuilding(u) then return 0 end
    local kDef = U.getUnitKindDef(u.kind)
    local tDef = kDef and kDef.tiers and kDef.tiers[tonumber(u.tier) or 1]
    local baseCap = (tDef and tonumber(tDef.capacity)) or 0
    local estDollarCap = baseCap * (1 + (math.max(1, tonumber(u.level) or 1) - 1) * (GameConfig.LEVEL_OUTPUT or 0.25))

    local liveUnits = tonumber(u.capacity) or tonumber(u.maxOutput)
    if liveUnits and liveUnits > 0 and u.product then
        local prodsCfg = GameConfig.Products or FallbackConfig.Products
        local ref = (prodsCfg[u.product] and tonumber(prodsCfg[u.product].ref)) or 1
        local liveDollarCap = liveUnits * ref
        if estDollarCap <= 0 or (liveDollarCap >= estDollarCap * 0.5 and liveDollarCap <= estDollarCap * 3.0) then
            return liveDollarCap
        end
    end
    return estDollarCap
end

function LogicHelper.getContractMetrics(c, prodDef, facCapDollarForProd)
    if type(c) ~= "table" then return 0, 0, 0, false, true end
    local ref = math.max(0.01, (prodDef and tonumber(prodDef.ref)) or 1)
    local ticks = tonumber(c.left) or tonumber(c.ticksLeft) or tonumber(c.remaining) or tonumber(c.ticks) or tonumber(c.duration) or 30
    local hasShortfall = (tonumber(c.missed) or tonumber(c.shortfall) or tonumber(c.underdelivered) or 0) > 0
        or (tonumber(c.penalty) or tonumber(c.penalties) or tonumber(c.fine) or 0) > 0
        or c.failed == true or c.defaulted == true

    local qty = tonumber(c.qty)
    local price = tonumber(c.price)
    if qty and qty > 0 and price and price > 0 then
        local priceMult = (c.priceMult ~= nil) and (tonumber(c.priceMult) or (price / ref)) or (price / ref)
        return qty * ref, priceMult, ticks, hasShortfall, false
    end

    local rawPrice = tonumber(c.priceMult) or tonumber(c.mult) or price or tonumber(c.unitPrice) or tonumber(c.rate)
    local priceMult = 0.70
    if rawPrice and rawPrice > 0 then
        priceMult = (c.priceMult ~= nil or c.mult ~= nil or (rawPrice <= 2.6 and ref > 4)) and rawPrice or (rawPrice / ref)
    end
    local reqVal = tonumber(c.perTickValue) or tonumber(c.valuePerTick) or tonumber(c.dollarPerTick)
    local isAmbiguous = false
    if not reqVal then
        local rawQty = qty or tonumber(c.perTick) or tonumber(c.amount) or tonumber(c.demand) or tonumber(c.volume) or tonumber(c.units)
        if rawQty and rawQty > 0 then reqVal = rawQty * ref else isAmbiguous = true end
    end
    return reqVal or 0, priceMult, ticks, hasShortfall, isAmbiguous
end

function LogicHelper.buildCompanySnapshot(state)
    local prodsCfg = GameConfig.Products or FallbackConfig.Products
    local regsCfg = GameConfig.Regions or FallbackConfig.Regions

    local leanLvl = LogicHelper.getResearchLevel(state, "lean")
    local fallbackMatMult = math.max(0.5, 1 - leanLvl * 0.03)
    local matBoostMult = LogicHelper.getBoostValue(state, "materials", fallbackMatMult)

    local maxLvlCfg = GameConfig.MAX_LEVEL or 5
    local upgMult = GameConfig.UPGRADE_COST or 0.5
    local worth = LogicHelper.getUnlockWorth(state)
    local highFacTier, highFacDef = LogicHelper.getHighestUnlockedTier("factory", worth)
    local highUnitCost = (highFacDef and tonumber(highFacDef.cost)) or 320000000

    local facCapActive, facCapTotal, facRegionsByProd = {}, {}, {}
    local storeCapActive, storeCapTotal = {}, {}
    local storeCapByProdReg, storeCountByReg, storeCapByReg, mediaCountByReg = {}, {}, {}, {}
    local storeNpcLeakByProd, facMatSum, facMatWeight, tierCounts = {}, {}, {}, {}
    local totalUnits, activeUnits, buildingCount, totalStores, totalProps = 0, 0, 0, 0, 0
    local maxOwnedTier, minOwnedTier, minActiveLevel, minTopTierLevel, topTierActiveCnt = 0, 6, maxLvlCfg, maxLvlCfg, 0
    local upgradableCount, estMaxOutCost = 0, 0

    if type(state.units) == "table" then
        for _, u in pairs(state.units) do
            if type(u) == "table" then
                local ut = tonumber(u.tier) or 1
                if ut > maxOwnedTier then maxOwnedTier = ut end
            end
        end
        for _, u in pairs(state.units) do
            if type(u) == "table" then
                totalUnits = totalUnits + 1
                local uTier, uLvl = tonumber(u.tier) or 1, tonumber(u.level) or 1
                local isBld = LogicHelper.isUnitBuilding(u)
                if isBld then
                    buildingCount = buildingCount + 1
                else
                    activeUnits = activeUnits + 1
                    if uLvl < minActiveLevel then minActiveLevel = uLvl end
                    if uTier >= maxOwnedTier then
                        topTierActiveCnt = topTierActiveCnt + 1
                        if uLvl < minTopTierLevel then minTopTierLevel = uLvl end
                    end
                end
                if uTier < minOwnedTier then minOwnedTier = uTier end
                if uLvl < maxLvlCfg then upgradableCount = upgradableCount + 1 end
                tierCounts[uTier] = (tierCounts[uTier] or 0) + 1

                local kDef = U.getUnitKindDef(u.kind)
                local tDef = kDef and kDef.tiers and kDef.tiers[uTier]
                local uBaseCost = (tDef and tonumber(tDef.cost)) or 11000
                if uTier < highFacTier and Settings.AutoReplaceOld then
                    estMaxOutCost = estMaxOutCost + (highUnitCost * 6)
                elseif uLvl < maxLvlCfg then
                    for lv = uLvl, maxLvlCfg - 1 do estMaxOutCost = estMaxOutCost + (uBaseCost * upgMult * lv) end
                end

                local capTotal = LogicHelper.getUnitCapacityValue(u, true)
                local capAct = isBld and 0 or capTotal
                local p, reg = u.product, tostring(u.region or "NA")

                if u.kind == "factory" and p then
                    facCapTotal[p] = (facCapTotal[p] or 0) + capTotal
                    facRegionsByProd[p] = facRegionsByProd[p] or {}
                    facRegionsByProd[p][reg] = (facRegionsByProd[p][reg] or 0) + capTotal
                    if capAct > 0 then
                        facCapActive[p] = (facCapActive[p] or 0) + capAct
                        local matBase = (prodsCfg[p] and tonumber(prodsCfg[p].material)) or 0.35
                        local regMat = (regsCfg[reg] and tonumber(regsCfg[reg].material)) or 1.0
                        facMatSum[p] = (facMatSum[p] or 0) + (matBase * regMat * matBoostMult * capAct)
                        facMatWeight[p] = (facMatWeight[p] or 0) + capAct
                    end
                elseif u.kind == "store" then
                    totalStores = totalStores + 1
                    storeCountByReg[reg] = (storeCountByReg[reg] or 0) + 1
                    storeCapByReg[reg] = (storeCapByReg[reg] or 0) + capTotal
                    if p then
                        storeCapTotal[p] = (storeCapTotal[p] or 0) + capTotal
                        storeCapByProdReg[p] = storeCapByProdReg[p] or {}
                        storeCapByProdReg[p][reg] = (storeCapByProdReg[p][reg] or 0) + capTotal
                        if capAct > 0 then storeCapActive[p] = (storeCapActive[p] or 0) + capAct end
                        if type(u.last) == "table" and (tonumber(u.last.npc) or 0) > 0 then
                            local ref = (prodsCfg[p] and tonumber(prodsCfg[p].ref)) or 1
                            storeNpcLeakByProd[p] = (storeNpcLeakByProd[p] or 0) + ((tonumber(u.last.npc) or 0) * ref)
                        end
                    end
                elseif u.kind == "media" then
                    mediaCountByReg[reg] = (mediaCountByReg[reg] or 0) + 1
                elseif u.kind == "property" then
                    totalProps = totalProps + 1
                end
            end
        end
    end

    if totalUnits == 0 then minOwnedTier = 0 end
    if activeUnits == 0 then minActiveLevel = 1 end
    local minWaveLevel = (topTierActiveCnt > 0) and minTopTierLevel or minActiveLevel

    local maxUnits = tonumber(state.maxUnits) or (GameConfig.MAX_UNITS or 80)
    estMaxOutCost = estMaxOutCost + (math.max(0, maxUnits - totalUnits) * highUnitCost * 6)

    local contractReqByProd, contractedProducts, activeListByProd = {}, {}, {}
    local activeContractCount = 0
    if type(state.contracts) == "table" and type(state.contracts.active) == "table" then
        for k, c in pairs(state.contracts.active) do
            if type(c) == "table" then
                activeContractCount = activeContractCount + 1
                local p = c.product or c.prod or c.item or "_any"
                local reqVal, priceMult, ticks, hasShortfall, isAmbig = LogicHelper.getContractMetrics(c, prodsCfg[p], facCapActive[p] or 0)
                contractedProducts[p] = true
                contractReqByProd[p] = (contractReqByProd[p] or 0) + reqVal
                activeListByProd[p] = activeListByProd[p] or {}
                table.insert(activeListByProd[p], {
                    id = c.id or k, product = p, reqVal = reqVal, priceMult = priceMult,
                    ticks = ticks, hasShortfall = hasShortfall, isAmbiguous = isAmbig,
                })
            end
        end
    end

    local isFullyMaxed = (totalUnits >= maxUnits) and (minOwnedTier >= 6) and (upgradableCount == 0) and (buildingCount == 0)
    local snapObj = {
        facCapActive = facCapActive, facCapTotal = facCapTotal, facRegionsByProd = facRegionsByProd,
        storeCapActive = storeCapActive, storeCapTotal = storeCapTotal,
        storeCapByProdReg = storeCapByProdReg, storeCountByReg = storeCountByReg,
        storeCapByReg = storeCapByReg, mediaCountByReg = mediaCountByReg,
        storeNpcLeakByProd = storeNpcLeakByProd,
        facMatSum = facMatSum, facMatWeight = facMatWeight, leanMult = matBoostMult,
        contractReqByProd = contractReqByProd, contractedProducts = contractedProducts,
        activeListByProd = activeListByProd, activeContractCount = activeContractCount,
        totalUnits = totalUnits, maxUnits = maxUnits, buildingCount = buildingCount,
        totalStores = totalStores, totalProps = totalProps,
        maxOwnedTier = maxOwnedTier, minOwnedTier = minOwnedTier,
        highestFacTier = highFacTier, minWaveLevel = minWaveLevel,
        upgradableCount = upgradableCount, estMaxOutCost = estMaxOutCost,
        isFullyMaxed = isFullyMaxed, tierCounts = tierCounts,
        pnlPenalty = LogicHelper.getPnlPenalty(state), debt = LogicHelper.getDebtAmount(state),
    }

    if state.isSub ~= true then
        Runtime.MainIsMaxed = isFullyMaxed
        Runtime.MainSnapshot = snapObj
    end
    return snapObj
end

function LogicHelper.pickBestStoreRegion(snap, product, state, addCap)
    state = state or Runtime.LatestState
    local regsCfg = GameConfig.Regions or FallbackConfig.Regions
    local spot = tonumber(GameConfig.SPOT_PRICE) or 0.50
    local ship = tonumber(GameConfig.SHIPPING) or 0.04
    local npcP = tonumber(GameConfig.NPC_STOCK_PRICE) or 0.95
    local facRegs = (snap and snap.facRegionsByProd and product and snap.facRegionsByProd[product]) or nil
    local hasFacAnywhere = (facRegs ~= nil and next(facRegs) ~= nil)

    local estAdd = tonumber(addCap)
    if not estAdd or estAdd <= 0 then
        local worth = (type(state) == "table") and LogicHelper.getUnlockWorth(state) or 0
        local _, stDef = LogicHelper.getHighestUnlockedTier("store", worth)
        estAdd = (stDef and tonumber(stDef.capacity)) or 2000
    end

    local bestReg, bestScore = "NA", -math.huge
    for _, reg in ipairs(LogicHelper.StoreRegionPriority) do
        local rDef = regsCfg[reg]
        local rWage = (rDef and tonumber(rDef.wage)) or 1.0
        local fill = LogicHelper.calcRegionFill(state, snap, product, reg, estAdd)
        local stockCost = (facRegs and (facRegs[reg] or 0) > 0) and spot
            or (hasFacAnywhere and (spot + ship) or npcP)
        local score = (fill * math.max(0.05, 1.0 - stockCost)) - (rWage * 0.008)
        if score > bestScore then
            bestScore, bestReg = score, reg
        end
    end
    return bestReg
end

function LogicHelper.pickBestMediaRegion(state, snap)
    local mktLvl = LogicHelper.getResearchLevel(state, "marketing")
    local brandCap = (GameConfig.BRAND_CAP or 0.3) + (mktLvl * (GameConfig.MARKETING_BRAND or 0.01))
    local brandTbl = type(state.brand) == "table" and state.brand or {}

    local bestReg, bestStoreCap = nil, 0
    for _, reg in ipairs(LogicHelper.StoreRegionPriority) do
        local stCnt, stCap = snap.storeCountByReg[reg] or 0, snap.storeCapByReg[reg] or 0
        if stCnt >= 2 and stCap > bestStoreCap then
            local curBrand = tonumber(brandTbl[reg]) or 0
            if curBrand < (brandCap - 0.015) and (snap.mediaCountByReg[reg] or 0) < math.max(1, math.floor(stCnt / 2)) then
                bestStoreCap, bestReg = stCap, reg
            end
        end
    end
    return bestReg
end

function LogicHelper.getProductMatCost(snap, p)
    if snap.facMatWeight[p] and snap.facMatWeight[p] > 0 then return snap.facMatSum[p] / snap.facMatWeight[p] end
    local prodsCfg = GameConfig.Products or FallbackConfig.Products
    return ((prodsCfg[p] and tonumber(prodsCfg[p].material)) or 0.35) * (snap.leanMult or 1)
end

function LogicHelper.estimateResearchGainPerTick(state, resId, snap)
    if type(state) ~= "table" or type(resId) ~= "string" then return 0 end
    local pnl = type(state.pnl) == "table" and state.pnl or {}
    local mainRev = math.max(1, tonumber(pnl.revenue) or 0)

    local groupRev = mainRev
    if type(state.group) == "table" and type(state.group.companies) == "table" then
        local sumRev = 0
        for _, c in ipairs(state.group.companies) do
            if type(c) == "table" then sumRev = sumRev + math.max(0, tonumber(c.revenue) or 0) end
        end
        if sumRev > mainRev then groupRev = sumRev end
    end
    local gScale = math.clamp(groupRev / mainRev, 1.0, 10.0)

    local resCfg = GameConfig.RESEARCH and GameConfig.RESEARCH[resId]
    local per = (type(resCfg) == "table" and tonumber(resCfg.per)) or 0.04
    local wages = math.max(0, tonumber(pnl.wages) or 0) * gScale
    local mats = math.max(0, tonumber(pnl.materials) or 0) * gScale
    local retail = math.max(0, tonumber(pnl.retail) or 0) * gScale
    local media = math.max(0, tonumber(pnl.media) or 0) * gScale
    local rent = math.max(0, tonumber(pnl.rent) or 0) * gScale
    local interest = math.max(0, tonumber(pnl.interest) or 0) * gScale

    local idLow = string.lower(resId)
    if idLow == "automation" then return wages * per
    elseif idLow == "lean" then return mats * per
    elseif idLow == "innovation" then return retail * per * 0.52
    elseif idLow == "marketing" then return (media * per) + (retail * (tonumber(GameConfig.MARKETING_BRAND) or 0.01) * 0.35)
    elseif idLow == "realestate" then return (rent > 0) and (rent * per) or 0
    elseif idLow == "finance" then
        local saveInt = interest * per
        local leverageBonus = 0
        if Settings.AutoDebtKite and Settings.KiteAutoFinance then
            return math.max(groupRev * 0.85, saveInt * 4 + 1e6)
        elseif Settings.AutoTakeLoan and not Settings.AutoRepayLoan then
            local grpWorth = math.max(tonumber(state.groupWorth) or 0, tonumber(state.netWorth) or 0)
            leverageBonus = grpWorth * (tonumber(GameConfig.FINANCE_CREDIT) or 0.03) * 0.0045
        end
        return saveInt + leverageBonus
    elseif idLow == "construction" then
        local isExpanding = (not snap) or (not snap.isFullyMaxed) or ((snap.buildingCount or 0) > 0)
        return isExpanding and (groupRev * 0.018) or 0
    end
    return groupRev * 0.005
end

function LogicHelper.recordSubTelemetry(state, snap)
    if type(state) ~= "table" or state.isSub ~= true then return end
    local cid = U.getCid(state)
    snap = snap or LogicHelper.buildCompanySnapshot(state)
    local saving = Runtime.SavingForTier[cid]
    local npcStockVal = 0
    if type(state.holdings) == "table" then
        for _, h in ipairs(state.holdings) do
            if type(h) == "table" and h.kind == "npc" then npcStockVal = npcStockVal + (tonumber(h.value) or 0) end
        end
    end
    Runtime.SubTelemetry[cid] = {
        id = cid, name = tostring(state.name or cid),
        cash = tonumber(state.cash) or 0, netWorth = tonumber(state.netWorth) or 0,
        profit = (type(state.pnl) == "table" and tonumber(state.pnl.net)) or 0,
        penalty = snap.pnlPenalty or 0, debt = snap.debt or 0, npcStockVal = npcStockVal,
        totalUnits = snap.totalUnits or 0, maxUnits = tonumber(state.maxUnits) or (GameConfig.MAX_UNITS or 80),
        maxOwnedTier = snap.maxOwnedTier or 0, minOwnedTier = snap.minOwnedTier or 0,
        upgradableCount = snap.upgradableCount or 0, estMaxOutCost = snap.estMaxOutCost or 0,
        isFullyMaxed = snap.isFullyMaxed == true, activeContracts = snap.activeContractCount or 0,
        savingTier = saving and saving.tier or nil, savingCost = saving and saving.cost or nil,
        updatedAt = os.clock(),
    }
end

-- Exact Boardroom & 3-4 Director Parsers
do
    local function getDirectorMeta(dirId)
        if type(BoardroomConfig.director) == "function" then
            local ok, def = pcall(BoardroomConfig.director, dirId)
            if ok and type(def) == "table" then return def end
        end
        for _, d in ipairs(BoardroomConfig.DIRECTORS or FallbackBoardroom.DIRECTORS) do
            if d.id == dirId then return d end
        end
        return { id = tostring(dirId), name = tostring(dirId), role = "Director", initials = string.upper(tostring(dirId)):sub(1, 2) }
    end

    local function applyMoneySuffix(val, suf)
        suf = string.lower(suf or "")
        if suf == "k" then return val * 1e3
        elseif suf == "m" then return val * 1e6
        elseif suf == "b" then return val * 1e9
        elseif suf == "t" then return val * 1e12
        elseif suf == "qa" then return val * 1e15
        elseif suf == "qi" then return val * 1e18
        elseif suf == "sx" then return val * 1e21
        elseif suf == "sp" then return val * 1e24 end
        return val
    end

    function LogicHelper.parseMoneyFromText(raw)
        if type(raw) ~= "string" or raw == "" then return nil end
        local numStr, suffix = (raw:gsub(",", "")):match("%$%s*(%d+%.?%d*)%s*([KkMmBbTtQqSs]?[AaIiXxPp]?)")
        local val = numStr and tonumber(numStr) or nil
        return val and applyMoneySuffix(val, suffix) or nil
    end

    function LogicHelper.parseSpendCostFromBody(bodyText)
        if type(bodyText) ~= "string" or bodyText == "" then return nil end
        local low = string.lower((bodyText:gsub(",", "")))
        for _, pat in ipairs({
            "pay%s+%$%s*(%d+%.?%d*)%s*([kmbtqs]?[aixp]?)", "costs?%s+%$%s*(%d+%.?%d*)%s*([kmbtqs]?[aixp]?)",
            "spend%s+%$%s*(%d+%.?%d*)%s*([kmbtqs]?[aixp]?)", "fund%s+%$%s*(%d+%.?%d*)%s*([kmbtqs]?[aixp]?)",
            "invest%s+%$%s*(%d+%.?%d*)%s*([kmbtqs]?[aixp]?)", "for%s+%$%s*(%d+%.?%d*)%s*([kmbtqs]?[aixp]?)",
            "budget%s+of%s+%$%s*(%d+%.?%d*)%s*([kmbtqs]?[aixp]?)", "%-%s*%$%s*(%d+%.?%d*)%s*([kmbtqs]?[aixp]?)",
        }) do
            local numStr, suffix = low:match(pat)
            local val = numStr and tonumber(numStr) or nil
            if val then return applyMoneySuffix(val, suffix) end
        end
        return nil
    end

    function LogicHelper.isNoDebtRequestText(low)
        if type(low) ~= "string" or low == "" then return false end
        return (low:find("debt") ~= nil or low:find("loan") ~= nil)
            and (low:find("no ") ~= nil or low:find("zero") ~= nil or low:find("free") ~= nil
                or low:find("pay") ~= nil or low:find("clear") ~= nil or low:find("repay") ~= nil or low:find("without") ~= nil)
    end

    function LogicHelper.extractDirectors(state)
        local empty = {
            formed = false, perk = false, perkAt = BoardroomConfig.PERK_AT or 70,
            nextIn = 0, seatedCount = 0, list = {}, byId = {},
            lowest = nil, lowestMood = 100, avgMood = 100, openReqs = 0, summary = "--",
        }
        if type(state) ~= "table" or type(state.board) ~= "table" then return empty end
        local board = state.board
        local chairmanOwned = type(state.chairman) == "table" and state.chairman.owned == true
        local perkAt = tonumber(board.perkAt) or (chairmanOwned and (BoardroomConfig.PERK_AT_CHAIRMAN or 50) or (BoardroomConfig.PERK_AT or 70))
        local nextIn = math.max(0, math.floor(tonumber(board.nextIn) or 0))

        local list, byId, parts = {}, {}, {}
        local lowest, lowestMood, sumMood, openReqs = nil, math.huge, 0, 0
        for _, v in ipairs(type(board.directors) == "table" and board.directors or {}) do
            if type(v) == "table" and v.id and v.seated == true then
                local meta = getDirectorMeta(v.id)
                local mood = math.clamp(math.floor(tonumber(v.mood) or 0), 0, 100)
                local req = type(v.req) == "table" and v.req or nil
                local reqOpen = (req ~= nil and req.st == "o")
                if reqOpen then openReqs = openReqs + 1 end
                local item = {
                    id = tostring(v.id), name = tostring(meta.name or v.id),
                    role = tostring(meta.role or "Director"), initials = tostring(meta.initials or string.upper(tostring(v.id))),
                    mood = mood, req = req, reqOpen = reqOpen,
                }
                table.insert(list, item)
                byId[item.id] = item
                sumMood = sumMood + mood
                if mood < lowestMood then lowestMood, lowest = mood, item end
                local mark = req and (req.st == "d" and "✓" or (req.st == "m" and "✗" or (req.st == "o" and "…" or ""))) or ""
                table.insert(parts, string.format("%s:%d%%%s", item.initials, mood, mark))
            end
        end
        if #list == 0 then
            empty.formed, empty.perkAt, empty.nextIn = (board.formed == true), perkAt, nextIn
            return empty
        end
        local summary = table.concat(parts, " | ") .. ((board.perk == true) and " · Perk ON" or string.format(" · T-%d", nextIn))
        Runtime.DirectorSummary = summary
        return {
            formed = (board.formed == true), perk = (board.perk == true), perkAt = perkAt, nextIn = nextIn,
            seatedCount = #list, list = list, byId = byId, lowest = lowest, lowestMood = lowestMood,
            avgMood = sumMood / #list, openReqs = openReqs, summary = summary,
        }
    end
end
-- === AKHIR PART 1 / 4 (V5.4 FINAL — LANJUT TEMPEL PART 2 / 4 DI BAWAH BARIS INI) ===
-- ==========================================
-- PART 2 / 4 (V5.4 FINAL — AUDITED ZERO-BUG · 0->100 LEGACY -> 7x ∞ PUMP EDITION)
-- (Tempel tepat di bawah Part 1 / 4 V5.4)
-- ==========================================

function Auto.getAllRemoteNames()
    local names = {}
    for _, child in ipairs(RemotesFolder:GetChildren()) do
        table.insert(names, string.format("%s (%s)", child.Name, child.ClassName))
    end
    table.sort(names)
    return names
end

-- Exact Onboarding Auto-CreateCompany (HQ ME 15% Tax untuk akun baru/alt)
function Auto.createCompanyIfNeeded(state)
    if not Settings.AutoCreateCompany or Runtime.BotPaused then return false end
    if type(state) ~= "table" or state.hasCompany == true then return false end
    if U.onCooldown("AutoCreateCompany", 12) then return false end

    local baseName = tostring((LocalPlayer and LocalPlayer.DisplayName) or (LocalPlayer and LocalPlayer.Name) or "Apex")
    baseName = (baseName:gsub("[^%w%s%.%-&']", ""):gsub("%s+", " "):match("^%s*(.-)%s*$")) or "Apex"
    if #baseName > 14 then baseName = baseName:sub(1, 14):match("^%s*(.-)%s*$") or "Apex" end
    if #baseName < 3 then baseName = "Apex" end
    local compName = baseName .. " Holdings"
    local maxLen = tonumber(GameConfig.NAME_MAX) or 24
    if #compName > maxLen then compName = compName:sub(1, maxLen) end

    local logos = (type(GameConfig.LOGOS) == "table" and #GameConfig.LOGOS > 0) and GameConfig.LOGOS or FallbackConfig.LOGOS
    local logo = logos[math.random(1, #logos)] or "🏢"
    local colorCount = (type(GameConfig.BRAND_COLORS) == "table" and #GameConfig.BRAND_COLORS > 0) and #GameConfig.BRAND_COLORS or 6
    local color = math.random(1, colorCount)

    local prevTime = Runtime.LastStateTime
    U.setBotActivity("Auto-CreateCompany: " .. compName .. " (HQ ME 15%)...")
    local ok, err = U.safeInvoke("CreateCompany", compName, "ME", logo, color)
    if ok == true then
        U.pushLog(string.format("Auto-Created Company: %s %s (HQ ME 15%%)", logo, compName))
        U.waitForStateUpdate(prevTime, 1.2)
        return true
    end
    U.setCooldown("AutoCreateCompany", 30)
    if err then U.pushLog("CreateCompany wait: " .. tostring(err)) end
    return false
end

function Auto.claimDailyAndGoals(state)
    if type(state) ~= "table" or Runtime.BotPaused then return end
    if type(state.daily) == "table" and state.daily.canClaim == true and not U.onCooldown("ClaimDaily", 10) then
        local ok, _, amt = U.safeInvoke("ClaimDaily")
        if ok == true then
            U.pushLog("Claimed Daily Bonus!" .. ((tonumber(amt) and tonumber(amt) > 0) and (" +" .. U.formatMoney(amt)) or ""))
        else
            U.setCooldown("ClaimDaily", 30)
        end
    end
    if type(state.goals) == "table" then
        for k, goal in pairs(state.goals) do
            if Runtime.BotPaused or not Runtime.Alive then break end
            if type(goal) == "table" and goal.done == true and not goal.claimed then
                local gid = goal.id or k
                if not U.onCooldown("Goal_" .. tostring(gid), 15) then
                    if U.safeInvoke("ClaimGoal", gid) == true then U.pushLog("Claimed Goal: " .. tostring(goal.name or gid)) end
                    task.wait(0.10)
                end
            end
        end
    end
end

-- Celah #7: Buff-Stacking Club Warp (+ Early Sprint $50K->$5M langsung pakai Time Warp tanpa tahan)
function Auto.claimFreeRewards(state)
    if type(state) ~= "table" or Runtime.BotPaused then return end
    local social = type(state.social) == "table" and state.social or nil
    if social then
        if social.group ~= true and social.inGroup == true and U.isCooldownReady("FreeReward_Group") then
            local ok, _, cashAmt = U.safeInvoke("CheckGroup")
            if ok == true then
                U.pushLog("Group bonus claimed!" .. ((tonumber(cashAmt) and tonumber(cashAmt) > 0) and (" +" .. U.formatMoney(cashAmt)) or ""))
            end
            U.setCooldown("FreeReward_Group", ok == true and 60 or 300)
            task.wait(0.10)
        end
        if social.fav ~= true and U.isCooldownReady("FreeReward_Fav") then
            local ok, _, cashAmt = U.safeInvoke("ClaimFavorite")
            if ok == true then
                U.pushLog("Favorite reward claimed!" .. ((tonumber(cashAmt) and tonumber(cashAmt) > 0) and (" +" .. U.formatMoney(cashAmt)) or ""))
            end
            U.setCooldown("FreeReward_Fav", ok == true and 60 or 300)
            task.wait(0.10)
        end
    end

    local club = type(state.club) == "table" and state.club or nil
    if club then
        if club.known ~= true and U.isCooldownReady("FreeReward_ClubCheck") then
            U.setCooldown("FreeReward_ClubCheck", U.safeInvoke("CheckClub") == true and 120 or 300)
            task.wait(0.10)
        end
        local tw = math.floor(tonumber(club.tw) or 0)
        local mw = math.floor(tonumber(club.mw) or 0)
        local twAmt = tonumber(club.twAmount) or 0
        local mwAmt = tonumber(club.mwAmount) or 0

        if (mw > 0 and mwAmt >= 1) or (tw > 0 and twAmt >= 1) then
            local canWarp = true
            local earlySprint = LogicHelper.isEarlySprintPhase(state)
            if Settings.BuffStackClubWarp and not earlySprint then
                local buffOn = LogicHelper.isBuffStackActive(state)
                local rushAvail = Settings.AutoAds and type(state.rush) == "table"
                    and state.rush.offer == "ad" and (tonumber(state.rush.adsLeft) or 0) > 0
                local boardPending = type(state.board) == "table" and state.board.formed == true and state.board.perk ~= true
                if not buffOn and (rushAvail or boardPending) and mw < 3 and tw < 5 then
                    canWarp = false
                end
            end

            if canWarp and U.isCooldownReady("FreeReward_ClubWarp") then
                local _, bTot = LogicHelper.isBuffStackActive(state)
                local bTag = earlySprint and " [Sprint <$5M]" or ((bTot > 1.05) and string.format(" [Buff x%.2f]", bTot) or "")
                if mw > 0 and mwAmt >= 1 then
                    local ok = U.safeInvoke("UseClubWarp", "mw") == true
                    if ok then U.pushLog("Used Club Mega Time Warp! (+" .. U.formatMoney(mwAmt) .. ")" .. bTag) end
                    U.setCooldown("FreeReward_ClubWarp", ok and 30 or 120)
                elseif tw > 0 and twAmt >= 1 then
                    local ok = U.safeInvoke("UseClubWarp", "tw") == true
                    if ok then U.pushLog("Used Club Time Warp! (+" .. U.formatMoney(twAmt) .. ")" .. bTag) end
                    U.setCooldown("FreeReward_ClubWarp", ok and 30 or 120)
                end
            end
        end
    end
end

function Auto.declineDuels(state)
    if not Settings.AutoDeclineDuel or type(state) ~= "table" then return end
    local duel = type(state.duel) == "table" and state.duel or nil
    if duel and duel.kind == "invite" and not U.onCooldown("DeclineDuel", 4) then
        local other = type(duel.other) == "table" and tostring(duel.other.name or "Player") or "Player"
        if U.safeInvoke("RespondDuel", false) == true then
            U.pushLog("Auto-Declined Duel dari " .. other)
        end
    end
end

function Auto.watchAds(state)
    if Runtime.AdCurrentlyOpen or Runtime.BotPaused or type(state) ~= "table" then return end
    local rush = type(state.rush) == "table" and state.rush or nil
    local rushCanFire = (rush ~= nil and rush.offer == "ad" and (tonumber(rush.adsLeft) or 0) > 0
        and (tonumber(rush.ticks) or 0) <= 0 and rush.showing ~= true)

    if rushCanFire then
        if not U.onCooldown("WatchAd", 45) then
            if U.safeInvoke("WatchAd") == true then
                U.pushLog("Profit Rush Ad (+50% Revenue) triggered!")
                return
            end
        end
        if Settings.BuffStackClubWarp then return end
    end

    local bAd = type(state.boardAd) == "table" and state.boardAd or nil
    if bAd and bAd.offer == "ad" and (tonumber(bAd.left) or 0) > 0 and bAd.showing ~= true then
        local canBoardAd = true
        if Settings.BuffStackClubWarp then
            local buffOn = LogicHelper.isBuffStackActive(state)
            local rushAvail = rush ~= nil and rush.offer == "ad" and (tonumber(rush.adsLeft) or 0) > 0
            if not buffOn and rushAvail then canBoardAd = false end
        end
        if canBoardAd and not U.onCooldown("WatchBoardAd", 45) then
            if U.safeInvoke("WatchBoardAd") == true then
                U.pushLog("Boardroom Bonus Ad triggered (Buff-Stacked)!")
            end
        end
    end
end

-- Celah #4 & Mega-IPO Gate: Wajib kas >= 85%, netWorth >= 72%, DAN valuation >= 72% Smart Cap (anti bakar slot IPO!)
function Auto.goPublic(state, forceInflated)
    if type(state) ~= "table" or state.isSub == true or state.ipo or Runtime.BotPaused then return false end
    if type(state.group) == "table" and type(state.group.companies) == "table" then
        for _, comp in ipairs(state.group.companies) do
            if type(comp) == "table" and comp.isMain == true and comp.public == true then return false end
        end
    end
    local minWorth = tonumber(GameConfig.IPO_MIN_WORTH) or 1000000
    local curWorth = tonumber(state.netWorth) or 0
    local curVal = tonumber(state.valuation) or 0
    if curWorth < minWorth or curVal <= 0 then return false end

    local timingMode = forceInflated and "InflatedKite" or tostring(Settings.IPOTimingMode or "Instant")
    local isMegaMode = (Settings.AutoDebtKite and Settings.KiteInflatedIPO and timingMode ~= "ProxyLowVal")
    if isMegaMode then
        local targetCap = math.max(50000000, tonumber(Settings.KiteTargetCash) or 25000000000)
        local cashNow = tonumber(state.cash) or 0
        if cashNow < (targetCap * 0.85) or curWorth < (targetCap * 0.72) or curVal < (targetCap * 0.72) then
            if not forceInflated then
                local km = LogicHelper.getDebtKiteMetrics(state)
                if km.compCount < 3 then
                    U.setBotActivity(string.format("Mega-IPO Hold: Kejar 3 Prsh (%d/3) dulu sebelum GoPublic...", km.compCount))
                elseif cashNow >= (targetCap * 0.85) and curWorth >= (targetCap * 0.72) then
                    U.setBotActivity(string.format("Mega-IPO Hold: Tunggu Valuasi %s -> >= %s (Tick baru)", U.formatMoney(curVal), U.formatMoney(targetCap * 0.72)))
                else
                    U.setBotActivity(string.format("Mega-IPO Hold: Kas %s / %s (Worth %s)", U.formatMoney(cashNow), U.formatMoney(targetCap), U.formatMoney(curWorth)))
                end
            end
            return false
        end
    end

    if not forceInflated and timingMode == "MaxValuation" then
        local buffOn = LogicHelper.isBuffStackActive(state)
        local rushAvail = Settings.AutoAds and type(state.rush) == "table"
            and state.rush.offer == "ad" and (tonumber(state.rush.adsLeft) or 0) > 0
        local boardPending = type(state.board) == "table" and state.board.formed == true and state.board.perk ~= true
        if not buffOn and (rushAvail or boardPending) and curWorth < (minWorth * 3) then
            U.setBotActivity("IPO MaxValuation: Menunggu Profit Rush / Board Perk aktif...")
            return false
        end
    end

    if not forceInflated and U.onCooldown("AutoIPO", 15) then return false end

    local opts = (type(GameConfig.FLOAT_OPTIONS) == "table" and #GameConfig.FLOAT_OPTIONS > 0)
        and GameConfig.FLOAT_OPTIONS or FallbackConfig.FLOAT_OPTIONS
    local desired = (timingMode == "ProxyLowVal") and 0.50 or (tonumber(Settings.IPOFloatPct) or 0.50)
    local bestFloat, bestDiff = opts[#opts] or 0.50, math.huge
    for _, opt in ipairs(opts) do
        local d = math.abs((tonumber(opt) or 0) - desired)
        if d < bestDiff then bestDiff, bestFloat = d, tonumber(opt) or 0.50 end
    end

    local prevTime = Runtime.LastStateTime
    local ok, r2, r3 = U.safeInvoke("GoPublic", bestFloat)
    if ok == true then
        local raised = tonumber(r2) or tonumber(r3) or 0
        U.setBotActivity(string.format("IPO GoPublic (%.0f%% · %s) sukses! (+%s)", bestFloat * 100, timingMode, U.formatMoney(raised)))
        U.pushLog(string.format("🚀 IPO GoPublic (%.0f%% · %s)! Modal Gratis +%s", bestFloat * 100, timingMode, U.formatMoney(raised)))
        U.waitForStateUpdate(prevTime, 0.55, U.getCid(state))
        if Runtime.LastStateTime <= prevTime then
            local fSt = U.safeInvoke("GetState")
            if type(fSt) == "table" then
                Runtime.LatestState, Runtime.LastStateTime, Runtime.LocalSpentCash, Runtime.LocalSpentCid = fSt, os.clock(), 0, U.getCid(fSt)
                if fSt.isSub ~= true then Runtime.LocalSpentMain = 0 end
            end
        end
        -- Jika dipicu dari loop luar (bukan dari Kite.runBlitz), langsung eksekusi Full Unwind + SellEmpire agar tidak terlewat
        if not forceInflated and isMegaMode and Settings.KiteAutoUnwind and not Runtime.BotPaused and type(Kite.unwindAllAfterIPO) == "function" then
            local fresh = U.getFreshState() or state
            pcall(Kite.unwindAllAfterIPO, fresh)
            if Settings.AutoSellEmpire and not Runtime.BotPaused then
                pcall(Auto.checkAndSellEmpire, U.getFreshState() or fresh)
            end
        end
        return true
    else
        U.setCooldown("AutoIPO", 45)
        if r2 then U.pushLog("AutoIPO wait: " .. tostring(r2)) end
        return false
    end
end

-- ==========================================
-- CELAH #3: EARLY SYNERGY DEALS LOCK (EXACT GetDeals / BuyCompany -> +25% REVENUE GLOBAL)
-- ==========================================
do
    function Auto.fetchDeals(force)
        local now = os.clock()
        if not force and type(Runtime.CachedDeals) == "table" and (now - (Runtime.CachedDealsTime or 0)) < 15 then
            return Runtime.CachedDeals
        end
        local res = U.safeInvoke("GetDeals")
        Runtime.CachedDealsTime = now
        if type(res) == "table" and type(res.list) == "table" then
            local clean = {}
            for _, item in ipairs(res.list) do
                if type(item) == "table" and type(item.id) == "string" and tonumber(item.seller) then
                    table.insert(clean, item)
                end
            end
            Runtime.CachedDeals = clean
            Runtime.DealsMember = (res.member == true)
            Runtime.DealsHidden = math.max(0, math.floor(tonumber(res.hidden) or 0))
            Runtime.DealsInsider = math.max(60, tonumber(res.insider) or 600)
            return clean
        end
        return Runtime.CachedDeals or {}
    end

    local function findBestSynergyDeal(state, list, spendableMain)
        local syn = LogicHelper.getSynergyMetrics(state)
        if not syn.canBuyMore or type(list) ~= "table" or #list == 0 then return nil, syn end

        local maxBudgetPct = math.clamp(tonumber(Settings.SynergyMaxBudgetPct) or 0.50, 0.10, 1.00)
        local maxSpend = math.min(spendableMain, math.floor(spendableMain * maxBudgetPct))
        if maxSpend < syn.minBuyPrice or maxSpend < (tonumber(BoardroomConfig.DEAL_MIN_VALUE) or 25000) then
            return nil, syn
        end

        local grpWorth = math.max(tonumber(state.groupWorth) or 0, tonumber(state.netWorth) or 0)
        local srvNow = tonumber(state.now) or os.time()
        local isEarlyPhase = (grpWorth < 2e9)
        local cands = {}

        for _, item in ipairs(list) do
            if type(item) == "table" and item.mine ~= true then
                local sellerId = math.floor(tonumber(item.seller) or 0)
                local dealId = tostring(item.id or "")
                local price = math.floor(tonumber(item.price) or 0)
                local val = math.max(0, tonumber(item.value) or 0)
                local est = tonumber(item.est) or 0
                local endsAt = tonumber(item.ends) or 0
                local remSec = (endsAt > 0) and (endsAt - srvNow) or 3600
                local failKey = "SynDealFail_" .. tostring(sellerId) .. "_" .. dealId

                if sellerId > 0 and dealId ~= "" and price >= syn.minBuyPrice and price <= maxSpend
                    and remSec > 12 and U.isCooldownReady(failKey) then
                    local priceRatio = (val > 0) and (price / val) or 1.0
                    local maxRatio = (isEarlyPhase or price <= grpWorth * 0.15) and 1.50 or 1.25
                    if priceRatio <= maxRatio then
                        local paybackBonus = (est > 0) and math.min(40, (est / math.max(1, price)) * 1200) or 0
                        local cheapBonus = math.max(0, (1.50 - priceRatio) * 75)
                        local lowPriceBonus = math.max(0, (1 - (price / math.max(1, maxSpend))) * (isEarlyPhase and 65 or 35))
                        table.insert(cands, {
                            item = item, seller = sellerId, id = dealId,
                            name = tostring(item.name or dealId),
                            price = price, value = val, est = est,
                            ratio = priceRatio, score = cheapBonus + paybackBonus + lowPriceBonus,
                        })
                    end
                end
            end
        end

        if #cands == 0 then return nil, syn end
        table.sort(cands, function(a, b)
            if math.abs(a.score - b.score) > 0.5 then return a.score > b.score end
            return a.price < b.price
        end)
        return cands[1], syn
    end

    function Auto.hasQualifyingSynergyDeal(state)
        if not Settings.AutoSynergyDeals or type(state) ~= "table" or state.isSub == true then return false end
        local syn = LogicHelper.getSynergyMetrics(state)
        if not syn.canBuyMore then return false end
        local list = Runtime.CachedDeals
        if type(list) ~= "table" or #list == 0 then return false end
        local best = findBestSynergyDeal(state, list, U.getSpendableCash(state, true))
        return best ~= nil
    end

    function Auto.buySynergyDeals(state)
        if not Settings.AutoSynergyDeals or Runtime.BotPaused or type(state) ~= "table" or state.isSub == true then return false end
        local syn = LogicHelper.getSynergyMetrics(state)
        if not syn.canBuyMore then return false end
        if U.onCooldown("SynergyDealsScan", 16) then return false end

        local list = Auto.fetchDeals(false)
        local spendableMain = U.getSpendableCash(state, true)
        local best = findBestSynergyDeal(state, list, spendableMain)
        if not best then return false end

        if U.onCooldown("BuySynergyDeal", 20) then return false end
        local prevTime = Runtime.LastStateTime
        U.setBotActivity(string.format("Early Synergy (%d/%d): Beli %s (%s)...", syn.count + 1, syn.max, best.name, U.formatMoney(best.price)))
        local ok, err = U.safeInvoke("BuyCompany", best.seller, best.id, best.price)
        if ok == true then
            U.trackSpend(state, best.price, true)
            Runtime.SubCreatedAt[string.lower(best.name)] = os.clock()
            Runtime.Cooldowns["CycleSubs"] = 0
            Runtime.CachedDealsTime = 0
            U.pushLog(string.format("🤝 EARLY SYNERGY +%d%% (%d/%d): Beli %s (%s · %.0f%% val)",
                math.floor((BoardroomConfig.SYNERGY or 0.05) * 100 + 0.5),
                syn.count + 1, syn.max, best.name, U.formatMoney(best.price), best.ratio * 100))
            U.waitForStateUpdate(prevTime, 0.85)
            return true
        else
            U.setCooldown("SynDealFail_" .. tostring(best.seller) .. "_" .. best.id, 60)
            if err then U.pushLog("Synergy Deal wait: " .. tostring(err)) end
            return false
        end
    end
end

-- Scoped Ad Closer (Zero False Close)
do
    local function isVis(inst)
        local c = inst
        while c and c ~= game do
            if c:IsA("GuiObject") and not c.Visible then return false
            elseif c:IsA("LayerCollector") then return c.Enabled end
            c = c.Parent
        end
        return true
    end

    local function hasCountdown(raw)
        if type(raw) ~= "string" or raw == "" then return false end
        local s = (string.lower(raw:gsub("<[^>]+>", "")):gsub("^%s+", ""):gsub("%s+$", ""))
        if s == "" then return false end
        for m, sec in s:gmatch("(%d+):(%d%d)") do
            if (tonumber(m) or 0) > 0 or (tonumber(sec) or 0) > 0 then return true end
        end
        local n1 = s:match("^(%d+)%s*s$") or s:match("(%d+)%s*sec") or s:match("[(%s](%d+)%s*s[%)%s%.%!]") or s:match("^(%d%d?)$")
        if n1 and (tonumber(n1) or 0) > 0 then return true end
        local endSec = s:match("(%d+)%s*s[%)%.%!]*$")
        if endSec and (tonumber(endSec) or 0) > 0 and not s:match("per%s+%d+s") then return true end
        local kw = s:match("wait%s*:?%s*(%d+)") or s:match("remaining%s*:?%s*(%d+)") or s:match("closes?%s+in%s*:?%s*(%d+)")
            or s:match("ends?%s+in%s*:?%s*(%d+)") or s:match("reward%s+in%s*:?%s*(%d+)") or s:match("skip%s+in%s*:?%s*(%d+)") or s:match("(%d+)%s+left")
        return kw ~= nil and (tonumber(kw) or 0) > 0
    end

    local function btnText(btn)
        local p = {}
        if btn:IsA("TextButton") and btn.Text ~= "" then table.insert(p, btn.Text) end
        for _, ch in ipairs(btn:GetChildren()) do
            if ch:IsA("TextLabel") and ch.Visible and ch.Text ~= "" then table.insert(p, ch.Text) end
        end
        return table.concat(p, " ")
    end

    local function clickBtn(btn)
        if type(firesignal) == "function" then
            if pcall(firesignal, btn.Activated) then pcall(firesignal, btn.MouseButton1Click); return true end
        end
        if type(getconnections) == "function" then
            for _, sig in ipairs({ btn.Activated, btn.MouseButton1Click }) do
                local ok, conns = pcall(getconnections, sig)
                if ok and type(conns) == "table" and #conns > 0 then
                    for _, c in ipairs(conns) do
                        if pcall(function() c:Fire() end) or (type(c.Function) == "function" and pcall(c.Function)) then return true end
                    end
                end
            end
        end
        if S.VirtualInputManager then
            local sg = btn:FindFirstAncestorOfClass("ScreenGui")
            local ix, iy = 0, 0
            if sg and not sg.IgnoreGuiInset then
                local ok, tl = pcall(function() return S.GuiService:GetGuiInset() end)
                if ok and typeof(tl) == "Vector2" then ix, iy = tl.X, tl.Y end
            end
            local cx, cy = math.floor(btn.AbsolutePosition.X + btn.AbsoluteSize.X * 0.5 + ix), math.floor(btn.AbsolutePosition.Y + btn.AbsoluteSize.Y * 0.5 + iy)
            if cx > 0 and cy > 0 then
                return pcall(function()
                    S.VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, true, game, 1)
                    task.wait(0.04)
                    S.VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, false, game, 1)
                end)
            end
        end
        return false
    end

    local function isAdName(name)
        local n = string.lower(name or "")
        if n == "" or n == "corporatehub_ui" or n == "corporatehub_vis" then return false end
        return n:find("adgui") or n:find("videoad") or n:find("rewardedad") or n:find("rewardad")
            or n:find("boardad") or n:find("sponsor") or n:find("advert") or n:find("commercial")
            or n:match("^ad[%s_%-]") or n:match("[%s_%-]ad$") or n == "ad" or n == "ads"
    end

    local function inspectAd(container, trust)
        if not container or not container.Parent then return false, false end
        if container:IsA("GuiObject") and not container.Visible then return false, false end
        if container:IsA("LayerCollector") and not container.Enabled then return false, false end

        local isAd, hasTimer, hasDone, hasPrompt, closes = (trust == true or isAdName(container.Name)), false, false, false, {}
        for _, d in ipairs(container:GetDescendants()) do
            if d:IsA("TextLabel") and isVis(d) and d.Text ~= "" then
                local low = string.lower(d.Text:gsub("<[^>]+>", ""))
                if low:find("sell empire") or low:find("start over") or low:find("cancel contract") or low:find("sell subsidiary") or low:find("duel") then return false, false end
                if not isAd and not low:find("ad revenue") and not low:find("advertising market") then
                    if low:find("video ad") or low:find("rewarded ad") or low:find("ad reward") or low:find("watching ad")
                        or low:find("ad finished") or low:find("ad complete") or low:find("thanks for watching") or low:find("sponsored") then isAd = true end
                end
                if low:find("complete") or low:find("finished") or low:find("reward granted") or low:find("thanks for watching") or low:find("you can close") then hasDone = true end
                if hasCountdown(d.Text) then hasTimer = true end
            elseif d:IsA("GuiButton") and isVis(d) and d.Active ~= false and d.AbsoluteSize.X >= 8 then
                local raw = btnText(d)
                local txt = (string.lower(raw:gsub("<[^>]+>", "")):gsub("^%s+", ""):gsub("%s+$", ""))
                local nm = string.lower(d.Name or "")
                if txt:find("watch") or txt:find("play ad") or txt:find("confirm") or txt:find("buy") or txt:find("sell") or txt:find("robux") then
                    hasPrompt = true
                elseif hasCountdown(raw) then
                    hasTimer = true
                elseif txt == "x" or txt == "✕" or txt == "✖" or txt == "×" or txt == "close" or txt == "done" or txt == "ok" or txt == "skip"
                    or txt == "claim" or txt == "collect" or txt == "continue" or txt == "dismiss" or txt:find("close") or txt:find("claim")
                    or (txt == "" and (nm:find("close") or nm:find("exit") or nm:find("dismiss") or nm:find("skip") or nm:find("claim"))) then
                    table.insert(closes, d)
                end
            end
        end
        if not isAd or (hasPrompt and not hasTimer) then return false, false end

        local now = os.clock()
        local tr = Runtime.AdTracker[container]
        if not tr then tr = { firstSeen = now, sawTimer = false, endedAt = nil }; Runtime.AdTracker[container] = tr end
        if hasTimer then tr.sawTimer, tr.endedAt = true, nil; return false, true end
        if #closes == 0 then return false, true end

        local ready = false
        if tr.sawTimer then
            if not tr.endedAt then tr.endedAt = now; return false, true end
            ready = (now - tr.endedAt) >= 0.6
        elseif hasDone and (now - tr.firstSeen) >= 0.5 then ready = true
        elseif trust and (now - tr.firstSeen) >= 2.0 then ready = true end
        if not ready then return false, true end

        for _, b in ipairs(closes) do
            if b and b.Parent and isVis(b) and clickBtn(b) then
                Runtime.AdTracker[container] = nil
                U.pushLog("Auto-closed finished ad!")
                return true, false
            end
        end
        return false, true
    end

    function Auto.closeFinishedAds()
        if U.onCooldown("AutoCloseAd", 0.8) then return end
        local anyActive = false
        local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        if pg then
            local root = pg:FindFirstChild("CorpUI") and pg.CorpUI:FindFirstChild("Root")
            if root then
                for _, folderName in ipairs({ "Modals", "Overlay" }) do
                    local f = root:FindFirstChild(folderName)
                    if f then
                        for _, ch in ipairs(f:GetChildren()) do
                            local cl, ac = inspectAd(ch, false)
                            if ac then anyActive = true end
                            if cl then Runtime.AdCurrentlyOpen = false return end
                        end
                    end
                end
            end
            for _, sg in ipairs(pg:GetChildren()) do
                if sg:IsA("ScreenGui") and sg.Enabled and sg.Name ~= "CorpUI" and sg.Name ~= "CorporateHub_UI" and sg.Name ~= "CorporateHub_Vis" and isAdName(sg.Name) then
                    local cl, ac = inspectAd(sg, true)
                    if ac then anyActive = true end
                    if cl then Runtime.AdCurrentlyOpen = false return end
                end
            end
        end
        pcall(function()
            for _, ch in ipairs(S.CoreGui:GetChildren()) do
                if ch:IsA("ScreenGui") and ch.Enabled and isAdName(ch.Name) then
                    local cl, ac = inspectAd(ch, true)
                    if ac then anyActive = true end
                    if cl then Runtime.AdCurrentlyOpen = false return end
                end
            end
        end)
        Runtime.AdCurrentlyOpen = anyActive
    end
end

-- Exact Bulk OpenUnit (Arg ke-5 qty 1..10 + Business Error Guard)
do
    local function isBizErr(msg)
        if type(msg) ~= "string" then return false end
        local l = string.lower(msg)
        return l:find("cash") or l:find("money") or l:find("afford") or l:find("enough") or l:find("unlock")
            or l:find("worth") or l:find("limit") or l:find("max") or l:find("slot") or l:find("listed") or l:find("cooldown")
    end

    function Auto.openUnit(kind, tier, region, product, qty)
        local kDef = U.getUnitKindDef(kind)
        local prodArg = (kDef and kDef.usesProduct == true) and product or nil
        local wantQty = math.clamp(math.floor(tonumber(qty) or 1), 1, 10)
        if not Runtime.BulkOpenSupported then wantQty = 1 end

        local ok, msg, opened = false, nil, nil
        if Runtime.OpenUnitSig == 0 or Runtime.OpenUnitSig == 1 then
            ok, msg, opened = U.safeInvoke("OpenUnit", kind, tier, region, prodArg, wantQty)
            if ok == true then
                Runtime.OpenUnitSig = 1
                local cnt = math.max(1, math.floor(tonumber(opened) or wantQty))
                return true, msg, cnt
            end
            if isBizErr(msg) then return false, msg, 0 end
        end
        if Runtime.OpenUnitSig == 0 or Runtime.OpenUnitSig == 2 then
            ok, msg, opened = U.safeInvoke("OpenUnit", kind, tier, prodArg, region, wantQty)
            if ok == true then
                Runtime.OpenUnitSig = 2
                local cnt = math.max(1, math.floor(tonumber(opened) or wantQty))
                return true, msg, cnt
            end
            if isBizErr(msg) then return false, msg, 0 end
        end
        if Runtime.OpenUnitSig == 0 or Runtime.OpenUnitSig == 3 then
            ok, msg, opened = U.safeInvoke("OpenUnit", { kind = kind, tier = tier, region = region, product = prodArg, qty = wantQty })
            if ok == true then
                Runtime.OpenUnitSig = 3
                local cnt = math.max(1, math.floor(tonumber(opened) or wantQty))
                return true, msg, cnt
            end
        end
        return false, msg, 0
    end
end

-- Celah #7: Real Estate Anti-Depresiasi & Capital Gain Arbitrage
function Auto.runPropertyArbitrage(state)
    if not Settings.AutoPropertyArbitrage or Runtime.BotPaused or type(state) ~= "table" or LogicHelper.isCompanyListed(state) then return false end
    if type(state.units) ~= "table" or type(state.propertyIndex) ~= "table" then return false end
    local cid = U.getCid(state)
    if U.onCooldown("PropArbitrage_" .. cid, 20) then return false end

    local bestBuyReg, bestBuyIdx = LogicHelper.pickBestPropertyRegion(state)
    if bestBuyIdx > 0.98 then return false end

    local fee = tonumber(GameConfig.PROPERTY_SALE_FEE) or 0.05
    local bestSell = nil
    for k, u in pairs(state.units) do
        if type(u) == "table" and u.kind == "property" and not LogicHelper.isUnitBuilding(u) then
            local uReg = tostring(u.region or "NA")
            local curIdx = tonumber(state.propertyIndex[uReg]) or 1.0
            local buyIdx = math.max(0.05, tonumber(u.idx) or 1.0)
            local netGain = ((curIdx / buyIdx) * (1 - fee)) - 1
            if netGain >= 0.12 and uReg ~= bestBuyReg and (curIdx - bestBuyIdx) >= 0.15 then
                if not bestSell or netGain > bestSell.netGain then
                    bestSell = { id = u.id or k, reg = uReg, netGain = netGain, val = tonumber(u.value) or 0 }
                end
            end
        end
    end
    if not bestSell then return false end

    local prevTime = Runtime.LastStateTime
    if U.safeInvoke("SellUnit", bestSell.id) == true then
        U.setBotActivity(string.format("Prop Arbitrage: Jual %s (+%.1f%%) -> Beli %s (x%.2f)", bestSell.reg, bestSell.netGain * 100, bestBuyReg, bestBuyIdx))
        U.pushLog(string.format("🏠 PROP ARBITRAGE: Jual %s (+%.1f%% | %s) -> target %s (x%.2f)", bestSell.reg, bestSell.netGain * 100, U.formatMoney(bestSell.val), bestBuyReg, bestBuyIdx))
        U.waitForStateUpdate(prevTime, 0.55, cid)
        return true
    end
    return false
end

-- ==========================================
-- V5.4 BULK SMART AUTO BUILD (ANTI-DEADLOCK SUB SLOT + CO-LOCATION + LIQUIDATE PARKED)
-- ==========================================
do
    local function shouldHoldForSubSlot(state, spendableMain)
        if type(state) ~= "table" or state.isSub == true or not Settings.AutoBuySubs then return false, 0 end
        if Settings.SubBuyMode == "Acquire" then return false, 0 end
        if Settings.AutoSynergyDeals and type(Auto.hasQualifyingSynergyDeal) == "function" and Auto.hasQualifyingSynergyDeal(state) then
            return false, 0
        end
        local grp = type(state.group) == "table" and state.group or nil
        if not grp then return false, 0 end
        local slots, used = tonumber(grp.slots) or 0, tonumber(grp.used) or 0
        if slots <= 0 or used >= slots then return false, 0 end

        local minSeed = math.max(100000, tonumber(grp.minSeed) or tonumber(GameConfig.SUB_MIN_SEED) or 100000)
        local hasHold = type(state.passes) == "table" and state.passes.holding == true
        local fee = (grp.fee ~= nil) and math.max(0, tonumber(grp.fee) or 0) or (hasHold and 0 or (tonumber(GameConfig.SUB_FEE) or 25000))
        local minTotal = minSeed + fee

        if spendableMain >= minTotal then
            return U.isCooldownReady("AutoBuySub"), minTotal
        end

        local profit = (type(state.pnl) == "table" and tonumber(state.pnl.net)) or 0
        local ticksLeft = (profit > 0) and ((minTotal - spendableMain) / profit) or math.huge
        if spendableMain >= (minTotal * 0.40) and ticksLeft <= 3 then
            return true, minTotal
        end
        return false, minTotal
    end

    local function computeOptimalBulkQty(state, snap, tKind, tTier, tReg, tProd, unitCost, spendable, freeSlots, isUrgent, reqCap)
        if freeSlots <= 1 or unitCost <= 0 then return 1 end
        local maxAfford = math.min(10, freeSlots, math.floor(spendable / unitCost))
        if maxAfford <= 1 then return 1 end

        if Settings.AutoBuildMode == "Custom" then
            return maxAfford
        end

        local tDef = U.getUnitKindDef(tKind) and U.getUnitKindDef(tKind).tiers[tTier]
        local tierCap = (tDef and tonumber(tDef.capacity)) or 0

        if tKind == "media" then
            local mktLvl = LogicHelper.getResearchLevel(state, "marketing")
            local brandCap = (GameConfig.BRAND_CAP or 0.3) + (mktLvl * (GameConfig.MARKETING_BRAND or 0.01))
            local curBrand = (type(state.brand) == "table" and tonumber(state.brand[tReg])) or 0
            local perBrand = (tDef and tonumber(tDef.brand)) or 0.04
            local needM = math.max(1, math.ceil(math.max(0, brandCap - curBrand) / math.max(0.01, perBrand)))
            local stCnt = (snap.storeCountByReg[tReg] or 0)
            local capByStore = math.max(1, math.floor(stCnt / 2) - (snap.mediaCountByReg[tReg] or 0))
            return math.clamp(math.min(needM, capByStore), 1, maxAfford)
        elseif tKind == "property" then
            local maxProps = math.max(1, math.floor(snap.maxUnits * 0.45) - (snap.totalProps or 0))
            return math.clamp(maxProps, 1, maxAfford)
        elseif tKind == "store" and tProd and tierCap > 0 then
            local wantByCap = (isUrgent and reqCap and reqCap > 0) and math.max(1, math.floor((reqCap / tierCap) + 0.35)) or 1
            local qCap = math.min(maxAfford, wantByCap)
            local safeQ = 1
            for q = 2, qCap do
                local nextBest = LogicHelper.pickBestStoreRegion(snap, tProd, state, tierCap * q)
                local fillHere = LogicHelper.calcRegionFill(state, snap, tProd, tReg, tierCap * q)
                if nextBest == tReg and fillHere >= 0.62 then
                    safeQ = q
                else
                    break
                end
            end
            return safeQ
        elseif tKind == "factory" and tProd and tierCap > 0 then
            if isUrgent and reqCap and reqCap > 0 then
                local needF = math.max(1, math.ceil(reqCap / tierCap))
                if Settings.AutoCoLocateFactories and tReg ~= "AS" then
                    local stInReg = (snap.storeCapByProdReg[tProd] and snap.storeCapByProdReg[tProd][tReg]) or 0
                    local facInReg = (snap.facRegionsByProd[tProd] and snap.facRegionsByProd[tProd][tReg]) or 0
                    local localDef = math.max(0, (stInReg / math.max(1, LogicHelper.getOptimalStoreRatio(tProd))) - facInReg)
                    if localDef > 0 then
                        needF = math.min(needF, math.max(1, math.ceil(localDef / tierCap)))
                    end
                end
                return math.clamp(needF, 1, maxAfford)
            end
            local optRatio = LogicHelper.getOptimalStoreRatio(tProd)
            local pairShare = math.max(1, math.floor(maxAfford / (1 + optRatio)))
            return math.clamp(pairShare, 1, math.min(5, maxAfford))
        end
        return 1
    end

    local function runBuildPass(state, bIdx, bMax)
        if type(state) ~= "table" or Runtime.BotPaused or LogicHelper.isCompanyListed(state) then return false end
        local cid = U.getCid(state)
        local compLabel = (state.isSub == true) and tostring(state.name or "Sub") or "Main"
        Runtime.SavingForTier[cid] = nil

        local spendable = U.getSpendableCash(state, false)
        local worth = LogicHelper.getUnlockWorth(state)
        local profit = (type(state.pnl) == "table" and tonumber(state.pnl.net)) or 0
        local maxUnits = tonumber(state.maxUnits) or (GameConfig.MAX_UNITS or 80)
        local snap = LogicHelper.buildCompanySnapshot(state)
        local bestProd = LogicHelper.getBestUnlockedProduct(worth, snap)

        if state.isSub ~= true then
            local holdSub, subTargetCost = shouldHoldForSubSlot(state, U.getSpendableCash(state, true))
            if holdSub then
                U.setBotActivity(string.format("Micro-Save Slot Sub (%s / %s)...", U.formatMoney(spendable), U.formatMoney(subTargetCost)))
                return false
            end
        end

        if spendable <= 0 then
            if state.isSub == true and not snap.isFullyMaxed then
                local nt = math.min(6, math.max(1, snap.maxOwnedTier + 1))
                local td = U.getUnitKindDef("factory") and U.getUnitKindDef("factory").tiers[nt]
                if td and (tonumber(td.unlock) or 0) <= worth then
                    Runtime.SavingForTier[cid] = { tier = nt, cost = tonumber(td.cost) or 0 }
                end
            end
            LogicHelper.recordSubTelemetry(state, snap)
            return false
        end

        local bestSell = nil
        for k, u in pairs(type(state.units) == "table" and state.units or {}) do
            if type(u) == "table" and not LogicHelper.isUnitBuilding(u) then
                local ut, uk, up = tonumber(u.tier) or 1, u.kind, u.product
                local protected = false
                if uk == "factory" and up and (snap.contractReqByProd[up] or 0) > 0 then
                    if ((snap.facCapActive[up] or 0) - LogicHelper.getUnitCapacityValue(u, false)) < ((snap.contractReqByProd[up] or 0) * 1.05) then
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

        local isFull = (snap.totalUnits >= maxUnits)
        local tKind, tTier, tReg, tProd, isUrgent, reqCap = nil, nil, nil, nil, false, nil

        if Settings.AutoBuildMode == "Custom" then
            tKind, tTier, tReg, tProd = Settings.SelKind, Settings.SelTier, Settings.SelRegion, Settings.SelProd
        else
            local starvedProd, starvedDef = nil, 0
            for _, pId in ipairs(LogicHelper.BestProductPriority) do
                local optRatio = LogicHelper.getOptimalStoreRatio(pId)
                local fCap = snap.facCapTotal[pId] or 0
                local storeFacNeed = (snap.storeCapTotal[pId] or 0) / math.max(1.0, optRatio)
                local capDef = (storeFacNeed + (snap.contractReqByProd[pId] or 0)) - fCap
                local npcLeak = (snap.storeNpcLeakByProd and snap.storeNpcLeakByProd[pId]) or 0
                local def = math.max(capDef, npcLeak)
                local minDef = math.max(500, fCap * 0.10)
                if def > minDef and def > starvedDef then starvedProd, starvedDef = pId, def end
            end

            local unpProd, unpSurp = nil, 0
            if not starvedProd then
                for _, pId in ipairs(LogicHelper.BestProductPriority) do
                    if LogicHelper.isProductViableForTier(pId, worth) then
                        local optRatio = LogicHelper.getOptimalStoreRatio(pId)
                        local freeF = math.max(0, (snap.facCapTotal[pId] or 0) - (snap.contractReqByProd[pId] or 0))
                        local targetStoreCap = freeF * optRatio
                        local sCap = snap.storeCapTotal[pId] or 0
                        local gap = math.min(targetStoreCap - sCap, LogicHelper.getWorldProductPoolCap(pId) - sCap)
                        if gap > math.max(500, sCap * 0.08) and gap > unpSurp then unpProd, unpSurp = pId, gap end
                    end
                end
            end

            if starvedProd then
                tKind, tReg, tProd, isUrgent, reqCap = "factory", LogicHelper.pickBestFactoryRegion(state, snap, starvedProd, 6), starvedProd, true, starvedDef
            elseif unpProd then
                tKind, tReg, tProd, isUrgent, reqCap = "store", LogicHelper.pickBestStoreRegion(snap, unpProd, state), unpProd, true, unpSurp
            else
                local medReg = (Settings.AutoBuildMode == "Smart") and LogicHelper.pickBestMediaRegion(state, snap) or nil
                if medReg then
                    tKind, tReg, tProd = "media", medReg, nil
                else
                    local coreRetailFull = LogicHelper.areCoreRetailPoolsFull(worth, snap)
                    local propHighT, propHighDef = LogicHelper.getHighestUnlockedTier("property", worth)
                    local propCost = (propHighDef and tonumber(propHighDef.cost)) or 950000000
                    local pharmaFacCap = snap.facCapTotal["pharma"] or 0
                    local readyForSmartCity = (pharmaFacCap >= 260000000) or (spendable >= 2500000000)

                    if Settings.AutoBuildMode == "Smart" and coreRetailFull and readyForSmartCity
                        and propHighT >= 6 and spendable >= propCost and (snap.totalProps or 0) < math.floor(maxUnits * 0.45) then
                        local bestPropReg = LogicHelper.pickBestPropertyRegion(state)
                        tKind, tReg, tProd = "property", bestPropReg, nil
                    else
                        tKind, tReg, tProd = "factory", LogicHelper.pickBestFactoryRegion(state, snap, bestProd, 6), bestProd
                    end
                end
            end

            if isFull then
                if not Settings.AutoReplaceOld or not bestSell then LogicHelper.recordSubTelemetry(state, snap); return false end
                if bestSell.tier >= LogicHelper.getHighestUnlockedTier(tKind, worth) then LogicHelper.recordSubTelemetry(state, snap); return false end
                if isUrgent and tKind == "store" then
                    local nextTD = U.getUnitKindDef("store") and U.getUnitKindDef("store").tiers[bestSell.tier + 1]
                    if nextTD and (tonumber(nextTD.capacity) or 0) > ((reqCap or 0) * 1.25) then
                        isUrgent = false
                        local optRatio = LogicHelper.getOptimalStoreRatio(bestProd)
                        local bpTargetStore = math.max(0, (snap.facCapTotal[bestProd] or 0) - (snap.contractReqByProd[bestProd] or 0)) * optRatio
                        local bpUsed = snap.storeCapTotal[bestProd] or 0
                        if (bpTargetStore - bpUsed) > 500 and bpUsed < (LogicHelper.getWorldProductPoolCap(bestProd) * 0.92) and LogicHelper.isProductViableForTier(bestProd, worth) then
                            tKind, tReg, tProd = "store", LogicHelper.pickBestStoreRegion(snap, bestProd, state), bestProd
                        else
                            tKind, tReg, tProd = "factory", LogicHelper.pickBestFactoryRegion(state, snap, bestProd, 6), bestProd
                        end
                    end
                end
            end

            local highT, highDef = LogicHelper.getHighestUnlockedTier(tKind, worth)
            local tiers = (U.getUnitKindDef(tKind) and U.getUnitKindDef(tKind).tiers) or {}

            local floorTier = 1
            if isFull and bestSell then
                floorTier = bestSell.tier + 1
            elseif (profit > 0 or snap.buildingCount > 0) and snap.maxOwnedTier >= 2 then
                floorTier = math.min(highT, math.max(2, math.max(snap.maxOwnedTier, highT - 1)))
            end
            local minT = math.min(highT, floorTier)
            if isFull and bestSell and (bestSell.tier + 1) > highT then LogicHelper.recordSubTelemetry(state, snap); return false end

            if isUrgent and reqCap then
                if tKind == "factory" and highDef and (tonumber(highDef.cost) or 0) <= spendable then
                    tTier = highT
                else
                    local bestMatch = nil
                    for t = highT, minT, -1 do
                        local d = tiers[t]
                        if d and (tonumber(d.unlock) or 0) <= worth and (tonumber(d.cost) or 0) <= spendable then
                            local cap = tonumber(d.capacity) or 0
                            if (tKind == "store" and cap <= reqCap * 1.35) or (tKind ~= "store" and (cap <= reqCap * 2.5 or t == minT)) then
                                bestMatch = t; break
                            end
                        end
                    end
                    if not bestMatch then
                        local fd = tiers[minT]
                        if fd and (tonumber(fd.unlock) or 0) <= worth and (tonumber(fd.cost) or 0) <= spendable then
                            bestMatch = minT
                        else
                            if fd then
                                local needC = tonumber(fd.cost) or 0
                                if Settings.StockParkSavings and type(Stock.liquidateForGoal) == "function" and Stock.liquidateForGoal(state, needC, "Build T" .. tostring(minT)) then
                                    return true
                                end
                                Runtime.SavingForTier[cid] = { tier = minT, cost = needC }
                                if state.isSub ~= true then
                                    U.setBotActivity(string.format("Menabung T%d %s (%s / %s)", minT, tKind, U.formatMoney(spendable), U.formatMoney(needC)))
                                end
                            end
                            LogicHelper.recordSubTelemetry(state, snap); return false
                        end
                    end
                    tTier = bestMatch
                end
            else
                tTier = highT
                if highDef and (tonumber(highDef.cost) or 0) > spendable then
                    local highCost = tonumber(highDef.cost) or 0
                    if snap.maxOwnedTier >= highT then
                        if Settings.StockParkSavings and type(Stock.liquidateForGoal) == "function" and Stock.liquidateForGoal(state, highCost, "Build T" .. tostring(highT)) then
                            return true
                        end
                        Runtime.SavingForTier[cid] = { tier = highT, cost = highCost }
                        if state.isSub ~= true then
                            U.setBotActivity(string.format("Menabung T%d %s (%s / %s)", highT, tKind, U.formatMoney(spendable), U.formatMoney(highCost)))
                        end
                        LogicHelper.recordSubTelemetry(state, snap); return false
                    end
                    local goalT = math.clamp(math.max(minT, (snap.maxOwnedTier > 0) and (snap.maxOwnedTier + 1) or highT), minT, highT)
                    local goalCost = (tiers[goalT] and tonumber(tiers[goalT].cost)) or highCost
                    local ticksToGoal = (profit > 0) and ((goalCost - spendable) / profit) or math.huge
                    if ((profit > 0) or (snap.buildingCount > 0)) and snap.maxOwnedTier > 0
                        and (isFull or snap.totalUnits >= (maxUnits - 2) or spendable >= (goalCost * 0.65) or ticksToGoal <= 8) then
                        if Settings.StockParkSavings and type(Stock.liquidateForGoal) == "function" and Stock.liquidateForGoal(state, goalCost, "Build T" .. tostring(goalT)) then
                            return true
                        end
                        Runtime.SavingForTier[cid] = { tier = goalT, cost = goalCost }
                        if state.isSub ~= true then
                            U.setBotActivity(string.format("Menabung naik T%d %s (%s / %s)", goalT, tKind, U.formatMoney(spendable), U.formatMoney(goalCost)))
                        end
                        LogicHelper.recordSubTelemetry(state, snap); return false
                    end
                    local picked = nil
                    for t = goalT, minT, -1 do
                        local d = tiers[t]
                        if d and (tonumber(d.unlock) or 0) <= worth and (tonumber(d.cost) or 0) <= spendable then picked = t; break end
                    end
                    if not picked then
                        local fd = tiers[minT]
                        if fd then Runtime.SavingForTier[cid] = { tier = minT, cost = tonumber(fd.cost) or 0 } end
                        LogicHelper.recordSubTelemetry(state, snap); return false
                    end
                    tTier = picked
                end
            end

            if tKind == "store" and tProd then
                local stDef = tiers[tTier]
                tReg = LogicHelper.pickBestStoreRegion(snap, tProd, state, stDef and tonumber(stDef.capacity))
            elseif tKind == "factory" and tProd then
                tReg = LogicHelper.pickBestFactoryRegion(state, snap, tProd, tTier)
            end
        end

        local tDef = U.getUnitKindDef(tKind) and U.getUnitKindDef(tKind).tiers[tTier]
        if not tDef then return false end
        local unitCost = tonumber(tDef.cost) or 0
        if (tonumber(tDef.unlock) or 0) > worth or unitCost > spendable then
            if isFull and Settings.AutoReplaceOld and bestSell and bestSell.tier < tTier then
                if Settings.StockParkSavings and type(Stock.liquidateForGoal) == "function" and Stock.liquidateForGoal(state, unitCost, "Replace T" .. tostring(tTier)) then
                    return true
                end
                Runtime.SavingForTier[cid] = { tier = tTier, cost = unitCost }
            end
            return false
        end

        if isFull then
            if Settings.AutoReplaceOld and bestSell and bestSell.tier < tTier and not U.onCooldown("AutoReplaceSell_" .. cid, 0.4) then
                local prevTime = Runtime.LastStateTime
                U.setBotActivity(string.format("[%s] Replace T%d %s -> T%d...", compLabel, bestSell.tier, tostring(bestSell.kind), tTier))
                if U.safeInvoke("SellUnit", bestSell.id) == true then
                    U.pushLog(string.format("[%s] Replaced T%d %s -> T%d", tostring(state.name or cid), bestSell.tier, tostring(bestSell.kind), tTier))
                    U.waitForStateUpdate(prevTime, 0.55, cid)
                    return true
                end
            end
            LogicHelper.recordSubTelemetry(state, snap); return false
        end

        local freeSlots = math.max(0, maxUnits - snap.totalUnits)
        local bulkQty = computeOptimalBulkQty(state, snap, tKind, tTier, tReg, tProd, unitCost, spendable, freeSlots, isUrgent, reqCap)
        local prevTime = Runtime.LastStateTime
        local prodTag = tProd and (" " .. tostring(tProd)) or ""
        local qtyTag = (bulkQty > 1) and (" x" .. tostring(bulkQty)) or ""
        U.setBotActivity(string.format("[%s] Bulk Build %s T%d%s%s (%s) [%d/%d]", compLabel, tKind, tTier, qtyTag, prodTag, tReg, bIdx or 1, bMax or 1))

        local ok, msg, builtCnt = Auto.openUnit(tKind, tTier, tReg, tProd, bulkQty)
        if ok then
            local actualCnt = math.max(1, tonumber(builtCnt) or bulkQty)
            U.trackSpend(state, unitCost * actualCnt, false)
            local builtTag = (actualCnt > 1) and (" x" .. tostring(actualCnt)) or ""
            U.pushLog(string.format("%sAutoBuilt %s T%d%s (%s%s)", (state.isSub == true) and ("[" .. tostring(state.name or "Sub") .. "] ") or "", tKind, tTier, builtTag, tReg, prodTag))
            LogicHelper.recordSubTelemetry(U.waitForStateUpdate(prevTime, 0.55, cid) or state)
            return true
        else
            U.setCooldown("AutoBuild_" .. cid, 6)
            if msg then U.pushLog("AutoBuild wait: " .. tostring(msg)) end
            LogicHelper.recordSubTelemetry(state, snap)
            return false
        end
    end

    function Auto.autoBuild(state)
        if type(state) ~= "table" or Runtime.BotPaused or LogicHelper.isCompanyListed(state) then return end
        if state.isSub ~= true and Runtime.MainNeedsEmpireCash and Settings.AutoMegaproject then return end
        local cid = U.getCid(state)
        if U.onCooldown("AutoBuild_" .. cid, (Settings.ReservePct <= 0.001) and 0.8 or 2.0) then return end

        local maxPasses = (Settings.ReservePct <= 0.001) and 6 or 3
        local curState = state
        for i = 1, maxPasses do
            if not Runtime.Alive or Runtime.BotPaused or not Settings.AutoBuild then break end
            if type(curState) ~= "table" or U.getCid(curState) ~= cid then break end
            local beforeTime = Runtime.LastStateTime
            if not runBuildPass(curState, i, maxPasses) then break end
            if Runtime.LastStateTime <= beforeTime then break end
            local latest = Runtime.LatestState
            if type(latest) == "table" and U.getCid(latest) == cid then curState = latest else break end
        end
    end
end

-- Anti-Penalty Contracts + Director Quest Safe Mode
do
    local function cancelContract(id)
        local ok, msg = false, nil
        if Runtime.CancelContractSig == 0 or Runtime.CancelContractSig == 1 then
            ok, msg = U.safeInvoke("CancelContract", id)
            if ok == true then Runtime.CancelContractSig = 1 return true, msg end
        end
        if Runtime.CancelContractSig == 0 or Runtime.CancelContractSig == 2 then
            ok, msg = U.safeInvoke("CancelContract", { id = id })
            if ok == true then Runtime.CancelContractSig = 2 return true, msg end
        end
        return false, msg
    end

    function Auto.hasFactory(state)
        for _, u in pairs(type(state.units) == "table" and state.units or {}) do
            if type(u) == "table" and u.kind == "factory" and not LogicHelper.isUnitBuilding(u) then return true end
        end
        return false
    end

    function Auto.acceptContracts(state, forDirectorReq)
        if Runtime.BotPaused then return false end
        local contracts = state.contracts
        if type(contracts) ~= "table" then return false end
        local active = type(contracts.active) == "table" and contracts.active or {}
        local offers = type(contracts.offers) == "table" and contracts.offers or {}
        local actCnt, offCnt = U.countEntries(active), U.countEntries(offers)
        local maxC = tonumber(state.maxContracts) or (GameConfig.CONTRACT_SLOTS or 3)
        if actCnt == 0 and offCnt == 0 then return false end

        local cid, isSub = U.getCid(state), (state.isSub == true)
        local tag = isSub and ("[" .. tostring(state.name or "Sub") .. "] ") or ""
        if not forDirectorReq and U.onCooldown("AcceptContract_" .. cid, 3.0) then return false end

        local prodsCfg = GameConfig.Products or FallbackConfig.Products
        local snap = LogicHelper.buildCompanySnapshot(state)
        local cancelFeeRate, penRate, bonusRate = GameConfig.CONTRACT_CANCEL_FEE or 0.15, GameConfig.CONTRACT_PENALTY or 0.50, GameConfig.CONTRACT_BONUS or 0.10
        local cCdKey = "CancelBadContract_" .. cid

        if actCnt > 0 and U.isCooldownReady(cCdKey) then
            for p, list in pairs(snap.activeListByProd) do
                if p ~= "_any" then
                    local facCap, matCost, totalReq = snap.facCapActive[p] or 0, LogicHelper.getProductMatCost(snap, p), snap.contractReqByProd[p] or 0
                    local anyShort = false
                    for _, it in ipairs(list) do if it.hasShortfall then anyShort = true; break end end
                    if (facCap <= 0) or anyShort or (snap.pnlPenalty > 0 and totalReq > facCap * 0.85) or totalReq > facCap * 0.98 then
                        table.sort(list, function(a, b)
                            if a.hasShortfall ~= b.hasShortfall then return a.hasShortfall end
                            if a.priceMult ~= b.priceMult then return a.priceMult < b.priceMult end
                            return a.reqVal > b.reqVal
                        end)
                        local w = list[1]
                        if w and w.ticks >= 1 then
                            local sr = (facCap <= 0) and 1.0 or math.clamp((totalReq - facCap) / math.max(1, w.reqVal), 0.25, 1.0)
                            if w.hasShortfall or (facCap <= 0) or (penRate * sr * w.reqVal * w.ticks) > (cancelFeeRate * w.priceMult * w.reqVal * w.ticks) or w.ticks >= 3 then
                                U.setCooldown(cCdKey, 6)
                                if cancelContract(w.id) then U.pushLog(string.format("%sCanceled penalty contract %s", tag, tostring(p))); return true end
                            end
                        end
                    else
                        for _, it in ipairs(list) do
                            local loss = matCost - it.priceMult
                            if loss > 0.02 and (loss * it.ticks) > (it.priceMult * it.ticks * cancelFeeRate) and it.ticks >= 4 then
                                U.setCooldown(cCdKey, 6)
                                if cancelContract(it.id) then U.pushLog(string.format("%sCanceled losing contract %s", tag, tostring(p))); return true end
                            end
                        end
                    end
                end
            end
        end

        if (isSub and Settings.SubContractMode == "CancelOnly") or not Auto.hasFactory(state) or actCnt >= maxC or offCnt == 0 then return false end
        if isSub and Settings.SubContractMode == "SafeSurplus" then
            local net = (type(state.pnl) == "table" and tonumber(state.pnl.net)) or 0
            if snap.pnlPenalty > 0 or ((snap.debt > 0) and (not Settings.AutoTakeLoan or net <= 0)) or (tonumber(state.cash) or 0) <= 0 then return false end
        end

        local surplus = {}
        for p, fCap in pairs(snap.facCapActive) do
            if forDirectorReq then
                surplus[p] = math.max(0, fCap - (snap.contractReqByProd[p] or 0))
            else
                local optRatio = LogicHelper.getOptimalStoreRatio(p)
                local stNeed = (snap.storeCapTotal[p] or 0) / math.max(1.0, optRatio)
                surplus[p] = (isSub and Settings.SubContractMode == "SafeSurplus" and Settings.AutoBuild and stNeed <= 0)
                    and 0 or (fCap - stNeed - (snap.contractReqByProd[p] or 0))
            end
        end

        local spotFloor = (GameConfig.SPOT_PRICE or 0.5) + 0.08
        local sf = forDirectorReq and 0.90 or ((isSub and Settings.SubContractMode == "SafeSurplus") and 0.72 or 0.82)
        local minM, valid = forDirectorReq and 0.05 or (isSub and 0.16 or 0.12), {}
        for k, off in pairs(offers) do
            if type(off) == "table" then
                local p = off.product or off.prod or off.item
                local fCap, surp = p and snap.facCapActive[p] or 0, p and surplus[p] or 0
                if p and fCap > 0 and surp > 0 then
                    local reqVal, pm, ticks, _, amb = LogicHelper.getContractMetrics(off, prodsCfg[p], fCap)
                    if not amb and reqVal > 0 then
                        local netM = pm - LogicHelper.getProductMatCost(snap, p)
                        if reqVal <= (surp * sf) and pm >= spotFloor and netM >= minM then
                            local effM = netM + ((bonusRate * pm) / math.max(5, ticks))
                            table.insert(valid, { key = off.id or k, product = p, reqVal = reqVal, priceMult = pm, margin = netM, ticks = ticks, score = effM * reqVal })
                        end
                    end
                end
            end
        end
        if forDirectorReq then
            table.sort(valid, function(a, b)
                if a.reqVal ~= b.reqVal then return a.reqVal < b.reqVal end
                return a.ticks < b.ticks
            end)
        else
            table.sort(valid, function(a, b) return a.score > b.score end)
        end

        local left, acc = forDirectorReq and 1 or (maxC - actCnt), 0
        for _, o in ipairs(valid) do
            if Runtime.BotPaused or not Runtime.Alive or acc >= left then break end
            if o.reqVal <= ((surplus[o.product] or 0) * sf) then
                if U.safeInvoke("AcceptContract", o.key) == true then
                    surplus[o.product] = (surplus[o.product] or 0) - o.reqVal
                    acc = acc + 1
                    U.pushLog(string.format("%s%sContract: %s (%.0f%% | +%.0f%%)", tag, forDirectorReq and "Director Req -> " or "Sync ", tostring(o.product), o.priceMult * 100, o.margin * 100))
                else
                    U.setCooldown("AcceptContract_" .. cid, 10); break
                end
                task.wait(0.10)
            end
        end
        return acc > 0
    end
end

-- V5.4 WAVE UPGRADE (ANTI-T1 WASTE + UpgradeAll)
function Auto.upgradeUnits(state)
    if type(state.units) ~= "table" or Runtime.BotPaused or LogicHelper.isCompanyListed(state) then return end
    if state.isSub ~= true and Runtime.MainNeedsEmpireCash and Settings.AutoMegaproject then return end
    local cid, spendable = U.getCid(state), U.getSpendableCash(state, false)
    if spendable <= 0 or U.onCooldown("UpgradeUnits_" .. cid, 2.0) then return end

    local snap = LogicHelper.buildCompanySnapshot(state)
    local highFacT = snap.highestFacTier or LogicHelper.getHighestUnlockedTier("factory", LogicHelper.getUnlockWorth(state))
    local maxLvl = GameConfig.MAX_LEVEL or 5

    local isReplacingOld = Settings.AutoBuild and Settings.AutoReplaceOld and (snap.minOwnedTier < highFacT)
    local isFillingSlots = Settings.AutoBuild and (Settings.AutoBuildMode ~= "Custom") and (snap.totalUnits < snap.maxUnits)
    local isSavingHigher = Settings.AutoBuild and (Runtime.SavingForTier[cid] ~= nil)
    local expanding = isFillingSlots or isReplacingOld

    local waveCap = expanding and 1 or math.min(maxLvl, (snap.minWaveLevel or 1) + 1)
    local minTierForUpg = 1
    if Settings.AutoBuild and Settings.AutoReplaceOld then
        minTierForUpg = highFacT
    elseif Settings.AutoBuild and highFacT >= 3 then
        minTierForUpg = highFacT - 1
    end

    local list, anyOverCap = {}, false
    for k, u in pairs(state.units) do
        if type(u) == "table" and not LogicHelper.isUnitBuilding(u) then
            local ut, lvl = tonumber(u.tier) or 1, tonumber(u.level) or 1
            local starved = false
            if u.kind == "factory" and u.product and ut >= highFacT then
                local fAct = snap.facCapActive[u.product] or 0
                local optRatio = LogicHelper.getOptimalStoreRatio(u.product)
                local stFacNeed = (snap.storeCapTotal[u.product] or 0) / math.max(1.0, optRatio)
                local def = math.max((stFacNeed + (snap.contractReqByProd[u.product] or 0)) - fAct, (snap.storeNpcLeakByProd and snap.storeNpcLeakByProd[u.product]) or 0)
                starved = def > math.max(500, fAct * 0.10)
            end
            local tierEligible = (ut >= minTierForUpg)
            local cap = (starved and tierEligible) and maxLvl or waveCap
            if lvl < maxLvl and lvl >= cap then anyOverCap = true end

            if tierEligible and lvl < cap and (not isSavingHigher or starved) then
                local cost = tonumber(u.upgradeCost) or 0
                if cost == 0 then
                    local td = U.getUnitKindDef(u.kind) and U.getUnitKindDef(u.kind).tiers[ut]
                    if td and td.cost then cost = td.cost * (GameConfig.UPGRADE_COST or 0.5) * lvl end
                end
                if cost > 0 and cost <= spendable then
                    table.insert(list, { id = u.id or k, cost = cost, lvl = lvl, tier = ut, prio = starved and 3 or (u.kind == "factory" and 1 or 0) })
                end
            end
        end
    end
    if #list == 0 then return end

    local compLabel = (state.isSub == true) and tostring(state.name or "Sub") or "Main"
    local net = (type(state.pnl) == "table" and tonumber(state.pnl.net)) or 0
    local noFloor = (state.isSub == true) or ((tonumber(Runtime.DirectorCashFloor.main) or 0) <= 0)
    if not expanding and not isSavingHigher and not anyOverCap and Settings.ReservePct <= 0.01 and net >= 0 and noFloor and snap.minOwnedTier >= minTierForUpg then
        U.setBotActivity(string.format("[%s] Wave Upgrade All -> Lvl %d...", compLabel, waveCap))
        local okU, _, cntU, spentU = U.safeInvoke("UpgradeAll", nil)
        if okU == true then
            local sCost = tonumber(spentU)
            if not sCost then sCost = 0; for _, it in ipairs(list) do sCost = sCost + it.cost end end
            U.trackSpend(state, math.min(sCost, spendable), false)
            U.pushLog(string.format("%sWave Upgraded %d unit(s) -> Lvl %d!", (state.isSub == true) and ("[" .. compLabel .. "] ") or "", tonumber(cntU) or #list, waveCap))
            return
        end
    end

    table.sort(list, function(a, b)
        if a.prio ~= b.prio then return a.prio > b.prio end
        if a.lvl ~= b.lvl then return a.lvl < b.lvl end
        if a.tier ~= b.tier then return a.tier > b.tier end
        return a.cost < b.cost
    end)

    U.setBotActivity(string.format("[%s] Upgrade unit (Wave Lvl <= %d)...", compLabel, waveCap))
    local upg = 0
    for i = 1, math.min(30, #list) do
        if Runtime.BotPaused or not Runtime.Alive then break end
        local t = list[i]
        if t.cost <= spendable then
            if U.safeInvoke("UpgradeUnit", t.id) == true then
                spendable = spendable - t.cost
                U.trackSpend(state, t.cost, false)
                upg = upg + 1
            else break end
            task.wait(0.03)
        end
    end
    if upg > 0 then
        U.pushLog(string.format("%sUpgraded %d unit(s) (Lvl <= %d)", (state.isSub == true) and ("[" .. compLabel .. "] ") or "", upg, waveCap))
    end
end

-- EXACT PAYBACK-TICK R&D ENGINE (+ Priority Finance Lv 10 saat Debt-Kiting aktif)
function Auto.buyResearch(state)
    if type(state.research) ~= "table" or Runtime.BotPaused then return end
    if state.isSub ~= true and Runtime.MainNeedsEmpireCash and Settings.AutoMegaproject then return end
    local spendable = U.getSpendableCash(state, true)
    if spendable <= 0 or U.onCooldown("BuyResearch", 4) then return end

    if Settings.AutoDebtKite and Settings.KiteAutoFinance then
        local fin = LogicHelper.getResearchEntry(state, "finance")
        local maxLv = (fin and tonumber(fin.max)) or (GameConfig.RESEARCH_MAX or 10)
        if fin and not fin.maxed and (tonumber(fin.level) or 0) < maxLv and type(fin.cost) == "number" and fin.cost > 0 and fin.cost <= spendable then
            if U.safeInvoke("BuyResearch", fin.id or "finance") == true then
                U.trackSpend(state, fin.cost, true)
                U.setBotActivity(string.format("Finance R&D -> Lv %d (Kiting Snowball!)", (tonumber(fin.level) or 0) + 1))
                U.pushLog(string.format("🏦 R&D Finance -> Lv %d (Limit +3%%, Bunga -6%%)", (tonumber(fin.level) or 0) + 1))
                return
            end
        end
    end

    local snap = (state.isSub ~= true and Runtime.MainSnapshot) or LogicHelper.buildCompanySnapshot(state)
    local pnlRev = (type(state.pnl) == "table" and tonumber(state.pnl.revenue)) or 0
    local cands, fallbackCands = {}, {}

    for k, info in pairs(state.research) do
        if type(info) == "table" and type(info.cost) == "number" and info.cost > 0 and not info.maxed then
            local maxLv = tonumber(info.max) or (GameConfig.RESEARCH_MAX or 10)
            if (tonumber(info.level) or 0) < maxLv and info.cost <= spendable then
                local id = tostring(info.id or k)
                local gain = LogicHelper.estimateResearchGainPerTick(state, id, snap)
                if gain > 1 then
                    local payback = info.cost / gain
                    table.insert(cands, { id = id, name = tostring(info.name or id), cost = info.cost, gain = gain, payback = payback })
                elseif pnlRev <= 0 or string.lower(id) ~= "realestate" then
                    table.insert(fallbackCands, { id = id, name = tostring(info.name or id), cost = info.cost, gain = 0, payback = info.cost })
                end
            end
        end
    end

    local pool = (#cands > 0) and cands or fallbackCands
    if #pool == 0 then return end
    table.sort(pool, function(a, b)
        if math.abs(a.payback - b.payback) > 0.01 then return a.payback < b.payback end
        return a.cost < b.cost
    end)

    local pick = pool[1]
    if U.safeInvoke("BuyResearch", pick.id) == true then
        U.trackSpend(state, pick.cost, true)
        local pbTxt = (pick.gain > 0) and string.format(" (BEP ~%.0f tick)", pick.payback) or ""
        U.setBotActivity("R&D Payback ROI: " .. pick.name .. pbTxt)
        U.pushLog("R&D Upgraded: " .. pick.name .. pbTxt)
    else
        U.setCooldown("BuyResearch", 12)
    end
end

-- Exact PageEmpire Engine ($1T Gate + Auto-Switch 100/100 Legacy -> 7x ∞ Pumping + Weekly Race Reset)
do
    local function getMegaprojectProgress(eg)
        local maxProjLvl = tonumber(EndgameConfig.MEGA_LEVELS) or 3
        local totalLv, maxLv, unmaxed = 0, 0, {}
        if type(eg) == "table" and type(eg.projects) == "table" then
            for _, proj in ipairs(eg.projects) do
                if type(proj) == "table" and type(proj.id) == "string" then
                    local pMax = math.max(1, math.floor(tonumber(proj.max) or maxProjLvl))
                    local lvl = math.clamp(math.floor(tonumber(proj.level) or 0), 0, pMax)
                    totalLv, maxLv = totalLv + lvl, maxLv + pMax
                    local cost = tonumber(proj.cost)
                    if cost and cost > 0 and lvl < pMax and proj.building ~= true then
                        table.insert(unmaxed, { id = proj.id, name = tostring(proj.name or proj.id), level = lvl, cost = cost })
                    end
                end
            end
        end
        return totalLv, maxLv, unmaxed
    end

    function Auto.buildMegaprojects(state)
        if type(state) ~= "table" or Runtime.BotPaused or state.isSub == true then return end
        local eg = state.endgame
        if type(eg) ~= "table" or eg.unlocked ~= true or type(eg.projects) ~= "table" then
            Runtime.MainNeedsEmpireCash, Runtime.MainNextMegaCost = false, 0; return
        end

        local _, _, unmaxed = getMegaprojectProgress(eg)
        if #unmaxed == 0 then Runtime.MainNeedsEmpireCash, Runtime.MainNextMegaCost = false, 0; return end

        if type(eg.building) == "table" then
            Runtime.MainNeedsEmpireCash, Runtime.MainNextMegaCost = false, 0
            local bName = tostring(eg.building.name or eg.building.id or "Megaproject")
            local bLeft = tonumber(eg.building.left) or tonumber(eg.building.ticksLeft) or tonumber(eg.building.remaining) or 0
            U.setBotActivity(string.format("Membangun Megaproject: %s (sisa %d tick)", bName, bLeft))
            return
        end

        table.sort(unmaxed, function(a, b) return (a.cost ~= b.cost) and (a.cost < b.cost) or (a.level < b.level) end)
        local nextProj = unmaxed[1]
        local spendable = U.getSpendableCash(state, true)

        if nextProj.cost > spendable then
            if Settings.StockParkSavings and type(Stock.liquidateForGoal) == "function" then
                if Stock.liquidateForGoal(state, nextProj.cost, "Megaproject " .. nextProj.name) then
                    state = U.getFreshState() or state
                    spendable = U.getSpendableCash(state, true)
                end
            end
        end

        if nextProj.cost > spendable then
            local isEndgameFocus = (not Settings.AutoSellEmpire) or (Settings.AutoSellEmpireMode == "Max24")
            Runtime.MainNeedsEmpireCash = isEndgameFocus and ((Runtime.MainIsMaxed == true) or (spendable >= nextProj.cost * 0.70))
            Runtime.MainNextMegaCost = Runtime.MainNeedsEmpireCash and nextProj.cost or 0
            U.setBotActivity(string.format("Kumpul Kas Megaproject %s (%s / %s)", nextProj.name, U.formatMoney(spendable), U.formatMoney(nextProj.cost)))
            return
        end

        Runtime.MainNeedsEmpireCash, Runtime.MainNextMegaCost = false, 0
        if U.onCooldown("Megaproject", 6) then return end

        local ok, errMsg, newLv, _, buildTicks = U.safeInvoke("BuildMegaproject", nextProj.id)
        if ok == true then
            U.trackSpend(state, nextProj.cost, true)
            local lvShow = tonumber(newLv) or (nextProj.level + 1)
            local durTxt = (tonumber(buildTicks) and tonumber(buildTicks) > 0) and (" · " .. U.formatDurationFromTicks(tonumber(buildTicks))) or ""
            U.setBotActivity(string.format("Megaproject %s Lv %d dibangun (%s)", nextProj.name, lvShow, U.formatMoney(nextProj.cost)))
            U.pushLog(string.format("Megaproject %s Lv %d (%s%s)", nextProj.name, lvShow, U.formatMoney(nextProj.cost), durTxt))
        else
            U.setCooldown("Megaproject", 18)
            if errMsg then U.pushLog("Megaproject wait: " .. tostring(errMsg)) end
        end
    end

    function Auto.checkAndSellEmpire(state)
        if Runtime.BotPaused or (not Settings.AutoSellEmpire and not Settings.AutoRaceReset) or type(state) ~= "table" or state.isSub == true then return false end
        local eg = state.endgame
        local leg = (type(eg) == "table" and type(eg.legacy) == "table") and eg.legacy or nil
        if not leg then return false end

        local curPts = math.floor(tonumber(leg.points) or 0)
        local maxCap = math.min(tonumber(EndgameConfig.LEGACY_MAX) or 100, math.max(1, math.floor(tonumber(Settings.LegacyTargetPts) or 100)))

        -- Auto-Switch ke Mode 7x ∞ Pumping (Interplanetary CEO $1Qa+ & 24/24) saat Legacy tembus 100/100!
        if leg.maxed == true or curPts >= maxCap then
            if Settings.AutoSellEmpire and Settings.AutoSwitchEndgameAtCap then
                local targetPumpCap = Settings.KiteInfinitePump
                    and math.max(10000000000000000, tonumber(Settings.EndgameMegaIPOCap) or 10000000000000000)
                    or 150000000000

                local function applySwitch(key, val)
                    Settings[key] = val
                    if UIControls[key] and type(UIControls[key].set) == "function" then
                        UIControls[key].set(val, false)
                    end
                end

                applySwitch("AutoSellEmpire", false)
                applySwitch("AutoSellEmpireMode", "Max24")
                applySwitch("KiteTargetCash", targetPumpCap)
                applySwitch("AutoMegaproject", true)
                applySwitch("AutoStocks", true)
                applySwitch("SubAutoStocks", true)
                applySwitch("KiteAutoOracleCombo", true)
                applySwitch("KiteAutoUnwind", true)
                if Settings.KiteInfinitePump then
                    applySwitch("AutoIPO", true)
                    applySwitch("IPOFloatPct", 0.50)
                    applySwitch("KiteInflatedIPO", true)
                    applySwitch("SubInfiniteSweep", true)
                    applySwitch("AutoSynergyDeals", true)
                    applySwitch("SubBuyMode", "FoundOnly")
                end

                Runtime.MainNeedsEmpireCash = false
                Runtime.MainNextMegaCost = 0
                Runtime.Cooldowns["DebtKiteBlitz"] = 0
                Runtime.Cooldowns["AutoIPO"] = 0

                local modeTag = Settings.KiteInfinitePump
                    and string.format("7x ∞ PUMPING (Mega-IPO %s -> Interplanetary CEO -> ∞)", U.formatMoney(targetPumpCap))
                    or "Endgame 24/24 ($150B Kite)"
                U.setBotActivity(string.format("🏆 LEGACY %d/%d MENTOK (11x)! Switch -> %s", curPts, maxCap, modeTag))
                U.pushLog(string.format("🏆 TARGET LEGACY %d/%d TERCAPAI (11x Income)! AutoSell OFF -> %s!", curPts, maxCap, modeTag))
                pcall(Kite.refreshStatusUI, state)
                if Runtime.VisualizerOpen and type(Vis.syncButtons) == "function" then pcall(Vis.syncButtons) end
                if type(scheduleConfigSave) == "function" then scheduleConfigSave() end
            end
            return false
        end

        if leg.canSell ~= true then return false end
        local earn = math.floor(tonumber(leg.earn) or 0)
        if earn < 1 then return false end

        local ready, reason = false, tostring(Settings.AutoSellEmpireMode or "Fast1")
        if Settings.AutoRaceReset then
            local _, secToRaceEnd = LogicHelper.getWeeklyRaceInfo(state)
            if secToRaceEnd > 0 and secToRaceEnd <= 300 then
                ready, reason = true, "Weekly Race Pre-Reset"
            end
        end

        if not ready and Settings.AutoSellEmpire then
            local mode = tostring(Settings.AutoSellEmpireMode or "Fast1")
            local remToCap = maxCap - curPts
            if mode == "Fast1" then ready = (earn >= 1)
            elseif mode == "Fast2" then ready = (earn >= math.min(2, remToCap))
            elseif mode == "Fast3" then ready = (earn >= math.min(3, remToCap))
            elseif mode == "Max24" then
                local totalLv, maxLv = getMegaprojectProgress(eg)
                ready = (maxLv > 0 and totalLv >= maxLv and type(eg.building) ~= "table")
            else
                ready = (earn >= 1)
            end
        end

        if not ready or U.onCooldown("AutoSellEmpire", 4) then return false end

        local prevTime = Runtime.LastStateTime
        U.setBotActivity(string.format("🔥 SPAM LEGACY (%d -> %d/%d) [%s]...", curPts, math.min(maxCap, curPts + earn), maxCap, reason))
        local ok, errMsg, ptsEarned, ptsTotal = U.safeInvoke("SellEmpire")
        if ok == true then
            U.resetRunTrackersForPrestige()
            Runtime.Cooldowns["AutoBuild_main"] = 0
            Runtime.Cooldowns["AutoBuySub"] = 0
            Runtime.Cooldowns["DebtKiteBlitz"] = 0
            Runtime.Cooldowns["AutoIPO"] = 0
            local ePts = math.floor(tonumber(ptsEarned) or earn)
            local tPts = math.floor(tonumber(ptsTotal) or (curPts + ePts))
            local multNow = 1 + (tPts * (tonumber(EndgameConfig.LEGACY_INCOME) or 0.1))
            U.pushLog(string.format("🔥 SPAM LEGACY +%d -> %d/%d (Income x%.1f)! Run baru dimulai...", ePts, tPts, maxCap, multNow))
            U.waitForStateUpdate(prevTime, 1.0)
            return true
        end
        U.setCooldown("AutoSellEmpire", 15)
        if errMsg then U.pushLog("SellEmpire wait: " .. tostring(errMsg)) end
        return false
    end
end

-- Exact Boardroom Engine
do
    local function getMainCashActual(state)
        local raw = (type(state.group) == "table" and type(state.group.mainCash) == "number")
            and state.group.mainCash or ((state.isSub ~= true and tonumber(state.cash)) or 0)
        return math.max(0, raw - (Runtime.LocalSpentMain or 0))
    end

    local function detectRegion(low, def)
        if low:find("north america") or low:find("%f[%a]na%f[%A]") then return "NA" end
        if low:find("europe") or low:find("%f[%a]eu%f[%A]") then return "EU" end
        if low:find("asia") or low:find("pacific") or low:find("%f[%a]as%f[%A]") then return "AS" end
        if low:find("south america") or low:find("%f[%a]sa%f[%A]") then return "SA" end
        if low:find("middle east") or low:find("%f[%a]me%f[%A]") then return "ME" end
        return def
    end

    local function detectProduct(low, def)
        for pId, info in pairs(GameConfig.Products or FallbackConfig.Products) do
            if low:find("%f[%a]" .. string.lower(pId) .. "%f[%A]") then return pId end
            if type(info) == "table" and type(info.name) == "string" and low:find(string.lower(info.name), 1, true) then return pId end
        end
        if low:find("clothing") or low:find("fashion") then return "apparel" end
        if low:find("car") or low:find("vehicle") or low:find("auto") then return "auto" end
        if low:find("medicine") or low:find("drug") or low:find("pharma") then return "pharma" end
        if low:find("solar") or low:find("power") or low:find("energy") then return "energy" end
        return def
    end

    local function detectTier(low, kind)
        local n = tonumber(low:match("tier%s*(%d)") or low:match("%f[%a]t(%d)%f[%A]"))
        if n and n >= 1 and n <= 6 then return n end
        local kd = U.getUnitKindDef(kind)
        if kd and type(kd.tiers) == "table" then
            for idx = #kd.tiers, 1, -1 do
                local td = kd.tiers[idx]
                if td and type(td.name) == "string" and low:find(string.lower(td.name), 1, true) then return idx end
            end
        end
        return nil
    end

    local function pickHarmoniousProduct(snap, kind, fallbackProd, worth)
        if kind == "store" then
            for _, pId in ipairs(LogicHelper.BestProductPriority) do
                if LogicHelper.isProductViableForTier(pId, worth or 0) then
                    local optRatio = LogicHelper.getOptimalStoreRatio(pId)
                    local freeFac = math.max(0, (snap.facCapTotal[pId] or 0) - (snap.contractReqByProd[pId] or 0))
                    local sCap = snap.storeCapTotal[pId] or 0
                    if ((freeFac * optRatio) - sCap) > 500 and sCap < (LogicHelper.getWorldProductPoolCap(pId) * 0.92) then return pId end
                end
            end
        elseif kind == "factory" then
            for _, pId in ipairs(LogicHelper.BestProductPriority) do
                local optRatio = LogicHelper.getOptimalStoreRatio(pId)
                local stNeed = (snap.storeCapTotal[pId] or 0) / math.max(1.0, optRatio)
                if ((stNeed + (snap.contractReqByProd[pId] or 0)) - (snap.facCapTotal[pId] or 0)) > 500 then
                    return pId
                end
            end
        end
        return fallbackProd
    end

    local function buyResearchForReq(state, spendable, kw)
        if type(state.research) ~= "table" or spendable <= 0 then return false end
        local exact, cheap = nil, nil
        for k, info in pairs(state.research) do
            local maxLv = (type(info) == "table" and tonumber(info.max)) or (GameConfig.RESEARCH_MAX or 10)
            if type(info) == "table" and type(info.cost) == "number" and info.cost > 0 and not info.maxed
                and (tonumber(info.level) or 0) < maxLv and info.cost <= spendable then
                local id = info.id or k
                local idL, nmL = string.lower(tostring(id)), string.lower(tostring(info.name or ""))
                if kw and (idL:find(kw, 1, true) or nmL:find(kw, 1, true)) and (not exact or info.cost < exact.cost) then
                    exact = { id = id, cost = info.cost }
                end
                if not cheap or info.cost < cheap.cost then cheap = { id = id, cost = info.cost } end
            end
        end
        local pick = exact or cheap
        if pick and U.safeInvoke("BuyResearch", pick.id) == true then
            U.trackSpend(state, pick.cost, true)
            U.pushLog("Director Req -> R&D: " .. tostring(pick.id))
            return true
        end
        return false
    end

    local function upgradeForReq(state, spendable, pKind, pReg, highFirst, allowLowTier)
        if type(state.units) ~= "table" or spendable <= 0 or LogicHelper.isCompanyListed(state) then return false end
        local maxLvl = GameConfig.MAX_LEVEL or 5
        local highFacT = LogicHelper.getHighestUnlockedTier("factory", LogicHelper.getUnlockWorth(state))
        local minPrefT = (highFacT >= 3 and not allowLowTier) and (highFacT - 1) or 1

        local bestPref, bestFallback = nil, nil
        for k, u in pairs(state.units) do
            if type(u) == "table" and not LogicHelper.isUnitBuilding(u) and (tonumber(u.level) or 1) < maxLvl
                and (not pKind or u.kind == pKind) and (not pReg or u.region == pReg) then
                local ut, lvl = tonumber(u.tier) or 1, tonumber(u.level) or 1
                local cost = tonumber(u.upgradeCost) or 0
                if cost == 0 then
                    local td = U.getUnitKindDef(u.kind) and U.getUnitKindDef(u.kind).tiers[ut]
                    if td and td.cost then cost = td.cost * (GameConfig.UPGRADE_COST or 0.5) * lvl end
                end
                if cost > 0 and cost <= spendable then
                    local cand = { id = u.id or k, cost = cost, kind = u.kind, tier = ut, lvl = lvl }
                    if ut >= minPrefT then
                        local better = (not bestPref) or (highFirst and (ut > bestPref.tier or (ut == bestPref.tier and cost < bestPref.cost)) or (lvl < bestPref.lvl or (lvl == bestPref.lvl and cost < bestPref.cost)))
                        if better then bestPref = cand end
                    elseif allowLowTier then
                        if not bestFallback or cost < bestFallback.cost then bestFallback = cand end
                    end
                end
            end
        end
        local pick = bestPref or bestFallback
        if pick and U.safeInvoke("UpgradeUnit", pick.id) == true then
            U.trackSpend(state, pick.cost, false)
            U.pushLog(string.format("Director Req -> Upgraded %s T%d", tostring(pick.kind), pick.tier))
            return true
        end
        return false
    end

    local function buildForReq(state, spendable, kind, reg, prod, forcedT, snap, urgentMood)
        if LogicHelper.isCompanyListed(state) then return false end
        if U.countEntries(state.units) >= (tonumber(state.maxUnits) or (GameConfig.MAX_UNITS or 80)) then return false end
        local kd = U.getUnitKindDef(kind)
        if not kd or type(kd.tiers) ~= "table" then return false end

        local worth = LogicHelper.getUnlockWorth(state)
        local highT = LogicHelper.getHighestUnlockedTier(kind, worth)
        local saving = Settings.AutoBuild and (Runtime.SavingForTier[U.getCid(state)] ~= nil)
        local chosen = nil

        if forcedT then
            local td = kd.tiers[forcedT]
            if td and (tonumber(td.unlock) or 0) <= worth and (tonumber(td.cost) or 0) <= spendable then chosen = forcedT end
        elseif saving and not urgentMood then
            if kind ~= "media" and kind ~= "property" then return false end
            local t1 = kd.tiers[1]
            if t1 and (tonumber(t1.unlock) or 0) <= worth and (tonumber(t1.cost) or 0) <= (spendable * 0.10) then chosen = 1 end
        else
            local cap = spendable * 0.35
            local minT = (kind == "media" or kind == "property" or urgentMood) and 1 or math.max(1, highT - 1)
            local surp = (kind == "store" and prod and snap)
                and ((math.max(0, (snap.facCapTotal[prod] or 0) - (snap.contractReqByProd[prod] or 0)) * LogicHelper.getOptimalStoreRatio(prod)) - (snap.storeCapTotal[prod] or 0)) or nil
            for t = highT, minT, -1 do
                local td = kd.tiers[t]
                if td and (tonumber(td.unlock) or 0) <= worth and (tonumber(td.cost) or 0) <= cap then
                    if not surp or (surp > 500 and (tonumber(td.capacity) or 0) <= surp * 1.35) then chosen = t; break end
                end
            end
            if not chosen and (urgentMood or kind == "media" or kind == "property") then
                local t1 = kd.tiers[1]
                if t1 and (tonumber(t1.unlock) or 0) <= worth and (tonumber(t1.cost) or 0) <= spendable then chosen = 1 end
            end
        end
        if not chosen then return false end
        local cost = tonumber(kd.tiers[chosen].cost) or 0
        if Auto.openUnit(kind, chosen, reg, prod, 1) then
            U.trackSpend(state, cost, false)
            U.pushLog(string.format("Director Req -> Built %s T%d (%s)", tostring(kind), chosen, tostring(reg)))
            return true
        end
        return false
    end

    function Auto.syncDirectorCashFloor(state)
        if not Settings.KeepDirectorMood then
            Runtime.DirectorCashFloor.main, Runtime.DirectorNoDebtHold = 0, false; return
        end
        if type(state) ~= "table" or state.isSub == true then return end

        local floor, noDebt = 0, false
        local dirInfo = LogicHelper.extractDirectors(state)
        if dirInfo.formed and #dirInfo.list > 0 then
            local rawCash = math.max(0, (tonumber(state.cash) or 0) - ((Runtime.LocalSpentCid == U.getCid(state)) and Runtime.LocalSpentCash or 0))
            for _, d in ipairs(dirInfo.list) do
                if d.reqOpen and type(d.req) == "table" then
                    local txt = tostring(d.req.text or "")
                    local low = string.lower(txt)
                    local isHold = (d.req.keep == true or low:find("keep") or low:find("hold") or low:find("reserve") or low:find("have"))
                        and (low:find("cash") or low:find("reserve") or low:find("balance") or low:find("hand"))
                    if isHold and dirInfo.nextIn <= 8 then
                        local reqAmt = LogicHelper.parseMoneyFromText(txt)
                        if reqAmt and reqAmt > 0 and rawCash >= reqAmt * 0.40 then
                            floor = math.max(floor, math.min(reqAmt * 1.02, rawCash * 0.90))
                        end
                    end
                    if LogicHelper.isNoDebtRequestText(low) and (d.req.keep ~= true or dirInfo.nextIn <= 8) then noDebt = true end
                end
            end
        end
        Runtime.DirectorCashFloor.main, Runtime.DirectorNoDebtHold = floor, noDebt
    end

    function Auto.handleRival(state, urgent)
        if type(state) ~= "table" or Runtime.BotPaused or state.isSub == true then return false end
        local riv = (type(state.board) == "table" and type(state.board.rival) == "table") and state.board.rival or nil
        if not riv or (not urgent and U.onCooldown("HandleRival", 10)) then return false end

        local spendableMain = U.getSpendableCash(state, true)
        local buyCost, adCost, strength = tonumber(riv.buyCost) or math.huge, tonumber(riv.adCost) or math.huge, tonumber(riv.strength) or 0

        if buyCost > 0 and buyCost > (spendableMain * 0.60) and Settings.AutoTakeLoan and not Settings.AutoRepayLoan then
            local _, _, availLoan = LogicHelper.getLoanMetrics(state)
            if availLoan >= 1000 and buyCost <= ((spendableMain + availLoan) * 0.65) then
                pcall(Auto.autoTakeLoan, state, false)
                state = U.getFreshState() or state
                spendableMain = U.getSpendableCash(state, true)
            end
        end

        if buyCost > 0 and buyCost <= (spendableMain * 0.60) then
            local ok, _, resMsg = U.safeInvoke("RivalAction", "buy")
            if ok == true then
                U.trackSpend(state, buyCost, true)
                U.setBotActivity("Buyout Rival (+6% Demand): " .. tostring(riv.name or "OK"))
                U.pushLog("Rival Buyout (+6% demand): " .. tostring(resMsg or riv.name or "OK"))
                return true
            end
        elseif strength > 35 and adCost > 0 and adCost <= (spendableMain * (urgent and 0.30 or 0.18)) then
            local ok, _, resMsg = U.safeInvoke("RivalAction", "ads")
            if ok == true then
                U.trackSpend(state, adCost, true)
                U.pushLog("Rival Ad Campaign (-50 str): " .. tostring(resMsg or riv.name or "OK"))
                return true
            end
        end
        return false
    end

    function Auto.maintainDirectorMoods(state)
        Auto.syncDirectorCashFloor(state)
        if not Settings.KeepDirectorMood or Runtime.BotPaused or type(state) ~= "table" or state.isSub == true then return end

        local dirInfo = LogicHelper.extractDirectors(state)
        if not dirInfo.formed or #dirInfo.list == 0 then return end

        local openDirs = {}
        for _, d in ipairs(dirInfo.list) do
            if d.reqOpen and type(d.req) == "table" then
                local low = string.lower(tostring(d.req.text or ""))
                local isHold = (d.req.keep == true or low:find("keep") or low:find("hold") or low:find("reserve") or low:find("have"))
                    and (low:find("cash") or low:find("reserve") or low:find("balance") or low:find("hand"))
                if not isHold then table.insert(openDirs, d) end
            end
        end
        if #openDirs == 0 or U.onCooldown("DirectorReqFulfill", 6) then return end

        table.sort(openDirs, function(a, b) return (a.mood ~= b.mood) and (a.mood < b.mood) or (a.id < b.id) end)
        local spendable, worth = U.getSpendableCash(state, false), LogicHelper.getUnlockWorth(state)
        local snap = LogicHelper.buildCompanySnapshot(state)
        local bestProd = LogicHelper.getBestUnlockedProduct(worth, snap)

        for _, d in ipairs(openDirs) do
            if Runtime.BotPaused or not Runtime.Alive then break end
            local req = d.req
            if req.st == "o" and (tonumber(req.prog) or 0) < 1 then
                local low, acted = string.lower(tostring(req.text or "")), false
                local urgentMood = (d.mood < dirInfo.perkAt) or (dirInfo.nextIn <= 3)

                if LogicHelper.isNoDebtRequestText(low) and LogicHelper.getDebtAmount(state) > 0 then
                    if req.keep ~= true or dirInfo.nextIn <= 8 then
                        Runtime.Cooldowns["RepayLoan_" .. U.getCid(state)] = 0
                        pcall(Auto.repayLoan, state); acted = true
                    end
                elseif low:find("research") or low:find("r&d") or low:find("tech") then
                    local kw = low:find("market") and "market" or (low:find("lean") and "lean" or (low:find("innov") and "innov"
                        or (low:find("autom") and "autom" or (low:find("financ") and "financ" or (low:find("const") and "const" or (low:find("real") and "real" or nil))))))
                    acted = buyResearchForReq(state, U.getSpendableCash(state, true), kw)
                elseif (low:find("rival") or low:find("competitor")) and type(state.board.rival) == "table" then
                    acted = Auto.handleRival(state, true)
                elseif low:find("brand") or low:find("media") or low:find("awareness") or low:find("marketing") then
                    local reg = detectRegion(low, LogicHelper.pickBestMediaRegion(state, snap) or "NA")
                    if low:find("marketing") and buyResearchForReq(state, U.getSpendableCash(state, true), "market") then acted = true
                    elseif low:find("upgrade") and upgradeForReq(state, spendable, "media", reg, false, urgentMood) then acted = true
                    elseif buildForReq(state, spendable, "media", reg, nil, detectTier(low, "media"), snap, urgentMood) then acted = true
                    else acted = upgradeForReq(state, spendable, "media", nil, false, urgentMood) or buyResearchForReq(state, U.getSpendableCash(state, true), "market") end
                elseif low:find("upgrade") then
                    local kind = (low:find("factory") or low:find("plant")) and "factory"
                        or ((low:find("store") or low:find("shop") or low:find("retail")) and "store"
                        or (low:find("media") and "media" or ((low:find("property") or low:find("real estate")) and "property" or nil)))
                    acted = upgradeForReq(state, spendable, kind, detectRegion(low, nil), false, urgentMood)
                        or upgradeForReq(state, spendable, kind, nil, false, urgentMood)
                elseif low:find("open") or low:find("build") or low:find("expand") or low:find("factory")
                    or low:find("store") or low:find("shop") or low:find("property") or low:find("real estate") then
                    local kind = (low:find("store") or low:find("shop") or low:find("retail")) and "store"
                        or ((low:find("property") or low:find("real estate") or low:find("apartment") or low:find("office") or low:find("mall")) and "property"
                        or (low:find("media") and "media" or "factory"))
                    local prod = (kind == "factory" or kind == "store") and detectProduct(low, pickHarmoniousProduct(snap, kind, bestProd, worth)) or nil
                    local defR = (kind == "factory") and LogicHelper.pickBestFactoryRegion(state, snap, prod, 6)
                        or ((kind == "store") and LogicHelper.pickBestStoreRegion(snap, prod, state)
                        or ((kind == "property") and (LogicHelper.pickBestPropertyRegion(state)) or "NA"))
                    acted = buildForReq(state, spendable, kind, detectRegion(low, defR), prod, detectTier(low, kind), snap, urgentMood)
                elseif low:find("contract") and Auto.hasFactory(state) then
                    local okC, didSign = pcall(Auto.acceptContracts, state, true)
                    acted = okC and didSign == true
                elseif d.id == "s" or low:find("profit") or low:find("valuation") or low:find("share") or low:find("dividend") or low:find("revenue") or low:find("margin") or low:find("worth") then
                    if low:find("price") or low:find("margin") or low:find("revenue") then
                        Runtime.Cooldowns["SetPrice_" .. U.getCid(state)] = 0
                        pcall(Auto.optimizeStorePrices, state)
                    end
                    acted = upgradeForReq(state, spendable, nil, nil, true, false)
                        or buyResearchForReq(state, U.getSpendableCash(state, true), "innov")
                        or buyResearchForReq(state, U.getSpendableCash(state, true), "lean")
                end
                if acted then return end
            end
        end
    end

    local function scoreOption(optText, idx, card, sMood, tMood, perkAt, availCash)
        local bodyText = tostring(card.title or "") .. " " .. tostring(card.body or "")
        local cardKind = string.lower(tostring(card.k or ""))
        local low = string.lower(tostring(optText or ""):gsub("<[^>]+>", ""))
        local approve = (idx == 1) or low:find("approve") or low:find("fund") or low:find("agree") or low:find("accept")
            or low:find("invest") or low:find("support") or low:find("launch") or low:find("yes") or low:find("bonus")
            or low:find("boost") or low:find("expand") or low:find("upgrade") or low:find("dividend") or low:find("sign")
        local reject = low:find("decline") or low:find("reject") or low:find("refuse") or low:find("deny")
            or low:find("ignore") or low:find("pass") or low:find("cut") or low:find("skip") or low:find("cancel") or low == "no" or low:match("^no[%s%.,!]") ~= nil
        local harmful = low:find("penalty") or low:find("fine") or low:find("lawsuit") or low:find("scandal") or low:find("fire") or low:find("layoff")

        local cost = 0
        if idx == 1 and tonumber(card.cost) and tonumber(card.cost) > 0 then
            cost = tonumber(card.cost)
        else
            local money = LogicHelper.parseMoneyFromText(tostring(optText or ""))
            local isGain = low:find("%+%s*%$") or low:find("earn") or low:find("gain") or low:find("collect") or low:find("bonus") or low:find("receive") or low:find("profit")
            cost = (money and not isGain and (low:find("%-%s*%$") or low:find("pay") or low:find("spend") or low:find("cost") or low:find("fund") or low:find("invest") or low:find("buy") or low:find("sign") or idx == 1)) and money or 0
            if cost == 0 and idx == 1 and approve and not reject and not isGain and cardKind ~= "grant" then
                cost = LogicHelper.parseSpendCostFromBody(bodyText) or 0
            end
        end

        local score = 0
        if idx == 1 and cardKind == "grant" then score = score + 30 end
        if idx == 1 and cardKind == "supplier" and cost > 0 and cost <= (availCash * 0.45) then score = score + 18 end

        local mStr = low:match("([%+%-]%s*%d+)%s*%%?%s*mood") or low:match("mood[^%+%-]*([%+%-]%s*%d+)")
        if mStr then
            local mv = tonumber(mStr:gsub("%s+", "")) or 0
            score = score + mv * ((sMood < perkAt) and 3.0 or ((sMood < tMood) and 2.0 or 1.0))
        end
        if harmful then score = score - 25 end

        if Settings.KeepDirectorMood then
            if approve and not reject then score = score + ((sMood < perkAt) and 38 or ((sMood < tMood) and 24 or 12))
            elseif reject then score = score - ((sMood < perkAt) and 28 or ((sMood < tMood) and 14 or 4)) end
        elseif idx == 1 then score = score + 5 end

        if cost > 0 and availCash > 0 then
            local r = cost / availCash
            if r > 0.70 and sMood >= perkAt then score = score - 20 elseif r > 0.40 then score = score - 6 end
        end
        return { idx = idx, cost = cost, affordable = (cost <= availCash), score = score, reject = (reject == true) }
    end

    function Auto.handleBoardroom(state)
        if type(state) ~= "table" or Runtime.BotPaused or state.isSub == true or type(state.board) ~= "table" then return end
        Auto.syncDirectorCashFloor(state)
        if type(state.board.rival) == "table" then pcall(Auto.handleRival, state, false) end

        local cards = state.board.cards
        if type(cards) ~= "table" or #cards == 0 then return end
        local cid = U.getCid(state)
        if U.onCooldown("Boardroom_" .. cid, 4) then return end

        local dirInfo = LogicHelper.extractDirectors(state)
        local dirFloor = Settings.KeepDirectorMood and (tonumber(Runtime.DirectorCashFloor.main) or 0) or 0
        local availCash = math.max(0, getMainCashActual(state) - dirFloor)
        local tMood = math.clamp(tonumber(Settings.DirectorMoodTarget) or 80, 50, 95)

        for _, card in ipairs(cards) do
            if type(card) == "table" and card.id ~= nil then
                local sender = card.dir and dirInfo.byId[tostring(card.dir)] or nil
                local sMood = sender and sender.mood or dirInfo.lowestMood
                local left = math.max(0, math.floor(tonumber(card.left) or 10))
                local opts = type(card.opts) == "table" and card.opts or { "Yes", "No" }

                local o1 = scoreOption(opts[1], 1, card, sMood, tMood, dirInfo.perkAt, availCash)
                local o2 = scoreOption(opts[2], 2, card, sMood, tMood, dirInfo.perkAt, availCash)
                local picked = nil
                if o1.affordable and o2.affordable then picked = (o1.score >= o2.score) and o1 or o2
                elseif o1.affordable then picked = o1
                elseif o2.affordable then
                    if not (Settings.KeepDirectorMood and o1.score > o2.score and (left > 2 or (o2.reject and sMood < tMood))) then picked = o2 end
                end

                if picked then
                    local ok, errMsg, resMsg = U.safeInvoke("BoardChoose", card.id, picked.idx)
                    if ok == true then
                        if picked.cost > 0 then U.trackSpend(state, picked.cost, true) end
                        U.pushLog(string.format("Inbox %s -> Opt %d (%s)", sender and sender.initials or "CEO", picked.idx, tostring(resMsg or opts[picked.idx] or "OK")))
                    else
                        U.setCooldown("Boardroom_" .. cid, 12)
                        if errMsg then U.pushLog("Inbox wait: " .. tostring(errMsg)) end
                    end
                    return
                end
            end
        end
    end
end

-- Exact PageBank Loan Engine (+ Helper eksposur invokeLoan/invokeRepay untuk Debt-Kiting Blitz)
do
    local function isLimitErr(msg)
        if type(msg) ~= "string" then return false end
        local l = string.lower(msg)
        return l:find("limit") or l:find("max") or l:find("credit") or l:find("enough") or l:find("worth") or l:find("minimum") or l:find("smallest") or l:find("cooldown")
    end

    function Auto.invokeLoanRaw(amt)
        amt = math.floor(tonumber(amt) or 0)
        if amt < 1000 then return false, "Amount < $1000" end
        local ok, msg = false, nil
        if Runtime.TakeLoanSig == 0 or Runtime.TakeLoanSig == 1 then
            ok, msg = U.safeInvoke("TakeLoan", amt)
            if ok == true then Runtime.TakeLoanSig = 1 return true, msg end
            if isLimitErr(msg) then return false, msg end
        end
        if Runtime.TakeLoanSig == 0 or Runtime.TakeLoanSig == 2 then
            ok, msg = U.safeInvoke("TakeLoan", { amount = amt })
            if ok == true then Runtime.TakeLoanSig = 2 return true, msg end
        end
        return false, msg
    end

    function Auto.invokeRepayRaw(amt)
        local ok, msg = false, nil
        if Runtime.RepaySig == 0 or Runtime.RepaySig == 1 then
            ok, msg = U.safeInvoke("RepayLoan", amt)
            if ok == true then Runtime.RepaySig = 1 return true, msg end
        end
        if Runtime.RepaySig == 0 or Runtime.RepaySig == 2 then
            ok, msg = U.safeInvoke("RepayLoan")
            if ok == true then Runtime.RepaySig = 2 return true, msg end
        end
        return false, msg
    end

    function Auto.repayLoan(state)
        if Runtime.BotPaused then return end
        local debt = LogicHelper.getDebtAmount(state)
        if debt <= 0 then return end
        local cid = U.getCid(state)
        local payAmt = math.min(math.ceil(debt), math.floor(U.getSpendableCash(state, false)))
        if payAmt < 1 or U.onCooldown("RepayLoan_" .. cid, 8) then return end
        if Auto.invokeRepayRaw(payAmt) then
            U.trackSpend(state, payAmt, false)
            U.pushLog(((state.isSub == true) and ("[" .. tostring(state.name or "Sub") .. "] ") or "") .. "Repaid Loan: " .. U.formatMoney(payAmt))
        else
            U.setCooldown("RepayLoan_" .. cid, 20)
        end
    end

    function Auto.autoTakeLoan(state, isSecondPass)
        if type(state) ~= "table" or Runtime.BotPaused or Settings.AutoRepayLoan == true then return end
        if state.isSub ~= true and Settings.KeepDirectorMood and Runtime.DirectorNoDebtHold == true then return end
        local cid = U.getCid(state)
        local cdKey = isSecondPass and ("TakeLoanPost_" .. cid) or ("TakeLoan_" .. cid)
        if U.onCooldown(cdKey, 2.5) then return end

        local debt, limit, avail, _, isEst = LogicHelper.getLoanMetrics(state)
        if limit < 2000 or avail < 1000 then return end

        local targetPct = math.clamp(tonumber(Settings.LoanTargetPct) or 1.0, 0.25, 1.0)
        local rawNeed = math.floor(math.min(avail, math.floor(limit * targetPct * (isEst and 0.99 or 1.0)) - debt))
        if rawNeed < 1000 then return end

        local isOverdraft = (tonumber(state.cash) or 0) < 0
        local snap = LogicHelper.buildCompanySnapshot(state)
        if snap.isFullyMaxed and not isOverdraft then return end

        if Settings.SmartGradualRepay == true and not isOverdraft and Runtime.LastGradualRepayTick[cid] then
            local hw = Runtime.DebtHighWaterLimit[cid] or 0
            if not ((hw <= 0) or (limit >= hw * 1.03) or (debt <= 0)) then return end
        end

        if rawNeed < (isOverdraft and 1000 or math.max(1500, math.floor(limit * 0.03))) then return end

        local compLabel = (state.isSub == true) and tostring(state.name or "Sub") or "Main"
        local prevTime = Runtime.LastStateTime
        local ok, msg = Auto.invokeLoanRaw(rawNeed)
        if ok then
            Runtime.DebtHighWaterLimit[cid] = math.max(Runtime.DebtHighWaterLimit[cid] or 0, limit)
            Runtime.LastGradualRepayTick[cid] = tonumber(state.tick) or 0
            local reason = isOverdraft and "anti-overdraft" or (isSecondPass and "post-build +3%" or string.format("leverage %.0f%%", targetPct * 100))
            U.setBotActivity(string.format("[%s] Tarik Kredit +%s (%s)", compLabel, U.formatMoney(rawNeed), reason))
            U.pushLog(string.format("%sTakeLoan +%s (%s)", (state.isSub == true) and ("[" .. compLabel .. "] ") or "", U.formatMoney(rawNeed), reason))
            U.waitForStateUpdate(prevTime, 0.55, cid)
        else
            U.setCooldown(cdKey, 15)
            if msg and not isLimitErr(msg) then U.pushLog("TakeLoan err: " .. tostring(msg)) end
        end
    end

    function Auto.smartGradualRepay(state)
        if type(state) ~= "table" or Runtime.BotPaused or Settings.AutoRepayLoan == true then return end
        local debt, limit, _, effRate = LogicHelper.getLoanMetrics(state)
        if debt <= 0 then return end
        local cid = U.getCid(state)
        if U.onCooldown("GradualRepay_" .. cid, 8) then return end

        local snap = LogicHelper.buildCompanySnapshot(state)
        local noDebtUrgent = (state.isSub ~= true and Settings.KeepDirectorMood and Runtime.DirectorNoDebtHold == true)
        local profit = (type(state.pnl) == "table" and tonumber(state.pnl.net)) or 0
        local highInterest = (profit > 0) and ((debt * effRate) > (profit * 0.25))

        if not snap.isFullyMaxed and not noDebtUrgent and not highInterest then return end

        local curTick = tonumber(state.tick) or 0
        local lastTick = Runtime.LastGradualRepayTick[cid]
        local interval = math.max(2, math.floor(tonumber(Settings.GradualRepayEveryTicks) or 8))
        if lastTick and curTick < lastTick then lastTick, Runtime.LastGradualRepayTick[cid] = nil, nil end

        if not noDebtUrgent and lastTick and (curTick - lastTick) < interval then return end

        local spendable = U.getSpendableCash(state, false)
        if spendable < 500 then return end
        local repayPct = math.clamp(tonumber(Settings.GradualRepayPct) or 0.20, 0.05, 0.60)
        local payAmt = noDebtUrgent and math.min(math.ceil(debt), math.floor(spendable))
            or math.min(math.ceil(debt), math.floor(spendable * (snap.isFullyMaxed and math.max(0.40, repayPct) or repayPct)))
        if payAmt < 1 then return end

        if Auto.invokeRepayRaw(payAmt) then
            U.trackSpend(state, payAmt, false)
            Runtime.LastGradualRepayTick[cid] = curTick
            Runtime.DebtHighWaterLimit[cid] = math.max(Runtime.DebtHighWaterLimit[cid] or 0, limit)
            local tag = noDebtUrgent and "director-req" or (snap.isFullyMaxed and "deleverage" or "interest-guard")
            U.pushLog(string.format("%sCicil Utang -%s (%s)", (state.isSub == true) and ("[" .. tostring(state.name or "Sub") .. "] ") or "", U.formatMoney(payAmt), tag))
        else
            U.setCooldown("GradualRepay_" .. cid, 25)
        end
    end
end

-- ==========================================
-- V5.4 AUDITED DEBT-KITING BLITZ (VALUATION GATE + NO-DEBT BYPASS + FLOAT-SAFE UNWIND + 7x ∞ PUMP)
-- ==========================================
do
    local function switchAndWaitKite(tid)
        if not tid or tid == "" then return nil end
        local cur = Runtime.LatestState
        if type(cur) == "table" and tostring(cur.companyId) == tid then return cur end
        local prevTime = Runtime.LastStateTime
        if U.safeInvoke("SwitchCompany", tid) ~= true then return nil end
        local st = U.waitForStateUpdate(prevTime, 0.65, tid)
        if type(st) == "table" and tostring(st.companyId) == tid then return st end
        local f = U.safeInvoke("GetState")
        if type(f) == "table" and tostring(f.companyId) == tid then
            Runtime.LatestState, Runtime.LastStateTime, Runtime.LocalSpentCash, Runtime.LocalSpentCid = f, os.clock(), 0, tid
            if f.isSub ~= true then Runtime.LocalSpentMain = 0 end
            return f
        end
        return nil
    end

    local function pushFinanceDuringKite(st)
        if not Settings.KiteAutoFinance or type(st) ~= "table" or st.isSub == true then return st end
        local cur = st
        for _ = 1, 10 do
            if Runtime.BotPaused or not Runtime.Alive then break end
            local fin = LogicHelper.getResearchEntry(cur, "finance")
            local maxLv = (fin and tonumber(fin.max)) or (GameConfig.RESEARCH_MAX or 10)
            local lv = (fin and tonumber(fin.level)) or 0
            local cost = (fin and tonumber(fin.cost)) or 0
            local cashNow = tonumber(cur.cash) or 0
            if not fin or fin.maxed or lv >= maxLv or cost <= 0 or cost > (cashNow * 0.45) then break end
            local prevTime = Runtime.LastStateTime
            if U.safeInvoke("BuyResearch", fin.id or "finance") == true then
                U.pushLog(string.format("🏦 Kiting Snowball: Finance -> Lv %d (%s)", lv + 1, U.formatMoney(cost)))
                cur = U.waitForStateUpdate(prevTime, 0.50, U.getCid(cur)) or cur
            else
                break
            end
        end
        return cur
    end

    function Kite.refreshStatusUI(state)
        state = state or Runtime.LatestState
        if type(state) ~= "table" or state.hasCompany ~= true then return end
        local m = LogicHelper.getDebtKiteMetrics(state)
        local capStr = U.formatMoney(m.targetCash)
        local readyTxt = m.canExplode
            and string.format("SIAP (%d Prsh · Fin Lv%d · %.0f%% > %.0f%%)", m.compCount, m.finLvl, m.creditRatio * 100, m.minRatio * 100)
            or string.format("BUTUH >=3 Prsh & Fin Lv1+ (skrg %d Prsh, Fin Lv%d)", m.compCount, m.finLvl)
        local pumpTag = Settings.KiteInfinitePump and (Settings.SubInfiniteSweep and " · 7x∞" or " · ∞") or ""
        local summary = string.format(
            "Debt-Kiting [%s%s]: %s · Target %s · Utang Grup %s",
            Settings.AutoDebtKite and "ON" or "OFF", pumpTag, readyTxt, capStr, U.formatMoney(m.totalDebt)
        )
        Runtime.KiteLastSummary = summary
        if UI.KiteStatusLabel and UI.KiteStatusLabel.Parent then
            UI.KiteStatusLabel.Text = summary
            UI.KiteStatusLabel.TextColor3 = Runtime.KiteActive and Color3.fromRGB(251, 191, 36)
                or (m.canExplode and Color3.fromRGB(22, 185, 122) or Color3.fromRGB(214, 224, 238))
        end
    end

    function Kite.isHoldingForMegaIPO(state)
        if not Settings.AutoDebtKite or not Settings.AutoIPO or not Settings.KiteInflatedIPO then return false end
        if tostring(Settings.IPOTimingMode or "") == "ProxyLowVal" then return false end
        if type(state) ~= "table" or state.isSub == true or state.ipo then return false end
        local m = LogicHelper.getDebtKiteMetrics(state)
        if not m.canExplode then return false end
        local targetCash = math.max(50000000, tonumber(Settings.KiteTargetCash) or 25000000000)
        local cashNow = tonumber(state.cash) or 0
        local worthNow = tonumber(state.netWorth) or 0
        local valNow = tonumber(state.valuation) or 0
        return (cashNow < (targetCash * 0.85)) or (worthNow < (targetCash * 0.72)) or (valNow < (targetCash * 0.72))
    end

    -- Instant Full Unwind pasca Mega-IPO: paksa fresh GetState + proportional float-safe buffer ($10Qa-$1Qi aman!)
    function Kite.unwindAllAfterIPO(state)
        if Runtime.BotPaused or not Runtime.Alive or type(state) ~= "table" or state.isSub == true then return false end
        if (os.clock() - (Runtime.LastStateTime or 0)) > 0.35 then
            local f0 = U.safeInvoke("GetState")
            if type(f0) == "table" and f0.isSub ~= true then
                state = f0
                Runtime.LatestState, Runtime.LastStateTime, Runtime.LocalSpentCash, Runtime.LocalSpentMain, Runtime.LocalSpentCid = f0, os.clock(), 0, 0, U.getCid(f0)
            end
        end

        local m = LogicHelper.getDebtKiteMetrics(state)
        if m.totalDebt <= 0 then return true end

        local mainId = m.mainId or U.getCid(state)
        local targets = {}
        for _, c in ipairs(m.companies) do
            if c.debt > 0 then table.insert(targets, c) end
        end
        table.sort(targets, function(a, b) return a.debt > b.debt end)

        Runtime.KiteActive = true
        Runtime.KitePhase = "FULL-UNWIND"
        Runtime.IsCyclingSubs = true
        local clearedTotal, clearedCount = 0, 0

        pcall(function()
            local mainSt = switchAndWaitKite(mainId)
            if mainSt and not Runtime.BotPaused then
                local mDebt = LogicHelper.getDebtAmount(mainSt)
                local mCash = tonumber(mainSt.cash) or 0
                local mainBuf = math.max(50000, math.floor(mCash * 0.0005))
                local payMain = math.min(math.ceil(mDebt), math.floor(math.max(0, mCash - mainBuf)))
                if payMain >= 1 then
                    local prevT = Runtime.LastStateTime
                    if Auto.invokeRepayRaw(payMain) then
                        clearedTotal = clearedTotal + payMain
                        clearedCount = clearedCount + 1
                        mainSt = U.waitForStateUpdate(prevT, 0.45, mainId) or U.getFreshState() or mainSt
                    end
                end
            end

            for _, c in ipairs(targets) do
                if not Runtime.Alive or Runtime.BotPaused then break end
                if c.id ~= mainId then
                    mainSt = switchAndWaitKite(mainId)
                    if not mainSt then break end
                    local mCashNow = tonumber(mainSt.cash) or 0
                    local mainBuf = math.max(50000, math.floor(mCashNow * 0.0005))
                    local availMain = math.max(0, mCashNow - mainBuf)
                    local interestBuf = math.ceil(c.debt * 0.002) + 2000
                    local needSend = math.ceil(math.max(0, c.debt - c.cash + interestBuf))
                    local sendAmt = math.floor(math.min(needSend, availMain))

                    if sendAmt >= 1000 then
                        U.setBotActivity(string.format("🧹 Full Unwind: Transfer %s -> %s...", U.formatMoney(sendAmt), c.name))
                        U.safeInvoke("TransferCash", mainId, c.id, sendAmt)
                        task.wait(0.06)
                    end

                    local subSt = switchAndWaitKite(c.id)
                    if subSt and not Runtime.BotPaused then
                        local sDebt = LogicHelper.getDebtAmount(subSt)
                        local sCash = tonumber(subSt.cash) or 0
                        local subBuf = math.max(500, math.floor(sCash * 0.0005))
                        local paySub = math.min(math.ceil(sDebt), math.floor(math.max(0, sCash - subBuf)))
                        if paySub >= 1 and Auto.invokeRepayRaw(paySub) then
                            clearedTotal = clearedTotal + paySub
                            clearedCount = clearedCount + 1
                            task.wait(0.06)
                        end
                    end
                end
            end

            if Runtime.Alive then
                switchAndWaitKite(mainId)
                local ver = U.safeInvoke("GetState")
                if type(ver) == "table" then
                    Runtime.LatestState, Runtime.LastStateTime, Runtime.LocalSpentCash, Runtime.LocalSpentCid = ver, os.clock(), 0, U.getCid(ver)
                    if ver.isSub ~= true then Runtime.LocalSpentMain = 0 end
                end
            end
        end)

        Runtime.IsCyclingSubs = false
        Runtime.KiteActive = false
        Runtime.KitePhase = Runtime.BotPaused and "STOPPED" or "IDLE"

        if Runtime.Alive and type(Runtime.LatestState) == "table" and type(Runtime.OnStateRefreshed) == "function" then
            pcall(Runtime.OnStateRefreshed, Runtime.LatestState)
        end
        if clearedCount > 0 then
            U.pushLog(string.format("🧹 INSTANT FULL UNWIND: %d prsh lunas (-%s utang)! Sisa kas murni di Main!", clearedCount, U.formatMoney(clearedTotal)))
        end
        return clearedCount > 0
    end

    -- Upgrade #5: Smart Auto-Unwind (float-safe buffer, lunasi perusahaan berutang terbesar dulu)
    function Kite.runAutoUnwind(state, isManual)
        if Runtime.BotPaused or not Runtime.Alive or type(state) ~= "table" or state.isSub == true then return false end
        if not isManual and not Settings.KiteAutoUnwind then return false end
        if not isManual and U.onCooldown("KiteAutoUnwind", 10) then return false end

        local m = LogicHelper.getDebtKiteMetrics(state)
        if m.totalDebt <= 0 or not m.highestDebtComp then return false end

        local mainId = m.mainId or U.getCid(state)
        local mainCash = U.getSpendableCash(state, true)
        local mainSnap = LogicHelper.buildCompanySnapshot(state)
        local profit = (type(state.pnl) == "table" and tonumber(state.pnl.net)) or 0

        local minCashFloor = isManual and 25000 or (mainSnap.isFullyMaxed and 50000 or math.max(5000000, profit * 2))
        if mainCash <= minCashFloor then return false end

        local repayBudget = isManual and math.floor(mainCash * 0.95) or math.floor((mainCash - minCashFloor) * 0.65)
        if repayBudget < 5000 then return false end

        local tgt = m.highestDebtComp
        local payAmt = math.min(math.ceil(tgt.debt), math.floor(repayBudget))
        if payAmt < 1000 then return false end

        Runtime.KiteActive = true
        Runtime.KitePhase = "UNWIND"
        local unwound = false

        if tgt.id == mainId then
            U.setBotActivity(string.format("Auto-Unwind Main: Lunasi -%s...", U.formatMoney(payAmt)))
            if Auto.invokeRepayRaw(payAmt) then
                U.trackSpend(state, payAmt, true)
                U.pushLog(string.format("🧹 AUTO-UNWIND [Main]: Lunasi Utang -%s", U.formatMoney(payAmt)))
                unwound = true
            end
        else
            Runtime.IsCyclingSubs = true
            pcall(function()
                U.setBotActivity(string.format("Auto-Unwind: Transfer %s -> %s...", U.formatMoney(payAmt), tgt.name))
                local okT, _, moved = U.safeInvoke("TransferCash", mainId, tgt.id, payAmt)
                if okT == true then
                    local sendVal = math.floor(tonumber(moved) or payAmt)
                    U.trackSpend(state, sendVal, true)
                    local subSt = switchAndWaitKite(tgt.id)
                    if subSt and not Runtime.BotPaused then
                        local sCash = tonumber(subSt.cash) or 0
                        local subBuf = math.max(500, math.floor(sCash * 0.0005))
                        local actualPay = math.min(math.ceil(LogicHelper.getDebtAmount(subSt)), math.floor(math.max(0, sCash - subBuf)))
                        if actualPay >= 1 and Auto.invokeRepayRaw(actualPay) then
                            U.pushLog(string.format("🧹 AUTO-UNWIND [%s]: Lunasi Utang -%s", tgt.name, U.formatMoney(actualPay)))
                            unwound = true
                        end
                    end
                    switchAndWaitKite(mainId)
                end
            end)
            Runtime.IsCyclingSubs = false
        end

        Runtime.KiteActive = false
        Runtime.KitePhase = Runtime.BotPaused and "STOPPED" or "IDLE"
        if Runtime.Alive and type(Runtime.LatestState) == "table" and type(Runtime.OnStateRefreshed) == "function" then
            pcall(Runtime.OnStateRefreshed, Runtime.LatestState)
        end
        return unwound
    end

    -- V5.4 Intra-Tick Blitz (No-Debt Bypass saat Mega-IPO, Valuation Gate 72%, Near-Legacy Guard, 7x ∞ Ready)
    function Kite.runBlitz(state, isManual)
        if Runtime.BotPaused or not Runtime.Alive or type(state) ~= "table" or state.isSub == true then return false end
        if not isManual and not Settings.AutoDebtKite then return false end
        if Settings.AutoRepayLoan then
            if isManual then U.pushLog("Debt-Kiting butuh Full Repay OFF!") end
            return false
        end

        local targetCash = math.max(50000000, tonumber(Settings.KiteTargetCash) or 25000000000)
        local mainCashNow = tonumber(state.cash) or 0
        local mainWorthNow = tonumber(state.netWorth) or 0
        local mainValNow = tonumber(state.valuation) or 0
        local needMegaIPO = (Settings.AutoIPO and Settings.KiteInflatedIPO and not state.ipo and tostring(Settings.IPOTimingMode or "") ~= "ProxyLowVal")

        -- Bypass misi Director "No Debt" saat mengejar Mega-IPO agar spam 0->100 Legacy tidak terhenti 4 menit!
        if not isManual and not needMegaIPO and Runtime.DirectorNoDebtHold and Settings.KeepDirectorMood then
            return false
        end

        -- Post-IPO di mode ∞ Pump: lunasi semua utang jadi $0, lalu stop kiting begitu kas murni siap untuk 7x Oracle Sweep
        if not isManual and not needMegaIPO and Settings.KiteInfinitePump and state.ipo then
            local mCheck = LogicHelper.getDebtKiteMetrics(state)
            if mCheck.totalDebt > 0 and mainCashNow >= (mCheck.totalDebt * 1.02) then
                return Kite.unwindAllAfterIPO(state)
            end
            if LogicHelper.isGroupInfSweepReady(state) or mainCashNow >= 750000000000 then
                return false
            end
            targetCash = math.min(targetCash, 600000000000)
        end

        -- Jika kas & worth Main sudah lolos gate 85% / 72%: cek valuation >= 72% (tunggu 1 tick jika belum refresh, jangan over-borrow!)
        if needMegaIPO and mainCashNow >= (targetCash * 0.85) and mainWorthNow >= (targetCash * 0.72) then
            if mainValNow >= (targetCash * 0.72) then
                if Auto.goPublic(state, true) then
                    local freshAfter = U.getFreshState() or state
                    if Settings.KiteAutoUnwind and not Runtime.BotPaused then
                        pcall(Kite.unwindAllAfterIPO, freshAfter)
                        freshAfter = U.getFreshState() or freshAfter
                    end
                    if Settings.AutoSellEmpire and not Runtime.BotPaused then
                        pcall(Auto.checkAndSellEmpire, freshAfter)
                    end
                    return true
                end
            else
                U.setBotActivity(string.format("⏳ Mega-IPO Siap: Tunggu Valuasi %s -> >= %s (Tick baru)", U.formatMoney(mainValNow), U.formatMoney(targetCash * 0.72)))
            end
            return false
        end

        local secLeft, validTick = U.getSecondsToNextTick(state)
        local minSecNeeded = isManual and 6.0 or 10.0
        if validTick and secLeft < minSecNeeded then
            if isManual then U.pushLog(string.format("Tunggu tick baru (sisa %ds < 6s) biar 0 bunga!", math.ceil(secLeft))) end
            return false
        end

        local m = LogicHelper.getDebtKiteMetrics(state)
        Kite.refreshStatusUI(state)

        -- Anti-Deadlock: Cairkan saham NPC parkir di Main sebelum mulai Blitz Mega-IPO!
        if needMegaIPO and m.compCount >= 3 and mainCashNow < (targetCash * 0.50) and type(Stock.liquidateAllNpc) == "function" then
            if Stock.liquidateAllNpc(state, "Modal Mega-IPO Kiting") then
                state = U.getFreshState() or state
                mainCashNow = tonumber(state.cash) or mainCashNow
                mainWorthNow = tonumber(state.netWorth) or mainWorthNow
                mainValNow = tonumber(state.valuation) or mainValNow
                m = LogicHelper.getDebtKiteMetrics(state)
            end
        end

        if m.finLvl < 1 and Settings.KiteAutoFinance then
            state = pushFinanceDuringKite(state)
            m = LogicHelper.getDebtKiteMetrics(state)
        end

        if not m.canExplode then
            if isManual then
                U.pushLog(string.format("Debt-Kiting belum siap: butuh >=3 Prsh & Finance Lv1+ (skrg %d Prsh, Fin Lv%d)", m.compCount, m.finLvl))
            end
            return false
        end

        if not isManual then
            if not needMegaIPO and (mainCashNow >= (targetCash * 0.90) or (Runtime.MainIsMaxed and m.totalDebt > 0)) then
                return false
            end
            if not needMegaIPO and m.totalDebt >= (targetCash * 1.45) then
                return false
            end
            if U.onCooldown("DebtKiteBlitz", needMegaIPO and 8 or 22) then return false end
        end

        local mainId = m.mainId or U.getCid(state)
        local mainDebtCur = LogicHelper.getDebtAmount(state)
        local ring, ringById = {}, {}
        for _, c in ipairs(m.companies) do
            table.insert(ring, c)
            ringById[c.id] = true
        end
        if #ring < 3 then return false end

        table.sort(ring, function(a, b) return a.cash > b.cash end)
        local cushionPct = math.clamp(tonumber(Settings.KiteShellCushionPct) or 0.015, 0.005, 0.05)

        Runtime.KiteActive = true
        Runtime.KitePhase = needMegaIPO and "MEGA-IPO" or "BLITZ"
        Runtime.IsCyclingSubs = true
        U.refreshBotActivity(state)

        local totalBorrowed, hopsDone, finalHolderId = 0, 0, ring[1].id
        local peakCash = ring[1].cash
        local hardNumCap = 1e290

        pcall(function()
            local maxHops = math.min(80, #ring * 18)
            for step = 1, maxHops do
                if not Runtime.Alive or Runtime.BotPaused then break end
                local sLeft, vTick = U.getSecondsToNextTick(Runtime.LatestState)
                if vTick and sLeft <= 5.5 then
                    U.pushLog(string.format("⚡ Kiting stop aman di T-%ds (Anti-Overdraft)", math.ceil(sLeft)))
                    break
                end

                local curIdx = ((step - 1) % #ring) + 1
                local nxtIdx = (step % #ring) + 1
                local curComp = ring[curIdx]
                local nxtComp = ring[nxtIdx]

                U.setBotActivity(string.format("⚡ Kiting Hop %d: %s -> %s (%s / %s)", step, curComp.name, nxtComp.name, U.formatMoney(peakCash), U.formatMoney(targetCash)))
                local st = switchAndWaitKite(curComp.id)
                if not st or Runtime.BotPaused then break end

                if curComp.id == mainId then
                    if Settings.KiteAutoFinance then
                        st = pushFinanceDuringKite(st)
                    end
                    if Settings.AutoBuySubs and type(st.group) == "table" and (tonumber(st.group.used) or 0) < (tonumber(st.group.slots) or 0) then
                        if type(Auto.tryFoundSubsidiary) == "function" then
                            local prevFT = Runtime.LastStateTime
                            local okF, founded = pcall(Auto.tryFoundSubsidiary, st, tonumber(st.cash) or 0)
                            if okF and founded == true then
                                if Runtime.LastStateTime <= prevFT then
                                    local fSt = U.safeInvoke("GetState")
                                    if type(fSt) == "table" and tostring(fSt.companyId) == mainId then
                                        Runtime.LatestState, Runtime.LastStateTime = fSt, os.clock()
                                    end
                                end
                                st = U.getFreshState() or st
                                local nm = LogicHelper.getDebtKiteMetrics(st)
                                for _, nc in ipairs(nm.companies) do
                                    if not ringById[nc.id] then
                                        ringById[nc.id] = true
                                        table.insert(ring, nc)
                                    end
                                end
                                maxHops = math.min(80, #ring * 18)
                            end
                        end
                    end
                end

                local debt, limit, avail = LogicHelper.getLoanMetrics(st)
                local rawAvail = math.floor(avail * 0.99)
                if rawAvail == rawAvail and rawAvail ~= math.huge and rawAvail >= 1000 then
                    if rawAvail > hardNumCap then rawAvail = math.floor(hardNumCap) end
                    local prevT = Runtime.LastStateTime
                    if Auto.invokeLoanRaw(rawAvail) then
                        totalBorrowed = totalBorrowed + rawAvail
                        hopsDone = hopsDone + 1
                        local upd = U.waitForStateUpdate(prevT, 0.45, curComp.id)
                        if not upd or Runtime.LastStateTime <= prevT then
                            local fSt = U.safeInvoke("GetState")
                            if type(fSt) == "table" and tostring(fSt.companyId) == curComp.id then
                                upd = fSt
                                Runtime.LatestState, Runtime.LastStateTime = fSt, os.clock()
                            end
                        end
                        st = upd or st
                        debt = LogicHelper.getDebtAmount(st)
                    end
                end
                if curComp.id == mainId then mainDebtCur = debt end

                local cashNow = tonumber(st.cash) or 0
                if cashNow > peakCash then peakCash = cashNow end
                finalHolderId = curComp.id

                -- Anti-Bounce Deadlock: jamin (cash - mainDebtCur) >= 78% target (> gate 72%) saat dikonsolidasi ke Main
                local stopThreshold = needMegaIPO and math.max(targetCash, math.ceil(targetCash * 0.78) + mainDebtCur) or targetCash
                if cashNow >= stopThreshold then
                    if (not needMegaIPO) or (curComp.id ~= mainId) or (step >= maxHops) or (vTick and sLeft <= 7.5) then
                        break
                    end
                end

                local shield = math.max(2000, math.floor(debt * cushionPct), math.floor(cashNow * 0.001))
                local sendAmt = math.floor(cashNow - shield)
                if sendAmt == sendAmt and sendAmt ~= math.huge and sendAmt >= 5000 then
                    local okTr = U.safeInvoke("TransferCash", curComp.id, nxtComp.id, sendAmt)
                    if okTr == true then
                        finalHolderId = nxtComp.id
                        task.wait(0.05)
                    else
                        break
                    end
                else
                    break
                end
            end

            if Runtime.Alive and not Runtime.BotPaused and finalHolderId ~= mainId then
                local holdSt = switchAndWaitKite(finalHolderId)
                if holdSt then
                    local hDebt = LogicHelper.getDebtAmount(holdSt)
                    local hCash = tonumber(holdSt.cash) or 0
                    local shield = math.max(2000, math.floor(hDebt * cushionPct), math.floor(hCash * 0.001))
                    local sendToMain = math.floor(hCash - shield)
                    if sendToMain == sendToMain and sendToMain ~= math.huge and sendToMain >= 5000 then
                        U.setBotActivity("⚡ Kiting Konsolidasi -> Main (" .. U.formatMoney(sendToMain) .. ")")
                        U.safeInvoke("TransferCash", finalHolderId, mainId, sendToMain)
                        task.wait(0.08)
                    end
                end
            end

            if Runtime.Alive then
                switchAndWaitKite(mainId)
                local ver = U.safeInvoke("GetState")
                if type(ver) == "table" then
                    Runtime.LatestState, Runtime.LastStateTime, Runtime.LocalSpentCash, Runtime.LocalSpentCid = ver, os.clock(), 0, U.getCid(ver)
                    if ver.isSub ~= true then Runtime.LocalSpentMain = 0 end
                end
            end
        end)

        Runtime.IsCyclingSubs = false
        Runtime.KiteActive = false
        Runtime.KitePhase = Runtime.BotPaused and "STOPPED" or "IDLE"

        local mainSt = U.getFreshState()
        if mainSt and type(Runtime.OnStateRefreshed) == "function" then
            pcall(Runtime.OnStateRefreshed, mainSt)
        end

        if hopsDone > 0 then
            local mainCashAfter = (mainSt and tonumber(mainSt.cash)) or peakCash
            local mainWorthAfter = (mainSt and tonumber(mainSt.netWorth)) or 0
            local mainValAfter = (mainSt and tonumber(mainSt.valuation)) or 0
            U.pushLog(string.format("⚡ DEBT-KITING BLITZ: %d hop · +%s modal · Kas: %s (Worth %s | Val %s)",
                hopsDone, U.formatMoney(totalBorrowed), U.formatMoney(mainCashAfter), U.formatMoney(mainWorthAfter), U.formatMoney(mainValAfter)))

            if mainSt and not Runtime.BotPaused then
                -- Combo #4: Gate 85% kas + 72% worth + 72% valuation -> GoPublic + Full Unwind + SellEmpire!
                if needMegaIPO and not mainSt.ipo then
                    if mainCashAfter >= (targetCash * 0.85) and mainWorthAfter >= (targetCash * 0.72) and mainValAfter >= (targetCash * 0.72) then
                        if Auto.goPublic(mainSt, true) then
                            mainSt = U.getFreshState() or mainSt
                            if Settings.KiteAutoUnwind and not Runtime.BotPaused then
                                pcall(Kite.unwindAllAfterIPO, mainSt)
                                mainSt = U.getFreshState() or mainSt
                            end
                            if Settings.AutoSellEmpire and not Runtime.BotPaused then
                                local okS, didSell = pcall(Auto.checkAndSellEmpire, mainSt)
                                if okS and didSell == true then
                                    Kite.refreshStatusUI(U.getFreshState() or state)
                                    return true
                                end
                                mainSt = U.getFreshState() or mainSt
                            end
                        end
                    else
                        U.pushLog(string.format("⏳ Mega-IPO Hold: Kas %s / Worth %s / Val %s (Target %s · lanjut tick berikut)",
                            U.formatMoney(mainCashAfter), U.formatMoney(mainWorthAfter), U.formatMoney(mainValAfter), U.formatMoney(targetCash)))
                    end
                end

                -- Combo #3: Debt-Kited Oracle (skip jika masih hold Mega-IPO, siap SellEmpire, atau worth >= $900B mendekati $1T!)
                local grpWorthNow = math.max(tonumber(mainSt.groupWorth) or 0, tonumber(mainSt.netWorth) or 0)
                local readyToSellNow = Settings.AutoSellEmpire
                    and type(mainSt.endgame) == "table" and type(mainSt.endgame.legacy) == "table"
                    and mainSt.endgame.legacy.canSell == true and mainSt.endgame.legacy.maxed ~= true
                local nearLegacyGate = Settings.AutoSellEmpire and (grpWorthNow >= 9e11)

                if Settings.AutoStocks and Settings.KiteAutoOracleCombo and not readyToSellNow and not nearLegacyGate
                    and not Kite.isHoldingForMegaIPO(mainSt) and type(Stock.runTrader) == "function" then
                    Runtime.Cooldowns["StockTrader_" .. U.getCid(mainSt)] = 0
                    pcall(Stock.runTrader, mainSt, true)
                end
            end
        end

        Kite.refreshStatusUI(U.getFreshState() or state)
        return hopsDone > 0
    end
end

-- EXACT CROWDING MONOPOLY STORE PRICING (Co-Location 0% Ongkir + Rival War 0.95x)
function Auto.optimizeStorePrices(state)
    if type(state.units) ~= "table" or Runtime.BotPaused or LogicHelper.isCompanyListed(state) then return end
    local cid = U.getCid(state)
    if U.onCooldown("SetPrice_" .. cid, 8) then return end

    local snap = LogicHelper.buildCompanySnapshot(state)
    local brandTbl = type(state.brand) == "table" and state.brand or {}
    local innovLvl = LogicHelper.getResearchLevel(state, "innovation")
    local demandBoost = LogicHelper.getBoostValue(state, "demand", 1 + (innovLvl * 0.04))
    local activeRival = (type(state.board) == "table" and type(state.board.rival) == "table") and state.board.rival
        or (type(state.rival) == "table" and state.rival or nil)
    local warP = (BoardroomConfig and tonumber(BoardroomConfig.RIVAL_WAR_PRICE)) or 0.95
    local npcCost, spotPrice = GameConfig.NPC_STOCK_PRICE or 0.95, GameConfig.SPOT_PRICE or 0.50
    local shipCost = GameConfig.SHIPPING or 0.04
    local priceMaxCfg = tonumber(GameConfig.PRICE_MAX) or 2.50
    local priceMinCfg = tonumber(GameConfig.PRICE_MIN) or 0.50

    local changed = 0
    for k, u in pairs(state.units) do
        if Runtime.BotPaused or not Runtime.Alive then break end
        if type(u) == "table" and u.kind == "store" and not LogicHelper.isUnitBuilding(u) then
            local targetMult = 1.15
            if type(Settings.PriceMode) == "number" then
                targetMult = Settings.PriceMode
            else
                local p = u.product
                local regCode = tostring(u.region or "NA")
                local prod = GameConfig.Products and GameConfig.Products[p]
                local reg = GameConfig.Regions and GameConfig.Regions[regCode]
                local e = (prod and prod.elasticity) or 2.0
                local _, crowding = LogicHelper.calcRegionFill(state, snap, p, regCode, 0)
                local effDem = (GameConfig.DEMAND_AT_REF or 0.9) * ((reg and reg.demand) or 1.0) * (1 + (tonumber(brandTbl[regCode]) or 0)) * crowding * demandBoost

                local availFac = math.max(0, (snap.facCapActive[p] or 0) - (snap.contractReqByProd[p] or 0))
                local sCap = snap.storeCapActive[p] or 0
                local supRatio = (sCap > 0) and (availFac / sCap) or 0

                local facRegs = snap.facRegionsByProd and p and snap.facRegionsByProd[p] or nil
                local unitStockCost = (facRegs and (facRegs[regCode] or 0) > 0) and spotPrice or (spotPrice + shipCost)
                local monoOwnP = (e / math.max(0.25, e - 1)) * unitStockCost
                local monoNpcP = (e / math.max(0.25, e - 1)) * npcCost

                if activeRival and activeRival.product == p and activeRival.region == regCode then
                    targetMult = warP
                elseif supRatio >= 0.95 then
                    local clearP = math.pow(math.max(0.15, effDem), 1 / math.max(1.1, e))
                    targetMult = math.clamp(math.max(clearP, monoOwnP, 1.00), priceMinCfg, priceMaxCfg)
                elseif supRatio > 0.05 then
                    local ownP = math.pow(math.max(0.15, effDem / supRatio), 1 / math.max(1.1, e))
                    targetMult = math.clamp(math.min(math.max(ownP, monoOwnP), monoNpcP), 1.00, priceMaxCfg)
                else
                    targetMult = math.clamp(monoNpcP, 1.10, priceMaxCfg)
                end
            end

            targetMult = U.roundStep(targetMult, GameConfig.PRICE_STEP or 0.05)
            local curP = tonumber(u.price) or tonumber(u.priceMult) or 1.0
            if math.abs(curP - targetMult) >= 0.04 then
                if U.safeInvoke("SetPrice", u.id or k, targetMult) == true then changed = changed + 1 end
                task.wait(0.05)
            end
        end
    end
    if changed > 0 then
        U.pushLog(string.format("%sOptimized price (Exact Crowding) on %d store(s)", (state.isSub == true) and ("[" .. tostring(state.name or "Sub") .. "] ") or "", changed))
    end
end
-- === AKHIR PART 2 / 4 (V5.4 FINAL — LANJUT TEMPEL PART 3 / 4 DI BAWAH BARIS INI) ===
-- ==========================================
-- PART 3 / 4 (V5.4 FINAL — AUDITED ZERO-BUG · 7x PARALLEL ∞ SWEEP + 5 PRESET INTI)
-- (Tempel tepat di antara Part 2 / 4 V5.4 dan Part 4 / 4 V5.4)
-- ==========================================

-- ==========================================
-- CELAH #2 + COMBO #3: 7x PARALLEL DEBT-KITED SLOPE ORACLE & 1:1 EXACT PROXY SNIPER
-- ==========================================
do
    local NpcStockMap, NpcStockCount = {}, 0
    local PhaseCache = {}
    local npcSrc = (type(GameConfig.NPC_STOCKS) == "table" and #GameConfig.NPC_STOCKS > 0)
        and GameConfig.NPC_STOCKS or FallbackConfig.NPC_STOCKS
    for _, s in ipairs(npcSrc) do
        if type(s) == "table" and type(s.sym) == "string" and tonumber(s.base) then
            NpcStockMap[s.sym] = {
                sym = s.sym, key = "npc:" .. s.sym, name = tostring(s.name or s.sym),
                base = tonumber(s.base), vol = tonumber(s.vol) or 0.10,
                yield = tonumber(s.yield) or 0,
            }
            NpcStockCount = NpcStockCount + 1
        end
    end

    -- Exact 1:1 Server Deterministic NPC Stock Formula (Client.PageMarket)
    local function hashString(strVal)
        local h = 5381
        for i = 1, #strVal do
            h = (h * 33 + string.byte(strVal, i)) % 4294967296
        end
        return h
    end

    local function mul32(a, b)
        local lo = a % 65536
        local hi = (a - lo) / 65536
        return (lo * b + ((hi * b) % 65536) * 65536) % 4294967296
    end

    local function hash01(n, seed)
        local h = (n * 73856093 + seed * 19349663) % 4294967296
        local x = bit32.bxor(h, bit32.rshift(h, 16))
        h = mul32(x, 73244475)
        x = bit32.bxor(h, bit32.rshift(h, 16))
        h = mul32(x, 73244475)
        return bit32.bxor(h, bit32.rshift(h, 16)) / 4294967296
    end

    local function phasesOf(sym)
        local p = PhaseCache[sym]
        if not p then
            local h = hashString(sym)
            p = {
                (h % 1000) / 1000 * 6.283185307179586,
                (math.floor(h / 1000) % 1000) / 1000 * 6.283185307179586,
                (math.floor(h / 1000000) % 1000) / 1000 * 6.283185307179586,
                h % 65521,
            }
            PhaseCache[sym] = p
        end
        return p
    end

    local function smoothNoise(t, seed)
        local scaled = t / 3
        local idx = math.floor(scaled)
        local frac = scaled - idx
        frac = frac * frac * (3 - frac * 2)
        local n0 = hash01(idx, seed) * 2 - 1
        local n1 = hash01(idx + 1, seed) * 2 - 1
        return n0 + (n1 - n0) * frac
    end

    local function getMarketTime()
        local epoch = tonumber(GameConfig.MARKET_EPOCH) or 1760000000
        local tickSec = tonumber(GameConfig.TICK_SECONDS) or 30
        return (U.getServerNow() - epoch) / tickSec
    end

    function Stock.predictNpcPrice(def, t)
        if type(def) ~= "table" or not def.sym then return 0 end
        local p = phasesOf(def.sym)
        local wave = math.sin(t / 97 + p[1]) * 0.6
            + math.sin(t / 23 + p[2]) * 0.3
            + math.sin(t / 5.3 + p[3]) * 0.1
        local sig = wave + smoothNoise(t, p[4]) * 0.25
        return def.base * math.exp(def.vol * 1.6 * sig)
    end

    local function verifyOracleModel(prices)
        if type(prices) ~= "table" or next(prices) == nil then return end
        local t = getMarketTime()
        local checked, ok = 0, true
        for sym, info in pairs(prices) do
            local def = NpcStockMap[sym]
            if def and (tonumber(info.price) or 0) > 0 then
                checked = checked + 1
                local pred = Stock.predictNpcPrice(def, t)
                if math.abs((pred / info.price) - 1) > 0.025 then
                    ok = false
                    break
                end
            end
        end
        if checked > 0 then
            Runtime.OracleVerified = ok
            Runtime.OracleCheckedAt = os.clock()
        end
    end

    function Stock.analyzeOracle(sym, livePrice, horizon)
        local def = NpcStockMap[sym]
        if not def or not Runtime.OracleVerified or (tonumber(livePrice) or 0) <= 0 then return nil end
        local t0 = getMarketTime()
        local p0 = Stock.predictNpcPrice(def, t0)
        if p0 <= 0 then return nil end

        local scale = livePrice / p0
        local fee = tonumber(GameConfig.SHARE_FEE) or 0.0025
        local roundFee = fee * 2.1
        local maxP, maxTick, minP, minTick = livePrice, 0, livePrice, 0
        local pNext1, pNext2 = livePrice, livePrice
        local bestSlope, slopeTick, slopeNetGain = 0, 0, 0
        local lim = horizon or 24

        for k = 1, lim do
            local pk = Stock.predictNpcPrice(def, t0 + k) * scale
            if k == 1 then pNext1 = pk end
            if k == 2 then pNext2 = pk end
            if pk > maxP then maxP, maxTick = pk, k end
            if pk < minP then minP, minTick = pk, k end

            if k <= 10 then
                local netG = ((pk / livePrice) - 1) - roundFee
                if netG > 0.008 then
                    local sl = netG / k
                    if sl > bestSlope then
                        bestSlope, slopeTick, slopeNetGain = sl, k, netG
                    end
                end
            end
        end

        return {
            cur = livePrice, next1 = pNext1, next2 = pNext2,
            maxPrice = maxP, maxTick = maxTick,
            minPrice = minP, minTick = minTick,
            maxGain = (maxP / livePrice) - 1,
            minDip = (minP / livePrice) - 1,
            bestSlope = bestSlope, slopeTick = slopeTick, slopeNetGain = slopeNetGain,
        }
    end

    local function getBook(cid)
        local b = Runtime.StockState[cid]
        if not b then b = { lastSellTick = {}, lastTickSeen = nil }; Runtime.StockState[cid] = b end
        return b
    end

    local function getDynamicSellTarget(info, holding, baseMinTP)
        if info and holding and (tonumber(info.vol) or 0) >= 0.16 and (tonumber(info.base) or 0) > 0 then
            local entryRatio = (tonumber(holding.avgPrice) or info.base) / info.base
            if entryRatio <= 0.82 then return math.max(baseMinTP, 0.08) end
        end
        return baseMinTP
    end

    function Stock.parseProxyWhitelist(raw)
        local tokens, cnt = {}, 0
        if type(raw) ~= "string" or raw == "" then return tokens, 0 end
        for part in raw:gmatch("[^,;\n]+") do
            local clean = string.lower((part:gsub("^%s+", ""):gsub("%s+$", "")))
            if clean ~= "" and not tokens[clean] then tokens[clean] = true; cnt = cnt + 1 end
        end
        return tokens, cnt
    end

    function Stock.resetProxyRetryCooldowns()
        for k in pairs(Runtime.Cooldowns) do
            if type(k) == "string" and k:sub(1, 14) == "ProxyBuyRetry_" then
                Runtime.Cooldowns[k] = nil
            end
        end
        Runtime.Cooldowns["ProxyBuyer"] = nil
    end

    function Stock.getFloatLeft(v)
        if type(v) ~= "table" then return nil end
        local raw = v.floatLeft
        if raw == nil then
            raw = v.available or v.floatShares or v.sharesLeft or v.forSale
                or v.freeShares or v.avail or v.remaining or v.openShares
        end
        local n = tonumber(raw)
        if n == nil or n ~= n then return nil end
        return math.max(0, math.floor(n))
    end

    function Stock.getMinOrderCash(rawPrice, isPlayer)
        local p = tonumber(rawPrice) or 0
        if not isPlayer or p <= 0 then return 100 end
        local fee = tonumber(GameConfig.SHARE_FEE) or 0.0025
        return math.max(100, math.ceil(p / math.max(0.01, 1 - fee)))
    end

    local WL_FIELDS = {
        "owner", "userId", "ownerId", "playerId", "uid",
        "ownerName", "playerName", "player", "displayName", "username", "ceo",
        "name", "company", "sym", "ticker", "companyId", "id", "key",
    }

    local function trimStr(v)
        if v == nil then return "" end
        return (tostring(v):gsub("^%s+", ""):gsub("%s+$", ""))
    end

    local function extractKeyUid(e)
        if type(e) ~= "table" then return "" end
        local ks = trimStr(e.key ~= nil and e.key or e.id)
        if ks == "" then return "" end
        return ks:match("^u_(%d+)_") or ks:match("^u_(%d+)$") or ""
    end

    function Stock.getPermanentToken(e)
        if type(e) ~= "table" then return "", "Key" end
        for _, f in ipairs({ "owner", "userId", "ownerId", "playerId", "uid" }) do
            local s = trimStr(e[f])
            if s ~= "" then return s, (tonumber(s) and "ID" or "Owner") end
        end
        local keyUid = extractKeyUid(e)
        if keyUid ~= "" then return keyUid, "ID" end
        for _, f in ipairs({ "ownerName", "playerName", "player", "username", "displayName", "ceo" }) do
            local s = trimStr(e[f])
            if s ~= "" then return s, "Owner" end
        end
        for _, f in ipairs({ "name", "company" }) do
            local s = trimStr(e[f])
            if s ~= "" then return s, "Nama" end
        end
        for _, f in ipairs({ "sym", "ticker" }) do
            local s = trimStr(e[f])
            if s ~= "" then return s, "Ticker" end
        end
        local k = trimStr(e.key ~= nil and e.key or e.id)
        return k, "Key"
    end

    function Stock.entryMatchesToken(e, tokLow)
        if type(e) ~= "table" or type(tokLow) ~= "string" or tokLow == "" then return false end
        local keyUid = extractKeyUid(e)
        if keyUid ~= "" and keyUid == tokLow then return true end
        for _, fieldName in ipairs(WL_FIELDS) do
            local f = e[fieldName]
            if f ~= nil then
                local low = string.lower(trimStr(f))
                if low ~= "" then
                    if low == tokLow then return true end
                    local stripped = low:match("^[^:]+:(.+)$")
                    if stripped and stripped == tokLow then return true end
                end
            end
        end
        return false
    end

    function Stock.entryMatchesWhitelist(e, wl)
        if type(e) ~= "table" or type(wl) ~= "table" then return false end
        local keyUid = extractKeyUid(e)
        if keyUid ~= "" and wl[keyUid] then return true end
        for _, fieldName in ipairs(WL_FIELDS) do
            local f = e[fieldName]
            if f ~= nil then
                local low = string.lower(trimStr(f))
                if low ~= "" then
                    if wl[low] then return true end
                    local stripped = low:match("^[^:]+:(.+)$")
                    if stripped and wl[stripped] then return true end
                end
            end
        end
        return false
    end

    function Stock.isSelfMarketEntry(v, state)
        if type(v) ~= "table" then return true end
        if v.mine == true or v.isMine == true then return true end
        local cid = U.getCid(state)
        local myUid = tostring((LocalPlayer and LocalPlayer.UserId) or "")
        local myName = string.lower(tostring((LocalPlayer and LocalPlayer.Name) or ""))
        local myDisp = string.lower(tostring((LocalPlayer and LocalPlayer.DisplayName) or ""))
        local myComp = (type(state) == "table") and string.lower(trimStr(state.name)) or ""

        if v.companyId ~= nil and tostring(v.companyId) == cid then return true end
        local keyUid = extractKeyUid(v)
        if keyUid ~= "" and myUid ~= "" and keyUid == myUid then return true end

        local vUid = v.userId or v.ownerId or v.playerId or v.uid
        if vUid ~= nil and myUid ~= "" and tostring(vUid) == myUid then return true end

        local vOwn = v.owner or v.ownerName or v.playerName or v.player or v.username or v.displayName
        if vOwn ~= nil then
            local oStr = trimStr(vOwn)
            local oLow = string.lower(oStr)
            if (myUid ~= "" and oStr == myUid) or (myName ~= "" and oLow == myName) or (myDisp ~= "" and oLow == myDisp) then
                return true
            end
        end

        local vComp = string.lower(trimStr(v.name or v.company))
        if type(state) == "table" and state.ipo and myComp ~= "" and vComp == myComp then
            if vUid == nil and vOwn == nil and keyUid == "" then return true end
        end
        return false
    end

    function Stock.extractMarket(data)
        local out = {}
        if type(data) ~= "table" then return out end
        for _, v in pairs(data) do
            if type(v) == "table" and v.kind == "npc" then
                local sym = tostring(v.sym or "")
                local def, price = NpcStockMap[sym], tonumber(v.price)
                if def and price and price > 0 then
                    out[sym] = {
                        sym = sym, key = (type(v.key) == "string" and v.key ~= "") and v.key or def.key,
                        name = tostring(v.name or def.name), price = price, base = def.base, vol = def.vol,
                        ratio = price / def.base, change = tonumber(v.change) or 0,
                        change30 = tonumber(v.change30) or 0, yield = tonumber(v.yield) or 0,
                    }
                end
            end
        end
        return out
    end

    function Stock.getMarketData(force)
        local now = os.clock()
        local maxAge = (Settings.AutoBuyProxy and Settings.ProxyWhitelist ~= "") and 1.5 or 4.0
        if not force and type(Runtime.CachedRawMarket) == "table" and (now - Runtime.CachedMarketTime) <= maxAge then
            return Runtime.CachedMarket, Runtime.CachedRawMarket
        end
        local raw = U.safeInvoke("GetMarket")
        if type(raw) == "table" then
            Runtime.CachedRawMarket = raw
            Runtime.CachedMarket = Stock.extractMarket(raw)
            Runtime.CachedMarketTime = now
            verifyOracleModel(Runtime.CachedMarket)
            return Runtime.CachedMarket, Runtime.CachedRawMarket
        end
        return Runtime.CachedMarket, Runtime.CachedRawMarket
    end

    function Stock.getMarketPrices(force) return (Stock.getMarketData(force)) end
    function Stock.getNpcCount() return NpcStockCount end

    function Stock.hasMarketDipOpportunity(prices)
        prices = prices or Runtime.CachedMarket
        if type(prices) ~= "table" then return false end
        local fee = tonumber(GameConfig.SHARE_FEE) or 0.0025
        local roundFee = fee * 2.1
        local baseMinTP = math.clamp(tonumber(Settings.StockSellMinProfitPct) or 0.05, 0.05, 0.30)

        if Settings.StockUseOracle and Runtime.OracleVerified then
            local reqNet = Settings.StockParkSavings and 0.012 or math.max(0.025, baseMinTP * 0.60)
            for sym, info in pairs(prices) do
                local oc = Stock.analyzeOracle(sym, info.price, 22)
                if oc and ((oc.maxGain - roundFee) >= reqNet or (Settings.StockParkSavings and oc.bestSlope >= 0.004))
                    and oc.next1 >= (info.price * 0.996) and oc.maxTick >= 1 then
                    return true
                end
            end
            return false
        end

        local dipPct = math.clamp(tonumber(Settings.StockBuyDipPct) or 0.90, 0.75, 0.96)
        local deepCut = (dipPct <= 0.82) and dipPct or math.min(0.84, dipPct - 0.03)
        for _, info in pairs(prices) do
            if info.vol >= 0.10 and info.ratio <= dipPct then
                if info.ratio <= deepCut or info.change >= 0 or (info.change30 <= -0.06 and info.change >= -0.005) then
                    return true
                end
            end
        end
        return false
    end

    function Stock.extractHoldings(holdings)
        local out = {}
        if type(holdings) ~= "table" then return out end
        for _, v in pairs(holdings) do
            if type(v) == "table" and v.kind == "npc" then
                local sym = tostring(v.sym or "")
                if sym == "" and type(v.key) == "string" then sym = v.key:match("^npc:(.+)$") or "" end
                local def, shares = NpcStockMap[sym], math.floor(tonumber(v.shares) or 0)
                if def and shares > 0 then
                    local price = tonumber(v.price) or def.base
                    local cost = tonumber(v.cost) or (shares * price)
                    local val = tonumber(v.value) or (shares * price)
                    local avg = (cost > 0 and shares > 0) and (cost / shares) or price
                    out[sym] = {
                        sym = sym, key = (type(v.key) == "string" and v.key ~= "") and v.key or def.key,
                        shares = shares, price = price, value = val, cost = cost, avgPrice = avg,
                        gain = tonumber(v.gain) or (val - cost), dividend = tonumber(v.dividend) or 0,
                    }
                end
            end
        end
        return out
    end

    function Stock.extractProxyHoldings(holdings)
        local out, totalVal, cnt = {}, 0, 0
        if type(holdings) ~= "table" then return out, 0, 0 end
        for _, v in pairs(holdings) do
            if type(v) == "table" and v.kind ~= "npc" then
                local shares = math.floor(tonumber(v.shares) or 0)
                if shares > 0 then
                    local key = tostring(v.key or v.id or v.sym or v.name or "")
                    local val = tonumber(v.value) or (shares * (tonumber(v.price) or 0))
                    out[key] = { key = key, sym = tostring(v.sym or ""), name = tostring(v.name or key), shares = shares, value = val }
                    totalVal, cnt = totalVal + val, cnt + 1
                end
            end
        end
        return out, cnt, totalVal
    end

    -- Anti-Deadlock: Cairkan seluruh saham NPC parkir saat butuh modal cair instan untuk Mega-IPO Kiting
    function Stock.liquidateAllNpc(state, reasonTag)
        if Runtime.BotPaused or type(state) ~= "table" then return false end
        local held = Stock.extractHoldings(state.holdings)
        if next(held) == nil then return false end
        local cid = U.getCid(state)
        local fee = tonumber(GameConfig.SHARE_FEE) or 0.0025
        local prevTime, soldCnt, raised = Runtime.LastStateTime, 0, 0

        for _, h in pairs(held) do
            if Runtime.BotPaused or not Runtime.Alive then break end
            if h.shares > 0 then
                local ok, r2, r3 = U.safeInvoke("SellShares", h.key, 1.0)
                if ok == true then
                    local got = tonumber(r2) or tonumber(r3) or (h.value * (1 - fee))
                    raised = raised + got
                    soldCnt = soldCnt + 1
                    task.wait(0.06)
                end
            end
        end
        if soldCnt > 0 then
            U.pushLog(string.format("💰 CAIRKAN %d SAHAM PARKIR (+%s) -> %s", soldCnt, U.formatMoney(raised), tostring(reasonTag or "Blitz")))
            U.waitForStateUpdate(prevTime, 0.55, cid)
            return true
        end
        return false
    end

    function Stock.liquidateForGoal(state, goalCost, reasonTag)
        if not Settings.StockParkSavings or Runtime.BotPaused or type(state) ~= "table" then return false end
        goalCost = tonumber(goalCost) or 0
        if goalCost <= 0 then return false end

        local cid = U.getCid(state)
        local isSub = (state.isSub == true)
        local spendable = U.getSpendableCash(state, not isSub)
        if spendable >= goalCost then return false end

        local held = Stock.extractHoldings(state.holdings)
        local fee = tonumber(GameConfig.SHARE_FEE) or 0.0025
        local prices = Runtime.CachedMarket or Stock.getMarketPrices(false) or {}

        local totalNetVal, sellList = 0, {}
        for sym, h in pairs(held) do
            if h.shares > 0 then
                local p = (prices[sym] and prices[sym].price) or h.price or 0
                local netVal = (h.shares * p) * (1 - fee)
                if netVal > 0 then
                    totalNetVal = totalNetVal + netVal
                    table.insert(sellList, { sym = sym, key = h.key, netVal = netVal })
                end
            end
        end

        if totalNetVal <= 0 or (spendable + totalNetVal) < goalCost then
            return false
        end
        if U.onCooldown("LiquidatePark_" .. cid, 3) then return false end

        table.sort(sellList, function(a, b) return a.netVal > b.netVal end)
        local needed = goalCost - spendable
        local raised, soldCnt, prevTime = 0, 0, Runtime.LastStateTime
        local tag = isSub and ("[" .. tostring(state.name or "Sub") .. "] ") or ""

        for _, it in ipairs(sellList) do
            if Runtime.BotPaused or not Runtime.Alive or raised >= needed then break end
            local ok, r2, r3 = U.safeInvoke("SellShares", it.key, 1.0)
            if ok == true then
                local got = tonumber(r2) or tonumber(r3) or it.netVal
                raised = raised + got
                soldCnt = soldCnt + 1
                task.wait(0.08)
            end
        end

        if soldCnt > 0 then
            U.setBotActivity(string.format("%sCairkan %d saham parkir (+%s) -> %s", tag, soldCnt, U.formatMoney(raised), tostring(reasonTag or "target")))
            U.pushLog(string.format("%s💰 CAIRKAN PARKIR (%d saham · +%s) -> %s", tag, soldCnt, U.formatMoney(raised), tostring(reasonTag or "target")))
            U.waitForStateUpdate(prevTime, 0.55, cid)
            return true
        end
        return false
    end

    local function isParkingSavingsActive(state)
        if not Settings.StockParkSavings or not Settings.StockUseOracle or not Runtime.OracleVerified then return false end
        if type(state) ~= "table" then return false end
        local cid = U.getCid(state)
        if Runtime.SavingForTier[cid] ~= nil then return true end
        if state.isSub ~= true and Runtime.MainNeedsEmpireCash and Settings.AutoMegaproject then return true end
        return false
    end

    local function getEffAlloc(state, fromKiteCombo)
        local basePct = math.clamp(U.roundStep(tonumber(Settings.StockAllocPct) or 0.20, 0.05), 0.05, 1.00)
        if type(state) ~= "table" then return basePct end
        if Settings.KiteInfinitePump and state.isSub ~= true and state.ipo then
            return 1.00
        end
        if state.isSub == true and LogicHelper.isGroupInfSweepReady(state) then
            return 1.00
        end
        if fromKiteCombo and Settings.KiteAutoOracleCombo then
            return math.max(basePct, 0.90)
        end
        if isParkingSavingsActive(state) then
            return math.max(basePct, 0.95)
        end
        -- Early Sprint ($150K -> $5M): gandakan kas idle lewat Slope Oracle sambil sisakan 45% cair buat bangun unit
        if state.isSub ~= true and LogicHelper.isEarlySprintPhase(state) and Settings.StockUseOracle and Runtime.OracleVerified and (tonumber(state.cash) or 0) >= 150000 then
            return math.max(basePct, 0.55)
        end
        local cid = U.getCid(state)
        local isMaxed = (state.isSub == true)
            and (Runtime.SubTelemetry[cid] and Runtime.SubTelemetry[cid].isFullyMaxed == true)
            or (state.isSub ~= true and Runtime.MainIsMaxed == true)
        if isMaxed and not (state.isSub ~= true and Runtime.MainNeedsEmpireCash and Settings.AutoMegaproject) then
            return math.max(basePct, 0.65)
        end
        return basePct
    end

    local function computeBudget(state, allocPct)
        local cid, isSub = U.getCid(state), (state.isSub == true)
        local rawCash = tonumber(state.cash) or 0
        local spent = (Runtime.LocalSpentCid == cid) and Runtime.LocalSpentCash or 0
        local effCash = math.max(0, rawCash - spent)
        local dirFloor = (Settings.KeepDirectorMood and not isSub) and (tonumber(Runtime.DirectorCashFloor.main) or 0) or 0
        local starterFloor = (isSub and Settings.AutoBuild and U.countEntries(state.units) < 2) and 25000 or 0
        local resFloor = (allocPct >= 0.95) and 0 or (rawCash * Settings.ReservePct)
        local debtShield = 0
        if Settings.AutoDebtKite then
            local myDebt = LogicHelper.getDebtAmount(state)
            if myDebt > 0 then
                debtShield = math.floor(myDebt * math.clamp(tonumber(Settings.KiteShellCushionPct) or 0.015, 0.005, 0.05))
            end
        end
        local safeCash = math.max(0, effCash - math.max(resFloor, U.getOperatingCushion(state), dirFloor, starterFloor, debtShield))
        return safeCash, math.floor(safeCash * allocPct)
    end

    function Stock.getSummarySnapshot(state, prices)
        state = state or Runtime.LatestState
        if type(state) ~= "table" then return nil end
        prices = prices or Runtime.CachedMarket
        local held = Stock.extractHoldings(state.holdings)
        local _, pCnt, pVal = Stock.extractProxyHoldings(state.holdings)
        local _, wlCnt = Stock.parseProxyWhitelist(Settings.ProxyWhitelist)
        local fee = tonumber(GameConfig.SHARE_FEE) or 0.0025
        local allocPct = getEffAlloc(state, false)
        local _, budget = computeBudget(state, allocPct)

        local portVal, heldCnt, bestDip, bestOracle, topSym, topPct = 0, 0, nil, nil, nil, -math.huge
        if type(prices) == "table" then
            for sym, info in pairs(prices) do
                if not held[sym] then
                    if info.vol >= 0.10 and (not bestDip or info.ratio < bestDip.ratio) then bestDip = info end
                    if Settings.StockUseOracle and Runtime.OracleVerified then
                        local oc = Stock.analyzeOracle(sym, info.price, 22)
                        if oc and (oc.bestSlope > 0.003 or oc.maxGain > 0.02) then
                            local score = Settings.StockParkSavings and oc.bestSlope or oc.maxGain
                            if not bestOracle or score > bestOracle.score then
                                bestOracle = {
                                    sym = sym, price = info.price, score = score,
                                    maxGain = (oc.slopeNetGain > 0 and Settings.StockParkSavings) and oc.slopeNetGain or oc.maxGain,
                                    maxTick = (oc.slopeTick > 0 and Settings.StockParkSavings) and oc.slopeTick or oc.maxTick,
                                }
                            end
                        end
                    end
                end
                local h = held[sym]
                if h and h.shares > 0 then
                    heldCnt = heldCnt + 1
                    local lv = h.shares * info.price
                    portVal = portVal + lv
                    local np = (h.cost > 0) and (((lv * (1 - fee)) / h.cost) - 1) or 0
                    if np > topPct then topPct, topSym = np, sym end
                end
            end
        else
            for _, h in pairs(held) do heldCnt, portVal = heldCnt + 1, portVal + h.value end
        end

        return {
            heldCnt = heldCnt, npcCount = NpcStockCount, portVal = portVal,
            bestDip = bestDip, bestOracle = bestOracle, topSym = topSym, topPct = topPct,
            allocPct = allocPct, budget = budget,
            oracleActive = (Settings.StockUseOracle and Runtime.OracleVerified),
            parkingActive = isParkingSavingsActive(state),
            inf7xActive = LogicHelper.isGroupInfSweepReady(state),
            proxyHeldCnt = pCnt, proxyHeldVal = pVal, wlCount = wlCnt,
        }
    end

    function Stock.refreshMonitorUI(state, prices)
        if Runtime.IsCyclingSubs then return end
        state = state or Runtime.LatestState
        local sm = Stock.getSummarySnapshot(state, prices)
        if not sm then return end

        local dipPct = math.clamp(tonumber(Settings.StockBuyDipPct) or 0.90, 0.75, 0.96)
        local minTP = math.clamp(tonumber(Settings.StockSellMinProfitPct) or 0.05, 0.05, 0.30)
        local scope = (state.isSub == true) and ("[" .. tostring(state.name or "Sub") .. "] ") or ""

        if UI.MarketInfoLabel and UI.MarketInfoLabel.Parent then
            if sm.oracleActive and sm.bestOracle then
                local pTag = sm.inf7xActive and " [7x ∞ SWEEP]"
                    or ((Settings.KiteInfinitePump and state.isSub ~= true and state.ipo) and " [∞ SWEEP 100%]"
                    or (sm.parkingActive and " [PARK 95%]" or ""))
                UI.MarketInfoLabel.Text = string.format(
                    "%s🔮 Oracle%s: %s (+%.1f%% dlm %dt · %s) · Held: %d/%d",
                    scope, pTag, sm.bestOracle.sym, sm.bestOracle.maxGain * 100, sm.bestOracle.maxTick,
                    U.formatSharePrice(sm.bestOracle.price), sm.heldCnt, sm.npcCount
                )
            elseif sm.bestDip then
                UI.MarketInfoLabel.Text = string.format(
                    "%sBest Dip: %s (%s | %.0f%%) · Held: %d/%d",
                    scope, sm.bestDip.sym, U.formatSharePrice(sm.bestDip.price), sm.bestDip.ratio * 100, sm.heldCnt, sm.npcCount
                )
            else
                UI.MarketInfoLabel.Text = string.format("%sNPC Trader (%s): %d/%d Held", scope, sm.oracleActive and "Oracle" or "Swing", sm.heldCnt, sm.npcCount)
            end
        end
        if UI.MarketSubLabel and UI.MarketSubLabel.Parent then
            local plTxt = sm.topSym and string.format("Top: %s (%s%.1f%%)", sm.topSym, sm.topPct >= 0 and "+" or "", sm.topPct * 100) or "Top: --"
            local modeTxt = sm.oracleActive and (sm.inf7xActive and "🔮 7x ∞" or (Settings.StockParkSavings and "🔮 Slope+Park" or "🔮 Oracle")) or string.format("Dip<=%.0f%%", dipPct * 100)
            UI.MarketSubLabel.Text = string.format(
                "Alloc %.0f%% (%s | TP +%.0f%%): %s · Port: %s · %s",
                sm.allocPct * 100, modeTxt, minTP * 100, U.formatMoney(sm.budget), U.formatMoney(sm.portVal), plTxt
            )
        end
        if UI.ProxyStatusLabel and UI.ProxyStatusLabel.Parent then
            UI.ProxyStatusLabel.Text = string.format(
                "Proxy Auto-Follow [%s]: %d target · Pegang %d saham (%s) · Exact 1-Share & floatLeft",
                Settings.AutoBuyProxy and "SNIPE 1.5s" or "OFF", sm.wlCount, sm.proxyHeldCnt, U.formatMoney(sm.proxyHeldVal)
            )
        end
    end

    -- V5.4 NPC Stock Trader (7x Parallel ∞ Sweep + Slope Rotation + Savings Parking + Safe Return Parsing)
    function Stock.runTrader(state, fromKiteCombo)
        if type(state) ~= "table" or Runtime.BotPaused then return false end
        local isSub = (state.isSub == true)
        if isSub and not Settings.SubAutoStocks then return false end
        local cid = U.getCid(state)
        local inf7x = LogicHelper.isGroupInfSweepReady(state)
        if not fromKiteCombo and U.onCooldown("StockTrader_" .. cid, inf7x and 3.5 or 4.5) then return false end

        local prices = Stock.getMarketPrices(fromKiteCombo == true)
        if type(prices) ~= "table" or next(prices) == nil then return false end

        local held, book = Stock.extractHoldings(state.holdings), getBook(cid)
        local curTick = tonumber(state.tick) or 0
        if book.lastTickSeen and curTick < book.lastTickSeen then table.clear(book.lastSellTick) end
        book.lastTickSeen = curTick

        local fee = tonumber(GameConfig.SHARE_FEE) or 0.0025
        local roundFee = fee * 2.1
        local shareCap = tonumber(GameConfig.TOTAL_SHARES) or 1000000000
        local compLabel = isSub and tostring(state.name or "Sub") or "Main"
        local tag = isSub and ("[" .. compLabel .. "] ") or ""
        local isInfSweep = (Settings.KiteInfinitePump and not isSub and state.ipo == true) or (isSub and inf7x)
        local parkingMode = isParkingSavingsActive(state) or (fromKiteCombo == true) or isInfSweep
        local allocPct = getEffAlloc(state, fromKiteCombo)
        local safeCash, budget = computeBudget(state, allocPct)
        local useOracle = (Settings.StockUseOracle == true and Runtime.OracleVerified == true)

        if not Runtime.IsCyclingSubs then Stock.refreshMonitorUI(state, prices) end
        if not Settings.AutoStocks then return false end

        if isParkingSavingsActive(state) and not fromKiteCombo and not isInfSweep then
            local goalC = (Runtime.SavingForTier[cid] and tonumber(Runtime.SavingForTier[cid].cost))
                or ((not isSub and Runtime.MainNeedsEmpireCash) and tonumber(Runtime.MainNextMegaCost) or 0)
            if goalC and goalC > 0 and Stock.liquidateForGoal(state, goalC, "Target Tabungan") then
                return true
            end
        end

        local baseMinTP = math.clamp(tonumber(Settings.StockSellMinProfitPct) or 0.05, 0.05, 0.30)
        local dipPct = math.clamp(tonumber(Settings.StockBuyDipPct) or 0.90, 0.75, 0.96)
        local traded, soldAny, prevTime = false, false, Runtime.LastStateTime

        -- Fase 1: Peak & Slope-Rotation Take Profit
        local sells = {}
        for sym, h in pairs(held) do
            local info = prices[sym]
            if info and h.shares > 0 and h.cost > 0 then
                local lv = h.shares * info.price
                local np = ((lv * (1 - fee)) / h.cost) - 1
                local shouldSell, reason = false, "TP"

                if useOracle then
                    local oc = Stock.analyzeOracle(sym, info.price, 16)
                    if oc then
                        local nextDrops = (oc.next1 < info.price * 0.999)
                        local atLocalPeak = nextDrops or (oc.maxPrice <= info.price * 1.006)
                        if (Settings.StockParkSavings or Settings.KiteAutoOracleCombo or isInfSweep) and np >= 0.008 and nextDrops then
                            shouldSell, reason = true, "Slope Rotate"
                        elseif np >= baseMinTP and atLocalPeak then
                            shouldSell, reason = true, "Oracle Peak"
                        elseif np >= 0.015 and oc.next1 < info.price * 0.996 and oc.maxPrice <= info.price * 1.003 then
                            shouldSell, reason = true, "Oracle Lock"
                        elseif np >= math.max(baseMinTP * 2.0, 0.16) and oc.next1 <= info.price * 1.002 then
                            shouldSell, reason = true, "Oracle MaxTP"
                        end
                    else
                        shouldSell = (np >= getDynamicSellTarget(info, h, baseMinTP))
                    end
                else
                    shouldSell = (np >= getDynamicSellTarget(info, h, baseMinTP))
                end

                if shouldSell then
                    table.insert(sells, { sym = sym, key = info.key, info = info, lv = lv, np = np, reason = reason })
                end
            end
        end
        table.sort(sells, function(a, b) return a.np > b.np end)

        for _, it in ipairs(sells) do
            if Runtime.BotPaused or not Runtime.Alive then break end
            local ok, r2, r3 = U.safeInvoke("SellShares", it.key, 1.0)
            if ok == true then
                traded, soldAny = true, true
                local got = tonumber(r2) or tonumber(r3) or (it.lv * (1 - fee))
                safeCash = safeCash + got
                budget = math.floor(safeCash * allocPct)
                book.lastSellTick[it.sym], held[it.sym] = curTick, nil
                U.setBotActivity(string.format("[%s] %s %s (+%.1f%% | +%s)", compLabel, it.reason, it.sym, it.np * 100, U.formatMoney(got)))
                U.pushLog(string.format("%sSELL %s [%s] @ %s (+%.1f%% | +%s)", tag, it.sym, it.reason, U.formatSharePrice(it.info.price), it.np * 100, U.formatMoney(got)))
                task.wait(0.10)
            elseif U.isCooldownReady("SellErr_" .. cid .. "_" .. it.sym) then
                U.setCooldown("SellErr_" .. cid .. "_" .. it.sym, 30)
                U.pushLog(string.format("%sSell %s err: %s", tag, it.sym, tostring(r2)))
            end
        end

        -- Fase 2: Slope-Velocity Entry, Savings Parking & 7x Parallel ∞ Pump Sweep
        local blockBuyForEmpire = (not isSub) and Runtime.MainNeedsEmpireCash and Settings.AutoMegaproject and (not parkingMode)
        local nearLegacyGate = (not isSub) and Settings.AutoSellEmpire and (math.max(tonumber(state.groupWorth) or 0, tonumber(state.netWorth) or 0) >= 9e11)
        if not Runtime.BotPaused and not blockBuyForEmpire and not nearLegacyGate and budget >= 100 and safeCash >= 100 then
            local buys = {}
            if useOracle then
                local minNetGain = (Settings.StockParkSavings or fromKiteCombo or isInfSweep) and 0.010 or math.max(0.025, baseMinTP * 0.55)
                for sym, info in pairs(prices) do
                    if not held[sym] then
                        local ls = book.lastSellTick[sym]
                        if not ls or (curTick - ls) >= 1 then
                            local oc = Stock.analyzeOracle(sym, info.price, 24)
                            if oc and oc.maxTick >= 1 then
                                local netUpside = oc.maxGain - roundFee
                                local atValley = (oc.next1 >= info.price * 0.997) and (oc.minDip >= -0.015 or oc.minTick > oc.maxTick)
                                if (Settings.StockParkSavings or fromKiteCombo or isInfSweep) and oc.bestSlope >= 0.0035 and oc.next1 >= info.price * 1.001 then
                                    table.insert(buys, {
                                        sym = sym, key = info.key, info = info,
                                        score = (oc.bestSlope * 2000) + (oc.slopeNetGain * 300),
                                        tagTxt = string.format("🔮 Slope +%.1f%%/%dt", oc.slopeNetGain * 100, oc.slopeTick),
                                    })
                                elseif netUpside >= minNetGain and atValley then
                                    local velocity = netUpside / math.max(1, oc.maxTick)
                                    table.insert(buys, {
                                        sym = sym, key = info.key, info = info,
                                        score = (velocity * 1000) + (netUpside * 250),
                                        tagTxt = string.format("🔮 +%.1f%% dlm %dt", netUpside * 100, oc.maxTick),
                                    })
                                end
                            end
                        end
                    end
                end
            else
                local deepCut = (dipPct <= 0.82) and dipPct or math.min(0.84, dipPct - 0.03)
                for sym, info in pairs(prices) do
                    if not held[sym] and info.vol >= 0.10 then
                        local ls = book.lastSellTick[sym]
                        if (not ls or (curTick - ls) >= 2) and info.ratio <= dipPct then
                            local superDeep = info.ratio <= deepCut
                            local stable = (info.change >= 0) or (info.change30 <= -0.06 and info.change >= -0.005)
                            if superDeep or stable then
                                table.insert(buys, {
                                    sym = sym, key = info.key, info = info,
                                    score = ((1 - info.ratio) * 200) + (info.vol * 110) + (superDeep and 30 or 0),
                                    tagTxt = string.format("%.0f%% base", info.ratio * 100),
                                })
                            end
                        end
                    end
                end
            end
            table.sort(buys, function(a, b) return a.score > b.score end)

            local rem = math.min(budget, safeCash)
            local maxPicks = math.min(#buys, isInfSweep and 10 or (fromKiteCombo and 3 or (useOracle and (parkingMode and 2 or ((allocPct >= 0.60) and 3 or 2)) or ((allocPct >= 0.60) and 4 or 3))))
            for i = 1, maxPicks do
                if Runtime.BotPaused or not Runtime.Alive or rem < 100 then break end
                local c = buys[i]
                local capCash = math.floor(((shareCap * 0.98) * c.info.price) / math.max(0.01, 1 - fee))
                local slice = isInfSweep and rem or math.max(100, math.floor(rem / (maxPicks - i + 1)))
                local spend = math.floor(math.min(rem, slice, capCash))
                if spend == spend and spend ~= math.huge and spend >= 100 then
                    local ok, r2, r3, r4 = U.safeInvoke("BuyShares", c.key, spend)
                    if ok == true then
                        traded = true
                        local used = tonumber(r3) or tonumber(r4) or spend
                        U.trackSpend(state, used, false)
                        rem, safeCash = math.max(0, rem - used), math.max(0, safeCash - used)
                        local modeVerb = (isSub and inf7x) and "7x ∞ SUB BUY"
                            or (isInfSweep and "∞ SWEEP BUY"
                            or (fromKiteCombo and "KITE-ORACLE BUY"
                            or (parkingMode and "PARK BUY" or (useOracle and "ORACLE BUY" or "SWING BUY"))))
                        U.setBotActivity(string.format("[%s] %s %s (%s)", compLabel, modeVerb, c.sym, U.formatMoney(used)))
                        U.pushLog(string.format("%s%s %s %s @ %s (%s)", tag, modeVerb, c.sym, U.formatMoney(used), U.formatSharePrice(c.info.price), c.tagTxt))
                        task.wait(0.10)
                    elseif U.isCooldownReady("BuyErr_" .. cid .. "_" .. c.sym) then
                        U.setCooldown("BuyErr_" .. cid .. "_" .. c.sym, 30)
                        U.pushLog(string.format("%sBuy %s err: %s", tag, c.sym, tostring(r2)))
                    end
                end
            end
        end

        if soldAny then
            U.waitForStateUpdate(prevTime, 0.45, cid)
            if not isSub and Settings.AutoDebtKite and Settings.KiteAutoUnwind and not Runtime.BotPaused and type(Kite.runAutoUnwind) == "function" then
                local fresh = U.getFreshState()
                if fresh and fresh.isSub ~= true then pcall(Kite.runAutoUnwind, fresh, false) end
            end
        end
        return traded
    end

    local function isFloatErr(msg)
        if type(msg) ~= "string" then return false end
        local l = string.lower(msg)
        if l:find("cash") or l:find("money") or l:find("fund") or l:find("afford") then return false end
        return l:find("share") or l:find("float") or l:find("avail") or l:find("left") or l:find("remain") or l:find("exceed") or l:find("limit") or l:find("max")
    end

    -- 1:1 Calibrated Proxy Sniper
    function Stock.runProxyBuyer(state)
        if not Settings.AutoBuyProxy or Runtime.BotPaused or type(state) ~= "table" or state.isSub == true then return false end
        local wl, wlCnt = Stock.parseProxyWhitelist(Settings.ProxyWhitelist)
        if wlCnt == 0 or U.onCooldown("ProxyBuyer", 1.5) then return false end

        local _, rawMarket = Stock.getMarketData(false)
        if type(rawMarket) ~= "table" or next(rawMarket) == nil then return false end

        local cid = U.getCid(state)
        local fee = tonumber(GameConfig.SHARE_FEE) or 0.0025
        local alloc = math.clamp(U.roundStep(tonumber(Settings.ProxyAllocPct) or 0.80, 0.05), 0.10, 1.00)
        local safeCash, budget = computeBudget(state, alloc)
        if budget < 100 or safeCash < 100 then return false end

        local matches = {}
        for _, v in pairs(rawMarket) do
            if type(v) == "table" and v.kind ~= "npc" and v.unlisted ~= true then
                local buyKey = (v.key ~= nil and v.key ~= "") and v.key or v.id
                local keyStr = (buyKey ~= nil) and tostring(buyKey) or ""
                local price = tonumber(v.price) or 0
                local retryKey = "ProxyBuyRetry_" .. keyStr
                if keyStr ~= "" and price > 0 and U.isCooldownReady(retryKey) then
                    if not Stock.isSelfMarketEntry(v, state) and Stock.entryMatchesWhitelist(v, wl) then
                        local avail = Stock.getFloatLeft(v)
                        local minOrder = Stock.getMinOrderCash(price, true)
                        local floatPct = tonumber(v.float) or 0
                        if avail ~= nil and avail < 1 then
                            U.setCooldown(retryKey, 20)
                        elseif math.min(budget, safeCash) < minOrder then
                            U.setCooldown(retryKey, 15)
                        else
                            local hasActiveFloat = (avail ~= nil and avail >= 1) or (floatPct > 0 and floatPct <= 1)
                            table.insert(matches, {
                                key = buyKey, keyStr = keyStr,
                                sym = tostring(v.sym or v.name or keyStr),
                                price = price, minOrder = minOrder,
                                avail = (avail and avail >= 1) and avail or nil,
                                hasActiveFloat = hasActiveFloat,
                            })
                        end
                    end
                end
            end
        end
        if #matches == 0 then return false end

        table.sort(matches, function(a, b)
            if a.hasActiveFloat ~= b.hasActiveFloat then return a.hasActiveFloat end
            return a.price < b.price
        end)

        local rem, boughtAny, prevTime = math.min(budget, safeCash), false, Runtime.LastStateTime
        for i, t in ipairs(matches) do
            if Runtime.BotPaused or not Runtime.Alive or rem < t.minOrder then break end
            local maxCash = t.avail and math.floor((t.avail * t.price) / math.max(0.01, 1 - fee)) or rem
            if maxCash < t.minOrder and t.avail and t.avail >= 1 then
                U.setCooldown("ProxyBuyRetry_" .. t.keyStr, 30)
            else
                local slice = math.max(t.minOrder, math.floor(rem / (#matches - i + 1)))
                local spend = math.floor(math.min(rem, slice, maxCash))
                if spend >= t.minOrder then
                    local ok, r2, r3, r4, tryAmt = false, nil, nil, nil, spend
                    for attempt = 1, 10 do
                        ok, r2, r3, r4 = U.safeInvoke("BuyShares", t.key, tryAmt)
                        if ok == true then break end
                        if attempt < 10 and tryAmt > t.minOrder and isFloatErr(r2) then
                            local nxt = math.max(t.minOrder, math.floor(tryAmt * 0.5))
                            if nxt == tryAmt then break end
                            tryAmt = nxt; task.wait(0.05)
                        else break end
                    end
                    if ok == true then
                        boughtAny = true
                        local used = tonumber(r3) or tonumber(r4) or tryAmt
                        U.trackSpend(state, used, false)
                        rem = math.max(0, rem - used)
                        if t.avail and tryAmt >= maxCash then U.setCooldown("ProxyBuyRetry_" .. t.keyStr, 12) end
                        U.setBotActivity(string.format("Snipe Proxy %s (%s @ %s)", t.sym, U.formatMoney(used), U.formatSharePrice(t.price)))
                        U.pushLog(string.format("PROXY BORONG %s (%s) @ %s [HOLD]", t.sym, U.formatMoney(used), U.formatSharePrice(t.price)))
                        task.wait(0.10)
                    else
                        U.setCooldown("ProxyBuyRetry_" .. t.keyStr, 35)
                        if U.isCooldownReady("ProxyBuyErr_" .. t.keyStr) then
                            U.setCooldown("ProxyBuyErr_" .. t.keyStr, 60)
                            if r2 then U.pushLog(string.format("Proxy %s wait: %s", t.sym, tostring(r2))) end
                        end
                    end
                end
            end
        end
        if boughtAny then
            local upd = U.waitForStateUpdate(prevTime, 0.55, cid)
            if not Runtime.IsCyclingSubs then
                Stock.refreshMonitorUI(upd or state, Runtime.CachedMarket)
                if type(Stock.refreshProxyPicker) == "function" then pcall(Stock.refreshProxyPicker, false, false) end
            end
        end
        return boughtAny
    end
end

-- ==========================================
-- V5.4 EXACT PageGroup SUBSIDIARIES ENGINE (+ 7x ∞ ORACLE BANKROLL + KITE-SAFE MINSEED)
-- ==========================================
do
    local SUB_INF_TARGET_BANKROLL = 750000000000 -- $750B per Sub utk sapu 100% 10 saham NPC serentak
    local SUB_INF_SWEEP_FLOOR     = 850000000000 -- Hanya tarik profit di atas $850B balik ke Main

    local function getAvailAcq(state)
        local list = {}
        if type(state.acquisitions) == "table" and #state.acquisitions > 0 then
            for _, a in ipairs(state.acquisitions) do
                if type(a) == "table" and a.id ~= nil and a.owned ~= true and a.locked ~= true then
                    local cost = tonumber(a.price) or tonumber(a.cost) or 0
                    if cost > 0 then table.insert(list, { id = tostring(a.id), name = tostring(a.name or a.id), cost = cost, estProfit = tonumber(a.estProfit) or 0 }) end
                end
            end
        else
            local worth, owned = LogicHelper.getUnlockWorth(state), {}
            if type(state.group) == "table" and type(state.group.companies) == "table" then
                for _, c in ipairs(state.group.companies) do
                    if type(c) == "table" and type(c.name) == "string" then owned[string.lower(c.name)] = true end
                end
            end
            local prem, upgM = (GameConfig.ACQUISITION_PREMIUM or 1.2) + (GameConfig.ACQUISITION_CAPITAL or 0.05), GameConfig.UPGRADE_COST or 0.5
            for _, d in ipairs(GameConfig.ACQUISITIONS or FallbackConfig.ACQUISITIONS) do
                if worth >= (tonumber(d.unlock) or 0) and not owned[string.lower(tostring(d.name or ""))] then
                    local tot = 0
                    for _, u in ipairs(type(d.units) == "table" and d.units or {}) do
                        local td = U.getUnitKindDef(u.kind) and U.getUnitKindDef(u.kind).tiers[u.tier or 1]
                        if td and td.cost then tot = tot + (td.cost * (1 + math.max(0, (u.level or 1) - 1) * upgM) * (u.count or 1)) end
                    end
                    local price = (tot > 0) and math.floor(tot * prem) or math.floor((tonumber(d.unlock) or 500000) * 1.25)
                    table.insert(list, { id = tostring(d.id), name = tostring(d.name or d.id), cost = price, estProfit = 0 })
                end
            end
        end
        table.sort(list, function(a, b) return (a.cost ~= b.cost) and (a.cost > b.cost) or (a.estProfit > b.estProfit) end)
        return list
    end

    local function nextGroupName(state)
        local used = {}
        if type(state) == "table" then
            if type(state.name) == "string" then used[string.lower((state.name:gsub("^%s+", ""):gsub("%s+$", "")))] = true end
            if type(state.group) == "table" and type(state.group.companies) == "table" then
                for _, c in ipairs(state.group.companies) do
                    if type(c) == "table" and type(c.name) == "string" then used[string.lower((c.name:gsub("^%s+", ""):gsub("%s+$", "")))] = true end
                end
            end
        end
        local sIdx = math.clamp(tonumber(Runtime.GroupNameIdx) or 1, 1, 26)
        for off = 0, 25 do
            local idx = ((sIdx - 1 + off) % 26) + 1
            local cand = "Group " .. string.char(64 + idx)
            if not used[string.lower(cand)] then return cand, idx end
        end
        return "Group A", 1
    end

    local function transferCash(fromId, toId, amt)
        amt = math.floor(tonumber(amt) or 0)
        if amt < 1000 or not fromId or not toId or tostring(fromId) == tostring(toId) then return false, "Invalid", 0 end
        local ok, err, moved = U.safeInvoke("TransferCash", tostring(fromId), tostring(toId), amt)
        if ok == true then return true, nil, tonumber(moved) or amt end
        return false, err, 0
    end

    local function pairCost(t)
        local fd, sd = U.getUnitKindDef("factory"), U.getUnitKindDef("store")
        return ((fd and fd.tiers[t] and tonumber(fd.tiers[t].cost)) or 0) + ((sd and sd.tiers[t] and tonumber(sd.tiers[t].cost)) or 0)
    end

    function Auto.tryFoundSubsidiary(state, spendable)
        if Runtime.BotPaused then return false, "Paused" end
        local grp = type(state.group) == "table" and state.group or {}
        local minSeed = math.max(100000, tonumber(grp.minSeed) or tonumber(GameConfig.SUB_MIN_SEED) or 100000)
        local hasHold = type(state.passes) == "table" and state.passes.holding == true
        local fee = (grp.fee ~= nil) and math.max(0, tonumber(grp.fee) or 0) or (hasHold and 0 or (tonumber(GameConfig.SUB_FEE) or 25000))
        if spendable < (minSeed + fee) then return false, "Cash kurang (" .. U.formatMoney(minSeed + fee) .. ")" end

        -- Pakai minSeed saat Kiting Blitz / Mega-IPO Hold / menabung Empire agar tidak menyedot 25% kas blitz
        local seed = minSeed
        if not Runtime.KiteActive and not (Runtime.MainNeedsEmpireCash and Settings.AutoMegaproject) and not (type(Kite.isHoldingForMegaIPO) == "function" and Kite.isHoldingForMegaIPO(state)) then
            local highT = LogicHelper.getHighestUnlockedTier("factory", LogicHelper.getUnlockWorth(state))
            local cap = math.max(25000000, pairCost(highT) * 8)
            seed = math.floor(math.min(spendable - fee, math.max(minSeed, math.min(spendable * 0.25, cap))))
        end

        local totalCost = seed + fee
        local subName, nIdx = nextGroupName(state)
        local logos = (type(GameConfig.LOGOS) == "table" and #GameConfig.LOGOS > 0) and GameConfig.LOGOS or FallbackConfig.LOGOS
        local logo = logos[((nIdx - 1) % #logos) + 1]
        local color = ((nIdx - 1) % ((type(GameConfig.BRAND_COLORS) == "table" and #GameConfig.BRAND_COLORS > 0) and #GameConfig.BRAND_COLORS or 6)) + 1

        local prevTime = Runtime.LastStateTime
        U.setBotActivity(string.format("Mendirikan Sub %s (HQ ME 15%% · %s)...", subName, U.formatMoney(totalCost)))
        local ok, err, newId = U.safeInvoke("FoundSubsidiary", subName, "ME", logo, color, seed)
        if ok == true then
            U.trackSpend(state, totalCost, true)
            Runtime.GroupNameIdx = (nIdx % 26) + 1
            Runtime.SubCreatedAt[string.lower(subName)] = os.clock()
            Runtime.Cooldowns["CycleSubs"] = 0
            U.pushLog(string.format("Founded Sub (ME 15%%): %s (%s)", subName, U.formatMoney(totalCost)))
            U.waitForStateUpdate(prevTime, 0.55)
            return true, newId or subName
        end
        return false, err
    end

    function Auto.sweepMaxedSubCash(subState, mainId, snap)
        if type(subState) ~= "table" or Runtime.BotPaused or subState.isSub ~= true or not Settings.AutoFundSubs then return false end
        if Settings.SubFundMode ~= "MaxedOverflow" and Settings.SubFundMode ~= "Aggressive" then return false end
        snap = snap or LogicHelper.buildCompanySnapshot(subState)
        if not snap.isFullyMaxed then return false end

        local subId = U.getCid(subState)
        if not mainId or mainId == "" or mainId == subId or U.onCooldown("SweepSub_" .. subId, 12) then return false end

        local keepFloor = 0
        if LogicHelper.isGroupInfSweepReady(subState) then
            keepFloor = SUB_INF_SWEEP_FLOOR
        end

        if type(subState.group) == "table" and type(subState.group.companies) == "table" then
            local grpWorth = math.max(tonumber(subState.groupWorth) or 0, tonumber(subState.group.worth) or 0)
            local synKeep = grpWorth * ((tonumber(BoardroomConfig.SYNERGY_KEEP) or 0.02) * 1.10)
            for _, c in ipairs(subState.group.companies) do
                if type(c) == "table" and tostring(c.id) == subId and type(c.bought) == "table" and (c.bought.active == true or c.bought.syn == true) then
                    local nonCashWorth = math.max(0, (tonumber(c.netWorth) or 0) - (tonumber(c.cash) or 0))
                    if nonCashWorth < synKeep then keepFloor = math.max(keepFloor, synKeep - nonCashWorth) end
                    break
                end
            end
        end

        local sendAmt = math.floor((U.getSpendableCash(subState, false) - LogicHelper.getDebtAmount(subState) - keepFloor) * 0.95)
        if sendAmt < 15000 then return false end

        local ok, err, moved = transferCash(subId, mainId, sendAmt)
        if ok then
            U.trackSpend(subState, moved, false)
            local tag = (Runtime.MainNeedsEmpireCash and Settings.AutoMegaproject) and "Empire" or "Overflow"
            U.setBotActivity(string.format("Tarik %s %s -> Main (%s)", tag, tostring(subState.name or subId), U.formatMoney(moved)))
            U.pushLog(string.format("[%s MAXED] %s %s -> Main", tostring(subState.name or subId), tag, U.formatMoney(moved)))
            return true
        end
        U.setCooldown("SweepSub_" .. subId, 40)
        if U.isCooldownReady("SweepErrLog") and err then
            U.setCooldown("SweepErrLog", 120); U.pushLog("Sub Overflow wait: " .. tostring(err))
        end
        return false
    end

    function Auto.autoFundSubsidiaries(state, isManual)
        if type(state) ~= "table" or Runtime.BotPaused or state.isSub == true then return 0 end
        local grp = state.group
        if type(grp) ~= "table" or type(grp.companies) ~= "table" or #grp.companies <= 1 then return 0 end
        if not isManual and U.onCooldown("AutoFundSub", 5) then return 0 end

        local mainId = tostring(state.companyId or grp.active or "main")
        for _, c in ipairs(grp.companies) do if type(c) == "table" and c.isMain == true and c.id then mainId = tostring(c.id); break end end

        local mainMaxed = LogicHelper.buildCompanySnapshot(state).isFullyMaxed
        local spendMain = U.getSpendableCash(state, true)
        local grpWorth = math.max(tonumber(state.groupWorth) or 0, tonumber(grp.worth) or 0)
        local synKeepTarget = math.ceil(grpWorth * ((tonumber(BoardroomConfig.SYNERGY_KEEP) or 0.02) * 1.12))
        local inf7x = LogicHelper.isGroupInfSweepReady(state)
        local mode, now, sent = isManual and "Aggressive" or (Settings.SubFundMode or "MaxedOverflow"), os.clock(), 0

        if mode == "MaxedOverflow" or mode == "Aggressive" then
            local needCash = (not mainMaxed) or (Runtime.MainNeedsEmpireCash and Settings.AutoMegaproject)
            if not needCash then
                for _, c in ipairs(grp.companies) do
                    if type(c) == "table" and c.id and c.isMain ~= true then
                        local t = Runtime.SubTelemetry[tostring(c.id)]
                        if not t or not t.isFullyMaxed then needCash = true; break end
                    end
                end
            end
            if needCash or inf7x then
                for _, c in ipairs(grp.companies) do
                    if Runtime.BotPaused or not Runtime.Alive then break end
                    if type(c) == "table" and c.id and c.isMain ~= true then
                        local sid, t = tostring(c.id), Runtime.SubTelemetry[tostring(c.id)]
                        local lc, ld = tonumber(c.cash) or 0, math.max(0, tonumber(c.debt) or 0)
                        local isSyn = (type(c.bought) == "table" and (c.bought.active == true or c.bought.syn == true))
                        local keepFloor = inf7x and SUB_INF_SWEEP_FLOOR or 0
                        if isSyn then
                            local nonCash = math.max(0, (tonumber(c.netWorth) or 0) - lc)
                            if nonCash < synKeepTarget then keepFloor = math.max(keepFloor, synKeepTarget - nonCash) end
                        end
                        if t and t.isFullyMaxed and (tonumber(c.building) or 0) == 0 and lc >= 25000 and (isManual or U.isCooldownReady("SweepSub_" .. sid)) then
                            local pull = math.floor((lc - (lc * Settings.ReservePct) - ld - keepFloor) * 0.95)
                            if pull >= 15000 then
                                local ok, _, moved = transferCash(sid, mainId, pull)
                                if ok then
                                    U.setCooldown("SweepSub_" .. sid, 12)
                                    spendMain = spendMain + moved
                                    t.cash = math.max(0, lc - moved)
                                    U.pushLog(string.format("[%s MAXED] Tarik %s -> Main", tostring(c.name or sid), U.formatMoney(moved)))
                                    task.wait(0.12)
                                end
                            end
                        end
                    end
                end
            end
        end

        if spendMain < 2000 then
            if isManual then U.pushLog("Kirim Duit: Spendable cash Main terlalu kecil") end
            return sent
        end

        local empireHold = (not isManual) and Runtime.MainNeedsEmpireCash and Settings.AutoMegaproject
        local highFacT = LogicHelper.getHighestUnlockedTier("factory", LogicHelper.getUnlockWorth(state))
        local effPct = isManual and math.max(0.50, math.clamp(tonumber(Settings.SubFundPct) or 0.50, 0.05, 1.00))
            or ((mainMaxed and (mode == "MaxedOverflow" or mode == "Aggressive")) and 1.00
            or ((not mainMaxed and mode == "MaxedOverflow") and 0.35 or math.clamp(tonumber(Settings.SubFundPct) or 0.35, 0.05, 1.00)))
        local fundBudget = math.floor(spendMain * effPct)
        local inf7xPool = (inf7x and spendMain > 2e12) and math.floor(spendMain - 1.5e12) or 0
        local cands = {}

        for _, c in ipairs(grp.companies) do
            if type(c) == "table" and c.id and c.isMain ~= true then
                local sid, sName = tostring(c.id), tostring(c.name or c.id)
                local t = Runtime.SubTelemetry[sid]
                local fresh = (t ~= nil) and ((now - (t.updatedAt or 0)) <= 120)
                local sCash = tonumber(c.cash) or (t and t.cash) or 0
                local sDebt = tonumber(c.debt) or (t and t.debt) or 0
                local sWorth = tonumber(c.netWorth) or (t and t.netWorth) or 0
                local sProf = tonumber(c.profit) or (t and t.profit) or 0
                local sUnits = tonumber(c.units) or (t and t.totalUnits) or 0
                local sPen = (fresh and t.penalty) or 0
                local sMaxT = (fresh and t.maxOwnedTier) or 0
                local sMaxed = (fresh and t.isFullyMaxed == true and (tonumber(c.building) or 0) == 0)
                local sMaxNeed = (fresh and tonumber(t.estMaxOutCost)) or 0
                local sStockVal = (fresh and tonumber(t.npcStockVal)) or 0
                local badDebt = (sDebt > 0) and (not Settings.AutoTakeLoan or sProf < 0)
                local synPaused = (type(c.bought) == "table" and c.bought.syn == true and c.bought.active ~= true)
                local prio, need, reason = 0, 0, ""

                local kiteShieldNeed = (Settings.AutoDebtKite and sDebt > 0) and math.floor(sDebt * math.clamp(tonumber(Settings.KiteShellCushionPct) or 0.015, 0.005, 0.05)) or 0

                if sCash < 0 or (kiteShieldNeed > 0 and sCash < (kiteShieldNeed * 0.5)) or badDebt or sPen > 0 then
                    prio, need, reason = 100, math.max(0, -sCash) + math.max(0, kiteShieldNeed - sCash) + (badDebt and not Settings.AutoDebtKite and sDebt or 0) + math.max(30000, sPen * 2), "rescue/shield"
                elseif synPaused and synKeepTarget > sWorth then
                    prio, need, reason = 95, math.max(20000, synKeepTarget - sWorth), "revive +5% synergy"
                elseif not empireHold and sMaxed and inf7x and Settings.AutoStocks and Settings.SubAutoStocks and inf7xPool >= 1e9 then
                    -- 7x Parallel ∞ Sweep: bekali tiap Sub maxed modal $750B agar 7 perusahaan putar Oracle serentak!
                    local curWarChest = sCash + sStockVal
                    if curWarChest < (SUB_INF_TARGET_BANKROLL * 0.85) then
                        prio, need, reason = 75, math.floor(SUB_INF_TARGET_BANKROLL - curWarChest), "7x ∞ Oracle modal"
                    end
                elseif not empireHold and not sMaxed then
                    if mode == "KeepHealthy" then
                        local ms = math.max(50000, pairCost(math.max(1, math.min(2, sMaxT))))
                        if sCash < ms then prio, need, reason = 50, ms - sCash, "modal kerja" end
                    elseif mode == "MaxedOverflow" and mainMaxed then
                        local cap = (sMaxNeed > 0) and math.min(sMaxNeed, pairCost(highFacT) * 12) or (pairCost(highFacT) * 6)
                        if cap > sCash then prio, need, reason = 85 - math.min(40, sMaxT * 5) - math.min(20, math.floor(sUnits / 4)), cap - sCash, "overflow mentok" end
                    elseif mode == "MaxedOverflow" then
                        local kT = math.min(highFacT, math.max(3, sMaxT + 1))
                        local tKick = pairCost(kT) * 2.5
                        if sMaxNeed > 0 then tKick = math.min(tKick, sMaxNeed) end
                        if sCash < tKick * 0.80 and sCash < spendMain * 0.45 then
                            prio, need, reason = 65 - math.min(35, sMaxT * 5) - math.min(15, math.floor(sUnits / 5)), tKick - sCash, "kickstart T" .. tostring(kT)
                        end
                    else
                        local tCost = 0
                        if fresh and t.savingCost and t.savingCost > 0 then
                            tCost, reason = t.savingCost * 3.0, "boost T" .. tostring(t.savingTier or (sMaxT + 1))
                        else
                            local scanMax = (mode == "Aggressive") and highFacT or math.min(highFacT, math.max(3, sMaxT + 1))
                            for ti = scanMax, 1, -1 do
                                local pc = pairCost(ti)
                                if pc > 0 and pc <= (fundBudget + sCash) then tCost, reason = pc * 2.0, "pair T" .. tostring(ti); break end
                            end
                            if tCost <= 0 then tCost, reason = pairCost(1) * 2.5, "modal awal" end
                        end
                        if sMaxNeed > 0 then tCost = math.min(tCost, sMaxNeed) end
                        if sCash < tCost * 0.90 then prio, need = 60 - math.min(40, sMaxT * 5) - math.min(15, math.floor(sUnits / 5)), tCost - sCash end
                    end
                end
                if need >= ((prio >= 95) and 2000 or 15000) then
                    table.insert(cands, { id = sid, name = sName, prio = prio, need = need, reason = reason, sCash = sCash, isInf7x = (reason == "7x ∞ Oracle modal") })
                end
            end
        end

        if #cands == 0 then
            if isManual then U.pushLog("Semua subsidiari sudah mentok / cukup modal!") end
            return sent
        end
        table.sort(cands, function(a, b) return (a.prio ~= b.prio) and (a.prio > b.prio) or (a.sCash < b.sCash) end)

        local remBud, rescBud = fundBudget, spendMain
        for i, tgt in ipairs(cands) do
            if Runtime.BotPaused or not Runtime.Alive then break end
            local isUrgentFund = tgt.prio >= 95
            local pool = isUrgentFund and rescBud or (tgt.isInf7x and math.min(inf7xPool, remBud) or remBud)
            local minT = isUrgentFund and 1000 or 15000
            if pool >= minT then
                local share = (isUrgentFund or tgt.isInf7x) and tgt.need or math.max(15000, math.floor(pool / (#cands - i + 1)))
                local amt = math.floor(math.min((isManual or mainMaxed or isUrgentFund or tgt.isInf7x) and tgt.need or math.min(tgt.need, share), pool))
                if amt >= minT then
                    local ok, err, moved = transferCash(mainId, tgt.id, amt)
                    if ok then
                        rescBud, remBud = math.max(0, rescBud - moved), math.max(0, remBud - moved)
                        if tgt.isInf7x then inf7xPool = math.max(0, inf7xPool - moved) end
                        U.trackSpend(state, moved, true)
                        sent = sent + 1
                        if Runtime.SubTelemetry[tgt.id] then Runtime.SubTelemetry[tgt.id].cash = (Runtime.SubTelemetry[tgt.id].cash or 0) + moved end
                        U.setBotActivity(string.format("Transfer %s Main -> %s (%s)", U.formatMoney(moved), tgt.name, tgt.reason))
                        U.pushLog(string.format("Kirim %s -> %s (%s)", U.formatMoney(moved), tgt.name, tgt.reason))
                        task.wait(0.12)
                    else
                        U.setCooldown("AutoFundSub", 20)
                        if isManual and err then U.pushLog("Kirim Duit err: " .. tostring(err)) end
                        break
                    end
                end
            end
        end
        return sent
    end

    function Auto.manualFundAllSubs()
        local st = Runtime.LatestState
        if type(st) ~= "table" or st.isSub == true then U.pushLog("Switch ke Main Company dulu untuk kirim duit ke Sub!"); return end
        Auto.autoFundSubsidiaries(st, true)
    end

    function Auto.autoBuySubsidiary(state)
        if type(state) ~= "table" or Runtime.BotPaused or state.isSub == true or type(state.group) ~= "table" then return end
        local slots, used = tonumber(state.group.slots) or 0, tonumber(state.group.used) or 0
        if slots <= 0 or used >= slots then return end

        local holdMega = (type(Kite.isHoldingForMegaIPO) == "function") and Kite.isHoldingForMegaIPO(state)
        if not holdMega and Settings.AutoSynergyDeals and type(Auto.hasQualifyingSynergyDeal) == "function" and Auto.hasQualifyingSynergyDeal(state) then
            return
        end

        local spendable = U.getSpendableCash(state, true)
        if spendable <= 0 or not U.isCooldownReady("AutoBuySub") then return end

        local function tryFoundNow()
            local ok, msg = Auto.tryFoundSubsidiary(state, spendable)
            if ok then
                U.setCooldown("AutoBuySub", 5)
            elseif msg and not tostring(msg):find("Cash kurang") then
                U.setCooldown("AutoBuySub", 15)
                U.pushLog("FoundSub err: " .. tostring(msg))
            end
        end

        if Settings.SubBuyMode == "FoundOnly" or holdMega then
            tryFoundNow()
            return
        end

        local acqCap = (Runtime.MainNeedsEmpireCash and Settings.AutoMegaproject) and (spendable * 0.40) or spendable
        for _, acq in ipairs(getAvailAcq(state)) do
            if acq.cost <= acqCap then
                U.setCooldown("AutoBuySub", 5)
                local prevTime = Runtime.LastStateTime
                U.setBotActivity(string.format("Akuisisi %s (%s)...", acq.name, U.formatMoney(acq.cost)))
                local ok, err = U.safeInvoke("Acquire", acq.id)
                if ok == true then
                    U.trackSpend(state, acq.cost, true)
                    Runtime.SubCreatedAt[string.lower(acq.name)] = os.clock()
                    Runtime.Cooldowns["CycleSubs"] = 0
                    U.pushLog(string.format("Acquired Sub: %s (%s)", acq.name, U.formatMoney(acq.cost)))
                    U.waitForStateUpdate(prevTime, 0.55)
                else
                    U.setCooldown("AutoBuySub", 20)
                    if err then U.pushLog("Acquire err: " .. tostring(err)) end
                end
                return
            end
        end

        if Settings.SubBuyMode == "AcquireAndFound" then
            tryFoundNow()
        end
    end

    function Auto.autoFlipSubsidiaries(state)
        if not Settings.AutoFlipSubs or Runtime.BotPaused or type(state) ~= "table" or state.isSub == true then return false end
        local grp = state.group
        if type(grp) ~= "table" or type(grp.companies) ~= "table" then return false end
        if U.onCooldown("AutoFlipSub", 25) then return false end

        local minTicks = tonumber(BoardroomConfig.PREMIUM_AFTER) or 60
        local bestFlip = nil
        for _, c in ipairs(grp.companies) do
            if type(c) == "table" and c.id and c.isMain ~= true then
                local isSyn = (type(c.bought) == "table" and (c.bought.active == true or c.bought.syn == true))
                local isListed = (state.listed ~= nil and tostring(state.listed) == tostring(c.id))
                if not isSyn and not isListed then
                    local ticks = tonumber(c.ticks) or 0
                    local ready = (c.saleReady == true) or (ticks >= minTicks)
                    local worth = tonumber(c.netWorth) or 0
                    local sale = tonumber(c.sale) or 0
                    local prem = tonumber(c.premium) or 0
                    if ready and prem > 0 and worth > 0 and sale >= (worth * 1.12) then
                        local gain = sale - worth
                        if not bestFlip or gain > bestFlip.gain then
                            bestFlip = { id = tostring(c.id), name = tostring(c.name or c.id), sale = sale, prem = prem, worth = worth, gain = gain }
                        end
                    end
                end
            end
        end
        if not bestFlip then return false end

        local prevTime = Runtime.LastStateTime
        U.setBotActivity(string.format("Sub Flip: Jual %s (+%s Premium)...", bestFlip.name, U.formatMoney(bestFlip.prem)))
        local ok, err, proc = U.safeInvoke("SellSubsidiary", bestFlip.id)
        if ok == true then
            Runtime.SubLossStreak[bestFlip.id], Runtime.SubLossLastTick[bestFlip.id], Runtime.SubTelemetry[bestFlip.id] = nil, nil, nil
            Runtime.LastGradualRepayTick[bestFlip.id], Runtime.DebtHighWaterLimit[bestFlip.id], Runtime.StockState[bestFlip.id] = nil, nil, nil
            Runtime.Cooldowns["AutoBuySub"] = 0
            local got = tonumber(proc) or bestFlip.sale
            U.pushLog(string.format("💸 SUB FLIP +%s: %s laku %s (Prem %s)", U.formatMoney(bestFlip.gain), bestFlip.name, U.formatMoney(got), U.formatMoney(bestFlip.prem)))
            U.waitForStateUpdate(prevTime, 0.70)
            return true
        end
        U.setCooldown("AutoFlipSub", 45)
        if err then U.pushLog("Sub Flip wait: " .. tostring(err)) end
        return false
    end

    function Auto.autoSellSubsidiary(state)
        if type(state) ~= "table" or Runtime.BotPaused or state.isSub == true or type(state.group) ~= "table" or type(state.group.companies) ~= "table" then return end
        local subs = {}
        for _, c in ipairs(state.group.companies) do
            local isSynergySub = (type(c) == "table" and type(c.bought) == "table" and (c.bought.active == true or c.bought.syn == true))
            if type(c) == "table" and c.id and c.isMain ~= true and not isSynergySub
                and (state.listed == nil or tostring(state.listed) ~= tostring(c.id)) then
                table.insert(subs, {
                    id = tostring(c.id), name = tostring(c.name or c.id),
                    worth = tonumber(c.netWorth) or 0, profit = tonumber(c.profit) or 0,
                    sale = tonumber(c.sale) or ((tonumber(c.netWorth) or 0) * (GameConfig.RESALE or 0.7)),
                })
            end
        end
        if #subs == 0 or U.onCooldown("AutoSellSub", 15) then return end

        local now, curTick, target, reason = os.clock(), tonumber(state.tick) or 0, nil, nil
        if Settings.SubSellMode == "Losing" or Settings.SubSellMode == "Both" then
            local worst = nil
            for _, s in ipairs(subs) do
                if s.profit < 0 then
                    if Runtime.SubLossLastTick[s.id] ~= curTick then
                        Runtime.SubLossLastTick[s.id] = curTick
                        Runtime.SubLossStreak[s.id] = (Runtime.SubLossStreak[s.id] or 0) + 1
                    end
                    if (now - (Runtime.SubCreatedAt[string.lower(s.name)] or 0)) >= 180 and (Runtime.SubLossStreak[s.id] or 0) >= 6 then
                        if not worst or s.profit < worst.profit then worst = s end
                    end
                else
                    Runtime.SubLossStreak[s.id], Runtime.SubLossLastTick[s.id] = 0, curTick
                end
            end
            if worst then target, reason = worst, "losing " .. U.formatMoney(worst.profit) .. "/tick" end
        end

        if not target and (Settings.SubSellMode == "UpgradeSlot" or Settings.SubSellMode == "Both")
            and Settings.AutoBuySubs and Settings.SubBuyMode ~= "FoundOnly" then
            local slots, used = tonumber(state.group.slots) or 0, tonumber(state.group.used) or #subs
            if slots > 0 and used >= slots then
                table.sort(subs, function(a, b) return (a.worth ~= b.worth) and (a.worth < b.worth) or (a.profit < b.profit) end)
                local weak, bestAcq = subs[1], getAvailAcq(state)[1]
                if weak and bestAcq and (now - (Runtime.SubCreatedAt[string.lower(weak.name)] or 0)) >= 120 then
                    if bestAcq.cost >= math.max(weak.worth * 2.0, 1000000) and (U.getSpendableCash(state, true) + weak.sale) >= bestAcq.cost then
                        target, reason = weak, "upgrade -> " .. bestAcq.name
                    end
                end
            end
        end
        if not target then return end

        local ok, err, proc = U.safeInvoke("SellSubsidiary", target.id)
        if ok == true then
            Runtime.SubLossStreak[target.id], Runtime.SubLossLastTick[target.id], Runtime.SubTelemetry[target.id] = nil, nil, nil
            Runtime.LastGradualRepayTick[target.id], Runtime.DebtHighWaterLimit[target.id], Runtime.StockState[target.id] = nil, nil, nil
            U.pushLog(string.format("Sold Sub: %s (%s%s)", target.name, tostring(reason), (tonumber(proc) and tonumber(proc) > 0) and (" · +" .. U.formatMoney(proc)) or ""))
            Runtime.Cooldowns["AutoBuySub"] = 0
        else
            U.setCooldown("AutoSellSub", 30)
            if err then U.pushLog("SellSub err: " .. tostring(err)) end
        end
    end

    local function scopedState(tid, fb)
        local c = Runtime.LatestState
        return (type(c) == "table" and tostring(c.companyId) == tid) and c or fb
    end

    local function waitCompanyState(tid)
        local w = 0
        while Runtime.Alive and w < 0.70 do
            local c = Runtime.LatestState
            if type(c) == "table" and tostring(c.companyId) == tid then return c end
            task.wait(0.08); w = w + 0.08
        end
        local f = U.safeInvoke("GetState")
        if type(f) == "table" and tostring(f.companyId) == tid then
            Runtime.LatestState, Runtime.LastStateTime, Runtime.LocalSpentCash, Runtime.LocalSpentCid = f, os.clock(), 0, tid
            if f.isSub ~= true then Runtime.LocalSpentMain = 0 end
            return f
        end
        return nil
    end

    function Auto.cycleCompanies(state)
        if Runtime.BotPaused or Runtime.KiteActive then return end
        local grp = state.group
        if type(grp) ~= "table" or type(grp.companies) ~= "table" or #grp.companies <= 1 then return end

        local now = os.clock()
        local inf7x = LogicHelper.isGroupInfSweepReady(state)
        local prices = (Settings.AutoStocks and Settings.SubAutoStocks) and Stock.getMarketPrices(false) or nil
        local hasMarketDip = (prices ~= nil) and Stock.hasMarketDipOpportunity(prices) or false

        local visitList, anyUnmaxed = {}, false
        for _, c in ipairs(grp.companies) do
            if type(c) == "table" and c.id and c.isMain ~= true then
                local tid = tostring(c.id)
                local t = Runtime.SubTelemetry[tid]
                local isSubMaxed = (t ~= nil and t.isFullyMaxed == true and (tonumber(c.building) or 0) == 0)
                local subDebt = tonumber(c.debt) or (t and t.debt) or 0
                local subPen = (t and t.penalty) or 0
                local maintDue = (not t) or ((now - (t.updatedAt or 0)) >= 90)

                if not isSubMaxed then
                    anyUnmaxed = true
                    table.insert(visitList, c)
                elseif subDebt > 0 or subPen > 0 or maintDue then
                    table.insert(visitList, c)
                elseif Settings.AutoStocks and Settings.SubAutoStocks and ((t and (t.npcStockVal or 0) > 0) or hasMarketDip) then
                    table.insert(visitList, c)
                end
            end
        end

        if #visitList == 0 then
            if Settings.AutoFundSubs then
                local ms = U.getFreshState()
                if ms and ms.isSub ~= true then pcall(Auto.autoFundSubsidiaries, ms, false) end
            end
            return
        end

        if U.onCooldown("CycleSubs", anyUnmaxed and 6 or (inf7x and 8 or 14)) then return end

        local origId = tostring(grp.active or state.companyId or "")
        if origId == "" then return end
        local mainId = origId
        for _, c in ipairs(grp.companies) do if type(c) == "table" and c.isMain == true and c.id then mainId = tostring(c.id); break end end

        if state.isSub ~= true then LogicHelper.buildCompanySnapshot(state) end

        Runtime.IsCyclingSubs = true
        local totalVisit = #visitList
        pcall(function()
            for idx, c in ipairs(visitList) do
                if not Runtime.Alive or Runtime.BotPaused or not Settings.AutoCycleSubs then break end
                local tid = tostring(c.id)
                if tid ~= origId then
                    local sName = tostring(c.name or tid)
                    U.setBotActivity(string.format("Cycle Sub (%d/%d): %s...", idx, totalVisit, sName))
                    if U.safeInvoke("SwitchCompany", tid) == true then
                        local st = waitCompanyState(tid)
                        if type(st) == "table" and tostring(st.companyId) == tid and not Runtime.BotPaused then
                            LogicHelper.recordSubTelemetry(st)
                            if Settings.AutoRepayLoan then pcall(Auto.repayLoan, st)
                            elseif Settings.SmartGradualRepay then pcall(Auto.smartGradualRepay, st) end
                            st = scopedState(tid, st)
                            if Settings.AutoTakeLoan and not Settings.AutoRepayLoan then pcall(Auto.autoTakeLoan, st, false) end
                            st = scopedState(tid, st)
                            if Settings.AutoContracts then pcall(Auto.acceptContracts, st) end
                            st = scopedState(tid, st)
                            if Settings.AutoPricing then pcall(Auto.optimizeStorePrices, st) end
                            st = scopedState(tid, st)
                            if Settings.AutoPropertyArbitrage then pcall(Auto.runPropertyArbitrage, st) end
                            st = scopedState(tid, st)
                            if Settings.AutoStocks and Settings.SubAutoStocks then pcall(Stock.runTrader, st, false) end
                            st = scopedState(tid, st)
                            if Settings.AutoBuild then pcall(Auto.autoBuild, st) end
                            st = scopedState(tid, st)
                            if Settings.AutoUpgrade then pcall(Auto.upgradeUnits, st) end
                            st = scopedState(tid, st)
                            local fSnap = LogicHelper.buildCompanySnapshot(st)
                            if fSnap.isFullyMaxed and Settings.AutoFundSubs then pcall(Auto.sweepMaxedSubCash, st, mainId, fSnap) end
                            LogicHelper.recordSubTelemetry(scopedState(tid, st))
                        end
                        task.wait(0.10)
                    end
                end
            end
        end)

        if Runtime.Alive then
            local retId = (mainId ~= "") and mainId or origId
            for _ = 1, 3 do
                local cur = Runtime.LatestState
                if type(cur) == "table" and tostring(cur.companyId) == retId then break end
                pcall(U.safeInvoke, "SwitchCompany", retId)
                local bs = waitCompanyState(retId)
                if type(bs) == "table" and tostring(bs.companyId) == retId then break end
                task.wait(0.15)
            end
            local ver = U.safeInvoke("GetState")
            if type(ver) == "table" then
                Runtime.LatestState, Runtime.LastStateTime, Runtime.LocalSpentCash, Runtime.LocalSpentCid = ver, os.clock(), 0, U.getCid(ver)
                if ver.isSub ~= true then Runtime.LocalSpentMain = 0 end
            end
        end
        Runtime.IsCyclingSubs = false

        if Runtime.Alive and type(Runtime.LatestState) == "table" and type(Runtime.OnStateRefreshed) == "function" then
            pcall(Runtime.OnStateRefreshed, Runtime.LatestState)
        end
        if Runtime.Alive and not Runtime.BotPaused and Settings.AutoFundSubs then
            local ms = U.getFreshState()
            if ms and ms.isSub ~= true then pcall(Auto.autoFundSubsidiaries, ms, false) end
        end
    end
end

-- ==========================================
-- UI LAWAS BAGIAN A (+ TOMBOL MASTER STOP / START MESIN DI ATAS PANEL)
-- ==========================================
local Theme = {
    Bg = Color3.fromRGB(14, 21, 37),
    Header = Color3.fromRGB(28, 39, 58),
    Card = Color3.fromRGB(23, 34, 54),
    CardDark = Color3.fromRGB(18, 27, 45),
    Border = Color3.fromRGB(64, 82, 108),
    Accent = Color3.fromRGB(48, 114, 246),
    Green = Color3.fromRGB(22, 185, 122),
    Red = Color3.fromRGB(239, 68, 68),
    Gold = Color3.fromRGB(251, 191, 36),
    Text = Color3.fromRGB(248, 250, 252),
    SubText = Color3.fromRGB(214, 224, 238),
    Muted = Color3.fromRGB(178, 193, 212),
}

local UIKit = {
    DEFAULT_W = 520, DEFAULT_H = 472,
    MIN_W = 400, MIN_H = 365,
    MAX_W = 920, MAX_H = 760,
    ActiveDragConns = {},
    TabButtons = {},
    TabPages = {},
    Pages = {},
    refreshDirectorMoodUI = nil,
    refreshProjectionUI = nil,
    syncPresetDropdown = nil,
}

do
    function UIKit.getGuiParent()
        if type(gethui) == "function" then
            local ok, hui = pcall(gethui)
            if ok and hui then return hui end
        end
        if pcall(function() return S.CoreGui.Name end) then return S.CoreGui end
        return LocalPlayer:WaitForChild("PlayerGui")
    end

    function UIKit.mk(cls, props, parent)
        local inst = Instance.new(cls)
        for k, v in pairs(props) do inst[k] = v end
        if parent then inst.Parent = parent end
        return inst
    end

    function UIKit.addCorner(p, r) return UIKit.mk("UICorner", { CornerRadius = UDim.new(0, r or 8) }, p) end
    function UIKit.addStroke(p, col, th) return UIKit.mk("UIStroke", { Color = col or Theme.Border, Thickness = th or 1 }, p) end

    local function trackTempConn(conn)
        if conn then UIKit.ActiveDragConns[conn] = true end
        return conn
    end
    local function dropTempConn(conn)
        if conn then UIKit.ActiveDragConns[conn] = nil; pcall(function() conn:Disconnect() end) end
    end
    function UIKit.dropAllTempConns()
        for c in pairs(UIKit.ActiveDragConns) do pcall(function() c:Disconnect() end) end
        table.clear(UIKit.ActiveDragConns)
    end

    local ScreenGui = UIKit.mk("ScreenGui", {
        Name = "CorporateHub_UI", ResetOnSpawn = false, DisplayOrder = 120,
        IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, UIKit.getGuiParent())
    UIKit.ScreenGui = ScreenGui

    local Main = UIKit.mk("Frame", {
        Name = "Main", BackgroundColor3 = Theme.Bg, BorderSizePixel = 0,
        Active = true, ClipsDescendants = true, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(UIKit.DEFAULT_W, UIKit.DEFAULT_H),
    }, ScreenGui)
    UIKit.addCorner(Main, 10)
    UIKit.addStroke(Main, Theme.Border, 1.2)
    UIKit.Main = Main

    scheduleConfigSave = function()
        if Runtime.IsLoadingConfig or not Settings.SaveConfig or Runtime.ConfigSavePending then return end
        Runtime.ConfigSavePending = true
        task.delay(0.8, function()
            Runtime.ConfigSavePending = false
            if Runtime.Alive and Settings.SaveConfig then ConfigMgr.save(Main, true) end
        end)
    end

    local MainScale = UIKit.mk("UIScale", { Scale = 1 }, Main)
    UIKit.MainScale = MainScale

    function UIKit.updateResponsiveScale()
        local cam = workspace.CurrentCamera
        if not cam then return end
        local vp = cam.ViewportSize
        if vp.X < 2 or vp.Y < 2 then return end
        local sx = (vp.X - 24) / math.max(UIKit.MIN_W, Main.Size.X.Offset)
        local sy = (vp.Y - 24) / math.max(UIKit.MIN_H, Main.Size.Y.Offset)
        MainScale.Scale = math.clamp(math.min(1, sx, sy), 0.65, 1)
    end

    local vpConn = nil
    function UIKit.disconnectViewport()
        if vpConn then pcall(function() vpConn:Disconnect() end); vpConn = nil end
    end
    local function bindCameraViewport()
        UIKit.disconnectViewport()
        local cam = workspace.CurrentCamera
        if cam then vpConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(UIKit.updateResponsiveScale) end
        UIKit.updateResponsiveScale()
    end
    bindCameraViewport()
    U.addConn(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCameraViewport))

    local function makeDraggable(handle, target, scaleObj)
        local moveConn, endConn, stateConn = nil, nil, nil
        local function stopDrag()
            dropTempConn(moveConn); moveConn = nil
            dropTempConn(endConn); endConn = nil
            dropTempConn(stateConn); stateConn = nil
        end
        U.addConn(handle.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
            stopDrag()
            local dragStart, startPos = input.Position, target.Position
            local activeTouch = (input.UserInputType == Enum.UserInputType.Touch) and input or nil
            moveConn = trackTempConn(S.UserInputService.InputChanged:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseMovement or (activeTouch and inp == activeTouch) then
                    local sc = (scaleObj and scaleObj.Scale > 0.1) and scaleObj.Scale or 1
                    local d = (inp.Position - dragStart) / sc
                    target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
                end
            end))
            endConn = trackTempConn(S.UserInputService.InputEnded:Connect(function(inp)
                if inp == input or inp.UserInputType == Enum.UserInputType.MouseButton1 then stopDrag() end
            end))
            stateConn = trackTempConn(input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then stopDrag() end
            end))
        end))
    end

    -- Bottom-Right Resize Grip
    do
        local ResizeHandle = UIKit.mk("TextButton", {
            Name = "ResizeHandle", AutoButtonColor = false, BackgroundColor3 = Theme.Header,
            BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 25,
            AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -2, 1, -2),
            Size = UDim2.fromOffset(22, 22), Font = Enum.Font.GothamBold, Text = "◢",
            TextColor3 = Theme.Gold, TextSize = 13,
        }, Main)
        UIKit.addCorner(ResizeHandle, 5); UIKit.addStroke(ResizeHandle, Theme.Border, 1)

        local resizing, moveConn, endConn, stateConn = false, nil, nil, nil
        local function stopResize(saveNow)
            if not resizing then return end
            resizing = false
            dropTempConn(moveConn); moveConn = nil
            dropTempConn(endConn); endConn = nil
            dropTempConn(stateConn); stateConn = nil
            if ResizeHandle.Parent then ResizeHandle.BackgroundTransparency, ResizeHandle.TextColor3 = 0.25, Theme.Gold end
            if saveNow then scheduleConfigSave() end
        end
        U.addConn(ResizeHandle.MouseEnter:Connect(function() ResizeHandle.BackgroundTransparency, ResizeHandle.TextColor3 = 0, Theme.Text end))
        U.addConn(ResizeHandle.MouseLeave:Connect(function() if not resizing then ResizeHandle.BackgroundTransparency, ResizeHandle.TextColor3 = 0.25, Theme.Gold end end))
        U.addConn(ResizeHandle.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
            stopResize(false); resizing = true
            local sMouse, sSize, sPos = input.Position, Main.Size, Main.Position
            local activeTouch = (input.UserInputType == Enum.UserInputType.Touch) and input or nil
            ResizeHandle.BackgroundTransparency, ResizeHandle.TextColor3 = 0, Theme.Green
            moveConn = trackTempConn(S.UserInputService.InputChanged:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseMovement or (activeTouch and inp == activeTouch) then
                    local sc = (MainScale.Scale > 0.1) and MainScale.Scale or 1
                    local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)
                    local nw = math.clamp(math.floor(sSize.X.Offset + (inp.Position.X - sMouse.X) / sc), UIKit.MIN_W, math.min(UIKit.MAX_W, math.max(UIKit.MIN_W, math.floor((vp.X - 24) / sc))))
                    local nh = math.clamp(math.floor(sSize.Y.Offset + (inp.Position.Y - sMouse.Y) / sc), UIKit.MIN_H, math.min(UIKit.MAX_H, math.max(UIKit.MIN_H, math.floor((vp.Y - 24) / sc))))
                    Main.Size = UDim2.fromOffset(nw, nh)
                    Main.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + (nw - sSize.X.Offset) * 0.5, sPos.Y.Scale, sPos.Y.Offset + (nh - sSize.Y.Offset) * 0.5)
                end
            end))
            endConn = trackTempConn(S.UserInputService.InputEnded:Connect(function(inp)
                if inp == input or inp.UserInputType == Enum.UserInputType.MouseButton1 then stopResize(true) end
            end))
            stateConn = trackTempConn(input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then stopResize(true) end
            end))
        end))
    end

    -- TopBar + Floating Minimize Button + MASTER STOP MESIN BAR DI ATAS PANEL
    do
        local FloatBtn = UIKit.mk("TextButton", {
            Name = "FloatToggle", Visible = false, AutoButtonColor = true,
            BackgroundColor3 = Theme.Header, BorderSizePixel = 0,
            Position = UDim2.new(0, 16, 0.5, -20), Size = UDim2.fromOffset(106, 40),
            Font = Enum.Font.GothamBold, Text = "CORP HUB", TextColor3 = Theme.Green, TextSize = 14,
        }, ScreenGui)
        UIKit.addCorner(FloatBtn, 8); UIKit.addStroke(FloatBtn, Theme.Green, 1.5)
        makeDraggable(FloatBtn, FloatBtn, nil)
        UIKit.FloatBtn = FloatBtn

        local TopBar = UIKit.mk("Frame", { Name = "TopBar", BackgroundColor3 = Theme.Header, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 40) }, Main)
        UIKit.addCorner(TopBar, 10)
        UIKit.mk("Frame", { BackgroundColor3 = Theme.Header, BorderSizePixel = 0, Position = UDim2.new(0, 0, 1, -8), Size = UDim2.new(1, 0, 0, 8) }, TopBar)
        makeDraggable(TopBar, Main, MainScale)

        UI.StatusDot = UIKit.mk("Frame", {
            BackgroundColor3 = Theme.Green, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 14, 0.5, 0), Size = UDim2.fromOffset(10, 10),
        }, TopBar)
        UIKit.addCorner(UI.StatusDot, 5)

        UIKit.mk("TextLabel", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -158, 1, 0),
            Font = Enum.Font.GothamBold, Text = "CORPORATE HUB V5.4  |  0->100 -> 7x ∞",
            TextColor3 = Theme.Text, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        }, TopBar)

        local BlkBtn = UIKit.mk("TextButton", {
            Name = "VisToggleBtn", BackgroundColor3 = Theme.Accent, BorderSizePixel = 0,
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -78, 0.5, 0),
            Size = UDim2.fromOffset(40, 26), Font = Enum.Font.GothamBold, Text = "BLK",
            TextColor3 = Theme.Text, TextSize = 12,
        }, TopBar)
        UIKit.addCorner(BlkBtn, 6)
        U.addConn(BlkBtn.Activated:Connect(function()
            if type(Vis.toggle) == "function" then Vis.toggle() end
        end))

        local MinBtn = UIKit.mk("TextButton", {
            BackgroundColor3 = Theme.Card, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -44, 0.5, 0), Size = UDim2.fromOffset(28, 26),
            Font = Enum.Font.GothamBold, Text = "-", TextColor3 = Theme.Text, TextSize = 18,
        }, TopBar)
        UIKit.addCorner(MinBtn, 6)

        local CloseBtn = UIKit.mk("TextButton", {
            BackgroundColor3 = Theme.Red, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(28, 26),
            Font = Enum.Font.GothamBold, Text = "X", TextColor3 = Theme.Text, TextSize = 14,
        }, TopBar)
        UIKit.addCorner(CloseBtn, 6)
        UIKit.CloseBtn = CloseBtn

        -- TOMBOL MASTER STOP / START MESIN (POSISI PALING ATAS DI BAWAH TOPBAR — SELALU TERLIHAT!)
        local MasterStopBtn = UIKit.mk("TextButton", {
            Name = "MasterStopEngineBtn", AutoButtonColor = true,
            BackgroundColor3 = Theme.Red, BorderSizePixel = 0,
            Position = UDim2.fromOffset(10, 45), Size = UDim2.new(1, -20, 0, 28),
            Font = Enum.Font.GothamBold, Text = "⏹  STOP MESIN  (STATUS: MESIN AKTIF BERJALAN)",
            TextColor3 = Theme.Text, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd,
        }, Main)
        UIKit.addCorner(MasterStopBtn, 7)
        local MasterStopStroke = UIKit.addStroke(MasterStopBtn, Theme.Gold, 1.1)
        UI.MasterStopBtn = MasterStopBtn

        local function syncMasterEngineUI()
            local stopped = (Runtime.BotPaused == true)
            if UI.StatusDot and UI.StatusDot.Parent then
                UI.StatusDot.BackgroundColor3 = stopped and Theme.Red or Theme.Green
            end
            if MasterStopBtn and MasterStopBtn.Parent then
                MasterStopBtn.BackgroundColor3 = stopped and Theme.Green or Theme.Red
                MasterStopBtn.Text = stopped
                    and "▶  JALANKAN MESIN  (STATUS: BERHENTI / STOP)"
                    or "⏹  STOP MESIN  (STATUS: MESIN AKTIF BERJALAN)"
                MasterStopStroke.Color = stopped and Theme.Green or Theme.Gold
            end
        end
        Runtime.OnMasterEngineSync = syncMasterEngineUI
        syncMasterEngineUI()

        U.addConn(MasterStopBtn.Activated:Connect(function()
            U.setMasterEnginePaused(not Runtime.BotPaused, "Tombol Atas Panel")
        end))

        U.addConn(MinBtn.Activated:Connect(function()
            Main.Visible = false
            FloatBtn.Visible = (not Runtime.VisualizerOpen)
            if Runtime.VisualizerOpen and type(Vis.syncButtons) == "function" then pcall(Vis.syncButtons) end
        end))
        U.addConn(FloatBtn.Activated:Connect(function()
            FloatBtn.Visible = false
            Main.Visible = true
            if Runtime.VisualizerOpen and type(Vis.syncButtons) == "function" then pcall(Vis.syncButtons) end
        end))
    end

    -- Stats Bar
    do
        local StatsBar = UIKit.mk("Frame", { BackgroundColor3 = Theme.Card, BorderSizePixel = 0, Position = UDim2.fromOffset(10, 78), Size = UDim2.new(1, -20, 0, 48) }, Main)
        UIKit.addCorner(StatsBar, 8); UIKit.addStroke(StatsBar, Theme.Border, 1)
        UIKit.mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center }, StatsBar)
        local function makeStatCell(title)
            local f = UIKit.mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0.25, 0, 1, 0) }, StatsBar)
            UIKit.mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 0, 15), Font = Enum.Font.GothamBold, Text = title, TextColor3 = Theme.Muted, TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd }, f)
            return UIKit.mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(4, 21), Size = UDim2.new(1, -8, 0, 22), Font = Enum.Font.GothamBold, Text = "--", TextColor3 = Theme.Text, TextSize = 15, TextTruncate = Enum.TextTruncate.AtEnd }, f)
        end
        UI.CashLabel = makeStatCell("CASH")
        UI.WorthLabel = makeStatCell("WORTH")
        UI.ProfitLabel = makeStatCell("PROFIT / TICK")
        UI.TickLabel = makeStatCell("NEXT TICK")
    end

    -- 5-Tab Bar & Pages Host
    local TabBar = UIKit.mk("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 132), Size = UDim2.new(1, -20, 0, 32) }, Main)
    UIKit.mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }, TabBar)
    local PagesHost = UIKit.mk("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 170), Size = UDim2.new(1, -20, 1, -182) }, Main)

    function UIKit.selectTab(tabName)
        for name, page in pairs(UIKit.TabPages) do page.Visible = (name == tabName) end
        for name, btn in pairs(UIKit.TabButtons) do
            local active = (name == tabName)
            btn.BackgroundColor3 = active and Theme.Accent or Theme.Card
            btn.TextColor3 = active and Theme.Text or Theme.SubText
        end
    end

    local function createTab(name)
        local btn = UIKit.mk("TextButton", {
            AutoButtonColor = false, BackgroundColor3 = Theme.Card, BorderSizePixel = 0,
            Size = UDim2.new(0.2, -4.8, 1, 0), Font = Enum.Font.GothamBold, Text = name,
            TextColor3 = Theme.SubText, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd,
        }, TabBar)
        UIKit.addCorner(btn, 7)
        local page = UIKit.mk("ScrollingFrame", {
            Name = name, Visible = false, BackgroundTransparency = 1, BorderSizePixel = 0,
            Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 4,
            ScrollBarImageColor3 = Theme.Border, ScrollingDirection = Enum.ScrollingDirection.Y,
        }, PagesHost)
        UIKit.mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 7) }, page)
        UIKit.mk("UIPadding", { PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 24) }, page)
        UIKit.TabButtons[name], UIKit.TabPages[name], UIKit.Pages[name] = btn, page, page
        U.addConn(btn.Activated:Connect(function() UIKit.selectTab(name) end))
        return page
    end

    createTab("Auto"); createTab("Ops"); createTab("Market"); createTab("Proyeksi"); createTab("Misc")

    -- Control Builders
    function UIKit.addToggle(parent, label, initial, callback, settingKey)
        local state = initial == true
        local row = UIKit.mk("TextButton", { AutoButtonColor = false, BackgroundColor3 = Theme.Card, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 38), Text = "" }, parent)
        UIKit.addCorner(row, 7); UIKit.addStroke(row, Theme.Border, 1)
        UIKit.mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -78, 1, 0), Font = Enum.Font.GothamMedium, Text = label, TextColor3 = Theme.Text, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, row)
        local pill = UIKit.mk("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(50, 24), BackgroundColor3 = state and Theme.Green or Theme.Border, BorderSizePixel = 0 }, row)
        UIKit.addCorner(pill, 12)
        local pillTxt = UIKit.mk("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamBold, Text = state and "ON" or "OFF", TextColor3 = Theme.Text, TextSize = 12 }, pill)
        local function setState(newVal, triggerCb)
            local bVal = newVal == true; local ch = (state ~= bVal); state = bVal
            pill.BackgroundColor3 = state and Theme.Green or Theme.Border; pillTxt.Text = state and "ON" or "OFF"
            if settingKey then Settings[settingKey] = state end
            if triggerCb ~= false and callback and ch then task.spawn(callback, state) end
            if ch then scheduleConfigSave() end
        end
        U.addConn(row.Activated:Connect(function() setState(not state, true) end))
        if settingKey then UIControls[settingKey] = { set = setState } end
        return row
    end

    function UIKit.addChecklist(parent, title, subtitle, initial, callback, settingKey)
        local checked = initial == true
        local row = UIKit.mk("TextButton", { AutoButtonColor = false, BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 48), Text = "" }, parent)
        UIKit.addCorner(row, 7); local rowStroke = UIKit.addStroke(row, checked and Theme.Green or Theme.Border, 1)
        local box = UIKit.mk("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = checked and Theme.Green or Theme.Bg, BorderSizePixel = 0 }, row)
        UIKit.addCorner(box, 6); local boxStroke = UIKit.addStroke(box, checked and Theme.Green or Theme.Border, 1.5)
        local checkLbl = UIKit.mk("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamBold, Text = checked and "✓" or "", TextColor3 = Theme.Text, TextSize = 16 }, box)
        UIKit.mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(46, 5), Size = UDim2.new(1, -56, 0, 18), Font = Enum.Font.GothamBold, Text = title, TextColor3 = Theme.Text, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, row)
        UIKit.mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(46, 24), Size = UDim2.new(1, -56, 0, 16), Font = Enum.Font.GothamMedium, Text = subtitle, TextColor3 = Theme.Muted, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, row)
        local function setChecked(newVal, triggerCb)
            local bVal = newVal == true; local ch = (checked ~= bVal); checked = bVal
            box.BackgroundColor3 = checked and Theme.Green or Theme.Bg
            boxStroke.Color = checked and Theme.Green or Theme.Border
            rowStroke.Color = checked and Theme.Green or Theme.Border
            checkLbl.Text = checked and "✓" or ""
            if settingKey then Settings[settingKey] = checked end
            if triggerCb ~= false and callback and ch then task.spawn(callback, checked) end
            if ch then scheduleConfigSave() end
        end
        U.addConn(row.Activated:Connect(function() setChecked(not checked, true) end))
        if settingKey then UIControls[settingKey] = { set = setChecked } end
        return row
    end

    function UIKit.addButton(parent, label, color, callback)
        local btn = UIKit.mk("TextButton", { AutoButtonColor = true, BackgroundColor3 = color or Theme.Accent, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 38), Font = Enum.Font.GothamBold, Text = label, TextColor3 = Theme.Text, TextSize = 14, TextTruncate = Enum.TextTruncate.AtEnd }, parent)
        UIKit.addCorner(btn, 7)
        U.addConn(btn.Activated:Connect(function() if callback then task.spawn(callback) end end))
        return btn
    end

    function UIKit.addCycle(parent, label, options, defaultIdx, callback, settingKey)
        local idx = defaultIdx or 1
        local row = UIKit.mk("TextButton", { AutoButtonColor = false, BackgroundColor3 = Theme.Card, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 38), Text = "" }, parent)
        UIKit.addCorner(row, 7); UIKit.addStroke(row, Theme.Border, 1)
        UIKit.mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0.52, -12, 1, 0), Font = Enum.Font.GothamMedium, Text = label, TextColor3 = Theme.Text, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, row)
        local valLbl = UIKit.mk("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 0), Size = UDim2.new(0.48, -12, 1, 0), Font = Enum.Font.GothamBold, Text = tostring(options[idx].label), TextColor3 = Theme.Gold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd }, row)
        local function setValue(targetVal, triggerCb)
            for i, opt in ipairs(options) do
                local numMatch = (type(opt.value) == "number" and type(targetVal) == "number")
                    and (math.abs(opt.value - targetVal) <= math.max(1e-4, math.abs(opt.value) * 1e-9))
                if opt.value == targetVal or numMatch then
                    local ch = (idx ~= i); idx = i; valLbl.Text = tostring(opt.label)
                    if settingKey then Settings[settingKey] = opt.value end
                    if triggerCb ~= false and callback and ch then task.spawn(callback, opt.value, idx) end
                    if ch then scheduleConfigSave() end
                    return true
                end
            end
            if settingKey and targetVal ~= nil then Settings[settingKey] = targetVal end
            return false
        end
        U.addConn(row.Activated:Connect(function()
            idx = (idx % #options) + 1; local opt = options[idx]; valLbl.Text = tostring(opt.label)
            if settingKey then Settings[settingKey] = opt.value end
            if callback then task.spawn(callback, opt.value, idx) end
            scheduleConfigSave()
        end))
        if settingKey then UIControls[settingKey] = { set = setValue } end
        return row, valLbl
    end

    function UIKit.addTextInput(parent, label, placeholder, initial, onLiveChange, onCommit, settingKey)
        local current, lastCommitted, prog = tostring(initial or ""), tostring(initial or ""), false
        local card = UIKit.mk("Frame", { BackgroundColor3 = Theme.Card, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 68) }, parent)
        UIKit.addCorner(card, 7); UIKit.addStroke(card, Theme.Border, 1)
        UIKit.mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -24, 0, 16), Font = Enum.Font.GothamBold, Text = label, TextColor3 = Theme.Text, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, card)
        local boxWrap = UIKit.mk("Frame", { BackgroundColor3 = Theme.Bg, BorderSizePixel = 0, Position = UDim2.fromOffset(10, 26), Size = UDim2.new(1, -20, 0, 34) }, card)
        UIKit.addCorner(boxWrap, 6); local boxStroke = UIKit.addStroke(boxWrap, Theme.Border, 1)
        local box = UIKit.mk("TextBox", { BackgroundTransparency = 1, ClearTextOnFocus = false, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), Font = Enum.Font.GothamMedium, Text = current, PlaceholderText = placeholder or "", PlaceholderColor3 = Theme.Muted, TextColor3 = Theme.Text, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, boxWrap)
        local function applyValue(newVal, triggerCb, syncBox)
            local sVal = tostring(newVal or ""); local ch = (current ~= sVal); current = sVal
            if syncBox then prog = true; box.Text = sVal; prog = false end
            if settingKey then Settings[settingKey] = sVal end
            if triggerCb ~= false and onLiveChange and ch then task.spawn(onLiveChange, sVal) end
            if ch then scheduleConfigSave() end
        end
        U.addConn(box:GetPropertyChangedSignal("Text"):Connect(function() if not prog then applyValue(box.Text, true, false) end end))
        U.addConn(box.Focused:Connect(function() boxStroke.Color = Theme.Accent end))
        U.addConn(box.FocusLost:Connect(function()
            boxStroke.Color = Theme.Border
            if not prog then
                local v = tostring(box.Text or ""); applyValue(v, true, false)
                if v ~= lastCommitted then lastCommitted = v; if onCommit then task.spawn(onCommit, v) end end
            end
        end))
        if settingKey then UIControls[settingKey] = { set = function(nv, tc) lastCommitted = tostring(nv or ""); applyValue(nv, tc, true) end } end
        return card, box
    end

    function UIKit.addSlider(parent, label, minVal, maxVal, step, initial, formatFn, accentColor, callback, settingKey)
        local fillColor, span = accentColor or Theme.Accent, math.max(1e-6, maxVal - minVal)
        local scrollParent = parent:IsA("ScrollingFrame") and parent or parent:FindFirstAncestorOfClass("ScrollingFrame")
        local function snapVal(v)
            local n = math.clamp(tonumber(v) or minVal, minVal, maxVal)
            if step and step > 0 then n = minVal + (math.floor(((n - minVal) / step) + 0.5) * step) end
            return math.floor((math.clamp(n, minVal, maxVal) * 10000) + 0.5) / 10000
        end
        local current = snapVal(initial)
        local card = UIKit.mk("Frame", { BackgroundColor3 = Theme.Card, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 56) }, parent)
        UIKit.addCorner(card, 7); UIKit.addStroke(card, Theme.Border, 1)
        UIKit.mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 5), Size = UDim2.new(0.66, -12, 0, 18), Font = Enum.Font.GothamMedium, Text = label, TextColor3 = Theme.Text, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, card)
        local valLbl = UIKit.mk("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 5), Size = UDim2.new(0.34, -12, 0, 18), Font = Enum.Font.GothamBold, Text = formatFn and formatFn(current) or tostring(current), TextColor3 = Theme.Gold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd }, card)
        local hitArea = UIKit.mk("TextButton", { AutoButtonColor = false, BackgroundTransparency = 1, Text = "", Position = UDim2.fromOffset(12, 26), Size = UDim2.new(1, -24, 0, 24) }, card)
        local track = UIKit.mk("Frame", { BackgroundColor3 = Theme.Bg, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 8) }, hitArea)
        UIKit.addCorner(track, 4); UIKit.addStroke(track, Theme.Border, 1)
        local initA = math.clamp((current - minVal) / span, 0, 1)
        local fill = UIKit.mk("Frame", { BackgroundColor3 = fillColor, BorderSizePixel = 0, Size = UDim2.fromScale(initA, 1) }, track)
        UIKit.addCorner(fill, 4)
        local knob = UIKit.mk("Frame", { BackgroundColor3 = Theme.Text, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(initA, 0.5), Size = UDim2.fromOffset(16, 16), ZIndex = 4 }, track)
        UIKit.addCorner(knob, 8); UIKit.addStroke(knob, fillColor, 2)
        local function setValue(newVal, triggerCb)
            local sn = snapVal(newVal); local ch = math.abs(current - sn) > 1e-6; current = sn
            local a = math.clamp((current - minVal) / span, 0, 1)
            fill.Size, knob.Position = UDim2.fromScale(a, 1), UDim2.fromScale(a, 0.5)
            valLbl.Text = formatFn and formatFn(current) or tostring(current)
            if settingKey then Settings[settingKey] = current end
            if triggerCb ~= false and callback and ch then task.spawn(callback, current) end
            if ch then scheduleConfigSave() end
        end
        local moveConn, endConn, stateConn = nil, nil, nil
        local function stopDrag()
            dropTempConn(moveConn); moveConn = nil; dropTempConn(endConn); endConn = nil; dropTempConn(stateConn); stateConn = nil
            if knob.Parent then knob.Size = UDim2.fromOffset(16, 16) end
            if scrollParent and scrollParent.Parent then scrollParent.ScrollingEnabled = true end
        end
        local function updateX(sx)
            local w = track.AbsoluteSize.X
            if w > 1 then setValue(minVal + math.clamp((sx - track.AbsolutePosition.X) / w, 0, 1) * span, true) end
        end
        U.addConn(hitArea.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
            stopDrag()
            local activeTouch = (input.UserInputType == Enum.UserInputType.Touch) and input or nil
            knob.Size = UDim2.fromOffset(18, 18)
            if scrollParent and scrollParent.Parent then scrollParent.ScrollingEnabled = false end
            updateX(input.Position.X)
            moveConn = trackTempConn(S.UserInputService.InputChanged:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseMovement or (activeTouch and inp == activeTouch) then updateX(inp.Position.X) end
            end))
            endConn = trackTempConn(S.UserInputService.InputEnded:Connect(function(inp)
                if inp == input or inp.UserInputType == Enum.UserInputType.MouseButton1 then stopDrag() end
            end))
            stateConn = trackTempConn(input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then stopDrag() end end))
        end))
        if settingKey then UIControls[settingKey] = { set = setValue } end
        return card
    end
end

-- ==========================================
-- 5 PRESET INTI RAPI V5.4 (TANPA DUPLIKAT · 100% RELEVAN)
-- ==========================================
local Presets = {
    {
        name = "Preset 1: 🚀 Auto 0->100 Legacy -> 7x ∞ Pump",
        short = "ALL-IN-ONE (Rek): Spam 0->100 Legacy (11x) via $10T Mega-IPO -> Auto-Switch $10Qa CEO -> 7x ∞ Oracle Sweep!",
        desc = "1 Preset penuh dari awal sampai tak terbatas! Fase 1 (0-100): Early Sprint (<$5M) -> tahan IPO -> FoundOnly 3-7 Prsh HQ ME + Fin Lv10 -> Kiting $10T (cek kas 85%, worth & val 72%, bypass NoDebt) -> GoPublic 50% -> Instant Full Unwind ($0 utang) -> SellEmpire (+1 Legacy) hingga 100/100 (11x Income). Fase 2 (100/100): auto-switch matikan reset -> Synergy 5/5 (+25% Rev) -> Kiting $10Qa -> Mega-IPO Interplanetary CEO -> 24/24 Megaprojects + 7 Perusahaan serentak putar 100% Slope Oracle ($5.25T aktif)!",
        values = {
            ReservePct = 0, LoopDelay = 1.5, AutoDailyGoals = true, AutoFreeRewards = true, BuffStackClubWarp = true,
            AutoDeclineDuel = true, AutoCreateCompany = false, AutoAds = false, AutoCloseAd = true,
            AutoBuild = true, AutoBuildMode = "Smart", AutoCoLocateFactories = true, AutoPropertyArbitrage = true,
            AutoReplaceOld = true, AutoUpgrade = true, AutoContracts = true, SubContractMode = "SafeSurplus",
            AutoResearch = true, AutoMegaproject = true,
            AutoIPO = true, IPOFloatPct = 0.50, IPOTimingMode = "MaxValuation",
            AutoSellEmpire = true, AutoSellEmpireMode = "Fast1", LegacyTargetPts = 100, AutoSwitchEndgameAtCap = true,
            AutoRaceReset = false, AutoBoardroom = true, KeepDirectorMood = true, DirectorMoodTarget = 80,
            AutoRepayLoan = false, AutoTakeLoan = true, LoanTargetPct = 1.00, SmartGradualRepay = true,
            GradualRepayPct = 0.20, GradualRepayEveryTicks = 8,
            AutoDebtKite = true, KiteTargetCash = 10000000000000, KiteShellCushionPct = 0.015, KiteAutoFinance = true,
            KiteAutoOracleCombo = true, KiteInflatedIPO = true, KiteAutoUnwind = true,
            KiteInfinitePump = true, SubInfiniteSweep = true, EndgameMegaIPOCap = 10000000000000000,
            AutoCycleSubs = true, AutoFundSubs = true, SubFundMode = "MaxedOverflow", SubFundPct = 1.00,
            AutoBuySubs = true, SubBuyMode = "FoundOnly", AutoSynergyDeals = false, SynergyMaxBudgetPct = 0.50,
            AutoFlipSubs = false, AutoSellSubs = false, AutoPricing = true, PriceMode = "Auto",
            AutoStocks = true, StockUseOracle = true, StockParkSavings = true, SubAutoStocks = true,
            StockAllocPct = 0.25, StockBuyDipPct = 0.90, StockSellMinProfitPct = 0.05,
            AntiAFK = true, UltraFPS = false, LowMotion = false,
        },
    },
    {
        name = "Preset 2: 🏛️ Endgame 7x ∞ Pump (No Reset)",
        short = "Sudah 100/100 Legacy atau sudah Public: Max 80/80 T6 Lvl 5 + 5/5 Synergy + 24/24 + 7x ∞ Oracle Sweep.",
        desc = "Khusus push endgame tanpa reset (AutoSellEmpire OFF)! Jika masih Privat langsung tembak Mega-IPO $10Qa -> Interplanetary CEO; jika sudah Public otomatis kiting aman $600B lalu unwind ke $0 utang. Mengisi penuh 80/80 T6 Lvl 5, kunci 5/5 Synergy (+25% Rev), borong 24/24 Megaprojects, dan membekali Main + 6 Subsidiari masing-masing $750B untuk 7x Parallel ∞ Oracle Sweep permanen.",
        values = {
            ReservePct = 0, LoopDelay = 1.5, AutoDailyGoals = true, AutoFreeRewards = true, BuffStackClubWarp = true,
            AutoDeclineDuel = true, AutoCreateCompany = false, AutoAds = false, AutoCloseAd = true,
            AutoBuild = true, AutoBuildMode = "Smart", AutoCoLocateFactories = true, AutoPropertyArbitrage = true,
            AutoReplaceOld = true, AutoUpgrade = true, AutoContracts = true, SubContractMode = "SafeSurplus",
            AutoResearch = true, AutoMegaproject = true,
            AutoIPO = true, IPOFloatPct = 0.50, IPOTimingMode = "MaxValuation",
            AutoSellEmpire = false, AutoSellEmpireMode = "Max24", LegacyTargetPts = 100, AutoSwitchEndgameAtCap = true,
            AutoRaceReset = false, AutoBoardroom = true, KeepDirectorMood = true, DirectorMoodTarget = 80,
            AutoRepayLoan = false, AutoTakeLoan = true, LoanTargetPct = 1.00, SmartGradualRepay = true,
            GradualRepayPct = 0.20, GradualRepayEveryTicks = 8,
            AutoDebtKite = true, KiteTargetCash = 10000000000000000, KiteShellCushionPct = 0.015, KiteAutoFinance = true,
            KiteAutoOracleCombo = true, KiteInflatedIPO = true, KiteAutoUnwind = true,
            KiteInfinitePump = true, SubInfiniteSweep = true, EndgameMegaIPOCap = 10000000000000000,
            AutoCycleSubs = true, AutoFundSubs = true, SubFundMode = "MaxedOverflow", SubFundPct = 1.00,
            AutoBuySubs = true, SubBuyMode = "FoundOnly", AutoSynergyDeals = true, SynergyMaxBudgetPct = 0.50,
            AutoFlipSubs = false, AutoSellSubs = false, AutoPricing = true, PriceMode = "Auto",
            AutoStocks = true, StockUseOracle = true, StockParkSavings = true, SubAutoStocks = true,
            StockAllocPct = 0.25, StockBuyDipPct = 0.90, StockSellMinProfitPct = 0.05,
            AntiAFK = true, UltraFPS = false, LowMotion = false,
        },
    },
    {
        name = "Preset 3: 🛡️ Privat Blitz (Anti-Patch Mega-IPO)",
        short = "100% Privat tanpa IPO: Kiting $25B + Fin Lv10 + 🔮 Kited Oracle 90% + Co-Location + Auto-Unwind + Fast1.",
        desc = "Alternatif 100% Privat tanpa bergantung pada celah GoPublic! Memutar utang aman (Shield 1.5%) sampai $25B + Finance Lv 10, mencetak ekuitas murni via Debt-Kited Slope Oracle (90%) + Co-Location Pharma T6 + Early Synergy (+25%), Auto-Unwind lunasi utang, lalu reset di +1 Legacy ($1T) hingga 100/100 sebelum lanjut Endgame 24/24.",
        values = {
            ReservePct = 0, LoopDelay = 1.5, AutoDailyGoals = true, AutoFreeRewards = true, BuffStackClubWarp = true,
            AutoDeclineDuel = true, AutoCreateCompany = false, AutoAds = false, AutoCloseAd = true,
            AutoBuild = true, AutoBuildMode = "Smart", AutoCoLocateFactories = true, AutoPropertyArbitrage = true,
            AutoReplaceOld = true, AutoUpgrade = true, AutoContracts = true, SubContractMode = "SafeSurplus",
            AutoResearch = true, AutoMegaproject = true,
            AutoIPO = false, IPOFloatPct = 0.50, IPOTimingMode = "Instant",
            AutoSellEmpire = true, AutoSellEmpireMode = "Fast1", LegacyTargetPts = 100, AutoSwitchEndgameAtCap = true,
            AutoRaceReset = false, AutoBoardroom = true, KeepDirectorMood = true, DirectorMoodTarget = 80,
            AutoRepayLoan = false, AutoTakeLoan = true, LoanTargetPct = 1.00, SmartGradualRepay = true,
            GradualRepayPct = 0.20, GradualRepayEveryTicks = 8,
            AutoDebtKite = true, KiteTargetCash = 25000000000, KiteShellCushionPct = 0.015, KiteAutoFinance = true,
            KiteAutoOracleCombo = true, KiteInflatedIPO = false, KiteAutoUnwind = true,
            KiteInfinitePump = false, SubInfiniteSweep = true, EndgameMegaIPOCap = 10000000000000000,
            AutoCycleSubs = true, AutoFundSubs = true, SubFundMode = "MaxedOverflow", SubFundPct = 1.00,
            AutoBuySubs = true, SubBuyMode = "AcquireAndFound", AutoSynergyDeals = true, SynergyMaxBudgetPct = 0.50,
            AutoFlipSubs = false, AutoSellSubs = false, AutoPricing = true, PriceMode = "Auto",
            AutoStocks = true, StockUseOracle = true, StockParkSavings = true, SubAutoStocks = true,
            StockAllocPct = 0.25, StockBuyDipPct = 0.90, StockSellMinProfitPct = 0.05,
            AntiAFK = true, UltraFPS = false, LowMotion = false,
        },
    },
    {
        name = "Preset 4: 🎯 Proxy Alt Feeder (Multi-Akun)",
        short = "Khusus Akun Alt: AutoCreate HQ ME -> IPO 50% Termurah ($1M) -> Kiting $150B pompa saham & dividen Main!",
        desc = "Khusus Akun Proxy/Alt pendamping Akun Main! Auto-CreateCompany (HQ ME 15%), sengaja GoPublic 50% di valuasi termurah $1M (ProxyLowVal) agar Akun Main borong 50% saham semurah mungkin. Begitu sudah Public, Proxy langsung tancap Debt-Kiting $150B + 80/80 T6 Lvl 5 untuk meledakkan dividen & harga saham yang dipegang Akun Main.",
        values = {
            ReservePct = 0, LoopDelay = 1.5, AutoDailyGoals = true, AutoFreeRewards = true, BuffStackClubWarp = true,
            AutoDeclineDuel = true, AutoCreateCompany = true, AutoAds = false, AutoCloseAd = true,
            AutoBuild = true, AutoBuildMode = "Smart", AutoCoLocateFactories = true, AutoPropertyArbitrage = true,
            AutoReplaceOld = true, AutoUpgrade = true, AutoContracts = true, SubContractMode = "SafeSurplus",
            AutoResearch = true, AutoMegaproject = true,
            AutoIPO = true, IPOFloatPct = 0.50, IPOTimingMode = "ProxyLowVal",
            AutoSellEmpire = false, AutoSellEmpireMode = "Max24", LegacyTargetPts = 100, AutoSwitchEndgameAtCap = true,
            AutoRaceReset = false, AutoBoardroom = true, KeepDirectorMood = true, DirectorMoodTarget = 80,
            AutoRepayLoan = false, AutoTakeLoan = true, LoanTargetPct = 1.00, SmartGradualRepay = true,
            GradualRepayPct = 0.20, GradualRepayEveryTicks = 8,
            AutoDebtKite = true, KiteTargetCash = 150000000000, KiteShellCushionPct = 0.015, KiteAutoFinance = true,
            KiteAutoOracleCombo = false, KiteInflatedIPO = false, KiteAutoUnwind = true,
            KiteInfinitePump = false, SubInfiniteSweep = false, EndgameMegaIPOCap = 10000000000000000,
            AutoCycleSubs = true, AutoFundSubs = true, SubFundMode = "MaxedOverflow", SubFundPct = 1.00,
            AutoBuySubs = true, SubBuyMode = "AcquireAndFound", AutoSynergyDeals = true, SynergyMaxBudgetPct = 0.50,
            AutoFlipSubs = false, AutoSellSubs = false, AutoPricing = true, PriceMode = "Auto",
            AutoStocks = false, StockUseOracle = true, StockParkSavings = false, SubAutoStocks = false,
            StockAllocPct = 0.20, StockBuyDipPct = 0.90, StockSellMinProfitPct = 0.05,
            AntiAFK = true, UltraFPS = false, LowMotion = false,
        },
    },
    {
        name = "Preset 5: 🌿 Pure Legit 7-Meta (Tanpa Kiting)",
        short = "100% Tanpa Debt-Kiting: Co-Location 0% Ongkir + Exact Crowding + 🔮 Slope Oracle 95% + Early Synergy + Buff Warp.",
        desc = "Mode 100% organik bebas Debt-Kiting (aman jika mekanik kiting suatu saat di-patch)! Mengandalkan 7-Meta resmi: Pabrik Co-Location 0% ongkir, harga Exact Crowding, Slope Oracle + Parkir 95% tabungan, Early Synergy (+25% Rev), Credit Surfing +3% & Cicil Berkala, Property Arbitrage, dan Buff-Stacking Club Warp.",
        values = {
            ReservePct = 0, LoopDelay = 1.5, AutoDailyGoals = true, AutoFreeRewards = true, BuffStackClubWarp = true,
            AutoDeclineDuel = true, AutoCreateCompany = false, AutoAds = false, AutoCloseAd = true,
            AutoBuild = true, AutoBuildMode = "Smart", AutoCoLocateFactories = true, AutoPropertyArbitrage = true,
            AutoReplaceOld = true, AutoUpgrade = true, AutoContracts = true, SubContractMode = "SafeSurplus",
            AutoResearch = true, AutoMegaproject = true,
            AutoIPO = false, IPOFloatPct = 0.25, IPOTimingMode = "MaxValuation",
            AutoSellEmpire = true, AutoSellEmpireMode = "Fast1", LegacyTargetPts = 100, AutoSwitchEndgameAtCap = true,
            AutoRaceReset = false, AutoBoardroom = true, KeepDirectorMood = true, DirectorMoodTarget = 80,
            AutoRepayLoan = false, AutoTakeLoan = true, LoanTargetPct = 1.00, SmartGradualRepay = true,
            GradualRepayPct = 0.20, GradualRepayEveryTicks = 8,
            AutoDebtKite = false, KiteTargetCash = 25000000000, KiteShellCushionPct = 0.015, KiteAutoFinance = false,
            KiteAutoOracleCombo = false, KiteInflatedIPO = false, KiteAutoUnwind = false,
            KiteInfinitePump = false, SubInfiniteSweep = false, EndgameMegaIPOCap = 10000000000000000,
            AutoCycleSubs = true, AutoFundSubs = true, SubFundMode = "MaxedOverflow", SubFundPct = 1.00,
            AutoBuySubs = true, SubBuyMode = "AcquireAndFound", AutoSynergyDeals = true, SynergyMaxBudgetPct = 0.50,
            AutoFlipSubs = false, AutoSellSubs = false, AutoPricing = true, PriceMode = "Auto",
            AutoStocks = true, StockUseOracle = true, StockParkSavings = true, SubAutoStocks = true,
            StockAllocPct = 0.25, StockBuyDipPct = 0.90, StockSellMinProfitPct = 0.05,
            AntiAFK = true, UltraFPS = false, LowMotion = false,
        },
    },
}

function UIKit.syncPostSettingChange()
    if (Settings.AutoTakeLoan or Settings.AutoDebtKite) and Settings.AutoRepayLoan then
        Settings.AutoRepayLoan = false
        if UIControls.AutoRepayLoan then UIControls.AutoRepayLoan.set(false, false) end
    end
    if not Settings.KeepDirectorMood then
        Runtime.DirectorCashFloor.main = 0
        Runtime.DirectorNoDebtHold = false
    elseif Runtime.LatestState then
        pcall(Auto.syncDirectorCashFloor, Runtime.LatestState)
    end
    if not Settings.AutoMegaproject or (Settings.AutoSellEmpire and Settings.AutoSellEmpireMode ~= "Max24") then
        Runtime.MainNeedsEmpireCash = false
        Runtime.MainNextMegaCost = 0
    end
    if Runtime.LatestState then
        if UIKit.refreshDirectorMoodUI then UIKit.refreshDirectorMoodUI(Runtime.LatestState) end
        if UIKit.refreshProjectionUI then UIKit.refreshProjectionUI(Runtime.LatestState) end
        if type(Kite.refreshStatusUI) == "function" then pcall(Kite.refreshStatusUI, Runtime.LatestState) end
        pcall(Stock.refreshMonitorUI, Runtime.LatestState)
        U.refreshBotActivity(Runtime.LatestState)
        if Runtime.VisualizerOpen and type(Vis.refreshAll) == "function" then pcall(Vis.refreshAll, Runtime.LatestState) end
    end
end

function UIKit.applyPreset(preset)
    if type(preset) ~= "table" or type(preset.values) ~= "table" then return end
    local prevUltra, prevMotion = Settings.UltraFPS, Settings.LowMotion
    Runtime.IsLoadingConfig = true
    Runtime.ActivePresetName = tostring(preset.name or "Custom")
    for key, val in pairs(preset.values) do
        local ctrl = UIControls[key]
        if ctrl and type(ctrl.set) == "function" then ctrl.set(val, false) else Settings[key] = val end
    end
    Runtime.IsLoadingConfig = false
    if Settings.UltraFPS ~= prevUltra then U.applyUltraFPS(Settings.UltraFPS, true) end
    if Settings.LowMotion ~= prevMotion then task.spawn(U.applyLowMotion, Settings.LowMotion, true) end
    UIKit.syncPostSettingChange()
    if type(UIKit.syncPresetDropdown) == "function" then pcall(UIKit.syncPresetDropdown, Runtime.ActivePresetName) end
    scheduleConfigSave()
    U.setBotActivity("Preset aktif: " .. Runtime.ActivePresetName)
    U.pushLog("Preset aktif (1x Klik): " .. Runtime.ActivePresetName)
end
-- === AKHIR PART 3 / 4 (V5.4 FINAL — LANJUT TEMPEL PART 4 / 4 DI BAWAH BARIS INI) ===
-- ==========================================
-- PART 4 / 4 (V5.4 FINAL — AUDITED ZERO-BUG · 0->100 LEGACY -> 7x ∞ PUMP — COMPLETE FINAL)
-- (Tempel tepat di bawah Part 3 / 4 V5.4 — Penutup Skrip Lengkap)
-- ==========================================

-- Shared Dump F9 Helper V5.4 (dipakai oleh Tab Misc & Black-Screen Visualizer)
local function runFullDumpF9()
    local st = Runtime.LatestState or U.safeInvoke("GetState")
    print("=== [CorporateHub V5.4] STATE SNAPSHOT (" .. CONFIG_FILE .. ") ===")
    if type(st) == "table" and st.hasCompany == true then
        local snap = LogicHelper.buildCompanySnapshot(st)
        local syn = LogicHelper.getSynergyMetrics(st)
        local km = LogicHelper.getDebtKiteMetrics(st)
        local boostTot = LogicHelper.getBoostValue(st, "total", 1.0)
        local boostDem = LogicHelper.getBoostValue(st, "demand", 1.0)
        local boostMat = LogicHelper.getBoostValue(st, "materials", 1.0)
        local wkNum, secRace = LogicHelper.getWeeklyRaceInfo(st)
        print(string.format(
            "Active[%s] isSub=%s hq=%s listed=%s units=%d/%d minT=%d maxT=%d upgLeft=%d needMax=%s maxed=%s | MainMax=%s EmpireNeed=%s Public=%s Val=%s NextTick=%ds Paused=%s",
            tostring(st.name or U.getCid(st)), tostring(st.isSub == true), tostring(st.hq),
            tostring(LogicHelper.isCompanyListed(st)),
            snap.totalUnits, snap.maxUnits, snap.minOwnedTier, snap.maxOwnedTier,
            snap.upgradableCount, U.formatMoney(snap.estMaxOutCost), tostring(snap.isFullyMaxed),
            tostring(Runtime.MainIsMaxed), tostring(Runtime.MainNeedsEmpireCash),
            tostring(st.ipo ~= nil and st.ipo ~= false), U.formatMoney(tonumber(st.valuation) or 0),
            math.floor(U.getSecondsToNextTick(st) + 0.5), tostring(Runtime.BotPaused)
        ))
        print(string.format(
            "=== [CorporateHub V5.4] DEBT-KITING & 7x ∞ PUMP === enabled=%s infPump=%s sub7x=%s ready7x=%s earlySprint=%s canExplode=%s comps=%d finLv=%d ratio=%.0f%%>%.0f%% target=%s endgameCap=%s totalDebt=%s shield=%.1f%% autoFin=%s oracleCombo=%s inflatedIPO=%s unwind=%s holdMegaIPO=%s",
            tostring(Settings.AutoDebtKite), tostring(Settings.KiteInfinitePump), tostring(Settings.SubInfiniteSweep),
            tostring(LogicHelper.isGroupInfSweepReady(st)), tostring(LogicHelper.isEarlySprintPhase(st)),
            tostring(km.canExplode), km.compCount, km.finLvl,
            km.creditRatio * 100, km.minRatio * 100, U.formatMoney(km.targetCash), U.formatMoney(Settings.EndgameMegaIPOCap), U.formatMoney(km.totalDebt),
            (tonumber(Settings.KiteShellCushionPct) or 0.015) * 100, tostring(Settings.KiteAutoFinance),
            tostring(Settings.KiteAutoOracleCombo), tostring(Settings.KiteInflatedIPO), tostring(Settings.KiteAutoUnwind),
            tostring(Kite.isHoldingForMegaIPO(st))
        ))
        print(string.format(
            "Boosts: total=x%.2f demand=x%.2f mat=x%.2f | Synergy=%d/%d (+%.0f%% | minBuy=%s | keepMin=%s) | Oracle=%s (Park=%s) | RaceWk=%d (End %s)",
            boostTot, boostDem, boostMat,
            syn.count, syn.max, syn.pct * 100, U.formatMoney(syn.minBuyPrice), U.formatMoney(syn.keepMinWorth),
            tostring(Runtime.OracleVerified), tostring(Settings.StockParkSavings),
            wkNum, U.formatDurationFromTicks(math.ceil(secRace / (tonumber(GameConfig.TICK_SECONDS) or 30)))
        ))
        if type(st.propertyIndex) == "table" then
            print(string.format(
                "PropertyIndex: NA=%.2f EU=%.2f AS=%.2f SA=%.2f ME=%.2f | CoLocate=%s PropArb=%s",
                tonumber(st.propertyIndex.NA) or 1, tonumber(st.propertyIndex.EU) or 1,
                tonumber(st.propertyIndex.AS) or 1, tonumber(st.propertyIndex.SA) or 1,
                tonumber(st.propertyIndex.ME) or 1, tostring(Settings.AutoCoLocateFactories), tostring(Settings.AutoPropertyArbitrage)
            ))
        end
        print("Preset:", Runtime.ActivePresetName, "| Activity:", Runtime.BotActivity.phaseText, "->", Runtime.BotActivity.actionText)

        local grp = type(st.group) == "table" and st.group or nil
        if grp then
            print(string.format(
                "=== [CorporateHub] GROUP === slots=%d/%d (max=%d) | mainCash=%s | nextSlotAt=%s",
                tonumber(grp.used) or 0, tonumber(grp.slots) or 0, tonumber(grp.maxSlots) or (GameConfig.SUB_MAX or 6),
                U.formatMoney(tonumber(grp.mainCash) or 0), U.formatMoney(tonumber(grp.nextSlotAt) or 0)
            ))
        end
        local debt, limit, avail, effRate, isEst = LogicHelper.getLoanMetrics(st)
        print(string.format(
            "=== [CorporateHub] LOAN === debt=%s | limit=%s | avail=%s | rate=%.4f | est=%s | noDebtHold=%s",
            U.formatMoney(debt), U.formatMoney(limit), U.formatMoney(avail), effRate, tostring(isEst), tostring(Runtime.DirectorNoDebtHold)
        ))
        if type(st.endgame) == "table" then
            local eg = st.endgame
            local lvSum, lvMax = 0, 0
            local maxProjLv = tonumber(EndgameConfig.MEGA_LEVELS) or 3
            if type(eg.projects) == "table" then
                for _, p in ipairs(eg.projects) do
                    if type(p) == "table" then
                        local pm = math.max(1, math.floor(tonumber(p.max) or maxProjLv))
                        lvSum = lvSum + math.clamp(math.floor(tonumber(p.level) or 0), 0, pm)
                        lvMax = lvMax + pm
                    end
                end
            end
            local leg = type(eg.legacy) == "table" and eg.legacy or {}
            print(string.format(
                "=== [CorporateHub] EMPIRE & LEGACY === unlocked=%s (gate=%s) | megaprojects=%d/%d | building=%s | pts=%d/%d | earn=+%d | canSell=%s | maxed=%s | autoSwitch=%s",
                tostring(eg.unlocked), U.formatMoney(tonumber(eg.unlockAt) or EMPIRE_START_WORTH),
                lvSum, lvMax, type(eg.building) == "table" and tostring(eg.building.id) or "nil",
                tonumber(leg.points) or 0, tonumber(Settings.LegacyTargetPts) or 100, tonumber(leg.earn) or 0,
                tostring(leg.canSell), tostring(leg.maxed), tostring(Settings.AutoSwitchEndgameAtCap)
            ))
        end
        if type(st.board) == "table" then
            print("=== [CorporateHub] BOARD (3-4 DIRECTORS) ===")
            print("formed=", st.board.formed, "perk=", st.board.perk, "perkAt=", st.board.perkAt, "nextIn=", st.board.nextIn, "cashFloor=", Runtime.DirectorCashFloor.main)
            if type(st.board.rival) == "table" then
                local r = st.board.rival
                print(string.format("Rival: %s | prod=%s reg=%s str=%s adCost=%s buyCost=%s", tostring(r.name), tostring(r.product), tostring(r.region), tostring(r.strength), U.formatMoney(r.adCost), U.formatMoney(r.buyCost)))
            end
        end
        print("=== [CorporateHub] LIVE DEALS (EARLY SYNERGY) ===")
        local dList = Auto.fetchDeals(true)
        print(string.format("Deals Count=%d | ClubMember=%s | HiddenInsider=%d | AutoSynergy=%s", #dList, tostring(Runtime.DealsMember), tonumber(Runtime.DealsHidden) or 0, tostring(Settings.AutoSynergyDeals)))
        for _, d in ipairs(dList) do
            print(string.format("Deal[%s] %s | seller=%s price=%s val=%s est=%s/t mine=%s",
                tostring(d.id), tostring(d.name), tostring(d.seller), U.formatMoney(d.price), U.formatMoney(d.value), U.formatMoney(d.est), tostring(d.mine == true)))
        end
        print("=== [CorporateHub] NPC HOLDINGS ===")
        local fee = tonumber(GameConfig.SHARE_FEE) or 0.0025
        for sym, h in pairs(Stock.extractHoldings(st.holdings)) do
            local netPct = (h.cost > 0) and ((((h.value * (1 - fee)) / h.cost) - 1) * 100) or 0
            print(string.format("Hold[%s] shares=%d avg=%s now=%s val=%s net=%.2f%%", sym, h.shares, U.formatSharePrice(h.avgPrice), U.formatSharePrice(h.price), U.formatMoney(h.value), netPct))
        end
        print("=== [CorporateHub] PROXY HOLDINGS (PERMANENT HOLD) ===")
        local proxyHeld, proxyCnt, proxyVal = Stock.extractProxyHoldings(st.holdings)
        print(string.format("AutoBuyProxy=%s | Whitelist=%q | Held=%d (%s)", tostring(Settings.AutoBuyProxy), tostring(Settings.ProxyWhitelist), proxyCnt, U.formatMoney(proxyVal)))
        for key, ph in pairs(proxyHeld) do
            print(string.format("ProxyHold[%s] sym=%s name=%s shares=%d val=%s", key, ph.sym, ph.name, ph.shares, U.formatMoney(ph.value)))
        end
    else
        print("Belum ada perusahaan aktif (hasCompany ~= true).")
    end
    print("=== [CorporateHub] SUB TELEMETRY ===")
    for cid, t in pairs(Runtime.SubTelemetry) do
        print(string.format("Sub[%s] %s | cash=%s stock=%s needMax=%s debt=%s units=%d/%d minT=%d maxT=%d maxed=%s",
            tostring(cid), tostring(t.name), U.formatMoney(t.cash), U.formatMoney(t.npcStockVal or 0),
            U.formatMoney(t.estMaxOutCost or 0), U.formatMoney(t.debt),
            tonumber(t.totalUnits) or 0, tonumber(t.maxUnits) or 80,
            tonumber(t.minOwnedTier) or 0, tonumber(t.maxOwnedTier) or 0, tostring(t.isFullyMaxed)))
    end
    local npcPrices, rawMarket = Stock.getMarketData(true)
    print("=== [CorporateHub] MARKET & SLOPE ORACLE SNAPSHOT ===")
    if type(npcPrices) == "table" then
        for sym, info in pairs(npcPrices) do
            local oc = Stock.analyzeOracle(sym, info.price, 24)
            local ocStr = oc and string.format(" | Slope=+%.2f%%/t (%dt) Max=+%.1f%%@%dt", oc.bestSlope * 100, oc.slopeTick, oc.maxGain * 100, oc.maxTick) or ""
            print(string.format("NPC[%s] price=%s base=%s ratio=%.0f%% vol=%.2f%s", sym, U.formatSharePrice(info.price), U.formatSharePrice(info.base), info.ratio * 100, info.vol, ocStr))
        end
    end
    if type(rawMarket) == "table" then
        for _, e in pairs(rawMarket) do
            if type(e) == "table" and e.kind ~= "npc" then
                local pTok, pKind = Stock.getPermanentToken(e)
                local fLeft = Stock.getFloatLeft(e)
                local minOrd = Stock.getMinOrderCash(e.price, true)
                print(string.format("Player/Proxy: key=%s name=%s owner=%s perm=[%s:%s] price=%s min1Sh=%s floatLeft=%s unlisted=%s net=%s/t",
                    tostring(e.key or e.id), tostring(e.name or e.sym),
                    tostring(e.owner or e.ownerName or e.userId),
                    tostring(pKind), tostring(pTok), U.formatSharePrice(e.price),
                    U.formatMoney(minOrd), tostring(fLeft), tostring(e.unlisted == true),
                    U.formatMoney(tonumber(e.net) or 0)))
            end
        end
    end
    print("=== [CorporateHub] REMOTES ===")
    print(table.concat(Auto.getAllRemoteNames(), ", "))
    U.pushLog("Dumped V5.4 Debt-Kiting Blitz, 7x ∞ Pump & Synergy ke F9")
end

-- Helper refresh UI bar Synergy Deals
local function refreshSynergyStatusUI(state)
    if Runtime.IsCyclingSubs or not UI.SynergyStatusLabel or not UI.SynergyStatusLabel.Parent then return end
    state = state or Runtime.LatestState
    if type(state) ~= "table" or state.hasCompany ~= true then return end
    local syn = LogicHelper.getSynergyMetrics(state)
    local dealCnt = type(Runtime.CachedDeals) == "table" and #Runtime.CachedDeals or 0
    local tag = Settings.AutoSynergyDeals and "ON" or "OFF"
    UI.SynergyStatusLabel.Text = string.format(
        "Early Synergy [%s]: %d/%d (+%.0f%% Rev) · Min Beli: %s · Slot Free: %d · Deals: %d",
        tag, syn.count, syn.max, syn.pct * 100, U.formatMoney(syn.minBuyPrice), syn.freeSlots, dealCnt
    )
    UI.SynergyStatusLabel.TextColor3 = (syn.count >= syn.max) and Theme.Green or (Settings.AutoSynergyDeals and Theme.Gold or Theme.SubText)
end

-- ==========================================
-- UI LAWAS BAGIAN B: 5 TAB IDENTIK PANEL LAMAMU + 5 PRESET INTI & KONTROL V5.4
-- ==========================================
do
    local PageAuto     = UIKit.Pages.Auto
    local PageOps      = UIKit.Pages.Ops
    local PageMarket   = UIKit.Pages.Market
    local PageProyeksi = UIKit.Pages.Proyeksi
    local PageMisc     = UIKit.Pages.Misc
    local mk, addCorner, addStroke = UIKit.mk, UIKit.addCorner, UIKit.addStroke

    -- === QUICK 1-CLICK PRESET DROPDOWN CARD (5 PRESET INTI V5.4 — DEFAULT: PRESET 1) ===
    do
        local selectedIdx, dropdownOpen, applyVer = 1, false, 0
        local optionButtons = {}

        local PresetCard = mk("Frame", { Name = "PresetCard", BackgroundColor3 = Theme.Header, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, PageAuto)
        addCorner(PresetCard, 8); addStroke(PresetCard, Theme.Accent, 1.2)
        mk("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, PresetCard)
        mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 7) }, PresetCard)

        mk("TextLabel", { LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16), Font = Enum.Font.GothamBold, Text = "QUICK SETUP V5.4  •  " .. tostring(#Presets) .. " PRESET INTI (0->100 -> 7x ∞ PUMP)", TextColor3 = Theme.Gold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, PresetCard)

        local DropTrigger = mk("TextButton", { LayoutOrder = 2, AutoButtonColor = false, BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 36), Text = "" }, PresetCard)
        addCorner(DropTrigger, 7); local DropTriggerStroke = addStroke(DropTrigger, Theme.Border, 1)

        local SelectedLbl = mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -38, 1, 0), Font = Enum.Font.GothamBold, Text = Presets[selectedIdx].name, TextColor3 = Theme.Text, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, DropTrigger)
        local ArrowLbl = mk("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 0), Size = UDim2.new(0, 22, 1, 0), Font = Enum.Font.GothamBold, Text = "▼", TextColor3 = Theme.Gold, TextSize = 13 }, DropTrigger)

        local DropList = mk("Frame", { LayoutOrder = 3, Visible = false, BackgroundColor3 = Theme.Bg, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, PresetCard)
        addCorner(DropList, 7); addStroke(DropList, Theme.Border, 1)
        mk("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, DropList)
        mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5) }, DropList)

        local DescBox = mk("Frame", { LayoutOrder = 4, BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, PresetCard)
        addCorner(DescBox, 7); addStroke(DescBox, Theme.Border, 1)
        mk("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, DescBox)
        local DescLbl = mk("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.GothamMedium, Text = "Keterangan: " .. Presets[selectedIdx].desc, TextColor3 = Theme.SubText, TextSize = 12, LineHeight = 1.2, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, DescBox)

        local ApplyBtn = mk("TextButton", { LayoutOrder = 5, AutoButtonColor = true, BackgroundColor3 = Theme.Green, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 38), Font = Enum.Font.GothamBold, Text = "▶ Aktifkan Preset Ini (1x Klik)", TextColor3 = Theme.Text, TextSize = 14 }, PresetCard)
        addCorner(ApplyBtn, 7)

        local function refreshDropdown()
            local cur = Presets[selectedIdx]
            SelectedLbl.Text, DescLbl.Text = cur.name, "Keterangan: " .. cur.desc
            ArrowLbl.Text = dropdownOpen and "▲" or "▼"
            DropList.Visible = dropdownOpen
            DropTriggerStroke.Color = dropdownOpen and Theme.Accent or Theme.Border
            for idx, it in ipairs(optionButtons) do
                local sel = (idx == selectedIdx)
                it.btn.BackgroundColor3 = sel and Theme.Header or Theme.Card
                it.stroke.Color = sel and Theme.Accent or Theme.Border
                it.title.TextColor3 = sel and Theme.Gold or Theme.Text
            end
        end

        for idx, preset in ipairs(Presets) do
            local optBtn = mk("TextButton", { LayoutOrder = idx, AutoButtonColor = false, BackgroundColor3 = Theme.Card, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = "" }, DropList)
            addCorner(optBtn, 6); local optStroke = addStroke(optBtn, Theme.Border, 1)
            mk("UIPadding", { PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 7), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, optBtn)
            mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, optBtn)
            local optTitle = mk("TextLabel", { LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 17), Font = Enum.Font.GothamBold, Text = preset.name, TextColor3 = Theme.Text, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, optBtn)
            mk("TextLabel", { LayoutOrder = 2, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.GothamMedium, Text = preset.short, TextColor3 = Theme.SubText, TextSize = 12, LineHeight = 1.15, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left }, optBtn)
            optionButtons[idx] = { btn = optBtn, stroke = optStroke, title = optTitle }
            U.addConn(optBtn.Activated:Connect(function() selectedIdx, dropdownOpen = idx, false; refreshDropdown() end))
        end

        U.addConn(DropTrigger.Activated:Connect(function() dropdownOpen = not dropdownOpen; refreshDropdown() end))
        U.addConn(ApplyBtn.Activated:Connect(function()
            local chosen = Presets[selectedIdx]
            dropdownOpen = false; refreshDropdown()
            UIKit.applyPreset(chosen)
            refreshSynergyStatusUI(Runtime.LatestState)
            pcall(Kite.refreshStatusUI, Runtime.LatestState)
            applyVer = applyVer + 1; local myVer = applyVer
            ApplyBtn.Text, ApplyBtn.BackgroundColor3 = "✓ Aktif: " .. chosen.name, Theme.Accent
            task.delay(1.8, function()
                if Runtime.Alive and applyVer == myVer and ApplyBtn.Parent then
                    ApplyBtn.Text, ApplyBtn.BackgroundColor3 = "▶ Aktifkan Preset Ini (1x Klik)", Theme.Green
                end
            end)
        end))
        refreshDropdown()

        UIKit.syncPresetDropdown = function(presetName)
            for idx, p in ipairs(Presets) do
                if p.name == presetName then
                    selectedIdx, dropdownOpen = idx, false
                    refreshDropdown()
                    return
                end
            end
        end
    end

    -- Status Bar 1: Debt-Kiting Blitz Monitor (V5.4)
    UI.KiteStatusLabel = mk("TextLabel", {
        Name = "DebtKiteMonitor", BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 34), Font = Enum.Font.GothamBold,
        Text = "Debt-Kiting [OFF]: Menunggu data grup (>=3 prsh & Finance Lv1+)...", TextColor3 = Theme.SubText,
        TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
    }, PageAuto)
    addCorner(UI.KiteStatusLabel, 7); addStroke(UI.KiteStatusLabel, Theme.Gold, 1.1)
    mk("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, UI.KiteStatusLabel)

    -- Status Bar 2: Director Mood Monitor
    UI.DirectorMoodLabel = mk("TextLabel", {
        Name = "DirectorMoodMonitor", BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 34), Font = Enum.Font.GothamBold,
        Text = "Boardroom: Menunggu data 3-4 Directors...", TextColor3 = Theme.SubText,
        TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
    }, PageAuto)
    addCorner(UI.DirectorMoodLabel, 7); addStroke(UI.DirectorMoodLabel, Theme.Border, 1)
    mk("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, UI.DirectorMoodLabel)

    -- Status Bar 3: Early Synergy Monitor
    UI.SynergyStatusLabel = mk("TextLabel", {
        Name = "SynergyMonitor", BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 34), Font = Enum.Font.GothamBold,
        Text = "Early Synergy [OFF]: 0/5 (+0% Rev) · Menunggu scan...", TextColor3 = Theme.SubText,
        TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
    }, PageAuto)
    addCorner(UI.SynergyStatusLabel, 7); addStroke(UI.SynergyStatusLabel, Theme.Gold, 1)
    mk("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, UI.SynergyStatusLabel)

    -- === V5.4 DEBT-KITING BLITZ & 7x ∞ PUMP CONTROLS ===
    UIKit.addToggle(PageAuto, "⚡ V5.4: Auto Debt-Kiting Blitz (3+ Prsh Leverage Loop)", Settings.AutoDebtKite, function(v)
        Settings.AutoDebtKite = v
        if v and Settings.AutoRepayLoan and UIControls.AutoRepayLoan then
            UIControls.AutoRepayLoan.set(false, false)
        end
        pcall(Kite.refreshStatusUI, Runtime.LatestState)
        U.pushLog(v and "⚡ Debt-Kiting Blitz V5.4 AKTIF (Valuation Gate + Shield)" or "Debt-Kiting Blitz NONAKTIF")
    end, "AutoDebtKite")

    UIKit.addCycle(PageAuto, "Smart Cap Target Kas Kiting", {
        { label = "$500M (Cepat T6 Awal)", value = 500000000 },
        { label = "$5B (Full Pair T6)", value = 5000000000 },
        { label = "$25B (Privat Blitz)", value = 25000000000 },
        { label = "$150B (Proxy / Endgame)", value = 150000000000 },
        { label = "$600B (Max Oracle Sweep)", value = 600000000000 },
        { label = "$10T (Mega-IPO +1 Legacy Instan)", value = 10000000000000 },
        { label = "$100T (Global Titan $15T)", value = 100000000000000 },
        { label = "$1Qa (Mega-IPO $150T)", value = 1000000000000000 },
        { label = "$10Qa (🚀 Interplanetary CEO)", value = 10000000000000000 },
        { label = "$100Qa (🚀 Super CEO $15Qa)", value = 100000000000000000 },
        { label = "$1Qi (🚀 Infinite Cap $150Qa)", value = 1000000000000000000 },
    }, 3, function(v)
        Settings.KiteTargetCash = v
        pcall(Kite.refreshStatusUI, Runtime.LatestState)
    end, "KiteTargetCash")

    UIKit.addToggle(PageAuto, "∞ Mode Infinite Pumping (Pasca 100/100 Legacy)", Settings.KiteInfinitePump, function(v)
        Settings.KiteInfinitePump = v
        pcall(Kite.refreshStatusUI, Runtime.LatestState)
        pcall(Stock.refreshMonitorUI, Runtime.LatestState)
    end, "KiteInfinitePump")

    UIKit.addToggle(PageAuto, "🔮 7x Parallel ∞ Oracle Sweep (6 Sub Tahan $750B)", Settings.SubInfiniteSweep, function(v)
        Settings.SubInfiniteSweep = v
        pcall(Kite.refreshStatusUI, Runtime.LatestState)
        pcall(Stock.refreshMonitorUI, Runtime.LatestState)
        U.pushLog(v and "🔮 7x Parallel ∞ Sweep AKTIF (Main + 6 Sub = $5.25T aktif)" or "7x Parallel Sub Sweep OFF")
    end, "SubInfiniteSweep")

    UIKit.addCycle(PageAuto, "🚀 Target Mega-IPO saat 100/100 Legacy", {
        { label = "$10Qa (+$1.5Qa · Interplanetary CEO)", value = 10000000000000000 },
        { label = "$100Qa (+$15Qa · Super Push)", value = 100000000000000000 },
        { label = "$1Qi (+$150Qa · Ultra Push)", value = 1000000000000000000 },
    }, 1, function(v) Settings.EndgameMegaIPOCap = v end, "EndgameMegaIPOCap")

    UIKit.addCycle(PageAuto, "Anti-Overdraft Shield Cangkang", {
        { label = "1.0% Utang (Ketat)", value = 0.010 },
        { label = "1.5% Utang (Ideal / Rek)", value = 0.015 },
        { label = "2.5% Utang (Aman Ekstra)", value = 0.025 },
        { label = "4.0% Utang (Ultra Aman)", value = 0.040 },
    }, 2, function(v) Settings.KiteShellCushionPct = v end, "KiteShellCushionPct")

    UIKit.addToggle(PageAuto, "🏦 Kiting Snowball: Auto Finance R&D -> Lv 10", Settings.KiteAutoFinance, function(v) Settings.KiteAutoFinance = v end, "KiteAutoFinance")
    UIKit.addToggle(PageAuto, "🔮 Combo Debt-Kited Oracle (Putar 90-100% Kas)", Settings.KiteAutoOracleCombo, function(v) Settings.KiteAutoOracleCombo = v end, "KiteAutoOracleCombo")
    UIKit.addToggle(PageAuto, "🚀 Combo Mega-Inflated Main IPO (Gate 85%/72% Val)", Settings.KiteInflatedIPO, function(v) Settings.KiteInflatedIPO = v end, "KiteInflatedIPO")
    UIKit.addToggle(PageAuto, "🧹 Smart Auto-Unwind & Instant Full Unwind", Settings.KiteAutoUnwind, function(v) Settings.KiteAutoUnwind = v end, "KiteAutoUnwind")

    UIKit.addButton(PageAuto, "⚡ Jalankan Debt-Kiting Blitz Sekarang (1x)", Theme.Gold, function()
        local st = U.getFreshState()
        if not st or st.isSub == true then U.pushLog("Switch ke Main Company dulu untuk Debt-Kiting Blitz!"); return end
        if Runtime.BotPaused then U.pushLog("Mesin sedang STOP! Klik JALANKAN MESIN di atas dulu."); return end
        Kite.runBlitz(st, true)
    end)

    UIKit.addButton(PageAuto, "🧹 Auto-Unwind: Lunasi Utang Terbesar Sekarang", Theme.Accent, function()
        local st = U.getFreshState()
        if not st or st.isSub == true then U.pushLog("Switch ke Main Company dulu untuk Auto-Unwind!"); return end
        if Runtime.BotPaused then U.pushLog("Mesin sedang STOP! Klik JALANKAN MESIN di atas dulu."); return end
        if not Kite.runAutoUnwind(st, true) then
            U.pushLog("Auto-Unwind: Tidak ada utang / kas Main belum cukup")
        end
    end)

    -- === AUTO TAB CONTROLS (SEMUA 7 CELAH TERINTEGRASI) ===
    UIKit.addCycle(PageAuto, "Cash Reserve (Minimum Disimpan)", {
        { label = "0% (All-in 100%)", value = 0 }, { label = "10% (Leverage)", value = 0.10 },
        { label = "15% (Safe)", value = 0.15 }, { label = "30% (Medium)", value = 0.30 }, { label = "50% (High)", value = 0.50 },
    }, 1, function(v) Settings.ReservePct = v; pcall(Stock.refreshMonitorUI, Runtime.LatestState) end, "ReservePct")

    UIKit.addCycle(PageAuto, "Automation Speed", {
        { label = "1.5s (Fast)", value = 1.5 }, { label = "2.0s (Balanced)", value = 2.0 }, { label = "4.0s (Eco)", value = 4.0 },
    }, 1, function(v) Settings.LoopDelay = v end, "LoopDelay")

    UIKit.addToggle(PageAuto, "Auto Claim Daily & Goals", Settings.AutoDailyGoals, function(v) Settings.AutoDailyGoals = v end, "AutoDailyGoals")
    UIKit.addToggle(PageAuto, "Auto Build Units (Bulk 10x + Exact Crowding)", Settings.AutoBuild, function(v) Settings.AutoBuild = v end, "AutoBuild")
    UIKit.addCycle(PageAuto, "Auto Build Strategy", {
        { label = "Smart (Fac+Store+Media)", value = "Smart" },
        { label = "Pair Only (Fac + Store)", value = "Pair" },
        { label = "Custom (Ikut Pilihan Ops)", value = "Custom" },
    }, 1, function(v) Settings.AutoBuildMode = v end, "AutoBuildMode")
    UIKit.addToggle(PageAuto, "🏭 Celah #1: Co-Location Pabrik (0% Ongkir Lokal)", Settings.AutoCoLocateFactories, function(v)
        Settings.AutoCoLocateFactories = v
        U.pushLog(v and "Celah #1 Co-Location Pabrik AKTIF (0% ongkir se-region)" or "Pabrik default ke AS")
    end, "AutoCoLocateFactories")
    UIKit.addToggle(PageAuto, "🏠 Celah #7: Real Estate Index Arbitrage", Settings.AutoPropertyArbitrage, function(v)
        Settings.AutoPropertyArbitrage = v
        U.pushLog(v and "Celah #7 Property Index Arbitrage AKTIF" or "Property Index Arbitrage OFF")
    end, "AutoPropertyArbitrage")
    UIKit.addToggle(PageAuto, "Auto Replace Low-Tier (Anti-Deadlock)", Settings.AutoReplaceOld, function(v) Settings.AutoReplaceOld = v end, "AutoReplaceOld")
    UIKit.addToggle(PageAuto, "Auto Upgrade Units (Wave Lvl 2->5)", Settings.AutoUpgrade, function(v) Settings.AutoUpgrade = v end, "AutoUpgrade")
    UIKit.addToggle(PageAuto, "Auto Sync Contracts (Anti-Penalty)", Settings.AutoContracts, function(v) Settings.AutoContracts = v end, "AutoContracts")
    UIKit.addCycle(PageAuto, "Sub Contract Policy", {
        { label = "SafeSurplus (Anti-Penalty)", value = "SafeSurplus" },
        { label = "CancelOnly (No Sub Contract)", value = "CancelOnly" },
        { label = "Normal (Standard Margin)", value = "Normal" },
    }, 1, function(v) Settings.SubContractMode = v end, "SubContractMode")
    UIKit.addToggle(PageAuto, "Auto Buy R&D Research (Payback-Tick PnL)", Settings.AutoResearch, function(v) Settings.AutoResearch = v end, "AutoResearch")

    -- Celah #3: Early Synergy Deals
    UIKit.addToggle(PageAuto, "🤝 Celah #3: Early Synergy Lock (+25% Rev Global)", Settings.AutoSynergyDeals, function(v)
        Settings.AutoSynergyDeals = v
        if v then Runtime.Cooldowns["SynergyDealsScan"] = 0 end
        refreshSynergyStatusUI(Runtime.LatestState)
        U.pushLog(v and "Celah #3 Early Synergy Lock AKTIF (kunci 5/5 = +25% Rev!)" or "Auto-Synergy Deals OFF")
    end, "AutoSynergyDeals")
    UIKit.addCycle(PageAuto, "Max Budget per Synergy Deal", {
        { label = "25% Kas Main", value = 0.25 }, { label = "50% Kas Main (Rek)", value = 0.50 },
        { label = "75% Kas Main", value = 0.75 }, { label = "100% Kas Main (Max)", value = 1.00 },
    }, 2, function(v) Settings.SynergyMaxBudgetPct = v end, "SynergyMaxBudgetPct")
    UIKit.addButton(PageAuto, "🤝 Scan & Beli Early Synergy Deal Sekarang", Theme.Gold, function()
        local st = U.getFreshState()
        if not st or st.isSub == true then U.pushLog("Switch ke Main Company dulu untuk Synergy Deals!"); return end
        local list = Auto.fetchDeals(true)
        refreshSynergyStatusUI(st)
        Runtime.Cooldowns["SynergyDealsScan"] = 0
        Runtime.Cooldowns["BuySynergyDeal"] = 0
        local prev = Settings.AutoSynergyDeals
        Settings.AutoSynergyDeals = true
        local bought = Auto.buySynergyDeals(st)
        Settings.AutoSynergyDeals = prev
        refreshSynergyStatusUI(Runtime.LatestState)
        if not bought then
            local syn = LogicHelper.getSynergyMetrics(st)
            U.pushLog(string.format("Synergy Scan: %d listing · butuh >= %s & slot bebas (%d)", #list, U.formatMoney(syn.minBuyPrice), syn.freeSlots))
        end
    end)

    -- Celah #4: IPO Valuation Timing
    UIKit.addToggle(PageAuto, "Auto IPO (GoPublic di $1M / Mega-IPO)", Settings.AutoIPO, function(v) Settings.AutoIPO = v end, "AutoIPO")
    UIKit.addCycle(PageAuto, "IPO Float % (GoPublic)", {
        { label = "10% Float (Tahan 90% Profit)", value = 0.10 },
        { label = "25% Float (Seimbang)", value = 0.25 },
        { label = "50% Float (Max Modal / Mega-IPO)", value = 0.50 },
    }, 3, function(v) Settings.IPOFloatPct = v end, "IPOFloatPct")
    UIKit.addCycle(PageAuto, "📈 Celah #4: IPO Valuation Timing", {
        { label = "Instant (Segera di $1M)", value = "Instant" },
        { label = "MaxValuation (Tunggu Buff 120x)", value = "MaxValuation" },
        { label = "ProxyLowVal (50% Float Murah)", value = "ProxyLowVal" },
    }, 1, function(v) Settings.IPOTimingMode = v end, "IPOTimingMode")

    -- Celah #6: Megaprojects, Legacy 0->100 Auto-Switch & Weekly Race Reset
    UIKit.addToggle(PageAuto, "Auto Build Megaprojects ($1T Gate)", Settings.AutoMegaproject, function(v)
        Settings.AutoMegaproject = v; if not v then Runtime.MainNeedsEmpireCash, Runtime.MainNextMegaCost = false, 0 end
    end, "AutoMegaproject")
    UIKit.addToggle(PageAuto, "Auto Sell Empire (Legacy Prestige)", Settings.AutoSellEmpire, function(v)
        Settings.AutoSellEmpire = v; if v and Settings.AutoSellEmpireMode ~= "Max24" then Runtime.MainNeedsEmpireCash, Runtime.MainNextMegaCost = false, 0 end
    end, "AutoSellEmpire")
    UIKit.addCycle(PageAuto, "Target Auto Sell Empire", {
        { label = "+1 Poin ($1T · Tercepat)", value = "Fast1" }, { label = "+2 Poin Legacy ($4T)", value = "Fast2" },
        { label = "+3 Poin Legacy ($9T)", value = "Fast3" }, { label = "Tunggu 24/24 Megaproject", value = "Max24" },
    }, 1, function(v)
        Settings.AutoSellEmpireMode = v; if Settings.AutoSellEmpire and v ~= "Max24" then Runtime.MainNeedsEmpireCash, Runtime.MainNextMegaCost = false, 0 end
    end, "AutoSellEmpireMode")
    UIKit.addCycle(PageAuto, "🔥 Batas Stop Spam Legacy", {
        { label = "25 Poin (3.5x Income)", value = 25 },
        { label = "50 Poin (6.0x Income)", value = 50 },
        { label = "100 Poin (11x MAX / Rek)", value = 100 },
    }, 3, function(v) Settings.LegacyTargetPts = v end, "LegacyTargetPts")
    UIKit.addToggle(PageAuto, "🏆 Auto-Switch 7x ∞ Pumping saat Legacy Mentok", Settings.AutoSwitchEndgameAtCap, function(v)
        Settings.AutoSwitchEndgameAtCap = v
    end, "AutoSwitchEndgameAtCap")
    UIKit.addToggle(PageAuto, "🏆 Celah #6: Weekly Race Pre-Reset (Medali #1)", Settings.AutoRaceReset, function(v)
        Settings.AutoRaceReset = v
        U.pushLog(v and "Celah #6 Weekly Race Pre-Reset AKTIF (reset <=5 mnt sebelum ganti minggu)" or "Weekly Race Pre-Reset OFF")
    end, "AutoRaceReset")

    UIKit.addToggle(PageAuto, "Auto Boardroom (CEO Inbox & Rival)", Settings.AutoBoardroom, function(v) Settings.AutoBoardroom = v end, "AutoBoardroom")
    UIKit.addToggle(PageAuto, "Auto Keep 3-4 Director Mood (VH/MC/AO/SL)", Settings.KeepDirectorMood, function(v)
        Settings.KeepDirectorMood = v
        if not v then Runtime.DirectorCashFloor.main, Runtime.DirectorNoDebtHold = 0, false
        elseif Runtime.LatestState then pcall(Auto.syncDirectorCashFloor, Runtime.LatestState) end
        if Runtime.LatestState and UIKit.refreshDirectorMoodUI then UIKit.refreshDirectorMoodUI(Runtime.LatestState) end
        pcall(Stock.refreshMonitorUI, Runtime.LatestState)
    end, "KeepDirectorMood")
    UIKit.addCycle(PageAuto, "Target Mood 3-4 Director", {
        { label = "70+ (Perk Aktif)", value = 70 }, { label = "80+ (Ideal / Rek)", value = 80 },
        { label = "85+ (Tinggi)", value = 85 }, { label = "90+ (Maksimal)", value = 90 },
    }, 2, function(v)
        Settings.DirectorMoodTarget = v
        if Runtime.LatestState and UIKit.refreshDirectorMoodUI then UIKit.refreshDirectorMoodUI(Runtime.LatestState) end
    end, "DirectorMoodTarget")

    UIKit.addToggle(PageAuto, "Auto Repay Bank Loans (Full Repay)", Settings.AutoRepayLoan, function(v)
        Settings.AutoRepayLoan = v
        if v then
            if Settings.AutoTakeLoan and UIControls.AutoTakeLoan then UIControls.AutoTakeLoan.set(false, false) end
            if Settings.AutoDebtKite and UIControls.AutoDebtKite then UIControls.AutoDebtKite.set(false, false) end
            if Settings.SmartGradualRepay and UIControls.SmartGradualRepay then UIControls.SmartGradualRepay.set(false, false) end
            U.pushLog("Full Repay ON (Auto Utang, Debt-Kiting & Cicil Berkala dimatikan)")
        end
    end, "AutoRepayLoan")
    UIKit.addToggle(PageAuto, "Auto Take Loan (Double-Pass +3%)", Settings.AutoTakeLoan, function(v)
        Settings.AutoTakeLoan = v
        if v and Settings.AutoRepayLoan and UIControls.AutoRepayLoan then
            UIControls.AutoRepayLoan.set(false, false); U.pushLog("Auto Take Loan ON (Full Repay OFF)")
        end
    end, "AutoTakeLoan")
    UIKit.addCycle(PageAuto, "Target Utang Bank", {
        { label = "50% Credit Line", value = 0.50 }, { label = "75% Credit Line", value = 0.75 }, { label = "100% Credit Line (Max)", value = 1.00 },
    }, 3, function(v) Settings.LoanTargetPct = v end, "LoanTargetPct")
    UIKit.addToggle(PageAuto, "Smart Gradual Repay (Berkala saat Maxed)", Settings.SmartGradualRepay, function(v)
        Settings.SmartGradualRepay = v
        if v and Settings.AutoRepayLoan and UIControls.AutoRepayLoan then
            UIControls.AutoRepayLoan.set(false, false); U.pushLog("Cicil Berkala ON (Full Repay OFF)")
        end
    end, "SmartGradualRepay")
    UIKit.addCycle(PageAuto, "Porsi Cicilan Berkala", {
        { label = "10% Surplus", value = 0.10 }, { label = "15% Surplus", value = 0.15 },
        { label = "20% Surplus (Rek)", value = 0.20 }, { label = "30% Surplus (Cepat)", value = 0.30 },
    }, 3, function(v) Settings.GradualRepayPct = v end, "GradualRepayPct")
    UIKit.addCycle(PageAuto, "Interval Cicilan Berkala", {
        { label = "Tiap 5 Tick (2.5 mnt)", value = 5 }, { label = "Tiap 8 Tick (4 mnt)", value = 8 },
        { label = "Tiap 12 Tick (6 mnt)", value = 12 }, { label = "Tiap 15 Tick (7.5 mnt)", value = 15 },
    }, 2, function(v) Settings.GradualRepayEveryTicks = v end, "GradualRepayEveryTicks")

    UIKit.addToggle(PageAuto, "Auto Free Rewards (Group/Fav/Club Warp)", Settings.AutoFreeRewards, function(v) Settings.AutoFreeRewards = v end, "AutoFreeRewards")
    UIKit.addToggle(PageAuto, "⚡ Celah #7: Buff-Stacking Club Warp (+60%)", Settings.BuffStackClubWarp, function(v) Settings.BuffStackClubWarp = v end, "BuffStackClubWarp")
    UIKit.addToggle(PageAuto, "Auto-Decline PvP Duels (Anti Popup AFK)", Settings.AutoDeclineDuel, function(v) Settings.AutoDeclineDuel = v end, "AutoDeclineDuel")
    UIKit.addToggle(PageAuto, "Auto-Create Company (HQ ME 15% · Akun Baru)", Settings.AutoCreateCompany, function(v) Settings.AutoCreateCompany = v end, "AutoCreateCompany")
    UIKit.addToggle(PageAuto, "Auto Watch Ads (Profit Rush +50% & Board)", Settings.AutoAds, function(v) Settings.AutoAds = v end, "AutoAds")
    UIKit.addToggle(PageAuto, "Auto Close Ad (Saat Waktu Habis)", Settings.AutoCloseAd, function(v) Settings.AutoCloseAd = v end, "AutoCloseAd")

    -- Subsidiaries + Celah #5 Sub Flipping
    UIKit.addToggle(PageAuto, "Auto Manage Subsidiaries (Safe Skip-Maxed)", Settings.AutoCycleSubs, function(v) Settings.AutoCycleSubs = v end, "AutoCycleSubs")
    UIKit.addToggle(PageAuto, "Auto Fund Subsidiaries (2-Way + 7x Modal + Synergy)", Settings.AutoFundSubs, function(v) Settings.AutoFundSubs = v end, "AutoFundSubs")
    UIKit.addCycle(PageAuto, "Sub Fund Strategy", {
        { label = "SmartTier (Pair Tier Naik)", value = "SmartTier" }, { label = "Aggressive (Boost Max Tier)", value = "Aggressive" },
        { label = "MaxedOverflow (Kickstart+Overflow)", value = "MaxedOverflow" }, { label = "KeepHealthy (Anti-Minus)", value = "KeepHealthy" },
    }, 3, function(v) Settings.SubFundMode = v end, "SubFundMode")
    UIKit.addCycle(PageAuto, "Sub Fund Budget (Main Cash)", {
        { label = "15% Spendable", value = 0.15 }, { label = "25% Spendable", value = 0.25 }, { label = "35% Spendable", value = 0.35 },
        { label = "50% Spendable", value = 0.50 }, { label = "100% Spendable (Overflow)", value = 1.00 },
    }, 5, function(v) Settings.SubFundPct = v end, "SubFundPct")
    UIKit.addButton(PageAuto, "Kirim & Tarik Overflow Subsidiari Sekarang", Theme.Accent, Auto.manualFundAllSubs)
    UIKit.addToggle(PageAuto, "Auto Buy / Found Subsidiaries (Paralel)", Settings.AutoBuySubs, function(v) Settings.AutoBuySubs = v end, "AutoBuySubs")
    UIKit.addCycle(PageAuto, "Sub Buy Mode", {
        { label = "Found Only (ME 15% Tax)", value = "FoundOnly" },
        { label = "Acquire + Found (ME 15%)", value = "AcquireAndFound" },
        { label = "Acquire Best NPC", value = "Acquire" },
    }, 2, function(v) Settings.SubBuyMode = v end, "SubBuyMode")
    UIKit.addButton(PageAuto, "Found Subsidiary Now (HQ ME 15% Tax)", Theme.Green, function()
        local st = Runtime.LatestState
        if type(st) ~= "table" or st.isSub == true then U.pushLog("Switch ke Main Company dulu untuk bikin Sub!"); return end
        local rawCash = (type(st.group) == "table" and tonumber(st.group.mainCash)) or tonumber(st.cash) or 0
        local ok, msg = Auto.tryFoundSubsidiary(st, rawCash)
        if not ok and msg then U.pushLog("FoundSub: " .. tostring(msg)) end
    end)
    UIKit.addToggle(PageAuto, "💸 Celah #5: Subsidiary Flipping (+40% Premium 60t)", Settings.AutoFlipSubs, function(v)
        Settings.AutoFlipSubs = v
        U.pushLog(v and "Celah #5 Sub Flipping AKTIF (panen +40% premium >=60 tick)" or "Sub Flipping OFF")
    end, "AutoFlipSubs")
    UIKit.addToggle(PageAuto, "Auto Sell Subsidiaries (Proteksi Synergy)", Settings.AutoSellSubs, function(v) Settings.AutoSellSubs = v end, "AutoSellSubs")
    UIKit.addCycle(PageAuto, "Sub Sell Mode", {
        { label = "Upgrade Slot (Tukar Besar)", value = "UpgradeSlot" },
        { label = "Losing Only (Rugi/Tick)", value = "Losing" },
        { label = "Both (Upgrade + Rugi)", value = "Both" },
    }, 1, function(v) Settings.SubSellMode = v end, "SubSellMode")

    -- === OPS TAB ===
    UIKit.addToggle(PageOps, "Auto Optimal Store Pricing (Exact Crowding)", Settings.AutoPricing, function(v) Settings.AutoPricing = v end, "AutoPricing")
    UIKit.addCycle(PageOps, "Store Pricing Mode", {
        { label = "Auto Formula (Exact Crowding)", value = "Auto" }, { label = "Fixed 1.05x", value = 1.05 },
        { label = "Fixed 1.15x", value = 1.15 }, { label = "Fixed 1.25x", value = 1.25 }, { label = "Fixed 1.40x", value = 1.40 },
    }, 1, function(v) Settings.PriceMode = v end, "PriceMode")
    UIKit.addCycle(PageOps, "Unit Type", {
        { label = "Factory (Co-Location)", value = "factory" }, { label = "Store (Exact Crowding)", value = "store" },
        { label = "Media (Boost +30%)", value = "media" }, { label = "Real Estate (Index Arb)", value = "property" },
    }, 1, function(v) Settings.SelKind = v end, "SelKind")
    UIKit.addCycle(PageOps, "Unit Tier", {
        { label = "Tier 1", value = 1 }, { label = "Tier 2", value = 2 }, { label = "Tier 3", value = 3 },
        { label = "Tier 4", value = 4 }, { label = "Tier 5", value = 5 }, { label = "Tier 6", value = 6 },
    }, 1, function(v) Settings.SelTier = v end, "SelTier")
    UIKit.addCycle(PageOps, "Region", {
        { label = "AS (Cheap Mat 0.85x)", value = "AS" }, { label = "NA (Max Demand 1.15x)", value = "NA" },
        { label = "EU (High Demand 1.10x)", value = "EU" }, { label = "ME (Low Tax 15%)", value = "ME" }, { label = "SA (Low Wage 0.70x)", value = "SA" },
    }, 1, function(v) Settings.SelRegion = v end, "SelRegion")
    UIKit.addCycle(PageOps, "Product", {
        { label = "Packaged Food", value = "food" }, { label = "Clothing", value = "apparel" }, { label = "Electronics", value = "electronics" },
        { label = "Furniture", value = "furniture" }, { label = "Luxury ($500K)", value = "luxury" }, { label = "Automobiles ($3M)", value = "auto" },
        { label = "Pharma ($25M)", value = "pharma" }, { label = "Clean Energy ($250M)", value = "energy" },
    }, 1, function(v) Settings.SelProd = v end, "SelProd")
    UIKit.addButton(PageOps, "Build Selected Unit Now", Theme.Accent, function()
        local ok, msg = Auto.openUnit(Settings.SelKind, Settings.SelTier, Settings.SelRegion, Settings.SelProd, 1)
        U.pushLog(ok and string.format("Built %s T%d (%s)", Settings.SelKind, Settings.SelTier, Settings.SelRegion) or ("Build failed: " .. tostring(msg or "Check cash/unlock")))
    end)
    UIKit.addButton(PageOps, "Build Optimal Pair: Co-Location Fac + Best Store", Theme.Green, function()
        local st = Runtime.LatestState
        local snap = (type(st) == "table") and LogicHelper.buildCompanySnapshot(st) or nil
        local storeReg = snap and LogicHelper.pickBestStoreRegion(snap, Settings.SelProd, st) or "NA"
        local facReg = snap and LogicHelper.pickBestFactoryRegion(st, snap, Settings.SelProd, Settings.SelTier) or "AS"
        local ok1, m1 = Auto.openUnit("factory", Settings.SelTier, facReg, Settings.SelProd, 1)
        task.wait(0.25)
        local ok2, m2 = Auto.openUnit("store", Settings.SelTier, storeReg, Settings.SelProd, 1)
        U.pushLog(string.format("Pair -> Fac(%s):%s | Store(%s):%s", facReg, tostring(ok1), storeReg, tostring(ok2)))
        if not ok1 and m1 then U.pushLog("Fac err: " .. tostring(m1)) end
        if not ok2 and m2 then U.pushLog("Store err: " .. tostring(m2)) end
    end)
    UIKit.addButton(PageOps, "Force Upgrade All Units Now", Theme.Header, function()
        U.pushLog(U.safeInvoke("UpgradeAll", nil) == true and "UpgradeAll executed!" or "UpgradeAll: tidak cukup cash / max")
    end)

    -- === MARKET TAB (+ 7x PARALLEL SLOPE ORACLE + EXACT PROXY PICKER) ===
    do
        local MarketCard = mk("Frame", { Name = "MarketMonitorCard", BackgroundColor3 = Theme.Header, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 56) }, PageMarket)
        addCorner(MarketCard, 8); addStroke(MarketCard, Theme.Accent, 1.2)
        UI.MarketInfoLabel = mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 7), Size = UDim2.new(1, -24, 0, 20), Font = Enum.Font.GothamBold, Text = "🔮 7x Parallel Slope Oracle V5.4 siap...", TextColor3 = Theme.Gold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, MarketCard)
        UI.MarketSubLabel = mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 29), Size = UDim2.new(1, -24, 0, 18), Font = Enum.Font.GothamMedium, Text = "Alokasi: -- · Main + 6 Subsidiari Siap", TextColor3 = Theme.SubText, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, MarketCard)

        UIKit.addToggle(PageMarket, "Auto NPC Stock Bot (Oracle Peak/Valley)", Settings.AutoStocks, function(v)
            Settings.AutoStocks = v
            U.pushLog(v and "NPC Stock Bot V5.4 AKTIF" or "NPC Stock Bot V5.4 NONAKTIF")
            pcall(Stock.refreshMonitorUI, Runtime.LatestState)
            if Runtime.VisualizerOpen and type(Vis.syncButtons) == "function" then pcall(Vis.syncButtons) end
        end, "AutoStocks")
        UIKit.addToggle(PageMarket, "🔮 Gunakan NPC Future Price Oracle (100% Akurat)", Settings.StockUseOracle, function(v)
            Settings.StockUseOracle = v
            U.pushLog(v and "Mode 🔮 Future Price Oracle AKTIF" or "Mode Dip Swing klasik aktif")
            pcall(Stock.refreshMonitorUI, Runtime.LatestState)
            if Runtime.VisualizerOpen and type(Vis.refreshAll) == "function" then pcall(Vis.refreshAll, Runtime.LatestState) end
        end, "StockUseOracle")
        UIKit.addToggle(PageMarket, "📈 Celah #2: Slope-Rotation & Parkir 95% Tabungan", Settings.StockParkSavings, function(v)
            Settings.StockParkSavings = v
            U.pushLog(v and "Celah #2 Slope Parking AKTIF (uang tabungan diparkir & cair otomatis)" or "Parkir tabungan OFF")
            pcall(Stock.refreshMonitorUI, Runtime.LatestState)
        end, "StockParkSavings")
        UIKit.addToggle(PageMarket, "Subsidiaries Auto Trade NPC Stocks (Main+Subs)", Settings.SubAutoStocks, function(v)
            Settings.SubAutoStocks = v
            U.pushLog(v and "Saham NPC Subsidiari AKTIF (ikut cycle)" or "Saham NPC hanya di Main Company")
            pcall(Stock.refreshMonitorUI, Runtime.LatestState)
        end, "SubAutoStocks")
        UIKit.addSlider(PageMarket, "Alokasi Kas Saham NPC (5% - 100%)", 0.05, 1.00, 0.05, Settings.StockAllocPct,
            function(v) local p = math.floor(v * 100 + 0.5); return p >= 100 and "100% (All-in)" or string.format("%d%%", p) end,
            Theme.Accent, function(v) Settings.StockAllocPct = v; pcall(Stock.refreshMonitorUI, Runtime.LatestState) end, "StockAllocPct")
        UIKit.addSlider(PageMarket, "Fallback Dip <= (saat Oracle OFF: 75% - 96%)", 0.75, 0.96, 0.01, Settings.StockBuyDipPct,
            function(v) return string.format("%d%% Base", math.floor(v * 100 + 0.5)) end,
            Theme.Accent, function(v) Settings.StockBuyDipPct = v; pcall(Stock.refreshMonitorUI, Runtime.LatestState) end, "StockBuyDipPct")
        UIKit.addSlider(PageMarket, "Target Jual All Untung Bersih (+5% - +30%)", 0.05, 0.30, 0.05, Settings.StockSellMinProfitPct,
            function(v) return string.format("+%d%% All", math.floor(v * 100 + 0.5)) end,
            Theme.Green, function(v) Settings.StockSellMinProfitPct = v; pcall(Stock.refreshMonitorUI, Runtime.LatestState) end, "StockSellMinProfitPct")

        local ProxyHeader = mk("Frame", { Name = "ProxyBuyerHeader", BackgroundColor3 = Theme.Header, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 52) }, PageMarket)
        addCorner(ProxyHeader, 8); addStroke(ProxyHeader, Theme.Gold, 1.1)
        mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -24, 0, 18), Font = Enum.Font.GothamBold, Text = "PROXY IPO AUTO-BUYER (1.5s AUTO-FOLLOW) • EXACT 1-SHARE & floatLeft", TextColor3 = Theme.Gold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, ProxyHeader)
        UI.ProxyStatusLabel = mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 26), Size = UDim2.new(1, -24, 0, 18), Font = Enum.Font.GothamMedium, Text = "Proxy Auto-Follow [OFF]: 0 target · Exact 1-Share & floatLeft", TextColor3 = Theme.SubText, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, ProxyHeader)

        UIKit.addToggle(PageMarket, "Auto Borong Saham Proxy (Auto-Follow 1.5s)", Settings.AutoBuyProxy, function(v)
            Settings.AutoBuyProxy = v
            if v then Stock.resetProxyRetryCooldowns() end
            U.pushLog(v and "Proxy Auto-Follow 1.5s AKTIF (Exact 1-Share & floatLeft)" or "Proxy Auto-Buyer NONAKTIF")
            pcall(Stock.refreshMonitorUI, Runtime.LatestState)
            if Runtime.VisualizerOpen and type(Vis.syncButtons) == "function" then pcall(Vis.syncButtons) end
        end, "AutoBuyProxy")

        UIKit.addTextInput(PageMarket, "Whitelist Akun Proxy (Auto-isi UserId / Nama Permanen)", "cth: 9353115886, Serika Funds (atau klik daftar di bawah)", Settings.ProxyWhitelist,
            function(val)
                Settings.ProxyWhitelist = val
                Stock.resetProxyRetryCooldowns()
                pcall(Stock.refreshMonitorUI, Runtime.LatestState)
                if type(Stock.refreshProxyPicker) == "function" then pcall(Stock.refreshProxyPicker, false, true) end
            end,
            function(val)
                Stock.resetProxyRetryCooldowns()
                local _, cnt = Stock.parseProxyWhitelist(val)
                U.pushLog("Proxy Whitelist tersimpan (" .. tostring(cnt) .. " target permanen)")
            end, "ProxyWhitelist")

        UIKit.addSlider(PageMarket, "Alokasi Kas Main Borong Proxy (10% - 100%)", 0.10, 1.00, 0.05, Settings.ProxyAllocPct,
            function(v) local p = math.floor(v * 100 + 0.5); return p >= 100 and "100% (Max)" or string.format("%d%% Kas", p) end,
            Theme.Gold, function(v) Settings.ProxyAllocPct = v end, "ProxyAllocPct")

        -- === LIVE AUTO-FOLLOW PLAYER / PROXY STOCK PICKER ===
        do
            local manualBuyLock = false
            local lastPickerRebuildAt = 0
            local lastPickerSig = ""

            local function isFloatErrLocal(msg)
                if type(msg) ~= "string" then return false end
                local l = string.lower(msg)
                if l:find("cash") or l:find("money") or l:find("fund") or l:find("afford") then return false end
                return l:find("share") or l:find("float") or l:find("avail") or l:find("left") or l:find("remain") or l:find("exceed") or l:find("limit") or l:find("max")
            end

            local PickerCard = mk("Frame", { Name = "ProxyPickerCard", BackgroundColor3 = Theme.Header, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, PageMarket)
            addCorner(PickerCard, 8); addStroke(PickerCard, Theme.Green, 1.1)
            mk("UIPadding", { PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, PickerCard)
            mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, PickerCard)

            local PickerTop = mk("Frame", { LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26) }, PickerCard)
            local PickerTitle = mk("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, -92, 1, 0), Font = Enum.Font.GothamBold, Text = "DAFTAR SAHAM PLAYER DI SERVER (0)", TextColor3 = Theme.Gold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, PickerTop)
            local ScanBtn = mk("TextButton", { AutoButtonColor = true, BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(86, 26), Font = Enum.Font.GothamBold, Text = "🔄 Scan", TextColor3 = Theme.Text, TextSize = 11 }, PickerTop)
            addCorner(ScanBtn, 6)

            mk("TextLabel", { LayoutOrder = 2, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.GothamMedium, Text = "Klik baris = Kunci ID/Nama Permanen (kebal SellEmpire) · ⚡ Beli = Borong instan (cek Unlisted & min 1 lembar)", TextColor3 = Theme.Muted, TextSize = 10, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left }, PickerCard)

            local PickerList = mk("Frame", { LayoutOrder = 3, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, PickerCard)
            mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5) }, PickerList)

            local function toggleTargetForItem(item)
                local wl = Stock.parseProxyWhitelist(Settings.ProxyWhitelist)
                local isNowTargeted = Stock.entryMatchesWhitelist(item.raw, wl)
                local newStr = ""
                if isNowTargeted then
                    local kept = {}
                    for part in tostring(Settings.ProxyWhitelist or ""):gmatch("[^,;\n]+") do
                        local trimmed = part:gsub("^%s+", ""):gsub("%s+$", "")
                        local low = string.lower(trimmed)
                        if low ~= "" and not Stock.entryMatchesToken(item.raw, low) then
                            table.insert(kept, trimmed)
                        end
                    end
                    newStr = table.concat(kept, ", ")
                    U.pushLog("Proxy Target DIHAPUS: " .. item.displayName)
                else
                    local saveTok = (item.permToken ~= "") and item.permToken or item.keyStr
                    local cur = tostring(Settings.ProxyWhitelist or ""):gsub("^%s+", ""):gsub("%s+$", "")
                    newStr = (cur ~= "") and (cur .. ", " .. saveTok) or saveTok
                    U.pushLog(string.format("Proxy Auto-Follow AKTIF: %s [%s: %s]", item.displayName, item.permKind, saveTok))
                end

                lastPickerSig = ""
                if UIControls.ProxyWhitelist and type(UIControls.ProxyWhitelist.set) == "function" then
                    UIControls.ProxyWhitelist.set(newStr, true)
                else
                    Settings.ProxyWhitelist = newStr
                    Stock.resetProxyRetryCooldowns()
                    pcall(Stock.refreshMonitorUI, Runtime.LatestState)
                    pcall(Stock.refreshProxyPicker, false, true)
                end
            end

            local function buyProxyInstant(item, btnRef)
                if manualBuyLock then return end
                if item.unlisted then
                    U.pushLog("Beli Instan: " .. item.displayName .. " sedang tidak listed (Unlisted)")
                    return
                end
                if item.avail ~= nil and item.avail < 1 then
                    U.pushLog("Beli Instan: Saham " .. item.displayName .. " sudah habis (floatLeft = 0)")
                    return
                end
                local st = U.getFreshState()
                if not st then U.pushLog("Menunggu state perusahaan..."); return end
                if st.isSub == true then U.pushLog("Switch ke Main Company dulu untuk beli saham Proxy!"); return end

                local cid = U.getCid(st)
                local fee = tonumber(GameConfig.SHARE_FEE) or 0.0025
                local alloc = math.clamp(U.roundStep(tonumber(Settings.ProxyAllocPct) or 0.80, 0.05), 0.10, 1.00)
                local rawCash = tonumber(st.cash) or 0
                local spent = (Runtime.LocalSpentCid == cid) and Runtime.LocalSpentCash or 0
                local effCash = math.max(0, rawCash - spent)
                local dirFloor = Settings.KeepDirectorMood and (tonumber(Runtime.DirectorCashFloor.main) or 0) or 0
                local resFloor = (alloc >= 0.95) and 0 or (rawCash * Settings.ReservePct)
                local safeCash = math.max(0, effCash - math.max(resFloor, U.getOperatingCushion(st), dirFloor))
                local budget = math.floor(safeCash * alloc)
                local minOrder = item.minOrder or Stock.getMinOrderCash(item.price, true)

                if budget < minOrder or safeCash < minOrder then
                    U.pushLog(string.format("Beli Instan gagal: butuh min %s untuk 1 lembar (budget %s)", U.formatMoney(minOrder), U.formatMoney(budget)))
                    return
                end

                local maxCash = (item.avail and item.avail >= 1) and math.floor((item.avail * item.price) / math.max(0.01, 1 - fee)) or budget
                local spend = math.floor(math.min(budget, safeCash, maxCash))
                if spend < minOrder then
                    U.pushLog("Beli Instan: Sisa nilai floatLeft " .. item.displayName .. " < min 1 lembar")
                    return
                end

                manualBuyLock = true
                if btnRef and btnRef.Parent then btnRef.Text = "..." end
                local prevTime = Runtime.LastStateTime
                local ok, r2, r3, r4, tryAmt = false, nil, nil, nil, spend
                for attempt = 1, 10 do
                    ok, r2, r3, r4 = U.safeInvoke("BuyShares", item.key, tryAmt)
                    if ok == true then break end
                    if attempt < 10 and tryAmt > minOrder and isFloatErrLocal(r2) then
                        local nxt = math.max(minOrder, math.floor(tryAmt * 0.5))
                        if nxt == tryAmt then break end
                        tryAmt = nxt; task.wait(0.05)
                    else break end
                end
                manualBuyLock = false
                if btnRef and btnRef.Parent then btnRef.Text = "⚡ Beli" end

                if ok == true then
                    local used = tonumber(r3) or tonumber(r4) or tryAmt
                    U.trackSpend(st, used, false)
                    U.setBotActivity(string.format("Beli Instan Proxy %s (%s)", item.displayName, U.formatMoney(used)))
                    U.pushLog(string.format("PROXY BELI INSTAN %s (%s) @ %s [HOLD]", item.displayName, U.formatMoney(used), U.formatSharePrice(item.price)))
                    local upd = U.waitForStateUpdate(prevTime, 0.55, cid)
                    pcall(Stock.refreshMonitorUI, upd or st, Runtime.CachedMarket)
                    lastPickerSig = ""
                    task.delay(0.25, function() if Runtime.Alive then pcall(Stock.refreshProxyPicker, true, true) end end)
                else
                    U.pushLog(string.format("Beli %s gagal: %s", item.displayName, tostring(r2 or "Tidak tersedia")))
                end
            end

            function Stock.refreshProxyPicker(forceFetch, bypassThrottle)
                if not PickerList or not PickerList.Parent then return end
                local now = os.clock()
                if not forceFetch and not bypassThrottle and (now - lastPickerRebuildAt) < 2.5 then
                    return
                end

                local _, rawMarket = Stock.getMarketData(forceFetch == true)
                local st = Runtime.LatestState
                local wl = Stock.parseProxyWhitelist(Settings.ProxyWhitelist)
                local proxyHeld = (type(st) == "table") and Stock.extractProxyHoldings(st.holdings) or {}

                local items = {}
                if type(rawMarket) == "table" then
                    for _, v in pairs(rawMarket) do
                        if type(v) == "table" and v.kind ~= "npc" then
                            local buyKey = (v.key ~= nil and v.key ~= "") and v.key or v.id
                            local keyStr = (buyKey ~= nil) and tostring(buyKey) or ""
                            local price = tonumber(v.price) or 0
                            if keyStr ~= "" and price > 0 and not Stock.isSelfMarketEntry(v, st) then
                                local sym = tostring(v.sym or v.ticker or "")
                                local nm = tostring(v.name or v.company or sym or keyStr)
                                local vOwn = v.owner or v.ownerName or v.playerName or v.player or v.username or v.displayName or v.userId or v.ownerId
                                local ownStr = (vOwn ~= nil and tostring(vOwn) ~= "") and tostring(vOwn) or ""
                                local avail = Stock.getFloatLeft(v)
                                local floatPct = tonumber(v.float)
                                local unlisted = (v.unlisted == true)
                                local minOrder = Stock.getMinOrderCash(price, true)
                                local netPerTick = tonumber(v.net) or 0
                                local isOnline = (v.online == true)
                                local h = proxyHeld[keyStr] or (sym ~= "" and proxyHeld[sym]) or proxyHeld[nm]
                                local disp = (sym ~= "" and sym ~= nm) and (nm .. " [" .. sym .. "]") or nm
                                local permToken, permKind = Stock.getPermanentToken(v)
                                local hasActiveFloat = (not unlisted) and ((avail ~= nil and avail >= 1) or (avail == nil and floatPct ~= nil and floatPct > 0 and floatPct <= 1))

                                table.insert(items, {
                                    raw = v, key = buyKey, keyStr = keyStr,
                                    displayName = disp, owner = ownStr, price = price,
                                    avail = avail, floatPct = floatPct, unlisted = unlisted,
                                    minOrder = minOrder, hasActiveFloat = hasActiveFloat,
                                    netPerTick = netPerTick, isOnline = isOnline,
                                    permToken = permToken, permKind = permKind,
                                    heldVal = (h and tonumber(h.value)) or 0,
                                    heldShares = (h and tonumber(h.shares)) or 0,
                                    targeted = Stock.entryMatchesWhitelist(v, wl),
                                })
                            end
                        end
                    end
                end

                table.sort(items, function(a, b)
                    if a.targeted ~= b.targeted then return a.targeted end
                    if a.hasActiveFloat ~= b.hasActiveFloat then return a.hasActiveFloat end
                    if a.price ~= b.price then return a.price < b.price end
                    return string.lower(a.displayName) < string.lower(b.displayName)
                end)

                local sigParts = { tostring(#items) }
                for _, it in ipairs(items) do
                    table.insert(sigParts, string.format("%s|%s|%s|%.5f|%s|%.0f|%.0f|%s",
                        it.keyStr, it.targeted and "1" or "0", it.unlisted and "U" or "L", it.price,
                        tostring(it.avail or it.floatPct or ""), it.heldVal, it.netPerTick, it.permToken))
                end
                local curSig = table.concat(sigParts, ";")
                if not bypassThrottle and curSig == lastPickerSig then
                    lastPickerRebuildAt = now
                    return
                end
                lastPickerSig = curSig
                lastPickerRebuildAt = now

                PickerTitle.Text = string.format("DAFTAR SAHAM PLAYER DI SERVER (%d)", #items)
                for _, ch in ipairs(PickerList:GetChildren()) do
                    if not ch:IsA("UIListLayout") then ch:Destroy() end
                end

                if #items == 0 then
                    local emptyLbl = mk("TextLabel", {
                        BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0,
                        Size = UDim2.new(1, 0, 0, 38), Font = Enum.Font.GothamMedium,
                        Text = "Belum ada saham Player/Proxy lain yang IPO di server ini. Klik 🔄 Scan setelah Proxy IPO.",
                        TextColor3 = Theme.Muted, TextSize = 11, TextWrapped = true,
                    }, PickerList)
                    addCorner(emptyLbl, 6); addStroke(emptyLbl, Theme.Border, 1)
                    mk("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, emptyLbl)
                    return
                end

                for idx, it in ipairs(items) do
                    local soldOut = it.unlisted or (it.avail ~= nil and it.avail < 1)
                    local row = mk("Frame", {
                        LayoutOrder = idx, BackgroundColor3 = it.targeted and Color3.fromRGB(20, 44, 42) or Theme.CardDark,
                        BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 52),
                    }, PickerList)
                    addCorner(row, 6); addStroke(row, it.targeted and Theme.Green or Theme.Border, 1)

                    local selBtn = mk("TextButton", {
                        AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0,
                        Size = UDim2.new(1, -76, 1, 0), Text = "",
                    }, row)

                    local badge = it.targeted and "[✓ AUTO] " or "[+ TARGET] "
                    local onlineDot = it.isOnline and "● " or ""
                    local ownSuffix = (it.owner ~= "") and (" · " .. it.owner) or ""
                    mk("TextLabel", {
                        BackgroundTransparency = 1, Position = UDim2.fromOffset(9, 4), Size = UDim2.new(1, -12, 0, 17),
                        Font = Enum.Font.GothamBold, Text = badge .. onlineDot .. it.displayName .. ownSuffix,
                        TextColor3 = it.targeted and Theme.Green or Theme.Text, TextSize = 12,
                        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                    }, selBtn)

                    local extra = ""
                    if it.unlisted then
                        extra = " · Unlisted"
                    elseif it.avail ~= nil and it.avail < 1 then
                        extra = " · Habis (0)"
                    elseif it.avail ~= nil then
                        extra = " · Sisa " .. U.formatMoney(it.avail * it.price)
                    elseif it.floatPct and it.floatPct > 0 and it.floatPct <= 1 then
                        extra = string.format(" · Float %.0f%%", it.floatPct * 100)
                    end
                    local minTxt = (it.minOrder > 100) and (" · Min " .. U.formatMoney(it.minOrder)) or ""
                    local netTxt = (it.netPerTick > 0) and (" · Net " .. U.formatMoney(it.netPerTick) .. "/t") or ""
                    local heldTxt = (it.heldVal > 0) and (" · Pegang " .. U.formatMoney(it.heldVal)) or ""
                    local followTxt = (it.permToken ~= "") and (" · Follow[" .. it.permKind .. "]: " .. it.permToken) or ""

                    mk("TextLabel", {
                        BackgroundTransparency = 1, Position = UDim2.fromOffset(9, 24), Size = UDim2.new(1, -12, 0, 14),
                        Font = Enum.Font.GothamMedium, Text = "Harga: " .. U.formatSharePrice(it.price) .. extra .. minTxt .. netTxt,
                        TextColor3 = Theme.SubText, TextSize = 10,
                        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                    }, selBtn)

                    mk("TextLabel", {
                        BackgroundTransparency = 1, Position = UDim2.fromOffset(9, 37), Size = UDim2.new(1, -12, 0, 12),
                        Font = Enum.Font.GothamMedium, Text = (it.targeted and "Kebal SellEmpire" or "Klik utk Auto-Follow") .. followTxt .. heldTxt,
                        TextColor3 = it.targeted and Theme.Gold or Theme.Muted, TextSize = 9,
                        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                    }, selBtn)

                    local buyBtn = mk("TextButton", {
                        AutoButtonColor = not soldOut,
                        BackgroundColor3 = soldOut and Theme.Border or Theme.Gold, BorderSizePixel = 0,
                        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -7, 0.5, 0),
                        Size = UDim2.fromOffset(62, 34), Font = Enum.Font.GothamBold,
                        Text = it.unlisted and "Off" or (soldOut and "Habis" or "⚡ Beli"),
                        TextColor3 = soldOut and Theme.Muted or Color3.fromRGB(14, 21, 37), TextSize = 11,
                    }, row)
                    addCorner(buyBtn, 6)

                    selBtn.Activated:Connect(function() task.spawn(toggleTargetForItem, it) end)
                    buyBtn.Activated:Connect(function()
                        if not soldOut then task.spawn(buyProxyInstant, it, buyBtn) end
                    end)
                end
            end

            U.addConn(ScanBtn.Activated:Connect(function()
                ScanBtn.Text = "..."
                task.spawn(function()
                    pcall(Stock.refreshProxyPicker, true, true)
                    pcall(Stock.refreshMonitorUI, Runtime.LatestState, Runtime.CachedMarket)
                    if ScanBtn and ScanBtn.Parent then ScanBtn.Text = "🔄 Scan" end
                end)
            end))

            if UIKit.TabButtons.Market then
                U.addConn(UIKit.TabButtons.Market.Activated:Connect(function()
                    task.spawn(function() pcall(Stock.refreshProxyPicker, true, true) end)
                end))
            end
        end
    end

    -- === PROYEKSI TAB ===
    do
        local ActCard = mk("Frame", { Name = "000_LiveActivityCard", BackgroundColor3 = Theme.Header, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, PageProyeksi)
        addCorner(ActCard, 8); addStroke(ActCard, Theme.Green, 1.2)
        mk("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, ActCard)
        mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, ActCard)
        UI.Proj.ActivityPhase = mk("TextLabel", { LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 17), Font = Enum.Font.GothamBold, Text = Runtime.BotActivity.phaseText, TextColor3 = Runtime.BotActivity.phaseColor, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, ActCard)
        UI.Proj.ActivityAction = mk("TextLabel", { LayoutOrder = 2, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.GothamMedium, Text = Runtime.BotActivity.actionText, TextColor3 = Theme.Text, TextSize = 12, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left }, ActCard)
        UI.Proj.ActivityProgress = mk("TextLabel", { LayoutOrder = 3, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 15), Font = Enum.Font.GothamMedium, Text = Runtime.BotActivity.progressText, TextColor3 = Theme.Muted, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, ActCard)

        local ProjectionHorizons = {
            { ticks = 5, title = "+5 Tick", sub = "2.5 mnt" }, { ticks = 10, title = "+10 Tick", sub = "5 mnt" },
            { ticks = 30, title = "+30 Tick", sub = "15 mnt · 1 Bln" }, { ticks = 60, title = "+60 Tick", sub = "30 mnt" },
            { ticks = 120, title = "+120 Tick", sub = "1 Jam" }, { ticks = 240, title = "+240 Tick", sub = "2 Jam" },
        }

        local SummaryCard = mk("Frame", { Name = "ProjSummary", BackgroundColor3 = Theme.Header, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, PageProyeksi)
        addCorner(SummaryCard, 8); addStroke(SummaryCard, Theme.Accent, 1.2)
        mk("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, SummaryCard)
        mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5) }, SummaryCard)
        mk("TextLabel", { LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16), Font = Enum.Font.GothamBold, Text = "MONITOR PROYEKSI NET WORTH  •  1 TICK = 30 DETIK", TextColor3 = Theme.Gold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, SummaryCard)

        local TopMetrics = mk("Frame", { LayoutOrder = 2, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44) }, SummaryCard)
        local LeftBox = mk("Frame", { BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0, Size = UDim2.new(0.5, -4, 1, 0) }, TopMetrics)
        addCorner(LeftBox, 6)
        mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 4), Size = UDim2.new(1, -16, 0, 14), Font = Enum.Font.GothamBold, Text = "NET WORTH SAAT INI", TextColor3 = Theme.Muted, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left }, LeftBox)
        UI.Proj.CurrentWorth = mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 19), Size = UDim2.new(1, -16, 0, 22), Font = Enum.Font.GothamBold, Text = "--", TextColor3 = Theme.Text, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, LeftBox)

        local RightBox = mk("Frame", { BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0, Position = UDim2.new(0.5, 4, 0, 0), Size = UDim2.new(0.5, -4, 1, 0) }, TopMetrics)
        addCorner(RightBox, 6)
        mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 4), Size = UDim2.new(1, -16, 0, 14), Font = Enum.Font.GothamBold, Text = "LAJU PERTUMBUHAN / TICK", TextColor3 = Theme.Muted, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left }, RightBox)
        UI.Proj.RatePerTick = mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 19), Size = UDim2.new(1, -16, 0, 22), Font = Enum.Font.GothamBold, Text = "--", TextColor3 = Theme.Green, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, RightBox)

        UI.Proj.RateSource = mk("TextLabel", { LayoutOrder = 3, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.GothamMedium, Text = "Menghubungkan data perusahaan...", TextColor3 = Theme.SubText, TextSize = 12, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left }, SummaryCard)

        UIKit.addCycle(PageProyeksi, "Mode Proyeksi", {
            { label = "Profit Grup (Pasti)", value = "Linear" }, { label = "Tren Aktual (Live)", value = "Trend" },
        }, 1, function(v)
            Settings.ProjMode = v
            if Runtime.LatestState and UIKit.refreshProjectionUI then UIKit.refreshProjectionUI(Runtime.LatestState) end
            if Runtime.VisualizerOpen and type(Vis.refreshAll) == "function" then pcall(Vis.refreshAll, Runtime.LatestState) end
        end, "ProjMode")

        local RankCard = mk("Frame", { Name = "RankCard", BackgroundColor3 = Theme.Card, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, PageProyeksi)
        addCorner(RankCard, 8); addStroke(RankCard, Theme.Border, 1)
        mk("UIPadding", { PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, RankCard)
        mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, RankCard)
        UI.Proj.RankHeader = mk("TextLabel", { LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), Font = Enum.Font.GothamBold, Text = "TARGET PANGKAT BERIKUTNYA", TextColor3 = Theme.Text, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, RankCard)
        local BarTrack = mk("Frame", { LayoutOrder = 2, BackgroundColor3 = Theme.Bg, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 10), ClipsDescendants = true }, RankCard)
        addCorner(BarTrack, 5)
        UI.Proj.RankBarFill = mk("Frame", { BackgroundColor3 = Theme.Green, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1) }, BarTrack)
        addCorner(UI.Proj.RankBarFill, 5)
        UI.Proj.RankMeta = mk("TextLabel", { LayoutOrder = 3, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.GothamMedium, Text = "Menghitung estimasi...", TextColor3 = Theme.SubText, TextSize = 12, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left }, RankCard)

        local TableCard = mk("Frame", { Name = "ForecastTable", BackgroundColor3 = Theme.Card, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, PageProyeksi)
        addCorner(TableCard, 8); addStroke(TableCard, Theme.Border, 1)
        mk("UIPadding", { PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, TableCard)
        mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, TableCard)
        mk("TextLabel", { LayoutOrder = 0, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16), Font = Enum.Font.GothamBold, Text = "ESTIMASI NET WORTH BEBERAPA TICK KE DEPAN", TextColor3 = Theme.Gold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left }, TableCard)

        for idx, h in ipairs(ProjectionHorizons) do
            local row = mk("Frame", { LayoutOrder = idx, BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 44) }, TableCard)
            addCorner(row, 6); addStroke(row, Theme.Border, 1)
            mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 4), Size = UDim2.new(0.36, -10, 0, 18), Font = Enum.Font.GothamBold, Text = h.title, TextColor3 = Theme.Text, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left }, row)
            mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 22), Size = UDim2.new(0.36, -10, 0, 14), Font = Enum.Font.GothamMedium, Text = h.sub, TextColor3 = Theme.Muted, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, row)
            local wLbl = mk("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 4), Size = UDim2.new(0.64, -14, 0, 18), Font = Enum.Font.GothamBold, Text = "--", TextColor3 = Theme.Green, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd }, row)
            local dLbl = mk("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 22), Size = UDim2.new(0.64, -14, 0, 14), Font = Enum.Font.GothamMedium, Text = "--", TextColor3 = Theme.SubText, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd }, row)
            local mTrack = mk("Frame", { BackgroundColor3 = Theme.Bg, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -3), Size = UDim2.new(1, -16, 0, 3), ClipsDescendants = true }, row)
            addCorner(mTrack, 2)
            local mBar = mk("Frame", { BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1) }, mTrack)
            UI.Proj.Rows[idx] = { ticks = h.ticks, worthLbl = wLbl, deltaLbl = dLbl, bar = mBar }
        end

        UIKit.addCycle(PageProyeksi, "Cek Proyeksi Custom", {
            { label = "+15 Tick (7.5 mnt)", value = 15 }, { label = "+50 Tick (25 mnt)", value = 50 },
            { label = "+100 Tick (50 mnt)", value = 100 }, { label = "+360 Tick (3 Jam)", value = 360 },
            { label = "+720 Tick (6 Jam)", value = 720 }, { label = "+1440 Tick (12 Jam)", value = 1440 },
        }, 3, function(v)
            Settings.ProjCustomTicks = v
            if Runtime.LatestState and UIKit.refreshProjectionUI then UIKit.refreshProjectionUI(Runtime.LatestState) end
        end, "ProjCustomTicks")

        local CustomCard = mk("Frame", { Name = "CustomProjCard", BackgroundColor3 = Theme.Header, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, PageProyeksi)
        addCorner(CustomCard, 8); addStroke(CustomCard, Theme.Gold, 1)
        mk("UIPadding", { PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, CustomCard)
        mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }, CustomCard)
        UI.Proj.CustomTitle = mk("TextLabel", { LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16), Font = Enum.Font.GothamBold, Text = "SIMULASI +100 TICK (50 MNT)", TextColor3 = Theme.Gold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left }, CustomCard)
        UI.Proj.CustomWorth = mk("TextLabel", { LayoutOrder = 2, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22), Font = Enum.Font.GothamBold, Text = "--", TextColor3 = Theme.Green, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, CustomCard)
        UI.Proj.CustomDetail = mk("TextLabel", { LayoutOrder = 3, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.GothamMedium, Text = "Menunggu data state...", TextColor3 = Theme.SubText, TextSize = 12, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left }, CustomCard)
    end

    -- === MISC TAB ===
    do
        local ChecklistCard = mk("Frame", { Name = "MiscChecklistCard", BackgroundColor3 = Theme.Header, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, PageMisc)
        addCorner(ChecklistCard, 8); addStroke(ChecklistCard, Theme.Accent, 1.2)
        mk("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, ChecklistCard)
        mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, ChecklistCard)
        mk("TextLabel", { LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16), Font = Enum.Font.GothamBold, Text = "CHECKLIST UTAMA  •  AFK, CONFIG PER-AKUN & AUTO EXEC", TextColor3 = Theme.Gold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, ChecklistCard)

        local r1 = UIKit.addChecklist(ChecklistCard, "Anti-AFK (Anti Kick 20 Menit)", "Otomatis cegah idle kick & jaga listing IPO tetap aktif", Settings.AntiAFK, function(v) Settings.AntiAFK = v; U.pushLog(v and "Checklist: Anti-AFK AKTIF" or "Checklist: Anti-AFK NONAKTIF") end, "AntiAFK")
        r1.LayoutOrder = 2
        local r2 = UIKit.addChecklist(ChecklistCard, "Save Config Per-Akun (Anti Bentrok)", "Isolasi per UserId: " .. CONFIG_FILE, Settings.SaveConfig, function(v) Settings.SaveConfig = v; if v then ConfigMgr.save(UIKit.Main, false) else U.pushLog("Auto Save Config dimatikan") end end, "SaveConfig")
        r2.LayoutOrder = 3
        local r3 = UIKit.addChecklist(ChecklistCard, "Auto Execute (Auto-Load & Rejoin)", "Otomatis muat config akun ini saat masuk & rejoin", Settings.AutoExecute, function(v) Settings.AutoExecute = v; if v then ConfigMgr.setupAutoExecute(false) else Runtime.AutoExecQueued = false; U.pushLog("Auto Execute dimatikan") end; if Settings.SaveConfig then ConfigMgr.save(UIKit.Main, true) end end, "AutoExecute")
        r3.LayoutOrder = 4

        UI.ConfigStatusLabel = mk("TextLabel", { LayoutOrder = 5, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.GothamMedium, Text = "Status: Memeriksa config akun " .. USER_ID_TAG .. "...", TextColor3 = Theme.SubText, TextSize = 11, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left }, ChecklistCard)

        local ActionRow = mk("Frame", { LayoutOrder = 6, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 34) }, ChecklistCard)
        local SaveNowBtn = mk("TextButton", { AutoButtonColor = true, BackgroundColor3 = Theme.Green, BorderSizePixel = 0, Size = UDim2.new(0.5, -4, 1, 0), Font = Enum.Font.GothamBold, Text = "Simpan Config", TextColor3 = Theme.Text, TextSize = 13 }, ActionRow)
        addCorner(SaveNowBtn, 6); U.addConn(SaveNowBtn.Activated:Connect(function() ConfigMgr.save(UIKit.Main, false) end))
        local LoadNowBtn = mk("TextButton", { AutoButtonColor = true, BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Position = UDim2.new(0.5, 4, 0, 0), Size = UDim2.new(0.5, -4, 1, 0), Font = Enum.Font.GothamBold, Text = "Muat Config", TextColor3 = Theme.Text, TextSize = 13 }, ActionRow)
        addCorner(LoadNowBtn, 6); U.addConn(LoadNowBtn.Activated:Connect(function()
            if ConfigMgr.load(UIControls, UIKit.Main, UIKit.updateResponsiveScale, true) then
                UIKit.syncPostSettingChange()
                refreshSynergyStatusUI(Runtime.LatestState)
                pcall(Kite.refreshStatusUI, Runtime.LatestState)
                if type(UIKit.syncPresetDropdown) == "function" then pcall(UIKit.syncPresetDropdown, Runtime.ActivePresetName) end
                if type(Stock.refreshProxyPicker) == "function" then pcall(Stock.refreshProxyPicker, false, true) end
            end
        end))

        UIKit.addButton(PageMisc, "⬛ Buka Black-Screen Visualizer V5.4 (Full-Fit)", Theme.Accent, function() if type(Vis.toggle) == "function" then Vis.toggle() end end)
        UIKit.addToggle(PageMisc, "Ultra FPS Mode (Disable 3D Render)", Settings.UltraFPS, function(v) U.applyUltraFPS(v, false) end, "UltraFPS")
        UIKit.addToggle(PageMisc, "Game Low-Motion & Hide Ticker", Settings.LowMotion, function(v) U.applyLowMotion(v, false) end, "LowMotion")
        UIKit.addButton(PageMisc, "Reset Ukuran Panel (Default)", Theme.Card, function()
            UIKit.Main.Size, UIKit.Main.Position = UDim2.fromOffset(UIKit.DEFAULT_W, UIKit.DEFAULT_H), UDim2.fromScale(0.5, 0.5)
            UIKit.updateResponsiveScale(); scheduleConfigSave(); U.pushLog("Ukuran panel di-reset ke default")
        end)
        UIKit.addButton(PageMisc, "Dump V5.4 Debt-Kiting, 7x ∞ & State (F9)", Theme.Header, runFullDumpF9)

        local LogBox = mk("Frame", { BackgroundColor3 = Theme.CardDark, BorderSizePixel = 0, ClipsDescendants = true, Size = UDim2.new(1, 0, 0, 155) }, PageMisc)
        addCorner(LogBox, 7); addStroke(LogBox, Theme.Border, 1)
        UI.LogLabel = mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 8), Size = UDim2.new(1, -20, 1, -16), Font = Enum.Font.Code, Text = "[Ready] Corporate Hub V5.4 (0->100 Legacy -> 7x ∞ Pump) initialized (" .. USER_ID_TAG .. ").", TextColor3 = Theme.SubText, TextSize = 12, LineHeight = 1.15, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true }, LogBox)
    end

    UIKit.selectTab("Auto")
end

-- ==========================================
-- FULL-FIT ZERO-SCROLL INTERACTIVE BLACK-SCREEN VISUALIZER V5.4
-- ==========================================
do
    local mk, addCorner, addStroke = UIKit.mk, UIKit.addCorner, UIKit.addStroke
    local VC = {
        Black   = Color3.fromRGB(4, 6, 10),
        Bar     = Color3.fromRGB(12, 16, 26),
        Card    = Color3.fromRGB(15, 20, 32),
        SubCard = Color3.fromRGB(20, 27, 42),
        Stroke  = Color3.fromRGB(44, 58, 84),
        Blue    = Color3.fromRGB(56, 130, 255),
        Green   = Color3.fromRGB(24, 195, 130),
        Red     = Color3.fromRGB(239, 72, 78),
        Gold    = Color3.fromRGB(251, 191, 36),
        Purple  = Color3.fromRGB(180, 120, 255),
        Text    = Color3.fromRGB(248, 250, 252),
        SubText = Color3.fromRGB(190, 204, 224),
        Muted   = Color3.fromRGB(140, 158, 184),
    }

    local VisGui = mk("ScreenGui", {
        Name = "CorporateHub_Vis", ResetOnSpawn = false, DisplayOrder = 110,
        IgnoreGuiInset = true, Enabled = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, UIKit.getGuiParent())
    Vis.ScreenGui = VisGui

    local BlackBg = mk("Frame", { Name = "BlackBg", BackgroundColor3 = VC.Black, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Active = true }, VisGui)
    local Root = mk("Frame", { Name = "VisRoot", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), ClipsDescendants = true }, BlackBg)
    local VisScale = mk("UIScale", { Scale = 1 }, Root)

    local visVpConn = nil
    function Vis.disconnectViewport()
        if visVpConn then pcall(function() visVpConn:Disconnect() end); visVpConn = nil end
    end
    local function updateVisScale()
        local cam = workspace.CurrentCamera
        if not cam then return end
        local vp = cam.ViewportSize
        if vp.X < 2 or vp.Y < 2 then return end
        local sc = math.clamp(math.min(vp.X / 960, vp.Y / 560), 0.35, 1.80)
        VisScale.Scale = sc
        Root.Size = UDim2.fromOffset(math.floor(vp.X / sc), math.floor(vp.Y / sc))
    end
    local function bindVisCamera()
        Vis.disconnectViewport()
        local cam = workspace.CurrentCamera
        if cam then visVpConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateVisScale) end
        updateVisScale()
    end
    bindVisCamera()
    U.addConn(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindVisCamera))

    local visHorizonTicks = 60
    local visPresetIdx = 1
    local V = {}

    local function mkFlexBtn(parent, txt, col, sizeUDim2, cb)
        local b = mk("TextButton", {
            AutoButtonColor = true, BackgroundColor3 = col or VC.Blue, BorderSizePixel = 0,
            Size = sizeUDim2, Font = Enum.Font.GothamBold, Text = txt,
            TextColor3 = VC.Text, TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd,
        }, parent)
        addCorner(b, 5)
        U.addConn(b.Activated:Connect(function() if cb then task.spawn(cb) end end))
        return b
    end

    local function mkFitCard(parent, title, strokeCol, posUDim2, sizeUDim2, padV)
        local pv = padV or 7
        local c = mk("Frame", {
            BackgroundColor3 = VC.Card, BorderSizePixel = 0, ClipsDescendants = true,
            Position = posUDim2, Size = sizeUDim2,
        }, parent)
        addCorner(c, 7); addStroke(c, strokeCol or VC.Stroke, 1.1)
        mk("UIPadding", { PaddingTop = UDim.new(0, pv), PaddingBottom = UDim.new(0, pv), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, c)
        if title then
            mk("TextLabel", {
                BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14),
                Font = Enum.Font.GothamBold, Text = title, TextColor3 = VC.Gold,
                TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            }, c)
        end
        return c
    end

    local function mkBar(parent, order, fillCol, h)
        local tr = mk("Frame", { LayoutOrder = order, BackgroundColor3 = VC.Black, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, h or 6), ClipsDescendants = true }, parent)
        addCorner(tr, 3); addStroke(tr, VC.Stroke, 1)
        local fl = mk("Frame", { BackgroundColor3 = fillCol or VC.Green, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1) }, tr)
        addCorner(fl, 3)
        return tr, fl
    end

    -- TOP BAR (40px fixed · Tombol STOP MESIN tersinkron penuh)
    local TopBar = mk("Frame", { BackgroundColor3 = VC.Bar, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 40) }, Root)
    addStroke(TopBar, VC.Stroke, 1)
    V.HeaderTitle = mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 3), Size = UDim2.new(1, -390, 0, 18), Font = Enum.Font.GothamBold, Text = "CORPORATE VISUALIZER V5.4 · Menunggu State...", TextColor3 = VC.Text, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, TopBar)
    V.HeaderSub = mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 21), Size = UDim2.new(1, -390, 0, 15), Font = Enum.Font.GothamMedium, Text = "UserId: " .. USER_ID_TAG .. " · 0->100 Legacy -> 7x ∞ Pump", TextColor3 = VC.Muted, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, TopBar)

    local TopBtns = mk("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(374, 26) }, TopBar)
    mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6) }, TopBtns)

    V.BtnPause = mkFlexBtn(TopBtns, "⏹ STOP MESIN", VC.Red, UDim2.fromOffset(104, 26), function()
        U.setMasterEnginePaused(not Runtime.BotPaused, "Visualizer")
    end)
    V.Btn3D = mkFlexBtn(TopBtns, "3D: ON", VC.SubCard, UDim2.fromOffset(76, 26), function()
        local nxt = not Settings.UltraFPS
        if UIControls.UltraFPS then UIControls.UltraFPS.set(nxt, true) else U.applyUltraFPS(nxt, false) end
        Vis.syncButtons()
    end)
    V.BtnHub = mkFlexBtn(TopBtns, "BUKA HUB", VC.Blue, UDim2.fromOffset(84, 26), function()
        local show = not UIKit.Main.Visible
        UIKit.Main.Visible = show
        UIKit.FloatBtn.Visible = false
        Vis.syncButtons()
    end)
    V.BtnExit = mkFlexBtn(TopBtns, "✕ EXIT", VC.Red, UDim2.fromOffset(70, 26), function() Vis.setOpen(false) end)

    -- SINGLE-VIEW MAIN AREA (NO SCROLL)
    local MainArea = mk("Frame", {
        Name = "FullFitArea", BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true,
        Position = UDim2.fromOffset(10, 46), Size = UDim2.new(1, -20, 1, -54),
    }, Root)

    -- BAND 1 (0% -> 13%): 4 INTERACTIVE HERO CARDS
    local HeroRow = mk("Frame", { BackgroundTransparency = 1, Position = UDim2.fromScale(0, 0), Size = UDim2.fromScale(1, 0.13) }, MainArea)
    mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8) }, HeroRow)
    local function mkHeroBtn(title, accent, onClick)
        local f = mk("TextButton", { AutoButtonColor = true, BackgroundColor3 = VC.Card, BorderSizePixel = 0, Size = UDim2.new(0.25, -6, 1, 0), Text = "", ClipsDescendants = true }, HeroRow)
        addCorner(f, 7); addStroke(f, accent or VC.Stroke, 1.1)
        mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.new(0, 9, 0.06, 0), Size = UDim2.new(1, -18, 0.24, 0), Font = Enum.Font.GothamBold, Text = title, TextColor3 = VC.Muted, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, f)
        local val = mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.new(0, 9, 0.30, 0), Size = UDim2.new(1, -18, 0.40, 0), Font = Enum.Font.GothamBold, Text = "--", TextColor3 = VC.Text, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, f)
        local sub = mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.new(0, 9, 0.70, 0), Size = UDim2.new(1, -18, 0.22, 0), Font = Enum.Font.GothamMedium, Text = "", TextColor3 = VC.SubText, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, f)
        U.addConn(f.Activated:Connect(function() if onClick then task.spawn(onClick) end end))
        return f, val, sub
    end

    _, V.CashVal, V.CashSub = mkHeroBtn("CASH AKTIF (KLIK: KITING BLITZ)", VC.Green, function()
        local st = U.getFreshState()
        if not st then return end
        if Runtime.BotPaused then U.pushLog("Mesin sedang STOP! Klik START MESIN dulu."); return end
        if st.isSub ~= true and Settings.AutoDebtKite then
            Kite.runBlitz(st, true)
        else
            Runtime.Cooldowns["TakeLoan_" .. U.getCid(st)] = 0
            Auto.autoTakeLoan(st, false)
        end
        Vis.refreshAll(Runtime.LatestState)
    end)

    local sellConfirmUntil = 0
    _, V.WorthVal, V.WorthSub = mkHeroBtn("GROUP WORTH (KLIK: IPO / 2x SELL)", VC.Blue, function()
        local st = U.getFreshState()
        if not st or st.isSub == true then U.pushLog("Switch ke Main untuk aksi IPO / Sell Empire"); return end
        local eg = type(st.endgame) == "table" and st.endgame or nil
        local leg = (eg and type(eg.legacy) == "table") and eg.legacy or nil
        if leg and leg.canSell == true and leg.maxed ~= true and (tonumber(leg.earn) or 0) >= 1 then
            local now = os.clock()
            if now > sellConfirmUntil then
                sellConfirmUntil = now + 4.0
                V.WorthSub.Text = "⚠ Klik lagi (<4d) konfirmasi SELL EMPIRE!"
                U.pushLog("Konfirmasi: Klik kartu GROUP WORTH lagi dalam 4 detik untuk Sell Empire!")
                return
            end
            sellConfirmUntil = 0
            local prev = Settings.AutoSellEmpire
            Settings.AutoSellEmpire = true
            Auto.checkAndSellEmpire(st)
            Settings.AutoSellEmpire = prev
        elseif not st.ipo and (tonumber(st.netWorth) or 0) >= (tonumber(GameConfig.IPO_MIN_WORTH) or 1000000) then
            Runtime.Cooldowns["AutoIPO"] = 0
            Auto.goPublic(st, false)
        else
            U.pushLog("IPO butuh >= $1M (Privat) · SellEmpire butuh legacy.canSell")
        end
        Vis.refreshAll(Runtime.LatestState)
    end)

    _, V.ProfitVal, V.ProfitSub = mkHeroBtn("PROFIT/TICK (KLIK: PRICE+UPG)", VC.Gold, function()
        local st = U.getFreshState()
        if not st then return end
        Runtime.Cooldowns["SetPrice_" .. U.getCid(st)] = 0
        Runtime.Cooldowns["UpgradeUnits_" .. U.getCid(st)] = 0
        Auto.optimizeStorePrices(st)
        Auto.upgradeUnits(U.getFreshState() or st)
        U.pushLog("Visualizer: Force Optimize Prices + Wave Upgrade!")
        Vis.refreshAll(Runtime.LatestState)
    end)

    local tickCard, tickV, tickS = mkHeroBtn("NEXT TICK (KLIK: SYNC STATE)", VC.Purple, function()
        local st = U.safeInvoke("GetState")
        if type(st) == "table" and type(Runtime.OnStateRefreshed) == "function" then Runtime.OnStateRefreshed(st) end
        Stock.getMarketData(true)
        Auto.fetchDeals(true)
        U.pushLog("Visualizer: Sync State + Market + Deals selesai!")
        Vis.refreshAll(Runtime.LatestState)
    end)
    V.TickVal, V.TickSub = tickV, tickS
    local tTrack = mk("Frame", { BackgroundColor3 = VC.Black, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 9, 1, -3), Size = UDim2.new(1, -18, 0, 3), ClipsDescendants = true }, tickCard)
    addCorner(tTrack, 2)
    V.TickBar = mk("Frame", { BackgroundColor3 = VC.Green, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1) }, tTrack)

    -- BAND 2 (14.2% -> 30.2%): LIVE ACTIVITY + QUICK PRESET BAR (5 PRESET INTI · PRESET 1 DEFAULT)
    local ActCard = mkFitCard(MainArea, nil, VC.Blue, UDim2.fromScale(0, 0.142), UDim2.fromScale(1, 0.160))
    V.ActPhase = mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromScale(0, 0), Size = UDim2.new(0.48, -4, 0, 16), Font = Enum.Font.GothamBold, Text = Runtime.BotActivity.phaseText, TextColor3 = Runtime.BotActivity.phaseColor, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, ActCard)
    V.ActProgress = mk("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0.52, -4, 0, 16), Font = Enum.Font.GothamMedium, Text = Runtime.BotActivity.progressText, TextColor3 = VC.Muted, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd }, ActCard)
    V.ActAction = mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 16), Font = Enum.Font.GothamSemibold, Text = Runtime.BotActivity.actionText, TextColor3 = VC.Text, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, ActCard)

    local PresetBar = mk("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 26) }, ActCard)
    mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }, PresetBar)
    mkFlexBtn(PresetBar, "◀", VC.SubCard, UDim2.new(0.055, -4, 1, 0), function()
        visPresetIdx = ((visPresetIdx - 2) % #Presets) + 1
        Vis.syncButtons()
    end)
    V.BtnPresetApply = mkFlexBtn(PresetBar, "▶ Pakai: " .. Presets[visPresetIdx].name, VC.Blue, UDim2.new(0.57, -4, 1, 0), function()
        UIKit.applyPreset(Presets[visPresetIdx])
        refreshSynergyStatusUI(Runtime.LatestState)
        pcall(Kite.refreshStatusUI, Runtime.LatestState)
        Vis.syncButtons()
    end)
    mkFlexBtn(PresetBar, "▶", VC.SubCard, UDim2.new(0.055, -4, 1, 0), function()
        visPresetIdx = (visPresetIdx % #Presets) + 1
        Vis.syncButtons()
    end)
    V.BtnGeminiQuick = mkFlexBtn(PresetBar, "⚡ 1-Klik 0->100 -> 7x∞", VC.Green, UDim2.new(0.32, -6, 1, 0), function()
        visPresetIdx = 1
        UIKit.applyPreset(Presets[1])
        refreshSynergyStatusUI(Runtime.LatestState)
        pcall(Kite.refreshStatusUI, Runtime.LatestState)
        Vis.syncButtons()
    end)

    -- BAND 3 (31.4% -> 100%): TWO-COLUMN FULL-FIT WORKSPACE (ZERO SCROLL)
    local Grid = mk("Frame", { BackgroundTransparency = 1, Position = UDim2.fromScale(0, 0.314), Size = UDim2.fromScale(1, 0.686) }, MainArea)
    local LeftCol = mk("Frame", { BackgroundTransparency = 1, Position = UDim2.fromScale(0, 0), Size = UDim2.new(0.5, -4, 1, 0) }, Grid)
    local RightCol = mk("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0.5, 4, 0, 0), Size = UDim2.new(0.5, -4, 1, 0) }, Grid)

    -- LEFT TOP (60%): Group & Subsidiaries
    local SubCard = mkFitCard(LeftCol, "GRUP & SUBSIDIARI (KLIK BARIS UNTUK SWITCH)", VC.Stroke, UDim2.fromScale(0, 0), UDim2.new(1, 0, 0.60, -3))
    local SubList = mk("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 17), Size = UDim2.new(1, 0, 1, -47) }, SubCard)
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, SubList)
    V.SubRows = {}
    for i = 1, 7 do
        local rowBtn = mk("TextButton", { LayoutOrder = i, Visible = false, AutoButtonColor = true, BackgroundColor3 = VC.SubCard, BorderSizePixel = 0, Size = UDim2.new(1, 0, 1 / 7, -2), Text = "" }, SubList)
        addCorner(rowBtn, 5); local st = addStroke(rowBtn, VC.Stroke, 1)
        local lName = mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(7, 0), Size = UDim2.new(0.46, -7, 1, 0), Font = Enum.Font.GothamBold, Text = "", TextColor3 = VC.Text, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, rowBtn)
        local lMeta = mk("TextLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -7, 0, 0), Size = UDim2.new(0.54, -7, 1, 0), Font = Enum.Font.GothamMedium, Text = "", TextColor3 = VC.SubText, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd }, rowBtn)
        local entry = { btn = rowBtn, stroke = st, nameLbl = lName, metaLbl = lMeta, targetId = nil }
        V.SubRows[i] = entry
        U.addConn(rowBtn.Activated:Connect(function()
            if entry.targetId and not Runtime.IsCyclingSubs then
                U.setBotActivity("Switch manual ke " .. tostring(lName.Text) .. "...")
                if U.safeInvoke("SwitchCompany", entry.targetId) == true then
                    task.delay(0.25, function()
                        local stNew = U.safeInvoke("GetState")
                        if type(stNew) == "table" and type(Runtime.OnStateRefreshed) == "function" then Runtime.OnStateRefreshed(stNew) end
                    end)
                end
            end
        end))
    end
    local SubActRow = mk("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 26) }, SubCard)
    mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }, SubActRow)
    mkFlexBtn(SubActRow, "💸 Fund / Sweep", VC.Blue, UDim2.new(0.34, -4, 1, 0), Auto.manualFundAllSubs)
    mkFlexBtn(SubActRow, "🏗️ Found ME", VC.Green, UDim2.new(0.33, -4, 1, 0), function()
        local st = Runtime.LatestState
        if type(st) ~= "table" or st.isSub == true then U.pushLog("Switch ke Main dulu untuk Found Sub!"); return end
        local ok, msg = Auto.tryFoundSubsidiary(st, (type(st.group) == "table" and tonumber(st.group.mainCash)) or tonumber(st.cash) or 0)
        if not ok and msg then U.pushLog("FoundSub: " .. tostring(msg)) end
    end)
    V.BtnSynergy = mkFlexBtn(SubActRow, "🤝 Syn: OFF", VC.SubCard, UDim2.new(0.33, -4, 1, 0), function()
        local nxt = not Settings.AutoSynergyDeals
        if UIControls.AutoSynergyDeals then UIControls.AutoSynergyDeals.set(nxt, true) else Settings.AutoSynergyDeals = nxt end
        Vis.syncButtons()
    end)

    -- LEFT BOTTOM (40%): Boardroom, Rival, 7x Slope Oracle & Proxy
    local BrdCard = mkFitCard(LeftCol, "BOARDROOM, 🔮 7x SLOPE ORACLE & PROXY", VC.Stroke, UDim2.new(0, 0, 0.60, 3), UDim2.new(1, 0, 0.40, -3), 5)
    local BrdBody = mk("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 15), Size = UDim2.new(1, 0, 1, -43) }, BrdCard)
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, BrdBody)
    V.BoardText = mk("TextLabel", { LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14), Font = Enum.Font.GothamBold, Text = "Directors: --", TextColor3 = VC.SubText, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, BrdBody)
    V.RivalRow = mk("Frame", { LayoutOrder = 2, Visible = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20) }, BrdBody)
    mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }, V.RivalRow)
    V.BtnRivalBuy = mkFlexBtn(V.RivalRow, "🦈 Buyout Rival", VC.Red, UDim2.new(0.5, -3, 1, 0), function()
        if U.safeInvoke("RivalAction", "buy") == true then U.pushLog("Visualizer: Rival Buyout sukses!") end
    end)
    V.BtnRivalAd = mkFlexBtn(V.RivalRow, "📢 Rival Ads", VC.Gold, UDim2.new(0.5, -3, 1, 0), function()
        if U.safeInvoke("RivalAction", "ads") == true then U.pushLog("Visualizer: Rival Ad Campaign sukses!") end
    end)
    V.MarketText = mk("TextLabel", { LayoutOrder = 3, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14), Font = Enum.Font.GothamMedium, Text = "🔮 NPC Oracle: --", TextColor3 = VC.SubText, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, BrdBody)
    V.ProxyText = mk("TextLabel", { LayoutOrder = 4, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14), Font = Enum.Font.GothamMedium, Text = "Proxy Follow: --", TextColor3 = VC.Gold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, BrdBody)

    local MktBtnRow = mk("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 25) }, BrdCard)
    mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }, MktBtnRow)
    V.BtnStocks = mkFlexBtn(MktBtnRow, "🔮 Oracle: OFF", VC.SubCard, UDim2.new(0.5, -3, 1, 0), function()
        local nxt = not Settings.AutoStocks
        if UIControls.AutoStocks then UIControls.AutoStocks.set(nxt, true) else Settings.AutoStocks = nxt end
        Vis.syncButtons()
    end)
    V.BtnProxy = mkFlexBtn(MktBtnRow, "Proxy Follow: OFF", VC.SubCard, UDim2.new(0.5, -3, 1, 0), function()
        local nxt = not Settings.AutoBuyProxy
        if UIControls.AutoBuyProxy then UIControls.AutoBuyProxy.set(nxt, true) else Settings.AutoBuyProxy = nxt end
        Vis.syncButtons()
    end)

    -- RIGHT TOP (60%): Empire $1T Gate, Debt-Kiting Blitz & Interactive Projection
    local EmpCard = mkFitCard(RightCol, "EMPIRE $1T GATE, DEBT-KITING & PROYEKSI", VC.Stroke, UDim2.fromScale(0, 0), UDim2.new(1, 0, 0.60, -3))
    local EmpBody = mk("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 16), Size = UDim2.new(1, 0, 1, -46) }, EmpCard)
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, EmpBody)

    V.GateLbl = mk("TextLabel", { LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14), Font = Enum.Font.GothamBold, Text = "Gate $1T: --", TextColor3 = VC.Purple, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, EmpBody)
    _, V.GateBar = mkBar(EmpBody, 2, VC.Purple, 6)
    V.MegaLbl = mk("TextLabel", { LayoutOrder = 3, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 13), Font = Enum.Font.GothamMedium, Text = "Megaprojects: 0/24 · Legacy: --", TextColor3 = VC.SubText, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, EmpBody)
    V.LoanLbl = mk("TextLabel", { LayoutOrder = 4, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14), Font = Enum.Font.GothamMedium, Text = "Utang Grup: -- · Kite: OFF", TextColor3 = VC.SubText, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, EmpBody)
    _, V.LoanBar = mkBar(EmpBody, 5, VC.Gold, 6)

    local FinBtnRow = mk("Frame", { LayoutOrder = 6, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 23) }, EmpBody)
    mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5) }, FinBtnRow)
    V.BtnKiteNow = mkFlexBtn(FinBtnRow, "⚡ Kite Blitz", VC.Gold, UDim2.new(0.34, -3.4, 1, 0), function()
        local st = U.getFreshState()
        if not st or st.isSub == true then U.pushLog("Switch ke Main untuk Debt-Kiting Blitz!"); return end
        if Runtime.BotPaused then U.pushLog("Mesin sedang STOP! Klik START MESIN dulu."); return end
        Kite.runBlitz(st, true)
        Vis.refreshAll(Runtime.LatestState)
    end)
    mkFlexBtn(FinBtnRow, "🧹 Unwind", VC.Blue, UDim2.new(0.33, -3.4, 1, 0), function()
        local st = U.getFreshState()
        if not st or st.isSub == true then U.pushLog("Switch ke Main untuk Auto-Unwind!"); return end
        if Runtime.BotPaused then U.pushLog("Mesin sedang STOP! Klik START MESIN dulu."); return end
        Kite.runAutoUnwind(st, true)
        Vis.refreshAll(Runtime.LatestState)
    end)
    V.BtnAutoSell = mkFlexBtn(FinBtnRow, "AutoSell: OFF", VC.SubCard, UDim2.new(0.33, -3.4, 1, 0), function()
        local nxt = not Settings.AutoSellEmpire
        if UIControls.AutoSellEmpire then UIControls.AutoSellEmpire.set(nxt, true) else Settings.AutoSellEmpire = nxt end
        Vis.syncButtons()
    end)

    V.RankLbl = mk("TextLabel", { LayoutOrder = 7, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14), Font = Enum.Font.GothamBold, Text = "Rank: --", TextColor3 = VC.Green, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, EmpBody)
    _, V.RankBar = mkBar(EmpBody, 8, VC.Green, 6)
    V.ProjOut = mk("TextLabel", { LayoutOrder = 9, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 15), Font = Enum.Font.GothamBold, Text = "Proyeksi +60 Tick: --", TextColor3 = VC.Text, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, EmpBody)

    local ProjBtnRow = mk("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 26) }, EmpCard)
    mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5) }, ProjBtnRow)
    V.ProjModeBtn = mkFlexBtn(ProjBtnRow, "Mode: Linear", VC.Blue, UDim2.new(0.28, -4, 1, 0), function()
        local nxt = (Settings.ProjMode == "Linear") and "Trend" or "Linear"
        if UIControls.ProjMode then UIControls.ProjMode.set(nxt, true) else Settings.ProjMode = nxt end
        Vis.refreshAll(Runtime.LatestState)
    end)
    V.HorizonBtns = {}
    for _, tVal in ipairs({ 10, 60, 120, 240 }) do
        V.HorizonBtns[tVal] = mkFlexBtn(ProjBtnRow, "+" .. tostring(tVal) .. "t", (tVal == visHorizonTicks) and VC.Green or VC.SubCard, UDim2.new(0.18, -4, 1, 0), function()
            visHorizonTicks = tVal
            for k, b in pairs(V.HorizonBtns) do b.BackgroundColor3 = (k == visHorizonTicks) and VC.Green or VC.SubCard end
            Vis.refreshAll(Runtime.LatestState)
        end)
    end

    -- RIGHT BOTTOM (40%): Live Log Feed + Quick Actions
    local LogCard = mkFitCard(RightCol, "LIVE ACTIVITY LOGS", VC.Stroke, UDim2.new(0, 0, 0.60, 3), UDim2.new(1, 0, 0.40, -3), 5)
    local LogWrap = mk("Frame", { BackgroundColor3 = VC.Black, BorderSizePixel = 0, ClipsDescendants = true, Position = UDim2.fromOffset(0, 15), Size = UDim2.new(1, 0, 1, -43) }, LogCard)
    addCorner(LogWrap, 5); addStroke(LogWrap, VC.Stroke, 1)
    V.LogText = mk("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(6, 4), Size = UDim2.new(1, -12, 1, -8), Font = Enum.Font.Code, Text = "[Ready] Menunggu aktivitas...", TextColor3 = VC.SubText, TextSize = 10, LineHeight = 1.12, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, LogWrap)

    local LogBtnRow = mk("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 25) }, LogCard)
    mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }, LogBtnRow)
    mkFlexBtn(LogBtnRow, "🔄 Refresh State", VC.Blue, UDim2.new(0.5, -3, 1, 0), function()
        local st = U.safeInvoke("GetState")
        if type(st) == "table" and type(Runtime.OnStateRefreshed) == "function" then Runtime.OnStateRefreshed(st) end
        U.pushLog("State refreshed manual")
    end)
    mkFlexBtn(LogBtnRow, "🔍 Dump F9", VC.SubCard, UDim2.new(0.5, -3, 1, 0), runFullDumpF9)

    function Vis.syncButtons()
        if not VisGui or not VisGui.Parent then return end
        V.BtnPause.Text = Runtime.BotPaused and "▶ START MESIN" or "⏹ STOP MESIN"
        V.BtnPause.BackgroundColor3 = Runtime.BotPaused and VC.Green or VC.Red
        V.Btn3D.Text = Settings.UltraFPS and "3D: OFF" or "3D: ON"
        V.Btn3D.BackgroundColor3 = Settings.UltraFPS and VC.Red or VC.SubCard
        V.BtnHub.Text = UIKit.Main.Visible and "TUTUP HUB" or "BUKA HUB"
        local orcTag = (Settings.StockUseOracle and Runtime.OracleVerified) and "🔮 Oracle" or "NPC Swing"
        V.BtnStocks.Text = Settings.AutoStocks and (orcTag .. ": ON") or (orcTag .. ": OFF")
        V.BtnStocks.BackgroundColor3 = Settings.AutoStocks and VC.Green or VC.SubCard
        V.BtnProxy.Text = Settings.AutoBuyProxy and "Proxy Follow: ON" or "Proxy Follow: OFF"
        V.BtnProxy.BackgroundColor3 = Settings.AutoBuyProxy and VC.Gold or VC.SubCard
        V.BtnSynergy.Text = Settings.AutoSynergyDeals and "🤝 Syn: ON" or "🤝 Syn: OFF"
        V.BtnSynergy.BackgroundColor3 = Settings.AutoSynergyDeals and VC.Gold or VC.SubCard
        V.BtnAutoSell.Text = Settings.AutoSellEmpire and ("Sell: " .. tostring(Settings.AutoSellEmpireMode)) or "AutoSell: OFF"
        V.BtnAutoSell.BackgroundColor3 = Settings.AutoSellEmpire and VC.Gold or VC.SubCard
        V.ProjModeBtn.Text = "Mode: " .. tostring(Settings.ProjMode or "Linear")
        local pChoice = Presets[visPresetIdx]
        if pChoice then
            local isCur = (Runtime.ActivePresetName == pChoice.name)
            V.BtnPresetApply.Text = (isCur and "✓ Aktif: " or "▶ Pakai: ") .. pChoice.name
            V.BtnPresetApply.BackgroundColor3 = isCur and VC.Green or VC.Blue
        end
        V.BtnGeminiQuick.BackgroundColor3 = (Runtime.ActivePresetName == Presets[1].name) and VC.Purple or VC.Green
    end

    function Vis.updateActivityOnly()
        if not Runtime.VisualizerOpen or not VisGui.Enabled then return end
        local a = Runtime.BotActivity
        V.ActPhase.Text, V.ActPhase.TextColor3 = a.phaseText, a.phaseColor
        V.ActAction.Text = a.actionText
        V.ActProgress.Text = a.progressText
    end

    function Vis.updateTickOnly(secLeft)
        if not Runtime.VisualizerOpen or not VisGui.Enabled then return end
        local maxS = tonumber(GameConfig.TICK_SECONDS) or 30
        local left = math.clamp(math.ceil(secLeft or 0), 0, maxS)
        V.TickVal.Text = tostring(left) .. "s"
        V.TickVal.TextColor3 = left <= 4 and VC.Gold or VC.Green
        V.TickSub.Text = left <= 4 and "Guard Window (Hold Belanja)" or (left >= 25 and "Blitz & Fast-Build Window!" or "Siklus Normal")
        V.TickBar.Size = UDim2.fromScale(math.clamp(left / maxS, 0, 1), 1)
        V.TickBar.BackgroundColor3 = left <= 4 and VC.Gold or VC.Green
    end

    function Vis.updateLogs()
        if not VisGui or not VisGui.Parent then return end
        local lines = {}
        for i = 1, math.min(8, #Runtime.Logs) do lines[i] = Runtime.Logs[i] end
        V.LogText.Text = (#lines > 0) and table.concat(lines, "\n") or "[Ready] Menunggu aktivitas..."
    end

    function Vis.refreshAll(state)
        if not Runtime.VisualizerOpen or not VisGui.Enabled or Runtime.IsCyclingSubs then return end
        state = state or Runtime.LatestState
        if type(state) ~= "table" or state.hasCompany ~= true then return end

        local activeName = tostring(state.name or U.getCid(state))
        local hq = tostring(state.hq or "--")
        local pubTag = (state.ipo and state.ipo ~= false) and "PUBLIC IPO" or "PRIVAT"
        local boostTot = LogicHelper.getBoostValue(state, "total", 1.0)
        local boostTxt = (boostTot > 1.005) and string.format("  ·  Boost +%.0f%%", (boostTot - 1) * 100) or ""
        local syn = LogicHelper.getSynergyMetrics(state)
        local synTxt = string.format("  ·  Syn %d/%d", syn.count, syn.max)
        V.HeaderTitle.Text = string.format("%s  [%s · HQ %s]", activeName, pubTag, hq)
        V.HeaderSub.Text = string.format("Preset: %s  ·  Tick #%d%s%s", Runtime.ActivePresetName, tonumber(state.tick) or 0, boostTxt, synTxt)

        local cash = tonumber(state.cash) or 0
        local grpWorth = math.max(tonumber(state.groupWorth) or 0, tonumber(state.netWorth) or 0)
        local activeProf = (type(state.pnl) == "table" and tonumber(state.pnl.net)) or 0
        local grpProf, compCnt = activeProf, 1
        local grp = type(state.group) == "table" and state.group or nil
        if grp and type(grp.companies) == "table" and #grp.companies > 0 then
            local sp, vc = 0, 0
            for _, c in ipairs(grp.companies) do
                if type(c) == "table" then vc = vc + 1; sp = sp + (tonumber(c.profit) or 0) end
            end
            if vc > 0 then compCnt = vc; if vc > 1 or sp ~= 0 then grpProf = sp end end
        end

        V.CashVal.Text = U.formatMoney(cash)
        V.CashVal.TextColor3 = cash < 0 and VC.Red or VC.Green
        V.CashSub.Text = "Spendable: " .. U.formatMoney(U.getSpendableCash(state, false))
        V.WorthVal.Text = U.formatMoney(grpWorth)
        if os.clock() > sellConfirmUntil then
            V.WorthSub.Text = string.format("%d Perusahaan · Active Worth: %s", compCnt, U.formatMoney(tonumber(state.netWorth) or 0))
        end
        V.ProfitVal.Text = (grpProf >= 0 and "+" or "") .. U.formatMoney(grpProf)
        V.ProfitVal.TextColor3 = grpProf >= 0 and VC.Green or VC.Red
        V.ProfitSub.Text = string.format("Per Jam: %s%s", grpProf >= 0 and "+" or "", U.formatMoney(grpProf * 120))

        local activeCid = U.getCid(state)
        local comps = (grp and type(grp.companies) == "table" and #grp.companies > 0) and grp.companies
            or { { id = activeCid, name = activeName, isMain = (state.isSub ~= true), cash = cash, profit = activeProf, units = type(state.units) == "table" and U.countEntries(state.units) or 0 } }
        for i = 1, 7 do
            local row = V.SubRows[i]
            local c = comps[i]
            if c and type(c) == "table" then
                local cid = tostring(c.id or activeCid)
                local isAct = (cid == activeCid)
                local telem = (c.isMain ~= true) and Runtime.SubTelemetry[cid] or nil
                local uCnt = tonumber(c.units) or (telem and telem.totalUnits) or (c.isMain == true and Runtime.MainSnapshot and Runtime.MainSnapshot.totalUnits) or 0
                local isMax = (c.isMain == true and Runtime.MainIsMaxed) or (telem and telem.isFullyMaxed == true)
                local isSyn = (type(c.bought) == "table" and c.bought.active == true)
                local badge = isMax and "MAX" or (isSyn and "SYN" or ((tonumber(c.building) or 0) > 0 and "BLD" or (c.isMain == true and "MAIN" or "SUB")))
                row.targetId = cid
                row.btn.Visible = true
                row.stroke.Color = isAct and VC.Blue or (isSyn and VC.Gold or (isMax and VC.Green or VC.Stroke))
                row.nameLbl.Text = string.format("[%s] %s", badge, tostring(c.name or cid))
                row.nameLbl.TextColor3 = isAct and VC.Gold or VC.Text
                local cProf = tonumber(c.profit) or (telem and telem.profit) or 0
                row.metaLbl.Text = string.format("%d/80 · %s · %s%s/t", uCnt, U.formatMoney(tonumber(c.cash) or 0), cProf >= 0 and "+" or "", U.formatMoney(cProf))
            else
                row.targetId = nil; row.btn.Visible = false
            end
        end

        local eg = type(state.endgame) == "table" and state.endgame or nil
        local gateWorth = math.max(1, (eg and tonumber(eg.unlockAt)) or EMPIRE_START_WORTH)
        local gatePct = math.clamp(grpWorth / gateWorth, 0, 1)
        local remGate = math.max(0, gateWorth - grpWorth)
        local rate = (Settings.ProjMode == "Trend" and Runtime.EmaDeltaPerTick and Runtime.SampleCount >= 1) and Runtime.EmaDeltaPerTick or grpProf
        local gateEta = (remGate <= 0 or (eg and eg.unlocked == true)) and "TERBUKA!" or ((rate > 0) and U.formatDurationFromTicks(math.ceil(remGate / rate)) or "--")
        V.GateLbl.Text = string.format("Gate %s: %.1f%% · ETA %s", U.formatMoney(gateWorth), gatePct * 100, gateEta)
        V.GateBar.Size = UDim2.fromScale(gatePct, 1)

        local lvSum, lvMax = 0, 24
        local maxProjLv = tonumber(EndgameConfig.MEGA_LEVELS) or 3
        if eg and type(eg.projects) == "table" then
            lvMax = 0
            for _, pr in ipairs(eg.projects) do
                if type(pr) == "table" then
                    local pm = math.max(1, math.floor(tonumber(pr.max) or maxProjLv))
                    lvSum = lvSum + math.clamp(math.floor(tonumber(pr.level) or 0), 0, pm)
                    lvMax = lvMax + pm
                end
            end
            if lvMax == 0 then lvMax = 24 end
        end
        local leg = (eg and type(eg.legacy) == "table") and eg.legacy or {}
        local bStr = (eg and type(eg.building) == "table") and (" · Build: " .. tostring(eg.building.name or eg.building.id)) or ""
        V.MegaLbl.Text = string.format("Megaprojects: %d/%d%s · Legacy: %d/%d (+%d)", lvSum, lvMax, bStr, tonumber(leg.points) or 0, tonumber(Settings.LegacyTargetPts) or 100, tonumber(leg.earn) or 0)

        local km = LogicHelper.getDebtKiteMetrics(state)
        local kCap = math.max(1, km.targetCash)
        local lRatio = math.clamp(km.totalDebt / kCap, 0, 1)
        local infTag = Settings.KiteInfinitePump and (Settings.SubInfiniteSweep and " 7x∞" or " ∞") or ""
        V.LoanLbl.Text = string.format(
            "Utang Grup: %s · Kite [%s%s · Fin Lv%d · Cap %s]",
            U.formatMoney(km.totalDebt), Settings.AutoDebtKite and (km.canExplode and "SIAP" or "WAIT") or "OFF",
            infTag, km.finLvl, U.formatMoney(km.targetCash)
        )
        V.LoanBar.Size = UDim2.fromScale(lRatio, 1)

        local curR, nxtR = U.getRankInfo(grpWorth)
        if nxtR then
            local rp = math.clamp((grpWorth - curR.worth) / math.max(1, nxtR.worth - curR.worth), 0, 1)
            local rEta = (rate > 0) and U.formatDurationFromTicks(math.ceil(math.max(0, nxtR.worth - grpWorth) / rate)) or "--"
            V.RankLbl.Text = string.format("%s -> %s (%.1f%% · %s)", curR.name, nxtR.name, rp * 100, rEta)
            V.RankBar.Size = UDim2.fromScale(rp, 1)
        else
            V.RankLbl.Text = curR.name .. " (MAX RANK)"
            V.RankBar.Size = UDim2.fromScale(1, 1)
        end

        local pDelta = rate * visHorizonTicks
        V.ProjOut.Text = string.format(
            "Proyeksi +%d Tick (%s): %s (%s%s)",
            visHorizonTicks, U.formatDurationFromTicks(visHorizonTicks),
            U.formatMoney(grpWorth + pDelta), pDelta >= 0 and "+" or "", U.formatMoney(pDelta)
        )

        local dirInfo = LogicHelper.extractDirectors(state)
        local holdF = Settings.KeepDirectorMood and (tonumber(Runtime.DirectorCashFloor.main) or 0) or 0
        local extraB = (holdF > 0 and (" · Hold " .. U.formatMoney(holdF)) or "") .. ((Settings.KeepDirectorMood and Runtime.DirectorNoDebtHold) and " · NoDebt" or "")
        V.BoardText.Text = (#dirInfo.list > 0)
            and string.format("Board %dD: %s%s", dirInfo.seatedCount, dirInfo.summary, extraB)
            or "Boardroom: Belum terbentuk / di Subsidiari"

        local riv = (type(state.board) == "table" and type(state.board.rival) == "table") and state.board.rival or nil
        V.RivalRow.Visible = (riv ~= nil and state.isSub ~= true)
        if riv then
            V.BtnRivalBuy.Text = "🦈 Buyout " .. U.formatMoney(riv.buyCost)
            V.BtnRivalAd.Text = "📢 Ads " .. U.formatMoney(riv.adCost)
        end

        local sm = Stock.getSummarySnapshot(state, Runtime.CachedMarket)
        if sm then
            local topStr = sm.topSym and string.format(" · Top %s (%s%.1f%%)", sm.topSym, sm.topPct >= 0 and "+" or "", sm.topPct * 100) or ""
            local sigStr = (sm.oracleActive and sm.bestOracle)
                and string.format(" · 🔮 %s +%.1f%%", sm.bestOracle.sym, sm.bestOracle.maxGain * 100)
                or (sm.bestDip and string.format(" · Dip %s %.0f%%", sm.bestDip.sym, sm.bestDip.ratio * 100) or "")
            local modeLbl = sm.oracleActive and (sm.inf7xActive and "🔮 7x ∞"
                or ((Settings.KiteInfinitePump and state.isSub ~= true and state.ipo) and "🔮 ∞ 100%"
                or (sm.parkingActive and "🔮 Park 95%" or "🔮 Oracle"))) or "NPC Swing"
            V.MarketText.Text = string.format("%s (%.0f%%): Held %d/%d · Port %s%s%s", modeLbl, sm.allocPct * 100, sm.heldCnt, sm.npcCount, U.formatMoney(sm.portVal), topStr, sigStr)
            V.ProxyText.Text = string.format("Proxy Follow [%s]: %d target · Pegang %d (%s)", Settings.AutoBuyProxy and "SNIPE 1.5s" or "OFF", sm.wlCount, sm.proxyHeldCnt, U.formatMoney(sm.proxyHeldVal))
        end

        Vis.updateActivityOnly()
        Vis.updateLogs()
        Vis.syncButtons()
    end

    function Vis.setOpen(open)
        Runtime.VisualizerOpen = (open == true)
        VisGui.Enabled = Runtime.VisualizerOpen
        if Runtime.VisualizerOpen then
            UIKit.Main.Visible = false
            UIKit.FloatBtn.Visible = false
            updateVisScale()
            Vis.refreshAll(Runtime.LatestState)
            Vis.updateTickOnly((U.getSecondsToNextTick(Runtime.LatestState)))
        else
            UIKit.Main.Visible = true
            UIKit.FloatBtn.Visible = false
        end
    end

    function Vis.toggle() Vis.setOpen(not Runtime.VisualizerOpen) end
    Runtime.OnLogUpdated = Vis.updateLogs
    Runtime.OnVisualizerRefresh = Vis.refreshAll
end

-- ==========================================
-- LIVE UI REFRESHERS, PROJECTION ENGINE & STATE SYNC
-- ==========================================
local function getGroupTotals(state)
    local totalWorth = tonumber(state.groupWorth) or tonumber(state.netWorth) or 0
    local activeProfit = (type(state.pnl) == "table" and tonumber(state.pnl.net)) or 0
    local totalProfit, companyCount = activeProfit, 1
    local grp = type(state.group) == "table" and state.group or nil
    if grp and type(grp.companies) == "table" and #grp.companies > 0 then
        local sumP, valid = 0, 0
        for _, comp in ipairs(grp.companies) do
            if type(comp) == "table" then valid = valid + 1; sumP = sumP + (tonumber(comp.profit) or 0) end
        end
        if valid > 0 then companyCount = valid; if valid > 1 or sumP ~= 0 then totalProfit = sumP end end
    end
    return totalWorth, totalProfit, companyCount
end

UIKit.refreshDirectorMoodUI = function(state)
    if Runtime.IsCyclingSubs or type(state) ~= "table" or not UI.DirectorMoodLabel or not UI.DirectorMoodLabel.Parent then return end
    local dirInfo = LogicHelper.extractDirectors(state)
    local rivalSuffix = (type(state.board) == "table" and type(state.board.rival) == "table") and " · 🦈Rival" or ""
    local holdFloor = Settings.KeepDirectorMood and (tonumber(Runtime.DirectorCashFloor.main) or 0) or 0
    local holdSuffix = (holdFloor > 0) and (" · Hold " .. U.formatMoney(holdFloor)) or ""
    local noDebtSuffix = (Settings.KeepDirectorMood and Runtime.DirectorNoDebtHold) and " · NoDebt" or ""

    if #dirInfo.list > 0 then
        local color, tag = Theme.Green, dirInfo.perk and "PERK +5%" or "BAGUS"
        if dirInfo.lowestMood < 40 then color, tag = Theme.Red, "BAHAYA"
        elseif dirInfo.lowestMood < dirInfo.perkAt then color, tag = Theme.Gold, "NAIKKAN" end
        UI.DirectorMoodLabel.Text = string.format("Board %dD [%s]: %s%s%s%s", dirInfo.seatedCount, tag, dirInfo.summary, holdSuffix, noDebtSuffix, rivalSuffix)
        UI.DirectorMoodLabel.TextColor3 = color
    elseif type(state.board) == "table" and state.board.formed ~= true then
        UI.DirectorMoodLabel.Text = string.format("Boardroom: Terbentuk dalam %d tick", math.max(0, math.floor(tonumber(state.board.startsIn) or 0)))
        UI.DirectorMoodLabel.TextColor3 = Theme.Muted
    elseif state.isSub ~= true then
        UI.DirectorMoodLabel.Text = "Boardroom: Menunggu data 3-4 Directors..."
        UI.DirectorMoodLabel.TextColor3 = Theme.Muted
    end
end

local function recordWorthSample(state)
    if type(state) ~= "table" or state.hasCompany ~= true or Runtime.IsCyclingSubs or state.isSub == true then return end
    local tickVal = tonumber(state.tick)
    local curWorth = tonumber(state.groupWorth) or tonumber(state.netWorth) or 0
    local now = os.clock()
    if Runtime.LastProjTick == nil or (tickVal and tickVal < Runtime.LastProjTick) then
        Runtime.LastProjTick, Runtime.LastProjWorth, Runtime.LastProjTime = tickVal, curWorth, now
        Runtime.EmaDeltaPerTick, Runtime.SampleCount = nil, 0
        return
    end
    if tickVal and tickVal > Runtime.LastProjTick and (now - Runtime.LastProjTime) >= 15 then
        local rawDelta = (curWorth - (Runtime.LastProjWorth or curWorth)) / math.max(1, tickVal - Runtime.LastProjTick)
        local _, gp = getGroupTotals(state)
        local baseRef = math.max(math.abs(gp) * 5, math.abs(curWorth) * 0.25, 10000)
        local dpt = math.clamp(rawDelta, -baseRef, baseRef)
        Runtime.EmaDeltaPerTick = (Runtime.EmaDeltaPerTick == nil) and dpt or (Runtime.EmaDeltaPerTick * 0.6 + dpt * 0.4)
        Runtime.SampleCount = Runtime.SampleCount + 1
        Runtime.LastProjTick, Runtime.LastProjWorth, Runtime.LastProjTime = tickVal, curWorth, now
    end
end

UIKit.refreshProjectionUI = function(state)
    if Runtime.IsCyclingSubs or type(state) ~= "table" or not UI.Proj.CurrentWorth then return end
    local curWorth, groupProfit, companyCount = getGroupTotals(state)
    local ratePerTick, modeNote = groupProfit, ""
    if Settings.ProjMode == "Trend" then
        if Runtime.EmaDeltaPerTick ~= nil and Runtime.SampleCount >= 1 then
            ratePerTick = Runtime.EmaDeltaPerTick
            modeNote = string.format("Basis: Tren aktual (%d tick) · Profit grup: %s%s/tick (%d prsh)", Runtime.SampleCount, groupProfit >= 0 and "+" or "", U.formatMoney(groupProfit), companyCount)
        else
            modeNote = string.format("Basis: Profit grup (%d prsh) · Menunggu tick berikutnya...", companyCount)
        end
    else
        modeNote = string.format("Basis: Total profit %d perusahaan saat ini (stabil).", companyCount)
    end

    UI.Proj.CurrentWorth.Text = U.formatMoney(curWorth)
    UI.Proj.RatePerTick.Text = (ratePerTick >= 0 and "+" or "") .. U.formatMoney(ratePerTick)
    UI.Proj.RatePerTick.TextColor3 = ratePerTick > 0 and Theme.Green or (ratePerTick < 0 and Theme.Red or Theme.Muted)
    UI.Proj.RateSource.Text = modeNote

    local curRank, nextRank = U.getRankInfo(curWorth)
    if nextRank then
        local pct = math.clamp((curWorth - curRank.worth) / math.max(1, nextRank.worth - curRank.worth), 0, 1)
        local rem = math.max(0, nextRank.worth - curWorth)
        UI.Proj.RankHeader.Text = string.format("%s  →  %s (%s)", curRank.name, nextRank.name, U.formatMoney(nextRank.worth))
        UI.Proj.RankBarFill.Size = UDim2.fromScale(pct, 1)
        UI.Proj.RankBarFill.BackgroundColor3 = pct >= 0.8 and Theme.Gold or Theme.Green
        UI.Proj.RankMeta.Text = (ratePerTick > 0)
            and string.format("Progres: %.1f%% · Kurang %s · ETA ~%d tick (%s)", pct * 100, U.formatMoney(rem), math.ceil(rem / ratePerTick), U.formatDurationFromTicks(math.ceil(rem / ratePerTick)))
            or string.format("Progres: %.1f%% · Kurang %s · Naikkan profit untuk ETA", pct * 100, U.formatMoney(rem))
    else
        UI.Proj.RankHeader.Text = curRank.name .. " (RANK MAKSIMAL!)"
        UI.Proj.RankBarFill.Size = UDim2.fromScale(1, 1)
        UI.Proj.RankBarFill.BackgroundColor3 = Theme.Gold
        UI.Proj.RankMeta.Text = "Selamat! Pangkat tertinggi tercapai."
    end

    local maxAbs = math.max(1, math.abs(ratePerTick * 240))
    for _, row in ipairs(UI.Proj.Rows) do
        local delta = ratePerTick * row.ticks
        local sign = delta >= 0 and "+" or ""
        row.worthLbl.Text = U.formatMoney(curWorth + delta)
        row.worthLbl.TextColor3 = delta >= 0 and Theme.Green or Theme.Red
        row.deltaLbl.Text = (curWorth > 0)
            and string.format("%s%s  (%s%.1f%%)", sign, U.formatMoney(delta), sign, (delta / curWorth) * 100)
            or string.format("%s%s", sign, U.formatMoney(delta))
        row.bar.Size = UDim2.fromScale(math.clamp(math.abs(delta) / maxAbs, 0.04, 1), 1)
        row.bar.BackgroundColor3 = delta >= 0 and Theme.Accent or Theme.Red
    end

    local cTicks = tonumber(Settings.ProjCustomTicks) or 100
    local cDelta = ratePerTick * cTicks
    local cSign = cDelta >= 0 and "+" or ""
    UI.Proj.CustomTitle.Text = string.format("SIMULASI +%d TICK  (%s)", cTicks, string.upper(U.formatDurationFromTicks(cTicks)))
    UI.Proj.CustomWorth.Text = U.formatMoney(curWorth + cDelta)
    UI.Proj.CustomWorth.TextColor3 = cDelta >= 0 and Theme.Green or Theme.Red
    UI.Proj.CustomDetail.Text = string.format("Tambahan: %s%s · Perkiraan Pangkat: %s", cSign, U.formatMoney(cDelta), U.getRankInfo(curWorth + cDelta).name)
end

local function acceptNewState(newState)
    if type(newState) ~= "table" then return end
    Runtime.LatestState = newState
    Runtime.LastStateTime = os.clock()
    Runtime.LocalSpentCash, Runtime.LocalSpentMain = 0, 0
    Runtime.LocalSpentCid = U.getCid(newState)

    if newState.hasCompany ~= true then
        U.refreshBotActivity(newState)
        return
    end

    if newState.isSub == true then
        LogicHelper.recordSubTelemetry(newState)
    elseif not Runtime.IsCyclingSubs then
        LogicHelper.buildCompanySnapshot(newState)
        pcall(Auto.syncDirectorCashFloor, newState)
    end

    recordWorthSample(newState)
    if not Runtime.IsCyclingSubs then
        local cash = tonumber(newState.cash) or 0
        local worth = tonumber(newState.groupWorth) or tonumber(newState.netWorth) or 0
        local profit = (type(newState.pnl) == "table" and tonumber(newState.pnl.net)) or 0
        if UI.CashLabel then UI.CashLabel.Text = U.formatMoney(cash); UI.CashLabel.TextColor3 = cash < 0 and Theme.Red or Theme.Green end
        if UI.WorthLabel then UI.WorthLabel.Text = U.formatMoney(worth) end
        if UI.ProfitLabel then UI.ProfitLabel.Text = (profit >= 0 and "+" or "") .. U.formatMoney(profit); UI.ProfitLabel.TextColor3 = profit >= 0 and Theme.Green or Theme.Red end

        pcall(Kite.refreshStatusUI, newState)
        UIKit.refreshDirectorMoodUI(newState)
        refreshSynergyStatusUI(newState)
        UIKit.refreshProjectionUI(newState)
        pcall(Stock.refreshMonitorUI, newState)
        if UIKit.TabPages.Market and UIKit.TabPages.Market.Visible and type(Stock.refreshProxyPicker) == "function" then
            pcall(Stock.refreshProxyPicker, false, false)
        end
        U.refreshBotActivity(newState)
        if Runtime.VisualizerOpen then pcall(Vis.refreshAll, newState) end
    end
end
Runtime.OnStateRefreshed = acceptNewState

-- Auto-Load Per-Account Config on Startup (+ Sync Dropdown, Kiting & Synergy Bar)
pcall(ConfigMgr.load, UIControls, UIKit.Main, UIKit.updateResponsiveScale, false)
UIKit.syncPostSettingChange()
refreshSynergyStatusUI(Runtime.LatestState)
pcall(Kite.refreshStatusUI, Runtime.LatestState)
if type(UIKit.syncPresetDropdown) == "function" then pcall(UIKit.syncPresetDropdown, Runtime.ActivePresetName) end
if type(Runtime.OnMasterEngineSync) == "function" then pcall(Runtime.OnMasterEngineSync) end

-- Bind State RemoteEvent + Anti-AFK + Initial Pull
local StateEvent = U.getRemote("State")
if StateEvent and StateEvent:IsA("RemoteEvent") then
    U.addConn(StateEvent.OnClientEvent:Connect(acceptNewState))
end

U.addConn(LocalPlayer.Idled:Connect(function()
    if not Settings.AntiAFK then return end
    local okVU = false
    if S.VirtualUser then
        okVU = pcall(function() S.VirtualUser:CaptureController(); S.VirtualUser:ClickButton2(Vector2.new()) end)
    end
    if not okVU and S.VirtualInputManager then
        pcall(function()
            S.VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.RightShift, false, game)
            task.wait(0.05)
            S.VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.RightShift, false, game)
        end)
    end
end))

task.spawn(function()
    local st = U.safeInvoke("GetState")
    if type(st) == "table" then
        acceptNewState(st)
        U.pushLog("Connected V5.4 (0->100 Legacy -> 7x ∞ Pump): " .. tostring(st.name or "New Account"))
        task.delay(0.5, function()
            if Runtime.Alive and Runtime.LatestState and Runtime.LatestState.hasCompany == true then
                local prices = Stock.getMarketData(true)
                pcall(Stock.refreshMonitorUI, Runtime.LatestState, prices)
                pcall(Kite.refreshStatusUI, Runtime.LatestState)
                if Settings.AutoSynergyDeals then
                    pcall(Auto.fetchDeals, true)
                    refreshSynergyStatusUI(Runtime.LatestState)
                end
                if type(Stock.refreshProxyPicker) == "function" then pcall(Stock.refreshProxyPicker, false, true) end
                if Runtime.VisualizerOpen then pcall(Vis.refreshAll, Runtime.LatestState) end
            end
        end)
    end
end)

-- Lightweight 1s Tick Countdown + Ad Closer Loop (Zero FPS Drop)
task.spawn(function()
    while Runtime.Alive do
        local secLeft, isValid = U.getSecondsToNextTick(Runtime.LatestState)
        if isValid then
            local left = math.clamp(math.ceil(secLeft), 0, GameConfig.TICK_SECONDS or 30)
            if UI.TickLabel then
                UI.TickLabel.Text = tostring(left) .. "s"
                UI.TickLabel.TextColor3 = left <= 4 and Theme.Green or Theme.Gold
            end
            if Runtime.VisualizerOpen then pcall(Vis.updateTickOnly, secLeft) end
        end
        if Settings.AutoCloseAd and not Runtime.BotPaused then pcall(Auto.closeFinishedAds) else Runtime.AdCurrentlyOpen = false end
        task.wait(1)
    end
end)

-- ==========================================
-- V5.4 MAIN AUTOMATION LOOP (0->100 LEGACY -> 7x ∞ PUMP + VALUATION GATE + MASTER STOP ENGINE)
-- ==========================================
task.spawn(function()
    while Runtime.Alive do
        if type(Runtime.LatestState) ~= "table" or (os.clock() - Runtime.LastStateTime) > 45 then
            local fetched = U.safeInvoke("GetState")
            if type(fetched) == "table" then acceptNewState(fetched) end
        end

        if Runtime.BotPaused then
            U.refreshBotActivity(Runtime.LatestState)
            task.wait(0.75)
        elseif type(Runtime.LatestState) == "table" and Runtime.LatestState.hasCompany ~= true then
            if Settings.AutoCreateCompany then
                pcall(Auto.createCompanyIfNeeded, Runtime.LatestState)
            end
            U.refreshBotActivity(Runtime.LatestState)
            task.wait(2.0)
        else
            if not Settings.AutoBuild then table.clear(Runtime.SavingForTier) end
            if not Settings.KeepDirectorMood then Runtime.DirectorCashFloor.main, Runtime.DirectorNoDebtHold = 0, false end
            if not Settings.AutoMegaproject or (Settings.AutoSellEmpire and Settings.AutoSellEmpireMode ~= "Max24") then
                Runtime.MainNeedsEmpireCash, Runtime.MainNextMegaCost = false, 0
            end

            local curSt = U.getFreshState()
            if curSt and curSt.isSub == true and not Settings.AutoCycleSubs then
                local hasMain = Settings.AutoIPO or Settings.AutoBoardroom or Settings.KeepDirectorMood
                    or Settings.AutoMegaproject or Settings.AutoSellEmpire or Settings.AutoRaceReset or Settings.AutoBuyProxy
                    or Settings.AutoBuySubs or Settings.AutoSynergyDeals or Settings.AutoFlipSubs or Settings.AutoFundSubs
                    or Settings.AutoSellSubs or Settings.AutoDebtKite
                if hasMain and not U.onCooldown("SubManualWarn", 60) then
                    U.pushLog("Info: Kamu di Sub (AutoCycleSubs OFF) - fitur Main jeda sementara.")
                end
            end

            local function runStep(enabled, fn)
                if not enabled or not Runtime.Alive or Runtime.BotPaused then return end
                local st = U.getFreshState()
                if st then pcall(fn, st) end
            end

            -- 0. Tolak otomatis popup PvP Duel agar tidak ganggu AFK
            runStep(Settings.AutoDeclineDuel, Auto.declineDuels)

            -- 1. Auto SellEmpire (0->100 Legacy + Auto-Switch 7x ∞ Pump) & Weekly Race Pre-Reset PALING AWAL
            local soldEmpire = false
            if (Settings.AutoSellEmpire or Settings.AutoRaceReset) and Runtime.Alive and not Runtime.BotPaused then
                local st = U.getFreshState()
                if st then
                    local okS, didSell = pcall(Auto.checkAndSellEmpire, st)
                    if okS and didSell == true then soldEmpire = true end
                end
            end

            if not soldEmpire and not Runtime.BotPaused then
                -- 2. Sinkronkan Cash Floor (T-8) & cek Guard Window NextTick <= 4s (anti overdraft 0.5%)
                runStep(Settings.KeepDirectorMood, Auto.syncDirectorCashFloor)
                local preTickGuard, secLeft = U.isPreTickGuardWindow(U.getFreshState())

                if preTickGuard then
                    U.setBotActivity(string.format("NextTick <= 4s (%ds): Guard anti-overdraft & Cash Floor Director", math.ceil(secLeft)))
                    local st = U.getFreshState()
                    if st and (tonumber(st.cash) or 0) < 0 and Settings.AutoTakeLoan and not Settings.AutoRepayLoan then
                        pcall(Auto.autoTakeLoan, st, false)
                    end
                    runStep(Settings.AutoBuyProxy, Stock.runProxyBuyer)
                    U.refreshBotActivity(U.getFreshState())
                else
                    -- 3. Klaim gratis, Profit Rush Ad, Club Warp (Sprint <$5M), & IPO Gate (kas 85% + worth/val 72%)
                    runStep(Settings.AutoDailyGoals, Auto.claimDailyAndGoals)
                    runStep(Settings.AutoAds, Auto.watchAds)
                    runStep(Settings.AutoFreeRewards, Auto.claimFreeRewards)
                    runStep(Settings.AutoIPO, function(st) Auto.goPublic(st, false) end)

                    -- 4. Proxy Auto-Follow Snipe 1.5s (prioritas tinggi sebelum belanja lain!)
                    runStep(Settings.AutoBuyProxy, Stock.runProxyBuyer)

                    -- 5. V5.4 DEBT-KITING BLITZ (No-Debt Bypass saat Mega-IPO + Valuation Gate + Full Unwind + 7x ∞)
                    if Settings.AutoDebtKite and not Settings.AutoRepayLoan then
                        runStep(true, function(st) Kite.runBlitz(st, false) end)
                    end

                    -- Tahan sementara belanja/unwind/transfer jika sedang mengumpulkan kas/valuasi menuju Mega-IPO
                    local holdMegaIPO = Kite.isHoldingForMegaIPO(U.getFreshState())

                    -- 6. Smart Auto-Unwind (lunasi perusahaan berutang terbesar dulu dari profit/Oracle)
                    if Settings.AutoDebtKite and Settings.KiteAutoUnwind and not Settings.AutoRepayLoan and not holdMegaIPO then
                        runStep(true, function(st) Kite.runAutoUnwind(st, false) end)
                    end

                    -- 7. Utang Bank Pass-1 (Full Repay ATAU Credit Surfing +3% + Cicil Berkala)
                    if Settings.AutoRepayLoan then
                        runStep(true, Auto.repayLoan)
                    else
                        runStep(Settings.SmartGradualRepay and not holdMegaIPO, Auto.smartGradualRepay)
                        if Settings.AutoTakeLoan and not holdMegaIPO then
                            runStep(true, function(st) Auto.autoTakeLoan(st, false) end)
                        end
                    end

                    -- 8. Boardroom (Inbox Exact card.cost/card.k, Rival 60% Buyout + Request 3-4 Directors)
                    runStep(Settings.AutoBoardroom and not holdMegaIPO, Auto.handleBoardroom)
                    runStep(Settings.KeepDirectorMood and not holdMegaIPO, Auto.maintainDirectorMoods)

                    -- 9. Megaproject ($1T Official Gate + Liquidate Parkir saat cukup)
                    runStep(Settings.AutoMegaproject and not holdMegaIPO, Auto.buildMegaprojects)

                    -- 10. Sub Flipping -> Jual Sub -> Early Synergy (tahan saat holdMegaIPO) -> Beli/Dirikan Sub (tetap aktif buat buka 6 slot!)
                    runStep(Settings.AutoFlipSubs and not holdMegaIPO, Auto.autoFlipSubsidiaries)
                    runStep(Settings.AutoSellSubs and not holdMegaIPO, Auto.autoSellSubsidiary)
                    runStep(Settings.AutoSynergyDeals and not holdMegaIPO, function(st)
                        Auto.buySynergyDeals(st)
                        refreshSynergyStatusUI(U.getFreshState() or st)
                    end)
                    runStep(Settings.AutoBuySubs, Auto.autoBuySubsidiary)

                    -- 11. Kontrak (+10% Bonus), Exact Crowding Pricing, Prop Arbitrage & 7x Parallel Slope Oracle
                    runStep(Settings.AutoContracts and not holdMegaIPO, Auto.acceptContracts)
                    runStep(Settings.AutoPricing, Auto.optimizeStorePrices)
                    runStep(Settings.AutoPropertyArbitrage and not holdMegaIPO, Auto.runPropertyArbitrage)
                    runStep(Settings.AutoStocks and not holdMegaIPO, function(st) Stock.runTrader(st, false) end)

                    -- 12. Ekspansi (Co-Location + Bulk 10x), Wave Upgrade & Exact Payback-Tick R&D
                    runStep(Settings.AutoBuild and not holdMegaIPO, Auto.autoBuild)
                    runStep(Settings.AutoUpgrade and not holdMegaIPO, Auto.upgradeUnits)
                    runStep(Settings.AutoResearch and not holdMegaIPO, Auto.buyResearch)

                    -- 13. Double-Pass TakeLoan setelah Build/Upgrade langsung cairkan kenaikan credit limit
                    if Settings.AutoTakeLoan and not Settings.AutoRepayLoan and not holdMegaIPO then
                        runStep(true, function(st) Auto.autoTakeLoan(st, true) end)
                    end

                    -- 14. Cycle Subsidiari (Safe Skip-Maxed + 7x ∞ Sweep) & Transfer 2 Arah (+ Modal $750B/Sub)
                    runStep(Settings.AutoCycleSubs and not holdMegaIPO, Auto.cycleCompanies)
                    runStep(Settings.AutoFundSubs and not holdMegaIPO, Auto.autoFundSubsidiaries)

                    pcall(Kite.refreshStatusUI, U.getFreshState())
                    U.refreshBotActivity(U.getFreshState())
                end
            end

            local secNow, validTick = U.getSecondsToNextTick(Runtime.LatestState)
            local waitDelay = (validTick and secNow >= 25 and secNow <= 30)
                and math.min(0.65, tonumber(Settings.LoopDelay) or 1.5)
                or math.clamp(tonumber(Settings.LoopDelay) or 1.5, 0.5, 5.0)
            task.wait(waitDelay)
        end
    end
end)

-- ==========================================
-- ZERO-LEAK CLEANUP (RE-EXECUTE SAFE)
-- ==========================================
local function cleanup()
    if not Runtime.Alive then return end
    Runtime.Alive = false
    Runtime.BotPaused = true
    Runtime.KiteActive = false
    Runtime.KitePhase = "STOPPED"
    Runtime.VisualizerOpen = false
    Runtime.OnStateRefreshed = nil
    Runtime.OnVisualizerRefresh = nil
    Runtime.OnLogUpdated = nil
    Runtime.OnMasterEngineSync = nil
    Runtime.DirectorCashFloor.main = 0
    Runtime.DirectorNoDebtHold = false
    Runtime.MainIsMaxed = false
    Runtime.MainNeedsEmpireCash = false
    Runtime.MainNextMegaCost = 0
    Runtime.CachedRawMarket = nil
    Runtime.CachedMarket = nil
    Runtime.CachedDeals = nil

    UIKit.dropAllTempConns()
    UIKit.disconnectViewport()
    if type(Vis.disconnectViewport) == "function" then pcall(Vis.disconnectViewport) end
    for _, page in pairs(UIKit.TabPages) do
        if page and page.Parent then page.ScrollingEnabled = true end
    end
    if Settings.SaveConfig then pcall(ConfigMgr.save, UIKit.Main, true) end
    if Runtime.RenderingDisabled then pcall(function() S.RunService:Set3dRenderingEnabled(true) end) end
    for _, conn in ipairs(Runtime.Connections) do pcall(function() conn:Disconnect() end) end
    table.clear(Runtime.Connections)
    if Vis.ScreenGui and Vis.ScreenGui.Parent then Vis.ScreenGui:Destroy() end
    if UIKit.ScreenGui and UIKit.ScreenGui.Parent then UIKit.ScreenGui:Destroy() end
end

Env.__CorporateHubCleanup = cleanup
U.addConn(UIKit.CloseBtn.Activated:Connect(cleanup))
-- === SELESAI: GABUNGKAN PART 1/4 + PART 2/4 + PART 3/4 + PART 4/4 (V5.4 FINAL · ZERO-BUG · 7x ∞ PUMP) ===
