EerieHamletStockroom_MapScriptHeader: 
	def_scene_scripts


	def_callbacks


	def_warp_events
	warp_event 3, 7, EERIE_HAMLET, 3
	warp_event 4, 7, EERIE_HAMLET, 3

	def_coord_events


	def_bg_events 
	bg_event  0,  2, BGEVENT_JUMPSTD, apricornbench


	def_object_events
	object_event 2, 3, SPRITE_ACE_TRAINER_F, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_RED, OBJECTTYPE_COMMAND, jumptextfaceplayer, EHStockroomNPC1Text, -1
	object_event 4, 5, SPRITE_GRAMPS, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_COMMAND, jumptext, EHStockroomNPC2Text, -1 
	object_event 5, 5, SPRITE_GRANNY, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_COMMAND, jumptext, EHStockroomNPC3Text, -1 
	object_event 9, 2, SPRITE_CLERK, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_COMMAND, pokemart, MARTTYPE_STANDARD, MART_EERIE_HAMLET, -1


EHStockroomNPC1Text:
	text "I'm going to miss"
	line "our meetings with"
	cont "the Hisuians."
	done

EHStockroomNPC2Text:
	text "I'm telling you,"
	line "we should leave"
	para "while we still"
	line "have a chance!"
	done

EHStockroomNPC3Text:
	text "I'm telling you,"
	line "we have to fight"
	cont "for our home!"
	done


	


