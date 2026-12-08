VioletCity_MapScriptHeader:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_NEWMAP, VioletCityFlyPoint

	def_warp_events
	warp_event  9, 21, VIOLET_MART, 2
	warp_event 18, 21, VIOLET_GYM, 1
	warp_event 30, 21, EARLS_POKEMON_ACADEMY, 1
	warp_event  3, 19, VIOLET_NICKNAME_SPEECH_HOUSE, 1
	warp_event 31, 29, VIOLET_POKECENTER_1F, 1
	warp_event 21, 33, VIOLET_ONIX_TRADE_HOUSE, 1
	warp_event 23,  5, SPROUT_TOWER_1F, 1
	warp_event 29, 17, EARLS_POKEMON_ACADEMY, 3
	warp_event 30, 17, EARLS_POKEMON_ACADEMY, 4
	warp_event 3, 2, VIOLET_CATACOMBS, 1 ; NOT ACCESSIBLE
	

	def_coord_events

	def_bg_events
	bg_event 24, 24, BGEVENT_JUMPTEXT, VioletCitySignText
	bg_event 15, 21, BGEVENT_JUMPTEXT, VioletGymSignText
	bg_event 25,  7, BGEVENT_JUMPTEXT, SproutTowerSignText
	bg_event 27, 21, BGEVENT_JUMPTEXT, EarlsPokemonAcademySignText
	bg_event 37, 18, BGEVENT_ITEM + NUGGET, EVENT_VIOLET_CITY_HIDDEN_HYPER_POTION
	bg_event 21, 13, BGEVENT_ITEM + NUGGET, EVENT_VIOLET_CITY_HIDDEN_POKE_BALL
	bg_event  1,  0, BGEVENT_JUMPTEXT, VioletTombstoneText
	bg_event  5,  0, BGEVENT_JUMPTEXT, VioletTombstoneText
	bg_event  3,  0, BGEVENT_READ, NoctowlTombstone


	def_object_events
	object_event 28, 32, SPRITE_CUTE_GIRL, SPRITEMOVEDATA_WANDER, 2, 2, -1, -1, PAL_NPC_RED, 					OBJECTTYPE_COMMAND, jumptextfaceplayer, VioletCityLassText, -1 
	object_event 26, 18, SPRITE_ACE_TRAINER_M, SPRITEMOVEDATA_WANDER, 2, 1, -1, 0, 0, 							OBJECTTYPE_COMMAND, jumptextfaceplayer, VioletCityCooltrainerM1Text, -1 
	object_event 26, 18, SPRITE_ACE_TRAINER_F, SPRITEMOVEDATA_WANDER, 2, 1, -1, 0, 0, 							OBJECTTYPE_SCRIPT, 0, VioletCityCooltrainerFScript, -1
	object_event 17, 24, SPRITE_GRAMPS, SPRITEMOVEDATA_WALK_LEFT_RIGHT, 0, 1, -1, -1, 0, 						OBJECTTYPE_COMMAND, jumptextfaceplayer, VioletCityGrampsText, -1 ;
	object_event  5, 22, SPRITE_ACE_TRAINER_M, SPRITEMOVEDATA_WALK_LEFT_RIGHT, 0, 2, -1, -1, PAL_NPC_PURPLE, 	OBJECTTYPE_COMMAND, jumptextfaceplayer, VioletCityCooltrainerM2Text, -1 ;
	object_event 26, 20, SPRITE_GRANNY, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, PAL_NPC_BLUE, 				OBJECTTYPE_COMMAND, jumptextfaceplayer, VioletCityFisherText, -1 ;
	; road blocks 
	object_event 34, 30, SPRITE_DRAGON_TAMER, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, 0, OBJECTTYPE_COMMAND, jumptextfaceplayer, VioletCityImmigrationText, -1; ; ROUTE 31 
	object_event 34, 31, SPRITE_DRAGON_TAMER, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, 0, OBJECTTYPE_COMMAND, jumptextfaceplayer, VioletCityImmigrationText, -1; ; ROUTE 31
	object_event 23, 10, SPRITE_BIRD_KEEPER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_COMMAND, jumptextfaceplayer, VioletCityTowerBlockingText, EVENT_BEAT_FALKNER; 
	object_event 24, 10, SPRITE_BIRD_KEEPER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_COMMAND, jumptextfaceplayer, VioletCityTowerBlockingText, EVENT_BEAT_FALKNER; 	
	; others 
	fruittree_event 14, 33, FRUITTREE_VIOLET_CITY, PNK_APRICORN, PAL_NPC_RED ; 
	itemball_event 10,  6, PP_MAX, 1, EVENT_VIOLET_CITY_PP_UP
	itemball_event 35, 12, CALCIUM, 1, EVENT_VIOLET_CITY_RARE_CANDY
	object_event 1, 1, SPRITE_KIMONO_GIRL, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_PURPLE, OBJECTTYPE_SCRIPT, 0, VioletKimonoGirlScript, EVENT_SET_DVS_3


VioletCityFlyPoint:
	setflag ENGINE_FLYPOINT_VIOLET
	endcallback

VioletCityLassText:
	text "The drought's so"
	line "bad, Bellsprout"
	para "roots couldn't"
	line "hold the tower!"
	para "Thank goodness"
	line "it was renovated."
	done

VioletCityCooltrainerM1Text:
	text "People think"
	line "Falkner's self-"
	para "made, but he"
	line "started with his"
	cont "dad's #mon."

	done

VioletCityCooltrainerFScript:
	checkevent EVENT_BEAT_FALKNER
	iftrue_jumptextfaceplayer .Text1
	jumpthistextfaceplayer

	text "They'll put that"
	line "Bronzong on the"
	para "Sprout Tower to"
	line "use Rain Dance."
	done

.Text1: 
	text "I'm kinda sad that"
	line "there won't be a"
	para "Bronzong. I've"
	line "always admired"
	cont "bell towers."
	done 


VioletCityGrampsText:
	text "Falkner pushed"
	line "out the sages to"
	para "build his weather"
	line "tower."
	done

VioletCityFisherText:
	text "Elder Li lost the"
	line "tower, but keeps"
	cont "his duty."

	done

VioletCityCooltrainerM2Text:
	text "Falkner's been"
	line "trying to fix the"
	para "drought forever."
	line "He raised the"
	para "alarm long before"
	line "it was mainstream."
	done

VioletCitySignText:
	text "Violet City:"
	line "Conserve Water!"
	done

VioletGymSignText:
	text "Violet City"
	line "#mon Gym"

	para "Closed until"
	line "further notice"
	done

SproutTowerSignText:
	text "Violet Weather"
	line "Institute"
	done

EarlsPokemonAcademySignText:
	text "Sprout Tower"
	line "Passageway"
	
	para "Managed by"
	line "Elder Li"
	done


VioletCityImmigrationText:
	text "Eastern Johto is"
	line "on its own water"
	cont "management plan."
	
	para "Mt. Silver belongs"
	line "to Dragons!"
	done

VioletCityTowerBlockingText:
	text "Sprout Tower is"
	line "only accessible"
	para "with Elder Li's"
	line "blessing."
	done

VioletTombstoneText:
	text "The tombstone has"
	line "an inscription:"
	
	para "A shadow outside"
	line "your window,"
	
	para "Curious claws"
	line "test for echoes,"
	
	para "A faithful guide"
	line "to the other side"
	
	para "For if you lived"
	line "an honest life."
	
	para "Carries only four"
	line "karat souls, it"
	
	para "NOCS"
	line "FOR "
	cont "YOUR"
	cont "TOLL"
	done

NoctowlTombstone:
	opentext
	writetext AskToVentureText
	yesorno
	iffalse_jumpopenedtext NoVentureText
	writetext VenturingText
	waitbutton
	closetext
	playsound SFX_WARP_TO
	special FadeOutPalettes
	waitsfx
	warp VIOLET_CATACOMBS,  3,  26
	end

AskToVentureText:
	text "Oh? There's a hole"
	line "behind this"
	cont "tombstone."
	
	para "Venture inside?"
	done

NoVentureText:
	text "Who would do such"
	line "a thing?"
	done

VenturingText:
	text "Who wouldn't?"
	done

VioletKimonoGirlScript:
	faceplayer
	opentext
	checkevent EVENT_SET_DVS_3
	iftrue_jumptext VioletCityGreatnessLiesWithinText
	writetext VioletCityWhatPotentialText
	promptbutton
	farscall KimonoHiddenPowerScript
	iffalse_jumptext VioletCityDV_Setting_CancelText
	ifequal 1, .Egg
	setevent EVENT_SET_DVS_3
	writetext DVChangeConfirmedText_VioletCity
	waitbutton
	closetext
	end

.Egg:
	jumptext VioletCityDV_Setting_EggText

DVChangeConfirmedText_VioletCity:
	text "The transformation"
	line "is complete!"
	
	para "Your #mon has"
	line "unlocked its true"
	cont "potential!"
	done

VioletCityDV_Setting_CancelText:
	text "Greatness lies"
	line "within - if you"
	para "have the courage"
	line "to show it!"
	done

VioletCityGreatnessLiesWithinText:
	text "Greatness lies"
	line "within!"
	done

VioletCityDV_Setting_EggText:
	text "That's only an"
	line "egg! Give it time"
	cont "to grow."
	done

VioletCityWhatPotentialText:
	text "Metaphorically,"
	line "you stand on the"
	cont "shoulders of"
	cont "your ancestors."
	
	para "And physically,"
	line "we walk on the"
	para "very Earth they"
	line "returned to."
	
	para "Everywhere you"
	line "look, you can see"
	para "how their choices"
	line "color our world."
	
	para "#mon can do"
	line "the same - each"
	para "one contains"
	line "multitudes."
	
	para "Which #mon's"
	line "potential would"
	cont "you like to"
	cont "express?"
	done
