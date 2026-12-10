AnarresStockroom_MapScriptHeader:
	def_scene_scripts
	scene_script AnarresStockroomTrigger


	def_callbacks


	def_warp_events 
	warp_event  6,  7, ANARRES_TOWN, 7
	warp_event  5,  7, ANARRES_TOWN, 7

	def_coord_events


	def_bg_events 
	bg_event  10,  2, BGEVENT_JUMPSTD, apricornbench

	def_object_events 
	object_event  6,  5, SPRITE_MATRON, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_COMMAND, jumptextfaceplayer, AnarresStockroomNPC3Text, -1
	mart_clerk_event  2,  3, MARTTYPE_STANDARD, MART_ANARRES
	object_event  2,  5, SPRITE_SCHOOLGIRL, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, AnarresStockroomNPC1Script, -1
	object_event  5,  2, SPRITE_GRAMPS, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_COMMAND, jumptextfaceplayer, AnarresStockroomNPC2Text, -1
	object_event  2,  2, SPRITE_AROMA_LADY, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_PURPLE, OBJECTTYPE_SCRIPT, 0, AnarresStockroomApricorn, -1


	object_const_def
	const ANARRES_STOCKROOM_MATRON

AnarresStockroomTrigger:
	showemote EMOTE_HAPPY, ANARRES_STOCKROOM_MATRON, 10
	applyonemovement PLAYER, step_up
	opentext
	writetext AnanressStockroomBeforeWalkingText
	waitbutton
	closetext
	follow ANARRES_STOCKROOM_MATRON, PLAYER
	applymovement ANARRES_STOCKROOM_MATRON, Movement_AnarresStockroom
	stopfollow
	turnobject ANARRES_STOCKROOM_MATRON, RIGHT
	turnobject PLAYER, LEFT
	showtext AnarresStockroomAfterWalkingText
	setscene $1
	end

Movement_AnarresStockroom:
	step_right
	step_right
	step_right
	step_right
	step_up
	step_left
	step_end

AnanressStockroomBeforeWalkingText:
	text "Welcome to our"
	line "Stockroom!"
	para "Warm up by the"
	line "fireplace, get"
	cont "more supplies, or"
	para "you can craft"
	line "Apricorns at the"
	cont "table over here."
	done

AnarresStockroomAfterWalkingText:
	text "Enjoy your time"
	line "in Anarres!"
	done

AnarresStockroomNPC1Script:
	checkevent EVENT_GOT_ANARRES_BERRY
	iftrue_jumptextfaceplayer GiveAnarresBerryText
	faceplayer
	opentext	
	writetext AnarresBerryGiftText
	promptbutton
	verbosegiveitem SITRUS_BERRY
	iffalse_endtext
	setevent EVENT_GOT_ANARRES_BERRY 
	jumpopenedtext GiveAnarresBerryText 

AnarresBerryGiftText: 
	text "Our ceremonies"
	line "remind us that"
	para "it's natural to"
	line "change. A season"
	para "for Sitrus Berry"
	line "Jam, a season to"
	para "gather Honey."
	line "Hey, I'm hungry!"
	cont "Share a berry?"
	done
	
GiveAnarresBerryText:
	text "There's a berry"
	line "for every season!"
	done

AnarresStockroomNPC2Text:
	text "My great-grandpa"
	line "told me about a"
	para "#mon that"
	line "carried a Stick."
	
	para "But they're only"
	line "seen in Kanto,"
	cont "nowadays."

	para "They'd be a great"
	line "help cutting down"
	cont "trees!"
	done

AnarresStockroomNPC3Text:
	text "Use the crafting"
	line "table whenever"
	cont "you like!"
	done


	


AnarresStockroomApricorn: ; 500 
	faceplayer
	opentext
	writetext Apricorn1Text
	special PlaceMoneyTopRight
	yesorno
	iffalse_jumpopenedtext ApricornNoText
	checkmoney $0, 500
	ifequal $2, ApricornVendorNoMoneyText
	promptbutton
	loadmenu .ApricornHeader
	verticalmenu
	closewindow
	ifequal 1, .GivePink
	ifequal 2, .GiveWhite
	ifequal 3, .GiveLeaves
	jumptext AnarresNoApricornText

;	givepoke MAGIKARP, MAGIKARP_MASK_FORM, 10, EVIOLITE, ULTRA_BALL, DRAGON_RAGE
.GivePink:
	giveapricorn PNK_APRICORN
	playsound SFX_TRANSACTION
	takemoney $0, 500
	special PlaceMoneyTopRight
	jumpthisopenedtext

	text "Enjoy your Pnk"
	line "Apricorn!"
	done

.GiveWhite:
	giveapricorn WHT_APRICORN
	playsound SFX_TRANSACTION
	takemoney $0, 500
	special PlaceMoneyTopRight
	jumpthisopenedtext

	text "Enjoy your Wht"
	line "Apricorn!"
	done


.GiveLeaves:
	giveapricorn TOUGH_LEAVES
	playsound SFX_TRANSACTION
	takemoney $0, 500
	special PlaceMoneyTopRight
	jumpthisopenedtext

	text "Enjoy those Tough"
	line "Leaves!"
	done


.ApricornHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 0, 0, 9, 10
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR ; flags
	db 4 ; items
	db "Pink@"
	db "White@"
	db "Leaves@"
	db "Cancel@"
	
Apricorn1Text:
	text "Hi, Trainer! If"
	line "you don't have any"
	cont "Apricorns,"
	
	para "we keep some at"
	line "this Stockroom"
	cont "for just ¥500."
	done

ApricornNoText:
	text "Come back any"
	line "time!"
	done

ApricornVendorNoMoneyText:
	jumpthisopenedtext 
	
	text "Oh, you don't"
	line "have enough."
	done

AnarresNoApricornText:
	text "Come back any"
	line "time!"
	done
