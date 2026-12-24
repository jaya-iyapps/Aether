#if os(iOS)
import SwiftUI
#if canImport(AetherCore)
import AetherCore
#endif

@main
@MainActor
struct AetherApp: App {
    var body: some Scene {
        WindowGroup { LibraryView() }
    }
}

private enum Creation: String, Identifiable {
    case notebook = "New notebook"
    case folder = "New folder"
    var id: String { rawValue }
}

@MainActor
private struct LibraryView: View {
    @Environment(\.scenePhase) private var phase
    @StateObject private var session = Session()
    @State private var creation: Creation?
    @State private var columns = NavigationSplitViewVisibility.all
    @State private var compactColumn = NavigationSplitViewColumn.sidebar

    var body: some View {
        NavigationSplitView(columnVisibility: $columns, preferredCompactColumn: $compactColumn) {
            List {
                if let catalog = session.catalog {
                    Section("Notebooks") {
                        books(in: nil, catalog: catalog)
                        Button("New notebook", systemImage: "plus") { creation = .notebook }
                    }
                    ForEach(catalog.folders) { folder in
                        Section {
                            books(in: folder.id, catalog: catalog)
                        } header: {
                            Label(folder.name, systemImage: "folder")
                        }
                    }
                }
            }
            .navigationTitle("Aether")
            .toolbar {
                Button("New folder", systemImage: "folder.badge.plus") { creation = .folder }
                    .disabled(session.catalog == nil)
            }
        } detail: {
            if let book = session.notebook, let page = session.pageID {
                NotebookView(session: session, book: book, page: page)
            } else if let catalog = session.catalog {
                ContentUnavailableView {
                    Label("Think. Write. Remember.", systemImage: "pencil.and.scribble")
                } description: {
                    Text(catalog.notebooks.isEmpty ? "Start your first page." : "Open a notebook or start a new one.")
                } actions: {
                    if let last = catalog.notebooks.last {
                        Button("Open \(last.title)") { session.open(last) }
                    }
                    Button("New notebook") { creation = .notebook }.buttonStyle(.borderedProminent)
                }
            } else {
                ContentUnavailableView {
                    Label("Library unavailable", systemImage: "externaldrive.badge.exclamationmark")
                } description: {
                    Text("Aether could not open your local files.")
                } actions: {
                    Button("Try again") { session.load() }
                }
            }
        }
        .tint(.teal)
        .onAppear { session.load() }
        .onChange(of: session.notebookID) { _, id in
            if id != nil { compactColumn = .detail }
        }
        .onChange(of: phase) { _, newPhase in
            if newPhase != .active { session.save() }
        }
        .sheet(item: $creation) { kind in
            CreationForm(session: session, kind: kind)
        }
        .alert("Aether", isPresented: Binding(
            get: { session.problem != nil },
            set: { if !$0 { session.problem = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(session.problem ?? "")
        }
    }

    @ViewBuilder private func books(in folder: UUID?, catalog: Catalog) -> some View {
        let matches = catalog.notebooks.filter { $0.folderID == folder }
        if matches.isEmpty && folder != nil {
            Text("No notebooks").foregroundStyle(.secondary)
        }
        ForEach(matches) { book in
            Button {
                session.open(book)
                if session.notebookID == book.id {
                    columns = .detailOnly
                    compactColumn = .detail
                }
            } label: {
                Label {
                    VStack(alignment: .leading) {
                        Text(book.title).foregroundStyle(.primary)
                        Text(book.pages.count == 1 ? "1 page" : "\(book.pages.count) pages")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                } icon: {
                    Image(systemName: session.notebookID == book.id ? "book.closed.fill" : "book.closed")
                }
            }
        }
    }
}

private struct CreationForm: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var session: Session
    let kind: Creation
    @State private var name = ""
    @State private var folder: UUID?
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $name)
                if kind == .notebook {
                    Picker("Folder", selection: $folder) {
                        Text("Unfiled").tag(nil as UUID?)
                        ForEach(session.catalog?.folders ?? []) { item in
                            Text(item.name).tag(Optional(item.id))
                        }
                    }
                }
                if let errorMessage { Text(errorMessage).foregroundStyle(.red) }
            }
            .navigationTitle(kind.rawValue)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        do {
                            switch kind {
                            case .folder: try session.createFolder(name)
                            case .notebook: try session.createNotebook(name, folder: folder)
                            }
                            dismiss()
                        } catch { errorMessage = error.localizedDescription }
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
#endif
