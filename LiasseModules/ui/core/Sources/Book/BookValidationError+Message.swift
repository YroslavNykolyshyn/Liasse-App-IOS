import Foundation
import Model

public extension BookValidationError {
    var message: String {
        switch self {
        case .titleRequired:
            String(localized: "Title is required", bundle: .module)
        case .titleTooShort:
            String(localized: "Title must contain at least 2 characters", bundle: .module)
        case .titleTooLong:
            String(localized: "Title cannot exceed 120 characters", bundle: .module)
        case .authorRequired:
            String(localized: "Author is required", bundle: .module)
        case .authorTooShort:
            String(localized: "Author must contain at least 2 characters", bundle: .module)
        case .authorTooLong:
            String(localized: "Author cannot exceed 100 characters", bundle: .module)
        case .invalidTotalPages:
            String(localized: "Total pages must be between 1 and 100,000", bundle: .module)
        }
    }
}
