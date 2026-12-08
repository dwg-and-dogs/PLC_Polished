TinderGarden_MapScriptHeader: 
	def_scene_scripts
	scene_script CelebiCeremonyIntroScript

	def_callbacks
	callback MAPCALLBACK_TILES, TinderGardenTilesCallback
	
	def_warp_events
	warp_event  4, 17, AZALEA_TOWN, 9
	warp_event  5, 17, AZALEA_TOWN, 10	
	warp_event 12,  0, RUINS_OF_ALPH_OUTSIDE, 9 
	warp_event 13,  0, RUINS_OF_ALPH_OUTSIDE, 10
	
	
	def_coord_events
	coord_event  4, 14, 1, TinderGardenTryToLeaveScript
	coord_event  5, 14, 1, TinderGardenTryToLeaveScript
	coord_event  4, 14, 3, TinderGardenRivalBattleScript1
	coord_event  5, 14, 3, TinderGardenRivalBattleScript2	;add text for the tree
;	coord_event  3, 3, 4, TinderGardernWatchTheLoggersScript ; this needs to have a different music, hah

	def_bg_events
	bg_event  4,  8, BGEVENT_JUMPTEXT, TGTreeText
	bg_event  4,  9, BGEVENT_JUMPTEXT, TGTreeText
	bg_event  5,  8, BGEVENT_JUMPTEXT, TGTreeText
	bg_event  5,  9, BGEVENT_JUMPTEXT, TGTreeText	
	bg_event  0, 16, BGEVENT_JUMPTEXT, LittleGiddingText
	
	def_object_events
	object_event  4, 10, SPRITE_KURT, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, TGKurtScript, EVENT_KURT_HEARS_LOGGERS
	object_event  3, 10, SPRITE_OAK, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, OakScript, EVENT_KURT_HEARS_LOGGERS
	object_event  5, 10, SPRITE_BLACK_BELT, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, CharcoalScript, EVENT_KURT_HEARS_LOGGERS
	object_event  5, 12, SPRITE_RIVAL, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, RivalScript, EVENT_KURT_HEARS_LOGGERS
	object_event  8, 10, SPRITE_WEIRD_TREE, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, CyndaquilPokeBallScript, EVENT_KURTS_HOUSE_KURT_0
	object_event  8, 11, SPRITE_WEIRD_TREE, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, OshawottPokeBallScript, EVENT_KURTS_HOUSE_KURT_0
	object_event  8, 12, SPRITE_WEIRD_TREE, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, RowletPokeBallScript, EVENT_KURTS_HOUSE_KURT_0
	object_event  4,  9, SPRITE_CELEBI, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, CelebiScript, EVENT_KURTS_HOUSE_KURT_0
	object_event  4, 11, SPRITE_PRYCE, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, PryceScript, EVENT_TALKED_TO_PRYCE_TINDER_GARDEN 



	object_const_def
	const TINDER_GARDEN_KURT
	const TINDER_GARDEN_OAK
	const TINDER_GARDEN_BLACK_BELT
	const TINDER_GARDEN_RIVAL
	const TINDER_GARDEN_POKE_BALL1
	const TINDER_GARDEN_POKE_BALL2
	const TINDER_GARDEN_POKE_BALL3	
	const TINDER_GARDEN_CELEBI
	const TINDER_GARDEN_PRYCE

TinderGardenTilesCallback:
	checkevent EVENT_BEAT_RUIN_MANIAC_PETRY
	iffalse .Done
	changeblock 12,  8, $01
.Done:
	endcallback

CelebiCeremonyIntroScript:
	sdefer .Script
	end
	
.Script:
	applymovement PLAYER, TGPlayerWalksToTreeMovement
	showemote EMOTE_SHOCK, PLAYER, 60
	opentext
	writetext KurtText_Intro
	waitbutton
	writetext KurtText_Intro_2
	waitbutton
	writetext KurtText_Intro_3
	waitbutton
	closetext
	applymovement TINDER_GARDEN_OAK, TGOakMovesToYouMovement
	opentext
	writetext OakText_Pokedex
	waitbutton
	playsound SFX_ITEM
	waitsfx
	writetext OakText_Balls
	getitemname POKE_BALL, $1
	callstd receiveitem
	giveitem POKE_BALL, 5
	itemnotify
	writetext CatchAll
	waitbutton
	setflag ENGINE_POKEDEX
	closetext
	applymovement TINDER_GARDEN_OAK, TGOakMovesToRivalMovement
	opentext
	writetext OakText_PokedexRival
	waitbutton
	playsound SFX_ITEM
	waitsfx
	closetext
	applymovement TINDER_GARDEN_OAK, TGOakMovesBackMovement
	opentext 
	writetext KurtLetsBegin
	waitbutton
	closetext
	turnobject TINDER_GARDEN_KURT, UP
	turnobject TINDER_GARDEN_BLACK_BELT, UP
	applymovement TINDER_GARDEN_OAK, TGOakBeginMovement 
	opentext
	writetext KurtLetsBegin2
	waitbutton
	closetext 
	pause 60
	appear TINDER_GARDEN_CELEBI
	showemote EMOTE_SHOCK, TINDER_GARDEN_KURT, 60
	applymovement TINDER_GARDEN_KURT, TGKurtMovesAway
	turnobject TINDER_GARDEN_BLACK_BELT, LEFT
	applymovement TINDER_GARDEN_CELEBI, TGCelebiMovesToYou
	opentext
	writetext CelebiHeroText
	promptbutton
	closetext
	disappear TINDER_GARDEN_CELEBI
	special Special_FadeBlackQuickly
	special Special_ReloadSpritesNoPalettes
	appear TINDER_GARDEN_POKE_BALL1
	appear TINDER_GARDEN_POKE_BALL2	
	appear TINDER_GARDEN_POKE_BALL3	
	special Special_FadeInQuickly
	special RestartMapMusic
	applymovement TINDER_GARDEN_KURT, TGKurtMovesBeforeOak
	opentext
	writetext WasThatCelebiText 
	waitbutton
	closetext
	turnobject TINDER_GARDEN_BLACK_BELT, DOWN
	applymovement TINDER_GARDEN_OAK, TGOakChecksBalls
	pause 30
	applymovement TINDER_GARDEN_OAK, TGOakChecksBalls2
	pause 30
	applymovement TINDER_GARDEN_OAK, TGOakChecksBalls3
	pause 30
	applymovement TINDER_GARDEN_OAK, TGOakChecksBalls4
	pause 30
	showemote EMOTE_SHOCK, TINDER_GARDEN_OAK, 60
	opentext
	writetext WasThatCelebiTextOak	
	waitbutton
	closetext
	applymovement TINDER_GARDEN_KURT, TGKurtChecksBalls 
	pause 30
	applymovement TINDER_GARDEN_KURT, TGKurtChecksBalls2 
	pause 30
	applymovement TINDER_GARDEN_KURT, TGKurtChecksBalls3 
	pause 30
	applymovement TINDER_GARDEN_KURT, TGKurtChecksBalls4 
	pause 30	

	opentext
	writetext WasThatCelebiTextKurt
	waitbutton
	closetext
	setscene $1
	end

TGPlayerWalksToTreeMovement:
	step_up
	step_up
	step_up
	step_up
	step_up
	step_end
	
TGOakMovesToYouMovement:
	step_down
	step_right
	turn_head_down
	step_end
	
TGOakMovesToRivalMovement:
	step_right
	turn_head_down
	step_end
	
TGOakMovesBackMovement:
	step_left
	step_left
	step_up
	turn_head_down
	step_end

KurtText_Intro:
	text_high
    text " Kurt: "
	next
	text_start 
	text "Surprise!"
	line "Oak is here."
	
	para "Pryce couldn't"
	line "make it. I'm sure"
	cont "he'll come later."
	
	para "I see <RIVAL>"
	line "came without his"
	cont "clunky glassware."
	done

KurtText_Intro_2:
	text_high
    text " <RIVAL>: "
	next
	text_start 	
	text "Hey! My distiller"
	line "can save Azalea!"
	para "It extracts 10x"
	line "5x more oil than-"
	done

KurtText_Intro_3:
	text_high
    text " Kurt: "
	next
	text_start 
	text "Take a joke,"
	line "kid!"
	done
	
OakText_Pokedex:
	text_high
    text " Oak: "
	next
	text_start 
	text "Now that you're"
	line "old enough, you"
	cont "should have this."
	
	para "It's a #dex!"
	done


OakText_Balls:
	text_high
    text " Oak: "
	next
	text_start 
	text "You'll want these"
	line "to fill it up."
	done

OakText_PokedexRival:
	text_high
    text " Oak: "
	next
	text_start 
	text "I brought them"
	line "for you as well."
	done

CatchAll:
	text_high
    text " Oak: "
	next
	text_start 
	text "Best of luck!"
	done
	
KurtLetsBegin:	
	text_high
    text " Kurt: "
	next
	text_start 
	text "Let's begin."
	done
	
KurtLetsBegin2:	
	text_high
    text " Kurt: "
	next
	text_start 
	text "Ilex, we honor"
	line "this tree."

	para "Yearly, its fruit"
	line "and leaves go red,"
	
	para "as if going down"
	line "in flames."
	
	para "They fall and en-"
	line "rich the soil,"

	para "so the next gene-"
	line "ration can rise"
	para "in an inheritance"
	line "of fallen leaves"
	para "like a phoenix"
	line "from the ashes."
	done

TGOakBeginMovement:
	step_up
	turn_head_right
	step_end

TinderGardenTryToLeaveScript:
	showtext TGWhereYouGoing
	applyonemovement PLAYER, step_up
	end

WasThatCelebiText:
	text_high
    text " Kurt: "
	next
	text_start 
	text "Was that..."
	line "Celebi?"
	
	para "And there are"
	line "3 #mon"
	cont "over there!"
	done

WasThatCelebiTextOak:
	text_high
    text " Oak: "
	next
	text_start 
	text "Such rare"
	line "#mon!"
	done

WasThatCelebiTextKurt:
	text_high
    text " Kurt: "
	next
	text_start
	text "Hold on, I"
	line "know these from"
	cont "an old book."
	
	para "These three were"
	line "carried by a hero"
	cont "long ago."
	
	para "Clearly, Celebi"
	line "brought them for"
	para "you both. You"
	line "should pick one!"
	done

TGKurtMovesAway:
	step_down
	step_right
	turn_head_left
	step_end

TGCelebiMovesToYou:
	step_down
	step_down
	step_end

TGOakChecksBalls:
	step_down
	step_down
	step_right
	step_right
	step_right
	step_down
	step_right
	step_end
; pause here

TGOakChecksBalls2:
	step_up
	turn_head_right
	step_end
; pause here 

TGOakChecksBalls3:
	step_up
	turn_head_right
	step_end
; pause here

TGOakChecksBalls4:
	step_down
	step_left
	step_left
	step_left
	step_left
	step_up
	turn_head_down	
	step_end
	
TGKurtMovesBeforeOak:
	step_left
	step_up
	turn_head_down
	step_end

TGOakGoesBack:
	step_left
	step_left
	step_up
	step_left
	step_left
	step_left
	turn_head_right
	step_end

TGKurtChecksBalls:
	step_down
	step_right
	step_right
	step_right
	step_end

TGKurtChecksBalls2:
	step_up
	turn_head_right
	step_end

TGKurtChecksBalls3:
	step_down
	step_down
	turn_head_right
	step_end

TGKurtChecksBalls4:
	step_up
	step_left
	step_left
	step_left
	step_up
	turn_head_down
	step_end

TGWhereYouGoing:
	text "Wait! Where"
	line "are you going?"
	done

CyndaquilPokeBallScript: 
	checkevent EVENT_GOT_A_POKEMON
	iftrue_jumptext CelebiPokeBallText 
	refreshscreen
	pokepic CYNDAQUIL
	cry CYNDAQUIL
	waitbutton
	closepokepic
	opentext
	writetext TakeCyndaquilText
	yesorno
	iffalse_jumpopenedtext DidntChooseStarterText
	disappear TINDER_GARDEN_POKE_BALL1
	setevent EVENT_GOT_CYNDAQUIL 
	setevent EVENT_GOT_A_POKEMON
	writetext ChoseStarterText;;;
	promptbutton
	waitsfx
	givepoke CYNDAQUIL, NO_FORM, 5, ORAN_BERRY 
	writetext RivalChoosesStarterText;;;
	waitbutton
	closetext
	applymovement TINDER_GARDEN_RIVAL, RivalPicksOshawottMovement;;;
	pause 60
	disappear TINDER_GARDEN_POKE_BALL2
	opentext
	getmonname OSHAWOTT, STRING_BUFFER_3
	writetext RivalReceivedStarterText;;;
	playsound SFX_CAUGHT_MON
	waitsfx
	waitbutton
	closetext
	applymovement TINDER_GARDEN_RIVAL, RivalAfterOshawottMovement
	opentext
	writetext KurtGreatJobText
	waitbutton
	turnobject TINDER_GARDEN_KURT, RIGHT
	writetext KurtDontLoseItText
	waitbutton
	turnobject TINDER_GARDEN_KURT, DOWN
	closetext
	setevent EVENT_KURT_HEARS_LOGGERS
	setscene $3
	end
	
OshawottPokeBallScript:
	checkevent EVENT_GOT_A_POKEMON
	iftrue_jumptext CelebiPokeBallText
	refreshscreen
	pokepic OSHAWOTT
	cry OSHAWOTT
	waitbutton
	closepokepic
	opentext
	writetext TakeOshawottText
	yesorno
	iffalse_jumpopenedtext DidntChooseStarterText
	disappear TINDER_GARDEN_POKE_BALL2
	setevent EVENT_GOT_OSHAWOTT
	setevent EVENT_GOT_A_POKEMON
	writetext ChoseStarterText
	promptbutton
	waitsfx
	givepoke OSHAWOTT, NO_FORM, 5, ORAN_BERRY
	writetext RivalChoosesStarterText
	waitbutton
	closetext
	applymovement TINDER_GARDEN_RIVAL, RivalPicksRowletMovement
	pause 60
	disappear TINDER_GARDEN_POKE_BALL3
	opentext
	getmonname ROWLET, STRING_BUFFER_3
	writetext RivalReceivedStarterText
	playsound SFX_CAUGHT_MON
	waitsfx
	promptbutton
	closetext
	applymovement TINDER_GARDEN_RIVAL, RivalAfterRowletMovement
	opentext
	writetext KurtGreatJobText
	turnobject TINDER_GARDEN_KURT, RIGHT
	writetext KurtDontLoseItText
	waitbutton
	turnobject TINDER_GARDEN_KURT, DOWN
	closetext
	setevent EVENT_KURT_HEARS_LOGGERS
	setscene $3
	end
	
RowletPokeBallScript:
	checkevent EVENT_GOT_A_POKEMON
	iftrue_jumptext CelebiPokeBallText
	refreshscreen
	pokepic ROWLET
	cry ROWLET
	waitbutton
	closepokepic
	opentext
	writetext TakeRowletText
	yesorno
	iffalse_jumpopenedtext DidntChooseStarterText
	disappear TINDER_GARDEN_POKE_BALL3
	setevent EVENT_GOT_ROWLET
	setevent EVENT_GOT_A_POKEMON
	writetext ChoseStarterText
	promptbutton
	waitsfx
	givepoke ROWLET, NO_FORM, 5, ORAN_BERRY
	writetext RivalChoosesStarterText
	waitbutton
	closetext
	applymovement TINDER_GARDEN_RIVAL, RivalPicksCyndaquilMovement
	pause 60
	disappear TINDER_GARDEN_POKE_BALL1
	opentext
	getmonname CYNDAQUIL, STRING_BUFFER_3
	writetext RivalReceivedStarterText
	playsound SFX_CAUGHT_MON
	waitsfx
	waitbutton
	closetext
	applymovement TINDER_GARDEN_RIVAL, RivalAfterCyndaquilMovement
	opentext
	writetext KurtGreatJobText
	turnobject TINDER_GARDEN_KURT, RIGHT
	writetext KurtDontLoseItText
	waitbutton
	turnobject TINDER_GARDEN_KURT, DOWN
	closetext
	setevent EVENT_KURT_HEARS_LOGGERS
	setscene $3
	end
	
TakeCyndaquilText:	
	text_high
    text " Kurt: "
	next
	text_start
	text "So, you want"
	line "Cyndaquil?"
	
	para "You know, that"
	line "was your dad's"
	cont "first #mon."
	done

TakeOshawottText:
	text_high
    text " Kurt: "
	next
	text_start
	text "So, you want"
	line "Oshawott?"
	done

TakeRowletText:
	text_high
    text " Kurt: "
	next
	text_start
	text "So, you want"
	line "Rowlet?"
	done

DidntChooseStarterText:
	text_high
    text " Kurt: "
	next
	text_start
	text "Your partner is"
	line "important."
	done

ChoseStarterText:
	text_high
    text " Kurt: "
	next
	text_start
	text "That's a great"
	line "#mon!"
	done

ReceivedStarterText:
	text "<PLAYER> received"
	line ""
	text_ram wStringBuffer3
	text "!"
	done

RivalChoosesStarterText:
	text "<RIVAL>: I'll"
	line "pick this one!"
	done

RivalReceivedStarterText:
	text "<RIVAL>"
    line "received"
	cont ""
	text_ram wStringBuffer3
	text "!"
	done

KurtGreatJobText:
	text_high
    text " Kurt: "
	next
	text_start
	text "Wonderful! Now,"
	line "you both have"
	cont "great #mon."
	done

KurtDontLoseItText:
	text_high
    text " Kurt: "
	next
	text_start
	text "Let's hope that"
	line "he doesn't lose"
	cont "this one in the"
	cont "forest..."
	
	para "Now to go rebuild"
	line "the shrine!"
	done

RivalPicksRowletMovement:
	step_right
	step_right
	step_end

RivalPicksCyndaquilMovement:
	step_right
	step_up
	step_up
	step_right
	step_end

RivalPicksOshawottMovement:
	step_right
	step_up
	step_right
	step_end

RivalAfterCyndaquilMovement:
	step_left
	step_down
	step_down
	step_left
	turn_head_up
	step_end

RivalAfterRowletMovement:
	step_left
	step_left
	turn_head_up
	step_end	

RivalAfterOshawottMovement:
	step_left
	step_down
	step_left
	turn_head_up
	step_end

TinderGardenRivalBattleScript2:
	applymovement PLAYER, PlayerMovesForRivalBattle
TinderGardenRivalBattleScript1:
	turnobject PLAYER, UP
	turnobject TINDER_GARDEN_RIVAL, DOWN
	playmusic MUSIC_RIVAL_ENCOUNTER 
	applymovement TINDER_GARDEN_RIVAL, TGRivalBattleMove3 
	turnobject PLAYER, RIGHT
	opentext
	writetext TGRivalChallengeText
	waitbutton
	winlosstext TGRivalWinText, TGRivalLoseText
	setlasttalked TINDER_GARDEN_RIVAL ; needed?
	checkevent EVENT_GOT_OSHAWOTT
	iftrue .Oshawott
	checkevent EVENT_GOT_ROWLET
	iftrue .Rowlet
	loadtrainer RIVAL0, 3 ;should have oshawott
	loadvar VAR_BATTLETYPE, BATTLETYPE_CANLOSE
	startbattle
	dontrestartmapmusic
	reloadmap
	special DeleteSavedMusic
	playmusic MUSIC_RIVAL_AFTER 
	iftrue .AfterYourDefeat
	sjump .AfterVictorious

.Oshawott:
	loadtrainer RIVAL0, 1 ; should have rowlet
	loadvar VAR_BATTLETYPE, BATTLETYPE_CANLOSE
	startbattle
	dontrestartmapmusic
	reloadmap
	special DeleteSavedMusic
	playmusic MUSIC_LYRA_DEPARTURE_HGSS
	iftrue .AfterVictorious
	sjump .AfterYourDefeat

.Rowlet:
	loadtrainer RIVAL0, 2 ; should have cyndaquil
	loadvar VAR_BATTLETYPE, BATTLETYPE_CANLOSE
	startbattle
	dontrestartmapmusic
	reloadmap
	special DeleteSavedMusic
	playmusic MUSIC_LYRA_DEPARTURE_HGSS
	iftrue .AfterVictorious
	sjump .AfterYourDefeat

.AfterVictorious:
	showtext TGRivalText_YouWon
	sjump .FinishRival

.AfterYourDefeat:
	showtext TGRivalText_YouLost
.FinishRival: 
	turnobject TINDER_GARDEN_RIVAL, LEFT
	opentext
	writetext TGRivalGoodbyeText
	promptbutton
	closetext
	applymovement TINDER_GARDEN_RIVAL, TGRivalLeavesMovement
	disappear TINDER_GARDEN_RIVAL
	pause 60
	earthquake 30
	playsound SFX_CUT 
	applymovement TINDER_GARDEN_KURT, KurtMovesForward
	showemote EMOTE_SHOCK, TINDER_GARDEN_KURT, 60
	opentext
	writetext KurtThinksTheyreCuttingTreesText
	promptbutton
	closetext
	applymovement TINDER_GARDEN_KURT, KurtLeavesInAHurryMovement
	disappear TINDER_GARDEN_KURT
	setscene $4 ; 
	setmapscene AZALEA_TOWN, $1 
	setmapscene ILEX_FOREST, $1 
	clearevent EVENT_KURTS_HOUSE_NOTEBOOK
	clearevent EVENT_KILN_BOSS
	setevent EVENT_ILEX_FOREST_RIVAL
	special HealParty
	playmapmusic
	end
	
TGRivalBattleMove3:
	step_down
	step_down
	turn_head_left
	step_end

CelebiPokeBallText:
	text "It's one of the"
	line "#mon sent by"
	cont "Celebi."
	done

CelebiHeroText:
	text_high
    text " Celebi: "
	next
	text_start 
	text "An unnatural"
	line "force threatens"
	cont "my forest! Help!"
	done

OakScript:
	faceplayer
	opentext
	jumpopenedtext OakPokemonText

PryceScript:
	checkevent EVENT_GOT_RETURN_PRYCE
	iftrue_jumptextfaceplayer PryceWatchKurtPleaseText2
	faceplayer
	opentext
	writetext PrycePokemonText
	promptbutton
	verbosegivetmhm TM_RETURN
	writetext PryceWatchKurtPleaseText1
	waitbutton
	writetext PryceWatchKurtPleaseText3
	waitbutton 
	writetext PryceWatchKurtPleaseText4
	waitbutton
	closetext
	setevent EVENT_GOT_RETURN_PRYCE
	setevent EVENT_TALKED_TO_PRYCE_TINDER_GARDEN
	end

PryceWatchKurtPleaseText1:
	text_high
    text " Pryce: "
	next
	text_start
	text "<PLAYER>, please"
	line "look after Kurt."
	
	para "The world's"
	line "changing fast, so"
	cont "not everyone sees"
	para "eye-to-eye with"
	line "him - even those"
	cont "he's closest to."
	
	para "He took it hard"
	line "when your dad"
	cont "moved away."
	done


PryceWatchKurtPleaseText3:
	text_high
    text " Pryce: "
	next
	text_start
	text "Kurt's always been"
	line "steadfast."
	
	para "But now, he uses"
	line "tradition like a"
	para "weapon against"
	line "anyone he disa-"
	cont "grees with."
	
	para "Tradition should"
	line "bring people in!"
	done

PryceWatchKurtPleaseText4:
	text_high
    text " Pryce: "
	next
	text_start
	text "He's not entirely"
	line "wrong, mind you."
	
	para "Johto could use"
	line "more people who"
	para "care about their"
	line "community's"
	para "legacy, not just"
	line "their own."
	
	para "Where is Kurt?"
	line "He must be at the"
	cont "Ilex Shrine, to"
	para "finish your"
	line "ceremony."
	done


PrycePokemonText:
	text_high
    text " Pryce: "
	next
	text_start
	text "Oh, <PLAYER>!"
	line "Look at you now!"

	para "Forgive my"
	line "tardiness."

	para "Your very own"
	line "#mon partner!"

	para "This gift is for"
	line "you. This TM grows"
	para "stronger with"
	line "your bond!"
	done

PryceWatchKurtPleaseText2:
	text_high
    text " Pryce: "
	next
	text_start
	text "<PLAYER>, please"
	line "look out for Kurt"
	cont "for me, alright?"
	done

TGKurtScript:
	faceplayer
	opentext
	jumpopenedtext TGKurtFirstPokemonText

OakPokemonText:
	text "How strange!"
	line "I haven't had a"
	para "rush like that in"
	line "over 20 years!"
	done


CharcoalScript:
	faceplayer
	opentext
	checkevent EVENT_KURT_HEARS_LOGGERS
	iftrue_jumpopenedtext CharcoalSadText
	jumpopenedtext CharcoalCuttingText

CharcoalCuttingText:
	text "They've been"
	line "building this"
	para "shrine every 20"
	line "years for many"
	cont "generations."

	para "But now, it's"
	line "uncertain. The"
	para "forest is so"
	line "thin, we can't"
	cont "make Charcoal."
	
	para "How will we go"
	line "on?"
	done


CharcoalSadText:
	text "Really? <RIVAL>"
	line "is going away on"
	cont "his own?"
	
	para "I hope I wasn't"
	line "too harsh on him."
	
	para "I wanted him to"
	line "be able to have"
	cont "a life, here."
	done

TGKurtFirstPokemonText:
	text "Your first"
	line "#mon! So"
	cont "exciting."
	done

RivalScript:
	faceplayer
	opentext
	jumpopenedtext RivalIndependentText

RivalIndependentText:
	text_high
    text " <RIVAL>: "
	next
	text_start
	text "No one sees my"
	line "ingenuity."
	done

TGRivalChallengeText:
	text_high
    text " <RIVAL>: "
	next
	text_start
	text "<PLAYER>, now"
	line "that we both"
	para "have #mon,"
	line "let's battle!"
	
	para "I'll show you,"
	line "your gramps, and"
	para "this whole town"
	line "that I'm capable!"
	done

TGRivalLoseText:
	text "Showed you."
	
	para "Oh, Kurt, I"
	line "heard that jab"
	cont "about losing this"
	cont "#mon."
	done

TGRivalWinText:
	text "I'm only going"
	line "to get stronger."
	
	para "Oh, Kurt, I"
	line "heard that jab"
	para "about losing this"
	line "#mon."
	done

TGRivalText_YouWon:
	text_high
    text " <RIVAL>: "
	next
	text_start
	text "I've been treated"
	line "like I don't"
	cont "belong."
	
	para "I'm going to"
	line "show you all!"
	done
	
TGRivalText_YouLost:
	text_high
    text " <RIVAL>: "
	next
	text_start
	text "This is the start"
	line "of my story."
	
	para "I can reach my"
	line "potential without"
	para "you all holding"
	line "me back."
	done

TGRivalGoodbyeText:
	text_high
    text " <RIVAL>: "
	next
	text_start
	text "Now, with my own"
	line "#mon, I'm"
	cont "leaving."
	
	para "My invention could"
	line "have saved us."
	
	para "Who put you in"
	line "charge, anyway?"
	done

PlayerMovesForRivalBattle:
	step_left
	turn_head_up
	step_end

TGRivalLeavesMovement:
	step_down
	step_down
	step_down
	step_end

KurtThinksTheyreCuttingTreesText:	
	text_high
    text " Kurt: "
	next
	text_start
	text "What's that?"
	
	para "Are they cutting"
	line "by the shrine?"

	para "That's against"
	line "the agreement!"
	
	para "<PLAYER>, we"
	line "need to stop them!"
	
	para "Now that you have"
	line "a #mon, you"
	para "should catch more"
	line "from Route 33 or"
	cont "Slowpoke Well."
	
	para "Hang on, Ilex!"
	line "I'm on my way!"
	done


KurtMovesForward:
	step_down
	step_down
	step_end

KurtLeavesInAHurryMovement:
	step_down
	step_right
	step_down
	step_down
	step_down
	step_down
	step_end

TGTreeText:
	text "A beautiful"
	line "blossoming tree."
	
	para "Its aromatic bark"
	line "beckons #mon."
	done

CelebiScript:
	end

LittleGiddingText:
	text "You can never"
	line "climb the same"
	cont "tree twice,"
	
	para "for it's not the"
	line "same tree"
	para "and you're not"
	line "the same person."

	done
