# How it looks and feels

Tyto should be comfortable to look at all day: warm, quiet, and out of the way of what you read. When this page and the code disagree, one of them is a mistake.

## The window

```mermaid
block-beta
  columns 5
  bar["Titlebar: sidebars, new chat"]:5
  left["Left sidebar<br>chats, settled,<br>settings"] main["Main area<br>the chat, and the box to write in"]:3 right["Right sidebar<br>empty for now"]
```

- **The main area keeps its room.** It never gets narrower than 320 points. The sidebars give way first, the right one before the left.
- **Text has a measure.** A chat is at most 720 points wide, in the middle, however large the window is.
- **An empty chat** has its box in the upper part of the window. It moves to the bottom with the first message.
- **A sidebar** is 180 to 480 points wide. Its edge can be dragged, and Tyto remembers it.
- **Settings take the whole window**, with their sections where the chats were.

## Colours

All of them are in `app/theme.blood`, and nowhere else.

| Name | Dark | Light | For |
|---|---|---|---|
| `side` | `#1a1715` | `#f0eeec` | Sidebars, and code in a chat |
| `main` | `#211d1b` | `#fbfaf9` | The main area |
| `raised` | `#2a2522` | `#ffffff` | The box, panels and tips |
| `hover` | `#2b2623` | `#e7e4e1` | Under the pointer, and your messages |
| `on` | `#37302c` | `#dcd8d4` | What is open or pressed |
| `line` | `#38322e` | `#dedad6` | Lines and frames |
| `text` | `#ece6e1` | `#2b2624` | What you read |
| `quiet` | `#a89f98` | `#6a625d` | Everything else |
| `accent` | `#b8a2e3` | `#7153b8` | What is chosen, and what is going on |
| `selected` | `accent` at 20% | `accent` at 22% | Over selected text |
| `danger` | `#e5877f` | `#b8403a` | What can't be undone |

- **The greys are warm**, never blue. The sidebars are a step darker than the main area, so the chat comes forward.
- **Purple means something.** It is for what you chose or can send, selected text, and a chat that works or has news. It is never decoration, and the caret isn't purple.

## Text and symbols

| | Size | Weight |
|---|---|---|
| A chat | 14, lines 22 apart | Regular, and semibold for bold words |
| A heading in a chat | 16 | Semibold |
| Code | 12.5, monospaced | Regular |
| Sidebars, steps and buttons | 13 | Medium, or regular for what matters less |
| Times and tips | 12 | Regular or medium |

Every symbol is one of Apple's, 13 points in a square of 20. Checks and chevrons are 10 points, as they look too big otherwise. The squares are why symbols stand in columns.

## A chat

```mermaid
flowchart TB
  subgraph turn[One turn]
    direction TB
    yours["Your message, at the right"] --> f1["time, copy"]
    f1 --> work["Working for 23s"]
    work --> steps["What it thinks and runs, one line each"]
    steps --> answer["The answer, as wide as the column"]
    answer --> f2["copy, time"]
  end
```

- **The answer is the loudest thing.** Everything around it is quiet, and has no box.
- **What the agent did folds away** when the answer is there, into "Worked for 43s". A click brings it back. If it did nothing else, there is no such line.
- **One ring turns at a time** in a chat, at what is going on now.
- **The time and the copy button show under what you point at**, a message of yours or a whole answer. Their room is always there, so nothing jumps.
- **What belongs together stands close:** 4 points between steps, 10 between passages, 20 before your next message.
- **Text can be selected** wherever there is something to read, across messages too.

## How a chat in the sidebar changes

```mermaid
stateDiagram-v2
  [*] --> Quiet: new chat
  Quiet --> Working: you send a message
  Working --> Quiet: done, while it is open
  Working --> News: done, while another is open
  News --> Quiet: you open it
  Quiet --> Settled: the check
  News --> Settled: the check
  Working --> Settled: the check
  Settled --> Quiet: you open it
  Settled --> [*]: the trash, twice
```

*Working* is a turning ring and *News* a dot, both at the end of the row. Under the pointer the check takes that place. Settling a chat doesn't stop its agent, and settling one in which nothing was said deletes it.

## Rules

1. **Nothing fake.** A button is there when it does something.
2. **Icons for what is used often**, with a tip that says what it does. Words for the rest.
3. **Pointing changes something.** A button stands out more, and its tip comes after a moment, not at once.
4. **Ask in place.** Deleting asks in the button itself. There are no dialogs.
5. **Say what happened**, plainly: "Codex isn't installed, or your shell can't find it."
6. **Motion shows what changed**, such as a sidebar that closes. Nothing moves for show.
7. **Works with keys and is labelled.** Every button has a name for VoiceOver.
8. **Our own look.** Ideas from others are welcome and [credited](credits.md). Their layouts aren't copied.

Look at a change in dark and in light, with a long chat and with an empty one.
