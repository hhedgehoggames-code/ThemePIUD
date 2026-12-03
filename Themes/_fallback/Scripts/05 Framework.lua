-- 05 Framework.lua
-- XSanity Theme Framework
-- Carga despues de alias, Actor, Utilities.
-- No duplica lo que ya existe en 01-04.

---------------------------------------------------------------------------
-- PATH SHORTCUTS
---------------------------------------------------------------------------

function G(path)  return THEME:GetPathG("", path) end
function S(path)  return THEME:GetPathS("", path) end
function F(name)  return THEME:GetPathF("", name) end
function B(path)  return THEME:GetPathB("", path) end

---------------------------------------------------------------------------
-- GAMESTATE HELPERS  (GS.*)
---------------------------------------------------------------------------

GS = {
    Mode         = function()    return GAMESTATE:GetGameMode() end,
    IsBasic      = function()    return GAMESTATE:GetGameMode() == "Basic" end,
	IsRank       = function()    return GAMESTATE:GetGameMode() == "Rank" end,
	IsFull       = function()    return GAMESTATE:GetGameMode() == "Full" end,
	IsQuest      = function()    return GAMESTATE:GetGameMode() == "Quest" end,
    IsWorldMax   = function()    return GAMESTATE:GetGameMode() == "WorldMax" end,
    IsInfinity   = function()    return GAMESTATE:GetGameMode() == "Infinity" end,
    IsQuestWorld = function()    return GAMESTATE:GetGameMode() == "QuestWorld" end,
    IsDouble     = function()    return GAMESTATE:GetCurrentStyle():GetStyleType() == "StyleType_OnePlayerTwoSides" end,
    Is2P         = function()    return GAMESTATE:GetNumPlayersEnabled() == 2 end,
    P1           = function()    return GAMESTATE:IsHumanPlayer(PLAYER_1) end,
    P2           = function()    return GAMESTATE:IsHumanPlayer(PLAYER_2) end,
    Master       = function()    return GAMESTATE:GetMasterPlayerNumber() end,
    Song         = function()    return GAMESTATE:GetCurrentSong() end,
    Steps        = function(pn)  return GAMESTATE:GetCurrentSteps(pn) end,
    Profile      = function(pn)  return PROFILEMAN:GetProfile(pn) end,
    IsEvent      = function()    return GAMESTATE:IsEventMode() end,
    Stage        = function()    return GAMESTATE:GetCurrentStageIndex() + 1 end,
    HasProfile   = function(pn)  return PROFILEMAN:IsPersistentProfile(pn) end,
}

---------------------------------------------------------------------------
-- MODE ROUTER
-- Ejecuta el handler que coincide con el modo actual.
--
-- Uso:
--   OnMode {
--       Basic    = function() ... end,
--       WorldMax = function() ... end,
--       default  = function() ... end,
--   }
---------------------------------------------------------------------------

function OnMode(t)
    local fn = t[GAMESTATE:GetGameMode()] or t.default
    if type(fn) == "function" then fn() end
end

---------------------------------------------------------------------------
-- COMANDOS PRE-ARMADOS  (CMD.*)
---------------------------------------------------------------------------

CMD = {
    Hide        = cmd(finishtweening;visible,false),
    Show        = cmd(finishtweening;visible,true),
    FadeOut     = cmd(finishtweening;diffusealpha,0),
    FadeIn      = cmd(finishtweening;diffusealpha,1),
    Stop        = cmd(finishtweening),
    Refresh     = cmd(finishtweening;queuecommand,"Refresh"),
    PlayOn      = cmd(finishtweening;playcommand,"On"),
    GameMode    = cmd(finishtweening;playcommand,"GameMode"),
    SpriteOff   = cmd(animate,false;setstate,0),
}

---------------------------------------------------------------------------
-- TRANSICIONES EN ACTOR  (metodos adicionales)
-- Complementan los que ya existen en 02 Actor.lua
---------------------------------------------------------------------------

function Actor:FadeIn(duration)
    self:linear(duration or 0.2):diffusealpha(1)
    return self
end

function Actor:FadeOut(duration)
    self:linear(duration or 0.2):diffusealpha(0)
    return self
end

function Actor:SlideTo(x, y, duration)
    self:linear(duration or 0.2):xy(x, y)
    return self
end

function Actor:ZoomTo(target, duration)
    self:linear(duration or 0.2):zoom(target or 1)
    return self
end

function Actor:GlowLoop(c1, c2, period)
    self:glowshift()
    self:effectcolor1(c1 or color("1,1,1,0"))
    self:effectcolor2(c2 or color("1,1,1,0.25"))
    self:effectperiod(period or 1.5)
    return self
end

function Actor:ShowFor(pn)
    self:visible(GAMESTATE:IsHumanPlayer(pn))
    return self
end

function Actor:ShowIf(condition)
    self:visible(condition == true)
    return self
end

function Actor:Toggle()
    self:visible(not self:GetVisible())
    return self
end

---------------------------------------------------------------------------
-- HELPERS DE ITERACION POR JUGADOR
-- Uso: ForPlayers(function(pn, p) ... end)
--   pn = PLAYER_1 / PLAYER_2
--   p  = -1 / 1  (convencion usada en los temas)
---------------------------------------------------------------------------

local PLAYER_ARRAY = { PLAYER_1, PLAYER_2 }
local PLAYER_SIDE  = { [PLAYER_1] = -1, [PLAYER_2] = 1 }

function ForPlayers(fn)
    for _, pn in ipairs(PLAYER_ARRAY) do
        if GAMESTATE:IsHumanPlayer(pn) then
            fn(pn, PLAYER_SIDE[pn])
        end
    end
end

function ForAllPlayers(fn)
    for _, pn in ipairs(PLAYER_ARRAY) do
        fn(pn, PLAYER_SIDE[pn])
    end
end

---------------------------------------------------------------------------
-- MISC HELPERS
---------------------------------------------------------------------------

function MSG(name, params) MESSAGEMAN:Broadcast(name, params) end

function StageText() return string.format("%02i", GS.Stage()) end

GS.IsTrainChannel = function() return GAMESTATE:GetMusicTrainChannel() ~= nil or GAMESTATE:GetProgressiveChannel() ~= nil end
GS.IsRandomChaneel   = function() return GAMESTATE:GetRandomTrainChannel() ~= nil end
GS.IsQuestZoneChannel    = function() return GAMESTATE:GetQuestZoneChannel() end

---------------------------------------------------------------------------
-- ACCESO A DATOS DE CANCION  (devuelven nil si no hay cancion)
---------------------------------------------------------------------------

GS.Title  = function() local s = GAMESTATE:GetCurrentSong(); return s and s:GetDisplayMainTitle() or "" end
GS.Artist = function() local s = GAMESTATE:GetCurrentSong(); return s and s:GetDisplayArtist()    or "" end
GS.Group  = function() local s = GAMESTATE:GetCurrentSong(); return s and s:GetGroupName()        or "" end
GS.Banner = function() local s = GAMESTATE:GetCurrentSong(); return s and s:GetBannerPath()       or nil end
GS.SongDir= function() local s = GAMESTATE:GetCurrentSong(); return s and s:GetSongDir()          or nil end

---------------------------------------------------------------------------
-- ACCESO A STEPS / DIFICULTAD  (pn = jugador)
---------------------------------------------------------------------------

GS.Meter      = function(pn) local s = GAMESTATE:GetCurrentSteps(pn); return s and s:GetMeter()      or 0 end
GS.Difficulty = function(pn) local s = GAMESTATE:GetCurrentSteps(pn); return s and s:GetDifficulty() or nil end
GS.StepsType  = function(pn) local s = GAMESTATE:GetCurrentSteps(pn); return s and s:GetStepsType()  or nil end

---------------------------------------------------------------------------
-- STATS DE ETAPA  (reemplaza el patron de 2 lineas repetido 150+ veces)
--   local st = Stats(pn)
--   st:GetScore()  st:GetGrade()  st:GetPercentDancePoints()
---------------------------------------------------------------------------

function Stats(pn)
    return STATSMAN:GetCurStageStats():GetPlayerStageStats(pn)
end

function Tally(st, window)
    return st:GetTapNoteScores("TapNoteScore_" .. window)
end

---------------------------------------------------------------------------
-- HELPERS DE PANTALLA
---------------------------------------------------------------------------

function TopScreen()           return SCREENMAN:GetTopScreen() end
function ScreenChild(name)     local s = SCREENMAN:GetTopScreen(); return s and s:GetChild(name) or nil end

---------------------------------------------------------------------------
-- FORMATO DE TEXTO  (autosuficientes, no dependen de otros scripts)
---------------------------------------------------------------------------

function Commafy(n)
    local s = tostring(math.floor(tonumber(n) or 0))
    return s:reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", "")
end

function Pad(num, width, char)
    num = tostring(num)
    return string.rep(char or "0", math.max(0, (width or 2) - #num)) .. num
end

function MMSS(seconds)
    seconds = math.floor(tonumber(seconds) or 0)
    return string.format("%02d:%02d", math.floor(seconds / 60), seconds % 60)
end

---------------------------------------------------------------------------
-- CARGA DE BANNER CON FALLBACK
---------------------------------------------------------------------------

function LoadSongBanner(sprite, song, fallback)
    if song and song:GetBannerPath() then
        sprite:LoadFromCachedBanner(song:GetBannerPath())
    elseif fallback then
        sprite:LoadFromCachedBanner(fallback)
    end
    return sprite
end

---------------------------------------------------------------------------
-- ACTOR BUILDER  (tabla con hijos)
-- Alternativa limpia a t[#t+1] = ...
--
-- Uso:
--   local t = Frame {
--       Sprite { ... },
--       Label  { ... },
--   }
--   return t
---------------------------------------------------------------------------

function Frame(children)
    local t = Def.ActorFrame {}
    for _, child in ipairs(children) do
        t[#t + 1] = child
    end
    return t
end

function Graphic(path)
    return function(props)
        local actor = Def.Sprite(props or {})
        local base_init = actor.InitCommand
        local base_on   = actor.OnCommand

        actor.InitCommand = function(self)
            self:Load(G(path))
            if base_init then base_init(self) end
        end

        if props and props.fadeIn then
            local dur = props.fadeIn
            actor.OnCommand = function(self)
                self:diffusealpha(0)
                if base_on then base_on(self) end
                self:linear(dur):diffusealpha(1)
            end
        end

        if props and props.fadeOut then
            local dur = props.fadeOut
            actor.OffCommand = function(self)
                self:finishtweening():linear(dur):diffusealpha(0)
            end
        end

        return actor
    end
end

function Label(name, font)
    return function(props)
        local actor = Def.BitmapText(props or {})
        actor.File = actor.File or F(font or "_mainfont")
        actor.Name = name
        return actor
    end
end
