local day = DayOfMonth();
local month = MonthOfYear();

-- month  (January is 0)
--Trace("Day ".. day .. "- Month " .. month)

local bHalloween = (month == 9 and day >= 25) or (month == 10 and day <= 2);
local bXmas = (month == 11 and day >= 20) and (month == 11 and day <= 26);
local bNewYear = (month == 11 and day >= 30) or (month == 0 and day <= 2);

local bFools = (month == 3 and day >= 1);

--Trace(bHalloween and "This is Halloween" or "No")
local t = Def.ActorFrame { };

if bHalloween then
	t[#t + 1] = LoadActor("halloween");
end;

if bXmas then
	t[#t + 1] = LoadActor("xmas");
end;

if bNewYear then
	t[#t + 1] = LoadActor("newyear");
end;

if bFools then
	t[#t + 1] = LoadActor("fools");
end;

t[#t + 1] = LoadActor("country");

return t;
