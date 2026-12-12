OlivineGym_MapScriptHeader:
	def_scene_scripts

	def_callbacks

	def_warp_events
	warp_event  4, 15, OLIVINE_CITY, 2
	warp_event  5, 15, OLIVINE_CITY, 2

	def_coord_events

	def_bg_events


	def_object_events
	pokemon_event  4, 3, STEELIX, -1, -1, PAL_NPC_RED, JasmineSteelixText, EVENT_JASMINE_GYM
	object_event  5,  3, SPRITE_JASMINE, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, OlivineGymJasmineScript, EVENT_JASMINE_GYM ; NOT HERE UNTIL AFTER BEATING JASMINE 
	object_event  4,  13, SPRITE_PRYCE, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, PryceScriptOlivine, EVENT_BEAT_CHUCK 

JasmineSteelixText:
	text "ShinyHulud:"
	line "Eelix!"
	done

PryceScriptOlivine:
    faceplayer
    opentext
    writetext PryceTextOlivine
	waitbutton
    closetext
    end

PryceTextOlivine:
    text "Pryce: <PLAYER>!"
    line "Good to see you."
	
	para "I came here to"
	line "confront Jasmine"
	para "about the Desal"
	line "Plant wrecking"
	para "livelihoods, but"
	line "she won't leave"
	cont "the lighthouse."
    done


OlivineGymJasmineScript:
	faceplayer
	opentext
	checkevent EVENT_BEAT_JASMINE
	iftrue .FightDone
	writetext Jasmine_SteelTypeIntro
	waitbutton
	closetext
	winlosstext Jasmine_BetterTrainer, 0
	; START 
	readdifficultymode
	ifequal DIFFICULTY_EASY, .easy
	ifequal DIFFICULTY_HARD, .hard
	loadtrainer JASMINE, JASMINE_NORMAL
	sjump .startbattle
.easy:
	loadtrainer JASMINE, JASMINE_EASY
	sjump .startbattle
.hard:
	loadtrainer JASMINE, JASMINE_HARD
.startbattle:	
	; END
	startbattle
	reloadmapafterbattle
	setevent EVENT_BEAT_JASMINE
	opentext
	badgepic MINERALBADGE
	writetext Text_ReceivedMineralBadge
	playsound SFX_GET_BADGE
	waitsfx
	setflag ENGINE_MINERALBADGE
	closebadgepic
.FightDone:
	checkevent EVENT_GOT_TM23_IRON_TAIL
	iftrue_jumpopenedtext Jasmine_GoodLuck
	writetext Jasmine_BadgeSpeech
	promptbutton
	verbosegivetmhm TM_IRON_TAIL
	setevent EVENT_GOT_TM23_IRON_TAIL
	jumpthisopenedtext

	text "Olivine will find"
	line "a way to persist."
	
	para "Though we were"
	line "corroded, we will"
	cont "polish ourselves"
	cont "and shine bright."	
	done

Jasmine_GoodLuck:
	text "Olivine will find"
	line "a way to persist."
	
	para "Though we were"
	line "corroded, we will"
	cont "polish ourselves"
	cont "and shine bright."	
	done


Jasmine_SteelTypeIntro:
	text "Thank you for"
	line "your help."

	para "I thought that I"
	line "was being kind,"
	
	para "but in being too"
	line "permissive, I"
	
	para "was derelict in"
	line "my duties as a"
	cont "Gym Leader."
	
	para "So: let me see"
	line "how you battle!"

	done

Jasmine_BetterTrainer:
	text "Excellent battle,"
	line "finding weakness"
	cont "in my style."
	done

Text_ReceivedMineralBadge:
	text "<PLAYER> received"
	line "the Mineral Badge."
	done

Jasmine_BadgeSpeech:
	text "Please take this"
	line "TM. It's a way of"
	para "lowering your"
	line "enemy's defenses,"
	para "in case you lack"
	line "a certain charm."
	done
