; Nature changer NPC.
;
; Lets the player pick a party Pokémon, then scroll through all 25 natures
; with a left/right (or up/down) slider. The chosen nature is confirmed with
; a Yes/No box, written into the Pokémon's personality byte, and its stats
; are recalculated.
;
; The item payment is handled by the map script (checkitem before, takeitem
; after a successful change), so the price can be changed there freely.
;
; Returns in hScriptVar (see NATURECHANGE_* in constants/script_constants.asm):
;   NATURECHANGE_CANCELLED - no Pokémon chosen, or backed out of the slider
;   NATURECHANGE_EGG       - an Egg was chosen
;   NATURECHANGE_DISABLED  - natures are turned off in the initial options
;   NATURECHANGE_DONE      - nature changed
;   NATURECHANGE_UNHAPPY   - (Special_NatureChangerHappy only) not happy enough
; On NATURECHANGE_DONE, wStringBuffer1 holds the nickname and wStringBuffer2
; holds the new nature's name, for the script's closing text.
;
; wBuffer1 = nature currently shown on the slider
; wBuffer2 = the Pokémon's original nature
;
; Special_NatureChangerHappy (Day Care pokefan) works the same way, but the
; chosen Pokémon's happiness must be at least NATURE_CHANGER_MIN_HAPPINESS,
; otherwise it returns NATURECHANGE_UNHAPPY. It also opens the slider with
; its own "What a happy #mon!" line.

NATURE_CHANGER_MIN_HAPPINESS EQU 251 ; "more than 250" (max is 255)

Special_NatureChangerHappy:
	ld a, TRUE
	jr NatureChangerCommon

Special_NatureChanger:
	xor a
	; fallthrough

NatureChangerCommon:
; a = TRUE to require high happiness
	ld b, a
	ld a, [wInitialOptions]
	bit NATURES_OPT, a
	ld a, NATURECHANGE_DISABLED
	jp z, .return

	push bc ; the party menu doesn't keep registers
	farcall SelectMonFromParty
	pop bc ; doesn't touch the carry flag
	jr c, .cancel

	ld a, MON_IS_EGG
	call GetPartyParamLocation ; keeps bc
	bit MON_IS_EGG_F, [hl]
	ld a, NATURECHANGE_EGG
	jr nz, .return

	ld hl, .WhichNatureText
	ld a, b
	and a
	jr z, .got_intro_text
	ld a, MON_HAPPINESS
	call GetPartyParamLocation
	cp NATURE_CHANGER_MIN_HAPPINESS
	ld a, NATURECHANGE_UNHAPPY
	jr c, .return
	ld hl, .HappyMonText
.got_intro_text
	push hl

	call GetCurNickname ; -> wStringBuffer1

	ld a, MON_NATURE
	call GetPartyParamLocation
	and NATURE_MASK
	ld [wBuffer1], a
	ld [wBuffer2], a

	pop hl
	jr .print_intro

.choose_nature
	ld hl, .WhichNatureText
.print_intro
	call PrintText

	ld hl, .SliderMenuHeader
	call LoadMenuHeader
	call .Slider
	push af
	call CloseWindow
	pop af
	jr c, .cancel

	; picking the nature it already has does nothing
	ld a, [wBuffer2]
	ld b, a
	ld a, [wBuffer1]
	cp b
	jr nz, .confirm
	ld hl, .AlreadyHasNatureText
	call PrintText
	jr .choose_nature

.confirm
	call .CopyNatureName
	ld hl, .ConfirmText
	call PrintText
	call YesNoBox
	jr c, .choose_nature

	; write the new nature, keeping shininess and ability bits
	ld a, MON_NATURE
	call GetPartyParamLocation
	and SHINY_MASK | ABILITY_MASK
	ld b, a
	ld a, [wBuffer1]
	or b
	ld [hl], a

	call .RecalculateStats

	ld a, NATURECHANGE_DONE
	jr .return

.cancel
	ld a, NATURECHANGE_CANCELLED
.return
	ldh [hScriptVar], a
	ret

.Slider:
; Returns nc with the chosen nature in wBuffer1, or c if cancelled.
.redraw
	call .DrawSlider
.joy_loop
	call JoyTextDelay_ForcehJoyDown ; buttons in c
	ld a, c
	bit A_BUTTON_F, a
	jr nz, .a_button
	bit B_BUTTON_F, a
	jr nz, .b_button
	and D_RIGHT | D_DOWN
	jr nz, .next
	ld a, c
	and D_LEFT | D_UP
	jr nz, .prev
	jr .joy_loop

.next
	ld hl, wBuffer1
	ld a, [hl]
	inc a
	cp NUM_NATURES
	jr c, .got_next
	xor a
.got_next
	ld [hl], a
	jr .redraw

.prev
	ld hl, wBuffer1
	ld a, [hl]
	and a
	jr nz, .got_prev
	ld a, NUM_NATURES
.got_prev
	dec a
	ld [hl], a
	jr .redraw

.a_button
	and a
	ret

.b_button
	scf
	ret

.DrawSlider:
	call MenuBox ; redraw the box with a blank interior

	hlcoord 4, 7
	ld [hl], "◀"
	hlcoord 15, 7
	ld [hl], "▶"

	call .CopyNatureName
	ld de, wStringBuffer2
	hlcoord 6, 7
	rst PlaceString

	; stat effect line: "+Atk -SpA", or "Neutral"
	; up stat = nature / 5, down stat = nature % 5 (Atk/Def/Spe/SpA/SpD)
	ld a, [wBuffer1]
	ld b, -1
.divide
	inc b
	sub 5
	jr nc, .divide
	add 5
	ld c, a ; c = lowered stat, b = raised stat
	cp b
	jr nz, .not_neutral
	ld de, .NeutralString
	hlcoord 6, 9
	rst PlaceString
	jr .slider_drawn

.not_neutral
	hlcoord 5, 9
	ld [hl], "+"
	inc hl
	ld a, b
	call .PlaceStatName
	hlcoord 10, 9
	ld [hl], "-"
	inc hl
	ld a, c
	call .PlaceStatName
.slider_drawn
	call UpdateSprites ; hide sprites under the box
	jmp ApplyAttrAndTilemapInVBlank

.PlaceStatName:
; Place the 3-letter name of stat a (0-4) at hl.
	push bc
	ld e, a
	add a
	add e ; a *= 3
	ld e, a
	ld d, 0
	push hl
	ld hl, .StatNames
	add hl, de
	ld d, h
	ld e, l
	pop hl
	ld c, 3
.stat_loop
	ld a, [de]
	ld [hli], a
	inc de
	dec c
	jr nz, .stat_loop
	pop bc
	ret

.CopyNatureName:
; Copy the name of nature [wBuffer1] to wStringBuffer2.
	ld a, [wBuffer1]
	add a
	ld e, a
	ld d, 0
	ld hl, NatureNames
	add hl, de
	ld a, BANK(NatureNames)
	call GetFarWord
	ld de, wStringBuffer2
	ld bc, 8 ; longest name is 7 letters + "@"
	ld a, BANK(NatureNames)
	jmp FarCopyBytes

.RecalculateStats:
; Nature doesn't affect HP, so current HP needs no adjustment.
	ld a, MON_SPECIES
	call GetPartyParamLocation
	ld [wCurSpecies], a
	ld a, MON_FORM
	call GetPartyParamLocation
	and SPECIESFORM_MASK
	ld [wCurForm], a
	call GetBaseData

	ld a, MON_LEVEL
	call GetPartyParamLocation
	ld [wCurPartyLevel], a

	ld a, MON_MAXHP
	call GetPartyParamLocation
	push hl
	ld a, MON_EVS - 1
	call GetPartyParamLocation
	farcall GetHyperTraining
	inc a ; also apply EVs
	ld b, a
	pop de
	predef_jump CalcPkmnStats

.StatNames:
	db "Atk"
	db "Def"
	db "Spe"
	db "SpA"
	db "SpD"

.NeutralString:
	db "Neutral@"

.SliderMenuHeader:
	db $40 ; flags
	db 06, 03 ; start coords
	db 10, 16 ; end coords
	dw DoNothing
	db 0 ; default option

.WhichNatureText:
	text "Which nature"
	line "should "
	text_ram wStringBuffer1
	cont "have?"
	done

.HappyMonText:
	text "What a happy"
	line "#mon!"

	para "What nature would"
	line "you like to change"
	cont "it to?"
	done

.AlreadyHasNatureText:
	text_ram wStringBuffer1
	text " already"
	line "has that nature!"
	prompt

.ConfirmText:
	text "Change the nature"
	line "of "
	text_ram wStringBuffer1
	text " to"
	cont ""
	text_ram wStringBuffer2
	text "?"
	done
