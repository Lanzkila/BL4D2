"Resource/UI/HUD/TeammatePanel_Incap.res"
{
	"BackgroundImage"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"BackgroundImage"
		"xpos"	"-2"
		"ypos"	"3"
		"wide"	"128"
		"tall"	"64"
		"zpos"	"-1"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"
	}
	
	"Voice"
	{
		"ControlName"	"TeamDisplayVoicePanel"
		"fieldName"	"Voice"
		"xpos"	"20"
		"ypos"	"-5"
		"wide"	"16"
		"tall"	"16"
		"visible"	"0"
		"enabled"	"1"
		"zpos"	"3"
		"voice_icon"	"voice_player"
	}
	
	"Health"
	{
		"ControlName"	"HealthPanel"
		"fieldName"	"Health"
		"xpos"	"9"
		"ypos"	"35"
		"wide"	"96"
		"tall"	"9"
		"visible"	"1"
		"enabled"	"1"
		"zpos"	"1"
		"textAlignment"	"east"
		
		"new_material_style"	"1"		
		"healthbar_image_high"	"vgui/hud/healthbar_withglow_green"
		"healthbar_image_medium"	"vgui/hud/healthbar_withglow_orange"
		"healthbar_image_low"	"vgui/hud/healthbar_withglow_red"
		"healthbar_image_grey"	"vgui/hud/healthbar_withglow_white"
		
		"healthbar_image_high_ticks"	"vgui/hud/healthbar_ticks_withglow_green"
		"healthbar_image_medium_ticks"	"vgui/hud/healthbar_ticks_withglow_orange"
		"healthbar_image_low_ticks"	"vgui/hud/healthbar_ticks_withglow_red"
		"healthbar_image_grey_ticks"	"vgui/hud/healthbar_ticks_withglow_white"		
	}
	
	"HealthIcon"
	{
		"ControlName"	"Label"
		"fieldName"	"HealthIcon"
		"xpos"	"78"
		"ypos"	"39"
		"wide"	"70"
		"tall"	"26"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"+"
		"textAlignment"	"west"
		"font"	"PlayerDisplayHealth"
		"zpos"	"2"
	}
	
	"HealthNumber"
	{
		"ControlName"	"Label"
		"fieldName"	"HealthNumber"
		"xpos"	"84"
		"ypos"	"39"
		"wide"	"70"
		"tall"	"26"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"%HealthNumber%"
		"textAlignment"	"west"
		"font"	"PlayerDisplayHealth"
		"zpos"	"2"
	}
	
	"Name"
	{
		"ControlName"	"Label"
		"fieldName"	"Name"
		"xpos"	"11"
		"ypos"	"46"
		"wide"	"58"
		"tall"	"12"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	""
		"textAlignment"	"west"
		"font"	"PlayerDisplayNameSmall"
		"zpos"	"3"
		"fgcolor_override" "White"
	}
	
	"Status"
	{
		"ControlName"	"Label"
		"fieldName"	"Status"
		"xpos"	"5"
		"ypos"	"3"
		"wide"	"56"
		"tall"	"12"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	""
		"textAlignment"	"west"
		"font"	"PlayerDisplayNameSmall"
		"zpos"	"3"
		"fgcolor_override" "White"
	}
	
	"IconForSlot_Grenade"
	{
		"ControlName"	"CIconPanel"
		"fieldName"	"IconForSlot_Grenade"
		"xpos"	"68"
		"ypos"	"22"
		"wide"	"11"
		"tall"	"11"
		"visible"	"0"
		"enabled"	"1"
		"zpos"	"2"
		"scaleImage"	"1"
		"icon"	"icon_equip_pipebomb_small"
	}
	
	"IconForSlot_First_Aid"
	{
		"ControlName"	"CIconPanel"
		"fieldName"	"IconForSlot_First_Aid"
		"xpos"	"82"
		"ypos"	"22"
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
		"xpos"	"95"
		"ypos"	"22"
		"wide"	"11"
		"tall"	"11"
		"visible"	"0"
		"enabled"	"1"
		"zpos"	"2"
		"scaleImage"	"1"
		"icon"	"icon_equip_pills_small"
	}
}