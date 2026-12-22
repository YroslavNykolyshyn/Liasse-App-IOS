import Model
import SwiftUI
import UICore

public struct LibraryView: View {
    @Environment(\.bookRepository) private var repository
    @Environment(\.appLogger) private var logger

    public init() {}

    public var body: some View {
        LibraryScreen(viewModel: LibraryViewModel(repository: repository, logger: logger))
    }
}

struct LibraryScreen: View {
    @State private var viewModel: LibraryViewModel
    @State private var isAddingBook = false

    init(viewModel: LibraryViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    private var isConfirmingDeletion: Binding<Bool> {
        Binding(
            get: { viewModel.bookPendingDeletion != nil },
            set: { isPresented in
                if !isPresented {
                    viewModel.bookPendingDeletion = nil
                }
            }
        )
    }

    var body: some View {
        content
            .navigationTitle(Text("Library", bundle: .module))
            .searchable(text: $viewModel.searchQuery, prompt: Text("Search books, authors...", bundle: .module))
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isAddingBook = true
                    } label: {
                        Label {
                            Text("Add book", bundle: .module)
                        } icon: {
                            Image(systemName: "plus")
                        }
                    }
                }
            }
            .sheet(isPresented: $isAddingBook) {
                AddBookView()
            }
            .task {
                await viewModel.observeBooks()
            }
            .confirmationDialog(
                Text("Delete book?", bundle: .module),
                isPresented: isConfirmingDeletion,
                titleVisibility: .visible,
                presenting: viewModel.bookPendingDeletion
            ) { _ in
                Button(role: .destructive) {
                    Task {
                        await viewModel.deletePendingBook()
                    }
                } label: {
                    Text("Delete", bundle: .module)
                }
            } message: { book in
                Text("\(book.title) will be removed from your library.", bundle: .module)
            }
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading {
            ProgressView()
        } else if viewModel.books.isEmpty {
            ContentUnavailableView {
                Label {
                    Text("Your library is empty.", bundle: .module)
                } icon: {
                    Image(systemName: "books.vertical")
                }
            } description: {
                Text("Add your first book or start tracking your reading journey.", bundle: .module)
            } actions: {
                Button {
                    isAddingBook = true
                } label: {
                    Text("Add book to library", bundle: .module)
                }
                .buttonStyle(.borderedProminent)
                .tint(AppColors.primary)
            }
        } else if viewModel.visibleBooks.isEmpty {
            ContentUnavailableView.search(text: viewModel.searchQuery)
        } else {
            bookList
        }
    }

    private var bookList: some View {
        List {
            Section {
                ForEach(viewModel.visibleBooks) { book in
                    LibraryBookRow(book: book)
                        .swipeActions(edge: .trailing) {
                            deleteButton(for: book)
                        }
                        .swipeActions(edge: .leading) {
                            favoriteButton(for: book)
                        }
                }
            } header: {
                HStack {
                    Text("Already read", bundle: .module)
                    Spacer()
                    Text(viewModel.visibleBooks.count, format: .number)
                }
            }
        }
    }

    private func deleteButton(for book: BookData) -> some View {
        Button {
            viewModel.requestDeletion(of: book)
        } label: {
            Label {
                Text("Delete", bundle: .module)
            } icon: {
                Image(systemName: "trash")
            }
        }
        .tint(AppColors.delete)
    }

    private func favoriteButton(for book: BookData) -> some View {
        Button {
            Task {
                await viewModel.toggleFavorite(book)
            }
        } label: {
            if book.isFavorite {
                Label {
                    Text("Remove from favorites", bundle: .module)
                } icon: {
                    Image(systemName: "heart.slash")
                }
            } else {
                Label {
                    Text("Add to favorites", bundle: .module)
                } icon: {
                    Image(systemName: "heart")
                }
            }
        }
        .tint(AppColors.favoriteBackground)
    }
}

#Preview {
    NavigationStack {
        LibraryView()
    }
}
