# Documentation authoring rulebook

Adopted from the documentation conventions of the house style. Every rule below
is checkable: it states the requirement imperatively, quotes the source it comes
from, and where useful gives a one-line good/bad pair. The sources are files of
the house-style repository, not of this one:

- `.agent-skills/wolfram-symbol-page/SKILL.md` (cited as **symbol-SKILL**)
- `.agent-skills/wolfram-guide-page/SKILL.md` (cited as **guide-SKILL**)
- `PROMPT.md` (the doc-sweep bullets; cited as **PROMPT**)
- `docs/notes/doc-math-rendering.md` (cited as **math-notes**)
- `GUIDE.md` (repo style guide; cited as **GUIDE**)

"Doc prose" below means anything that renders on a built page: Usage lines,
Details & Options bullets, example captions, guide abstracts and bullet
descriptions.

## A. Punctuation and typography

### 1. No em dashes (and no `--`) anywhere

Do not write em dashes (`—`, U+2014) in doc sources, code, comments, or commit
messages, and do not substitute `--` for one.

> GUIDE.md, "Rules the user has explicitly called out": "### No em dashes
> (`-`, U+2014) or `--` / Don't write em dashes in source files, docs, comments,
> or commit messages, and don't use `--` (double hyphen) as a substitute. Use a
> plain hyphen (`-`), a comma, a colon, or a sentence break."

- Bad: `The result is exact — no rounding occurs.`
- Good: `The result is exact; no rounding occurs.`

**Replacement convention.** The source DOES spell out replacements: "Use a plain
hyphen (`-`), a comma, a colon, or a sentence break" (GUIDE.md). Note two things:

- The sources do not mention en dashes (`–`, U+2013) at all. Treat them as
  covered by the same ban in rendered prose: a range is written with the word
  "to" or a plain hyphen (`pages 3-7`).
- For rendered documentation prose, this repo tightens the source's list:
  **rewrite the sentence** using a comma, semicolon, colon, parentheses, or a
  sentence break. Do NOT use a bare hyphen splice (` - `) as a drop-in dash
  substitute in prose a reader sees; the plain-hyphen option in GUIDE.md is for
  source-file and comment contexts. This tightening is prescribed here, not
  quoted from the sources, and is stated as such per the extraction mandate.
  - Bad: `The test is sound - every True is certified.`
  - Good: `The test is sound: every True is certified.`

### 2. Use the ellipsis character `…`, never three dots, in rendered prose

> symbol-SKILL, "Check" section (lint tags): "`ThreeDotEllipsis` (use `…` not
> `...`)". Also guide-SKILL, "Read first": "the no-`Needs[]` rule, `...`→`…` in
> prose".

In a guide's trailing function list, close with a space then `…`, with no comma
before it:

> guide-SKILL: "Write the close as a **space then `…`, with no comma before it**
> (`` `A`, `B` … ``, not `` `A`, `B`, … ``): a comma before the ellipsis leaves
> `, …` as the item's description and renders as a stray dash-comma."

(`$...$` math delimiters and code are exempt; the rule is about prose text.)

### 3. No bold in prose

Do not `**bold**` words for emphasis anywhere in rendered doc prose.

> symbol-SKILL, "Prose conventions": "**No bold in prose.** Don't `**bold**`
> words for emphasis; symbols are the only formatted spans, written as
> backtick/linked code."
> guide-SKILL: "**No bold in prose.** Don't `**bold**` words for emphasis - not
> even `the house style`, and never leftover author tags like `**SUGGESTED:**` ... A
> page's only formatted spans are symbols (backtick/linked code, plus the `(WL)`
> marker) and math (`$...$`)."

- Bad: `The result is **always** exact.`
- Good: `The result is always exact.`

### 4. Keep every backtick span whole on one line

When wrapping prose to the column width, break at a space between spans; a span
containing a backtick (a WL context name) takes double-backtick delimiters with
a space of padding.

> symbol-SKILL, "Prose conventions": "**Keep each backtick span whole on one
> line.** ... A span whose content itself contains a backtick (a WL context name
> such as `` System`Private` ``) takes double-backtick delimiters with a space
> of padding." (Also verbatim in guide-SKILL; "`scripts/lint_docs.wls` verifies
> both rules ... so a clean lint is part of done.")

## B. Voice

### 5. Write visible prose in the neutral, informational voice; no editorializing

State facts about the symbol as plain declarative sentences. No quality claims,
no first-person design talk.

> symbol-SKILL, "Recording design and scope decisions": "no editorializing: no
> quality claims (\"a clean design\", \"powerful\", \"elegant\", \"robust\"),
> no first-person-plural design talk (\"we chose\", \"we deliberately\", \"we
> provide our own because\")."

- Bad: `We chose a robust construct-not-validate design.`
- Good: `Out-of-scope input is returned unevaluated.`

### 6. Keep design rationale out of user-facing prose; move it to the annotation tier

No sentence on the page may transcribe the "why" behind a design; only the
observable behavior is visible. Rationale goes in an author-only
`<!-- #| annotation: YY.MM.DD: Design review - ... -->` marker.

> symbol-SKILL: "*Informational (keep):* \"Out-of-scope input is returned
> unevaluated.\" / *Rationale leaking onto the page (move it):* \"This function
> follows a construct-not-validate discipline, leaving out-of-scope input
> unevaluated rather than failing.\"" And: "**Low-level, author-facing rationale
> goes in an MTN `annotation` marker, not the visible prose.**"

Tier test (quote): "would a working user calling the function need this to use
it correctly? Then it is a visible Detail / Scope / Possible-Issue note. Is it
about *why the code is shaped this way* ...? Then it is an `#| annotation`."

### 7. Content-focused prose: the mathematics, not the package, is the subject

In reader-facing prose, describe the objects and theorems directly; do not
narrate what the package does or make the package name the running subject.

> guide-SKILL: "**Content-focused prose.** The body of the page is about the
> mathematics, not about the paclet ... don't narrate what the paclet does or
> turn \"the house style\" into the running subject (\"in the house style…\")."

## C. Math notation

### 8. Wrap math notation in `$...$`; sweep for bare math in prose

> PROMPT.md doc-sweep bullet: "keep an eye for math notation in need of `$...$`
> wrapper". symbol-SKILL: "**Inline math is `$...$`, but only a LIMITED LaTeX
> subset renders.**"

WL syntax is typed code, not math (see rule 12); reserve `$...$` for formulas.

### 9. Author only to the verified LaTeX subset inside `$...$`

The `$...$` handler is not full LaTeX; some constructs render empty or leak raw
source (evidence in math-notes). Checkable sub-rules, all from
math-notes "TL;DR - the rules" (mirrored in both SKILLs):

- 9a. **No `\mathbb{...}`.** "It renders as an empty box (the symbol
  disappears). Use the Unicode letter instead: `ℚ ℤ ℝ ℂ ℕ 𝔽`."
  - Bad: `$\mathbb{Q}(\sqrt{2})$`  Good: `$ℚ(\sqrt{2})$`
- 9b. **Brace `\sqrt` arguments.** "`\sqrt2` leaks a literal `\sqrt`;
  `\sqrt{2}` renders as a proper radical. Always write `\sqrt{...}`."
- 9c. **Backslash Greek letters.** "A bare word like `alpha_1` (no backslash)
  renders letter-by-letter". Write `$\alpha_1$` in prose.
- 9d. **No `/` inside a sub/superscript.** "`N_{L/K}` turns the `L/K` into a
  stacked `FractionBox`". Brace the slash (`$N_{L{/}K}$`, per symbol-SKILL) or
  reword so the slash is outside the script.
- 9e. **Wrap any bare subscript or letter-number token in math.** symbol-SKILL:
  "A bare `_` or a letter-number name outside `$...$` leaks as literal text -
  `v_1`, `v1`, `c1` in prose show as-is, not as subscripts. Wrap in math:
  `$v_1$`, `$c_1$`."
- 9f. **Do use what renders.** math-notes/symbol-SKILL: Greek macros,
  `\mathrm`, `\tfrac`, `\frac`, `\pm`, `\to`, `\times`, `\cdot`, bracketed
  scripts (`x^{[L:K]}`), single-token scripts (`x^2`, `\zeta_n`), delimited
  matrices (`\begin{pmatrix|bmatrix|Bmatrix|vmatrix|Vmatrix}…\end{…}` and
  `*smallmatrix`), stretchy norm/abs bars (`\|…\|`, `\lVert…\rVert`,
  `\lvert…\rvert`), and Dirac kets/bras (`|\psi\rangle`,
  `\langle\phi|\psi\rangle`).

### 10. Argument names: italics for plain names, math for subscripted ones, never camelCase

> symbol-SKILL, "Prose conventions": "An argument NAME in prose stays markdown
> italics (`*set*`), not math; but a *subscripted* argument is math - write
> `$v_1$` (-> *v*₁), never `*v_1*` (leaks the underscore) or `*v1*` (renders the
> literal pair `v1`). Never camelCase an argument name (`*sideA*`,
> `*includedAngle*`); use a short lowercase word (`*angle*`) or subscript a base
> letter (`$a_1$`)."

### 11. Inside a `<code>` Usage signature, subscripted Greek args use the Unicode letter

> symbol-SKILL: "INSIDE a `<code>...</code>` Usage SIGNATURE the `$arg$` token
> is the parameter template the converter fills, so a subscripted arg is `$v_1$`
> and a Greek subscripted arg uses the UNICODE letter `$α_1$` - the `$\alpha_1$`
> backslash form leaks raw inside a signature (it works only in prose)."

### 12. Typed WL syntax goes in code spans, never `$...$`

> symbol-SKILL: "WL syntax being TYPED (a Rule `->`, an `==` equation, options,
> patterns, `[[...]]` parts) goes in `<code>`/backticks, not `$...$` (which is
> only for math)." guide-SKILL adds: "A bare passing mention of a single symbol
> (`the exterior derivative d`) doesn't need `$...$`; reserve it for actual
> formulas."

## D. Links and signatures

### 13. Link a symbol with the `<code>[Sym]()</code>` empty-parens form

Wrap the actual symbol name in an inferred link with empty parentheses, inside
an inline `<code>` tag.

> symbol-SKILL, "Details & Options": "Link another symbol inline by wrapping its
> *actual* name in the inferred-link form, e.g. `<code>[Range]()</code>` to link
> `Range` ... the literal name goes between the brackets, never the word
> \"Symbol\". Two things matter here: the empty parens ... and the `<code>`
> wrapper".

- Bad: `[Symbol](Range)` or bare `Range` in prose (lint: `FoundUnformattedCode`)
- Good: `<code>[Range]()</code>`

`docs/ResourceDefinition.md` is the exception: there, give a symbol of this paclet the full
address of its page, ``[`Sym`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/Sym.html)``.
The resource page turns an inferred link into a `reference.wolfram.com` address that does not
exist. `scripts/build_docs.wls` stops when one is left. System symbols keep the inferred form.

### 14. Every Usage paragraph IS a signature; instance behavior is never Usage

Usage lists only input/construction signatures (DownValues forms). Object
application, property access, result-type notes, definitional prose, and
cross-references go to Details/Scope/Properties and Relations.

> symbol-SKILL, "## Usage": "Usage lists only input/construction signatures ...
> Instance application (`obj[input]`), property/method access (`obj[\"prop\"]`)
> ... belong in `## Details` / `## Scope` / `## Properties and Relations` —
> never Usage. For an object-head symbol, an `obj[…]` action line in Usage is a
> category error. ... every Usage paragraph must BE a signature (start with
> `<code>[`), with only constructor-option paragraphs (\"The option …\") as the
> exception."

Canonical form (quote): `<code>[MyFunc]()[$x_1$, $x_2$]</code> gives the result,
computed from $x_1$ and $x_2$.` A zero-argument constant is
`<code>[Sym]()</code>` followed by its one-line description.

### 15. Options are documented as a 3-column pipe table with a real header

A symbol with options gets an options table in Details & Options, with a real
header row; a headerless grid is not supported by the converter.

> symbol-SKILL: "**A pipe table's first row always renders as a bold header
> row** ... leaving the header cells empty produces an empty bold band ... Give
> the options table a real header row (`Option | Default | Description`) and
> confirm it in the built notebook."
> Coverage rubric: "**A symbol with options has an options table** in
> `## Details & Options` (the `Option | Default | Description` grid described
> above)."

## E. Examples

### 16. One demonstration per cell; `---` between sibling examples

> symbol-SKILL, "Basic Examples" section: "The example-authoring rule (one
> demonstration per cell, one-sentence `:`-terminated caption, `---` between
> siblings, `### Heading` becomes an `ExampleSubsection`) is documented once in
> docs/examples.md - follow it everywhere example cells appear."

### 17. Every example has a one-sentence caption ending in `:`

> symbol-SKILL, coverage rubric: "**Every example has a caption** - the
> one-sentence, `:`-terminated line the example-authoring rule requires; no
> bare, uncaptioned cells." Lint tag: "`ExampleTextLastCharacter` (end an
> example caption with `:`)".

- Bad: `Compute the norm.` (period) or no caption at all
- Good: `Compute the norm of an algebraic number:`

### 18. Split multi-output examples; never bundle two demonstrations in one `{a, b}` list

If a cell's output is a list packing several unrelated results, split it into
one cell per result, each with its own caption.

> PROMPT.md doc-sweep bullet: "no multiple outputs in a list for a single
> example, split them and add note to each".

- Bad: `{f[x], f[y]}` as one cell to show two behaviors
- Good: one cell `f[x]` with its caption, `---`, then `f[y]` with its caption

### 19. A boolean predicate mapped across a list is many examples, not one

> symbol-SKILL: "**A boolean result mapped across entities is many examples, not
> one.** An example that maps a predicate over a list of inputs and returns
> something like `{True, False}` is neither helpful nor elegant - the reader
> cannot tell which input gave which answer ... Split it: make each input its
> own example cell ... (a True case, then a separate False case). Reserve
> list-of-boolean output for when the *list itself* is the genuine result (a
> bitmask, a per-element mask feeding a `Pick`)".

### 20. Show unevaluated output fully; never Head/MatchQ tests in examples

An out-of-scope call must be shown evaluating to itself, the expression visibly
unchanged, exactly as built-in pages do. No structural-test wrappers.

> PROMPT.md: "unevaluated output shown fully, no Head or MatchQ tests".
> symbol-SKILL, "## Scope": "Show the call itself evaluating to itself - the
> reader sees the expression come back unchanged, exactly as the built-in pages
> do ... Wrappers that merely name the head hide the behavior the example exists
> to show."

- Bad: `Head[F[bad]] === F` or `MatchQ[F[bad], _F]`
- Good: `F[bad]` returning `F[bad]`

### 21. Object-producing symbols show the object early, as-is

If a symbol evaluates to an object, one of the first examples shows the object
itself (its summary box); no head tests, no immediate property queries in that
first example. Prefer showing any actual output over testing its structure.

> PROMPT.md: "if a symbol evaluates into an object, always show it as one of the
> first examples, no head and no property queries, just the summary box is
> enough. Same for all other outputs, it is better to show the actual output
> that a test for its structure".

### 22. Undefined behavior (Missing, Failure, unevaluated) belongs under Possible Issues

> PROMPT.md: "all undefined behaviour, like returning Missing, Failure or
> unevaluated should be considered for moving it under Potential Issues
> subsection". symbol-SKILL: "`## Possible Issues` - the limitations a caller
> can hit: input left unevaluated rather than answered, a deliberately
> unsupported case, behavior that turns on the form of the input."

(The scope *boundary* demonstration also appears in `## Scope`; the caller-facing
limitation catalog lives in `## Possible Issues`.)

### 23. Give more than one example; cover the symbol's breadth

> symbol-SKILL: "**Give more than one example.** A single example almost never
> covers what a symbol can do ... Aim to leave a reader who has read the page
> knowing the breadth of what the symbol does, not just one canonical call."

### 24. Example-coverage rubric (checkable bars)

All from symbol-SKILL, "Coverage criteria (from the WL underdocumentation
effort)":

- 24a. "**Basic Examples are present.** Every symbol has a `## Basic Examples`
  section with at least one worked cell."
- 24b. "**Every argument pattern / Usage statement is exercised.** ... A symbol
  with three Usage lines needs at least one example per line."
- 24c. "**At least as many total examples as Details & Options statements.**
  Count the `## Details & Options` bullets/rows; the page's total example cells
  (across all example sections) should meet or exceed that count."
- 24d. "**Every option is exercised.** ... showing the option set to a
  non-default value and its effect. Ideally multiple examples to show how
  different option values change the result."
- 24e. Options table present (rule 15).
- 24f. "**Non-trivial attributes are shown.** If the symbol carries any
  attribute beyond `{Protected, ReadProtected, Locked, Temporary}` (e.g.
  `Listable`, `HoldFirst`, `Orderless`, `Flat`, `NHoldAll`), demonstrate that
  attribute's observable effect under `## Properties and Relations`."
- 24g. Every example captioned (rule 17).
- 24h. "**Balance across sections.** The bars above count *total* examples
  across all example sections, not Basic alone ... don't pad Basic Examples to
  hit a number the extended sections already cover."

### 25. Output hints are real, verified, and author-only

Probe each example against the live code and paste the REAL result into an
`<!-- => ... -->` comment; it is stripped from the built page.

> symbol-SKILL, "Examples and outputs": "**A page is not done until you have
> built it and read back every output cell.** ... paste the REAL result into an
> `<!-- => ... -->` HTML comment after the cell - a wrong hint is worse than
> none."

### 26. Keep image outputs from being too tall

> symbol-SKILL: "set `ImageSize` (or the symbol's own size option) on the
> example so the result is at least as wide as it is tall, and prefer an example
> whose natural output is compact." (`#| tear: h` cropping "is the backstop, not
> the plan".)

## F. Guide-page prose (when this repo writes guide/landing pages)

### 27. Guide bullet descriptions: one line, no trailing period, no parentheticals

> guide-SKILL: "**No trailing period on the `- ` bullet descriptions.** They are
> labels, not sentences." And: "**Descriptions are one line, with no
> parentheticals.** ... Drop parenthetical asides and qualifications ... That
> extra content has a home: the symbol's own reference page."

- Bad: `` `Foo` computes the closure (finite inputs only). ``
- Good: `` `Foo` closure of a set under an operation ``

### 28. Mark built-in System functions with a verified trailing `(WL)`

> guide-SKILL: "**Mark every built-in System function with a trailing `(WL)`**
> immediately after its chip" and "**A `(WL)` tag MUST mark a real, current
> System symbol - verify, never guess.** ... Confirm each tagged name against
> the target kernel ... `` MemberQ[Names["System`*"], "<Name>"] ``".

### 29. Trailing more-functions lists are bare, hold three or more chips, and close with `…`

> guide-SKILL: "**The list is bare: no per-symbol descriptions, and no
> explanatory lead-in sentence**" and "**The list holds more than one symbol -
> ideally three or more - and ends in an ellipsis `…` when further unstated
> functions exist.** ... **Never a one-item trailing list.**"

### 30. Abstracts lead with the mathematics and name only topics

> guide-SKILL, "Writing the abstract": "The abstract is a **short, plain,
> topics-only** paragraph whose subject is the field itself, not the paclet or
> the Wolfram Language." And: "**Lead with the mathematics.** ... open with what
> the mathematics is or does, then continue straight into the covered topics."

## G. Descriptions and lint

### 31. Keep the frontmatter `Description` under 128 characters

> symbol-SKILL, "Check": "`DescriptionTooLong` (shorten to under 128 chars)".

### 32. A clean build is part of done

`scripts/build_docs.wls` is this repository's check. It fails on a page that did
not convert, on a `General::` message in an example's output, and on an example
that reads a variable defined only under an earlier heading or above an earlier
`---`. Then read back the outputs of the pages you changed: a page can build
and still show the wrong result. `Algorithms/Tests/GeneralParameters.wlt` checks
that every exported symbol has a page and is listed in the guide.
