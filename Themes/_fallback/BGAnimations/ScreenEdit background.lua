local t = Def.ActorFrame {};

t[#t+1] = LoadActor( THEME:GetPathG("","ScreenEditor BG") )..{
	InitCommand=cmd(stoptweening;Center;zoomto,SCREEN_WIDTH,SCREEN_HEIGHT);
	HideEditBackgroundMessageCommand=cmd(stoptweening;visible,false);
	ShowEditBackgroundMessageCommand=cmd(stoptweening;visible,true);
};



return t;