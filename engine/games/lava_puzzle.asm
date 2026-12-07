; Lava floor puzzle.
;
; Magikarp walks around a 10x9 grid of 16x16 cells (one screen). Floor turns
; into lava once Magikarp steps off it. Rocks block movement. Cover every
; floor cell to win; stepping into lava loses.
;
; In:  hScriptVar = level number (0 to NUM_LAVA_PUZZLE_LEVELS - 1)
; Out: hScriptVar = TRUE if solved, FALSE if Magikarp sank

LAVA_PUZZLE_WIDTH  EQU SCREEN_WIDTH / 2  ; 10
LAVA_PUZZLE_HEIGHT EQU SCREEN_HEIGHT / 2 ; 9

	const_def
	const LAVA_CELL_FLOOR ; 0
	const LAVA_CELL_ROCK  ; 1
	const LAVA_CELL_LAVA  ; 2
	const LAVA_CELL_START ; 3 (level data only; becomes floor)

LAVA_PUZZLE_STEP_FRAMES  EQU 8 ; 2 px per frame
LAVA_PUZZLE_BUMP_FRAMES  EQU 16
LAVA_PUZZLE_BUBBLE_TILE1 EQU $3c ; animated lava tiles in the cave tileset
LAVA_PUZZLE_BUBBLE_TILE2 EQU $3d

	assert wLavaPuzzleIconGFX - wLavaPuzzleGrid == LAVA_PUZZLE_WIDTH * LAVA_PUZZLE_HEIGHT

LavaPuzzle:
	ldh a, [hInMenu]
	push af
	ld a, 1
	ldh [hInMenu], a
	call ClearBGPalettes
	call ClearTileMap
	call ClearSprites
	xor a
	ldh [hBGMapMode], a
	ldh [hBGMapUpdate], a
	call DisableLCD

	ld hl, wMisc
	ld bc, wMiscEnd - wMisc
	xor a
	rst ByteFill

; cave tiles $00-$7f (floor, rocks, lava)
	ld a, BANK(TilesetCaveGFX0)
	ld hl, TilesetCaveGFX0
	ld de, vTiles2
	call FarDecompressToDE

; Magikarp icon, both frames
	call LavaPuzzle_LoadIconGFX
	ld hl, wLavaPuzzleIconGFX
	ld de, vTiles0
	ld bc, 8 tiles
	rst CopyBytes

	call LavaPuzzle_LoadLevel
	call LavaPuzzle_DrawGrid

	xor a
	ldh [hSCY], a
	ldh [hSCX], a
	ld a, %11000011 ; LCD on, $8800 tile data, no window, sprites on
	ldh [rLCDC], a
	call ApplyAttrAndTilemapInVBlank

	ld hl, LavaPuzzleBGPals
	ld de, wBGPals1
	ld bc, 8 palettes
	call FarCopyColorWRAM
	ld hl, LavaPuzzleMagikarpPal
	ld de, wOBPals1
	ld bc, 1 palettes
	call FarCopyColorWRAM
	call SetPalettes

.loop
	call LavaPuzzle_NextFrame
	call LavaPuzzle_HandleInput
	and a
	jr z, .loop

	dec a ; LAVA_PUZZLE_SOLVED?
	jr nz, .failed
	call LavaPuzzle_Solved
	ld a, TRUE
	jr .quit

.failed
	call LavaPuzzle_Sink
	xor a ; FALSE

.quit
	ldh [hScriptVar], a
	xor a
	ldh [hBGMapUpdate], a
	pop af
	ldh [hInMenu], a
	call ClearBGPalettes
	call ClearTileMap
	call ClearSprites
	ld a, %11100011
	ldh [rLCDC], a
	ret

; return values of LavaPuzzle_HandleInput / LavaPuzzle_Move
	const_def
	const LAVA_PUZZLE_CONTINUE ; 0
	const LAVA_PUZZLE_SOLVED   ; 1
	const LAVA_PUZZLE_FAILED   ; 2

LavaPuzzle_LoadIconGFX:
; Copy the icon into wLavaPuzzleIconGFX in column order (TL, BL, TR, BR) so that
; each 8-px-wide column is 32 contiguous bytes, which makes the sinking shift easy.
	ld de, wLavaPuzzleIconGFX
	ld hl, .order
	ld b, 8
.loop
	ld a, [hli]
	push hl
	push bc
	ld l, a
	ld h, 0
rept 4
	add hl, hl
endr
	ld bc, LavaPuzzleMagikarpIcon
	add hl, bc
	ld bc, 1 tiles
	rst CopyBytes
	pop bc
	pop hl
	dec b
	jr nz, .loop
	ret

.order
	db 0, 2, 1, 3 ; frame 1
	db 4, 6, 5, 7 ; frame 2

LavaPuzzle_LoadLevel:
	ldh a, [hScriptVar]
	cp NUM_LAVA_PUZZLE_LEVELS
	jr c, .ok
	xor a
.ok
	ld l, a
	ld h, 0
	add hl, hl
	ld de, LavaPuzzleLevels
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, wLavaPuzzleGrid
	lb bc, 0, 0 ; b = y, c = x
.loop
	ld a, [hli]
	cp LAVA_CELL_START
	jr nz, .not_start
	ld a, c
	ld [wLavaPuzzleX], a
	ld a, b
	ld [wLavaPuzzleY], a
	ld a, LAVA_CELL_FLOOR ; the start cell does not count toward the goal
	jr .store

.not_start
	and a ; LAVA_CELL_FLOOR?
	jr nz, .store
	push hl
	ld hl, wLavaPuzzleRemaining
	inc [hl]
	pop hl
.store
	ld [de], a
	inc de
	inc c
	ld a, c
	cp LAVA_PUZZLE_WIDTH
	jr c, .loop
	ld c, 0
	inc b
	ld a, b
	cp LAVA_PUZZLE_HEIGHT
	jr c, .loop
	ret

LavaPuzzle_DrawGrid:
	lb de, 0, 0 ; d = y, e = x
.loop
	call LavaPuzzle_DrawCell
	inc e
	ld a, e
	cp LAVA_PUZZLE_WIDTH
	jr c, .loop
	ld e, 0
	inc d
	ld a, d
	cp LAVA_PUZZLE_HEIGHT
	jr c, .loop
	ret

LavaPuzzle_GetCellPtr:
; d = y, e = x -> hl = cell in wLavaPuzzleGrid. Keeps de.
	ld a, d
	add a
	ld c, a ; y * 2
	add a
	add a   ; y * 8
	add c   ; y * 10
	add e
	ld c, a
	ld b, 0
	ld hl, wLavaPuzzleGrid
	add hl, bc
	ret

LavaPuzzle_GetCellGFX:
; d = y, e = x -> hl = 4 tile IDs + 1 attribute byte. Keeps de.
	call LavaPuzzle_GetCellPtr
	ld a, [hl]
	cp LAVA_CELL_LAVA
	jr c, .got_index
; lava: pick one of four variants by position, like block $60 in Union Cave B2F
	ld a, e
	and 1
	ld b, a
	ld a, d
	and 1
	add a
	add b
	add 2
.got_index
	ld c, a
	ld b, 0
	ld h, b
	ld l, c
	add hl, hl
	add hl, hl
	add hl, bc ; * 5
	ld bc, LavaPuzzleCellGFX
	add hl, bc
	ret

LavaPuzzle_DrawCell:
; Write cell (e, d) to wTileMap and wAttrMap. Keeps de.
	call LavaPuzzle_GetCellGFX
	push de
	push hl
; bc = y * 2 * SCREEN_WIDTH + x * 2
	ld l, d
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl ; y * 8
	ld b, h
	ld c, l
	add hl, hl
	add hl, hl ; y * 32
	add hl, bc ; y * 40
	ld a, e
	add a
	ld c, a
	ld b, 0
	add hl, bc
	ld b, h
	ld c, l
	pop de ; gfx entry
	push bc
	ld hl, wTileMap
	add hl, bc
	ld a, [de]
	inc de
	ld [hli], a
	ld a, [de]
	inc de
	ld [hl], a
	ld bc, SCREEN_WIDTH - 1
	add hl, bc
	ld a, [de]
	inc de
	ld [hli], a
	ld a, [de]
	inc de
	ld [hl], a
	ld a, [de] ; attribute
	pop bc
	ld hl, wAttrMap
	add hl, bc
	ld [hli], a
	ld [hl], a
	ld bc, SCREEN_WIDTH - 1
	add hl, bc
	ld [hli], a
	ld [hl], a
	pop de
	ret

LavaPuzzle_QueueCellUpdate:
; Ask VBlank to redraw cell (e, d) on the BG map (tiles and attributes).
; Uses the same 16x16 buffer the overworld uses when it scrolls.
	call LavaPuzzle_GetCellGFX
	push de
	ld de, wBGMapBuffer
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	ld a, [hl]
	ld hl, wBGMapPalBuffer
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	pop de
; BG map address = hBGMapAddress + y * 64 + x * 2
	push de
	ld l, d
	ld h, 0
rept 6
	add hl, hl
endr
	ld a, e
	add a
	ld c, a
	ld b, 0
	add hl, bc
	ldh a, [hBGMapAddress]
	ld c, a
	ldh a, [hBGMapAddress + 1]
	ld b, a
	add hl, bc
	ld a, l
	ld [wBGMapBufferPtrs], a
	ld a, h
	ld [wBGMapBufferPtrs + 1], a
	ld bc, BG_MAP_WIDTH
	add hl, bc
	ld a, l
	ld [wBGMapBufferPtrs + 2], a
	ld a, h
	ld [wBGMapBufferPtrs + 3], a
	pop de
	ld a, 2 ; one 16x16 cell = two 16x8 rows
	ldh [hBGMapTileCount], a
	ld a, 1
	ldh [hBGMapUpdate], a
	ret

LavaPuzzle_NextFrame:
; Draw Magikarp, animate the lava, and wait one frame.
	ld hl, wLavaPuzzleFrameCounter
	inc [hl]
	call LavaPuzzle_DrawCursor
	ld a, [wLavaPuzzleFrameCounter]
	and 7
	jmp nz, DelayFrame
; every 8 frames, show the next bubble frame (4 frames, the two tiles 2 apart)
	ld a, [wLavaPuzzleFrameCounter]
	rrca
	rrca
	rrca
	and 3
	push af
	ld de, wLavaPuzzleAnimBuffer
	call .copy_frame
	pop af
	add 2
	and 3
	call .copy_frame
	ldh a, [hROMBank]
	ld b, a
	ld c, 2
	ld de, wLavaPuzzleAnimBuffer
	ld hl, vTiles2 tile LAVA_PUZZLE_BUBBLE_TILE1
	assert LAVA_PUZZLE_BUBBLE_TILE2 == LAVA_PUZZLE_BUBBLE_TILE1 + 1
	jmp Request2bpp ; waits for the next frame

.copy_frame
; a = bubble frame -> 1 tile at de
	swap a ; * 16
	ld c, a
	ld b, 0
	ld hl, LavaPuzzleBubbleFrames
	add hl, bc
	ld bc, 1 tiles
	rst CopyBytes
	ret

LavaPuzzle_DrawCursor:
; Magikarp is 4 sprites. VRAM tiles are in column order: base+0 TL, +1 BL, +2 TR, +3 BR.
	ld a, [wLavaPuzzleY]
	swap a
	add 2 * TILE_WIDTH
	ld hl, wLavaPuzzleOffsetY
	add [hl]
	ld d, a
	ld a, [wLavaPuzzleX]
	swap a
	add TILE_WIDTH
	ld hl, wLavaPuzzleOffsetX
	add [hl]
	ld e, a
; tile base: frame 1 = 0, frame 2 = 4. Sinking always uses tiles 0-3.
	ld a, [wLavaPuzzleSinking]
	and a
	ld a, 0
	jr nz, .got_frame
	ld a, [wLavaPuzzleFrameCounter]
	and %1000
	rrca ; 0 or 4
.got_frame
	ld c, a
	ld a, [wLavaPuzzleFacing] ; 0 = left (as drawn), X_FLIP = right
	ld b, a
	and a
	jr z, .no_flip
	inc c ; flipped: left column shows the right half
	inc c
.no_flip
	ld hl, wVirtualOAM
	call .column
	ld a, e
	add TILE_WIDTH
	ld e, a
	ld a, c
	xor 2 ; the other column
	ld c, a
.column
	ld a, d
	ld [hli], a
	ld a, e
	ld [hli], a
	ld a, c
	ld [hli], a
	ld a, b
	ld [hli], a
	ld a, d
	add TILE_WIDTH
	ld [hli], a
	ld a, e
	ld [hli], a
	ld a, c
	inc a
	ld [hli], a
	ld a, b
	ld [hli], a
	ret

LavaPuzzle_HandleInput:
; Returns a = LAVA_PUZZLE_CONTINUE, LAVA_PUZZLE_SOLVED or LAVA_PUZZLE_FAILED.
	ld hl, wLavaPuzzleBumpCooldown
	ld a, [hl]
	and a
	jr z, .no_cooldown
	dec [hl]
.no_cooldown
	call GetJoypad
	ldh a, [hJoyDown]
	lb bc, 1, 0 ; b = dy, c = dx
	bit D_DOWN_F, a
	jr nz, .got_direction
	ld b, -1
	bit D_UP_F, a
	jr nz, .got_direction
	lb bc, 0, -1
	bit D_LEFT_F, a
	jr nz, .left
	ld c, 1
	bit D_RIGHT_F, a
	jr nz, .right
	xor a ; LAVA_PUZZLE_CONTINUE
	ret

.left
	xor a
	ld [wLavaPuzzleFacing], a
	jr .got_direction

.right
	ld a, X_FLIP
	ld [wLavaPuzzleFacing], a
.got_direction
	ld a, [wLavaPuzzleY]
	add b
	cp LAVA_PUZZLE_HEIGHT ; also catches -1
	jr nc, .bump
	ld d, a
	ld a, [wLavaPuzzleX]
	add c
	cp LAVA_PUZZLE_WIDTH
	jr nc, .bump
	ld e, a
	push bc
	call LavaPuzzle_GetCellPtr
	pop bc
	ld a, [hl]
	cp LAVA_CELL_ROCK
	jr z, .bump
	jr LavaPuzzle_Move

.bump
	ld a, [wLavaPuzzleBumpCooldown]
	and a
	jr nz, .done
	ld a, LAVA_PUZZLE_BUMP_FRAMES
	ld [wLavaPuzzleBumpCooldown], a
	ld de, SFX_BUMP
	call PlaySFX
.done
	xor a ; LAVA_PUZZLE_CONTINUE
	ret

LavaPuzzle_Move:
; b = dy, c = dx (each -1, 0 or 1)
	ld a, b
	add a
	ld [wLavaPuzzleDY], a
	ld a, c
	add a
	ld [wLavaPuzzleDX], a
	ld a, LAVA_PUZZLE_STEP_FRAMES
.slide
	push af
	ld hl, wLavaPuzzleOffsetY
	ld a, [wLavaPuzzleDY]
	add [hl]
	ld [hl], a
	ld hl, wLavaPuzzleOffsetX
	ld a, [wLavaPuzzleDX]
	add [hl]
	ld [hl], a
	call LavaPuzzle_NextFrame
	pop af
	dec a
	jr nz, .slide

; the cell Magikarp just left becomes lava
	ld a, [wLavaPuzzleY]
	ld d, a
	ld a, [wLavaPuzzleX]
	ld e, a
	call LavaPuzzle_GetCellPtr
	ld [hl], LAVA_CELL_LAVA
	call LavaPuzzle_DrawCell
	call LavaPuzzle_QueueCellUpdate

; move to the new cell
	xor a
	ld [wLavaPuzzleOffsetY], a
	ld [wLavaPuzzleOffsetX], a
	ld a, [wLavaPuzzleDY]
	sra a
	add d
	ld d, a
	ld [wLavaPuzzleY], a
	ld a, [wLavaPuzzleDX]
	sra a
	add e
	ld e, a
	ld [wLavaPuzzleX], a

	call LavaPuzzle_GetCellPtr
	ld a, [hl]
	cp LAVA_CELL_LAVA
	ld a, LAVA_PUZZLE_FAILED
	ret z
	ld hl, wLavaPuzzleRemaining
	dec [hl]
	ld a, LAVA_PUZZLE_SOLVED
	ret z
	xor a ; LAVA_PUZZLE_CONTINUE
	ret

LavaPuzzle_Solved:
	ld de, SFX_1ST_PLACE
	call PlaySFX
.wait_sfx
	call LavaPuzzle_NextFrame
	call CheckSFX
	jr c, .wait_sfx
	ld c, 30
	jr LavaPuzzle_WaitFrames

LavaPuzzle_Sink:
; Magikarp turns black and sinks into the lava one pixel row at a time.
	ld a, 1
	ld [wLavaPuzzleSinking], a
	ld hl, LavaPuzzleSinkPal
	ld de, wOBPals1
	ld bc, 1 palettes
	call FarCopyColorWRAM
	call SetPalettes
	ld de, SFX_EMBER
	call PlaySFX
	ld c, 20
	call LavaPuzzle_WaitFrames

	ld a, 2 * TILE_WIDTH
.sink
	push af
	call LavaPuzzle_ShiftIconDown
	ldh a, [hROMBank]
	ld b, a
	ld c, 4
	ld de, wLavaPuzzleIconGFX
	ld hl, vTiles0
	call Request2bpp
	ld c, 3
	call LavaPuzzle_WaitFrames
	pop af
	dec a
	jr nz, .sink

	call ClearSprites
	ld c, 40
	; fallthrough

LavaPuzzle_WaitFrames:
; Wait c frames, keeping the lava animated.
.loop
	push bc
	call LavaPuzzle_NextFrame
	pop bc
	dec c
	jr nz, .loop
	ret

LavaPuzzle_ShiftIconDown:
; Shift frame 1 of the icon down by one pixel row (both columns).
	ld hl, wLavaPuzzleIconGFX + 2 tiles - 1 ; left column, last byte
	call .column
	ld hl, wLavaPuzzleIconGFX + 4 tiles - 1 ; right column, last byte
.column
	ld d, h
	ld e, l
	dec hl
	dec hl
	ld c, 2 tiles - 2
.loop
	ld a, [hld]
	ld [de], a
	dec de
	dec c
	jr nz, .loop
	xor a
	ld [de], a
	dec de
	ld [de], a
	ret

LavaPuzzleCellGFX:
; 4 tile IDs (TL, TR, BL, BR), then the attribute (palette)
	db $01, $01, $01, $01, PAL_BG_BROWN ; floor
	db $0e, $0f, $1e, $1f, PAL_BG_BROWN ; rock
	db $3d, $2c, $2c, $2c, PAL_BG_RED   ; lava, even x, even y
	db $2c, $2c, $2c, $3c, PAL_BG_RED   ; lava, odd x, even y
	db $2c, $2c, $3c, $2c, PAL_BG_RED   ; lava, even x, odd y
	db $3d, $2c, $2c, $2c, PAL_BG_RED   ; lava, odd x, odd y

LavaPuzzleBGPals:
; the nite cave palettes from bg_tiles.pal (as in Union Cave)
	RGB 15,14,24, 11,11,19, 07,07,12, 00,00,00 ; gray
	RGB 15,14,24, 14,07,17, 13,00,08, 00,00,00 ; red
	RGB 15,14,24, 08,13,19, 00,11,13, 00,00,00 ; green
	RGB 15,14,24, 05,05,17, 03,03,10, 00,00,00 ; water
	RGB 30,30,11, 16,14,18, 16,14,10, 00,00,00 ; yellow
	RGB 15,14,24, 12,09,15, 08,04,05, 00,00,00 ; brown
	RGB 15,14,24, 13,12,23, 11,09,20, 00,00,00 ; roof
	RGB 31,31,16, 31,31,16, 14,09,00, 00,00,00 ; text

LavaPuzzleMagikarpPal:
; red party menu icon palette
	RGB 27,31,27, 31,19,10, 31,07,01, 00,00,00

LavaPuzzleSinkPal:
	RGB 27,31,27, 06,04,06, 03,01,03, 00,00,00

LavaPuzzleMagikarpIcon:
INCBIN "gfx/icons/magikarp.2bpp"

LavaPuzzleBubbleFrames:
INCBIN "gfx/tilesets/lava/1.2bpp"
INCBIN "gfx/tilesets/lava/2.2bpp"
INCBIN "gfx/tilesets/lava/3.2bpp"
INCBIN "gfx/tilesets/lava/4.2bpp"

INCLUDE "data/events/lava_puzzle_levels.asm"
