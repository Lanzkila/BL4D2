"Resource/UI/FullscreenSurvivalModeScoreboard.res"
{
	"fullscreen_survival_scoreboard"
	{
		"ControlName"	"CFullscreenSurvivalModeScoreboard"
		"fieldName"	"fullscreen_survival_scoreboard"
		"xpos"	"0"
		"ypos"	"0"
		"wide"	"f0"
		"tall"	"480"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"0"
		"enabled"	"1"
		"tabPosition"	"0"
		"PaintBackgroundType"	"2"
	}
	
	"ImgBackground"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"ImgBackground"
		"visible"	"0"
		"enabled"	"0"
		//"fillColor"	"0 0 0 230"
	}

	"ScoreboardImgBackground"
	{
		"ControlName"	"ImagePanel"
		"fieldName"	"ScoreboardImgBackground"
		"visible"	"0"
		"enabled"	"0"
		//"fillColor"	"0 0 0 100"
	}

	"StatsBG"
	{
		"ControlName"	"EditablePanel"
		"fieldName"	"StatsBG"
		"xpos"	"c-196"
		"ypos"	"130"
		"wide"	"392"
		"tall"	"150"
		"autoResize"	"0"
		"pinCorner"	"0"
		"visible"	"1"
		"enabled"	"1"
		"bgcolor_override"	"0 0 0 230"
		"PaintBackgroundType"	"2"
	}

	"CSurvivalModeScoreboard"
	{
		"ControlName"	"CSurvivalModeScoreboard"
		"fieldName"	"SurvivalModeScoreboard"
		"xpos"	"c-196"
		"ypos"	"130"	[$WIN32]
		"ypos"	"135"	[$X360]
		"wide"	"392"
		"tall"	"150"
		"visible"	"1"
		"enabled"	"1"
		
		"if_split_screen_active"
 		{
			"ypos"	"180"
  		}
  		
  		"if_split_screen_vertical"
  		{
  			"ypos"	"260"
  		}
	}
}
