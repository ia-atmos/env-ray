# space_invaders: shots

General review of 2026-12-18 (PORTS.md section 0; rule 3A suspended).

Before: the gun left its request in `g.fire`; every free `Shot` polled it
after each `:frame` (`await :frame -> filter \{ g.fire }`), and a free slot
was one with `pub.shot == nil`.

After: the request is an event at the game (`:shoot`); a dispatcher sends
it to the first slot at `::idle::`; a mover, spawned after the slots, steps
the slots at `::flying::` in their order, in every frame.

## Transitions

| task | from | event | to |
|---|---|---|---|
| Shot | `::idle::` | `:fire, f` (from the dispatcher) | `::flying::` |
| Shot | `::flying::` | `:step`: off the screen, or a hit | `::idle::` (and `:rearm` at the game) |
| Play (dispatcher) | - | `:shoot, f` (from the gun) | `emit @s :fire, f` to the first `s ?? ::idle::` |
| Play (mover) | - | `:frame` | `emit @s :step` to each `s ?? ::flying::`, in order |

## Skeleton

```
task Shot (g, game) {
    par {
        loop {
            ::idle::
            do { val _, f = await :fire ; set pub.shot = f }
            ::flying::
            loop { await :step ; ...move, hits... ; until done }
        }
    } with {
        loop on :draw { if pub ?? ::flying:: {...} }
    }
}
;; Play, in this order: ... the gun (emit @pub :shoot, f), the dispatcher,
;; the 50 slots, the mover (loop on :frame: each flying slot gets :step).
```

Why a mover and not `loop on :frame` in each slot: an await that starts
inside a reaction is not woken by that reaction, so a slot fired by the
gun in a frame would wait for the next one; the C moves it at once, in
the order of the slots.

A change that the tests do not see: with all 50 slots flying, a request
was kept until a slot was free; now it is dropped. A shot lives at most
115 frames and the gun fires every 4, so at most 29 slots fly at once.
