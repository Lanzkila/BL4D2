"Resource/UI/VersusModeEmbeddedScoreboard.res"
{
	"XboxIconYourTeam"	[$X360]
	{
		"ControlName"	"CIconPanel"
		"fieldName"	"XboxIconYourTeam"
		"xpos"	"16"
		"ypos"	"32"
		"zpos"	"3"
		"wide"	"0"
		"tall"	"16"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"
		"icon"	"icon_360_controller_1"
	}
	
	"TeamYours"
	{
		"ControlName"	"Label"
		"fieldName"	"TeamYours"
		"xpos"	"2"		[$X360]
		"ypos"	"2"		[$X360]
		"xpos"	"9"	[$WIN32]
		"ypos"	"26" [$WIN32]
		"wide"	"100"
		"tall"	"16"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"#L4D_VSScoreboard_YourTeam"
		"textAlignment"	"west"
		"dulltext"	"1"
		"brighttext"	"0"
		"font"	"InstructorTitle_ssSmall"
		"fgcolor_override"	"White"
		"pin_to_sibling"	"XboxIconYourTeam" [$X360]
		"pin_corner_to_sibling"	"0" [$X360]
		"pin_to_sibling_corner"	"1" [$X360]
	}
	
	"TotalScoreYourTeam"
	{
		"ControlName"	"Label"
		"fieldName"	"TotalScoreYourTeam"
		"xpos"	"9"
		"ypos"	"38"
		"wide"	"100"
		"tall"	"16"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"#L4D_vs_TotalScore_Embedded"
		"textAlignment"	"west"
		"dulltext"	"1"
		"brighttext"	"0"
		"font"	"InstructorTitle_ssSmall"
		"fgcolor_override"	"White"
	}
	
	"XboxIconEnemyTeam"	[$X360]
	{
		"ControlName"	"CIconPanel"
		"fieldName"	"XboxIconEnemyTeam"
		"xpos"	"169"
		"ypos"	"32"
		"zpos"	"3"
		"wide"	"0"
		"tall"	"16"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"
		"icon"	"icon_360_controller_2"
	}

	"TeamEnemy"
	{
		"ControlName"	"Label"
		"fieldName"	"TeamEnemy"
		"xpos"	"2" [$X360]	
		"ypos"	"2" [$X360]
		"xpos"	"141" [$WIN32]
		"ypos"	"26" [$WIN32]
		"wide"	"100"
		"tall"	"16"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"#L4D_VSScoreboard_EnemyTeam"
		"textAlignment"	"west"
		"dulltext"	"1"
		"brighttext"	"0"
		"font"	"InstructorTitle_ssSmall"
		"fgcolor_override"	"White"
		"pin_to_sibling"	"XboxIconEnemyTeam" [$X360]
		"pin_corner_to_sibling"	"0" [$X360]
		"pin_to_sibling_corner"	"1" [$X360]
	}
	
	"TotalScoreEnemyTeam"
	{
		"ControlName"	"Label"
		"fieldName"	"TotalScoreEnemyTeam"
		"xpos"	"141"
		"ypos"	"38"
		"wide"	"100"
		"tall"	"16"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"#L4D_vs_TotalScore_Embedded"
		"textAlignment"	"west"
		"dulltext"	"1"
		"brighttext"	"0"
		"font"	"InstructorTitle_ssSmall"
		"fgcolor_override"	"White"
	}

	"TeamYourScoreSurvivors"
	{
		"ControlName"	"Label"
		"fieldName"	"TeamYourScoreSurvivors"
		"xpos"	"19"
		"ypos"	"38"
		"wide"	"100"
		"tall"	"16"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"%YourSurvivor%"
		"textAlignment"	"east"
		"dulltext"	"1"
		"brighttext"	"0"
		"font"	"InstructorTitleSmall"
		"fgcolor_override"	"White"
	}

	"TeamEnemyScoreSurvivors"
	{
		"ControlName"	"Label"
		"fieldName"	"TeamEnemyScoreSurvivors"
		"xpos"	"151"
		"ypos"	"38"
		"wide"	"100"
		"tall"	"16"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"%EnemySurvivor%"
		"textAlignment"	"east"
		"dulltext"	"1"
		"brighttext"	"0"
		"font"	"InstructorTitleSmall"
		"fgcolor_override"	"White"
	}
	
	"YourTeamBackground"
	{
		"ControlName"	"ScalableImagePanel"
		"fieldName"	"YourTeamBackground"
		"xpos"	"0"
		"ypos"	"22"
		"wide"	"128"
		"tall"	"36"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"	
		"image"	"../vgui/hud/ScalablePanel_bgBlack"
		"zpos"	"-2"
		"src_corner_height"	"12"
		"src_corner_width"	"12"
		"draw_corner_width"	"6"
		"draw_corner_height" 	"6"	
	}
	
	"EnemyTeamBackground"
	{
		"ControlName"	"ScalableImagePanel"
		"fieldName"	"EnemyTeamBackground"
		"xpos"	"132"
		"ypos"	"22"
		"wide"	"128"
		"tall"	"36"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"	
		"image"	"../vgui/hud/ScalablePanel_bgBlack"
		"zpos"	"-2"
		"src_corner_height"	"16"
		"src_corner_width"	"16"
		"draw_corner_width"	"8"
		"draw_corner_height" 	"8"	
	}
	
	"BackgroundImage"
	{
		"ControlName"	"ScalableImagePanel"
		"fieldName"	"BackgroundImage"
		"xpos"	"0"
		"ypos"	"60"
		"wide"	"260"
		"tall"	"54"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"	
		"image"	"../vgui/hud/ScalablePanel_bgBlack"
		"zpos"	"-1"
		"src_corner_height"	"16"
		"src_corner_width"	"16"
		"draw_corner_width"	"8"
		"draw_corner_height" 	"8"	
	}

	"CompletionLbl"
	{
		"ControlName"	"Label"
		"fieldName"	"CompletionLbl"
		"xpos"	"51"
		"ypos"	"67"
		"wide"	"200"
		"tall"	"12"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"#L4D_VSScoreboard_Completion"
		"textAlignment"	"west"
		"dulltext"	"1"
		"brighttext"	"0"
		"fgcolor_override"	"White"
		"font"	"InstructorTitleSmall"
		"auto_wide_tocontents"	"1"
	}		
	
	"CompletionAmountLabel"
	{
		"ControlName"	"Label"
		"fieldName"	"CompletionAmountLabel"
		"xpos"	"170"
		"ypos"	"67"
		"wide"	"80"
		"tall"	"12"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"%completion%"
		"textAlignment"	"east"
		"dulltext"	"1"
		"brighttext"	"0"
		"fgcolor_override"	"White"
		"font"	"InstructorTitleSmall"
	}
	
	"TeamImage"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"TeamImage"
		"xpos"	"6"
		"ypos"	"67"
		"wide"	"40"
		"tall"	"40"
		"scaleImage"	"1"
		"visible"	"1"
		"enabled"	"1"
		"image"	"select_survivors"
		"drawColor"	"180 180 180 255"
		"zpos"	"0"
	}
	
	"CompletionProgressBar"
	{
		"ControlName"	"CVersusModeLevelProgressBar"
		"fieldName"	"CompletionProgressBar"
		"xpos"	"41"
		"ypos"	"71"
		"wide"	"216"
		"tall"	"48"
		"zpos"	"1"
		"visible"	"1"
		"enabled"	"1"	
		"bar_x"	"10"
		"bar_y"	"10"
		"bar_w"	"200"
		"bar_h"	"4"
		"bar_gap"	"3"
		"skull_size"	"11"
		"skull_y"	"-5"
		"bar_color"	"VersusBrown"
		"bar_localplayer_color"	"VersusSelected"
		"bar_bgcolor"	"VersusDarkGrey"
	}
}