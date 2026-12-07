--// [Operation Z-Day] Universal Full Auto (Optimized Anti-Lag + Boss/Affix Fix + Auto Revive + Free Scroll/Pinch Zoom, No JSON, 0 Error)
--// - Compatible semua executor PC & Mobile (Real, Solara, Xeno, Wave, Delta, Arceus X, Codex, Vega X, dll.)
--// - Auto-hapus sisa ZDay_Combat_Config.json di workspace executor
--// - Optimasi Anti-Lag: HealthBar Cache, Boss/Body Part Cache, Smart 25Hz Sweep + 60Hz Locked Tracking, Raycast Budget (24), Anti-Redraw UI
--// - Fitur Utuh: Boss 100% tertembak (Sac/Cyst -> Heart), Affix tetap ditembak (skip THRALL), Anti-Mayat Ragdoll, Auto Revive [U], Smooth Drag, Auto Re-Trigger, Zoom Scroll/2-Jari
--// - Tab Combat: [F1] Shoot | [F2] Headshot | [F3] Reload | [F4] NoRecoil | [F5] Ulti(E) | [H] Skill(Q) | [F10] Swap 1-2 | BG Reload | [T] MouseFOV | [X] Zoom
--// - Tab Extra : [J] Auto Gadget(G) | [K] Auto Melee(V) | [U] Auto Revive | [B] Instant Prompt | [N] No Anim | Anti-Slow/Blind | Auto Loot | Auto Fast-Forward | [P] ESP
--// Hotkey Panel: [RightShift] Hide/Show (bebas konflik dengan skrip Gym F6-F9 & RightAlt)

if not game:IsLoaded() then
	pcall(function()
		game.Loaded:Wait()
	end)
end

--// Bersihkan sisa file JSON lama jika ada
pcall(function()
	if typeof(isfile) == "function" and typeof(delfile) == "function" then
		if isfile("ZDay_Combat_Config.json") then
			delfile("ZDay_Combat_Config.json")
		end
	end
end)

local function safeGetService(name)
	local ok, svc = pcall(function()
		return game:GetService(name)
	end)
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
		if typeof(g) == "table" then
			env = g
		end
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

if typeof(mouse1release) == "function" then
	pcall(mouse1release)
end

--// =========================================================================
--// KONFIGURASI (SEMUA COMBAT & UTILITY LANGSUNG ON, TANPA JSON)
--// =========================================================================
local CONFIG = {
	AutoShoot = true,
	AutoHeadshot = true,
	AutoReload = true,
	NoRecoil = true,
	AutoUlti = true,
	AutoSkillQ = true,
	AutoGadget = true,
	AutoMelee = true,
	AutoRevive = true,
	AutoSwap = true,
	BgReload = true,
	InstantPrompt = true,
	NoAnim = true,
	AntiSlowBlind = true,
	AutoLoot = true,
	AutoFastForward = true,
	ESP = true,
	MouseFOV = true,              -- Tekan [T] untuk pindah Mouse FOV <-> Full 360°
	MouseFOVRadius = 200,
	HighHpNearBand = 32,
	Zoom = false,
	ZoomFOV = 35,
	MaxCameraZoom = 120,          -- Langsung zoom out jauh saat execute, bebas scroll/pinch 0.5-120
	BgReloadPreSwapDelay = 0.05,
	SwapCooldown = 0.60,
	IdleReloadDelay = 1.1,
	MaxDistance = 360,
	LeadFactor = 0.025,
	ObstacleClearance = 0.15,
	FireHoldBuffer = 0.025,
	CrosshairSmooth = 0.65,
	ReloadAtAmmo = 0,
	UltiCooldown = 2.5,
	SkillQCooldown = 1.5,
	GadgetCooldown = 4.0,
	GadgetRange = 65,
	MeleeRange = 5.5,
	MeleeCooldown = 0.70,
	LootRange = 55,
	FullScanInterval = 0.04,      -- Sweep semua kandidat tiap 40ms (~25Hz), target aktif tetap dilacak 60+Hz
	MaxLosChecks = 24,            -- Batas maksimal pengecekan LOS non-boss per sweep (Boss selalu dicek penuh)
}

--// =========================================================================
--// FALLBACK DATABASE LENGKAP DARI DUMP (Weapons, Abilities Q & E, Zombies)
--// =========================================================================
local FALLBACK_WEAPONS = {
	-- Rifles (Slot 1)
	["M16A2"]             = { Slot = 1, Mode = "Burst",  RPM = 750,  Reload = 1.68, Mag = 36,  Range = 800,  WalkSpeed = 15,   BurstDelay = 0.28 },
	["AK-74N"]            = { Slot = 1, Mode = "Auto",   RPM = 440,  Reload = 1.71, Mag = 30,  Range = 700,  WalkSpeed = 15 },
	["FAMAS F1"]          = { Slot = 1, Mode = "Burst",  RPM = 850,  Reload = 1.80, Mag = 30,  Range = 800,  WalkSpeed = 15,   BurstDelay = 0.28 },
	["M1 GARAND"]         = { Slot = 1, Mode = "Semi",   RPM = 300,  Reload = 1.68, Mag = 8,   Range = 900,  WalkSpeed = 14.5 },
	["M4A1"]              = { Slot = 1, Mode = "Auto",   RPM = 525,  Reload = 1.62, Mag = 35,  Range = 700,  WalkSpeed = 15.5 },
	["G36C"]              = { Slot = 1, Mode = "Auto",   RPM = 560,  Reload = 1.53, Mag = 40,  Range = 600,  WalkSpeed = 15.5 },
	["AUG A3"]            = { Slot = 1, Mode = "Auto",   RPM = 540,  Reload = 1.71, Mag = 42,  Range = 600,  WalkSpeed = 15.5 },
	["FN FAL"]            = { Slot = 1, Mode = "Auto",   RPM = 390,  Reload = 1.74, Mag = 20,  Range = 850,  WalkSpeed = 14.5 },
	["MCX SD"]            = { Slot = 1, Mode = "Auto",   RPM = 520,  Reload = 1.65, Mag = 35,  Range = 650,  WalkSpeed = 15 },
	["AS VAL"]            = { Slot = 1, Mode = "Auto",   RPM = 650,  Reload = 1.65, Mag = 35,  Range = 650,  WalkSpeed = 15 },
	["ACR"]               = { Slot = 1, Mode = "Auto",   RPM = 530,  Reload = 1.68, Mag = 35,  Range = 650,  WalkSpeed = 15 },
	["TAVOR X95"]         = { Slot = 1, Mode = "Auto",   RPM = 530,  Reload = 1.74, Mag = 35,  Range = 650,  WalkSpeed = 15 },
	["SCAR-H"]            = { Slot = 1, Mode = "Auto",   RPM = 420,  Reload = 1.74, Mag = 20,  Range = 850,  WalkSpeed = 14.5 },
	["VOLTAIC"]           = { Slot = 1, Mode = "Auto",   RPM = 620,  Reload = 1.62, Mag = 40,  Range = 650,  WalkSpeed = 15.5 },
	["MAULER"]            = { Slot = 1, Mode = "Semi",   RPM = 330,  Reload = 1.98, Mag = 12,  Range = 850,  WalkSpeed = 14.5 },
	["HEARTSEEKER"]       = { Slot = 1, Mode = "Auto",   RPM = 600,  Reload = 1.68, Mag = 40,  Range = 650,  WalkSpeed = 15.5 },
	["PRISM"]             = { Slot = 1, Mode = "Auto",   RPM = 600,  Reload = 1.68, Mag = 40,  Range = 650,  WalkSpeed = 15.5 },
	["ARGENT"]            = { Slot = 1, Mode = "Semi",   RPM = 360,  Reload = 1.68, Mag = 12,  Range = 900,  WalkSpeed = 14.5 },
	-- SMGs (Slot 1)
	["MP5"]               = { Slot = 1, Mode = "Auto",   RPM = 540,  Reload = 1.50, Mag = 30,  Range = 400,  WalkSpeed = 16 },
	["UZI"]               = { Slot = 1, Mode = "Auto",   RPM = 560,  Reload = 1.44, Mag = 32,  Range = 400,  WalkSpeed = 16 },
	["UMP45"]             = { Slot = 1, Mode = "Auto",   RPM = 450,  Reload = 1.56, Mag = 30,  Range = 400,  WalkSpeed = 16 },
	["THOMPSON"]          = { Slot = 1, Mode = "Auto",   RPM = 480,  Reload = 1.62, Mag = 30,  Range = 400,  WalkSpeed = 16 },
	["SKORPION"]          = { Slot = 1, Mode = "Auto",   RPM = 850,  Reload = 1.32, Mag = 20,  Range = 400,  WalkSpeed = 16 },
	["MAC-10"]            = { Slot = 1, Mode = "Auto",   RPM = 900,  Reload = 1.44, Mag = 32,  Range = 400,  WalkSpeed = 16 },
	["VECTOR"]            = { Slot = 1, Mode = "Auto",   RPM = 675,  Reload = 1.38, Mag = 33,  Range = 350,  WalkSpeed = 16.5 },
	["MP7A1"]             = { Slot = 1, Mode = "Auto",   RPM = 660,  Reload = 1.44, Mag = 40,  Range = 400,  WalkSpeed = 16.5 },
	["P90"]               = { Slot = 1, Mode = "Auto",   RPM = 640,  Reload = 1.56, Mag = 50,  Range = 400,  WalkSpeed = 16.5 },
	["PP-19 BIZON"]       = { Slot = 1, Mode = "Auto",   RPM = 640,  Reload = 1.56, Mag = 64,  Range = 400,  WalkSpeed = 16.5 },
	["SIG MPX"]           = { Slot = 1, Mode = "Auto",   RPM = 675,  Reload = 1.38, Mag = 30,  Range = 350,  WalkSpeed = 16.5 },
	["STINGER"]           = { Slot = 1, Mode = "Auto",   RPM = 780,  Reload = 1.74, Mag = 60,  Range = 350,  WalkSpeed = 16.5 },
	["BLACKSTAR"]         = { Slot = 1, Mode = "Auto",   RPM = 780,  Reload = 1.44, Mag = 40,  Range = 350,  WalkSpeed = 16.5 },
	["BANSHEE"]           = { Slot = 1, Mode = "Auto",   RPM = 780,  Reload = 1.44, Mag = 40,  Range = 350,  WalkSpeed = 16.5 },
	["HELIX"]             = { Slot = 1, Mode = "Auto",   RPM = 780,  Reload = 1.44, Mag = 52,  Range = 350,  WalkSpeed = 16.5 },
	["CERBERUS"]          = { Slot = 1, Mode = "Auto",   RPM = 720,  Reload = 1.44, Mag = 60,  Range = 350,  WalkSpeed = 16.5 },
	-- Shotguns (Slot 1)
	["M870"]              = { Slot = 1, Mode = "Pump",   RPM = 72,   Reload = 0.08, ShellTime = 0.17, Mag = 6,  Range = 180, WalkSpeed = 15 },
	["SAWED-OFF"]         = { Slot = 1, Mode = "Semi",   RPM = 260,  Reload = 1.02, Mag = 2,   Range = 140,  WalkSpeed = 16 },
	["SPAS-12"]           = { Slot = 1, Mode = "Pump",   RPM = 80,   Reload = 0.09, ShellTime = 0.17, Mag = 8,  Range = 180, WalkSpeed = 15 },
	["AA-12"]             = { Slot = 1, Mode = "Auto",   RPM = 300,  Reload = 1.92, Mag = 8,   Range = 160,  WalkSpeed = 14.5 },
	["BENELLI M4"]        = { Slot = 1, Mode = "Semi",   RPM = 180,  Reload = 0.09, ShellTime = 0.17, Mag = 7,  Range = 180, WalkSpeed = 15 },
	["SAIGA-12"]          = { Slot = 1, Mode = "Semi",   RPM = 240,  Reload = 1.71, Mag = 8,   Range = 160,  WalkSpeed = 15 },
	["KSG"]               = { Slot = 1, Mode = "Pump",   RPM = 76,   Reload = 0.09, ShellTime = 0.15, Mag = 14, Range = 180, WalkSpeed = 15 },
	["STRIKER-12"]        = { Slot = 1, Mode = "Semi",   RPM = 240,  Reload = 0.09, ShellTime = 0.18, Mag = 12, Range = 160, WalkSpeed = 15 },
	["BILEBURST"]         = { Slot = 1, Mode = "Semi",   RPM = 230,  Reload = 2.16, Mag = 12,  Range = 160,  WalkSpeed = 14.5 },
	["MAGNETAR"]          = { Slot = 1, Mode = "Semi",   RPM = 230,  Reload = 2.16, Mag = 16,  Range = 160,  WalkSpeed = 14.5 },
	["AFTERSHOCK"]        = { Slot = 1, Mode = "Pump",   RPM = 76,   Reload = 1.80, Mag = 14,  Range = 300,  WalkSpeed = 15 },
	["THORNBLOOM"]        = { Slot = 1, Mode = "Semi",   RPM = 230,  Reload = 2.16, Mag = 12,  Range = 160,  WalkSpeed = 14.5 },
	["REVENANT"]          = { Slot = 1, Mode = "Semi",   RPM = 210,  Reload = 0.96, Mag = 4,   Range = 140,  WalkSpeed = 16 },
	-- Snipers (Slot 1)
	["SVD"]               = { Slot = 1, Mode = "Semi",   RPM = 200,  Reload = 1.86, Mag = 10,  Range = 1100, WalkSpeed = 14.5 },
	["MOSIN-NAGANT"]      = { Slot = 1, Mode = "Bolt",   RPM = 40,   Reload = 1.68, Mag = 5,   Range = 1200, WalkSpeed = 14 },
	["SR-25"]             = { Slot = 1, Mode = "Semi",   RPM = 320,  Reload = 1.80, Mag = 20,  Range = 1000, WalkSpeed = 14.5 },
	["M14 EBR"]           = { Slot = 1, Mode = "Semi",   RPM = 300,  Reload = 1.86, Mag = 20,  Range = 1000, WalkSpeed = 14.5 },
	["L96 SD"]            = { Slot = 1, Mode = "Bolt",   RPM = 46,   Reload = 1.74, Mag = 10,  Range = 1200, WalkSpeed = 14 },
	["M82A1"]             = { Slot = 1, Mode = "Semi",   RPM = 110,  Reload = 2.28, Mag = 10,  Range = 1200, WalkSpeed = 13.5 },
	["M200 INTERVENTION"] = { Slot = 1, Mode = "Bolt",   RPM = 46,   Reload = 1.74, Mag = 7,   Range = 1200, WalkSpeed = 14 },
	["DOMINION"]          = { Slot = 1, Mode = "Semi",   RPM = 300,  Reload = 1.86, Mag = 15,  Range = 1000, WalkSpeed = 14.5 },
	["CRYOSPINE"]         = { Slot = 1, Mode = "Bolt",   RPM = 50,   Reload = 1.74, Mag = 5,   Range = 1200, WalkSpeed = 14 },
	["SUNDERLANCE"]       = { Slot = 1, Mode = "Charge", RPM = 90,   Reload = 1.98, Mag = 6,   Range = 1200, WalkSpeed = 13.5, ChargeTime = 1.0 },
	["CHRONOS"]           = { Slot = 1, Mode = "Bolt",   RPM = 50,   Reload = 1.74, Mag = 10,  Range = 1200, WalkSpeed = 14 },
	-- LMGs (Slot 1)
	["RPK"]               = { Slot = 1, Mode = "Auto",   RPM = 470,  Reload = 2.40, Mag = 75,  Range = 750,  WalkSpeed = 14 },
	["NEGEV"]             = { Slot = 1, Mode = "Auto",   RPM = 570,  Reload = 2.88, Mag = 150, Range = 700,  WalkSpeed = 13.5 },
	["M60"]               = { Slot = 1, Mode = "Auto",   RPM = 550,  Reload = 3.12, Mag = 100, Range = 800,  WalkSpeed = 13 },
	["M249"]              = { Slot = 1, Mode = "Auto",   RPM = 570,  Reload = 2.88, Mag = 100, Range = 700,  WalkSpeed = 13.5 },
	["PKM"]               = { Slot = 1, Mode = "Auto",   RPM = 500,  Reload = 3.12, Mag = 100, Range = 800,  WalkSpeed = 13 },
	["MG3"]               = { Slot = 1, Mode = "Auto",   RPM = 750,  Reload = 3.12, Mag = 100, Range = 800,  WalkSpeed = 13 },
	["PYREMAW"]           = { Slot = 1, Mode = "Auto",   RPM = 640,  Reload = 3.12, Mag = 120, Range = 700,  WalkSpeed = 13.5 },
	["GRINDER"]           = { Slot = 1, Mode = "Auto",   RPM = 640,  Reload = 3.12, Mag = 100, Range = 700,  WalkSpeed = 13.5 },
	["OVERHEART"]         = { Slot = 1, Mode = "Auto",   RPM = 1100, Reload = 0.96, Mag = 100, Range = 600,  WalkSpeed = 13,   IsHeat = true },
	["STARFALL"]          = { Slot = 1, Mode = "Auto",   RPM = 600,  Reload = 3.12, Mag = 120, Range = 700,  WalkSpeed = 13.5, IsStarfall = true },
	-- Pistols (Slot 2)
	["HI-POWER"]          = { Slot = 2, Mode = "Semi",   RPM = 450,  Reload = 1.14, Mag = 13,  Range = 450,  WalkSpeed = 16 },
	["DESERT EAGLE"]      = { Slot = 2, Mode = "Semi",   RPM = 210,  Reload = 1.35, Mag = 7,   Range = 500,  WalkSpeed = 15.5 },
	["FIVE-SEVEN"]        = { Slot = 2, Mode = "Semi",   RPM = 500,  Reload = 1.17, Mag = 20,  Range = 450,  WalkSpeed = 16 },
	["G18"]               = { Slot = 2, Mode = "Auto",   RPM = 640,  Reload = 1.17, Mag = 33,  Range = 380,  WalkSpeed = 16 },
	["MODEL 29"]          = { Slot = 2, Mode = "Semi",   RPM = 150,  Reload = 1.56, Mag = 6,   Range = 500,  WalkSpeed = 15.5 },
	["AKIMBO M1911"]      = { Slot = 2, Mode = "Semi",   RPM = 520,  Reload = 1.32, Mag = 30,  Range = 420,  WalkSpeed = 16 },
	["MATEBA 6"]          = { Slot = 2, Mode = "Semi",   RPM = 160,  Reload = 1.56, Mag = 6,   Range = 500,  WalkSpeed = 15.5 },
	["LEECH"]             = { Slot = 2, Mode = "Semi",   RPM = 230,  Reload = 1.56, Mag = 6,   Range = 500,  WalkSpeed = 15.5 },
	["PATIENT ZERO"]      = { Slot = 2, Mode = "Semi",   RPM = 170,  Reload = 1.56, Mag = 6,   Range = 500,  WalkSpeed = 15.5 },
	["SOLSTICE"]          = { Slot = 2, Mode = "Auto",   RPM = 900,  Reload = 1.38, Mag = 60,  Range = 420,  WalkSpeed = 16 },
	["RED GIANT"]         = { Slot = 2, Mode = "Semi",   RPM = 200,  Reload = 1.32, Mag = 9,   Range = 500,  WalkSpeed = 15.5 },
}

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
--// EXTRA MODULES & PERFORMANCE CACHE CONTAINER (1 TABEL TUNGGAL)
--// =========================================================================
local EXTRA = {
	Lighting = safeGetService("Lighting"),
	CoreGui = safeGetService("CoreGui"),
	FastForwardRemote = nil,
	ClientFastForward = nil,
	Gadget = { Name = nil, Charges = 0, Ready = false, Tag = "G:-" },
	FireWatch = { activeSince = 0, lastMag = nil, lastMagChange = 0, lastPulse = 0, repulseUntil = 0 },
	OrigMinZoom = (typeof(LocalPlayer.CameraMinZoomDistance) == "number" and LocalPlayer.CameraMinZoomDistance <= 10) and LocalPlayer.CameraMinZoomDistance or 0.5,
	OrigCamMode = LocalPlayer.CameraMode,
	ZoomInitDone = false,
	ZoomNudging = false,
	PinchLastScale = 1,
	LastGadget = 0,
	LastMelee = 0,
	LastLoot = 0,
	LastFastForward = 0,
	LastEsp = 0,
	LastRevive = 0,
	LastZoomCheck = 0,
	LastMuzzleScan = 0,
	LastFullScan = 0,
	LastInfoText = "",
	LastLockText = "",
	CachedHp = 0,
	CachedDist = 0,
	CachedMinAnyDist = math.huge,
	CachedNearCount = 0,
	-- Performance Caches (Weak-Key -> 0 Memory Leak!)
	HbCache = setmetatable({}, { __mode = "k" }),
	BodyCache = setmetatable({}, { __mode = "k" }),
	BossCache = setmetatable({}, { __mode = "k" }),
	BossFlagCache = setmetatable({}, { __mode = "k" }),
	ObsFilter = { lastT = 0, char = nil, cam = nil, zFolder = nil, dummyCnt = -1 },
	OrigBlurs = setmetatable({}, { __mode = "k" }),
	EspMap = {},
	EspFolder = nil,
	EspInWorkspace = false,
	AffixBarColor = Color3.fromRGB(70, 232, 210),
	Specials = {
		Brute = true, Ravager = true, Juggernaut = true, Spitter = true,
		Stormcaller = true, Bloater = true, Howler = true, Bombardier = true,
		Lancer = true, Avalanche = true, Charger = true,
	},
	TiltExempt = {
		Crawler = true, Leaper = true, Charger = true,
	},
	BossTokens = {
		"goliath", "dreadnought", "dunemaw", "hivemind", "hive mind",
		"kahuna", "progenitor", "mutantpod", "mutant pod",
	},
	SkipPartNames = {
		glaze = true, glint1 = true, glint2 = true, glob = true,
	},
	EspColors = {
		Downed = Color3.fromRGB(255, 70, 200),
		Boss = Color3.fromRGB(255, 45, 55),
		Apex = Color3.fromRGB(255, 210, 60),
		Elite = Color3.fromRGB(255, 150, 40),
		Special = Color3.fromRGB(200, 95, 255),
		Supply = Color3.fromRGB(70, 230, 255),
		Loot = Color3.fromRGB(90, 255, 130),
	},
	Vignette = nil,
	Glow = nil,
}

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
EXTRA.FastForwardRemote = getRemote("FastForward")

local ClientHud = nil
local ClientGym = nil
local ClientModalModules = {}

pcall(function()
	local ps = LocalPlayer:FindFirstChildOfClass("PlayerScripts")
	local clientFolder = ps and ps:FindFirstChild("Client")
	if not clientFolder then return end

	ClientHud = safeRequire(clientFolder:FindFirstChild("Hud"))
	ClientGym = safeRequire(clientFolder:FindFirstChild("Gym"))
	EXTRA.ClientFastForward = safeRequire(clientFolder:FindFirstChild("FastForward"))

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
		WalkSpeed = fb.WalkSpeed or 15,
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
				WalkSpeed = tbl.WalkSpeed or 15,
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
			if t.Boss or t.Fixed or t.Rooted then
				BOSS_NAMES[name] = true
			end
		end
	end
end

--// =========================================================================
--// SHARED STATE & SAFE HOOK (FIX KARAKTER JALAN SENDIRI: EXCLUDE NON-COMBAT)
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
				if desc:IsA("LuaSourceContainer") then
					ignoredScripts[desc] = true
				end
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
			if desc:IsA("LuaSourceContainer") then
				ignoredScripts[desc] = true
			end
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
								local ok, res = pcall(oldNamecall, self, origin, (headPos - origin).Unit * dist, params)
								inHook = false
								if ok then
									return res
								end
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
							local ok, r1, r2, r3, r4 = pcall(oldNamecall, self, Ray.new(origin, (headPos - origin).Unit * dist), a2, a3, a4)
							inHook = false
							if ok then
								return r1, r2, r3, r4
							end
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
local syncWeaponConfigPatches

do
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
		local ok = pcall(function()
			tbl[field] = val
		end)
		if frozen and typeof(setreadonly) == "function" then
			pcall(setreadonly, tbl, true)
		end
		return ok
	end

	local function setFieldWithBackup(tbl, field, shouldZero)
		if typeof(tbl) ~= "table" then return false end
		if not origFieldBackups[tbl] then
			origFieldBackups[tbl] = {}
		end

		if origFieldBackups[tbl][field] == nil then
			if typeof(tbl[field]) ~= "number" then return false end
			origFieldBackups[tbl][field] = tbl[field]
		end

		local targetVal = shouldZero and 0 or origFieldBackups[tbl][field]
		return safeWriteField(tbl, field, targetVal)
	end

	syncWeaponConfigPatches = function(forceRestoreAll)
		if not WeaponsConfig then return end

		local nr = (not forceRestoreAll) and CONFIG.NoRecoil
		local na = (not forceRestoreAll) and CONFIG.NoAnim
		local count = 0

		for _, cfg in pairs(WeaponsConfig) do
			if typeof(cfg) == "table" and cfg.Model then
				local touched = false

				if typeof(cfg.Recoil) == "table" then
					for _, f in ipairs(RECOIL_ONLY_FIELDS) do
						if setFieldWithBackup(cfg.Recoil, f, nr) and nr then
							touched = true
						end
					end
					local zeroKick = nr or na
					for _, f in ipairs(KICK_ANIM_FIELDS) do
						if setFieldWithBackup(cfg.Recoil, f, zeroKick) and zeroKick then
							touched = true
						end
					end
				end

				if typeof(cfg.Spread) == "table" then
					for _, f in ipairs(SPREAD_ZERO_FIELDS) do
						if setFieldWithBackup(cfg.Spread, f, nr) and nr then
							touched = true
						end
					end
				end
				if typeof(cfg.PelletSpread) == "number" or (origFieldBackups[cfg] and origFieldBackups[cfg].PelletSpread ~= nil) then
					if setFieldWithBackup(cfg, "PelletSpread", nr) and nr then
						touched = true
					end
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

				if touched then
					count = count + 1
				end
			end
		end

		patchedWeaponCount = nr and count or 0
	end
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
	WalkSpeed = 15,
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

local HUD = {
	NameLabel = nil,
	AmmoLabel = nil,
	AmmoFrame = nil,
	StarFrames = {},
	DownedPanel = nil,
}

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
local activeClickX = 0
local activeClickY = 0

local UI = {
	ScreenGui = nil,
	Main = nil,
	InfoBar = nil,
	FovCircle = nil,
	FovStroke = nil,
	Crosshair = nil,
	CrossRingStroke = nil,
	LockTag = nil,
	Buttons = {
		AutoShoot = nil,
		AutoHeadshot = nil,
		AutoReload = nil,
		NoRecoil = nil,
		AutoUlti = nil,
		AutoSkillQ = nil,
		AutoGadget = nil,
		AutoMelee = nil,
		AutoRevive = nil,
		AutoSwap = nil,
		BgReload = nil,
		InstantPrompt = nil,
		NoAnim = nil,
		AntiSlowBlind = nil,
		AutoLoot = nil,
		AutoFastForward = nil,
		ESP = nil,
		MouseFOV = nil,
		Zoom = nil,
	},
}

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
			pcall(function()
				prompt.HoldDuration = 0
			end)
		end
	else
		local orig = origPromptDurations[prompt]
		if orig ~= nil then
			pcall(function()
				prompt.HoldDuration = orig
			end)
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
		if i % 400 == 0 then
			waitFn()
		end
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
local scrubAnimatorTracks
local hookAnimator
local hookCharacterAnimators

do
	local BLOCK_ANIM_TOKENS = {
		"fire", "shoot", "shot", "recoil", "kick", "reload", "mag", "shell",
		"bolt", "pump", "slide", "charge", "chamber", "rack", "cock", "cycle", "eject",
	}

	local KEEP_ANIM_TOKENS = {
		"walk", "run", "sprint", "idle", "jump", "fall", "climb", "swim",
		"crouch", "sit", "down", "revive", "curl", "dance", "equip", "draw", "holster",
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
			if now >= swapLockUntil and (STATE.Firing or isReloading or (now - lastTargetSeen) <= 0.25 or (now - lastReloadTime) <= 0.6) then
				return true
			end
		end

		return false
	end

	scrubAnimatorTracks = function(animator)
		if not CONFIG.NoAnim or not animator then return end
		local ok, tracks = pcall(animator.GetPlayingAnimationTracks, animator)
		if not ok or typeof(tracks) ~= "table" then return end
		for i = 1, #tracks do
			local tr = tracks[i]
			if isFireOrReloadTrack(tr) then
				pcall(function()
					tr:Stop(0)
				end)
			end
		end
	end

	hookAnimator = function(animator)
		if not animator or hookedAnimators[animator] then return end
		hookedAnimators[animator] = true
		table.insert(connections, animator.AnimationPlayed:Connect(function(track)
			if CONFIG.NoAnim and isFireOrReloadTrack(track) then
				pcall(function()
					track:Stop(0)
				end)
			end
		end))
		scrubAnimatorTracks(animator)
	end

	hookCharacterAnimators = function(char)
		if not char then return end
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("Animator") then
				hookAnimator(d)
			end
		end
		table.insert(connections, char.DescendantAdded:Connect(function(d)
			if d:IsA("Animator") then
				hookAnimator(d)
			end
		end))
	end
end

if LocalPlayer.Character then
	pcall(hookCharacterAnimators, LocalPlayer.Character)
end
if Camera then
	for _, d in ipairs(Camera:GetDescendants()) do
		if d:IsA("Animator") then
			pcall(hookAnimator, d)
		end
	end
	table.insert(connections, Camera.DescendantAdded:Connect(function(d)
		if d:IsA("Animator") then
			pcall(hookAnimator, d)
		end
	end))
end

--// =========================================================================
--// FITUR 3: ZOOM (START ZOOM OUT JAUH + BEBAS SCROLL PC & 2 JARI MOBILE)
--// =========================================================================
local ZOOM_BIND_NAME = "ZDayZoomFOVStep"
local origMaxZoomDist = LocalPlayer.CameraMaxZoomDistance
local origCameraFOV = (Camera and Camera.FieldOfView) or 70

function EXTRA.isCursorOverPanel()
	if isDraggingPanel then return true end
	if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then return false end
	if not UI.Main or not UI.Main.Visible then return false end
	local mPos = UserInputService:GetMouseLocation()
	local pos = UI.Main.AbsolutePosition
	local size = UI.Main.AbsoluteSize
	return mPos.X >= pos.X and mPos.X <= (pos.X + size.X)
		and mPos.Y >= pos.Y and mPos.Y <= (pos.Y + size.Y)
end

function EXTRA.ensureFreeZoomBounds(now)
	if not EXTRA.ZoomInitDone or EXTRA.ZoomNudging then return end
	if now and (now - EXTRA.LastZoomCheck) < 0.35 then return end
	EXTRA.LastZoomCheck = now or clockFn()

	local maxZ = math.max(origMaxZoomDist or 16, CONFIG.MaxCameraZoom)
	local minZ = EXTRA.OrigMinZoom or 0.5
	pcall(function()
		if LocalPlayer.CameraMode ~= Enum.CameraMode.Classic then
			LocalPlayer.CameraMode = Enum.CameraMode.Classic
		end
		if LocalPlayer.CameraMaxZoomDistance < maxZ then
			LocalPlayer.CameraMaxZoomDistance = maxZ
		end
		if LocalPlayer.CameraMinZoomDistance > minZ + 0.05 then
			LocalPlayer.CameraMinZoomDistance = minZ
		end
	end)
end

function EXTRA.nudgeZoomTo(targetDist)
	if not running or EXTRA.ZoomNudging then return end
	local maxZ = math.max(origMaxZoomDist or 16, CONFIG.MaxCameraZoom)
	local minZ = EXTRA.OrigMinZoom or 0.5
	local clamped = math.clamp(targetDist, minZ, maxZ)
	EXTRA.ZoomNudging = true
	pcall(function()
		LocalPlayer.CameraMode = Enum.CameraMode.Classic
		LocalPlayer.CameraMaxZoomDistance = clamped
		LocalPlayer.CameraMinZoomDistance = clamped
	end)
	deferFn(function()
		RunService.RenderStepped:Wait()
		if running then
			pcall(function()
				LocalPlayer.CameraMaxZoomDistance = maxZ
				LocalPlayer.CameraMinZoomDistance = minZ
			end)
		end
		EXTRA.ZoomNudging = false
	end)
end

function EXTRA.applyMaxZoomOut()
	local targetDist = math.max(origMaxZoomDist or 16, CONFIG.MaxCameraZoom)
	EXTRA.ZoomInitDone = false
	pcall(function()
		LocalPlayer.CameraMode = Enum.CameraMode.Classic
		LocalPlayer.CameraMaxZoomDistance = targetDist
	end)
	spawnFn(function()
		local waitStart = clockFn()
		while running and not LocalPlayer.Character and (clockFn() - waitStart) < 5 do
			waitFn(0.1)
		end
		if not running then return end
		pcall(function()
			LocalPlayer.CameraMode = Enum.CameraMode.Classic
			LocalPlayer.CameraMaxZoomDistance = targetDist
			LocalPlayer.CameraMinZoomDistance = targetDist
		end)
		waitFn(0.12)
		if running then
			pcall(function()
				LocalPlayer.CameraMinZoomDistance = EXTRA.OrigMinZoom or 0.5
				LocalPlayer.CameraMaxZoomDistance = targetDist
			end)
			EXTRA.ZoomInitDone = true
		end
	end)
end

--// PC MouseWheel fallback (jika game menahan scroll bawaan, tetap zoom mulus)
table.insert(connections, UserInputService.InputChanged:Connect(function(input, gp)
	if not running or gp or not EXTRA.ZoomInitDone or EXTRA.ZoomNudging then return end
	if input.UserInputType ~= Enum.UserInputType.MouseWheel then return end
	if EXTRA.isCursorOverPanel() then return end
	local cam = workspace.CurrentCamera
	if not cam then return end
	local wheelZ = input.Position.Z
	if wheelZ == 0 then return end

	local d0 = (cam.CFrame.Position - cam.Focus.Position).Magnitude
	spawnFn(function()
		waitFn(0.03)
		if not running or EXTRA.ZoomNudging then return end
		local camNow = workspace.CurrentCamera
		if not camNow then return end
		local d1 = (camNow.CFrame.Position - camNow.Focus.Position).Magnitude
		if math.abs(d1 - d0) < 0.08 then
			local step = math.max(3.5, d0 * 0.16)
			EXTRA.nudgeZoomTo(d0 - (wheelZ * step))
		end
	end)
end))

--// Mobile 2-Finger TouchPinch fallback (tetap mulus di Android/iOS)
pcall(function()
	table.insert(connections, UserInputService.TouchPinch:Connect(function(_, scale, _, state, gp)
		if not running or gp or isDraggingPanel or not EXTRA.ZoomInitDone then return end
		local cam = workspace.CurrentCamera
		if not cam then return end
		if state == Enum.UserInputState.Begin then
			EXTRA.PinchLastScale = (typeof(scale) == "number" and scale > 0) and scale or 1
			return
		end
		if state == Enum.UserInputState.Change and typeof(scale) == "number" and scale > 0 then
			local prev = (EXTRA.PinchLastScale and EXTRA.PinchLastScale > 0) and EXTRA.PinchLastScale or 1
			local ratio = scale / prev
			EXTRA.PinchLastScale = scale
			if math.abs(ratio - 1) < 0.015 then return end

			local d0 = (cam.CFrame.Position - cam.Focus.Position).Magnitude
			spawnFn(function()
				waitFn(0.03)
				if not running or EXTRA.ZoomNudging then return end
				local camNow = workspace.CurrentCamera
				if not camNow then return end
				local d1 = (camNow.CFrame.Position - camNow.Focus.Position).Magnitude
				if math.abs(d1 - d0) < 0.08 then
					EXTRA.nudgeZoomTo(d0 / ratio)
				end
			end)
		end
	end))
end)

EXTRA.applyMaxZoomOut()

pcall(function()
	RunService:UnbindFromRenderStep(ZOOM_BIND_NAME)
end)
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
		if cam then
			origCameraFOV = cam.FieldOfView
		end
	end
	CONFIG.Zoom = state
	if not state then
		local cam = workspace.CurrentCamera
		if cam then
			pcall(function()
				cam.FieldOfView = origCameraFOV or 70
			end)
		end
	end
end

--// =========================================================================
--// FITUR EXTRA: ANTI-SLOW/BLIND, AUTO LOOT, AUTO REVIVE, FAST-FORWARD, ESP
--// =========================================================================
function EXTRA.restoreBlind()
	if EXTRA.Vignette and EXTRA.Vignette.Parent then
		pcall(function()
			EXTRA.Vignette.Visible = true
		end)
	end
	if EXTRA.Glow and EXTRA.Glow.Parent then
		pcall(function()
			EXTRA.Glow.Visible = true
		end)
	end
	for blur, sz in pairs(EXTRA.OrigBlurs) do
		if blur and blur.Parent then
			pcall(function()
				blur.Size = sz
			end)
		end
	end
	local cam = workspace.CurrentCamera
	if cam then
		for _, ccName in ipairs({ "ZY_Downed", "ZY_Lightning", "ZY_Frost" }) do
			local cc = cam:FindFirstChild(ccName)
			if cc and cc:IsA("ColorCorrectionEffect") then
				pcall(function()
					cc.Enabled = true
				end)
			end
		end
	end
end

function EXTRA.stepAntiSlowBlind(char)
	if not CONFIG.AntiSlowBlind then return end
	if EXTRA.Vignette and EXTRA.Vignette.Parent and EXTRA.Vignette.Visible then
		pcall(function()
			EXTRA.Vignette.Visible = false
		end)
	end
	if EXTRA.Glow and EXTRA.Glow.Parent and EXTRA.Glow.Visible then
		pcall(function()
			EXTRA.Glow.Visible = false
		end)
	end
	local cam = workspace.CurrentCamera
	if cam then
		for _, ccName in ipairs({ "ZY_Downed", "ZY_Lightning", "ZY_Frost" }) do
			local cc = cam:FindFirstChild(ccName)
			if cc and cc:IsA("ColorCorrectionEffect") and cc.Enabled then
				pcall(function()
					cc.Enabled = false
				end)
			end
		end
	end
	if EXTRA.Lighting then
		for _, fx in ipairs(EXTRA.Lighting:GetChildren()) do
			if fx:IsA("BlurEffect") and fx.Enabled and fx.Size > 0 then
				if EXTRA.OrigBlurs[fx] == nil then
					EXTRA.OrigBlurs[fx] = fx.Size
				end
				pcall(function()
					fx.Size = 0
				end)
			end
		end
	end

	if not char or char:GetAttribute("Curling") == true or char:GetAttribute("Downed") == true then return end
	if UserInputService:IsKeyDown(Enum.KeyCode.C) or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health > 0 then
		local minSpd = (currentWeapon.WalkSpeed or 15) * 0.92
		if hum.WalkSpeed > 0.1 and hum.WalkSpeed < minSpd then
			pcall(function()
				hum.WalkSpeed = currentWeapon.WalkSpeed or 15
			end)
		end
	end
end

function EXTRA.findRevivePrompt(targetChar)
	if not targetChar then return nil end
	for _, d in ipairs(targetChar:GetDescendants()) do
		if d:IsA("ProximityPrompt") then
			local txt = (tostring(d.ActionText or "") .. " " .. tostring(d.ObjectText or "") .. " " .. tostring(d.Name or "")):lower()
			if txt:find("revive", 1, true) or txt:find("help", 1, true) or txt:find("heal", 1, true) or txt:find("up", 1, true) or txt == "  proximityprompt" then
				return d
			end
		end
	end
	return targetChar:FindFirstChildWhichIsA("ProximityPrompt", true)
end

function EXTRA.isTeammateDowned(plr, tChar)
	if not plr or plr == LocalPlayer or not tChar or not tChar.Parent then return false end
	if plr:GetAttribute("Downed") == true or tChar:GetAttribute("Downed") == true or tChar:GetAttribute("IsDowned") == true then
		return true
	end
	local hum = tChar:FindFirstChildOfClass("Humanoid")
	if hum and hum:GetAttribute("Downed") == true then
		return true
	end
	local pr = tChar:FindFirstChildWhichIsA("ProximityPrompt", true)
	if pr and pr.Enabled then
		local txt = (tostring(pr.ActionText or "") .. " " .. tostring(pr.ObjectText or "") .. " " .. tostring(pr.Name or "")):lower()
		if txt:find("revive", 1, true) or txt:find("help", 1, true) then
			return true
		end
	end
	return false
end

function EXTRA.stepAutoRevive(char, now)
	if not CONFIG.AutoRevive or (now - EXTRA.LastRevive) < 0.20 then return end
	EXTRA.LastRevive = now
	if not char or char:GetAttribute("Downed") == true or LocalPlayer:GetAttribute("Downed") == true then return end
	local myRoot = char:FindFirstChild("HumanoidRootPart")
	local myHum = char:FindFirstChildOfClass("Humanoid")
	if not myRoot or not myHum or myHum.Health <= 0 then return end

	local myPos = myRoot.Position
	local hasFirePrompt = (typeof(fireproximityprompt) == "function")

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local tChar = plr.Character
			if EXTRA.isTeammateDowned(plr, tChar) then
				local prompt = EXTRA.findRevivePrompt(tChar)
				if prompt and prompt.Enabled then
					applyInstantToPrompt(prompt, true)
					local anchorPart = tChar:FindFirstChild("HumanoidRootPart")
						or tChar:FindFirstChild("Torso")
						or tChar:FindFirstChild("UpperTorso")
						or (prompt.Parent and prompt.Parent:IsA("BasePart") and prompt.Parent)
						or tChar:FindFirstChildWhichIsA("BasePart", true)
					if anchorPart then
						local dist = (anchorPart.Position - myPos).Magnitude
						local maxDist = math.max(tonumber(prompt.MaxActivationDistance) or 10, 14) + 3
						if dist <= maxDist then
							if hasFirePrompt then
								pcall(fireproximityprompt, prompt)
							else
								pcall(function()
									prompt:InputHoldBegin()
									prompt:InputHoldEnd()
								end)
							end
						end
					end
				end
			end
		end
	end
end

function EXTRA.stepAutoLoot(char, now)
	if not CONFIG.AutoLoot or (now - EXTRA.LastLoot) < 0.22 then return end
	EXTRA.LastLoot = now
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum or hum.Health <= 0 then return end
	local lf = workspace:FindFirstChild("ZY_Loot")
	if not lf then return end

	local hasTouch = (typeof(firetouchinterest) == "function")
	local hasPrompt = (typeof(fireproximityprompt) == "function")
	local rPos = root.Position

	for _, item in ipairs(lf:GetChildren()) do
		local part = nil
		if item:IsA("BasePart") then
			part = item
		elseif item:IsA("Model") then
			part = item:FindFirstChild("Root") or item.PrimaryPart or item:FindFirstChildWhichIsA("BasePart", true)
		end
		if part and part:IsA("BasePart") and part.Parent then
			local dist = (part.Position - rPos).Magnitude
			if dist <= CONFIG.LootRange then
				local pr = item:FindFirstChildWhichIsA("ProximityPrompt", true)
				if pr and pr.Enabled and hasPrompt and dist <= 28 then
					pcall(fireproximityprompt, pr)
				end
				local ti = item:FindFirstChildWhichIsA("TouchTransmitter", true)
				if ti and ti.Parent and ti.Parent:IsA("BasePart") and hasTouch then
					local tp = ti.Parent
					pcall(function()
						firetouchinterest(root, tp, 0)
						firetouchinterest(root, tp, 1)
					end)
				elseif not part.Anchored and dist <= 36 then
					pcall(function()
						part.CFrame = root.CFrame
					end)
				end
			end
		end
	end
end

function EXTRA.stepFastForward(now)
	if not CONFIG.AutoFastForward or (now - EXTRA.LastFastForward) < 2.0 then return end
	if workspace:GetAttribute("ZY_Phase") == "Lobby" then return end
	local left = workspace:GetAttribute("ZY_Left")
	local isBetweenWaves = (typeof(left) == "number" and left <= 0)

	if isBetweenWaves and EXTRA.ClientFastForward then
		for _, fnName in ipairs({ "trigger", "vote", "skip", "request", "activate", "press" }) do
			if typeof(EXTRA.ClientFastForward[fnName]) == "function" then
				EXTRA.LastFastForward = now
				pcall(EXTRA.ClientFastForward[fnName])
				return
			end
		end
	end

	local pgui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if pgui then
		for _, g in ipairs(pgui:GetChildren()) do
			if g:IsA("ScreenGui") and g.Enabled and g ~= UI.ScreenGui then
				local gl = g.Name:lower()
				if gl:find("fast", 1, true) or gl:find("skip", 1, true) or gl:find("wave", 1, true) or gl == "zy_hud" then
					for _, d in ipairs(g:GetDescendants()) do
						if d:IsA("TextButton") and d.Visible then
							local t = tostring(d.Text or ""):upper()
							if t:find("FAST FORWARD", 1, true) or t:find("SKIP WAVE", 1, true) or t:find("READY NEXT", 1, true) then
								EXTRA.LastFastForward = now
								if typeof(firesignal) == "function" then
									pcall(firesignal, d.MouseButton1Click)
									pcall(firesignal, d.Activated)
								elseif typeof(getconnections) == "function" then
									for _, sig in ipairs({ d.MouseButton1Click, d.Activated }) do
										local okC, cs = pcall(getconnections, sig)
										if okC and typeof(cs) == "table" then
											for _, c in ipairs(cs) do
												pcall(function()
													c:Fire()
												end)
											end
										end
									end
								end
								return
							end
						end
					end
				end
			end
		end
	end

	local ffRem = EXTRA.FastForwardRemote
	if isBetweenWaves and typeof(ffRem) == "Instance" and ffRem:IsA("RemoteEvent") then
		EXTRA.LastFastForward = now
		pcall(function()
			ffRem:FireServer()
		end)
	end
end

function EXTRA.clearEsp()
	for obj, hl in pairs(EXTRA.EspMap) do
		pcall(function()
			hl:Destroy()
		end)
		EXTRA.EspMap[obj] = nil
	end
end

--// =========================================================================
--// ANTI-DRIFT GUARD (PASTIKAN KARAKTER TIDAK JALAN SENDIRI SAAT NEMBAK)
--// =========================================================================
local function applyAntiDriftIfIdle(char, now)
	if not char then return end
	if not (STATE.Firing or (now - lastTargetSeen) <= 0.25) then return end
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then return end
	if UserInputService:IsKeyDown(Enum.KeyCode.W)
		or UserInputService:IsKeyDown(Enum.KeyCode.A)
		or UserInputService:IsKeyDown(Enum.KeyCode.S)
		or UserInputService:IsKeyDown(Enum.KeyCode.D)
		or UserInputService:IsKeyDown(Enum.KeyCode.Up)
		or UserInputService:IsKeyDown(Enum.KeyCode.Down)
		or UserInputService:IsKeyDown(Enum.KeyCode.Left)
		or UserInputService:IsKeyDown(Enum.KeyCode.Right) then
		return
	end
	if UserInputService.GamepadEnabled then
		local ok, states = pcall(UserInputService.GetGamepadState, UserInputService, Enum.UserInputType.Gamepad1)
		if ok and typeof(states) == "table" then
			for _, inp in ipairs(states) do
				if inp.KeyCode == Enum.KeyCode.Thumbstick1 and inp.Position.Magnitude > 0.15 then
					return
				end
			end
		end
	end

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
--// PEMBACA NATIVE ZY_Hud.Ammo, SKILL [Q], ULTI [E] & GADGET [G]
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

	EXTRA.Vignette = zHud:FindFirstChild("Vignette")
	EXTRA.Glow = zHud:FindFirstChild("Glow")

	local ammoBox = nil
	if ClientHud and typeof(ClientHud.ammoBox) == "function" then
		local ok, box = pcall(ClientHud.ammoBox)
		if ok and typeof(box) == "Instance" then
			ammoBox = box
		end
	end
	ammoBox = ammoBox or zHud:FindFirstChild("Ammo")
	HUD.AmmoFrame = ammoBox

	HUD.StarFrames = {}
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
				table.insert(HUD.StarFrames, ch)
			end
		end
		HUD.NameLabel = foundName
		HUD.AmmoLabel = foundAmmo
	end

	if ClientHud and typeof(ClientHud.downedPanel) == "function" then
		pcall(function()
			HUD.DownedPanel = ClientHud.downedPanel()
		end)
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
	if not HUD.AmmoFrame or not HUD.AmmoFrame:IsDescendantOf(game) then
		bindNativeHudElements()
	end

	liveAmmo.HudVisible = (HUD.AmmoFrame ~= nil and HUD.AmmoFrame.Visible == true)

	local rawName = (HUD.NameLabel and HUD.NameLabel:IsDescendantOf(game)) and tostring(HUD.NameLabel.Text or "") or ""
	local upperName = string.upper((rawName:gsub("^%s+", ""):gsub("%s+$", "")))
	local entry = DISPLAY_TO_WEAPON[upperName]
	local weaponChanged = false

	if entry then
		local reloadMul = tonumber(LocalPlayer:GetAttribute("ReloadMul")) or 1
		if currentWeapon.Key ~= entry.Key then
			weaponChanged = true
			tapState.active = false
			isReloading = false
			starfallReleaseUntil = 0
			EXTRA.FireWatch.activeSince = 0
			EXTRA.FireWatch.lastMag = nil
			EXTRA.FireWatch.repulseUntil = 0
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
		currentWeapon.WalkSpeed = entry.WalkSpeed or 15
		currentWeapon.IsHeat = entry.IsHeat == true
		currentWeapon.IsStarfall = entry.IsStarfall == true
		currentWeapon.IsFirearm = liveAmmo.HudVisible
	else
		local newKey = upperName ~= "" and upperName or "NONE"
		if currentWeapon.Key ~= newKey then
			weaponChanged = true
		end
		currentWeapon.Key = newKey
		currentWeapon.Name = newKey
		currentWeapon.Slot = 1
		currentWeapon.Mode = liveAmmo.HudVisible and "Auto" or "None"
		currentWeapon.RPM = 600
		currentWeapon.ReloadTime = 1.6
		currentWeapon.ShellTime = nil
		currentWeapon.BaseMagSize = 30
		currentWeapon.EffectiveMag = 30
		currentWeapon.Range = CONFIG.MaxDistance
		currentWeapon.WalkSpeed = 15
		currentWeapon.IsHeat = false
		currentWeapon.IsStarfall = false
		currentWeapon.IsFirearm = liveAmmo.HudVisible
	end

	local char = LocalPlayer.Character
	if char and (char:GetAttribute("Curling") == true or char:GetAttribute("Blade") == true or LocalPlayer:GetAttribute("Blade") == true) then
		currentWeapon.IsFirearm = false
	end

	-- Optimasi: hanya scan Muzzle saat senjata berganti atau Muzzle terlepas (bukan tiap 0.1s!)
	local now = clockFn()
	if weaponChanged
		or not currentWeapon.Muzzle
		or not currentWeapon.Muzzle.Parent
		or not currentWeapon.Muzzle:IsDescendantOf(game) then
		if weaponChanged or (now - EXTRA.LastMuzzleScan) >= 0.75 then
			EXTRA.LastMuzzleScan = now
			currentWeapon.Muzzle = findWeaponMuzzleInWorld()
		end
	end

	local litStars = 0
	for i = 1, #HUD.StarFrames do
		local st = HUD.StarFrames[i]
		if st and st.Visible and st.BackgroundTransparency < 0.2 then
			litStars = litStars + 1
		end
	end
	liveAmmo.LitStars = litStars

	if HUD.AmmoLabel and HUD.AmmoLabel:IsDescendantOf(game) and liveAmmo.HudVisible then
		local stripped = tostring(HUD.AmmoLabel.Text or ""):gsub("<[^>]+>", "")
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

				if mem.bgPendingCheck and now >= mem.bgReadyAt then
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

local function syncSkillQState()
	local qName = LocalPlayer:GetAttribute("AbilityQ")
	if typeof(qName) ~= "string" or qName == "" then
		liveSkillQ.Name = nil
		liveSkillQ.Ready = false
		liveSkillQ.Tag = "Q:-"
		return
	end

	local fb = FALLBACK_ABILITIES_Q[qName]
	local cfg = (AbilitiesConfig and AbilitiesConfig[qName]) or nil
	local kind = (cfg and cfg.Kind) or (fb and fb.Kind) or "Buff"
	local qAimed = (fb and fb.Aimed == true) or (cfg and cfg.Aimed == true)
		or (kind == "Cone" and (not cfg or cfg.Cone == nil or cfg.Cone >= 0))
		or kind == "Wave" or kind == "Lift" or kind == "Prey" or kind == "Bash"
		or kind == "Barrage" or kind == "Cloud" or kind == "FuseLine" or kind == "Dominate"

	local qRange = (fb and fb.Range) or 180
	if cfg then
		if kind == "Buff" or kind == "Valor" or kind == "Surge" then
			if typeof(cfg.Burst) == "table" and tonumber(cfg.Burst.Range) then
				qRange = tonumber(cfg.Burst.Range)
			elseif qName == "Salvage" and tonumber(cfg.Radius) then
				qRange = tonumber(cfg.Radius)
			elseif qName == "Vanish" then
				qRange = 55
			end
		elseif kind == "Spellshot" then
			qRange = math.min(currentWeapon.Range or 260, 260)
		elseif kind == "FuseLine" then
			qRange = (tonumber(cfg.Start) or 5) + ((tonumber(cfg.Count) or 5) * (tonumber(cfg.Spacing) or 6))
		else
			qRange = tonumber(cfg.Range) or tonumber(cfg.Distance) or tonumber(cfg.Radius) or qRange
		end
	end
	local qHealTrigger = (fb and fb.HealTrigger) or (kind == "Dart" and 0.8 or nil)

	local ready = true
	local remSec = 0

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

	if ClientHud and typeof(ClientHud.slotState) == "function" then
		local ok, s, r = pcall(ClientHud.slotState, "Q")
		if ok and typeof(s) == "number" then
			if s < 0.999 or r == false then
				ready = false
			end
		end
	end

	local pgui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local zHud = pgui and pgui:FindFirstChild("ZY_Hud")
	local abilitiesFrame = zHud and zHud:FindFirstChild("Abilities")
	local slotQ = (abilitiesFrame and abilitiesFrame:FindFirstChild("SlotQ")) or (HUD.AmmoFrame and HUD.AmmoFrame:FindFirstChild("SlotQ"))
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
	local slotE = (abilitiesFrame and abilitiesFrame:FindFirstChild("SlotE")) or (HUD.AmmoFrame and HUD.AmmoFrame:FindFirstChild("SlotE"))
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

	-- Sync Gadget G sekalian
	local gName = LocalPlayer:GetAttribute("Gadget")
	local gChg = tonumber(LocalPlayer:GetAttribute("GadgetCharges")) or 0
	local gArmed = (LocalPlayer:GetAttribute("GadgetArmed") == true)
	local gRdy = (typeof(gName) == "string" and gName ~= "" and gChg > 0 and not gArmed)
	if gRdy and ClientHud and typeof(ClientHud.slotState) == "function" then
		local ok, _, rd = pcall(ClientHud.slotState, "G")
		if ok and rd == false then
			gRdy = false
		end
	end
	EXTRA.Gadget.Name = gName
	EXTRA.Gadget.Charges = gChg
	EXTRA.Gadget.Ready = gRdy
	EXTRA.Gadget.Tag = (typeof(gName) == "string" and gName ~= "") and ("G:" .. tostring(gChg)) or "G:-"
end

--// =========================================================================
--// ANTI SELF-CLICK GUARD (PANEL HOVER HANYA SAAT MOUSE FREE, NOL FALSE-PAUSE)
--// =========================================================================
local getCombatGuardStatus

do
	local HUD_WHITELIST = {
		"zy_hud", "zy_notices", "zy_bossbar", "zy_minimap", "zy_pings",
		"zy_mission", "zdayautoassistui", "zdaygymautoui", "touchgui", "topbar",
		"freecam", "chat", "bubblechat", "perf",
	}

	local MODAL_GUI_TOKENS = {
		"upgrade", "draft", "store", "shop", "menu", "result", "reward",
		"guild", "party", "class", "select", "setting", "armory", "arsenal",
		"crate", "poll", "welcome", "ops", "loadout", "style", "wrap",
	}

	local lastModalScan = 0
	local cachedModalBlocked = false
	local cachedModalLabel = nil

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

	local function checkModalPopupGuis(now)
		if (now - lastModalScan) < 0.16 then
			return cachedModalBlocked, cachedModalLabel
		end
		lastModalScan = now
		cachedModalBlocked = false
		cachedModalLabel = nil

		local pgui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if not pgui then return false, nil end
		local vp = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)

		for _, gui in ipairs(pgui:GetChildren()) do
			if gui:IsA("ScreenGui") and gui.Enabled and gui ~= UI.ScreenGui and not isWhitelistedGuiName(gui.Name) then
				for _, ch in ipairs(gui:GetChildren()) do
					if ch:IsA("GuiButton") and ch.Visible and ch.Modal then
						cachedModalBlocked = true
						cachedModalLabel = "MODAL (" .. gui.Name .. ")"
						return true, cachedModalLabel
					end
				end

				if isModalGuiName(gui.Name) then
					for _, ch in ipairs(gui:GetChildren()) do
						if ch:IsA("GuiObject") and ch.Visible and ch.BackgroundTransparency < 0.85 then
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

	getCombatGuardStatus = function(now)
		if not isWindowFocused then return false, "ALT-TAB" end
		if GuiService and GuiService.MenuIsOpen then return false, "ESC MENU" end
		if UserInputService:GetFocusedTextBox() ~= nil then return false, "TYPING" end
		if EXTRA.isCursorOverPanel() then return false, "PANEL HOVER" end

		for modName, modTbl in pairs(ClientModalModules) do
			local fn = modTbl.isOpen or modTbl.opened or modTbl.isVisible
			if typeof(fn) == "function" then
				local ok, open = pcall(fn)
				if ok and open and open ~= false then
					return false, modName:upper() .. " OPEN"
				end
			end
		end
		if ClientGym and typeof(ClientGym.opened) == "function" then
			local ok, open = pcall(ClientGym.opened)
			if ok and open ~= nil then return false, "GYM UI" end
		end

		local modalOpen, modalReason = checkModalPopupGuis(now)
		if modalOpen then return false, modalReason end

		if UserInputService.MouseBehavior == Enum.MouseBehavior.Default then
			local pgui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
			if pgui then
				local mPos = UserInputService:GetMouseLocation()
				local inset = (GuiService and GuiService:GetGuiInset()) or Vector2.zero
				local ok, objs = pcall(pgui.GetGuiObjectsAtPosition, pgui, mPos.X - inset.X, mPos.Y - inset.Y)
				if ok and typeof(objs) == "table" then
					for _, obj in ipairs(objs) do
						if obj.Visible and (obj:IsA("GuiButton") or obj:IsA("TextBox")) then
							local sgOwner = obj:FindFirstAncestorOfClass("ScreenGui")
							local ownerName = sgOwner and sgOwner.Name:lower() or ""
							if ownerName ~= "zy_hud" and ownerName ~= "touchgui" then
								return false, "UI BUTTON"
							end
						end
					end
				end
			end
		end

		local char = LocalPlayer.Character
		if not char then return false, "NO CHAR" end

		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then return false, "DEAD" end

		if HUD.DownedPanel and HUD.DownedPanel.Visible then return false, "DOWNED" end
		if char:GetAttribute("Curling") == true then return false, "GYM CURLING" end
		if char:GetAttribute("Downed") == true or LocalPlayer:GetAttribute("Downed") == true then return false, "DOWNED" end

		if not liveAmmo.HudVisible then return false, "LOBBY / NO HUD" end
		if not currentWeapon.IsFirearm then return false, "NO GUN (" .. tostring(currentWeapon.Name) .. ")" end

		return true, "READY"
	end
end

--// =========================================================================
--// CACHE TARGET ZOMBIE (HANYA SKIP THRALL/ALLIES/CREW, AFFIX TETAP DITEMBAK!)
--// =========================================================================
local CREW_NPC_NAMES = {
	["DRILL SGT. HAMMER"] = true, ["COACH"] = true, ["GUNSMITH"] = true,
	["QUARTERMASTER"] = true, ["Crew"] = true,
}

local function isFriendlyOrCrewNpc(inst)
	if not inst then return true end
	if inst.Name == "ZY_Thralls" or inst.Name == "ZY_Revealed" or CREW_NPC_NAMES[inst.Name] then return true end
	if inst:FindFirstChild("ThrallOutline") then return true end

	local tTag = inst:FindFirstChild("ThrallTag")
	if tTag then
		local lbl = tTag:FindFirstChildWhichIsA("TextLabel", true)
		if not lbl or tostring(lbl.Text or ""):upper():find("THRALL", 1, true) then
			return true
		end
	end

	local zFolder = workspace:FindFirstChild("ZY_Zombies")
	local thralls = zFolder and zFolder:FindFirstChild("ZY_Thralls")
	if thralls and (inst == thralls or inst:IsDescendantOf(thralls)) then return true end

	local allies = workspace:FindFirstChild("ZY_Allies")
	if allies and (inst == allies or inst:IsDescendantOf(allies)) then return true end

	local lobby = workspace:FindFirstChild("Lobby")
	if lobby and inst:IsDescendantOf(lobby) then
		local crew = lobby:FindFirstChild("CrewSpots")
		if crew and (inst == crew or inst:IsDescendantOf(crew)) then return true end
		if inst:GetAttribute("Mannequin") == true or inst:GetAttribute("Pose") ~= nil or inst:GetAttribute("Tag") ~= nil then
			return true
		end
	end

	return false
end

local function refreshTargetCache()
	local list = {}
	local dummies = {}
	local seen = {}
	local zFolder = workspace:FindFirstChild("ZY_Zombies")
	if zFolder then
		for _, obj in ipairs(zFolder:GetChildren()) do
			if obj:IsA("Model") then
				if obj.Name == "ZY_Revealed" then
					for _, sub in ipairs(obj:GetChildren()) do
						if sub:IsA("Model") and not seen[sub] and not isFriendlyOrCrewNpc(sub) then
							seen[sub] = true
							table.insert(list, sub)
						end
					end
				elseif not seen[obj] and not isFriendlyOrCrewNpc(obj) then
					seen[obj] = true
					table.insert(list, obj)
				end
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
						if desc:IsA("Model") and not seen[desc] and not isFriendlyOrCrewNpc(desc)
							and (desc:FindFirstChildOfClass("Humanoid") or desc:FindFirstChild("Head")) then
							seen[desc] = true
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

local function hookZombieContainer(folder)
	if not folder then return end
	table.insert(connections, folder.ChildAdded:Connect(function(child)
		if child:IsA("Model") then
			if child.Name == "ZY_Revealed" then
				hookZombieContainer(child)
				return
			end
			if not isFriendlyOrCrewNpc(child) then
				if not table.find(activeTargets, child) then
					table.insert(activeTargets, child)
				end
				local zId = child:GetAttribute("Id") or child:GetAttribute("ZombieId") or child:GetAttribute("UID")
				if zId ~= nil then
					deadIdExpiry[zId] = nil
				end
				deadRegistry[child] = nil
				everDamaged[child] = nil
				EXTRA.HbCache[child] = nil
				EXTRA.BodyCache[child] = nil
				EXTRA.BossCache[child] = nil
				EXTRA.BossFlagCache[child] = nil
			end
		end
	end))
	table.insert(connections, folder.ChildRemoved:Connect(function(child)
		local idx = table.find(activeTargets, child)
		if idx then
			table.remove(activeTargets, idx)
		end
		deadRegistry[child] = nil
		everDamaged[child] = nil
		EXTRA.HbCache[child] = nil
		EXTRA.BodyCache[child] = nil
		EXTRA.BossCache[child] = nil
		EXTRA.BossFlagCache[child] = nil
		if STATE.LockedModel == child then
			STATE.LockedModel = nil
			STATE.LockedPos = nil
		end
	end))
	local rev = folder:FindFirstChild("ZY_Revealed")
	if rev and rev:IsA("Model") then
		hookZombieContainer(rev)
	end
end

hookZombieContainer(workspace:FindFirstChild("ZY_Zombies"))
table.insert(connections, workspace.ChildAdded:Connect(function(child)
	if child.Name == "ZY_Zombies" then
		deadIdExpiry = {}
		hookZombieContainer(child)
		refreshTargetCache()
	end
end))
table.insert(connections, LocalPlayer.CharacterAdded:Connect(function(newChar)
	isReloading = false
	starfallReleaseUntil = 0
	EXTRA.FireWatch.activeSince = 0
	EXTRA.FireWatch.lastMag = nil
	EXTRA.FireWatch.repulseUntil = 0
	EXTRA.ObsFilter.lastT = 0
	slotMemory[1] = { mag = nil, reserve = nil, endless = false, bgReadyAt = 0, bgPendingCheck = false }
	slotMemory[2] = { mag = nil, reserve = nil, endless = false, bgReadyAt = 0, bgPendingCheck = false }
	deferFn(function()
		pcall(cacheIgnoredScripts)
	end)
	deferFn(function()
		pcall(bindNativeHudElements)
	end)
	deferFn(function()
		pcall(hookCharacterAnimators, newChar)
	end)
	deferFn(function()
		pcall(EXTRA.ensureFreeZoomBounds)
	end)
end))

refreshTargetCache()
spawnFn(function()
	while running do
		waitFn(1.5)
		if running then
			pcall(refreshTargetCache)
		end
	end
end)

--// =========================================================================
--// FILTER PERMANEN (CACHED BOSS/BODY/HEALTHBAR -> ZERO LAG PER FRAME!)
--// =========================================================================
local function isBossModel(model)
	if not model then return false end
	local cached = EXTRA.BossFlagCache[model]
	if cached ~= nil then
		return cached
	end

	local result = false
	if model:GetAttribute("Boss") == true or model:GetAttribute("Fixed") == true or model:GetAttribute("Rooted") == true then
		result = true
	else
		local typeName = model:GetAttribute("Type") or model:GetAttribute("Kind") or model.Name
		if BOSS_NAMES[typeName] == true or BOSS_NAMES[model.Name] == true then
			result = true
		else
			local combined = (tostring(typeName) .. " " .. tostring(model.Name) .. " " .. tostring(model:GetAttribute("Display") or "")):lower()
			for _, tok in ipairs(EXTRA.BossTokens) do
				if combined:find(tok, 1, true) then
					result = true
					break
				end
			end
		end
	end

	EXTRA.BossFlagCache[model] = result
	return result
end

local function colorClose(c1, c2)
	return math.abs(c1.R - c2.R) <= 0.14 and math.abs(c1.G - c2.G) <= 0.14 and math.abs(c1.B - c2.B) <= 0.14
end

--// Optimasi: Jalur cepat R6 (tanpa GetDescendants) + Cache 0.75s untuk Boss/Custom model
function EXTRA.getBodyAndVisibleCheck(model, now)
	local head = model:FindFirstChild("Head")
	local torso = model:FindFirstChild("Torso") or model:FindFirstChild("UpperTorso")
	local body = torso or model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Root") or model.PrimaryPart
	local hasVisiblePart = false

	if head and head:IsA("BasePart") and head.Transparency < 0.85 then
		hasVisiblePart = true
	end
	if torso and torso:IsA("BasePart") and torso.Transparency < 0.85 then
		hasVisiblePart = true
	end

	if body and hasVisiblePart then
		return head, torso, body, true
	end

	local tNow = now or clockFn()
	local cached = EXTRA.BodyCache[model]
	if cached and (tNow - cached.t) < 0.75 then
		local fb = cached.fallback
		if fb and fb.Parent and fb.Transparency < 0.85 then
			return head, torso, body or fb, true
		end
		if cached.hasVis and body and body.Parent then
			return head, torso, body, true
		end
	end

	local bestFallbackPart = nil
	local bestFallbackVol = -1
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and d.Transparency < 0.85 and not EXTRA.SkipPartNames[d.Name:lower()] then
			hasVisiblePart = true
			local vol = d.Size.X * d.Size.Y * d.Size.Z
			if vol > bestFallbackVol then
				bestFallbackVol = vol
				bestFallbackPart = d
			end
		end
	end

	EXTRA.BodyCache[model] = { fallback = bestFallbackPart, hasVis = hasVisiblePart, t = tNow }
	return head, torso, body or bestFallbackPart, hasVisiblePart
end

--// Optimasi: Cache bar Frame di dalam HealthBar selama 1.2 detik (nol GetDescendants per frame!)
local function readHealthBarMetrics(model, now)
	if isBossModel(model) then
		return false, 1.0, 1.0
	end

	local hb = model:FindFirstChild("HealthBar")
	if not hb or not hb:IsA("BillboardGui") then
		return false, 1.0, 1.0
	end

	local tNow = now or clockFn()
	local cache = EXTRA.HbCache[model]
	if not cache or cache.hb ~= hb or (tNow - cache.t) >= 1.2 or (#cache.bars == 0 and hb.Enabled) then
		local bars = {}
		for _, ch in ipairs(hb:GetDescendants()) do
			if ch:IsA("Frame") and ch.Parent ~= hb and ch.Size.X.Offset == 0 and ch.Size.Y.Scale >= 0.5
				and not ch:FindFirstChildWhichIsA("TextLabel") then
				local parentFrame = ch.Parent
				if parentFrame and parentFrame:IsA("Frame") and not parentFrame:FindFirstChildWhichIsA("TextLabel") then
					table.insert(bars, ch)
				end
			end
		end
		cache = { hb = hb, bars = bars, t = tNow }
		EXTRA.HbCache[model] = cache
	end

	local maxColoredScale = nil
	local coloredFrame = nil
	local maxAnyScale = nil
	local anyFrame = nil

	local bars = cache.bars
	for i = 1, #bars do
		local ch = bars[i]
		if ch and ch.Parent and ch.Visible and ch.BackgroundTransparency < 0.9 then
			local sx = ch.Size.X.Scale
			local c = ch.BackgroundColor3
			local maxCh = math.max(c.R, c.G, c.B)
			local minCh = math.min(c.R, c.G, c.B)
			local isColored = (maxCh - minCh) > 0.15 and not colorClose(c, EXTRA.AffixBarColor)

			if isColored then
				if maxColoredScale == nil or sx > maxColoredScale then
					maxColoredScale = sx
					coloredFrame = ch
				end
			end
			if maxAnyScale == nil or sx > maxAnyScale then
				maxAnyScale = sx
				anyFrame = ch
			end
		end
	end

	local chosenScale = (maxColoredScale ~= nil) and maxColoredScale or maxAnyScale
	local chosenFrame = (coloredFrame ~= nil) and coloredFrame or anyFrame

	if chosenScale == nil then
		return false, 1.0, 1.0
	end

	local tierMul = 1.0
	if chosenFrame then
		local col = chosenFrame.BackgroundColor3
		if colorClose(col, APEX_BAR_COLOR) then
			tierMul = 4.0
		elseif colorClose(col, ELITE_BAR_COLOR) then
			tierMul = 2.2
		end
	end

	if hb.Enabled then
		if chosenScale <= 0.005 then
			return true, 0, tierMul
		end
		if chosenScale < 0.99 then
			everDamaged[model] = true
		end
		return false, chosenScale, tierMul
	else
		if everDamaged[model] and chosenScale <= 0.15 then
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
	local baseHp = ZOMBIE_BASE_HEALTH[typeName] or (isBossModel(model) and 9000 or 100)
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
		if lt == "APEX" then
			tierMul = math.max(tierMul, 4.0)
		elseif lt == "ELITE" then
			tierMul = math.max(tierMul, 2.2)
		end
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

local function isZombieAlive(model, now)
	if not model or not model:IsA("Model") or not model.Parent then return false, 1.0, 1.0 end
	if model == LocalPlayer.Character then return false, 1.0, 1.0 end
	if Players:GetPlayerFromCharacter(model) then return false, 1.0, 1.0 end
	if isFriendlyOrCrewNpc(model) then return false, 1.0, 1.0 end

	local tNow = now or clockFn()
	local deadExp = deadRegistry[model]
	if deadExp then
		if tNow < deadExp then
			return false, 0, 1.0
		else
			deadRegistry[model] = nil
		end
	end

	local zId = model:GetAttribute("Id") or model:GetAttribute("ZombieId") or model:GetAttribute("UID")
	if zId ~= nil then
		local exp = deadIdExpiry[zId]
		if exp then
			if tNow < exp then
				return false, 0, 1.0
			else
				deadIdExpiry[zId] = nil
			end
		end
	end

	local hum = model:FindFirstChildOfClass("Humanoid")
	if hum then
		if hum.Health <= 0 or hum:GetState() == Enum.HumanoidStateType.Dead then
			return false, 0, 1.0
		end
	end

	local isBoss = isBossModel(model)

	local depleted, barRatio, barTierMul = readHealthBarMetrics(model, tNow)
	if depleted then
		return false, 0, barTierMul
	end

	if model:GetAttribute("Dead") == true
		or model:GetAttribute("IsDead") == true
		or model:GetAttribute("Dying") == true
		or model:GetAttribute("Alive") == false
		or model:GetAttribute("Ragdoll") == true then
		return false, 0, barTierMul
	end

	local attrHp = model:GetAttribute("Health") or model:GetAttribute("HP")
	if typeof(attrHp) == "number" and attrHp <= 0 then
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

	local head, torso, body, hasVisiblePart = EXTRA.getBodyAndVisibleCheck(model, tNow)
	if not body or not hasVisiblePart then
		return false, 0, barTierMul
	end

	if isBoss then
		if torso and torso:IsA("BasePart") and not torso.Anchored then
			for _, ch in ipairs(torso:GetChildren()) do
				if ch:IsA("BallSocketConstraint") and ch.Enabled then
					return false, 0, barTierMul
				end
			end
		end
		return true, barRatio, barTierMul
	end

	if head and head:IsA("BasePart") and head.Transparency >= 0.45 then
		return false, 0, barTierMul
	end
	if torso and torso:IsA("BasePart") and torso.Transparency >= 0.45 then
		return false, 0, barTierMul
	end

	local zFolder = workspace:FindFirstChild("ZY_Zombies")
	local inZFolder = (zFolder ~= nil and model:IsDescendantOf(zFolder))

	if inZFolder and torso and torso:IsA("BasePart") and not torso.Anchored then
		if not head or (head:IsA("BasePart") and not head.Anchored) then
			return false, 0, barTierMul
		end
	end

	local typeName = model:GetAttribute("Type") or model:GetAttribute("Kind") or model.Name
	if torso and torso:IsA("BasePart") then
		if not EXTRA.TiltExempt[typeName] then
			if torso.CFrame.UpVector.Y < 0.35 then
				return false, 0, barTierMul
			end
			if head and head:IsA("BasePart") and head.Position.Y <= (torso.Position.Y + 0.15) then
				return false, 0, barTierMul
			end
		elseif (typeName == "Crawler" or typeName == "Leaper") and head and head:IsA("BasePart") then
			if head.Position.Y <= (torso.Position.Y - 0.10) then
				return false, 0, barTierMul
			end
		end
	end

	return true, barRatio, barTierMul
end

local function markDeadPayload(...)
	local expireAt = clockFn() + 2.0
	for _, v in ipairs({ ... }) do
		if typeof(v) == "Instance" and v:IsA("Model") then
			deadRegistry[v] = expireAt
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
				deadRegistry[v.Model] = expireAt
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
					deadIdExpiry[payload] = clockFn() + 2.0
				else
					markDeadPayload(payload, ...)
				end
			end
		elseif typeof(kind) == "table" then
			markDeadPayload(kind, payload, ...)
		end
	end))
end

function EXTRA.stepEsp(now)
	if (now - EXTRA.LastEsp) < 0.45 then return end
	EXTRA.LastEsp = now
	if (not CONFIG.ESP and not CONFIG.AutoRevive) or not EXTRA.EspFolder then
		if next(EXTRA.EspMap) ~= nil then
			EXTRA.clearEsp()
		end
		return
	end

	local wanted = {}
	local list = {}
	local function add(inst, col, prio)
		if not inst or not inst.Parent or wanted[inst] then return end
		wanted[inst] = col
		table.insert(list, { inst = inst, col = col, prio = prio })
	end

	if CONFIG.AutoRevive or CONFIG.ESP then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				local tChar = plr.Character
				if EXTRA.isTeammateDowned(plr, tChar) then
					add(tChar, EXTRA.EspColors.Downed, 0)
				end
			end
		end
	end

	if CONFIG.ESP then
		for i = 1, #activeTargets do
			local m = activeTargets[i]
			local alive, _, tMul = isZombieAlive(m, now)
			if alive then
				local tn = m:GetAttribute("Type") or m:GetAttribute("Kind") or m.Name
				local ta = m:GetAttribute("Tier")
				if isBossModel(m) then
					add(m, EXTRA.EspColors.Boss, 1)
				elseif tMul >= 4.0 or ta == 3 or tostring(ta):upper() == "APEX" then
					add(m, EXTRA.EspColors.Apex, 2)
				elseif tMul >= 2.2 or ta == 2 or tostring(ta):upper() == "ELITE" then
					add(m, EXTRA.EspColors.Elite, 3)
				elseif EXTRA.Specials[tn] then
					add(m, EXTRA.EspColors.Special, 4)
				end
			end
		end

		local sf = workspace:FindFirstChild("ZY_Supply")
		if sf then
			for _, o in ipairs(sf:GetChildren()) do
				if o:IsA("Model") or o:IsA("BasePart") then
					add(o, EXTRA.EspColors.Supply, 5)
				end
			end
		end
		local lf = workspace:FindFirstChild("ZY_Loot")
		if lf then
			for _, o in ipairs(lf:GetChildren()) do
				if o:IsA("Model") or o:IsA("BasePart") then
					add(o, EXTRA.EspColors.Loot, 6)
				end
			end
		end
	end

	table.sort(list, function(a, b)
		return a.prio < b.prio
	end)

	local keep = {}
	for i = 1, math.min(#list, 24) do
		local e = list[i]
		keep[e.inst] = true
		local hl = EXTRA.EspMap[e.inst]
		if not hl or not hl.Parent then
			hl = Instance.new("Highlight")
			hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			hl.FillTransparency = 0.72
			hl.OutlineTransparency = 0.10
			hl.Adornee = e.inst
			hl.Parent = EXTRA.EspFolder
			EXTRA.EspMap[e.inst] = hl
		end
		hl.FillColor = e.col
		hl.OutlineColor = e.col
	end

	for inst, hl in pairs(EXTRA.EspMap) do
		if not keep[inst] or not inst.Parent then
			pcall(function()
				hl:Destroy()
			end)
			EXTRA.EspMap[inst] = nil
		end
	end
end

--// =========================================================================
--// ANTI TEMBOK & ANTI BUKIT + CACHED BOSS WEAKSPOT + BUDGETED LOS TARGETING
--// =========================================================================
local obstacleParams = RaycastParams.new()
obstacleParams.FilterType = Enum.RaycastFilterType.Exclude
obstacleParams.RespectCanCollide = true
obstacleParams.IgnoreWater = true

--// Optimasi: hanya rebuild FilterDescendantsInstances saat berubah / tiap 0.75 detik (bukan 60x/detik!)
local function updateObstacleFilter(now)
	local of = EXTRA.ObsFilter
	local char = LocalPlayer.Character
	local zFolder = workspace:FindFirstChild("ZY_Zombies")
	local dCnt = #lobbyDummyModels

	if of.char == char
		and of.cam == Camera
		and of.zFolder == zFolder
		and of.dummyCnt == dCnt
		and (now - of.lastT) < 0.75 then
		return
	end

	of.lastT = now
	of.char = char
	of.cam = Camera
	of.zFolder = zFolder
	of.dummyCnt = dCnt

	local ignore = {}
	if char then table.insert(ignore, char) end
	if Camera then table.insert(ignore, Camera) end
	if EXTRA.EspInWorkspace and EXTRA.EspFolder then table.insert(ignore, EXTRA.EspFolder) end
	for _, folderName in ipairs({ "ZY_Zombies", "ZY_Allies", "ZY_Loot", "ZY_Supply" }) do
		local f = workspace:FindFirstChild(folderName)
		if f then table.insert(ignore, f) end
	end
	for i = 1, dCnt do
		table.insert(ignore, lobbyDummyModels[i])
	end
	obstacleParams.FilterDescendantsInstances = ignore
end

local isPathFreeOfWallsAndHills
local isHeadBuriedInGround

do
	local hasSpherecast = false
	pcall(function()
		hasSpherecast = (typeof(workspace.Spherecast) == "function")
	end)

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

	isPathFreeOfWallsAndHills = function(origin, targetPos)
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

	isHeadBuriedInGround = function(targetPos)
		local hit = raycastSolidObstacle(targetPos + Vector3.new(0, 1.0, 0), Vector3.new(0, -1, 0), 0.9)
		if hit and hit.Instance then
			if hit.Instance:IsA("Terrain") then return true end
			if hit.Normal.Y > 0.5 and hit.Position.Y > (targetPos.Y + 0.1) then return true end
		end
		return false
	end
end

--// Optimasi: Cache daftar weakspot/part Boss selama 0.6 detik (hilangkan GetDescendants per frame!)
function EXTRA.getBossAimPoints(model, camPos, now)
	local tNow = now or clockFn()
	local cache = EXTRA.BossCache[model]

	if not cache or (tNow - cache.t) >= 0.60 then
		local sacs = {}
		local hearts = {}
		local neons = {}
		local headPart = nil

		for _, desc in ipairs(model:GetDescendants()) do
			if desc:IsA("BasePart") and desc.Size.Magnitude >= 0.35 then
				local n = desc.Name:lower()
				if not EXTRA.SkipPartNames[n] then
					if n:find("sac", 1, true) or n:find("cyst", 1, true) or n:find("weak", 1, true) or n:find("pod", 1, true) or n:find("bulb", 1, true) then
						table.insert(sacs, desc)
					elseif n:find("heart", 1, true) or n:find("core", 1, true) then
						table.insert(hearts, desc)
					elseif n == "head" or n:find("skull", 1, true) or n:find("jaw", 1, true) then
						if not headPart then
							headPart = desc
						end
					elseif desc.Material == Enum.Material.Neon and not n:find("eye", 1, true) and not n:find("beam", 1, true) then
						table.insert(neons, desc)
					end
				end
			end
		end

		cache = { sacs = sacs, hearts = hearts, neons = neons, head = headPart, t = tNow }
		EXTRA.BossCache[model] = cache
	end

	local pts = {}
	local function collectClosest(partList, limitCount)
		local best = {}
		for i = 1, #partList do
			local p = partList[i]
			if p and p.Parent and p.Transparency < 0.85 then
				table.insert(best, { part = p, d = (p.Position - camPos).Magnitude })
			end
		end
		if #best > 1 then
			table.sort(best, function(a, b)
				return a.d < b.d
			end)
		end
		for i = 1, math.min(#best, limitCount) do
			local p = best[i].part
			table.insert(pts, p.Position + (p.AssemblyLinearVelocity * CONFIG.LeadFactor))
		end
	end

	-- 1. Sac / Cyst / Weakspot menyala dulu (HiveMind & Progenitor)
	collectClosest(cache.sacs, 3)
	-- 2. Heart / Core
	collectClosest(cache.hearts, 2)
	-- 3. Head Boss (Goliath / Dunemaw / Kahuna / Dreadnought)
	if cache.head and cache.head.Parent and cache.head.Transparency < 0.85 then
		table.insert(pts, cache.head.Position + (cache.head.AssemblyLinearVelocity * CONFIG.LeadFactor))
	end
	-- 4. Neon part fallback
	collectClosest(cache.neons, 2)

	-- 5. BoundingBox HeadHeight + Center fallback
	local typeName = model:GetAttribute("Type") or model:GetAttribute("Kind") or model.Name
	local okBb, bbCf, bbSize = pcall(model.GetBoundingBox, model)
	local centerPos = nil
	if okBb and bbCf and bbSize then
		centerPos = bbCf.Position
		local hOff = ZOMBIE_HEAD_HEIGHT[typeName]
		if hOff and hOff > 0 and hOff < 40 then
			local bottomY = bbCf.Position.Y - (bbSize.Y * 0.5)
			local topClampY = bbCf.Position.Y + (bbSize.Y * 0.42)
			local headY = math.min(bottomY + hOff, topClampY)
			table.insert(pts, Vector3.new(bbCf.Position.X, headY, bbCf.Position.Z))
		end
		table.insert(pts, bbCf.Position)
	else
		local _, _, body = EXTRA.getBodyAndVisibleCheck(model, tNow)
		if body then
			centerPos = body.Position
			table.insert(pts, body.Position)
		end
	end

	return pts, centerPos or pts[1]
end

local function getHeadPosition(model, now)
	local head, _, body = EXTRA.getBodyAndVisibleCheck(model, now)
	if head and head:IsA("BasePart") and head.Transparency < 0.45 then
		return head.Position + (head.AssemblyLinearVelocity * CONFIG.LeadFactor)
	end

	local typeName = model:GetAttribute("Type") or model:GetAttribute("Kind") or model.Name
	local hOffset = ZOMBIE_HEAD_HEIGHT[typeName] or 4.4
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

local function getGunOriginPos(char, root, camPos)
	if currentWeapon.Muzzle and currentWeapon.Muzzle.Parent and char and currentWeapon.Muzzle:IsDescendantOf(char) then
		if currentWeapon.Muzzle:IsA("Attachment") then
			return currentWeapon.Muzzle.WorldPosition
		end
		return currentWeapon.Muzzle.Position
	end
	local cHead = char and char:FindFirstChild("Head")
	if cHead and cHead:IsA("BasePart") then
		return cHead.Position
	end
	if root and root:IsA("BasePart") then
		return root.Position + Vector3.new(0, 1.5, 0)
	end
	return camPos
end

local function getMouseFovOrigin(vp)
	if UserInputService.MouseBehavior == Enum.MouseBehavior.Default then
		return UserInputService:GetMouseLocation()
	end
	return Vector2.new(vp.X * 0.5, vp.Y * 0.5)
end

--// Pelacakan cepat 60+ FPS khusus target yang sedang terkunci (di sela-sela full scan 40ms)
function EXTRA.trackLockedTargetFast(model, fovOrigin, now)
	local alive, barRatio, barTierMul = isZombieAlive(model, now)
	if not alive then return nil end

	local camPos = Camera.CFrame.Position
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local charPos = (root and root.Position) or camPos
	local gunOrigin = getGunOriginPos(char, root, camPos)
	local maxRange = math.min(CONFIG.MaxDistance, currentWeapon.Range or CONFIG.MaxDistance)
	local boss = isBossModel(model)

	local aimPos = nil
	if boss then
		local bossPts, centerPos = EXTRA.getBossAimPoints(model, camPos, now)
		if not centerPos or (centerPos - charPos).Magnitude > maxRange then return nil end
		for i = 1, math.min(#bossPts, 4) do
			local pt = bossPts[i]
			if isPathFreeOfWallsAndHills(camPos, pt) and isPathFreeOfWallsAndHills(gunOrigin, pt) then
				aimPos = pt
				break
			end
		end
		if not aimPos then return nil end
		if CONFIG.MouseFOV then
			local sp, onS = Camera:WorldToViewportPoint(aimPos)
			local spC, onC = Camera:WorldToViewportPoint(centerPos)
			local bRad = CONFIG.MouseFOVRadius + 65
			local inAim = onS and sp.Z > 0 and (Vector2.new(sp.X, sp.Y) - fovOrigin).Magnitude <= bRad
			local inCen = onC and spC.Z > 0 and (Vector2.new(spC.X, spC.Y) - fovOrigin).Magnitude <= bRad
			if not inAim and not inCen then return nil end
		end
	else
		aimPos = getHeadPosition(model, now)
		if not aimPos or (aimPos - charPos).Magnitude > maxRange then return nil end
		if CONFIG.MouseFOV then
			local sp, onS = Camera:WorldToViewportPoint(aimPos)
			if not onS or sp.Z <= 0 or (Vector2.new(sp.X, sp.Y) - fovOrigin).Magnitude > CONFIG.MouseFOVRadius then
				return nil
			end
		end
		if isHeadBuriedInGround(aimPos)
			or not isPathFreeOfWallsAndHills(camPos, aimPos)
			or not isPathFreeOfWallsAndHills(gunOrigin, aimPos) then
			return nil
		end
	end

	local dist = (aimPos - charPos).Magnitude
	local estHp = getZombieEstimatedHP(model, barRatio, barTierMul)
	return aimPos, dist, estHp
end

--// Full Candidate Scan (berjalan tiap 40ms + Raycast Budget 24 non-boss + Boss selalu dicek penuh)
local function findBestCleanTarget(fovOrigin, now)
	local camPos = Camera.CFrame.Position
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local charPos = (root and root.Position) or camPos
	local gunOrigin = getGunOriginPos(char, root, camPos)

	local maxRange = math.min(CONFIG.MaxDistance, currentWeapon.Range or CONFIG.MaxDistance)
	local useMouseFov = CONFIG.MouseFOV
	local fovRad = CONFIG.MouseFOVRadius
	local candidates = {}
	local minAnyDist = math.huge
	local nearbyCluster = 0

	for i = 1, #activeTargets do
		local model = activeTargets[i]
		local alive, barRatio, barTierMul = isZombieAlive(model, now)
		if alive then
			local boss = isBossModel(model)
			if boss then
				local bossPts, centerPos = EXTRA.getBossAimPoints(model, camPos, now)
				if centerPos and #bossPts > 0 then
					local d3 = (centerPos - charPos).Magnitude
					if d3 < minAnyDist then
						minAnyDist = d3
					end
					if d3 <= 45 then
						nearbyCluster = nearbyCluster + 1
					end

					if d3 <= maxRange then
						local passFov = true
						if useMouseFov then
							passFov = false
							local bossFovRad = fovRad + 65
							local spC, onC = Camera:WorldToViewportPoint(centerPos)
							if onC and spC.Z > 0 and (Vector2.new(spC.X, spC.Y) - fovOrigin).Magnitude <= bossFovRad then
								passFov = true
							else
								for pIdx = 1, math.min(#bossPts, 3) do
									local sp, onS = Camera:WorldToViewportPoint(bossPts[pIdx])
									if onS and sp.Z > 0 and (Vector2.new(sp.X, sp.Y) - fovOrigin).Magnitude <= bossFovRad then
										passFov = true
										break
									end
								end
							end
						end

						if passFov then
							local estHp = getZombieEstimatedHP(model, barRatio, barTierMul)
							table.insert(candidates, {
								model = model,
								pos = bossPts[1],
								aimPoints = bossPts,
								dist3D = d3,
								hp = estHp,
								isBoss = true,
							})
						end
					end
				end
			else
				local headPos = getHeadPosition(model, now)
				if headPos then
					local dist3D = (headPos - charPos).Magnitude
					if dist3D < minAnyDist then
						minAnyDist = dist3D
					end
					if dist3D <= 45 then
						nearbyCluster = nearbyCluster + 1
					end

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
								aimPoints = nil,
								dist3D = dist3D,
								hp = estHp,
								isBoss = false,
							})
						end
					end
				end
			end
		end
	end

	if #candidates == 0 then
		return nil, nil, 0, 0, minAnyDist, nearbyCluster
	end

	table.sort(candidates, function(a, b)
		if math.abs(a.dist3D - b.dist3D) <= 0.5 then
			return a.hp > b.hp
		end
		return a.dist3D < b.dist3D
	end)

	local bestCandidate = nil
	local bestPos = nil
	local bestScore = -1
	local minCleanDist = nil
	local cleanNormalEval = 0
	local losChecked = 0
	local maxLosBudget = CONFIG.MaxLosChecks

	for i = 1, #candidates do
		local c = candidates[i]
		if c.isBoss then
			local chosenPt = nil
			for pIdx = 1, math.min(#c.aimPoints, 5) do
				local pt = c.aimPoints[pIdx]
				if isPathFreeOfWallsAndHills(camPos, pt) and isPathFreeOfWallsAndHills(gunOrigin, pt) then
					chosenPt = pt
					break
				end
			end
			if chosenPt then
				local bDist = (chosenPt - charPos).Magnitude
				local threatScore = c.hp / ((bDist + 6) ^ 1.5)
				if threatScore > bestScore then
					bestScore = threatScore
					bestCandidate = c
					bestPos = chosenPt
				end
			end
		elseif losChecked < maxLosBudget then
			local withinBand = (not minCleanDist or c.dist3D <= (minCleanDist + CONFIG.HighHpNearBand))
			if withinBand and cleanNormalEval < 10 then
				losChecked = losChecked + 1
				if not isHeadBuriedInGround(c.pos)
					and isPathFreeOfWallsAndHills(camPos, c.pos)
					and isPathFreeOfWallsAndHills(gunOrigin, c.pos) then

					if not minCleanDist then
						minCleanDist = c.dist3D
					end

					cleanNormalEval = cleanNormalEval + 1
					local threatScore = c.hp / ((c.dist3D + 6) ^ 1.5)
					if threatScore > bestScore then
						bestScore = threatScore
						bestCandidate = c
						bestPos = c.pos
					end
				end
			end
		end
	end

	if bestCandidate and bestPos then
		return bestCandidate.model, bestPos, (bestPos - charPos).Magnitude, bestCandidate.hp, minAnyDist, nearbyCluster
	end

	return nil, nil, 0, 0, minAnyDist, nearbyCluster
end

--// =========================================================================
--// ENGINE TEMBAK (+ AUTO RE-TRIGGER ANTI-MACET), SWAP 1↔2, RELOAD, Q/E/G/V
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

local function setScriptMouseDown(state, force)
	local vp = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)
	local x, y = vp.X * 0.5, vp.Y * 0.5

	if state == scriptHoldingMouse and not force then return end
	scriptHoldingMouse = state

	if state then
		activeClickX = x
		activeClickY = y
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
	EXTRA.FireWatch.activeSince = 0
	EXTRA.FireWatch.lastMag = nil
	EXTRA.FireWatch.repulseUntil = 0
	setScriptMouseDown(false)
	STATE.Firing = false
end

local function stepWeaponFire(shouldFire, now)
	local fw = EXTRA.FireWatch

	if not shouldFire then
		tapState.active = false
		fw.activeSince = 0
		fw.lastMag = nil
		fw.repulseUntil = 0
		setScriptMouseDown(false)
		STATE.Firing = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
		return
	end

	if now < fw.repulseUntil then
		tapState.active = false
		setScriptMouseDown(false)
		STATE.Firing = false
		return
	end

	if currentWeapon.IsStarfall then
		if now < starfallReleaseUntil then
			fw.lastMagChange = now
			setScriptMouseDown(false)
			STATE.Firing = false
			return
		elseif liveAmmo.LitStars >= 5 then
			starfallReleaseUntil = now + 0.38
			fw.lastMagChange = now
			setScriptMouseDown(false)
			STATE.Firing = false
			return
		end
	end

	local mode = currentWeapon.Mode
	local curMag = liveAmmo.Mag

	if fw.activeSince == 0 then
		fw.activeSince = now
		fw.lastMag = curMag
		fw.lastMagChange = now
	elseif curMag ~= fw.lastMag then
		fw.lastMag = curMag
		fw.lastMagChange = now
	else
		if mode == "Auto"
			and scriptHoldingMouse
			and (now - fw.activeSince) >= 0.15
			and (now - fw.lastPulse) >= 0.35
			and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
			fw.lastPulse = now
			fw.repulseUntil = now + 0.035
			fw.lastMagChange = now
			setScriptMouseDown(false, true)
			STATE.Firing = false
			return
		end

		if mode ~= "Charge" and curMag ~= nil then
			local canCheckStall = (liveAmmo.Heat and curMag < 95) or ((not liveAmmo.Heat) and curMag > 0)
			if canCheckStall then
				local fMulCheck = tonumber(LocalPlayer:GetAttribute("FireRateMul")) or 1
				local effRpmCheck = math.max(30, (currentWeapon.RPM or 300) * fMulCheck)
				local stallLimit = (mode == "Auto")
					and 0.38
					or math.max(0.45, (60 / effRpmCheck) * 1.5)
				if (now - fw.lastMagChange) >= stallLimit and (now - fw.lastPulse) >= math.max(0.42, stallLimit) then
					fw.lastPulse = now
					fw.repulseUntil = now + 0.035
					fw.lastMagChange = now
					tapState.active = false
					tapState.nextAt = 0
					setScriptMouseDown(false, true)
					STATE.Firing = false
					return
				end
			end
		end
	end

	STATE.Firing = true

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
		tapState.releaseAt = now + 0.025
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
				firedRemote = pcall(function()
					ReloadRemote:FireServer()
				end)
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
		if running then
			pcall(syncSkillQState)
		end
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
		if running then
			pcall(syncUltiState)
		end
	end)
end

function EXTRA.tryTriggerGadget(now, targetDist, targetHp, nearCnt)
	if not CONFIG.AutoGadget or not EXTRA.Gadget.Ready or not isWindowFocused then return end
	if (now - EXTRA.LastGadget) < CONFIG.GadgetCooldown or (now - lastAbilityInputTime) < 0.40 then return end
	if targetDist <= 0 or targetDist > CONFIG.GadgetRange then return end
	if nearCnt < 3 and targetHp < 500 then return end

	EXTRA.LastGadget = now
	lastAbilityInputTime = now
	STATE.UltiAimUntil = math.max(STATE.UltiAimUntil, now + 0.35)
	safeSendKey(Enum.KeyCode.G, 0.14)
	spawnFn(function()
		waitFn(0.30)
		if running then
			pcall(syncUltiState)
		end
	end)
end

function EXTRA.tryTriggerMelee(now, minAnyDist)
	if not CONFIG.AutoMelee or not isWindowFocused or (now - EXTRA.LastMelee) < CONFIG.MeleeCooldown then return end
	local m1 = slotMemory[1]
	local m2 = slotMemory[2]
	local bothDry = (m1.mag ~= nil and m1.mag <= 0 and not m1.endless and m1.reserve ~= nil and m1.reserve <= 0)
		and (m2.mag ~= nil and m2.mag <= 0 and not m2.endless and m2.reserve ~= nil and m2.reserve <= 0)
	if minAnyDist > CONFIG.MeleeRange and not (bothDry and minAnyDist <= 9.0) then return end

	EXTRA.LastMelee = now
	safeSendKey(Enum.KeyCode.V, 0.05)
end

table.insert(connections, UserInputService.WindowFocusReleased:Connect(function()
	isWindowFocused = false
	isDraggingPanel = false
	forceReleaseFire()
end))
table.insert(connections, UserInputService.WindowFocused:Connect(function()
	isWindowFocused = true
end))
if GuiService then
	table.insert(connections, GuiService.MenuOpened:Connect(function()
		isDraggingPanel = false
		forceReleaseFire()
	end))
end

--// =========================================================================
--// CLEANUP & UNIVERSAL 2-TAB GUI + COREGUI ESP FOLDER
--// =========================================================================
local function cleanup()
	if not running then return end
	running = false
	isDraggingPanel = false
	STATE.Active = false
	STATE.WeaponReady = false
	STATE.LockedModel = nil
	STATE.LockedPos = nil
	forceReleaseFire()
	pcall(function()
		RunService:UnbindFromRenderStep(ZOOM_BIND_NAME)
	end)
	pcall(function()
		local cam = workspace.CurrentCamera
		if cam and CONFIG.Zoom then
			cam.FieldOfView = origCameraFOV or 70
		end
		if origMaxZoomDist then
			LocalPlayer.CameraMaxZoomDistance = origMaxZoomDist
		end
		if EXTRA.OrigMinZoom then
			LocalPlayer.CameraMinZoomDistance = EXTRA.OrigMinZoom
		end
		if EXTRA.OrigCamMode then
			LocalPlayer.CameraMode = EXTRA.OrigCamMode
		end
	end)
	pcall(syncWeaponConfigPatches, true)
	pcall(refreshAllPrompts, false)
	pcall(EXTRA.restoreBlind)
	pcall(EXTRA.clearEsp)
	if EXTRA.EspFolder then
		pcall(function()
			EXTRA.EspFolder:Destroy()
		end)
		EXTRA.EspFolder = nil
	end
	for _, conn in ipairs(connections) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	connections = {}
	if UI.ScreenGui then
		pcall(function()
			UI.ScreenGui:Destroy()
		end)
		UI.ScreenGui = nil
	end
end

env._ZDayUniversalCombatStop = cleanup

do
	local UI_NAME = "ZDayAutoAssistUI"
	local targets = {}
	pcall(function()
		if typeof(gethui) == "function" then
			local h = gethui()
			if typeof(h) == "Instance" then
				table.insert(targets, h)
			end
		end
	end)
	if EXTRA.CoreGui then
		table.insert(targets, EXTRA.CoreGui)
	end
	local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if pg then
		table.insert(targets, pg)
	end

	for _, container in ipairs(targets) do
		for _, oldName in ipairs({ UI_NAME, "ZDayHeadshotUI", "ZDayTrackCrosshair", "ZDayControlPanelUI", "ZDayESP" }) do
			pcall(function()
				local old = container:FindFirstChild(oldName)
				if old then
					old:Destroy()
				end
			end)
		end
	end
	pcall(function()
		local oldW = workspace:FindFirstChild("ZDayESP")
		if oldW then
			oldW:Destroy()
		end
	end)

	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = UI_NAME
	ScreenGui.IgnoreGuiInset = true
	ScreenGui.ResetOnSpawn = false
	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ScreenGui.DisplayOrder = 100

	local mounted = false
	pcall(function()
		if typeof(gethui) == "function" then
			local h = gethui()
			if typeof(h) == "Instance" then
				ScreenGui.Parent = h
				mounted = (ScreenGui.Parent == h)
			end
		end
	end)
	if not mounted and EXTRA.CoreGui then
		pcall(function()
			ScreenGui.Parent = EXTRA.CoreGui
			mounted = (ScreenGui.Parent == EXTRA.CoreGui)
		end)
	end
	if not mounted then
		local pgui = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)
		if pgui then
			pcall(function()
				ScreenGui.Parent = pgui
			end)
		end
	end
	UI.ScreenGui = ScreenGui

	local espF = Instance.new("Folder")
	espF.Name = "ZDayESP"
	local espMounted = false
	if EXTRA.CoreGui then
		pcall(function()
			espF.Parent = EXTRA.CoreGui
			espMounted = (espF.Parent == EXTRA.CoreGui)
		end)
	end
	if not espMounted then
		pcall(function()
			espF.Parent = workspace
			espMounted = (espF.Parent == workspace)
		end)
		EXTRA.EspInWorkspace = espMounted
	end
	EXTRA.EspFolder = espF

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
	UI.FovCircle = FovCircle
	UI.FovStroke = FovStroke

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

	UI.Crosshair = Crosshair
	UI.CrossRingStroke = CrossRingStroke
	UI.LockTag = LockTag

	local FULL_SIZE = UDim2.fromOffset(278, 392)
	local MINI_SIZE = UDim2.fromOffset(278, 30)

	local Main = Instance.new("Frame")
	Main.Size = FULL_SIZE
	Main.Position = UDim2.new(0, 16, 0, 74)
	Main.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
	Main.BorderSizePixel = 0
	Main.Active = true
	Main.ClipsDescendants = true
	Main.Parent = ScreenGui
	UI.Main = Main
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
	CloseBtn.MouseButton1Click:Connect(cleanup)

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
	InfoBar.Active = true
	InfoBar.Parent = Body
	Instance.new("UICorner", InfoBar).CornerRadius = UDim.new(0, 5)
	UI.InfoBar = InfoBar

	-- Smooth Drag PC + Mobile
	local dragTouchObj = nil
	local dragStart = nil
	local startOffsetX = 0
	local startOffsetY = 0

	local function beginPanelDrag(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		isDraggingPanel = true
		dragTouchObj = (input.UserInputType == Enum.UserInputType.Touch) and input or nil
		dragStart = input.Position
		startOffsetX = Main.AbsolutePosition.X
		startOffsetY = Main.AbsolutePosition.Y
		tapState.active = false
		scriptHoldingMouse = false
		STATE.Firing = false
	end

	table.insert(connections, Header.InputBegan:Connect(beginPanelDrag))
	table.insert(connections, InfoBar.InputBegan:Connect(beginPanelDrag))

	table.insert(connections, UserInputService.InputChanged:Connect(function(input)
		if not isDraggingPanel or not dragStart then return end
		local isMouseMove = (dragTouchObj == nil and input.UserInputType == Enum.UserInputType.MouseMovement)
		local isTouchMove = (dragTouchObj ~= nil and input == dragTouchObj)
		if isMouseMove or isTouchMove then
			local delta = input.Position - dragStart
			local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)
			local maxX = math.max(0, vp.X - 60)
			local maxY = math.max(0, vp.Y - 36)
			local newX = math.clamp(startOffsetX + delta.X, -Main.AbsoluteSize.X + 60, maxX)
			local newY = math.clamp(startOffsetY + delta.Y, 0, maxY)
			Main.Position = UDim2.fromOffset(newX, newY)
		end
	end))

	table.insert(connections, UserInputService.InputEnded:Connect(function(input)
		if not isDraggingPanel then return end
		if (dragTouchObj == nil and input.UserInputType == Enum.UserInputType.MouseButton1)
			or (dragTouchObj ~= nil and input == dragTouchObj) then
			isDraggingPanel = false
			dragTouchObj = nil
			dragStart = nil
		end
	end))

	-- 2 Tab Ringkas: Combat | Extra & ESP
	local combatPage = Instance.new("Frame")
	combatPage.Size = UDim2.new(1, 0, 1, -68)
	combatPage.Position = UDim2.fromOffset(0, 68)
	combatPage.BackgroundTransparency = 1
	combatPage.Visible = true
	combatPage.Parent = Body

	local extraPage = Instance.new("Frame")
	extraPage.Size = UDim2.new(1, 0, 1, -68)
	extraPage.Position = UDim2.fromOffset(0, 68)
	extraPage.BackgroundTransparency = 1
	extraPage.Visible = false
	extraPage.Parent = Body

	local tabCombatBtn = Instance.new("TextButton")
	tabCombatBtn.Size = UDim2.new(0.5, -10, 0, 22)
	tabCombatBtn.Position = UDim2.fromOffset(8, 40)
	tabCombatBtn.Font = Enum.Font.GothamBold
	tabCombatBtn.TextSize = 11
	tabCombatBtn.TextColor3 = Color3.new(1, 1, 1)
	tabCombatBtn.Text = "Combat"
	tabCombatBtn.BorderSizePixel = 0
	tabCombatBtn.Parent = Body
	Instance.new("UICorner", tabCombatBtn).CornerRadius = UDim.new(0, 5)

	local tabExtraBtn = Instance.new("TextButton")
	tabExtraBtn.Size = UDim2.new(0.5, -10, 0, 22)
	tabExtraBtn.Position = UDim2.new(0.5, 2, 0, 40)
	tabExtraBtn.Font = Enum.Font.GothamBold
	tabExtraBtn.TextSize = 11
	tabExtraBtn.TextColor3 = Color3.new(1, 1, 1)
	tabExtraBtn.Text = "Extra & ESP"
	tabExtraBtn.BorderSizePixel = 0
	tabExtraBtn.Parent = Body
	Instance.new("UICorner", tabExtraBtn).CornerRadius = UDim.new(0, 5)

	local function showTab(isCombat)
		combatPage.Visible = isCombat
		extraPage.Visible = not isCombat
		tabCombatBtn.BackgroundColor3 = isCombat and Color3.fromRGB(54, 118, 210) or Color3.fromRGB(36, 40, 50)
		tabExtraBtn.BackgroundColor3 = (not isCombat) and Color3.fromRGB(54, 118, 210) or Color3.fromRGB(36, 40, 50)
	end
	tabCombatBtn.MouseButton1Click:Connect(function()
		showTab(true)
	end)
	tabExtraBtn.MouseButton1Click:Connect(function()
		showTab(false)
	end)
	showTab(true)

	local function makeToggle(parentPage, yPos, label, key)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, -16, 0, 22)
		btn.Position = UDim2.fromOffset(8, yPos)
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 11
		btn.TextColor3 = Color3.new(1, 1, 1)
		btn.BorderSizePixel = 0
		btn.Parent = parentPage
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)

		local function refresh()
			local on = CONFIG[key]
			btn.BackgroundColor3 = on and Color3.fromRGB(46, 155, 92) or Color3.fromRGB(55, 60, 72)
			btn.Text = string.format("%s: %s", label, on and "ON" or "OFF")
			if key == "AutoHeadshot" then
				STATE.AutoHeadshot = on
			end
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
			elseif key == "AntiSlowBlind" and not CONFIG.AntiSlowBlind then
				pcall(EXTRA.restoreBlind)
			elseif key == "ESP" and not CONFIG.ESP and not CONFIG.AutoRevive then
				pcall(EXTRA.clearEsp)
			end
			refresh()
		end)

		refresh()
		UI.Buttons[key] = refresh
	end

	-- Tab 1: Combat
	makeToggle(combatPage, 0,   "[F1] Auto Shoot",     "AutoShoot")
	makeToggle(combatPage, 26,  "[F2] Auto Headshot",  "AutoHeadshot")
	makeToggle(combatPage, 52,  "[F3] Auto Reload",    "AutoReload")
	makeToggle(combatPage, 78,  "[F4] No Recoil",      "NoRecoil")
	makeToggle(combatPage, 104, "[F5] Auto Ulti (E)",  "AutoUlti")
	makeToggle(combatPage, 130, "[H] Auto Skill (Q)",  "AutoSkillQ")
	makeToggle(combatPage, 156, "[F10] Auto Swap 1-2", "AutoSwap")
	makeToggle(combatPage, 182, "BG Reload Exploit",   "BgReload")

	-- Mouse FOV row
	local fovBtn = Instance.new("TextButton")
	fovBtn.Size = UDim2.new(1, -76, 0, 22)
	fovBtn.Position = UDim2.fromOffset(8, 208)
	fovBtn.Font = Enum.Font.GothamBold
	fovBtn.TextSize = 11
	fovBtn.TextColor3 = Color3.new(1, 1, 1)
	fovBtn.BorderSizePixel = 0
	fovBtn.Parent = combatPage
	Instance.new("UICorner", fovBtn).CornerRadius = UDim.new(0, 5)

	local fovMinus = Instance.new("TextButton")
	fovMinus.Size = UDim2.fromOffset(26, 22)
	fovMinus.Position = UDim2.new(1, -64, 0, 208)
	fovMinus.BackgroundColor3 = Color3.fromRGB(45, 50, 62)
	fovMinus.Font = Enum.Font.GothamBold
	fovMinus.TextSize = 14
	fovMinus.TextColor3 = Color3.new(1, 1, 1)
	fovMinus.Text = "-"
	fovMinus.BorderSizePixel = 0
	fovMinus.Parent = combatPage
	Instance.new("UICorner", fovMinus).CornerRadius = UDim.new(0, 5)

	local fovPlus = Instance.new("TextButton")
	fovPlus.Size = UDim2.fromOffset(26, 22)
	fovPlus.Position = UDim2.new(1, -34, 0, 208)
	fovPlus.BackgroundColor3 = Color3.fromRGB(45, 50, 62)
	fovPlus.Font = Enum.Font.GothamBold
	fovPlus.TextSize = 14
	fovPlus.TextColor3 = Color3.new(1, 1, 1)
	fovPlus.Text = "+"
	fovPlus.BorderSizePixel = 0
	fovPlus.Parent = combatPage
	Instance.new("UICorner", fovPlus).CornerRadius = UDim.new(0, 5)

	local function refreshMouseFov()
		local on = CONFIG.MouseFOV
		fovBtn.BackgroundColor3 = on and Color3.fromRGB(46, 155, 92) or Color3.fromRGB(55, 60, 72)
		fovBtn.Text = on and string.format("[T] Mouse FOV (%d): ON", CONFIG.MouseFOVRadius) or "[T] Mouse FOV (360°): OFF"
		FovCircle.Size = UDim2.fromOffset(CONFIG.MouseFOVRadius * 2, CONFIG.MouseFOVRadius * 2)
		FovCircle.Visible = on
	end
	fovBtn.MouseButton1Click:Connect(function()
		CONFIG.MouseFOV = not CONFIG.MouseFOV
		EXTRA.LastFullScan = 0
		refreshMouseFov()
	end)
	fovMinus.MouseButton1Click:Connect(function()
		CONFIG.MouseFOVRadius = math.clamp(CONFIG.MouseFOVRadius - 25, 60, 500)
		CONFIG.MouseFOV = true
		EXTRA.LastFullScan = 0
		refreshMouseFov()
	end)
	fovPlus.MouseButton1Click:Connect(function()
		CONFIG.MouseFOVRadius = math.clamp(CONFIG.MouseFOVRadius + 25, 60, 500)
		CONFIG.MouseFOV = true
		EXTRA.LastFullScan = 0
		refreshMouseFov()
	end)
	refreshMouseFov()
	UI.Buttons.MouseFOV = refreshMouseFov

	-- Zoom FOV row
	local zoomBtn = Instance.new("TextButton")
	zoomBtn.Size = UDim2.new(1, -76, 0, 22)
	zoomBtn.Position = UDim2.fromOffset(8, 234)
	zoomBtn.Font = Enum.Font.GothamBold
	zoomBtn.TextSize = 11
	zoomBtn.TextColor3 = Color3.new(1, 1, 1)
	zoomBtn.BorderSizePixel = 0
	zoomBtn.Parent = combatPage
	Instance.new("UICorner", zoomBtn).CornerRadius = UDim.new(0, 5)

	local zoomMinus = Instance.new("TextButton")
	zoomMinus.Size = UDim2.fromOffset(26, 22)
	zoomMinus.Position = UDim2.new(1, -64, 0, 234)
	zoomMinus.BackgroundColor3 = Color3.fromRGB(45, 50, 62)
	zoomMinus.Font = Enum.Font.GothamBold
	zoomMinus.TextSize = 14
	zoomMinus.TextColor3 = Color3.new(1, 1, 1)
	zoomMinus.Text = "-"
	zoomMinus.BorderSizePixel = 0
	zoomMinus.Parent = combatPage
	Instance.new("UICorner", zoomMinus).CornerRadius = UDim.new(0, 5)

	local zoomPlus = Instance.new("TextButton")
	zoomPlus.Size = UDim2.fromOffset(26, 22)
	zoomPlus.Position = UDim2.new(1, -34, 0, 234)
	zoomPlus.BackgroundColor3 = Color3.fromRGB(45, 50, 62)
	zoomPlus.Font = Enum.Font.GothamBold
	zoomPlus.TextSize = 14
	zoomPlus.TextColor3 = Color3.new(1, 1, 1)
	zoomPlus.Text = "+"
	zoomPlus.BorderSizePixel = 0
	zoomPlus.Parent = combatPage
	Instance.new("UICorner", zoomPlus).CornerRadius = UDim.new(0, 5)

	local function refreshZoom()
		local on = CONFIG.Zoom
		zoomBtn.BackgroundColor3 = on and Color3.fromRGB(46, 155, 92) or Color3.fromRGB(55, 60, 72)
		zoomBtn.Text = string.format("[X] Zoom FOV (%d): %s", CONFIG.ZoomFOV, on and "ON" or "OFF")
	end
	zoomBtn.MouseButton1Click:Connect(function()
		setZoomEnabled(not CONFIG.Zoom)
		refreshZoom()
	end)
	zoomMinus.MouseButton1Click:Connect(function()
		CONFIG.ZoomFOV = math.clamp(CONFIG.ZoomFOV - 10, 15, 115)
		setZoomEnabled(true)
		refreshZoom()
	end)
	zoomPlus.MouseButton1Click:Connect(function()
		CONFIG.ZoomFOV = math.clamp(CONFIG.ZoomFOV + 10, 15, 115)
		setZoomEnabled(true)
		refreshZoom()
	end)
	refreshZoom()
	UI.Buttons.Zoom = refreshZoom

	local zoomNote = Instance.new("TextLabel")
	zoomNote.Size = UDim2.new(1, -16, 0, 22)
	zoomNote.Position = UDim2.fromOffset(8, 260)
	zoomNote.BackgroundColor3 = Color3.fromRGB(26, 29, 36)
	zoomNote.BorderSizePixel = 0
	zoomNote.Font = Enum.Font.GothamMedium
	zoomNote.TextSize = 10
	zoomNote.TextColor3 = Color3.fromRGB(165, 185, 210)
	zoomNote.Text = "Cam Zoom: Scroll Mouse (PC) / 2 Jari (Mobile)"
	zoomNote.Parent = combatPage
	Instance.new("UICorner", zoomNote).CornerRadius = UDim.new(0, 5)

	-- Tab 2: Extra & ESP
	makeToggle(extraPage, 0,   "[J] Auto Gadget (G)",    "AutoGadget")
	makeToggle(extraPage, 26,  "[K] Auto Melee (V)",     "AutoMelee")
	makeToggle(extraPage, 52,  "[U] Auto Revive Player", "AutoRevive")
	makeToggle(extraPage, 78,  "[B] Instant Prompt",     "InstantPrompt")
	makeToggle(extraPage, 104, "[N] No Anim (Fire/Rld)", "NoAnim")
	makeToggle(extraPage, 130, "Anti-Slow & Anti-Blind", "AntiSlowBlind")
	makeToggle(extraPage, 156, "Auto Loot (ZY_Loot)",    "AutoLoot")
	makeToggle(extraPage, 182, "Auto Fast-Forward",      "AutoFastForward")
	makeToggle(extraPage, 208, "[P] ESP Boss/Elite/Loot","ESP")

	local espLegend = Instance.new("TextLabel")
	espLegend.Size = UDim2.new(1, -16, 0, 46)
	espLegend.Position = UDim2.fromOffset(8, 236)
	espLegend.BackgroundColor3 = Color3.fromRGB(26, 29, 36)
	espLegend.BorderSizePixel = 0
	espLegend.Font = Enum.Font.GothamMedium
	espLegend.TextSize = 10
	espLegend.TextWrapped = true
	espLegend.TextColor3 = Color3.fromRGB(175, 190, 210)
	espLegend.Text = "ESP: Pink=Revive | Merah=Boss | Kuning=Apex\nOranye=Elite | Ungu=Special | Cyan=Supply | Hijau=Loot"
	espLegend.Parent = extraPage
	Instance.new("UICorner", espLegend).CornerRadius = UDim.new(0, 5)
end

table.insert(connections, UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	local kc = input.KeyCode
	if kc == Enum.KeyCode.F1 then
		CONFIG.AutoShoot = not CONFIG.AutoShoot
		if not CONFIG.AutoShoot then
			forceReleaseFire()
		end
		UI.Buttons.AutoShoot()
	elseif kc == Enum.KeyCode.F2 then
		CONFIG.AutoHeadshot = not CONFIG.AutoHeadshot
		UI.Buttons.AutoHeadshot()
	elseif kc == Enum.KeyCode.F3 then
		CONFIG.AutoReload = not CONFIG.AutoReload
		UI.Buttons.AutoReload()
	elseif kc == Enum.KeyCode.F4 then
		CONFIG.NoRecoil = not CONFIG.NoRecoil
		pcall(syncWeaponConfigPatches, false)
		UI.Buttons.NoRecoil()
	elseif kc == Enum.KeyCode.F5 then
		CONFIG.AutoUlti = not CONFIG.AutoUlti
		UI.Buttons.AutoUlti()
	elseif kc == Enum.KeyCode.H then
		CONFIG.AutoSkillQ = not CONFIG.AutoSkillQ
		UI.Buttons.AutoSkillQ()
	elseif kc == Enum.KeyCode.J then
		CONFIG.AutoGadget = not CONFIG.AutoGadget
		UI.Buttons.AutoGadget()
	elseif kc == Enum.KeyCode.K then
		CONFIG.AutoMelee = not CONFIG.AutoMelee
		UI.Buttons.AutoMelee()
	elseif kc == Enum.KeyCode.U then
		CONFIG.AutoRevive = not CONFIG.AutoRevive
		UI.Buttons.AutoRevive()
	elseif kc == Enum.KeyCode.F10 then
		CONFIG.AutoSwap = not CONFIG.AutoSwap
		UI.Buttons.AutoSwap()
	elseif kc == Enum.KeyCode.B then
		CONFIG.InstantPrompt = not CONFIG.InstantPrompt
		pcall(refreshAllPrompts, CONFIG.InstantPrompt)
		UI.Buttons.InstantPrompt()
	elseif kc == Enum.KeyCode.N then
		CONFIG.NoAnim = not CONFIG.NoAnim
		pcall(syncWeaponConfigPatches, false)
		UI.Buttons.NoAnim()
	elseif kc == Enum.KeyCode.T then
		CONFIG.MouseFOV = not CONFIG.MouseFOV
		EXTRA.LastFullScan = 0
		UI.Buttons.MouseFOV()
	elseif kc == Enum.KeyCode.X then
		setZoomEnabled(not CONFIG.Zoom)
		UI.Buttons.Zoom()
	elseif kc == Enum.KeyCode.P then
		CONFIG.ESP = not CONFIG.ESP
		if not CONFIG.ESP and not CONFIG.AutoRevive then
			pcall(EXTRA.clearEsp)
		end
		UI.Buttons.ESP()
	elseif kc == Enum.KeyCode.RightShift and UI.Main then
		UI.Main.Visible = not UI.Main.Visible
	end
end))

--// =========================================================================
--// LOOP PASSIVE UTILITY (HEARTBEAT — TERPISAH DARI LOOP TEMBAK)
--// =========================================================================
table.insert(connections, RunService.Heartbeat:Connect(function()
	if not running then return end
	pcall(function()
		local now = clockFn()
		local char = LocalPlayer.Character
		EXTRA.ensureFreeZoomBounds(now)
		EXTRA.stepAntiSlowBlind(char)
		EXTRA.stepAutoRevive(char, now)
		EXTRA.stepAutoLoot(char, now)
		EXTRA.stepFastForward(now)
		EXTRA.stepEsp(now)
	end)
end))

--// =========================================================================
--// LOOP UTAMA (RINGAN: SMART 25Hz SWEEP + 60Hz LOCKED TRACKING + ANTI-REDRAW)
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

local function setInfoBarText(txt)
	if txt ~= EXTRA.LastInfoText then
		EXTRA.LastInfoText = txt
		UI.InfoBar.Text = txt
	end
end

local function setLockTagText(txt)
	if txt ~= EXTRA.LastLockText then
		EXTRA.LastLockText = txt
		UI.LockTag.Text = txt
	end
end

table.insert(connections, RunService.RenderStepped:Connect(function()
	if not running then return end

	pcall(function()
		Camera = workspace.CurrentCamera
		if not Camera or not UI.InfoBar then return end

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
			if not HUD.AmmoLabel or not HUD.AmmoLabel:IsDescendantOf(game) then
				bindNativeHudElements()
			end
		end

		local canCombat, guardReason = getCombatGuardStatus(now)
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")

		if CONFIG.NoAnim and char and now >= swapLockUntil and (STATE.Firing or isReloading) then
			local hum = char:FindFirstChildOfClass("Humanoid")
			local anim = hum and hum:FindFirstChildOfClass("Animator")
			if anim then
				scrubAnimatorTracks(anim)
			end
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
		local abTag = liveSkillQ.Tag .. " " .. liveUlti.Tag .. " " .. EXTRA.Gadget.Tag

		UI.FovCircle.Position = UDim2.fromOffset(fovOrigin.X, fovOrigin.Y)
		UI.FovCircle.Visible = CONFIG.MouseFOV and canCombat

		if not canCombat then
			STATE.LockedModel = nil
			STATE.LockedPos = nil
			forceReleaseFire()
			UI.Crosshair.Visible = false
			setInfoBarText(string.format("%s [S%d] | %s | %s\nPAUSED: %s", currentWeapon.Name, currentWeapon.Slot, ammoStr, abTag, guardReason))
			return
		end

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

		updateObstacleFilter(now)

		local targetModel = nil
		local targetPos = nil
		local targetDist = 0
		local targetHp = 0
		local minAnyDist = EXTRA.CachedMinAnyDist
		local nearCount = EXTRA.CachedNearCount

		if CONFIG.AutoHeadshot or CONFIG.AutoShoot or CONFIG.AutoUlti or CONFIG.AutoSkillQ or CONFIG.AutoGadget or CONFIG.AutoMelee then
			local needFullScan = (now - EXTRA.LastFullScan) >= CONFIG.FullScanInterval

			if not needFullScan and STATE.LockedModel then
				local fastPos, fastDist, fastHp = EXTRA.trackLockedTargetFast(STATE.LockedModel, fovOrigin, now)
				if fastPos then
					targetModel = STATE.LockedModel
					targetPos = fastPos
					targetDist = fastDist
					targetHp = fastHp
					EXTRA.CachedDist = fastDist
					EXTRA.CachedHp = fastHp
				else
					STATE.LockedModel = nil
					STATE.LockedPos = nil
					needFullScan = true
				end
			end

			if needFullScan then
				EXTRA.LastFullScan = now
				targetModel, targetPos, targetDist, targetHp, minAnyDist, nearCount = findBestCleanTarget(fovOrigin, now)
				EXTRA.CachedDist = targetDist
				EXTRA.CachedHp = targetHp
				EXTRA.CachedMinAnyDist = minAnyDist
				EXTRA.CachedNearCount = nearCount
			end
		end

		STATE.LockedModel = targetModel
		STATE.LockedPos = targetPos

		if targetPos then
			noTargetSince = 0
		else
			if noTargetSince == 0 then
				noTargetSince = now
			end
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

		if CONFIG.AutoMelee and minAnyDist < math.huge then
			EXTRA.tryTriggerMelee(now, minAnyDist)
		end
		if CONFIG.AutoSkillQ and liveSkillQ.Ready and (liveSkillQ.HealTrigger or targetPos) then
			tryTriggerSkillQ(now, targetDist, char)
		end
		if CONFIG.AutoUlti and liveUlti.Ready and targetPos then
			tryTriggerUlti(now, targetDist)
		end
		if CONFIG.AutoGadget and EXTRA.Gadget.Ready and targetPos then
			EXTRA.tryTriggerGadget(now, targetDist, targetHp, nearCount)
		end

		UI.Crosshair.Visible = CONFIG.AutoHeadshot
		local goalPos = CONFIG.MouseFOV and fovOrigin or center

		local isSwapping = (now < swapLockUntil)
		local fovModeTag = CONFIG.MouseFOV and ("F" .. CONFIG.MouseFOVRadius) or "360°"

		if targetPos and targetModel then
			local sp, onScreen = Camera:WorldToViewportPoint(targetPos)
			local hpTxt = formatShortHP(targetHp)
			local prefix = isBossModel(targetModel) and "BOSS" or "HEAD"
			if onScreen and sp.Z > 0 then
				goalPos = Vector2.new(
					math.clamp(sp.X, 16, vp.X - 16),
					math.clamp(sp.Y, 16, vp.Y - 16)
				)
				setLockTagText(string.format("%s • %s [%dm | %s HP]", prefix, targetModel.Name, math.floor(targetDist), hpTxt))
			else
				goalPos = center
				setLockTagText(string.format("360° %s • %s [%dm | %s HP]", prefix, targetModel.Name, math.floor(targetDist), hpTxt))
			end
			UI.CrossRingStroke.Color = Color3.fromRGB(255, 60, 60)
			UI.FovStroke.Color = Color3.fromRGB(255, 80, 80)

			local statusLine
			if isSwapping then
				statusLine = string.format("SWAPPING... | %s | %s", bgTag, hkTag)
			elseif isReloading then
				statusLine = string.format("RELOADING %s | %s | %s", ammoStr, bgTag, hkTag)
			else
				statusLine = string.format("LOCK: %s [%dm|%s] | %s", targetModel.Name, math.floor(targetDist), hpTxt, bgTag)
			end
			setInfoBarText(string.format("%s [S%d|%s] | %s | %s\n%s", currentWeapon.Name, currentWeapon.Slot, fovModeTag, ammoStr, abTag, statusLine))
		else
			UI.CrossRingStroke.Color = Color3.fromRGB(0, 255, 160)
			UI.FovStroke.Color = Color3.fromRGB(0, 235, 165)
			setLockTagText("")
			local statusLine
			if isSwapping then
				statusLine = string.format("SWAPPING... | %s | %s", bgTag, hkTag)
			elseif isReloading then
				statusLine = string.format("RELOADING %s | %s | %s", ammoStr, bgTag, hkTag)
			else
				statusLine = string.format("Wait (%d) | NR:%d | %s", #activeTargets, patchedWeaponCount, bgTag)
			end
			setInfoBarText(string.format("%s [S%d|%s] | %s | %s\n%s", currentWeapon.Name, currentWeapon.Slot, fovModeTag, ammoStr, abTag, statusLine))
		end

		currentCrossPos = currentCrossPos:Lerp(goalPos, CONFIG.CrosshairSmooth)
		UI.Crosshair.Position = UDim2.fromOffset(currentCrossPos.X, currentCrossPos.Y)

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

		applyAntiDriftIfIdle(char, now)
	end)
end))
