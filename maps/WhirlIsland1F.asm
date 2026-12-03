WhirlIsland1F_MapScriptHeader:
	def_scene_scripts

	def_callbacks

	def_warp_events
	warp_event  3,  3, WHIRL_ISLAND_NW, 2 ; ok
	warp_event 15, 13, WHIRL_ISLAND_NE, 2 ; ok
	warp_event  7, 23, WHIRL_ISLAND_SW, 2 ; ok
	warp_event 23, 23, WHIRL_ISLAND_SE, 2 ; ok
	warp_event 21, 11, WHIRL_ISLAND_B1F, 1 ; 5
	warp_event 11,  5, WHIRL_ISLAND_B1F, 2 ; 6
	warp_event 29, 13, WHIRL_ISLAND_B1F, 3 ; 7 ; removed
	warp_event  5, 19, WHIRL_ISLAND_B1F, 4 ; 8

	def_coord_events

	def_bg_events
	bg_event 26, 24, BGEVENT_ITEM + GEODE, EVENT_WHIRL_ISLAND_B1F_HIDDEN_RARE_CANDY
	bg_event  6, 12, BGEVENT_ITEM + ULTRA_BALL, EVENT_WHIRL_ISLAND_B1F_HIDDEN_ULTRA_BALL
	bg_event 22,  6, BGEVENT_ITEM + FULL_RESTORE, EVENT_WHIRL_ISLAND_B1F_HIDDEN_FULL_RESTORE

	def_object_events
	itemball_event 15, 18, FULL_RESTORE, 1, EVENT_WHIRL_ISLAND_B1F_FULL_RESTORE
	itemball_event 21, 26, CARBOS, 1, EVENT_WHIRL_ISLAND_B1F_CARBOS
	itemball_event 13,  5, CALCIUM, 1, EVENT_WHIRL_ISLAND_B1F_CALCIUM
	itemball_event 12, 23, BIG_NUGGET, 1, EVENT_WHIRL_ISLAND_B1F_BIG_NUGGET
	itemball_event 15, 16, ESCAPE_ROPE, 1, EVENT_WHIRL_ISLAND_B1F_ESCAPE_ROPE
;	strengthboulder_event 23, 26
	object_event 16, 3, SPRITE_KIMONO_GIRL, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, WhirlIsland1FKimonoGirlScript, EVENT_SET_DVS_4

WhirlIsland1FKimonoGirlScript:
	faceplayer
	opentext
	checkevent EVENT_SET_DVS_4
	iftrue_jumptext WhirlIslandGreatnessLiesWithinText
	writetext WhirlIslandWhatPotentialText
	promptbutton
	farscall KimonoHiddenPowerScript
	iffalse_jumptext WhirlIslandDV_Setting_CancelText
	ifequal 1, .Egg
	setevent EVENT_SET_DVS_4
	writetext DVChangeConfirmedText_WhirlIsland
	waitbutton
	closetext
	end

.Egg:
	jumptext WhirlIslandDV_Setting_EggText

DVChangeConfirmedText_WhirlIsland:
	text "The transformation"
	line "is complete!"
	
	para "Your #mon has"
	line "unlocked its true"
	cont "potential!"
	done

WhirlIslandDV_Setting_CancelText:
	text "Greatness lies"
	line "within - if you"
	para "have the courage"
	line "to show it!"
	done

WhirlIslandGreatnessLiesWithinText:
	text "Greatness lies"
	line "within!"
	done

WhirlIslandDV_Setting_EggText:
	text "That's only an"
	line "egg! Give it time"
	cont "to grow."
	done

WhirlIslandWhatPotentialText:
	text "How do we break"
	line "free of self-"
	para "defeating cycles,"
	line "our whirlpools of"
	cont "doubt?"
	
	para "Consider that you"
	line "are not alone!"

	para "The people around"
	line "you can guide you"
	para "through your dark"
	line "moments."
	
	para "#mon can do"
	line "the same - each"
	para "one contains"
	line "multitudes."
	
	para "Which #mon's"
	line "potential would"
	cont "you like to"
	cont "express?"
	done
	
	