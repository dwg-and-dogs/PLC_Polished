; Pokédex entry pages 3+: how the selected species evolves.
;
; Page 1 and 2 are the dex entry text. The evolution pages come after them:
; - most species list 2 evolutions per page, each as two lines
;   (target name, then the method under it), so Slowpoke gets P.3 and P.4;
; - Eevee lists 4 per page under a "Use a stone:" header (P.3 and P.4);
; - a species with no evolutions gets one page that says so.
; The page number tiles for P.3 and P.4 are in gfx/pokedex/pokedex.png.

DEX_PAGE_3_TILE EQU $69
DEX_PAGE_4_TILE EQU $6a

DEX_EVOS_PER_PAGE       EQU 2
DEX_EEVEE_EVOS_PER_PAGE EQU 4
	assert DEX_EVOS_PER_PAGE != DEX_EEVEE_EVOS_PER_PAGE

DEX_EVO_EEVEE_SLOT EQU $80 ; slot flag for DexEvo_PrintEntry
DEX_EVO_VARIANT    EQU $ff ; DexEvo_ReadEntry's d for an Odd Souvenir form change

Pokedex_NextDexEntryPage::
; Advance wPokedexStatus to the next entry page for wTempSpecies,
; wrapping to page 1 after the last one.
	call DexEntry_CountPages
	ld b, a
	ld a, [wPokedexStatus]
	inc a
	cp b
	jr c, .ok
	xor a
.ok
	ld [wPokedexStatus], a
	ret

DexEntry_CountPages:
; Return a = number of entry pages for wTempSpecies.
	ld a, [wTempSpecies]
	dec a
	call CheckCaughtMon
	ld a, 2
	ret z ; not caught: no text pages are shown, keep the old two
	call DexEvo_GetEvosPointer
	call DexEvo_CountEvos
	ld a, c
	and a
	ld a, 3
	ret z ; one page saying it doesn't evolve
	call DexEvo_GetEvosPerPage
	; a = 2 + ceil(c / b)
	ld a, c
	ld c, 2
.loop
	inc c
	sub b
	jr z, .done
	jr nc, .loop
.done
	ld a, c
	ret

DexEvo_GetEvosPerPage:
; Return b = evolutions listed per page for wTempSpecies.
	ld a, [wTempSpecies]
	cp EEVEE
	ld b, DEX_EEVEE_EVOS_PER_PAGE
	ret z
	ld b, DEX_EVOS_PER_PAGE
	ret

DexEvo_GetEvosPointer:
; Return hl = the plain form's evolution data for wTempSpecies (bank EvosAttacks).
	ld a, [wTempSpecies]
	ld c, a
	ld b, PLAIN_FORM
	call GetSpeciesAndFormIndex
	dec bc
	ld hl, EvosAttacksPointers
	add hl, bc
	add hl, bc
	ld a, BANK(EvosAttacksPointers)
	jmp GetFarWord

DexEvo_CountEvos:
; Return c = number of evolutions in the data at hl.
	ld c, 0
.loop
	ld a, BANK(EvosAttacks)
	call GetFarByte
	and a
	ret z
	inc c
	call DexEvo_SkipEntry
	jr .loop

DexEvo_SkipEntry:
; hl = an evolution entry whose method is a; advance hl to the next entry.
	cp EVOLVE_STAT
	jr nz, .not_stat
	inc hl ; EVOLVE_STAT has an extra parameter
.not_stat
	inc hl
	inc hl
	inc hl
	ret

DisplayDexEvolutionPage::
; Draw evolution page (wPokedexStatus - 1) for wTempSpecies.
	; GetPokemonName, GetItemName etc. overwrite these
	ld a, [wTempSpecies] ; also wNamedObjectIndex
	push af
	ld a, [wCurSpecies]
	push af
	ld a, [wCurForm]
	push af
	ld a, PLAIN_FORM
	ld [wCurForm], a
	call .Draw
	pop af
	ld [wCurForm], a
	pop af
	ld [wCurSpecies], a
	pop af
	ld [wTempSpecies], a
	ret

.Draw:
	lb bc, 5, SCREEN_WIDTH - 2
	hlcoord 2, 11
	call ClearBox
	hlcoord 1, 10
	ld bc, SCREEN_WIDTH - 1
	ld a, $5f ; horizontal divider
	rst ByteFill
	; page number
	hlcoord 1, 9
	ld a, $55
	ld [hli], a
	ld [hl], a
	hlcoord 1, 10
	ld a, $56 ; P.
	ld [hli], a
	ld a, [wPokedexStatus]
	add DEX_PAGE_3_TILE - 2
	cp DEX_PAGE_4_TILE + 1
	jr c, .got_page_tile
	ld a, DEX_PAGE_4_TILE
.got_page_tile
	ld [hl], a

	call DexEvo_GetEvosPointer
	ld a, BANK(EvosAttacks)
	call GetFarByte
	and a
	jr nz, .evolves
	hlcoord 2, 11
	ld de, .DoesNotEvolveText
	rst PlaceString
	ret

.evolves
	; skip the evolutions shown on earlier pages
	call DexEvo_GetEvosPerPage
	ld a, [wPokedexStatus]
	sub 2
	ld c, a
	inc c
	xor a
.multiply
	dec c
	jr z, .got_skip
	add b
	jr .multiply
.got_skip
	and a
	jr z, .skipped
	ld c, a
.skip_loop
	ld a, BANK(EvosAttacks)
	call GetFarByte
	and a
	ret z ; ran out (shouldn't happen)
	call DexEvo_SkipEntry
	dec c
	jr nz, .skip_loop
.skipped

	; From here on wTempSpecies is overwritten (it is also wNamedObjectIndex),
	; so the Eevee layout is told apart by b.
	ld a, b
	cp DEX_EEVEE_EVOS_PER_PAGE
	jr nz, .not_eevee
	push bc
	push hl
	hlcoord 2, 11
	ld de, .UseAStoneText
	rst PlaceString
	pop hl
	pop bc
.not_eevee

	; b = evolutions per page, c = slot
	ld c, 0
.slot_loop
	ld a, BANK(EvosAttacks)
	call GetFarByte
	and a
	ret z
	push bc
	push hl
	ld a, b
	cp DEX_EEVEE_EVOS_PER_PAGE
	ld a, c
	jr nz, .got_slot
	or DEX_EVO_EEVEE_SLOT
.got_slot
	call DexEvo_PrintEntry
	pop hl
	ld a, BANK(EvosAttacks)
	call GetFarByte
	call DexEvo_SkipEntry
	pop bc
	inc c
	ld a, c
	cp b
	jr c, .slot_loop
	ret

.DoesNotEvolveText:
	db "Does not evolve.@"

.UseAStoneText:
	db "Use a stone:@"

DexEvo_ReadEntry:
; hl = evolution entry
; Return b = method, c = parameter, d = 2nd parameter (EVOLVE_STAT only), e = species.
; d = DEX_EVO_VARIANT if an Odd Souvenir gives a regional/other form of e,
; i.e. e is in VariantSpeciesAndFormTable (not Overqwil or Sneasler).
	ld a, BANK(EvosAttacks)
	call GetFarByte
	ld b, a
	inc hl
	ld a, BANK(EvosAttacks)
	call GetFarByte
	ld c, a
	inc hl
	ld d, 0
	ld a, b
	cp EVOLVE_STAT
	jr nz, .got_param2
	ld a, BANK(EvosAttacks)
	call GetFarByte
	ld d, a
	inc hl
.got_param2
	ld a, BANK(EvosAttacks)
	call GetFarByte
	ld e, a

	ld a, b
	cp EVOLVE_ITEM
	ret nz
	ld a, c
	cp ODD_SOUVENIR
	ret nz
	push hl
	ld hl, VariantSpeciesAndFormTable ; ROM0
.variant_loop
	ld a, [hli]
	inc hl
	and a
	jr z, .done ; end of table
	cp e
	jr nz, .variant_loop
	ld d, DEX_EVO_VARIANT
.done
	pop hl
	ret

DexEvo_PrintEntry:
; Print the evolution at hl in slot a of the page
; (Eevee's one-line layout if a has DEX_EVO_EEVEE_SLOT).
	push af
	call DexEvo_ReadEntry
	pop af
	bit 7, a ; DEX_EVO_EEVEE_SLOT
	jr nz, .eevee
	; hl = coord of the slot's first line
	push bc
	push de
	ld hl, .SlotCoords
	add a
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop de
	; line 1: species it evolves into
	ld a, e
	ld [wNamedObjectIndex], a
	push de
	push hl
	call GetPokemonName
	rst PlaceString
	pop hl
	pop de
	push de
	ld a, d
	cp DEX_EVO_VARIANT
	jr nz, .not_variant
	; "Slowbro variant"; the longest name (10) + " variant" still fits
	push hl
	ld h, b
	ld l, c
	ld de, .VariantText
	rst PlaceString
	pop hl
.not_variant
	ld de, SCREEN_WIDTH + 1
	add hl, de
	pop de
	pop bc
	; line 2: how
	ld a, b
	cp EVOLVE_LEVEL
	jr z, DexEvo_PrintLevel
	cp EVOLVE_ITEM
	jr z, DexEvo_PrintItem
	cp EVOLVE_HOLDING
	jr z, DexEvo_PrintHolding
	cp EVOLVE_HAPPINESS
	jmp z, DexEvo_PrintHappiness
	cp EVOLVE_STAT
	jmp z, DexEvo_PrintStat
	cp EVOLVE_LOCATION
	jmp z, DexEvo_PrintLocation
	cp EVOLVE_MOVE
	jmp z, DexEvo_PrintMove
	cp EVOLVE_EVS
	jmp z, DexEvo_PrintEVs
	ret

.SlotCoords:
	dwcoord 2, 11
	dwcoord 2, 14

.VariantText:
	db " variant@"

.eevee
; One line each under the header: stone name (without "Stone"), then species.
	and $ff ^ DEX_EVO_EEVEE_SLOT
	push de
	ld hl, .EeveeCoords
	add a
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	push hl
	ld a, c
	ld [wNamedObjectIndex], a
	call GetItemName
	call DexEvo_CutStoneFromName
	pop hl
	push hl
	ld de, wStringBuffer1
	rst PlaceString
	pop hl
	ld de, 8
	add hl, de
	pop de
	ld a, e
	ld [wNamedObjectIndex], a
	call GetPokemonName
	rst PlaceString
	ret

.EeveeCoords:
	dwcoord 3, 12
	dwcoord 3, 13
	dwcoord 3, 14
	dwcoord 3, 15

; The DexEvo_Print* functions print at hl; c = parameter, d = 2nd parameter.

DexEvo_PrintLevel:
	ld de, DexEvo_LevelText
DexEvo_PrintTextAndNumber:
; Print de, then the number c right after it.
	ld a, c
	ld [wTextDecimalByte], a
	rst PlaceString
	ld h, b
	ld l, c
	ld de, wTextDecimalByte
	lb bc, PRINTNUM_LEFTALIGN | 1, 3
	jmp PrintNum

DexEvo_LevelText:
	db "Level @"

DexEvo_PrintItem:
	ld de, .UseText
	jr DexEvo_PrintTextAndItem

.UseText:
	db "Use @"

DexEvo_PrintHolding:
	ld de, DexEvo_HoldText
DexEvo_PrintTextAndItem:
	ld a, c
	push af
	rst PlaceString
	pop af ; a = item
	ld [wNamedObjectIndex], a
	ld h, b
	ld l, c
	call GetItemName
	rst PlaceString
	ret

DexEvo_HoldText:
	db "Hold @"

DexEvo_PrintHappiness:
	ld de, .AnytimeText
	ld a, c
	cp TR_MORNDAY
	jr c, .got_text
	ld de, .DayText
	jr z, .got_text
	ld de, .NightText
.got_text
	rst PlaceString
	ret

.AnytimeText:
	db "High friendship@"
.DayText:
	db "Friendship, day@"
.NightText:
	db "Friendship, night@"

DexEvo_PrintStat:
	push de
	ld a, "<LV>"
	ld [hli], a
	ld a, c
	ld [wTextDecimalByte], a
	ld de, wTextDecimalByte
	lb bc, PRINTNUM_LEFTALIGN | 1, 3
	call PrintNum ; hl = after the number
	pop af ; a = ATK_*_DEF
	ld de, .AtkOverDefText
	cp ATK_LT_DEF
	jr c, .got_text
	ld de, .AtkUnderDefText
	jr z, .got_text
	ld de, .AtkEvenDefText
.got_text
	rst PlaceString
	ret

.AtkOverDefText:
	db " Atk over Def@"
.AtkUnderDefText:
	db " Atk under Def@"
.AtkEvenDefText:
	db " Atk/Def even@"

DexEvo_PrintLocation:
	push hl
	ld e, c
	farcall GetLandmarkName
	; "At <landmark>" if it fits in 17 tiles, else just the landmark
	ld hl, wStringBuffer1
	ld c, 0
.count
	ld a, [hli]
	cp "@"
	jr z, .counted
	inc c
	jr .count
.counted
	pop hl
	ld a, c
	cp 17 - 3 + 1
	jr nc, .no_prefix
	ld de, .AtText
	rst PlaceString
	ld h, b
	ld l, c
.no_prefix
	ld de, wStringBuffer1
	rst PlaceString
	ret

.AtText:
	db "At @"

DexEvo_PrintMove:
	ld a, c
	push af
	ld de, .KnowText
	rst PlaceString
	pop af ; a = move
	ld [wNamedObjectIndex], a
	ld h, b
	ld l, c
	call GetMoveName
	rst PlaceString
	ret

.KnowText:
	db "Know @"

DexEvo_PrintEVs:
	push hl
	ld a, c
	sub MON_HP_EV
	cp NUM_STATS
	jr c, .ok
	xor a
.ok
	ld hl, .StatNames
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	pop hl
	push de
	ld de, .EVsPrefixText
	rst PlaceString
	ld h, b
	ld l, c
	pop de
	rst PlaceString
	ld h, b
	ld l, c
	ld de, .EVsText
	rst PlaceString
	ret

.EVsPrefixText:
	db "{d:EVS_TO_EVOLVE}+ @"
.EVsText:
	db " EVs@"

.StatNames:
	dw .HP, .Atk, .Def, .Spe, .SAtk, .SDef
.HP:   db "HP@"
.Atk:  db "Atk@"
.Def:  db "Def@"
.Spe:  db "Spe@"
.SAtk: db "Sp.Atk@"
.SDef: db "Sp.Def@"

DexEvo_CutStoneFromName:
; Remove a trailing "Stone" (and the space before it) from wStringBuffer1,
; so "Fire Stone" -> "Fire" and "ThunderStone" -> "Thunder".
	ld hl, wStringBuffer1
.find_end
	ld a, [hli]
	cp "@"
	jr nz, .find_end
	dec hl
	push hl
	ld de, .StoneText + 4
	ld b, 5
.compare
	dec hl
	ld a, [de]
	cp [hl]
	jr nz, .no_match
	dec de
	dec b
	jr nz, .compare
	pop af ; discard
	ld [hl], "@"
	dec hl
	ld a, [hl]
	cp " "
	ret nz
	ld [hl], "@"
	ret

.no_match
	pop hl
	ret

.StoneText:
	; item names are stored without ngrams (data/items/names.asm)
	pushc
	setcharmap no_ngrams
	db "Stone"
	popc
	assert @ - .StoneText == 5
