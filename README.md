# DevOps Intern Final Assessment

Author: Saumya Tripathi 

[![CI](https://github.com/tiasaumya/devops-intern-final/actions/workflows/ci.yml/badge.svg)](https://github.com/tiasaumya/devops-intern-final/actions/workflows/ci.yml)

## Credits
App source adapted from https://github.com/ameyrupji-k8s/k8s-docker-nginx-static-html-demo (GPL-3.0, see app/LICENSE).

## Task 2: Linux scripting

Both scripts use Bash, because some older sh shells do not support pipefail.

```console
$ ./scripts/sysinfo.sh
User:          archit
Effective UID: 501
Hostname:      MacBookPro
Kernel:        27.0.0
Date:          2026-12-30T14:02:23-0500

Disk usage:
Filesystem        Size    Used   Avail Capacity iused ifree %iused  Mounted on
/dev/disk3s1s1   228Gi    13Gi   110Gi    11%    484k  1.2G    0%   /
devfs            210Ki   210Ki     0Bi   100%     728     0  100%   /dev
/dev/disk3s6     228Gi   9.0Gi   110Gi     8%       9  1.2G    0%   /System/Volumes/VM
/dev/disk3s2     228Gi    10Gi   110Gi     9%    1.0k  1.2G    0%   /System/Volumes/Preboot
/dev/disk3s4     228Gi    83Mi   110Gi     1%     146  1.2G    0%   /System/Volumes/Update
/dev/disk1s2     500Mi   6.0Mi   478Mi     2%       3  4.9M    0%   /System/Volumes/xarts
/dev/disk1s1     500Mi   6.0Mi   478Mi     2%      31  4.9M    0%   /System/Volumes/iSCPreboot
/dev/disk1s3     500Mi   5.6Mi   478Mi     2%      53  4.9M    0%   /System/Volumes/Hardware
/dev/disk3s5     228Gi    85Gi   110Gi    44%    1.1M  1.2G    0%   /System/Volumes/Data
map auto_home      0Bi     0Bi     0Bi   100%       0     0     -   /System/Volumes/Data/home
/dev/disk4s1     840Mi   553Mi   288Mi    66%    1.6k  4.3G    0%   /Volumes/Flow-v1.6.1400
/dev/disk5s1     990Mi   733Mi   257Mi    75%     689  4.3G    0%   /Volumes/Claude
/dev/disk6s2      67Mi    67Mi     0Bi   100%      45  4.3G    0%   /Volumes/JDownloader 2

Memory usage:
Mach Virtual Memory Statistics: (page size of 16384 bytes)
Pages free:                                     4106.
Pages active:                                  85618.
Pages inactive:                                81237.
Pages speculative:                              3752.
Pages throttled:                                   0.
Pages wired down:                             104537.
Pages purgeable:                                  66.
"Translation faults":                     1437252545.
Pages copy-on-write:                        10893019.
Pages zero filled:                         370788591.
Pages reactivated:                         627714783.
Pages purged:                               41109778.
File-backed pages:                             62644.
Anonymous pages:                              107963.
Pages stored in compressor:                   446596.
Pages occupied by compressor:                 209367.
Decompressions:                            678010738.
Compressions:                              729174865.
Pageins:                                    85992402.
Pageouts:                                     805373.
Swapins:                                    10971471.
Swapouts:                                   12853059.

Docker daemon: not running

$ ./scripts/healthcheck.sh https://example.com
OK: https://example.com returned HTTP 200
$ ./scripts/healthcheck.sh
FAIL: could not connect to http://localhost:8080
exit code: 1
```

## Task 3: Containerisation

```console
$ docker build --build-arg BUILD_SHA=$(git rev-parse --short HEAD) -t nginx-app:1.0.0 app
$ docker run -d --name nginx-app -p 8080:8080 nginx-app:1.0.0
$ docker images nginx-app
IMAGE             ID             DISK USAGE   CONTENT SIZE   EXTRA
nginx-app:1.0.0   3902f1aab465         19MB             0B   U    
$ curl -i http://localhost:8080/
HTTP/1.1 200 OK
Server: nginx
Date: Thu, 31 Dec 2026 05:04:49 GMT
Content-Type: text/html
Content-Length: 221
Last-Modified: Thu, 31 Dec 2026 05:01:31 GMT
Connection: keep-alive
ETag: "6b35e1ab-dd"
Accept-Ranges: bytes

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>DevOps Intern Final</title>
</head>
<body>
  <h1>Saumya Tripathi</h1>
  <p>Assessment date: 2026-12-29</p>
  <p>Build: 1556843</p>
</body>
</html>
$ curl -i http://localhost:8080/healthz
HTTP/1.1 200 OK
Server: nginx
Date: Thu, 31 Dec 2026 05:04:49 GMT
Content-Type: text/plain
Content-Length: 3
Connection: keep-alive

ok
```

![Application in the browser](docs/screenshots/task3-browser.png)

## Task 1: Source control
![Merged pull request](docs/screenshots/task1-merged-pr.png)

## Task 4: Continuous integration

The pipeline runs lint, build, test and publish. Publish runs only on pushes to main.

```console
$ gh run view 52909507447

✓ main CI · 52909507447
Triggered via push about 5 minutes ago

JOBS
✓ lint in 7s (ID 163803279641)
✓ build in 9s (ID 163803335471)
✓ test in 6s (ID 163803403138)
✓ publish in 15s (ID 163803455691)

ARTIFACTS
image

For more information about a job, try: gh run view --job=<job-id>
View this run on GitHub: https://github.com/tiasaumya/devops-intern-final/actions/runs/52909507447
$ docker pull --platform linux/amd64 ghcr.io/tiasaumya/devops-intern-final:latest
latest: Pulling from tiasaumya/devops-intern-final
Digest: sha256:d6792cadd68c4fca25bdfcd5e93767c4e5cb7804f0034cf582586f2c4c098907
Status: Image is up to date for ghcr.io/tiasaumya/devops-intern-final:latest
ghcr.io/tiasaumya/devops-intern-final:latest
```

![Green pipeline](docs/screenshots/task4-pipeline.png)

![Published image](docs/screenshots/task4-package.png)

## Task 5: Orchestration with Nomad

Run Consul and Nomad in separate terminals:

```bash
consul agent -dev
DOCKER_HOST="unix://$HOME/.docker/run/docker.sock" nomad agent -dev
```

Resources are 100 MHz CPU and 64 MB memory, as specified.

```console
# saved output of: nomad job validate, plan and run nomad/nginx-app.nomad.hcl
Job validation successful
+ Job: "nginx-app"
+ Task Group: "web" (1 create)
  + Task: "nginx" (forces create)

Scheduler dry-run:
- All tasks successfully allocated.

Job Modify Index: 0
To submit the job with version verification run:

nomad job run -check-index 0 nomad/nginx-app.nomad.hcl

When running the job with the check-index flag, the job will only be run if the
job modify index given matches the server-side version. If the index has
changed, another user has modified the job and the plan's results are
potentially invalid.
==> 2026-12-31T01:27:14-05:00: Monitoring evaluation "e0127b75"
    2026-12-31T01:27:14-05:00: Evaluation triggered by job "nginx-app"
    2026-12-31T01:27:14-05:00: Evaluation within deployment: "75209b1b"
    2026-12-31T01:27:14-05:00: Allocation "0167191e" created: node "f962f6b6", group "web"
    2026-12-31T01:27:14-05:00: Evaluation status changed: "pending" -> "complete"
==> 2026-12-31T01:27:14-05:00: Evaluation "e0127b75" finished with status "complete"
==> 2026-12-31T01:27:14-05:00: Monitoring deployment "75209b1b"
    
2026-12-31T01:27:14-05:00
ID          = 75209b1b
Job ID      = nginx-app
Job Version = 0
Status      = running
Description = Deployment is running

Deployed
Task Group  Auto Revert  Desired  Placed  Healthy  Unhealthy  Progress Deadline
web         true         1        1       0        0          2026-12-31T01:37:14-05:00
$ nomad job status nginx-app
ID            = nginx-app
Name          = nginx-app
Submit Date   = 2026-12-31T01:27:14-05:00
Type          = service
Priority      = 50
Datacenters   = dc1
Namespace     = default
Node Pool     = default
Status        = running
Periodic      = false
Parameterized = false

Summary
Task Group  Queued  Starting  Running  Failed  Complete  Lost  Unknown
web         0       0         1        0       0         0     0

Latest Deployment
ID          = 75209b1b
Status      = successful
Description = Deployment completed successfully

Deployed
Task Group  Auto Revert  Desired  Placed  Healthy  Unhealthy  Progress Deadline
web         true         1        1       1        0          2026-12-31T01:37:31-05:00

Allocations
ID        Node ID   Task Group  Version  Desired  Status   Created    Modified
0167191e  f962f6b6  web         0        run      running  5m13s ago  4m56s ago
$ curl -s "http://127.0.0.1:8500/v1/health/checks/nginx-app?pretty"
[
    {
        "Node": "MacBookPro",
        "CheckID": "_nomad-check-7e6c18120e85b6b19a746e3c55bf790b228bdf43b8d6a5495667dca27c0cd674",
        "Name": "service: \"nginx-app\" check",
        "Status": "passing",
        "Notes": "",
        "Output": "HTTP GET http://127.0.0.1:31529/healthz: 200 OK Output: ok\n",
        "ServiceID": "_nomad-task-0167191e-856e-d1dc-6418-ab5239fcf968-group-web-nginx-app-http",
        "ServiceName": "nginx-app",
        "ServiceTags": [],
        "Type": "http",
        "Interval": "10s",
        "Timeout": "2s",
        "ExposedPort": 0,
        "Definition": {},
        "CreateIndex": 48,
        "ModifyIndex": 49
    }
]

```

![Healthy Nomad job](docs/screenshots/task5-nomad.png)
