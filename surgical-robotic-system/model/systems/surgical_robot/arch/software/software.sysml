// The software that realizes the logical architecture.
package memo_surgical_robot_software {
    private import memo::*;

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
