WesternCapitalStockroom_MapScriptHeader: ;	def_scene_scripts
	def_scene_scripts

	def_callbacks

	def_warp_events
	warp_event  3,  7, WESTERN_CAPITAL, 6
	warp_event  4,  7, WESTERN_CAPITAL, 6

	def_coord_events

	def_bg_events
	bg_event  0,  2, BGEVENT_JUMPSTD, apricornbench

	def_object_events
	object_event 2, 3, SPRITE_GRAMPS, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_COMMAND, jumptextfaceplayer, WesternCapitalStockroomNPC1Text, -1 
	object_event 5, 2, SPRITE_ELDER, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_COMMAND, jumptextfaceplayer, WesternCapitalStockroomNPC2Text, -1
	object_event 4, 5, SPRITE_BRIGADER, SPRITEMOVEDATA_WANDER, 1, 2, -1, -1, 0, OBJECTTYPE_COMMAND, trade, NPC_TRADE_EMY, -1 ; 
	object_event  9,  2, SPRITE_CLERK, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_COMMAND, pokemart, MARTTYPE_STANDARD, MART_WESTERN_CAPITAL, -1
;	object_event  9,  3, SPRITE_CLERK, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_COMMAND, pokemart, MARTTYPE_TM,  MART_WESTERN_CAPITAL_2, -1 ; unused 


WesternCapitalStockroomNPC1Text:
	text "The presence of"
	line "the outsiders at"
	para "the port corrupts"
	line "us with fear."
	
	para "The Emperor is"
	line "the only one who"
	cont "stays true!"	
	done

WesternCapitalStockroomNPC2Text:
	text "Even the most"
	line "stoic soldier"
	cont "appreciates cute"
	cont "#mon."
	done


	


