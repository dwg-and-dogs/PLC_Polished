DebugRoom_MapScriptHeader: 
	def_scene_scripts


	def_callbacks


	def_warp_events
	warp_event  9, 0, AZALEA_TOWN, 5
	warp_event  1, 8, UNION_CAVE_1F, 1


	def_coord_events


	def_bg_events
	bg_event  5,  2, BGEVENT_READ, DebugCPU2


	def_object_events
	object_event  4,  3, SPRITE_ENGINEER, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_RED,  OBJECTTYPE_SCRIPT, 0, dwgDebugScript, -1 
	object_event  2,  3, SPRITE_TAMER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE,  OBJECTTYPE_SCRIPT, 0, Breeder1Script, -1 ; GIVE SUPERTEAM CHECK 
	object_event  7,  8, SPRITE_BREEDER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_PURPLE,  OBJECTTYPE_SCRIPT, 0, Breeder2Script, -1 ; GIVES VARIANTS CHECK 
	object_event  4,  8, SPRITE_BREEDER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN,  OBJECTTYPE_SCRIPT, 0, Breeder5Script, -1 ; GIVES ALL CHECK 
	object_event  6,  4, SPRITE_BREEDER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_PURPLE,  OBJECTTYPE_SCRIPT, 0, Breeder6Script, -1 ; wonder gift CHECK
	object_event  1,  3, SPRITE_CLERK, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BROWN,  OBJECTTYPE_SCRIPT, 0, ItemVendorScript, -1 ; gives all items and TMs 
	object_event  0,  3, SPRITE_CLERK, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BROWN,  OBJECTTYPE_SCRIPT, 0, BreederTypeScript, -1 ; asks if you want fire, water, ... then gives you a first stage

	object_event  0,  8, SPRITE_BOBESH, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0,  OBJECTTYPE_SCRIPT, 0, StadiumWarperScript, -1 ; asks if you want fire, water, ... then gives you a first stage


	
	object_const_def
	const DEBUG_DWG

Breeder6Script: ; 
	faceplayer
	opentext
	writetext RandomPokemonQuestionText
	yesorno
	iffalse_jumpopenedtext BreederSayNoText
	special Special_DebugRandomMon
	iffalse_jumpopenedtext DebugRoomFullText
	jumpopenedtext BreederText

RandomPokemonQuestionText:
	text "Want a random"
	line "POKéMON?"
	done

ItemVendorScript:
	faceplayer
	opentext
	writetext VendorQuestionAllText
	waitbutton
	writethistext
		text "All TM+HM?"
		done
	yesorno
	iffalse .PokeBall
for x, NUM_TMS + NUM_HMS ; works 
if x != HM_WHIRLPOOL && x != HM_CUT
	givetmhm x
endc
endr
.PokeBall: 
	writethistext
		text "All #balls?"
		done
	yesorno
	iffalse .Medicines
	; all items 
for x, POKE_BALL, CHERISH_BALL + 1
if x != PARK_BALL && x != SAFARI_BALL && x != MASTER_BALL
	giveitem x, 99
endc
endr
.Medicines:
	writethistext
		text "Meds, Vitamins,"
		line "Exp Share?"
		done
	yesorno
	iffalse .PokemonUpgrades
	giveitem FULL_RESTORE, 99
	giveitem MAX_REVIVE, 99
	giveitem PP_MAX, 99 
	giveitem MAX_ELIXIR, 99
	verbosegiveitem MACHO_BRACE, 1
	verbosegiveitem EXP_SHARE, 1
for x, HP_UP, ZINC + 1
	giveitem x, 99
endr
.PokemonUpgrades:
	writethistext
		text "Ability upgrades"
		line "and evo stones?"
		done
	yesorno
	iffalse .BattleItems
	giveitem ABILITYPATCH, 99
	giveitem METAL_COAT
	giveitem KINGS_ROCK
	giveitem HARD_STONE
for x, ABILITY_CAP, ICE_STONE + 1
	giveitem x, 99
endr
for x, DRAGON_SCALE, ODD_SOUVENIR + 1
	giveitem x, 99
endr
.BattleItems:
	writethistext
		text "Battle items?"
		done
	yesorno
	iffalse .KeyItems
	giveitem CHOICE_BAND, 99
	giveitem CHOICE_SPECS, 99
	giveitem CHOICE_SCARF, 99
	giveitem FLAME_ORB, 99
	giveitem TOXIC_ORB, 99
	giveitem LEFTOVERS, 99
for x, SILK_SCARF, THICK_CLUB + 1
	giveitem x, 99
endr
.KeyItems:
	writethistext
		text "Key items?"
		done
	yesorno
	iffalse .Apricorns
	givekeyitem BICYCLE
	givekeyitem OLD_ROD	
	givekeyitem SUPER_ROD	
	givekeyitem GOOD_ROD	
	givekeyitem COIN_CASE
	givekeyitem ITEMFINDER
	givekeyitem SHINY_CHARM
	givekeyitem EXP_SHARE_K
.Apricorns:
	writethistext
		text "All apricorns?"
		done
	yesorno
	iffalse .Done
	; all apricorns 
	giveapricorn FIXED_CHARGE, 99
	giveapricorn SHORE_FOAM, 99
	giveapricorn RADIANT_OPAL, 99
	giveapricorn HOLLOW_ROCK, 99
	giveapricorn TOUGH_LEAVES, 99
	giveapricorn PNK_APRICORN, 99
	giveapricorn WHT_APRICORN, 99
	giveapricorn DRACOMOULT, 99
	waitbutton
.Done:
	writethistext
		text "Enjoy!"
		done
	waitbutton
	closetext
	end

VendorQuestionAllText:
	text "I can give you"
	line "any items!"
	done
	
VendorYesText:
	text "Here you go!"
	done


; Above MAX_LEVEL on purpose, to cruise through battles while testing.
; Mons over MAX_LEVEL gain no Exp. (same rule as the level cap).
DEF DEBUG_SUPERTEAM_LEVEL EQU 200

Breeder1Script:
	faceplayer
	opentext
	writetext Breeder1QuestionText
	yesorno
	iffalse_jumpopenedtext Breeder1SayNoText
	writetext Breeder1Text	
	; good party
	givepoke TYPHLOSION, HISUIAN_FORM, DEBUG_SUPERTEAM_LEVEL, LEFTOVERS
;	loadmem wPartyMon1Moves+0, FLAMETHROWER
;	loadmem wPartyMon1Moves+1, SHADOW_BALL
;	loadmem wPartyMon1Moves+2, EARTH_POWER
;	loadmem wPartyMon1Moves+3, EXPLOSION
	givepoke SAMUROTT, HISUIAN_FORM, DEBUG_SUPERTEAM_LEVEL, LEFTOVERS
;	loadmem wPartyMon2Moves+0, SURF
;	loadmem wPartyMon2Moves+1, CRUNCH
;	loadmem wPartyMon2Moves+2, STRENGTH
;	loadmem wPartyMon2Moves+3, WATERFALL
	givepoke DECIDUEYE, HISUIAN_FORM, DEBUG_SUPERTEAM_LEVEL, LEFTOVERS
	loadmem wPartyMon3Moves+0, TRIPLE_ARROWS
	loadmem wPartyMon3Moves+1, BULK_UP
	loadmem wPartyMon3Moves+2, STRENGTH
	loadmem wPartyMon3Moves+3, FLY
	givepoke KLEAVOR, NO_FORM, DEBUG_SUPERTEAM_LEVEL, LEFTOVERS
	loadmem wPartyMon4Moves+0, STONE_AXE
	loadmem wPartyMon4Moves+1, X_SCISSOR
	loadmem wPartyMon4Moves+2, AGILITY
	loadmem wPartyMon4Moves+3, SWORDS_DANCE
;	loadmem wPartyMon4EVs+0, 252
;	loadmem wPartyMon4EVs+1, 252
;	loadmem wPartyMon4EVs+2, 252
;	loadmem wPartyMon4EVs+3, 252
;	loadmem wPartyMon4EVs+4, 252
;	loadmem wPartyMon4EVs+5, 252
;	loadmem wPartyMon4DVs+0, $ff
;	loadmem wPartyMon4DVs+1, $ff
;	loadmem wPartyMon4DVs+2, $ff

	givepoke SUICUNE, NO_FORM, DEBUG_SUPERTEAM_LEVEL, LEFTOVERS  
;	loadmem wPartyMon5Moves+0, SURF
;	loadmem wPartyMon5Moves+1, PSYCHIC
;	loadmem wPartyMon5Moves+2, HURRICANE
;	loadmem wPartyMon5Moves+3, WHIRLPOOL
	givepoke HEATRAN, NO_FORM, DEBUG_SUPERTEAM_LEVEL, LEFTOVERS  
;	loadmem wPartyMon6Moves+0, FLASH_CANNON
;	loadmem wPartyMon6Moves+1, FLAMETHROWER
;	loadmem wPartyMon6Moves+2, FLASH
;	loadmem wPartyMon6Moves+3, ROCK_SMASH
	waitbutton
	closetext
	end

Breeder1QuestionText:
	text "Lv 200"
	line "superteam?"
	done

Breeder1Text:
	text "OK!"
	done

Breeder1SayNoText:
	text "No prob."
	done

dwgDebugScript:
	faceplayer
	opentext
	writetext DWGIntroText
	waitbutton
	writetext DWGQuestionText
	yesorno
	iffalse_jumpopenedtext DWGRefusedText
;	writetext DWGSeenText
; BUG
;	givepoke SUNFLORA, 50
;	loadmem wPartyMon1DVs+0, $ff
;	loadmem wPartyMon1DVs+1, $fe
;	loadmem wPartyMon1DVs+2, $fe
; DARK 
;	givepoke HAUNTER, 50
;	loadmem wPartyMon2DVs+0, $fe
;	loadmem wPartyMon2DVs+1, $ff
;	loadmem wPartyMon2DVs+2, $ff
; DRAGON 
;	givepoke LUXIO, 50
;	loadmem wPartyMon3DVs+0, $ff
;	loadmem wPartyMon3DVs+1, $ef
;	loadmem wPartyMon3DVs+2, $ff
; ELECTRIC
;	givepoke CLEFAIRY, 50
;	loadmem wPartyMon4DVs+0, $ff
;	loadmem wPartyMon4DVs+1, $ff
;	loadmem wPartyMon4DVs+2, $ef
; FIGHTING
;	givepoke STARAPTOR, 50
;	loadmem wPartyMon5DVs+0, $ff
;	loadmem wPartyMon5DVs+1, $ee
;	loadmem wPartyMon5DVs+2, $ee
; FIRE 
;	givepoke DRATINI, 50
;	loadmem wPartyMon6DVs+0, $ff
;	loadmem wPartyMon6DVs+1, $ee
;	loadmem wPartyMon6DVs+2, $ef

; FLYING
;	givepoke TOTODILE, 50
;	loadmem wPartyMon1DVs+0, $ff
;	loadmem wPartyMon1DVs+1, $fe
;	loadmem wPartyMon1DVs+2, $ee
; GHOST 
;	givepoke NINETALES, 50
;	loadmem wPartyMon2DVs+0, $ff
;	loadmem wPartyMon2DVs+1, $ef
;	loadmem wPartyMon2DVs+2, $fe
; GRASS 
;	givepoke TANGELA, 50
;	loadmem wPartyMon3DVs+0, $ff
;	loadmem wPartyMon3DVs+1, $ef
;	loadmem wPartyMon3DVs+2, $ef
; GROUND
;	givepoke WEEPINBELL, 50
;	loadmem wPartyMon4DVs+0, $ff
;	loadmem wPartyMon4DVs+1, $ff
;	loadmem wPartyMon4DVs+2, $ee
; ICE
;	givepoke GYARADOS, 50
;	loadmem wPartyMon5DVs+0, $ff
;	loadmem wPartyMon5DVs+1, $fe
;	loadmem wPartyMon5DVs+2, $ff
; POISON 
;	givepoke GRIMER, 50
;	loadmem wPartyMon6DVs+0, $ff
;	loadmem wPartyMon6DVs+1, $ef
;	loadmem wPartyMon6DVs+2, $ee
; PSYCHIC 
;	givepoke LUCARIO, 50
;	loadmem wPartyMon1DVs+0, $ff
;	loadmem wPartyMon1DVs+1, $ee
;	loadmem wPartyMon1DVs+2, $ff
; ROCK
;	givepoke ENTEI, 50
;	loadmem wPartyMon2DVs+0, $ff
;	loadmem wPartyMon2DVs+1, $ee
;	loadmem wPartyMon2DVs+2, $fe
; STEEL
;	givepoke FORRETRESS, 50
;	loadmem wPartyMon3DVs+0, $ff
;	loadmem wPartyMon3DVs+1, $ff
;	loadmem wPartyMon3DVs+2, $fe
; WATER 
;	givepoke NATU, 50
;	loadmem wPartyMon3DVs+0, $ff
;	loadmem wPartyMon3DVs+1, $fe
;	loadmem wPartyMon3DVs+2, $ef
	winlosstext DWGWinText, DWGLossText
	setlasttalked DEBUG_DWG
	loadtrainer ENGINEER, DWG
	loadvar VAR_BATTLETYPE, BATTLETYPE_CANLOSE
	startbattle
	reloadmap
	showtext DWGTextAfter1
	special HealPartyEvenForNuzlocke
;	clearevent EVENT_AZALEA_BLACKBELT_POSTGAME ; debug  
	end

DWGIntroText:
	text "I hope you're"
	line "enjoying the"
	cont "game!"
	
	para "There's a PC and"
	line "NPCs to give you"
	cont "whatever team"
	cont "you want."

	para "You can contact"
	line "me on Reddit,"
	cont "u/dwg6m9."

	para "Just a reminder,"
	line "you can change"
	para "difficulty at any"
	line "time by pressing"
	para "Left + B at the"
	line "title screen and"
	cont "continuing your"
	cont "save file,"
	
	para "and you can reset"
	line "the clock at any"
	para "time by pressing"
	line "Down + Select + B"
	cont "at title screen"
	cont "and continuing"
	cont "your save file."
	done

DWGQuestionText:
	text "I could use a"
	line "break from"
	cont "writing code."
	para "Want to battle?"
	done

DWGRefusedText:
	text "Back to work!"
	done

DWGWinText:
	text "Wow! Nice team!"
	done

DWGLossText:
	text "GG"
	done

DWGTextAfter1:
	text "Thanks for"
	line "playing!"
	done

DebugCPU2:
	opentext
	special PokemonCenterPC
	endtext
	end

Breeder2Script:
	faceplayer
	opentext
	writetext BreederQuestionText
	yesorno
	iffalse_jumpopenedtext BreederSayNoText
	special Special_DebugGiveAllVariants
	iffalse_jumpopenedtext DebugRoomFullText
	jumpopenedtext BreederText

Breeder5Script:
	faceplayer
	opentext
	writetext BreederQuestionAllText
	yesorno
	iffalse_jumpopenedtext BreederSayNoText
	special Special_DebugGiveAllSpecies
	iffalse_jumpopenedtext DebugRoomFullText
	jumpopenedtext BreederText

BreederQuestionText:
	text "All variants?"
	
	para "Game will pause"
	line "for about a min,"
	
	para "don't worry."
	done

BreederQuestionAllText:
	text "All species?"

	para "Fills up most"
	line "of your PC."
	
	para "Your game will"
	line "pause for about"
	cont "a minute, don't"
	cont "worry."
	done

BreederQuestionRandomText:
	text "Random level"
	line "5?"
	done

BreederSayNoText:
	text "Come back any"
	line "time!"
	done

BreederText:
	text "Here you go!"
	done


BreederTypeScript:
	faceplayer
	opentext
	special Special_DebugRandomTypeMon
	iffalse_jumpopenedtext DebugRoomFullText
	jumpopenedtext BreederSayNoText

DebugRoomFullText:
	text "Your party and"
	line "box are full!"
	done

NoThanksText:
	text "Maybe next time!"
	done


StadiumWarperScript: 
	opentext
	; all key items
	; useful items
	writethistext
		text "Play the Stadium?"
		line "You will want to"
		para "get the TMs from"
		line "the other NPC"
		cont "before you go."
		done
	yesorno
	iffalse_jumptext NoThanksText
;.GoToStadium:
	writethistext
		text "You can EV train"
		line "at the Stadium"
		cont "Prep Room."
		done
	waitbutton
	
	giveitem POKE_BALL, 99
	giveitem BIG_NUGGET, 99
	giveitem MACHO_BRACE, 1
	; decent party
	givepoke SAMUROTT, HISUIAN_FORM, 90, EXPERT_BELT
	givepoke DECIDUEYE, HISUIAN_FORM, 90, LEFTOVERS
	givepoke TYPHLOSION, HISUIAN_FORM, 90, CHOICE_SPECS
	givepoke KLEAVOR, NO_FORM, 90, CHOICE_BAND
	givepoke BASCULEGION, NO_FORM, 90, CHOICE_SCARF
	givepoke BLISSEY, NO_FORM, 90, LEFTOVERS

	closetext
;	setevent EVENT_REACHED_CREDITS_ONCE

	warp STADIUM_GROUNDS_FACILITY_PREP, 15, 15
	end