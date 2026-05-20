; Telemetry emission core (HOME bank).
;
; This file holds only the routines that need to be callable from any bank
; cheaply via a plain `call`. All per-event wrappers live in
; engine/telemetry/wrappers.asm (in a separate ROMX bank) and are reached
; from hook sites with `farcall`.
;
; Transport: each byte is written to rSB and an internal-clock transfer is
; kicked by writing SC_START | SC_INTERNAL to rSC. PyBoy 2.x's stub serial
; implementation does NOT capture rSB writes (it pins SB to 0xFF) and does
; not properly clear SC bit 7 after transfer completion. So the harness side
; hooks the entry of EmitEventByte and reads register A directly — that is
; the authoritative capture point. The rSB/rSC writes are retained because:
;   1. They are the standard serial-port idiom for telemetry on Game Boy.
;   2. They make the patch (vs. upstream pret) easy to read.
;   3. On real hardware (link-cable peer or accurate emulator), they produce
;      actual serial output.
; We deliberately omit a busy-wait on SC_START — PyBoy never clears it.
;
; Convention: every entry point preserves every CPU register and the flags.

IF DEF(LLM_TELEMETRY)

SECTION "Telemetry", ROM0

; ---------------------------------------------------------------------------
; EmitEventByte — send one byte over the serial port.
;   in:  A = byte to send
;   out: A preserved, all other registers preserved, flags preserved.
; ---------------------------------------------------------------------------
EmitEventByte::
	ldh [rSB], a
	push af
	ld a, SC_START | SC_INTERNAL
	ldh [rSC], a
	pop af
	ret

; ---------------------------------------------------------------------------
; EmitEvent — generic fixed-length event emit. Called from per-event wrappers.
;   in:  A = event ID
;        HL = pointer to payload bytes (ignored if B = 0)
;        B = payload length (0..255). 0 means "just the ID, no payload."
;   out: All registers preserved, flags preserved.
; ---------------------------------------------------------------------------
EmitEvent::
	push hl
	push de
	push bc
	push af

	call EmitEventByte        ; emit event ID (A holds it on entry)

	ld a, b
	or a
	jr z, .done

.loop
	ld a, [hli]
	call EmitEventByte
	dec b
	jr nz, .loop

.done
	pop af
	pop bc
	pop de
	pop hl
	ret

; ---------------------------------------------------------------------------
; EmitEvent_TextDisplay — text_display wrapper. Lives in HOME so PlaceString
; can reach it via a plain `call` while DE still points into the caller's
; ROM-bank-mapped string buffer (farcall would swap that out from under us).
;
;   in:  DE = source text pointer (string, '@'-terminated)
;   out: All registers preserved, flags preserved.
; ---------------------------------------------------------------------------
EmitEvent_TextDisplay::
	push hl
	push de
	push bc
	push af

	ld a, EVENT_TEXT_DISPLAY
	call EmitEventByte

	ld b, $ff                 ; safety bound — 255 bytes max
.tdloop
	ld a, [de]
	call EmitEventByte
	cp '@'                    ; charmap '@' == $50 (string terminator)
	jr z, .tddone
	inc de
	dec b
	jr nz, .tdloop
.tddone
	pop af
	pop bc
	pop de
	pop hl
	ret

ENDC
