import Foundation
import Testing
@testable import AetherCore

private func withLibrary(_ body: (LibraryStore, URL) throws -> Void) throws {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: url) }
    try body(LibraryStore(directory: url), url)
}

@Test func restoresFoldersBooksAndInkAfterRestart() throws {
    try withLibrary { store, url in
        let folder = try store.addFolder(named: "  Study  ")
        let book = try store.addNotebook(named: "  Biology\n", in: folder.id)
        let first = try #require(book.pages.first)
        #expect(try store.drawing(for: first).isEmpty)
        try store.save(Data([1, 2]), for: first)
        let second = try store.addPage(to: book.id)
        try store.save(Data([3]), for: second)
        try store.save(Data([4]), for: first)
        let other = try store.addNotebook(named: "Biology")
        let reopened = try LibraryStore(directory: url)
        #expect(reopened.catalog.folders.first?.name == "Study")
        #expect(reopened.catalog.notebooks.first?.title == "Biology")
        #expect(reopened.catalog.notebooks.first?.folderID == folder.id)
        #expect(reopened.catalog.notebooks.first?.pages == [first, second])
        #expect(reopened.catalog.notebooks.last == other)
        #expect(try reopened.drawing(for: first) == Data([4]))
        #expect(try reopened.drawing(for: second) == Data([3]))
        #expect(try reopened.drawing(for: other.pages[0]).isEmpty)
    }
}

@Test func rejectsBadInputWithoutChangingCatalog() throws {
    try withLibrary { store, url in
        try store.addFolder(named: "Work")
        let original = store.catalog
        #expect(throws: LibraryError.emptyName) { try store.addNotebook(named: " \n") }
        #expect(throws: LibraryError.duplicateFolder) { try store.addFolder(named: " work ") }
        #expect(throws: LibraryError.unknownFolder) { try store.addNotebook(named: "X", in: UUID()) }
        #expect(throws: LibraryError.unknownNotebook) { try store.addPage(to: UUID()) }
        #expect(throws: LibraryError.unknownPage) { try store.save(Data([1]), for: UUID()) }
        #expect(try LibraryStore(directory: url).catalog == original)
    }
}

@Test func cannotOverwriteMissingOrDamagedPageWithBlankData() throws {
    try withLibrary { store, url in
        let book = try store.addNotebook(named: "Journal")
        let page = book.pages[0]
        try store.save(Data([2]), for: page)
        #expect(throws: LibraryError.emptyDrawing) { try store.save(Data(), for: page) }
        #expect(try store.drawing(for: page) == Data([2]))
        try FileManager.default.removeItem(at: url.appendingPathComponent("\(page).pkdrawing"))
        #expect(throws: LibraryError.unknownPage) { try store.drawing(for: page) }
        #expect(throws: LibraryError.unknownPage) { try store.save(Data([1]), for: page) }
    }
}

@Test func preservesDamagedAndFutureCatalogs() throws {
    try withLibrary { store, url in
        let index = url.appendingPathComponent("catalog.json")
        let future = Catalog(version: 99, folders: [], notebooks: [])
        let book = try store.addNotebook(named: "History")
        let duplicated = Catalog(version: 1, folders: [], notebooks: [book, book])
        let invalid = Notebook(id: UUID(), title: "Bad", folderID: UUID(), pages: [UUID()])
        let orphan = Catalog(version: 1, folders: [], notebooks: [invalid])
        for data in try [Data([0]), JSONEncoder().encode(future), JSONEncoder().encode(duplicated),
                         JSONEncoder().encode(orphan)] {
            try data.write(to: index)
            #expect(throws: (any Error).self) { try LibraryStore(directory: url) }
            #expect(try Data(contentsOf: index) == data)
        }
        try FileManager.default.removeItem(at: index)
        #expect(throws: LibraryError.missingCatalog) { try LibraryStore(directory: url) }
    }
}

@Test func rollsBackNewPageWhenCatalogWriteFails() throws {
    try withLibrary { store, url in
        let files = FileManager.default
        try files.createDirectory(at: url.appendingPathComponent("catalog.json"),
                                  withIntermediateDirectories: false)
        #expect(throws: (any Error).self) { try store.addNotebook(named: "History") }
        #expect(store.catalog.notebooks.isEmpty)
        #expect(try files.contentsOfDirectory(atPath: url.path) == ["catalog.json"])
    }
}
