TinTowerOld3F_MapScriptHeader:
	def_scene_scripts
	
	def_callbacks
	callback MAPCALLBACK_TILES, TinTowerOld3FCallback

	def_warp_events
	warp_event 1, 15, TIN_TOWER_OLD_2F, 2 ; stairs down to the second floor 
	
	warp_event 1, 1, TIN_TOWER_OLD_2F, 3 ; STAIRS
	warp_event 4, 5, TIN_TOWER_OLD_2F, 4 ; HOLE

	def_coord_events
	coord_event 6, 10, 0, TT3F_CCW_Bottom_Trigger
	coord_event 6, 10, 1, TT3F_CW_Bottom_Trigger
	
	coord_event 10, 9, 0, TT3F_CCW_Right_Trigger  
	coord_event 10, 9, 1, TT3F_CW_Right_Trigger 
	
	coord_event 8, 4, 0, TT3F_CCW_Top_Trigger 
	coord_event 8, 4, 1, TT3F_CW_Top_Trigger 
	
	coord_event 5, 7, 0, TT3F_CCW_Left_Trigger 
	coord_event 5, 7, 1, TT3F_CW_Left_Trigger

	def_bg_events



	def_object_events
	object_event 12, 14, SPRITE_MON_ICON, SPRITEMOVEDATA_POKEMON, 0, TYPHLOSION, -1, -1, PAL_NPC_PURPLE, OBJECTTYPE_SCRIPT, 0, TinTowerHTyphlosionScript, -1
	object_event 14, 7, SPRITE_SAGE, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_GENERICTRAINER, 1, GenericTrainerSageJeffrey, -1
	object_event  10, 1, SPRITE_SAGE, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, 0, OBJECTTYPE_GENERICTRAINER, 1, GenericTrainerSagePing, -1
	object_event  2, 3, SPRITE_SAGE, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, 0, OBJECTTYPE_GENERICTRAINER, 2, GenericTrainerSageJin, -1
	object_event 12, 13, SPRITE_SAMSARA, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, TinTower3FSamsaraScript, -1 ; party is done


TinTowerOld3FCallback:
	checkevent EVENT_BLUE_TIN_TOWER
	iffalse .ChangeRed
	changeblock 6, 6, $30
	changeblock 8, 6, $31
	checkevent EVENT_BLUE_TIN_TOWER
	iftrue .Done2
.ChangeRed:
	changeblock 6, 6, $2E
	changeblock 8, 6, $2F
.Done2:
	endcallback
	

TT3F_CCW_Bottom_Trigger:
	pause 30
	playsound SFX_FORESIGHT
	waitsfx
	applymovement PLAYER, Player_CCW_Bottom_Move
	pause 30
	setscene $1
	setevent EVENT_BLUE_TIN_TOWER
	reloadmap
	special RestartMapMusic
	end

TT3F_CW_Bottom_Trigger:
	pause 30
	playsound SFX_FORESIGHT
	waitsfx
	applymovement PLAYER, Player_CW_Bottom_Move
	pause 30
	setscene $0
	clearevent EVENT_BLUE_TIN_TOWER
	reloadmap
	special RestartMapMusic
	end

Player_CCW_Bottom_Move:
	step_up
	step_right
	step_right
	step_right
	step_right
	step_right
	step_end
	
Player_CW_Bottom_Move:
	step_up
	step_up
	step_up
	step_left
	step_left
	step_end

TT3F_CCW_Right_Trigger:
	pause 30
	playsound SFX_FORESIGHT
	waitsfx
	applymovement PLAYER, Player_CCW_Right_Move
	pause 30
	setscene $1
	setevent EVENT_BLUE_TIN_TOWER
	reloadmap
	special RestartMapMusic
	end
	
TT3F_CW_Right_Trigger:
	pause 30
	playsound SFX_FORESIGHT
	waitsfx
	applymovement PLAYER, Player_CW_Right_Move
	pause 30
	setscene $0
	clearevent EVENT_BLUE_TIN_TOWER
	reloadmap
	special RestartMapMusic
	end

Player_CCW_Right_Move: 
	step_left
	step_up
	step_up
	step_up
	step_up
	step_left
	step_up
	step_up
	step_end
	
Player_CW_Right_Move:
	step_left
	step_left
	step_left
	step_left
	step_down
	step_down
	step_end



TT3F_CCW_Top_Trigger:
	pause 30
	playsound SFX_FORESIGHT
	waitsfx
	applymovement PLAYER, Player_CCW_Top_Move
	pause 30
	setscene $1
	setevent EVENT_BLUE_TIN_TOWER
	reloadmap
	special RestartMapMusic
	end
	
TT3F_CW_Top_Trigger:
	pause 30
	playsound SFX_FORESIGHT
	waitsfx
	applymovement PLAYER, Player_CW_Top_Move
	pause 30
	setscene $0
	clearevent EVENT_BLUE_TIN_TOWER
	reloadmap
	special RestartMapMusic
	end

Player_CCW_Top_Move:
	step_down
	step_left
	step_left	
	step_down
	step_down
	step_left
	step_left
	step_end

	
Player_CW_Top_Move:
	step_down
	step_right
	step_down
	step_down
	step_down
	step_down
	step_right
	step_right
	step_end

TT3F_CCW_Left_Trigger:
	pause 30
	playsound SFX_FORESIGHT
	waitsfx
	applymovement PLAYER, Player_CCW_Left_Move
	pause 30
	setscene $1
	setevent EVENT_BLUE_TIN_TOWER
	reloadmap
	special RestartMapMusic
	end
	
TT3F_CW_Left_Trigger:
	pause 30
	playsound SFX_FORESIGHT
	waitsfx
	applymovement PLAYER, Player_CW_Left_Move
	pause 30
	setscene $0
	clearevent EVENT_BLUE_TIN_TOWER
	reloadmap
	special RestartMapMusic
	end

Player_CCW_Left_Move:
	step_right
	step_down
	step_down
	step_down
	step_down
	step_end
	
Player_CW_Left_Move:
	step_right
	step_up
	step_up
	step_up
	step_right
	step_right
	step_up
	step_up
	step_end


GenericTrainerSageJeffrey:
    generictrainer SAGE, JEFFREY, EVENT_BEAT_SAGE_JEFFREY, SageJeffreySeenText, SageJeffreyBeatenText

    text "He must not be"
	line "allowed to dest-"
	cont "roy all that our"
	cont "ancestors know!"
    done

SageJeffreySeenText:
    text "Vesper says his"
	line "ascension will"
	cont "bring a new era"
	cont "of progress."
	
	para "But if we abandon"
	line "our traditions, "
	cont "do we not lose"
	cont "their wisdom?"
    done

SageJeffreyBeatenText:
    text "He must not be"
	line "allowed to dest-"
	cont "roy all that our"
	cont "ancestors know!"
    done
	
	

GenericTrainerSagePing:
    generictrainer SAGE, PING, EVENT_BEAT_SAGE_PING, SagePingSeenText, SagePingBeatenText

    text "Of course not!"
	line "Divinity is not"
	cont "immortality, it"
	para "is in the eternal"
	line "relationship bet-"
	cont "ween mortals!"
    done

SagePingSeenText:
    text "The Emperor has"
	line "always been a "
	para "sacred bridge"
	line "between heaven"
	cont "and earth."
	
	para "But can divinity"
	line "reside in a "
	cont "mortal body?"
    done

SagePingBeatenText:
   text "Of course not!"
	line "Divinity is not"
	cont "immortality, it"
	para "is in the eternal"
	line "relationship bet-"
	cont "ween mortals!"
    done


GenericTrainerSageJin:
    generictrainer SAGE, JIN, EVENT_BEAT_SAGE_JIN, SageJinSeenText, SageJinBeatenText

    text "Yes, I see!"
	
	para "If he climbs"
	line "too high, he"
	cont "may cause it to"
	cont "crumble down!"
    done

SageJinSeenText:
    text "Vesper's ambition"
	line "to rise above"
	cont "nature itself:"
	
	para "does it upset the"
	line "delicate balance"
	cont "that sustains us?"
	done

SageJinBeatenText:
    text "Yes, I see!"
	
	para "If he climbs too"
	line "high, he'll cause"
	cont "it to crumble!"
    done


TinTower3FSamsaraScript:
	faceplayer
	opentext
	checkevent EVENT_BEAT_SAMSARA
	iftrue_jumpopenedtext SamsaraAfterText 
	checkevent EVENT_BEAT_SAGE_JEFFREY
	iffalse_jumpopenedtext TinTower3FStudyHarderText;
	checkevent EVENT_BEAT_SAGE_PING
	iffalse_jumpopenedtext TinTower3FStudyHarderText;
	checkevent EVENT_BEAT_SAGE_JIN
	iffalse_jumpopenedtext TinTower3FStudyHarderText;
	writetext SamsaraIntroText
	waitbutton
	closetext
	winlosstext SamsaraWinLossText, 0
	; START 
	readdifficultymode
	ifequal DIFFICULTY_EASY, .easy
	ifequal DIFFICULTY_HARD, .hard
	loadtrainer SAMSARA, SAMSARA_NORMAL
	sjump .startbattle
.easy:
	loadtrainer SAMSARA, SAMSARA_EASY
	sjump .startbattle
.hard:
	loadtrainer SAMSARA, SAMSARA_HARD
.startbattle:	
	; END
	startbattle
	reloadmapafterbattle
	setevent EVENT_BEAT_SAMSARA
	opentext
	writetext SamsaraTakeHeavensBadgeText
	waitbutton
	badgepic HEAVENSBADGE
	writetext ReceivedHeavensBadgeText
	givetmhm HM_SURF
	playsound SFX_GET_BADGE
	waitsfx
	setflag ENGINE_THUNDERBADGE
	levelcap LEVEL_CAP_DOCKS
	closebadgepic
	writetext SamsaraHeavensBadgeText
	waitbutton
	verbosegivetmhm TM_SHADOW_CLAW
	jumpopenedtext SamsaraAfterText


TinTower3FStudyHarderText:
	text "You would like to"
	line "leave the city?"
	
	para "As the chief"
	line "Chronicler, I"
	cont "protect it."
	
	para "If I help you,"
	line "more may leave,"
	cont "putting us in an"
	cont "even worse spot."
	
	para "The sages and I"
	line "are in a crisis."
	
	para "Can you help us"
	line "resolve it?"
	
	para "Meet with all"
	line "three, then come"
	cont "back to me."
	done


SamsaraTakeHeavensBadgeText:
	text "Now, take this"
	line "Heavens Badge."
	done

ReceivedHeavensBadgeText:
	text "<PLAYER> received"
	line "the Heavens Badge."
	done

SamsaraHeavensBadgeText:
	text "It symbolizes the"
	line "duality present"
	cont "in all things."
	
	para "Oh, and this TM"
	line "is also from me."
	para "It's a reminder"
	line "that the past is"
	para "always trying to"
	line "reach into the"
	cont "future."
	done
	
SamsaraIntroText:
	text "So, you're here"
	line "to stop Vesper"
	cont "and preserve"
	cont "Johto's culture?"
	
	para "You're not the"
	line "only one."
	
	para "As the chief"
	line "Chronicler, I am"
	para "responsible for"
	line "protecting the"
	cont "Capital."
	
	para "Day into night"
	line "into day. An"
	para "infinite cycle"
	line "of rebirth."
	
	para "I prayed to the"
	line "heavens! Why does"
	para "Vesper deny the"
	line "next day its"
	para "light in his"
	line "quest for godli-"
	cont "ness?"
	
	para "Show me you und-"
	line "erstand what he"
	para "does not, and I"
	line "will help you."
	done	
	
	
SamsaraWinLossText:
	text "Your #mon"
	line "do not fear the"
	cont "future."
	
	para "They know they "
	line "will persevere"
	para "with their uni-"
	line "que talents."

	para "This is what"
	line "Vesper forgot."
	
	para "His ancestors are"
	line "still revered,"
	para "not because they"
	line "took so much,"
	para "but because they"
	line "gave so much of"
	cont "themselves."

	done

SamsaraAfterText:
	text "There is still"
	line "time to change"
	cont "the Emperor."
	
	para "Please, we are"
	line "counting on you."
	
	para "We cannot leave,"
	line "but you can."

	para "A #mon that"
	line "can use the Surf"
	cont "HM will take you"
	cont "beyond the moat."

	done

TinTowerHaunterScript:
	jumptext TinTowerHaunterText
	done

TinTowerHaunterText:
	text "…"
	done

TinTowerHTyphlosionScript:
	jumptext TinTowerHTyphlosionText
	done
	
TinTowerHTyphlosionText:
	text "Charon:"
	line "Scarrooo!"
	done
	