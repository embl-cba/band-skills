BAND Agent skills
=================

These skills are short how-to for one kind of task on the BAND written in Markdown. The BAND agent
uses these skills to give correct, BAND-specific answers instead of guessing from its own memory.

Where they live
  - /nfs/containers/band-agent/skills/*.md on the BAND's NFS share. This folder
    is a git repository.
  - Every desktop's agent reads this folder at each question. A new or updated
    skill is used from the next question without restarts. Deleting a file
    removes the skill.
  - in-place edits are only possible by root. The folder is read-only for other users.
  - Only *.md files are skills

Format
  ---
  name: segment-cells 
  description: one line description of what it covers, when it is useful
  keywords: segment, nuclei, cellpose are comma-separated, lower case
  ---
  # Title
  The how-to: which BAND app, the menu path, the steps, tips.

  With "always: true" in the front matter, a skill is not a how-to but part
  of the agent's general instructions. It is true in every conversation, not in
  the index 0...7 for example. Such a skill may use {node}, {gpu}, {user} and {home}. The harness fills in the
  desktop's node, GPU, user name and home directory. Keep them short; they
  cost token in every question.

How the agent gets them
  - Every question: the index (name + description of each skill).
  - If the user's question contains a skill's keywords, the harness adds that
    skill's full text to the instructions itself. A keyword matches at the start of a word
  - The model can also ask for a skill with tool read_skill.

Writing skills
  - Check every claim on BAND first, for example if the app open that file format, what is the
    menu path and whether that command work.
  - Name apps exactly as in the desktop menu, with their menu path.
  - Keep a skill under about 400 words. This based on the GPU and model.The RTX 2080 desktops give the model
    8k tokens in total, and the instructions already use about 3k.
  - Keywords: the words users actually type needs to be specific, otherwise every question pulls the skill.
