import Model
import SwiftUI
import UICore

struct LibraryBookRow: View {
    let book: BookData

    var body: some View {
        HStack(spacing: 12) {
            CoverImage(path: book.coverPath)
                .frame(width: 48)

            VStack(alignment: .leading, spacing: 4) {
                Text(book.title)
                    .font(.headline)
                    .foregroundStyle(AppColors.textPrimary)
                Text(book.author)
                    .font(.subheadline)
                    .foregroundStyle(AppColors.textSecondary)
                if let genre = book.genre {
                    Text(genre.name)
                        .font(.caption)
                        .foregroundStyle(AppColors.secondary)
                }
                rating
            }

            Spacer(minLength: 0)

            if book.isFavorite {
                Image(systemName: "heart.fill")
                    .foregroundStyle(AppColors.favoriteBackground)
                    .accessibilityLabel(Text("Favorite", bundle: .module))
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }

    private var rating: some View {
        Label {
            if let value = book.rating {
                Text(value, format: .number.precision(.fractionLength(0...1)))
            } else {
                Text(verbatim: "—")
                    .accessibilityLabel(Text("No rating", bundle: .module))
            }
        } icon: {
            Image(systemName: "star.fill")
        }
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(AppColors.primary)
    }
}

#Preview {
    List {
        LibraryBookRow(book: BookData(
            title: "The Midnight Library",
            author: "Matt Haig",
            genre: BookGenre(id: BookGenres.fiction, name: "Fiction"),
            rating: 4.5,
            isFavorite: true
        ))
        LibraryBookRow(book: BookData(title: "1984", author: "George Orwell"))
    }
}
