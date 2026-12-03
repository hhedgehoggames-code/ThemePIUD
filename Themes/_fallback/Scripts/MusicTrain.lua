-- JNC - all
lastStepTypeTrain = "pump-single";

function SplitKeys(pString, pPattern)
   local Table = {}  -- NOTE: use {n = 0} in Lua-5.0
   local fpat = "(.-)" .. pPattern
   local last_end = 1
   
   
   if pString ~= nil then
	   local pos = pString:find(pPattern, 1)
	   if pos ~= nil then
		   pString = pString:gsub(" , ", ",")
		   pString = pString:gsub(", ", ",")
		   pString = pString:gsub(" ,", ",")
		   
		   local s, e, cap = pString:find(fpat, 1)
		   while s do
			  if s ~= 1 or cap ~= "" then
				table.insert(Table,cap)
			  end
			  last_end = e+1
			  s, e, cap = pString:find(fpat, last_end)
		   end
		   if last_end <= #pString then
			  cap = pString:sub(last_end)
			  table.insert(Table, cap)
		   end
	   else
			table.insert(Table, pString)
	   end;
   end;

   return Table
end

local function METER( a,b )
	return a:GetMeter() < b:GetMeter()
end

local function LabelTypeToMode(ltype)
	if ltype == "LABELTYPE_ANOTHER" then
		return "ANOTHER";
	elseif ltype == "LABELTYPE_UCS" then
		return "UCS";
	elseif ltype == "LABELTYPE_NEW" then
		return "NEW";
	elseif ltype == "LABELTYPE_QUEST" then
		return "QUEST";
	elseif ltype == "LABELTYPE_PRO" then
		return "PRO";
	elseif ltype == "LABELTYPE_INFINITY" then
		return "INFINITY";
	elseif ltype == "LABELTYPE_JUMP" then
		return "JUMP";
	elseif ltype == "LABELTYPE_HIDDEN" then
		return "HIDDEN";
	elseif ltype == "LABELTYPE_TRAIN" then
		return "TRAIN";	
	elseif ltype == "LABELTYPE_NORMAL" then
		return "NORMAL";	
	else
		return "";
	end;
end;


local function StepTypeToMode(stype)
	if stype == "StepsType_Pump_Single" then
		return "pump-single";
	elseif stype == "StepsType_Pump_Double" then
		return "pump-double";
	elseif stype == "StepsType_Pump_Halfdouble" then
		return "pump-half";
	elseif stype == "StepsType_Pump_Single_P" then
		return "pump-single-p";
	elseif stype == "StepsType_Pump_Double_P" then
		return "pump-double-p";
	end;
end;

local function DesCustomLabel(ltype)
	local fxlb = string.upper(ltype);
	if (string.find(fxlb, "QUEST")) then
		return "QUEST";
	elseif (string.find(fxlb, "ANOTHER")) then
		return "ANOTHER";
	elseif (string.find(fxlb, "PRO")) then
		return "PRO";
	elseif (string.find(fxlb, "INFINITY")) then
		return "INFINITY";
	elseif (string.find(fxlb, "JUMP")) then
		return "JUMP";
	elseif (string.find(fxlb, "HIDDEN")) then
		return "HIDDEN";
	elseif (string.find(fxlb, "TRAIN")) then
		return "TRAIN";
	else
		return "";
	end;

end;

-- JNC
local function StepDifficultyToMode(stype)
	return stype:gsub("Difficulty_", "");
end;


-- JNC
function GetTrainInfo(group, song, stype, sdiff, prepare)
	local data={ songs = {},modes = {},diff = {},meter = {} , label = {}};	
	local arrINI = GAMESTATE:GetINITrain();
	if arrINI ~= nil then
		
		local INISTEPS = arrINI[2];
		local INISONGS = arrINI[1];
		
		local songsarr = SplitKeys( INISONGS, ",");
		local stepsarr = SplitKeys( INISTEPS, ",");
		local stepReal = {steptype = {},stepmeter = {}, steplabel = {} };
		local slabel = "";
		local sr;
		
		
		local iLimit = #stepsarr;
		if not prepare then
			if iLimit > 13 then iLimit = 13; end;
		else
			if iLimit > 75 then iLimit = 75; end;
		end;
		
		
		for x=1,iLimit do
			
			local fx = string.upper(stepsarr[x]);	-- defino primero todo porsiacaso
			slabel = ""
			
			local asplit = split(' ', stepsarr[x] );
			if (asplit[2] ~= nil) then	-- Si se encontro el espacio separarlo
				slabel = string.upper(asplit[2]);
				table.insert(stepReal.steplabel, string.upper(asplit[2]));
				fx	= string.upper(asplit[1]);
			else
				table.insert(stepReal.steplabel, "");
			end;
			
			if string.find(fx, "DP") then
				table.insert(stepReal.steptype, "StepsType_Pump_Double_P");
				table.insert(stepReal.stepmeter, fx:sub(3));
			elseif string.find(fx, "SP") then
				table.insert(stepReal.steptype, "StepsType_Pump_Single_P");
				table.insert(stepReal.stepmeter, fx:sub(3));
			elseif string.find(fx, "D") then
				table.insert(stepReal.steptype, "StepsType_Pump_Double");
				table.insert(stepReal.stepmeter, fx:sub(2));
			elseif string.find(fx, "S") then
				table.insert(stepReal.steptype, "StepsType_Pump_Single");
				table.insert(stepReal.stepmeter, fx:sub(2));
			elseif string.find(fx, "H") then
				table.insert(stepReal.steptype, "StepsType_Pump_Halfdouble");
				table.insert(stepReal.stepmeter, fx:sub(2));
			end;
			
			--Trace("NIVEL: " .. fx .. "LABEL : " .. slabel); 
		end;

		local ALLSONGS = SONGMAN:GetAllSongs();
		local found = false;
		for x=1,iLimit do
			found = false;
			local fixsong = songsarr[x];

			for i=1,#ALLSONGS do
				local fixpath = ALLSONGS[i]:GetSongDir();

				fixpath = string.sub(fixpath, 8, fixpath:len() -1);
				

				if fixpath == fixsong  then
					found = true; 
					local st = ALLSONGS[i]:GetAllSteps();
					table.sort(st,METER);
					
					for s=1,#st do
						local sMeter = tostring(st[s]:GetMeter());
						local sDescription = string.upper(st[s]:GetDescription()); 
						local sLabel = LabelTypeToMode(st[s]:GetLabelType());
						

						--Compare Meter and StepType
						if sMeter == stepReal.stepmeter[x] and st[s]:GetStepsType() == stepReal.steptype[x] then
			
							local sStepType = StepTypeToMode(st[s]:GetStepsType());
							local sDifficulty = StepDifficultyToMode(st[s]:GetDifficulty());
							
							if stepReal.steplabel[x] ~= "" then	-- Si hay info extra en el STEPS, pro train,etc
							
								if ( string.len(sLabel) > 0 and string.find(sLabel, stepReal.steplabel[x]) )  then	-- Comparar #LABELTYPE con STEPS
									table.insert(data.songs, fixpath );	
									table.insert(data.modes, sStepType);	
									table.insert(data.diff, sDifficulty);	
									table.insert(data.meter, sMeter);
									table.insert(data.label, stepReal.steplabel[x]);
									break;
								elseif ( string.len(sDescription) > 0 and string.find(sDescription, stepReal.steplabel[x]) )  then	-- Comparar #DESCRIPTION con STEPS
									table.insert(data.songs, fixpath );	
									table.insert(data.modes, sStepType);	
									table.insert(data.diff,  sDifficulty);	
									table.insert(data.meter, sMeter);
									table.insert(data.label, stepReal.steplabel[x]);
									break;
								end;
								
							else	-- Si no hay nada entonces agregar el primero que se encuentre (No pueden haber meters iguales a menos que tengan descript o labeltype)
								table.insert(data.songs, fixpath );	
								table.insert(data.modes, sStepType);	
								table.insert(data.diff, sDifficulty);	
								table.insert(data.meter, sMeter);
								table.insert(data.label, "");
								break;
							end;
							
							
						end;

					end;
				end;
			end;
			
			--if found then
			--	Trace("[MUSICTRAIN] Found:" .. fixsong)
			--else
			--	Trace("[MUSICTRAIN] Can't Find:" .. fixsong)
			--end;
		end;

	end;

	if prepare then
		--Trace("PREPARING");
		GAMESTATE:SetLastTrain(group,song,stype,sdiff);
		for i=1, #data.songs do
			GAMESTATE:SetTrainSong(data.songs[i],data.modes[i],data.diff[i],data.meter[i],data.label[i],i);
		end;
	end;
	
	return data;
	
end;


function GetProgressiveInfo(group, song, stype, sdiff, prepare)
	local data={ songs = {},modes = {},diff = {},meter = {} , label = {}};	
	local arrINI = GAMESTATE:GetProgressiveTrain();
	if arrINI ~= nil then
		
		local INISTEPS = arrINI[2];
		local INISONGS = arrINI[1];
		
		local songsarr = SplitKeys( INISONGS, ",");
		local stepsarr = SplitKeys( INISTEPS, ",");
		local stepReal = {steptype = {},stepmeter = {}, steplabel = {} };
		local slabel = "";
		local sr;
		
		
		local iLimit = #stepsarr;
		if not prepare then
			if iLimit > 13 then iLimit = 13; end;
		else
			if iLimit > 75 then iLimit = 75; end;
		end;
		
		
		for x=1,iLimit do
			
			local fx = string.upper(stepsarr[x]);	-- defino primero todo porsiacaso
			slabel = ""
			
			local asplit = split(' ', stepsarr[x] );
			if (asplit[2] ~= nil) then	-- Si se encontro el espacio separarlo
				slabel = string.upper(asplit[2]);
				table.insert(stepReal.steplabel, string.upper(asplit[2]));
				fx	= string.upper(asplit[1]);
			else
				table.insert(stepReal.steplabel, "");
			end;
			
			if string.find(fx, "DP") then
				table.insert(stepReal.steptype, "StepsType_Pump_Double_P");
				table.insert(stepReal.stepmeter, fx:sub(3));
			elseif string.find(fx, "SP") then
				table.insert(stepReal.steptype, "StepsType_Pump_Single_P");
				table.insert(stepReal.stepmeter, fx:sub(3));
			elseif string.find(fx, "D") then
				table.insert(stepReal.steptype, "StepsType_Pump_Double");
				table.insert(stepReal.stepmeter, fx:sub(2));
			elseif string.find(fx, "S") then
				table.insert(stepReal.steptype, "StepsType_Pump_Single");
				table.insert(stepReal.stepmeter, fx:sub(2));
			elseif string.find(fx, "H") then
				table.insert(stepReal.steptype, "StepsType_Pump_Halfdouble");
				table.insert(stepReal.stepmeter, fx:sub(2));
			end;
			
			--Trace("NIVEL: " .. fx .. "LABEL : " .. slabel); 
		end;

		local ALLSONGS = SONGMAN:GetAllSongs();
		local found = false;
		for x=1,iLimit do
			found = false;
			local fixsong = songsarr[x];

			for i=1,#ALLSONGS do
				local fixpath = ALLSONGS[i]:GetSongDir();

				fixpath = string.sub(fixpath, 8, fixpath:len() -1);
				

				if fixpath == fixsong  then
					found = true; 
					local st = ALLSONGS[i]:GetAllSteps();
					table.sort(st,METER);
					
					for s=1,#st do
						local sMeter = tostring(st[s]:GetMeter());
						local sDescription = string.upper(st[s]:GetDescription()); 
						local sLabel = LabelTypeToMode(st[s]:GetLabelType());
						

						--Compare Meter and StepType
						if sMeter == stepReal.stepmeter[x] and st[s]:GetStepsType() == stepReal.steptype[x] then
			
							local sStepType = StepTypeToMode(st[s]:GetStepsType());
							local sDifficulty = StepDifficultyToMode(st[s]:GetDifficulty());
							
							if stepReal.steplabel[x] ~= "" then	-- Si hay info extra en el STEPS, pro train,etc
							
								if ( string.len(sLabel) > 0 and string.find(sLabel, stepReal.steplabel[x]) )  then	-- Comparar #LABELTYPE con STEPS
									table.insert(data.songs, fixpath );	
									table.insert(data.modes, sStepType);	
									table.insert(data.diff, sDifficulty);	
									table.insert(data.meter, sMeter);
									table.insert(data.label, stepReal.steplabel[x]);
									break;
								elseif ( string.len(sDescription) > 0 and string.find(sDescription, stepReal.steplabel[x]) )  then	-- Comparar #DESCRIPTION con STEPS
									table.insert(data.songs, fixpath );	
									table.insert(data.modes, sStepType);	
									table.insert(data.diff,  sDifficulty);	
									table.insert(data.meter, sMeter);
									table.insert(data.label, stepReal.steplabel[x]);
									break;
								end;
								
							else	-- Si no hay nada entonces agregar el primero que se encuentre (No pueden haber meters iguales a menos que tengan descript o labeltype)
								table.insert(data.songs, fixpath );	
								table.insert(data.modes, sStepType);	
								table.insert(data.diff, sDifficulty);	
								table.insert(data.meter, sMeter);
								table.insert(data.label, "");
								break;
							end;
							
							
						end;

					end;
				end;
			end;
			
			--if found then
			--	Trace("[MUSICTRAIN] Found:" .. fixsong)
			--else
			--	Trace("[MUSICTRAIN] Can't Find:" .. fixsong)
			--end;
		end;

	end;

	if prepare then
		--Trace("PREPARING");
		GAMESTATE:SetLastTrain(group,song,stype,sdiff);
		for i=1, #data.songs do
			GAMESTATE:SetTrainSong(data.songs[i],data.modes[i],data.diff[i],data.meter[i],data.label[i],i);
		end;
	end;
	
	return data;
	
end;