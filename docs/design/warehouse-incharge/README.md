# Warehouse Incharge: drawing the screens in Figma

Everything for drawing the Warehouse Incharge's phone screens is in this folder. You draw them in our Figma file with Claude Code and the Figma connection; this folder tells Claude what to draw and how.

| File | What it is | Who reads it |
|---|---|---|
| [README.md](README.md) | This page: how to start, the prompts to use, how to undo | You |
| [brief.md](brief.md) | The design brief: the role, the bottom bar, every module and screen in order, what each screen shows and does, the statuses, popups, empty and error cases, the sample data | You and Claude |
| [CLAUDE.md](CLAUDE.md) | The working rules for Claude: where to draw, what never to touch, how to match the existing screens, how to check its own work. Claude Code loads it by itself | Claude |
| [review.md](review.md) | Our review notes on what has been drawn, newest first | You and Claude |

## What is already set up

- **The Figma file:** "EERL (Copy) - Rishi", https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi. Your Claude is already connected to the Figma account, so there is nothing to install.
- **The place to draw:** the page **Design - Outbound**, at the very bottom. Five empty green headers are waiting there, one per module: Home · Arriving Today · Trip at the Warehouse · Approved Trips · Profile, Notifications, Help.
- **A safety copy:** the file has a saved version named **"Before the Warehouse Incharge screens (31 Dec 2026)"**. Whatever happens, the file can go back to it.

In short: screen code prefix **WH**, 5 modules, 43 frames, a bottom bar with 4 tabs (**Home · Arriving · Approved · Profile**). The brief has the rest.

## Before you start

1. Pull this repository so the folder is up to date.
2. Read [brief.md](brief.md) once yourself, at least sections 1 to 4. You are the one who checks what Claude draws.
3. Open a terminal **in this folder** and start Claude Code here:

   ```bash
   cd figma/warehouse-incharge
   claude
   ```

   Starting it in this folder matters: that is how Claude picks up the rules in `CLAUDE.md` by itself.
4. Keep the Figma file open in your browser on the page "Design - Outbound", scrolled to the bottom. You will see the frames appear.

## The steps, with prompts to copy

Work in small steps. Do not ask for all 43 frames at once: Claude does much better work three frames at a time, and a mistake is caught early.

### Step 1: let Claude read and plan (nothing is drawn)

```text
Read CLAUDE.md and brief.md in this folder, fully. Then open the Figma file and look at:
the five Warehouse Incharge headers at the bottom of the page "Design - Outbound",
and the reference frames that section 10 of the brief names for the Home screen.
Do not draw or change anything yet.
Tell me: what you understood about the role and its flow, how you will build
"WH-M01 Home Screen" (which existing pieces you will copy, which you must make new),
and any question you have.
```

Read its answer. If it misunderstood something, correct it now. If it has a question you cannot answer, send it to Rishi.

### Step 2: the first screen only

```text
Draw only "WH-M01 Home Screen", with its caption, following CLAUDE.md.
Make the bottom bar component it needs. Then check your own work as CLAUDE.md says,
show me the screenshot, and give me the link to the frame.
```

Look at it in Figma next to the Pickup Supervisor's Home (the brief links it). It should look like the same app: same header, same cards, same spacing, same font.

**Stop here and send the frame's link to Rishi.** The first screen sets the look for the other 42, so it is reviewed before you go on. Review notes come back in [review.md](review.md): pull, then tell Claude to read it.

### Step 3: fix what the review says

```text
Read review.md. Apply the newest notes to the frames they name, changing those frames
in place. Check your work again and show me the screenshots.
```

### Step 4: the rest, module by module

One module per Claude session works well. Start a new session (or type `/clear`) for each module, so Claude's memory stays fresh. For each module:

```text
Read CLAUDE.md, brief.md and review.md. List the frames whose names start with "WH-"
that are already on the page, so you know what is done.
Now draw the next three frames of WH-M01 that are missing, in the order of section 3
of the brief. Check your work as CLAUDE.md says, show me the screenshots, and give me the links.
```

Then: `Good. The next three.` until the module is complete. Change `WH-M01` to the module you are on.

When a module is complete:

```text
Run the check from CLAUDE.md on every WH- frame of this module and fix what it finds.
Confirm that nothing outside the Warehouse Incharge row changed.
Then save a named version of the file: "Warehouse Incharge: WH-M01 Home drawn".
```

Send Rishi a message after each module, so the review keeps pace with the drawing.

**Suggested order:** WH-M01 Home → WH-M02 Arriving Today → WH-M03 Trip at the Warehouse (the big one: do it in four or five sittings) → WH-M04 Approved Trips → WH-M05 Profile, Notifications, Help.

### Useful prompts along the way

| When | Say |
|---|---|
| Something looks different from the other roles' screens | `This card does not match the one in "PS-M01 Home Screen". Compare the two side by side and make ours the same.` |
| Text is cut off or overlapping | `The text in <frame name> is cut off at <where>. Fix the layout, do not shrink the font.` |
| It used the wrong numbers or names | `Use only the sample data of section 5 of the brief. Correct <frame name>.` |
| You are not sure what a screen should show | `Quote me what the brief says about <frame name>.` |
| It wants to change an existing screen or component | `No. Nothing outside the Warehouse Incharge row changes. Copy it into the row and change the copy.` |

## What to check yourself on every frame

- It reads like the same app as the Driver's and Pickup Supervisor's screens.
- The words are the brief's words, and the numbers are the story's numbers.
- Nothing is cut off, and nothing overlaps.
- The frame's name and the caption above it are the ones in section 3 of the brief.
- The screens of the other roles, above the row, look exactly as before.

## If something goes wrong

- **A bad frame:** tell Claude `Delete the frames you created in this session, and nothing else.` and draw again.
- **Just now, in Figma:** with the file open, Ctrl+Z (Cmd+Z on a Mac) undoes the last change.
- **Something outside the row changed, or it is a real mess:** stop and tell Rishi. In Figma: the file's name at the top → **Show version history** → "Before the Warehouse Incharge screens (31 Dec 2026)", or the version saved after your last finished module → **Restore this version**.

## Two things to remember

- **The outbound docs win.** The data, the rules and the API for these screens are in [the outbound docs](../../outbound/how-it-works.md) (start with section 7, "At the warehouse"). If the brief and those docs ever disagree, the docs are right: tell Rishi so the brief is corrected.
- **Do not edit the other docs in this repository** from your Claude session, and do not push. Questions and anything you think is missing from the brief go to Rishi; the answers are added to [review.md](review.md) and the brief.
