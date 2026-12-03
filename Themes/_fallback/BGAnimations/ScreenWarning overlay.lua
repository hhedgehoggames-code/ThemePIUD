local t = Def.ActorFrame {};

t.OnCommand=function(self)
	SCREENMAN:SetNewScreen(Branch.GetStartScreen());
end;

return t;
