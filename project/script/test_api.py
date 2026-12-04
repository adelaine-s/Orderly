import os, pytest, requests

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