---
name: diagram
description: Use when the user wants a diagram on the Wirepane canvas, such as an architecture or system diagram of this codebase, a data flow, a request lifecycle, a user flow map, an integration fan-out, or a database schema overview.
argument-hint: "[what to diagram, e.g. how a request reaches the database]"
allowed-tools: Read, Glob, Grep, mcp__wirepane, mcp__plugin_wirepane_wirepane
---

Draw this diagram on the Wirepane canvas: $ARGUMENTS

Follow the Wirepane server's instructions and the `wirepane:best-practices` skill. This skill adds how to turn a codebase into a diagram that reads at a glance.

## 1. Get the facts from the code

When the diagram is about this project, read before drawing: entry points, packages or services, data stores, queues, external APIs (from imports, env variables, config, docker-compose, infrastructure files). Use the names the code uses. Don't guess at parts you didn't find; leave them out or mark them "assumed".

Then decide:
- **The one question the diagram answers** ("how does an upload get processed?"). It becomes the title.
- **Nodes:** at most about 12 per artboard. Group the rest into one box ("6 API routes"), or split into several artboards (overview, then one per subsystem).
- **Direction:** left to right for request flows and pipelines, top to bottom for layers and hierarchies.

## 2. Lay it out

- `create_artboard` sized to the content (desktop preset, or `height: "fit"`). A light neutral theme: `set_theme` with a quiet background, one accent for the path the diagram is about, and a clean font.
- Lanes or layers as frames (`direction="row"` for columns, `justify="between"`), or `columns="N"`. Use `x`/`y` only when the shape doesn't fit rows and columns.
- Each node is a `<card id="…">` with:
  - an icon: `logo:postgresql`, `logo:redis`, `logo:aws-s3`, `logo:stripe`, or a Lucide icon like `server`, `database`, `globe`, `cpu`. Get them all with one `search_icons` call.
  - its name, and one muted line saying what it does or which file holds it.
- Group related nodes in a `card fill="muted"` with a small label ("Worker pool", "Third-party").
- Lines: `<connector from="a" to="b" arrow />`. `label` for what moves ("JSON over HTTP", "job id"), `dashed` for async or optional paths, `curve` for fan-outs, `color` = the accent for the highlighted path. Write connectors after the nodes they join, in a later `write_markup` to the artboard.
- An annotation that points at a node without joining two of them ("slow path", "added in v2"): a small muted `<text>` plus a `<shape kind="arrow">` placed with `x`/`y`. A status dot on a node (healthy, degraded): `<shape kind="ellipse" width="8" height="8" fill="green">`. Only when `get_basic_info`'s `components` lists `shape`.
- A legend card when you use more than one line style.

## 3. Variants

- **Sequence or lifecycle:** a horizontal `<timeline>` of steps, or numbered cards left to right with arrow connectors.
- **Schema overview:** one card per table with a `<list>` of fields (`meta` = type), connectors for foreign keys labelled with the column.
- **User flow map:** small cards per screen with connectors labelled with the action. For a clickable version, use `wirepane:flow` instead.

## 4. Check and finish

`get_screenshot` of the whole artboard (connectors appear in artboard screenshots, not in screenshots of a single node). Check that no line crosses a card, labels are readable, and the highlighted path stands out. `focus_view`, `finish_working`. Reply with the question the diagram answers and anything you marked as assumed.
