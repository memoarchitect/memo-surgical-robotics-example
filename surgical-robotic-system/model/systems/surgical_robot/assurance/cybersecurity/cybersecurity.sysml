// How the motion commands are protected: the asset, the threat to it, the
// mitigation and the security requirement.
package memo_surgical_robot_cybersecurity {
    private import memo::*;
    private import memo_surgical_robot_functions::*;

    part motionCommandAsset : CybersecurityAsset {
        @MemoIdentity { :>> providedId = "SRS-AST-001"; :>> label = "Motion command stream"; }
        attribute :>> assetKind = AssetKind::configuration;
        attribute :>> confidentialityNeed = SecurityNeedKind::low;
        attribute :>> integrityNeed = SecurityNeedKind::veryHigh;
        attribute :>> availabilityNeed = SecurityNeedKind::veryHigh;
        attribute :>> privacyRelevant = false;
        attribute :>> safetyRelevant = true;
    }
    part hospitalNetworkBoundary : TrustBoundary {
        @MemoIdentity { :>> providedId = "SRS-TB-001"; :>> label = "Hospital network boundary"; }
        attribute :>> boundaryType = "network";
        attribute :>> crossingConstraint = "Only video export and service logs leave the system; no motion command crosses from the hospital network.";
        attribute :>> trustAssumption = "The hospital network is untrusted.";
    }
    part commandInjectionThreat : Threat {
        @MemoIdentity { :>> providedId = "SRS-TH-001"; :>> label = "Injected motion commands"; }
        attribute :>> driverKind = "cybersecurity";
        attribute :>> threatCategory = ThreatCategoryKind::tampering;
        attribute :>> attackVector = "hospital network or service port";
        attribute :>> threatSource = "remote attacker on the hospital network";
        attribute :>> precondition = "a network path reaches the motion controller";
        attribute :>> affectedConcern = ConcernKind::cybersecurity;
    }
    part isolatedMotionNetwork : CyberMitigation {
        @MemoIdentity { :>> providedId = "SRS-CMIT-001"; :>> label = "Isolated, authenticated motion network"; }
        attribute :>> controlKind = RiskControlKind::protectiveMeasure;
        attribute :>> implementationKind = RiskControlImplementationKind::softwareDesign;
        attribute :>> verificationStatus = "planned";
        attribute :>> cyberControlKind = CyberControlKind::authentication;
        attribute :>> securityMechanism = "physically separate motion network; signed commands between console and cart";
        attribute :>> verificationExpectation = "verify the cart rejects unsigned commands and no route exists from the hospital network";
    }
    requirement rejectUnsignedCommands : SecurityRequirement {
        @MemoIdentity { :>> providedId = "SRS-SREQ-001"; :>> label = "Reject unsigned motion commands"; }
        doc /* The patient cart shall accept motion commands only when they are signed by the surgeon console. */
        attribute :>> sourceKind = RequirementSourceKind::risk;
        attribute :>> concernKind = ConcernKind::cybersecurity;
        attribute :>> status = ElementStatusKind::draft;
        attribute :>> acceptanceCriteria = "Unsigned or replayed commands are dropped, the arms hold, and the event is logged.";
        attribute :>> securityObjective = "integrity";
    }
    connection : ThreatenedBy connect motionCommandAsset to commandInjectionThreat;
    connection : CrossesTrustBoundary connect hospitalNetworkBoundary to motionCommandAsset;
    connection : DerivesCyberRequirement connect commandInjectionThreat to rejectUnsignedCommands;
    connection : Mitigates connect isolatedMotionNetwork to commandInjectionThreat;
    // Transitive verification: TestWorkflow / TestScenario -> Function -> Requirement.
    satisfy rejectUnsignedCommands by teleoperateInstruments.holdOnMismatch;
}
