package memo_surgical_robot_views {
    private import memo::*;
    private import memo_surgical_robot::*;
    private import memo_surgical_robot_book::*;

    view systemInterconnection : MemoInternalBlockView {
        @MemoIdentity { :>> providedId = "SRS-VW-001"; :>> label = "Surgical robot interconnection"; :>> shortDescription = "The whole system with its users: every part, port and connection, four levels deep."; }
        expose memo_surgical_robot::*;
        attribute depth = 4;
        ref :>> viewpointDefinition = logicalViewpoint;
    }
}
