---
id: 20260101000000
aliases: []
tags: ["type/process", "status/decided", "category/process", "sample"]
---
A note is one idea in one file. The file name is the title, the body is short, and other notes are linked as `[[Title]]`.

- Add a note: copy `templates/Note.md` into `notes/` and rename it, or run `cscribe new "Title" --tag type/...,status/...,category/...`.
- Check the notes: `cscribe validate` from the `chartroom/` folder.
- Agents read the notes before they work (decisions, process rules, open questions) and add a note when something was decided, so the next session does not start from zero.
- Every claim ends with a `Source:` line; what is not known is written as UNKNOWN.

The files `Sample - ...` next to this one are examples. Delete them when you have your own notes.

## Links

- [[Sample - Decision record]]: a small decision note built from the template
- [[Sample - Dayboard]]: the day tool and the `dayboard/` folder

Source: decision: sample note shipped by whr-init, 2026-01-01
