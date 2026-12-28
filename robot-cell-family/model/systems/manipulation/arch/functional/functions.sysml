// What the manipulator does: its functions and their flows.
package robot_cell_family_systems_manipulation_functions {
    private import memo::*;
    private import robot_cell_family_shared::*;
    private import robot_cell_family_systems_manipulation_manipulation_system::*;

    action fnExecuteGrasp : SystemFunction {
        @MemoIdentity { :>> providedId = "RCF-MAN-F-001"; :>> label = "Execute Grasp"; }
        out graspEventOut : GraspEvent;
        attribute :>> outputDescription = "Grasp made within the set force and time limits, and the event that records it";
    }
    action manipulateWorkpieces : SystemFunction {
        @MemoIdentity { :>> label = "Manipulate workpieces"; }
        action planTrajectory : SystemFunction {
            @MemoIdentity { :>> label = "Plan trajectory"; }
            out jointCommandOut : JointCommand;
        }
        action driveTheJoints : SystemFunction {
            @MemoIdentity { :>> label = "Drive the joints"; }
            in jointCommandIn : JointCommand;
        }
        action senseJointPosition : SystemFunction {
            @MemoIdentity { :>> label = "Sense joint position"; }
            out robotPoseOut : RobotPose;
        }
        action closeTheGripper : SystemFunction {
            @MemoIdentity { :>> label = "Close the gripper"; }
            in robotPoseIn : RobotPose;
        }
        action senseGripForce : SystemFunction {
            @MemoIdentity { :>> label = "Sense grip force"; }
            out graspEventOut : GraspEvent;
        }
        action detectACollision : SystemFunction {
            @MemoIdentity { :>> label = "Detect a collision"; }
            out collisionAlertOut : CollisionAlert;
        }
        action stopSafely : SystemFunction {
            @MemoIdentity { :>> label = "Stop safely"; }
            in collisionAlertIn : CollisionAlert;
        }
        action reportTheGrasp : SystemFunction {
            @MemoIdentity { :>> label = "Report the grasp"; }
            in graspEventIn : GraspEvent;
        }
        action pickCycle : FunctionalFlow {
            @MemoIdentity { :>> label = "Pick cycle"; }
            perform action step1 : SystemFunction :> manipulateWorkpieces.planTrajectory {
                @MemoIdentity { :>> label = "Plan trajectory"; }
            }
            perform action step2 : SystemFunction :> manipulateWorkpieces.driveTheJoints {
                @MemoIdentity { :>> label = "Drive the joints"; }
            }
            perform action step3 : SystemFunction :> manipulateWorkpieces.senseJointPosition {
                @MemoIdentity { :>> label = "Sense joint position"; }
            }
            perform action step4 : SystemFunction :> manipulateWorkpieces.closeTheGripper {
                @MemoIdentity { :>> label = "Close the gripper"; }
            }
            perform action step5 : SystemFunction :> manipulateWorkpieces.senseGripForce {
                @MemoIdentity { :>> label = "Sense grip force"; }
            }
            perform action step6 : SystemFunction :> manipulateWorkpieces.reportTheGrasp {
                @MemoIdentity { :>> label = "Report the grasp"; }
            }
            first start then step1;
            first step1 then step2;
            first step2 then step3;
            first step3 then step4;
            first step4 then step5;
            first step5 then step6;
            first step6 then done;
            flow planTrajectoryToDriveTheJoints : FunctionalExchange from step1.jointCommandOut to step2.jointCommandIn;
            flow senseJointPositionToCloseTheGripper : FunctionalExchange from step3.robotPoseOut to step4.robotPoseIn;
            flow senseGripForceToReportTheGrasp : FunctionalExchange from step5.graspEventOut to step6.graspEventIn;
        }
        action collisionToSafeStop : FunctionalFlow {
            @MemoIdentity { :>> label = "Collision to safe stop"; }
            perform action step1 : SystemFunction :> manipulateWorkpieces.detectACollision {
                @MemoIdentity { :>> label = "Detect a collision"; }
            }
            perform action step2 : SystemFunction :> manipulateWorkpieces.stopSafely {
                @MemoIdentity { :>> label = "Stop safely"; }
            }
            first start then step1;
            first step1 then step2;
            first step2 then done;
            flow detectACollisionToStopSafely : FunctionalExchange from step1.collisionAlertOut to step2.collisionAlertIn;
        }
    }
    #FunctionalRoot dependency from ManipulatorSystem to manipulateWorkpieces;
}
