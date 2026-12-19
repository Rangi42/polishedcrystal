SimpleMultiply::
; Return a * c.
	and a
	ret z

	push bc
	ld b, a
	xor a
.loop
	add c
	dec b
	jr nz, .loop
	pop bc
	ret

SimpleDivide::
; Divide a by c. Return quotient b and remainder a.
	inc c
	dec c
	jr z, .div0
	ld b, 0
.loop
	inc b
	sub c
	jr nc, .loop
	dec b
	add c
	ret
.div0
	ld a, ERR_DIV_ZERO
	jmp Crash

MultiplyAndDivide::
; a = $xy: multiply multiplicands by x, then divide by y
; Used for damage modifiers, catch rate modifiers, etc.
	push bc
	push af
	and $f0
	swap a
	ld b, a
	pop af
	and $f
	ld c, a
	call MultiplyAndDivideBC
	pop bc
	ret

MultiplyAndDivideBC::
; Multiply by b, then divide by c.
	ld a, BANK(Multiply)
	call StackCallInBankA
.Function:
	ld hl, hMultiplier
	ld b, [hl]
	call Multiply ; far-ok
	ld c, [hl]
	ld b, 4
	jmp Divide ; far-ok
