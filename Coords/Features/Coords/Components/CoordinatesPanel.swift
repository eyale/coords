import CoordsDesign
import CoordsPresentation
import SwiftUI

struct CoordinatesPanel: View {
    @Bindable var viewModel: CoordsViewModel
    let card: CoordinateCardModel

    var body: some View {
        VStack(spacing: CoordsSpacing.medium) {
            CoordinateCard(
                model: card,
                onCopy: viewModel.copyCoordinates,
                onCycleFormat: viewModel.cycleFormat
            )
            .entranceTransition(order: 0)
            if let liveUpdates = viewModel.liveUpdates {
                LiveUpdatesToggle(endsAt: liveUpdates.endsAt, isOn: $viewModel.isLiveUpdatesOn)
                    .glassCard()
                    .entranceTransition(order: 1)
            }
            Spacer(minLength: 0)
            CoordinateActions(
                shareText: viewModel.shareText,
                isRefreshDisabled: viewModel.isLoading,
                refreshRequestCount: viewModel.refreshRequestCount,
                onOpenMaps: viewModel.presentMapPicker,
                onRefresh: viewModel.refresh
            )
            .entranceTransition(order: 2)
        }
        .confirmationDialog("Open in", isPresented: $viewModel.isMapPickerPresented, titleVisibility: .visible) {
            ForEach(viewModel.mapOptions) { option in
                Button(option.name) { viewModel.openMap(option) }
            }
        }
    }
}
