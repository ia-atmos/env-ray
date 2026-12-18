# Doubts of the general review (2026-12-18)

The general review asked by atmos: (1) the migration to lang 0702ece5,
(2) PORTS.md section 0 over the whole project, (3) the idioms of
`make test-idioms`. Done start to end without asking the author; each doubt
was decided on the conservative side, and is written here: what, the
options, the choice, why. The author checks at the end.

## Open items of TODO.md

### #56: a desktop configuration of env-ray

- What: `env.cfg` links a raylib with no screen; ray-lessmilk asked for a
  configuration that plays in a window.
- Options: (a) a directory `desktop/` with its own `env.cfg`;
  (b) a switch in `env.cfg`; (c) wait.
- Choice: (c) wait. Nothing changed.
- Why: it needs the X11/GL development files, which this container does not
  have, so it cannot be built or tested here; and it is outside the review.

### #24: relax the exactness

- What: drop flags kept only to match the C frame by frame.
- Options: (a) relax more now, replacing the stored results; (b) keep every
  trace identical.
- Choice: (b). Every commit of the review keeps the traces identical. The
  two deliberate changes that no test sees are written in their labels
  docs (space_invaders: a shot asked with the 50 slots flying is dropped,
  not kept; it cannot happen).
- Why: the review asked for the suite identical after each commit.

### #37: pang, the speed of the second big ball

- What: the second big ball keeps the speed of the first, as in the C.
- Options: (a) reset it, with new stored runs; (b) keep it.
- Choice: (b) keep it.
- Why: it changes the random draws from frame 1, so every stored run would
  change; the author skipped the random relaxations (2026-11-20).

## PORTS section 0: what was rewritten

| game | before | after | doc |
|---|---|---|---|
| classic (all classics) | a phase variable | labels in `Frame`, `classic.phase()` | classic-labels.md |
| asteroids | `pub.on`, a polled module `fire` | `::alive::`/`::ghost::`, `:shoot` and `:fire` events | asteroids-labels.md |
| pang | `b.on`, a phase variable | `::alive::`/`::ghost::`, labels in `Play` and `Main` | pang-labels.md |
| space_invaders | a polled `g.fire`, `pub.shot == nil` | `:shoot`, `:fire`, `:step`, `::idle::`/`::flying::` | space_invaders-labels.md |
| tetris | the flag `active` | `watching :landed` | tetris-labels.md |
| screens (8 games) | the polled field `next`, `pub.done` | `emit @pub :next` (`:next.later`), `:finished`, `:jump` | screens-labels.md |
| drturtle, raylife | a variable for the trace | labels, `screen()` and `mode()` | (in the code) |

## PORTS section 0: what was kept, and why

- Flags of passive records, as the structs of the C: the launchers and
  buildings of missile_commander (`.on`), the players of gorilas
  (`.alive`), the enemies of drturtle (`.active`), the doors and monsters
  of skully_escape, the levels of just_do (`L.done`, traced, and kept from
  a visit to the next as the statics of the C). They have no task; making
  each a task is a rewrite of the game, not of its control.
- Flags read by a drawing to show a phase: cat_vs_roomba `objective` and
  `walking`, light_my_ritual `paused` and `stopped`, transmission
  `show_button`, `done`, `can_send` and `ready`, retro_maze_3d `moving`
  and `exiting`. The idiom is a `watching` that draws during the phase;
  but a trail of its own draws in another order than the one drawing of
  the C, over or under other things. Kept: proposal for the author.
- Values of the input or of the frame, as in the C: platformer `jump`
  (the button, latched, traced), pang `shot` (moved and tested in order
  with the balls in the frame logic), gold_fever `safe`.
- skully_escape `death`: the death asks the title of the room that is
  shown; the flag waits while the room is muted by a transition, which an
  event would lose. Kept.
- retro_maze_3d `screen`: the name that each screen returns, which the
  loop spawns next: a value, not a polled order.

## Language

- An `await` that starts inside a reaction is not woken by that reaction
  (space_invaders needs a mover that emits `:step`, for a shot to move in
  the frame it is fired). Not a bug: written for the record.
- `mute` does not stop the reaction that is running: the screens rely on
  it (screens-labels.md). Not in the manual, as far as I found; worth a
  sentence there.

## Idioms (`make test-idioms`, lang tst/idioms.sh)

MUST: one hit, fixed (platformer: `grounded` in the pattern). Now none.

SHOULD, by their signals:

| id | hits | choice |
|---|---|---|
| `predicate-parens` | 13 | fixed |
| `step-on-clock` | 79 | kept: the ports step by frame, as their C does, and the traces are per frame; a step on `:clock` would change every run |
| `function-by-name` | 3 | kept: `pressed`, `popup` and `speed_particle` take no argument, and the stage would pass `it` |
| `library-clamp-random` | 1 | kept: platformer's `sign` has a dead zone (`< 0.0001` is 0), which no library function has |

The SHOULD entries with no signal (review only) were read; none asked for
a change that the PORTS rewrite above did not already make, but for
`draw-spawn-first` and `end-par-branch`, which are the drawing flags kept
above (a proposal for the author).
