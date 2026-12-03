local t = Def.ActorFrame {
    -- 1. CARGAR EL VIDEO DESDE LA CARPETA VIDEO
    LoadActor( THEME:GetPathG("", "VIDEO/GAME_OVER.mp4") ) .. {
        InitCommand=function(self)
            self:Center():FullScreen() -- Centra y ajusta al tamaño de pantalla
        end;
        OnCommand=function(self)
            self:play() -- Asegura que el video inicie
        end;
    };

    -- 2. CARGAR EL AUDIO DESDE LA CARPETA SOUNDS
    LoadActor( THEME:GetPathS("", "GAME_OVER.mp3") ) .. {
        OnCommand=function(self)
            self:play() -- Reproduce el audio al cargar la pantalla
        end;
    };
};

return t;