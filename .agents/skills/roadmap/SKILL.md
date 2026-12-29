---
name: roadmap
description: Add an item to the roadmap, as a GitHub issue on the Project board. Use when the user asks to note, plan or park an idea or a task for later.
---

# Roadmap

1. If the item is not clear, ask what it is.
2. Write a short title and body: context, why it matters, and how to verify it
   ("Done when").
3. Create the issue, with a label from `gh label list` if one fits:
   `gh issue create --title "<title>" --body "<body>"`.
4. Add it to the board:
   `gh project item-add 16 --owner XavierBeheydt --url <issue-url>`.
5. Report the issue number and URL.
