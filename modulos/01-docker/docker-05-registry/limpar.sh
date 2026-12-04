#!/usr/bin/env bash
docker rm -f lab-registry >/dev/null 2>&1 || true
docker volume rm lab-registry-dados >/dev/null 2>&1 || true
docker rmi localhost:5000/lab/api:1.0 localhost:5000/lab/api:estavel >/dev/null 2>&1 || true
