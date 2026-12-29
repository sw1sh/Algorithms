#!/usr/bin/env wolframscript
(* Build the Wolfram/Algorithms documentation notebooks from the markdown under docs/ with
   PacletPage. The markdown is the source; the notebooks are generated and gitignored.

       wolframscript -f scripts/build_docs.wls               every page and the definition notebook
       wolframscript -f scripts/build_docs.wls PageName ...  these pages alone, by base name
       wolframscript -f scripts/build_docs.wls --no-cache    evaluate every example again

   Unchanged pages come from the cache in Algorithms/build/cache. A whole build converts the pages
   that time nothing on PACLETPAGE_PARALLEL kernels (4), then the others one at a time. Run one
   build at a time: two processes would remove each other's pages from the cache. *)

Get[FileNameJoin[{DirectoryName[$InputFileName], "pacletpage.wl"}]]

Print["PacletPage ", loadPacletPage[]]

buildDocumentation[]
