--[[
    CORPORATE: Business Empire - Full Auto Manager Hub (Part 1: Final Audited High-Speed Core Engine)
    - 100% Verified 1:1 against Shared.Config, PageMarket, PageBoardroom, PageGroup, PageEmpire & ClientMain
    - Zero external dependencies (Pure Luau UI, 100% Universal Executor Support, 0 FPS Drop)
    - Per-Account Config Isolation: CorporateHub_Config_<UserId>.json (Multi-Instance & Proxy Safe)
    - $1.2T Empire Gate: Megaprojects & MainNeedsEmpireCash strictly wait until Group Worth >= $1.2T;
      AutoBuild, AutoUpgrade, BuyResearch, Stock & FundSubs all respect MainNeedsEmpireCash uniformly
    - Non-Blocking Tier Saving: Never freezes AutoUpgrade or AutoFundSubs; max 8-tick wait when >= 65% funded
    - Stale-Safe Turbo Expansion: 10x burst build (0.8s cd, verifies LastStateTime per step against >300ms ping),
      0.4s replace cooldown, 6s active sub cycle, uncapped Smart Seed (up to 25% Main cash), all-subs funding
    - Tier-Aware REGION_POOL Anti-Saturation: Filters out low-pool products at high tiers, fills Pharma & Energy
      retail pools >= 90% first, then pivots to Smart City (Property T6) without pool decay
    - Exact 2-Way TransferCash(fromId, toId, amt), Auto IPO (bool/table safe), 3-4 Director Mood Engine,
      One-Shot NPC Swing (Zero DCA), Audited Proxy Whitelist Buyer (12x step-down), Smart 100% Leverage
]]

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
pcall(function()
    S.VirtualUser = game:GetService("VirtualUser")
end)
pcall(function()
    S.VirtualInputManager = game:GetService("VirtualInputManager")
end)

local LocalPlayer = S.Players.LocalPlayer
local RemotesFolder = S.ReplicatedStorage:WaitForChild("Remotes", 15)
if not RemotesFolder then
    warn("[CorporateHub] ReplicatedStorage.Remotes tidak ditemukan.")
    return
end

-- Load game Config & Boardroom modules with 1:1 exact fallback (Shared.Config & Shared.Boardroom)
local FallbackConfig = {
    TICK_SECONDS = 30,
    MAX_UNITS = 80,
    MAX_LEVEL = 5,
    LEVEL_OUTPUT = 0.25,
    UPGRADE_COST = 0.5,
    RESALE = 0.7,
    SPOT_PRICE = 0.5,
    PRICE_MIN = 0.5,
    PRICE_MAX = 2.5,
    PRICE_STEP = 0.05,
    NPC_STOCK_PRICE = 0.95,
    SHIPPING = 0.04,
    DEMAND_AT_REF = 0.9,
    REGION_POOL = 250000,
    BRAND_CAP = 0.3,
    MARKETING_BRAND = 0.01,
    FINANCE_CREDIT = 0.03,
    LOAN_RATE = 0.002,
    LOAN_MAX_RATIO = 0.5,
    OVERDRAFT_RATE = 0.005,
    TOTAL_SHARES = 1000000000,
    SHARE_FEE = 0.0025,
    IPO_MIN_WORTH = 1000000,
    FLOAT_OPTIONS = { 0.1, 0.25, 0.5 },
    NPC_IPO_TAKE = 0.3,
    CONTRACT_PENALTY = 0.5,
    CONTRACT_CANCEL_FEE = 0.15,
    CONTRACT_BONUS = 0.1,
    BROKER_PRICE = 1.15,
    RESEARCH_MAX = 10,
    SUB_SLOTS_AT = { 500000, 5000000, 50000000, 500000000 },
    SUB_MAX = 6,
    SUB_MIN_SEED = 100000,
    SUB_FEE = 25000,
    ACQUISITION_PREMIUM = 1.2,
    ACQUISITION_CAPITAL = 0.05,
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
        factory  = { name = "Factory",     usesProduct = true,  tiers = {
            { name = "Workshop", cost = 11000, capacity = 2000, unlock = 0 },
            { name = "Factory", cost = 90000, capacity = 15000, unlock = 100000 },
            { name = "Industrial Plant", cost = 700000, capacity = 110000, unlock = 750000 },
            { name = "Megafactory", cost = 5000000, capacity = 750000, unlock = 5000000 },
            { name = "Gigafactory", cost = 40000000, capacity = 6200000, unlock = 25000000 },
            { name = "Global Production Hub", cost = 320000000, capacity = 52000000, unlock = 250000000 },
        }},
        store    = { name = "Store",       usesProduct = true,  tiers = {
            { name = "Corner Shop", cost = 12000, capacity = 2000, unlock = 0 },
            { name = "Retail Store", cost = 95000, capacity = 15000, unlock = 100000 },
            { name = "Department Store", cost = 720000, capacity = 110000, unlock = 750000 },
            { name = "Retail Chain", cost = 5200000, capacity = 750000, unlock = 5000000 },
            { name = "Hypermarket Group", cost = 42000000, capacity = 6200000, unlock = 25000000 },
            { name = "Global Retail Empire", cost = 330000000, capacity = 52000000, unlock = 250000000 },
        }},
        media    = { name = "Media",       usesProduct = false, tiers = {
            { name = "Blog Network", cost = 8000, unlock = 0 },
            { name = "Radio Station", cost = 70000, unlock = 100000 },
            { name = "TV Channel", cost = 550000, unlock = 750000 },
            { name = "Media Empire", cost = 4000000, unlock = 5000000 },
            { name = "Streaming Platform", cost = 32000000, unlock = 25000000 },
            { name = "Media Conglomerate", cost = 260000000, unlock = 250000000 },
        }},
        property = { name = "Real Estate", usesProduct = false, tiers = {
            { name = "Apartment", cost = 30000, unlock = 0 },
            { name = "Office Building", cost = 250000, unlock = 100000 },
            { name = "Shopping Mall", cost = 2000000, unlock = 750000 },
            { name = "Skyscraper", cost = 15000000, unlock = 5000000 },
            { name = "Business District", cost = 120000000, unlock = 25000000 },
            { name = "Smart City", cost = 950000000, unlock = 250000000 },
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
        { sym = "ATLS", name = "Atlas Motors",    base = 42,  vol = 0.12 },
        { sym = "HLXP", name = "Helix Pharma",    base = 118, vol = 0.10 },
        { sym = "NOVA", name = "Nova Systems",    base = 265, vol = 0.16 },
        { sym = "GRDN", name = "Garden Foods",    base = 31,  vol = 0.07 },
        { sym = "SKYL", name = "Skyline Air",     base = 18,  vol = 0.18 },
        { sym = "TERA", name = "Terra Energy",    base = 74,  vol = 0.11 },
        { sym = "MRDN", name = "Meridian Bank",   base = 56,  vol = 0.08 },
        { sym = "PIXL", name = "Pixel Media",     base = 23,  vol = 0.17 },
        { sym = "ORBT", name = "Orbit Logistics", base = 37,  vol = 0.10 },
        { sym = "LUXE", name = "Luxe Living",     base = 89,  vol = 0.09 },
    },
}

local FallbackBoardroom = {
    DIRECTORS = {
        { id = "g", name = "Victoria Hale",   role = "Growth Director",  initials = "VH", color = "primary" },
        { id = "p", name = "Marcus Chen",     role = "Finance Director", initials = "MC", color = "green" },
        { id = "b", name = "Amara Okafor",    role = "Brand Director",   initials = "AO", color = "purple" },
        { id = "s", name = "Sofia Lindqvist", role = "Shareholder Rep",  initials = "SL", color = "orange" },
    },
    PERK_AT = 70,
    PERK_AT_CHAIRMAN = 50,
    PERK = 0.05,
    MOOD_WIN = 12,
    MOOD_MISS = 10,
    RIVAL_WAR_PRICE = 0.95,
    RIVAL_BUY_BOOST = 0.06,
    RIVAL_BUY_TICKS = 30,
}

local GameConfig = FallbackConfig
local BoardroomConfig = FallbackBoardroom
do
    local shared = S.ReplicatedStorage:WaitForChild("Shared", 5)
    if shared then
        local okC, modC = pcall(function()
            local cfgObj = shared:WaitForChild("Config", 5)
            return (cfgObj and cfgObj:IsA("ModuleScript")) and require(cfgObj) or nil
        end)
        if okC and type(modC) == "table" and modC.Products then
            GameConfig = modC
        end

        local okB, modB = pcall(function()
            local brObj = shared:WaitForChild("Boardroom", 5)
            return (brObj and brObj:IsA("ModuleScript")) and require(brObj) or nil
        end)
        if okB and type(modB) == "table" and type(modB.DIRECTORS) == "table" then
            BoardroomConfig = modB
        end
    end
end

local function getUnitKindDef(kind)
    return (GameConfig.UnitKinds and GameConfig.UnitKinds[kind])
        or (FallbackConfig.UnitKinds and FallbackConfig.UnitKinds[kind])
end

-- Official Game Titles / Rank Milestones
local RankMilestones = {
    { worth = 0,     name = "🌱 Startup Founder" },
    { worth = 1e5,   name = "💼 Business Owner" },
    { worth = 5e5,   name = "👔 Executive" },
    { worth = 1e6,   name = "💎 Millionaire" },
    { worth = 1e7,   name = "🎩 Tycoon" },
    { worth = 1e8,   name = "🌐 Mogul" },
    { worth = 1e9,   name = "🏛️ Billionaire" },
    { worth = 1e10,  name = "🏙️ Magnate" },
    { worth = 1e12,  name = "🌍 Trillionaire" },
    { worth = 1e14,  name = "🪐 Global Titan" },
    { worth = 1e15,  name = "🚀 Interplanetary CEO" },
}

-- Per-Account Isolated Config File (Anti-Konflik Multi-Window / 5 Akun Proxy dalam 1 Workspace)
local USER_ID_TAG = tostring((LocalPlayer and LocalPlayer.UserId) or "default")
local CONFIG_FILE = "CorporateHub_Config_" .. USER_ID_TAG .. ".json"
local AUTOEXEC_FILE = "CorporateHub_AutoExec.lua"
local EMPIRE_START_WORTH = 1.2e12 -- Baru mulai bangun Megaprojects setelah Group Net Worth >= $1.2T

local Runtime = {
    Alive = true,
    LatestState = nil,
    LastStateTime = 0,
    LocalSpentCash = 0,
    LocalSpentMain = 0,
    LocalSpentCid = "",
    MainIsMaxed = false,
    MainNeedsEmpireCash = false,
    SavingForTier = {},
    DirectorCashFloor = {},
    DirectorNoDebtHold = false,
    LastGradualRepayTick = {},
    DebtHighWaterLimit = {},
    StockState = {},         -- Per-company One-Shot NPC Swing anti ping-pong tracker
    CachedRawMarket = nil,   -- Shared 4s full GetMarket() cache (NPC + Player/Proxy)
    CachedMarket = nil,      -- Shared 4s parsed NPC market price cache
    CachedMarketTime = 0,
    SubTelemetry = {},
    DirectorSummary = "",
    OnStateRefreshed = nil,  -- Hook diisi di Part 2 (acceptNewState)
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
}

local Settings = {
    LoopDelay = 1.5,
    ReservePct = 0,

    -- Auto Tab
    AutoDailyGoals = true,
    AutoFreeRewards = true,
    AutoAds = false,
    AutoCloseAd = true,
    AutoBuild = false,
    AutoBuildMode = "Smart",
    AutoReplaceOld = false,
    AutoContracts = false,
    SubContractMode = "SafeSurplus", -- "SafeSurplus" | "CancelOnly" | "Normal"
    AutoUpgrade = false,
    AutoResearch = false,
    AutoMegaproject = false,
    AutoIPO = false,                 -- Exact PageMarket GoPublic(IPOFloatPct) at $1M worth
    IPOFloatPct = 0.50,              -- 0.10 / 0.25 / 0.50
    AutoSellEmpire = false,          -- Exact PageEmpire SellEmpire() when legacy.canSell
    AutoSellEmpireMode = "Fast1",    -- "Fast1" (+1 Pt) | "Fast2" (+2 Pts) | "Fast3" (+3 Pts) | "Max24" (24/24 Megaprojects)
    AutoBoardroom = false,
    KeepDirectorMood = true,         -- Jaga mood 3-4 Director (VH, MC, AO + SL Shareholder Rep)
    DirectorMoodTarget = 80,         -- Target mood minimal (70/80/85/90)
    AutoRepayLoan = false,           -- Full repay langsung (OFF saat Leverage aktif)
    AutoTakeLoan = false,            -- Auto pinjam bank 100% di semua company (Main + Subs)
    LoanTargetPct = 1.00,            -- Target pinjaman 100% credit line (0.50 / 0.75 / 1.00)
    SmartGradualRepay = false,       -- Cicil utang berkala secara bertahap dari profit (zero ping-pong)
    GradualRepayPct = 0.20,          -- Porsi cash spendable per cicilan berkala
    GradualRepayEveryTicks = 8,      -- Interval cicilan berkala
    AutoCycleSubs = false,
    AutoFundSubs = false,
    SubFundMode = "MaxedOverflow",   -- "SmartTier" | "Aggressive" | "MaxedOverflow" | "KeepHealthy"
    SubFundPct = 1.00,               -- 0.15 / 0.25 / 0.35 / 0.50 / 1.00
    AutoBuySubs = false,
    SubBuyMode = "AcquireAndFound",
    AutoSellSubs = false,
    SubSellMode = "UpgradeSlot",

    -- Ops Tab
    AutoPricing = false,
    PriceMode = "Auto",
    SelKind = "factory",
    SelTier = 1,
    SelRegion = "AS",
    SelProd = "food",

    -- Market Tab (SIMPLIFIED ONE-SHOT NPC SWING - ZERO DCA + PROXY WHITELIST AUTO-BUYER)
    AutoStocks = false,
    SubAutoStocks = true,            -- Semua Subsidiari ikut One-Shot Swing saham NPC saat cycle
    StockAllocPct = 0.20,            -- 5% .. 100% (kelipatan 5%), Reserve-Safe & Debt-Agnostic
    StockBuyDipPct = 0.90,           -- 75% .. 96% dari base price untuk 1x entry murah (anti pisau jatuh)
    StockSellMinProfitPct = 0.05,    -- 5% .. 30% (kelipatan 5%) langsung jual 100% (All) setelah fee 0.25%
    AutoBuyProxy = false,            -- Auto borong saham proxy/player di Whitelist (Main only, Hold Permanen)
    ProxyWhitelist = "",             -- Pisahkan dengan koma: nama company, simbol ticker, username, atau UserId
    ProxyAllocPct = 0.80,            -- 10% .. 100% spendable cash Main untuk borong float proxy saat IPO

    -- Projection Tab
    ProjMode = "Linear",
    ProjCustomTicks = 100,

    -- Misc Tab
    AntiAFK = true,
    SaveConfig = true,
    AutoExecute = true,
    UltraFPS = false,
    LowMotion = false,
}

-- UI Reference Table (populated in Part 2)
local UI = {
    LogLabel = nil,
    CashLabel = nil,
    WorthLabel = nil,
    ProfitLabel = nil,
    TickLabel = nil,
    MarketInfoLabel = nil,
    MarketSubLabel = nil,
    ProxyStatusLabel = nil,
    DirectorMoodLabel = nil,
    StatusDot = nil,
    ConfigStatusLabel = nil,
    Proj = {
        CurrentWorth = nil,
        RatePerTick = nil,
        RateSource = nil,
        RankHeader = nil,
        RankMeta = nil,
        RankBarFill = nil,
        Rows = {},
        CustomTitle = nil,
        CustomWorth = nil,
        CustomDetail = nil,
    },
}

-- Utility Functions
local function addConn(conn)
    if conn then
        table.insert(Runtime.Connections, conn)
    end
    return conn
end

local function countEntries(tbl)
    if type(tbl) ~= "table" then return 0 end
    local n = 0
    for _ in pairs(tbl) do n = n + 1 end
    return n
end

local function formatMoney(n)
    n = tonumber(n) or 0
    local sign = n < 0 and "-" or ""
    local abs = math.abs(n)
    if abs >= 1e18 then return string.format("%s$%.2fQi", sign, abs / 1e18)
    elseif abs >= 1e15 then return string.format("%s$%.2fQa", sign, abs / 1e15)
    elseif abs >= 1e12 then return string.format("%s$%.2fT", sign, abs / 1e12)
    elseif abs >= 1e9 then return string.format("%s$%.2fB", sign, abs / 1e9)
    elseif abs >= 1e6 then return string.format("%s$%.2fM", sign, abs / 1e6)
    elseif abs >= 1e3 then return string.format("%s$%.1fK", sign, abs / 1e3)
    else return string.format("%s$%.0f", sign, abs) end
end

local function formatSharePrice(p)
    p = tonumber(p) or 0
    if p > 0 and p < 1 then
        return string.format("$%.4f", p)
    end
    return string.format("$%.2f", p)
end

local function formatDurationFromTicks(ticks)
    local sec = math.max(0, (tonumber(ticks) or 0) * (GameConfig.TICK_SECONDS or 30))
    if sec < 60 then
        return string.format("%d dtk", math.floor(sec))
    elseif sec < 3600 then
        local m = sec / 60
        if m == math.floor(m) then
            return string.format("%d mnt", m)
        end
        return string.format("%.1f mnt", m)
    elseif sec < 86400 then
        local h = sec / 3600
        if math.abs(h - math.floor(h)) < 0.05 then
            return string.format("%d jam", math.floor(h + 0.5))
        end
        return string.format("%.1f jam", h)
    else
        local d = sec / 86400
        if d > 99 then
            return ">99 hari"
        end
        return string.format("%.1f hari", d)
    end
end

local function getRankInfo(worth)
    worth = tonumber(worth) or 0
    local idx = 1
    for i, r in ipairs(RankMilestones) do
        if worth >= r.worth then
            idx = i
        end
    end
    return RankMilestones[idx], RankMilestones[idx + 1]
end

local function getCid(state)
    if type(state) == "table" and state.companyId ~= nil then
        return tostring(state.companyId)
    end
    return "main"
end

local function onCooldown(key, duration)
    local now = os.clock()
    local expiry = Runtime.Cooldowns[key]
    if expiry and now < expiry then
        return true
    end
    Runtime.Cooldowns[key] = now + (duration or 3)
    return false
end

local function setCooldown(key, duration)
    Runtime.Cooldowns[key] = os.clock() + (duration or 10)
end

local function isCooldownReady(key)
    local expiry = Runtime.Cooldowns[key]
    return (not expiry) or (os.clock() >= expiry)
end

local function getRemote(name)
    local cached = Runtime.RemoteCache[name]
    if cached and cached.Parent then
        return cached
    end
    local obj = RemotesFolder:FindFirstChild(name)
    if obj then
        Runtime.RemoteCache[name] = obj
    end
    return obj
end

local function safeInvoke(name, ...)
    local rf = getRemote(name)
    if not rf or not rf:IsA("RemoteFunction") then
        return false, "Remote tidak ditemukan: " .. tostring(name)
    end
    local args = table.pack(...)
    local ok, r1, r2, r3, r4, r5 = pcall(function()
        return rf:InvokeServer(table.unpack(args, 1, args.n))
    end)
    if not ok then
        return false, tostring(r1)
    end
    return r1, r2, r3, r4, r5
end

local function pushLog(msg)
    local stamp = os.date("%H:%M:%S")
    table.insert(Runtime.Logs, 1, string.format("[%s] %s", stamp, tostring(msg)))
    if #Runtime.Logs > 10 then
        table.remove(Runtime.Logs)
    end
    if UI.LogLabel and UI.LogLabel.Parent then
        UI.LogLabel.Text = table.concat(Runtime.Logs, "\n")
    end
end

local function getFreshState()
    local st = Runtime.LatestState
    if type(st) == "table" and st.hasCompany == true then
        return st
    end
    return nil
end

-- Fix #3: Polling cepat 0.05s dengan cap 0.55s agar tahan ping >300ms di Redfinger/MuMu
local function waitForStateUpdate(prevTime, maxWait, expectedCid)
    local waited = 0
    local cap = maxWait or 0.55
    while Runtime.Alive and waited < cap do
        local cur = Runtime.LatestState
        if Runtime.LastStateTime > prevTime and type(cur) == "table" then
            if not expectedCid or tostring(cur.companyId) == expectedCid then
                return cur
            end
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

local function trackSpend(state, amount, isMainCash)
    amount = tonumber(amount) or 0
    if amount <= 0 then return end
    local cid = getCid(state)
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

local function getOperatingCushion(state)
    if type(state) ~= "table" then return 0 end
    local unitCount = type(state.units) == "table" and countEntries(state.units) or 0
    if unitCount < 2 then return 0 end

    local rawCash = tonumber(state.cash) or 0
    local pnl = type(state.pnl) == "table" and state.pnl or nil
    local netProfit = (pnl and tonumber(pnl.net)) or 0

    if Settings.ReservePct <= 0.001 then
        if netProfit >= 0 then
            return 0
        end
        return math.min(math.abs(netProfit) * 2, math.max(0, rawCash * 0.15))
    end

    local opCost = 0
    if pnl then
        local wages = math.abs(tonumber(pnl.wages) or 0)
        local mats = math.abs(tonumber(pnl.materials) or tonumber(pnl.material) or 0)
        local upkeep = math.abs(tonumber(pnl.upkeep) or tonumber(pnl.overhead) or 0)
        local expenses = math.abs(tonumber(pnl.expenses) or tonumber(pnl.costs) or 0)
        opCost = math.max(expenses, wages + mats + upkeep)
    end

    if state.isSub == true then
        local dynamicFloor = math.max(opCost * 0.65, math.min(rawCash * 0.05, 50000))
        return math.min(dynamicFloor, math.max(0, rawCash * 0.25))
    end
    return opCost * 0.25
end

local function getSpendableCash(state, useMainCash)
    if type(state) ~= "table" then return 0 end
    local cid = getCid(state)
    local rawCash = tonumber(state.cash) or 0
    local spent = (Runtime.LocalSpentCid == cid) and Runtime.LocalSpentCash or 0

    if useMainCash and type(state.group) == "table" and type(state.group.mainCash) == "number" then
        rawCash = state.group.mainCash
        spent = Runtime.LocalSpentMain
    end

    local effectiveCash = rawCash - spent
    if effectiveCash <= 0 then return 0 end
    local reserveFloor = rawCash * Settings.ReservePct
    local cushion = (not useMainCash) and getOperatingCushion(state) or 0
    local dirFloor = 0
    if Settings.KeepDirectorMood and (useMainCash or state.isSub ~= true) then
        dirFloor = tonumber(Runtime.DirectorCashFloor.main) or 0
    end
    return math.max(0, effectiveCash - math.max(reserveFloor, cushion, dirFloor))
end

local function roundStep(val, step)
    step = step or 0.05
    return math.floor((val / step) + 0.5) * step
end

local function applyUltraFPS(enabled, silent)
    Settings.UltraFPS = enabled == true
    Runtime.RenderingDisabled = Settings.UltraFPS
    pcall(function()
        S.RunService:Set3dRenderingEnabled(not Settings.UltraFPS)
    end)
    if not silent then
        pushLog(Settings.UltraFPS and "3D Rendering OFF (Ultra FPS)" or "3D Rendering ON")
    end
end

local function applyLowMotion(enabled, silent)
    Settings.LowMotion = enabled == true
    safeInvoke("SaveSettings", {
        motion = Settings.LowMotion and "reduced" or "full",
        ticker = not Settings.LowMotion,
    })
    if not silent then
        pushLog(Settings.LowMotion and "Game motion reduced" or "Game motion restored")
    end
end

local function resetRunTrackersForPrestige()
    table.clear(Runtime.SavingForTier)
    table.clear(Runtime.SubTelemetry)
    table.clear(Runtime.LastGradualRepayTick)
    table.clear(Runtime.DebtHighWaterLimit)
    table.clear(Runtime.StockState)
    table.clear(Runtime.SubCreatedAt)
    table.clear(Runtime.SubLossStreak)
    table.clear(Runtime.SubLossLastTick)

    for k in pairs(Runtime.Cooldowns) do
        if type(k) == "string" and k:sub(1, 11) ~= "FreeReward_" then
            Runtime.Cooldowns[k] = nil
        end
    end

    Runtime.DirectorCashFloor.main = 0
    Runtime.DirectorNoDebtHold = false
    Runtime.MainIsMaxed = false
    Runtime.MainNeedsEmpireCash = false
    Runtime.LocalSpentCash = 0
    Runtime.LocalSpentMain = 0
    Runtime.GroupNameIdx = 1
    Runtime.LastProjTick = nil
    Runtime.LastProjWorth = nil
    Runtime.EmaDeltaPerTick = nil
    Runtime.SampleCount = 0
end

-- ==========================================
-- PER-ACCOUNT CONFIG & AUTO EXECUTE MANAGER (ISOLATED BY USERID)
-- ==========================================
local ConfigMgr = {}
local scheduleConfigSave -- diinisialisasi di Part 2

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
        if color then
            UI.ConfigStatusLabel.TextColor3 = color
        end
    end
end

function ConfigMgr.save(mainFrame, silent)
    if not ConfigMgr.hasFileAPI() then
        if not silent then
            pushLog("Save Config: executor tidak support writefile")
            ConfigMgr.setStatus("Status: Executor tidak mendukung file save")
        end
        return false
    end

    local payload = {
        version = 18,
        userId = USER_ID_TAG,
        settings = {},
        panelSize = mainFrame and { mainFrame.Size.X.Offset, mainFrame.Size.Y.Offset } or nil,
    }
    for k, v in pairs(Settings) do
        local tv = type(v)
        if tv == "boolean" or tv == "number" or tv == "string" then
            payload.settings[k] = v
        end
    end

    local okEnc, encoded = pcall(S.HttpService.JSONEncode, S.HttpService, payload)
    if not okEnc or type(encoded) ~= "string" then
        if not silent then pushLog("Save Config gagal encode JSON") end
        return false
    end

    local okWrite, err = pcall(writefile, CONFIG_FILE, encoded)
    if okWrite then
        local stamp = os.date("%H:%M:%S")
        ConfigMgr.setStatus("Status: Tersimpan (" .. stamp .. ") · " .. CONFIG_FILE)
        if not silent then
            pushLog("Config per-akun disimpan: " .. CONFIG_FILE)
        end
        return true
    else
        if not silent then pushLog("Save Config err: " .. tostring(err)) end
        return false
    end
end

function ConfigMgr.setupAutoExecute(silent)
    if not Settings.AutoExecute then
        Runtime.AutoExecQueued = false
        return false
    end

    local qot = getQueueOnTeleport()
    if qot and not Runtime.AutoExecQueued then
        local loaderCode = nil
        if type(Env.CorporateHubLoader) == "string" and Env.CorporateHubLoader ~= "" then
            loaderCode = Env.CorporateHubLoader
        elseif ConfigMgr.hasFileAPI() then
            local okEx, exists = pcall(isfile, AUTOEXEC_FILE)
            if okEx and exists then
                loaderCode = string.format(
                    'if isfile and isfile(%q) then loadstring(readfile(%q))() end',
                    AUTOEXEC_FILE, AUTOEXEC_FILE
                )
            end
        end

        if loaderCode then
            local okQ = pcall(qot, loaderCode)
            if okQ then
                Runtime.AutoExecQueued = true
                if not silent then
                    pushLog("Auto Execute: aktif untuk teleport/rejoin!")
                end
                return true
            end
        end
    end

    if not silent then
        pushLog("Auto Execute: Auto-Load Config per-akun aktif!")
    end
    return true
end

function ConfigMgr.load(uiControls, mainFrame, updateScaleFn, forceLoad)
    if not ConfigMgr.hasFileAPI() then
        ConfigMgr.setStatus("Status: Ready (File API tidak tersedia)")
        if forceLoad then pushLog("Muat Config: executor tidak support readfile") end
        return false
    end

    local okEx, exists = pcall(isfile, CONFIG_FILE)
    if not okEx or not exists then
        ConfigMgr.setStatus("Status: Belum ada config untuk akun ini (" .. USER_ID_TAG .. ")")
        if forceLoad then pushLog("Belum ada config tersimpan: " .. CONFIG_FILE) end
        return false
    end

    local okRead, raw = pcall(readfile, CONFIG_FILE)
    if not okRead or type(raw) ~= "string" or raw == "" then
        if forceLoad then pushLog("File config kosong / gagal dibaca") end
        return false
    end

    local okDec, data = pcall(S.HttpService.JSONDecode, S.HttpService, raw)
    if not okDec or type(data) ~= "table" or type(data.settings) ~= "table" then
        if forceLoad then pushLog("File config rusak / format invalid") end
        return false
    end

    if not forceLoad and data.settings.AutoExecute == false then
        Settings.AutoExecute = false
        if uiControls.AutoExecute then
            uiControls.AutoExecute.set(false, false)
        end
        ConfigMgr.setStatus("Status: Config ada (Auto Execute OFF - klik Muat Config)")
        return false
    end

    Runtime.IsLoadingConfig = true
    for key, val in pairs(data.settings) do
        if Settings[key] ~= nil then
            local ctrl = uiControls[key]
            if ctrl and type(ctrl.set) == "function" then
                ctrl.set(val, false)
            else
                Settings[key] = val
            end
        end
    end

    if mainFrame and type(data.panelSize) == "table" then
        local w = tonumber(data.panelSize[1])
        local h = tonumber(data.panelSize[2])
        if w and h then
            mainFrame.Size = UDim2.fromOffset(math.clamp(w, 400, 920), math.clamp(h, 340, 760))
            if updateScaleFn then updateScaleFn() end
        end
    end
    Runtime.IsLoadingConfig = false

    applyUltraFPS(Settings.UltraFPS, true)
    if Settings.LowMotion then
        task.spawn(applyLowMotion, true, true)
    end
    if Settings.AutoExecute then
        ConfigMgr.setupAutoExecute(true)
    end

    if forceLoad then
        ConfigMgr.setStatus("Status: Config dimuat manual (" .. os.date("%H:%M:%S") .. ")")
        pushLog("Config per-akun dimuat!")
    else
        ConfigMgr.setStatus("Status: Auto-load sukses · " .. CONFIG_FILE)
        pushLog("Auto Execute: Config per-akun dimuat!")
    end
    return true
end

-- ==========================================
-- SHARED SYNCHRONIZED LOGIC HELPERS (TIER-AWARE POOL CAP + ANTI-SATURATION + SMART CITY GATE)
-- ==========================================
local LogicHelper = {}
LogicHelper.BestProductPriority = { "pharma", "energy", "auto", "luxury", "food", "electronics", "furniture", "apparel" }
LogicHelper.StoreRegionPriority = { "NA", "EU", "AS", "SA", "ME" }

function LogicHelper.isCompanyListed(state)
    if type(state) ~= "table" then return false end
    local cid = getCid(state)
    if state.listed ~= nil and tostring(state.listed) == cid then
        return true
    end
    if type(state.deals) == "table" and type(state.deals.listed) == "table" then
        local lid = state.deals.listed.id
        if lid ~= nil and tostring(lid) == cid then
            return true
        end
    end
    return false
end

function LogicHelper.getUnlockWorth(state)
    return math.max(
        tonumber(state.unlockWorth) or 0,
        tonumber(state.groupWorth) or 0,
        tonumber(state.netWorth) or 0
    )
end

function LogicHelper.getHighestUnlockedTier(kind, worth)
    local kindDef = getUnitKindDef(kind)
    if not kindDef or type(kindDef.tiers) ~= "table" then return 1, nil end
    local bestIdx = 1
    local bestDef = kindDef.tiers[1]
    for i, t in ipairs(kindDef.tiers) do
        if (tonumber(t.unlock) or 0) <= worth then
            bestIdx = i
            bestDef = t
        end
    end
    return bestIdx, bestDef
end

-- Hitung total kapasitas demand dunia berdasarkan REGION_POOL * market * sum(region.demand) * 1.35
function LogicHelper.getWorldProductPoolCap(product)
    local prodsCfg = GameConfig.Products or FallbackConfig.Products
    local regsCfg = GameConfig.Regions or FallbackConfig.Regions
    local basePool = tonumber(GameConfig.REGION_POOL) or 250000
    local prodDef = product and prodsCfg[product] or nil
    local marketMult = (prodDef and tonumber(prodDef.market)) or 1
    local demandSum = 0
    for _, reg in ipairs(LogicHelper.StoreRegionPriority) do
        local rDef = regsCfg[reg]
        demandSum = demandSum + ((rDef and tonumber(rDef.demand)) or 1.0)
    end
    return basePool * marketMult * demandSum * 1.35
end

-- Fix #2: Produk hanya layak dibuka retail-nya jika total worldPoolCap >= 75% kapasitas 1 Store Tier tertinggi
-- Di Tier 6 (Store = $52M -> min pool $39M): hanya pharma ($99M) & energy ($413M) yang lolos (0 bocor ke food/auto!)
function LogicHelper.isProductViableForTier(product, worth)
    local _, highStoreDef = LogicHelper.getHighestUnlockedTier("store", worth)
    local highStoreCap = (highStoreDef and tonumber(highStoreDef.capacity)) or 2000
    local worldCap = LogicHelper.getWorldProductPoolCap(product)
    return worldCap >= (highStoreCap * 0.75)
end

-- Fix #1: Pastikan seluruh retail inti yang layak (pharma & energy di T6) sudah penuh >= 90% sebelum boleh bangun Smart City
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
            if usedStore < (worldCap * 0.90) or usedFac < (usedStore * 0.95) then
                return false
            end
        end
    end

    return checkedAny
end

function LogicHelper.getBestUnlockedProduct(worth, snap)
    local prods = GameConfig.Products or FallbackConfig.Products
    for _, pId in ipairs(LogicHelper.BestProductPriority) do
        local def = prods[pId]
        if def and (tonumber(def.unlock) or 0) <= worth and LogicHelper.isProductViableForTier(pId, worth) then
            if not snap or not snap.storeCapTotal then
                return pId
            end
            local worldCap = LogicHelper.getWorldProductPoolCap(pId)
            local usedStore = snap.storeCapTotal[pId] or 0
            if usedStore < (worldCap * 0.92) then
                return pId
            end
        end
    end
    -- Jika seluruh retail inti sudah penuh: pabrik pharma di AS tetap tertinggi marginnya (kontrak + spot)
    if prods.pharma and (tonumber(prods.pharma.unlock) or 0) <= worth then
        return "pharma"
    end
    if prods.energy and (tonumber(prods.energy.unlock) or 0) <= worth then
        return "energy"
    end
    for _, pId in ipairs(LogicHelper.BestProductPriority) do
        local def = prods[pId]
        if def and (tonumber(def.unlock) or 0) <= worth then
            return pId
        end
    end
    return "food"
end

function LogicHelper.getDebtAmount(state)
    if type(state) ~= "table" then return 0 end
    local debt = tonumber(state.debt) or 0
    if debt <= 0 and type(state.loan) == "table" then
        debt = tonumber(state.loan.balance) or tonumber(state.loan.amount) or tonumber(state.loan.debt) or 0
    end
    return math.max(0, debt)
end

function LogicHelper.getLoanMetrics(state)
    if type(state) ~= "table" then
        return 0, 0, 0, GameConfig.LOAN_RATE or 0.002, true
    end
    local debt = LogicHelper.getDebtAmount(state)
    local loanTbl = type(state.loan) == "table" and state.loan or nil

    local finLvl = 0
    if type(state.research) == "table" and type(state.research.finance) == "table" then
        finLvl = tonumber(state.research.finance.level) or 0
    end
    local baseRate = GameConfig.LOAN_RATE or 0.002
    local effRate = (loanTbl and tonumber(loanTbl.rate)) or (baseRate * math.max(0.2, 1 - (finLvl * 0.06)))

    local serverLimit = loanTbl and (
        tonumber(loanTbl.limit)
        or tonumber(loanTbl.max)
        or tonumber(loanTbl.maxLoan)
        or tonumber(loanTbl.creditLine)
        or tonumber(loanTbl.cap)
    ) or nil
    local serverAvail = loanTbl and (
        tonumber(loanTbl.available)
        or tonumber(loanTbl.canBorrow)
        or tonumber(loanTbl.remaining)
        or tonumber(loanTbl.headroom)
    ) or nil

    local isEstimated = false
    local creditLimit = 0
    local available = 0

    if serverLimit and serverLimit > 0 then
        creditLimit = serverLimit
        available = serverAvail and math.max(0, serverAvail) or math.max(0, creditLimit - debt)
    elseif serverAvail and serverAvail >= 0 then
        available = serverAvail
        creditLimit = debt + available
    else
        isEstimated = true
        local baseRatio = GameConfig.LOAN_MAX_RATIO or 0.5
        local creditBoost = finLvl * (GameConfig.FINANCE_CREDIT or 0.03)
        local worthBase = math.max(0, tonumber(state.netWorth) or 0)
        creditLimit = math.floor(worthBase * (baseRatio + creditBoost))
        available = math.max(0, creditLimit - debt)
    end

    return debt, creditLimit, available, effRate, isEstimated
end

function LogicHelper.getPnlPenalty(state)
    if type(state) ~= "table" or type(state.pnl) ~= "table" then return 0 end
    local pnl = state.pnl
    local p = math.abs(tonumber(pnl.penalty) or 0)
        + math.abs(tonumber(pnl.penalties) or 0)
        + math.abs(tonumber(pnl.contractPenalty) or 0)
        + math.abs(tonumber(pnl.fines) or 0)
        + math.abs(tonumber(pnl.shortfall) or 0)
    return p
end

function LogicHelper.isUnitBuilding(u)
    if type(u) ~= "table" then return true end
    local buildLeft = tonumber(u.buildLeft) or tonumber(u.build) or tonumber(u.building) or 0
    return buildLeft > 0
end

function LogicHelper.getUnitCapacityValue(u, includeBuilding)
    if type(u) ~= "table" then return 0 end
    if not includeBuilding and LogicHelper.isUnitBuilding(u) then return 0 end

    local kindDef = getUnitKindDef(u.kind)
    local tierDef = kindDef and kindDef.tiers and kindDef.tiers[tonumber(u.tier) or 1]
    local baseCap = (tierDef and tonumber(tierDef.capacity)) or 0
    local lvl = math.max(1, tonumber(u.level) or 1)
    local lvlMult = 1 + ((lvl - 1) * (GameConfig.LEVEL_OUTPUT or 0.25))
    local estCap = baseCap * lvlMult

    local liveCap = tonumber(u.capacity) or tonumber(u.maxOutput)
    if liveCap and liveCap >= (estCap * 0.5) and liveCap <= (estCap * 3.0) then
        return liveCap
    end
    return estCap
end

function LogicHelper.getContractMetrics(c, prodDef, facCapForProd)
    if type(c) ~= "table" then
        return 0, 0, 0, false, true
    end
    local ref = math.max(0.01, (prodDef and tonumber(prodDef.ref)) or 1)
    local ticks = tonumber(c.ticksLeft) or tonumber(c.remaining) or tonumber(c.ticks) or tonumber(c.duration) or 30
    local missedVal = tonumber(c.missed) or tonumber(c.shortfall) or tonumber(c.underdelivered) or 0
    local penVal = tonumber(c.penalty) or tonumber(c.penalties) or tonumber(c.fine) or 0
    local hasShortfall = (missedVal > 0) or (penVal > 0) or (c.failed == true) or (c.defaulted == true)

    local deliv = tonumber(c.lastDelivered) or tonumber(c.deliveredThisTick)
    local reqTickRaw = tonumber(c.perTick) or tonumber(c.qty) or tonumber(c.amount) or tonumber(c.volume)
    if deliv and reqTickRaw and reqTickRaw > 0 and deliv < (reqTickRaw * 0.98) then
        hasShortfall = true
    end

    local rawPrice = tonumber(c.priceMult) or tonumber(c.mult) or tonumber(c.price) or tonumber(c.unitPrice) or tonumber(c.rate)
    local priceMult = 0.70
    if rawPrice and rawPrice > 0 then
        if c.priceMult ~= nil or c.mult ~= nil or (rawPrice <= 2.6 and ref > 4) then
            priceMult = rawPrice
        else
            priceMult = rawPrice / ref
        end
    end

    local isAmbiguous = false
    local reqVal = tonumber(c.perTickValue) or tonumber(c.valuePerTick) or tonumber(c.dollarPerTick)

    if not reqVal then
        local totalPay = tonumber(c.total) or tonumber(c.totalValue) or tonumber(c.payout) or tonumber(c.reward)
        if totalPay and totalPay > 0 and ticks > 0 then
            reqVal = (totalPay / ticks) / math.max(0.2, priceMult)
        end
    end

    if not reqVal then
        local rawQty = tonumber(c.perTick) or tonumber(c.qty) or tonumber(c.amount)
            or tonumber(c.demand) or tonumber(c.volume) or tonumber(c.units)
        if rawQty and rawQty > 0 then
            local explicitlyUnits = (c.units ~= nil) or (c.unitPrice ~= nil) or (c.unitQty ~= nil)
            if explicitlyUnits then
                reqVal = rawQty * ref
            elseif facCapForProd and facCapForProd > 0 then
                local asUnitsVal = rawQty * ref
                if asUnitsVal <= (facCapForProd * 1.05) then
                    reqVal = asUnitsVal
                elseif ref >= 100 and rawQty >= 100 and rawQty <= (facCapForProd * 0.90) then
                    reqVal = rawQty
                else
                    reqVal = asUnitsVal
                    isAmbiguous = true
                end
            else
                reqVal = rawQty * ref
                isAmbiguous = true
            end

            if facCapForProd and facCapForProd > 0 and ticks >= 5
                and reqVal > (facCapForProd * 3.0)
                and (reqVal / ticks) <= (facCapForProd * 0.95)
                and c.perTick == nil then
                reqVal = reqVal / ticks
                isAmbiguous = true
            end
        elseif tonumber(c.size) and tonumber(c.size) > 0 then
            local sz = tonumber(c.size)
            if sz <= 1.5 and facCapForProd and facCapForProd > 0 then
                reqVal = sz * facCapForProd
            else
                reqVal = sz
            end
        else
            isAmbiguous = true
        end
    end

    return reqVal or 0, priceMult, ticks, hasShortfall, isAmbiguous
end

function LogicHelper.buildCompanySnapshot(state)
    local prodsCfg = GameConfig.Products or FallbackConfig.Products
    local regsCfg = GameConfig.Regions or FallbackConfig.Regions

    local leanLvl = 0
    if type(state.research) == "table" and type(state.research.lean) == "table" then
        leanLvl = tonumber(state.research.lean.level) or 0
    end
    local leanMult = math.max(0.5, 1 - (leanLvl * 0.03))

    local matEventByProd = {}
    if type(state.events) == "table" then
        for _, ev in pairs(state.events) do
            if type(ev) == "table" and ev.kind == "material" and type(ev.mult) == "number" then
                local pKey = ev.product or "_all"
                matEventByProd[pKey] = (matEventByProd[pKey] or 1) * ev.mult
            end
        end
    end

    local maxLvlCfg = GameConfig.MAX_LEVEL or 5
    local upgMult = GameConfig.UPGRADE_COST or 0.5
    local worth = LogicHelper.getUnlockWorth(state)
    local highFacTier, highFacDef = LogicHelper.getHighestUnlockedTier("factory", worth)
    local highUnitCost = (highFacDef and tonumber(highFacDef.cost)) or 320000000

    local facCapActive, facCapTotal = {}, {}
    local storeCapActive, storeCapTotal = {}, {}
    local storeCapByProdReg, storeCountByReg, storeCapByReg, mediaCountByReg = {}, {}, {}, {}
    local facMatSum, facMatWeight = {}, {}
    local totalUnits, buildingCount, totalStores, totalProps, maxOwnedTier = 0, 0, 0, 0, 0
    local minOwnedTier, upgradableCount, estMaxOutCost = 6, 0, 0
    local tierCounts = {}

    if type(state.units) == "table" then
        for _, u in pairs(state.units) do
            if type(u) == "table" then
                totalUnits = totalUnits + 1
                local uTier = tonumber(u.tier) or 1
                local uLvl = tonumber(u.level) or 1
                local isBld = LogicHelper.isUnitBuilding(u)
                if isBld then buildingCount = buildingCount + 1 end
                if uTier > maxOwnedTier then maxOwnedTier = uTier end
                if uTier < minOwnedTier then minOwnedTier = uTier end
                if uLvl < maxLvlCfg then upgradableCount = upgradableCount + 1 end
                tierCounts[uTier] = (tierCounts[uTier] or 0) + 1

                local kDef = getUnitKindDef(u.kind)
                local tDef = kDef and kDef.tiers and kDef.tiers[uTier]
                local uBaseCost = (tDef and tonumber(tDef.cost)) or 11000
                if uTier < highFacTier and Settings.AutoReplaceOld then
                    estMaxOutCost = estMaxOutCost + (highUnitCost * 6)
                elseif uLvl < maxLvlCfg then
                    for lv = uLvl, maxLvlCfg - 1 do
                        estMaxOutCost = estMaxOutCost + (uBaseCost * upgMult * lv)
                    end
                end

                local capTotal = LogicHelper.getUnitCapacityValue(u, true)
                local capAct = isBld and 0 or capTotal
                local p = u.product
                local reg = tostring(u.region or "NA")

                if u.kind == "factory" and p then
                    facCapTotal[p] = (facCapTotal[p] or 0) + capTotal
                    if capAct > 0 then
                        facCapActive[p] = (facCapActive[p] or 0) + capAct
                        local prodDef = prodsCfg[p]
                        local regDef = regsCfg[reg]
                        local matBase = (prodDef and tonumber(prodDef.material)) or 0.35
                        local regMat = (regDef and tonumber(regDef.material)) or 1.0
                        local evMult = (matEventByProd[p] or 1) * (matEventByProd._all or 1)
                        local unitMatCost = matBase * regMat * leanMult * evMult
                        facMatSum[p] = (facMatSum[p] or 0) + (unitMatCost * capAct)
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
                        if capAct > 0 then
                            storeCapActive[p] = (storeCapActive[p] or 0) + capAct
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

    if totalUnits == 0 then
        minOwnedTier = 0
    end

    local maxUnits = tonumber(state.maxUnits) or (GameConfig.MAX_UNITS or 80)
    local emptySlots = math.max(0, maxUnits - totalUnits)
    estMaxOutCost = estMaxOutCost + (emptySlots * highUnitCost * 6)

    local contractReqByProd = {}
    local contractedProducts = {}
    local activeListByProd = {}
    local activeContractCount = 0

    if type(state.contracts) == "table" and type(state.contracts.active) == "table" then
        for k, c in pairs(state.contracts.active) do
            if type(c) == "table" then
                activeContractCount = activeContractCount + 1
                local p = c.product or c.prod or c.item or "_any"
                local facCap = facCapActive[p] or 0
                local reqVal, priceMult, ticks, hasShortfall, isAmbig = LogicHelper.getContractMetrics(c, prodsCfg[p], facCap)
                contractedProducts[p] = true
                contractReqByProd[p] = (contractReqByProd[p] or 0) + reqVal
                activeListByProd[p] = activeListByProd[p] or {}
                table.insert(activeListByProd[p], {
                    id = c.id or k,
                    product = p,
                    reqVal = reqVal,
                    priceMult = priceMult,
                    ticks = ticks,
                    hasShortfall = hasShortfall,
                    isAmbiguous = isAmbig,
                })
            end
        end
    end

    local isFullyMaxed = (totalUnits >= maxUnits) and (minOwnedTier >= 6) and (upgradableCount == 0) and (buildingCount == 0)

    if state.isSub ~= true then
        Runtime.MainIsMaxed = isFullyMaxed
    end

    return {
        facCapActive = facCapActive,
        facCapTotal = facCapTotal,
        storeCapActive = storeCapActive,
        storeCapTotal = storeCapTotal,
        storeCapByProdReg = storeCapByProdReg,
        storeCountByReg = storeCountByReg,
        storeCapByReg = storeCapByReg,
        mediaCountByReg = mediaCountByReg,
        facMatSum = facMatSum,
        facMatWeight = facMatWeight,
        leanMult = leanMult,
        contractReqByProd = contractReqByProd,
        contractedProducts = contractedProducts,
        activeListByProd = activeListByProd,
        activeContractCount = activeContractCount,
        totalUnits = totalUnits,
        maxUnits = maxUnits,
        buildingCount = buildingCount,
        totalStores = totalStores,
        totalProps = totalProps,
        maxOwnedTier = maxOwnedTier,
        minOwnedTier = minOwnedTier,
        upgradableCount = upgradableCount,
        estMaxOutCost = estMaxOutCost,
        isFullyMaxed = isFullyMaxed,
        tierCounts = tierCounts,
        pnlPenalty = LogicHelper.getPnlPenalty(state),
        debt = LogicHelper.getDebtAmount(state),
    }
end

function LogicHelper.pickBestStoreRegion(snap, product)
    local prodsCfg = GameConfig.Products or FallbackConfig.Products
    local regsCfg = GameConfig.Regions or FallbackConfig.Regions
    local basePool = tonumber(GameConfig.REGION_POOL) or 250000
    local prodDef = product and prodsCfg[product] or nil
    local marketMult = (prodDef and tonumber(prodDef.market)) or 1
    local usedByReg = (product and snap.storeCapByProdReg and snap.storeCapByProdReg[product]) or {}

    for _, reg in ipairs(LogicHelper.StoreRegionPriority) do
        local rDef = regsCfg[reg]
        local rDem = (rDef and tonumber(rDef.demand)) or 1.0
        local pool = basePool * marketMult * rDem
        local used = usedByReg[reg] or 0
        if used < (pool * 0.95) then
            return reg
        end
    end

    local bestReg = "NA"
    local bestScore = math.huge
    for _, reg in ipairs(LogicHelper.StoreRegionPriority) do
        local rDef = regsCfg[reg]
        local rDem = (rDef and tonumber(rDef.demand)) or 1.0
        local pool = math.max(1, basePool * marketMult * rDem)
        local satRatio = (usedByReg[reg] or 0) / pool
        local effScore = satRatio / math.max(0.5, rDem)
        if effScore < bestScore then
            bestScore = effScore
            bestReg = reg
        end
    end
    return bestReg
end

function LogicHelper.pickBestMediaRegion(state, snap)
    local mktLvl = 0
    if type(state.research) == "table" and type(state.research.marketing) == "table" then
        mktLvl = tonumber(state.research.marketing.level) or 0
    end
    local brandCap = (GameConfig.BRAND_CAP or 0.3) + (mktLvl * (GameConfig.MARKETING_BRAND or 0.01))
    local brandTbl = type(state.brand) == "table" and state.brand or {}

    local bestReg = nil
    local bestStoreCap = 0
    for _, reg in ipairs(LogicHelper.StoreRegionPriority) do
        local stCnt = snap.storeCountByReg[reg] or 0
        local stCap = snap.storeCapByReg[reg] or 0
        if stCnt >= 2 and stCap > bestStoreCap then
            local curBrand = tonumber(brandTbl[reg]) or 0
            local medCnt = snap.mediaCountByReg[reg] or 0
            local maxMed = math.max(1, math.floor(stCnt / 2))
            if curBrand < (brandCap - 0.015) and medCnt < maxMed then
                bestStoreCap = stCap
                bestReg = reg
            end
        end
    end
    return bestReg
end

function LogicHelper.getProductMatCost(snap, p)
    if snap.facMatWeight[p] and snap.facMatWeight[p] > 0 then
        return snap.facMatSum[p] / snap.facMatWeight[p]
    end
    local prodsCfg = GameConfig.Products or FallbackConfig.Products
    local prodDef = prodsCfg[p]
    return ((prodDef and tonumber(prodDef.material)) or 0.35) * (snap.leanMult or 1)
end

function LogicHelper.recordSubTelemetry(state, snap)
    if type(state) ~= "table" or state.isSub ~= true then return end
    local cid = getCid(state)
    snap = snap or LogicHelper.buildCompanySnapshot(state)
    local saving = Runtime.SavingForTier[cid]

    local npcStockVal = 0
    if type(state.holdings) == "table" then
        for _, h in ipairs(state.holdings) do
            if type(h) == "table" and h.kind == "npc" then
                npcStockVal = npcStockVal + (tonumber(h.value) or 0)
            end
        end
    end

    Runtime.SubTelemetry[cid] = {
        id = cid,
        name = tostring(state.name or cid),
        cash = tonumber(state.cash) or 0,
        netWorth = tonumber(state.netWorth) or 0,
        profit = (type(state.pnl) == "table" and tonumber(state.pnl.net)) or 0,
        penalty = snap.pnlPenalty or 0,
        debt = snap.debt or 0,
        npcStockVal = npcStockVal,
        totalUnits = snap.totalUnits or 0,
        maxUnits = tonumber(state.maxUnits) or (GameConfig.MAX_UNITS or 80),
        maxOwnedTier = snap.maxOwnedTier or 0,
        minOwnedTier = snap.minOwnedTier or 0,
        upgradableCount = snap.upgradableCount or 0,
        estMaxOutCost = snap.estMaxOutCost or 0,
        isFullyMaxed = snap.isFullyMaxed == true,
        activeContracts = snap.activeContractCount or 0,
        savingTier = saving and saving.tier or nil,
        savingCost = saving and saving.cost or nil,
        updatedAt = os.clock(),
    }
end

-- ==========================================
-- EXACT BOARDROOM & 3-4 DIRECTOR ENGINE (VH, MC, AO + SL SHAREHOLDER REP)
-- ==========================================
do
    local function getDirectorMeta(dirId)
        if type(BoardroomConfig.director) == "function" then
            local ok, def = pcall(BoardroomConfig.director, dirId)
            if ok and type(def) == "table" then return def end
        end
        local src = BoardroomConfig.DIRECTORS or FallbackBoardroom.DIRECTORS
        for _, d in ipairs(src) do
            if d.id == dirId then return d end
        end
        return { id = tostring(dirId), name = tostring(dirId), role = "Director", initials = string.upper(tostring(dirId)):sub(1, 2) }
    end

    function LogicHelper.parseMoneyFromText(raw)
        if type(raw) ~= "string" or raw == "" then return nil end
        local cleaned = (raw:gsub(",", ""))
        local numStr, suffix = cleaned:match("%$%s*(%d+%.?%d*)%s*([KkMmBbTtQq]?[AaIi]?)")
        if not numStr then return nil end
        local val = tonumber(numStr)
        if not val then return nil end
        local suf = string.lower(suffix or "")
        if suf == "k" then val = val * 1e3
        elseif suf == "m" then val = val * 1e6
        elseif suf == "b" then val = val * 1e9
        elseif suf == "t" then val = val * 1e12
        elseif suf == "qa" then val = val * 1e15
        elseif suf == "qi" then val = val * 1e18
        end
        return val
    end

    function LogicHelper.parseSpendCostFromBody(bodyText)
        if type(bodyText) ~= "string" or bodyText == "" then return nil end
        local low = string.lower((bodyText:gsub(",", "")))
        local patterns = {
            "pay%s+%$%s*(%d+%.?%d*)%s*([kmbtq]?[ai]?)",
            "costs?%s+%$%s*(%d+%.?%d*)%s*([kmbtq]?[ai]?)",
            "spend%s+%$%s*(%d+%.?%d*)%s*([kmbtq]?[ai]?)",
            "fund%s+%$%s*(%d+%.?%d*)%s*([kmbtq]?[ai]?)",
            "invest%s+%$%s*(%d+%.?%d*)%s*([kmbtq]?[ai]?)",
            "for%s+%$%s*(%d+%.?%d*)%s*([kmbtq]?[ai]?)",
            "budget%s+of%s+%$%s*(%d+%.?%d*)%s*([kmbtq]?[ai]?)",
            "%-%s*%$%s*(%d+%.?%d*)%s*([kmbtq]?[ai]?)",
        }
        for _, pat in ipairs(patterns) do
            local numStr, suffix = low:match(pat)
            if numStr then
                local val = tonumber(numStr)
                if val then
                    local suf = suffix or ""
                    if suf == "k" then val = val * 1e3
                    elseif suf == "m" then val = val * 1e6
                    elseif suf == "b" then val = val * 1e9
                    elseif suf == "t" then val = val * 1e12
                    elseif suf == "qa" then val = val * 1e15
                    elseif suf == "qi" then val = val * 1e18
                    end
                    return val
                end
            end
        end
        return nil
    end

    function LogicHelper.isNoDebtRequestText(low)
        if type(low) ~= "string" or low == "" then return false end
        return (low:find("debt") ~= nil or low:find("loan") ~= nil)
            and (low:find("no ") ~= nil or low:find("zero") ~= nil or low:find("free") ~= nil
                or low:find("pay") ~= nil or low:find("clear") ~= nil or low:find("repay") ~= nil
                or low:find("without") ~= nil)
    end

    function LogicHelper.extractDirectors(state)
        local empty = {
            formed = false,
            perk = false,
            perkAt = BoardroomConfig.PERK_AT or 70,
            nextIn = 0,
            seatedCount = 0,
            list = {},
            byId = {},
            lowest = nil,
            lowestMood = 100,
            avgMood = 100,
            openReqs = 0,
            summary = "--",
        }
        if type(state) ~= "table" or type(state.board) ~= "table" then
            return empty
        end

        local board = state.board
        local formed = (board.formed == true)
        local chairmanOwned = type(state.chairman) == "table" and state.chairman.owned == true
        local perkAt = tonumber(board.perkAt) or (chairmanOwned and (BoardroomConfig.PERK_AT_CHAIRMAN or 50) or (BoardroomConfig.PERK_AT or 70))
        local perkOn = (board.perk == true)
        local nextIn = math.max(0, math.floor(tonumber(board.nextIn) or 0))
        local rawDirs = type(board.directors) == "table" and board.directors or {}

        local list, byId, parts = {}, {}, {}
        local lowest, lowestMood, sumMood, openReqs = nil, math.huge, 0, 0

        for _, v in ipairs(rawDirs) do
            if type(v) == "table" and v.id and v.seated == true then
                local meta = getDirectorMeta(v.id)
                local mood = math.clamp(math.floor(tonumber(v.mood) or 0), 0, 100)
                local req = type(v.req) == "table" and v.req or nil
                local reqOpen = (req ~= nil and req.st == "o")
                if reqOpen then
                    openReqs = openReqs + 1
                end

                local item = {
                    id = tostring(v.id),
                    name = tostring(meta.name or v.id),
                    role = tostring(meta.role or "Director"),
                    initials = tostring(meta.initials or string.upper(tostring(v.id))),
                    mood = mood,
                    req = req,
                    reqOpen = reqOpen,
                }
                table.insert(list, item)
                byId[item.id] = item

                sumMood = sumMood + mood
                if mood < lowestMood then
                    lowestMood = mood
                    lowest = item
                end

                local reqMark = ""
                if req then
                    if req.st == "d" then reqMark = "✓"
                    elseif req.st == "m" then reqMark = "✗"
                    elseif req.st == "o" then reqMark = "…"
                    end
                end
                table.insert(parts, string.format("%s:%d%%%s", item.initials, mood, reqMark))
            end
        end

        if #list == 0 then
            empty.formed = formed
            empty.perkAt = perkAt
            empty.nextIn = nextIn
            return empty
        end

        local avgMood = sumMood / #list
        local perkStr = perkOn and " · Perk ON" or string.format(" · T-%d", nextIn)
        local summary = table.concat(parts, " | ") .. perkStr
        Runtime.DirectorSummary = summary

        return {
            formed = formed,
            perk = perkOn,
            perkAt = perkAt,
            nextIn = nextIn,
            seatedCount = #list,
            list = list,
            byId = byId,
            lowest = lowest,
            lowestMood = lowestMood,
            avgMood = avgMood,
            openReqs = openReqs,
            summary = summary,
        }
    end
end

-- ==========================================
-- AUTOMATION ENGINE (1:1 EXACT REMOTES - TURBO SUBS + $1.2T EMPIRE GATE + SELL EMPIRE)
-- ==========================================
local Auto = {}

function Auto.getAllRemoteNames()
    local names = {}
    for _, child in ipairs(RemotesFolder:GetChildren()) do
        table.insert(names, string.format("%s (%s)", child.Name, child.ClassName))
    end
    table.sort(names)
    return names
end

function Auto.claimDailyAndGoals(state)
    if type(state) ~= "table" then return end

    if type(state.daily) == "table" and state.daily.canClaim == true then
        if not onCooldown("ClaimDaily", 10) then
            local ok = safeInvoke("ClaimDaily")
            if ok == true then
                pushLog("Claimed Daily Bonus!")
            else
                setCooldown("ClaimDaily", 30)
            end
        end
    end

    if type(state.goals) == "table" then
        for k, goal in pairs(state.goals) do
            if type(goal) == "table" and goal.done == true and not goal.claimed then
                local goalId = goal.id or k
                local cdKey = "Goal_" .. tostring(goalId)
                if not onCooldown(cdKey, 15) then
                    local ok = safeInvoke("ClaimGoal", goalId)
                    if ok == true then
                        pushLog("Claimed Goal: " .. tostring(goalId))
                    end
                    task.wait(0.12)
                end
            end
        end
    end
end

function Auto.claimFreeRewards(state)
    if type(state) ~= "table" then return end
    local social = type(state.social) == "table" and state.social or nil

    if (not social or not social.group) and isCooldownReady("FreeReward_Group") then
        local ok = safeInvoke("CheckGroup")
        if ok == true then
            pushLog("Group bonus checked/claimed!")
            setCooldown("FreeReward_Group", 60)
        else
            setCooldown("FreeReward_Group", 300)
        end
        task.wait(0.12)
    end

    if (not social or not social.favorite) and isCooldownReady("FreeReward_Fav") then
        local ok = safeInvoke("ClaimFavorite")
        if ok == true then
            pushLog("Favorite reward claimed!")
            setCooldown("FreeReward_Fav", 60)
        else
            setCooldown("FreeReward_Fav", 300)
        end
        task.wait(0.12)
    end

    local club = type(state.club) == "table" and state.club or nil
    if (not club or not club.checked) and isCooldownReady("FreeReward_ClubCheck") then
        local ok = safeInvoke("CheckClub")
        setCooldown("FreeReward_ClubCheck", ok == true and 60 or 300)
        task.wait(0.12)
    end
    if club and (club.canWarp or (tonumber(club.warps) or 0) > 0) and isCooldownReady("FreeReward_ClubWarp") then
        local ok = safeInvoke("UseClubWarp")
        if ok == true then
            pushLog("Used Club Warp!")
            setCooldown("FreeReward_ClubWarp", 30)
        else
            setCooldown("FreeReward_ClubWarp", 120)
        end
    end
end

local function isTimerFieldReady(val, nowSec)
    val = tonumber(val)
    if not val or val <= 0 then return true end
    if val > 1e9 then
        return val <= nowSec
    end
    return false
end

function Auto.watchAds(state)
    if Runtime.AdCurrentlyOpen then return end
    local nowSec = tonumber(state.now) or os.time()

    if not onCooldown("WatchAd", 45) then
        local ok = safeInvoke("WatchAd")
        if ok == true then
            pushLog("WatchAd reward triggered!")
        end
    end

    local bAd = state.boardAd
    if type(bAd) == "table" then
        local exactReady = (bAd.offer == "ad") and ((tonumber(bAd.left) or 0) > 0) and (bAd.showing ~= true)
        local legacyReady = (bAd.offer == nil)
            and (bAd.ready ~= false)
            and (bAd.available ~= false)
            and isTimerFieldReady(bAd.cooldown, nowSec)
            and isTimerFieldReady(bAd.nextAt, nowSec)
        if (exactReady or legacyReady) and not onCooldown("WatchBoardAd", 45) then
            local ok = safeInvoke("WatchBoardAd")
            if ok == true then
                pushLog("WatchBoardAd reward triggered!")
            end
        end
    end
end

-- ==========================================
-- EXACT PageMarket AUTO IPO (Safe bool/table state.ipo + group.companies.public check)
-- ==========================================
function Auto.goPublic(state)
    if type(state) ~= "table" or state.isSub == true then return end
    if state.ipo then return end
    if type(state.group) == "table" and type(state.group.companies) == "table" then
        for _, comp in ipairs(state.group.companies) do
            if type(comp) == "table" and comp.isMain == true and comp.public == true then
                return
            end
        end
    end

    local minWorth = tonumber(GameConfig.IPO_MIN_WORTH) or 1000000
    local netWorth = tonumber(state.netWorth) or 0
    local valuation = tonumber(state.valuation) or 0
    if netWorth < minWorth or valuation <= 0 then return end
    if onCooldown("AutoIPO", 15) then return end

    local opts = (type(GameConfig.FLOAT_OPTIONS) == "table" and #GameConfig.FLOAT_OPTIONS > 0)
        and GameConfig.FLOAT_OPTIONS
        or FallbackConfig.FLOAT_OPTIONS
    local desired = tonumber(Settings.IPOFloatPct) or 0.50
    local bestFloat = opts[#opts] or 0.50
    local bestDiff = math.huge
    for _, opt in ipairs(opts) do
        local d = math.abs((tonumber(opt) or 0) - desired)
        if d < bestDiff then
            bestDiff = d
            bestFloat = tonumber(opt) or 0.50
        end
    end

    local prevTime = Runtime.LastStateTime
    local ok, r2, r3 = safeInvoke("GoPublic", bestFloat)
    if ok == true then
        local raised = (r2 == nil) and tonumber(r3) or tonumber(r2)
        pushLog(string.format("IPO GoPublic (%.0f%%)! Modal +%s", bestFloat * 100, formatMoney(raised or 0)))
        waitForStateUpdate(prevTime, 0.55, getCid(state))
    else
        setCooldown("AutoIPO", 45)
        if r2 then
            pushLog("AutoIPO wait: " .. tostring(r2))
        end
    end
end

-- ==========================================
-- SMART AD CLOSER (SCOPED, NO FALSE CLOSE)
-- ==========================================
do
    local function isGuiActuallyVisible(inst)
        local curr = inst
        while curr and curr ~= game do
            if curr:IsA("GuiObject") then
                if not curr.Visible then return false end
            elseif curr:IsA("LayerCollector") then
                if not curr.Enabled then return false end
                return true
            end
            curr = curr.Parent
        end
        return true
    end

    local function hasActiveAdCountdown(rawText)
        if type(rawText) ~= "string" or rawText == "" then return false end
        local s = string.lower((rawText:gsub("<[^>]+>", "")))
        local trimmed = (s:gsub("^%s+", ""):gsub("%s+$", ""))
        if trimmed == "" then return false end

        for m, sec in trimmed:gmatch("(%d+):(%d%d)") do
            if (tonumber(m) or 0) > 0 or (tonumber(sec) or 0) > 0 then
                return true
            end
        end

        local numOnlySec = trimmed:match("^(%d+)%s*s$")
        if numOnlySec and (tonumber(numOnlySec) or 0) > 0 then return true end
        for n in trimmed:gmatch("(%d+)%s*sec") do
            if (tonumber(n) or 0) > 0 then return true end
        end
        for n in trimmed:gmatch("[(%s](%d+)%s*s[%)%s%.%!]") do
            if (tonumber(n) or 0) > 0 then return true end
        end
        local endSec = trimmed:match("(%d+)%s*s[%)%.%!]*$")
        if endSec and (tonumber(endSec) or 0) > 0 and not trimmed:match("per%s+%d+s") then
            return true
        end

        local kwNum = trimmed:match("wait%s*:?%s*(%d+)")
            or trimmed:match("remaining%s*:?%s*(%d+)")
            or trimmed:match("closes?%s+in%s*:?%s*(%d+)")
            or trimmed:match("ends?%s+in%s*:?%s*(%d+)")
            or trimmed:match("reward%s+in%s*:?%s*(%d+)")
            or trimmed:match("skip%s+in%s*:?%s*(%d+)")
            or trimmed:match("(%d+)%s+left")
        if kwNum and (tonumber(kwNum) or 0) > 0 then return true end

        local bareNum = trimmed:match("^(%d%d?)$")
        if bareNum and (tonumber(bareNum) or 0) > 0 then return true end

        return false
    end

    local function getButtonDisplayText(btn)
        local parts = {}
        if btn:IsA("TextButton") and type(btn.Text) == "string" and btn.Text ~= "" then
            table.insert(parts, btn.Text)
        end
        for _, child in ipairs(btn:GetChildren()) do
            if child:IsA("TextLabel") and child.Visible and type(child.Text) == "string" and child.Text ~= "" then
                table.insert(parts, child.Text)
            end
        end
        return table.concat(parts, " ")
    end

    local function isActionDialogButton(btn)
        if not btn:IsA("GuiButton") or not isGuiActuallyVisible(btn) then return false end
        local txt = string.lower((getButtonDisplayText(btn):gsub("<[^>]+>", "")))
        if txt == "" then return false end
        return txt:find("watch") ~= nil
            or txt:find("play ad") ~= nil
            or txt:find("start ad") ~= nil
            or txt:find("confirm") ~= nil
            or txt:find("buy") ~= nil
            or txt:find("sell") ~= nil
            or txt:find("upgrade") ~= nil
            or txt:find("open") ~= nil
            or txt:find("robux") ~= nil
    end

    local function isCloseOrClaimButton(btn)
        if not btn:IsA("GuiButton") then return false end
        if not isGuiActuallyVisible(btn) then return false end
        if btn.Active == false then return false end
        if btn.AbsoluteSize.X < 8 or btn.AbsoluteSize.Y < 8 then return false end

        local rawText = getButtonDisplayText(btn)
        if hasActiveAdCountdown(rawText) then return false end

        local txt = string.lower((rawText:gsub("<[^>]+>", ""):gsub("^%s+", ""):gsub("%s+$", "")))
        local name = string.lower(btn.Name or "")

        if txt:find("watch") or txt:find("buy") or txt:find("sell") or txt:find("delete")
            or txt:find("reset") or txt:find("start over") or txt:find("wait") or txt:find("robux") then
            return false
        end

        if txt == "x" or txt == "✕" or txt == "✖" or txt == "×"
            or txt == "close" or txt == "done" or txt == "ok" or txt == "skip"
            or txt == "claim" or txt == "collect" or txt == "continue"
            or txt == "finish" or txt == "got it" or txt == "thanks" or txt == "dismiss" then
            if btn:IsA("TextButton") and btn.TextTransparency >= 0.7 then return false end
            return true
        end

        if txt:find("close") or txt:find("claim") or txt:find("collect")
            or txt:find("skip ad") or txt:find("continue") or txt:find("dismiss")
            or txt:find("got it") or txt:find("finish") then
            if btn:IsA("TextButton") and btn.TextTransparency >= 0.7 then return false end
            return true
        end

        if txt == "" then
            if name:find("close") or name:find("exit") or name:find("dismiss")
                or name:find("skip") or name:find("claim") or name:find("done") or name:find("cross") then
                if btn:IsA("ImageButton") and btn.ImageTransparency >= 0.7 then return false end
                return true
            end
        end

        return false
    end

    local function clickGuiButton(btn)
        local clicked = false

        if type(firesignal) == "function" then
            if pcall(firesignal, btn.Activated) then clicked = true end
            pcall(firesignal, btn.MouseButton1Click)
        end

        if not clicked and type(getconnections) == "function" then
            local okC, conns = pcall(getconnections, btn.Activated)
            if okC and type(conns) == "table" and #conns > 0 then
                for _, c in ipairs(conns) do
                    if pcall(function() c:Fire() end) then
                        clicked = true
                    elseif type(c.Function) == "function" and pcall(c.Function) then
                        clicked = true
                    end
                end
            end
            if not clicked then
                local okM, mConns = pcall(getconnections, btn.MouseButton1Click)
                if okM and type(mConns) == "table" and #mConns > 0 then
                    for _, c in ipairs(mConns) do
                        if pcall(function() c:Fire() end) then
                            clicked = true
                        elseif type(c.Function) == "function" and pcall(c.Function) then
                            clicked = true
                        end
                    end
                end
            end
        end

        if not clicked and S.VirtualInputManager then
            local sg = btn:FindFirstAncestorOfClass("ScreenGui")
            local insetX, insetY = 0, 0
            if sg and not sg.IgnoreGuiInset then
                local okI, topLeft = pcall(function() return S.GuiService:GetGuiInset() end)
                if okI and typeof(topLeft) == "Vector2" then
                    insetX, insetY = topLeft.X, topLeft.Y
                end
            end
            local cx = math.floor(btn.AbsolutePosition.X + btn.AbsoluteSize.X * 0.5 + insetX)
            local cy = math.floor(btn.AbsolutePosition.Y + btn.AbsoluteSize.Y * 0.5 + insetY)
            if cx > 0 and cy > 0 then
                pcall(function()
                    S.VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, true, game, 1)
                    task.wait(0.04)
                    S.VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, false, game, 1)
                    clicked = true
                end)
            end
        end

        return clicked
    end

    local function isAdGuiName(name)
        local n = string.lower(name or "")
        if n == "" or n == "corporatehub_ui" then return false end
        return n:find("adgui") ~= nil
            or n:find("videoad") ~= nil
            or n:find("rewardedad") ~= nil
            or n:find("rewardad") ~= nil
            or n:find("boardad") ~= nil
            or n:find("sponsor") ~= nil
            or n:find("advert") ~= nil
            or n:find("commercial") ~= nil
            or n:match("^ad[%s_%-]") ~= nil
            or n:match("[%s_%-]ad$") ~= nil
            or n == "ad"
            or n == "ads"
    end

    local function inspectAdContainer(container, trustAsAd)
        if not container or not container.Parent then return false, false end
        if container:IsA("GuiObject") and not container.Visible then return false, false end
        if container:IsA("LayerCollector") and not container.Enabled then return false, false end

        local isAd = trustAsAd == true or isAdGuiName(container.Name)
        local hasTimer = false
        local hasCompletionText = false
        local hasActionPrompt = false
        local closeButtons = {}

        for _, desc in ipairs(container:GetDescendants()) do
            if desc:IsA("TextLabel") and isGuiActuallyVisible(desc) and type(desc.Text) == "string" and desc.Text ~= "" then
                local low = string.lower((desc.Text:gsub("<[^>]+>", "")))
                if low:find("sell empire") or low:find("start over") or low:find("cancel contract") or low:find("sell subsidiary") then
                    return false, false
                end
                local isGameBlurb = low:find("ad revenue") ~= nil or low:find("advertising market") ~= nil
                if not isAd and not isGameBlurb then
                    if low:find("video ad") or low:find("rewarded ad") or low:find("rewarded video")
                        or low:find("ad reward") or low:find("watching ad") or low:find("ad boost")
                        or low:find("ad finished") or low:find("ad complete")
                        or low:find("thanks for watching") or low:find("sponsored")
                        or low:find("commercial") then
                        isAd = true
                    end
                end
                if low:find("complete") or low:find("finished") or low:find("reward granted")
                    or low:find("thanks for watching") or low:find("you can close")
                    or low:find("ready to claim") or low:find("reward unlocked") then
                    hasCompletionText = true
                end
                if hasActiveAdCountdown(desc.Text) then
                    hasTimer = true
                end
            elseif desc:IsA("GuiButton") then
                if isActionDialogButton(desc) then
                    hasActionPrompt = true
                elseif isCloseOrClaimButton(desc) then
                    table.insert(closeButtons, desc)
                elseif isGuiActuallyVisible(desc) and hasActiveAdCountdown(getButtonDisplayText(desc)) then
                    hasTimer = true
                end
            end
        end

        if not isAd then return false, false end
        if hasActionPrompt and not hasTimer then return false, false end

        local now = os.clock()
        local track = Runtime.AdTracker[container]
        if not track then
            track = { firstSeen = now, sawTimer = false, timerEndedAt = nil }
            Runtime.AdTracker[container] = track
        end

        if hasTimer then
            track.sawTimer = true
            track.timerEndedAt = nil
            return false, true
        end

        if #closeButtons == 0 then return false, true end

        local readyToClose = false
        if track.sawTimer then
            if not track.timerEndedAt then
                track.timerEndedAt = now
                return false, true
            end
            if (now - track.timerEndedAt) >= 0.6 then
                readyToClose = true
            else
                return false, true
            end
        elseif hasCompletionText and (now - track.firstSeen) >= 0.5 then
            readyToClose = true
        elseif trustAsAd and (now - track.firstSeen) >= 2.0 then
            readyToClose = true
        end

        if not readyToClose then return false, true end

        for _, btn in ipairs(closeButtons) do
            if btn and btn.Parent and isGuiActuallyVisible(btn) then
                if clickGuiButton(btn) then
                    Runtime.AdTracker[container] = nil
                    pushLog("Auto-closed finished ad!")
                    return true, false
                end
            end
        end
        return false, true
    end

    function Auto.closeFinishedAds()
        if onCooldown("AutoCloseAd", 0.8) then return end

        local anyAdActive = false
        local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        if playerGui then
            local corpUI = playerGui:FindFirstChild("CorpUI")
            local root = corpUI and corpUI:FindFirstChild("Root")
            if root then
                local modals = root:FindFirstChild("Modals")
                if modals then
                    for _, child in ipairs(modals:GetChildren()) do
                        local closed, active = inspectAdContainer(child, false)
                        if active then anyAdActive = true end
                        if closed then Runtime.AdCurrentlyOpen = false return end
                    end
                end
                local overlay = root:FindFirstChild("Overlay")
                if overlay then
                    for _, child in ipairs(overlay:GetChildren()) do
                        local closed, active = inspectAdContainer(child, false)
                        if active then anyAdActive = true end
                        if closed then Runtime.AdCurrentlyOpen = false return end
                    end
                end
            end

            for _, sg in ipairs(playerGui:GetChildren()) do
                if sg:IsA("ScreenGui") and sg.Enabled and sg.Name ~= "CorpUI" and sg.Name ~= "CorporateHub_UI" then
                    if isAdGuiName(sg.Name) then
                        local closed, active = inspectAdContainer(sg, true)
                        if active then anyAdActive = true end
                        if closed then Runtime.AdCurrentlyOpen = false return end
                    end
                end
            end
        end

        pcall(function()
            for _, child in ipairs(S.CoreGui:GetChildren()) do
                if child:IsA("ScreenGui") and child.Enabled and isAdGuiName(child.Name) then
                    local closed, active = inspectAdContainer(child, true)
                    if active then anyAdActive = true end
                    if closed then Runtime.AdCurrentlyOpen = false return end
                end
            end
        end)

        Runtime.AdCurrentlyOpen = anyAdActive
    end
end

-- ==========================================
-- OPEN UNIT (AUTO-SIGNATURE + BUSINESS ERROR GUARD)
-- ==========================================
do
    local function isOpenUnitBusinessErr(msg)
        if type(msg) ~= "string" then return false end
        local low = string.lower(msg)
        return low:find("cash") ~= nil
            or low:find("money") ~= nil
            or low:find("afford") ~= nil
            or low:find("enough") ~= nil
            or low:find("unlock") ~= nil
            or low:find("worth") ~= nil
            or low:find("limit") ~= nil
            or low:find("max") ~= nil
            or low:find("slot") ~= nil
            or low:find("listed") ~= nil
            or low:find("for sale") ~= nil
            or low:find("cooldown") ~= nil
    end

    function Auto.openUnit(kind, tier, region, product)
        local kindDef = getUnitKindDef(kind)
        local usesProd = kindDef and kindDef.usesProduct == true
        local prodArg = usesProd and product or nil

        local ok, msg = false, nil
        if Runtime.OpenUnitSig == 0 or Runtime.OpenUnitSig == 1 then
            ok, msg = safeInvoke("OpenUnit", kind, tier, region, prodArg)
            if ok == true then Runtime.OpenUnitSig = 1 return true, msg end
            if isOpenUnitBusinessErr(msg) then return false, msg end
        end
        if Runtime.OpenUnitSig == 0 or Runtime.OpenUnitSig == 2 then
            ok, msg = safeInvoke("OpenUnit", kind, tier, prodArg, region)
            if ok == true then Runtime.OpenUnitSig = 2 return true, msg end
            if isOpenUnitBusinessErr(msg) then return false, msg end
        end
        if Runtime.OpenUnitSig == 0 or Runtime.OpenUnitSig == 3 then
            ok, msg = safeInvoke("OpenUnit", { kind = kind, tier = tier, region = region, product = prodArg })
            if ok == true then Runtime.OpenUnitSig = 3 return true, msg end
        end

        return false, msg
    end
end

-- ==========================================
-- TURBO SMART AUTO BUILD (FIX #1 SMART CITY GATE + FIX #2 TIER-AWARE POOL + FIX #3 STALE-SAFE BURST + FIX #4 EMPIRE GUARD)
-- ==========================================
local function runSingleAutoBuildPass(state)
    if type(state) ~= "table" then return false end
    if LogicHelper.isCompanyListed(state) then return false end
    local cid = getCid(state)

    Runtime.SavingForTier[cid] = nil

    local spendable = getSpendableCash(state, false)
    local worth = LogicHelper.getUnlockWorth(state)
    local profitPerTick = (type(state.pnl) == "table" and tonumber(state.pnl.net)) or 0
    local maxUnits = tonumber(state.maxUnits) or (GameConfig.MAX_UNITS or 80)
    local units = type(state.units) == "table" and state.units or {}

    local snap = LogicHelper.buildCompanySnapshot(state)
    local bestProd = LogicHelper.getBestUnlockedProduct(worth, snap)
    local totalUnits = snap.totalUnits
    local buildingCount = snap.buildingCount
    local maxOwnedTier = snap.maxOwnedTier

    if spendable <= 0 then
        if state.isSub == true and not snap.isFullyMaxed then
            local nextGoalTier = math.min(6, math.max(1, maxOwnedTier + 1))
            local facDef = getUnitKindDef("factory")
            local tDef = facDef and facDef.tiers and facDef.tiers[nextGoalTier]
            if tDef and (tonumber(tDef.unlock) or 0) <= worth then
                Runtime.SavingForTier[cid] = { tier = nextGoalTier, cost = tonumber(tDef.cost) or 0 }
            end
        end
        LogicHelper.recordSubTelemetry(state, snap)
        return false
    end

    local bestSellCandidate = nil
    for k, u in pairs(units) do
        if type(u) == "table" and not LogicHelper.isUnitBuilding(u) then
            local uTier = tonumber(u.tier) or 1
            local uKind = u.kind
            local uProd = u.product
            local protectedFac = false
            if uKind == "factory" and uProd then
                local reqContract = snap.contractReqByProd[uProd] or 0
                if reqContract > 0 then
                    local uCap = LogicHelper.getUnitCapacityValue(u, false)
                    local remFacCap = (snap.facCapActive[uProd] or 0) - uCap
                    if remFacCap < (reqContract * 1.05) then
                        protectedFac = true
                    end
                end
            end
            if not protectedFac then
                local prodKeep = (uProd == bestProd or uProd == "pharma" or uProd == "energy") and 1 or 0
                local kindKeep = (uKind == "property") and 3 or ((uKind == "factory") and 2 or ((uKind == "media") and 1 or 0))
                if not bestSellCandidate
                    or uTier < bestSellCandidate.tier
                    or (uTier == bestSellCandidate.tier and prodKeep < bestSellCandidate.prodKeep)
                    or (uTier == bestSellCandidate.tier and prodKeep == bestSellCandidate.prodKeep and kindKeep < bestSellCandidate.kindKeep) then
                    bestSellCandidate = { id = u.id or k, tier = uTier, kind = uKind, prodKeep = prodKeep, kindKeep = kindKeep }
                end
            end
        end
    end

    local isSlotFull = (totalUnits >= maxUnits)
    local targetKind, targetTier, targetRegion, targetProd
    local isUrgentPairing = false
    local requiredCapForMatch = nil

    if Settings.AutoBuildMode == "Custom" then
        targetKind = Settings.SelKind
        targetTier = Settings.SelTier
        targetRegion = Settings.SelRegion
        targetProd = Settings.SelProd
    else
        -- 1. Penuhi pabrik jika store/kontrak kekurangan suplai
        local starvedProd, starvedDeficit = nil, 0
        for _, pId in ipairs(LogicHelper.BestProductPriority) do
            local fCap = snap.facCapTotal[pId] or 0
            local needCap = (snap.storeCapTotal[pId] or 0) + (snap.contractReqByProd[pId] or 0)
            local deficit = needCap - fCap
            if deficit > 500 and deficit > starvedDeficit then
                starvedProd = pId
                starvedDeficit = deficit
            end
        end

        -- 2. Buka Store HANYA jika produk layak untuk Tier ini, punya surplus pabrik, DAN pool dunia belum penuh
        local unpairedProd, unpairedSurplus = nil, 0
        if not starvedProd then
            for _, pId in ipairs(LogicHelper.BestProductPriority) do
                if LogicHelper.isProductViableForTier(pId, worth) then
                    local freeFac = (snap.facCapTotal[pId] or 0) - (snap.contractReqByProd[pId] or 0)
                    local sCap = snap.storeCapTotal[pId] or 0
                    local worldPoolCap = LogicHelper.getWorldProductPoolCap(pId)
                    local poolRoom = worldPoolCap - sCap
                    local gap = math.min(freeFac - sCap, poolRoom)
                    if gap > 500 and gap > unpairedSurplus then
                        unpairedProd = pId
                        unpairedSurplus = gap
                    end
                end
            end
        end

        if starvedProd then
            targetKind = "factory"
            targetRegion = "AS"
            targetProd = starvedProd
            isUrgentPairing = true
            requiredCapForMatch = starvedDeficit
        elseif unpairedProd then
            targetKind = "store"
            targetRegion = LogicHelper.pickBestStoreRegion(snap, unpairedProd)
            targetProd = unpairedProd
            isUrgentPairing = true
            requiredCapForMatch = unpairedSurplus
        else
            local mediaReg = (Settings.AutoBuildMode == "Smart") and LogicHelper.pickBestMediaRegion(state, snap) or nil
            if mediaReg then
                targetKind = "media"
                targetRegion = mediaReg
                targetProd = nil
            else
                -- Fix #1: Smart City (Property T6) HANYA boleh dibangun setelah retail inti (Pharma & Energy) >= 90% penuh!
                local coreRetailFull = LogicHelper.areCoreRetailPoolsFull(worth, snap)
                local propHighTier, propHighDef = LogicHelper.getHighestUnlockedTier("property", worth)
                local propCost = (propHighDef and tonumber(propHighDef.cost)) or 950000000
                local maxPropsAllowed = math.floor(maxUnits * 0.45)

                if Settings.AutoBuildMode == "Smart"
                    and coreRetailFull
                    and propHighTier >= 6
                    and spendable >= propCost
                    and (snap.totalProps or 0) < maxPropsAllowed then
                    targetKind = "property"
                    targetRegion = "NA"
                    targetProd = nil
                else
                    targetKind = "factory"
                    targetRegion = "AS"
                    targetProd = bestProd
                end
            end
        end

        if isSlotFull then
            if not Settings.AutoReplaceOld or not bestSellCandidate then
                LogicHelper.recordSubTelemetry(state, snap)
                return false
            end
            local checkHigh = LogicHelper.getHighestUnlockedTier(targetKind, worth)
            if bestSellCandidate.tier >= checkHigh then
                LogicHelper.recordSubTelemetry(state, snap)
                return false
            end
            if isUrgentPairing then
                local kDefCheck = getUnitKindDef(targetKind)
                local tiersCheck = (kDefCheck and kDefCheck.tiers) or {}
                local nextTDef = tiersCheck[bestSellCandidate.tier + 1]
                local nextTCap = nextTDef and tonumber(nextTDef.capacity) or 0
                if targetKind == "store" and nextTCap > ((requiredCapForMatch or 0) * 1.25) then
                    isUrgentPairing = false
                    local bpFree = (snap.facCapTotal[bestProd] or 0) - (snap.contractReqByProd[bestProd] or 0)
                    local bpUsed = snap.storeCapTotal[bestProd] or 0
                    local bpPool = LogicHelper.getWorldProductPoolCap(bestProd)
                    if (bpFree - bpUsed) > 500 and bpUsed < (bpPool * 0.92) and LogicHelper.isProductViableForTier(bestProd, worth) then
                        targetKind = "store"
                        targetRegion = LogicHelper.pickBestStoreRegion(snap, bestProd)
                        targetProd = bestProd
                    else
                        targetKind = "factory"
                        targetRegion = "AS"
                        targetProd = bestProd
                    end
                end
            end
        end

        local highestTier, highestDef = LogicHelper.getHighestUnlockedTier(targetKind, worth)
        local kindDefTmp = getUnitKindDef(targetKind)
        local tiers = (kindDefTmp and kindDefTmp.tiers) or {}
        local minTierAllowed = (isSlotFull and bestSellCandidate) and (bestSellCandidate.tier + 1) or 1

        if minTierAllowed > highestTier then
            LogicHelper.recordSubTelemetry(state, snap)
            return false
        end

        if isUrgentPairing and requiredCapForMatch then
            local bestMatchTier = nil
            for t = highestTier, minTierAllowed, -1 do
                local def = tiers[t]
                if def and (tonumber(def.unlock) or 0) <= worth and (tonumber(def.cost) or 0) <= spendable then
                    local tCap = tonumber(def.capacity) or 0
                    if targetKind == "store" then
                        if tCap <= (requiredCapForMatch * 1.25) then
                            bestMatchTier = t
                            break
                        end
                    else
                        if tCap <= (requiredCapForMatch * 2.5) or t == minTierAllowed then
                            bestMatchTier = t
                            break
                        end
                    end
                end
            end
            if not bestMatchTier then
                local fallbackDef = tiers[minTierAllowed]
                if fallbackDef and (tonumber(fallbackDef.unlock) or 0) <= worth and (tonumber(fallbackDef.cost) or 0) <= spendable then
                    bestMatchTier = minTierAllowed
                else
                    if isSlotFull and fallbackDef then
                        Runtime.SavingForTier[cid] = { tier = minTierAllowed, cost = tonumber(fallbackDef.cost) or 0 }
                    end
                    LogicHelper.recordSubTelemetry(state, snap)
                    return false
                end
            end
            targetTier = bestMatchTier
        else
            targetTier = highestTier
            if highestDef and (tonumber(highestDef.cost) or 0) > spendable then
                if maxOwnedTier >= highestTier then
                    Runtime.SavingForTier[cid] = { tier = highestTier, cost = tonumber(highestDef.cost) or 0 }
                    LogicHelper.recordSubTelemetry(state, snap)
                    return false
                end

                local goalTier = math.clamp(
                    math.max(minTierAllowed, (maxOwnedTier > 0) and (maxOwnedTier + 1) or highestTier),
                    minTierAllowed,
                    highestTier
                )
                local goalDef = tiers[goalTier]
                local goalCost = (goalDef and tonumber(goalDef.cost)) or (tonumber(highestDef.cost) or 0)
                local canGenerateCash = (profitPerTick > 0) or (buildingCount > 0)
                local ticksToGoal = (profitPerTick > 0) and ((goalCost - spendable) / profitPerTick) or math.huge

                -- Non-blocking saving: hanya tunggu kalau tinggal <= 8 tick atau kas sudah >= 65% harga Tier naik
                local shouldSaveForGoal = canGenerateCash and maxOwnedTier > 0 and (
                    isSlotFull
                    or totalUnits >= (maxUnits - 2)
                    or spendable >= (goalCost * 0.65)
                    or ticksToGoal <= 8
                )

                if shouldSaveForGoal then
                    Runtime.SavingForTier[cid] = { tier = goalTier, cost = goalCost }
                    LogicHelper.recordSubTelemetry(state, snap)
                    return false
                end

                local picked = nil
                for t = goalTier, minTierAllowed, -1 do
                    local def = tiers[t]
                    if def and (tonumber(def.unlock) or 0) <= worth and (tonumber(def.cost) or 0) <= spendable then
                        picked = t
                        break
                    end
                end
                if not picked then
                    LogicHelper.recordSubTelemetry(state, snap)
                    return false
                end
                targetTier = picked
            end
        end
    end

    local kindDef = getUnitKindDef(targetKind)
    local tierDef = kindDef and kindDef.tiers and kindDef.tiers[targetTier]
    if not tierDef then return false end
    local unitCost = tonumber(tierDef.cost) or 0
    if (tonumber(tierDef.unlock) or 0) > worth then return false end
    if unitCost > spendable then
        if isSlotFull and Settings.AutoReplaceOld and bestSellCandidate and bestSellCandidate.tier < targetTier then
            Runtime.SavingForTier[cid] = { tier = targetTier, cost = unitCost }
        end
        return false
    end

    if isSlotFull then
        if Settings.AutoReplaceOld and bestSellCandidate and bestSellCandidate.tier < targetTier then
            if not onCooldown("AutoReplaceSell_" .. cid, 0.4) then
                local prevTime = Runtime.LastStateTime
                local sold = safeInvoke("SellUnit", bestSellCandidate.id)
                if sold == true then
                    pushLog(string.format("[%s] Replaced T%d %s -> T%d", tostring(state.name or cid), bestSellCandidate.tier, tostring(bestSellCandidate.kind), targetTier))
                    waitForStateUpdate(prevTime, 0.55, cid)
                    return true
                end
            end
        end
        LogicHelper.recordSubTelemetry(state, snap)
        return false
    end

    local prevTime = Runtime.LastStateTime
    local ok, msg = Auto.openUnit(targetKind, targetTier, targetRegion, targetProd)
    if ok then
        trackSpend(state, unitCost, false)
        local detail = targetProd and (" " .. tostring(targetProd)) or ""
        local prefix = (state.isSub == true) and ("[" .. tostring(state.name or "Sub") .. "] ") or ""
        pushLog(string.format("%sAutoBuilt %s T%d (%s%s)", prefix, targetKind, targetTier, targetRegion, detail))
        local updated = waitForStateUpdate(prevTime, 0.55, cid)
        LogicHelper.recordSubTelemetry(updated or state)
        return true
    else
        setCooldown("AutoBuild_" .. cid, 6)
        if msg then
            pushLog("AutoBuild wait: " .. tostring(msg))
        end
        LogicHelper.recordSubTelemetry(state, snap)
        return false
    end
end

function Auto.autoBuild(state)
    if type(state) ~= "table" or LogicHelper.isCompanyListed(state) then return end
    -- Fix #4: Seragamkan dengan Upgrade/Research/Stock/FundSubs -> tahan belanja Main saat kumpul dana Megaproject (>= $1.2T)
    if state.isSub ~= true and Runtime.MainNeedsEmpireCash and Settings.AutoMegaproject then return end

    local cid = getCid(state)
    local cd = (Settings.ReservePct <= 0.001) and 0.8 or 2.0
    if onCooldown("AutoBuild_" .. cid, cd) then return end

    local maxBurst = (Settings.ReservePct <= 0.001) and 10 or 3
    local curState = state
    for _ = 1, maxBurst do
        if not Runtime.Alive or not Settings.AutoBuild then break end
        if type(curState) ~= "table" or getCid(curState) ~= cid then break end
        local beforeTime = Runtime.LastStateTime
        local built = runSingleAutoBuildPass(curState)
        if not built then break end
        -- Fix #3: Stop burst bila server belum mengirim state terbaru (anti double-build saat ping >300ms)
        if Runtime.LastStateTime <= beforeTime then break end
        local latest = Runtime.LatestState
        if type(latest) == "table" and getCid(latest) == cid then
            curState = latest
        else
            break
        end
    end
end

-- ==========================================
-- SYNCHRONIZED ANTI-PENALTY CONTRACTS (LEVERAGE-COMPATIBLE)
-- ==========================================
do
    local function invokeCancelContract(contractId)
        local ok, msg = false, nil
        if Runtime.CancelContractSig == 0 or Runtime.CancelContractSig == 1 then
            ok, msg = safeInvoke("CancelContract", contractId)
            if ok == true then Runtime.CancelContractSig = 1 return true, msg end
        end
        if Runtime.CancelContractSig == 0 or Runtime.CancelContractSig == 2 then
            ok, msg = safeInvoke("CancelContract", { id = contractId })
            if ok == true then Runtime.CancelContractSig = 2 return true, msg end
        end
        return false, msg
    end

    function Auto.hasFactory(state)
        if type(state.units) ~= "table" then return false end
        for _, u in pairs(state.units) do
            if type(u) == "table" and u.kind == "factory" and not LogicHelper.isUnitBuilding(u) then
                return true
            end
        end
        return false
    end

    function Auto.acceptContracts(state)
        local contracts = state.contracts
        if type(contracts) ~= "table" then return end
        local active = type(contracts.active) == "table" and contracts.active or {}
        local offers = type(contracts.offers) == "table" and contracts.offers or {}
        local activeCount = countEntries(active)
        local offerCount = countEntries(offers)
        local maxC = tonumber(state.maxContracts) or 3
        if activeCount == 0 and offerCount == 0 then return end

        local cid = getCid(state)
        local isSub = (state.isSub == true)
        local tag = isSub and ("[" .. tostring(state.name or "Sub") .. "] ") or ""
        if onCooldown("AcceptContract_" .. cid, 3.0) then return end

        local prodsCfg = GameConfig.Products or FallbackConfig.Products
        local snap = LogicHelper.buildCompanySnapshot(state)

        local cancelFeeRate = GameConfig.CONTRACT_CANCEL_FEE or 0.15
        local penaltyRate = GameConfig.CONTRACT_PENALTY or 0.50
        local cancelCdKey = "CancelBadContract_" .. cid

        if activeCount > 0 and isCooldownReady(cancelCdKey) then
            for p, list in pairs(snap.activeListByProd) do
                if p ~= "_any" then
                    local facCap = snap.facCapActive[p] or 0
                    local matCost = LogicHelper.getProductMatCost(snap, p)
                    local totalReq = snap.contractReqByProd[p] or 0
                    local anyShortfall = false
                    for _, item in ipairs(list) do
                        if item.hasShortfall then
                            anyShortfall = true
                            break
                        end
                    end

                    local tightWithPenalty = (snap.pnlPenalty > 0) and (totalReq > (facCap * 0.85) or facCap <= 0)
                    local overCommitted = (facCap <= 0) or anyShortfall or tightWithPenalty or (totalReq > (facCap * 0.98))

                    if overCommitted then
                        table.sort(list, function(a, b)
                            if a.hasShortfall ~= b.hasShortfall then return a.hasShortfall end
                            if a.priceMult ~= b.priceMult then return a.priceMult < b.priceMult end
                            return a.reqVal > b.reqVal
                        end)
                        local worst = list[1]
                        if worst and worst.ticks >= 1 then
                            local shortfallRatio = (facCap <= 0) and 1.0 or math.clamp((totalReq - facCap) / math.max(1, worst.reqVal), 0.25, 1.0)
                            local estPenTotal = penaltyRate * shortfallRatio * worst.reqVal * worst.ticks
                            local cancelFee = cancelFeeRate * worst.priceMult * worst.reqVal * worst.ticks
                            if worst.hasShortfall or (facCap <= 0) or (estPenTotal > cancelFee) or (worst.ticks >= 3) then
                                setCooldown(cancelCdKey, 6)
                                local ok = invokeCancelContract(worst.id)
                                if ok then
                                    pushLog(string.format("%sCanceled penalty contract %s (anti-penalty)", tag, tostring(p)))
                                    return
                                end
                            end
                        end
                    else
                        for _, item in ipairs(list) do
                            local lossPerTick = matCost - item.priceMult
                            local remainingLoss = lossPerTick * item.ticks
                            local cancelFee = item.priceMult * item.ticks * cancelFeeRate
                            if lossPerTick > 0.02 and remainingLoss > cancelFee and item.ticks >= 4 then
                                setCooldown(cancelCdKey, 6)
                                local ok = invokeCancelContract(item.id)
                                if ok then
                                    pushLog(string.format("%sCanceled losing contract %s (loss > fee)", tag, tostring(p)))
                                    return
                                end
                            end
                        end
                    end
                end
            end
        end

        if isSub and Settings.SubContractMode == "CancelOnly" then
            return
        end

        if not Auto.hasFactory(state) or activeCount >= maxC or offerCount == 0 then return end

        if isSub and Settings.SubContractMode == "SafeSurplus" then
            local netProfit = (type(state.pnl) == "table" and tonumber(state.pnl.net)) or 0
            local unsafeDebt = (snap.debt > 0) and (not Settings.AutoTakeLoan or netProfit <= 0)
            if snap.pnlPenalty > 0 or unsafeDebt or (tonumber(state.cash) or 0) <= 0 then
                return
            end
        end

        local surplusByProd = {}
        for p, facCap in pairs(snap.facCapActive) do
            local storeNeed = snap.storeCapTotal[p] or 0
            local contractNeed = snap.contractReqByProd[p] or 0
            if isSub and Settings.SubContractMode == "SafeSurplus" and Settings.AutoBuild and storeNeed <= 0 then
                surplusByProd[p] = 0
            else
                surplusByProd[p] = facCap - storeNeed - contractNeed
            end
        end

        local spotFloor = (GameConfig.SPOT_PRICE or 0.5) + 0.08
        local safetyFactor = (isSub and Settings.SubContractMode == "SafeSurplus") and 0.72 or 0.82
        local minMargin = isSub and 0.16 or 0.12
        local validOffers = {}

        for k, off in pairs(offers) do
            if type(off) == "table" then
                local p = off.product or off.prod or off.item
                local facCap = p and snap.facCapActive[p] or 0
                local surplus = p and surplusByProd[p] or 0

                if p and facCap > 0 and surplus > 0 then
                    local reqVal, priceMult, _, _, isAmbig = LogicHelper.getContractMetrics(off, prodsCfg[p], facCap)
                    if not isAmbig and reqVal > 0 then
                        local matCost = LogicHelper.getProductMatCost(snap, p)
                        local netMargin = priceMult - matCost
                        local fitsSurplus = reqVal <= (surplus * safetyFactor)
                        local isProfitable = priceMult >= spotFloor and netMargin >= minMargin

                        if fitsSurplus and isProfitable then
                            table.insert(validOffers, {
                                key = off.id or k,
                                product = p,
                                reqVal = reqVal,
                                priceMult = priceMult,
                                margin = netMargin,
                                score = netMargin * reqVal,
                            })
                        end
                    end
                end
            end
        end

        if #validOffers == 0 then return end
        table.sort(validOffers, function(a, b) return a.score > b.score end)

        local slotsLeft = maxC - activeCount
        local accepted = 0
        for _, offer in ipairs(validOffers) do
            if accepted >= slotsLeft then break end
            local curSurplus = surplusByProd[offer.product] or 0
            if offer.reqVal <= (curSurplus * safetyFactor) then
                local ok = safeInvoke("AcceptContract", offer.key)
                if ok == true then
                    surplusByProd[offer.product] = curSurplus - offer.reqVal
                    accepted = accepted + 1
                    pushLog(string.format("%sSync Contract: %s (%.0f%% pay | +%.0f%% margin)", tag, tostring(offer.product), offer.priceMult * 100, offer.margin * 100))
                else
                    setCooldown("AcceptContract_" .. cid, 10)
                    break
                end
                task.wait(0.12)
            end
        end
    end
end

-- ==========================================
-- SMART UPGRADE (NON-BLOCKING SAVING + FACTORY-FIRST + 30x PER VISIT)
-- ==========================================
function Auto.upgradeUnits(state)
    if type(state.units) ~= "table" or LogicHelper.isCompanyListed(state) then return end
    if state.isSub ~= true and Runtime.MainNeedsEmpireCash and Settings.AutoMegaproject then return end

    local cid = getCid(state)
    local spendable = getSpendableCash(state, false)
    if spendable <= 0 then return end
    if onCooldown("UpgradeUnits_" .. cid, 2.0) then return end

    local snap = LogicHelper.buildCompanySnapshot(state)
    local skipObsolete = Settings.AutoBuild and Settings.AutoReplaceOld and (snap.maxOwnedTier >= 2) and (snap.totalUnits >= (snap.maxUnits - 5))
    local maxLvl = GameConfig.MAX_LEVEL or 5
    local needUpgrade = {}

    for k, u in pairs(state.units) do
        if type(u) == "table" and not LogicHelper.isUnitBuilding(u) then
            local uTier = tonumber(u.tier) or 1
            local lvl = tonumber(u.level) or 1

            if lvl < maxLvl and (not skipObsolete or uTier >= snap.maxOwnedTier) then
                local estCost = tonumber(u.upgradeCost) or 0
                if estCost == 0 then
                    local kindDef = getUnitKindDef(u.kind)
                    local tierDef = kindDef and kindDef.tiers and kindDef.tiers[uTier]
                    if tierDef and tierDef.cost then
                        estCost = tierDef.cost * (GameConfig.UPGRADE_COST or 0.5) * lvl
                    end
                end
                if estCost > 0 and estCost <= spendable then
                    local priority = 0
                    if u.kind == "factory" then
                        priority = 1
                        if u.product then
                            local fCap = snap.facCapActive[u.product] or 0
                            local demandCap = (snap.storeCapTotal[u.product] or 0) + (snap.contractReqByProd[u.product] or 0)
                            if demandCap > fCap then
                                priority = 3
                            elseif snap.contractedProducts[u.product] then
                                priority = 2
                            end
                        end
                    end
                    table.insert(needUpgrade, { id = u.id or k, cost = estCost, lvl = lvl, tier = uTier, prio = priority })
                end
            end
        end
    end

    if #needUpgrade == 0 then return end

    local netProfit = (type(state.pnl) == "table" and tonumber(state.pnl.net)) or 0
    local noMainFloor = (state.isSub == true) or ((tonumber(Runtime.DirectorCashFloor.main) or 0) <= 0)
    if Settings.ReservePct <= 0.01 and netProfit >= 0 and noMainFloor and (not skipObsolete or snap.minOwnedTier >= snap.maxOwnedTier) then
        local ok = safeInvoke("UpgradeAll")
        if ok == true then
            local sumCost = 0
            for _, item in ipairs(needUpgrade) do sumCost = sumCost + item.cost end
            trackSpend(state, math.min(sumCost, spendable), false)
            local prefix = (state.isSub == true) and ("[" .. tostring(state.name or "Sub") .. "] ") or ""
            pushLog(prefix .. "Upgraded All affordable units!")
            return
        end
    end

    table.sort(needUpgrade, function(a, b)
        if a.prio ~= b.prio then return a.prio > b.prio end
        if a.tier ~= b.tier then return a.tier > b.tier end
        return a.cost < b.cost
    end)

    local upgraded = 0
    for i = 1, math.min(30, #needUpgrade) do
        local target = needUpgrade[i]
        if target.cost <= spendable then
            local ok = safeInvoke("UpgradeUnit", target.id)
            if ok == true then
                spendable = spendable - target.cost
                trackSpend(state, target.cost, false)
                upgraded = upgraded + 1
            else
                break
            end
            task.wait(0.03)
        end
    end
    if upgraded > 0 then
        local prefix = (state.isSub == true) and ("[" .. tostring(state.name or "Sub") .. "] ") or ""
        pushLog(prefix .. "Upgraded " .. tostring(upgraded) .. " unit(s)")
    end
end

function Auto.buyResearch(state)
    if type(state.research) ~= "table" then return end
    if state.isSub ~= true and Runtime.MainNeedsEmpireCash and Settings.AutoMegaproject then return end
    local spendable = getSpendableCash(state, true)
    if spendable <= 0 then return end
    if onCooldown("BuyResearch", 4) then return end

    local candidates = {}
    for k, info in pairs(state.research) do
        if type(info) == "table" and type(info.cost) == "number" and info.cost > 0 and not info.maxed then
            local lvl = tonumber(info.level) or 0
            if lvl < (GameConfig.RESEARCH_MAX or 10) and info.cost <= spendable then
                table.insert(candidates, { id = info.id or k, cost = info.cost })
            end
        end
    end

    if #candidates == 0 then return end
    table.sort(candidates, function(a, b) return a.cost < b.cost end)

    local pick = candidates[1]
    local ok = safeInvoke("BuyResearch", pick.id)
    if ok == true then
        trackSpend(state, pick.cost, true)
        pushLog("R&D Upgraded: " .. tostring(pick.id))
    else
        setCooldown("BuyResearch", 12)
    end
end

-- ==========================================
-- EXACT PageEmpire ENGINE ($1.2T GROUP WORTH GATE + 24/24 MEGAPROJECTS + SELL EMPIRE)
-- ==========================================
do
    local function getMegaprojectProgress(eg)
        local totalLv, maxLv = 0, 0
        local unmaxed = {}
        if type(eg) == "table" and type(eg.projects) == "table" then
            for _, proj in ipairs(eg.projects) do
                if type(proj) == "table" and type(proj.id) == "string" then
                    local lvl = math.clamp(math.floor(tonumber(proj.level) or 0), 0, 3)
                    totalLv = totalLv + lvl
                    maxLv = maxLv + 3
                    local cost = tonumber(proj.cost)
                    if cost ~= nil and cost > 0 and lvl < 3 then
                        table.insert(unmaxed, {
                            id = proj.id,
                            name = tostring(proj.name or proj.id),
                            level = lvl,
                            cost = cost,
                        })
                    end
                end
            end
        end
        return totalLv, maxLv, unmaxed
    end

    function Auto.buildMegaprojects(state)
        if type(state) ~= "table" or state.isSub == true then return end

        local grpWorth = math.max(tonumber(state.groupWorth) or 0, tonumber(state.netWorth) or 0)
        if grpWorth < EMPIRE_START_WORTH then
            Runtime.MainNeedsEmpireCash = false
            return
        end

        local eg = state.endgame
        if type(eg) ~= "table" or eg.unlocked ~= true or type(eg.projects) ~= "table" then
            Runtime.MainNeedsEmpireCash = false
            return
        end

        local _, _, unmaxed = getMegaprojectProgress(eg)
        if #unmaxed == 0 then
            Runtime.MainNeedsEmpireCash = false
            return
        end

        if type(eg.building) == "table" then
            Runtime.MainNeedsEmpireCash = false
            return
        end

        table.sort(unmaxed, function(a, b)
            if a.cost ~= b.cost then return a.cost < b.cost end
            return a.level < b.level
        end)

        local nextProj = unmaxed[1]
        local spendable = getSpendableCash(state, true)

        if nextProj.cost > spendable then
            local isEndgameFocus = (not Settings.AutoSellEmpire) or (Settings.AutoSellEmpireMode == "Max24")
            Runtime.MainNeedsEmpireCash = isEndgameFocus
                and ((Runtime.MainIsMaxed == true) or (spendable >= (nextProj.cost * 0.70)))
            return
        end

        Runtime.MainNeedsEmpireCash = false
        if onCooldown("Megaproject", 6) then return end

        local ok, errMsg, newLv, _, buildTicks = safeInvoke("BuildMegaproject", nextProj.id)
        if ok == true then
            trackSpend(state, nextProj.cost, true)
            local lvShow = tonumber(newLv) or (nextProj.level + 1)
            local durTxt = (tonumber(buildTicks) and tonumber(buildTicks) > 0)
                and (" · " .. formatDurationFromTicks(tonumber(buildTicks)))
                or ""
            pushLog(string.format("Megaproject %s Lv %d (%s%s)", nextProj.name, lvShow, formatMoney(nextProj.cost), durTxt))
        else
            setCooldown("Megaproject", 18)
            if errMsg then
                pushLog("Megaproject wait: " .. tostring(errMsg))
            end
        end
    end

    function Auto.checkAndSellEmpire(state)
        if not Settings.AutoSellEmpire then return false end
        if type(state) ~= "table" or state.isSub == true then return false end
        local eg = state.endgame
        if type(eg) ~= "table" or type(eg.legacy) ~= "table" then return false end

        local leg = eg.legacy
        if leg.maxed == true or leg.canSell ~= true then return false end

        local earn = math.floor(tonumber(leg.earn) or 0)
        if earn < 1 then return false end

        local mode = tostring(Settings.AutoSellEmpireMode or "Fast1")
        local ready = false
        if mode == "Fast1" then
            ready = (earn >= 1)
        elseif mode == "Fast2" then
            ready = (earn >= 2)
        elseif mode == "Fast3" then
            ready = (earn >= 3)
        elseif mode == "Max24" then
            local totalLv, maxLv = getMegaprojectProgress(eg)
            ready = (maxLv > 0 and totalLv >= maxLv and type(eg.building) ~= "table")
        else
            ready = (earn >= 1)
        end

        if not ready then return false end
        if onCooldown("AutoSellEmpire", 15) then return false end

        local prevTime = Runtime.LastStateTime
        local ok, errMsg, ptsEarned, ptsTotal = safeInvoke("SellEmpire")
        if ok == true then
            resetRunTrackersForPrestige()
            local ePts = math.floor(tonumber(ptsEarned) or earn)
            local tPts = math.floor(tonumber(ptsTotal) or ((tonumber(leg.points) or 0) + ePts))
            pushLog(string.format("⭐ AUTO SELL EMPIRE (+%d Legacy | Total %d)! Mulai siklus baru...", ePts, tPts))
            waitForStateUpdate(prevTime, 1.2)
            return true
        else
            setCooldown("AutoSellEmpire", 30)
            if errMsg then
                pushLog("SellEmpire wait: " .. tostring(errMsg))
            end
        end
        return false
    end
end

-- ==========================================
-- EXACT BOARDROOM ENGINE (3-4 DIRECTORS: VH, MC, AO + SL SHAREHOLDER REP)
-- ==========================================
do
    local function getMainCashActual(state)
        local raw = 0
        if type(state.group) == "table" and type(state.group.mainCash) == "number" then
            raw = state.group.mainCash
        elseif state.isSub ~= true then
            raw = tonumber(state.cash) or 0
        end
        return math.max(0, raw - (Runtime.LocalSpentMain or 0))
    end

    local function detectRegionInText(low, defaultRegion)
        if low:find("north america") or low:find("%f[%a]na%f[%A]") then return "NA" end
        if low:find("europe") or low:find("%f[%a]eu%f[%A]") then return "EU" end
        if low:find("asia") or low:find("pacific") or low:find("%f[%a]as%f[%A]") then return "AS" end
        if low:find("south america") or low:find("%f[%a]sa%f[%A]") then return "SA" end
        if low:find("middle east") or low:find("%f[%a]me%f[%A]") then return "ME" end
        return defaultRegion
    end

    local function detectProductInText(low, fallbackProd)
        local prods = GameConfig.Products or FallbackConfig.Products
        for pId, def in pairs(prods) do
            if low:find("%f[%a]" .. string.lower(pId) .. "%f[%A]") then
                return pId
            end
            if type(def) == "table" and type(def.name) == "string" then
                local pname = string.lower(def.name)
                if low:find(pname, 1, true) then
                    return pId
                end
            end
        end
        if low:find("clothing") or low:find("fashion") then return "apparel" end
        if low:find("car") or low:find("vehicle") or low:find("auto") then return "auto" end
        if low:find("medicine") or low:find("drug") or low:find("pharma") then return "pharma" end
        if low:find("solar") or low:find("power") or low:find("energy") then return "energy" end
        return fallbackProd
    end

    local function detectTierInText(low, kind)
        local tNum = low:match("tier%s*(%d)") or low:match("%f[%a]t(%d)%f[%A]")
        if tNum then
            local n = tonumber(tNum)
            if n and n >= 1 and n <= 6 then return n end
        end
        local kindDef = getUnitKindDef(kind)
        if kindDef and type(kindDef.tiers) == "table" then
            for idx = #kindDef.tiers, 1, -1 do
                local tDef = kindDef.tiers[idx]
                if tDef and type(tDef.name) == "string" and low:find(string.lower(tDef.name), 1, true) then
                    return idx
                end
            end
        end
        return nil
    end

    local function buySpecificOrCheapestResearch(state, spendable, keyword)
        if type(state.research) ~= "table" or spendable <= 0 then return false end
        local exactPick, cheapest = nil, nil
        for k, info in pairs(state.research) do
            if type(info) == "table" and type(info.cost) == "number" and info.cost > 0 and not info.maxed then
                local lvl = tonumber(info.level) or 0
                if lvl < (GameConfig.RESEARCH_MAX or 10) and info.cost <= spendable then
                    local id = info.id or k
                    local idLow = string.lower(tostring(id))
                    local nameLow = string.lower(tostring(info.name or ""))
                    if keyword and (idLow:find(keyword, 1, true) or nameLow:find(keyword, 1, true)) then
                        if not exactPick or info.cost < exactPick.cost then
                            exactPick = { id = id, cost = info.cost }
                        end
                    end
                    if not cheapest or info.cost < cheapest.cost then
                        cheapest = { id = id, cost = info.cost }
                    end
                end
            end
        end
        local pick = exactPick or cheapest
        if not pick then return false end
        local ok = safeInvoke("BuyResearch", pick.id)
        if ok == true then
            trackSpend(state, pick.cost, true)
            pushLog("Director Req -> R&D: " .. tostring(pick.id))
            return true
        end
        return false
    end

    local function upgradeUnitForRequest(state, spendable, preferredKind, preferredRegion, highestFirst)
        if type(state.units) ~= "table" or spendable <= 0 or LogicHelper.isCompanyListed(state) then return false end
        local maxLvl = GameConfig.MAX_LEVEL or 5
        local best = nil
        for k, u in pairs(state.units) do
            if type(u) == "table" and not LogicHelper.isUnitBuilding(u) then
                local lvl = tonumber(u.level) or 1
                local kindMatch = (not preferredKind) or (u.kind == preferredKind)
                local regMatch = (not preferredRegion) or (u.region == preferredRegion)
                if lvl < maxLvl and kindMatch and regMatch then
                    local uTier = tonumber(u.tier) or 1
                    local estCost = tonumber(u.upgradeCost) or 0
                    if estCost == 0 then
                        local kDef = getUnitKindDef(u.kind)
                        local tDef = kDef and kDef.tiers and kDef.tiers[uTier]
                        if tDef and tDef.cost then
                            estCost = tDef.cost * (GameConfig.UPGRADE_COST or 0.5) * lvl
                        end
                    end
                    if estCost > 0 and estCost <= spendable then
                        local isBetter = false
                        if not best then
                            isBetter = true
                        elseif highestFirst then
                            isBetter = (uTier > best.tier) or (uTier == best.tier and estCost < best.cost)
                        else
                            isBetter = estCost < best.cost
                        end
                        if isBetter then
                            best = { id = u.id or k, cost = estCost, kind = u.kind, tier = uTier }
                        end
                    end
                end
            end
        end
        if not best then return false end
        local ok = safeInvoke("UpgradeUnit", best.id)
        if ok == true then
            trackSpend(state, best.cost, false)
            pushLog("Director Req -> Upgraded " .. tostring(best.kind))
            return true
        end
        return false
    end

    local function pickHarmoniousProduct(snap, kind, fallbackProd, worth)
        if kind == "store" then
            for _, pId in ipairs(LogicHelper.BestProductPriority) do
                if LogicHelper.isProductViableForTier(pId, worth or 0) then
                    local freeFac = (snap.facCapTotal[pId] or 0) - (snap.contractReqByProd[pId] or 0)
                    local sCap = snap.storeCapTotal[pId] or 0
                    if (freeFac - sCap) > 500 and sCap < (LogicHelper.getWorldProductPoolCap(pId) * 0.92) then
                        return pId
                    end
                end
            end
        elseif kind == "factory" then
            for _, pId in ipairs(LogicHelper.BestProductPriority) do
                local need = (snap.storeCapTotal[pId] or 0) + (snap.contractReqByProd[pId] or 0)
                if (need - (snap.facCapTotal[pId] or 0)) > 500 then
                    return pId
                end
            end
        end
        return fallbackProd
    end

    local function buildUnitForRequest(state, spendable, kind, region, product, forcedTier, snap)
        if LogicHelper.isCompanyListed(state) then return false end
        local units = type(state.units) == "table" and state.units or {}
        local maxUnits = tonumber(state.maxUnits) or (GameConfig.MAX_UNITS or 80)
        if countEntries(units) >= maxUnits then return false end

        local cid = getCid(state)
        local mainIsSaving = Settings.AutoBuild and (Runtime.SavingForTier[cid] ~= nil)
        local worth = LogicHelper.getUnlockWorth(state)
        local highestTier = LogicHelper.getHighestUnlockedTier(kind, worth)
        local kDef = getUnitKindDef(kind)
        if not kDef or type(kDef.tiers) ~= "table" then return false end

        local chosenTier = nil
        if forcedTier then
            local tDef = kDef.tiers[forcedTier]
            if tDef and (tonumber(tDef.unlock) or 0) <= worth and (tonumber(tDef.cost) or 0) <= spendable then
                chosenTier = forcedTier
            end
        elseif mainIsSaving then
            local t1 = kDef.tiers[1]
            if t1 and (tonumber(t1.unlock) or 0) <= worth and (tonumber(t1.cost) or 0) <= spendable then
                chosenTier = 1
            end
        elseif kind == "store" and product and snap then
            local freeFac = (snap.facCapTotal[product] or 0) - (snap.contractReqByProd[product] or 0)
            local surplus = freeFac - (snap.storeCapTotal[product] or 0)
            local budgetCap = spendable * 0.25
            if surplus > 500 then
                for t = highestTier, 1, -1 do
                    local tDef = kDef.tiers[t]
                    if tDef and (tonumber(tDef.unlock) or 0) <= worth and (tonumber(tDef.cost) or 0) <= budgetCap then
                        if (tonumber(tDef.capacity) or 0) <= (surplus * 1.25) then
                            chosenTier = t
                            break
                        end
                    end
                end
            end
            if not chosenTier then
                local t1 = kDef.tiers[1]
                if t1 and (tonumber(t1.unlock) or 0) <= worth and (tonumber(t1.cost) or 0) <= spendable then
                    chosenTier = 1
                end
            end
        else
            local budgetCap = spendable * 0.25
            for t = highestTier, 1, -1 do
                local tDef = kDef.tiers[t]
                if tDef and (tonumber(tDef.unlock) or 0) <= worth and (tonumber(tDef.cost) or 0) <= budgetCap then
                    chosenTier = t
                    break
                end
            end
            if not chosenTier then
                local t1 = kDef.tiers[1]
                if t1 and (tonumber(t1.unlock) or 0) <= worth and (tonumber(t1.cost) or 0) <= spendable then
                    chosenTier = 1
                end
            end
        end

        if not chosenTier then return false end
        local cost = tonumber(kDef.tiers[chosenTier].cost) or 0
        local ok = Auto.openUnit(kind, chosenTier, region, product)
        if ok then
            trackSpend(state, cost, false)
            pushLog(string.format("Director Req -> Built %s T%d (%s)", tostring(kind), chosenTier, tostring(region)))
            return true
        end
        return false
    end

    function Auto.syncDirectorCashFloor(state)
        if not Settings.KeepDirectorMood then
            Runtime.DirectorCashFloor.main = 0
            Runtime.DirectorNoDebtHold = false
            return
        end
        if type(state) ~= "table" or state.isSub == true then return end

        local floor = 0
        local noDebtHold = false
        local dirInfo = LogicHelper.extractDirectors(state)
        if dirInfo.formed and #dirInfo.list > 0 then
            local rawCash = math.max(0, (tonumber(state.cash) or 0) - ((Runtime.LocalSpentCid == getCid(state)) and Runtime.LocalSpentCash or 0))
            for _, d in ipairs(dirInfo.list) do
                if d.reqOpen and type(d.req) == "table" then
                    local text = tostring(d.req.text or "")
                    local low = string.lower(text)
                    local isCashHold = (d.req.keep == true or low:find("keep") or low:find("hold") or low:find("reserve") or low:find("have"))
                        and (low:find("cash") or low:find("reserve") or low:find("balance") or low:find("hand"))
                    if isCashHold and dirInfo.nextIn <= 4 then
                        local reqAmt = LogicHelper.parseMoneyFromText(text)
                        if reqAmt and reqAmt > 0 and rawCash >= (reqAmt * 0.55) then
                            local safeCap = rawCash * 0.90
                            floor = math.max(floor, math.min(reqAmt * 1.02, safeCap))
                        end
                    end

                    if LogicHelper.isNoDebtRequestText(low) and (d.req.keep ~= true or dirInfo.nextIn <= 4) then
                        noDebtHold = true
                    end
                end
            end
        end
        Runtime.DirectorCashFloor.main = floor
        Runtime.DirectorNoDebtHold = noDebtHold
    end

    function Auto.handleRival(state, urgentForDirector)
        if type(state) ~= "table" or state.isSub == true then return false end
        local board = state.board
        if type(board) ~= "table" or type(board.rival) ~= "table" then return false end
        if not urgentForDirector and onCooldown("HandleRival", 12) then return false end

        local riv = board.rival
        local spendableMain = getSpendableCash(state, true)
        local buyCost = tonumber(riv.buyCost) or math.huge
        local adCost = tonumber(riv.adCost) or math.huge
        local strength = tonumber(riv.strength) or 0

        local buyRatio = urgentForDirector and 0.50 or 0.35
        local adRatio = urgentForDirector and 0.30 or 0.18

        if buyCost > 0 and buyCost <= (spendableMain * buyRatio) then
            local ok, _, resMsg = safeInvoke("RivalAction", "buy")
            if ok == true then
                trackSpend(state, buyCost, true)
                pushLog("Rival Buyout (+6% demand): " .. tostring(resMsg or riv.name or "OK"))
                return true
            end
        elseif strength > 35 and adCost > 0 and adCost <= (spendableMain * adRatio) then
            local ok, _, resMsg = safeInvoke("RivalAction", "ads")
            if ok == true then
                trackSpend(state, adCost, true)
                pushLog("Rival Ad Campaign (-50 str): " .. tostring(resMsg or riv.name or "OK"))
                return true
            end
        end
        return false
    end

    function Auto.maintainDirectorMoods(state)
        Auto.syncDirectorCashFloor(state)
        if not Settings.KeepDirectorMood or type(state) ~= "table" or state.isSub == true then return end

        local dirInfo = LogicHelper.extractDirectors(state)
        if not dirInfo.formed or #dirInfo.list == 0 then return end

        local openDirs = {}
        for _, d in ipairs(dirInfo.list) do
            if d.reqOpen and type(d.req) == "table" then
                local low = string.lower(tostring(d.req.text or ""))
                local isCashHold = (d.req.keep == true or low:find("keep") or low:find("hold") or low:find("reserve") or low:find("have"))
                    and (low:find("cash") or low:find("reserve") or low:find("balance") or low:find("hand"))
                if not isCashHold then
                    table.insert(openDirs, d)
                end
            end
        end

        if #openDirs == 0 then return end
        if onCooldown("DirectorReqFulfill", 6) then return end

        table.sort(openDirs, function(a, b)
            if a.mood ~= b.mood then return a.mood < b.mood end
            return a.id < b.id
        end)

        local spendable = getSpendableCash(state, false)
        local worth = LogicHelper.getUnlockWorth(state)
        local snap = LogicHelper.buildCompanySnapshot(state)
        local bestProd = LogicHelper.getBestUnlockedProduct(worth, snap)

        for _, d in ipairs(openDirs) do
            local req = d.req
            local prog = tonumber(req.prog) or 0
            if req.st == "o" and prog < 1 then
                local text = tostring(req.text or "")
                local low = string.lower(text)
                local acted = false

                if LogicHelper.isNoDebtRequestText(low) and LogicHelper.getDebtAmount(state) > 0 then
                    if req.keep ~= true or dirInfo.nextIn <= 4 then
                        Runtime.Cooldowns["RepayLoan_" .. getCid(state)] = 0
                        pcall(Auto.repayLoan, state)
                        acted = true
                    end

                elseif low:find("research") or low:find("r&d") or low:find("tech") then
                    local kw = nil
                    if low:find("market") then kw = "market"
                    elseif low:find("lean") then kw = "lean"
                    elseif low:find("innov") then kw = "innov"
                    elseif low:find("logist") then kw = "logist"
                    elseif low:find("autom") then kw = "autom"
                    elseif low:find("financ") then kw = "financ"
                    elseif low:find("const") then kw = "const"
                    end
                    acted = buySpecificOrCheapestResearch(state, getSpendableCash(state, true), kw)

                elseif (low:find("rival") or low:find("competitor")) and type(state.board.rival) == "table" then
                    acted = Auto.handleRival(state, true)

                elseif low:find("brand") or low:find("media") or low:find("awareness") or low:find("marketing") then
                    local defaultMedReg = LogicHelper.pickBestMediaRegion(state, snap) or "NA"
                    local reg = detectRegionInText(low, defaultMedReg)
                    local forcedTier = detectTierInText(low, "media")
                    if low:find("marketing") and buySpecificOrCheapestResearch(state, getSpendableCash(state, true), "market") then
                        acted = true
                    elseif low:find("upgrade") and upgradeUnitForRequest(state, spendable, "media", reg, false) then
                        acted = true
                    elseif buildUnitForRequest(state, spendable, "media", reg, nil, forcedTier, snap) then
                        acted = true
                    else
                        acted = upgradeUnitForRequest(state, spendable, "media", nil, false)
                            or buySpecificOrCheapestResearch(state, getSpendableCash(state, true), "market")
                    end

                elseif low:find("upgrade") then
                    local kind = nil
                    if low:find("factory") or low:find("plant") then kind = "factory"
                    elseif low:find("store") or low:find("shop") or low:find("retail") then kind = "store"
                    elseif low:find("media") then kind = "media"
                    elseif low:find("property") or low:find("real estate") then kind = "property"
                    end
                    local reg = detectRegionInText(low, nil)
                    acted = upgradeUnitForRequest(state, spendable, kind, reg, false)
                        or upgradeUnitForRequest(state, spendable, kind, nil, false)

                elseif low:find("open") or low:find("build") or low:find("expand") or low:find("factory")
                    or low:find("store") or low:find("shop") or low:find("property") or low:find("real estate") then
                    local kind = "factory"
                    if low:find("store") or low:find("shop") or low:find("retail") then
                        kind = "store"
                    elseif low:find("property") or low:find("real estate") or low:find("apartment") or low:find("office") or low:find("mall") then
                        kind = "property"
                    elseif low:find("media") then
                        kind = "media"
                    end
                    local prod = nil
                    if kind == "factory" or kind == "store" then
                        local defaultHarmonious = pickHarmoniousProduct(snap, kind, bestProd, worth)
                        prod = detectProductInText(low, defaultHarmonious)
                    end
                    local defReg = (kind == "factory") and "AS" or ((kind == "store") and LogicHelper.pickBestStoreRegion(snap, prod) or "NA")
                    local reg = detectRegionInText(low, defReg)
                    local forcedTier = detectTierInText(low, kind)
                    acted = buildUnitForRequest(state, spendable, kind, reg, prod, forcedTier, snap)

                elseif low:find("contract") and Auto.hasFactory(state) then
                    Runtime.Cooldowns["AcceptContract_" .. getCid(state)] = 0
                    pcall(Auto.acceptContracts, state)
                    acted = true

                elseif d.id == "s" or low:find("profit") or low:find("valuation") or low:find("share")
                    or low:find("dividend") or low:find("revenue") or low:find("margin") or low:find("worth") then
                    if low:find("price") or low:find("margin") or low:find("revenue") then
                        Runtime.Cooldowns["SetPrice_" .. getCid(state)] = 0
                        pcall(Auto.optimizeStorePrices, state)
                    end
                    acted = upgradeUnitForRequest(state, spendable, nil, nil, true)
                        or buySpecificOrCheapestResearch(state, getSpendableCash(state, true), "innov")
                        or buySpecificOrCheapestResearch(state, getSpendableCash(state, true), "lean")
                end

                if acted then
                    return
                end
            end
        end
    end

    local function analyzeInboxOption(optText, optIdx, bodyText, senderMood, targetMood, perkAt, availMainCash)
        local txt = tostring(optText or "")
        local low = string.lower((txt:gsub("<[^>]+>", "")))

        local looksApprove = (optIdx == 1)
            or low:find("approve") or low:find("fund") or low:find("agree") or low:find("accept")
            or low:find("invest") or low:find("support") or low:find("launch") or low:find("yes")
            or low:find("bonus") or low:find("boost") or low:find("expand") or low:find("upgrade")
            or low:find("dividend") or low:find("shareholder")
        local looksReject = low:find("decline") or low:find("reject") or low:find("refuse")
            or low:find("deny") or low:find("ignore") or low:find("pass") or low:find("cut")
            or low:find("skip") or low:find("cancel") or low == "no" or low:match("^no[%s%.,!]") ~= nil
        local looksHarmful = low:find("penalty") or low:find("fine") or low:find("lawsuit")
            or low:find("scandal") or low:find("fire") or low:find("cut wages") or low:find("layoff")

        local parsedMoney = LogicHelper.parseMoneyFromText(txt)
        local isGain = low:find("%+%s*%$") ~= nil
            or low:find("earn") ~= nil
            or low:find("gain") ~= nil
            or low:find("collect") ~= nil
            or low:find("bonus") ~= nil
            or low:find("receive") ~= nil
            or low:find("profit") ~= nil
        local isSpend = (parsedMoney ~= nil and not isGain)
            and (low:find("%-%s*%$") ~= nil or low:find("pay") ~= nil or low:find("spend") ~= nil
                or low:find("cost") ~= nil or low:find("fund") ~= nil or low:find("invest") ~= nil
                or low:find("buy") ~= nil or low:find("hire") ~= nil or low:find("approve") ~= nil
                or optIdx == 1)
        local cost = isSpend and parsedMoney or 0

        if cost == 0 and optIdx == 1 and looksApprove and not looksReject and not isGain then
            local bodyCost = LogicHelper.parseSpendCostFromBody(bodyText)
            if bodyCost and bodyCost > 0 then
                cost = bodyCost
            end
        end

        local affordable = (cost <= availMainCash)

        local score = 0
        local moodNum = low:match("([%+%-]%s*%d+)%s*%%?%s*mood") or low:match("mood[^%+%-]*([%+%-]%s*%d+)")
        if moodNum then
            local mv = tonumber((moodNum:gsub("%s+", ""))) or 0
            local weight = (senderMood < perkAt) and 3.0 or ((senderMood < targetMood) and 2.0 or 1.0)
            score = score + (mv * weight)
        end

        if looksHarmful then score = score - 25 end
        if isGain and parsedMoney then score = score + 14 end

        if Settings.KeepDirectorMood then
            if looksApprove and not looksReject then
                if senderMood < perkAt then
                    score = score + 38
                elseif senderMood < targetMood then
                    score = score + 24
                else
                    score = score + 12
                end
            elseif looksReject then
                if senderMood < perkAt then
                    score = score - 28
                elseif senderMood < targetMood then
                    score = score - 14
                else
                    score = score - 4
                end
            end
        else
            if optIdx == 1 then score = score + 5 end
        end

        if cost > 0 and availMainCash > 0 then
            local ratio = cost / availMainCash
            if ratio > 0.70 and senderMood >= perkAt then
                score = score - 20
            elseif ratio > 0.40 then
                score = score - 6
            end
        end

        return {
            idx = optIdx,
            cost = cost,
            affordable = affordable,
            score = score,
            looksReject = looksReject == true,
        }
    end

    function Auto.handleBoardroom(state)
        if type(state) ~= "table" or state.isSub == true then return end
        local board = state.board
        if type(board) ~= "table" then return end

        Auto.syncDirectorCashFloor(state)

        if type(board.rival) == "table" then
            pcall(Auto.handleRival, state, false)
        end

        if type(board.cards) ~= "table" or #board.cards == 0 then return end

        local cid = getCid(state)
        if onCooldown("Boardroom_" .. cid, 4) then return end

        local dirInfo = LogicHelper.extractDirectors(state)
        local dirFloor = Settings.KeepDirectorMood and (tonumber(Runtime.DirectorCashFloor.main) or 0) or 0
        local availMainCash = math.max(0, getMainCashActual(state) - dirFloor)
        local targetMood = math.clamp(tonumber(Settings.DirectorMoodTarget) or 80, 50, 95)

        for _, card in ipairs(board.cards) do
            if type(card) == "table" and card.id ~= nil then
                local cardId = card.id
                local sender = card.dir and dirInfo.byId[tostring(card.dir)] or nil
                local senderMood = sender and sender.mood or dirInfo.lowestMood
                local ticksLeft = math.max(0, math.floor(tonumber(card.left) or 10))
                local bodyText = tostring(card.title or "") .. " " .. tostring(card.body or "")
                local opts = type(card.opts) == "table" and card.opts or { "Yes", "No" }

                local o1 = analyzeInboxOption(opts[1], 1, bodyText, senderMood, targetMood, dirInfo.perkAt, availMainCash)
                local o2 = analyzeInboxOption(opts[2], 2, bodyText, senderMood, targetMood, dirInfo.perkAt, availMainCash)

                local picked = nil
                if o1.affordable and o2.affordable then
                    picked = (o1.score >= o2.score) and o1 or o2
                elseif o1.affordable then
                    picked = o1
                elseif o2.affordable then
                    if Settings.KeepDirectorMood and o1.score > o2.score then
                        if ticksLeft > 2 then
                            picked = nil
                        elseif o2.looksReject and senderMood < targetMood then
                            picked = nil
                        else
                            picked = o2
                        end
                    else
                        picked = o2
                    end
                end

                if picked then
                    local ok, errMsg, resMsg = safeInvoke("BoardChoose", cardId, picked.idx)
                    if ok == true then
                        if picked.cost > 0 then
                            trackSpend(state, picked.cost, true)
                        end
                        local who = sender and sender.initials or "CEO"
                        pushLog(string.format("Inbox %s -> Opt %d (%s)", who, picked.idx, tostring(resMsg or opts[picked.idx] or "OK")))
                        return
                    else
                        setCooldown("Boardroom_" .. cid, 12)
                        if errMsg then
                            pushLog("Inbox wait: " .. tostring(errMsg))
                        end
                        return
                    end
                end
            end
        end
    end
end

-- ==========================================
-- BANK LOAN ENGINE: FULL REPAY + AUTO TAKE LOAN 100% + ZERO PING-PONG GRADUAL REPAY
-- ==========================================
do
    local function isLoanLimitErr(msg)
        if type(msg) ~= "string" then return false end
        local low = string.lower(msg)
        return low:find("limit") ~= nil
            or low:find("max") ~= nil
            or low:find("credit") ~= nil
            or low:find("enough") ~= nil
            or low:find("worth") ~= nil
            or low:find("minimum") ~= nil
            or low:find("cooldown") ~= nil
    end

    local function invokeTakeLoan(amount)
        amount = math.floor(tonumber(amount) or 0)
        if amount < 100 then return false, "Amount too small" end
        local sigs = {
            function() return safeInvoke("TakeLoan", amount) end,
            function() return safeInvoke("TakeLoan", { amount = amount }) end,
        }
        local lastMsg = nil
        for i, fn in ipairs(sigs) do
            if Runtime.TakeLoanSig == 0 or Runtime.TakeLoanSig == i then
                local ok, msg = fn()
                if ok == true then
                    Runtime.TakeLoanSig = i
                    return true, msg
                end
                lastMsg = msg
                if isLoanLimitErr(msg) then
                    return false, msg
                end
            end
        end
        return false, lastMsg
    end

    local function invokeRepayLoan(payAmt)
        local ok, msg = false, nil
        if Runtime.RepaySig == 0 or Runtime.RepaySig == 1 then
            ok, msg = safeInvoke("RepayLoan", payAmt)
            if ok == true then Runtime.RepaySig = 1 return true, msg end
        end
        if Runtime.RepaySig == 0 or Runtime.RepaySig == 2 then
            ok, msg = safeInvoke("RepayLoan")
            if ok == true then Runtime.RepaySig = 2 return true, msg end
        end
        return false, msg
    end

    function Auto.repayLoan(state)
        local debt = LogicHelper.getDebtAmount(state)
        if debt <= 0 then return end

        local cid = getCid(state)
        local spendable = getSpendableCash(state, false)
        local payAmt = math.floor(math.min(debt, spendable))
        if payAmt < 100 then return end
        if onCooldown("RepayLoan_" .. cid, 8) then return end

        local ok = invokeRepayLoan(payAmt)
        if ok then
            trackSpend(state, payAmt, false)
            local prefix = (state.isSub == true) and ("[" .. tostring(state.name or "Sub") .. "] ") or ""
            pushLog(prefix .. "Repaid Loan: " .. formatMoney(payAmt))
        else
            setCooldown("RepayLoan_" .. cid, 20)
        end
    end

    function Auto.autoTakeLoan(state)
        if type(state) ~= "table" then return end
        if Settings.AutoRepayLoan == true then return end
        if state.isSub ~= true and Settings.KeepDirectorMood and Runtime.DirectorNoDebtHold == true then
            return
        end

        local cid = getCid(state)
        if onCooldown("TakeLoan_" .. cid, 6) then return end

        local debt, creditLimit, available, _, isEstimated = LogicHelper.getLoanMetrics(state)
        if creditLimit < 2000 or available < 1000 then return end

        local targetPct = math.clamp(tonumber(Settings.LoanTargetPct) or 1.0, 0.25, 1.0)
        local targetDebt = math.floor(creditLimit * targetPct * (isEstimated and 0.99 or 1.0))
        local rawNeed = math.floor(math.min(available, targetDebt - debt))
        if rawNeed < 1000 then return end

        local rawCash = tonumber(state.cash) or 0
        local isOverdraftEmergency = (rawCash < 0)
        local curTick = tonumber(state.tick) or 0
        local snap = LogicHelper.buildCompanySnapshot(state)

        if snap.isFullyMaxed and not isOverdraftEmergency then
            return
        end

        if Settings.SmartGradualRepay == true and not isOverdraftEmergency then
            local lastRepayTick = Runtime.LastGradualRepayTick[cid]
            if lastRepayTick then
                if curTick >= lastRepayTick and (curTick - lastRepayTick) < 2 then
                    return
                end
                local hwLimit = Runtime.DebtHighWaterLimit[cid] or 0
                local creditExpanded = (hwLimit <= 0) or (creditLimit >= hwLimit * 1.15)
                local freshDebtFree = (debt <= 0)
                if not creditExpanded and not freshDebtFree then
                    return
                end
            end
        end

        local minChunk = isOverdraftEmergency and 1000 or math.max(1500, math.floor(creditLimit * 0.05))
        if rawNeed < minChunk then return end

        local prevStateTime = Runtime.LastStateTime
        local ok, msg = invokeTakeLoan(rawNeed)
        if ok then
            Runtime.DebtHighWaterLimit[cid] = math.max(Runtime.DebtHighWaterLimit[cid] or 0, creditLimit)
            Runtime.LastGradualRepayTick[cid] = curTick
            local prefix = (state.isSub == true) and ("[" .. tostring(state.name or "Sub") .. "] ") or ""
            local reason = isOverdraftEmergency and "anti-overdraft" or string.format("leverage %.0f%%", targetPct * 100)
            pushLog(string.format("%sTakeLoan +%s (%s)", prefix, formatMoney(rawNeed), reason))
            waitForStateUpdate(prevStateTime, 0.55, cid)
        else
            setCooldown("TakeLoan_" .. cid, 20)
            if msg and not isLoanLimitErr(msg) then
                pushLog("TakeLoan err: " .. tostring(msg))
            end
        end
    end

    function Auto.smartGradualRepay(state)
        if type(state) ~= "table" then return end
        if Settings.AutoRepayLoan == true then return end

        local debt, creditLimit, _, effRate = LogicHelper.getLoanMetrics(state)
        if debt <= 0 then return end

        local cid = getCid(state)
        if onCooldown("GradualRepay_" .. cid, 10) then return end

        local curTick = tonumber(state.tick) or 0
        local lastTick = Runtime.LastGradualRepayTick[cid]
        local interval = math.max(2, math.floor(tonumber(Settings.GradualRepayEveryTicks) or 8))

        if lastTick and curTick < lastTick then
            lastTick = nil
            Runtime.LastGradualRepayTick[cid] = nil
        end

        local snap = LogicHelper.buildCompanySnapshot(state)
        local isNoDebtUrgent = (state.isSub ~= true and Settings.KeepDirectorMood and Runtime.DirectorNoDebtHold == true)

        if not lastTick and not snap.isFullyMaxed and not isNoDebtUrgent then
            Runtime.LastGradualRepayTick[cid] = curTick
            Runtime.DebtHighWaterLimit[cid] = math.max(Runtime.DebtHighWaterLimit[cid] or 0, creditLimit)
            return
        end

        local isDue = (not lastTick) or ((curTick - lastTick) >= interval) or snap.isFullyMaxed or isNoDebtUrgent
        if not isDue then return end

        local spendable = getSpendableCash(state, false)
        if spendable < 500 then return end

        local profit = (type(state.pnl) == "table" and tonumber(state.pnl.net)) or 0
        local estInterest = debt * effRate

        if profit <= 0 and not snap.isFullyMaxed and not isNoDebtUrgent then
            return
        end

        local saving = Settings.AutoBuild and Runtime.SavingForTier[cid] or nil
        if saving and not snap.isFullyMaxed and not isNoDebtUrgent and estInterest <= (profit * 0.20) then
            return
        end

        local repayPct = math.clamp(tonumber(Settings.GradualRepayPct) or 0.20, 0.05, 0.60)
        local payAmt = 0
        local tagMode = "berkala"

        if isNoDebtUrgent then
            payAmt = math.floor(math.min(debt, spendable))
            tagMode = "director-req"
        elseif snap.isFullyMaxed then
            payAmt = math.floor(math.min(debt, spendable * math.max(0.40, repayPct)))
            tagMode = "deleverage"
        else
            local effPct = (estInterest > profit * 0.25) and math.min(0.45, repayPct * 1.5) or repayPct
            local cashSlice = spendable * effPct
            local profitSlice = math.max(estInterest * 5, profit * 2.5)
            payAmt = math.floor(math.min(debt, cashSlice, profitSlice))

            if debt <= spendable and (debt <= 5000 or debt <= profit * 1.5) then
                payAmt = math.floor(debt)
                tagMode = "lunas"
            end
        end

        if payAmt < 250 then return end

        local ok = invokeRepayLoan(payAmt)
        if ok then
            trackSpend(state, payAmt, false)
            Runtime.LastGradualRepayTick[cid] = curTick
            Runtime.DebtHighWaterLimit[cid] = math.max(Runtime.DebtHighWaterLimit[cid] or 0, creditLimit)
            local prefix = (state.isSub == true) and ("[" .. tostring(state.name or "Sub") .. "] ") or ""
            pushLog(string.format("%sCicil Utang -%s (%s)", prefix, formatMoney(payAmt), tagMode))
        else
            setCooldown("GradualRepay_" .. cid, 25)
        end
    end
end

-- ==========================================
-- SMOOTH OPTIMAL STORE PRICING (LISTED-SAFE + EXACT NPC 0.95 + RIVAL WAR)
-- ==========================================
function Auto.optimizeStorePrices(state)
    if type(state.units) ~= "table" or LogicHelper.isCompanyListed(state) then return end
    local cid = getCid(state)
    if onCooldown("SetPrice_" .. cid, 8) then return end

    local snap = LogicHelper.buildCompanySnapshot(state)
    local brandTable = type(state.brand) == "table" and state.brand or {}
    local innovLvl = 0
    if type(state.research) == "table" and type(state.research.innovation) == "table" then
        innovLvl = tonumber(state.research.innovation.level) or 0
    end
    local innovMult = 1 + (innovLvl * 0.04)

    local activeRival = (type(state.board) == "table" and type(state.board.rival) == "table") and state.board.rival or nil
    local rivalWarPrice = (BoardroomConfig and tonumber(BoardroomConfig.RIVAL_WAR_PRICE)) or 0.95
    local npcCost = GameConfig.NPC_STOCK_PRICE or 0.95

    local changed = 0
    for k, u in pairs(state.units) do
        if type(u) == "table" and u.kind == "store" and not LogicHelper.isUnitBuilding(u) then
            local targetMult = 1.15
            if type(Settings.PriceMode) == "number" then
                targetMult = Settings.PriceMode
            else
                local prod = GameConfig.Products and GameConfig.Products[u.product]
                local reg = GameConfig.Regions and GameConfig.Regions[u.region]
                local e = (prod and prod.elasticity) or 2.0
                local regDem = (reg and reg.demand) or 1.0
                local brandBoost = tonumber(brandTable[u.region]) or 0
                local effectiveDem = (GameConfig.DEMAND_AT_REF or 0.9) * regDem * (1 + brandBoost) * innovMult

                local p = u.product
                local availFac = math.max(0, (snap.facCapActive[p] or 0) - (snap.contractReqByProd[p] or 0))
                local sCap = snap.storeCapActive[p] or 0
                local supplyRatio = (sCap > 0) and (availFac / sCap) or 0
                local monoP = (e / math.max(0.25, e - 1)) * npcCost

                if supplyRatio >= 0.95 then
                    if activeRival and activeRival.product == p and activeRival.region == u.region then
                        targetMult = rivalWarPrice
                    else
                        local clearP = math.pow(math.max(0.5, effectiveDem), 1 / math.max(1.1, e))
                        targetMult = math.clamp(math.max(clearP, 1.05), GameConfig.PRICE_MIN or 0.5, 1.85)
                    end
                elseif supplyRatio > 0.05 then
                    local ownClearP = math.pow(math.max(0.5, effectiveDem / supplyRatio), 1 / math.max(1.1, e))
                    targetMult = math.clamp(math.min(ownClearP, monoP), 1.05, GameConfig.PRICE_MAX or 2.5)
                else
                    targetMult = math.clamp(monoP, 1.15, GameConfig.PRICE_MAX or 2.5)
                end
            end

            targetMult = roundStep(targetMult, GameConfig.PRICE_STEP or 0.05)
            local currentPrice = tonumber(u.price) or tonumber(u.priceMult) or 1.0

            if math.abs(currentPrice - targetMult) >= 0.04 then
                local ok = safeInvoke("SetPrice", u.id or k, targetMult)
                if ok == true then
                    changed = changed + 1
                end
                task.wait(0.05)
            end
        end
    end

    if changed > 0 then
        local prefix = (state.isSub == true) and ("[" .. tostring(state.name or "Sub") .. "] ") or ""
        pushLog(prefix .. "Optimized price on " .. tostring(changed) .. " store(s)")
    end
end

-- ==========================================
-- SIMPLIFIED ONE-SHOT NPC SWING + AUDITED PROXY AUTO-BUYER (FIX #5: 12x STEP-DOWN)
-- ==========================================
local Stock = {}
do
    local NpcStockMap = {}
    local NpcStockCount = 0
    local npcSrc = (type(GameConfig.NPC_STOCKS) == "table" and #GameConfig.NPC_STOCKS > 0)
        and GameConfig.NPC_STOCKS
        or FallbackConfig.NPC_STOCKS

    for _, s in ipairs(npcSrc) do
        if type(s) == "table" and type(s.sym) == "string" and tonumber(s.base) then
            NpcStockMap[s.sym] = {
                sym = s.sym,
                key = "npc:" .. s.sym,
                name = tostring(s.name or s.sym),
                base = tonumber(s.base),
                vol = tonumber(s.vol) or 0.10,
            }
            NpcStockCount = NpcStockCount + 1
        end
    end

    local function getCompanyStockBook(cid)
        local book = Runtime.StockState[cid]
        if not book then
            book = {
                lastSellTick = {},
                lastTickSeen = nil,
            }
            Runtime.StockState[cid] = book
        end
        return book
    end

    function Stock.parseProxyWhitelist(rawStr)
        local tokens = {}
        local count = 0
        if type(rawStr) ~= "string" or rawStr == "" then
            return tokens, 0
        end
        for part in rawStr:gmatch("[^,;\n]+") do
            local clean = string.lower((part:gsub("^%s+", ""):gsub("%s+$", "")))
            if clean ~= "" and not tokens[clean] then
                tokens[clean] = true
                count = count + 1
            end
        end
        return tokens, count
    end

    function Stock.extractMarket(data)
        local out = {}
        if type(data) ~= "table" then return out end

        for _, v in ipairs(data) do
            if type(v) == "table" and v.kind == "npc" then
                local sym = tostring(v.sym or "")
                local npcDef = NpcStockMap[sym]
                local price = tonumber(v.price)
                if npcDef and price and price > 0 then
                    local key = (type(v.key) == "string" and v.key ~= "") and v.key or npcDef.key
                    out[sym] = {
                        sym = sym,
                        key = key,
                        name = tostring(v.name or npcDef.name),
                        price = price,
                        base = npcDef.base,
                        vol = npcDef.vol,
                        ratio = price / npcDef.base,
                        change = tonumber(v.change) or 0,
                        change30 = tonumber(v.change30) or 0,
                        yield = tonumber(v.yield) or 0,
                    }
                end
            end
        end
        return out
    end

    function Stock.getMarketData(forceRefresh)
        local now = os.clock()
        if not forceRefresh and type(Runtime.CachedRawMarket) == "table" and (now - Runtime.CachedMarketTime) <= 4.0 then
            return Runtime.CachedMarket, Runtime.CachedRawMarket
        end
        local raw = safeInvoke("GetMarket")
        if type(raw) == "table" then
            Runtime.CachedRawMarket = raw
            Runtime.CachedMarket = Stock.extractMarket(raw)
            Runtime.CachedMarketTime = now
            return Runtime.CachedMarket, Runtime.CachedRawMarket
        end
        return Runtime.CachedMarket, Runtime.CachedRawMarket
    end

    function Stock.getMarketPrices(forceRefresh)
        local npcPrices = Stock.getMarketData(forceRefresh)
        return npcPrices
    end

    function Stock.extractHoldings(holdings)
        local out = {}
        if type(holdings) ~= "table" then return out end
        for _, v in ipairs(holdings) do
            if type(v) == "table" and v.kind == "npc" then
                local sym = tostring(v.sym or "")
                if sym == "" and type(v.key) == "string" then
                    sym = v.key:match("^npc:(.+)$") or ""
                end
                local npcDef = NpcStockMap[sym]
                local shares = math.floor(tonumber(v.shares) or 0)
                if npcDef and shares > 0 then
                    local price = tonumber(v.price) or npcDef.base
                    local totalCost = tonumber(v.cost) or (shares * price)
                    local totalVal = tonumber(v.value) or (shares * price)
                    local gain = tonumber(v.gain) or (totalVal - totalCost)
                    local avgPrice = (totalCost > 0 and shares > 0) and (totalCost / shares) or price
                    out[sym] = {
                        sym = sym,
                        key = (type(v.key) == "string" and v.key ~= "") and v.key or npcDef.key,
                        shares = shares,
                        price = price,
                        value = totalVal,
                        cost = totalCost,
                        gain = gain,
                        avgPrice = avgPrice,
                        dividend = tonumber(v.dividend) or 0,
                    }
                end
            end
        end
        return out
    end

    function Stock.extractProxyHoldings(holdings)
        local out = {}
        local totalVal, count = 0, 0
        if type(holdings) ~= "table" then return out, 0, 0 end
        for _, v in ipairs(holdings) do
            if type(v) == "table" and v.kind ~= "npc" then
                local shares = math.floor(tonumber(v.shares) or 0)
                if shares > 0 then
                    local key = tostring(v.key or v.sym or v.name or "")
                    local val = tonumber(v.value) or (shares * (tonumber(v.price) or 0))
                    out[key] = {
                        key = key,
                        sym = tostring(v.sym or ""),
                        name = tostring(v.name or key),
                        shares = shares,
                        value = val,
                    }
                    totalVal = totalVal + val
                    count = count + 1
                end
            end
        end
        return out, count, totalVal
    end

    function Stock.getNpcCount()
        return NpcStockCount
    end

    local function computeStockBudget(state, allocPct)
        local cid = getCid(state)
        local isSub = (state.isSub == true)
        local rawCash = tonumber(state.cash) or 0
        local spent = (Runtime.LocalSpentCid == cid) and Runtime.LocalSpentCash or 0
        local effectiveCash = math.max(0, rawCash - spent)
        local opCushion = getOperatingCushion(state)
        local dirFloor = (Settings.KeepDirectorMood and not isSub) and (tonumber(Runtime.DirectorCashFloor.main) or 0) or 0
        local unitCount = type(state.units) == "table" and countEntries(state.units) or 0
        local starterSubFloor = (isSub and Settings.AutoBuild and unitCount < 2) and 25000 or 0
        local reserveFloor = (allocPct >= 0.95) and 0 or (rawCash * Settings.ReservePct)
        local safeCashNow = math.max(0, effectiveCash - math.max(reserveFloor, opCushion, dirFloor, starterSubFloor))
        local cycleAllocBudget = math.floor(safeCashNow * allocPct)
        return safeCashNow, cycleAllocBudget
    end

    function Stock.refreshMonitorUI(state, prices)
        if Runtime.IsCyclingSubs then return end
        state = state or Runtime.LatestState
        if type(state) ~= "table" then return end
        prices = prices or Runtime.CachedMarket

        local isSub = (state.isSub == true)
        local held = Stock.extractHoldings(state.holdings)
        local _, proxyHeldCnt, proxyHeldVal = Stock.extractProxyHoldings(state.holdings)
        local fee = tonumber(GameConfig.SHARE_FEE) or 0.0025
        local allocPct = math.clamp(roundStep(tonumber(Settings.StockAllocPct) or 0.20, 0.05), 0.05, 1.00)
        local dipPct = math.clamp(tonumber(Settings.StockBuyDipPct) or 0.90, 0.75, 0.96)
        local minTP = math.clamp(tonumber(Settings.StockSellMinProfitPct) or 0.05, 0.05, 0.30)
        local _, cycleAllocBudget = computeStockBudget(state, allocPct)

        local currentPortfolioVal, heldCount = 0, 0
        local bestDip, bestProfitSym, bestProfitPct = nil, nil, -math.huge

        if type(prices) == "table" then
            for sym, info in pairs(prices) do
                if not held[sym] and (not bestDip or info.ratio < bestDip.ratio) then
                    bestDip = info
                end
                local h = held[sym]
                if h and h.shares > 0 then
                    heldCount = heldCount + 1
                    local liveVal = h.shares * info.price
                    currentPortfolioVal = currentPortfolioVal + liveVal
                    local netProfitPct = (h.cost > 0) and (((liveVal * (1 - fee)) / h.cost) - 1) or 0
                    if netProfitPct > bestProfitPct then
                        bestProfitPct = netProfitPct
                        bestProfitSym = sym
                    end
                end
            end
        else
            for _, h in pairs(held) do
                heldCount = heldCount + 1
                currentPortfolioVal = currentPortfolioVal + h.value
            end
        end

        local scopeLabel = isSub and ("[" .. tostring(state.name or "Sub") .. "] ") or ""
        if UI.MarketInfoLabel and UI.MarketInfoLabel.Parent then
            if bestDip then
                UI.MarketInfoLabel.Text = string.format(
                    "%sBest Dip: %s (%s | %.0f%%)  ·  Held: %d/%d (No-DCA)",
                    scopeLabel, bestDip.sym, formatSharePrice(bestDip.price), bestDip.ratio * 100, heldCount, NpcStockCount
                )
            else
                UI.MarketInfoLabel.Text = string.format("%sNPC Swing: %d/%d Held (No-DCA)", scopeLabel, heldCount, NpcStockCount)
            end
        end
        if UI.MarketSubLabel and UI.MarketSubLabel.Parent then
            local plTxt = bestProfitSym and string.format("Top: %s (%s%.1f%%)", bestProfitSym, bestProfitPct >= 0 and "+" or "", bestProfitPct * 100) or "Top: --"
            local subModeStr = Settings.SubAutoStocks and "Main+Subs" or "Main Only"
            UI.MarketSubLabel.Text = string.format(
                "Alloc %.0f%% (%s | Dip<=%.0f%% | TP +%.0f%%): %s · Port: %s · %s",
                allocPct * 100, subModeStr, dipPct * 100, minTP * 100, formatMoney(cycleAllocBudget), formatMoney(currentPortfolioVal), plTxt
            )
        end
        if UI.ProxyStatusLabel and UI.ProxyStatusLabel.Parent then
            local _, wlCount = Stock.parseProxyWhitelist(Settings.ProxyWhitelist)
            local pState = Settings.AutoBuyProxy and "AKTIF" or "OFF"
            UI.ProxyStatusLabel.Text = string.format(
                "Proxy Hold [%s]: %d target · Pegang %d saham (%s) · Never Auto-Sell",
                pState, wlCount, proxyHeldCnt, formatMoney(proxyHeldVal)
            )
        end
    end

    function Stock.runTrader(state)
        if type(state) ~= "table" then return false end
        local isSub = (state.isSub == true)
        if isSub and not Settings.SubAutoStocks then
            return false
        end

        local cid = getCid(state)
        if onCooldown("StockTrader_" .. cid, 4.5) then
            return false
        end

        local prices = Stock.getMarketPrices(false)
        if type(prices) ~= "table" or next(prices) == nil then return false end

        local held = Stock.extractHoldings(state.holdings)
        local book = getCompanyStockBook(cid)
        local curTick = tonumber(state.tick) or 0
        local fee = tonumber(GameConfig.SHARE_FEE) or 0.0025
        local totalSharesCap = tonumber(GameConfig.TOTAL_SHARES) or 1000000000
        local tag = isSub and ("[" .. tostring(state.name or "Sub") .. "] ") or ""

        if book.lastTickSeen and curTick < book.lastTickSeen then
            table.clear(book.lastSellTick)
        end
        book.lastTickSeen = curTick

        local allocPct = math.clamp(roundStep(tonumber(Settings.StockAllocPct) or 0.20, 0.05), 0.05, 1.00)
        local safeCashNow, cycleAllocBudget = computeStockBudget(state, allocPct)

        if not Runtime.IsCyclingSubs then
            Stock.refreshMonitorUI(state, prices)
        end

        if not Settings.AutoStocks then return false end

        local minSellProfit = math.clamp(tonumber(Settings.StockSellMinProfitPct) or 0.05, 0.05, 0.30)
        local buyDipPct = math.clamp(tonumber(Settings.StockBuyDipPct) or 0.90, 0.75, 0.96)
        local tradedAny = false
        local soldAny = false
        local prevStateTime = Runtime.LastStateTime

        -- FASE 1: INSTANT 100% TAKE-PROFIT
        local sellQueue = {}
        for sym, h in pairs(held) do
            local info = prices[sym]
            if info and h.shares > 0 and h.cost > 0 then
                local liveVal = h.shares * info.price
                local netProfitPct = ((liveVal * (1 - fee)) / h.cost) - 1
                if netProfitPct >= minSellProfit then
                    table.insert(sellQueue, {
                        sym = sym,
                        key = info.key,
                        info = info,
                        liveVal = liveVal,
                        netProfitPct = netProfitPct,
                    })
                end
            end
        end

        table.sort(sellQueue, function(a, b)
            return a.netProfitPct > b.netProfitPct
        end)

        for _, item in ipairs(sellQueue) do
            local ok, r2, r3 = safeInvoke("SellShares", item.key, 1.0)
            if ok == true then
                tradedAny = true
                soldAny = true
                local cashGot = (r2 == nil) and tonumber(r3) or tonumber(r2)
                local proceeds = cashGot or (item.liveVal * (1 - fee))
                safeCashNow = safeCashNow + proceeds
                cycleAllocBudget = math.floor(safeCashNow * allocPct)
                book.lastSellTick[item.sym] = curTick
                held[item.sym] = nil

                pushLog(string.format(
                    "%sSELL ALL %s @ %s (+%.1f%% | +%s)",
                    tag, item.sym, formatSharePrice(item.info.price), item.netProfitPct * 100, formatMoney(proceeds)
                ))
                task.wait(0.12)
            else
                local errKey = "SellErr_" .. cid .. "_" .. item.sym
                if isCooldownReady(errKey) then
                    setCooldown(errKey, 30)
                    pushLog(string.format("%sSell %s err: %s", tag, item.sym, tostring(r2)))
                end
            end
        end

        -- FASE 2: ONE-SHOT SWING ENTRY (ZERO DCA)
        local pauseMainBuysForEmpire = (not isSub) and Runtime.MainNeedsEmpireCash and Settings.AutoMegaproject
        if not pauseMainBuysForEmpire and cycleAllocBudget >= 100 and safeCashNow >= 100 then
            local deepCutRatio = (buyDipPct <= 0.82) and buyDipPct or math.min(0.84, buyDipPct - 0.03)
            local buyQueue = {}

            for sym, info in pairs(prices) do
                if not held[sym] then
                    local lastSellTick = book.lastSellTick[sym]
                    local justSold = (lastSellTick ~= nil) and ((curTick - lastSellTick) < 2)
                    if not justSold and info.ratio <= buyDipPct then
                        local isSuperDeep = (info.ratio <= deepCutRatio)
                        local isStabilizing = (info.change >= 0) or (info.change30 <= -0.06 and info.change >= -0.005)
                        if isSuperDeep or isStabilizing then
                            local score = ((1 - info.ratio) * 200) + (info.vol * 75) + (isSuperDeep and 30 or 0)
                            table.insert(buyQueue, {
                                sym = sym,
                                key = info.key,
                                info = info,
                                score = score,
                            })
                        end
                    end
                end
            end

            if #buyQueue > 0 then
                table.sort(buyQueue, function(a, b)
                    return a.score > b.score
                end)

                local remainingBudget = math.min(cycleAllocBudget, safeCashNow)
                local maxPicks = math.min(#buyQueue, (allocPct >= 0.95) and 4 or 3)

                for i = 1, maxPicks do
                    if remainingBudget < 100 then break end
                    local cand = buyQueue[i]
                    local slotsLeft = (maxPicks - i) + 1
                    local targetCash = math.floor(remainingBudget / slotsLeft)
                    local maxCashForCap = math.floor((totalSharesCap * cand.info.price) / math.max(0.01, 1 - fee))
                    local spendDollars = math.floor(math.min(remainingBudget, math.max(100, targetCash), maxCashForCap))

                    if spendDollars >= 100 then
                        local ok, r2, r3, r4 = safeInvoke("BuyShares", cand.key, spendDollars)
                        if ok == true then
                            tradedAny = true
                            local cashUsed = (r2 == nil) and tonumber(r4) or tonumber(r3)
                            local actualSpent = cashUsed or spendDollars
                            trackSpend(state, actualSpent, false)
                            remainingBudget = math.max(0, remainingBudget - actualSpent)
                            safeCashNow = math.max(0, safeCashNow - actualSpent)

                            pushLog(string.format(
                                "%sSWING BUY %s %s @ %s (%.0f%% base)",
                                tag, cand.sym, formatMoney(actualSpent), formatSharePrice(cand.info.price), cand.info.ratio * 100
                            ))
                            task.wait(0.12)
                        else
                            local errKey = "BuyErr_" .. cid .. "_" .. cand.sym
                            if isCooldownReady(errKey) then
                                setCooldown(errKey, 30)
                                pushLog(string.format("%sBuy %s err: %s", tag, cand.sym, tostring(r2)))
                            end
                        end
                    end
                end
            end
        end

        if soldAny then
            waitForStateUpdate(prevStateTime, 0.45, cid)
        end
        return tradedAny
    end

    -- ==========================================
    -- AUDITED PROXY STOCK AUTO-BUYER (WHITELIST, MAIN ONLY, PERMANENT HOLD, 12x STEP-DOWN)
    -- ==========================================
    local function entryMatchesWhitelist(entry, wlTokens)
        local fields = {
            entry.sym,
            entry.name,
            entry.owner,
            entry.ownerName,
            entry.playerName,
            entry.displayName,
            entry.username,
            entry.userId,
            entry.ownerId,
            entry.playerId,
            entry.uid,
            entry.companyId,
            entry.key,
        }
        for _, f in ipairs(fields) do
            if f ~= nil then
                local low = string.lower((tostring(f):gsub("^%s+", ""):gsub("%s+$", "")))
                if low ~= "" then
                    if wlTokens[low] then
                        return true
                    end
                    local stripped = low:match("^[^:]+:(.+)$")
                    if stripped and wlTokens[stripped] then
                        return true
                    end
                end
            end
        end
        return false
    end

    local function isFloatCapError(msg)
        if type(msg) ~= "string" then return false end
        local low = string.lower(msg)
        if low:find("cash") or low:find("money") or low:find("fund") or low:find("afford") then
            return false
        end
        return low:find("share") ~= nil
            or low:find("float") ~= nil
            or low:find("avail") ~= nil
            or low:find("left") ~= nil
            or low:find("remain") ~= nil
            or low:find("exceed") ~= nil
            or low:find("limit") ~= nil
            or low:find("max") ~= nil
    end

    function Stock.runProxyBuyer(state)
        if not Settings.AutoBuyProxy then return false end
        if type(state) ~= "table" or state.isSub == true then return false end

        local wlTokens, wlCount = Stock.parseProxyWhitelist(Settings.ProxyWhitelist)
        if wlCount == 0 then return false end
        if onCooldown("ProxyBuyer", 4.5) then return false end

        local _, rawMarket = Stock.getMarketData(false)
        if type(rawMarket) ~= "table" or #rawMarket == 0 then return false end

        local cid = getCid(state)
        local myUid = tostring((LocalPlayer and LocalPlayer.UserId) or "")
        local myName = string.lower(tostring((LocalPlayer and LocalPlayer.Name) or ""))
        local myCompName = string.lower((tostring(state.name or ""):gsub("^%s+", ""):gsub("%s+$", "")))
        local fee = tonumber(GameConfig.SHARE_FEE) or 0.0025

        local allocPct = math.clamp(roundStep(tonumber(Settings.ProxyAllocPct) or 0.80, 0.05), 0.10, 1.00)
        local safeCashNow, budget = computeStockBudget(state, allocPct)
        if budget < 100 or safeCashNow < 100 then return false end

        local matches = {}
        for _, v in ipairs(rawMarket) do
            if type(v) == "table" and v.kind ~= "npc" and type(v.key) == "string" and v.key ~= "" then
                local price = tonumber(v.price) or 0
                local retryKey = "ProxyBuyRetry_" .. v.key

                if price > 0 and isCooldownReady(retryKey) then
                    local vOwnerId = v.userId or v.ownerId or v.playerId or v.uid
                    local vOwnerName = v.owner or v.ownerName or v.playerName or v.username
                    local vCompName = string.lower((tostring(v.name or ""):gsub("^%s+", ""):gsub("%s+$", "")))

                    local isSelf = (v.mine == true)
                        or (v.isMine == true)
                        or (v.companyId ~= nil and tostring(v.companyId) == cid)
                        or (vOwnerId ~= nil and myUid ~= "" and tostring(vOwnerId) == myUid)
                        or (vOwnerName ~= nil and myName ~= "" and string.lower(tostring(vOwnerName)) == myName)
                        or (state.ipo and myCompName ~= "" and vCompName == myCompName)

                    if not isSelf and entryMatchesWhitelist(v, wlTokens) then
                        local availShares = tonumber(v.available)
                            or tonumber(v.floatShares)
                            or tonumber(v.sharesLeft)
                            or tonumber(v.forSale)
                            or tonumber(v.freeShares)
                            or tonumber(v.float)
                            or tonumber(v.avail)
                            or tonumber(v.remaining)
                            or tonumber(v.openShares)

                        if availShares ~= nil and availShares < 1 then
                            setCooldown(retryKey, 45)
                        else
                            table.insert(matches, {
                                key = v.key,
                                sym = tostring(v.sym or v.name or v.key),
                                name = tostring(v.name or v.sym or v.key),
                                price = price,
                                availShares = availShares,
                            })
                        end
                    end
                end
            end
        end

        if #matches == 0 then return false end

        table.sort(matches, function(a, b)
            return a.price < b.price
        end)

        local remaining = math.min(budget, safeCashNow)
        local boughtAny = false
        local prevStateTime = Runtime.LastStateTime

        for i, target in ipairs(matches) do
            if remaining < 100 then break end
            local slotsLeft = (#matches - i) + 1
            local slice = math.floor(remaining / slotsLeft)
            local maxCashAvail = target.availShares
                and math.floor((target.availShares * target.price) / math.max(0.01, 1 - fee))
                or remaining
            local spendDollars = math.floor(math.min(remaining, math.max(100, slice), maxCashAvail))

            if spendDollars >= 100 then
                local ok, r2, r3, r4 = false, nil, nil, nil
                local tryAmt = spendDollars

                -- Fix #5: Step-down hingga 12x bagi 2 (sampai $100) agar kas $100M+ tetap tembus sisa float kecil
                for attempt = 1, 12 do
                    ok, r2, r3, r4 = safeInvoke("BuyShares", target.key, tryAmt)
                    if ok == true then
                        break
                    end
                    if attempt < 12 and tryAmt > 100 and isFloatCapError(r2) then
                        local nextAmt = math.max(100, math.floor(tryAmt * 0.5))
                        if nextAmt == tryAmt then break end
                        tryAmt = nextAmt
                        task.wait(0.05)
                    else
                        break
                    end
                end

                if ok == true then
                    boughtAny = true
                    local cashUsed = (r2 == nil) and tonumber(r4) or tonumber(r3)
                    local actualSpent = cashUsed or tryAmt
                    trackSpend(state, actualSpent, false)
                    remaining = math.max(0, remaining - actualSpent)
                    if target.availShares and tryAmt >= maxCashAvail then
                        setCooldown("ProxyBuyRetry_" .. target.key, 15)
                    end
                    pushLog(string.format("PROXY BORONG %s (%s) @ %s [HOLD]", target.sym, formatMoney(actualSpent), formatSharePrice(target.price)))
                    task.wait(0.12)
                else
                    setCooldown("ProxyBuyRetry_" .. target.key, 45)
                    local errKey = "ProxyBuyErr_" .. target.key
                    if isCooldownReady(errKey) then
                        setCooldown(errKey, 60)
                        if r2 then
                            pushLog(string.format("Proxy %s wait: %s", target.sym, tostring(r2)))
                        end
                    end
                end
            end
        end

        if boughtAny then
            local updated = waitForStateUpdate(prevStateTime, 0.55, cid)
            if not Runtime.IsCyclingSubs then
                Stock.refreshMonitorUI(updated or state, Runtime.CachedMarket)
            end
        end
        return boughtAny
    end
end

-- ==========================================
-- EXACT PageGroup SUBSIDIARIES ENGINE (UNCAPPED SEED + ALL-SUBS PARALLEL FUNDING + TURBO CYCLE)
-- ==========================================
do
    local function getAvailableAcquisitions(state)
        local list = {}
        if type(state.acquisitions) == "table" and #state.acquisitions > 0 then
            for _, acq in ipairs(state.acquisitions) do
                if type(acq) == "table" and acq.id ~= nil and acq.owned ~= true and acq.locked ~= true then
                    local price = tonumber(acq.price) or tonumber(acq.cost) or 0
                    if price > 0 then
                        table.insert(list, {
                            id = tostring(acq.id),
                            name = tostring(acq.name or acq.id),
                            cost = price,
                            estProfit = tonumber(acq.estProfit) or 0,
                        })
                    end
                end
            end
        else
            local worth = LogicHelper.getUnlockWorth(state)
            local ownedByName = {}
            local grp = type(state.group) == "table" and state.group or nil
            if grp and type(grp.companies) == "table" then
                for _, comp in ipairs(grp.companies) do
                    if type(comp) == "table" and type(comp.name) == "string" then
                        ownedByName[string.lower(comp.name)] = true
                    end
                end
            end
            local cfgList = GameConfig.ACQUISITIONS or FallbackConfig.ACQUISITIONS
            local prem = (GameConfig.ACQUISITION_PREMIUM or 1.2) + (GameConfig.ACQUISITION_CAPITAL or 0.05)
            local upgMult = GameConfig.UPGRADE_COST or 0.5
            for _, def in ipairs(cfgList) do
                if worth >= (tonumber(def.unlock) or 0) and not ownedByName[string.lower(tostring(def.name or ""))] then
                    local totalAssets = 0
                    if type(def.units) == "table" then
                        for _, u in ipairs(def.units) do
                            local kDef = getUnitKindDef(u.kind)
                            local tDef = kDef and kDef.tiers and kDef.tiers[u.tier or 1]
                            if tDef and tDef.cost then
                                totalAssets = totalAssets + (tDef.cost * (1 + math.max(0, (u.level or 1) - 1) * upgMult) * (u.count or 1))
                            end
                        end
                    end
                    local price = (totalAssets > 0) and math.floor(totalAssets * prem) or math.floor((tonumber(def.unlock) or 500000) * 1.25)
                    table.insert(list, {
                        id = tostring(def.id),
                        name = tostring(def.name or def.id),
                        cost = price,
                        estProfit = 0,
                    })
                end
            end
        end

        table.sort(list, function(a, b)
            if a.cost ~= b.cost then return a.cost > b.cost end
            return a.estProfit > b.estProfit
        end)
        return list
    end

    local function getNextGroupName(state)
        local usedNames = {}
        if type(state) == "table" then
            if type(state.name) == "string" then
                usedNames[string.lower((state.name:gsub("^%s+", ""):gsub("%s+$", "")))] = true
            end
            local grp = state.group
            if type(grp) == "table" and type(grp.companies) == "table" then
                for _, comp in ipairs(grp.companies) do
                    if type(comp) == "table" and type(comp.name) == "string" then
                        usedNames[string.lower((comp.name:gsub("^%s+", ""):gsub("%s+$", "")))] = true
                    end
                end
            end
        end

        local startIdx = math.clamp(tonumber(Runtime.GroupNameIdx) or 1, 1, 26)
        for offset = 0, 25 do
            local idx = ((startIdx - 1 + offset) % 26) + 1
            local candidate = "Group " .. string.char(64 + idx)
            if not usedNames[string.lower(candidate)] then
                return candidate, idx
            end
        end
        return "Group A", 1
    end

    local function exactTransferCash(fromId, toId, amount)
        amount = math.floor(tonumber(amount) or 0)
        if amount < 1000 or not fromId or not toId or tostring(fromId) == tostring(toId) then
            return false, "Invalid transfer target/amount", 0
        end
        local ok, errMsg, movedAmt = safeInvoke("TransferCash", tostring(fromId), tostring(toId), amount)
        if ok == true then
            return true, nil, tonumber(movedAmt) or amount
        end
        return false, errMsg, 0
    end

    local function getPairCostForTier(tier)
        local facDef = getUnitKindDef("factory")
        local stDef = getUnitKindDef("store")
        local fCost = (facDef and facDef.tiers and facDef.tiers[tier] and tonumber(facDef.tiers[tier].cost)) or 0
        local sCost = (stDef and stDef.tiers and stDef.tiers[tier] and tonumber(stDef.tiers[tier].cost)) or 0
        return fCost + sCost
    end

    -- Exact PageGroup: FoundSubsidiary(name, "ME", logo, colorIdx, seedCash) -> Uncapped Smart Seed (up to 25% Main cash)
    function Auto.tryFoundSubsidiary(state, spendable)
        local grp = type(state.group) == "table" and state.group or {}
        local hasHolding = type(state.passes) == "table" and state.passes.holding == true
        local minSeed = tonumber(grp.minSeed) or tonumber(GameConfig.SUB_MIN_SEED) or 100000
        if minSeed <= 0 then minSeed = 100000 end
        local fee = (grp.fee ~= nil) and math.max(0, tonumber(grp.fee) or 0)
            or (hasHolding and 0 or (tonumber(GameConfig.SUB_FEE) or 25000))

        local minTotal = minSeed + fee
        if spendable < minTotal then
            return false, "Cash kurang (" .. formatMoney(minTotal) .. ")"
        end

        local seed = minSeed
        if not (Runtime.MainNeedsEmpireCash and Settings.AutoMegaproject) then
            local worth = LogicHelper.getUnlockWorth(state)
            local highTier = LogicHelper.getHighestUnlockedTier("factory", worth)
            local targetSeedCap = math.max(25000000, getPairCostForTier(highTier) * 8)
            local smartSeed = math.floor(math.min(spendable - fee, math.max(minSeed, math.min(spendable * 0.25, targetSeedCap))))
            if smartSeed >= minSeed then
                seed = smartSeed
            end
        end

        local totalCost = seed + fee
        local subName, nameIdx = getNextGroupName(state)
        local logos = (type(GameConfig.LOGOS) == "table" and #GameConfig.LOGOS > 0)
            and GameConfig.LOGOS
            or FallbackConfig.LOGOS
        local logo = logos[((nameIdx - 1) % #logos) + 1]
        local colorCount = (type(GameConfig.BRAND_COLORS) == "table" and #GameConfig.BRAND_COLORS > 0)
            and #GameConfig.BRAND_COLORS
            or 6
        local color = ((nameIdx - 1) % colorCount) + 1

        local prevTime = Runtime.LastStateTime
        local ok, errMsg, newSubId = safeInvoke("FoundSubsidiary", subName, "ME", logo, color, seed)
        if ok == true then
            trackSpend(state, totalCost, true)
            Runtime.GroupNameIdx = (nameIdx % 26) + 1
            Runtime.SubCreatedAt[string.lower(subName)] = os.clock()
            Runtime.Cooldowns["CycleSubs"] = 0
            pushLog(string.format("Founded Sub (ME 15%%): %s (%s)", subName, formatMoney(totalCost)))
            waitForStateUpdate(prevTime, 0.55)
            return true, newSubId or subName
        end
        return false, errMsg
    end

    function Auto.sweepMaxedSubCash(subState, mainId, snap)
        if type(subState) ~= "table" or subState.isSub ~= true then return false end
        if not Settings.AutoFundSubs then return false end
        if Settings.SubFundMode ~= "MaxedOverflow" and Settings.SubFundMode ~= "Aggressive" then
            return false
        end
        snap = snap or LogicHelper.buildCompanySnapshot(subState)
        if not snap.isFullyMaxed then return false end

        local subId = getCid(subState)
        if not mainId or mainId == "" or mainId == subId then return false end
        if onCooldown("SweepSub_" .. subId, 12) then return false end

        local spendableSub = getSpendableCash(subState, false)
        local subDebt = LogicHelper.getDebtAmount(subState)
        local excessCash = spendableSub - subDebt
        local sendAmt = math.floor(excessCash * 0.95)
        if sendAmt < 15000 then return false end

        local ok, errMsg, movedAmt = exactTransferCash(subId, mainId, sendAmt)
        if ok then
            trackSpend(subState, movedAmt, false)
            local tagReason = (Runtime.MainNeedsEmpireCash and Settings.AutoMegaproject) and "Empire" or "Overflow"
            pushLog(string.format("[%s MAXED] %s %s -> Main", tostring(subState.name or subId), tagReason, formatMoney(movedAmt)))
            return true
        else
            setCooldown("SweepSub_" .. subId, 40)
            if isCooldownReady("SweepErrLog") and errMsg then
                setCooldown("SweepErrLog", 120)
                pushLog("Sub Overflow wait: " .. tostring(errMsg))
            end
        end
        return false
    end

    function Auto.autoFundSubsidiaries(state, isManual)
        if type(state) ~= "table" or state.isSub == true then return 0 end
        local grp = state.group
        if type(grp) ~= "table" or type(grp.companies) ~= "table" or #grp.companies <= 1 then return 0 end
        if not isManual and onCooldown("AutoFundSub", 5) then return 0 end

        local mainId = tostring(state.companyId or grp.active or "main")
        for _, comp in ipairs(grp.companies) do
            if type(comp) == "table" and comp.isMain == true and comp.id then
                mainId = tostring(comp.id)
                break
            end
        end

        local mainSnap = LogicHelper.buildCompanySnapshot(state)
        local mainMaxed = mainSnap.isFullyMaxed
        local spendableMain = getSpendableCash(state, true)
        local mode = isManual and "Aggressive" or (Settings.SubFundMode or "MaxedOverflow")
        local now = os.clock()
        local sentCount = 0

        -- FASE A: Tarik Overflow langsung dari semua Sub mentok -> Main (sisakan dana lunasi debt dulu)
        if (mode == "MaxedOverflow" or mode == "Aggressive") then
            local anyUnmaxedOther = (not mainMaxed) or (Runtime.MainNeedsEmpireCash and Settings.AutoMegaproject)
            if not anyUnmaxedOther then
                for _, comp in ipairs(grp.companies) do
                    if type(comp) == "table" and comp.id and comp.isMain ~= true then
                        local t = Runtime.SubTelemetry[tostring(comp.id)]
                        if not t or not t.isFullyMaxed then
                            anyUnmaxedOther = true
                            break
                        end
                    end
                end
            end

            if anyUnmaxedOther then
                for _, comp in ipairs(grp.companies) do
                    if type(comp) == "table" and comp.id and comp.isMain ~= true then
                        local subId = tostring(comp.id)
                        local telem = Runtime.SubTelemetry[subId]
                        local liveCash = tonumber(comp.cash) or 0
                        local liveDebt = math.max(0, tonumber(comp.debt) or 0)
                        local liveBuilding = tonumber(comp.building) or 0
                        local isSubMaxed = (telem ~= nil and telem.isFullyMaxed == true and liveBuilding == 0)

                        if isSubMaxed and liveCash >= 25000 and (isManual or isCooldownReady("SweepSub_" .. subId)) then
                            local reserveSub = liveCash * Settings.ReservePct
                            local pullAmt = math.floor((liveCash - reserveSub - liveDebt) * 0.95)
                            if pullAmt >= 15000 then
                                local ok, _, movedAmt = exactTransferCash(subId, mainId, pullAmt)
                                if ok then
                                    setCooldown("SweepSub_" .. subId, 12)
                                    spendableMain = spendableMain + movedAmt
                                    if telem then
                                        telem.cash = math.max(0, liveCash - movedAmt)
                                    end
                                    local reasonTag = (Runtime.MainNeedsEmpireCash and Settings.AutoMegaproject) and "Empire" or "Overflow"
                                    pushLog(string.format("[%s MAXED] Tarik %s -> Main (%s)", tostring(comp.name or subId), formatMoney(movedAmt), reasonTag))
                                    task.wait(0.15)
                                end
                            end
                        end
                    end
                end
            end
        end

        if spendableMain < 2000 then
            if isManual then pushLog("Kirim Duit: Spendable cash Main terlalu kecil") end
            return sentCount
        end

        -- FASE B: Rescue Darurat + Non-Blocking Parallel Kickstart (35%) + 100% Overflow ke SEMUA Sub sekaligus
        local empireHold = (not isManual) and Runtime.MainNeedsEmpireCash and Settings.AutoMegaproject
        local worth = LogicHelper.getUnlockWorth(state)
        local highestFacTier = LogicHelper.getHighestUnlockedTier("factory", worth)

        local effFundPct
        if isManual then
            effFundPct = math.max(0.50, math.clamp(tonumber(Settings.SubFundPct) or 0.50, 0.05, 1.00))
        elseif mainMaxed and (mode == "MaxedOverflow" or mode == "Aggressive") then
            effFundPct = 1.00
        elseif (not mainMaxed) and mode == "MaxedOverflow" then
            effFundPct = 0.35
        else
            effFundPct = math.clamp(tonumber(Settings.SubFundPct) or 0.35, 0.05, 1.00)
        end
        local fundBudget = math.floor(spendableMain * effFundPct)

        local candidates = {}
        for _, comp in ipairs(grp.companies) do
            if type(comp) == "table" and comp.id and comp.isMain ~= true then
                local subId = tostring(comp.id)
                local subName = tostring(comp.name or subId)
                local telem = Runtime.SubTelemetry[subId]
                local hasFreshTelem = (telem ~= nil) and ((now - (telem.updatedAt or 0)) <= 120)

                local subCash = tonumber(comp.cash) or (telem and telem.cash) or 0
                local subDebt = tonumber(comp.debt) or (telem and telem.debt) or 0
                local subProfit = tonumber(comp.profit) or (telem and telem.profit) or 0
                local subUnits = tonumber(comp.units) or (telem and telem.totalUnits) or 0
                local subPenalty = (hasFreshTelem and telem.penalty) or 0
                local subMaxTier = (hasFreshTelem and telem.maxOwnedTier) or 0
                local subMaxed = (hasFreshTelem and telem.isFullyMaxed == true and (tonumber(comp.building) or 0) == 0)
                local subMaxOutNeed = (hasFreshTelem and tonumber(telem.estMaxOutCost)) or 0

                local badDebtEmergency = (subDebt > 0) and (not Settings.AutoTakeLoan or subProfit < 0)
                local prio = 0
                local need = 0
                local reason = ""

                if subCash < 0 or badDebtEmergency or subPenalty > 0 then
                    prio = 100
                    need = math.max(0, -subCash) + (badDebtEmergency and subDebt or 0) + math.max(30000, subPenalty * 2)
                    reason = "rescue anti-penalty"
                elseif not empireHold and not subMaxed then
                    if mode == "KeepHealthy" then
                        local minSafe = math.max(50000, getPairCostForTier(math.max(1, math.min(2, subMaxTier))))
                        if subCash < minSafe then
                            prio = 50
                            need = minSafe - subCash
                            reason = "modal kerja"
                        end
                    elseif mode == "MaxedOverflow" and mainMaxed then
                        local realCap = (subMaxOutNeed > 0)
                            and math.min(subMaxOutNeed, getPairCostForTier(highestFacTier) * 12)
                            or (getPairCostForTier(highestFacTier) * 6)
                        if realCap > subCash then
                            need = realCap - subCash
                            prio = 85 - math.min(40, subMaxTier * 5) - math.min(20, math.floor(subUnits / 4))
                            reason = "overflow mentok"
                        end
                    elseif mode == "MaxedOverflow" and not mainMaxed then
                        local kickTier = math.min(highestFacTier, math.max(3, subMaxTier + 1))
                        local targetKick = getPairCostForTier(kickTier) * 2.5
                        if subMaxOutNeed > 0 then
                            targetKick = math.min(targetKick, subMaxOutNeed)
                        end
                        if subCash < (targetKick * 0.80) and subCash < (spendableMain * 0.45) then
                            need = targetKick - subCash
                            prio = 65 - math.min(35, subMaxTier * 5) - math.min(15, math.floor(subUnits / 5))
                            reason = "kickstart T" .. tostring(kickTier)
                        end
                    else
                        local targetCost = 0
                        if hasFreshTelem and telem.savingCost and telem.savingCost > 0 then
                            targetCost = telem.savingCost * 3.0
                            reason = "boost T" .. tostring(telem.savingTier or (subMaxTier + 1))
                        else
                            local maxScanTier = (mode == "Aggressive")
                                and highestFacTier
                                or math.min(highestFacTier, math.max(3, subMaxTier + 1))
                            for t = maxScanTier, 1, -1 do
                                local pCost = getPairCostForTier(t)
                                if pCost > 0 and pCost <= (fundBudget + subCash) then
                                    targetCost = pCost * 2.0
                                    reason = "pair T" .. tostring(t)
                                    break
                                end
                            end
                            if targetCost <= 0 then
                                targetCost = getPairCostForTier(1) * 2.5
                                reason = "modal awal"
                            end
                        end

                        if subMaxOutNeed > 0 then
                            targetCost = math.min(targetCost, subMaxOutNeed)
                        end
                        if subCash < (targetCost * 0.90) then
                            need = targetCost - subCash
                            prio = 60 - math.min(40, subMaxTier * 5) - math.min(15, math.floor(subUnits / 5))
                        end
                    end
                end

                local minTransfer = (prio >= 100) and 2000 or 15000
                if need >= minTransfer then
                    table.insert(candidates, {
                        id = subId,
                        name = subName,
                        prio = prio,
                        need = need,
                        reason = reason,
                        subCash = subCash,
                    })
                end
            end
        end

        if #candidates == 0 then
            if isManual then pushLog("Semua subsidiari sudah mentok / cukup modal!") end
            return sentCount
        end

        table.sort(candidates, function(a, b)
            if a.prio ~= b.prio then return a.prio > b.prio end
            return a.subCash < b.subCash
        end)

        local remainingBudget = fundBudget
        local rescueBudget = spendableMain

        for i = 1, #candidates do
            local target = candidates[i]
            local isRescue = (target.prio >= 100)
            local pool = isRescue and rescueBudget or remainingBudget
            if pool >= (isRescue and 1000 or 15000) then
                local slotsLeft = (#candidates - i) + 1
                local fairShare = isRescue and target.need or math.max(15000, math.floor(pool / slotsLeft))
                local capAmt = (isManual or mainMaxed or isRescue) and target.need or math.min(target.need, fairShare)
                local sendAmt = math.floor(math.min(capAmt, pool))
                if sendAmt >= (isRescue and 1000 or 15000) then
                    local ok, errMsg, movedAmt = exactTransferCash(mainId, target.id, sendAmt)
                    if ok then
                        rescueBudget = math.max(0, rescueBudget - movedAmt)
                        remainingBudget = math.max(0, remainingBudget - movedAmt)
                        trackSpend(state, movedAmt, true)
                        sentCount = sentCount + 1
                        if Runtime.SubTelemetry[target.id] then
                            Runtime.SubTelemetry[target.id].cash = (Runtime.SubTelemetry[target.id].cash or 0) + movedAmt
                        end
                        pushLog(string.format("Kirim %s -> %s (%s)", formatMoney(movedAmt), target.name, target.reason))
                        task.wait(0.15)
                    else
                        setCooldown("AutoFundSub", 20)
                        if isManual and errMsg then
                            pushLog("Kirim Duit err: " .. tostring(errMsg))
                        end
                        break
                    end
                end
            end
        end

        return sentCount
    end

    function Auto.manualFundAllSubs()
        local st = Runtime.LatestState
        if type(st) ~= "table" or st.isSub == true then
            pushLog("Switch ke Main Company dulu untuk kirim duit ke Sub!")
            return
        end
        Auto.autoFundSubsidiaries(st, true)
    end

    function Auto.autoBuySubsidiary(state)
        if type(state) ~= "table" or state.isSub == true then return end
        local grp = state.group
        if type(grp) ~= "table" then return end

        local slots = tonumber(grp.slots) or 0
        local used = tonumber(grp.used) or 0
        if slots <= 0 or used >= slots then return end

        local spendable = getSpendableCash(state, true)
        if spendable <= 0 then return end
        if onCooldown("AutoBuySub", 5) then return end

        if Settings.SubBuyMode == "FoundOnly" then
            local ok, msg = Auto.tryFoundSubsidiary(state, spendable)
            if not ok then
                setCooldown("AutoBuySub", 15)
                if msg and not tostring(msg):find("Cash kurang") then
                    pushLog("FoundSub err: " .. tostring(msg))
                end
            end
            return
        end

        local acqBudgetCap = (Runtime.MainNeedsEmpireCash and Settings.AutoMegaproject) and (spendable * 0.40) or spendable
        local availAcq = getAvailableAcquisitions(state)
        for _, acq in ipairs(availAcq) do
            if acq.cost <= acqBudgetCap then
                local prevTime = Runtime.LastStateTime
                local ok, errMsg = safeInvoke("Acquire", tostring(acq.id))
                if ok == true then
                    trackSpend(state, acq.cost, true)
                    Runtime.SubCreatedAt[string.lower(tostring(acq.name))] = os.clock()
                    Runtime.Cooldowns["CycleSubs"] = 0
                    pushLog(string.format("Acquired Sub: %s (%s)", tostring(acq.name), formatMoney(acq.cost)))
                    waitForStateUpdate(prevTime, 0.55)
                    return
                else
                    setCooldown("AutoBuySub", 20)
                    if errMsg then pushLog("Acquire err: " .. tostring(errMsg)) end
                    return
                end
            end
        end

        if Settings.SubBuyMode == "AcquireAndFound" then
            local ok, msg = Auto.tryFoundSubsidiary(state, spendable)
            if not ok then
                setCooldown("AutoBuySub", 15)
                if msg and not tostring(msg):find("Cash kurang") then
                    pushLog("FoundSub err: " .. tostring(msg))
                end
            end
        end
    end

    function Auto.autoSellSubsidiary(state)
        if type(state) ~= "table" or state.isSub == true then return end
        local grp = state.group
        if type(grp) ~= "table" or type(grp.companies) ~= "table" then return end

        local subs = {}
        for _, comp in ipairs(grp.companies) do
            if type(comp) == "table" and comp.id and comp.isMain ~= true then
                if state.listed == nil or tostring(state.listed) ~= tostring(comp.id) then
                    table.insert(subs, {
                        id = tostring(comp.id),
                        name = tostring(comp.name or comp.id),
                        worth = tonumber(comp.netWorth) or 0,
                        profit = tonumber(comp.profit) or 0,
                        sale = tonumber(comp.sale) or ((tonumber(comp.netWorth) or 0) * (GameConfig.RESALE or 0.7)),
                    })
                end
            end
        end
        if #subs == 0 then return end
        if onCooldown("AutoSellSub", 15) then return end

        local now = os.clock()
        local curTick = tonumber(state.tick) or 0
        local targetToSell = nil
        local reason = nil

        if Settings.SubSellMode == "Losing" or Settings.SubSellMode == "Both" then
            local worstLoss = nil
            for _, sub in ipairs(subs) do
                if sub.profit < 0 then
                    if Runtime.SubLossLastTick[sub.id] ~= curTick then
                        Runtime.SubLossLastTick[sub.id] = curTick
                        Runtime.SubLossStreak[sub.id] = (Runtime.SubLossStreak[sub.id] or 0) + 1
                    end
                    local createdAt = Runtime.SubCreatedAt[string.lower(sub.name)] or 0
                    local pastGrace = (now - createdAt) >= 180
                    if pastGrace and (Runtime.SubLossStreak[sub.id] or 0) >= 6 then
                        if not worstLoss or sub.profit < worstLoss.profit then
                            worstLoss = sub
                        end
                    end
                else
                    Runtime.SubLossStreak[sub.id] = 0
                    Runtime.SubLossLastTick[sub.id] = curTick
                end
            end
            if worstLoss then
                targetToSell = worstLoss
                reason = "losing " .. formatMoney(worstLoss.profit) .. "/tick"
            end
        end

        if not targetToSell
            and (Settings.SubSellMode == "UpgradeSlot" or Settings.SubSellMode == "Both")
            and Settings.AutoBuySubs == true
            and Settings.SubBuyMode ~= "FoundOnly" then
            local slots = tonumber(grp.slots) or 0
            local used = tonumber(grp.used) or #subs
            if slots > 0 and used >= slots then
                table.sort(subs, function(a, b)
                    if a.worth ~= b.worth then return a.worth < b.worth end
                    return a.profit < b.profit
                end)
                local weakest = subs[1]
                local availAcq = getAvailableAcquisitions(state)
                local bestAcq = availAcq[1]
                if weakest and bestAcq then
                    local createdAt = Runtime.SubCreatedAt[string.lower(weakest.name)] or 0
                    if (now - createdAt) >= 120 then
                        local spendable = getSpendableCash(state, true)
                        local isMuchStronger = bestAcq.cost >= math.max(weakest.worth * 2.0, 1000000)
                        if isMuchStronger and (spendable + weakest.sale) >= bestAcq.cost then
                            targetToSell = weakest
                            reason = "upgrade slot -> " .. tostring(bestAcq.name)
                        end
                    end
                end
            end
        end

        if not targetToSell then return end

        local ok, errMsg, proceeds = safeInvoke("SellSubsidiary", tostring(targetToSell.id))
        if ok == true then
            Runtime.SubLossStreak[targetToSell.id] = nil
            Runtime.SubLossLastTick[targetToSell.id] = nil
            Runtime.SubTelemetry[targetToSell.id] = nil
            Runtime.LastGradualRepayTick[targetToSell.id] = nil
            Runtime.DebtHighWaterLimit[targetToSell.id] = nil
            Runtime.StockState[targetToSell.id] = nil
            local gotTxt = (tonumber(proceeds) and tonumber(proceeds) > 0) and (" · +" .. formatMoney(proceeds)) or ""
            pushLog(string.format("Sold Sub: %s (%s%s)", targetToSell.name, tostring(reason), gotTxt))
            Runtime.Cooldowns["AutoBuySub"] = 0
        else
            setCooldown("AutoSellSub", 30)
            if errMsg then pushLog("SellSub err: " .. tostring(errMsg)) end
        end
    end

    local function getCompanyScopedState(targetId, fallback)
        local cur = Runtime.LatestState
        if type(cur) == "table" and tostring(cur.companyId) == targetId then
            return cur
        end
        return fallback
    end

    local function waitForCompanyState(targetId)
        local waited = 0
        while Runtime.Alive and waited < 0.70 do
            local cur = Runtime.LatestState
            if type(cur) == "table" and tostring(cur.companyId) == targetId then
                return cur
            end
            task.wait(0.08)
            waited = waited + 0.08
        end
        local fetched = safeInvoke("GetState")
        if type(fetched) == "table" and tostring(fetched.companyId) == targetId then
            Runtime.LatestState = fetched
            Runtime.LastStateTime = os.clock()
            Runtime.LocalSpentCash = 0
            Runtime.LocalSpentCid = targetId
            if fetched.isSub ~= true then
                Runtime.LocalSpentMain = 0
            end
            return fetched
        end
        return nil
    end

    function Auto.cycleCompanies(state)
        local grp = state.group
        if type(grp) ~= "table" or type(grp.companies) ~= "table" or #grp.companies <= 1 then return end

        local anySubUnmaxed = false
        for _, comp in ipairs(grp.companies) do
            if type(comp) == "table" and comp.id and comp.isMain ~= true then
                local t = Runtime.SubTelemetry[tostring(comp.id)]
                if not t or not t.isFullyMaxed then
                    anySubUnmaxed = true
                    break
                end
            end
        end
        if onCooldown("CycleSubs", anySubUnmaxed and 6 or 14) then return end

        local originalId = tostring(grp.active or state.companyId or "")
        if originalId == "" then return end

        local mainId = originalId
        for _, comp in ipairs(grp.companies) do
            if type(comp) == "table" and comp.isMain == true and comp.id then
                mainId = tostring(comp.id)
                break
            end
        end

        if state.isSub ~= true then
            LogicHelper.buildCompanySnapshot(state)
        end

        if Settings.AutoStocks and Settings.SubAutoStocks then
            pcall(Stock.getMarketPrices, false)
        end

        Runtime.IsCyclingSubs = true
        pcall(function()
            for _, comp in ipairs(grp.companies) do
                if not Runtime.Alive or not Settings.AutoCycleSubs then break end
                if type(comp) == "table" and comp.id and tostring(comp.id) ~= originalId then
                    local targetId = tostring(comp.id)
                    local ok = safeInvoke("SwitchCompany", targetId)
                    if ok == true then
                        local subState = waitForCompanyState(targetId)
                        if type(subState) == "table" and tostring(subState.companyId) == targetId then
                            LogicHelper.recordSubTelemetry(subState)

                            if Settings.AutoRepayLoan then
                                pcall(Auto.repayLoan, subState)
                            elseif Settings.SmartGradualRepay then
                                pcall(Auto.smartGradualRepay, subState)
                            end
                            subState = getCompanyScopedState(targetId, subState)

                            if Settings.AutoTakeLoan and not Settings.AutoRepayLoan then
                                pcall(Auto.autoTakeLoan, subState)
                            end
                            subState = getCompanyScopedState(targetId, subState)

                            if Settings.AutoContracts then pcall(Auto.acceptContracts, subState) end
                            subState = getCompanyScopedState(targetId, subState)

                            if Settings.AutoPricing then pcall(Auto.optimizeStorePrices, subState) end
                            subState = getCompanyScopedState(targetId, subState)

                            if Settings.AutoStocks and Settings.SubAutoStocks then
                                pcall(Stock.runTrader, subState)
                            end
                            subState = getCompanyScopedState(targetId, subState)

                            if Settings.AutoBuild then pcall(Auto.autoBuild, subState) end
                            subState = getCompanyScopedState(targetId, subState)

                            if Settings.AutoUpgrade then pcall(Auto.upgradeUnits, subState) end
                            subState = getCompanyScopedState(targetId, subState)

                            local finalSnap = LogicHelper.buildCompanySnapshot(subState)
                            if finalSnap.isFullyMaxed and Settings.AutoFundSubs then
                                pcall(Auto.sweepMaxedSubCash, subState, mainId, finalSnap)
                            end

                            LogicHelper.recordSubTelemetry(getCompanyScopedState(targetId, subState))
                        end
                        task.wait(0.12)
                    end
                end
            end
        end)

        -- Guaranteed Return to Main Company (3x Retry + GetState Fallback)
        if Runtime.Alive then
            local returnId = (mainId ~= "") and mainId or originalId
            for _ = 1, 3 do
                local cur = Runtime.LatestState
                if type(cur) == "table" and tostring(cur.companyId) == returnId then
                    break
                end
                pcall(safeInvoke, "SwitchCompany", returnId)
                local backState = waitForCompanyState(returnId)
                if type(backState) == "table" and tostring(backState.companyId) == returnId then
                    break
                end
                task.wait(0.18)
            end
            local verified = safeInvoke("GetState")
            if type(verified) == "table" then
                Runtime.LatestState = verified
                Runtime.LastStateTime = os.clock()
                Runtime.LocalSpentCash = 0
                Runtime.LocalSpentCid = getCid(verified)
                if verified.isSub ~= true then
                    Runtime.LocalSpentMain = 0
                end
            end
        end
        Runtime.IsCyclingSubs = false

        if Runtime.Alive and type(Runtime.LatestState) == "table" and type(Runtime.OnStateRefreshed) == "function" then
            pcall(Runtime.OnStateRefreshed, Runtime.LatestState)
        end

        if Runtime.Alive and Settings.AutoFundSubs then
            local mainSt = getFreshState()
            if mainSt and mainSt.isSub ~= true then
                pcall(Auto.autoFundSubsidiaries, mainSt, false)
            end
        end
    end
end

-- ==========================================
-- === AKHIR PART 1 (TEMPEL PART 2 TEPAT DI BAWAH BARIS INI) ===
-- ==========================================
-- ==========================================
-- === MULAI PART 2 (TEMPEL TEPAT DI BAWAH PART 1) ===
-- ==========================================

-- ==========================================
-- CUSTOM LIGHTWEIGHT UI (ZERO IDLE LISTENER + RESIZABLE + HIGH-CONTRAST FONTS)
-- ==========================================
local function getGuiParent()
    if type(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and hui then return hui end
    end
    local okCore = pcall(function() return S.CoreGui.Name end)
    if okCore then return S.CoreGui end
    return LocalPlayer:WaitForChild("PlayerGui")
end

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

local function mk(className, props, parent)
    local inst = Instance.new(className)
    for k, v in pairs(props) do
        inst[k] = v
    end
    if parent then
        inst.Parent = parent
    end
    return inst
end

local function addCorner(parent, radius)
    return mk("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, parent)
end

local function addStroke(parent, color, thickness)
    return mk("UIStroke", { Color = color or Theme.Border, Thickness = thickness or 1 }, parent)
end

-- Tracker koneksi sementara saat drag/resize/slider (0 listener idle + 0 leak saat cleanup)
local ActiveDragConns = {}
local function trackTempConn(conn)
    if conn then
        ActiveDragConns[conn] = true
    end
    return conn
end
local function dropTempConn(conn)
    if conn then
        ActiveDragConns[conn] = nil
        pcall(function() conn:Disconnect() end)
    end
end

local ScreenGui = mk("ScreenGui", {
    Name = "CorporateHub_UI",
    ResetOnSpawn = false,
    DisplayOrder = 100,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, getGuiParent())

local DEFAULT_W, DEFAULT_H = 520, 440
local MIN_W, MIN_H = 400, 340
local MAX_W, MAX_H = 920, 760

local Main = mk("Frame", {
    Name = "Main",
    BackgroundColor3 = Theme.Bg,
    BorderSizePixel = 0,
    Active = true,
    ClipsDescendants = true,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(DEFAULT_W, DEFAULT_H),
}, ScreenGui)
addCorner(Main, 10)
addStroke(Main, Theme.Border, 1.2)

scheduleConfigSave = function()
    if Runtime.IsLoadingConfig or not Settings.SaveConfig then return end
    if Runtime.ConfigSavePending then return end
    Runtime.ConfigSavePending = true
    task.delay(0.8, function()
        Runtime.ConfigSavePending = false
        if Runtime.Alive and Settings.SaveConfig then
            ConfigMgr.save(Main, true)
        end
    end)
end

local MainScale = mk("UIScale", { Scale = 1 }, Main)
local function updateResponsiveScale()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    if vp.X < 2 or vp.Y < 2 then return end
    local curW = math.max(MIN_W, Main.Size.X.Offset)
    local curH = math.max(MIN_H, Main.Size.Y.Offset)
    local sx = (vp.X - 24) / curW
    local sy = (vp.Y - 24) / curH
    MainScale.Scale = math.clamp(math.min(1, sx, sy), 0.65, 1)
end

local vpConn = nil
local function bindCameraViewport()
    if vpConn then
        pcall(function() vpConn:Disconnect() end)
        vpConn = nil
    end
    local cam = workspace.CurrentCamera
    if cam then
        vpConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveScale)
    end
    updateResponsiveScale()
end
bindCameraViewport()
addConn(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCameraViewport))

-- On-demand drag (0 global listener aktif saat tidak di-drag)
local function makeDraggable(handle, target, scaleObj)
    local moveConn, endConn, stateConn = nil, nil, nil

    local function stopDrag()
        dropTempConn(moveConn); moveConn = nil
        dropTempConn(endConn); endConn = nil
        dropTempConn(stateConn); stateConn = nil
    end

    addConn(handle.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        stopDrag()
        local dragStart = input.Position
        local startPos = target.Position
        local activeTouch = (input.UserInputType == Enum.UserInputType.Touch) and input or nil

        moveConn = trackTempConn(S.UserInputService.InputChanged:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseMovement
                or (activeTouch and inp == activeTouch) then
                local sc = (scaleObj and scaleObj.Scale > 0.1) and scaleObj.Scale or 1
                local delta = (inp.Position - dragStart) / sc
                target.Position = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + delta.X,
                    startPos.Y.Scale, startPos.Y.Offset + delta.Y
                )
            end
        end))

        endConn = trackTempConn(S.UserInputService.InputEnded:Connect(function(inp)
            if inp == input or inp.UserInputType == Enum.UserInputType.MouseButton1 then
                stopDrag()
            end
        end))

        stateConn = trackTempConn(input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                stopDrag()
            end
        end))
    end))
end

-- Bottom-Right Resize Grip (On-demand PC & Touch, 0 idle listener)
do
    local ResizeHandle = mk("TextButton", {
        Name = "ResizeHandle",
        AutoButtonColor = false,
        BackgroundColor3 = Theme.Header,
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        ZIndex = 25,
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -2, 1, -2),
        Size = UDim2.fromOffset(22, 22),
        Font = Enum.Font.GothamBold,
        Text = "◢",
        TextColor3 = Theme.Gold,
        TextSize = 13,
    }, Main)
    addCorner(ResizeHandle, 5)
    addStroke(ResizeHandle, Theme.Border, 1)

    local resizing = false
    local moveConn, endConn, stateConn = nil, nil, nil

    local function stopResize(saveNow)
        if not resizing then return end
        resizing = false
        dropTempConn(moveConn); moveConn = nil
        dropTempConn(endConn); endConn = nil
        dropTempConn(stateConn); stateConn = nil
        if ResizeHandle.Parent then
            ResizeHandle.BackgroundTransparency = 0.25
            ResizeHandle.TextColor3 = Theme.Gold
        end
        if saveNow then
            scheduleConfigSave()
        end
    end

    addConn(ResizeHandle.MouseEnter:Connect(function()
        ResizeHandle.BackgroundTransparency = 0
        ResizeHandle.TextColor3 = Theme.Text
    end))
    addConn(ResizeHandle.MouseLeave:Connect(function()
        if not resizing then
            ResizeHandle.BackgroundTransparency = 0.25
            ResizeHandle.TextColor3 = Theme.Gold
        end
    end))

    addConn(ResizeHandle.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        stopResize(false)
        resizing = true
        local startMouse = input.Position
        local startSize = Main.Size
        local startPos = Main.Position
        local activeTouch = (input.UserInputType == Enum.UserInputType.Touch) and input or nil

        ResizeHandle.BackgroundTransparency = 0
        ResizeHandle.TextColor3 = Theme.Green

        moveConn = trackTempConn(S.UserInputService.InputChanged:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseMovement
                or (activeTouch and inp == activeTouch) then
                local sc = (MainScale.Scale > 0.1) and MainScale.Scale or 1
                local cam = workspace.CurrentCamera
                local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
                local vpMaxW = math.max(MIN_W, math.floor((vp.X - 24) / sc))
                local vpMaxH = math.max(MIN_H, math.floor((vp.Y - 24) / sc))

                local deltaX = (inp.Position.X - startMouse.X) / sc
                local deltaY = (inp.Position.Y - startMouse.Y) / sc

                local newW = math.clamp(math.floor(startSize.X.Offset + deltaX), MIN_W, math.min(MAX_W, vpMaxW))
                local newH = math.clamp(math.floor(startSize.Y.Offset + deltaY), MIN_H, math.min(MAX_H, vpMaxH))

                local diffW = newW - startSize.X.Offset
                local diffH = newH - startSize.Y.Offset

                Main.Size = UDim2.fromOffset(newW, newH)
                Main.Position = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + (diffW * 0.5),
                    startPos.Y.Scale, startPos.Y.Offset + (diffH * 0.5)
                )
            end
        end))

        endConn = trackTempConn(S.UserInputService.InputEnded:Connect(function(inp)
            if inp == input or inp.UserInputType == Enum.UserInputType.MouseButton1 then
                stopResize(true)
            end
        end))

        stateConn = trackTempConn(input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                stopResize(true)
            end
        end))
    end))
end

local CloseBtn
do
    local FloatBtn = mk("TextButton", {
        Name = "FloatToggle",
        Visible = false,
        AutoButtonColor = true,
        BackgroundColor3 = Theme.Header,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 16, 0.5, -20),
        Size = UDim2.fromOffset(106, 40),
        Font = Enum.Font.GothamBold,
        Text = "CORP HUB",
        TextColor3 = Theme.Green,
        TextSize = 14,
    }, ScreenGui)
    addCorner(FloatBtn, 8)
    addStroke(FloatBtn, Theme.Green, 1.5)
    makeDraggable(FloatBtn, FloatBtn, nil)

    local TopBar = mk("Frame", {
        Name = "TopBar",
        BackgroundColor3 = Theme.Header,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 42),
    }, Main)
    addCorner(TopBar, 10)
    mk("Frame", {
        BackgroundColor3 = Theme.Header,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 1, -8),
        Size = UDim2.new(1, 0, 0, 8),
    }, TopBar)
    makeDraggable(TopBar, Main, MainScale)

    UI.StatusDot = mk("Frame", {
        BackgroundColor3 = Theme.Green,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 14, 0.5, 0),
        Size = UDim2.fromOffset(10, 10),
    }, TopBar)
    addCorner(UI.StatusDot, 5)

    mk("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(32, 0),
        Size = UDim2.new(1, -116, 1, 0),
        Font = Enum.Font.GothamBold,
        Text = "CORPORATE HUB  |  Business Empire",
        TextColor3 = Theme.Text,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, TopBar)

    local MinBtn = mk("TextButton", {
        BackgroundColor3 = Theme.Card,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -44, 0.5, 0),
        Size = UDim2.fromOffset(28, 28),
        Font = Enum.Font.GothamBold,
        Text = "-",
        TextColor3 = Theme.Text,
        TextSize = 18,
    }, TopBar)
    addCorner(MinBtn, 6)

    CloseBtn = mk("TextButton", {
        BackgroundColor3 = Theme.Red,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(28, 28),
        Font = Enum.Font.GothamBold,
        Text = "X",
        TextColor3 = Theme.Text,
        TextSize = 14,
    }, TopBar)
    addCorner(CloseBtn, 6)

    addConn(MinBtn.Activated:Connect(function()
        Main.Visible = false
        FloatBtn.Visible = true
    end))

    addConn(FloatBtn.Activated:Connect(function()
        FloatBtn.Visible = false
        Main.Visible = true
    end))
end

do
    local StatsBar = mk("Frame", {
        BackgroundColor3 = Theme.Card,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(10, 48),
        Size = UDim2.new(1, -20, 0, 50),
    }, Main)
    addCorner(StatsBar, 8)
    addStroke(StatsBar, Theme.Border, 1)
    mk("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
    }, StatsBar)

    local function makeStatCell(title)
        local f = mk("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0.25, 0, 1, 0),
        }, StatsBar)
        mk("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(4, 5),
            Size = UDim2.new(1, -8, 0, 16),
            Font = Enum.Font.GothamBold,
            Text = title,
            TextColor3 = Theme.Muted,
            TextSize = 11,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, f)
        return mk("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(4, 22),
            Size = UDim2.new(1, -8, 0, 22),
            Font = Enum.Font.GothamBold,
            Text = "--",
            TextColor3 = Theme.Text,
            TextSize = 15,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, f)
    end

    UI.CashLabel = makeStatCell("CASH")
    UI.WorthLabel = makeStatCell("WORTH")
    UI.ProfitLabel = makeStatCell("PROFIT / TICK")
    UI.TickLabel = makeStatCell("NEXT TICK")
end

local TabBar = mk("Frame", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(10, 104),
    Size = UDim2.new(1, -20, 0, 34),
}, Main)
mk("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 6),
}, TabBar)

local PagesHost = mk("Frame", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(10, 144),
    Size = UDim2.new(1, -20, 1, -156),
}, Main)

local TabButtons = {}
local TabPages = {}
local UIControls = {}

local function selectTab(tabName)
    for name, page in pairs(TabPages) do
        page.Visible = (name == tabName)
    end
    for name, btn in pairs(TabButtons) do
        local active = (name == tabName)
        btn.BackgroundColor3 = active and Theme.Accent or Theme.Card
        btn.TextColor3 = active and Theme.Text or Theme.SubText
    end
end

local function createTab(name)
    local btn = mk("TextButton", {
        AutoButtonColor = false,
        BackgroundColor3 = Theme.Card,
        BorderSizePixel = 0,
        Size = UDim2.new(0.2, -4.8, 1, 0),
        Font = Enum.Font.GothamBold,
        Text = name,
        TextColor3 = Theme.SubText,
        TextSize = 13,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, TabBar)
    addCorner(btn, 7)

    local page = mk("ScrollingFrame", {
        Name = name,
        Visible = false,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = Theme.Border,
        ScrollingDirection = Enum.ScrollingDirection.Y,
    }, PagesHost)
    mk("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 7),
    }, page)
    mk("UIPadding", { PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 24) }, page)

    TabButtons[name] = btn
    TabPages[name] = page
    addConn(btn.Activated:Connect(function()
        selectTab(name)
    end))
    return page
end

local function addToggle(parent, label, initial, callback, settingKey)
    local state = initial == true
    local row = mk("TextButton", {
        AutoButtonColor = false,
        BackgroundColor3 = Theme.Card,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 38),
        Text = "",
    }, parent)
    addCorner(row, 7)
    addStroke(row, Theme.Border, 1)

    mk("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(1, -78, 1, 0),
        Font = Enum.Font.GothamMedium,
        Text = label,
        TextColor3 = Theme.Text,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)

    local pill = mk("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(50, 24),
        BackgroundColor3 = state and Theme.Green or Theme.Border,
        BorderSizePixel = 0,
    }, row)
    addCorner(pill, 12)

    local pillTxt = mk("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Font = Enum.Font.GothamBold,
        Text = state and "ON" or "OFF",
        TextColor3 = Theme.Text,
        TextSize = 12,
    }, pill)

    local function setState(newVal, triggerCb)
        local boolVal = newVal == true
        local changed = (state ~= boolVal)
        state = boolVal
        pill.BackgroundColor3 = state and Theme.Green or Theme.Border
        pillTxt.Text = state and "ON" or "OFF"
        if settingKey then
            Settings[settingKey] = state
        end
        if triggerCb ~= false and callback and changed then
            task.spawn(callback, state)
        end
        if changed then
            scheduleConfigSave()
        end
    end

    addConn(row.Activated:Connect(function()
        setState(not state, true)
    end))

    if settingKey then
        UIControls[settingKey] = { set = setState }
    end
    return row
end

local function addChecklist(parent, title, subtitle, initial, callback, settingKey)
    local checked = initial == true
    local row = mk("TextButton", {
        AutoButtonColor = false,
        BackgroundColor3 = Theme.CardDark,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 48),
        Text = "",
    }, parent)
    addCorner(row, 7)
    local rowStroke = addStroke(row, checked and Theme.Green or Theme.Border, 1)

    local box = mk("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 12, 0.5, 0),
        Size = UDim2.fromOffset(24, 24),
        BackgroundColor3 = checked and Theme.Green or Theme.Bg,
        BorderSizePixel = 0,
    }, row)
    addCorner(box, 6)
    local boxStroke = addStroke(box, checked and Theme.Green or Theme.Border, 1.5)

    local checkLbl = mk("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Font = Enum.Font.GothamBold,
        Text = checked and "✓" or "",
        TextColor3 = Theme.Text,
        TextSize = 16,
    }, box)

    mk("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(46, 5),
        Size = UDim2.new(1, -56, 0, 18),
        Font = Enum.Font.GothamBold,
        Text = title,
        TextColor3 = Theme.Text,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)

    mk("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(46, 24),
        Size = UDim2.new(1, -56, 0, 16),
        Font = Enum.Font.GothamMedium,
        Text = subtitle,
        TextColor3 = Theme.Muted,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)

    local function setChecked(newVal, triggerCb)
        local boolVal = newVal == true
        local changed = (checked ~= boolVal)
        checked = boolVal
        box.BackgroundColor3 = checked and Theme.Green or Theme.Bg
        boxStroke.Color = checked and Theme.Green or Theme.Border
        rowStroke.Color = checked and Theme.Green or Theme.Border
        checkLbl.Text = checked and "✓" or ""
        if settingKey then
            Settings[settingKey] = checked
        end
        if triggerCb ~= false and callback and changed then
            task.spawn(callback, checked)
        end
        if changed then
            scheduleConfigSave()
        end
    end

    addConn(row.Activated:Connect(function()
        setChecked(not checked, true)
    end))

    if settingKey then
        UIControls[settingKey] = { set = setChecked }
    end
    return row
end

local function addButton(parent, label, color, callback)
    local btn = mk("TextButton", {
        AutoButtonColor = true,
        BackgroundColor3 = color or Theme.Accent,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 38),
        Font = Enum.Font.GothamBold,
        Text = label,
        TextColor3 = Theme.Text,
        TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, parent)
    addCorner(btn, 7)
    addConn(btn.Activated:Connect(function()
        if callback then task.spawn(callback) end
    end))
    return btn
end

local function addCycle(parent, label, options, defaultIdx, callback, settingKey)
    local idx = defaultIdx or 1
    local row = mk("TextButton", {
        AutoButtonColor = false,
        BackgroundColor3 = Theme.Card,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 38),
        Text = "",
    }, parent)
    addCorner(row, 7)
    addStroke(row, Theme.Border, 1)

    mk("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(0.52, -12, 1, 0),
        Font = Enum.Font.GothamMedium,
        Text = label,
        TextColor3 = Theme.Text,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)

    local valLbl = mk("TextLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -12, 0, 0),
        Size = UDim2.new(0.48, -12, 1, 0),
        Font = Enum.Font.GothamBold,
        Text = tostring(options[idx].label),
        TextColor3 = Theme.Gold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)

    local function setValue(targetVal, triggerCb)
        for i, opt in ipairs(options) do
            local isMatch = (opt.value == targetVal)
                or (type(opt.value) == "number" and type(targetVal) == "number" and math.abs(opt.value - targetVal) < 1e-4)
            if isMatch then
                local changed = (idx ~= i)
                idx = i
                valLbl.Text = tostring(opt.label)
                if settingKey then
                    Settings[settingKey] = opt.value
                end
                if triggerCb ~= false and callback and changed then
                    task.spawn(callback, opt.value, idx)
                end
                if changed then
                    scheduleConfigSave()
                end
                return true
            end
        end
        return false
    end

    addConn(row.Activated:Connect(function()
        idx = (idx % #options) + 1
        local opt = options[idx]
        valLbl.Text = tostring(opt.label)
        if settingKey then
            Settings[settingKey] = opt.value
        end
        if callback then
            task.spawn(callback, opt.value, idx)
        end
        scheduleConfigSave()
    end))

    if settingKey then
        UIControls[settingKey] = { set = setValue }
    end
    return row, valLbl
end

-- Fix #7: Text Input Card dengan Live Update (Mobile/Emulator Safe + Debounced Save, Log hanya saat FocusLost)
local function addTextInput(parent, label, placeholder, initial, onLiveChange, onCommit, settingKey)
    local current = tostring(initial or "")
    local lastCommitted = current
    local programmatic = false

    local card = mk("Frame", {
        BackgroundColor3 = Theme.Card,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 68),
    }, parent)
    addCorner(card, 7)
    addStroke(card, Theme.Border, 1)

    mk("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 6),
        Size = UDim2.new(1, -24, 0, 16),
        Font = Enum.Font.GothamBold,
        Text = label,
        TextColor3 = Theme.Text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, card)

    local boxWrap = mk("Frame", {
        BackgroundColor3 = Theme.Bg,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(10, 26),
        Size = UDim2.new(1, -20, 0, 34),
    }, card)
    addCorner(boxWrap, 6)
    local boxStroke = addStroke(boxWrap, Theme.Border, 1)

    local box = mk("TextBox", {
        BackgroundTransparency = 1,
        ClearTextOnFocus = false,
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(1, -20, 1, 0),
        Font = Enum.Font.GothamMedium,
        Text = current,
        PlaceholderText = placeholder or "",
        PlaceholderColor3 = Theme.Muted,
        TextColor3 = Theme.Text,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, boxWrap)

    local function applyValue(newVal, triggerCb, syncBox)
        local strVal = tostring(newVal or "")
        local changed = (current ~= strVal)
        current = strVal
        if syncBox then
            programmatic = true
            box.Text = strVal
            programmatic = false
        end
        if settingKey then
            Settings[settingKey] = strVal
        end
        if triggerCb ~= false and onLiveChange and changed then
            task.spawn(onLiveChange, strVal)
        end
        if changed then
            scheduleConfigSave()
        end
    end

    local function setFromExternal(newVal, triggerCb)
        lastCommitted = tostring(newVal or "")
        applyValue(newVal, triggerCb, true)
    end

    addConn(box:GetPropertyChangedSignal("Text"):Connect(function()
        if programmatic then return end
        applyValue(box.Text, true, false)
    end))

    addConn(box.Focused:Connect(function()
        boxStroke.Color = Theme.Accent
    end))

    addConn(box.FocusLost:Connect(function()
        boxStroke.Color = Theme.Border
        if not programmatic then
            local val = tostring(box.Text or "")
            applyValue(val, true, false)
            if val ~= lastCommitted then
                lastCommitted = val
                if onCommit then
                    task.spawn(onCommit, val)
                end
            end
        end
    end))

    if settingKey then
        UIControls[settingKey] = { set = setFromExternal }
    end
    return card, box
end

-- On-Demand Responsive Slider (0 Idle Global Listeners + Auto Scroll-Lock + PC & Touch)
local function addSlider(parent, label, minVal, maxVal, step, initial, formatFn, accentColor, callback, settingKey)
    local fillColor = accentColor or Theme.Accent
    local span = math.max(1e-6, maxVal - minVal)
    local scrollParent = parent:IsA("ScrollingFrame") and parent or parent:FindFirstAncestorOfClass("ScrollingFrame")

    local function snapVal(v)
        local n = tonumber(v) or minVal
        n = math.clamp(n, minVal, maxVal)
        if step and step > 0 then
            n = minVal + (math.floor(((n - minVal) / step) + 0.5) * step)
        end
        n = math.clamp(n, minVal, maxVal)
        return math.floor((n * 10000) + 0.5) / 10000
    end

    local current = snapVal(initial)

    local card = mk("Frame", {
        BackgroundColor3 = Theme.Card,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 56),
    }, parent)
    addCorner(card, 7)
    addStroke(card, Theme.Border, 1)

    mk("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 5),
        Size = UDim2.new(0.66, -12, 0, 18),
        Font = Enum.Font.GothamMedium,
        Text = label,
        TextColor3 = Theme.Text,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, card)

    local valLbl = mk("TextLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -12, 0, 5),
        Size = UDim2.new(0.34, -12, 0, 18),
        Font = Enum.Font.GothamBold,
        Text = formatFn and formatFn(current) or tostring(current),
        TextColor3 = Theme.Gold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, card)

    local hitArea = mk("TextButton", {
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        Text = "",
        Position = UDim2.fromOffset(12, 26),
        Size = UDim2.new(1, -24, 0, 24),
    }, card)

    local track = mk("Frame", {
        BackgroundColor3 = Theme.Bg,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.fromScale(0, 0.5),
        Size = UDim2.new(1, 0, 0, 8),
    }, hitArea)
    addCorner(track, 4)
    addStroke(track, Theme.Border, 1)

    local initAlpha = math.clamp((current - minVal) / span, 0, 1)

    local fill = mk("Frame", {
        BackgroundColor3 = fillColor,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(initAlpha, 1),
    }, track)
    addCorner(fill, 4)

    local knob = mk("Frame", {
        BackgroundColor3 = Theme.Text,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(initAlpha, 0.5),
        Size = UDim2.fromOffset(16, 16),
        ZIndex = 4,
    }, track)
    addCorner(knob, 8)
    addStroke(knob, fillColor, 2)

    local function setValue(newVal, triggerCb)
        local snapped = snapVal(newVal)
        local changed = math.abs(current - snapped) > 1e-6
        current = snapped
        local alpha = math.clamp((current - minVal) / span, 0, 1)
        fill.Size = UDim2.fromScale(alpha, 1)
        knob.Position = UDim2.fromScale(alpha, 0.5)
        valLbl.Text = formatFn and formatFn(current) or tostring(current)
        if settingKey then
            Settings[settingKey] = current
        end
        if triggerCb ~= false and callback and changed then
            task.spawn(callback, current)
        end
        if changed then
            scheduleConfigSave()
        end
    end

    local function updateFromX(screenX)
        local trackW = track.AbsoluteSize.X
        if trackW <= 1 then return end
        local alpha = math.clamp((screenX - track.AbsolutePosition.X) / trackW, 0, 1)
        setValue(minVal + (alpha * span), true)
    end

    local moveConn, endConn, stateConn = nil, nil, nil
    local function stopDrag()
        dropTempConn(moveConn); moveConn = nil
        dropTempConn(endConn); endConn = nil
        dropTempConn(stateConn); stateConn = nil
        if knob.Parent then
            knob.Size = UDim2.fromOffset(16, 16)
        end
        if scrollParent and scrollParent.Parent then
            scrollParent.ScrollingEnabled = true
        end
    end

    addConn(hitArea.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        stopDrag()
        local activeTouch = (input.UserInputType == Enum.UserInputType.Touch) and input or nil
        knob.Size = UDim2.fromOffset(18, 18)
        if scrollParent and scrollParent.Parent then
            scrollParent.ScrollingEnabled = false
        end
        updateFromX(input.Position.X)

        moveConn = trackTempConn(S.UserInputService.InputChanged:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseMovement
                or (activeTouch and inp == activeTouch) then
                updateFromX(inp.Position.X)
            end
        end))

        endConn = trackTempConn(S.UserInputService.InputEnded:Connect(function(inp)
            if inp == input or inp.UserInputType == Enum.UserInputType.MouseButton1 then
                stopDrag()
            end
        end))

        stateConn = trackTempConn(input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                stopDrag()
            end
        end))
    end))

    if settingKey then
        UIControls[settingKey] = { set = setValue }
    end
    return card
end

-- Forward declarations for live UI refreshers
local refreshDirectorMoodUI
local refreshProjectionUI

-- ==========================================
-- 6 PRESET FINAL:
-- 1-3: ONE-SHOT NPC SWING (ZERO DCA, 1x BELI DISKON <= 90% -> HOLD -> JUAL ALL +5%)
-- 4-6: NON-SAHAM (100% FOKUS EKSPANSI FISIK & MEGAPROJECTS)
-- (Catatan: Preset tidak menimpa setting Proxy Whitelist / AutoBuyProxy akunmu!)
-- ==========================================
local Presets = {
    {
        name = "Preset 1: Fast Legacy + IPO (Swing 5%)",
        short = "Utang 100% + IPO 50% ($1M) + Paralel Sub (HQ ME 15%) + Mood 4 Director + NPC One-Shot Swing (+5%) + Auto SellEmpire.",
        desc = "Panen Legacy Point tercepat dengan modal instan IPO & One-Shot Swing saham NPC (tanpa DCA)! Buka/akuisisi Subsidiari paralel begitu slot terbuka (HQ ME pajak 15%), tarik Utang Bank 100% (+ cicil berkala), GoPublic 50% di $1M, jaga mood 3->4 Director (VH, MC, AO + SL) di 80%+, transfer 2 arah Main <-> Sub (Kickstart 20% -> 100% Overflow), 1x beli saham NPC diskon <= 90% lalu jual All >= +5%, dan begitu legacy.canSell == true langsung Auto SellEmpire().",
        values = {
            ReservePct = 0,
            LoopDelay = 1.5,
            AutoDailyGoals = true,
            AutoFreeRewards = true,
            AutoAds = false,
            AutoCloseAd = true,
            AutoBuild = true,
            AutoBuildMode = "Smart",
            AutoReplaceOld = true,
            AutoUpgrade = true,
            AutoContracts = true,
            SubContractMode = "SafeSurplus",
            AutoResearch = true,
            AutoMegaproject = true,
            AutoIPO = true,
            IPOFloatPct = 0.50,
            AutoSellEmpire = true,
            AutoSellEmpireMode = "Fast1",
            AutoBoardroom = true,
            KeepDirectorMood = true,
            DirectorMoodTarget = 80,
            AutoRepayLoan = false,
            AutoTakeLoan = true,
            LoanTargetPct = 1.00,
            SmartGradualRepay = true,
            GradualRepayPct = 0.20,
            GradualRepayEveryTicks = 8,
            AutoCycleSubs = true,
            AutoFundSubs = true,
            SubFundMode = "MaxedOverflow",
            SubFundPct = 1.00,
            AutoBuySubs = true,
            SubBuyMode = "AcquireAndFound",
            AutoSellSubs = false,
            AutoPricing = true,
            PriceMode = "Auto",
            AutoStocks = true,
            SubAutoStocks = true,
            StockAllocPct = 0.20,
            StockBuyDipPct = 0.90,
            StockSellMinProfitPct = 0.05,
            AntiAFK = true,
            UltraFPS = false,
            LowMotion = false,
        },
    },
    {
        name = "Preset 2: Fast Legacy Privat (Swing 5%)",
        short = "Utang 100% + Privat (No IPO) + Paralel Sub (HQ ME 15%) + Mood 3 Director + NPC One-Shot Swing (+5%) + Auto SellEmpire.",
        desc = "Panen Legacy Point 100% Privat tanpa bagi dividen + One-Shot Swing saham NPC (tanpa DCA)! Buka/akuisisi Subsidiari paralel begitu slot terbuka (HQ ME pajak 15%), tarik Utang Bank 100% (+ cicil berkala), jaga mood 3 Director (VH, MC, AO) di 80%+, transfer 2 arah Main <-> Sub (Kickstart 20% -> 100% Overflow), 1x beli saham NPC diskon <= 90% lalu jual All >= +5%, dan begitu legacy.canSell == true langsung Auto SellEmpire().",
        values = {
            ReservePct = 0,
            LoopDelay = 1.5,
            AutoDailyGoals = true,
            AutoFreeRewards = true,
            AutoAds = false,
            AutoCloseAd = true,
            AutoBuild = true,
            AutoBuildMode = "Smart",
            AutoReplaceOld = true,
            AutoUpgrade = true,
            AutoContracts = true,
            SubContractMode = "SafeSurplus",
            AutoResearch = true,
            AutoMegaproject = true,
            AutoIPO = false,
            IPOFloatPct = 0.50,
            AutoSellEmpire = true,
            AutoSellEmpireMode = "Fast1",
            AutoBoardroom = true,
            KeepDirectorMood = true,
            DirectorMoodTarget = 80,
            AutoRepayLoan = false,
            AutoTakeLoan = true,
            LoanTargetPct = 1.00,
            SmartGradualRepay = true,
            GradualRepayPct = 0.20,
            GradualRepayEveryTicks = 8,
            AutoCycleSubs = true,
            AutoFundSubs = true,
            SubFundMode = "MaxedOverflow",
            SubFundPct = 1.00,
            AutoBuySubs = true,
            SubBuyMode = "AcquireAndFound",
            AutoSellSubs = false,
            AutoPricing = true,
            PriceMode = "Auto",
            AutoStocks = true,
            SubAutoStocks = true,
            StockAllocPct = 0.20,
            StockBuyDipPct = 0.90,
            StockSellMinProfitPct = 0.05,
            AntiAFK = true,
            UltraFPS = false,
            LowMotion = false,
        },
    },
    {
        name = "Preset 3: Endgame Max 24/24 (Swing 5%)",
        short = "Privat + Penuhin Main & semua Sub T6 Lvl 5 + Funnel kas buat 24/24 Megaprojects + One-Shot Swing (+5%) + No Auto Sell.",
        desc = "Khusus push endgame mentok 100% sampai 24/24 Megaprojects + side-income One-Shot Swing NPC (tanpa DCA)! Cocok juga untuk akun Privat pemborong 4 saham proxy (saham proxy 100% aman dari auto-sell). Jaga mood 3 Director (80%+), paralel 4-6 Sub HQ ME (15% pajak), funnel overflow ke Main, dan AutoSellEmpire DIMATIKAN agar kamu jual sendiri kapan pun mau.",
        values = {
            ReservePct = 0,
            LoopDelay = 1.5,
            AutoDailyGoals = true,
            AutoFreeRewards = true,
            AutoAds = false,
            AutoCloseAd = true,
            AutoBuild = true,
            AutoBuildMode = "Smart",
            AutoReplaceOld = true,
            AutoUpgrade = true,
            AutoContracts = true,
            SubContractMode = "SafeSurplus",
            AutoResearch = true,
            AutoMegaproject = true,
            AutoIPO = false,
            IPOFloatPct = 0.50,
            AutoSellEmpire = false,
            AutoSellEmpireMode = "Max24",
            AutoBoardroom = true,
            KeepDirectorMood = true,
            DirectorMoodTarget = 80,
            AutoRepayLoan = false,
            AutoTakeLoan = true,
            LoanTargetPct = 1.00,
            SmartGradualRepay = true,
            GradualRepayPct = 0.20,
            GradualRepayEveryTicks = 8,
            AutoCycleSubs = true,
            AutoFundSubs = true,
            SubFundMode = "MaxedOverflow",
            SubFundPct = 1.00,
            AutoBuySubs = true,
            SubBuyMode = "AcquireAndFound",
            AutoSellSubs = false,
            AutoPricing = true,
            PriceMode = "Auto",
            AutoStocks = true,
            SubAutoStocks = true,
            StockAllocPct = 0.20,
            StockBuyDipPct = 0.90,
            StockSellMinProfitPct = 0.05,
            AntiAFK = true,
            UltraFPS = false,
            LowMotion = false,
        },
    },
    {
        name = "Preset 4: Fast Legacy + IPO (Non-Saham)",
        short = "100% Bisnis Fisik (Saham NPC OFF) + Utang 100% + IPO 50% ($1M) + Paralel Sub (HQ ME 15%) + Mood 4 Director + Auto SellEmpire.",
        desc = "Versi murni Non-Saham dari Preset 1! 100% kas fokus ke bangun/upgrade bisnis fisik tanpa alokasi saham NPC (cycle subsidiari lebih cepat). Langsung buka/akuisisi Subsidiari paralel (HQ ME 15% pajak), tarik Utang Bank 100% (+ cicil berkala), GoPublic 50% di $1M, jaga mood 3->4 Director (VH, MC, AO + SL) di 80%+, transfer 2 arah Main <-> Sub, dan langsung Auto SellEmpire() di +1 Legacy Point.",
        values = {
            ReservePct = 0,
            LoopDelay = 1.5,
            AutoDailyGoals = true,
            AutoFreeRewards = true,
            AutoAds = false,
            AutoCloseAd = true,
            AutoBuild = true,
            AutoBuildMode = "Smart",
            AutoReplaceOld = true,
            AutoUpgrade = true,
            AutoContracts = true,
            SubContractMode = "SafeSurplus",
            AutoResearch = true,
            AutoMegaproject = true,
            AutoIPO = true,
            IPOFloatPct = 0.50,
            AutoSellEmpire = true,
            AutoSellEmpireMode = "Fast1",
            AutoBoardroom = true,
            KeepDirectorMood = true,
            DirectorMoodTarget = 80,
            AutoRepayLoan = false,
            AutoTakeLoan = true,
            LoanTargetPct = 1.00,
            SmartGradualRepay = true,
            GradualRepayPct = 0.20,
            GradualRepayEveryTicks = 8,
            AutoCycleSubs = true,
            AutoFundSubs = true,
            SubFundMode = "MaxedOverflow",
            SubFundPct = 1.00,
            AutoBuySubs = true,
            SubBuyMode = "AcquireAndFound",
            AutoSellSubs = false,
            AutoPricing = true,
            PriceMode = "Auto",
            AutoStocks = false,
            SubAutoStocks = false,
            StockAllocPct = 0.20,
            StockBuyDipPct = 0.90,
            StockSellMinProfitPct = 0.05,
            AntiAFK = true,
            UltraFPS = false,
            LowMotion = false,
        },
    },
    {
        name = "Preset 5: Fast Legacy Privat (Non-Saham)",
        short = "100% Bisnis Fisik (Saham NPC OFF) + Utang 100% + Privat (No IPO) + Paralel Sub (HQ ME 15%) + Mood 3 Director + Auto SellEmpire.",
        desc = "Versi murni Non-Saham dari Preset 2! 100% kas fokus ekspansi fisik & 100% Privat tanpa bagi dividen (cycle subsidiari lebih cepat). Langsung buka/akuisisi Subsidiari paralel (HQ ME 15% pajak), tarik Utang Bank 100% (+ cicil berkala), jaga mood 3 Director (VH, MC, AO) di 80%+, transfer 2 arah Main <-> Sub, dan langsung Auto SellEmpire() di +1 Legacy Point.",
        values = {
            ReservePct = 0,
            LoopDelay = 1.5,
            AutoDailyGoals = true,
            AutoFreeRewards = true,
            AutoAds = false,
            AutoCloseAd = true,
            AutoBuild = true,
            AutoBuildMode = "Smart",
            AutoReplaceOld = true,
            AutoUpgrade = true,
            AutoContracts = true,
            SubContractMode = "SafeSurplus",
            AutoResearch = true,
            AutoMegaproject = true,
            AutoIPO = false,
            IPOFloatPct = 0.50,
            AutoSellEmpire = true,
            AutoSellEmpireMode = "Fast1",
            AutoBoardroom = true,
            KeepDirectorMood = true,
            DirectorMoodTarget = 80,
            AutoRepayLoan = false,
            AutoTakeLoan = true,
            LoanTargetPct = 1.00,
            SmartGradualRepay = true,
            GradualRepayPct = 0.20,
            GradualRepayEveryTicks = 8,
            AutoCycleSubs = true,
            AutoFundSubs = true,
            SubFundMode = "MaxedOverflow",
            SubFundPct = 1.00,
            AutoBuySubs = true,
            SubBuyMode = "AcquireAndFound",
            AutoSellSubs = false,
            AutoPricing = true,
            PriceMode = "Auto",
            AutoStocks = false,
            SubAutoStocks = false,
            StockAllocPct = 0.20,
            StockBuyDipPct = 0.90,
            StockSellMinProfitPct = 0.05,
            AntiAFK = true,
            UltraFPS = false,
            LowMotion = false,
        },
    },
    {
        name = "Preset 6: Endgame Max 24/24 (Non-Saham)",
        short = "100% Bisnis Fisik (Saham NPC OFF) + Privat + Penuhin Main & semua Sub T6 Lvl 5 + 24/24 Megaprojects + No Auto Sell.",
        desc = "Versi murni Non-Saham dari Preset 3! Ideal untuk 4 akun Proxy IPO (tinggal nyalakan Auto IPO ON) maupun akun Privat yang mau 100% fokus bisnis fisik & 24/24 Megaprojects. Paralel penuh 4-6 Sub HQ ME (15% pajak), Utang 100% auto-lunas saat mentok, funnel kas ke Main (Cheapest-First), dan AutoSellEmpire DIMATIKAN.",
        values = {
            ReservePct = 0,
            LoopDelay = 1.5,
            AutoDailyGoals = true,
            AutoFreeRewards = true,
            AutoAds = false,
            AutoCloseAd = true,
            AutoBuild = true,
            AutoBuildMode = "Smart",
            AutoReplaceOld = true,
            AutoUpgrade = true,
            AutoContracts = true,
            SubContractMode = "SafeSurplus",
            AutoResearch = true,
            AutoMegaproject = true,
            AutoIPO = false,
            IPOFloatPct = 0.50,
            AutoSellEmpire = false,
            AutoSellEmpireMode = "Max24",
            AutoBoardroom = true,
            KeepDirectorMood = true,
            DirectorMoodTarget = 80,
            AutoRepayLoan = false,
            AutoTakeLoan = true,
            LoanTargetPct = 1.00,
            SmartGradualRepay = true,
            GradualRepayPct = 0.20,
            GradualRepayEveryTicks = 8,
            AutoCycleSubs = true,
            AutoFundSubs = true,
            SubFundMode = "MaxedOverflow",
            SubFundPct = 1.00,
            AutoBuySubs = true,
            SubBuyMode = "AcquireAndFound",
            AutoSellSubs = false,
            AutoPricing = true,
            PriceMode = "Auto",
            AutoStocks = false,
            SubAutoStocks = false,
            StockAllocPct = 0.20,
            StockBuyDipPct = 0.90,
            StockSellMinProfitPct = 0.05,
            AntiAFK = true,
            UltraFPS = false,
            LowMotion = false,
        },
    },
}

local function syncPostSettingChange()
    if Settings.AutoTakeLoan and Settings.AutoRepayLoan then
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
    end
    if Runtime.LatestState then
        if refreshDirectorMoodUI then refreshDirectorMoodUI(Runtime.LatestState) end
        if refreshProjectionUI then refreshProjectionUI(Runtime.LatestState) end
        pcall(Stock.refreshMonitorUI, Runtime.LatestState)
    end
end

local function applyPreset(preset)
    if type(preset) ~= "table" or type(preset.values) ~= "table" then return end
    local prevUltra = Settings.UltraFPS
    local prevMotion = Settings.LowMotion

    Runtime.IsLoadingConfig = true
    for key, val in pairs(preset.values) do
        local ctrl = UIControls[key]
        if ctrl and type(ctrl.set) == "function" then
            ctrl.set(val, false)
        else
            Settings[key] = val
        end
    end
    Runtime.IsLoadingConfig = false

    if Settings.UltraFPS ~= prevUltra then
        applyUltraFPS(Settings.UltraFPS, true)
    end
    if Settings.LowMotion ~= prevMotion then
        task.spawn(applyLowMotion, Settings.LowMotion, true)
    end
    syncPostSettingChange()

    scheduleConfigSave()
    pushLog("Preset aktif (1x Klik): " .. tostring(preset.name))
end

-- Build Pages
local PageAuto = createTab("Auto")
local PageOps = createTab("Ops")
local PageMarket = createTab("Market")
local PageProyeksi = createTab("Proyeksi")
local PageMisc = createTab("Misc")

-- === QUICK 1-CLICK PRESET DROPDOWN CARD (TOP OF AUTO TAB - 6 PRESET FINAL) ===
do
    local selectedIdx = 1
    local dropdownOpen = false
    local applyFeedbackVer = 0
    local optionButtons = {}

    local PresetCard = mk("Frame", {
        Name = "PresetCard",
        BackgroundColor3 = Theme.Header,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, PageAuto)
    addCorner(PresetCard, 8)
    addStroke(PresetCard, Theme.Accent, 1.2)
    mk("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10),
    }, PresetCard)
    mk("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 7),
    }, PresetCard)

    mk("TextLabel", {
        LayoutOrder = 1,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 16),
        Font = Enum.Font.GothamBold,
        Text = "QUICK SETUP  •  6 PRESET (SWING & NON-SAHAM · 1x KLIK)",
        TextColor3 = Theme.Gold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, PresetCard)

    local DropTrigger = mk("TextButton", {
        LayoutOrder = 2,
        AutoButtonColor = false,
        BackgroundColor3 = Theme.CardDark,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 36),
        Text = "",
    }, PresetCard)
    addCorner(DropTrigger, 7)
    local DropTriggerStroke = addStroke(DropTrigger, Theme.Border, 1)

    local SelectedLbl = mk("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(1, -38, 1, 0),
        Font = Enum.Font.GothamBold,
        Text = Presets[selectedIdx].name,
        TextColor3 = Theme.Text,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, DropTrigger)

    local ArrowLbl = mk("TextLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -10, 0, 0),
        Size = UDim2.new(0, 22, 1, 0),
        Font = Enum.Font.GothamBold,
        Text = "▼",
        TextColor3 = Theme.Gold,
        TextSize = 13,
    }, DropTrigger)

    local DropList = mk("Frame", {
        LayoutOrder = 3,
        Visible = false,
        BackgroundColor3 = Theme.Bg,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, PresetCard)
    addCorner(DropList, 7)
    addStroke(DropList, Theme.Border, 1)
    mk("UIPadding", {
        PaddingTop = UDim.new(0, 6),
        PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 6),
        PaddingRight = UDim.new(0, 6),
    }, DropList)
    mk("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 5),
    }, DropList)

    local DescBox = mk("Frame", {
        LayoutOrder = 4,
        BackgroundColor3 = Theme.CardDark,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, PresetCard)
    addCorner(DescBox, 7)
    addStroke(DescBox, Theme.Border, 1)
    mk("UIPadding", {
        PaddingTop = UDim.new(0, 8),
        PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10),
    }, DescBox)

    local DescLbl = mk("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Font = Enum.Font.GothamMedium,
        Text = "Keterangan: " .. Presets[selectedIdx].desc,
        TextColor3 = Theme.SubText,
        TextSize = 12,
        LineHeight = 1.2,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    }, DescBox)

    local ApplyBtn = mk("TextButton", {
        LayoutOrder = 5,
        AutoButtonColor = true,
        BackgroundColor3 = Theme.Green,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 38),
        Font = Enum.Font.GothamBold,
        Text = "▶ Aktifkan Preset Ini (1x Klik)",
        TextColor3 = Theme.Text,
        TextSize = 14,
    }, PresetCard)
    addCorner(ApplyBtn, 7)

    local function refreshDropdownVisuals()
        local cur = Presets[selectedIdx]
        SelectedLbl.Text = cur.name
        DescLbl.Text = "Keterangan: " .. cur.desc
        ArrowLbl.Text = dropdownOpen and "▲" or "▼"
        DropList.Visible = dropdownOpen
        DropTriggerStroke.Color = dropdownOpen and Theme.Accent or Theme.Border

        for idx, item in ipairs(optionButtons) do
            local isSel = (idx == selectedIdx)
            item.btn.BackgroundColor3 = isSel and Theme.Header or Theme.Card
            item.stroke.Color = isSel and Theme.Accent or Theme.Border
            item.title.TextColor3 = isSel and Theme.Gold or Theme.Text
        end
    end

    for idx, preset in ipairs(Presets) do
        local optBtn = mk("TextButton", {
            LayoutOrder = idx,
            AutoButtonColor = false,
            BackgroundColor3 = Theme.Card,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "",
        }, DropList)
        addCorner(optBtn, 6)
        local optStroke = addStroke(optBtn, Theme.Border, 1)
        mk("UIPadding", {
            PaddingTop = UDim.new(0, 7),
            PaddingBottom = UDim.new(0, 7),
            PaddingLeft = UDim.new(0, 10),
            PaddingRight = UDim.new(0, 10),
        }, optBtn)
        mk("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 3),
        }, optBtn)

        local optTitle = mk("TextLabel", {
            LayoutOrder = 1,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 17),
            Font = Enum.Font.GothamBold,
            Text = preset.name,
            TextColor3 = Theme.Text,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, optBtn)

        mk("TextLabel", {
            LayoutOrder = 2,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Font = Enum.Font.GothamMedium,
            Text = preset.short,
            TextColor3 = Theme.SubText,
            TextSize = 12,
            LineHeight = 1.15,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, optBtn)

        optionButtons[idx] = { btn = optBtn, stroke = optStroke, title = optTitle }

        addConn(optBtn.Activated:Connect(function()
            selectedIdx = idx
            dropdownOpen = false
            refreshDropdownVisuals()
        end))
    end

    addConn(DropTrigger.Activated:Connect(function()
        dropdownOpen = not dropdownOpen
        refreshDropdownVisuals()
    end))

    addConn(ApplyBtn.Activated:Connect(function()
        local chosen = Presets[selectedIdx]
        dropdownOpen = false
        refreshDropdownVisuals()
        applyPreset(chosen)

        applyFeedbackVer = applyFeedbackVer + 1
        local myVer = applyFeedbackVer
        ApplyBtn.Text = "✓ Aktif: " .. chosen.name
        ApplyBtn.BackgroundColor3 = Theme.Accent
        task.delay(1.8, function()
            if Runtime.Alive and applyFeedbackVer == myVer and ApplyBtn.Parent then
                ApplyBtn.Text = "▶ Aktifkan Preset Ini (1x Klik)"
                ApplyBtn.BackgroundColor3 = Theme.Green
            end
        end)
    end))

    refreshDropdownVisuals()
end

-- === LIVE 3-4 DIRECTOR MOOD, CASH-FLOOR, NO-DEBT & RIVAL STATUS BAR ===
UI.DirectorMoodLabel = mk("TextLabel", {
    Name = "DirectorMoodMonitor",
    BackgroundColor3 = Theme.CardDark,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 34),
    Font = Enum.Font.GothamBold,
    Text = "Boardroom: Menunggu data 3-4 Directors...",
    TextColor3 = Theme.SubText,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
}, PageAuto)
addCorner(UI.DirectorMoodLabel, 7)
addStroke(UI.DirectorMoodLabel, Theme.Border, 1)
mk("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, UI.DirectorMoodLabel)

-- === AUTO TAB ===
addCycle(PageAuto, "Cash Reserve (Minimum Disimpan)", {
    { label = "0% (All-in 100%)", value = 0 },
    { label = "10% (Leverage)", value = 0.10 },
    { label = "15% (Safe)", value = 0.15 },
    { label = "30% (Medium)", value = 0.30 },
    { label = "50% (High)", value = 0.50 },
}, 1, function(v)
    Settings.ReservePct = v
    pcall(Stock.refreshMonitorUI, Runtime.LatestState)
end, "ReservePct")

addCycle(PageAuto, "Automation Speed", {
    { label = "1.5s (Fast)", value = 1.5 },
    { label = "2.0s (Balanced)", value = 2.0 },
    { label = "4.0s (Eco)", value = 4.0 },
}, 1, function(v) Settings.LoopDelay = v end, "LoopDelay")

addToggle(PageAuto, "Auto Claim Daily & Goals", Settings.AutoDailyGoals, function(v) Settings.AutoDailyGoals = v end, "AutoDailyGoals")
addToggle(PageAuto, "Auto Build Units (Multi-Region)", Settings.AutoBuild, function(v) Settings.AutoBuild = v end, "AutoBuild")
addCycle(PageAuto, "Auto Build Strategy", {
    { label = "Smart (Fac+Store+Media)", value = "Smart" },
    { label = "Pair Only (Fac AS+Store)", value = "Pair" },
    { label = "Custom (Ikut Pilihan Ops)", value = "Custom" },
}, 1, function(v) Settings.AutoBuildMode = v end, "AutoBuildMode")
addToggle(PageAuto, "Auto Replace Low-Tier (Anti-Deadlock)", Settings.AutoReplaceOld, function(v) Settings.AutoReplaceOld = v end, "AutoReplaceOld")
addToggle(PageAuto, "Auto Upgrade Units (Factory-First)", Settings.AutoUpgrade, function(v) Settings.AutoUpgrade = v end, "AutoUpgrade")
addToggle(PageAuto, "Auto Sync Contracts (Anti-Penalty)", Settings.AutoContracts, function(v) Settings.AutoContracts = v end, "AutoContracts")
addCycle(PageAuto, "Sub Contract Policy", {
    { label = "SafeSurplus (Anti-Penalty)", value = "SafeSurplus" },
    { label = "CancelOnly (No Sub Contract)", value = "CancelOnly" },
    { label = "Normal (Standard Margin)", value = "Normal" },
}, 1, function(v) Settings.SubContractMode = v end, "SubContractMode")
addToggle(PageAuto, "Auto Buy R&D Research (Main Cash)", Settings.AutoResearch, function(v) Settings.AutoResearch = v end, "AutoResearch")

-- IPO, 24/24 Megaprojects & Auto Sell Empire Controls
addToggle(PageAuto, "Auto IPO (GoPublic di $1M)", Settings.AutoIPO, function(v) Settings.AutoIPO = v end, "AutoIPO")
addCycle(PageAuto, "IPO Float % (GoPublic)", {
    { label = "10% Float", value = 0.10 },
    { label = "25% Float", value = 0.25 },
    { label = "50% Float (Max Modal)", value = 0.50 },
}, 3, function(v) Settings.IPOFloatPct = v end, "IPOFloatPct")
addToggle(PageAuto, "Auto Build Megaprojects (24/24 Lv)", Settings.AutoMegaproject, function(v)
    Settings.AutoMegaproject = v
    if not v then Runtime.MainNeedsEmpireCash = false end
end, "AutoMegaproject")
addToggle(PageAuto, "Auto Sell Empire (Legacy Prestige)", Settings.AutoSellEmpire, function(v)
    Settings.AutoSellEmpire = v
    if v and Settings.AutoSellEmpireMode ~= "Max24" then
        Runtime.MainNeedsEmpireCash = false
    end
end, "AutoSellEmpire")
addCycle(PageAuto, "Target Auto Sell Empire", {
    { label = "+1 Poin (Tercepat)", value = "Fast1" },
    { label = "+2 Poin Legacy", value = "Fast2" },
    { label = "+3 Poin Legacy", value = "Fast3" },
    { label = "Tunggu 24/24 Megaproject", value = "Max24" },
}, 1, function(v)
    Settings.AutoSellEmpireMode = v
    if Settings.AutoSellEmpire and v ~= "Max24" then
        Runtime.MainNeedsEmpireCash = false
    end
end, "AutoSellEmpireMode")

-- Boardroom & 3-4 Director Mood Controls (VH, MC, AO + SL Shareholder Rep)
addToggle(PageAuto, "Auto Boardroom (CEO Inbox & Rival)", Settings.AutoBoardroom, function(v) Settings.AutoBoardroom = v end, "AutoBoardroom")
addToggle(PageAuto, "Auto Keep 3-4 Director Mood (VH/MC/AO/SL)", Settings.KeepDirectorMood, function(v)
    Settings.KeepDirectorMood = v
    if not v then
        Runtime.DirectorCashFloor.main = 0
        Runtime.DirectorNoDebtHold = false
    elseif Runtime.LatestState then
        pcall(Auto.syncDirectorCashFloor, Runtime.LatestState)
    end
    if Runtime.LatestState and refreshDirectorMoodUI then
        refreshDirectorMoodUI(Runtime.LatestState)
    end
    pcall(Stock.refreshMonitorUI, Runtime.LatestState)
end, "KeepDirectorMood")
addCycle(PageAuto, "Target Mood 3-4 Director", {
    { label = "70+ (Perk Aktif)", value = 70 },
    { label = "80+ (Ideal / Rek)", value = 80 },
    { label = "85+ (Tinggi)", value = 85 },
    { label = "90+ (Maksimal)", value = 90 },
}, 2, function(v)
    Settings.DirectorMoodTarget = v
    if Runtime.LatestState and refreshDirectorMoodUI then
        refreshDirectorMoodUI(Runtime.LatestState)
    end
end, "DirectorMoodTarget")

-- Bank & Smart Leverage Controls (Mutual-Exclusion Guarded -> Zero Ping-Pong)
addToggle(PageAuto, "Auto Repay Bank Loans (Full Repay)", Settings.AutoRepayLoan, function(v)
    Settings.AutoRepayLoan = v
    if v then
        if Settings.AutoTakeLoan and UIControls.AutoTakeLoan then
            UIControls.AutoTakeLoan.set(false, false)
        end
        if Settings.SmartGradualRepay and UIControls.SmartGradualRepay then
            UIControls.SmartGradualRepay.set(false, false)
        end
        pushLog("Full Repay ON (Auto Utang & Cicil Berkala dimatikan)")
    end
end, "AutoRepayLoan")

addToggle(PageAuto, "Auto Take Loan (All Companies)", Settings.AutoTakeLoan, function(v)
    Settings.AutoTakeLoan = v
    if v and Settings.AutoRepayLoan and UIControls.AutoRepayLoan then
        UIControls.AutoRepayLoan.set(false, false)
        pushLog("Auto Take Loan ON (Full Repay otomatis OFF)")
    end
end, "AutoTakeLoan")

addCycle(PageAuto, "Target Utang Bank", {
    { label = "50% Credit Line", value = 0.50 },
    { label = "75% Credit Line", value = 0.75 },
    { label = "100% Credit Line (Max)", value = 1.00 },
}, 3, function(v) Settings.LoanTargetPct = v end, "LoanTargetPct")

addToggle(PageAuto, "Smart Gradual Repay (Cicil Berkala)", Settings.SmartGradualRepay, function(v)
    Settings.SmartGradualRepay = v
    if v and Settings.AutoRepayLoan and UIControls.AutoRepayLoan then
        UIControls.AutoRepayLoan.set(false, false)
        pushLog("Cicil Berkala ON (Full Repay otomatis OFF)")
    end
end, "SmartGradualRepay")

addCycle(PageAuto, "Porsi Cicilan Berkala", {
    { label = "10% Surplus", value = 0.10 },
    { label = "15% Surplus", value = 0.15 },
    { label = "20% Surplus (Rek)", value = 0.20 },
    { label = "30% Surplus (Cepat)", value = 0.30 },
}, 3, function(v) Settings.GradualRepayPct = v end, "GradualRepayPct")

addCycle(PageAuto, "Interval Cicilan Berkala", {
    { label = "Tiap 5 Tick (2.5 mnt)", value = 5 },
    { label = "Tiap 8 Tick (4 mnt)", value = 8 },
    { label = "Tiap 12 Tick (6 mnt)", value = 12 },
    { label = "Tiap 15 Tick (7.5 mnt)", value = 15 },
}, 2, function(v) Settings.GradualRepayEveryTicks = v end, "GradualRepayEveryTicks")

addToggle(PageAuto, "Auto Free Rewards (Group/Fav/Club)", Settings.AutoFreeRewards, function(v) Settings.AutoFreeRewards = v end, "AutoFreeRewards")
addToggle(PageAuto, "Auto Watch Ads / Board Boost", Settings.AutoAds, function(v) Settings.AutoAds = v end, "AutoAds")
addToggle(PageAuto, "Auto Close Ad (Saat Waktu Habis)", Settings.AutoCloseAd, function(v) Settings.AutoCloseAd = v end, "AutoCloseAd")
addToggle(PageAuto, "Auto Manage Subsidiaries (Cycle All)", Settings.AutoCycleSubs, function(v) Settings.AutoCycleSubs = v end, "AutoCycleSubs")
addToggle(PageAuto, "Auto Fund Subsidiaries (2-Way Transfer)", Settings.AutoFundSubs, function(v) Settings.AutoFundSubs = v end, "AutoFundSubs")
addCycle(PageAuto, "Sub Fund Strategy", {
    { label = "SmartTier (Pair Tier Naik)", value = "SmartTier" },
    { label = "Aggressive (Boost Max Tier)", value = "Aggressive" },
    { label = "MaxedOverflow (Kickstart+Overflow)", value = "MaxedOverflow" },
    { label = "KeepHealthy (Anti-Minus)", value = "KeepHealthy" },
}, 3, function(v) Settings.SubFundMode = v end, "SubFundMode")
addCycle(PageAuto, "Sub Fund Budget (Main Cash)", {
    { label = "15% Spendable", value = 0.15 },
    { label = "25% Spendable", value = 0.25 },
    { label = "35% Spendable", value = 0.35 },
    { label = "50% Spendable", value = 0.50 },
    { label = "100% Spendable (Overflow)", value = 1.00 },
}, 5, function(v) Settings.SubFundPct = v end, "SubFundPct")
addButton(PageAuto, "Kirim & Tarik Overflow Subsidiari Sekarang", Theme.Accent, function()
    Auto.manualFundAllSubs()
end)
addToggle(PageAuto, "Auto Buy / Found Subsidiaries (Paralel)", Settings.AutoBuySubs, function(v) Settings.AutoBuySubs = v end, "AutoBuySubs")
addCycle(PageAuto, "Sub Buy Mode", {
    { label = "Found Only (ME 15% Tax)", value = "FoundOnly" },
    { label = "Acquire + Found (ME 15%)", value = "AcquireAndFound" },
    { label = "Acquire Best NPC", value = "Acquire" },
}, 2, function(v) Settings.SubBuyMode = v end, "SubBuyMode")
addButton(PageAuto, "Found Subsidiary Now (HQ ME 15% Tax)", Theme.Green, function()
    local st = Runtime.LatestState
    if type(st) ~= "table" or st.isSub == true then
        pushLog("Switch ke Main Company dulu untuk bikin Sub!")
        return
    end
    local rawCash = (type(st.group) == "table" and tonumber(st.group.mainCash)) or tonumber(st.cash) or 0
    local ok, msg = Auto.tryFoundSubsidiary(st, rawCash)
    if not ok and msg then
        pushLog("FoundSub: " .. tostring(msg))
    end
end)
addToggle(PageAuto, "Auto Sell Subsidiaries (Jual Otomatis)", Settings.AutoSellSubs, function(v) Settings.AutoSellSubs = v end, "AutoSellSubs")
addCycle(PageAuto, "Sub Sell Mode", {
    { label = "Upgrade Slot (Tukar Besar)", value = "UpgradeSlot" },
    { label = "Losing Only (Rugi/Tick)", value = "Losing" },
    { label = "Both (Upgrade + Rugi)", value = "Both" },
}, 1, function(v) Settings.SubSellMode = v end, "SubSellMode")

-- === OPS TAB ===
do
    addToggle(PageOps, "Auto Optimal Store Pricing", Settings.AutoPricing, function(v) Settings.AutoPricing = v end, "AutoPricing")

    addCycle(PageOps, "Store Pricing Mode", {
        { label = "Auto Formula (Smooth)", value = "Auto" },
        { label = "Fixed 1.05x", value = 1.05 },
        { label = "Fixed 1.15x", value = 1.15 },
        { label = "Fixed 1.25x", value = 1.25 },
        { label = "Fixed 1.40x", value = 1.40 },
    }, 1, function(v) Settings.PriceMode = v end, "PriceMode")

    local kindOpts = {
        { label = "Factory (AS Best)", value = "factory" },
        { label = "Store (NA/EU Best)", value = "store" },
        { label = "Media (Boost +30%)", value = "media" },
        { label = "Real Estate (Rent)", value = "property" },
    }
    local tierOpts = {
        { label = "Tier 1", value = 1 },
        { label = "Tier 2", value = 2 },
        { label = "Tier 3", value = 3 },
        { label = "Tier 4", value = 4 },
        { label = "Tier 5", value = 5 },
        { label = "Tier 6", value = 6 },
    }
    local regionOpts = {
        { label = "AS (Cheap Mat 0.85x)", value = "AS" },
        { label = "NA (Max Demand 1.15x)", value = "NA" },
        { label = "EU (High Demand 1.10x)", value = "EU" },
        { label = "ME (Low Tax 15%)", value = "ME" },
        { label = "SA (Low Wage 0.70x)", value = "SA" },
    }
    local prodOpts = {
        { label = "Packaged Food", value = "food" },
        { label = "Clothing", value = "apparel" },
        { label = "Electronics", value = "electronics" },
        { label = "Furniture", value = "furniture" },
        { label = "Luxury ($500K)", value = "luxury" },
        { label = "Automobiles ($3M)", value = "auto" },
        { label = "Pharma ($25M)", value = "pharma" },
        { label = "Clean Energy ($250M)", value = "energy" },
    }

    addCycle(PageOps, "Unit Type", kindOpts, 1, function(v) Settings.SelKind = v end, "SelKind")
    addCycle(PageOps, "Unit Tier", tierOpts, 1, function(v) Settings.SelTier = v end, "SelTier")
    addCycle(PageOps, "Region", regionOpts, 1, function(v) Settings.SelRegion = v end, "SelRegion")
    addCycle(PageOps, "Product", prodOpts, 1, function(v) Settings.SelProd = v end, "SelProd")

    addButton(PageOps, "Build Selected Unit Now", Theme.Accent, function()
        local ok, msg = Auto.openUnit(Settings.SelKind, Settings.SelTier, Settings.SelRegion, Settings.SelProd)
        if ok then
            pushLog(string.format("Built %s T%d (%s)", Settings.SelKind, Settings.SelTier, Settings.SelRegion))
        else
            pushLog("Build failed: " .. tostring(msg or "Check cash/unlock"))
        end
    end)

    addButton(PageOps, "Build Optimal Pair: Factory(AS) + Store(Best Region)", Theme.Green, function()
        local st = Runtime.LatestState
        local storeReg = "NA"
        if type(st) == "table" then
            local snap = LogicHelper.buildCompanySnapshot(st)
            storeReg = LogicHelper.pickBestStoreRegion(snap, Settings.SelProd)
        end
        local ok1, m1 = Auto.openUnit("factory", Settings.SelTier, "AS", Settings.SelProd)
        task.wait(0.25)
        local ok2, m2 = Auto.openUnit("store", Settings.SelTier, storeReg, Settings.SelProd)
        pushLog(string.format("Pair -> Fac(AS):%s | Store(%s):%s", tostring(ok1), storeReg, tostring(ok2)))
        if not ok1 and m1 then pushLog("Fac err: " .. tostring(m1)) end
        if not ok2 and m2 then pushLog("Store err: " .. tostring(m2)) end
    end)

    addButton(PageOps, "Force Upgrade All Units Now", Theme.Header, function()
        local ok = safeInvoke("UpgradeAll")
        pushLog(ok == true and "UpgradeAll executed!" or "UpgradeAll: tidak cukup cash / max")
    end)
end

-- === MARKET TAB (RINGKAS: ONE-SHOT NPC SWING ZERO DCA + PROXY WHITELIST AUTO-BUYER) ===
do
    -- 1. Live Monitor Card (NPC Swing)
    local MarketCard = mk("Frame", {
        Name = "MarketMonitorCard",
        BackgroundColor3 = Theme.Header,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 56),
    }, PageMarket)
    addCorner(MarketCard, 8)
    addStroke(MarketCard, Theme.Accent, 1.2)

    UI.MarketInfoLabel = mk("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 7),
        Size = UDim2.new(1, -24, 0, 20),
        Font = Enum.Font.GothamBold,
        Text = "NPC One-Shot Swing ready (Zero DCA)...",
        TextColor3 = Theme.Gold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, MarketCard)

    UI.MarketSubLabel = mk("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 29),
        Size = UDim2.new(1, -24, 0, 18),
        Font = Enum.Font.GothamMedium,
        Text = "Alokasi: --  ·  Main + Subsidiari Siap",
        TextColor3 = Theme.SubText,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, MarketCard)

    -- 2. 5 Kontrol Inti One-Shot NPC Swing (Tanpa DCA & Tanpa Tombol Scan)
    addToggle(PageMarket, "Auto NPC Stock Bot (One-Shot Swing)", Settings.AutoStocks, function(v)
        Settings.AutoStocks = v
        pushLog(v and "NPC One-Shot Swing AKTIF (Zero DCA)" or "NPC One-Shot Swing NONAKTIF")
        pcall(Stock.refreshMonitorUI, Runtime.LatestState)
    end, "AutoStocks")

    addToggle(PageMarket, "Subsidiaries Auto Trade NPC Stocks (Main+Subs)", Settings.SubAutoStocks, function(v)
        Settings.SubAutoStocks = v
        pushLog(v and "Saham NPC Subsidiari AKTIF (ikut cycle)" or "Saham NPC hanya di Main Company")
        pcall(Stock.refreshMonitorUI, Runtime.LatestState)
    end, "SubAutoStocks")

    addSlider(
        PageMarket,
        "Alokasi Kas Saham NPC (5% - 100%)",
        0.05, 1.00, 0.05,
        Settings.StockAllocPct,
        function(v)
            local p = math.floor(v * 100 + 0.5)
            return p >= 100 and "100% (All-in)" or string.format("%d%%", p)
        end,
        Theme.Accent,
        function(v)
            Settings.StockAllocPct = v
            pcall(Stock.refreshMonitorUI, Runtime.LatestState)
        end,
        "StockAllocPct"
    )

    addSlider(
        PageMarket,
        "Beli 1x Saat Diskon <= (75% - 96% Base)",
        0.75, 0.96, 0.01,
        Settings.StockBuyDipPct,
        function(v) return string.format("%d%% Base", math.floor(v * 100 + 0.5)) end,
        Theme.Accent,
        function(v)
            Settings.StockBuyDipPct = v
            pcall(Stock.refreshMonitorUI, Runtime.LatestState)
        end,
        "StockBuyDipPct"
    )

    addSlider(
        PageMarket,
        "Target Jual All Untung Bersih (+5% - +30%)",
        0.05, 0.30, 0.05,
        Settings.StockSellMinProfitPct,
        function(v) return string.format("+%d%% All", math.floor(v * 100 + 0.5)) end,
        Theme.Green,
        function(v)
            Settings.StockSellMinProfitPct = v
            pcall(Stock.refreshMonitorUI, Runtime.LatestState)
        end,
        "StockSellMinProfitPct"
    )

    -- 3. Proxy / Player IPO Whitelist Auto-Buyer (Main Only, Hold Permanen / Never Auto-Sell)
    local ProxyHeader = mk("Frame", {
        Name = "ProxyBuyerHeader",
        BackgroundColor3 = Theme.Header,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 52),
    }, PageMarket)
    addCorner(ProxyHeader, 8)
    addStroke(ProxyHeader, Theme.Gold, 1.1)

    mk("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 6),
        Size = UDim2.new(1, -24, 0, 18),
        Font = Enum.Font.GothamBold,
        Text = "PROXY IPO AUTO-BUYER  •  HOLD PERMANEN (MAIN ONLY)",
        TextColor3 = Theme.Gold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, ProxyHeader)

    UI.ProxyStatusLabel = mk("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 26),
        Size = UDim2.new(1, -24, 0, 18),
        Font = Enum.Font.GothamMedium,
        Text = "Proxy Hold [OFF]: 0 target · Never Auto-Sell",
        TextColor3 = Theme.SubText,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, ProxyHeader)

    addToggle(PageMarket, "Auto Borong Saham Proxy (Whitelist)", Settings.AutoBuyProxy, function(v)
        Settings.AutoBuyProxy = v
        pushLog(v and "Proxy Auto-Buyer AKTIF (Hold Permanen)" or "Proxy Auto-Buyer NONAKTIF")
        pcall(Stock.refreshMonitorUI, Runtime.LatestState)
    end, "AutoBuyProxy")

    addTextInput(
        PageMarket,
        "Whitelist 4 Akun Proxy (Pisah koma: Nama Company / Ticker / User / ID)",
        "cth: ProxyA, ProxyB, ProxyC, ProxyD",
        Settings.ProxyWhitelist,
        function(val)
            Settings.ProxyWhitelist = val
            pcall(Stock.refreshMonitorUI, Runtime.LatestState)
        end,
        function(val)
            local _, cnt = Stock.parseProxyWhitelist(val)
            pushLog("Proxy Whitelist tersimpan (" .. tostring(cnt) .. " target)")
        end,
        "ProxyWhitelist"
    )

    addSlider(
        PageMarket,
        "Alokasi Kas Main Borong Proxy (10% - 100%)",
        0.10, 1.00, 0.05,
        Settings.ProxyAllocPct,
        function(v)
            local p = math.floor(v * 100 + 0.5)
            return p >= 100 and "100% (Max)" or string.format("%d%% Kas", p)
        end,
        Theme.Gold,
        function(v) Settings.ProxyAllocPct = v end,
        "ProxyAllocPct"
    )
end

-- === PROYEKSI TAB (LIVE NET WORTH PROJECTION MONITOR, 0 FPS DROP) ===
do
    local ProjectionHorizons = {
        { ticks = 5,   title = "+5 Tick",   sub = "2.5 mnt" },
        { ticks = 10,  title = "+10 Tick",  sub = "5 mnt" },
        { ticks = 30,  title = "+30 Tick",  sub = "15 mnt · 1 Bln" },
        { ticks = 60,  title = "+60 Tick",  sub = "30 mnt" },
        { ticks = 120, title = "+120 Tick", sub = "1 Jam" },
        { ticks = 240, title = "+240 Tick", sub = "2 Jam" },
    }

    local SummaryCard = mk("Frame", {
        Name = "ProjSummary",
        BackgroundColor3 = Theme.Header,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, PageProyeksi)
    addCorner(SummaryCard, 8)
    addStroke(SummaryCard, Theme.Accent, 1.2)
    mk("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
    }, SummaryCard)
    mk("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 5),
    }, SummaryCard)

    mk("TextLabel", {
        LayoutOrder = 1,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 16),
        Font = Enum.Font.GothamBold,
        Text = "MONITOR PROYEKSI NET WORTH  •  1 TICK = 30 DETIK",
        TextColor3 = Theme.Gold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, SummaryCard)

    local TopMetrics = mk("Frame", {
        LayoutOrder = 2,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 44),
    }, SummaryCard)

    local LeftBox = mk("Frame", {
        BackgroundColor3 = Theme.CardDark,
        BorderSizePixel = 0,
        Size = UDim2.new(0.5, -4, 1, 0),
    }, TopMetrics)
    addCorner(LeftBox, 6)
    mk("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(8, 4),
        Size = UDim2.new(1, -16, 0, 14),
        Font = Enum.Font.GothamBold,
        Text = "NET WORTH SAAT INI",
        TextColor3 = Theme.Muted,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, LeftBox)
    UI.Proj.CurrentWorth = mk("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(8, 19),
        Size = UDim2.new(1, -16, 0, 22),
        Font = Enum.Font.GothamBold,
        Text = "--",
        TextColor3 = Theme.Text,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, LeftBox)

    local RightBox = mk("Frame", {
        BackgroundColor3 = Theme.CardDark,
        BorderSizePixel = 0,
        Position = UDim2.new(0.5, 4, 0, 0),
        Size = UDim2.new(0.5, -4, 1, 0),
    }, TopMetrics)
    addCorner(RightBox, 6)
    mk("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(8, 4),
        Size = UDim2.new(1, -16, 0, 14),
        Font = Enum.Font.GothamBold,
        Text = "LAJU PERTUMBUHAN / TICK",
        TextColor3 = Theme.Muted,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, RightBox)
    UI.Proj.RatePerTick = mk("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(8, 19),
        Size = UDim2.new(1, -16, 0, 22),
        Font = Enum.Font.GothamBold,
        Text = "--",
        TextColor3 = Theme.Green,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, RightBox)

    UI.Proj.RateSource = mk("TextLabel", {
        LayoutOrder = 3,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Font = Enum.Font.GothamMedium,
        Text = "Menghubungkan data perusahaan...",
        TextColor3 = Theme.SubText,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, SummaryCard)

    addCycle(PageProyeksi, "Mode Proyeksi", {
        { label = "Profit Grup (Pasti)", value = "Linear" },
        { label = "Tren Aktual (Live)", value = "Trend" },
    }, 1, function(v)
        Settings.ProjMode = v
        if Runtime.LatestState and refreshProjectionUI then
            refreshProjectionUI(Runtime.LatestState)
        end
    end, "ProjMode")

    local RankCard = mk("Frame", {
        Name = "RankCard",
        BackgroundColor3 = Theme.Card,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, PageProyeksi)
    addCorner(RankCard, 8)
    addStroke(RankCard, Theme.Border, 1)
    mk("UIPadding", {
        PaddingTop = UDim.new(0, 9),
        PaddingBottom = UDim.new(0, 9),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
    }, RankCard)
    mk("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 6),
    }, RankCard)

    UI.Proj.RankHeader = mk("TextLabel", {
        LayoutOrder = 1,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 18),
        Font = Enum.Font.GothamBold,
        Text = "TARGET PANGKAT BERIKUTNYA",
        TextColor3 = Theme.Text,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, RankCard)

    local BarTrack = mk("Frame", {
        LayoutOrder = 2,
        BackgroundColor3 = Theme.Bg,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 10),
        ClipsDescendants = true,
    }, RankCard)
    addCorner(BarTrack, 5)
    UI.Proj.RankBarFill = mk("Frame", {
        BackgroundColor3 = Theme.Green,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(0, 1),
    }, BarTrack)
    addCorner(UI.Proj.RankBarFill, 5)

    UI.Proj.RankMeta = mk("TextLabel", {
        LayoutOrder = 3,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Font = Enum.Font.GothamMedium,
        Text = "Menghitung estimasi waktu tembus target...",
        TextColor3 = Theme.SubText,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, RankCard)

    local TableCard = mk("Frame", {
        Name = "ForecastTable",
        BackgroundColor3 = Theme.Card,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, PageProyeksi)
    addCorner(TableCard, 8)
    addStroke(TableCard, Theme.Border, 1)
    mk("UIPadding", {
        PaddingTop = UDim.new(0, 9),
        PaddingBottom = UDim.new(0, 9),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10),
    }, TableCard)
    mk("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 6),
    }, TableCard)

    mk("TextLabel", {
        LayoutOrder = 0,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 16),
        Font = Enum.Font.GothamBold,
        Text = "ESTIMASI NET WORTH BEBERAPA TICK KE DEPAN",
        TextColor3 = Theme.Gold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, TableCard)

    for idx, h in ipairs(ProjectionHorizons) do
        local row = mk("Frame", {
            LayoutOrder = idx,
            BackgroundColor3 = Theme.CardDark,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 44),
        }, TableCard)
        addCorner(row, 6)
        addStroke(row, Theme.Border, 1)

        mk("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(10, 4),
            Size = UDim2.new(0.36, -10, 0, 18),
            Font = Enum.Font.GothamBold,
            Text = h.title,
            TextColor3 = Theme.Text,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, row)

        mk("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(10, 22),
            Size = UDim2.new(0.36, -10, 0, 14),
            Font = Enum.Font.GothamMedium,
            Text = h.sub,
            TextColor3 = Theme.Muted,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, row)

        local worthLbl = mk("TextLabel", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -10, 0, 4),
            Size = UDim2.new(0.64, -14, 0, 18),
            Font = Enum.Font.GothamBold,
            Text = "--",
            TextColor3 = Theme.Green,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Right,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, row)

        local deltaLbl = mk("TextLabel", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -10, 0, 22),
            Size = UDim2.new(0.64, -14, 0, 14),
            Font = Enum.Font.GothamMedium,
            Text = "--",
            TextColor3 = Theme.SubText,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Right,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, row)

        local miniTrack = mk("Frame", {
            BackgroundColor3 = Theme.Bg,
            BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 8, 1, -3),
            Size = UDim2.new(1, -16, 0, 3),
            ClipsDescendants = true,
        }, row)
        addCorner(miniTrack, 2)
        local miniBar = mk("Frame", {
            BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0,
            Size = UDim2.fromScale(0, 1),
        }, miniTrack)

        UI.Proj.Rows[idx] = {
            ticks = h.ticks,
            worthLbl = worthLbl,
            deltaLbl = deltaLbl,
            bar = miniBar,
        }
    end

    addCycle(PageProyeksi, "Cek Proyeksi Custom", {
        { label = "+15 Tick (7.5 mnt)", value = 15 },
        { label = "+50 Tick (25 mnt)", value = 50 },
        { label = "+100 Tick (50 mnt)", value = 100 },
        { label = "+360 Tick (3 Jam)", value = 360 },
        { label = "+720 Tick (6 Jam)", value = 720 },
        { label = "+1440 Tick (12 Jam)", value = 1440 },
    }, 3, function(v)
        Settings.ProjCustomTicks = v
        if Runtime.LatestState and refreshProjectionUI then
            refreshProjectionUI(Runtime.LatestState)
        end
    end, "ProjCustomTicks")

    local CustomCard = mk("Frame", {
        Name = "CustomProjCard",
        BackgroundColor3 = Theme.Header,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, PageProyeksi)
    addCorner(CustomCard, 8)
    addStroke(CustomCard, Theme.Gold, 1)
    mk("UIPadding", {
        PaddingTop = UDim.new(0, 9),
        PaddingBottom = UDim.new(0, 9),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
    }, CustomCard)
    mk("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4),
    }, CustomCard)

    UI.Proj.CustomTitle = mk("TextLabel", {
        LayoutOrder = 1,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 16),
        Font = Enum.Font.GothamBold,
        Text = "SIMULASI +100 TICK (50 MNT)",
        TextColor3 = Theme.Gold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, CustomCard)

    UI.Proj.CustomWorth = mk("TextLabel", {
        LayoutOrder = 2,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 22),
        Font = Enum.Font.GothamBold,
        Text = "--",
        TextColor3 = Theme.Green,
        TextSize = 17,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, CustomCard)

    UI.Proj.CustomDetail = mk("TextLabel", {
        LayoutOrder = 3,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Font = Enum.Font.GothamMedium,
        Text = "Menunggu data state...",
        TextColor3 = Theme.SubText,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, CustomCard)
end

-- === MISC TAB (CHECKLIST ANTI-AFK, PER-ACCOUNT SAVE CONFIG & AUTO EXECUTE) ===
do
    local ChecklistCard = mk("Frame", {
        Name = "MiscChecklistCard",
        BackgroundColor3 = Theme.Header,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, PageMisc)
    addCorner(ChecklistCard, 8)
    addStroke(ChecklistCard, Theme.Accent, 1.2)
    mk("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10),
    }, ChecklistCard)
    mk("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 6),
    }, ChecklistCard)

    mk("TextLabel", {
        LayoutOrder = 1,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 16),
        Font = Enum.Font.GothamBold,
        Text = "CHECKLIST UTAMA  •  AFK, CONFIG PER-AKUN & AUTO EXEC",
        TextColor3 = Theme.Gold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, ChecklistCard)

    local r1 = addChecklist(
        ChecklistCard,
        "Anti-AFK (Anti Kick 20 Menit)",
        "Otomatis cegah idle kick & jaga listing IPO tetap aktif",
        Settings.AntiAFK,
        function(v)
            Settings.AntiAFK = v
            pushLog(v and "Checklist: Anti-AFK AKTIF" or "Checklist: Anti-AFK NONAKTIF")
        end,
        "AntiAFK"
    )
    r1.LayoutOrder = 2

    local r2 = addChecklist(
        ChecklistCard,
        "Save Config Per-Akun (Anti Bentrok)",
        "Isolasi per UserId: " .. CONFIG_FILE,
        Settings.SaveConfig,
        function(v)
            Settings.SaveConfig = v
            if v then
                ConfigMgr.save(Main, false)
            else
                pushLog("Auto Save Config dimatikan")
            end
        end,
        "SaveConfig"
    )
    r2.LayoutOrder = 3

    local r3 = addChecklist(
        ChecklistCard,
        "Auto Execute (Auto-Load & Rejoin)",
        "Otomatis muat config akun ini saat masuk & rejoin",
        Settings.AutoExecute,
        function(v)
            Settings.AutoExecute = v
            if v then
                ConfigMgr.setupAutoExecute(false)
            else
                Runtime.AutoExecQueued = false
                pushLog("Auto Execute dimatikan")
            end
            if Settings.SaveConfig then
                ConfigMgr.save(Main, true)
            end
        end,
        "AutoExecute"
    )
    r3.LayoutOrder = 4

    UI.ConfigStatusLabel = mk("TextLabel", {
        LayoutOrder = 5,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Font = Enum.Font.GothamMedium,
        Text = "Status: Memeriksa config akun " .. USER_ID_TAG .. "...",
        TextColor3 = Theme.SubText,
        TextSize = 11,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, ChecklistCard)

    local ActionRow = mk("Frame", {
        LayoutOrder = 6,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 34),
    }, ChecklistCard)

    local SaveNowBtn = mk("TextButton", {
        AutoButtonColor = true,
        BackgroundColor3 = Theme.Green,
        BorderSizePixel = 0,
        Size = UDim2.new(0.5, -4, 1, 0),
        Font = Enum.Font.GothamBold,
        Text = "Simpan Config",
        TextColor3 = Theme.Text,
        TextSize = 13,
    }, ActionRow)
    addCorner(SaveNowBtn, 6)
    addConn(SaveNowBtn.Activated:Connect(function()
        ConfigMgr.save(Main, false)
    end))

    local LoadNowBtn = mk("TextButton", {
        AutoButtonColor = true,
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Position = UDim2.new(0.5, 4, 0, 0),
        Size = UDim2.new(0.5, -4, 1, 0),
        Font = Enum.Font.GothamBold,
        Text = "Muat Config",
        TextColor3 = Theme.Text,
        TextSize = 13,
    }, ActionRow)
    addCorner(LoadNowBtn, 6)
    addConn(LoadNowBtn.Activated:Connect(function()
        if ConfigMgr.load(UIControls, Main, updateResponsiveScale, true) then
            syncPostSettingChange()
        end
    end))
end

addToggle(PageMisc, "Ultra FPS Mode (Disable 3D Render)", Settings.UltraFPS, function(v)
    applyUltraFPS(v, false)
end, "UltraFPS")

addToggle(PageMisc, "Game Low-Motion & Hide Ticker", Settings.LowMotion, function(v)
    applyLowMotion(v, false)
end, "LowMotion")

addButton(PageMisc, "Reset Ukuran Panel (Default)", Theme.Card, function()
    Main.Size = UDim2.fromOffset(DEFAULT_W, DEFAULT_H)
    Main.Position = UDim2.fromScale(0.5, 0.5)
    updateResponsiveScale()
    scheduleConfigSave()
    pushLog("Ukuran panel di-reset ke default")
end)

addButton(PageMisc, "Dump State, IPO, Proxy, Empire, Legacy & Board (F9)", Theme.Header, function()
    local st = Runtime.LatestState or safeInvoke("GetState")
    print("=== [CorporateHub] STATE SNAPSHOT (" .. CONFIG_FILE .. ") ===")
    if type(st) == "table" then
        local snap = LogicHelper.buildCompanySnapshot(st)
        print(string.format(
            "Active[%s] isSub=%s hq=%s listed=%s units=%d/%d minT=%d maxT=%d upgLeft=%d needMax=%s maxed=%s | MainMax=%s EmpireNeed=%s Public=%s",
            tostring(st.name or getCid(st)), tostring(st.isSub == true), tostring(st.hq),
            tostring(LogicHelper.isCompanyListed(st)),
            snap.totalUnits, snap.maxUnits, snap.minOwnedTier, snap.maxOwnedTier,
            snap.upgradableCount, formatMoney(snap.estMaxOutCost), tostring(snap.isFullyMaxed),
            tostring(Runtime.MainIsMaxed), tostring(Runtime.MainNeedsEmpireCash), tostring(st.ipo ~= nil and st.ipo ~= false)
        ))
        local grp = type(st.group) == "table" and st.group or nil
        if grp then
            print(string.format(
                "=== [CorporateHub] GROUP === slots=%d/%d (max=%d) | mainCash=%s | nextSlotAt=%s",
                tonumber(grp.used) or 0, tonumber(grp.slots) or 0, tonumber(grp.maxSlots) or (GameConfig.SUB_MAX or 6),
                formatMoney(tonumber(grp.mainCash) or 0), formatMoney(tonumber(grp.nextSlotAt) or 0)
            ))
        end
        local debt, limit, avail, effRate, isEst = LogicHelper.getLoanMetrics(st)
        print(string.format(
            "=== [CorporateHub] LOAN === debt=%s | limit=%s | avail=%s | rate=%.4f | est=%s | noDebtHold=%s",
            formatMoney(debt), formatMoney(limit), formatMoney(avail), effRate, tostring(isEst), tostring(Runtime.DirectorNoDebtHold)
        ))
        if type(st.endgame) == "table" then
            local eg = st.endgame
            local lvSum, lvMax = 0, 0
            if type(eg.projects) == "table" then
                for _, p in ipairs(eg.projects) do
                    if type(p) == "table" then
                        lvSum = lvSum + math.clamp(math.floor(tonumber(p.level) or 0), 0, 3)
                        lvMax = lvMax + 3
                    end
                end
            end
            local leg = type(eg.legacy) == "table" and eg.legacy or {}
            print(string.format(
                "=== [CorporateHub] EMPIRE & LEGACY === unlocked=%s | megaprojects=%d/%d | building=%s | pts=%d | earn=+%d | canSell=%s | maxed=%s | min=%s | nextAt=%s",
                tostring(eg.unlocked), lvSum, lvMax,
                type(eg.building) == "table" and tostring(eg.building.id) or "nil",
                tonumber(leg.points) or 0, tonumber(leg.earn) or 0,
                tostring(leg.canSell), tostring(leg.maxed),
                formatMoney(tonumber(leg.min) or 0), formatMoney(tonumber(leg.nextAt) or 0)
            ))
        end
        if type(st.board) == "table" then
            print("=== [CorporateHub] BOARD SNAPSHOT (3-4 DIRECTORS) ===")
            print("formed=", st.board.formed, "perk=", st.board.perk, "perkAt=", st.board.perkAt, "nextIn=", st.board.nextIn, "cashFloor=", Runtime.DirectorCashFloor.main)
            if type(st.board.directors) == "table" then
                for _, d in ipairs(st.board.directors) do
                    if type(d) == "table" then
                        local req = type(d.req) == "table" and d.req or nil
                        print(string.format(
                            "Dir[%s] seated=%s mood=%s reqSt=%s keep=%s prog=%s text=%s",
                            tostring(d.id), tostring(d.seated), tostring(d.mood),
                            req and tostring(req.st) or "nil",
                            req and tostring(req.keep) or "nil",
                            req and tostring(req.prog) or "nil",
                            req and tostring(req.text) or ""
                        ))
                    end
                end
            end
            if type(st.board.rival) == "table" then
                local r = st.board.rival
                print(string.format(
                    "Rival: %s | prod=%s reg=%s str=%s war=%s adCost=%s buyCost=%s",
                    tostring(r.name), tostring(r.product), tostring(r.region),
                    tostring(r.strength), tostring(r.war), tostring(r.adCost), tostring(r.buyCost)
                ))
            end
        end
        print("=== [CorporateHub] NPC HOLDINGS (ONE-SHOT SWING) ===")
        local fee = tonumber(GameConfig.SHARE_FEE) or 0.0025
        for sym, h in pairs(Stock.extractHoldings(st.holdings)) do
            local netPct = (h.cost > 0) and ((((h.value * (1 - fee)) / h.cost) - 1) * 100) or 0
            print(string.format(
                "Hold[%s] key=%s shares=%d avg=%s now=%s val=%s cost=%s net=%.2f%%",
                sym, tostring(h.key), h.shares, formatSharePrice(h.avgPrice), formatSharePrice(h.price), formatMoney(h.value), formatMoney(h.cost), netPct
            ))
        end
        print("=== [CorporateHub] PROXY / PLAYER HOLDINGS (PERMANENT HOLD) ===")
        local proxyHeld, proxyCnt, proxyVal = Stock.extractProxyHoldings(st.holdings)
        print(string.format("AutoBuyProxy=%s | Whitelist=%q | Held=%d (%s)", tostring(Settings.AutoBuyProxy), tostring(Settings.ProxyWhitelist), proxyCnt, formatMoney(proxyVal)))
        for key, ph in pairs(proxyHeld) do
            print(string.format("ProxyHold[%s] sym=%s name=%s shares=%d val=%s", key, ph.sym, ph.name, ph.shares, formatMoney(ph.value)))
        end
    end
    print("=== [CorporateHub] SUB TELEMETRY ===")
    for cid, t in pairs(Runtime.SubTelemetry) do
        print(string.format(
            "Sub[%s] %s | cash=%s needMax=%s debt=%s stock=%s pen=%s units=%d/%d minT=%d maxT=%d upg=%d maxed=%s",
            tostring(cid), tostring(t.name), formatMoney(t.cash), formatMoney(t.estMaxOutCost or 0),
            formatMoney(t.debt), formatMoney(t.npcStockVal or 0), formatMoney(t.penalty),
            tonumber(t.totalUnits) or 0, tonumber(t.maxUnits) or 80,
            tonumber(t.minOwnedTier) or 0, tonumber(t.maxOwnedTier) or 0,
            tonumber(t.upgradableCount) or 0, tostring(t.isFullyMaxed)
        ))
    end
    local npcPrices = Stock.getMarketPrices(true)
    print("=== [CorporateHub] NPC MARKET SNAPSHOT ===")
    if type(npcPrices) == "table" then
        for sym, info in pairs(npcPrices) do
            print(string.format("NPC[%s] key=%s price=%s base=%s ratio=%.0f%% chg=%.2f%%", sym, info.key, formatSharePrice(info.price), formatSharePrice(info.base), info.ratio * 100, info.change * 100))
        end
    end
    print("=== [CorporateHub] ALL REMOTES ===")
    for _, rName in ipairs(Auto.getAllRemoteNames()) do
        print("Remote:", rName)
    end
    pushLog("Dumped State, IPO, Proxy, Empire, Legacy & Board ke F9")
end)

do
    local LogBox = mk("Frame", {
        BackgroundColor3 = Theme.CardDark,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Size = UDim2.new(1, 0, 0, 155),
    }, PageMisc)
    addCorner(LogBox, 7)
    addStroke(LogBox, Theme.Border, 1)

    UI.LogLabel = mk("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 8),
        Size = UDim2.new(1, -20, 1, -16),
        Font = Enum.Font.Code,
        Text = "[Ready] Corporate Hub initialized (" .. USER_ID_TAG .. ").",
        TextColor3 = Theme.SubText,
        TextSize = 12,
        LineHeight = 1.15,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextWrapped = true,
    }, LogBox)
end

selectTab("Auto")

-- ==========================================
-- LIVE 3-4 DIRECTOR MOOD, CASH-FLOOR, NO-DEBT & RIVAL UI REFRESHER (ANTI-FLICKER)
-- ==========================================
refreshDirectorMoodUI = function(state)
    if Runtime.IsCyclingSubs then return end
    if type(state) ~= "table" or not UI.DirectorMoodLabel or not UI.DirectorMoodLabel.Parent then return end
    local dirInfo = LogicHelper.extractDirectors(state)
    local hasRival = (type(state.board) == "table" and type(state.board.rival) == "table")
    local rivalSuffix = hasRival and " · 🦈Rival" or ""
    local holdFloor = Settings.KeepDirectorMood and (tonumber(Runtime.DirectorCashFloor.main) or 0) or 0
    local holdSuffix = (holdFloor > 0) and (" · Hold " .. formatMoney(holdFloor)) or ""
    local noDebtSuffix = (Settings.KeepDirectorMood and Runtime.DirectorNoDebtHold) and " · NoDebt" or ""

    if #dirInfo.list > 0 then
        local color = Theme.Green
        local tag = dirInfo.perk and "PERK +5%" or "BAGUS"
        if dirInfo.lowestMood < 40 then
            color = Theme.Red
            tag = "BAHAYA"
        elseif dirInfo.lowestMood < dirInfo.perkAt then
            color = Theme.Gold
            tag = "NAIKKAN"
        end
        UI.DirectorMoodLabel.Text = string.format(
            "Board %dD [%s]: %s%s%s%s",
            dirInfo.seatedCount, tag, dirInfo.summary, holdSuffix, noDebtSuffix, rivalSuffix
        )
        UI.DirectorMoodLabel.TextColor3 = color
    elseif type(state.board) == "table" and state.board.formed ~= true then
        local startsIn = math.max(0, math.floor(tonumber(state.board.startsIn) or 0))
        UI.DirectorMoodLabel.Text = string.format("Boardroom: Terbentuk dalam %d tick", startsIn)
        UI.DirectorMoodLabel.TextColor3 = Theme.Muted
    elseif state.isSub ~= true then
        UI.DirectorMoodLabel.Text = "Boardroom: Menunggu data 3-4 Directors..."
        UI.DirectorMoodLabel.TextColor3 = Theme.Muted
    end
end

-- ==========================================
-- PROJECTION ENGINE (EVENT-DRIVEN, PRESTIGE-SAFE, ZERO FPS DROP)
-- ==========================================
local function getGroupTotals(state)
    local totalWorth = tonumber(state.groupWorth) or tonumber(state.netWorth) or 0
    local activeProfit = (type(state.pnl) == "table" and tonumber(state.pnl.net)) or 0
    local totalProfit = activeProfit
    local companyCount = 1

    local grp = type(state.group) == "table" and state.group or nil
    if grp and type(grp.companies) == "table" and #grp.companies > 0 then
        local sumP = 0
        local validCount = 0
        for _, comp in ipairs(grp.companies) do
            if type(comp) == "table" then
                validCount = validCount + 1
                sumP = sumP + (tonumber(comp.profit) or 0)
            end
        end
        if validCount > 0 then
            companyCount = validCount
            if validCount > 1 or sumP ~= 0 then
                totalProfit = sumP
            end
        end
    end

    return totalWorth, totalProfit, companyCount
end

local function recordWorthSample(state)
    if type(state) ~= "table" or state.hasCompany ~= true then return end
    if Runtime.IsCyclingSubs or state.isSub == true then return end

    local tickVal = tonumber(state.tick)
    local curWorth = tonumber(state.groupWorth) or tonumber(state.netWorth) or 0
    local now = os.clock()

    if Runtime.LastProjTick == nil or (tickVal and tickVal < Runtime.LastProjTick) then
        Runtime.LastProjTick = tickVal
        Runtime.LastProjWorth = curWorth
        Runtime.LastProjTime = now
        Runtime.EmaDeltaPerTick = nil
        Runtime.SampleCount = 0
        return
    end

    if tickVal and tickVal > Runtime.LastProjTick and (now - Runtime.LastProjTime) >= 15 then
        local dticks = math.max(1, tickVal - Runtime.LastProjTick)
        local rawDelta = (curWorth - (Runtime.LastProjWorth or curWorth)) / dticks
        local _, groupProfit = getGroupTotals(state)

        local baseRef = math.max(math.abs(groupProfit) * 5, math.abs(curWorth) * 0.25, 10000)
        local deltaPerTick = math.clamp(rawDelta, -baseRef, baseRef)

        if Runtime.EmaDeltaPerTick == nil then
            Runtime.EmaDeltaPerTick = deltaPerTick
        else
            Runtime.EmaDeltaPerTick = (Runtime.EmaDeltaPerTick * 0.6) + (deltaPerTick * 0.4)
        end
        Runtime.SampleCount = Runtime.SampleCount + 1
        Runtime.LastProjTick = tickVal
        Runtime.LastProjWorth = curWorth
        Runtime.LastProjTime = now
    end
end

refreshProjectionUI = function(state)
    if Runtime.IsCyclingSubs then return end
    if type(state) ~= "table" or not UI.Proj.CurrentWorth then return end

    local curWorth, groupProfit, companyCount = getGroupTotals(state)
    local ratePerTick = groupProfit
    local modeNote = ""

    if Settings.ProjMode == "Trend" then
        if Runtime.EmaDeltaPerTick ~= nil and Runtime.SampleCount >= 1 then
            ratePerTick = Runtime.EmaDeltaPerTick
            modeNote = string.format(
                "Basis: Tren aktual rata-rata (%d tick tercatat) · Profit grup: %s%s/tick (%d prsh)",
                Runtime.SampleCount,
                groupProfit >= 0 and "+" or "",
                formatMoney(groupProfit),
                companyCount
            )
        else
            modeNote = string.format(
                "Basis: Profit grup (%d prsh) · Menunggu tick berikutnya untuk tren aktual...",
                companyCount
            )
        end
    else
        modeNote = string.format(
            "Basis: Total profit %d perusahaan saat ini (stabil tanpa asumsi tambahan unit).",
            companyCount
        )
    end

    UI.Proj.CurrentWorth.Text = formatMoney(curWorth)
    UI.Proj.RatePerTick.Text = (ratePerTick >= 0 and "+" or "") .. formatMoney(ratePerTick)
    UI.Proj.RatePerTick.TextColor3 = ratePerTick > 0 and Theme.Green or (ratePerTick < 0 and Theme.Red or Theme.Muted)
    UI.Proj.RateSource.Text = modeNote

    local curRank, nextRank = getRankInfo(curWorth)
    if nextRank then
        local span = math.max(1, nextRank.worth - curRank.worth)
        local pct = math.clamp((curWorth - curRank.worth) / span, 0, 1)
        local remaining = math.max(0, nextRank.worth - curWorth)

        UI.Proj.RankHeader.Text = string.format("%s  →  %s (%s)", curRank.name, nextRank.name, formatMoney(nextRank.worth))
        UI.Proj.RankBarFill.Size = UDim2.fromScale(pct, 1)
        UI.Proj.RankBarFill.BackgroundColor3 = pct >= 0.8 and Theme.Gold or Theme.Green

        if ratePerTick > 0 then
            local ticksNeeded = math.ceil(remaining / ratePerTick)
            UI.Proj.RankMeta.Text = string.format(
                "Progres: %.1f%%  ·  Kurang %s  ·  Est. tembus: ~%d tick (%s)",
                pct * 100,
                formatMoney(remaining),
                ticksNeeded,
                formatDurationFromTicks(ticksNeeded)
            )
        else
            UI.Proj.RankMeta.Text = string.format(
                "Progres: %.1f%%  ·  Kurang %s  ·  Naikkan profit agar bisa dihitung ETA",
                pct * 100,
                formatMoney(remaining)
            )
        end
    else
        UI.Proj.RankHeader.Text = curRank.name .. "  (RANK MAKSIMAL!)"
        UI.Proj.RankBarFill.Size = UDim2.fromScale(1, 1)
        UI.Proj.RankBarFill.BackgroundColor3 = Theme.Gold
        UI.Proj.RankMeta.Text = "Selamat! Kamu sudah mencapai pangkat tertinggi di game."
    end

    local maxAbsDelta = math.max(1, math.abs(ratePerTick * 240))
    for _, row in ipairs(UI.Proj.Rows) do
        local delta = ratePerTick * row.ticks
        local projected = curWorth + delta
        local pctGain = (curWorth > 0) and ((delta / curWorth) * 100) or 0

        row.worthLbl.Text = formatMoney(projected)
        row.worthLbl.TextColor3 = delta >= 0 and Theme.Green or Theme.Red

        local sign = delta >= 0 and "+" or ""
        if curWorth > 0 then
            row.deltaLbl.Text = string.format("%s%s  (%s%.1f%%)", sign, formatMoney(delta), sign, pctGain)
        else
            row.deltaLbl.Text = string.format("%s%s", sign, formatMoney(delta))
        end

        local barRatio = math.clamp(math.abs(delta) / maxAbsDelta, 0.04, 1)
        row.bar.Size = UDim2.fromScale(barRatio, 1)
        row.bar.BackgroundColor3 = delta >= 0 and Theme.Accent or Theme.Red
    end

    local customTicks = tonumber(Settings.ProjCustomTicks) or 100
    local customDelta = ratePerTick * customTicks
    local customProj = curWorth + customDelta
    local customRank = getRankInfo(customProj)
    local cSign = customDelta >= 0 and "+" or ""

    UI.Proj.CustomTitle.Text = string.format(
        "SIMULASI +%d TICK  (%s)",
        customTicks,
        string.upper(formatDurationFromTicks(customTicks))
    )
    UI.Proj.CustomWorth.Text = formatMoney(customProj)
    UI.Proj.CustomWorth.TextColor3 = customDelta >= 0 and Theme.Green or Theme.Red
    UI.Proj.CustomDetail.Text = string.format(
        "Tambahan: %s%s  ·  Perkiraan Pangkat: %s",
        cSign,
        formatMoney(customDelta),
        customRank.name
    )
end

-- ==========================================
-- AUTO-LOAD PER-ACCOUNT SAVED CONFIG ON STARTUP
-- ==========================================
pcall(ConfigMgr.load, UIControls, Main, updateResponsiveScale, false)
if Settings.AutoTakeLoan and Settings.AutoRepayLoan then
    Settings.AutoRepayLoan = false
    if UIControls.AutoRepayLoan then UIControls.AutoRepayLoan.set(false, false) end
end
if not Settings.KeepDirectorMood then
    Runtime.DirectorCashFloor.main = 0
    Runtime.DirectorNoDebtHold = false
end
if not Settings.AutoMegaproject or (Settings.AutoSellEmpire and Settings.AutoSellEmpireMode ~= "Max24") then
    Runtime.MainNeedsEmpireCash = false
end

-- ==========================================
-- STATE SYNC, TICK CLOCK & ANTI-AFK (DUAL FALLBACK)
-- ==========================================
local function refreshStatsUI(state)
    if Runtime.IsCyclingSubs then return end
    if type(state) ~= "table" then return end
    local cash = tonumber(state.cash) or 0
    local worth = tonumber(state.groupWorth) or tonumber(state.netWorth) or 0
    local profit = (type(state.pnl) == "table" and tonumber(state.pnl.net)) or 0

    if UI.CashLabel then
        UI.CashLabel.Text = formatMoney(cash)
        UI.CashLabel.TextColor3 = cash < 0 and Theme.Red or Theme.Green
    end
    if UI.WorthLabel then
        UI.WorthLabel.Text = formatMoney(worth)
    end
    if UI.ProfitLabel then
        UI.ProfitLabel.Text = (profit >= 0 and "+" or "") .. formatMoney(profit)
        UI.ProfitLabel.TextColor3 = profit >= 0 and Theme.Green or Theme.Red
    end
end

local function acceptNewState(newState)
    if type(newState) ~= "table" then return end
    Runtime.LatestState = newState
    Runtime.LastStateTime = os.clock()
    Runtime.LocalSpentCash = 0
    Runtime.LocalSpentMain = 0
    Runtime.LocalSpentCid = getCid(newState)
    if newState.isSub == true then
        LogicHelper.recordSubTelemetry(newState)
    elseif not Runtime.IsCyclingSubs then
        pcall(Auto.syncDirectorCashFloor, newState)
    end
    recordWorthSample(newState)
    refreshStatsUI(newState)
    refreshDirectorMoodUI(newState)
    refreshProjectionUI(newState)
    if not Runtime.IsCyclingSubs then
        pcall(Stock.refreshMonitorUI, newState)
    end
end

Runtime.OnStateRefreshed = acceptNewState

local StateEvent = getRemote("State")
if StateEvent and StateEvent:IsA("RemoteEvent") then
    addConn(StateEvent.OnClientEvent:Connect(acceptNewState))
end

addConn(LocalPlayer.Idled:Connect(function()
    if not Settings.AntiAFK then return end
    local okVU = false
    if S.VirtualUser then
        okVU = pcall(function()
            S.VirtualUser:CaptureController()
            S.VirtualUser:ClickButton2(Vector2.new())
        end)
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
    local st = safeInvoke("GetState")
    if type(st) == "table" then
        acceptNewState(st)
        pushLog("Connected: " .. tostring(st.name or "Company"))
        task.delay(0.5, function()
            if Runtime.Alive and Runtime.LatestState then
                local prices = Stock.getMarketData(true)
                pcall(Stock.refreshMonitorUI, Runtime.LatestState, prices)
            end
        end)
    end
end)

-- Lightweight 1s Tick Countdown + Smart Ad Closer Loop
task.spawn(function()
    while Runtime.Alive do
        local nextTick = S.ReplicatedStorage:GetAttribute("NextTick")
        if type(nextTick) == "number" and UI.TickLabel then
            local left = math.clamp(math.ceil(nextTick - workspace:GetServerTimeNow()), 0, GameConfig.TICK_SECONDS or 30)
            UI.TickLabel.Text = tostring(left) .. "s"
            UI.TickLabel.TextColor3 = left <= 3 and Theme.Green or Theme.Gold
        end
        if Settings.AutoCloseAd then
            pcall(Auto.closeFinishedAds)
        else
            Runtime.AdCurrentlyOpen = false
        end
        task.wait(1)
    end
end)

-- Main Automation Loop (Fix #3: SellEmpire Prioritas Sebelum Belanja + Fix #10: Pengingat Mode Sub Manual)
task.spawn(function()
    while Runtime.Alive do
        if type(Runtime.LatestState) ~= "table" or (os.clock() - Runtime.LastStateTime) > 45 then
            local fetched = safeInvoke("GetState")
            if type(fetched) == "table" then
                acceptNewState(fetched)
            end
        end

        if not Settings.AutoBuild then
            table.clear(Runtime.SavingForTier)
        end
        if not Settings.KeepDirectorMood then
            Runtime.DirectorCashFloor.main = 0
            Runtime.DirectorNoDebtHold = false
        end
        if not Settings.AutoMegaproject or (Settings.AutoSellEmpire and Settings.AutoSellEmpireMode ~= "Max24") then
            Runtime.MainNeedsEmpireCash = false
        end

        -- Fix #10: Pengingat ringan (1x/60s) jika user sedang membuka Sub secara manual saat AutoCycleSubs OFF
        local curSt = getFreshState()
        if curSt and curSt.isSub == true and not Settings.AutoCycleSubs then
            local hasMainFeature = Settings.AutoIPO or Settings.AutoBoardroom or Settings.KeepDirectorMood
                or Settings.AutoMegaproject or Settings.AutoSellEmpire or Settings.AutoBuyProxy
                or Settings.AutoBuySubs or Settings.AutoFundSubs or Settings.AutoSellSubs
            if hasMainFeature and not onCooldown("SubManualWarn", 60) then
                pushLog("Info: Kamu di Sub (AutoCycleSubs OFF) - fitur Main jeda sementara.")
            end
        end

        local function runStep(enabled, fn)
            if not enabled or not Runtime.Alive then return end
            local st = getFreshState()
            if st then
                pcall(fn, st)
            end
        end

        -- 1. Cek Auto SellEmpire() PALING AWAL sebelum belanja (Fix #3: 0 buang kas ke Megaproject/Build saat sudah siap Prestige)
        local soldEmpire = false
        if Settings.AutoSellEmpire and Runtime.Alive then
            local st = getFreshState()
            if st then
                local okSell, didSell = pcall(Auto.checkAndSellEmpire, st)
                if okSell and didSell == true then
                    soldEmpire = true
                end
            end
        end

        if not soldEmpire then
            -- 2. Sinkronkan Cash Floor & No-Debt Hold Finance Director
            runStep(Settings.KeepDirectorMood, Auto.syncDirectorCashFloor)

            -- 3. Klaim gratis, iklan & Auto IPO ($1M GoPublic)
            runStep(Settings.AutoDailyGoals, Auto.claimDailyAndGoals)
            runStep(Settings.AutoFreeRewards, Auto.claimFreeRewards)
            runStep(Settings.AutoAds, Auto.watchAds)
            runStep(Settings.AutoIPO, Auto.goPublic)

            -- 4. Manajemen Utang Bank (Full Repay ATAU Cicil Berkala + Auto Utang 100% Zero Ping-Pong)
            if Settings.AutoRepayLoan then
                runStep(true, Auto.repayLoan)
            else
                runStep(Settings.SmartGradualRepay, Auto.smartGradualRepay)
                runStep(Settings.AutoTakeLoan, Auto.autoTakeLoan)
            end

            -- 5. Kontrak anti-penalty & harga smooth
            runStep(Settings.AutoContracts, Auto.acceptContracts)
            runStep(Settings.AutoPricing, Auto.optimizeStorePrices)

            -- 6. Boardroom (CEO Inbox, Rival & Request 3-4 Director termasuk SL Shareholder Rep)
            runStep(Settings.AutoBoardroom, Auto.handleBoardroom)
            runStep(Settings.KeepDirectorMood, Auto.maintainDirectorMoods)

            -- 7. Proxy IPO Auto-Buyer (Prioritas sebelum NPC/Build) & One-Shot NPC Swing (Zero DCA)
            runStep(Settings.AutoBuyProxy, Stock.runProxyBuyer)
            runStep(Settings.AutoStocks, Stock.runTrader)

            -- 8. Ekspansi Multi-Region (3x burst), Upgrade, R&D & Megaprojects (24/24)
            runStep(Settings.AutoBuild, Auto.autoBuild)
            runStep(Settings.AutoUpgrade, Auto.upgradeUnits)
            runStep(Settings.AutoResearch, Auto.buyResearch)
            runStep(Settings.AutoMegaproject, Auto.buildMegaprojects)

            -- 9. Subsidiari Paralel (HQ ME 15%): jual/beli -> cycle (utang + kontrak + pricing + One-Shot Swing + build/upgrade + sweep maxed) -> transfer 2 arah
            runStep(Settings.AutoSellSubs, Auto.autoSellSubsidiary)
            runStep(Settings.AutoBuySubs, Auto.autoBuySubsidiary)
            runStep(Settings.AutoCycleSubs, Auto.cycleCompanies)
            runStep(Settings.AutoFundSubs, Auto.autoFundSubsidiaries)
        end

        task.wait(Settings.LoopDelay)
    end
end)

-- Full Zero-Leak Cleanup Function
local function cleanup()
    if not Runtime.Alive then return end
    Runtime.Alive = false
    Runtime.OnStateRefreshed = nil
    Runtime.DirectorCashFloor.main = 0
    Runtime.DirectorNoDebtHold = false
    Runtime.MainIsMaxed = false
    Runtime.MainNeedsEmpireCash = false
    Runtime.CachedRawMarket = nil
    Runtime.CachedMarket = nil

    for conn in pairs(ActiveDragConns) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(ActiveDragConns)

    for _, page in pairs(TabPages) do
        if page and page.Parent then
            page.ScrollingEnabled = true
        end
    end

    if Settings.SaveConfig then
        pcall(ConfigMgr.save, Main, true)
    end

    if Runtime.RenderingDisabled then
        pcall(function()
            S.RunService:Set3dRenderingEnabled(true)
        end)
    end

    if vpConn then
        pcall(function() vpConn:Disconnect() end)
        vpConn = nil
    end

    for _, conn in ipairs(Runtime.Connections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(Runtime.Connections)

    if ScreenGui and ScreenGui.Parent then
        ScreenGui:Destroy()
    end
end

Env.__CorporateHubCleanup = cleanup
addConn(CloseBtn.Activated:Connect(cleanup))
