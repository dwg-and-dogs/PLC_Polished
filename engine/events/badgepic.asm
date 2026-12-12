; badgepic / closebadgepic script commands.
; Shows one badge (16x16, from the trainer card graphics) in a 4x4 box at the
; top middle of the screen, above the player, while a text box stays open.
; The badge spins like it does on the trainer card.

; The badge borrows four common font tiles that overworld text never uses
; (★ ↑ ↓ and the up/down arrow); CloseBadgepic reloads the font afterwards.
BADGEPIC_TILE EQU "★"
	assert BADGEPIC_TILE + 3 == "<UPDN>"

; 4x4 box at rows 1-4, columns 7-10: the badge sits at columns 8-9, straight
; above the player, and the box stays clear of an NPC standing next to them.
BADGEPIC_BOX_TOP  EQU 1
BADGEPIC_BOX_LEFT EQU 7

; VBlanks per spin frame (the trainer card also uses 8)
BADGEPIC_SPIN_DELAY EQU 8

; Tile data comes first so every frame starts on a 16-byte boundary, which
; the GDMA copy in BadgepicSpin needs (the section is ALIGN[4]).

; Uncompressed copies of the badge faces in the trainer card graphics
; (2x2 tiles each, in flag order).
BadgepicJohtoGFX: INCBIN "gfx/trainer_card/johto_badges.2bpp", 0, NUM_JOHTO_BADGES * 4 tiles
BadgepicKantoGFX: INCBIN "gfx/trainer_card/kanto_badges.2bpp", 0, (SOULBADGE + 1) * 4 tiles
; The trainer card's spin frames: "turning" ($20) and edge-on ($24).
; Johto and Kanto share them.
BadgepicSpinGFX:  INCBIN "gfx/trainer_card/johto_badges.2bpp", $20 tiles, 8 tiles
; Mirrored copies (the card flips sprites; these are BG tiles, so the flipped
; frames are stored): the "turning" frame, the Fog face, the Storm face.
BadgepicFlippedGFX: INCBIN "gfx/trainer_card/badge_spin_flipped.2bpp"
	assert (LOW(BadgepicJohtoGFX) & $f) == 0

Badgepic::
; a = badge (0-7 Johto, 8-15 Kanto slots)
	push af
	ld hl, BadgepicMenuHeader
	call LoadMenuHeader ; back up the tiles under the box
	call MenuBox
	pop af
	push af
	farcall LoadBadgepicPalette
	call UpdateTimePals
	pop af

; hl = face for the second spin; on the card, Fog and Storm come back mirrored
	ld hl, BadgepicFlippedGFX + 4 tiles
	cp FOGBADGE
	jr z, .got_face2
	ld hl, BadgepicFlippedGFX + 8 tiles
	cp STORMBADGE
	jr z, .got_face2
	ld hl, 0 ; same as the first face
.got_face2
	push hl

; de = the badge's four tiles
	ld hl, BadgepicJohtoGFX
	cp NUM_JOHTO_BADGES
	jr c, .got_gfx
	sub NUM_JOHTO_BADGES
	ld hl, BadgepicKantoGFX
.got_gfx
	ld bc, 4 tiles
	rst AddNTimes
	ld d, h
	ld e, l
	pop hl
	ld a, h
	or l
	jr nz, .face2_ok
	ld h, d
	ld l, e
.face2_ok
	push hl
	push de
	ld hl, vTiles0 tile BADGEPIC_TILE
	lb bc, BANK(BadgepicJohtoGFX), 4
	call Get2bpp

; place them in the middle of the box
	hlcoord BADGEPIC_BOX_LEFT + 1, BADGEPIC_BOX_TOP + 1
	ld a, BADGEPIC_TILE
	ld [hli], a
	inc a
	ld [hl], a
	hlcoord BADGEPIC_BOX_LEFT + 1, BADGEPIC_BOX_TOP + 2
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	call UpdateSprites
	call ApplyAttrAndTilemapInVBlank

; start the spin (BadgepicSpin runs it from VBlank)
	pop de ; face
	pop hl ; second face
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBadgepicFace)
	ldh [rSVBK], a
	ldh a, [hVBlankCounter]
	ld [wBadgepicSpinTimer], a
	xor a
	ld [wBadgepicSpinFrame], a
	ld a, l
	ld [wBadgepicFace2], a
	ld a, h
	ld [wBadgepicFace2 + 1], a
	ld a, e
	ld [wBadgepicFace], a
	ld a, d
	ld [wBadgepicFace + 1], a ; written last: this turns the spin on
	pop af
	ldh [rSVBK], a
	ret

CloseBadgepic::
	call BadgepicStopSpin ; first, so VBlank can't redraw the badge tiles
	call CloseWindow ; restore the tiles under the box
	call LoadStandardFont ; restore the borrowed font tiles
; restore the text box colors saved by LoadBadgepicPalette
; (reloading the map palettes would give the text box the map's palette 7)
	ld hl, wBadgepicSavedColors
	ld de, wBGPals1 palette PAL_BG_TEXT + 2
	ld bc, 4
	call FarCopyColorWRAM
	jmp UpdateTimePals

BadgepicSpin::
; Called by AnimateTileset during VBlank, with VRAM bank 0 and WRAM bank 1.
; Every BADGEPIC_SPIN_DELAY frames, copies the next spin frame into the badge
; tiles, in the same order as the trainer card:
; face, turning, edge-on, turning (mirrored), face 2, turning, edge-on, mirrored.
; Returns carry if it copied (the tileset animation then skips this VBlank).
	ld a, BANK(wBadgepicFace)
	ldh [rSVBK], a
	ld a, [wBadgepicFace + 1]
	and a
	jr z, .no_copy

	ld hl, wBadgepicSpinTimer
	ldh a, [hVBlankCounter]
	sub [hl]
	cp BADGEPIC_SPIN_DELAY
	jr c, .no_copy
	ldh a, [hVBlankCounter]
	ld [hl], a

	ld hl, wBadgepicSpinFrame
	ld a, [hl]
	inc a
	and %111
	ld [hl], a

	ld de, BadgepicSpinGFX ; turning
	and %11
	jr z, .face
	dec a
	jr z, .copy
	ld de, BadgepicSpinGFX + 4 tiles ; edge-on
	dec a
	jr z, .copy
	ld de, BadgepicFlippedGFX ; turning, mirrored
	jr .copy

.face
	ld hl, wBadgepicFace
	ld a, [wBadgepicSpinFrame]
	and %100
	jr z, .got_face
	ld hl, wBadgepicFace2
.got_face
	ld a, [hli]
	ld e, a
	ld d, [hl]

.copy
; general-purpose DMA: 4 tiles from de to the badge tiles
	ld a, d
	ldh [rHDMA1], a
	ld a, e
	ldh [rHDMA2], a
	ld a, HIGH(vTiles0 tile BADGEPIC_TILE)
	ldh [rHDMA3], a
	ld a, LOW(vTiles0 tile BADGEPIC_TILE)
	ldh [rHDMA4], a
	ld a, 4 - 1
	ldh [rHDMA5], a
	ld a, 1
	ldh [rSVBK], a
	scf
	ret

.no_copy
	ld a, 1
	ldh [rSVBK], a
	and a
	ret

BadgepicMenuHeader:
	db $40 ; flags
	db BADGEPIC_BOX_TOP, BADGEPIC_BOX_LEFT ; start coords
	db BADGEPIC_BOX_TOP + 3, BADGEPIC_BOX_LEFT + 3 ; end coords
	dw NULL
	db 1 ; default option
