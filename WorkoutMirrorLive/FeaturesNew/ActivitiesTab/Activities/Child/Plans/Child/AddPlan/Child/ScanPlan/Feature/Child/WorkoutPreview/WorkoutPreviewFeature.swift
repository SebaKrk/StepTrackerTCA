//
//  WorkoutPreviewFeature.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Sciuba on 12/02/2026.
//

import ComposableArchitecture
import HealthHub
import SharedModels
import SwiftUI

/// Feature responsible for previewing a parsed workout before saving.
///
/// Displays the structured TrainingSession with all sections (warmup, workouts, cooldown)
/// and exercises. User can review the parsed data, edit it, or save it.
@Reducer
struct WorkoutPreviewFeature {

    // MARK: - Dependencies

    @Dependency(\.trainingNotesGeneratorClient) var notesClient

    // MARK: - State

    @ObservableState
    struct State {

        /// The color representing the training readiness level.
        @Shared(.inMemory(.readinessLevelColor))
        var color: Color = .gray

        /// The training session being previewed — updated after editing.
        var trainingSession: TrainingSession

        /// The plan exactly as the scan produced it; a block that differs from it was edited.
        var scannedSession: TrainingSession?

        /// The board the plan was built from; the AI chat corrects this, not the plan.
        var scannedBoard: ScannedBoard?

        /// The AI chat put aside when its sheet closed; it lives as long as this preview.
        var savedChat: PlanChatFeature.State?

        /// True once the user saved the editor; an AI correction would overwrite their changes.
        var isEditedByHand = false

        /// The consent alert was raised by the chat button, so agreeing opens the chat, not generation.
        var opensChatAfterConsent = false

        /// Doubts, defaults and fixes from the board; close by "OK" or by editing their block.
        var boardFindings: IdentifiedArrayOf<ScanFinding> = []

        /// Rules on the plan; recomputed after every edit, confirmations carried over.
        var planFindings: IdentifiedArrayOf<ScanFinding> = []

        /// Warm-up card expanded.
        var isWarmupExpanded: Bool = true

        /// Cool-down card expanded.
        var isCooldownExpanded: Bool = true

        /// Warm-up and cool-down are being generated for the sections the board did not have.
        var isGeneratingNotes = false

        /// Whether the user agreed to send plans to the AI service; asked once, revocable in settings.
        @Shared(.appStorage(.aiProcessingConsent))
        var isAIProcessingAllowed = false

        /// Everything the review card lists, board findings first.
        var findings: [ScanFinding] {
            Array(boardFindings) + Array(planFindings)
        }

        /// Saving waits until no finding is open and no generation is in flight — otherwise the plan
        /// would be stored without the sections the user just asked for.
        var canSave: Bool {
            !findings.contains(where: \.isOpen) && !isGeneratingNotes
        }

        /// Open findings per block, for the badges in the plan.
        var openFindingCountsByBlock: [UUID: Int] {
            findings.filter(\.isOpen).reduce(into: [:]) { counts, finding in
                guard let blockId = finding.blockId else { return }
                counts[blockId, default: 0] += 1
            }
        }

        /// Movements with an open finding, for the icon next to their name.
        var flaggedExerciseIds: Set<UUID> {
            Set(findings.filter(\.isOpen).compactMap(\.exerciseId))
        }

        /// The AI chat is offered while the plan is still the scan's own.
        var canCorrectWithAI: Bool {
            scannedBoard != nil && !isEditedByHand && !isGeneratingNotes
        }

        /// The board had no warm-up, no cool-down, or neither — the offer to generate them shows.
        var canGenerateNotes: Bool {
            !trainingSession.workouts.isEmpty
                && (trainingSession.warmUp == nil || trainingSession.coolDown == nil)
        }

        /// Generation failure, or the consent asked before the first generation.
        @Presents var alert: AlertState<Action.Alert>?

        @Presents var destination: Destination.State?
    }

    // MARK: - Action

    @CasePathable
    enum Action: ViewAction {

        // MARK: - View Actions

        case view(View)

        // MARK: - Internal Actions

        /// Internal — generated texts for the sections the board lacked; `nil` where the plan already had one.
        case notesGenerated(TrainingNotes)

        /// Internal — generation failed; carries the message to show.
        case notesGenerationFailed(String)

        // MARK: - Alert

        /// Generation failure alert.
        case alert(PresentationAction<Alert>)

        // MARK: - Destination

        case destination(PresentationAction<Destination.Action>)

        // MARK: - Delegate

        case delegate(Delegate)

        // MARK: - View

        @CasePathable
        enum View {

            /// Called when user taps "Edit" — opens TrainingSessionEditorFeature.
            case editButtonTapped

            /// Called when user taps "Save" — persists and dismisses.
            case saveButtonTapped

            /// Called when the user asks for a warm-up and cool-down the board did not have.
            case generateNotesTapped

            /// Toggles the warm-up card.
            case warmupToggleTapped

            /// Toggles the cool-down card.
            case cooldownToggleTapped

            /// User looked at the board and closed a doubt.
            case confirmFindingTapped(ScanFinding.ID)

            /// User wants to correct the plan by talking to the AI.
            case correctWithAITapped
        }

        // MARK: - Alert Actions

        enum Alert: Equatable {

            /// Called when the user agrees to send plans to the AI service.
            case aiProcessingAllowed
        }

        // MARK: - Delegate Actions

        enum Delegate {
            /// User saved the workout — passes session up so parent can persist.
            case saved(TrainingSession)
        }
    }

    // MARK: - Body

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {

            case .view(.editButtonTapped):
                guard !state.isGeneratingNotes else { return .none }
                state.destination = .editor(TrainingSessionEditorFeature.State(session: state.trainingSession))
                return .none

            case .view(.saveButtonTapped):
                guard state.canSave else { return .none }
                return .send(.delegate(.saved(state.trainingSession)))

            // Only the missing sections are generated, with the editor's default length.
            case .view(.generateNotesTapped):
                guard state.canGenerateNotes, !state.isGeneratingNotes else { return .none }
                guard state.isAIProcessingAllowed else {
                    state.alert = .confirmAIProcessing
                    return .none
                }
                return generateNotes(&state)

            // MARK: - Alert

            case .alert(.presented(.aiProcessingAllowed)):
                state.$isAIProcessingAllowed.withLock { $0 = true }
                guard state.opensChatAfterConsent else { return generateNotes(&state) }
                state.opensChatAfterConsent = false
                openChat(&state)
                return .none

            // MARK: - Internal

            case let .notesGenerated(notes):
                state.isGeneratingNotes = false
                state.trainingSession = Self.plan(
                    state.trainingSession,
                    warmUp: notes.warmUp.map {
                        WarmUpSession(goal: .timeLimit, time: notes.warmUpMinutes ?? Self.generatedNotesMinutes, description: $0)
                    },
                    coolDown: notes.coolDown.map {
                        CoolDownSession(goal: .timeLimit, time: notes.coolDownMinutes ?? Self.generatedNotesMinutes, description: $0)
                    }
                )
                return .none

            case let .notesGenerationFailed(message):
                state.isGeneratingNotes = false
                state.alert = .notesGenerationFailed(message)
                return .none

            case let .view(.confirmFindingTapped(id)):
                state.boardFindings[id: id]?.isConfirmed = true
                state.planFindings[id: id]?.isConfirmed = true
                return .none

            case .view(.correctWithAITapped):
                guard state.canCorrectWithAI else { return .none }
                // Consent can be withdrawn in settings after the scan, so the chat asks again like generation does.
                guard state.isAIProcessingAllowed else {
                    state.opensChatAfterConsent = true
                    state.alert = .confirmAIProcessing
                    return .none
                }
                openChat(&state)
                return .none

            case .alert(.dismiss):
                state.opensChatAfterConsent = false
                return .none

            case .destination(.presented(.planChat(.delegate(.closed)))):
                saveChat(&state)
                state.destination = nil
                return .none

            // Swiping the sheet away; the destination is still there and TCA clears it right after.
            case .destination(.dismiss):
                saveChat(&state)
                return .none

            case let .destination(.presented(.planChat(.delegate(.applied(board))))):
                applyCorrected(board, to: &state)
                return .none

            case .view(.warmupToggleTapped):
                state.isWarmupExpanded.toggle()
                return .none

            case .view(.cooldownToggleTapped):
                state.isCooldownExpanded.toggle()
                return .none

            case .destination(.presented(.editor(.delegate(.saved(let session))))):
                state.trainingSession = session
                state.isEditedByHand = true
                // Rules re-run on the edited plan; a doubt about a block the user touched is settled.
                let previous = state.planFindings
                state.planFindings = IdentifiedArray(
                    uniqueElements: ScanReviewValidator.planFindings(session).map { finding in
                        var finding = finding
                        finding.isConfirmed = previous.contains { $0.isSameIssue(as: finding) && $0.isConfirmed }
                        return finding
                    }
                )
                let scannedBlocks = Dictionary(uniqueKeysWithValues: (state.scannedSession?.workouts ?? []).map { ($0.id, $0) })
                state.boardFindings.removeAll { finding in
                    guard let blockId = finding.blockId, let edited = session.workouts.first(where: { $0.id == blockId }) else {
                        return false
                    }
                    return scannedBlocks[blockId] != edited
                }
                return .none

            case .alert, .destination, .delegate:
                return .none
            }
        }
        .ifLet(\.$alert, action: \.alert)
        .ifLet(\.$destination, action: \.destination)
    }

    // MARK: - Helpers

    /// Presents the chat on the scanned board; only open doubts help the model understand the user.
    private func openChat(_ state: inout State) {
        guard let board = state.scannedBoard else { return }
        let doubts = state.findings.filter(\.isOpen).map { "\($0.title): \($0.message)" }
        var chat = PlanChatFeature.State(board: board, findings: doubts)
        if let savedChat = state.savedChat { chat.resume(from: savedChat) }
        state.destination = .planChat(chat)
    }

    /// Puts the open chat aside, so opening it again continues the conversation.
    private func saveChat(_ state: inout State) {
        guard case let .planChat(chat) = state.destination else { return }
        state.savedChat = chat
    }

    /// Rebuilds the plan from a board the AI corrected, through the same normalising, mapping and review as a scan.
    ///
    /// A board the review rejects outright stays out, and the chat says why instead of closing.
    private func applyCorrected(_ board: ScannedBoard, to state: inout State) {
        let (normalized, fixes) = board.normalized()
        let session = normalized.toTrainingSession(scanDate: state.trainingSession.date)

        if let hard = ScanReviewValidator.hardFindings(board: normalized, plan: session).first {
            guard case var .planChat(chat) = state.destination else { return }
            chat.proposal = nil
            chat.failure = ScanFailure(
                title: String(localized: "The corrected plan could not be used"),
                message: hard.message,
                canRetry: false
            )
            state.destination = .planChat(chat)
            return
        }

        // Only sections generated on this screen carry over; a board section the AI removed stays removed.
        let plan = Self.plan(
            session,
            warmUp: state.scannedSession?.warmUp == nil ? state.trainingSession.warmUp : nil,
            coolDown: state.scannedSession?.coolDown == nil ? state.trainingSession.coolDown : nil
        )
        let previous = state.findings
        state.trainingSession = plan
        state.scannedSession = plan
        state.scannedBoard = normalized
        state.boardFindings = IdentifiedArray(
            uniqueElements: ScanReviewValidator.boardFindings(board: normalized, fixes: fixes, plan: plan)
                .map { Self.settledAfterChat($0, previous: previous) }
        )
        state.planFindings = IdentifiedArray(
            uniqueElements: ScanReviewValidator.planFindings(plan)
                .map { Self.settledAfterChat($0, previous: previous) }
        )
        saveChat(&state)
        // The correction is in the plan now, so the chat goes on from the plan's board.
        state.savedChat?.proposal = nil
        state.savedChat?.latestBoard = nil
        state.destination = nil
    }

    /// A doubt after an applied correction: an unsure reading is settled, since the user went over the plan
    /// with the AI; a confirmation the user already gave carries over; plan rules still stand.
    private static func settledAfterChat(_ finding: ScanFinding, previous: [ScanFinding]) -> ScanFinding {
        var finding = finding
        if case .uncertainField = finding.kind {
            finding.isConfirmed = true
        } else if previous.contains(where: { $0.isSameIssue(as: finding) && $0.isConfirmed }) {
            finding.isConfirmed = true
        }
        return finding
    }

    /// Asks the AI service for the sections the board lacked; callers check the consent first.
    private func generateNotes(_ state: inout State) -> Effect<Action> {
        state.isGeneratingNotes = true
        // No length is sent: nobody picked one here, so the model proposes it.
        let context = TrainingNotesContext(
            workouts: state.trainingSession.workouts,
            durationMinutes: nil
        )
        let needsWarmUp = state.trainingSession.warmUp == nil
        let needsCoolDown = state.trainingSession.coolDown == nil
        return .run { [notesClient] send in
            await send(.notesGenerated(try await notesClient.generateMissing(context, needsWarmUp, needsCoolDown)))
        } catch: { error, send in
            await send(.notesGenerationFailed(ScanProxyError.userMessage(for: error)))
        }
        .cancellable(id: WorkoutPreviewCancelID.notesGeneration, cancelInFlight: true)
    }

    /// Default length of a generated warm-up or cool-down, same as a section added in the editor.
    private static let generatedNotesMinutes = 10

    // The scanned blocks stay untouched; only the missing sections are filled in.
    private static func plan(_ plan: TrainingSession, warmUp: WarmUpSession?, coolDown: CoolDownSession?) -> TrainingSession {
        TrainingSession(
            id: plan.id,
            date: plan.date,
            title: plan.title,
            activity: plan.activity,
            location: plan.location,
            warmUp: plan.warmUp ?? warmUp,
            workouts: plan.workouts,
            coolDown: plan.coolDown ?? coolDown,
            teamPlanId: plan.teamPlanId
        )
    }
}
