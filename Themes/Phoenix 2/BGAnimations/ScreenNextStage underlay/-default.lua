local videos = {"NST0", "NST2", "NST3", "NST1", "NST4"}
local elegido = videos[math.random(#videos)]
-- AJUSTA ESTO: Pon aquí el tiempo exacto en segundos que dura tu video/audio
local duracion = 5.0 

local t = Def.ActorFrame {
    OnCommand=function(self)
        -- Ajusta a la duración real de tu video
        self:sleep(5):queuecommand("Finish")
    end,
    FinishCommand=function(self)
        -- 1. Ocultamos todo para liberar memoria visual rápido
        self:visible(false)
        -- 2. Forzamos el cambio
        SCREENMAN:GetTopScreen():StartTransitioningScreen("SM_GoToNextScreen")
    end,
}

-- Video
t[#t+1] = Def.Sprite {
    Texture=elegido .. ".mp4";
    InitCommand=function(self)
        self:Center():SetSize(SCREEN_WIDTH, SCREEN_HEIGHT)
    end;
};

-- Audio
t[#t+1] = LoadActor("NST.mp3") .. {
    OnCommand=cmd(play);
};

return t;