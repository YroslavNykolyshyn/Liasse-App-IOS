import Model
import SwiftUI
import UIKit

public struct CoverImage: View {
    private let path: String?
    private let pickedImageData: Data?

    @Environment(\.bookCoverStorage) private var storage
    @State private var image: UIImage?

    public init(path: String?, pickedImageData: Data? = nil) {
        self.path = path
        self.pickedImageData = pickedImageData
    }

    public var body: some View {
        Color.clear
            .aspectRatio(2 / 3, contentMode: .fit)
            .overlay {
                content
            }
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .accessibilityElement()
            .accessibilityLabel(Text("Book cover", bundle: .module))
            .task(id: LoadKey(path: path, pickedImageData: pickedImageData)) {
                image = await Self.loadImage(path: path, pickedImageData: pickedImageData, storage: storage)
            }
    }

    @ViewBuilder
    private var content: some View {
        if let image {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
        } else {
            AppColors.surfaceVariant
                .overlay {
                    Image(systemName: "book.closed")
                        .font(.title2)
                        .foregroundStyle(AppColors.secondary)
                }
        }
    }

    private static func loadImage(
        path: String?,
        pickedImageData: Data?,
        storage: BookCoverStorage
    ) async -> UIImage? {
        await Task.detached(priority: .userInitiated) { () -> UIImage? in
            if let pickedImageData {
                return UIImage(data: pickedImageData)
            }
            guard let path, let url = try? storage.url(for: path) else {
                return nil
            }
            return UIImage(contentsOfFile: url.path)
        }.value
    }
}

private struct LoadKey: Equatable {
    let path: String?
    let pickedImageData: Data?
}

#Preview {
    CoverImage(path: nil)
        .frame(width: 120)
        .padding()
}
