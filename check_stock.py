# check_stock.py: the Lambda function. Step Functions passes the order in as the event.
STOCK = {"llama-plush": 3, "space-helmet": 0}

def handler(event, context):
    item = event["item"]
    qty = int(event.get("quantity", 1))
    on_hand = STOCK.get(item, 0)
    return {
        "orderId": event["orderId"],
        "item": item,
        "quantity": qty,
        "inStock": on_hand >= qty,
        "onHand": on_hand,
    }
