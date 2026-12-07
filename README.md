# Azure Secure Infrastructure Lab

![Microsoft Azure](https://img.shields.io/badge/Microsoft_Azure-Cloud_Infrastructure-0078D4?logo=microsoftazure&logoColor=white)
![AZ-104](https://img.shields.io/badge/Certification-AZ--104-blue)
![Status](https://img.shields.io/badge/Status-In_Progress-yellow)

## Project Overview

This hands-on project builds a segmented Azure environment for a public Linux web server and a private Linux workload. It demonstrates Azure administration skills through documented configuration, security decisions, connectivity tests, and cost management while preparing for the **Microsoft Azure Administrator (AZ-104)** certification.

The lab uses **Azure for Students**. **Weeks 1 through 3 are documented, and Week 4 is in progress:** monitoring, Activity Log export to Storage, and a CPU alert are now documented with screenshots. Final cost analysis, automation documentation, backup, and cleanup remain part of project closeout.

## Project Objectives

- Design and implement a secure Azure cloud infrastructure.
- Configure resource groups, virtual networks, and subnets.
- Deploy and manage Linux virtual machines.
- Implement network security using Network Security Groups (NSGs).
- Review Azure Role-Based Access Control (RBAC) and resource scopes.
- Monitor infrastructure using Azure Monitor.
- Manage cloud resources and optimize costs.
- Document the deployment process and technical decisions.

## Architecture

![Azure architecture showing Nginx and Flask/Gunicorn on the web VM, PostgreSQL on a private VM, and monitoring and log storage](evidence/architecture/architecture-diagram.png)

[Editable architecture diagram (.drawio)](evidence/architecture/Azure_Secure_Infrastructure_Lab_Web.drawio)

*Conceptual architecture. Diagram labels and addresses are illustrative; the documented workload configuration and weekly evidence describe the implementation. Key Vault remains an optional extension.*

### Traffic Flow and Security Design

1. **Public web access:** Internet users reach the public IP associated with the Linux web VM running Nginx. The configured web NSG rules allow HTTP on port 80 for the demonstration and restrict SSH on port 22 to the administrator's public IP (intended as `/32`).
2. **Network segmentation:** `vnet-az104` separates the web/application VM (`10.0.1.4`) from the private PostgreSQL VM (`10.0.2.4`). Week 3 records a successful SQL query and tests of permitted and blocked connections.
3. **Private database access:** `vm-app` has no public IP. A TCP 5432 exception allows the web VM to reach PostgreSQL before the broader web-to-private deny. The application design uses Nginx with Flask/Gunicorn to serve `/api/projects`.
4. **Operations and governance:** Azure Monitor metrics cover both VMs, and an enabled CPU rule targets `vm-web`. Administrative Activity Log events are archived to `staz104logs`. Resource tags and budget notifications provide ownership and spending visibility.

The internal tier hosts PostgreSQL as part of the expanded lab. Its data and configuration need to be preserved before final cleanup. Storage export covers Azure administrative activity; application and database log collection is not demonstrated.

### Core Configuration

| Resource | Configuration |
|---|---|
| Resource Group | `rg-az104-lab` |
| Deployment Region | North Central US |
| Virtual Network | `vnet-az104` |
| VNet Address Space | `10.0.0.0/16` |
| Web Subnet | `10.0.1.0/24` |
| Private Subnet | `10.0.2.0/24` |
| Web/Application VM | `vm-web`, private IP `10.0.1.4` |
| Database VM | `vm-app`, private IP `10.0.2.4`, no public IP |
| Database | PostgreSQL, `labdb` |
| Log Archive | `staz104logs` |
| Operating System | Ubuntu Server 24.04 LTS |
| Cloud Provider | Microsoft Azure |

The recorded security tests cover HTTP reachability, source-restricted SSH, private database access, and a blocked private port. Commands, evidence, and limitations are documented in the [security test record](docs/security-tests.md).

## Evidence Organization

Screenshots are grouped by project week. Each numbered filename identifies the week, step, and subject.

```text
evidence/
  architecture/  # General architecture diagram
  week-01/       # Governance and budget setup
  week-02/       # Virtual network and NSG configuration
  week-03/       # Workloads, PostgreSQL, and security tests
  week-04/       # Monitoring, costs, and Bicep validation
```

## Project Roadmap

| Week | Focus Area | Status |
|---|---|---|
| Week 1 | Resource Governance & Azure Setup | Completed |
| Week 2 | Virtual Networking & Security | Completed — design and initial policies documented |
| Week 3 | Virtual Machines & Connectivity | Workloads and tests documented; final cleanup pending |
| Week 4 | Monitoring, Cost Management & Documentation | In progress — monitoring and alerts documented |

---

## Week 1 — Azure Resource Governance & Initial Setup

**Status: Completed.** Configuration details, evidence, and skills demonstrated are recorded in the [Week 1 documentation](docs/week-01-governance.md).

### Objective

Establish the foundation of the Azure infrastructure by organizing cloud resources, understanding access control, and implementing basic cost management practices.

### Completed Activities

| Activity | Result | Evidence |
|---|---|---|
| Subscription review | Confirmed an active Azure for Students subscription and the current user's Owner role | [Subscription overview](evidence/week-01/1.1-subscription.png) |
| Resource group | Created `rg-az104-lab` as the management scope for the project | [Resource group and tags](evidence/week-01/1.3.1-resource-group-tags.png) |
| Resource tagging | Applied `project=az104-lab`, `environment=lab`, and `owner=student` | [Saved tags](evidence/week-01/1.3.1-resource-group-tags.png) |
| Budget configuration | Captured `budget-az104-lab` with a monthly amount of USD 10 | [Budget configuration](evidence/week-01/1.3.2-budget-configuration.png) |
| Alert configuration | Captured actual-cost thresholds at 50%, 80%, and 100% (USD 5, 8, and 10) | [Alert configuration](evidence/week-01/1.3.3-budget-alerts.png) |

The budget settings are complemented by a [received notification at the USD 5 threshold](evidence/week-04/4.2.1-budget-50-percent-email-notification.jpeg), representing 50% of the USD 10 budget. The budget supports spending awareness and does not enforce a spending cap.

The current user's Owner role is recorded as part of the subscription review. Custom RBAC assignments and access tests have not yet been documented.

### Technical Decisions

| Decision | Justification |
|---|---|
| Single Resource Group | Simplifies resource organization and cleanup |
| Resource Tags | Improves resource tracking and cost visibility |
| Azure RBAC | Supports controlled access to resources |
| Budget Alerts | Provides spending thresholds for reviewing credit consumption |
| Small VM Sizes | Reduces infrastructure costs during testing |

### Detailed Documentation

[Week 1: Resource Governance and Initial Setup](docs/week-01-governance.md) covers the subscription review, resource group, tags, USD 10 monthly budget, and alert thresholds, with screenshots and a summary of the skills demonstrated.

---

## Week 2 — Virtual Networking & Security

**Status: Completed for network design and initial policy documentation.**

- Documented `vnet-az104` with address space `10.0.0.0/16` and separate web and private workload subnets.
- Recorded the web NSG rules for public HTTP and source-restricted SSH.
- Explained the private SSH exception, explicit deny, and default NSG rules.
- Identified evidence limits: the Week 2 screenshots show rule definitions, while subnet associations and traffic behavior require separate verification.

[Week 2: Virtual Networking and Security](docs/week-02-networking.md) contains the configuration tables, screenshots, and security reasoning. Week 3 covers workload tests and the additional PostgreSQL access rule.

---

## Week 3 — Linux Workloads & Security Tests

Deployed the web VM, verified Nginx, and extended the private workload into a PostgreSQL database tier. The evidence records a successful SQL query, a JSON API response, and tests of allowed HTTP/SSH access and blocked SSH/private-port access.

- [Week 3: Linux Workloads, PostgreSQL, and Security Tests](docs/week-03-workloads.md)
- [Security test commands, results, and evidence](docs/security-tests.md)

The workload and test documentation is complete for the available evidence. Application source and setup files, final database backup, and resource cleanup remain pending.

---

## Week 4 — Monitoring & Project Closeout

**Status: In progress.** The first documentation update covers:

- CPU and network metrics for both VMs.
- Administrative Activity Log export to Storage and evidence of a received log blob.
- An enabled CPU alert for `vm-web`: average CPU above 80% over five minutes, evaluated every minute.
- A verified email recipient and received action group membership notification. The sample alert test returned `Unknown`; successful test delivery is not confirmed.

[Week 4: Monitoring, Automation, and Project Closeout](docs/week-04-monitoring.md) includes the screenshots, observations, and remaining work.

Cost and Bicep validation screenshots are published. Their detailed analysis, application source and setup files, final backup, and cleanup documentation remain pending.

---

## Technologies

- Microsoft Azure
- Azure Resource Manager
- Microsoft Entra ID
- Azure RBAC
- Azure Cost Management
- Azure Virtual Network and Network Security Groups
- Azure Virtual Machines and Ubuntu Linux
- Nginx, Flask/Gunicorn, and PostgreSQL
- Azure Monitor metrics, alerts, and action groups
- Azure Storage for Activity Log archival
- Git & GitHub

## Learning Outcomes

This project is intended to strengthen practical knowledge of Azure administration, including:

- Resource organization and governance
- Cloud infrastructure management
- Identity and access control
- Network security
- Monitoring and cost optimization

## References

- [Microsoft Learn — AZ-104](https://learn.microsoft.com/en-us/credentials/certifications/azure-administrator/)
- [Azure Resource Groups](https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/manage-resource-groups-portal)
- [Azure RBAC](https://learn.microsoft.com/en-us/azure/role-based-access-control/overview)
- [Azure Cost Management](https://learn.microsoft.com/en-us/azure/cost-management-billing/)

---

**Project Status:** In Progress

*This is a personal hands-on learning project developed as part of my preparation for the Microsoft Azure Administrator (AZ-104) certification.*
