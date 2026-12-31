# Rules for drawing the Warehouse Incharge screens in Figma

You are helping the app developer draw the Warehouse Incharge's phone screens in an existing Figma file, with the Figma tools. The file already holds the approved screens of every other role. Your work is only the new Warehouse Incharge row.

**Read [brief.md](brief.md) in full before anything else.** It says what every screen shows. This file says how to work. [review.md](review.md) holds review notes on what was drawn so far: read it at the start of every session and apply what it says.

## The file

| | |
|---|---|
| File | "EERL (Copy) - Rishi", file key `UX1JYf4F02gH4wEpUmyIYw` |
| Link | https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi |
| Page | "Design - Outbound", page id `7138:3555` |
| Other pages | "Design System " (shared components), "Design ", "Ref", "Design - Fixed-point update (Nov 2026)". Read them when you need to; never write on them. |

Every Figma call starts on the file's first page: switch to the page "Design - Outbound" first, each time.

## Where you draw

Five green headers are already at the bottom of the page, all at y = 17200. Each module's frames go under its header, left to right, in the order of section 3 of the brief.

| Module | Header (a Figma section) | Header x | Frames |
|---|---|---|---|
| WH-M01 Home | `7923:2130` | 0 | 6 |
| WH-M02 Arriving Today | `7923:2132` | 3250 | 5 |
| WH-M03 Trip at the Warehouse | `7923:2134` | 6025 | 21 |
| WH-M04 Approved Trips | `7923:2136` | 16400 | 3 |
| WH-M05 Profile, Notifications, Help | `7923:2138` | 18225 | 8 |

- **Frame position:** frame number k of a module sits at `x = header x + (k − 1) × 475`, `y = 17520`. Example: the 3rd frame of WH-M02 is at x = 3250 + 2 × 475 = 4200.
- **Frame size:** 375 wide. 812 tall when the content fits; taller when the screen scrolls (let the content decide, as the existing long frames do). Fill `#FAFAF8`.
- **Frame name:** exactly as in section 3 of the brief, for example `WH-M03 Gate Entry · Mixed`.
- **Caption:** above each frame, the grey line from section 3 ("Opens from: …"). Copy an existing caption's style: Manrope Medium 13, colour rgb(92, 99, 112), 375 wide, height by content, its bottom edge about 30 px above the frame (so its y is about 17490 minus its height). Same x as the frame.
- **New shared pieces** (the bottom bar, a chip you had to make): build each once as a component and place instances. Keep them in one frame named `WH components` at x = 22425, y = 17520, to the right of the last header. Never put them on the "Design System " page.

## What you must never do

1. **Never change, move, rename, hide or delete anything you did not create**, on any page. Not a frame, not a component, not a style, not a header. The other roles' screens are approved and the app is built from them.
2. **Never edit a shared component or style.** If a piece needs to look different, copy it into the row (detach the copy or build a new component in `WH components`) and change the copy.
3. **Never draw outside the row:** nothing above y = 17200, nothing on another page.
4. **Never paste a screenshot or a flattened picture as a screen.** Every screen is real layers: text, auto-layout frames, component instances, icons.
5. **Never invent content.** Words, names and numbers come from the brief (sections 5 to 7). If something is missing, stop and ask.
6. **Do not edit the other documents in this repository** (`outbound/`, `fixed-point/`, `README.md`), and do not commit or push. They belong to the backend team.

In every script, keep the ids of the nodes you create and touch only those. Copying a reference frame is allowed and is the fastest way to match the look: clone it, move the clone into the row, rename it, then change the clone. Check the original's position and name are unchanged after.

## How to build so it matches

Look before you draw. For each screen the brief names a frame to "build like" (links in its section 10). Read that frame's structure and take a screenshot of it before building.

- **Font:** Manrope only. Load the exact styles you use before setting text.
- **Text styles:** use the file's own (`Bold/H1…H9`, `Semibold/H1…H10`, `Medium/SH1…SH9`, `Regular/B1…B8`). Pick the one the reference frame uses for the same kind of text.
- **Colours:** use the file's paint styles (`Primary Color/…`, `Secondary Color/…`, `Cool Color/…`, `Neutral Color/…`, `Action Color/Red Shade/…`, `Action Color/Yellow Shade/…`, `Action Color/Green Shade/…`). No new hex values when a style exists. The file has no variables.
- **Shadow:** the effect style `Shadow 1`.
- **Cards:** as the originals: 335 wide (20 px side margins), corner radius 12, padding 16, vertical auto-layout.
- **Auto-layout everywhere** content is stacked or sits side by side. No hand-placed text inside cards.
- **Reuse what exists:** the status bar, the back button, the connection card (`Component 1`: Sync Pending, Offline), buttons, input boxes, the photo box, chips (Collected, Pending, 0 kg, Cancelled by source), the popup, the bottom sheet, the toast. Find them in the reference frames and place instances or copies.
- **Icons:** copy them from existing frames or the "Design System " page. Do not draw icons from lines and rectangles.
- **The bottom bar:** a new component set `Warehouse Incharge Navbar` with four variants (Home, Arriving, Approved, Profile), made as a copy of the look of `IEC Executive Navbar` (node `2265:2270`, page "Design System "). Brief, section 2.
- **Wording:** exactly as the brief gives it. "Warehouse", never "store". No internal labels or codes on screen (no status values like `CHECKING`, no table or field names).
- **Sample data:** only the story of section 5 of the brief. The same trip shows the same numbers on every frame.

## How to work

1. **Small runs.** At most 3 frames in one go. One module per session is a good size.
2. **Order:** the order of section 3 of the brief. Start with `WH-M01 Home Screen` alone, and stop for review before drawing anything else.
3. **After every run, check your own work before you report:**
   - Take a screenshot of every new frame, whole, and look at it.
   - Text cut off, overlapping or running out of its card or the frame? Fix it.
   - Any text not in Manrope, or without a text style? Fix it.
   - Placeholder text left ("Title", "Label", the reference frame's old words)? Fix it.
   - Does it sit at the right x and y, with the right name and its caption?
   - Is every node you did not create exactly as it was?
4. **Then report** in plain words: the frames drawn, a link to each (`https://www.figma.com/design/UX1JYf4F02gH4wEpUmyIYw/EERL--Copy----Rishi?node-id=<id with a dash>`), what you copied from where, anything you were unsure of, and any question.
5. **To see what is already drawn,** list the frames on the page whose names start with `WH-`. That list is the progress record: do not redraw a frame that exists; change it in place when a review note asks.
6. **Save a named version** of the file after each finished module ("Warehouse Incharge: WH-M01 Home drawn").

A check to run after each run. It lists text that leaves its frame or its own container, is cut with "…", is not in Manrope, or has no text style. On the existing screens it finds almost nothing, so anything it lists on yours is worth a look (the status bar's "9:41" is skipped on purpose):

```js
const page = await figma.getNodeByIdAsync("7138:3555");
await figma.setCurrentPageAsync(page);
const frames = page.children.filter(n => n.type === "FRAME" && n.name.startsWith("WH-"));
const problems = [];
for (const f of frames) {
  const fb = f.absoluteBoundingBox;
  for (const t of f.findAllWithCriteria({ types: ["TEXT"] })) {
    if (!t.visible || t.characters === "9:41") continue;
    const b = t.absoluteBoundingBox;
    const pb = t.parent && "absoluteBoundingBox" in t.parent ? t.parent.absoluteBoundingBox : null;
    if (!b) continue;
    const why = [];
    if (b.x < fb.x - 0.5 || b.x + b.width > fb.x + fb.width + 0.5) why.push("outside the frame, sideways");
    if (pb && (b.x < pb.x - 0.5 || b.x + b.width > pb.x + pb.width + 0.5 || b.y < pb.y - 0.5 || b.y + b.height > pb.y + pb.height + 0.5)) why.push("outside its own container");
    if (t.textTruncation === "ENDING") why.push("cut with …");
    const font = t.fontName === figma.mixed ? "mixed" : t.fontName.family;
    if (font !== "Manrope") why.push("font " + font);
    if (!t.textStyleId) why.push("no text style");
    if (why.length) problems.push({ frame: f.name, text: t.characters.slice(0, 40), why: why.join("; ") });
  }
}
return { frames: frames.map(f => f.name), problemCount: problems.length, problems: problems.slice(0, 60) };
```

The script does not replace looking: always view the screenshot too.

## When something does not fit

- **The brief and the outbound docs disagree** (`../../outbound/`): the outbound docs are right. Stop and tell the developer, so the brief gets corrected. Do not pick one silently.
- **The brief does not say** (a missing state, an unclear word): ask. Do not guess and do not add a screen the brief does not list.
- **A Figma call fails:** read the error, and check what the call already changed before trying again.
- **You made a mess:** delete only the nodes you created in this session. If that is not enough, tell the developer: the file has a saved version named "Before the Warehouse Incharge screens (31 Dec 2026)".
