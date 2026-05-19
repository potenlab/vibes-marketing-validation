# Guidelines Template — Authoring Notes

Two templates, two deliverables:

- `templates/brand-guidelines.md.hbs` → `brands/<slug>/brand-guidelines.md` (editable source, focused on the picked primary logo only)
- `templates/brand-guidelines.html.hbs` → `brands/<slug>/brand-guidelines.html` → **`brand-guidelines.pdf`** (the shipping deliverable, designed, brand-aware)

The PDF is the canonical artifact the founder ships. The MD is for in-flight edits.

## Section order (fixed)

1. Header — name + pitch + meta
2. Voice & Tone (do/don't)
3. Logo (variants, lockup rules)
4. Color Palette (with usage)
5. Typography (display + body)
6. Visual Personality (one paragraph)
7. Moodboard tile index
8. Asset Index

## Authoring rules

- Lead each section with a sentence that's actually useful, not a category label.
- Always give **usage** for every color, not just hex codes ("primary CTA only" / "body text on light" / "danger states").
- Typography section MUST recommend specific fonts (e.g. "Inter Display 600 / Inter 400") not vague categories.
- Voice section: include 3 "do" bullets and 3 "don't" bullets, anchored to {{tone.adjectives}} and {{tone.antiAdjective}}.
- Visual Personality paragraph: 3–5 sentences synthesizing palette + mood + photography style into a *feeling*.
- **Logo section references only the approved primary variant.** The un-picked drafts (`v*/color.png`) are archived; never document them as official lockups.

## Linking assets

Use repo-relative paths from the brand folder, like:
- `assets/logo/v1/color.png`
- `assets/moodboard/03-app-icon.png`

So a reader opening `brand-guidelines.md` in any editor sees previews if the editor supports them.

## Tone calibration

Match the document's own voice to `tone.adjectives`. If the brand is "calm/technical/precise", the guidelines should read calm and precise too. If it's "bold/playful", let the guidelines be slightly punchier. This is part of the brand artifact — not just a spec.

## PDF rendering (phase 2g)

After writing the HTML, run:

```bash
"${CLAUDE_PLUGIN_ROOT}/tools/html-to-pdf.sh" \
  "brands/<slug>/brand-guidelines.html" \
  "brands/<slug>/brand-guidelines.pdf"
```

The script uses Chrome / Chromium / Edge headless. It probes common install paths automatically. On failure, it prints an install hint — pass that hint to the user verbatim, don't silently skip the PDF.

After rendering, verify `brand-guidelines.pdf` exists and is > 50 KB. If it's smaller, the HTML probably failed to find images (relative paths are computed from the HTML file's own directory — so `assets/...` should resolve directly).
