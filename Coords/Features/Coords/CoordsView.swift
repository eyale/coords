import CoordsDomain
import CoordsPresentation
import SwiftUI
import UIKit

struct CoordsView: View {
    @State private var viewModel: CoordsViewModel
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @State private var isChoosingMap = false
    @State private var refreshTaps = 0
    @State private var hasAppeared = false

    init(viewModel: CoordsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.l) {
            header
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .animation(.smooth(duration: 0.35), value: viewModel.state)
        }
        .padding(.horizontal, Theme.Spacing.l)
        .padding(.top, Theme.Spacing.m)
        .padding(.bottom, Theme.Spacing.s)
        .frame(maxWidth: 560)
        .frame(maxWidth: .infinity)
        .background { AnimatedBackground() }
        .task { await viewModel.onAppear() }
        .task { await viewModel.trackHeading() }
        .onChange(of: scenePhase) { _, phase in
            // Coming back from Settings after granting access.
            if phase == .active, viewModel.state == .denied {
                Task { await viewModel.locate() }
            }
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            headerTitles
            Spacer(minLength: Theme.Spacing.s)
            if let heading = viewModel.heading {
                CompassBadge(heading: heading)
                    .padding(.top, Theme.Spacing.m + 4)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.heading == nil)
    }

    private var headerTitles: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("Coords")
                .font(.largeTitle.bold())
                .foregroundStyle(Theme.Colors.inkPrimary)
            Text("Your location, to the metre")
                .font(.subheadline)
                .foregroundStyle(Theme.Colors.inkSecondary)
        }
        .padding(.top, Theme.Spacing.m)
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle:
            Color.clear
        case .loading where viewModel.lastCoordinate == nil:
            LocatingView()
                .transition(.opacity)
        case .loading, .loaded:
            if let coordinate = viewModel.lastCoordinate {
                loaded(coordinate)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        case .denied:
            MessageView(
                systemImage: "location.slash",
                title: "Location access is off",
                message: "Turn on location for Coords in Settings to see your coordinates.",
                actionTitle: "Open Settings"
            ) {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            .transition(.opacity)
        case .failed:
            MessageView(
                systemImage: "location.magnifyingglass",
                title: "Can't find you yet",
                message: "Check that Location Services are on, then try again. Moving closer to a window helps.",
                actionTitle: "Try again"
            ) {
                Task { await viewModel.locate() }
            }
            .transition(.opacity)
        }
    }

    private func loaded(_ coordinate: Coordinate) -> some View {
        VStack(spacing: Theme.Spacing.m) {
            CoordinateCard(
                coordinate: coordinate,
                isRefreshing: viewModel.isLoading,
                format: viewModel.secondaryFormat,
                onCycleFormat: { viewModel.cycleFormat() }
            )
                .offset(y: hasAppeared ? 0 : 24)
                .opacity(hasAppeared ? 1 : 0)
            Spacer(minLength: 0)
            actions(coordinate)
                .offset(y: hasAppeared ? 0 : 40)
                .opacity(hasAppeared ? 1 : 0)
                .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.15), value: hasAppeared)
        }
        .onAppear {
            // Card first, then the buttons follow.
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.05)) { hasAppeared = true }
        }
    }

    private func actions(_ coordinate: Coordinate) -> some View {
        VStack(spacing: Theme.Spacing.s + 4) {
            Button {
                isChoosingMap = true
            } label: {
                Label("Open in Maps", systemImage: "map")
            }
            .buttonStyle(.coordsPrimary)
            .confirmationDialog("Open in", isPresented: $isChoosingMap, titleVisibility: .visible) {
                ForEach(viewModel.mapProviders, id: \.id) { provider in
                    Button(provider.name) {
                        if let url = viewModel.mapURL(for: provider) { openURL(url) }
                    }
                }
            }

            HStack(spacing: Theme.Spacing.s + 4) {
                ShareLink(item: CoordinateFormatter.shareText(coordinate)) {
                    Label("Share", systemImage: "square.and.arrow.up")
                }
                .buttonStyle(.coordsSecondary)

                Button {
                    refreshTaps += 1
                    Task { await viewModel.locate() }
                } label: {
                    Label {
                        Text("Refresh")
                    } icon: {
                        Image(systemName: "arrow.clockwise")
                            .symbolEffect(.bounce, value: refreshTaps)
                    }
                }
                .sensoryFeedback(.impact(weight: .light), trigger: refreshTaps)
                .buttonStyle(.coordsSecondary)
                .disabled(viewModel.isLoading)
            }
        }
    }
}

#Preview {
    AppDIContainer().makeCoordsScreen()
}
