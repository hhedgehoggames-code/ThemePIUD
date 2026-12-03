

local function ColorArray()
	local array=
	{
		{	title="WHITE",			Color1="#FFFFFF",		Color2="#FFFFFF",	effect="normal"	},
		{	title="BRONCE",			Color1="#FFC6A3",		Color2="#BF7819",	effect="normal"	},
		{	title="GREEN",			Color1="#B7FF99",		Color2="#ABFF40",	effect="normal"	},
		{	title="LIGHTBLUE",		Color1="#BAFFFC",		Color2="#34AEE0",	effect="normal"	},
		{	title="GOLD",			Color1="#F7DC6F",		Color2="#F1C40F",	effect="normal"	},
		{	title="VIOLET",			Color1="#BE85FF",		Color2="#973BFF",	effect="normal"	},
		{	title="PURPLE",			Color1="#FFA4F0",		Color2="#FF4094",	effect="normal"	},
		{	title="RED",			Color1="#FF8FA0",		Color2="#FF1B3A",	effect="normal"	},
		{	title="BLUE",			Color1="#46B9FF",		Color2="#126FFF",	effect="normal"	},
		{	title="ORANGE",			Color1="#FF894D",		Color2="#FF6112",	effect="normal"	},

		{	title="GLOWPINK",		Color1="#FA58F4",		Color2="#FF0080",	effect="shift"	},
		{	title="GLOWCYAN",		Color1="#00FF80",		Color2="#00FFFF",	effect="shift"	},
		{	title="GLOWRED",		Color1="#FFBF00",		Color2="#FE2E2E",	effect="shift"	},
		{	title="GLOWGREEN",		Color1="#00FF40",		Color2="#C8FE2E",	effect="shift"	},
		{	title="GLOWGOLD",		Color1="#FE9A2E",		Color2="#FFFF00",	effect="shift"	},
		{	title="RAINBOW",		Color1="#FFFF00",		Color2="#FFFF00",	effect="rainbow"	},
	};
	return array;
end;

local TitleColors = ColorArray();




function GetUsb()
	local ARRAY={};
	ARRAY[-1]=PLAYER_1;
	ARRAY[1]=PLAYER_2;
	
	local xWidth={};
	xWidth[-1]=100;
	xWidth[1]=100;

	local yPosFix = 32;
	
	local fixp1pf=20; 
	local fixp2pf=-20;

	local t = Def.ActorFrame{};
	for p=-1,1,2 do

		local addDefaultSkin = false;


		--*****  PROFILE TITLE *****--
		local useProfileTitle = false;
		local profileTitle = "";
		local profileTitleImage = "";
		local frameProfileTitleImage = "";

		local profileTitleDataPlayer = nil;
		--we try to get the title of the player if it has one selected.
		if GAMESTATE:IsHumanPlayer(ARRAY[p]) then
			profileTitleDataPlayer = getTitleFromPlayer(ARRAY[p]);
			if profileTitleDataPlayer ~= nil then
				useProfileTitle = true;
				profileTitle = profileTitleDataPlayer["title"];
				profileTitleImage = profileTitleDataPlayer["img"];
				frameProfileTitleImage = profileTitleDataPlayer["img_frame"];
			end;
		end;
		--*************************--


		if p == -1 then
			if GAMESTATE:IsHumanPlayer(PLAYER_1) then
				local profileSkinData = getProfileSkinPlayer(PLAYER_1);
				if profileSkinData["isDefault"] then
					addDefaultSkin = true;
				end;
			else
				addDefaultSkin = true;
			end;
		else
			if GAMESTATE:IsHumanPlayer(PLAYER_2) then			
				local profileSkinData = getProfileSkinPlayer(PLAYER_2);
				if profileSkinData["isDefault"] then
					addDefaultSkin = true;
				end;
			else
				addDefaultSkin = true;
			end;
		end;

		if addDefaultSkin then
			local x={};
			x[0] = p == -1 and -297+fixp1pf or 297+fixp2pf; --laneskin
			x[1] = p == -1 and -295+fixp1pf or 295+fixp2pf; --laneskin
			x[2] = p == -1 and -443+fixp1pf or 443+fixp2pf; -- profile

			x[3] = p == -1 and -505+fixp1pf or 473+fixp2pf; --lv text
			x[4] = p == -1 and -500+fixp1pf or 478+fixp2pf; --lv numero 
			x[5] = p == -1 and -410+fixp1pf or 300+fixp2pf; -- nom player 
			x[6] = p == -1 and -169+fixp1pf or 169+fixp2pf; -- corazones 

			x[7] = p == -1 and -300+fixp1pf or 300+fixp2pf; -- title 
			x[8] = p == -1 and -300+fixp1pf or 300+fixp2pf; -- title 
			x[9] = p == -1 and -300+fixp1pf or 290+fixp2pf; -- title (adicional dentro del programa)
			x[10] = p == -1 and -489+fixp1pf or 489+fixp2pf;

			t[#t+1] = Def.ActorFrame{
			
				OffCommand=function(self)
					self:linear(.4):addy(-200);
				end;

				modifyForResultCommand=function(self)
					self:GetChild("profileTitleActor")--:addy(-15);
				end;
				------------------------------------------------------------------------------------------------------------
				LoadActor(THEME:GetPathG("","_blank"))..{
					OnCommand=cmd(Center;addx,x[1];y,yPosFix;diffusealpha,1;MaskDest;scaletoclipped,243,44;queuecommand,"Profile");
					ProfileCommand=function(self)
							
						--this is bad xD but it removes the bug with 2 videos at the same time.
						local isLowRate=false;
						if GAMESTATE:IsHumanPlayer(PLAYER_1) and GAMESTATE:IsHumanPlayer(PLAYER_2) then
							profileP1 = PROFILEMAN:GetProfile(PLAYER_1);
							profileP2 = PROFILEMAN:GetProfile(PLAYER_2);

							local usbskinplayerP1 = profileP1:GetSkinUsbFile();
							local usbskinplayerP2 = profileP2:GetSkinUsbFile();

							local p1Video = "";
							local p2Video = "";

							if string.find(usbskinplayerP1, "_video%.png") then
								local videoFile = string.gsub(usbskinplayerP1, ".png", ".mp4")			
								if FILEMAN:DoesFileExist(videoFile) then
									p1Video = videoFile;
								end;
							end;

							if string.find(usbskinplayerP2, "_video%.png") then
								local videoFile = string.gsub(usbskinplayerP2, ".png", ".mp4")			
								if FILEMAN:DoesFileExist(videoFile) then
									p2Video = videoFile;
								end;
							end;

							if #p1Video > 0 and #p2Video > 0 then

								if p1Video == p2Video then
									isLowRate = true;
								end;

							end;
						end;					


						if GAMESTATE:IsHumanPlayer(ARRAY[p]) then

							self:finishtweening();
							profile = PROFILEMAN:GetProfile(ARRAY[p]);

							local level = profile:GetUserLevel();
							if (level >= 0) then


								if not PROFILEMAN:IsPersistentProfile(ARRAY[p]) then
									self:Load(THEME:GetPathG("","profiles/b_guest_2.png"));
								else
									--[[
									self:visible(true);
									local arrSkinsUsb = GAMESTATE:GetSkinUsbFolder();
									local testLane=math.random(1,#arrSkinsUsb);
									self:Load("/UsbSkins/"..arrSkinsUsb[testLane]);
									]]

									local usbskinplayer = profile:GetSkinUsbFile();
									if usbskinplayer == "0_blank.png" or string.find(usbskinplayer, "0_blank.png") then
										self:Load(THEME:GetPathG("","profiles/b_guest_1.png"));
									else									
										if string.find(usbskinplayer, "_video%.png") then
											local videoFile = string.gsub(usbskinplayer, ".png", ".mp4")			
											if FILEMAN:DoesFileExist(videoFile) then
												self:Load(videoFile);
												if isLowRate then
													self:rate(0.5);
												else
													self:rate(1);
												end;
												self:play();
											else
												self:Load(THEME:GetPathG("","_blank"));
											end;
										else
											if FILEMAN:DoesFileExist(usbskinplayer) then
												self:Load(usbskinplayer);
											else
												self:Load(THEME:GetPathG("","_blank"));
											end;
										end;								
									end;



								end;
							else
								self:visible(false);
							end;



						end;
					end;
					PlayerJoinedMessageCommand=cmd(queuecommand,"On");
					ProfileWindowCloseMessageCommand=function(self,params)
						self:queuecommand("On");
					end;
				};
				------------------------------------------------------------------------------------------------------------
				
				------------------------------------------------------------------------------------------------------------
				--PROFILE IMAGE
				LoadActor(THEME:GetPathG("","_blank"))..{
					OnCommand=cmd(Center;addx,x[2];scaletoclipped,48,50;y,32;visible,GAMESTATE:IsHumanPlayer(ARRAY[p]);queuecommand,"Profile");
					ProfileMessageCommand=function(self,params)
						if params.Player == player then
							self:finishtweening();
							profile = PROFILEMAN:GetProfile(ARRAY[p]);
							local sFile = profile:GetAvatarFile();


								if not PROFILEMAN:IsPersistentProfile(ARRAY[p]) then
									self:Load(THEME:GetPathG("","profiles/base_profile.png"));
								else
									if (FILEMAN:DoesFileExist(sFile)) then
										self:Load(sFile);
									else
										self:Load(THEME:GetPathG("","profiles/base_profile.png"));
									end;
								end;


							
						end;
					end;
					PlayerJoinedMessageCommand=cmd(queuecommand,"On");
					CardDisconnectedMessageCommand=function(self,params)
						if params.Player == player then
							self:y(SCREEN_CENTER_Y+437);
						end;
					end;
					ProfileWindowCloseMessageCommand=function(self,params)
						self:queuecommand("On");
					end;
				};
				LoadActor(THEME:GetPathG("","profiles/the_base_perfil")) .. {
					
					OnCommand=cmd(Center;zoom,.62;addx,x[0];y,yPosFix;animate,false;setstate,0;visible,GAMESTATE:IsHumanPlayer(ARRAY[p]);queuecommand,"Profile");
					ProfileCommand=function(self)
						--self:blend("BlendMode_Add");
						if p == -1 then
							self:rotationy(180);
						end;
						if GAMESTATE:IsHumanPlayer(ARRAY[p]) then
							profile = PROFILEMAN:GetProfile(ARRAY[p]);
						end;
					end;
					PlayerJoinedMessageCommand=cmd(queuecommand,"On");
					ProfileWindowCloseMessageCommand=function(self,params)
						self:queuecommand("On");
					end;
				};	



				-- ================================================================
				-- RANK MEDAL
				-- ================================================================
				Def.Sprite{
					Name="RankMedal";

					OnCommand=function(self)
						self:Center();
						self:addx(x[10]);
						self:y(yPosFix+2);
						self:zoom(0.15);
						self:visible(false);
						self:diffusealpha(0.90);
						self._lastRankLevel = -1;
						self._medalTimer = 0;
						self:queuecommand("Profile");
					end;

					ProfileCommand=function(self)
						self:finishtweening();

						-- Controla el sprite del brillo (carga la misma imagen o lo oculta)
						local function SetShine(path)
							local shine = self:GetParent():GetChild("RankMedalShine"..p);
							if not shine then return; end;
							if path then
								shine:Load(path);
								shine:visible(true);
								shine:queuecommand("Sweep");
							else
								shine:stoptweening();
								shine:visible(false);
							end;
						end;

						if not GAMESTATE:IsHumanPlayer(ARRAY[p]) then
							self:visible(false);
							SetShine(nil);
							return;
						end;

						if not PROFILEMAN:IsPersistentProfile(ARRAY[p]) then
							self:visible(false);
							SetShine(nil);
							return;
						end;

						local playerProfile = PROFILEMAN:GetProfile(ARRAY[p]);
						if not playerProfile then
							self:visible(false);
							SetShine(nil);
							return;
						end;

						local level = tonumber(playerProfile:GetUserLevel()) or 0;
						local rank, rankLevel = GetRankMedal(level);

						if rank and rankLevel then
							local medalPath = GetRankMedalPath(level);

							if medalPath then
								self:Load(medalPath);
								self:visible(true);
								self._lastRankLevel = rank * 10 + rankLevel;
								SetShine(medalPath);
							else
								self:visible(false);
								SetShine(nil);
							end;
						else
							self:visible(false);
							self._lastRankLevel = -1;
							SetShine(nil);
						end;
					end;

					UpdateCommand=function(self,delta)
						self._medalTimer = (self._medalTimer or 0) + (delta or 0);

						if self._medalTimer < 0.20 then
							return;
						end;
						self._medalTimer = 0;

						if not GAMESTATE:IsHumanPlayer(ARRAY[p]) then
							return;
						end;

						if not PROFILEMAN:IsPersistentProfile(ARRAY[p]) then
							return;
						end;

						local playerProfile = PROFILEMAN:GetProfile(ARRAY[p]);
						if not playerProfile then
							return;
						end;

						local level = tonumber(playerProfile:GetUserLevel()) or 0;
						local rank, rankLevel = GetRankMedal(level);
						local currentRankLevel = (rank and rankLevel) and (rank * 10 + rankLevel) or -1;

						if currentRankLevel ~= self._lastRankLevel then
							self:queuecommand("Profile");
						end;
					end;

					PlayerJoinedMessageCommand=cmd(queuecommand,"On");

					ProfileWindowCloseMessageCommand=function(self,params)
						self:queuecommand("On");
					end;

					OffCommand=function(self)
						self:linear(.4):addy(-200);
					end;
				};

				-- Brillo blanco que barre la medalla de izquierda a derecha
				-- Brillo metalico: reflejo suave que cruza la medalla de izquierda a derecha
				Def.Sprite{
					Name="RankMedalShine"..p;

					OnCommand=function(self)
						self:Center();
						self:addx(x[10]);
						self:y(yPosFix+2);
						self:zoom(0.15);
						self:blend("BlendMode_Add");   -- suma luz sobre la medalla
						self:diffusealpha(0);
						self:visible(false);
					end;

					SweepCommand=function(self)
						self:finishtweening();
						-- franja del 40% en el borde izquierdo, con bordes suaves
						self:cropleft(0):cropright(0.6);
						self:fadeleft(0.18):faderight(0.18);
						self:diffusealpha(0);
						self:linear(0.12):diffusealpha(0.85);                 -- aparece
						self:accelerate(0.35):cropleft(0.3):cropright(0.3);   -- arranca y gana velocidad
						self:decelerate(0.35):cropleft(0.6):cropright(0);     -- frena al salir
						self:linear(0.12):diffusealpha(0);                    -- se desvanece
						self:sleep(2.0);                                      -- pausa entre destellos
						self:queuecommand("Sweep");
					end;

					OffCommand=function(self)
						self:stoptweening();
						self:linear(.4):addy(-200);
					end;
				};
				LoadFont("_XoloPlayer")..{
					OnCommand=cmd(Center;addx,x[4];y,yPosFix+12;zoom,0.6;horizalign,left;diffuse,color("#fffb00");visible,GAMESTATE:IsHumanPlayer(ARRAY[p]);queuecommand,"Profile");
					ProfileCommand=function(self)

						if (p == -1 ) then
							
						end;

						if GAMESTATE:IsHumanPlayer(ARRAY[p]) then


							self:finishtweening():stopeffect();

							if not PROFILEMAN:IsPersistentProfile(ARRAY[p]) then
								self:visible(false);
							else
								self:SetLevelProperties(profile);
								self:diffuse(color("#fffb00"));
								xWidth[p] = self:GetWidth();
								
							end;




						end;				
					end;
					PlayerJoinedMessageCommand=cmd(queuecommand,"On");
					ProfileWindowCloseMessageCommand=function(self,params)
						self:queuecommand("On");
					end;
				};
				LoadFont("_XoloPlayer")..{
					OnCommand=cmd(Center;addx,x[3];y,yPosFix-19;zoom,0.4;horizalign,left;diffuse,color("#fffb00");visible,GAMESTATE:IsHumanPlayer(ARRAY[p]);queuecommand,"Profile");
					ProfileCommand=function(self)

						if (p == -1 ) then

						end;

						if GAMESTATE:IsHumanPlayer(ARRAY[p]) then
							self:finishtweening():stopeffect();
							xWidth[p] = self:GetWidth();
							
							if not PROFILEMAN:IsPersistentProfile(ARRAY[p]) then
								self:settext("GUEST");
							else
								self:settext("LEVEL");	
							end;


							
						end;				
					end;
					PlayerJoinedMessageCommand=cmd(queuecommand,"On");
					ProfileWindowCloseMessageCommand=function(self,params)
						self:queuecommand("On");
					end;
				};

				LoadFont("_SubTitleXolonium")..{
					OnCommand=cmd(Center;addx,x[5];y,yPosFix -90;zoom,.39;diffuse,0,0,0,1;shadowlength,1;shadowcolor,1,1,1,1;visible,GAMESTATE:IsHumanPlayer(ARRAY[p]);horizalign,p == 1 and left or left;queuecommand,"Profile");
					ProfileCommand=function(self)
						if GAMESTATE:IsHumanPlayer(ARRAY[p]) then
							self:finishtweening():stopeffect();
							profile = PROFILEMAN:GetProfile(ARRAY[p]);

							if p == 1 then
								self:y(yPosFix+14);
							else
								self:y(yPosFix+14);
							end;
							self:settext(string.upper(profile:GetDisplayName()));
						end;				
					end;
					PlayerJoinedMessageCommand=cmd(queuecommand,"On");
					ProfileWindowCloseMessageCommand=function(self,params)
						self:queuecommand("On");
					end;

					ChangeOnlineNameProfileMessageCommand = function(self, params)
					    if params then
					        self:settext(params.name)
					    end
					end;
				};	


                    				--PROFILE TITLE
				Def.ActorFrame{
					Name="profileTitleActor";
					InitCommand=function(self)
						self:visible(false);
					end;

					OnCommand=function(self)		

						

		                if not GAMESTATE:IsSideJoined(ARRAY[p]) then
		                    self:visible(false);
		                    return;
		                end;

						if useProfileTitle then
							self:GetChild("profileTitleBack"):visible(true);
							self:GetChild("profileTitleFront"):visible(true);
							self:GetChild("profileTitleText"):visible(true);
							self:GetChild("profileTitleText"):settext(profileTitle);
							if #profileTitleImage > 0 then
								self:GetChild("imgPreviewProfileTitle"):Load(profileTitleImage);
							end;
							if frameProfileTitleImage ~= "" then
								self:GetChild("profileTitleBack"):visible(false);
								self:GetChild("profileTitleFront"):visible(false);
								self:GetChild("imgPreviewFrameProfileTitle"):Load(frameProfileTitleImage);
							end;
							
						else
							self:GetChild("profileTitleBack"):visible(false);
							self:GetChild("profileTitleFront"):visible(false);
							self:GetChild("imgPreviewFrameProfileTitle"):visible(false);
							self:GetChild("profileTitleText"):visible(false);
							self:GetChild("profileTitleText"):visible(false);
						end;
						self:diffusealpha(0);
						self:visible(true);
						self:linear(0.3);
						self:diffusealpha(1);
						

					end;


					CWOpenMessageCommand=function(self,params)
						if params.Player == ARRAY[p] then
							self:diffusealpha(0);	
						end;
					end;

					CWCloseMessageCommand=function(self,params)
						if params.Player == ARRAY[p] then
							self:diffusealpha(1);
						end;
					end;

					LoadActor(THEME:GetPathG("","profiles/profileTitle")) .. {
						Name="profileTitleBack";
						OnCommand=cmd(Center;zoom,.84;zoomx,.78;addx,x[7];animate,false;setstate,0;queuecommand,"Profile");
						ProfileCommand=function(self)
							
							if p == -1 then
								self:rotationy(180);
							end;

							self:y(yPosFix+37);


						end;
						PlayerJoinedMessageCommand=cmd(queuecommand,"On");
						ProfileWindowCloseMessageCommand=function(self,params)
							self:queuecommand("On");
						end;
					};	


					Def.Sprite{
						Name="imgPreviewProfileTitle";
						OnCommand=cmd(Center;zoom,.84;zoomx,.78;addx,x[7];queuecommand,"Profile");
						ProfileCommand=function(self)				 	
							if not GAMESTATE:IsEventMode() then								
								self:y(yPosFix+37);
							else
								self:y(yPosFix+37);
							end;
						 	
						 	self:zoom(0.385);
						end;
					};

					LoadActor(THEME:GetPathG("","profiles/backtProfileTitle")) .. {
						Name="profileTitleFront";
						OnCommand=cmd(Center;zoom,.84;zoomx,.78;addx,x[7];queuecommand,"Profile");
						ProfileCommand=function(self)
							
							if p == -1 then
								self:rotationy(180);
							end;

							self:y(yPosFix+37);


						end;
						PlayerJoinedMessageCommand=cmd(queuecommand,"On");
						ProfileWindowCloseMessageCommand=function(self,params)
							self:queuecommand("On");
						end;
					};	


					Def.Sprite{
						Name="imgPreviewFrameProfileTitle";
						OnCommand=cmd(Center;addx,x[7];queuecommand,"Profile");
						ProfileCommand=function(self)				 	
							if not GAMESTATE:IsEventMode() then								
								self:y(yPosFix+37);
							else
								self:y(yPosFix+37);
							end;
						 	
						 	self:zoom(0.78);
						end;
					};


					LoadFont("_XoloPlayer")..{
						Name="profileTitleText";
						OnCommand=cmd(Center;addx,x[8];zoom,.6;shadowlength,1;shadowcolor,0,0,0,1;horizalign,p == 1 and left or left;queuecommand,"Profile");
						ProfileCommand=function(self)
							if GAMESTATE:IsHumanPlayer(ARRAY[p]) then
								self:finishtweening():stopeffect();

								self:y(yPosFix+36);

								self:horizalign("center");
								self:maxwidth(280);
							end;				
						end;
						PlayerJoinedMessageCommand=cmd(queuecommand,"On");
						ProfileWindowCloseMessageCommand=function(self,params)
							self:queuecommand("On");
						end;
					};
				};

				--[[LoadFont("_XoloPlayer")..{
					OnCommand=cmd(Center;addx,x[9];;y,yPosFix-12;zoom,.75;shadowlength,1;shadowcolor,0,0,0,1;visible,false;horizalign,center;queuecommand,"Profile");
					ProfileCommand=function(self)
						self:finishtweening():stopeffect();
						if GAMESTATE:IsHumanPlayer(ARRAY[p]) then
							profile = PROFILEMAN:GetProfile(ARRAY[p]);
							local sTitle = profile:GetCustomTitle();
							if sTitle ~= nil and #sTitle > 0 then
								self:settext(string.upper(sTitle));
								self:visible(true);

								local nColorIndex = tonumber(profile:GetColorTitle()) or 0;
								-- Lua indexa arrays desde 1, GetColorTitle() da 0-15.
								local colorData = TitleColors[nColorIndex + 1] or TitleColors[1];

								if colorData.effect == "rainbow" then
									self:diffuse(color("#FFFFFF"));
									self:diffusetopedge(color("#FFFFFF"));
									self:rainbow();
									self:effectperiod(3);
								elseif colorData.effect == "shift" then
									self:diffuse(color(colorData.Color1));
									self:diffusetopedge(color(colorData.Color1));
									self:diffuseshift();
									self:effectcolor1(color(colorData.Color1));
									self:effectcolor2(color(colorData.Color2));
									self:effectperiod(1.2);
								else -- "normal": dos tonos fijos, como en la version anterior
									self:diffuse(color(colorData.Color2));
									self:diffusetopedge(color(colorData.Color1));
								end;
							else
								self:settext("");
								self:visible(false);
							end;
						else
							self:visible(false);
						end;
					end;
					PlayerJoinedMessageCommand=cmd(queuecommand,"On");
					ProfileWindowCloseMessageCommand=function(self,params)
						self:queuecommand("On");
					end;
				};	]]
				LoadFont("_XoloPlayer")..{
					OnCommand=cmd(Center;addx,x[9];;y,yPosFix-12;zoom,.75;shadowlength,1;shadowcolor,0,0,0,1;visible,false;horizalign,center;queuecommand,"Profile");
					ProfileCommand=function(self)
						self:finishtweening():stopeffect();
						if GAMESTATE:IsHumanPlayer(ARRAY[p]) then
							profile = PROFILEMAN:GetProfile(ARRAY[p]);
							local sTitle = profile:GetCustomTitle();
							if sTitle ~= nil and #sTitle > 0 then
								self:settext(string.upper(sTitle));
								self:visible(true);

								local nColorIndex = tonumber(profile:GetColorTitle()) or 0;
								
								local colorData = TitleColors[nColorIndex + 1] or TitleColors[1];

								if colorData.effect == "rainbow" then
									self:diffuse(color("#FFFFFF"));
									self:diffusetopedge(color("#FFFFFF"));
									self:rainbow();
									self:effectperiod(3);
								elseif colorData.effect == "shift" then
									self:diffuse(color(colorData.Color1));
									self:diffusetopedge(color(colorData.Color1));
									self:diffuseshift();
									self:effectcolor1(color(colorData.Color1));
									self:effectcolor2(color(colorData.Color2));
									self:effectperiod(1.2);
								else 
									self:diffuse(color(colorData.Color2));
									self:diffusetopedge(color(colorData.Color1));
								end;
							else
								-- Sin titulo custom: mostrar el ultimo titulo ganado (Titles.lua)
								local ownTitle = (type(TitleGetText) == "function") and TitleGetText(ARRAY[p]) or "";
								if ownTitle ~= "" then
									self:settext(string.upper(ownTitle));
									self:diffuse(color("#e4e712"));
									self:diffusetopedge(color("#ffffff"));
									self:visible(true);
								else
									self:settext("");
									self:visible(false);
								end;
							end;
						else
							self:visible(false);
						end;
					end;
					PlayerJoinedMessageCommand=cmd(queuecommand,"On");
					ProfileWindowCloseMessageCommand=function(self,params)
						self:queuecommand("On");
					end;
				};
			};

			-- Corazones [idea principal]
			--   No deberian existir.
			--   Pienso mas en el gameplay que en emular como funciona la piu arcade
			--   si que evitemos todo tipo de cosas que emulen el "arcade", queremos jugar sin parar como lo hacen los juegos de pc.
			--   arka

			-- igual quieren los corazones ¬¬
			-- not show hearts when in event mode.
			if not GAMESTATE:IsEventMode() then
				for h=1,5,1 do
					
					t[#t+1]=LoadActor(THEME:GetPathG("","ScreenSelectMusic/perfiles/scorazones")) .. {
						InitCommand=cmd(diffusealpha,1);
						OnCommand=function(self)
							self:Center():addx(x[6] + 15 * (h*p)):y(47):zoom(0.70):animate(false):setstate(0):visible(GAMESTATE:IsHumanPlayer(ARRAY[p]));
						end;
						OffCommand=function(self)
							self:linear(.4):addy(-200);
						end;
					};
				end;

				for h=1,PREFSMAN:GetPreference("SongsPerPlay"),1 do
					t[#t+1]=LoadActor(THEME:GetPathG("","ScreenSelectMusic/perfiles/scorazones")) .. {
						InitCommand=cmd(diffusealpha,0);
						OnCommand=function(self)
							self:Center():addx(x[6] + 15 * (h*p)):y(47):zoom(0.70):animate(false):setstate(1):visible(GAMESTATE:IsHumanPlayer(ARRAY[p])):diffuseshift():effectcolor1(color("1,1,1,1")):effectcolor2(color("1,1,1,1"));
							if SCREENMAN:GetTopScreen():GetName() == "ScreenSelectMusic" then
								self:queuecommand("Check");
							end;
							self:diffusealpha(0);
							if h <= GAMESTATE:GetNumStagesLeft(ARRAY[p]) then
								self:diffusealpha(1);
							end;
						end;
						CurrentSongChangedMessageCommand=cmd(finishtweening;queuecommand,"Check");
						CheckCommand=function(self)
							if SCREENMAN:GetTopScreen():GetSelectionState() ~= 'SelectingChannel' then
								
								if GAMESTATE:GetCurrentSong() ~= nil then
									local heart = GAMESTATE:GetCurrentSong():GetHearts();
									self:effectcolor2(color("1,1,1,1"));
									if GAMESTATE:GetNumStagesLeft(ARRAY[p])-h < heart then
									self:effectcolor2(color("1,0,0,0"));
									end;
									self:effectperiod(2);
								end;
							end;
						end;
						SelectChannelMessageCommand=cmd(finishtweening;effectcolor2,color("1,1,1,1"));
						ChannelChosenMessageCommand=cmd(finishtweening;queuecommand,"Check");
						PlayerJoinedMessageCommand=cmd(queuecommand,"On");
						OffCommand=function(self)
							self:linear(.4):addy(-200);
						end;
					};
				end;

				for h=1, PREFSMAN:GetPreference("SongsPerPlay"),1 do

					t[#t+1]=LoadActor(THEME:GetPathG("","ScreenSelectMusic/perfiles/scorazones")) .. {
						InitCommand=cmd(diffusealpha,0);
						OnCommand=cmd(diffusealpha,0;Center;addx,x[6] + 15 * (h*p);y,47;zoom,0.70;animate,false;setstate,1;visible,GAMESTATE:IsHumanPlayer(ARRAY[p]);queuecommand,"Check");
						CheckCommand=function(self)
							if GAMESTATE:GetCurrentSong() ~= nil then
								local heart = GAMESTATE:GetCurrentSong():GetHearts();
								if h < GAMESTATE:GetNumStagesLeft(ARRAY[p]) then
									self:diffusealpha(0);
								end;
							end;
						end;
						FakeRecoverHeartMessageCommand=function(self,params)
							if params.Player == ARRAY[p] then
								local heart = GAMESTATE:GetCurrentSong():GetHearts();						
								if h <= params.Hearts then	
									self:diffusealpha(1);
								end;
							end;
						end;
						
						RecoverHeartMessageCommand=function(self,params)
							if params.Player == ARRAY[p] then
								if GAMESTATE:GetCurrentSong() ~= nil then
									local heart = GAMESTATE:GetCurrentSong():GetHearts();						
									if h > GAMESTATE:GetNumStagesLeft(ARRAY[p]) and h <= GAMESTATE:GetNumStagesLeft(ARRAY[p]) + params.Hearts then	
										self:y(47):zoom(1):linear(0.5):zoom(0.70):y(47):diffusealpha(1);
									end;
								end;
							end;
						end;
						PlayerJoinedMessageCommand=cmd(queuecommand,"On");
						OffCommand=function(self)
							self:linear(.4):addy(-200);
						end;
					};
				end;
			end;

		end;
	end;

	return t;
end;


local t = Def.ActorFrame {};

t[#t+1] = GetUsb();

return t;