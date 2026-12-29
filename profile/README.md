## Introduction 👋

**NereidAI** is an open edge-to-cloud AIoT platform for private, air-gapped, and multi-vendor
silicon environments.

It closes the loop from edge data collection (**NereidEdge**) → multi-silicon model factory
(**NereidForge**) → large-scale offline edge distribution (**NereidHorizon**) → edge inference
(**NereidInference**) and feedback (**NereidLink**) — without mandatory cloud dependency. The
agent layer adds contract-driven cloud planning (**NereidPilot**), edge execution
(**NereidAgent**), and deterministic policy gates (**NereidSage**).

NereidAI ships as a suite of focused products; each can be adopted independently, and together
they form one unified platform. A thin suite layer ties them together without absorbing their
domain logic: the **NereidSphere** portal and API gateway, and the **NereidIdentity** single
sign-on and access-control center.

- **Private by design** — fully offline / air-gapped delivery, no mandatory call-home; built for
  sovereign, regulated, and network-isolated environments
- **Multi-silicon model factory** — one train → quantize → export → deploy → evaluate pipeline
  across NVIDIA, AMD, Intel, ARM, Ascend, SOPHGO, MetaX, Enflame, and Rockchip
- **Production proven** — core components already operate in private production deployments
  (NDA references on request)
- **Open source, commercially supported** — community support is free; enterprise LTS, SLAs,
  hardening, customization, and turnkey private delivery are offered commercially
  (see [License & Support](#license--support))

## Start Here

New to NereidAI? [**NereidOverview**](https://github.com/NereidAI/NereidOverview) is the
source-code entry point of this organization — whether you are deploying the platform for the
first time or doing secondary development, start there. It contains no product runtime code; it
gives you the workspace layout, the suite deployment runbooks, and pointers into every product's
own documentation.

| Your goal | Where NereidOverview sends you |
|---|---|
| Deploy the whole suite on k3s | Suite bootstrap and deployment runbooks |
| Deploy to an air-gapped site | Delivery standards and offline mirror tooling |
| Use a single product | That product's repository and README, including its EdgeX/model-server dependencies — no full Nereid suite deployment is required |
| Contribute code, or work with a coding agent | The engineering treaty every NereidAI repository follows |

You do not need the whole suite to use one product: clone just that product's repository and
follow its README. Repositories are opened progressively; public repositories are listed in this
organization, while commercial solutions and selected components remain private and are delivered
separately.

## Team & Open-Source Governance

NereidAI is built by open-source insiders, not outsiders replacing the open-source edge stack:

- **[EdgeX Foundry](https://www.edgexfoundry.org/ecosystem/leadership/)** — our lead has
  served on the [**Technical Steering Committee**](https://lf-edgexfoundry.atlassian.net/wiki/spaces/FA/pages/11667441/Technical+Steering+Committee+TSC)
  **since 2024**, contributing modules and features now running in production across numerous
  projects. NereidEdge is an enterprise-grade edge integration layer built *on top of* EdgeX,
  tracking upstream rather than forking it; **NereidInference**, our descriptor-driven streaming
  media inference device service (RTSP / ONVIF / JPEG frames → OpenAI-compatible small-LLM/VLM
  or KServe gRPC v2 model server → decoded EdgeX events), is being prepared for upstream
  contribution to EdgeX.
- **Open Horizon** — we authored the **Open Horizon Web UI**, now accepted into the upstream
  Open Horizon community as
  [**open-horizon/oh-web-ui-nereid**](https://github.com/open-horizon/oh-web-ui-nereid)
  (Apache-2.0); NereidHorizon is our enhancement around it.
- **Multi-vendor GPU/NPU expertise** — deep hands-on integration across NVIDIA, AMD, Intel,
  ARM, SOPHGO (算能), MetaX (登临), Enflame (灵汐), Rockchip (瑞芯微), and Ascend (华为昇腾),
  including early-silicon and vendor certification work.
- **Advocacy** — Intel Global Innovation Agent & ARM Innovation Ambassador, Huawei Geek
  Developer, and a multi-time winner of Huawei developer competitions (2022, 2024, 2025).

## Deployment & Security Posture

Security and operability are first-class concerns, not bolt-ons. The platform is designed to run
with no internet access and to keep every byte inside the customer perimeter:

| Capability | Status |
|---|---|
| Air-gapped / offline installation (full image bundles, no internet required) | Available |
| No mandatory call-home; data stays inside the customer perimeter | Available |
| mTLS service-to-service and device-to-platform links | Available |
| Unified SSO and centralized RBAC across all suite products (NereidIdentity) | Available |
| Signed release artifacts and per-release SBOM | Planned |
| Enterprise SLA on CVE response and backported fixes | Commercial contract |
| Compliance baselines (e.g. 等保 2.0) and local-OS / accelerator certifications | Per-engagement roadmap |

## Product Suite

Two thin suite services tie the family together; the domain products below do the work. Each
domain product owns its domain and can be adopted without deploying the entire Nereid suite; some
edge products require an EdgeX runtime, and **NereidPilot** is currently in the design/contract
phase. **NereidOverview**, listed first, is not a service at all: it is the documentation-only
entry point for newcomers and deployers (see [Start Here](#start-here)).

| Product | What it does |
|---|---|
| [**NereidOverview**](https://github.com/NereidAI/NereidOverview) | **Start here** — documentation-only entry point for the whole suite: workspace layout, k3s and air-gapped deployment runbooks, delivery standards, and pointers to each product's own docs. Contains no runtime code and nothing to deploy. |
| [**NereidSphere**](https://github.com/NereidAI/NereidSphere) | Thin suite layer — a single portal and a unified API gateway, plus the closed-loop event glue between products. It holds no domain logic of its own and delegates authentication to NereidIdentity. |
| [**NereidIdentity**](https://github.com/NereidAI/NereidIdentity) | Suite authentication and identity center — single sign-on across every NereidAI product, OIDC / LDAP / SAML federation, role-based access control, token issuance, and tenant-aware access governance. |
| [**NereidLink**](https://github.com/NereidAI/NereidLink) | Privatized IoT data pipeline — multi-protocol device access, unified messaging, rule engine, alerting, and real-time dashboards. One codebase, two forms: an all-in-one binary or Kubernetes microservices. |
| [**NereidForge**](https://github.com/NereidAI/NereidForge) | Model factory — dataset/annotation management, training and fine-tuning, optimization and quantization, hardware-targeted export across the silicon vendors above, evaluation, and model registry. |
| [**NereidHorizon**](https://github.com/NereidAI/NereidHorizon) | Edge distribution and deployment — distributes NereidEdge itself, plus applications and models, to large numbers of remote edge nodes: policy-driven rollout, bandwidth-aware delivery, OTA lifecycle, and autonomous reconciliation while offline. |
| [**NereidEdge**](https://github.com/NereidAI/NereidEdge) | Southbound edge integration and EdgeX relay, delivered and kept up to date by NereidHorizon — runs on field gateways, bridges EdgeX events to NereidLink with zero-touch onboarding, secure mTLS links, store-and-forward buffering, local autonomy, and OTA lifecycle over intermittent LAN/WAN links; NereidLink downlinks are relayed into EdgeX core services, the EdgeX message bus, or NereidInference. |
| [**NereidInference**](https://github.com/NereidAI/NereidInference) | Edge inference runtime — an EdgeX device service on field gateways: acquires streaming frames from RTSP/ONVIF/JPEG sources, supports vision, chat/VLM, and small-LLM workloads (`<1B` parameters; 0.5B / 0.6B / 0.8B / 1B class) through standards-based model servers (OpenVINO Model Server, Triton, vLLM, MindIE) over KServe gRPC v2 or OpenAI-compatible HTTP, decodes tensors via vendor-neutral model package descriptors, and publishes structured events to the EdgeX bus. Model packages built by NereidForge and delivered by NereidHorizon. |
| **NereidFleet** | Robot fleet management — multi-robot task scheduling, traffic coordination, a live operations dashboard, and teleoperation, from wheeled AMRs to legged robots. |
| [**NereidRobot**](https://github.com/NereidAI/NereidRobot) | On-robot runtime for wheeled AMRs and legged robots — local autonomy on the vehicle and a built-in EdgeX device service that reports robot state and accepts dispatched tasks from NereidFleet over the low-latency LAN. |
| **NereidMobile** *(commercial)* | The operator's window into NereidLink — mobile app and WeChat Mini Program: sign in through NereidIdentity, browse your devices' live telemetry and dashboards, lightweight time-series chart analysis, and alert delivery to your phone. Separately licensed; not part of the community edition (see [License & Support](#license--support)). |
| [**NereidPilot**](https://github.com/NereidAI/NereidPilot) | Cloud planning and shared Plan contract — **design / contract phase**: defines **what to do**, the Plan envelope, Sage gate, audit parity, and the intended flow from business intents through NereidSage evaluation to NereidLink dispatch. Model access is planned via a cloud predictor list; no implementation is published yet. |
| [**NereidAgent**](https://github.com/NereidAI/NereidAgent) | Edge execution — decides **how to do it**: an EdgeX App Service that executes approved Plans through the four Device Connect meta-tools, using local predictors only. No cloud model access, no re-planning. |
| [**NereidSage**](https://github.com/NereidAI/NereidSage) | Deterministic decision gate — decides **whether it may be done**: an EdgeX App Service embedding the Zen decision engine (JDM) for auditable, versioned rule evaluation and decision support for agents. |

## How It Fits Together

The products own their domains end to end through their own APIs, documentation, and release
cadence. The suite layer is deliberately thin: NereidSphere provides the common portal, API
gateway, and cross-product event glue, while NereidIdentity owns authentication and access
control. Neither duplicates a product's features, and both are optional for single-product
deployments.

The closed loop runs from edge data collection (NereidEdge) through the multi-silicon model
factory (NereidForge) and large-scale edge distribution (NereidHorizon) to edge inference
(NereidInference) and feedback (NereidLink); NereidFleet and NereidRobot cover robot operations,
and NereidMobile is the operator's thin client. Above the data plane sits the agent layer:
**NereidPilot** (cloud — what to do; currently design/contract phase), **NereidAgent**
(edge — how to do it), and **NereidSage** (deterministic gate — whether it may be done). Pilot
owns the shared execution contract; Agent implements it with local predictors only, and every
Plan passes Sage before dispatch. The commercial industry solutions and NereidMobile — the separately licensed
operator client — sit alongside this open-source platform and are delivered
under separate terms.

The full architecture diagram — the commercial/open-source boundary, the WAN and field-LAN zones,
line-style and legend semantics, and the external EdgeX and physical-device boxes — together with
component-level explanations lives in
**[Architecture: How It Fits Together](docs/architecture.md)**. The same topology and Agent Layer
flow are also available as GitHub-rendered Mermaid sources in
**[Architecture Diagrams](docs/architecture-mermaid.md)**.

## Community vs Enterprise

The community edition covers the complete edge-to-cloud loop and can be used in production on
its own. Enterprise capabilities cover the procurement, operations, and compliance needs of
large organizations.

| Capability | Community | Enterprise value |
|---|---|---|
| NereidEdge connectors & NPU adapter plugins | ✓ | Same capabilities, with vendor-backed integration support |
| NereidLink / NereidForge / NereidHorizon, single-site | ✓ | Multi-site scale — federated operation across many sites, certified hardware/accelerator combinations, and vendor-supported rollout with LTS |
| NereidSphere + NereidIdentity multi-tenant control plane | — | Unified identity and cross-product governance — one login, one portal, consistent tenants and policies across the suite |
| NereidIdentity external IdP federation (OIDC / LDAP / SAML) and SCIM provisioning | — | Enterprise IAM integration — connect to an existing directory and automate user lifecycle management |
| High availability, disaster recovery, large-scale rollout policy | — | Scale and resilience — fleet-wide rollouts with HA/DR for sites that cannot tolerate downtime |
| Audit, hardening, compliance baselines (等保 etc.) | — | Compliance and audit readiness for regulated industries and SOE / multinational procurement |
| Signed release artifacts and per-release SBOM | — | Roadmap release-security capability; signed offline bundles and enterprise supply-chain workflows are commercial delivery requirements |
| CVE response SLA and backported fixes | — | Contractual response commitment with fixes backported to LTS versions |
| Air-gapped delivery, private POC, training | self-service | Turnkey delivery and knowledge transfer on the customer's premises |
| Support | GitHub issues / Discussions (community only, no SLA) | 7×24 LTS with a named engineer |

## License & Support

The open NereidAI platform components are licensed under the
[Apache License 2.0](https://www.apache.org/licenses/LICENSE-2.0). Commercial industry
solutions, **NereidMobile**, and selected private components are not part of the community
edition and are delivered under separate terms. Community support is provided through GitHub
issues and Discussions only — **we do not provide free technical support**. The following are
available separately under commercial terms (see [Contact](#contact)):

- Enterprise LTS with backported fixes and a contractual CVE response SLA
- Turnkey air-gapped deployment and on-premises private POC
- Custom development: device/connector integration, multi-vendor silicon/NPU acceleration,
  and industry-specific adaptation
- Private training and knowledge transfer

## Commercial Industry Solutions

The solutions below are **commercial offerings** built on top of the open NereidAI platform.
They are licensed, delivered, and supported under separate commercial agreements and are not
part of the community edition.

- **NereidFactory** — Smart manufacturing: factory operations and intelligent production.
- **NereidSentinel** — Guard with Insight, Shape the Future.
- **NereidMedical** — Empower Healing with Intelligent Insights.

## Our Mission

Democratize AIoT by integrating edge and cloud workflows into one seamless closed loop —
low-latency edge inference, privacy-preserving operations, and automated model monitoring,
all in a single platform.

## Contact

For enterprise inquiries, commercial support / deployment / customization, NDA references,
or collaboration: please reach out through the
**[NereidAI organization on GitHub](https://github.com/NereidAI)** (organization owners /
Discussions).
