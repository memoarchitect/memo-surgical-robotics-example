// The manipulator: grasps a workpiece with its gripper and reports each grasp.
// This file has its logical parts and the items they exchange. The system imports
// the family's shared package and nothing else of the family.
package robot_cell_family_systems_manipulation_manipulation_system {
    private import memo::*;
    private import robot_cell_family_shared::*;
    private import robot_cell_family_systems_manipulation_functions::*;
    private import robot_cell_family_systems_manipulation_hardware::*;
    private import robot_cell_family_systems_manipulation_requirements::*;
    private import robot_cell_family_systems_manipulation_software::*;
    private import robot_cell_family_systems_manipulation_use_cases::*;

    part def ManipulatorSystem specializes System {
        @MemoIdentity { :>> providedId = "RCF-MAN-001"; :>> label = "Manipulator System"; }
        attribute :>> systemBoundaryDescription = "Arm controller, teach pendant and the gripper drive cable.";
        port pGraspEventOut : GraspEventPort;
        part armController : LogicalComponent :> component {
            @MemoIdentity { :>> providedId = "RCF-MAN-LC-001"; :>> label = "Arm Controller"; }
            attribute :>> responsibility = "Turn a planned trajectory into joint commands and drive the gripper.";
            out port jointCommandLinkOut : LogicalPort {
                @MemoIdentity { :>> label = "Joint command link out"; }
            }
        }
        allocate fnExecuteGrasp to armController;
        connection : LogicalConnector connect armController to endEffector.gripperDrive {
            attribute :>> contentKind = FlowContentKind::command;
            attribute :>> direction = DirectionKind::output;
        }
        perform pickAndPlaceCycle.nominalPickAndPlace.release;
        perform pickAndPlaceCycle.nominalPickAndPlace.move;
        perform pickAndPlaceCycle.nominalPickAndPlace.grasp;
        perform pickAndPlaceCycle.nominalPickAndPlace.approach;
        perform pickAndPlaceCycle.respondToAFault.reportTheFault;
        perform pickAndPlaceCycle.respondToAFault.stopSafely;
        part jointDrives : Subsystem {
            @MemoIdentity { :>> label = "Joint Drives"; }
            part shoulder : LogicalComponent {
                @MemoIdentity { :>> label = "Shoulder"; }
            }
            part elbow : LogicalComponent {
                @MemoIdentity { :>> label = "Elbow"; }
            }
            part wrist : LogicalComponent {
                @MemoIdentity { :>> label = "Wrist"; }
                port jointCommandLinkIn : ~LogicalPort {
                    @MemoIdentity { :>> label = "Joint command link in"; }
                }
            }
            part brake : LogicalComponent {
                @MemoIdentity { :>> label = "Brake"; }
            }
            port jointCommandLinkIn : ~LogicalPort {
                @MemoIdentity { :>> label = "Joint command link in"; }
            }
            bind jointCommandLinkIn = wrist.jointCommandLinkIn;
        }
        part endEffector : Subsystem {
            @MemoIdentity { :>> label = "End Effector"; }
            part forceSensor : LogicalComponent {
                @MemoIdentity { :>> label = "Force Sensor"; }
            }
            part gripperDrive : LogicalComponent :> component {
                @MemoIdentity { :>> providedId = "RCF-MAN-LC-002"; :>> label = "Gripper Drive"; }
                attribute :>> responsibility = "Close and open the gripper on the controller's command.";
            }
        }
        part safetyController : LogicalComponent {
            @MemoIdentity { :>> label = "Safety Controller"; }
        }
        allocate manipulateWorkpieces.planTrajectory to armController;
        allocate manipulateWorkpieces.detectACollision to safetyController;
        allocate manipulateWorkpieces.driveTheJoints to jointDrives;
        allocate manipulateWorkpieces.senseJointPosition to jointDrives;
        allocate manipulateWorkpieces.closeTheGripper to endEffector.gripperDrive;
        allocate manipulateWorkpieces.senseGripForce to endEffector.forceSensor;
        allocate manipulateWorkpieces.stopSafely to safetyController;
        allocate manipulateWorkpieces.reportTheGrasp to armController;
        connection jointDrivesToEndEffector : LogicalConnector connect jointDrives to endEffector;
        interface jointCommandLink : LogicalInterface connect armController.jointCommandLinkOut to jointDrives.jointCommandLinkIn;
        allocation : RealizedBy allocate self to armHardware;
        allocation : RealizedBy allocate jointDrives.shoulder to armHardware.shoulderServo;
        allocation : RealizedBy allocate jointDrives.elbow to armHardware.elbowServo;
        allocation : RealizedBy allocate jointDrives.wrist to armHardware.wristServo;
        allocation : RealizedBy allocate jointDrives.brake to armHardware.wristServo.holdingBrake;
        allocation : RealizedBy allocate endEffector.gripperDrive to armHardware.gripperAssembly;
        allocation : RealizedBy allocate endEffector.forceSensor to armHardware.gripperAssembly.forceTorqueSensor;
        allocation : RealizedBy allocate jointDrives.wrist to armHardware.wristCable;
        allocation : RealizedBy allocate armController to armHardware.controllerBoard;
        allocation : RealizedBy allocate self to armSoftware;
        allocation : RealizedBy allocate armController to armSoftware.trajectoryPlanner;
        allocation : RealizedBy allocate jointDrives.shoulder to armSoftware.servoLoop;
        allocation : RealizedBy allocate jointDrives.elbow to armSoftware.servoLoop;
        allocation : RealizedBy allocate jointDrives.wrist to armSoftware.servoLoop;
        allocation : RealizedBy allocate safetyController to armSoftware.safetyMonitor;
        allocation : RealizedBy allocate endEffector.gripperDrive to armSoftware.gripperService;
        allocation : RealizedBy allocate armController to armSoftware::rtos;
        satisfy stopOnCollision by safetyController;
    }
    item def JointCommand specializes InterfaceItem {
        @MemoIdentity { :>> label = "Joint Command"; }
    }
    item def CollisionAlert specializes InterfaceItem {
        @MemoIdentity { :>> label = "Collision Alert"; }
    }
}
