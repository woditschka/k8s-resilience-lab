<!-- harness: 2026-09-30 -->
# Ubiquitous Language

<!-- The canonical domain vocabulary for this project — the "ubiquitous language" in the Domain-Driven Design sense (Eric Evans, Chapter 2). The same terms are used by stakeholders, the PRD, the system design, and the source code.

  This file is durable memory. Agents and developers across sessions read it to keep the same vocabulary; drift here ripples into variable, function, and file names across the codebase.

  ENTRY FORMAT

    **TermName**: One-sentence definition. Define what it IS, not what it does. Relationships: (optional) one line naming the related concepts and the cardinality where obvious. Avoid: (optional) other words used in the wild for the same concept that this project rejects. Listing them heads off drift.

  Example:

    **Order**: A customer-placed request for one or more line items, accepted for fulfillment but not yet shipped. Relationships: An Order contains one or more LineItems and references one Customer. Avoid: Purchase, Transaction (those are billing-context terms).

  WHEN TO ADD A TERM

  - The moment a term resolves during a requirements interview or a design discussion. Do not batch. Do not wait for a second use.
  - When recurring domain terms in existing docs or source code aren't yet captured (adoption case — the system-design-expert may write here during a foundational triage to seed the initial vocabulary).

  WHAT NOT TO PUT HERE

  - Harness methodology vocabulary (slice, loop, triage verdict, etc.) — that is the team's method, not this project's domain. This file holds project-domain terms only.
  - Implementation details. Definitions describe domain concepts, not code shape.

  CONSUMERS

  - The product-requirements-expert resolves and writes PRD terms.
  - The system-design-expert resolves design terms and writes the entry for a term its design introduces; it seeds the file only during the foundational triage path on adoption.
  - The doc-reviewer lints cross-document term consistency.
  - The feature-implementer names new domain-facing code from the entries; the code-quality-reviewer checks those names against them.

  CADENCE

  Slow. The ubiquitous language changes less often than the PRD or system design. Treat updates here as load-bearing — they ripple into variable, function, and file names across the codebase. -->

## Domain Terms

**Simulated Cluster**: A Kubernetes cluster whose control plane is genuine and whose Nodes and Pods are fake, so scheduling decisions are real and no container ever runs. Relationships: a Simulated Cluster holds one Topology and zero or more Deployments. Avoid: mock cluster, fake cluster, test cluster.

**Container engine**: The program on the engineer's machine or the build's that runs containers, such as Docker or Rancher Desktop, in which the lab starts each Simulated Cluster and its Descheduler. Relationships: a run reaches one container engine, and the lab's tests divide into those needing one and those needing none. Avoid: container runtime, runtime (Kubernetes' word for what runs a Node's containers), Docker daemon.

**Zone**: One failure domain of a Simulated Cluster, holding the Nodes that are lost together. Relationships: a Zone holds one or more NodePools, and through them one or more Nodes. Avoid: AZ, availability zone, region, datacenter.

**Node**: One simulated machine that Pods are placed on. Relationships: a Node belongs to exactly one Zone and exactly one NodePool, and hosts zero or more Pods. Avoid: host, machine, worker, instance.

**Pod**: One of a Deployment's replicas, either placed on a Node or left unplaced. Avoid: container, task; replica, which a Deployment counts rather than one Pod.

**Deployment**: The Kubernetes object a Scenario declares to run a number of identical Pods, its replicas, under the one Pod specification it declares. Relationships: a Deployment owns as many Pods as its replicas name, and a Scenario declares it under its own name, whose Pods carry that name. Another Kubernetes kind, such as a StatefulSet, would be a term and a Given Step of its own. Avoid: Workload, the earlier name; app, service, application.

**Pod specification**: The complete set of settings a Deployment's Pods are deployed with, named for the intent it serves. Relationships: the Scenarios define one per intent, once, beside the Scenarios that use it, and the lab defines none and only carries out the definition. A Deployment declares one of them with zero or more Customizations. A specification's definition names every setting it holds, the lab's own included, and its own Startup time. Resilient placement spreads a Deployment's Pods evenly over the Zones and over the Nodes. Default placement leaves where its Pods land to the scheduler. Avoid: preset, profile, Pod template, PodSpec; Maximum availability and No spread rules, the earlier names of those two intents.

**Setting**: One value a Pod specification gives one Kubernetes configuration field, under the name Kubernetes gives that field. Relationships: the lab's own vocabulary names the settings that decide where a Deployment's Pods land and when they leave a Node, and Full access reaches every other one. A Named setting stands for several Settings under one name. A Customization changes one or more Settings. Avoid: field, option, parameter, knob, property.

**Named setting**: A name the Scenarios define once for a fixed group of the lab's Settings, written under their Kubernetes names, so a Pod specification's definition or a Deployment line names the group in one word. Relationships: the Scenarios define each one beside the Pod specifications that use it, as they define Resilient placement. The lab offers only the means to group Settings under a name, and keeps its own waiting time holding whatever a group states. One, for Pods leaving an unresponsive Node, stands for exactly the not-ready and unreachable tolerations at the lab's waiting time, and every predefined Pod specification names it. Another is the Even spread, which leaves one value open, the subject it spreads over. The third is Standard Pod, the fourth GPU Pod. The lines beneath a Deployment's Given line report each Setting a Named setting stands for, under its Kubernetes name. Avoid: preset, shortcut, alias, bundle, macro; Named Node capacity, which stands for a Node's room.

**Even spread**: The Named setting for one topology spread of a Deployment's Pods over the subject it is given, Zones, Nodes, or a Node label a NodePool states, keeping the Skew at one at most. Relationships: it places no Pod that would exceed that Skew and counts only Nodes whose taints the Pods tolerate. Resilient placement names it once over Zones and once over Nodes. A Scenario wanting another spread states that spread under its Kubernetes names. Avoid: balanced spread, spread rule, anti-affinity.

**Request**: The cpu and memory one Pod of a Deployment asks a Node for. Relationships: the Pod specification a Deployment declares holds it as a Setting, under the name Kubernetes gives that setting, and the scheduler places a Pod by it. A Pod whose Request no Node has room for stays Pending. A Deployment line names Standard Pod or GPU Pod, or states its own Request. A predefined Pod specification holds none. Avoid: limit, reservation, quota, demand, resource.

**Standard Pod**: The Named setting for one Request of a quarter of the cpu and memory the Named Node capacity Standard gives a Node, so four such Pods fill one such Node by cpu and memory. Relationships: a Scenario names it on a Deployment line, beside the count and the Pod specification, or states its own Request there instead. A Deployment line naming no Request, through it or GPU Pod or its own, has Pods asking for nothing. The lines beneath a Deployment's Given line report its Request under its Kubernetes name. Avoid: default request, standard size, pod size; Named Node capacity, which stands for a Node's room.

**GPU Pod**: The Named setting for one Request of three quarters of the cpu and memory the Named Node capacity GPU gives a Node, more than Standard gives one, so only a Node of the GPU capacity has room for such a Pod. Relationships: a Scenario names it on a Deployment line, beside the count and Tolerating GPU Nodes, as Standard Pod stands on other lines. The toleration permits the Pods onto the tainted Nodes of the gpu NodePool, whose capacity is GPU, and this Request draws them there. A Deployment naming Tolerating GPU Nodes alone asks for nothing. Avoid: gpu request, large pod; Named Node capacity, which stands for a Node's room.

**Customization**: One change a Scenario applies to a Pod specification, yielding a changed copy and leaving the specification it was applied to as it was. Relationships: a Scenario applies zero or more Customizations in the order written, before the Deployment is deployed, and a later one wins where two touch the same Setting. A Customization names each Setting it changes under the name Kubernetes gives it, either in the lab's own vocabulary or through Full access. A Startup time is the one thing a Customization changes that is no Setting. Avoid: override, mutation, patch, modifier.

**Full access**: The Customization that reaches every Kubernetes Pod setting, for a Scenario needing one the lab's own vocabulary does not name. Relationships: a Scenario writes it among its Customizations and names each Setting as Kubernetes names it, so that Scenario reads partly in Kubernetes' own vocabulary. A Pod specification holds one at most, and one holding more is refused. What the lab itself depends on holds whatever Full access leaves out. The waiting time before Pods leave an unresponsive Node stands over it, whatever it names. Avoid: escape hatch, raw spec, passthrough, override.

**Topology**: The arrangement of Zones and Nodes a Simulated Cluster starts from. Relationships: a Topology names a Zone count and the NodePools every Zone holds. Avoid: layout, cluster shape, setup.

**NodePool**: A group of identical Nodes in a Zone sharing one Node capacity and one name, as the cloud providers' node pools do. Relationships: a Zone holds one or more NodePools, every Zone of a Topology holds the same ones, and every Node belongs to exactly one. Every NodePool states a name, and a Node carries its NodePool's name as a label. A NodePool may also state Node labels of its own beside its Node capacity, and Taints apart from them. Avoid: pool, node group, machine set, instance group.

**Node label**: One key and value a Node carries, under Kubernetes' names, which a Then counts Pods by, the Even spread spreads them over, and a Failure by label stops Nodes by. Relationships: the lab sets its Zone, its hostname and its NodePool's name on every Node, and they stay the lab's. A NodePool states any others its Nodes carry, beside its Node capacity, holding one value in every Zone. The Topology's Given line reports them. Avoid: tag, marker, annotation, attribute.

**Taint**: One key, value and effect a Node carries under Kubernetes' names, keeping off it every Pod without a Toleration of it. Relationships: a NodePool states any Taints its Nodes carry, apart from its Node labels, and the Topology's Given line reports them. The effect NoSchedule is the one a NodePool states so far. Avoid: repellent, block, lock; Node label, which keeps no Pod off.

**Toleration**: A Setting of a Pod specification that lets its Pods onto Nodes carrying one Taint, under Kubernetes' names. Relationships: a Toleration of a NoSchedule Taint names its key, the Equal operator, its value and effect, and no waiting time. It permits a Pod onto a tainted Node and never draws it there, while a Request only those Nodes have room for does. The Named setting for leaving an unresponsive Node stands for two Tolerations of Taints the control plane sets. Avoid: exemption, exception, allowance, permit.

**Node capacity**: The room one Node has: how much cpu and memory, and how many Pods it holds. Relationships: every NodePool states one for every Node it holds, either directly or through a Named Node capacity, and a NodePool stating none is refused. A capacity stated directly names the cpu, the memory and the Pod count, all three. A Pod is placed on a Node whose room covers that Pod's Request. Avoid: node size, machine type, instance size; Failure tolerance, which counts a Deployment's losses and not a Node's room.

**Named Node capacity**: A Node capacity the Scenarios define once under a name, beside the Scenarios that use it, so a NodePool names it instead of stating its cpu, memory and Pod count. Relationships: the lab defines none and only carries out the definition a Scenario hands it. The lab's Scenarios define Standard and GPU, and each further one arrives with the first Scenario that uses it. A Topology's Given line reports the cpu, memory and Pod count each name stands for. Avoid: preset, default, node size, machine type, instance type.

**Startup time**: The time one placed Pod of a Simulated Cluster takes to become Ready. Relationships: every predefined Pod specification names its own, a shortest and a longest both above zero, and a Customization of that specification may state another. A Customization states one time or a shortest and a longest, in whole seconds or whole milliseconds. Between a shortest and a longest, each Pod takes its own time. A Pod inside its Startup time stands on its Node, Pending and not yet Running. Avoid: boot time, warm-up, startup delay, readiness delay, latency.

**Placement**: The mapping from each Pod of a Deployment to the Node and Zone it occupies at one moment. Avoid: scheduling result, assignment, distribution.

**Settled**: The state a Placement reaches when it stops changing, so a later observation of the same Deployment reports the same Pods on the same Nodes. Relationships: the lab observes it beneath a Scenario's Wait, so the Thens after that Wait judge a Settled Placement, and a Scenario may also Wait for it by name. A Placement holding Pods that stay Pending is Settled once it stops changing. Avoid: stable, converged, quiesced, final.

**Ready**: The condition Kubernetes reports for a Pod able to serve, and for a Node able to take Pods. Relationships: a Scenario Waits for every Pod of a Deployment it declared, or for every Node of its Topology, to be Ready. Avoid: live, healthy, up, started, available.

**Wait**: The Step of a Scenario where it waits for a state of the cluster before going on. Relationships: an engineer writes a Wait with the Given before it or as a Step of its own. Either way it reports a line of its own, naming the time it took and, where one was stated, the time it was held to. A Wait applies what the Givens before it declared, then waits. A Wait may state the time it must be reached in, and the lab judges the time it waited against that. A Wait stating none is held to the lab's own waiting time for each state it waits for, and once reached it is never judged late. A Scenario Waits for every Node of its Topology to be Ready, for every Pod of a Deployment to be Ready, for the Placement alone to be Settled, or for a Descheduler pass evicting nothing. Settled holds although Pods stay Pending, and never waits on the Descheduler. Every Then judges the Placement a Wait reached. Avoid: barrier, settle step, synchronization point; timeout or deadline for the time a Wait states.

**Skew**: The difference between the highest and the lowest Pod count across the Zones, the Nodes, or the values of one Node label, of one Deployment. Avoid: imbalance, spread delta.

**Failure**: A loss injected into the Simulated Cluster on purpose, scoped to one Pod, one Node, one whole Zone, or every Node carrying one value of a Node label. Relationships: a Scenario injects zero or more Failures. A Node Failure leaves the Node in the cluster and unresponsive, so the control plane moves its Pods away after a waiting time. A Zone Failure stops every Node of one Zone responding at once, because a Zone holds the Nodes that are lost together. A Failure by label stops every Node carrying the value it names, in every Zone at once, as a cloud reclaims its spot Nodes. A Scenario states how many Nodes or how many Zones fail, names a Node label and one of its values, or points at a Node by its position in the Topology. A Pod Failure loses one placed Pod, gone from the cluster, and its Deployment replaces it. A Scenario's When names a Deployment and how many of its placed Pods fail, and a click in the Live view loses one Pod. A Scenario's When or a click in the Live view makes a stopped Node respond again, and a Zone responds again when all its Nodes do; a lost Pod has no recovery. Avoid: chaos, fault, outage, incident. For a Pod Failure also avoid kill, and a failing liveness probe, which restarts a container in place and moves no Pod.

**Responding again**: The return of a stopped Node to responding, so the control plane counts it Ready and may place new Pods on it, while every Pod placed elsewhere stays. Relationships: a Scenario's When makes every stopped Node respond again, named by Node or by Zone. A click in the Live view makes one Node or one Zone do so. A Zone responds again when all its Nodes do. A lost Pod never responds again. Avoid: recover, recovery, come back, rejoin, heal.

**Descheduler**: The Kubernetes descheduler, run beside one Simulated Cluster at the Kubernetes version that cluster mirrors, which evicts running Pods so their Deployments replace them. Relationships: a Scenario has at most one, working under the one Descheduler policy its Given declares. It works in Descheduler passes, one a When runs or one on each interval of a Given. The control plane places each replacement as it places any new Pod, since it never moves a running one. Avoid: rebalancer, Pod killer, eviction loop; scheduler, which places Pods and never moves one.

**Descheduler policy**: The limits, profiles, plugins and plugin arguments one Scenario's Descheduler works under, named for its intent and written line for line like the YAML the Descheduler itself reads. Relationships: the Scenarios define each one once, beside the Scenarios that use it, as they define each Pod specification. The lab defines none, adds or infers nothing, and only carries out the definition. A Scenario's Given declares one, and every plugin and argument it holds stands in its definition. Avoid: descheduler config, policy file, strategy, preset.

**Descheduler pass**: One round of the Descheduler over the Simulated Cluster, evicting the Pods its Descheduler policy names at that moment, possibly none. Relationships: a When runs one pass, and a Given may run one on each interval until the Scenario ends. A pass evicting nothing leaves the Placement as it stands. Avoid: cycle, iteration, sweep, run (a run is one invocation of the lab).

**Failure tolerance**: The count of Zones or of Nodes a Deployment survives losing to a Failure while enough of its Pods stay Ready. Relationships: a Deployment declares it beside its replicas, and it sets that Deployment's Floor. One Then judges every Deployment declaring one, at every moment from the first Failure to that Then. A Pod counts while Ready, and one on a Node that stopped responding counts as lost from that moment. Declaring it scales nothing: the Deployment keeps all its replicas. Avoid: Required Capacity, capacity, quorum, minimum availability, headroom, resilience, redundancy, high availability, SLO; a count of Pods lost, the earlier form.

**Floor**: The fewest Ready Pods a Deployment's Failure tolerance lets it keep: its replicas less the most Pods the declared Zones or Nodes hold under an even spread. Relationships: one per Deployment declaring a Failure tolerance, derived from its replicas and the Topology rather than from where its Pods landed. A Deployment whose Ready Pods fall below it at any moment after a Failure records a Finding. Avoid: minimum, threshold, quorum, Required Capacity.

**Scenario**: A named sequence of Steps run against a Simulated Cluster, ending in an asserted Placement outcome. Relationships: a Scenario provisions one Simulated Cluster with one Topology, deploys one or more Deployments, and injects zero or more Failures. Avoid: test case, experiment, simulation.

**Step**: One line of a Scenario, in one of four kinds: a Given that declares, a When that changes the cluster, a Wait, or a Then that asserts an outcome. Relationships: a Scenario is a sequence of Steps. A Given declares a Topology, a Deployment or a Descheduler policy, and Waits only where the Scenario asks it to. A When injects one or more Failures in one Step, makes stopped Nodes respond again, or runs one Descheduler pass. A Wait waits for a state of the cluster, and an engineer may write it with the Given before it. A Then asserts one Placement outcome. Avoid: stage, phase, clause, instruction.

**Scenario name**: The short name of one Scenario, read from the condition its function names, which a run reports and which selects that Scenario to run on its own. Relationships: exactly one per Scenario, the condition half of its function's name and never the outcome half. Avoid: run name (a run is one invocation of the lab), test name, scenario id; Even spread, resilient-placement and a-workload-placed-for-resilience, earlier names of the Scenario a-deployment-placed-for-resilience.

**Timeline**: The ordered record of what changed in a Scenario's Simulated Cluster while the Scenario ran, and while an Interactive run held it. Relationships: one Timeline per Scenario of a run, holding that Scenario's Steps and an Interactive run's clicks at their moment and its Node, Pod and Deployment changes, with the control plane's reason for each Placement. A Timeline states what happened; a Finding judges it and a Failure causes it. Avoid: event log, audit log, history, trace, Event (a Kubernetes Event object is one entry of a Timeline).

**Entry**: One change a Timeline records, naming when the lab received it, what changed, and the control plane's reason where it reported one. Relationships: a Timeline is an ordered sequence of Entries, and a Kubernetes Event object is one Entry. Avoid: event, log line, record.

**Wait narrative**: The moments that changed the Placement since the previous Wait, which a run prints in order under a Wait. Relationships: one per Wait, naming Nodes turning Ready or NotReady, Pods scheduled with their Node and when they reached Running, Pods evicted by a Failure or the Descheduler, and Pods left Pending with the scheduler's reason. The Placement board follows it. It states the order of an eviction and a replacement, never a link between them. Avoid: status, Timeline summary (the earlier report it replaces), changelog; Timeline, which is the whole record.

**Placement board**: The state of the whole Simulated Cluster that a run prints under a Wait, beneath its Wait narrative. Relationships: one per Wait, across every Deployment, giving one line per Node grouped by Zone with its NodePool. Each Node's line lists every Pod on it by Deployment name and the Pod's own suffix, marking newcomers since the previous board. Pending Pods are listed beneath. It stands before the Thens judging that Wait's Placement and the next Step. Avoid: status, snapshot, Pods per Zone, Pods per Node, map, grid.

**Interactive run**: One invocation of the lab that holds the Simulated Cluster of one named Scenario for an engineer to watch in the Live view. Relationships: it carries out the Scenario's Steps up to its first When and reports them to the terminal as a run does. It then takes each click in the Live view that injects a Failure or makes a stopped Node or Zone respond again, reporting each to the terminal as a When. Its Timeline keeps recording while the cluster is held, each click joining it as a When. From it the terminal also names each moment that changes the Placement, as a Wait narrative names it. It removes the Simulated Cluster it holds when the engineer stops the lab. Avoid: session, demo (except in the command `make demo`), playground; run alone, which removes each Simulated Cluster when its Scenario ends.

**Live view**: The page a browser shows of an Interactive run's Simulated Cluster, following its Placement as it changes. Relationships: one per Interactive run, drawing each Zone as a box holding its Nodes and each Node as a box holding its Pods, with the Pending Pods apart. Each Node shows its NodePool, its Node labels, its Node capacity, the Requests its Pods take and what is left, under the words capacity, requests and left. Each Pod shows its Request, as cpu 0 and memory 0 when it declares none. Each Node's and each Pod's box gives its name and whether it is Ready. Its page header names the lab and the Scenario. Each change reaches it as the lab observes it. One plain click on a placed Pod's, a Node's or a Zone's box injects a Failure. A click on a stopped Node's box, or on a Zone whose every Node stopped, makes it respond again. Nothing else in it changes the cluster. Avoid: dashboard, UI, visualisation, web board; Placement board, which a run prints under a Wait.

**Finding**: An outcome a Then asserts that the Placement does not meet. Relationships: a Finding is a result of the Scenario, unlike a Step that cannot be carried out, which ends it. Avoid: failure (that word is the injected loss), error, bug, violation.

## Example Dialogue

**Developer:** The Scenario provisions three Zones with three Nodes each, then creates a Deployment of nine replicas. What does it assert?

**Domain expert:** That the Placement settles at nine Running Pods with a Skew of zero — three Pods in every Zone.

**Developer:** And after a Zone Failure?

**Domain expert:** The two surviving Zones hold all nine Pods, or the ones that cannot be placed stay Pending. Which of the two is correct depends on the Pod specification the Deployment declares, not on the Simulated Cluster.

**Developer:** So the Failure tolerance is what tells us whether that outcome is acceptable.

**Domain expert:** Yes. The Deployment declares it survives losing one Zone, so its Floor is six Ready Pods. The Then checks every moment from the Failure on, and six or more must stay Ready throughout.
