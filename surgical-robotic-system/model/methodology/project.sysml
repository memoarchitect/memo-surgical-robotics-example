// Surgical robotic system: model identity and method binding (the entrypoint).
package memo_surgical_robot_project {
    private import memo::*;
    private import memo_methodology_core::*;
    private import memo_methodology_profiles::*;
    private import memo_surgical_robot::*;
    private import memo_surgical_robot_book::*;
    private import memo_surgical_robot_clinical::*;
    private import memo_surgical_robot_cybersecurity::*;
    private import memo_surgical_robot_functions::*;
    private import memo_surgical_robot_hardware::*;
    private import memo_surgical_robot_requirements::*;
    private import memo_surgical_robot_risk::*;
    private import memo_surgical_robot_software::*;
    private import memo_surgical_robot_verification::*;
    private import memo_surgical_robot_views::*;

    part projectBinding : ModelMethodBinding {
        @MemoIdentity { :>> providedId = "SRS-PMB-001"; :>> label = "Surgical robotic system method binding"; }
        attribute :>> modelName = "Surgical Robotic System";
        ref :>> selectedMethodology = mdDefaultDefinition;
        attribute :>> scopeMode = ScopeModeKind::explicit;
    }
}
