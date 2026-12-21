# Findings in the compiler

What the port found in `ia-atmos/lang` (formerly `fsantanna/ceu-atmos`), reported here instead of being
worked around in silence. The compiler is maintained by its own session.

| # | Found in | Finding | What the port does |
|---|----------|---------|--------------------|
| 1 | snake | `val v = await t`, with `t` a task in a variable, followed by a statement on the next line, does not parse: `invalid await : unexpected expression`, near the next statement. | By design (as the reference Atmos): the bare form takes a tag, a clock, a table, or a call that spawns; a value goes in `await(t)`. The error now points at the expression. Whether to accept `await t` is with the author. Fixed: on lang d0fe0ac `val v = await t` parses, with a statement after it; the ports write `await t` (2026-11-26). |
| 2 | setup | The compiler keeps the path where it was built (`ATMOS_HOME`); if the checkout moves, it no longer finds `atmos.h`. | Fixed in `ceu-atmos`: it looks for the runtime in its own directory first. The compiler reads no environment variable now (lang a4c48e5). |

Seen and expected, as the manual says, listed for whoever writes a port:

- A `spawn` inside an `if` dies with the `if` block: the test goes inside
  the spawned task.
- A native literal with a single backquote is one line: longer C goes to
  the `:prelude`.
- `on`, `catch` and `test` are keywords, so they cannot be variables;
  `next` is a function of the language, so it cannot be redefined.
- `??` is the equivalence ("is"), not a default for nil.
- `watching E until c { B }` checks `c` before `B` runs in the same event
  (the watcher comes first): a body that changes what `c` reads ends one
  frame late. Put the `until` after the change, inside the body.
- A plain `par` never rejoins, even when a branch ends: a task whose life
  is one branch needs `par :any`.
- A `func` inside a task must be `val func`; the parameters of a task are
  constants (copy them to a `var` to move).
- A table literal cannot be indexed (`[1, 2][i]` does not parse): it goes in
  a constant first.
- `await` takes a call that spawns; to await a task computed by an
  expression, spawn it first (`pin s = spawn (f(x))()`), then `await s`.
- The rules of `pin` (the compiler of `tools/setup.sh`, rules of
  2026-11-17): a `pin` owns its value, and a `pin var` may be assigned anew
  (the old value goes with its last reference); `val` and `var` hold a value
  that nobody owns, which is adopted by whoever pins it. A pinned value never
  leaves its block: what a function builds and gives back is a `val`
  (`val out = [] ... out`), not a `pin`. A pinned value cannot be referenced
  from an outer block: the trace of a screen is a string that the screen
  writes as it draws. The ports keep `pin` for textures, sounds, tasks and
  pools, and for the records of a game (`pin var player`).
- `%` is the remainder of C (`fmod`, with the sign of the dividend), not
  the modulo of Lua; `//` floors.
- A local declared in a task hides a parameter of the same name for the
  rest of the body, silently (a hook `letters` of `Logo`, then its count
  `var letters`, gave "expected function : got number").

To watch, as the plan asks: the cost of a native call per shape drawn, the
cost of small records passed to C, an environment that ticks in frames as
well as in time, and what `lib/sdl.atm` and `env.atm` have in common.
