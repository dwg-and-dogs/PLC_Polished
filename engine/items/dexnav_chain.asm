; DexNav chaining.
;
; In the DexNav, A on a seen species picks it (wDexNavChainSpecies/Form, saved).
; From then on, on this map, every grass, surf, fishing and Headbutt encounter
; whose table holds that species and form is that species (Rock Smash is left
; alone). Such a battle is a "chain encounter" (wDexNavChainBattle).
;
; wDexNavChainCount goes up by 1 each time a chain encounter is defeated or
; caught. It goes back to 0 when the player runs, the wild mon flees, the
; player loses, or any other wild battle happens. Changing maps or picking a
; different species clears the pick and the count.
;
; Rewards, read from the count when the wild mon is made:
; - Shiny: one extra shiny roll per 5 in the chain, up to 20 extra at 100.
; - When the count is a multiple of 5 (5, 10, 15, ...), the mon is "boosted":
;   - Hidden Ability: a flat 25% first; otherwise the usual 5% roll.
;   - One random DV is 15. If the first pick is already 15, pick once more.
;   - Move slot 1 becomes a random Egg Move of the line's first stage (Noctowl
;     uses Hoothoot's list, as an egg would), unless that list is empty or the
;     mon already knows the one picked.

DexNav_SelectTarget:
; A in the DexNav screen. Returns nz if the target changed.
	ld a, [wDexNavNumSlots]
	and a
	jr z, .wrong
	ld a, [wDexNavCursor]
	ld hl, wDexNavSlots
	ld bc, DEXNAV_SLOT_LENGTH
	rst AddNTimes
	ld a, [hli]
	ld d, a ; species
	ld a, [hli]
	ld e, a ; form
	inc hl
	inc hl
	ld a, [hl]
	and a ; DEXNAV_UNSEEN
	jr z, .wrong
	; Rock Smash encounters can't be chained
	call DexNav_GetPageType
	cp DEXNAV_PAGE_OTHER
	jr nz, .not_rock
	ld a, [wDexNavLists + DEXNAV_HEADBUTT * DEXNAV_SECTION_LENGTH]
	ld b, a
	ld a, [wDexNavCursor]
	cp b
	jr nc, .wrong
.not_rock
	call DexNav_IsTarget
	jr z, .same
	ld a, d
	ld [wDexNavChainSpecies], a
	ld a, e
	ld [wDexNavChainForm], a
	ld a, [wMapGroup]
	ld [wDexNavChainMapGroup], a
	ld a, [wMapNumber]
	ld [wDexNavChainMapNumber], a
	xor a
	ld [wDexNavChainCount], a
	ld [wDexNavChainCount + 1], a
	ld de, SFX_REGISTER_PHONE_NUMBER
	call PlaySFX
	or 1
	ret

.wrong
	ld de, SFX_WRONG
	call PlaySFX
.same
	xor a
	ret

DexNav_IsTarget:
; z if species d, form e is the chain target.
	ld a, [wDexNavChainSpecies]
	and a
	jr z, .no
	cp d
	ret nz
	ld a, [wDexNavChainForm]
	cp e
	ret
.no
	or 1
	ret

DexNav_DrawChainPill:
; "Chain n" pill at the right of row 4, if a species is picked.
	hlcoord 8, 4
	ld bc, SCREEN_WIDTH - 8
	ld a, DEXNAV_UI_TILE + DN_RED
	rst ByteFill
	ld a, [wDexNavChainSpecies]
	and a
	ret z
	ld hl, wStringBuffer2
	ld de, DexNavChainString
.copy
	ld a, [de]
	inc de
	cp "@"
	jr z, .copied
	ld [hli], a
	jr .copy
.copied
	ld de, wDexNavChainCount
	lb bc, PRINTNUM_LEFTALIGN | 2, 4
	call PrintNum
	ld [hl], "@"
	; length
	ld de, wStringBuffer2
	ld a, l
	sub e
	ld c, a ; characters
	ld a, SCREEN_WIDTH - 2
	sub c
	ld c, a
	ld b, 0
	hlcoord 0, 4
	add hl, bc
	jmp DexNav_Pill

DexNav_DrawMarkers:
; A star (OAM 1+) at the bottom right of each icon of the chain target.
	ld a, [wDexNavNumSlots]
	and a
	ret z
	ld c, a
	ld hl, wDexNavSlots
	ld de, wVirtualOAMSprite01
.loop
	push bc
	push hl
	ld a, [hli]
	ld b, a
	ld a, [hli]
	push de
	ld d, b
	ld e, a
	call DexNav_IsTarget
	pop de
	jr nz, .next
	ld a, [hli] ; col
	add a
	add a
	add a
	add 12 + 8 ; OAM x offset
	ld b, a
	ld a, [hl] ; row
	add a
	add a
	add a
	add 12 + 16 ; OAM y offset
	ld [de], a
	inc de
	ld a, b
	ld [de], a
	inc de
	ld a, "★"
	ld [de], a
	inc de
	xor a
	ld [de], a
	inc de
.next
	pop hl
	ld bc, DEXNAV_SLOT_LENGTH
	add hl, bc
	pop bc
	dec c
	jr nz, .loop
	ret

; no n-grams: these strings are measured and drawn one byte per tile
	pushc
	setcharmap no_ngrams
DexNavChainString: db "Chain @"
	popc

; Overworld and battle hooks

DexNav_NewMap::
; HandleNewMap: a different map ends the search.
	ld a, [wDexNavChainSpecies]
	and a
	ret z
	ld a, [wDexNavChainMapGroup]
	ld b, a
	ld a, [wMapGroup]
	cp b
	jr nz, DexNav_ClearChain
	ld a, [wDexNavChainMapNumber]
	ld b, a
	ld a, [wMapNumber]
	cp b
	ret z
	; fallthrough
DexNav_ClearChain:
	xor a
	ld hl, wDexNavChainSpecies
	ld [hli], a ; species
	ld [hli], a ; form
	ld [hli], a ; map group
	ld [hli], a ; map number
	ld [hli], a ; count
	ld [hl], a
	ld [wDexNavChainBattle], a
	ret

DexNav_AfterBattle::
; Script_reloadmapafterbattle, before wBattleScriptFlags is cleared.
	ld hl, wDexNavChainBattle
	ld b, [hl]
	ld [hl], 0
	ld a, [wBattleScriptFlags]
	bit 0, a
	ret nz ; trainer battle
	ld a, [wDexNavChainSpecies]
	and a
	ret z
	ld a, [wBattleResult]
	and $f
	cp LOSE
	jr z, .reset ; whiteout: no sign (the map changes anyway)
	ld c, a
	ld a, b
	and a
	jr z, .broken ; a different wild battle
	ld a, c
	and a ; WIN: defeated or caught
	jr nz, .broken ; ran or it fled
	; count + 1, up to DEXNAV_CHAIN_MAX
	ld hl, wDexNavChainCount
	ld a, [hli]
	ld d, a
	ld e, [hl]
	cp HIGH(DEXNAV_CHAIN_MAX)
	jr c, .inc
	jr nz, .capped
	ld a, e
	cp LOW(DEXNAV_CHAIN_MAX)
	jr nc, .capped
.inc
	inc de
	ld a, e
	ld [hld], a
	ld [hl], d
.capped
	ld a, DEXNAV_SIGN_COUNT
	jr .sign

.broken
	ld hl, wDexNavChainCount
	ld a, [hli]
	or [hl]
	ret z ; no chain to break
	xor a
	ld [hld], a
	ld [hl], a
	ld a, DEXNAV_SIGN_BROKEN
.sign
	ld [wDexNavSignPending], a
	ld a, MAPSIGNSTAGE_2_LOADGFX
	ld [wLandmarkSignTimer], a
	ret

.reset
	xor a
	ld hl, wDexNavChainCount
	ld [hli], a
	ld [hl], a
	ret

DexNav_GetSignText::
; wStringBuffer1 = the map sign text for wDexNavSignPending.
	ld a, [wDexNavSignPending]
	cp DEXNAV_SIGN_BROKEN
	ld de, DexNavChainBrokenString
	jr z, .copy_all
	ld de, DexNavChainSignString
	call .copy
	ld de, wDexNavChainCount
	lb bc, PRINTNUM_LEFTALIGN | 2, 4
	call PrintNum
	ld [hl], "@"
	ret

.copy_all
	call .copy
	ld [hl], "@"
	ret

.copy
	ld hl, wStringBuffer1
.loop
	ld a, [de]
	inc de
	cp "@"
	ret z
	ld [hli], a
	jr .loop

; no n-grams: the map sign draws one byte per tile
	pushc
	setcharmap no_ngrams
DexNavChainSignString:  db "Chain: @"
DexNavChainBrokenString: db "Chain broken@"
	popc

; Forcing the target

DexNav_CheckWildTable::
; _ChooseWildEncounter: hl = b wildmon entries (level, species, form).
; Sets wDexNavChainBattle and returns carry if the target is among them.
; Keeps bc, de, hl.
	push hl
	push de
	push bc
	call .check
	ld a, 0
	jr nc, .done
	inc a
.done
	ld [wDexNavChainBattle], a
	pop bc
	pop de
	pop hl
	ret

.check
	ld a, [wDexNavChainSpecies]
	and a
	ret z ; nc
	ld d, a
	ld a, [wDexNavChainForm]
	ld e, a
.loop
	inc hl ; level
	ld a, BANK(JohtoGrassWildMons)
	call GetFarByte
	inc hl
	cp d
	jr nz, .next
	ld a, BANK(JohtoGrassWildMons)
	call GetFarByte
	and SPECIESFORM_MASK
	cp e
	jr nz, .next
	scf
	ret
.next
	inc hl ; form
	dec b
	jr nz, .loop
	and a
	ret

DexNav_ForceFish::
; Fish, after a bite: hl = the rod's list (chance, species, level) x 3.
; If the target is in it, returns carry with d = species, e = level.
; Keeps hl and bc.
	xor a
	ld [wDexNavChainBattle], a
	ld a, [wDexNavChainSpecies]
	and a
	ret z
	ld d, a
	ld a, [wDexNavChainForm]
	and a
	ret nz ; fishing lists have no forms
	push bc
	push hl
	; is it in the list?
	ld c, 3
.find
	inc hl ; chance
	ld a, BANK(FishGroups)
	call GetFarByte
	inc hl
	inc hl ; level
	cp d
	jr z, .found
	dec c
	jr nz, .find
	pop hl
	pop bc
	and a
	ret

.found
	; roll the list as Fish does until the target comes up
	; (c counts the tries, in case an entry can never be rolled)
	ld c, 0
.reroll
	pop hl
	push hl
	dec c
	jr z, .last_found
	call Random
	ld b, a
.roll
	ld a, BANK(FishGroups)
	call GetFarByte
	cp b
	jr nc, .rolled
	inc hl
	inc hl
	inc hl
	jr .roll
.rolled
	inc hl
	ld a, BANK(FishGroups)
	call GetFarByte
	cp d
	jr nz, .reroll
	jr .got_species

.last_found
	; 255 misses: use the first entry with the target
	inc hl ; species
	ld a, BANK(FishGroups)
	call GetFarByte
	cp d
	jr z, .got_species
	inc hl
	inc hl
	jr .last_found

.got_species
	inc hl
	ld a, BANK(FishGroups)
	call GetFarByte
	ld e, a
	ld a, 1
	ld [wDexNavChainBattle], a
	pop hl
	pop bc
	scf
	ret

DexNav_ForceTree::
; TreeMonEncounter, after an encounter is rolled: hl = the TreeMons table
; (normal list, -1, rare list, -1). If the target is in either list, the
; encounter becomes the target at the level of its first entry.
	xor a
	ld [wDexNavChainBattle], a
	ld a, [wDexNavChainSpecies]
	and a
	ret z
	ld d, a
	ld a, [wDexNavChainForm]
	and a
	ret nz ; Headbutt lists have no forms
	ld c, 2 ; lists
.entry
	ld a, BANK(TreeMons)
	call GetFarByte
	inc hl
	cp -1
	jr z, .end_of_list
	ld a, BANK(TreeMons)
	call GetFarByte
	inc hl
	cp d
	jr z, .found
	inc hl ; level
	jr .entry

.end_of_list
	dec c
	jr nz, .entry
	ret

.found
	ld a, BANK(TreeMons)
	call GetFarByte
	ld [wCurPartyLevel], a
	ld a, d
	ld [wTempWildMonSpecies], a
	ld a, 1
	ld [wDexNavChainBattle], a
	ret

; Rewards (TryAddMonToParty and LoadEnemyMon)

DexNav_ChainLevel:
; a = the chain count, at most DEXNAV_CHAIN_SHINY_CAP, if the wild mon being
; made is a chain encounter; else 0. z if 0. Keeps bc, de, hl.
	ld a, [wBattleMode]
	dec a ; WILD_BATTLE
	jr nz, .no
	ld a, [wDexNavChainBattle]
	and a
	jr z, .no
	ld a, [wDexNavChainSpecies]
	and a
	jr z, .no
	push hl
	ld hl, wCurPartySpecies
	cp [hl]
	pop hl
	jr nz, .no
	ld a, [wDexNavChainCount]
	and a
	jr nz, .cap
	ld a, [wDexNavChainCount + 1]
	cp DEXNAV_CHAIN_SHINY_CAP
	jr c, .got
.cap
	ld a, DEXNAV_CHAIN_SHINY_CAP
.got
	and a
	ret

.no
	xor a
	ret

DexNav_ChainBoosted::
; Carry if the wild mon being made is a chain encounter and the chain count is
; a multiple of DEXNAV_CHAIN_STEP (not 0). Keeps bc, de, hl.
	call DexNav_ChainLevel
	ret z ; nc
	; count mod 5, using 256 = 1 (mod 5)
	push bc
	ld a, [wDexNavChainCount + 1]
	ld b, a
	ld a, [wDexNavChainCount]
	add b
	adc 0
.mod
	sub DEXNAV_CHAIN_STEP
	jr nc, .mod
	add DEXNAV_CHAIN_STEP
	pop bc
	and a
	ret nz ; nc
	scf
	ret

DexNav_ShinyRolls::
; a = how many times to roll for shininess: 1, plus 1 per DEXNAV_CHAIN_STEP in
; the chain (up to DEXNAV_CHAIN_SHINY_CAP). Keeps bc, de, hl.
	call DexNav_ChainLevel
	push bc
	ld b, 1
.loop
	sub DEXNAV_CHAIN_STEP
	jr c, .done
	inc b
	jr .loop
.done
	ld a, b
	pop bc
	ret

DexNav_PerfectDV::
; One random DV of wDVAndPersonalityBuffer becomes 15 for a boosted mon.
; If the first pick is already 15, pick once more. Keeps bc, de, hl.
	call DexNav_ChainBoosted
	ret nc
	push hl
	push bc
	call .pick
	ld a, [hl]
	and b
	cp b
	call z, .pick
	ld a, [hl]
	or b
	ld [hl], a
	pop bc
	pop hl
	ret

.pick
; hl = DV byte, b = its nibble mask
	ld a, 6 ; DVs
	call RandomRange
	ld b, $0f
	srl a
	jr nc, .low
	ld b, $f0
.low
	ld hl, wDVAndPersonalityBuffer
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ret

DexNav_EggMove::
; LoadEnemyMon, before the PP is filled: a boosted mon gets a random Egg Move
; in move slot 1, unless it has no Egg Moves or already knows that one.
; Egg Moves come from the first stage of the line, as for an egg (the Day-Care
; also uses GetBaseEvolution), keeping the form: G-Slowbro -> G-Slowpoke's list.
; A form the first stage doesn't have falls back to its plain list.
	call DexNav_ChainBoosted
	ret nc
	ld a, [wOTPartyMon1Form]
	and SPECIESFORM_MASK
	ld b, a
	ld a, [wOTPartyMon1Species]
	ld c, a
	; GetBaseEvolution only knows species 1-255
	bit MON_EXTSPECIES_F, b
	jr nz, .got_base
	ld a, [wCurPartySpecies]
	push af
	ld a, c
	ld [wCurPartySpecies], a
	push bc
	farcall GetBaseEvolution
	pop bc
	ld a, [wCurPartySpecies]
	ld c, a
	pop af
	ld [wCurPartySpecies], a
.got_base
	call GetSpeciesAndFormIndex
	dec bc
	ld hl, EggMovePointers
	add hl, bc
	add hl, bc
	ld a, BANK(EggMovePointers)
	call GetFarWord
	; count them
	push hl
	ld c, 0
.count
	ld a, BANK(EggMoves)
	call GetFarByte
	inc hl
	inc a ; $ff ends the list
	jr z, .counted
	inc c
	jr .count
.counted
	pop hl
	ld a, c
	and a
	ret z
	call RandomRange
	ld c, a
	ld b, 0
	add hl, bc
	ld a, BANK(EggMoves)
	call GetFarByte
	ld d, a
	ld hl, wOTPartyMon1Moves
	ld c, NUM_MOVES
.known
	ld a, [hli]
	cp d
	ret z
	dec c
	jr nz, .known
	ld a, d
	ld [wOTPartyMon1Moves], a
	ret
