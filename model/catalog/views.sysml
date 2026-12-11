package memo_surgical_robot_views {
    private import memo_surgical_robot::*;
    private import memo_viewpoints_definitions::*;
    private import memo_core_enumerations::*;
    private import memo_core_common::*;

    view systemInterconnection : MemoDiagramView {
        @MemoIdentity { :>> label = "Surgical robot interconnection"; }
        expose memo_surgical_robot::*;
        attribute depth = 3;
        attribute :>> viewKind = DiagramViewKind::interconnection;
        attribute :>> diagramType = "ibd";
    }
}
