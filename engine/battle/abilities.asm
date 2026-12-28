RunEntryAbilitiesInner:
	; See if we are doing a Neutralizing Gas deactivation, which
	; ignores some entry abilities.
	call GetOpponentIgnorableAbility
	inc a
	jr nz, _RunEntryAbilitiesInner
	; fallthrough
RunEntryAbilitiesInner_SkillSwap:
; Runs on Skill Swap or pending Neutralizing Gas deactivation.
	; Some abilities do nothing in this case.
	call GetTrueUserAbility
	cp IMPOSTER
	ret z
	cp CLOUD_NINE
	ret z
	; fallthrough
_RunEntryAbilitiesInner:
	; Chain-triggering causes graphical glitches, so ensure animations
	; are re-enabled (which also takes care of existing ability slideouts)
	call EndAbility
	call HasUserFainted
	ret z
	; These abilities cannot be ignored.
	call HasOpponentFainted
	ld hl, BattleEntryAbilities
	jr z, UserAbilityJumptable
	ld hl, BattleEntryAbilitiesNonfainted
	jr UserAbilityJumptable

UserIgnorableAbilityJumptable:
	call GetTrueUserIgnorableAbility
	jr AbilityJumptable

RunEnemyStatusHealAbilities:
	call StackCallOpponentTurn
RunStatusHealAbilities:
	ld hl, StatusHealAbilities
UserAbilityJumptable:
	call GetTrueUserAbility
AbilityJumptable:
	; If we at some point make the AI learn abilities, keep this.
	; For now it just jumps to the general jumptable function
	jmp BattleJumptable

BattleEntryAbilitiesNonfainted:
	dbw TRACE, TraceAbility
	dbw IMPOSTER, ImposterAbility
	dbw INTIMIDATE, IntimidateAbility
	dbw DOWNLOAD, DownloadAbility
	dbw ANTICIPATION, AnticipationAbility
	dbw FOREWARN, ForewarnAbility
	dbw FRISK, FriskAbility
	dbw UNNERVE, UnnerveAbility
BattleEntryAbilities:
	dbw DRIZZLE, DrizzleAbility
	dbw DROUGHT, DroughtAbility
	dbw SAND_STREAM, SandStreamAbility
	dbw SNOW_WARNING, SnowWarningAbility
	dbw CLOUD_NINE, CloudNineAbility
	dbw PRESSURE, PressureAbility
	dbw MOLD_BREAKER, MoldBreakerAbility
	dbw NEUTRALIZING_GAS, NeutralizingGasAbility
	dbw SCREEN_CLEANER, ScreenCleanerAbility
	; fallthrough
StatusHealAbilities:
; Status immunity abilities that autoproc if the user gets the status or the ability
	dbw LIMBER, LimberAbility
	dbw IMMUNITY, ImmunityAbility
	dbw PASTEL_VEIL, PastelVeilAbility
	dbw MAGMA_ARMOR, MagmaArmorAbility
	dbw WATER_VEIL, WaterVeilAbility
	dbw INSOMNIA, InsomniaAbility
	dbw VITAL_SPIRIT, VitalSpiritAbility
	dbw OWN_TEMPO, OwnTempoAbility
	dbw OBLIVIOUS, ObliviousAbility
	dbw -1, -1

CloudNineAbility:
	ld hl, NotifyCloudNine
	jr NotificationAbilities
PressureAbility:
	ld hl, NotifyPressure
	jr NotificationAbilities
MoldBreakerAbility:
	ld hl, NotifyMoldBreaker
	jr NotificationAbilities
UnnerveAbility:
	ld hl, NotifyUnnerve
	jr NotificationAbilities
NeutralizingGasAbility:
	ld hl, NotifyNeutralizingGas
NotificationAbilities:
	call BeginAndShowUserAbility
	call StdBattleTextbox
	jmp EndAbility

ImmunityAbility:
PastelVeilAbility:
	ld a, 1 << PSN
	jr HealStatusAbility
WaterVeilAbility:
	ld a, 1 << BRN
	jr HealStatusAbility
MagmaArmorAbility:
	ld a, 1 << FRZ
	jr HealStatusAbility
LimberAbility:
	ld a, 1 << PAR
	jr HealStatusAbility
InsomniaAbility:
VitalSpiritAbility:
	ld a, SLP_MASK
	; fallthrough
HealStatusAbility:
	ld b, a
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and b
	ret z ; not afflicted/wrong status
	call BeginAndShowUserAbility
	ld a, BATTLE_VARS_STATUS
	call GetBattleVarAddr
	xor a
	ld [hl], a
	ld hl, BecameHealthyText
	call StdBattleTextbox
	call EndAbility
	ldh a, [hBattleTurn]
	and a
	jmp z, UpdateBattleMonInParty
	jmp UpdateEnemyMonInParty

OwnTempoAbility:
	ld a, BATTLE_VARS_SUBSTATUS3
	call GetBattleVar
	bit SUBSTATUS_CONFUSED, a
	ret z ; not confused
	call BeginAndShowUserAbility
	ld a, BATTLE_VARS_SUBSTATUS3
	call GetBattleVarAddr
	res SUBSTATUS_CONFUSED, [hl]
	ld hl, ConfusedNoMoreText
	call StdBattleTextbox
	jmp EndAbility

ObliviousAbility:
	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVar
	bit SUBSTATUS_IN_LOVE, a
	ret z ; not infatuated
	call BeginAndShowUserAbility
	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVarAddr
	res SUBSTATUS_IN_LOVE, [hl]
	ld hl, NoLongerInfatuatedText
	call StdBattleTextbox
	jmp EndAbility

TraceAbility:
	call GetOpponentIgnorableAbility
	ld b, a
	call AbilityCanBeTraced
	ret nz
	push af
	farcall BufferAbility

	call BeginAndShowUserAbility
	call ShowOpponentAbility
	pop af
	push af
	call ShowAbilityReplacement
	ld hl, TraceActivationText
	call StdBattleTextbox
	call EndAbility

	ld a, BATTLE_VARS_ABILITY
	call GetBattleVarAddr
	pop af
	ld [hl], a
	jmp RunEntryAbilitiesInner

; Lasts 5 turns consistent with Generation VI.
DrizzleAbility:
	ld a, WEATHER_RAIN
	jr WeatherAbility
DroughtAbility:
	ld a, WEATHER_SUN
	jr WeatherAbility
SandStreamAbility:
	ld a, WEATHER_SANDSTORM
	jr WeatherAbility
SnowWarningAbility:
	ld a, WEATHER_HAIL
	; fallthrough
WeatherAbility:
	ld b, a
	ld a, [wBattleWeather]
	cp b
	ret z ; don't re-activate it

	call BeginAndShowUserAbility
	; Disable running animations as part of Start(wWeather) commands. This will not block
	; PlayBattleAnimDE that plays the animation manually.
	ld a, b
	cp WEATHER_RAIN
	jr z, .handlerain
	cp WEATHER_SUN
	jr z, .handlesun
	cp WEATHER_HAIL
	jr z, .handlehail
	; is sandstorm
	ld de, SANDSTORM
	farcall PlayBattleAnimDE
	farcall BattleCommand_startsandstorm
	jmp EndAbility
.handlerain
	ld de, RAIN_DANCE
	farcall PlayBattleAnimDE
	farcall BattleCommand_startrain
	jmp EndAbility
.handlesun
	ld de, SUNNY_DAY
	farcall PlayBattleAnimDE
	farcall BattleCommand_startsun
	jmp EndAbility
.handlehail
	ld de, HAIL
	farcall PlayBattleAnimDE
	farcall BattleCommand_starthail
	jmp EndAbility

IntimidateAbility:
	; does not work against Inner Focus, Own Tempo, Oblivious, Scrappy
	call GetOpponentIgnorableAbility
	ld b, a
	inc a
	jr z, .intimidate_ok
	dec a
	call GetAbilityFlags
	and ABILFLAG_NO_INTIMIDATE
	jr z, .intimidate_ok
	farcall BufferAbility
	call BeginAndShowUserAbility
	call ShowOpponentAbility
	ld hl, BattleText_IntimidateResisted
	call StdBattleTextbox
	jmp EndAbility

.intimidate_ok
	call BeginUserAbility
	ld b, ATTACK
	farcall ForceLowerOppStat

	; if stat decrease happened, proc Rattled
	call SwitchTurn
	ld a, [wFailedMessage]
	and a
	jr nz, .continue
	call GetTrueUserIgnorableAbility
	cp RATTLED
	ld b, SPEED
	call z, StatUpAbility

.continue
	call SwitchTurn
	call EndAbility
	farcall CheckMirrorHerb
	farjp CheckStatHerbsAfterAbility

DownloadAbility:
; Increase Atk if enemy Def is lower than SpDef, otherwise SpAtk
	call BeginUserAbility
	ld hl, wEnemyMonDefense
	ldh a, [hBattleTurn]
	and a
	jr z, .ok
	ld hl, wBattleMonDefense
.ok
	ld a, [hli]
	ld b, a
	ld a, [hl]
	ld c, a
	ld hl, wEnemyMonSpDef + 1
	ldh a, [hBattleTurn]
	and a
	jr z, .ok2
	ld hl, wBattleMonSpDef + 1
.ok2
	ld a, [hld]
	ld e, a
	ld a, [hl]
	cp b
	jr c, .inc_spatk
	jr nz, .inc_atk
	; The high defense bits are equal, so compare the lower bits
	ld a, c
	cp e
	jr c, .inc_atk
.inc_spatk
	ld b, SP_ATTACK
	jr .got_stat
.inc_atk
	ld b, ATTACK
.got_stat
	farcall ForceRaiseStat
	call EndAbility
	farjp CheckMirrorHerb

ImposterAbility:
	call BeginAndShowUserAbility
	farcall BattleCommand_transform
	jmp EndAbility

AnticipationAbility:
; Anticipation considers special types (just Hidden Power is applicable here) as
; whatever type they are listed as (e.g. HP is Normal). It will also (as of 5gen)
; treat Counter/Mirror Coat (and Metal Burst) as attacking moves of their type.
; It also ignores Pixilate and Galvanize.
	ldh a, [hBattleTurn]
	and a
	ld hl, wEnemyMonMoves
	jr z, .got_move_ptr
	ld hl, wBattleMonMoves
.got_move_ptr
	; Since Anticipation can run in the middle of a turn and we don't want to ruin the
	; opponent's move struct, save the current move of it to be reapplied afterwards.
	call SwitchTurn
	ld a, BATTLE_VARS_MOVE
	call GetBattleVar
	push af
	ld b, NUM_MOVES
.loop
	; a mon can have less than 4 moves
	ld a, [hli]
	and a
	jr z, .done
	; copy the current move into the move structure to make CheckTypeMatchup happy
	push hl
	push bc
	push af
	ldh a, [hBattleTurn]
	and a
	ld de, wPlayerMoveStruct
	jr z, .got_move_struct
	ld de, wEnemyMoveStruct
.got_move_struct
	pop af
	call GetFixedMoveStruct
	; Ignore status moves. Don't ignore Counter/Mirror Coat (counterintuitive)
	ld a, BATTLE_VARS_MOVE_CATEGORY
	call GetBattleVar
	cp STATUS
	jr z, .end_of_loop
	; If the move is super effective, shudder
	farcall BattleCheckTypeMatchup
	ld a, [wTypeMatchup]
	cp SUPER_EFFECTIVE
	jr nc, .shudder
.end_of_loop
	pop bc
	pop hl
	dec b
	jr nz, .loop
	jr .done
.shudder
	pop bc
	pop hl
	call BeginAndShowOpponentAbility
	ld hl, ShudderedText
	call StdBattleTextbox
	call EndAbility
.done
	; now restore the move struct
	pop af
	push af
	ldh a, [hBattleTurn]
	and a
	ld de, wPlayerMoveStruct
	jr z, .got_move_struct2
	ld de, wEnemyMoveStruct
.got_move_struct2
	pop af
	call GetFixedMoveStruct
	jmp SwitchTurn

ForewarnAbility:
; A note on moves with non-regular damage: Bulbapedia and Showdown has conflicting info on
; what power these moves actually have. I am using Showdown numbers here which assigns
; 160 to counter moves and 80 to everything else with nonstandard base power.
	ldh a, [hBattleTurn]
	and a
	ld hl, wEnemyMonMoves
	jr z, .got_move_ptr
	ld hl, wBattleMonMoves
.got_move_ptr
	ld a, NUM_MOVES + 1
	ld [wForewarnIterator], a ; iterator
	xor a
	ld [wForewarnEqualCount], a ; used when randomizing between equal-power moves
	ld [wForewarnBestMove], a ; highest power move index
	ld [wForewarnBestPower], a ; power of said move for comparing
.loop
	ld a, [wForewarnIterator]
	dec a
	jr z, .done
	ld [wForewarnIterator], a
	; a mon can have less than 4 moves
	ld a, [hli]
	and a
	jr z, .done

	; Check for special cases
	ld b, a
	push hl
	farcall GetMoveEffect
	pop hl
	ld c, 120
	cp EFFECT_COUNTER
	jr z, .compare_power
.not_special
	ld a, b
	push hl
	ld hl, Moves + MOVE_POWER
	call GetMoveProperty
	pop hl
	ld c, a
	; Status moves have 0 power
	and a
	jr z, .loop
.compare_power
	; b: current move ID, c: current move power
	ld a, [wForewarnBestPower]
	cp c
	jr z, .randomize
	jr nc, .loop
	; This move has higher BP, reset the random range
	xor a
	ld [wForewarnEqualCount], a
	jr .replace
.randomize
	; Move power was equal: randomize. This is done as follows as to give even results:
	; 2 moves share power: 2nd move replaces 1/2 of the time
	; 3 moves share power: 3rd move replaces 1/3 of the time
	; 4 moves share power: 4th move replaces 1/4 of the time
	ld a, [wForewarnEqualCount]
	inc a ; no-optimize inefficient WRAM increment/decrement
	ld [wForewarnEqualCount], a
	inc a
	call BattleRandomRange
	and a
	jr nz, .loop
.replace
	ld a, b
	ld [wForewarnBestMove], a
	ld a, c
	ld [wForewarnBestPower], a
	jr .loop
.done
	; Check if we have an attacking move in first place
	ld a, [wForewarnBestMove]
	and a
	ret z
	push af
	call BeginAndShowUserAbility
	pop af
	ld [wNamedObjectIndex], a
	call GetMoveName
	ld hl, ForewarnText
	call StdBattleTextbox
	jmp EndAbility

FriskAbility:
	farcall GetOpponentItem
	ld a, [hl]
	and a
	ret z ; no item
	call BeginAndShowUserAbility
	call GetCurItemName
	ld hl, FriskedItemText
	call StdBattleTextbox
	jmp EndAbility

ScreenCleanerAbility:
	ld a, [wPlayerScreens]
	and a
	jr nz, .screens_up
	ld a, [wEnemyScreens]
	and a
	ret z
.screens_up
	call BeginAndShowUserAbility
	ldh a, [hBattleTurn]
	push af
	call .do_it
	call SwitchTurn
	call .do_it
	pop af
	ldh [hBattleTurn], a
	jmp EndAbility

.do_it
	farcall GetTurnAndPlacePrefix
	ld hl, wPlayerScreens
	jr z, .got_screens
	ld hl, wEnemyScreens
.got_screens
	ld a, [hl]
	push af
	ld [hl], 0
	and SCREENS_REFLECT
	jr z, .no_reflect
	ld hl, BattleText_ReflectFaded
	call StdBattleTextbox
.no_reflect
	pop af
	and SCREENS_LIGHT_SCREEN
	ret z
	ld hl, BattleText_LightScreenFell
	jmp StdBattleTextbox

RunEnemySynchronizeAbility:
	call SwitchTurn
	call GetTrueUserIgnorableAbility
	cp SYNCHRONIZE
	call z, SynchronizeAbility
	jmp SwitchTurn

SynchronizeAbility:
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and 1 << PAR | 1 << BRN | 1 << PSN
	ret z ; not statused or frozen/asleep (which doesn't proc Synchronize)
	call BeginAndShowUserAbility
	farcall ResetMiss
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	cp 1 << PAR
	jr z, .is_par
	cp 1 << BRN
	jr z, .is_brn
	cp 1 << PSN
	jr z, .is_psn
	farcall BattleCommand_toxic
	jmp EndAbility
.is_psn
	farcall BattleCommand_poison
	jmp EndAbility
.is_par
	farcall BattleCommand_paralyze
	jmp EndAbility
.is_brn
	farcall BattleCommand_burn
	jmp EndAbility

ResolveOpponentBerserk_CheckMultihit:
; Does nothing if we're currently in an ongoing multihit move.
	; Regular multihit
	ld a, BATTLE_VARS_SUBSTATUS3
	call GetBattleVarAddr
	bit SUBSTATUS_IN_LOOP, [hl]
	ret nz

	; Check if user has Parental Bond
	call GetTrueUserIgnorableAbility
	cp PARENTAL_BOND
	ret z

	; fallthrough
ResolveOpponentBerserk:
	ld a, BATTLE_VARS_SUBSTATUS2_OPP
	call GetBattleVarAddr
	bit SUBSTATUS_IN_ABILITY, [hl]
	ret z
	res SUBSTATUS_IN_ABILITY, [hl]

	call GetOpponentIgnorableAbility
	cp BERSERK
	ret nz

	farcall CheckSheerForceNegation
	ret z

	call SwitchTurn
	ld b, SP_ATTACK
	call StatUpAbility
	jmp SwitchTurn

RunFaintAbilities:
; abilities that run after an attack faints an enemy
	farcall GetFutureSightUser
	ret nz
	ld hl, UserFaintAbilities
	call UserIgnorableAbilityJumptable
	call GetOpponentIgnorableAbility
	call SwitchTurn
	ld hl, TargetFaintAbilities
	call AbilityJumptable
	jmp SwitchTurn

UserFaintAbilities:
	dbw MOXIE, MoxieAbility
	dbw -1, -1

TargetFaintAbilities:
	dbw AFTERMATH, AftermathAbility
	dbw INNARDS_OUT, InnardsOutAbility
	dbw -1, -1

InnardsOutAbility:
	farcall GetFutureSightUser
	ret nz
	call BeginAndShowUserAbility
	call SwitchTurn
	ld a, [wDamageTaken]
	and $f
	ld b, a
	ld a, [wDamageTaken + 1]
	ld c, a
	farcall SubtractHPFromUser_OverrideFaintOrder
	ld hl, IsHurtText
	call StdBattleTextbox
	call EndAbility
	jmp SwitchTurn

AftermathAbility:
	; Damp protects against this
	call GetOpponentIgnorableAbility
	cp DAMP
	ret z
	; Only contact moves proc Aftermath
	call CheckOpponentContactMove
	ret c
.is_contact
	call BeginAndShowUserAbility
	call SwitchTurn
	call GetQuarterMaxHP
	farcall SubtractHPFromUser_OverrideFaintOrder
	ld hl, IsHurtText
	call StdBattleTextbox
	call EndAbility
	jmp SwitchTurn

RunHitAbilities:
; abilities that run on hitting the enemy with an offensive attack
	call CheckContactMove
	call nc, RunContactAbilities
	call HasOpponentFainted
	ld hl, EnemyHitAbilities
	jr z, .got_enemy_abilities
	ld hl, EnemyHitAbilitiesNonfainted
.got_enemy_abilities
	; Store type and category (phy/spe/sta) so that abilities can check on them
	ld a, BATTLE_VARS_MOVE_CATEGORY
	call GetBattleVar
	ld b, a
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	ld c, a
	call GetOpponentIgnorableAbility
	call SwitchTurn
	call AbilityJumptable
	jmp SwitchTurn

EnemyHitAbilitiesNonfainted:
	dbw JUSTIFIED, JustifiedAbility
	dbw RATTLED, RattledAbility
	dbw WEAK_ARMOR, WeakArmorAbility
EnemyHitAbilities:
	dbw CURSED_BODY, CursedBodyAbility
	dbw -1, -1

CursedBodyAbility:
	call SwitchTurn
	farcall GetFutureSightUser
	call SwitchTurn
	ret nc
	farcall CheckSubHit
	ret nz
	ld a, 10
	call BattleRandomRange
	cp 3
	ret nc
	call BeginUserAbility
	; this runs ShowPendingUserAbility when relevant
	farcall BattleCommand_disable
	jmp EndAbility

RunContactAbilities:
; turn perspective is from the attacker
	ld hl, UserContactAbilities
	call UserIgnorableAbilityJumptable
	call GetOpponentIgnorableAbility
	call SwitchTurn
	ld hl, TargetContactAbilities
	call AbilityJumptable
	jmp SwitchTurn

UserContactAbilities:
	dbw POISON_TOUCH, PoisonTouchAbility
	dbw -1, -1

TargetContactAbilities:
	dbw IRON_BARBS, IronBarbsAbility
	dbw EFFECT_SPORE, EffectSporeAbility
	dbw FLAME_BODY, FlameBodyAbility
	dbw POISON_POINT, PoisonPointAbility
	dbw STATIC, StaticAbility
	dbw CUTE_CHARM, CuteCharmAbility
	dbw TANGLING_HAIR, TanglingHairAbility
	dbw PERISH_BODY, PerishBodyAbility
	dbw -1, -1

CuteCharmAbility:
	call HasUserFainted
	ret z

	; Only works 30% of the time.
	ld a, 10
	call BattleRandomRange
	cp 3
	ret nc

	call BeginUserAbility
	; this runs ShowPendingUserAbility when relevant
	farcall BattleCommand_attract
	jmp EndAbility

PerishBodyAbility:
	; can't just use BattleCommand_perishsong
	; since Soundproof has no effect here
	ld hl, wPlayerPerishCount
	ld de, wEnemyPerishCount
	ldh a, [hBattleTurn]
	and a
	call z, SwapHLDE

	ld a, [hl]
	and a
	ret nz ; don't activate if attacker already has a perish count
	ld [hl], 4

	ld a, [de]
	and a
	jr nz, .no_user
	ld a, 4
	ld [de], a
.no_user
	call BeginAndShowUserAbility
	ld hl, StartPerishBodyText
	call StdBattleTextbox
	jmp EndAbility

TanglingHairAbility:
	call HasOpponentFainted
	ret z

	call BeginUserAbility
	ld b, SPEED
	ld a, STAT_SILENT
	farcall _ForceLowerOppStat
	call EndAbility
	farjp CheckMirrorHerb

IronBarbsAbility:
	call HasOpponentFainted
	ret z

	call GetOpponentIgnorableAbility
	cp MAGIC_GUARD
	ret z

	call BeginAndShowUserAbility
	call SwitchTurn
	call GetEighthMaxHP
	farcall SubtractHPFromUser_OverrideFaintOrder
	ld hl, IsHurtText
	call StdBattleTextbox
	call EndAbility
	jmp SwitchTurn

EffectSporeAbility:
	call CheckIfTargetIsGrassType
	ret z
	call GetOpponentIgnorableAbility
	cp OVERCOAT
	ret z
	farcall GetOpponentItemAfterUnnerve
	ld a, b
	cp HELD_SAFETY_GOGGLES
	ret z
	ld a, 3
	call BattleRandomRange
	and a
	jr z, PoisonPointAbility
	dec a
	jr z, StaticAbility

	; If we put the foe to sleep, we need to immediately cancel an ongoing
	; multihit move. Due to this, add some special handling for sleep in
	; particular. Note that Chesto or Lum will prevent this, which is why
	; we check the sleep state after the fact, not merely "did we put
	; the foe to sleep".

	; Is the foe already statused? Avoids the latter check triggering
	; in case the foe was already asleep and using Sleep Talk.
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVarAddr
	ld a, [hl]
	and a
	ret nz
	push hl
	ld hl, CanSleepTarget
	ld c, SLP_MASK
	call AfflictStatusAbility
	pop hl

	; Is the opponent now asleep?
	ld a, [hl]
	and SLP_MASK
	ret z

	; Are they using a multihit move?
	ld a, BATTLE_VARS_SUBSTATUS3_OPP
	call GetBattleVar
	bit SUBSTATUS_IN_LOOP, a
	ret z

	; Set the "hits left" counter to 1.
	ldh a, [hBattleTurn]
	and a
	ld hl, wEnemyRolloutCount
	jr z, .got_opponent_count
	ld hl, wPlayerRolloutCount
.got_opponent_count
	ld [hl], 1
	ret

FlameBodyAbility:
	ld hl, CanBurnTarget
	ld c, 1 << BRN
	jr AfflictStatusAbility
PoisonTouchAbility:
	; Poison Touch is the same as an opposing Poison Point, and since
	; abilities always run from the ability user's POV...
	; Doesn't apply when opponent has a Substitute up...
	farcall CheckSubHit
	ret nz
PoisonPointAbility:
	ld b, 1
	; fallthrough
DoPoisonAbility:
	ld hl, CanPoisonTarget
	ld c, 1 << PSN
	jr _AfflictStatusAbility
StaticAbility:
	ld hl, CanParalyzeTarget
	ld c, 1 << PAR
	; fallthrough
AfflictStatusAbility:
	ld b, 1
_AfflictStatusAbility:
	; Shield Dust+Covert Cloak will protect against attacker's status ability.
	inc b
	dec b
	jr nz, .enemy_ability
	call GetOpponentIgnorableAbility
	cp SHIELD_DUST
	ret z

	push hl
	push bc
	farcall GetOpponentItemAfterUnnerve
	ld a, b
	cp HELD_COVERT_CLOAK
	pop bc
	pop hl
	ret z

.enemy_ability
	; Only works 30% of the time.
	ld a, 10
	call BattleRandomRange
	cp 3
	ret nc

	push hl
	push bc
	ld a, BANK(CanPoisonTarget)
	call FarCall_hl
	pop bc
	pop hl
	ret nz

	call HasOpponentFainted
	ret z

	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVarAddr
	ld a, c
	cp SLP_MASK
	jr nz, .got_status

	; sleep for 1-3 turns (+1 including wakeup turn)
	ld a, 3
	call BattleRandomRange
	inc a
.got_status
	ld [hl], a

	call BeginUserAbility
	farcall DisplayStatusProblem
	call UpdateOpponentInParty
	call UpdateBattleHuds
	farcall PostStatusWithSynchronize
	jmp EndAbility

CheckNullificationAbilities:
; Doesn't deal with the active effect of this, but just checking if they apply vs
; an opponent's used attack (not Overcoat vs powder which is checked with Grass)
	; Most abilities depends on types and can use a lookup table, but a few
	; don't. Check these first.
	call GetOpponentIgnorableAbility
	ld b, a
	cp DAMP
	jr z, .damp
	cp WIND_RIDER
	jr z, .wind_rider
	cp BULLETPROOF
	jr z, .bulletproof
	cp SOUNDPROOF
	jr z, .soundproof
	cp FLASH_FIRE
	jr z, .flash_fire
	cp LIGHTNING_ROD
	jr z, .check_others

	ld a, BATTLE_VARS_MOVE_CATEGORY
	call GetBattleVar
	cp STATUS
	ret z

.check_others
	ld hl, TypeNullificationAbilities
.loop
	ld a, [hli]
	cp b
	jr z, .found_ability
	inc hl
	cp -1
	jr nz, .loop
	ret

.found_ability
	ld a, [hl]
	ld b, a
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp b
	jr z, .check_forcedmiss
	ret

.damp
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_EXPLOSION
	jr z, .ability_ok
	ret

.wind_rider
	ld hl, WindMoves
	jr z, .movelist_nullification

.bulletproof
	ld hl, BulletMoves
	jr z, .movelist_nullification

.soundproof
	ld hl, SoundMoves
	; fallthrough
.movelist_nullification
	ld a, BATTLE_VARS_MOVE
	call GetBattleVar
	call IsInByteArray
	jr c, .ability_ok
	ret

.flash_fire
	; Also affected by status moves and Will-O-Wisp
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_BURN
	jr nz, .check_others

.check_forcedmiss
	; These have higher priority for specific abilities.
	ld a, [wAttackMissed]
	dec a ; cp ATKFAIL_MISSED
	ret z
	dec a ; cp ATKFAIL_PROTECT
	ret z
.ability_ok
	ld a, ATKFAIL_ABILITY
	ld [wAttackMissed], a
	xor a ; kind of redundant, but helpful for the AI
	ld [wTypeMatchup], a
	ret

INCLUDE "data/abilities/type_nullification_abilities.asm"

RunEnemyNullificationAbilities:
; At this point, we are already certain that the ability will activate, so no additional
; checks are required.
	call StackCallOpponentTurn
.do_enemy_abilities
	ld hl, NullificationAbilities
	call UserIgnorableAbilityJumptable
	ret nz

	; For other abilities, don't do anything except print a message (for example Levitate)
	call BeginAndShowUserAbility
	call SwitchTurn
	ld hl, DoesntAffectText
	call StdBattleTextbox
	call EndAbility
	jmp SwitchTurn

NullificationAbilities:
	dbw DRY_SKIN, DrySkinAbility
	dbw FLASH_FIRE, FlashFireAbility
	dbw LIGHTNING_ROD, LightningRodAbility
	dbw MOTOR_DRIVE, MotorDriveAbility
	dbw SAP_SIPPER, SapSipperAbility
	dbw WIND_RIDER, WindRiderAbility
	dbw VOLT_ABSORB, VoltAbsorbAbility
	dbw WATER_ABSORB, WaterAbsorbAbility
	dbw DAMP, CannotUseTextAbility
	dbw ARMOR_TAIL, CannotUseTextAbility
	dbw -1, -1

CannotUseTextAbility:
	; doesn't use the normal activation message or "doesn't affect", because it
	; would be confusing
	ld a, BATTLE_VARS_MOVE_OPP
	call GetBattleVar
	ld [wNamedObjectIndex], a
	call GetMoveName
	call BeginAndShowUserAbility
	ld hl, CannotUseText
	call StdBattleTextbox
	jmp EndAbility

RunStatIncreaseAbilities:
	call StackCallOpponentTurn
RunEnemyStatIncreaseAbilities:
	call SwitchTurn
	ld hl, StatIncreaseAbilities
	call UserIgnorableAbilityJumptable
	jmp SwitchTurn

StatIncreaseAbilities:
	dbw COMPETITIVE, CompetitiveAbility
	dbw DEFIANT, DefiantAbility
	dbw -1, -1

SpeedBoostAbility:
	farcall GetTurnsTaken
	ld a, [hl]
	and a
	ret z
	jr SpeedUpAbility

CompetitiveAbility:
	ld b, $10 | SP_ATTACK
	jr StatUpAbility
DefiantAbility:
	ld b, $10 | ATTACK
	jr StatUpAbility
JustifiedAbility:
	; only for dark type moves
	ld a, c
	cp DARK
	ret nz
	jr AttackUpAbility
MoxieAbility:
	; Don't run if battle is over
	farcall CheckAnyOtherAliveOpponentMons
	ret z
	; fallthrough
SapSipperAbility:
WindRiderAbility:
AttackUpAbility:
	ld b, ATTACK
	jr StatUpAbility
LightningRodAbility:
	ld b, SP_ATTACK
	jr StatUpAbility
RattledAbility:
	; only for bug-, dark or ghost type moves
	ld a, c
	cp BUG
	jr z, .ok
	cp DARK
	jr z, .ok
	cp GHOST
	ret nz
.ok
	; fallthrough
MotorDriveAbility:
SteadfastAbility:
SpeedUpAbility:
	ld b, SPEED
StatUpAbility:
	call HasUserFainted
	ret z
	call BeginUserAbility
	ld a, STAT_SILENT
	farcall _ForceRaiseStat
	ld a, [wFailedMessage]
	and a
	jr z, .done

; Lightning Rod, Motor Drive and Sap Sipper prints a "doesn't affect" message instead.
	call GetTrueUserIgnorableAbility
	cp LIGHTNING_ROD
	jr z, .print_immunity
	cp MOTOR_DRIVE
	jr z, .print_immunity
	cp SAP_SIPPER
	jr z, .print_immunity
	cp WIND_RIDER
	jr nz, .done
.print_immunity
	call BeginAndShowUserAbility
	call SwitchTurn
	ld hl, DoesntAffectText
	call StdBattleTextbox
	call EndAbility
	call SwitchTurn
.done
	call EndAbility
	farjp CheckMirrorHerb

WeakArmorAbility:
	; only physical moves activate this
	ld a, b
	and a ; cp PHYSICAL
	ret nz

	call BeginUserAbility
	ld b, DEFENSE
	farcall LowerStat
	ld b, $10 | SPEED
	farcall RaiseStat
	call EndAbility
	farjp CheckMirrorHerb

FlashFireAbility:
	call BeginAndShowUserAbility
	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVarAddr
	ld a, [hl]
	and 1 << SUBSTATUS_FLASH_FIRE
	jr nz, .already_fired_up
	set SUBSTATUS_FLASH_FIRE, [hl]
	ld hl, FirePoweredUpText
	call StdBattleTextbox
	jmp EndAbility
.already_fired_up
	call SwitchTurn
	ld hl, DoesntAffectText
	call StdBattleTextbox
	call EndAbility
	jmp SwitchTurn

DrySkinAbility:
VoltAbsorbAbility:
WaterAbsorbAbility:
	call BeginAndShowUserAbility
	farcall CheckFullHP
	jr z, .full_hp
	call GetQuarterMaxHP
	farcall RestoreHP
	ld hl, RegainedHealthText
	call StdBattleTextbox
	jmp EndAbility
.full_hp
	ld hl, HPIsFullText
	call StdBattleTextbox
	jmp EndAbility

ApplySpeedAbilities:
; Passive speed boost abilities
	ld hl, SpeedAbilities
	jmp UserIgnorableAbilityJumptable

SpeedAbilities:
	dbw UNBURDEN, UnburdenAbility
	dbw SWIFT_SWIM, SwiftSwimAbility
	dbw CHLOROPHYLL, ChlorophyllAbility
	dbw SAND_RUSH, SandRushAbility
	dbw SLUSH_RUSH, SlushRushAbility
	dbw QUICK_FEET, QuickFeetAbility
	dbw -1, -1

UnburdenAbility:
	; Only if we have the Unburden volatile
	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVar
	bit SUBSTATUS_UNBURDEN, a
	ret z
	ln a, 2, 1 ; x2
	jmp MultiplyAndDivide

QuickFeetAbility:
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and a
	ret z
	ln a, 3, 2 ; x1.5
	jmp MultiplyAndDivide

ApplyPositiveAccuracyAbilities:
	ld hl, UserPositiveAccuracyAbilities
	jmp UserIgnorableAbilityJumptable

UserPositiveAccuracyAbilities:
	dbw COMPOUND_EYES, CompoundEyesAbility
	dbw -1, -1

ApplyNegativeUserAccuracyAbilities:
	ld hl, UserAccuracyAbilities
	jmp UserIgnorableAbilityJumptable

ApplyNegativeOpponentAccuracyAbilities:
	call GetOpponentIgnorableAbility
	ld hl, TargetAccuracyAbilities
	jmp AbilityJumptable

UserAccuracyAbilities:
	dbw COMPOUND_EYES, CompoundEyesAbility
	dbw HUSTLE, HustleAccuracyAbility
	dbw -1, -1

TargetAccuracyAbilities:
	; note that Wonder Skin needs to be checked separately, because
	; by the time this callback runs, base accuracy has already been
	; accounted for.
	dbw TANGLED_FEET, TangledFeetAbility
	dbw SAND_VEIL, SandVeilAbility
	dbw SNOW_CLOAK, SnowCloakAbility
	dbw WONDER_SKIN, WonderSkinAbility
	dbw -1, -1

CompoundEyesAbility:
; Increase accuracy by 30%
	ln a, 13, 10 ; x1.3
	jmp MultiplyAndDivide

HustleAccuracyAbility:
; Decrease accuracy for physical attacks by 20%
	ln a, 4, 5 ; 4/5 = 80%
	jmp ApplyPhysicalAttackDamageMod

TangledFeetAbility:
; Double evasion if confused
	ld a, BATTLE_VARS_SUBSTATUS3_OPP
	call GetBattleVar
	bit SUBSTATUS_CONFUSED, a
	ret z
	ln a, 1, 2 ; x0.5
	jmp MultiplyAndDivide

WonderSkinAbility:
; This effectively treats status moves as having 50% accuracy if above that.
	; Is it a status move?
	ld a, BATTLE_VARS_MOVE_CATEGORY
	call GetBattleVar
	cp STATUS
	ret nz

	; Does it have <=50% already?
	ld a, BATTLE_VARS_MOVE_ACCURACY
	call GetBattleVarAddr
	ld a, 50
	cp [hl]
	ret nc

	; Multiply by 50 / (move's accuracy).
	ld b, a
	ld c, [hl]
	jmp MultiplyAndDivideBC

SwiftSwimAbility:
	ld b, WEATHER_RAIN
	jr WeatherSpeedAbility
ChlorophyllAbility:
	ld b, WEATHER_SUN
	jr WeatherSpeedAbility
SandRushAbility:
	ld b, WEATHER_SANDSTORM
	jr WeatherSpeedAbility
SlushRushAbility:
	ld b, WEATHER_HAIL
WeatherSpeedAbility:
; Doubles Speed in relevant weather
	ln c, 2, 1 ; x2
	call GetWeatherAfterUserUmbrella
	jr WeatherBoostAbility

SandVeilAbility:
	ld b, WEATHER_SANDSTORM
	jr WeatherAccAbility
SnowCloakAbility:
	ld b, WEATHER_HAIL
WeatherAccAbility:
; Decrease target accuracy by 20% in relevant weather
	ln c, 4, 5 ; x0.8
	call GetSolarizedWeather
	call nz, GetWeatherAfterOpponentUmbrella
	; fallthrough
WeatherBoostAbility:
	cp b
	ret nz
	ld a, c
	jmp MultiplyAndDivide

RunWeatherAbilities:
	ld hl, WeatherAbilities
	jmp UserIgnorableAbilityJumptable

WeatherAbilities:
	dbw DRY_SKIN, DrySkinWeatherAbility
	dbw SOLAR_POWER, SolarPowerWeatherAbility
	dbw ICE_BODY, IceBodyAbility
	dbw RAIN_DISH, RainDishAbility
	dbw -1, -1

DrySkinWeatherAbility:
	call RainRecoveryAbility
	; fallthrough (these need different weather so calling both is OK)
SolarPowerWeatherAbility:
	call GetWeatherAfterUserUmbrella
	cp WEATHER_SUN
	ret nz
	call BeginAndShowUserAbility
	call GetEighthMaxHP
	farcall SubtractHPFromUser
	ld hl, IsHurtText
	call StdBattleTextbox
	jmp EndAbility

IceBodyAbility:
	ld b, WEATHER_HAIL
	jr WeatherRecoveryAbility
RainDishAbility:
RainRecoveryAbility:
	ld b, WEATHER_RAIN
WeatherRecoveryAbility:
	call GetWeatherAfterUserUmbrella
	cp b
	ret nz
	farcall CheckFullHP
	ret z
	call BeginAndShowUserAbility
	call GetTrueUserIgnorableAbility
	cp DRY_SKIN
	jr z, .eighth_max_hp
	call GetSixteenthMaxHP
	jr .restore
.eighth_max_hp
	call GetEighthMaxHP
.restore
	farcall RestoreHP
	ld hl, RegainedHealthText
	call StdBattleTextbox
	jmp EndAbility

EndturnAbilitiesA:
	ld hl, EndturnAbilityTableA
	jr _EndturnAbilities

EndturnAbilitiesB:
; these 2 routines are deliberately seperate to maintain vanilla accuracy
	ld hl, EndturnAbilityTableB
	; fallthrough
_EndturnAbilities:
	push hl
	call HasUserFainted
	pop hl
	ret z
	call UserIgnorableAbilityJumptable
	ld hl, StatusHealAbilities
	jmp UserIgnorableAbilityJumptable

EndturnAbilityTableA:
	dbw SHED_SKIN, ShedSkinAbility
	dbw HYDRATION, HydrationAbility
	dbw -1, -1

EndturnAbilityTableB:
	dbw CUD_CHEW, CudChewAbility
	dbw HARVEST, HarvestAbility
	dbw MOODY, MoodyAbility
	dbw PICKUP, PickupAbility
	dbw SPEED_BOOST, SpeedBoostAbility
	dbw BAD_DREAMS, BadDreamsAbility
	dbw -1, -1

CudChewAbility:
; Berries are re-indexed from $01-$7f, with $01 being FIRST_BERRY
; if bit 7 is clear, run reconsumption routines, otherwise clear bit 7
	assert NUM_BERRIES < $7f
	ld a, BATTLE_VARS_CUD_CHEW_BERRY
	call GetBattleVarAddr
	and a
	ret z
	rla
	jr nc, .eat_berry
	ccf
	rra
	ld [hl], a
	ret

.eat_berry:
	rra
	add FIRST_BERRY - 1
	ld [wCurItem], a
	xor a
	ld [hl], a
	call BeginUserAbility
	farcall ReconsumeConfusionHealingItem
	farcall ReconsumeHeldStatusHealingItem
	farcall ReconsumeHPHealingItem ; also Enigma Berry
	farcall ReconsumeStatBoostBerry ; also Lansat Berry
	farcall ReconsumeDefendHitBerry
	farcall ReconsumeLeppaBerry
	jmp EndAbility

HarvestAbility:
; At end of turn, re-harvest an used up Berry (100% in sun, 50% otherwise)
	call GetWeatherAfterUserUmbrella
	cp WEATHER_SUN
	jr z, .ok
	call BattleRandom
	add a
	ret c

.ok
	; Don't do anything if we have an item already
	farcall GetUserItem
	ld a, [hl]
	and a
	ret nz

	; Only Berries are picked
	push hl
	call GetUsedItemAddr
	pop de
	ld a, [hl]
	and a
	ret z
	ld [wCurItem], a
	ld b, a
	push bc
	push de
	push hl
	farcall CheckItemPocket
	pop hl
	pop de
	pop bc
	ld a, [wItemAttributeParamBuffer]
	cp BERRIES
	ret nz

	; Kill the used item
	xor a
	ld [hl], a

	; Pick up the item
	ld a, b
	ld [de], a

	ld hl, HarvestedItemText
	call RegainItemByAbility

	; For the player, update backup items. Even in trainer battles.
	jmp SetBackupItem

PickupAbility:
; At end of turn, pickup consumed opponent items if we don't have any
	; Don't do anything if we have an item already
	farcall GetUserItem
	ld a, [hl]
	and a
	ret nz

	; Wild opponents may not use this ability (prevent item duplication)
	ldh a, [hBattleTurn]
	and a
	jr z, .player
	ld a, [wBattleMode]
	dec a
	ret z

.player
	; Does the opponent have a consumed item?
	push hl
	call GetOpponentUsedItemAddr
	pop de
	ld a, [hl]
	and a
	ret z

	; Pick up the item
	ld [de], a

	; Kill the used item
	ld b, a
	xor a
	ld [hl], a
	ld a, b

	ld hl, PickedItemText
	call RegainItemByAbility

	; In wild battles, update backup items.
	ld a, [wBattleMode]
	dec a
	ret nz
	jmp SetBackupItem

RegainItemByAbility:
	; Update party struct if applicable
	push af
	push hl
	call BeginAndShowUserAbility
	pop hl
	pop af

	ld [wNamedObjectIndex], a
	push af
	push hl
	call GetItemName
	pop hl
	call StdBattleTextbox
	pop bc
	ldh a, [hBattleTurn]
	and a
	ld a, [wCurBattleMon]
	ld hl, wPartyMon1Item
	jr z, .got_item_addr
	ld a, [wCurOTMon]
	ld hl, wOTPartyMon1Item
.got_item_addr
	call GetPartyLocation
	ld [hl], b
	jmp EndAbility

GetCappedStats:
	; First, check how many stats aren't maxed out
	ld hl, wPlayerStatLevels
	ldh a, [hBattleTurn]
	and a
	jr z, .got_stat_levels
	ld hl, wEnemyStatLevels
.got_stat_levels
	lb bc, 0, 0 ; bitfield of nonmaxed stats, bitfield of nonminimized stats
	lb de, 1, 0 ; bit to OR into b/c, loop counter
.loop1
	ld a, [hl]
	cp 13
	jr z, .maxed
	ld a, b
	or d
	ld b, a
	ld a, [hl]
	dec a
	jr z, .minimized
.maxed
	ld a, c
	or d
	ld c, a
.minimized
	inc hl
	inc e
	sla d
	ld a, e
	cp 5
	jr c, .loop1
	ret

SelectRandomRaiseStat:
; Returns stat to raise in e.
; Intended for use after GetCappedStats.
; Automatically disallows the stat from SelectRandomLowerStat. If this is
; unwanted, just re-run GetCappedStats after performing the stat raise.
; Returns z if all stats are maxed.
	; If all stats are maxed (b=0), skip increasing stats
	ld a, b
	and a
	ret z

	ld h, b
	call SelectRandomStat

	; Disallow the stat to be lowered
	ld a, d
	cpl
	and c
	ld c, a
	or 1
	ret

SelectRandomLowerStat:
	; If all stats are minimized (c=0), skip decreasing stats
	ld a, c
	and a
	ret z

	ld h, c
	call SelectRandomStat

	ld a, d
	cpl
	and c
	ld c, a
	or 1
	ret

SelectRandomStat:
; Randomizes values until we get one matching a nonmaxed stat
.loop1
	ld a, 5 ; don't raise acc/eva, only 0-4 (atk/def/spe/sat/sdf)
	call BattleRandomRange
	lb de, 1, 0 ; e = counter
.loop2
	cp e
	jr z, .loop2_done
	sla d
	inc e
	jr .loop2
.loop2_done
	ld a, h
	and d
	jr z, .loop1
	ret

MoodyAbility:
; Moody raises one stat by 2 stages and lowers another (not the same one!) by 1.
; It will not try to raise a stat at +6 (or lower one at -6). This means that,
; should all stats be +6, Moody will not raise any stat, and vice versa.
	call BeginUserAbility

	call GetCappedStats
	call SelectRandomRaiseStat
	jr z, .raise_done
	push bc
	ld a, $10
	or e
	ld b, a
	farcall ForceRaiseStat
	pop bc
.raise_done
	call SelectRandomLowerStat
	jr z, .lower_done
	ld b, e
	farcall ForceLowerStat
.lower_done
	call EndAbility
	farcall CheckMirrorHerb
	farjp CheckStatHerbsAfterAbility

BadDreamsAbility:
; Inflict 1/8th of Max HP damage to sleeping foes.
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVar
	and SLP_MASK
	ret z

	call GetOpponentIgnorableAbility
	cp MAGIC_GUARD
	ret z

	call BeginAndShowUserAbility
	call SwitchTurn
	call GetEighthMaxHP
	farcall SubtractHPFromUser
	call SwitchTurn
	ld hl, IsTormentedText
	call StdBattleTextbox
	jmp EndAbility

ApplyDamageAbilities_AfterTypeMatchup:
	ld hl, OffensiveDamageAbilities_AfterTypeMatchup
	call UserIgnorableAbilityJumptable
	call GetOpponentIgnorableAbility
	ld hl, DefensiveDamageAbilities_AfterTypeMatchup
	jmp AbilityJumptable

OffensiveDamageAbilities_AfterTypeMatchup:
	dbw TINTED_LENS, TintedLensAbility
	dbw -1, -1

DefensiveDamageAbilities_AfterTypeMatchup:
	dbw SOLID_ROCK, EnemySolidRockAbility
	dbw FILTER, EnemyFilterAbility
	dbw -1, -1

ApplyDamageAbilities:
	ld hl, OffensiveDamageAbilities
	call UserIgnorableAbilityJumptable
	call GetOpponentIgnorableAbility
	ld hl, DefensiveDamageAbilities
	jmp AbilityJumptable

OffensiveDamageAbilities:
	dbw TECHNICIAN, TechnicianAbility
	dbw HUGE_POWER, HugePowerAbility
	dbw HUSTLE, HustleAbility
	dbw OVERGROW, OvergrowAbility
	dbw BLAZE, BlazeAbility
	dbw TORRENT, TorrentAbility
	dbw SWARM, SwarmAbility
	dbw RIVALRY, RivalryAbility
	dbw SHEER_FORCE, SheerForceAbility
	dbw ANALYTIC, AnalyticAbility
	dbw SOLAR_POWER, SolarPowerAbility
	dbw IRON_FIST, IronFistAbility
	dbw TOUGH_CLAWS, ToughClawsAbility
	dbw MEGA_LAUNCHER, MegaLauncherAbility
	dbw SAND_FORCE, SandForceAbility
	dbw RECKLESS, RecklessAbility
	dbw GUTS, GutsAbility
	dbw PIXILATE, PixilateAbility
	dbw GALVANIZE, GalvanizeAbility
	dbw GORILLA_TACTICS, GorillaTacticsAbility
	dbw STEELY_SPIRIT, SteelySpiritAbility
	dbw SHARPNESS, SharpnessAbility
	dbw -1, -1

DefensiveDamageAbilities:
	dbw MULTISCALE, EnemyMultiscaleAbility
	dbw MARVEL_SCALE, EnemyMarvelScaleAbility
	dbw THICK_FAT, EnemyThickFatAbility
	dbw DRY_SKIN, EnemyDrySkinAbility
	dbw FUR_COAT, EnemyFurCoatAbility
	dbw FLUFFY, EnemyFluffyAbility
	dbw -1, -1

TechnicianAbility:
	ld a, d
	cp 61
	ret nc
	ln a, 3, 2 ; x1.5
	jmp MultiplyAndDivide

HugePowerAbility:
; Doubles physical attack
	ln a, 2, 1 ; x2
	jmp ApplyPhysicalAttackDamageMod

HustleAbility:
; 150% physical attack, 80% accuracy (done elsewhere)
GorillaTacticsAbility:
; 150% physical attack, locks into one move (done elsewhere)
	ln a, 3, 2 ; x1.5
	jmp ApplyPhysicalAttackDamageMod

OvergrowAbility:
	ld b, GRASS
	jr PinchAbility
BlazeAbility:
	ld b, FIRE
	jr PinchAbility
TorrentAbility:
	ld b, WATER
	jr PinchAbility
SwarmAbility:
	ld b, BUG
PinchAbility:
; 150% damage if the user is in a pinch (1/3HP or less) for given type
	push bc
	call CheckPinch
	pop bc
	jr z, TypeDependentAbility
	ret

SteelySpiritAbility:
	ld b, STEEL
TypeDependentAbility:
; 150% damage if move type matches given type in b
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp b
	ret nz
	ln a, 3, 2 ; x1.5
	jmp MultiplyAndDivide

RivalryAbility:
; 100% damage if either mon is genderless, 125% if same gender, 75% if opposite
	farcall CheckOppositeGender
	ret c
	ln a, 5, 4 ; x1.25
	jr z, .apply_damage_mod
	ln a, 3, 4 ; x0.75
.apply_damage_mod
	jmp MultiplyAndDivide

SheerForceAbility:
; 130% damage if a secondary effect is suppressed
	farcall CheckSheerForceNegation
	ret nz
	ln a, 13, 10 ; x1.3
	jmp MultiplyAndDivide

AnalyticAbility:
; 130% damage if opponent went first
	farcall GetFutureSightUser
	ret nc
	ld a, [wEnemyGoesFirst] ; 0 = player goes first
	ld b, a
	ldh a, [hBattleTurn] ; 0 = player's turn
	xor b ; nz if opponent went first
	ret z
.future_sight
	ln a, 13, 10 ; x1.3
	jmp MultiplyAndDivide

TintedLensAbility:
; Doubles damage for not very effective moves (x0.5/x0.25)
	ld a, [wTypeModifier]
	cp EFFECTIVE
	ret nc
	ln a, 2, 1 ; x2
	jmp MultiplyAndDivide

SolarPowerAbility:
; 150% special attack in sun, take 1/8 damage at turn end in sun (done elsewhere)
	call GetWeatherAfterUserUmbrella
	cp WEATHER_SUN
	ret nz
	ln a, 3, 2 ; x1.5
	jmp ApplySpecialAttackDamageMod

ToughClawsAbility:
	call CheckContactMove
	ret c
	ln a, 13, 10 ; x1.3
	jmp MultiplyAndDivide

MegaLauncherAbility:
	ld hl, LauncherMoves
	ln b, 3, 2 ; x1.5
	jr MoveBoostAbility

INCLUDE "data/moves/bullet_moves.asm"
INCLUDE "data/moves/launcher_moves.asm"

IronFistAbility:
; 120% damage for punching moves
	ld hl, PunchingMoves
	ln b, 6, 5 ; x1.2
	jr MoveBoostAbility

IsPunchingMove:
; Returns z if the used move is a punching move, otherwise nz|nc.
	ld a, BATTLE_VARS_MOVE
	call GetBattleVar
	ld hl, PunchingMoves
	call IsInByteArray
	sbc a
	inc a
	ret

INCLUDE "data/moves/punching_moves.asm"

SharpnessAbility:
; 150% damage for slicing moves
	ld hl, SlicingMoves
	ln b, 3, 2 ; x1.5
	jr MoveBoostAbility

INCLUDE "data/moves/slicing_moves.asm"

MoveBoostAbility:
	ld a, BATTLE_VARS_MOVE
	call GetBattleVar
	push bc
	call IsInByteArray
	pop bc
	ret nc
	ld a, b
	jmp MultiplyAndDivide

SandForceAbility:
; 130% damage for Ground/Rock/Steel-type moves in a sandstorm, not hurt by Sandstorm
	call GetWeatherAfterUserUmbrella
	cp WEATHER_SANDSTORM
	ret nz
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp GROUND
	jr z, .ok
	cp ROCK
	jr z, .ok
	cp STEEL
	ret nz
.ok
	ln a, 13, 10 ; x1.3
	jmp MultiplyAndDivide

RecklessAbility:
; 120% damage for (Hi) Jump Kick and recoil moves except for Struggle
	ld a, BATTLE_VARS_MOVE
	call GetBattleVar
	inc a ; cp STRUGGLE
	ret z
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_RECOIL_HIT
	jr z, .ok
	cp EFFECT_JUMP_KICK
	ret nz
.ok
	ln a, 6, 5 ; x1.2
	jmp MultiplyAndDivide

GutsAbility:
; 150% physical attack if user is statused
	farcall GetFutureSightUser
	jr z, .not_external
	ld a, MON_STATUS
	call TrueUserPartyAttr
	jr .got_status
.not_external
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
.got_status
	and a
	ret z
	ln a, 3, 2 ; x1.5
	jmp ApplyPhysicalAttackDamageMod

PixilateAbility:
	ld b, FAIRY
	jr AteAbilities
GalvanizeAbility:
	ld b, ELECTRIC
AteAbilities:
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVarAddr
	ld a, [hl]
	and a ; cp NORMAL
	ret nz

	; change move type
	ld [hl], b

	; Note that fixing category for the Phys/Spec split option can't be done
	; here, because this is done after the game has already figured out whether
	; the move is physical or special.
	ln a, 6, 5 ; x1.2
	jmp MultiplyAndDivide

EnemyMultiscaleAbility:
; 50% damage if user is at full HP
	farcall CheckOpponentFullHP
	ret nz
	ln a, 1, 2 ; x0.5
	jmp MultiplyAndDivide

EnemyMarvelScaleAbility:
; 150% physical Defense if statused
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVar
	and a
	ret z
	ln a, 2, 3 ; 2/3 = 67%
	jmp ApplyPhysicalDefenseDamageMod

EnemySolidRockAbility:
EnemyFilterAbility:
; 75% damage for super effective moves
	ld a, [wTypeModifier]
	cp EFFECTIVE + 1
	ret c
	ln a, 3, 4 ; x0.75
	jmp MultiplyAndDivide

EnemyThickFatAbility:
; 50% damage for Fire and Ice-type moves
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp FIRE
	jr z, .ok
	cp ICE
	ret nz
.ok
	ln a, 1, 2 ; x0.5
	jmp MultiplyAndDivide

EnemyDrySkinAbility:
; 125% damage for Fire-type moves, heals 1/4 from Water, regenerates 1/8 at end of turn in
; rain, takes 1/8 damage at end of turn in sun. This only handles Fire damage bonus, other
; stuff is elsewhere
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp FIRE
	ret nz
	ln a, 5, 4 ; x1.25
	jmp MultiplyAndDivide

EnemyFurCoatAbility:
; Doubles physical Defense
	ln a, 1, 2 ; 1/2 = 50%
	jmp ApplyPhysicalDefenseDamageMod

EnemyFluffyAbility:
	; Weakness to Fire...
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	cp FIRE
	jr nz, .fire_done
	ln a, 2, 1 ; x2
	call MultiplyAndDivide

.fire_done
	; ...but resistant to contact (stacks with Fire weakness if applicable).
	call CheckContactMove
	ret c
	ln a, 1, 2 ; 1/2 = 50%
	jmp MultiplyAndDivide

HydrationAbility:
	call GetWeatherAfterUserUmbrella
	cp WEATHER_RAIN
	ret nz
	jr HealAllStatusAbility
ShedSkinAbility:
; Cure a non-volatile status 30% of the time
	ld a, 10
	call BattleRandomRange
	cp 3
	ret nc
	; fallthrough
NaturalCureAbility:
HealAllStatusAbility:
	ld a, ALL_STATUS
	jmp HealStatusAbility

AngerPointAbility:
	call BeginUserAbility
	ld b, $f0 | ATTACK
	ld a, STAT_SILENT | STAT_SKIPTEXT
	farcall _RaiseStat
	ld a, [wFailedMessage]
	and a
	jr nz, .done
	call ShowUserAbility
	ld hl, AngerPointMaximizedAttackText
	xor a
	farcall DoPrintStatChange
.done
	call EndAbility
	farjp CheckMirrorHerb

RunSwitchAbilities:
; abilities that activate when you switch out
	call GetTrueUserIgnorableAbility
	cp NATURAL_CURE
	jr z, NaturalCureAbility
	cp REGENERATOR
	ret nz
	; fallthrough
RegeneratorAbility:
	farcall CheckFullHP
	ret z
	call BeginAndShowUserAbility
	call GetThirdMaxHP
	farcall RestoreHP
	call EndAbility
	ldh a, [hBattleTurn]
	and a
	jmp z, UpdateBattleMonInParty
	jmp UpdateEnemyMonInParty

_GetOpponentAbility:
	ld a, BATTLE_VARS_ABILITY_OPP
	call GetBattleVar
	push bc
	push af
	ld b, a

	; If we're transformed, verify that it's allowed when transformed.
	ld a, BATTLE_VARS_SUBSTATUS2_OPP
	call GetBattleVar
	bit SUBSTATUS_TRANSFORMED, a
	jr z, .not_transformed
	ld a, b
	call _GetAbilityFlags
	and ABILFLAG_NO_TRANSFORM
	jr nz, .remove_ability

.not_transformed
	; Unless the ability is Neutralizing Gas, check if it's suppressed by it.
	ld a, b
	ld c, NEUTRALIZING_GAS
	cp c
	jr z, .not_suppressed

	ld a, BATTLE_VARS_ABILITY
	call GetBattleVar
	cp c
	jr nz, .not_suppressed

	; We know that the user has either Neutralizing Gas, or nothing.
	; Thus, this doesn't cause an infinite loop. The reason this check
	; exists at all is to verify that the Neutralizing Gas is active.
	call GetUserAbility
	cp c
	jr nz, .not_suppressed

	ld a, b
	call AbilityCanBeSuppressed
	jr nz, .not_suppressed
.remove_ability
	ld b, 0
.not_suppressed
	ld a, b
	pop bc
	pop bc
	ret

_GetOpponentIgnorableAbility::
	call GetOpponentAbility
	jr _GetIgnorableAbility
_GetTrueUserIgnorableAbility::
	call GetTrueUserAbility
	call StackCallOpponentTurn
_GetIgnorableAbility:
; Check if user's Mold Breaker ignores opponent's ability a.
; Returns the opponent's ability unless the other side is ignoring Abilities.
	push de
	push bc
	ld b, a
	ldh a, [hBattleTurn]
	and a
	ld a, [wMoveState]
	jr z, .got_movestate
	swap a
.got_movestate
	and MOVESTATE_IGNOREABIL
	jr z, .done

	ld a, b
	call _GetAbilityFlags
	and ABILFLAG_IGNORABLE
	jr z, .done
	ld b, 0
.done
	ld a, b
	pop bc
	pop de
	ret

_GetAbilityFlags:
; return flags for ability in a.
	push hl
	add LOW(AbilityFlags)
	ld l, a
	adc HIGH(AbilityFlags)
	sub l
	ld h, a
	ld a, [hl]
	pop hl
	ret

INCLUDE "data/abilities/flags.asm"

DisplayAbilitySwap:
	call BeginAndShowUserAbility
	call ShowOpponentAbility
	call GetTrueUserAbility
	call ShowEnemyAbilityReplacement
	call GetOpponentAbility
	call ShowAbilityReplacement
	ld hl, SwappedAbilitiesText
	call StdBattleTextbox
	; fallthrough

EndAbility:
	ld a, [wInAbility]
	and a
	ret z
	call DismissAbilityOverlays
	xor a
	ld [wInAbility], a
	ret

BeginAbility:
; Only sets ability mode, does not register any side's ability as pending.
	ld a, [wInAbility]
	and a
	ret nz
	push hl
	push de
	push bc
	call LoadTileMapToTempTileMap
	pop bc
	pop de
	pop hl
	ld a, 1
	ld [wInAbility], a
	ret

BeginOpponentAbility:
	call StackCallOpponentTurn
BeginUserAbility:
; Sets user's ability as pending.
	call BeginAbility ; possibly redundant, if already performed
	ldh a, [hBattleTurn]
	inc a
	add a
	assert (ABIL_PLAYER_PENDING == 1 && ABIL_ENEMY_PENDING == 2)

	push hl
	ld hl, wInAbility
	or [hl]
	ld [hl], a
	pop hl
	ret

BeginAndShowOpponentAbility:
	call StackCallOpponentTurn
BeginAndShowUserAbility:
	; no need to deal with pending flags if we're just going to instantly
	; unset them anyway by showing the ability, so run the "non-safe" versions
	; of the functions.
	call BeginAbility
	jr ShowUserAbility

ShowEnemyAbilityReplacement:
	call StackCallOpponentTurn
ShowAbilityReplacement:
	push hl
	push de
	push bc
	ld c, a
	ld a, BATTLE_VARS_ABILITY
	call GetBattleVar
	ld b, a
	call PerformAbilityReplacementGFX
	jmp PopBCDEHL

ShowOpponentAbility::
	call StackCallOpponentTurn
ShowUserAbility::
; Does slideout, pending or not. Prefer ShowPendingUserAbility when possible.
	push hl
	push de
	push bc

	; Only allow within ability mode, or we can't properly dismiss the gfx.
	ld hl, wInAbility
	ld a, [hl]
	and a
	jr z, .done
	ldh a, [hBattleTurn]
	inc a
	add a
	add a
	add a
	assert (ABIL_PLAYER_VISIBLE == 3 && ABIL_ENEMY_VISIBLE == 4)

	; Write the visibility flag, and check if it was already set.
	ld b, [hl]
	or [hl]
	ld [hl], a
	xor b ; zero if the visility flag didn't change, because it was already set.
	jr z, .done

	; Draw the graphics.
	ld a, BATTLE_VARS_ABILITY
	call GetBattleVar
	ld b, a
	call PerformAbilityGFX
.done
	jmp PopBCDEHL

ShowPendingOpponentAbility:
	call StackCallOpponentTurn
ShowPendingUserAbility:
; Displays an ability slideout if pending. Returns z if nothing was shown.
; To set an ability as pending, run Begin(User/Opponent)Ability
	; Check if we're in "ability mode"
	ld a, [wInAbility]
	and a
	ret z

	push hl
	ld h, a

	; Sets a to ABIL_PLAYER_PENDING for player, ABIL_ENEMY_PENDING for enemy.
	ldh a, [hBattleTurn]
	inc a
	add a

	; Check if the ability is pending. Requires the relevant bit set
	; within wInAbility.
	and h
	jr z, .pop_hl_ret

	; Unset the pending ability flag.
	xor h
	ld [wInAbility], a

	call ShowUserAbility
	or 1
.pop_hl_ret
	pop hl
	ret

RunPostBattleAbilities::
; Checks party for potentially finding items (Pickup) or curing status (Natural Cure)
	; Ensure that ability slideouts appear for the correct side for Pickup.
	call SetPlayerTurn
	ld a, [wPartyCount]
	jr .first_pass
.loop
	ld a, [wCurPartyMon]
.first_pass
	dec a
	cp $ff
	ret z

	ld [wCurPartyMon], a

	ld a, MON_SPECIES
	call GetPartyParamLocationAndValue
	ld c, a
	ld a, MON_IS_EGG
	call GetPartyParamLocationAndValue
	bit MON_IS_EGG_F, a
	jr nz, .loop
	assert MON_PERSONALITY == MON_IS_EGG - 1
	dec hl

	call GetAbility
	ld a, b
	cp NATURAL_CURE
	jr z, .natural_cure
	call .HoneyOrPickup
	jr .loop

.natural_cure
	; Heal status
	ld a, MON_STATUS
	call GetPartyParamLocationAndValue
	xor a
	ld [hl], a
	jr .loop

.HoneyOrPickup:
	ld a, b
	cp PICKUP
	jr z, .Pickup
	cp HONEY_GATHER
	ret nz

	; Honey Gather gives a (Level + 9 / 2) chance floored to nearest 5%.
	; 5% at 1-10, 10% at 11-20, etc up to 50% at 91-100.

	; Get a random value between 1-20.
	ld a, 20
	call BattleRandomRange
	inc a ; BattleRandomRange returns 0-19.
	ld c, a

	; Get battler level.
	ld a, MON_LEVEL
	call GetPartyParamLocationAndValue
	add 9

	; If level + 9 / random(1-20) is 10+, we passed the check.
	call SimpleDivide
	ld a, b
	cp 11
	ret c

	; We got honey.
	lb bc, HONEY_GATHER, SWEET_HONEY
	jr .GotItemAfterBattle

.Pickup:
	ld a, 10
	call BattleRandomRange
	and a
	ret nz

	ld a, MON_LEVEL
	call GetPartyParamLocationAndValue
	call GetRandomPickupItem
	ld c, a
	ld b, PICKUP ; ability to display slideout for
	; fallthrough
.GotItemAfterBattle:
	ld a, MON_ITEM
	call GetPartyParamLocationAndValue

	; Are we holding an item currently?
	farcall ReceiveBattleItem
	ret nc
	ld a, c
	push de
	push bc
	ld [wNamedObjectIndex], a
	call GetItemName
	ld hl, wStringBuffer1
	ld de, wStringBuffer2
	ld bc, ITEM_NAME_LENGTH
	rst CopyBytes
	pop bc
	pop de
	push de
	push bc
	call GetCurNickname
	ld hl, wStringBuffer1
	ld de, wBattleMonNickname
	ld bc, MON_NAME_LENGTH
	rst CopyBytes

	call BeginAbility

	; This retrieves the relevant ability in question in b.
	pop bc
	push bc
	call PerformAbilityGFX
	ld hl, BattleText_PickedUpItem
	call StdBattleTextbox
	pop bc
	pop de
	jmp EndAbility

GetRandomPickupItem::
	push de
	ld hl, BasePickupTable
	ld de, RarePickupTable
	ld b, a
	ld a, BANK(BasePickupTable) ; aka BANK(RarePickupTable)
	call GetScaledItemReward
	pop de
	ret

INCLUDE "data/items/pickup_items.asm"

GetScaledItemReward:
; Returns a scaled item reward from item tables in de (rare) and hl (base).
; The base table has 18 entries, the rare one 11.
; The rewards scale like pre-7gen (starting from Emerald) Pickup.
; a = bank of item tables
; b = level
; de = rare table
; hl = base table
	push de
	ld d, a
	ld a, b
	ld bc, 0
	dec a ; 1-10 → 0-9, etc
.loop
	sub 10
	jr c, .done
	inc bc
	jr .loop
.done

; Pickup selects from a table, giving better rewards scaling with level and randomness
	ld a, 100
	call RandomRange
	cp 2
	jr c, .rare
	cp 6
	call c, .inc_bc
	cp 10
	call c, .inc_bc
	cp 20
	call c, .inc_bc
	cp 30
	call c, .inc_bc
	cp 40
	call c, .inc_bc
	cp 50
	call c, .inc_bc
	cp 60
	call c, .inc_bc
	cp 70
	call c, .inc_bc
	ld a, d
	pop de
	jr .ok

.rare:
; 2% of Pickup results use a different table with generally better items
	call Random
	add a
	call c, .inc_bc
	ld a, d
	pop de
	ld h, d
	ld l, e
.ok:
	add hl, bc
	jmp GetFarByte

.inc_bc:
	inc bc
	ret

INCLUDE "engine/battle/ability_gfx.asm"
