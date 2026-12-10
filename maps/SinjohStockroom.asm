SinjohStockroom_MapScriptHeader: 
	def_scene_scripts


	def_callbacks


	def_warp_events
	warp_event  3,  7, SINJOH_CROSSROADS, 2
	warp_event  4,  7, SINJOH_CROSSROADS, 2


	def_coord_events


	def_bg_events
	bg_event  0,  2, BGEVENT_JUMPSTD, apricornbench


	def_object_events
	object_event 5,  4, SPRITE_FIREBREATHER, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, SinjohLeftoversScript, EVENT_BEAT_KANNA
	pokemon_event  6, 4, SNORLAX, -1, -1, PAL_NPC_RED, SnorlaxText, EVENT_BEAT_KANNA
	; need to update 
	object_event  9,  2, SPRITE_CLERK, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_COMMAND, pokemart, MARTTYPE_STANDARD, MART_SINJOH_CROSSROADS, EVENT_BEAT_KANNA

	object_event 2, 3, SPRITE_BRIGADER, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_COMMAND, jumptextfaceplayer, SinjohStockroomNPC1Text, EVENT_BEAT_KANNA
	object_event 5, 2, SPRITE_SAGE, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_COMMAND, jumptextfaceplayer, SinjohStockroomNPC2Text, EVENT_BEAT_KANNA

SinjohStockroomNPC1Text:
	text "I've never been"
	line "so far from home."
	done

SinjohStockroomNPC2Text:
	text "We used to gather"
	line "in peace."
	
	para "Now the Emperor"
	line "sends soldiers?"
	done


SinjohLeftoversScript:
	faceplayer
	opentext
	checkevent EVENT_GOT_LEFTOVERS
	iftrue .AlreadyGaveLeftovers
	writetext LeftiesIntroText
	promptbutton
	verbosegiveitem LEFTOVERS
	setevent EVENT_GOT_LEFTOVERS
	writetext LeftiesAfterText
	waitbutton
	closetext
	end

.AlreadyGaveLeftovers:
	writetext LeftiesAfterText
	waitbutton
	closetext
	end


LeftiesIntroText:
	text "I get hungry in"
	line "the middle of"
	cont "long battles."
	
	para "Instead of going"
	line "for a snack,"
	
	para "I make sure to"
	line "have Leftovers"
	cont "around."

	para "Here, I have some"
	line "to share."
	done

LeftiesAfterText:
	text "Those Leftovers"
	line "will sustain you"
	cont "for long battles."
	done

SnorlaxText:
	text "Snorlax lolls,"
	line "blissed out in a"
	cont "food coma."
	done
	


	


