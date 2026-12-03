local t = Def.ActorFrame {};

t[#t+1] = LoadActor( THEME:GetPathG("","SC-QUAD") )..{
	InitCommand=cmd(stoptweening;Center;zoomto,SCREEN_WIDTH,SCREEN_HEIGHT;diffusealpha,.7;diffusecolor,0,.2,1,1);
	HideEditBackgroundMessageCommand=cmd(stoptweening;visible,false);
	ShowEditBackgroundMessageCommand=cmd(stoptweening;visible,true);
};



return t;