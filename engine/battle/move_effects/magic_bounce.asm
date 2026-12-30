DEF CHARGING_MAGIC_BOUNCE EQU 3

BattleCommand_bounceback:
; Possibly bounce back an attack with Magic Bounce
	call GetOpponentIgnorableAbility
	cp MAGIC_BOUNCE
	ret nz

	; Someone behind Protect will not bounceback
	ld a, [wAttackMissed]
	cp ATKFAIL_PROTECT
	ret z

	; Someone who is semi-invulnerable will not bounceback (ask GF why).
	; Hazards were still affected in Gen V specifically, but not in VI+
	call CheckHiddenOpponent
	ret nz

	; Some moves bypass Substitute
	ld hl, SubstituteBypassMoves
	call IsInByteArray
	jr c, .sub_ok

	; Otherwise, Substitute blocks it
	call CheckSubstituteOpp
	ret nz

.sub_ok
	; A reflected move can't bounce again.
	call CheckUserIsCharging
	cp CHARGING_MAGIC_BOUNCE
	ret z

	; EndMoveEffect needs the original script after the reflection.
	call GetMoveScriptCursor
	push hl

	ld a, BATTLE_VARS_MOVE
	call GetBattleVar
	ld b, a
	push bc
	call SwitchTurn

	; Store old move and replace with the bounced move
	ld a, BATTLE_VARS_MOVE
	call GetBattleVarAddr
	ld a, [hl]
	pop bc
	ld [hl], b
	push af

	push bc
	farcall BeginAndShowUserAbility
	pop bc
	ld a, b
	ld [wNamedObjectIndex], a
	call GetMoveName
	ld hl, BouncedBackText
	call StdBattleTextbox
	farcall EndAbility

	; Skip the second accuracy check and used-move text.
	ld a, BATTLE_VARS_SUBSTATUS2
	call GetBattleVarAddr
	set SUBSTATUS_IN_ABILITY, [hl]

	; Invert who went first
	call InvertMoveUser

	; Run the reflected move while the sides are still reversed.
	call UpdateMoveData
	call BattleCommand_lowersub
	call CheckUserIsCharging
	push af
	ld a, CHARGING_MAGIC_BOUNCE
	call _ResetTurn
	call RunMoveEffects

	; The reflector may still have its own move to use this turn.
	call GetUserChargingAddr
	pop af
	ld [hl], a

	; Restore old data
	call InvertMoveUser

	ld a, BATTLE_VARS_SUBSTATUS2
	call GetBattleVarAddr
	res SUBSTATUS_IN_ABILITY, [hl]

	ld a, BATTLE_VARS_MOVE
	call GetBattleVarAddr
	pop af
	ld [hl], a
	call UpdateMoveData
	call SwitchTurn

	pop hl
	call SetMoveScriptCursor
	jmp EndMoveEffect

InvertMoveUser:
	ld a, [wEnemyGoesFirst]
	xor 1
	ld [wEnemyGoesFirst], a

	ld hl, wMoveState
	swap [hl]
	jmp InvertDeferredSwitch

INCLUDE "data/moves/substitute_bypass_moves.asm"
