<p align="center">
  <a href="https://gazeek.com"><strong>Gazeek</strong></a> · hands-on cloud and Kubernetes labs
</p>

# Step Functions and Lambda tutorial: build and test a workflow locally with AWS Emulator

[![Read the tutorial on Gazeek](https://img.shields.io/badge/Read%20the%20tutorial-gazeek.com-4f46e5)](https://gazeek.com/blog/step-functions-lambda-tutorial-aws-emulator)
[![Watch Llama Bites](https://img.shields.io/badge/Watch-Llama%20Bites-ff9900)](https://gazeek.com/training/llama-bites)
[![Tested](https://img.shields.io/badge/tested-17%20Dec%202026-16a34a)](#tested-with)
[![License: MIT-0](https://img.shields.io/badge/license-MIT--0-64748b)](LICENSE)

**Build a real AWS Step Functions workflow that calls a Python AWS Lambda function, then break it on purpose,
all on your laptop.** No AWS account, no bill: it runs on [AWS Emulator](https://github.com/aws/aws-emulator), AWS's
own local emulator of its APIs.

You'll learn the parts every production workflow needs:

- **Call Lambda from Step Functions** with the optimized integration, and why `OutputPath: $.Payload` matters
- **Give each service its own IAM role**, and see the `AccessDeniedException` you get when the workflow can't invoke
  the function
- **Branch with a Choice**, ship or reject the order
- **Retry** the Lambda service errors AWS recommends, and **Catch** everything else into a clean, named ending

**The full walkthrough, with every output explained:**
**[gazeek.com/blog/step-functions-lambda-tutorial-aws-emulator](https://gazeek.com/blog/step-functions-lambda-tutorial-aws-emulator)**

**The video:** Space Llama walks through it in *Llama Bites*, free at
**[gazeek.com/training/llama-bites](https://gazeek.com/training/llama-bites)**.

![The order workflow: an order starts the state machine, CheckStock calls the check-stock Lambda function, and the run ends in Ship, OutOfStock or BadOrder](workflow.png)

## Quick start

You need Docker, AWS CLI v2 and `zip`.

```bash
git clone https://github.com/siliconmaze/gazeek-lab-step-functions-lambda.git
cd gazeek-lab-step-functions-lambda

# Terminal 1: build and start the emulator (on Intel/AMD, change aarch64 to x86_64 in emulator/Dockerfile)
docker build -t aws-emulator emulator
./emulator/start.sh
```

```bash
# Terminal 2: build the workflow and send orders
source emulator.env
aws sts get-caller-identity --query Account --output text   # 000000000000 = the emulator, not AWS
./run.sh                                                    # roles, function, state machine: about 4 seconds
./order.sh '{"orderId":"A-1","item":"llama-plush","quantity":2}'    # SUCCEEDED, SHIPPED
./order.sh '{"orderId":"A-2","item":"space-helmet","quantity":1}'   # FAILED, OutOfStock
./order.sh '{"orderId":"A-3","quantity":1}'                         # FAILED, BadOrder (Catch)
```

## Break it on purpose

Take away the workflow's permission and watch Retry, then Catch:

```bash
aws iam delete-role-policy --role-name order-workflow-role --policy-name invoke-check-stock
./order.sh '{"orderId":"A-4","item":"llama-plush","quantity":1}'    # three tries, then BadOrder
aws iam put-role-policy --role-name order-workflow-role \
  --policy-name invoke-check-stock --policy-document file://invoke-policy.json
```

The error is `Lambda.AWSLambdaException`, with *not authorized to perform: lambda:InvokeFunction* in its cause. That name
is on AWS's recommended retry list, so a permission problem gets retried too: keep your retries short. The article
covers this, and redeploying the function in a loop.

## What's here

| File | What it is |
|---|---|
| [`check_stock.py`](check_stock.py) | The Lambda function: is the item in stock? |
| [`state-machine.json`](state-machine.json) | The state machine: CheckStock (Retry and Catch), InStock?, Ship, OutOfStock, BadOrder |
| [`trust-lambda.json`](trust-lambda.json), [`trust-states.json`](trust-states.json) | Who may use each role: Lambda, and Step Functions |
| [`invoke-policy.json`](invoke-policy.json) | The workflow's one permission: `lambda:InvokeFunction` on `check-stock` |
| [`run.sh`](run.sh) | Creates both roles, the function and the state machine |
| [`order.sh`](order.sh) | Starts a run with an order, waits, prints the result |
| [`emulator.env`](emulator.env) | Points the AWS CLI at the emulator |
| [`emulator/`](emulator) | Dockerfile and start script for AWS Emulator |

Everything lives in the emulator's memory: stop it (Ctrl+C) and start it again for a clean slate, then
`source emulator.env` again, because it writes new keys on each start.

## On real AWS

The same files work on AWS: replace `000000000000` with your account number in `run.sh`, `order.sh` and
`invoke-policy.json`, and use a shell that isn't pointed at the emulator. AWS says not to use the emulator to test
security, and fidelity varies by service, so check permissions and the paths that matter on AWS too.

## Tested with

AWS Emulator 1.0.1299, Docker 29.2.1 and AWS CLI 2.39.3 on an Apple silicon Mac, 17 Dec 2026. AWS Emulator releases
several times a day; rebuild the image to get the newest.

## More from Gazeek

- **[AWS Emulator tutorial: the AWS CLI and Terraform, locally](https://gazeek.com/blog/aws-emulator-tutorial-aws-cli-terraform)**: set up the
  emulator from scratch, and the one Terraform provider pin S3 buckets need
- **[Events into Step Functions: rule, pipe or API?](https://gazeek.com/blog/aws-messaging-step-functions)**: how to start a
  workflow from EventBridge
- **[Free video courses](https://gazeek.com/training)**: AWS, Kubernetes, Terraform and more, with Space Llama
- **[Practice questions in Gazeek Flash](https://flash.gazeek.com)**: for AWS, Kubernetes and Terraform certifications
- **[Hands-on labs on a real cluster](https://gazeek.com)**: CKA and CKAD labs with an AI coach

Every Gazeek tutorial repository is named `gazeek-lab-<topic>`.

## License

[MIT No Attribution](LICENSE): copy it, change it, use it at work. Made by [Gazeek](https://gazeek.com).
