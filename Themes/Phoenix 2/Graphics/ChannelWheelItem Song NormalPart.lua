

local t = Def.ActorFrame{};
local iCenter = 4;
local iMove = 0;

local SERIES_ZONE_CHANNEL_INDICES = { [12] = true, [14] = true };
local CENTER_DRAWINDEX = 3;
local isSeriesZoneCentered = false;


local insideSeriesZone = false;

t[#t+1] = Def.ActorFrame{
	FullModeMessageCommand=function(self) iMove = 0; end;
	FullModeCWMessageCommand=function(self) iMove = 0; end;
	RankModeCWMessageCommand=function(self) iMove = 0; end;


	SelectChannelMessageCommand=function(self)
		iMove = 0;
		MESSAGEMAN:Broadcast("MainChannelEntered", {IsSeriesZone = insideSeriesZone});
	end;


	SubChannelChosenMessageCommand=function(self)
		iMove = 2;
		if isSeriesZoneCentered then
			insideSeriesZone = true;
		end;
		MESSAGEMAN:Broadcast("MainChannelEntered", {IsSeriesZone = insideSeriesZone});
	end;

	SelectMainChannelMessageCommand=function(self)
		iMove = 2;
		insideSeriesZone = false;
		MESSAGEMAN:Broadcast("MainChannelExited", {});
	end;

	PreviousSongMessageCommand=function(self) iMove = -1; end;
	NextSongMessageCommand=function(self) iMove = 1; end;


	ChannelChosenMessageCommand=function(self)
		iMove = 0;
		MESSAGEMAN:Broadcast("MainChannelExited", {});
	end;

	Def.Banner{
		OnCommand=cmd(finishtweening;diffusealpha,1);
		SetMessageCommand=function(self,params)
			local song = params.Song;
			local path = song:GetBannerPath();

			
			local iOffset = params.DrawIndex - iCenter;
			local iVisibleRange = 2; -- iCenter-2 .. iCenter+2


			if (params.DrawIndex == CENTER_DRAWINDEX) then
				isSeriesZoneCentered = (SERIES_ZONE_CHANNEL_INDICES[params.Index] == true);
			end;

			if (iOffset >= -iVisibleRange and iOffset <= iVisibleRange) then
				self:Load(path);
				self:zoom(1.1);

				if not string.find(path, "Themes/") then
					local img_h = self:GetHeight();
					local img_w = self:GetWidth();

					if img_w == 372 and img_h == 214 then
						self:setsize(372,214);
					elseif img_w == 340 and img_h == 340 then
						self:setsize(374,374);
					elseif img_w == 500 and img_h == 500 then
						self:setsize(375,375);
					elseif img_w == 512 and img_h == 512 then
						self:setsize(375,375);
					elseif img_w == 1024 and img_h == 1024 then
						self:setsize(375,375);
					else
						self:setsize(440,280);
					end;
				elseif string.find(path, "ChanGraph") then
					self:setsize(375,375);
					self:zoom(1);
				else
					self:setsize(375,375);
					self:zoom(1);
				end;
			end;

		
			if (math.abs(iOffset) >= iVisibleRange) then
				self:stoptweening():linear(.7):diffusealpha(0.4);
			else
				self:stoptweening():linear(1):diffusealpha(1);
			end;

			self:finishtweening():zoom(1):glow(0,0,0,0):rotationy(0);

			
			if (iMove == 2) then
				self:stoptweening():rotationy(0);
				if (iOffset == -2) then
					self:stoptweening():x(700):linear(.2):x(0);
				elseif (iOffset == -1) then
					self:stoptweening():x(500):linear(.2):x(0);
				elseif (iOffset == 0) then
					self:stoptweening():linear(.1):glow(1,1,1,.5):linear(.1):glow(0,0,0,0):linear(.26):rotationy(180*iMove);
				elseif (iOffset == 1) then
					self:stoptweening():x(-500):linear(.2):x(0);
				elseif (iOffset == 2) then
					self:stoptweening():x(-700):linear(.2):x(0);
				end;
			end;

		
			if (iMove ~= 0 and iMove ~= 2 and iOffset == 0) then
				self:x(0):linear(.14):rotationy(90*iMove):linear(0):rotationy(270*iMove):linear(.14):rotationy(360*iMove);
			end;

			
			if (iMove == 1 and iOffset == 1) then
				self:x(0):linear(.14):rotationy(-75*iMove):linear(0):rotationy(-250*iMove):linear(.14):rotationy(-360*iMove);
			end;
			if (iMove == -1 and iOffset == -1) then
				self:x(0):linear(.14):rotationy(-75*iMove):linear(0):rotationy(-250*iMove):linear(.14):rotationy(-360*iMove);
			end;
		end;

		FinalizedMessageCommand=cmd(finishtweening;diffusealpha,0);
	};
};

return t;
