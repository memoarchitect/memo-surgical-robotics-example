# MEMO surgical robotics example

An illustrative surgical robotic system modelled with
[MEMO](https://github.com/memoarchitect/memo), plus a prototype of a
read-only **companion viewer** that presents a MEMO model to people who
need to understand it without editing it.

> The system described here is made up for demonstration. It does not
> describe a real device.

## Contents

| Path | What it is |
|---|---|
| `memo.package.yaml` | MEMO package manifest (OpenSysML compiler) |
| `model/catalog/system.sysml` | Logical architecture: console, patient cart, vision, compute and software, integration, with their parts, ports and exchanges |
| `model/catalog/views.sysml` | Interconnection (IBD) view |
| `model/methodology/project.sysml` | Methodology binding |
| `companion/index.html` | Companion viewer prototype (single file, open it in a browser) |

## Check the model

With the `memo` CLI from [`@memoarchitect/tools`](https://www.npmjs.com/package/@memoarchitect/tools):

```bash
memo compile .
memo validate .
```

The model compiles as valid SysML. `memo validate` currently reports
warnings that mark the next modelling steps: place the surgeon and patient in
context, and add the physical and software parts that realize each logical
component.

Open it in [meMO Architect](https://github.com/memoarchitect/memo-architect)
with `memo-architect dev` from this folder.

## Companion viewer

`companion/index.html` is a cognitively simple, read-only view of the model:

- one level at a time (System → Subsystems → Components), with breadcrumbs;
- the same plain-language layout on every element page: what it does, what it
  is made of, its risks, how we know it works, what it connects to;
- viewpoints that each answer one question: clinical workflow, functions,
  architecture, safety and risk, verification;
- search and a keyword-based Ask (no AI).

The prototype currently embeds its own sample data. The next step is to read
it from this model.

## Next steps

- Import the robot-arm models (hazards, risk controls, requirements,
  verification) into `model/`.
- Generate the companion's data from the compiled model instead of the
  embedded sample.

## Licence

MIT, see `LICENSE`.
