import json, os, boto3 

ENDPOINT = os.environ["FLOCI_ENDPOINT"]
db = boto3.resource("dynamodb", endpoint_url=ENDPOINT, region_name="us-east-1")

ORDERS = db.Table("orders")

def lambda_handler(event, context):
    for record in event.get("Records", []):
        msg=json.loads(record["body"])
        order_id=msg["order_id"]
        order=ORDERS.get_item(Key={"order_id":order_id}).get("Item")
        if not order:
            raise ValueError(f"Missing order: {order_id}")
        if order.get("status")=="CONFIRMED":
            continue
        ORDERS.update_item(
            Key={"order_id":order_id},
            UpdateExpression="SET #s=:s",
            ExpressionAttributeNames={"#s":"status"},
            ExpressionAttributeValues={":s":"CONFIRMED"})
        print("Confirmed order",order_id)
    return {"statusCode":200,"body":"Processed"}