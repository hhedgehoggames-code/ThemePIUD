local t = Def.ActorFrame {};

t[#t+1] = Def.Quad {
	InitCommand=cmd(x,SCREEN_CENTER_X;y,SCREEN_CENTER_Y;zoomto,SCREEN_WIDTH,SCREEN_HEIGHT;diffuse,0,0,0,.5);
};

t[#t+1] = LoadActor(THEME:GetPathG("","SC-SRANDOM"))..{
		InitCommand=cmd(xy,SCREEN_CENTER_X,SCREEN_CENTER_Y;FullScreen);
		OnCommand=function(self)
			local screen = SCREENMAN:GetTopScreen()
			if not screen:IsNewUI() then
				self:visible(false);
			end;
		end;
	};

return t;