local t = Def.ActorFrame {
-- COMMON BACKGROUND
--header.
Def.ActorFrame {

	
	LoadActor( THEME:GetPathG("","commonBackground/Joinverde") )..{
		InitCommand=cmd(y,SCREEN_CENTER_Y;x,SCREEN_CENTER_X;zoomto,SCREEN_WIDTH,SCREEN_HEIGHT;diffusealpha,0.4;visible,true);
		OffCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);		
	};	

	

};
-- Azura (Azul)
  LoadActor(THEME:GetPathG("","ScreenJoin/s1.png"))..{
	OnCommand=cmd(basezoom,0.8;y,SCREEN_BOTTOM-200;x,-200;linear,0.3;x,SCREEN_CENTER_X-460;linear,0.1;x,SCREEN_CENTER_X-450);
 };

-- Luana (Roja)
   LoadActor(THEME:GetPathG("","ScreenJoin/s2.png"))..{
	OnCommand=cmd(basezoom,0.95;y,SCREEN_BOTTOM-130;x,SCREEN_WIDTH+200;linear,0.3;x,SCREEN_CENTER_X+490;linear,0.1;x,SCREEN_CENTER_X+450);
 };

	


	LoadActor(THEME:GetPathG("","ScreenJoin/hcnc"))..{
		OnCommand=cmd(glow,color("1,1,1,1");Center;zoom,0.75;addy,-500;linear,0.125;y,380;glow,color("1,1,1,0");sleep,0.03;diffusealpha,0;sleep,0.03;diffusealpha,1;sleep,0.03;diffusealpha,0;sleep,0.03;glow,color("1,1,1,0.25");sleep,0.03;glow,color("1,1,1,0");diffusealpha,0.5;linear,0.125;diffusealpha,1);
	};	

	LoadActor(THEME:GetPathG("","ScreenJoin/hcnc"))..{
		OnCommand=cmd(blend,Blend.Add;glow,color("1,1,1,1");Center;addx,-1;zoom,0.75;addy,-500;linear,0.125;y,380;glow,color("1,1,1,0");sleep,0.03;diffusealpha,0;sleep,0.03;diffusealpha,1;sleep,0.03;diffusealpha,0;sleep,0.03;glow,color("1,1,1,0.25");sleep,0.03;glow,color("1,1,1,0");diffusealpha,0.5;linear,0.125;diffusealpha,0.6;queuecommand,"Ani");
		AniCommand=function(self)
			self:linear(2);
			self:faderight(1);
			self:linear(1);
			self:fadeleft(1);	
			self:linear(1);
			self:fadeleft(0);
			self:linear(1);
			self:faderight(0);
			self:queuecommand("Ani");

			--self:queuecommand("Ani");
		end;

		FinalizedMessageCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
		OffCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);		
	};	

	
	LoadActor(THEME:GetPathS("","GAME_MODE (loop)")) .. {
		OnCommand=cmd(play);
	};

};




local function CreateUsbForPlayer(player)

	-- Posiciones portadas del ScreenJoin base.
	local x = {};

	x[0] = player == PLAYER_1 and -300 or 300; -- UI central
	x[1] = player == PLAYER_1 and -275 or 275; -- USB skin
	x[2] = player == PLAYER_1 and -423 or 423; -- avatar
	x[3] = player == PLAYER_1 and -485 or 453; -- texto LV / USB
	x[4] = player == PLAYER_1 and -483 or 455; -- número de nivel
	x[5] = player == PLAYER_1 and -389 or 279; -- nombre
	x[6] = player == PLAYER_1 and -277 or 277; -- marco
	

	local yPosFix = 32;
	local xWidth = 100;
	t[#t+1] =  Def.ActorFrame{			
		OnCommand=function(self)
			self:zoom(1.2);
			self:y(80);
			self:x(-120);
		end;	
		
		CodeMessageCommand=function(self, params)
			
		end;			
		--[[
		LoadActor(THEME:GetPathG("","profiles/th_base_perfil")) .. {
			OnCommand=cmd(zoom,0.65;xy,SCREEN_CENTER_X+x[0],27;);
			ProfileMessageCommand=function(self,params)
				if params.Player == player then
					self:finishtweening();
					self:y(27);
					self:diffusealpha(1);
				end;
			end;
			CardDisconnectedMessageCommand=function(self,params)
				if params.Player == player then
					self:y(-26);
				end;
			end;
			FinalizedMessageCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
			OffCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
		};
		]]
		

		LoadActor(THEME:GetPathG("","_blank"))..{
			OnCommand=cmd(xy,SCREEN_CENTER_X+x[1],yPosFix;diffusealpha,1;MaskDest;scaletoclipped,243,44);
			ProfileMessageCommand=function(self,params)
				if params.Player == player then
					self:finishtweening();	
					local profile = PROFILEMAN:GetLocalProfileFromIndex(params.Index);				
					local level = profile:GetUserLevel();
					if (level >= 0) then

						self:x(SCREEN_CENTER_X+x[1]);
						self:visible(true);

						if params.Index < 0 then
							self:Load(THEME:GetPathG("","profiles/b_guest_2.png"));
						else

							--[[
							local arrSkinsUsb = GAMESTATE:GetSkinUsbFolder();
							local testLane=math.random(1,#arrSkinsUsb);
							self:Load("/UsbSkins/"..arrSkinsUsb[testLane]);
													--self:diffusebottomedge(.4,1,1,1);
							]]
							local usbskinplayer = profile:GetSkinUsbFile();
							if usbskinplayer == "0_blank.png" or string.find(usbskinplayer, "0_blank.png") then
								self:Load(THEME:GetPathG("","profiles/b_guest_1.png"));
							else								
								if string.find(usbskinplayer, "_video%.png") then
									local videoFile = string.gsub(usbskinplayer, ".png", ".mp4")
									if FILEMAN:DoesFileExist(videoFile) then
										self:Load(videoFile);
										self:play();
									else
										self:Load(THEME:GetPathG("","_blank"));
									end;
								else
									if FILEMAN:DoesFileExist(usbskinplayer) then
										self:Load( usbskinplayer);
									else
										self:Load(THEME:GetPathG("","_blank"));
									end;
								end;
							end;




						end;						
						self:y(yPosFix);						
					else
						self:visible(false);
					end;
				end;
			end;
			CardDisconnectedMessageCommand=function(self,params)
				if params.Player == player then
					self:y(yPosFix - 58);
				end;
			end;
			FinalizedMessageCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
			OffCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
		};
		LoadActor(THEME:GetPathG("","profiles/the_base_perfil")) .. {
			OnCommand=function(self)
				self:xy(SCREEN_CENTER_X+x[6], yPosFix);
				self:zoom(0.62);
				self:rotationy(player == PLAYER_2 and 0 or 180);
			end;
			ProfileMessageCommand=function(self,params)
				if params.Player == player then
					self:finishtweening();
					self:y(yPosFix);
					self:diffusealpha(1);
				end;
			end;
			CardDisconnectedMessageCommand=function(self,params)
				if params.Player == player then
					self:y(yPosFix - 58);
				end;
			end;
			FinalizedMessageCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
			OffCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
		};

		-- esta wea es horrible :( pero funciona y no va a joder memoria (espero)
		LoadActor(THEME:GetPathG("","_blank"))..{
			OnCommand=cmd(xy,SCREEN_CENTER_X+x[2],yPosFix;scaletoclipped,47,47);
			ProfileMessageCommand=function(self,params)
				if params.Player == player then
					self:finishtweening();

					self:x(SCREEN_CENTER_X+x[2]);
					local profile = PROFILEMAN:GetLocalProfileFromIndex(params.Index);


					if params.Index < 0 then
						self:Load(THEME:GetPathG("","profiles/base_profile.png"));
					else
						local sFile = profile:GetAvatarFile();
						if (FILEMAN:DoesFileExist(sFile)) then
							self:Load(sFile);
						else
							self:Load(THEME:GetPathG("","profiles/base_profile.png"));
						end;
					end;



					self:scaletoclipped(45,45);
					self:y(yPosFix);
					--self:linear(0.2):addy(58);
				end;
			end;
			CardDisconnectedMessageCommand=function(self,params)
				if params.Player == player then
					self:y(yPosFix - 58);
				end;
			end;
			FinalizedMessageCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
			OffCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
		};


		-- cositas
		LoadActor(THEME:GetPathG("","ScreenJoin/sp"))..{
			OnCommand=cmd(xy,SCREEN_CENTER_X+x[0],-15;zoom,0.8);
			ProfileMessageCommand=function(self,params)
				if params.Player == player then
					
				end;
			end;
			CardDisconnectedMessageCommand=function(self,params)
				if params.Player == player then
					self:y(-31);
				end;
			end;
			FinalizedMessageCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
			OffCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
		};	

		--*-- arrows
		LoadActor(THEME:GetPathG("","ScreenJoin/movearrow"))..{
			OnCommand=cmd(xy,SCREEN_CENTER_X+x[0]+135,85;zoom,0.6);
			ProfileMessageCommand=function(self,params)
				if params.Player == player then
					
				end;
			end;
			CardDisconnectedMessageCommand=function(self,params)
				if params.Player == player then
					self:y(-31);
				end;
			end;
			FinalizedMessageCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
			OffCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
		};	

		LoadActor(THEME:GetPathG("","ScreenJoin/movearrow"))..{
			OnCommand=cmd(xy,SCREEN_CENTER_X+x[0]-135,85;zoom,0.6);
			ProfileMessageCommand=function(self,params)
				if params.Player == player then
					
					self:rotationy(180);
				end;
			end;
			CardDisconnectedMessageCommand=function(self,params)
				if params.Player == player then
					self:y(-31);
				end;
			end;
			FinalizedMessageCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
			OffCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
		};	

		--*--shift message
		LoadActor(THEME:GetPathG("","ScreenJoin/shift"))..{
			OnCommand=cmd(xy,SCREEN_CENTER_X+x[0]+127,65;zoom,0.6);
			ProfileMessageCommand=function(self,params)
				if params.Player == player then
					
				end;
			end;
			CardDisconnectedMessageCommand=function(self,params)
				if params.Player == player then
					self:y(-31);
				end;
			end;
			FinalizedMessageCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
			OffCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
		};	


		LoadActor(THEME:GetPathG("","ScreenJoin/shift"))..{
			OnCommand=cmd(xy,SCREEN_CENTER_X+x[0]-127,65;zoom,0.6);
			ProfileMessageCommand=function(self,params)
				if params.Player == player then
					
				end;
			end;
			CardDisconnectedMessageCommand=function(self,params)
				if params.Player == player then
					self:y(-31);
				end;
			end;
			FinalizedMessageCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
			OffCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
		};	


		LoadActor(THEME:GetPathG("","ScreenJoin/screenjoin_text"))..{
			OnCommand=cmd(xy,SCREEN_CENTER_X+x[0],70;zoom,0.8);
			ProfileMessageCommand=function(self,params)
				if params.Player == player then
					
				end;
			end;
			CardDisconnectedMessageCommand=function(self,params)
				if params.Player == player then
					self:y(-31);
				end;
			end;
			FinalizedMessageCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
			OffCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);			
		};	

		LoadActor(THEME:GetPathG("","ScreenJoin/screenjoin_center"))..{
			OnCommand=cmd(xy,SCREEN_CENTER_X+x[0],90;zoom,0.8;queuecommand,"Animate");
			ProfileMessageCommand=function(self,params)
				if params.Player == player then
					
				end;
			end;
			CardDisconnectedMessageCommand=function(self,params)
				if params.Player == player then
					self:y(-31);
				end;
			end;

			AnimateCommand=function(self)
				self:linear(0.6);
				self:y(87);
				self:linear(0.6);
				self:y(90);
				self:queuecommand("Animate");
			end;	

			FinalizedMessageCommand=function(self)
				self:stoptweening();
				self:linear(0.15);
				self:diffusealpha(0);
			end;	
			OffCommand=function(self)
				self:stoptweening();
				self:linear(0.15);
				self:diffusealpha(0);
			end;

		};	



		------------------------------------------------------------------------------------------------------------------
		LoadFont("_XoloPlayer")..{
			OnCommand=cmd(xy,SCREEN_CENTER_X+x[3],yPosFix-19;zoom,0.4;horizalign,left);
			ProfileMessageCommand=function(self,params)
				if params.Player == player then

					self:finishtweening();

					if params.Index < 0 then
						self:settext("GUEST");
					else
						if PROFILEMAN:IsUsbProfile(params.Index) then
							self:settext("USB");
						else
							self:settext("LEVEL");
						end;
					end;

					self:diffusealpha(0);
					self:y(yPosFix);
					self:diffuse(color("#fffb00"));
					xWidth = self:GetWidth();
					self:linear(0.05):y(yPosFix-19):diffusealpha(1);
				end;
			end;
			FinalizedMessageCommand=function(self)
				self:stoptweening();
				self:linear(0.15);
				self:diffusealpha(0);
			end;	
			OffCommand=function(self)
				self:stoptweening();
				self:linear(0.15);
				self:diffusealpha(0);
			end;
		};
		LoadFont("_XoloPlayer")..{
			OnCommand=cmd(xy,SCREEN_CENTER_X+x[4],yPosFix+4;zoom,0.90;horizalign,left);
			ProfileMessageCommand=function(self,params)
				if params.Player == player then

					self:x(SCREEN_CENTER_X+x[4]);

					self:finishtweening();
					profile = PROFILEMAN:GetLocalProfileFromIndex(params.Index);
					self:diffusealpha(0);

					if params.Index < 0 or PROFILEMAN:IsUsbProfile(params.Index) then
						self:visible(false);
					else
						self:visible(true);
						self:SetLevelProperties(profile);
						self:y(yPosFix);
						self:diffuse(color("#fffb00"));
						xWidth = self:GetWidth();
						self:linear(0.05):y(yPosFix+4):diffusealpha(1);						
					end;

				end;
			end;
			FinalizedMessageCommand=function(self)
				self:stoptweening();
				self:linear(0.15);
				self:diffusealpha(0);
			end;	
			OffCommand=function(self)
				self:stoptweening();
				self:linear(0.15);
				self:diffusealpha(0);
			end;
		};

		--------------------------------------------------------------------------------------------------------------------
		
		
		LoadFont("_SubTitleXolonium")..{
			OnCommand=cmd(xy,SCREEN_CENTER_X+x[5],yPosFix+14;zoom,.39;diffuse,0,0,0,1;shadowlength,1;shadowcolor,1,1,1,1;horizalign,left);
			ProfileMessageCommand=function(self,params)
				if params.Player == player then

					self:finishtweening():stopeffect();
					self:settext(string.upper(PROFILEMAN:GetLocalProfileFromIndex(params.Index):GetDisplayName()));
					self:diffusealpha(0);
					self:y(yPosFix-20);
					self:linear(0.05):y(yPosFix+14):diffusealpha(1);

				end;
			end;
			CardDisconnectedMessageCommand=function(self,params)
				if params.Player == player then
					self:y(yPosFix + 14);
				end;
			end;
			FinalizedMessageCommand=function(self)
				self:stoptweening();
				self:linear(0.15);
				self:diffusealpha(0);
			end;	
			OffCommand=function(self)
				self:stoptweening();
				self:linear(0.15);
				self:diffusealpha(0);
			end;
		};

		--LoadFont("_XoloPlayer")..{
		--	OnCommand=cmd(xy,SCREEN_CENTER_X+x[6],55;zoom,0.6;horizalign,left;diffuse,color("#FFD200");shadowlength,1;shadowcolor,0,0,0,1;queuecommand,"UsbRefresh");
		--	UsbRefreshCommand=function(self)
		--		if MEMCARDMAN:GetCardState(player) == "MemoryCardState_Ready" then
		--			local label;
		--			if PROFILEMAN:ProfileWasLoadedFromMemoryCard(player) then
		--				label = PROFILEMAN:GetProfile(player):GetDisplayName();
		--			end;
		--			if label == nil or label == "" then label = MEMCARDMAN:GetName(player); end;
		--			if label == nil or label == "" then label = "USB"; end;
		--			self:settext("USB: "..string.upper(label));
		--			self:visible(true);
		--		else
		--			self:visible(false);
		--		end;
		--	end;
		--	StorageDevicesChangedMessageCommand=cmd(queuecommand,"UsbRefresh");
		--	ProfileMessageCommand=function(self,params)
		--		if params.Player == player then
		--			self:queuecommand("UsbRefresh");
		--		end;
		--	end;
		--	FinalizedMessageCommand=function(self)
		--		self:stoptweening();
		--		self:linear(0.15);
		--		self:diffusealpha(0);
		--	end;
		--	OffCommand=function(self)
		--		self:stoptweening();
		--		self:linear(0.15);
		--		self:diffusealpha(0);
		--	end;
		--};

	};
end;



CreateUsbForPlayer(PLAYER_1);
CreateUsbForPlayer(PLAYER_2);

--[[t[#t+1] = Def.ActorFrame{
		LoadActor(THEME:GetPathG("","ScreenJoin/s1"))..{
		OnCommand=function(self)
			self:x(SCREEN_LEFT);
			self:y(SCREEN_CENTER_Y+190);
			self:zoom(0.4);

			if isAspectRatio43() then
				self:zoom(0.6);
				self:y(SCREEN_CENTER_Y+220);
			end;

		end;
	};	

	LoadActor(THEME:GetPathG("","ScreenJoin/s2"))..{
		OnCommand=function(self)
			self:x(SCREEN_RIGHT);
			self:y(SCREEN_CENTER_Y+190);
			self:zoom(0.4);

			if isAspectRatio43() then
				self:zoom(0.6);
				self:y(SCREEN_CENTER_Y+220);
			end;
		end;
	};	
}]]
	
return t;
