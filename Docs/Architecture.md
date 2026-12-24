# Architecture

Aether is an iPad app with a portable Swift core. The proposed minimum is
iPadOS 17. The first device for acceptance is the M1 iPad Air.

- **AetherCore** contains the folder, notebook and page catalog, validation
  and local file operations. Foundation is the only dependency. Tests can
  use throwaway directories on Linux.
- **Aether** is the xtool library product with a SwiftUI app entry point.
  One library session owns selection and pending edits. SwiftUI presents
  the library, notebook and page controls. A UIKit adapter hosts a native
  PencilKit canvas and reports changes tagged with the page ID.
- **Storage** lives in Application Support. Store drawing bytes separately
  from metadata to avoid rewriting the entire library on every stroke.
  See [the file format](Database.md).

Preserve the original SwiftData goal. xtool's [macro support table](https://github.com/xtool-org/OpenAppleMacros)
lists SwiftData's `@Model` as unsupported. For now, keep persistence behind
the core's store API. Before switching stores, test migration on a copy and
verify page counts, ordering, identifiers and drawing bytes.

PDFKit, audio, Vision and on-device models belong in separate features as
they are introduced. Keep derived material linked to source page IDs.
No network, cloud account or analytics is required by the first milestone.
