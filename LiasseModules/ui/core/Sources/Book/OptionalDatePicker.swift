import SwiftUI

public struct OptionalDatePicker: View {
    private let title: Text
    @Binding private var date: Date?

    public init(_ title: Text, date: Binding<Date?>) {
        self.title = title
        _date = date
    }

    private var hasDate: Binding<Bool> {
        Binding(
            get: { date != nil },
            set: { isOn in
                date = isOn ? Date() : nil
            }
        )
    }

    public var body: some View {
        Toggle(isOn: hasDate) {
            title
        }
        if let selectedDate = date {
            DatePicker(
                selection: Binding(
                    get: { selectedDate },
                    set: { date = $0 }
                ),
                displayedComponents: .date
            ) {
                Text("Date", bundle: .module)
            }
        }
    }
}

#Preview {
    @Previewable @State var date: Date?

    Form {
        OptionalDatePicker(Text(verbatim: "Start date"), date: $date)
    }
}
