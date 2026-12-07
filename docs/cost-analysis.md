# Cost Analysis - Azure Secure Infrastructure Lab

## Scope and Reporting Period

This report uses the Cost Analysis screenshot collected during the November 30, 2026 lab session. The selected period is **November 2026**, the scope is **`rg-az104-lab`**, the grouping is **Service name**, and the chart uses **Accumulated** granularity in **USD**.

The figures describe the saved view. They are not a current subscription balance or a final billing statement.

## Actual Cost, Forecast, and Budget

| Measure | USD | Interpretation |
|---|---:|---|
| Actual cost shown | 5.95 | Accumulated cost available in the captured view |
| Forecast shown | 6.81 | Azure's projected cost for the selected period |
| Monthly lab budget | 10.00 | Notification reference configured for the lab |
| Forecast minus actual | 0.86 | Difference between the two values shown |

The actual value represents **59.5%** of the budget; the forecast represents **68.1%**. Both were below USD 10 in the saved evidence. The budget is a spending-awareness mechanism, not an automatic cap.

![November 2026 resource group cost analysis showing USD 5.95 actual cost and USD 6.81 forecast](../evidence/week-04/4.2-azure-cost-analysis.png)

No separate pre-deployment pricing estimate was preserved. The USD 10 budget should therefore not be presented as an estimate of the expected bill. The forecast is also not evidence of the amount ultimately billed.

## Services in the Cost View

The chart legend includes the following service categories. Exact per-service values are not readable from this screenshot, so no numerical breakdown is inferred.

| Service category | Connection to the lab |
|---|---|
| Storage | Managed disks and the storage account used for Activity Log archival |
| NAT Gateway | An outbound networking resource appearing in the cost history |
| Virtual Network | Networking charges shown under this service category |
| Bandwidth | Data transfer category included in the view |
| Virtual Machines | Compute category included in the view |

The resource group's inventory and detailed cost export would be needed to attribute each amount precisely. A category in the legend does not by itself establish a nonzero amount for every listed service.

NAT Gateway appears in the historical costs but is not defined in `main.bicep`. That difference is important when describing the template's scope: it automates the VNet and NSGs, not the complete billed environment. The cost view does not establish whether the gateway is still present or associated with a subnet.

## Budget Notification Evidence

The email for **`budget-az104-lab`** records an evaluated value of **USD 5.00**, a total budget of **USD 10.00**, and a notification threshold of **USD 5.00**. It was generated on **November 28, 2026 at 19:33 UTC** (14:33 in Ecuador).

![Budget notification received at the USD 5 threshold of the USD 10 monthly budget](../evidence/week-04/4.2.1-budget-50-percent-email-notification.jpeg)

This confirms receipt of the **50% budget notification**. It does not establish delivery of the 80% or 100% notifications. The Cost Analysis screenshot displays `BUDGET: NONE`; the email independently establishes that a budget notification was received, without explaining why that particular chart did not display a linked budget.

## Monitoring Estimate and Cost Decisions

At CPU rule creation, the portal displayed an estimate of **USD 0.10/month** for the metric alert. This is a separate creation-time estimate, not a measured charge to add to the USD 5.95 total.

The administration approach uses a dedicated resource group, ownership tags, and budget thresholds to make resources and spending easier to review. Small Linux VMs support the exercises, while the captured CPU metrics help show the low utilization of the tested workload during that interval.

Before closing the lab, review retained VMs, disks, public IPs, NAT Gateway, Storage, and monitoring resources. Preserve needed database data and logs first. No cost savings from shutdown or deletion are claimed because a final cleanup record and post-cleanup cost view are not available.

## Findings

- The captured actual cost and forecast were below the configured monthly budget.
- A real budget notification was received at the 50% threshold.
- Historical networking and storage costs must be considered alongside compute.
- Final spending and the resource cleanup outcome remain unverified by this evidence.

[Week 4 administration record](week-04-monitoring.md) · [Project overview](../README.md)
