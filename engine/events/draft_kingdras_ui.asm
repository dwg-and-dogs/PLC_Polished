; DraftKingdras screens: pay to pick first, the draft, the bet, the battle
; and the score reveal. Called from the Goldenrod Game Corner with
; `special Special_DraftKingdras` followed by `reloadmap`.

; Screen palettes. Palette 7 is PAL_BG_TEXT (Textbox uses it), so plain text
; and the front pic (colors 1-2, like pokepic) share it.
DK_PAL_HEADER EQU 0
DK_PAL_TEAM1  EQU 1
DK_PAL_TEAM2  EQU 2
DK_PAL_DIM    EQU 3
DK_PAL_YOU    EQU 4
DK_PAL_TYPE2  EQU 5
DK_PAL_TYPE1  EQU 6
DK_PAL_TEXT   EQU PAL_BG_TEXT
; on the bet and results screens
DK_PAL_YOU_BAND  EQU 1
DK_PAL_AI_BAND   EQU 2
DK_PAL_YOU_BARS  EQU 3
DK_PAL_AI_BARS   EQU 4
DK_PAL_GREEN     EQU 5
DK_PAL_RED       EQU 6
DK_PAL_T1_TEXT   EQU 5 ; bet screen (DK_LineupPals): trainer names in team colors
DK_PAL_T2_TEXT   EQU 6
DK_LINEUP_NAME_TILES EQU 8 ; trainer names on the bet screen, cols 12-19

DK_TYPE1_TILE EQU $40
DK_TYPE2_TILE EQU $44

; owners in sDK_Owners
DK_FREE EQU 0
DK_YOU  EQU 1
DK_AI   EQU 2

Special_DraftKingdras:
	; Needs a Coin Case and coins for the smallest bet
	ld a, COIN_CASE
	ld [wCurKeyItem], a
	call CheckKeyItem
	jr nc, .no_coin_case
	ld hl, DK_MIN_BET
	call DK_CheckCoins
	jr c, .no_coins

	farcall FadeOutPalettes
.round
	call ClearSprites
	call DisableSpriteUpdates
	call DK_LoadFonts

	call DK_CoinFlipScreen
	call DK_GenerateTeams
	call DK_DraftScreen
	call DK_BetScreen
	call DK_Battle
	call DK_LoadFonts
	call DK_RevealScreen
	call DK_PlayAgain
	jr c, .round
	ld a, TRUE
	ldh [hScriptVar], a
	ret

.no_coin_case
	ld hl, DK_NoCoinCaseText
	jr .print
.no_coins
	ld hl, DK_NeedCoinsText
.print
	call PrintText
	xor a
	ldh [hScriptVar], a
	ret

DK_NoCoinCaseText:
	text "You need a Coin"
	line "Case to play."
	prompt

DK_NeedCoinsText:
	text "You need at least"
	line "50 coins to play."
	prompt

DK_CheckCoins:
; Carry if the player has fewer than hl coins. (The coin routines run in
; another bank, so the amount has to be in RAM.)
	call DK_AmountToRAM
	farcall CheckCoins
	ret

DK_TakeCoins:
	call DK_AmountToRAM
	farcall TakeCoins
	ret

DK_GiveCoins:
; Coins += hl, up to DK_MAX_COINS. (GiveCoins adds before it checks the
; cap, so 40,000 + 40,000 would wrap around past 65,535.)
	ld a, [wCoins + 1]
	add l
	ld l, a
	ld a, [wCoins]
	adc h
	ld h, a
	jr c, .max
	ld a, LOW(DK_MAX_COINS)
	sub l
	ld a, HIGH(DK_MAX_COINS)
	sbc h
	jr nc, .store
.max
	ld hl, DK_MAX_COINS
.store
	ld a, h
	ld [wCoins], a
	ld a, l
	ld [wCoins + 1], a
	ret

DK_AmountToRAM:
	ld a, h
	ld [wDK_TempScore], a
	ld a, l
	ld [wDK_TempScore + 1], a
	ld bc, wDK_TempScore
	ret

; Screen helpers

DK_LoadFonts:
	call LoadStandardFont
	jmp LoadFontsExtra

DK_OpenSRAM:
	ld a, BANK(sDK_Teams)
	jmp GetSRAMBank

DK_ClearScreen:
; Blank tilemap, every tile on the text palette.
	xor a
	ldh [hBGMapMode], a
	call ClearTileMap
	hlcoord 0, 0, wAttrMap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, DK_PAL_TEXT
	rst ByteFill
	ret

DK_SetPals:
; Copies 8 BG palettes from hl (this bank) to wBGPals1.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld de, wBGPals1
	ld bc, 8 palettes
	rst CopyBytes
	pop af
	ldh [rSVBK], a
	ret

DK_ShowScreen:
	call ApplyAttrAndTilemapInVBlank
	jmp SetPalettes

DK_Band:
; Fills row b with palette a, all 20 tiles.
	push af
	ld a, b
	hlcoord 0, 0, wAttrMap
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	pop af
	ld bc, SCREEN_WIDTH
	rst ByteFill
	ret

DK_SetAttr:
; Palette a for c tiles starting at hl (a wTileMap coord).
	push de
	ld de, wAttrMap - wTileMap
	add hl, de
	pop de
	ld b, 0
	rst ByteFill
	ret

DK_Header:
; Header row: de = left string, hl = right string (or 0)
	push hl
	ld b, 0
	ld a, DK_PAL_HEADER
	call DK_Band
	hlcoord 0, 0
	rst PlaceString
	pop de
	ld a, d
	or e
	ret z
	; right-align (measure by placing it in a buffer, since ngrams like
	; "I " are one byte but two tiles)
	push de
	ld hl, wStringBuffer4
	rst PlaceString
	ld a, c
	sub LOW(wStringBuffer4)
	ld c, a
	hlcoord SCREEN_WIDTH, 0
	ld a, l
	sub c
	ld l, a
	jr nc, .ok
	dec h
.ok
	pop de
	rst PlaceString
	ret

DK_GetInput:
; Waits for a fresh button press (after everything is let go, so a press
; from the script or a button held through the battle doesn't count).
; Returns it in a.
.release
	call DelayFrame
	call GetJoypad
	ldh a, [hJoyDown]
	and a
	jr nz, .release
.loop
	call DelayFrame
	call GetJoypad
	ldh a, [hJoyPressed]
	and a
	jr z, .loop
	ret

DK_WaitABPlain:
; Waits for A or B (screens without a text box).
.loop
	call DK_GetInput
	and A_BUTTON | B_BUTTON
	jr z, .loop
	ret

DK_WaitAB:
; Waits for A or B with a blinking ▼ in the corner of the text box at the
; bottom, like text does. (The tilemap updates itself while it waits.)
	ld a, 1
	ldh [hBGMapMode], a
	hlcoord 18, 17
	ld [hl], "▼"
	xor a
	ld [wDK_Blink], a
.release
	call DelayFrame
	call .blink
	call GetJoypad
	ldh a, [hJoyDown]
	and a
	jr nz, .release
.loop
	call DelayFrame
	call .blink
	call GetJoypad
	ldh a, [hJoyPressed]
	and A_BUTTON | B_BUTTON
	jr z, .loop
	xor a
	ldh [hBGMapMode], a
	ret

.blink
	ld hl, wDK_Blink
	inc [hl]
	ld a, [hl]
	cp 30
	ret c
	ld [hl], 0
	hlcoord 18, 17
	ld a, [hl]
	cp "▼"
	ld a, "─"
	jr z, .set
	ld a, "▼"
.set
	ld [hl], a
	ret

DK_PlayAgain:
; "Play again?" after the final screen. Returns carry for yes. Not asked
; without enough coins for the smallest bet.
	ld hl, DK_MIN_BET
	call DK_CheckCoins
	jr nc, .ask
	and a
	ret

.ask
	xor a
	ld [wDK_Choice], a ; yes
.redraw
	hlcoord 0, 12
	lb bc, 4, 18
	call Textbox
	hlcoord 1, 14
	ld de, DK_PlayAgainString
	rst PlaceString
	hlcoord 2, 16
	ld de, DK_YesNoString
	rst PlaceString
	ld a, [wDK_Choice]
	and a
	hlcoord 1, 16
	jr z, .cursor
	hlcoord 8, 16
.cursor
	ld [hl], "▶"
	call ApplyTilemapInVBlank
.input
	call DK_GetInput
	bit A_BUTTON_F, a
	jr nz, .chosen
	bit B_BUTTON_F, a
	jr nz, .no
	and D_LEFT | D_RIGHT | D_UP | D_DOWN
	jr z, .input
	ld a, [wDK_Choice]
	xor 1
	ld [wDK_Choice], a
	jr .redraw

.chosen
	ld a, [wDK_Choice]
	and a
	jr nz, .no
	scf
	ret

.no
	and a
	ret

DK_TextLines:
; Text box at the bottom with two lines: de = line 1, bc = line 2.
	push bc
	push de
	hlcoord 0, 12
	lb bc, 4, 18
	call Textbox
	pop de
	hlcoord 1, 14
	rst PlaceString
	pop de
	hlcoord 1, 16
	rst PlaceString
	ret

DK_PrintSigned:
; Prints signed byte a at hl: "-7", "12". With carry set, positives get "+".
	jr nc, .no_plus
	bit 7, a
	jr nz, .no_plus
	and a
	jr z, .no_plus
	ld [hl], "+"
	inc hl
.no_plus
	bit 7, a
	jr z, .positive
	ld [hl], "-"
	inc hl
	cpl
	inc a
.positive
	ld [wTextDecimalByte], a
	ld de, wTextDecimalByte
	lb bc, PRINTNUM_LEFTALIGN | 1, 3
	jmp PrintNum

DK_PrintCoins:
; Coins at hl, right-aligned in 5 digits.
	ld de, wCoins
	lb bc, 2, 5
	jmp PrintNum

DK_NameOf:
; de = nickname of mon a (0-5) in SRAM. SRAM must be open.
	ld hl, sDK_Nicknames
	ld bc, MON_NAME_LENGTH
	rst AddNTimes
	ld d, h
	ld e, l
	ret

DK_RecordOf:
; hl = record of mon a (0-5). SRAM must be open.
	ld hl, sDK_Teams
	ld bc, DK_REC_SIZE
	rst AddNTimes
	ret

DK_RowOf:
; a = screen row of mon a on the draft board (2-4, 6-8).
	cp DRAFT_TEAM_SIZE
	jr c, .team1
	inc a
.team1
	add 2
	ret

DK_LoadMonBaseData:
; Base data for mon a (0-5). Leaves wCurPartySpecies/wCurSpecies/wCurForm
; and wTempMonPersonality/Form set. Opens and closes SRAM.
	push af
	call DK_OpenSRAM
	pop af
	call DK_RecordOf
	ld a, [hli]
	ld [wCurPartySpecies], a
	ld [wCurSpecies], a
	ld a, [hl]
	ld [wTempMonForm], a
	and SPECIESFORM_MASK
	ld [wCurForm], a
	ld de, DK_REC_SIZE - 2 ; personality
	add hl, de
	ld a, [hl]
	ld [wTempMonPersonality], a
	call CloseSRAM
	jmp GetBaseData

DK_GetBST:
; hl = sum of wBaseStats.
	ld hl, 0
	ld de, wBaseStats
	ld c, 6
.loop
	ld a, [de]
	inc de
	add l
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	dec c
	jr nz, .loop
	ret

DK_PlaceString:
; PlaceString with SRAM open for de (opens and closes it).
	push hl
	call DK_OpenSRAM
	pop hl
	rst PlaceString
	jmp CloseSRAM

; Pay to pick first

DK_CoinFlipScreen:
; A coin flip decides who picks first: the box flips between YOU and AI,
; slowing down, and lands on the result.
	call Random
	and 1
	push af
	call DK_OpenSRAM
	pop af
	ld [sDK_PlayerFirst], a
	call CloseSRAM

	call DK_ClearScreen
	ld hl, DK_DraftPals
	call DK_SetPals
	ld de, DK_TitleString
	ld hl, DK_3v3String
	call DK_Header

	; Kingdra
	ld a, KINGDRA
	ld [wCurPartySpecies], a
	ld [wCurSpecies], a
	ld a, PLAIN_FORM
	ld [wCurForm], a
	ld [wTempMonForm], a
	xor a
	ld [wTempMonPersonality], a
	call GetBaseData
	ld bc, wTempMonPersonality
	farcall LoadPokemonPalette
	hlcoord 6, 1
	call PrepMonFrontpic

	; coins
	hlcoord 0, 8
	lb bc, 1, 18
	call Textbox
	hlcoord 1, 9
	ld de, DK_CoinsString
	rst PlaceString
	hlcoord 14, 9
	call DK_PrintCoins

	ld de, DK_CoinFlipString1
	ld bc, DK_CoinFlipString2
	call DK_TextLines
	hlcoord 13, 3
	lb bc, 1, 5
	call Textbox

	; Flip: the face shown alternates; the wait grows each flip. The last
	; flip (even count, starting from the result's opposite) lands on the
	; result.
	call DK_OpenSRAM
	ld a, [sDK_PlayerFirst]
	push af
	call CloseSRAM
	pop af
	xor 1
	ld [wDK_AnimStep], a ; face shown
	ld hl, DK_CoinFlipDelays
.flip
	ld a, [hli]
	and a
	jr z, .landed
	push hl
	push af
	ld a, [wDK_AnimStep]
	xor 1
	ld [wDK_AnimStep], a
	call .face
	call DK_ShowScreen
	ld de, SFX_STOP_SLOT
	call PlaySFX
	pop af
	ld c, a
	call DelayFrames
	pop hl
	jr .flip

.landed
	ld de, SFX_TWINKLE
	call PlaySFX
	ld a, [wDK_AnimStep]
	and a
	ld de, DK_AIFirstString1
	ld bc, DK_AIFirstString2
	jr z, .got_result
	ld de, DK_YouFirstString1
	ld bc, DK_YouFirstString2
.got_result
	call DK_TextLines
	call DK_ShowScreen
	call WaitSFX
	jmp DK_WaitAB

.face
	hlcoord 14, 4
	ld a, " "
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ld a, [wDK_AnimStep]
	and a
	ld de, DK_AIString
	hlcoord 14, 4
	jr z, .place
	ld de, DK_YouCapsString
	hlcoord 15, 4
.place
	rst PlaceString
	ret

DK_CoinFlipDelays:
; frames per flip; an odd count of flips, so it lands on the result
	db 3, 3, 3, 3, 4, 4, 5, 6, 7, 9, 11, 14, 18, 24, 32
	db 0

; The draft

DK_DraftScreen:
	call DK_OpenSRAM
	xor a
	ld [sDK_PickNum], a
	ld [sDK_Cursor], a
	ld hl, sDK_Owners
	ld bc, DRAFT_TEAM_SIZE * 2
	rst ByteFill
	call CloseSRAM

.next_pick
	call DK_OpenSRAM
	ld a, [sDK_PickNum]
	cp DRAFT_TEAM_SIZE * 2
	jmp nc, CloseSRAM
	; whose pick?
	ld c, a
	ld a, [sDK_PlayerFirst]
	and a
	ld hl, DK_PickOrderAIFirst
	jr z, .got_order
	ld hl, DK_PickOrderYouFirst
.got_order
	ld b, 0
	add hl, bc
	ld a, [hl]
	call CloseSRAM
	cp DK_YOU
	jp z, .player_pick

	; AI pick
	ld hl, DK_AIPicksString
	call DK_DrawBoard
	call DK_ShowScreen
	call DK_AIChoose
	ld [wDK_InfoMon], a
	ld c, DK_AI
	call DK_SetOwner
	ld hl, DK_AIPicksString
	call DK_DrawBoard
	call DK_OpenSRAM
	ld a, [wDK_InfoMon]
	call DK_NameOf
	ld h, d
	ld l, e
	ld de, wStringBuffer2
	ld bc, MON_NAME_LENGTH
	rst CopyBytes
	call CloseSRAM
	ld de, DK_AIDraftedString
	ld bc, wStringBuffer2
	call DK_TextLines
	call DK_ShowScreen
	call DK_WaitAB
	call DK_NextPick
	jmp .next_pick

.player_pick
	; cursor on a free mon
	call DK_FixCursor
.redraw
	ld hl, DK_YourPickString
	call DK_DrawBoard
	call DK_GetCursor
	call DK_DrawInfo
	call DK_ShowScreen
.input
	call DK_GetInput
	bit A_BUTTON_F, a
	jr nz, .draft_it
	bit SELECT_F, a
	jr nz, .rules
	bit D_UP_F, a
	jr nz, .up
	bit D_DOWN_F, a
	jr z, .input
	ld c, 1
	jr .move
.up
	ld c, -1
.move
	call DK_OpenSRAM
	ld a, [sDK_Cursor]
	add c
	cp DRAFT_TEAM_SIZE * 2
	jr c, .in_range
	ld a, 0
	bit 7, c
	jr z, .in_range
	ld a, DRAFT_TEAM_SIZE * 2 - 1
.in_range
	ld [sDK_Cursor], a
	call CloseSRAM
	jr .redraw

.rules
	call DK_RulesScreen
	jr .redraw

.draft_it
	call DK_GetCursor
	ld [wDK_InfoMon], a
	call DK_OwnerOf
	and a
	jr nz, .input ; already drafted
	ld a, [wDK_InfoMon]
	ld c, DK_YOU
	call DK_SetOwner
	call DK_NextPick
	jmp .next_pick

DK_PickOrderYouFirst:
	db DK_YOU, DK_AI, DK_AI, DK_YOU, DK_YOU, DK_AI
DK_PickOrderAIFirst:
	db DK_AI, DK_YOU, DK_YOU, DK_AI, DK_AI, DK_YOU

DK_NextPick:
	call DK_OpenSRAM
	ld hl, sDK_PickNum
	inc [hl]
	jmp CloseSRAM

DK_GetCursor:
	call DK_OpenSRAM
	ld a, [sDK_Cursor]
	push af
	call CloseSRAM
	pop af
	ret

DK_SetOwner:
; Owner c for mon a.
	push af
	call DK_OpenSRAM
	pop af
	ld hl, sDK_Owners
	ld e, a
	ld d, 0
	add hl, de
	ld [hl], c
	jmp CloseSRAM

DK_FixCursor:
; Moves the cursor down to the next free mon.
	call DK_OpenSRAM
	ld b, DRAFT_TEAM_SIZE * 2
.loop
	ld a, [sDK_Cursor]
	ld e, a
	ld d, 0
	ld hl, sDK_Owners
	add hl, de
	ld a, [hl]
	and a
	jmp z, CloseSRAM
	ld a, e
	inc a
	cp DRAFT_TEAM_SIZE * 2
	jr c, .ok
	xor a
.ok
	ld [sDK_Cursor], a
	dec b
	jr nz, .loop
	jmp CloseSRAM

DK_AIChoose:
; Returns in a the House's pick. First choice is the lead (first mon of a
; team) that should win the opening 1v1 (DK_FavoredLead), while it's free.
; Otherwise the free mon with the best base stat total plus a little luck
; (0-63).
	call DK_FavoredLead
	cp -1
	jr z, .by_bst
	ld b, a
	push bc
	call DK_OwnerOf
	pop bc
	and a
	ld a, b
	ret z ; still free

.by_bst
	xor a
	ld [wDK_BestScore], a
	ld [wDK_BestScore + 1], a
	ld [wDK_Best], a
	ld [wDK_AIIndex], a
.loop
	ld a, [wDK_AIIndex]
	call DK_OwnerOf
	and a
	jr nz, .next
	ld a, [wDK_AIIndex]
	call DK_LoadMonBaseData
	call DK_GetBST
	ld a, 64
	call RandomRange
	add l
	ld l, a
	jr nc, .no_carry
	inc h
.no_carry
	ld a, [wDK_BestScore]
	cp h
	jr c, .better
	jr nz, .next
	ld a, [wDK_BestScore + 1]
	cp l
	jr nc, .next
.better
	ld a, h
	ld [wDK_BestScore], a
	ld a, l
	ld [wDK_BestScore + 1], a
	ld a, [wDK_AIIndex]
	ld [wDK_Best], a
.next
	ld hl, wDK_AIIndex
	inc [hl]
	ld a, [hl]
	cp DRAFT_TEAM_SIZE * 2
	jr c, .loop
	ld a, [wDK_Best]
	ret

DK_FavoredLead:
; The two leads (Team 1's first mon, Team 2's first mon) open the battle
; against each other. Returns in a the one that should win that 1v1 (0 or
; DRAFT_TEAM_SIZE), or -1 if neither does. A lead scores a point for being
; faster (its real Lv50 Speed, with Choice Scarf, Iron Ball and Lagging
; Tail) and a point for a type super effective against the other lead.
; More points wins; on a tie, the faster one; on a Speed tie, neither.
	xor a
	call DK_LeadInfo
	ld a, h
	ld [wDK_LeadSpeed], a
	ld a, l
	ld [wDK_LeadSpeed + 1], a
	ld a, b
	ld [wDK_LeadTypes], a
	ld a, c
	ld [wDK_LeadTypes + 1], a
	ld a, DRAFT_TEAM_SIZE
	call DK_LeadInfo
	ld a, h
	ld [wDK_LeadSpeed + 2], a
	ld a, l
	ld [wDK_LeadSpeed + 3], a
	ld a, b
	ld [wDK_LeadTypes + 2], a
	ld a, c
	ld [wDK_LeadTypes + 3], a

	; d = Team 1 lead's points, e = Team 2 lead's
	ld de, 0
	; Speed: Team 2's - Team 1's
	ld a, [wDK_LeadSpeed + 3]
	ld hl, wDK_LeadSpeed + 1
	sub [hl]
	ld c, a
	ld a, [wDK_LeadSpeed + 2]
	dec hl
	sbc [hl]
	ld b, a ; bc = difference, carry if Team 1 is faster
	jr c, .team1_faster
	or c
	jr z, .speed_done ; tie
	inc e
	jr .speed_done
.team1_faster
	inc d
.speed_done
	push bc ; keep the Speed result for a tie

	; types: Team 1's lead attacking Team 2's, then the other way
	push de
	ld a, [wDK_LeadTypes + 2]
	ld d, a
	ld a, [wDK_LeadTypes + 3]
	ld e, a
	ld a, [wDK_LeadTypes]
	ld b, a
	ld a, [wDK_LeadTypes + 1]
	ld c, a
	call DK_SuperEffective
	pop de
	jr nc, .team1_not_se
	inc d
.team1_not_se
	push de
	ld a, [wDK_LeadTypes]
	ld d, a
	ld a, [wDK_LeadTypes + 1]
	ld e, a
	ld a, [wDK_LeadTypes + 2]
	ld b, a
	ld a, [wDK_LeadTypes + 3]
	ld c, a
	call DK_SuperEffective
	pop de
	jr nc, .team2_not_se
	inc e
.team2_not_se
	pop bc

	ld a, d
	cp e
	jr c, .team2
	jr nz, .team1
	; same points: the faster one
	bit 7, b
	jr nz, .team1
	ld a, b
	or c
	jr nz, .team2
	ld a, -1
	ret
.team1
	xor a
	ret
.team2
	ld a, DRAFT_TEAM_SIZE
	ret

DK_LeadInfo:
; For mon a: hl = its Speed at Lv50 (with its DVs, nature and speed item),
; b and c = its types.
	push af
	call DK_LoadMonBaseData ; also wTempMonPersonality (nature)
	call DK_OpenSRAM
	pop af
	call DK_RecordOf
	inc hl
	inc hl
	ld a, [hl] ; item
	ld [wDK_LeadItem], a
	ld de, 5 ; DVs
	add hl, de
	ld de, wTempMonDVs
	ld bc, 3
	rst CopyBytes
	call CloseSRAM
	ld a, DRAFT_LEVEL
	ld [wCurPartyLevel], a
	ld hl, wTempMon + MON_EVS - 1
	lb bc, 0, STAT_SPD ; no EVs, like the battle
	farcall CalcPkmnStatC
	ldh a, [hMultiplicand + 1]
	ld h, a
	ldh a, [hMultiplicand + 2]
	ld l, a
	ld a, [wDK_LeadItem]
	cp CHOICE_SCARF
	jr nz, .not_scarf
	ld d, h
	ld e, l
	srl d
	rr e
	add hl, de ; x1.5
.not_scarf
	cp IRON_BALL
	jr nz, .not_iron_ball
	srl h
	rr l ; x0.5
.not_iron_ball
	cp LAGGING_TAIL
	jr nz, .got_speed
	ld hl, 0 ; always moves last
.got_speed
	ld a, [wBaseType1]
	ld b, a
	ld a, [wBaseType2]
	ld c, a
	ret

DK_SuperEffective:
; Returns carry if attacking type b or c is super effective against a mon
; with types d and e (the normal type chart, no abilities).
	push bc
	ld a, b
	call DK_TypeEffect
	pop bc
	ret c
	ld a, c
	; fallthrough
DK_TypeEffect:
; Returns carry if attacking type a is super effective (2x or 4x) against
; types d and e.
	ld b, a
	ld c, 0 ; +1 per 2x, -1 per 0.5x, very negative if immune
	ld hl, TypeMatchups
.loop
	call .next_byte
	cp $ff
	jr z, .done
	cp $fe ; (Foresight marker: the rest counts too)
	jr z, .loop
	cp b
	jr nz, .skip_two
	call .next_byte
	cp d
	jr z, .match
	cp e
	jr nz, .skip_one
.match
	call .next_byte
	cp SUPER_EFFECTIVE
	jr nz, .not_super
	inc c
	jr .loop
.not_super
	cp NO_EFFECT
	jr nz, .not_immune
	ld c, $c0
	jr .loop
.not_immune
	dec c ; not very effective
	jr .loop
.skip_two
	inc hl
.skip_one
	inc hl
	jr .loop
.done
	; carry if c is 1-$7f
	ld a, c
	dec a
	cp $7f
	ret

.next_byte
	ld a, BANK(TypeMatchups)
	call GetFarByte
	inc hl
	ret

DK_DrawBoard:
; The two teams, header with hl = right string.
	push hl
	call DK_ClearScreen
	ld hl, DK_DraftPals
	call DK_SetPals
	ld hl, DK_PickNumTemplate
	ld de, wStringBuffer3
	ld bc, DK_PickNumTemplateEnd - DK_PickNumTemplate
	rst CopyBytes
	call DK_OpenSRAM
	ld a, [sDK_PickNum]
	inc a
	add "0"
	ld [wStringBuffer3 + 5], a
	call CloseSRAM
	pop hl
	ld de, wStringBuffer3
	call DK_Header

	xor a
	call DK_DrawTeamBand
	ld a, 1
	call DK_DrawTeamBand

	xor a
.loop
	push af
	call DK_DrawBoardRow
	pop af
	inc a
	cp DRAFT_TEAM_SIZE * 2
	jr c, .loop
	ret

DK_PickNumTemplate:
	db "Pick ?/6@"
DK_PickNumTemplateEnd:

DK_DrawTeamBand:
; Band for team a (0 or 1) on row 1 or 5: " Class Name"
	push af
	ld b, 1
	and a
	ld a, DK_PAL_TEAM1
	jr z, .got
	ld b, 5
	ld a, DK_PAL_TEAM2
.got
	push bc
	call DK_Band
	pop bc
	pop af
	push bc
	call DK_TrainerString
	pop bc
	ld a, b
	hlcoord 1, 0
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	ld de, wStringBuffer3
	rst PlaceString
	ret

DK_TrainerString:
; wStringBuffer3 = "Class Name" for team a.
	push af
	call DK_OpenSRAM
	pop af
	push af
	ld hl, sDK_TrainerClasses
	ld e, a
	ld d, 0
	add hl, de
	ld c, [hl]
	call CloseSRAM
	farcall GetTrainerClassName ; wStringBuffer1
	ld hl, wStringBuffer1
	ld de, wStringBuffer3
.copy_class
	ld a, [hli]
	cp "@"
	jr z, .space
	ld [de], a
	inc de
	jr .copy_class
.space
	ld a, " "
	ld [de], a
	inc de
	pop af
	push de
	call DK_OpenSRAM_A
	pop de
	ld hl, sDK_TrainerNames
	ld bc, NAME_LENGTH
	rst AddNTimes
.copy_name
	ld a, [hli]
	ld [de], a
	inc de
	cp "@"
	jr nz, .copy_name
	jmp CloseSRAM

DK_DrawBoardRow:
; Mon a: cursor, name, owner tag.
	ld [wDK_AIIndex], a
	call DK_RowOf
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	ld a, l
	ld [wDK_RowPtr], a
	ld a, h
	ld [wDK_RowPtr + 1], a
	; cursor
	call DK_GetCursor
	ld b, a
	ld a, [wDK_AIIndex]
	cp b
	jr nz, .no_cursor
	call .row
	inc hl
	ld [hl], "▶"
.no_cursor
	; name
	call DK_OpenSRAM
	ld a, [wDK_AIIndex]
	call DK_NameOf
	call .row
	inc hl
	inc hl
	rst PlaceString
	ld a, [wDK_AIIndex]
	ld e, a
	ld d, 0
	ld hl, sDK_Owners
	add hl, de
	ld a, [hl]
	ld [wDK_RowOwnerTmp], a
	call CloseSRAM
	ld a, [wDK_RowOwnerTmp]
	and a
	ret z
	; drafted: dim name and a tag
	call .row
	inc hl
	inc hl
	ld a, DK_PAL_DIM
	ld c, MON_NAME_LENGTH - 1
	call DK_SetAttr
	ld a, [wDK_RowOwnerTmp]
	cp DK_YOU
	jr nz, .ai
	call .row
	ld de, 15
	add hl, de
	ld a, DK_PAL_YOU
	ld c, 5
	call DK_SetAttr
	call .row
	ld de, 16
	add hl, de
	ld de, DK_YouTagString
	rst PlaceString
	ret

.ai
	call .row
	ld de, 15
	add hl, de
	ld a, DK_PAL_DIM
	ld c, 5
	call DK_SetAttr
	call .row
	ld de, 15
	add hl, de
	ld de, DK_AITagString
	rst PlaceString
	ret

.row
	ld a, [wDK_RowPtr]
	ld l, a
	ld a, [wDK_RowPtr + 1]
	ld h, a
	ret

DK_DrawInfo:
; Info panel for mon a: band, pic, types, BST, moves, ability, item.
	ld [wDK_InfoMon], a
	; band in the team's color
	cp DRAFT_TEAM_SIZE
	ld a, DK_PAL_TEAM1
	jr c, .got_pal
	ld a, DK_PAL_TEAM2
.got_pal
	ld b, 9
	call DK_Band
	ld a, [wDK_InfoMon]
	call DK_OpenSRAM_A
	call DK_NameOf
	hlcoord 1, 9
	rst PlaceString
	call CloseSRAM
	hlcoord 11, 9
	ld de, DK_RulesHintString
	rst PlaceString

	ld a, [wDK_InfoMon]
	call DK_LoadMonBaseData
	; pic
	ld bc, wTempMonPersonality
	farcall LoadPokemonPalette
	hlcoord 0, 10
	call PrepMonFrontpic

	; types
	ld a, [wBaseType1]
	ld de, vTiles2 tile DK_TYPE1_TILE
	ld hl, wBGPals1 palette DK_PAL_TYPE1 + 6
	call DK_LoadTypeIcon
	hlcoord 8, 10
	ld a, DK_TYPE1_TILE
	ld b, DK_PAL_TYPE1
	call DK_PlaceTypeIcon
	ld a, [wBaseType2]
	ld b, a
	ld a, [wBaseType1]
	cp b
	jr z, .one_type
	ld a, b
	ld de, vTiles2 tile DK_TYPE2_TILE
	ld hl, wBGPals1 palette DK_PAL_TYPE2 + 6
	call DK_LoadTypeIcon
	hlcoord 12, 10
	ld a, DK_TYPE2_TILE
	ld b, DK_PAL_TYPE2
	call DK_PlaceTypeIcon
.one_type

	; level and BST
	hlcoord 8, 11
	ld de, DK_LevelBSTString
	rst PlaceString
	call DK_GetBST
	ld a, h
	ld [wDK_TempScore], a
	ld a, l
	ld [wDK_TempScore + 1], a
	hlcoord 16, 11
	ld de, wDK_TempScore
	lb bc, PRINTNUM_LEFTALIGN | 2, 3
	call PrintNum

	; moves
	ld c, 0
.moves
	push bc
	ld a, [wDK_InfoMon]
	call DK_OpenSRAM_A
	call DK_RecordOf
	ld de, 3
	add hl, de
	pop bc
	push bc
	ld b, 0
	add hl, bc
	ld a, [hl]
	push af
	call CloseSRAM
	pop af
	and a
	jr z, .next_move
	ld [wNamedObjectIndex], a
	call GetMoveName
	pop bc
	push bc
	hlcoord 8, 12
	ld a, c
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	ld de, wStringBuffer1
	rst PlaceString
.next_move
	pop bc
	inc c
	ld a, c
	cp NUM_MOVES
	jr c, .moves

	; ability
	ld hl, wTempMonPersonality
	ld a, [wCurPartySpecies]
	ld c, a
	call GetAbility
	farcall BufferAbility
	ld de, wStringBuffer1
	ld b, 17
	call DK_PlaceFitted

	; item
	ld a, [wDK_InfoMon]
	call DK_OpenSRAM_A
	call DK_RecordOf
	inc hl
	inc hl
	ld a, [hl]
	push af
	call CloseSRAM
	pop af
	hlcoord 8, 16
	and a
	jr z, .no_item
	ld [wNamedObjectIndex], a
	push hl
	call GetItemName
	pop hl
	ld de, wStringBuffer1
	rst PlaceString
	ret
.no_item
	ld de, DK_NoItemString
	rst PlaceString
	ret

DK_PlaceFitted:
; Places string de on row b at column 8, or further left if it would run
; past the right edge (long ability names like "Neutralizing Gas" go under
; the pic; it ends on row 16).
	push bc
	push de
	ld hl, wStringBuffer4
	rst PlaceString
	ld a, c
	sub LOW(wStringBuffer4)
	ld c, a
	ld a, SCREEN_WIDTH
	sub c
	cp 8
	jr c, .got_col
	ld a, 8
.got_col
	ld c, a
	pop de
	pop af ; row
	push bc
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	pop bc
	ld b, 0
	add hl, bc
	rst PlaceString
	ret

DK_OpenSRAM_A:
; DK_OpenSRAM, keeping a.
	push af
	call DK_OpenSRAM
	pop af
	ret

DK_LoadTypeIcon:
; Loads the icon for type a to de and its color to the BG palette color at hl.
	push af
	push hl
	ld hl, TypeIconGFX
	ld bc, 4 * LEN_1BPP_TILE
	rst AddNTimes
	push de
	ld d, h
	ld e, l
	pop hl
	lb bc, BANK(TypeIconGFX), 4
	call Request1bpp
	pop de
	pop af
	ld hl, TypeIconPals
	add a
	ld c, a
	ld b, 0
	add hl, bc
	ld a, BANK(TypeIconPals)
	call GetFarWord
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld a, l
	ld [de], a
	inc de
	ld a, h
	ld [de], a
	pop af
	ldh [rSVBK], a
	ret

DK_PlaceTypeIcon:
; 4 tiles from a at hl, palette b.
	push bc
	ld c, 4
.loop
	ld [hli], a
	inc a
	dec c
	jr nz, .loop
	dec hl
	dec hl
	dec hl
	dec hl
	pop bc
	ld a, b
	ld c, 4
	jmp DK_SetAttr

; Scoring rules (SELECT on the draft board)

DK_RulesScreen:
	call DK_ClearScreen
	ld hl, DK_ResultPals
	call DK_SetPals
	ld de, DK_ScoringString
	ld hl, DK_BackString
	call DK_Header
	ld hl, DK_RulesLines
	ld a, 2
	ld [wDK_RowY], a
.loop
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	or e
	jr z, .done
	push hl
	ld a, [wDK_RowY]
	hlcoord 1, 0
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	rst PlaceString
	ld hl, wDK_RowY
	inc [hl]
	inc [hl]
	pop hl
	jr .loop
.done
	; penalties in red
	hlcoord 14, 12
	ld a, DK_PAL_RED
	ld c, 6
	call DK_SetAttr
	hlcoord 14, 14
	ld a, DK_PAL_RED
	ld c, 6
	call DK_SetAttr
	call DK_ShowScreen
	jmp DK_WaitABPlain

DK_RulesLines:
	dw .damage, .status, .crit, .full_hp, .win, .faint, .confusion, .ko, 0
.damage    db "Damage     25%: +1@"
.status    db "Status     each +1@"
.crit      db "Crit       each +1@"
.full_hp   db "Full-HP KO      +1@"
.win       db "Winning team    +1@"
.faint     db "Fainted         -1@"
.confusion db "Conf. self-KO   -6@"
.ko        db "KO              +6@"

; Lineups and bet

DK_BetScreen:
; Any bet from DK_MIN_BET up to all of the player's coins.
	call DK_DrawLineups
	ld a, [wCoins]
	ld [wDK_MaxBet], a
	ld a, [wCoins + 1]
	ld [wDK_MaxBet + 1], a
	ld hl, DK_MIN_BET
	call DK_SetBet

.redraw
	call DK_BetText
	call DK_ShowScreen
.input
	call DK_GetInput
	ld hl, DK_BET_STEP
	bit D_RIGHT_F, a
	jr nz, .more
	bit D_LEFT_F, a
	jr nz, .less
	ld hl, DK_BET_BIG_STEP
	bit D_UP_F, a
	jr nz, .more
	bit D_DOWN_F, a
	jr nz, .less
	bit SELECT_F, a
	jr nz, .all_in
	bit A_BUTTON_F, a
	jr nz, .confirm
	jr .input

.more
	ld d, h
	ld e, l
	call DK_GetBet
	add hl, de
	call DK_SetBet
	jr .redraw

.less
	ld d, h
	ld e, l
	call DK_GetBet
	ld a, l
	sub e
	ld l, a
	ld a, h
	sbc d
	ld h, a
	jr nc, .less_ok
	ld hl, 0 ; DK_SetBet raises it to the smallest bet
.less_ok
	call DK_SetBet
	jr .redraw

.all_in
	ld a, [wDK_MaxBet]
	ld h, a
	ld a, [wDK_MaxBet + 1]
	ld l, a
	call DK_SetBet
	jr .redraw

.confirm
	call DK_OpenSRAM
	ld a, [wDK_BetAmount]
	ld [sDK_Bet], a
	ld a, [wDK_BetAmount + 1]
	ld [sDK_Bet + 1], a
	call CloseSRAM
	ld bc, wDK_BetAmount
	farcall TakeCoins
	; the coins left, and the bet stays on screen
	hlcoord 14, 10
	ld bc, 5
	ld a, " "
	rst ByteFill
	hlcoord 14, 10
	call DK_PrintCoins
	hlcoord 0, 12
	lb bc, 4, 18
	call Textbox
	call DK_GetBet
	call DK_SetNum
	hlcoord 1, 13
	ld de, DK_YourBetString
	ld bc, DK_CoinsString2
	call DK_PlaceWithNum
	hlcoord 1, 15
	ld de, DK_BattleStartString1
	rst PlaceString
	hlcoord 1, 16
	ld de, DK_BattleStartString2
	rst PlaceString
	call DK_ShowScreen
	jmp DK_WaitAB

DK_GetBet:
	ld a, [wDK_BetAmount]
	ld h, a
	ld a, [wDK_BetAmount + 1]
	ld l, a
	ret

DK_SetBet:
; wDK_BetAmount = hl, kept between DK_MIN_BET and wDK_MaxBet.
	ld a, h
	and a
	jr nz, .not_low
	ld a, l
	cp DK_MIN_BET
	jr nc, .not_low
	ld hl, DK_MIN_BET
.not_low
	ld a, [wDK_MaxBet + 1]
	sub l
	ld a, [wDK_MaxBet]
	sbc h
	jr nc, .store
	ld a, [wDK_MaxBet]
	ld h, a
	ld a, [wDK_MaxBet + 1]
	ld l, a
.store
	ld a, h
	ld [wDK_BetAmount], a
	ld a, l
	ld [wDK_BetAmount + 1], a
	ret

DK_GetSavedBet:
; hl = the bet placed this round.
	call DK_OpenSRAM
	ld a, [sDK_Bet]
	ld h, a
	ld a, [sDK_Bet + 1]
	ld l, a
	jmp CloseSRAM

DK_BetText:
	hlcoord 0, 12
	lb bc, 4, 18
	call Textbox
	hlcoord 1, 13
	ld de, DK_BetString
	rst PlaceString
	hlcoord 5, 13
	ld [hl], "◀"
	hlcoord 13, 13
	ld [hl], "▶"
	hlcoord 7, 13
	ld de, wDK_BetAmount
	lb bc, 2, 5
	call PrintNum
	; even money: a win pays twice the bet
	call DK_GetBet
	call DK_SetNumDouble
	hlcoord 1, 14
	ld de, DK_WinPaysString
	ld bc, DK_EmptyString
	call DK_PlaceWithNum
	hlcoord 1, 15
	ld de, DK_BetHelpString1
	rst PlaceString
	hlcoord 1, 16
	ld de, DK_BetHelpString2
	rst PlaceString
	ret

DK_PlaceWithNum:
; At hl: string de, then the number in wDK_Num, then string bc.
	push bc
	rst PlaceString
	ld h, b
	ld l, c
	ld de, wDK_Num
	lb bc, PRINTNUM_LEFTALIGN | 3, 6
	call PrintNum
	pop de
	rst PlaceString
	ret

DK_SetNum:
; wDK_Num = hl.
	xor a
	ld [wDK_Num], a
	jr DK_SetNumLow

DK_SetNumDouble:
; wDK_Num = 2 * hl: a win pays even money, and with up to 50,000 coins bet
; that needs a third byte.
	xor a
	add hl, hl
	adc a
	ld [wDK_Num], a
DK_SetNumLow:
	ld a, h
	ld [wDK_Num + 1], a
	ld a, l
	ld [wDK_Num + 2], a
	ret

DK_DrawLineups:
	call DK_ClearScreen
	ld hl, DK_LineupPals
	call DK_SetPals
	ld de, DK_LineupsString
	ld hl, DK_PlaceBetString
	call DK_Header
	ld b, 1
	ld a, DK_PAL_YOU_BAND
	call DK_Band
	hlcoord 1, 1
	ld de, DK_YouString
	rst PlaceString
	ld b, 5
	ld a, DK_PAL_AI_BAND
	call DK_Band
	hlcoord 1, 5
	ld de, DK_HouseString
	rst PlaceString
	; the mons, by owner
	ld a, DK_YOU
	ld b, 2
	call DK_ListOwnerMons
	ld a, DK_AI
	ld b, 6
	call DK_ListOwnerMons
	; coins
	hlcoord 0, 9
	lb bc, 1, 18
	call Textbox
	hlcoord 1, 10
	ld de, DK_CoinsString
	rst PlaceString
	hlcoord 14, 10
	jmp DK_PrintCoins

DK_ListOwnerMons:
; Lists owner a's mons from row b: name, and their trainer's name in the
; team color.
	ld [wDK_RowOwner], a
	ld a, b
	ld [wDK_RowY], a
	xor a
	ld [wDK_AIIndex], a
.loop
	ld a, [wDK_AIIndex]
	call DK_OwnerOf
	ld b, a
	ld a, [wDK_RowOwner]
	cp b
	jr nz, .next
	ld a, [wDK_RowY]
	hlcoord 1, 0
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	push hl
	call DK_OpenSRAM
	ld a, [wDK_AIIndex]
	call DK_NameOf
	pop hl
	push hl
	rst PlaceString
	pop hl
	ld de, 11
	add hl, de
	ld a, [wDK_AIIndex]
	cp DRAFT_TEAM_SIZE
	ld a, DK_PAL_T1_TEXT
	ld e, 0
	jr c, .got_team
	ld a, DK_PAL_T2_TEXT
	ld e, 1
.got_team
	push de
	push hl
	ld c, DK_LINEUP_NAME_TILES
	call DK_SetAttr
	pop hl
	pop de
	push hl
	; expand the name (ngrams) into a buffer, then copy at most
	; DK_LINEUP_NAME_TILES tiles of it
	ld a, e
	ld hl, sDK_TrainerNames
	ld bc, NAME_LENGTH
	rst AddNTimes
	ld d, h
	ld e, l
	ld hl, wStringBuffer4
	rst PlaceString
	call CloseSRAM
	ld a, c
	sub LOW(wStringBuffer4)
	cp DK_LINEUP_NAME_TILES
	jr c, .short
	ld a, DK_LINEUP_NAME_TILES
.short
	ld c, a
	ld b, 0
	pop de
	ld hl, wStringBuffer4
	and a
	jr z, .no_name
	rst CopyBytes
.no_name
	ld hl, wDK_RowY
	inc [hl]
.next
	ld hl, wDK_AIIndex
	inc [hl]
	ld a, [hl]
	cp DRAFT_TEAM_SIZE * 2
	jr c, .loop
	ret

DK_Battle:
	; Scoring and battle as in Special_DraftKingdrasBattle, with the teams
	; already drafted. No battle transition (its red Poke Ball squares over
	; the map): this screen fades to white and the versus screen comes up
	; (see DK_StartWithoutTransition).
	farcall FadeOutPalettes
	call EnableSpriteUpdates
	jmp DK_RunBattle

DK_StartWithoutTransition:
; Called from FindFirstAliveMonAndStartBattle instead of DoBattleTransition
; in a draft battle. Leaves things the way the transition does (BG map
; anchored at the top left, no scrolling or LY effects, the battle's WRAM
; bank), with the screen still faded to white.
	xor a
	ldh [hBGMapMode], a
	ldh [hLCDCPointer], a
	ldh [hLYOverrideStart], a
	ldh [hLYOverrideEnd], a
	ldh [hSCX], a
	ldh [hSCY], a
	ldh [hBGMapAddress], a
	ld [wBGMapAnchor], a
	ld a, HIGH(vBGMap0)
	ldh [hBGMapAddress + 1], a
	ld [wBGMapAnchor + 1], a
	ld a, SCREEN_HEIGHT_PX
	ldh [hWY], a
	; white, like the screen it faded from
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, wBGPals1
	ld bc, 8 palettes
	ld a, $ff ; RGB 31, 31, 31
	rst ByteFill
	pop af
	ldh [rSVBK], a
	ld hl, rIE
	res LCD_STAT, [hl]
	call DelayFrame
	ld a, BANK(wEnemyMon)
	ldh [rSVBK], a
	ret

; Versus screen (called from BattleIntro at the start of the battle, in
; place of the trainers sliding in): both trainers, a big "VS" and the
; sponsor. Then the battle cuts straight to the mons.

DK_VS_PAL_SPONSOR EQU 0 ; gold on navy
DK_VS_PAL_TEAM1   EQU 1
DK_VS_PAL_TEAM2   EQU 2
DK_VS_PAL_PIC1    EQU 3
DK_VS_PAL_PIC2    EQU 4
DK_VS_PAL_VS      EQU 5
DK_VS_PAL_SMALL   EQU 6 ; white on navy

DK_VS_PIC1_TILE EQU $00
DK_VS_PIC2_TILE EQU $31
DK_VS_VS_TILE   EQU $62

DK_VS_HOLD      EQU 150 ; frames the finished screen stays up
DK_VS_MIN_HOLD  EQU 40  ; frames before A or B can cut it short

DK_VersusScreen:
	xor a
	ldh [hBGMapMode], a
	ldh [hSCX], a
	ldh [hSCY], a
	ld a, SCREEN_HEIGHT_PX
	ldh [hWY], a
	ldh [rWY], a
	call DK_LoadFonts
	call DK_ClearScreen
	ld hl, DK_VersusPals
	call DK_SetPals

	; trainer pics: Team 1 on the left, mirrored to face Team 2
	call DK_OpenSRAM
	ld a, [sDK_TrainerClasses]
	ld [wTrainerClass], a
	call CloseSRAM
	ld de, vTiles2 tile DK_VS_PIC1_TILE
	farcall GetTrainerPic
	call DK_OpenSRAM
	ld a, [sDK_TrainerClasses + 1]
	ld [wTrainerClass], a
	call CloseSRAM
	ld de, vTiles2 tile DK_VS_PIC2_TILE
	farcall GetTrainerPic
	ld de, DK_VersusGFX
	ld hl, vTiles2 tile DK_VS_VS_TILE
	lb bc, BANK(DK_VersusGFX), (DK_VersusGFXEnd - DK_VersusGFX) / LEN_2BPP_TILE
	call Request2bpp
	xor a
	ldh [hBGMapMode], a

	call DK_OpenSRAM
	ld a, [sDK_TrainerClasses]
	ld de, wBGPals1 palette DK_VS_PAL_PIC1 + 2
	call DK_LoadTrainerColors
	call DK_OpenSRAM
	ld a, [sDK_TrainerClasses + 1]
	ld de, wBGPals1 palette DK_VS_PAL_PIC2 + 2
	call DK_LoadTrainerColors

	ld a, 1
	ld [wBoxAlignment], a ; right-aligned = columns mirrored
	ld a, DK_VS_PIC1_TILE
	ldh [hGraphicStartTile], a
	hlcoord 1, 1
	lb bc, 7, 7
	predef PlaceGraphic
	xor a
	ld [wBoxAlignment], a
	hlcoord 1, 1
	ld a, DK_VS_PAL_PIC1 | X_FLIP
	call .pic_attrs
	ld a, DK_VS_PIC2_TILE
	ldh [hGraphicStartTile], a
	hlcoord 12, 1
	lb bc, 7, 7
	predef PlaceGraphic
	hlcoord 12, 1
	ld a, DK_VS_PAL_PIC2
	call .pic_attrs

	; names on their team colors
	ld b, 9
	ld a, DK_VS_PAL_TEAM1
	call DK_Band
	xor a
	call DK_TrainerString
	hlcoord 1, 9
	ld de, wStringBuffer3
	rst PlaceString
	ld b, 10
	ld a, DK_VS_PAL_TEAM2
	call DK_Band
	ld a, 1
	call DK_TrainerString
	ld de, wStringBuffer3
	hlcoord 19, 10
	call DK_PlaceRightAligned
	call DK_ShowScreen
	ld c, 20
	call .wait
	jr nz, .done

	; VS
	ld a, DK_VS_VS_TILE
	ldh [hGraphicStartTile], a
	hlcoord 8, 3
	lb bc, 4, 2
	predef PlaceGraphic
	hlcoord 8, 3
	ld a, DK_VS_PAL_VS
	ld c, 4
	call DK_SetAttr
	hlcoord 8, 4
	ld a, DK_VS_PAL_VS
	ld c, 4
	call DK_SetAttr
	call ApplyAttrAndTilemapInVBlank
	ld de, SFX_STRENGTH
	call PlaySFX
	ld c, 24
	call .wait
	jr nz, .done

	; the sponsor
	ld a, DK_VS_PAL_SPONSOR
	ld b, 13
	call DK_Band
	ld a, DK_VS_PAL_SMALL
	ld b, 14
	call DK_Band
	ld a, DK_VS_PAL_SPONSOR
	ld b, 15
	call DK_Band
	ld a, DK_VS_PAL_SPONSOR
	ld b, 16
	call DK_Band
	ld de, DK_SponsoredByString
	ld b, 14
	call DK_PlaceCentered
	ld de, DK_SponsorString
	ld b, 15
	call DK_PlaceCentered
	call ApplyAttrAndTilemapInVBlank
	ld de, SFX_SHINE
	call PlaySFX
	ld c, DK_VS_MIN_HOLD
	call .wait
	jr nz, .done
	ld c, DK_VS_HOLD - DK_VS_MIN_HOLD
	ld b, A_BUTTON | B_BUTTON
	call .wait_or_button

.done
	; Cut to a blank white screen; the battle draws the mons from here.
	; White palettes too, so the battle's own attributes (set before its
	; palettes) don't flash in this screen's colors.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, wBGPals1
	ld bc, 8 palettes
	ld a, $ff ; RGB 31, 31, 31
	rst ByteFill
	pop af
	ldh [rSVBK], a
	call DK_ClearScreen
	jmp DK_ShowScreen

.wait
; Waits c frames. Returns nz if Start began skipping the battle.
	ld b, 0
.wait_or_button
; Same, but also stops early when a button in b is held.
	call CheckDraftSkip
	ret nz
	call DelayFrame
	ldh a, [hJoypadDown]
	and b
	jr nz, .button
	dec c
	jr nz, .wait_or_button
	xor a
	ret
.button
	xor a
	ret

.pic_attrs
; Palette a for the 7x7 pic at hl.
	ld b, 7
.attr_row
	push bc
	push hl
	ld c, 7
	push af
	call DK_SetAttr
	pop af
	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
	pop bc
	dec b
	jr nz, .attr_row
	ret

DK_LoadTrainerColors:
; Copies trainer class a's two colors to the BG palette colors at de, and
; closes SRAM.
	push af
	call CloseSRAM
	pop af
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld bc, TrainerPalettes
	add hl, bc
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld a, BANK(TrainerPalettes)
	ld bc, 4
	call FarCopyBytes
	pop af
	ldh [rSVBK], a
	ret

DK_PlaceRightAligned:
; Places string de so that it ends just before hl.
	push hl
	push de
	ld hl, wStringBuffer4
	rst PlaceString
	ld a, c
	sub LOW(wStringBuffer4)
	ld c, a
	pop de
	pop hl
	ld a, l
	sub c
	ld l, a
	jr nc, .ok
	dec h
.ok
	rst PlaceString
	ret

DK_PlaceCentered:
; Places string de centered on row b.
	push bc
	push de
	ld hl, wStringBuffer4
	rst PlaceString
	ld a, c
	sub LOW(wStringBuffer4)
	ld c, a
	ld a, SCREEN_WIDTH
	sub c
	srl a
	ld c, a
	pop de
	pop af ; row in a
	push bc
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	pop bc
	ld b, 0
	add hl, bc
	rst PlaceString
	ret

DK_BufferTeam1Name:
; wStringBuffer3 = "Class Name" of Team 1's trainer (for battle text).
	xor a
	jmp DK_TrainerString

DK_Team1SentOutText:
	text_ram wStringBuffer3
	line "sent out"
	cont ""
	text_ram wBattleMonNickname
	text "!"
	done

DK_Team1WithdrewText:
	text_ram wStringBuffer3
	line "withdrew"
	cont ""
	text_ram wBattleMonNickname
	text "!"
	prompt

; Score reveal

DK_RevealScreen:
	ld de, MUSIC_GAME_CORNER
	call PlayMusic
	; bar tiles
	ld de, DK_BarTilesGFX
	ld hl, vTiles2
	lb bc, BANK(DK_BarTilesGFX), (DK_BarTilesGFXEnd - DK_BarTilesGFX) / LEN_2BPP_TILE
	call Request2bpp

	xor a
	ld [wDK_Round], a
.round
	call DK_DrawResults
	call DK_AnimateRound
	call DK_RoundComment
	call DK_ShowScreen
	call DK_WaitAB
	ld hl, wDK_Round
	inc [hl]
	ld a, [hl]
	cp DK_NUM_CATEGORIES
	jr c, .round

	jmp DK_FinalScreen

DK_OwnerOf:
; a = owner of mon a. Opens and closes SRAM.
	push af
	call DK_OpenSRAM
	pop af
	ld hl, sDK_Owners
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	push af
	call CloseSRAM
	pop af
	ret

DK_PointsUpTo:
; a = signed points of mon a in categories 0 to c-1 (c = 0: none).
	push bc
	push af
	call DK_OpenSRAM
	pop af
	ld hl, sDK_Points
	ld bc, DK_NUM_CATEGORIES
	rst AddNTimes
	pop bc
	push bc
	xor a
	inc c
.loop
	dec c
	jr z, .done
	add [hl]
	inc hl
	jr .loop
.done
	push af
	call CloseSRAM
	pop af
	pop bc
	ret

DK_PointsIn:
; a = signed points of mon a in category c.
	push bc
	push af
	call DK_OpenSRAM
	pop af
	ld hl, sDK_Points
	ld bc, DK_NUM_CATEGORIES
	rst AddNTimes
	pop bc
	push bc
	ld b, 0
	add hl, bc
	ld a, [hl]
	push af
	call CloseSRAM
	pop af
	pop bc
	ret

DK_TeamTotal:
; a = signed total of owner b's mons in categories 0 to c-1.
	ld e, 0 ; total
	ld d, 0 ; mon
.loop
	push bc
	push de
	ld a, d
	call DK_OwnerOf
	pop de
	pop bc
	cp b
	jr nz, .next
	push bc
	push de
	ld a, d
	call DK_PointsUpTo
	pop de
	pop bc
	add e
	ld e, a
.next
	inc d
	ld a, d
	cp DRAFT_TEAM_SIZE * 2
	jr c, .loop
	ld a, e
	ret

DK_DrawResults:
; The results screen before round wDK_Round's points are added.
	call DK_ClearScreen
	ld hl, DK_ResultPals
	call DK_SetPals
	ld hl, DK_RoundTemplate
	ld de, wStringBuffer3
	ld bc, DK_RoundTemplateEnd - DK_RoundTemplate
	rst CopyBytes
	ld a, [wDK_Round]
	inc a
	add "0"
	ld [wStringBuffer3], a
	ld de, DK_ResultsString
	ld hl, wStringBuffer3
	call DK_Header
	; bands
	ld b, 1
	ld a, DK_PAL_YOU_BAND
	call DK_Band
	hlcoord 1, 1
	ld de, DK_YouString
	rst PlaceString
	ld b, 5
	ld a, DK_PAL_AI_BAND
	call DK_Band
	hlcoord 1, 5
	ld de, DK_HouseString
	rst PlaceString
	ld a, [wDK_Round]
	ld c, a
	call DK_PrintTeamTotals

	; rows: each owned mon gets a row
	ld hl, wDK_RowMon
	ld bc, SCREEN_HEIGHT
	ld a, -1
	rst ByteFill
	ld a, DK_YOU
	ld [wDK_RowOwner], a
	ld a, 2
	ld [wDK_RowY], a
	call DK_ResultRows
	ld a, DK_AI
	ld [wDK_RowOwner], a
	ld a, 6
	ld [wDK_RowY], a
	call DK_ResultRows

	; category box
	hlcoord 0, 9
	lb bc, 1, 18
	call Textbox
	ld a, [wDK_Round]
	ld hl, DK_CategoryNames
	add a
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	hlcoord 1, 10
	rst PlaceString
	ret

DK_RoundTemplate:
	db "?/6@"
DK_RoundTemplateEnd:

DK_PrintTeamTotals:
; Team totals over categories 0 to c-1, on the bands.
	push bc
	hlcoord 16, 1
	call .clear
	hlcoord 16, 5
	call .clear
	pop bc
	push bc
	ld b, DK_YOU
	call DK_TeamTotal
	ld [wDK_YouTotal], a
	hlcoord 16, 1
	and a
	call DK_PrintSigned
	pop bc
	ld b, DK_AI
	call DK_TeamTotal
	ld [wDK_AITotal], a
	hlcoord 16, 5
	and a
	jmp DK_PrintSigned

.clear
	ld a, " "
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ret

DK_ResultRows:
; Names and starting bars for owner wDK_RowOwner from row wDK_RowY.
	xor a
	ld [wDK_AIIndex], a
.loop
	ld a, [wDK_AIIndex]
	call DK_OwnerOf
	ld b, a
	ld a, [wDK_RowOwner]
	cp b
	jr nz, .next
	; name
	ld a, [wDK_RowY]
	hlcoord 1, 0
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	push hl
	call DK_OpenSRAM
	ld a, [wDK_AIIndex]
	call DK_NameOf
	pop hl
	rst PlaceString
	call CloseSRAM
	; which mon is on this row
	ld a, [wDK_RowY]
	ld e, a
	ld d, 0
	ld hl, wDK_RowMon
	add hl, de
	ld a, [wDK_AIIndex]
	ld [hl], a
	; bar palette
	ld a, [wDK_RowY]
	hlcoord 11, 0
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	ld a, [wDK_RowOwner]
	cp DK_YOU
	ld a, DK_PAL_YOU_BARS
	jr z, .got_pal
	ld a, DK_PAL_AI_BARS
.got_pal
	ld c, 6
	call DK_SetAttr
	; the bar before this round
	ld a, [wDK_RowY]
	ld b, 0
	call DK_DrawBar
	ld hl, wDK_RowY
	inc [hl]
.next
	ld hl, wDK_AIIndex
	inc [hl]
	ld a, [hl]
	cp DRAFT_TEAM_SIZE * 2
	jr c, .loop
	ret

DK_DrawBar:
; Bar on row a for its mon: the points before this round, then b units of
; this round's points (green-ish for gains, red for losses).
	ld [wDK_BarRow], a
	ld a, b
	ld [wDK_BarNew], a
	ld a, [wDK_BarRow]
	ld e, a
	ld d, 0
	ld hl, wDK_RowMon
	add hl, de
	ld a, [hl]
	push af
	ld a, [wDK_Round]
	ld c, a
	pop af
	push af
	call DK_PointsUpTo ; old total
	; negative totals show an empty bar
	bit 7, a
	jr z, .old_ok
	xor a
.old_ok
	ld [wDK_BarOld], a
	pop af
	ld a, [wDK_Round]
	ld c, a
	; gain or loss this round?
	ld a, [wDK_BarRow]
	ld e, a
	ld d, 0
	ld hl, wDK_RowMon
	add hl, de
	ld a, [hl]
	call DK_PointsIn
	bit 7, a
	ld a, 0 ; X = gain
	jr z, .got_x
	; loss: the red part is the end of the old bar
	ld a, [wDK_BarNew]
	ld b, a
	ld a, [wDK_BarOld]
	sub b
	jr nc, .loss_ok
	xor a
.loss_ok
	ld [wDK_BarOld], a
	ld a, 25
.got_x
	ld [wDK_BarX], a

	; 6 tiles, 4 units each
	ld a, [wDK_BarRow]
	hlcoord 11, 0
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	ld c, 0 ; tile start unit
.tile
	ld a, [wDK_BarOld]
	call .clamp
	ld d, a ; a
	ld a, [wDK_BarOld]
	ld b, a
	ld a, [wDK_BarNew]
	add b
	call .clamp
	ld e, a ; b
	ld a, d
	add a
	add a
	add d ; a * 5
	add e
	ld b, a
	ld a, [wDK_BarX]
	add b
	ld [hli], a
	ld a, c
	add 4
	ld c, a
	cp 24
	jr c, .tile
	ret

.clamp
; a = clamp(a - c, 0, 4)
	sub c
	jr nc, .not_neg
	xor a
	ret
.not_neg
	cp 4
	ret c
	ld a, 4
	ret

DK_AnimateRound:
; Grows (or shrinks) every bar by this round's points, one unit at a time,
; and prints the +/- on the right.
	ld a, 1
	ld [wDK_AnimStep], a
.step
	ld c, 0 ; any bar still moving?
	ld a, 2
.row
	push af
	push bc
	ld [wDK_BarRow], a
	call .row_mon
	jr c, .skip_row
	ld a, [wDK_Round]
	ld c, a
	ld a, b
	call DK_PointsIn
	; |points|
	bit 7, a
	jr z, .abs
	cpl
	inc a
.abs
	ld b, a
	ld a, [wDK_AnimStep]
	cp b
	jr c, .moving
	ld a, b
	jr .draw
.moving
	pop bc
	inc c
	push bc
	ld a, [wDK_AnimStep]
.draw
	ld b, a
	ld a, [wDK_BarRow]
	call DK_DrawBar
.skip_row
	pop bc
	pop af
	inc a
	cp 9
	jr c, .row
	push bc
	call ApplyTilemapInVBlank
	ld c, 4
	call DelayFrames
	pop bc
	ld hl, wDK_AnimStep
	inc [hl]
	ld a, c
	and a
	jr nz, .step

	; the +/- numbers
	ld a, 2
.numbers
	push af
	ld [wDK_BarRow], a
	call .row_mon
	jr c, .skip_number
	ld a, [wDK_Round]
	ld c, a
	ld a, b
	call DK_PointsIn
	and a
	jr z, .skip_number
	push af
	ld a, [wDK_BarRow]
	hlcoord 17, 0
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	pop af
	push af
	push hl
	bit 7, a
	ld a, DK_PAL_GREEN
	jr z, .got_pal
	ld a, DK_PAL_RED
.got_pal
	ld c, 3
	call DK_SetAttr
	pop hl
	pop af
	scf
	call DK_PrintSigned
.skip_number
	pop af
	inc a
	cp 9
	jr c, .numbers
	ld a, [wDK_Round]
	inc a
	ld c, a
	jmp DK_PrintTeamTotals

.row_mon
; b = mon on row wDK_BarRow; carry if the row is a band or empty.
	ld a, [wDK_BarRow]
	cp 5
	jr z, .none
	ld e, a
	ld d, 0
	ld hl, wDK_RowMon
	add hl, de
	ld a, [hl]
	cp -1
	jr z, .none
	ld b, a
	and a
	ret
.none
	scf
	ret


DK_RoundComment:
; "You lead!" / "The House leads!" / "All tied up!" and the score.
	ld a, [wDK_AITotal]
	ld b, a
	ld a, [wDK_YouTotal]
	; signed compare: flip the sign bits
	xor $80
	ld c, a
	ld a, b
	xor $80
	cp c
	ld de, DK_TiedString
	jr z, .got
	ld de, DK_YouLeadString
	jr c, .got
	ld de, DK_AILeadsString
.got
	push de
	hlcoord 0, 12
	lb bc, 4, 18
	call Textbox
	pop de
	hlcoord 1, 14
	rst PlaceString
	; score line "12 - 5"
	hlcoord 1, 16
	ld a, [wDK_YouTotal]
	and a
	call DK_PrintSigned
	ld [hl], "-"
	inc hl
	ld a, [wDK_AITotal]
	and a
	call DK_PrintSigned
	call DK_GetSavedBet
	call DK_SetNum
	hlcoord 10, 16
	ld de, DK_BetSpaceString
	ld bc, DK_EmptyString
	jmp DK_PlaceWithNum

DK_FinalScreen:
	call DK_ClearScreen
	ld hl, DK_ResultPals
	call DK_SetPals
	ld de, DK_ResultsString
	ld hl, DK_FinalString
	call DK_Header
	ld b, 1
	ld a, DK_PAL_YOU_BAND
	call DK_Band
	hlcoord 1, 1
	ld de, DK_YouString
	rst PlaceString
	ld b, 5
	ld a, DK_PAL_AI_BAND
	call DK_Band
	hlcoord 1, 5
	ld de, DK_HouseString
	rst PlaceString
	ld c, DK_NUM_CATEGORIES
	call DK_PrintTeamTotals

	; per-mon totals and the MVP
	ld a, $80
	ld [wDK_MVPScore], a ; lowest signed value
	xor a
	ld [wDK_MVP], a
	ld a, 2
	ld [wDK_RowY], a
	ld a, DK_YOU
	call .list
	ld a, 6
	ld [wDK_RowY], a
	ld a, DK_AI
	call .list

	hlcoord 0, 9
	lb bc, 1, 18
	call Textbox
	hlcoord 1, 10
	ld de, DK_MVPString
	rst PlaceString
	call DK_OpenSRAM
	ld a, [wDK_MVP]
	call DK_NameOf
	hlcoord 5, 10
	rst PlaceString
	call CloseSRAM
	hlcoord 16, 10
	ld a, [wDK_MVPScore]
	and a
	call DK_PrintSigned

	; payout
	ld a, [wDK_YouTotal]
	xor $80
	ld c, a
	ld a, [wDK_AITotal]
	xor $80
	cp c
	jr z, .tie
	jr nc, .lose
	; win: twice the bet
	call .box
	call DK_GetSavedBet
	call DK_SetNum
	hlcoord 1, 14
	ld de, DK_YouBetString
	ld bc, DK_AndString
	call DK_PlaceWithNum
	; pay the bet twice (GiveCoins takes two bytes and stops at 50,000)
	call DK_GetSavedBet
	push hl
	call DK_GiveCoins
	pop hl
	push hl
	call DK_GiveCoins
	pop hl
	call DK_SetNumDouble
	hlcoord 1, 16
	ld de, DK_WonString
	ld bc, DK_CoinsExclString
	call DK_PlaceWithNum
	jr .show

.tie
	; the bet comes back
	call .box
	call DK_GetSavedBet
	push hl
	call DK_GiveCoins
	pop hl
	call DK_SetNum
	hlcoord 1, 14
	ld de, DK_TiedYourString
	ld bc, DK_EmptyString
	call DK_PlaceWithNum
	hlcoord 1, 16
	ld de, DK_ComeBackString
	rst PlaceString
	jr .show

.lose
	call .box
	call DK_GetSavedBet
	call DK_SetNum
	hlcoord 1, 14
	ld de, DK_AIWinsString1
	rst PlaceString
	hlcoord 1, 16
	ld de, DK_YouLostString
	ld bc, DK_PeriodString
	call DK_PlaceWithNum
.show
	call DK_ShowScreen
	jmp DK_WaitAB

.box
	hlcoord 0, 12
	lb bc, 4, 18
	jmp Textbox

.list
	ld [wDK_RowOwner], a
	xor a
	ld [wDK_AIIndex], a
.list_loop
	ld a, [wDK_AIIndex]
	call DK_OwnerOf
	ld b, a
	ld a, [wDK_RowOwner]
	cp b
	jr nz, .list_next
	ld a, [wDK_RowY]
	hlcoord 1, 0
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	push hl
	call DK_OpenSRAM
	ld a, [wDK_AIIndex]
	call DK_NameOf
	pop hl
	rst PlaceString
	call CloseSRAM
	ld a, [wDK_AIIndex]
	ld c, DK_NUM_CATEGORIES
	call DK_PointsUpTo
	ld [wDK_TempScore], a
	; MVP? (signed compare)
	xor $80
	ld c, a
	ld a, [wDK_MVPScore]
	xor $80
	cp c
	jr nc, .not_mvp
	ld a, [wDK_TempScore]
	ld [wDK_MVPScore], a
	ld a, [wDK_AIIndex]
	ld [wDK_MVP], a
.not_mvp
	ld a, [wDK_RowY]
	hlcoord 16, 0
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	ld a, [wDK_TempScore]
	and a
	call DK_PrintSigned
	ld hl, wDK_RowY
	inc [hl]
.list_next
	ld hl, wDK_AIIndex
	inc [hl]
	ld a, [hl]
	cp DRAFT_TEAM_SIZE * 2
	jr c, .list_loop
	ret

DK_DraftPals:
	RGB 03, 05, 12,  03, 05, 12,  31, 24, 06,  31, 24, 06 ; header
	RGB 24, 05, 04,  24, 05, 04,  31, 31, 31,  31, 31, 31 ; team 1 band
	RGB 07, 09, 26,  07, 09, 26,  31, 31, 31,  31, 31, 31 ; team 2 band
	RGB 31, 31, 31,  20, 20, 20,  15, 15, 15,  15, 15, 15 ; dim text
	RGB 31, 24, 06,  31, 24, 06,  00, 00, 00,  00, 00, 00 ; YOU tag
	RGB 31, 31, 31,  31, 31, 31,  31, 31, 31,  00, 00, 00 ; type 2 (color 3 set later)
	RGB 31, 31, 31,  31, 31, 31,  31, 31, 31,  00, 00, 00 ; type 1
	RGB 31, 31, 31,  21, 21, 21,  10, 10, 10,  00, 00, 00 ; text + pic

DK_ResultPals:
	RGB 03, 05, 12,  03, 05, 12,  31, 24, 06,  31, 24, 06 ; header
	RGB 31, 24, 06,  31, 24, 06,  00, 00, 00,  00, 00, 00 ; YOU band
	RGB 16, 16, 16,  16, 16, 16,  31, 31, 31,  31, 31, 31 ; AI band
	RGB 31, 31, 31,  24, 18, 02,  31, 28, 10,  26, 04, 04 ; YOU bars / team 1 text
	RGB 31, 31, 31,  12, 12, 12,  02, 02, 02,  26, 04, 04 ; AI bars / team 2 text
	RGB 31, 31, 31,  31, 31, 31,  04, 20, 06,  04, 20, 06 ; green
	RGB 31, 31, 31,  31, 31, 31,  26, 04, 04,  26, 04, 04 ; red
	RGB 31, 31, 31,  21, 21, 21,  10, 10, 10,  00, 00, 00 ; text

DK_VersusPals:
	RGB 03, 05, 12,  03, 05, 12,  31, 24, 06,  31, 24, 06 ; sponsor (gold on navy)
	RGB 24, 05, 04,  24, 05, 04,  31, 31, 31,  31, 31, 31 ; team 1 band
	RGB 07, 09, 26,  07, 09, 26,  31, 31, 31,  31, 31, 31 ; team 2 band
	RGB 31, 31, 31,  20, 20, 20,  10, 10, 10,  00, 00, 00 ; team 1 pic (colors 1-2 set later)
	RGB 31, 31, 31,  20, 20, 20,  10, 10, 10,  00, 00, 00 ; team 2 pic
	RGB 31, 31, 31,  31, 24, 06,  26, 04, 04,  00, 00, 00 ; VS
	RGB 03, 05, 12,  03, 05, 12,  31, 31, 31,  31, 31, 31 ; small text on navy
	RGB 31, 31, 31,  21, 21, 21,  10, 10, 10,  00, 00, 00 ; text

DK_LineupPals:
	RGB 03, 05, 12,  03, 05, 12,  31, 24, 06,  31, 24, 06 ; header
	RGB 31, 24, 06,  31, 24, 06,  00, 00, 00,  00, 00, 00 ; YOU band
	RGB 16, 16, 16,  16, 16, 16,  31, 31, 31,  31, 31, 31 ; AI band
	RGB 31, 31, 31,  31, 31, 31,  31, 31, 31,  00, 00, 00 ; unused
	RGB 31, 31, 31,  31, 31, 31,  31, 31, 31,  00, 00, 00 ; unused
	RGB 31, 31, 31,  31, 31, 31,  26, 04, 04,  26, 04, 04 ; team 1 (red)
	RGB 31, 31, 31,  31, 31, 31,  04, 08, 26,  04, 08, 26 ; team 2 (blue)
	RGB 31, 31, 31,  21, 21, 21,  10, 10, 10,  00, 00, 00 ; text

; Strings

DK_TitleString:          db "DraftKingdras@"
DK_3v3String:            db "3v3@"
DK_CoinsString:          db "Coins@"
DK_CoinFlipString1:      db "Coin flip for@"
DK_CoinFlipString2:      db "the first pick!@"
DK_YouFirstString1:      db "You pick first!@"
DK_YouFirstString2:      db "@"
DK_AIFirstString1:       db "The House@"
DK_AIFirstString2:       db "picks first!@"
DK_YouCapsString:        db "YOU@"
DK_AIString:             db "HOUSE@"
DK_YourPickString:       db "YOUR PICK@"
DK_AIPicksString:        db "HOUSE PICKS@"
DK_AIDraftedString:      db "The House drafted@"
DK_YouTagString:         db "YOU@"
DK_AITagString:          db "HOUSE@"
DK_LevelBSTString:       db "<LV>50 BST@"
DK_NoItemString:         db "No item@"
DK_ScoringString:        db "Scoring@"
DK_RulesHintString:      db "SEL:Rules@"
DK_PlayAgainString:      db "Play again?@"
DK_YesNoString:          db "Yes    No@"
DK_BackString:           db "B: BACK@"
DK_LineupsString:        db "Lineups@"
DK_PlaceBetString:       db "PLACE BET@"
DK_YouString:            db "You@"
DK_HouseString:          db "House@"
DK_BetString:            db "Bet@"
DK_WinPaysString:        db "Win pays @"
DK_BetHelpString1:       db "◀▶ 50   ▲▼ 500@"
DK_BetHelpString2:       db "SELECT: all in@"
DK_YourBetString:        db "Bet: @"
DK_CoinsString2:         db " coins@"
DK_BetSpaceString:       db "Bet @"
DK_EmptyString:          db "@"
DK_BattleStartString1:   db "Hold A: faster@"
DK_BattleStartString2:   db "START: skip@"
DK_SponsoredByString:    db "SPONSORED BY@"
DK_SponsorString:        db "DRAFTKINGDRAS@"
DK_ResultsString:        db "Results@"
DK_FinalString:          db "FINAL@"
DK_TiedString:           db "All tied up!@"
DK_YouLeadString:        db "You lead!@"
DK_AILeadsString:        db "The House leads!@"
DK_MVPString:            db "MVP@"
DK_YouBetString:         db "You bet @"
DK_AndString:            db " and@"
DK_WonString:            db "won @"
DK_CoinsExclString:      db " coins!@"
DK_TiedYourString:       db "Tied! Your @"
DK_ComeBackString:       db "coins come back.@"
DK_AIWinsString1:        db "The House wins.@"
DK_YouLostString:        db "You lost @"
DK_PeriodString:         db ".@"

DK_CategoryNames:
; (pointers, since ngrams make the strings' byte lengths differ)
	dw .damage, .status, .big_hits, .win, .wipeouts, .kos
.damage:   db "Damage   25%: +1@"
.status:   db "Status   each +1@"
.big_hits: db "Big hits crit +1@"
.win:      db "Win bonus     +1@"
.wipeouts: db "Wipeouts faint -1@"
.kos:      db "KOs      each +6@"

INCLUDE "data/events/draft_kingdras_bars.asm"
INCLUDE "data/events/draft_kingdras_vs.asm"
