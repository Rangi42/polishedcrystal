RunMapSetupScript::
	ldh a, [hMapEntryMethod]
	and $f
	dec a
	ld c, a
	ld b, 0
	ld hl, MapSetupScripts
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jmp ReadMapSetupScript

INCLUDE "data/maps/setup_scripts.asm"

ReadMapSetupScript:
.loop
	ld a, [hli]
	cp -1 ; end?
	ret z

	push hl

	ld c, a
	ld b, 0
	ld hl, MapSetupCommands
	add hl, bc
	add hl, bc
	add hl, bc

	; bank
	ld a, [hli]
	ld b, a

	; address
	ld a, [hli]
	ld h, [hl]
	ld l, a

	; Bit 7 of the bank indicates a parameter.
	; This is left unused.
	bit 7, b
	jr z, .go

	pop de
	ld a, [de]
	ld c, a
	inc de
	push de

.go
	ld a, b
	and $7f
	call FarCall_hl

	pop hl
	jr .loop

INCLUDE "data/maps/setup_script_pointers.asm"

ActivateMapAnims:
	ld a, TRUE
	ldh [hMapAnims], a
	ret

SuspendMapAnims:
	xor a ; FALSE
	ldh [hMapAnims], a
	ret

LoadMapObjects_Connection:
	call ReassociateMapObjectsOrDelete
LoadMapObjects:
	ld a, MAPCALLBACK_OBJECTS
	call RunMapCallback
	call LoadObjectMasks
	farjp InitializeVisibleSprites

ReassociateMapObjectsOrDelete:
; Shift the active objects into the new map's coordinate system.
	ld hl, wLastMapXCoord
	ld a, [wXCoord]
	sub [hl]
	ld d, a
	dec hl ; wLastMapYCoord
	ld a, [wYCoord]
	sub [hl]
	ld e, a

	ld bc, wObject1Struct
	ld a, 1
.loop_objects
	ldh [hObjectStructIndexBuffer], a
	assert OBJECT_SPRITE == 0
	ld a, [bc]
	and a
	jr z, .next_object
	ld [wCurIcon], a

	; Keep both ends of a step in progress and the center of the walking radius.
	ld hl, OBJECT_MAP_X
	add hl, bc
	assert OBJECT_LAST_MAP_X == OBJECT_MAP_X + 2
	assert OBJECT_INIT_X == OBJECT_LAST_MAP_X + 2
rept 3
	ld a, [hl]
	add d
	ld [hli], a
	ld a, [hl]
	add e
	ld [hli], a
endr

	; A trainer or wandering NPC can be several steps from its starting tile.
	push de
	ld hl, OBJECT_INIT_X
	add hl, bc
	ld a, [hli]
	ld e, [hl]
	ld d, a
	call .CheckForMatchingMapObject
	jr nc, .DeleteObjectStruct

	ld hl, OBJECT_MAP_OBJECT_INDEX
	add hl, bc
	ldh a, [hMapObjectIndexBuffer]
	ld [hl], a
.continue
	pop de
.next_object
	ld hl, OBJECT_LENGTH
	add hl, bc
	ld b, h
	ld c, l
	ldh a, [hObjectStructIndexBuffer]
	inc a
	cp NUM_OBJECT_STRUCTS
	jr nz, .loop_objects
	ret

.DeleteObjectStruct
	ld h, b
	ld l, c
	ld d, OBJECT_LENGTH
	xor a
.delete_loop
	ld [hli], a
	dec d
	jr nz, .delete_loop
	ld hl, OBJECT_MAP_OBJECT_INDEX
	add hl, bc
	ld [hl], UNASSOCIATED_OBJECT
	jr .continue

.CheckForMatchingMapObject
	push bc
	ld a, 1
	ld bc, wMap1Object
.loop_map_objects
	ldh [hMapObjectIndexBuffer], a
	ld hl, MAPOBJECT_SPRITE
	add hl, bc
	ld a, [wCurIcon]
	cp [hl]
	jr nz, .next_map_object
	inc hl ; MAPOBJECT_Y_COORD
	ld a, [hli]
	cp e
	jr nz, .next_map_object
	ld a, [hl] ; MAPOBJECT_X_COORD
	cp d
	jr nz, .next_map_object

	assert MAPOBJECT_OBJECT_STRUCT_ID == 0
	ldh a, [hObjectStructIndexBuffer]
	ld [bc], a
	pop bc
	scf
	ret

.next_map_object
	ld hl, MAPOBJECT_LENGTH
	add hl, bc
	ld b, h
	ld c, l
	ldh a, [hMapObjectIndexBuffer]
	inc a
	cp NUM_OBJECTS
	jr nz, .loop_map_objects
	pop bc
	ret

LoadObjectMasks:
	ld hl, wObjectMasks
	xor a
	ld bc, NUM_OBJECTS
	rst ByteFill
	ld bc, wMapObjects
	ld de, wObjectMasks
	xor a
.loop
	push af
	push bc
	push de
	call GetObjectTimeMask
	call nc, CheckObjectFlag
	pop de
	ld [de], a
	inc de
	pop bc
	ld hl, MAPOBJECT_LENGTH
	add hl, bc
	ld b, h
	ld c, l
	pop af
	inc a
	cp NUM_OBJECTS
	jr nz, .loop
	ret

CheckObjectFlag:
	ld hl, MAPOBJECT_SPRITE
	add hl, bc
	ld a, [hl]
	and a
	jr z, .masked
	ld hl, MAPOBJECT_EVENT_FLAG
	add hl, bc
	ld a, [hli]
	ld e, a
	ld a, [hl]
	ld d, a
	inc a ; cp -1
	jr nz, .check
	ld a, e
	inc a ; cp -1
	jr z, .unmasked
.masked
	ld a, -1
	scf
	ret

.check
	ld b, CHECK_FLAG
	call EventFlagAction
	jr nz, .masked
.unmasked
	xor a
	ret

GetObjectTimeMask:
	call CheckObjectTime
	ld a, -1
	ret c
	xor a
	ret

ResetPlayerObjectAction:
	ld hl, wPlayerSpriteSetupFlags
	set PLAYERSPRITESETUP_RESET_ACTION_F, [hl]
	ret

SkipUpdateMapSprites:
	ld hl, wPlayerSpriteSetupFlags
	set PLAYERSPRITESETUP_SKIP_RELOAD_GFX_F, [hl]
	ret

CheckUpdatePlayerSprite:
	call .CheckForcedBiking
	jr c, .ok
	call .CheckSurfing
	jr c, .ok
	call .ResetSurfingOrBikingState
	ret nc
.ok
	jmp UpdatePlayerSprite

.CheckForcedBiking:
	and a
	ld hl, wOWState
	bit OWSTATE_BIKING_FORCED, [hl]
	ret z
	ld a, PLAYER_BIKE
	ld [wPlayerState], a
	scf
	ret

.ResetSurfingOrBikingState:
	ld a, [wPlayerState]
	cp PLAYER_SURF
	jr z, .reset
	cp PLAYER_SURF_PIKA
	jr z, .reset
	cp PLAYER_BIKE
	jr nz, .nope
	call GetMapEnvironment
	cp INDOOR
	jr z, .reset
	cp DUNGEON
	jr nz, .nope
.reset
	xor a ; ld a, PLAYER_NORMAL
	ld [wPlayerState], a
	scf
	ret

.nope
	and a
	ret

.CheckSurfing:
	call GetPlayerStandingTile
	dec a ; cp WATER_TILE
	jr nz, .nope2
	ld a, [wPlayerState]
	cp PLAYER_SURF
	jr z, .is_surfing
	cp PLAYER_SURF_PIKA
	jr z, .is_surfing
	ld a, PLAYER_SURF
	ld [wPlayerState], a
.is_surfing
	scf
	ret
.nope2
	and a
	ret

FadeOutMapMusic:
	ld a, 6
	jmp SkipMusic

ApplyMapPalettes:
	farjp _UpdateTimePals

FadeMapMusicAndPalettes:
	xor a
	ld [wMusicFadeIDLo], a
	ld [wMusicFadeIDHi], a
	ld [wMusicFade], a
	farjp FadeOutPalettes

ForceMapMusic:
	ld a, [wPlayerState]
	cp PLAYER_BIKE
	jr nz, .notbiking
	call MinVolume
	ld a, $88
	ld [wMusicFade], a
.notbiking
	jmp TryRestartMapMusic

DecompressMetatiles:
	call TilesetUnchanged
	ret z
	; fallthrough
_DecompressMetatiles:
	assert wDecompressedMetatiles == STARTOF(WRAMX)
	ld hl, wTilesetBlocksAddress
	ld c, BANK(wDecompressedMetatiles)
	call .Decompress

	assert wDecompressedAttributes == STARTOF(WRAMX)
	ld hl, wTilesetAttributesAddress
	ld c, BANK(wDecompressedAttributes)
	call .Decompress

	assert wDecompressedCollisions == STARTOF(WRAMX)
	ld hl, wTilesetCollisionAddress
	ld c, BANK(wDecompressedCollisions)
	; fallthrough
.Decompress:
	ld a, [wTilesetDataBank]
	ld b, a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, c
	call StackCallInWRAMBankA

.FunctionD000
	jmp FarDecompressInB
