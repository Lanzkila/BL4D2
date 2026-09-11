"Resource/UI/HUD/HudScavengeProgress.res"
{	
	"ProgressBackground"
	{
		"ControlName"	"ScalableImagePanel"
		"fieldName"	"ProgressBackground"
		"xpos"	"0"
		"ypos"	"0"
		"wide"	"68"
		"tall"	"33"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"	
		"image"	"../vgui/hud/ScalablePanel_bgMidGrey_glow"
		"zpos"	"-1"
		"src_corner_height"	"16"
		"src_corner_width"	"16"
		"draw_corner_width"	"5"
		"draw_corner_height"	"5"	
	}
	
	"GasCanImage"
	{
		"ControlName"	"CIconPanel"
		"fieldName"	"GasCanImage"
		"xpos"	"2"
		"ypos"	"5"
		"wide"	"24"
		"tall"	"24"
		"scaleImage"	"1"
		"visible"	"1"
		"enabled"	"1"
		"icon"	"icon_gas_can"
	}

	"ItemsCollectedDigits"
	{
		"ControlName"	"Label"
		"fieldName"	"ItemsCollectedDigits"
		"xpos"	"26"
		"ypos"	"13"
		"zpos"	"1"
		"wide"	"14"
		"tall"	"14"
		"visible"	"1"
		"labelText"	"0"
		"textAlignment"	"east"
		"font"	"PlayerDisplayName"
	}
	
	"ItemDigitDivider"
	{
		"ControlName"	"Label"
		"fieldName"	"ItemsRemainingLabel"
		"xpos"	"39"
		"ypos"	"13"
		"wide"	"12"
		"tall"	"14"
		"visible"	"1"
		"labelText"	"/"
		"textAlignment"	"south"
		"font"	"PlayerDisplayName"
	}
	
	"ItemsGoalDigits"
	{
		"ControlName"	"Label"
		"fieldName"	"ItemsGoalDigits"
		"xpos"	"49"
		"ypos"	"13"
		"wide"	"14"
		"tall"	"14"
		"visible"	"1"
		"labelText"	"0"
		"textAlignment"	"west"
		"font"	"PlayerDisplayName"
	}
}