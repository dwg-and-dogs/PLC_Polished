KajoCabin_MapScriptHeader: 
	def_scene_scripts

	def_callbacks


	def_warp_events
    warp_event 3, 7, ROUTE_KAJO, 7
    warp_event 4, 7, ROUTE_KAJO, 7

	def_coord_events


	def_bg_events
	bg_event  6,  2, BGEVENT_JUMPSTD, apricornbench


	def_object_events
    object_event 4, 5, SPRITE_SCHOOLGIRL, 	SPRITEMOVEDATA_STANDING_RIGHT, 	0, 0, -1, -1, PAL_NPC_PURPLE, 	OBJECTTYPE_SCRIPT, 0, KajoCabinSchoolgirlScript, EVENT_KAJO_SCHOOLGIRL_CABIN ; should be disappeared until you talk to her dad
    object_event 5, 3, SPRITE_POKEFAN_M, 	SPRITEMOVEDATA_STANDING_LEFT, 	0, 0, -1, -1, PAL_NPC_PURPLE, 	OBJECTTYPE_SCRIPT, 0, KajoCabinDadScript, -1 ; 	
	object_event 1, 5, SPRITE_MATRON, 		SPRITEMOVEDATA_STANDING_RIGHT, 	0, 0, -1, -1, 0, 				OBJECTTYPE_SCRIPT, 0, KaJoHealerScript, -1
    object_event 2, 3, SPRITE_HIKER, 		SPRITEMOVEDATA_STANDING_RIGHT, 	0, 0, -1, -1, PAL_NPC_RED, 	OBJECTTYPE_COMMAND, jumptextfaceplayer, KajoCabinHikerText, -1 ; 	


KajoCabinHikerText:
	text "Buried high on"
	line "this mountain is"
	para "enough crystal-"
	line "clear water to"
	cont "serve all Johto."
	
	para "Only problem is,"
	line "the ground is too"
	para "unstable, and the"
	line "rocks are always"
	cont "falling down."
	
	para "Silph tried to"
	line "tap the aquifer"
	para "when the tracks"
	line "were laid, but"
	para "it would've caused"
	line "a landslide,"
	para "destroying the"
	line "Magnet tracks."
	
	para "Crazy to think: "
	para "the rock slides"
	line "hundreds of years"
	cont "ago determine"
	cont "what's accessible"
	cont "in our time!"
	done


KaJoHealerScript:
	faceplayer
	opentext
	writetext KaJoWantToHeal
	waitbutton
	closetext
	
	special Special_FadeBlackQuickly
	special Special_ReloadSpritesNoPalettes
	playmusic MUSIC_HEAL
	special HealParty
	pause 60
	special Special_FadeInQuickly
	special RestartMapMusic
	
	opentext
	writetext KaJoHealedPokemon
	waitbutton
	closetext
	end

KaJoWantToHeal:
	text "It's tough off"
	line "the grid. But we"
	para "have some healing"
	line "items to share."
	done

KaJoHealedPokemon:
	text "Your #mon"
	line "were healed!"
	done

KajoCabinDadScript:
    faceplayer
    opentext
	checkevent EVENT_GOT_BRIGHTPOWDER_KAJO
	iftrue_jumpopenedtext KajoCabinDadAfterText
	checkevent EVENT_TALKED_TO_LOST_KAJO_GIRL
	iftrue .GiveReward
	writetext KajoCabinDadIntroText
    waitbutton
    closetext
    end

.GiveReward
    writetext KajoCabinDadThankYouText
    promptbutton
    verbosegiveitem BRIGHTPOWDER
    iffalse .BagFull
    setevent EVENT_GOT_BRIGHTPOWDER_KAJO
    writetext KajoCabinDadAfterText
    waitbutton
    closetext
    end

.BagFull
    writetext KajoCabinDadBagFullText
    waitbutton
    closetext
    end

KajoCabinSchoolgirlScript:
    faceplayer
    opentext
    writetext KajoCabinSchoolgirlText
    waitbutton
    closetext
    end

KajoCabinDadIntroText:
    text "We moved to this"
    line "cabin to get away"
    cont "from it all."
	
    para "I sent my daughter"
    line "to the aquifer to"

    para "gather water, but"
    line "she's still gone."
	cont "I hope she's OK."
    done

KajoCabinDadThankYouText:
    text "Oh, you're the one"
    line "that sent my"
    cont "daughter back!"
	
    para "Thank you so much."
    line "She made you a"
	
    para "drawing. It has"
    line "a lot of glitter"
    cont "on it."
    done

KajoCabinDadAfterText:
    text "Thanks again. Her"
    line "glitter might"
    cont "never come off,"

    para "but Brightpowder"
    line "keeps hits off"
	cont "of you!"
    done

KajoCabinDadBagFullText:
    text "Oh, your Bag is"
    line "full."
    done

KajoCabinSchoolgirlText:
    text "My dad won't let"
    line "me explore"
    cont "anymore."
    para "But I want to play"
    line "with the baby"
    cont "Totodiles again!"
    done


	


	
