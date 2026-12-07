; "Dance theatre" intro movie.
;
; A dark green stage curtain rises on a Kimono Girl who introduces the story,
; then the cast is presented one by one, act by act. Each trainer slides in
; from the right as a silhouette on a dark stage, a spotlight comes up on
; them, their signature Pokémon appears in the light (cry + frontpic
; animation, with DV-varied colors from their party), then the lights go
; down and the silhouettes slide off left.
;
; Screen layout (tile rows):
;   0-3    curtain (raised); it covers rows 0-11 when lowered
;   4      gap (top of the spotlight cone)
;   5-11   stage band (one 7x7 pic tall)
;   12-13  floor (dark, with a lit pool under the spotlight)
;   14     blank
;   15-17  blank
; Text boxes (the Kimono Girl's lines and the character titles) are the same
; 2-line box at rows 14-17, below the floor, so the stage never shifts.
;
; Curtain moves and slides use the hblank LY overrides: while the curtain
; moves, hLCDCPointer points at rSCY; while a character slides, at rSCX.
; Only one of those happens at a time. The overrides are always switched off
; before calling engine routines that change rSVBK, because the hblank handler
; reads wLYOverrides from whatever WRAM bank is active.
;
; Lighting is palette work only: palettes 1-6 are mixed between a "dark" set
; (silhouettes, dim floor) and a "lit" set by wTheatreLight (0-8). The cone
; and floor-pool tiles/maps come from gfx/intro/make_theatre_gfx.py.
;
; Palettes:
;   0  backdrop + curtain (color 0 is the dark backdrop; engine DMA copies fill
;      off-screen BG map columns with palette 0 spaces, so it must stay dark)
;   1  spotlight beam   2 trainer   3 Pokémon   4 second Pokémon (finale)
;   5  lit floor        6 floor edge/dark floor 7 text
;
; VRAM (BG tiles):
;   bank 0 $00-$30  Pokémon base pic (written by FrontpicPredef)
;   bank 0 $31-$39  curtain, lit floor, dark floor tiles
;   bank 0 $3a-$6a  trainer pic
;   bank 0 $6b-$7e  floor-pool edge tiles (THEATRE_TILE_FLOOR_EDGE)
;   bank 0 $7f      space
;   bank 0 $80-$ff  font + textbox frame
;   bank 1 $00-$7e  animated Pokémon frames (FrontpicPredef), overflow from $80
;                   (Kleavor, the largest, ends at $dc)
;   bank 1 $7f      blank (shown while the animation turns on VRAM bank 1)
;   bank 1 $80-$b0  Ho-Oh's static copy during the finale
;   bank 1 $e0-$ff  spotlight cone tiles (THEATRE_TILE_LIGHT)

THEATRE_TILE_CURTAIN EQU $31 ; 4 tiles, 32-px stripe period
THEATRE_TILE_FLOOR   EQU $35 ; 4 tiles: plank A (2), plank B (2)
THEATRE_TILE_DARK_FLOOR EQU $39
THEATRE_NUM_BASE_TILES  EQU 9
THEATRE_TILE_TRAINER EQU $3a
THEATRE_TILE_BLANK   EQU " "
THEATRE_TILE_HOOH    EQU $80 ; bank 1, finale only

THEATRE_PAL_BACK    EQU 0 ; backdrop + curtain
THEATRE_PAL_BEAM    EQU 1
THEATRE_PAL_TRAINER EQU 2
THEATRE_PAL_MON     EQU 3
THEATRE_PAL_MON2    EQU 4
THEATRE_PAL_FLOOR   EQU 5
THEATRE_PAL_FLOOR2  EQU 6
THEATRE_NUM_LIGHT_PALS EQU 6 ; palettes 1-6 fade with the lights

THEATRE_LIGHTS_UP EQU 8

; Kimono Girl text pacing (frames). A 2-line page of 6-7 words is on screen
; for about 2 s (~4 words/s at a 9th-grade reading level).
THEATRE_TYPE_SPEED EQU 1  ; per letter
THEATRE_LINE_HOLD  EQU 35 ; after each line within a page
THEATRE_PAGE_HOLD  EQU 75 ; after the last line of a page

THEATRE_CURTAIN_UP   EQU 4 * 8  ; bottom edge of the raised curtain (line)
THEATRE_CURTAIN_DOWN EQU 12 * 8 ; bottom edge of the lowered curtain
THEATRE_BAND_TOP     EQU 5 * 8  ; first line of the stage band
THEATRE_BAND_LINES   EQU 7 * 8

THEATRE_MON_COL     EQU 3
THEATRE_TRAINER_COL EQU 10
THEATRE_KIMONO_COL  EQU 6
THEATRE_VESPER_COL  EQU 6
THEATRE_HOOH_COL    EQU 0
THEATRE_LUGIA_COL   EQU 12
THEATRE_STAGE_ROW   EQU 5

; script commands (anything else is a trainer class)
THEATRE_ACT EQU $fe
THEATRE_END EQU $ff

; scratch, in the same WRAM bank as wLYOverrides (unused by this intro)
wTheatreSavedSP   EQUS "wLYOverridesBackup"     ; dw
wTheatreScriptPtr EQUS "wLYOverridesBackup + 2" ; dw
wTheatreDVs       EQUS "wLYOverridesBackup + 4" ; 3 DV bytes + shiny byte
wTheatreLineBuf   EQUS "wLYOverridesBackup + 8" ; SCREEN_WIDTH - 2 bytes
wTheatreLight     EQUS "wLYOverridesBackup + 26" ; 0 (dark) - THEATRE_LIGHTS_UP
wTheatreDarkPals  EQUS "wLYOverridesBackup + 27" ; palettes 1-6, lights down
wTheatreLitPals   EQUS "wLYOverridesBackup + 75" ; palettes 1-6, lights up
wTheatreChan      EQUS "wLYOverridesBackup + 123" ; 6 bytes: dark R G B, lit R G B
wTheatreMusic     EQUS "wLYOverridesBackup + 129" ; restarted if it ends (0 = none)

INCLUDE "data/movies/theatre_lights.asm"

CrystalIntro:
	ld hl, rIE
	set LCD_STAT, [hl]
	ldh a, [rSVBK]
	push af
	ld a, BANK(wLYOverrides)
	ldh [rSVBK], a
	ldh a, [hInMenu]
	push af
	ldh a, [hVBlank]
	push af
	xor a
	ldh [hVBlank], a
	ldh [hMapAnims], a
	ld [wJumptableIndex], a
	inc a
	ldh [hInMenu], a
	; remember the stack so a button press can leave from anywhere
	ld hl, sp+0
	ld a, l
	ld [wTheatreSavedSP], a
	ld a, h
	ld [wTheatreSavedSP + 1], a
	call TheatreIntro
	jr .done

.ShutOffMusic:
	ld de, MUSIC_NONE
	call PlayMusic

.done
	ld a, BANK(wLYOverrides)
	ldh [rSVBK], a
	xor a
	ldh [rVBK], a
	call ClearBGPalettes
	xor a
	ldh [hLCDCPointer], a
	call Theatre_ClearOverrides
	call ClearSprites
	call ClearTileMap
	xor a
	ldh [hSCX], a
	ldh [hSCY], a
	ld [wBoxAlignment], a
	ld a, $7
	ldh [hWX], a
	ld a, $90
	ldh [hWY], a
	pop af
	ldh [hVBlank], a
	pop af
	ldh [hInMenu], a
	pop af
	ldh [rSVBK], a
	ld hl, rIE
	res LCD_STAT, [hl]
	ret

Theatre_Abort:
	ld a, BANK(wLYOverrides)
	ldh [rSVBK], a
	ld hl, wTheatreSavedSP
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld sp, hl
	jr CrystalIntro.ShutOffMusic

Theatre_Delay:
; Wait c frames. Any button ends the intro.
.loop
	call DelayFrame
	push bc
	push de
	push hl
	call JoyTextDelay
	pop hl
	pop de
	pop bc
	ldh a, [hJoyLast]
	and BUTTONS
	jr nz, Theatre_Abort
	call Theatre_KeepMusic
	dec c
	jr nz, .loop
	ret

Theatre_KeepMusic:
; Restart wTheatreMusic when it ends. The act 1 track doesn't loop.
	ld a, [wTheatreMusic]
	and a
	ret z
	push hl
	ld hl, wChannel1Flags
	bit SOUND_CHANNEL_ON, [hl]
	jr nz, .playing
	ld hl, wChannel2Flags
	bit SOUND_CHANNEL_ON, [hl]
	jr nz, .playing
	ld hl, wChannel3Flags
	bit SOUND_CHANNEL_ON, [hl]
	jr nz, .playing
	ld hl, wChannel4Flags
	bit SOUND_CHANNEL_ON, [hl]
	jr nz, .playing
	push de
	ld e, a
	ld d, 0
	call PlayMusic
	pop de
.playing
	pop hl
	ret

TheatreIntro:
	call Theatre_Init
	ld de, MUSIC_DANCING_HALL
	call Theatre_PlayActMusic
	ld c, 60
	call Theatre_Delay

; Act 1 opens on the Kimono Girl: the curtain rises on her silhouette
	ld a, KIMONO_GIRL_1
	call Theatre_LoadTrainer
	call Theatre_PrepareCurtainRise
	hlcoord THEATRE_KIMONO_COL, THEATRE_STAGE_ROW
	call Theatre_PlaceTrainer
	ld hl, TheatreLightMap_Kimono
	call Theatre_PlaceLightMap
	ld e, 1
	call Theatre_RaiseCurtain
	ld c, 30
	call Theatre_Delay
	ld b, THEATRE_LIGHTS_UP
	call Theatre_LightTo
	ld c, 30
	call Theatre_Delay

	call Theatre_KimonoSpeech
	; close the box: blank it first, then put the lit floor back
	hlcoord 0, 14
	lb bc, 4, SCREEN_WIDTH
	call ClearBox
	call Theatre_ApplyTiles
	call Theatre_DrawDarkFloor
	ld hl, TheatreLightMap_Kimono
	call Theatre_PlaceLightMap
	ld c, 30
	call Theatre_Delay
	ld b, 0
	call Theatre_LightTo
	ld c, 15
	call Theatre_Delay
	call Theatre_KimonoExit

	; every other character uses the trainer + Pokémon spotlight
	call Theatre_DrawDarkFloor
	call Theatre_ApplyMaps
	ld hl, TheatreLightGFX_Pair
	ld c, THEATRE_LIGHT_PAIR_TILES
	call Theatre_LoadLightTiles
	ld hl, TheatreFloorGFX_Pair
	ld c, THEATRE_FLOOR_PAIR_TILES
	call Theatre_LoadFloorTiles
	ld c, 20
	call Theatre_Delay

; The cast
	ld hl, TheatreCast
.loop
	ld a, [hli]
	cp THEATRE_END
	jr z, .finale
	cp THEATRE_ACT
	jr nz, .character
	ld a, [hli]
	ld e, a
	ld d, 0
	ld a, l
	ld [wTheatreScriptPtr], a
	ld a, h
	ld [wTheatreScriptPtr + 1], a
	call Theatre_ActBreak
	jr .next

.character
	call Theatre_Character
.next
	ld hl, wTheatreScriptPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jr .loop

.finale
	jmp Theatre_Finale

Theatre_Character:
; a = trainer class, hl = rest of the script entry
	push hl
	call Theatre_LoadTrainer
	pop hl
	ld e, THEATRE_PAL_MON
	call Theatre_LoadMon ; hl -> title (two strings)
	push hl
	call Theatre_SkipString
	call Theatre_SkipString
	ld a, l
	ld [wTheatreScriptPtr], a
	ld a, h
	ld [wTheatreScriptPtr + 1], a

	ld a, LOW(-(SCREEN_WIDTH - THEATRE_TRAINER_COL) * 8)
	hlcoord THEATRE_TRAINER_COL, THEATRE_STAGE_ROW
	call Theatre_SlideIn
	ld hl, TheatreLightMap_Pair
	call Theatre_PlaceLightMap
	ld c, 12
	call Theatre_Delay
	ld b, THEATRE_LIGHTS_UP
	call Theatre_LightTo
	ld c, 15
	call Theatre_Delay
	pop de
	call Theatre_ShowTitle
	ld c, 20
	call Theatre_Delay
	hlcoord THEATRE_MON_COL, THEATRE_STAGE_ROW
	ld e, THEATRE_PAL_MON
	call Theatre_ShowMon
	ld c, 110
	call Theatre_Delay
	call Theatre_ClearTitle
	ld c, 12
	call Theatre_Delay
	ld b, 0
	call Theatre_LightTo
	ld c, 12
	call Theatre_Delay
	call Theatre_SlideOutLeft
	ld c, 12
	jmp Theatre_Delay

Theatre_ActBreak:
; de = music for the next act
	call Theatre_CloseAct
	; fallthrough
Theatre_OpenAct:
	ld c, 40
	call Theatre_Delay
	call Theatre_PrepareCurtainRise
	ld e, 2
	call Theatre_RaiseCurtain
	ld c, 20
	jmp Theatre_Delay

Theatre_CloseAct:
; Lower the curtain and switch to music de.
	push de
	ld e, 2
	call Theatre_LowerCurtain
	ld de, MUSIC_NONE
	call Theatre_PlayActMusic
	ld c, 20
	call Theatre_Delay
	pop de
	; fallthrough
Theatre_PlayActMusic:
	ld a, e
	ld [wTheatreMusic], a
	jmp PlayMusic

Theatre_Finale:
; Emperor Vesper between Ho-Oh and Lugia, under a crimson house light.
; Three pics need 21 columns, but Vesper's pic has a blank column on each
; side, so the birds overlap those.
	ld de, MUSIC_CHAMPION_BATTLE
	call Theatre_CloseAct
	ld hl, TheatreScheme_Crimson
	call Theatre_SetScheme
	call Theatre_DrawDarkFloor
	call Theatre_ApplyMaps
	ld hl, TheatreLightGFX_Finale
	ld c, THEATRE_LIGHT_FINALE_TILES
	call Theatre_LoadLightTiles
	ld hl, TheatreFloorGFX_Finale
	ld c, THEATRE_FLOOR_FINALE_TILES
	call Theatre_LoadFloorTiles
	call Theatre_OpenAct

	ld a, MEJIMI
	call Theatre_LoadTrainer
	ld hl, TheatreFinaleHoOh
	ld e, THEATRE_PAL_MON
	call Theatre_LoadMon
	ld a, LOW(-(SCREEN_WIDTH - THEATRE_VESPER_COL) * 8)
	hlcoord THEATRE_VESPER_COL, THEATRE_STAGE_ROW
	call Theatre_SlideIn
	ld hl, TheatreLightMap_Finale
	call Theatre_PlaceLightMap
	ld c, 20
	call Theatre_Delay
	ld b, THEATRE_LIGHTS_UP
	call Theatre_LightTo
	ld c, 15
	call Theatre_Delay
	ld de, TheatreText_Vesper
	call Theatre_ShowTitle
	ld c, 20
	call Theatre_Delay

	hlcoord THEATRE_HOOH_COL, THEATRE_STAGE_ROW
	ld e, THEATRE_PAL_MON | X_FLIP ; mirrored, facing Vesper
	call Theatre_ShowMon
	ld c, 20
	call Theatre_Delay
	call Theatre_MoveHoOhToBank1

	ld hl, TheatreFinaleLugia
	ld e, THEATRE_PAL_MON2
	call Theatre_LoadMon
	hlcoord THEATRE_LUGIA_COL, THEATRE_STAGE_ROW
	ld e, THEATRE_PAL_MON2
	call Theatre_ShowMon
	ld c, 180
	call Theatre_Delay
	call Theatre_ClearTitle
	ld c, 12
	call Theatre_Delay
	ld b, 0
	call Theatre_LightTo
	ld c, 30
	call Theatre_Delay
	ld e, 1
	call Theatre_LowerCurtain
	ld c, 90
	jmp Theatre_Delay

Theatre_MoveHoOhToBank1:
; After its animation, Ho-Oh is drawn from bank 0 tiles $00-$30, which
; Lugia's pic is about to replace. Bank 1 $00-$30 still holds the same
; image, so switching the attributes first changes nothing on screen.
; Then copy Ho-Oh to bank 1 $80 and point the tilemap there.
	call Theatre_EngineBanks
	ld a, 1
	ldh [rVBK], a
	ld de, vTiles4 tile (THEATRE_TILE_HOOH - $80)
	farcall GetFrontpic
	xor a
	ldh [rVBK], a
	call Theatre_IntroBank
	hlcoord THEATRE_HOOH_COL, THEATRE_STAGE_ROW, wAttrMap
	lb bc, 7, 7
	ld a, THEATRE_PAL_MON | VRAM_BANK_1 | X_FLIP ; still mirrored
	call FillBoxWithByte
	call Theatre_ApplyAttrs
	ld a, THEATRE_TILE_HOOH
	ldh [hGraphicStartTile], a
	ld a, 1
	ld [wBoxAlignment], a
	hlcoord THEATRE_HOOH_COL, THEATRE_STAGE_ROW
	lb bc, 7, 7
	predef PlaceGraphic
	xor a
	ld [wBoxAlignment], a
	jmp Theatre_ApplyTiles

; ---------------------------------------------------------------------------
; Setup

Theatre_Init:
	call ClearSprites
	call DisableLCD
	xor a
	ld [wBoxAlignment], a
	ldh [hBGMapMode], a
	ldh [hSCX], a
	ldh [hSCY], a
	ldh [hLCDCPointer], a
	ld a, $7
	ldh [hWX], a
	ld a, $90
	ldh [hWY], a
	ld a, LOW(vBGMap0)
	ldh [hBGMapAddress], a
	ld a, HIGH(vBGMap0)
	ldh [hBGMapAddress + 1], a
	call Theatre_ClearOverrides

	; attributes: the dark backdrop until drawn
	ld a, 1
	ldh [rVBK], a
	ld hl, vBGMap0
	ld bc, BG_MAP_WIDTH * BG_MAP_HEIGHT
	ld a, THEATRE_PAL_BACK
	rst ByteFill
	ld hl, vTiles2 tile THEATRE_TILE_BLANK
	ld bc, 1 tiles
	xor a
	rst ByteFill
	xor a
	ldh [rVBK], a
	ld hl, vBGMap0
	ld bc, BG_MAP_WIDTH * BG_MAP_HEIGHT
	ld a, THEATRE_TILE_BLANK
	rst ByteFill

	ld hl, TheatreGFX
	ld de, vTiles2 tile THEATRE_TILE_CURTAIN
	ld bc, THEATRE_NUM_BASE_TILES tiles
	rst CopyBytes
	ld hl, TheatreLightGFX_Kimono
	ld c, THEATRE_LIGHT_KIMONO_TILES
	call Theatre_LoadLightTiles
	ld hl, TheatreFloorGFX_Kimono
	ld c, THEATRE_FLOOR_KIMONO_TILES
	call Theatre_LoadFloorTiles
	call LoadStandardFont
	call LoadFontsExtra

	; curtain down, dark floor, empty box area
	hlcoord 0, 0
	ld b, 12
	call Theatre_DrawCurtainRows
	call Theatre_DrawDarkFloor
	call Theatre_CopyMapsLCDOff

	call Theatre_InitPals
	ld hl, TheatreScheme_Navy
	call Theatre_SetScheme
	call EnableLCD
	ld a, 1
	ldh [hBGMapMode], a
	ret

Theatre_CopyMapsLCDOff:
	ld a, 1
	ldh [rVBK], a
	hlcoord 0, 0, wAttrMap
	call .copy
	xor a
	ldh [rVBK], a
	hlcoord 0, 0
.copy
	ld de, vBGMap0
	ld b, SCREEN_HEIGHT
.row
	ld c, SCREEN_WIDTH
.col
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .col
	ld a, e
	add BG_MAP_WIDTH - SCREEN_WIDTH
	ld e, a
	adc d
	sub e
	ld d, a
	dec b
	jr nz, .row
	ret

Theatre_InitPals:
	ld hl, TheatrePals
	ld de, wBGPals1
	ld bc, 8 palettes
	rst CopyBytes
	; fallthrough
Theatre_CommitPals:
; Stop the vblank BG map copy first: a palette update and a BG map half in
; the same vblank overrun it, and the late VRAM writes are lost.
	xor a
	ldh [hBGMapMode], a
	ld hl, wBGPals1
	ld de, wBGPals2
	ld bc, 8 palettes
	rst CopyBytes
	ld a, 1
	ldh [hCGBPalUpdate], a
	ret

Theatre_ApplyMaps:
; Copy wAttrMap, then wTileMap, to the screen and wait until both are done.
; (The vblank copy goes in halves; 3 frames each leaves room for a skipped one.)
	call Theatre_ApplyAttrs
	; fallthrough
Theatre_ApplyTiles:
	ld a, 1
	jr Theatre_ApplyMode

Theatre_ApplyAttrs:
	ld a, 2
Theatre_ApplyMode:
	ldh [hBGMapMode], a
	ld c, 3
	call DelayFrames
	ld a, 1 ; keep copying tiles (typing, slides)
	ldh [hBGMapMode], a
	ret

Theatre_EngineBanks:
; Engine routines expect WRAM bank 1. Overrides must be off here.
	xor a
	ldh [hLCDCPointer], a
	ld a, 1
	ldh [rSVBK], a
	ret

Theatre_IntroBank:
	ld a, BANK(wLYOverrides)
	ldh [rSVBK], a
	ret

; ---------------------------------------------------------------------------
; Tilemap pieces

Theatre_DrawCurtainRows:
; Draw b rows of curtain starting at tilemap hl.
.row
	ld c, 0
.col
	ld a, c
	and %11
	add THEATRE_TILE_CURTAIN
	ld [hl], a
	push hl
	ld de, wAttrMap - wTileMap
	add hl, de
	ld [hl], THEATRE_PAL_BACK
	pop hl
	inc hl
	inc c
	ld a, c
	cp SCREEN_WIDTH
	jr nz, .col
	dec b
	jr nz, .row
	ret

Theatre_DrawDarkFloor:
; Rows 12-13: unlit floor. Rows 14-17: blank.
	hlcoord 0, 12
	lb bc, 2, SCREEN_WIDTH
	ld a, THEATRE_TILE_DARK_FLOOR
	call FillBoxWithByte
	hlcoord 0, 12, wAttrMap
	lb bc, 2, SCREEN_WIDTH
	ld a, THEATRE_PAL_FLOOR2
	call FillBoxWithByte
	hlcoord 0, 14
	lb bc, 4, SCREEN_WIDTH
	call ClearBox
	hlcoord 0, 14, wAttrMap
	lb bc, 4, SCREEN_WIDTH
	ld a, PAL_BG_TEXT
	jmp FillBoxWithByte

Theatre_PlaceLightMap:
; hl = light map: rows 4-13 of tile, attr pairs (attr $ff = leave alone).
	decoord 0, 4
	ld bc, 10 * SCREEN_WIDTH
.loop
	ld a, [hli]
	push af
	ld a, [hli]
	cp $ff
	jr z, .skip
	push hl
	push bc
	ld h, d
	ld l, e
	ld bc, wAttrMap - wTileMap
	add hl, bc
	ld [hl], a
	pop bc
	pop hl
	pop af
	ld [de], a
	jr .next
.skip
	pop af
.next
	inc de
	dec bc
	ld a, b
	or c
	jr nz, .loop
	jmp Theatre_ApplyMaps

Theatre_LoadLightTiles:
; Copy c tiles from hl to VRAM bank 1 at THEATRE_TILE_LIGHT.
; Overrides must be off.
	ld a, 1
	ldh [rVBK], a
	ld d, h
	ld e, l
	ld hl, vTiles4 tile (THEATRE_TILE_LIGHT - $80)
	ldh a, [hROMBank]
	ld b, a
	call Get2bpp
	xor a
	ldh [rVBK], a
	ret

Theatre_LoadFloorTiles:
; Copy c tiles from hl to VRAM bank 0 at THEATRE_TILE_FLOOR_EDGE.
; Overrides must be off.
	ld d, h
	ld e, l
	ld hl, vTiles2 tile THEATRE_TILE_FLOOR_EDGE
	ldh a, [hROMBank]
	ld b, a
	jmp Get2bpp

Theatre_ClearStage:
; Rows 4-11: blank.
	hlcoord 0, 4
	lb bc, 8, SCREEN_WIDTH
	call ClearBox
	hlcoord 0, 4, wAttrMap
	lb bc, 8, SCREEN_WIDTH
	ld a, THEATRE_PAL_BACK
	jmp FillBoxWithByte

Theatre_PlaceTrainer:
; Trainer pic at tilemap hl.
	push hl
	ld de, wAttrMap - wTileMap
	add hl, de
	lb bc, 7, 7
	ld a, THEATRE_PAL_TRAINER
	call FillBoxWithByte
	pop hl
	ld a, THEATRE_TILE_TRAINER
	ldh [hGraphicStartTile], a
	lb bc, 7, 7
	predef_jump PlaceGraphic

Theatre_ClearColumn:
; Blank column a of the stage band (tiles only).
	ld e, a
	ld d, 0
	hlcoord 0, THEATRE_STAGE_ROW
	add hl, de
	ld de, SCREEN_WIDTH
	ld b, 7
.loop
	ld [hl], THEATRE_TILE_BLANK
	add hl, de
	dec b
	jr nz, .loop
	ret

; ---------------------------------------------------------------------------
; Loading trainers and Pokémon (overrides must be off)

Theatre_LoadTrainer:
; a = trainer class: pic to THEATRE_TILE_TRAINER, colors to THEATRE_PAL_TRAINER
	push af
	call Theatre_EngineBanks
	pop af
	push af
	ld [wTrainerClass], a
	ld de, vTiles2 tile THEATRE_TILE_TRAINER
	farcall GetTrainerPic
	call Theatre_IntroBank
	pop af
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld de, TrainerPalettes
	add hl, de
	ld de, wTheatreLitPals + (THEATRE_PAL_TRAINER - 1) palettes + 2
	ld bc, 4
	ld a, BANK(TrainerPalettes)
	call FarCopyBytes
	jmp Theatre_ApplyLight

Theatre_LoadMon:
; hl = species, form, 3 DV bytes. e = palette.
; Loads the animated frontpic and the DV-varied colors.
; Returns hl past the entry.
	push de
	call Theatre_EngineBanks
	ld a, [hli]
	ld [wCurPartySpecies], a
	ld b, a
	ld a, [hli]
	ld [wCurForm], a
	ld c, a
	push bc
	; trainer parties store $ff DVs as $00 (ReadTrainerParty converts them)
	ld de, wTheatreDVs
	ld b, 3
.dvs
	ld a, [hli]
	and a
	jr nz, .dv_ok
	dec a
.dv_ok
	push af
	call Theatre_IntroBank
	pop af
	ld [de], a
	inc de
	ld a, 1
	ldh [rSVBK], a
	dec b
	jr nz, .dvs
	push hl
	xor a
	ldh [rVBK], a
	ld de, vTiles2 tile $00
	predef FrontpicPredef
	call Theatre_IntroBank
	xor a
	ld [wTheatreDVs + 3], a ; not shiny

	pop hl
	pop bc ; b = species, c = form
	pop de ; e = palette
	push hl
	push de
	push bc
	; normal colors: PokemonPalettes + index * 8
	ld a, b
	ld b, c
	ld c, a
	call GetSpeciesAndFormIndex
	ld h, b
	ld l, c
	add hl, hl
	add hl, hl
	add hl, hl
	ld bc, PokemonPalettes
	add hl, bc
	pop bc
	pop de
	push de
	push bc
	call Theatre_PalAddress ; de = lit palette e, color 1
	push de
	ld bc, 4
	ld a, BANK(PokemonPalettes)
	call FarCopyBytes
	; vary them by the party DVs, whatever the color option says
	pop de
	pop bc
	push de
	ld hl, wTheatreDVs
	farcall CopyDVsToColorVaryDVs ; b = species
	ld a, [wInitialOptions]
	push af
	set COLOR_VARY_OPT, a
	ld [wInitialOptions], a
	pop af
	pop hl
	push af
	farcall VaryColorsByDVs
	pop af
	ld [wInitialOptions], a
	call Theatre_IntroBank
	call Theatre_ApplyLight
	pop de
	pop hl
	ret

Theatre_PalAddress:
; de = wTheatreLitPals palette (e - 1) + 2
	ld a, e
	add a
	add a
	add a
	add LOW(wTheatreLitPals - 1 palettes + 2)
	ld e, a
	ld a, HIGH(wTheatreLitPals - 1 palettes + 2)
	adc 0
	ld d, a
	ret

Theatre_ShowMon:
; Place the loaded Pokémon at tilemap hl with attributes e, then play its cry
; and frontpic animation. If e has X_FLIP, the pic is mirrored: wBoxAlignment
; makes PlaceGraphic and the animation lay the columns out right to left, and
; the attribute flips each tile.
	ld a, e
	and X_FLIP
	jr z, .got_alignment
	ld a, 1
.got_alignment
	ld [wBoxAlignment], a
	push hl
	push hl
	ld bc, wAttrMap - wTileMap
	add hl, bc
	lb bc, 7, 7
	ld a, e
	call FillBoxWithByte
	call Theatre_ApplyAttrs
	pop hl
	xor a
	ldh [hGraphicStartTile], a
	lb bc, 7, 7
	predef PlaceGraphic
	call Theatre_ApplyTiles
	call Theatre_EngineBanks
	pop hl
	lb de, $0, ANIM_MON_NORMAL
	predef AnimateFrontpic
	xor a
	ld [wBoxAlignment], a
	ldh [rVBK], a
	call Theatre_IntroBank
	ld a, 1
	ldh [hBGMapMode], a
	ret

; ---------------------------------------------------------------------------
; Text

Theatre_KimonoSpeech:
; Type TheatreKimonoLines into a 2-line box. Within a page each new line
; scrolls the box up; "<PARA>" starts a new page (the box is cleared).
; The list ends with an empty string.
	call Theatre_OpenDialog
	ld de, TheatreKimonoLines
.page
	hlcoord 1, 15
	call .type
	ld a, [de]
	cp "@"
	jr z, .done
	cp "<PARA>"
	jr z, .new_page
	ld c, THEATRE_LINE_HOLD
	call Theatre_Delay
	hlcoord 1, 16
	call .type
.loop
	ld a, [de]
	cp "@"
	jr z, .done
	cp "<PARA>"
	jr z, .new_page
	ld c, THEATRE_LINE_HOLD
	call Theatre_Delay
	push de
	call Theatre_ScrollDialog
	pop de
	hlcoord 1, 16
	call .type
	jr .loop

.new_page
	inc de
	ld c, THEATRE_PAGE_HOLD
	call Theatre_Delay
	push de
	hlcoord 1, 15
	lb bc, 2, SCREEN_WIDTH - 2
	call ClearBox
	ld c, 4
	call Theatre_Delay
	pop de
	jr .page

.done
	ld c, THEATRE_PAGE_HOLD
	jmp Theatre_Delay

.type
; type string de at hl, then point de past it
	push de
	call Theatre_TypeLine
	pop hl
	call Theatre_SkipString
	ld d, h
	ld e, l
	ret

Theatre_OpenDialog:
; Compact 2-line box at rows 14-17, below the floor.
	hlcoord 0, 14
	lb bc, 2, SCREEN_WIDTH - 2
	call Textbox
	jmp Theatre_ApplyMaps

Theatre_TypeLine:
; Type string de at hl, one letter every 2 frames. The charmap packs common
; letter pairs into single bytes, so let PlaceString expand the line first,
; then hide it and reveal it again letter by letter.
	push hl
	xor a
	ldh [hBGMapMode], a
	call PlaceString
	pop hl
	push hl
	ld de, wTheatreLineBuf
	ld bc, SCREEN_WIDTH - 2
	rst CopyBytes
	pop hl
	push hl
	lb bc, 1, SCREEN_WIDTH - 2
	call ClearBox
	ld a, 1
	ldh [hBGMapMode], a
	pop hl
	ld de, wTheatreLineBuf
	ld b, SCREEN_WIDTH - 2
.loop
	ld a, [de]
	inc de
	ld [hli], a
	cp " "
	jr z, .next
	ld c, THEATRE_TYPE_SPEED
	call Theatre_Delay
.next
	dec b
	jr nz, .loop
	ret

Theatre_ScrollDialog:
	hlcoord 1, 16
	decoord 1, 15
	ld bc, SCREEN_WIDTH - 2
	rst CopyBytes
	hlcoord 1, 16
	lb bc, 1, SCREEN_WIDTH - 2
	call ClearBox
	ld c, 2
	jmp Theatre_Delay

Theatre_ShowTitle:
; Title box, the same size as the Kimono Girl's (rows 14-17), with the two
; strings at de (rank, then name) centered on rows 15 and 16.
	push de
	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 14
	lb bc, 2, SCREEN_WIDTH - 2
	call Textbox
	pop de
	hlcoord 1, 15
	call Theatre_CenterLine
	hlcoord 1, 16
	call Theatre_CenterLine
	jmp Theatre_ApplyMaps

Theatre_CenterLine:
; Print string de centered in the 18 columns starting at tilemap hl.
; The charmap packs letter pairs into single bytes, so print the string
; first, then measure it. Returns de past the string.
	push hl
	push hl
	push de
	call PlaceString
	pop hl
	call Theatre_SkipString
	ld d, h
	ld e, l
	pop hl
	push de
	; c = printed width
	ld bc, SCREEN_WIDTH - 3
	add hl, bc
	ld c, SCREEN_WIDTH - 2
.measure
	ld a, [hld]
	cp " "
	jr nz, .measured
	dec c
	jr nz, .measure
.measured
	ld a, SCREEN_WIDTH - 2
	sub c
	srl a
	jr z, .done
	ld b, a ; columns to shift right
	pop de
	pop hl
	push de
.shift
	push hl
	ld de, SCREEN_WIDTH - 3
	add hl, de
	ld d, h
	ld e, l
	dec de
	ld c, SCREEN_WIDTH - 3
.shift_loop
	ld a, [de]
	ld [hld], a
	dec de
	dec c
	jr nz, .shift_loop
	ld [hl], " "
	pop hl
	dec b
	jr nz, .shift
	pop de
	ret

.done
	pop de
	pop hl
	ret

Theatre_ClearTitle:
	hlcoord 0, 14
	lb bc, 4, SCREEN_WIDTH
	call ClearBox
	hlcoord 0, 14, wAttrMap
	lb bc, 4, SCREEN_WIDTH
	ld a, PAL_BG_TEXT
	call FillBoxWithByte
	jmp Theatre_ApplyMaps

Theatre_SkipString:
; hl = past the "@" of string hl
	ld a, [hli]
	cp "@"
	jr nz, Theatre_SkipString
	ret

; ---------------------------------------------------------------------------
; Lighting

Theatre_SetScheme:
; hl = scheme: backdrop color, then palettes 1-6 lights down, then lights up.
; Leaves the lights down.
	ld de, wBGPals1 palette THEATRE_PAL_BACK
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	ld de, wTheatreDarkPals
	ld bc, 2 * THEATRE_NUM_LIGHT_PALS palettes
	rst CopyBytes
	xor a
	ld [wTheatreLight], a
	; fallthrough

Theatre_ApplyLight:
; Palettes 1-6 = dark and lit sets mixed by wTheatreLight.
	ld hl, wTheatreDarkPals
	ld de, wBGPals1 palette 1
	ld b, THEATRE_NUM_LIGHT_PALS * NUM_PAL_COLORS
.loop
	push bc
	push de
	push hl
	call Theatre_MixColor
	pop hl
	pop de
	ld a, c
	ld [de], a
	inc de
	ld a, b
	ld [de], a
	inc de
	inc hl
	inc hl
	pop bc
	dec b
	jr nz, .loop
	jmp Theatre_CommitPals

Theatre_LightTo:
; Fade the lights to level b, one step every 2 frames.
.loop
	ld a, [wTheatreLight]
	cp b
	ret z
	jr c, .up
	dec a
	jr .set
.up
	inc a
.set
	ld [wTheatreLight], a
	push bc
	call Theatre_ApplyLight
	ld c, 2
	call Theatre_Delay
	pop bc
	jr .loop

Theatre_MixColor:
; hl = color in wTheatreDarkPals (the lit color is 6 palettes later).
; Returns bc = mixed color.
	push hl
	ld de, wTheatreChan
	call .unpack
	pop hl
	ld bc, THEATRE_NUM_LIGHT_PALS palettes
	add hl, bc
	ld de, wTheatreChan + 3
	call .unpack
	ld hl, wTheatreChan
	ld a, 3
.channel
	push af
	ld d, [hl]
	push hl
	inc hl
	inc hl
	inc hl
	ld e, [hl]
	call .mix
	pop hl
	ld [hli], a
	pop af
	dec a
	jr nz, .channel
	; pack R, G, B into bc
	ld hl, wTheatreChan
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld d, a
	and %111
	swap a
	add a
	or c
	ld c, a
	ld a, d
	srl a
	srl a
	srl a
	ld d, a
	ld a, [hl]
	add a
	add a
	or d
	ld b, a
	ret

.unpack
; color at hl -> R, G, B at de
	ld a, [hli]
	ld c, a
	ld b, [hl]
	and %11111
	ld [de], a
	inc de
	ld a, c
	swap a
	rrca
	and %111
	ld c, a
	ld a, b
	and %11
	add a
	add a
	add a
	or c
	ld [de], a
	inc de
	ld a, b
	rrca
	rrca
	and %11111
	ld [de], a
	ret

.mix
; a = (d * (8 - light) + e * light) / 8
	ld a, [wTheatreLight]
	ld b, a
	ld a, THEATRE_LIGHTS_UP
	sub b
	ld c, a
	xor a
	inc c
	jr .dark_next
.dark
	add d
.dark_next
	dec c
	jr nz, .dark
	inc b
	jr .lit_next
.lit
	add e
.lit_next
	dec b
	jr nz, .lit
	srl a
	srl a
	srl a
	ret

; ---------------------------------------------------------------------------
; hblank effects

Theatre_ClearOverrides:
	ld hl, wLYOverrides
	ld bc, wLYOverridesEnd - wLYOverrides
	xor a
	rst ByteFill
	ret

Theatre_SetBand:
; SCX = a for the stage band. The value written at index n is applied
; during hblank of line n, so it takes effect on line n + 1.
	ld hl, wLYOverrides + THEATRE_BAND_TOP - 1
	ld c, THEATRE_BAND_LINES
.loop
	ld [hli], a
	dec c
	jr nz, .loop
	ret

Theatre_SetCurtain:
; Curtain bottom edge at line b. Lines between the raised edge and b repeat
; the raised curtain rows (SCY by a multiple of 32 keeps the dither aligned).
	ld hl, wLYOverrides + THEATRE_CURTAIN_UP - 1
	ld c, THEATRE_CURTAIN_UP
.loop
	ld a, c
	cp b
	ld a, 0
	jr nc, .write
	ld a, c
	and %11100000
	cpl
	inc a ; -(line & ~31)
.write
	ld [hli], a
	inc c
	ld a, c
	cp THEATRE_CURTAIN_DOWN
	jr nz, .loop
	ret

Theatre_PrepareCurtainRise:
; With the curtain drawn into rows 0-11, take over rows 4-11 with the SCY
; overrides so the stage behind can be drawn.
	call Theatre_ClearOverrides
	ld b, THEATRE_CURTAIN_DOWN
	call Theatre_SetCurtain
	ld a, LOW(rSCY)
	ldh [hLCDCPointer], a
	call DelayFrame
	call Theatre_ClearStage
	jmp Theatre_ApplyMaps

Theatre_RaiseCurtain:
; e = pixels per frame
	ld b, THEATRE_CURTAIN_DOWN
.loop
	ld a, b
	sub e
	ld b, a
	push bc
	push de
	call Theatre_SetCurtain
	ld c, 1
	call Theatre_Delay
	pop de
	pop bc
	ld a, b
	cp THEATRE_CURTAIN_UP + 1
	jr nc, .loop
	xor a
	ldh [hLCDCPointer], a
	jmp Theatre_ClearOverrides

Theatre_LowerCurtain:
; e = pixels per frame. Ends with the curtain drawn into rows 0-11.
	call Theatre_ClearOverrides
	ld b, THEATRE_CURTAIN_UP
	call Theatre_SetCurtain
	ld a, LOW(rSCY)
	ldh [hLCDCPointer], a
	ld b, THEATRE_CURTAIN_UP
.loop
	ld a, b
	add e
	ld b, a
	push bc
	push de
	call Theatre_SetCurtain
	ld c, 1
	call Theatre_Delay
	pop de
	pop bc
	ld a, b
	cp THEATRE_CURTAIN_DOWN
	jr c, .loop
	hlcoord 0, 4
	ld b, 8
	call Theatre_DrawCurtainRows
	call Theatre_ApplyMaps
	call DelayFrame
	xor a
	ldh [hLCDCPointer], a
	jmp Theatre_ClearOverrides

Theatre_SlideIn:
; Slide the trainer in from the right to tilemap hl.
; a = starting SCX of the band (negative: the pic starts off the right edge).
	push af
	push hl
	call Theatre_ClearOverrides
	pop hl
	pop af
	push af
	push hl
	call Theatre_SetBand
	ld a, LOW(rSCX)
	ldh [hLCDCPointer], a
	call DelayFrame
	pop hl
	call Theatre_PlaceTrainer
	call Theatre_ApplyMaps
	pop af
	ld b, a
.loop
	ld a, b
	add 2
	ld b, a
	push bc
	call Theatre_SetBand
	ld c, 1
	call Theatre_Delay
	pop bc
	ld a, b
	and a
	jr nz, .loop
	xor a
	ldh [hLCDCPointer], a
	jmp Theatre_ClearOverrides

Theatre_SlideOutLeft:
; Slide the band off to the left. The BG map is only 32 tiles wide, so a
; column is blanked once it has left the screen, before it can wrap back in
; on the right.
	call Theatre_ClearOverrides
	ld a, 1 ; blanked columns reach the screen through the vblank tile copy
	ldh [hBGMapMode], a
	ld a, LOW(rSCX)
	ldh [hLCDCPointer], a
	ld b, 0
.loop
	ld a, b
	add 4
	ld b, a
	push bc
	call Theatre_SetBand
	pop bc
	push bc
	; columns 0 .. b / 8 - 1 are fully off screen
	ld a, b
	srl a
	srl a
	srl a
	and a
	jr z, .cleared
	ld c, a
.clear
	dec c
	ld a, c
	push bc
	call Theatre_ClearColumn
	pop bc
	ld a, c
	and a
	jr nz, .clear
.cleared
	ld c, 1
	call Theatre_Delay
	pop bc
	ld a, b
	cp (THEATRE_TRAINER_COL + 7) * 8
	jr c, .loop
	ld c, 4
	call Theatre_Delay
	xor a
	ldh [hLCDCPointer], a
	call Theatre_ClearOverrides
	jmp Theatre_ClearStage

Theatre_KimonoExit:
; The Kimono Girl slides off to the right.
	call Theatre_ClearOverrides
	ld a, LOW(rSCX)
	ldh [hLCDCPointer], a
	ld b, 0
.loop
	ld a, b
	sub 2
	ld b, a
	push bc
	call Theatre_SetBand
	ld c, 1
	call Theatre_Delay
	pop bc
	ld a, b
	cp LOW(-(SCREEN_WIDTH - THEATRE_KIMONO_COL) * 8)
	jr nz, .loop
	call Theatre_ClearStage
	call Theatre_ApplyTiles
	ld c, 4
	call Theatre_Delay
	xor a
	ldh [hLCDCPointer], a
	call Theatre_ClearOverrides
	jmp Theatre_ApplyMaps

; ---------------------------------------------------------------------------
; Data

TheatreCast:
; trainer class, species, form, DVs (same as their parties),
; title: rank and name, each centered on its own line
	db HOLLIS,  KLEAVOR,    PLAIN_FORM,   FAKE_PERFECT_DVS
	db "Elder@", "Silas@"
	db SANDRA,  CLEFAIRY,   PLAIN_FORM,   DVS_HP_ELECTRIC
	db "Elder@", "Sandra@"
	db SAMSARA, TYPHLOSION, HISUIAN_FORM, FAKE_PERFECT_DVS
	db "Chronicler@", "Sybil@"
	db BARBEAU, LANTURN,    PLAIN_FORM,   FAKE_PERFECT_DVS
	db "Elder@", "Remy@"
	db KANNA,   BRAVIARY,   PLAIN_FORM,   DVS_HP_PSYCHIC
	db "Hisui@", "Petra@"
	db AMOS,    GALLADE,    PLAIN_FORM,   FAKE_PERFECT_DVS
	db "Johto@", "Amos@"
	db THEATRE_ACT, MUSIC_ELITE_FOUR_BATTLE_SM
	db BOBESH,  FLAREON,    PLAIN_FORM,   DVS_HP_FIRE
	db "General@", "Tyrus@"
	db KENSEY,  VAPOREON,   PLAIN_FORM,   DVS_HP_STEEL
	db "General@", "Nemo@"
	db ADRINNA, JOLTEON,    PLAIN_FORM,   DVS_HP_ELECTRIC
	db "General@", "Andrea@"
	db THEATRE_END ; then the finale (Theatre_Finale)

TheatreFinaleHoOh:
	db HO_OH,   PLAIN_FORM, DVS_HP_FIRE
TheatreFinaleLugia:
	db LUGIA,   PLAIN_FORM, DVS_HP_DARK

TheatreKimonoLines:
; Up to 18 characters per line. "<PARA>" starts a new page (clears the box);
; within a page, each new line scrolls the 2-line box up.
; The list ends with an empty string.
	db "The legend of the@"
	db "Burned Tower:@"
	db "<PARA>"
	db "Many know of the@"
	db "lightning strike.@"
	db "<PARA>"
	db "Few know about@"
	db "the battle atop it@"
	db "where a trainer@"
	db "with hair as green@"
	db "as spring leaves@"
	db "united Johto.@"
	db "<PARA>"
	db "Watch as we dance@"
	db "their tale…@"
	db "@"

TheatreText_Vesper: db "Emperor@", "Vesper@"

TheatrePals:
; palette 0: backdrop (set by the scheme), velvet light, mid, dark
	RGB 04, 04, 09
	RGB 11, 20, 10
	RGB 04, 14, 08
	RGB 02, 08, 05
rept THEATRE_NUM_LIGHT_PALS ; filled by Theatre_ApplyLight
	RGB 00, 00, 00
	RGB 00, 00, 00
	RGB 00, 00, 00
	RGB 00, 00, 00
endr
; text
	RGB 31, 31, 31
	RGB 21, 21, 21
	RGB 10, 10, 10
	RGB 00, 00, 00

theatre_scheme: MACRO
; args: backdrop r, g, b, silhouette r, g, b
	RGB \1, \2, \3 ; backdrop
; lights down
	RGB \1, \2, \3,  \1, \2, \3,  \1, \2, \3,  \1, \2, \3 ; beam
rept 3 ; trainer, Pokémon, second Pokémon: silhouettes
	RGB \1, \2, \3,  \4, \5, \6,  \4, \5, \6,  00, 00, 00
endr
	RGB 08, 07, 03,  08, 07, 03,  06, 05, 01,  00, 00, 00 ; floor: dashes hidden
	RGB 08, 07, 03,  08, 07, 03,  06, 05, 01,  06, 05, 01 ; floor edge
; lights up
	RGB 31, 30, 24,  31, 30, 24,  \1, \2, \3,  \1, \2, \3 ; beam: spot, backdrop
rept 3 ; colors 1-2 are loaded with each trainer/Pokémon
	RGB 31, 30, 24,  31, 30, 24,  31, 30, 24,  00, 00, 00
endr
	RGB 26, 24, 17,  21, 17, 07,  16, 13, 03,  00, 00, 00 ; floor: dash, plank, shadow
	RGB 21, 17, 07,  08, 07, 03,  06, 05, 01,  16, 13, 03 ; floor edge: lit plank, dark plank, dark shadow, lit shadow
ENDM

TheatreScheme_Navy:
	theatre_scheme 04, 04, 09,  01, 01, 03
TheatreScheme_Crimson:
	theatre_scheme 07, 02, 05,  02, 00, 02

TheatreGFX:
INCBIN "gfx/intro/theatre.2bpp"

TheatreLightGFX_Kimono:
INCBIN "gfx/intro/theatre_light_kimono.2bpp"
TheatreFloorGFX_Kimono:
INCBIN "gfx/intro/theatre_floor_kimono.2bpp"
TheatreLightGFX_Pair:
INCBIN "gfx/intro/theatre_light_pair.2bpp"
TheatreFloorGFX_Pair:
INCBIN "gfx/intro/theatre_floor_pair.2bpp"
TheatreLightGFX_Finale:
INCBIN "gfx/intro/theatre_light_finale.2bpp"
TheatreFloorGFX_Finale:
INCBIN "gfx/intro/theatre_floor_finale.2bpp"
