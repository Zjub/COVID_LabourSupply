"""Run the local dashboard and a single persistent Julia solver process."""
import argparse
from http.server import BaseHTTPRequestHandler, HTTPServer
import json
from math import isfinite
from pathlib import Path
import shutil
import subprocess
import webbrowser

ROOT = Path(__file__).resolve().parent
DEFAULT_MODEL = ROOT.parents[2] / (
    "TVHENZ/e61 Projects/COVID Aust NZ/SAM/16_three_agent_toy_model.jl"
)
FILES = {
    "/": ("index.html", "text/html; charset=utf-8"),
    "/index.html": ("index.html", "text/html; charset=utf-8"),
    **{"/" + name: (name, "text/javascript; charset=utf-8")
       for name in ("dashboard.js", "live.js", "model16-data.js")},
}
LABELS = ("background", "common", "differential", "work", "supplement", "total", "off")


def inputs(data):
    if not isinstance(data, dict):
        raise ValueError("Expected a scenario object.")
    fields = []
    for name, low, high in (("common", 0, 30), ("recipient", -60, 60),
                            ("nz", -60, 60), ("supplement", 0, 60)):
        v = data.get(name)
        if type(v) not in (int, float) or not isfinite(v) or not low <= v <= high:
            raise ValueError(f"{name}: enter a number between {low} and {high}.")
        fields.append(str(v))
    if data.get("amplitude") not in ("lower", "reference"):
        raise ValueError("Choose a separation response.")
    if type(data.get("anchor")) is not int or data["anchor"] not in range(0, 31, 5):
        raise ValueError("Choose a saved calibration anchor.")
    if data.get("method") not in ("fixed", "refit"):
        raise ValueError("Choose fixed parameters or refit.")
    return (*fields, data["amplitude"], str(data["anchor"]), data["method"])


class Solver:
    def __init__(self, julia, model):
        self.process = subprocess.Popen(
            [julia, "--startup-file=no", str(ROOT / "solve_live.jl"), str(model)],
            stdin=subprocess.PIPE, stdout=subprocess.PIPE,
            text=True, encoding="utf-8", bufsize=1,
        )
        while True:
            line = self.process.stdout.readline()
            if line.strip() == "MODEL16_READY":
                break
            if not line:
                raise RuntimeError("Julia exited before the solver was ready. See the terminal output.")

    def solve(self, data):
        fields = inputs(data)
        self.process.stdin.write("\t".join(fields) + "\n")
        self.process.stdin.flush()
        while True:
            line = self.process.stdout.readline()
            if not line or line.strip() == "MODEL16_ERROR":
                raise RuntimeError("Julia could not solve this scenario. See the terminal output.")
            if line.startswith("MODEL16_OK\t"):
                break
        v = line.rstrip().split("\t")[1:]
        result = {
            panel: {outcome: dict(zip(LABELS, map(float, v[i:i+7])))
                    for outcome, i in (("finding", offset), ("separation", offset + 7))}
            for panel, offset in (("recipient", 0), ("placebo", 14))
        }
        result.update(loss=float(v[28]), bound=(v[29] == "true"), mu_pre=float(v[30]),
                      mu_post=float(v[31]), common_sep=float(v[32]), sep_base=float(v[33]),
                      converged=(v[34] == "true"), spread=float(v[35]))
        return result

    def close(self):
        self.process.stdin.close()
        try:
            self.process.wait(timeout=3)
        except subprocess.TimeoutExpired:
            self.process.terminate()
            self.process.wait()


class DashboardHandler(BaseHTTPRequestHandler):
    def reply(self, status, body, kind):
        self.send_response(status)
        self.send_header("Content-Type", kind)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.end_headers()
        self.wfile.write(body)

    def json(self, status, obj):
        self.reply(status, json.dumps(obj, allow_nan=False).encode(), "application/json")

    def do_GET(self):
        if self.headers.get("Host") != self.server.authority:
            return self.send_error(403)
        if self.path == "/api/status":
            return self.json(200, {"ready": True})
        if self.path not in FILES:
            return self.send_error(404)
        name, kind = FILES[self.path]
        self.reply(200, (ROOT / name).read_bytes(), kind)

    def do_POST(self):
        if (self.headers.get("Host") != self.server.authority
                or self.headers.get("Origin") != "http://" + self.server.authority):
            return self.send_error(403)
        if self.path != "/api/solve":
            return self.send_error(404)
        if self.headers.get_content_type() != "application/json":
            return self.send_error(415)
        try:
            size = int(self.headers.get("Content-Length", "0"))
            if not 1 <= size <= 2048:
                return self.send_error(413)
            request = json.loads(self.rfile.read(size))
            self.json(200, self.server.solver.solve(request))
        except (ValueError, OverflowError) as err:
            self.json(400, {"error": str(err)})
        except (OSError, RuntimeError) as err:
            self.json(500, {"error": str(err)})


def find_julia():
    installed = sorted(Path.home().glob(".julia/juliaup/julia-*/bin/julia.exe"))
    return str(installed[-1]) if installed else shutil.which("julia")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--julia", default=find_julia())
    parser.add_argument("--model", type=Path, default=DEFAULT_MODEL)
    parser.add_argument("--port", type=int, default=8616)
    parser.add_argument("--open", action="store_true", help="Open the browser once Julia is ready.")
    args = parser.parse_args()
    model = args.model.resolve()
    if not args.julia or not model.is_file():
        parser.error("Supply the Julia executable and Model 16 file with --julia and --model.")
    with HTTPServer(("127.0.0.1", args.port), DashboardHandler) as server:
        server.authority = f"127.0.0.1:{server.server_port}"
        print("Starting Julia; the first run may take a minute.", flush=True)
        server.solver = Solver(args.julia, model)
        url = "http://" + server.authority + "/"
        print(url, flush=True)
        try:
            if args.open:
                webbrowser.open(url)
            server.serve_forever()
        except KeyboardInterrupt:
            pass
        finally:
            server.solver.close()


if __name__ == "__main__":
    main()
