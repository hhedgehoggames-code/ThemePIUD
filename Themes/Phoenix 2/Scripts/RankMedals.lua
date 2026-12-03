
local LEVELS_PER_MEDAL = 3;
local MEDALS_PER_RANK  = 5;
local MAX_RANK         = 7;

function GetRankMedal(level)
	level = tonumber(level) or 0;

	if level <= 0 then
		return nil, nil;
	end;

	local levelsPerRank = LEVELS_PER_MEDAL * MEDALS_PER_RANK;

	local rank = math.floor((level - 1) / levelsPerRank) + 1;
	local rankLevel = math.floor(((level - 1) % levelsPerRank) / LEVELS_PER_MEDAL) + 1;

	if rank > MAX_RANK then
		rank = MAX_RANK;
		rankLevel = MEDALS_PER_RANK;
	end;

	return rank, rankLevel;
end;

function GetRankMedalPath(level)
	local rank, rankLevel = GetRankMedal(level);

	if not rank or not rankLevel then
		return nil;
	end;

	local path = THEME:GetPathG("", string.format("profiles/ranks/Rank_%d_%d.png", rank, rankLevel));

	if FILEMAN:DoesFileExist(path) then
		return path;
	end;

	return nil;
end;


RankMedalSnapshot = RankMedalSnapshot or {};

function RankMedalTakeSnapshot()
	for _, pn in ipairs({PLAYER_1, PLAYER_2}) do
		RankMedalSnapshot[pn] = nil;

		if GAMESTATE:IsHumanPlayer(pn) and PROFILEMAN:IsPersistentProfile(pn) then
			local prof = PROFILEMAN:GetProfile(pn);
			if prof then
				RankMedalSnapshot[pn] = tonumber(prof:GetUserLevel()) or 0;
			end;
		end;
	end;
end;

function RankMedalGetChange(pn)
	local before = RankMedalSnapshot[pn];
	if not before then
		return nil;
	end;

	if not (GAMESTATE:IsHumanPlayer(pn) and PROFILEMAN:IsPersistentProfile(pn)) then
		return nil;
	end;

	local prof = PROFILEMAN:GetProfile(pn);
	if not prof then
		return nil;
	end;

	local after = tonumber(prof:GetUserLevel()) or 0;
	if after <= before then
		return nil;
	end;

	local oldRank, oldLv = GetRankMedal(before);
	local newRank, newLv = GetRankMedal(after);

	return {
		before       = before,
		after        = after,
		oldRank      = oldRank,
		newRank      = newRank,
		medalChanged = (oldRank ~= newRank) or (oldLv ~= newLv),
		rankUp       = (oldRank ~= newRank),
	};
end;
