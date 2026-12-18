RouteKajoRuinsOfAlphGate_MapScriptHeader:
	def_scene_scripts

	def_callbacks

	def_warp_events
	warp_event  0,  4, ROUTE_KAJO, 8  
	warp_event  0,  5, ROUTE_KAJO, 9  
	warp_event  9,  4, RUINS_OF_ALPH_OUTSIDE, 11  
	warp_event  9,  5, RUINS_OF_ALPH_OUTSIDE, 12  


	def_coord_events


	def_bg_events


	def_object_events
	object_event  5,  2, SPRITE_OFFICER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, RouteKajoRuinsOfAlphGateOfficerScript, -1


RouteKajoRuinsOfAlphGateOfficerScript:
	faceplayer
	opentext
	checkevent EVENT_GOT_DEXNAV
	iftrue .GotDexNav
	writetext RouteKajoRuinsOfAlphGateOfficerText
	waitbutton
	writetext RouteKajoRuinsOfAlphGateOfficerDexNavText
	waitbutton
	countseencaught
	readvar VAR_DEXCAUGHT
	ifgreater 49, .GiveDexNav
	jumpopenedtext RouteKajoRuinsOfAlphGateOfficerNotYetText

.GiveDexNav
	writetext RouteKajoRuinsOfAlphGateOfficerHereText
	waitbutton
	verbosegivekeyitem DEXNAV
	setevent EVENT_GOT_DEXNAV
.GotDexNav
	jumpopenedtext RouteKajoRuinsOfAlphGateOfficerExplainText

RouteKajoRuinsOfAlphGateOfficerDexNavText:
	text "I chart the wild"
	line "#mon out here."

	para "Have you caught"
	line "50 kinds yet?"
	done

RouteKajoRuinsOfAlphGateOfficerNotYetText:
	text "Not yet? Come back"
	line "when you've caught"
	cont "50 kinds."
	done

RouteKajoRuinsOfAlphGateOfficerHereText:
	text "Impressive! Take"
	line "this, then."
	done

RouteKajoRuinsOfAlphGateOfficerExplainText:
	text "The DexNav shows"
	line "the #mon that"

	para "live wherever you"
	line "use it."

	para "Ones you haven't"
	line "seen show as ?."
	done

RouteKajoRuinsOfAlphGateOfficerText:
	text "Did you have a"
	line "good hike?"
	
	para "The terrain is so"
	line "rough, the lakes"
	cont "and aquifer are"
	para "impossible to"
	line "tap into."
	done
	