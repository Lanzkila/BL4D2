"Resource/UI/BaseChat.res"
{
	"HudChat"
	{
		"ControlName"	"EditablePanel"
		"fieldName"	"HudChat"
		"visible"	"1"
		"enabled"	"1"
		"xpos"	"13"
		"ypos"	"r165" [$WIN32]
		"ypos"	"-35" [$X360]
		"wide"	"224" [$WIN32]
		"wide"	"280" [$X360]
		"tall"	"96"
		"PaintBackgroundType"	"2"
		"usetitlesafe"	"1"
		"bgcolor_override"		"0 0 0 128"
	}

	KeyStateLabel
	{
		"ControlName"	"Label"
		"fieldname"	"KeyStateLabel"
		"visible"	"1"
		"enabled"	"1"
		"xpos"	"8"	[$WIN32]
		"xpos"	"33" [$X360]
		"ypos"	"2"
		"wide"	"240"
		"tall"	"9"
		"textAlignment"	"north-west"
	}

	ChatInputLine
	{
		"ControlName"	"EditablePanel"
		"fieldName"	"ChatInputLine"
		"visible"	"1"
		"enabled"	"1"
		"xpos"	"8"	[$WIN32]
		"xpos"	"33" [$X360]
		"ypos"	"316"
		"wide"	"208"
		"tall"	"2"
		"PaintBackgroundType"	"0"
	}

	"ChatFiltersButton"
	{
		"ControlName"	"Button"
		"fieldName"	"ChatFiltersButton"
		"xpos"	"180"
		"ypos"	"2"
		"wide"	"36"
		"tall"	"12"
		"autoResize"	"1"
		"pinCorner"	"0"
		"visible"	"0"
		"enabled"	"1"
		"tabPosition"	"0"
		"labelText"	"#chat_filterbutton"
		"textAlignment"	"center"
		"dulltext"	"0"
		"brighttext"	"0"
		"Default"	"0"		
	}

	"HudChatHistory"
	{
		"ControlName"	"RichText"
		"fieldName"	"HudChatHistory"
		"xpos"	"8"	[$WIN32]
		"ypos"	"13" [$WIN32]
		"xpos"	"8"	[$X360]
		"ypos"	"8"	[$X360]
		"wide"	"208" [$WIN32]
		"wide"	"280" [$X360]
		"tall"	"60" [$WIN32]
		"tall"	"96" [$X360]
		"wrap"	"1"
		"autoResize"	"1"
		"pinCorner"	"1"
		"visible"	"1"
		"enabled"	"1"
		"labelText"	""
		"textAlignment"	"south-west"
		"font"	"ChatFont"
		"maxchars"	"-1"
	}
}