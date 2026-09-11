"Resource/UI/HUD/LocalPlayerPanel.res"
{
	"CustomCrosshair"
	{
		"ControlName"	"ImagePanel"
		"fieldName"		"CustomCrosshair"
		"xpos"			"c-28"
		"ypos"			"c-28"
		"wide"			"56"
		"tall"			"56"
		"visible"		"1"
		"enabled"		"1"
		"scaleImage"	"1"
		"autoResize"	"0"
		"pinCorner"		"0"
		"image"			"gfx\vgui\defaultweapon"
		"drawcolor"		"255 255 255 255"
		"zpos"			"-1"
	}
	
	"BackgroundImage"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"BackgroundImage"
		"xpos"	"8"
		"ypos"	"r59"
		"wide"	"190"
		"tall"	"47"
		"zpos"	"-1"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"
		"image"	"hud/healthbar_bg_player"
		"drawColor"	"80 76 82 255"
	}
	
	"Voice"
	{
		"ControlName"	"TeamDisplayVoicePanel"
		"fieldName"	"Voice"
		"xpos"	"30"
		"ypos"	"r73"
		"wide"	"43"
		"tall"	"43"
		"visible"	"1"
		"enabled"	"1"
		"zpos"	"3"
		"voice_icon"	"voice_self"
	}
	
	"Head"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"Head"
		"xpos"	"14"
		"ypos"	"r50"
		"wide"	"30"
		"tall"	"30"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"
	}
	
	"Dead"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"Dead"
		"xpos"	"10"
		"ypos"	"r53"
		"wide"	"221"
		"tall"	"110"
		"zpos"	"3"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"
		"image"	"hud/localoverlay_dead"
	}
	
	"DuckingIcon"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"DuckingIcon"
		"xpos"	"124" [!$DECK]
		"ypos"	"r54" [!$DECK]
		"wide"	"20" [!$DECK]
		"tall"	"20" [!$DECK]
		"xpos"	"114" [$DECK]
		"ypos"	"r44" [$DECK]
		"wide"	"28" [$DECK]
		"tall"	"28" [$DECK]
		"zpos"	"2"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"
		"image"	"hud/crouch_survivor"
	}
	
	"Health"
	{
		"ControlName"	"HealthPanel"
		"fieldName"	"Health"
		"xpos"	"45"
		"ypos"	"r33"
		"wide"	"98"
		"tall"	"15"
		"visible"	"1"
		"enabled"	"1"
		"zpos"	"1"
		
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
		"xpos"	"47"
		"ypos"	"r54"
		"wide"	"70"
		"tall"	"26"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	","
		"textAlignment"	"west"
		"font"	"L4D_Icons"
		"zpos"	"2"
	}

	"HealthNumber"
	{
		"ControlName"	"Label"
		"fieldName"	"HealthNumber"
		"xpos"	"57" [!$OSX]
		"xpos"	"61" [$OSX]
		"ypos"	"r53"
		"wide"	"70"
		"tall"	"26"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"%HealthNumber%"
		"textAlignment"	"west"
		"font"	"HUDHealth"
		"zpos"	"2"
	}
}