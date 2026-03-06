(function injectTrackButton() {
  if (document.getElementById("sbde-track-btn")) return;

  const btn = document.createElement("button");
  btn.id = "sbde-track-btn";
  btn.textContent = "Track Price with SBDE";
  btn.style.position = "fixed";
  btn.style.bottom = "20px";
  btn.style.right = "20px";
  btn.style.padding = "10px 14px";
  btn.style.zIndex = "999999";
  btn.style.borderRadius = "8px";
  btn.style.border = "none";
  btn.style.background = "#2563eb";
  btn.style.color = "#fff";
  btn.style.cursor = "pointer";

  btn.addEventListener("click", () => {
    const payload = {
      url: window.location.href,
      title: document.title,
      platform: window.location.hostname,
    };
    chrome.runtime.sendMessage({ type: "TRACK_PRODUCT", payload });
  });

  document.body.appendChild(btn);
})();
