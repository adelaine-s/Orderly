import json, uuid, os, boto3
from decimal import Decimal

ENDPOINT = os.environ["FLOCI_ENDPOINT"]
db = boto3.resource("dynamodb", endpoint_url=ENDPOINT, region_name="us-east-1")

PRODUCTS = db.Table("products")
CUSTOMERS = db.Table("customers")

def reply(code, payload):
    return {
        "statusCode": code, 
        "headers":{"Content-Type":"application/json"},
        "body": json.dumps(payload, default=lambda o: int(o) if o % 1 == 0 else float(o))
    }

def lambda_handler(event, context):
    http = event.get("requestContext", {}).get("http", {})
    method = http.get("method") or event.get("httpMethod", "")
    path = (event.get("rawPath") or event.get("path") or "/").strip("/")
    stage = event.get("requestContext", {}).get("stage")

    if stage and stage != "$default" and (path == stage or path.startswith(stage + "/")):
        path = path[len(stage):].strip("/")

    body = json.loads(event.get("body") or "{}")
    parts = path.split("/") if path else []
    resource = parts[0] if parts else ""
    item_id = parts[1] if len(parts) > 1 else None

    if resource == "products":
        if method == "POST":
            item = {"product_id":str(uuid.uuid4()), "name":body["name"],
                    "price":Decimal(str(body["price"])), "stock":int(body["stock"]),
                    "category":body.get("category","General")}
            PRODUCTS.put_item(Item=item)
            return reply(201,item)
        
        if method == "GET" and item_id:
            result = PRODUCTS.get_item(Key={"product_id":item_id}).get("Item")
            return reply(200, result) if result else reply(404, {"error": "Product not found"})
        
        if method == "GET":
            return reply(200, PRODUCTS.scan().get("Items",[]))

    if resource == "customers":
        if method == "POST":
            item = {"customer_id":str(uuid.uuid4()), "name":body["name"],
                    "email":body["email"], "city":body.get("city","")}
            CUSTOMERS.put_item(Item=item)
            return reply(201, item)
        
        if method == "GET" and item_id:
            result = CUSTOMERS.get_item(Key={"customer_id":item_id}).get("Item")
            return reply(200,result) if result else reply(404, {"error":"Customer not found"})

    return reply(404, {"error":"Unsupported endpoint"})