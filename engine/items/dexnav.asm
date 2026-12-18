; DexNav key item: shows the wild Pokémon of the current map.
; Opened from the Key Items pocket or with Select (ITEMMENU_PARTY: the pack or
; the Select code sets up a menu screen first and restores the screen after).
;
; Four pages, each shown only if the map has something for it:
;   Wild  - grass/cave encounters for the current time of day (evening = day + night)
;   Surf  - water encounters, only if the map has COLL_WATER tiles
;   Rods  - Old/Good/Super Rod lists, only if the map has a fishable water tile
;   Other - Headbutt (needs a headbutt tree tile) and Rock Smash (needs a smash rock)
; With nothing at all, one empty page shows a Substitute.
;
; Screen (20x18 tiles):
;   row 0     time-of-day pill, "◀ n/N ▶" pill
;   rows 1-3  landmark bar
;   row 4     page pill (Wild/Surf/Rods/Other)
;   rows 5-16 white panel with icons; pic box at cols 11-19, rows 9-16
;   row 17    "B Exit" pill, name bar (cols 9-19)
; Controls: Left/Right change pages, Up/Down move the cursor, A picks the
; species to chain (see dexnav_chain.asm), B exits.

DEXNAV_PIC_TILE   EQU $00 ; 7x7 front pic, where PrepMonFrontpic(Flipped) puts it
DEXNAV_UI_TILE    EQU $31 ; gfx/dexnav/ui.png
DEXNAV_ICON_TILE  EQU $50 ; 4 tiles per icon slot, up to $73
DEXNAV_CURSOR_OBJ EQU $00 ; OBJ tile for the cursor

DEXNAV_PAL_UI   EQU 0 ; PokedexRedPalette: black, skin, red, white
DEXNAV_PAL_TEXT EQU 1 ; first icon palette; black-on-white text only uses its white and black
DEXNAV_PAL_ICONS_END EQU 7
DEXNAV_PAL_PIC  EQU 7

; tiles in gfx/dexnav/ui.png (colors in PokedexRedPalette order)
	const_def
	const DN_RED
	const DN_PILL_L
	const DN_PILL_R
	const DN_NAME_CAP
	const DN_NAME_CAP_BALL
	const DN_BAR_TL
	const DN_BAR_T
	const DN_BAR_TR
	const DN_BAR_L
	const DN_BAR_R
	const DN_BAR_BL
	const DN_BAR_B
	const DN_BAR_BR
	const DN_PANEL_TL
	const DN_PANEL_T
	const DN_PANEL_TR
	const DN_PANEL_L
	const DN_PANEL_R
	const DN_PANEL_BL
	const DN_PANEL_B
	const DN_PANEL_BR
	const DN_QMARK ; 2x2: TL, TR, BL, BR
	const_skip 3
	const DN_CURSOR ; loaded as an OBJ tile
DEXNAV_UI_TILES EQU const_value

DEXNAV_BOX_COL   EQU 11
DEXNAV_BOX_ROW   EQU 9
DEXNAV_PANEL_BOTTOM EQU 16
DEXNAV_PIC_COL   EQU 12
DEXNAV_PIC_ROW   EQU 10
DEXNAV_NAME_COL  EQU 10
DEXNAV_NAME_ROW  EQU 17
DEXNAV_FIRST_ROW EQU 6 ; first label or icon row in the panel
DEXNAV_WIDE_ROWS_END EQU 8 ; icon rows starting above this are above the pic box

DexNav::
	call DexNav_ScanMap
	call DexNav_BuildLists
	call DexNav_BuildPages

	call ClearBGPalettes
	call ClearSprites
	xor a
	ldh [hBGMapMode], a
	call LoadStandardFont
	farcall LoadFrame ; the blank " " tile
	ld hl, vTiles2 tile DEXNAV_UI_TILE
	ld de, DexNavUIGFX
	lb bc, BANK(DexNavUIGFX), DEXNAV_UI_TILES
	call Get2bpp
	ld hl, vTiles0 tile DEXNAV_CURSOR_OBJ
	ld de, DexNavUIGFX + DN_CURSOR tiles
	lb bc, BANK(DexNavUIGFX), 1
	call Get2bpp
	call DexNav_InitPals

	xor a
	ld [wDexNavPage], a
.new_page
	xor a
	ld [wDexNavCursor], a
	call DexNav_DrawPage
.new_cursor
	call DexNav_DrawSelection
	call ApplyAttrAndTilemapInVBlank
	call SetPalettes

.loop
	call DelayFrame
	call GetJoypad
	ldh a, [hJoyPressed]
	bit B_BUTTON_F, a
	jr nz, .exit
	bit A_BUTTON_F, a
	jr nz, .select
	bit D_RIGHT_F, a
	jr nz, .next_page
	bit D_LEFT_F, a
	jr nz, .prev_page
	bit D_DOWN_F, a
	jr nz, .next_slot
	bit D_UP_F, a
	jr nz, .prev_slot
	jr .loop

.next_page
	ld a, [wDexNavNumPages]
	ld b, a
	ld a, [wDexNavPage]
	inc a
	cp b
	jr c, .set_page
	xor a
	jr .set_page

.prev_page
	ld a, [wDexNavNumPages]
	ld b, a
	ld a, [wDexNavPage]
	and a
	jr nz, .dec_page
	ld a, b
.dec_page
	dec a
.set_page
	ld hl, wDexNavPage
	cp [hl]
	jr z, .loop ; only one page
	ld [hl], a
	ld de, SFX_SWITCH_POCKETS
	call PlaySFX
	jr .new_page

.next_slot
	ld a, [wDexNavNumSlots]
	ld b, a
	ld a, [wDexNavCursor]
	inc a
	cp b
	jr c, .set_slot
	xor a
	jr .set_slot

.prev_slot
	ld a, [wDexNavNumSlots]
	ld b, a
	ld a, [wDexNavCursor]
	and a
	jr nz, .dec_slot
	ld a, b
.dec_slot
	dec a
.set_slot
	ld hl, wDexNavCursor
	cp [hl]
	jr z, .loop ; zero or one icon
	ld [hl], a
	jr .new_cursor

.select
	call DexNav_SelectTarget
	jmp z, .loop
	call DexNav_DrawChainPill
	jmp .new_cursor

.exit
	call ClearSprites
	jmp ClearBGPalettes

; Map scan

DexNav_ScanMap:
; Sets wDexNavMapFlags from the map's objects and its own blocks (not the
; 3-block border, which holds the connected maps' blocks).
	xor a
	ld [wDexNavMapFlags], a

	; smash rocks (unused object slots have sprite 0)
	ld hl, wMapObjects + MAPOBJECT_LENGTH
	ld c, NUM_OBJECTS - 1
.objects
	push hl
	inc hl ; MAPOBJECT_SPRITE
	ld a, [hl]
	and a
	jr z, .next_object
	inc hl
	inc hl
	inc hl ; MAPOBJECT_MOVEMENT
	ld a, [hl]
	cp SPRITEMOVEDATA_SMASHABLE_ROCK
	jr nz, .next_object
	ld hl, wDexNavMapFlags
	set DEXNAV_ROCK_F, [hl]
.next_object
	pop hl
	ld de, MAPOBJECT_LENGTH
	add hl, de
	dec c
	jr nz, .objects

	; blocks: wOverworldMapBlocks rows are wMapWidth + 6 wide
	ld a, [wMapWidth]
	ld [wDexNavPerRow], a
	ld a, [wMapHeight]
	ld [wDexNavRow], a
	ld a, [wDexNavPerRow]
	add MAP_CONNECTION_PADDING_WIDTH * 2
	ld c, a
	ld b, 0
	ld hl, wOverworldMapBlocks + MAP_CONNECTION_PADDING_WIDTH
rept MAP_CONNECTION_PADDING_WIDTH
	add hl, bc
endr

	; wMapWidth etc. are in WRAMX bank 1, so they were read above
	ldh a, [rSVBK]
	push af
	ld a, BANK(wDecompressedCollisions)
	ldh [rSVBK], a
.row
	push hl
	push bc
	ld a, [wDexNavPerRow]
	ld b, a
.block
	ld a, [hli]
	push hl
	push bc
	call DexNav_ScanBlock
	pop bc
	pop hl
	dec b
	jr nz, .block
	pop bc
	pop hl
	add hl, bc
	ld a, [wDexNavRow]
	dec a
	ld [wDexNavRow], a
	jr nz, .row
	pop af
	ldh [rSVBK], a
	ret

DexNav_ScanBlock:
; Checks the four collision bytes of block a.
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld de, wDecompressedCollisions
	add hl, de
	ld c, 4
.loop
	ld a, [hli]
	push hl
	push bc
	call DexNav_ScanCollision
	pop bc
	pop hl
	dec c
	jr nz, .loop
	ret

DexNav_ScanCollision:
	ld hl, wDexNavMapFlags
	cp COLL_TALL_GRASS
	jr z, .grass
	cp COLL_LONG_GRASS
	jr z, .grass
	cp COLL_HEADBUTT_TREE
	jr z, .tree
	cp COLL_WATER
	jr nz, .fish
	; surf encounters only happen on COLL_WATER (CheckGrassCollision)
	set DEXNAV_SURF_F, [hl]
.fish
	; fishing works facing any tile of type WATER_TILE (FishFunction)
	call GetTileCollision
	cp WATER_TILE
	ret nz
	ld hl, wDexNavMapFlags
	set DEXNAV_FISH_F, [hl]
	ret

.grass
	set DEXNAV_GRASS_F, [hl]
	ret

.tree
	set DEXNAV_TREE_F, [hl]
	ret

; Encounter lists

DexNav_BuildLists:
	ld hl, wDexNavLists
	ld bc, DEXNAV_NUM_SECTIONS * DEXNAV_SECTION_LENGTH
	xor a
	rst ByteFill

	call DexNav_GetWild
	call DexNav_GetSurf
	call DexNav_GetRods
	call DexNav_GetHeadbutt
	jmp DexNav_GetRock

DexNav_GetWild:
; Land encounters happen anywhere in a cave or dungeon, elsewhere only in
; grass (CanUseSweetScent / CheckGrassCollision).
	ld a, [wEnvironment]
	cp CAVE
	jr z, .ok
	cp DUNGEON
	jr z, .ok
	ld a, [wDexNavMapFlags]
	bit DEXNAV_GRASS_F, a
	ret z
.ok
	farcall _GrassWildmonLookup ; includes swarms
	ret nc
	ld de, 2 + 3 ; map id, morn/day/nite rates
	add hl, de
	ld a, [wTimeOfDay]
	cp EVE
	jr z, .evening
	; MORN, DAY or NITE list
	ld bc, NUM_GRASSMON * 3
	rst AddNTimes
	jr .add_list

.evening
	; GetTimeOfDayNotEve uses day or night encounters in the evening
	ld bc, NUM_GRASSMON * 3
	add hl, bc ; day
	push hl
	call .add_list
	pop hl
	ld bc, NUM_GRASSMON * 3
	add hl, bc ; night
.add_list
	ld c, DEXNAV_WILD
	ld b, NUM_GRASSMON
	jr DexNav_AddWildmonList

DexNav_GetSurf:
	ld a, [wDexNavMapFlags]
	bit DEXNAV_SURF_F, a
	ret z
	farcall _WaterWildmonLookup ; includes swarms
	ret nc
	inc hl
	inc hl
	inc hl ; map id, rate
	ld c, DEXNAV_SURF
	ld b, NUM_WATERMON
	; fallthrough

DexNav_AddWildmonList:
; Adds b wildmon entries (level, species, form) at hl in the wild data bank
; to list c.
.loop
	push bc
	inc hl ; level
	ld a, BANK(JohtoGrassWildMons)
	call GetFarByte
	ld d, a
	inc hl
	ld a, BANK(JohtoGrassWildMons)
	call GetFarByte
	and SPECIESFORM_MASK
	ld e, a
	inc hl
	push hl
	call DexNav_AddMon
	pop hl
	pop bc
	dec b
	jr nz, .loop
	ret

DexNav_GetRods:
	ld a, [wDexNavMapFlags]
	bit DEXNAV_FISH_F, a
	ret z
	call GetFishingGroup
	and a ; FISHGROUP_NONE
	ret z
	ld d, a
	farcall GetFishGroupIndex ; de = index (swarms included)
	ld hl, FishGroups + 2 ; skip the two bite chances
rept FISHGROUP_DATA_LENGTH
	add hl, de
endr
	ld a, DEXNAV_OLD_ROD
	ld [wDexNavBlock], a
.rod
	push hl
	ld a, BANK(FishGroups)
	call GetFarWord ; hl = this rod's list
	ld b, 3 ; entries: chance, species, level
.entry
	push bc
	inc hl ; chance
	ld a, BANK(FishGroups)
	call GetFarByte
	inc hl
	and a
	jr nz, .got_species
	; species 0: a TimeFishGroups entry, indexed by the level byte
	push hl
	ld a, BANK(FishGroups)
	call GetFarByte
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld de, TimeFishGroups
	add hl, de
	ld a, [wTimeOfDay]
	and 3
	cp NITE
	jr c, .time_species
	inc hl
	inc hl
.time_species
	ld a, BANK(TimeFishGroups)
	call GetFarByte
	pop hl
.got_species
	inc hl ; level
	ld d, a
	ld e, 0 ; form
	ld a, [wDexNavBlock]
	ld c, a
	push hl
	call DexNav_AddMon
	pop hl
	pop bc
	dec b
	jr nz, .entry
	pop hl
	inc hl
	inc hl
	ld a, [wDexNavBlock]
	inc a
	ld [wDexNavBlock], a
	cp DEXNAV_SUPER_ROD + 1
	jr c, .rod
	ret

DexNav_GetHeadbutt:
	ld a, [wDexNavMapFlags]
	bit DEXNAV_TREE_F, a
	ret z
	ld hl, TreeMonMaps
	ld c, DEXNAV_HEADBUTT
	jr DexNav_GetTreeMonSet

DexNav_GetRock:
	ld a, [wDexNavMapFlags]
	bit DEXNAV_ROCK_F, a
	ret z
	ld hl, RockMonMaps
	ld c, DEXNAV_ROCK
	; fallthrough

DexNav_GetTreeMonSet:
; Adds the normal and rare lists of the map's set in table hl to list c.
	ld a, c
	ld [wDexNavBlock], a
	farcall GetTreeMonSet
	ret nc
	farcall GetTreeMons
	ret nc
	call .table ; normal
	; fallthrough to the rare table
.table
; entries: chance, species, level; -1 ends the table
	ld a, BANK(TreeMons)
	call GetFarByte
	inc hl
	cp -1
	ret z
	ld a, BANK(TreeMons)
	call GetFarByte
	inc hl
	inc hl ; level
	ld d, a
	ld e, 0
	ld a, [wDexNavBlock]
	ld c, a
	push hl
	call DexNav_AddMon
	pop hl
	jr .table

DexNav_AddMon:
; Adds species d, form e to list c, unless it's already there or the list
; is full.
	ld a, d
	and a
	ret z
	ld b, 0
	ld hl, DexNavSectionCaps
	add hl, bc
	ld a, [hl]
	ld [wDexNavPerRow], a ; cap
	ld hl, wDexNavLists
	ld a, c
	ld bc, DEXNAV_SECTION_LENGTH
	rst AddNTimes
	push hl ; count
	ld a, [hli]
	and a
	jr z, .append
	ld b, a
.check
	ld a, [hli]
	cp d
	jr nz, .next
	ld a, [hl]
	cp e
	jr z, .already
.next
	inc hl
	dec b
	jr nz, .check
.append
	; hl = first free pair
	pop bc
	ld a, [bc]
	push hl
	ld hl, wDexNavPerRow
	cp [hl]
	pop hl
	ret nc ; full
	ld [hl], d
	inc hl
	ld [hl], e
	inc a
	ld [bc], a
	ret

.already
	pop hl
	ret

DexNavSectionCaps:
; most icons each list can show (see DexNav_PlaceBlock)
	table_width 1, DexNavSectionCaps
	db 9 ; DEXNAV_WILD: 5 + 2 + 2
	db 3 ; DEXNAV_SURF
	db 3 ; DEXNAV_OLD_ROD
	db 2 ; DEXNAV_GOOD_ROD
	db 2 ; DEXNAV_SUPER_ROD
	db 5 ; DEXNAV_HEADBUTT
	db 2 ; DEXNAV_ROCK
	assert_table_length DEXNAV_NUM_SECTIONS

DexNav_BuildPages:
	ld hl, wDexNavPageTypes
	ld b, 0 ; pages
	ld a, DEXNAV_WILD
	call .count
	jr z, .no_wild
	ld [hl], DEXNAV_PAGE_WILD
	inc hl
	inc b
.no_wild
	ld a, DEXNAV_SURF
	call .count
	jr z, .no_surf
	ld [hl], DEXNAV_PAGE_SURF
	inc hl
	inc b
.no_surf
	ld a, DEXNAV_OLD_ROD
	call .count
	ld c, a
	ld a, DEXNAV_GOOD_ROD
	call .count
	or c
	ld c, a
	ld a, DEXNAV_SUPER_ROD
	call .count
	or c
	jr z, .no_rods
	ld [hl], DEXNAV_PAGE_RODS
	inc hl
	inc b
.no_rods
	ld a, DEXNAV_HEADBUTT
	call .count
	ld c, a
	ld a, DEXNAV_ROCK
	call .count
	or c
	jr z, .no_other
	ld [hl], DEXNAV_PAGE_OTHER
	inc hl
	inc b
.no_other
	ld a, b
	and a
	jr nz, .done
	ld [hl], DEXNAV_PAGE_EMPTY
	inc b
.done
	ld a, b
	ld [wDexNavNumPages], a
	ret

.count
; a = count of list a, z if empty; keeps hl and bc
	push hl
	push bc
	ld hl, wDexNavLists
	ld bc, DEXNAV_SECTION_LENGTH
	rst AddNTimes
	ld a, [hl]
	pop bc
	pop hl
	and a
	ret

; Palettes

DexNav_InitPals:
	ld a, BANK(PokedexRedPalette)
	ld hl, PokedexRedPalette
	ld de, wDexNavPalBuffer
	ld bc, 1 palettes
	call FarCopyBytes
	ld a, DEXNAV_PAL_UI
	call DexNav_StorePal
	ld c, DEXNAV_PAL_UI + 1
.grays
	push bc
	ld hl, DexNavGrayPal
	ld de, wDexNavPalBuffer
	ld bc, 1 palettes
	rst CopyBytes
	pop bc
	push bc
	ld a, c
	call DexNav_StorePal
	pop bc
	inc c
	ld a, c
	cp 8
	jr c, .grays
	ld hl, DexNavCursorPal
	ld de, wOBPals1
	ld bc, 1 palettes
	jmp FarCopyColorWRAM

DexNav_StorePal:
; Copies wDexNavPalBuffer to BG palette a.
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, wBGPals1
	add hl, de
	ld d, h
	ld e, l
	ld hl, wDexNavPalBuffer
	ld bc, 1 palettes
	jmp FarCopyColorWRAM

DexNav_GetIconPal:
; Returns in a the BG palette for species d, form e. The icon color is
; loaded into the next free palette the first time it's used.
	ld c, d
	ld b, e
	call GetCosmeticSpeciesAndFormIndex
	dec bc
	ld hl, MenuMonIconColors
	add hl, bc
	ld a, BANK(MenuMonIconColors)
	call GetFarByte
	swap a ; normal color in the high nibble
	and $f
	ld c, a
	ld b, 0
	ld hl, wDexNavPalMap
	add hl, bc
	ld a, [hl]
	and a
	ret nz
	ld a, [wDexNavNextPal]
	cp DEXNAV_PAL_ICONS_END
	jr c, .new
	; no palette left (never happens with today's data): share the first one
	ld a, DEXNAV_PAL_TEXT
	ret

.new
	ld [hl], a
	inc a
	ld [wDexNavNextPal], a
	dec a
	push af
	; PartyMenuOBPals color c, with white instead of the sprite background
	ld hl, PartyMenuOBPals
	ld a, c
	ld bc, 1 palettes
	rst AddNTimes
	ld a, BANK(PartyMenuOBPals)
	ld de, wDexNavPalBuffer
	ld bc, 1 palettes
	call FarCopyBytes
	ld hl, wDexNavPalBuffer
	ld a, LOW($7fff)
	ld [hli], a
	ld [hl], HIGH($7fff)
	pop af
	push af
	call DexNav_StorePal
	pop af
	ret

DexNav_GrayPic:
	ld hl, DexNavGrayPal
	ld de, wBGPals1 palette DEXNAV_PAL_PIC
	ld bc, 1 palettes
	jmp FarCopyColorWRAM

DexNav_PicPalEnds:
; LoadPokemonPalette only sets colors 1 and 2 of the pic palette.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, wBGPals1 palette DEXNAV_PAL_PIC
	ld a, LOW($7fff)
	ld [hli], a
	ld a, HIGH($7fff)
	ld [hli], a
	inc hl
	inc hl
	inc hl
	inc hl
	xor a
	ld [hli], a
	ld [hl], a
	pop af
	ldh [rSVBK], a
	ret

DexNavGrayPal:
	RGB 31, 31, 31
	RGB 21, 21, 21
	RGB 10, 10, 10
	RGB 00, 00, 00

DexNavCursorPal:
	RGB 31, 31, 31
	RGB 31, 31, 31
	RGB 31, 31, 31
	RGB 00, 00, 00

; Drawing the page

DexNav_DrawPage:
	call ClearSprites
	ld hl, wDexNavPalMap
	ld bc, 8
	xor a
	rst ByteFill
	ld a, DEXNAV_PAL_TEXT
	ld [wDexNavNextPal], a

	; red background, all on the UI palette
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, DEXNAV_UI_TILE + DN_RED
	rst ByteFill
	hlcoord 0, 0, wAttrMap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, DEXNAV_PAL_UI
	rst ByteFill

	; time of day pill
	ld a, [wTimeOfDay]
	and 3
	ld hl, DexNavTimeOfDayStrings
	call DexNav_GetString
	hlcoord 0, 0
	call DexNav_Pill

	; "◀ n/N ▶" pill, right-aligned (7 characters + 2 caps)
	ld hl, wStringBuffer2
	ld a, "◀"
	ld [hli], a
	ld a, " "
	ld [hli], a
	ld a, [wDexNavPage]
	add "1"
	ld [hli], a
	ld a, "/"
	ld [hli], a
	ld a, [wDexNavNumPages]
	add "0"
	ld [hli], a
	ld a, " "
	ld [hli], a
	ld a, "▶"
	ld [hli], a
	ld [hl], "@"
	ld de, wStringBuffer2
	hlcoord SCREEN_WIDTH - 9, 0
	call DexNav_Pill

	; landmark bar
	hlcoord 0, 1
	ld a, DEXNAV_UI_TILE + DN_BAR_TL
	lb de, DEXNAV_UI_TILE + DN_BAR_T, DEXNAV_UI_TILE + DN_BAR_TR
	call DexNav_BoxRow
	hlcoord 0, 2
	ld a, DEXNAV_UI_TILE + DN_BAR_L
	lb de, " ", DEXNAV_UI_TILE + DN_BAR_R
	call DexNav_BoxRow
	hlcoord 0, 3
	ld a, DEXNAV_UI_TILE + DN_BAR_BL
	lb de, DEXNAV_UI_TILE + DN_BAR_B, DEXNAV_UI_TILE + DN_BAR_BR
	call DexNav_BoxRow
	call DexNav_PlaceLandmark

	; panel: top row, middle rows (white text palette inside), bottom row
	hlcoord 0, 5
	ld a, DEXNAV_UI_TILE + DN_PANEL_TL
	lb de, DEXNAV_UI_TILE + DN_PANEL_T, DEXNAV_UI_TILE + DN_PANEL_TR
	call DexNav_BoxRow
	ld a, 6
.panel_rows
	push af
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	push hl
	ld a, DEXNAV_UI_TILE + DN_PANEL_L
	lb de, " ", DEXNAV_UI_TILE + DN_PANEL_R
	call DexNav_BoxRow
	pop hl
	ld bc, wAttrMap - wTileMap + 1
	add hl, bc
	ld bc, SCREEN_WIDTH - 2
	ld a, DEXNAV_PAL_TEXT
	rst ByteFill
	pop af
	inc a
	cp DEXNAV_PANEL_BOTTOM
	jr c, .panel_rows
	hlcoord 0, DEXNAV_PANEL_BOTTOM
	ld a, DEXNAV_UI_TILE + DN_PANEL_BL
	lb de, DEXNAV_UI_TILE + DN_PANEL_B, DEXNAV_UI_TILE + DN_PANEL_BR
	call DexNav_BoxRow

	; pic box and name bar (black)
	hlcoord DEXNAV_BOX_COL, DEXNAV_BOX_ROW
	lb bc, DEXNAV_PANEL_BOTTOM - DEXNAV_BOX_ROW + 1, SCREEN_WIDTH - DEXNAV_BOX_COL
	call DexNav_BlackBox
	hlcoord DEXNAV_NAME_COL - 1, DEXNAV_NAME_ROW
	lb bc, 1, SCREEN_WIDTH - DEXNAV_NAME_COL + 1
	call DexNav_BlackBox

	; B Exit pill
	ld de, DexNavExitString
	hlcoord 0, 17
	call DexNav_Pill

	; page pill
	call DexNav_GetPageType
	cp DEXNAV_PAGE_EMPTY
	jr nz, .got_tab
	xor a ; "Wild"
.got_tab
	ld hl, DexNavPageStrings
	call DexNav_GetString
	hlcoord 0, 4
	call DexNav_Pill
	call DexNav_DrawChainPill

	; icons
	xor a
	ld [wDexNavNumSlots], a
	ld a, DEXNAV_FIRST_ROW
	ld [wDexNavRow], a
	call DexNav_GetPageType
	cp DEXNAV_PAGE_EMPTY
	jr z, .empty
	ld hl, DexNavPageLayouts
	ld c, a
	ld b, 0
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
.blocks
	ld a, [hli]
	cp -1
	jr z, .placed
	ld b, [hl] ; labeled?
	inc hl
	ld c, [hl] ; blank rows after
	inc hl
	push hl
	push bc
	call DexNav_PlaceBlock
	pop bc
	pop hl
	ld a, [wDexNavRow]
	add c
	ld [wDexNavRow], a
	jr .blocks

.placed
	jmp DexNav_LoadIcons

.empty
	ld de, DexNavEmptyString1
	hlcoord 1, 7
	rst PlaceString
	ld de, DexNavEmptyString2
	hlcoord 1, 9
	rst PlaceString
	ld de, DexNavEmptyString3
	hlcoord 1, 11
	rst PlaceString
	ret

DexNav_GetPageType:
	ld a, [wDexNavPage]
	ld c, a
	ld b, 0
	ld hl, wDexNavPageTypes
	add hl, bc
	ld a, [hl]
	ret

DexNavPageLayouts:
; list id, labeled, blank rows after; -1 ends
	table_width 2, DexNavPageLayouts
	dw .wild
	dw .surf
	dw .rods
	dw .other
	assert_table_length DEXNAV_NUM_PAGE_TYPES

.wild
	db DEXNAV_WILD, FALSE, 0
	db -1
.surf
	db DEXNAV_SURF, FALSE, 0
	db -1
.rods
	; three lists fill the panel, so no gaps
	db DEXNAV_OLD_ROD, TRUE, 0
	db DEXNAV_GOOD_ROD, TRUE, 0
	db DEXNAV_SUPER_ROD, TRUE, 0
	db -1
.other
	db DEXNAV_HEADBUTT, TRUE, 1
	db DEXNAV_ROCK, TRUE, 0
	db -1

DexNav_PlaceBlock:
; List a; b = labeled. A labeled list gets a label row and one icon row,
; and the next list starts right below them. Icon rows that start above the
; pic box take 5 icons (cols 1, 5, 9, 13, 17); the others take 2 (cols 1, 5).
	ld [wDexNavBlock], a
	push bc
	ld hl, wDexNavLists
	ld bc, DEXNAV_SECTION_LENGTH
	rst AddNTimes
	pop bc
	ld a, [hli]
	and a
	ret z ; empty list: no label either
	ld c, a ; icons left
	ld a, b
	and a
	jr z, .rows
	; label
	push hl
	push bc
	ld a, [wDexNavBlock]
	sub DEXNAV_OLD_ROD
	ld hl, DexNavLabelStrings
	call DexNav_GetString
	ld a, [wDexNavRow]
	hlcoord 1, 0
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	rst PlaceString
	pop bc
	pop hl
	ld a, [wDexNavRow]
	inc a
	ld [wDexNavRow], a
.rows
	ld a, [wDexNavRow]
	cp DEXNAV_WIDE_ROWS_END
	ld a, 5
	jr c, .got_per_row
	ld a, 2
.got_per_row
	ld [wDexNavPerRow], a
	ld b, 1 ; col
.icon
	ld a, [wDexNavNumSlots]
	cp DEXNAV_MAX_SLOTS
	ret nc
	push bc
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld e, a
	push hl
	ld a, [wDexNavRow]
	ld c, a
	call DexNav_AddSlot
	pop hl
	pop bc
	dec c
	jr z, .done
	ld a, b
	add 4
	ld b, a
	; next row once this one has wDexNavPerRow icons
	dec a
	srl a
	srl a
	push hl
	ld hl, wDexNavPerRow
	cp [hl]
	pop hl
	jr c, .icon
	ld a, [wDexNavRow]
	add 3
	ld [wDexNavRow], a
	jr .rows

.done
	ld a, [wDexNavRow]
	add 2
	ld [wDexNavRow], a
	ret

DexNav_AddSlot:
; Species d, form e at col b, row c.
	ld a, [wDexNavNumSlots]
	push bc
	ld hl, wDexNavSlots
	ld bc, DEXNAV_SLOT_LENGTH
	rst AddNTimes
	pop bc
	ld [hl], d
	inc hl
	ld [hl], e
	inc hl
	ld [hl], b
	inc hl
	ld [hl], c
	inc hl
	push hl
	ld a, d
	dec a
	push af
	call CheckCaughtMon
	jr nz, .caught
	pop af
	call CheckSeenMon
	ld a, DEXNAV_UNSEEN
	jr z, .got_state
	ld a, DEXNAV_SEEN
	jr .got_state

.caught
	pop af
	ld a, DEXNAV_CAUGHT
.got_state
	pop hl
	ld [hl], a
	ld hl, wDexNavNumSlots
	inc [hl]
	ret

DexNav_LoadIcons:
	ld a, [wDexNavNumSlots]
	and a
	ret z
	xor a
.loop
	ld [wDexNavBlock], a ; slot
	ld hl, wDexNavSlots
	ld bc, DEXNAV_SLOT_LENGTH
	rst AddNTimes
	ld a, [hli]
	ld d, a ; species
	ld a, [hli]
	ld e, a ; form
	ld a, [hli]
	ld b, a ; col
	ld a, [hli]
	ld c, a ; row
	ld a, [hl]
	and a ; DEXNAV_UNSEEN
	jr z, .unseen
	push bc
	push de
	ld a, d
	ld [wCurIcon], a
	ld a, e
	ld [wCurIconForm], a
	farcall LoadOverworldMonIcon ; b:de = icon, c = 8 tiles
	ld h, d
	ld l, e
	push hl
	call DexNav_SlotTiles
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, vTiles2
	add hl, de
	ld d, h
	ld e, l
	pop hl
	ld c, 4 ; first frame only
	call DecompressRequest2bpp
	pop de
	call DexNav_GetIconPal
	pop bc
	ld d, a
	call DexNav_SlotTiles
	jr .place

.unseen
	ld d, DEXNAV_PAL_UI
	ld a, DEXNAV_UI_TILE + DN_QMARK
.place
	call DexNav_Place2x2
	ld a, [wDexNavBlock]
	inc a
	ld hl, wDexNavNumSlots
	cp [hl]
	jr c, .loop
	ret

DexNav_SlotTiles:
; First tile of the icon in slot [wDexNavBlock].
	ld a, [wDexNavBlock]
	add a
	add a
	add DEXNAV_ICON_TILE
	ret

DexNav_Place2x2:
; Tiles a, a+1 / a+2, a+3 with palette d at col b, row c.
	push af
	push de
	ld a, c
	hlcoord 0, 0
	push bc
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	pop bc
	ld c, b
	ld b, 0
	add hl, bc
	pop de
	pop af
	ld [hli], a
	inc a
	ld [hld], a
	inc a
	ld bc, SCREEN_WIDTH
	add hl, bc
	ld [hli], a
	inc a
	ld [hl], a
	ld bc, wAttrMap - wTileMap
	add hl, bc
	ld a, d
	ld [hld], a
	ld [hl], a
	ld bc, -SCREEN_WIDTH
	add hl, bc
	ld [hli], a
	ld [hl], a
	ret

; The selected icon: cursor, pic, name

DexNav_DrawSelection:
	; pic area: blank on the pic palette (color 0 = white)
	hlcoord DEXNAV_PIC_COL, DEXNAV_PIC_ROW
	lb bc, 7, 7
	ld a, " "
	call DexNav_FillBox
	hlcoord DEXNAV_PIC_COL, DEXNAV_PIC_ROW, wAttrMap
	lb bc, 7, 7
	ld a, DEXNAV_PAL_PIC
	call DexNav_FillBox
	; name bar
	hlcoord DEXNAV_NAME_COL - 1, DEXNAV_NAME_ROW
	ld a, DEXNAV_UI_TILE + DN_NAME_CAP
	ld [hli], a
	ld bc, SCREEN_WIDTH - DEXNAV_NAME_COL
	ld a, " "
	rst ByteFill
	call ClearSprites
	call DexNav_DrawMarkers

	ld a, [wDexNavNumSlots]
	and a
	jmp z, .substitute

	ld a, [wDexNavCursor]
	ld hl, wDexNavSlots
	ld bc, DEXNAV_SLOT_LENGTH
	rst AddNTimes
	; cursor sprite: left of the icon, 4 px down
	push hl
	inc hl
	inc hl
	ld a, [hli] ; col
	dec a
	add a
	add a
	add a
	add 8 ; OAM x offset
	ld b, a
	ld a, [hl] ; row
	add a
	add a
	add a
	add 4 + 16 ; OAM y offset
	ld hl, wVirtualOAMSprite00
	ld [hli], a
	ld a, b
	ld [hli], a
	ld a, DEXNAV_CURSOR_OBJ
	ld [hli], a
	ld [hl], 0
	pop hl

	ld a, [hli]
	ld d, a ; species
	ld a, [hli]
	ld e, a ; form
	inc hl
	inc hl
	ld a, [hl]
	and a ; DEXNAV_UNSEEN
	jr z, .unseen
	cp DEXNAV_CAUGHT
	jr nz, .not_caught
	hlcoord DEXNAV_NAME_COL - 1, DEXNAV_NAME_ROW
	ld [hl], DEXNAV_UI_TILE + DN_NAME_CAP_BALL
.not_caught
	ld a, d
	ld [wCurPartySpecies], a
	ld [wCurSpecies], a
	ld [wNamedObjectIndex], a
	ld a, e
	ld [wCurForm], a
	ld [wTempMonForm], a
	xor a
	ld [wTempMonPersonality], a
	ld bc, wTempMonPersonality
	farcall LoadPokemonPalette
	call DexNav_PicPalEnds
	hlcoord DEXNAV_PIC_COL, DEXNAV_PIC_ROW
	call PrepMonFrontpicFlipped ; despite the name, the plain column order (no X-flip attributes needed)
	call GetPokemonName
	ld de, wStringBuffer1
	hlcoord DEXNAV_NAME_COL, DEXNAV_NAME_ROW
	rst PlaceString
	ret

.unseen
	; the Pokédex's "?" picture
	call DexNav_GrayPic
	ld hl, QuestionMarkLZ
	ld de, vTiles2 tile DEXNAV_PIC_TILE
	lb bc, BANK(QuestionMarkLZ), 7 * 7
	call DecompressRequest2bpp
	xor a
	ldh [hGraphicStartTile], a
	ld [wBoxAlignment], a
	hlcoord DEXNAV_PIC_COL, DEXNAV_PIC_ROW
	lb bc, 7, 7
	predef PlaceGraphic
	ld de, DexNavUnknownString
	hlcoord DEXNAV_NAME_COL, DEXNAV_NAME_ROW
	rst PlaceString
	ret

.substitute
	; nothing on this map: a Substitute (4x4) at the bottom of the pic area
	call DexNav_GrayPic
	ld hl, SubstituteFrontpic
	ld de, vTiles2 tile DEXNAV_PIC_TILE
	lb bc, BANK(SubstituteFrontpic), 4 * 4
	call DecompressRequest2bpp
	hlcoord DEXNAV_PIC_COL + 1, DEXNAV_PIC_ROW + 3
	xor a
	ld c, 4
.sub_row
	ld b, 4
	push hl
.sub_col
	ld [hli], a
	inc a ; substitute-front.png is converted row by row
	dec b
	jr nz, .sub_col
	pop hl
	ld de, SCREEN_WIDTH
	add hl, de
	dec c
	jr nz, .sub_row
	ret

; Helpers

DexNav_FillBox:
; Fills b rows of c bytes at hl (a wTileMap or wAttrMap coord) with a.
	ld d, a
.row
	push bc
	push hl
	ld a, d
.col
	ld [hli], a
	dec c
	jr nz, .col
	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
	pop bc
	dec b
	jr nz, .row
	ret

DexNav_BlackBox:
; b rows of c blank tiles at hl on the UI palette (color 0 = black).
	push hl
	push bc
	ld a, " "
	call DexNav_FillBox
	pop bc
	pop hl
	ld de, wAttrMap - wTileMap
	add hl, de
	ld a, DEXNAV_PAL_UI
	jr DexNav_FillBox

DexNav_BoxRow:
; A full-width row at hl: tile a, then d across, then e.
	ld [hli], a
	ld a, d
	ld b, SCREEN_WIDTH - 2
.loop
	ld [hli], a
	dec b
	jr nz, .loop
	ld [hl], e
	ret

DexNav_Pill:
; Black pill with white string de at hl: cap, string, cap.
	ld [hl], DEXNAV_UI_TILE + DN_PILL_L
	inc hl
	rst PlaceString
	ld h, b
	ld l, c
	ld [hl], DEXNAV_UI_TILE + DN_PILL_R
	ret

DexNav_GetString:
; de = string a in table hl.
	ld c, a
	ld b, 0
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld d, [hl]
	ld e, a
	ret

DexNav_PlaceLandmark:
; Landmark name centered on row 2. "¯" (a line break on the Town Map) is
; shown as a space.
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	call GetWorldMapLocation
	ld e, a
	farcall GetLandmarkName
	ld hl, wStringBuffer1
	ld c, 0
.loop
	ld a, [hl]
	cp "@"
	jr z, .done
	cp "¯"
	jr nz, .next
	ld [hl], " "
.next
	inc hl
	inc c
	jr .loop

.done
	ld a, SCREEN_WIDTH
	sub c
	srl a
	ld c, a
	ld b, 0
	hlcoord 0, 2
	add hl, bc
	ld de, wStringBuffer1
	rst PlaceString
	ret

DexNavTimeOfDayStrings:
; indexed by wTimeOfDay
	dw .Morn
	dw .Day
	dw .Nite
	dw .Eve
.Morn: db "Morning@"
.Day:  db "Day@"
.Nite: db "Night@"
.Eve:  db "Evening@"

DexNavPageStrings:
	dw .Wild
	dw .Surf
	dw .Rods
	dw .Other
.Wild:  db "Wild@"
.Surf:  db "Surf@"
.Rods:  db "Rods@"
.Other: db "Other@"

DexNavLabelStrings:
; from DEXNAV_OLD_ROD
	dw .Old
	dw .Good
	dw .Super
	dw .Headbutt
	dw .Rock
.Old:      db "Old@"
.Good:     db "Good@"
.Super:    db "Super@"
.Headbutt: db "Headbutt@"
.Rock:     db "Rock@"

DexNavExitString:    db "B Exit@"
DexNavUnknownString: db "?????@"
DexNavEmptyString1:  db "No wild@"
DexNavEmptyString2:  db "Pokémon@"
DexNavEmptyString3:  db "here.@"

DexNavUIGFX:
INCBIN "gfx/dexnav/ui.2bpp"
