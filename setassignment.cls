\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{setassignment}[2025/07/09 Academic Binder Class for Mathematics Courses]

%_____________________________________________________________%
\LoadClass[11pt]{report} %The text size, and report format
\errorcontextlines=999

%_____________________________________________________________%
\RequirePackage{sty/packages} %Global Packages being used in the document
\RequirePackage{sty/macros} %Personal Global Macros
\RequirePackage{sty/baseEnv} %Calls for mathetical Enviroments that are used in document.
\RequirePackage{sty/bodyEnv} %Call for body related in the document.

%_____________________________________________________________%

%Defines the maximum number of coloumns in a matrix command.
\setcounter{MaxMatrixCols}{20}
% =========================
% Assignment environment (key-value authoring)
% =========================
%\makeatletter

% === Global Metadata ===
\gdef\@studentname{Adrian Arimany}
\gdef\@carnet{211063}
\gdef\@course{Exponential Families}
\gdef\@duedate{}
\gdef\@assignmenttitle{}


% Defaults for keys
\def\asgn@header{HeaderA}
\def\asgn@body{BodyB}
\def\asgn@title{}
\def\asgn@duedate{}
%\def\studentname{}
\def\asgn@course{}
\def\asgn@carnet{}
\def\asgn@toc{false}
\def\asgn@toctitle{}
\def\asgn@exlist{false}
\def\asgn@topics{}
\def\asgn@label{}

% ---- Assignments as top-level entries (opt-in, see \AssignmentsAsSections) ----
% Put \AssignmentsAsSections in main.tex (preamble) to make the title of
% every assignment with toc=true the top level of the document structure:
%   * numbered 1, 2, 3, ... with its own counter (\appendix etc. can't reset it)
%   * top-level PDF bookmark and table-of-contents entry; the assignment's own
%     \section's and its exercises are nested BELOW it
%   * \section numbering restarts in every assignment (1, 2, ...)
%   * can be referenced:  label=asg:hw13  ->  \cref{asg:hw13}, \nameref{asg:hw13}
% The title is NOT printed a second time: the header already shows it.
\newcounter{assignment}
\newif\ifasgn@assections \asgn@assectionsfalse
\newcommand{\AssignmentsAsSections}{%
  \asgn@assectionstrue
  \renewcommand{\thesection}{\arabic{section}}% "1" instead of report's "0.1"
  % one level deeper is possible when a course has chapters: show it in the
  % contents and in the PDF bookmarks too
  \setcounter{tocdepth}{3}%
  \hypersetup{bookmarksdepth=4}%
  % sections restart per assignment -> keep their link targets unique
  \AtBeginDocument{%
    \renewcommand{\theHsection}{asg\arabic{ex@asgn}.\arabic{section}}%
    % bookmark level of subsections/exercises: directly under the assignment
    % (level 1) when it has no \section yet, under the \section (level 2) otherwise
    \def\toclevel@subsection{\ifnum\value{section}>\z@ 2\else 1\fi}%
  }%
}
% names used by \cref / \Cref for assignment labels (cleveref is already loaded)
\crefname{assignment}{assignment}{assignments}

% ---- Chapters above assignments (automatic, with \AssignmentsAsSections) ----
% Outline levels of report:  part > chapter > section > subsection > ...
% Without chapters:  \part = course, assignment = chapter level.
% After a \chapter (until the next \part), every assignment moves ONE level
% down: \part = course, \chapter = chapter, assignment = section level, and
% everything inside the assignment (its \section's, its exercises) also one
% level down, in the table of contents and in the PDF bookmarks.
% Such assignments are numbered per chapter: 2.1, 2.2, ... (chapter.number).
\newif\ifasgn@inchapter \asgn@inchapterfalse
\pretocmd{\chapter}{\global\asgn@inchaptertrue}{}{\ClassWarning{setassignment}{could not patch \string\chapter}}
\pretocmd{\part}{\global\asgn@inchapterfalse}{}{\ClassWarning{setassignment}{could not patch \string\part}}

\newcounter{asgnch}[chapter]% assignments inside a chapter
\renewcommand{\theasgnch}{\thechapter.\arabic{asgnch}}
\renewcommand{\theHasgnch}{\arabic{chapter}.\arabic{asgnch}}% unique link targets (hyperref creates the macro)
\crefname{asgnch}{assignment}{assignments}
\Crefname{asgnch}{Assignment}{Assignments}
\providecommand{\asgnchautorefname}{Assignment}
\providecommand{\assignmentautorefname}{Assignment}

% 0 normally, 1 inside an assignment that is inside a chapter
\def\asgn@leveloffset{0}

% one-level-down types for the table of contents and bookmarks
\def\asgn@down@chapter{asgnI}
\def\asgn@down@section{asgnII}
\def\asgn@down@subsection{\ifnum\value{section}>\z@ asgnIII\else asgnII\fi}% exercises: under a \section or directly under the assignment
\def\asgn@down@subsubsection{asgnIV}
\def\toclevel@asgnI{1}   \def\l@asgnI{\l@section}
\def\toclevel@asgnII{2}  \def\l@asgnII{\l@subsection}
\def\toclevel@asgnIII{3} \def\l@asgnIII{\l@subsubsection}
\def\toclevel@asgnIV{4}  \def\l@asgnIV{\l@paragraph}

% installed locally (inside the assignment) when it sits in a chapter
\newcommand{\asgn@shiftcontents}{%
  \def\asgn@leveloffset{1}%
  \let\asgn@origaddcontentsline\addcontentsline
  \renewcommand{\addcontentsline}[3]{%
    \ifstrequal{##1}{toc}{%
      \ifcsname asgn@down@##2\endcsname
        \begingroup\edef\x{\endgroup
          \noexpand\asgn@origaddcontentsline{##1}{\csname asgn@down@##2\endcsname}}\x{##3}%
      \else
        \asgn@origaddcontentsline{##1}{##2}{##3}%
      \fi
    }{\asgn@origaddcontentsline{##1}{##2}{##3}}%
  }%
}
\Crefname{assignment}{Assignment}{Assignments}

% Keys
\define@key{asgn}{header}{\def\asgn@header{#1}}
\define@key{asgn}{body}{\def\asgn@body{#1}}
\define@key{asgn}{title}{\def\asgn@title{#1}}
\define@key{asgn}{duedate}{\def\asgn@duedate{#1}}
\define@key{asgn}{studentname}{\def\asgn@studentname{#1}}
\define@key{asgn}{course}{\def\asgn@course{#1}}
\define@key{asgn}{carnet}{\def\asgn@carnet{#1}}
\define@key{asgn}{toc}{\def\asgn@toc{#1}}
\define@key{asgn}{toctitle}{\def\asgn@toctitle{#1}}
\define@key{asgn}{exlist}{\def\asgn@exlist{#1}}
\define@key{asgn}{label}{\def\asgn@label{#1}} % label for \cref/\nameref (with \AssignmentsAsSections)
\define@key{asgn}{topics}{\def\asgn@topics{#1}} % comma list, used by HeaderB (ignored by other headers)

%_____________List of Exercises________________________%

% --- Exercise list header toggle (fancyhdr) ---
\makeatletter

% Save/restore a few header-related settings
\newcommand{\AsgnExlistOn}{%
  \fancyhead[C]{\footnotesize Ejercicios:\ \ExerciseHeaderList}%
}

\newcommand{\AsgnExlistOff}{%
  \fancyhead[C]{}%
}

\makeatother

% --- Custom Table of Contents Layout ---
\makeatletter

\renewcommand{\tableofcontents}{%
  \vspace*{-1cm}
  \noindent
  \begin{minipage}[t]{0.5\textwidth}
    \textbf{Name:} \@studentname \\
    \textbf{Date:} \today
  \end{minipage}%
  \begin{minipage}[t]{0.5\textwidth}
    \raggedleft
    \textbf{Course:} \@course
  \end{minipage}

  \vspace{1.5em}
  \begin{center}
    {\Large \bfseries Tabla de Contenidos}
  \end{center}
  \vspace{1em}

  \@starttoc{toc}
}

\makeatother







\makeatletter 
% Assignment environment: key-value options.
% The body is NOT captured as an argument (no +b), so verbatim content
% such as lstlisting / verbatim works inside an assignment.
\NewDocumentEnvironment{assignment}{O{}}{%
  \begingroup



  % 1) reset defaults
  \def\asgn@header{HeaderA}%
  \def\asgn@body{BodyB}%
  \def\asgn@title{}%
  \def\asgn@duedate{}%
  \def\asgn@studentname{}%
  \def\asgn@course{}%
  \def\asgn@carnet{}%
  \def\asgn@toc{false}%
  \def\asgn@toctitle{}%
  \def\asgn@exlist{false}%
  \def\asgn@topics{}%
  \def\asgn@label{}%

  % 2) parse keys
  \setkeys{asgn}{#1}%

  % 3) apply metadata (for header)
  \ifx\asgn@title\@empty\else \gdef\@assignmenttitle{\asgn@title}\fi
  \ifx\asgn@duedate\@empty\else \gdef\@duedate{\asgn@duedate}\fi
  \ifx\asgn@studentname\@empty\else \gdef\@studentname{\asgn@studentname}\fi
  \ifx\asgn@course\@empty\else  \gdef\@course{\asgn@course}\fi
  \ifx\asgn@carnet\@empty\else  \gdef\@carnet{\asgn@carnet}\fi

   % 4) reset exercise list per assignment
  \ResetEjercicios

  % 4a) \appendix inside an assignment only affects that assignment: its
  %     following \section's are lettered A, B, ... (an annex). report's own
  %     \appendix would switch ALL later chapters of the binder to letters.
  \renewcommand{\appendix}{\par\setcounter{section}{0}\renewcommand{\thesection}{\Alph{section}}}%

  % 4b) the assignment as a real section (only with \AssignmentsAsSections,
  %     and only for assignments with toc=true; toc=false ones, e.g. the
  %     appendix sheets, are left exactly as before)
  \ifasgn@assections\ifdefstring{\asgn@toc}{true}{%
    \ifasgn@inchapter
      \refstepcounter{asgnch}% number (chapter.n) + hyperlink anchor
      \edef\asgn@num{\theasgnch}%
      \asgn@shiftcontents%   everything of this assignment one level down
    \else
      \refstepcounter{assignment}% number + hyperlink anchor
      \edef\asgn@num{\theassignment}%
    \fi
    \setcounter{section}{0}%     the assignment's own \section's start at 1
    \ifx\asgn@toctitle\@empty
      \ifx\asgn@title\@empty \def\asgn@sectitle{Assignment \asgn@num}%
      \else \let\asgn@sectitle\asgn@title \fi
    \else
      \let\asgn@sectitle\asgn@toctitle
    \fi
    \protected@edef\@currentlabelname{\asgn@sectitle}% for \nameref
    \addcontentsline{toc}{chapter}{\protect\numberline{\asgn@num}\asgn@sectitle}% TOC + bookmark (top level)
    \ifx\asgn@label\@empty\else \label{\asgn@label}\fi% cleveref type 'assignment' -> "assignment 1" 
  }{}\fi

  
 
  
  % 5) load header/body packages once
  \input{design/header/\asgn@header.tex}%
  \csname use\asgn@header\endcsname

  




  % 7) enable/disable the running exercise list header (NO duplicates)
  \ifstrequal{\asgn@exlist}{true}{\AsgnExlistOn}{\AsgnExlistOff}%


  % 7) your manual header block (once)
  %really unnecessary.
  %\setassignmentmanualheader
  %\vspace{0.5em}
  %\noindent\rule{\textwidth}{0.5pt}\par 

 % 8) ToC entry if requested (skipped in section mode: 4b already added one)
  \ifasgn@assections\else
  \ifstrequal{\asgn@toc}{true}{%
    \ifx\asgn@toctitle\@empty
      \addcontentsline{toc}{chapter}{\asgn@title}%
    \else
      \addcontentsline{toc}{chapter}{\asgn@toctitle}%
    \fi
  }{}%
  \fi

  
  % 9) BODY begin layour
  \input{design/body/\asgn@body.tex}%
  \@ifundefined{use\asgn@body begin}{}{%
    \csname use\asgn@body begin\endcsname
  }%

    
  % 10) Body content follows directly (not captured)
}{
 % 11) BODY end hook
  \@ifundefined{use\asgn@body end}{}{%
    \csname use\asgn@body end\endcsname
  }%


  % 12) turn off exercise header so it does NOT leak to next assignment
  %\ifstrequal{\asgn@exlist}{true}{\AsgnExlistOff}{}%


\AsgnExlistOff

\endgroup
}

\makeatother
%_____________________________________________________________%




% --- Custom For two coloumn content ---
% \newcommand{\twoColumn}[2]{%
%   \noindent
%   \begin{minipage}[t]{\leftColumnWidth}
%     \raggedright
%     \small
%     #1
%   \end{minipage}%
%   \hspace{\columnGap}%
%   \begin{minipage}[t]{\rightColumnWidth}
%     \raggedright
%     \small
%     #2
%   \end{minipage}%
%   \normalsize
% }