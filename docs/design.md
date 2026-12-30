# How it looks and feels

Tyto should be comfortable to look at all day: warm, quiet, and out of the way of what you read. When this page and the code disagree, one of them is a mistake.

## The window

```mermaid
block-beta
  columns 5
  bar["Titlebar: sidebars, new chat, terminals of a chat"]:5
  left["Left sidebar<br>chats and terminals,<br>settled, settings"] main["Main area<br>a chat with its terminals,<br>or a terminal"]:3 right["Right sidebar<br>empty for now"]
```

- **The main area keeps its room.** It never gets narrower than 320 points. The sidebars give way first, the right one before the left.
- **Text has a measure.** A chat is at most 720 points wide, in the middle, however large the window is.
- **An empty chat** has its box in the upper part of the window, and Tyto's owl looks over it. The owl is half asleep until you write, and then it reads along. With the first message the box glides to the bottom and the owl goes down behind it. In a low window there is only the box.
- **With nothing in the sidebar**, the last three settled items and a terminal are below that box, to go on with: `app/welcome.blood`.
- **A sidebar** is 196 to 480 points wide. Its edge can be dragged, and Tyto remembers it.
- **Settings take the whole window**, with their sections where the chats were.
- **Terminals of a chat** are below it, to its right, or both, on the same ground with a line between. The one to the right is as high as the main area. The lines can be dragged, and Tyto remembers where they were. Without room at the right, those terminals go below too.
- **At the right of the titlebar** a terminal shows and hides the terminals of the chat, and is lit while they show. After it, two split windows add one to the right or below. A line keeps them apart from the button for the right sidebar.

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

- **The greys are warm**, never blue. The sidebars are a step darker than the main area, so the chat comes forward.
- **Code and links have the colours of a terminal** in the same theme, all easy to read on both grounds. A keyword is magenta, a string green, a number yellow, a type cyan, a function blue and a comment quiet. The rest has the colour of text, so there is never more colour than words.
- **Purple means something.** It is for what you chose or can send, selected text, and a chat that works or has news. It is never decoration, and the caret isn't purple.

## Text and symbols

| | Size | Weight |
|---|---|---|
| A chat | 14, lines 22 apart | Regular, and semibold for bold words |
| Headings in a chat | 19, 16.5 and 14.5 | Semibold |
| Code | 12.5, monospaced | Regular |
| Sidebars, steps and buttons | 13 | Medium, or regular for what matters less |
| Times and tips | 12 | Regular or medium |

Every symbol is one of Apple's, except the marks of OpenAI and Claude and the little screen of a terminal. The symbols are 13 points in a square of 20. Checks and chevrons are 10 points, as they look too big otherwise. The squares are why symbols stand in columns.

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
- **One ring turns at a time** in a chat, at what is going on now. Only subagents work side by side, and then each has one.
- **The time and the copy button show under what you point at**, a message of yours or a whole answer. Their room is always there, so nothing jumps.
- **What belongs together stands close:** 4 points between steps, 10 between passages, 20 before your next message, 20 over a heading and 6 under it, 5 between the items of a list.
- **Text can be selected** wherever there is something to read, across messages too.

- **A step says what it did in words**, such as "Read note.txt", with a magnifying glass. The whole path shows when it is unfolded.

- **A subagent is one line among the steps:** its agent's mark, its name, its model, and what it does now or how long it took. A click shows its task, its steps and its report, further in beside a thin line. They have the same looks as in the chat itself.

- **Where a chat was compacted, a thin line goes from the words to the right edge.** It isn't folded away with the steps, because the agent only has a summary of what is above it. While it runs, the ring turns in the place of its icon.
- **How full the context is shows as a small ring** beside the model, in the quiet colour, and in the colour of the text from 80%. The number is in its tip. It isn't there until the agent has said how full it is.

### What an answer is made of

| | How it looks |
|---|---|
| Code between words | On a ground of its own, with round corners |
| Code by itself | In a frame, in colour. The language is over it when it has several lines. The button that copies it always shows |
| A table | Only as wide as what is in it, with thin lines between rows and none between columns. Too wide, the widest columns break their lines |
| A link | Blue. Under the pointer it has a line and a hand, and its tip says where it leads |
| A quote | Quiet, beside one bar for all of it |
| A list | Bullets and numbers end at the same place. What is to do has a box, and what is done a check in it |

- **Long lines of code break**, so nothing has to be scrolled sideways.
- **Everything is text that can be selected**, and a table is copied with tabs, for a spreadsheet.
- **A link opens a page or a mail, and nothing else.** An agent can write any address, so one that would open a file or start a program stays text. A picture isn't loaded either, as its server would learn that you read it. Its words lead to it.
- **What you write stays as you typed it.** Only agents write Markdown.

## The panel to choose a model

```mermaid
flowchart TB
  subgraph panel[Opens over the button that names the model]
    direction TB
    find["Find a model"] --> who["Codex or Claude"] --> models["the models of that one,<br>favorites first"] --> think["Thinking: Low, Medium, High"]
  end
```

- **Every agent is always there**, also in a chat that has begun. A click on one only shows its models. What answers changes with a click on a model, and never because something is pointed at or looked at.
- **Names, and nothing else.** A check marks the chosen model, and a star shows on favorites and on what you point at.
- **What is one of a few stands side by side**, in words, with a ground that slides to the chosen one: `app/segments.blood`. Words say more than a bar or a slider.
- **It keeps its size** whatever you choose or search for, so nothing moves under the pointer.
- **A search goes through all agents**, and then each line has its agent's mark.

## A terminal

- **It has no frame.** Its ground is that of the main area, so it is a page and not a box in one.
- **The sixteen colours are warm** and made for each ground, in `Theme.for_terminal`. Text that a program colours stays readable in dark and in light.
- **The cursor has the colour of the text**, full where you type and hollow elsewhere.
- **A tab is named by what runs in it**, and one in the sidebar too, until you name it. The cross to close a tab is at its right end, on the tab in front and on the one you point at. Its room is always there, so tabs don't change their width.

## A row in the sidebar

```mermaid
flowchart LR
  subgraph row[One line, for a chat and what belongs to it]
    direction LR
    mark["whose it is"] --- name["its name"] --- helpers["subagents<br>at work"] --- cards["its terminals,<br>as stacked marks"] --- state["what it is doing,<br>or the check"]
  end
```

- **The mark says whose it is:** OpenAI's for Codex, Claude's own in its orange, and a little dark screen for a terminal on its own. Settled ones have it too, but fainter.
- **A terminal is the same little screen everywhere:** in the sidebar, after a chat's name and in tabs. It is dark in both themes, as a screen is. The buttons that make or show terminals have Apple's plain symbol, because they are buttons.
- **The terminals of a chat have no words.** At most three marks show, only the front one with a prompt, and the tip says what runs or how many there are.
- **Subagents show while they work**, as the same stacked cards, with their agent's mark on the front one. Codex's and Claude's have a stack each, of two cards at most when both work. They stand before the terminals with a thin line between, and are gone when they are done. The tip says how many there are. When there is little room for the name, each stack is one card.
- **Cards come and go in one motion.** A new one grows into its place, the front one moves over when there is one more behind it, and what stands after them makes way. With reduced motion set on the Mac they are just there.
- **Names get shorter before anything moves.** Marks, terminals and the end of a row keep their place at every width, and when you point at them.

## How a chat in the sidebar changes

```mermaid
stateDiagram-v2
  [*] --> Working: the first message
  Quiet --> Working: you send a message
  Working --> Quiet: done, while it is open
  Working --> News: done, while another is open
  News --> Quiet: you open it
  Quiet --> Settled: the check
  News --> Settled: the check
  Working --> Settled: the check
  Settled --> Quiet: you open it
```

*Working* is a turning ring and *News* a dot, both at the end of the row. Under the pointer the check takes that place. Settling a chat doesn't stop its agent. A new chat has no row until its first message, so with no chats the list is empty, and the main area shows how to go on.

## Rules

1. **Nothing fake.** A button is there when it does something.
2. **Icons for what is used often**, with a tip that says what it does and which keys do the same. Words for the rest.
3. **Pointing changes something.** A button stands out more, and its tip comes after a moment, not at once.
4. **Ask in place.** There are no dialogs.
5. **Say what happened**, plainly: "Codex isn't installed, or your shell can't find it."
6. **Motion shows what changed**, such as a sidebar that closes. Nothing moves for show.
7. **Works with keys and is labelled.** Every button has a name for VoiceOver.
8. **Our own look.** Ideas from others are welcome and [credited](credits.md). Their layouts aren't copied.

Look at a change in dark and in light, with a long chat and with an empty one.
