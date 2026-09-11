"Resource/UI/HUD/HudSurvivalTimer.res"
{
	"SurvivalTimerBackgroundImage"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"SurvivalTimerBackgroundImage"
		"xpos"	"2"
		"ypos"	"0"
		"wide"	"274"
		"tall"	"80"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"	
		"image"	"hud/SurvivalTimerBackground"
		"zpos"	"-2"
	}

	"CurrentTimeBackground"
	{
		"ControlName"	"ScalableImagePanel"
		"fieldName"	"CurrentTimeBackground"
		"xpos"	"2"
		"ypos"	"21"
		"wide"	"127"
		"tall"	"38"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"
		"image"	"../vgui/hud/ScalablePanel_bgMidGrey_glow"
		"zpos"	"-1"	
		"src_corner_height"	"16"
		"src_corner_width"	"16"
		"draw_corner_width"	"8"
		"draw_corner_height"	"8"	
	}

	"CurrentTimeDigits"
	{
		"ControlName"	"Label"
		"fieldName"	"CurrentTimeDigits"
		"xpos"	"16"
		"ypos"	"28"
		"zpos"	"1"
		"wide"	"124"
		"tall"	"24"
		"visible"	"1"
		"labelText"	"07:89.00"
		"textAlignment"	"west"
		"font"	"HudNumbers"
	}

	"Timer"
	{
		"ControlName"	"CircularProgressBar"
		"fieldName"	"Timer"
		"xpos"	"117"
		"ypos"	"17"
		"wide"	"48"
		"tall"	"48"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"	
		"bg_image"	"hud\survivalTimerClock"
		"fg_image"	"hud\survivalTimerClockFace"
	}

	"SurvivalTargetTimeBackgroundImage"
	{
		"ControlName"	"ScalableImagePanel"
		"fieldName"	"SurvivalTargetTimeBackgroundImage"
		"xpos"	"124"
		"ypos"	"21"
		"wide"	"151"
		"tall"	"38"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"	
		"image"	"../vgui/hud/ScalablePanel_bgMidGrey_glow"
		"zpos"	"-1"
		"src_corner_height"	"16"
		"src_corner_width"	"16"
		"draw_corner_width"	"8"
		"draw_corner_height"    "8"	
	}

	"GoalImage"
	{
		"ControlName"	"CIconPanel"
		"fieldName"	"GoalImage"
		"xpos"	"158"
		"ypos"	"39" [$WIN32]
		"ypos"	"38" [$X360]
		"wide"	"15"
		"tall"	"15"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"	
		"icon"	"icon_bronze_medal_small"
	}

	"TargetTimeDigits"
	{
		"ControlName"	"Label"
		"fieldName"	"TargetTimeDigits"
		"xpos"	"160"
		"ypos"	"23" [$WIN32]
		"ypos"	"23" [$X360]
		"wide"	"150"
		"tall"	"24"
		"visible"	"1"
		"labelText"	"00:00.00"
		"textAlignment"	"west"
		"font"	"PlayerDisplayHealth"
	}

	"TargetTransition"
	{
		"ControlName"	"Label"
		"fieldName"	"TargetTransition"
		"xpos"	"160"
		"ypos"	"23"
		"wide"	"150"
		"tall"	"24"
		"visible"	"1"
		"alpha"	"0"
		"labelText"	"00:00.00"
		"textAlignment"	"west"
		"font"	"PlayerDisplayNameSmall"
	}

	"NextGoalDescriptor"
	{
		"ControlName"	"Label"
		"fieldName"	"NextGoalDescriptor"
		"xpos"	"173"
		"ypos"	"40"
		"wide"	"190"
		"tall"	"12"
		"visible"	"1"
		"labelText"	"WWWWWWWWWWWWWWW's Migliore"
		//"labelText"   "Gold Standard"
		"textAlignment"	"west"
		"font"	"PlayerDisplayNameSmall"
	}

	"AwesomeLabel"
	{
		"ControlName"	"Label"
		"fieldName"	"AwesomeLabel"
		"xpos"	"38"
		"ypos"	"58"
		"wide"	"200"
		"tall"	"12"
		"alpha"	"0"
		"visible"	"1"
		"labelText"	"#L4D_SurvivalTimer_Description_KeepGoing"
		"textAlignment"	"center"
		"font"	"PlayerDisplayName"
	}
}