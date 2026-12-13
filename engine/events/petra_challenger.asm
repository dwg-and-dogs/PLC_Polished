; Petra, the Stadium special challenger (maps/StadiumGroundsFacility.asm).
; Her team is rolled fresh each battle from PetraMons: six different species,
; each with one moveset a trainer in this game has used, a random item from
; PetraItems, and Stadium-trainer EVs (none, or PETRA_EXPERT_EVS on Expert).
; Beating her lets the player take any Lv100 mon from PetraRewardMons.

INCLUDE "data/events/petra_mons.asm"
INCLUDE "data/events/petra_rewards.asm"

DEF PETRA_EXPERT_EVS EQU 50 ; same as the endless Stadium trainers (data/trainers/dvs.asm)
DEF PETRA_REWARD_MENU_ROWS EQU 4 ; the most that fits above the speech box
DEF PETRA_REWARD_PAGE EQU PETRA_REWARD_MENU_ROWS

PetraItems:
	db LEFTOVERS
	db LIFE_ORB
	db BRIGHTPOWDER
	db FOCUS_SASH
	db LUM_BERRY
	db CHOICE_SCARF
.End:
DEF NUM_PETRA_ITEMS EQU PetraItems.End - PetraItems

PetraGetMonEntry:
; Return hl = PetraMons entry a. Preserves bc and de.
	push bc
	ld c, a
	ld hl, PetraMons
.loop
	ld a, c
	and a
	jr z, .done
	inc hl ; species
	inc hl ; form
	ld a, [hli] ; number of movesets
	add a
	add a ; 4 moves each (at most 63 sets)
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	dec c
	jr .loop
.done
	pop bc
	ret

PetraPickTeam:
; Fill wPetraPicks with PARTY_LENGTH PetraMons indexes, no species twice
; (so a mon and its Hisuian or ancestor form can't both appear).
	ld b, 0 ; picks so far
.pick
	ld a, NUM_PETRA_MONS
	call RandomRange ; preserves bc
	ld c, a
	call PetraGetMonEntry
	ld e, [hl] ; candidate species
	ld hl, wPetraPicks
	ld d, b
.check
	ld a, d
	and a
	jr z, .unique
	ld a, [hli]
	push hl
	call PetraGetMonEntry
	ld a, [hl]
	pop hl
	cp e
	jr z, .pick ; species already on the team
	dec d
	jr .check
.unique
	ld a, c
	ld [hl], a
	inc b
	ld a, b
	cp PARTY_LENGTH
	jr nz, .pick
	ret

PetraBuildTrainerEntry:
; Write pick [wPetraMonIndex] to wPetraTrainerEntry in the trainer-party format
; TRAINERTYPE_ITEM | TRAINERTYPE_EVS | TRAINERTYPE_PERSONALITY | TRAINERTYPE_MOVES:
; level, species, item, EVs, personality (2 bytes), 4 moves, then $ff.
	ld a, [wPetraMonIndex]
	ld e, a
	ld d, 0
	ld hl, wPetraPicks
	add hl, de
	ld a, [hl]
	call PetraGetMonEntry
	ld de, wPetraTrainerEntry

	; level
	ld a, MAX_LEVEL
	ld [de], a
	inc de
	; species
	ld a, [hli]
	ld [de], a
	inc de
	; form, kept in c for the personality
	ld a, [hli]
	and SPECIESFORM_MASK
	ld c, a
	; b = number of movesets
	ld a, [hli]
	ld b, a

	; item
	push hl
	ld a, NUM_PETRA_ITEMS
	call RandomRange
	ld hl, PetraItems
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	ld [de], a
	inc de
	pop hl

	; EVs: like the endless Stadium trainers, only on Expert
	ld a, [wInitialOptions2]
	and DIFFICULTY_MASK
	cp DIFFICULTY_HARD
	ld a, 0
	jr nz, .got_evs
	ld a, PETRA_EXPERT_EVS
.got_evs
	ld [de], a
	inc de

	; personality: ability 1 or 2, neutral nature; random gender, entry's form
	call Random
	and 1
	ld a, ABILITY_1 | NAT_NEUTRAL
	jr z, .got_ability
	ld a, ABILITY_2 | NAT_NEUTRAL
.got_ability
	ld [de], a
	inc de
	call Random
	and GENDER_MASK
	or c
	ld [de], a
	inc de

	; moves: one of the recorded sets
	ld a, b
	call RandomRange
	add a
	add a
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld bc, NUM_MOVES
	rst CopyBytes ; hl -> de, de ends past the moves

	ld a, $ff ; end of party
	ld [de], a
	ret

; ---------------------------------------------------------------------------
; Reward specials
; ---------------------------------------------------------------------------

PetraGetRewardEntry:
; Return hl = PetraRewardMons entry for 1-based index a. Preserves de.
	dec a
	ld c, a
	ld b, 0
	ld hl, PetraRewardMons
	add hl, bc
	add hl, bc
	add hl, bc ; 3 bytes each
	ret

PetraGetRewardName:
; Write "<prefix><name>" for 1-based reward index a to wStringBuffer3.
	call PetraGetRewardEntry
	ld a, [hli]
	ld [wNamedObjectIndex], a
	ld a, [hli]
	ld [wCurForm], a
	ld a, [hl] ; prefix id
	ld c, a
	ld b, 0
	ld hl, PetraPrefixes
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, wStringBuffer3
.prefix
	ld a, [hli]
	cp "@"
	jr z, .name
	ld [de], a
	inc de
	jr .prefix
.name
	push de
	call GetPokemonName ; wStringBuffer1
	pop de
	ld hl, wStringBuffer1
.copy
	ld a, [hli]
	ld [de], a
	inc de
	cp "@"
	jr nz, .copy
	ret

PetraPrefixes:
	dw .none, .hisuian, .galarian, .alolan, .ancestor
.none:     db "@"
.hisuian:  db "H.@"
.galarian: db "G.@"
.alolan:   db "A.@"
.ancestor: db "An.@"

PetraRewardMenu:
; Scrolling list of PetraRewardMons. Left/Right jump a page.
; Returns hScriptVar = 1 with the pick in wPetraRewardChoice and its name in
; wStringBuffer3, or 0 if cancelled.
	call LoadStandardMenuHeader
	xor a
	ld [wMenuScrollPosition], a
	inc a
	ld [wPetraRewardChoice], a ; cursor row until something is picked
.menu
	ld hl, .MenuHeader
	call CopyMenuHeader
	ld a, [wPetraRewardChoice]
	ld [wMenuCursorBuffer], a ; keep the cursor row across page jumps
	xor a
	ldh [hBGMapMode], a
	call InitScrollingMenu
	call UpdateSprites
	call ScrollingMenu
	ld a, [wMenuCursorY]
	ld [wPetraRewardChoice], a
	ld a, [wMenuJoypad]
	cp D_LEFT
	jr z, .page_up
	cp D_RIGHT
	jr z, .page_down
	cp B_BUTTON
	jr z, .cancel
	ld a, [wMenuSelection]
	cp -1
	jr z, .cancel
	ld [wPetraRewardChoice], a
	call PetraGetRewardName
	call CloseWindow
	ld a, 1
	ldh [hScriptVar], a
	ret

.page_up
	ld a, [wMenuScrollPosition]
	sub PETRA_REWARD_PAGE
	jr nc, .set_scroll
	xor a
	jr .set_scroll

.page_down
	ld a, [wMenuScrollPosition]
	add PETRA_REWARD_PAGE
	; the list has NUM_PETRA_REWARDS mons plus CANCEL
	cp NUM_PETRA_REWARDS + 1 - PETRA_REWARD_MENU_ROWS + 1
	jr c, .set_scroll
	ld a, NUM_PETRA_REWARDS + 1 - PETRA_REWARD_MENU_ROWS
.set_scroll
	ld [wMenuScrollPosition], a
	jr .menu

.cancel
	call CloseWindow
	xor a
	ldh [hScriptVar], a
	ret

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 4, 1, SCREEN_WIDTH - 2, 2 * PETRA_REWARD_MENU_ROWS + 1 ; the frame goes around these
	dw .MenuData
	db 1 ; default option

.MenuData:
	db SCROLLINGMENU_DISPLAY_ARROWS | SCROLLINGMENU_ENABLE_LEFT | SCROLLINGMENU_ENABLE_RIGHT ; flags
	db PETRA_REWARD_MENU_ROWS, 0 ; rows, columns
	db SCROLLINGMENU_ITEMS_NORMAL ; item format
	dba PetraRewardMenuList
	dba .PrintName
	dba NULL
	dba NULL

.PrintName:
	ld a, [wMenuSelection]
	cp -1
	ret z
	push de
	call PetraGetRewardName
	pop hl
	ld de, wStringBuffer3
	rst PlaceString
	ret

PetraChooseBoxMon:
; Pick the party mon to send to the PC. Returns hScriptVar = 1 with the slot in
; wPetraBoxSlot and its nickname in wStringBuffer4, or 0 if cancelled.
	farcall SelectMonFromParty
	ld a, 0
	jr c, .done
	ld a, [wCurPartyMon]
	ld [wPetraBoxSlot], a
	ld hl, wPartyMonNicknames
	call SkipNames
	ld de, wStringBuffer4
	ld bc, MON_NAME_LENGTH
	rst CopyBytes
	ld a, 1
.done
	ldh [hScriptVar], a
	ret

PetraGiveReward:
; With a full party, send party mon [wPetraBoxSlot] to the PC first.
; Then give reward [wPetraRewardChoice] at Lv100.
; Returns hScriptVar = 1 on success, 0 if the PC had no room (nothing changes).
	ld a, [wPartyCount]
	cp PARTY_LENGTH
	jr c, .give

	ld a, [wPetraBoxSlot]
	inc a
	ld c, a
	ld b, 1 ; party -> temp
	farcall CopyBetweenPartyAndTemp
	farcall NewStorageBoxPointer
	jr c, .no_room
	ld a, b
	ld [wTempMonBox], a
	ld a, c
	ld [wTempMonSlot], a
	farcall UpdateStorageBoxMonFromTemp
	jr nz, .no_room
	ld a, [wPetraBoxSlot]
	ld [wCurPartyMon], a
	farcall RemoveMonFromParty

.give
	ld a, [wPetraRewardChoice]
	call PetraGetRewardEntry
	ld a, [hli]
	ld [wCurPartySpecies], a
	ld a, [hl]
	ld [wCurForm], a
	ld a, MAX_LEVEL
	ld [wCurPartyLevel], a
	xor a ; NO_ITEM
	ld [wCurItem], a
	ld [wCurPlayerMove], a
	ld a, POKE_BALL
	ld [wGiftMonBall], a
	ld b, 0 ; no trainer data
	farcall GivePoke
	ld a, 1
	ldh [hScriptVar], a
	ret

.no_room
	xor a
	ldh [hScriptVar], a
	ret
