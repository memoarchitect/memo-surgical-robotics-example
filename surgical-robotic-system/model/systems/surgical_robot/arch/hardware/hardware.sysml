// The hardware that realizes the logical architecture.
package memo_surgical_robot_hardware {
    private import memo::*;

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
}
