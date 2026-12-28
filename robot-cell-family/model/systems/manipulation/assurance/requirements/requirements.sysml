// The need the manipulator answers and the requirements derived from it.
package robot_cell_family_systems_manipulation_requirements {
    private import memo::*;
    private import robot_cell_family_shared::*;
    private import robot_cell_family_systems_manipulation_software::*;

    requirement handlePartsSafely : Need {
        @MemoIdentity { :>> label = "Handle parts safely"; }
        attribute :>> needKind = NeedKind::user;
        attribute :>> jurisdiction = "EU";
        attribute :>> regulationReference = "ISO 10218-1";
        attribute :>> sourceFolder = "manipulation";
        attribute :>> needSource = "Cell operator";
        attribute :>> priority = "high";
        attribute :>> status = ElementStatusKind::draft;
    }
    requirement stopOnCollision : Requirement {
        @MemoIdentity { :>> label = "Stop on collision"; }
        attribute :>> requirementType = RequirementTypeKind::system;
        attribute :>> sourceKind = RequirementSourceKind::stakeholderNeed;
        attribute :>> concernKind = ConcernKind::safety;
        attribute :>> notation = RequirementNotationKind::ears;
        attribute :>> earsPattern = EarsPatternKind::unwantedBehavior;
        attribute :>> obligation = ObligationKind::shall;
        attribute :>> conditionClause = "If the arm detects a collision";
        attribute :>> systemResponse = "stop every joint and hold the brake";
        attribute :>> sourceFolder = "manipulation";
        attribute :>> acceptanceCriteria = "A simulated collision brings every joint to rest with the brake held.";
        attribute :>> status = ElementStatusKind::draft;
        doc /* If the arm detects a collision, the arm shall stop every joint and hold the brake. */
    }
    requirement keepControlTaskDeadlines : Requirement {
        @MemoIdentity { :>> label = "Keep control task deadlines"; }
        attribute :>> requirementType = RequirementTypeKind::software;
        attribute :>> sourceKind = RequirementSourceKind::designDecision;
        attribute :>> concernKind = ConcernKind::performance;
        attribute :>> notation = RequirementNotationKind::ears;
        attribute :>> earsPattern = EarsPatternKind::ubiquitous;
        attribute :>> obligation = ObligationKind::shall;
        attribute :>> systemResponse = "run the servo loop and safety monitor tasks within their deadlines";
        attribute :>> sourceFolder = "manipulation";
        attribute :>> acceptanceCriteria = "No deadline miss in a 24-hour soak run at full load.";
        attribute :>> status = ElementStatusKind::draft;
        doc /* The real-time kernel shall run the servo loop and safety monitor tasks within their deadlines. */
    }
    satisfy keepControlTaskDeadlines by armSoftware.rtos;
    connection handlePartsSafelyToStopOnCollision : DerivesFrom connect handlePartsSafely to stopOnCollision;
    connection stopOnCollisionToKeepControlTaskDeadlines : DerivesFrom connect stopOnCollision to keepControlTaskDeadlines;
    connection handlePartsSafelyToCellOperator : HeldBy connect handlePartsSafely to cellOperator;
}
