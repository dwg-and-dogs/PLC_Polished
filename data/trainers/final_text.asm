FinalTextList_TriplePhrases:
	dbw RIVAL0, .FinalText_Rival0 
	dbw RIVAL1, .FinalText_Rival1
	dbw RIVAL_FINAL, .FinalText_RivalFinal
	dbw LYRA2,  .FinalText_Lyra2
	db -1

.FinalText_Rival0: 
	dw Rival1_1FinalPkmnText

.FinalText_Rival1: 
	dw Rival1_2FinalPkmnText 
	dw Rival1_3FinalPkmnText
	dw Rival1_4FinalPkmnText
	dw Rival1_5FinalPkmnText

.FinalText_RivalFinal: ; was Rival2. IDs 1-3 (easy/normal/hard) all use the first line ; todo check - reuses the Rival2 lines
	dw Rival2_1FinalPkmnText 
	dw Rival2_2FinalPkmnText

.FinalText_Lyra2:
	dw Lyra2_1FinalPkmnText

FinalText_TeamRocket:
	dw Proton1FinalPkmnText
	dw Proton2FinalPkmnText
	dw Petrel1FinalPkmnText
	dw Petrel2FinalPkmnText
	dw Archer1FinalPkmnText
	dw Archer2FinalPkmnText
	dw Ariana1FinalPkmnText
	dw Ariana2FinalPkmnText
	dw Giovanni1FinalPkmnText
	dw Giovanni2FinalPkmnText

FinalText_SinglePhrases:
	dw CarrieFinalPkmnText
	dw CalFinalPkmnText
	dw FalknerFinalPkmnText
	dw BugsyFinalPkmnText 
	dw WhitneyFinalPkmnText
	dw MortyFinalPkmnText 
	dw ChuckFinalPkmnText 
	dw JasmineFinalPkmnText
	dw PryceFinalPkmnText 
	dw ClairFinalPkmnText
	dw KurtFinalPkmnText
	dw MejimiFinalPkmnText
	dw BrunoFinalPkmnText
	dw SandraFinalPkmnText
	dw KurtFinalFinalPkmnText
	dw BrockFinalPkmnText
	dw SamsaraFinalPkmnText
	dw LtSurgeFinalPkmnText
	dw ErikaFinalPkmnText
	dw JanineFinalPkmnText
	dw SabrinaFinalPkmnText
	dw HollisFinalPkmnText
	dw BlueFinalPkmnText
	dw RedFinalPkmnText
	dw GoldFinalPkmnText ; GOLD (was LEAF) ; todo check
	; ...
	dw ProfOakFinalPkmnText
	dw ProfElmFinalPkmnText
	dw ProfIvyFinalPkmnText
	dw MysticalManFinalPkmnText 
	dw KarateKingFinalPkmnText
	dw PalmerFinalPkmnText
	dw JessieJamesFinalPkmnText
	dw LoreleiFinalPkmnText
	dw AgathaFinalPkmnText
	dw StevenFinalPkmnText
	dw CynthiaFinalPkmnText
	dw AmosFinalPkmnText ;new
	dw WillFinalPkmnText ; WILL ; todo check
	dw KarenFinalPkmnText ; KAREN ; todo check
	dw CaitlinFinalPkmnText ; CAITLIN ; todo check
	dw NULL
	dw NULL ;new
	dw NULL
	dw BobeshFinalPkmnText
	dw AdrinnaFinalPkmnText
	dw BarbeauFinalPkmnText
	dw NULL
	dw KannaFinalPkmnText ;new
	dw NULL
	dw NULL ; 
	dw NULL ; Kukui
	dw NULL ; Victor
	dw NULL ; trainee 
	dw TammyFinalPkmnText ;new
	dw NULL
	dw RootabegaFinalPkmnText ; ROOTABEGA ; todo check
	dw KenseyFinalPkmnText ;new
	dw ReiFinalPkmnText 
	assert @ - FinalText_SinglePhrases == 2 * (GOLD + NUM_TRAINER_CLASSES - PROF_OAK + 1), \
		"FinalText_SinglePhrases needs one entry for each class up to GOLD and from PROF_OAK on"
	