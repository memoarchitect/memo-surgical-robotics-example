// The hardware that realizes the manipulator's logical parts.
package robot_cell_family_systems_manipulation_hardware {
    private import memo::*;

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
    connection : ContainsPart connect armHardware.controllerBoard to controllerCpu;
}
