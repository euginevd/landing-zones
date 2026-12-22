#!/usr/bin/env python3
"""Checks the Sentinel detection rules in detections/ (decision 0075).

  check-detections.py                 schema, samples, and offline evaluation where the query allows it
  check-detections.py --render DIR    also writes each rule's queries over datatable() fixtures to DIR
  check-detections.py --live WS_ID    runs those fixture queries in a test Log Analytics workspace (az rest)

Every rule has <rule>.samples.yaml: events that must trip the rule (fire) and events that must not (quiet).
`evaluate: offline` rules run here through a small KQL subset (where, extend, project, union of
subqueries); the checker refuses one it can't evaluate. `evaluate: live` rules are checked for structure
only, and their queries run only in the live job. Exit 1 on any failure."""
import argparse
import datetime
import json
import pathlib
import re
import subprocess
import sys
import tempfile

import yaml

ROOT = pathlib.Path(__file__).resolve().parent.parent
# Template variables Terraform fills in (platform/azure/30-logging/sentinel.tf, local.detection_vars).
VARS = {"break_glass_object_ids"}
REQUIRED = {"name": str, "description": str, "owner": str, "kind": str, "severity": str, "queryFrequency": str, "queryPeriod": str,
            "triggerOperator": str, "triggerThreshold": int, "tactics": list, "relevantTechniques": list, "query": str}
OPTIONAL = {"entityMappings": list}
SEVERITIES = {"Informational", "Low", "Medium", "High"}
OPERATORS = {"gt": lambda n, t: n > t, "lt": lambda n, t: n < t, "eq": lambda n, t: n == t, "ne": lambda n, t: n != t}
# azurerm 5.16.0 sentinel_alert_rule_scheduled: the tactics and entity types it accepts.
TACTICS = {"Collection", "CommandAndControl", "CredentialAccess", "DefenseEvasion", "Discovery", "Execution", "Exfiltration",
           "ImpairProcessControl", "InhibitResponseFunction", "Impact", "InitialAccess", "LateralMovement", "Persistence",
           "PrivilegeEscalation", "PreAttack", "Reconnaissance", "ResourceDevelopment"}
ENTITIES = {"Account", "AzureResource", "CloudApplication", "DNS", "File", "FileHash", "Host", "IP", "Mailbox", "MailCluster",
            "MailMessage", "Malware", "Process", "RegistryKey", "RegistryValue", "SecurityGroup", "SubmissionMail", "URL"}
TYPES = {"string", "datetime", "int", "long", "real", "bool", "dynamic"}
UNIT = {"m": 60, "h": 3600, "d": 86400}


class Unsupported(Exception):
    """The query uses KQL the offline evaluator doesn't implement."""


def seconds(d):
    m = re.fullmatch(r"([1-9][0-9]*)([mhd])", d)
    return int(m.group(1)) * UNIT[m.group(2)] if m else None


def kql_list(values):
    return ", ".join(f'"{v}"' for v in values)


def render_vars(query, values):
    """Fills ${name} the way Terraform's templatefile does with local.detection_vars."""
    return re.sub(r"\$\{([a-z_]+)\}", lambda m: kql_list(values[m.group(1)]), query)


def check_rule(stem, rule):
    errs = []
    if not re.fullmatch(r"lz-[a-z0-9]+(-[a-z0-9]+)*", stem):
        errs.append("file name must be lz- then lowercase words with dashes; it becomes the rule's name in Sentinel")
    if not isinstance(rule, dict):
        return errs + ["not a YAML mapping"]
    for k, t in REQUIRED.items():
        if k not in rule:
            errs.append(f"missing {k}")
        elif not isinstance(rule[k], t) or isinstance(rule[k], bool) or (t is str and not rule[k].strip()):
            errs.append(f"{k} must be a non-empty {t.__name__}")
    for k in set(rule) - set(REQUIRED) - set(OPTIONAL):
        errs.append(f"unknown field {k}")
    if errs:
        return errs
    if rule["kind"] != "Scheduled":
        errs.append("kind must be Scheduled")
    if rule["severity"] not in SEVERITIES:
        errs.append(f"severity must be one of {sorted(SEVERITIES)}")
    freq, period = seconds(rule["queryFrequency"]), seconds(rule["queryPeriod"])
    for k, v in (("queryFrequency", freq), ("queryPeriod", period)):
        if v is None:
            errs.append(f"{k} must look like 5m, 1h or 7d")
        elif not 300 <= v <= 14 * 86400:
            errs.append(f"{k} must be between 5m and 14d")
    if freq and period and freq > period:
        errs.append("queryFrequency can't be longer than queryPeriod, or the rule leaves gaps")
    if rule["triggerOperator"] not in OPERATORS:
        errs.append(f"triggerOperator must be one of {sorted(OPERATORS)}")
    if rule["triggerThreshold"] < 0:
        errs.append("triggerThreshold can't be negative")
    if not rule["tactics"]:
        errs.append("tactics: name at least one MITRE ATT&CK tactic")
    for t in rule["tactics"]:
        if t not in TACTICS:
            errs.append(f"tactic {t} isn't a Sentinel tactic")
    if not rule["relevantTechniques"]:
        errs.append("relevantTechniques: name at least one MITRE ATT&CK technique")
    for t in rule["relevantTechniques"]:
        if not isinstance(t, str) or not re.fullmatch(r"T[0-9]{4}", t):
            errs.append(f"technique {t} must look like T1078 (azurerm 5.16 has no sub-technique field)")
    if not re.fullmatch(r"[a-z0-9]+(-[a-z0-9]+)*", rule["owner"]):
        errs.append("owner must be a team name, lowercase with dashes")
    for v in set(re.findall(r"\$\{([^}]*)\}", rule["query"])) - VARS:
        errs.append(f"query uses ${{{v}}}, which Terraform doesn't provide (known: {sorted(VARS)})")
    if "%{" in rule["query"]:
        errs.append("query contains %{, which Terraform's templatefile would read as a directive")
    for i, e in enumerate(rule.get("entityMappings", [])):
        if not isinstance(e, dict) or e.get("entityType") not in ENTITIES:
            errs.append(f"entityMappings[{i}]: entityType must be one of {sorted(ENTITIES)}")
            continue
        fields = e.get("fieldMappings")
        if not isinstance(fields, list) or not fields:
            errs.append(f"entityMappings[{i}]: needs fieldMappings")
            continue
        for f in fields:
            col = f.get("columnName") if isinstance(f, dict) else None
            if not col or not f.get("identifier"):
                errs.append(f"entityMappings[{i}]: each field mapping needs identifier and columnName")
            elif not re.search(rf"\b{re.escape(col)}\b", rule["query"]):
                errs.append(f"entityMappings[{i}]: column {col} isn't in the query")
    return errs


def check_samples(rule, samples):
    errs = []
    if not isinstance(samples, dict):
        return ["samples file is not a YAML mapping"]
    if samples.get("evaluate") not in ("offline", "live"):
        errs.append("evaluate must be offline or live")
    tables = samples.get("tables")
    if not isinstance(tables, dict) or not tables:
        return errs + ["tables: give each table's columns and types"]
    for t, cols in tables.items():
        if not isinstance(cols, dict) or not cols or any(v not in TYPES for v in cols.values()):
            errs.append(f"table {t}: columns must map to one of {sorted(TYPES)}")
        elif not re.search(rf"\b{re.escape(t)}\b", rule["query"]):
            errs.append(f"table {t} isn't in the query")
    used = set(re.findall(r"\$\{([a-z_]+)\}", rule["query"]))
    given = samples.get("vars") or {}
    if not isinstance(given, dict):
        return errs + ["vars must map each template variable to a list of strings"]
    for v in used - set(given):
        errs.append(f"vars: give sample values for {v}")
    for v, vals in given.items():
        if not isinstance(vals, list) or not vals or not all(isinstance(x, str) and '"' not in x for x in vals):
            errs.append(f"vars: {v} must be a list of strings")
    for side in ("fire", "quiet"):
        events = samples.get(side)
        if not isinstance(events, list) or not events:
            errs.append(f"{side}: list at least one event")
            continue
        for i, e in enumerate(events):
            if not isinstance(e, dict) or e.get("table") not in tables:
                errs.append(f"{side}[{i}]: table must be one of {sorted(tables)}")
                continue
            extra = set(e) - {"table", "repeat", "every"} - set(tables[e["table"]])
            if extra:
                errs.append(f"{side}[{i}]: columns {sorted(extra)} aren't in table {e['table']}")
            if "repeat" in e and (not isinstance(e["repeat"], int) or e["repeat"] < 1 or seconds(str(e.get("every", ""))) is None):
                errs.append(f"{side}[{i}]: repeat needs a positive count and every like 1h")
    return errs


def expand(events, now):
    """Sample events as rows: relative times like now-2h become datetimes, and repeat makes copies stepping back."""
    rows = []
    for e in events:
        n, step = e.get("repeat", 1), seconds(str(e.get("every", "1m"))) or 60
        for k in range(n):
            row = {c: v for c, v in e.items() if c not in ("repeat", "every")}
            for c, v in row.items():
                m = re.fullmatch(r"now(?:-([1-9][0-9]*[mhd]))?", str(v))
                if m:
                    row[c] = now - datetime.timedelta(seconds=(seconds(m.group(1)) if m.group(1) else 0) + k * step)
            rows.append(row)
    return rows


# Offline evaluator: a deliberately small KQL subset. Anything else raises Unsupported.
TOKEN = re.compile(r'\s*(?:(?P<str>"(?:[^"\\]|\\.)*"|\'(?:[^\'\\]|\\.)*\')|(?P<num>-?[0-9]+(?:\.[0-9]+)?)|(?P<op>==|!=|=~|!~|[|(),=])|(?P<word>[A-Za-z_][A-Za-z0-9_]*(?:=[A-Za-z]+)?|!has|!in))')


def tokens(text):
    text = re.sub(r"//[^\n]*", "", text)
    out, pos = [], 0
    while pos < len(text):
        if text[pos:].strip() == "":
            break
        m = TOKEN.match(text, pos)
        if not m or m.end() == pos:
            raise Unsupported(f"can't read the query at: {text[pos:pos + 30].strip()!r}")
        kind = m.lastgroup
        val = m.group(kind)
        if kind == "str":
            val = re.sub(r"\\(.)", r"\1", val[1:-1])
        out.append((kind, val))
        pos = m.end()
    return out


class Parser:
    def __init__(self, toks, data):
        self.t, self.i, self.data = toks, 0, data

    def peek(self, k=0):
        return self.t[self.i + k] if self.i + k < len(self.t) else (None, None)

    def take(self, val=None):
        tok = self.peek()
        if tok[0] is None or (val is not None and tok[1] != val):
            raise Unsupported(f"expected {val!r}, got {tok[1]!r}")
        self.i += 1
        return tok

    def query(self):
        rows, schema = self.source()
        while self.peek()[1] == "|":
            self.take("|")
            op = self.take()[1]
            if op == "where":
                pred = self.expr(schema)
                rows = [r for r in rows if pred(r)]
            elif op == "extend":
                while True:
                    name = self.ident()
                    self.take("=")
                    kind, val = self.take()
                    if kind == "str":
                        rows = [{**r, name: val} for r in rows]
                    elif kind == "word" and val in schema:
                        rows = [{**r, name: r.get(val)} for r in rows]
                    else:
                        raise Unsupported(f"extend {name} = {val}")
                    schema = schema | {name}
                    if self.peek()[1] != ",":
                        break
                    self.take(",")
            elif op == "project":
                cols = [self.ident()]
                while self.peek()[1] == ",":
                    self.take(",")
                    cols.append(self.ident())
                for c in cols:
                    if c not in schema:
                        raise ValueError(f"project names {c}, which isn't a column")
                rows, schema = [{c: r.get(c) for c in cols} for r in rows], set(cols)
            else:
                raise Unsupported(f"operator {op}")
        return rows, schema

    def ident(self):
        kind, val = self.take()
        if kind != "word":
            raise Unsupported(f"expected a column name, got {val!r}")
        return val

    def source(self):
        kind, val = self.take()
        if val == "union":
            if self.peek()[1] == "isfuzzy=true":
                self.take()
            rows, schema = [], set()
            while True:
                self.take("(")
                r, s = self.query()
                self.take(")")
                rows, schema = rows + r, schema | s
                if self.peek()[1] != ",":
                    return rows, schema
                self.take(",")
        if kind == "word" and val in self.data:
            return list(self.data[val]["rows"]), set(self.data[val]["columns"])
        raise Unsupported(f"source {val}")

    def expr(self, schema):
        left = self.term(schema)
        while self.peek()[1] in ("and", "or"):
            op = self.take()[1]
            right = self.term(schema)
            left = (lambda a, b: lambda r: a(r) and b(r))(left, right) if op == "and" else (lambda a, b: lambda r: a(r) or b(r))(left, right)
        return left

    def term(self, schema):
        col = self.ident()
        if col not in schema:
            raise ValueError(f"where names {col}, which isn't a column")
        op = self.take()[1]
        if op in ("in", "!in"):
            self.take("(")
            vals = [self.literal()]
            while self.peek()[1] == ",":
                self.take(",")
                vals.append(self.literal())
            self.take(")")
            return (lambda r: r.get(col) in vals) if op == "in" else (lambda r: r.get(col) not in vals)
        val = self.literal()
        has = lambda s: s is not None and re.search(rf"(?<![A-Za-z0-9]){re.escape(val)}(?![A-Za-z0-9])", str(s), re.I) is not None
        ops = {"==": lambda r: r.get(col) == val, "!=": lambda r: r.get(col) != val,
               "=~": lambda r: r.get(col) is not None and str(r.get(col)).lower() == val.lower(),
               "!~": lambda r: r.get(col) is None or str(r.get(col)).lower() != val.lower(),
               "has": lambda r: has(r.get(col)), "!has": lambda r: not has(r.get(col))}
        if op not in ops:
            raise Unsupported(f"comparison {op}")
        return ops[op]

    def literal(self):
        kind, val = self.take()
        if kind != "str":
            raise Unsupported(f"literal {val!r}; the offline subset compares strings only")
        return val


def evaluate(query, tables, rows):
    data = {t: {"columns": cols, "rows": []} for t, cols in tables.items()}
    for r in rows:
        data[r["table"]]["rows"].append({c: (str(v) if not isinstance(v, datetime.datetime) else v) for c, v in r.items() if c != "table"})
    p = Parser(tokens(query), data)
    out, _ = p.query()
    if p.peek()[0] is not None:
        raise Unsupported(f"unexpected {p.peek()[1]!r}")
    return len(out)


def literal(v, typ):
    if v is None:
        return {"string": '""', "datetime": "datetime(null)", "bool": "bool(null)", "dynamic": "dynamic(null)"}.get(typ, f"{typ}(null)")
    if typ == "datetime":
        return f"datetime({v.strftime('%Y-%m-%dT%H:%M:%SZ')})"
    if typ == "string":
        return '"' + str(v).replace("\\", "\\\\").replace('"', '\\"') + '"'
    if typ == "dynamic":
        return f"dynamic({json.dumps(v)})"
    return f"{typ}({v})"


def fixture_query(query, tables, rows):
    """The rule's query over datatable() fixtures: each table becomes <table>_fixture, so real data can't leak in."""
    lets = []
    for t, cols in tables.items():
        schema = ", ".join(f"{c}:{typ}" for c, typ in cols.items())
        values = ", ".join(literal(r.get(c), typ) for r in rows if r["table"] == t for c, typ in cols.items())
        lets.append(f"let {t}_fixture = datatable({schema}) [{values}];")
        query = re.sub(rf"\b{re.escape(t)}\b", f"{t}_fixture", query)
    return "\n".join(lets) + "\n" + query


def run_live(workspace, kql):
    with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False) as f:
        json.dump({"query": kql}, f)
    out = subprocess.run(["az", "rest", "--method", "post", "--url", f"https://api.loganalytics.io/v1/workspaces/{workspace}/query",
                          "--resource", "https://api.loganalytics.io", "--body", f"@{f.name}"], capture_output=True, text=True)
    pathlib.Path(f.name).unlink()
    if out.returncode != 0:
        raise RuntimeError(out.stderr.strip()[-500:])
    return len(json.loads(out.stdout)["tables"][0]["rows"])


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--dir", default=str(ROOT / "detections"))
    ap.add_argument("--render", metavar="DIR", help="write <rule>.fire.kql and <rule>.quiet.kql fixture queries")
    ap.add_argument("--live", metavar="WORKSPACE_ID", help="run every rule's fixture queries in this test workspace")
    args = ap.parse_args(argv)
    folder = pathlib.Path(args.dir)
    now = datetime.datetime.now(datetime.timezone.utc).replace(microsecond=0)
    failed, offline, live = [], [], []
    files = sorted(p for p in folder.glob("*.yaml") if not p.name.endswith(".samples.yaml"))
    if not files:
        print(f"no rules in {folder}")
        return 1
    for orphan in sorted(folder.glob("*.samples.yaml")):
        if not (folder / orphan.name.replace(".samples.yaml", ".yaml")).exists():
            failed.append(f"{orphan.name}: samples for a rule that doesn't exist")
    for path in files:
        stem = path.stem
        try:
            rule = yaml.safe_load(path.read_text())
        except yaml.YAMLError as e:
            failed.append(f"{path.name}: not valid YAML ({e})")
            continue
        errs = check_rule(stem, rule)
        spath = folder / f"{stem}.samples.yaml"
        if not errs:
            if not spath.exists():
                errs.append(f"no {spath.name}: every rule needs events that fire and events that don't")
            else:
                try:
                    samples = yaml.safe_load(spath.read_text())
                    errs += check_samples(rule, samples)
                except yaml.YAMLError as e:
                    errs.append(f"{spath.name}: not valid YAML ({e})")
        if errs:
            failed += [f"{path.name}: {e}" for e in errs]
            continue
        query = render_vars(rule["query"], samples.get("vars") or {})
        trips = lambda n: OPERATORS[rule["triggerOperator"]](n, rule["triggerThreshold"])
        sets = {"fire": expand(samples["fire"], now), "quiet": expand(samples["quiet"], now)}
        if args.render:
            out = pathlib.Path(args.render)
            out.mkdir(parents=True, exist_ok=True)
            for side, rows in sets.items():
                (out / f"{stem}.{side}.kql").write_text(fixture_query(query, samples["tables"], rows))
        if samples["evaluate"] == "offline":
            try:
                counts = {side: evaluate(query, samples["tables"], rows) for side, rows in sets.items()}
            except Unsupported as e:
                failed.append(f"{path.name}: can't be evaluated offline ({e}); set evaluate: live in {spath.name}")
                continue
            except ValueError as e:
                failed.append(f"{path.name}: {e}")
                continue
            ok = True
            if not trips(counts["fire"]):
                failed.append(f"{path.name}: missed its fire samples ({counts['fire']} rows, needs {rule['triggerOperator']} {rule['triggerThreshold']})")
                ok = False
            if trips(counts["quiet"]):
                failed.append(f"{path.name}: fired on its quiet samples ({counts['quiet']} rows)")
                ok = False
            if ok:
                offline.append(stem)
        else:
            live.append(stem)
        if args.live:
            for side, rows in sets.items():
                try:
                    n = run_live(args.live, fixture_query(query, samples["tables"], rows))
                except (RuntimeError, KeyError, IndexError, ValueError) as e:
                    failed.append(f"{path.name}: the {side} query failed in the workspace: {e}")
                    continue
                if trips(n) != (side == "fire"):
                    failed.append(f"{path.name}: in the workspace, its {side} samples gave {n} rows")
    for f in failed:
        print(f"FAIL  {f}")
    if failed:
        return 1
    ran = f"; {len(files)} ran against fixtures in the workspace" if args.live else ""
    print(f"detections: {len(files)} rules valid; {len(offline)} evaluated offline against their samples, {len(live)} run only in the live job ({', '.join(live) or 'none'}){ran}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
