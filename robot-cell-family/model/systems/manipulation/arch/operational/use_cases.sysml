// What an operator does with the manipulator: its use cases and the workflow that
// realizes them. The subject of each use case is this system.
package robot_cell_family_systems_manipulation_use_cases {
    private import memo::*;
    private import robot_cell_family_shared::*;
    private import robot_cell_family_systems_manipulation_functions::*;
    private import robot_cell_family_systems_manipulation_manipulation_system::*;

    use case ucExecuteGrasp : OperationalUseCase {
        @MemoIdentity { :>> providedId = "RCF-MAN-UC-001"; :>> label = "Execute Grasp"; }
        attribute :>> useCaseKind = UseCaseKind::care;
        subject :>> supportingSystem : ManipulatorSystem;
        actor operator = cellOperator;
    }
    use case pickAndPlaceAWorkpiece : OperationalUseCase {
        @MemoIdentity { :>> label = "Pick and place a workpiece"; }
        attribute :>> useCaseStatement = "Move a workpiece from its pick position to its place position without damage.";
        attribute :>> successOutcome = "The workpiece rests at its place position and the grasp is reported.";
        attribute :>> useCaseKind = UseCaseKind::care;
        subject :>> supportingSystem : ManipulatorSystem;
        actor cellOperator = robot_cell_family_shared::cellOperator;
    }
    part pickAndPlaceCycle : OperationalWorkflow {
        @MemoIdentity { :>> label = "Pick and place cycle"; }
        attribute :>> preCondition = "A workpiece waits at the pick position and the cell is clear.";
        attribute :>> postCondition = "The workpiece rests at the place position.";
        action nominalPickAndPlace : OperativeScenario {
            @MemoIdentity { :>> label = "Nominal pick and place"; }
            attribute :>> scenarioKind = ScenarioKind::nominal;
            action teach : OperativeAction {
                @MemoIdentity { :>> label = "Teach"; }
                attribute :>> taskGoal = "The operator teaches the pick and place positions.";
            }
            action approach : OperativeAction {
                @MemoIdentity { :>> label = "Approach"; }
                attribute :>> taskGoal = "The arm moves the open gripper to the workpiece.";
                perform manipulateWorkpieces.driveTheJoints;
            }
            action grasp : OperativeAction {
                @MemoIdentity { :>> label = "Grasp"; }
                attribute :>> taskGoal = "The gripper closes on the workpiece within the set force.";
                perform manipulateWorkpieces.closeTheGripper;
            }
            action move : OperativeAction {
                @MemoIdentity { :>> label = "Move"; }
                attribute :>> taskGoal = "The arm carries the workpiece to the place position.";
                perform manipulateWorkpieces.driveTheJoints;
            }
            action release : OperativeAction {
                @MemoIdentity { :>> label = "Release"; }
                attribute :>> taskGoal = "The gripper opens and the arm withdraws.";
                perform manipulateWorkpieces.reportTheGrasp;
            }
            first start then teach;
            first teach then approach;
            first approach then grasp;
            first grasp then move;
            first move then release;
            first release then done;
        }
        action respondToAFault : OperativeScenario {
            @MemoIdentity { :>> label = "Respond to a fault"; }
            attribute :>> preCondition = "A fault is detected during a cycle.";
            attribute :>> postCondition = "The arm is stopped safely and the operator is told.";
            attribute :>> scenarioKind = ScenarioKind::alternate;
            action stopSafely : OperativeAction {
                @MemoIdentity { :>> label = "Stop safely"; }
                perform manipulateWorkpieces.stopSafely;
            }
            action reportTheFault : OperativeAction {
                @MemoIdentity { :>> label = "Report the fault"; }
                perform manipulateWorkpieces.detectACollision;
            }
            first start then stopSafely;
            first stopSafely then reportTheFault;
            first reportTheFault then done;
        }
    }
    connection : RealizesUseCase connect pickAndPlaceCycle to pickAndPlaceAWorkpiece;
}
