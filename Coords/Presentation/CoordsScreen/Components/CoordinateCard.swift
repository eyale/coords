import SwiftUI
import UIKit

struct CoordinateCard: View {
    let coordinate: Coordinate
    let isRefreshing: Bool
    @State private var didCopy = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.l) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: Theme.Spacing.l) {
                    value(label: "LATITUDE", text: CoordinateFormatter.latitude(coordinate))
                    value(label: "LONGITUDE", text: CoordinateFormatter.longitude(coordinate))
                }
                Spacer(minLength: Theme.Spacing.s)
                copyButton
            }

            Divider()

            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(CoordinateFormatter.dms(coordinate))
                    .font(Theme.Typography.detail)
                    .foregroundStyle(Theme.Colors.inkPrimary)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
                    .textSelection(.enabled)
                footer
            }
        }
        .padding(Theme.Spacing.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            let shape = RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
            shape
                .fill(.ultraThinMaterial)
                .overlay { shape.fill(Theme.Colors.card.opacity(0.55)) }
                .overlay {
                    // Light catches the top edge; fades out towards the bottom.
                    shape.strokeBorder(
                        LinearGradient(colors: [.white.opacity(0.7), .white.opacity(0.05)], startPoint: .top, endPoint: .bottom),
                        lineWidth: 1
                    )
                }
        }
        .shadow(color: Theme.Colors.brand.opacity(0.08), radius: 20, y: 10)
        .opacity(isRefreshing ? 0.6 : 1)
        .animation(.smooth, value: isRefreshing)
        .accessibilityElement(children: .combine)
    }

    private func value(label: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(label)
                .font(Theme.Typography.label)
                .foregroundStyle(Theme.Colors.coral)
            Text(text)
                .font(Theme.Typography.coordinate)
                .foregroundStyle(Theme.Colors.inkPrimary)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
                .contentTransition(.numericText())
                .animation(.snappy, value: text)
                .textSelection(.enabled)
        }
    }

    private var footer: some View {
        HStack(spacing: Theme.Spacing.s) {
            if isRefreshing {
                ProgressView().controlSize(.mini)
                Text("Updating…")
            } else {
                if let accuracy = CoordinateFormatter.accuracy(coordinate) {
                    Text(accuracy)
                    Text("·")
                }
                Text("Updated \(coordinate.timestamp, style: .relative) ago")
            }
        }
        .font(.footnote)
        .foregroundStyle(Theme.Colors.inkSecondary)
    }

    private var copyButton: some View {
        Button {
            UIPasteboard.general.string = CoordinateFormatter.shareText(coordinate)
            didCopy = true
            Task {
                try? await Task.sleep(for: .seconds(1.5))
                didCopy = false
            }
        } label: {
            Image(systemName: didCopy ? "checkmark" : "doc.on.doc")
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.Colors.brand)
                .frame(width: 44, height: 44)
                .background(Theme.Colors.brand.opacity(0.1), in: Circle())
                .contentTransition(.symbolEffect(.replace))
        }
        .accessibilityLabel(didCopy ? "Copied" : "Copy coordinates")
        .sensoryFeedback(.success, trigger: didCopy) { _, new in new }
    }
}
