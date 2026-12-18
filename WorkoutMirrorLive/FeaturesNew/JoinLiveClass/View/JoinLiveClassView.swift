//
//  JoinLiveClassView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 23/05/2026.
//

import ComposableArchitecture
import SharedModels
import SwiftUI

@ViewAction(for: JoinLiveClassFeature.self)
struct JoinLiveClassView: View {

    @Bindable var store: StoreOf<JoinLiveClassFeature>

    var body: some View {
        NavigationStack {
            ScrollView {
                content
                    .padding()
            }
            .safeAreaInset(edge: .bottom) {
                actionButtons
                    .padding()
            }
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
        }
        .animation(.default, value: store.phase)
        // BEZ `.background(systemBackground)` — sheet w iOS 26 ma natywny Liquid Glass background.
        // Nakładanie własnego color przesłoniłoby go.
        .onAppear { send(.viewDidAppear) }
        .fullScreenCover(
            isPresented: Binding(
                get: { store.isShowingScanner },
                set: { newValue in
                    // Swipe-down (newValue=false) → send scannerDismissed żeby reducer
                    // synchronizował state. iOS automatycznie zamyka cover'a.
                    if !newValue { send(.scannerDismissed) }
                }
            )
        ) {
            scannerCover
        }
        .sheet(
            item: $store.scope(state: \.nicknamePrompt, action: \.nicknamePrompt),
            onDismiss: { send(.nicknamePromptDismissed) }
        ) { nicknameStore in
            NicknamePromptView(store: nicknameStore)
                .presentationDetents([.medium])
        }
    }

    /// FullScreenCover content z QR scannerem. Po successful scan reducer
    /// zamknie cover (`isShowingScanner = false`) + auto-trigger BLE handshake.
    private var scannerCover: some View {
        ZStack(alignment: .topLeading) {
            scannerCameraView
            scannerCloseButton
        }
    }

    /// Live camera preview — `AVCaptureSession`-backed scanner. Po pierwszym scan'ie
    /// wywołuje `qrScanned` action z JSON payload (decoded w reducerze).
    private var scannerCameraView: some View {
        QRScannerView { jsonString in
            send(.qrScanned(jsonString: jsonString))
        }
        .ignoresSafeArea()
    }

    /// Glass-circle close button w lewym górnym rogu (Apple iOS 26 convention dla
    /// single-symbol dismiss buttons — circle shape pasuje proporcjonalnie do `xmark`).
    private var scannerCloseButton: some View {
        Button {
            send(.scannerDismissed)
        } label: {
            Image(systemName: "xmark")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
                .padding(2)
        }
        .buttonStyle(.glass)
        .padding()
    }

    // MARK: - Private views (struktura)

    /// Icon, headline, message and the nick for the current phase, directly on the sheet.
    private var content: some View {
        VStack(spacing: 16) {
            statusIcon
            Text(headline)
                .font(.title2)
                .multilineTextAlignment(.center)
            messageText
            details
        }
        .frame(maxWidth: .infinity)
    }

    /// A spinner while searching, otherwise a plain symbol.
    @ViewBuilder
    private var statusIcon: some View {
        switch store.phase {
        case .idle:
            symbolImage("qrcode", color: .blue)
        case .searching:
            ProgressView()
                .controlSize(.large)
        case .connected:
            symbolImage("checkmark.circle.fill", color: .green)
        case .connectionLost:
            symbolImage("qrcode", color: .orange)
        }
    }

    /// The symbol shown above the headline.
    private func symbolImage(_ symbol: String, color: Color) -> some View {
        Image(systemName: symbol)
            .symbolRenderingMode(.hierarchical)
            .font(.system(size: 56))
            .foregroundStyle(color)
    }

    /// The explanation under the headline; none while searching.
    @ViewBuilder
    private var messageText: some View {
        if let message {
            Text(message)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    /// The class, when its code was scanned, and the nick, as plain lines.
    private var details: some View {
        VStack(spacing: 4) {
            if let gymName = store.scannedQRPayload?.gymName {
                detailLine(title: classLabel, value: gymName)
            }
            if store.hasNickname {
                detailLine(title: nickLabel, value: store.nick)
                    .transition(.opacity)
            }
        }
        .font(.callout)
        .animation(.default, value: store.hasNickname)
    }

    /// One label and its value side by side.
    private func detailLine(title: String, value: String) -> some View {
        HStack(spacing: 6) {
            Text(title)
                .foregroundStyle(.secondary)
            Text(value)
        }
    }

    /// The buttons for the current phase.
    @ViewBuilder
    private var actionButtons: some View {
        switch store.phase {
        case .idle:
            scanButton(title: scanTitle)
        case .searching:
            leaveButton(title: cancelSearchTitle)
        case .connected:
            leaveButton(title: leaveTitle)
        case .connectionLost:
            connectionLostButtons
        }
    }

    /// After a lost link or a refused code: scan again above, leave below.
    private var connectionLostButtons: some View {
        VStack(spacing: 12) {
            scanButton(title: rescanTitle)
            leaveButton(title: leaveTitle)
        }
    }

    /// The one prominent button: opens the QR scanner.
    private func scanButton(title: String) -> some View {
        Button {
            send(.joinTapped)
        } label: {
            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.glassProminent)
        .tint(.blue)
        .controlSize(.extraLarge)
        .buttonBorderShape(.capsule)
    }

    /// A quiet button with red text, so leaving is possible but not the loudest thing on screen.
    private func leaveButton(title: String) -> some View {
        Button(role: .destructive) {
            send(.leaveTapped)
        } label: {
            Text(title)
                .font(.headline)
                .foregroundStyle(.red)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.glass)
        .controlSize(.extraLarge)
        .buttonBorderShape(.capsule)
    }

    // MARK: - Private content (implementacja)

    /// The headline for the current phase.
    private var headline: String {
        switch store.phase {
        case .idle: idleTitle
        case .searching: searchingTitle
        case .connected: sendingTitle
        case .connectionLost: store.isSessionRejected ? newCodeTitle : connectionLostTitle
        }
    }

    /// The explanation for the current phase; `nil` while searching.
    private var message: String? {
        switch store.phase {
        case .idle: idleSubtitle
        case .searching: nil
        case .connected: connectedSubtitle
        case .connectionLost: store.isSessionRejected ? sessionRejectedSubtitle : connectionLostSubtitle
        }
    }

    /// Title of the sheet.
    private var navigationTitle: String { String(localized: "Join a class", bundle: .main) }

    /// Title of the invitation to scan.
    private var idleTitle: String { String(localized: "Scan the code from the iPad", bundle: .main) }

    /// What the display will show once the athlete has joined.
    private var idleSubtitle: String { String(localized: "Your heart rate will appear on the Gym Room display.", bundle: .main) }

    /// Label of the spinner while looking for the class.
    private var searchingTitle: String { String(localized: "Looking for class...", bundle: .main) }

    /// The message while connected.
    private var connectedSubtitle: String { String(localized: "Your heart rate is visible on the Gym Room display.", bundle: .main) }

    /// Title after the link was lost for five minutes.
    private var connectionLostTitle: String { String(localized: "Connection lost", bundle: .main) }

    /// Text after the link was lost for five minutes.
    private var connectionLostSubtitle: String { String(localized: "Couldn't reach the class for 5 minutes. Your workout is still recording.", bundle: .main) }

    /// Title when the host refused the session token.
    private var newCodeTitle: String { String(localized: "New QR code needed", bundle: .main) }

    /// Text when the host refused the session token.
    private var sessionRejectedSubtitle: String { String(localized: "This class has a new QR code. Scan it again to join. Your workout is still recording.", bundle: .main) }

    /// Label of the class row.
    private var classLabel: String { String(localized: "Class", bundle: .main) }

    /// Label of the nick row.
    private var nickLabel: String { String(localized: "Nick", bundle: .main) }

    /// Headline while connected.
    private var sendingTitle: String { String(localized: "Sending heart rate", bundle: .main) }

    /// Title of the button that opens the scanner.
    private var scanTitle: String { String(localized: "Scan QR code", bundle: .main) }

    /// Title of the button that scans again after a lost link or a refused code.
    private var rescanTitle: String { String(localized: "Scan again", bundle: .main) }

    /// Title of the button that stops the search.
    private var cancelSearchTitle: String { String(localized: "Cancel search", bundle: .main) }

    /// Title of the button that leaves the class.
    private var leaveTitle: String { String(localized: "Leave class", bundle: .main) }
}

#Preview("Idle") {
    JoinLiveClassView(
        store: Store(initialState: JoinLiveClassFeature.State()) {
            JoinLiveClassFeature()
        }
    )
}

#Preview("Connected") {
    var state = JoinLiveClassFeature.State()
    state.phase = .connected
    state.scannedQRPayload = QRSessionPayload(token: UUID(), iPadID: UUID(), gymName: "Morning CrossFit")
    return JoinLiveClassView(
        store: Store(initialState: state) {
            JoinLiveClassFeature()
        }
    )
}

#Preview("Connection lost") {
    var state = JoinLiveClassFeature.State()
    state.phase = .connectionLost
    state.isSessionRejected = true
    return JoinLiveClassView(
        store: Store(initialState: state) {
            JoinLiveClassFeature()
        }
    )
}
