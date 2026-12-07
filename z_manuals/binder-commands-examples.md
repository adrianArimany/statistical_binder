# Binder commands — where and how to use them

All commands come from `sty/binderTools.sty` (loaded in `main.tex`).

| Command | Does `<A>` when … | Does `<B>` when … |
|---|---|---|
| `\IfBinderTop{<A>}` | this file is the one being compiled | — (nothing otherwise) |
| `\IfBinderTopTF{<A>}{<B>}` | this file is the one being compiled | this file was pulled into a bigger binder with `\subfile` |
| `\IfInBinderTF{<A>}{<B>}` | this file was pulled into a bigger binder | this file is the one being compiled *(same test, arguments swapped)* |
| `\IfMainTF{<A>}{<B>}` | you are compiling `main.tex` | you are compiling a sub-binder or a single homework |
| `\BinderBibliography` | prints the bibliography only if this file is the one being compiled | — |

> **Rule of thumb**
> `\IfBinderTopTF` / `\IfInBinderTF` look at **where this file sits** (alone or inside something).
> `\IfMainTF` looks at **what you pressed compile on** (`main.tex` or not).

Example layout used below:

```
main.tex
├── 00_course
    ├── courseA/binder.tex              Compiles all about course A 
    │    └── chapter1/subbinder.tex     Compiles only about chapter 1          │         └── homework/hw1.tex      Compiles only hw1 from chapter 1
    │         └── theory/theorems.tex
    .
    .
    .
    │   └── chapter2/subbinder.tex      Compiles only about chapter 2
    │         └── homework/hw1.tex      Compiles only hw1 from chapter 2
```

---

## 1. `main.tex` — the whole binder

`main.tex` is never inside anything, so here `\IfBinderTopTF` is always "top" and
`\IfMainTF` is always "main". The tests are useful in the **files below** it; in
`main.tex` you only decide what goes between the courses.

```latex
% ... preamble (unchanged): \usepackage{sty/binderTools}, \addbibresource{\subfix{...}}, ...

\begin{document}

\tableofcontents 

% ---------- Shared material ----------
\include{0_preperation/definition}
\include{0_preperation/propositions}
\include{0_preperation/theorem}

% ---------- Courses ----------
\subfile{00_course/courseA/binder}
\IfMainTF{\clearpage}{}        % (always true here) a page break between courses
\subfile{00_course/courseB/binder}

% One bibliography for the whole binder. Plain command here: main.tex is
% always the top, the sub-binders' \BinderBibliography stay silent.
\printbibliographysplit

\end{document}
```

---

## 2. `../courseA/binder.tex` — a course (binder)

```latex
\documentclass[../../main.tex]{subfiles}   % 2 folder below main.tex
\begin{document}

\part{Name of the Course}

% contents page only when you compile THIS course on its own
\IfBinderTop{\tableofcontents}

% a note that only appears when this course is compiled on its own
\IfMainTF{}{\noindent\textit{Compiled on its own: 'Course Name' only.}}

\subfile{chapter1/binder}

% page break between the chapters, EXCEPT when compiling main.tex
\IfMainTF{}{\newpage}

\subfile{chapter2/binder}

% bibliography only when this course is the document being compiled
\BinderBibliography
\end{document}
```

| You compile | Contents page | Note | Page break between chapters | Bibliography |
|---|---|---|---|---|
| `main.tex` | — | — | — | — (main.tex prints it) |
| `courseA/binder.tex` | ✔ | ✔ | ✔ | ✔ |

---

## 3. `../courseA/chapter1/subbinder.tex` — a chapter from a course.

```latex
\documentclass[../../../main.tex]{subfiles}   % 3 folders below main.tex
\begin{document}

\chapter{Name of chapter}

\IfBinderTop{\tableofcontents}

% only when you compile THIS chapter alone (not inside the course, not in main)
\IfBinderTopTF{\noindent\textit{Compiles only 'Chapter Name'}}{}

% homework on its own page after the chapter heading, but only when the
% chapter is part of a binder (the course or main.tex)
\IfSubBinderTF{}{\newpage}

\subfile{homework/hw1}

\BinderBibliography
\end{document}
```

| You compile | Contents page | "Draft" note | `\IfInBinderTF{\newpage}{}` | Bibliography |
|---|---|---|---|---|
| `main.tex` | — | — | new page | — |
| `../courseA/binder.tex` | — | — | new page | — (the course prints it) |
| `../courseA/chapter1/subbinder.tex` | ✔ | ✔ | — | ✔ |

**Page break after the chapter heading — the three options compared:**

| You compile | `\IfInBinderTF{\newpage}{}` | `\IfMainTF{}{\newpage}` | `\IfMainTF{}{\IfInBinderTF{\newpage}{}}` |
|---|---|---|---|
| `main.tex` | new page | — | — |
| the course | new page | new page | new page |
| the chapter alone | — | new page | — |
| *in words* | "whenever it's part of a binder" | "unless compiling main.tex" | "only when compiling the course" |

Put the `\newpage` **after** `\chapter{...}`: `\chapter` already starts a new page
itself, so a `\newpage` before it does nothing useful (and in the chapter
compiled alone it can leave an empty first page).

---

## 4. A homework file (same idea, one level deeper)

```latex
\documentclass[../../main.tex]{subfiles}   % 2 folders below main.tex
\begin{document}

% start on a new page whenever the homework is part of ANY binder,
% but not when you compile the homework alone
\IfBinderTopTF{}{\newpage}

\begin{assignment}[title={Title}, toc=true, label=asg:qf-hw1]
  ...
\end{assignment}

\BinderBibliography
\end{document}
```

Note that running an individual assigment the compiler only treats it as 2 folders below main.tex, even so in the tree it shows otherwise.

| You compile | `\IfBinderTopTF{}{\newpage}` | `\IfMainTF{}{\newpage}` |
|---|---|---|
| `main.tex` | new page | — |
| the course or the chapter | new page | new page |
| the homework alone | — | new page |

---

## Choosing between the two

* "New page **unless the homework is compiled on its own**" → `\IfInBinderTF{\newpage}{}` (or `\IfBinderTopTF{}{\newpage}`)
* "New page **unless I'm compiling `main.tex`**" → `\IfMainTF{}{\newpage}`
* "Something **only for a quick draft of this one file**" → `\IfBinderTopTF{<draft stuff>}{}`
* "Something **only in the full binder**" → `\IfMainTF{<full-binder stuff>}{}`