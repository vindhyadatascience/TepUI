# Speed

How long TepUI's core takes for a change on a screen with a thousand rows, and on one with views deep in others: from the event
until the widgets that change are known. The host's own work (layout and drawing) isn't in it. The median of 40 changes is printed.

```bash
swift run -c release -Xswiftc -enable-testing --package-path Tools/speed
```

Times differ between machines, and between a busy and an idle one. To compare two versions, run both one after the other on the
same machine. What doesn't differ is how many views are made again and how many widgets change: `WorkPerChangeTests` checks those.

CI runs `speed --check`, which compares within one run: a change with opening the same screen, and that with a fixed piece of
work that has nothing to do with TepUI. These shares are nearly the same on every machine. It fails if one is about twice what it
was when the limits were set (`main.swift`).

## Beside plain GTK

On Linux the harness has the same two screens in TepUI and in GTK alone, and prints how long the processor works on a change until
it is drawn, in milliseconds:

```bash
swift build -c release --product GTK4Harness
GSK_RENDERER=cairo xvfb-run -a .build/release/GTK4Harness --scenario speed
```

"Only draw" is the part that is the same whatever changes: the window is drawn three times each time.
