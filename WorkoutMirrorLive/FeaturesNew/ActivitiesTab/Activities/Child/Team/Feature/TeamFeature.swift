//
//  TeamFeature.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 25/10/2026.
//

import ComposableArchitecture
import Foundation
import OSLog
import SharedModels

@Reducer
struct TeamFeature {

    @Dependency(\.calendar) var calendar
    @Dependency(\.date) var date
    @Dependency(\.teamClient) var teamClient
    @Dependency(\.userProfileClient) var userProfileClient

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {

            // MARK: - View

            case .view(.viewDidAppear):
                guard !state.hasStarted else { return refreshGroups() }
                state.hasStarted = true
                state.phase = .loading
                return startListening()

            case .view(.refreshPulled):
                return refreshGroups()

            case let .view(.segmentChanged(segment)):
                state.segment = segment
                return .none

            case .view(.retryTapped):
                state.phase = .loading
                return startListening()

            case .view(.createGroupTapped):
                return checkNickname(then: .createGroup)

            case let .view(.invitationJoinTapped(invitation)):
                return respond(&state, to: invitation, accept: true)

            case let .view(.invitationDeclineTapped(invitation)):
                state.alert = .confirmDeclineInvitation(invitation)
                return .none

            case let .alert(.presented(.confirmDecline(invitation))):
                return respond(&state, to: invitation, accept: false)

            case let .view(.groupsMoved(source, destination)):
                // The saved order covers every group once a drag happened, so the move is a plain array move.
                let ids = Self.moved(state.orderedGroups.map(\.id), from: source, to: destination)
                state.$orderedGroupIds.withLock { $0 = ids }
                return .none

            case let .view(.groupDeleteTapped(group)):
                guard group.ownerUid == state.myUid, !state.workingGroupIds.contains(group.id) else { return .none }
                state.alert = .confirmDeleteGroup(group)
                return .none

            case let .view(.groupLeaveTapped(group)):
                guard group.ownerUid != state.myUid, !state.workingGroupIds.contains(group.id) else { return .none }
                state.alert = .confirmLeaveGroup(group)
                return .none

            case let .alert(.presented(.confirmDeleteGroup(group))):
                state.workingGroupIds.insert(group.id)
                return groupAction(group.id) { [teamClient] in try await teamClient.deleteGroup(group.id) }

            case let .alert(.presented(.confirmLeaveGroup(group))):
                state.workingGroupIds.insert(group.id)
                // Only members leave from the list (owners see Delete), so there is no successor to name.
                return groupAction(group.id) { [teamClient] in try await teamClient.leaveGroup(group.id, nil) }

            case let .groupActionFinished(id):
                state.workingGroupIds.remove(id)
                return .none

            case let .groupActionFailed(id, message):
                state.workingGroupIds.remove(id)
                state.alert = .groupActionFailed(message)
                return .none

            case .view(.scanInviteTapped):
                return checkNickname(then: .scanInvite)

            case .view(.nicknamePromptDismissed):
                // A second sheet can only appear once the first has gone, so the waiting screen opens here.
                guard let next = state.nicknameNext else { return .none }
                state.nicknameNext = nil
                guard state.hasNickname else { return .none }
                open(next, &state)
                return .none

            case let .nicknameChecked(next, nickname):
                guard !nickname.isEmpty else {
                    state.hasNickname = false
                    state.nicknameNext = next
                    state.destination = .nicknamePrompt(NicknamePromptFeature.State())
                    return .none
                }
                state.displayName = nickname
                state.hasNickname = true
                open(next, &state)
                return .none

            case let .destination(.presented(.nicknamePrompt(.delegate(.saved(nickname))))):
                state.displayName = nickname
                state.hasNickname = true
                return .none

            case let .view(.groupTapped(group)):
                guard let myUid = state.myUid else { return .none }
                state.destination = .group(
                    GroupFeature.State(group: group, myUid: myUid, displayName: state.displayName, color: state.color)
                )
                return .none

            // MARK: - Internal

            case let .signedIn(uid, displayName):
                state.myUid = uid
                state.displayName = displayName
                return .none

            case let .groupsUpdated(groups):
                state.groups = groups
                state.phase = .loaded
                // The saved order is never pruned here: a snapshot can be short by a group whose read failed,
                // and ids of groups that are gone cost nothing — `orderedGroups` skips them.
                state.today = TeamDay.id(for: date.now, calendar: calendar)
                return loadMyEntries(groups: groups, today: state.today)

            case let .myEntriesLoaded(entries):
                state.myEntries = entries
                return .none

            case .groupsFailed:
                state.phase = .failed
                return .none

            case let .invitationsUpdated(invitations, now):
                state.pendingInvitations = invitations.filter { $0.state(at: now) == .pending }
                return .none

            case let .invitationResponseFinished(id):
                state.respondingInvitationIds.remove(id)
                return .none

            // MARK: - Destination

            case .alert, .destination:
                return .none
            }
        }
        .ifLet(\.$alert, action: \.alert)
        .ifLet(\.$destination, action: \.destination)
    }

    /// Reads the nickname from the profile now, so a fresh one counts without waiting for sign-in.
    private func checkNickname(then next: TeamNicknameNext) -> Effect<Action> {
        .run { [userProfileClient] send in
            let profile = try? await userProfileClient.fetch()
            let nickname = profile?.nickname.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            await send(.nicknameChecked(next, nickname: nickname))
        }
    }

    /// Opens the create sheet or the invite camera.
    private func open(_ next: TeamNicknameNext, _ state: inout State) {
        switch next {
        case .createGroup:
            state.destination = .createGroup(CreateGroupFeature.State(displayName: state.displayName))

        case .scanInvite:
            state.destination = .invitationPreview(
                InvitationPreviewFeature.State(displayName: state.displayName, color: state.color)
            )
        }
    }

    // Only groups with a plan today have a result to show.
    private func loadMyEntries(groups: [TeamGroup], today: String) -> Effect<Action> {
        let groupIds = groups.filter { $0.lastPlan?.day == today }.map(\.id)
        guard !groupIds.isEmpty else { return .send(.myEntriesLoaded([:])) }
        return .run { [teamClient] send in
            await send(.myEntriesLoaded(await teamClient.myEntries(groupIds, today)))
        }
        .cancellable(id: TeamCancelID.myEntries, cancelInFlight: true)
    }

    // Same semantics as SwiftUI's `move(fromOffsets:toOffset:)`: `destination` is an offset in the
    // original array, before the moved items were taken out.
    private static func moved(_ ids: [String], from source: IndexSet, to destination: Int) -> [String] {
        let moving = source.map { ids[$0] }
        var rest = ids
        for offset in source.sorted(by: >) {
            rest.remove(at: offset)
        }
        let target = destination - source.filter { $0 < destination }.count
        rest.insert(contentsOf: moving, at: target)
        return rest
    }

    // The membership listener removes the card; this only tracks the spinner and the error.
    private func groupAction(_ id: TeamGroup.ID, _ work: @escaping @Sendable () async throws -> Void) -> Effect<Action> {
        .run { send in
            try await work()
            await send(.groupActionFinished(id))
        } catch: { error, send in
            Logger.team.error("Group action failed: \(error.localizedDescription)")
            await send(.groupActionFailed(id, error.localizedDescription))
        }
    }


    // Counters on the group documents change outside the membership listener, so a visit re-reads them.
    private func refreshGroups() -> Effect<Action> {
        .run { [teamClient] send in
            await send(.groupsUpdated(try await teamClient.myGroups()))
        } catch: { error, _ in
            Logger.team.error("Team groups refresh failed: \(error.localizedDescription)")
        }
        .cancellable(id: TeamCancelID.refresh, cancelInFlight: true)
    }

    // Groups and scanned invites stay live for as long as the tab exists.
    private func startListening() -> Effect<Action> {
        .merge(listenToGroups(), listenToInvitations())
    }

    private func listenToInvitations() -> Effect<Action> {
        .run { [teamClient, date] send in
            for try await invitations in teamClient.observeMyInvitations() {
                await send(.invitationsUpdated(invitations, now: date.now))
            }
        } catch: { error, _ in
            Logger.team.error("Team invitations failed: \(error.localizedDescription)")
        }
        .cancellable(id: TeamCancelID.invitations, cancelInFlight: true)
    }

    // The listeners update both lists; this only tracks the spinner.
    private func respond(_ state: inout State, to invitation: TeamInvitation, accept: Bool) -> Effect<Action> {
        guard !state.respondingInvitationIds.contains(invitation.id) else { return .none }
        state.respondingInvitationIds.insert(invitation.id)
        return .run { [teamClient] send in
            try await teamClient.respondToInvite(invitation, accept)
            await send(.invitationResponseFinished(invitation.id))
        } catch: { error, send in
            Logger.team.error("Respond to invite failed: \(error.localizedDescription)")
            await send(.invitationResponseFinished(invitation.id))
        }
    }

    // Signs in, then keeps the group list live.
    private func listenToGroups() -> Effect<Action> {
        .run { [teamClient, userProfileClient] send in
            let uid = try await teamClient.ensureSignedIn()
            let profile = try? await userProfileClient.fetch()
            let nickname = profile?.nickname.trimmingCharacters(in: .whitespacesAndNewlines)
            let displayName = TeamDisplayName.make(nickname: nickname, uid: uid)
            await send(.signedIn(uid: uid, displayName: displayName))
            for try await groups in teamClient.observeMyGroups() {
                await send(.groupsUpdated(groups))
            }
        } catch: { error, send in
            Logger.team.error("Team groups failed: \(error.localizedDescription)")
            await send(.groupsFailed)
        }
        .cancellable(id: TeamCancelID.groups, cancelInFlight: true)
    }
}
