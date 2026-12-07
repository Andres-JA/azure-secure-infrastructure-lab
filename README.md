# Azure Secure Infrastructure Lab

![Microsoft Azure](https://img.shields.io/badge/Microsoft_Azure-Cloud_Administration-0078D4?logo=microsoftazure&logoColor=white)
![AZ-104](https://img.shields.io/badge/AZ--104-Hands--on_Lab-blue)
![Documentation](https://img.shields.io/badge/Lab-Documented-success)

A hands-on **Azure administration portfolio project** built with Azure for Students: deploy Linux workloads, control network access, monitor operations, and review cloud spending. Developed while preparing for the Microsoft Azure Administrator (AZ-104) certification.

## What This Project Demonstrates

| Area | Implemented and evidenced |
|---|---|
| Governance | Dedicated resource group, ownership tags, and a USD 10 monthly budget |
| Networking | VNet with separate web and private subnets, plus NSG rules with explicit priorities |
| Compute | Ubuntu web VM running Nginx and a private PostgreSQL VM without a public IP |
| Security validation | Permitted HTTP/SSH and database access, blocked SSH from an alternate network, and a blocked private port |
| Monitoring | CPU/network metrics, an enabled CPU alert, and Administrative Activity Log archival to Storage |
| Infrastructure as code | Bicep network template with successful validation and a no-change what-if result |

## Architecture

![Azure lab architecture with a public web tier, private PostgreSQL tier, monitoring, and log storage](evidence/architecture/architecture-diagram.png)

**Traffic flow:** Internet → Nginx / Flask-Gunicorn → PostgreSQL over private TCP 5432.

The web NSG permits HTTP for the demonstration and restricts SSH by source IP. The private NSG allows PostgreSQL only from `10.0.1.4` to `10.0.2.4`, ahead of the broader web-to-private deny.

**Deployed network:** `rg-az104-lab` · North Central US · `vnet-az104` (`10.0.0.0/16`) · web subnet (`10.0.1.0/24`) · private subnet (`10.0.2.0/24`). Diagram labels and public addresses are illustrative; the weekly evidence records the actual configuration.

[Editable Draw.io diagram](evidence/architecture/Azure_Secure_Infrastructure_Lab_Web.drawio)

## Results Worth Reviewing

- **Security:** positive and negative connectivity tests record the expected behavior of the tested network paths. [Commands and evidence](docs/security-tests.md)
- **Cost awareness:** the November 2026 snapshot shows **USD 5.95 actual cost**, a **USD 6.81 forecast**, and a received notification at **50% of the USD 10 budget**. These are historical observations, not the current bill. [Cost analysis](docs/cost-analysis.md)
- **Change review:** Bicep validation returned `Succeeded`; what-if reported **3 no change, 10 to ignore** for the scoped template. [Validation record](docs/week-04-monitoring.md#5-network-infrastructure-as-code)

## Documentation and Evidence

| Week | Focus | Detailed record |
|---|---|---|
| 1 | Resource governance and budget setup | [Governance](docs/week-01-governance.md) |
| 2 | Network segmentation and NSG policies | [Networking](docs/week-02-networking.md) |
| 3 | Linux workloads and private connectivity | [Workloads and tests](docs/week-03-workloads.md) |
| 4 | Monitoring, cost review, and Bicep | [Administration and closeout](docs/week-04-monitoring.md) |

Screenshots are organized under [`evidence/week-01` through `week-04`](evidence/), with the diagram in `evidence/architecture/`.

## Scope and Status

The four-week Azure administration work is documented. The application and PostgreSQL serve as infrastructure test workloads; application source publication is outside this project's scope.

The [Bicep template](infrastructure/main.bicep) covers the VNet, subnets, and NSGs. Its `adminSshCidr` parameter supplies the authorized SSH source. Compilation, validation, and what-if instructions are in the [Week 4 record](docs/week-04-monitoring.md#5-network-infrastructure-as-code).

Two limits remain explicit: the CPU action group test returned `Unknown` despite a verified recipient, and final backup/resource cleanup has not been evidenced. The lab is not a production deployment; the web demonstration uses HTTP.

**Operational closeout:** preserve needed database data and logs, then review and record removal or retention of resources. The repository does not confirm that Azure resources are currently stopped or deleted.
