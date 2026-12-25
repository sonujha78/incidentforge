#!/usr/bin/env bash
cd "$(dirname "$0")/../.."
FAIL_ORDERS=1 make deploy TAG=$(git rev-parse origin/main)
