//
//  ExerciseEditorView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Sciuba on 21/02/2026.
//

import ComposableArchitecture
import SharedModels
import SwiftUI

@ViewAction(for: ExerciseEditorFeature.self)
struct ExerciseEditorView: View {

    // MARK: - Properties

    @Bindable var store: StoreOf<ExerciseEditorFeature>

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                exerciseGroupBox
                targetGroupBox
                weightGroupBox
                notesGroupBox
            }
            .padding()
        }
        .navigationTitle(store.navigationTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbarContent }
        .alert($store.scope(state: \.alert, action: \.alert))
        .safeAreaInset(edge: .bottom) {
            if store.mode == .edit {
                bottomBar
            }
        }
        .navigationDestination(
            item: $store.scope(state: \.destination?.picker, action: \.destination.picker)
        ) { store in
            ExercisePickerView(store: store)
        }
        .navigationDestination(
            item: $store.scope(state: \.destination?.partPicker, action: \.destination.partPicker)
        ) { store in
            ExercisePickerView(store: store)
        }
        .background(
            LinearGradient(
                colors: [store.color.opacity(0.25), .clear],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        )
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button { send(.saveTapped) } label: {
                Text("Save").fontWeight(.semibold)
            }
            .disabled(store.isSaveDisabled)
        }
    }

    // MARK: - Exercise GroupBox

    private var exerciseGroupBox: some View {
        GroupBox {
            VStack(spacing: 0) {
                if store.isComplex {
                    complexPartsRows
                } else {
                    singleMovementRows
                }
            }
            .animation(.default, value: store.draft.complexParts)
        } label: {
            groupBoxHeader("Exercise", toggleTitle: "Bar complex", isOn: Binding(
                get: { store.isComplex },
                set: { send(.complexToggled($0)) }
            ))
        }
        .styledGroupBox()
    }

    @ViewBuilder
    private var singleMovementRows: some View {
        exerciseTypeRow
        if store.draft.type.supportsEquipmentSelection {
            Divider().padding(.leading)
            equipmentSelectionRow
        }
        if store.draft.type == .unknown {
            Divider().padding(.leading)
            customNameRow
        }
    }

    @ViewBuilder
    private var complexPartsRows: some View {
        ForEach(Array((store.draft.complexParts ?? []).enumerated()), id: \.offset) { index, part in
            complexPartRow(part, index: index)
            Divider().padding(.leading)
        }
        addComplexPartRow
    }

    private var exerciseTypeRow: some View {
        editorRow {
            Text("Type").foregroundStyle(.secondary)
            Spacer()
            Button { send(.pickExerciseTapped) } label: {
                HStack(spacing: 4) {
                    Text(store.draft.type.displayName)
                        .foregroundStyle(.primary)
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
            .buttonStyle(.plain)
        }
    }

    private var equipmentSelectionRow: some View {
        editorRow {
            Text("Equipment").foregroundStyle(.secondary)
            Spacer()
            Menu {
                Button {
                    send(.equipmentSelectionChanged(.automatic))
                } label: {
                    equipmentOption(automaticEquipmentTitle, selection: .automatic)
                }
                Button {
                    send(.equipmentSelectionChanged(.none))
                } label: {
                    equipmentOption(String(localized: "None"), selection: .none)
                }
                ForEach(Equipment.allCases, id: \.self) { equipment in
                    Button {
                        send(.equipmentSelectionChanged(.equipment(equipment)))
                    } label: {
                        equipmentOption(equipment.displayName, selection: .equipment(equipment))
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Text(selectedEquipmentTitle)
                        .foregroundStyle(.primary)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
        }
    }

    private var automaticEquipmentTitle: String {
        if let equipment = store.automaticEquipment {
            return String(localized: "Automatic · \(equipment.displayName)")
        }
        return String(localized: "Automatic")
    }

    private var selectedEquipmentTitle: String {
        switch store.equipmentSelectionForPicker {
        case .automatic: automaticEquipmentTitle
        case .none: String(localized: "None")
        case let .equipment(equipment): equipment.displayName
        }
    }

    private func equipmentOption(
        _ title: String,
        selection: ExerciseEquipmentSelection
    ) -> some View {
        HStack {
            Text(title)
            Spacer()
            if selection == store.equipmentSelectionForPicker {
                Image(systemName: "checkmark")
            }
        }
    }

    private func complexPartRow(_ part: ExerciseType, index: Int) -> some View {
        editorRow {
            Text(part.displayName)
            Spacer()
            Button { send(.removeComplexPart(index: index)) } label: {
                Image(systemName: "minus.circle.fill").foregroundStyle(.red.opacity(0.7))
            }
            .buttonStyle(.plain)
        }
    }

    private var addComplexPartRow: some View {
        editorRow {
            Button { send(.addComplexPartTapped) } label: {
                Label("Add movement", systemImage: "plus.circle.fill")
            }
            .tint(store.color)
            Spacer()
        }
    }

    private var customNameRow: some View {
        editorRow {
            Text("Name").foregroundStyle(.secondary)
            Spacer()
            TextField("e.g. Wall Sit", text: Binding(
                get: { store.draft.customName ?? "" },
                set: { store.send(.binding(.set(\.draft.customName, $0.isEmpty ? nil : $0))) }
            ))
            .multilineTextAlignment(.trailing)
            .frame(maxWidth: 200)
        }
    }

    // MARK: - Target GroupBox

    private var targetGroupBox: some View {
        GroupBox {
            VStack(spacing: 0) {
                if showsMaxEffortRow {
                    maxEffortRow
                    Divider().padding(.leading)
                }
                targetTypeRow
                if let sets = store.draft.plannedSets {
                    Divider().padding(.leading)
                    setsCountRow(count: sets.count)
                    ForEach(Array(sets.enumerated()), id: \.offset) { index, set in
                        Divider().padding(.leading)
                        setRow(number: index + 1, reps: set.reps, index: index)
                    }
                } else if !store.draft.isMaxEffort {
                    Divider().padding(.leading)
                    targetValueRow
                }
            }
            .animation(.default, value: store.draft.isMaxEffort)
            .animation(.default, value: store.isTargetEnabled)
        } label: {
            groupBoxHeader("Target", isOn: Binding(
                get: { store.isTargetEnabled },
                set: { send(.targetToggled($0)) }
            ))
        }
        .styledGroupBox()
    }

    /// The "Max effort" switch comes first, since it decides whether a value follows the unit.
    private var showsMaxEffortRow: Bool {
        store.isTargetEnabled && store.draft.plannedSets == nil
    }

    /// Switch that turns the exercise into a "max": no value, only the unit it counts.
    private var maxEffortRow: some View {
        editorRow {
            Text("Max effort").foregroundStyle(.secondary)
            Spacer()
            Toggle("", isOn: Binding(
                get: { store.draft.isMaxEffort },
                set: { send(.maxEffortToggled($0)) }
            ))
            .labelsHidden()
            .tint(store.color)
            .fixedSize()
        }
    }

    private var targetTypeRow: some View {
        editorRow {
            Text("Type").foregroundStyle(.secondary)
            Spacer()
            Picker("", selection: Binding(
                get: {
                    store.draft.plannedSets != nil && !store.draft.isMaxEffort
                        ? .sets
                        : store.selectedTargetType
                },
                set: { send(.targetTypeChanged($0)) }
            )) {
                ForEach(store.targetTypeChoices, id: \.self) { type in
                    Text(type.displayName).tag(type)
                }
            }
            .labelsHidden()
            .pickerStyle(.menu)
            .disabled(!store.isTargetEnabled)
        }
    }

    private var targetValueRow: some View {
        editorRow {
            Text("Value").foregroundStyle(.secondary)
            Spacer()
            if let target = store.draft.target {
                HStack(spacing: 4) {
                    TextField("", text: Binding(
                        get: { "\(target.value)" },
                        set: { if let v = Int($0), v > 0 { send(.targetValueChanged(v)) } }
                    ))
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 70)
                    Text(target.targetType.displayName.lowercased())
                        .foregroundStyle(.secondary)
                }
            } else {
                Text("None").foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Sets Rows (Target type = sets)

    private func setRow(number: Int, reps: Int, index: Int) -> some View {
        editorRow {
            Text("Set \(number)").foregroundStyle(.secondary)
            Spacer()
            Stepper("\(reps)", value: Binding(
                get: { reps },
                set: { send(.setRepsChanged(index: index, reps: $0)) }
            ), in: 1...999)
            .fixedSize()
        }
    }

    private func setsCountRow(count: Int) -> some View {
        editorRow {
            Text("Number of sets").foregroundStyle(.secondary)
            Spacer()
            Stepper("\(count)", value: Binding(
                get: { count },
                set: { send(.setsCountChanged($0)) }
            ), in: 1...20)
            .fixedSize()
        }
    }

    // MARK: - Weight GroupBox

    private var weightGroupBox: some View {
        GroupBox {
            if let weight = store.draft.weight {
                VStack(spacing: 0) {
                    weightRow("Men", value: Binding(
                        get: { weight.men ?? 0 },
                        set: { store.send(.binding(.set(\.draft.weight, WeightConfiguration(men: $0, women: weight.women)))) }
                    ))
                    Divider().padding(.leading)
                    weightRow("Women", value: Binding(
                        get: { weight.women ?? 0 },
                        set: { store.send(.binding(.set(\.draft.weight, WeightConfiguration(men: weight.men, women: $0)))) }
                    ))
                }
            } else {
                emptyRow("No weight prescribed")
            }
        } label: {
            groupBoxHeader("Weight", isOn: Binding(
                get: { store.draft.weight != nil },
                set: { enabled in
                    store.send(.binding(.set(
                        \.draft.weight,
                        enabled ? store.defaultWeight : nil
                    )))
                }
            ))
        }
        .styledGroupBox()
    }

    private func weightRow(_ label: String, value: Binding<Double>) -> some View {
        editorRow {
            Text(label).foregroundStyle(.secondary)
            Spacer()
            Stepper(
                "\(value.wrappedValue.formatted(.number.precision(.fractionLength(0...1)))) kg",
                value: value,
                in: 0.5...500,
                step: store.weightStep
            )
            .fixedSize()
        }
    }

    // MARK: - Bottom Bar

    private var bottomBar: some View {
        HStack {
            Button {
                send(.deleteTapped)
            } label: {
                Image(systemName: "trash")
                    .font(.title3)
                    .foregroundStyle(.red.opacity(0.6))
                    .frame(width: 52, height: 52)
                    .glassEffect(.regular.interactive(), in: Circle())
            }
            .buttonStyle(.plain)
            Spacer()
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }

    // MARK: - Notes GroupBox

    private var notesGroupBox: some View {
        GroupBox {
            TextField("Coaching cues, scaling options...", text: $store.draft.info, axis: .vertical)
                .lineLimit(2...)
                .padding(.horizontal, 4)
                .padding(.vertical, 10)
        } label: {
            groupBoxHeader("Notes")
        }
        .styledGroupBox()
    }

    // MARK: - Helpers

    private func groupBoxHeader(_ title: String) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.headline)
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
            Divider()
        }
    }

    /// A header whose switch is named, for a switch that does not clear the section like Target's.
    private func groupBoxHeader(_ title: String, toggleTitle: LocalizedStringKey, isOn: Binding<Bool>) -> some View {
        VStack(spacing: 4) {
            HStack {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Spacer()
                Text(toggleTitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Toggle("", isOn: isOn)
                    .labelsHidden()
                    .tint(store.color)
                    .fixedSize()
            }
            Divider()
        }
    }

    private func groupBoxHeader(_ title: String, isOn: Binding<Bool>) -> some View {
        VStack(spacing: 4) {
            HStack {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Spacer()
                Toggle("", isOn: isOn)
                    .labelsHidden()
                    .tint(store.color)
                    .fixedSize()
            }
            Divider()
        }
    }

    @ViewBuilder
    private func editorRow<Content: View>(
        @ViewBuilder content: () -> Content
    ) -> some View {
        HStack { content() }
            .padding(.vertical, 10)
            .padding(.horizontal, 4)
    }

    private func emptyRow(_ text: String) -> some View {
        Text(text)
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 8)
    }
}
