local gc = Var("GameCommand");

return Def.ActorFrame {
	--Def.Quad{
	--	InitCommand=cmd(x,-20;zoomto,370,36;fadeleft,0.15;faderight,0.45);
	--	OnCommand=cmd(diffuseshift;horizalign,left;effectcolor1,color("0,0,0,0.5");effectcolor2,color("0,0,0,0.5"));
	--	GainFocusCommand=cmd(stoptweening;diffusealpha,0;linear,.1;zoomto,370,36;diffusealpha,1);
	--	LoseFocusCommand=cmd(stoptweening;linear,.1;diffusealpha,0;zoomto,370,25);
	--	OffCommand=cmd(visible,false);
	--};
	LoadFont("_prime") .. {
		Text=THEME:GetString("ScreenMainMenu",gc:GetText());
		OnCommand=cmd(y,-1;horizalign,left);
		GainFocusCommand=cmd(stoptweening;linear,0.18;shadowlength,1;zoom,1;diffuse,color("1,1,1,1"));
		LoseFocusCommand=cmd(stoptweening;linear,0.18;shadowlength,0;zoom,.9;diffuse,color("0.4,0.4,0.4,.7"));
		OffCommand=cmd(visible,false);
	};
};