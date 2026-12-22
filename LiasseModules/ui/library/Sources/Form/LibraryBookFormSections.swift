import Model
import SwiftUI
import UICore

struct LibraryBookFormSections: View {
    @Binding var draft: LibraryBookDraft
    @Binding var coverImageData: Data?
    let coverPath: String?
    let genres: [BookGenre]
    let validationErrors: Set<BookValidationError>
    let onAddCustomGenre: (String) -> Void
    let onDeleteCustomGenre: (BookGenre) -> Void

    var body: some View {
        Section {
            CoverPickerRow(coverPath: coverPath, imageData: $coverImageData)
        }

        Section {
            TextField(text: $draft.title) {
                Text("Book title", bundle: .module)
            }
            ValidationMessage(validationErrors.error(for: .title))

            TextField(text: $draft.author) {
                Text("Author", bundle: .module)
            }
            ValidationMessage(validationErrors.error(for: .author))
        }

        GenrePickerSection(
            selection: $draft.genre,
            genres: genres,
            onAddCustomGenre: onAddCustomGenre,
            onDeleteCustomGenre: onDeleteCustomGenre
        )

        Section {
            ratingPicker
        }

        Section {
            OptionalDatePicker(Text("Start date", bundle: .module), date: $draft.startedDate)
            OptionalDatePicker(Text("End date", bundle: .module), date: $draft.finishedDate)
        } header: {
            Text("Reading period", bundle: .module)
        }

        Section {
            TextField(text: $draft.totalPages) {
                Text("Enter book page count", bundle: .module)
            }
            .keyboardType(.numberPad)
            ValidationMessage(validationErrors.error(for: .totalPages))
        } header: {
            Text("Book page count", bundle: .module)
        }

        Section {
            TextField(text: $draft.summary, axis: .vertical) {
                Text("What did you think about this book?", bundle: .module)
            }
            .lineLimit(3...8)
        } header: {
            Text("Summary", bundle: .module)
        }

        Section {
            TextField(text: $draft.note, axis: .vertical) {
                Text("A thought to revisit later...", bundle: .module)
            }
            .lineLimit(2...6)
        } header: {
            Text("A note for later · optional", bundle: .module)
        }
    }

    private var ratingPicker: some View {
        Picker(selection: $draft.rating) {
            Text("No rating", bundle: .module)
                .tag(0)
            ForEach(1...5, id: \.self) { value in
                Text(verbatim: String(repeating: "★", count: value))
                    .accessibilityLabel(Text("\(value) of 5 stars", bundle: .module))
                    .tag(value)
            }
        } label: {
            Text("Personal rating", bundle: .module)
        }
    }
}

#Preview {
    @Previewable @State var draft = LibraryBookDraft()
    @Previewable @State var coverImageData: Data?

    NavigationStack {
        Form {
            LibraryBookFormSections(
                draft: $draft,
                coverImageData: $coverImageData,
                coverPath: nil,
                genres: BookGenres.predefined,
                validationErrors: [.titleTooShort],
                onAddCustomGenre: { _ in },
                onDeleteCustomGenre: { _ in }
            )
        }
    }
}
