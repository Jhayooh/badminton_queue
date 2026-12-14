# Court visual design for issue #117

Owner review concept for the dashboard court.

[Open the animated rally preview](court-rally-preview.html) in a browser. The HTML file runs offline and can be opened directly from disk. The **Pause rally** button freezes the current shot, and **Play rally** resumes from that frame. With system reduced motion enabled, the preview starts paused and playback is opt-in. The expandable rally sequence provides a text equivalent.

[View the revised player treatment in a still frame](court-rally-still.png) or [open the earlier palette and composition study](court-visual-concept.png).

## Reference 1 and the CourtQueue theme

Use the first reference’s floodlit contrast, charcoal panels, olive depth, and selective lime highlights. Translate the outdoor sports mood into a matte indoor court with ivory lines, crisp text, and a shallow bevel. Keep court number, match status, and the timer in the surrounding card so they stay readable at compact widths.

| Role | Proposed color and use |
| --- | --- |
| Canvas and card | `#171918` charcoal canvas, `#242823` raised card |
| Court and markings | `#59652C` matte olive floor, `#F5F3E6` ivory lines and net tape |
| Text | `#F5F3E6` primary, `#BEC5B6` secondary |
| Actions and selection | `#CDE96D` lime for primary actions, focus rings, and selected controls, with `#171918` text on lime |
| Match and court states | `#A9B0A5` Available or Unavailable with distinct labels and icons, `#9BE3AB` In progress with a play icon, `#FFD080` Paused with a pause icon, `#FFAAAA` Overtime with a clock icon |
| Teams | `#86E3D3` Team A with circles, `#D2B2FF` Team B with rounded squares. Use `#171918` badge text and retain the team letter. |

Use the existing Material typeface for names, labels, and controls. Use semibold court titles, tabular timer digits, and bold upright player badges. Check the final text and background pairs at 4.5:1 for regular text and 3:1 for essential graphics and focus indicators against adjacent colors. Keep state labels visible, including when Paused and Overtime appear together.

## References 2 and 3 and the badminton adaptation

Keep reference 2’s small athletes and clear racket silhouettes. Apply reference 3 to the figures only. Use upright adult proportions, fitted shirts, shorts, visible limbs, and grounded contact shadows. Aqua and lavender uniforms retain the CourtQueue team colors. Each player has a slim racket with a visible oval head, shifts through a ready stance, and extends the racket during their stroke.

Place high-contrast, screen-upright names directly above the figures. Maya and Nico wear aqua, and Inez and Ravi wear lavender. In the app, bind each label to the corresponding player’s display name using stable player IDs and team roster order at the presentation mapping boundary. If a long name needs truncation above the figure, preserve the full name in the team list and accessible description.

### Rally loop

| Shot | Action |
| --- | --- |
| 1 | Maya (A1) hits a high clear to Ravi (B2) at the backline. |
| 2 | Ravi strikes overhead and smashes steeply to Nico (A2). |
| 3 | Nico meets the shuttle low and lifts a defensive return to Inez (B1). |
| 4 | Inez sends a controlled return to Maya, whose next contact restarts the loop. |

The shuttle travels continuously for about 5.2 seconds per loop. Each flight ends at the receiver’s racket head, which is also the next shot’s origin. The preview uses fixed roster positions with small ready steps, costume shading, and articulated 2D limbs. It illustrates a rally and offers a model for the visual treatment.

Use a 13.40 × 6.10 m doubles rectangle with the net across the midpoint on the doubles sidelines. Inset singles sidelines by 0.46 m per side. Mirror the short service lines 1.98 m from the net and doubles long service lines 0.76 m inside the baselines. Run each center service line from the short service line to the baseline. Place the net tape at 1.55 m at the posts and 1.524 m at center, with 0.76 m of mesh depth. The animated court projects this measured layout. [BWF Laws of Badminton, Law 1 and Diagram A](https://www.badminton.no/contentassets/c0b5fd676d9a4a10bd7a14c673a7bad0/section-4.1---laws-of-badminton---26-april-2025-v5.0-1--1.pdf#page=2)

## Flutter and accessible 2D fallback

- Keep `CourtDashboard` as the shared presentation input for both render paths. Use its active match, availability, elapsed time, and state flags. If the active-match data supplies only joined display names, expose individual labels at the presentation mapping boundary instead of splitting display strings in the painter. Draw figures only for the active roster.
- Put the `CustomPainter` inside a `RepaintBoundary`. Project the measured floor paths from court coordinates, then draw the slab, markings, far-side figures, net, and near-side figures. Use simple filled paths, oval shadows, and racket outlines. Place name labels in screen coordinates and fit the drawing with headroom for labels. Keep the ticking timer in the card so timer updates can avoid repainting static court art.
- Keep existing court paging, details navigation, and compact and wide layouts. Give both paths the same court number, full team names, status, elapsed time, and upcoming-match information. Supply that information with accessible widgets in logical reading order and exclude duplicate decorative art from semantics.
- Keep the existing `CourtFallback` available as a labeled 2D view. Use it when narrow cards or large text cause overlap. Let names wrap and preserve labels and icons in grayscale. During integration, cover both renderer paths, text scaling, semantics, paging, and details navigation with widget tests.
