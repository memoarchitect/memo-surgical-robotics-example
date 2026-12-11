package memo_surgical_robot_project {
    private import memo_surgical_robot::*;
    private import memo_surgical_robot_views::*;
    private import memo_core_common::*;
    private import memo_core_enumerations::*;
    private import memo_methodology_core::*;
    private import memo_methodology_profiles::*;
    part projectBinding : ModelMethodBinding {
        @MemoIdentity { :>> label = "Surgical Robotic System"; }
        attribute :>> modelName = "Surgical Robotic System";
        ref :>> selectedMethodology = mdDefaultDefinition;
        attribute :>> scopeMode = ScopeModeKind::explicit;
    }
}
