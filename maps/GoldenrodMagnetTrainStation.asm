GoldenrodMagnetTrainStation_MapScriptHeader:
	def_scene_scripts

	def_callbacks

	def_warp_events
	warp_event  8, 17, GOLDENROD_CITY, 5
	warp_event  9, 17, GOLDENROD_CITY, 5
	warp_event  0,  2, RADIO_TOWER_5F, 2
	warp_event 19,  2, ROUTE_KAJO, 1
	warp_event 19,  3, ROUTE_KAJO, 2


	def_coord_events


	def_bg_events

	def_object_events
	object_event  9,  9, SPRITE_OFFICER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, GoldenrodMagnetTrainStationOfficerScript, -1
	object_event 11, 14, SPRITE_GENTLEMAN, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, GoldenrodMagnetTrainStationGentlemanScript, EVENT_GENTLEMAN_READ_TRAIN_MAIL
	object_event  6, 13, SPRITE_LASS, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, GoldenrodMagnetTrainStationCooltrainerf1Script, -1
	object_event  7, 13, SPRITE_BEAUTY, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, GoldenrodMagnetTrainStationCooltrainerf2Script, -1
	tmhmball_event  5, 2, HM_FLY, EVENT_GOT_FLY_KURT ; maintain legacy compatibility 

	itemball_event 11, 10, MAGNET, 1, EVENT_MAGNET_TRAIN_MAGNET
	object_event  6, 16, SPRITE_SCIENTIST, SPRITEMOVEDATA_WANDER, 2, 1, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, MagnetTrainFixedChargeScript, -1
	object_event  9,  9, SPRITE_BIRD_KEEPER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, GoldenrodMagnetTrainStationOfficerScript, -1


GoldenrodMagnetTrainStationOfficerScript:
	checkevent EVENT_KURT_UNDERGROUND
	iftrue_jumptextfaceplayer TrainStationNoPower
    jumptextfaceplayer GoldenrodMagnetTrainStationOfficerText

GoldenrodMagnetTrainStationGentlemanScript:
    faceplayer
    opentext
	checkevent EVENT_GENTLEMAN_READ_TRAIN_MAIL
	iftrue_jumpopenedtext GentlemanAfterReadMailText 
    checkevent EVENT_GOT_KENYA
    iftrue .TryGiveKenya
    jumpopenedtext GentlemanNormalText


.TryGiveKenya:
	writetext Text_TrainStationSleepyManGotMail ;  
	promptbutton
	checkpokemail ReceivedFarfetch_dMailText ; attached to the sudowoodo 
	ifequal $0, .WrongMail ; 
	ifequal $2, .Refused ;  
	ifequal $3, .NoMail ;  
	ifequal $4, .LastMon ;  
	writetext Text_TrainStationHandOverMailMon ;   
	setevent EVENT_GENTLEMAN_READ_TRAIN_MAIL
	setevent EVENT_GENTLEMAN_GOT_MAIL
	promptbutton
	jumpopenedtext Text_TrainStationReadingMail

.WrongMail:
	jumpopenedtext Text_TrainStationWrongMail

.NoMail:
	jumpopenedtext Text_TrainStationMissingMail

.Refused:
	jumpopenedtext Text_TrainStationDeclinedToHandOverMail

.LastMon:
	jumpopenedtext Text_TrainStationCantTakeLastMon


Text_TrainStationHandOverMailMon:
	text "<PLAYER> handed"
	line "over the #mon"
	cont "holding the Mail."
	done

Text_TrainStationReadingMail:
	text "Let's see…"

	para "…Don't ride the"
	line "train today…"

	para "Ugh! Why did he"
	line "choose today?!"
	
	para "…Er-hem…"
	
	para "Sorry for the"
	line "angry outburst."

	para "Thanks for bring-"
	line "ing this to me."

	para "If anyone asks,"
	line "please don't say"
	para "where you found"
	line "that letter, OK?"
	done


Text_TrainStationWrongMail:
	text "Oh, that's not"
	line "my mail."
	done

Text_TrainStationMissingMail:
	text "Oh, that #mon"
	line "has no mail."
	done

Text_TrainStationDeclinedToHandOverMail:
	text "Ugh. My brother"
	line "never screens his"
	cont "couriers!"
	done

Text_TrainStationCantTakeLastMon:
	text "Oh, that's your"
	line "last #mon."
	
	para "I can't take it."
	done

GentlemanAfterReadMailText:
	text "Thank you for the"
	line "delivery."
	done

ReceivedFarfetch_dMailText:
	db   "Don't ride the"
	next "train today@"

GoldenrodMagnetTrainStationCooltrainerf1Script:
    jumptextfaceplayer GoldenrodMagnetTrainStationCooltrainerf1Text

GoldenrodMagnetTrainStationCooltrainerf2Script:
    jumptextfaceplayer GoldenrodMagnetTrainStationCooltrainerf2Text

GentlemanExitMovement:
	step_down
	step_down
	step_left
	step_left
	step_down
    step_end

GoldenrodMagnetTrainStationOfficerText:
    text "Explore in"
    line "comfort!"
    para "Oh… you don't"
    line "have a ticket."
    done

TrainStationNoPower:
	text "The train is out"
	line "of service until"
	para "we can restore"
	line "power."
	done

GentlemanNormalText:
    text "The trains run on"
    line "geothermal energy"
    cont "from underground."
    done

Text_TrainStationSleepyManGotMail:
    text "Oh, you have mail"
    line "for me?"
    done

GoldenrodMagnetTrainStationCooltrainerf1Text:
    text "This train"
    line "travels between"
    cont "Kanto and Johto."
    done

GoldenrodMagnetTrainStationCooltrainerf2Text:
    text "I really like the"
    line "new cars. The old"
    cont "ones were quite"
    cont "unsafe."
    done
	

MagnetTrainFixedChargeScript:
	faceplayer
	opentext
	writetext PearlForFixedChargeText ;;
	waitbutton
	checkitem BIG_PEARL
	iffalse .NoBigPearl
	writetext PearlForFixedChargeQuestionText ;;
	yesorno
	iffalse .NoBigPearl
	takeitem BIG_PEARL
	giveapricorn FIXED_CHARGE, 5 ; ez mode
	jumpopenedtext PearlForFixedChargeEndText ;;

.NoBigPearl
	jumpopenedtext NoPearlForFixedChargeText ;;

PearlForFixedChargeText:
	text "What am I doing?"
	line "I'm cleaning the"
	cont "Magnet Train of"
	
	para "Fixed Charges."
	line "Without me, the"
	cont "magnetic fields"
	para "between the train"
	line "and the tracks"
	cont "would be screened"
	para "out, so the train"
	line "would crash!"
	
	para "I'm supposed to"
	line "recycle them, "
	para "but I would "
	line "trade them for"
	cont "a Big Pearl."
	done

PearlForFixedChargeQuestionText:
	text "Oh, you've got a"
	line "Big Pearl!"
	
	para "I'll trade five"
	line "Fixed Charges for"
	cont "a Big Pearl."
	done

PearlForFixedChargeEndText:
	text "Oh, your hair is"
	line "standing up!"
	done

NoPearlForFixedChargeText:
	text "You can find Big"
	line "Pearls just by "
	cont "fishing anywhere."
	done
