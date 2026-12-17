#!/usr/bin/env bash
# Build the order workflow on AWS Emulator: a Lambda function and a Step Functions state machine.
# Run it in a terminal where you sourced emulator.env.
set -euo pipefail
ACCOUNT=000000000000
REGION=us-east-1

# 1. A role for the function, allowed to write its logs
aws iam create-role --role-name check-stock-role \
  --assume-role-policy-document file://trust-lambda.json >/dev/null
aws iam attach-role-policy --role-name check-stock-role \
  --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole

# 2. The function
zip -q function.zip check_stock.py
aws lambda create-function --function-name check-stock \
  --runtime python3.13 --handler check_stock.handler \
  --zip-file fileb://function.zip \
  --role arn:aws:iam::$ACCOUNT:role/check-stock-role >/dev/null
aws lambda wait function-active-v2 --function-name check-stock

# 3. A role for the workflow, allowed to call the function
aws iam create-role --role-name order-workflow-role \
  --assume-role-policy-document file://trust-states.json >/dev/null
aws iam put-role-policy --role-name order-workflow-role \
  --policy-name invoke-check-stock --policy-document file://invoke-policy.json

# 4. The state machine
aws stepfunctions create-state-machine --name order-workflow \
  --definition file://state-machine.json \
  --role-arn arn:aws:iam::$ACCOUNT:role/order-workflow-role \
  --query stateMachineArn --output text
