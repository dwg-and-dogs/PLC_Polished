KurtsHouse_MapScriptHeader:
	def_scene_scripts
	scene_script KurtsHouseIntroTrigger

	def_callbacks

	def_warp_events
	warp_event  3,  7, AZALEA_TOWN, 4
	warp_event  4,  7, AZALEA_TOWN, 4
	
	def_coord_events


	def_bg_events
	bg_event  6,  1, BGEVENT_JUMPSTD, radio2
;	bg_event  6,  1, BGEVENT_READ, DebugRadioScriptKurt;	
;	bg_event  6,  1, BGEVENT_READ, TimeShiftRadio	
	bg_event  8,  0, BGEVENT_JUMPTEXT, KurtsHouseOakPhotoText
	bg_event  9,  0, BGEVENT_JUMPTEXT, KurtsHouseOakPhotoText
	bg_event  5,  1, BGEVENT_READ, PokemonJournalProfWestwoodScript
;	bg_event  2,  1, BGEVENT_READ, PokemonJournalProfWestwoodScript
;	bg_event  3,  1, BGEVENT_READ, PokemonJournalProfWestwoodScript
	bg_event 14,  2, BGEVENT_READ, ApricornBenchScript
	bg_event  4,  1, BGEVENT_JUMPTEXT, KurtsHouseCelebiStatueText
	bg_event  3,  1, BGEVENT_READ, KurtsHouseLavaPuzzleScript ; TEMP: lava puzzle test

	def_object_events
	object_event    6,  3, SPRITE_KURT, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, KurtHouseScript, EVENT_KURTS_HOUSE_KURT_0 ;
	object_event  8,  4, SPRITE_BOOK_PAPER_POKEDEX, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, IlexExcelsiorV5Script, EVENT_KURTS_HOUSE_NOTEBOOK
	object_event  7,  3, SPRITE_BOOK_PAPER_POKEDEX, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, JournalBookScript, -1	
	pokemon_event  14,  4, NATU, -1, -1, PAL_NPC_GREEN, KurtsHouseShuckleText, EVENT_GOT_A_POKEMON


; kurt's books 
	object_event  0,  1, SPRITE_BOOK_PAPER_POKEDEX, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, KurtsJournal1Script, EVENT_KURTS_HOUSE_BOOK_1 ; INITIALLY SET  
	object_event  0,  2, SPRITE_BOOK_PAPER_POKEDEX, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, KurtsJournal2Script, EVENT_KURTS_HOUSE_BOOK_2 ; INITIALLY SET  
	object_event  0,  3, SPRITE_BOOK_PAPER_POKEDEX, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, KurtsJournal3Script, EVENT_KURTS_HOUSE_BOOK_3 ; INITIALLY SET  
	object_event  0,  4, SPRITE_BOOK_PAPER_POKEDEX, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, KurtsJournal4Script, EVENT_KURTS_HOUSE_BOOK_4 ; INITIALLY SET  
	object_event 12,  3, SPRITE_BOOK_PAPER_POKEDEX, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, KurtsJournal5Script, EVENT_KURTS_HOUSE_BOOK_5 ; INITIALLY SET  
	object_event 12,  4, SPRITE_BOOK_PAPER_POKEDEX, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, KurtsJournal6Script, EVENT_KURTS_HOUSE_BOOK_6 ; INITIALLY SET  	
	
	object_const_def
	const KURTSHOUSE_KURT
	const KURTSHOUSE_NOTEBOOK
	
KurtsHouseIntroTrigger:
	sdefer KurtsHouseScript1
	end
	
KurtsHouseScript1:
	playmusic MUSIC_PROF_OAK
	pause 30
	disappear KURTSHOUSE_NOTEBOOK
	setevent EVENT_KURTS_HOUSE_NOTEBOOK
	applymovement PLAYER, .kurts_house_player_moves_down
	applymovement KURTSHOUSE_KURT, .kurt_walks_to_you
	sjump KurtHouseEventScript

.kurts_house_player_moves_down:
	step_down
	turn_head_left
	step_end

.kurt_walks_to_you:
	step_up
	turn_head_right
	step_end

KurtHouseEventScript:
	opentext
	writetext KurtIntroText
	promptbutton
	verbosegivekeyitem KURTS_MAP
	verbosegivekeyitem APRICORN_BOX
	getstring GearName, $1
	callstd receiveitem
	setflag ENGINE_POKEGEAR
	setscene $1
	setevent EVENT_KURTS_HOUSE_KURT_0
	clearevent EVENT_PLAYERS_HOUSE_KURT_2
	promptbutton
	writetext MomPokegearText
	promptbutton
;	special Special_SetDayOfWeek
.InitialSetDSTFlag:
	writetext MomDSTText
	yesorno
	iffalse .NotDST
	special Special_InitialSetDSTFlag
	yesorno
	iffalse .InitialSetDSTFlag
	sjump .InitializedDSTFlag
.NotDST:
	special Special_InitialClearDSTFlag
	yesorno
	iffalse .InitialSetDSTFlag
.InitializedDSTFlag:
	writetext MomRunningShoesText
	yesorno
	iftrue .NoInstructions
	writetext MomInstructionsText
	promptbutton
.NoInstructions:
	promptbutton
	writetext KurtOutroText0
	promptbutton
	special SpecialNameRival
	turnobject KURTSHOUSE_KURT, RIGHT
	writetext KurtOutroText	
	waitbutton
	closetext
	applymovement KURTSHOUSE_KURT, .kurt_walks_back
	disappear KURTSHOUSE_KURT
	special RestartMapMusic
	end

.kurt_walks_back:
	step_down
	step_down
	step_left
	step_left
	step_down
	step_down
	step_down
	step_end

KurtIntroText: 
	text "Oh, <PLAYER>!"
	line "It's almost time."
	
	para "Before we go, I"
	line "want to give you"
	cont "some items."
	done


MomPokegearText:
	text "These gifts are"
	line "a new watch and"
	cont "a map of Johto."

	para "There's also an"
	line "Apricorn Box."
	
	para "You can use it at"
	line "any bench."
	
	para "Try making balls"
	line "from many things!"
	done

MomDSTText:
	text "Is it Daylight"
	line "Saving Time now?"
	done

GearName:
	db "Watch@"

MomRunningShoesText:
	text "By the way, do"
	line "you know how to"

	para "use your"
	line "Running Shoes?"
	done

MomInstructionsText:
	text "Just hold down the"
	line "B Button to run."
	done

KurtOutroText0:
	text "We're waiting on"
	line "the charcoal boy."
	
	para "What's his name"
	line "again?"
	done

KurtOutroText:
	text "The ceremony can"
	line "be confusing. You"
	para "can always check"
	line "this journal on"
	para "the table here to"
	line "remember what's"
	para "going on. It's the"
	line "green book. Check"
	cont "it before we go!"
	
	para "What's holding up"
	line "<RIVAL>? Go see."
	cont "I'll wait outside."
	done

KurtHouseScript:
	faceplayer
	opentext
	writetext WhereIsCharcoalFamily
	promptbutton
	closetext
	end

WhereIsCharcoalFamily:
	text "Where is the "
	line "charcoal family?"
	done
	
KurtsHouseShuckleText:
	text "Natu:"
	line "Atune!"
	done
	
PokemonJournalProfWestwoodScript:
	setflag ENGINE_READ_PROF_WESTWOOD_JOURNAL 
	jumpthistext

	text "Apricorn Journal"

	para "What else can"
	line "be used like"
	cont "Apricorns?"
	
	para "Maybe hollow"
	line "rocks like a"
	cont "geode could be"
	
	para "used to catch"
	line "rock types."
	
	para "Need to explore"
	line "Union Cave!"
	done

KurtsHouseOakPhotoText:
	text "It's Grandpa Kurt,"
	line "Dad, and a lively"
	cont "Cyndaquil."
	done

KurtsHouseCelebiStatueText:
	text "It's a statue of"
	line "Celebi."
	done


FillPokedex:
	ld a, 1
	ld hl, wPokedexSeen
	call .Fill
	ld hl, wPokedexCaught
.Fill:
	ld a, %11111111
	ld bc, 31 ; 001-248
	rst ByteFill
	ld [hl], %00111111 ; 249-254
	ret



ApricornBenchScript:
	opentext
	writetext CheckForApricornsText
	promptbutton
.ApricornBenchScript2:
	opentext
	checkevent EVENT_GAVE_KURT_RED_APRICORN
	iftrue .GiveLevelBall
	checkevent EVENT_GAVE_KURT_BLU_APRICORN
	iftrue .GiveLureBall
	checkevent EVENT_GAVE_KURT_YLW_APRICORN
	iftrue .GiveMoonBall
	checkevent EVENT_GAVE_KURT_GRN_APRICORN
	iftrue .GiveFriendBall
	checkevent EVENT_GAVE_KURT_WHT_APRICORN
	iftrue .GiveFastBall
	checkevent EVENT_GAVE_KURT_BLK_APRICORN
	iftrue .GiveHeavyBall
	checkevent EVENT_GAVE_KURT_PNK_APRICORN
	iftrue .GiveLoveBall
	callasm .CheckHaveAnyApricorns
	iftrue .AskApricorn
	jumpopenedtext KurtsHouseKurtThatsALetdownText

.CheckHaveAnyApricorns:
	xor a
	ld hl, wApricorns
	or [hl]
rept NUM_APRICORNS - 1
	inc hl
	or [hl]
endr
	ldh [hScriptVar], a
	ret

.AskApricorn:
	writetext KurtsHouseKurtAskYouHaveAnApricornText
	promptbutton
	special Special_SelectApricornForKurt
	iffalse_jumpopenedtext KurtsHouseKurtThatsALetdownText
	ifequal SHORE_FOAM, .Blu
	ifequal FIXED_CHARGE, .Ylw
	ifequal TOUGH_LEAVES, .Grn
	ifequal WHT_APRICORN, .Wht
	ifequal HOLLOW_ROCK, .Blk
	ifequal PNK_APRICORN, .Pnk
	setevent EVENT_GAVE_KURT_RED_APRICORN
	sjump .GaveKurtApricorns

.Blu:
	setevent EVENT_GAVE_KURT_BLU_APRICORN
	sjump .GaveKurtApricorns

.Ylw:
	setevent EVENT_GAVE_KURT_YLW_APRICORN
	sjump .GaveKurtApricorns

.Grn:
	setevent EVENT_GAVE_KURT_GRN_APRICORN
	sjump .GaveKurtApricorns

.Wht:
	setevent EVENT_GAVE_KURT_WHT_APRICORN
	sjump .GaveKurtApricorns

.Blk:
	setevent EVENT_GAVE_KURT_BLK_APRICORN
	sjump .GaveKurtApricorns

.Pnk:
	setevent EVENT_GAVE_KURT_PNK_APRICORN
.GaveKurtApricorns:
	writetext KurtsHouseKurtGetStartedText
	waitbutton
	closetext
	sjump .ApricornBenchScript2 ;Kurt1

.ThatTurnedOutGreat:
	jumpopenedtext KurtsHouseKurtTurnedOutGreatText

.GiveLevelBall:
	writetext KurtsHouseKurtJustFinishedYourBallText
	promptbutton
	verbosegiveitemvar JEZE_BALL, VAR_KURT_APRICORNS
	iffalse_endtext
	clearevent EVENT_GAVE_KURT_RED_APRICORN
	sjump .ThatTurnedOutGreat

.GiveLureBall:
	writetext KurtsHouseKurtJustFinishedYourBallText
	promptbutton
	verbosegiveitemvar BUB_BALL, VAR_KURT_APRICORNS
	iffalse_endtext
	clearevent EVENT_GAVE_KURT_BLU_APRICORN
	sjump .ThatTurnedOutGreat

.GiveMoonBall:
	writetext KurtsHouseKurtJustFinishedYourBallText
	promptbutton
	verbosegiveitemvar DECI_BALL, VAR_KURT_APRICORNS
	iffalse_endtext
	clearevent EVENT_GAVE_KURT_YLW_APRICORN
	sjump .ThatTurnedOutGreat

.GiveFriendBall:
	writetext KurtsHouseKurtJustFinishedYourBallText
	promptbutton
	verbosegiveitemvar HERB_BALL, VAR_KURT_APRICORNS
	iffalse_endtext
	clearevent EVENT_GAVE_KURT_GRN_APRICORN
	sjump .ThatTurnedOutGreat

.GiveFastBall:
	writetext KurtsHouseKurtJustFinishedYourBallText
	promptbutton
	verbosegiveitemvar FAST_BALL, VAR_KURT_APRICORNS
	iffalse_endtext
	clearevent EVENT_GAVE_KURT_WHT_APRICORN
	sjump .ThatTurnedOutGreat

.GiveHeavyBall:
	writetext KurtsHouseKurtJustFinishedYourBallText
	promptbutton
	verbosegiveitemvar GEODE, VAR_KURT_APRICORNS
	iffalse_endtext
	clearevent EVENT_GAVE_KURT_BLK_APRICORN
	sjump .ThatTurnedOutGreat

.GiveLoveBall:
	writetext KurtsHouseKurtJustFinishedYourBallText
	promptbutton
	verbosegiveitemvar LOVE_BALL, VAR_KURT_APRICORNS
	iffalse_endtext
	clearevent EVENT_GAVE_KURT_PNK_APRICORN
	sjump .ThatTurnedOutGreat

KurtsHouseKurtGetStartedText:
	text "Time to work on"
	line "this."
	done

KurtsHouseKurtJustFinishedYourBallText:
	text "All done!"
	done

KurtsHouseKurtTurnedOutGreatText:
	text "Looks like a"
	line "good one!"
	done
	
KurtsHouseKurtThatsALetdownText:
	text "Don't have any"
	line "materials!"
	done

KurtsHouseKurtAskYouHaveAnApricornText:
	text "Which one?"
	done

CheckForApricornsText:
	text "Any items"
	line "in the bag?"
	done

ShuckieName:
	rawchar "Shuckie@"

ShuckieOTName:
	rawchar "Kirk@"

ShuckieOTIDAndCaughtGender:
	bigdw KIRK_SHUCKIE_ID
	db MALE


IlexExcelsiorV5Script:
	opentext
	writetext WeirdTextKurtsHouse
	waitbutton
	closetext
	unowntypeface
	showtext IlexExcelsiorV5Text
	restoretypeface
	special MapCallbackSprites_LoadUsedSpritesGFX
	end

WeirdTextKurtsHouse:
	text "Hm? What's this"
	line "weird pamphlet?"
	
	para "It's scattered"
	line "all over."

	para "Trying to read..."
	done

IlexExcelsiorV5Text:
	text "Ilex Excelsior"
	
	para "If the tree rings"
	line "will you answer"
	
	para "Fifth Edition"

	para "We must save"
	line "union cave"
	done

FiddlerBookScript:
	opentext
	writetext FiddlerBookText
	waitbutton
	closetext
	end

FiddlerBookText:
	text "What's this book?"
	line "The cover has a"
	para "man on the roof"
	line "with a fiddle."
	done

KurtsJournal1Script:
	opentext
	writetext ItsKurtsJournal1Text
	yesorno
	iffalse_jumpopenedtext NoReadKurtText
	closetext
	italictypeface
	showtext KurtsJournal1Text ; calm coast , done  
	restoretypeface
	special MapCallbackSprites_LoadUsedSpritesGFX
	end	
	
ItsKurtsJournal1Text:
	text "Kurt's Journal,"
	line "marked number 1."
	
	para "Read it?"
	done

NoReadKurtText:
	text "Put it down."
	done

KurtsJournal1Text: 
	text "So this is how"
	line "Route 34 looked"
	cont "160 years ago."

	para "Your father helped"
	line "at the Day Care"
	cont "when he was young."

	para "Once, on the way"
	line "back to Azalea, he"
	para "was playing with"
	line "an apricorn and"
	para "accidentally got"
	line "a Cyndaquil!"
	
	para "The apricorn had"
	line "a soft glow in"
	para "his hands with the"
	line "#mon inside!"
	
	para "He nicknamed the"
	line "Cyndaquil Puff."
	done


KurtsJournal2Script:
	opentext
	writetext ItsKurtsJournal2Text
	yesorno
	iffalse_jumpopenedtext NoReadKurtText
	closetext
	italictypeface
	showtext KurtsJournal2Text
	restoretypeface
	special MapCallbackSprites_LoadUsedSpritesGFX
	end	

ItsKurtsJournal2Text:
	text "Kurt's Journal,"
	line "marked number 2."
	
	para "Read it?"
	done

KurtsJournal2Text: ; route 35 gate? 
	text "Underground, we'd"
	line "come for haircuts."
	
	para "At the haircut, "
	line "Cyndaquil's flame"
	para "grew and shrank"
	line "in the mirror,"
	
	para "and your dad lau-"
	line "ghed every time"
	para "the barber had to"
	line "work around it."

	para "We got some funny"
	line "looks for having"
	cont "an Apricorn."
	para "#balls were"
	line "just getting"
	cont "popular."
	done


KurtsJournal3Script: ;earls academy 
	opentext
	writetext ItsKurtsJournal3Text
	yesorno
	iffalse_jumpopenedtext NoReadKurtText
	closetext
	italictypeface
	showtext KurtsJournal3Text
	restoretypeface
	special MapCallbackSprites_LoadUsedSpritesGFX
	end	

ItsKurtsJournal3Text:
	text "Kurt's Journal,"
	line "marked number 3."
	
	para "Read it?"
	done

KurtsJournal3Text: ; earls academy 
	text "This was your"
	line "dad's school."
	
	para "After class, we"
	line "walked around the"
	para "ponds, your dad"
	line "walking side by"
	para "side with his"
	line "partner, holding"
	cont "his Apricorn."

	para "The other kids had"
	line "#seals for "
	cont "their #balls,"

	para "So we decorated"
	line "the Apricorn with"
	cont "vibrant paints!"
	done


KurtsJournal4Script: ; cattle cull 39 
	opentext
	writetext ItsKurtsJournal4Text
	yesorno
	iffalse_jumpopenedtext NoReadKurtText
	closetext
	italictypeface
	showtext KurtsJournal4Text
	restoretypeface
	special MapCallbackSprites_LoadUsedSpritesGFX
	end	

ItsKurtsJournal4Text:
	text "Kurt's Journal,"
	line "marked number 4."
	
	para "Read it?"
	done

KurtsJournal4Text: 
	text "I keep thinking"
	line "about your dad's"
	cont "Apricorn."
	
	para "The problem was,"
	line "they don't hold"
	cont "forever."
	
	para "If you stop"
	line "interacting, "
	para "the #mon"
	line "inside will go."
	
	para "So when your Dad"
	line "went off to start"
	para "his career with"
	line "the Silph's #-"
	para "ball R&D in"
	line "Kanto, he left"
	cont "Cyndaquil for me."

	para "We watched his"
	line "ship sail beyond"
	cont "the horizon,"
	
	para "growing smaller"
	line "like a bonfire"
	cont "fading to embers."
	done

KurtsJournal5Script:
	opentext
	writetext ItsKurtsJournal5Text
	yesorno
	iffalse_jumpopenedtext NoReadKurtText
	closetext
	italictypeface
	showtext KurtsJournal5Text
	restoretypeface
	special MapCallbackSprites_LoadUsedSpritesGFX
	end	

ItsKurtsJournal5Text:
	text "Kurt's Journal,"
	line "marked number 5."
	
	para "Read it?"
	done

KurtsJournal5Text: ; mahogany town 
	text "I invited your"
	line "dad to celebrate"
	cont "winter festival."

	para "We'd had some big"
	line "fights about his"
	para "#ball work."

	para "I probably said"
	line "some things I"
	cont "shouldn't have."

	para "But this was the"
	line "first time he"
	para "didn't come for"
	line "the festival."

	para "When I got home,"
	line "I noticed some "
	para "paint was wearing"
	line "off the apricorn."
	done

	
KurtsJournal6Script:
	opentext
	writetext ItsKurtsJournal6Text
	yesorno
	iffalse_jumpopenedtext NoReadKurtText
	closetext
	italictypeface
	showtext KurtsJournal6Text
	restoretypeface
	special MapCallbackSprites_LoadUsedSpritesGFX
	end	

ItsKurtsJournal6Text:
	text "Kurt's Journal,"
	line "marked number 6."
	
	para "Read it?"
	done

KurtsJournal6Text: ; tinder garden 2
	text "Last I was at the"
	line "Burned Tower was"
	para "for the new year"
	line "festival before"
	cont "you were born."

	para "Your dad and I "
	line "were going to"
	cont "meet here."

	para "We hadn't talked"
	line "in a while, but"
	para "I thought we'd"
	line "come to a stable"
	para "silence about our"
	line "disagreements."

	para "I planned to"
	line "remind him of his"
	cont "first #mon,"
	
	para "since you were"
	line "about to be born." 
	
	para "While I waited,"
	line "I looked in the "
	para "bag and found his"
	line "Apricorn."
	
	para "The paint was ne-"
	line "arly all chipped"
	para "off, so only he "
	line "and I would know"
	cont "what it once was." 
	
	para "It was cold and"
	line "still in my hand."
	
	para "When I opened it,"
	line "it was dark. The"
	para "#mon inside"
	line "had fled due to"
	cont "neglect."

	para "I closed it for"
	line "the last time,"
	para "marking the end"
	line "of that part of"
	cont "my life."

	para "Now, looking back"
	line "I see all of my"
	cont "mistakes."

	para "You could've had"
	line "an inheritance"
	cont "of belonging, of"
	cont "belief that you"
	cont "could build a"
	cont "future here,"

	para "Instead of trying"
	line "to force you to"
	cont "live the way I"
	cont "wanted."
	
	para "I still think of"
	line "those good days"
	cont "whenever I see"
	cont "an Apricorn,"

	para "and how I never"
	line "know when my last"
	cont "chance to make it"
	cont "up to you was."

	para "If you read this,"
	line "I hope you can"
	para "forgive me, a"
	line "stubborn old man."

	para "And I hope you'll"
	line "do better with"
	para "<PLAYER> than I"
	line "did with you."
	done

DebugRadioScriptKurt: ; TODO ALWAYS CHECK BEFORE SUBMITTING 
	opentext
	; time
	special Special_SetDayOfWeek
	special Special_InitialClearDSTFlag
	; pokedex
	setflag ENGINE_POKEDEX
	; judge machine
	setflag ENGINE_JUDGE_MACHINE
	; all key items
for x, NUM_KEY_ITEMS
;if x != FLY_CALL
;	givekeyitem x
;endc
endr
	; all tms+hms
;for x, NUM_TMS + NUM_HMS
;	givetmhm x
;endr
	; useful items
for x, POKE_BALL, CHERISH_BALL + 1
if x != PARK_BALL && x != SAFARI_BALL && x != MASTER_BALL
	giveitem x, 99
endc
endr
	giveitem ODD_SOUVENIR, 99
	giveitem FULL_RESTORE, 99
	giveitem MAX_REVIVE, 99
	giveitem MAX_ELIXIR, 99
	giveitem HP_UP, 99
	giveitem PROTEIN, 99
	giveitem IRON, 99
	giveitem CARBOS, 99
	giveitem CALCIUM, 99
	giveitem ZINC, 99
	giveitem RARE_CANDY, 99
	giveitem PP_UP, 99
	giveitem PP_MAX, 99
	giveitem SACRED_ASH, 99
	giveitem MAX_REPEL, 99
	giveitem MAX_REPEL, 99
	giveitem ESCAPE_ROPE, 99
	giveitem ABILITY_CAP, 99
	giveitem LEAF_STONE, 99
	giveitem FIRE_STONE, 99
	giveitem WATER_STONE, 99
	giveitem THUNDERSTONE, 99
	giveitem MOON_STONE, 99
	giveitem SUN_STONE, 99
	giveitem DUSK_STONE, 99
	giveitem DAWN_STONE, 99
	giveitem SHINY_STONE, 99
	giveitem EXP_SHARE, 99
	giveitem LEFTOVERS, 99
	giveitem BIG_NUGGET, 99
	giveitem SILVER_LEAF, 99
	; all decorations except Diploma
	; max money
	givemoney $0, 1000000
	givemoney $0, 1000000
	givemoney $0, 1000000
	givemoney $0, 1000000
	givemoney $0, 1000000
	givemoney $0, 1000000
	givemoney $0, 1000000
	givemoney $0, 1000000
	givemoney $0, 1000000
	givemoney $0, 999999
	givecoins 50000
	; all badges 
	setflag ENGINE_ZEPHYRBADGE
	setflag ENGINE_HIVEBADGE
	setflag ENGINE_PLAINBADGE
	setflag ENGINE_FOGBADGE
	setflag ENGINE_STORMBADGE
	setflag ENGINE_MINERALBADGE
	setflag ENGINE_GLACIERBADGE
	setflag ENGINE_RISINGBADGE
	setflag ENGINE_BOULDERBADGE
	setflag ENGINE_CASCADEBADGE
	setflag ENGINE_THUNDERBADGE
	setflag ENGINE_RAINBOWBADGE
	setflag ENGINE_MARSHBADGE
	setflag ENGINE_SOULBADGE
	levelcap MAX_LEVEL
	; fly anywhere
	setflag ENGINE_FLYPOINT_AZALEA
	setflag ENGINE_FLYPOINT_GOLDENROD
	setflag ENGINE_FLYPOINT_VIOLET
	setflag ENGINE_FLYPOINT_UNION_CAVE
	setflag ENGINE_FLYPOINT_ECRUTEAK
	setflag ENGINE_FLYPOINT_OLIVINE
	setflag ENGINE_FLYPOINT_CIANWOOD
	setflag ENGINE_FLYPOINT_MAHOGANY
	setflag ENGINE_FLYPOINT_LAKE_OF_RAGE
; historic johto
	setflag ENGINE_FLYPOINT_ANARRES_TOWN
	setflag ENGINE_FLYPOINT_GAULDENROD
	setflag ENGINE_FLYPOINT_WESTERN_CAPITAL
	setflag ENGINE_FLYPOINT_TRADERS_LANDING
	setflag ENGINE_FLYPOINT_SHELTERED_SHORES
	setflag ENGINE_FLYPOINT_CIANWOOD_COVE
	setflag ENGINE_FLYPOINT_TRANQUIL_TARN
	setflag ENGINE_FLYPOINT_EERIE_HAMLET
	setflag ENGINE_FLYPOINT_SULFUR_STY
	setflag ENGINE_FLYPOINT_TIMELESS_TAPESTRY
	; good party

	givepoke SAMUROTT, HISUIAN_FORM, 100
	loadmem wPartyMon1Moves+0, CONFUSION
	loadmem wPartyMon1Moves+1, RAZOR_LEAF
	loadmem wPartyMon1Moves+2, CEASELESS_EDGE 
	loadmem wPartyMon1Moves+3, REST
	loadmem wPartyMon1EVs+0, 252
	loadmem wPartyMon1EVs+1, 252
	loadmem wPartyMon1EVs+2, 252
	loadmem wPartyMon1EVs+3, 252
	loadmem wPartyMon1EVs+4, 252
	loadmem wPartyMon1EVs+5, 252
	loadmem wPartyMon1DVs+0, $ff
	loadmem wPartyMon1DVs+1, $ff
	loadmem wPartyMon1DVs+2, $ff

	givepoke DECIDUEYE, HISUIAN_FORM, 100
	loadmem wPartyMon2Moves+0, EXTRASENSORY
	loadmem wPartyMon2Moves+1, CRUNCH
	loadmem wPartyMon2Moves+2, TRIPLE_ARROWS
	loadmem wPartyMon2Moves+3, THUNDERBOLT
	loadmem wPartyMon2EVs+0, 252
	loadmem wPartyMon2EVs+1, 252
	loadmem wPartyMon2EVs+2, 252
	loadmem wPartyMon2EVs+3, 252
	loadmem wPartyMon2EVs+4, 252
	loadmem wPartyMon2EVs+5, 252
	loadmem wPartyMon2DVs+0, $ff
	loadmem wPartyMon2DVs+1, $ff
	loadmem wPartyMon2DVs+2, $ff

	givepoke TYPHLOSION, HISUIAN_FORM, 100
	loadmem wPartyMon3Moves+0, CALM_MIND
	loadmem wPartyMon3Moves+1, EARTH_POWER
	loadmem wPartyMon3Moves+2, INFERNAL_PARADE
	loadmem wPartyMon3Moves+3, THUNDERPUNCH
	loadmem wPartyMon3EVs+0, 252
	loadmem wPartyMon3EVs+1, 252
	loadmem wPartyMon3EVs+2, 252
	loadmem wPartyMon3EVs+3, 252
	loadmem wPartyMon3EVs+4, 252
	loadmem wPartyMon3EVs+5, 252
	loadmem wPartyMon3DVs+0, $ff
	loadmem wPartyMon3DVs+1, $ff
	loadmem wPartyMon3DVs+2, $ff	

	givepoke KLEAVOR, 15
	loadmem wPartyMon4Moves+0, STONE_AXE
	loadmem wPartyMon4Moves+1, SWORDS_DANCE
	loadmem wPartyMon4Moves+2, WING_ATTACK
	loadmem wPartyMon4Moves+3, X_SCISSOR
;	loadmem wPartyMon4EVs+0, 252
;	loadmem wPartyMon4EVs+1, 252
;	loadmem wPartyMon4EVs+2, 252
;	loadmem wPartyMon4EVs+3, 252
;	loadmem wPartyMon4EVs+4, 252
;	loadmem wPartyMon4EVs+5, 252
;	loadmem wPartyMon4DVs+0, $ff
;	loadmem wPartyMon4DVs+1, $ff
;	loadmem wPartyMon4DVs+2, $ff	
	
	givepoke BASCULEGION, 15
	loadmem wPartyMon5Moves+0, PHANTOM_FORCE
	loadmem wPartyMon5Moves+1, CRUNCH
	loadmem wPartyMon5Moves+2, WATERFALL
	loadmem wPartyMon5Moves+3, GIGA_IMPACT
;	loadmem wPartyMon5EVs+0, 252
;	loadmem wPartyMon5EVs+1, 252
;	loadmem wPartyMon5EVs+2, 252
;	loadmem wPartyMon5EVs+3, 252
;	loadmem wPartyMon5EVs+4, 252
;	loadmem wPartyMon5EVs+5, 252
;	loadmem wPartyMon5DVs+0, $ff
;	loadmem wPartyMon5DVs+1, $ff
;	loadmem wPartyMon5DVs+2, $ff	

;	givepoke BLISSEY, 100
;	loadmem wPartyMon6Moves+0, RECOVER
;	loadmem wPartyMon6Moves+1, SEISMIC_TOSS
;	loadmem wPartyMon6Moves+2, HEAL_BELL
;	loadmem wPartyMon6Moves+3, DOUBLE_TEAM
;	loadmem wPartyMon6EVs+0, 252
;	loadmem wPartyMon6EVs+1, 252
;	loadmem wPartyMon6EVs+2, 252
;	loadmem wPartyMon6EVs+3, 252
;	loadmem wPartyMon6EVs+4, 252
;	loadmem wPartyMon6EVs+5, 252
;	loadmem wPartyMon6DVs+0, $ff
;	loadmem wPartyMon6DVs+1, $ff
;	loadmem wPartyMon6DVs+2, $ff	

;	setevent EVENT_REACHED_CREDITS_ONCE

	; fill pokedex
	callasm FillPokedex
	waitbutton
	closetext
; debug only
; debug 
;	clearevent EVENT_FACILITY_SILVER_TROPHY
;	clearevent EVENT_AZALEA_KIMONO_GIRL
	warp RUINS_OF_ALPH_KABUTO_WORD_ROOM, 3, 3
	end

JournalBookScript:
	opentext
	writethistext
		text "It's notes from"
		line "the journey. Read"
		cont "from start?"
		done
	yesorno
	iffalse JournalFromEnd
	

	writetext JournalText_Intro
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText


	checkevent EVENT_GOT_A_POKEMON
	iffalse_jumptext EndOfJournalText

	closetext
	refreshscreen
	trainerpic RIVAL1
	waitbutton
	closepokepic
	opentext

	writetext JournalText_GotAPokemon
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText

	checkevent EVENT_LOGGERS_ILEX_FOREST
	iffalse_jumptext EndOfJournalText

	writetext JournalText_BeatCamden
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText

	checkevent EVENT_ILEX_SHRINE_CELEBI
	iffalse_jumptext EndOfJournalText

	writetext JournalText_BeatIlexRival
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText

	checkevent EVENT_BEAT_TAMMY
	iffalse_jumptext EndOfJournalText

	writetext JournalText_BeatUrsula
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText

	checkevent EVENT_BEAT_HOLLIS
	iffalse_jumptext EndOfJournalText

	closetext
	refreshscreen
	trainerpic HOLLIS
	waitbutton
	closepokepic
	opentext

	writetext JournalText_BeatHollis
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText

	checkevent EVENT_BEAT_SANDRA
	iffalse_jumptext EndOfJournalText

	closetext
	refreshscreen
	trainerpic SANDRA
	waitbutton
	closepokepic
	opentext

	writetext JournalText_BeatSandraTower
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText


	checkevent EVENT_BEAT_BOBESH_STADIUM
	iffalse_jumptext EndOfJournalText

	closetext
	refreshscreen
	trainerpic BOBESH
	waitbutton
	closepokepic
	opentext

	writetext JournalText_BeatBobeshStadium
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText

	checkevent EVENT_SANDRA_WARPED  
	iffalse_jumptext EndOfJournalText

	writetext JournalText_SandraWarped
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText

	checkevent EVENT_GOT_BASEMENT_KEY
	iffalse_jumptext EndOfJournalText

	writetext JournalText_GotKurtsKey
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText

	checkevent EVENT_BEAT_WHITNEY
	iffalse_jumptext EndOfJournalText

	writetext JournalText_BeatWhitney
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText


	checkevent EVENT_BEAT_FALKNER
	iffalse_jumptext EndOfJournalText

	writetext JournalText_BeatFalkner
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText
	
	checkevent EVENT_BEAT_KIMONO_GIRL_AKARI
	iffalse_jumptext EndOfJournalText
	writetext JournalText_BeatEmi
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText
	
	checkevent EVENT_BATTLED_AMOS_GARDEN
	iffalse_jumptext EndOfJournalText
	
	closetext
	refreshscreen
	trainerpic MEJIMI
	waitbutton
	closepokepic
	opentext
	
	writetext JournalText_BeatAmosGarden
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText

	checkevent EVENT_BEAT_SAMSARA 
	iffalse_jumptext EndOfJournalText

	closetext
	refreshscreen
	trainerpic SAMSARA
	waitbutton
	closepokepic
	opentext

	writetext JournalText_BeatSamsara
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText

	checkevent EVENT_LANDING_TIME_TRAVELED
	iffalse_jumptext EndOfJournalText

	closetext
	refreshscreen
	trainerpic BARBEAU
	waitbutton
	closepokepic
	opentext

	writetext JournalText_BarbeauWarpedFromLanding
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText

	checkevent EVENT_KURT_CAUGHT_LUGIA
	iffalse_jumptext EndOfJournalText
	writetext JournalText_KurtCatchesLugiaText
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText

	checkevent EVENT_CIANWOODCITY_EUSINE 
	iffalse_jumptext EndOfJournalText
	writetext JournalText_WarpedFromCianwood
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText

	checkevent EVENT_BEAT_KENSEY_PORT
	iffalse_jumptext EndOfJournalText

	closetext
	refreshscreen
	trainerpic KENSEY
	waitbutton
	closepokepic
	opentext

	writetext JournalText_BeatKenseyDocks
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText

	checkevent EVENT_BEAT_CHUCK
	iffalse_jumptext EndOfJournalText

	writetext JournalText_BeatChuck
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText

	checkevent EVENT_BEAT_PRYCE
	iffalse_jumptext EndOfJournalText

	writetext JournalText_BeatPryce
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText

	checkevent EVENT_FOUGHT_LAKE_RIVAL
	iffalse_jumptext EndOfJournalText
	writetext JournalText_BeatRivalLake
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText

	checkevent EVENT_BEAT_KANNA
	iffalse_jumptext EndOfJournalText

	closetext
	refreshscreen
	trainerpic KANNA
	waitbutton
	closepokepic
	opentext

	writetext JournalText_BeatKanna
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText

	checkevent EVENT_BEAT_AMOS
	iffalse_jumptext EndOfJournalText

	closetext
	refreshscreen
	trainerpic AMOS
	waitbutton
	closepokepic
	opentext

	writetext JournalText_BeatAmosRedoubt
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText

	checkevent EVENT_BEAT_ADRINNA_MINE
	iffalse_jumptext EndOfJournalText

	closetext
	refreshscreen
	trainerpic ADRINNA
	waitbutton
	closepokepic
	opentext

	writetext JournalText_BeatAdrinnaMine
	waitbutton
	writetext KeepReadingJournalText
	yesorno
	iffalse_jumptext JournalOverText

	checkevent EVENT_SKIRMISH_STARTED
	iffalse_jumptext EndOfJournalText
	writetext JournalText_BrassTowerAmbiguous
	waitbutton
	closetext
	end


JournalFromEnd:
	writethistext
		text "Here's the last"
		line "entry."
		done
	waitbutton
	checkevent EVENT_SKIRMISH_STARTED
	iftrue_jumptext JournalText_BrassTowerAmbiguous

	checkevent EVENT_BEAT_ADRINNA_MINE
	iftrue_jumptext JournalText_BeatAdrinnaMine

	checkevent EVENT_BEAT_AMOS
	iftrue_jumptext JournalText_BeatAmosRedoubt

	checkevent EVENT_BEAT_KANNA
	iftrue_jumptext JournalText_BeatKanna

	checkevent EVENT_FOUGHT_LAKE_RIVAL
	iftrue_jumptext JournalText_BeatRivalLake

	checkevent EVENT_BEAT_PRYCE
	iftrue_jumptext JournalText_BeatPryce

	checkevent EVENT_BEAT_CHUCK
	iftrue_jumptext JournalText_BeatChuck

	checkevent EVENT_BEAT_KENSEY_PORT
	iftrue_jumptext JournalText_BeatKenseyDocks

	checkevent EVENT_CIANWOODCITY_EUSINE
	iftrue_jumptext JournalText_WarpedFromCianwood

	checkevent EVENT_KURT_CAUGHT_LUGIA
	iftrue_jumptext JournalText_KurtCatchesLugiaText

	checkevent EVENT_LANDING_TIME_TRAVELED
	iftrue_jumptext JournalText_BarbeauWarpedFromLanding

	checkevent EVENT_BEAT_SAMSARA
	iftrue_jumptext JournalText_BeatSamsara

	checkevent EVENT_BATTLED_AMOS_GARDEN
	iftrue_jumptext JournalText_BeatAmosGarden

	checkevent EVENT_BEAT_KIMONO_GIRL_AKARI
	iftrue_jumptext JournalText_BeatEmi

	checkevent EVENT_BEAT_FALKNER
	iftrue_jumptext JournalText_BeatFalkner

	checkevent EVENT_BEAT_WHITNEY
	iftrue_jumptext JournalText_BeatWhitney

	checkevent EVENT_GOT_BASEMENT_KEY
	iftrue_jumptext JournalText_GotKurtsKey

	checkevent EVENT_SANDRA_WARPED
	iftrue_jumptext JournalText_SandraWarped

	checkevent EVENT_BEAT_BOBESH_STADIUM
	iftrue_jumptext JournalText_BeatBobeshStadium

	checkevent EVENT_BEAT_SANDRA
	iftrue_jumptext JournalText_BeatSandraTower

	checkevent EVENT_BEAT_HOLLIS
	iftrue_jumptext JournalText_BeatHollis

	checkevent EVENT_BEAT_TAMMY
	iftrue_jumptext JournalText_BeatUrsula

	checkevent EVENT_ILEX_SHRINE_CELEBI
	iftrue_jumptext JournalText_BeatIlexRival

	checkevent EVENT_LOGGERS_ILEX_FOREST
	iftrue_jumptext JournalText_BeatCamden

	checkevent EVENT_GOT_A_POKEMON
	iftrue_jumptext JournalText_GotAPokemon

	jumptext JournalText_Intro

JournalText_Intro:
	text_high
    text " Kurt's House: " 
	next
	text_start 

	text "Grandpa Kurt says"
	line "he's going to do"
	para "the Ilex Ceremony"
	line "without telling"
	cont "my parents."
	
	para "He asked me to go"
	line "get <RIVAL> from"
	cont "the Charcoal Kiln"
	para "but I thought"
	line "Kurt didn't like"
	cont "<RIVAL>?"
	done

JournalText_GotAPokemon:
	text_high
    text " Tinder Garden: " 
	next
	text_start 


	text "Celebi appeared"
	line "at our ceremony!"
	
	para "It gave me and"
	line "<RIVAL> a gift"
	cont "#mon, the same"
	para "set that were"
	line "used by a hero"
	cont "long ago, and a"
	
	para "request to stop"
	line "an unnatural"
	cont "force. Hm?"
	
	para "<RIVAL> ran away"
	line "because he felt"
	para "like his Apricorn"
	line "oil distiller was"
	cont "not appreciated."
	
	para "We heard a loud"
	line "noise coming from"
	cont "Ilex Forest."
	done

JournalText_BeatCamden:
	text_high
    text " Ilex Shrine: " 
	next
	text_start 

	text "A Silph logger"
	line "nearly damaged"
	cont "the shrine."
	
	para "In the rubble,"
	line "Kurt found the"
	cont "GS Ball. He says"
	para "with a copy of"
	line "writing from the"
	cont "Ruins of Alph,"
	
	para "he can use it to"
	line "call Celebi to "
	para "go back in time"
	line "and stop Johto"
	cont "from modernizing."
	
	para "Then we will have"
	line "completed Celebi's"
	cont "request!"
	done

JournalText_BeatIlexRival:
	text_high
    text " Ilex Shrine: " 
	next
	text_start 

	text "<RIVAL> appeared"
	line "right as we were"
	para "going to insert"
	line "the GS Ball."
	
	para "He thinks that"
	line "Celebi's quest is"
	cont "for him!"
	
	para "Defeated him, and"
	line "Celebi appeared,"
	
	para "sending us back"
	line "in time. Met the"
	para "Elder of Anarres,"
	line "Silas, who is"
	para "trying to handle"
	line "an infestation of"
	cont "Pineco without"
	cont "any input. Say,"

	para "I wonder what the"
	line "Slowpoke Well was"
	cont "like back then?"
	
	para "We need to get to"
	line "historic Olivine"
	para "to stop whatever"
	line "outside influence"
	para "is going to set"
	line "Johto on an"
	cont "unnatural path."
	done

JournalText_BeatUrsula:
	text_high
    text " Misty Basin: " 
	next
	text_start 

	text "Battled Ursula"
	line "from Anarres. She"
	para "invented a method"
	line "to remove Pineco"
	para "without damaging"
	line "the trees!"
	
	para "She asked me to"
	line "confront Hollis"
	cont "with her."
	done

JournalText_BeatHollis:
	text_high
    text " Anarres: " 
	next
	text_start 
	
	text "Convinced Silas"
	line "to use Ursula's"
	cont "invention."
	
	para "Gave us the Cut"
	line "HM, so now we can"
	para "go north to stop"
	line "the unnatural"
	cont "force that Celebi"
	cont "referenced."
	
	para "There was someone"
	line "named Amos there,"
	para "before I arrived,"
	line "but he left in a"
	cont "hurry. Amos was"
	para "telling Silas to"
	line "take the Emperor's"
	para "threat more"
	line "seriously."
	done

JournalText_BeatSandraTower:
	text_high
    text " Gauldenrod: " 
	next
	text_start 
	
	text "Path north from"
	line "Gauldenrod is"
	para "blocked, so I"
	line "went atop the"
	para "tower to ask"
	line "Elder Sandra for"
	cont "assistance."
			
	para "When our battle"
	line "ended, Brigaders"
	cont "from the Capital"
	para "arrived to take"
	line "her to General"
	cont "Tyrus' Stadium."
	
	para "Right after, a"
	line "mysterious woman"
	para "named General"
	line "Andrea warped in"
	para "and gave me the"
	line "Strength HM while"
	cont "mocking Tyrus."
	
	para "I had another run"
	line "in with Amos, who"
	para "also wanted to "
	line "see Sandra. Why"
	para "are there signs"
	line "calling to"
	cont "arrest Amos in"
	cont "Gauldenrod?"
	done
	
JournalText_BeatBobeshStadium:
	text_high
    text " Stadium: " 
	next
	text_start 
	
	text "Joined with an"
	line "Underground group"
	cont "in Gauldenrod to"
	para "confront General"
	line "Tyrus. Used the"
	para "Strength HM to"
	line "divert a spring"
	para "to flood the"
	line "Stadium."
	done
	
JournalText_SandraWarped:
	text_high
    text " Stadium Grounds: " 
	next
	text_start 
	
	text "I had another"
	line "encounter with"
	para "magnetic General"
	line "Andrea. She comp-"
	cont "limented how I"
	para "defeated Tyrus"
	line "with little help"
	cont "from others."

	para "Sandra warped me"
	line "to the modern day"
	cont "National Park."
	
	para "The drought has"
	line "hit the National"
	cont "Park fountain,"
	para "which is now just"
	line "an empty basin."
	done
	
JournalText_GotKurtsKey:
	text_high
    text " Route 35: " 
	next
	text_start 
	
	text "Met with Kurt at"
	line "the Goldenrod"
	cont "#com Center."
	
	para "He knows some"
	line "people who also"
	para "oppose what Silph"
	line "is doing, which"
	para "is easier to see"
	line "in Goldenrod than"
	cont "anywhere else."
	
	para "Whitney's show is"
	line "so different."
	
	para "She has more att-"
	line "ention than ever,"
	
	para "but still says"
	line "she's slighted."
	
	para "Need to sneak out"
	line "the Radio Tower"
	para "onto the Magnet"
	line "Train tracks to"
	cont "get to Ecruteak."
	done
	
JournalText_BeatWhitney:
	text_high
    text " Goldenrod: " 
	next
	text_start 
	
	text "Encounted <RIVAL>"
	line "at the Tower."
	
	para "He was a guest"
	line "with Whitney,"
	para "going on about"
	line "how Kurt and his"
	cont "dad treated him."
	
	para "I guess he wants"
	line "to be adopted by"
	para "Silph now to make"
	line "a distiller for"
	cont "Olivine now."
	
	para "Had a battle with"
	line "Whitney. She said"
	para "no one comes to"
	line "the ceremonies"
	para "anymore because"
	line "they're boring."
	
	para "Or is it more"
	line "because of what"
	cont "<RIVAL> said?"
	
	para "Sneaking out the"
	line "Radio Tower to"
	cont "Route Ka-Jo."
	
	para "The route is so"
	line "steep, the only"
	cont "way it could be"
	para "accessed for many"
	line "years was from a"
	para "narrow cave from"
	line "the west."	
	
	done
	
JournalText_BeatFalkner:
	text_high
    text " Violet City: " 
	next
	text_start 
	
	text "Road to Ecruteak"
	line "was blocked from"
	cont "Violet side also."
	
	para "Falkner had a dig"
	line "to uncover a"
	para "Bronzong to do a"
	line "Rain Dance on his"
	cont "Sprout Tower,"
	para "which will bring"
	line "clouds from all"
	cont "over to Violet."
	
	para "Why is there a"
	line "Bronzong there,"
	cont "I wonder?"
	
	para "Elder Li told me"
	line "to remind Falkner"
	cont "of his roots."
	
	para "After our battle"
	line "he saw that he"
	para "was taking nature"
	line "out of balance,"
	
	para "and destroying"
	line "what made Violet"
	cont "City special."

	done
	
JournalText_BeatEmi:
	text_high
    text " Bellchime Trail: " 
	next
	text_start 
	
	text "Another encounter"
	line "with <RIVAL> at "
	cont "the Theatre."
	
	para "He's going to make"
	line "his distiller for"
	para "Silph in Olivine"
	line "for a seawater"
	cont "distiller."
	
	para "Sounds great, but"
	line "Silph has already"
	para "bungled the Lake"
	line "of Rage project!"
	
	para "Dance Theatre had"
	line "an immersive show"
	para "about the Burned"
	line "Tower."
	
	para "As a reward, we"
	line "were invited to"
	cont "Bellchime Trail."

	done
	
JournalText_BeatAmosGarden:
	text_high
    text " Royal Garden: " 
	next
	text_start 
	
	text "Chronicler Emi"
	line "prayed with me at"
	cont "Bellchime Trail,"
	
	para "sending me back"
	line "to when Ecruteak"
	cont "was known as the"
	cont "Western Capital."
	
	para "I overheard the"
	line "Emperor talking"
	cont "to his Generals."
	
	para "The Emperor has a"
	line "plan to re-make"
	cont "Johto and remake"
	cont "its traditions."
	
	para "General Andrea"
	line "battled me, and"
	para "gave me a Silver"
	line "Wing, inviting me"
	para "westward to the"
	line "Trader's Landing."
	
	para "She gave me the"
	line "Strength HM the"
	cont "last time we met,"
	cont "what's she up to?"
	
	para "Just afterward, I"
	line "was ambushed by"
	cont "Amos. He accused"
	para "me of being part"
	line "of Andrea's plot."
	
	para "Amos said the"
	line "Emperor will make"
	para "Johto closed off,"
	line "reliant on only"
	para "him, and set it"
	line "on a dark path."
	
	para "I have to find a"
	line "way out of the"
	para "Western Capital's"
	line "moat. Perhaps an"
	para "elder in the Tin"
	line "Tower will have"
	cont "a way to help."
	done
	
JournalText_BeatSamsara:
	text_high
    text " Western Capital: " 
	next
	text_start 
	
	text "Chronicler Sybil"
	line "is deeply worried"
	cont "about Emperor"
	cont "Vesper's ambition."
	
	para "She and her Sages"
	line "have given me the"
	para "Surf HM to try to"
	line "stop his plans to"
	para "buy time for them"
	line "to convince him"
	para "that his plan is"
	line "unnatural."
	
	para "Must head to the"
	line "Trader's Landing."
	
	para "What will they"
	line "think of my"
	cont "Silver Wing?"
		
	done

JournalText_BarbeauWarpedFromLanding:
	text_high
    text " Trader's Landing: " 
	next
	text_start 
	
	text "General Nemo has"
	line "taken over the"
	para "Landing from"
	line "Elder Remy."
	
	para "It's now a place"
	line "where outsider"
	para "tech, like items"
	line "and #balls, "
	cont "are copied."
	
	para "The locals are"
	line "opposed to it,"
	
	para "since they're used"
	line "to sailing to and"
	para "fro from shore to"
	line "sea, protected"
	cont "by Lugia."
	
	para "Elder Remy has"
	line "blessed Kurt's"
	para "plan to bring"
	line "Lugia from our"
	cont "timeline to them"
	
	para "so that Lugia can"
	line "wreck Nemo's port."

	para "The caverns are a"
	line "maze, but I know"
	para "I can use the"
	line "Celebi Call if"
	cont "I get lost."
	
	done
	
JournalText_KurtCatchesLugiaText:
	text_high
    text " Whirl Islands: " 
	next
	text_start 
	
	text "Found Lugia, deep"
	line "within the Whirl"
	cont "Islands."
	
	para "Kurt caught Lugia"
	line "to bring back to"
	cont "General Nemo's"
	cont "Docks."
	
	para "Kurt is changed,"
	line "somehow."
	para "He was headed to"
	line "a petroglyph on"
	cont "Cianwood shore."
	done

JournalText_WarpedFromCianwood:
	text_high
    text " Cianwood: " 
	next
	text_start 
	
	text "Met Eusine in"
	line "Cianwood City."
	
	para "He explained that"
	line "a hurricane"
	para "grew so large,"
	line "so fast, that"
	para "Chuck and others"
	line "couldn't build a"
	cont "seawall in time."
	
	para "Kurt showed him"
	line "Lugia, but there"
	para "was so much less"
	line "reverence for her"
	para "compared to the"
	line "way Eusine spoke."
	
	para "I worry for what"
	line "may happen to"
	cont "Kurt. Was he "
	para "meant to handle"
	line "this much power?"	
	
	para "Is anyone?"
	done
	
JournalText_BeatKenseyDocks: 
	text_high
    text " Landing Docks: " 
	next
	text_start 
	
	text "We scared off the"
	line "outsiders' ships"
	para "and General Nemo"
	line "but at what cost?"
	
	para "Lugia, once the"
	line "guardian of the"
	para "sea, may be gone"
	line "forever. After"
	cont "using Aeroblast,"
	para "she disappeared"
	line "beneath the waves"
	para "like a full moon"
	line "falling below the"
	cont "horizon."
	
	para "Elder Remy and"
	line "Celebi scolded us"
	para "for risking Lugia"
	line "in that way."
	
	para "I wonder: are we"
	line "still worthy to"
	para "complete Celebi's"
	line "quest?"
	done
	
JournalText_BeatChuck: 
	text_high
    text " Lighthouse: " 
	next
	text_start 
	
	text "Olivine is not a"
	line "port town but a"
	cont "Desal Plant town."
	
	para "Only problem, the"
	line "Machine Part that"
	para "goes to <RIVAL>'s"
	line "machine is"
	cont "missing."
	
	para "Who could've"
	line "removed it, with"
	cont "all the security?"
	
	para "Had a run-in with"
	line "him. He seemed"
	cont "regretful about"
	para "how Silph had not"
	line "used the tech to"
	para "make more water"
	line "for Johto, but"
	para "to feed a project"
	line "called the OMLAS."
	
	para "OMLAS is a Slow-"
	line "king that washed"
	cont "up in the storm"
	
	para "with a massive"
	line "Tentacruel on its"
	cont "head."
	
	para "Chuck found a way"
	line "to keep the Tent-"
	cont "acruel toxins at"
	para "a high toxicity"
	line "using the source"
	cont "of fresh water,"
	
	para "and then Chuck"
	line "asks OMLAS to"
	cont "solve problems,"
	cont "like an Oracle."
	
	para "Jasmine and I"
	line "showed him that"
	para "his project was"
	line "harming the very"
	para "community he was"
	line "trying to protect"
	para "and convinved him"
	line "to scale back."
	
	para "We must head to"
	line "Mahogany, where"
	para "Pryce can help us"
	line "reach the Eastern"
	cont "Mines, the last"
	para "stronghold for"
	line "Emperor Vesper."	
	done

JournalText_BeatPryce: 
	text_high
    text " Mahogany: " 
	next
	text_start 
	
	text "Pryce will take "
	line "us to the drained"
	cont "Lake of Rage."
	
	para "However, he said"
	line "something:"
	
	para "But what about"
	line "staying here to"
	cont "build the future?"

	para "When this is over"
	line "I must reflect on"
	cont "his words."
	done

JournalText_BeatRivalLake:
	text_high
    text " Silph Springs: " 
	next
	text_start 
	
	text "Battled <RIVAL>"
	line "at the drained"
	cont "Lake of Rage."
	
	para "The site was once"
	line "a freshwater site"
	cont "managed by Silph."
	
	para "Their advanced"
	line "technology has"
	para "left the Lake a"
	line "shambles, but has"
	para "also revealed the"
	line "ruins of temples"
	para "that look a bit"
	line "like those at the"
	cont "Ruins of Alph."
	
	para "The site was once"
	line "a gathering place"
	para "for Johto and"
	line "Hisui. Why was it"
	cont "abandonded?"

	done

JournalText_BeatKanna:
	text_high
    text " Sinjoh: " 
	next
	text_start 
	
	text "Tried to stop"
	line "General Andrea's"
	para "plot to seduce"
	line "the Hisuians with"
	cont "raw power, but I"
	para "foiled Petra's"
	line "plan to trap her"
	cont "in the glacier."
	
	para "Andrea's Brigaders"
	line "destroyed the"
	para "glacier used by"
	line "the Hisuians to"
	cont "travel to Sinjoh,"
	
	para "preventing them"
	line "from making an"
	cont "easy trip again."
	
	para "I only have one"
	line "chance to stop"
	cont "General Andrea:"
	cont "in her mine."
	
	done

JournalText_BeatAmosRedoubt:
	text_high
    text " Eerie Hamlet: " 
	next
	text_start 
	
	text "Amos had doubts"
	line "about me, given"
	para "what happened at"
	line "Sinjoh. But the"
	para "Elders Silas,"
	line "Sandra, and Remy"
	para "convinced him I"
	line "could be counted"
	cont "on to aid him."

	para "We will now siege"
	line "the mine to stop"
	para "General Andrea"
	line "from catching a"
	para "truly powerful"
	line "#mon."
	done

JournalText_BeatAdrinnaMine:
	text_high
    text " Clast's Cradle: " 
	next
	text_start 
	
	text "General Andrea"
	line "gave me one more"
	cont "gift: Heatran."
	
	para "The #mon that"
	line "she would use to"
	para "remake Johto up"
	line "from the bedrock."
	
	para "I rebuffed her,"
	line "but she is so"
	cont "charming: maybe"
	para "Kurt's tradition"
	line "is holding Johto"
	cont "back? This must"
	para "be how <RIVAL>"
	line "felt when Silph"
	para "offered him the"
	line "Olivine project."
	done
	
JournalText_BrassTowerAmbiguous:
	text_high
    text " Brass Tower: " 
	next
	text_start 
	
	text "There's only one"
	line "obstacle left,"
	para "Emperor Vesper in"
	line "his tower. If we"
	para "can stop him,"
	line "Johto can avoid"
	cont "the unnatural"
	cont "path."
	para "But Andrea's words"
	line "echo in my mind."
		
	para "I contain Kurt's"
	line "traditionalism,"
	para "but also my dad's"
	line "urge to leave it"
	cont "all behind."
	
	para "Must put those"
	line "thoughts away!"
	
	para "A thunderstorm"
	line "approaches,"
	para "washing out the"
	line "sun and moon in"
	cont "the sky."
	
	done

KeepReadingJournalText:
	text "Keep reading?"
	done

JournalOverText:
	text "Back to it!"
	done

EndOfJournalText:
	text "It's just blank"
	line "pages, waiting"
	cont "for a story to"
	cont "be written!"
	done

; TEMP: lava puzzle test (level 0)
KurtsHouseLavaPuzzleScript:
	opentext
	writetext KurtsHouseLavaPuzzleAskText
	yesorno
	iffalse .no
	closetext
	setval 0
	special Special_LavaPuzzle
	iffalse .sank
	opentext
	writetext KurtsHouseLavaPuzzleSolvedText
	waitbutton
.no
	closetext
	end

.sank
	opentext
	writetext KurtsHouseLavaPuzzleSankText
	waitbutton
	closetext
	end

KurtsHouseLavaPuzzleAskText:
	text "Try the lava"
	line "puzzle?"
	done

KurtsHouseLavaPuzzleSolvedText:
	text "Solved!"
	done

KurtsHouseLavaPuzzleSankText:
	text "Magikarp sank"
	line "into the lava…"
	done
