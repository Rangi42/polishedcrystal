BattleCommand_lowkick:
	push bc
	push de
	ldh a, [hBattleTurn]
	and a
	ld hl, wBattleMonSpecies
	jr nz, .got_opp_species
	ld hl, wEnemyMonSpecies
.got_opp_species
	ld c, [hl]
	ld de, wBattleMonForm - wBattleMonSpecies
	add hl, de
	ld b, [hl]
	farcall GetSpeciesWeight
	ld d, h
	ld e, l

	call GetOpponentIgnorableAbility
	cp LIGHT_METAL
	jr nz, .not_light_metal
	srl d
	rr e

.not_light_metal
	ld hl, LowKickPowerByWeight
.loop2
	ld a, [hli]
	ld c, a
	; Subtract one extra so carry means minimum weight <= de, even at zero.
	scf
	ld a, [hli]
	sbc e
	ld a, [hli]
	sbc d
	jr nc, .loop2
.got_power
	pop de
	ld d, c
	pop bc
	ret

INCLUDE "data/moves/low_kick_power.asm"
