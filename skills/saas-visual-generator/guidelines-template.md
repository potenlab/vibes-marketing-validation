# Guidelines Template — Authoring Notes

The handlebars template lives at `templates/brand-guidelines.md.hbs`. Use it as the structure when writing `brands/<slug>/brand-guidelines.md`.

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

## Linking assets

Use repo-relative paths from the brand folder, like:
- `assets/logo/v1/color.png`
- `assets/moodboard/03-app-icon.png`

So a reader opening `brand-guidelines.md` in any editor sees previews if the editor supports them.

## Tone calibration

Match the document's own voice to `tone.adjectives`. If the brand is "calm/technical/precise", the guidelines should read calm and precise too. If it's "bold/playful", let the guidelines be slightly punchier. This is part of the brand artifact — not just a spec.
