package memo_surgical_robot_views {
    private import memo::*;
    private import memo_surgical_robot::*;
    private import memo_surgical_robot_book::*;
    private import memo_surgical_robot_hardware::*;
    private import memo_surgical_robot_software::*;

    view systemInterconnection : MemoInternalBlockView {
        @MemoIdentity { :>> providedId = "SRS-VW-001"; :>> label = "Surgical robot interconnection"; :>> shortDescription = "The whole system with its users: every part, port and connection, four levels deep."; }
        expose memo_surgical_robot::*;
        expose memo_surgical_robot_hardware::*;
        expose memo_surgical_robot_software::*;
        attribute depth = 4;
        ref :>> viewpointDefinition = logicalViewpoint;
    }
}
