package memo_surgical_robot_views {
    private import memo::*;
    private import memo_surgical_robot::*;
    private import memo_surgical_robot_book::*;

    view systemInterconnection : MemoInternalBlockView {
        @MemoIdentity { :>> providedId = "SRS-VW-001"; :>> label = "Surgical robot interconnection"; :>> shortDescription = "Logical interfaces and the hardware transfer across the system."; }
        expose SurgicalRobotSystem::**;
        expose surgicalHardware;
        expose surgicalHardware::**;
        attribute :>> autoPopulate = false;
        part :>> selectionQuery {
            attribute :>> includeRelationshipKinds = ("Composes", "Interface", "Flow", "IndependentOf");
        }
        ref :>> viewpointDefinition = logicalViewpoint;
    }
}
