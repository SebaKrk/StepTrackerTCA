//
//  NightVitalsCardView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import ComposableArchitecture
import SharedModels
import SwiftUI

@ViewAction(for: NightVitalsCardFeature.self)
struct NightVitalsCardView: View {

    // MARK: - Properties

    /// The store that drives the card.
    @Bindable var store: StoreOf<NightVitalsCardFeature>

    /// Room for the icon, title, two-line message and button, growing with the text size.
    @ScaledMetric(relativeTo: .caption) private var needsAccessHeight: CGFloat = 140

    // MARK: - Body

    var body: some View {
        if store.isVisible {
            card
                .transition(.opacity)
                .navigationDestination(
                    item: $store.scope(
                        state: \.destination?.details,
                        action: \.destination.details)) { detailStore in
                            NightVitalsDetailView(store: detailStore)
                        }
        }
    }

    // MARK: - SubViews

    /// The card, locked behind Pro like the tiles above it.
    private var card: some View {
        GroupBox {
            cardContent
        } label: {
            header
        }
        .styledGroupBox()
        .skeleton(isLoading: store.isLoading)
        .disabled(store.isLocked)
        .accessibilityHidden(store.isLocked)
        .subscriptionOverlay(
            contentState: store.overlayState,
            subscriptionTier: store.subscriptionTier,
            feature: .healthCards,
            onUnlockTapped: {
                send(.unlockButtonTapped)
            })
    }

    /// The readings, their skeleton, or the offer of Health access.
    @ViewBuilder
    private var cardContent: some View {
        switch store.content {
        case .loading:
            loadingContent
        case let .ready(snapshot):
            readingsContent(snapshot)
        case .needsAccess:
            needsAccessContent
        case .awaitingSleepData, .noData:
            // Never drawn: `isVisible` keeps the card out in these two.
            EmptyView()
        }
    }

    /// The shape of a loaded card, which the skeleton draws until Health answers.
    private var loadingContent: some View {
        readingsContent(placeholderSnapshot)
            .accessibilityHidden(true)
    }

    /// The title, which opens the details when there are readings.
    @ViewBuilder
    private var header: some View {
        if store.hasDetails {
            Button {
                send(.showDetailsButtonTapped)
            } label: {
                headerContent
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(.secondary)
        } else {
            headerContent
        }
    }

    /// Icon, title and, when there is a screen behind it, a chevron.
    private var headerContent: some View {
        VStack {
            HStack {
                Group {
                    Image(systemName: "moon.stars.fill")
                        .accessibilityHidden(true)
                    Text(String(localized: "Night vitals", bundle: .main))
                    Spacer()
                    if store.hasDetails {
                        Image(systemName: "chevron.right")
                            .accessibilityHidden(true)
                    }
                }
                .foregroundColor(.gray)
                .font(.caption)
            }

            Divider()
        }
    }

    /// The three readings side by side and one line of summary.
    private func readingsContent(_ snapshot: NightVitalsSnapshot) -> some View {
        VStack(spacing: 8) {
            HStack(alignment: .top, spacing: 0) {
                ForEach(snapshot.readings) { reading in
                    NightVitalReadingView(reading: reading)
                }
            }
            Divider()
            summaryLine(snapshot.summary)
        }
        .padding(.vertical, 8)
        .transition(.opacity)
    }

    /// Says how many readings left the typical range.
    private func summaryLine(_ summary: NightVitalsSummary) -> some View {
        Text(summaryText(for: summary))
            .font(.caption)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
            .contentTransition(.opacity)
            .animation(.default, value: summary)
    }

    /// Offered before Health has been asked for these types; the same screen the tiles above show.
    private var needsAccessContent: some View {
        OverlayView.unauthorized(
            message: String(localized: "Breathing, blood oxygen and wrist temperature from sleep.", bundle: .main)
        ) {
            send(.grantAccessButtonTapped)
        }
        .frame(minHeight: needsAccessHeight)
        .transition(.opacity)
    }

    // MARK: - Helpers

    /// Stand-in readings; the skeleton hides the numbers and keeps only their size.
    private var placeholderSnapshot: NightVitalsSnapshot {
        NightVitalsSnapshot(
            readings: NightVitalType.allCases.map {
                NightVitalReading(type: $0, value: 35.5, typicalRange: nil)
            }
        )
    }

    /// The summary in words.
    private func summaryText(for summary: NightVitalsSummary) -> String {
        switch summary {
        case .allWithinRange:
            return String(localized: "All within your typical range", bundle: .main)
        case let .outsideRange(count, total):
            return String(localized: "\(count) of \(total) outside your typical range", bundle: .main)
        case .notEnoughNights:
            return String(localized: "Typical range after 7 nights", bundle: .main)
        case .noReading:
            return String(localized: "No reading last night", bundle: .main)
        }
    }

}

// MARK: - Preview

#Preview("Loading") {
    NightVitalsCardView(
        store: Store(initialState: .preview(.loading)) {
            NightVitalsCardFeature()
        }
    )
    .padding()
}

#Preview("All within range") {
    NightVitalsCardView(
        store: Store(initialState: .preview(.ready(.previewWithinRange))) {
            NightVitalsCardFeature()
        }
    )
    .padding()
}

#Preview("Two outside range") {
    NightVitalsCardView(
        store: Store(initialState: .preview(.ready(.previewMixed))) {
            NightVitalsCardFeature()
        }
    )
    .padding()
}

#Preview("All outside range") {
    NightVitalsCardView(
        store: Store(initialState: .preview(.ready(.previewOutsideRange))) {
            NightVitalsCardFeature()
        }
    )
    .padding()
}

#Preview("Learning typical range") {
    NightVitalsCardView(
        store: Store(initialState: .preview(.ready(.previewLearning))) {
            NightVitalsCardFeature()
        }
    )
    .padding()
}

#Preview("Missing reading") {
    NightVitalsCardView(
        store: Store(initialState: .preview(.ready(.previewMissingReading))) {
            NightVitalsCardFeature()
        }
    )
    .padding()
}

#Preview("Needs Health access") {
    NightVitalsCardView(
        store: Store(initialState: .preview(.needsAccess)) {
            NightVitalsCardFeature()
        }
    )
    .padding()
}
