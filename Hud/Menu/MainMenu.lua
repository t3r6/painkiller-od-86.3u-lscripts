MainMenu =
{
	firstTimeShowItems = 80,

	bgStartFrame = { 120, 243, 267 },
	bgEndFrame   = { 180, 266, 291 },

	textColor	= R3D.RGBA( 100, 100, 100, 255 ),
	disabledColor = R3D.RGBA( 155, 155, 155, 255 ),

	fontBigTex  = "HUD/font_texturka_alpha",
	fontSmallTex  = "HUD/font_texturka_alpha",
	descColor	= R3D.RGB( 255, 255, 255 ),

	useItemBG = true,

	items		=
	{
		SignAPact =
		{
			text = TXT.Menu.SignAPact,
			desc = TXT.MenuDesc.SignAPact,
			x	 = -1,
			y	 = 210,
			action = "PainMenu:SignAPact(1,true)",
			sndLightOn = "menu/menu/option-light-on_main",
--			disabled = 1,
		},

		LoadGame =
		{
			text = TXT.Menu.LoadGame,
			desc = TXT.MenuDesc.LoadGame,
			x	 = -1,
			y	 = 290,
			action = "PainMenu:ActivateScreen(LoadSaveMenu)",
--			disabled = 1,
			sndLightOn = "menu/menu/option-light-on_main2",
		},

		Multiplayer =
		{
			text = TXT.Menu.Multiplayer,
			desc = TXT.MenuDesc.Multiplayer,
			x	 = -1,
			y	 = 370,
			action = "PainMenu:ActivateScreen(MultiplayerMenu)",
			sndLightOn = "menu/menu/option-light-on_main3",
--			disabled = 1,
		},

		Options =
		{
			text = TXT.Menu.Options,
			desc = TXT.MenuDesc.Options,
			x	 = -1,
			y	 = 450,
			action = "PainMenu:ActivateScreen(OptionsMenu)",
			sndLightOn = "menu/menu/option-light-on_main4",
		},

		Quit =
		{
			text = TXT.Menu.Quit,
			desc = TXT.MenuDesc.Quit,
			x	 = -1,
			y	 = 530,
			action = "PainMenu:AskYesNo( Languages.Texts[469], 'PMENU.ResumeSounds(); SOUND.StopAllSounds(); Exit()', 'PainMenu:ActivateScreen(MainMenu)' )",
			sndLightOn = "menu/menu/option-light-on_main5",
		},

		BackButton =
		{
			text = TXT.Menu.Return,
			desc = TXT.MenuDesc.Return,
			textColor	= R3D.RGBA( 255, 255, 255, 255 ),
			x	 = 72,
			y	 = 640,
			fontBigSize = 36,
			align = MenuAlign.Left,
			inGameOnly = 1,
			action = "PainMenu:ReturnToGame()",
			useItemBG = false,
		},

		BackToMap =
		{
			text = TXT.Menu.ReturnToMap,
			desc = TXT.MenuDesc.ReturnToMap,
			textColor	= R3D.RGBA( 255, 255, 255, 255 ),
			x	 = 952,
			y	 = 640,
			fontBigSize = 36,
			align = MenuAlign.Right,
			inGameOnly = 1,
			action = "PainMenu:AskReturnToMap()",
			useItemBG = false,
		},

		Disconnect =
		{
			text = TXT.Menu.Disconnect,
			desc = TXT.MenuDesc.Disconnect,
			textColor = R3D.RGBA( 255, 255, 255, 255 ),
			x	 = 952,
			y	 = 640,
			fontBigSize = 36,
			align = MenuAlign.Right,
			inGameOnly = 1,
			action = "Game:Disconnect(); PainMenu:ActivateScreen(MainMenu)",
			useItemBG = false,
		},

		Spectate =
		{
			text = TXT.Menu.Spectate,
			desc = TXT.MenuDesc.Spectate,
			textColor = R3D.RGBA( 255, 255, 255, 255 ),
			x	 = -1,
			y	 = 640,
			fontBigSize = 36,
			inGameOnly = 1,
			action = "Console:Cmd_SPECTATOR(1); PMENU.ResumeSounds(); PMENU.ReturnToGame(); PainMenu:ReloadBrightskins()",
			useItemBG = false,
		},

		Credits =
		{
			text = TXT.Menu.Credits,
			desc = TXT.MenuDesc.Credits,
			textColor	= R3D.RGBA( 255, 255, 255, 255 ),
			x	 = -1,
			y	 = 640,
			fontBigSize = 36,
			action = "PMENU.ShowCredits()",
			useItemBG = false,
		},

	}
}
