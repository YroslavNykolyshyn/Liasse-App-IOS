import PhotosUI
import SwiftUI

public struct CoverPickerRow: View {
    private let coverPath: String?
    @Binding private var imageData: Data?

    @State private var selection: PhotosPickerItem?

    public init(coverPath: String?, imageData: Binding<Data?>) {
        self.coverPath = coverPath
        _imageData = imageData
    }

    private var hasCover: Bool {
        coverPath != nil || imageData != nil
    }

    public var body: some View {
        PhotosPicker(selection: $selection, matching: .images) {
            HStack(spacing: 16) {
                CoverImage(path: coverPath, pickedImageData: imageData)
                    .frame(width: 56)

                if hasCover {
                    Text("Change cover", bundle: .module)
                } else {
                    Text("Add book cover", bundle: .module)
                }
            }
        }
        .task(id: selection) {
            await loadSelection()
        }
    }

    private func loadSelection() async {
        guard let selection, let data = try? await selection.loadTransferable(type: Data.self) else {
            return
        }
        imageData = data
    }
}

#Preview {
    @Previewable @State var imageData: Data?

    Form {
        CoverPickerRow(coverPath: nil, imageData: $imageData)
    }
}
