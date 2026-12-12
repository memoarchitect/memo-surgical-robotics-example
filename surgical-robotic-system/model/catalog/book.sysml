package memo_surgical_robot_book {
    private import memo::*;
    private import memo_surgical_robot::*;

    // The book: an architecture description of the surgical robot. Each
    // viewpoint is a chapter (in explorerOrder) and each view that conforms to
    // it is a section (in the order written here). A view's selection query
    // says what the section covers; its presentation kind says how it is drawn.
    part architectureDescription : MemoViewpointCategory {
        @MemoIdentity { :>> providedId = "SRS-VPC-001"; :>> label = "Architecture description"; }
        attribute :>> idPrefix = "SRS-VP";
        attribute :>> order = 1;
    }


    viewpoint systemContextViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "SRS-VP-CTX"; :>> label = "System context"; :>> shortDescription = "What the system is, who uses it, where, and what lies outside its boundary."; }
        doc /* The surgical robot sits in the operating room between the surgeon at the console and the OR team at the bedside. This chapter draws its boundary and names the people and places around it. */
        attribute :>> purpose = "What the system is, who uses it, where, and what lies outside its boundary.";
        attribute :>> group = "architectureDescription";
        attribute :>> explorerOrder = 1;
    }
    view systemBoundaryView : MemoDiagramView {
        @MemoIdentity { :>> providedId = "SRS-VW-CTX-01"; :>> label = "System boundary"; :>> shortDescription = "Who and what is outside the boundary, and what is inside it."; }
        attribute :>> viewKind = DiagramViewKind::general;
        attribute :>> presentationKind = (PresentationKind::blockDiagram);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("User", "UseContext", "OperationalEntity");
        }
        ref :>> viewpointDefinition = systemContextViewpoint;
    }
    view intendedUseView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-CTX-02"; :>> label = "Intended use"; :>> shortDescription = "What the device is for, for whom, and where."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("IntendedUse");
        }
        ref :>> viewpointDefinition = systemContextViewpoint;
    }
    view usersView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-CTX-03"; :>> label = "Users"; :>> shortDescription = "The people who use it."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("User");
        }
        ref :>> viewpointDefinition = systemContextViewpoint;
    }
    view useEnvironmentView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-CTX-04"; :>> label = "Use environment"; :>> shortDescription = "Where it is used and the conditions it must work in."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("UseContext");
        }
        ref :>> viewpointDefinition = systemContextViewpoint;
    }

    viewpoint clinicalUseCasesViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "SRS-VP-UC"; :>> label = "Clinical use cases"; :>> shortDescription = "What people set out to do with it, and how a procedure runs step by step."; }
        doc /* A procedure is told as a use case and a workflow: the normal course from docking to undocking, and what happens when an arm faults. */
        attribute :>> purpose = "What people set out to do with it, and how a procedure runs step by step.";
        attribute :>> group = "architectureDescription";
        attribute :>> explorerOrder = 2;
    }
    view useCasesView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-UC-01"; :>> label = "Use cases"; :>> shortDescription = "What people set out to do with it."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("OperationalUseCase");
        }
        ref :>> viewpointDefinition = clinicalUseCasesViewpoint;
    }
    view workflowView : MemoDiagramView {
        @MemoIdentity { :>> providedId = "SRS-VW-UC-02"; :>> label = "Surgical procedure"; :>> shortDescription = "The procedure, scenario by scenario, step by step."; }
        attribute :>> viewKind = DiagramViewKind::actionflow;
        attribute :>> presentationKind = (PresentationKind::activityDiagram);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("OperationalWorkflow");
        }
        ref :>> viewpointDefinition = clinicalUseCasesViewpoint;
    }

    viewpoint requirementsViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "SRS-VP-REQ"; :>> label = "Requirements"; :>> shortDescription = "Needs, and the requirements that come from them."; }
        doc /* Requirements come from the surgeon’s needs and from the hazard analysis. Each names the part that meets it. */
        attribute :>> purpose = "Needs, and the requirements that come from them.";
        attribute :>> group = "architectureDescription";
        attribute :>> explorerOrder = 3;
    }
    view needsView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-REQ-01"; :>> label = "Needs"; :>> shortDescription = "What users need, in their words."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("Need");
        }
        ref :>> viewpointDefinition = requirementsViewpoint;
    }
    view systemRequirementsView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-REQ-02"; :>> label = "System requirements"; :>> shortDescription = "What the system shall do."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("Requirement");
        }
        ref :>> viewpointDefinition = requirementsViewpoint;
    }

    viewpoint functionalViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "SRS-VP-FUN"; :>> label = "Functional view"; :>> shortDescription = "The functions it performs and the order they run in."; }
        doc /* Teleoperation is one function broken into steps: read the hands, scale and filter, drive the joints, check them independently, hold on a mismatch. */
        attribute :>> purpose = "The functions it performs and the order they run in.";
        attribute :>> group = "architectureDescription";
        attribute :>> explorerOrder = 4;
    }
    view functionsView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-FUN-01"; :>> label = "Functions"; :>> shortDescription = "What the system does, and which part does it."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("SystemFunction");
        }
        ref :>> viewpointDefinition = functionalViewpoint;
    }
    view functionalFlowsView : MemoDiagramView {
        @MemoIdentity { :>> providedId = "SRS-VW-FUN-02"; :>> label = "Functional flows"; :>> shortDescription = "The order the functions run in."; }
        attribute :>> viewKind = DiagramViewKind::actionflow;
        attribute :>> presentationKind = (PresentationKind::activityDiagram);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("FunctionalFlow");
        }
        ref :>> viewpointDefinition = functionalViewpoint;
    }

    viewpoint logicalViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "SRS-VP-LOG"; :>> label = "Logical architecture"; :>> shortDescription = "Its subsystems, their components, and the interfaces between them."; }
        doc /* The system is five subsystems: the console the surgeon sits at, the patient cart that holds the arms, the vision tower, the control computers, and the cabling and power that join them. */
        attribute :>> purpose = "Its subsystems, their components, and the interfaces between them.";
        attribute :>> group = "architectureDescription";
        attribute :>> explorerOrder = 5;
    }
    view decompositionView : MemoDiagramView {
        @MemoIdentity { :>> providedId = "SRS-VW-LOG-01"; :>> label = "Subsystems and components"; :>> shortDescription = "Each subsystem and the components it is made of."; }
        attribute :>> viewKind = DiagramViewKind::general;
        attribute :>> presentationKind = (PresentationKind::blockDiagram);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("System", "Subsystem", "LogicalComponent");
        }
        ref :>> viewpointDefinition = logicalViewpoint;
    }
    view interconnectionView : MemoDiagramView {
        @MemoIdentity { :>> providedId = "SRS-VW-LOG-02"; :>> label = "Interfaces"; :>> shortDescription = "What connects to what, read from sender to receiver."; }
        attribute :>> viewKind = DiagramViewKind::interconnection;
        attribute :>> presentationKind = (PresentationKind::internalDiagram);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("LogicalComponent");
        }
        ref :>> viewpointDefinition = logicalViewpoint;
    }

    viewpoint softwareViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "SRS-VP-SW"; :>> label = "Software architecture"; :>> shortDescription = "The software items and what each is responsible for."; }
        doc /* The software runs motion control, an independent safety monitor, the exchange interlock, the image pipeline and the event log. */
        attribute :>> purpose = "The software items and what each is responsible for.";
        attribute :>> group = "architectureDescription";
        attribute :>> explorerOrder = 6;
    }
    view softwareItemsView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-SW-01"; :>> label = "Software items"; :>> shortDescription = "The software system and its components."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("SoftwareSystem", "SoftwareComponent", "SoftwareModule", "SOUPSoftwareModule");
        }
        ref :>> viewpointDefinition = softwareViewpoint;
    }

    viewpoint hardwareViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "SRS-VP-HW"; :>> label = "Hardware architecture"; :>> shortDescription = "The assemblies, sensors, actuators and electronics that are built."; }
        doc /* The hardware is the console’s viewer and controls, the arm drives and brakes, the endoscope, the monitor, and an isolated power supply with a battery bridge. */
        attribute :>> purpose = "The assemblies, sensors, actuators and electronics that are built.";
        attribute :>> group = "architectureDescription";
        attribute :>> explorerOrder = 7;
    }
    view hardwareItemsView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-HW-01"; :>> label = "Hardware items"; :>> shortDescription = "The physical assembly and its parts."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("PhysicalAssembly", "Sensor", "Actuator", "ElectronicComponent", "MechanicalPart", "OperatorInterfaceElement");
        }
        ref :>> viewpointDefinition = hardwareViewpoint;
    }

    viewpoint riskViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "SRS-VP-RISK"; :>> label = "Risk management"; :>> shortDescription = "Hazards, what causes them, and how the design reduces them."; }
        doc /* Each hazard is traced from its cause to the harm it can do, and to the controls that reduce it and the tests that check them. */
        attribute :>> purpose = "Hazards, what causes them, and how the design reduces them.";
        attribute :>> group = "architectureDescription";
        attribute :>> explorerOrder = 8;
    }
    view hazardsView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-RISK-01"; :>> label = "Hazards"; :>> shortDescription = "From cause, to hazard, to harm, to the controls and their checks."; }
        attribute :>> presentationKind = (PresentationKind::riskTable);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("Hazard");
        }
        ref :>> viewpointDefinition = riskViewpoint;
    }
    view riskControlsView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-RISK-02"; :>> label = "Risk controls"; :>> shortDescription = "The design measures that reduce the hazards."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("RiskControlMeasure");
        }
        ref :>> viewpointDefinition = riskViewpoint;
    }

    viewpoint cybersecurityViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "SRS-VP-CYB"; :>> label = "Cybersecurity"; :>> shortDescription = "Assets, trust boundaries, threats and the protections against them."; }
        doc /* The asset that matters most is the stream of motion commands: no command may come from the hospital network. */
        attribute :>> purpose = "Assets, trust boundaries, threats and the protections against them.";
        attribute :>> group = "architectureDescription";
        attribute :>> explorerOrder = 9;
    }
    view assetsView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-CYB-01"; :>> label = "Assets and trust boundaries"; :>> shortDescription = "What must be protected, and where trust ends."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("CybersecurityAsset", "TrustBoundary");
        }
        ref :>> viewpointDefinition = cybersecurityViewpoint;
    }
    view threatsView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-CYB-02"; :>> label = "Threats and protections"; :>> shortDescription = "What could attack it and what stops it."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("Threat", "CyberMitigation");
        }
        ref :>> viewpointDefinition = cybersecurityViewpoint;
    }
    view securityRequirementsView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-CYB-03"; :>> label = "Security requirements"; :>> shortDescription = "The requirements the threats lead to."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("SecurityRequirement");
        }
        ref :>> viewpointDefinition = cybersecurityViewpoint;
    }

    viewpoint verificationViewpoint : MemoViewpoint {
        @MemoIdentity { :>> providedId = "SRS-VP-VV"; :>> label = "Verification & validation"; :>> shortDescription = "The checks, and which requirements and controls they cover."; }
        doc /* Every requirement and risk control is meant to have a test. This chapter shows which do. */
        attribute :>> purpose = "The checks, and which requirements and controls they cover.";
        attribute :>> group = "architectureDescription";
        attribute :>> explorerOrder = 10;
    }
    view coverageView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-VV-01"; :>> label = "Coverage"; :>> shortDescription = "Which requirements have a check, and which do not yet."; }
        attribute :>> presentationKind = (PresentationKind::traceMatrix);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("Requirement", "SecurityRequirement");
        }
        ref :>> viewpointDefinition = verificationViewpoint;
    }
    view verificationCasesView : MemoView {
        @MemoIdentity { :>> providedId = "SRS-VW-VV-02"; :>> label = "Verification cases"; :>> shortDescription = "Each test, what it checks and how it passes."; }
        attribute :>> presentationKind = (PresentationKind::narrativeSection);
        attribute :>> autoPopulate = true;
        part :>> selectionQuery {
            attribute :>> includeElementKinds = ("VerificationCase");
        }
        ref :>> viewpointDefinition = verificationViewpoint;
    }
}
