// The manipulator's structure diagram.
package robot_cell_family_systems_manipulation_views {
    private import memo::*;
    private import robot_cell_family_systems_manipulation_manipulation_system::*;

    view manipulationStructure : MemoBlockDefinitionView {
        @MemoIdentity { :>> label = "Manipulation structure"; :>> shortDescription = "The arm controller turns a trajectory into joint commands and drives the gripper."; }
        expose ManipulatorSystem;
        attribute depth = 2;
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
    }
}
