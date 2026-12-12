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
| [`surgical-robotic-system/`](surgical-robotic-system) | A surgical robot: console, patient cart with arms and instruments, vision tower, control software and integration. Logical architecture, the hardware and software that realize it, and the safety patterns of memo's `surgical-robot` example applied in place | `memo validate`: 0 errors, 0 warnings, 75/75 elements complete |
| [`robot-cell-family/`](robot-cell-family) | A product family: a robot cell as a system of systems (navigation, manipulation, perception), its interface control documents, a functional chain, clinical use cases, and the robotic arm modelled down to realization. Carries its `robot-platform` dependency in `memo_packages/` | Moved unchanged from memo; `memo validate`: 0 parse errors, 125/125 elements complete |
| [`companion/`](companion) | A cognitively simple, read-only viewer prototype for the surgical model. Open `companion/index.html` in a browser | Structure generated from the model; risks, checks and workflow are sample data |

## Check a model

With the `memo` CLI from
[`@memoarchitect/tools`](https://www.npmjs.com/package/@memoarchitect/tools),
from the model's folder:

```bash
cd surgical-robotic-system
memo validate .
```

Open a model in [meMO Architect](https://github.com/memoarchitect/memo-architect)
with `memo-architect dev` from its folder.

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

- Add the risk layer (hazards, hazardous situations, risk control measures),
  requirements and verification to `surgical-robotic-system/`, from the
  robot-arm models.
- Generate the companion's risks, checks and workflow from the model once
  those layers exist.

## Licence

MIT, see `LICENSE`.
