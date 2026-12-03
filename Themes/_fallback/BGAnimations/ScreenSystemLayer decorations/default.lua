local BASE = THEME:GetPathB("", "ScreenSystemLayer decorations");
if string.sub(BASE, -1) == "/" then
	BASE = string.sub(BASE, 1, -2);
end;
if string.sub(BASE, -4) == ".lua" then
	BASE = string.match(BASE, "^(.*)/[^/]*$") or BASE;
end;

local t = Def.ActorFrame {};

t[#t + 1] = LoadActor("events");

local ENABLED_ONLINE = false;
if GAMESTATE.SaniNetFallbackOnTheme ~= nil then
	ENABLED_ONLINE = GAMESTATE:SaniNetFallbackOnTheme();
end;

local online = BASE .. "/online/default.lua";
if ENABLED_ONLINE and FILEMAN:DoesFileExist(online) then
	t[#t + 1] = LoadActor(online);
end;

return t;
