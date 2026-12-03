AzaleaTown_MapScriptHeader:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_NEWMAP, AzaleaTownFlypointCallback


	def_warp_events ; good
	warp_event 17,  5, AZALEA_POKECENTER_1F, 1
	warp_event 21, 13, CHARCOAL_KILN, 1
	warp_event 21,  5, AZALEA_MART, 2
	warp_event  9,  5, KURTS_HOUSE, 1
	warp_event 10, 15, AZALEA_GYM, 1
	warp_event 31,  7, SLOWPOKE_WELL_ENTRANCE, 1
	warp_event  2, 10, ILEX_FOREST_AZALEA_GATE, 3
	warp_event  2, 11, ILEX_FOREST_AZALEA_GATE, 4
	warp_event 14,  0, TINDER_GARDEN, 1
	warp_event 15,  0, TINDER_GARDEN, 1

	def_coord_events
	coord_event  5, 10, 0, Azalea_PokefanStopsYouTrigger1
	coord_event  5, 11, 0, Azalea_PokefanStopsYouTrigger2
	coord_event 20, 10, 0, Azalea_GrampsStopsYouTrigger1
	coord_event 20, 11, 0, Azalea_GrampsStopsYouTrigger2
	coord_event  8,  8, 2, Azalea_BlackBeltStopsYou1
	coord_event  9,  8, 2, Azalea_BlackBeltStopsYou2

	def_bg_events
	bg_event 22,  8, BGEVENT_JUMPTEXT, AzaleaTownSignText
	bg_event 10,  9, BGEVENT_JUMPTEXT, KurtsHouseSignText
	bg_event 14, 15, BGEVENT_JUMPTEXT, AzaleaGymSignText
	bg_event 29,  8, BGEVENT_JUMPTEXT, SlowpokeWellSignText
	bg_event 19, 13, BGEVENT_JUMPTEXT, CharcoalKilnSignText
	bg_event  3,  9, BGEVENT_JUMPTEXT, AzaleaTownIlexForestSignText
	bg_event 31,  6, BGEVENT_ITEM + FULL_HEAL, EVENT_AZALEA_TOWN_HIDDEN_FULL_HEAL

	def_object_events
	object_event 18, 10, SPRITE_GRAMPS, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, PAL_NPC_RED, 			OBJECTTYPE_SCRIPT, 0, AzaleaTownGrampsScript, -1
	object_event  7, 10, SPRITE_POKEFAN_F, SPRITEMOVEDATA_SPINRANDOM_SLOW, 1, 1, -1, -1, PAL_NPC_BLUE, 		OBJECTTYPE_SCRIPT, 0, AzaleaTownPokefanFScript, -1
; post game tease
	object_event 12, 10, SPRITE_BLACK_BELT, SPRITEMOVEDATA_SPINRANDOM_SLOW, 1, 1, -1, -1, PAL_NPC_BLUE, 		OBJECTTYPE_SCRIPT, 0, AzaleaBlackbeltScript, EVENT_AZALEA_BLACKBELT_POSTGAME
; others 
	object_event 26,  9, SPRITE_GRAMPS, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, 			PAL_NPC_BLUE, 		OBJECTTYPE_SCRIPT, 0, PokemonMemoriesNPCScript, -1
	object_event 11, 16, SPRITE_MATRON, SPRITEMOVEDATA_STANDING_DOWN, 0, 1, -1, -1, 0, 						OBJECTTYPE_SCRIPT, 0, AzaleaTownMatronScript, -1
	object_event 13,  7, SPRITE_KURT, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, 						OBJECTTYPE_SCRIPT, 0, KurtAZScript, EVENT_CHARCOAL_TALKED
	object_event 17, 13, SPRITE_CAMPER, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, 0, 							OBJECTTYPE_SCRIPT, 0, AzaleaTownYoungsterScript, -1
; others 
	object_event  9, 17, SPRITE_MON_ICON, SPRITEMOVEDATA_POKEMON, 0, SLOWPOKE, -1, -1, PAL_NPC_RED, 		OBJECTTYPE_SCRIPT, 0, AzaleaTownSlowpokeScript, -1
	object_event 32,  9, SPRITE_MON_ICON, SPRITEMOVEDATA_POKEMON, 0, SLOWPOKE, -1, -1, PAL_NPC_RED, 		OBJECTTYPE_SCRIPT, 0, AzaleaTownSlowpokeScript, -1
	object_event 15, 15, SPRITE_MON_ICON, SPRITEMOVEDATA_POKEMON, 0, SLOWPOKE, -1, -1, PAL_NPC_RED, 		OBJECTTYPE_SCRIPT, 0, AzaleaTownSlowpokeScript, -1
	fruittree_event  8,  2, FRUITTREE_AZALEA_TOWN, WHT_APRICORN, PAL_NPC_SILVER
	object_event 7, 5, SPRITE_KIMONO_GIRL, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, PAL_NPC_PURPLE, OBJECTTYPE_SCRIPT, 0, AzaleaTownKimonoGirlScript, EVENT_AZALEA_KIMONO_GIRL


	object_const_def
	const AZALEATOWN_GRAMPS
	const AZALEATOWN_POKEFAN_F
	const AZALEATOWN_BLACKBELT

AzaleaTownFlypointCallback:
	setflag ENGINE_FLYPOINT_AZALEA
	endcallback

Azalea_PokefanStopsYouTrigger1:
	playmusic MUSIC_MOM
	turnobject AZALEATOWN_POKEFAN_F, LEFT
	showtext Text_WaitPlayer
	turnobject PLAYER, RIGHT
	applymovement AZALEATOWN_POKEFAN_F, Movement_PokefanFRunsToYou1_AT
	showtext Text_WhatDoYouThinkYoureDoing
	follow AZALEATOWN_POKEFAN_F, PLAYER
	applymovement AZALEATOWN_POKEFAN_F, Movement_PokefanFBringsYouBack1_AT
	stopfollow
	showtext Text_ItsDangerousToGoAlone
	special RestartMapMusic
	end

Azalea_PokefanStopsYouTrigger2:
	playmusic MUSIC_MOM
	turnobject AZALEATOWN_POKEFAN_F, LEFT
	showtext Text_WaitPlayer
	turnobject PLAYER, RIGHT
	applymovement AZALEATOWN_POKEFAN_F, Movement_PokefanFRunsToYou2_AT
	showtext Text_WhatDoYouThinkYoureDoing
	follow AZALEATOWN_POKEFAN_F, PLAYER
	applymovement AZALEATOWN_POKEFAN_F, Movement_PokefanFBringsYouBack2_AT
	stopfollow
	showtext Text_ItsDangerousToGoAlone
	special RestartMapMusic
	end

Azalea_GrampsStopsYouTrigger1:
	playmusic MUSIC_MOM
	turnobject AZALEATOWN_GRAMPS, RIGHT
	showtext Text_WaitPlayer
	turnobject PLAYER, LEFT
	applymovement AZALEATOWN_GRAMPS, Movement_GrampsRunsToYou1_AT
	showtext Text_WhatDoYouThinkYoureDoing
	follow AZALEATOWN_GRAMPS, PLAYER
	applymovement AZALEATOWN_GRAMPS, Movement_GrampsBringsYouBack1_AT
	stopfollow
	showtext Text_ItsDangerousToGoAlone
	special RestartMapMusic
	end
	
Azalea_GrampsStopsYouTrigger2:
	playmusic MUSIC_MOM
	turnobject AZALEATOWN_GRAMPS, RIGHT
	showtext Text_WaitPlayer
	turnobject PLAYER, LEFT
	applymovement AZALEATOWN_GRAMPS, Movement_GrampsRunsToYou2_AT
	showtext Text_WhatDoYouThinkYoureDoing
	follow AZALEATOWN_GRAMPS, PLAYER
	applymovement AZALEATOWN_GRAMPS, Movement_GrampsBringsYouBack2_AT
	stopfollow
	showtext Text_ItsDangerousToGoAlone
	special RestartMapMusic
	end

Azalea_BlackBeltStopsYou1:
; fallthru 
Azalea_BlackBeltStopsYou2:
	pause 30
	showemote EMOTE_SAD, AZALEATOWN_BLACKBELT, 30
	end

AzaleaTownSignText:
	text "Azalea Town"
	line "Where People and"

	para "#mon Live in"
	line "Happy Harmony"
	done

KurtsHouseSignText:
	text "Kurt's House"
	done

AzaleaGymSignText:
	text "Azalea Town"
	line "#mon Gym"
	cont "Leader: Bugsy"

	para "The Walking"
	line "Bug #mon"
	cont "Encyclopedia"
	done

SlowpokeWellSignText:
	text "Slowpoke Well"

	para "Records show that"
	line "a Slowpoke's yawn"

	para "ended a drought"
	line "400 years ago."
	done

CharcoalKilnSignText:
	text "Charcoal Kiln"
	done

AzaleaTownIlexForestSignText:
	text "Ilex Forest"

	para "Enter through the"
	line "gate."
	done

AzaleaTownGrampsScript:
	checkevent EVENT_SOLVED_KABUTO_PUZZLE
	iftrue_jumptextfaceplayer .Text22
	checkevent EVENT_GOT_A_POKEMON
	iftrue_jumptextfaceplayer .Text2
	jumpthistextfaceplayer

	text "<PLAYER>, you"
	line "have a ceremony"
	cont "today."
	
	para "At mine, we had"
	line "so many people."
	
	para "I hope you get"
	line "a good showing."
	done

.Text2:
	text "Slowpoke well"
	line "is so deep."

	para "I wonder if it"
	line "connects to"
	cont "Union Cave?"
	done

.Text22:
	text "What's Kurt doing"
	line "in Ilex Forest?"
	
	para "Is he waiting for"
	line "you in there?"
	done

KurtAZScript:
	opentext
	jumpthisopenedtext
	
	text "Follow this path"
	line "when you have"
	para "talked to the"
	line "charcoal family."
	done

AzaleaTownPokefanFScript:
	checkevent EVENT_SOLVED_KABUTO_PUZZLE
	iftrue_jumptextfaceplayer .Text33
	checkevent EVENT_GOT_A_POKEMON
	iftrue_jumptextfaceplayer .Text3
	jumpthistextfaceplayer

	text "Good luck at"
	line "your ceremony!"
	done
	
.Text3:
	text "The legend of"
	line "Slowpoke Well?"
	
	para "There was a"
	line "deep drought."
	
	para "Azaleans dug"
	line "for water. A"
	para "Slowpoke crawled"
	line "out of the hole,"
	para "yawned, and a"
	line "rain started for"
	cont "thirty days!"
	
	para "There's so many"
	line "caverns inside, I"
	para "wonder if it is"
	line "affected by the"
	cont "Union Cave mine."
	done

.Text33:
	text "Oh, you have an"
	line "Unown Report?"
	
	para "Are you going to"
	line "use it for your"
	para "ceremony at the"
	line "Ilex Shrine?"
	done

AzaleaTownYoungsterScript:
	checkevent EVENT_SOLVED_KABUTO_PUZZLE
	iftrue_jumptextfaceplayer .Text44
	checkevent EVENT_GOT_A_POKEMON
	iftrue_jumptextfaceplayer .Text4
	jumpthistextfaceplayer

	text "I'm surprised"
	line "<RIVAL> is doing"
	para "the ceremony. He"
	line "doesn't get along"
	cont "with Kurt."
	done

.Text4:
	text "I can hear the"
	line "Union Cave miners"
	para "working from the"
	line "Slowpoke Well."
	
	para "I wonder if they"
	line "are connected,"
	cont "deep underground?"
	done

.Text44:
	text "I saw <RIVAL> go"
	line "into Ilex Forest."
	
	para "I wonder if he is"
	line "going to finish"
	para "the ceremony at"
	line "the Ilex Shrine?"
	done

AzaleaTownMatronScript:
	checkevent EVENT_BEAT_BUGSY
	iftrue_jumptextfaceplayer .BugsyIsHappyText
	jumpthistextfaceplayer
	
	text "Bugsy is feeling"
	line "down. No one is"
	para "interested in his"
	line "research."
	done
	
.BugsyIsHappyText
	text "Bugsy has made"
	line "some amazing new"
	cont "discovery!"
	
	para "He is back to"
	line "feeling like"
	cont "himself again."
	done

AzaleaTownSlowpokeScript:
	opentext
	writethistext
		text "A robotic foun-"
		line "tain sculpture"
		para "of a Slowpoke"
		line "yawning."
		
		para "But there's no"
		line "water, just some"
		cont "dusty leaves."
		done
	waitbutton
	endtext

Text_WaitPlayer:
	text "Wait, <PLAYER>!"
	done

Text_WhatDoYouThinkYoureDoing:
	text "What do you think"
	line "you're doing?"
	done

Text_ItsDangerousToGoAlone:
	text "Today's the day"
	line "of your ceremony!"
	done

Movement_PokefanFRunsToYou1_AT:
	step_left
	step_end

Movement_PokefanFRunsToYou2_AT:
	step_left
	step_left
	turn_head_down
	step_end

Movement_PokefanFBringsYouBack2_AT:
	step_right
Movement_PokefanFBringsYouBack1_AT:
	step_right
	turn_head_left
	step_end 
	
Movement_GrampsRunsToYou1_AT:
	step_right
	step_end

Movement_GrampsRunsToYou2_AT:
	step_right
	step_right
	turn_head_down
	step_end

Movement_GrampsBringsYouBack2_AT:
	step_left
Movement_GrampsBringsYouBack1_AT:
	step_left
	turn_head_right
	step_end 

PokemonMemoriesNPCScript:
    faceplayer
    opentext
    checkevent EVENT_GOT_SILK_SCARF_FROM_MEMORIES_NPC
    iftrue .CheckHoothoot
	writetext AzaleaUsedToBeATrainerText
	waitbutton
    writetext AskForTeddiursaText
    promptbutton
    checkpoke TEDDIURSA
    iftrue .GiveSilkScarf
    writetext DontHaveTeddiursaText
    waitbutton
    closetext
    end

.GiveSilkScarf:
    writetext GiveSilkScarfText
    promptbutton
    verbosegiveitem SILK_SCARF
    iffalse .BagFull
    setevent EVENT_GOT_SILK_SCARF_FROM_MEMORIES_NPC
    sjump .CheckHoothoot

.CheckHoothoot:
    checkevent EVENT_GOT_SHARP_BEAK_FROM_MEMORIES_NPC
    iftrue .CheckNidoran
    writetext AskForHoothootText
    promptbutton
    checkpoke HOOTHOOT
    iftrue .GiveSharpBeak
    writetext DontHaveHoothootText
    waitbutton
    closetext
    end

.GiveSharpBeak:
    writetext GiveSharpBeakText
    promptbutton
    verbosegiveitem SHARP_BEAK
    iffalse .BagFull
    setevent EVENT_GOT_SHARP_BEAK_FROM_MEMORIES_NPC
    sjump .CheckNidoran

.CheckNidoran:
    checkevent EVENT_GOT_POISON_BARB_FROM_MEMORIES_NPC
    iftrue .AllDone
    writetext AskForNidoranText
    promptbutton
    checkpoke NIDORAN
    iftrue .GivePoisonBarb
    writetext DontHaveNidoranText
    waitbutton
    closetext
    end

.GivePoisonBarb:
    writetext GivePoisonBarbText
    promptbutton
    verbosegiveitem POISON_BARB
    iffalse .BagFull
    setevent EVENT_GOT_POISON_BARB_FROM_MEMORIES_NPC
    sjump .AllDone

.AllDone:
    writetext AllDoneText
    waitbutton
    closetext
    end

.BagFull:
    writetext BagFullText
    waitbutton
    closetext
    end

AzaleaUsedToBeATrainerText: ; works
	text "Ah, a trainer!"
	
	para "I used to be"
	line "one, just like"
	para "you. I still"
	line "have a lot of"
	para "items. If you"
	line "show me some of"
	para "my favorites,"
	line "I'll pass them"
	cont "down to you."
	done

AskForTeddiursaText:
    text "Can you show me"
    line "the little bear"
    para "#mon that only"
    line "drifts away from"
    para "its mother to"
    line "gather honey?"
    done

DontHaveTeddiursaText:
    text "Oh, you don't have"
    line "one? That's okay."
    para "Come back if you"
    line "find one!"
    done

GiveSilkScarfText:
    text "Oh, Teddiursa!"
    line "How adorable!"
    para "Here, take this"
    line "Silk Scarf!"
    done

AskForHoothootText:
    text "Next, can you show"
    line "me the owl"
    para "#mon that"
	line "stands on 1 leg?"
    done

DontHaveHoothootText:
    text "No? Well, come"
	line "back if you do!"
    done

GiveSharpBeakText:
    text "Ah, Hoothoot! It"
    line "brings back so"
    para "many memories!"
    line "Here's a Sharp"
    cont "Beak for you!"
    done

AskForNidoranText:
    text "Lastly, can you"
    line "show me the"
    para "Poison Point"
	line "#mon that"
	para "evolves based on"
	line "its Attack and"
	cont "Defense stats?"
    done

DontHaveNidoranText:
    text "Try looking on"
	line "Route 33 during"
	cont "the day!"
    done

GivePoisonBarbText:
    text "Nidoran! So cute!"
    line "Here's a Poison"
    cont "Barb for you!"
    done

AllDoneText:
    text "Thank you for"
    line "indulging an old"
    para "trainer's"
    line "memories!"
    done

BagFullText:
    text "Oh! Your Bag is"
    line "full!"
    done

AzaleaTownKimonoGirlScript:
	faceplayer
	opentext
	writetext AzaleaTownWhatPotentialText
	promptbutton
	farscall KimonoHiddenPowerScript
	iffalse_jumptext AzaleaTownDV_Setting_CancelText
	ifequal 1, .Egg
	writetext DVChangeConfirmedTextAzalea
	waitbutton
	closetext
	end

.Egg:
	jumptext AzaleaTownDV_Setting_EggText

AzaleaTownWhatPotentialText:
	text "I heard that a"
	line "young person from"
	para "Azalea Town had"
	line "been called to a"
	cont "quest by Celebi."
	
	para "Naturally, I want"
	line "to assist in any"
	cont "way I can."
	
	para "For instance, I"
	line "can help one of"
	cont "your #mon"
	para "express a"
	line "different part of"
	cont "its lineage."
	done

DVChangeConfirmedTextAzalea:
	text "The transformation"
	line "is complete!"
	
	para "Your #mon has"
	line "unlocked its true"
	cont "potential!"
	done

AzaleaTownDV_Setting_CancelText:
	text "Greatness lies"
	line "within - if you"
	para "have the courage"
	line "to show it!"
	done

AzaleaTownGreatnessLiesWithinText:
	text "Greatness lies"
	line "within!"
	done

AzaleaTownDV_Setting_EggText:
	text "That's only an"
	line "egg! Give it time"
	cont "to grow."
	done

AzaleaBlackbeltScript:
	jumpthistextfaceplayer

AzaleaBlackbeltPostgateText:
	text_high
    text " <RIVAL>'s Dad: " 
	next
	text_start 
	
	text "<PLAYER>, I got"
	line "a letter from"
	cont "<RIVAL>."
	
	para "He's in Blackthorn"
	line "and it doesn't"
	para "sound like he's"
	line "coming back."
	
	para "He sent me the"
	line "blueprints for"
	cont "his distiller,"
	
	para "so I can keep"
	line "up production"
	para "even if more of"
	line "the forest is"
	cont "logged."

	para "..."
	
	para "I just want to"
	line "know he's OK."	
	done
