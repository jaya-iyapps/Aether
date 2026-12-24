#if os(iOS)
import SwiftUI
import PencilKit
#if canImport(AetherCore)
import AetherCore
#endif

@MainActor
final class Session: ObservableObject {
    @Published private(set) var catalog: Catalog?
    @Published private(set) var notebookID: UUID?
    @Published private(set) var pageID: UUID?
    @Published private(set) var dirty = false
    @Published var problem: String?

    private var store: LibraryStore?
    private var autosave: Task<Void, Never>?
    private(set) var drawing = PKDrawing()
    weak var canvas: PKCanvasView?

    var notebook: Notebook? {
        catalog?.notebooks.first { $0.id == notebookID }
    }

    func load() {
        guard store == nil else { return }
        do {
            let directory = URL.applicationSupportDirectory.appending(path: "Aether", directoryHint: .isDirectory)
            let library = try LibraryStore(directory: directory)
            store = library
            catalog = library.catalog
        } catch {
            problem = error.localizedDescription
        }
    }

    func createFolder(_ name: String) throws {
        guard let store else { return }
        try store.addFolder(named: name)
        catalog = store.catalog
    }

    func createNotebook(_ title: String, folder: UUID?) throws {
        guard let store else { return }
        try flush()
        let book = try store.addNotebook(named: title, in: folder)
        catalog = store.catalog
        open(book)
    }

    func addPage() {
        guard let store, let notebook else { return }
        do {
            try flush()
            let page = try store.addPage(to: notebook.id)
            catalog = store.catalog
            if let updated = self.notebook { open(updated, page: page) }
        } catch {
            problem = error.localizedDescription
        }
    }

    func open(_ book: Notebook, page: UUID? = nil) {
        guard let store, let id = page ?? book.pages.first, book.pages.contains(id),
              id != pageID else { return }
        do {
            try flush()
            let data = try store.drawing(for: id)
            let restored = data.isEmpty ? PKDrawing() : try PKDrawing(data: data)
            // Only retire the current canvas after both the save and load succeeded.
            canvas?.delegate = nil
            canvas = nil
            drawing = restored
            notebookID = book.id
            pageID = id
        } catch {
            problem = error.localizedDescription
        }
    }

    func edited(_ value: PKDrawing, on id: UUID) {
        guard id == pageID else { return }
        drawing = value
        dirty = true
        autosave?.cancel()
        autosave = Task { [weak self] in
            do { try await Task.sleep(for: .milliseconds(450)) }
            catch { return }
            self?.save()
        }
    }

    func save() {
        do { try flush() }
        catch { problem = "Page still unsaved. " + error.localizedDescription }
    }

    private func flush() throws {
        autosave?.cancel()
        autosave = nil
        guard dirty, let store, let pageID else { return }
        try store.save(drawing.dataRepresentation(), for: pageID)
        dirty = false
    }
}
#endif
