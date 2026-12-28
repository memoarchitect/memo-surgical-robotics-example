// The trajectory as an asset, the threat to it, the mitigation and the security
// requirement.
package robot_cell_family_systems_manipulation_cybersecurity {
    private import memo::*;
    private import robot_cell_family_systems_manipulation_requirements::*;
    private import robot_cell_family_systems_manipulation_risk::*;
    private import robot_cell_family_systems_manipulation_software::*;

    part trajectory : CybersecurityAsset {
        @MemoIdentity { :>> label = "Trajectory"; }
        attribute :>> assetKind = AssetKind::data;
        attribute :>> confidentialityNeed = SecurityNeedKind::low;
        attribute :>> integrityNeed = SecurityNeedKind::high;
        attribute :>> availabilityNeed = SecurityNeedKind::medium;
        attribute :>> privacyRelevant = false;
        attribute :>> safetyRelevant = true;
        attribute :>> assetOwner = "Controls engineering";
        attribute :>> classification = "internal";
        attribute :>> status = ElementStatusKind::draft;
        attribute :>> lifecycleState = LifecycleStateKind::development;
    }
    part tamperedTrajectory : Threat {
        @MemoIdentity { :>> label = "Tampered trajectory"; }
        attribute :>> threatCategory = ThreatCategoryKind::tampering;
        attribute :>> attackVector = "Service port on the controller board";
        attribute :>> threatSource = "Insider with physical access to the cell";
        attribute :>> precondition = "Physical access to the service port";
        attribute :>> affectedConcern = ConcernKind::safety;
        attribute :>> status = ElementStatusKind::draft;
        attribute :>> lifecycleState = LifecycleStateKind::development;
    }
    connection trajectoryToTamperedTrajectory : ThreatenedBy connect trajectory to tamperedTrajectory;
    part signedTrajectoryUpload : CyberMitigation {
        @MemoIdentity { :>> label = "Signed trajectory upload"; }
        attribute :>> cyberControlKind = CyberControlKind::integrityProtection;
        attribute :>> securityMechanism = "Trajectories are signed by the planning station and checked before execution";
        attribute :>> verificationExpectation = "An unsigned or altered trajectory is rejected";
        attribute :>> status = ElementStatusKind::draft;
        attribute :>> lifecycleState = LifecycleStateKind::development;
    }
    connection signedTrajectoryUploadToMovingArmStrikesAPerson : Mitigates connect signedTrajectoryUpload to movingArmStrikesAPerson;
    requirement rejectUnsignedTrajectories : SecurityRequirement {
        @MemoIdentity { :>> label = "Reject unsigned trajectories"; }
        attribute :>> securityObjective = "Integrity of motion commands";
        attribute :>> requirementType = RequirementTypeKind::system;
        attribute :>> sourceKind = RequirementSourceKind::risk;
        attribute :>> concernKind = ConcernKind::cybersecurity;
        attribute :>> notation = RequirementNotationKind::ears;
        attribute :>> earsPattern = EarsPatternKind::unwantedBehavior;
        attribute :>> obligation = ObligationKind::shall;
        attribute :>> conditionClause = "If a trajectory's signature does not verify";
        attribute :>> systemResponse = "the controller shall reject the trajectory and keep the arm still";
        attribute :>> sourceFolder = "manipulation";
        attribute :>> acceptanceCriteria = "An altered trajectory is never executed";
        attribute :>> status = ElementStatusKind::draft;
        doc /* If a trajectory's signature does not verify, the controller shall reject the trajectory and keep the arm still. */
    }
    connection signedTrajectoryUploadToTamperedTrajectory : Mitigates connect signedTrajectoryUpload to tamperedTrajectory;
    connection tamperedTrajectoryToRejectUnsignedTrajectories : DerivesCyberRequirement connect tamperedTrajectory to rejectUnsignedTrajectories;
    connection handlePartsSafelyToRejectUnsignedTrajectories : DerivesFrom connect handlePartsSafely to rejectUnsignedTrajectories;
    satisfy rejectUnsignedTrajectories by armSoftware.trajectoryPlanner;
}
