; Debug Room specials.
;
; Special_DebugRandomTypeMon  - type slider (like the nature changer); A gives
;                               a random Lv5 mon of that type, B quits
; Special_DebugRandomMon      - one random Lv5 mon, Cyndaquil to Celebi
; Special_DebugGiveAllSpecies - every species Cyndaquil to Celebi, Lv5
; Special_DebugGiveAllVariants - every regional/other form in .Variants, Lv5
;
; The two "give all" specials use GivePokeQuietly: no received text, sound or
; nickname prompt per mon, so they finish in a few seconds.
;
; All of them return hScriptVar = FALSE if a mon couldn't be given because the
; party and every box are full, TRUE otherwise.

DEBUG_GIFT_LEVEL      EQU 5
NUM_DEBUG_GIVER_TYPES EQU 18

Special_DebugRandomMon:
	ld a, CELEBI - CYNDAQUIL + 1
	call RandomRange
	add CYNDAQUIL
	ld [wCurPartySpecies], a
	ld a, PLAIN_FORM ; same as the old "givepoke x, 5"
	ld [wCurForm], a
	call DebugRoom_SetUpGift
	farcall GivePoke
	jr DebugRoom_ReturnGiveResult

Special_DebugGiveAllSpecies:
	ld a, CYNDAQUIL
.loop
	push af
	ld [wCurPartySpecies], a
	xor a ; NO_FORM
	ld [wCurForm], a
	call DebugRoom_SetUpGift
	farcall GivePokeQuietly
	pop af
	inc b
	dec b
	jr z, DebugRoom_ReturnGiveResult ; no room
	cp CELEBI
	jr z, DebugRoom_ReturnGiveResult
	inc a
	jr .loop

Special_DebugGiveAllVariants:
	ld hl, DebugRoomVariants
.loop
	ld a, [hli]
	and a
	jr z, .done
	ld [wCurPartySpecies], a
	ld a, [hli]
	ld [wCurForm], a
	push hl
	call DebugRoom_SetUpGift
	farcall GivePokeQuietly
	pop hl
	inc b
	dec b
	jr nz, .loop
	jr DebugRoom_ReturnGiveResult ; no room

.done
	ld b, TRUE
	; fallthrough

DebugRoom_ReturnGiveResult:
; b = GivePoke result: 0 = no room, 1 = party, 2 = box
	ld a, b
	and a
	jr z, .got_result
	ld a, TRUE
.got_result
	ldh [hScriptVar], a
	ret

DebugRoomVariants:
	; Alolan
	dp RAICHU, ALOLAN_FORM
	dp VULPIX, ALOLAN_FORM
	dp NINETALES, ALOLAN_FORM
	dp GEODUDE, ALOLAN_FORM
	dp GRAVELER, ALOLAN_FORM
	dp GOLEM, ALOLAN_FORM
	dp GRIMER, ALOLAN_FORM
	dp MUK, ALOLAN_FORM
	dp EXEGGUTOR, ALOLAN_FORM
	; Galarian
	dp PONYTA, GALARIAN_FORM
	dp RAPIDASH, GALARIAN_FORM
	dp SLOWPOKE, GALARIAN_FORM
	dp SLOWBRO, GALARIAN_FORM
	dp SLOWKING, GALARIAN_FORM
	dp WEEZING, GALARIAN_FORM
	dp CORSOLA, GALARIAN_FORM
	; Hisuian
	dp GROWLITHE, HISUIAN_FORM
	dp ARCANINE, HISUIAN_FORM
	dp VOLTORB, HISUIAN_FORM
	dp ELECTRODE, HISUIAN_FORM
	dp TYPHLOSION, HISUIAN_FORM
	dp QWILFISH, HISUIAN_FORM
	dp SNEASEL, HISUIAN_FORM
	dp SAMUROTT, HISUIAN_FORM
	dp DECIDUEYE, HISUIAN_FORM
	; other forms
	dp NOCTOWL, OTHER_FORM ; Immortal
	dp URSALUNA, OTHER_FORM ; Bloodmoon
	dp FERALIGATR, OTHER_FORM ; Swamp King
	dp MEGANIUM, OTHER_FORM ; Sauro
	dp MAGCARGO, OTHER_FORM ; Deep Crust
	dp XATU, OTHER_FORM ; Tower
	dp LEDIAN, OTHER_FORM
	dp ALAKAZAM, OTHER_FORM
	db 0 ; end

DebugRoom_SetUpGift:
; Everything givepoke sets except species and form: Lv5, no item, Poké Ball,
; no extra move, no trainer data (b = 0).
	ld a, DEBUG_GIFT_LEVEL
	ld [wCurPartyLevel], a
	xor a
	ld [wCurItem], a ; NO_ITEM
	ld [wCurPlayerMove], a ; NO_MOVE
	ld b, a
	ld a, POKE_BALL
	ld [wGiftMonBall], a
	ret

Special_DebugRandomTypeMon:
; wBuffer1 = slider position (index into .SliderTypes)
	xor a
	ld [wBuffer1], a

.choose_type
	ld hl, .WhichTypeText
	call PrintText

	ld hl, .SliderMenuHeader
	call LoadMenuHeader
	call .Slider
	push af
	call CloseWindow
	pop af
	jr c, .closed

	ld a, [wBuffer1]
	push af ; GivePoke can overwrite wBuffer1
	call .GiveRandomMon
	pop af
	ld [wBuffer1], a
	ld a, b
	and a
	jr nz, .choose_type
	jmp DebugRoom_ReturnGiveResult ; no room

.closed
	ld b, TRUE
	jmp DebugRoom_ReturnGiveResult

.Slider:
; Returns nc with the chosen type in wBuffer1, or c if B was pressed.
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
	cp NUM_DEBUG_GIVER_TYPES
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
	ld a, NUM_DEBUG_GIVER_TYPES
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

	ld a, [wBuffer1]
	ld e, a
	ld d, 0
	ld hl, .SliderTypes
	add hl, de
	ld a, [hl]
	ld [wNamedObjectIndex], a
	farcall GetTypeName ; -> wStringBuffer1
	ld de, wStringBuffer1
	hlcoord 6, 7
	rst PlaceString

	call UpdateSprites ; hide sprites under the box
	jmp ApplyAttrAndTilemapInVBlank

.GiveRandomMon:
; Returns b from GivePoke: 0 = no room, 1 = party, 2 = box.
	; de = first entry of the pool, a = number of entries
	ld a, [wBuffer1]
	add a
	ld e, a
	ld d, 0
	ld hl, .Pools
	add hl, de
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	; every pool is well under 256 bytes, so the low bytes are enough
	ld a, l
	sub e
	srl a ; 2 bytes per entry

	call RandomRange ; a = 0 to count - 1
	add a
	ld l, a
	ld h, 0
	add hl, de
	ld a, [hli]
	ld [wCurPartySpecies], a
	ld a, [hl] ; extspecies bit | form, same as givepoke's second byte
	ld [wCurForm], a
	call DebugRoom_SetUpGift
	farjp GivePoke

.SliderMenuHeader:
	db $40 ; flags
	db 06, 03 ; start coords
	db 08, 16 ; end coords
	dw DoNothing
	db 0 ; default option

.WhichTypeText:
	text "Pick a type for a"
	line "random #mon!"
	done

.SliderTypes:
; slider order; .Pools must list the same types in the same order
	db BUG
	db DARK
	db DRAGON
	db ELECTRIC
	db FAIRY
	db FIGHTING
	db FIRE
	db FLYING
	db GHOST
	db GRASS
	db GROUND
	db ICE
	db NORMAL
	db POISON
	db PSYCHIC
	db ROCK
	db STEEL
	db WATER
	assert @ - .SliderTypes == NUM_DEBUG_GIVER_TYPES, "SliderTypes length"

.Pools:
; One entry more than the number of types: each pool ends where the next begins.
	dw .Bug
	dw .Dark
	dw .Dragon
	dw .Electric
	dw .Fairy
	dw .Fighting
	dw .Fire
	dw .Flying
	dw .Ghost
	dw .Grass
	dw .Ground
	dw .Ice
	dw .Normal
	dw .Poison
	dw .Psychic
	dw .Rock
	dw .Steel
	dw .Water
	dw .PoolsEnd
	assert (@ - .Pools) / 2 == NUM_DEBUG_GIVER_TYPES + 1, "Pools and SliderTypes have different lengths"

.Bug:
	dp LEDYBA, NO_FORM
	dp SPINARAK, NO_FORM
	dp PARAS, NO_FORM
	dp PINECO, NO_FORM
	dp YANMA, NO_FORM
	dp SCYTHER, NO_FORM
	dp PINSIR, NO_FORM
	dp HERACROSS, NO_FORM
	dp SHUCKLE, NO_FORM

.Dark:
	dp OSHAWOTT, NO_FORM
	dp PINSIR, NO_FORM
	dp GRIMER, ALOLAN_FORM
	dp GIRAFARIG, NO_FORM
	dp QWILFISH, HISUIAN_FORM
	dp EEVEE, NO_FORM
	dp MURKROW, NO_FORM
	dp HOUNDOUR, NO_FORM
	dp SNEASEL, NO_FORM
	dp SPIRITOMB, NO_FORM
	dp LARVITAR, NO_FORM

.Dragon:
	dp DUNSPARCE, NO_FORM
	dp EXEGGCUTE, NO_FORM
	dp HORSEA, NO_FORM
	dp SHINX, NO_FORM
	dp DRATINI, NO_FORM
	dp GIBLE, NO_FORM
	dp GOOMY, NO_FORM
	dp YANMA, NO_FORM

.Electric:
	dp PIKACHU, NO_FORM
	dp GEODUDE, ALOLAN_FORM
	dp MAREEP, NO_FORM
	dp MAGNEMITE, NO_FORM
	dp VOLTORB, NO_FORM
	dp ELECTABUZZ, NO_FORM
	dp CHINCHOU, NO_FORM
	dp EEVEE, NO_FORM
	dp SHINX, NO_FORM
	dp ROTOM, NO_FORM

.Fairy:
	dp CLEFAIRY, NO_FORM
	dp TOGETIC, NO_FORM
	dp KOFFING, NO_FORM
	dp MARILL, NO_FORM
	dp SNUBBULL, NO_FORM
	dp EEVEE, NO_FORM
	dp PONYTA, GALARIAN_FORM
	dp MISDREAVUS, NO_FORM
	dp CHIKORITA, NO_FORM
	dp RALTS, NO_FORM

.Fighting:
	dp ROWLET, NO_FORM
	dp POLIWAG, NO_FORM
	dp HERACROSS, NO_FORM
	dp MANKEY, NO_FORM
	dp MACHOP, NO_FORM
	dp HITMONLEE, NO_FORM
	dp HITMONCHAN, NO_FORM
	dp HITMONTOP, NO_FORM
	dp SNEASEL, HISUIAN_FORM
	dp RIOLU, NO_FORM
	dp CROAGUNK, NO_FORM
	dp RALTS, NO_FORM

.Fire:
	dp CYNDAQUIL, NO_FORM
	dp SUNKERN, NO_FORM
	dp VULPIX, NO_FORM
	dp GROWLITHE, NO_FORM
	dp GROWLITHE, HISUIAN_FORM
	dp MAGMAR, NO_FORM
	dp REMORAID, NO_FORM
	dp EEVEE, NO_FORM
	dp PONYTA, NO_FORM
	dp HOUNDOUR, NO_FORM
	dp SLUGMA, NO_FORM

.Flying:
	dp ROWLET, NO_FORM
	dp HOOTHOOT, NO_FORM
	dp LEDYBA, NO_FORM
	dp ZUBAT, NO_FORM
	dp TOGETIC, NO_FORM
	dp HOPPIP, NO_FORM
	dp MAGIKARP, NO_FORM
	dp YANMA, NO_FORM
	dp NATU, NO_FORM
	dp GLIGAR, NO_FORM
	dp MANTINE, NO_FORM
	dp SKARMORY, NO_FORM
	dp MURKROW, NO_FORM
	dp STARLY, NO_FORM
	dp DRIFLOON, NO_FORM
	dp DRATINI, NO_FORM
	dp RUFFLET, NO_FORM

.Ghost:
	dp CYNDAQUIL, NO_FORM
	dp ROWLET, NO_FORM
	dp HOOTHOOT, NO_FORM
	dp GASTLY, NO_FORM
	dp MANKEY, NO_FORM
	dp CORSOLA, GALARIAN_FORM
	dp MISDREAVUS, NO_FORM
	dp DRIFLOON, NO_FORM
	dp SPIRITOMB, NO_FORM
	dp DUSKULL, NO_FORM
	dp SNORUNT, NO_FORM
	dp ROTOM, NO_FORM
	dp ZORUA, NO_FORM
	dp BASCULIN, NO_FORM

.Grass:
	dp ROWLET, NO_FORM
	dp BELLSPROUT, NO_FORM
	dp HOPPIP, NO_FORM
	dp PARAS, NO_FORM
	dp ODDISH, NO_FORM
	dp SUNKERN, NO_FORM
	dp EXEGGCUTE, NO_FORM
	dp VOLTORB, HISUIAN_FORM
	dp TANGELA, NO_FORM
	dp EEVEE, NO_FORM
	dp CHIKORITA, NO_FORM
	dp SNOVER, NO_FORM

.Ground:
	dp GEODUDE, NO_FORM
	dp WOOPER, NO_FORM
	dp ONIX, NO_FORM
	dp NIDORAN, NO_FORM
	dp GLIGAR, NO_FORM
	dp SWINUB, NO_FORM
	dp TEDDIURSA, NO_FORM
	dp PHANPY, NO_FORM
	dp RHYHORN, NO_FORM
	dp HIPPOPOTAS, NO_FORM
	dp LARVITAR, NO_FORM
	dp GIBLE, NO_FORM

.Ice:
	dp VULPIX, ALOLAN_FORM
	dp JYNX, NO_FORM
	dp EEVEE, NO_FORM
	dp SWINUB, NO_FORM
	dp SNEASEL, NO_FORM
	dp LAPRAS, NO_FORM
	dp SNOVER, NO_FORM
	dp SNORUNT, NO_FORM
	dp BERGMITE, NO_FORM

.Normal:
	dp HOOTHOOT, NO_FORM
	dp SENTRET, NO_FORM
	dp DUNSPARCE, NO_FORM
	dp DITTO, NO_FORM
	dp AIPOM, NO_FORM
	dp STANTLER, NO_FORM
	dp TAUROS, NO_FORM
	dp MILTANK, NO_FORM
	dp EEVEE, NO_FORM
	dp TEDDIURSA, NO_FORM
	dp PORYGON, NO_FORM
	dp CHANSEY, NO_FORM
	dp STARLY, NO_FORM
	dp ZORUA, NO_FORM
	dp SNORLAX, NO_FORM
	dp RUFFLET, NO_FORM

.Poison:
	dp SPINARAK, NO_FORM
	dp ZUBAT, NO_FORM
	dp GASTLY, NO_FORM
	dp BELLSPROUT, NO_FORM
	dp SLOWPOKE, GALARIAN_FORM
	dp ODDISH, NO_FORM
	dp NIDORAN, NO_FORM
	dp KOFFING, NO_FORM
	dp GRIMER, NO_FORM
	dp GRIMER, ALOLAN_FORM
	dp QWILFISH, NO_FORM
	dp QWILFISH, HISUIAN_FORM
	dp TENTACOOL, NO_FORM
	dp SLUGMA, NO_FORM
	dp SNEASEL, HISUIAN_FORM
	dp CROAGUNK, NO_FORM

.Psychic:
	dp PIKACHU, NO_FORM
	dp UNOWN, NO_FORM
	dp SLOWPOKE, NO_FORM
	dp ABRA, NO_FORM
	dp EXEGGCUTE, NO_FORM
	dp STANTLER, NO_FORM
	dp GIRAFARIG, NO_FORM
	dp JYNX, NO_FORM
	dp NATU, NO_FORM
	dp EEVEE, NO_FORM
	dp PONYTA, GALARIAN_FORM
	dp BRONZOR, NO_FORM
	dp RALTS, NO_FORM
	dp RUFFLET, NO_FORM

.Rock:
	dp GEODUDE, NO_FORM
	dp ONIX, NO_FORM
	dp SUDOWOODO, NO_FORM
	dp GROWLITHE, HISUIAN_FORM
	dp NATU, NO_FORM
	dp SHUCKLE, NO_FORM
	dp CORSOLA, NO_FORM
	dp RHYHORN, NO_FORM
	dp SLUGMA, NO_FORM
	dp CRANIDOS, NO_FORM
	dp SHIELDON, NO_FORM
	dp BERGMITE, NO_FORM
	dp LARVITAR, NO_FORM

.Steel:
	dp ONIX, NO_FORM
	dp PINECO, NO_FORM
	dp MAGNEMITE, NO_FORM
	dp SKARMORY, NO_FORM
	dp SLUGMA, NO_FORM
	dp SHIELDON, NO_FORM
	dp BRONZOR, NO_FORM
	dp RIOLU, NO_FORM
	dp GOOMY, NO_FORM

.Water:
	dp OSHAWOTT, NO_FORM
	dp WOOPER, NO_FORM
	dp POLIWAG, NO_FORM
	dp MAGIKARP, NO_FORM
	dp SLOWPOKE, NO_FORM
	dp MARILL, NO_FORM
	dp QWILFISH, NO_FORM
	dp TENTACOOL, NO_FORM
	dp CORSOLA, NO_FORM
	dp REMORAID, NO_FORM
	dp CHINCHOU, NO_FORM
	dp EEVEE, NO_FORM
	dp HORSEA, NO_FORM
	dp MANTINE, NO_FORM
	dp LAPRAS, NO_FORM
	dp TOTODILE, NO_FORM
	dp BASCULIN, NO_FORM
.PoolsEnd:
