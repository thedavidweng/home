# Interface Design Standards

Rules for every user interface in `thedavidweng` repositories: apps, sites, launchers, prototypes. A product may depart from a rule for a reason its own design doc states; its visual identity stays its own.

## Copy

- Write for the person who uses this screen: plain words, no slang, no invented terms, no internal names. Use one term for one thing across the whole product.
- Match length to the slot: a button is a verb and its object, a hint is one line. Leave the final period off labels and one-line hints.
- Add a line of text only when the user would otherwise choose wrongly or get stuck. Cut text that repeats a title, a button, or what the screen already shows; say it with the control itself where possible ("Pause" instead of "Stop" plus "you can continue later").
- Messages say what happened and what to do next, nothing more. Never justify the design ("so the singer isn't cut off"). Example: `"ALL THE LOVE" added to Up Next. To switch now, right-click and choose Play Now.`
- State a consequence next to the control that causes it.
- Never use the middle dot "·" as a separator. Use spacing, a line break, a column, or a comma.
- Check every claim against the product's real behavior.

## Order and Decisions

- Rank what is on the screen before laying it out. One primary action per state, placed first; everything else is visibly quieter or absent.
- Give the same kind of content the same structure on every screen (label, value, action).
- Avoid asking the user to decide. Pick the sensible default, resolve dependencies automatically, and hide options that do nothing now.
- When a decision is unavoidable, put it where the user is already choosing. Prefer confirming in place over a modal, and never put the confirming button where the first click landed.
- Show a result where the action was started.
- Simplifying the interface never removes an existing function without approval.

## Color

- Name colors by role, define them once as tokens, and use no raw values in components.

| Role | Use | Limit |
| --- | --- | --- |
| Background, surface, raised | Page, panel, control | One neutral family |
| Text, muted text | Content, supporting detail | Two levels |
| Line | Borders and dividers | One value |
| Accent | The next step, or work in progress | One filled control per state |
| State | Current, selected, done, hovered, focused | Never a call to action |
| Danger | Errors and destructive actions | Only while it applies |

- One color has one meaning. Decoration and logos do not borrow the accent when they sit beside the primary action.
- Never rely on color alone: pair it with an icon, text, or position. Keep text contrast at WCAG AA.

## Type

- Use three sizes, four at most, and nothing below 12px. A wordmark drawn as a graphic does not count.
- Need more hierarchy? Use weight, text color, then spacing, before another size.
- Use tabular figures for numbers that change or line up in columns.

## Alignment and Shape

- Align by eye, not by box: compensate for side bearings, icon padding, and invisible button padding so that visible edges line up. Crop icon view boxes to the drawing.
- Keep one left edge and one right edge per screen; header, content, and panels share them.
- Radius and shadow need a function: radius fits the control's size and the product's character, shadow means the element floats above others. Square and flat is a valid default.
- Nested corners are concentric: outer radius = inner radius + the gap between them.
- Consider 0.5px for borders and dividers; make them slightly stronger than a 1px line, and check them on a 1x display.
- Never mark a card with a colored strip on its left edge.

## Motion

- Default to none. Add motion only to explain a change or to answer an input.
- Start from `ease-out` at 250ms. Respect `prefers-reduced-motion`.

## Before Calling It Done

- Look at a screenshot of every changed screen, at the smallest, default, and full-screen sizes, and in each state: empty, working, done, error.
- Click through the real flow, including cancel and stop.
- Search the copy for "·", then read each line and delete it if nothing is lost.
- List the font sizes and colors in use and compare them with the tokens.
