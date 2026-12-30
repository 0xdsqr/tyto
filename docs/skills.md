# Skills

**This is a plan. Tyto doesn't show skills yet.** The skills you have for Codex already work in a chat, because Tyto runs your own Codex. Claude can't use its skills in Tyto yet.

A skill is a folder with a `SKILL.md`: a name, one sentence on when to use it, and instructions. The agent usually sees only the name and the sentence, and reads the rest only when it needs the skill. Codex and Claude Code both use this format, which is an [open standard](https://agentskills.io).

## Who has them

They belong to the agent, not to the window around it.

| | Where they are | How you ask for one |
|---|---|---|
| **Codex** | Your own, the project's, those of plugins, and a few that come with Codex | `$name` in a message |
| **Claude Code** | `~/.claude/skills`, the project's `.claude/skills`, and those of plugins | `/name` at the start of a message |

## What T3 Code does

Read from its code on 29 December 2026.

- **It adds none to your chats.** It asks each agent which skills it has, and lists those when you type `$`. A setting can hide some.
- **It publishes one**, `t3-workflows`, about writing its own workflow files. You copy it into your agent's folder yourself.
- **Five more are for people who work on T3 Code**: testing the app and the phone app, two for videos, and one for sorting contributions. Users never see them.
- **It teaches agents about itself with tools**, over MCP, rather than with skills.
- For Codex it leaves `$name` in the message. For Claude it rewrites that to `/name` and moves it to where Claude Code looks. Claude Code only opens one skill for each message that way.

## What Tyto will do

**Show the agent's own skills, and have none of our own for now.** Copies of our own would have to be kept up to date, and could say something else than the ones you already use in a terminal.

```mermaid
flowchart LR
  subgraph yours[Your folders]
    cs["Codex's skills"]
    ls["Claude's skills"]
    ps["The project's skills"]
  end
  codex["Codex"]
  claude["Claude"]
  engine["<b>Engine</b><br>one list for each chat:<br>name, about, path"]
  box["<b>The box</b><br>type $ to choose"]
  cs --> codex
  ps --> codex
  ps --> claude
  ls --> claude
  codex -- "skills/list" --> engine
  claude -. "how is still open" .-> engine
  engine -- "news: Skills" --> box
```

Choosing one works the same for both, and each agent's file in `libs/engine` turns it into what that agent expects:

```mermaid
sequenceDiagram
  participant Y as You
  participant W as Window
  participant E as Engine
  participant A as Agent
  Y->>W: type $ and choose "review"
  W->>E: Say, with the skill "review"
  alt Codex
    E->>A: turn/start with the text and a skill item: name and path
  else Claude
    E->>A: a message that starts with /review
  end
  A->>A: reads its SKILL.md
  A-->>E: the answer
```

- **Codex** has what this takes: `skills/list` for a folder, a message when a skill changed, and a kind of input that is a skill.
- **Claude Code** runs `/name` from another program too. Its pages don't say how such a program gets the list, so we look at that when Claude is in.
- **The project's skills need a project.** Until chats have a folder, only your own show up.

## When Tyto gets one of its own

When Tyto has something an agent could use but can't know about, such as opening a terminal beside the chat or handing work to another machine. Tools come first there, because an agent sees them by itself. A skill comes after, if they need explaining.

## Order

1. Claude chats, so that the list is built for two agents.
2. Project folders, which bring the project's skills.
3. The list in the box, on `$`.

## Sources

- T3 Code: [its skills](https://github.com/pingdotgg/t3code/tree/82fd7e20437b2181a7c4568ecc290828013b9440/skills), [those for its contributors](https://github.com/pingdotgg/t3code/tree/82fd7e20437b2181a7c4568ecc290828013b9440/.agents/skills), [the box](https://github.com/pingdotgg/t3code/blob/82fd7e20437b2181a7c4568ecc290828013b9440/docs/user/composer.md#commands-and-skills) and [how it calls Claude's](https://github.com/pingdotgg/t3code/blob/82fd7e20437b2181a7c4568ecc290828013b9440/apps/server/src/provider/Drivers/ClaudeSkillDispatch.ts)
- Codex 0.180: what `codex app-server generate-json-schema` writes
- Claude Code: [skills](https://code.claude.com/docs/en/skills) and [running it from another program](https://code.claude.com/docs/en/headless)
