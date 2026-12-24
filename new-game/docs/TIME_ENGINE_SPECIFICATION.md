# GOOD & EVIL — Time Engine Specification

**Status:** Proposed tuning baseline; implementation and playtest acceptance pending.  
**Project:** Clean Godot project under `new-game/`  
**Owner:** Time Engine; coordinated by World Orchestrator.

## 1. Proposed default clock rate

Adopt **4 real-world hours per 24-hour in-game day** as the initial simulation baseline.

| Real elapsed time | In-game elapsed time |
|---:|---:|
| 1 minute | 6 in-game minutes |
| 10 minutes | 1 in-game hour |
| 1 hour | 6 in-game hours |
| 4 hours | 24 in-game hours (one full game day) |

This is equivalent to a 6× world-clock rate. The 5-real-hour alternative is 4.8× (one in-game hour per 12.5 real minutes). Four hours is the recommended starting point because it gives a full daily cycle a practical cadence while leaving enough time for routines, shops, work, missions and weather to matter. The final rate must be playtested; it is not to be hard-coded into gameplay scripts.

## 2. Clock ownership and configuration

The Time Engine is the sole authority for:
- world timestamp, day count and calendar;
- time scale and controlled time advancement;
- sunrise/sunset and day/night phase queries;
- seasonal/calendar progression;
- scheduled time-boundary notifications;
- offline elapsed-time reconciliation policy.

The World Orchestrator coordinates simulation steps and region lifecycle but does not own the clock. Environment consumes time and weather inputs; Event coordinates occurrences and consequences; NPC Behaviour consumes time queries to evaluate schedules.

Store the default scale in versioned world configuration. Provide a deterministic test clock and scoped time-scale overrides for story sequences. Temporary overrides must have explicit ownership, duration and guaranteed restoration.

## 3. Active play and offline progression

Use a hybrid model:
- Active gameplay: advance at the configured world rate.
- Pause/menu: apply an explicit policy; do not let accidental background frame processing advance simulation.
- App closed/backgrounded: record a trusted last-simulation timestamp and reconcile elapsed time on return.
- Offline catch-up: bounded, deterministic and budgeted. Simulate critical scheduled outcomes and aggregate distant populations rather than replaying every frame or every second.
- Long absence: clamp or aggregate progression according to documented limits; never permit runaway reproduction, infinite resource accumulation or unbounded event queues.
- Clock correction: handle device clock changes defensively; never trust a negative or absurd elapsed interval as ordinary game time.

The first implementation must define the policy for story-critical events, household needs, shop schedules, weather transitions and population changes while the player is away.

## 4. World-day phases

Use solar phase data rather than assuming every location has identical sunrise and sunset. Location and season profiles may adjust sunrise, sunset and twilight. The initial day model should support dawn, morning, midday, afternoon, dusk, evening, night and pre-dawn as queryable phases.

Time Engine publishes authoritative phase transitions. Environment owns the visual sky/lighting response. Audio owns ambience transitions. NPC Behaviour owns schedule changes. No subsystem should run a competing private clock.

## 5. Event and environment integration

Time Engine publishes typed time-boundary notifications. Environment owns weather state and transitions. Event Engine coordinates events such as rain and storms, including location, intensity, duration, priority and cancellation. Behaviour evaluates shelter, clothing and equipment; Character/Animation or Species presentation executes the appropriate response. Lightning/thunder must be weather-state driven and appropriately separated between visual flash and audio timing.

Rain response is not a single hard-coded pedestrian animation. It is a capability- and context-based decision: umbrella ownership, nearby shelter, current task, mobility and safety conditions affect the response.

## 6. Required tests

1. 10 real minutes advances exactly 1 in-game hour at the default rate.
2. 4 real hours advances exactly one in-game day, including date rollover.
3. Pause/background policies do not double-advance time.
4. Offline catch-up is bounded and deterministic for the same saved state and elapsed interval.
5. Device clock rollback/large jumps are handled safely.
6. Sunrise, sunset, twilight and season queries are deterministic for a given location/date.
7. Environment responds to time phase without owning or mutating the clock.
8. Rain/storm event lifecycle coordinates environment, behaviour, animation/audio reactions without duplicate event execution.
9. Temporary story time-scale overrides restore the prior configured rate on success, cancellation and error.
10. Save/load restores the authoritative timestamp and configuration version without replaying already-committed events.

## 7. Acceptance boundary

The 4-hour day is a proposed default until playtesting confirms that the pacing works for actual missions and routines. Architecture must support tuning without rewriting engine logic. No engine is considered complete from this specification alone.


## Runtime integration addendum (2026-12-23)
- EnvironmentState listens to `TimeEngine.phase_changed`; it does not compute or own time.
- WorldEvents schedules against `TimeEngine.world_time_seconds` and processes due events from `time_advanced`.
- Validated weather-change events update EnvironmentState weather state and presentation-facing lighting/visibility/wetness values. Rendering/audio/NPC consumers remain to be wired.

## Persisted clock and offline reconciliation implementation — 2026-12-23
- `TimeEngine` now restores a validated world-clock snapshot from `SaveService` during startup and saves the current world time plus a Unix-time checkpoint when the application pauses or receives a close request.
- Offline elapsed time is clamped to the smaller of the four-real-hour policy and the real-time interval equivalent of one in-game day at the active clock scale. A backwards system clock contributes zero elapsed time; invalid/non-finite snapshots are rejected.
- `SaveService` atomically stores and validates the `world_clock` section and treats a valid world-clock-only save as recoverable, so first-run players do not need a character or mission save before clock persistence works.
- `restore_from_snapshot` is deterministic and testable with explicit saved/current timestamps. Clean validation run `51205052995` passed the Time Engine and local-save regression steps, including one-day catch-up, disabled offline progression, backwards-clock handling, world-clock-only persistence and invalid-write rejection.
- Remaining acceptance: physical Android pause/resume and process-kill behaviour, player preference UI for time policy and full Android process-kill/real-device persistence still require device/runtime validation.

## NPC and population offline reconciliation — verified 2026-12-23
- TimeEngine remains the single authoritative world-time source. NPC needs restore by applying the elapsed world-time interval since their saved checkpoint through `NPCBehaviourEngine.advance_need_state`.
- Population member records carry their own last-updated world-time checkpoint; offline age and reproduction cooldown reconciliation is applied once when an unloaded/restored actor re-registers. This avoids double-applying elapsed time after region streaming.
- The offline clock's existing bounded catch-up ceiling remains authoritative. NPC and population systems consume the resulting world-time delta; neither invents a separate offline clock.
- Population snapshots autosave every 60 real seconds while dirty and on application pause/close. Clean validation run `51209855625` passed NPC offline need decay, population record persistence, actor unload/reactivation, pending birth replay and periodic autosave tests. Android process-kill and real-device persistence remain unaccepted.
