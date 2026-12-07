# Week 4 - Monitoring, Automation, and Project Closeout

## Objective and Progress

Observe the deployed workloads, retain administrative activity logs, configure a CPU notification rule, and prepare the lab for reproducible management and final cleanup.

**Status: Azure administration activities documented.** This record covers monitoring, Activity Log export, CPU alert configuration, cost review, and Bicep validation. Final database backup and resource cleanup are not evidenced and remain operational closeout tasks.

## 1. CPU and Network Metrics

Reviewed Azure Monitor host metrics for **`vm-web`** and **`vm-app`**. The CPU chart uses the **Average** aggregation and separates the VMs by resource. In the captured interval, both workloads show low CPU usage, with brief increases below 1%.

![Average CPU percentage for the web and private VMs during the captured interval](../evidence/week-04/4.1.1-azure-monitor-cpu-both-vms.png)

Reviewed **Network In Total** and **Network Out Total** using the **Sum** aggregation:

| VM | Network in | Network out |
|---|---|---|
| `vm-web` | 1.7 MiB | 2.6 MiB |
| `vm-app` | 1.8 MiB | 2.4 MiB |

These values describe the intervals shown in each screenshot, not total lifetime traffic. The graphs help establish an initial operating baseline; they do not identify individual requests or prove application health on their own.

![Web VM network metrics showing incoming and outgoing traffic](../evidence/week-04/4.1.2-azure-monitor-network-vm-web.png)

![Private VM network metrics showing incoming and outgoing traffic](../evidence/week-04/4.1.3-azure-monitor-network-vm-app.png)

## 2. Activity Log Export to Storage

Configured a subscription Activity Log diagnostic setting named **`activity-to-storage`**. It selects the **Administrative** category and archives events to **`staz104logs`**.

![Activity Log diagnostic setting selecting Administrative events and the storage account destination](../evidence/week-04/4.1.4-activity-log-storage-diagnostic-setting.png)

Added the resource group tag **`monitoring-test=activity-log`** as a test administrative change:

![Resource group tags including monitoring-test set to activity-log](../evidence/week-04/4.1.5-activity-log-test-resource-tag.png)

The storage account's **`insights-activity-logs`** container contains an append blob named **`PT1H.json`**, showing that exported log data reached Storage.

![PT1H.json Activity Log blob present in the storage account](../evidence/week-04/4.1.6-activity-log-storage-blob.png)

This evidence covers Azure administrative activity. It does not demonstrate collection of Nginx access logs, PostgreSQL logs, guest operating system logs, or VM metric export. The blob listing alone does not verify the contents of a particular tag-change event.

## 3. CPU Alert and Email Action Group

Created **`alert-vm-web-cpu-high`**, targeting only `vm-web`:

| Setting | Configuration |
|---|---|
| Signal | Percentage CPU |
| Threshold | Static, greater than 80% |
| Aggregation | Average over 5 minutes |
| Evaluation frequency | Every 1 minute |
| Severity | 2 - Warning |
| Action group | `ag-az104-email` |
| State | Enabled |
| Automatic resolution | Enabled |

The rule evaluates the five-minute average rather than reacting to every short CPU spike. Azure displayed an estimated rule price of **USD 0.10/month at creation**; this is a captured estimate, not the final billed cost.

![CPU alert condition with an 80 percent threshold, one-minute evaluation, and five-minute lookback](../evidence/week-04/4.1.7-cpu-alert-condition.jpg)

![CPU alert rule listed as Enabled with Warning severity](../evidence/week-04/4.1.8-cpu-alert-rule-enabled.jpg)

### Notification Verification and Test Result

The recipient completed email verification, and the portal showed **Verified**. The following email confirms membership in the action group:

![Azure email confirming subscription to the AZ104Email action group](../evidence/week-04/4.1.10-action-group-email-subscription-confirmed.png)

Ran the action group test using **Metric alert - Static threshold**. The portal returned **Unknown** with a failure message, including after retrying.

![Action group notification test reporting Unknown and a failure message](../evidence/week-04/4.1.9-cpu-action-group-test-unknown.jpg)

**Confirmed:** the CPU rule is enabled, the recipient is verified, and the membership email was received. **Not confirmed:** successful delivery of the sample alert or a real CPU-triggered notification. No CPU overload was induced for this test.

## 4. Cost Review and Budget Notification

Reviewed Cost Analysis at the **`rg-az104-lab`** scope, grouped by service for **November 2026**. The captured view shows **USD 5.95 actual cost** and **USD 6.81 forecast**. These are historical values from the saved view, not a final invoice or a current balance.

The separate budget email records a notification at **USD 5**, or **50% of the USD 10 monthly budget**, generated on November 28, 2026. This demonstrates receipt of a budget notification independently of the CPU action group test described above. The [cost analysis](cost-analysis.md) explains the reporting period, service categories, and evidence limits.

![Resource group cost analysis for November 2026 showing actual and forecast spending](../evidence/week-04/4.2-azure-cost-analysis.png)

## 5. Network Infrastructure as Code

Added [infrastructure/main.bicep](../infrastructure/main.bicep) at resource group scope. It describes the network configuration used by the lab:

| Resource | Configuration captured in Bicep |
|---|---|
| `vnet-az104` | `10.0.0.0/16`, with default, web, and private subnets |
| `nsg-web` | Public HTTP and SSH restricted by `adminSshCidr` |
| `nsg-private` | SSH exception, exact-host PostgreSQL exception, and web-to-private deny |
| Workload subnets | References to their corresponding NSGs |
| Resource metadata | Project, environment, and owner tags |

The parameters are **`location`**, defaulting to `northcentralus`, and **`adminSshCidr`**, supplied explicitly as the administrator's public IPv4 address with `/32`.

The template covers network resources. VM creation, PostgreSQL installation, the application, Storage, alert rules, and NAT Gateway are outside its declared scope. The application serves as a test workload for Azure administration; publishing its source and setup files is outside this project's scope.

### Compilation and Validation

Compiled the template successfully with Bicep CLI **0.49.2**, then validated it against the existing lab resource group. The following commands can be run from the repository root after Azure CLI sign-in and subscription selection:

```powershell
az bicep build --file infrastructure/main.bicep --outfile "$env:TEMP\az104-main.json"

$adminSshCidr = "<AUTHORIZED_PUBLIC_IPV4>/32"
az deployment group validate --resource-group rg-az104-lab --template-file infrastructure/main.bicep --parameters adminSshCidr="$adminSshCidr" --query properties.provisioningState --output tsv
```

The captured server-side validation returned **`Succeeded`**. The successful compilation was recorded in the working session; a separate compilation screenshot is not included.

![Azure deployment validation returning Succeeded for the Bicep template](../evidence/week-04/4.3.2-bicep-validate.png)

### What-If Review

Previewed the deployment without applying it:

```powershell
az deployment group what-if --resource-group rg-az104-lab --template-file infrastructure/main.bicep --parameters adminSshCidr="$adminSshCidr"
```

The output reports **3 no change, 10 to ignore**. Both NSGs and the VNet are unchanged in the prediction. The listed VMs, disks, interfaces, public IP, SSH key resources, and storage account are ignored because they are outside this template's managed resource set.

![What-if output predicting no changes to the three network resources and ignoring ten other resources](../evidence/week-04/4.3.3-bicep-what-if-no-changes.png)

This result supports agreement between the template and the compared network resources at that time. It does not establish that the entire environment can be rebuilt from this file. No deployment was required for the validation exercise. Before any future deployment, repeat what-if and review subnet and outbound connectivity changes in particular.

## 6. Administrative Results and Closeout

| Area | Evidence-based result |
|---|---|
| Monitoring | CPU and network metrics reviewed for both VMs |
| Audit trail | Administrative Activity Log export reached Storage |
| Alerting | CPU rule enabled; email verified; sample delivery remains unconfirmed |
| Cost management | Actual and forecast spending reviewed; budget email received |
| Automation | Network template compiled, validated, and compared using what-if |

The lab demonstrates Azure administration across resource governance, network security, Linux compute, monitoring, and cost awareness. The application and database provide realistic traffic for the infrastructure exercises.

**Operational closeout remains pending:** preserve any needed PostgreSQL data and exported logs, review the resource inventory, and record which resources are retained or removed. Resource cleanup has not been demonstrated. The existing evidence must not be read as confirmation that Azure resources are stopped or deleted.

The final cleanup review should include the VMs and their disks, public IPs, any NAT Gateway, Storage, and monitoring resources. Activity Log export was configured at subscription scope, so its diagnostic setting also needs review when its storage destination is retired.

[Back to project overview](../README.md)
