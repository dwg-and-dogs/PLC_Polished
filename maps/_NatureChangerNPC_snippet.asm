; Nature changer NPC - paste into the map file where he should live.
; (Scripts have to sit in the same file/bank as the map's object_event.)
;
; object_event line, under def_object_events (change coords/sprite/palette):
;	object_event  4,  3, SPRITE_GENTLEMAN, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, NatureChangerScript, -1
;
; To change the price, edit the three NUGGET lines (and the "Nugget" in the text).

NatureChangerScript:
	faceplayer
	opentext
	writetext NatureChangerIntroText
	waitbutton
	checkitem NUGGET
	iffalse_jumpopenedtext NatureChangerNoItemText
	writetext NatureChangerOfferText
	yesorno
	iffalse_jumpopenedtext NatureChangerDeclinedText
	special Special_NatureChanger
	ifequal NATURECHANGE_EGG, .Egg
	ifequal NATURECHANGE_DISABLED, .Disabled
	ifequal NATURECHANGE_DONE, .Done
	jumpopenedtext NatureChangerDeclinedText

.Done:
	takeitem NUGGET
	jumpopenedtext NatureChangerDoneText

.Egg:
	jumpopenedtext NatureChangerEggText

.Disabled:
	jumpopenedtext NatureChangerDisabledText

NatureChangerIntroText:
	text "I can reach into a"
	line "#mon's heart and"
	cont "change its nature."
	done

NatureChangerNoItemText:
	text "But it'll cost you"
	line "a Nugget."

	para "Come back when you"
	line "have one."
	done

NatureChangerOfferText:
	text "For a Nugget, I'll"
	line "do it. Interested?"
	done

NatureChangerDeclinedText:
	text "Come back anytime."
	done

NatureChangerEggText:
	text "That Egg hasn't"
	line "even hatched yet!"
	done

NatureChangerDisabledText:
	text "Hm… Natures don't"
	line "seem to matter in"
	cont "this world."
	done

NatureChangerDoneText:
	text_ram wStringBuffer1
	text " is now"
	line ""
	text_ram wStringBuffer2
	text "!"

	para "I'll take that"
	line "Nugget. Thanks!"
	done
