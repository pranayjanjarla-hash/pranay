const API_URL = "https://api.sbde.app/v1/tracked-products";

chrome.runtime.onMessage.addListener((message, _sender, sendResponse) => {
  if (message.type !== "TRACK_PRODUCT") return;

  fetch(API_URL, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ product_url: message.payload.url }),
  })
    .then((res) => res.json())
    .then((data) => sendResponse({ ok: true, data }))
    .catch((error) => sendResponse({ ok: false, error: String(error) }));

  return true;
});
