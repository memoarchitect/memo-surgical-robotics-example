// The manipulator: grasps a workpiece with its gripper and reports each grasp. It imports the family's shared package
// only.
package robot_cell_family_systems_manipulation_manipulation_system {
    private import memo::*;
    private import robot_cell_family_shared::*;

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

    action fnExecuteGrasp : SystemFunction {
        @MemoIdentity { :>> providedId = "RCF-MAN-F-001"; :>> label = "Execute Grasp"; }
        out graspEventOut : GraspEvent;
        attribute :>> outputDescription = "Grasp made within the set force and time limits, and the event that records it";
    }

    use case ucExecuteGrasp : OperationalUseCase {
        @MemoIdentity { :>> providedId = "RCF-MAN-UC-001"; :>> label = "Execute Grasp"; }
        attribute :>> useCaseKind = UseCaseKind::care;
        subject :>> supportingSystem : ManipulatorSystem;
        actor operator = cellOperator;
    }
    use case pickAndPlaceAWorkpiece : OperationalUseCase {
        @MemoIdentity { :>> label = "Pick and place a workpiece"; }
        attribute :>> goalStatement = "Move a workpiece from its pick position to its place position without damage.";
        attribute :>> successOutcome = "The workpiece rests at its place position and the grasp is reported.";
        attribute :>> useCaseKind = UseCaseKind::care;
        subject :>> supportingSystem : ManipulatorSystem;
        actor cellOperator = robot_cell_family_shared::cellOperator;
    }
    part pickAndPlaceCycle : OperationalWorkflow {
        @MemoIdentity { :>> label = "Pick and place cycle"; }
        action nominalPickAndPlace : OperativeScenario {
            @MemoIdentity { :>> label = "Nominal pick and place"; }
            attribute :>> preCondition = "A workpiece waits at the pick position and the cell is clear.";
            attribute :>> postCondition = "The workpiece rests at the place position.";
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
    item def JointCommand specializes InterfaceItem {
        @MemoIdentity { :>> label = "Joint Command"; }
    }
    item def CollisionAlert specializes InterfaceItem {
        @MemoIdentity { :>> label = "Collision Alert"; }
    }
    part armHardware : PhysicalAssembly {
        @MemoIdentity { :>> label = "Arm hardware"; }
        part controllerBoard : ElectronicComponent {
            @MemoIdentity { :>> label = "Controller board"; }
            attribute :>> patientContact = false;
            out port wristDriveLinkOut : ServoDrivePort {
                @MemoIdentity { :>> label = "Wrist drive link out"; }
            }
            out port shoulderDriveLinkOut : ServoDrivePort {
                @MemoIdentity { :>> label = "Shoulder drive link out"; }
            }
            out port elbowDriveLinkOut : ServoDrivePort {
                @MemoIdentity { :>> label = "Elbow drive link out"; }
            }
            out port forceSensingOut : ForceSignalPort {
                @MemoIdentity { :>> label = "Force sensing out"; }
            }
        }
        part shoulderServo : Actuator {
            @MemoIdentity { :>> label = "Shoulder servo"; }
            attribute :>> patientContact = false;
            in port shoulderDriveLinkIn : ServoDrivePort {
                @MemoIdentity { :>> label = "Shoulder drive link in"; }
            }
        }
        part elbowServo : Actuator {
            @MemoIdentity { :>> label = "Elbow servo"; }
            attribute :>> patientContact = false;
            in port elbowDriveLinkIn : ServoDrivePort {
                @MemoIdentity { :>> label = "Elbow drive link in"; }
            }
        }
        part wristServo : Actuator {
            @MemoIdentity { :>> label = "Wrist servo"; }
            attribute :>> patientContact = false;
            part holdingBrake : Actuator {
                @MemoIdentity { :>> label = "Holding brake"; }
                attribute :>> patientContact = false;
            }
            in port wristDriveLinkIn : ServoDrivePort {
                @MemoIdentity { :>> label = "Wrist drive link in"; }
            }
        }
        part gripperAssembly : PhysicalSubassembly {
            @MemoIdentity { :>> label = "Gripper assembly"; }
            part forceTorqueSensor : Sensor {
                @MemoIdentity { :>> label = "Force torque sensor"; }
                attribute :>> patientContact = false;
                in port forceSensingIn : ForceSignalPort {
                    @MemoIdentity { :>> label = "Force sensing in"; }
                }
            }
            in port forceSensingIn : ForceSignalPort {
                @MemoIdentity { :>> label = "Force sensing in"; }
            }
            bind forceSensingIn = forceTorqueSensor.forceSensingIn;
        }
        part wristCable : Cable {
            @MemoIdentity { :>> label = "Wrist cable"; }
            attribute :>> patientContact = false;
        }
        interface wristDriveLink : ServoDriveLink connect controllerBoard.wristDriveLinkOut to wristServo.wristDriveLinkIn;
        interface shoulderDriveLink : ServoDriveLink connect controllerBoard.shoulderDriveLinkOut to shoulderServo.shoulderDriveLinkIn;
        interface elbowDriveLink : ServoDriveLink connect controllerBoard.elbowDriveLinkOut to elbowServo.elbowDriveLinkIn;
        interface forceSensing : ForceSensingLink connect controllerBoard.forceSensingOut to gripperAssembly.forceSensingIn;
    }
    port def ServoDrivePort specializes PhysicalPort {
        @MemoIdentity { :>> label = "Servo drive port"; }
    }
    interface def ServoDriveLink specializes PhysicalInterface {
        @MemoIdentity { :>> label = "Servo drive link"; }
        end :>> sourcePort : ServoDrivePort;
        end :>> targetPort : ServoDrivePort;
    }
    port def ForceSignalPort specializes PhysicalPort {
        @MemoIdentity { :>> label = "Force signal port"; }
    }
    interface def ForceSensingLink specializes PhysicalInterface {
        @MemoIdentity { :>> label = "Force sensing link"; }
        end :>> sourcePort : ForceSignalPort;
        end :>> targetPort : ForceSignalPort;
    }
    part armSoftware : SoftwareSystem {
        @MemoIdentity { :>> label = "Arm software"; }
        part trajectoryPlanner : SoftwareComponent {
            @MemoIdentity { :>> label = "Trajectory planner"; }
        }
        part servoLoop : SoftwareComponent {
            @MemoIdentity { :>> label = "Servo loop"; }
        }
        part safetyMonitor : SoftwareComponent {
            @MemoIdentity { :>> label = "Safety monitor"; }
        }
        part gripperService : SoftwareComponent {
            @MemoIdentity { :>> label = "Gripper service"; }
        }
        part rtos : SOUPSoftwareModule {
            @MemoIdentity { :>> label = "RTOS"; }
            attribute :>> supplier = "Fictional Kernel Works";
            attribute :>> moduleKind = ModuleKind::'package';
            attribute :>> responsibility = "Schedule the controller's tasks and keep their deadlines.";
            attribute :>> safetyClass = SafetyClassKind::B;
        }
    }
    part controllerCpu : ProcessingNode {
        @MemoIdentity { :>> label = "Controller CPU"; }
        attribute :>> nodeKind = ProcessingNodeKind::SoC;
        attribute :>> processorArchitecture = "ARMv8-A";
        attribute :>> safetyPartition = true;
        attribute :>> redundancyKind = "none";
        attribute :>> supportsContainerization = false;
        attribute :>> realTimeCapable = true;
        attribute :>> status = ElementStatusKind::draft;
        attribute :>> lifecycleState = LifecycleStateKind::development;
        part controllerMemory : MemoryDevice {
            @MemoIdentity { :>> label = "Controller memory"; }
            attribute :>> memoryKind = "DDR4";
            attribute :>> capacityMB = 512 [mega*B];
            attribute :>> nonVolatile = false;
        }
    }
    part rtos_4_2_1 : SOUPVersion {
        @MemoIdentity { :>> label = "Controller RTOS 4.2.1"; }
        attribute :>> revision = "4.2.1";
        attribute :>> knownAnomalies = "Published anomaly list for 4.2.1 reviewed; no listed anomaly can lead to a hazardous situation in the arm's use.";
    }
    #ReleaseOf dependency from rtos_4_2_1 to armSoftware::rtos;

    part controllerRtos : RuntimeEnvironment {
        @MemoIdentity { :>> label = "Controller RTOS"; }
        attribute :>> environmentKind = "RTOS";
        attribute :>> osOrRtos = "RTOS 4.2.1";
    }
    allocation : DeployedOn allocate controllerRtos to controllerCpu;
    part armFirmwareImage : SoftwareDeploymentUnit {
        @MemoIdentity { :>> label = "Arm firmware image"; }
        attribute :>> unitKind = "firmware image";
        attribute :>> version = "1.0.0";
        attribute :>> integrityProtection = "Signed image, signature checked by the boot loader";
        attribute :>> installationMechanism = "Flashed over the service port at manufacture and service";
        attribute :>> status = ElementStatusKind::draft;
        attribute :>> lifecycleState = LifecycleStateKind::development;
    }
    allocation : DeploysTo allocate armFirmwareImage to controllerCpu;
    allocation : BuildsInto allocate armSoftware.trajectoryPlanner to armFirmwareImage;
    allocation : BuildsInto allocate armSoftware.servoLoop to armFirmwareImage;
    allocation : BuildsInto allocate armSoftware.safetyMonitor to armFirmwareImage;
    allocation : BuildsInto allocate armSoftware.gripperService to armFirmwareImage;
    allocation : BuildsInto allocate armSoftware.rtos to armFirmwareImage;
    allocation : HostedBy allocate controllerCpu to armHardware.controllerBoard;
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
    item movingArmStrikesAPerson : Hazard {
        @MemoIdentity { :>> label = "Moving arm strikes a person"; }
        attribute :>> hazardType = HazardTypeKind::energyExposure;
        attribute :>> severity = SeverityKind::serious;
        attribute :>> foreseeable = true;
        attribute :>> status = ElementStatusKind::draft;
    }
    item collisionNotDetected : HazardCause {
        @MemoIdentity { :>> label = "Collision not detected"; }
        attribute :>> causeSource = CauseSourceKind::software;
        attribute :>> contributingFactors = "Force threshold set too high; force sensor drift";
        attribute :>> status = ElementStatusKind::draft;
    }
    item personInsideTheArmSReachWhileItMoves : HazardousSituation {
        @MemoIdentity { :>> label = "Person inside the arm's reach while it moves"; }
        attribute :>> exposedPersons = "Cell operator, maintenance staff";
        attribute :>> operatingCondition = "Automatic pick-and-place cycle running";
        attribute :>> probabilityOfOccurrence = ProbabilityKind::remote;
        attribute :>> status = ElementStatusKind::draft;
    }
    item crushOrImpactInjury : Harm {
        @MemoIdentity { :>> label = "Crush or impact injury"; }
        attribute :>> clinicalImpact = "Bruising to fracture of the hand or arm";
        attribute :>> reversibility = "Usually reversible";
        attribute :>> severity = SeverityKind::serious;
        attribute :>> status = ElementStatusKind::draft;
    }
    connection movingArmStrikesAPersonToPersonInsideTheArmSReachWhileItMoves : TracesRisk connect movingArmStrikesAPerson to personInsideTheArmSReachWhileItMoves;
    connection collisionNotDetectedToMovingArmStrikesAPerson : TracesRisk connect collisionNotDetected to movingArmStrikesAPerson;
    connection movingArmStrikesAPersonToStopOnCollision : DerivesFrom connect movingArmStrikesAPerson to stopOnCollision;
    connection personInsideTheArmSReachWhileItMovesToCrushOrImpactInjury : TracesRisk connect personInsideTheArmSReachWhileItMoves to crushOrImpactInjury;
    part safeStopOnCollision : RiskControlMeasure {
        @MemoIdentity { :>> label = "Safe stop on collision"; }
        attribute :>> controlKind = RiskControlKind::protectiveMeasure;
        attribute :>> implementationKind = RiskControlImplementationKind::softwareDesign;
        attribute :>> verificationStatus = "planned";
        attribute :>> status = ElementStatusKind::draft;
        attribute :>> lifecycleState = LifecycleStateKind::development;
    }
    connection safeStopOnCollisionToMovingArmStrikesAPerson : Mitigates connect safeStopOnCollision to movingArmStrikesAPerson;
    part armStrikeInjuryRisk : Risk {
        @MemoIdentity { :>> label = "Arm strike injury risk"; }
        attribute :>> probabilityEstimate = ProbabilityKind::remote;
        attribute :>> severityEstimate = SeverityKind::serious;
        attribute :>> riskLevel = CriticalityKind::medium;
        attribute :>> acceptability = RiskAcceptabilityKind::alarp;
        attribute :>> estimationBasis = "Expert judgement against the cell risk matrix";
        attribute :>> analysisContext = "Automatic cycle with a person inside the arm's reach";
        attribute :>> status = ElementStatusKind::draft;
        attribute :>> lifecycleState = LifecycleStateKind::development;
    }
    part cellRiskMatrix : RiskMatrix {
        @MemoIdentity { :>> label = "Cell risk matrix"; }
        attribute :>> probabilityScaleDefinition = "Six levels, incredible to frequent";
        attribute :>> severityScaleDefinition = "Five levels, negligible to catastrophic";
        attribute :>> riskLevelMapping = "Probability by severity grid gives low, medium or high";
        attribute :>> acceptabilityThresholds = "Low acceptable; medium reduced as far as possible; high unacceptable";
        attribute :>> status = ElementStatusKind::draft;
        attribute :>> lifecycleState = LifecycleStateKind::development;
    }
    connection armStrikeInjuryRiskToCellRiskMatrix : AssessedAgainst connect armStrikeInjuryRisk to cellRiskMatrix;
    connection armStrikeInjuryRiskToCrushOrImpactInjury : EstimatedFor connect armStrikeInjuryRisk to crushOrImpactInjury;
    verification collisionStopTest : VerificationCase {
        @MemoIdentity { :>> label = "Collision stop test"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "A simulated collision at full speed brings every joint to rest with the brake held.";
        attribute :>> status = ElementStatusKind::draft;
        subject verified : Base::Anything[*] = (safeStopOnCollision);
        objective { verify stopOnCollision; }
    }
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
    connection tamperedTrajectoryToRejectUnsignedTrajectories : DerivesCyberRequirement connect tamperedTrajectory to rejectUnsignedTrajectories;
    verification tamperedTrajectoryTest : VerificationCase {
        @MemoIdentity { :>> label = "Tampered trajectory test"; }
        attribute :>> methodKind = MemoVerificationMethodKind::test;
        attribute :>> acceptanceCriteria = "A trajectory with an altered or missing signature is rejected and the arm does not move.";
        attribute :>> status = ElementStatusKind::draft;
        subject verified : Base::Anything[*] = (signedTrajectoryUpload);
        objective { verify rejectUnsignedTrajectories; }
    }
    connection handlePartsSafelyToRejectUnsignedTrajectories : DerivesFrom connect handlePartsSafely to rejectUnsignedTrajectories;
    satisfy rejectUnsignedTrajectories by armSoftware.trajectoryPlanner;

    view manipulationStructure : MemoInternalBlockView {
        @MemoIdentity { :>> label = "Manipulation structure"; :>> shortDescription = "The arm controller turns a trajectory into joint commands and drives the gripper."; }
        expose ManipulatorSystem::**;
        attribute :>> autoPopulate = false;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("Composes", "LogicalConnector", "Interface", "bind");
        }
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
    }
}
