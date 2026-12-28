// What the surgical robot does, as a chain of functions, and the software or
// hardware that performs each function.
package memo_surgical_robot_functions {
    private import memo::*;
    private import memo_surgical_robot_hardware::*;
    private import memo_surgical_robot_software::*;

    action teleoperateInstruments : SystemFunction {
        @MemoIdentity { :>> providedId = "SRS-F-001"; :>> label = "Teleoperate the instruments"; }
        attribute :>> outputDescription = "Instrument tips that follow the surgeon's scaled, tremor-filtered hand motion";
        action readHandMotion : SystemFunction {
            @MemoIdentity { :>> label = "Read hand motion"; }
        }
        action scaleAndFilterMotion : SystemFunction {
            @MemoIdentity { :>> label = "Scale and filter motion"; }
        }
        action driveArmJoints : SystemFunction {
            @MemoIdentity { :>> label = "Drive the arm joints"; }
        }
        action checkJointPositions : SystemFunction {
            @MemoIdentity { :>> label = "Check joint positions independently"; }
        }
        action holdOnMismatch : SystemFunction {
            @MemoIdentity { :>> label = "Hold the arms on a mismatch"; }
        }
        action teleoperationCycle : FunctionalFlow {
            @MemoIdentity { :>> label = "Teleoperation cycle"; }
            perform action step1 : SystemFunction :> teleoperateInstruments.readHandMotion {
                @MemoIdentity { :>> label = "Read hand motion"; }
            }
            perform action step2 : SystemFunction :> teleoperateInstruments.scaleAndFilterMotion {
                @MemoIdentity { :>> label = "Scale and filter motion"; }
            }
            perform action step3 : SystemFunction :> teleoperateInstruments.driveArmJoints {
                @MemoIdentity { :>> label = "Drive the arm joints"; }
            }
            perform action step4 : SystemFunction :> teleoperateInstruments.checkJointPositions {
                @MemoIdentity { :>> label = "Check joint positions independently"; }
            }
            first start then step1;
            first step1 then step2;
            first step2 then step3;
            perform action step5 : SystemFunction :> teleoperateInstruments.holdOnMismatch {
                @MemoIdentity { :>> label = "Hold the arms on a mismatch"; }
            }
            first step3 then step4;
            first step4 then step5;
            first step5 then done;
        }
    }
    // Each function is allocated to the software or hardware that performs it.
    allocate teleoperateInstruments.readHandMotion to surgicalHardware;
    allocate teleoperateInstruments.scaleAndFilterMotion to surgicalSoftware.motionControl;
    allocate teleoperateInstruments.driveArmJoints to surgicalSoftware.motionControl;
    allocate teleoperateInstruments.checkJointPositions to surgicalSoftware.safetyMonitorSw;
    allocate teleoperateInstruments.holdOnMismatch to surgicalSoftware.safetyMonitorSw;
    allocate teleoperateInstruments to surgicalSoftware;
}
