# Hardware Justification Draft

CabinTogether-CabinValidator needs physical local validation hardware because
the project is about local-first developer workflows. Cloud compute can show
that workloads are real, but it cannot replace native local validation for
privacy boundaries, offline behavior, Apple Silicon/macOS runtime behavior,
memory pressure, local build and test loops, or hardware-aware recommendations.

## Verified Local Baseline

The current verified local development baseline is a 16 GB Apple M4 MacBook
Pro. That machine is useful for proving the project exists and running small
public tests, but it constrains sustained native build, test, rendering,
validation, and profiling workflows.

## Why Physical Hardware Matters

Physical local hardware is needed to validate:

- repeated Swift build and test cycles without hosted execution;
- local workspace and privacy-boundary behavior;
- no-model and offline fallback behavior;
- hardware-aware runtime guidance for developers with constrained machines;
- memory-pressure and sustained-load behavior on real local systems;
- native macOS and Apple Silicon behavior that cloud GPUs do not represent;
- edge-AI or workstation-specific behavior where the hardware is the test
  surface.

## Acceptable Support

Useful support includes:

- high-memory Apple Silicon workstation access;
- physical workstation, GPU workstation, or edge-AI evaluation hardware;
- demo, refurbished, open-box, or long-term loaner units;
- restricted grant funds that can only buy project validation hardware;
- sponsor-paid quotes or supervised project equipment;
- smaller developer kits when they match a specific local validation plan.

## Boundaries

The hardware request should not be framed as personal reimbursement. It should
be framed as bounded project validation capacity tied to public outputs:
documentation, build/test evidence, benchmark notes, privacy limitations,
hardware-aware guidance, progress reports, and sponsor credit where permitted.

Do not claim unsupported hardware usage, exact current power draw, public
users, institutional ownership, or a guaranteed funding outcome unless fresh
evidence makes those claims true.
