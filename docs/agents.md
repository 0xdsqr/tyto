# How coding agents work

What we learned from other projects, and what Tyto does with it. Read from their code on 29 December 2026. The sources are at the end.

## The loop

Every coding agent is this loop. The program around it is called a *harness*.

```mermaid
flowchart LR
  you([Your message]) --> context["<b>Context</b><br>instructions, files,<br>and all that was said"]
  context --> model["Model"]
  model -- "wants a tool" --> ask{May it?}
  ask -- yes --> tool["Run it:<br>read, edit, command"]
  ask -- no --> context
  tool -- result --> context
  model -- "is finished" --> answer([Answer])
```

The model remembers nothing. The harness sends it the whole context every time round, so most of the work in a harness is about that context: what goes in, what is allowed, and what to do when it is full.

## Compaction

A model can only read so much at once, its *context window*. When a chat gets close to that, the harness has a model write a summary, and goes on with the summary and the newest part.

```mermaid
flowchart TB
  subgraph before[Nearly full]
    direction LR
    o1[old] --- o2[old] --- o3[old] --- n1[new] --- n2[new]
  end
  subgraph after[After]
    direction LR
    s["Summary: the goal, what was decided,<br>what is done, what is next"] --- m1[new] --- m2[new]
  end
  before --> after
```

Something is always lost, so every harness does it as late as it dares.

| | Starts when | Keeps as it was | Old messages |
|---|---|---|---|
| **Codex** | 90% full, or sooner for some models | Up to 20,000 tokens of your own messages, or 64,000 when OpenAI's servers do it | Stay in its own record |
| **Claude Code** | Depends on the model: about 367,000 tokens for those that can take a million | Reads your `CLAUDE.md` again | Stay in its own record |
| **opencode** | 15% left, but at least 16,000 tokens | About 15,000 tokens, with long tool output cut short | Stay in its database |
| **pi** | 16,384 tokens left | About 20,000 tokens | Stay in its file |
| **OpenClaw** | Like pi, and it first saves notes to memory | Your messages, word for word | Stay in its database |
| **T3 Code** | Leaves it to the agent | Up to the agent | Stay in its database |

**In Tyto the agent does it**, as in T3 Code. Codex and Claude know their own models best, and only they can change their own context. Tyto does three things around it:

- shows how full the context is, as a ring in the box you write in,
- puts a line in the chat where the agent compacted it. A click on the ring compacts it now, and so does `/compact`,
- keeps the whole chat in its own database. What the agent forgets, you can still read.

```mermaid
sequenceDiagram
  participant W as Window
  participant E as Engine
  participant A as Codex or Claude
  W->>E: order: Compact
  E-->>W: news: a line, "Compacting 167k tokens…"
  E->>A: thread/compact/start, or /compact
  A-->>E: it has begun
  A->>A: has its model write a summary
  A-->>E: it is done
  E-->>W: news: "Compacted 167k tokens", saved
```

When an agent does it by itself on the way to an answer, the same line stands among its steps.

| | Codex | Claude |
|---|---|---|
| **How it is asked** | A request, `thread/compact/start` | The message `/compact` |
| **How it says so** | An item, `contextCompaction`, that starts and completes | `status` with `compacting`, then `compact_boundary` |
| **How full it is** | After each answer of its model, with the most it can read | The tokens after each answer of its model, the most at the end of a turn |
| **Stopped halfway** | Goes on as before | Goes on as before |

- **The ring goes away after compacting** until the next answer, because agents only guess what is left.
- **Claude tries by itself again and again** when a chat is full, and may give up at once because there is too little to leave out. That leaves no line.
- **Codex only says *that* it compacted.** It doesn't show the summary, so Tyto doesn't show Claude's either.
- **Another agent starts afresh** with what [Tyto tells it](architecture.md#today), so there is nothing to compact until it has answered.

T3 Code also offers to compact a long chat with Claude when you come back to it late. Anthropic no longer has it in its cache then, so reading all of it again costs more. Tyto doesn't yet.

## Harness or wrapper

| | What it is | Its engine |
|---|---|---|
| **opencode** | A harness | One server in the background for each user. The terminal app and the desktop app are clients of it. Shells have a process of their own |
| **pi** | A harness | Inside the program, a file for each chat. Others can run it with `--mode rpc` |
| **OpenClaw** | Both | A gateway that always runs, started by macOS or Linux. Discord and other chat apps connect to it. It has its own loop, and can also run Codex and Claude |
| **T3 Code** | A wrapper | A server that the desktop app starts, or that runs as a service. Each machine keeps its own chats |
| **Tyto** | A wrapper | One engine for each user. First inside the app, then in the background |

Tyto is a wrapper because the agents people pay for are the ones they already have. Your plan, settings, skills and `AGENTS.md` work as they do in a terminal. A loop of our own can come later as [one more agent beside Codex](#a-harness-of-our-own).

## How Tyto talks with each agent

| Agent | How | Made for this? |
|---|---|---|
| **Codex** | `codex app-server`: JSON lines over stdin and stdout. One process has all the chats | Yes. OpenAI calls it the way to put Codex in your own product. Only Tyto's own tool is marked as experimental |
| **Claude** | Your own `claude -p`, with `stream-json` in and out. One process for each chat | Partly. The messages are documented. Stopping, asking for the models and Tyto's own tool are only in Anthropic's own SDK, so they can change |
| **Others** | ACP, for agents that speak it | Yes |

### What they may do today

Tyto can't show you a question yet, so agents can only do what needs none:

| | Codex | Claude |
|---|---|---|
| **Reads** | Files, through commands in macOS's sandbox | Files, with its tools `Read`, `Glob` and `Grep` |
| **Searches the web** | If your Codex settings say so | Yes, but it can't open a page |
| **Changes files, runs other things** | No | No |
| **Starts subagents** | Yes, which may do the same as it | Yes, which may do the same as it |
| **Asks the other agent** | Yes, in chats that began with this | Yes |
| **Your `AGENTS.md` or `CLAUDE.md`** | Yes | Yes |
| **Your skills** | Yes | Not by itself, as its tool for them is off |
| **Your MCP servers and hooks** | As your Codex settings say | No, as they can do anything |

Claude can't open a page because the address alone could give away what it has read in a file.

### Why not ACP for everything

The [Agent Client Protocol](https://agentclientprotocol.com) is one language between editors and agents. Gemini CLI, opencode, Cursor, Goose and Copilot speak it. It is a good idea, and Tyto will have it, but not first and not as the only way:

- **Codex and Claude don't speak it.** Each needs a translator program in between. The one for Codex starts `codex app-server` and translates that, so Tyto would add a program to reach what it can reach by itself.
- **It has less.** Sending a message into a running turn isn't in version 1.
- **It is changing.** Version 2 is out as a preview and changes when a turn ends. Starting now means supporting both.

What we do take from it is its shape: items that are updated by their id, and what an agent *can do* told apart from who it is. That way an ACP agent fits in later as one more file.

### Skills

Skills belong to the agent. Tyto will list the ones your agent has and pass on the one you choose, as T3 Code does, and has none of its own for now. [Skills](skills.md) has the plan.

### Claude and your plan

- Anthropic doesn't let other apps offer a Claude login, or send requests with your plan's credentials. It does let you sign in to the unmodified `claude` with your plan.
- So Tyto only starts the `claude` you installed. It doesn't sign you in, read your login, or change the program. If you aren't signed in, the chat says how to do that in a terminal.
- `claude -p` counts against your plan's limits. Anthropic planned to change that, and paused the change in June 2026.
- The name "Claude Code" and Anthropic's logo aren't ours to use as a brand, or in a way that looks as if Anthropic made or approved Tyto. Tyto has its own name and owl, and says plainly "Claude" for the agent.
- Beside that word stands Claude's mark, as in T3 Code. Anthropic's page asks for written permission for any use of its logos beyond plain text, and Tyto has none. If Anthropic objects, the mark is one drawing in `app/marks.blood`.
- No text says plainly that a window around `claude` is fine. This is the most careful way to do it, not a promise from Anthropic. We read the terms again on 30 December 2026, and nothing had changed.

### A harness of our own

The loop itself is small: pi's is under 1,000 lines. The work is in what goes around it, such as tools, limits, retries and compaction. What decides whether it is worth it is who pays for the model:

| Paid with | Our own loop? |
|---|---|
| **A ChatGPT plan** | Yes. OpenAI has a sign-in for open-source apps that run on your machine. It is a preview |
| **An API key**, from anyone | Yes. You pay for what you use |
| **A model on your own machine** | Yes |
| **A Claude plan** | No. Only through your own `claude` |

So it would be one more agent in `libs/engine`, and Claude stays wrapped whatever we do. With a loop of our own we would also decide what goes in the context, when to compact, and how to use the provider's prompt cache. With a wrapped agent, those are the agent's to decide.

Others with a Claude plan: opencode starts your `claude` with its tools and compaction turned off, and gives it opencode's own tools. pi signs in by itself and says that this is billed as extra use, not against the plan.

## What we take, and what we leave

| From | We take | We leave |
|---|---|---|
| **opencode** | One engine for each user, and windows that only connect to it | Questions kept only in memory, and windows that must be the same version as the engine |
| **T3 Code** | Your own agent and login. Save first, then act. Each machine owns its chats | An engine tied to the app, and full access as the usual setting |
| **pi** | "Send now" and "send after this" as two clear things | No questions at all |
| **OpenClaw** | A gateway as one more client, and one Discord thread for one chat | Four ways to run the same agent |

They also show what to be afraid of. T3 Code's three largest translators are over 11,000 lines each, because each one follows every detail of an agent. Ours handle the few kinds of news on [How Tyto is built](architecture.md#orders-and-news), and show anything else as a plain line.

## Sources

Code, as it was that day:
[opencode](https://github.com/anomalyco/opencode/tree/42619c8d02dfe0f18d72fccc4fed97157943f76b),
[T3 Code](https://github.com/pingdotgg/t3code/tree/0c0e2b4e0c8f38a6cc44332e3be937a91452e5f2),
[pi](https://github.com/earendil-works/pi/tree/d5c6ac060b2949b62a0ff274da7e27fb10ed0cbb),
[OpenClaw](https://github.com/openclaw/openclaw/tree/ddfb834f11c40feefe2d2425302f85fd38a6366b),
[Codex](https://github.com/openai/codex/tree/cfbdbdcc4a6308425c91e70d30fca332f1bdd530) and
[ACP](https://github.com/agentclientprotocol/agent-client-protocol/tree/507bb6e52d209f2e923ac27493478d4661b2fb1b).

Where compaction starts:
[opencode](https://github.com/anomalyco/opencode/blob/42619c8d02dfe0f18d72fccc4fed97157943f76b/packages/core/src/session/compaction.ts#L1278),
[pi](https://github.com/earendil-works/pi/blob/d5c6ac060b2949b62a0ff274da7e27fb10ed0cbb/packages/coding-agent/src/core/compaction/compaction.ts#L269) and
[Codex](https://github.com/openai/codex/blob/cfbdbdcc4a6308425c91e70d30fca332f1bdd530/codex-rs/protocol/src/openai_models.rs#L627).

Pages:
[Codex app-server](https://learn.chatgpt.com/docs/app-server),
[Claude Code from another program](https://code.claude.com/docs/en/headless),
[Claude Code's models](https://code.claude.com/docs/en/model-config),
[ChatGPT plans in open-source apps](https://developers.openai.com/siwc/token-sharing-open-source),
[Claude Code's terms](https://code.claude.com/docs/en/legal-and-compliance) and
[Claude plans and `claude -p`](https://support.claude.com/en/articles/15036540).
