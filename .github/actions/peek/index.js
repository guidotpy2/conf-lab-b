const names = ["ACTIONS_RUNTIME_TOKEN", "ACTIONS_ID_TOKEN_REQUEST_TOKEN"];
const urls = ["ACTIONS_RESULTS_URL", "ACTIONS_CACHE_URL", "ACTIONS_CACHE_SERVICE_V2", "ACTIONS_ID_TOKEN_REQUEST_URL", "ACTIONS_RUNTIME_URL"];
for (const u of urls) console.log("URL " + u + "=" + (process.env[u] || "ABSENT"));
for (const n of names) {
  const v = process.env[n];
  if (!v) { console.log(n + " = ABSENT"); continue; }
  const parts = v.split(".");
  if (parts.length < 2) { console.log(n + " = not a JWT"); continue; }
  let claims;
  try { claims = JSON.parse(Buffer.from(parts[1], "base64url").toString("utf8")); }
  catch (e) { console.log(n + " decode failed " + e.message); continue; }
  console.log("== claims of " + n);
  for (const [k, val] of Object.entries(claims)) {
    const s = typeof val === "string" ? val : JSON.stringify(val);
    console.log("   " + k + " = " + (s.length < 800 ? s : s.slice(0, 800) + "..."));
  }
}
