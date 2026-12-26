// Surgical robotic system: the full logical architecture, the hardware and
// software that realize it, and the safety patterns from memo's focused
// surgical-robot example (redundant and monitor channels with declared
// independence, an instrument-exchange interlock, a mechanical-force flow and a
// haptic operator interface). Illustrative only: it describes no real device.
package memo_surgical_robot {
    private import memo::*;

    // ─── The people who use the system ───────────────────────────────────
    part surgeon : User {
        @MemoIdentity { :>> providedId = "SRS-ACT-001"; :>> label = "Surgeon"; }
        attribute :>> actorKind = ActorKind::clinician;
    }
    part orTeam : User {
        @MemoIdentity { :>> providedId = "SRS-ACT-002"; :>> label = "OR team"; }
        attribute :>> actorKind = ActorKind::clinician;
    }

    // ─── Logical architecture ────────────────────────────────────────────
    part def SurgicalRobotSystem specializes System {
        @MemoIdentity { :>> providedId = "SRS-SYS-001"; :>> label = "Surgical Robotic System"; }
        attribute :>> systemBoundaryDescription = "Surgeon console, patient cart with arms and instruments, vision tower, control computers and the cabling and power that join them.";

        part surgicalConsole : Subsystem {
            @MemoIdentity { :>> providedId = "SRS-SUB-001"; :>> label = "Surgical Console"; }
            part viewer3d : LogicalComponent {
                @MemoIdentity { :>> providedId = "SRS-LC-001"; :>> label = "3D Viewer"; }
                attribute :>> responsibility = "Show the stereo image and detect that the surgeon's head is in place.";
                in port stereoVideoIn : ~LogicalPort;
                out port presenceOut : LogicalPort;
            }
            part handControllers : LogicalComponent {
                @MemoIdentity { :>> providedId = "SRS-LC-002"; :>> label = "Hand Controllers"; }
                attribute :>> responsibility = "Measure hand position and grip, scale motion and filter tremor.";
                out port handCommandOut : LogicalPort;
            }
            part footPedals : LogicalComponent {
                @MemoIdentity { :>> providedId = "SRS-LC-003"; :>> label = "Foot Pedals"; }
                attribute :>> responsibility = "Switch between camera and instrument control and clutch the hands.";
                out port modeCommandOut : LogicalPort;
            }
        }

        part patientCart : Subsystem {
            @MemoIdentity { :>> providedId = "SRS-SUB-002"; :>> label = "Patient Cart (Robot)"; }
            part roboticArms : LogicalComponent {
                @MemoIdentity { :>> providedId = "SRS-LC-004"; :>> label = "Robotic Arms"; }
                attribute :>> responsibility = "Hold the camera and instruments around a fixed pivot and move them as commanded.";
                in port jointCommandIn : ~LogicalPort;
                out port jointPositionOut : LogicalPort;
                out port toolDriveOut : LogicalPort;
                in port armPowerIn : ~LogicalPort;
                out port armMotionOut : LogicalPort;
            }
            part instruments : LogicalComponent {
                @MemoIdentity { :>> providedId = "SRS-LC-005"; :>> label = "Instruments"; }
                attribute :>> responsibility = "Grip, cut and suture tissue with a wristed tip.";
                in port toolDriveIn : ~LogicalPort;
            }
            part controlsAndSafety : LogicalComponent {
                @MemoIdentity { :>> providedId = "SRS-LC-006"; :>> label = "Controls & Safety"; }
                attribute :>> responsibility = "Cross-check arm position on a second channel, brake on power loss and stop on emergency stop.";
                in port jointPositionIn : ~LogicalPort;
                in port safeStopIn : ~LogicalPort;
                out port positionCheckOut : LogicalPort;
            }
            // Interlock: instrument exchange is blocked while an arm is in motion.
            part instrumentExchangeInterlock : LogicalComponent {
                @MemoIdentity { :>> providedId = "SRS-LC-007"; :>> label = "Instrument exchange interlock"; }
                attribute :>> responsibility = "Block instrument exchange while the arm is in motion.";
                attribute :>> channelRole = ChannelRoleKind::interlock;
                in port armMotionIn : ~LogicalPort;
            }
        }

        part visionAndImaging : Subsystem {
            @MemoIdentity { :>> providedId = "SRS-SUB-003"; :>> label = "Vision & Imaging"; }
            part endoscopeCamera : LogicalComponent {
                @MemoIdentity { :>> providedId = "SRS-LC-008"; :>> label = "Endoscope Camera"; }
                attribute :>> responsibility = "Light the site and capture stereo video.";
                out port rawVideoOut : LogicalPort;
            }
            part imageProcessor : LogicalComponent {
                @MemoIdentity { :>> providedId = "SRS-LC-009"; :>> label = "Image Processor"; }
                attribute :>> responsibility = "Process video with low delay and detect loss of signal.";
                in port rawVideoIn : ~LogicalPort;
                out port stereoVideoOut : LogicalPort;
                out port teamVideoOut : LogicalPort;
                out port videoStatusOut : LogicalPort;
            }
            part orDisplay : LogicalComponent {
                @MemoIdentity { :>> providedId = "SRS-LC-010"; :>> label = "OR Display"; }
                attribute :>> responsibility = "Mirror the surgeon's view for the team.";
                in port teamVideoIn : ~LogicalPort;
            }
        }

        part computeAndSoftware : Subsystem {
            @MemoIdentity { :>> providedId = "SRS-SUB-004"; :>> label = "Compute & Software"; }
            // Control channels: primary and diverse monitor, with declared independence.
            part motionSoftware : LogicalComponent {
                @MemoIdentity { :>> providedId = "SRS-LC-011"; :>> label = "Motion control channel"; }
                attribute :>> responsibility = "Map hand motion to joint motion within speed, force and collision limits.";
                attribute :>> channelRole = ChannelRoleKind::primary;
                in port handCommandIn : ~LogicalPort;
                in port modeCommandIn : ~LogicalPort;
                in port presenceIn : ~LogicalPort;
                in port videoStatusIn : ~LogicalPort;
                out port jointCommandOut : LogicalPort;
                out port heartbeatOut : LogicalPort;
                out port eventOut : LogicalPort;
            }
            part safetyMonitor : LogicalComponent {
                @MemoIdentity { :>> providedId = "SRS-LC-012"; :>> label = "Motion monitor channel"; }
                attribute :>> responsibility = "Watch the primary channel and arm position and trigger a safe stop on any fault.";
                attribute :>> channelRole = ChannelRoleKind::monitor;
                attribute :>> diversityBasis = "independent encoder set and diverse processor family";
                in port heartbeatIn : ~LogicalPort;
                in port positionCheckIn : ~LogicalPort;
                out port safeStopOut : LogicalPort;
            }
            part eventRecorder : LogicalComponent {
                @MemoIdentity { :>> providedId = "SRS-LC-013"; :>> label = "Event Recorder"; }
                attribute :>> responsibility = "Record commands, alarms and faults with time stamps.";
                in port eventIn : ~LogicalPort;
            }
            connection : IndependentOf connect safetyMonitor to motionSoftware {
                attribute :>> independenceBasis = "separate sensing, power, and processing; common-cause analysis SRS-CCA-01";
            }
        }

        part systemIntegration : Subsystem {
            @MemoIdentity { :>> providedId = "SRS-SUB-005"; :>> label = "System Integration"; }
            part powerDistribution : LogicalComponent {
                @MemoIdentity { :>> providedId = "SRS-LC-014"; :>> label = "Power Distribution"; }
                attribute :>> responsibility = "Isolate the patient from mains and keep the system running briefly on battery.";
                out port armPowerOut : LogicalPort;
            }
        }

        // Console to software
        interface handCommand : LogicalInterface connect surgicalConsole.handControllers.handCommandOut to computeAndSoftware.motionSoftware.handCommandIn;
        interface modeCommand : LogicalInterface connect surgicalConsole.footPedals.modeCommandOut to computeAndSoftware.motionSoftware.modeCommandIn;
        interface presence : LogicalInterface connect surgicalConsole.viewer3d.presenceOut to computeAndSoftware.motionSoftware.presenceIn;
        // Software to robot
        interface jointCommand : LogicalInterface connect computeAndSoftware.motionSoftware.jointCommandOut to patientCart.roboticArms.jointCommandIn;
        interface toolDrive : LogicalInterface connect patientCart.roboticArms.toolDriveOut to patientCart.instruments.toolDriveIn;
        // Safety loop
        interface armMotion : LogicalInterface connect patientCart.roboticArms.armMotionOut to patientCart.instrumentExchangeInterlock.armMotionIn;
        interface jointPosition : LogicalInterface connect patientCart.roboticArms.jointPositionOut to patientCart.controlsAndSafety.jointPositionIn;
        interface positionCheck : LogicalInterface connect patientCart.controlsAndSafety.positionCheckOut to computeAndSoftware.safetyMonitor.positionCheckIn;
        interface heartbeat : LogicalInterface connect computeAndSoftware.motionSoftware.heartbeatOut to computeAndSoftware.safetyMonitor.heartbeatIn;
        interface safeStop : LogicalInterface connect computeAndSoftware.safetyMonitor.safeStopOut to patientCart.controlsAndSafety.safeStopIn;
        interface events : LogicalInterface connect computeAndSoftware.motionSoftware.eventOut to computeAndSoftware.eventRecorder.eventIn;
        // Vision
        interface rawVideo : LogicalInterface connect visionAndImaging.endoscopeCamera.rawVideoOut to visionAndImaging.imageProcessor.rawVideoIn;
        interface stereoVideo : LogicalInterface connect visionAndImaging.imageProcessor.stereoVideoOut to surgicalConsole.viewer3d.stereoVideoIn;
        interface teamVideo : LogicalInterface connect visionAndImaging.imageProcessor.teamVideoOut to visionAndImaging.orDisplay.teamVideoIn;
        interface videoStatus : LogicalInterface connect visionAndImaging.imageProcessor.videoStatusOut to computeAndSoftware.motionSoftware.videoStatusIn;
        // Power
        interface armPower : LogicalInterface connect systemIntegration.powerDistribution.armPowerOut to patientCart.roboticArms.armPowerIn;

        // Realization: what is built for each logical component
        allocation : RealizedBy allocate self to surgicalHardware;
        allocation : RealizedBy allocate self to surgicalSoftware;
        allocation : RealizedBy allocate surgicalConsole.viewer3d to surgicalHardware.stereoViewer;
        allocation : RealizedBy allocate surgicalConsole.handControllers to surgicalHardware.hapticGrip;
        allocation : RealizedBy allocate surgicalConsole.footPedals to surgicalHardware.footPedalUnit;
        allocation : RealizedBy allocate patientCart.roboticArms to surgicalHardware.jointDrive;
        allocation : RealizedBy allocate patientCart.instruments to surgicalHardware.instrumentShaft;
        allocation : RealizedBy allocate patientCart.controlsAndSafety to surgicalHardware.positionEncoders;
        allocation : RealizedBy allocate patientCart.controlsAndSafety to surgicalHardware.armBrakes;
        allocation : RealizedBy allocate patientCart.instrumentExchangeInterlock to surgicalSoftware.interlockLogic;
        allocation : RealizedBy allocate visionAndImaging.endoscopeCamera to surgicalHardware.endoscope;
        allocation : RealizedBy allocate visionAndImaging.imageProcessor to surgicalSoftware.imagePipeline;
        allocation : RealizedBy allocate visionAndImaging.orDisplay to surgicalHardware.orMonitor;
        allocation : RealizedBy allocate computeAndSoftware.motionSoftware to surgicalSoftware.motionControl;
        allocation : RealizedBy allocate computeAndSoftware.safetyMonitor to surgicalSoftware.safetyMonitorSw;
        allocation : RealizedBy allocate computeAndSoftware.eventRecorder to surgicalSoftware.eventLogger;
        allocation : RealizedBy allocate systemIntegration.powerDistribution to surgicalHardware.isolatedPowerSupply;
    }
    part surgicalRoboticSystem : SurgicalRobotSystem;

    // ─── Hardware ────────────────────────────────────────────────────────
    part surgicalHardware : PhysicalAssembly {
        @MemoIdentity { :>> providedId = "SRS-HW-000"; :>> label = "Surgical robot hardware"; }
        part stereoViewer : ElectronicComponent {
            @MemoIdentity { :>> providedId = "SRS-HW-010"; :>> label = "Stereo viewer with head sensor"; }
            attribute :>> patientContact = false;
        }
        // The grip is hardware the surgeon holds, so it is an
        // OperatorInterfaceElement (a PhysicalComponent), not a software UIElement.
        part hapticGrip : OperatorInterfaceElement {
            @MemoIdentity { :>> providedId = "SRS-UI-001"; :>> label = "Haptic master grip"; }
            attribute :>> patientContact = false;
            attribute :>> formKind = OperatorInterfaceFormKind::hapticIndicator;
            attribute :>> guardedAgainstInadvertentActuation = true;
        }
        part footPedalUnit : OperatorInterfaceElement {
            @MemoIdentity { :>> providedId = "SRS-UI-002"; :>> label = "Foot pedal unit"; }
            attribute :>> patientContact = false;
            attribute :>> guardedAgainstInadvertentActuation = true;
        }
        part jointDrive : Actuator {
            @MemoIdentity { :>> providedId = "SRS-HW-001"; :>> label = "Joint drive actuator"; }
            attribute :>> patientContact = false;
            attribute :>> actuationKind = "brushless DC servo with harmonic drive";
            out port pDriveOut : PhysicalPort;
        }
        part instrumentShaft : MechanicalPart {
            @MemoIdentity { :>> providedId = "SRS-HW-002"; :>> label = "Instrument shaft"; }
            attribute :>> mechanicalFunction = "transmits actuation to end effector";
            attribute :>> patientContact = true;
            attribute :>> contactNature = "internal tissue, direct";
            attribute :>> contactDuration = "limited (<24 h)";
            in port pDriveIn : PhysicalPort;
        }
        // Mechanical-force flow from actuator to instrument tip.
        flow tipForce : LogicalTransfer from jointDrive.pDriveOut to instrumentShaft.pDriveIn {
            @MemoIdentity { :>> providedId = "SRS-EX-001"; :>> label = "Tip force transmission"; }
            attribute :>> contentKind = FlowContentKind::mechanicalForce;
        }
        part positionEncoders : Sensor {
            @MemoIdentity { :>> providedId = "SRS-HW-003"; :>> label = "Independent joint encoders"; }
            attribute :>> patientContact = false;
        }
        part armBrakes : Actuator {
            @MemoIdentity { :>> providedId = "SRS-HW-004"; :>> label = "Fail-safe arm brakes"; }
            attribute :>> patientContact = false;
        }
        part endoscope : Sensor {
            @MemoIdentity { :>> providedId = "SRS-HW-005"; :>> label = "Stereo endoscope"; }
            attribute :>> patientContact = true;
            attribute :>> contactNature = "internal tissue, direct";
            attribute :>> contactDuration = "limited (<24 h)";
        }
        part orMonitor : ElectronicComponent {
            @MemoIdentity { :>> providedId = "SRS-HW-006"; :>> label = "OR monitor"; }
            attribute :>> patientContact = false;
        }
        part isolatedPowerSupply : ElectronicComponent {
            @MemoIdentity { :>> providedId = "SRS-HW-007"; :>> label = "Isolated power supply with battery"; }
            attribute :>> patientContact = false;
        }
    }

    // ─── Software ────────────────────────────────────────────────────────
    part surgicalSoftware : SoftwareSystem {
        @MemoIdentity { :>> providedId = "SRS-SW-000"; :>> label = "Surgical robot software"; }
        part motionControl : SoftwareComponent {
            @MemoIdentity { :>> providedId = "SRS-SW-001"; :>> label = "Motion control"; }
        }
        part safetyMonitorSw : SoftwareComponent {
            @MemoIdentity { :>> providedId = "SRS-SW-002"; :>> label = "Safety monitor"; }
        }
        part interlockLogic : SoftwareComponent {
            @MemoIdentity { :>> providedId = "SRS-SW-003"; :>> label = "Instrument exchange interlock logic"; }
        }
        part imagePipeline : SoftwareComponent {
            @MemoIdentity { :>> providedId = "SRS-SW-004"; :>> label = "Image pipeline"; }
        }
        part eventLogger : SoftwareComponent {
            @MemoIdentity { :>> providedId = "SRS-SW-005"; :>> label = "Event logger"; }
        }
    }
}
