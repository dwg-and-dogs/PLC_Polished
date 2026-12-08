RuinsOfAlphKabutoWordRoom_MapScriptHeader:
	def_scene_scripts

	def_callbacks

	def_warp_events
	warp_event 16, 12, RUINS_OF_ALPH_KABUTO_CHAMBER, 3
	warp_event 17, 12, RUINS_OF_ALPH_KABUTO_CHAMBER, 3
	warp_event 2, 0, RUINS_OF_ALPH_KABUTO_ITEM_ROOM, 1
	warp_event 3, 0, RUINS_OF_ALPH_KABUTO_ITEM_ROOM, 2

	def_coord_events

	def_bg_events

	def_object_events
	object_event 16,  8, SPRITE_KIMONO_GIRL, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, KabutoWordKimonoGirlScript, EVENT_SET_DVS_1
	

	object_const_def
	const KABUTO_WORD_ROOM_KIMONO_GIRL
		
KabutoWordKimonoGirlScript:
	faceplayer
	opentext
	checkevent EVENT_SET_DVS_1
	iftrue_jumptext AlphRuinsGreatnessLiesWithinText 
	checkevent EVENT_BEAT_KROMA
	iftrue .SettingDVsOptions
	writetext KromaExplainsHiddenPowerText
	waitbutton
	closetext	
	winlosstext KromaBattleText, KromaBattleText 
	setlasttalked KABUTO_WORD_ROOM_KIMONO_GIRL
	loadtrainer KIMONO_GIRL_1, KROMA
	loadvar VAR_BATTLETYPE, BATTLETYPE_CANLOSE
	startbattle
	reloadmapafterbattle
	setevent EVENT_BEAT_KROMA



.SettingDVsOptions:
	opentext
	checkevent EVENT_SET_DVS_1
	iftrue_jumptext AlphRuinsGreatnessLiesWithinText
	writetext AlphRuinsWhatPotentialText
	promptbutton
	farscall KimonoHiddenPowerScript
	iffalse_jumptext AlphRuinsDV_Setting_CancelText
	ifequal 1, .Egg
	setevent EVENT_SET_DVS_1
	writetext DVChangeConfirmedText_AlphRuins
	waitbutton
	closetext
	end

.Egg:
	jumptext AlphRuinsDV_Setting_EggText

DVChangeConfirmedText_AlphRuins:
	text "The transformation"
	line "is complete!"
	
	para "Your #mon has"
	line "unlocked its true"
	cont "potential!"
	done

AlphRuinsDV_Setting_CancelText:
	text "Greatness lies"
	line "within - if you"
	para "have the courage"
	line "to show it!"
	done

AlphRuinsGreatnessLiesWithinText:
	text "Greatness lies"
	line "within!"
	
	para "Be on the lookout"
	line "for my sisters."
	done	
	
AlphRuinsDV_Setting_EggText:
	text "That's only an"
	line "egg! Give it time"
	cont "to grow."
	done

KromaExplainsHiddenPowerText:
	text "Well done to have"
	line "discovered this"
	cont "secret chamber."
	
	para "Some would rather"
	line "turn away from"
	para "history than see"
	line "what lies within."
	
	para "You contain mult-"
	line "itudes."
	
	para "Good and evil,"
	line "day and night,"
	cont "past and future,"
	
	para "it's up to you to"
	line "decide what to"
	cont "express."
	
	para "#mon can be"
	line "made sensitive to"
	para "parts of their"
	line "lineages."
	
	para "Confused? I think"
	line "it's best if I"
	para "demonstrate with"
	line "a battle."
	done

KromaBattleText:
	text "Were you watching"
	line "closely?"
	done

AlphRuinsWhatPotentialText:
	text "Which #mon's"
	line "potential would"
	cont "you like to"
	cont "express?"
	done
