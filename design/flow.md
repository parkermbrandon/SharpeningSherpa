# Navigation flow

The intended navigation graph, grouped by user journey. The prototype's
`<a href>`s are layout convenience only — this document is the
authoritative answer to "what comes after what". Where the prototype
links somewhere different from the intended flow, that's called out.

In each journey, **bold** screens are full-screen pushes; *italic*
screens are modal sheets / overlays.

## Conventions

- "Push" = standard forward navigation, back button reverses.
- "Replace" = replaces the top of the stack (no back).
- "Pop" = back action; specifies what it pops to.
- "Modal" = presented over the current screen as a sheet; dismissed by
  swipe-down / Cancel; back stack is unaffected.
- "Tab switch" = root-level tab change, no push/pop semantics.

The four root tabs are: **Home** (03) / **Knives** (04) / **History**
(11) / **Settings** (12). Tab state is preserved per tab.

---

## Journey 1 — First-run onboarding

```
01 Onboarding
   └─ Begin →   02 Pairing
                  └─ Connect Sherpa S1 →   03 Home  (replace; tab=Home)
                  └─ Skip →                03 Home  (replace, no device)
   └─ Sign in → (auth flow, not designed)
```

- "Step 2 of 4" copy on **02 Pairing** implies a 4-step funnel; only
  step 1 (Onboarding) and step 2 (Pairing) are designed. The other two
  presumably cover system permissions (BT, notifications) and the
  first knife. Treat as a known gap.
- After Pairing, "Connect" should *replace* (not push) onto Home so the
  user can't back-swipe into pairing.
- If the user reaches Home with no knives, see *Add a knife* below —
  the empty Home state should funnel them straight there.

## Journey 2 — Adding a knife

There are two entry points:

**From the Knives tab.**
```
04 Knives
   └─ "Add a knife" card →   06 Add knife  (push; could be modal — see note)
                                └─ Save   →   pop to 04 Knives
                                └─ Cancel →   pop to 04 Knives
```

**From a contextual "first knife needed" prompt** (Home empty state,
Pre-session with no knife selectable, etc.) — same destination
(`06 Add knife`), should be presented modally so the user returns to
where they were.

Recommended: present **06 Add knife** as a modal sheet by default
(matches its "Cancel / Save" iOS-form chrome). The prototype currently
links to it as a regular push; either works, but modal is a closer
match to the screen's design language.

## Journey 3 — Standard sharpening session

The core flow.

```
03 Home  (or  05 Knife detail)
  └─ Hero "Start"  /  "Sharpen this knife"
       │
       ▼
07 Pre-session    (push)
  └─ Begin calibration
       ▼
08 Calibration    (push)
  └─ auto-advance once stable
       ▼
09 Sharpen        (push, replace 08 — see note)
  └─ End
       ▼
10 Summary        (push, replace 09 — see note)
  └─ Done →  pop all the way to  03 Home
  └─ Add note →  *modal text editor* (not designed)
  └─ Share icon →  *system share sheet*
  └─ Back   →  10 Summary stays — back is "review again"
```

Stack-management notes (important — the prototype does not enforce
these):
- After **09 Sharpen** advances to **10 Summary**, the live view should
  be *replaced*, not pushed. The user shouldn't be able to swipe back
  into a finished session.
- Likewise, **08 Calibration** should be *replaced* by **09 Sharpen**
  on success — recalibrating mid-session is a separate intent
  (Settings → Recalibrate device).
- "Done" on Summary should pop to **Home** (clearing the entire
  session stack), not back to Sharpen.

The prototype's `<a href>` from the Home hero card jumps directly to
**09 Sharpen**, skipping pre-session and calibration. That's a
demo-only shortcut; in production all sessions go through
07 → 08 → 09.

## Journey 4 — Reviewing history / past sessions

Two paths converge.

**From a knife.**
```
04 Knives  →  05 Knife detail
                └─ session row    →  10 Summary  (read-only)
                └─ "See all"      →  11 History  (filtered to this knife — filter not designed)
```

**From the History tab.**
```
11 History
  └─ session row  →  10 Summary  (read-only)
  └─ filter chip  →  filter list in place (no push)
  └─ heatmap cell →  scroll the list to that day (proposed; not designed)
```

When **10 Summary** is reached from history rather than directly after
a session, the "Done" button should pop back to the entry point (knife
detail or History) rather than home. The "Add note" / share affordances
remain available. There is no separate "Past summary" screen — same
component, post-session vs read-only is a parameter.

## Journey 5 — Settings

```
Tab: 12 Settings
  └─ Profile card        →  *account screen*  (not designed)
  └─ Recalibrate device  →  08 Calibration   (variant: standalone, not part of a session)
  └─ Each "select" row   →  *picker sheet*    (not designed)
  └─ Each "nav" row      →  sub-screen        (not designed)
  └─ Sherpa Mark I row   →  *device-detail screen* (not designed)
```

The standalone Calibration entry point matters: when launched from
Settings, succeeding stability should pop back to Settings, not push
into a session. **08 Calibration** therefore needs a "mode" parameter
(`session` vs `standalone`) that controls what happens when steady.

## Journey 6 — Tab switching

The four root tabs (Home / Knives / History / Settings) are independent
stacks. Switching tabs should preserve each stack's state. None of the
non-root screens (01, 02, 06, 07, 08, 09, 10) host the tab bar, so
they're presented over a tab and the tab bar is hidden.

| Screen | Tab bar visible? |
|---|---|
| 01 Onboarding | no |
| 02 Pairing | no |
| 03 Home | **yes** (active: home) |
| 04 Knives | **yes** (active: knives) |
| 05 Knife detail | no |
| 06 Add knife | no |
| 07 Pre-session | no |
| 08 Calibration | no |
| 09 Sharpen | no |
| 10 Summary | no |
| 11 History | **yes** (active: history) |
| 12 Settings | **yes** (active: settings) |

## Modal vs full-screen, in one table

For convenience:

| Screen | Presentation |
|---|---|
| 06 Add knife | **Modal sheet** (recommended) |
| 08 Calibration (standalone, from Settings) | **Modal sheet** (recommended) |
| 08 Calibration (mid-session) | Full-screen push |
| 09 Sharpen | Full-screen push (replace 08) |
| 10 Summary | Full-screen push (replace 09 from session; push from history) |
| Pickers, share sheets, device detail, account | **Modal sheets** |
| Everything else | Full-screen push |

Translation note: the prototype uses one fixed iOS frame for every
screen, so there is no visual distinction between modal and pushed in
the mockups. The split above is design intent, not visual.
