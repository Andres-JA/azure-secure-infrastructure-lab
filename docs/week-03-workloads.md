# Week 3 - Linux Workloads, PostgreSQL, and Security Tests

## Objective

Deploy a Linux web workload on the segmented network from [Week 2](week-02-networking.md), connect it to a private database, and verify both permitted and blocked traffic.

## 1. Web VM Deployment

Deployed **`vm-web`** in **`rg-az104-lab`**. The deployment completed successfully and includes the VM, its network interface, and a public IP resource for the HTTP demonstration.

The web VM uses Ubuntu Server 24.04 LTS on `subnet-web` (`10.0.1.0/24`). Its private address, `10.0.1.4`, is used for communication with the database tier.

![Successful deployment of vm-web, its network interface, and public IP resource](../evidence/week-03/3.1-web-vm-deployment.png)

## 2. Nginx Service

Installed Nginx and checked its service state over an SSH session:

```bash
sudo systemctl status nginx --no-pager
```

The output shows **`active (running)`** and **`enabled`**, confirming that Nginx was running and configured to start at boot at the time of the check.

![Nginx service enabled and active on vm-web](../evidence/week-03/3.2-nginx-service-status.png)

## 3. Web Page

Published a custom lab page describing the VM, network segmentation, and access controls. The page provides a visible application response for the HTTP demonstration; the TCP connectivity checks are recorded separately in the security test section.

![Custom Azure Infrastructure Lab page served by the web workload](../evidence/week-03/3.3-http-web-page.png)

## 4. Private PostgreSQL Workload

Expanded the original temporary private VM exercise into a database tier. **`vm-app`** runs PostgreSQL in `snet-private`, without a public IP. The web/application tier accesses the database through its private address.

| Component | Configuration | Role |
|---|---|---|
| Web/application VM | `vm-web`, `10.0.1.4` | Nginx and the Flask/Gunicorn application |
| Private VM | `vm-app`, `10.0.2.4` | PostgreSQL database server |
| Database | `labdb` | Stores the lab's project record |
| Database login | `lab_app` | Login used for the demonstrated query |
| Public endpoint | `/api/projects` over HTTP | Returns the project data as JSON |

The application flow is **browser → Nginx → Flask/Gunicorn → private PostgreSQL**. Database credentials are not included in the evidence or this document.

### NSG Exception for Database Access

The VM network settings confirm that **`nsg-private` is attached to `snet-private`**. Added a database exception to the initial Week 2 policy:

| Priority | Rule | Source | Destination | Protocol / port | Action |
|---|---|---|---|---|---|
| 200 | `Allow-Web-To-Private-SSH` | `10.0.1.0/24` | `10.0.2.0/24` | TCP 22 | Allow |
| 250 | `Allow-Web-To-PostgreSQL` | `10.0.1.4/32` | `10.0.2.4/32` | TCP 5432 | Allow |
| 300 | `Deny-Web-To-Private` | `10.0.1.0/24` | `10.0.2.0/24` | Any | Deny |

The database exception matches before the broader deny. Restricting it to the two VM addresses permits the demonstrated database connection while keeping other web-to-private ports blocked. The SSH exception remains broader, at subnet scope.

![Private NSG association and inbound rules, including the PostgreSQL exception at priority 250](../evidence/week-03/3.4.2-private-nsg-postgresql-rule.png)

### Database Query from the Web VM

From `vm-web`, queried the private PostgreSQL server using a password prompt:

```bash
psql -h 10.0.2.4 -U lab_app -d labdb -W \
  -c "SELECT id, name FROM public.projects;"
```

The result contains one project row, confirming a successful connection, database login, and read operation from the web VM at the time of the test.

![Successful PostgreSQL query from vm-web to the private database returning one project row](../evidence/week-03/3.4.4-postgresql-query-from-web.png)

### Application Response

Opened `/api/projects` in the browser and received the same project ID and name as JSON:

```json
[{"id":1,"name":"Azure Secure Infrastructure Lab"}]
```

This complements the direct SQL test with an application response. The screenshot shows the endpoint output; it does not expose the application's source code or connection configuration.

![Public API endpoint returning the lab project record as JSON](../evidence/week-03/3.4.5-api-projects-browser.png)

A separate [PostgreSQL session check](../evidence/week-03/3.4.3-postgresql-session-check.png) returned `0 rows` for `lab_app`. It records no matching session at that instant and is not used as evidence of an active application connection.

## 5. Positive and Negative Security Tests

Tested permitted connections and deliberate access failures to check the behavior of the network policy:

| Connection | Expected | Observed |
|---|---|---|
| Authorized network → web VM, TCP 22 | Allow | `TcpTestSucceeded: True` |
| Alternate network → web VM, TCP 80 | Allow | `TcpTestSucceeded: True` |
| Alternate network → web VM, TCP 22 | Block | `TcpTestSucceeded: False` |
| Web VM → private PostgreSQL | Allow | SQL query returned one row |
| Web VM → private VM, TCP 8080 | Block | Connection timed out |

For the private-port test, a temporary HTTP server on `vm-app` recorded a local request with status **200**, while the request from `vm-web` timed out. This control helps distinguish a blocked network path from a service that was never started.

The [security test record](security-tests.md) contains the commands, screenshots, and interpretation of these results. These checks validate the tested paths; they do not establish isolation from every possible source or port.

## Results and Skills Demonstrated

| Result | Skill demonstrated |
|---|---|
| Web VM deployed and Nginx running | Linux workload deployment and service verification |
| Private PostgreSQL queried from the web VM | Private networking and database connectivity |
| Narrow PostgreSQL NSG exception added | Access control through explicit network rules |
| Public API returned the project record | Application connectivity troubleshooting |
| Allowed and blocked paths tested | Security validation with positive and negative controls |

**Status:** workload deployment and the recorded connectivity tests are documented. The application is a test workload for Azure administration; publishing its source, service configurations, and database setup scripts is outside the project scope. Database role privileges and the SSH jump method are not established by these screenshots.

The private VM now holds PostgreSQL rather than serving only as a disposable test VM. Final backup and resource cleanup remain part of the project closeout; this document does not claim that the VMs or their associated resources have been removed.

[Back to project overview](../README.md)
