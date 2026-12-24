# Requirements

## Recovered scope

The README at `25ad3c6` is the original source. The five documents under
`Docs/` were empty at that revision. It describes an offline-first iPad
notebook with local storage, fast Apple Pencil input, notebooks and folders,
PDF annotation, AI summaries, generated flashcards and a personal knowledge
graph. The vision also mentions audio.

It names Swift, SwiftUI, PencilKit, SwiftData, PDFKit, Vision and eventually
Core ML. It specifies no schema, release sequence, minimum OS or AI provider.

## First milestone acceptance criteria

These are proposed implementation decisions for the M1 iPad Air.

- Create a named notebook, optionally in a folder, without network access.
- Start with one blank page. Add pages, switch between them and return to
  earlier ink without mixing pages.
- Write with Apple Pencil, erase, undo and redo. Allow finger drawing for testing.
- Preserve pages, titles and ink across backgrounding and relaunch.
- Show read and write failures. Never silently reset unreadable content.

Device acceptance requires a real iPad run. Linux tests cover portable logic.
