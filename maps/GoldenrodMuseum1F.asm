GoldenrodMuseum1F_MapScriptHeader:
	def_scene_scripts

	def_callbacks

	def_warp_events
	warp_event  6,  7, GOLDENROD_CITY, 16
	warp_event  7,  7, GOLDENROD_CITY, 16
	warp_event 13,  7, GOLDENROD_MUSEUM_2F, 1

	def_coord_events

	def_bg_events
	bg_event  1,  0, BGEVENT_JUMPTEXT, GoldenrodMuseum1FExhibit1Text
	bg_event  9,  0, BGEVENT_JUMPTEXT, GoldenrodMuseum1FExhibit2Text

	def_object_events
	object_event  3,  6,  SPRITE_ARTIST, SPRITEMOVEDATA_WANDER, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, MarioScript, -1
	object_event  1,  2, SPRITE_SLOWPOKETAIL, SPRITEMOVEDATA_ARCH_TREE_DOWN, 0, 0, -1, -1, PAL_NPC_TREE, OBJECTTYPE_COMMAND, end, NULL, -1
	object_event  2,  2, SPRITE_SLOWPOKETAIL, SPRITEMOVEDATA_ARCH_TREE_UP, 0, 0, -1, -1, PAL_NPC_TREE, OBJECTTYPE_COMMAND, end, NULL, -1
	object_event  7,  4, SPRITE_RECEPTIONIST, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_COMMAND, jumptextfaceplayer, GoldenrodMuseum1FAttendantText, -1
	object_event  5,  2, SPRITE_POKEFAN_M, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_COMMAND, jumptextfaceplayer, GoldenrodMuseum1FNPC1Text, -1
	object_event 10,  3, SPRITE_TEACHER, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_COMMAND, jumptextfaceplayer, GoldenrodMuseum1FNPC2Text, -1

	object_const_def
	const MUSEUM_MARIO


GoldenrodMuseum1FAttendantText:
    text "Enjoy your visit"
    line "to the museum,"
    para "brought to you"
    line "by Silph Co.!"
    done

GoldenrodMuseum1FNPC1Text:
    text "I can't believe"
    line "that the National"
    para "Park used to have"
    line "a stadium in it!"
    done

GoldenrodMuseum1FNPC2Text:
    text "I'm so proud that"
    line "the people of"
    para "Goldenrod united"
    line "against the"
    cont "Emperor!"
    done

GoldenrodMuseum1FExhibit1Text:
    text "Archaeologists"
    line "have discovered"
    para "that there was"
    line "once a stadium in"
    para "the National"
    line "Park."
    done

GoldenrodMuseum1FExhibit2Text:
    text "Artifacts from"
    line "Ecruteak began"
    para "appearing in"
    line "Goldenrod around"
    cont "160 years ago."
    done


MarioScript:
	faceplayer
	opentext
	writetext MarioIntroText
	waitbutton
	checkevent EVENT_BEAT_AMOS
	iffalse_jumpopenedtext MarioNotYetText
	writetext MarioQuestionText
	yesorno
	iffalse_jumpopenedtext MarioRefusedText
	winlosstext MarioWinText, MarioLossText
	setlasttalked MUSEUM_MARIO
	loadtrainer ARTIST, MARIO
	loadvar VAR_BATTLETYPE, BATTLETYPE_CANLOSE
	startbattle
	reloadmap
	showtext MarioTextAfter
	special HealPartyEvenForNuzlocke
	end

MarioIntroText:	
	text "Hi, I'm Mario!"
	line "I drew you."
	done
	
MarioTextAfter:
	text "I'm dithering"
	line "between staying"
	para "here and visiting"
	line "the Dept. Store."
	done

MarioQuestionText:
	text "Would you like to"
	line "battle?"
	done

MarioRefusedText:
	text "Maybe some other"
	line "time."
	done

MarioWinText:
	text "That was fun!"
	done

MarioLossText:
	text "Try harder next"
	line "time. Life is a"
	cont "work in progress."
	done

MarioNotYetText:
	text "Let's battle a"
	line "bit later. I'm "
	para "still enjoying"
	line "the museum."
	done
