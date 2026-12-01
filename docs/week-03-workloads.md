# Week 3 - Linux Workloads, PostgreSQL, and Security Tests

## Objective

Deploy a Linux web workload on the segmented network from [Week 2](week-02-networking.md), connect it to a private database, and verify both permitted and blocked traffic.

## 1. Web VM Deployment

Deployed **`vm-web`** in **`rg-az104-lab`**. The deployment completed successfully and includes the VM, its network interface, and a public IP resource for the HTTP demonstration.

The web VM uses Ubuntu Server 24.04 LTS on `subnet-web` (`10.0.1.0/24`). Its private address, `10.0.1.4`, is used for communication with the database tier.

![Successful deployment of vm-web, its network interface, and public IP resource](../screenshots/3.1-web-vm-deployment.png)

## 2. Nginx Service

Installed Nginx and checked its service state over an SSH session:

```bash
sudo systemctl status nginx --no-pager
```

The output shows **`active (running)`** and **`enabled`**, confirming that Nginx was running and configured to start at boot at the time of the check.

![Nginx service enabled and active on vm-web](../screenshots/3.2-nginx-service-status.png)

## 3. Web Page

Published a custom lab page describing the VM, network segmentation, and access controls. The page provides a visible application response for the HTTP demonstration; the TCP connectivity checks are recorded separately in the security test section.

![Custom Azure Infrastructure Lab page served by the web workload](../screenshots/3.3-http-web-page.png)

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

![Private NSG association and inbound rules, including the PostgreSQL exception at priority 250](../screenshots/3.4.2-private-nsg-postgresql-rule.png)

### Database Query from the Web VM

From `vm-web`, queried the private PostgreSQL server using a password prompt:

```bash
psql -h 10.0.2.4 -U lab_app -d labdb -W \
  -c "SELECT id, name FROM public.projects;"
```

The result contains one project row, confirming a successful connection, database login, and read operation from the web VM at the time of the test.

![Successful PostgreSQL query from vm-web to the private database returning one project row](../screenshots/3.4.4-postgresql-query-from-web.png)

### Application Response

Opened `/api/projects` in the browser and received the same project ID and name as JSON:

```json
[{"id":1,"name":"Azure Secure Infrastructure Lab"}]
```

This complements the direct SQL test with an application response. The screenshot shows the endpoint output; it does not expose the application's source code or connection configuration.

![Public API endpoint returning the lab project record as JSON](../screenshots/3.4.5-api-projects-browser.png)

A separate [PostgreSQL session check](../screenshots/3.4.3-postgresql-session-check.png) returned `0 rows` for `lab_app`. It records no matching session at that instant and is not used as evidence of an active application connection.

[Back to project overview](../README.md)
