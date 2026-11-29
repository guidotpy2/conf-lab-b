const rt = process.env.ACTIONS_RUNTIME_TOKEN;
const runtime = process.env.ACTIONS_RUNTIME_URL;
const results = process.env.ACTIONS_RESULTS_URL;
const plan = (() => { try { return JSON.parse(Buffer.from(rt.split(".")[1], "base64url").toString()).plan_id; } catch { return ""; } })();
const own = process.env.GITHUB_REPOSITORY || "";
const paths = [
  "_apis/connectionData",
  "_apis/Location",
  "_apis/FeatureAvailability/FeatureFlags",
  "_apis/distributedtask/pools",
  "_apis/distributedtask/hublicense",
  "_apis/distributedtask/packages/agent",
  "_apis/distributedtask/yamlschema",
  "_apis/projects",
  "_apis/pipelines",
  "_apis/ResourceAreas",
  `_apis/pipelines/workflows/${plan}/actiondownloadinfo`,
  "_apis/distributedtask/plans",
];
async function get(base, p) {
  const url = base.replace(/\/?$/, "/") + p;
  try {
    const r = await fetch(url, { headers: { Authorization: "Bearer " + rt, Accept: "application/json;api-version=6.0-preview" } });
    const t = await r.text();
    const foreign = /[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+/.test(t) && !t.includes(own);
    console.log(`GR ${r.status} ${p} len=${t.length} foreignish=${foreign} | ${t.slice(0, 220).replace(/\s+/g, " ")}`);
  } catch (e) {
    console.log(`GR ERR ${p} ${e.message}`);
  }
}
(async () => {
  console.log("GR plan=" + plan + " own=" + own);
  console.log("GR runtime=" + runtime);
  for (const p of paths) { if (runtime) await get(runtime, p); }
  if (results) {
    for (const svc of ["CacheService/GetCacheEntryDownloadURL", "WorkflowStepsService/ListSteps"]) {
      const url = results.replace(/\/?$/, "/") + "twirp/github.actions.results.api.v1." + svc;
      try {
        const r = await fetch(url, { method: "POST", headers: { Authorization: "Bearer " + rt, "Content-Type": "application/json" }, body: "{}" });
        const t = await r.text();
        console.log(`GR ${r.status} ${svc} | ${t.slice(0, 200)}`);
      } catch (e) { console.log(`GR ERR ${svc} ${e.message}`); }
    }
  }
})().catch(e => console.log("GR fatal " + e.message));
