Titles = Titles or {};
local Cfg = Titles;

--=============================== CONFIG ===============================
Cfg.SHOW_ALL_POPUPS    = false;  -- (el popup de TitleUnlock.lua ya muestra solo el ultimo)
Cfg.MAX_POPUPS         = 5;
Cfg.EVENT_MODE         = true;  -- false = en modo evento NO se dan titulos; true = tambien cuentan
Cfg.REQUIRE_FULL_MODE  = false;  -- true = solo contar logros si se eligio la cancion en Full Mode
Cfg.TitleOverrides     = Cfg.TitleOverrides or {

};
--======================================================================

local function trim(s)
	if type(s) ~= "string" then return ""; end;
	return (s:gsub("^%s+", ""):gsub("%s+$", ""));
end;

local function safe(s)
	return (tostring(s):gsub("[^%w%-_]", "_"));
end;

local function players()
	return { PLAYER_1, PLAYER_2 };
end;

local function hasProfile(pn)
	return GAMESTATE and PROFILEMAN
		and GAMESTATE:IsHumanPlayer(pn)
		and PROFILEMAN:IsPersistentProfile(pn);
end;


local function profileId(pn)
	if PROFILEMAN and PROFILEMAN.GetProfileDir then
		local slot = (pn == PLAYER_2) and "ProfileSlot_Player2" or "ProfileSlot_Player1";
		local ok, dir = pcall(function() return PROFILEMAN:GetProfileDir(slot); end);
		if ok and type(dir) == "string" and dir ~= "" then
			local id = dir:match("([^/\\]+)[/\\]*$");
			if id and id ~= "" then return safe(id); end;
		end;
	end;
	return "player_" .. ToEnumShortString(pn);
end;


local function store(pn)
	local p = PROFILEMAN and PROFILEMAN:GetProfile(pn) or nil;
	if p and p.GetUserTable then
		local ut = p:GetUserTable();
		if type(ut) == "table" then return ut; end;
	end;
	Cfg.Mem = Cfg.Mem or {};
	local id = profileId(pn);
	Cfg.Mem[id] = Cfg.Mem[id] or {};
	return Cfg.Mem[id];
end;

local function readSet(pn)
	local set = {};
	local raw = store(pn).PhoenixTitles;
	if type(raw) == "string" then
		for id in string.gmatch(raw, "(%d+)") do
			set[tonumber(id)] = true;
		end;
	end;
	return set;
end;

local function writeSet(pn, set)
	local ids = {};
	for id in pairs(set) do
		if type(id) == "number" then ids[#ids + 1] = id; end;
	end;
	table.sort(ids);
	store(pn).PhoenixTitles = table.concat(ids, ",");
end;

local function readEquipped(pn)
	return tonumber(store(pn).PhoenixEquipped);
end;

local function writeEquipped(pn, id)
	store(pn).PhoenixEquipped = id;
end;


local function tns(stats, name)
	if not stats or not stats.GetTapNoteScores then return 0; end;
	local ok, v = pcall(function() return stats:GetTapNoteScores(name); end);
	if ok then return tonumber(v) or 0; end;
	return 0;
end;

function TitleContext(pn)
	local profile = PROFILEMAN and PROFILEMAN:GetProfile(pn) or nil;
	local stats = nil;
	if STATSMAN and STATSMAN.GetCurStageStats then
		local st = STATSMAN:GetCurStageStats();
		if st and st.GetPlayerStageStats then stats = st:GetPlayerStageStats(pn); end;
	end;
	local song  = GAMESTATE and GAMESTATE:GetCurrentSong() or nil;
	local steps = GAMESTATE and GAMESTATE:GetCurrentSteps(pn) or nil;

	local score = 0;
	if stats and stats.GetPhoenixScore then score = stats:GetPhoenixScore(); end;

	local grade = (stats and stats.GetGrade) and stats:GetGrade() or "Grade_Failed";
	local tier = (type(TierToState) == "function") and TierToState(grade) or 7;

	local failed = false;
	if stats then
		if stats.GetFailedAux then
			failed = stats:GetFailedAux() and true or false;
		elseif stats.GetFailed then
			failed = stats:GetFailed() and true or false;
		end;
	end;

	local peakCombo = 0;
	if stats then
		if stats.MaxCombo then peakCombo = stats:MaxCombo();
		elseif stats.GetMaxCombo then peakCombo = stats:GetMaxCombo(); end;
	end;

	local ctx = {
		pn = pn, profile = profile, stats = stats, song = song, steps = steps,
		score = tonumber(score) or 0,
		grade = grade, tier = tier,
		failed = failed, passed = not failed,
		peakCombo = tonumber(peakCombo) or 0,
		misses = tns(stats, "TapNoteScore_Miss")
			+ tns(stats, "TapNoteScore_CheckpointMiss")
			+ tns(stats, "TapNoteScore_HitMine"),
		totalSongs = 0, caloriesK = 0, displayName = "", songPlays = 0,
		difficulty = (steps and steps.GetDifficulty) and steps:GetDifficulty() or "",
		meter = (steps and steps.GetMeter) and (tonumber(steps:GetMeter()) or 0) or 0,
		numPlayers = (GAMESTATE and GAMESTATE.GetNumPlayersEnabled) and GAMESTATE:GetNumPlayersEnabled() or 1,
	};
	local clearsCache = nil;
	ctx.clearsAt = function(meter)
		if not clearsCache then
			clearsCache = {};
			if profile and profile.GetAllRecords then
				local ok, records = pcall(function() return profile:GetAllRecords(); end);
				if ok and type(records) == "table" then
					for i = 1, #records do
						local rec = records[i];
						if rec and rec.meter and (rec.topValue or rec.score or 0) > 0 then
							local m = tonumber(rec.meter);
							if m then clearsCache[m] = (clearsCache[m] or 0) + 1; end;
						end;
					end;
				end;
			end;
		end;
		return clearsCache[meter] or 0;
	end;
	if profile then
		if profile.GetNumTotalSongsPlayed then ctx.totalSongs = profile:GetNumTotalSongsPlayed() or 0; end;
		if profile.GetTotalCaloriesBurned then ctx.caloriesK = (profile:GetTotalCaloriesBurned() or 0) / 1000; end;
		if profile.GetDisplayName then ctx.displayName = trim(profile:GetDisplayName()); end;
		if song and profile.GetSongNumTimesPlayed then ctx.songPlays = profile:GetSongNumTimesPlayed(song) or 0; end;
	end;
	return ctx;
end;

--------------------------------------------------------------------------
-- Definiciones
-- Los IDs son FIJOS (no cambian si agregas logros): no rompen guardados existentes.
-- cum = true -> logro acumulado: sale cuando el stat cruza el umbral en esta partida.
--------------------------------------------------------------------------
local function buildDefs()
	local list, used = {}, {};
	local function add(id, name, check, forceCum)
		if used[id] then
			Trace("[Titles] ID duplicado: " .. tostring(id) .. " (" .. tostring(name) .. ")");
			return;
		end;
		used[id] = true;
		list[#list + 1] = {
			id = id, name = name, check = check,
			title = Cfg.TitleOverrides[id] or name,
			cum = forceCum or (id <= 20) or (id >= 49 and id <= 58) or (id >= 72 and id <= 91),
		};
	end;

	-- 1-10: canciones totales
	for i, n in ipairs({ 1, 3, 5, 10, 15, 25, 40, 60, 80, 100 }) do
		add(i, "Songs Played   " .. n, function(c) return c.totalSongs >= n; end);
	end;
	-- 11-20: calorias (kcal/1000)
	for i, n in ipairs({ 1, 5, 10, 25, 50, 100, 200, 350, 500, 750 }) do
		add(10 + i, "Calorie total " .. n .. "k", function(c) return c.caloriesK >= n; end);
	end;
	-- 21-30: score
	local scoreTargets = {
		{ 500000, "Poor Score" }, { 550000, "sad rhythm" }, { 600000, "Stage Presence" },
		{ 750000, "Rough Game" }, { 850000, "Nice try" }, { 900000, "Marvelous Game" },
		{ 950000, "Master Class" }, { 980000, "SuperB Play" }, { 990000, "Ultimate Game" },
		{ 995000, "Perfect Play" },
	};
	for i, row in ipairs(scoreTargets) do
		add(20 + i, row[2], function(c) return c.passed and c.score >= row[1]; end);
	end;
	-- 31-37: Grade Hunter
	local gradeNames = { "SSS", "SS", "S", "A", "B", "C", "D" };
	for tier = 0, 6 do
		add(31 + tier, "Grade " .. gradeNames[tier + 1] .. " Hunter",
			function(c) return c.passed and c.tier <= tier; end);
	end;
	-- 38-48: combo
	local comboTargets = { 25, 50, 100, 200, 350, 500, 750, 1000, 1500, 2000, 3000 };
	for i, n in ipairs(comboTargets) do
		add(37 + i, "Max Combo  " .. n, function(c) return c.passed and c.peakCombo >= n; end);
	end;
	-- 49-58: veces jugada la cancion actual
	for i, n in ipairs({ 2, 5, 10, 20, 30, 50, 75, 100, 150, 200 }) do
		add(48 + i, "Encore x" .. n, function(c) return c.songPlays >= n; end);
	end;
	-- 59-63: nivel (meter)
	local levelTitles = {
		{ 10, "Intermediate Player" },
		{ 15, "Advanced Player" },
		{ 20, "Expert Player" },
		{ 22, "Elite Player" },
		{ 24, "Master" },
	};
	for i, row in ipairs(levelTitles) do
		add(58 + i, row[2], function(c) return c.passed and c.meter >= row[1]; end);
	end;
	-- 64-66: especiales
	add(64, "No Miss Spirit", function(c) return c.passed and c.misses == 0 and c.score >= 990000; end);
	add(65, "Survivor Clear", function(c) return c.passed and c.misses == 1 and c.score >= 990000; end);
	add(66, "Double No Miss", function(c) return c.passed and c.misses == 0 and c.numPlayers >= 2; end);
	-- 67-71 y 201: clears acumulados por nivel (IDs fijos)
	-- Cada fila: { id, nivel, cantidad de charts con clear, "Nombre" }
	local clearTitles = {
		{ 67,  10, 10, "Beginner" },               -- 10 charts de Lv.10
		{ 68,  15, 20, "Intermediate Player" },    -- 20 charts de Lv.15
		{ 69,  18, 25, "Advanced Player" },        -- 25 charts de Lv.18
		{ 70,  20, 40, "Expert Player" },          -- 40 charts de Lv.20
		{ 71,  25, 1,  "Master Player" },          -- 1 chart de Lv.25
		{ 201, 30, 1,  "Xsanity Player Max" },   -- 1 chart de Lv.30
	};
	for _, row in ipairs(clearTitles) do
		add(row[1], row[4], function(c) return c.clearsAt(row[2]) >= row[3]; end);
	end;
	-- 72-91: (canciones totales 110..300)
	for i = 0, 19 do
		local n = 110 + i * 10;
		add(72 + i, "Veteran  " .. n .. " Plays", function(c) return c.totalSongs >= n; end);
	end;
	-- 92-100: (310..390 canciones y partida aprobada)
	for i = 0, 8 do
		local n = 310 + i * 10;
		add(92 + i, "Crazy Play  " .. n, function(c) return c.passed and c.totalSongs >= n; end);
	end;
	--101 en adelante Condiciones por chart
	local customSongAch = {
		-- Twist
		{ 101, "Twist Lv. 1", "Street show down", "single", 15 },
		{ 102, "Twist Lv. 2", "Final Audition 3", "single", 16 },
		{ 103, "Twist Lv. 3", "U Got Me Rocking", "single", 17 },
		{ 104, "Twist Lv. 4", "Final Audition", "double", 18 },
		{ 105, "Twist Lv. 5", "Super Fantasy", "single", 19 },
		{ 106, "Twist Lv. 6", "Witch Doctor #1", "double", 20 },
		{ 107, "Twist Lv. 7", "Love is a Danger Zone", "double", 21 },
		{ 108, "Twist Lv. 8", "Love is a Danger Zone pt. 2", "single", 22 },
		{ 109, "Twist Lv. 9", "Love is a Danger Zone (Cranky Mix)", "double", 23 },
		{ 110, "Twist Lv. 10", "Bee", "double", 24 },
		-- Run
		{ 111, "Run Lv. 1", "Final Audition", "double", 15 },
		{ 112, "Run Lv. 2", "Super Fantasy", "single", 16 },
		{ 113, "Run Lv. 3", "Pavane", "single", 17 },
		{ 114, "Run Lv. 4", "Gothique Resonance", "single", 18 },
		{ 115, "Run Lv. 5", "Napalm", "single", 19 },
		{ 116, "Run Lv. 6", "Bee", "double", 20 },
		{ 117, "Run Lv. 7", "Sarabande", "double", 21 },
		{ 118, "Run Lv. 8", "Just Hold On (To All Fighters)", "double", 22 },
		{ 119, "Run Lv. 9", "Final Audition Ep. 2-X", "single", 23 },
		{ 120, "Run Lv. 10", "Yog-Sothoth", "double", 24 },
		-- Drill
		{ 121, "Drill Lv. 1", "Vook", "single", 15 },
		{ 122, "Drill Lv. 2", "Solitary 1.5", "single", 16 },
		{ 123, "Drill Lv. 3", "Gun Rock", "single", 17 },
		{ 124, "Drill Lv. 4", "Moonlight", "single", 18 },
		{ 125, "Drill Lv. 5", "Vacuum", "single", 19 },
		{ 126, "Drill Lv. 6", "Overblow", "single", 20 },
		{ 127, "Drill Lv. 7", "Sorceress Elise", "single", 21 },
		{ 128, "Drill Lv. 8", "Rock the house", "double", 22 },
		{ 129, "Drill Lv. 9", "Witch Doctor", "double", 23 },
		{ 130, "Drill Lv. 10", "WI-EX-DOC-VA", "double", 24 },
		-- Gimmick
		{ 131, "Gimmick Lv. 1", "Yeo rae a", "single", 13 },
		{ 132, "Gimmick Lv. 2", "Bad Apple!! feat. Nomico", "single", 15 },
		{ 133, "Gimmick Lv. 3", "LOVE SCENARIO", "single", 17 },
		{ 134, "Gimmick Lv. 4", "Come to Me", "single", 17 },
		{ 135, "Gimmick Lv. 5", "Rock the house - SHORT CUT -", "single", 18 },
		{ 136, "Gimmick Lv. 6", "Miss's Story", "single", 19 },
		{ 137, "Gimmick Lv. 7", "Nakakapagpabagabag", "single", 19 },
		{ 138, "Gimmick Lv. 8", "Twist of Fate (feat. Ruriling)", "single", 19 },
		{ 139, "Gimmick Lv. 9", "Everybody Got 2 Know", "single", 19 },
		{ 140, "Gimmick Lv. 10", "8 6", "single", 20 },
		-- Half
		{ 141, "Half Lv. 1", "Trashy Innocence", "double", 16 },
		{ 142, "Half Lv. 2", "Butterfly", "double", 17 },
		{ 143, "Half Lv. 3", "Shub Niggurath", "double", 18 },
		{ 144, "Half Lv. 4", "Super Fantasy", "double", 18 },
		{ 145, "Half Lv. 5", "Phantom", "double", 19 },
		{ 146, "Half Lv. 6", "Utsushiyo No Kaze feat. Kana", "double", 20 },
		{ 147, "Half Lv. 7", "Witch Doctor #1", "double", 21 },
		{ 148, "Half Lv. 8", "Bad Apple!! feat. Nomico - FULL SONG -", "double", 22 },
		{ 149, "Half Lv. 9", "Love is a Danger Zone (try To B.P.M.)", "double", 23 },
		{ 150, "Half Lv. 10", "Imprinting", "double", 24 },
		--songs specific
		{ 151, "OOOOOOOOOOOAAAAEAAIAU", "BRAIN POWER", "single", 22 },
		{ 152, "God Mode", "God Mode 2.0 feat. Skizzo", "single", 21 },
		{ 153, "Doomsday Survivor", "Harmagedon", "single", 22 },
		{ 154, "Crossing Delta", "Crossing Delta", "single", 20 },
		{ 155, "Glory of Revenge", "GLORIA", "single", 23 },
		{ 156, "Glory of Revenge", "GLORIA", "double", 25 },
		{ 157, "Star-Crossed", "Repentance", "single", 23 },
		{ 158, "Star-Crossed", "Repentance", "double", 26 },
		{ 159, "Tap Dancer", "Papasito (feat. KuTiNA) - FULL SONG -", "double", 26 },
		{ 160, "Human Metronome", "Tales of Pumpnia", "single", 20 },
		{ 161, "Human Metronome", "Tales of Pumpnia", "double", 21 },
		{ 162, "Yes I´m the ChipiChapa", "Chipi chipi chapa chapa", "single", 21 },
		{ 163, "Longs King", "Pumptris Quattro", "single", 17 },
		{ 164, "Longs King", "Pumptris Quattro", "single", 18 },
		{ 165, "XX Boss Breaker", "Ultimatum", "single", 25 },
		{ 166, "Phoenix Boss Breaker", "1948", "single", 26 },
		{ 167, "Stops Master", "STAGER", "single", 19 },
		{ 168, "Cheater", "Achluoias", "single", 24 },
		{ 169, "Cheater", "Achluoias", "double", 26},

	};
	local function normTxt(s) return string.lower(trim(s or "")); end;
	for _, row in ipairs(customSongAch) do
		local id, name, songTitle, stype, meter = row[1], row[2], row[3], row[4], row[5];
		local want = normTxt(songTitle);
		add(id, name, function(c)
			if not c.passed or not c.song or not c.steps then return false; end;
			if c.meter ~= meter then return false; end;
			local main = normTxt(c.song:GetDisplayMainTitle());
			local full = main;
			if c.song.GetDisplayFullTitle then full = normTxt(c.song:GetDisplayFullTitle()); end;
			if main ~= want and full ~= want then return false; end;
			local st = string.lower(tostring(c.steps:GetStepsType() or ""));
			return st == stype or st:sub(-(#stype + 1)) == ("_" .. stype);
		end);
	end;
	-- 240-299: Clear de TODOS los charts de una canción.
	local allClearSongs = {
		{ 240, "NYOTERS Follower", "NYOTERS Rhythm Squad Theme Song" },
		{ 241, "Friki Master", "Beethoven Virus" },
		{ 242, "Long live the USSR", "Turkey March" },
	};

	local function songFullyCleared(c, song)
		local all = song:GetAllSteps();
		if not all or #all == 0 then return false; end;
		local cs = c.steps;
		for _, st in ipairs(all) do
			local cleared = (st == cs) or (
				st:GetStepsType() == cs:GetStepsType()
				and st:GetDifficulty() == cs:GetDifficulty()
				and st:GetMeter() == cs:GetMeter()
				and st:GetDescription() == cs:GetDescription()
			);
			if not cleared and c.profile then
				if c.profile.HasPassedSteps then
					local ok, v = pcall(function() return c.profile:HasPassedSteps(song, st); end);
					if ok and v then cleared = true; end;
				end;
				if not cleared and c.profile.GetHighScoreList then
					local ok, list = pcall(function() return c.profile:GetHighScoreList(song, st); end);
					if ok and list and list.GetHighScores then
						local ok2, hs = pcall(function() return list:GetHighScores(); end);
						if ok2 and type(hs) == "table" then
							for _, h in ipairs(hs) do
								if h.GetGrade and h:GetGrade() ~= "Grade_Failed" then
									cleared = true; break;
								end;
							end;
						end;
					end;
				end;
			end;
			if not cleared then return false; end;
		end;
		return true;
	end;

	for _, row in ipairs(allClearSongs) do
		local id, name, songTitle = row[1], row[2], row[3];
		local want = normTxt(songTitle);
		add(id, name, function(c)
			if not c.passed or not c.song or not c.steps then return false; end;
			local main = normTxt(c.song:GetDisplayMainTitle());
			local full = main;
			if c.song.GetDisplayFullTitle then full = normTxt(c.song:GetDisplayFullTitle()); end;
			if main ~= want and full ~= want then return false; end;
			return songFullyCleared(c, c.song);
		end);
	end;
	-- Titulos que exigen tener otros titulos: { id, "Nombre", { ids requeridos } }
	-- Usa un ID MAYOR que todos los requeridos: se gana en la misma partida en que se cumple el ultimo.
	-- Evita los rangos 1-20, 49-58 y 72-91 (se tratan como acumulados).
	local function seq(a, b)
		local t = {};
		for i = a, b do t[#t + 1] = i; end;
		return t;
	end;
	local metaTitles = {
		{ 300, "[Twist] Expert",   seq(101, 110) },
		{ 301, "[Run] Expert",     seq(111, 120) },
		{ 302, "[Drill] Expert",   seq(121, 130) },
		{ 303, "[Gimmick] Expert", seq(131, 140) },
		{ 304, "[Half] Expert",    seq(141, 150) },
		{ 305, "Specialist",       seq(101, 150) },
	};
	for _, row in ipairs(metaTitles) do
		local need = row[3];
		add(row[1], row[2], function(c)
			if not c.has then return false; end;
			for _, req in ipairs(need) do
				if not c.has(req) then return false; end;
			end;
			return true;
		end);
	end;

	table.sort(list, function(a, b) return a.id < b.id; end);
	return list;
end;

Cfg.Defs = buildDefs();

local function defById(id)
	for _, d in ipairs(Cfg.Defs) do
		if d.id == id then return d; end;
	end;
	return nil;
end;

--------------------------------------------------------------------------
-- Titulos
--------------------------------------------------------------------------
function TitleGetUnlocked(pn)
	local out = {};
	if not hasProfile(pn) then return out; end;
	local set = readSet(pn);
	for _, d in ipairs(Cfg.Defs) do
		if set[d.id] then out[#out + 1] = { id = d.id, title = d.title }; end;
	end;
	return out;
end;

function TitleGetEquipped(pn)
	if not hasProfile(pn) then return nil; end;
	local set = readSet(pn);
	local id = readEquipped(pn);
	if id and set[id] and defById(id) then
		return id, defById(id).title;
	end;
	local best = nil;
	for _, d in ipairs(Cfg.Defs) do
		if set[d.id] then best = d; end;
	end;
	if best then return best.id, best.title; end;
	return nil;
end;

function TitleGetText(pn)
	local _, text = TitleGetEquipped(pn);
	return text or "";
end;

function TitleSetEquipped(pn, id)
	if not hasProfile(pn) or type(id) ~= "number" then return false; end;
	if not defById(id) then return false; end;
	if not readSet(pn)[id] then return false; end;
	writeEquipped(pn, id);
	return true;
end;

--------------------------------------------------------------------------
-- Comprobacion de logros nuevos
--------------------------------------------------------------------------
Cfg.Snapshot = Cfg.Snapshot or nil;

local function isEvent()
	return (GAMESTATE and GAMESTATE.IsEventMode and GAMESTATE:IsEventMode()) and true or false;
end;

-- Snapshot al ENTRAR al gameplay
function TitleTakeSnapshot()
	local snap = { event = isEvent(), before = {} };
	for _, pn in ipairs(players()) do
		if hasProfile(pn) then
			local c = TitleContext(pn);
			snap.before[pn] = {
				totalSongs = c.totalSongs,
				caloriesK  = c.caloriesK,
				songPlays  = c.songPlays,
			};
		end;
	end;
	Cfg.Snapshot = snap;
end;

function TitleCollect()
	local newUnlocks = {};
	-- La comprobacion se consume una sola vez por partida
	local snap = Cfg.Snapshot;
	Cfg.Snapshot = nil;
	if not snap then
		snap = { event = isEvent() };
	end;
	if snap.event and not Cfg.EVENT_MODE then
		return newUnlocks;
	end;
	if Cfg.REQUIRE_FULL_MODE and not TitleIsFullMode() then
		return newUnlocks;
	end;

	for _, pn in ipairs(players()) do
		if hasProfile(pn) then
			local ctx = TitleContext(pn);
			local b = snap.before and snap.before[pn] or nil;
			local seen = readSet(pn);
			-- Para titulos que exigen otros titulos: c.has(id)
			-- true si ya lo tiene, o si se gano antes en esta misma partida
			ctx.has = function(id) return seen[id] == true; end;
			local mine = {};

			for _, ach in ipairs(Cfg.Defs) do
				local ok, met = pcall(ach.check, ctx);
				if ok and met then
					local isNew;
					if ach.cum and b then
						-- Acumulados: nuevo solo si ANTES de la partida no se cumplia
						local cb = {};
						for k, v in pairs(ctx) do cb[k] = v; end;
						cb.totalSongs = b.totalSongs;
						cb.caloriesK  = b.caloriesK;
						cb.songPlays  = b.songPlays;
						local okb, metb = pcall(ach.check, cb);
						isNew = not (okb and metb);
					else
						-- Por partida: nuevo solo si no estaba registrado
						isNew = not seen[ach.id];
					end;
					if isNew then
						seen[ach.id] = true;
						mine[#mine + 1] = {
							pn = pn, id = ach.id,
							name = ach.name or ("Achievement " .. ach.id),
							title = ach.title or ach.name,
							equipped = false,
						};
					end;
				end;
			end;

			if #mine > 0 then
				writeSet(pn, seen);
				local last = mine[#mine];
				last.equipped = true;
				writeEquipped(pn, last.id);
				for _, m in ipairs(mine) do newUnlocks[#newUnlocks + 1] = m; end;
			end;
		end;
	end;
	return newUnlocks;
end;

--------------------------------------------------------------------------
-- Full Mode (si se requiere)
--------------------------------------------------------------------------
function TitleSetFullMode(enabled)
	GameplayParams = GameplayParams or {};
	GameplayParams.TitleFullMode = (enabled == true);
	if GAMESTATE and GAMESTATE.Env then
		GAMESTATE:Env()["TitleFullMode"] = enabled and "1" or "0";
	end;
end;

function TitleIsFullMode()
	if GameplayParams and GameplayParams.TitleFullMode == true then return true; end;
	if GAMESTATE and GAMESTATE.Env then
		return GAMESTATE:Env()["TitleFullMode"] == "1";
	end;
	return false;
end;
