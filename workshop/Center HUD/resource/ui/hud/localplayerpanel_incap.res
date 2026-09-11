"Resource/UI/HUD/LocalPlayerPanel_Incap.res"
{
	"CustomCrosshair"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"CustomCrosshair"
		"xpos"	"c-28"
		"ypos"	"c-28"
		"wide"	"56"
		"tall"	"56"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"
		"autoResize"	"0"
		"pinCorner"	"0"
		"image"	"gfx\vgui\defaultweapon"
		"drawcolor"	"255 255 255 255"
		"zpos"	"-1"
	}
	
	"BackgroundImage"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"BackgroundImage"
		"xpos"	"8"
		"ypos"	"r75"
		"wide"	"130"
		"tall"	"66"
		"visible"	"1"
		"enabled"	"1"
		"scaleImage"	"1"
		"zpos"	"-1"
	}
	
	"Voice"
	{
		"ControlName"	"TeamDisplayVoicePanel"
		"fieldName"	"Voice"
		"xpos"	"21"
		"ypos"	"r91"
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
		"ypos"	"44"
		"wide"	"35"
		"tall"	"35"
		"visible"	"0"
		"enabled"	"0"
		"scaleImage"	"1"
	}
	
	"Health"
	{
		"ControlName"	"HealthPanel"
		"fieldName"	"Health"
		"xpos"	"18"
		"ypos"	"r42"
		"wide"	"97"
		"tall"	"10"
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
		"xpos"	"18"
		"ypos"	"r39"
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
		"xpos"	"28"
		"ypos"	"r38"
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