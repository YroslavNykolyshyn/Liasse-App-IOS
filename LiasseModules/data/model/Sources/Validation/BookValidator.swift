import Foundation

public enum BookValidationField: CaseIterable, Sendable {
    case title
    case author
    case totalPages
}

public enum BookValidationError: Error, CaseIterable, Hashable, Sendable {
    case titleRequired
    case titleTooShort
    case titleTooLong
    case authorRequired
    case authorTooShort
    case authorTooLong
    case invalidTotalPages

    public var field: BookValidationField {
        switch self {
        case .titleRequired, .titleTooShort, .titleTooLong: .title
        case .authorRequired, .authorTooShort, .authorTooLong: .author
        case .invalidTotalPages: .totalPages
        }
    }
}

public enum BookValidator {
    public static let titleLength = 2...120
    public static let authorLength = 2...100
    public static let totalPagesRange = 1...100_000

    public static func validate(title: String, author: String, totalPages: String) -> Set<BookValidationError> {
        let errors = BookValidationField.allCases.compactMap { field in
            switch field {
            case .title: validate(.title, value: title)
            case .author: validate(.author, value: author)
            case .totalPages: validate(.totalPages, value: totalPages)
            }
        }
        return Set(errors)
    }

    public static func validate(_ field: BookValidationField, value: String) -> BookValidationError? {
        switch field {
        case .title:
            validateText(
                value,
                length: titleLength,
                required: .titleRequired,
                tooShort: .titleTooShort,
                tooLong: .titleTooLong
            )
        case .author:
            validateText(
                value,
                length: authorLength,
                required: .authorRequired,
                tooShort: .authorTooShort,
                tooLong: .authorTooLong
            )
        case .totalPages:
            validateTotalPages(value)
        }
    }

    public static func revalidate(
        _ field: BookValidationField,
        value: String,
        in errors: Set<BookValidationError>
    ) -> Set<BookValidationError> {
        var updated = errors.filter { $0.field != field }
        if let error = validate(field, value: value) {
            updated.insert(error)
        }
        return updated
    }

    private static func validateText(
        _ value: String,
        length: ClosedRange<Int>,
        required: BookValidationError,
        tooShort: BookValidationError,
        tooLong: BookValidationError
    ) -> BookValidationError? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return required
        }
        if trimmed.count < length.lowerBound {
            return tooShort
        }
        if value.count > length.upperBound {
            return tooLong
        }
        return nil
    }

    private static func validateTotalPages(_ value: String) -> BookValidationError? {
        guard let pages = Int(value), totalPagesRange.contains(pages) else {
            return .invalidTotalPages
        }
        return nil
    }
}

public extension Set where Element == BookValidationError {
    func error(for field: BookValidationField) -> BookValidationError? {
        first { $0.field == field }
    }
}
