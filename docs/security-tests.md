# Security Tests - Web and Private Workloads

## Scope

Record the permitted and blocked paths tested during [Week 3](week-03-workloads.md). Results describe the configuration at the time of each capture.

## 1. SSH from the Authorized Network

From the administrator's usual network, tested TCP connectivity to the web VM's public SSH port:

```powershell
$webIp = "<WEB_VM_PUBLIC_IP>"
Test-NetConnection -ComputerName $webIp -Port 22
```

**Expected:** connection allowed. **Observed:** `TcpTestSucceeded: True`.

![Successful TCP connection to port 22 from the authorized network](../evidence/week-03/3.3.1-ssh-authorized-source-allowed.png)

This verifies TCP reachability to the SSH port, not SSH authentication or a successful shell login.

## 2. HTTP Allowed and SSH Blocked from an Alternate Network

Changed to an alternate Internet connection without updating the authorized SSH source in the NSG, then opened new TCP connections:

```powershell
Test-NetConnection -ComputerName $webIp -Port 80
Test-NetConnection -ComputerName $webIp -Port 22
```

**Expected:** HTTP allowed and SSH blocked. **Observed:** port 80 returned `True`; port 22 returned `False`.

![Alternate network test showing HTTP reachable and the SSH TCP connection failing](../evidence/week-03/3.3.2-ssh-unauthorized-source-blocked.png)

Successful HTTP connectivity provides a control showing that the VM was reachable from that network. The screenshot shows local client addresses, not the public source addresses seen by Azure. The SSH failure is consistent with the configured source restriction; a client timeout alone does not identify the precise filtering device.

## 3. Private Database Access Allowed

From `vm-web`, connected to `10.0.2.4` with `psql` using the `lab_app` login and queried `labdb.public.projects`.

**Expected:** the PostgreSQL exception permits the connection. **Observed:** the query returned one project row. See the [SQL result](../evidence/week-03/3.4.4-postgresql-query-from-web.png) and [NSG rule](../evidence/week-03/3.4.2-private-nsg-postgresql-rule.png).

## 4. Unapproved Private Port Blocked

Started a temporary HTTP server on `vm-app`:

```bash
python3 -m http.server 8080 --bind 10.0.2.4
```

The server log records a local request from `10.0.2.4` with HTTP status **200**. From `vm-web`, attempted the same private endpoint:

```bash
hostname
curl -v --connect-timeout 5 --max-time 10 http://10.0.2.4:8080/
```

**Expected:** the web-to-private deny covers TCP 8080. **Observed:** `curl` exited with error **28** after the connection timed out, while the local service had responded.

![Private HTTP server recording a local 200 response while vm-web times out on port 8080](../evidence/week-03/3.4.6-private-port-8080-blocked-from-web.png)

The result is consistent with the explicit deny at priority 300, below the permitted SSH and PostgreSQL exceptions. The capture demonstrates the tested path rather than proving the behavior of every private port. The temporary server should be stopped after testing; its shutdown is not shown in the evidence.

## Evidence Limits

These are point-in-time checks. The screenshots do not establish HTTPS, database role least privilege, or the results of a complete network audit. Backup and final cleanup are tracked separately during project closeout.

[Back to Week 3](week-03-workloads.md)
