-- Definimos la lista de nombres de archivos (sin la extensión, esto es importante porque si no creashea el pedo)
local videos = {"NST0", "NST2", "NST3", "NST1"}
-- Elegimos uno al azar
local elegido = videos[math.random(#videos)]

local t = Def.ActorFrame {};

-- Cargamos el Video
t[#t+1] = Def.Sprite {
    Texture=elegido .. ".mp4"; -- Asegúrate que la extensión coincida (mp4, avi, therian, etc)
    InitCommand=function(self)
        self:Center():SetSize(SCREEN_WIDTH, SCREEN_HEIGHT)
    end;
};

-- Capa de Audio Fijo (siempre se reproducirá este archivo)
t[#t+1] = LoadActor("NST.mp3") .. { -- Cambia "nst.mp3" por el nombre de tu archivo y asegurate de que la extension coincida
    OnCommand=function(self)
        self:play()
    end;
};

return t;