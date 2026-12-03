local t = Def.ActorFrame {};

t[#t+1] = Def.Quad {
	InitCommand=cmd(stoptweening;Center;scaletoclipped,SCREEN_WIDTH,SCREEN_HEIGHT;diffuse,0,0,0,1;diffusealpha,.8);
};

return t;

