import SwiftUI

struct MoveDateStepView: View {
    @Binding var moveDate: Date

    private var minDate: Date { Date().adding(days: 1).startOfDay }
    private var maxDate: Date { Date().adding(days: 365).startOfDay }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("引っ越し予定日を選択")
                .font(.title2.bold())
            Text("明日から1年後まで選べます")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            DatePicker(
                "引っ越し日",
                selection: $moveDate,
                in: minDate...maxDate,
                displayedComponents: .date
            )
            .datePickerStyle(.graphical)
            Spacer()
        }
        .padding()
    }
}

