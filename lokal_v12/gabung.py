"""Menggabungkan hasil run paralel di laptop (lokal_v12/<job>/hasil) ke eksperimen/hasil (file _v12).

Sesudah itu notebook utama dijalankan sekali di eksperimen/ (lihat jalankan_paralel.sh): run yang sudah ada dilewati,
lalu audit, waktu per ronde, lingkungan, dan uji statistik dihitung untuk semua dataset dan seed.
"""
import json, shutil
from pathlib import Path

import pandas as pd

DIR = Path(__file__).resolve().parent
HASIL = DIR.parent / "hasil"
KUNCI = ["dataset", "K", "metode", "algo", "eps", "seed"]

tabel = [pd.read_csv(p) for p in sorted(DIR.glob("*/hasil/hasil_utama_v12.csv"))]
h = pd.concat(tabel).drop_duplicates(KUNCI)
assert not h.duplicated(KUNCI).any()
h.to_csv(HASIL / "hasil_utama_v12.csv", index=False)

hp = {}
for p in sorted(DIR.glob("*/hasil/hiperparameter_v12.json")):
    b = json.loads(p.read_text())
    beda = [k for k in hp.keys() & b.keys() if (hp[k]["lr"], hp[k]["mu"]) != (b[k]["lr"], b[k]["mu"])]
    assert not beda, f"hiperparameter beda antar-job: {beda}"
    hp.update(b)
(HASIL / "hiperparameter_v12.json").write_text(json.dumps(hp, indent=1))
for p in DIR.glob("*/hasil/diagnosis_fednova_v12.json"):
    shutil.copy(p, HASIL / p.name)
print(f"{len(h)} run, {len(hp)} kunci hiperparameter, per dataset: {h.groupby('dataset').size().to_dict()}")
