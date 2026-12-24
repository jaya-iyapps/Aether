import Foundation

public struct Folder: Codable, Identifiable, Equatable, Sendable {
    public let id: UUID
    public let name: String
}

public struct Notebook: Codable, Identifiable, Equatable, Sendable {
    public let id: UUID
    public let title: String
    public let folderID: UUID?
    public internal(set) var pages: [UUID]
}

public enum LibraryError: LocalizedError, Equatable {
    case emptyName, duplicateFolder, invalidCatalog, unsupportedVersion, missingCatalog
    case unknownFolder, unknownNotebook, unknownPage, emptyDrawing

    public var errorDescription: String? {
        switch self {
        case .emptyName: "Enter a name."
        case .duplicateFolder: "A folder with this name already exists."
        case .invalidCatalog: "The library index is damaged. Your files have been left in place."
        case .unsupportedVersion: "This library needs a different version of Aether."
        case .missingCatalog: "Drawing files were found without a library index. Recovery is required."
        case .unknownFolder: "This folder is unavailable."
        case .unknownNotebook: "This notebook is unavailable."
        case .unknownPage: "This page is unavailable."
        case .emptyDrawing: "The drawing could not be encoded."
        }
    }
}

public struct Catalog: Codable, Equatable, Sendable {
    let version: Int
    public internal(set) var folders: [Folder]
    public internal(set) var notebooks: [Notebook]

    static let empty = Catalog(version: 1, folders: [], notebooks: [])

    func validate() throws {
        guard version == Self.empty.version else { throw LibraryError.unsupportedVersion }
        let folderIDs = Set(folders.map(\.id))
        var ids = folderIDs
        guard folderIDs.count == folders.count,
            folders.allSatisfy({ !$0.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
        else { throw LibraryError.invalidCatalog }
        for book in notebooks {
            guard ids.insert(book.id).inserted, !book.pages.isEmpty,
                !book.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                book.folderID.map(folderIDs.contains) ?? true
            else { throw LibraryError.invalidCatalog }
            for page in book.pages {
                guard ids.insert(page).inserted else { throw LibraryError.invalidCatalog }
            }
        }
    }
}
