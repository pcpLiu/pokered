# engine/telemetry — Pokemon Red instrumentation

This directory is the only **new** code in the fork. Everything outside it that
differs from upstream pret is a one-line `call EmitEvent_*` insertion guarded
by `IF DEF(LLM_TELEMETRY)`.

## Files

- `event_ids.asm` — 1-byte constants for every event. 1:1 with `harness/events.yaml`.
- `emit.asm` — `EmitEventByte`, `EmitEvent`, and per-event wrappers (`EmitEvent_TextDisplay`, …).
- `CHECKLIST.md` — implementation status per event (created in Task 03).

## Build

From the fork root:

```
make                  # vanilla — byte-identical to upstream pret
make LLM_TELEMETRY=1  # instrumented — telemetry-emitting ROM
```

Verify byte-identity of the vanilla build:

```
make compare          # checks roms.sha1
```

## Where hooks live

The only file outside `engine/telemetry/` modified in Task 02 is `home/text.asm`,
which gains exactly these three lines at the top of `PlaceString`:

```asm
IF DEF(LLM_TELEMETRY)
    call EmitEvent_TextDisplay
ENDC
```

`includes.asm` gains one `INCLUDE` for `event_ids.asm` (defines constants
globally; no bytes emitted when the flag is off).

`home.asm` gains one `INCLUDE` for `emit.asm` (declares its own `SECTION
"Telemetry", ROM0`; no bytes emitted when the flag is off).

`Makefile` gains a 3-line `ifeq` block that adds `-D LLM_TELEMETRY` to the
rgbasm flags when invoked with `LLM_TELEMETRY=1`.

That's the whole patch surface for scaffolding. Subsequent events (Task 03) add
more `call EmitEvent_*` lines following the same pattern.

## Verifying telemetry in PyBoy

```python
from pyboy import PyBoy
pb = PyBoy("pokered.gbc", window_type="null")
captured = []
pb.set_serial_target(captured.append)  # logs every byte from rSB
# advance frames into a dialog; observe captured starts with $01 then string bytes ending in $50
```

(The exact serial-capture API depends on the PyBoy version — see PyBoy docs.)
