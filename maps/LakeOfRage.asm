LakeOfRage_MapScriptHeader:
	def_scene_scripts


	def_callbacks
	callback MAPCALLBACK_NEWMAP, LakeOfRageFlyPoint
	callback MAPCALLBACK_TILES, LakeOfRageTreeCut


	def_warp_events
	warp_event  7,  3, LAKE_OF_RAGE_HIDDEN_POWER_HOUSE, 1 ; pryce's cabin
	warp_event 27, 31, LAKE_OF_RAGE_MAGIKARP_HOUSE, 1
	warp_event  6, 14, HIDDEN_TREE_GROTTO, 1

	def_coord_events
	coord_event 16, 18, 0, LakeURSALUNAScript
	coord_event 18, 4, 1, LakeRivalScript

	def_bg_events
	bg_event 21, 27, BGEVENT_JUMPTEXT, LakeOfRageSignText
	bg_event  9,  4, BGEVENT_JUMPTEXT, LakeOfRageSignPryceText
	bg_event 35,  2, BGEVENT_ITEM + ULTRA_BALL, EVENT_LAKE_OF_RAGE_HIDDEN_RARE_CANDY
	bg_event 10, 13, BGEVENT_ITEM + MAX_POTION, EVENT_LAKE_OF_RAGE_HIDDEN_MAX_POTION
	bg_event 11, 28, BGEVENT_ITEM + FULL_RESTORE, EVENT_LAKE_OF_RAGE_HIDDEN_FULL_RESTORE
	bg_event  6, 13, BGEVENT_JUMPSTD, treegrotto, HIDDENGROTTO_LAKE_OF_RAGE
	bg_event  7, 13, BGEVENT_JUMPSTD, treegrotto, HIDDENGROTTO_LAKE_OF_RAGE

	def_object_events
	object_event 17, 4, SPRITE_PRYCE, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT,0, LakePryceScript, -1 ;
	object_event 13, 6, SPRITE_KURT, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, LakeKurtScript, EVENT_LAKE_KURT
	object_event 24, 5, SPRITE_RIVAL, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_LAKE_RIVAL
;URSALUNA
	object_event   16,  13, SPRITE_MON_ICON, SPRITEMOVEDATA_POKEMON, 0, URSALUNA, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_LAKE_HURSALUNA
	object_event   16,  20, SPRITE_MON_ICON, SPRITEMOVEDATA_POKEMON, 0, URSALUNA, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, UrsalunaBMScript, EVENT_LAKE_URSALUNA_POSTGAME
;trainers
	object_event  	4,  4, SPRITE_SCIENTIST, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, WesleyScript, -1
	pokemon_event 	3,  4, GIRAFARIG, -1, -1, PAL_NPC_BROWN, WesleyMeowthText, -1
	object_event  	5, 22, SPRITE_SIGHTSEER_M, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, 0, OBJECTTYPE_GENERICTRAINER, 1, GenericTrainerSightseerMBlaise, -1
	object_event  	3, 14, SPRITE_SIGHTSEER_M, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, 0, OBJECTTYPE_GENERICTRAINER, 1, GenericTrainerSightseerMGareth, -1
	object_event  	23, 29, SPRITE_PICNICKER, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, 0, OBJECTTYPE_GENERICTRAINER, 1, GenericTrainerSightseerFKamila, -1
	object_event 	28, 26, SPRITE_PICNICKER, SPRITEMOVEDATA_SPINRANDOM_FAST, 0, 0, -1, -1, 0, OBJECTTYPE_GENERICTRAINER, 1, GenericTrainerSightseerFNoelle, -1
	object_event  	18, 30,  SPRITE_POKEMANIAC, SPRITEMOVEDATA_STANDING_LEFT, 1, 1, -1, -1, 0, OBJECTTYPE_GENERICTRAINER, 1, GenericTrainerPokemaniacCalvin, -1
	object_event 	33, 22,  SPRITE_POKEMANIAC, SPRITEMOVEDATA_STANDING_LEFT, 1, 1, -1, -1, 0, OBJECTTYPE_GENERICTRAINER, 2, GenericTrainerPokemaniacShane, -1
	object_event 	2, 30, SPRITE_KIMONO_GIRL, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, LakeOfRageKimonoGirlScript, EVENT_SET_DVS_6
	object_event 	7, 27, SPRITE_SCIENTIST, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_COMMAND, jumptextfaceplayer, LakeOfRageScientistText, -1
;itemballs
	itemball_event  7,  10, ELIXIR, 1, EVENT_LAKE_OF_RAGE_ELIXIR
	itemball_event 38,  14, ULTRA_BALL, 1, EVENT_LAKE_OF_RAGE_MAX_REVIVE
	tmhmball_event 31, 3, TM_WILD_CHARGE, EVENT_GOT_TM_WILD_CHARGE
	fruittree_event 32, 10, FRUITTREE_LAKE_OF_RAGE, TOUGH_LEAVES, PAL_NPC_GREEN

	object_const_def
	const LAKEOFRAGE_PRYCE
	const LAKEOFRAGE_KURT
	const LAKEOFRAGE_RIVAL 
	const LAKEOFRAGE_URSALUNA
	const LAKEOFRAGE_URSALUNA_2

LakeOfRageFlyPoint:
	setflag ENGINE_FLYPOINT_LAKE_OF_RAGE
	endcallback

LakeOfRageTreeCut:
	checkevent EVENT_EXTENT_TREE
	iffalse .Done ; needs to block if we are not cut the tree 
	changeblock 4, 30, $65
.Done:
	endcallback

LakeURSALUNAScript:
	appear LAKEOFRAGE_URSALUNA
	turnobject PLAYER, UP
	earthquake 30
	applymovement LAKEOFRAGE_URSALUNA, LakeURSALUNAApproachesMovement
	earthquake 20
	cry URSARING
	pause 20
	showemote PLAYER, EMOTE_SHOCK, 20
	pause 20
	applymovement LAKEOFRAGE_URSALUNA, LakeURSALUNAApproachesMovement2
	earthquake 20	
	loadvar VAR_BATTLETYPE, BATTLETYPE_TRAP
	loadwildmon URSALUNA, OTHER_FORM, 45
	startbattle
	disappear LAKEOFRAGE_URSALUNA
	reloadmapafterbattle
	setevent EVENT_LAKE_HURSALUNA
	setscene $1
	end
	
LakeURSALUNAApproachesMovement:
	fix_facing
	fast_jump_step_down
	step_end

LakeURSALUNAApproachesMovement2:
	fix_facing
	fast_jump_step_down
	step_end

LakeOfRageSignText:
	text "Silph Springs"
	
	para "Formerly known as"
	line "Lake of Rage"
	done

LakeOfRageSignPryceText:
	text "Pryce's Cabin"
	done

LakeRivalScript:
	blackoutmod LAKE_OF_RAGE
    showemote EMOTE_SHOCK, PLAYER, 15

    special Special_FadeOutMusic
    pause 15
	turnobject PLAYER, RIGHT
	turnobject LAKEOFRAGE_PRYCE, RIGHT
    appear LAKEOFRAGE_RIVAL
 	applymovement LAKEOFRAGE_RIVAL, LakeRivalToPlayer
	showtext LakeRivalText1
	appear LAKEOFRAGE_KURT
 	applymovement LAKEOFRAGE_KURT, LakeKurtToPlayer
	playmusic MUSIC_RIVAL_ENCOUNTER
	opentext
	writetext LakeKurtText1
	waitbutton
	turnobject LAKEOFRAGE_RIVAL, DOWN
	writetext LakeRivalText2
	waitbutton
	writetext LakeRivalText2_2
	waitbutton
	writetext LakeRivalText2_3
	waitbutton
	turnobject LAKEOFRAGE_RIVAL, LEFT
	showemote EMOTE_BOLT, LAKEOFRAGE_RIVAL, 30
    scall LakeRivalBattleScript 
    applymovement LAKEOFRAGE_RIVAL, LakeRivalWalksAway
    setscene $2
    setevent EVENT_FOUGHT_LAKE_RIVAL
	disappear LAKEOFRAGE_RIVAL
    waitsfx
    playmapmusic
	turnobject PLAYER, LEFT
	applyonemovement LAKEOFRAGE_KURT, step_right
	applyonemovement LAKEOFRAGE_KURT, step_up
	turnobject LAKEOFRAGE_KURT, LEFT
	turnobject LAKEOFRAGE_PRYCE, RIGHT
	showemote EMOTE_QUESTION, LAKEOFRAGE_KURT, 30
	opentext
	writetext LakeKurtAfterRivalText
	waitbutton
	writetext LakePryceAfterRivalText
	waitbutton
	writetext LakeKurtAfterRivalText_2
	waitbutton
;	writetext LakeShrineQuestion
;	yesorno
;	iffalse_jumptext LakeNoText
;	waitbutton
	writetext LakePryceAfterRivalText_2
	waitbutton
	closetext
	special Special_CelebiShrineEvent
	special FadeOutPalettes
	special HealParty
	waitsfx
	blackoutmod TRANQUIL_TARN
	warp TRANQUIL_TARN, 12, 4
	end

LakeRivalBattleScript:
    playmusic MUSIC_RIVAL_ENCOUNTER
	setevent EVENT_LAKE_KURT
    setevent EVENT_LAKE_RIVAL
    checkevent EVENT_GOT_OSHAWOTT
    iftrue .Oshawott
    checkevent EVENT_GOT_ROWLET
    iftrue .Rowlet
    winlosstext LakeRivalWinText, 0
    setlasttalked LAKEOFRAGE_RIVAL
	; START 
	readdifficultymode
	ifequal DIFFICULTY_EASY, .easy12
	ifequal DIFFICULTY_HARD, .hard12
	loadtrainer RIVAL1, RIVAL1_12_NORMAL
	sjump .startbattle12
.easy12:
	loadtrainer RIVAL1, RIVAL1_12_EASY
	sjump .startbattle12
.hard12:
	loadtrainer RIVAL1, RIVAL1_12_HARD
.startbattle12:	
	; END
    startbattle
    dontrestartmapmusic
    reloadmapafterbattle
    sjump .FinishRivalBattle

.Oshawott:
    winlosstext LakeRivalWinText, 0
    setlasttalked LAKEOFRAGE_RIVAL
	; START 
	readdifficultymode
	ifequal DIFFICULTY_EASY, .easy10
	ifequal DIFFICULTY_HARD, .hard10
	loadtrainer RIVAL1, RIVAL1_10_NORMAL
	sjump .startbattle10
.easy10:
	loadtrainer RIVAL1, RIVAL1_10_EASY
	sjump .startbattle10
.hard10:
	loadtrainer RIVAL1, RIVAL1_10_HARD
.startbattle10:	
	; END
    startbattle
    dontrestartmapmusic
    reloadmapafterbattle
    sjump .FinishRivalBattle

.Rowlet:
    winlosstext LakeRivalWinText, 0
    setlasttalked LAKEOFRAGE_RIVAL
	; START 
	readdifficultymode
	ifequal DIFFICULTY_EASY, .easy11
	ifequal DIFFICULTY_HARD, .hard11
	loadtrainer RIVAL1, RIVAL1_11_NORMAL
	sjump .startbattle11
.easy11:
	loadtrainer RIVAL1, RIVAL1_11_EASY
	sjump .startbattle11
.hard11:
	loadtrainer RIVAL1, RIVAL1_11_HARD
.startbattle11:	
	; END
    startbattle
    dontrestartmapmusic
    reloadmapafterbattle
    sjump .FinishRivalBattle

.FinishRivalBattle:
    special DeleteSavedMusic
    playmusic MUSIC_RIVAL_AFTER
    jumptext LakeRivalAfterText

LakeRivalText1:
	text_high
    text " <RIVAL>: "
	next
	text_start
	text "What're you"
	line "doing here?"
	done
	
LakeKurtText1:
	text_high
    text " Kurt: "
	next
	text_start
	text "Here to destroy"
	line "something else?"
	done

LakeRivalText2:
	text_high
    text " <RIVAL>: "
	next
	text_start
	text "No, just getting"
	line "to work on my"
	cont "distiller."
	
	para "I had to leave"
	line "Olivine. I could"
	para "not bear to see"
	line "what Silph was"
	cont "doing with my"
	cont "invention."
	
	para "The Slowking,"
	line "the coastline,"
	cont "because of me!"
	done

LakeRivalText2_2: 
	text_high
    text " Kurt: "
	next
	text_start
	text "Aha! So, you see"
	line "new technologies"
	cont "upset the order!"
	
	para "You ought to"
	line "head home."
	
	para "It's where you"
	line "belong."
	done

LakeRivalText2_3:
	text_high
    text " <RIVAL>: "
	next
	text_start
	text "You're the one"
	line "who is upsetting"
	cont "balance!"
	
	para "Your adherence to"
	line "tradition is like"
	
	para "an infestation of"
	line "Pineco, unaware"
	
	para "that they destroy"
	line "their habitat."
	
;	para "We are part of"
;	line "nature. Our niche"
;	para "is to be reflect-"
;	line "ive stewards."
	
	para "I'm much stronger"
	line "without you!"
	done

LakeRivalWinText:
	text "I'm done living in"
	line "your shadow."
	done

LakeRivalAfterText:
	text_high
    text " <RIVAL>: "
	next
	text_start
	text "You're only gett-"
	line "ing weaker, like"
	
	para "that shrine that"
	line "falls to ruins"
	cont "every 20 years."
	cont "Unlike you"
	
	para "using tradition"
	line "as a righteous"
	cont "shield to soothe"
	cont "your insecurity,"

	para "or Silph hiding"
	line "behind fake"
	cont "altruism in the"
	cont "pursuit of power,"
	
	para "I see clearly how"
	line "it all connects."

	para "I walked away."
	
	para "<PLAYER>,"
	line "what will you do?"
	done

LakeKurtAfterRivalText:
	text_high
    text " Kurt: "
	next
	text_start

	text "Is what he said"
	line "true? Isn't trad-"
	cont "ition repeating"
	cont "the past?"
	done

LakePryceAfterRivalText:
	text_high
    text " Pryce: "
	next
	text_start	
	
	text "Nature goes in"
	line "cycles. The Lake,"
	cont "for instance."
	
	para "It was once a"
	line "tarn, an icy pond"
	cont "under a glacier."

	para "Ahead of me, a"
	line "chasm dug by the"
	cont "glacier long ago."
	
	para "Until a Gyarados"
	line "rampage reshaped"
	cont "the area."
	
	para "Surely the years"
	line "after weren't easy"
	
	para "as people sought"
	line "balance with the"
	cont "new system."
	
	para "Now, Silph has"
	line "drained the Lake."

	para "Ironically, the"
	line "future they made"
	cont "reveals the past"
	cont "in the mud."

	para "A long-buried"
	line "temple is now"
	cont "accessible."

	para "So it's up to the"
	line "Mahogany Gym to"
	para "find a new"
	line "balance here."
	
	para "That's our role"
	line "as stewards - "
	
	para "give the future"
	line "something worth"
	cont "returning to."
	done

LakeKurtAfterRivalText_2:  
	text_high
    text " Kurt: "
	next
	text_start

	text "Hm. But! I think"
	line "I can still save"
	cont "Johto from those"
	cont "modernizing"
	cont "influences."
	
	para "Please, Pryce."
	line "You said you'd"
	cont "pray."
	done
	
LakePryceAfterRivalText_2:
	text_high
    text " Pryce: "
	next
	text_start
	
	text "Very well. It's"
	line "been so long!"
	
	para "How does it go?"
	
	para "The flow of time"
	line "shapes us,"
	
	para "As a downpour or"
	line "a sprinkle,"
	
	para "Don't panic,"
	line "have prudence,"

	para "So you can choose"
	line "your wrinkles."
	done
	
LakeRivalToPlayer:
	step_left
	step_left
	step_left
	step_up
	step_left
	step_left
	step_end

LakeKurtToPlayer:
	step_right
	step_right
	step_right
	step_right
	step_right
	step_up
	step_end

LakeRivalWalksAway:
	step_right
	step_right
	step_down
	step_right
	step_right	
	step_right
	step_end


LakePryceScript: 
	faceplayer
	opentext
	writetext LakeShrineQuestion
	yesorno
	iffalse_jumptext LakeNoText
	showtext LakePrayerText
	special Special_CelebiShrineEvent
	special FadeOutPalettes
	waitsfx
	blackoutmod TRANQUIL_TARN
	warp TRANQUIL_TARN, 12, 4
	end

LakePryceReactsText:
	text "You and <RIVAL>"
	line "have different"
	para "ideas of what the"
	line "future should be."
	
	para "I wish that it'd"
	line "been possible to"
	cont "fold him in."
	
	para "He was chosen by"
	line "Celebi too, Kurt."
	done

LakeShrineQuestion:
	text_high
    text " Pryce: "
	next
	text_start
	text "<PLAYER>,"
	line "would you like to"
	cont "pray to Celebi"
	cont "with me?"
	done

LakeNoText:
	text "Some other time."
	done

LakePrayerText:
	text "The flow of time"
	line "shapes us,"
	
	para "As a downpour or"
	line "a sprinkle,"
	
	para "Don't panic,"
	line "have prudence,"

	para "So you can choose"
	line "your wrinkles."
	done

WesleyScript:
	checkevent EVENT_GOT_TM01_DYNAMICPUNCH
	iftrue_jumptextfaceplayer WesleyDynamicPunchText
	faceplayer
	opentext
	writetext MeetWesleyText
	promptbutton
	writetext WesleyGivesGiftText
	promptbutton
	verbosegivetmhm TM_DYNAMICPUNCH ; 
	iffalse_endtext
	setevent EVENT_GOT_TM01_DYNAMICPUNCH
	jumpopenedtext WesleyDynamicPunchText


MeetWesleyText:
	text "I am Wesley."

	para "Wednesday is the"
	line "exact middle of"
	cont "the week."
	
	para "A day for the"
	line "uncertainties of"
	cont "the universe to"
	
	para "collapse into one"
	line "of two states."
	done

WesleyGivesGiftText:
	text "That's why I love"
	line "this technique."
	
	para "Dynamicpunch: it"
	line "will hit or miss,"
	
	para "but you won't"
	line "know which until"
	cont "you use it!"
	
	para "Exactly like the"
	line "famous experiment"
	cont "with the Meowth-"
	
	para "Oh, never mind."
	done

WesleyDynamicPunchText:
	text "That move has a"
	line "lot of momentum"
	
	para "but the position"
	line "is unknown."
	done

WesleyMeowthText:
	text "Girafarig:"
	line "Rafar!"
	done

GenericTrainerSightseerFKamila:
	generictrainer SIGHTSEERF, KAMILA, EVENT_BEAT_SIGHTSEERF_KAMILA, .SeenText1, .BeatenText1

	text "Baked Alaska is"
	line "my favorite"
	cont "camping food."
	done

.BeatenText1:
	text "My #mon keep"
	line "my food cold"
	cont "or warm it up."
	
	para "So I can carry"
	line "whatever I like!"	
	done

.SeenText1:
	text "Want to know my"
	line "secret to carry-"
	cont "ing less gear?"
	done

GenericTrainerSightseerFNoelle:
	generictrainer SIGHTSEERF, NOELLE, EVENT_BEAT_SIGHTSEERF_NOELLE, .SeenText2, .BeatenText2

	text "Do you know the"
	line "compass arrows?"
	
	para "Never"
	line "Enter"
	cont "Spinarak"
	cont "Webs!"
	done	

.BeatenText2:
	text "You can find your"
	line "own way!"
	done

.SeenText2:
	text "Do you have a"
	line "map?"
	done
	
GenericTrainerSightseerMBlaise:
	generictrainer SIGHTSEERM, BLAISE, EVENT_BEAT_SIGHTSEERM_BLAISE, .SeenText3, .BeatenText3

	text "Make sure you've"
	line "got Ursaring"
	cont "spray."
	done
	
.BeatenText3:
	text "You've got some"
	line "power!"
	done

.SeenText3:
	text "It's so nice to"
	line "unplug with a big"
	cont "hike."
	done

GenericTrainerSightseerMGareth:
	generictrainer SIGHTSEERM, GARETH, EVENT_BEAT_SIGHTSEERM_GARETH, .SeenText4, .BeatenText4

	text "You never know"
	line "what's hidden"
	cont "around you!"
	done

.BeatenText4:
	text "You never know"
	line "what's hidden"
	cont "around you."
	done

.SeenText4:
	text "This quarry is"
	line "even wilder than"
	cont "I expected!"
	done

GenericTrainerPokemaniacCalvin:
	generictrainer POKEMANIAC, CALVIN, EVENT_BEAT_POKEMANIAC_CALVIN, .SeenText5, .BeatenText5

	text "The lake is so"
	line "tranquil, without"
	cont "Gyarados."
	done

.BeatenText5:
	text "I wonder how the"
	line "draining of the"
	cont "Lake will be"
	cont "remembered."
	done

.SeenText5:
	text "Before Silph, the"
	line "Lake had Gyarados"
	para "but there are"
	line "still so many"
	cont "strong #mon!"
	done


GenericTrainerPokemaniacShane:
	generictrainer POKEMANIAC, SHANE, EVENT_BEAT_POKEMANIAC_SHANE, .SeenText6, .BeatenText6

	text "The muddy bottom"
	line "of the lake is"
	cont "perfect for bugs!"
	done

.BeatenText6:
	text "The lakebed is a"
	line "perfect niche for"
	cont "Yanmega!"
	done

.SeenText6:
	text "Have you seen any"
	line "Yanma evolution?"
	done


LakeOfRageScientistText:
	text "The best time to"
	line "plant a tree was"
	cont "20 years ago."
	
	para "The next best is"
	line "right now."
	
	para "Just think, all"
	line "of these trees"
	para "were tiny little"
	line "saplings just a"
	cont "generation ago!"
	done


LakeOfRageKimonoGirlScript:
	faceplayer
	opentext
	checkevent EVENT_SET_DVS_6
	iftrue_jumptext LakeOfRageGreatnessLiesWithinText
	writetext LakeOfRageWhatPotentialText
	promptbutton
	farscall KimonoHiddenPowerScript
	iffalse_jumptext LakeOfRageDV_Setting_CancelText
	ifequal 1, .Egg
	setevent EVENT_SET_DVS_6
	writetext DVChangeConfirmedText_LakeOfRage
	waitbutton
	closetext
	end

.Egg:
	jumptext LakeOfRageDV_Setting_EggText

DVChangeConfirmedText_LakeOfRage:
	text "The transformation"
	line "is complete!"
	
	para "Your #mon has"
	line "unlocked its true"
	cont "potential!"
	done

LakeOfRageDV_Setting_CancelText:
	text "Greatness lies"
	line "within - if you"
	para "have the courage"
	line "to show it!"
	done

LakeOfRageGreatnessLiesWithinText:
	text "Greatness lies"
	line "within!"
	done

LakeOfRageDV_Setting_EggText:
	text "That's only an"
	line "egg! Give it time"
	cont "to grow."
	done


LakeOfRageWhatPotentialText:
	text "So the legends"
	line "were true."
	
	para "Another temple"
	line "did exist."
	
	para "You never know"
	line "what you may find"
	para "when you dig in"
	line "the muck."
	
	para "#mon can do"
	line "the same - each"
	para "one contains"
	line "multitudes."
	
	para "Which #mon's"
	line "potential would"
	cont "you like to"
	cont "express?"
	done

LakeKurtScript:
	faceplayer
	opentext
	writetext LakeKurtText2
	waitbutton
	closetext
	end
	
LakeKurtText2:
	text "Let's ask Pryce"
	line "to pray to Celebi"
	cont "here at the lake."
	
	para "We can go back to"
	line "stop Andrea and"
	cont "Vesper's mine!"
	done
	
UrsalunaBMScript:
	earthquake 20
	cry URSARING
	pause 20
	loadvar VAR_BATTLETYPE, BATTLETYPE_TRAP
	loadwildmon URSALUNA, OTHER_FORM, 45
	startbattle
	disappear LAKEOFRAGE_URSALUNA_2
	reloadmapafterbattle
	setevent EVENT_LAKE_URSALUNA_POSTGAME
	end
