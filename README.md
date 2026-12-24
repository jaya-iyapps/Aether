# Aether

> Think. Write. Remember.

Aether is a personal, offline-first AI notebook for iPad. The first workflow
is writing with Apple Pencil and organizing pages into notebooks and folders.
The longer-term goals include PDF annotation, audio, AI summaries, flashcards
and a personal knowledge graph.

## Development

The SwiftUI and PencilKit app targets iPadOS 17 or later. The Swift core
runs on Linux. Device compilation, signing and Apple Pencil behavior still
need validation. Use sample notes during development.

- [Vision](Docs/Vision.md) and [recovered requirements](Docs/Requirements.md)
- [Architecture](Docs/Architecture.md) and [local storage](Docs/Database.md)
- [Proposed roadmap](Docs/Roadmap.md)
- [Linux setup, xtool limits and iPad checks](Docs/Development.md)

Run `swift test` for the portable core. Run `python3 Scripts/export-playground.py`
to create a source archive for Swift Playground on the iPad.
