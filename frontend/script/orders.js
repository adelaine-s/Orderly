const API_URL = "";

let products = [];

// GET /orders/{id}
document.getElementById("lookup-btn").onclick = async () => {
  const id = document.getElementById("order-id").value.trim();
  const res = await fetch(API_URL + "/orders/" + id);
  document.getElementById("order-result").textContent = JSON.stringify(
    await res.json(),
    null,
    2,
  );
};

// GET /products fills each item's product dropdown
fetch(API_URL + "/products")
  .then((res) => res.json())
  .then((data) => {
    products = data;
    addItemRow();
  })
  .catch(() => {
    document.getElementById("order-message").textContent =
      "Could not load products. Check API_URL.";
  });

// The product, quantity, subtotal and remove classes are hooks for this script, not styles
function addItemRow() {
  const options = products
    .map(
      (p) =>
        "<option value='" +
        p.product_id +
        "' data-price='" +
        p.price +
        "'>" +
        p.name +
        " ($" +
        Number(p.price).toFixed(2) +
        ")</option>",
    )
    .join("");
  const row = document.createElement("tr");
  row.innerHTML =
    "<td class='py-1.5 pr-3'><select class='product h-10 w-full rounded-lg border border-gray-300 px-3 text-sm'><option value=''>Choose a product</option>" +
    options +
    "</select></td>" +
    "<td class='py-1.5 pr-3'><input class='quantity h-10 w-full rounded-lg border border-gray-300 px-3 text-sm' type='number' min='1' value='1'></td>" +
    "<td class='subtotal py-1.5 pr-3 text-right text-sm text-gray-500'>—</td>" +
    "<td class='py-1.5 text-right'><button class='remove h-10 cursor-pointer rounded-lg border border-gray-300 bg-white px-4 text-sm font-semibold hover:bg-gray-50' aria-label='Remove item'>Remove</button></td>";
  row.querySelector(".product").onchange = updateTotal;
  row.querySelector(".quantity").oninput = updateTotal;
  row.querySelector(".remove").onclick = () => {
    row.remove();
    updateTotal();
  };
  document.getElementById("item-rows").appendChild(row);
}

function updateTotal() {
  let total = 0;
  document.querySelectorAll("#item-rows tr").forEach((row) => {
    const option = row.querySelector(".product").selectedOptions[0];
    const quantity = Number(row.querySelector(".quantity").value);
    const subtotal = option.value ? Number(option.dataset.price) * quantity : 0;
    row.querySelector(".subtotal").textContent = option.value
      ? "$" + subtotal.toFixed(2)
      : "—";
    total += subtotal;
  });
  document.getElementById("order-total").textContent =
    "Total: $" + total.toFixed(2);
}

document.getElementById("add-item-btn").onclick = addItemRow;

// POST /orders
document.getElementById("place-btn").onclick = async () => {
  const items = [];
  document.querySelectorAll("#item-rows tr").forEach((row) => {
    const product_id = row.querySelector(".product").value;
    const quantity = parseInt(row.querySelector(".quantity").value, 10);
    if (product_id) items.push({ product_id, quantity });
  });

  const res = await fetch(API_URL + "/orders", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      customer_id: document.getElementById("customer-id").value.trim(),
      items,
    }),
  });
  const data = await res.json();
  document.getElementById("order-message").textContent = res.ok
    ? "Order placed. Order ID: " + data.order.order_id
    : "Error: " + (data.error || res.status);
};

document.getElementById("clear-btn").onclick = () => {
  document.getElementById("customer-id").value = "";
  document.getElementById("item-rows").innerHTML = "";
  document.getElementById("order-message").textContent = "";
  addItemRow();
  updateTotal();
};
