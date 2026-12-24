# Local storage, version 1

Under the app's Application Support directory, `Aether/` holds these files.

| Path | Contents |
| --- | --- |
| `catalog.json` | Schema version and ordered arrays of folders and notebooks |
| `<page UUID>.pkdrawing` | One PencilKit drawing, or zero bytes for a new page |

Folders have a stable UUID and name. Each notebook has a UUID, title,
optional folder ID and at least one ordered page UUID. A missing folder ID
means the notebook is unfiled. Titles are never used as paths.

Create a new blank page file before publishing the corresponding catalog
change. Replace the catalog atomically. An interrupted creation may leave
an unreferenced file. Do not automatically discard those files. Save ink
by atomic replacement of only its own page file.

Refuse unknown schema versions, broken references, duplicate identifiers
and unreadable data. An empty folder is a new library. A missing catalog
beside existing drawing files requires recovery. Atomic replacement does
not provide backups. Use sample notes until backup and restore are tested.
