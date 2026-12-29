# Architecture Diagrams

This page contains the NereidAI architecture diagrams as Mermaid flowcharts.
For product responsibilities, deployment posture, and detailed architecture
notes, see [Architecture — How NereidAI Fits Together](architecture.md).

1. [Full Architecture Diagram](#full-architecture-diagram)
2. [Agent Layer Plan Flow](#agent-layer-plan-flow)

## Full Architecture Diagram

A top-to-bottom view of the industry applications, operator clients, portal
and cloud product tiers, the central-to-site network, the site control loop,
the Edge runtime, and field devices. NereidEdge is the site MQTT gateway and relays northbound
downlinks into EdgeX core / the EdgeX message bus. NereidSage and NereidAgent
are EdgeX App Services on that bus, and NereidInference publishes decoded
structured events back to EdgeX.

```mermaid
flowchart TB
    subgraph IND["Industry applications · domain solutions — commercial · separately licensed"]
        direction LR
        Factory["<b>NereidFactory</b><br/>smart manufacturing"]
        Sentinel["<b>NereidSentinel</b><br/>video and image analytics"]
        Medical["<b>NereidMedical</b><br/>medical insights"]
        Factory ~~~ Sentinel ~~~ Medical
    end

    subgraph MOB["Operator clients — commercial · separately licensed"]
        Mobile["<b>NereidMobile</b><br/>app · WeChat Mini Program<br/>operator's window into Link"]
    end

    subgraph PORTAL["Private platform · cloud / central DC — open-source Apache-2.0 core — Portal tier"]
        direction LR
        Identity["<b>NereidIdentity</b><br/>SSO · auth · RBAC"]
        Sphere["<b>NereidSphere</b><br/>portal · gateway · glue"]
        Identity <--> Sphere
    end

    subgraph PROD["Cloud products"]
        direction LR
        Forge["<b>NereidForge</b><br/>model factory · train · optimize · evaluate · store"]
        Horizon["<b>NereidHorizon</b><br/>edge distribution · policy rollout · delivery"]
        Link["<b>NereidLink</b><br/>device access · rules · alerts · dashboards"]
        Pilot["<b>NereidPilot</b><br/>what to do · cloud LLM · Sage-gated Plan dispatch"]
        Forge -- "models" --> Horizon
        Pilot -- "Sage-gated Plans" --> Link
        Link -- "data · feedback loop" --> Forge
    end

    NET{{"Central ↔ site network<br/>WAN: intermittent · secure mTLS · store-and-forward<br/>or a plain LAN"}}

    subgraph CONTROL["Site control tier · real-time low-latency LAN loop"]
        direction LR
        Fleet["<b>NereidFleet</b><br/>task scheduling · traffic control · dashboard · teleop"]
        Robot["<b>NereidRobot</b><br/>AMR · legged · built-in robot DS"]
        Fleet -- "commands" --> Robot
        Robot -- "state" --> Fleet
    end

    subgraph EDGE["Site edge — NereidEdge gateway + EdgeX runtime + field devices"]
        direction TB
        Edge["<b>NereidEdge</b><br/>zero-touch · mTLS · store-and-forward · local autonomy<br/>northbound MQTT gateway · downlink relay to EdgeX core / bus"]

        subgraph RUNTIME["Edge runtime"]
            direction LR
            EdgeX["<b>EdgeX Core + Device Services</b><br/>onvif · mqtt · modbus · rest · opc-ua"]
            Sage["<b>NereidSage</b><br/>edge JDM decision gate · versioned · auditable"]
            Agent["<b>NereidAgent</b><br/>EdgeX App Service · MCP · local predictors"]
            Inference["<b>NereidInference</b><br/>streaming frames · RTSP / MJPEG<br/>small LLMs (&lt;1B; 0.5B / 0.6B / 0.8B / 1B class)<br/>decode → EdgeX bus"]
            EdgeX <--> Sage
            Sage <--> Agent
            Agent <-->|"EdgeX App Service · core / message bus"| EdgeX
            Agent ~~~ Inference
            Inference -- "structured events (async) · decoded results → EdgeX message bus / core" --> EdgeX
        end

        subgraph FIELD["Field devices — PLC below EdgeX · cameras below Inference"]
            direction LR
            PLC["<b>PLC · meters · RFID</b><br/>field devices"]
            FSp1["&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;"]
            FSp2["&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;"]
            Cameras["<b>sensors · cameras</b><br/>field gateways"]
            PLC ~~~ FSp1 ~~~ FSp2 ~~~ Cameras
        end

        Edge -- "downlink relay ──▶ EdgeX core / message bus / Agent · Edge ◀── models ↓ · events ↑ ──▶ Inference" --> RUNTIME
        RUNTIME ---|"PLC data ↑ ──▶ EdgeX · cameras frames ↑ ──▶ Inference"| FIELD
    end

    IND -- "consume platform via portal · SSO · gateway" --> PORTAL
    MOB -- "consume platform via portal · SSO · gateway" --> PORTAL
    PORTAL -- "Sphere glue: portal · API gateway · event glue; Identity SSO/RBAC for all products" --> PROD
    PROD -- "Link ↔ northbound MQTT / command_task downlinks · Horizon OTA of NereidEdge + apps / models" --> NET
    NET ~~~ CONTROL
    NET -- "WAN (mTLS · store-and-forward · intermittent) or LAN · to NereidEdge gateway" --> EDGE
    CONTROL -- "Robot data ──▶ EdgeX via its own top entry (not via NereidEdge); Fleet ↔ Robot commands / state stay on the local LAN loop" --> EDGE

    classDef external fill:#f4f4f5,stroke:#52525b,stroke-dasharray:6 4,color:#18181b
    classDef product fill:#eaf1fe,stroke:#3367d6,color:#111827
    classDef commercial fill:#fef6e7,stroke:#b45309,color:#1f2937
    classDef network fill:#eefcf6,stroke:#047857,color:#064e3b
    classDef hidden fill:transparent,stroke:transparent,color:transparent

    class EdgeX,PLC,Cameras external
    class Forge,Horizon,Link,Pilot,Identity,Sphere,Fleet,Robot,Edge,Sage,Agent,Inference product
    class Factory,Sentinel,Medical,Mobile commercial
    class NET network
    class FSp1,FSp2 hidden

    style IND fill:#fff7ed,stroke:#b45309,color:#7c2d12
    style MOB fill:#fff7ed,stroke:#b45309,color:#7c2d12
    style PORTAL fill:#f0fdfa,stroke:#0d9488,color:#134e4a
    style PROD fill:#eff6ff,stroke:#3367d6,color:#1e3a8a
    style CONTROL fill:#f5f3ff,stroke:#7c3aed,color:#3b0764
    style EDGE fill:#f0fdf4,stroke:#16a34a,color:#14532d
    style RUNTIME fill:#fef2f2,stroke:#dc2626,color:#7f1d1d
    style FIELD fill:#fefce8,stroke:#ca8a04,color:#713f12
```

## Agent Layer Plan Flow

The end-to-end Plan flow from business intents through NereidPilot,
NereidLink, NereidEdge, and the EdgeX message bus to NereidAgent. NereidSage
is the edge decision gate: the Plan evaluation is relayed to the edge Sage
service before dispatch, and device writes are re-evaluated at the edge
immediately before execution.

```mermaid
flowchart TB
    Sources["Business apps · NereidHorizon · NereidFleet"]

    subgraph CLOUD["Cloud / central DC"]
        direction TB
        Pilot["<b>NereidPilot</b><br/>what to do · owns the contract"]
        CloudLLM["cloud predictors<br/>OpenAI-compatible LLM"]
        Link["<b>NereidLink</b> — northbound dispatch<br/>command_task / forwarders"]
    end

    NET{{"Central ↔ site network<br/>WAN (intermittent · mTLS · store-and-forward)<br/>or a plain LAN"}}

    subgraph EDGEZONE["Site / edge · local site network"]
        direction TB
        Edge["<b>NereidEdge</b><br/>NereidLink MQTT gateway · store-and-forward<br/>downlink relay → EdgeX core / message bus"]
        Agent["<b>NereidAgent</b><br/>EdgeX App Service · MCP client<br/>how to do it · four meta-tools"]
        LocalPred["local predictors only<br/>Inference · vLLM etc."]
        Sage["<b>NereidSage</b> — edge JDM decision gate<br/>versioned · auditable"]
        Devices["EdgeX · Device Connect · devices<br/>NereidRobot / NereidFleet"]
    end

    Audit["audit parity: plan_id · sage decision_id + version · device_id · token · result · timestamp<br/>NereidHorizon traces the full chain by plan_id"]

    Sources -- "intents" --> Pilot
    Pilot --> CloudLLM
    Pilot -- "Plan envelope · sage_evaluation pinned" --> Link

    Link <-->|"① pre-dispatch evaluate request / verdict (relayed to edge Sage)"| NET
    Link -- "② approved Plan · command_task / forwarders" --> NET
    NET <--> Edge

    Edge -- "① evaluate via EdgeX bus" --> Sage
    Edge -- "② downlink → EdgeX bus → Agent" --> Agent

    Agent --> LocalPred
    Agent -- "meta-tools: describe_fleet · list_devices · get_device_functions · invoke_device" --> Sage

    Sage -- "③ edge re-eval · allow + confirmation token (writes)" --> Devices

    classDef product fill:#eaf1fe,stroke:#3367d6,color:#111827
    classDef external fill:#f4f4f5,stroke:#52525b,stroke-dasharray:6 4,color:#18181b
    classDef network fill:#eefcf6,stroke:#047857,color:#064e3b
    classDef note fill:#fafafa,stroke:#a1a1aa,stroke-dasharray:2 3,color:#3f3f46

    class Pilot,Link,Edge,Agent,Sage product
    class CloudLLM,LocalPred,Devices external
    class NET network
    class Audit note
```
