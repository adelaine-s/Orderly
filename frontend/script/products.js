const API_URL = "";

// GET /products  or  GET /products/{id}
document.getElementById("lookup-btn").onclick = async () => {
  const id = document.getElementById("product-search").value.trim();
  const res = await fetch(API_URL + "/products" + (id ? "/" + id : ""));
  const data = await res.json();
  const rows = document.getElementById("product-rows");

  if (!res.ok) {
    rows.innerHTML =
      "<tr><td colspan='5' class='border-b border-gray-100 p-3 text-sm'>" +
      data.error +
      "</td></tr>";
    return;
  }
  const products = Array.isArray(data) ? data : [data];
  rows.innerHTML = products.length
    ? products
        .map(
          (p) =>
            "<tr><td class='border-b border-gray-100 p-3 text-sm'>" +
            p.name +
            "</td><td class='border-b border-gray-100 p-3 text-sm'>" +
            p.product_id +
            "</td><td class='border-b border-gray-100 p-3 text-sm'>" +
            p.category +
            "</td><td class='border-b border-gray-100 p-3 text-right text-sm'>$" +
            Number(p.price).toFixed(2) +
            "</td><td class='border-b border-gray-100 p-3 text-right text-sm'>" +
            p.stock +
            "</td></tr>",
        )
        .join("")
    : "<tr><td colspan='5' class='border-b border-gray-100 p-3 text-sm'>No products yet.</td></tr>";
};

// POST /products
document.getElementById("save-btn").onclick = async () => {
  const res = await fetch(API_URL + "/products", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      name: document.getElementById("name").value,
      category: document.getElementById("category").value || "General",
      price: Number(document.getElementById("price").value),
      stock: Number(document.getElementById("stock").value),
    }),
  });
  const data = await res.json();
  document.getElementById("save-message").textContent = res.ok
    ? "Saved. Product ID: " + data.product_id
    : "Error: " + (data.error || res.status);
};

document.getElementById("clear-btn").onclick = () => {
  ["name", "category", "price", "stock"].forEach(
    (id) => (document.getElementById(id).value = ""),
  );
  document.getElementById("save-message").textContent = "";
};
