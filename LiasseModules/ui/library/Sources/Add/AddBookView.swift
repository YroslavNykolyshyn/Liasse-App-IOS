import SwiftUI
import UICore

struct AddBookView: View {
    @Environment(\.bookRepository) private var repository
    @Environment(\.appLogger) private var logger

    var body: some View {
        AddBookScreen(viewModel: AddBookViewModel(repository: repository, logger: logger))
    }
}

struct AddBookScreen: View {
    @State private var viewModel: AddBookViewModel
    @Environment(\.dismiss) private var dismiss

    init(viewModel: AddBookViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Form {
                LibraryBookFormSections(
                    draft: $viewModel.draft,
                    coverImageData: $viewModel.coverImageData,
                    coverPath: nil,
                    genres: viewModel.genres,
                    validationErrors: viewModel.validationErrors,
                    onAddCustomGenre: { name in
                        Task {
                            await viewModel.addCustomGenre(named: name)
                        }
                    },
                    onDeleteCustomGenre: { genre in
                        Task {
                            await viewModel.deleteCustomGenre(genre)
                        }
                    }
                )

                Section {
                } footer: {
                    Text(
                        "Your read shelf has \(viewModel.readBookCount) books. Make it \(viewModel.readBookCount + 1).",
                        bundle: .module
                    )
                }
            }
            .navigationTitle(Text("Add book", bundle: .module))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                toolbarContent
            }
        }
        .interactiveDismissDisabled(viewModel.isSaving)
        .task {
            async let genres: Void = viewModel.observeGenres()
            async let readBookCount: Void = viewModel.observeReadBookCount()
            _ = await (genres, readBookCount)
        }
        .onChange(of: viewModel.didSave) { _, didSave in
            if didSave {
                dismiss()
            }
        }
        .alert(Text("Couldn't save the book", bundle: .module), isPresented: $viewModel.isShowingSaveError) {
            Button(role: .cancel) {
            } label: {
                Text("OK", bundle: .module)
            }
        } message: {
            Text("Please try again.", bundle: .module)
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button {
                dismiss()
            } label: {
                Text("Cancel", bundle: .module)
            }
            .disabled(viewModel.isSaving)
        }
        ToolbarItem(placement: .confirmationAction) {
            if viewModel.isSaving {
                ProgressView()
            } else {
                Button {
                    Task {
                        await viewModel.save()
                    }
                } label: {
                    Text("Save", bundle: .module)
                }
            }
        }
    }
}

#Preview {
    AddBookView()
}
