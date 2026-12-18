# MEMO robotics examples

Full, end-to-end robotics models built with
[MEMO](https://github.com/memoarchitect/memo), plus a prototype of a
read-only companion viewer.

The focused examples that each explain one MEMO concept stay in the
[memo repository](https://github.com/memoarchitect/memo/tree/main/examples).
For robotics those are `surgical-robot` (redundant and monitor channels, an
interlock, a mechanical-force flow, a haptic operator interface) and
`ros-mobile-robot` (the ROS middleware extension). This repository holds the
complete models.

> Every system here is fictional. None describes a real device.

## Models

| Folder | What it is | Status |
|---|---|---|
| [`surgical-robotic-system/`](surgical-robotic-system) | A surgical robot: console, patient cart with arms and instruments, vision tower, control software and integration. Logical architecture, the hardware and software that realize it, the safety patterns of memo's `surgical-robot` example applied in place, plus intended use, the operating-room context, the clinical workflow, a teleoperation function chain, three hazard chains with their controls, a small threat model, requirements and verification cases, and the viewpoints and views that make up its book (illustrative, no real device) | `memo validate`: 0 errors; 5 warnings that the planned tests have no recorded results yet; every element complete |
| [`robot-cell-family/`](robot-cell-family) | A product family: a robot cell as a system of systems (navigation, manipulation, perception), its interface control documents, a functional chain, clinical use cases, and the robotic arm modelled down to realization. Carries its `robot-platform` dependency in `memo_packages/` | Run `npm test` with the matching tools to check the four workspace roots and use-case scope |
| [`viewer/`](viewer) | A read-only viewer that works with any MEMO model. Open `viewer/index.html` in a browser | Everything shown comes from the exported models |
| [`companion/`](companion) | A cognitively simple, read-only viewer prototype for the surgical model. Open `companion/index.html` in a browser | Structure generated from the model; risks, checks and workflow are sample data |

## Read in Architect

Open one model folder at a time in a Books-enabled build of Architect. Use the matching tools and ontology from the architectural hierarchy branch for the robot cell. The older package pins predate the separate SOUP release record and workspace support for view definitions.

- In **surgical-robotic-system**, choose **Books → Surgical Robot Architecture** for context, use cases, allocation and implementation. Use **All books → Surgical Robot Assurance** for requirements, risks, cybersecurity and verification.
- In **robot-cell-family**, choose **Books → Robot Cell → Robot Cell Architecture** to see the three constituents. Return to **All systems** and select the manipulator, navigation or perception system to read its own book. Each shelf links to its own structural view.

The shared book files under each project's `dashboards/` select the views to include. The separate static viewer described below builds its own navigation from the model.

## Check a model

With the `memo` CLI from
[`@memoarchitect/tools`](https://www.npmjs.com/package/@memoarchitect/tools),
from the model's folder:

```bash
cd surgical-robotic-system
memo validate .
```

Open a model in [MEMO Architect](https://github.com/memoarchitect/memo-architect)
with `memo-architect dev` from its folder.

## Run the repository tests

From the repository root, run `npm install` and then `npm test`. The examples pin
MEMO Tools and Architect to 0.27.0. For Books, use a build that includes the
Books reader and keep each model's `dashboards/` folder beside `model/`.

Local tests use `MEMO_TEST_COMPILER`, then `MEMO_TOOLCHAIN_COMPILER`, then the
recommended compiler. To match CI, point `MEMO_SYSML_TOOLKIT_WASM` at the
extracted SysML Toolkit 0.13.1 WASM package and run

```bash
MEMO_TEST_COMPILER=sysml-toolkit MEMO_TOOLCHAIN_COMPILER=sysml-toolkit npm test
```

## Model viewer

`viewer/index.html` is the Medical Device Companion: a read-only viewer for
any MEMO model. It knows nothing about robots: it shows exported models in
plain words. The viewer is part of MEMO Architect: `memo-architect view`
opens any project in it, and `viewer/` here is that viewer written out, with
this repository's models, by `memo-architect view --output viewer`.

- **System overview**: the device's picture with callouts on its main parts
  (or a generated diagram of the system and its subsystems), an at-a-glance
  panel (purpose, users, key parts, intended use, classification), a
  System → Subsystems → Components stepper and the book's chapters.
- **The book**, laid out like an MkDocs site: a nested menu where each
  viewpoint is a chapter that folds open to its pages.
  **The model defines the book.** Every `MemoViewpoint` the project gives an
  `explorerOrder` is a chapter, in that order: its label is the title, its
  `purpose` the subtitle and its `doc` the introduction. Under the subtitle
  the chapter says who it is written for and the concerns it answers: the
  viewpoint's `memoStakeholders` and `framedConcerns`, as ISO/IEC/IEEE 42010
  frames a viewpoint, each concern with its own text. Every view that
  conforms to it (`viewpointDefinition`) is a section, in the order written,
  covering what its `selectionQuery` selects. The view's `presentationKind`
  says how it is drawn: `blockDiagram` over only users and use contexts draws the
  context diagram, `internalDiagram`/`interconnection` an interface table,
  `traceMatrix` verification coverage, `riskTable` hazard chains, and
  `activityDiagram` numbered steps; anything else is written out as prose.
  See [`surgical-robotic-system/model/catalog/book.sysml`](surgical-robotic-system/model/catalog/book.sysml):
  the system's own concerns (the surgeon stays in control, no unintended
  motion, never move without a live view, motion commands only from the
  console, declared interfaces, the design is built as described, every
  requirement traced, intended use stated), and viewpoints, each written for
  the engineers who hold those concerns, that frame them. Most chapters open
  or close on a diagram: use cases, requirement traceability, function
  allocation and realization, software and hardware structure, hazard
  chains, independent monitoring, the threat model and verification
  traceability. The appendix lists any element no view selects.
  A model that orders no viewpoints of its own gets the built-in book,
  ordered like a system architecture description — 1 System context (boundary diagram,
  intended use, users, use environment, external entities), 2 Clinical use
  cases (use cases, workflows step by step, use errors), 3 Requirements,
  4 Functional view, 5 Logical architecture (subsystems, interfaces,
  independence), 6 Software architecture (software items, SOUP, deployment),
  7 Hardware architecture (assemblies, physical interfaces, computing
  hardware), 8 Risk management, 9 Cybersecurity, 10 Verification &
  validation, 11 Regulatory & records. Software and hardware are told apart
  by element kind, and each element is written out in the first chapter
  that claims it, so every element of the model has one place in the book.
  Each page is written out from the model: prose built from each element's
  text, parts and relationships ("It is met by …. It is checked by ….
  It comes from …."), hazard chains told from cause to harm with their
  controls and checks, workflows as numbered steps, tables for interfaces
  and coverage, and notes where a check or control is missing. Every page
  has an "On this page" list and Previous/Next links. A chapter or page
  appears only when the model has content for it, and whatever a chapter
  does not feature is still written out in it, grouped by kind.
- **Diagrams**: every view that MEMO Architect draws on a canvas (general,
  interconnection, action flow, state transition, sequence; not browser, grid
  or geometry views) is drawn on its page as a figure, with the view's
  description as the caption and its `doc` underneath. When the view saves a
  layout (`@MemoLayout*` in its body), the figure is drawn from that layout,
  read with memo-tools' `loadViewLayouts`: its boxes, nesting, ports,
  sequence lifelines and saved connector routes; a connector the layout does
  not route is drawn box to box. When it saves none, the export arranges the
  boxes in layers along the connectors and the caption says the arrangement
  is the viewer's, not the model's. A view whose `includeRelationshipKinds`
  names connectors other than `Composes` is a trace: it is drawn flat, without
  nesting, and only what those connectors touch is drawn; the caption names
  the selected elements that have no such connector, the untraced remainder
  (a performed step that subsets a drawn function is that function, not a
  gap). A drawing's page lists the elements another page already writes
  out, and writes out only the rest. Boxes open the element they show.
  **Maximize** (or a click on the drawing) opens it over the whole window,
  like the model's canvas: drag to pan, scroll or +/− to zoom, Fit and 1:1,
  Esc to close. In the model-defined book a figure
  sits on its view's own page; in the built-in book it goes to the chapter its
  viewpoint names, on the page that describes most of what it shows. A
  context view without a saved layout keeps the viewer's boundary diagram.
- **Elements**: each element's page links to the place in the book that describes it.
- **Ask** and search (press `/`): keyword matching over the model, no AI.

To give a model a picture, put `picture.svg` (or .png, .jpg, .webp) in its
folder, and `picture.json` to place callouts on it. See
`surgical-robotic-system/picture.json`.

Both models in this repository are already exported. To export again, or to
add another model (this needs an Architect with the `view` command: a release
after 0.26.2, or a locally built Architect on your PATH):

```bash
npm run viewer:export
```

```bash
npx memo-architect view --output viewer path/to/another-model
```

The second command adds the model to the viewer's model list. To read one
project without writing anything here, run `npx memo-architect view` in it. The page can
also open an exported file with the folder button, without changing
`viewer/models/`. The export format is `memo-viewer/1`: elements, their
relationships, viewpoints and views, with ports folded into their owners.
A canvas view also carries `diagram`: absolute boxes,
ports and routed connectors, and `authored`, which says whether the layout
came from the model.

## Companion viewer

`companion/index.html` presents the surgical model to people who need to
understand it, not edit it:

- one level at a time (System → Subsystems → Components), with breadcrumbs;
- the same plain-language layout on every element page: what it does, what it
  is made of, its risks, how we know it works, what it connects to;
- viewpoints that each answer one question: clinical workflow, functions,
  architecture, safety and risk, verification;
- search and a keyword-based Ask (no AI).

Its structure comes from the model: `companion/model-data.js` holds the
system, subsystems and components with their responsibilities and IDs, the
interfaces between them and what realizes each one. Regenerate it after
changing the model:

```bash
npm install
npm run companion:data
```

The page keeps its own plain-language wording for each element and falls
back to the model's responsibility where it has none. Without
`model-data.js` it shows its built-in sample. Its risks, controls, checks and
workflow are sample data until the surgical model has those layers.

## Next steps

- Record verification results as evidence for the surgical model's tests.
- Retire `companion/` in favour of `viewer/`, which now shows everything the
  prototype did, from the model.
- Fold in the robot-arm models from the sandbox once they are available.

## Licence

MIT, see `LICENSE`.
