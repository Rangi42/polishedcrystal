DEF TILE_1BPP_SIZE EQU TILE_SIZE / 2 ; bytes
DEF PALRGB_WHITE EQU palred 31 + palgreen 31 + palblue 31 ; $7fff

DEF METATILE_WIDTH EQU 4 ; tiles
DEF SCREEN_META_WIDTH  EQU 6 ; metatiles
DEF SCREEN_META_HEIGHT EQU 5 ; metatiles
DEF SURROUNDING_WIDTH  EQU SCREEN_META_WIDTH * METATILE_WIDTH ; tiles
DEF SURROUNDING_HEIGHT EQU SCREEN_META_HEIGHT * METATILE_WIDTH ; tiles
DEF MAP_CONNECTION_PADDING_WIDTH EQU 3 ; metatiles

DEF HP_BAR_LENGTH  EQU 6 ; tiles
DEF EXP_BAR_LENGTH EQU 8 ; tiles
DEF HP_BAR_LENGTH_PX  EQU HP_BAR_LENGTH  * TILE_WIDTH ; pixels
DEF EXP_BAR_LENGTH_PX EQU EXP_BAR_LENGTH * TILE_WIDTH ; pixels

; GetHPPal return values (see home/tilemap.asm)
DEF HP_GREEN  EQU 0
DEF HP_YELLOW EQU 1
DEF HP_RED    EQU 2

; Used to prevent updating the OAM's palette (0-7) during the next anim frame,
; useful when dynamically applying a palette, such as party menu sprites and overworld fly mon sprites.
DEF SPRITEOAM_SKIP_PAL_APPLY       EQU -1
DEF SPRITEOAM_SKIP_PAL_APPLY_XFLIP EQU -2 ; Same as above, but with X-flip attribute.

; PokeAnims indexes (see engine/gfx/pic_animation.asm)
	const_def
	const ANIM_MON_SLOW
	const ANIM_MON_NORMAL
	const ANIM_MON_MENU
	const ANIM_MON_TRADE
	const ANIM_MON_EVOLVE
	const ANIM_MON_HATCH
	const ANIM_MON_HOF
	const ANIM_MON_EGG1
	const ANIM_MON_EGG2

DEF PIC_ANIM_END_MASK   EQU %10000000
DEF PIC_ANIM_CMD_MASK   EQU %01100000
DEF PIC_ANIM_PARAM_MASK EQU %00011111

DEF PIC_ANIM_FRAME_CMD         EQU %00000000
DEF PIC_ANIM_SETREPEAT_CMD     EQU %00100000
DEF PIC_ANIM_DOREPEAT_CMD      EQU %01000000
DEF PIC_ANIM_IMPLICITFRAME_CMD EQU %01100000

DEF MAX_PIC_ANIM_LENGTH EQU 32
DEF IMPLICIT_FRAME_DURATION EQU 6 ; measured as the most common `frame` duration value

DEF OAM_YCOORD_HIDDEN EQU 160 ; hides an OAM offscreen

; Argument in `b` for `SafeCopyTilemapAtOnce` (see home/gfx.asm)
	const_def
	const MAPS_COPY_SKIP_PALS           ; 0: Do not transfer, but leave `hCGBPalUpdate` alone.
	const MAPS_COPY_SET_PALS            ; 1: Transfer just once.
	const MAPS_COPY_SET_DEFAULT_PALS    ; 2: Call `SetDefaultBGPAndOBP` and transfer just once.
	const MAPS_COPY_USE_CUR_PAL_SETTING ; 3: Use what's in `hCGBPalUpdate` before disabling it.
def MAPS_COPY_DISABLE_OAM_UPDATE equ 1 << 2
def MAPS_COPY_NO_ATTRS           equ 1 << 3

; VWF flags (see engine/gfx/vwf.asm)
	const_def
	const VWF_SINGLE_F
	const VWF_INVERT_F
	const VWF_OPAQUE_F

DEF VWF_SINGLE EQU 1 << VWF_SINGLE_F
DEF VWF_INVERT EQU 1 << VWF_INVERT_F
DEF VWF_OPAQUE EQU 1 << VWF_OPAQUE_F

; Dex GFX flags
	const_def
	const DEXGFX_DEFERRED ; tilemap+pal update scheduled for next input request
	const DEXGFX_TILEMAP ; includes palettes
	const DEXGFX_FRONTPIC
	const DEXGFX_POKEINFO ; non-frontpic gfx (type icons, footprint)
	const DEXGFX_ROWTILES ; icon+vwf tiles for a row update
	const DEXGFX_ICONSHAPE ; icon+body for individual mon pages

	const_def
	const DEXTILE_FROM_DEXMAP_F

DEF DEXTILE_FROM_DEXMAP EQU 1 << DEXTILE_FROM_DEXMAP_F

DEF NUM_FLYFROM_ANIM_OAMS EQU 4 + 9 ; 4 for flymon, 9 for leaves
DEF NUM_FLYTO_ANIM_OAMS   EQU 4 + 8 ; 4 for flymon, 8 for leaves

; Dynamic overworld object palette glow types (see data/collision/glow_adjustments.asm)
	const_def
	const OBJ_GLOW_NONE
	const OBJ_GLOW_AQUARIUM
	const OBJ_GLOW_LANTERN
	const OBJ_GLOW_DRAGON_SHRINE
	const OBJ_GLOW_LAVA
DEF NUM_OBJ_GLOW_TYPES EQU const_value - 1
	; subsequent glow types have no adjustments, since they use time-of-day palettes
	const OBJ_GLOW_DAY
	const OBJ_GLOW_NITE

; Temporary flags used in wObjectPrevGlowTypes/wNeededObjPalGlow.
DEF OBJ_GLOW_TRANSITION_F EQU 7
DEF OBJ_GLOW_TRANSITION   EQU 1 << OBJ_GLOW_TRANSITION_F

; Temporary flags used while processing one palette swap entry.
DEF PALETTE_SWAP_INSIDE_F  EQU 0
DEF PALETTE_SWAP_CHANGED_F EQU 7
DEF PALETTE_SWAP_INSIDE    EQU 1 << PALETTE_SWAP_INSIDE_F

; wPalState types (see engine/gfx/sprite_palettes.asm)
	const_def
	const PREV_PALSTATE ; 0
	const CURR_PALSTATE ; 1

rsreset
DEF PALSTATE_WEATHER        rb
DEF PALSTATE_DARKNESS       rb
DEF PALSTATE_OVERCAST_INDEX rb
DEF PALSTATE_TIME_OF_DAY    rb
DEF PALSTATE_SIZE EQU _RS

DEF PALSWAP_BG_INDEX   EQU 1
DEF PALSWAP_ROOF_INDEX EQU 2
