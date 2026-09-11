"Resource/UI/SurvivalModeScoreboard.res"
{
	"TitleBackgroundImage"
	{
		"ControlName"			"ScalableImagePanel"
		"fieldName"				"TitleBackgroundImage"
		"xpos"					"0"
		"ypos"					"0"
		"wide"					"392"
		"tall"					"37"
		"visible"				"1"
		"enabled"				"1"
		"scaleImage"			"1"
		"alpha"					"220"
		"image"					"../vgui/hud/ScalablePanel_bgBlack_outlineRed"
		"zpos"					"-2"
		
		"src_corner_height"		"16"
		"src_corner_width"		"16"
		
		"draw_corner_width"		"8"
		"draw_corner_height" 	"8"	
	}

	"FinalTimeLabel"
	{
		"ControlName"	"Label"
		"fieldName"	"FinalTimeLabel"
		"xpos"	"20"
		"ypos"	"7"
		"wide"	"200"
		"tall"	"24"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"#L4D_SurvivalScoreboard_FinalTime"
		"textAlignment"	"west"
		"font"	"MenuTitle"
		"fgcolor_override"	"White"
	}

	"FinalTimeDigits"
	{
		"ControlName"	"Label"
		"fieldName"	"FinalTimeDigits"
		"xpos"	"224"
		"ypos"	"7"
		"wide"	"150"
		"tall"	"24"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"3:20.00"
		"textAlignment"	"east"
		"font"	"HudNumbers"
		"fgcolor_override"	"White"
	}

	"PlayersColumnLabel"
	{
		"ControlName"	"Label"
		"fieldName"	"PlayersColumnLabel"
		"xpos"	"25"
		"ypos"	"30"
		"wide"	"200"
		"tall"	"30"
		"visible"	"1"
		"labelText"	"#L4D_SurvivalScoreboard_Players"
		"textAlignment"	"west"
		"font"	"MenuSubTitle"
		"fgcolor_override"	"MediumGray"
	}	

	"TimeColumnLabel"
	{
		"ControlName"	"Label"
		"fieldName"	"TimeColumnLabel"
		"xpos"	"85"
		"ypos"	"30"
		"wide"	"125"
		"tall"	"30"
		"visible"	"1"
		"labelText"	"#L4D_SurvivalScoreboard_BestTime"
		"textAlignment"	"east"
		"font"	"MenuSubTitle"
		"fgcolor_override"	"MediumGray"
	}	

	"Survivor1Entry"
	{
		"ControlName"	"CScoreboardEntry"
		"fieldName"	"Survivor1Entry"
		"xpos"	"5"
		"ypos"	"58"
		"wide"	"315"
		"tall"	"20"
		"visible"	"1"
	}	

	"Survivor2Entry"
	{
		"ControlName"	"CScoreboardEntry"
		"fieldName"	"Survivor2Entry"
		"xpos"	"5"
		"ypos"	"81"
		"wide"	"315"
		"tall"	"20"
		"visible"	"1"
	}	

	"Survivor3Entry"
	{
		"ControlName"	"CScoreboardEntry"
		"fieldName"	"Survivor3Entry"
		"xpos"	"5"
		"ypos"	"104"
		"wide"	"315"
		"tall"	"20"
		"visible"	"1"
	}	

	"Survivor4Entry"
	{
		"ControlName"	"CScoreboardEntry"
		"fieldName"	"Survivor4Entry"
		"xpos"	"5"
		"ypos"	"127"
		"wide"	"315"
		"tall"	"20"
		"visible"	"1"
	}	


//-----------------------------------------------------
// Infected Kills 
//-----------------------------------------------------

	"KillsHeader"
	{
		"ControlName"	"Label"
		"fieldName"	"KillsHeader"
		"xpos"	"230"
		"ypos"	"30"
		"wide"	"170"
		"tall"	"24"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"#L4D_SurvivalScoreboard_InfectedKilled"
		"textAlignment"	"west"
		"font"	"PlayerDisplayName"
		"fgcolor_override"	"White"
	}

	"CommonKillsLabel"
	{
		"ControlName"	"Label"
		"fieldName"	"CommonKillsLabel"
		"xpos"	"230"
		"ypos"	"46"
		"wide"	"150"
		"tall"	"20"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"#L4D_SurvivalScoreboard_Common"
		"textAlignment"	"west"
		"font"	"PlayerDisplayNameSmall"
		"fgcolor_override"	"MediumGray"
	}
	
	"CommonKillsDigits"
	{
		"ControlName"	"Label"
		"fieldName"	"CommonKillsDigits"
		"xpos"	"277"
		"ypos"	"46"
		"wide"	"110"
		"tall"	"20"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"245"
		"textAlignment"	"east"
		"font"	"PlayerDisplayNameSmall"
	}

	"HunterKillsLabel"
	{
		"ControlName"	"Label"
		"fieldName"	"HunterKillsLabel"
		"xpos"	"230"
		"ypos"	"58"
		"wide"	"125"
		"tall"	"20"
		"visible"	"1"
		"labelText"	"#L4D_SurvivalScoreboard_Hunters"
		"textAlignment"	"west"
		"font"	"PlayerDisplayNameSmall"
		"fgcolor_override"	"MediumGray"
	}	

	"HunterKillsDigits"
	{
		"ControlName"	"Label"
		"fieldName"	"HunterKillsDigits"
		"xpos"	"262"
		"ypos"	"58"
		"wide"	"125"
		"tall"	"20"
		"visible"	"1"
		"labelText"	"17"
		"textAlignment"	"east"
		"font"	"PlayerDisplayNameSmall"
	}	

	"SmokerKillsLabel"
	{
		"ControlName"	"Label"
		"fieldName"	"SmokerKillsLabel"
		"xpos"	"230"
		"ypos"	"70"
		"wide"	"125"
		"tall"	"20"
		"visible"	"1"
		"labelText"	"#L4D_SurvivalScoreboard_Smokers"
		"textAlignment"	"west"
		"font"	"PlayerDisplayNameSmall"
		"fgcolor_override"	"MediumGray"
	}	

	"SmokerKillsDigits"
	{
		"ControlName"	"Label"
		"fieldName"	"SmokerKillsDigits"
		"xpos"	"262"
		"ypos"	"70"
		"wide"	"125"
		"tall"	"20"
		"visible"	"1"
		"labelText"	"19"
		"textAlignment"	"east"
		"font"	"PlayerDisplayNameSmall"
	}	

	"BoomerKillsLabel"
	{
		"ControlName"	"Label"
		"fieldName"	"BoomerKillsLabel"
		"xpos"	"230"
		"ypos"	"82"
		"wide"	"125"
		"tall"	"20"
		"visible"	"1"
		"labelText"	"#L4D_SurvivalScoreboard_Boomers"
		"textAlignment"	"west"
		"font"	"PlayerDisplayNameSmall"
		"fgcolor_override"	"MediumGray"
	}	

	"BoomerKillsDigits"
	{
		"ControlName"	"Label"
		"fieldName"	"BoomerKillsDigits"
		"xpos"	"262"
		"ypos"	"82"
		"wide"	"125"
		"tall"	"20"
		"visible"	"1"
		"labelText"	"6"
		"textAlignment"	"east"
		"font"	"PlayerDisplayNameSmall"
	}	

	"ChargersKillsLabel"
	{
		"ControlName"	"Label"
		"fieldName"	"ChargerKillsLabel"
		"xpos"	"230"
		"ypos"	"94"
		"wide"	"125"
		"tall"	"20"
		"visible"	"1"
		"labelText"	"#L4D_SurvivalScoreboard_Chargers"
		"textAlignment"	"west"
		"font"	"PlayerDisplayNameSmall"
		"fgcolor_override"	"MediumGray"
	}	

	"ChargerKillsDigits"
	{
		"ControlName"	"Label"
		"fieldName"	"ChargerKillsDigits"
		"xpos"	"262"
		"ypos"	"94"
		"wide"	"125"
		"tall"	"20"
		"visible"	"1"
		"labelText"	"6"
		"textAlignment"	"east"
		"font"	"PlayerDisplayNameSmall"
	}	

	"JockeyKillsLabel"
	{
		"ControlName"	"Label"
		"fieldName"	"JockeyKillsLabel"
		"xpos"	"230"
		"ypos"	"106"
		"wide"	"125"
		"tall"	"20"
		"visible"	"1"
		"labelText"	"#L4D_SurvivalScoreboard_Jockeys"
		"textAlignment"	"west"
		"font"	"PlayerDisplayNameSmall"
		"fgcolor_override"	"MediumGray"
	}	

	"JockeyKillsDigits"
	{
		"ControlName"	"Label"
		"fieldName"	"JockeyKillsDigits"
		"xpos"	"262"
		"ypos"	"106"
		"wide"	"125"
		"tall"	"20"
		"visible"	"1"
		"labelText"	"6"
		"textAlignment"	"east"
		"font"	"PlayerDisplayNameSmall"
	}	

	"SpitterKillsLabel"
	{
		"ControlName"	"Label"
		"fieldName"	"SpitterKillsLabel"
		"xpos"	"230"
		"ypos"	"118"
		"wide"	"125"
		"tall"	"20"
		"visible"	"1"
		"labelText"	"#L4D_SurvivalScoreboard_Spitters"
		"textAlignment"	"west"
		"font"	"PlayerDisplayNameSmall"
		"fgcolor_override"	"MediumGray"
	}	

	"SpitterKillsDigits"
	{
		"ControlName"	"Label"
		"fieldName"	"SpitterKillsDigits"
		"xpos"	"262"
		"ypos"	"118"
		"wide"	"125"
		"tall"	"20"
		"visible"	"1"
		"labelText"	"6"
		"textAlignment"	"east"
		"font"	"PlayerDisplayNameSmall"
	}	

	"TankKillsLabel"
	{
		"ControlName"	"Label"
		"fieldName"	"TankKillsLabel"
		"xpos"	"230"
		"ypos"	"130"
		"wide"	"125"
		"tall"	"20"
		"visible"	"1"
		"labelText"	"#L4D_SurvivalScoreboard_Tanks"
		"textAlignment"	"west"
		"font"	"PlayerDisplayNameSmall"
		"fgcolor_override"	"MediumGray"
	}	

	"TankKillsDigits"
	{
		"ControlName"	"Label"
		"fieldName"	"TankKillsDigits"
		"xpos"	"262"
		"ypos"	"130"
		"wide"	"125"
		"tall"	"20"
		"visible"	"1"
		"labelText"	"3"
		"textAlignment"	"east"
		"font"	"PlayerDisplayNameSmall"
	}	


//-----------------------------------------------------
// Xbox 360
//-----------------------------------------------------
	"GamerCardButton"	[$X360]
	{
		"ControlName"	"Label"
		"fieldName"	"GamerCardButton"
		"xpos"	"15"
		"ypos"	"155"
		"wide"	"24"
		"tall"	"24"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"PaintBackgroundType"	"0"
		"textAlignment"	"center"
		"dulltext"	"0"
		"brighttext"	"1"
		"font"	"GameUIButtons"
		"labelText"	"#GameUI_Icons_A_3DButton"
	}	
	
	"GamerCardLabel"	[$X360]
	{
		"ControlName"	"Label"
		"fieldName"	"GamerCardLabel"
		"xpos"	"40"
		"ypos"	"155"
		"wide"	"300"
		"tall"	"24"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"#L4D_Scoreboard_View_GamerCard"
		"textAlignment"	"west"
		"dulltext"	"0"
		"brighttext"	"0"
		"font"	"DefaultLarge"
	}
}
