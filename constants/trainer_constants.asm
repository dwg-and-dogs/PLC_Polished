__trainer_class__ = 0

trainerclass: MACRO
\1 EQU __trainer_class__
__trainer_class__ += 1
	const_def 1
ENDM

; trainer class ids
; `trainerclass` indexes are for:
; - TrainerClassNames (see data/trainers/class_names.asm)..
; - TrainerClassAttributes (see data/trainers/attributes.asm)..
; - TrainerClassDVsAndPersonality (see data/trainers/dvs.asm)..
; - TrainerGroups (see data/trainers/party_pointers.asm)..
; - TrainerEncounterMusic (see data/trainers/encounter_music.asm)..
; - TrainerPicPointers (see data/trainers/pic_pointers.asm)..
; - TrainerPalettes (see data/trainers/palettes.asm).. ; 
; - BTTrainerClassSprites (see data/trainers/sprites.asm).-not edited 
; - BTTrainerClassGenders (see data/trainers/genders.asm).
; trainer constants are indexes for the sub-tables of TrainerGroups (see data/trainers/parties.asm)
CHRIS EQU __trainer_class__
	trainerclass TRAINER_NONE ; 0
	const PHONECONTACT_MOM
	const PHONECONTACT_BIKESHOP
	const PHONECONTACT_BILL
	const PHONECONTACT_ELM
	const PHONECONTACT_LYRA
	const PHONECONTACT_BUENA

KRIS EQU __trainer_class__ ; 
	trainerclass CARRIE ; 1 unused 

	trainerclass CAL ; 2 unused 

	trainerclass FALKNER ; 3 done  
	const FALKNER_EASY
	const FALKNER_NORMAL
	const FALKNER_HARD
	

	trainerclass BUGSY ; 4 DONE 
	const BUGSY_EASY
	const BUGSY_NORMAL
	const BUGSY_HARD

	trainerclass WHITNEY ; 5 DONE 
	const WHITNEY_EASY
	const WHITNEY_NORMAL
	const WHITNEY_HARD

	trainerclass MORTY ; 6 done 
	const MORTY_EASY
	const MORTY_NORMAL
	const MORTY_HARD

	trainerclass CHUCK ; 7 done
	const CHUCK_EASY
	const CHUCK_NORMAL
	const CHUCK_HARD

	trainerclass JASMINE ; 8 done 
	const JASMINE_EASY
	const JASMINE_NORMAL
	const JASMINE_HARD

	trainerclass PRYCE ; 9 done
	const PRYCE_EASY
	const PRYCE_NORMAL
	const PRYCE_HARD

	trainerclass CLAIR ; a DONE 
	const CLAIR_EASY
	const CLAIR_NORMAL
	const CLAIR_HARD

	trainerclass KURT ; 92
	const KURT1 ; HOLLIS , rowlet pikachu teddiursa cyndaquil gastly lv 9 
	const KURT2 ; SANDRA , oshawott yanma chikorita skiploom snubbul lv 14 
	const KURT3 ; WHITNEY , clefairy pinsir nidorina mareep sunflora lv 17 
	const KURT4 ; FALKNER , hitmontop magmar dratini electabuzz magnemite lv 21 
	const KURT5 ; dance theatre , stantler growlithe poliwhirl dugtrio grimer lv 24 
	const KURT6 ; wc dorms , eevee skarmory misdreavus dunsparce togetic lv 26
	const KURT7 ; BARBEAU , grotle gligar girafarig tauros slowpoke lv 29
	const KURT8 ; JASMINE , persian froslass drifblim seadra shuckle lv 33
	const KURT9 ; PRYCE , tauros houndour miltank muk corsola lv 36 
	const KURT10 ; SINJOH , donphan azumarill bastiodon lopunny kirlia lv 40 
	const KURT11 ; AMOS , starvia drapion roselia lucario hbraviary lv 43 
	const KURT12 ; whispering way , nidoking nidoqueen yanmega ursaring snorlax lv 46 
	const KURT13 ; TOP OF TIN TOWER , in the bell tower, high exp yield pokemon 

	trainerclass MEJIMI ; 93 DONE 
	const MEJIMI_EASY
	const MEJIMI_NORMAL
	const MEJIMI_HARD
	const MEJIMI_STADIUM_FINAL

	trainerclass BRUNO ; d

	trainerclass SANDRA ; e replaces karen DONE
	const SANDRA1_EASY
	const SANDRA1_NORMAL
	const SANDRA1_HARD
	const SANDRA2_EASY ; DONE 2
	const SANDRA2_NORMAL
	const SANDRA2_HARD
	const SANDRA_FACILITY
	const SANDRA_STADIUM
	const SANDRA_STADIUM_FINAL

	trainerclass KURT_FINAL ; f DONE 
	const KURT_FINAL_EASY
	const KURT_FINAL_NORMAL
	const KURT_FINAL_HARD
	const KURT_FINAL_STADIUM_FINAL

	trainerclass BROCK ; 10

	trainerclass SAMSARA ; 11 SYBIL 
	const SAMSARA_EASY
	const SAMSARA_NORMAL
	const SAMSARA_HARD
	const SAMSARA_FACILITY
	const SAMSARA_STADIUM
	const SAMSARA_STADIUM_FINAL

	trainerclass LT_SURGE ; 12

	trainerclass ERIKA ; 13

	trainerclass JANINE ; 14

	trainerclass SABRINA ; 15

	trainerclass HOLLIS ; 16 replaces blaine
	const HOLLIS1_EASY ;DONE
	const HOLLIS1_NORMAL
	const HOLLIS1_HARD
	const HOLLIS2_EASY; DONE 
	const HOLLIS2_NORMAL
	const HOLLIS2_HARD
	const HOLLIS_FACILITY
	const HOLLIS_STADIUM
	const HOLLIS_STADIUM_FINAL

	trainerclass BLUE ; 17

	trainerclass RED ; 18

	trainerclass GOLD ; 19 was LEAF
	const GOLD_EASY
	const GOLD_NORMAL
	const GOLD_HARD

	trainerclass RIVAL0 ; 1a
	; THREE PARTIES 

	trainerclass RIVAL1 
	const RIVAL1_1_EASY
	const RIVAL1_1_NORMAL
	const RIVAL1_1_HARD
	const RIVAL1_2_EASY
	const RIVAL1_2_NORMAL
	const RIVAL1_2_HARD
	const RIVAL1_3_EASY
	const RIVAL1_3_NORMAL
	const RIVAL1_3_HARD
	const RIVAL1_4_EASY
	const RIVAL1_4_NORMAL
	const RIVAL1_4_HARD
	const RIVAL1_5_EASY
	const RIVAL1_5_NORMAL
	const RIVAL1_5_HARD
	const RIVAL1_6_EASY
	const RIVAL1_6_NORMAL
	const RIVAL1_6_HARD
	const RIVAL1_7_EASY
	const RIVAL1_7_NORMAL
	const RIVAL1_7_HARD
	const RIVAL1_8_EASY
	const RIVAL1_8_NORMAL
	const RIVAL1_8_HARD
	const RIVAL1_9_EASY
	const RIVAL1_9_NORMAL
	const RIVAL1_9_HARD
	const RIVAL1_10_EASY
	const RIVAL1_10_NORMAL
	const RIVAL1_10_HARD
	const RIVAL1_11_EASY
	const RIVAL1_11_NORMAL
	const RIVAL1_11_HARD
	const RIVAL1_12_EASY
	const RIVAL1_12_NORMAL
	const RIVAL1_12_HARD
	const RIVAL1_13_EASY
	const RIVAL1_13_NORMAL
	const RIVAL1_13_HARD
	const RIVAL1_14_EASY
	const RIVAL1_14_NORMAL
	const RIVAL1_14_HARD
	const RIVAL1_15_EASY
	const RIVAL1_15_NORMAL
	const RIVAL1_15_HARD

	trainerclass RIVAL_FINAL ; 1c was RIVAL2. Elite Four rival, uses rival1 assets
	const RIVAL_FINAL_EASY
	const RIVAL_FINAL_NORMAL
	const RIVAL_FINAL_HARD

	trainerclass NINJA ; 1d 
	const NINJA1
	const NINJA2
	const NINJA3
	const NINJA4
	const NINJA5
	const NINJA6
	const NINJA7
	const NINJA8
	const NINJA9
	const NINJA10
	const NINJA11
	const NINJA12

	trainerclass LYRA2 ; 1e

	trainerclass YOUNGSTER ; 1f DONE 
	const JOEY1
	const MIKEY
	const ALBERT
	const GORDON
	const JIMMY

	trainerclass BUG_CATCHER ; 20
	const WADE1
	const ARNIE1
	const DON
	const BENNY
	const AL
	const JOSH
	const KEN
	const WAYNE


	trainerclass CAMPER ; 21 DONE 
	const TODD1
	const ROLAND
	const IVAN
	const BARRY
	const LLOYD
	const DEAN
	const SID


	trainerclass PICNICKER ; 22
	const LIZ1
	const ERIN1
	const TIFFANY1
	const GINA


	trainerclass TWINS ; 23
	const ANNANDANNE1
	const ANNANDANNE2


	trainerclass FISHER ; 24
	const RALPH1
	const TULLY
	const JUSTIN
	const ARNOLD
	const KYLE
	const HENRY


	trainerclass BIRD_KEEPER ; 25
	const VANCE1
	const JOSE1
	const ROD
	const ABE
	const THEO
	const TOBY
	const DENIS
	const HANK
	const PETER


	trainerclass HIKER ; 26
	const ANTHONY1;
	const PARRY1;
	const RUSSELL;
	const PHILLIP;
	const LEONARD
	const BENJAMIN
	const ERIK
	const MICHAEL
	const TIMOTHY ; leonard rematch 

	trainerclass BRIGADER


	trainerclass GRUNTF


	trainerclass POKEFANM
	const DEREK1
	const WILLIAM
	const ROBERT
	const JOSHUA
	const CARTER
	const BRANDON

	trainerclass POKEFANF ; 2a
	const BEVERLY1
	const RUTH
	const JAIME


	trainerclass OFFICERM ; 2b
	const KEITH
	const DIRK

	trainerclass OFFICERF ; 2c
	const JAMIE
	const MARA

	trainerclass NURSE ; 2d
	const JOY

	trainerclass POKEMANIAC ; 2e
	const BRENT1
	const LARRY
	const ANDREW
	const CALVIN
	const SHANE
	const BEN ; beckett 
	const RON
	const ETHAN
	const ISSAC
	const DONALD


	trainerclass COSPLAYER ; 2f
	const CLARA


	trainerclass SUPER_NERD ; 30
	const STAN
	const ERIC
	const TERU


	trainerclass LASS ; 31
	const DANA1
	const CATHY
	const KRISE


	trainerclass BEAUTY ; 32
	const VICTORIA
	const SAMANTHA
	const CASSIE
	const JULIA
	const VALENCIA
	const OLIVIA
	const CALLIE
	const CASSANDRA
	const CHARLOTTE
	const BRIDGET


	trainerclass BUG_MANIAC ; 33
	const LOU
	const ROB


	trainerclass RUIN_MANIAC ; 34 
	const JONES
	const LELAND
	const PETRY1_EASY 
	const PETRY1_NORMAL
	const PETRY1_HARD
	const PETRY2_EASY 
	const PETRY2_NORMAL
	const PETRY2_HARD

	trainerclass FIREBREATHER ; 35 checked 
	const OTIS
	const BURT
	const BILL
	const WALT
	const RAY
	const LYLE
	const JAY
	const OLEG


	trainerclass JUGGLER ; 36 checked 
	const IRWIN1

	trainerclass SCHOOLBOY ; 37
	const ALAN1
	const CHAD1
	const JOHNNY
	
	trainerclass SCHOOLGIRL ; 38
	const MOLLY
	const ELIZA
	const FAITH
	const IMOGEN

	trainerclass PSYCHIC_T ; 39
	const NATHAN
	const GREG 


	trainerclass HEX_MANIAC ; 3a
	const TAMARA
	const ASHLEY
	const AMY


	trainerclass SAGE ; 3b
	const CHOW
	const NICO
	const JIN
	const TROY
	const JEFFREY
	const PING
	const EDMOND
	const NEAL
	const URI
	const VIRGIL

	trainerclass MEDIUM ; 3c
	const MARTHA
	const REBECCA
	const DORIS
	const MATILDA ; HM?
	const BETHANY ; HM? 

	trainerclass KIMONO_GIRL_1 ; 3d, red 
	const SAYO ; flareon 
	const AKARI ; JOLTEON 
	const MASAKO ; wc fire 
	const KROMA ; tinder garden 
	const PIPER_KG ; facility 

	trainerclass KIMONO_GIRL_2 ; 3e, purple? 
	const ZUKI ; ESPEON 
	const EMI ; SYLVEON 

	trainerclass KIMONO_GIRL_3 ; 3f, green 
	const NAOKO ; leafeon 

	trainerclass KIMONO_GIRL_4 ; 40, blue 
	const IZUMI ; glaceon 
	const KUNI ; vaporeon 
	const HARUKO ; wc water 

	trainerclass KIMONO_GIRL_5 ; 41, brown / orange 
	const MIKI
	const TAMIKO ; wc electric 

	trainerclass ELDER ; 42
	const LI_EASY
	const LI
	const LI_HARD
	const GAKU ; STUDY 
	const MASA ; PROPER
	const KOJI ; PEACE 
	;new
	const NOBORU ; RISE fly 
	const TAKASHI ; NOBLE dragon 
	const ISAMU ; COURAGE  
	const KAITO ; SEA, SOAR water 
	const HIROSHI ; GENEROUS 
	const AKIRA ; BRIGHT electric 
	const TADAO ; LOYAL ground 
	const SATORU ; WISE psychic 
	const YOSHI_SAGE ; VIRTUOUS 


	trainerclass SR_AND_JR ; 43
	const JOANDCATH1
	const JOANDCATH2
	const IVYANDAMY1
	const IVYANDAMY2
	const BEAANDMAY1
	const BEAANDMAY2

	trainerclass COUPLE ; 44


	trainerclass GENTLEMAN ; 45
	const PRESTON
	const EDWARD
	const GREGORY
	const ALFRED
	const CAMUS

	trainerclass RICH_BOY ; 46
	const WINSTON
	const GERALD
	const IRVING
	const IRVING_HARD ; DONE 

	trainerclass HISUI_FEMALE ; 47
	const DARLA
	const LORENA
	const GRACE
	const ESTHER

	trainerclass BREEDER ; 48
	const JULIE
	const THERESA	
	const JODY 

	trainerclass BAKER ; 49


	trainerclass COWGIRL ; 4a
	const ANNIE
	const APRIL


	trainerclass SAILOR ; 4b
	const HUEY1
	const EUGENE ; ANCHORAGE
	const TERRELL; ANCHORAGE
	const KENT; ANCHORAGE
	const ERNEST; ANCHORAGE


	trainerclass SWIMMERM ; 4c ; diver class 
	const HAROLD
	const SIMON
	const RANDALL
	const CHARLIE
	const GEORGE ; leader 
	const BERKE
	const KIRK
	const MATHEW
	const HAL
	const GEORGE_HARD ; DONE 


	trainerclass SWIMMERF ; 4d


	trainerclass BURGLAR ; 4e


	trainerclass PI ; 4f


	trainerclass SCIENTIST ; 50
	const LOWELL
	const DENNETT
	const LINDEN ; lowell rematch 
	const OSKAR
	const BRAYDON
	const CARL
	const DEXTER
	const JOSEPH
	const NIGEL
	const PIOTR
	const ARI

	trainerclass ROCKET_SCIENTIST ; 51


	trainerclass BOARDER ; 52
	const RONALD
	const BRAD
	const DOUGLAS


	trainerclass SKIER ; 53
	const ROXANNE
	const CLARISSA


	trainerclass BLACKBELT_T ; 54
	const KENJI1
	const YOSHI
	const LAO
	const NOB
	const LUNG
	const WAI


	trainerclass BATTLE_GIRL ; 55
	const NOZOMI
	const RONDA

	trainerclass DRAGON_TAMER ; 56
	const PAUL
	const DARIN
	const HANK2
	const JONES2
	const LELAND2
	const AEGON
	
	

	trainerclass ENGINEER ; 57
	const SMITH
	const CAMDEN
	const CAMDEN_HARD
	const BERNIE
	const LANG
	const HUGO
	const HOWARD
	const DWG
	const GOETH ; goethite 
	const NOBEL ;
	const INGSOL ;  


	trainerclass TEACHER ; 58


	trainerclass DRAGON_RIDER_M ; 59 was GUITARISTM
	const ROWAN
	const BRANT
	const CADE



	trainerclass DRAGON_RIDER_F ; 5a was GUITARISTF
	const WREN
	const ILSA
	const FREYA


	trainerclass MYSTIC_M ; 5b was BIKER
	const HIKARU
	const DAICHI
	const SHIN


	trainerclass MYSTIC_F ; 5c was ROUGHNECK
	const AIKO
	const YUME
	const SAKURA


	trainerclass TAMER ; 5d
	const VINCE
	const OSWALD
	
	const TAMER_ATTACK
	const TAMER_SPATK
	const TAMER_SPEED
	const TAMER_HP
	const TAMER_DEFENSE
	const TAMER_SPDEF


	trainerclass ARTIST ; 5e
	const REINA
	const MARIO 

	trainerclass AROMA_LADY ; 5f 
	const HEATHER
	const HOLLY


	trainerclass MOUNTAINEER ; 60 was WAITER
	const EDMUND
	const REINER
	const TENZIN

	trainerclass WAITRESS ; 61

	trainerclass SIGHTSEERM ; 62
	const JASKA
	const BLAISE
	const GARETH


	trainerclass SIGHTSEERF ; 63
	const ROSIE
	const KAMILA
	const NOELLE
	const PILAR
	const LENIE
	const FLO
	const SOFIE

	trainerclass SIGHTSEERS ; 64



	trainerclass COOLTRAINERM ; 65
	const NICK
	const AARON
	const CODY
	const MIKE
	const FINCH
	const PETRIE


	trainerclass COOLTRAINERF ; 66
	const KATE
	const IRENE
	const JENN
	const GWEN 

	trainerclass ACE_DUO ; 67


	trainerclass NOMAD_M ; MOVED 
	const NOMAD_M_JOEL
	const NOMAD_M_GLENN
	const NOMAD_M_DALE
	const NOMAD_M_JACOB


	trainerclass NOMAD_F ; MOVED   
	const NOMAD_F_REINA
	const NOMAD_F_ALINA
	const NOMAD_F_MARLENE
	const NOMAD_F_RIN
	const NOMAD_F_MOTHER

	trainerclass VETERANM ; 68
	const MATT

	trainerclass VETERANF ; 69


	trainerclass PROTON ; 6a CHECKED

	trainerclass PETREL ; 6b CHECKED

	trainerclass ARCHER ; 6c CHECKED

	trainerclass ARIANA ; 6d CHECKED

	trainerclass GIOVANNI ; 6e CHECKED

	trainerclass PROF_OAK ; 6f CHECKED

	trainerclass PROF_ELM ; 70 CHECKED

	trainerclass PROF_IVY ; 71 CHECKED

	trainerclass MYSTICALMAN ; 72 CHECKED
	const EUSINE ; keep this even though its not anything 

	trainerclass KARATE_KING ; 73 CHECKED

	trainerclass OSTENE ; 74 CHECKED

	trainerclass JESSIE_JAMES ; 75 CHECKED

	trainerclass LORELEI ; 76 CHECKED

	trainerclass AGATHA ; 77 CHECKED

	trainerclass STEVEN ; 78 CHECKED

	trainerclass CYNTHIA ; 79 CHECKED

	trainerclass AMOS ; 7a  ; CHECKED
	const AMOS1_EASY
	const AMOS1_NORMAL
	const AMOS1_HARD ; DONE 
	const AMOS2_EASY
	const AMOS2_NORMAL
	const AMOS2_HARD ; DONE 
	const AMOS_FACILITY
	const AMOS_STADIUM
	const AMOS_STADIUM_FINAL

	trainerclass WILL ; 7d was CHERYL
	const WILL_EASY
	const WILL_NORMAL
	const WILL_HARD

	trainerclass KAREN ; 7e was RILEY
	const KAREN_EASY
	const KAREN_NORMAL
	const KAREN_HARD

	trainerclass CAITLIN ; 7f was MARLEY
	const CAITLIN_EASY
	const CAITLIN_NORMAL
	const CAITLIN_HARD

	trainerclass NOMAD_F_FACILITY ; 7f CHECKED

	trainerclass BRIGADER_FACILITY ; 80 CHECKED 

	trainerclass NINJA_FACILITY ; 81 

	trainerclass BOBESH ; 83 CANDELA CHECKED
	const BOBESH1_EASY
	const BOBESH1_NORMAL
	const BOBESH1_HARD ; DONE 
	const BOBESH2_EASY
	const BOBESH2_NORMAL
	const BOBESH2_HARD
	const BOBESH2_HARD_POST  

	trainerclass ADRINNA ; 84 BLANCHE CHECKED
	const ADRINNA1_EASY
	const ADRINNA1_NORMAL
	const ADRINNA1_HARD ; DONE 
	const ADRINNA2_EASY
	const ADRINNA2_NORMAL
	const ADRINNA2_HARD ; DONE 
	const ADRINNA3_EASY
	const ADRINNA3_NORMAL
	const ADRINNA3_HARD
	const ADRINNA3_HARD_POST  

	trainerclass BARBEAU ; 85 DONE 
	const REMY1_EASY
	const REMY1_NORMAL
	const REMY1_HARD
	const REMY2_EASY
	const REMY2_NORMAL
	const REMY2_HARD
	const REMY_FACILITY
	const REMY_STADIUM
	const REMY_STADIUM_FINAL
	

	trainerclass SAGE_FACILITY ; 

	trainerclass KANNA ; 87 DONE 
	const KANNA_EASY
	const KANNA_NORMAL
	const KANNA_HARD
	const KANNA_FACILITY
	const KANNA_STADIUM_RANDOM ; Stadium special challenger; team rolled by ReadTrainerParty

	trainerclass PKMN_TRAINER_HF_FACILITY ; 88 

	trainerclass BUG_MANIAC_FACILITY ; 89 

	trainerclass PKMN_TRAINER_HF ; 8a DONE 
	const SUBARU
	const DIANE
	const KAGAMI
	const PEONY
	const ROSA
	const JOANNE
	const BRYONY
	const DAHLIA
	const BETH1_EASY
	const BETH2_NORMAL
	const BETH3_HARD
	const BETH_FACILITY
	

	trainerclass PKMN_TRAINER_HM  ; 8b DONE 
	const DAN
	const VANCE
	const BRETT
	const DALVIN
	const NED


	trainerclass TRAINEE ; 8c done 
	const WARREN
	const JACK
	const GAVEN

	trainerclass TAMMY ; 8d DONE
	const TAMMY_EASY
	const TAMMY_NORMAL
	const TAMMY_HARD 
	const URSULA_FACILITY

	trainerclass SILVER ; 8e DONE  
	const SILVER_EASY
	const SILVER_NORMAL
	const SILVER_HARD 

	trainerclass ROOTABEGA ; 8f was IMAKUNI. Working name; gym-leader style boss
	const ROOTABEGA_EASY
	const ROOTABEGA_NORMAL
	const ROOTABEGA_HARD

	trainerclass KENSEY ; 90 CHECKED 
	const KENSEY1_EASY
	const KENSEY1_NORMAL
	const KENSEY1_HARD ; DONE 
	const KENSEY2_EASY
	const KENSEY2_NORMAL
	const KENSEY2_HARD
	const KENSEY2_HARD_POST  

	trainerclass REI ; 91 checked 

NUM_TRAINER_CLASSES EQU __trainer_class__ - 1

	trainerclass OMASTAR_FOSSIL ; 92

	trainerclass KABUTOPS_FOSSIL ; 93

	trainerclass AERODACTYL_FOSSIL ; 94

	trainerclass CUBONE_ARMOR ; 95

	trainerclass METEORITE ; 96

	trainerclass SILHOUETTE ; 97

NUM_TRAINER_CLASS_PICS EQU __trainer_class__ - 1
