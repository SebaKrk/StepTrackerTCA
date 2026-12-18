//
//  TeamFeature+Destination.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 25/10/2026.
//

import ComposableArchitecture
import Foundation

extension TeamFeature {

    @Reducer
    enum Destination {

        /// Sheet for naming a new group.
        case createGroup(CreateGroupFeature)

        /// Screen of one group.
        case group(GroupFeature)

        /// Camera and the card of a scanned invite.
        case invitationPreview(InvitationPreviewFeature)

        /// Sheet asking for the nickname before the user first appears in a group.
        case nicknamePrompt(NicknamePromptFeature)
    }

}
