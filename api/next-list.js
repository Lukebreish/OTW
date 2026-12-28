// CSV feed of the "next party" sign-ups, for Google Sheets =IMPORTDATA(...)
const SB = "https://gxhmolnxkysnzcdymuuw.supabase.co/rest/v1/rpc/otw_next_list_rows";
const KEY = "sb_publishable_6QY25yrN5wr1qIDo6k8Kpg_Pynr3o_q";
const cell = v => { const s = String(v ?? ""); return /[",\n\r]/.test(s) || /^[=+\-@]/.test(s) && !/^@[\w.]+$/.test(s) ? '"' + s.replace(/"/g, '""') + '"' : s; };
export default async function handler(req, res) {
  const k = String((req.query && req.query.k) || "");
  try {
    const r = await fetch(SB, { method: "POST", headers: { apikey: KEY, "Content-Type": "application/json" }, body: JSON.stringify({ k }) });
    let rows = await r.json();
    if (!Array.isArray(rows)) { res.status(403).setHeader("Content-Type", "text/plain"); return res.send("no access"); }
    const reg = String((req.query && req.query.r) || "").toUpperCase();
    if (reg) rows = rows.filter(x => x[1] === reg);
    const head = ["Signed up", "Region", "Name", "WhatsApp", "Instagram", "Bringing", "Note", "From"];
    const csv = [head, ...rows].map(r => r.map(cell).join(",")).join("\n");
    res.setHeader("Content-Type", "text/csv; charset=utf-8");
    res.setHeader("Cache-Control", "no-store");
    res.status(200).send(csv);
  } catch (e) { res.status(502).setHeader("Content-Type", "text/plain"); res.send("error"); }
}
