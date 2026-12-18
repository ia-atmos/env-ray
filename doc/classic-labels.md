# classic.atm: the frame of the classics

Written in the general review of 2026-12-18 (PORTS.md section 0; rule 3A
suspended: the author reads this at the end).

Before: a module variable `state` (`:play`, `:pause`, `:over`), set at each
change and read by the traces through `classic.phase()`.

After: the phase is where `Frame` is; `phase()` reads its labels.

## Transitions

| from | event | to |
|---|---|---|
| `::play::` (`::running::`) | `:key.dn [char='p']` | `::pause::` |
| `::pause::` | `:key.dn [char='p']` | `::running::` |
| `::play::` | the game ends (`await play`) | `::over::` |
| `::over::` | `:key.dn [key=:Enter]`, then one frame | `::play::` |

## Skeleton

```
task Frame (Play) {
    loop {
        ::play::
        do {
            pin play = spawn Play()
            par :any {
                await play
            } with {
                loop {
                    ::running::
                    await :key.dn [char='p']
                    mute <!:draw> play(true)
                    ::pause::
                    watching :key.dn [char='p'] { ... }
                    mute play(false)
                }
            }
        }
        ::over::
        watching :key.dn [key=:Enter] { ... }
        await :frame
    }
}
;; phase(): game ?? ::pause:: => :pause, game ?? ::over:: => :over, else :play
```

`Classic` spawns `Frame`, pins it, and hands it to `phase()` with
`set :out` (a module variable may hold a task only once it is pinned).
