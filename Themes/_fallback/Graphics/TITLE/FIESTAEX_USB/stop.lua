local t = Def.ActorFrame {};
if GAMESTATE:IsHumanPlayer(PLAYER_1) then
	t[#t+1] = LoadActor(THEME:GetPathB("","ScreenLoadUsb underlay/LINE")) ..
	{
		OnCommand=cmd(animate,false;setstate,1;blend,"BlendMode_Add";addx,60;addy,460;diffusealpha,1;zoomx,4;zoomy,2);
	};		
	t[#t+1] = LoadActor("nbase") ..
	{
		OnCommand=cmd(animate,false;setstate,1;blend,"BlendMode_Add";addx,128;addy,460;diffusealpha,1;zoom,2);
	};
	
	t[#t+1] = LoadActor("nbase") ..
	{
		OnCommand=cmd(animate,false;setstate,0;diffusealpha,0.5;addx,128;addy,460);
	};	
	t[#t+1] = LoadActor("nbase") ..
	{
		OnCommand=cmd(animate,false;setstate,1;blend,"BlendMode_Add";addx,128;addy,460);
	};
	
	
end;

if GAMESTATE:IsHumanPlayer(PLAYER_2) then
	t[#t+1] = LoadActor(THEME:GetPathB("","ScreenLoadUsb underlay/LINE")) ..
	{
		OnCommand=cmd(animate,false;setstate,1;blend,"BlendMode_Add";addx,580;addy,460;diffusealpha,1;zoomx,4;zoomy,2);
	};		
	t[#t+1] = LoadActor("nbase") ..
	{
		OnCommand=cmd(animate,false;setstate,1;blend,"BlendMode_Add";addx,512;addy,460;diffusealpha,1;zoom,-2);
	};	
	
	t[#t+1] = LoadActor("nbase") ..
	{
		OnCommand=cmd(animate,false;setstate,0;diffusealpha,0.5;rotationy,180;addx,512;addy,460);
	};	
	t[#t+1] = LoadActor("nbase") ..
	{
		OnCommand=cmd(animate,false;setstate,1;blend,"BlendMode_Add";rotationy,180;addx,512;addy,460);
	};
end;

return t;