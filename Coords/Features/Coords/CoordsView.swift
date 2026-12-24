import CoordsDesign
import CoordsPresentation
import SwiftUI

struct CoordsView: View {
    @State private var viewModel: CoordsViewModel
    @Environment(\.scenePhase) private var scenePhase

    init(viewModel: CoordsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: CoordsSpacing.large) {
            ScreenHeader(title: "Coords", subtitle: "Your location, to the metre") {
                headingBadge
            }
            .coordsAnimation(CoordsMotion.badgeAppearance, value: viewModel.headingBadge == nil)
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .coordsAnimation(CoordsMotion.stateChange, value: viewModel.state)
        }
        .padding(.horizontal, CoordsSpacing.large)
        .padding(.top, CoordsSpacing.medium)
        .padding(.bottom, CoordsSpacing.small)
        .frame(maxWidth: CoordsMetrics.maxContentWidth)
        .frame(maxWidth: .infinity)
        .background { AnimatedBackground() }
        .task { await viewModel.onAppear() }
        .task(id: scenePhase) { await viewModel.trackHeading(whileActive: scenePhase == .active) }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            viewModel.sceneDidBecomeActive()
        }
    }

    @ViewBuilder
    private var headingBadge: some View {
        if let badge = viewModel.headingBadge {
            CompassBadge(model: badge)
                .transition(.scale.combined(with: .opacity))
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.content {
        case .blank:
            Color.clear
        case .locating:
            LocatingView()
                .transition(.opacity)
        case .coordinates(let card):
            CoordinatesPanel(viewModel: viewModel, card: card)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
        case .status(let status):
            StatusMessageView(
                systemImage: status.systemImage,
                title: status.title,
                message: status.message,
                actionTitle: status.actionTitle,
                action: viewModel.performStatusAction
            )
            .transition(.opacity)
        }
    }
}

#Preview {
    AppDIContainer().makeCoordsScreen()
}
