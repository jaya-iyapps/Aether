#if os(iOS)
import PencilKit
import SwiftUI
#if canImport(AetherCore)
import AetherCore
#endif

struct NotebookView: View {
    @ObservedObject var session: Session
    let book: Notebook
    let page: UUID
    @State private var fingerDrawing = false
    @State private var paletteVisible = true

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Undo", systemImage: "arrow.uturn.backward") { session.canvas?.undoManager?.undo() }
                Button("Redo", systemImage: "arrow.uturn.forward") { session.canvas?.undoManager?.redo() }
                Spacer()
                Toggle("Draw with finger", systemImage: "hand.draw", isOn: $fingerDrawing)
                Toggle("Drawing tools", systemImage: "pencil.tip", isOn: $paletteVisible)
                Button(session.dirty ? "Save page" : "Saved", systemImage: session.dirty
                    ? "square.and.arrow.down" : "checkmark.circle") { session.save() }
                    .disabled(!session.dirty)
            }
            .labelStyle(.iconOnly)
            .toggleStyle(.button)
            .buttonStyle(.bordered)
            .padding(.horizontal)
            .padding(.vertical, 8)
            Divider()
            Paper(session: session, page: page, fingerDrawing: fingerDrawing, showTools: paletteVisible)
                .id(page)
        }
        .navigationTitle(book.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                if let position = book.pages.firstIndex(of: page) {
                    Button("Previous page", systemImage: "chevron.left") {
                        session.open(book, page: book.pages[position - 1])
                    }.disabled(position == 0)
                    Menu("\(position + 1) / \(book.pages.count)") {
                        ForEach(Array(book.pages.enumerated()), id: \.element) { index, id in
                            Button("Page \(index + 1)") { session.open(book, page: id) }
                        }
                    }
                    .accessibilityLabel("Page \(position + 1) of \(book.pages.count)")
                    Button("Next page", systemImage: "chevron.right") {
                        session.open(book, page: book.pages[position + 1])
                    }.disabled(position + 1 == book.pages.count)
                }
                Button("Add page", systemImage: "plus.rectangle.on.rectangle") { session.addPage() }
            }
        }
    }
}

private struct Paper: UIViewRepresentable {
    let session: Session
    let page: UUID
    let fingerDrawing: Bool
    let showTools: Bool

    func makeCoordinator() -> Coordinator { Coordinator(session: session, page: page) }

    func makeUIView(context: Context) -> PKCanvasView {
        let view = PKCanvasView()
        view.backgroundColor = .systemBackground
        view.contentSize = CGSize(width: 1100, height: 1500)
        view.minimumZoomScale = 0.25
        view.maximumZoomScale = 4
        view.drawing = session.drawing
        view.delegate = context.coordinator
        context.coordinator.picker.addObserver(view)
        session.canvas = view
        return view
    }

    func updateUIView(_ view: PKCanvasView, context: Context) {
        view.drawingPolicy = fingerDrawing ? .anyInput : .pencilOnly
        let picker = context.coordinator.picker
        picker.setVisible(showTools, forFirstResponder: view)
        if showTools && !view.isFirstResponder {
            DispatchQueue.main.async { [weak view] in
                guard let view, view.window != nil else { return }
                view.becomeFirstResponder()
            }
        }
    }

    static func dismantleUIView(_ view: PKCanvasView, coordinator: Coordinator) {
        view.delegate = nil
        coordinator.picker.setVisible(false, forFirstResponder: view)
        coordinator.picker.removeObserver(view)
        view.resignFirstResponder()
    }

    @MainActor
    final class Coordinator: NSObject, PKCanvasViewDelegate {
        let picker = PKToolPicker()
        let session: Session
        let page: UUID

        init(session: Session, page: UUID) {
            self.session = session
            self.page = page
        }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            session.edited(canvasView.drawing, on: page)
        }
    }
}
#endif
