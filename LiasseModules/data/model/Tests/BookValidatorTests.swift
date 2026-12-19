import Model
import Testing

@Suite
struct BookValidatorTests {
    @Test func acceptsValidBook() {
        #expect(BookValidator.validate(title: "Dune", author: "Frank Herbert", totalPages: "412").isEmpty)
    }

    @Test func reportsEveryInvalidField() {
        let errors = BookValidator.validate(title: "", author: " ", totalPages: "")

        #expect(errors == [.titleRequired, .authorRequired, .invalidTotalPages])
    }

    @Test(arguments: [
        ("", BookValidationError.titleRequired),
        ("   ", .titleRequired),
        ("A", .titleTooShort),
        (" A ", .titleTooShort),
        (String(repeating: "a", count: 121), .titleTooLong)
    ])
    func rejectsInvalidTitle(title: String, expected: BookValidationError) {
        #expect(BookValidator.validate(.title, value: title) == expected)
    }

    @Test(arguments: ["It", String(repeating: "a", count: 120)])
    func acceptsTitleAtLengthLimits(title: String) {
        #expect(BookValidator.validate(.title, value: title) == nil)
    }

    @Test(arguments: [
        ("", BookValidationError.authorRequired),
        ("B", .authorTooShort),
        (String(repeating: "b", count: 101), .authorTooLong)
    ])
    func rejectsInvalidAuthor(author: String, expected: BookValidationError) {
        #expect(BookValidator.validate(.author, value: author) == expected)
    }

    @Test(arguments: ["Al", String(repeating: "b", count: 100)])
    func acceptsAuthorAtLengthLimits(author: String) {
        #expect(BookValidator.validate(.author, value: author) == nil)
    }

    @Test(arguments: ["", "0", "-5", "100001", "12.5", "abc", " 12"])
    func rejectsInvalidTotalPages(totalPages: String) {
        #expect(BookValidator.validate(.totalPages, value: totalPages) == .invalidTotalPages)
    }

    @Test(arguments: ["1", "412", "100000"])
    func acceptsValidTotalPages(totalPages: String) {
        #expect(BookValidator.validate(.totalPages, value: totalPages) == nil)
    }

    @Test func revalidateReplacesOnlyThatFieldsError() {
        let errors: Set<BookValidationError> = [.titleRequired, .invalidTotalPages]

        let updated = BookValidator.revalidate(.title, value: "Dune", in: errors)

        #expect(updated == [.invalidTotalPages])
    }

    @Test func revalidateAddsNewError() {
        let updated = BookValidator.revalidate(.author, value: "B", in: [])

        #expect(updated == [.authorTooShort])
    }

    @Test func everyErrorBelongsToItsField() {
        for error in BookValidationError.allCases {
            #expect(BookValidator.validate(error.field, value: "") != nil)
        }
    }

    @Test func findsErrorForField() {
        let errors: Set<BookValidationError> = [.titleTooShort, .invalidTotalPages]

        #expect(errors.error(for: .title) == .titleTooShort)
        #expect(errors.error(for: .author) == nil)
    }
}
