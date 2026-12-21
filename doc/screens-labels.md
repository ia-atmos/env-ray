# screens: the order of the next screen

General review of 2026-12-18 (PORTS.md section 0; rule 3A suspended).

Before: a screen set its field `next` (`set pub.next = :title`), and
`Screens` polled it after each `:frame` (`await :frame -> filter
\{ s.next }`); the logo screens, the rooms of skully_escape and the own
loops of koala_seasons and just_do (`pub.done`) did the same.

After: the order is an event at the place of the screen:
`emit @pub :next, :title`, awaited as `await @s :next`. just_do emits
`:finished`, and its keys 0 to 9 emit `:jump`.

## Transitions (Screens)

| from | event | to |
|---|---|---|
| a screen | `@s :next, name` (in `:frame`) | the fade over it, at once |
| a screen | `@s :next.later, name` (in `:draw`, or a key) | the fade, from the next `:frame` |
| a screen | `@s :next, [to=, now=true]` | the next screen, with no fade |
| the fade | alpha at the end | the next screen, under the fade back |

## Skeleton

```
task Screens (screens, first, fade) {
    loop {
        pin s = spawn (screens[name])()
        if fresh { ...fade back over s, muted... }
        val e, nxt = await @s :next
        if e ?? :next.later { await :frame }
        if nxt ?? :table { ...at once... } else { ...fade over s, muted... }
    }
}
```

## The timing kept

The poll saw `next` at the end of the `:frame` that set it. The event
comes in the middle of that reaction instead; that is the same, since a
`mute` does not stop the reaction that is running, as long as the screen
does what it does before `:next` (koala_seasons draws the next season,
and repair plays its sound, before the event now). An order from `:draw`
(the C finishes some screens in its drawing: repair, light_my_ritual) or
from a key (which comes before `:frame`) was seen at the next `:frame`:
`:next.later` keeps that.
