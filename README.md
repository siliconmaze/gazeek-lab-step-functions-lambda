# Step Functions and Lambda tutorial, locally with AWS Emulator

A small order workflow: an AWS Step Functions state machine calls a Python AWS Lambda function, then ships the
order or stops with a clear reason. It runs on your own machine with [AWS Emulator](https://github.com/aws/aws-emulator),
AWS's local emulator of its APIs: no AWS account, no bill.

The full walkthrough, with every output explained: **https://gazeek.com/blog/step-functions-lambda-tutorial-aws-emulator**

Tested on 17 Dec 2026 with AWS Emulator 1.0.1299, Docker 29.2.1 and AWS CLI 2.39.3 on an Apple silicon Mac.

![The order workflow](workflow.png)

## What's here

| File | What it is |
|---|---|
| `check_stock.py` | The Lambda function: is the item in stock? |
| `state-machine.json` | The state machine: CheckStock (with Retry and Catch), InStock?, Ship, OutOfStock, BadOrder |
| `trust-lambda.json`, `trust-states.json` | Who may use each role: Lambda, and Step Functions |
| `invoke-policy.json` | The workflow's one permission: `lambda:InvokeFunction` on `check-stock` |
| `run.sh` | Creates both roles, the function and the state machine |
| `order.sh` | Starts a run with an order, waits, prints the result |
| `emulator.env` | Points the AWS CLI at the emulator |
| `emulator/Dockerfile`, `emulator/start.sh` | Builds and starts AWS Emulator in Docker |

## Run it

You need Docker, AWS CLI v2 and `zip`.

```bash
# Terminal 1: build and start the emulator (on Intel/AMD, change aarch64 to x86_64 in emulator/Dockerfile)
docker build -t aws-emulator emulator
./emulator/start.sh

# Terminal 2: build the workflow and send orders
source emulator.env
aws sts get-caller-identity --query Account --output text   # 000000000000 = the emulator
./run.sh
./order.sh '{"orderId":"A-1","item":"llama-plush","quantity":2}'    # SUCCEEDED, SHIPPED
./order.sh '{"orderId":"A-2","item":"space-helmet","quantity":1}'   # FAILED, OutOfStock
./order.sh '{"orderId":"A-3","quantity":1}'                         # FAILED, BadOrder (Catch)
```

Break it on purpose: delete the workflow's permission and watch Retry, then Catch.

```bash
aws iam delete-role-policy --role-name order-workflow-role --policy-name invoke-check-stock
./order.sh '{"orderId":"A-4","item":"llama-plush","quantity":1}'    # three tries, then BadOrder
aws iam put-role-policy --role-name order-workflow-role \
  --policy-name invoke-check-stock --policy-document file://invoke-policy.json
```

Everything lives in the emulator's memory: stop it (Ctrl+C) and start it again for a clean slate, then
`source emulator.env` again, because it writes new keys on each start.

## On real AWS

The same files work on AWS: replace `000000000000` with your account number in `run.sh`, `order.sh` and
`invoke-policy.json`, and use a shell that isn't pointed at the emulator. AWS says not to use the emulator to test
security, so check permissions on AWS too.

## License

MIT No Attribution. Made by [Gazeek](https://gazeek.com), hands-on cloud and Kubernetes labs.
