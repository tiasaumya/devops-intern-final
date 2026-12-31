# DevOps Intern Final Assessment

[![CI](https://github.com/tiasaumya/devops-intern-final/actions/workflows/ci.yml/badge.svg)](https://github.com/tiasaumya/devops-intern-final/actions/workflows/ci.yml)

**Name:** Saumya Tripathi  
**Submission date:** 2026-12-31

A small NGINX web page taken through a full pipeline: Git, shell scripts, Docker, GitHub Actions, HashiCorp Nomad and Grafana Loki.

## Architecture

```text
 source (GitHub)
      |  push / pull request
      v
 GitHub Actions:  lint -> build -> test -> publish (main only)
                                              |
                                              v
                                   ghcr.io container image
                                              |  pulled by tag
                                              v
 Consul  <--- registers, checks /healthz --- Nomad ---> NGINX container :8080
                                                              |  access logs
                                                              v
                                            Promtail -> Loki -> Grafana
```

| Path | Contents |
|---|---|
| `app/` | Dockerfile, NGINX configuration and web page |
| `scripts/` | `sysinfo.sh` and `healthcheck.sh` |
| `.github/workflows/` | CI pipeline |
| `nomad/` | Nomad job |
| `monitoring/` | Loki, Promtail and Grafana, with [setup notes](monitoring/loki_setup.md) |

## Prerequisites

| Tool | Version used |
|---|---|
| Docker Engine (Docker Desktop on macOS) | 29.10.2 |
| Docker Compose | 5.8.1 |
| Nomad | 2.1.1 |
| Consul | 2.1.0 |
| ShellCheck | 0.12.0 |
| Git | 2.54.0 |

`curl` is also needed. Tested on macOS with Apple silicon. Ports 3000, 3100, 4646 and 8500 must be free, and Docker must be running.

On macOS: `brew install shellcheck hashicorp/tap/nomad hashicorp/tap/consul`

## Quick Start

```bash
git clone https://github.com/tiasaumya/devops-intern-final.git
cd devops-intern-final
consul agent -dev > consul.log 2>&1 &
DOCKER_HOST="$(docker context inspect --format '{{.Endpoints.docker.Host}}')" nomad agent -dev > nomad.log 2>&1 &
sleep 15
nomad job run nomad/nginx-app.nomad.hcl
docker compose -f monitoring/docker-compose.yaml up -d
sleep 30
./scripts/healthcheck.sh "http://$(docker port "$(docker ps -qf label=com.hashicorp.nomad.alloc_id)" 8080/tcp)"
```

The last command prints `OK`. Then open Nomad at http://127.0.0.1:4646, Consul at http://127.0.0.1:8500 and Grafana at http://127.0.0.1:3000.

To stop everything:

```bash
nomad job stop -purge nginx-app
docker compose -f monitoring/docker-compose.yaml down
kill %2 %1
```

## Task 1: Source control

Each change was made on a `feature/*` branch with conventional commit messages and merged through a pull request.

```bash
git switch -c feature/<name>
git commit -m "feat: ..."
git push -u origin feature/<name>
gh pr create --base main
gh pr review --comment --body "..."
gh pr merge --merge --delete-branch
git tag -a v1.0.0 -m "Final assessment submission"
git push origin v1.0.0
```

Merged pull requests and history when this README was written:

```console
$ gh pr list --state merged
#1  feat: add nginx application  (feature/nginx-app)
#2  feat: add shell scripts  (feature/scripts)
#3  feat: containerise nginx application  (feature/docker)
#4  ci: add build pipeline  (feature/ci)
#5  feat: deploy with nomad  (feature/nomad)
#6  feat: add log aggregation with loki  (feature/monitoring)
$ git log --graph --oneline
*   6c5d7c6 Merge pull request #6 from tiasaumya/feature/monitoring
|\  
| * d0337fd fix: count only access log lines in status query
| * f28608d docs: record loki setup, queries and grafana screenshot
| * aeb33e5 feat: add compose stack for loki, promtail and grafana
| * a725b5a feat: collect nomad nginx logs with promtail
| * dbb4aee feat: add single-node loki configuration
|/  
*   f9c8ce2 Merge pull request #5 from tiasaumya/feature/nomad
|\  
| * 5e037ea feat: add nomad job for nginx app
| * da2453b docs: add task 4 pipeline evidence
|/  
*   3742cd7 Merge pull request #4 from tiasaumya/feature/ci
|\  
| * 85a386d ci: add lint, build, test and publish pipeline
|/  
*   63b76c4 Merge pull request #3 from tiasaumya/feature/docker
|\  
| * 43b8ecb docs: add task 1 and task 3 screenshots
| * fb802cd docs: add task 3 build and run evidence
| * 1556843 feat: harden Dockerfile and add nginx config
|/  
*   fffafe0 Merge pull request #2 from tiasaumya/feature/scripts
|\  
| * 77ac981 docs: add task 2 sample output
| * 4dc1afe feat: add sysinfo and healthcheck scripts
|/  
*   cd271a0 Merge pull request #1 from tiasaumya/feature/nginx-app
|\  
| * 2e51921 feat: show name, date and build id on page
| * 3768c63 feat: vendor nginx application source
|/  
* c75a904 docs: add initial README
* 7a188f6 chore: add gitignore
```

![Merged pull request](docs/screenshots/task1-merged-pr.png)

## Task 2: Linux scripting

Both scripts use Bash, because some older `sh` shells do not support `pipefail`.

```console
$ ./scripts/sysinfo.sh
User:          archit
Effective UID: 501
Hostname:      MacBookPro
Kernel:        27.0.0
Date:          2026-12-31T01:48:41-0500

Disk usage:
Filesystem        Size    Used   Avail Capacity iused ifree %iused  Mounted on
/dev/disk3s1s1   228Gi    13Gi   102Gi    12%    484k  1.1G    0%   /
devfs            216Ki   216Ki     0Bi   100%     746     0  100%   /dev
/dev/disk3s6     228Gi    12Gi   102Gi    11%      12  1.1G    0%   /System/Volumes/VM
/dev/disk3s2     228Gi    10Gi   102Gi    10%    1.0k  1.1G    0%   /System/Volumes/Preboot
/dev/disk3s4     228Gi    83Mi   102Gi     1%     145  1.1G    0%   /System/Volumes/Update
/dev/disk1s2     500Mi   6.0Mi   478Mi     2%       3  4.9M    0%   /System/Volumes/xarts
/dev/disk1s1     500Mi   6.0Mi   478Mi     2%      31  4.9M    0%   /System/Volumes/iSCPreboot
/dev/disk1s3     500Mi   5.6Mi   478Mi     2%      53  4.9M    0%   /System/Volumes/Hardware
/dev/disk3s5     228Gi    89Gi   102Gi    47%    1.1M  1.1G    0%   /System/Volumes/Data
map auto_home      0Bi     0Bi     0Bi   100%       0     0     -   /System/Volumes/Data/home
... (other mounted volumes omitted)

Memory usage:
Mach Virtual Memory Statistics: (page size of 16384 bytes)
Pages free:                                     3968.
Pages active:                                  76890.
Pages inactive:                                73264.
Pages speculative:                              2752.
Pages throttled:                                   0.
Pages wired down:                             116851.
Pages purgeable:                                2567.
"Translation faults":                     1534576091.
Pages copy-on-write:                        12034320.
Pages zero filled:                         394788751.
Pages reactivated:                         671313722.
Pages purged:                               47949964.
File-backed pages:                             58175.
Anonymous pages:                               94731.
Pages stored in compressor:                   405774.
Pages occupied by compressor:                 214892.
Decompressions:                            727639606.
Compressions:                              782547993.
Pageins:                                    92905619.
Pageouts:                                     842008.
Swapins:                                    12347391.
Swapouts:                                   14510898.

Docker daemon: running
$ ./scripts/healthcheck.sh http://127.0.0.1:31529
OK: http://127.0.0.1:31529 returned HTTP 200
$ ./scripts/healthcheck.sh http://localhost:1
FAIL: could not connect to http://localhost:1
exit code: 1
$ shellcheck scripts/*.sh && echo clean
clean
$ git ls-files -s scripts
100755 4111ccf00c40441e73dd04e4a0ecf824d082f9d4 0	scripts/healthcheck.sh
100755 79d2fdec91f125512b81ded25fa61aa8c0ee0267 0	scripts/sysinfo.sh
```

## Task 3: Containerisation

The image uses a pinned base, runs as the `nginx` user, listens on 8080, serves `/healthz` and shows the build ID on the page.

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

Remove the test container with `docker rm -f nginx-app`.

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

To deploy a different build: `nomad job run -var image_tag=<commit-sha> nomad/nginx-app.nomad.hcl`

## Task 6: Log aggregation

Promtail labels the logs with `job`, `service`, `container`, `nomad_alloc_id` and `stream`. Full notes are in [monitoring/loki_setup.md](monitoring/loki_setup.md).

```console
$ docker compose -f monitoring/docker-compose.yaml up -d
$ docker compose -f monitoring/docker-compose.yaml ps
SERVICE    IMAGE                     STATUS
grafana    grafana/grafana:13.4.1    Up 4 minutes
loki       grafana/loki:3.6.11       Up 4 minutes
promtail   grafana/promtail:3.6.11   Up 4 minutes
```

Requests that did not return 200:

```logql
{job="nginx-app", stream="stdout"} | pattern `<ip> - - [<_>] "<method> <path> <_>" <status> <_>` | status != 200
```

```text
172.17.0.1 - - [31/Dec/2026:06:45:27 +0000] "GET /missing-page HTTP/1.1" 404 146 "-" "curl/8.7.1"
172.17.0.1 - - [31/Dec/2026:06:44:46 +0000] "GET /missing-page HTTP/1.1" 404 146 "-" "curl/8.7.1"
172.17.0.1 - - [31/Dec/2026:06:42:07 +0000] "GET /missing-page HTTP/1.1" 404 146 "-" "curl/8.7.1"
172.17.0.1 - - [31/Dec/2026:06:44:46 +0000] "GET /favicon.ico HTTP/1.1" 404 146 "-" "curl/8.7.1"
```

![Grafana Explore showing non-200 requests](docs/screenshots/task6-grafana-explore.png)

## Troubleshooting

| Problem | Cause | Fix |
|---|---|---|
| The `docker` command crashed and no daemon ran | Docker Desktop 4.0.1 (2021) on macOS 27 | Installed a current Docker Desktop |
| `nomad job validate` failed: `Argument or block definition required` at line 1 | The word `hcl` was pasted as the first line of the job file | Deleted the line. The error's line and column pointed to it |
| Nomad could not place the job: `missing drivers` | Nomad looked for `/var/run/docker.sock`, but Docker Desktop's socket is under `~/.docker/run/` | Started Nomad with `DOCKER_HOST` set (found during a test run) |
| Loki queries failed: `no space left on device` | The 7.8 GB Docker virtual disk was full | Increased the disk size in Docker Desktop |

## Known limitations

- Nomad and Consul run in `-dev` mode: one node, no TLS or access control, and state is lost on restart.
- With one copy of the app, an update causes a short outage. Production needs two or more copies, or canary deployment.
- The image is built for `linux/amd64` only, so Apple silicon runs it by emulation.
- Deployment is manual, and the job defaults to a fixed commit SHA.
- Grafana has no login. Its port and Loki's are bound to `127.0.0.1`.
- Promtail has access to the Docker socket, which gives control of Docker.
- Loki keeps data on one local volume with no retention policy.
- Promtail reached end of life in March 2026; I would move to Grafana Alloy.
- The base image is pinned by tag and actions by major version. Digests and commit SHAs would be stricter.
- No optional extension was attempted.

## Credits

App source adapted from https://github.com/ameyrupji-k8s/k8s-docker-nginx-static-html-demo (GPL-3.0, see app/LICENSE).
