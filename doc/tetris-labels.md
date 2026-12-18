# tetris: the fall of a piece

General review of 2026-12-18 (PORTS.md section 0; rule 3A suspended).

Before: `fall()` cleared a module flag `active` (the `pieceActive` of the
C) when the piece landed; the loop of `Play` read it after each `emit :fall`
(`while active`).

After: `fall()` returns whether the piece landed; the gravity emits
`:landed` at the game, and the fall is a `watching :landed`.

## Transitions

| from | event | to |
|---|---|---|
| a new piece | full lines, if any | they blink 33 frames, and go |
| falling (`watching :landed`) | `:landed` (gravity, in a frame of `:fall`) | a new piece, in the next frame |
| any | `over()` | the game ends |

## Skeleton

```
loop {
    await :frame
    val full = completion() ; create() ; set fast = 0
    until over()
    if full { ...blink... }
    watching :landed {
        loop { await :frame ; set fast += 1 ; emit :fall ; until over() }
    }
    until over()
}
;; gravity: loop { ...30 frames or DOWN... ; if fall() { emit @pub :landed } }
```

`:landed` comes inside `emit :fall`; the sides and the turn still take
that `:fall` (with no piece, they do nothing), and the watching ends after
it, as the flag ended the loop after it before.
