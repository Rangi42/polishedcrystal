; overworld_sprite struct members (see data/sprites/sprites.asm)
rsreset
DEF SPRITEDATA_ADDR     rw ; 0
DEF SPRITEDATA_BANK     rb ; 2
DEF SPRITEDATA_TYPE_PAL rb ; 3
DEF SPRITEDATA_LENGTH EQU _RS

DEF SPRITEDATA_TYPE_MASK    EQU %11000000
DEF SPRITEDATA_PALETTE_MASK EQU %00111111

; sprite types
	const_def 1
	const WALKING_SPRITE      ; 1
	const STANDING_SPRITE     ; 2
	const MON_SPRITE          ; 3
	const BIG_GYARADOS_SPRITE ; 4

; object_events that set a pal value will override the sprite's default palette
DEF PAL_NPC_DEFAULT EQU 0

MACRO ow_npc_pal_const
	const PAL_OW_\1
	DEF PAL_NPC_\1 EQU PAL_OW_\1 + 1
ENDM

; sprite palettes
; MapObjectPals indexes (see gfx/overworld/npc_sprites.pal)
; DarknessOBPalette indexes (see gfx/overworld/npc_sprites_darkness.pal)
; OvercastOBPalette indexes (see gfx/overworld/npc_sprites_overcast.pal)
	const_def
	ow_npc_pal_const RED               ; 00
	ow_npc_pal_const BLUE              ; 01
	ow_npc_pal_const GREEN             ; 02
	ow_npc_pal_const PURPLE            ; 03
	ow_npc_pal_const BROWN             ; 04
	ow_npc_pal_const GRAY              ; 05
	ow_npc_pal_const PINK              ; 06
	ow_npc_pal_const TEAL              ; 07
	ow_npc_pal_const YELLOW            ; 08
	ow_npc_pal_const ORANGE            ; 09
	ow_npc_pal_const AZURE             ; 0a
	ow_npc_pal_const WHITE             ; 0b
	ow_npc_pal_const LITEGRAY          ; 0c
	ow_npc_pal_const BLACK             ; 0d
	ow_npc_pal_const TAN               ; 0e (necessary for mon pal nybbles)
	ow_npc_pal_const DARK_RED          ; 0f
	ow_npc_pal_const DARK_BLUE         ; 10
	ow_npc_pal_const DARK_GREEN        ; 11
	ow_npc_pal_const DARK_PURPLE       ; 12
	ow_npc_pal_const ENV_RED           ; 13 (for item balls)
	ow_npc_pal_const ENV_BLUE          ; 14 (for decoration balls)
	ow_npc_pal_const ENV_GREEN         ; 15 (for key item balls)
	ow_npc_pal_const ENV_YELLOW        ; 16 (for tm/hm balls)
	ow_npc_pal_const ENV_WHITE         ; 17
	ow_npc_pal_const SAILBOAT          ; 18
	ow_npc_pal_const RAIN              ; 19
	ow_npc_pal_const SAND              ; 1a
	ow_npc_pal_const LEAF_GREEN        ; 1b (for Fly leaves, since COPY_BG_GREEN may be swapped)
	ow_npc_pal_const FARAWAY_ROCK      ; 1c
DEF NUM_OW_TIME_OF_DAY_PALS EQU const_value
; SingleObjectPals indexes (see gfx/overworld/npc_single_object.pal)
	ow_npc_pal_const EMOTE_GRAY        ; 1d
	ow_npc_pal_const EMOTE_BLACK       ; 1e
	ow_npc_pal_const EMOTE_GREEN       ; 1f
	ow_npc_pal_const EMOTE_PURPLE      ; 20
	ow_npc_pal_const EMOTE_RED         ; 21
	ow_npc_pal_const EMOTE_ORANGE      ; 22
	ow_npc_pal_const EMOTE_BLUE        ; 23
	ow_npc_pal_const AQUA_RED          ; 24
	ow_npc_pal_const AQUA_BLUE         ; 25
	ow_npc_pal_const AQUA_BROWN        ; 26
	ow_npc_pal_const AQUA_PURPLE       ; 27
	ow_npc_pal_const ELECTRIC_FENCE    ; 28
	ow_npc_pal_const LIGHTNING_CRYSTAL ; 29
	ow_npc_pal_const ROCK_CRYSTAL      ; 2a
	ow_npc_pal_const N64               ; 2b
	ow_npc_pal_const POKECOM_SIGN      ; 2c
	ow_npc_pal_const RANGI             ; 2d
	ow_npc_pal_const EMI               ; 2e
	ow_npc_pal_const MOLTRES           ; 2f
	ow_npc_pal_const DRILL             ; 30
	ow_npc_pal_const PEARL             ; 31
	ow_npc_pal_const CAMPFIRE          ; 32
	ow_npc_pal_const CABLE_CAR         ; 33
	ow_npc_pal_const TINY_WINDOW       ; 34
DEF NUM_OW_INDIVIDUAL_PALS EQU const_value - NUM_OW_TIME_OF_DAY_PALS
DEF FIRST_COPY_BG_PAL EQU const_value
	ow_npc_pal_const COPY_BG_GRAY      ; 35
	ow_npc_pal_const COPY_BG_RED       ; 36
	ow_npc_pal_const COPY_BG_GREEN     ; 37
	ow_npc_pal_const COPY_BG_WATER     ; 38
	ow_npc_pal_const COPY_BG_YELLOW    ; 39
	ow_npc_pal_const COPY_BG_BROWN     ; 3a
	ow_npc_pal_const COPY_BG_ROOF      ; 3b
	ow_npc_pal_const COPY_BG_TEXT      ; 3c
DEF FIRST_COPY_SPECIAL_BG_PAL EQU const_value
	ow_npc_pal_const COPY_BG_WHITE     ; 3d
	ow_npc_pal_const COPY_BG_GRASS     ; 3e
DEF NUM_OW_BG_COPY_PALS EQU const_value - NUM_OW_INDIVIDUAL_PALS
DEF NUM_OW_PALS EQU const_value

; used by wLoadedObjPal0-7 to mark that no palette is loaded
DEF NO_PAL_LOADED EQU -1

; fixed palette indexes
DEF PAL_OW_WEATHER EQU 6

MACRO ow_mon_pal_const
	DEF _const_value_low = const_value & $0f
	DEF _NYB_PAL_MON_{_const_value_low} EQUS "\1"
	const _PAL_MON_UNENCODED_\1
	DEF PAL_MON_\1 EQU _PAL_MON_UNENCODED_\1 + 1
	assert (_PAL_MON_UNENCODED_\1 & $0f) == PAL_OW_\1
ENDM

	const_def (PAL_OW_TAN << 4)
	ow_mon_pal_const RED      ; 0
	ow_mon_pal_const BLUE     ; 1
	ow_mon_pal_const GREEN    ; 2
	ow_mon_pal_const PURPLE   ; 3
	ow_mon_pal_const BROWN    ; 4
	ow_mon_pal_const GRAY     ; 5
	ow_mon_pal_const PINK     ; 6
	ow_mon_pal_const TEAL     ; 7
	ow_mon_pal_const YELLOW   ; 8
	ow_mon_pal_const ORANGE   ; 9
	ow_mon_pal_const AZURE    ; a
	ow_mon_pal_const WHITE    ; b
	ow_mon_pal_const LITEGRAY ; c
	ow_mon_pal_const BLACK    ; d
	ow_mon_pal_const TAN      ; e
DEF NUM_OW_MON_PALS EQU const_value & $0f
assert NUM_OW_MON_PALS <= 16

for i, NUM_OW_MON_PALS - 1
	for j, i + 1, NUM_OW_MON_PALS
		REDEF nyb_1 EQUS "_NYB_PAL_MON_{i}"
		REDEF nyb_2 EQUS "_NYB_PAL_MON_{j}"
		DEF PAL_MON_{{nyb_1}}_{{nyb_2}} EQU ((i << 4) | j) + 1
		DEF PAL_MON_{{nyb_2}}_{{nyb_1}} EQU ((j << 4) | i) + 1
	endr
endr

PURGE PAL_OW_YELLOW, PAL_OW_WHITE
