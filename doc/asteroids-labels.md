# asteroids: meteors and shots

General review of 2026-12-18 (PORTS.md section 0; rule 3A suspended).

Before: `Meteor` kept `pub.on` (alive or a faded ghost), read by the hits;
`Shot` kept `pub.shot = nil` while free; the ship left its request in a
module variable `fire`, which every free slot polled after each `:frame`.

After: the phases are labels; the request is an event at the game, and
a dispatcher in `Play` sends it to the first free slot.

## Transitions

| task | from | event | to |
|---|---|---|---|
| Meteor | `::alive::` | `:hit` | `::ghost::` (drawn faded until the game ends) |
| Shot | `::idle::` | `:fire, f` (from the dispatcher) | `::flying::` |
| Shot | `::flying::` | `:hit`, out of the screen, or 60 frames | `::idle::` |
| Play (dispatcher) | - | `:shoot, f` (from `Ship`, at the game) | `emit @s :fire, f` to the first `s ?? ::idle::` |

## Skeleton

```
task Meteor (game, m, r, color) {
    set pub.rock = m                ;; data: position and speed
    ::alive::
    par :any { ...move... } with { ...draw... } with { await :hit }
    ::ghost::
    loop on :draw { ... }
}
task Shot () {
    loop {
        ::idle::
        do { val _, f = await :fire ; set pub.shot = f }
        ::flying::
        watching :hit { loop n in (1, 61) { ... ; until out ; await :frame } }
    }
}
;; Play: spawn { loop { val _, f = await :shoot ; first s ?? ::idle:: => emit @s :fire, f } }
;; hits: s ?? ::flying::, m ?? ::alive::
```

The ship's event is `:shoot`, not `:fire`: an event at the game reaches
every task inside it, so a free `Shot` would take `:fire` from the ship
directly, all of them at once.
