# pang: balls and phases

General review of 2026-12-18 (PORTS.md section 0; rule 3A suspended).

Before: `Ball` kept `b.on` (alive or a faded ghost), read by the logic;
a module variable `phase` (`:play`, `:pause`, `:won`, `:over`) was set
beside each await, for the trace only.

After: both are labels; the trace computes the phase with `phase()`.

## Transitions

| task | from | event | to |
|---|---|---|---|
| Ball | `::alive::` | `:hit` | `::ghost::` (drawn faded until the game ends) |
| Play | `::running::` | `p` | `::pause::` (logic muted) |
| Play | `::pause::` | `p` | `::running::` |
| Play | (logic) | 14 balls gone | `::won::` ("YOU WIN!" until ENTER) |
| Main | `::play::` | Play ends with `:over` | `::over::` (until ENTER, then one frame) |
| Main | `::play::` | Play ends with `:won` | `::again::` (one frame) |
| Main | `::over::`, `::again::` | next frame | `::play::` |

`phase()`: `main ?? ::over::` is `:over`; `main ?? ::again::` or
`current ?? ::won::` is `:won`; `current ?? ::pause::` is `:pause`; else
`:play`. `::again::` keeps the trace of the frame of ENTER after a victory
as `:won`, as before: the game has ended, and its labels with it.

## Skeleton

```
task Ball (...) {
    ::alive::
    par :any { loop on :move {...} } with { loop on :draw {...} } with { await :hit }
    ::ghost::
    loop on :draw { ...faded... }
}
task Play () {
    ...
    val r = par :any {
        await logic
    } with {
        loop { ::running:: await p ; mute logic ; ::pause:: watching p {...} ; unmute }
    }
    if r == :won { ::won:: watching ENTER {...} }
    r
}
task Main () {
    loop {
        ::play::
        val r = do { pin play = spawn Play() ; set :out current = play ; await play }
        if r == :over { ::over:: watching ENTER {...} ; await :frame }
        else          { ::again:: await :frame }
    }
}
```

The shot stays a value (`shot`, `nil` while none is out): it is data of
the frame logic, moved and tested in order with the balls, not a phase of
a task (see doc/doubts.md).
