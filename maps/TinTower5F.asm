TinTower5F_MapScriptHeader:
	def_scene_scripts

	def_callbacks

	def_warp_events
	warp_event  9, 15, TIN_TOWER_6F, 2
	warp_event  0,  4, TIN_TOWER_4F, 1
	warp_event  0, 14, TIN_TOWER_4F, 3
	warp_event 15, 15, TIN_TOWER_4F, 4

	def_coord_events

	def_bg_events
	bg_event 14, 14, BGEVENT_ITEM + FULL_RESTORE, EVENT_TIN_TOWER_5F_HIDDEN_FULL_RESTORE
	bg_event  1, 15, BGEVENT_ITEM + CARBOS, EVENT_TIN_TOWER_5F_HIDDEN_CARBOS

	def_object_events
	itemball_event  7,  9, HP_UP, 1, EVENT_TIN_TOWER_5F_RARE_CANDY
	object_event 11, 6, SPRITE_KIMONO_GIRL, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, TinTower5FKimonoGirlScript, EVENT_SET_DVS_5



TinTower5FKimonoGirlScript:
	faceplayer
	opentext
	checkevent EVENT_SET_DVS_5
	iftrue_jumptext TinTower5FGreatnessLiesWithinText
	writetext TinTower5FWhatPotentialText
	promptbutton
	farscall KimonoHiddenPowerScript
	iffalse_jumptext TinTower5FDV_Setting_CancelText
	ifequal 1, .Egg
	setevent EVENT_SET_DVS_5
	writetext DVChangeConfirmedText
	waitbutton
	closetext
	end

.Egg:
	jumptext TinTower5FDV_Setting_EggText

TinTower5FWhatPotentialText:
	text "A strong founda-"
	line "tion withstands"
	para "stress from any"
	line "angle."
	
	para "I know you have"
	line "cultivated many"
	cont "experiences."
	
	para "#mon can do"
	line "the same - each"
	para "one contains"
	line "multitudes."
	
	para "Which #mon's"
	line "potential would"
	cont "you like to"
	cont "express?"
	done

DVChangeConfirmedText:
	text "The transformation"
	line "is complete!"
	
	para "Your #mon has"
	line "unlocked its true"
	cont "potential!"
	done

TinTower5FDV_Setting_CancelText:
	text "Greatness lies"
	line "within - if you"
	para "have the courage"
	line "to show it!"
	done

TinTower5FGreatnessLiesWithinText:
	text "Greatness lies"
	line "within!"
	done

TinTower5FDV_Setting_EggText:
	text "That's only an"
	line "egg! Give it time"
	cont "to grow."
	done
