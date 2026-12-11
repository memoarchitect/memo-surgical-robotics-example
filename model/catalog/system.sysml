// Illustrative surgical robotic system for MEMO. It does not describe a real device.
package memo_surgical_robot {
    private import memo_core_common::*;
    private import memo_architecture_logical_structure::*;
    private import memo_architecture_implementation_software_interfaces::*;

    part surgeon : LogicalComponent {
        @MemoIdentity { :>> label = "Surgeon"; }
        out port handMotionOut : LogicalPort;
        out port pedalOut : LogicalPort;
        out port headPresenceOut : LogicalPort;
    }
    part patient : LogicalComponent {
        @MemoIdentity { :>> label = "Patient"; }
        in port instrumentContactIn : LogicalPort;
        in port scopeViewIn : LogicalPort;
    }

    part surgicalRoboticSystem : LogicalComponent {
        @MemoIdentity { :>> label = "Surgical Robotic System"; }

        part surgicalConsole : LogicalComponent {
            @MemoIdentity { :>> label = "Surgical Console"; }
            part viewer3d : LogicalComponent {
                @MemoIdentity { :>> label = "3D Viewer"; }
                in port headPresenceIn : LogicalPort;
                in port stereoVideoIn : LogicalPort;
                out port presenceOut : LogicalPort;
            }
            part handControllers : LogicalComponent {
                @MemoIdentity { :>> label = "Hand Controllers"; }
                in port handMotionIn : LogicalPort;
                out port handCommandOut : LogicalPort;
            }
            part footPedals : LogicalComponent {
                @MemoIdentity { :>> label = "Foot Pedals"; }
                in port pedalIn : LogicalPort;
                out port modeCommandOut : LogicalPort;
            }
        }

        part patientCart : LogicalComponent {
            @MemoIdentity { :>> label = "Patient Cart (Robot)"; }
            part roboticArms : LogicalComponent {
                @MemoIdentity { :>> label = "Robotic Arms"; }
                in port jointCommandIn : LogicalPort;
                out port jointPositionOut : LogicalPort;
                out port toolDriveOut : LogicalPort;
                in port armPowerIn : LogicalPort;
            }
            part instruments : LogicalComponent {
                @MemoIdentity { :>> label = "Instruments"; }
                in port toolDriveIn : LogicalPort;
                out port instrumentContactOut : LogicalPort;
            }
            part controlsAndSafety : LogicalComponent {
                @MemoIdentity { :>> label = "Controls & Safety"; }
                in port jointPositionIn : LogicalPort;
                in port safeStopIn : LogicalPort;
                out port positionCheckOut : LogicalPort;
            }
        }

        part visionAndImaging : LogicalComponent {
            @MemoIdentity { :>> label = "Vision & Imaging"; }
            part endoscopeCamera : LogicalComponent {
                @MemoIdentity { :>> label = "Endoscope Camera"; }
                out port scopeViewOut : LogicalPort;
                out port rawVideoOut : LogicalPort;
            }
            part imageProcessor : LogicalComponent {
                @MemoIdentity { :>> label = "Image Processor"; }
                in port rawVideoIn : LogicalPort;
                out port stereoVideoOut : LogicalPort;
                out port teamVideoOut : LogicalPort;
                out port videoStatusOut : LogicalPort;
            }
            part orDisplay : LogicalComponent {
                @MemoIdentity { :>> label = "OR Display"; }
                in port teamVideoIn : LogicalPort;
            }
        }

        part computeAndSoftware : LogicalComponent {
            @MemoIdentity { :>> label = "Compute & Software"; }
            part motionSoftware : LogicalComponent {
                @MemoIdentity { :>> label = "Motion Software"; }
                in port handCommandIn : LogicalPort;
                in port modeCommandIn : LogicalPort;
                in port presenceIn : LogicalPort;
                in port videoStatusIn : LogicalPort;
                out port jointCommandOut : LogicalPort;
                out port heartbeatOut : LogicalPort;
                out port eventOut : LogicalPort;
            }
            part safetyMonitor : LogicalComponent {
                @MemoIdentity { :>> label = "Safety Monitor"; }
                in port heartbeatIn : LogicalPort;
                in port positionCheckIn : LogicalPort;
                out port safeStopOut : LogicalPort;
            }
            part eventRecorder : LogicalComponent {
                @MemoIdentity { :>> label = "Event Recorder"; }
                in port eventIn : LogicalPort;
            }
        }

        part systemIntegration : LogicalComponent {
            @MemoIdentity { :>> label = "System Integration"; }
            part powerDistribution : LogicalComponent {
                @MemoIdentity { :>> label = "Power Distribution"; }
                out port armPowerOut : LogicalPort;
            }
        }
    }

    // Surgeon at the console
    interface handMotion : ComponentExchange connect surgeon.handMotionOut to surgicalRoboticSystem.surgicalConsole.handControllers.handMotionIn;
    interface pedal : ComponentExchange connect surgeon.pedalOut to surgicalRoboticSystem.surgicalConsole.footPedals.pedalIn;
    interface headPresence : ComponentExchange connect surgeon.headPresenceOut to surgicalRoboticSystem.surgicalConsole.viewer3d.headPresenceIn;

    // Console to software
    interface handCommand : ComponentExchange connect surgicalRoboticSystem.surgicalConsole.handControllers.handCommandOut to surgicalRoboticSystem.computeAndSoftware.motionSoftware.handCommandIn;
    interface modeCommand : ComponentExchange connect surgicalRoboticSystem.surgicalConsole.footPedals.modeCommandOut to surgicalRoboticSystem.computeAndSoftware.motionSoftware.modeCommandIn;
    interface presence : ComponentExchange connect surgicalRoboticSystem.surgicalConsole.viewer3d.presenceOut to surgicalRoboticSystem.computeAndSoftware.motionSoftware.presenceIn;

    // Software to robot
    interface jointCommand : ComponentExchange connect surgicalRoboticSystem.computeAndSoftware.motionSoftware.jointCommandOut to surgicalRoboticSystem.patientCart.roboticArms.jointCommandIn;
    interface toolDrive : ComponentExchange connect surgicalRoboticSystem.patientCart.roboticArms.toolDriveOut to surgicalRoboticSystem.patientCart.instruments.toolDriveIn;
    interface instrumentContact : ComponentExchange connect surgicalRoboticSystem.patientCart.instruments.instrumentContactOut to patient.instrumentContactIn;

    // Safety loop
    interface jointPosition : ComponentExchange connect surgicalRoboticSystem.patientCart.roboticArms.jointPositionOut to surgicalRoboticSystem.patientCart.controlsAndSafety.jointPositionIn;
    interface positionCheck : ComponentExchange connect surgicalRoboticSystem.patientCart.controlsAndSafety.positionCheckOut to surgicalRoboticSystem.computeAndSoftware.safetyMonitor.positionCheckIn;
    interface heartbeat : ComponentExchange connect surgicalRoboticSystem.computeAndSoftware.motionSoftware.heartbeatOut to surgicalRoboticSystem.computeAndSoftware.safetyMonitor.heartbeatIn;
    interface safeStop : ComponentExchange connect surgicalRoboticSystem.computeAndSoftware.safetyMonitor.safeStopOut to surgicalRoboticSystem.patientCart.controlsAndSafety.safeStopIn;
    interface events : ComponentExchange connect surgicalRoboticSystem.computeAndSoftware.motionSoftware.eventOut to surgicalRoboticSystem.computeAndSoftware.eventRecorder.eventIn;

    // Vision
    interface scopeView : ComponentExchange connect surgicalRoboticSystem.visionAndImaging.endoscopeCamera.scopeViewOut to patient.scopeViewIn;
    interface rawVideo : ComponentExchange connect surgicalRoboticSystem.visionAndImaging.endoscopeCamera.rawVideoOut to surgicalRoboticSystem.visionAndImaging.imageProcessor.rawVideoIn;
    interface stereoVideo : ComponentExchange connect surgicalRoboticSystem.visionAndImaging.imageProcessor.stereoVideoOut to surgicalRoboticSystem.surgicalConsole.viewer3d.stereoVideoIn;
    interface teamVideo : ComponentExchange connect surgicalRoboticSystem.visionAndImaging.imageProcessor.teamVideoOut to surgicalRoboticSystem.visionAndImaging.orDisplay.teamVideoIn;
    interface videoStatus : ComponentExchange connect surgicalRoboticSystem.visionAndImaging.imageProcessor.videoStatusOut to surgicalRoboticSystem.computeAndSoftware.motionSoftware.videoStatusIn;

    // Power
    interface armPower : ComponentExchange connect surgicalRoboticSystem.systemIntegration.powerDistribution.armPowerOut to surgicalRoboticSystem.patientCart.roboticArms.armPowerIn;
}
