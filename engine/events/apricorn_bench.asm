ApricornBenchScript::
; The crafting bench script shared by Kurt's house and every stockroom.
; Maps use it with: bg_event x, y, BGEVENT_JUMPSTD, apricornbench
; Which ball each apricorn makes is in data/items/apricorn_balls.asm.
	opentext
	writetext .AnyItemsText
	promptbutton
	callasm .CheckHaveAnyApricorns
	iffalse_jumpopenedtext .NoMaterialsText
	writetext .WhichOneText
	promptbutton
	special Special_SelectApricornForKurt ; removes the chosen apricorns from the box
	iffalse_jumpopenedtext .NoMaterialsText
	writetext .GetStartedText
	waitbutton
	closetext
	opentext
	writetext .AllDoneText
	promptbutton
	callasm .GetApricornBall
	verbosegiveitemvar ITEM_FROM_MEM, VAR_KURT_APRICORNS
	iffalse .PocketFull
	jumpopenedtext .TurnedOutGreatText

.PocketFull:
	callasm .ReturnApricorns
	jumpopenedtext .PutBackText

.CheckHaveAnyApricorns:
	ld hl, wApricorns
	ld b, NUM_APRICORNS
	xor a
.check_loop
	or [hl]
	inc hl
	dec b
	jr nz, .check_loop
	ldh [hScriptVar], a
	ret

.GetApricornBall:
; hScriptVar: apricorn -> ball item
	ldh a, [hScriptVar]
	dec a
	ld e, a
	ld d, 0
	ld hl, ApricornBalls
	add hl, de
	ld a, [hl]
	ldh [hScriptVar], a
	ret

.ReturnApricorns:
; The pocket was full: put the apricorns back in the box.
	ld a, [wCurItem] ; the ball that didn't fit
	ld hl, ApricornBalls
	call IsInByteArray
	ret nc
	ld c, b
	ld b, 0
	ld hl, wApricorns
	add hl, bc
	ld a, [wKurtApricornQuantity]
	add [hl]
	ld [hl], a
	ret

.AnyItemsText:
	text "Any items"
	line "in the Bag?"
	done

.WhichOneText:
	text "Which one?"
	done

.NoMaterialsText:
	text "Too bad. Need"
	line "to find some!"
	done

.GetStartedText:
	text "Time to work on"
	line "this."
	done

.AllDoneText:
	text "All done!"
	done

.TurnedOutGreatText:
	text "Looks like a"
	line "good one!"
	done

.PutBackText:
	text "The materials went"
	line "back in the Box."
	done

INCLUDE "data/items/apricorn_balls.asm"
