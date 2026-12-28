// The user needs, the requirements derived from them and the parts that satisfy
// each requirement.
package memo_surgical_robot_requirements {
    private import memo::*;
    private import ScalarValues::*;
    private import memo_surgical_robot::*;

    requirement surgeonInControl : Need {
        @MemoIdentity { :>> providedId = "SRS-NEED-001"; :>> label = "Surgeon stays in control"; }
        attribute :>> needKind = NeedKind::user;
        attribute :>> needSource = "Surgeon";
        attribute :>> priority = "high";
        attribute :>> status = ElementStatusKind::draft;
        doc /* Instruments move only when, and as, the surgeon commands. */
    }
    requirement gentleTissueHandling : Need {
        @MemoIdentity { :>> providedId = "SRS-NEED-002"; :>> label = "Handle tissue gently"; }
        attribute :>> needKind = NeedKind::user;
        attribute :>> needSource = "Surgeon";
        attribute :>> priority = "high";
        attribute :>> status = ElementStatusKind::draft;
        doc /* Instruments never grip or press tissue harder than the surgeon intends. */
    }
    requirement stopOnPositionMismatch : Requirement {
        @MemoIdentity { :>> providedId = "SRS-REQ-001"; :>> label = "Stop on position mismatch"; }
        attribute :>> requirementType = RequirementTypeKind::system;
        attribute :>> sourceKind = RequirementSourceKind::risk;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> notation = RequirementNotationKind::ears;
        attribute :>> earsPattern = EarsPatternKind::unwantedBehavior;
        attribute :>> obligation = ObligationKind::shall;
        attribute :>> conditionClause = "If commanded and measured joint positions differ by more than the set limit";
        attribute :>> systemResponse = "stop every joint and apply the brakes within 50 ms";
        attribute :>> acceptanceCriteria = "An injected mismatch brings every joint to rest with brakes applied within 50 ms.";
        attribute :>> status = ElementStatusKind::draft;
        doc /* If commanded and measured joint positions differ by more than the set limit, the system shall stop every joint and apply the brakes within 50 ms. */
    }
    requirement holdOnVideoLoss : Requirement {
        @MemoIdentity { :>> providedId = "SRS-REQ-002"; :>> label = "Hold instruments on video loss"; }
        attribute :>> requirementType = RequirementTypeKind::system;
        attribute :>> sourceKind = RequirementSourceKind::risk;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> notation = RequirementNotationKind::ears;
        attribute :>> earsPattern = EarsPatternKind::unwantedBehavior;
        attribute :>> obligation = ObligationKind::shall;
        attribute :>> conditionClause = "If the stereo video stops or freezes";
        attribute :>> systemResponse = "hold every instrument still and tell the surgeon";
        attribute :>> acceptanceCriteria = "A frozen video feed stops instrument motion within 100 ms and shows a message.";
        attribute :>> status = ElementStatusKind::draft;
        doc /* If the stereo video stops or freezes, the system shall hold every instrument still and tell the surgeon. */
    }
    requirement moveOnlyWithHeadIn : Requirement {
        @MemoIdentity { :>> providedId = "SRS-REQ-003"; :>> label = "Move only with the surgeon's head in the viewer"; }
        attribute :>> requirementType = RequirementTypeKind::system;
        attribute :>> sourceKind = RequirementSourceKind::stakeholderNeed;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> notation = RequirementNotationKind::ears;
        attribute :>> earsPattern = EarsPatternKind::stateDriven;
        attribute :>> obligation = ObligationKind::shall;
        attribute :>> conditionClause = "While the surgeon's head is not detected in the viewer";
        attribute :>> systemResponse = "ignore hand controller motion";
        attribute :>> acceptanceCriteria = "With the head sensor clear, hand motion produces no instrument motion.";
        attribute :>> status = ElementStatusKind::draft;
        doc /* While the surgeon's head is not detected in the viewer, the system shall ignore hand controller motion. */
    }
    requirement lockArmDuringExchange : Requirement {
        @MemoIdentity { :>> providedId = "SRS-REQ-004"; :>> label = "Lock the arm during instrument exchange"; }
        attribute :>> requirementType = RequirementTypeKind::system;
        attribute :>> sourceKind = RequirementSourceKind::risk;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> notation = RequirementNotationKind::ears;
        attribute :>> earsPattern = EarsPatternKind::stateDriven;
        attribute :>> obligation = ObligationKind::shall;
        attribute :>> conditionClause = "While an instrument is being exchanged";
        attribute :>> systemResponse = "keep that arm locked";
        attribute :>> acceptanceCriteria = "During an exchange the arm does not move under any command.";
        attribute :>> status = ElementStatusKind::draft;
        doc /* While an instrument is being exchanged, the system shall keep that arm locked. */
    }
    requirement limitTipForce : Requirement {
        @MemoIdentity { :>> providedId = "SRS-REQ-005"; :>> label = "Limit instrument tip force"; }
        attribute :>> requirementType = RequirementTypeKind::system;
        attribute :>> sourceKind = RequirementSourceKind::risk;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> notation = RequirementNotationKind::ears;
        attribute :>> earsPattern = EarsPatternKind::ubiquitous;
        attribute :>> obligation = ObligationKind::shall;
        attribute :>> systemResponse = "limit grip force at the instrument tip to the instrument's rated force";
        attribute :>> acceptanceCriteria = "Measured tip force never exceeds the rated force on a test fixture.";
        attribute :>> status = ElementStatusKind::draft;
        doc /* The system shall limit grip force at the instrument tip to the instrument's rated force. */
    }
    connection : DerivesFrom connect surgeonInControl to stopOnPositionMismatch;
    connection : DerivesFrom connect surgeonInControl to moveOnlyWithHeadIn;
    connection : DerivesFrom connect gentleTissueHandling to limitTipForce;
    connection : HeldBy connect surgeonInControl to surgeon;
    connection : HeldBy connect gentleTissueHandling to surgeon;
    satisfy stopOnPositionMismatch by surgicalRoboticSystem.computeAndSoftware.safetyMonitor;
    satisfy holdOnVideoLoss by surgicalRoboticSystem.computeAndSoftware.motionSoftware;
    satisfy moveOnlyWithHeadIn by surgicalRoboticSystem.surgicalConsole.viewer3d;
    satisfy lockArmDuringExchange by surgicalRoboticSystem.patientCart.instrumentExchangeInterlock;
    satisfy limitTipForce by surgicalRoboticSystem.patientCart.instruments;
    requirement reqArmHoldLatencyEnvelope : Requirement {
        @MemoIdentity { :>> providedId = "SRS-REQ-ENV-01"; :>> label = "Arm safe-hold latency under active teleoperation"; }
        doc /* While teleoperation is active, joint mismatch or unsigned command shall engage arm hold within 10 ms. */
        attribute teleopActive : Boolean = true;
        attribute totalHoldMs : Real = 4.2;
        assume constraint activeTeleopEnvelope { teleopActive == true }
        require constraint holdLatencyBound { totalHoldMs <= 10.0 }
    }
}
