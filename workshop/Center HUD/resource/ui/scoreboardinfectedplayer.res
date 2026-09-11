"Resource/UI/ScoreBoardInfectedPlayer.res"
{
	"Avatar"
	{
		"ControlName"	"DontAutoCreate"
		"fieldName"	"Avatar"
		"xpos"	"3"
		"ypos"	"2"
		"zpos"	"1"
		"wide"	"14"
		"tall"	"14"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
		"autoresize"	"3"
		"color_outline"	"0 0 0 0"
	}
	
	"Name"
	{
		"ControlName"	"Label"
		"fieldName"	"Name"
		"xpos"	"4"		[$X360]
		"xpos"	"19" [$WIN32]
		"ypos"	"3"
		"zpos"	"1"
		"wide"	"184" [$X360]
		"wide"	"110" [$WIN32]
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
		"noshortcutsyntax"	"1"
	}

	"NoAvatarName"
	{
		"ControlName"	"Label"
		"fieldName"	"NoAvatarName"
		"xpos"	"2"
		"ypos"	"3"
		"zpos"	"1"
		"wide"	"116"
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
		"noshortcutsyntax"	"1"
	}
	
	"Status"
	{
		"ControlName"	"Label"
		"fieldName"	"Status"
		"font"	"MessageText"
		"labelText"	""
		"textAlignment"	"east"
		"xpos"	"160"
		"ypos"	"3"
		"zpos"	"1"
		"wide"	"48"
		"tall"	"12"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"0"
		"enabled"	"1"
	}
	
	"Score"
	{
		"ControlName"	"Label"
		"fieldName"	"Score"
		"xpos"	"140" [$X360]
		"xpos"	"106" [$WIN32]
		"ypos"	"3"
		"wide"	"58"
		"tall"	"12"
		"zpos"	"1"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"%score%"
		"textAlignment"	"east"
		"dulltext"	"0"
		"brighttext"	"0"
		"font"	"MenuTitleSmall"
	}
	
	"NoAvatarStatus"
	{
		"ControlName"	"Label"
		"fieldName"	"NoAvatarStatus"
		"font"	"MessageText"
		"labelText"	""
		"textAlignment"	"east"
		"xpos"	"160"
		"ypos"	"3"
		"zpos"	"1"
		"wide"	"48"
		"tall"	"12"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"0"
		"enabled"	"1"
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
		"ypos"	"1"
		"zpos"	"1"
		"wide"	"16"
		"tall"	"16"
		"autoResize"	"1"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"
	}
	
	"PingLabel" [$WIN32]
	{
		"ControlName"	"Label"
		"fieldName"	"PingLabel"
		"xpos"	"228"
		"ypos"	"3"
		"wide"	"24"
		"tall"	"12"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	"0"
		"textAlignment"	"center"
		"font"	"DefaultMedium"
		"zpos"	"2"
	}
	
	"PlayerBackground"
	{
		"ControlName"	"Panel"
		"fieldName"	"PlayerBackground"
		"xpos"	"1"
		"ypos"	"0"
		"wide"	"250"
		"tall"	"18"
		"autoResize"	"1"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"tabPosition"	"0"	
		"scaleImage"	"1"	
		"PaintBackgroundType"	"0"
		"bgcolor_override"	"40 40 40 255"
	}
	
	"PlayerBackground_Selected"
	{
		"ControlName"	"Panel"
		"fieldName"	"PlayerBackground_Selected"
		"xpos"	"1"
		"ypos"	"0"
		"wide"	"250"
		"tall"	"18"
		"autoResize"	"1"
		"pinCorner"	"0"
		"visible"	"0"
		"enabled"	"1"
		"tabPosition"	"0"	
		"bgcolor_override"	"140 0 0 255"
	}
}