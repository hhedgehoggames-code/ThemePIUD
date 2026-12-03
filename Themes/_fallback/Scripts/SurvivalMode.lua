local TextFromSurvival = {
	["EN-1"] =	"Hold center button to open Menu\n\nChoose any level to start playing endless songs.\nYou can choose ?? to start the game with a random level.\nGet {0} Grade or Better to increase difficulty.";

	["1"] = "Manten presionado el centro para abrir el menú\n\nElige cualquier nivel para empezar un camino de\ncanciones sin fin.\nElige ?? si quieres iniciar desde un nivel aleatorio\nConsigue una {0} o más para subir la dificultad.";

	["keeplevel"] = "Consigue una {0} para mantener el nivel";
	["nextlevel"] = "Consigue una {0} o mejor para jugar el siguiente nivel";
	
	["EN-keeplevel"] = "Get {0} Grade or better to keep your actual level";
	["EN-nextlevel"] = "Get {0} Grade or better to play the next difficulty level.";
}


function SurvivalGradeToText(input)
	local grade = {"SSS","SS","S","A","B","C","D","F"}
	return grade[input+1]
end;

function GetSurvivalTextGamePlay(level, grade)
	
	text = ""
	if (level >= 24) then
		text = TextFromSurvival[gLANG() .. "keeplevel"]
		text = text:gsub("{0}", grade)
	else
		text = TextFromSurvival[gLANG() .. "nextlevel"]
		text = text:gsub("{0}", grade)
	end;
	
	return text;
end;

function GetSurvivalTextToPanel(level, grade)
	
	text = ""
	if (level >= 24) then
		text = TextFromSurvival[ gLANG() .. tostring(1) ];
		text = text:gsub("{0}", grade)
	else
		text = TextFromSurvival[ gLANG() .. tostring(2) ];
		text = text:gsub("{0}", level)
		text = text:gsub("{1}", grade)
	end;
	
	return text
end;