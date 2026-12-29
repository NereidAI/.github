# Architecture — How NereidAI Fits Together

Detailed architecture reference for the [NereidAI organization profile](../README.md). The
profile's *How It Fits Together* section stays a short summary and links here; this page owns
the full diagram and its explanations, so they have a stable URL for discussions and proposals.

## Full Architecture Diagram

```
                                  Industry applications · domain solutions — commercial · separately licensed
┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄
┌──────────────────────┐    ┌──────────────────────┐    ┌──────────────────────┐
│ NereidFactory        │    │ NereidSentinel       │    │ NereidMedical        │
│ smart manufacturing  │    │ video & image        │    │ medical insights     │
│                      │    │ analytics            │    │                      │
└──────────────────────┘    └──────────────────────┘    └──────────────────────┘
           │                           │                           │
                                consume platform via portal · SSO · gateway
           └───────────────────────────┴───────────────────────────┘

                            Operator clients — commercial · separately licensed
┌──────────────────────┐
│ NereidMobile         │
│ app · WeChat         │
│ Mini Program         │
└──────────────────────┘
           │ consume platform via portal · SSO · gateway
           ▼
                                   Private platform · cloud / central DC
════════════════════════════════════════════════════════════════════════════════════════════════════════════
                                 Open source · Apache-2.0 community edition
┌──────────────────────┐    ┌──────────────────────┐
│ NereidIdentity       │◀──▶│ NereidSphere         │
│ SSO · auth · RBAC    │    │ portal · gateway     │
│                      │    │ glue                 │
└──────────────────────┘    └──────────────────────┘
           │                           │
           ├───────────────────────────┼───────────────────────────┼───────────────────────────┬
           │                           │                           │                           │
┌──────────────────────┐    ┌──────────────────────┐    ┌──────────────────────┐    ┌──────────────────────┐
│ NereidForge          │    │ NereidHorizon        │    │ NereidLink           │    │ NereidPilot          │
│ model factory        │    │ edge distribution    │    │ device access        │    │ what to do           │
│ train · optimize     │    │ policy rollout       │    │ rules · alerts       │    │ cloud LLM            │
│ evaluate · store     │    │ delivery             │    │ dashboards           │    │ Sage-gated Plan      │
│                      │    │                      │    │                      │    │ dispatch             │
└──────────────────────┘    └──────────────────────┘    └──────────┬───────────┘    └──────────────────────┘
  Forge ── models ──▶ Horizon                                      │  Link ◀── Sage-gated Plans ── Pilot
  Forge ◀── data · feedback loop ── Link                           │
  Horizon ── OTA ──▶ NereidEdge + apps / models                    │
┈┈┈┈┈┈ WAN · intermittent links ┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┼┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈┈
        telemetry: secure mTLS · store-and-forward                 ▼
  SSO · portal · mgmt over WAN                                     │
  Site / field · local LAN (low latency)                           │
                                                                   │
┌──────────────────────┐    ┌──────────────────────┐    ┌──────────┬───────────┐
│ NereidFleet          │    │ NereidRobot          │    │ NereidEdge           │
│ task scheduling      │───▶│ AMR · legged         │    │ zero-touch · mTLS    │
│ traffic control      │◀───│ built-in robot DS    │    │ store-and-forward    │
│ dashboard · teleop   │    │                      │    │ local autonomy       │
└──────────────────────┘    └──────────┬───────────┘    └─┬─────────────────┬──┘
  LAN loop: commands ▶ / state ◀       │ data             │                 │
                                       └─────▶┐           │                 │ models ↓ · events ↑
                                              │           │                 └─────────────────────┐
                                              │           │ relay ↓ to EdgeX                      │
                                              │           │                                       │
              ┌──────────────────────┐    ╭╌╌╌┬╌╌╌╌╌╌╌╌╌╌╌┬╌╌╌╌╌╌╮    ┌──────────────────────┐    │
              │ NereidSage           │    ┆ EdgeX Core +         ┆    │ NereidAgent          │    │
              │ edge JDM gate        │    ┆ Device Services      ┆    │ EdgeX App Service    │    │
              │ versioned ·          │◀──▶┆ onvif · mqtt         ┆◀──▶│ MCP · local          │    │
              │ auditable            │    ┆ modbus · rest        ┆    │ predictors           │    │
              │                      │    ┆ opc-ua               ┆    │                      │    │
              └──────────────────────┘    ╰╌╌╌╌╌╌╌╌╌╌╌┬╌╌╌╌╌┬╌╌╌╌╯    └──────────────────────┘    │
                                                      │     │                                     │
                                                      │     └─◀───────────────────┐               │
        structured events (async) → EdgeX bus         │                           │               │
                                                      │                           │               │
                                                      │               ┌───────────┬──────────┐    │
                                                      │               │ NereidInference      │    │
                                                      │               │ streaming frames     │    │
                                                      │               │ RTSP / MJPEG         │◀───┘
                                                      │               │ small LLMs           │
                                                      │               │ (<1B parameters)     │
                                                      │               └───────────┬──────────┘
                                                      │                           │
                                                      │                           │
                                             data ↑   │                           │ frames ↑
                                                      ▲                           ▲
                                          ╭╌╌╌╌╌╌╌╌╌╌╌┬╌╌╌╌╌╌╌╌╌╌╮    ╭╌╌╌╌╌╌╌╌╌╌╌┬╌╌╌╌╌╌╌╌╌╌╮
                                          ┆ PLC · meters · RFID  ┆    ┆ sensors · cameras    ┆
                                          ┆ field devices        ┆    ┆ field gateways       ┆
                                          ┆                      ┆    ┆                      ┆
                                          ╰╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╯    ╰╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╯
──▶ data / artifacts / telemetry · feedback loop; vertical arrows show models ↓ and events ↑
NereidEdge ── command_task / forwarder downlink relay ──▶ EdgeX core / message bus
NereidAgent ◀──▶ EdgeX core / message bus as an EdgeX App Service; Sage ↔ EdgeX uses the bus too
◀──▶ request / state / bus exchange; ▼▲ real-time low-latency LAN link (commands / state)
┈▶ WAN path: SSO · portal · management plane, telemetry mTLS, store-and-forward, and OTA
 ◀ NereidMobile (operator client — commercial; app · WeChat Mini Program): telemetry · charts · alerts via NereidLink
▼ NereidEdge itself, apps and models distributed by NereidHorizon (OTA)
◆ NereidInference: streaming media and small LLMs (<1B; 0.5B / 0.6B / 0.8B / 1B class); decoded EdgeX events
◀── async structured events: NereidInference publishes decoded results back to EdgeX core / message bus
◆ agent layer: NereidPilot plans in cloud; Sage-verified Plans ride the cloud bus to NereidLink;
  NereidSage is the edge JDM gate directly beside EdgeX core, with NereidAgent the adjacent EdgeX
  App Service (EdgeX↔Sage↔Agent bus arrows). The double Sage gate (pre-dispatch + edge write
  re-eval) follows the contract — sequence below.
╭╌╌╮ dashed box = external: upstream EdgeX core & device services, physical devices
```

Each product owns its domain end to end — its own UI, APIs, and release cycle. The suite layer is
deliberately thin: NereidSphere provides the common portal, API gateway, and cross-product event
glue, while NereidIdentity owns authentication and access control. Neither duplicates a product's
features, and both are optional for single-product deployments.

NereidMobile is the operator's thin client, drawn as a standalone commercial node: a mobile app
and WeChat Mini Program that authenticates through NereidIdentity, reads device telemetry and
dashboards from NereidLink, and delivers alerts — without running any domain logic of its own.
It is separately licensed and not part of the open-source community edition (owner decision,
2026-12-29); the repository remains in design phase and is not a release module of the suite.

NereidInference is the edge inference runtime: an EdgeX device service on each field gateway,
it acquires camera frames (RTSP / ONVIF / JPEG), calls standards-based model servers
(OpenVINO Model Server, Triton, vLLM, MindIE) over KServe gRPC v2 or OpenAI-compatible HTTP,
decodes the raw tensors according to vendor-neutral model package descriptors, and publishes
structured events back onto the EdgeX message bus. It contains no vendor SDK and no business
logic — model packages are built by NereidForge and delivered by NereidHorizon.

NereidRobot runs a built-in EdgeX device service (the robot DS in its box). Commands and state
stay on the real-time low-latency LAN loop with NereidFleet, while robot data is published
directly into the EdgeX core through its own top entry — a separate path from NereidEdge's
southbound connection, not a hop through NereidEdge.

## The Agent Layer — Pilot, Agent, Sage

Above the data plane sits a three-layer agent stack, split by responsibility:

- **NereidPilot** (cloud) decides *what to do*. It turns intents from business applications
  into Plans, selects models from a cloud predictor list, and dispatches approved Plans
  through NereidLink northbound (`command_task` / forwarders) — never a direct EdgeX call.
  Pilot owns the shared execution contract.
- **NereidAgent** (edge) decides *how to do it*. An EdgeX App Service executing approved
  Plans through the four Device Connect meta-tools, using **local predictors only** — no
  cloud model access, no re-planning; standard steps run deterministically and the local
  model only fills parameters or handles ambiguity.
- **NereidSage** decides *whether it may be done*. An EdgeX App Service embedding the Zen
  decision engine (JDM) for deterministic, versioned, auditable rule evaluation. Every Plan
  passes Sage before dispatch, and edge execution re-evaluates locally before every write.
  Emergency stop and safety interlocks stay deterministic, outside the LLM.

The end-to-end Plan flow, from intent to audited device write, follows the shared
execution contract:

```

  Business apps · NereidHorizon · NereidFleet
  │ intents
  ▼
 ┌───────────────────────────────────┐       ┌─────────────────────────┐
 │            NereidPilot            │──────▶│     cloud predictors    │
 │   what to do · owns the contract  │       │  OpenAI-compatible LLM  │
 └─────────────────┴─────────────────┘       └─────────────────────────┘
                   │ Plan envelope · sage_evaluation pinned
                   ▼
 ┌───────────────────────────────────┐
 │   NereidSage — pre-dispatch gate  │
 │ JDM rules · versioned · auditable │
 └─────────────────┴─────────────────┘
                   │ allow / confirmed only
                   ▼
 ┌───────────────────────────────────┐
 │  NereidLink — northbound dispatch │
 │     command_task / forwarders     │
 └─────────────────┴─────────────────┘
 ══════════════════╪═══════════════════ WAN · intermittent links
                   ▼
 ┌───────────────────────────────────┐       ┌─────────────────────────┐
 │            NereidAgent            │──────▶│  local predictors only  │
 │   EdgeX App Service · MCP client  │       │  Inference · vLLM etc.  │
 │   how to do it · four meta-tools  │       └─────────────────────────┘
 └─────────────────┴─────────────────┘
                   │ meta-tools: describe_fleet · list_devices
                   │ get_device_functions · invoke_device
        ┌──────────┬──────────┐
        │      NereidSage     │
        │  edge · JDM re-eval │
        └──────────┴──────────┘
                   │ allow + confirmation token (writes)
                   ▼
 ┌───────────────────────────────────────────────────────────────┐
 │  EdgeX · Device Connect · devices · NereidRobot / NereidFleet │
 └───────────────────────────────────────────────────────────────┘

  audit parity: plan_id · sage decision_id+version · device_id · token · result · timestamp
  NereidHorizon traces the full chain by plan_id
```

Pilot, Agent and Sage are peer products with their own repositories, images and release
tags; they share only the versioned contract, not code.
In the Full Architecture Diagram, NereidPilot sits with the other cloud products and joins
the cloud bus to NereidLink; NereidSage is shown as the edge JDM gate directly beside the
EdgeX core box, alongside NereidAgent. Pre-dispatch evaluation plus edge write re-evaluation
are the contract's double Sage gate; the end-to-end Plan sequence is diagrammed below.
