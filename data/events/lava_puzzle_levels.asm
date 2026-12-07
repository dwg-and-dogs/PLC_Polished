; Lava puzzle levels: 10 x 9 cells, one string per row.
;   .  floor (turns to lava after Magikarp leaves it)
;   #  rock (blocks movement)
;   L  lava from the start
;   S  start (floor, exactly one per level)
; The level number is passed to Special_LavaPuzzle in hScriptVar (setval).

lava_puzzle_level: MACRO
	DEF LAVA_PUZZLE_ROWS = 0
	DEF LAVA_PUZZLE_STARTS = 0
ENDM

lava_puzzle_row: MACRO
	assert STRLEN(\1) == LAVA_PUZZLE_WIDTH, "lava puzzle rows must be 10 cells wide"
	FOR LAVA_PUZZLE_COL, 1, LAVA_PUZZLE_WIDTH + 1
		IF !STRCMP(STRSUB(\1, LAVA_PUZZLE_COL, 1), ".")
			db LAVA_CELL_FLOOR
		ELIF !STRCMP(STRSUB(\1, LAVA_PUZZLE_COL, 1), "#")
			db LAVA_CELL_ROCK
		ELIF !STRCMP(STRSUB(\1, LAVA_PUZZLE_COL, 1), "L")
			db LAVA_CELL_LAVA
		ELIF !STRCMP(STRSUB(\1, LAVA_PUZZLE_COL, 1), "S")
			db LAVA_CELL_START
			DEF LAVA_PUZZLE_STARTS += 1
		ELSE
			fail "unknown lava puzzle cell in row \1"
		ENDC
	ENDR
	DEF LAVA_PUZZLE_ROWS += 1
ENDM

end_lava_puzzle_level: MACRO
	assert LAVA_PUZZLE_ROWS == LAVA_PUZZLE_HEIGHT, "lava puzzle levels must be 9 rows tall"
	assert LAVA_PUZZLE_STARTS == 1, "lava puzzle levels need exactly one S"
ENDM

LavaPuzzleLevels:
	dw LavaPuzzleLevel0
DEF NUM_LAVA_PUZZLE_LEVELS EQU (@ - LavaPuzzleLevels) / 2

LavaPuzzleLevel0:
; test level: rocks on top, floor below, start bottom left
	lava_puzzle_level
	lava_puzzle_row "##########"
	lava_puzzle_row "##########"
	lava_puzzle_row "##########"
	lava_puzzle_row "##########"
	lava_puzzle_row ".........."
	lava_puzzle_row ".........."
	lava_puzzle_row ".........."
	lava_puzzle_row ".........."
	lava_puzzle_row "S........."
	end_lava_puzzle_level
