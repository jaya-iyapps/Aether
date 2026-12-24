import Foundation

/// A single writer owns the catalog. The app shares it across all views.
public final class LibraryStore {
    private let directory: URL
    private let index: URL
    public private(set) var catalog: Catalog

    public init(directory: URL) throws {
        self.directory = directory
        index = directory.appendingPathComponent("catalog.json")
        let files = FileManager.default
        try files.createDirectory(at: directory, withIntermediateDirectories: true)
        let entries = try files.contentsOfDirectory(atPath: directory.path)
        if entries.contains(index.lastPathComponent) {
            catalog = try JSONDecoder().decode(Catalog.self, from: Data(contentsOf: index))
            try catalog.validate()
        } else {
            guard !entries.contains(where: { $0.hasSuffix(".pkdrawing") }) else {
                throw LibraryError.missingCatalog
            }
            catalog = .empty
        }
    }

    @discardableResult
    public func addFolder(named name: String) throws -> Folder {
        let name = try clean(name)
        guard !catalog.folders.contains(where: { $0.name.caseInsensitiveCompare(name) == .orderedSame })
        else { throw LibraryError.duplicateFolder }
        let folder = Folder(id: UUID(), name: name)
        var next = catalog
        next.folders.append(folder)
        try commit(next)
        return folder
    }

    @discardableResult
    public func addNotebook(named title: String, in folder: UUID? = nil) throws -> Notebook {
        if let folder, !catalog.folders.contains(where: { $0.id == folder }) {
            throw LibraryError.unknownFolder
        }
        let page = UUID()
        let book = Notebook(id: UUID(), title: try clean(title), folderID: folder, pages: [page])
        var next = catalog
        next.notebooks.append(book)
        try commit(next, newPage: page)
        return book
    }

    @discardableResult
    public func addPage(to notebook: UUID) throws -> UUID {
        guard let position = catalog.notebooks.firstIndex(where: { $0.id == notebook })
        else { throw LibraryError.unknownNotebook }
        let page = UUID()
        var next = catalog
        next.notebooks[position].pages.append(page)
        try commit(next, newPage: page)
        return page
    }

    public func drawing(for page: UUID) throws -> Data {
        try Data(contentsOf: existingPage(page))
    }

    public func save(_ data: Data, for page: UUID) throws {
        guard !data.isEmpty else { throw LibraryError.emptyDrawing }
        try data.write(to: existingPage(page), options: .atomic)
    }

    private func existingPage(_ id: UUID) throws -> URL {
        guard catalog.notebooks.contains(where: { $0.pages.contains(id) })
        else { throw LibraryError.unknownPage }
        let url = pageURL(id)
        guard FileManager.default.fileExists(atPath: url.path) else { throw LibraryError.unknownPage }
        return url
    }

    private func pageURL(_ id: UUID) -> URL {
        directory.appendingPathComponent(id.uuidString).appendingPathExtension("pkdrawing")
    }

    private func clean(_ name: String) throws -> String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw LibraryError.emptyName }
        return trimmed
    }

    private func commit(_ next: Catalog, newPage: UUID? = nil) throws {
        try next.validate()
        let encoded = try JSONEncoder().encode(next)
        if let newPage {
            try Data().write(to: pageURL(newPage), options: .withoutOverwriting)
        }
        do {
            try encoded.write(to: index, options: .atomic)
        } catch {
            if let newPage { try? FileManager.default.removeItem(at: pageURL(newPage)) }
            throw error
        }
        catalog = next
    }
}
