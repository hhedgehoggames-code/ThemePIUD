local t = Def.ActorFrame {};

local arrAvatars = GAMESTATE:GetAvatarFolder();
local arrSkinsUsb = GAMESTATE:GetSkinUsbFolder();
local arrDifficultyListPlugins = getDificultyListPlugins();
local arrEvaluationSkinMods = GetEvaluationSkinInstalled();
local arrFrameSkinMods = GetFrameSkinsInstalled();
local arrCwMods =getCommandWindowModList();
local arrInfoSchemes = getInfoSchemeModList();
local arrProfileHolderSkins = getProfileSkinsInstalled();
local arrWallpaperMods = getAllModsInstalledWithNone();

local optPlayerActive = {1,1};
local optEntered = {false,false};
local optExitReady = {false,false};

local avatarPlayerSelectedIndex = {"",""};
local tempAvatarPlayerSelectedIndex = {"",""};

local backgroundPlayerSelectedIndex = {"",""};
local tempBackgroundPlayerSelectedIndex = {"",""};

local pathDiffListPlugins = getPathDifficultyListPlugins();
local pathDiffListModPlugins = getDifficultyListModPath();
local difficultyListSelectedIndex = {"",""};
local tempDifficultyListSelectedIndex = {"",""};

local evaluationSkinModSelectedIndex = {"",""};
local tempEvaluationSkinModSelectedIndex = {"",""};

local frameSkinModSelectedIndex = {"",""};
local tempSkinModSelectionIndex = {"",""};

local CwModSelectedIndex = {"",""};
local tempCwModSelectionIndex = {"",""};

local infoSchemeSelectedIndex = {"",""};
local tempinfoSchemeSelectionIndex = {"",""};

local profileHolderSkinSelectedIndex = {"",""};
local tempProfileHolderSkinSelectedIndex = {"",""};

local pathWallpaperMods = getWallpaperModPath();
local wallpaperSelectedIndex = {"",""};
local tempWallpaperSelectedIndex = {"",""};

local actorSideMenuP1={};
local actorSideMenuP2={};

local menuGlobalActor;

--[[
local dataOptions=
{
	{order="1",name="banner",sideMenu_name="AVATAR",index=1,imgfile="text_opt_1.png",active=true,exit=false,lang_en="Select your profile banner",lang_es="Selecciona el banner de tu perfil",lang_pt="Selecione o banner para o seu perfil",lang_ko="프로필 배너를 선택하세요."},
	{order="2",name="background",sideMenu_name="BACKGROUND",index=2,imgfile="text_opt_2.png",active=true,exit=false,lang_en="Select your background profile",lang_es="Selecciona el fondo de tu perfil",lang_pt="Selecione o fundo do seu perfil",lang_ko="프로필 배경을 선택하세요."},
	{order="3",name="difficulty",sideMenu_name="DIFFICULTY LIST",index=3,imgfile="text_opt_3.png",active=true,exit=false,lang_en="Select your profile’s difficulty list type",lang_es="Selecciona el tipo de lista de dificultad para tu perfil",lang_pt="Selecione o tipo de lista de dificuldade para o seu perfil",lang_ko="곡의 채보 난이도 리스트 스타일을 선택하세요."},
	{order="4",name="evaluation",sideMenu_name="EVALUATION",index=4,imgfile="text_opt_4.png",active=true,exit=false,lang_en="Select your Evaluation screen style",lang_es="Selecciona el estilo para tu pantalla de evaluación.",lang_pt="Selecione o estilo para sua tela de avaliação",lang_ko="스테이지 평가 화면 스타일을 선택하세요."},
	{order="5",name="frame",sideMenu_name="FRAME SKIN",index=5,imgfile="text_opt_6.png",active=true,exit=false,lang_en="Select your Game frame skin",lang_es="Selecciona el skin de tu juego",lang_pt="Selecciona el skin de tu juego",lang_ko="게임 스킨을 선택하세요."},
	{order="6",name="exit",sideMenu_name="EXIT",index=6,imgfile="text_opt_5.png",active=true,exit=true,lang_en="Save and exit",lang_es="Guardar y salir",lang_pt="Save and exit",lang_ko="저장 & 나가기"},	
};
]]
local dataOptions=
{
	{order="1",name="banner",sideMenu_name="AVATAR",index=1,imgfile="text_opt_1.png",active=true,exit=false,lang_en="Select your profile banner",lang_es="Selecciona el banner de tu perfil",lang_pt="Selecione o banner para o seu perfil",lang_ko="프로필 배너를 선택하세요."},
	{order="2",name="background",sideMenu_name="BACKGROUND",index=2,imgfile="text_opt_2.png",active=true,exit=false,lang_en="Select your background profile",lang_es="Selecciona el fondo de tu perfil",lang_pt="Selecione o fundo do seu perfil",lang_ko="프로필 배경을 선택하세요."},
	{order="3",name="profileskin",sideMenu_name="PROFILE SKIN",index=9,imgfile="text_opt_9.png",active=true,exit=false,lang_en="Select your Profile Holder skin",lang_es="Selecciona tu marco de perfil",lang_pt="-",lang_ko="-"},	
	{order="4",name="difficulty",sideMenu_name="DIFFICULTY LIST",index=3,imgfile="text_opt_3.png",active=true,exit=false,lang_en="Select your profile’s difficulty list type",lang_es="Selecciona el tipo de lista de dificultad para tu perfil",lang_pt="Selecione o tipo de lista de dificuldade para o seu perfil",lang_ko="곡의 채보 난이도 리스트 스타일을 선택하세요."},
	{order="5",name="evaluation",sideMenu_name="EVALUATION",index=4,imgfile="text_opt_4.png",active=true,exit=false,lang_en="Select your Evaluation screen style",lang_es="Selecciona el estilo para tu pantalla de evaluación.",lang_pt="Selecione o estilo para sua tela de avaliação",lang_ko="스테이지 평가 화면 스타일을 선택하세요."},
	{order="6",name="frame",sideMenu_name="FRAME SKIN",index=5,imgfile="text_opt_6.png",active=true,exit=false,lang_en="Select your Game frame skin",lang_es="Selecciona el skin de tu juego",lang_pt="Selecciona el skin de tu juego",lang_ko="게임 스킨을 선택하세요."},
	{order="7",name="cw",sideMenu_name="COMMAND WINDOW",index=6,imgfile="text_opt_7.png",active=true,exit=false,lang_en="Select your Command Window Mod",lang_es="Selecciona tu ventana de comandos",lang_pt="-",lang_ko="-"},	
	{order="8",name="infoscheme",sideMenu_name="INFO SCHEME",index=7,imgfile="text_opt_8.png",active=true,exit=false,lang_en="Select your Info Scheme skin",lang_es="Selecciona tu Info Scheme skin",lang_pt="-",lang_ko="-"},	
	{order="9",name="ThemeOptions",sideMenu_name="THEME OPTIONS",index=10,imgfile="text_opt_10.png",active=true,exit=false,lang_en="Theme Options",lang_es="Opciones del tema",lang_pt="-",lang_ko="-"},
	{order="10",name="profileTitle",sideMenu_name="PROFILE TITLE",index=11,imgfile="text_opt_11.png",active=true,exit=false,lang_en="Player Title for this profile",lang_es="Titulo del jugador para este perfil",lang_pt="-",lang_ko="-"},	
	{order="11",name="wallpapers",sideMenu_name="WALLPAPER",index=12,imgfile="text_opt_12.png",active=true,exit=false,lang_en="Add a Wallpaper screen at loading times",lang_es="Agrega un wallpaper en los tiempos de carga",lang_pt="-",lang_ko="-"},
	{order="12",name="exit",sideMenu_name="EXIT",index=8,imgfile="text_opt_5.png",active=true,exit=true,lang_en="Save and exit",lang_es="Guardar y salir",lang_pt="Save and exit",lang_ko="저장 & 나가기"},	
};




local avatar_list= {};
local background_list= {};

--we check for the theme options if any.
local themeOptionsEnabled = false;
local themeOptionsRegistered = getRegisteredThemeOptions();
local themeOptionsNames = {};
local themeOptionSelectedIndex = {"",""};
local tempthemeOptionSelectedIndex = {"",""};

if #themeOptionsRegistered > 0 then
	dataOptions[9]["active"] = true;
	themeOptionsEnabled = true;
	for i=1,#themeOptionsRegistered do
		table.insert(themeOptionsNames,themeOptionsRegistered[i]["name"]);
	end;
else
	dataOptions[9]["active"] = false;
end;

--wallpapers
--only if there is no wallpaper mods installed.
if #arrWallpaperMods == 1 then
	dataOptions[11]["active"] = false;
end;


--PROFILE TITLES
local profileTitleSelectedIndex = {"",""};
local tempProfileTitleIndex = {"",""};
--inside a option
local profileTitleInnerSelectedIndex = {"",""};
local tempProfileTitleInnerIndex = {"",""};

local isInInnerProfileTitleOption = {false,false};

local titlesModsInstalled = getProfileTitlesModInstalled();

local profileTitlesAvailable=true;
if #titlesModsInstalled == 0 then
	profileTitlesAvailable=false;
	dataOptions[10]["active"] = false;
end;

local titlesPlayer1Mods = {};
local titlesPlayer2Mods = {};

local posSelectedTitle = {
	{x=-30,y=-80,zoom=1},
	{x=-15,y=-39,zoom=1},

	{x=0,y=0,zoom=1},

	{x=15,y=39,zoom=1},
	{x=30,y=80,zoom=1},
};
--


--avatars 
for i=1,#arrAvatars do
	table.insert(avatar_list, {file=arrAvatars[i], display_name="Avatar " .. i } );
end;

--backgrounds
for i=1,#arrSkinsUsb do
	table.insert(background_list, {file=arrSkinsUsb[i], display_name="Background " .. i } );
end;

function reseAlltActorSideMenu(playerNum)
	if playerNum==1 then
		for i=1,#actorSideMenuP1 do
			actorSideMenuP1[i]:diffusealpha(0.45);
		end;
	end;
	if playerNum==2 then
		for i=1,#actorSideMenuP2 do
			actorSideMenuP2[i]:diffusealpha(0.45);
		end;
	end;
end;

function setPosActorSideMenu(playerNum,pos)
	if playerNum==1 then
		actorSideMenuP1[pos]:diffusealpha(1);
	end;
	if playerNum==2 then
		actorSideMenuP2[pos]:diffusealpha(1);
	end;
end;


function getLangActive()
	local langGame = gLANG();
	local langSelected = "en";
	if langGame == "" then
		langSelected = "es";
	elseif langGame == "EN" then
		langSelected = "en"
	elseif langGame == "PT" then
		langSelected = "pt";
	else
		langSelected = "en"
	end;

	return langSelected;
end;

-- Maybe move into _fallback/scripts ?? because it will repeat in almost everything
function Actor:LoadUsbSkin(filename)
	local dir = "/UsbSkins/";
	if string.find(filename, "_video%.png") then
		local videoFile = string.gsub(filename, ".png", ".mp4");
		if FILEMAN:DoesFileExist(dir .. videoFile) then
			return self:Load(dir .. videoFile);
		end;
	end;
	
	return self:Load(dir .. filename);
end;

function createProfileEditor(player)

	--we get the titles for this player
	if player == PLAYER_1 then
		titlesPlayer1Mods = getAllTitlesRegistered(PLAYER_1);
	else		
		titlesPlayer2Mods = getAllTitlesRegistered(PLAYER_2);
	end;

	local optIndexPlayer = 1;
	if player == PLAYER_1 then
		optIndexPlayer = 1;
	else
		optIndexPlayer = 2;
	end;


	local xBase=0;
	local yBase=SCREEN_CENTER_Y+20;	
	local zoomBase=1;

	if player == PLAYER_1 then
		xBase = SCREEN_CENTER_X - 300;
	else
		xBase = SCREEN_CENTER_X + 300;
	end;

	--arrow Positions
	local arrLX=-160;
	local arrRX=160;

	--preview Y base
	local yPreviewProfile = -250;

	local playerOptionMenu = Def.ActorFrame {

		OnCommand=function(self)
			self:x(xBase);
			self:y(yBase);
			self:zoom(zoomBase);
			local langSelected = getLangActive();

			--we load the default things for the preview
			local this = self:GetChildren();

			this.descOptions:settext(dataOptions[1]["lang_"..langSelected]);
			this.avatarImg:Load(THEME:GetPathG("","profiles/base_profile.png"));
			this.backgroundImg:Load(THEME:GetPathG("","profiles/b_guest_1.png"));

			--now we load everything from the player.
			local profile = PROFILEMAN:GetProfile(player);
			local avatarProfile = profile:GetAvatarFile();
			local backgroundProfile = profile:GetSkinUsbFile();
			local profileName = profile:GetDisplayName();

			--Text Name preview
			this.textPlayerName:settext(profileName);



			--Banner preview
			--we save to a global because we will use this data later.
			local avatarOk = false;
			for i=1,#avatar_list do
				local avatarNorm = string.gsub(avatarProfile, "/Avatars/", "");
				if avatar_list[i]["file"] == avatarNorm then
					avatarPlayerSelectedIndex[optIndexPlayer] = i;
					tempAvatarPlayerSelectedIndex[optIndexPlayer] = i;
					avatarOk = true;
				end;
			end;

			if avatarOk == false then
					avatarPlayerSelectedIndex[optIndexPlayer] = 1;
					tempAvatarPlayerSelectedIndex[optIndexPlayer] = 1;
			end;


			--Background preview
			local BackgroundOk = false;
			for i=1,#background_list do				
				local backgroundNorm = string.gsub(backgroundProfile, "/UsbSkins/", "");
				if background_list[i]["file"] == backgroundNorm then
					backgroundPlayerSelectedIndex[optIndexPlayer] = i;
					tempBackgroundPlayerSelectedIndex[optIndexPlayer] = i;
					BackgroundOk = true;
				end;
			end;

			if BackgroundOk == false then
					backgroundPlayerSelectedIndex[optIndexPlayer] = 1;
					tempBackgroundPlayerSelectedIndex[optIndexPlayer] = 1;
			end;

			--Difficulty preview
			local diffListPlayer = getCustomOptionValuePlayer(player,"difficultyListMode");
			local defaultIdDiffList = 1;
			local difListOk=false;

			if diffListPlayer == nil or #diffListPlayer == 0 then
				diffListPlayer = defaultDifficultyListSkin();
			end;

			for i=1,#arrDifficultyListPlugins do

				if arrDifficultyListPlugins[i] == defaultDifficultyListSkin() then
					defaultIdDiffList = i;
				end;

				if arrDifficultyListPlugins[i] == diffListPlayer then
					difficultyListSelectedIndex[optIndexPlayer] = i;
					tempDifficultyListSelectedIndex[optIndexPlayer] = i;
					difListOk = true;
				end;

			end;
			if difListOk == false then
					difficultyListSelectedIndex[optIndexPlayer] = defaultIdDiffList;
					tempDifficultyListSelectedIndex[optIndexPlayer] = defaultIdDiffList;
			end;
			local procDiffListNomPlugin =removeExternalInternalTagPlugin(diffListPlayer);
			this.difficultyListActor:GetChild("nomDiffPlugin"):settext(procDiffListNomPlugin);			

			--left and right names
			local difListActualTemp = tempDifficultyListSelectedIndex[optIndexPlayer];
			local leftDiffListIndex=1;
			local rightDiffListIndex=1;

			if #arrDifficultyListPlugins == 1 then
					leftDiffListIndex = 1;
					rightDiffListIndex = 1;
			else
				if difListActualTemp == 1 then
					leftDiffListIndex = #arrDifficultyListPlugins;
					rightDiffListIndex = 2;
				elseif difListActualTemp == #arrDifficultyListPlugins then
					leftDiffListIndex = #arrDifficultyListPlugins-1;
					rightDiffListIndex = 1;
				else
					leftDiffListIndex = difListActualTemp-1;
					rightDiffListIndex = difListActualTemp+1;
				end;	
			end;

			this.difficultyListActor:GetChild("nomDiffPluginLeft"):settext(arrDifficultyListPlugins[leftDiffListIndex]);
			this.difficultyListActor:GetChild("nomDiffPluginRight"):settext(arrDifficultyListPlugins[rightDiffListIndex]);
			this.difficultyListActor:GetChild("totalDiffListCounter"):settext(tempDifficultyListSelectedIndex[optIndexPlayer].." / "..#arrDifficultyListPlugins);






			--Evaluation
			local evaluationSkinPlayer = getCustomOptionValuePlayer(player,"evaluationSkin");
			local defaultIdEvaluationSkin = 1; --id for the default skin on the list.
			local evaluationSkinListOk = false; -- if the player has the thing, if not, we get the default one

			if evaluationSkinPlayer == nil or #evaluationSkinPlayer == 0 then
				evaluationSkinPlayer = GetDefaultEvaluationSkinName();
			end;

			for i = 1,#arrEvaluationSkinMods do

				if GetDefaultEvaluationSkinName() == arrEvaluationSkinMods[i] then
					defaultIdEvaluationSkin = i; --default id on the list.
				end;

				--player skin found.
				if arrEvaluationSkinMods[i] == evaluationSkinPlayer then 
					evaluationSkinModSelectedIndex[optIndexPlayer] = i;
					tempEvaluationSkinModSelectedIndex[optIndexPlayer] = i;
					evaluationSkinListOk = true;
				end;

			end;

			--nothing found, we put the default one.
			if evaluationSkinListOk == false then
				evaluationSkinModSelectedIndex[optIndexPlayer] = defaultIdEvaluationSkin;
				tempEvaluationSkinModSelectedIndex[optIndexPlayer] = defaultIdEvaluationSkin;
			end;

			this.evaluationSkinListActor:GetChild("nomEvaluationSkin"):settext(evaluationSkinPlayer);


			local evaluationSkinListActualTemp = tempEvaluationSkinModSelectedIndex[optIndexPlayer];
			local leftEvalListIndex=1;
			local rightEvalListIndex=1;

			if #arrEvaluationSkinMods == 1 then
					leftEvalListIndex = 1;
					rightEvalListIndex = 1;
			else
				if evaluationSkinListActualTemp == 1 then--
					leftEvalListIndex = #arrEvaluationSkinMods;
					rightEvalListIndex = 2;
				elseif evaluationSkinListActualTemp == #arrEvaluationSkinMods then
					leftEvalListIndex = #arrEvaluationSkinMods-1;
					rightEvalListIndex = 1;
				else
					leftEvalListIndex = evaluationSkinListActualTemp-1;
					rightEvalListIndex = evaluationSkinListActualTemp+1;
				end;	
			end;

			local procLeftTextEvalList = string.gsub(arrEvaluationSkinMods[leftEvalListIndex], "i_", "");
			procLeftTextEvalList = string.gsub(procLeftTextEvalList, "e_", "");

			local procRightTextEvalList = string.gsub(arrEvaluationSkinMods[rightEvalListIndex], "i_", "");
			procRightTextEvalList = string.gsub(procRightTextEvalList, "e_", "");

			this.evaluationSkinListActor:GetChild("nomEvaluationSkinLeft"):settext(procLeftTextEvalList);
			this.evaluationSkinListActor:GetChild("nomEvaluationSkinRight"):settext(procRightTextEvalList);
			this.evaluationSkinListActor:GetChild("totalEvaluationCounter"):settext(tempEvaluationSkinModSelectedIndex[optIndexPlayer].." / "..#arrEvaluationSkinMods);


			--Profile Holder Skin
			local profileHolderSkinPlayer = getCustomOptionValuePlayer(player,"profileSkin");
			local defaultIdProfileHolderSkin = 1;
			local profileHolderSkinOk = false;

			if profileHolderSkinPlayer == nil or #profileHolderSkinPlayer == 0 then
				profileHolderSkinPlayer = getDefaultProfileSkin();
			end;

			for i=1,#arrProfileHolderSkins do
				if getDefaultProfileSkin() == arrProfileHolderSkins[i] then
					defaultIdProfileHolderSkin = i;
				end;

				if arrProfileHolderSkins[i] == profileHolderSkinPlayer then
					profileHolderSkinSelectedIndex[optIndexPlayer] = i;
					tempProfileHolderSkinSelectedIndex[optIndexPlayer] = i;
					profileHolderSkinOk = true;
					break;
				end;				
			end;

			if profileHolderSkinOk == false then
				profileHolderSkinSelectedIndex[optIndexPlayer] = defaultIdProfileHolderSkin;
				tempProfileHolderSkinSelectedIndex[optIndexPlayer] = defaultIdProfileHolderSkin;	
			end;



			--FrameSkin
			local frameSkinPlayer = getCustomOptionValuePlayer(player,"frameSkin");
			local defaultIdFrameSkin = 1;
			local frameSkinOk = false;

			if frameSkinPlayer == nil or #frameSkinPlayer == 0 then
				frameSkinPlayer = getDefaultFrameSkin();
			end;

			for i =1,#arrFrameSkinMods do

				-- we get the id for the default frame.
				if getDefaultFrameSkin() == arrFrameSkinMods[i] then
					defaultIdFrameSkin = i;
				end;

				-- we found the player skin.
				if arrFrameSkinMods[i] == frameSkinPlayer then
					frameSkinModSelectedIndex[optIndexPlayer] = i;
					tempSkinModSelectionIndex[optIndexPlayer] = i;
					frameSkinOk = true;
					break;
				end;
			end;

			-- if we find nothing , we selecte the default one.
			if frameSkinOk == false then
					frameSkinModSelectedIndex[optIndexPlayer] = defaultIdFrameSkin;
					tempSkinModSelectionIndex[optIndexPlayer] = defaultIdFrameSkin;
			end;

			-- we need to process the name...
			this.frameSkinListActor:GetChild("nomFrameSkin"):settext(frameSkinPlayer);		


			local farmeSkinListActualTemp = tempSkinModSelectionIndex[optIndexPlayer];
			local leftFrameListIndex=1;
			local rightFrameListIndex=1;

			if #arrFrameSkinMods == 1 then
					leftFrameListIndex = 1;
					rightFrameListIndex = 1;
			else
				if farmeSkinListActualTemp == 1 then--
					leftFrameListIndex = #arrFrameSkinMods;
					rightFrameListIndex = 2;
				elseif farmeSkinListActualTemp == #arrFrameSkinMods then
					leftFrameListIndex = #arrFrameSkinMods-1;
					rightFrameListIndex = 1;
				else
					leftFrameListIndex = farmeSkinListActualTemp-1;
					rightFrameListIndex = farmeSkinListActualTemp+1;
				end;	
			end;

			local procLeftTextFrameList = string.gsub(arrFrameSkinMods[leftFrameListIndex], "i_", "");
			procLeftTextFrameList = string.gsub(procLeftTextFrameList, "e_", "");

			local procRightTextFrameList = string.gsub(arrFrameSkinMods[rightFrameListIndex], "i_", "");
			procRightTextFrameList = string.gsub(procRightTextFrameList, "e_", "");			

			this.frameSkinListActor:GetChild("nomFrameSkinLeft"):settext(procLeftTextFrameList);
			this.frameSkinListActor:GetChild("nomFrameSkinRight"):settext(procRightTextFrameList);
			this.frameSkinListActor:GetChild("totalFrameCounter"):settext(tempSkinModSelectionIndex[optIndexPlayer].." / "..#arrFrameSkinMods);


			--Command Windows
			local cwPlayer = getCustomOptionValuePlayer(player,"commandWindowMod");
			local defaultIdCw = 1;
			local cwModOk = false;

			if cwPlayer == nil or #cwPlayer == 0 then
				cwPlayer ="default";
			end;

			this.CommandWindowListActor:GetChild("nomCwSkin"):settext(cwPlayer);

			--search for the default ID
			for i=1,#arrCwMods do
				--default id
				if arrCwMods[i] == default then
					defaultIdCw = i;
				end;
				--player id
				if arrCwMods[i] == cwPlayer then
					CwModSelectedIndex[optIndexPlayer] = i;
					tempCwModSelectionIndex[optIndexPlayer] = i;
					cwModOk = true;
					break;
				end;
			end;

			if cwModOk == false then
				CwModSelectedIndex[optIndexPlayer] = defaultIdCw;
				tempCwModSelectionIndex[optIndexPlayer] = defaultIdCw;
			end;

			local actualSelectedCwMod = tempCwModSelectionIndex[optIndexPlayer];
			local leftCwMod = 1;
			local rightCwMod = 1;

			if #arrCwMods == 1 then
				leftCwMod = 1;
				rightCwMod = 1;
			else
				if actualSelectedCwMod == 1 then
					leftCwMod = #arrCwMods;
					rightCwMod = 2;
				elseif actualSelectedCwMod == #arrCwMods then
					leftCwMod = #arrCwMods - 1;
					rightCwMod = 1;
				else
					leftCwMod = actualSelectedCwMod - 1;
					rightCwMod = actualSelectedCwMod + 1;
				end;
			end;

			this.CommandWindowListActor:GetChild("nomCwLeft"):settext(arrCwMods[leftCwMod]);			
			this.CommandWindowListActor:GetChild("nomCwRight"):settext(arrCwMods[rightCwMod]);	
			this.CommandWindowListActor:GetChild("totalFrameCounter"):settext(tempCwModSelectionIndex[optIndexPlayer].." / "..#arrCwMods);		


			--InfoScheme
			local infoSchemePlayer = getCustomOptionValuePlayer(player,"infoSchemeSkin");
			local defaultIdScheme = 1;
			local schemeModOk = false;

			if infoSchemePlayer == nil or #infoSchemePlayer == 0 then
				infoSchemePlayer="default";
			end;

			this.InfoSchemeListActor:GetChild("nomISchemeSkin"):settext("infoSchemePlayer");
			for i=1,#arrInfoSchemes do
				if arrInfoSchemes[i] == "default" then
					defaultIdScheme = i;
				end;

				if arrInfoSchemes[i] == infoSchemePlayer then
					infoSchemeSelectedIndex[optIndexPlayer] = i;
					tempinfoSchemeSelectionIndex[optIndexPlayer] = i;
					schemeModOk = true;
					break;
				end;
			end;

			if schemeModOk == false then
				infoSchemeSelectedIndex[optIndexPlayer] = defaultIdScheme;
				tempinfoSchemeSelectionIndex[optIndexPlayer] = defaultIdScheme;
			end;

			local actualSelectedScehemeSkinMod = tempinfoSchemeSelectionIndex[optIndexPlayer];
			local leftSchemeMod = 1;
			local rightSchemeMod = 1;

			if #arrInfoSchemes == 1 then
				leftSchemeMod=1;
				rightSchemeMod=1;
			else
				if actualSelectedScehemeSkinMod == 1 then
					leftSchemeMod=#arrInfoSchemes;
					rightSchemeMod=2;
				elseif actualSelectedScehemeSkinMod == #arrInfoSchemes then
					leftSchemeMod=#arrInfoSchemes - 1;
					rightSchemeMod= 1;
				else
					leftSchemeMod=actualSelectedScehemeSkinMod - 1;
					rightSchemeMod=actualSelectedScehemeSkinMod + 1;
				end;
			end;

			this.InfoSchemeListActor:GetChild("nomISchemeLeft"):settext(arrInfoSchemes[leftSchemeMod]);			
			this.InfoSchemeListActor:GetChild("nomISchemeRight"):settext(arrInfoSchemes[rightSchemeMod]);
			this.InfoSchemeListActor:GetChild("totalFrameCounterIScheme"):settext(tempinfoSchemeSelectionIndex[optIndexPlayer].." / "..#arrInfoSchemes);

			--
			if #themeOptionsNames > 0 then
				themeOptionSelectedIndex[optIndexPlayer] = 1;
				tempthemeOptionSelectedIndex[optIndexPlayer] = 1;
			end;

			--Profile Titles
			local playerList = {};
			if player == PLAYER_1 then
				playerList = titlesPlayer1Mods;
			else
				playerList = titlesPlayer2Mods;
			end;

			local hasTitleSelected = false;

			if profileTitlesAvailable == false then
				this.profileTitleHeaderActorFrame:visible(false);
			else
				if #playerList > 0 then
					--outside option
					local playerProfileTitleListSelected = getCustomOptionValuePlayer(player,"profileTitleMod");

					local idSelectedTitleList = 0;
					if playerProfileTitleListSelected~= nil and #playerProfileTitleListSelected > 0 then
						--search for the id.					
						for i=1,#playerList do
							if playerList[i]["mod"]:lower() == playerProfileTitleListSelected:lower() then
								idSelectedTitleList = i;
								break;
							end;
						end;
					end;

					if idSelectedTitleList == 0 then
						profileTitleSelectedIndex[optIndexPlayer] = 1;
					else
						profileTitleSelectedIndex[optIndexPlayer] = idSelectedTitleList;
					end;
					tempProfileTitleIndex[optIndexPlayer] = 1;


					--inside a option
					local profileTitleIdSelectedPlayer = getCustomOptionValuePlayer(player,"profileTitleModId");
					if profileTitleIdSelectedPlayer == 0 then 
						profileTitleInnerSelectedIndex[optIndexPlayer] = 0;	
						tempProfileTitleInnerIndex[optIndexPlayer] = 1;
					else
						hasTitleSelected = true;
						profileTitleInnerSelectedIndex[optIndexPlayer] = profileTitleIdSelectedPlayer;	
						tempProfileTitleInnerIndex[optIndexPlayer] = profileTitleIdSelectedPlayer;
						
					end;
				end;				
			end;

			--wallpapers
			if #arrWallpaperMods > 0 then

				local wallpaperModPlayer = getCustomOptionValuePlayer(player,"wallpaper");
				local defaultWallpaperModId = 1;
				local wallpaperOk = false;

				if wallpaperModPlayer == nil or #wallpaperModPlayer == 0 then
					wallpaperModPlayer="none";
				end;

				this.wallpaperActor:GetChild("nomWallpaperSkin"):settext(wallpaperModPlayer);

				--fill the init data.
				for i=1,#arrWallpaperMods do
					if arrWallpaperMods[i] == wallpaperModPlayer then
						wallpaperSelectedIndex[optIndexPlayer] = i;
						tempWallpaperSelectedIndex[optIndexPlayer] = i;
						wallpaperOk = true;
						break;
					end;
				end;

				if wallpaperOk == false then
					wallpaperSelectedIndex[optIndexPlayer] = 1;
					tempWallpaperSelectedIndex[optIndexPlayer] = 1;
				end;		
			end;

			--task
			self:queuecommand("reloadAvatar");
			self:queuecommand("reloadBackground");
			self:queuecommand("reloadDiffList");
			self:queuecommand("reloadEvaluationSkin");
			self:queuecommand("reloadFrameSkin");
			self:queuecommand("reloadCwMod");
			self:queuecommand("reloadSchemeMod");
			self:queuecommand("reloadWallpapers")

			self:queuecommand("reloadThemeOptions");
			self:queuecommand("reloadProfileTitles");
			if hasTitleSelected then
				self:queuecommand("reloadSelectedPreviewProfileTitle");
			end;

		end;

		reloadWallpapersCommand=function(self)
			local this = self:GetChildren();

			--left and right names
			local actualWallpaperTemp = tempWallpaperSelectedIndex[optIndexPlayer];
			local leftWallpaperIndex=1;
			local rightWallpaperIndex=1;

			if #arrWallpaperMods == 1 then
				leftWallpaperIndex=1;
			 	rightWallpaperIndex=1;
			else
				if actualWallpaperTemp == 1 then
					leftWallpaperIndex=#arrWallpaperMods;
				 	rightWallpaperIndex=2;
				elseif actualWallpaperTemp == #arrWallpaperMods then
					leftWallpaperIndex=#arrWallpaperMods - 1;
				 	rightWallpaperIndex=1;
				else
					leftWallpaperIndex=actualWallpaperTemp - 1;
				 	rightWallpaperIndex=actualWallpaperTemp + 1;
				end;
			end;

			local leftTextItem = arrWallpaperMods[leftWallpaperIndex];
			local rightTextItem = arrWallpaperMods[rightWallpaperIndex];
			local centerTextItem = arrWallpaperMods[actualWallpaperTemp];

			this.wallpaperActor:GetChild("nomWallpaperLeft"):settext(string.upper(leftTextItem));
			this.wallpaperActor:GetChild("nomWallpaperRight"):settext(string.upper(rightTextItem));
			this.wallpaperActor:GetChild("nomWallpaperSkin"):settext(string.upper(centerTextItem));

			if leftWallpaperIndex == wallpaperSelectedIndex[optIndexPlayer] then
				this.wallpaperActor:GetChild("selectedWallpaperLeft"):setstate(1);
			else 
				this.wallpaperActor:GetChild("selectedWallpaperLeft"):setstate(0);
			end;

			if rightWallpaperIndex == wallpaperSelectedIndex[optIndexPlayer] then
				this.wallpaperActor:GetChild("selectedWallpaperRight"):setstate(1);
			else 
				this.wallpaperActor:GetChild("selectedWallpaperRight"):setstate(0);
			end;

			if actualWallpaperTemp == wallpaperSelectedIndex[optIndexPlayer] then
				this.wallpaperActor:GetChild("selectedWallpaperSkin"):setstate(1);
				this.wallpaperActor:GetChild("selectedWallpaperImageHolder"):diffusealpha(1);
			else 
				this.wallpaperActor:GetChild("selectedWallpaperSkin"):setstate(0);
				this.wallpaperActor:GetChild("selectedWallpaperImageHolder"):diffusealpha(0);
			end;


			--this.difficultyListActor:GetChild("totalDiffListCounter"):settext(tempDifficultyListSelectedIndex[optIndexPlayer].." / "..#arrDifficultyListPlugins);
			--preview image
			--if "none" is the option, the image is a default one, and if there is no image for the prewiew, we use the no background one.
			if centerTextItem == "none" then
				this.wallpaperActor:GetChild("previewWallpaper"):Load(THEME:GetPathG("", "none_wallpaper.png"));
			else
				--we check if the img of this mod exist. pathWallpaperMods
				if FILEMAN:DoesFileExist(pathWallpaperMods..centerTextItem.."/preview.png") then
					this.wallpaperActor:GetChild("previewWallpaper"):Load(pathWallpaperMods..centerTextItem.."/preview.png");	
				else
					this.wallpaperActor:GetChild("previewWallpaper"):Load(THEME:GetPathG("", "nopreview_wallpaper.png"));	
				end;
			end;

		end;

		reloadProfileTitlesCommand=function(self)
			local this = self:GetChildren();
			local playerList = {};
			if player == PLAYER_1 then
				playerList = titlesPlayer1Mods;
			else
				playerList = titlesPlayer2Mods;
			end;

			--Central name
			local nomCentralOption = playerList[tempProfileTitleIndex[optIndexPlayer]]["mod"];
			--left and right names.
			local profileTitleActualTemp = tempProfileTitleIndex[optIndexPlayer];
			local leftName = 1;
			local rightName = 1;

			if #playerList > 1 then
				if profileTitleActualTemp == 1 then
					leftName = #playerList;
					rightName = 2;
				elseif profileTitleActualTemp == #playerList then
					leftName = #playerList-1;
					rightName = 1;
				else
					leftName = profileTitleActualTemp-1;
					rightName = profileTitleActualTemp+1;
				end;
			end;

			--assign names.
			this.ProfileTitlesActor:GetChild("nomModActorFrame"):GetChild("nomModOptionLeft"):settext(playerList[leftName]["mod"]);
			this.ProfileTitlesActor:GetChild("nomModActorFrame"):GetChild("nomModOptionRight"):settext(playerList[rightName]["mod"]);
			this.ProfileTitlesActor:GetChild("nomModActorFrame"):GetChild("nomModOption"):settext(nomCentralOption);
		end;

		reloadProfileListTitlesCommand=function(self)
			--here we load the list for the submenu.. oh fuck..
			local this = self:GetChildren();
			local playerList = {};
			if player == PLAYER_1 then
				playerList = titlesPlayer1Mods;

			else
				playerList = titlesPlayer2Mods;
			end;

			--find id and extract info.
			local subListName = playerList[tempProfileTitleIndex[optIndexPlayer]]["mod"];
			--local subListNameOnProfile = 
			local subListTitles = playerList[tempProfileTitleIndex[optIndexPlayer]]["data"];

			local listUnlockData = playerList[tempProfileTitleIndex[optIndexPlayer]]["unlocked"].."/"..playerList[tempProfileTitleIndex[optIndexPlayer]]["total"];
			this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("ModNameSelected"):settext(subListName);
			this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("unlockTotalsTitles"):settext(listUnlockData);

			--we need to load all things here, even those who are locked with their icon.
			local subListIdSelectedTemp = tempProfileTitleInnerIndex[optIndexPlayer];

			--assign the data
			local u2Name = "";
			local u1Name = "";
			local centerName = "";
			local d1Name = "";
			local d2Name = "";

			local opu2 = 0;
			local opu1 = 0;
			local opd1 = 0;
			local opd2 = 0;

			if #subListTitles == 1 then
				u2Name = subListTitles[1]["title"];
				u1Name = subListTitles[1]["title"];
				centerName = subListTitles[1]["title"];
				d1Name = subListTitles[1]["title"];
				d2Name = subListTitles[1]["title"];
			elseif #subListTitles == 2 then
				if subListIdSelectedTemp == 2 then
					opu2 = 2;
					opu1 = 1;
					opd1 = 1;
					opd2 = 2;
				elseif subListIdSelectedTemp == 1 then
					opu2 = 1;
					opu1 = 2;
					opd1 = 2;
					opd2 = 1;
				end;
			elseif #subListTitles == 3 then

				if (subListIdSelectedTemp - 1) == 0 then
					opu2 = 2;
					opu1 = 3;
					opd1 = 2;
					opd2 = 3;
				elseif (subListIdSelectedTemp - 1) == 1 then
					opu2 = 3;
					opu1 = 1;
					opd1 = 3;
					opd2 = 1;
				elseif (subListIdSelectedTemp - 1) == 2 then
					opu2 = 1;
					opu1 = 2;
					opd1 = 1;
					opd2 = 2;
				end;
			elseif #subListTitles == 4 then
				if (subListIdSelectedTemp - 1) == 0 then
					opu2 = 3;
					opu1 = 4;
					opd1 = 2;
					opd2 = 3;
				elseif (subListIdSelectedTemp - 1) == 1 then
					opu2 = 4;
					opu1 = 1;
					opd1 = 2;
					opd2 = 3;
				elseif (subListIdSelectedTemp - 1) == 2 then
					opu2 = 1;
					opu1 = 2;
					opd1 = 4;
					opd2 = 1;
				elseif (subListIdSelectedTemp - 1) == 3 then
					opu2 = 2;
					opu1 = 3;
					opd1 = 1;
					opd2 = 2;
				end;
			elseif #subListTitles >= 5 then
				if (subListIdSelectedTemp - 1) == 0 then -- 1/50
					opu2 = #subListTitles-1;
					opu1 = #subListTitles;
					opd1 = subListIdSelectedTemp+1;
					opd2 = subListIdSelectedTemp+2;
				elseif (subListIdSelectedTemp - 1) == 1 then -- 2/50
					opu2 = #subListTitles;
					opu1 = 1;
					opd1 = subListIdSelectedTemp+1;
					opd2 = subListIdSelectedTemp+2;

				elseif subListIdSelectedTemp == #subListTitles then -- 50/50
					opu2 = subListIdSelectedTemp-2;
					opu1 = subListIdSelectedTemp-1;
					opd1 = 1;
					opd2 = 2;
				elseif subListIdSelectedTemp == (#subListTitles-1) then -- 49/50
					opu2 = subListIdSelectedTemp-2;
					opu1 = subListIdSelectedTemp-1;
					opd1 = #subListTitles;
					opd2 = 1;
				else
					opu2 = subListIdSelectedTemp-2;
					opu1 = subListIdSelectedTemp-1;
					opd1 = subListIdSelectedTemp+1;
					opd2 = subListIdSelectedTemp+2;
				end;

			end;

			--we check if one of this is the selected one and it's the same list where that one is selected, this have the green thing.
			--profileTitleSelectedIndex[optIndexPlayer]

			local namePlayerListSelected = playerList[profileTitleSelectedIndex[optIndexPlayer]]["mod"];
			this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("selectedTitle"):visible(false);

			if profileTitleInnerSelectedIndex[optIndexPlayer] ~= 0 and subListName:lower() == namePlayerListSelected:lower() then
				if profileTitleInnerSelectedIndex[optIndexPlayer] == opu2 then
					this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("selectedTitle"):visible(true);
					this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("selectedTitle"):x(posSelectedTitle[1].x):y(posSelectedTitle[1].y);
				elseif profileTitleInnerSelectedIndex[optIndexPlayer] == opu1 then
					this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("selectedTitle"):visible(true);
					this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("selectedTitle"):x(posSelectedTitle[2].x):y(posSelectedTitle[2].y);
				elseif profileTitleInnerSelectedIndex[optIndexPlayer] == subListIdSelectedTemp then
					this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("selectedTitle"):visible(true);
					this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("selectedTitle"):x(posSelectedTitle[3].x):y(posSelectedTitle[3].y);
				elseif profileTitleInnerSelectedIndex[optIndexPlayer] == opd1 then
					this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("selectedTitle"):visible(true);
					this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("selectedTitle"):x(posSelectedTitle[4].x):y(posSelectedTitle[4].y);
				elseif profileTitleInnerSelectedIndex[optIndexPlayer] == opd2 then
					this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("selectedTitle"):visible(true);
					this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("selectedTitle"):x(posSelectedTitle[5].x):y(posSelectedTitle[5].y);
				else
					this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("selectedTitle"):visible(false);
				end;
			end;



			u2Name = subListTitles[opu2]["title"];
			u2Locked = subListTitles[opu2]["usable"];
			u1Name = subListTitles[opu1]["title"];
			u1Locked = subListTitles[opu1]["usable"];
			centerName = subListTitles[subListIdSelectedTemp]["title"];
			centerLocked = subListTitles[subListIdSelectedTemp]["usable"];
			d1Name = subListTitles[opd1]["title"];
			d1Locked = subListTitles[opd1]["usable"];
			d2Name = subListTitles[opd2]["title"];	
			d2Locked = subListTitles[opd2]["usable"];

			this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("u2TitleOption"):settext(u2Name);
			this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("u1TitleOption"):settext(u1Name);
			this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("centerTitleOption"):settext(centerName);
			this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("d1TitleOption"):settext(d1Name);
			this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("d2TitleOption"):settext(d2Name);

			if u2Locked == false then 
				this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("lockItemU2"):visible(true);
			else
				this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("lockItemU2"):visible(false);
			end;

			if u1Locked == false then 
				this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("lockItemU1"):visible(true);
			else
				this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("lockItemU1"):visible(false);
			end;

			if centerLocked == false then 
				this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("lockItemCenter"):visible(true);
			else
				this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("lockItemCenter"):visible(false);
			end;

			if d1Locked == false then 
				this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("lockItemD1"):visible(true);
			else
				this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("lockItemD1"):visible(false);
			end;
			if d2Locked == false then 
				this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("lockItemD2"):visible(true);
			else
				this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("lockItemD2"):visible(false);
			end;


			--here we want to update the preview of the title...
			this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("previewTitleFont"):settext(centerName);
			--we try to load the img if this have one.
			local imgData = subListTitles[subListIdSelectedTemp]["img"];
			if #imgData > 0 then
				this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("imgPreviewTitle"):Load(imgData);
			else
				this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("imgPreviewTitle"):Load(THEME:GetPathG("", "_blank.png"));
			end;

			local imgframeData = subListTitles[subListIdSelectedTemp]["frame_img"];
			if #imgframeData > 0 then
				this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("imgPreviewFrameTitle"):Load(imgframeData);
			else
				this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("imgPreviewFrameTitle"):Load(THEME:GetPathG("", "_blank.png"));
			end;

			--we load the message, if there is no message. we move the preview to the center.
			if #subListTitles[subListIdSelectedTemp]["message"] > 0 then
				this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("msgTitle"):settext(subListTitles[subListIdSelectedTemp]["message"]);
				this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("basePreview"):y(130);
				this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("basePreviewTop"):y(130);
				this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("imgPreviewTitle"):y(130);
				this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("previewTitleFont"):y(128);
			else
				this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("msgTitle"):settext("");
				this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("basePreview"):y(144);
				this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("basePreviewTop"):y(144);
				this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("imgPreviewTitle"):y(144);
				this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):GetChild("previewTitleFont"):y(142);

			end;



		end;

		reloadSelectedPreviewProfileTitleCommand=function(self)

			--this is for updating the header preview, not the inner option preview...

			--search for the mod and apply
			local this = self:GetChildren();
			local profileTitleModSelected = getCustomOptionValuePlayer(player,"profileTitleMod");
			local profileTitleIdSelected = getCustomOptionValuePlayer(player,"profileTitleModId");

			if profileTitleModSelected == nil or profileTitleModSelected == "none" then
				this.profileTitleHeaderActorFrame:visible(false);
				return;
			end;

			if profileTitleIdSelected == nil or profileTitleIdSelected == 0 then
				this.profileTitleHeaderActorFrame:visible(false);
				return;
			end;

			--we update the preview of the title
			local playerList = {};
			if player == PLAYER_1 then
				playerList = titlesPlayer1Mods;
			else
				playerList = titlesPlayer2Mods;
			end;

			for i=1,#playerList do
				if profileTitleModSelected:lower() == playerList[i]["mod"]:lower() then
					if playerList[i]["data"][profileTitleIdSelected] ~= nil then
						local nameTitlePreview = playerList[i]["data"][profileTitleIdSelected]["title"];
						local imgTitlePreview = playerList[i]["data"][profileTitleIdSelected]["img"];
						local frameTitlePreview = playerList[i]["data"][profileTitleIdSelected]["frame_img"];

						if imgTitlePreview == "" then
							this.profileTitleHeaderActorFrame:GetChild("imgPreviewTitleHeader"):Load(THEME:GetPathG("", "_blank.png"));
						else
							this.profileTitleHeaderActorFrame:GetChild("imgPreviewTitleHeader"):Load(imgTitlePreview);	
						end;

						this.profileTitleHeaderActorFrame:GetChild("previewTitleFontHeader"):settext(nameTitlePreview);

						this.profileTitleHeaderActorFrame:GetChild("previewTitleFromFontHeader"):settext("From "..profileTitleModSelected.." Title List");
						this.profileTitleHeaderActorFrame:visible(true);
						
						if frameTitlePreview== "" then
							this.profileTitleHeaderActorFrame:GetChild("imgPreviewFrameTitleHeader"):Load(THEME:GetPathG("", "_blank.png"));
						else
							this.profileTitleHeaderActorFrame:GetChild("imgPreviewFrameTitleHeader"):Load(frameTitlePreview);
						end;
						--imgPreviewFrameTitleHeader
						
					else
						this.profileTitleHeaderActorFrame:visible(false);
						return;
					end;
				end;
			end;

		end;


		reloadThemeOptionsCommand=function(self)

			if #themeOptionsNames == 0 then
				return;
			end;

			local this = self:GetChildren();
			local nomOption = themeOptionsNames[tempthemeOptionSelectedIndex[optIndexPlayer]];

			--left and right names
			local themeOptionActualTemp = tempthemeOptionSelectedIndex[optIndexPlayer];
			local leftThemeOptionIndex=1;
			local rightThemeOptionIndex=1;

			if #themeOptionsNames == 1 then
					leftThemeOptionIndex = 1;
					rightThemeOptionIndex = 1;
			else
				if themeOptionActualTemp == 1 then
					leftThemeOptionIndex = #themeOptionsRegistered;
					rightThemeOptionIndex = 2;
				elseif themeOptionActualTemp == #themeOptionsRegistered then
					leftThemeOptionIndex = #themeOptionsRegistered-1;
					rightThemeOptionIndex = 1;
				else
					leftThemeOptionIndex = themeOptionActualTemp-1;
					rightThemeOptionIndex = themeOptionActualTemp+1;
				end;	
			end;

			this.themeOptionsActor:GetChild("nomThemeOption"):settext(nomOption);
			this.themeOptionsActor:GetChild("nomThemeOptionLeft"):settext(themeOptionsNames[leftThemeOptionIndex]);			
			this.themeOptionsActor:GetChild("nomThemeOptionRight"):settext(themeOptionsNames[rightThemeOptionIndex]);
			--we load the info of this option and the state.
			local actualOption = themeOptionsRegistered[tempthemeOptionSelectedIndex[optIndexPlayer]];
			local getStatusOption = actualOption["statusFunction"](player);
			local getDescriptionOption = actualOption["text_"..getLangActive()];
			local imgPath = actualOption["preview"];

			if FILEMAN:DoesFileExist(THEME:GetPathG( "",imgPath)) then
				this.themeOptionsActor:GetChild("previewThemeOption"):Load(THEME:GetPathG( "",imgPath));
			else

			end;

			this.themeOptionsActor:GetChild("descThemeOption"):settext(getDescriptionOption);
			if getStatusOption then
				this.themeOptionsActor:GetChild("optPos"):x(-50);
				this.themeOptionsActor:GetChild("optPos"):setstate(0);

			else
				this.themeOptionsActor:GetChild("optPos"):x(50);
				this.themeOptionsActor:GetChild("optPos"):setstate(1);
			end;
		end;

		reloadDiffListCommand=function(self)		
			local this = self:GetChildren();
			local nomPlugin = arrDifficultyListPlugins[difficultyListSelectedIndex[optIndexPlayer]];
			local finalPath = "";
			--we check if we need to get this from the external folder (mod)
			local isExternal = string.find(nomPlugin, "e_");
			
			if isExternal then
				local procName = string.gsub(nomPlugin, "e_", "");
				finalPath = pathDiffListModPlugins..procName.."/preview.png";
			else
				finalPath = pathDiffListPlugins..nomPlugin.."/preview.png";
			end;

			if FILEMAN:DoesFileExist(finalPath) then
				this.difficultyListActor:GetChild("previewDiff"):Load(finalPath);
			else
				this.difficultyListActor:GetChild("previewDiff"):Load(pathDiffListPlugins.."nopreview.png");
			end;
			local procNomPlugin =removeExternalInternalTagPlugin(nomPlugin);
			this.difficultyListActor:GetChild("nomDiffPlugin"):settext(string.upper(procNomPlugin));

			--left and right names
			local difListActualTemp = tempDifficultyListSelectedIndex[optIndexPlayer];
			local leftDiffListIndex=1;
			local rightDiffListIndex=1;

			if #arrDifficultyListPlugins == 1 then
					leftDiffListIndex = 1;
					rightDiffListIndex = 1;
			else
				if difListActualTemp == 1 then
					leftDiffListIndex = #arrDifficultyListPlugins;
					rightDiffListIndex = 2;
				elseif difListActualTemp == #arrDifficultyListPlugins then
					leftDiffListIndex = #arrDifficultyListPlugins-1;
					rightDiffListIndex = 1;
				else
					leftDiffListIndex = difListActualTemp-1;
					rightDiffListIndex = difListActualTemp+1;
				end;	
			end;

			local leftTextItem = removeExternalInternalTagPlugin(arrDifficultyListPlugins[leftDiffListIndex]);
			local rightTextItem = removeExternalInternalTagPlugin(arrDifficultyListPlugins[rightDiffListIndex]);

			this.difficultyListActor:GetChild("nomDiffPluginLeft"):settext(string.upper(leftTextItem));
			this.difficultyListActor:GetChild("nomDiffPluginRight"):settext(string.upper(rightTextItem));

			if leftDiffListIndex == difficultyListSelectedIndex[optIndexPlayer] then
				this.difficultyListActor:GetChild("nomDiffPluginLeftBack"):setstate(1);
			else
				this.difficultyListActor:GetChild("nomDiffPluginLeftBack"):setstate(0);
			end;

			if rightDiffListIndex == difficultyListSelectedIndex[optIndexPlayer] then
				this.difficultyListActor:GetChild("nomDiffPluginRightBack"):setstate(1);
			else
				this.difficultyListActor:GetChild("nomDiffPluginRightBack"):setstate(0);
			end;

			this.difficultyListActor:GetChild("totalDiffListCounter"):settext(tempDifficultyListSelectedIndex[optIndexPlayer].." / "..#arrDifficultyListPlugins);

		end;

		reloadOptionDiffListCommand=function(self)
			local this = self:GetChildren();

			--local nomPlugin = arrDifficultyListPlugins[difficultyListSelectedIndex[optIndexPlayer]];
			local nomPlugin = arrDifficultyListPlugins[tempDifficultyListSelectedIndex[optIndexPlayer]];
			local finalPath = "";
			local basePath = "";
			local procName  = "";
			--we check if we need to get this from the external folder (mod)
			local isExternal = string.find(nomPlugin, "e_");
			
			if isExternal then
				procName = string.gsub(nomPlugin, "e_", "");
				finalPath = pathDiffListModPlugins..procName.."/preview.png";
				basePath = pathDiffListModPlugins..procName.."/";
			else
				finalPath = pathDiffListPlugins..nomPlugin.."/preview.png";
				basePath = pathDiffListPlugins..nomPlugin.."/";
			end;

			if FILEMAN:DoesFileExist(finalPath) then
				this.difficultyListActor:GetChild("previewDiff"):Load(finalPath);
			else
				this.difficultyListActor:GetChild("previewDiff"):Load(pathDiffListPlugins.."nopreview.png");
			end;
			local procNomPlugin =removeExternalInternalTagPlugin(nomPlugin);
			this.difficultyListActor:GetChild("nomDiffPlugin"):settext(string.upper(procNomPlugin));	



			--left and right names
			local difListActualTemp = tempDifficultyListSelectedIndex[optIndexPlayer];
			local leftDiffListIndex=1;
			local rightDiffListIndex=1;



			if #arrDifficultyListPlugins == 1 then
					leftDiffListIndex = 1;
					rightDiffListIndex = 1;
			else
				if difListActualTemp == 1 then
					leftDiffListIndex = #arrDifficultyListPlugins;
					rightDiffListIndex = 2;
				elseif difListActualTemp == #arrDifficultyListPlugins then
					leftDiffListIndex = #arrDifficultyListPlugins-1;
					rightDiffListIndex = 1;
				else
					leftDiffListIndex = difListActualTemp-1;
					rightDiffListIndex = difListActualTemp+1;
				end;	
			end;

			local leftTextItem = removeExternalInternalTagPlugin(arrDifficultyListPlugins[leftDiffListIndex]);
			local rightTextItem = removeExternalInternalTagPlugin(arrDifficultyListPlugins[rightDiffListIndex]);

			this.difficultyListActor:GetChild("nomDiffPluginLeft"):settext(string.upper(leftTextItem));
			this.difficultyListActor:GetChild("nomDiffPluginRight"):settext(string.upper(rightTextItem));

			if leftDiffListIndex == difficultyListSelectedIndex[optIndexPlayer] then
				this.difficultyListActor:GetChild("nomDiffPluginLeftBack"):setstate(1);
				this.selectedArrowsActor:GetChild("selectedArrowLeft"):visible(true);
			else
				this.difficultyListActor:GetChild("nomDiffPluginLeftBack"):setstate(0);
				this.selectedArrowsActor:GetChild("selectedArrowLeft"):visible(false);
			end;

			if rightDiffListIndex == difficultyListSelectedIndex[optIndexPlayer] then
				this.difficultyListActor:GetChild("nomDiffPluginRightBack"):setstate(1);
				this.selectedArrowsActor:GetChild("selectedArrowRight"):visible(true);
			else
				this.difficultyListActor:GetChild("nomDiffPluginRightBack"):setstate(0);
				this.selectedArrowsActor:GetChild("selectedArrowRight"):visible(false);
			end;

			if difficultyListSelectedIndex[optIndexPlayer] == difListActualTemp then
				this.selectedArrowsActor:GetChild("selectedArrowCenter"):visible(true);
			else
				this.selectedArrowsActor:GetChild("selectedArrowCenter"):visible(false);
			end;

			this.difficultyListActor:GetChild("totalDiffListCounter"):settext(tempDifficultyListSelectedIndex[optIndexPlayer].." / "..#arrDifficultyListPlugins);



			-- mod info.
			if optEntered[optIndexPlayer] == false then
				this.modInfoDataActor:stoptweening():queuecommand("hideModInfo");
			else
				--ModInfo
				local modInfo = getModInfo(basePath);
				if modInfo ~= nil then
					this.modInfoDataActor:GetChild("nameModData"):settext(modInfo["Name"]);
					this.modInfoDataActor:GetChild("authorModData"):settext(modInfo["Author"]);
					this.modInfoDataActor:GetChild("versionModData"):settext(modInfo["Version"]);
					this.modInfoDataActor:GetChild("descModData"):settext(modInfo["Description"]);
					this.modInfoDataActor:stoptweening():queuecommand("showModInfo");
				else
					this.modInfoDataActor:GetChild("nameModData"):settext("-");
					this.modInfoDataActor:GetChild("authorModData"):settext("-");
					this.modInfoDataActor:GetChild("versionModData"):settext("-");
					this.modInfoDataActor:GetChild("descModData"):settext("-");
					this.modInfoDataActor:stoptweening():queuecommand("hideModInfo");
				end;
			end;

		end;		

		--evaluation
		reloadEvaluationSkinCommand=function(self)

			--here we update the graphics of this option
			local this = self:GetChildren();
			local nomPlugin = arrEvaluationSkinMods[tempEvaluationSkinModSelectedIndex[optIndexPlayer]];
			--we get the skin data
			local skinData = CheckAndGetLuaEvaluationSkin(nomPlugin);
			local finalPathSkin = skinData["path_skin"].."preview.png";

			if FILEMAN:DoesFileExist(finalPathSkin) then
				this.evaluationSkinListActor:GetChild("previewEvaluationSkin"):Load(finalPathSkin):zoom(0.75);
			else
				local defaultPath = getPathEvaluationSkinTheme();
				this.evaluationSkinListActor:GetChild("previewEvaluationSkin"):Load(defaultPath.."nopreview.png"):zoom(0.75);
			end;

			this.evaluationSkinListActor:GetChild("nomEvaluationSkin"):settext(skinData["skin_name"]);	



			local evaluationSkinListActualTemp = tempEvaluationSkinModSelectedIndex[optIndexPlayer];
			local leftEvalListIndex=1;
			local rightEvalListIndex=1;

			if #arrEvaluationSkinMods == 1 then
					leftEvalListIndex = 1;
					rightEvalListIndex = 1;
			else
				if evaluationSkinListActualTemp == 1 then--
					leftEvalListIndex = #arrEvaluationSkinMods;
					rightEvalListIndex = 2;
				elseif evaluationSkinListActualTemp == #arrEvaluationSkinMods then
					leftEvalListIndex = #arrEvaluationSkinMods-1;
					rightEvalListIndex = 1;
				else
					leftEvalListIndex = evaluationSkinListActualTemp-1;
					rightEvalListIndex = evaluationSkinListActualTemp+1;
				end;	
			end;

			local procLeftTextEvalList = string.gsub(arrEvaluationSkinMods[leftEvalListIndex], "i_", "");
			procLeftTextEvalList = string.gsub(procLeftTextEvalList, "e_", "");

			local procRightTextEvalList = string.gsub(arrEvaluationSkinMods[rightEvalListIndex], "i_", "");
			procRightTextEvalList = string.gsub(procRightTextEvalList, "e_", "");

			this.evaluationSkinListActor:GetChild("nomEvaluationSkinLeft"):settext(procLeftTextEvalList);
			this.evaluationSkinListActor:GetChild("nomEvaluationSkinRight"):settext(procRightTextEvalList);
			this.evaluationSkinListActor:GetChild("totalEvaluationCounter"):settext(tempEvaluationSkinModSelectedIndex[optIndexPlayer].." / "..#arrEvaluationSkinMods);

			if leftEvalListIndex == evaluationSkinModSelectedIndex[optIndexPlayer] then
				this.evaluationSkinListActor:GetChild("selectedEvaluationSkinLeft"):setstate(1);
				this.selectedArrowsActor:GetChild("selectedArrowLeft"):visible(true);
			else
				this.selectedArrowsActor:GetChild("selectedArrowLeft"):visible(false);
				this.evaluationSkinListActor:GetChild("selectedEvaluationSkinLeft"):setstate(0);
			end;

			if rightEvalListIndex == evaluationSkinModSelectedIndex[optIndexPlayer] then
				this.selectedArrowsActor:GetChild("selectedArrowRight"):visible(true);
				this.evaluationSkinListActor:GetChild("selectedEvaluationSkinRight"):setstate(1);
			else
				this.selectedArrowsActor:GetChild("selectedArrowRight"):visible(false);
				this.evaluationSkinListActor:GetChild("selectedEvaluationSkinRight"):setstate(0);
			end;

			if evaluationSkinListActualTemp == evaluationSkinModSelectedIndex[optIndexPlayer] then
				this.selectedArrowsActor:GetChild("selectedArrowCenter"):visible(true);
			else
				this.selectedArrowsActor:GetChild("selectedArrowCenter"):visible(false);
			end;




			hideModInfoCommand=function(self)
				self:visible(false);
			end;

			showModInfoCommand=function(self)
				self:visible(true);
			end;


			if optEntered[optIndexPlayer] == false then
				this.modInfoDataActor:stoptweening():queuecommand("hideModInfo");
			else
				--ModInfo
				local modInfo = getModInfo(skinData["path_skin"]);
				if modInfo ~= nil then
					this.modInfoDataActor:GetChild("nameModData"):settext(modInfo["Name"]);
					this.modInfoDataActor:GetChild("authorModData"):settext(modInfo["Author"]);
					this.modInfoDataActor:GetChild("versionModData"):settext(modInfo["Version"]);
					this.modInfoDataActor:GetChild("descModData"):settext(modInfo["Description"]);
					this.modInfoDataActor:stoptweening():queuecommand("showModInfo");
				else
					this.modInfoDataActor:GetChild("nameModData"):settext("-");
					this.modInfoDataActor:GetChild("authorModData"):settext("-");
					this.modInfoDataActor:GetChild("versionModData"):settext("-");
					this.modInfoDataActor:GetChild("descModData"):settext("-");
					this.modInfoDataActor:stoptweening():queuecommand("hideModInfo");
				end;
			end;
			--modInfoDataActor
		end;

		reloadProfileHolderModCommand=function(self)
			local this = self:GetChildren();
			local nomProfileSkin = arrProfileHolderSkins[tempProfileHolderSkinSelectedIndex[optIndexPlayer]];
			local pathBase="";
			if nomProfileSkin == "default" then
				this.profileHolderSkinActor:GetChild("previewProfileHolder"):Load(THEME:GetPathG("","profiles/preview"));
				this.profileHolderSkinActor:GetChild("nomProfileHolderSkin"):settext("default");
				local themeName = THEME:GetCurThemeName();
				pathBase = "/Themes/" .. themeName .. "/Graphics/profiles/";
			else
				local dataProfileSkin = getDataFromProfileSkin(nomProfileSkin);
				pathBase = dataProfileSkin["basePathSkin"];
				if dataProfileSkin["hasPreview"] then
					this.profileHolderSkinActor:GetChild("previewProfileHolder"):Load(dataProfileSkin["previewPath"]);
				else
					this.profileHolderSkinActor:GetChild("previewProfileHolder"):Load(THEME:GetPathG("","nopreview"));
				end;

				this.profileHolderSkinActor:GetChild("nomProfileHolderSkin"):settext(nomProfileSkin);				
			end;

			local actualSelectedProfileSkin = tempProfileHolderSkinSelectedIndex[optIndexPlayer];
			local leftProfileSkin = 1;
			local rightProfileSkin = 1;

			if #arrProfileHolderSkins == 1 then
				leftProfileSkin = 1;
				rightProfileSkin = 1;
			else
				if actualSelectedProfileSkin == 1 then
					leftProfileSkin = #arrProfileHolderSkins;
					rightProfileSkin = 2;	
				elseif actualSelectedProfileSkin == #arrProfileHolderSkins then
					leftProfileSkin = #arrProfileHolderSkins-1;
					rightProfileSkin = 1;	
				else
					leftProfileSkin = actualSelectedProfileSkin + 1;
					rightProfileSkin = actualSelectedProfileSkin - 1;
				end;
			end;

			this.profileHolderSkinActor:GetChild("nomProfileHolderLeft"):settext(arrProfileHolderSkins[leftProfileSkin]);	
			this.profileHolderSkinActor:GetChild("nomProfileHolderRight"):settext(arrProfileHolderSkins[rightProfileSkin]);	
			this.profileHolderSkinActor:GetChild("totalFrameCounterProfileHolder"):settext(tempProfileHolderSkinSelectedIndex[optIndexPlayer].." / "..#arrProfileHolderSkins);

			if profileHolderSkinSelectedIndex[optIndexPlayer] == leftProfileSkin then

				this.profileHolderSkinActor:GetChild("selectedProfileHolderLeft"):setstate(1):diffusealpha(0.3);
				this.selectedArrowsActor:GetChild("selectedArrowLeft"):visible(true);
			else
				this.profileHolderSkinActor:GetChild("selectedProfileHolderLeft"):setstate(0):diffusealpha(0.3);
				this.selectedArrowsActor:GetChild("selectedArrowLeft"):visible(false);
			end;

			if profileHolderSkinSelectedIndex[optIndexPlayer] == rightProfileSkin then
				this.profileHolderSkinActor:GetChild("selectedProfileHolderRight"):setstate(1):diffusealpha(0.3);
				this.selectedArrowsActor:GetChild("selectedArrowRight"):visible(true);
			else
				this.selectedArrowsActor:GetChild("selectedArrowRight"):visible(false);
				this.profileHolderSkinActor:GetChild("selectedProfileHolderRight"):setstate(0):diffusealpha(0.3);
			end;

			if profileHolderSkinSelectedIndex[optIndexPlayer] == actualSelectedProfileSkin then
				this.selectedArrowsActor:GetChild("selectedArrowCenter"):visible(true);
			else
				this.selectedArrowsActor:GetChild("selectedArrowCenter"):visible(false);
			end;

			-- mod info.
			if optEntered[optIndexPlayer] == false then
				this.modInfoDataActor:stoptweening():queuecommand("hideModInfo");
			else
				--ModInfo
				local modInfo = getModInfo(pathBase);
				if modInfo ~= nil then
					this.modInfoDataActor:GetChild("nameModData"):settext(modInfo["Name"]);
					this.modInfoDataActor:GetChild("authorModData"):settext(modInfo["Author"]);
					this.modInfoDataActor:GetChild("versionModData"):settext(modInfo["Version"]);
					this.modInfoDataActor:GetChild("descModData"):settext(modInfo["Description"]);
					this.modInfoDataActor:stoptweening():queuecommand("showModInfo");
				else
					this.modInfoDataActor:GetChild("nameModData"):settext("-");
					this.modInfoDataActor:GetChild("authorModData"):settext("-");
					this.modInfoDataActor:GetChild("versionModData"):settext("-");
					this.modInfoDataActor:GetChild("descModData"):settext("-");
					this.modInfoDataActor:stoptweening():queuecommand("hideModInfo");
				end;
			end;

		end;

		reloadSchemeModCommand=function(self)
			local this = self:GetChildren();
			local nomSchemeMod = arrInfoSchemes[tempinfoSchemeSelectionIndex[optIndexPlayer]];
			local pathBase = "";
			if nomSchemeMod == "default" then
				this.InfoSchemeListActor:GetChild("previewIScheme"):Load(THEME:GetPathG("","ScreenGamePlay_ui/info/preview"));
				this.InfoSchemeListActor:GetChild("nomISchemeSkin"):settext("default");

				local themeName = THEME:GetCurThemeName();
				pathBase = "/Themes/" .. themeName .. "/Graphics/ScreenGamePlay_ui/info/";
			else
				local dataPreviewScheme = getInfoSchemePreviewFromName(nomSchemeMod);
				if dataPreviewScheme["hasPreview"] then
					pathBase = dataPreviewScheme["pathBase"];
					this.InfoSchemeListActor:GetChild("previewIScheme"):Load(dataPreviewScheme["pathPreview"]);
				else
					this.InfoSchemeListActor:GetChild("previewIScheme"):Load(THEME:GetPathG("","nopreview"));
				end;
				this.InfoSchemeListActor:GetChild("nomISchemeSkin"):settext(nomSchemeMod);
			end;

			local actualSelectedSchemeMod = tempinfoSchemeSelectionIndex[optIndexPlayer];
			local leftSchemeMod = 1;
			local rightSchemeMod = 1;

			if #arrInfoSchemes == 1 then
				leftSchemeMod = 1;
				rightSchemeMod = 1;
			else
				if actualSelectedSchemeMod == 1 then
					leftSchemeMod = #arrInfoSchemes;
					rightSchemeMod = 2;
				elseif actualSelectedSchemeMod == #arrInfoSchemes then
					leftSchemeMod = #arrInfoSchemes -1;
					rightSchemeMod = 1;
				else
					leftSchemeMod = actualSelectedSchemeMod - 1;
					rightSchemeMod = actualSelectedSchemeMod + 1;
				end;
			end;

			this.InfoSchemeListActor:GetChild("nomISchemeLeft"):settext(arrInfoSchemes[leftSchemeMod]);
			this.InfoSchemeListActor:GetChild("nomISchemeRight"):settext(arrInfoSchemes[rightSchemeMod]);

			this.InfoSchemeListActor:GetChild("totalFrameCounterIScheme"):settext(tempinfoSchemeSelectionIndex[optIndexPlayer].." / "..#arrInfoSchemes);

			if infoSchemeSelectedIndex[optIndexPlayer] == leftSchemeMod then
				this.InfoSchemeListActor:GetChild("selectedISchemeLeft"):setstate(1):diffusealpha(0.3);
				this.selectedArrowsActor:GetChild("selectedArrowLeft"):visible(true);
			else
				this.InfoSchemeListActor:GetChild("selectedISchemeLeft"):setstate(0):diffusealpha(0.3);
				this.selectedArrowsActor:GetChild("selectedArrowLeft"):visible(false);
			end;

			if infoSchemeSelectedIndex[optIndexPlayer] == rightSchemeMod then
				this.InfoSchemeListActor:GetChild("selectedISchemeRight"):setstate(1):diffusealpha(0.3);
				this.selectedArrowsActor:GetChild("selectedArrowRight"):visible(true);
			else
				this.selectedArrowsActor:GetChild("selectedArrowRight"):visible(false);
				this.InfoSchemeListActor:GetChild("selectedISchemeRight"):setstate(0):diffusealpha(0.3);
			end;

			if infoSchemeSelectedIndex[optIndexPlayer] == actualSelectedSchemeMod then
				this.selectedArrowsActor:GetChild("selectedArrowCenter"):visible(true);
			else
				this.selectedArrowsActor:GetChild("selectedArrowCenter"):visible(false);
			end;


			-- mod info.
			if optEntered[optIndexPlayer] == false then
				this.modInfoDataActor:stoptweening():queuecommand("hideModInfo");
			else
				--ModInfo
				local modInfo = getModInfo(pathBase);
				if modInfo ~= nil then
					this.modInfoDataActor:GetChild("nameModData"):settext(modInfo["Name"]);
					this.modInfoDataActor:GetChild("authorModData"):settext(modInfo["Author"]);
					this.modInfoDataActor:GetChild("versionModData"):settext(modInfo["Version"]);
					this.modInfoDataActor:GetChild("descModData"):settext(modInfo["Description"]);
					this.modInfoDataActor:stoptweening():queuecommand("showModInfo");
				else
					this.modInfoDataActor:GetChild("nameModData"):settext("-");
					this.modInfoDataActor:GetChild("authorModData"):settext("-");
					this.modInfoDataActor:GetChild("versionModData"):settext("-");
					this.modInfoDataActor:GetChild("descModData"):settext("-");
					this.modInfoDataActor:stoptweening():queuecommand("hideModInfo");
				end;
			end;


		end;

		reloadCwModCommand=function(self)
			local this = self:GetChildren();
			local nomCwMod = arrCwMods[tempCwModSelectionIndex[optIndexPlayer]];
			local basePath="";
			-- we get the data
			if nomCwMod == "default" then
				this.CommandWindowListActor:GetChild("previewCw"):Load(THEME:GetPathG("","CommandWindow/CWpreview"));
				this.CommandWindowListActor:GetChild("nomCwSkin"):settext("default");

				local themeName = THEME:GetCurThemeName();
				basePath = "/Themes/" .. themeName .. "/Graphics/CommandWindow/";
			else
				local dataCwMod = getDataCommandWindowMod(nomCwMod);
				basePath = dataCwMod["basePath"];
				this.CommandWindowListActor:GetChild("previewCw"):Load(dataCwMod["preview"]);
				this.CommandWindowListActor:GetChild("nomCwSkin"):settext(dataCwMod["name"]);
			end

			local actualSelectedCwMod = tempCwModSelectionIndex[optIndexPlayer];
			local leftCwMod = 1;
			local rightCwMod = 1;

			if #arrCwMods == 1 then
				leftCwMod = 1;
				rightCwMod = 1;
			else
				if actualSelectedCwMod == 1 then
					leftCwMod = #arrCwMods;
					rightCwMod = 2;
				elseif actualSelectedCwMod == #arrCwMods then
					leftCwMod = #arrCwMods - 1;
					rightCwMod = 1;
				else
					leftCwMod = actualSelectedCwMod - 1;
					rightCwMod = actualSelectedCwMod + 1;
				end;
			end;

			this.CommandWindowListActor:GetChild("nomCwLeft"):settext(arrCwMods[leftCwMod]);			
			this.CommandWindowListActor:GetChild("nomCwRight"):settext(arrCwMods[rightCwMod]);
			this.CommandWindowListActor:GetChild("totalFrameCounter"):settext(tempCwModSelectionIndex[optIndexPlayer].." / "..#arrCwMods);

			if CwModSelectedIndex[optIndexPlayer] == leftCwMod then
				this.CommandWindowListActor:GetChild("selectedCwLeft"):setstate(1):diffusealpha(0.3);
				this.selectedArrowsActor:GetChild("selectedArrowLeft"):visible(true);
			else
				this.CommandWindowListActor:GetChild("selectedCwLeft"):setstate(0):diffusealpha(0.3);
				this.selectedArrowsActor:GetChild("selectedArrowLeft"):visible(false);
			end;

			if CwModSelectedIndex[optIndexPlayer] == rightCwMod then
				this.CommandWindowListActor:GetChild("selectedCwRight"):setstate(1):diffusealpha(0.3);
				this.selectedArrowsActor:GetChild("selectedArrowRight"):visible(true);
			else
				this.CommandWindowListActor:GetChild("selectedCwRight"):setstate(0):diffusealpha(0.3);
				this.selectedArrowsActor:GetChild("selectedArrowRight"):visible(false);
			end;

			if CwModSelectedIndex[optIndexPlayer] == actualSelectedCwMod then
				this.selectedArrowsActor:GetChild("selectedArrowCenter"):visible(true);
			else
				this.selectedArrowsActor:GetChild("selectedArrowCenter"):visible(false);
			end;


			-- mod info.
			if optEntered[optIndexPlayer] == false then
				this.modInfoDataActor:stoptweening():queuecommand("hideModInfo");
			else
				--ModInfo
				local modInfo = getModInfo(basePath);
				if modInfo ~= nil then
					this.modInfoDataActor:GetChild("nameModData"):settext(modInfo["Name"]);
					this.modInfoDataActor:GetChild("authorModData"):settext(modInfo["Author"]);
					this.modInfoDataActor:GetChild("versionModData"):settext(modInfo["Version"]);
					this.modInfoDataActor:GetChild("descModData"):settext(modInfo["Description"]);
					this.modInfoDataActor:stoptweening():queuecommand("showModInfo");
				else
					this.modInfoDataActor:GetChild("nameModData"):settext("-");
					this.modInfoDataActor:GetChild("authorModData"):settext("-");
					this.modInfoDataActor:GetChild("versionModData"):settext("-");
					this.modInfoDataActor:GetChild("descModData"):settext("-");
					this.modInfoDataActor:stoptweening():queuecommand("hideModInfo");
				end;
			end;

		end;

		reloadFrameSkinCommand=function(self)
			local this = self:GetChildren();
			local nomPlugin = arrFrameSkinMods[tempSkinModSelectionIndex[optIndexPlayer]];
			-- we get the data for this frame.
			local dataFrame = getPreviewImageFrameSkin(nomPlugin);
			this.frameSkinListActor:GetChild("previewFrameSkin"):Load(dataFrame["preview"]):zoom(0.75);
			this.frameSkinListActor:GetChild("nomFrameSkin"):settext(dataFrame["name"]);




			local farmeSkinListActualTemp = tempSkinModSelectionIndex[optIndexPlayer];
			local leftFrameListIndex=1;
			local rightFrameListIndex=1;

			if #arrFrameSkinMods == 1 then
					leftFrameListIndex = 1;
					rightFrameListIndex = 1;
			else
				if farmeSkinListActualTemp == 1 then--
					leftFrameListIndex = #arrFrameSkinMods;
					rightFrameListIndex = 2;
				elseif farmeSkinListActualTemp == #arrFrameSkinMods then
					leftFrameListIndex = #arrFrameSkinMods-1;
					rightFrameListIndex = 1;
				else
					leftFrameListIndex = farmeSkinListActualTemp-1;
					rightFrameListIndex = farmeSkinListActualTemp+1;
				end;	
			end;

			local procLeftTextFrameList = string.gsub(arrFrameSkinMods[leftFrameListIndex], "i_", "");
			procLeftTextFrameList = string.gsub(procLeftTextFrameList, "e_", "");

			local procRightTextFrameList = string.gsub(arrFrameSkinMods[rightFrameListIndex], "i_", "");
			procRightTextFrameList = string.gsub(procRightTextFrameList, "e_", "");			

			this.frameSkinListActor:GetChild("nomFrameSkinLeft"):settext(procLeftTextFrameList);
			this.frameSkinListActor:GetChild("nomFrameSkinRight"):settext(procRightTextFrameList);
			this.frameSkinListActor:GetChild("totalFrameCounter"):settext(tempSkinModSelectionIndex[optIndexPlayer].." / "..#arrFrameSkinMods);

			if leftFrameListIndex == frameSkinModSelectedIndex[optIndexPlayer] then
				this.selectedArrowsActor:GetChild("selectedArrowLeft"):visible(true);
				this.frameSkinListActor:GetChild("selectedFrameSkinLeft"):setstate(1);
			else
				this.selectedArrowsActor:GetChild("selectedArrowLeft"):visible(false);
				this.frameSkinListActor:GetChild("selectedFrameSkinLeft"):setstate(0);
			end;

			if rightFrameListIndex == frameSkinModSelectedIndex[optIndexPlayer] then
				this.selectedArrowsActor:GetChild("selectedArrowRight"):visible(true);
				this.frameSkinListActor:GetChild("selectedFrameSkinRight"):setstate(1);
			else
				this.selectedArrowsActor:GetChild("selectedArrowRight"):visible(false);
				this.frameSkinListActor:GetChild("selectedFrameSkinRight"):setstate(0);
			end;

			if farmeSkinListActualTemp == frameSkinModSelectedIndex[optIndexPlayer] then
				this.selectedArrowsActor:GetChild("selectedArrowCenter"):visible(true);
			else
				this.selectedArrowsActor:GetChild("selectedArrowCenter"):visible(false);
			end;


			-- mod info.
			if optEntered[optIndexPlayer] == false then
				this.modInfoDataActor:stoptweening():queuecommand("hideModInfo");
			else
				--ModInfo
				local modInfo = getModInfo(dataFrame["path"]);
				if modInfo ~= nil then
					this.modInfoDataActor:GetChild("nameModData"):settext(modInfo["Name"]);
					this.modInfoDataActor:GetChild("authorModData"):settext(modInfo["Author"]);
					this.modInfoDataActor:GetChild("versionModData"):settext(modInfo["Version"]);
					this.modInfoDataActor:GetChild("descModData"):settext(modInfo["Description"]);
					this.modInfoDataActor:stoptweening():queuecommand("showModInfo");
				else
					this.modInfoDataActor:GetChild("nameModData"):settext("-");
					this.modInfoDataActor:GetChild("authorModData"):settext("-");
					this.modInfoDataActor:GetChild("versionModData"):settext("-");
					this.modInfoDataActor:GetChild("descModData"):settext("-");
					this.modInfoDataActor:stoptweening():queuecommand("hideModInfo");
				end;
			end;

		end;


		reloadAvatarCommand=function(self)
				local this = self:GetChildren();

				if avatar_list[avatarPlayerSelectedIndex[optIndexPlayer]] == nil then
						this.avatarImg:Load(THEME:GetPathG("","profiles/base_profile.png"));					
						this.AvatarActor:GetChild("avatarOptionImage"):Load(THEME:GetPathG("","profiles/base_profile.png"));
						tempAvatarPlayerSelectedIndex[optIndexPlayer] = 1;
				else
					local selectedIdAvatar = avatarPlayerSelectedIndex[optIndexPlayer];
					local fileAvatar = avatar_list[selectedIdAvatar]["file"];
					local fileAvatarExists = FILEMAN:DoesFileExist("/Avatars/" .. fileAvatar);
					if (fileAvatarExists) then
						this.avatarImg:Load("/Avatars/" .. fileAvatar);
						this.AvatarActor:GetChild("avatarOptionImage"):Load("/Avatars/" .. fileAvatar);
					else
						this.avatarImg:Load(THEME:GetPathG("","profiles/base_profile.png"));					
						this.AvatarActor:GetChild("avatarOptionImage"):Load(THEME:GetPathG("","profiles/base_profile.png"));					
					end;

					--we need to load the left and right image.

					if #avatar_list == 1 then
						if fileAvatarExists then
							this.AvatarActor:GetChild("avatarOptionImageLeft"):Load("/Avatars/" .. avatar_list[1]["file"]);
							this.AvatarActor:GetChild("avatarOptionImageRight"):Load("/Avatars/" .. avatar_list[1]["file"]);
						else
							this.AvatarActor:GetChild("avatarOptionImageLeft"):Load(THEME:GetPathG("","profiles/base_profile.png"));
							this.AvatarActor:GetChild("avatarOptionImageRight"):Load(THEME:GetPathG("","profiles/base_profile.png"));							
						end;

					elseif #avatar_list == nil or #avatar_list == 0 then

						this.AvatarActor:GetChild("avatarOptionImageLeft"):Load(THEME:GetPathG("","profiles/base_profile.png"));
						this.AvatarActor:GetChild("avatarOptionImageRight"):Load(THEME:GetPathG("","profiles/base_profile.png"));

					elseif #avatar_list > 1 then

						--check the left
						local leftId=0;
						local rightId=0;

						if selectedIdAvatar == 1 then
							leftId = #avatar_list;
							rightId = selectedIdAvatar+1;
						elseif selectedIdAvatar == #avatar_list then
							leftId = selectedIdAvatar-1;
							rightId = 1;
						else
							leftId = selectedIdAvatar-1;
							rightId = selectedIdAvatar+1;
						end;
						local fileAvatarLeft = avatar_list[leftId]["file"];
						local fileAvatarRight = avatar_list[rightId]["file"];

						local fileAvatarLeftExists = FILEMAN:DoesFileExist("/Avatars/" .. fileAvatarLeft);
						if fileAvatarLeftExists then
							this.AvatarActor:GetChild("avatarOptionImageLeft"):Load("/Avatars/" .. fileAvatarLeft);
						else
							this.AvatarActor:GetChild("avatarOptionImageLeft"):Load(THEME:GetPathG("","profiles/base_profile.png"));
						end;

						local fileAvatarRightExists = FILEMAN:DoesFileExist("/Avatars/" .. fileAvatarRight);
						if fileAvatarRightExists then
							this.AvatarActor:GetChild("avatarOptionImageRight"):Load("/Avatars/" .. fileAvatarRight);
						else
							this.AvatarActor:GetChild("avatarOptionImageRight"):Load(THEME:GetPathG("","profiles/base_profile.png"));
						end;
					end;
				end;

				this.AvatarActor:GetChild("totalAvatarsCounter"):settext(tempAvatarPlayerSelectedIndex[optIndexPlayer].." / "..#avatar_list);
				this.avatarImg:scaletoclipped(100,100);					
				this.avatarImg:zoom(0.65);
		end;


		reloadBackgroundCommand=function(self)
			local this = self:GetChildren();
			local fileBackground = background_list[backgroundPlayerSelectedIndex[optIndexPlayer]]["file"];


			if fileBackground == "0_blank.png" then
				this.backgroundImg:Load(THEME:GetPathG("","profiles/b_guest_1.png"));
				this.BackgroundActor:GetChild("backgroundOption"):Load(THEME:GetPathG("","profiles/b_guest_1.png"));

			else
				-- if we encounter a file with the _video tag on the name, we will asume there is a mp4 file with the same name
				if string.find(fileBackground, "_video%.png") then
					local videoFile = string.gsub(fileBackground, ".png", ".mp4");
					if FILEMAN:DoesFileExist("/UsbSkins/" .. videoFile) then
						this.backgroundImg:Load("/UsbSkins/" .. videoFile);
						this.backgroundImg:play();
						--this only need to apply when it's the same on the preview.
						this.backgroundImg:rate(0.5);

						this.BackgroundActor:GetChild("backgroundOption"):Load("/UsbSkins/" .. videoFile);
						this.BackgroundActor:GetChild("backgroundOption"):play();

						--this only need to apply when it's the same on the preview.
						this.BackgroundActor:GetChild("backgroundOption"):rate(0.5);
					else
						this.backgroundActor:Load(THEME:GetPathG("","profiles/b_guest_1.png"));
						this.backgroundActorPreview:Load(THEME:GetPathG("","profiles/b_guest_1.png"));
					end;							
				else
					if FILEMAN:DoesFileExist("/UsbSkins/" .. fileBackground) then
						this.backgroundImg:Load("/UsbSkins/" .. fileBackground);
						this.BackgroundActor:GetChild("backgroundOption"):Load("/UsbSkins/" .. fileBackground);
					else
						this.backgroundImg:Load(THEME:GetPathG("","profiles/b_guest_1.png"));
						this.BackgroundActor:GetChild("backgroundOption"):Load(THEME:GetPathG("","profiles/b_guest_1.png"));
					end;
				end;
			end;

			--we load the up and down preview.
			local indexLeftId = 0;
			local indexLeft2Id = 0;
			local indexRightId = 0;
			local indexRight2Id = 0;

			--prev up and down
			if #background_list == 1 then
					indexLeftId = 1;
					indexLeft2Id = 1;

					indexRightId = 1;
					indexRight2Id = 1;
			elseif #background_list == 0 then
					indexLeftId = 1;
					indexLeft2Id = 1;

					indexRightId = 1;
					indexRight2Id = 1;
			elseif #background_list > 1 then

				if tempBackgroundPlayerSelectedIndex[optIndexPlayer] == 1 then
					indexLeftId = #background_list;
					indexLeft2Id = #background_list-1;

					indexRightId = tempBackgroundPlayerSelectedIndex[optIndexPlayer] + 1;
					indexRight2Id = tempBackgroundPlayerSelectedIndex[optIndexPlayer] + 2;
					if indexRight2Id > #background_list then
						indexRight2Id = 1;
					end;

				elseif tempBackgroundPlayerSelectedIndex[optIndexPlayer] == #background_list then
					indexLeftId = #background_list-1;
					indexLeft2Id = #background_list-2;
					if indexLeft2Id < 1 then 
						indexLeft2Id = #background_list;
					end;

					indexRightId = 1;
					indexRight2Id = 2;
				else
					indexLeftId = tempBackgroundPlayerSelectedIndex[optIndexPlayer] - 1;
					indexLeft2Id = tempBackgroundPlayerSelectedIndex[optIndexPlayer] - 2;
					if indexLeft2Id < 1 then 
						indexLeft2Id = #background_list;
					end;

					indexRightId = tempBackgroundPlayerSelectedIndex[optIndexPlayer] + 1;
					indexRight2Id = tempBackgroundPlayerSelectedIndex[optIndexPlayer] + 2;
					if indexRight2Id > #background_list then
						indexRight2Id = 1;
					end;
				end;

			end;

			--up
			local fbup = background_list[indexLeftId]["file"];
			local fbup2 = background_list[indexLeft2Id]["file"];
			local fbdown = background_list[indexRightId]["file"];
			local fbdown2 = background_list[indexRight2Id]["file"];

			if fbup == "0_blank.png" then
				this.BackgroundActor:GetChild("backgroundOptionUp1"):Load(THEME:GetPathG("","profiles/b_guest_1.png"));
			else
				if FILEMAN:DoesFileExist("/UsbSkins/" .. fbup) then
					this.BackgroundActor:GetChild("backgroundOptionUp1"):LoadUsbSkin(fbup);
				else
					this.BackgroundActor:GetChild("backgroundOptionUp1"):Load(THEME:GetPathG("","profiles/b_guest_1.png"));
				end;
			end;

			if fbup2 == "0_blank.png" then
				this.BackgroundActor:GetChild("backgroundOptionUp2"):Load(THEME:GetPathG("","profiles/b_guest_1.png"));
			else
				if FILEMAN:DoesFileExist("/UsbSkins/" .. fbup2) then
					this.BackgroundActor:GetChild("backgroundOptionUp2"):LoadUsbSkin(fbup2);
				else
					this.BackgroundActor:GetChild("backgroundOptionUp2"):Load(THEME:GetPathG("","profiles/b_guest_1.png"));
				end;
			end;

			if fbdown == "0_blank.png" then
				this.BackgroundActor:GetChild("backgroundOptionDown1"):Load(THEME:GetPathG("","profiles/b_guest_1.png"));
			else
				if FILEMAN:DoesFileExist("/UsbSkins/" .. fbdown) then
					this.BackgroundActor:GetChild("backgroundOptionDown1"):LoadUsbSkin(fbdown);
				else
					this.BackgroundActor:GetChild("backgroundOptionDown1"):Load(THEME:GetPathG("","profiles/b_guest_1.png"));
				end;
			end;

			if fbdown2 == "0_blank.png" then
				this.BackgroundActor:GetChild("backgroundOptionDown2"):Load(THEME:GetPathG("","profiles/b_guest_1.png"));
			else
				if FILEMAN:DoesFileExist("/UsbSkins/" .. fbdown2) then
					this.BackgroundActor:GetChild("backgroundOptionDown2"):LoadUsbSkin(fbdown2);
				else
					this.BackgroundActor:GetChild("backgroundOptionDown2"):Load(THEME:GetPathG("","profiles/b_guest_1.png"));
				end;
			end;

		end;

		--this reload only the graphic on the option, not the preview
		reloadBackgroundOptionCommand=function(self)
			local this = self:GetChildren();
			local fileBackground = background_list[tempBackgroundPlayerSelectedIndex[optIndexPlayer]]["file"];

			if fileBackground == "0_blank.png" then
				this.BackgroundActor:GetChild("backgroundOption"):Load(THEME:GetPathG("","profiles/b_guest_1.png"));
			else
				-- if we encounter a file with the _video thing, we will asume there is a mp4 file with the same name
				if string.find(fileBackground, "_video%.png") then
					local videoFile = string.gsub(fileBackground, ".png", ".mp4");
					if FILEMAN:DoesFileExist("/UsbSkins/" .. videoFile) then
						this.BackgroundActor:GetChild("backgroundOption"):Load("/UsbSkins/" .. videoFile);
						this.BackgroundActor:GetChild("backgroundOption"):play();

						--this only need to apply when it's the same on the preview.	
						if tempBackgroundPlayerSelectedIndex[optIndexPlayer] == backgroundPlayerSelectedIndex[optIndexPlayer] then
							this.BackgroundActor:GetChild("backgroundOption"):rate(0.5);
							this.backgroundImg:rate(0.5);
						else
							this.BackgroundActor:GetChild("backgroundOption"):rate(1);	
							this.backgroundImg:rate(1);
						end;
						
					else
						this.backgroundActorPreview:Load(THEME:GetPathG("","profiles/b_guest_1.png"));
					end;							
				else
					if FILEMAN:DoesFileExist("/UsbSkins/" .. fileBackground) then
						this.BackgroundActor:GetChild("backgroundOption"):Load("/UsbSkins/" .. fileBackground);
					else
						this.BackgroundActor:GetChild("backgroundOption"):Load(THEME:GetPathG("","profiles/b_guest_1.png"));
					end;
				end;
			end;


			--we load the up and down preview.
			local indexLeftId = 0;
			local indexLeft2Id = 0;
			local indexRightId = 0;
			local indexRight2Id = 0;

			--prev up and down
			if #background_list == 1 then
					indexLeftId = 1;
					indexLeft2Id = 1;

					indexRightId = 1;
					indexRight2Id = 1;
			elseif #background_list == 0 then
					indexLeftId = 1;
					indexLeft2Id = 1;

					indexRightId = 1;
					indexRight2Id = 1;
			elseif #background_list > 1 then

				if tempBackgroundPlayerSelectedIndex[optIndexPlayer] == 1 then
					indexLeftId = #background_list;
					indexLeft2Id = #background_list-1;

					indexRightId = tempBackgroundPlayerSelectedIndex[optIndexPlayer] + 1;
					indexRight2Id = tempBackgroundPlayerSelectedIndex[optIndexPlayer] + 2;
					if indexRight2Id > #background_list then
						indexRight2Id = 1;
					end;

				elseif tempBackgroundPlayerSelectedIndex[optIndexPlayer] == #background_list then
					indexLeftId = #background_list-1;
					indexLeft2Id = #background_list-2;
					if indexLeft2Id < 1 then 
						indexLeft2Id = #background_list;
					end;

					indexRightId = 1;
					indexRight2Id = 2;
				else
					indexLeftId = tempBackgroundPlayerSelectedIndex[optIndexPlayer] - 1;
					indexLeft2Id = tempBackgroundPlayerSelectedIndex[optIndexPlayer] - 2;
					if indexLeft2Id < 1 then 
						indexLeft2Id = #background_list;
					end;

					indexRightId = tempBackgroundPlayerSelectedIndex[optIndexPlayer] + 1;
					indexRight2Id = tempBackgroundPlayerSelectedIndex[optIndexPlayer] + 2;
					if indexRight2Id > #background_list then
						indexRight2Id = 1;
					end;
				end;

			end;

			--up
			local fbup = background_list[indexLeftId]["file"];
			local fbup2 = background_list[indexLeft2Id]["file"];
			local fbdown = background_list[indexRightId]["file"];
			local fbdown2 = background_list[indexRight2Id]["file"];

			if fbup == "0_blank.png" then
				this.BackgroundActor:GetChild("backgroundOptionUp1"):Load(THEME:GetPathG("","profiles/b_guest_1.png"));
			else
				if FILEMAN:DoesFileExist("/UsbSkins/" .. fbup) then
					this.BackgroundActor:GetChild("backgroundOptionUp1"):LoadUsbSkin(fbup);
				else
					this.BackgroundActor:GetChild("backgroundOptionUp1"):Load(THEME:GetPathG("","profiles/b_guest_1.png"));
				end;
			end;

			if fbup2 == "0_blank.png" then
				this.BackgroundActor:GetChild("backgroundOptionUp2"):Load(THEME:GetPathG("","profiles/b_guest_1.png"));
			else
				if FILEMAN:DoesFileExist("/UsbSkins/" .. fbup2) then
					this.BackgroundActor:GetChild("backgroundOptionUp2"):LoadUsbSkin(fbup2);
				else
					this.BackgroundActor:GetChild("backgroundOptionUp2"):Load(THEME:GetPathG("","profiles/b_guest_1.png"));
				end;
			end;

			if fbdown == "0_blank.png" then
				this.BackgroundActor:GetChild("backgroundOptionDown1"):Load(THEME:GetPathG("","profiles/b_guest_1.png"));
			else
				if FILEMAN:DoesFileExist("/UsbSkins/" .. fbdown) then
					this.BackgroundActor:GetChild("backgroundOptionDown1"):LoadUsbSkin(fbdown);
				else
					this.BackgroundActor:GetChild("backgroundOptionDown1"):Load(THEME:GetPathG("","profiles/b_guest_1.png"));
				end;
			end;

			if fbdown2 == "0_blank.png" then
				this.BackgroundActor:GetChild("backgroundOptionDown2"):Load(THEME:GetPathG("","profiles/b_guest_1.png"));
			else
				if FILEMAN:DoesFileExist("/UsbSkins/" .. fbdown2) then
					this.BackgroundActor:GetChild("backgroundOptionDown2"):LoadUsbSkin(fbdown2);
				else
					this.BackgroundActor:GetChild("backgroundOptionDown2"):Load(THEME:GetPathG("","profiles/b_guest_1.png"));
				end;
			end;
		end;


		--BANNER - BACKGROUND PREVIEW::
		LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/back_background_opt.png") )..{
			OnCommand=function(self)
				self:x(36);
				self:y(yPreviewProfile);	
				self:zoom(0.6);			
				self:scaletoclipped(325,65);
			end;
		};	
		LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/back_background_opt.png") )..{
			Name="backgroundImg";
			OnCommand=function(self)
				self:x(36);
				self:y(yPreviewProfile);	
				self:zoom(0.6);			
				self:scaletoclipped(325,66);
			end;
		};
		LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/back_banner_opt.png") )..{
			OnCommand=function(self)
				self:zoom(0.45);
				self:x(-168);
				self:y(yPreviewProfile);
			end;
		};	
		LoadActor(THEME:GetPathG("","ScreenPlayerProfileCustom/back_banner_opt.png"))..{
			Name="avatarImg";
			OnCommand=function(self)				
				self:scaletoclipped(100,100);
				self:zoom(0.65);
				self:x(-168);
				self:y(yPreviewProfile);
			end;
		};		

		LoadFont("_XoloPlayer")..{
			Name="textPlayerName";
			OnCommand=cmd(shadowlength,1;shadowcolor,0,0,0,1;horizalign,left;y,yPreviewProfile-20;x,-120);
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

		LoadActor(THEME:GetPathG("","ScreenPlayerProfileCustom/bannerPlayerPreview")) .. {
			
			OnCommand=cmd(zoom,0.67;y,-250;x,-168);

			ProfileCommand=function(self)
				if optIndexPlayer == 1 then
					self:rotationy(180);
				end;
			end;
		};

		LoadActor(THEME:GetPathG("","ScreenPlayerProfileCustom/backgroundPlayerPreview")) .. {
			
			OnCommand=cmd(zoom,0.67;y,-250;x,36);

			ProfileCommand=function(self)
				if optIndexPlayer == 1 then
					self:rotationy(180);
				end;
			end;
		};	

		--PREVIEW PROFILE TITLE.
		Def.ActorFrame{
			Name="profileTitleHeaderActorFrame";

			LoadActor(THEME:GetPathG("","ScreenPlayerProfileCustom/profileTitle")) .. {
				Name="ProfTitleBaseHeader";
				OnCommand=cmd(zoom,1;y,-300;x,56);
				ProfileCommand=function(self)
					if optIndexPlayer == 1 then
						self:rotationy(180);
					end;
				end;
			};

			Def.Sprite{
				Name="imgPreviewTitleHeader";
				OnCommand=function(self)				 	
				 	self:y(-300);
				 	self:x(56);
				 	--self:scaletoclipped(290,220);
				 
				 	--self:zoom(0.98);
				 	self:zoomto(0.494, 0.48);
				 	--self:scaletoclipped(320,40);

				end;
			};

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backtProfileTitle") )..{
				Name="basePreviewHeader";			
				OnCommand=function(self)
					self:y(-300);
					self:x(56);
				end;
			};

			Def.Sprite{
				Name="imgPreviewFrameTitleHeader";
				OnCommand=function(self)				 	
				 	self:y(-300);
				 	self:x(55);
				 	--self:scaletoclipped(290,220);
				 
				 	--self:zoom(0.98);
				 	self:zoomto(1, 1);
				 	--self:scaletoclipped(320,40);

				end;
			};

			LoadFont("_XoloPlayer")..{
					Name="previewTitleFontHeader";					
					OnCommand=function(self)
					self:y(-302);
					self:x(50);
					self:maxwidth(500);
					self:zoom(0.65);
					self:shadowlength(2);
					self:shadowcolor(color("#191919"));
					self:settext("");
					end;
			};

			LoadFont("_myriad pro")..{
					Name="previewTitleFromFontHeader";					
					OnCommand=function(self)
					self:y(-320);
					self:x(-88);
					self:maxwidth(500);
					self:horizalign("left");
					self:zoom(0.5);
					self:shadowlength(2);
					self:shadowcolor(color("#191919"));
					self:settext("");
					end;
			};

		};



		------------------------------


--[[
		LoadActor(THEME:GetPathG("","profiles/topth_base_perfil")) .. {
			
			OnCommand=cmd(zoom,0.9;zoomx,0.7;y,-250;x,39);

			ProfileCommand=function(self)
				if optIndexPlayer == 1 then
					self:rotationy(180);
				end;
			end;
		};	
]]
		--** END PREVIEW **

		--BACK OPT MENU
		LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/base.png") )..{
			OnCommand=function(self)
				self:zoom(0.6);
			end;
		};			

		--title
		Def.Sprite{
			Name="profileMenuTitle";
			OnCommand=function(self)
			 	self:zoom(0.8);		
				self:Load(THEME:GetPathG("","ScreenPlayerProfileCustom/profileMenuText"));
				self:y(-175);
			end;
		};

		--CENTER TEXT OF OPTIONS.

		LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/ws_arrow_to_left.png") )..{
			Name="arrLeft";
			OnCommand=function(self)
				self:zoom(0.3);
				self:x(arrLX);
			end;
		};	
		LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/ws_arrow_to_left.png") )..{
			Name="arrRight";
			OnCommand=function(self)
				self:rotationy(180);
				self:zoom(0.3);
				self:x(arrRX);
			end;
		};	
---
		Def.Quad{
			OnCommand=function(self)
				self:SetSize(300,35);
				self:blend("BlendMode_Add");
				self:diffusealpha(0.3);
				self:fadeleft(0.4);
				self:y(-1);
				self:faderight(0.4);
				self:diffuse(color("#ff00a8"));
			end;
		};

		Def.Sprite{
			Name="optTextNameLeft";
			OnCommand=function(self)			 	
				self:Load(THEME:GetPathG("","ScreenPlayerProfileCustom/"..dataOptions[#dataOptions]["imgfile"]));
				self:zoom(0.4);		
				self:x(-130);
				self:y(-30);
				self:fadeleft(0.3);
				self:diffusealpha(0.5);
			end;
		};



		Def.Sprite{
			Name="optTextNameRight";
			OnCommand=function(self)			 	
				self:Load(THEME:GetPathG("","ScreenPlayerProfileCustom/"..dataOptions[optPlayerActive[optIndexPlayer] + 1]["imgfile"]));
				self:zoom(0.4);		
				self:x(130);
				self:y(-30);
				self:faderight(0.3);
				self:diffusealpha(0.5);	
			end;
		};

		Def.Sprite{
			Name="optTextName";
			OnCommand=function(self)
			 	self:zoom(0.8);		
				self:Load(THEME:GetPathG("","ScreenPlayerProfileCustom/"..dataOptions[optPlayerActive[optIndexPlayer]]["imgfile"]));
			end;
		};
---
		--READY

		Def.ActorFrame{
			Name="readyPlayer";
			OnCommand=function(self)
				self:y(80);
				self:visible(false);
				
			end;


			Def.Quad{
				OnCommand=function(self)
					self:SetSize(140,32);
					self:blend("BlendMode_Add");
					self:diffusealpha(0.3);
					self:fadeleft(0.9);
					self:y(-1);
					self:faderight(0.9);
					self:diffuse(color("#ff00a8"));
					self:diffusealpha(0.4);

					self:diffuseramp();
					self:effectcolor1(color("#ffc60000"));
					self:effectcolor2(color("#ffc600"));			
					self:effectperiod(0.1);

				end;
			};

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/ReadyPlayer.png") )..{
				Name="readyPlayer";
				OnCommand=function(self)
					self:zoom(0.6);
					self:blend("BlendMode_Add");
				end;

				OffCommand=function(self)
					self:stoptweening();
					self:linear(0.15);
					self:diffusealpha(0);
				end;
			};	
		};



		--description
		LoadFont("_myriad pro")..{
			Name="descOptions";
			--OnCommand=cmd(shadowlength,1;shadowcolor,0,0,0,1;horizalign,center;y,130;x,0;settext,"Probando la descripcion de texto");
			OnCommand=function(self)
		        self:wrapwidthpixels(380)  -- Limita el ancho en píxeles donde el texto se ajustará automáticamente.
		        self:maxheight(100)        -- Establece el máximo espacio vertical que puede ocupar el texto.
		        self:vertspacing(-2) 
		        self:shadowlength(1);
		        self:shadowcolor(0,0,0,1);
		        self:horizalign(center);
		        self:y(140);
		        self:x(0);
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


		-- opt 1 banners
		Def.ActorFrame {
			Name="AvatarActor";
			OnCommand=function(self)
				self:visible(false);
			end;



			LoadFont("_TitleXolonium") .. {
				Name="totalAvatarsCounter";
				OnCommand=function(self)
					self:settext("0 / 0");
					self:zoom(0.6);
					self:y(-100);
			        self:shadowlength(3);
			        self:shadowcolor(0,0,0,1);
				end;
				OffCommand=cmd(finishtweening;visible,false);
			};


			LoadActor(THEME:GetPathG("","ScreenPlayerProfileCustom/backBannerBase 1x2"))..{
				Name="selectedBannerImage";
				OnCommand=function(self)				
					self:setstate(1);
					self:animate(false);
					self:zoom(1.1);
				end;
			};	

			LoadActor(THEME:GetPathG("","ScreenPlayerProfileCustom/backBannerBase 1x2"))..{
				Name="avatarOptionImageLeftBase";
				OnCommand=function(self)				
					self:zoom(0.45);	
					self:x(-140);
					self:y(-70);
					self:setstate(0);
					self:animate(false);					
				end;
			};

			LoadActor(THEME:GetPathG("","ScreenPlayerProfileCustom/backBannerBase 1x2"))..{
				Name="avatarOptionImageRightBase";
				OnCommand=function(self)				
					self:zoom(0.45);	
					self:x(140);
					self:y(-70);
					self:setstate(0);
					self:animate(false);					
				end;
			};

			LoadActor(THEME:GetPathG("","ScreenPlayerProfileCustom/back_banner_opt.png"))..{
				Name="avatarOptionImageLeft";
				OnCommand=function(self)				
					self:scaletoclipped(60,60);			
					self:x(-140);
					self:y(-70);
				end;
			};

			LoadActor(THEME:GetPathG("","ScreenPlayerProfileCustom/back_banner_opt.png"))..{
				Name="avatarOptionImageRight";
				OnCommand=function(self)				
					self:scaletoclipped(60,60);
					self:x(140);
					self:y(-70);
				end;
			};		

			LoadActor(THEME:GetPathG("","ScreenPlayerProfileCustom/back_banner_opt.png"))..{
				Name="avatarOptionImage";
				OnCommand=function(self)				
					self:scaletoclipped(145,145);			
				end;
			};	

			LoadActor(THEME:GetPathG( "","ScreenPlayerProfileCustom/boxCursorMarkerBig"))..{
				InitCommand=cmd(y,0;diffusealpha,1);
				OnCommand=function(self)
					self:queuecommand("Effect");
				end;
				EffectCommand=cmd(diffuseshift;effectcolor1,color("1,1,1,1");effectcolor2,color("1,1,1,0.5");effectperiod,1;queuecommand,"Zoom");
				ZoomCommand=cmd(finishtweening;zoom,1;linear,0.4;zoom,0.93;linear,0.4;zoom,1;queuecommand,"Zoom");
				OffCommand=function(self)
					self:stoptweening();
					self:linear(0.15);
					self:diffusealpha(0);
				end;
			};

		};

		-- opt 2 backgrounds
		Def.ActorFrame {
			Name="BackgroundActor";
			OnCommand=function(self)
				self:visible(false);
			end;


			Def.Quad{
				OnCommand=function(self)
					self:SetSize(420,35);
					self:blend("BlendMode_Add");
					self:diffusealpha(0.3);
					self:fadeleft(0.4);
					self:y(-1);
					self:faderight(0.4);
					self:diffuse(color("#ff00a8"));
				end;
			};

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
				Name="backgroundOptionUp2_base";
				OnCommand=function(self)						
					self:y(-112);
					self:x(-70);
					self:zoom(0.46);
					self:zoomx(0.47);
					self:animate(false);
					self:setstate(0);
					self:diffusealpha(0.5);
				end;
			};

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/back_background_opt.png") )..{
				Name="backgroundOptionUp2";
				OnCommand=function(self)	
					self:scaletoclipped(220,35);
					self:y(-112);
					self:x(-70);
					self:diffusealpha(0.5);
				end;
			};


			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
				Name="backgroundOptionUp1_base";
				OnCommand=function(self)						
					self:y(-60);
					self:x(-40);
					self:zoom(0.52);
					self:zoomx(0.51);
					self:animate(false);
					self:setstate(0);
				end;
			};

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/back_background_opt.png") )..{
				Name="backgroundOptionUp1";
				OnCommand=function(self)	
					self:scaletoclipped(240,40);
					self:y(-60);
					self:x(-40);
				end;
			};

			--**************************
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
				Name="backgroundOptionDown1_base";
				OnCommand=function(self)						
					self:y(56);
					self:x(40);
					self:zoom(0.52);
					self:zoomx(0.51);
					self:animate(false);
					self:setstate(0);
				end;
			};			
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/back_background_opt.png") )..{
				Name="backgroundOptionDown1";
				OnCommand=function(self)	
					self:scaletoclipped(240,40);
					self:y(56);
					self:x(40);
				end;
			};

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
				Name="backgroundOptionDown2_base";
				OnCommand=function(self)						
					self:y(108);
					self:x(70);
					self:zoom(0.46);
					self:zoomx(0.47);
					self:animate(false);
					self:setstate(0);
					self:diffusealpha(0.5);
				end;
			};			
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/back_background_opt.png") )..{
				Name="backgroundOptionDown2";
				OnCommand=function(self)	
					self:scaletoclipped(220,35);
					self:y(108);
					self:x(70);
					self:diffusealpha(0.5);
				end;
			};

			--*********************--
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
				Name="selectedBackgroundOption";
				OnCommand=function(self)	
					self:zoom(0.67);
					self:zoomx(0.60);
					self:y(-2);
					self:animate(false);
					self:setstate(1);
				end;
			};

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/back_background_opt.png") )..{
				Name="backgroundOption";
				OnCommand=function(self)	
					self:scaletoclipped(284,55);
					self:y(-2);
				end;
			};

			LoadActor(THEME:GetPathG( "","ScreenPlayerProfileCustom/cursorMarkerBig"))..{
				InitCommand=cmd(y,-2;diffusealpha,1);
				OnCommand=function(self)
					self:queuecommand("Effect");
				end;
				EffectCommand=cmd(diffuseshift;effectcolor1,color("1,1,1,1");effectcolor2,color("1,1,1,0.5");effectperiod,1;queuecommand,"Zoom");
				ZoomCommand=cmd(finishtweening;zoom,1;linear,0.4;zoom,0.96;linear,0.4;zoom,1;queuecommand,"Zoom");
				OffCommand=function(self)
					self:stoptweening();
					self:linear(0.15);
					self:diffusealpha(0);
				end;
			};



			LoadFont("_TitleXolonium") .. {
				Name="totalBackgroundCounter";
				OnCommand=function(self)
					self:settext("0 / "..#background_list);
					self:zoom(0.35);
					self:y(-45);
					self:x(120);
			        self:shadowlength(1);
			        self:shadowcolor(0,0,0,1);
				end;
				OffCommand=cmd(finishtweening;visible,false);
			};
		};

		-- opt 3 difficulty actors
		Def.ActorFrame {
			Name="difficultyListActor";
			OnCommand=function(self)
				self:visible(false);
			end;


			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
				Name="nomDiffPluginLeftBack";
				OnCommand=function(self)	
					self:zoom(0.3);
					self:zoom(0.25);
					self:y(-135);
					self:x(-130);
					self:animate(false)
					self:setstate(0);
					self:diffusealpha(0.7);
				end;
			};

			LoadFont("_TitleXolonium")..{
						Name="nomDiffPluginLeft";
						Text="LEFT";
						OnCommand=function(self)
							self:y(-136);
							self:x(-130);
							self:zoom(0.45);
							self:maxwidth(180);
							self:horizalign("center");
							self:diffusealpha(0.9);
						end;
			};

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
				Name="nomDiffPluginRightBack";
				OnCommand=function(self)	
					self:zoom(0.3);
					self:zoom(0.25);
					self:y(-135);
					self:x(130);
					self:animate(false)
					self:setstate(0);
					self:diffusealpha(0.7);
				end;
			};

			LoadFont("_TitleXolonium")..{
						Name="nomDiffPluginRight";
						Text="RIGHT";
						OnCommand=function(self)
							self:y(-136);
							self:x(130);
							self:zoom(0.45);
							self:maxwidth(180);
							self:horizalign("center");
							self:diffusealpha(0.9);
						end;						
			};

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
				Name="selectedDiffPlugin";
				OnCommand=function(self)	
					self:zoom(0.3);
					self:zoom(0.25);
					self:y(-128);
					self:animate(false)
					self:setstate(1);
				end;
			};


			LoadFont("_TitleXolonium")..{
						Name="nomDiffPlugin";
						Text="-";
						OnCommand=function(self)
							self:y(-129);
							self:zoom(0.55);
							self:maxwidth(180);
						end;
			};


			LoadActor(THEME:GetPathG( "","ScreenPlayerProfileCustom/CURCW"))..{
				InitCommand=cmd(y,-129;diffusealpha,1;animate,false;setstate,0);
				OnCommand=function(self)
					self:queuecommand("Effect");
				end;
				EffectCommand=cmd(diffuseshift;effectcolor1,color("1,1,1,1");effectcolor2,color("1,1,1,0.5");effectperiod,1;queuecommand,"Zoom");
				ZoomCommand=cmd(finishtweening;zoom,1;linear,0.4;zoom,0.93;linear,0.4;zoom,1;queuecommand,"Zoom");
				OffCommand=function(self)
					self:stoptweening();
					self:linear(0.15);
					self:diffusealpha(0);
				end;
			};

			LoadFont("_TitleXolonium") .. {
				Name="totalDiffListCounter";
				OnCommand=function(self)
					self:zoom(0.45);
					self:y(-105);
					self:x(0);
			        self:shadowlength(1);
			        self:shadowcolor(0,0,0,1);
				end;
				OffCommand=cmd(finishtweening;visible,false);
			};

			Def.Sprite{
				Name="previewDiff";
				OnCommand=function(self)
				 	self:zoom(0.8);
				 	self:y(0);
				 	self:scaletoclipped(260,260);
				end;
			};
		};

		-- opt 4 evaluation 
		Def.ActorFrame {

			Name="evaluationSkinListActor";
			OnCommand=function(self)
				self:visible(false);
			end;
			--**
				LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
					Name="selectedEvaluationSkinLeft";
					OnCommand=function(self)	
						self:zoom(0.3);
						self:zoom(0.25);
						self:y(-134);
						self:x(-130);
						self:animate(false)
						self:setstate(0);
					end;
				};

				LoadFont("_TitleXolonium")..{
					Name="nomEvaluationSkinLeft";
					Text="-";
					OnCommand=function(self)
						self:y(-136);
						self:x(-130);
						self:zoom(0.55);
					end;
				};

				LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
					Name="selectedEvaluationSkinRight";
					OnCommand=function(self)	
						self:zoom(0.3);
						self:zoom(0.25);
						self:y(-134);
						self:x(130);
						self:animate(false)
						self:setstate(0);
					end;
				};

				LoadFont("_TitleXolonium")..{
					Name="nomEvaluationSkinRight";
					Text="-";
					OnCommand=function(self)
						self:y(-136);
						self:x(130);
						self:zoom(0.55);
					end;
				};

			--**

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
				Name="selectedEvaluationSkin";
				OnCommand=function(self)	
					self:zoom(0.3);
					self:zoom(0.25);
					self:y(-126);
					self:animate(false)
					self:setstate(1);
				end;
			};

			LoadFont("_TitleXolonium")..{
						Name="nomEvaluationSkin";
						Text="-";
						OnCommand=function(self)
							self:y(-128);
							self:zoom(0.55);
						end;
			};

			LoadActor(THEME:GetPathG( "","ScreenPlayerProfileCustom/CURCW"))..{
				InitCommand=cmd(y,-129;diffusealpha,1;animate,false;setstate,0);
				OnCommand=function(self)
					self:queuecommand("Effect");
				end;
				EffectCommand=cmd(diffuseshift;effectcolor1,color("1,1,1,1");effectcolor2,color("1,1,1,0.5");effectperiod,1;queuecommand,"Zoom");
				ZoomCommand=cmd(finishtweening;zoom,1;linear,0.4;zoom,0.93;linear,0.4;zoom,1;queuecommand,"Zoom");
				OffCommand=function(self)
					self:stoptweening();
					self:linear(0.15);
					self:diffusealpha(0);
				end;
			};			

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/base_selected.png") )..{
				Name="selectedEvaluationSkinImage";
				OnCommand=function(self)	
				 	self:zoom(0.29);
				 	self:zoomx(0.41);
				 	self:y(4);
				 	self:diffusealpha(1);
				end;
			};

			Def.Sprite{
				Name="previewEvaluationSkin";
				OnCommand=function(self)
				 	self:zoom(0.8);
				 	self:y(4);
				 	self:scaletoclipped(350,250);
				end;
			};

			LoadFont("_TitleXolonium") .. {
				Name="totalEvaluationCounter";
				OnCommand=function(self)
					self:zoom(0.45);
					self:y(-105);
					self:x(0);
			        self:shadowlength(1);
			        self:shadowcolor(0,0,0,1);
				end;
				OffCommand=cmd(finishtweening;visible,false);
			};

		};

		-- frameskin
		Def.ActorFrame {
			Name="frameSkinListActor";
			OnCommand=function(self)
				self:visible(false);
			end;

			--***
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
				Name="selectedFrameSkinLeft";
				OnCommand=function(self)	
					self:zoom(0.3);
					self:zoom(0.25);
					self:y(-134);
					self:x(-130);
					self:animate(false)
					self:setstate(0);
				end;
			};

			LoadFont("_TitleXolonium")..{
					Name="nomFrameSkinLeft";
					Text="-";
					OnCommand=function(self)
						self:y(-136);
						self:x(-130);
						self:zoom(0.55);
					end;
			};

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
				Name="selectedFrameSkinRight";
				OnCommand=function(self)	
					self:zoom(0.3);
					self:zoom(0.25);
					self:y(-134);
					self:x(130);
					self:animate(false)
					self:setstate(0);
				end;
			};

			LoadFont("_TitleXolonium")..{
					Name="nomFrameSkinRight";
					Text="-";
					OnCommand=function(self)
						self:y(-136);
						self:x(130);
						self:zoom(0.55);
					end;
			};

			--***

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
				Name="selectedFrameSkin";
				OnCommand=function(self)	
					self:zoom(0.3);
					self:zoom(0.25);
					self:y(-128);
					self:animate(false)
					self:setstate(1);
				end;
			};

			LoadFont("_TitleXolonium")..{
					Name="nomFrameSkin";
					Text="-";
					OnCommand=function(self)
						self:y(-130);
						self:zoom(0.55);
					end;
			};

			LoadActor(THEME:GetPathG( "","ScreenPlayerProfileCustom/CURCW"))..{
				InitCommand=cmd(y,-129;diffusealpha,1;animate,false;setstate,0);
				OnCommand=function(self)
					self:queuecommand("Effect");
				end;
				EffectCommand=cmd(diffuseshift;effectcolor1,color("1,1,1,1");effectcolor2,color("1,1,1,0.5");effectperiod,1;queuecommand,"Zoom");
				ZoomCommand=cmd(finishtweening;zoom,1;linear,0.4;zoom,0.93;linear,0.4;zoom,1;queuecommand,"Zoom");
				OffCommand=function(self)
					self:stoptweening();
					self:linear(0.15);
					self:diffusealpha(0);
				end;
			};

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/base_selected.png") )..{
				Name="selectedFrameSkinImage";
				OnCommand=function(self)	
				 	self:zoom(0.29);
				 	self:zoomx(0.43);
				 	self:y(4);
				 	self:diffusealpha(1);
				end;
			};

			Def.Sprite{
				Name="previewFrameSkin";
				OnCommand=function(self)
				 	self:zoom(0.8);
				 	self:y(4);
				 	self:scaletoclipped(380,255);
				end;
			};

			LoadFont("_TitleXolonium") .. {
				Name="totalFrameCounter";
				OnCommand=function(self)
					self:zoom(0.45);
					self:y(-105);
					self:x(0);
			        self:shadowlength(1);
			        self:shadowcolor(0,0,0,1);
				end;
				OffCommand=cmd(finishtweening;visible,false);
			};

		};


		-- command window
		Def.ActorFrame {
			Name="CommandWindowListActor";
			OnCommand=function(self)
				self:visible(false);
			end;

			--TOP OPTIONS
			-- [ x ] [   ] [   ]
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
				Name="selectedCwLeft";
				OnCommand=function(self)	
					self:zoom(0.3);
					self:zoom(0.25);
					self:y(-134);
					self:x(-130);
					self:animate(false)
					self:setstate(0);
					self:diffusealpha(0.3);
					self:fadeleft(0.5);
				end;
			};

			LoadFont("_TitleXolonium")..{
					Name="nomCwLeft";
					Text="-";
					OnCommand=function(self)
						self:y(-136);
						self:x(-130);
						self:maxwidth(200);
						self:zoom(0.55);
					end;
			};

			-- [  ] [    ] [  X  ]
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
				Name="selectedCwRight";
				OnCommand=function(self)	
					self:zoom(0.3);
					self:zoom(0.25);
					self:y(-134);
					self:x(130);
					self:animate(false)
					self:setstate(0);
					self:diffusealpha(0.3);
					self:faderight(0.5);
				end;
			};

			LoadFont("_TitleXolonium")..{
					Name="nomCwRight";
					Text="-";
					OnCommand=function(self)
						self:y(-136);
						self:x(130);
						self:maxwidth(200);
						self:zoom(0.55);
					end;
			};

			--***
			-- [  ] [  X  ] [   ]
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
				Name="selectedCwSkin";
				OnCommand=function(self)	
					self:zoom(0.3);
					self:zoom(0.25);
					self:y(-128);
					self:animate(false)
					self:setstate(1);
				end;
			};

			LoadFont("_TitleXolonium")..{
					Name="nomCwSkin";
					Text="-";
					OnCommand=function(self)
						self:y(-130);
						self:maxwidth(200);
						self:zoom(0.55);
					end;
			};

			--
			LoadActor(THEME:GetPathG( "","ScreenPlayerProfileCustom/CURCW"))..{
				InitCommand=cmd(y,-129;diffusealpha,1;animate,false;setstate,0);
				OnCommand=function(self)
					self:queuecommand("Effect");
				end;
				EffectCommand=cmd(diffuseshift;effectcolor1,color("1,1,1,1");effectcolor2,color("1,1,1,0.5");effectperiod,1;queuecommand,"Zoom");
				ZoomCommand=cmd(finishtweening;zoom,1;linear,0.4;zoom,0.93;linear,0.4;zoom,1;queuecommand,"Zoom");
				OffCommand=function(self)
					self:stoptweening();
					self:linear(0.15);
					self:diffusealpha(0);
				end;
			};

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/base_selected.png") )..{
				Name="selectedCwImage";
				OnCommand=function(self)	
				 	self:zoom(0.29);
				 	self:zoomx(0.43);
				 	self:y(4);
				 	self:diffusealpha(1);
				 	self:blend("BlendMode_Add");
				end;
			};

			Def.Sprite{
				Name="previewCw";
				OnCommand=function(self)				 	
				 	self:y(4);
				 	--self:scaletoclipped(290,220);
				 	self:zoomto(290,220);
				 	self:zoom(0.38);
				end;
			};

			LoadFont("_TitleXolonium") .. {
				Name="totalFrameCounter";
				OnCommand=function(self)
					self:zoom(0.45);
					self:y(-105);
					self:x(0);
			        self:shadowlength(1);
			        self:shadowcolor(0,0,0,1);
				end;
				OffCommand=cmd(finishtweening;visible,false);
			};

		};

		--INFO SHCEME
		Def.ActorFrame {
			Name="InfoSchemeListActor";
			OnCommand=function(self)
				self:visible(false);
			end;

			--TOP OPTIONS
			-- [ x ] [   ] [   ]

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/selectedArrow") )..{
				Name="selectedArrowLeft";
				OnCommand=function(self)	
					self:zoom(0.5);
					self:y(-120);
					self:x(-130);
					self:visible(false);
				end;
			};

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/selectedArrow") )..{
				Name="selectedArrowRight";
				OnCommand=function(self)	
					self:zoom(0.5);
					self:y(-120);
					self:x(130);
					self:visible(false);
				end;
			};			
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/selectedArrow") )..{
				Name="selectedArrowCenter";
				OnCommand=function(self)	
					self:zoom(0.5);
					self:y(-110);
					self:x(0);
					self:visible(false);
				end;
			};

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
				Name="selectedISchemeLeft";
				OnCommand=function(self)	
					self:zoom(0.3);
					self:zoom(0.25);
					self:y(-134);
					self:x(-130);
					self:animate(false)
					self:setstate(0);
					self:diffusealpha(0.3);
					self:fadeleft(0.5);
				end;
			};


			LoadFont("_TitleXolonium")..{
					Name="nomISchemeLeft";
					Text="-";
					OnCommand=function(self)
						self:y(-136);
						self:x(-130);
						self:maxwidth(200);
						self:zoom(0.55);
					end;
			};

			-- [  ] [    ] [  X  ]
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
				Name="selectedISchemeRight";
				OnCommand=function(self)	
					self:zoom(0.3);
					self:zoom(0.25);
					self:y(-134);
					self:x(130);
					self:animate(false)
					self:setstate(0);
					self:diffusealpha(0.3);
					self:faderight(0.5);
				end;
			};

			LoadFont("_TitleXolonium")..{
					Name="nomISchemeRight";
					Text="-";
					OnCommand=function(self)
						self:y(-136);
						self:x(130);
						self:maxwidth(200);
						self:zoom(0.55);
					end;
			};

			--***
			-- [  ] [  X  ] [   ]
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
				Name="selectedISchemeSkin";
				OnCommand=function(self)	
					self:zoom(0.3);
					self:zoom(0.25);
					self:y(-128);
					self:animate(false)
					self:setstate(1);
				end;
			};

			LoadFont("_TitleXolonium")..{
					Name="nomISchemeSkin";
					Text="-";
					OnCommand=function(self)
						self:y(-130);
						self:maxwidth(200);
						self:zoom(0.55);
					end;
			};

			--
			LoadActor(THEME:GetPathG( "","ScreenPlayerProfileCustom/CURCW"))..{
				InitCommand=cmd(y,-129;diffusealpha,1;animate,false;setstate,0);
				OnCommand=function(self)
					self:queuecommand("Effect");
				end;
				EffectCommand=cmd(diffuseshift;effectcolor1,color("1,1,1,1");effectcolor2,color("1,1,1,0.5");effectperiod,1;queuecommand,"Zoom");
				ZoomCommand=cmd(finishtweening;zoom,1;linear,0.4;zoom,0.93;linear,0.4;zoom,1;queuecommand,"Zoom");
				OffCommand=function(self)
					self:stoptweening();
					self:linear(0.15);
					self:diffusealpha(0);
				end;
			};

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/base_selected.png") )..{
				Name="selectedISchemeImage";
				OnCommand=function(self)	
				 	self:zoom(0.29);
				 	self:zoomx(0.43);
				 	self:y(4);
				 	self:diffusealpha(1);
				 	self:blend("BlendMode_Add");
				end;
			};

			Def.Quad {
					InitCommand=cmd(zoomto,285,190;diffuse,0,0,0,0.5;y,5);
			};

			Def.Sprite{
				Name="previewIScheme";
				OnCommand=function(self)				 	
				 	self:y(4);
				 	--self:scaletoclipped(290,220);
				 	self:zoomto(290,200);
				 	self:zoom(0.58);
				end;
			};

			LoadFont("_TitleXolonium") .. {
				Name="totalFrameCounterIScheme";
				OnCommand=function(self)
					self:zoom(0.45);
					self:y(-105);
					self:x(0);
			        self:shadowlength(1);
			        self:shadowcolor(0,0,0,1);
				end;
				OffCommand=cmd(finishtweening;visible,false);
			};

		};


		--Profile Holder skin
		Def.ActorFrame {
			Name="profileHolderSkinActor";
			OnCommand=function(self)
				self:visible(false);
			end;

			--TOP OPTIONS
			-- [ x ] [   ] [   ]

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/selectedArrow") )..{
				Name="selectedArrowLeft";
				OnCommand=function(self)	
					self:zoom(0.5);
					self:y(-120);
					self:x(-130);
					self:visible(false);
				end;
			};

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/selectedArrow") )..{
				Name="selectedArrowRight";
				OnCommand=function(self)	
					self:zoom(0.5);
					self:y(-120);
					self:x(130);
					self:visible(false);
				end;
			};			
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/selectedArrow") )..{
				Name="selectedArrowCenter";
				OnCommand=function(self)	
					self:zoom(0.5);
					self:y(-110);
					self:x(0);
					self:visible(false);
				end;
			};

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
				Name="selectedProfileHolderLeft";
				OnCommand=function(self)	
					self:zoom(0.3);
					self:zoom(0.25);
					self:y(-134);
					self:x(-130);
					self:animate(false)
					self:setstate(0);
					self:diffusealpha(0.3);
					self:fadeleft(0.5);
				end;
			};


			LoadFont("_TitleXolonium")..{
					Name="nomProfileHolderLeft";
					Text="-";
					OnCommand=function(self)
						self:y(-136);
						self:x(-130);
						self:maxwidth(200);
						self:zoom(0.55);
					end;
			};

			-- [  ] [    ] [  X  ]
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
				Name="selectedProfileHolderRight";
				OnCommand=function(self)	
					self:zoom(0.3);
					self:zoom(0.25);
					self:y(-134);
					self:x(130);
					self:animate(false)
					self:setstate(0);
					self:diffusealpha(0.3);
					self:faderight(0.5);
				end;
			};

			LoadFont("_TitleXolonium")..{
					Name="nomProfileHolderRight";
					Text="-";
					OnCommand=function(self)
						self:y(-136);
						self:x(130);
						self:maxwidth(200);
						self:zoom(0.55);
					end;
			};

			--***
			-- [  ] [  X  ] [   ]
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
				Name="selectedProfileHolderSkin";
				OnCommand=function(self)	
					self:zoom(0.3);
					self:zoom(0.25);
					self:y(-128);
					self:animate(false)
					self:setstate(1);
				end;
			};

			LoadFont("_TitleXolonium")..{
					Name="nomProfileHolderSkin";
					Text="-";
					OnCommand=function(self)
						self:y(-130);
						self:maxwidth(200);
						self:zoom(0.55);
					end;
			};

			--
			LoadActor(THEME:GetPathG( "","ScreenPlayerProfileCustom/CURCW"))..{
				InitCommand=cmd(y,-129;diffusealpha,1;animate,false;setstate,0);
				OnCommand=function(self)
					self:queuecommand("Effect");
				end;
				EffectCommand=cmd(diffuseshift;effectcolor1,color("1,1,1,1");effectcolor2,color("1,1,1,0.5");effectperiod,1;queuecommand,"Zoom");
				ZoomCommand=cmd(finishtweening;zoom,1;linear,0.4;zoom,0.93;linear,0.4;zoom,1;queuecommand,"Zoom");
				OffCommand=function(self)
					self:stoptweening();
					self:linear(0.15);
					self:diffusealpha(0);
				end;
			};

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/base_selected.png") )..{
				Name="selectedProfileHolderImage";
				OnCommand=function(self)	
				 	self:zoom(0.29);
				 	self:zoomx(0.43);
				 	self:y(4);
				 	self:diffusealpha(1);
				 	self:blend("BlendMode_Add");
				end;
			};

			Def.Quad {
					InitCommand=cmd(zoomto,285,190;diffuse,0,0,0,0.5;y,5);
			};

			Def.Sprite{
				Name="previewProfileHolder";
				OnCommand=function(self)				 	
				 	self:y(4);
				 	--self:scaletoclipped(290,220);
				 	self:zoomto(290,200);
				 	self:zoom(0.58);
				end;
			};

			LoadFont("_TitleXolonium") .. {
				Name="totalFrameCounterProfileHolder";
				OnCommand=function(self)
					self:zoom(0.45);
					self:y(-105);
					self:x(0);
			        self:shadowlength(1);
			        self:shadowcolor(0,0,0,1);
				end;
				OffCommand=cmd(finishtweening;visible,false);
			};

		};


		-- WALLPAPER
		Def.ActorFrame {
			Name="wallpaperActor";
			OnCommand=function(self)
				self:visible(false);
			end;

			--TOP OPTIONS
			-- [ x ] [   ] [   ]

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/selectedArrow") )..{
				Name="selectedArrowLeft";
				OnCommand=function(self)	
					self:zoom(0.5);
					self:y(-120);
					self:x(-130);
					self:visible(false);
				end;
			};

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/selectedArrow") )..{
				Name="selectedArrowRight";
				OnCommand=function(self)	
					self:zoom(0.5);
					self:y(-120);
					self:x(130);
					self:visible(false);
				end;
			};			
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/selectedArrow") )..{
				Name="selectedArrowCenter";
				OnCommand=function(self)	
					self:zoom(0.5);
					self:y(-110);
					self:x(0);
					self:visible(false);
				end;
			};

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
				Name="selectedWallpaperLeft";
				OnCommand=function(self)	
					self:zoom(0.3);
					self:zoom(0.25);
					self:y(-134);
					self:x(-130);
					self:animate(false)
					self:setstate(0);
					self:diffusealpha(0.3);
					self:fadeleft(0.5);
				end;
			};


			LoadFont("_TitleXolonium")..{
					Name="nomWallpaperLeft";
					Text="-";
					OnCommand=function(self)
						self:y(-136);
						self:x(-130);
						self:maxwidth(200);
						self:zoom(0.55);
					end;
			};

			-- [  ] [    ] [  X  ]
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
				Name="selectedWallpaperRight";
				OnCommand=function(self)	
					self:zoom(0.3);
					self:zoom(0.25);
					self:y(-134);
					self:x(130);
					self:animate(false)
					self:setstate(0);
					self:diffusealpha(0.3);
					self:faderight(0.5);
				end;
			};

			LoadFont("_TitleXolonium")..{
					Name="nomWallpaperRight";
					Text="-";
					OnCommand=function(self)
						self:y(-136);
						self:x(130);
						self:maxwidth(200);
						self:zoom(0.55);
					end;
			};

			--***
			-- [  ] [  X  ] [   ]
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backProfileOpt 1x2") )..{
				Name="selectedWallpaperSkin";
				OnCommand=function(self)	
					self:zoom(0.3);
					self:zoom(0.25);
					self:y(-128);
					self:animate(false)
					self:setstate(1);
				end;
			};

			LoadFont("_TitleXolonium")..{
					Name="nomWallpaperSkin";
					Text="-";
					OnCommand=function(self)
						self:y(-130);
						self:maxwidth(200);
						self:zoom(0.55);
					end;
			};

			--
			LoadActor(THEME:GetPathG( "","ScreenPlayerProfileCustom/CURCW"))..{
				InitCommand=cmd(y,-129;diffusealpha,1;animate,false;setstate,0);
				OnCommand=function(self)
					self:queuecommand("Effect");
				end;
				EffectCommand=cmd(diffuseshift;effectcolor1,color("1,1,1,1");effectcolor2,color("1,1,1,0.5");effectperiod,1;queuecommand,"Zoom");
				ZoomCommand=cmd(finishtweening;zoom,1;linear,0.4;zoom,0.93;linear,0.4;zoom,1;queuecommand,"Zoom");
				OffCommand=function(self)
					self:stoptweening();
					self:linear(0.15);
					self:diffusealpha(0);
				end;
			};

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/base_selected.png") )..{
				Name="selectedWallpaperImageHolder";
				OnCommand=function(self)	
				 	self:zoom(0.29);
				 	self:zoomx(0.43);
				 	self:y(4);
				 	self:diffusealpha(1);
				 	self:blend("BlendMode_Add");
				end;
			};

			Def.Quad {
					InitCommand=cmd(zoomto,285,190;diffuse,0,0,0,0.5;y,5);
			};

			Def.Sprite{
				Name="previewWallpaper";
				OnCommand=function(self)				 	
				 	self:y(4);
				 	--self:scaletoclipped(290,220);
				 	self:zoomto(290,200);
				 	self:zoom(0.57);
				end;
			};

			LoadFont("_TitleXolonium") .. {
				Name="totalFrameCounterWallpaper";
				OnCommand=function(self)
					self:zoom(0.45);
					self:y(-105);
					self:x(0);
			        self:shadowlength(1);
			        self:shadowcolor(0,0,0,1);
				end;
				OffCommand=cmd(finishtweening;visible,false);
			};

		};


		Def.ActorFrame {
			Name="themeOptionsActor";
			OnCommand=function(self)
				self:visible(false);
			end;

			--TOP OPTIONS
			-- [ x ] [   ] [   ]
			LoadFont("_TitleXolonium")..{
					Name="nomThemeOptionLeft";
					Text="-";
					OnCommand=function(self)
						self:y(-50);
						self:x(-130);
						self:maxwidth(200);
						self:zoom(0.55);
					end;
			};


			LoadFont("_TitleXolonium")..{
					Name="nomThemeOptionRight";
					Text="-";
					OnCommand=function(self)
						self:y(-50);
						self:x(130);
						self:maxwidth(200);
						self:zoom(0.55);
					end;
			};

			LoadFont("_TitleXolonium")..{
					Name="nomThemeOption";
					Text="-";
					OnCommand=function(self)
						self:y(-4);
						self:maxwidth(500);
						self:zoom(0.7);
					self:shadowlength(3);
					self:shadowcolor(color("#191919"));
					end;
			};


			LoadFont("normalxolonium 15x15")..{
					Name="descThemeOption";
					Text="-";
					OnCommand=function(self)
						self:y(40);
						self:maxwidth(600);
						self:zoom(0.55);
					end;
			};

			--opt
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/global/optGlobal 1x2") )..{
				Name="optPos";			
				OnCommand=function(self)
					self:zoom(0.95);
					self:y(82);
					self:x(-50);
					self:animate(false);
					self:setstate(0);
				end;
			};

			LoadFont("_TitleXolonium")..{
				OnCommand=function(self)
						self:zoom(0.6);
						self:diffusealpha(1);
						self:y(80);
						self:x(-50);
						self:maxwidth(500);
						self:settext("ON");
				end;
			};	

			LoadFont("_TitleXolonium")..{
				OnCommand=function(self)
						self:zoom(0.6);
						self:diffusealpha(1);
						self:y(80);
						self:x(50);
						self:maxwidth(500);
						self:settext("OFF");
				end;
			};	


			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/base_selected") )..{
				Name="basePreview";			
				OnCommand=function(self)
					self:zoomy(0.12);
					self:zoomx(0.5);
					self:y(-110);
					self:x(0);
				end;
			};

			Def.Sprite{
				Name="previewThemeOption";
				OnCommand=function(self)				 	
				 	self:y(-110);
				 	--self:scaletoclipped(290,220);
				 	self:zoomto(290,200);
				 	self:zoom(0.6);
				end;
			};

			--
			LoadActor(THEME:GetPathG( "","ScreenPlayerProfileCustom/CURCW"))..{
				InitCommand=cmd(y,-0;diffusealpha,1;animate,false;setstate,0);
				OnCommand=function(self)
					self:queuecommand("Effect");
				end;
				EffectCommand=cmd(diffuseshift;effectcolor1,color("1,1,1,1");effectcolor2,color("1,1,1,0.5");effectperiod,1;queuecommand,"Zoom");
				ZoomCommand=cmd(finishtweening;zoom,1.1;linear,0.4;zoom,1;linear,0.6;zoom,1.1;queuecommand,"Zoom");
				OffCommand=function(self)
					self:stoptweening();
					self:linear(0.15);
					self:diffusealpha(0);
				end;
			};

			LoadFont("_TitleXolonium") .. {
				Name="totalFrameCounterProfileHolder";
				OnCommand=function(self)
					self:zoom(0.45);
					self:y(-105);
					self:x(0);
			        self:shadowlength(1);
			        self:shadowcolor(0,0,0,1);
				end;
				OffCommand=cmd(finishtweening;visible,false);
			};

		};


		Def.ActorFrame {
			Name="ProfileTitlesActor";
			OnCommand=function(self)
				self:visible(false);
			end;

			--Actor frame for Mod Installed.
			Def.ActorFrame{
				Name="nomModActorFrame";
				OnCommand=function(self)
					self:visible(true);
				end;
				LoadFont("_TitleXolonium")..{
						Name="nomModOptionLeft";
						Text="Tricolor Title List";
						OnCommand=function(self)
							self:y(-50);
							self:x(-110);
							self:maxwidth(280);
							self:zoom(0.55);
						end;
				};

				LoadFont("_TitleXolonium")..{
						Name="nomModOptionRight";
						Text="xsanity Title List";
						OnCommand=function(self)
							self:y(-50);
							self:x(110);
							self:maxwidth(280);
							self:zoom(0.55);
						end;
				};

				LoadFont("_TitleXolonium")..{
						Name="nomModOption";
						Text="xsanity Title List";
						OnCommand=function(self)
							self:y(-4);
							self:maxwidth(500);
							self:zoom(0.7);
						self:shadowlength(3);
						self:shadowcolor(color("#191919"));
						end;
				};


				LoadFont("normalxolonium 15x15")..{
						Name="descTitleMod";
						Text="Select the list of titles you want to expand";
						OnCommand=function(self)
							self:y(60);
							self:maxwidth(600);
							self:zoom(0.6);
						end;
				};

			};

			Def.ActorFrame{
				Name="listTitlesActorFrame";
				OnCommand=function(self)
					self:visible(false);
					self:y(-30);
				end;
				clearInnerCommand=function(self)
					self:GetChild("unlockTotalsTitles"):settext("0/0");
					self:GetChild("ModNameSelected"):settext("");

					self:GetChild("u2TitleOption"):settext("");
					self:GetChild("u1TitleOption"):settext("");
					self:GetChild("centerTitleOption"):settext("");
					self:GetChild("d1TitleOption"):settext("");
					self:GetChild("d2TitleOption"):settext("");
					self:GetChild("selectedTitle"):visible(false);
					self:GetChild("msgTitle"):settext("");
					self:GetChild("previewTitleFont"):settext("");
				end;
				LoadFont("_TitleXolonium")..{
						Name="ModNameSelected";
						Text="";
						OnCommand=function(self)
							self:y(-115);
							self:x(0);
							self:maxwidth(500);
							self:zoom(0.5);
						self:shadowlength(3);
						self:shadowcolor(color("#191919"));
						end;
				};

				LoadFont("_TitleXolonium")..{
						Name="unlockTotalsTitles";
						Text="0/0";
						OnCommand=function(self)
							self:y(-113);
							self:x(183);
							self:maxwidth(500);
							self:horizalign("right");
							self:zoom(0.4);
						self:shadowlength(2);
						self:shadowcolor(color("#191919"));
						end;
				};

				LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/base_selected_darker") )..{
					Name="basePreview";			
					OnCommand=function(self)
						self:zoomy(0.3);
						self:zoomx(0.55);
						self:y(0);
						self:x(0);
					end;
				};

				LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/base_selected_darker") )..{
					Name="basePreview";			
					OnCommand=function(self)
						self:zoomy(0.11);
						self:zoomx(0.55);
						self:y(145);
						self:x(0);
					end;
				};

				--PREVIEW
				LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/profileTitle") )..{
					Name="basePreview";			
					OnCommand=function(self)
						self:y(130);
						self:x(0);
					end;
				};

				Def.Sprite{
					Name="imgPreviewTitle";
					OnCommand=function(self)				 	
					 	self:y(130);
					 	self:x(0);
					 	--self:scaletoclipped(290,220);
					 
					 	--self:zoom(0.98);
					 	self:zoomto(0.495, 0.48);
					 	--self:scaletoclipped(320,40);

					end;
				};

				LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/backtProfileTitle") )..{
					Name="basePreviewTop";			
					OnCommand=function(self)
						self:y(130);
						self:x(0);
					end;
				};


				Def.Sprite{
					Name="imgPreviewFrameTitle";
					OnCommand=function(self)				 	
					 	self:y(130);
					 	self:x(0);
					 	--self:scaletoclipped(290,220);
					 
					 	--self:zoom(0.98);
					 	self:zoomto(1, 1);
					 	--self:scaletoclipped(320,40);

					end;
				};

				LoadFont("_XoloPlayer")..{
						Name="previewTitleFont";
						OnCommand=function(self)
							self:y(128);
							self:x(0);
							self:maxwidth(500);
							self:zoom(0.65);
						self:shadowlength(3);
						self:shadowcolor(color("#191919"));
						end;
				};
				--

				-- DECORATIONS
						Def.Quad{
							OnCommand=function(self)
								self:SetSize(330,25);
								self:blend("BlendMode_Add");
								self:diffusealpha(0.2);
								self:fadeleft(0.4);
								self:y(1);
								self:faderight(0.4);
								self:diffuse(color("#004773"));
							end;
						};

						LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/ws_arrow_to_left.png") )..{
							Name="arrLeftTitles";
							OnCommand=function(self)
								self:zoom(0.3);
								self:y(1);
								self:x(arrLX-15);
							end;
						};	
						LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/ws_arrow_to_left.png") )..{
							Name="arrRightTitles";
							OnCommand=function(self)
								self:rotationy(180);
								self:zoom(0.3);
								self:y(1);
								self:x(arrRX+15);
							end;
						};	

				--

				LoadFont("_TitleXolonium")..{
						Name="u2TitleOption";
						Text="UP OPTION 2 UP OPTION 2";
						OnCommand=function(self)
							self:y(-80);
							self:x(-30);
							self:maxwidth(500);
							self:zoom(0.5);
						self:shadowlength(3);
						self:shadowcolor(color("#191919"));
						end;
				};

				LoadFont("_TitleXolonium")..{
						Name="u1TitleOption";
						Text="UP OPTION 1 UP OPTION 1";
						OnCommand=function(self)
							self:y(-40);
							self:x(-15);
							self:maxwidth(500);
							self:zoom(0.5);
						self:shadowlength(3);
						self:shadowcolor(color("#191919"));
						end;
				};

				LoadFont("_TitleXolonium")..{
						Name="centerTitleOption";
						Text="CENTER OPTION CENTER OPTION";
						OnCommand=function(self)
							self:y(0);
							self:maxwidth(550);
							self:zoom(0.5);
						self:shadowlength(2);
						self:shadowcolor(color("#191919"));
						end;
				};

				LoadFont("_TitleXolonium")..{
						Name="d1TitleOption";
						Text="DOWN OPTION 1 DOWN OPTION 1";
						OnCommand=function(self)
							self:y(40);
							self:x(15);
							self:maxwidth(500);
							self:zoom(0.5);
						self:shadowlength(3);
						self:shadowcolor(color("#191919"));
						end;
				};

				LoadFont("_TitleXolonium")..{
						Name="d2TitleOption";
						Text="DOWN OPTION 1 DOWN OPTION 1";
						OnCommand=function(self)
							self:y(80);
							self:x(30);
							self:maxwidth(500);
							self:zoom(0.5);
						self:shadowlength(3);
						self:shadowcolor(color("#191919"));
						end;
				};

				--LOCKS
				LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/lockItem") )..{
					Name="lockItemU2";			
					OnCommand=function(self)
							self:y(-80);
							self:x(-30);
						self:zoom(0.5);
						self:visible(false);
					end;
				};
				LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/lockItem") )..{
					Name="lockItemU1";			
					OnCommand=function(self)
						self:y(-40);
						self:x(-15);
						self:zoom(0.5);
						self:visible(false);
					end;
				};
				LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/lockItem") )..{
					Name="lockItemCenter";			
					OnCommand=function(self)
						self:y(0);
						self:x(0);
						self:zoom(0.5);
						self:visible(false);
					end;
				};
				LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/lockItem") )..{
					Name="lockItemD1";			
					OnCommand=function(self)
						self:y(40);
						self:x(15);
						self:zoom(0.5);
						self:visible(false);
					end;
				};
				LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/lockItem") )..{
					Name="lockItemD2";			
					OnCommand=function(self)
							self:y(80);
							self:x(30);
						self:zoom(0.5);
						self:visible(false);
					end;
				};
				--

				LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/selectedTitle") )..{
					Name="selectedTitle";			
					OnCommand=function(self)
						self:y(1);
						self:x(0);
						self:visible(false);
					end;
				};


				LoadFont("normalxolonium 15x15")..{
						Name="msgTitle";
						OnCommand=function(self)
							self:y(160);
							self:maxwidth(715);
							self:wrapwidthpixels(715);
							self:zoom(0.5);

							local text = "Get at least 995.000 on 50 differ";
							if #text > 120 then
								text = text:sub(1, 120) .. "...";
							end;
							self:settext(text);
						end;
				};

				LoadActor(THEME:GetPathG( "","ScreenPlayerProfileCustom/CURCW"))..{
					InitCommand=cmd(y,-0;diffusealpha,1;animate,false;setstate,0);
					OnCommand=function(self)
						self:queuecommand("Effect");
					end;
					EffectCommand=cmd(diffuseshift;effectcolor1,color("1,1,1,1");effectcolor2,color("1,1,1,0.5");effectperiod,1;queuecommand,"Zoom");
					ZoomCommand=cmd(finishtweening;zoom,1;linear,0.4;zoom,0.9;linear,0.6;zoom,1;queuecommand,"Zoom");
					OffCommand=function(self)
						self:stoptweening();
						self:linear(0.15);
						self:diffusealpha(0);
					end;
				};


			};



			--opt

			Def.Sprite{
				Name="previewThemeOption";
				OnCommand=function(self)				 	
				 	self:y(-110);
				 	--self:scaletoclipped(290,220);
				 	self:zoomto(290,200);
				 	self:zoom(0.6);
				end;
			};

			--


			LoadFont("_TitleXolonium") .. {
				Name="totalFrameCounterProfileHolder";
				OnCommand=function(self)
					self:zoom(0.45);
					self:y(-105);
					self:x(0);
			        self:shadowlength(1);
			        self:shadowcolor(0,0,0,1);
				end;
				OffCommand=cmd(finishtweening;visible,false);
			};

		};


		Def.ActorFrame {

			Name="selectedArrowsActor";
			OnCommand=function(self)
				self:visible(false);
			end;
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/selectedArrow") )..{
				Name="selectedArrowLeft";
				OnCommand=function(self)	
					self:zoom(0.5);
					self:y(-150);
					self:x(-130);
					self:visible(false);
				end;
			};

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/selectedArrow") )..{
				Name="selectedArrowRight";
				OnCommand=function(self)	
					self:zoom(0.5);
					self:y(-150);
					self:x(130);
					self:visible(false);
				end;
			};			
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/selectedArrow") )..{
				Name="selectedArrowCenter";
				OnCommand=function(self)	
					self:zoom(0.5);
					self:y(-146);
					self:x(0);
					self:visible(false);
				end;
			};
		};

		Def.ActorFrame {
			Name="modInfoDataActor";
			OnCommand=function(self)
				self:visible(false);
				self:y(240)
				self:zoom(0.61);
			end;

			hideModInfoCommand=function(self)
				self:visible(false);
			end;

			showModInfoCommand=function(self)
				self:visible(true);
			end;

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/en_info_mod.png") )..{
				Name="baseModData";
				OnCommand=function(self)
				end;
			};

			LoadFont("Common Normal")..{
					Text="NAME: ";
					OnCommand=function(self)
						self:y(-11);
						self:x(-320);
						self:zoom(0.7);
						 self:maxwidth(750) -- ancho máximo en pixels
						self:horizalign(left);
					end;
			};

			LoadFont("Common Normal")..{
					Name="nameModData";
					Text="-";
					OnCommand=function(self)
						self:y(-11);
						self:x(-260);
						self:zoom(0.7);
						self:horizalign(left);
						self:maxwidth(345) -- ancho máximo en pixels
					end;
			};



			LoadFont("Common Normal")..{
					Text="AUTHOR: ";
					OnCommand=function(self)
						self:y(-11);
						self:x(-10);
						self:zoom(0.7);
						 self:maxwidth(750) -- ancho máximo en pixels
						self:horizalign(left);
					end;
			};

			LoadFont("Common Normal")..{
					Name="authorModData";
					Text="-";
					OnCommand=function(self)
						self:y(-11);
						self:x(70);
						self:zoom(0.7);
						self:horizalign(left);
						self:maxwidth(190) -- ancho máximo en pixels
					end;
			};



			LoadFont("Common Normal")..{
					Text="VERSION: ";
					OnCommand=function(self)
						self:y(-11);
						self:x(200);
						self:zoom(0.7);
						 self:maxwidth(750) -- ancho máximo en pixels
						self:horizalign(left);
					end;
			};

			LoadFont("Common Normal")..{
					Name="versionModData";
					Text="-";
					OnCommand=function(self)
						self:y(-10);
						self:x(280);
						self:zoom(0.65);
						self:horizalign(left);
						self:maxwidth(60) -- ancho máximo en pixels
					end;
			};


			LoadFont("Common Normal")..{
					Text="DESCRIPTION: ";
					OnCommand=function(self)
						self:y(15);
						self:x(-320);
						self:zoom(0.7);
						 self:maxwidth(750) -- ancho máximo en pixels
						self:horizalign(left);
					end;
			};

			LoadFont("Common Normal")..{
					Name="descModData";
					Text="-";
					OnCommand=function(self)
						self:y(16);
						self:x(-200);
						self:zoom(0.65);
						 self:maxwidth(750) -- ancho máximo en pixels
						self:horizalign(left);
					end;
			};
		};


		--action arrows (corners)
		Def.ActorFrame {
			Name="actionSpritesFrame";
			OnCommand=function(self)
				self:visible(true);
				self:zoom(0.65);
			end;

			LoadActor(THEME:GetPathG("","ScreenPlayerProfileCustom/actions"))..{
				Name="uplAction";
				OnCommand=function(self)	
					self:animate(false);
					self:setstate(0);
					self:x(-270);
					self:y(-270);
					self:diffusealpha(0);
				end;
			};	

			LoadActor(THEME:GetPathG("","ScreenPlayerProfileCustom/actions"))..{
				Name="uprAction";
				OnCommand=function(self)	
					self:animate(false);
					self:setstate(1);
					self:x(270);
					self:y(-270);
					self:diffusealpha(0);
				end;
			};	

			LoadActor(THEME:GetPathG("","ScreenPlayerProfileCustom/actions"))..{
				Name="dlAction";
				OnCommand=function(self)	
					self:animate(false);
					self:setstate(2);
					self:x(-270);
					self:y(270);
				end;
			};

			LoadActor(THEME:GetPathG("","ScreenPlayerProfileCustom/actions"))..{
				Name="drAction";
				OnCommand=function(self)	
					self:animate(false);
					self:setstate(3);
					self:x(270);
					self:y(270);
				end;
			};

			Def.Sound {
			    Name = "setSound";
			    File = THEME:GetPathS("", "sfx/set");
			    OnCommand=function(self)

			    end;
			};

			Def.Sound {
			    Name = "moveSound";
			    File = THEME:GetPathS("", "sfx/move");
			    OnCommand=function(self)
			    end;
			};

			Def.Sound {
			    Name = "changeSound";
			    File = THEME:GetPathS("", "sfx/change");
			    OnCommand=function(self)
			    end;
			};

			Def.Sound {
			    Name = "outSound";
			    File = THEME:GetPathS("", "sfx/inout");
			    OnCommand=function(self)
			    end;
			};

			LoadActor(THEME:GetPathG("","ScreenPlayerProfileCustom/screenjoin_text"))..{
				OnCommand=cmd(xy,0,295;);
				FinalizedMessageCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
				OffCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);			
			};	

			LoadActor(THEME:GetPathG("","ScreenPlayerProfileCustom/screenjoin_center"))..{
				OnCommand=cmd(xy,0,275;zoom,1;queuecommand,"Animate");
				AnimateCommand=function(self)
					self:linear(0.5);
					self:y(275);
					self:linear(0.5);
					self:y(276);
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

		};


		CodeMessageCommand=function(self, params)

			local this = self:GetChildren();
			if params.PlayerNumber == player and params.Name == "Center" then

				if optEntered[optIndexPlayer] then								
					this.actionSpritesFrame:GetChild("setSound"):stoptweening():stop():play();
					--inside options
					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "banner" then
						--we select this option.
						avatarPlayerSelectedIndex[optIndexPlayer] = tempAvatarPlayerSelectedIndex[optIndexPlayer];
						--this.AvatarActor:GetChild("selectedBannerImage"):stoptweening():linear(0.05):diffusealpha(1);
						this.AvatarActor:GetChild("selectedBannerImage"):stoptweening():setstate(1);
						self:queuecommand("reloadAvatar");
					end;

					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "background" then
						--we select this option.
						backgroundPlayerSelectedIndex[optIndexPlayer] = tempBackgroundPlayerSelectedIndex[optIndexPlayer];
						this.BackgroundActor:GetChild("selectedBackgroundOption"):stoptweening():setstate(1);

						--reload other backgrounds
						local prevBgOptup1= tempBackgroundPlayerSelectedIndex[optIndexPlayer]-1;
						local prevBgOptup2= tempBackgroundPlayerSelectedIndex[optIndexPlayer]-2;
						local prevBgOptdown1= tempBackgroundPlayerSelectedIndex[optIndexPlayer]+1;
						local prevBgOptdown2= tempBackgroundPlayerSelectedIndex[optIndexPlayer]+2;

						if #background_list == 1 then
							prevBgOptup1=1;
							prevBgOptup2=1;
							prevBgOptdown1=1;
							prevBgOptdown2=1;
						else
							if prevBgOptup1 < 1 then 
								prevBgOptup1 = #background_list;
							end;
							if prevBgOptup2 < 1 then 
								prevBgOptup2 = #background_list-1;
							end;

							if prevBgOptdown1 > #background_list then
								prevBgOptdown1 = 1;
							end;
							if prevBgOptdown2 > #background_list then
								prevBgOptdown2 = 2;
							end;
						end;

						if prevBgOptup1 == backgroundPlayerSelectedIndex[optIndexPlayer] then							
							this.BackgroundActor:GetChild("backgroundOptionUp1_base"):stoptweening():setstate(1);
						else
							this.BackgroundActor:GetChild("backgroundOptionUp1_base"):stoptweening():setstate(0);
						end;
						if prevBgOptup2 == backgroundPlayerSelectedIndex[optIndexPlayer] then							
							this.BackgroundActor:GetChild("backgroundOptionUp2_base"):stoptweening():setstate(1);
						else
							this.BackgroundActor:GetChild("backgroundOptionUp2_base"):stoptweening():setstate(0);
						end;
						if prevBgOptdown1 == backgroundPlayerSelectedIndex[optIndexPlayer] then							
							this.BackgroundActor:GetChild("backgroundOptionDown1_base"):stoptweening():setstate(1);
						else
							this.BackgroundActor:GetChild("backgroundOptionDown1_base"):stoptweening():setstate(0);
						end;
						if prevBgOptdown2 == backgroundPlayerSelectedIndex[optIndexPlayer] then							
							this.BackgroundActor:GetChild("backgroundOptionDown2_base"):stoptweening():setstate(1);
						else
							this.BackgroundActor:GetChild("backgroundOptionDown2_base"):stoptweening():setstate(0);
						end;

						self:queuecommand("reloadBackground");
					end;

					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "difficulty" then
						 difficultyListSelectedIndex[optIndexPlayer] = tempDifficultyListSelectedIndex[optIndexPlayer];
						 this.difficultyListActor:GetChild("selectedDiffPlugin"):setstate(1);

						--left and right names
						local difListActualTemp = tempDifficultyListSelectedIndex[optIndexPlayer];
						local leftDiffListIndex=1;
						local rightDiffListIndex=1;

						if #arrDifficultyListPlugins == 1 then
								leftDiffListIndex = 1;
								rightDiffListIndex = 1;
						else
							if difListActualTemp == 1 then
								leftDiffListIndex = #arrDifficultyListPlugins;
								rightDiffListIndex = 2;
							elseif difListActualTemp == #arrDifficultyListPlugins then
								leftDiffListIndex = #arrDifficultyListPlugins-1;
								rightDiffListIndex = 1;
							else
								leftDiffListIndex = difListActualTemp-1;
								rightDiffListIndex = difListActualTemp+1;
							end;	
						end;

						if leftDiffListIndex == difficultyListSelectedIndex[optIndexPlayer] then
							this.difficultyListActor:GetChild("nomDiffPluginLeftBack"):setstate(1);
						else
							this.difficultyListActor:GetChild("nomDiffPluginLeftBack"):setstate(0);
						end;

						if rightDiffListIndex == difficultyListSelectedIndex[optIndexPlayer] then
							this.difficultyListActor:GetChild("nomDiffPluginRightBack"):setstate(1);
						else
							this.difficultyListActor:GetChild("nomDiffPluginRightBack"):setstate(0);
						end;

						this.difficultyListActor:GetChild("totalDiffListCounter"):settext(tempDifficultyListSelectedIndex[optIndexPlayer].." / "..#arrDifficultyListPlugins);

						this.selectedArrowsActor:GetChild("selectedArrowRight"):visible(false);
						this.selectedArrowsActor:GetChild("selectedArrowLeft"):visible(false);
						this.selectedArrowsActor:GetChild("selectedArrowCenter"):visible(true);

					end;

					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "evaluation" then
						 evaluationSkinModSelectedIndex[optIndexPlayer] = tempEvaluationSkinModSelectedIndex[optIndexPlayer];
						 this.evaluationSkinListActor:GetChild("selectedEvaluationSkin"):setstate(1);
						 this.evaluationSkinListActor:GetChild("selectedEvaluationSkinImage"):diffusealpha(1);


						local evaluationSkinListActualTemp = tempEvaluationSkinModSelectedIndex[optIndexPlayer];
						local leftEvalListIndex=1;
						local rightEvalListIndex=1;

						if #arrEvaluationSkinMods == 1 then
								leftEvalListIndex = 1;
								rightEvalListIndex = 1;
						else
							if evaluationSkinListActualTemp == 1 then--
								leftEvalListIndex = #arrEvaluationSkinMods;
								rightEvalListIndex = 2;
							elseif evaluationSkinListActualTemp == #arrEvaluationSkinMods then
								leftEvalListIndex = #arrEvaluationSkinMods-1;
								rightEvalListIndex = 1;
							else
								leftEvalListIndex = evaluationSkinListActualTemp-1;
								rightEvalListIndex = evaluationSkinListActualTemp+1;
							end;	
						end;

						if leftEvalListIndex == evaluationSkinModSelectedIndex[optIndexPlayer] then
							this.evaluationSkinListActor:GetChild("selectedEvaluationSkinLeft"):setstate(1);
						else
							this.evaluationSkinListActor:GetChild("selectedEvaluationSkinLeft"):setstate(0);
						end;

						if rightEvalListIndex == evaluationSkinModSelectedIndex[optIndexPlayer] then
							this.evaluationSkinListActor:GetChild("selectedEvaluationSkinRight"):setstate(1);
						else
							this.evaluationSkinListActor:GetChild("selectedEvaluationSkinRight"):setstate(0);
						end;

						this.selectedArrowsActor:GetChild("selectedArrowRight"):visible(false);
						this.selectedArrowsActor:GetChild("selectedArrowLeft"):visible(false);
						this.selectedArrowsActor:GetChild("selectedArrowCenter"):visible(true);

					end;

					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "frame" then
						frameSkinModSelectedIndex[optIndexPlayer] = tempSkinModSelectionIndex[optIndexPlayer];
						this.frameSkinListActor:GetChild("selectedFrameSkin"):setstate(1);
						this.frameSkinListActor:GetChild("selectedFrameSkinImage"):diffusealpha(1);

						local farmeSkinListActualTemp = tempSkinModSelectionIndex[optIndexPlayer];
						local leftFrameListIndex=1;
						local rightFrameListIndex=1;

						if #arrFrameSkinMods == 1 then
								leftFrameListIndex = 1;
								rightFrameListIndex = 1;
						else
							if farmeSkinListActualTemp == 1 then--
								leftFrameListIndex = #arrFrameSkinMods;
								rightFrameListIndex = 2;
							elseif farmeSkinListActualTemp == #arrFrameSkinMods then
								leftFrameListIndex = #arrFrameSkinMods-1;
								rightFrameListIndex = 1;
							else
								leftFrameListIndex = farmeSkinListActualTemp-1;
								rightFrameListIndex = farmeSkinListActualTemp+1;
							end;	
						end;

						if leftFrameListIndex == frameSkinModSelectedIndex[optIndexPlayer] then
							this.frameSkinListActor:GetChild("selectedFrameSkinLeft"):setstate(1);
						else
							this.frameSkinListActor:GetChild("selectedFrameSkinLeft"):setstate(0);
						end;

						if rightFrameListIndex == frameSkinModSelectedIndex[optIndexPlayer] then							
							this.frameSkinListActor:GetChild("selectedFrameSkinRight"):setstate(1);
						else
							this.frameSkinListActor:GetChild("selectedFrameSkinRight"):setstate(0);
						end;

						this.selectedArrowsActor:GetChild("selectedArrowRight"):visible(false);
						this.selectedArrowsActor:GetChild("selectedArrowLeft"):visible(false);
						this.selectedArrowsActor:GetChild("selectedArrowCenter"):visible(true);

					end;

					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "cw" then
						--SELECTED ACTION
						CwModSelectedIndex[optIndexPlayer] = tempCwModSelectionIndex[optIndexPlayer];
						this.CommandWindowListActor:GetChild("selectedCwSkin"):setstate(1);
						this.CommandWindowListActor:GetChild("selectedCwImage"):diffusealpha(1);

						local actualSelectedCwMod = tempCwModSelectionIndex[optIndexPlayer];
						local leftCwMod = 1;
						local rightCwMod = 1;

						if #arrCwMods == 1 then
							leftCwMod = 1;
							rightCwMod = 1;
						else
							if actualSelectedCwMod == 1 then
								leftCwMod = #arrCwMods;
								rightCwMod = 2;
							elseif actualSelectedCwMod == #arrCwMods then
								leftCwMod = #arrCwMods - 1;
								rightCwMod = 1;
							else
								leftCwMod = actualSelectedCwMod - 1;
								rightCwMod = actualSelectedCwMod + 1;
							end;
						end;

						this.CommandWindowListActor:GetChild("nomCwLeft"):settext(arrCwMods[leftCwMod]);			
						this.CommandWindowListActor:GetChild("nomCwRight"):settext(arrCwMods[rightCwMod]);

						if CwModSelectedIndex[optIndexPlayer] == leftCwMod then
							this.CommandWindowListActor:GetChild("selectedCwLeft"):setstate(1):diffusealpha(0.3);
						else
							this.CommandWindowListActor:GetChild("selectedCwLeft"):setstate(0):diffusealpha(0.3);
						end;

						if CwModSelectedIndex[optIndexPlayer] == rightCwMod then
							this.CommandWindowListActor:GetChild("selectedCwRight"):setstate(1):diffusealpha(0.3);
						else
							this.CommandWindowListActor:GetChild("selectedCwRight"):setstate(0):diffusealpha(0.3);
						end;

						this.selectedArrowsActor:GetChild("selectedArrowRight"):visible(false);
						this.selectedArrowsActor:GetChild("selectedArrowLeft"):visible(false);
						this.selectedArrowsActor:GetChild("selectedArrowCenter"):visible(true);

					end;

					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "infoscheme" then

						infoSchemeSelectedIndex[optIndexPlayer] = tempinfoSchemeSelectionIndex[optIndexPlayer];
						this.InfoSchemeListActor:GetChild("selectedISchemeSkin"):setstate(1);
						this.InfoSchemeListActor:GetChild("selectedISchemeImage"):diffusealpha(1);

						local actualSelectedScehemeSkinMod = tempinfoSchemeSelectionIndex[optIndexPlayer];
						local leftSchemeMod = 1;
						local rightSchemeMod = 1;

						if #arrInfoSchemes == 1 then
							leftSchemeMod=1;
							rightSchemeMod=1;
						else
							if actualSelectedScehemeSkinMod == 1 then
								leftSchemeMod=#arrInfoSchemes;
								rightSchemeMod=2;
							elseif actualSelectedScehemeSkinMod == #arrInfoSchemes then
								leftSchemeMod=#arrInfoSchemes - 1;
								rightSchemeMod= 1;
							else
								leftSchemeMod=actualSelectedScehemeSkinMod - 1;
								rightSchemeMod=actualSelectedScehemeSkinMod + 1;
							end;
						end;

						this.InfoSchemeListActor:GetChild("nomISchemeLeft"):settext(arrInfoSchemes[leftSchemeMod]);			
						this.InfoSchemeListActor:GetChild("nomISchemeRight"):settext(arrInfoSchemes[rightSchemeMod]);

						if infoSchemeSelectedIndex[optIndexPlayer] == leftSchemeMod then							
							this.InfoSchemeListActor:GetChild("selectedISchemeLeft"):setstate(1):diffusealpha(0.3);
						else
							this.InfoSchemeListActor:GetChild("selectedISchemeLeft"):setstate(0):diffusealpha(0.3);
						end;

						if infoSchemeSelectedIndex[optIndexPlayer] == rightSchemeMod then
							this.InfoSchemeListActor:GetChild("selectedISchemeRight"):setstate(1):diffusealpha(0.3);
						else
							this.InfoSchemeListActor:GetChild("selectedISchemeRight"):setstate(0):diffusealpha(0.3);
						end;

						this.selectedArrowsActor:GetChild("selectedArrowRight"):visible(false);
						this.selectedArrowsActor:GetChild("selectedArrowLeft"):visible(false);
						this.selectedArrowsActor:GetChild("selectedArrowCenter"):visible(true);

					end;

					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "profileskin" then
						profileHolderSkinSelectedIndex[optIndexPlayer] = tempProfileHolderSkinSelectedIndex[optIndexPlayer];
						this.profileHolderSkinActor:GetChild("selectedProfileHolderSkin"):setstate(1);
						this.profileHolderSkinActor:GetChild("selectedProfileHolderImage"):diffusealpha(1);

						local actualSelectedProfileSkin = tempProfileHolderSkinSelectedIndex[optIndexPlayer];
						local leftProfileSkin = 1;
						local rightProfileSkin = 1;

						if #arrProfileHolderSkins == 1 then
							leftProfileSkin = 1;
							rightProfileSkin = 1;
						else
							if actualSelectedProfileSkin == 1 then
								leftProfileSkin = #arrProfileHolderSkins;
								rightProfileSkin = 2;	
							elseif actualSelectedProfileSkin == #arrProfileHolderSkins then
								leftProfileSkin = #arrProfileHolderSkins-1;
								rightProfileSkin = 1;	
							else
								leftProfileSkin = actualSelectedProfileSkin + 1;
								rightProfileSkin = actualSelectedProfileSkin - 1;
							end;
						end;

						if profileHolderSkinSelectedIndex[optIndexPlayer] == leftProfileSkin then

							this.profileHolderSkinActor:GetChild("selectedProfileHolderLeft"):setstate(1):diffusealpha(0.3);
						else
							this.profileHolderSkinActor:GetChild("selectedProfileHolderLeft"):setstate(0):diffusealpha(0.3);
						end;

						if profileHolderSkinSelectedIndex[optIndexPlayer] == rightProfileSkin then
							this.profileHolderSkinActor:GetChild("selectedProfileHolderRight"):setstate(1):diffusealpha(0.3);
						else
							this.profileHolderSkinActor:GetChild("selectedProfileHolderRight"):setstate(0):diffusealpha(0.3);
						end;

						this.selectedArrowsActor:GetChild("selectedArrowRight"):visible(false);
						this.selectedArrowsActor:GetChild("selectedArrowLeft"):visible(false);
						this.selectedArrowsActor:GetChild("selectedArrowCenter"):visible(true);

					end;

					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "ThemeOptions" then
						local optionData =themeOptionsRegistered[tempthemeOptionSelectedIndex[optIndexPlayer]];
						local resultAction = optionData["actionFunction"](player);
						self:queuecommand("reloadThemeOptions");
					end;

					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "wallpapers" then
						wallpaperSelectedIndex[optIndexPlayer] = tempWallpaperSelectedIndex[optIndexPlayer];
						self:queuecommand("reloadWallpapers");
					end;

					-- Custom submenu Profile Titles
					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "profileTitle" then
						if isInInnerProfileTitleOption[optIndexPlayer] then
							local origPlayerOptionList = getCustomOptionValuePlayer(player,"profileTitleMod");
							local origPlayerOptionListId = getCustomOptionValuePlayer(player,"profileTitleModId");

							--we need to check if the title is locked.
							local playerList = {};
							if player == PLAYER_1 then
								playerList = titlesPlayer1Mods;
							else
								playerList = titlesPlayer2Mods;
							end;

							local itemSelected = playerList[tempProfileTitleIndex[optIndexPlayer]]["data"][tempProfileTitleInnerIndex[optIndexPlayer]];
							if itemSelected["usable"] == false then
								return;
							end;

							if origPlayerOptionList ~= "none" and origPlayerOptionListId > 0 then
								--we check if he is selecting another, not the same
								local listSelected = titlesModsInstalled[tempProfileTitleIndex[optIndexPlayer]];
								if listSelected == origPlayerOptionList and origPlayerOptionListId == tempProfileTitleInnerIndex[optIndexPlayer] then									
									--same, we remove
									setCustomOptionValuePlayer(player,"profileTitleMod","none");
									setCustomOptionValuePlayer(player,"profileTitleModId","0");

									profileTitleSelectedIndex[optIndexPlayer] = 1;
									profileTitleInnerSelectedIndex[optIndexPlayer] = 0;	
									tempProfileTitleInnerIndex[optIndexPlayer] = tempProfileTitleInnerIndex[optIndexPlayer];
								else
									--selected another option
									profileTitleInnerSelectedIndex[optIndexPlayer] = tempProfileTitleInnerIndex[optIndexPlayer];
									profileTitleSelectedIndex[optIndexPlayer] = tempProfileTitleIndex[optIndexPlayer];

									setCustomOptionValuePlayer(player,"profileTitleMod",listSelected);
									setCustomOptionValuePlayer(player,"profileTitleModId",profileTitleInnerSelectedIndex[optIndexPlayer]);
								end;
								
							else
								--here we save our option and whatever, the player is in the inner menu.
								profileTitleInnerSelectedIndex[optIndexPlayer] = tempProfileTitleInnerIndex[optIndexPlayer];
								profileTitleSelectedIndex[optIndexPlayer] = tempProfileTitleIndex[optIndexPlayer];
								--we save here the new directly to the options and reload.
								local listSelected = titlesModsInstalled[profileTitleSelectedIndex[optIndexPlayer]];
								setCustomOptionValuePlayer(player,"profileTitleMod",listSelected);
								setCustomOptionValuePlayer(player,"profileTitleModId",profileTitleInnerSelectedIndex[optIndexPlayer]);
							end;

							self:queuecommand("reloadSelectedPreviewProfileTitle");
							self:queuecommand("reloadProfileListTitles");	

						else
							--First we need to enter this submenu.
							isInInnerProfileTitleOption[optIndexPlayer] = true;

							--Profile Titles
							local playerList = {};
							if player == PLAYER_1 then
								playerList = titlesPlayer1Mods;
							else
								playerList = titlesPlayer2Mods;
							end;

							if #playerList > 0 then
								--outside option
								local playerProfileTitleListSelected = getCustomOptionValuePlayer(player,"profileTitleMod");

								local idSelectedTitleList = 0;
								if playerProfileTitleListSelected~= nil and #playerProfileTitleListSelected > 0 then
									--search for the id.					
									for i=1,#playerList do
										if playerList[i]["mod"]:lower() == playerProfileTitleListSelected:lower() then
											idSelectedTitleList = i;
											break;
										end;
									end;
								end;
								
								--inside a option
								local profileTitleIdSelectedPlayer = getCustomOptionValuePlayer(player,"profileTitleModId");
								if profileTitleIdSelectedPlayer == 0 then 
									--profileTitleInnerSelectedIndex[optIndexPlayer] = 0;
									tempProfileTitleInnerIndex[optIndexPlayer] = 1;
									hasTitleSelected = false;
								else
									hasTitleSelected = true;

									if idSelectedTitleList > 0 and tempProfileTitleIndex[optIndexPlayer] == idSelectedTitleList then
										--profileTitleInnerSelectedIndex[optIndexPlayer] = profileTitleIdSelectedPlayer;	
										tempProfileTitleInnerIndex[optIndexPlayer] = profileTitleIdSelectedPlayer;
									else
										tempProfileTitleInnerIndex[optIndexPlayer] = 1;
									end;
								end;
							else

							end;


							this.ProfileTitlesActor:GetChild("nomModActorFrame"):visible(false);
							this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):visible(true);

							self:queuecommand("reloadSelectedPreviewProfileTitle");
							self:queuecommand("reloadProfileListTitles");	
						end;


					end;


				else
					--exit
					if dataOptions[optPlayerActive[optIndexPlayer]]["exit"] then

						optExitReady[optIndexPlayer] = true;
						this.readyPlayer:visible(true);


						--we check if both players are ready to exit, if there is one player, we just exit lol
						if GAMESTATE:IsSideJoined(PLAYER_1) and GAMESTATE:IsSideJoined(PLAYER_2)  then

							if optExitReady[1] and optExitReady[2] then
								--save and everything
								self:stoptweening();

								--save and exit
								local profilePlayerP1 = PROFILEMAN:GetProfile(PLAYER_1);

								local fileAvatarP1 = avatar_list[avatarPlayerSelectedIndex[1]]["file"];
								local fileBackgroundP1 = background_list[backgroundPlayerSelectedIndex[1]]["file"];
								profilePlayerP1:SetAvatarFile(fileAvatarP1);
								profilePlayerP1:SetSkinUsbFile(fileBackgroundP1);
								PROFILEMAN:SaveProfile(PLAYER_1);

								local profilePlayerP2 = PROFILEMAN:GetProfile(PLAYER_2);
								local fileAvatarP2 = avatar_list[avatarPlayerSelectedIndex[2]]["file"];
								local fileBackgroundP2 = background_list[backgroundPlayerSelectedIndex[2]]["file"];
								profilePlayerP2:SetAvatarFile(fileAvatarP2);
								profilePlayerP2:SetSkinUsbFile(fileBackgroundP2);
								PROFILEMAN:SaveProfile(PLAYER_2);

								local diffListTypeP1 = arrDifficultyListPlugins[difficultyListSelectedIndex[1]];
								setCustomOptionValuePlayer(PLAYER_1,"difficultyListMode",diffListTypeP1);

								local diffListTypeP2 = arrDifficultyListPlugins[difficultyListSelectedIndex[2]];
								setCustomOptionValuePlayer(PLAYER_2,"difficultyListMode",diffListTypeP2);

								local frameSkinP1=arrFrameSkinMods[frameSkinModSelectedIndex[1]];
								setCustomOptionValuePlayer(PLAYER_1,"frameSkin",frameSkinP1);
								local frameSkinP2=arrFrameSkinMods[frameSkinModSelectedIndex[2]];
								setCustomOptionValuePlayer(PLAYER_2,"frameSkin",frameSkinP2);


								local cwModSelectedP1=arrCwMods[CwModSelectedIndex[1]];
								setCustomOptionValuePlayer(PLAYER_1,"commandWindowMod",cwModSelectedP1);

								local cwModSelectedP2=arrCwMods[CwModSelectedIndex[2]];
								setCustomOptionValuePlayer(PLAYER_2,"commandWindowMod",cwModSelectedP2);


								local schemeModSelectedP1=arrInfoSchemes[infoSchemeSelectedIndex[1]];
								setCustomOptionValuePlayer(PLAYER_1,"infoSchemeSkin",schemeModSelectedP1);

								local schemeModSelectedP2=arrInfoSchemes[infoSchemeSelectedIndex[2]];
								setCustomOptionValuePlayer(PLAYER_2,"infoSchemeSkin",schemeModSelectedP2);

								local profileSkinSelectedP1 = arrProfileHolderSkins[profileHolderSkinSelectedIndex[1]];
								setCustomOptionValuePlayer(PLAYER_1,"profileSkin",profileSkinSelectedP1);

								local profileSkinSelectedP2 = arrProfileHolderSkins[profileHolderSkinSelectedIndex[2]];
								setCustomOptionValuePlayer(PLAYER_2,"profileSkin",profileSkinSelectedP2);

								local wallpaperSelectedP1 = arrWallpaperMods[wallpaperSelectedIndex[1]];
								setCustomOptionValuePlayer(PLAYER_1,"wallpaper",wallpaperSelectedP1);
								local wallpaperSelectedP2 = arrWallpaperMods[wallpaperSelectedIndex[2]];
								setCustomOptionValuePlayer(PLAYER_2,"wallpaper",wallpaperSelectedP2);

								SOUND:PlayOnce(THEME:GetPathS("Common", "Start"));
								SCREENMAN:GetTopScreen():StartTransitioningScreen("SM_GoToNextScreen");
							end;
						else
							self:stoptweening();
							--save and exit

							local profilePlayer = PROFILEMAN:GetProfile(player);
							--obtenemos el skin y el background.
							local fileAvatar = avatar_list[avatarPlayerSelectedIndex[optIndexPlayer]]["file"];
							local fileBackground = background_list[backgroundPlayerSelectedIndex[optIndexPlayer]]["file"];
							profilePlayer:SetAvatarFile(fileAvatar);
							profilePlayer:SetSkinUsbFile(fileBackground);
							PROFILEMAN:SaveProfile(player);


							local diffListType = arrDifficultyListPlugins[difficultyListSelectedIndex[optIndexPlayer]];
							setCustomOptionValuePlayer(player,"difficultyListMode",diffListType);

							local evaluationSkin = arrEvaluationSkinMods[evaluationSkinModSelectedIndex[optIndexPlayer]];
							setCustomOptionValuePlayer(player,"evaluationSkin",evaluationSkin);

							local frameSkin=arrFrameSkinMods[frameSkinModSelectedIndex[optIndexPlayer]];
							setCustomOptionValuePlayer(player,"frameSkin",frameSkin);

							local cwModSelected=arrCwMods[CwModSelectedIndex[optIndexPlayer]];
							setCustomOptionValuePlayer(player,"commandWindowMod",cwModSelected);

							local schemeModSelected = arrInfoSchemes[infoSchemeSelectedIndex[optIndexPlayer]];
							setCustomOptionValuePlayer(player,"infoSchemeSkin",schemeModSelected);

							local profileSkinSelected = arrProfileHolderSkins[profileHolderSkinSelectedIndex[optIndexPlayer]]
							setCustomOptionValuePlayer(player,"profileSkin",profileSkinSelected);

							local wallpaperSelected = arrWallpaperMods[wallpaperSelectedIndex[optIndexPlayer]]
							setCustomOptionValuePlayer(player,"wallpaper",wallpaperSelected);

							SOUND:PlayOnce(THEME:GetPathS("Common", "Start"));
							SCREENMAN:GetTopScreen():StartTransitioningScreen("SM_GoToNextScreen");
						end;
					else
						--options.
						this.actionSpritesFrame:GetChild("uplAction"):stoptweening():linear(0.05):diffusealpha(1);
						this.actionSpritesFrame:GetChild("uprAction"):stoptweening():linear(0.05):diffusealpha(1);
						this.actionSpritesFrame:GetChild("changeSound"):stoptweening():stop():play();
						

						-- we move the title to the top when we enter a option.
						-- and we enter the the option.
						optEntered[optIndexPlayer] = true;
						this.optTextName:stoptweening();
						this.optTextName:linear(0.05):y(-175);
						this.optTextNameLeft:linear(0.05):diffusealpha(0);
						this.optTextNameRight:linear(0.05):diffusealpha(0);
						this.profileMenuTitle:linear(0.05):diffusealpha(0);

						if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "banner" then
							this.AvatarActor:visible(true);
						end;

						if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "background" then
							this.BackgroundActor:GetChild("totalBackgroundCounter"):stoptweening():settext(tempBackgroundPlayerSelectedIndex[optIndexPlayer].." / "..#background_list);
							this.BackgroundActor:visible(true);
						end;

						if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "difficulty" then
							this.selectedArrowsActor:visible(true);
							this.difficultyListActor:visible(true);
							self:queuecommand("reloadOptionDiffList");
						end;

						if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "evaluation" then
							this.evaluationSkinListActor:visible(true);
							this.selectedArrowsActor:visible(true);
							self:queuecommand("reloadEvaluationSkin");
						end;

						if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "frame" then
							this.frameSkinListActor:visible(true);
							this.selectedArrowsActor:visible(true);
							self:queuecommand("reloadFrameSkin");
						end;

						if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "cw" then
							this.CommandWindowListActor:visible(true);
							this.selectedArrowsActor:visible(true);
							self:queuecommand("reloadCwMod");
						end;

						if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "infoscheme" then
							this.InfoSchemeListActor:visible(true);
							this.selectedArrowsActor:visible(true);
							self:queuecommand("reloadSchemeMod");
						end;	

						if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "profileskin" then
							this.profileHolderSkinActor:visible(true);
							this.selectedArrowsActor:visible(true);
							self:queuecommand("reloadProfileHolderMod");
						end;
						

						if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "ThemeOptions" then
							this.themeOptionsActor:visible(true);
							this.selectedArrowsActor:visible(false);
							self:queuecommand("reloadThemeOptions");
						end;

						if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "profileTitle" then
							this.ProfileTitlesActor:visible(true);
							this.selectedArrowsActor:visible(false);
							self:queuecommand("reloadProfileTitles");
						end;

						if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "wallpapers" then
							this.wallpaperActor:visible(true);
							this.selectedArrowsActor:visible(false);
							self:queuecommand("reloadWallpapers");
						end;

					end;
				end;

			end;

			if params.PlayerNumber == player and params.Name == "UpRight" then
				this.actionSpritesFrame:GetChild("uprAction"):stoptweening():linear(0.05):zoom(1.1):linear(0.05):zoom(1);
				--we are in a option, we need to exit and move everything to their place.
				if optEntered[optIndexPlayer] then

					--add logic for option submenus here.
					if isInInnerProfileTitleOption[optIndexPlayer] then
						--here we hidde the submenu for the titles.
						this.ProfileTitlesActor:GetChild("nomModActorFrame"):visible(true);
						this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):visible(false);
						this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):playcommand("clearInner");
						tempProfileTitleInnerIndex[optIndexPlayer] = 1;

						isInInnerProfileTitleOption[optIndexPlayer] = false;
					else -- this is the first level of submenu.
						this.actionSpritesFrame:GetChild("outSound"):stoptweening():stop():play();
						optEntered[optIndexPlayer] = false;
						this.optTextName:stoptweening();
						this.optTextName:linear(0.05):y(0);
						this.optTextNameLeft:linear(0.05):diffusealpha(0.6);
						this.optTextNameRight:linear(0.05):diffusealpha(0.6);
						this.profileMenuTitle:linear(0.05):diffusealpha(1);
						this.selectedArrowsActor:visible(false);
						self:queuecommand("hideAllOption");

						this.actionSpritesFrame:GetChild("uplAction"):linear(0.05):diffusealpha(0);
						this.actionSpritesFrame:GetChild("uprAction"):linear(0.05):diffusealpha(0);
					end;

				end;
			end;

			if params.PlayerNumber == player and params.Name == "UpLeft" then
				this.actionSpritesFrame:GetChild("uplAction"):stoptweening():linear(0.05):zoom(1.1):linear(0.05):zoom(1);

				if optEntered[optIndexPlayer] then

					--add logic for option submenus here.
					if isInInnerProfileTitleOption[optIndexPlayer] then
						--here we hidde the submenu for the titles.
						this.ProfileTitlesActor:GetChild("nomModActorFrame"):visible(true);
						this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):visible(false);
						this.ProfileTitlesActor:GetChild("listTitlesActorFrame"):playcommand("clearInner");
						isInInnerProfileTitleOption[optIndexPlayer] = false;
						tempProfileTitleInnerIndex[optIndexPlayer] = 1;
					else -- this is the first level of submenu.
						this.actionSpritesFrame:GetChild("outSound"):stoptweening():stop():play();
						optEntered[optIndexPlayer] = false;
						this.optTextName:stoptweening();
						this.optTextName:linear(0.05):y(0);
						this.optTextNameLeft:linear(0.05):diffusealpha(0.6);
						this.optTextNameRight:linear(0.05):diffusealpha(0.6);
						this.profileMenuTitle:linear(0.05):diffusealpha(1);
						this.selectedArrowsActor:visible(false);
						self:queuecommand("hideAllOption");

						this.actionSpritesFrame:GetChild("uplAction"):linear(0.05):diffusealpha(0);
						this.actionSpritesFrame:GetChild("uprAction"):linear(0.05):diffusealpha(0);
					end;


				end;
			end;

			-- left
			if params.PlayerNumber == player and params.Name == "DownLeft" then
				this.actionSpritesFrame:GetChild("moveSound"):stoptweening():stop():play();
				this.actionSpritesFrame:GetChild("dlAction"):stoptweening():linear(0.05):zoom(1.1):linear(0.05):zoom(1);

				optExitReady[optIndexPlayer] = false;
				this.readyPlayer:visible(false);

				--a little movement for the arrows.
				this.arrLeft:stoptweening():x(arrLX);
				this.arrLeft:linear(0.05):addx(-5):linear(0.05):x(arrLX);

				--we check, if we are inside a option or in the main menu.
				if optEntered[optIndexPlayer] then

					--INSIDE

					--** BANNER LOGIC					
					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "banner" then
						--this is the selected thing, we need to remark that.
						if (tempAvatarPlayerSelectedIndex[optIndexPlayer] - 1) < 1 then
							tempAvatarPlayerSelectedIndex[optIndexPlayer] = #avatar_list;
						else
							tempAvatarPlayerSelectedIndex[optIndexPlayer]  = tempAvatarPlayerSelectedIndex[optIndexPlayer] - 1;
						end;

						--it's our avatar?

						if tempAvatarPlayerSelectedIndex[optIndexPlayer] == avatarPlayerSelectedIndex[optIndexPlayer] then
							--this.AvatarActor:GetChild("selectedBannerImage"):stoptweening():linear(0.05):diffusealpha(1);
							this.AvatarActor:GetChild("selectedBannerImage"):stoptweening():setstate(1);
						else
							--this.AvatarActor:GetChild("selectedBannerImage"):stoptweening():linear(0.05):diffusealpha(0);
							this.AvatarActor:GetChild("selectedBannerImage"):stoptweening():setstate(0);
						end;

						local fileAvatar = avatar_list[tempAvatarPlayerSelectedIndex[optIndexPlayer]]["file"];
						local existFileAvatar = FILEMAN:DoesFileExist("/Avatars/" .. fileAvatar);
						if (existFileAvatar) then
							this.AvatarActor:GetChild("avatarOptionImage"):Load("/Avatars/" .. fileAvatar);
						else
							this.AvatarActor:GetChild("avatarOptionImage"):Load(THEME:GetPathG("","profiles/base_profile.png"));					
						end;

						--update limage and rimage.
						this.AvatarActor:GetChild("totalAvatarsCounter"):settext(tempAvatarPlayerSelectedIndex[optIndexPlayer].." / "..#avatar_list);
						if #avatar_list == 1 then
							if (existFileAvatar) then
								this.AvatarActor:GetChild("avatarOptionImageLeft"):Load("/Avatars/" .. fileAvatar);
								this.AvatarActor:GetChild("avatarOptionImageRight"):Load("/Avatars/" .. fileAvatar);
							else
								this.AvatarActor:GetChild("avatarOptionImageLeft"):Load(THEME:GetPathG("","profiles/base_profile.png"));
								this.AvatarActor:GetChild("avatarOptionImageRight"):Load(THEME:GetPathG("","profiles/base_profile.png"));
							end;

							this.AvatarActor:GetChild("avatarOptionImageLeftBase"):stoptweening():setstate(1);
							this.AvatarActor:GetChild("avatarOptionImageRightBase"):stoptweening():setstate(1);

						elseif #avatar_list == 0 then
								this.AvatarActor:GetChild("avatarOptionImageLeft"):Load(THEME:GetPathG("","profiles/base_profile.png"));
								this.AvatarActor:GetChild("avatarOptionImageRight"):Load(THEME:GetPathG("","profiles/base_profile.png"));

						elseif #avatar_list > 1 then
							local tempIndexSelectedLRBanners = tempAvatarPlayerSelectedIndex[optIndexPlayer];
							-- we update the left and right avatar.

							if tempIndexSelectedLRBanners == 1 then

								if #avatar_list == avatarPlayerSelectedIndex[optIndexPlayer] then
									--it's my avatar.
									this.AvatarActor:GetChild("avatarOptionImageLeftBase"):stoptweening():setstate(1);
								else
									this.AvatarActor:GetChild("avatarOptionImageLeftBase"):stoptweening():setstate(0);
								end;

								local leftFileAvatar = avatar_list[#avatar_list]["file"];
								if (FILEMAN:DoesFileExist("/Avatars/" .. leftFileAvatar)) then
									this.AvatarActor:GetChild("avatarOptionImageLeft"):Load("/Avatars/" .. leftFileAvatar);
								else
									this.AvatarActor:GetChild("avatarOptionImageLeft"):Load(THEME:GetPathG("","profiles/base_profile.png"));					
								end;

								if tempIndexSelectedLRBanners+1 == avatarPlayerSelectedIndex[optIndexPlayer] then
									--it's my avatar.
									this.AvatarActor:GetChild("avatarOptionImageRightBase"):stoptweening():setstate(1);
								else
									this.AvatarActor:GetChild("avatarOptionImageRightBase"):stoptweening():setstate(0);
								end;

								local rightFileAvatar = avatar_list[tempIndexSelectedLRBanners+1]["file"];
								if (FILEMAN:DoesFileExist("/Avatars/" .. rightFileAvatar)) then
									this.AvatarActor:GetChild("avatarOptionImageRight"):Load("/Avatars/" .. rightFileAvatar);
								else
									this.AvatarActor:GetChild("avatarOptionImageRight"):Load(THEME:GetPathG("","profiles/base_profile.png"));					
								end;

							elseif tempIndexSelectedLRBanners == #avatar_list then

								if #avatar_list-1 == avatarPlayerSelectedIndex[optIndexPlayer] then
									--it's my avatar.
									this.AvatarActor:GetChild("avatarOptionImageLeftBase"):stoptweening():setstate(1);
								else
									this.AvatarActor:GetChild("avatarOptionImageLeftBase"):stoptweening():setstate(0);
								end;

								local leftFileAvatar = avatar_list[tempIndexSelectedLRBanners-1]["file"];
								if (FILEMAN:DoesFileExist("/Avatars/" .. leftFileAvatar)) then
									this.AvatarActor:GetChild("avatarOptionImageLeft"):Load("/Avatars/" .. leftFileAvatar);
								else
									this.AvatarActor:GetChild("avatarOptionImageLeft"):Load(THEME:GetPathG("","profiles/base_profile.png"));					
								end;

								if avatarPlayerSelectedIndex[optIndexPlayer] == 1 then
									--it's my avatar.
									this.AvatarActor:GetChild("avatarOptionImageRightBase"):stoptweening():setstate(1);
								else
									this.AvatarActor:GetChild("avatarOptionImageRightBase"):stoptweening():setstate(0);
								end;

								local rightFileAvatar = avatar_list[1]["file"];
								if (FILEMAN:DoesFileExist("/Avatars/" .. rightFileAvatar)) then
									this.AvatarActor:GetChild("avatarOptionImageRight"):Load("/Avatars/" .. rightFileAvatar);
								else
									this.AvatarActor:GetChild("avatarOptionImageRight"):Load(THEME:GetPathG("","profiles/base_profile.png"));					
								end;
							else

								if tempIndexSelectedLRBanners-1 == avatarPlayerSelectedIndex[optIndexPlayer] then
									--it's my avatar.
									this.AvatarActor:GetChild("avatarOptionImageLeftBase"):stoptweening():setstate(1);
								else
									this.AvatarActor:GetChild("avatarOptionImageLeftBase"):stoptweening():setstate(0);
								end;

								local leftFileAvatar = avatar_list[tempIndexSelectedLRBanners-1]["file"];
								if (FILEMAN:DoesFileExist("/Avatars/" .. leftFileAvatar)) then
									this.AvatarActor:GetChild("avatarOptionImageLeft"):Load("/Avatars/" .. leftFileAvatar);
								else
									this.AvatarActor:GetChild("avatarOptionImageLeft"):Load(THEME:GetPathG("","profiles/base_profile.png"));					
								end;

								if tempIndexSelectedLRBanners+1 == avatarPlayerSelectedIndex[optIndexPlayer] then
									--it's my avatar.
									this.AvatarActor:GetChild("avatarOptionImageRightBase"):stoptweening():setstate(1);
								else
									this.AvatarActor:GetChild("avatarOptionImageRightBase"):stoptweening():setstate(0);
								end;

								local rightFileAvatar = avatar_list[tempIndexSelectedLRBanners+1]["file"];
								if (FILEMAN:DoesFileExist("/Avatars/" .. rightFileAvatar)) then
									this.AvatarActor:GetChild("avatarOptionImageRight"):Load("/Avatars/" .. rightFileAvatar);
								else
									this.AvatarActor:GetChild("avatarOptionImageRight"):Load(THEME:GetPathG("","profiles/base_profile.png"));					
								end;

							end;
						end;



					end;

					--** BACKGROUND LOGIC
					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "background" then

						if (tempBackgroundPlayerSelectedIndex[optIndexPlayer] - 1) < 1 then
							tempBackgroundPlayerSelectedIndex[optIndexPlayer] = #background_list;
						else
							tempBackgroundPlayerSelectedIndex[optIndexPlayer]  = tempBackgroundPlayerSelectedIndex[optIndexPlayer] - 1;
						end;

						--it's our avatar?
						if tempBackgroundPlayerSelectedIndex[optIndexPlayer] == backgroundPlayerSelectedIndex[optIndexPlayer] then
							this.BackgroundActor:GetChild("selectedBackgroundOption"):stoptweening():setstate(1);
						else
							this.BackgroundActor:GetChild("selectedBackgroundOption"):stoptweening():setstate(0);
						end;
						this.BackgroundActor:GetChild("totalBackgroundCounter"):stoptweening():settext(tempBackgroundPlayerSelectedIndex[optIndexPlayer].." / "..#background_list);

						--reload other backgrounds
						local prevBgOptup1= tempBackgroundPlayerSelectedIndex[optIndexPlayer]-1;
						local prevBgOptup2= tempBackgroundPlayerSelectedIndex[optIndexPlayer]-2;
						local prevBgOptdown1= tempBackgroundPlayerSelectedIndex[optIndexPlayer]+1;
						local prevBgOptdown2= tempBackgroundPlayerSelectedIndex[optIndexPlayer]+2;

						if #background_list == 1 then
							prevBgOptup1=1;
							prevBgOptup2=1;
							prevBgOptdown1=1;
							prevBgOptdown2=1;
						else
							if prevBgOptup1 < 1 then 
								prevBgOptup1 = #background_list;
							end;
							if prevBgOptup2 < 1 then 
								prevBgOptup2 = #background_list-1;
							end;

							if prevBgOptdown1 > #background_list then
								prevBgOptdown1 = 1;
							end;
							if prevBgOptdown2 > #background_list then
								prevBgOptdown2 = 2;
							end;
						end;

						if prevBgOptup1 == backgroundPlayerSelectedIndex[optIndexPlayer] then							
							this.BackgroundActor:GetChild("backgroundOptionUp1_base"):stoptweening():setstate(1);
						else
							this.BackgroundActor:GetChild("backgroundOptionUp1_base"):stoptweening():setstate(0);
						end;
						if prevBgOptup2 == backgroundPlayerSelectedIndex[optIndexPlayer] then							
							this.BackgroundActor:GetChild("backgroundOptionUp2_base"):stoptweening():setstate(1);
						else
							this.BackgroundActor:GetChild("backgroundOptionUp2_base"):stoptweening():setstate(0);
						end;
						if prevBgOptdown1 == backgroundPlayerSelectedIndex[optIndexPlayer] then							
							this.BackgroundActor:GetChild("backgroundOptionDown1_base"):stoptweening():setstate(1);
						else
							this.BackgroundActor:GetChild("backgroundOptionDown1_base"):stoptweening():setstate(0);
						end;
						if prevBgOptdown2 == backgroundPlayerSelectedIndex[optIndexPlayer] then							
							this.BackgroundActor:GetChild("backgroundOptionDown2_base"):stoptweening():setstate(1);
						else
							this.BackgroundActor:GetChild("backgroundOptionDown2_base"):stoptweening():setstate(0);
						end;


						self:queuecommand("reloadBackgroundOption"); -- this reload only the option

					end;

					--** DIFFICULTY LIST LOGIC
					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "difficulty" then

						if (tempDifficultyListSelectedIndex[optIndexPlayer] - 1) < 1 then
							tempDifficultyListSelectedIndex[optIndexPlayer] = #arrDifficultyListPlugins;
						else
							tempDifficultyListSelectedIndex[optIndexPlayer]  = tempDifficultyListSelectedIndex[optIndexPlayer] - 1;
						end;

						--it's our option?
						if tempDifficultyListSelectedIndex[optIndexPlayer] == difficultyListSelectedIndex[optIndexPlayer] then
							this.difficultyListActor:GetChild("selectedDiffPlugin"):setstate(1);
						else
							this.difficultyListActor:GetChild("selectedDiffPlugin"):setstate(0);
						end;

						self:queuecommand("reloadOptionDiffList");
					end;

					--** EVALUATION LOGIC
					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "evaluation" then


						if (tempEvaluationSkinModSelectedIndex[optIndexPlayer] - 1) < 1 then
							tempEvaluationSkinModSelectedIndex[optIndexPlayer] = #arrEvaluationSkinMods;
						else
							tempEvaluationSkinModSelectedIndex[optIndexPlayer]  = tempEvaluationSkinModSelectedIndex[optIndexPlayer] - 1;
						end;

						--it's our option?
						if tempEvaluationSkinModSelectedIndex[optIndexPlayer] == evaluationSkinModSelectedIndex[optIndexPlayer] then
							this.evaluationSkinListActor:GetChild("selectedEvaluationSkin"):setstate(1);
							this.evaluationSkinListActor:GetChild("selectedEvaluationSkinImage"):diffusealpha(1);
						else
							this.evaluationSkinListActor:GetChild("selectedEvaluationSkin"):setstate(0);
							this.evaluationSkinListActor:GetChild("selectedEvaluationSkinImage"):diffusealpha(0.2);
						end;

						self:queuecommand("reloadEvaluationSkin");
					end;

					--** FrameSkin LOGIC

					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "frame" then
						if (tempSkinModSelectionIndex[optIndexPlayer] - 1) < 1 then
							tempSkinModSelectionIndex[optIndexPlayer] = #arrFrameSkinMods;
						else
							tempSkinModSelectionIndex[optIndexPlayer] = tempSkinModSelectionIndex[optIndexPlayer] - 1;
						end;
						if tempSkinModSelectionIndex[optIndexPlayer] == frameSkinModSelectedIndex[optIndexPlayer] then
							this.frameSkinListActor:GetChild("selectedFrameSkin"):setstate(1);
							this.frameSkinListActor:GetChild("selectedFrameSkinImage"):diffusealpha(1);
						else
							this.frameSkinListActor:GetChild("selectedFrameSkin"):setstate(0);
							this.frameSkinListActor:GetChild("selectedFrameSkinImage"):diffusealpha(0.2);
						end;

						self:queuecommand("reloadFrameSkin");
					end;

					--** CW logic
					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "cw" then
						if (tempCwModSelectionIndex[optIndexPlayer] - 1) < 1 then
							tempCwModSelectionIndex[optIndexPlayer] = #arrCwMods;
						else
							tempCwModSelectionIndex[optIndexPlayer] = tempCwModSelectionIndex[optIndexPlayer] - 1;
						end;

						if tempCwModSelectionIndex[optIndexPlayer] == CwModSelectedIndex[optIndexPlayer] then
							this.CommandWindowListActor:GetChild("selectedCwSkin"):setstate(1);
							this.CommandWindowListActor:GetChild("selectedCwImage"):diffusealpha(1);
						else
							this.CommandWindowListActor:GetChild("selectedCwSkin"):setstate(0);
							this.CommandWindowListActor:GetChild("selectedCwImage"):diffusealpha(0);
						end;
						self:queuecommand("reloadCwMod");
					end;

					--** Scheme logic
					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "infoscheme" then

						if (tempinfoSchemeSelectionIndex[optIndexPlayer] - 1) < 1 then
							tempinfoSchemeSelectionIndex[optIndexPlayer] = #arrInfoSchemes;
						else
							tempinfoSchemeSelectionIndex[optIndexPlayer] = tempinfoSchemeSelectionIndex[optIndexPlayer] - 1;
						end;

						if tempinfoSchemeSelectionIndex[optIndexPlayer] == infoSchemeSelectedIndex[optIndexPlayer] then
							this.InfoSchemeListActor:GetChild("selectedISchemeSkin"):setstate(1);
							this.InfoSchemeListActor:GetChild("selectedISchemeImage"):diffusealpha(1);
						else
							this.InfoSchemeListActor:GetChild("selectedISchemeSkin"):setstate(0);
							this.InfoSchemeListActor:GetChild("selectedISchemeImage"):diffusealpha(0);
						end;
						self:queuecommand("reloadSchemeMod");
					end;

					--** profile holder skin logic
					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "profileskin" then

						if (tempProfileHolderSkinSelectedIndex[optIndexPlayer] - 1) < 1 then
							tempProfileHolderSkinSelectedIndex[optIndexPlayer] = #arrProfileHolderSkins;
						else
							tempProfileHolderSkinSelectedIndex[optIndexPlayer] = tempProfileHolderSkinSelectedIndex[optIndexPlayer] - 1;
						end;

						if tempProfileHolderSkinSelectedIndex[optIndexPlayer] == profileHolderSkinSelectedIndex[optIndexPlayer] then
							this.profileHolderSkinActor:GetChild("selectedProfileHolderSkin"):setstate(1);
							this.profileHolderSkinActor:GetChild("selectedProfileHolderImage"):diffusealpha(1);
						else
							this.profileHolderSkinActor:GetChild("selectedProfileHolderSkin"):setstate(0);
							this.profileHolderSkinActor:GetChild("selectedProfileHolderImage"):diffusealpha(0);
						end;
						self:queuecommand("reloadProfileHolderMod");
					end;

					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "ThemeOptions" then
						if ( tempthemeOptionSelectedIndex[optIndexPlayer] -1 ) < 1 then
							tempthemeOptionSelectedIndex[optIndexPlayer] = #themeOptionsRegistered;
						else
							tempthemeOptionSelectedIndex[optIndexPlayer] = tempthemeOptionSelectedIndex[optIndexPlayer] - 1;
						end;

						self:queuecommand("reloadThemeOptions");

					end;

					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "wallpapers" then
						if (tempWallpaperSelectedIndex[optIndexPlayer] - 1) < 1 then
							tempWallpaperSelectedIndex[optIndexPlayer] = #arrWallpaperMods;
						else
							tempWallpaperSelectedIndex[optIndexPlayer] = tempWallpaperSelectedIndex[optIndexPlayer] - 1;
						end;
						self:queuecommand("reloadWallpapers");
					end;

					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "profileTitle" then

						if isInInnerProfileTitleOption[optIndexPlayer] then
							--here we move our thing.
							local playerList = {};
							if player == PLAYER_1 then
								playerList = titlesPlayer1Mods;

							else
								playerList = titlesPlayer2Mods;
							end;

							local totalTitlesReg = #playerList[tempProfileTitleIndex[optIndexPlayer]]["data"];

							if (tempProfileTitleInnerIndex[optIndexPlayer] - 1 ) < 1 then
								tempProfileTitleInnerIndex[optIndexPlayer] = totalTitlesReg;
							else
								tempProfileTitleInnerIndex[optIndexPlayer] = tempProfileTitleInnerIndex[optIndexPlayer] - 1;
							end;
							self:queuecommand("reloadProfileListTitles");

						else
							if ( tempProfileTitleIndex[optIndexPlayer] -1 ) < 1 then
								tempProfileTitleIndex[optIndexPlayer] = #titlesModsInstalled;
							else
								tempProfileTitleIndex[optIndexPlayer] = tempProfileTitleIndex[optIndexPlayer] - 1;
							end;

							self:queuecommand("reloadProfileTitles");
						end;



					end;

					

				else
					--main menu
					local optHeaderTemp = optPlayerActive[optIndexPlayer];
					if (optPlayerActive[optIndexPlayer]) - 1 < 1 then
						optPlayerActive[optIndexPlayer] = #dataOptions;
					else
						optPlayerActive[optIndexPlayer] = optPlayerActive[optIndexPlayer] - 1;
					end;

					--check if is activte
					if dataOptions[optPlayerActive[optIndexPlayer]]["active"] == false then

						if (optPlayerActive[optIndexPlayer]) - 1 < 1 then
							optPlayerActive[optIndexPlayer] = #dataOptions;
						else
							optPlayerActive[optIndexPlayer] = optPlayerActive[optIndexPlayer] - 1;
						end;
						
					end;

					--refresh things
					reseAlltActorSideMenu(optIndexPlayer);
					setPosActorSideMenu(optIndexPlayer,optPlayerActive[optIndexPlayer]);

					local idOptPlayer = optPlayerActive[optIndexPlayer];
					local idOptLeftPlayer = 1;
					local idOptRightPlayer = 1;
					if idOptPlayer == 1 then

						idOptLeftPlayer = #dataOptions;
						idOptRightPlayer = idOptPlayer + 1;

					elseif idOptPlayer == #dataOptions then	

						idOptLeftPlayer = idOptPlayer - 1;					
						idOptRightPlayer = 1;

					else
						idOptLeftPlayer = idOptPlayer - 1;
						idOptRightPlayer = idOptPlayer + 1;
					end;

					--left
					this.optTextNameLeft:Load(THEME:GetPathG("","ScreenPlayerProfileCustom/"..dataOptions[idOptLeftPlayer]["imgfile"]));
					--right
					this.optTextNameRight:Load(THEME:GetPathG("","ScreenPlayerProfileCustom/"..dataOptions[idOptRightPlayer]["imgfile"]));
					--center
					this.optTextName:Load(THEME:GetPathG("","ScreenPlayerProfileCustom/"..dataOptions[idOptPlayer]["imgfile"]));


					--refresh things
					this.optTextName:Load(THEME:GetPathG("","ScreenPlayerProfileCustom/"..dataOptions[optPlayerActive[optIndexPlayer]]["imgfile"]));
					local langSelected = getLangActive();
					self:GetChild("descOptions"):settext(dataOptions[optPlayerActive[optIndexPlayer]]["lang_"..langSelected]);

				end;
			end;

			-- right
			if params.PlayerNumber == player and params.Name == "DownRight" then
				this.actionSpritesFrame:GetChild("moveSound"):stoptweening():stop():play();
				this.actionSpritesFrame:GetChild("drAction"):stoptweening():linear(0.05):zoom(1.1):linear(0.05):zoom(1);

				--exit things
				optExitReady[optIndexPlayer] = false;
				this.readyPlayer:visible(false);
				--a little movement for the arrows.
				this.arrRight:stoptweening():x(arrRX);
				this.arrRight:linear(0.05):addx(5):linear(0.05):x(arrRX);

				if optEntered[optIndexPlayer] then

					--inside options
					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "banner" then
						--this is the selected thing, we need to remark that.

						if (tempAvatarPlayerSelectedIndex[optIndexPlayer] + 1) > #avatar_list then
							tempAvatarPlayerSelectedIndex[optIndexPlayer] = 1;
						else
							tempAvatarPlayerSelectedIndex[optIndexPlayer]  = tempAvatarPlayerSelectedIndex[optIndexPlayer] + 1;							
						end;

						--it's our avatar?
						if tempAvatarPlayerSelectedIndex[optIndexPlayer] == avatarPlayerSelectedIndex[optIndexPlayer] then
							--this.AvatarActor:GetChild("selectedBannerImage"):stoptweening():linear(0.05):diffusealpha(1);
							this.AvatarActor:GetChild("selectedBannerImage"):stoptweening():setstate(1);
						else
							--this.AvatarActor:GetChild("selectedBannerImage"):stoptweening():linear(0.05):diffusealpha(0);
							this.AvatarActor:GetChild("selectedBannerImage"):stoptweening():setstate(0);
						end;

						local fileAvatar = avatar_list[tempAvatarPlayerSelectedIndex[optIndexPlayer]]["file"];
						if (FILEMAN:DoesFileExist("/Avatars/" .. fileAvatar)) then
							this.AvatarActor:GetChild("avatarOptionImage"):Load("/Avatars/" .. fileAvatar);
						else
							this.AvatarActor:GetChild("avatarOptionImage"):Load(THEME:GetPathG("","profiles/base_profile.png"));					
						end;

						--update limage and rimage.
						this.AvatarActor:GetChild("totalAvatarsCounter"):settext(tempAvatarPlayerSelectedIndex[optIndexPlayer].." / "..#avatar_list);
						if #avatar_list == 1 then
							if (existFileAvatar) then
								this.AvatarActor:GetChild("avatarOptionImageLeft"):Load("/Avatars/" .. fileAvatar);
								this.AvatarActor:GetChild("avatarOptionImageRight"):Load("/Avatars/" .. fileAvatar);
							else
								this.AvatarActor:GetChild("avatarOptionImageLeft"):Load(THEME:GetPathG("","profiles/base_profile.png"));
								this.AvatarActor:GetChild("avatarOptionImageRight"):Load(THEME:GetPathG("","profiles/base_profile.png"));
							end;

							this.AvatarActor:GetChild("avatarOptionImageLeftBase"):stoptweening():setstate(1);
							this.AvatarActor:GetChild("avatarOptionImageRightBase"):stoptweening():setstate(1);

						elseif #avatar_list == 0 then
								this.AvatarActor:GetChild("avatarOptionImageLeft"):Load(THEME:GetPathG("","profiles/base_profile.png"));
								this.AvatarActor:GetChild("avatarOptionImageRight"):Load(THEME:GetPathG("","profiles/base_profile.png"));

						elseif #avatar_list > 1 then
							local tempIndexSelectedLRBanners = tempAvatarPlayerSelectedIndex[optIndexPlayer];
							-- we update the left and right avatar.

							if tempIndexSelectedLRBanners == 1 then

								if #avatar_list == avatarPlayerSelectedIndex[optIndexPlayer] then
									--it's my avatar.
									this.AvatarActor:GetChild("avatarOptionImageLeftBase"):stoptweening():setstate(1);
								else
									this.AvatarActor:GetChild("avatarOptionImageLeftBase"):stoptweening():setstate(0);
								end;

								local leftFileAvatar = avatar_list[#avatar_list]["file"];
								if (FILEMAN:DoesFileExist("/Avatars/" .. leftFileAvatar)) then
									this.AvatarActor:GetChild("avatarOptionImageLeft"):Load("/Avatars/" .. leftFileAvatar);
								else
									this.AvatarActor:GetChild("avatarOptionImageLeft"):Load(THEME:GetPathG("","profiles/base_profile.png"));					
								end;

								if tempIndexSelectedLRBanners+1 == avatarPlayerSelectedIndex[optIndexPlayer] then
									--it's my avatar.
									this.AvatarActor:GetChild("avatarOptionImageRightBase"):stoptweening():setstate(1);
								else
									this.AvatarActor:GetChild("avatarOptionImageRightBase"):stoptweening():setstate(0);
								end;

								local rightFileAvatar = avatar_list[tempIndexSelectedLRBanners+1]["file"];
								if (FILEMAN:DoesFileExist("/Avatars/" .. rightFileAvatar)) then
									this.AvatarActor:GetChild("avatarOptionImageRight"):Load("/Avatars/" .. rightFileAvatar);
								else
									this.AvatarActor:GetChild("avatarOptionImageRight"):Load(THEME:GetPathG("","profiles/base_profile.png"));					
								end;

							elseif tempIndexSelectedLRBanners == #avatar_list then

								if #avatar_list-1 == avatarPlayerSelectedIndex[optIndexPlayer] then
									--it's my avatar.
									this.AvatarActor:GetChild("avatarOptionImageLeftBase"):stoptweening():setstate(1);
								else
									this.AvatarActor:GetChild("avatarOptionImageLeftBase"):stoptweening():setstate(0);
								end;

								local leftFileAvatar = avatar_list[tempIndexSelectedLRBanners-1]["file"];
								if (FILEMAN:DoesFileExist("/Avatars/" .. leftFileAvatar)) then
									this.AvatarActor:GetChild("avatarOptionImageLeft"):Load("/Avatars/" .. leftFileAvatar);
								else
									this.AvatarActor:GetChild("avatarOptionImageLeft"):Load(THEME:GetPathG("","profiles/base_profile.png"));					
								end;

								if avatarPlayerSelectedIndex[optIndexPlayer] == 1 then
									--it's my avatar.
									this.AvatarActor:GetChild("avatarOptionImageRightBase"):stoptweening():setstate(1);
								else
									this.AvatarActor:GetChild("avatarOptionImageRightBase"):stoptweening():setstate(0);
								end;

								local rightFileAvatar = avatar_list[1]["file"];
								if (FILEMAN:DoesFileExist("/Avatars/" .. rightFileAvatar)) then
									this.AvatarActor:GetChild("avatarOptionImageRight"):Load("/Avatars/" .. rightFileAvatar);
								else
									this.AvatarActor:GetChild("avatarOptionImageRight"):Load(THEME:GetPathG("","profiles/base_profile.png"));					
								end;
							else

								if tempIndexSelectedLRBanners-1 == avatarPlayerSelectedIndex[optIndexPlayer] then
									--it's my avatar.
									this.AvatarActor:GetChild("avatarOptionImageLeftBase"):stoptweening():setstate(1);
								else
									this.AvatarActor:GetChild("avatarOptionImageLeftBase"):stoptweening():setstate(0);
								end;

								local leftFileAvatar = avatar_list[tempIndexSelectedLRBanners-1]["file"];
								if (FILEMAN:DoesFileExist("/Avatars/" .. leftFileAvatar)) then
									this.AvatarActor:GetChild("avatarOptionImageLeft"):Load("/Avatars/" .. leftFileAvatar);
								else
									this.AvatarActor:GetChild("avatarOptionImageLeft"):Load(THEME:GetPathG("","profiles/base_profile.png"));					
								end;

								if tempIndexSelectedLRBanners+1 == avatarPlayerSelectedIndex[optIndexPlayer] then
									--it's my avatar.
									this.AvatarActor:GetChild("avatarOptionImageRightBase"):stoptweening():setstate(1);
								else
									this.AvatarActor:GetChild("avatarOptionImageRightBase"):stoptweening():setstate(0);
								end;

								local rightFileAvatar = avatar_list[tempIndexSelectedLRBanners+1]["file"];
								if (FILEMAN:DoesFileExist("/Avatars/" .. rightFileAvatar)) then
									this.AvatarActor:GetChild("avatarOptionImageRight"):Load("/Avatars/" .. rightFileAvatar);
								else
									this.AvatarActor:GetChild("avatarOptionImageRight"):Load(THEME:GetPathG("","profiles/base_profile.png"));					
								end;

							end;
						end;


					end;

					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "background" then

						if (tempBackgroundPlayerSelectedIndex[optIndexPlayer] + 1) > #background_list then
							tempBackgroundPlayerSelectedIndex[optIndexPlayer] = 1;
						else
							tempBackgroundPlayerSelectedIndex[optIndexPlayer]  = tempBackgroundPlayerSelectedIndex[optIndexPlayer] + 1;
						end;

						--it's our avatar?
						if tempBackgroundPlayerSelectedIndex[optIndexPlayer] == backgroundPlayerSelectedIndex[optIndexPlayer] then
							this.BackgroundActor:GetChild("selectedBackgroundOption"):stoptweening():setstate(1);
						else
							this.BackgroundActor:GetChild("selectedBackgroundOption"):stoptweening():setstate(0);
						end;

						this.BackgroundActor:GetChild("totalBackgroundCounter"):stoptweening():settext(tempBackgroundPlayerSelectedIndex[optIndexPlayer].." / "..#background_list);

						--reload other backgrounds
						local prevBgOptup1= tempBackgroundPlayerSelectedIndex[optIndexPlayer]-1;
						local prevBgOptup2= tempBackgroundPlayerSelectedIndex[optIndexPlayer]-2;
						local prevBgOptdown1= tempBackgroundPlayerSelectedIndex[optIndexPlayer]+1;
						local prevBgOptdown2= tempBackgroundPlayerSelectedIndex[optIndexPlayer]+2;

						if #background_list == 1 then
							prevBgOptup1=1;
							prevBgOptup2=1;
							prevBgOptdown1=1;
							prevBgOptdown2=1;
						else
							if prevBgOptup1 < 1 then 
								prevBgOptup1 = #background_list;
							end;
							if prevBgOptup2 < 1 then 
								prevBgOptup2 = #background_list-1;
							end;

							if prevBgOptdown1 > #background_list then
								prevBgOptdown1 = 1;
							end;
							if prevBgOptdown2 > #background_list then
								prevBgOptdown2 = 2;
							end;
						end;

						if prevBgOptup1 == backgroundPlayerSelectedIndex[optIndexPlayer] then							
							this.BackgroundActor:GetChild("backgroundOptionUp1_base"):stoptweening():setstate(1);
						else
							this.BackgroundActor:GetChild("backgroundOptionUp1_base"):stoptweening():setstate(0);
						end;
						if prevBgOptup2 == backgroundPlayerSelectedIndex[optIndexPlayer] then							
							this.BackgroundActor:GetChild("backgroundOptionUp2_base"):stoptweening():setstate(1);
						else
							this.BackgroundActor:GetChild("backgroundOptionUp2_base"):stoptweening():setstate(0);
						end;
						if prevBgOptdown1 == backgroundPlayerSelectedIndex[optIndexPlayer] then							
							this.BackgroundActor:GetChild("backgroundOptionDown1_base"):stoptweening():setstate(1);
						else
							this.BackgroundActor:GetChild("backgroundOptionDown1_base"):stoptweening():setstate(0);
						end;
						if prevBgOptdown2 == backgroundPlayerSelectedIndex[optIndexPlayer] then							
							this.BackgroundActor:GetChild("backgroundOptionDown2_base"):stoptweening():setstate(1);
						else
							this.BackgroundActor:GetChild("backgroundOptionDown2_base"):stoptweening():setstate(0);
						end;

						self:queuecommand("reloadBackgroundOption"); -- this reload only the option

					end;

					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "difficulty" then

						if (tempDifficultyListSelectedIndex[optIndexPlayer] + 1) > #arrDifficultyListPlugins then
							tempDifficultyListSelectedIndex[optIndexPlayer] = 1;
						else
							tempDifficultyListSelectedIndex[optIndexPlayer]  = tempDifficultyListSelectedIndex[optIndexPlayer] + 1;
						end;

						--it's our option?
						if tempDifficultyListSelectedIndex[optIndexPlayer] == difficultyListSelectedIndex[optIndexPlayer] then
							this.difficultyListActor:GetChild("selectedDiffPlugin"):setstate(1);
						else
							this.difficultyListActor:GetChild("selectedDiffPlugin"):setstate(0);
						end;

						self:queuecommand("reloadOptionDiffList");
					end;

					--** EVALUATION LOGIC
					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "evaluation" then


						if (tempEvaluationSkinModSelectedIndex[optIndexPlayer] + 1) > #arrEvaluationSkinMods then
							tempEvaluationSkinModSelectedIndex[optIndexPlayer] = 1;
						else
							tempEvaluationSkinModSelectedIndex[optIndexPlayer]  = tempEvaluationSkinModSelectedIndex[optIndexPlayer] + 1;
						end;

						--it's our option?
						if tempEvaluationSkinModSelectedIndex[optIndexPlayer] == evaluationSkinModSelectedIndex[optIndexPlayer] then
							this.evaluationSkinListActor:GetChild("selectedEvaluationSkin"):setstate(1);
							this.evaluationSkinListActor:GetChild("selectedEvaluationSkinImage"):diffusealpha(1);
						else
							this.evaluationSkinListActor:GetChild("selectedEvaluationSkin"):setstate(0);
							this.evaluationSkinListActor:GetChild("selectedEvaluationSkinImage"):diffusealpha(0.2);
						end;

						self:queuecommand("reloadEvaluationSkin");
					end;

					--**FRAME SKIN LOGIC
					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "frame" then
						if (tempSkinModSelectionIndex[optIndexPlayer] + 1) > #arrFrameSkinMods then
							tempSkinModSelectionIndex[optIndexPlayer] = 1;
						else
							tempSkinModSelectionIndex[optIndexPlayer] = tempSkinModSelectionIndex[optIndexPlayer] + 1;
						end;
						if tempSkinModSelectionIndex[optIndexPlayer] == frameSkinModSelectedIndex[optIndexPlayer] then
							this.frameSkinListActor:GetChild("selectedFrameSkin"):setstate(1);
							this.frameSkinListActor:GetChild("selectedFrameSkinImage"):diffusealpha(1);
						else
							this.frameSkinListActor:GetChild("selectedFrameSkin"):setstate(0);
							this.frameSkinListActor:GetChild("selectedFrameSkinImage"):diffusealpha(0.2);
						end;
						
						self:queuecommand("reloadFrameSkin");
					end;

					--**CW MOD LOGIC
					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "cw" then
						if (tempCwModSelectionIndex[optIndexPlayer] + 1) > #arrCwMods then
							tempCwModSelectionIndex[optIndexPlayer] = 1;
						else
							tempCwModSelectionIndex[optIndexPlayer] = tempCwModSelectionIndex[optIndexPlayer] + 1;
						end;

						if tempCwModSelectionIndex[optIndexPlayer] == CwModSelectedIndex[optIndexPlayer] then
							this.CommandWindowListActor:GetChild("selectedCwSkin"):setstate(1);
							this.CommandWindowListActor:GetChild("selectedCwImage"):diffusealpha(1);
						else
							this.CommandWindowListActor:GetChild("selectedCwSkin"):setstate(0);
							this.CommandWindowListActor:GetChild("selectedCwImage"):diffusealpha(0);
						end;
						self:queuecommand("reloadCwMod");
					end;

					--**info schemes
					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "infoscheme" then
						
						if (tempinfoSchemeSelectionIndex[optIndexPlayer] + 1) > #arrInfoSchemes then
							tempinfoSchemeSelectionIndex[optIndexPlayer] = 1;
						else
							tempinfoSchemeSelectionIndex[optIndexPlayer] = tempinfoSchemeSelectionIndex[optIndexPlayer] + 1;
						end;

						if tempinfoSchemeSelectionIndex[optIndexPlayer] == infoSchemeSelectedIndex[optIndexPlayer] then
							this.InfoSchemeListActor:GetChild("selectedISchemeSkin"):setstate(1);
							this.InfoSchemeListActor:GetChild("selectedISchemeImage"):diffusealpha(1);
						else
							this.InfoSchemeListActor:GetChild("selectedISchemeSkin"):setstate(0);
							this.InfoSchemeListActor:GetChild("selectedISchemeImage"):diffusealpha(0);
						end;
						self:queuecommand("reloadSchemeMod");
					end;

					--**profile holder skin 
					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "profileskin" then

						if (tempProfileHolderSkinSelectedIndex[optIndexPlayer] + 1) > #arrProfileHolderSkins then
							tempProfileHolderSkinSelectedIndex[optIndexPlayer] = 1;
						else
							tempProfileHolderSkinSelectedIndex[optIndexPlayer] = tempProfileHolderSkinSelectedIndex[optIndexPlayer] + 1;
						end;

						if tempProfileHolderSkinSelectedIndex[optIndexPlayer] == profileHolderSkinSelectedIndex[optIndexPlayer] then
							this.profileHolderSkinActor:GetChild("selectedProfileHolderSkin"):setstate(1);
							this.profileHolderSkinActor:GetChild("selectedProfileHolderImage"):diffusealpha(1);
						else
							this.profileHolderSkinActor:GetChild("selectedProfileHolderSkin"):setstate(0);
							this.profileHolderSkinActor:GetChild("selectedProfileHolderImage"):diffusealpha(0);
						end;
						self:queuecommand("reloadProfileHolderMod");
					end;

					--**theme options
					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "ThemeOptions" then
						if ( tempthemeOptionSelectedIndex[optIndexPlayer] +1 ) > #themeOptionsRegistered then
							tempthemeOptionSelectedIndex[optIndexPlayer] = 1;
						else
							tempthemeOptionSelectedIndex[optIndexPlayer] = tempthemeOptionSelectedIndex[optIndexPlayer] + 1;
						end;
					
						self:queuecommand("reloadThemeOptions");
					end;

					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "wallpapers" then
						if (tempWallpaperSelectedIndex[optIndexPlayer] + 1) > #arrWallpaperMods then
							tempWallpaperSelectedIndex[optIndexPlayer] = 1;
						else
							tempWallpaperSelectedIndex[optIndexPlayer] = tempWallpaperSelectedIndex[optIndexPlayer] + 1;
						end;
						self:queuecommand("reloadWallpapers");
					end;

					if dataOptions[optPlayerActive[optIndexPlayer]]["name"] == "profileTitle" then

						if isInInnerProfileTitleOption[optIndexPlayer] then
							--here we move our thing.
							local playerList = {};
							if player == PLAYER_1 then
								playerList = titlesPlayer1Mods;

							else
								playerList = titlesPlayer2Mods;
							end;
							local totalTitlesReg = #playerList[tempProfileTitleIndex[optIndexPlayer]]["data"];

							if (tempProfileTitleInnerIndex[optIndexPlayer] + 1 ) > totalTitlesReg then
								tempProfileTitleInnerIndex[optIndexPlayer] = 1;
							else
								tempProfileTitleInnerIndex[optIndexPlayer] = tempProfileTitleInnerIndex[optIndexPlayer] + 1;
							end;
							self:queuecommand("reloadProfileListTitles");

						else
							if ( tempProfileTitleIndex[optIndexPlayer] + 1 ) > #titlesModsInstalled then
								tempProfileTitleIndex[optIndexPlayer] = 1;
							else
								tempProfileTitleIndex[optIndexPlayer] = tempProfileTitleIndex[optIndexPlayer] + 1;
							end;

							self:queuecommand("reloadProfileTitles");
						end;

					end;

				else
					--main menu
					local optHeaderTemp = optPlayerActive[optIndexPlayer];
					if (optPlayerActive[optIndexPlayer]) + 1 > #dataOptions then
						optPlayerActive[optIndexPlayer] = 1;
					else
						optPlayerActive[optIndexPlayer] = optPlayerActive[optIndexPlayer] + 1;
					end;

					--check if is activte
					if dataOptions[optPlayerActive[optIndexPlayer]]["active"] == false then

						if (optPlayerActive[optIndexPlayer]) + 1 > #dataOptions then
							optPlayerActive[optIndexPlayer] = 1;
						else
							optPlayerActive[optIndexPlayer] = optPlayerActive[optIndexPlayer] + 1;
						end;

					end;

					--refresh things
					reseAlltActorSideMenu(optIndexPlayer);
					setPosActorSideMenu(optIndexPlayer,optPlayerActive[optIndexPlayer]);
					--refresh things
					local idOptPlayer = optPlayerActive[optIndexPlayer];
					local idOptLeftPlayer = 1;
					local idOptRightPlayer = 1;
					if idOptPlayer == 1 then

						idOptLeftPlayer = #dataOptions;
						idOptRightPlayer = idOptPlayer + 1;

					elseif idOptPlayer == #dataOptions then	

						idOptLeftPlayer = idOptPlayer - 1;					
						idOptRightPlayer = 1;

					else
						idOptLeftPlayer = idOptPlayer - 1;
						idOptRightPlayer = idOptPlayer + 1;
					end;

					--left
					this.optTextNameLeft:Load(THEME:GetPathG("","ScreenPlayerProfileCustom/"..dataOptions[idOptLeftPlayer]["imgfile"]));
					--right
					this.optTextNameRight:Load(THEME:GetPathG("","ScreenPlayerProfileCustom/"..dataOptions[idOptRightPlayer]["imgfile"]));
					--center
					this.optTextName:Load(THEME:GetPathG("","ScreenPlayerProfileCustom/"..dataOptions[idOptPlayer]["imgfile"]));

					local langSelected = getLangActive();
					self:GetChild("descOptions"):settext(dataOptions[optPlayerActive[optIndexPlayer]]["lang_"..langSelected]);

				end;
			end;



		end;

		hideAllOptionCommand=function(self)
			local this = self:GetChildren();
			this.AvatarActor:visible(false);
			this.BackgroundActor:visible(false);
			this.difficultyListActor:visible(false);
			this.evaluationSkinListActor:visible(false);
			this.frameSkinListActor:visible(false);
			this.CommandWindowListActor:visible(false);
			this.InfoSchemeListActor:visible(false);
			this.profileHolderSkinActor:visible(false);
			this.themeOptionsActor:visible(false);
			this.ProfileTitlesActor:visible(false);
			this.wallpaperActor:visible(false);

			self:queuecommand("reloadEvaluationSkin");
			self:queuecommand("reloadFrameSkin");
			self:queuecommand("reloadCwMod");
			self:queuecommand("reloadSchemeMod");
			self:queuecommand("reloadProfileHolderMod");
			self:queuecommand("reloadWallpapers");
			self:queuecommand("reloadThemeOptions");
		end;

		refreshExitPlayerCommand=function(self)

		end;
	};

	return playerOptionMenu;

end;
















-- COMMON BACKGROUND
--header.
t[#t+1] = Def.ActorFrame {

	LoadActor(THEME:GetPathG("","commonBackground/backch"))..{
		OnCommand=cmd(zoom,0.8;x,SCREEN_CENTER_X;y,SCREEN_CENTER_Y;diffusealpha,1);
		OffCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
	};


	LoadActor( THEME:GetPathG("","commonBackground/bbluesm") )..{
		InitCommand=cmd(y,SCREEN_CENTER_Y;x,SCREEN_CENTER_X;zoomto,SCREEN_WIDTH,SCREEN_HEIGHT;diffusealpha,1;visible,true);
		OffCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);		
	};	

	LoadActor( THEME:GetPathG("","commonBackground/bredsm.mp4") )..{
			InitCommand=cmd(y,SCREEN_CENTER_Y;x,SCREEN_CENTER_X;zoomto,SCREEN_WIDTH,SCREEN_HEIGHT;diffusealpha,0;visible,true;queuecommand,"Ani");
			AniCommand=function(self)
				self:linear(12);
				self:diffusealpha(0.4);
				self:linear(12);
				self:diffusealpha(0.1);
				self:queuecommand("Ani");
			end;			
			OffCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
	};	


	LoadActor(THEME:GetPathG("","commonBackground/back3"))..{
		OnCommand=function(self)
			self:zoom(0.8);
			self:x(SCREEN_CENTER_X);
			self:y(SCREEN_CENTER_Y);
			self:diffusealpha(1);

			if isAspectRatio43() then
				self:zoom(1.1);
			end;
		end;

		OffCommand=cmd(stoptweening;linear,0.3;diffusealpha,0;);
	};	

};

--[[
t[#t+1] = Def.Quad {
		InitCommand=cmd(x,SCREEN_CENTER_X;y,SCREEN_CENTER_Y;zoomto,SCREEN_WIDTH,SCREEN_HEIGHT;diffuse,0,0,0,1);	
};
]]

t[#t+1] = 	LoadFont("_TitleXolonium")..{
			Name="Title";
			Text="PROFILE EDITOR";
			InitCommand=cmd(zoom,1;xy,SCREEN_CENTER_X,SCREEN_TOP+20;);
};

if GAMESTATE:IsSideJoined(PLAYER_1) then
	t[#t+1] = createProfileEditor(PLAYER_1);
end;
if GAMESTATE:IsSideJoined(PLAYER_2) then
	t[#t+1] = createProfileEditor(PLAYER_2);
end;


function createSideSubMenu(player)
	local initYSideMenu = -168;
	local yMarginSideMenu = 50;
	local xPlaceSideMenu = {-560,560};

	local selectedXPlace = 0;
	if player == PLAYER_1 then
		selectedXPlace = xPlaceSideMenu[1];
	else
		selectedXPlace = xPlaceSideMenu[2];
	end;

	local sideMenu = Def.ActorFrame{
			OnCommand=function(self)
				self:x(SCREEN_CENTER_X+selectedXPlace);
				self:y(SCREEN_CENTER_Y+initYSideMenu);
			end;
	};

	for i=1,#dataOptions do

		sideMenu[#sideMenu+1] = Def.ActorFrame{
			Name ="boptlist"..i;			
			OnCommand=function(self)				
				self:y(30 * (i-1));
				self:diffusealpha(0.4);

				if i == 1 then
					self:diffusealpha(1);
				end;
				if player == PLAYER_1 then
					table.insert(actorSideMenuP1,self);
				else
					table.insert(actorSideMenuP2,self);
				end;
			end;
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/baseoptlist") )..{
				
				OnCommand=function(self)
					self:zoom(0.6);
				end;
			};

			LoadFont("_TitleXolonium")..{
				OnCommand=function(self)
						self:zoom(0.35);
						self:diffusealpha(1);
						self:y(-2);
						self:maxwidth(280);
						self:settext(string.upper(dataOptions[i]["sideMenu_name"]));
				end;
			};	


		};
	end;




	return sideMenu;
end;

--################
--create side menu
--################

if GAMESTATE:IsSideJoined(PLAYER_1) then
	t[#t+1] = createSideSubMenu(PLAYER_1);
end;


if GAMESTATE:IsSideJoined(PLAYER_2) then
	t[#t+1] = createSideSubMenu(PLAYER_2);
end;



t[#t+1] = Def.Quad {
		InitCommand=cmd(x,SCREEN_CENTER_X;y,SCREEN_CENTER_Y;zoomto,SCREEN_WIDTH,SCREEN_HEIGHT;diffuse,0,0,0,0);	
		OffCommand=function(self)
			self:linear(0.3);
			self:diffuse(0,0,0,1);
		end;
};

--################
--GLOBAL OPTIONS
--################
function createGlobalOptions()
	local baseZoomItems=1;
	local extraJudgment = false;
	local showUcsOutsideChannel = false;
	local showTrainOutsideChannel = false;
	local showMissionOutsideChannel = false;

	local fontTitles="_TitleXolonium";
	local fontZoomTitle = 0.42;

	local fontDescription = "normalxolonium 15x15";
	local fontZoomDescription = 0.42;

	local localBaseOptionZoom = 0.75;

	local exJudgKey="F9";
	local ucsKey="F10";
	local missionKey = "F11";
	local trainKey = "F12";

	local posOptBoxes = {-300,0,300};
	local posOptBoxesNew = {
		judg=-378,
		ucs = -126,
		quest = 126,
		train = 378
	};

	--ExtraJudgment
	
	--Extra Judg
	if PREFSMAN:GetPreference('ExtraJudgment') then		
		extraJudgment = true; 
	else
		extraJudgment = false;
	end;
	--UCS
	if PREFSMAN:GetPreference('UCSFilter') then
		showUcsOutsideChannel = false; 
	else
		showUcsOutsideChannel = true;
	end;
	--MISSION
	if PREFSMAN:GetPreference('QuestFilter') then
		showMissionOutsideChannel = false; 
	else
		showMissionOutsideChannel = true;
	end;
	--TRAIN
	if PREFSMAN:GetPreference('TrainFilter') then
		showTrainOutsideChannel = false; 
	else
		showTrainOutsideChannel = true;
	end;







	local globalActor = Def.ActorFrame{
		Name="BaseGlobalOption";
		OnCommand=function(self)
			self:y(SCREEN_CENTER_Y+285);
			self:zoom(baseZoomItems);

		    SCREENMAN:GetTopScreen():AddInputCallback(function(event)

		      if event.type == "InputEventType_FirstPress" and event.DeviceInput.button == "DeviceButton_F9" then		      	
		      	--EXTRA JUDG
		      	if PREFSMAN:GetPreference('ExtraJudgment') then
		      		PREFSMAN:SetPreference("ExtraJudgment", false);
		      	else
		      		PREFSMAN:SetPreference("ExtraJudgment", true);
		      	end;

		      	self:GetChild("judgOptions"):queuecommand("updateStatus");

		      end;

		      if event.type == "InputEventType_FirstPress" and event.DeviceInput.button == "DeviceButton_F10" then		      	
		      	
		      	--UCS
		      	if PREFSMAN:GetPreference('UCSFilter') then
		      		PREFSMAN:SetPreference("UCSFilter", false);
		      	else
		      		PREFSMAN:SetPreference("UCSFilter", true);
		      	end;
		      	self:GetChild("ucsOptions"):queuecommand("updateStatus");

		      end;

		      if event.type == "InputEventType_FirstPress" and event.DeviceInput.button == "DeviceButton_F11" then		      	
		      	
		      	--UCS
		      	if PREFSMAN:GetPreference('QuestFilter') then
		      		PREFSMAN:SetPreference("QuestFilter", false);
		      	else
		      		PREFSMAN:SetPreference("QuestFilter", true);
		      	end;
		      	self:GetChild("missionOptions"):queuecommand("updateStatus");

		      end;

		      if event.type == "InputEventType_FirstPress" and event.DeviceInput.button == "DeviceButton_F12" then		      	
		      	
		      	--UCS
		      	if PREFSMAN:GetPreference('TrainFilter') then
		      		PREFSMAN:SetPreference("TrainFilter", false);
		      	else
		      		PREFSMAN:SetPreference("TrainFilter", true);
		      	end;
		      	self:GetChild("trainOptions"):queuecommand("updateStatus");

		      end;

		      return false;
		    end)

		    menuGlobalActor = self;

		end;

		CodeMessageCommand=function(self, params)

			local optIndexPlayer = 1;
			if player == PLAYER_1 then
				optIndexPlayer = 1;
			else
				optIndexPlayer = 2;
			end;

			if (params.PlayerNumber == PLAYER_2 or params.PlayerNumber == PLAYER_1) and params.Name == "Center" then
				if optEntered[1] or optEntered[2] then	
					self:stoptweening();
					self:linear(0.05);
					self:diffusealpha(0);
				end;
			end;

			if (params.PlayerNumber == PLAYER_2 or params.PlayerNumber == PLAYER_1) and params.Name == "UpRight" then
				if optEntered[1] == false and optEntered[2] == false then
					self:stoptweening();
					self:linear(0.05);
					self:diffusealpha(1);
				end;
			end;

			if (params.PlayerNumber == PLAYER_2 or params.PlayerNumber == PLAYER_1) and params.Name == "UpLeft" then
				if optEntered[1] == false and optEntered[2] == false then
					self:stoptweening();
					self:linear(0.05);
					self:diffusealpha(1);
				end;
			end;

		end;

		Def.Quad {
		InitCommand=cmd(x,SCREEN_CENTER_X;y,-1;zoomto,SCREEN_WIDTH,95;diffuse,0,0,0,1;fadeleft,0.2;faderight,0.2);
		};

	};

	--ExtraJudgment
	globalActor[#globalActor+1] = Def.ActorFrame{
			Name="judgOptions";
			OnCommand=function(self)
				self:x(SCREEN_CENTER_X + posOptBoxesNew["judg"]);

				if extraJudgment then
					self:GetChild("optPos"):setstate(0);
					self:GetChild("optPos"):x(-30);
				else
					self:GetChild("optPos"):setstate(1);
					self:GetChild("optPos"):x(30);
				end;

			end;

			updateStatusCommand=function(self)
				local statusOption = false;
				if PREFSMAN:GetPreference('ExtraJudgment') then
					statusOption = true; 
				else
					statusOption = false;
				end;

				if statusOption then
					self:GetChild("optPos"):setstate(0);
					self:GetChild("optPos"):x(-30);
				else
					self:GetChild("optPos"):setstate(1);
					self:GetChild("optPos"):x(30);
				end;

			end;

			LoadFont(fontTitles)..{
				OnCommand=function(self)
						self:zoom(fontZoomTitle);
						self:diffusealpha(1);
						self:y(-42);
						self:maxwidth(590);
						self:settext("Extra Judgment (Brilliant Perfect)");

				end;
			};	

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/global/global_base") )..{				
				OnCommand=function(self)
					self:zoom(localBaseOptionZoom);
					self:zoomy(0.52);
					self:y(-6);
				end;
			};

			LoadFont(fontDescription)..{
				OnCommand=function(self)
						self:zoom(fontZoomDescription);
						self:diffusealpha(1);
						self:y(-20);
						self:maxwidth(590);
						self:settext(getCustomProfileGLobalOption("ejudg"));

				end;
			};	

			--opt
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/global/optGlobal 1x2") )..{
				Name="optPos";			
				OnCommand=function(self)
					self:zoom(0.7);
					self:y(4);
					--self:x(-30);
					self:animate(false);
					--self:setstate(0);
				end;
			};

			LoadFont("_TitleXolonium")..{
				OnCommand=function(self)
						self:zoom(0.4);
						self:diffusealpha(1);
						self:y(3);
						self:x(-30);
						self:maxwidth(500);
						self:settext("ON");
				end;
			};	

			LoadFont("_TitleXolonium")..{
				OnCommand=function(self)
						self:zoom(0.4);
						self:diffusealpha(1);
						self:y(3);
						self:x(30);
						self:maxwidth(500);
						self:settext("OFF");
				end;
			};	

			--bottom key

			Def.ActorFrame{
					OnCommand=function(self)
						self:x(-45);
						self:y(34);
					end;
					LoadActor(THEME:GetPathG("","ScreenSelectMusic/keys/kbase"))..{
						Name="keyBase";
						InitCommand=cmd(zoom,0.4;zoomx,0.45);

					};	

					LoadFont("xolonium").. 
					{
						InitCommand=cmd(zoom,0.6);
						OnCommand=function(self)
							self:horizalign("center");
					        self:settext(exJudgKey);

						end;
					};

					LoadFont("_TitleXolonium")..{
						OnCommand=function(self)
								self:zoom(0.35);
								self:diffusealpha(1);
								self:x(20);
								self:y(-1);
								self:horizalign("left")
								self:maxwidth(500);
								self:settext(getCustomProfileGLobalOption("keytext"));
						end;
					};	

			};
	};

	--UCS
	globalActor[#globalActor+1] = Def.ActorFrame{
			Name="ucsOptions";
			OnCommand=function(self)
				self:x(SCREEN_CENTER_X + posOptBoxesNew["ucs"]);

				if showUcsOutsideChannel then
					self:GetChild("optPos"):setstate(0);
					self:GetChild("optPos"):x(-30);
				else
					self:GetChild("optPos"):setstate(1);
					self:GetChild("optPos"):x(30);
				end;

			end;

			updateStatusCommand=function(self)
				local statusOption = false;
				if PREFSMAN:GetPreference('UCSFilter') then
					statusOption = false; 
				else
					statusOption = true;
				end;

				if statusOption then
					self:GetChild("optPos"):setstate(0);
					self:GetChild("optPos"):x(-30);
				else
					self:GetChild("optPos"):setstate(1);
					self:GetChild("optPos"):x(30);
				end;

			end;

			LoadFont(fontTitles)..{
				OnCommand=function(self)
						self:zoom(fontZoomTitle);
						self:diffusealpha(1);
						self:y(-42);
						self:maxwidth(590);
						self:settext("UCS STEPCHARTS");

				end;
			};	

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/global/global_base") )..{				
				OnCommand=function(self)
					self:zoom(localBaseOptionZoom);
					self:zoomy(0.52);
					self:y(-6);
				end;
			};

			LoadFont(fontDescription)..{
				OnCommand=function(self)
						self:zoom(fontZoomDescription);
						self:diffusealpha(1);
						self:y(-20);
						self:maxwidth(590);
						self:settext(getCustomProfileGLobalOption("ucs"));

				end;
			};	

			--opt
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/global/optGlobal 1x2") )..{
				Name="optPos";			
				OnCommand=function(self)
					self:zoom(0.7);
					self:y(4);
					--self:x(-30);
					self:animate(false);
					--self:setstate(0);
				end;
			};

			LoadFont("_TitleXolonium")..{
				OnCommand=function(self)
						self:zoom(0.4);
						self:diffusealpha(1);
						self:y(3);
						self:x(-30);
						self:maxwidth(500);
						self:settext("ON");
				end;
			};	

			LoadFont("_TitleXolonium")..{
				OnCommand=function(self)
						self:zoom(0.4);
						self:diffusealpha(1);
						self:y(3);
						self:x(30);
						self:maxwidth(500);
						self:settext("OFF");
				end;
			};	

			--bottom key

			Def.ActorFrame{
					OnCommand=function(self)
						self:x(-45);
						self:y(34);
					end;
					LoadActor(THEME:GetPathG("","ScreenSelectMusic/keys/kbase"))..{
						Name="keyBase";
						InitCommand=cmd(zoom,0.4;zoomx,0.45);

					};	

					LoadFont("xolonium").. 
					{
						InitCommand=cmd(zoom,0.6);
						OnCommand=function(self)
							self:horizalign("center");
					        self:settext(ucsKey);

						end;
					};

					LoadFont("_TitleXolonium")..{
						OnCommand=function(self)
								self:zoom(0.35);
								self:diffusealpha(1);
								self:x(20);
								self:y(-1);
								self:horizalign("left")
								self:maxwidth(500);
								self:settext(getCustomProfileGLobalOption("keytext"));
						end;
					};	

			};
	};


	--MISSION
	globalActor[#globalActor+1] = Def.ActorFrame{
			Name="missionOptions";
			OnCommand=function(self)
				self:x(SCREEN_CENTER_X + posOptBoxesNew["quest"]);

				if showMissionOutsideChannel then
					self:GetChild("optPos"):setstate(0);
					self:GetChild("optPos"):x(-30);
				else
					self:GetChild("optPos"):setstate(1);
					self:GetChild("optPos"):x(30);
				end;

			end;

			updateStatusCommand=function(self)
				local statusOption = false;
				if PREFSMAN:GetPreference('QuestFilter') then
					statusOption = false; 
				else
					statusOption = true;
				end;

				if statusOption then
					self:GetChild("optPos"):setstate(0);
					self:GetChild("optPos"):x(-30);
				else
					self:GetChild("optPos"):setstate(1);
					self:GetChild("optPos"):x(30);
				end;
			end;

			LoadFont(fontTitles)..{
				OnCommand=function(self)
						self:zoom(fontZoomTitle);
						self:diffusealpha(1);
						self:y(-42);
						self:maxwidth(590);
						self:settext("QUEST/MISSION STEPCHARTS");

				end;
			};	

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/global/global_base") )..{				
				OnCommand=function(self)
					self:zoom(localBaseOptionZoom);
					self:zoomy(0.52);
					self:y(-6);
				end;
			};

			LoadFont(fontDescription)..{
				OnCommand=function(self)
						self:zoom(fontZoomDescription);
						self:diffusealpha(1);
						self:y(-20);
						self:maxwidth(590);
						self:settext(getCustomProfileGLobalOption("mission"));

				end;
			};	

			--opt
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/global/optGlobal 1x2") )..{
				Name="optPos";			
				OnCommand=function(self)
					self:zoom(0.7);
					self:y(4);
					--self:x(-30);
					self:animate(false);
					--self:setstate(0);
				end;
			};

			LoadFont("_TitleXolonium")..{
				OnCommand=function(self)
						self:zoom(0.4);
						self:diffusealpha(1);
						self:y(3);
						self:x(-30);
						self:maxwidth(500);
						self:settext("ON");
				end;
			};	

			LoadFont("_TitleXolonium")..{
				OnCommand=function(self)
						self:zoom(0.4);
						self:diffusealpha(1);
						self:y(3);
						self:x(30);
						self:maxwidth(500);
						self:settext("OFF");
				end;
			};	

			--bottom key

			Def.ActorFrame{
					OnCommand=function(self)
						self:x(-45);
						self:y(34);
					end;
					LoadActor(THEME:GetPathG("","ScreenSelectMusic/keys/kbase"))..{
						Name="keyBase";
						InitCommand=cmd(zoom,0.4;zoomx,0.45);

					};	

					LoadFont("xolonium").. 
					{
						InitCommand=cmd(zoom,0.6);
						OnCommand=function(self)
							self:horizalign("center");
					        self:settext(missionKey);

						end;
					};

					LoadFont("_TitleXolonium")..{
						OnCommand=function(self)
								self:zoom(0.35);
								self:diffusealpha(1);
								self:x(20);
								self:y(-1);
								self:horizalign("left")
								self:maxwidth(500);
								self:settext(getCustomProfileGLobalOption("keytext"));
						end;
					};	

			};
	};


	--TRAIN
	globalActor[#globalActor+1] = Def.ActorFrame{
			Name="trainOptions";
			OnCommand=function(self)
				self:x(SCREEN_CENTER_X + posOptBoxesNew["train"]);

				if showTrainOutsideChannel then
					self:GetChild("optPos"):setstate(0);
					self:GetChild("optPos"):x(-30);
				else
					self:GetChild("optPos"):setstate(1);
					self:GetChild("optPos"):x(30);
				end;
			end;

			updateStatusCommand=function(self)
				local statusOption = false;
				if PREFSMAN:GetPreference('TrainFilter') then
					statusOption = false; 
				else
					statusOption = true;
				end;

				if statusOption then
					self:GetChild("optPos"):setstate(0);
					self:GetChild("optPos"):x(-30);
				else
					self:GetChild("optPos"):setstate(1);
					self:GetChild("optPos"):x(30);
				end;
			end;

			LoadFont(fontTitles)..{
				OnCommand=function(self)
						self:zoom(fontZoomTitle);
						self:diffusealpha(1);
						self:y(-42);
						self:maxwidth(590);
						self:settext("TRAIN STEPCHARTS");

				end;
			};

			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/global/global_base") )..{				
				OnCommand=function(self)
					self:zoom(localBaseOptionZoom);
					self:zoomy(0.52);
					self:y(-6);
				end;
			};

			LoadFont(fontDescription)..{
				OnCommand=function(self)
						self:zoom(fontZoomDescription);
						self:diffusealpha(1);
						self:y(-20);
						self:maxwidth(590);
						self:settext(getCustomProfileGLobalOption("train"));

				end;
			};	

			--opt
			LoadActor( THEME:GetPathG("","ScreenPlayerProfileCustom/global/optGlobal 1x2") )..{
				Name="optPos";			
				OnCommand=function(self)
					self:zoom(0.7);
					self:y(4);
					--self:x(-30);
					self:animate(false);
					--self:setstate(0);
				end;
			};

			LoadFont("_TitleXolonium")..{
				OnCommand=function(self)
						self:zoom(0.4);
						self:diffusealpha(1);
						self:y(3);
						self:x(-30);
						self:maxwidth(500);
						self:settext("ON");
				end;
			};	

			LoadFont("_TitleXolonium")..{
				OnCommand=function(self)
						self:zoom(0.4);
						self:diffusealpha(1);
						self:y(3);
						self:x(30);
						self:maxwidth(500);
						self:settext("OFF");
				end;
			};	

			--bottom key

			Def.ActorFrame{
					OnCommand=function(self)
						self:x(-45);
						self:y(34);
					end;
					LoadActor(THEME:GetPathG("","ScreenSelectMusic/keys/kbase"))..{
						Name="keyBase";
						InitCommand=cmd(zoom,0.4;zoomx,0.45);

					};	

					LoadFont("xolonium").. 
					{
						InitCommand=cmd(zoom,0.6);
						OnCommand=function(self)
							self:horizalign("center");
					        self:settext(trainKey);

						end;
					};

					LoadFont("_TitleXolonium")..{
						OnCommand=function(self)
								self:zoom(0.35);
								self:diffusealpha(1);
								self:x(20);
								self:y(-1);
								self:horizalign("left")
								self:maxwidth(500);
								self:settext(getCustomProfileGLobalOption("keytext"));
						end;
					};	

			};
	};



	return globalActor
end;

t[#t+1] = createGlobalOptions();


return t;