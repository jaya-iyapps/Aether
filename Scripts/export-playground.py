"""Package only the reviewed app sources for Swift Playground on iPad."""
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(__file__).resolve().parents[1]
sources = [
    "Sources/Aether/AetherApp.swift",
    "Sources/Aether/NotebookView.swift",
    "Sources/Aether/Session.swift",
    "Sources/AetherCore/Catalog.swift",
    "Sources/AetherCore/LibraryStore.swift",
]
output = root / "dist" / "Aether.swiftpm.zip"
output.parent.mkdir(exist_ok=True)
with ZipFile(output, "w", compression=ZIP_DEFLATED) as archive:
    archive.write(root / "Scripts/Playground.swift", "Aether.swiftpm/Package.swift")
    for source in sources:
        path = root / source
        if path.resolve() != path:
            raise ValueError(f"Refusing to package a symlink: {source}")
        archive.write(path, f"Aether.swiftpm/{path.name}")
print(output)
