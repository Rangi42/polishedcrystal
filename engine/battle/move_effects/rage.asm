BattleCommand_rage:
	ld a, BATTLE_VARS_SUBSTATUS2
	call GetBattleVarAddr
	set SUBSTATUS_RAGE, [hl]
	ret
