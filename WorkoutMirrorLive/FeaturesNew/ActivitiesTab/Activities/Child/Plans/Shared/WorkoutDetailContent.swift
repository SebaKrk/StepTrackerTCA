//
//  WorkoutDetailContent.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Sciuba on 12/02/2026.
//
//  Shared workout detail UI used by both WorkoutPreviewView and PlanDetailView.

import SharedModels
import SwiftUI

/// Displays a full TrainingSession — summary card, warmup, WODs, cooldown.
///
/// Both WorkoutPreviewView (scan flow) and PlanDetailView (plans list) use this
/// component. The warmup/cooldown sections are collapsible via bindings.
struct WorkoutDetailContent: View {

    let session: TrainingSession
    let isWarmupExpanded: Binding<Bool>
    let isCooldownExpanded: Binding<Bool>
    /// Open scan findings per block id; empty everywhere but the scan preview.
    var blockFlagCounts: [UUID: Int] = [:]
    /// Movements with an open scan finding; empty everywhere but the scan preview.
    var flaggedExerciseIds: Set<UUID> = []

    var body: some View {
        VStack(spacing: 12) {
            summaryCard

            if let warmUp = session.warmUp {
                warmupCard(warmUp)
            }

            ForEach(session.workouts) { workout in
                wodCard(workout)
            }

            if let coolDown = session.coolDown {
                cooldownCard(coolDown)
            }
        }
    }

    // MARK: - Summary Card

    private var summaryCard: some View {
        GroupBox {
            VStack(spacing: 12) {
                HStack(spacing: 0) {
                    statColumn(title: String(localized: "Duration", bundle: .main), value: formatDuration(), alignment: .leading)
                        .frame(maxWidth: 110)
                    statColumn(title: String(localized: "Location", bundle: .main), value: session.location.title)
                        .frame(maxWidth: 90)
                    statColumn(title: String(localized: "Type", bundle: .main), value: formatTypes(), isLast: true)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(4)
        } label: {
            VStack {
                sessionHeader
                Divider()
            }
        }
        .styledGroupBox()
    }

    private var sessionHeader: some View {
        HStack {
            Image(systemName: session.activity.iconName.replacingOccurrences(of: ".circle.fill", with: ""))
                .resizable()
                .scaledToFit()
                .foregroundColor(.primary)
                .frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(session.title)
                    .foregroundColor(.primary)
                    .font(.title2)
                    .bold()
                Text(session.date, style: .date)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
    }

    // MARK: - Warmup Card

    private func warmupCard(_ warmUp: WarmUpSession) -> some View {
        GroupBox {
            DisclosureGroup(isExpanded: isWarmupExpanded) {
                sideSectionContent(
                    description: warmUp.description,
                    block: warmUp.block,
                    order: warmUp.resolvedOrder
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 4)
            } label: {
                HStack {
                    Text("Warmup")
                        .font(.headline)
                        .foregroundColor(.primary)
                    Spacer()
                    if let time = warmUp.time {
                        Text("\(time) min")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .styledGroupBox()
    }

    // MARK: - WOD Card

    private func wodCard(_ workout: WorkoutSessionNew) -> some View {
        GroupBox {
            WorkoutBlockContent(workout: workout, flaggedExerciseIds: flaggedExerciseIds)
                .padding(4)
        } label: {
            VStack {
                HStack {
                    Text(workout.name)
                        .font(.headline)
                        .foregroundColor(.primary)
                    Spacer()
                    if let count = blockFlagCounts[workout.id], count > 0 {
                        flagBadge(count)
                    }
                }
                Divider()
            }
        }
        .styledGroupBox()
    }

    // MARK: - Side Section Content

    /// Warm-up or cool-down body: notes and block in the order the plan chose.
    private func sideSectionContent(
        description: String,
        block: WorkoutSessionNew?,
        order: SideBlockOrder
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if order == .blockFirst {
                sideBlock(block)
                if block != nil && !description.isEmpty { Divider() }
                sideNotes(description)
            } else {
                sideNotes(description)
                if block != nil && !description.isEmpty { Divider() }
                sideBlock(block)
            }
        }
    }

    @ViewBuilder
    private func sideNotes(_ description: String) -> some View {
        if !description.isEmpty {
            Text(description)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private func sideBlock(_ block: WorkoutSessionNew?) -> some View {
        if let block {
            WorkoutBlockContent(workout: block, flaggedExerciseIds: flaggedExerciseIds)
        }
    }

    // MARK: - Flag Badge

    private func flagBadge(_ count: Int) -> some View {
        Label("\(count)", systemImage: "exclamationmark.triangle.fill")
            .font(.caption)
            .fontWeight(.semibold)
            .foregroundStyle(.orange)
    }

    // MARK: - Cooldown Card

    private func cooldownCard(_ coolDown: CoolDownSession) -> some View {
        GroupBox {
            DisclosureGroup(isExpanded: isCooldownExpanded) {
                sideSectionContent(
                    description: coolDown.description,
                    block: coolDown.block,
                    order: coolDown.resolvedOrder
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 4)
            } label: {
                HStack {
                    Text("Cooldown")
                        .font(.headline)
                        .foregroundColor(.primary)
                    Spacer()
                    if let time = coolDown.time {
                        Text("\(time) min")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .styledGroupBox()
    }

    // MARK: - Stat Column

    private func statColumn(
        title: String,
        value: String,
        alignment: HorizontalAlignment = .center,
        isLast: Bool = false
    ) -> some View {
        HStack(spacing: 0) {
            VStack(alignment: alignment, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.subheadline)
                    .foregroundColor(.primary)
                    .bold()
                    .minimumScaleFactor(0.8)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: Alignment(horizontal: alignment, vertical: .center))

            if !isLast {
                Divider()
                    .frame(height: 36)
            }
        }
    }

    // MARK: - Helpers

    private func formatDuration() -> String {
        let total = session.plannedTotalMinutes
        return total > 0 ? "~\(total) min" : "–"
    }

    private func formatTypes() -> String {
        let types = Array(Set(session.workouts.map { $0.type.displayName }))
        return types.isEmpty ? "–" : types.joined(separator: " · ")
    }

}
