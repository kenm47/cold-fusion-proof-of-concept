# Cold Fusion Proof of Concept

A fully playable **Towers of Hanoi** game written in **ColdFusion (CFML)**.

This is a proof of concept demonstrating a complete, interactive browser game implemented
entirely in CFML — server-side game state, move validation, win detection, and a rendered
UI — running on the open-source [Lucee](https://www.lucee.org/) ColdFusion engine.

![Towers of Hanoi](https://upload.wikimedia.org/wikipedia/commons/thumb/0/07/Tower_of_Hanoi.jpeg/320px-Tower_of_Hanoi.jpeg)

## What's inside

| File | Purpose |
|------|---------|
| `index.cfm` | The entire game: peg state, move logic, validation, win detection, and the rendered HTML/CSS board. |
| `Application.cfc` | Enables ColdFusion session management so game state persists across requests. |

## How to play

- **Click a peg** to pick up its top disk (the rod glows blue and the disk lifts).
- **Click another peg** to drop it. Click the *same* peg again to cancel the pickup.
- A larger disk can **never** be placed on a smaller one — illegal moves are rejected with a message.
- **Goal:** move the entire stack from peg **A** to peg **C**.

The toolbar shows your **move count** versus the theoretical **minimum** (2ⁿ − 1 moves) and
celebrates when you solve the puzzle. You can **Restart** at any time or choose between
**3 and 8 disks**.

## How it works

State for the three pegs lives in the ColdFusion `session` scope. Each peg is an array
where index `1` is the bottom (largest) disk. Clicks are handled via query-string actions
(`?action=select&peg=A`), the move is validated and applied server-side, and the page
redirects back to itself (post-redirect-get) before re-rendering the board.

## Running it

ColdFusion requires a CFML engine. The simplest way to run this is the official
[Lucee](https://hub.docker.com/r/lucee/lucee) Docker image, with this directory mounted
as the webroot:

```bash
docker run -d --name hanoi -p 8888:8888 -v "$PWD":/var/www lucee/lucee:5.4
```

Then open <http://localhost:8888/index.cfm> in your browser.

Edits to `index.cfm` take effect on the next page refresh — no rebuild needed.

### Managing the container

```bash
docker stop hanoi      # stop the server
docker start hanoi     # start it again
docker rm -f hanoi     # remove the container
```

> **Note:** If you don't have Docker Desktop on macOS, [`colima`](https://github.com/abiosoft/colima)
> provides a Docker-compatible runtime: `brew install colima && colima start`.

## License

MIT
