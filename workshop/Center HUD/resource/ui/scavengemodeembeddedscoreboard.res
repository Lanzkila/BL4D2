"Resource/UI/ScavengeModeEmbeddedScoreboard.res"
{
	"CenterBackgroundImage"
	{
		"ControlName"	"ScalableImagePanel"
		"fieldName"	"CenterBackgroundImage"
		"xpos"	"5"
		"ypos"	"47"
		"wide"	"250"
		"tall"	"57"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"	
		"image"	"../vgui/hud/ScalablePanel_bgBlack50_outlineGrey"
		"drawcolor"	"255 64 64 255"
		"src_corner_height"	"16"
		"src_corner_width"	"16"
		"draw_corner_width"	"3"
		"draw_corner_height" 	"3"	
	}
	
	"CenterBackgroundFill"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"CenterBackgroundFill"
		"xpos"	"5"
		"ypos"	"47"
		"wide"	"250"
		"tall"	"57"
		"scaleImage"	"1"
		"visible"	"1"
		"enabled"	"1"
		"fillcolor"	"0 0 0 230"
		"zpos"	"-2"
	}

	"RoundLabel"
	{
		"ControlName"	"Label"
		"fieldName"	"RoundLabel"
		"xpos"	"7"
		"ypos"	"31"
		"wide"	"160"
		"tall"	"19"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"#L4D_Scavenge_Round_Current"
		"textAlignment"	"west"
		"font"	"MenuSubTitleSmall"
		"fgcolor_override"	"White"
	}

	"RoundLimitLabel"
	{
		"ControlName"	"Label"
		"fieldName"	"RoundLimitLabel"
		"xpos"	"92"
		"ypos"	"31"
		"wide"	"160"
		"tall"	"19"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"#L4D_Scavenge_RoundLimit"
		"textAlignment"	"east"
		"font"	"MenuSubTitleSmall"
		"fgcolor_override"	"White"
	}

	"ScoreBackgroundImage"
	{
		"ControlName"	"ScalableImagePanel"
		"fieldName"	"ScoreBackgroundImage"
		"xpos"	"6"
		"ypos"	"52"
		"wide"	"250"
		"tall"	"48"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"	
		"alpha"	"212"
		"image"	"../vgui/hud/ScalablePanel_bgBlack_outlineRed"
		"zpos"	"10"
		"src_corner_height"	"16"
		"src_corner_width"	"16"
		"draw_corner_width"	"8"
		"draw_corner_height" 	"8"	
	}

	"XboxIconYourTeam" [$X360]
	{
		"ControlName"	"CIconPanel"
		"fieldName"	"XboxIconYourTeam"
		"xpos"	"15"
		"ypos"	"82"
		"wide"	"16"
		"tall"	"16"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"
		"icon"	"icon_360_controller_1"
	}
	
	"YourTeamLabel"
	{
		"ControlName"	"Label"
		"fieldName"	"YourTeamLabel"
		"xpos"	"20" [$WIN32]
		"ypos"	"62" [$WIN32]
		"xpos"	"2" [$X360]
		"ypos"	"0" [$X360]
		"wide"	"160"
		"tall"	"12"
		"visible"	"1"
		"labelText"	"#L4D_Scavenge_YourTeam"
		"textAlignment"	"west"
		"font"	"PlayerDisplayNameSmall"
		"fgcolor_override"	"White"
		"pin_to_sibling"	"XboxIconYourTeam" [$X360]
		"pin_corner_to_sibling"	"0" [$X360]
		"pin_to_sibling_corner"	"1" [$X360]
	}	

	"XboxIconEnemyTeam"	[$X360]
	{
		"ControlName"	"CIconPanel"
		"fieldName"	"XboxIconEnemyTeam"
		"xpos"	"15"
		"ypos"	"104"
		"wide"	"16"
		"tall"	"16"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"
		"icon"	"icon_360_controller_1"
	}
	
	"EnemyTeamLabel"
	{
		"ControlName"	"Label"
		"fieldName"	"EnemyTeamLabel"
		"xpos"	"20" [$WIN32]
		"ypos"	"78" [$WIN32]
		"xpos"	"2" [$X360]
		"ypos"	"0" [$X360]
		"wide"	"160"
		"tall"	"12"
		"visible"	"1"
		"labelText"	"#L4D_Scavenge_Opponent"
		"textAlignment"	"west"
		"font"	"PlayerDisplayNameSmall"
		"fgcolor_override"	"White"
		"pin_to_sibling"	"XboxIconEnemyTeam" [$X360]
		"pin_corner_to_sibling"	"0" [$X360]
		"pin_to_sibling_corner"	"1" [$X360]
	}	

	"Round1Panel"
	{
		"ControlName"	"CScavengeRoundPanel"
		"fieldName"	"Round1Panel"
		"xpos"	"116"
		"ypos"	"59"
		"wide"	"19"
		"tall"	"38"	
		"visible"	"1"
		"enabled"	"1"
		"zpos"	"15"
	}

	"Round2Panel"
	{
		"ControlName"	"CScavengeRoundPanel"
		"fieldName"	"Round2Panel"
		"xpos"	"133"
		"ypos"	"59"
		"wide"	"19"
		"tall"	"38"			
		"visible"	"1"
		"enabled"	"1"
		"zpos"	"15"
	}

	"Round3Panel"
	{
		"ControlName"	"CScavengeRoundPanel"
		"fieldName"	"Round3Panel"
		"xpos"	"150"
		"ypos"	"59"
		"wide"	"19"
		"tall"	"38"
		"visible"	"1"
		"enabled"	"1"
		"zpos"	"15"
	}

	"Round4Panel"
	{
		"ControlName"	"CScavengeRoundPanel"
		"fieldName"	"Round4Panel"
		"xpos"	"167"
		"ypos"	"59"
		"wide"	"19"
		"tall"	"38"
		"visible"	"1"
		"enabled"	"1"
		"zpos"	"15"
	}

	"Round5Panel"
	{
		"ControlName"	"CScavengeRoundPanel"
		"fieldName"	"Round5Panel"
		"xpos"	"184"
		"ypos"	"59"
		"wide"	"19"
		"tall"	"38"
		"visible"	"1"
		"enabled"	"1"
		"zpos"	"15"
	}

	"FinalScorePanel"
	{
		"ControlName"	"CScavengeRoundPanel"
		"fieldName"	"FinalScorePanel"
		"xpos"	"230"
		"ypos"	"59"
		"wide"	"19"
		"tall"	"38"
		"visible"	"1"
		"enabled"	"1"
		"zpos"	"15"
	}
}