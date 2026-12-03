
--local stageBreaks = {"STAGEBREAK", "STAGEBREAK2", "STAGEBREAK3", "STAGEBREAK4"} 
local stageBreaks = {"STAGEBREAK", "STAGEBREAK2", "STAGEBREAK3",} 
-- Elige uno al azar al cargar la pantalla
local choice = stageBreaks[math.random(#stageBreaks)]

local t = Def.ActorFrame {
    -- Animación base de fondo
    --LoadActor("ScreenBreak/breakAni")..{};

    --  Carga el Video elegido al azar
    LoadActor(THEME:GetPathG("", "VIDEO/" .. choice .. ".mp4")) .. {
        InitCommand=function(self) self:FullScreen() end,
        OnCommand=function(self) self:play() end,
    };

    -- Carga el Audio con el MISMO nombre que el video elegido
    Def.Sound {
        OnCommand=function(self) self:queuecommand("Lot") end,
        LotCommand=function(self)
            local externalAnnouncerPath = getExternalAnnouncerPath();
            local pathSound = ""

            -- Intenta buscar el audio con el nombre aleatorio en el anunciador
            --if #externalAnnouncerPath > 0 then				
              --  pathSound = checkIfAnnouncerSoundExists(externalAnnouncerPath, choice);
            --end

            -- Si no existe en el anunciador o no hay anunciador, busca en Sounds del tema
            if #pathSound == 0 then
                -- Busca choice.ogg o choice.wav en la carpeta Sounds
                SOUND:PlayOnce(THEME:GetPathS("", choice));
            else
                SOUND:PlayOnce(pathSound);
            end
        end;
    };
};

return t;