import CoordsDesign
import CoordsPresentation
import SwiftUI

struct WatchCoordsView: View {
    @State private var viewModel: WatchCoordsViewModel
    @Environment(\.scenePhase) private var scenePhase

    init(viewModel: WatchCoordsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            content
                .coordsAnimation(CoordsMotion.stateChange, value: viewModel.state)
                .navigationTitle("Coords")
                .toolbar { headingToolbarItem }
                .containerBackground(CoordsPalette.nightGradient, for: .navigation)
        }
        .task { await viewModel.onAppear() }
        .task(id: scenePhase) { await viewModel.trackHeading(whileActive: scenePhase == .active) }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            viewModel.sceneDidBecomeActive()
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.content {
        case .blank:
            Color.clear
        case .locating:
            WatchLocatingView()
        case .coordinates(let card):
            WatchCoordinateList(
                card: card,
                liveUpdates: viewModel.liveUpdates,
                isRefreshDisabled: viewModel.isLoading,
                isLiveUpdatesOn: $viewModel.isLiveUpdatesOn,
                onCycleFormat: viewModel.cycleFormat,
                onRefresh: viewModel.refresh
            )
        case .status(let status):
            WatchStatusView(status: status, action: viewModel.performStatusAction)
        }
    }

    @ToolbarContentBuilder
    private var headingToolbarItem: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            if let badge = viewModel.headingBadge {
                Image(systemName: "location.north.fill")
                    .font(CoordsTypography.badgeGlyph)
                    .foregroundStyle(CoordsPalette.accent)
                    .rotationEffect(.degrees(badge.northArrowRotationDegrees))
                    .coordsAnimation(CoordsMotion.compassTurn, value: badge.northArrowRotationDegrees)
                    .accessibilityLabel(badge.accessibilityLabel)
            }
        }
    }
}
