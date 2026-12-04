#!/usr/bin/env bash
if [ -f compose.yaml ] || [ -f docker-compose.yml ]; then
  docker compose -p lab08 down -v >/dev/null 2>&1 || true
fi
docker ps -aq --filter label=com.docker.compose.project=lab08 | xargs -r docker rm -f >/dev/null
docker volume ls -q --filter label=com.docker.compose.project=lab08 | xargs -r docker volume rm >/dev/null
docker network rm lab08_default >/dev/null 2>&1 || true
