#!/usr/bin/env bash
docker compose -p lab09 down -v >/dev/null 2>&1 || true
docker ps -aq --filter label=com.docker.compose.project=lab09 | xargs -r docker rm -f >/dev/null
