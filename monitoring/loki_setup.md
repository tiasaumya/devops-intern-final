# Loki setup

Logs flow like this: NGINX container (started by Nomad) -> Promtail -> Loki -> Grafana.

## Start the stack

The app must already be running in Nomad (see the main README).

```bash
docker compose -f monitoring/docker-compose.yaml up -d
docker compose -f monitoring/docker-compose.yaml ps
```

| Service | Version | Address |
|---|---|---|
| Loki | 3.6.11 | http://127.0.0.1:3100 |
| Promtail | 3.6.11 | not published |
| Grafana | 13.4.1 | http://127.0.0.1:3000 |

Grafana needs no login, and the Loki data source is created automatically.

Stop it with `docker compose -f monitoring/docker-compose.yaml down`.

## Labels

Promtail finds containers through the Docker socket and keeps only the Nomad nginx task.

| Label | Value | Taken from |
|---|---|---|
| job | nginx-app | fixed value |
| service | nginx-app | fixed value |
| container | nginx-<allocation id> | container name |
| nomad_alloc_id | 0167191e-856e-d1dc-6418-ab5239fcf968 | label set by Nomad |
| stream | stdout or stderr | Docker log stream |

Access logs are on stdout. Requests to /healthz are not logged.

## Generate test traffic

```bash
APP=$(docker port "$(docker ps -qf label=com.hashicorp.nomad.alloc_id)" 8080/tcp)
curl -s -o /dev/null "http://$APP/"
curl -s -o /dev/null "http://$APP/missing-page"
curl -s -o /dev/null "http://$APP/admin"
```

## LogQL queries

In Grafana, open Explore, choose Loki and switch to Code mode.

All access logs:

```logql
{job="nginx-app", stream="stdout"} |= "HTTP/1.1"
```

Requests that did not return 200:

```logql
{job="nginx-app", stream="stdout"} | pattern `<ip> - - [<_>] "<method> <path> <_>" <status> <_>` | status != 200
```

Sample result:

```text
172.17.0.1 - - [31/Dec/2026:06:45:27 +0000] "GET /admin HTTP/1.1" 404 146 "-" "curl/8.7.1"
172.17.0.1 - - [31/Dec/2026:06:44:46 +0000] "GET /favicon.ico HTTP/1.1" 404 146 "-" "curl/8.7.1"
172.17.0.1 - - [31/Dec/2026:06:45:27 +0000] "GET /missing-page HTTP/1.1" 404 146 "-" "curl/8.7.1"
```

Requests counted by status over 30 minutes:

```logql
sum by (status) (count_over_time({job="nginx-app", stream="stdout"} | pattern `<ip> - - [<_>] "<method> <path> <_>" <status> <_>` [30m]))
```

Result:

```text
status=? count=16
status=200 count=8
status=404 count=8
```

![Grafana Explore showing non-200 requests](../docs/screenshots/task6-grafana-explore.png)

## Problems and fixes

- **Loki returned "no space left on device".** The Docker virtual disk (7.8 GB) was full.
  Containers were running, but queries failed. Confirmed with
  `docker run --rm nginx:1.30-alpine-slim df -h /`, then increased the disk size in
  Docker Desktop settings (Resources) and started the stack again.

## Note

Promtail reached end of life in March 2026. It is used here because the assessment asks
for it. Grafana Alloy is its replacement.
