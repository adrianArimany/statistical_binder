# Binder template — errors found & how to identify them

## Grading scale

| Grade | Meaning | How it shows up |
|---|---|---|
| **G1 — Blocking** | the document does not compile | `!` error in the log; the editor stops or seems to hang |
| **G2 — Wrong output** | compiles, but something is missing, wrong or links to the wrong place | `??` in the PDF, wrong numbers, wrong page, warnings in the log |
| **G3 — Cosmetic** | compiles and is correct, but looks off or produces harmless warnings | empty names, spacing, blank pages |

| Status | Meaning |
|---|---|
| ✅ **Fixed** | fixed in the template files; nothing to do if you have the latest files |
| 🔧 **Your action** | caused by how a file is written; follow the fix when it happens |
| ⏳ **Open** | known, not fixed yet |

---

## Quick triage

1. **Editor seems frozen / compile never ends** → it is waiting at an error. Open the log
   (or compile with `-interaction=nonstopmode`) and search for the first line starting with `!`.
2. **Search the log** for the message, then find it in the table below (column *Look for*).
3. **`??` in the PDF** → compile twice first. Still `??` → see E-19 / E-20 / E-21.
4. **`?` or a citation key in bold** → run `biber`, then compile twice (E-22).

---

## Summary

| ID | Grade | Status | Short name | Look for |
|---|---|---|---|---|
| E-01 | G1 | ✅ | Code listing crashes inside an assignment | `Paragraph ended before \lst@next was complete` |
| E-02 | G1 | ✅ | Straight quotes in code listings | `Command \textquotedbl unavailable in encoding OT1` |
| E-03 | G1 | ✅ | Footnote in a theorem/definition name | `Use of \\smash doesn't match its definition` |
| E-04 | G1 | ✅ | `\NormalSubsections` in several assignments | `TeX capacity exceeded` |
| E-05 | G1 | ✅ | `topics=` key in an assignment | xkeyval error: key `topics` undefined in family `asgn` |
| E-06 | G1 | ✅ | Bibliography not found when compiling a subfile | biber: `ERROR - Cannot find 'reference.bib'!` |
| E-07 | G1 | 🔧 | Wrong `\documentclass[...]` path in a subfile | file `../main.tex` not found / class errors when compiling that file alone |
| E-08 | G1 | 🔧 | `\include` inside a sub-binder | `\include cannot be nested` |
| E-09 | G1 | 🔧 | Command missing after updating only some files | `Undefined control sequence` + the command name |
| E-10 | G2 | ✅ | Theorems/lemmas/corollaries without a number | heading `Theorem .`; `\cref` gives `??` |
| E-11 | G2 | ✅ | Links jump to the wrong assignment | `destination with the same identifier (name{ex:1})` |
| E-12 | G2 | ✅ | `toc=true` does nothing | no assignment entries in TOC / PDF sidebar |
| E-13 | G2 | ✅ | `\appendix` in an assignment changes the rest of the binder | chapters lettered A, B; assignment numbers restart |
| E-14 | G2 | ✅ | Equations numbered (0.1) / wrong equation link | `(0.1)` in the PDF; click goes to another assignment |
| E-15 | G2 | ✅ | `\cref` to examples/definitions/theorems wrong | `?? 1`, `definicion 1`, `?? 1?? 2`, `section A.3` |
| E-16 | G2 | ✅ | `\nameref` prints nothing | empty text where the name should be |
| E-17 | G2 | ✅ | Secondhand source listed under *References* | entry from `secondary.bib` that has its own `keywords` |
| E-18 | G2 | ✅ | Chapter and assignments on the same outline level | flat TOC / sidebar under a `\chapter` |
| E-19 | G2 | 🔧 | `??` for an assignment reference | assignment has `toc=false` or no `\AssignmentsAsSections` |
| E-20 | G2 | 🔧 | `??` when compiling a course/chapter alone | reference points to another course/chapter |
| E-21 | G2 | 🔧 | `??` / `?` right after editing | `Reference ... undefined` / `Citation ... undefined` |
| E-22 | G2 | 🔧 | Citations not resolved | `Citation 'X' undefined`; key shown in bold |
| E-23 | G2 | ⏳ | `exlist=true` shows nothing | no exercise list in the page header |
| E-24 | G3 | ✅ | Empty "Cited indirectly" heading | heading with no entries |
| E-25 | G3 | ✅ | Bookmark "Ex 2" nested inside "Ex 1" | sidebar nesting looks wrong |
| E-26 | G3 | ✅ | Line numbers copied together with the code | pasted code starts with `1 2 3 ...` |
| E-27 | G3 | 🔧 | Exercises without names in TOC / sidebar | entries `Ex 1:` with nothing after |
| E-28 | G3 | 🔧 | Placeholder text in the sidebar | `This appears on the Table of contents.` |
| E-29 | G3 | 🔧 | `\newpage` has no effect / blank first page | page break before `\chapter` |
| E-30 | G3 | 🔧 | Compile is slow | many seconds per run |

---

## Details

### G1 — Blocking

#### E-01 · Code listing crashes inside an assignment — ✅ Fixed
- **Look for:** `Paragraph ended before \lst@next was complete`
- **Cause:** the `assignment` environment captured its whole body as an argument (`+b`); verbatim content (`lstlisting`, `verbatim`) cannot survive that.
- **Fix (in `setassignment.cls`):** body no longer captured. Nothing to do.

#### E-02 · Straight quotes in code listings — ✅ Fixed
- **Look for:** `LaTeX Error: Command \textquotedbl unavailable in encoding OT1`
- **Where:** older TeX installations, code containing `"`.
- **Cause:** `upquote=true` needs the T1 font encoding.
- **Fix (in `sty/packages.sty`):** `\RequirePackage[T1]{fontenc}` (pdfLaTeX only).

#### E-03 · Footnote in a theorem / definition / example / equation name — ✅ Fixed
- **Look for:** `Use of \\smash doesn't match its definition` — and the editor seems to hang.
  With `\protect\footnote`: compiles, but every `\nameref` prints a **duplicate footnote**.
- **Cause:** the name is copied for `\nameref`; `\footnote` cannot be copied.
- **Fix (in all `sty/docEnv/env*.sty`):** footnotes are removed from the stored copy.
  Write `\footnote{...}` normally; `\protect` is optional.

#### E-04 · `\NormalSubsections` in several assignments — ✅ Fixed
- **Look for:** `TeX capacity exceeded` in the second assignment that uses it.
- **Cause:** a global on/off flag with local commands got out of sync at `\end{assignment}`.
- **Fix (in `sty/docEnv/envExercise.sty`).**

#### E-05 · `topics=` key in an assignment — ✅ Fixed
- **Look for:** an xkeyval error saying key `topics` is undefined in family `asgn`.
- **Fix (in `setassignment.cls`):** key `topics` added (used by `HeaderB`, ignored by others).

#### E-06 · Bibliography not found when compiling a subfile — ✅ Fixed
- **Look for:** biber `ERROR - Cannot find 'reference.bib'!` when compiling a `binder.tex`, `subbinder.tex` or homework on its own.
- **Fix (in `main.tex`):** `\addbibresource{\subfix{reference.bib}}` and `\newcommand{\SecondaryBibFile}{\subfix{secondary.bib}}`.

#### E-07 · Wrong `\documentclass[...]` path in a subfile — 🔧 Your action
- **Look for:** compiling that file alone fails (main file not found / class errors), but it works inside `main.tex`.
- **Cause:** the path must go from the file up to `main.tex`; one `../` per folder.
- **Fix:**

  | File | Line |
  |---|---|
  | `00_courses/course1/binder.tex` | `\documentclass[../../main.tex]{subfiles}` |
  | `00_courses/course1/chapter1/subbinder.tex` | `\documentclass[../../../main.tex]{subfiles}` |
  | `00_courses/course1/chapter1/Homework1/hw1.tex` | `\documentclass[../../../../main.tex]{subfiles}` |

#### E-08 · `\include` inside a sub-binder — 🔧 Your action
- **Look for:** `\include cannot be nested`
- **Fix:** below `main.tex` use `\subfile{...}` (or `\input{...}`), never `\include`.

#### E-09 · Command missing after updating only some files — 🔧 Your action
- **Look for:** `Undefined control sequence` followed by e.g. `\IfInBinderTF`, `\IfSubBinderTF`, `\printbibliographysplit`, `\citeas`.
- **Cause:** an older copy of the `.sty` that defines it.
- **Fix:** replace the file listed in E-xx / the table below with the latest version.

  | Command | Defined in |
  |---|---|
  | `\IfBinderTop`, `\IfBinderTopTF`, `\IfInBinderTF`, `\IfMainTF`, `\IfBinderTF`, `\IfSubBinderTF`, `\BinderBibliography` | `sty/binderTools.sty` |
  | `\citeas`, `\textciteas`, `\printbibliographysplit` | `sty/citeTools.sty` |
  | `eq`, `eq*`, `\eqname`, `\eqnameref`, `\EquationsPlain`, `\EquationsByExercise` | `sty/docEnv/envEquation.sty` |
  | `\NormalSubsections`, `\ExercisesAsSubsections` | `sty/docEnv/envExercise.sty` |
  | `\AssignmentsAsSections`, keys `label`, `topics` | `setassignment.cls` |

### G2 — Wrong output

#### E-10 · Theorems / lemmas / corollaries without a number — ✅ Fixed
- **Look for:** heading `Theorem .` (no number); `\cref{thm:...}` gives `??`.
- **Cause:** first option declared `O{}`, which always counts as "given" → automatic counter never used.
- **Fix (in `envTheorem`, `envLemma`, `envCorollary`).** `mprop` already worked.

#### E-11 · Links jump to the wrong assignment — ✅ Fixed
- **Look for (log):** `pdfTeX warning (ext4): destination with the same identifier (name{ex:1}) has been already used, duplicate ignored` (also `name{subsection.0.0.1}`, `name{exbm...}`, `name{equation...}`).
- **Symptom:** clicking "Ex 1" or an equation number in a later assignment jumps to the first one.
- **Fix (in `envExercise.sty`, `envEquation.sty`, `setassignment.cls`):** link targets include the assignment (and section).
- **Check:** after a full compile the log should contain **0** lines with `same identifier`.

#### E-12 · `toc=true` does nothing — ✅ Fixed (with `\AssignmentsAsSections`)
- **Look for:** assignments missing from the TOC and the PDF sidebar.
- **Cause:** the class tested the key with `\ifstrequal`, which never expands it.
- **Fix:** `\AssignmentsAsSections` in `main.tex`; the old code path (switch off) is unchanged.

#### E-13 · `\appendix` in an assignment changes the rest of the binder — ✅ Fixed
- **Look for:** chapters of later courses lettered **A, B** instead of 1, 2; numbering restarts.
- **Fix (in `setassignment.cls`):** inside an assignment `\appendix` only letters that assignment's following `\section`s.

#### E-14 · Equations numbered (0.1) / equation link to the wrong place — ✅ Fixed
- **Look for:** `(0.1)` in the PDF; clicking `(1)` opens another assignment.
- **Fix:** use the `eq` environment (`sty/docEnv/envEquation.sty`); numbering restarts per assignment with unique links.

#### E-15 · `\cref` gives the wrong text — ✅ Fixed

| What you saw | Where | Cause |
|---|---|---|
| `?? 1` | `\cref` to an example | name registered too late (`\AtBeginDocument`) |
| `definicion 1` | `\cref` to a definition | name taken from `\newtheorem{defn}{Definicion}` |
| `?? 1?? 2` | `\cref` to several theorems | plural never defined |
| `section A.3`, `Theorems A.3 to 2` | manual numbers `[A.3]` | manual numbers had no type of their own |
| `1` instead of `Theorem 1` | `\autoref` | `\thmautorefname` etc. missing |

#### E-16 · `\nameref` prints nothing — ✅ Fixed
- **Where:** examples, definitions, theorems, lemmas, corollaries, propositions.

#### E-17 · Secondhand source listed under *References* — ✅ Fixed
- **Look for:** an entry from `secondary.bib` under *References* instead of *Cited indirectly*.
- **When:** the entry already had its own `keywords = {...}`.
- **Fix (in `sty/citeTools.sty`):** biber source map uses `overwrite`.
- **Check:** in the `.bbl`, the entry shows `\keyw{...,secondary}`.

#### E-18 · Chapter and its assignments on the same outline level — ✅ Fixed
- **Look for:** under a `\chapter`, assignments shown beside the chapter instead of inside it.
- **Fix (in `setassignment.cls`, `envExercise.sty`):** after `\chapter`, assignments move one level down and are numbered per chapter (1.1, 2.1).

#### E-19 · `??` for an assignment reference — 🔧 Your action
- **Cause:** the assignment has `toc=false`, has no `label=...`, or `\AssignmentsAsSections` is not in `main.tex`.
- **Fix:** `toc=true, label=asg:...` and the switch in `main.tex`.

#### E-20 · `??` when compiling a course or chapter alone — 🔧 Expected
- **Cause:** the reference points to something in another course/chapter, which is not in that document.
- **Check:** compile `main.tex`; if it resolves there, it is not an error.

#### E-21 · `??` / `?` right after editing — 🔧 Your action
- **Look for:** `LaTeX Warning: Reference '...' on page N undefined`.
- **Fix:** compile twice (labels are written on the first run, read on the second).

#### E-22 · Citations not resolved — 🔧 Your action
- **Look for:** `Citation 'X' undefined`; the key appears in bold in the PDF.
- **Fix:** `pdflatex` → `biber <file>` → `pdflatex` → `pdflatex` (run biber on the file you compiled).
- If it persists: is the key in `reference.bib` / `secondary.bib`? Each key in only **one** of the two.

#### E-23 · `exlist=true` shows nothing — ⏳ Open
- **Causes:** same `\ifstrequal` bug as E-12; no `\pagestyle{fancy}`; the list is cleared at each assignment.

### G3 — Cosmetic

#### E-24 · Empty "Cited indirectly" heading — ✅ Fixed
#### E-25 · Bookmark "Ex 2" nested inside "Ex 1" — ✅ Fixed
#### E-26 · Line numbers copied together with code — ✅ Fixed
- Works in Adobe, Chrome/Edge, Firefox, Okular; some light viewers ignore it (then use `numbers=none`).

#### E-27 · Exercises without names in TOC / sidebar — 🔧 Your action
- **Look for:** `Ex 1:` with nothing after it.
- **Cause:** `\subsection[]{Title}` — the empty `[]` sets an empty short name.
- **Fix:** `\subsection{Title}` or `\subsection[Short]{Title}`.

#### E-28 · Placeholder text in the sidebar — 🔧 Your action
- **Look for:** `This appears on the Table of contents.`
- **Fix:** set a real `toctitle={...}` or delete that line in the assignment's options.

#### E-29 · `\newpage` has no effect / empty first page — 🔧 Your action
- **Cause:** `\newpage` placed **before** `\chapter` (which starts its own page).
- **Fix:** put it after `\chapter{...}`, e.g. `\IfInBinderTF{\newpage}{}`.

#### E-30 · Compile is slow — 🔧 Your action
- **Not** caused by references (they cost microseconds).
- **Check:** editor deletes aux files or runs biber every time; LuaLaTeX instead of pdfLaTeX (first LuaLaTeX run builds a font cache); a `!` error the editor is waiting on (see E-03).
- **Fix:** use `latexmk` / pdfLaTeX; compile only the course/chapter you work on.

---

## Grading a new error

Copy this when you find one:

```markdown
#### E-xx · <short name> — <✅ Fixed | 🔧 Your action | ⏳ Open>
- **Grade:** G1 / G2 / G3
- **Look for:** <exact log line, or what you see in the PDF>
- **When:** <which file you compiled; which command/environment>
- **Cause:**
- **Fix:**
- **Check:** <how to confirm it's gone>
```
