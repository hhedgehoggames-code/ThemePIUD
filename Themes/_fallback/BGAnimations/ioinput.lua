local XP2 = 450;
local YP2 = 120;
local XP1 = 50;
local YP1 = 120;
local graphic = "INPUT_PANEL_";

local sensorIndex = {
	--       P1 UL  UR   C  DL  DR   P2 UL  UR   C  DL  DR
	PIUIO = { {  1,  2,  3,  4,  5 }, { 17, 18, 19, 20, 21 } },
	LXIO =  { {  1,  2,  3,  4,  5 }, {  9, 10, 11, 12, 13 } },
};

local curSensorIndex = nil;
if PIUIO_IsInitialized() then
	curSensorIndex = sensorIndex[PIUIO_GetName()];
end;

local function InputHandler(event)
	if not event.PlayerNumber or not event.button then
		return false
	end

	local state = "Off"
	if event.type ~= "InputEventType_Release" then
		state = "On"
	end

	if event.DeviceInput.button == "DeviceButton_escape" then
		SCREENMAN:SetNewScreen("ScreenInit")
	end
	
	-- i don't even know how its working this now, anyways, these buttons are not even relevant
	if event.button == "Service" then	-- Operator
		MESSAGEMAN:Broadcast("ServiceState", {State = state});
		SCREENMAN:SetNewScreen("ScreenInit")
	end;
	if event.button == "Operator" then	-- Coin
		MESSAGEMAN:Broadcast("TestState", {State = state});
	end;
	

	if event.PlayerNumber == PLAYER_2 then
		if event.button == "DownLeft" then
			MESSAGEMAN:Broadcast("StateLDownP2", {State = state});
		end;
		if event.button == "UpLeft" then
			MESSAGEMAN:Broadcast("StateLUpP2", {State = state});
		end;
		if event.button == "Center" then
			MESSAGEMAN:Broadcast("CenterP2", {State = state});
		end;
		if event.button == "DownRight" then
			MESSAGEMAN:Broadcast("DownRightP2", {State = state});
		end;
		if event.button == "UpRight" then
			MESSAGEMAN:Broadcast("UpRightP2", {State = state});
		end;
	end;
	
	
	if event.PlayerNumber == PLAYER_1 then
		if event.button == "DownLeft" then
			MESSAGEMAN:Broadcast("StateLDownP1", {State = state});
		end;
		if event.button == "UpLeft" then
			MESSAGEMAN:Broadcast("StateLUpP1", {State = state});
		end;
		if event.button == "Center" then
			MESSAGEMAN:Broadcast("CenterP1", {State = state});
		end;
		if event.button == "DownRight" then
			MESSAGEMAN:Broadcast("DownRightP1", {State = state});
		end;
		if event.button == "UpRight" then
			MESSAGEMAN:Broadcast("UpRightP1", {State = state});
		end;
	end;
	return false
end

local af = Def.ActorFrame {
	OnCommand=function(self)
		SCREENMAN:GetTopScreen():AddInputCallback(InputHandler)
		SCREENMAN:GetTopScreen():lockinput(0.27);
	end,
	OffCommand=cmd(sleep,0.4),
	--Key_F1PressedMessageCommand=function(self)
	--	SCREENMAN:SetNewScreen("ScreenInit")
	--end;
}


af[#af+1] = Def.Quad{ InitCommand=cmd(x,0 ;y, 200;zoomto,1200,600;diffuse,0,0,0,1.0); };


af[#af+1] = Def.Quad{ InitCommand=cmd(x,-250 + XP2 ;y, YP2;zoomto,330,330;diffuse,.5,.5,.5,1.0); };
af[#af+1] = Def.Quad{ InitCommand=cmd(x,-250 + XP1 ;y, YP1;zoomto,330,330;diffuse,.5,.5,.5,1.0); };


af[#af+1] = LoadFont("Common normal")..{
	OnCommand=cmd(y,-150;x, 55;zoom,.8;settext,"OFF");
	TestStateMessageCommand=function(self,params)
		if params.State == "On" then
			self:diffuse(1,0,0,1);
			self:settext("ON");
		else
			self:diffuse(1,1,1,1);
			self:settext("OFF");
		end;
	end;
}

af[#af+1] = LoadFont("Common normal")..{
	OnCommand=cmd(y,-150;x, -45;zoom,.8;settext,"TEST BUTTON:");
	
}

af[#af+1] = LoadFont("Common normal")..{
	OnCommand=cmd(y,-130;x, -30;zoom,.8;settext,"SERVICE BUTTON:");
}

af[#af+1] = LoadFont("Common normal")..{
	OnCommand=cmd(y,-130;x, 80;zoom,.8;settext,"OFF");
	ServiceStateMessageCommand=function(self,params)
		if params.State == "On" then
			self:diffuse(1,0,0,1);
			self:settext("ON");
		else
			self:diffuse(1,1,1,1);
			self:settext("OFF");
		end;
	end;
}

af[#af+1] = LoadFont("Common normal")..{
	OnCommand=cmd(y,-110;x, -15;zoom,.8;settext,"CLEAR BUTTON:   OFF");
}

af[#af+1] = LoadFont("Common normal")..{
	OnCommand=cmd(y,-90;x, -53;zoom,.8;settext,"COIN 1:   OFF");
}

af[#af+1] = LoadFont("Common normal")..{
	OnCommand=cmd(y,-70;x, -53;zoom,.8;settext,"COIN 2:   OFF");
}

for i=1,4,1 do
	-- PLAYER 2
	-- Down Left
	af[#af+1] = LoadActor(THEME:GetPathG("",graphic..i))..{
		InitCommand=cmd(x,-350 + XP2 ;y, 100 + YP2;zoomto,100,100;diffuse,0,0,0,1);
		StateLDownP2MessageCommand=function(self,params)
			if curSensorIndex ~= nil then
				return;
			end;

			if params.State == "On" then
				self:diffuse(1,1,0,1);
			else
				self:diffuse(0,0,0,1);
			end;
		end;
		PIUIOSensorsChangedMessageCommand=function(self,params)
			if params.Sensors[i][curSensorIndex[2][4]] then
				self:diffuse(1,1,0,1);
			else
				self:diffuse(0,0,0,1);
			end;
		end;
	};

	-- Up Left
	af[#af+1] = LoadActor(THEME:GetPathG("",graphic..i))..{
		InitCommand=cmd(x,-350 + XP2 ;y, -100 + YP2;zoomto,100,100;diffuse,0,0,0,1);
		StateLUpP2MessageCommand=function(self,params)
			if curSensorIndex ~= nil then
				return;
			end;

			if params.State == "On" then
				self:diffuse(1,1,0,1);
			else
				self:diffuse(0,0,0,1);
			end;
		end;
		PIUIOSensorsChangedMessageCommand=function(self,params)
			if params.Sensors[i][curSensorIndex[2][1]] then
				self:diffuse(1,1,0,1);
			else
				self:diffuse(0,0,0,1);
			end;
		end;
	};

	-- Center
	af[#af+1] = LoadActor(THEME:GetPathG("",graphic..i))..{
		InitCommand=cmd(x,-250 + XP2;y, 0 + YP2;zoomto,100,100;diffuse,0,0,0,1);
		CenterP2MessageCommand=function(self,params)
			if curSensorIndex ~= nil then
				return;
			end;

			if params.State == "On" then
				self:diffuse(1,1,0,1);
			else
				self:diffuse(0,0,0,1);
			end;
		end;
		PIUIOSensorsChangedMessageCommand=function(self,params)
			if params.Sensors[i][curSensorIndex[2][3]] then
				self:diffuse(1,1,0,1);
			else
				self:diffuse(0,0,0,1);
			end;
		end;
	};

	-- Up Right
	af[#af+1] = LoadActor(THEME:GetPathG("",graphic..i))..{
		InitCommand=cmd(x,-150 + XP2;y, -100 + YP2;zoomto,100,100;diffuse,0,0,0,1);
		UpRightP2MessageCommand=function(self,params)
			if curSensorIndex ~= nil then
				return;
			end;

			if params.State == "On" then
				self:diffuse(1,1,0,1);
			else
				self:diffuse(0,0,0,1);
			end;
		end;
		PIUIOSensorsChangedMessageCommand=function(self,params)
			if params.Sensors[i][curSensorIndex[2][2]] then
				self:diffuse(1,1,0,1);
			else
				self:diffuse(0,0,0,1);
			end;
		end;
	};

	-- Down Right
	af[#af+1] = LoadActor(THEME:GetPathG("",graphic..i))..{
		InitCommand=cmd(x,-150 + XP2;y, 100 + YP2;zoomto,100,100;diffuse,0,0,0,1);
		DownRightP2MessageCommand=function(self,params)
			if curSensorIndex ~= nil then
				return;
			end;

			if params.State == "On" then
				self:diffuse(1,1,0,1);
			else
				self:diffuse(0,0,0,1);
			end;
		end;
		PIUIOSensorsChangedMessageCommand=function(self,params)
			if params.Sensors[i][curSensorIndex[2][5]] then
				self:diffuse(1,1,0,1);
			else
				self:diffuse(0,0,0,1);
			end;
		end;
	};

	-- PLAYER 1
	-- Down Left
	af[#af+1] = LoadActor(THEME:GetPathG("",graphic..i))..{
		InitCommand=cmd(x,-350 + XP1 ;y, 100 + YP1;zoomto,100,100;diffuse,0,0,0,1);
		StateLDownP1MessageCommand=function(self,params)
			if curSensorIndex ~= nil then
				return;
			end;

			if params.State == "On" then
				self:diffuse(1,1,0,1);
			else
				self:diffuse(0,0,0,1);
			end;
		end;
		PIUIOSensorsChangedMessageCommand=function(self,params)
			if params.Sensors[i][curSensorIndex[1][4]] then
				self:diffuse(1,1,0,1);
			else
				self:diffuse(0,0,0,1);
			end;
		end;
	};

	-- Up Left
	af[#af+1] = LoadActor(THEME:GetPathG("",graphic..i))..{
		InitCommand=cmd(x,-350 + XP1 ;y, -100 + YP1;zoomto,100,100;diffuse,0,0,0,1);
		StateLUpP1MessageCommand=function(self,params)
			if curSensorIndex ~= nil then
				return;
			end;

			if params.State == "On" then
				self:diffuse(1,1,0,1);
			else
				self:diffuse(0,0,0,1);
			end;
		end;
		PIUIOSensorsChangedMessageCommand=function(self,params)
			if params.Sensors[i][curSensorIndex[1][1]] then
				self:diffuse(1,1,0,1);
			else
				self:diffuse(0,0,0,1);
			end;
		end;
	};

	-- Center
	af[#af+1] = LoadActor(THEME:GetPathG("",graphic..i))..{
		InitCommand=cmd(x,-250 + XP1;y, 0 + YP1;zoomto,100,100;diffuse,0,0,0,1);
		CenterP1MessageCommand=function(self,params)
			if curSensorIndex ~= nil then
				return;
			end;

			if params.State == "On" then
				self:diffuse(1,1,0,1);
			else
				self:diffuse(0,0,0,1);
			end;
		end;
		PIUIOSensorsChangedMessageCommand=function(self,params)
			if params.Sensors[i][curSensorIndex[1][3]] then
				self:diffuse(1,1,0,1);
			else
				self:diffuse(0,0,0,1);
			end;
		end;
	};

	-- Up Right
	af[#af+1] = LoadActor(THEME:GetPathG("",graphic..i))..{
		InitCommand=cmd(x,-150 + XP1;y, -100 + YP1;zoomto,100,100;diffuse,0,0,0,1);
		UpRightP1MessageCommand=function(self,params)
			if curSensorIndex ~= nil then
				return;
			end;

			if params.State == "On" then
				self:diffuse(1,1,0,1);
			else
				self:diffuse(0,0,0,1);
			end;
		end;
		PIUIOSensorsChangedMessageCommand=function(self,params)
			if params.Sensors[i][curSensorIndex[1][2]] then
				self:diffuse(1,1,0,1);
			else
				self:diffuse(0,0,0,1);
			end;
		end;
	};

	-- Down Right
	af[#af+1] = LoadActor(THEME:GetPathG("",graphic..i))..{
		InitCommand=cmd(x,-150 + XP1;y, 100 + YP1;zoomto,100,100;diffuse,0,0,0,1);
		DownRightP1MessageCommand=function(self,params)
			if curSensorIndex ~= nil then
				return;
			end;

			if params.State == "On" then
				self:diffuse(1,1,0,1);
			else
				self:diffuse(0,0,0,1);
			end;
		end;
		PIUIOSensorsChangedMessageCommand=function(self,params)
			if params.Sensors[i][curSensorIndex[1][5]] then
				self:diffuse(1,1,0,1);
			else
				self:diffuse(0,0,0,1);
			end;
		end;
	};
end;


return af