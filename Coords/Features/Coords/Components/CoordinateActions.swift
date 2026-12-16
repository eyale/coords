import CoordsDesign
import SwiftUI

struct CoordinateActions: View {
    let shareText: String?
    let isRefreshDisabled: Bool
    let refreshRequestCount: Int
    let onOpenMaps: @MainActor () -> Void
    let onRefresh: @MainActor () -> Void

    var body: some View {
        VStack(spacing: CoordsSpacing.compact) {
            Button(action: onOpenMaps) {
                Label("Open in Maps", systemImage: "map")
            }
            .buttonStyle(.coordsPrimary)

            HStack(spacing: CoordsSpacing.compact) {
                if let shareText {
                    ShareLink(item: shareText) {
                        Label("Share", systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(.coordsSecondary)
                }
                refreshButton
            }
        }
    }

    private var refreshButton: some View {
        Button(action: onRefresh) {
            Label {
                Text("Refresh")
            } icon: {
                Image(systemName: "arrow.clockwise")
                    .symbolEffect(.bounce, value: refreshRequestCount)
            }
        }
        .buttonStyle(.coordsSecondary)
        .disabled(isRefreshDisabled)
        .sensoryFeedback(.impact(weight: .light), trigger: refreshRequestCount)
    }
}
