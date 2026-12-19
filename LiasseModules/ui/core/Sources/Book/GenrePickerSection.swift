import Model
import SwiftUI

public struct GenrePickerSection: View {
    @Binding private var selection: BookGenre?
    private let genres: [BookGenre]
    private let onAddCustomGenre: (String) -> Void
    private let onDeleteCustomGenre: (BookGenre) -> Void

    @State private var isAddingGenre = false
    @State private var newGenreName = ""
    @State private var genrePendingDeletion: BookGenre?

    public init(
        selection: Binding<BookGenre?>,
        genres: [BookGenre],
        onAddCustomGenre: @escaping (String) -> Void,
        onDeleteCustomGenre: @escaping (BookGenre) -> Void
    ) {
        _selection = selection
        self.genres = genres
        self.onAddCustomGenre = onAddCustomGenre
        self.onDeleteCustomGenre = onDeleteCustomGenre
    }

    private var customGenres: [BookGenre] {
        genres.filter(\.isCustom)
    }

    private var trimmedGenreName: String {
        newGenreName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var isConfirmingDeletion: Binding<Bool> {
        Binding(
            get: { genrePendingDeletion != nil },
            set: { isPresented in
                if !isPresented {
                    genrePendingDeletion = nil
                }
            }
        )
    }

    public var body: some View {
        Section {
            genrePicker
            addGenreButton
            if !customGenres.isEmpty {
                deleteGenreMenu
            }
        }
        .alert(Text("New genre", bundle: .module), isPresented: $isAddingGenre) {
            TextField(text: $newGenreName) {
                Text("Your genre", bundle: .module)
            }
            Button(role: .cancel) {
                newGenreName = ""
            } label: {
                Text("Cancel", bundle: .module)
            }
            Button {
                onAddCustomGenre(trimmedGenreName)
                newGenreName = ""
            } label: {
                Text("Save genre", bundle: .module)
            }
            .disabled(trimmedGenreName.isEmpty)
        }
        .confirmationDialog(
            Text("Delete genre?", bundle: .module),
            isPresented: isConfirmingDeletion,
            titleVisibility: .visible,
            presenting: genrePendingDeletion
        ) { genre in
            Button(role: .destructive) {
                onDeleteCustomGenre(genre)
            } label: {
                Text("Delete", bundle: .module)
            }
        } message: { genre in
            Text(
                "Are you sure you want to delete \(genre.name)? Books assigned to this genre will no longer have a genre.",
                bundle: .module
            )
        }
    }

    private var genrePicker: some View {
        Picker(selection: $selection) {
            Text("None", bundle: .module)
                .tag(BookGenre?.none)
            ForEach(genres) { genre in
                Text(genre.name)
                    .tag(Optional(genre))
            }
        } label: {
            Text("Genre", bundle: .module)
        }
        .pickerStyle(.navigationLink)
    }

    private var addGenreButton: some View {
        Button {
            isAddingGenre = true
        } label: {
            Label {
                Text("Add custom genre", bundle: .module)
            } icon: {
                Image(systemName: "plus")
            }
        }
    }

    private var deleteGenreMenu: some View {
        Menu {
            ForEach(customGenres) { genre in
                Button(role: .destructive) {
                    genrePendingDeletion = genre
                } label: {
                    Text(genre.name)
                }
            }
        } label: {
            Label {
                Text("Delete custom genre", bundle: .module)
            } icon: {
                Image(systemName: "trash")
            }
        }
    }
}

#Preview {
    @Previewable @State var selection: BookGenre?

    NavigationStack {
        Form {
            GenrePickerSection(
                selection: $selection,
                genres: BookGenres.predefined + [BookGenre(id: "poetry", name: "Poetry", isCustom: true)],
                onAddCustomGenre: { _ in },
                onDeleteCustomGenre: { _ in }
            )
        }
    }
}
