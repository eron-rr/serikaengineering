--// [Operation Z-Day] Universal Full Auto + Mouse FOV + High-HP Closest + Auto Skill Q + Auto Ulti E + Auto Swap 1↔2 + Zoom + Instant Prompt + No Anim
--// - Compatible semua executor PC & Mobile (Solara, Xeno, Wave, Delta, Arceus X, Codex, Real, Vega X, dll.)
--// - Autoexec-safe, 100% pcall-guarded, embedded fallback DB dari Shared.Config.Weapons, Abilities & Zombies
--// - Auto Skill Q ([H]): sinkron AbilityQReady + Hud.slotState("Q") + jarak asli Shared.Config.Abilities
--// - Mouse FOV ([T] + [-] [+]): mengikuti kursor mouse, atau OFF untuk mode 360° penuh
--// - Prioritas target (FOV & No-FOV): jarak terdekat ke karakter dulu, lalu utamakan HP terbesar di sekitar karakter
--// - Fix karakter jalan sendiri saat nembak (Anti-Drift + non-combat Client excluded)
--// - Fitur Zoom ([X]), Instant Prompt ([B]), No Animasi Tembak/Reload ([N]), Auto Swap 1-2 ([F10]) + BG Reload
--// - Filter zombie mati + HP Bar 0 + Anti ZY_Thralls + Anti Crew NPC tertanam permanen (tanpa tombol)
--// Hotkey: [F1] Shoot | [F2] Headshot | [F3] Reload | [F4] NoRecoil | [F5] Ulti(E) | [H] Skill(Q) | [F10] Swap | [B] Prompt | [N] NoAnim | [T] MouseFOV | [X] Zoom | [RightShift] Hide/Show

if not game:IsLoaded() then
	pcall(function() game.Loaded:Wait() end)
end

local function safeGetService(name)
	local ok, svc = pcall(function() return game:GetService(name) end)
	return ok and svc or nil
end

local Players                = safeGetService("Players")
local RunService             = safeGetService("RunService")
local UserInputService       = safeGetService("UserInputService")
local GuiService             = safeGetService("GuiService")
local ReplicatedStorage      = safeGetService("ReplicatedStorage")
local VirtualInputManager    = safeGetService("VirtualInputManager")
local ProximityPromptService = safeGetService("ProximityPromptService")

if not Players or not RunService or not UserInputService or not ReplicatedStorage then
	return
end

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
	task.wait(0.1)
	LocalPlayer = Players.LocalPlayer
end

local Camera  = workspace.CurrentCamera
local clockFn = (os and os.clock) or tick
local spawnFn = (task and task.spawn) or spawn
local waitFn  = (task and task.wait) or wait
local deferFn = (task and task.defer) or spawnFn

--// Global environment aman (getgenv fallback ke _G)
local env = _G
pcall(function()
	if typeof(getgenv) == "function" then
		local g = getgenv()
		if typeof(g) == "table" then env = g end
	end
end)

for _, oldStop in ipairs({
	"_ZDayUniversalCombatStop", "_ZDayNativeStop", "_ZDayAuditedStop",
	"_ZDayWeaponAutoStop", "_ZDayFullAutoStop", "_ZDayCombatStop", "_ZDayCleanStop",
}) do
	if typeof(env[oldStop]) == "function" then
		pcall(env[oldStop])
	end
end

--// =========================================================================
--// KONFIGURASI (SEMUA COMBAT & UTILITY LANGSUNG ON, ZOOM SIAP PAKAI DI [X])
--// =========================================================================
local CONFIG = {
	AutoShoot = true,
	AutoHeadshot = true,          -- Silent headshot + tracking crosshair (kamera bebas)
	AutoReload = true,
	NoRecoil = true,              -- Zero Recoil, Spread & PelletSpread di Shared.Config.Weapons
	AutoUlti = true,              -- Otomatis tekan E hanya saat slot E 100% READY & ada target
	AutoSkillQ = true,            -- Otomatis tekan Q sesuai AbilityQReady & jarak ability di Config.Abilities
	AutoSwap = true,              -- Otomatis tukar Slot 1 ↔ Slot 2 saat peluru habis
	BgReload = true,              -- Coba tembak Reload ke server tepat sebelum swap (auto-detect WORK/STRICT)
	InstantPrompt = true,         -- Semua ProximityPrompt langsung 0 detik (tanpa tahan tombol)
	NoAnim = true,                -- Hilangkan animasi tembak & reload (viewmodel kick + Animator tracks)
	MouseFOV = true,              -- ON = target di dalam lingkaran Mouse FOV | OFF = Full 360°
	MouseFOVRadius = 200,         -- Radius Mouse FOV (pixel, bisa diatur 60 - 500 di panel)
	HighHpNearBand = 32,          -- Klaster jarak dekat (stud) untuk prioritas HP besar vs jarak terdekat
	Zoom = false,                 -- Toggle Zoom FOV ([X] atau tombol di panel)
	ZoomFOV = 35,                 -- Nilai FOV saat Zoom ON (15 = zoom dekat, 115 = wide)
	MaxCameraZoom = 120,          -- Buka batas scroll-out kamera 3rd-person
	BgReloadPreSwapDelay = 0.05,  -- Jeda 50ms antara sinyal Reload & ganti slot
	SwapCooldown = 0.60,          -- Jeda aman agar equip selesai sebelum cek peluru lagi
	IdleReloadDelay = 1.1,        -- Jika tidak ada zombie selama 1.1 detik, isi ulang senjata yang kosong
	MaxDistance = 360,            -- Jarak maksimum default (mengikuti Range senjata)
	LeadFactor = 0.025,           -- Prediksi gerak tipis untuk Runner / Swarmer
	ObstacleClearance = 0.15,     -- Radius clearance anti serempet punggung bukit/ujung tembok
	FireHoldBuffer = 0.025,       -- Buffer tipis 25ms khusus mode Auto
	CrosshairSmooth = 0.65,       -- Kecepatan crosshair menempel ke kepala
	ReloadAtAmmo = 0,             -- Auto swap/reload saat peluru <= nilai ini
	UltiCooldown = 2.5,           -- Jeda minimum antar tekan E
	SkillQCooldown = 1.5,         -- Debounce antar tekan Q agar tidak double-press
}

--// =========================================================================
--// FALLBACK DATABASE LENGKAP DARI DUMP (Weapons, Abilities Q & E, Zombies)
--// =========================================================================
local FALLBACK_WEAPONS = {
	-- Rifles (Slot 1)
	["M16A2"]             = { Slot = 1, Mode = "Burst",  RPM = 750,  Reload = 1.68, Mag = 36,  Range = 800,  BurstDelay = 0.28 },
	["AK-74N"]            = { Slot = 1, Mode = "Auto",   RPM = 440,  Reload = 1.71, Mag = 30,  Range = 700 },
	["FAMAS F1"]          = { Slot = 1, Mode = "Burst",  RPM = 850,  Reload = 1.80, Mag = 30,  Range = 800,  BurstDelay = 0.28 },
	["M1 GARAND"]         = { Slot = 1, Mode = "Semi",   RPM = 300,  Reload = 1.68, Mag = 8,   Range = 900 },
	["M4A1"]              = { Slot = 1, Mode = "Auto",   RPM = 525,  Reload = 1.62, Mag = 35,  Range = 700 },
	["G36C"]              = { Slot = 1, Mode = "Auto",   RPM = 560,  Reload = 1.53, Mag = 40,  Range = 600 },
	["AUG A3"]            = { Slot = 1, Mode = "Auto",   RPM = 540,  Reload = 1.71, Mag = 42,  Range = 600 },
	["FN FAL"]            = { Slot = 1, Mode = "Auto",   RPM = 390,  Reload = 1.74, Mag = 20,  Range = 850 },
	["MCX SD"]            = { Slot = 1, Mode = "Auto",   RPM = 520,  Reload = 1.65, Mag = 35,  Range = 650 },
	["AS VAL"]            = { Slot = 1, Mode = "Auto",   RPM = 650,  Reload = 1.65, Mag = 35,  Range = 650 },
	["ACR"]               = { Slot = 1, Mode = "Auto",   RPM = 530,  Reload = 1.68, Mag = 35,  Range = 650 },
	["TAVOR X95"]         = { Slot = 1, Mode = "Auto",   RPM = 530,  Reload = 1.74, Mag = 35,  Range = 650 },
	["SCAR-H"]            = { Slot = 1, Mode = "Auto",   RPM = 420,  Reload = 1.74, Mag = 20,  Range = 850 },
	["VOLTAIC"]           = { Slot = 1, Mode = "Auto",   RPM = 620,  Reload = 1.62, Mag = 40,  Range = 650 },
	["MAULER"]            = { Slot = 1, Mode = "Semi",   RPM = 330,  Reload = 1.98, Mag = 12,  Range = 850 },
	["HEARTSEEKER"]       = { Slot = 1, Mode = "Auto",   RPM = 600,  Reload = 1.68, Mag = 40,  Range = 650 },
	["PRISM"]             = { Slot = 1, Mode = "Auto",   RPM = 600,  Reload = 1.68, Mag = 40,  Range = 650 },
	["ARGENT"]            = { Slot = 1, Mode = "Semi",   RPM = 360,  Reload = 1.68, Mag = 12,  Range = 900 },
	-- SMGs (Slot 1)
	["MP5"]               = { Slot = 1, Mode = "Auto",   RPM = 540,  Reload = 1.50, Mag = 30,  Range = 400 },
	["UZI"]               = { Slot = 1, Mode = "Auto",   RPM = 560,  Reload = 1.44, Mag = 32,  Range = 400 },
	["UMP45"]             = { Slot = 1, Mode = "Auto",   RPM = 450,  Reload = 1.56, Mag = 30,  Range = 400 },
	["THOMPSON"]          = { Slot = 1, Mode = "Auto",   RPM = 480,  Reload = 1.62, Mag = 30,  Range = 400 },
	["SKORPION"]          = { Slot = 1, Mode = "Auto",   RPM = 850,  Reload = 1.32, Mag = 20,  Range = 400 },
	["MAC-10"]            = { Slot = 1, Mode = "Auto",   RPM = 900,  Reload = 1.44, Mag = 32,  Range = 400 },
	["VECTOR"]            = { Slot = 1, Mode = "Auto",   RPM = 675,  Reload = 1.38, Mag = 33,  Range = 350 },
	["MP7A1"]             = { Slot = 1, Mode = "Auto",   RPM = 660,  Reload = 1.44, Mag = 40,  Range = 400 },
	["P90"]               = { Slot = 1, Mode = "Auto",   RPM = 640,  Reload = 1.56, Mag = 50,  Range = 400 },
	["PP-19 BIZON"]       = { Slot = 1, Mode = "Auto",   RPM = 640,  Reload = 1.56, Mag = 64,  Range = 400 },
	["SIG MPX"]           = { Slot = 1, Mode = "Auto",   RPM = 675,  Reload = 1.38, Mag = 30,  Range = 350 },
	["STINGER"]           = { Slot = 1, Mode = "Auto",   RPM = 780,  Reload = 1.74, Mag = 60,  Range = 350 },
	["BLACKSTAR"]         = { Slot = 1, Mode = "Auto",   RPM = 780,  Reload = 1.44, Mag = 40,  Range = 350 },
	["BANSHEE"]           = { Slot = 1, Mode = "Auto",   RPM = 780,  Reload = 1.44, Mag = 40,  Range = 350 },
	["HELIX"]             = { Slot = 1, Mode = "Auto",   RPM = 780,  Reload = 1.44, Mag = 52,  Range = 350 },
	["CERBERUS"]          = { Slot = 1, Mode = "Auto",   RPM = 720,  Reload = 1.44, Mag = 60,  Range = 350 },
	-- Shotguns (Slot 1)
	["M870"]              = { Slot = 1, Mode = "Pump",   RPM = 72,   Reload = 0.08, ShellTime = 0.17, Mag = 6,  Range = 180 },
	["SAWED-OFF"]         = { Slot = 1, Mode = "Semi",   RPM = 260,  Reload = 1.02, Mag = 2,   Range = 140 },
	["SPAS-12"]           = { Slot = 1, Mode = "Pump",   RPM = 80,   Reload = 0.09, ShellTime = 0.17, Mag = 8,  Range = 180 },
	["AA-12"]             = { Slot = 1, Mode = "Auto",   RPM = 300,  Reload = 1.92, Mag = 8,   Range = 160 },
	["BENELLI M4"]        = { Slot = 1, Mode = "Semi",   RPM = 180,  Reload = 0.09, ShellTime = 0.17, Mag = 7,  Range = 180 },
	["SAIGA-12"]          = { Slot = 1, Mode = "Semi",   RPM = 240,  Reload = 1.71, Mag = 8,   Range = 160 },
	["KSG"]               = { Slot = 1, Mode = "Pump",   RPM = 76,   Reload = 0.09, ShellTime = 0.15, Mag = 14, Range = 180 },
	["STRIKER-12"]        = { Slot = 1, Mode = "Semi",   RPM = 240,  Reload = 0.09, ShellTime = 0.18, Mag = 12, Range = 160 },
	["BILEBURST"]         = { Slot = 1, Mode = "Semi",   RPM = 230,  Reload = 2.16, Mag = 12,  Range = 160 },
	["MAGNETAR"]          = { Slot = 1, Mode = "Semi",   RPM = 230,  Reload = 2.16, Mag = 16,  Range = 160 },
	["AFTERSHOCK"]        = { Slot = 1, Mode = "Pump",   RPM = 76,   Reload = 1.80, Mag = 14,  Range = 300 },
	["THORNBLOOM"]        = { Slot = 1, Mode = "Semi",   RPM = 230,  Reload = 2.16, Mag = 12,  Range = 160 },
	["REVENANT"]          = { Slot = 1, Mode = "Semi",   RPM = 210,  Reload = 0.96, Mag = 4,   Range = 140 },
	-- Snipers (Slot 1)
	["SVD"]               = { Slot = 1, Mode = "Semi",   RPM = 200,  Reload = 1.86, Mag = 10,  Range = 1100 },
	["MOSIN-NAGANT"]      = { Slot = 1, Mode = "Bolt",   RPM = 40,   Reload = 1.68, Mag = 5,   Range = 1200 },
	["SR-25"]             = { Slot = 1, Mode = "Semi",   RPM = 320,  Reload = 1.80, Mag = 20,  Range = 1000 },
	["M14 EBR"]           = { Slot = 1, Mode = "Semi",   RPM = 300,  Reload = 1.86, Mag = 20,  Range = 1000 },
	["L96 SD"]            = { Slot = 1, Mode = "Bolt",   RPM = 46,   Reload = 1.74, Mag = 10,  Range = 1200 },
	["M82A1"]             = { Slot = 1, Mode = "Semi",   RPM = 110,  Reload = 2.28, Mag = 10,  Range = 1200 },
	["M200 INTERVENTION"] = { Slot = 1, Mode = "Bolt",   RPM = 46,   Reload = 1.74, Mag = 7,   Range = 1200 },
	["DOMINION"]          = { Slot = 1, Mode = "Semi",   RPM = 300,  Reload = 1.86, Mag = 15,  Range = 1000 },
	["CRYOSPINE"]         = { Slot = 1, Mode = "Bolt",   RPM = 50,   Reload = 1.74, Mag = 5,   Range = 1200 },
	["SUNDERLANCE"]       = { Slot = 1, Mode = "Charge", RPM = 90,   Reload = 1.98, Mag = 6,   Range = 1200, ChargeTime = 1.0 },
	["CHRONOS"]           = { Slot = 1, Mode = "Bolt",   RPM = 50,   Reload = 1.74, Mag = 10,  Range = 1200 },
	-- LMGs (Slot 1)
	["RPK"]               = { Slot = 1, Mode = "Auto",   RPM = 470,  Reload = 2.40, Mag = 75,  Range = 750 },
	["NEGEV"]             = { Slot = 1, Mode = "Auto",   RPM = 570,  Reload = 2.88, Mag = 150, Range = 700 },
	["M60"]               = { Slot = 1, Mode = "Auto",   RPM = 550,  Reload = 3.12, Mag = 100, Range = 800 },
	["M249"]              = { Slot = 1, Mode = "Auto",   RPM = 570,  Reload = 2.88, Mag = 100, Range = 700 },
	["PKM"]               = { Slot = 1, Mode = "Auto",   RPM = 500,  Reload = 3.12, Mag = 100, Range = 800 },
	["MG3"]               = { Slot = 1, Mode = "Auto",   RPM = 750,  Reload = 3.12, Mag = 100, Range = 800 },
	["PYREMAW"]           = { Slot = 1, Mode = "Auto",   RPM = 640,  Reload = 3.12, Mag = 120, Range = 700 },
	["GRINDER"]           = { Slot = 1, Mode = "Auto",   RPM = 640,  Reload = 3.12, Mag = 100, Range = 700 },
	["OVERHEART"]         = { Slot = 1, Mode = "Auto",   RPM = 1100, Reload = 0.96, Mag = 100, Range = 600,  IsHeat = true },
	["STARFALL"]          = { Slot = 1, Mode = "Auto",   RPM = 600,  Reload = 3.12, Mag = 120, Range = 700,  IsStarfall = true },
	-- Pistols (Slot 2)
	["HI-POWER"]          = { Slot = 2, Mode = "Semi",   RPM = 450,  Reload = 1.14, Mag = 13,  Range = 450 },
	["DESERT EAGLE"]      = { Slot = 2, Mode = "Semi",   RPM = 210,  Reload = 1.35, Mag = 7,   Range = 500 },
	["FIVE-SEVEN"]        = { Slot = 2, Mode = "Semi",   RPM = 500,  Reload = 1.17, Mag = 20,  Range = 450 },
	["G18"]               = { Slot = 2, Mode = "Auto",   RPM = 640,  Reload = 1.17, Mag = 33,  Range = 380 },
	["MODEL 29"]          = { Slot = 2, Mode = "Semi",   RPM = 150,  Reload = 1.56, Mag = 6,   Range = 500 },
	["AKIMBO M1911"]      = { Slot = 2, Mode = "Semi",   RPM = 520,  Reload = 1.32, Mag = 30,  Range = 420 },
	["MATEBA 6"]          = { Slot = 2, Mode = "Semi",   RPM = 160,  Reload = 1.56, Mag = 6,   Range = 500 },
	["LEECH"]             = { Slot = 2, Mode = "Semi",   RPM = 230,  Reload = 1.56, Mag = 6,   Range = 500 },
	["PATIENT ZERO"]      = { Slot = 2, Mode = "Semi",   RPM = 170,  Reload = 1.56, Mag = 6,   Range = 500 },
	["SOLSTICE"]          = { Slot = 2, Mode = "Auto",   RPM = 900,  Reload = 1.38, Mag = 60,  Range = 420 },
	["RED GIANT"]         = { Slot = 2, Mode = "Semi",   RPM = 200,  Reload = 1.32, Mag = 9,   Range = 500 },
}

--// Fallback lengkap Ability Q (Cooldown-based) dari Shared.Config.Abilities
local FALLBACK_ABILITIES_Q = {
	Adrenaline  = { Range = 180, Aimed = false, Kind = "Buff" },
	BeltFed     = { Range = 180, Aimed = false, Kind = "Buff" },
	CombatStims = { Range = 180, Aimed = false, Kind = "Buff" },
	SonarPulse  = { Range = 110, Aimed = false, Kind = "Pulse" },
	Shockwave   = { Range = 24,  Aimed = true,  Kind = "Cone" },
	Vanish      = { Range = 55,  Aimed = false, Kind = "Buff" },
	TearGas     = { Range = 75,  Aimed = true,  Kind = "Cloud" },
	Rally       = { Range = 180, Aimed = false, Kind = "Buff" },
	Ricochet    = { Range = 180, Aimed = false, Kind = "Buff" },
	Overcharge  = { Range = 180, Aimed = false, Kind = "Buff" },
	Flashover   = { Range = 90,  Aimed = true,  Kind = "Cone" },
	FlashFreeze = { Range = 80,  Aimed = true,  Kind = "Wave" },
	Spit        = { Range = 80,  Aimed = true,  Kind = "Barrage" },
	ShrugOff    = { Range = 14,  Aimed = false, Kind = "Buff" },
	Rend        = { Range = 22,  Aimed = true,  Kind = "Cone" },
	RescueDart  = { Range = 180, Aimed = false, Kind = "Dart", HealTrigger = 0.8 },
	Wail        = { Range = 40,  Aimed = false, Kind = "Wail" },
	Dominate    = { Range = 80,  Aimed = true,  Kind = "Dominate" },
	Prey        = { Range = 140, Aimed = true,  Kind = "Prey" },
	FlareBurst  = { Range = 50,  Aimed = true,  Kind = "Cone" },
	Overclock   = { Range = 140, Aimed = false, Kind = "Buff" },
	ShieldBash  = { Range = 30,  Aimed = true,  Kind = "Bash" },
	Repulse     = { Range = 60,  Aimed = false, Kind = "Cone" },
	Lift        = { Range = 70,  Aimed = true,  Kind = "Lift" },
	Salvage     = { Range = 40,  Aimed = false, Kind = "Buff" },
	SmokeLine   = { Range = 65,  Aimed = true,  Kind = "Barrage" },
	FuseLine    = { Range = 35,  Aimed = true,  Kind = "FuseLine" },
	Spellshot   = { Range = 260, Aimed = false, Kind = "Spellshot" },
	BladeRhythm = { Range = 180, Aimed = false, Kind = "Buff" },
	Surge       = { Range = 140, Aimed = false, Kind = "Surge" },
	Valor       = { Range = 180, Aimed = false, Kind = "Valor" },
}

local FALLBACK_ABILITIES_E = {
	GrenadeBarrage = { Charge = 100, Range = 100, Windup = 0 },
	Juggernaut     = { Charge = 110, Range = 180, Windup = 0 },
	Lazarus        = { Charge = 120, Range = 180, Windup = 0 },
	OverwatchDrone = { Charge = 110, Range = 140, Windup = 0 },
	DragonsBreath  = { Charge = 100, Range = 180, Windup = 0 },
	Decoy          = { Charge = 100, Range = 80,  Windup = 0 },
	FlashBarrage   = { Charge = 100, Range = 90,  Windup = 0 },
	Airstrike      = { Charge = 130, Range = 300, Windup = 0 },
	Deadeye        = { Charge = 110, Range = 220, Windup = 1.0 },
	Thunderstorm   = { Charge = 110, Range = 72,  Windup = 0 },
	Napalm         = { Charge = 115, Range = 300, Windup = 0 },
	Blizzard       = { Charge = 110, Range = 60,  Windup = 0 },
	Meltdown       = { Charge = 110, Range = 46,  Windup = 0 },
	Unbreakable    = { Charge = 110, Range = 120, Windup = 0 },
	Reel           = { Charge = 100, Range = 40,  Windup = 0 },
	Transfusion    = { Charge = 110, Range = 180, Windup = 0 },
	Resonance      = { Charge = 110, Range = 48,  Windup = 0 },
	Legion         = { Charge = 110, Range = 140, Windup = 0 },
	TheHunt        = { Charge = 110, Range = 160, Windup = 0 },
	Daybreak       = { Charge = 120, Range = 50,  Windup = 0 },
	Killbox        = { Charge = 120, Range = 85,  Windup = 0 },
	HoldTheLine    = { Charge = 110, Range = 45,  Windup = 0 },
	IronMaelstrom  = { Charge = 90,  Range = 56,  Windup = 0 },
	EventHorizon   = { Charge = 110, Range = 42,  Windup = 0 },
	JunkWall       = { Charge = 110, Range = 80,  Windup = 0 },
	DropZone       = { Charge = 120, Range = 120, Windup = 0 },
	CaveIn         = { Charge = 120, Range = 30,  Windup = 0 },
	OblivionBolt   = { Charge = 100, Range = 300, Windup = 1.2 },
	CrimsonEdge    = { Charge = 110, Range = 54,  Windup = 0 },
	DeathRay       = { Charge = 110, Range = 150, Windup = 1.0 },
	Sanctuary      = { Charge = 120, Range = 80,  Windup = 0 },
}

--// Data persis dari Shared.Config.Zombies (Base Health + HeadHeight + Boss)
local ZOMBIE_BASE_HEALTH = {
	Swarmer = 22, Runner = 44, Spitter = 80, Leaper = 90, Walker = 100,
	Crawler = 130, Spiker = 150, Howler = 360, Lancer = 380, Bloater = 420,
	Juggernaut = 450, Stormcaller = 520, Avalanche = 650, Ravager = 700,
	Charger = 800, Bombardier = 900, Brute = 1200, MutantPod = 1200,
	Dunemaw = 6500, HiveMind = 7500, Goliath = 9000, Dreadnought = 9000,
	Kahuna = 9000, Progenitor = 52000,
}

local ZOMBIE_HEAD_HEIGHT = {
	Walker = 4.4, Runner = 4.2, Swarmer = 3.8, Brute = 7.9, Ravager = 6.2,
	Juggernaut = 5.1, Spitter = 4.4, Stormcaller = 5.7, Bloater = 6.4,
	Leaper = 4.0, Crawler = 2.6, Howler = 5.5, Bombardier = 7.0, Lancer = 5.3,
	Avalanche = 5.9, Spiker = 4.6, Charger = 2.4, Goliath = 9.4,
	Dreadnought = 3.0, Dunemaw = 15.0, HiveMind = 18.0, Kahuna = 18.4,
	Progenitor = 10.5, MutantPod = 4.5,
}

local BOSS_NAMES = {
	Goliath = true, Dreadnought = true, Dunemaw = true,
	HiveMind = true, Kahuna = true, Progenitor = true, MutantPod = true,
}

local TIER_HEALTH_MUL = { [1] = 1.0, [2] = 2.2, [3] = 4.0 }
local ELITE_BAR_COLOR = Color3.fromRGB(255, 150, 40)
local APEX_BAR_COLOR  = Color3.fromRGB(255, 210, 60)
local IGNORE_STATE    = { [12] = true, [13] = true }

--// =========================================================================
--// RESOLVER AMAN MODUL GAME (TETAP BEBAS ERROR JIKA require() DIBATASI)
--// =========================================================================
local function safeRequire(mod)
	if not mod or not mod:IsA("ModuleScript") then return nil end
	local ok, res = pcall(require, mod)
	return (ok and typeof(res) == "table") and res or nil
end

local Shared       = ReplicatedStorage:FindFirstChild("Shared") or ReplicatedStorage:WaitForChild("Shared", 6)
local ConfigFolder = Shared and Shared:FindFirstChild("Config")

local WeaponsConfig   = safeRequire(ConfigFolder and ConfigFolder:FindFirstChild("Weapons"))
local AbilitiesConfig = safeRequire(ConfigFolder and ConfigFolder:FindFirstChild("Abilities"))
local ZombiesConfig   = safeRequire(ConfigFolder and ConfigFolder:FindFirstChild("Zombies"))
local NetModule       = safeRequire(Shared and Shared:FindFirstChild("Net"))

local function getRemote(name)
	if NetModule and typeof(NetModule.get) == "function" then
		local ok, r = pcall(NetModule.get, name)
		if ok and typeof(r) == "Instance" then return r end
	end
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	return folder and folder:FindFirstChild(name)
end

local KillCreditRemote  = getRemote("KillCredit")
local ZombieEventRemote = getRemote("ZombieEvent")
local ReloadRemote      = getRemote("Reload")

local ClientHud = nil
local ClientGym = nil
local ClientModalModules = {}

pcall(function()
	local ps = LocalPlayer:FindFirstChildOfClass("PlayerScripts")
	local clientFolder = ps and ps:FindFirstChild("Client")
	if not clientFolder then return end

	ClientHud = safeRequire(clientFolder:FindFirstChild("Hud"))
	ClientGym = safeRequire(clientFolder:FindFirstChild("Gym"))

	for _, modName in ipairs({
		"Store", "Menu", "Shop", "Upgrades", "Armory", "Arsenal",
		"Settings", "Guild", "Party", "Play", "Polls", "Rewards",
		"Crates", "StylePicker", "WrapPicker", "Scoreboard",
	}) do
		local req = safeRequire(clientFolder:FindFirstChild(modName))
		if req then
			ClientModalModules[modName] = req
		end
	end
end)

local DISPLAY_TO_WEAPON = {}
for disp, fb in pairs(FALLBACK_WEAPONS) do
	DISPLAY_TO_WEAPON[disp] = {
		Key = disp,
		Name = disp,
		Slot = fb.Slot or 1,
		Mode = fb.Mode,
		RPM = fb.RPM,
		Reload = fb.Reload,
		ShellTime = fb.ShellTime,
		MagSize = fb.Mag,
		Range = fb.Range,
		BurstDelay = fb.BurstDelay,
		ChargeTime = fb.ChargeTime,
		IsHeat = fb.IsHeat == true,
		IsStarfall = fb.IsStarfall == true,
	}
end

if WeaponsConfig then
	for key, tbl in pairs(WeaponsConfig) do
		if typeof(tbl) == "table" and tbl.DisplayName and tbl.Model then
			local dispUpper = string.upper(tbl.DisplayName)
			local shouldWrite = (key ~= "M4A1Blackout") or (DISPLAY_TO_WEAPON[dispUpper] == nil)
			local entry = {
				Key = key,
				Name = tbl.DisplayName,
				Slot = (tbl.Class == "Pistol") and 2 or 1,
				Mode = tbl.Mode or "Auto",
				RPM = tbl.RPM or 600,
				Reload = tbl.EmptyReloadTime or tbl.ReloadTime or 1.6,
				ShellTime = tbl.ShellTime,
				MagSize = tbl.MagSize or 30,
				Range = tbl.Range or CONFIG.MaxDistance,
				BurstDelay = tbl.BurstDelay or 0.28,
				ChargeTime = (tbl.Charge and tbl.Charge.Time) or 1.0,
				IsHeat = (tbl.Heat ~= nil),
				IsStarfall = (tbl.Power and tbl.Power.Kind == "Starfall") == true,
				RawCfg = tbl,
			}
			if shouldWrite then
				DISPLAY_TO_WEAPON[dispUpper] = entry
			end
			DISPLAY_TO_WEAPON[string.upper(key)] = entry
		end
	end
end

if ZombiesConfig and typeof(ZombiesConfig.Types) == "table" then
	for name, t in pairs(ZombiesConfig.Types) do
		if typeof(t) == "table" then
			if typeof(t.Health) == "number" and t.Health > 0 then
				ZOMBIE_BASE_HEALTH[name] = t.Health
			end
			if t.HeadHeight and t.HeadHeight > 0 and t.HeadHeight < 50 then
				ZOMBIE_HEAD_HEIGHT[name] = t.HeadHeight
			else
				ZOMBIE_HEAD_HEIGHT[name] = 4.4 * (t.Scale or 1)
			end
			if t.Boss or t.Fixed then
				BOSS_NAMES[name] = true
			end
		end
	end
end

--// =========================================================================
--// SHARED STATE & SAFE HOOK (FIX KARAKTER JALAN SENDIRI: EXCLUDE NON-COMBAT CLIENT)
--// =========================================================================
local ignoredScripts = setmetatable({}, { __mode = "k" })

local COMBAT_CLIENT_ALLOW = {
	WeaponController = true,
	Bullets = true,
	AbilityController = true,
	AimAssist = true,
	Arcane = true,
	GadgetController = true,
	Specials = true,
}

local function cacheIgnoredScripts()
	local ps = LocalPlayer:FindFirstChildOfClass("PlayerScripts")
	if ps then
		local pm = ps:FindFirstChild("PlayerModule")
		if pm then
			ignoredScripts[pm] = true
			for _, desc in ipairs(pm:GetDescendants()) do
				if desc:IsA("LuaSourceContainer") then ignoredScripts[desc] = true end
			end
		end

		local clientFolder = ps:FindFirstChild("Client")
		if clientFolder then
			for _, desc in ipairs(clientFolder:GetDescendants()) do
				if desc:IsA("LuaSourceContainer") and not COMBAT_CLIENT_ALLOW[desc.Name] then
					ignoredScripts[desc] = true
				end
			end
		end
	end

	local char = LocalPlayer.Character
	if char then
		for _, desc in ipairs(char:GetDescendants()) do
			if desc:IsA("LuaSourceContainer") then ignoredScripts[desc] = true end
		end
	end
end
pcall(cacheIgnoredScripts)

env._ZDayUniversalState = {
	Active = true,
	AutoHeadshot = CONFIG.AutoHeadshot,
	WeaponReady = false,
	Firing = false,
	UltiAimUntil = 0,
	InternalRay = false,
	LockedModel = nil,
	LockedPos = nil,
	CamPos = nil,
	CharPos = nil,
	MuzzlePos = nil,
	Camera = Camera,
	IgnoredScripts = ignoredScripts,
}
local STATE = env._ZDayUniversalState

local hookSupported = false

if env._ZDayUniversalHookInstalled then
	hookSupported = true
else
	local okHook = pcall(function()
		if typeof(hookmetamethod) ~= "function" or typeof(getnamecallmethod) ~= "function" then
			return
		end

		local wrapClosure   = (typeof(newcclosure) == "function") and newcclosure or function(fn) return fn end
		local checkCallerFn = (typeof(checkcaller) == "function") and checkcaller or nil
		local getCallerFn   = (typeof(getcallingscript) == "function") and getcallingscript or nil
		local inHook = false

		local oldNamecall
		oldNamecall = hookmetamethod(game, "__namecall", wrapClosure(function(self, ...)
			if inHook or (checkCallerFn and checkCallerFn()) then
				return oldNamecall(self, ...)
			end

			local st = env._ZDayUniversalState
			if not st or not st.Active or not st.AutoHeadshot or not st.WeaponReady or st.InternalRay then
				return oldNamecall(self, ...)
			end

			if not st.Firing and clockFn() >= st.UltiAimUntil then
				return oldNamecall(self, ...)
			end

			local headPos = st.LockedPos
			if not headPos then
				return oldNamecall(self, ...)
			end

			if getCallerFn then
				local caller = getCallerFn()
				if caller and st.IgnoredScripts[caller] then
					return oldNamecall(self, ...)
				end
			end

			local method = getnamecallmethod()

			if self == workspace and method == "Raycast" then
				local origin, direction, params = ...
				if typeof(origin) == "Vector3" and typeof(direction) == "Vector3" then
					local dist = direction.Magnitude
					if dist >= 8 then
						local isDownCheck = (direction.Y / dist) < -0.94 and (headPos.Y - origin.Y) > -4
						if not isDownCheck then
							local camPos, charPos, muzPos = st.CamPos, st.CharPos, st.MuzzlePos
							local validOrigin = (camPos and (origin - camPos).Magnitude <= 30)
								or (charPos and (origin - charPos).Magnitude <= 30)
								or (muzPos and (origin - muzPos).Magnitude <= 16)

							if validOrigin then
								inHook = true
								local res = oldNamecall(self, origin, (headPos - origin).Unit * dist, params)
								inHook = false
								return res
							end
						end
					end
				end
			elseif st.Camera and self == st.Camera and (method == "ViewportPointToRay" or method == "ScreenPointToRay") then
				local camPos = st.CamPos
				if camPos then
					return Ray.new(camPos, (headPos - camPos).Unit)
				end
			elseif self == workspace and (method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRayWithWhitelist") then
				local ray, a2, a3, a4 = ...
				if typeof(ray) == "Ray" then
					local origin = ray.Origin
					local dist = ray.Direction.Magnitude
					if dist >= 8 then
						local camPos, charPos = st.CamPos, st.CharPos
						if (camPos and (origin - camPos).Magnitude <= 30) or (charPos and (origin - charPos).Magnitude <= 30) then
							inHook = true
							local r1, r2, r3, r4 = oldNamecall(self, Ray.new(origin, (headPos - origin).Unit * dist), a2, a3, a4)
							inHook = false
							return r1, r2, r3, r4
						end
					end
				end
			end

			return oldNamecall(self, ...)
		end))

		env._ZDayUniversalHookInstalled = true
		hookSupported = true
	end)
	if not okHook then
		hookSupported = false
	end
end

--// =========================================================================
--// UNIFIED WEAPON PATCHER: NO RECOIL + NO ANIMASI (ZERO KONFLIK & RESTORE PENUH)
--// =========================================================================
local origFieldBackups = {}
local patchedWeaponCount = 0

local RECOIL_ONLY_FIELDS = { "Climb", "Side", "AimScale" }
local KICK_ANIM_FIELDS   = { "Punch", "Kick", "Rise", "Roll", "Shake" }
local SPREAD_ZERO_FIELDS = { "Hip", "Aim", "Move", "Air", "PerShot", "Max" }
local MECH_TRAVEL_FIELDS = { "BoltTravel", "ChargeTravel", "SlideTravel" }

local function safeWriteField(tbl, field, val)
	local frozen = (typeof(table.isfrozen) == "function") and table.isfrozen(tbl)
	if frozen then
		if typeof(setreadonly) == "function" then
			local okUnlock = pcall(setreadonly, tbl, false)
			if not okUnlock then return false end
		else
			return false
		end
	end
	local ok = pcall(function() tbl[field] = val end)
	if frozen and typeof(setreadonly) == "function" then
		pcall(setreadonly, tbl, true)
	end
	return ok
end

local function setFieldWithBackup(tbl, field, shouldZero)
	if typeof(tbl) ~= "table" then return false end
	if not origFieldBackups[tbl] then origFieldBackups[tbl] = {} end

	if origFieldBackups[tbl][field] == nil then
		if typeof(tbl[field]) ~= "number" then return false end
		origFieldBackups[tbl][field] = tbl[field]
	end

	local targetVal = shouldZero and 0 or origFieldBackups[tbl][field]
	return safeWriteField(tbl, field, targetVal)
end

local function syncWeaponConfigPatches(forceRestoreAll)
	if not WeaponsConfig then return end

	local nr = (not forceRestoreAll) and CONFIG.NoRecoil
	local na = (not forceRestoreAll) and CONFIG.NoAnim
	local count = 0

	for _, cfg in pairs(WeaponsConfig) do
		if typeof(cfg) == "table" and cfg.Model then
			local touched = false

			if typeof(cfg.Recoil) == "table" then
				for _, f in ipairs(RECOIL_ONLY_FIELDS) do
					if setFieldWithBackup(cfg.Recoil, f, nr) and nr then touched = true end
				end
				local zeroKick = nr or na
				for _, f in ipairs(KICK_ANIM_FIELDS) do
					if setFieldWithBackup(cfg.Recoil, f, zeroKick) and zeroKick then touched = true end
				end
			end

			if typeof(cfg.Spread) == "table" then
				for _, f in ipairs(SPREAD_ZERO_FIELDS) do
					if setFieldWithBackup(cfg.Spread, f, nr) and nr then touched = true end
				end
			end
			if typeof(cfg.PelletSpread) == "number" or (origFieldBackups[cfg] and origFieldBackups[cfg].PelletSpread ~= nil) then
				if setFieldWithBackup(cfg, "PelletSpread", nr) and nr then touched = true end
			end

			for _, f in ipairs(MECH_TRAVEL_FIELDS) do
				if typeof(cfg[f]) == "number" or (origFieldBackups[cfg] and origFieldBackups[cfg][f] ~= nil) then
					setFieldWithBackup(cfg, f, na)
				end
			end
			if typeof(cfg.Pump) == "table" then
				setFieldWithBackup(cfg.Pump, "Travel", na)
			end
			if typeof(cfg.BoltAction) == "table" then
				setFieldWithBackup(cfg.BoltAction, "Travel", na)
				setFieldWithBackup(cfg.BoltAction, "Lift", na)
			end
			if typeof(cfg.Break) == "table" then
				setFieldWithBackup(cfg.Break, "Angle", na)
			end
			if typeof(cfg.Cover) == "table" then
				setFieldWithBackup(cfg.Cover, "Angle", na)
			end

			if touched then count = count + 1 end
		end
	end

	patchedWeaponCount = nr and count or 0
end

pcall(syncWeaponConfigPatches, false)

--// =========================================================================
--// VARIABEL INTERNAL & MEMORY SLOT 1 / SLOT 2
--// =========================================================================
local running = true
local isMinimized = false
local isWindowFocused = true
local isDraggingPanel = false
local connections = {}
local activeTargets = {}
local lobbyDummyModels = {}

local deadRegistry = setmetatable({}, { __mode = "k" })
local deadIdExpiry = {}
local everDamaged  = setmetatable({}, { __mode = "k" })

local currentWeapon = {
	Key = "NONE",
	Name = "NONE",
	Slot = 1,
	Mode = "None",
	RPM = 300,
	BurstDelay = 0.28,
	ChargeTime = 1.0,
	ReloadTime = 1.6,
	ShellTime = nil,
	BaseMagSize = 30,
	EffectiveMag = 30,
	Range = CONFIG.MaxDistance,
	IsHeat = false,
	IsStarfall = false,
	IsFirearm = false,
	Muzzle = nil,
}

local liveAmmo = {
	Mag = nil,
	Reserve = nil,
	Endless = false,
	Heat = false,
	HudVisible = false,
	LitStars = 0,
}

local slotMemory = {
	[1] = { mag = nil, reserve = nil, endless = false, bgReadyAt = 0, bgPendingCheck = false },
	[2] = { mag = nil, reserve = nil, endless = false, bgReadyAt = 0, bgPendingCheck = false },
}
local bgReloadVerdict = "TEST"
local swapLockUntil = 0
local swapFailCooldownUntil = 0
local noTargetSince = 0

local liveUlti = {
	Name = nil,
	Charge = 0,
	Need = 100,
	Ready = false,
	Range = 150,
	Windup = 0,
	Tag = "E:-",
}

local liveSkillQ = {
	Name = nil,
	Ready = false,
	Range = 180,
	Aimed = false,
	HealTrigger = nil,
	Tag = "Q:-",
}

local hudNameLabel = nil
local hudAmmoLabel = nil
local hudAmmoFrame = nil
local hudStarFrames = {}
local hudDownedPanel = nil

local scriptHoldingMouse = false
local tapState = { active = false, releaseAt = 0, nextAt = 0 }
local starfallReleaseUntil = 0
local isReloading = false
local lastReloadTime = 0
local lastUltiTrigger = 0
local lastSkillQTrigger = 0
local lastAbilityInputTime = 0
local lastTargetSeen = 0
local lastHudBindScan = 0
local lastWeaponSync = 0
local activeClickX, activeClickY = 0, 0
local MainPanelRef = nil
local ScreenGuiRef = nil

--// =========================================================================
--// FITUR 1: INSTANT PROMPT (ProximityPrompt HoldDuration = 0 + Auto Restore)
--// =========================================================================
local origPromptDurations = setmetatable({}, { __mode = "k" })
local knownPrompts = setmetatable({}, { __mode = "k" })

local function applyInstantToPrompt(prompt, enable)
	if not prompt or not prompt:IsA("ProximityPrompt") then return end
	knownPrompts[prompt] = true
	if enable then
		if origPromptDurations[prompt] == nil then
			origPromptDurations[prompt] = prompt.HoldDuration
		end
		if prompt.HoldDuration ~= 0 then
			pcall(function() prompt.HoldDuration = 0 end)
		end
	else
		local orig = origPromptDurations[prompt]
		if orig ~= nil then
			pcall(function() prompt.HoldDuration = orig end)
		end
	end
end

local function refreshAllPrompts(enable)
	for prompt in pairs(knownPrompts) do
		if prompt and prompt.Parent then
			applyInstantToPrompt(prompt, enable)
		end
	end
end

spawnFn(function()
	local descs = workspace:GetDescendants()
	for i = 1, #descs do
		if not running then return end
		local d = descs[i]
		if d:IsA("ProximityPrompt") then
			applyInstantToPrompt(d, CONFIG.InstantPrompt)
		end
		if i % 400 == 0 then waitFn() end
	end
end)

table.insert(connections, workspace.DescendantAdded:Connect(function(desc)
	if desc:IsA("ProximityPrompt") then
		applyInstantToPrompt(desc, CONFIG.InstantPrompt)
	end
end))

if ProximityPromptService then
	table.insert(connections, ProximityPromptService.PromptShown:Connect(function(prompt)
		if CONFIG.InstantPrompt and prompt and prompt:IsA("ProximityPrompt") then
			applyInstantToPrompt(prompt, true)
		end
	end))
	table.insert(connections, ProximityPromptService.PromptButtonHoldBegan:Connect(function(prompt)
		if CONFIG.InstantPrompt and prompt and prompt:IsA("ProximityPrompt") then
			applyInstantToPrompt(prompt, true)
			if typeof(fireproximityprompt) == "function" then
				pcall(fireproximityprompt, prompt)
			end
		end
	end))
end

--// =========================================================================
--// FITUR 2: NO ANIMASI TEMBAK & RELOAD (ANIMATOR TRACK STOPPER)
--// =========================================================================
local BLOCK_ANIM_TOKENS = {
	"fire", "shoot", "shot", "recoil", "kick", "reload", "mag", "shell",
	"bolt", "pump", "slide", "charge", "chamber", "rack", "cock",
	"equip", "draw", "holster", "inspect", "cycle", "eject",
}

local KEEP_ANIM_TOKENS = {
	"walk", "run", "sprint", "idle", "jump", "fall", "climb", "swim",
	"crouch", "sit", "down", "revive", "curl", "dance",
}

local hookedAnimators = setmetatable({}, { __mode = "k" })

local function isFireOrReloadTrack(track)
	if not track then return false end
	local name1 = tostring(track.Name or ""):lower()
	local name2 = (track.Animation and tostring(track.Animation.Name or ""):lower()) or ""
	local combined = name1 .. " " .. name2

	for _, keep in ipairs(KEEP_ANIM_TOKENS) do
		if combined:find(keep, 1, true) then
			return false
		end
	end
	for _, blk in ipairs(BLOCK_ANIM_TOKENS) do
		if combined:find(blk, 1, true) then
			return true
		end
	end

	local prio = track.Priority
	local isAction = (prio == Enum.AnimationPriority.Action
		or prio == Enum.AnimationPriority.Action2
		or prio == Enum.AnimationPriority.Action3
		or prio == Enum.AnimationPriority.Action4)

	if isAction then
		local now = clockFn()
		if STATE.Firing or isReloading or (now - lastTargetSeen) <= 0.25 or (now - lastReloadTime) <= 0.6 then
			return true
		end
	end

	return false
end

local function scrubAnimatorTracks(animator)
	if not CONFIG.NoAnim or not animator then return end
	local ok, tracks = pcall(animator.GetPlayingAnimationTracks, animator)
	if not ok or typeof(tracks) ~= "table" then return end
	for i = 1, #tracks do
		local tr = tracks[i]
		if isFireOrReloadTrack(tr) then
			pcall(function() tr:Stop(0) end)
		end
	end
end

local function hookAnimator(animator)
	if not animator or hookedAnimators[animator] then return end
	hookedAnimators[animator] = true
	table.insert(connections, animator.AnimationPlayed:Connect(function(track)
		if CONFIG.NoAnim and isFireOrReloadTrack(track) then
			pcall(function() track:Stop(0) end)
		end
	end))
	scrubAnimatorTracks(animator)
end

local function hookCharacterAnimators(char)
	if not char then return end
	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("Animator") then hookAnimator(d) end
	end
	table.insert(connections, char.DescendantAdded:Connect(function(d)
		if d:IsA("Animator") then hookAnimator(d) end
	end))
end

if LocalPlayer.Character then
	pcall(hookCharacterAnimators, LocalPlayer.Character)
end
if Camera then
	for _, d in ipairs(Camera:GetDescendants()) do
		if d:IsA("Animator") then pcall(hookAnimator, d) end
	end
	table.insert(connections, Camera.DescendantAdded:Connect(function(d)
		if d:IsA("Animator") then pcall(hookAnimator, d) end
	end))
end

--// =========================================================================
--// FITUR 3: ZOOM (FOV OVERRIDE AMAN + UNLOCK CAMERA MAX ZOOM DISTANCE)
--// =========================================================================
local ZOOM_BIND_NAME = "ZDayZoomFOVStep"
local origMaxZoomDist = LocalPlayer.CameraMaxZoomDistance
local origCameraFOV = (Camera and Camera.FieldOfView) or 70

pcall(function()
	LocalPlayer.CameraMaxZoomDistance = math.max(origMaxZoomDist or 16, CONFIG.MaxCameraZoom)
end)

pcall(function() RunService:UnbindFromRenderStep(ZOOM_BIND_NAME) end)
RunService:BindToRenderStep(ZOOM_BIND_NAME, Enum.RenderPriority.Camera.Value + 5, function()
	if not running then return end
	local cam = workspace.CurrentCamera
	if not cam then return end
	if CONFIG.Zoom then
		cam.FieldOfView = CONFIG.ZoomFOV
	end
end)

local function setZoomEnabled(state)
	if state and not CONFIG.Zoom then
		local cam = workspace.CurrentCamera
		if cam then origCameraFOV = cam.FieldOfView end
	end
	CONFIG.Zoom = state
	if not state then
		local cam = workspace.CurrentCamera
		if cam then pcall(function() cam.FieldOfView = origCameraFOV or 70 end) end
	end
end

--// =========================================================================
--// ANTI-DRIFT GUARD (PASTIKAN KARAKTER TIDAK JALAN SENDIRI SAAT NEMBAK)
--// =========================================================================
local function isPlayerPressingMoveInput()
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		return true
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.W)
		or UserInputService:IsKeyDown(Enum.KeyCode.A)
		or UserInputService:IsKeyDown(Enum.KeyCode.S)
		or UserInputService:IsKeyDown(Enum.KeyCode.D)
		or UserInputService:IsKeyDown(Enum.KeyCode.Up)
		or UserInputService:IsKeyDown(Enum.KeyCode.Down)
		or UserInputService:IsKeyDown(Enum.KeyCode.Left)
		or UserInputService:IsKeyDown(Enum.KeyCode.Right) then
		return true
	end
	if UserInputService.GamepadEnabled then
		local ok, states = pcall(UserInputService.GetGamepadState, UserInputService, Enum.UserInputType.Gamepad1)
		if ok and typeof(states) == "table" then
			for _, inp in ipairs(states) do
				if inp.KeyCode == Enum.KeyCode.Thumbstick1 and inp.Position.Magnitude > 0.15 then
					return true
				end
			end
		end
	end
	return false
end

local function applyAntiDriftIfIdle(char, now)
	if not char then return end
	if not (STATE.Firing or (now - lastTargetSeen) <= 0.25) then return end
	if isPlayerPressingMoveInput() then return end

	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	if not hum or not root then return end

	if hum.MoveDirection.Magnitude > 0.04 then
		pcall(function()
			hum:Move(Vector3.zero, false)
			hum:MoveTo(root.Position)
		end)
	end
end

--// =========================================================================
--// PEMBACA NATIVE ZY_Hud.Ammo, SKILL [Q] & ULTI [E]
--// =========================================================================
local function computeEffectiveMag(baseMag)
	baseMag = tonumber(baseMag) or 30
	local magMul = tonumber(LocalPlayer:GetAttribute("MagMul")) or 1
	if magMul == 1 then return baseMag end
	return math.max(baseMag + 1, math.floor(baseMag * magMul + 0.5))
end

local function bindNativeHudElements()
	local pgui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local zHud = pgui and pgui:FindFirstChild("ZY_Hud")
	if not zHud then return end

	local ammoBox = nil
	if ClientHud and typeof(ClientHud.ammoBox) == "function" then
		local ok, box = pcall(ClientHud.ammoBox)
		if ok and typeof(box) == "Instance" then ammoBox = box end
	end
	ammoBox = ammoBox or zHud:FindFirstChild("Ammo")
	hudAmmoFrame = ammoBox

	hudStarFrames = {}
	if ammoBox then
		local foundName, foundAmmo = nil, nil
		for _, ch in ipairs(ammoBox:GetChildren()) do
			if ch:IsA("TextLabel") and ch.TextTransparency < 0.9 then
				local txt = tostring(ch.Text or "")
				if ch.RichText or txt:find("<font", 1, true) or txt:find("/", 1, true) or txt:find("HEAT", 1, true) then
					foundAmmo = ch
				else
					foundName = ch
				end
			elseif ch:IsA("Frame") and ch.Name == "Star" then
				table.insert(hudStarFrames, ch)
			end
		end
		hudNameLabel = foundName
		hudAmmoLabel = foundAmmo
	end

	if ClientHud and typeof(ClientHud.downedPanel) == "function" then
		pcall(function() hudDownedPanel = ClientHud.downedPanel() end)
	end
end

local function findWeaponMuzzleInWorld()
	local char = LocalPlayer.Character
	for _, container in ipairs({ Camera, char }) do
		if container then
			for _, desc in ipairs(container:GetDescendants()) do
				if desc.Name == "Muzzle" and (desc:IsA("Attachment") or desc:IsA("BasePart")) then
					return desc
				end
			end
		end
	end
	return nil
end

local function syncWeaponAndAmmoFromHud()
	if not hudAmmoFrame or not hudAmmoFrame:IsDescendantOf(game) then
		bindNativeHudElements()
	end

	liveAmmo.HudVisible = (hudAmmoFrame ~= nil and hudAmmoFrame.Visible == true)

	local rawName = (hudNameLabel and hudNameLabel:IsDescendantOf(game)) and tostring(hudNameLabel.Text or "") or ""
	local upperName = string.upper((rawName:gsub("^%s+", ""):gsub("%s+$", "")))
	local entry = DISPLAY_TO_WEAPON[upperName]

	if entry then
		local reloadMul = tonumber(LocalPlayer:GetAttribute("ReloadMul")) or 1
		if currentWeapon.Key ~= entry.Key then
			tapState.active = false
			isReloading = false
			starfallReleaseUntil = 0
		end

		currentWeapon.Key = entry.Key
		currentWeapon.Name = entry.Name
		currentWeapon.Slot = entry.Slot or 1
		currentWeapon.Mode = entry.Mode or "Auto"
		currentWeapon.RPM = entry.RPM or 600
		currentWeapon.BurstDelay = entry.BurstDelay or 0.28
		currentWeapon.ChargeTime = entry.ChargeTime or 1.0
		currentWeapon.ReloadTime = math.max(0.5, (entry.Reload or 1.6) * reloadMul)
		currentWeapon.ShellTime = entry.ShellTime and math.max(0.12, entry.ShellTime * reloadMul) or nil
		currentWeapon.BaseMagSize = entry.MagSize or 30
		currentWeapon.EffectiveMag = computeEffectiveMag(currentWeapon.BaseMagSize)
		currentWeapon.Range = entry.Range or CONFIG.MaxDistance
		currentWeapon.IsHeat = entry.IsHeat == true
		currentWeapon.IsStarfall = entry.IsStarfall == true
		currentWeapon.IsFirearm = liveAmmo.HudVisible
	else
		currentWeapon.Key = upperName ~= "" and upperName or "NONE"
		currentWeapon.Name = currentWeapon.Key
		currentWeapon.Slot = 1
		currentWeapon.Mode = liveAmmo.HudVisible and "Auto" or "None"
		currentWeapon.RPM = 600
		currentWeapon.ReloadTime = 1.6
		currentWeapon.ShellTime = nil
		currentWeapon.BaseMagSize = 30
		currentWeapon.EffectiveMag = 30
		currentWeapon.Range = CONFIG.MaxDistance
		currentWeapon.IsHeat = false
		currentWeapon.IsStarfall = false
		currentWeapon.IsFirearm = liveAmmo.HudVisible
	end

	local char = LocalPlayer.Character
	if char and (char:GetAttribute("Curling") == true or char:GetAttribute("Blade") == true or LocalPlayer:GetAttribute("Blade") == true) then
		currentWeapon.IsFirearm = false
	end

	currentWeapon.Muzzle = findWeaponMuzzleInWorld()

	local litStars = 0
	for i = 1, #hudStarFrames do
		local st = hudStarFrames[i]
		if st and st.Visible and st.BackgroundTransparency < 0.2 then
			litStars = litStars + 1
		end
	end
	liveAmmo.LitStars = litStars

	if hudAmmoLabel and hudAmmoLabel:IsDescendantOf(game) and liveAmmo.HudVisible then
		local stripped = tostring(hudAmmoLabel.Text or ""):gsub("<[^>]+>", "")
		if stripped:find("HEAT", 1, true) then
			liveAmmo.Heat = true
			liveAmmo.Mag = tonumber(stripped:match("(%d+)"))
			liveAmmo.Reserve = 0
			liveAmmo.Endless = true
		else
			liveAmmo.Heat = false
			local magNum = tonumber(stripped:match("^%s*(%d+)"))
			local isInf = (stripped:find("∞", 1, true) ~= nil)
			local resNum = isInf and 9999 or tonumber(stripped:match("/%s*(%d+)"))
			liveAmmo.Mag = magNum
			liveAmmo.Reserve = resNum
			liveAmmo.Endless = isInf

			local mem = slotMemory[currentWeapon.Slot]
			if mem and magNum ~= nil then
				mem.mag = magNum
				mem.reserve = resNum
				mem.endless = isInf

				if mem.bgPendingCheck and clockFn() >= mem.bgReadyAt then
					mem.bgPendingCheck = false
					if magNum > CONFIG.ReloadAtAmmo then
						bgReloadVerdict = "WORK"
					else
						bgReloadVerdict = "STRICT"
					end
				end
			end

			if isReloading and magNum ~= nil then
				if currentWeapon.ShellTime then
					if magNum >= currentWeapon.EffectiveMag or (not isInf and resNum ~= nil and resNum <= 0) then
						isReloading = false
					end
				elseif magNum > CONFIG.ReloadAtAmmo then
					isReloading = false
				end
			end
		end
	else
		liveAmmo.Mag = nil
		liveAmmo.Reserve = nil
		liveAmmo.Endless = false
		liveAmmo.Heat = false
	end
end

--// Hitung jarak & tipe target untuk Ability Q dari Shared.Config.Abilities
local function resolveSkillQProfile(qName)
	local fb = qName and FALLBACK_ABILITIES_Q[qName] or nil
	local cfg = (qName and AbilitiesConfig and AbilitiesConfig[qName]) or nil
	if not cfg and not fb then
		return 180, false, nil
	end

	local kind = (cfg and cfg.Kind) or (fb and fb.Kind) or "Buff"
	local aimed = (fb and fb.Aimed == true) or (cfg and cfg.Aimed == true)
		or (kind == "Cone" and (not cfg or cfg.Cone == nil or cfg.Cone >= 0))
		or kind == "Wave" or kind == "Lift" or kind == "Prey" or kind == "Bash"
		or kind == "Barrage" or kind == "Cloud" or kind == "FuseLine" or kind == "Dominate"

	local range = fb and fb.Range or nil
	if cfg then
		if kind == "Buff" or kind == "Valor" or kind == "Surge" then
			if typeof(cfg.Burst) == "table" and tonumber(cfg.Burst.Range) then
				range = tonumber(cfg.Burst.Range)
			elseif qName == "Salvage" and tonumber(cfg.Radius) then
				range = tonumber(cfg.Radius)
			elseif qName == "Vanish" then
				range = 55
			else
				range = range or 180
			end
		elseif kind == "Spellshot" then
			range = math.min(currentWeapon.Range or 260, 260)
		elseif kind == "FuseLine" then
			range = (tonumber(cfg.Start) or 5) + ((tonumber(cfg.Count) or 5) * (tonumber(cfg.Spacing) or 6))
		elseif kind == "Barrage" or kind == "Cloud" then
			range = tonumber(cfg.Range) or range or 75
		else
			range = tonumber(cfg.Range) or tonumber(cfg.Distance) or tonumber(cfg.Radius) or range or 140
		end
	end

	local healTrigger = (fb and fb.HealTrigger) or (kind == "Dart" and 0.8 or nil)
	return range or 180, aimed, healTrigger
end

local function syncSkillQState()
	local qName = LocalPlayer:GetAttribute("AbilityQ")
	if typeof(qName) ~= "string" or qName == "" then
		liveSkillQ.Name = nil
		liveSkillQ.Ready = false
		liveSkillQ.Tag = "Q:-"
		return
	end

	local qRange, qAimed, qHealTrigger = resolveSkillQProfile(qName)
	local ready = true
	local remSec = 0

	-- 1. Cek Attribute AbilityQReady (0 atau <= ServerTimeNow berarti siap)
	local qAttr = LocalPlayer:GetAttribute("AbilityQReady")
	if typeof(qAttr) == "number" and qAttr > 0 then
		if qAttr > 1000000 then
			local okSrv, srvNow = pcall(workspace.GetServerTimeNow, workspace)
			local nowTs = (okSrv and typeof(srvNow) == "number") and srvNow or os.time()
			if qAttr > nowTs + 0.05 then
				ready = false
				remSec = math.max(remSec, qAttr - nowTs)
			end
		else
			ready = false
			remSec = math.max(remSec, qAttr)
		end
	elseif qAttr == false then
		ready = false
	end

	-- 2. Cek Client.Hud.slotState("Q")
	if ClientHud and typeof(ClientHud.slotState) == "function" then
		local ok, s, r = pcall(ClientHud.slotState, "Q")
		if ok and typeof(s) == "number" then
			if s < 0.999 or r == false then
				ready = false
			end
		end
	end

	-- 3. Cross-check angka cooldown live pada ZY_Hud.Abilities.SlotQ
	local pgui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local zHud = pgui and pgui:FindFirstChild("ZY_Hud")
	local abilitiesFrame = zHud and zHud:FindFirstChild("Abilities")
	local slotQ = abilitiesFrame and abilitiesFrame:FindFirstChild("SlotQ")
	if slotQ then
		for _, d in ipairs(slotQ:GetDescendants()) do
			if d:IsA("TextLabel") and d.Visible then
				local txt = tostring(d.Text or ""):gsub("%s+", "")
				local cdNum = tonumber(txt:match("^(%d+)s?$"))
				if cdNum and cdNum > 0 then
					ready = false
					remSec = math.max(remSec, cdNum)
					break
				end
			end
		end
	end

	-- Jangan spam Q jika Spellshot sudah aktif di karakter/player
	if qName == "Spellshot" and (LocalPlayer:GetAttribute("Spellshot") == true or (LocalPlayer.Character and LocalPlayer.Character:GetAttribute("Spellshot") == true)) then
		ready = false
	end

	liveSkillQ.Name = qName
	liveSkillQ.Ready = ready
	liveSkillQ.Range = qRange
	liveSkillQ.Aimed = qAimed
	liveSkillQ.HealTrigger = qHealTrigger
	if ready then
		liveSkillQ.Tag = "Q:RDY"
	elseif remSec > 0 then
		liveSkillQ.Tag = string.format("Q:%ds", math.ceil(remSec))
	else
		liveSkillQ.Tag = "Q:CD"
	end
end

local function syncUltiState()
	local abName = LocalPlayer:GetAttribute("AbilityE")
	local abCfg = (abName and AbilitiesConfig and AbilitiesConfig[abName])
		or (abName and FALLBACK_ABILITIES_E[abName])
		or nil

	local need = (abCfg and tonumber(abCfg.Charge)) or 100
	local cur  = tonumber(LocalPlayer:GetAttribute("AbilityCharge")) or 0

	local hudReady = true
	local hudShare = math.clamp(cur / math.max(1, need), 0, 1)

	if ClientHud and typeof(ClientHud.slotState) == "function" then
		local ok, s, r = pcall(ClientHud.slotState, "E")
		if ok and typeof(s) == "number" then
			if cur < need then
				hudReady = false
				hudShare = math.clamp(cur / math.max(1, need), 0, 1)
			else
				hudShare = s
				hudReady = (r == true)
			end
		end
	end

	local pgui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local zHud = pgui and pgui:FindFirstChild("ZY_Hud")
	local abilitiesFrame = zHud and zHud:FindFirstChild("Abilities")
	local slotE = abilitiesFrame and abilitiesFrame:FindFirstChild("SlotE")
	if slotE then
		for _, d in ipairs(slotE:GetDescendants()) do
			if d:IsA("TextLabel") and d.Visible then
				local pct = tonumber(tostring(d.Text or ""):match("^(%d+)%%$"))
				if pct and pct < 100 then
					hudReady = false
					hudShare = pct / 100
					break
				end
			end
		end
	end

	liveUlti.Name = abName
	liveUlti.Charge = cur
	liveUlti.Need = need
	liveUlti.Ready = (cur >= need) and (hudShare >= 0.999) and hudReady
	liveUlti.Windup = (abCfg and tonumber(abCfg.Windup)) or 0
	liveUlti.Range = (abCfg and (tonumber(abCfg.Range) or tonumber(abCfg.Radius))) or 140
	liveUlti.Tag = liveUlti.Ready and "E:RDY" or string.format("E:%d%%", math.floor(math.clamp(hudShare * 100, 0, 99)))
end

--// =========================================================================
--// ANTI SELF-CLICK GUARD (MODUL CLIENT + MODAL SCREENGUI SCANNER + HOVER/DRAG)
--// =========================================================================
local HUD_WHITELIST = {
	"zy_hud", "zy_notices", "zy_bossbar", "zy_minimap", "zy_pings",
	"zdayautoassistui", "zdaygymautoui", "touchgui", "topbar",
	"freecam", "chat", "bubblechat", "perf",
}

local MODAL_GUI_TOKENS = {
	"upgrade", "draft", "store", "shop", "menu", "result", "reward",
	"guild", "party", "class", "select", "setting", "armory", "arsenal",
	"crate", "poll", "welcome", "mission", "ops", "loadout", "style", "wrap",
}

local function isWhitelistedGuiName(name)
	local l = tostring(name or ""):lower()
	for _, tok in ipairs(HUD_WHITELIST) do
		if l:find(tok, 1, true) then return true end
	end
	return false
end

local function isModalGuiName(name)
	local l = tostring(name or ""):lower()
	for _, tok in ipairs(MODAL_GUI_TOKENS) do
		if l:find(tok, 1, true) then return true end
	end
	return false
end

local function isCursorOverPanel()
	if isDraggingPanel then return true end
	if not MainPanelRef or not MainPanelRef.Visible then return false end
	local mPos = UserInputService:GetMouseLocation()
	local pos = MainPanelRef.AbsolutePosition
	local size = MainPanelRef.AbsoluteSize
	local pad = 10
	return mPos.X >= (pos.X - pad) and mPos.X <= (pos.X + size.X + pad)
		and mPos.Y >= (pos.Y - pad) and mPos.Y <= (pos.Y + size.Y + pad)
end

local lastModalScan = 0
local cachedModalBlocked = false
local cachedModalLabel = nil

local function checkModalPopupGuis(now)
	if (now - lastModalScan) < 0.12 then
		return cachedModalBlocked, cachedModalLabel
	end
	lastModalScan = now
	cachedModalBlocked = false
	cachedModalLabel = nil

	local pgui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not pgui then return false, nil end
	local vp = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)

	for _, gui in ipairs(pgui:GetChildren()) do
		if gui:IsA("ScreenGui") and gui.Enabled and gui ~= ScreenGuiRef and not isWhitelistedGuiName(gui.Name) then
			for _, ch in ipairs(gui:GetChildren()) do
				if ch:IsA("GuiButton") and ch.Visible and ch.Modal then
					cachedModalBlocked = true
					cachedModalLabel = "MODAL (" .. gui.Name .. ")"
					return true, cachedModalLabel
				end
			end

			if isModalGuiName(gui.Name) then
				for _, ch in ipairs(gui:GetChildren()) do
					if ch:IsA("GuiObject") and ch.Visible then
						local sz = ch.AbsoluteSize
						if sz.X >= vp.X * 0.25 and sz.Y >= vp.Y * 0.22 then
							cachedModalBlocked = true
							cachedModalLabel = "UI (" .. gui.Name .. ")"
							return true, cachedModalLabel
						end
					end
				end
			end
		end
	end
	return false, nil
end

local function isAnyGameUiBlocking(now)
	if not isWindowFocused then return true, "ALT-TAB" end
	if GuiService and GuiService.MenuIsOpen then return true, "ESC MENU" end
	if UserInputService:GetFocusedTextBox() ~= nil then return true, "TYPING" end
	if isCursorOverPanel() then return true, "PANEL HOVER" end

	for modName, modTbl in pairs(ClientModalModules) do
		local fn = modTbl.isOpen or modTbl.opened or modTbl.isVisible
		if typeof(fn) == "function" then
			local ok, open = pcall(fn)
			if ok and open and open ~= false then
				return true, modName:upper() .. " OPEN"
			end
		end
	end
	if ClientGym and typeof(ClientGym.opened) == "function" then
		local ok, open = pcall(ClientGym.opened)
		if ok and open ~= nil then return true, "GYM UI" end
	end

	local modalOpen, modalReason = checkModalPopupGuis(now)
	if modalOpen then return true, modalReason end

	if UserInputService.MouseBehavior == Enum.MouseBehavior.Default then
		local pgui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if pgui then
			local mPos = UserInputService:GetMouseLocation()
			local inset = (GuiService and GuiService:GetGuiInset()) or Vector2.zero
			local ok, objs = pcall(pgui.GetGuiObjectsAtPosition, pgui, mPos.X - inset.X, mPos.Y - inset.Y)
			if ok and typeof(objs) == "table" then
				for _, obj in ipairs(objs) do
					if obj.Visible and (obj:IsA("GuiButton") or obj:IsA("TextBox")) then
						return true, "UI BUTTON"
					end
				end
			end
		end
	end

	return false, nil
end

local function getCombatGuardStatus(now)
	local uiBlocked, uiReason = isAnyGameUiBlocking(now)
	if uiBlocked then return false, uiReason end

	local char = LocalPlayer.Character
	if not char then return false, "NO CHAR" end

	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return false, "DEAD" end

	if hudDownedPanel and hudDownedPanel.Visible then return false, "DOWNED" end
	if char:GetAttribute("Curling") == true then return false, "GYM CURLING" end
	if char:GetAttribute("Downed") == true or LocalPlayer:GetAttribute("Downed") == true then return false, "DOWNED" end

	if not liveAmmo.HudVisible then return false, "LOBBY / NO HUD" end
	if not currentWeapon.IsFirearm then return false, "NO GUN (" .. tostring(currentWeapon.Name) .. ")" end

	return true, "READY"
end

--// =========================================================================
--// CACHE TARGET ZOMBIE (SKIP ZY_Thralls, ZY_Allies & NPC Lobby CrewSpots!)
--// =========================================================================
local CREW_NPC_NAMES = {
	["DRILL SGT. HAMMER"] = true, ["COACH"] = true, ["GUNSMITH"] = true,
	["QUARTERMASTER"] = true, ["Crew"] = true,
}

local function isFriendlyOrCrewNpc(inst)
	if not inst then return true end
	if inst.Name == "ZY_Thralls" or CREW_NPC_NAMES[inst.Name] then return true end
	if inst:FindFirstChild("ThrallTag") or inst:FindFirstChild("ThrallOutline") then return true end
	if inst:GetAttribute("Mannequin") == true or inst:GetAttribute("Pose") ~= nil or inst:GetAttribute("Tag") ~= nil then
		return true
	end

	local zFolder = workspace:FindFirstChild("ZY_Zombies")
	local thralls = zFolder and zFolder:FindFirstChild("ZY_Thralls")
	if thralls and (inst == thralls or inst:IsDescendantOf(thralls)) then return true end

	local allies = workspace:FindFirstChild("ZY_Allies")
	if allies and (inst == allies or inst:IsDescendantOf(allies)) then return true end

	local lobby = workspace:FindFirstChild("Lobby")
	local crew = lobby and lobby:FindFirstChild("CrewSpots")
	if crew and (inst == crew or inst:IsDescendantOf(crew)) then return true end

	return false
end

local function refreshTargetCache()
	local list = {}
	local dummies = {}
	local zFolder = workspace:FindFirstChild("ZY_Zombies")
	if zFolder then
		for _, obj in ipairs(zFolder:GetChildren()) do
			if obj:IsA("Model") and not isFriendlyOrCrewNpc(obj) then
				table.insert(list, obj)
			end
		end
	end

	if #list == 0 and workspace:GetAttribute("ZY_Phase") == "Lobby" then
		local lobby = workspace:FindFirstChild("Lobby")
		if lobby then
			for _, subName in ipairs({ "Range", "Drill" }) do
				local sub = lobby:FindFirstChild(subName)
				if sub then
					for _, desc in ipairs(sub:GetDescendants()) do
						if desc:IsA("Model") and not isFriendlyOrCrewNpc(desc)
							and (desc:FindFirstChildOfClass("Humanoid") or desc:FindFirstChild("Head")) then
							table.insert(list, desc)
							table.insert(dummies, desc)
						end
					end
				end
			end
		end
	end

	activeTargets = list
	lobbyDummyModels = dummies
end

local function hookZombieFolder(folder)
	if not folder then return end
	table.insert(connections, folder.ChildAdded:Connect(function(child)
		if child:IsA("Model") and not isFriendlyOrCrewNpc(child) then
			table.insert(activeTargets, child)
			local zId = child:GetAttribute("Id") or child:GetAttribute("ZombieId") or child:GetAttribute("UID")
			if zId ~= nil then deadIdExpiry[zId] = nil end
			deadRegistry[child] = nil
			everDamaged[child] = nil
		end
	end))
	table.insert(connections, folder.ChildRemoved:Connect(function(child)
		local idx = table.find(activeTargets, child)
		if idx then table.remove(activeTargets, idx) end
		deadRegistry[child] = nil
		everDamaged[child] = nil
		if STATE.LockedModel == child then
			STATE.LockedModel = nil
			STATE.LockedPos = nil
		end
	end))
end

hookZombieFolder(workspace:FindFirstChild("ZY_Zombies"))
table.insert(connections, workspace.ChildAdded:Connect(function(child)
	if child.Name == "ZY_Zombies" then
		deadIdExpiry = {}
		hookZombieFolder(child)
		refreshTargetCache()
	end
end))
table.insert(connections, LocalPlayer.CharacterAdded:Connect(function(newChar)
	isReloading = false
	starfallReleaseUntil = 0
	slotMemory[1] = { mag = nil, reserve = nil, endless = false, bgReadyAt = 0, bgPendingCheck = false }
	slotMemory[2] = { mag = nil, reserve = nil, endless = false, bgReadyAt = 0, bgPendingCheck = false }
	deferFn(function() pcall(cacheIgnoredScripts) end)
	deferFn(function() pcall(bindNativeHudElements) end)
	deferFn(function() pcall(hookCharacterAnimators, newChar) end)
end))

refreshTargetCache()
spawnFn(function()
	while running do
		waitFn(1.5)
		if running then pcall(refreshTargetCache) end
	end
end)

--// =========================================================================
--// FILTER PERMANEN + PEMBACA HP AKURAT (DARI Shared.Config.Zombies + HealthBar)
--// =========================================================================
local function isBossModel(model)
	local typeName = model:GetAttribute("Type") or model:GetAttribute("Kind") or model.Name
	return BOSS_NAMES[typeName] == true or model:GetAttribute("Boss") == true
end

local function colorClose(c1, c2)
	return math.abs(c1.R - c2.R) <= 0.14 and math.abs(c1.G - c2.G) <= 0.14 and math.abs(c1.B - c2.B) <= 0.14
end

local function readHealthBarMetrics(model)
	local hb = model:FindFirstChild("HealthBar")
	if not hb or not hb:IsA("BillboardGui") then
		return false, 1.0, 1.0
	end

	local track = hb:FindFirstChildOfClass("Frame")
	if not track then
		return false, 1.0, 1.0
	end

	local minScale = nil
	local fillFrame = nil
	for _, ch in ipairs(track:GetChildren()) do
		if ch:IsA("Frame") and ch.Visible and ch.Size.X.Offset == 0 and ch.Size.Y.Scale >= 0.5 then
			local sx = ch.Size.X.Scale
			if minScale == nil or sx < minScale then
				minScale = sx
				fillFrame = ch
			end
		end
	end

	if minScale == nil then
		return false, 1.0, 1.0
	end

	local tierMul = 1.0
	if fillFrame then
		local col = fillFrame.BackgroundColor3
		if colorClose(col, APEX_BAR_COLOR) then
			tierMul = 4.0
		elseif colorClose(col, ELITE_BAR_COLOR) then
			tierMul = 2.2
		end
	end

	if isBossModel(model) then
		return false, math.max(0.01, minScale), tierMul
	end

	if hb.Enabled then
		if minScale <= 0.005 then
			return true, 0, tierMul
		end
		if minScale < 0.99 then
			everDamaged[model] = true
		end
		return false, minScale, tierMul
	else
		if everDamaged[model] and minScale <= 0.05 then
			return true, 0, tierMul
		end
		return false, 1.0, tierMul
	end
end

local function getZombieEstimatedHP(model, barRatio, barTierMul)
	local typeName = model:GetAttribute("Type") or model:GetAttribute("Kind") or model.Name

	local attrHp = model:GetAttribute("Health") or model:GetAttribute("HP")
	if typeof(attrHp) == "number" and attrHp > 0 then
		return attrHp
	end

	local hum = model:FindFirstChildOfClass("Humanoid")
	local baseHp = ZOMBIE_BASE_HEALTH[typeName] or 100
	if hum and hum.Health > 0 then
		if hum.MaxHealth > 100 or (baseHp <= 100 and hum.MaxHealth > 0) then
			return hum.Health
		end
	end

	local tierAttr = model:GetAttribute("Tier")
	local tierMul = barTierMul or 1.0
	if typeof(tierAttr) == "number" and TIER_HEALTH_MUL[tierAttr] then
		tierMul = math.max(tierMul, TIER_HEALTH_MUL[tierAttr])
	elseif typeof(tierAttr) == "string" then
		local lt = tierAttr:upper()
		if lt == "APEX" then tierMul = math.max(tierMul, 4.0)
		elseif lt == "ELITE" then tierMul = math.max(tierMul, 2.2) end
	end

	local affixMul = 1.0
	local affixes = model:GetAttribute("Affixes") or model:GetAttribute("Affix")
	if typeof(affixes) == "string" and affixes:lower():find("hulking", 1, true) then
		affixMul = 4.0
	end

	local ratio = math.clamp(barRatio or 1.0, 0.05, 1.0)
	return baseHp * tierMul * affixMul * ratio
end

local function formatShortHP(hp)
	if hp >= 1000 then
		return string.format("%.1fk", hp / 1000)
	end
	return tostring(math.floor(hp + 0.5))
end

local function isZombieAlive(model)
	if not model or not model:IsA("Model") or not model.Parent then return false, 1.0, 1.0 end
	if model == LocalPlayer.Character then return false, 1.0, 1.0 end
	if Players:GetPlayerFromCharacter(model) then return false, 1.0, 1.0 end
	if isFriendlyOrCrewNpc(model) then return false, 1.0, 1.0 end

	if deadRegistry[model] then return false, 1.0, 1.0 end
	local zId = model:GetAttribute("Id") or model:GetAttribute("ZombieId") or model:GetAttribute("UID")
	if zId ~= nil then
		local exp = deadIdExpiry[zId]
		if exp then
			if clockFn() < exp then return false, 1.0, 1.0 else deadIdExpiry[zId] = nil end
		end
	end

	local hum = model:FindFirstChildOfClass("Humanoid")
	if hum then
		if hum.Health <= 0 or hum:GetState() == Enum.HumanoidStateType.Dead then
			deadRegistry[model] = true
			return false, 0, 1.0
		end
	end

	local depleted, barRatio, barTierMul = readHealthBarMetrics(model)
	if depleted then
		deadRegistry[model] = true
		return false, 0, barTierMul
	end

	if model:GetAttribute("Dead") == true
		or model:GetAttribute("IsDead") == true
		or model:GetAttribute("Dying") == true
		or model:GetAttribute("Alive") == false
		or model:GetAttribute("Ragdoll") == true then
		deadRegistry[model] = true
		return false, 0, barTierMul
	end

	local attrHp = model:GetAttribute("Health") or model:GetAttribute("HP")
	if typeof(attrHp) == "number" and attrHp <= 0 then
		deadRegistry[model] = true
		return false, 0, barTierMul
	end

	local state = model:GetAttribute("State")
	if typeof(state) == "number" and IGNORE_STATE[state] then
		return false, barRatio, barTierMul
	elseif typeof(state) == "string" then
		local ls = state:lower()
		if ls:find("dead") or ls:find("die") or ls:find("death") or ls:find("burrow") or ls:find("dive") then
			return false, barRatio, barTierMul
		end
	end

	local head = model:FindFirstChild("Head")
	local body = model:FindFirstChild("Torso") or model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("UpperTorso") or model.PrimaryPart
	if not head and not body then return false, barRatio, barTierMul end

	if head and head:IsA("BasePart") and head.Transparency >= 0.45 then
		deadRegistry[model] = true
		return false, 0, barTierMul
	end
	if body and body:IsA("BasePart") and body.Transparency >= 0.45 then
		deadRegistry[model] = true
		return false, 0, barTierMul
	end

	local typeName = model:GetAttribute("Type") or model:GetAttribute("Kind") or model.Name
	if typeName ~= "Crawler" and not isBossModel(model) and body and body:IsA("BasePart") then
		if body.CFrame.UpVector.Y < 0.45 then
			deadRegistry[model] = true
			return false, 0, barTierMul
		end
	end

	return true, barRatio, barTierMul
end

local function markDeadPayload(...)
	local expireAt = clockFn() + 2.5
	for _, v in ipairs({ ... }) do
		if typeof(v) == "Instance" and v:IsA("Model") then
			deadRegistry[v] = true
			if STATE.LockedModel == v then
				STATE.LockedModel = nil
				STATE.LockedPos = nil
			end
		elseif typeof(v) == "table" then
			local id = v.Id or v.ZombieId or v.id
			local ev = v.Event or v.Type or v.Action or v.State
			if id ~= nil and (ev == nil or tostring(ev):lower():find("die") or tostring(ev):lower():find("dead") or tostring(ev):lower():find("kill")) then
				deadIdExpiry[id] = expireAt
				if STATE.LockedModel then
					local curId = STATE.LockedModel:GetAttribute("Id") or STATE.LockedModel:GetAttribute("ZombieId") or STATE.LockedModel:GetAttribute("UID")
					if curId == id then
						STATE.LockedModel = nil
						STATE.LockedPos = nil
					end
				end
			end
			if typeof(v.Model) == "Instance" then
				deadRegistry[v.Model] = true
				if STATE.LockedModel == v.Model then
					STATE.LockedModel = nil
					STATE.LockedPos = nil
				end
			end
		end
	end
end

if KillCreditRemote and KillCreditRemote:IsA("RemoteEvent") then
	table.insert(connections, KillCreditRemote.OnClientEvent:Connect(markDeadPayload))
end

if ZombieEventRemote and ZombieEventRemote:IsA("RemoteEvent") then
	table.insert(connections, ZombieEventRemote.OnClientEvent:Connect(function(kind, payload, ...)
		if typeof(kind) == "string" then
			local lk = kind:lower()
			if lk:find("die") or lk:find("dead") or lk:find("death") or lk:find("kill") or lk:find("despawn") then
				if typeof(payload) == "number" or typeof(payload) == "string" then
					deadIdExpiry[payload] = clockFn() + 2.5
				else
					markDeadPayload(payload, ...)
				end
			end
		elseif typeof(kind) == "table" then
			markDeadPayload(kind, payload, ...)
		end
	end))
end

--// =========================================================================
--// ANTI TEMBOK & ANTI BUKIT / TANAH BERGELOMBANG (FIX BayGlass + FALLBACK)
--// =========================================================================
local obstacleParams = RaycastParams.new()
obstacleParams.FilterType = Enum.RaycastFilterType.Exclude
obstacleParams.RespectCanCollide = true
obstacleParams.IgnoreWater = true

local function updateObstacleFilter()
	local ignore = {}
	if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
	if Camera then table.insert(ignore, Camera) end
	for _, folderName in ipairs({ "ZY_Zombies", "ZY_Allies", "ZY_Loot", "ZY_Supply" }) do
		local f = workspace:FindFirstChild(folderName)
		if f then table.insert(ignore, f) end
	end
	for i = 1, #lobbyDummyModels do
		table.insert(ignore, lobbyDummyModels[i])
	end
	obstacleParams.FilterDescendantsInstances = ignore
end

local function isSolidObstacle(inst)
	if not inst then return false end
	if inst:IsA("Terrain") then return true end
	if inst:IsA("BasePart") then
		if inst.Name == "BayGlass" or inst.Name == "RailGlass" then return false end
		if inst:GetAttribute("NoStand") == true and inst.Transparency >= 0.98 then return false end
		if inst.Transparency >= 0.98 and inst.Material ~= Enum.Material.Glass then return false end
		return true
	end
	return true
end

local function raycastSolidObstacle(origin, dirUnit, maxDist)
	local curOrigin = origin
	local remaining = maxDist

	STATE.InternalRay = true
	for _ = 1, 4 do
		if remaining <= 0.1 then break end
		local ok, res = pcall(workspace.Raycast, workspace, curOrigin, dirUnit * remaining, obstacleParams)
		if not ok or not res then
			STATE.InternalRay = false
			return nil
		end
		if isSolidObstacle(res.Instance) then
			STATE.InternalRay = false
			return res
		end
		local step = (res.Position - curOrigin).Magnitude + 0.08
		curOrigin = curOrigin + dirUnit * step
		remaining = remaining - step
	end
	STATE.InternalRay = false
	return nil
end

local hasSpherecast = false
pcall(function() hasSpherecast = (typeof(workspace.Spherecast) == "function") end)

local function isPathFreeOfWallsAndHills(origin, targetPos)
	local diff = targetPos - origin
	local totalDist = diff.Magnitude
	if totalDist <= 1.2 then return true end

	local dirUnit = diff.Unit
	local rayDist = math.max(0.4, totalDist - 0.45)

	if raycastSolidObstacle(origin, dirUnit, rayDist) ~= nil then
		return false
	end

	local startOffset = 0.85
	local sphereDist = rayDist - startOffset - 0.35
	if totalDist > 5.0 and sphereDist > 0.6 then
		if hasSpherecast then
			STATE.InternalRay = true
			local okSph, hitSph = pcall(
				workspace.Spherecast,
				workspace,
				origin + dirUnit * startOffset,
				CONFIG.ObstacleClearance,
				dirUnit * sphereDist,
				obstacleParams
			)
			STATE.InternalRay = false
			if okSph and hitSph and isSolidObstacle(hitSph.Instance) then
				return false
			end
		else
			local lowOrigin = origin + Vector3.new(0, -CONFIG.ObstacleClearance, 0) + dirUnit * startOffset
			if raycastSolidObstacle(lowOrigin, dirUnit, sphereDist) ~= nil then
				return false
			end
		end
	end

	return true
end

local function isHeadBuriedInGround(targetPos)
	local hit = raycastSolidObstacle(targetPos + Vector3.new(0, 1.0, 0), Vector3.new(0, -1, 0), 0.9)
	if hit and hit.Instance then
		if hit.Instance:IsA("Terrain") then return true end
		if hit.Normal.Y > 0.5 and hit.Position.Y > (targetPos.Y + 0.1) then return true end
	end
	return false
end

local function getGunOrigin(char, camPos)
	if currentWeapon.Muzzle and currentWeapon.Muzzle.Parent and char and currentWeapon.Muzzle:IsDescendantOf(char) then
		if currentWeapon.Muzzle:IsA("Attachment") then return currentWeapon.Muzzle.WorldPosition end
		if currentWeapon.Muzzle:IsA("BasePart") then return currentWeapon.Muzzle.Position end
	end
	local charHead = char and char:FindFirstChild("Head")
	if charHead and charHead:IsA("BasePart") then return charHead.Position end
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then return root.Position + Vector3.new(0, 1.5, 0) end
	return camPos
end

local function getHeadPosition(model)
	local head = model:FindFirstChild("Head")
	if head and head:IsA("BasePart") and head.Transparency < 0.45 then
		return head.Position + (head.AssemblyLinearVelocity * CONFIG.LeadFactor)
	end

	local typeName = model:GetAttribute("Type") or model:GetAttribute("Kind") or model.Name
	local hOffset = ZOMBIE_HEAD_HEIGHT[typeName] or 4.4

	if typeName == "HiveMind" or typeName == "Progenitor" then
		for _, desc in ipairs(model:GetDescendants()) do
			if desc:IsA("BasePart") and desc.Transparency < 0.95 then
				local n = desc.Name:lower()
				if n:find("head") or n:find("heart") or n:find("sac") or n:find("cyst") then
					return desc.Position
				end
			end
		end
	end

	local body = model:FindFirstChild("Torso") or model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
	if body and body:IsA("BasePart") then
		local okBb, bbCf, bbSize = pcall(model.GetBoundingBox, model)
		if okBb and bbCf and bbSize then
			local bottomY = bbCf.Position.Y - (bbSize.Y * 0.5)
			local topClampY = bbCf.Position.Y + (bbSize.Y * 0.42)
			local headY = math.min(bottomY + hOffset, topClampY)
			return Vector3.new(body.Position.X, headY, body.Position.Z)
				+ (body.AssemblyLinearVelocity * CONFIG.LeadFactor)
		end
		return body.Position + Vector3.new(0, 1.8, 0)
	end
	return nil
end

local function getMouseFovOrigin(vp)
	if UserInputService.MouseBehavior == Enum.MouseBehavior.Default then
		return UserInputService:GetMouseLocation()
	end
	return Vector2.new(vp.X * 0.5, vp.Y * 0.5)
end

--// TARGETING ENGINE: JARAK TERDEKAT DULU + PRIORITAS HP BESAR DEKAT KARAKTER (FOV & 360°)
local function findBestCleanTarget(fovOrigin)
	local camPos = Camera.CFrame.Position
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local charPos = (root and root.Position) or camPos
	local gunOrigin = getGunOrigin(char, camPos)
	local maxRange = math.min(CONFIG.MaxDistance, currentWeapon.Range or CONFIG.MaxDistance)

	local useMouseFov = CONFIG.MouseFOV
	local fovRad = CONFIG.MouseFOVRadius
	local candidates = {}

	for i = 1, #activeTargets do
		local model = activeTargets[i]
		local alive, barRatio, barTierMul = isZombieAlive(model)
		if alive then
			local headPos = getHeadPosition(model)
			if headPos then
				local dist3D = (headPos - charPos).Magnitude
				if dist3D <= maxRange then
					local passFov = true
					if useMouseFov then
						local sp, onScreen = Camera:WorldToViewportPoint(headPos)
						if not onScreen or sp.Z <= 0 then
							passFov = false
						else
							local d2D = (Vector2.new(sp.X, sp.Y) - fovOrigin).Magnitude
							if d2D > fovRad then
								passFov = false
							end
						end
					end

					if passFov then
						local estHp = getZombieEstimatedHP(model, barRatio, barTierMul)
						table.insert(candidates, {
							model = model,
							pos = headPos,
							dist3D = dist3D,
							hp = estHp,
						})
					end
				end
			end
		end
	end

	if #candidates == 0 then
		return nil, nil, 0, 0
	end

	table.sort(candidates, function(a, b)
		if math.abs(a.dist3D - b.dist3D) <= 0.5 then
			return a.hp > b.hp
		end
		return a.dist3D < b.dist3D
	end)

	local bestCandidate = nil
	local bestScore = -1
	local minCleanDist = nil
	local limit = math.min(#candidates, 16)

	for i = 1, limit do
		local c = candidates[i]
		if minCleanDist and c.dist3D > (minCleanDist + CONFIG.HighHpNearBand) then
			break
		end

		if not isHeadBuriedInGround(c.pos)
			and isPathFreeOfWallsAndHills(camPos, c.pos)
			and isPathFreeOfWallsAndHills(gunOrigin, c.pos) then

			if not minCleanDist then
				minCleanDist = c.dist3D
			end

			local threatScore = c.hp / ((c.dist3D + 6) ^ 1.5)
			if threatScore > bestScore then
				bestScore = threatScore
				bestCandidate = c
			end
		end
	end

	if bestCandidate then
		return bestCandidate.model, bestCandidate.pos, bestCandidate.dist3D, bestCandidate.hp
	end

	return nil, nil, 0, 0
end

--// =========================================================================
--// ENGINE TEMBAK, AUTO SWAP SLOT 1↔2, BG RELOAD, SMART RELOAD, SKILL Q & ULTI E
--// =========================================================================
local function safeSendKey(keyCode, holdSec)
	if not VirtualInputManager then return end
	spawnFn(function()
		pcall(function()
			VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
			waitFn(holdSec or 0.05)
			VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
		end)
	end)
end

local function setScriptMouseDown(state)
	local vp = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)
	local x, y = vp.X * 0.5, vp.Y * 0.5

	if state == scriptHoldingMouse then return end
	scriptHoldingMouse = state

	if state then
		activeClickX, activeClickY = x, y
		local usedNative = false
		if typeof(mouse1press) == "function" then
			usedNative = pcall(mouse1press)
		end
		if not usedNative and VirtualInputManager then
			pcall(function()
				VirtualInputManager:SendMouseButtonEvent(activeClickX, activeClickY, 0, true, game, 1)
			end)
		end
	else
		local usedNative = false
		if typeof(mouse1release) == "function" then
			usedNative = pcall(mouse1release)
		end
		if not usedNative and VirtualInputManager then
			pcall(function()
				VirtualInputManager:SendMouseButtonEvent(activeClickX, activeClickY, 0, false, game, 1)
			end)
		end
	end
end

local function forceReleaseFire()
	tapState.active = false
	setScriptMouseDown(false)
	STATE.Firing = false
end

local function stepWeaponFire(shouldFire, now)
	if not shouldFire then
		tapState.active = false
		setScriptMouseDown(false)
		STATE.Firing = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
		return
	end

	if currentWeapon.IsStarfall then
		if now < starfallReleaseUntil then
			setScriptMouseDown(false)
			STATE.Firing = false
			return
		elseif liveAmmo.LitStars >= 5 then
			starfallReleaseUntil = now + 0.38
			setScriptMouseDown(false)
			STATE.Firing = false
			return
		end
	end

	STATE.Firing = true
	local mode = currentWeapon.Mode

	if mode == "Auto" then
		tapState.active = false
		setScriptMouseDown(true)
		return
	end

	if mode == "Charge" then
		local holdTime = (currentWeapon.ChargeTime or 1.0) + 0.06
		if tapState.active then
			if now >= tapState.releaseAt then
				tapState.active = false
				setScriptMouseDown(false)
			end
		elseif now >= tapState.nextAt then
			tapState.active = true
			tapState.releaseAt = now + holdTime
			tapState.nextAt = now + holdTime + 0.08
			setScriptMouseDown(true)
		end
		return
	end

	local fireMul = tonumber(LocalPlayer:GetAttribute("FireRateMul")) or 1
	local effRpm = math.max(40, (currentWeapon.RPM or 300) * fireMul)
	local interval = (mode == "Burst")
		and math.max(0.18, currentWeapon.BurstDelay or 0.28)
		or math.max(0.045, (60 / effRpm) * 0.90)

	if tapState.active then
		if now >= tapState.releaseAt then
			tapState.active = false
			setScriptMouseDown(false)
		end
	elseif now >= tapState.nextAt then
		tapState.active = true
		tapState.releaseAt = now + 0.022
		tapState.nextAt = now + interval
		setScriptMouseDown(true)
	end
end

local function triggerReload()
	if not currentWeapon.IsFirearm or currentWeapon.IsHeat or liveAmmo.Heat or not isWindowFocused then return end
	if not liveAmmo.Endless and liveAmmo.Reserve ~= nil and liveAmmo.Reserve <= 0 then return end

	local now = clockFn()
	if isReloading or (now - lastReloadTime) < 0.7 then return end

	isReloading = true
	lastReloadTime = now
	forceReleaseFire()
	safeSendKey(Enum.KeyCode.R, 0.05)

	local isShellShotgun = (currentWeapon.ShellTime ~= nil)
	local maxWait = isShellShotgun
		and (currentWeapon.ReloadTime + (currentWeapon.ShellTime * currentWeapon.EffectiveMag) + 0.9)
		or (math.max(0.6, currentWeapon.ReloadTime or 1.6) + 0.45)

	spawnFn(function()
		local startWait = clockFn()
		local lastMagSeen = liveAmmo.Mag or 0
		local lastShellGainAt = startWait

		while running and isReloading do
			waitFn(0.05)
			local t = clockFn()
			if (t - startWait) >= maxWait then break end

			local curMag = liveAmmo.Mag or 0
			if isShellShotgun then
				if curMag >= currentWeapon.EffectiveMag then break end
				if not liveAmmo.Endless and liveAmmo.Reserve ~= nil and liveAmmo.Reserve <= 0 then break end
				if curMag > lastMagSeen then
					lastMagSeen = curMag
					lastShellGainAt = t
				elseif curMag > 0 and (t - lastShellGainAt) >= (currentWeapon.ShellTime + 0.55) then
					break
				end
			else
				if curMag > CONFIG.ReloadAtAmmo then break end
			end
		end
		isReloading = false
	end)
end

local function canSwapToOtherSlot(curSlot, now)
	if now < swapFailCooldownUntil then return false end
	local otherSlot = (curSlot == 1) and 2 or 1
	local other = slotMemory[otherSlot]

	if other.mag ~= nil and other.mag <= 0 and not other.endless and other.reserve ~= nil and other.reserve <= 0 then
		return false
	end

	if other.mag ~= nil and other.mag <= CONFIG.ReloadAtAmmo then
		if bgReloadVerdict == "STRICT" then return false end
		if other.bgPendingCheck and now < other.bgReadyAt then return false end
		if not other.bgPendingCheck then return false end
	end

	return true
end

local function triggerAutoSwap(curSlot, tryBgReload)
	local now = clockFn()
	if now < swapLockUntil or not isWindowFocused then return false end

	local otherSlot = (curSlot == 1) and 2 or 1
	local targetKey = (otherSlot == 2) and Enum.KeyCode.Two or Enum.KeyCode.One
	local oldReloadDur = currentWeapon.ReloadTime or 1.6
	local canBg = tryBgReload and CONFIG.BgReload and (bgReloadVerdict ~= "STRICT")
		and (liveAmmo.Endless or liveAmmo.Reserve == nil or liveAmmo.Reserve > 0)

	swapLockUntil = now + CONFIG.SwapCooldown
	forceReleaseFire()

	spawnFn(function()
		if canBg then
			local firedRemote = false
			if ReloadRemote and ReloadRemote:IsA("RemoteEvent") then
				firedRemote = pcall(function() ReloadRemote:FireServer() end)
			end
			if not firedRemote and VirtualInputManager then
				pcall(function()
					VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.R, false, game)
					waitFn(0.03)
					VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.R, false, game)
				end)
			end

			local mem = slotMemory[curSlot]
			if mem then
				mem.bgReadyAt = clockFn() + oldReloadDur + 0.15
				mem.bgPendingCheck = true
			end

			waitFn(CONFIG.BgReloadPreSwapDelay)
		end

		if VirtualInputManager then
			pcall(function()
				VirtualInputManager:SendKeyEvent(true, targetKey, false, game)
				waitFn(0.05)
				VirtualInputManager:SendKeyEvent(false, targetKey, false, game)
			end)
		end

		waitFn(0.48)
		if running then
			pcall(syncWeaponAndAmmoFromHud)
			if currentWeapon.Slot == curSlot then
				swapFailCooldownUntil = clockFn() + 2.5
				if CONFIG.AutoReload and liveAmmo.Mag ~= nil and liveAmmo.Mag <= CONFIG.ReloadAtAmmo then
					triggerReload()
				end
			end
		end
	end)

	return true
end

local function tryTriggerSkillQ(now, targetDist, char)
	if not CONFIG.AutoSkillQ or not liveSkillQ.Ready or not isWindowFocused then return end
	if (now - lastSkillQTrigger) < CONFIG.SkillQCooldown then return end
	if (now - lastAbilityInputTime) < 0.25 then return end

	local shouldTrigger = false
	if liveSkillQ.HealTrigger then
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and hum.MaxHealth > 0 and (hum.Health / hum.MaxHealth) <= liveSkillQ.HealTrigger then
			shouldTrigger = true
		end
	elseif targetDist > 0 and targetDist <= liveSkillQ.Range then
		shouldTrigger = true
	end

	if not shouldTrigger then return end

	lastSkillQTrigger = now
	lastAbilityInputTime = now
	if liveSkillQ.Aimed then
		STATE.UltiAimUntil = math.max(STATE.UltiAimUntil, now + 0.40)
	end

	safeSendKey(Enum.KeyCode.Q, 0.05)
	spawnFn(function()
		waitFn(0.22)
		if running then pcall(syncSkillQState) end
	end)
end

local function tryTriggerUlti(now, targetDist)
	if not CONFIG.AutoUlti or not liveUlti.Ready or not isWindowFocused then return end
	if (now - lastUltiTrigger) < CONFIG.UltiCooldown then return end
	if (now - lastAbilityInputTime) < 0.25 then return end
	if targetDist <= 0 or targetDist > liveUlti.Range then return end

	lastUltiTrigger = now
	lastAbilityInputTime = now
	if liveUlti.Windup > 0 then
		STATE.UltiAimUntil = math.max(STATE.UltiAimUntil, now + liveUlti.Windup + 0.35)
	end

	safeSendKey(Enum.KeyCode.E, 0.06)
	spawnFn(function()
		waitFn(0.22)
		if running then pcall(syncUltiState) end
	end)
end

table.insert(connections, UserInputService.WindowFocusReleased:Connect(function()
	isWindowFocused = false
	forceReleaseFire()
end))
table.insert(connections, UserInputService.WindowFocused:Connect(function()
	isWindowFocused = true
end))
if GuiService then
	table.insert(connections, GuiService.MenuOpened:Connect(function()
		forceReleaseFire()
	end))
end

--// =========================================================================
--// UNIVERSAL GUI MOUNTING (gethui -> CoreGui -> PlayerGui, BERSIHKAN GHOST)
--// =========================================================================
local UI_NAME = "ZDayAutoAssistUI"

local function cleanupOldUis()
	local targets = {}
	pcall(function()
		if typeof(gethui) == "function" then
			local h = gethui()
			if typeof(h) == "Instance" then table.insert(targets, h) end
		end
	end)
	local cg = safeGetService("CoreGui")
	if cg then table.insert(targets, cg) end
	local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if pg then table.insert(targets, pg) end

	for _, container in ipairs(targets) do
		for _, oldName in ipairs({ UI_NAME, "ZDayHeadshotUI", "ZDayTrackCrosshair", "ZDayControlPanelUI" }) do
			pcall(function()
				local old = container:FindFirstChild(oldName)
				if old then old:Destroy() end
			end)
		end
	end
end

local function mountScreenGui(gui)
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
	if mounted then return end

	local cg = safeGetService("CoreGui")
	if cg then
		pcall(function()
			gui.Parent = cg
			mounted = (gui.Parent == cg)
		end)
		if mounted then return end
	end

	local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)
	if pg then
		pcall(function() gui.Parent = pg end)
	end
end

cleanupOldUis()

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = UI_NAME
ScreenGui.IgnoreGuiInset = true
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 100
mountScreenGui(ScreenGui)
ScreenGuiRef = ScreenGui

--// Lingkaran Mouse FOV (mengikuti kursor mouse, sembunyi otomatis jika Mouse FOV OFF)
local FovCircle = Instance.new("Frame")
FovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
FovCircle.Position = UDim2.fromScale(0.5, 0.5)
FovCircle.Size = UDim2.fromOffset(CONFIG.MouseFOVRadius * 2, CONFIG.MouseFOVRadius * 2)
FovCircle.BackgroundTransparency = 1
FovCircle.Visible = CONFIG.MouseFOV
FovCircle.Parent = ScreenGui
Instance.new("UICorner", FovCircle).CornerRadius = UDim.new(1, 0)
local FovStroke = Instance.new("UIStroke")
FovStroke.Color = Color3.fromRGB(0, 235, 165)
FovStroke.Transparency = 0.52
FovStroke.Thickness = 1.4
FovStroke.Parent = FovCircle

--// Tracking Crosshair
local Crosshair = Instance.new("Frame")
Crosshair.AnchorPoint = Vector2.new(0.5, 0.5)
Crosshair.Size = UDim2.fromOffset(24, 24)
Crosshair.Position = UDim2.fromScale(0.5, 0.5)
Crosshair.BackgroundTransparency = 1
Crosshair.Parent = ScreenGui

local CrossRing = Instance.new("Frame")
CrossRing.AnchorPoint = Vector2.new(0.5, 0.5)
CrossRing.Position = UDim2.fromScale(0.5, 0.5)
CrossRing.Size = UDim2.fromOffset(18, 18)
CrossRing.BackgroundTransparency = 1
CrossRing.Parent = Crosshair
Instance.new("UICorner", CrossRing).CornerRadius = UDim.new(1, 0)
local CrossRingStroke = Instance.new("UIStroke")
CrossRingStroke.Color = Color3.fromRGB(0, 255, 160)
CrossRingStroke.Thickness = 1.8
CrossRingStroke.Parent = CrossRing

local CenterDot = Instance.new("Frame")
CenterDot.AnchorPoint = Vector2.new(0.5, 0.5)
CenterDot.Position = UDim2.fromScale(0.5, 0.5)
CenterDot.Size = UDim2.fromOffset(4, 4)
CenterDot.BackgroundColor3 = Color3.fromRGB(255, 65, 65)
CenterDot.BorderSizePixel = 0
CenterDot.Parent = Crosshair
Instance.new("UICorner", CenterDot).CornerRadius = UDim.new(1, 0)

local LockTag = Instance.new("TextLabel")
LockTag.AnchorPoint = Vector2.new(0.5, 0)
LockTag.Position = UDim2.new(0.5, 0, 1, 4)
LockTag.Size = UDim2.fromOffset(230, 16)
LockTag.BackgroundTransparency = 1
LockTag.Font = Enum.Font.GothamBold
LockTag.TextSize = 11
LockTag.TextColor3 = Color3.fromRGB(255, 215, 70)
LockTag.TextStrokeTransparency = 0.4
LockTag.Text = ""
LockTag.Parent = Crosshair

--// Panel Control (Kiri Layar, Minimize [-] & Close [X], Custom Drag PC + Mobile)
local FULL_SIZE = UDim2.fromOffset(274, 388)
local MINI_SIZE = UDim2.fromOffset(274, 30)

local Main = Instance.new("Frame")
Main.Size = FULL_SIZE
Main.Position = UDim2.new(0, 20, 0.5, -194)
Main.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
Main.BorderSizePixel = 0
Main.Active = true
Main.ClipsDescendants = true
Main.Parent = ScreenGui
MainPanelRef = Main
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 8)
local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(70, 80, 100)
MainStroke.Thickness = 1
MainStroke.Parent = Main

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 30)
Header.BackgroundTransparency = 1
Header.Active = true
Header.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -60, 1, 0)
Title.Position = UDim2.fromOffset(10, 0)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.GothamBold
Title.TextSize = 12
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.TextColor3 = Color3.fromRGB(235, 240, 255)
Title.Text = "Z-Day Combat  [RightShift]"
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

-- Custom Universal Drag (Mouse + Mobile Touch)
do
	local dragInput, dragStart, startPos = nil, nil, nil
	table.insert(connections, Header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			isDraggingPanel = true
			forceReleaseFire()
			dragStart = input.Position
			startPos = Main.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					isDraggingPanel = false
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
		if isDraggingPanel and input == dragInput and dragStart and startPos then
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

local InfoBar = Instance.new("TextLabel")
InfoBar.Size = UDim2.new(1, -16, 0, 34)
InfoBar.Position = UDim2.fromOffset(8, 2)
InfoBar.BackgroundColor3 = Color3.fromRGB(28, 31, 38)
InfoBar.BorderSizePixel = 0
InfoBar.Font = Enum.Font.GothamMedium
InfoBar.TextSize = 10
InfoBar.TextWrapped = true
InfoBar.TextColor3 = Color3.fromRGB(190, 205, 225)
InfoBar.Text = "Syncing HUD..."
InfoBar.Parent = Body
Instance.new("UICorner", InfoBar).CornerRadius = UDim.new(0, 5)

local buttons = {}
local function makeToggle(yPos, label, key)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -16, 0, 22)
	btn.Position = UDim2.fromOffset(8, yPos)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.BorderSizePixel = 0
	btn.Parent = Body
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)

	local function refresh()
		local on = CONFIG[key]
		btn.BackgroundColor3 = on and Color3.fromRGB(46, 155, 92) or Color3.fromRGB(55, 60, 72)
		btn.Text = string.format("%s: %s", label, on and "ON" or "OFF")
		if key == "AutoHeadshot" then STATE.AutoHeadshot = on end
	end

	btn.MouseButton1Click:Connect(function()
		CONFIG[key] = not CONFIG[key]
		if key == "AutoShoot" and not CONFIG.AutoShoot then
			forceReleaseFire()
		elseif key == "NoRecoil" or key == "NoAnim" then
			pcall(syncWeaponConfigPatches, false)
		elseif key == "BgReload" and CONFIG.BgReload then
			bgReloadVerdict = "TEST"
		elseif key == "InstantPrompt" then
			pcall(refreshAllPrompts, CONFIG.InstantPrompt)
		end
		refresh()
	end)

	refresh()
	buttons[key] = refresh
end

makeToggle(40,  "[F1] Auto Shoot",       "AutoShoot")
makeToggle(66,  "[F2] Auto Headshot",    "AutoHeadshot")
makeToggle(92,  "[F3] Auto Reload",      "AutoReload")
makeToggle(118, "[F4] No Recoil",        "NoRecoil")
makeToggle(144, "[F5] Auto Ulti (E)",    "AutoUlti")
makeToggle(170, "[H] Auto Skill (Q)",    "AutoSkillQ")
makeToggle(196, "[F10] Auto Swap 1-2",   "AutoSwap")
makeToggle(222, "BG Reload Exploit",     "BgReload")
makeToggle(248, "[B] Instant Prompt",    "InstantPrompt")
makeToggle(274, "[N] No Anim (Fire/Rld)", "NoAnim")

-- Baris Mouse FOV: [T] Mouse FOV (200) + tombol [-] & [+]
do
	local fovBtn = Instance.new("TextButton")
	fovBtn.Size = UDim2.new(1, -76, 0, 22)
	fovBtn.Position = UDim2.fromOffset(8, 300)
	fovBtn.Font = Enum.Font.GothamBold
	fovBtn.TextSize = 11
	fovBtn.TextColor3 = Color3.new(1, 1, 1)
	fovBtn.BorderSizePixel = 0
	fovBtn.Parent = Body
	Instance.new("UICorner", fovBtn).CornerRadius = UDim.new(0, 5)

	local minusBtn = Instance.new("TextButton")
	minusBtn.Size = UDim2.fromOffset(26, 22)
	minusBtn.Position = UDim2.new(1, -64, 0, 300)
	minusBtn.BackgroundColor3 = Color3.fromRGB(45, 50, 62)
	minusBtn.Font = Enum.Font.GothamBold
	minusBtn.TextSize = 14
	minusBtn.TextColor3 = Color3.new(1, 1, 1)
	minusBtn.Text = "-"
	minusBtn.BorderSizePixel = 0
	minusBtn.Parent = Body
	Instance.new("UICorner", minusBtn).CornerRadius = UDim.new(0, 5)

	local plusBtn = Instance.new("TextButton")
	plusBtn.Size = UDim2.fromOffset(26, 22)
	plusBtn.Position = UDim2.new(1, -34, 0, 300)
	plusBtn.BackgroundColor3 = Color3.fromRGB(45, 50, 62)
	plusBtn.Font = Enum.Font.GothamBold
	plusBtn.TextSize = 14
	plusBtn.TextColor3 = Color3.new(1, 1, 1)
	plusBtn.Text = "+"
	plusBtn.BorderSizePixel = 0
	plusBtn.Parent = Body
	Instance.new("UICorner", plusBtn).CornerRadius = UDim.new(0, 5)

	local function refreshMouseFov()
		local on = CONFIG.MouseFOV
		fovBtn.BackgroundColor3 = on and Color3.fromRGB(46, 155, 92) or Color3.fromRGB(55, 60, 72)
		fovBtn.Text = on and string.format("[T] Mouse FOV (%d): ON", CONFIG.MouseFOVRadius) or "[T] Mouse FOV (360°): OFF"
		FovCircle.Size = UDim2.fromOffset(CONFIG.MouseFOVRadius * 2, CONFIG.MouseFOVRadius * 2)
		FovCircle.Visible = on
	end

	fovBtn.MouseButton1Click:Connect(function()
		CONFIG.MouseFOV = not CONFIG.MouseFOV
		refreshMouseFov()
	end)
	minusBtn.MouseButton1Click:Connect(function()
		CONFIG.MouseFOVRadius = math.clamp(CONFIG.MouseFOVRadius - 25, 60, 500)
		CONFIG.MouseFOV = true
		refreshMouseFov()
	end)
	plusBtn.MouseButton1Click:Connect(function()
		CONFIG.MouseFOVRadius = math.clamp(CONFIG.MouseFOVRadius + 25, 60, 500)
		CONFIG.MouseFOV = true
		refreshMouseFov()
	end)

	refreshMouseFov()
	buttons.MouseFOV = refreshMouseFov
end

-- Baris Zoom: [X] Zoom (35) + tombol [-] & [+]
do
	local zoomBtn = Instance.new("TextButton")
	zoomBtn.Size = UDim2.new(1, -76, 0, 22)
	zoomBtn.Position = UDim2.fromOffset(8, 326)
	zoomBtn.Font = Enum.Font.GothamBold
	zoomBtn.TextSize = 11
	zoomBtn.TextColor3 = Color3.new(1, 1, 1)
	zoomBtn.BorderSizePixel = 0
	zoomBtn.Parent = Body
	Instance.new("UICorner", zoomBtn).CornerRadius = UDim.new(0, 5)

	local minusBtn = Instance.new("TextButton")
	minusBtn.Size = UDim2.fromOffset(26, 22)
	minusBtn.Position = UDim2.new(1, -64, 0, 326)
	minusBtn.BackgroundColor3 = Color3.fromRGB(45, 50, 62)
	minusBtn.Font = Enum.Font.GothamBold
	minusBtn.TextSize = 14
	minusBtn.TextColor3 = Color3.new(1, 1, 1)
	minusBtn.Text = "-"
	minusBtn.BorderSizePixel = 0
	minusBtn.Parent = Body
	Instance.new("UICorner", minusBtn).CornerRadius = UDim.new(0, 5)

	local plusBtn = Instance.new("TextButton")
	plusBtn.Size = UDim2.fromOffset(26, 22)
	plusBtn.Position = UDim2.new(1, -34, 0, 326)
	plusBtn.BackgroundColor3 = Color3.fromRGB(45, 50, 62)
	plusBtn.Font = Enum.Font.GothamBold
	plusBtn.TextSize = 14
	plusBtn.TextColor3 = Color3.new(1, 1, 1)
	plusBtn.Text = "+"
	plusBtn.BorderSizePixel = 0
	plusBtn.Parent = Body
	Instance.new("UICorner", plusBtn).CornerRadius = UDim.new(0, 5)

	local function refreshZoom()
		local on = CONFIG.Zoom
		zoomBtn.BackgroundColor3 = on and Color3.fromRGB(46, 155, 92) or Color3.fromRGB(55, 60, 72)
		zoomBtn.Text = string.format("[X] Zoom (%d): %s", CONFIG.ZoomFOV, on and "ON" or "OFF")
	end

	zoomBtn.MouseButton1Click:Connect(function()
		setZoomEnabled(not CONFIG.Zoom)
		refreshZoom()
	end)
	minusBtn.MouseButton1Click:Connect(function()
		CONFIG.ZoomFOV = math.clamp(CONFIG.ZoomFOV - 10, 15, 115)
		setZoomEnabled(true)
		refreshZoom()
	end)
	plusBtn.MouseButton1Click:Connect(function()
		CONFIG.ZoomFOV = math.clamp(CONFIG.ZoomFOV + 10, 15, 115)
		setZoomEnabled(true)
		refreshZoom()
	end)

	refreshZoom()
	buttons.Zoom = refreshZoom
end

table.insert(connections, UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	local kc = input.KeyCode
	if kc == Enum.KeyCode.F1 then
		CONFIG.AutoShoot = not CONFIG.AutoShoot
		if not CONFIG.AutoShoot then forceReleaseFire() end
		buttons.AutoShoot()
	elseif kc == Enum.KeyCode.F2 then
		CONFIG.AutoHeadshot = not CONFIG.AutoHeadshot
		buttons.AutoHeadshot()
	elseif kc == Enum.KeyCode.F3 then
		CONFIG.AutoReload = not CONFIG.AutoReload
		buttons.AutoReload()
	elseif kc == Enum.KeyCode.F4 then
		CONFIG.NoRecoil = not CONFIG.NoRecoil
		pcall(syncWeaponConfigPatches, false)
		buttons.NoRecoil()
	elseif kc == Enum.KeyCode.F5 then
		CONFIG.AutoUlti = not CONFIG.AutoUlti
		buttons.AutoUlti()
	elseif kc == Enum.KeyCode.H then
		CONFIG.AutoSkillQ = not CONFIG.AutoSkillQ
		buttons.AutoSkillQ()
	elseif kc == Enum.KeyCode.F10 then
		CONFIG.AutoSwap = not CONFIG.AutoSwap
		buttons.AutoSwap()
	elseif kc == Enum.KeyCode.B then
		CONFIG.InstantPrompt = not CONFIG.InstantPrompt
		pcall(refreshAllPrompts, CONFIG.InstantPrompt)
		buttons.InstantPrompt()
	elseif kc == Enum.KeyCode.N then
		CONFIG.NoAnim = not CONFIG.NoAnim
		pcall(syncWeaponConfigPatches, false)
		buttons.NoAnim()
	elseif kc == Enum.KeyCode.T then
		CONFIG.MouseFOV = not CONFIG.MouseFOV
		buttons.MouseFOV()
	elseif kc == Enum.KeyCode.X then
		setZoomEnabled(not CONFIG.Zoom)
		buttons.Zoom()
	elseif kc == Enum.KeyCode.RightShift then
		Main.Visible = not Main.Visible
	end
end))

--// =========================================================================
--// LOOP UTAMA (100% PCALL-GUARDED, ANTI-DRIFT, MOUSE FOV, HIGH-HP, AUTO Q & E)
--// =========================================================================
local currentCrossPos = Vector2.new(
	((Camera and Camera.ViewportSize.X) or 1280) * 0.5,
	((Camera and Camera.ViewportSize.Y) or 720) * 0.5
)
pcall(bindNativeHudElements)
pcall(syncWeaponAndAmmoFromHud)
pcall(syncSkillQState)
pcall(syncUltiState)

local hkTag = hookSupported and "HK:ON" or "HK:NO"

table.insert(connections, RunService.RenderStepped:Connect(function()
	if not running then return end

	pcall(function()
		Camera = workspace.CurrentCamera
		if not Camera then return end

		local now = clockFn()
		local vp = Camera.ViewportSize
		local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
		local fovOrigin = getMouseFovOrigin(vp)

		if (now - lastWeaponSync) >= 0.1 then
			lastWeaponSync = now
			syncWeaponAndAmmoFromHud()
			syncSkillQState()
			syncUltiState()
		end
		if (now - lastHudBindScan) >= 2.0 then
			lastHudBindScan = now
			if not hudAmmoLabel or not hudAmmoLabel:IsDescendantOf(game) then
				bindNativeHudElements()
			end
		end

		local canCombat, guardReason = getCombatGuardStatus(now)
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")

		if CONFIG.NoAnim and char and (STATE.Firing or isReloading) then
			local hum = char:FindFirstChildOfClass("Humanoid")
			local anim = hum and hum:FindFirstChildOfClass("Animator")
			if anim then scrubAnimatorTracks(anim) end
		end

		STATE.Camera = Camera
		STATE.CamPos = Camera.CFrame.Position
		STATE.CharPos = root and root.Position or nil
		if currentWeapon.Muzzle and currentWeapon.Muzzle.Parent then
			STATE.MuzzlePos = currentWeapon.Muzzle:IsA("Attachment")
				and currentWeapon.Muzzle.WorldPosition
				or currentWeapon.Muzzle.Position
		else
			STATE.MuzzlePos = nil
		end
		STATE.WeaponReady = canCombat

		local ammoStr = "-"
		if liveAmmo.Mag ~= nil then
			if liveAmmo.Heat then
				ammoStr = tostring(liveAmmo.Mag) .. "%H"
			elseif liveAmmo.Endless then
				ammoStr = tostring(liveAmmo.Mag) .. "/∞"
			else
				ammoStr = string.format("%d/%s", liveAmmo.Mag, tostring(liveAmmo.Reserve or "-"))
			end
		end

		local bgTag = CONFIG.BgReload and ("BG:" .. bgReloadVerdict) or "BG:OFF"
		local abTag = liveSkillQ.Tag .. " " .. liveUlti.Tag

		FovCircle.Position = UDim2.fromOffset(fovOrigin.X, fovOrigin.Y)
		FovCircle.Visible = CONFIG.MouseFOV and canCombat

		if not canCombat then
			STATE.LockedModel = nil
			STATE.LockedPos = nil
			forceReleaseFire()
			Crosshair.Visible = false
			InfoBar.Text = string.format("%s [S%d] | %s | %s\nPAUSED: %s", currentWeapon.Name, currentWeapon.Slot, ammoStr, abTag, guardReason)
			return
		end

		-- Penanganan Magazin Kosong: Prioritaskan Auto Swap (+ BG Reload Test), fallback ke Auto Reload
		if not liveAmmo.Heat and liveAmmo.Mag ~= nil and liveAmmo.Mag <= CONFIG.ReloadAtAmmo and not isReloading and now >= swapLockUntil then
			local swapped = false
			if CONFIG.AutoSwap and canSwapToOtherSlot(currentWeapon.Slot, now) then
				swapped = triggerAutoSwap(currentWeapon.Slot, CONFIG.BgReload)
			end
			if not swapped and CONFIG.AutoReload then
				if liveAmmo.Endless or (liveAmmo.Reserve ~= nil and liveAmmo.Reserve > 0) then
					triggerReload()
				end
			end
		end

		if STATE.LockedModel then
			local stillAlive = isZombieAlive(STATE.LockedModel)
			if not stillAlive then
				STATE.LockedModel = nil
				STATE.LockedPos = nil
			end
		end

		updateObstacleFilter()

		-- Cari target terbaik: Jarak Terdekat Dulu + Prioritas HP Besar Dekat Karakter (FOV / 360°)
		local targetModel, targetPos, targetDist, targetHp = nil, nil, 0, 0
		if CONFIG.AutoHeadshot or CONFIG.AutoShoot or CONFIG.AutoUlti or CONFIG.AutoSkillQ then
			targetModel, targetPos, targetDist, targetHp = findBestCleanTarget(fovOrigin)
		end
		STATE.LockedModel = targetModel
		STATE.LockedPos = targetPos

		if targetPos then
			noTargetSince = 0
		else
			if noTargetSince == 0 then noTargetSince = now end
			if CONFIG.AutoReload and not isReloading and now >= swapLockUntil and (now - noTargetSince) >= CONFIG.IdleReloadDelay then
				local otherSlot = (currentWeapon.Slot == 1) and 2 or 1
				local otherMem = slotMemory[otherSlot]
				if not liveAmmo.Heat and liveAmmo.Mag ~= nil and liveAmmo.Mag < currentWeapon.EffectiveMag and liveAmmo.Mag <= math.floor(currentWeapon.EffectiveMag * 0.35) then
					if liveAmmo.Endless or (liveAmmo.Reserve ~= nil and liveAmmo.Reserve > 0) then
						triggerReload()
					end
				elseif CONFIG.AutoSwap and bgReloadVerdict == "STRICT" and otherMem and otherMem.mag ~= nil and otherMem.mag <= CONFIG.ReloadAtAmmo then
					if otherMem.endless or (otherMem.reserve ~= nil and otherMem.reserve > 0) then
						triggerAutoSwap(currentWeapon.Slot, false)
					end
				end
			end
		end

		-- Auto Skill Q (prioritas heal darurat atau saat target masuk range) & Auto Ulti E
		if CONFIG.AutoSkillQ and liveSkillQ.Ready then
			if liveSkillQ.HealTrigger or targetPos then
				tryTriggerSkillQ(now, targetDist, char)
			end
		end
		if CONFIG.AutoUlti and liveUlti.Ready and targetPos then
			tryTriggerUlti(now, targetDist)
		end

		Crosshair.Visible = CONFIG.AutoHeadshot
		local goalPos = CONFIG.MouseFOV and fovOrigin or center

		local isSwapping = (now < swapLockUntil)
		local fovModeTag = CONFIG.MouseFOV and ("F" .. CONFIG.MouseFOVRadius) or "360°"

		if targetPos and targetModel then
			local sp, onScreen = Camera:WorldToViewportPoint(targetPos)
			local hpTxt = formatShortHP(targetHp)
			if onScreen and sp.Z > 0 then
				goalPos = Vector2.new(
					math.clamp(sp.X, 16, vp.X - 16),
					math.clamp(sp.Y, 16, vp.Y - 16)
				)
				LockTag.Text = string.format("HEAD • %s [%dm | %s HP]", targetModel.Name, math.floor(targetDist), hpTxt)
			else
				goalPos = center
				LockTag.Text = string.format("360° • %s [%dm | %s HP]", targetModel.Name, math.floor(targetDist), hpTxt)
			end
			CrossRingStroke.Color = Color3.fromRGB(255, 60, 60)
			FovStroke.Color = Color3.fromRGB(255, 80, 80)

			local statusLine
			if isSwapping then
				statusLine = string.format("SWAPPING... | %s | %s", bgTag, hkTag)
			elseif isReloading then
				statusLine = string.format("RELOADING %s | %s | %s", ammoStr, bgTag, hkTag)
			else
				statusLine = string.format("LOCK: %s [%dm|%s] | %s", targetModel.Name, math.floor(targetDist), hpTxt, bgTag)
			end
			InfoBar.Text = string.format("%s [S%d|%s] | %s | %s\n%s", currentWeapon.Name, currentWeapon.Slot, fovModeTag, ammoStr, abTag, statusLine)
		else
			CrossRingStroke.Color = Color3.fromRGB(0, 255, 160)
			FovStroke.Color = Color3.fromRGB(0, 235, 165)
			LockTag.Text = ""
			local statusLine
			if isSwapping then
				statusLine = string.format("SWAPPING... | %s | %s", bgTag, hkTag)
			elseif isReloading then
				statusLine = string.format("RELOADING %s | %s | %s", ammoStr, bgTag, hkTag)
			else
				statusLine = string.format("Wait (%d) | NR:%d | %s", #activeTargets, patchedWeaponCount, bgTag)
			end
			InfoBar.Text = string.format("%s [S%d|%s] | %s | %s\n%s", currentWeapon.Name, currentWeapon.Slot, fovModeTag, ammoStr, abTag, statusLine)
		end

		currentCrossPos = currentCrossPos:Lerp(goalPos, CONFIG.CrosshairSmooth)
		Crosshair.Position = UDim2.fromOffset(currentCrossPos.X, currentCrossPos.Y)

		if isReloading or isSwapping or not CONFIG.AutoShoot then
			stepWeaponFire(false, now)
			return
		end

		if targetPos and targetModel then
			lastTargetSeen = now
			stepWeaponFire(true, now)
		elseif currentWeapon.Mode == "Auto" and (now - lastTargetSeen) <= CONFIG.FireHoldBuffer then
			stepWeaponFire(true, now)
		else
			stepWeaponFire(false, now)
		end

		-- Anti-Drift Guard: cegah karakter jalan sendiri saat tidak menekan WASD/panah
		applyAntiDriftIfIdle(char, now)
	end)
end))

--// Cleanup bersih (dipanggil saat re-execute atau tombol [X])
local function cleanup()
	if not running then return end
	running = false
	STATE.Active = false
	STATE.WeaponReady = false
	STATE.LockedModel = nil
	STATE.LockedPos = nil
	forceReleaseFire()
	pcall(function() RunService:UnbindFromRenderStep(ZOOM_BIND_NAME) end)
	pcall(function()
		local cam = workspace.CurrentCamera
		if cam and CONFIG.Zoom then cam.FieldOfView = origCameraFOV or 70 end
		if origMaxZoomDist then LocalPlayer.CameraMaxZoomDistance = origMaxZoomDist end
	end)
	pcall(syncWeaponConfigPatches, true)
	pcall(refreshAllPrompts, false)
	for _, conn in ipairs(connections) do
		pcall(function() conn:Disconnect() end)
	end
	connections = {}
	if ScreenGui then
		pcall(function() ScreenGui:Destroy() end)
		ScreenGui = nil
	end
end

env._ZDayUniversalCombatStop = cleanup
CloseBtn.MouseButton1Click:Connect(cleanup)
