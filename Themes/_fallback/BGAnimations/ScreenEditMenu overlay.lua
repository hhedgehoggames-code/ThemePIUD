return Def.ActorFrame {
	LoadActor(THEME:GetPathG("","PIU LOGO"))..{
		InitCommand=cmd(xy,SCREEN_CENTER_X,SCREEN_TOP+10;zoom,.6;vertalign,top);
		OnCommand=function(self)
			local screen = SCREENMAN:GetTopScreen()
			if screen:IsNewUI() then
				self:visible(false);
			end;
		end;
	};
}