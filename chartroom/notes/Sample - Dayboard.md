---
id: 20260101000200
aliases: []
tags: ["type/design", "status/decided", "category/design", "dayboard", "sample"]
---
SAMPLE, adapt or delete. The `day` tool keeps a small dayboard for the workspace: what is next today and a logbook of what happened.

- Folder: `dayboard/` in the workspace, with `DAYBOARD.md`, `BACKLOG.md` and `LOGBOOK.md`. It has no git repository of its own: the workspace repository tracks `BACKLOG.md` and `LOGBOOK.md` (history lives in the logbook), and only `DAYBOARD.md` is listed in `.gitignore`.
- Made by `day init --dir ./dayboard`: `whr-up` runs it in the container when the folder is missing and the tool is installed. An existing folder is never touched.
- Use: `day check` looks at the board, `day rollover` starts the next day.

## Links

- [[Welcome to the chartroom]]: how notes work
- [[Sample - Decision record]]: a decision note

Source: url: https://github.com/wstein/day
