"Resource/UI/ScoreBoardSurvivor.res"
{
	"SurvivorStatsHead"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"SurvivorStatsHead"
		"xpos"	"3"
		"ypos"	"2"
		"wide"	"22"
		"tall"	"22"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"
		"zpos"	"50"
	}
	
	"SurvivorStatsAvatar"
	{
		"ControlName"	"DontAutoCreate"
		"fieldName"	"SurvivorStatsAvatar"
		"xpos"	"27"
		"ypos"	"3"
		"wide"	"22"
		"tall"	"12"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"	
		"enabled"	"1"
		"tabPosition"	"0"
		"autoresize"	"3"
		"zpos"	"50"
		"color_outline"	"0 0 0 0"
	}

	"SurvivorStatsName"
	{
		"ControlName"	"Label"
		"fieldName"	"SurvivorStatsName"
		"xpos"	"41"
		"ypos"	"3"
 		"zpos"	"1"					
		"wide"	"120"
 		"tall"	"14"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	""
		"textAlignment"	"north-west"
		"dulltext"	"0"
		"brighttext"	"1"
		"font"	"DefaultMedium"
		"zpos"	"51"
		"noshortcutsyntax"	"1"
	}
	
	"SurvivorStatsNoAvatarName"
	{
		"ControlName"	"Label"
		"fieldName"	"SurvivorStatsNoAvatarName"
		"xpos"	"27"
		"ypos"	"4"
		"zpos"	"1"
		"wide"	"120"
		"tall"	"14"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	""
		"textAlignment"	"north-west"
		"dulltext"	"0"
		"brighttext"	"1"
		"font"	"DefaultMedium"
		"zpos"	"51"
		"noshortcutsyntax"	"1"
	}

	"SurvivorStatsStatus"
	{
		"ControlName"	"Label"
		"fieldName"	"SurvivorStatsStatus"
		"xpos"	"171"
		"ypos"	"12"
		"wide"	"85"
		"tall"	"12"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	""
		"textAlignment"	"west"
		"dulltext"	"0"
		"brighttext"	"1"
		"font"	"DefaultMedium"
		"zpos"	"51"
	}

	"SurvivorStatsNoAvatarStatus"
	{
		"ControlName"	"Label"
		"fieldName"	"SurvivorStatsNoAvatarStatus"
		"xpos"	"171"
		"ypos"	"12"
		"wide"	"85"
		"tall"	"12"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	""
		"textAlignment"	"west"
		"dulltext"	"0"
		"brighttext"	"1"
		"font"	"DefaultMedium"
		"zpos"	"51"
	}

	"SurvivorStatsHealthBG"
	{
		"ControlName"	"Panel"
		"fieldName"	"SurvivorStatsHealthBG"
		"xpos"	"27"
		"ypos"	"17"
		"wide"	"85"
		"tall"	"6"
		"zpos"	"50"
		"autoResize"	"1"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"bgcolor_override"	"0 0 0 100"
	}

	"SurvivorStatsHealth"
	{
		"ControlName"	"HealthPanel"
		"fieldName"	"SurvivorStatsHealth"
		"xpos"	"27"
		"ypos"	"17"
		"wide"	"85"
		"tall"	"6"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"autoresize"	"3"
		"zpos"	"51"
		"monochrome_color"	"R"
		
		"new_material_style"	"1"
		
		"healthbar_image_high"			"vgui/sbhealth/healthbar_withoutglow_green"
		"healthbar_image_medium"		"vgui/sbhealth/healthbar_withoutglow_orange"
		"healthbar_image_low"			"vgui/sbhealth/healthbar_withoutglow_red"
		"healthbar_image_grey"			"vgui/sbhealth/healthbar_withoutglow_white"
		
		"healthbar_image_high_ticks"	"vgui/sbhealth/healthbar_ticks_withoutglow_green" 
		"healthbar_image_medium_ticks"	"vgui/sbhealth/healthbar_ticks_withoutglow_orange"
		"healthbar_image_low_ticks"		"vgui/sbhealth/healthbar_ticks_withoutglow_red"
		"healthbar_image_grey_ticks"	"vgui/sbhealth/healthbar_ticks_withoutglow_white"
	}

	"SurvivorSurvivalRecordImage"
	{
		"ControlName"	"CIconPanel"
		"fieldName"	"SurvivorSurvivalRecordImage"
		"xpos"	"158" [$WIN32]
		"ypos"	"1"	[$WIN32]
		"xpos"	"196" [$X360]
		"ypos"	"31" [$X360]
		"wide"	"14"
		"tall"	"14"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"
		"icon"	"icon_gold_medal_small"
		"zpos"	"2"
	}

	"SurvivorSurvivalRecord"
	{
		"ControlName"	"Label"
		"fieldName"	"SurvivorSurvivalRecord"
		"xpos"	"171" [$WIN32]
		"ypos"	"2"	[$WIN32]
		"xpos"	"215" [$X360]
		"ypos"	"34" [$X360]
		"wide"	"85"
		"tall"	"12"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"00:00.00"
		"textAlignment"	"west"
		"font"	"DefaultMedium"
		"zpos"	"2"
	}

	"PingImage"
	{
		"ControlName"	"Label"
		"fieldName"	"PingImage"
		"font"	"GameUIButtons"
		"labelText"	""
		"textAlignment"	"center" [$X360]
		"textAlignment"	"east" [$WIN32]
		"xpos"	"280" [$X360]
		"xpos"	"214" [$WIN32]
		"ypos"	"5"
		"wide"	"16"
		"tall"	"16"
		"autoResize"	"1"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"zpos"	"52"
	}
	
	"PingLabel"	[$WIN32]
	{
		"ControlName"	"Label"
		"fieldName"	"PingLabel"
		"xpos"	"228"
		"ypos"	"7"
		"wide"	"24"
		"tall"	"12"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"0"
		"textAlignment"	"center"
		"font"	"DefaultMedium"
		"zpos"	"2"
	}
	
	"Voice"
	{
		"ControlName"	"Panel"
		"fieldName"	"Voice"
		"xpos"	"0"
		"ypos"	"0"
		"wide"	"0"
		"tall"	"0"
		"visible"	"0"
		"enabled"	"0"
	}
	
	"PlayerBackground"
	{
		"ControlName"	"Panel"
		"fieldName"	"PlayerBackground"
		"xpos"	"1"
		"ypos"	"0"
		"zpos"	"0"
		"wide"	"250"
		"tall"	"26"
		"autoResize"	"1"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"bgcolor_override"	"VersusBrown"
	}
	
	"PlayerBackground_Selected"
	{
		"ControlName"	"Panel"
		"fieldName"	"PlayerBackground_Selected"
		"xpos"	"1"
		"ypos"	"0"
		"zpos"	"0"
		"wide"	"250"
		"tall"	"26"
		"autoResize"	"1"
		"pinCorner"	"0"
		"visible"	"0"
		"enabled"	"1"
		"tabPosition"	"0"
		"bgcolor_override"	"VersusSelected"
	}
	
	"IconForSlot_Grenade"
	{
		"ControlName"	"CIconPanel"
		"fieldName"	"IconForSlot_Grenade"
		"xpos"	"114"
		"ypos"	"13"
		"wide"	"11"
		"tall"	"11"
		"visible"	"0"
		"enabled"	"1"
		"zpos"	"2"
		"scaleImage"	"1"
		"icon"	"icon_equip_pipebomb_small"
	}
	
	"IconForSlot_FirstAid"
	{
		"ControlName"	"CIconPanel"
		"fieldName"	"IconForSlot_FirstAid"
		"xpos"	"126"
		"ypos"	"13"
		"wide"	"11"
		"tall"	"11"
		"visible"	"0"
		"enabled"	"1"
		"zpos"	"2"
		"scaleImage"	"1"
		"icon"	"icon_equip_medkit_small"
	}	
	
	"IconForSlot_Pills"
	{
		"ControlName"	"CIconPanel"
		"fieldName"	"IconForSlot_Pills"
		"xpos"	"137"
		"ypos"	"13"
		"wide"	"11"
		"tall"	"11"
		"visible"	"0"
		"enabled"	"1"
		"zpos"	"2"
		"scaleImage"	"1"
		"icon"	"icon_equip_pills_small"
	}
}