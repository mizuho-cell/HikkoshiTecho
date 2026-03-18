import SwiftUI

struct ProgressRingView: View {
    let progress: Double

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.secondary.opacity(0.2), lineWidth: 14)
            Circle()
                .trim(from: 0, to: max(0, min(progress, 1)))
                .stroke(
                    AngularGradient(
                        colors: [Color.appPrimary, Color.appSecondary],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 14, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
            VStack(spacing: 4) {
                Text("\(Int(progress * 100))%")
                    .font(.title2.bold())
                Text("完了")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 130, height: 130)
    }
}

