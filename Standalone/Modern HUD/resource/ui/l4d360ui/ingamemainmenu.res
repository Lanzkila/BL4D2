"Resource/UI/InGameMainMenu.res"
{
	"InGameMainMenu"
	{
		"ControlName"			"Frame"
		"fieldName"				"InGameMainMenu"
		"xpos"					"0"
		"ypos"					"0"
		"wide"					"f0"
		"tall"					"f0"
		"autoResize"			"0"
		"pinCorner"				"0"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"PaintBackgroundType"	"0"
	}

	"PnlBackground_main"//Pause main menu background block
	{
		"ControlName"		"EditablePanel"
		"fieldName"			"PnlBackground_main"
		"xpos"				"0"
		"ypos"				"0"
		"zpos"				"-1"
		"wide"				"f0"
		"tall"				"f0"
		"visible"			"1"			
		"enabled"			"1"
		"bgcolor_override"	"0 0 0 200"
		"PaintBackgroundType"	"0"
	}

//Left menu top

	"CrosshairToggle"//Crosshair switch
	{
		"ControlName"			"SliderControl"
		"fieldName"				"CrosshairToggle"
		"xpos"					"c-60"	[$WIN32WIDE]
		"xpos"					"r440"	[!$WIN32WIDE]
		"ypos"					"13"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"1"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"crosshair"//Command used
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Crosshair Toggle"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"RedColor"//Crosshair color Red
	{
		"ControlName"			"SliderControl"
		"fieldName"				"RedColor"
		"xpos"					"c-60"	[$WIN32WIDE]
		"xpos"					"r440"	[!$WIN32WIDE]
		"ypos"					"33"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"255"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"cl_crosshair_red"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Red"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"		
		}
	}
	
	"GreenColor"//Crosshair color Green
	{
		"ControlName"			"SliderControl"
		"fieldName"				"GreenColor"
		"xpos"					"c-60"	[$WIN32WIDE]
		"xpos"					"r440"	[!$WIN32WIDE]
		"ypos"					"53"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"255"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"cl_crosshair_green"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Green"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"BlueColor"//Crosshair color Blue
	{
		"ControlName"			"SliderControl"
		"fieldName"				"BlueColor"
		"xpos"					"c-60"	[$WIN32WIDE]
		"xpos"					"r440"	[!$WIN32WIDE]
		"ypos"					"73"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"255"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"cl_crosshair_blue"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Blue"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"Thickness"//Thickness
	{
		"ControlName"			"SliderControl"
		"fieldName"				"Thickness"
		"xpos"					"c-60"	[$WIN32WIDE]
		"xpos"					"r440"	[!$WIN32WIDE]
		"ypos"					"93"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"1"
		"maxValue"				"5"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"cl_crosshair_thickness"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Thickness"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"Opacity"//Opacity
	{
		"ControlName"			"SliderControl"
		"fieldName"				"Opacity"
		"xpos"					"c-60"	[$WIN32WIDE]
		"xpos"					"r440"	[!$WIN32WIDE]
		"ypos"					"113"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"255"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"cl_crosshair_alpha"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Opacity"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"DynamicCrosshair"//Dynamic crosshair
	{
		"ControlName"			"SliderControl"
		"fieldName"				"DynamicCrosshair"
		"xpos"					"c-60"	[$WIN32WIDE]
		"xpos"					"r440"	[!$WIN32WIDE]
		"ypos"					"133"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"1"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"cl_crosshair_dynamic"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Dynamic Crosshair"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"NetGraph"//Network graph
	{
		"ControlName"			"SliderControl"
		"fieldName"				"NetGraph"
		"xpos"					"c-60"	[$WIN32WIDE]
		"xpos"					"r440"	[!$WIN32WIDE]
		"ypos"					"173"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"4"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"net_graph"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Network Graph"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"VerticalPosition"//Vertical position
	{
		"ControlName"			"SliderControl"
		"fieldName"				"VerticalPosition"
		"xpos"					"c-60"	[$WIN32WIDE]
		"xpos"					"r440"	[!$WIN32WIDE]
		"ypos"					"193"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"2000"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"net_graphheight"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Vertical Position"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"HorizontalPosition"//Horizontal position
	{
		"ControlName"			"SliderControl"
		"fieldName"				"HorizontalPosition"
		"xpos"					"c-60"	[$WIN32WIDE]
		"xpos"					"r440"	[!$WIN32WIDE]
		"ypos"					"213"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"600"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"net_graphpos"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Horizontal Position"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"DisplaySize"//Display size
	{
		"ControlName"			"SliderControl"
		"fieldName"				"DisplaySize"
		"xpos"					"c-60"	[$WIN32WIDE]
		"xpos"					"r440"	[!$WIN32WIDE]
		"ypos"					"233"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"1"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"net_graphproportionalfont"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Display Size"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"ShowColorBar"//Show interpolation color bar
	{
		"ControlName"			"SliderControl"
		"fieldName"				"ShowColorBar"
		"xpos"					"c-60"	[$WIN32WIDE]
		"xpos"					"r440"	[!$WIN32WIDE]
		"ypos"					"253"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"1"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"net_graphshowinterp"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Show Interpolation Bar"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"cl_interp_ratio"//LERP(cl_interp_ratio)
	{
		"ControlName"			"SliderControl"
		"fieldName"				"cl_interp_ratio"
		"xpos"					"c-60"	[$WIN32WIDE]
		"xpos"					"r440"	[!$WIN32WIDE]
		"ypos"					"293"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0.0"
		"maxValue"				"2.0"
		"stepSize"				"0.1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"cl_interp_ratio"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"LERP Ratio"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"cl_interp"//LERP(cl_interp)
	{
		"ControlName"			"SliderControl"
		"fieldName"				"cl_interp"
		"xpos"					"c-60"	[$WIN32WIDE]
		"xpos"					"r440"	[!$WIN32WIDE]
		"ypos"					"313"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0.00"
		"maxValue"				"0.10"
		"stepSize"				"0.001"
		"navUp"					""
		"navDown"				""
		"conCommand"			"cl_interp"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"LERP Value"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"SurvivorGlow"//Survivor glow
	{
		"ControlName"			"SliderControl"
		"fieldName"				"SurvivorGlow"
		"xpos"					"c-60"	[$WIN32WIDE]
		"xpos"					"r440"	[!$WIN32WIDE]
		"ypos"					"333"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"1"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"sv_disable_glow_survivors"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Survivor Glow"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"ItemGlow"//Item glow
	{
		"ControlName"			"SliderControl"
		"fieldName"				"ItemGlow"
		"xpos"					"c-60"	[$WIN32WIDE]
		"xpos"					"r440"	[!$WIN32WIDE]
		"ypos"					"353"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"1"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"sv_disable_glow_faritems"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Item Glow"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"ShowItemLocation"//Show item spawn location
	{
		"ControlName"			"SliderControl"
		"fieldName"				"ShowItemLocation"
		"xpos"					"c-60"	[$WIN32WIDE]
		"xpos"					"r440"	[!$WIN32WIDE]
		"ypos"					"393"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"1"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"director_debug_scavenge_items"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Item Location"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"NavMesh"//Show zombie navigation system
	{
		"ControlName"			"SliderControl"
		"fieldName"				"NavMesh"
		"xpos"					"c-60"	[$WIN32WIDE]
		"xpos"					"r440"	[!$WIN32WIDE]
		"ypos"					"413"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"1"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"nav_edit"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Nav Mesh"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"DirectorSystem"//Director system
	{
		"ControlName"			"SliderControl"
		"fieldName"				"DirectorSystem"
		"xpos"					"c-60"	[$WIN32WIDE]
		"xpos"					"r440"	[!$WIN32WIDE]
		"ypos"					"433"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"1"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"director_show_intensity"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Director System"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"FullBright"//Fullbright
	{
		"ControlName"			"SliderControl"
		"fieldName"				"FullBright"
		"xpos"					"c-60"	[$WIN32WIDE]
		"xpos"					"r440"	[!$WIN32WIDE]
		"ypos"					"453"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"1"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"mat_fullbright"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Full Bright"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

//Menu Kiri Bagian Bawah

//Menu Kanan Bagian Atas

	"GameVolume"//Game volume
	{
		"ControlName"			"SliderControl"
		"fieldName"				"GameVolume"
		"xpos"					"c180"	[$WIN32WIDE]
		"xpos"					"r200"	[!$WIN32WIDE]
		"ypos"					"13"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0.0"
		"maxValue"				"1.0"
		"stepSize"				"0.01"
		"navUp"					""
		"navDown"				""
		"conCommand"			"volume"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Game Volume"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"MusicVolume"//Music volume
	{
		"ControlName"			"SliderControl"
		"fieldName"				"MusicVolume"
		"xpos"					"c180"	[$WIN32WIDE]
		"xpos"					"r200"	[!$WIN32WIDE]
		"ypos"					"33"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0.0"
		"maxValue"				"1.0"
		"stepSize"				"0.01"
		"navUp"					""
		"navDown"				""
		"conCommand"			"snd_musicvolume"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Music Volume"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"ViewmodelFOV"//Viewmodel FOV
	{
		"ControlName"			"SliderControl"
		"fieldName"				"ViewmodelFOV"
		"xpos"					"c180"	[$WIN32WIDE]
		"xpos"					"r200"	[!$WIN32WIDE]
		"ypos"					"53"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"150"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"cl_viewmodelfovsurvivor"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Viewmodel FOV"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"FieldOfView"//Field of view
	{
		"ControlName"			"SliderControl"
		"fieldName"				"FieldOfView"
		"xpos"					"c180"	[$WIN32WIDE]
		"xpos"					"r200"	[!$WIN32WIDE]
		"ypos"					"73"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"75"
		"maxValue"				"120"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"fov_desired"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Field of View"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"ThirdPersonDistance"//Third person distance
	{
		"ControlName"			"SliderControl"
		"fieldName"				"ThirdPersonDistance"
		"xpos"					"c180"	[$WIN32WIDE]
		"xpos"					"r200"	[!$WIN32WIDE]
		"ypos"					"93"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"30"
		"maxValue"				"200"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"cam_idealdist"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Third Person Dist"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"FlashlightBrightness"//Flashlight brightness
	{
		"ControlName"			"SliderControl"
		"fieldName"				"FlashlightBrightness"
		"xpos"					"c180"	[$WIN32WIDE]
		"xpos"					"r200"	[!$WIN32WIDE]
		"ypos"					"133"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0.0"
		"maxValue"				"1.0"
		"stepSize"				"0.1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"r_flashlightconstant"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Brightness"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"ShadowDistance"//Shadow distance
	{
		"ControlName"			"SliderControl"
		"fieldName"				"ShadowDistance"
		"xpos"					"c180"	[$WIN32WIDE]
		"xpos"					"r200"	[!$WIN32WIDE]
		"ypos"					"153"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"3000"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"cl_max_shadow_renderable_dist"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Shadow Distance"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"FlashlightRange"//Flashlight range
	{
		"ControlName"			"SliderControl"
		"fieldName"				"FlashlightRange"
		"xpos"					"c180"	[$WIN32WIDE]
		"xpos"					"r200"	[!$WIN32WIDE]
		"ypos"					"173"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"750"
		"maxValue"				"6000"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"r_flashlightfar"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Flashlight Range"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"FlashlightFOV"//Flashlight FOV
	{
		"ControlName"			"SliderControl"
		"fieldName"				"FlashlightFOV"
		"xpos"					"c180"	[$WIN32WIDE]
		"xpos"					"r200"	[!$WIN32WIDE]
		"ypos"					"193"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"53"
		"maxValue"				"179"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"r_flashlightfov"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Flashlight FOV"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"GunRecoil"//Gun recoil
	{
		"ControlName"			"SliderControl"
		"fieldName"				"GunRecoil"
		"xpos"					"c180"	[$WIN32WIDE]
		"xpos"					"r200"	[!$WIN32WIDE]
		"ypos"					"233"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"1"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"z_gun_vertical_punch"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Gun Recoil"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"MuzzleFlash"//Muzzle flash
	{
		"ControlName"			"SliderControl"
		"fieldName"				"MuzzleFlash"
		"xpos"					"c180"	[$WIN32WIDE]
		"xpos"					"r200"	[!$WIN32WIDE]
		"ypos"					"253"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"1"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"r_flashlightmuzzleflash"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Muzzle Flash"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"DynamicFlashlight"//Dynamic flashlight (needs transparency mod to avoid beam jitter: root\materials\particle\beam_flashlight.vtf)
	{
		"ControlName"			"SliderControl"
		"fieldName"				"DynamicFlashlight"
		"xpos"					"c180"	[$WIN32WIDE]
		"xpos"					"r200"	[!$WIN32WIDE]
		"ypos"					"273"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"1"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"r_flashlight_attach_to_viewmodel"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Dynamic Flashlight"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"Rain"//Rain
	{
		"ControlName"			"SliderControl"
		"fieldName"				"Rain"
		"xpos"					"c180"	[$WIN32WIDE]
		"xpos"					"r200"	[!$WIN32WIDE]
		"ypos"					"313"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0.0"
		"maxValue"				"1.0"
		"stepSize"				"0.1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"r_RainParticleDensity"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Rain"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"Snow"//Snow
	{
		"ControlName"			"SliderControl"
		"fieldName"				"Snow"
		"xpos"					"c180"	[$WIN32WIDE]
		"xpos"					"r200"	[!$WIN32WIDE]
		"ypos"					"333"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"1"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"r_SnowParticles"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Snow"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"Fog"//Fog
	{
		"ControlName"			"SliderControl"
		"fieldName"				"Fog"
		"xpos"					"c180"	[$WIN32WIDE]
		"xpos"					"r200"	[!$WIN32WIDE]
		"ypos"					"353"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"1"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"fog_enable"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Fog"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"FogOverride"//Fog override (hidden)
	{
		"ControlName"			"SliderControl"
		"fieldName"				"FogOverride"
		"xpos"					"c180"	[$WIN32WIDE]
		"xpos"					"r200"	[!$WIN32WIDE]
		"ypos"					"999"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"1"
		"maxValue"				"1"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"fog_override"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Fog Override"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"ColorCorrection"//Color correction filter
	{
		"ControlName"			"SliderControl"
		"fieldName"				"ColorCorrection"
		"xpos"					"c180"	[$WIN32WIDE]
		"xpos"					"r200"	[!$WIN32WIDE]
		"ypos"					"373"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"1"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"mat_colorcorrection"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Color Filter"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"RenderDistance"//Game render distance
	{
		"ControlName"			"SliderControl"
		"fieldName"				"RenderDistance"
		"xpos"					"c180"	[$WIN32WIDE]
		"xpos"					"r200"	[!$WIN32WIDE]
		"ypos"					"393"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"-1"
		"maxValue"				"999999"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"r_farz"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Render Distance"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"ModelInspection"//Model inspection
	{
		"ControlName"			"SliderControl"
		"fieldName"				"ModelInspection"
		"xpos"					"c180"	[$WIN32WIDE]
		"xpos"					"r200"	[!$WIN32WIDE]
		"ypos"					"413"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"1"
		"maxValue"				"2"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"r_drawothermodels"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Model Inspection"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"ShowClipBrushes"//Show invisible walls (clip brushes)
	{
		"ControlName"			"SliderControl"
		"fieldName"				"ShowClipBrushes"
		"xpos"					"c180"	[$WIN32WIDE]
		"xpos"					"r200"	[!$WIN32WIDE]
		"ypos"					"433"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"2"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"r_drawclipbrushes"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Show Clip Brushes"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

	"RagdollLimit"//Ragdoll limit
	{
		"ControlName"			"SliderControl"
		"fieldName"				"RagdollLimit"
		"xpos"					"c180"	[$WIN32WIDE]
		"xpos"					"r200"	[!$WIN32WIDE]
		"ypos"					"453"
		"zpos"					"3"
		"wide"					"190"
		"tall"					"15"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"minValue"				"0"
		"maxValue"				"75"
		"stepSize"				"1"
		"navUp"					""
		"navDown"				""
		"conCommand"			"cl_ragdoll_maxcount"
		"inverseFill"			"0"

		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"tall"					"15"
			"visible"				"1"
			"enabled"				"1"
			"labelText"				"Ragdoll Limit"
			"style"					"DefaultButton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
		}
	}

//Right menu bottom
	
	"BtnAddons"//Third-party addons
	{
		"ControlName"			"L4D360HybridButton"
		"fieldName"				"BtnAddons"
		"xpos"					"25"
		"ypos"					"440"
		"wide"					"220"	[$WIN32]
		"wide"					"180"	[$X360]
		"tall"					"20"
		"autoResize"			"1"
		"pinCorner"				"0"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"navRight"				"SldGameVolume"
		"navUp"					"BtnStatsAndAchievements"
		"navDown"				"BtnAudio1"
		"tooltiptext"			"#L4D360UI_Extras_Addons_Tip"
		"labelText"				"Workshop Addons" [!$RUSSIAN]
		"style"					"MainMenuButton"
		"command"				"Addons"
		"ActivationType"		"1"
		"allcaps"			"1"
		"zpos"				"3"
	}


	"BtnReturnToGame"//Return to game
	{
		"ControlName"			"L4D360HybridButton"
		"fieldName"				"BtnReturnToGame"
		"xpos"					"25"
		"ypos"					"135"
		"wide"					"220"	[$WIN32]
		"wide"					"180"	[$X360]
		"tall"					"20"
		"autoResize"			"1"
		"pinCorner"				"0"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"1"
		"navUp"					"BtnExitToMainMenu"
		"navDown"				"BtnGoIdle"
		"labelText"				"#L4D360UI_InGameMainMenu_ReturnToGame"
		"tooltiptext"			"#L4D360UI_InGameMainMenu_ReturnToGame_Tip"
		"style"					"MainMenuButton"
		"command"				"ReturnToGame"
		"ActivationType"		"1"
	}

	"BtnGoIdle"//Go idle
	{
		"ControlName"			"L4D360HybridButton"
		"fieldName"				"BtnGoIdle"
		"xpos"					"25"
		"ypos"					"160"
		"wide"					"220"	[$WIN32]
		"wide"					"180"	[$X360]
		"tall"					"20"
		"autoResize"			"1"
		"pinCorner"				"0"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"1"
		"navUp"					"BtnReturnToGame"
		"navDown"				"BtnCallAVote"
		"labelText"				"#L4D360UI_InGameMainMenu_GoIdle"
		"tooltiptext"			"#L4D360UI_InGameMainMenu_GoIdle_Tip"
		"disabled_tooltiptext"	"#L4D360UI_InGameMainMenu_GoIdle_Disabled"
		"style"					"MainMenuButton"
		"command"				"GoIdle"
		"ActivationType"		"1"
	}

	"BtnCallAVote"//Call a vote
	{
		"ControlName"			"L4D360HybridButton"
		"fieldName"				"BtnCallAVote"
		"xpos"					"25"
		"ypos"					"185"
		"wide"					"100"	[$WIN32]
		"wide"					"100"	[$X360]
		"tall"					"20"
		"autoResize"			"1"
		"pinCorner"				"0"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"navUp"					"BtnGoIdle"
		"navDown"				"BtnInviteFriends"
		"labelText"				"#L4D360UI_InGameMainMenu_CallAVote"
		"tooltiptext"			"#L4D360UI_InGameMainMenu_CallAVote_Tip"
		"disabled_tooltiptext" "#L4D360UI_InGameMainMenu_CallAVote_Tip"
		"style"					"MainMenuButton"
		"command" 				"FlmVoteFlyout"
		"ActivationType"		"1"
	}

	"BtnInviteFriends"//Invite friends
	{
		"ControlName"			"L4D360HybridButton"
		"fieldName"				"BtnInviteFriends"
		"xpos"					"25"
		"ypos"					"210"
		"wide"					"220"	[$WIN32]
		"wide"					"180"	[$X360]
		"tall"					"20"
		"autoResize"			"1"
		"pinCorner"				"0"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"navUp"					"BtnCallAVote"
		"navDown"				"BtnLeaderboard"
		"labelText"				"#L4D360UI_Lobby_InviteFriends"		[$WIN32]
		"tooltiptext"			"#L4D360UI_Lobby_InviteFriends_Tip"	[$WIN32]
		"labelText"				"#L4D360UI_InviteUIOptions"			[$X360]
		"tooltiptext"			"#L4D360UI_InviteUIOptions_Tip"		[$X360]
		"style"					"MainMenuButton"
		"ActivationType"		"1"
		"command"				"InviteUI_Steam"		[$WIN32]
		"command"				"FlmInviteFriends"		[$X360]
	}
	"FlmInviteFriends" [$X360]
	{
		"ControlName"			"FlyoutMenu"
		"fieldName"				"FlmInviteFriends"
		"visible"				"0"
		"wide"					"0"
		"tall"					"0"
		"zpos"					"3"
		"InitialFocus"			"BtnPlayers"
		"ResourceFile"			"resource/UI/L4D360UI/DropDownInviteLive.res"
	}
	
	"BtnLeaderboard"//Leaderboards
	{
		"ControlName"			"L4D360HybridButton"
		"fieldName"				"BtnLeaderboard"
		"xpos"					"25"
		"ypos"					"235"
		"wide"					"220"	[$WIN32]
		"wide"					"180"	[$X360]
		"tall"					"20"	
		"autoResize"			"1"		
		"pinCorner"				"0"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"navUp"					"BtnInviteFriends"
		"navDown"				"BtnStatsAndAchievements"
		"labelText"				"#L4D360UI_Leaderboard_Title"
		"tooltiptext"			"#L4D360UI_MainMenu_SurvivalLeaderboards_Tip"
		"style"					"MainMenuButton"
		"command"				"Leaderboards_"
		"ActivationType"		"1"
	}
	
	"BtnStatsAndAchievements"//Stats and Achievements
	{
		"ControlName"			"L4D360HybridButton"
		"fieldName"				"BtnStatsAndAchievements"
		"xpos"					"25"
		"ypos"					"260"
		"wide"					"220"	[$WIN32]
		"wide"					"180"	[$X360]
		"tall"					"20"
		"autoResize"			"1"
		"pinCorner"				"0"
		"visible"				"1"
		"enabled"				"1"		[!$X360GUEST]
		"enabled"				"0"		[$X360GUEST]
		"tabPosition"			"0"
		"navUp"					"BtnLeaderboard"
		"navDown"				"BtnOptions"
		"labelText"				"#L4D360UI_MainMenu_StatsAndAchievements"
		"tooltiptext"			"#L4D360UI_MainMenu_PCStatsAndAchievements_Tip"	[$WIN32]
		"tooltiptext"			"#L4D360UI_MainMenu_StatsAndAchievements_Tip"	[$X360]
		"style"					"MainMenuButton"
		"command"				"StatsAndAchievements"
		"ActivationType"		"1"
		"EnableCondition"		"Never" [$DEMO]
	}

	"BtnOptions"//Options
	{
		"ControlName"			"L4D360HybridButton"
		"fieldName"				"BtnOptions"
		"xpos"					"25"
		"ypos"					"285"
		"wide"					"100"
		"wide"					"100"
		"tall"					"20"
		"autoResize"			"1"
		"pinCorner"				"0"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"navUp"					"BtnStatsAndAchievements"
		"navDown"				"BtnExitToMainMenu"
		"labelText"				"#L4D360UI_MainMenu_Options"
		"tooltiptext"			"#L4D360UI_MainMenu_Options_Tip"
		"style"					"MainMenuButton"
		"command"				"FlmOptionsFlyout"
		"ActivationType"		"1"
	}

	"BtnExitToMainMenu"//Exit to main menu
	{
		"ControlName"			"L4D360HybridButton"
		"fieldName"				"BtnExitToMainMenu"
		"xpos"					"25"
		"ypos"					"322"
		"wide"					"220"	[$WIN32]
		"wide"					"180"	[$X360]
		"tall"					"20"
		"autoResize"			"1"
		"pinCorner"				"0"
		"visible"				"1"
		"enabled"				"1"
		"tabPosition"			"0"
		"navUp"					"BtnOptions"
		"navDown"				"BtnReturnToGame"
		"labelText"				"#L4D360UI_InGameMainMenu_ExitToMainMenu"
		"tooltiptext"			"#L4D360UI_InGameMainMenu_ExitToMainMenu_Tip"
		"style"					"MainMenuButton"
		"command"				"ExitToMainMenu"
		"ActivationType"		"1"
	}

	"FlmOptionsFlyout"
	{
		"ControlName"			"FlyoutMenu"
		"fieldName"				"FlmOptionsFlyout"
		"visible"				"0"
		"wide"					"0"
		"tall"					"0"
		"zpos"					"3"
		"InitialFocus"			"BtnVideo" [$WIN32]
		"InitialFocus"			"BtnAudioVideo" [$X360]
		"ResourceFile"			"resource/UI/L4D360UI/OptionsFlyout.res"		[$WIN32]
		"ResourceFile"			"resource/UI/L4D360UI/OptionsFlyoutIngame.res"	[$X360]
	}
	
	"FlmOptionsGuestFlyout"
	{
		"ControlName"			"FlyoutMenu"
		"fieldName"				"FlmOptionsGuestFlyout"
		"visible"				"0"
		"wide"					"0"
		"tall"					"0"
		"zpos"					"3"
		"InitialFocus"			"BtnAudioVideo"
		"ResourceFile"			"resource/UI/L4D360UI/OptionsGuestFlyout.res"
	}

	"FlmVoteFlyout"
	{
		"ControlName"			"FlyoutMenu"
		"fieldName"				"FlmVoteFlyout"
		"visible"				"0"
		"wide"					"0"
		"tall"					"0"
		"zpos"					"3"
		"InitialFocus"			"BtnReturnToLobby"
		"ResourceFile"			"resource/UI/L4D360UI/InGameVoteFlyout.res"
	}
	
	"FlmVoteFlyoutVersus"
	{
		"ControlName"		"FlyoutMenu"
		"fieldName"			"FlmVoteFlyoutVersus"
		"visible"			"0"
		"wide"				"0"
		"tall"				"0"
		"zpos"				"3"
		"InitialFocus"		"BtnReturnToLobby"
		"ResourceFile"		"resource/UI/L4D360UI/InGameVoteFlyoutVersus.res"
	}
	
	"FlmVoteFlyoutSurvival"
	{
		"ControlName"		"FlyoutMenu"
		"fieldName"			"FlmVoteFlyoutSurvival"
		"visible"			"0"
		"wide"				"0"
		"tall"				"0"
		"zpos"				"3"
		"InitialFocus"		"BtnReturnToLobby"
		"ResourceFile"		"resource/UI/L4D360UI/InGameVoteFlyoutSurvival.res"
	}

	"FlmVoteFlyoutVersusSurvival"
	{
		"ControlName"		"FlyoutMenu"
		"fieldName"			"FlmVoteFlyoutVersusSurvival"
		"visible"			"0"
		"wide"				"0"
		"tall"				"0"
		"zpos"				"3"
		"InitialFocus"		"BtnReturnToLobby"
		"ResourceFile"		"resource/UI/L4D360UI/InGameVoteFlyoutVersusSurvival.res"
	}

	"FlmVoteFlyoutSurvivalSolo"
	{
		"ControlName"		"FlyoutMenu"
		"fieldName"			"FlmVoteFlyoutSurvivalSolo"
		"visible"			"0"
		"wide"				"0"
		"tall"				"0"
		"zpos"				"3"
		"InitialFocus"		"BtnReturnToLobby"
		"ResourceFile"		"resource/UI/L4D360UI/InGameVoteFlyoutSurvivalSolo.res"
	}
}

