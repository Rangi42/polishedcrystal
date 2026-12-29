; Pic animation arrangement.

MACRO pokeanim
	for i, 1, _NARG + 1
		db (PokeAnim_\<i>_SetupCommand - PokeAnim_SetupCommands) / 2
	endr
	db (PokeAnim_Finish_SetupCommand - PokeAnim_SetupCommands) / 2
ENDM

PokeAnims:
	dw .Slow
	dw .Normal
	dw .Menu
	dw .Trade
	dw .Evolve
	dw .Hatch
	dw .Menu ; unused
	dw .Egg1
	dw .Egg2

.Slow:   pokeanim StereoCry, Setup2, Play
.Normal: pokeanim StereoCry, Setup, Play
.Menu:   pokeanim CryNoWait, Setup, Play, SetWait, Wait, Extra, Play
.Trade:  pokeanim Extra, Play2, Extra, Play, SetWait, Wait, CryNoWait, Setup, Play
.Evolve: pokeanim Extra, Play, SetWait, Wait, CryNoWait, Setup, Play
.Hatch:  pokeanim Extra, Play, CryNoWait, Setup, Play, SetWait, Wait, Extra, Play
.Egg1:   pokeanim Setup, Play
.Egg2:   pokeanim Extra, Play

AnimateFrontpic::
	call IsCurPartySpeciesAPokemon
	ret c

	ldh a, [rWBK]
	push af
	ld a, BANK(wPokeAnimStruct)
	ldh [rWBK], a

	call LoadMonAnimation
.loop
	call TickPokeAnim
	jr nc, .loop

	pop af
	ldh [rWBK], a
	ret

LoadFrontpicAnim::
	ld a, BANK(wPokeAnimStruct)
	call StackCallInWRAMBankA
LoadMonAnimation:
; hl contains TileMap coords
	ld a, l
	ld [wPokeAnimCoord], a
	ld a, h
	ld [wPokeAnimCoord + 1], a
; d = start tile
	ld a, d
	ld [wPokeAnimGraphicStartTile], a
; e = PokeAnims index
	ld d, 0
	ld hl, PokeAnims
	add hl, de
	add hl, de
	ld a, [hli]
	ld [wPokeAnimPointer], a
	ld a, [hl]
	ld [wPokeAnimPointer + 1], a

	xor a
	ld [wPokeAnimSceneIndex], a

	ld a, BANK(wCurPartySpecies)
	ld hl, wCurPartySpecies
	call GetFarWRAMByte
	ld [wPokeAnimSpecies], a

	ld a, BANK(wCurForm)
	ld hl, wCurForm
	call GetFarWRAMByte
	ld [wPokeAnimVariant], a

	call GetFrontpicDims
	ld a, c
	ld [wPokeAnimFrontpicHeight], a
	ret

GetFrontpicDims:
	ldh a, [rWBK]
	push af
	ld a, BANK("WRAM 1")
	ldh [rWBK], a

	; This is no longer needed for the pic size, but do it just
	; in case subsequent code expects base data available
	ld a, [wCurPartySpecies]
	ld [wCurSpecies], a
	call GetBaseData ; [wCurForm] is already set

	call GetPicSize
	ld c, a
	pop af
	ldh [rWBK], a
	ret

TickFrontpicAnim::
	ld a, BANK(wPokeAnimStruct)
	call StackCallInWRAMBankA
TickPokeAnim:
	ld a, [wPokeAnimSceneIndex]
	ld c, a
	ld b, 0
	ld hl, wPokeAnimPointer
	ld a, [hli]
	ld h, [hl]
	ld l, a
	add hl, bc
	ld a, [hl]
	ld hl, PokeAnim_SetupCommands
	call JumpTable
	farcall HDMATransferTileMapToWRAMBank3
	ld a, [wPokeAnimSceneIndex]
	add a ; return in carry whether bit 7 got set to end the anim
	ret

MACRO add_setup_command
\1_SetupCommand:
	dw \1
ENDM

PokeAnim_SetupCommands:
	add_setup_command PokeAnim_Finish
	add_setup_command PokeAnim_BasePic
	add_setup_command PokeAnim_SetWait
	add_setup_command PokeAnim_Wait
	add_setup_command PokeAnim_Setup
	add_setup_command PokeAnim_Setup2
	add_setup_command PokeAnim_Extra
	add_setup_command PokeAnim_Play
	add_setup_command PokeAnim_Play2
	add_setup_command PokeAnim_CryNoWait
	add_setup_command PokeAnim_StereoCry

PokeAnim_SetWait:
	ld a, 18
	ld [wPokeAnimWaitCounter], a
	ld hl, wPokeAnimSceneIndex
	inc [hl]
	;fall-through
PokeAnim_Wait:
	ld hl, wPokeAnimWaitCounter
	dec [hl]
	ret nz
	ld hl, wPokeAnimSceneIndex
	inc [hl]
	ret

PokeAnim_Setup:
	lb bc, 0, FALSE
	call PokeAnim_InitAnim
	call PokeAnim_SetVBank1
	ld hl, wPokeAnimSceneIndex
	inc [hl]
	ret

PokeAnim_Setup2:
	lb bc, 4, FALSE
	call PokeAnim_InitAnim
	call PokeAnim_SetVBank1
	ld hl, wPokeAnimSceneIndex
	inc [hl]
	ret

PokeAnim_Extra:
	lb bc, 0, TRUE
	call PokeAnim_InitAnim
	call PokeAnim_SetVBank1
	ld hl, wPokeAnimSceneIndex
	inc [hl]
	ret

PokeAnim_Play:
	call PokeAnim_DoAnimScript
	ld a, [wPokeAnimJumptableIndex]
	bit 7, a
	ret z
	call PokeAnim_PlaceGraphic
	ld hl, wPokeAnimSceneIndex
	inc [hl]
	ret

PokeAnim_Play2:
	call PokeAnim_DoAnimScript
	ld a, [wPokeAnimJumptableIndex]
	bit 7, a
	ret z
	ld hl, wPokeAnimSceneIndex
	inc [hl]
	ret

PokeAnim_BasePic:
	call PokeAnim_DeinitFrames
	ld hl, wPokeAnimSceneIndex
	inc [hl]
	ret

PokeAnim_Finish:
	call PokeAnim_DeinitFrames
	ld hl, wPokeAnimSceneIndex
	set 7, [hl]
	ret

PokeAnim_CryNoWait:
	ld a, [wPokeAnimSpecies]
	ld c, a
	ld a, [wPokeAnimVariant]
	ld b, a
	call PlayMonCry2
	ld hl, wPokeAnimSceneIndex
	inc [hl]
	ret

PokeAnim_StereoCry:
	ld a, $f
	ld [wCryTracks], a
	ld a, [wPokeAnimSpecies]
	ld c, a
	ld a, [wPokeAnimVariant]
	ld b, a
	call PlayStereoCry2
	ld hl, wPokeAnimSceneIndex
	inc [hl]
	ret

PokeAnim_DeinitFrames:
	call PokeAnim_PlaceGraphic
	farcall HDMATransferTileMapToWRAMBank3
	call PokeAnim_SetVBank0
	farjp HDMATransferAttrMapToWRAMBank3

PokeAnim_InitAnim:
	ld a, b
	ld [wPokeAnimSpeed], a
	ld a, c
	ld [wPokeAnimIdleFlag], a
	ld hl, wPokeAnimFrame
	ld bc, wPokeAnimStructEnd - wPokeAnimFrame
	xor a
	rst ByteFill
	call GetMonAnimPointer
	call GetMonFramesPointer
	jmp GetMonBitmaskPointer

PokeAnim_DoAnimScript:
	xor a
	assert NO_BG_MAP_TRANSFER == 0
	ldh [hBGMapMode], a

.loop:
	ld a, [wPokeAnimJumptableIndex]
	and $7f
	call StackJumpTable

.Jumptable:
	dw .RunAnim
	dw .WaitAnim

.RunAnim:
	call PokeAnim_ReadAnimCmd
	assert endanim_command == -1
	inc a ; $ff endanim
	jr z, PokeAnim_End
	assert setrepeat_command == -2
	inc a ; $fe setrepeat
	jr z, .SetRepeat
	assert dorepeat_command == -3
	inc a ; $fd dorepeat
	jr z, .DoRepeat
	call PokeAnim_GetFrame
	ld a, [wPokeAnimParameter]
	call PokeAnim_GetDuration
	ld [wPokeAnimWaitCounter], a
	call PokeAnim_StartWaitAnim
.WaitAnim:
	ld hl, wPokeAnimWaitCounter
	dec [hl]
	ret nz
	jr PokeAnim_StopWaitAnim

.SetRepeat:
	ld a, [wPokeAnimParameter]
	ld [wPokeAnimRepeatTimer], a
	jr .loop

.DoRepeat:
	ld hl, wPokeAnimRepeatTimer
	dec [hl]
	ret z
	ld a, [wPokeAnimParameter]
	ld [wPokeAnimFrame], a
	jr .loop

PokeAnim_End:
	ld hl, wPokeAnimJumptableIndex
	set 7, [hl]
	ret

PokeAnim_GetDuration:
; a * (1 + [wPokeAnimSpeed] / 16)
	ld c, a
	ld b, $0
	ld hl, 0
	ld a, [wPokeAnimSpeed]
	rst AddNTimes
	ld a, h
	swap a
	and $f0
	ld h, a
	ld a, l
	swap a
	and $f
	or h
	add c
	ret

PokeAnim_StartWaitAnim:
	ld hl, wPokeAnimJumptableIndex
	inc [hl]
	ret

PokeAnim_StopWaitAnim:
	ld hl, wPokeAnimJumptableIndex
	dec [hl]
	ret

PokeAnim_ReadAnimCmd:
	ld hl, wPokeAnimFrame
	ld a, [hl]
	inc [hl]
	add a
	add LOW(wPokeAnimDecompressed + 1)
	ld l, a
	adc HIGH(wPokeAnimDecompressed + 1)
	sub l
	ld h, a
	ld a, [hld]
	ld [wPokeAnimParameter], a
	ld a, [hl]
	ld [wPokeAnimCommand], a
	ret

PokeAnim_GetBitmaskIndex:
	dec a
	ld c, a
	ld b, $0
	ld hl, wPokeAnimFramesAddr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	add hl, bc
	add hl, bc
	ld a, [wPokeAnimFramesBank]
	call GetFarWord
	ld a, [wPokeAnimFramesBank]
	call GetFarByte
	ld [wPokeAnimCurBitmask], a
	inc hl
	ret

PokeAnim_CopyBitmaskToBuffer:
	ld a, [wPokeAnimFrontpicHeight] ; 5, 6, or 7
	sub 7 ; -2 with carry, -1 with carry, or 0 without carry
	sbc -7 ; 4, 5, or 7 (the desired wPokeAnimBitmaskBuffer size)
	ld c, a
	ld b, 0
	push bc
	ld hl, wPokeAnimBitmaskAddr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wPokeAnimCurBitmask]
	rst AddNTimes
	pop bc
	ld de, wPokeAnimBitmaskBuffer
	ld a, [wPokeAnimBitmaskBank]
	jmp FarCopyBytes

PokeAnim_GetFrame:
	call PokeAnim_PlaceGraphic
	ld a, [wPokeAnimCommand]
	and a
	ret z

	call PokeAnim_GetBitmaskIndex
	push hl
	call PokeAnim_CopyBitmaskToBuffer
	pop hl

	xor a
	ld [wPokeAnimBitmaskCurBit], a
	ld [wPokeAnimBitmaskCurRow], a
	ld [wPokeAnimBitmaskCurCol], a
.loop
	push hl
	call .IsCurBitSet
	pop hl
	ld a, b
	and a
	jr z, .next

	ld a, [wPokeAnimFramesBank]
	call GetFarByte
	inc hl
	push hl
	call .ApplyFrame
	pop hl

.next
	push hl
	call .NextBit
	pop hl
	jr nc, .loop
	ret

.IsCurBitSet:
; which byte
	ld a, [wPokeAnimBitmaskCurBit]
	and $f8
	rrca
	rrca
	rrca
	ld e, a
	ld d, 0
	ld hl, wPokeAnimBitmaskBuffer
	add hl, de
	ld b, [hl]
; which bit
	ld a, [wPokeAnimBitmaskCurBit]
	and $7
	jr z, .skip

	ld c, a
	ld a, b
.loop2
	rrca
	dec c
	jr nz, .loop2
	ld b, a

.skip
	xor a
	bit 0, b
	jr z, .finish
	ld a, 1

.finish
	ld b, a
	ld hl, wPokeAnimBitmaskCurBit
	inc [hl]
	ret

.ApplyFrame:
	push af
	call .GetCoord
	pop af
	push hl
	call .GetTilemap
	ld hl, wPokeAnimGraphicStartTile
	add [hl]
	pop hl
	ld [hl], a
	ret

.GetCoord:
	call .GetStartCoord
	ld a, [wPokeAnimBitmaskCurRow]
	ld bc, SCREEN_WIDTH
	rst AddNTimes
	ld a, [wBoxAlignment]
	and a
	ld a, [wPokeAnimBitmaskCurCol]
	ld e, a
	jr nz, .subtract
	; hl += [wPokeAnimBitmaskCurCol]
	ld d, 0
	add hl, de
	ret

.subtract
	; hl -= [wPokeAnimBitmaskCurCol]
	ld a, l
	sub e
	ld l, a
	ret nc
	dec h
	ret

.GetTilemap:
	push af
	ld a, [wPokeAnimFrontpicHeight]
	cp 5
	jr z, .check_add_24
	cp 6
	jr z, .check_add_13
	pop af
	ret

.check_add_24
	pop af
	cp 5 * 5
	jr nc, .add_24
	push hl
	push de
	ld hl, ._5by5
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	pop de
	pop hl
	ret

.add_24
	add 24
	ret

.check_add_13
	pop af
	cp 6 * 6
	jr nc, .add_13
	push hl
	push de
	ld hl, ._6by6
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	pop de
	pop hl
	ret

.add_13
	add 13
	ret

MACRO poke_anim_box
	for y, 7, 7 * (\1 + 1), 7
		for x, 7 - \1, 7
			db x + y
		endr
	endr
ENDM

._5by5:
	poke_anim_box 5
	; db  9, 10, 11, 12, 13
	; db 16, 17, 18, 19, 20
	; db 23, 24, 25, 26, 27
	; db 30, 31, 32, 33, 34
	; db 37, 38, 39, 40, 41

._6by6:
	poke_anim_box 6
	; db  8,  9, 10, 11, 12, 13
	; db 15, 16, 17, 18, 19, 20
	; db 22, 23, 24, 25, 26, 27
	; db 29, 30, 31, 32, 33, 34
	; db 36, 37, 38, 39, 40, 41
	; db 43, 44, 45, 46, 47, 48

.GetStartCoord:
	ld hl, wPokeAnimCoord
	ld a, [hli]
	ld h, [hl]
	ld l, a

	ld a, [wPokeAnimFrontpicHeight]
	ld de, 0
	ld bc, 6
	cp 7
	jr z, .okay
	ld de, SCREEN_WIDTH + 1
	ld bc, SCREEN_WIDTH + 5
	cp 6
	jr z, .okay
	ld de, 2 * SCREEN_WIDTH + 1
	ld bc, 2 * SCREEN_WIDTH + 5
.okay

	ld a, [wBoxAlignment]
	and a
	jr nz, .add_bc
	add hl, de
	ret

.add_bc
	add hl, bc
	ret

.NextBit:
	ld hl, wPokeAnimBitmaskCurRow
	inc [hl]
	ld c, [hl]
	ld a, [wPokeAnimFrontpicHeight]
	cp c
	jr nz, .no_carry
	xor a
	ld [wPokeAnimBitmaskCurRow], a
	ld hl, wPokeAnimBitmaskCurCol
	inc [hl]
	ld c, [hl]
	ld a, [wPokeAnimFrontpicHeight]
	cp c
	jr nz, .no_carry
	scf
	ret

.no_carry
	xor a
	ret

PokeAnim_PlaceGraphic:
	call .ClearBox
	ld a, [wBoxAlignment]
	and a
	jr nz, .flipped
	ld de, 1
	ld bc, 0
	jr .okay

.flipped
	ld de, -1
	ld bc, 6

.okay
	ld hl, wPokeAnimCoord
	ld a, [hli]
	ld h, [hl]
	ld l, a
	add hl, bc
	lb bc, 7, 7
	ld a, [wPokeAnimGraphicStartTile]
.loop
	push bc
	push hl
	push de
	ld de, SCREEN_WIDTH
.loop2
	ld [hl], a
	inc a
	add hl, de
	dec b
	jr nz, .loop2
	pop de
	pop hl
	add hl, de
	pop bc
	dec c
	jr nz, .loop
	ret

.ClearBox:
	ld hl, wPokeAnimCoord
	ld a, [hli]
	ld h, [hl]
	ld l, a
	lb bc, 7, 7
	jmp ClearBox

PokeAnim_SetVBank1:
	xor a
	assert NO_BG_MAP_TRANSFER == 0
	ldh [hBGMapMode], a

	call PokeAnim_GetAttrMapCoord
	ld de, SCREEN_WIDTH - 7
	ld a, 7
.col
	ld c, 7
.row
	set B_BG_BANK1, [hl]
	inc hl
	dec c
	jr nz, .row
	add hl, de ; Advance to the next row.
	dec a
	jr nz, .col

	farjp HDMATransferAttrMapToWRAMBank3

PokeAnim_SetVBank0:
	call PokeAnim_GetAttrMapCoord
	ld de, SCREEN_WIDTH - 7
	ld a, 7
.col
	ld c, 7
.row
	res B_BG_BANK1, [hl]
	inc hl
	dec c
	jr nz, .row
	add hl, de ; Advance to the next row.
	dec a
	jr nz, .col
	ret

PokeAnim_GetAttrMapCoord:
	ld hl, wPokeAnimCoord
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, wAttrmap - wTilemap
	add hl, de
	ret

GetMonAnimDataIndex:
	; c = species
	ld a, [wPokeAnimSpecies]
	ld c, a
	; b = form
	ld a, [wPokeAnimVariant]
	ld b, a
	; bc = index
	jmp GetCosmeticSpeciesAndFormIndex

GetMonAnimPointer:
	call GetMonAnimDataIndex
	ld a, [wPokeAnimIdleFlag]
	and a
	ld hl, AnimationPointers
	ld a, BANK(AnimationPointers)
	jr z, .extras
	ld hl, AnimationExtraPointers
	ld a, BANK(AnimationExtraPointers)
.extras
	add hl, bc
	add hl, bc
	ld [wPokeAnimPointerBank], a
	call GetFarWord
	ld de, wPokeAnimDecompressed

.loop
	ld a, [wPokeAnimPointerBank]
	call GetFarByte
	inc hl
	ld b, a ; the compressed byte
	assert PIC_ANIM_CMD_MASK == %01100000
rept 3
	rlca
endr
	and (PIC_ANIM_CMD_MASK << 3) >> 8 ; %11
	jr z, .decode_frame
	dec a
	jr z, .decode_setrepeat
	dec a
	jr z, .decode_dorepeat

; frame with implicit duration
	ld a, b
	and PIC_ANIM_PARAM_MASK
	ld [de], a
	inc de
	ld a, IMPLICIT_FRAME_DURATION
	jr .check_end

.decode_setrepeat
	ld a, setrepeat_command
	jr .decode_repeat

.decode_dorepeat
	ld a, dorepeat_command
.decode_repeat
	ld [de], a
	inc de
	ld a, b
	and PIC_ANIM_PARAM_MASK
	jr .check_end

.decode_frame
	ld a, b
	assert PIC_ANIM_END_MASK == 1 << 7
	bit 7, b
	jr nz, .end_anim
	and PIC_ANIM_PARAM_MASK
	ld [de], a
	inc de
	ld a, [wPokeAnimPointerBank]
	call GetFarByte
	inc hl
	ld b, a
	and ~PIC_ANIM_END_MASK
.check_end
	ld [de], a
	inc de
	bit 7, b
	jr z, .loop
.end_anim
	ld a, endanim_command
	ld [de], a
	ret

GetMonFramesPointer:
	call GetMonAnimDataIndex
	ld h, b
	ld l, c
	add hl, hl
	add hl, bc
	add hl, hl
	add hl, bc
	ld bc, PokemonPicPointers
	add hl, bc
	ld a, BANK(PokemonPicPointers)
	call GetFarByte
	ld [wPokeAnimFramesBank], a
	ld bc, 5
	add hl, bc
	ld a, BANK(PokemonPicPointers)
	call GetFarWord
	ld a, l
	ld [wPokeAnimFramesAddr], a
	ld a, h
	ld [wPokeAnimFramesAddr + 1], a
	ret

GetMonBitmaskPointer:
	call GetMonAnimDataIndex
	ld hl, BitmasksPointers
	add hl, bc
	add hl, bc
	ld a, BANK(BitmasksPointers)
	ld [wPokeAnimBitmaskBank], a
	call GetFarWord
	ld a, l
	ld [wPokeAnimBitmaskAddr], a
	ld a, h
	ld [wPokeAnimBitmaskAddr + 1], a
	ret

HOF_AnimateFrontpic:
	call IsCurPartySpeciesAPokemon
	jr c, .fail
	ld h, d
	ld l, e
	push bc
	push hl
	ld de, vTiles2
	farcall PrepareAnimatedFrontpic
	pop hl
	pop bc
	ld d, 0
	ld e, c
	call AnimateFrontpic
	xor a
	ld [wBoxAlignment], a
	ret

.fail
	xor a
	ld [wBoxAlignment], a
	inc a
	ld [wCurPartySpecies], a
	ret
