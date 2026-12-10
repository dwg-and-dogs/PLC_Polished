GauldenrodStockroom_MapScriptHeader:
	def_scene_scripts

	def_callbacks

	def_warp_events
	warp_event  3,  7, GAULDENROD, 2
	warp_event  4,  7, GAULDENROD, 2

	def_coord_events

	def_bg_events
	bg_event  0,  2, BGEVENT_JUMPSTD, apricornbench
	bg_event  1,  2, BGEVENT_JUMPSTD, apricornbench

	def_object_events
	object_event 2, 3, SPRITE_GRAMPS, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, GauldenrodStockroomNPC1Script, -1
	object_event 5, 2, SPRITE_ELDER, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, GauldenrodStockroomNPC2Script, -1
	object_event 3, 5, SPRITE_HEX_MANIAC, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, GauldenrodStockroomNPC3Script, -1
	object_event 7, 4, SPRITE_POKEFAN_F, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, GauldenrodStockroomNPC4Script, -1


GauldenrodStockroomNPC1Script:
	jumptextfaceplayer GauldenrodStockroomNPC1Text

GauldenrodStockroomNPC1Text:
	text "See that fence?"
	line "Long ago, I went"
	para "past it, through"
	line "the caves, and up"
	cont "on the mountain."
	done

GauldenrodStockroomNPC2Script:
	faceplayer
	checkevent EVENT_GOT_EXPERT_BELT
	iftrue .GotBelt
	opentext
	writetext GauldenrodStockroomNPC2Text1
	promptbutton
	checkpoke UNOWN
	iftrue .GiveItem
	closetext
	end

.GiveItem
	writetext GauldenrodStockroomNPC2Text2
	promptbutton
	verbosegiveitem EXPERT_BELT
	iffalse .BagFull
	setevent EVENT_GOT_EXPERT_BELT
	writetext GauldenrodStockroomNPC2Text3
	waitbutton
.BagFull:
	closetext
	end

.GotBelt
	opentext
	writetext GauldenrodStockroomNPC2Text3
	waitbutton
	closetext
	end

GauldenrodStockroomNPC2Text1:
	text "When I was your"
	line "age, I went on my"
	cont "quest."

	para "We tell the"
	line "children, bring"
	para "back something"
	line "'unown' to the"
	cont "village…"
	done

GauldenrodStockroomNPC2Text2:
	text "Ah, you've done a"
	line "quest? Here, take"
	cont "this item…"
	done

GauldenrodStockroomNPC2Text3:
	text "Congratulations on"
	line "your quest. What"
	para "will you do with"
	line "your gifts?"
	done

GauldenrodStockroomNPC3Script:
	jumptextfaceplayer GauldenrodStockroomNPC3Text

GauldenrodStockroomNPC3Text:
	text "It was a rite of"
	line "passage to go on"
	para "an adventure and"
	line "bring back"
	cont "knowledge."

	para "I got to a cave"
	line "and had a vision."
	done

GauldenrodStockroomNPC4Script:
	jumptextfaceplayer GauldenrodStockroomNPC4Text

GauldenrodStockroomNPC4Text:
	text "We used to have a"
	line "thriving guild."

	para "But the Emperor"
	line "is bringing new"
	cont "materials, so we"
	cont "have to close."
	done

GauldenrodStockroomNPC5Script:
	jumptextfaceplayer GauldenrodStockroomNPC5Text

GauldenrodStockroomNPC5Text:
	text "Not everyone came"
	line "back from the"
	cont "ritual. There was"
	para "a legend of a red"
	line "shadow that lured"
	cont "you to its nest,"
	cont "never to return!"
	done


	


