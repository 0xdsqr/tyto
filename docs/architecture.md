# How Tyto is built

Tyto is one window for terminals and coding agents. It runs the agents you already have, Codex and Claude, and doesn't replace them. [Agents](agents.md) explains what that means and how other projects do it.

**Most of this page is the plan.** [What works today](#what-works-today) says how far it is. Each step at the end adds a part, and this page changes with it.

## What works today

You can chat with Codex and Claude, see what the subagents do that they start, have one ask the other, choose the model and how long it thinks, keep several chats and rename them, settle the ones that are done, and come back to them after you quit. Opening a settled chat takes it back. You can also open terminals, on their own or beside a chat. [Terminals](#terminals) says how those work.

```mermaid
flowchart LR
  subgraph app[Tyto]
    window["<b>Window</b><br><code>app/</code>"]
    engine["<b>Engine</b><br><code>libs/engine</code>"]
    window -- "Open, New, Rename, Settle,<br>Choose, Say, Compact, Stop, Terminal" --> engine
    engine -- "Models, Chats, Opened,<br>Added, More, Finished, Terminal" --> window
  end
  engine --- db[("tyto.db")]
  engine -- "JSON lines" --- codex["codex app-server<br>one for all chats"]
  engine -- "JSON lines" --- claude["claude -p<br>one for each chat"]
  engine -- "bytes" --- shells["your shells"]
```

A message today, in a new chat with Codex:

```mermaid
sequenceDiagram
  participant W as Window
  participant E as Engine
  participant D as tyto.db
  participant C as Codex
  W->>E: Say "how do owls hunt in the dark?"
  E->>D: save it, and name the chat after its first words
  E-->>W: Chats, Added
  E->>C: thread/start, turn/start
  C-->>E: the turn began
  E->>C: a second thread that isn't kept: find a title
  loop until the turn ends
    C-->>E: thinking, commands, text
    E-->>W: Added, More, Finished
    E->>D: save each message when it is finished
  end
  C-->>E: title: "Owls hunting in the dark"
  E-->>W: Chats, with the new name
  C-->>E: turn/completed
  E-->>W: Chats: this one is quiet
```

The title can come before, during or after the answer. With Claude it is the same for the window and the engine. Only the end is different, because a `claude` has one chat:

```mermaid
sequenceDiagram
  participant E as Engine
  participant C as claude, for this chat
  participant N as claude, for its name
  E->>C: start it, and say the message
  E->>N: start it: find a title
  C-->>E: its id for the chat
  C-->>E: thinking, steps, text
  N-->>E: "Barn owl facts"
  N-->>E: ends
  C-->>E: result: the turn is over
  E->>C: your next message
  Note over C: ends after five minutes without one
  E->>C: start it again with --resume and that id
```

- **The engine runs inside the app**, on the same loop as the window. Each time round it takes what the agents have written so far, and never waits for more. While an agent answers, the loop looks every 30 ms. What a terminal prints wakes it at once.
- **One Codex for all chats.** It starts with Tyto, through your login shell, so it is the Codex you have in a terminal.
- **One Claude for each chat**, because that is how `claude` works. It starts with your message and stays for the next one. After five minutes without one it ends, since each takes a few hundred megabytes. The next message starts it again in under a second, and Claude has its own record of the chat to go on with. The same happens when you choose another model, which `claude` is only told at its start. A chat never has two at once.
- **A chat can change its agent at any time.** Each agent only knows its own thread, so the new one starts a thread and gets what was said and done so far together with your next message: the newest 64 KB, without what the other one thought. The chat says so in a line. `libs/engine/handover.blood` writes it, and the way of doing it is T3 Code's. Nothing is sent to an agent before you say something to it.
- **The agents say which models there are**, and how long each can think. Asking costs nothing. Tyto has no list of its own, and only keeps which ones you gave a star, in the settings. A chat starts with what your settings for that agent say, or with what you chose in the chat before it. Tyto keeps your choice for each chat, and sends it with every message.
- **What the agent does on the way** shows in the chat, one line each: what it thought, the commands it ran, and the files it read. A line with more to it unfolds. Codex often says only that it thought and not what, and then the line says for how long. Above them stands how long it has been working. Once the answer is there, only that line stays, and a click on it brings the others back.
- **An agent can start others**, which work for it. Each is one line in the chat, and [Subagents](#subagents) says more.
- **An agent's context can be compacted**, by itself when it is full, or when you click the ring that shows how full it is. [Compaction](agents.md#compaction) says how.
- **A chat names itself.** It starts with the first words you said. Tyto asks the same agent for a title too, apart from the chat and with no record of it: Codex with the least thinking the model has, and Claude with Haiku, its smallest model. A name you typed always stays.
- **Copying.** Point at a message of yours or an answer to see its time and a button that copies all of it, an answer as the Markdown that the agent wrote. Code has a button of its own, which copies only that code. You can also select text across messages and copy that.
- **An answer is Markdown.** Blood's `md` reads it and its `syntax` finds the parts of code, both when text comes in and not when it is drawn. `syntax` knows a dozen languages, and any other gets colours for its words, strings and numbers. [What an answer is made of](design.md#what-an-answer-is-made-of) says how each part looks.
- **Each chat is quiet, thinking, running a command, writing or compacting.** The engine says so with the list of chats. In the sidebar a ring turns while a chat works, and a dot stays until you have looked at what it did.
- **A new chat isn't in the sidebar** until its first message, which names it. Tyto keeps one such chat at most.
- **Chats can't be deleted in the window yet.** The engine can, and the agent would keep its own record of the thread.
- **Agents can only read.** They work in an empty folder of their own, and can't change a file or ask you a question yet. [What each may do](agents.md#what-they-may-do-today) says more.
- **Two tables**, which are below. The larger ones in [What is kept](#what-is-kept) come with the things they hold.
- **One Tyto at a time saves.** A second one says so, and its new chats are gone when it quits.
- **Tyto breaks a chat into lines itself.** `app/chat_layout.blood` gives everything its place before it is drawn. That is how it knows which letter is under the pointer, which Blood's own text doesn't say.
- **The view only draws.** `app/reader.blood` keeps a chat at its end while an answer grows, moves it with the scroll bar, and knows which message you are reading, for the ticks beside it. Those ticks are an idea from [T3 Code](https://github.com/pingdotgg/t3code).

```mermaid
erDiagram
  CHAT ||--o{ MESSAGE : has
  CHAT {
    int id
    text name
    text agent "codex or claude"
    text thread "the id it has with the agent that answered last"
    text thread_agent "which agent that was"
    text model
    text level "how long it thinks"
    int used "when something last happened"
    int settled "when it was put away, or 0"
    int tokens "how much of its context is in use, or 0 if that isn't known"
    int most "how much its model can read, or 0"
  }
  MESSAGE {
    int id
    int chat
    text author "you, agent, thinking, command, step, subagent, task, compaction or tyto"
    text text
    int at "when it was finished"
    int within "the subagent whose this is, or 0"
    text agent "for a subagent: codex or claude"
    text model "for a subagent"
    int ended "for a subagent or a compaction: when it was done, or 0 if it was stopped"
  }
```

From the chats to the screen, in `app/`:

```mermaid
flowchart LR
  news(["News"]) --> chats["<b>chats</b><br>what the window knows"]
  chats --> markdown["<b>markdown</b> and <b>code_colors</b><br>passages, tables, links"]
  markdown --> layout["<b>chat_layout</b>, <b>table_layout</b><br>and <b>text_lines</b><br>rows, lines, letters"]
  layout --> view["<b>chat_view</b><br>draws"]
  view -- "clicks, keys, selecting" --> chats
  view --> reader["<b>reader</b><br>scrolls after each frame"]
  reader -- "where it is" --> chats
  chats --> orders(["Orders"])
```

## Subagents

Codex and Claude can both split their work, and have a *subagent* do a part of it with a context of its own. The two do it very differently. The engine makes the same three events of it: *started*, *inside* and *finished*.

```mermaid
sequenceDiagram
  participant W as Window
  participant E as Engine
  participant A as The agent
  participant S as Its subagent
  A->>S: "Read note.txt"
  A-->>E: Started: "Read the note"
  E-->>W: Added: a line in the chat
  S-->>E: Inside: its task, its steps, its report
  E-->>W: Added, as a part of that line
  S-->>A: the report
  A-->>E: Finished
  E-->>W: Finished: it took 5s
  A-->>E: the answer
```

| | Codex | Claude |
|---|---|---|
| **A subagent is** | A thread of its own in the same `codex app-server` | A step called `Agent`, in the same `claude` |
| **What it does comes** | As news of that thread | As messages with the id of that step |
| **When the answer is there** | It can go on. So Tyto calls the chat done when the last one is | It is always done, as Tyto tells Claude to wait for them |
| **Stop** | Codex only stops itself. So Tyto stops each of its subagents too | Stops all of them |

- **A subagent is a message**, and what it did are messages *within* it. So one that starts its own needs nothing more, and neither does the database.
- **It may do no more than its agent**, which is [only to read](agents.md#what-they-may-do-today).
- **They count against your plan** like everything else the agent does. The agents decide by themselves when to start one, and you can ask for it.

### One agent asks another

A subagent of Codex's is Codex, and one of Claude's is Claude. To let either ask any model of both, Tyto gives them a tool, `ask_agent`. You say something like "have Codex check this too", and the agent does the rest.

```mermaid
sequenceDiagram
  participant C as Claude, in your chat
  participant E as Engine
  participant X as Codex, as a helper
  C->>E: ask_agent: codex, GPT-6 Astra, "Read note.txt"
  E->>X: a thread of its own, with that task
  Note over E: shows in the chat as a subagent
  X-->>E: steps, and its answer
  E-->>C: the answer
  C-->>E: goes on with its own
```

- **There is no server and no port.** The question and the answer go through the pipes that Tyto and the agent talk over already. For Codex it is a tool of the app that Codex is in. For Claude it is an MCP server that is in that app too. `libs/engine/asking.blood` has the tool, and says which models and levels there are, as each agent told Tyto.
- **A helper is a chat that nobody sees.** The engine runs it like any other, only with an id above those of all chats, and shows what it does inside the line in yours. It starts with nothing but its task, and no agent keeps a record of it.
- **It ends there.** A helper can't ask others, and at most six work for one chat at a time.
- **Stop ends them too**, and nobody gets their answers.
- **Codex gives a chat its tools at the start.** It can't get more later. So when such a tool is new, a step for the database lets go of the threads that don't have it. The chat stays as it is, and its next message goes to a new thread that is told what was said.

## Three parts

```mermaid
flowchart LR
  you([You]) <--> window
  subgraph mac[Your Mac]
    window["<b>Window</b><br>shows things<br>and takes input"]
    engine["<b>Engine</b><br>owns everything<br>that runs or is kept"]
    db[("tyto.db<br>projects and chats")]
    shells["Your shells"]
    codex["Codex<br>codex app-server"]
    claude["Claude<br>claude"]
    window -- orders --> engine
    engine -- news --> window
    engine --- db
    engine --- shells
    engine --- codex
    engine --- claude
  end
  codex --- openai[OpenAI]
  claude --- anthropic[Anthropic]
```

| Part | What it does | What it never does |
|---|---|---|
| **Window** | Draws, and turns keys and clicks into orders | Start a program, open the database, or wait |
| **Engine** | Starts agents and shells, saves chats, and tells the window what happened | Draw, or ask a model anything itself |
| **Agent** | Talks with its model, runs tools and edits files | Know that Tyto exists |

One rule holds it together: **the window never waits.** It sends an *order* and goes on drawing. The engine answers with *news*. A slow command or a long answer can't make typing stutter.

That rule also makes the later steps small. If the window only knows orders and news, it doesn't matter whether the engine is in the same program, in the background, or on another Mac.

## Orders and news

These are plain data, the same for every agent.

| Orders, from the window | News, from the engine |
|---|---|
| Start a chat, in a project or in none | A chat, turn or item is new or changed |
| Say something, now or after this turn | More text for an item |
| Stop | A question for you, or one that is settled |
| Answer a question | How full the agent's context is |
| Compact the agent's context | An agent started, stopped or failed |
| Open, type in, resize or close a terminal | Bytes from a terminal, or that it ended |

An **item** is one thing in a chat: a message, thinking, a command, an edit, a tool, a plan, or a line that says the agent compacted its context. A **turn** is everything an agent does with one message from you.

## Sending a message

```mermaid
sequenceDiagram
  participant W as Window
  participant E as Engine
  participant D as tyto.db
  participant C as Codex
  W->>E: Say "fix the test"
  E->>D: save your message
  E-->>W: news: your message
  E->>C: turn/start
  loop until the turn ends
    C-->>E: text, commands, edits
    E->>D: save each finished item
    E-->>W: news: what changed
  end
  C->>E: May I run this command?
  E->>D: save the question
  E-->>W: news: a question
  W->>E: Yes
  E->>C: Yes
  C-->>E: turn/completed
  E-->>W: news: the turn ended
```

- **Saved first, then done.** Your message is in the database before Codex sees it, so a crash can't lose it.
- **While it works** you can send another message. It goes into the turn that is running, or waits until that ends, as you choose.
- **Stop** asks nicely, then ends the agent's process if it doesn't listen.

## Terminals

These work today. The emulator is Blood's own, so Tyto has no libghostty and no other terminal in it. Tyto adds the shells, where terminals are in the window, their colours and font, and the links.

```mermaid
flowchart LR
  keys(["Your keys"]) --> pane
  subgraph window["Window, <code>app/</code>"]
    pane["<b>A terminal</b><br><code>ui.terminal</code> draws,<br><code>vt</code> knows what each byte means"]
  end
  subgraph engine["Engine, <code>libs/engine</code>"]
    shell["<b>shell.blood</b><br>on <code>pty</code>"]
  end
  pane -- "Type, Resize" --> shell
  shell -- "Printed" --> pane
  shell --- zsh["Your shell,<br>such as zsh"]
```

A key, from your finger to the screen:

```mermaid
sequenceDiagram
  participant W as Window
  participant E as Engine
  participant S as Shell
  W->>E: Type "l"
  E->>S: "l"
  S-->>E: "l", which wakes the loop
  E-->>W: Printed "l"
  W->>W: the emulator changes a cell, and the window draws
```

- **On its own or in a chat.** One on its own has a row in the sidebar, as a chat has, and can be renamed and settled. A settled one goes on running. The ones in a chat are tabs in two panels, one below it and one to its right, and each can have as many as you like. After the chat's name in the sidebar stand their marks, stacked, and a click there shows or hides them all.
- **The shell starts with the first Resize**, when the window knows how large the terminal is. So nothing is ever printed for the wrong size. It is a login shell in your home folder.
- **A lot of output stays smooth.** macOS hands it over 1 KB at a time, and drawing after each piece would take minutes for a large file. So once a whole piece came, the engine reads on for up to 8 ms, and then the window draws. A key you type arrives alone and never waits for that. The idea is from Blood's own terminal app, `bterm`.
- **A terminal that nobody sees** still takes in what its shell prints, but nothing is drawn for it.
- **Keys go where you typed last.** When a terminal ends by itself, the next one gets your keys only if that one had them. So you never type a message into a shell by accident.
- **Copying.** ⌘C copies what you selected and ⌘V pastes. A program in the terminal can put something on the clipboard, and can't read what is there.
- **Links** open with ⌘ and a click.
- **It ends** when its shell does or when you close it. Closing tells the shell and all that runs in it to end, as every Mac terminal does, and ends the shell by force if it takes more than two seconds. What you started with `nohup` goes on. Terminals aren't saved: quitting closes them too. When the engine runs by itself they can go on, and it will keep the last part of what each printed for a window that comes back.

What the packages of Blood that draw a terminal need, Tyto has to allow, and one of them can also show terminals over the network. Tyto doesn't use that part.

## What is kept

```mermaid
erDiagram
  PROJECT |o--o{ CHAT : has
  CHAT ||--o{ TURN : has
  TURN ||--o{ ITEM : has
  TURN ||--o{ QUESTION : asks
  PROJECT {
    text name
    text folder
  }
  CHAT {
    text title
    text agent
    text agent_thread "the agent's own id for it"
    text access "read, edit or anything"
    int changed
  }
  TURN {
    text state "running, done, stopped, failed or cut off"
    int changed
  }
  ITEM {
    text kind
    text body
    int changed
  }
  QUESTION {
    text state "open, yes, no or gone"
    int changed
  }
```

- **One writer.** Only the engine opens the database. It is SQLite, through Blood's `bsqlite`.
- **Every change gets the next number**, in `changed`. A window that was away says the last number it saw, and gets every row with a higher one. That is all it takes to catch up, so there is no log of events to keep, replay and prune.
- **Text that is still coming** stays in memory. The whole item is saved when it is finished.
- **The agent keeps its own record too**, and needs it to go on with a chat. Tyto keeps its id. Tyto's copy is for showing and searching, and it stays whole when the agent forgets.

| File | What is in it | Who writes it |
|---|---|---|
| `~/.config/tyto/settings.toml` | What you choose | You, the app or Nix |
| `~/.local/state/tyto/window.toml` | How the window was | The window |
| `~/.local/state/tyto/chats/tyto.db` | Projects and chats, in a folder only you can open | The engine |

Tyto Dev, which is what you build yourself, has [folders of its own](developing.md).

Tyto never reads or keeps a login. You sign in with the agent's own program.

## When something stops

| What | What happens |
|---|---|
| The window closes | The engine, agents and shells go on |
| OpenAI is busy | Codex tries again five times, which can take minutes. The chat says so |
| Codex dies | Its turns say *cut off*. The next message starts it again in the same chat |
| The engine dies | Shells end with it. When it starts again, turns that were running say *cut off*, and open questions are gone. Nothing is sent again by itself |
| The Mac restarts | The same |

An agent may have done half of something when it is cut off, so Tyto tells you and lets you decide.

## What an agent may do

| Access | Without asking you |
|---|---|
| **Read** | Reads files |
| **Edit**, the usual one | Also changes files in the project |
| **Anything** | Everything you can do |

Anything beyond that becomes a question in the chat. Codex holds to it with macOS's own sandbox.

## Where the code goes

| Folder | What it is | May it touch the system? |
|---|---|---|
| `app/` | The window | Only its own two files |
| `libs/engine` | The engine, with its orders and news | Yes |

Blood checks what a package may do: one that didn't declare a permission doesn't compile when it uses it. While the engine is inside the app, the app has to declare the engine's permissions too. That ends when the engine runs by itself.

An agent is one file in `libs/engine` that turns its words into events and touches nothing else. Both give the same events, so the rest of the engine doesn't care which one it was:

```mermaid
flowchart LR
  p1["codex app-server"] --> process["<b>process.blood</b><br>starts, reads, writes, ends"]
  p2["claude"] --> process
  process -- bytes --> codex["<b>codex.blood</b>"]
  process -- bytes --> claude["<b>claude.blood</b>"]
  codex -- "AgentEvent" --> engine["<b>engine.blood</b><br>saves, and tells the window"]
  claude --> claudes["<b>claudes.blood</b><br>which chat has which process"]
  claudes -- "AgentEvent" --> engine
```

`lines.blood` cuts bytes into lines of JSON for both, and `asking.blood` is the tool with which one asks the other. To add an agent, write such a file and add it to `Agent` in `agent.blood`. Orders and news get a package of their own when the engine does, because then two programs need them.

## Later: more machines, and Discord

```mermaid
flowchart LR
  subgraph here[This Mac]
    window[Window] --- e1[Engine]
  end
  subgraph there[Another Mac]
    e2[Engine] --- a2[Its agents, shells and chats]
  end
  window -. "the same orders and news,<br>over Tailscale" .- e2
  discord[Discord] -.- gateway[Gateway] -.- e1
```

- **Each machine keeps its own chats**, runs its own agents and has its own logins. The window shows them side by side. Nothing is synced, so nothing can conflict.
- **Only a machine that runs Tyto** can be added, and you pair the two once.
- **The gateway is one more thing that sends orders and hears news**, as the window does. One Discord thread is one chat.

## The steps

1. **Codex.** Chats that are kept, answers and stop work.
2. **A terminal**, in the same window and beside a chat. This works.
3. **Claude**, through your own `claude`. This works. It came early, so that what the agents share is built for two and not only for Codex.
4. **Agents that start agents**, on any model of both, with what each of them does shown inside the chat. This works. Then projects, edits, questions and [skills](skills.md), one by one, for both.
5. **The engine by itself**, in the background, on a private socket. Now everything goes on when you quit the window.
6. **Other machines**, over Tailscale.
7. **The gateway**, and Discord.

Each step works by itself, gets tested, and ends with this page brought up to date.

## Not decided

- **Who starts the engine** in step 5: the window when it needs one, or macOS when you sign in. It has to be one of them, so that there are never two.
- **Whether shells outlive an engine update.** That takes one more small process that only holds shells. It is worth it only if updates turn out to hurt.
