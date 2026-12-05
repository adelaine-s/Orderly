import os, pytest, requests, time

BASE_URL = os.environ["BASE_URL"]
TIMEOUT = 10 

def test_list_products():
    r = requests.get(f"{BASE_URL}/products", timeout=TIMEOUT)
    assert r.status_code == 200

def test_get_product():
    r = requests.get(f"{BASE_URL}/products/P1001", timeout=TIMEOUT)
    assert r.status_code == 200

def test_missing_product_returns_404():
    r = requests.get(f"{BASE_URL}/products/NOPE", timeout=TIMEOUT)
    assert r.status_code == 404

def test_create_product():
    r = requests.post(
        f"{BASE_URL}/products",
        json={"name": "Gaming Laptop", "price": 1500, "stock": 20, "category": "Electronics"},
        timeout=TIMEOUT,
    )
    assert r.status_code == 201

def test_register_and_retrieve_customer():
    r = requests.post(
        f"{BASE_URL}/customers",
        json={"name": "Michael Brown", "email": "michael@example.com", "city": "Ottawa"},
        timeout=TIMEOUT,
    )
    assert r.status_code == 201
    customer_id = r.json()["customer_id"]

    r = requests.get(f"{BASE_URL}/customers/{customer_id}", timeout=TIMEOUT)
    assert r.status_code == 200
    assert r.json()["email"] == "michael@example.com"

def test_create_and_retrieve_order():
    r = requests.post(
        f"{BASE_URL}/orders",
        json={"customer_id": "C1001", "items": [{"product_id": "P1002", "quantity": 2}]},
        timeout=TIMEOUT,
    )
    assert r.status_code == 201
    order = r.json()["order"]
    order_id = order["order_id"]

    assert order["status"] == "PENDING"

    deadline = time.time() + 60 

    while time.time() < deadline:
        r = requests.get(f"{BASE_URL}/orders/{order_id}", timeout=TIMEOUT)
        assert r.status_code == 200

        order = r.json()
        assert r.json()["customer_id"] == "C1001"

        if order["status"] == "CONFIRMED": break

        time.sleep(2)
    else:
        assert False, f"Order {order_id} was not confirmed within 60 seconds"

    assert order["status"] == "CONFIRMED"

def test_missing_order():
    r = requests.get(f"{BASE_URL}/orders/NOPE", timeout=TIMEOUT)
    assert r.status_code == 404
