#!/usr/bin/env bash
docker rm -f lab-api lab-cliente lab-intruso >/dev/null 2>&1 || true
docker network rm lab-rede >/dev/null 2>&1 || true
