local t = Def.ActorFrame{};

--[[t[#t+1] = Def.ActorFrame{	
	Key_F1PressedMessageCommand=function(self)
		SCREENMAN:SetNewScreen("ScreenInit")
	end;
};]]

t[#t+1] = LoadFont("Common normal")..{
	Text="DEVICES CONNECTED:";
	InitCommand=cmd(x,SCREEN_LEFT+20;y,SCREEN_TOP+25;horizalign,left;zoom,.5;shadowlength,1);
}
t[#t+1] = LoadFont("Common normal")..{
	Text="______________________";
	InitCommand=cmd(x,SCREEN_LEFT+20;y,SCREEN_TOP+27;horizalign,left;zoom,.5;shadowlength,1);
}

t[#t+1] = Def.ActorFrame {
	InitCommand=cmd(x,SCREEN_CENTER_X;y,SCREEN_CENTER_Y-120);
	
	LoadActor("ioinput")..{
		OnCommand=cmd(y,20);
	}
};

t[#t+1] = LoadFont("Common normal")..{
	OnCommand=cmd(Center;y,60;zoom,.9;settext,"I/O TEST\nINPUT TEST");
}	

t[#t+1] = LoadFont("Common normal")..{
	OnCommand=cmd(Center;y,690;zoom,.7;settext,"EXIT - SERVICE BUTTON");
}
	
t[#t+1] = 	LoadFont("Common normal")..{
	OnCommand=cmd(x,50;y,620;horizalign,left;vertspacing,-5;settext,"XSANITY (" .. string.upper(PREFSMAN:GetPreference('Language')) .. ")" .. "\nXSANITY TEAM.\nOWNER: ( " .. GetMachineName() .. " )");
	
};

return t;