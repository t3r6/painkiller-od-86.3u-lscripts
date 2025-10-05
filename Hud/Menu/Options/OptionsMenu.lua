OptionsMenu =
{
	bgStartFrame = { 120, 243, 268 },
	bgEndFrame   = { 180, 267, 291 },

	firstTimeShowItems = 80,

	backAction = "PainMenu:ChangeLanguage(); PainMenu:ActivateScreen(MainMenu)",

	textColor	= R3D.RGBA( 100, 100, 100, 255 ),
	disabledColor = R3D.RGBA( 155, 155, 155, 255 ),

	fontBigTex  = "HUD/font_texturka_alpha",
	fontSmallTex  = "HUD/font_texturka_alpha",
	descColor	= R3D.RGB( 255, 255, 255 ),

	useItemBG = true,

	items =
	{
		ConfigureControls =
		{
			text = TXT.Menu.Controls,
			desc = TXT.MenuDesc.Controls,
			x	 = -1,
			y	 = 230,
			action = "PainMenu:ChangeLanguage(); PainMenu:ActivateScreen(ControlsConfig)"
		},

		ConfigureHUD =
		{
			text = TXT.Menu.HUD,
			desc = TXT.MenuDesc.HUD,
			x	 = -1,
			y	 = 310,
			action = "PainMenu:ChangeLanguage(); PainMenu:ActivateScreen(HUDConfig)"
		},

		SoundOptions =
		{
			text = TXT.Menu.Sound,
			desc = TXT.MenuDesc.Sound,
			x	 = -1,
			y	 = 390,
			action = "PainMenu:ChangeLanguage(); PainMenu:ActivateScreen(SoundOptions)"
		},

		VideoOptions =
		{
			text = TXT.Menu.Video,
			desc = TXT.MenuDesc.Video,
			x	 = -1,
			y	 = 470,
			action = "PainMenu:ChangeLanguage(); PainMenu:ActivateScreen(VideoOptions)"
		},

		Language =
		{
			type = MenuItemTypes.TextButtonEx,
			text = TXT.Menu.Language,
			desc = TXT.MenuDesc.Language,
			textColor = R3D.RGBA( 255, 255, 255, 255 ),
			option = "Language",
			values = { "english", "french", "german", "italian", "spanish", "polish", "russian" },
			visible = { "English", "French", "German", "Italian", "Spanish", "Polish", "Russian" },
			x	 = -1,
			y	 = 560,
			fontBigSize = 36,
			action = "",
			useItemBG = false
		}
	}
}
