# Week 4 - Monitoring, Automation, and Project Closeout

## Objective and Progress

Observe the deployed workloads, retain administrative activity logs, configure a CPU notification rule, and prepare the lab for reproducible management and final cleanup.

**Status: In progress.** This first update documents monitoring, Activity Log export, and the CPU alert. Cost analysis, Bicep validation details, backup, and cleanup will be covered in the next update.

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

## Remaining Closeout Work

- Document the cost analysis and distinguish actual spending from forecast values.
- Explain the scope of Bicep and its successful validation and no-change what-if result.
- Preserve the application configuration and database backup before resource cleanup.
- Record which resources are removed or retained and the final project status.

[Back to project overview](../README.md)
