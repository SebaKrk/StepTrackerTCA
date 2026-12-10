//
//  AppViewAW.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Sciuba on 25/03/2026.
//

import ComposableArchitecture
import OSLog
import SharedModels
import SwiftUI

/// Root view of the WorkoutMirror Watch App.
///
/// Shows readiness and the workout start while no workout is active,
/// and presents `HRMirrorView` full-screen when a workout session starts.
@ViewAction(for: AppFeatureAW.self)
struct AppViewAW: View {

    // MARK: - Properties

    /// Store of the Watch app's root feature.
    @Bindable var store: StoreOf<AppFeatureAW>

    // MARK: - View

    var body: some View {
        NavigationStack {
            TabView(selection: $store.idleTab.sending(\.view.idleTabChanged)) {
                ReadinessView(
                    store: store.scope(state: \.readiness, action: \.readiness)
                )
                .tag(IdleTab.readiness)

                startTab
                    .tag(IdleTab.startWorkout)
            }
            .tabViewStyle(.page)
            // A push, not a sheet: popping it never competes with the workout's full-screen cover.
            .navigationDestination(
                item: $store.scope(state: \.workoutSetup, action: \.workoutSetup)
            ) { workoutSetupStore in
                WorkoutSetupView(store: workoutSetupStore)
            }
        }
        .fullScreenCover(
            item: $store.scope(state: \.hrMirror, action: \.hrMirror)
        ) { hrMirrorStore in
            HRMirrorView(store: hrMirrorStore)
                .onDisappear {
                    Logger.appAW.info("[AppViewAW] HRMirrorView disappeared — fullScreenCover dismissed")
                }
        }
        .onChange(of: store.hrMirror == nil) { _, isNil in
            if isNil {
                Logger.appAW.info("[AppViewAW] hrMirror state became nil — cover will dismiss")
            }
        }
        .onAppear {
            send(.onAppear)
        }
    }

    // MARK: - Subviews

    /// Start of a workout on the Watch; scrolls on the smallest cases.
    private var startTab: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 10) {
                    startWorkoutButton
                    versionLabel
                }
                .padding(.horizontal, 4)
            }
        }
    }

    /// Opens the workout setup.
    private var startWorkoutButton: some View {
        GlassIconButton(
            systemImage: "play.fill",
            title: String(localized: "Start workout"),
            diameter: 72
        ) {
            send(.startWorkoutTapped)
        }
        .symbolEffect(.bounce, value: store.idleTab == .startWorkout)
        .padding(.top, 8)
    }

    /// App version and build, for support.
    private var versionLabel: some View {
        Text(versionText)
            .font(.system(size: 9))
            .foregroundStyle(.tertiary)
            .padding(.top, 4)
    }

    private var versionText: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        return "v\(version) (\(build))"
    }
}

// MARK: - Preview

#Preview {
    AppViewAW(store: Store(initialState: AppFeatureAW.State()) {
        AppFeatureAW()
    })
}
