"Resource/UI/ScoreBoard.res"
{
	"scores"
	{
		"ControlName"	"CClientScoreBoardDialog"
		"fieldName"	"scores"
		"xpos"	"0"
		"ypos"	"42"
		"wide"	"f0"
		"tall"	"480"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"0"
		"enabled"	"1"
		"tabPosition"	"0"
		"scoreboard_position"	"north-west"
		infected_avatar_size	"20"
		infected_name_width	"80"
		infected_status_width	"24"
		infected_score_width	"24"
		infected_death_width	"24"
		infected_ping_width	"24"
	}

	"BackgroundImage" [$X360]
	{
		"ControlName"	"Panel"
		"fieldName"	"BackgroundImage"
		"xpos"	"0"
		"ypos"	"0"
		"zpos"	"0"
		"wide"	"400" [$ENGLISH]
		"wide"	"515" [!$ENGLISH]
		"tall"	"480"
		"visible"	"1"
		"enabled"	"1"
		"bgcolor_override"	"0 0 0 230"
	}
	
	"BackgroundImage" [$WIN32]
	{
		"ControlName"	"Panel"
		"fieldName"	"BackgroundImage"
		"xpos"	"0"
		"ypos"	"0"
		"zpos"	"0"
		"wide"	"284" [$ENGLISH]
		"wide"	"284" [!$ENGLISH]
		"tall"	"480"
		"visible"	"1"
		"enabled"	"1"
		"bgcolor_override"	"0 0 0 230"
	}

	"ServerName"
	{
		"ControlName"	"Label"
		"fieldName"	"ServerName"
		"xpos"	"15"
		"ypos"	"10"
		"wide"	"264"
		"tall"	"16"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"0"
		"enabled"	"1"
		"labelText"	""
		"textAlignment"	"west"
		"dulltext"	"0"
		"brighttext"	"1"
		"font"	"OuttroStatsCrawlUnderline"
		"fgcolor_override" "White"
	}
	
	"MissionTitle"
	{
		"ControlName"	"Label"
		"fieldName"	"MissionTitle"
		"xpos"	"15" [$WIN32]
		"ypos"	"10" [$WIN32]
		"xpos"	"60" [$X360]
		"ypos"	"23" [$X360]
		"wide"	"252" [$ENGLISH]
		"wide"	"252" [!$ENGLISH]
		"tall"	"32"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	""
		"textAlignment"	"north-west"
		"dulltext"	"0"
		"brighttext"	"1"
		"font"	"OuttroStatsCrawl"
		"fgcolor_override" "White"
		"wrap"	"1"
	}
	
	"MissionObjective"
	{
		"ControlName"	"Label"
		"fieldName"	"MissionObjective"
		"xpos"	"15" [$WIN32]
		"ypos"	"27" [$WIN32]
		"xpos"	"60" [$X360]
		"ypos"	"58" [$X360]
		"wide"	"264"
		"tall"	"16"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	""
		"textAlignment"	"west"
		"dulltext"	"0"
		"brighttext"	"1"
		"font"	"Default"
		"fgcolor_override" "MediumGray"
		"wrap"	"1"
		"usetitlesafe"	"1" [$WIN32]
	}

	"ImgGoldMedal"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"ImgGoldMedal"
		"xpos"	"60" [$X360]
		"xpos"	"20" [$WIN32]
		"ypos"	"85" [$X360]
		"ypos"	"55" [$WIN32]
		"zpos"	"2"
		"wide"	"16"
		"tall"	"16"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"image"	"hud/survival_medal_gold"
		"scaleImage"	"1"
	}
	
	"LblGoldMedalTime"
	{
		"ControlName"	"Label"
		"fieldName"	"LblGoldMedalTime"
		"xpos"	"37" [$WIN32]
		"xpos"	"95" [$X360]
		"ypos"	"85" [$X360]
		"ypos"	"55" [$WIN32]
		"wide"	"40"
		"tall"	"16"
		"zpos"	"2"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1" 
		"enabled"	"1"
		"tabPosition"	"0"
		"labelText"	"0:00"
		"textAlignment"	"west"
		"Font"	"DefaultMedium"
	}
	
	"ImgSilverMedal"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"ImgSilverMedal"
		"xpos"	"60" [$X360]
		"xpos"	"20" [$WIN32]
		"ypos"	"100" [$X360]
		"ypos"	"67" [$WIN32]
		"zpos"	"2"
		"wide"	"16"
		"tall"	"16"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"image"	"hud/survival_medal_silver"
		"scaleImage"	"1"
	}
	
	"LblSilverMedalTime"
	{
		"ControlName"	"Label"
		"fieldName"	"LblSilverMedalTime"
		"xpos"	"37" [$WIN32]
		"xpos"	"95" [$X360]
		"ypos"	"100" [$X360]
		"ypos"	"67" [$WIN32]
		"wide"	"40"
		"tall"	"16"
		"zpos"	"2"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1" 
		"enabled"	"1"
		"tabPosition"	"0"
		"labelText"	"0:00"
		"textAlignment"	"west"
		"Font"	"DefaultMedium"
	}
	
	"ImgBronzeMedal"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"ImgBronzeMedal"
		"xpos"	"60" [$X360]
		"xpos"	"20" [$WIN32]
		"ypos"	"115" [$X360]
		"ypos"	"79" [$WIN32]
		"zpos"	"2"
		"wide"	"16"
		"tall"	"16"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"image"	"hud/survival_medal_bronze"
		"scaleImage"	"1"
	}
	
	"LblBronzeMedalTime"
	{
		"ControlName"	"Label"
		"fieldName"	"LblBronzeMedalTime"
		"xpos"	"37" [$WIN32]
		"xpos"	"95" [$X360]
		"ypos"	"115" [$X360]
		"ypos"	"79" [$WIN32]
		"wide"	"40"
		"tall"	"16"
		"zpos"	"2"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1" 
		"enabled"	"1"
		"tabPosition"	"0"
		"labelText"	"0:00"
		"textAlignment"	"west"
		"Font"	"DefaultMedium"
	}

	"ImgLevelLargeImage"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"ImgLevelLargeImage"
		"xpos"	"76" [$WIN32]
		"ypos"	"43" [$WIN32]
		"wide"	"130" [$WIN32]
		"tall"	"65" [$WIN32]
		"xpos"	"152" [$X360]
		"ypos"	"70" [$X360]
		"wide"	"150" [$X360]
		"tall"	"75" [$X360]
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"image"	"maps/any"
		"scaleImage"	"1"
	}
	
	"ImgLevelLargeImageFrame"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"ImgLevelLargeImageFrame"
		"xpos"	"72" [$WIN32]
		"ypos"	"38" [$WIN32]
		"wide"	"162" [$WIN32]
		"tall"	"76" [$WIN32]
		"xpos"	"145" [$X360]
		"ypos"	"62" [$X360]
		"wide"	"184" [$X360]
		"tall"	"90" [$X360]
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"image"	"campaignFrame"
		"scaleImage"	"1"
	}		

	"Map1"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"Map1"
		"xpos"	"17"
		"ypos"	"c-169"
		"wide"	"48"
		"tall"	"24"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"PaintBackgroundType"	"0"
		"fillcolor_override"	"DarkGray"
		"usetitlesafe"	"1"
	}

	"Map2"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"Map2"
		"xpos"	"67"
		"ypos"	"c-169"
		"wide"	"48"
		"tall"	"24"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"PaintBackgroundType"	"0"
		"fillcolor_override"	"DarkGray"
		"usetitlesafe"	"1"
	}

	"Map3"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"Map3"
		"xpos"	"117"
		"ypos"	"c-169"
		"wide"	"48"
		"tall"	"24"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"PaintBackgroundType"	"0"
		"fillcolor_override"	"DarkGray"
		"usetitlesafe"	"1"
	}

	"Map4"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"Map4"
		"xpos"	"167"
		"ypos"	"c-169"
		"wide"	"48"
		"tall"	"24"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"PaintBackgroundType"	"0"
		"fillcolor_override"	"DarkGray"
		"usetitlesafe"	"1"
	}

	"Map5"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"Map5"
		"xpos"	"217"
		"ypos"	"c-169"
		"wide"	"48"
		"tall"	"24"
		"autoResize"	"0"
		"pinCorner"	"0"	
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"PaintBackgroundType"	"0"
		"fillcolor_override"	"DarkGray"
		"usetitlesafe"	"1"
	}

	"CurrentMap"
	{
		"ControlName"	"Label"
		"fieldName"	"CurrentMap"
		"xpos"	"0"
		"ypos"	"95"
		"wide"	"64"
		"tall"	"12"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"0"
		"enabled"	"1"
		"tabPosition"	"0"
		"PaintBackgroundType"	"0"
		"textAlignment"	"center"
		"dulltext"	"0"
		"brighttext"	"1"
		"font"	"DefaultMedium"
		"labelText"	"#L4D_Scoreboard_Current_Map"
		"centerwrap"	"1"
	}
	
	"CurrentMapArrow"
	{
		"ControlName"	"Label"
		"fieldName"	"CurrentMapArrow"
		"xpos"	"0"
		"ypos"	"89"
		"wide"	"48"
		"tall"	"10"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"0"
		"enabled"	"1"
		"tabPosition"	"0"
		"PaintBackgroundType"	"0"
		"textAlignment"	"center"
		"dulltext"	"0"
		"brighttext"	"1"
		"font"	"GameUIButtons"
		"labelText"	"r"
	}

	"OpponentMap"
	{
		"ControlName"	"Label"
		"fieldName"	"OpponentMap"
		"xpos"	"368"
		"ypos"	"60"
		"wide"	"60"
		"tall"	"0"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"0"
		"enabled"	"1"
		"tabPosition"	"0"
		"PaintBackgroundType"	"0"
		"textAlignment"	"center"
		"dulltext"	"0"
		"brighttext"	"1"
		"font"	"DefaultDropShadow"
		"labelText"	"#L4D_Scoreboard_Opponent_Map"
		"centerwrap"	"1"
	}
	
	"RescueMap"
	{
		"ControlName"	"Label"
		"fieldName"	"RescueMap"
		"xpos"	"0"
		"ypos"	"95"
		"wide"	"64"
		"tall"	"12"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"0"
		"enabled"	"1"
		"tabPosition"	"0"
		"PaintBackgroundType"	"0"
		"textAlignment"	"center"
		"dulltext"	"0"
		"brighttext"	"1"
		"font"	"DefaultMedium"
		"labelText"	"#L4D_Scoreboard_Rescue_Map"
	}
	
	"RescueMapArrow"
	{
		"ControlName"	"Label"
		"fieldName"	"RescueMapArrow"
		"xpos"	"0"
		"ypos"	"89"
		"wide"	"48"
		"tall"	"10"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"0"
		"enabled"	"1"
		"tabPosition"	"0"
		"PaintBackgroundType"	"0"
		"textAlignment"	"center"
		"dulltext"	"0"
		"brighttext"	"1"
		"font"	"GameUIButtons"
		"labelText"	"r"
		"fgcolor_override" "White"
	}

	"SurvivorBackground"
	{
		"ControlName"	"ScalableImagePanel"
		"fieldName"	"SurvivorBackground"
		"xpos"	"12"
		"ypos"	"c-120"
		"wide"	"260"
		"tall"	"120"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"	
		"image"	"../vgui/hud/ScalablePanel_bgBlack"
		"zpos"	"-2"
		"src_corner_height"	"16"
		"src_corner_width"	"16"
		"draw_corner_width"	"8"
		"draw_corner_height" 	"8"	
		"usetitlesafe"	"1"
	}	

	"Survivor1"
	{
		"ControlName"	"DontAutoCreate"
		"fieldName"	"Survivor1"
 		"xpos"	"16"
 		"ypos"	"c-115"
 		"zpos"	"1"
 		"wide"	"252"
 		"tall"	"26"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"autoresize"	"0"
		"usetitlesafe"	"1"
	}

	"Survivor2"
	{
		"ControlName"	"DontAutoCreate"
		"fieldName"	"Survivor2"
		"xpos"	"16"
		"ypos"	"c-87"
		"zpos"	"1"
 		"wide"	"252"
 		"tall"	"26"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"autoresize"	"0"
		"usetitlesafe"	"1"
	}

	"Survivor3"
	{
		"ControlName"	"DontAutoCreate"
		"fieldName"	"Survivor3"
		"xpos"	"16"
		"ypos"	"c-59"
		"zpos"	"1"
 		"wide"	"252"
 		"tall"	"26"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"autoresize"	"0"
		"usetitlesafe"	"1"
	}

	"Survivor4"
	{
		"ControlName"	"DontAutoCreate"
		"fieldName"	"Survivor4"
		"xpos"	"16"
		"ypos"	"c-31"
		"zpos"	"1"
 		"wide"	"252"
 		"tall"	"26"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"autoresize"	"0"
		"usetitlesafe"	"1"
	}
	
	"InfectedBackground"
	{
		"ControlName"	"ScalableImagePanel"
		"fieldName"	"InfectedBackground"
		"xpos"	"12"
		"ypos"	"c-3"
		"wide"	"260"
		"tall"	"90"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"	
		"image"	"../vgui/hud/ScalablePanel_bgBlack"
		"zpos"	"-2"	
		"src_corner_height"	"16"
		"src_corner_width"	"16"
		"draw_corner_width"	"8"
		"draw_corner_height"	"8"	
		"usetitlesafe"	"1"
	}

	"Infected1"
	{
		"ControlName"	"DontAutoCreate"
		"fieldName"	"Infected1"
		"xpos"	"16"
		"ypos"	"c3"
		"zpos"	"1"
		"wide"	"252"
		"tall"	"18"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"autoresize"	"0"
		"usetitlesafe"	"1"
	}

	"Infected2"
	{
		"ControlName"	"DontAutoCreate"
		"fieldName"	"Infected2"
		"xpos"	"16"
		"ypos"	"c23"
		"zpos"	"1"
		"wide"	"252"
		"tall"	"18"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"autoresize"	"0"
		"usetitlesafe"	"1"
	}

	"Infected3"
	{
		"ControlName"	"DontAutoCreate"
		"fieldName"	"Infected3"
		"xpos"	"16"
		"ypos"	"c43"
		"zpos"	"1"
		"wide"	"252"
		"tall"	"18"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"autoresize"	"0"
		"usetitlesafe"	"1"
	}

	"Infected4"
	{
		"ControlName"	"DontAutoCreate"
		"fieldName"	"Infected4"
		"xpos"	"16"
		"ypos"	"c63"
		"zpos"	"1"
		"wide"	"252"
		"tall"	"18"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"autoresize"	"0"
		"usetitlesafe"	"1"
	}

	"Infected5"
	{
		"ControlName"	"DontAutoCreate"
		"fieldName"	"Infected5"
		"xpos"	"16"
		"ypos"	"c80"
		"zpos"	"1"
		"wide"	"252"
		"tall"	"18"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"autoresize"	"0"
		"usetitlesafe"	"1"
	}

	"Spectators"
	{
		"ControlName" "Label"
		"fieldName"	"Spectators"
		"font"	"ScoreboardVerySmall"
		"labelText"	"%spectators%"
		"textAlignment"	"west"
		"xpos"	"16"
		"ypos"	"c78"
		"zpos"	"1"
		"wide"	"250" [$WIN32]
		"wide"	"0" [$X360]
		"tall"	"16"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"usetitlesafe"	"1"
		"noshortcutsyntax" "1"
	}	

	"MoveSelectionButton" [$X360]
	{
		"ControlName"	"Label"
		"fieldName"	"MoveSelectionButton"
		"xpos"	"65"
		"ypos"	"r100"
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
		"labelText"	"C"
	}	
	
	"MoveSelectionLabel" [$X360]
	{
		"ControlName"	"Label"
		"fieldName"	"MoveSelectionLabel"
		"xpos"	"90"
		"ypos"	"r100"
		"wide"	"300"
		"tall"	"24"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"#L4D_Scoreboard_Select_Player"
		"textAlignment"	"west"
		"dulltext"	"0"
		"brighttext"	"0"
		"font"	"DefaultLarge"
	}
	
	"VoteKickButton" [$X360]
	{
		"ControlName"	"Label"
		"fieldName"	"VoteKickButton"
		"xpos"	"65"
		"ypos"	"r80"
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
		"labelText"	"#GameUI_Icons_X_3DButton"
	}	
	
	"VoteKickLabel"	[$X360]
	{
		"ControlName"	"Label"
		"fieldName"	"VoteKickLabel"
		"xpos"	"90"
		"ypos"	"r80"
		"wide"	"300"
		"tall"	"24"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"#L4D_Scoreboard_Vote_Kick"
		"textAlignment"	"west"
		"dulltext"	"0"
		"brighttext"	"0"
		"font"	"DefaultLarge"
	}
	
	"GamerCardButton" [$X360]
	{
		"ControlName"	"Label"
		"fieldName"	"GamerCardButton"
		"xpos"	"65"
		"ypos"	"r60"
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
	
	"GamerCardLabel" [$X360]
	{
		"ControlName"	"Label"
		"fieldName"	"GamerCardLabel"
		"xpos"	"90"
		"ypos"	"r60"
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
	
	"CVersusModeEmbeddedScoreboard"
	{
		"ControlName"	"CVersusModeEmbeddedScoreboard"
		"fieldName"	"VersusModeScoreboard"
		"xpos"	"12" [$WIN32]
		"xpos"	"13" [$X360]
		"ypos"	"c-234" [$WIN32]
		"ypos"	"c-220" [$X360]
		"wide"	"283"
		"tall"	"112"
		"visible"	"1"
		"enabled"	"1"
		"usetitlesafe"	"1"
	}
	
	"CScavengeModeEmbeddedScoreboard"
	{
		"ControlName"	"CScavengeModeEmbeddedScoreboard"
		"fieldName"	"ScavengeModeScoreboard"
		"xpos"	"12" [$WIN32]
		"xpos"	"18" [$X360]
		"ypos"	"c-234" [$WIN32]
		"ypos"	"c-215" [$X360]
		"wide"	"283"
		"tall"	"112"
		"visible"	"1"
		"enabled"	"1"
		"usetitlesafe"	"1"
	}

	"ThirdPartyServerPanel"
	{
		"ControlName"	"CThirdPartyServerPanel"
		"fieldName"	"ThirdPartyServerPanel"
		"xpos"	"r240"
		"ypos"	"12"
		"wide"	"240"
		"tall"	"104"
		"visible"	"0" [$WIN32]
		"visible"	"0" [$X360]
		"enabled"	"0"
	}
}