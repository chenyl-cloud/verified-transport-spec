"""Generate paired inputs, run the reference Lean implementation, and retain the evidence."""
import argparse
import gzip
import json
import math
import random
import subprocess
from fractions import Fraction as Q
from pathlib import Path

CASES = [f"H{i:02d}" for i in range(1, 13)]
PROPS = ["Mass", "Constant", "Speed", "Nonnegative", "Maximum", "TVD"]
METHODS = ["fixed", "random", "wave"]


APPLICABILITY = json.loads(
    (Path(__file__).resolve().parent / "reference/applicability.json").read_text()
)


def applicable(h, prop):
    return APPLICABILITY[h][prop]


def dump(path, obj):
    path.write_text(json.dumps(obj, indent=2, ensure_ascii=False, allow_nan=False) + "\n")


def pulse(n, k):
    return [int(j == k) for j in range(n)]


def trials(method):
    if method == "fixed":
        for n in (3, 5, 8):
            for nu in (Q(0), Q(1, 4), Q(1, 2), Q(1)):
                group = f"n{n}c{nu.numerator}_{nu.denominator}"
                states = {"probe": pulse(n, n-1), "zero": [0]*n, "ones": [1]*n,
                          "negconst": [-2]*n, "block": [int(j < (n+1)//2) for j in range(n)],
                          "signed": [(-1)**j*(j+1) for j in range(n)]}
                states.update({f"pulse{j}": pulse(n,j) for j in range(n-1)})
                for kind, xs in states.items():
                    yield group, kind, nu, 1, 1, xs
    elif method == "random":
        rng = random.Random(20261206)
        for i in range(48):
            n = rng.choice((3,4,5,7,9))
            nu = Q(rng.randrange(9),8)
            k = rng.randrange(n)
            u = [rng.randrange(13) for _ in range(n)]
            v = [rng.randrange(-12,13) for _ in range(n)]
            v[0], v[-1] = -rng.randint(1,12), rng.randint(1,12)
            a = rng.randint(-12,12)
            states = {"probe": [4*x for x in pulse(n,k)], "u": u, "v": v,
                      "sum": [x+y for x,y in zip(u,v)], "neg": [-x for x in v],
                      "const": [a]*n}
            for kind, xs in states.items():
                yield f"r{i:02d}", kind, nu, 1, 4, xs
    elif method == "wave":
        den = 2**40
        for n in (32,64,128):
            for nu in (Q(1,4),Q(1,2)):
                for offset in (0,1):
                    xs = [round(den*math.sin(2*math.pi*(j+0.5)/n))+offset*den for j in range(n)]
                    yield f"n{n}c{nu.denominator}", f"wave{offset}", nu, int(Q(n,4)/nu), den, xs


def tv(a):
    return sum(abs(x-a[i-1]) for i,x in enumerate(a))


def wave_template_witness(x, y, nu):
    """Exact consistency of (xR+xL)*c_minus+xC*c_centre=y-nu*xL, all cells."""
    basis = {}
    pivot_rows = []
    for j, target in enumerate(y):
        lhs = [x[(j+1)%len(x)]+x[j-1], x[j], target-nu*x[j-1]]
        for col in range(2):
            if lhs[col] == 0:
                continue
            if col in basis:
                a = lhs[col]
                lhs = [v-a*w for v,w in zip(lhs,basis[col])]
            else:
                basis[col] = [v/lhs[col] for v in lhs]
                pivot_rows.append(j)
                break
        else:
            if lhs[2] != 0:
                return {"kind":"inconsistent_stencil", "pivot_rows":pivot_rows, "cell":j,
                        "residual":str(lhs[2])}
    return None


def wave_metrics(case, n, nu, steps, kind, y):
    offset = int(kind[-1])
    theta = [2*math.pi*(j+0.5)/n for j in range(n)]
    errors = [abs(float(v)-(offset+math.sin(t-math.pi/2))) for v,t in zip(y,theta)]
    c = 2/n*sum((float(v)-offset)*math.cos(t) for v,t in zip(y,theta))
    s = 2/n*sum((float(v)-offset)*math.sin(t) for v,t in zip(y,theta))
    amplitude = math.hypot(c,s)
    delta = math.atan2(-c,s) - math.pi/2
    return dict(case=case,N=n,nu=str(nu),steps=steps,profile=kind,L1=sum(errors)/n,
                L2=math.sqrt(sum(e*e for e in errors)/n),Linf=max(errors),
                amplitude=amplitude,phase_error_rad=math.remainder(delta,2*math.pi) if amplitude>1e-12 else None)


def run(method, out):
    out.mkdir(parents=True, exist_ok=True)
    samples = list(trials(method))
    requests, records = [], []
    for c, case in enumerate(CASES,1):
        for group, kind, nu, steps, den, xs in samples:
            key = f"{case}.{group}.{kind}"
            requests.append(" ".join(map(str,[key,c,len(xs),nu.numerator,nu.denominator,steps,den,*xs])))
            records.append((key,case,group,kind,nu,steps,[Q(x,den) for x in xs]))
    data = ("\n".join(requests)+"\n").encode()
    (out/"inputs.txt.gz").write_bytes(gzip.compress(data,mtime=0))
    cmd = ["lean","--run","experiments/holdout/Driver.lean"]
    proc = subprocess.run(cmd,input=data,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
    (out/"outputs.tsv.gz").write_bytes(gzip.compress(proc.stdout,mtime=0))
    (out/"stderr.log").write_bytes(proc.stderr)
    proc.check_returncode()
    lines = proc.stdout.decode().splitlines()
    if len(lines) != len(records):
        raise ValueError("public function output row count mismatch")
    table = {(h,p): dict(case=h,property=p,method=method,verdict="U" if applicable(h,p) else "NA",
                           observations=0,failures=0,first=None) for h in CASES for p in PROPS}
    probes, pairs, waves = {}, {}, []
    for (key,h,group,kind,nu,steps,x), line in zip(records,lines):
        returned, f, last = line.split("\t")
        if returned != key:
            raise ValueError(f"wrong row {returned} for {key}")
        y = list(map(Q,f.split(",")))
        z = y if last=="=" else list(map(Q,last.split(",")))
        n = len(x)
        assert len(y)==len(z)==n

        def check(prop, witness):
            row = table[h,prop]
            if row["verdict"]=="NA":
                return
            row["observations"] += 1
            if witness is not None:
                row["failures"] += 1
                row["verdict"] = "R"
                if row["first"] is None:
                    row["first"] = {"input":key, **witness}

        stages = [(1,y)] if steps==1 else [(1,y),(steps,z)]
        for t, v in stages:
            for prop, base, actual, violated in [
                ("Mass",sum(x),sum(v),sum(v)!=sum(x)),
                ("Maximum",f"[{min(x)},{max(x)}]",f"[{min(v)},{max(v)}]",min(v)<min(x) or max(v)>max(x)),
                ("TVD",tv(x),tv(v),tv(v)>tv(x))]:
                check(prop,dict(step=t,initial=str(base),actual=str(actual)) if violated else None)
            if min(x)>=0:
                check("Nonnegative",dict(step=t,cell=v.index(min(v)),value=str(min(v))) if min(v)<0 else None)
            if min(x)==max(x):
                bad = next((j for j,vj in enumerate(v) if vj!=x[0]),None)
                check("Constant",dict(step=t,cell=bad,expected=str(x[0]),actual=str(v[bad])) if bad is not None else None)

        if method=="wave":
            check("Speed",wave_template_witness(x,y,nu))
            waves.append(wave_metrics(h,n,nu,steps,kind,z))
            continue
        if kind=="probe":
            k=x.index(1)
            cm,cc,cp=y[(k-1)%n],y[k],y[(k+1)%n]
            probes[h,group]=(key,cm,cc,cp)
            far=next((j for j in range(n) if (j-k)%n not in (n-1,0,1) and y[j]!=0),None)
            check("Speed",dict(kind="remote_impulse",cell=far,value=str(y[far])) if far is not None else None)
            check("Speed",dict(kind="moment",expected=str(nu),actual=str(cp-cm)) if cp-cm!=nu else None)
        probe,cm,cc,cp=probes[h,group]
        pred=[cm*x[(j+1)%n]+cc*x[j]+cp*x[j-1] for j in range(n)]
        bad=next((j for j in range(n) if y[j]!=pred[j]),None)
        check("Speed",dict(kind="pointwise",probe=probe,cell=bad,expected=str(pred[bad]),actual=str(y[bad])) if bad is not None else None)
        if method=="random":
            if kind in ("u","v"):
                pairs[h,group,kind]=y
            if kind in ("sum","neg"):
                v0=pairs[h,group,"v"]
                ref=[a+b for a,b in zip(pairs[h,group,"u"],v0)] if kind=="sum" else [-a for a in v0]
                bad=next((j for j in range(n) if y[j]!=ref[j]),None)
                check("Speed",dict(kind=kind,cell=bad,expected=str(ref[bad]),actual=str(y[bad])) if bad is not None else None)

    if method=="wave":
        for h in CASES:
            for nu in ("1/4","1/2"):
                for kind in ("wave0","wave1"):
                    grid=sorted((r for r in waves if (r["case"],r["nu"],r["profile"])==(h,nu,kind)),key=lambda r:r["N"])
                    orders=[math.log2(a["L2"]/b["L2"]) if min(a["L2"],b["L2"])>0 else None for a,b in zip(grid,grid[1:])]
                    phase=grid[-1]["phase_error_rad"]
                    ok=all(p is not None and p>=0.5 for p in orders) and phase is not None and abs(phase)<=math.pi/8
                    for row,order in zip(grid,[None]+orders):
                        row.update(order_from_coarse=order,group_diagnostic_pass=ok)
        dump(out/"waves.json",waves)
    dump(out/"cells.json",list(table.values()))
    print(method,"cases",len(CASES),"requests",len(records),"public grid updates",sum(r[5] for r in records),
          "refuted properties",sum(r["verdict"]=="R" for r in table.values()))


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("method", choices=METHODS)
    parser.add_argument("output",type=Path)
    args=parser.parse_args()
    run(args.method,args.output)
