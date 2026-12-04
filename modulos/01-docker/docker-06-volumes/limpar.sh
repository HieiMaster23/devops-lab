#!/usr/bin/env bash
docker rm -f lab-contador lab-site >/dev/null 2>&1 || true
docker volume rm lab-dados >/dev/null 2>&1 || true
