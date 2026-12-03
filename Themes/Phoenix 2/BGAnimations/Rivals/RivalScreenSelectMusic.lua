local t = Def.ActorFrame{};

--::::::: ENV DATA FOR THIS ADDON :D ::::::::--
local function initReplayGhostENV()
	GAMESTATE:Env()["replayGhostENV"] = {
		dataArraySelected = nil,
		selectedId = 0,
		song = nil,
		valid=false,
		replayID=""
	};
end;
initReplayGhostENV();

local function getReplayGhostENV(option)
	if GAMESTATE:Env()["replayGhostENV"][option] == nil then
		return nil;
	end;

	return GAMESTATE:Env()["replayGhostENV"][option];
end;

local function setReplayGhostEnv(option,value)
	GAMESTATE:Env()["replayGhostENV"][option] = value;
end;


--::::::: POS ::::::::--
local playerPosX=0;
local playerPosY=SCREEN_CENTER_Y-5;
local activePlayer=GAMESTATE:GetMasterPlayerNumber();
if activePlayer == PLAYER_1 then
	playerPosX = SCREEN_CENTER_X - 386;
else
	playerPosX = SCREEN_CENTER_X + 385;
end;

--::::::: PARAMS ::::::::--
local vsGhostRankedPage = 1;
local vsGhostRankedActualPage = 1;
local vsGhostRankednumItemsPerPage= 7;

local vsGhostRankedSelectedId = 1;
local vsGhostEntries = {};
local vsGhostNoSongSelected = true;
--
local paramsENV = {
	envPath="rivalReplayPath",
	envName="rivalReplayName",
	envPlayer="rivalReplayPlayer"
};

--::::::: UTILS ::::::::--
local function IsSingle(pn)
	local style = GAMESTATE:GetCurrentStyle(pn)
	return style ~= nil and style:ColumnsPerPlayer() == 5
end

local function GetActivePlayer()
	local humans = GAMESTATE:GetEnabledPlayers()
	if #humans == 0 then return nil end

	local master = activePlayer
	for _, pn in ipairs(humans) do
		if pn == master then return pn end
	end
	return humans[1]
end

local function ProfileRecordReplayID(pn, song, steps)
	if not steps then 
		return "";
	end;

	if not PROFILEMAN:IsPersistentProfile(pn) then 
		return "";
	end;

	local profile = PROFILEMAN:GetProfile(pn);
	if not profile then 
		return "";
	end;

	local list = profile:GetHighScoreListIfExists(song, steps);
	if not list then 
		return "";
	end;

	local scores = list:GetHighScores()
	if not scores or #scores == 0 then 
		return "";
	end;

	return scores[1]:GetReplayID() or "";
end

local function GetReplayStepType(steptype)
	if string.find(steptype, "Pump_Single") then
	    return "SINGLE";
	end;

	if string.find(steptype, "Pump_Double") then
	    return "DOUBLE";
	end

	return "???";

end;

--::::::: FUNCTIONS ::::::::--
local function setENVDATAforReplay()

end;

local function emptyENVDATAforReplay()

end;


local function resetSelectedGhostVsData()
	setReplayGhostEnv("dataArraySelected",nil);
	setReplayGhostEnv("selectedId",0);
	setReplayGhostEnv("song",nil);
	setReplayGhostEnv("valid",false);
	setReplayGhostEnv("replayID","");
end;

local function reloadGhostRankedVsData()
	local pn = GetActivePlayer()
	if not pn then return end

	local song = GAMESTATE:GetCurrentSong()
	if not song then
		vsGhostEntries = {};
		vsGhostNoSongSelected = true;
		return
	end

	vsGhostNoSongSelected = false;
	local steps = GAMESTATE:GetCurrentSteps(pn);
	local ghostForThisSong = REPLAYDB:GetForSteps(song, nil, true, ProfileRecordReplayID(pn, song, steps)) or {};
	table.sort(ghostForThisSong, function(a, b)
	    return a.Meter > b.Meter
	end)
	vsGhostEntries = ghostForThisSong;

	--FILTER:: WE ORDER THE ENTIRE THING HERE
	local lvAvailable = {};
	for i=1,#vsGhostEntries do
		local exists=false;
		for x=1,#lvAvailable do
			if lvAvailable[x] == vsGhostEntries[i]["Meter"] then
				exists=true;
				break;
			end;
		end;
		if exists == false then
			table.insert(lvAvailable,vsGhostEntries[i]["Meter"]);
		end;
	end;

	--now we order the list.
	local finalGhostList = {};
	for i=1,#lvAvailable do
		local tmpList = {};
		for x=1,#vsGhostEntries do		
			if vsGhostEntries[x]["Meter"] == lvAvailable[i] then
				table.insert(tmpList,vsGhostEntries[x]);
			end;
		end;

		table.sort(tmpList, function(a, b)
		    return a.Score > b.Score
		end)

		for x=1,#tmpList do
			table.insert(finalGhostList,tmpList[x]);
		end;
	end;

	vsGhostEntries = finalGhostList;

end;

local function GetEntrysForPageGhostRankedVsData()
	--first, we get all the data and prepare the array with everything sorted.
	local entryArray = {};

	if #vsGhostEntries == 0 then
		return entryArray;
	end;

	--filter by page...
	local pages = math.ceil(#vsGhostEntries / vsGhostRankednumItemsPerPage);
	vsGhostRankedActualPage = math.ceil(vsGhostRankedSelectedId / vsGhostRankednumItemsPerPage);

	local bufferFloor = math.floor(vsGhostRankedSelectedId / vsGhostRankednumItemsPerPage);
	if (vsGhostRankedSelectedId % vsGhostRankednumItemsPerPage) == 0 then
		bufferFloor = bufferFloor - 1;
		if bufferFloor < 0 then
			bufferFloor = 0;
		end;
	end;

	local indexStart = vsGhostRankednumItemsPerPage *  bufferFloor;

	Trace("## Actual Page: "..vsGhostRankedActualPage);
	Trace("## INDEX START: "..indexStart);

	for i=indexStart+1,#vsGhostEntries do
		table.insert(entryArray,vsGhostEntries[i]);
		if #entryArray == 7 then
			Trace("## NUM ENTRIES 7>: "..#entryArray);
			return entryArray;
		end;
	end;

	Trace("## NUM ENTRIES: "..#entryArray);

	return entryArray;
end;


--::::::: ACTOR FRAME ::::::::--
local ghostSelectorActor = Def.ActorFrame{

	OnCommand=function(self)
		self:x(playerPosX);
		self:y(playerPosY);
		self:zoom(0.85);
		self:zoomy(0);
		self:diffusealpha(0);
		--reloadGhostRankedVsData();
		--self:queuecommand("drawSelector");
	end;

	OffCommand=cmd(stoptweening;linear,.2;y,-200;diffusealpha,0);


    OpenGhostRivalModalMessageCommand = function(self, params)
    	reloadGhostRankedVsData();
    	self:queuecommand("drawSelector");
    	self:linear(0.05);
    	self:zoomy(0.85);
    	self:diffusealpha(1);

    	--we need to highlight the option we have selected...
    	local baseCalcItem = (vsGhostRankedActualPage - 1) * vsGhostRankednumItemsPerPage;
    	local itemToMark = vsGhostRankedSelectedId - baseCalcItem;
    	self:GetChild("optionsActor"):GetChild("opt_"..itemToMark):GetChild("selected_option_frame"):visible(true);

    end;

    CloseGhostRivalModalMessageCommand = function(self, params)
    	self:linear(0.05);
    	self:zoomy(0);
    	self:diffusealpha(0);
    	self:playcommand("ResetGhostRivalSelected");
    end;

    SelectGhostRivalModalMessageCommand=function(self,params)
    	
    	if GAMESTATE:Env()["saninetInRoom"] == true then
    		Trace("Player in saninet room -> Ghost unavailable.")
    		return;
    	end;

    	if #vsGhostEntries == 0 then
    		return;
    	end;

    	if getReplayGhostENV("selectedId") ~= 0 then
    		if getReplayGhostENV("selectedId") == vsGhostRankedSelectedId then
    			--remove the selection.
				resetSelectedGhostVsData();
				--call animation to remove selection
				MESSAGEMAN:Broadcast("ResetAndHideVsGhostInfo", {});
				MESSAGEMAN:Broadcast("removeSelectionGhost", {});
				return;
    		end;
    	end;

		setReplayGhostEnv("dataArraySelected",vsGhostEntries[vsGhostRankedSelectedId]);
		setReplayGhostEnv("selectedId",vsGhostRankedSelectedId);
		setReplayGhostEnv("song",GAMESTATE:GetCurrentSong());
		setReplayGhostEnv("valid",true);
		setReplayGhostEnv("replayID",vsGhostEntries[vsGhostRankedSelectedId]["ReplayID"]);

		--[[
		Trace("SELECTED ID -------->"..getReplayGhostENV("selectedId"));
		local dgselected = getReplayGhostENV("dataArraySelected");
		Trace("SELECTED - SONG -------->"..dgselected["SongTitle"]);
		Trace("SELECTED - TYPE -------->"..dgselected["StepsType"]);
		Trace("SELECTED - LV -------->"..dgselected["Meter"]);
		Trace("SELECTED - VS -------->"..dgselected["Name"]);
		Trace("SELECTED - SCORE -------->"..dgselected["Score"]);
		Trace("SELECTED - SongDir -------->"..dgselected["SongDir"]);
		Trace("SELECTED - JUDGE -------->"..dgselected["Judge"]);
		Trace("SELECTED - HASH CHART -------->"..dgselected["ChartHash"]);
		Trace("SELECTED - replayID -------->"..getReplayGhostENV("replayID"));
		
		printInLogParamsData("vs",dgselected);
		]]
		MESSAGEMAN:Broadcast("SelectedVsGhostInfo", {});
		MESSAGEMAN:Broadcast("callDrawSelector", {});

    end;

    MoveGhostRivalModalMessageCommand=function(self,params)
    	--[[
			<- = -1
			-> = 1
    	]]
    	for i=1,vsGhostRankednumItemsPerPage do
    		self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("selected_option_frame"):visible(false);
    	end;

    	if #vsGhostEntries == 0 then
    		return;
    	end;

    	if params.direction < 0 then
    		if (vsGhostRankedSelectedId - 1) == 0 then
    			vsGhostRankedSelectedId = #vsGhostEntries;
    		else
    			vsGhostRankedSelectedId = vsGhostRankedSelectedId - 1;
    		end;
    	end;

    	if params.direction > 0 then
    		if (vsGhostRankedSelectedId + 1) > #vsGhostEntries then
    			vsGhostRankedSelectedId = 1;
    		else
    			vsGhostRankedSelectedId = vsGhostRankedSelectedId + 1;
    		end;
    	end;


		local selectedActualPage = math.ceil(vsGhostRankedSelectedId / vsGhostRankednumItemsPerPage);
		if vsGhostRankedActualPage ~= selectedActualPage then
			Trace("REDRAW -->");
			vsGhostRankedActualPage = selectedActualPage;  	
	    	self:playcommand("drawSelector");
		end;

    	local baseCalcItem = (vsGhostRankedActualPage - 1) * vsGhostRankednumItemsPerPage;
    	local itemToMark = vsGhostRankedSelectedId - baseCalcItem;
    	self:GetChild("optionsActor"):GetChild("opt_"..itemToMark):GetChild("selected_option_frame"):visible(true);

    	--move the bar tip
	    local positionTip = (vsGhostRankedSelectedId - 1) / (#vsGhostEntries - 1)
	    local yTip = -240 + positionTip * 480
    	self:GetChild("listSizeBar"):GetChild("dot"):y(yTip);

    end;

    ResetGhostRivalSelectedCommand=function(self)
    	for i=1,vsGhostRankednumItemsPerPage do
    		self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("selected_option_frame"):visible(false);
    	end;
    end;

	LoadActor(THEME:GetPathG("","ghostRecordsMenu/base_ghostrecord"))..{	
		Name="base_ghost_menu";
		OnCommand=function(self)
			self:zoom(0.95);
		end;
		OffCommand=cmd(stoptweening;linear,.2;diffusealpha,0);
	};

	LoadActor(THEME:GetPathG("","ghostRecordsMenu/base_text_header"))..{	
		Name="base_text_header_menu";
		OnCommand=function(self)
			self:y(-240);
			self:zoom(0.95);
		end;
		OffCommand=cmd(stoptweening;linear,.2;diffusealpha,0);
	};

	LoadActor(THEME:GetPathG("","ghostRecordsMenu/option_base 1x4"))..{	
		Name="opt_base_none";
		OnCommand=function(self)
			self:animate(false);
			self:setstate(0);
			self:y(-180);
		end;

		OffCommand=cmd(stoptweening;linear,.2;diffusealpha,0);
	};


	LoadActor(THEME:GetPathG("","ghostRecordsMenu/unavailable"))..{	
		Name="opt_base_mp_unavailable";
		OnCommand=function(self)
			self:animate(false);
			self:setstate(0);
			self:y(0);
			self:visible(false);
		end;

		OffCommand=cmd(stoptweening;linear,.2;diffusealpha,0);
	};

	Def.ActorFrame{
		Name="listSizeBar";
		OnCommand=function(self)
			self:zoom(0.95);
			self:zoomx(0.75);
			self:y(0);
			if activePlayer == PLAYER_1 then
				self:x(220);
			else
				self:x(-220);
			end;
			
		end;

		LoadActor(THEME:GetPathG("","ghostRecordsMenu/barsize"))..{	
			Name="bar";
			OnCommand=function(self)

			end;
			OffCommand=cmd(stoptweening;linear,.2;diffusealpha,0);
		};

		LoadActor(THEME:GetPathG("","ghostRecordsMenu/dotbar"))..{	
			Name="dot";
			OnCommand=function(self)
				--max -240 :: min 240
				self:y(-240);
			end;
			OffCommand=cmd(stoptweening;linear,.2;diffusealpha,0);
		};
	};

	CurrentSongChangedMessageCommand=function(self)
		self:playcommand("resetData");
		reloadGhostRankedVsData();
		-- self:playcommand("drawSelector");
	end;

	SaninetRoomVsGhostFunctionMessageCommand=function(self)
		resetSelectedGhostVsData();
		MESSAGEMAN:Broadcast("ResetAndHideVsGhostInfo", {});
	end;

	SongChosenMessageCommand=function(self)
		if getReplayGhostENV("song") ~= nil then
	    	if GAMESTATE:GetCurrentSong():GetSongDir() ~= getReplayGhostENV("song"):GetSongDir() then
	    		Trace("Data selected was removed, selected another song!");	    		
	    		resetSelectedGhostVsData();
	    		MESSAGEMAN:Broadcast("ResetAndHideVsGhostInfo", {});
	    	end;
	    else
			resetSelectedGhostVsData();
			--call animation to remove selection
			MESSAGEMAN:Broadcast("ResetAndHideVsGhostInfo", {});
		end;
	end;

	callDrawSelectorMessageCommand=function(self)
		self:queuecommand("drawSelector");		
	end;

	drawSelectorCommand=function(self)
		local entries = GetEntrysForPageGhostRankedVsData();

		self:GetChild("opt_base_mp_unavailable"):visible(false);

		if GAMESTATE:Env()["saninetInRoom"] == true then
			for i=1,vsGhostRankednumItemsPerPage do
				self:GetChild("optionsActor"):GetChild("opt_"..i):visible(false);
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("opt_lv"):settext("");
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("opt_date"):settext("");
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("opt_name"):settext("");
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("opt_score"):settext("");
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("LetterRecord"):setstate(15):visible(false);
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("failLetterRecord"):setstate(15):visible(false);
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("opt_judg"):settext("");
			end;
			self:GetChild("opt_base_mp_unavailable"):visible(true);
			self:GetChild("opt_base_none"):visible(false);
			return;
		end;

		if #entries == 0 then
			for i=1,vsGhostRankednumItemsPerPage do
				self:GetChild("optionsActor"):GetChild("opt_"..i):visible(false);
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("opt_lv"):settext("");
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("opt_date"):settext("");
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("opt_name"):settext("");
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("opt_score"):settext("");
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("LetterRecord"):setstate(15):visible(false);
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("failLetterRecord"):setstate(15):visible(false);
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("opt_judg"):settext("");
			end;

			self:GetChild("opt_base_none"):visible(true);

		else
			self:GetChild("opt_base_none"):visible(false);
			for i=1,vsGhostRankednumItemsPerPage do
				self:GetChild("optionsActor"):GetChild("opt_"..i):visible(false);
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("opt_lv"):settext("");
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("opt_date"):settext("");
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("opt_name"):settext("");
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("opt_score"):settext("");
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("LetterRecord"):setstate(15):visible(false);
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("failLetterRecord"):setstate(15):visible(false);
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("opt_judg"):settext("");
			end;

			for i=1,#entries do
				if entries[i]["IsRecord"] then
					self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("opt_base"):setstate(1);
				else
					self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("opt_base"):setstate(2);
				end;			
				
				local modelv = GetReplayStepType(entries[i]["StepsType"]).." "..entries[i]["Meter"];
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("opt_lv"):settext(modelv);

				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("opt_date"):settext(entries[i]["Date"]);

				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("opt_name"):settext(entries[i]["Name"]);
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("opt_score"):settext(formatNumberWithDots(entries[i]["Score"]));

				local gradeScore = gradeTransformState(entries[i]["Score"]);
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("LetterRecord"):setstate(gradeScore):visible(true);
				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("failLetterRecord"):setstate(gradeScore):visible(false);

				self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("opt_judg"):settext(entries[i]["Judge"]);
				self:GetChild("optionsActor"):GetChild("opt_"..i):visible(true);

				--we check if this is our selection
				if getReplayGhostENV("replayID") == entries[i]["ReplayID"] then
					self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("opt_selected_ghost"):visible(true);
				else
					self:GetChild("optionsActor"):GetChild("opt_"..i):GetChild("opt_selected_ghost"):visible(false);
				end;
			end;

		end;
	end;

	refreshListCommand=function(self)
		reloadGhostRankedVsData();
	end;

	resetDataCommand=function(self)
		vsGhostRankedPage = 1;
		vsGhostRankedActualPage = 1;
		vsGhostRankedSelectedId = 1;
		vsGhostNoSongSelected = false;
		vsGhostEntries = {};
	end;
};

local optionsActors = Def.ActorFrame{
	Name="optionsActor";
};


local marginOpt = 66;
local initYOpt = -195;

local gradeSpriteEvSkin = GetGradeSpriteFromEvaluationSkin(false,activePlayer);
local gradeFailSpriteEvSkin = GetGradeSpriteFromEvaluationSkin(true,activePlayer);

for i=1,7 do
	optionsActors[#optionsActors+1] = Def.ActorFrame{
		Name="opt_"..i;
		OnCommand=function(self)
			self:y(initYOpt + (marginOpt * (i-1) ));
			self:zoom(1);
			self:x(3);
			self:visible(false);
		end;

		LoadActor(THEME:GetPathG("","ghostRecordsMenu/option_base 1x4"))..{	
			Name="opt_base";
			OnCommand=function(self)
				self:animate(false);
			end;

			OffCommand=cmd(stoptweening;linear,.2;diffusealpha,0);
		};

		LoadActor(THEME:GetPathG("","ghostRecordsMenu/option_name_base"))..{	
			Name="opt_base_name";
			OnCommand=function(self)
				self:y(13);
				self:x(-123);
				self:zoom(0.95);
				self:zoomx(1.05);
			end;

			OffCommand=cmd(stoptweening;linear,.2;diffusealpha,0);
		};

		LoadActor(THEME:GetPathG("","ghostRecordsMenu/option_judg_base"))..{	
			Name="opt_base_name";
			OnCommand=function(self)
				self:y(13);
				self:x(165);
				self:zoom(1);
				self:zoomx(1.2);
			end;

			OffCommand=cmd(stoptweening;linear,.2;diffusealpha,0);
		};


		Def.Quad {
			Name="lvBackColor";
			InitCommand=cmd(x,-130;y,-16;zoomto,120,19;fadeleft,0.08;faderight,0.08;diffuse,1,0,0,.65;blend,"BlendMode_Add");

		};

		LoadActor(THEME:GetPathG("","ghostRecordsMenu/option_selected"))..{	
			Name="opt_selected_ghost";
			OnCommand=function(self)
				self:y(13);
				self:visible(false);
			end;
			removeSelectionGhostMessageCommand=function(self)
				self:visible(false);
			end;
			OffCommand=cmd(stoptweening;linear,.2;diffusealpha,0);
		};

		--SELECTED SPRITE
		Def.ActorFrame{
			Name="selected_option_frame";
			OnCommand=function(self)
				self:visible(false);
			end;

			LoadActor(THEME:GetPathG("","ghostRecordsMenu/arrow"))..{	
				Name="opt_selected_arrow";
				OnCommand=function(self)
					self:y(13);
					self:x(200);
					self:blend("BlendMode_Add");
					self:zoom(0.3);
				end;
				OffCommand=cmd(stoptweening;linear,.2;diffusealpha,0);
			};
			LoadActor(THEME:GetPathG("","ghostRecordsMenu/arrow"))..{	
				Name="opt_selected_arrow";
				OnCommand=function(self)
					self:y(13);
					self:x(-200);
					self:rotationy(180);
					self:blend("BlendMode_Add");
					self:zoom(0.3);
				end;
				OffCommand=cmd(stoptweening;linear,.2;diffusealpha,0);
			};


			LoadActor(THEME:GetPathG("","ghostRecordsMenu/option_selected"))..{	
				Name="opt_selected";
				OnCommand=function(self)
					self:y(13);
					self:diffusealpha(0.5);
				end;

				OffCommand=cmd(stoptweening;linear,.2;diffusealpha,0);
			};
		};




		LoadFont("xolonium")..{	
				Name="opt_lv";
				OnCommand=cmd(queuecommand,"SetPos");
				SetPosCommand=function(self)
					self:horizalign("center");
					self:maxwidth(180);
					self:zoom(0.86);
					self:y(-17);
					self:x(-130);
				end;
				FinalizedMessageCommand=cmd(finishtweening;visible,false);
		};	

		LoadFont("xolonium")..{	
				Name="opt_date";
				OnCommand=cmd(queuecommand,"SetPos");
				SetPosCommand=function(self)
					self:horizalign("center");
					self:maxwidth(200);
					self:zoom(0.82);
					self:y(-17);
					self:x(30);
				end;
				FinalizedMessageCommand=cmd(finishtweening;visible,false);
		};	

		--*******************************--

		LoadFont("_TitleXolonium")..{	
				Name="opt_name";
				OnCommand=cmd(queuecommand,"SetPos");
				SetPosCommand=function(self)
					self:horizalign("center");
					self:maxwidth(180);
					self:zoom(0.6);
					self:y(12);
					self:x(-123);
				end;
				FinalizedMessageCommand=cmd(finishtweening;visible,false);
		};	

		LoadFont("_TitleXolonium")..{	
				Name="opt_score";
				OnCommand=cmd(queuecommand,"SetPos");
				SetPosCommand=function(self)
					self:horizalign("center");
					self:maxwidth(200);
					self:zoom(0.6);
					self:y(12);
					self:x(5);
				end;
				FinalizedMessageCommand=cmd(finishtweening;visible,false);
		};	


		--LoadActor(THEME:GetPathG("","ScreenEvaluation/pass_res"))..{
		LoadActor(gradeSpriteEvSkin)..{
			Name="LetterRecord";
			OnCommand=cmd(visible,false;animate,false;setstate,0;queuecommand,"SetLetter");
			SetLetterCommand=function(self)
				self:y(12);
				self:x(105);					
				self:zoom(0.16);
			end;
			FinalizedMessageCommand=cmd(finishtweening;visible,false);
		};

		--LoadActor(THEME:GetPathG("","ScreenEvaluation/fail_pass_res"))..{
		LoadActor(gradeFailSpriteEvSkin)..{
			Name="failLetterRecord";
			OnCommand=cmd(visible,false;animate,false;setstate,0;queuecommand,"SetLetter");
			SetLetterCommand=function(self)
				self:y(12);
				self:x(105);					
				self:zoom(0.16);
			end;
			FinalizedMessageCommand=cmd(finishtweening;visible,false);
		};	


		LoadFont("_TitleXolonium")..{	
				Name="opt_judg";
				OnCommand=cmd(queuecommand,"SetPos");
				SetPosCommand=function(self)
					self:horizalign("center");
					self:maxwidth(200);
					self:settext("");
					self:zoom(0.62);
					self:y(12);
					self:x(165);
				end;
				FinalizedMessageCommand=cmd(finishtweening;visible,false);
		};	


	};
end;

ghostSelectorActor[#ghostSelectorActor+1] = optionsActors;

t[#t+1] = ghostSelectorActor;

--::::::: VS INFO :::::::--

local vsSelectedActor = Def.ActorFrame{
	OnCommand=function(self)
		if activePlayer == PLAYER_1 then
			playerPosX = SCREEN_CENTER_X + 360;
		else
			playerPosX = SCREEN_CENTER_X - 360;
		end;

		self:x(playerPosX);

		self:y(SCREEN_CENTER_Y-20);
		self:zoom(1);
		self:visible(false);
	end;

	OffCommand=function(self)
		self:stoptweening();
		self:diffusealpha(1);
		self:linear(0.025);
		self:diffusealpha(0);
	end;

	SelectChannelMessageCommand=function(self)
		self:stoptweening();
		self:linear(0.025);
		self:diffusealpha(0);
	end;

	ChannelChosenMessageCommand=function(self)
		self:stoptweening();
		self:linear(0.25);
		self:diffusealpha(1);
	end;

	HideActorVsSelectorMessageCommand=function(self)
		self:stoptweening();
		self:linear(0.025);
		self:diffusealpha(0);
	end;
	ShowActorVsSelectorMessageCommand=function(self)
		self:stoptweening();
		self:linear(0.25);
		self:diffusealpha(1);
	end;

	SelectedVsGhostInfoMessageCommand=function(self,params)

		local sgvsData = getReplayGhostENV("dataArraySelected");

		self:GetChild("nom_vs_player"):settext(sgvsData["Name"]);
		self:GetChild("song_date"):settext(sgvsData["Date"]);
		self:GetChild("song_name"):settext(sgvsData["SongTitle"]);
		local modelv = GetReplayStepType(sgvsData["StepsType"]).." "..sgvsData["Meter"];
		self:GetChild("song_lv"):settext(modelv);
		self:GetChild("song_judg"):settext(sgvsData["Judge"]);

		self:GetChild("song_score"):settext(formatNumberWithDots(sgvsData["Score"]));

		local gradeScore = gradeTransformState(sgvsData["Score"]);
		self:GetChild("LetterRecord"):setstate(gradeScore);
		self:GetChild("LetterRecord"):visible(true);
		--
		--self:GetChild("failLetterRecord"):setstate(15);

        if getReplayGhostENV("song") then		        	
        	local sBanner = getReplayGhostENV("song"):GetBannerPath();

        	if sBanner == nil then
        		self:GetChild("bannerVsGhostSong"):LoadFromCachedBanner( THEME:GetPathG("Common", "nopreview") );
        	else
				if FILEMAN:DoesFileExist( sBanner ) then
					self:GetChild("bannerVsGhostSong"):LoadFromCachedBanner( sBanner );
				else
					self:GetChild("bannerVsGhostSong"):LoadFromCachedBanner( THEME:GetPathG("Common", "nopreview") );
				end;
        	end;
        else
            self:GetChild("bannerVsGhostSong"):LoadFromCachedBanner( THEME:GetPathG("Common", "nopreview") );
        end

        self:queuecommand("ShowVsGhostInfo");

	end;

	ResetAndHideVsGhostInfoMessageCommand=function(self,params)
		self:GetChild("nom_vs_player"):settext("");
		self:GetChild("song_date"):settext("");
		self:GetChild("song_name"):settext("");
		self:GetChild("song_lv"):settext("");
		self:GetChild("song_judg"):settext("");
		self:GetChild("song_score"):settext("");
		self:GetChild("LetterRecord"):setstate(15);
		self:GetChild("LetterRecord"):visible(false);
		self:GetChild("failLetterRecord"):setstate(15);
		self:GetChild("failLetterRecord"):visible(false);
		self:GetChild("bannerVsGhostSong"):LoadFromCachedBanner( THEME:GetPathG("Common", "nopreview") );
		self:queuecommand("HideVsGhostInfo");
	end;

	ChangeStepsMessageCommand=function(self,params)
		if params.Player == activePlayer then
			--we check if the chart is the same, if it's not, we show the warning and make the selection
			--invalid, if the player select the same chart, we hidde that info.
			--[[
			if getReplayGhostENV("dataArraySelected") ~= nil then
				local replayData = getReplayGhostENV("dataArraySelected");
				local hashChart =  GAMESTATE:GetCurrentSteps(activePlayer):GetHashForOnline();
				if replayData["ChartHash"] == hashChart then
					self:GetChild("notavailable"):visible(false);
					setReplayGhostEnv("valid",true);
				else
					Trace("nil");
					self:GetChild("notavailable"):visible(true);
					setReplayGhostEnv("valid",false);
				end;
			end;
			]]

			self:queuecommand("validateChartSelected");
		end;
	end;

	SongChosenMessageCommand=function(self)
		self:queuecommand("validateChartSelected");
	end;

	validateChartSelectedCommand=function(self)

		local selectionState = SCREENMAN:GetTopScreen():GetSelectionState();
		if selectionState ~= "SelectingSteps" then
			self:GetChild("notavailable"):visible(false);
			self:GetChild("msgLevel"):visible(false);
			return;
		end;

		if getReplayGhostENV("dataArraySelected") ~= nil then
			local replayData = getReplayGhostENV("dataArraySelected");
			local hashChart =  GAMESTATE:GetCurrentSteps(activePlayer):GetHashForOnline();
			local stepType = GAMESTATE:GetCurrentSteps(activePlayer):GetStepsType();

			--we check if this is something else than single
			if stepType == "StepsType_Pump_Single" or stepType == "StepsType_Pump_Single" then

				self:GetChild("notavailable"):visible(false);
				
				if replayData["ChartHash"] == hashChart then
					self:GetChild("msgLevel"):visible(false);
					setReplayGhostEnv("valid",true);
				else
					self:GetChild("msgLevel"):visible(true);
					setReplayGhostEnv("valid",false);
				end;

			else
				self:GetChild("notavailable"):visible(true);
				self:GetChild("msgLevel"):visible(false);
			end;

		end;
	end;

	SongUnchosenMessageCommand=function(self)
		self:GetChild("notavailable"):visible(false);
		self:GetChild("msgLevel"):visible(false);
	end;

	HideVsGhostInfoCommand=function(self,params)
		self:stoptweening();
		self:visible(false);
	end;

	ShowVsGhostInfoCommand=function(self,params)
		self:stoptweening();
		self:visible(true);
		self:diffusealpha(0);
		self:linear(0.1);
		self:diffusealpha(1);
		self:queuecommand("validateChartSelected");
	end;


	LoadActor(THEME:GetPathG("","ghostRecordsMenu/vs/vs_base"))..{	
		Name="vsbase";
		OnCommand=function(self)
		end;

		OffCommand=cmd(stoptweening;linear,.2;diffusealpha,0);
	};

	LoadActor(THEME:GetPathG("","ghostRecordsMenu/vs/vs_text"))..{	
		Name="vstext";
		OnCommand=function(self)
			self:y(-35);
			self:x(-180);
		end;

		OffCommand=cmd(stoptweening;linear,.2;diffusealpha,0);
	};


	LoadFont("_TitleXolonium")..{	
			Name="nom_vs_player";
			OnCommand=cmd(queuecommand,"SetPos");
			SetPosCommand=function(self)
				self:horizalign("left");
				self:maxwidth(200);
				self:zoom(0.62);
				self:y(-38);
				self:x(-150);
			end;
			FinalizedMessageCommand=cmd(finishtweening;visible,false);
	};	

	LoadFont("_karnivore lite white 20px")..{	
			Name="song_date";
			OnCommand=cmd(queuecommand,"SetPos");
			SetPosCommand=function(self)
				self:horizalign("right");
				self:maxwidth(300);
				self:zoom(0.8);
				self:y(-31);
				self:x(204);
			end;
			FinalizedMessageCommand=cmd(finishtweening;visible,false);
	};	

	LoadFont("_TitleXolonium")..{	
			Name="song_name";
			OnCommand=cmd(queuecommand,"SetPos");
			SetPosCommand=function(self)
				self:horizalign("left");
				self:maxwidth(280);
				self:zoom(0.62);
				self:y(0);
				self:x(-110);
			end;
			FinalizedMessageCommand=cmd(finishtweening;visible,false);
	};	


	--
	Def.Quad {		Name="bBack2";
		InitCommand=cmd(zoomto,129,21;diffuse,color("#FF0000");shadowlength,3;y,26;x,-46;diffusealpha,0.6);
	};

	LoadFont("_TitleXolonium")..{	
			Name="song_lv";
			OnCommand=cmd(queuecommand,"SetPos");
			SetPosCommand=function(self)
				self:horizalign("left");
				self:maxwidth(200);
				self:zoom(0.62);
				self:y(25);
				self:x(-108);
			end;
			FinalizedMessageCommand=cmd(finishtweening;visible,false);
	};	


	--
	Def.Quad {		Name="bBack2";
		InitCommand=cmd(zoomto,38,21;diffuse,color("#6c6c6c");shadowlength,3;y,26;x,44;diffusealpha,0.6);
	};

	LoadFont("_TitleXolonium")..{	
			Name="song_judg";
			OnCommand=cmd(queuecommand,"SetPos");
			SetPosCommand=function(self)
				self:horizalign("left");
				self:maxwidth(200);
				self:zoom(0.62);
				self:y(25);
				self:x(28);
			end;
			FinalizedMessageCommand=cmd(finishtweening;visible,false);
	};	

	LoadFont("_TitleXolonium")..{	
			Name="song_score";
			OnCommand=cmd(queuecommand,"SetPos");
			SetPosCommand=function(self)
				self:horizalign("center");
				self:maxwidth(200);
				self:zoom(0.62);
				self:y(30);
				self:x(131);
			end;
			FinalizedMessageCommand=cmd(finishtweening;visible,false);
	};	


		--LoadActor(THEME:GetPathG("","ScreenEvaluation/pass_res"))..{
		LoadActor(gradeSpriteEvSkin)..{
			Name="LetterRecord";
			OnCommand=cmd(visible,true;animate,false;setstate,0;queuecommand,"SetLetter");
			SetLetterCommand=function(self)
				self:y(4);
				self:x(132);					
				self:zoom(0.2);
			end;
			FinalizedMessageCommand=cmd(finishtweening;visible,false);
		};

		--LoadActor(THEME:GetPathG("","ScreenEvaluation/fail_pass_res"))..{
		LoadActor(gradeFailSpriteEvSkin)..{
			Name="failLetterRecord";
			OnCommand=cmd(visible,false;animate,false;setstate,0;queuecommand,"SetLetter");
			SetLetterCommand=function(self)
				self:y(4);
				self:x(132);					
				self:zoom(0.2);
			end;
			FinalizedMessageCommand=cmd(finishtweening;visible,false);
		};	

		Def.Banner {	
			Name="bannerVsGhostSong";
			InitCommand=cmd(scaletoclipped,72,50;xy,-157,13;);
			OnCommand=function(self)
				self:LoadFromCachedBanner( THEME:GetPathG("Common", "nopreview") );
			end;
		};


		LoadActor(THEME:GetPathG("","ghostRecordsMenu/vs/notavailable"))..{	
			Name="notavailable";
			OnCommand=function(self)
				self:y(14);
				self:visible(false);
				self:zoom(1);
			end;

			OffCommand=cmd(stoptweening;linear,.2;diffusealpha,0);
		};

		LoadActor(THEME:GetPathG("","ghostRecordsMenu/vs/msgLevel"))..{	
			Name="msgLevel";
			OnCommand=function(self)
				self:y(-5);
				self:visible(false);
				self:zoom(1);
			end;

			OffCommand=cmd(stoptweening;linear,.2;diffusealpha,0);
		};

};

t[#t+1] = vsSelectedActor;
--:::::::::::::::::::::::--

return t;