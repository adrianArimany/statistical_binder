# Binders inside binders — worked example

```
main.tex                      whole binder (shared appendix + every course)

├── 00_courses/
│   ├── courseA/binder.tex                sub-binder: Statistics only
│   |   ├── homework1/
│   │       ├── assigment1.tex        homework (compiles on its own)
│   │       ├── assigment2.tex
│   │       └── figures/
│   |   └── Review/Review1.tex
|   ├── courseB/binder.tex               a course split into CHAPTERS
│       ├── chapter1/subbinder.tex       \chapter{name of chapter}         
│       |   └── Homework1/hw1.tex        (replace with yours)
│       └── chapter2/subbinder.tex       \chapter{name of chapter}
│           └── Homework2/hw2.tex       
├── 0_preperation/                     global results regardless of course
├── reference.bib / secondary.bib       
└── sty/binderTools.sty           the nesting helpers (full manual inside)
```

## Compile any level
Open the file you want and compile it from ITS folder:

| You compile | You get |
|---|---|
| `main.tex` | everything, one bibliography at the end |
| `courseA/binder.tex` | only courseA (own contents page + bibliography) |
| `coourseB/chapter2/binder.tex` | only that chapter |
| `courseA/homework/assigment3.tex` | only that homework |

With citations: `pdflatex <file>` → `biber <file>` → `pdflatex <file>` twice.

## Add a homework to a course
1. Create `courseA/homework/hw5.tex`:
   ```latex
   \documentclass[../../main.tex]{subfiles}   % 2 folders below main.tex
   \begin{document}
   \begin{assignment}[title={Homework 2.1}, toc=true, label=asg:stats-hw21]
   ...
   \end{assignment}
   \BinderBibliography
   \end{document}
   ```
2. Add `\subfile{homework/hw5}` to `courseA/binder.tex`.

## Add a course
1. Copy `courseB/` to `NewCourse/`, change the `\part{...}` title in its `binder.tex`.
2. Add `\subfile{NewCourse/binder}` to `main.tex`.

## Split a course into chapters
1. Make a folder per chapter, e.g. `00_course/courseB/chapter1/`, with a `binder.tex`:
   ```latex
   \documentclass[../../../main.tex]{subfiles}   % 3 folders below main.tex
   \begin{document}
   \chapter{Name of the chapter}
   \IfBinderTop{\tableofcontents}
   \subfile{homework/hw1}
   \BinderBibliography
   \end{document}
   ```
2. In the course's `binder.tex`, pull in the chapters: `\subfile{chapter1/binder}`.
3. Homework files inside a chapter are one folder deeper: `\documentclass[../../../main.tex]{subfiles}`.

What happens automatically after a `\chapter` (until the next `\part`):

| Level in contents / PDF sidebar | Course without chapters | Course with chapters |
|---|---|---|
| part | course | course |
| chapter | assignment (1, 2, 3, ...) | chapter (1, 2, ...) |
| section | the assignment's \section's / exercises | assignment, numbered per chapter (1.1, 1.2, 2.1, ...) |
| subsection | exercises under a \section | the assignment's \section's / exercises |
| subsubsection | — | exercises under a \section |

Courses with and without chapters can be mixed in the same binder.
`\cref{asg:...}` prints "assignment 2.1" for an assignment inside a chapter.

## Rules of thumb
* The `[...]` in `\documentclass[../../main.tex]{subfiles}` is the path from that file to `main.tex`.
* Figures/code: path relative to the file, wrapped in `\subfix`:
  `\includegraphics{\subfix{figures/plot.pdf}}`
* End every subfile with `\BinderBibliography` (prints only when that file is the one compiled).
* References to OTHER courses resolve only in `main.tex`; compiled alone they show `??`.
* `\include` can't be nested — use `\subfile` for anything inside a sub-binder.
* `\appendix` inside an assignment only letters that assignment's following `\section`s
  (A, B, ...); it no longer turns the chapters of the rest of the binder into letters.
* `assignments/` still holds your other, not-yet-moved homework files (unchanged).
