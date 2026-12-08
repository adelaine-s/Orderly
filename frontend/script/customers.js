const API_URL = "";

// GET /customers/{id}
document.getElementById("lookup-btn").onclick = async () => {
  const id = document.getElementById("customer-search").value.trim();
  const res = await fetch(API_URL + "/customers/" + id);
  const c = await res.json();
  document.getElementById("customer-rows").innerHTML = res.ok
    ? "<tr><td class='border-b border-gray-100 p-3 text-sm'>" +
      c.name +
      "</td><td class='border-b border-gray-100 p-3 text-sm'>" +
      c.email +
      "</td><td class='border-b border-gray-100 p-3 text-sm'>" +
      c.city +
      "</td><td class='border-b border-gray-100 p-3 text-sm'>" +
      c.customer_id +
      "</td></tr>"
    : "<tr><td colspan='4' class='border-b border-gray-100 p-3 text-sm'>" +
      c.error +
      "</td></tr>";
};

// POST /customers
document.getElementById("save-btn").onclick = async () => {
  const res = await fetch(API_URL + "/customers", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      name: document.getElementById("name").value,
      email: document.getElementById("email").value,
      city: document.getElementById("city").value,
    }),
  });

  const data = await res.json();
  document.getElementById("save-message").textContent = res.ok
    ? "Saved. Customer ID: " + data.customer_id
    : "Error: " + (data.error || res.status);
};

document.getElementById("clear-btn").onclick = () => {
  ["name", "email", "city"].forEach(
    (id) => (document.getElementById(id).value = ""),
  );
  document.getElementById("save-message").textContent = "";
};
