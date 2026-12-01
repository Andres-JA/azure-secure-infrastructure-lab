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

[Back to project overview](../README.md)
