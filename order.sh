#!/usr/bin/env bash
# Start one execution with the order you pass, wait for it, and print the result.
# Usage: ./order.sh '{"orderId":"A-1","item":"llama-plush","quantity":2}'
set -euo pipefail
SM=arn:aws:states:us-east-1:000000000000:stateMachine:order-workflow
EX=$(aws stepfunctions start-execution --state-machine-arn "$SM" \
  --input "$1" --query executionArn --output text)
while [ "$(aws stepfunctions describe-execution --execution-arn "$EX" \
  --query status --output text)" = RUNNING ]; do sleep 1; done
aws stepfunctions describe-execution --execution-arn "$EX" \
  --query '{status:status,output:output,error:error,cause:cause}'
