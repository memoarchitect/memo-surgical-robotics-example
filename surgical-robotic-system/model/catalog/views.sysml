package memo_surgical_robot_views {
    private import memo::*;
    private import memo_surgical_robot::*;
    private import memo_viewpoints_logical_logical_viewpoint::*;

    view systemInterconnection : MemoDiagramView {
        @MemoIdentity { :>> providedId = "SRS-VW-001"; :>> label = "Surgical robot interconnection"; }
        expose memo_surgical_robot::*;
        attribute depth = 4;
        attribute :>> viewKind = DiagramViewKind::interconnection;
        attribute :>> diagramType = "ibd";
        ref :>> viewpointDefinition = logicalArchitectureViewpoint;
    }
}
