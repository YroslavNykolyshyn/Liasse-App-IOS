import Model
import SwiftUI

public struct ValidationMessage: View {
    private let error: BookValidationError?

    public init(_ error: BookValidationError?) {
        self.error = error
    }

    public var body: some View {
        if let error {
            Text(error.message)
                .font(.footnote)
                .foregroundStyle(AppColors.error)
        }
    }
}

#Preview {
    Form {
        TextField("Title", text: .constant("A"))
        ValidationMessage(.titleTooShort)
    }
}
