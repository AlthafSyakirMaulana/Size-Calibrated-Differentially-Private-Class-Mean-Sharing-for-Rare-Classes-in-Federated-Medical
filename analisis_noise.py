"""Galat rata-rata gabungan FedSAMS dibanding taksirannya, dan dibanding panjang rata-rata kelas (paper III-D, V-B, V-C).

Untuk tiap dataset, eps, seed, dan kelas, dengan rilis yang sama seperti di notebook:
  - aturan v14 (bobot count ber-noise, Pers. (3)): galat nyata |mu_hat - mu_eksak|^2 dibagi taksiran v_hat,
    dipisah menjadi noise (terhadap versi tanpa noise dari estimator yang sama) dan bias (sisanya);
  - akar v_hat dibagi panjang rata-rata kelas eksak sesudah dipusatkan, |mu_eksak - m_hat|;
  - aturan lama (top-a): galat nyata dibagi v_c(a_c), dan seberapa sering a_c dari count ber-noise berbeda dari a_c
    yang dipilih dengan count asli (bias seleksi, komentar 23 Feedback V3).
mu_eksak adalah rata-rata gabungan tanpa noise (FedCGS). Memakai sel Pengaturan, Klien, dan Privasi dari notebook
dan fitur di fitur/. Jalankan dari folder yang berisi notebook itu (eksperimen/ di proyek, folder utama repo GitHub):
    python analisis_noise.py
Hasil: hasil/analisis_noise_v12.csv (median per dataset, eps, dan jenis kelas).
"""
import json

import numpy as np
import pandas as pd

nb = json.load(open("FedSAMS_eksperimen.ipynb"))
g = {}
for i in (2, 6, 8):   # sel Pengaturan, Klien dan Persamaan (1), Privasi dan statistik
    exec(compile("".join(nb["cells"][i]["source"]), f"sel{i}", "exec"), g)
skenario, rilis_fedsams, statistik, C = g["skenario"], g["rilis_fedsams"], g["statistik"], g["C"]


def top_a(n_pakai, S_t, c, sig_s, d):   # aturan v13: klien dengan count terbesar, a_c meminimalkan a s^2 C^2 d / N(a)^2
    urut = np.argsort(-n_pakai[:, c])
    N = np.cumsum(n_pakai[urut, c])
    v = np.arange(1, len(N) + 1) * sig_s ** 2 * C ** 2 * d / N ** 2
    a = int(np.argmin(v)) + 1
    return urut[:a], v[a - 1]


baris = []
for nama in ["bloodmnist", "isic2019", "pathmnist"]:
    for seed in range(10):
        s = skenario(nama, seed)
        st = [statistik(X, y, s.M) for X, y in zip(s.X, s.y)]
        S_k = np.stack([a for a, _ in st])          # jumlah eksak per klien dan kelas
        n_k = np.stack([b for _, b in st])          # count eksak
        for eps in (1, 2, 4, 8):
            S_t, n_mentah, sig_s = rilis_fedsams(s, eps)
            n_t = np.maximum(n_mentah, 1.0)
            m_hat = S_t.sum((0, 1)) / n_t.sum()
            for c in range(s.M):
                eksak = S_k[:, c].sum(0) / n_k[:, c].sum()
                w = n_t[:, c]
                mu = w @ S_t[:, c] / (w @ w)                                   # Pers. (3)
                tanpa_noise = w @ S_k[:, c] / (w @ w)                          # bobot yang sama, jumlah tanpa noise
                v_hat = sig_s ** 2 * C ** 2 * s.d / (w @ w)                    # Pers. (3), kanan
                pilih, v_a = top_a(n_t, S_t, c, sig_s, s.d)
                pilih_asli, _ = top_a(n_k, S_t, c, sig_s, s.d)
                mu_a = S_t[pilih, c].sum(0) / n_t[pilih, c].sum()
                baris.append(dict(dataset=nama, seed=seed, eps=eps, kelas=c, langka=c in s.langka,
                                  rasio_galat=np.sum((mu - eksak) ** 2) / v_hat,
                                  rasio_noise=np.sum((mu - tanpa_noise) ** 2) / v_hat,
                                  rasio_bias=np.sum((tanpa_noise - eksak) ** 2) / v_hat,
                                  noise_per_sinyal=np.sqrt(v_hat) / np.linalg.norm(eksak - m_hat),
                                  galat_per_sinyal=np.linalg.norm(mu - eksak) / np.linalg.norm(eksak - m_hat),
                                  topa_rasio_galat=np.sum((mu_a - eksak) ** 2) / v_a,
                                  topa_a=len(pilih), topa_a_beda=set(pilih) != set(pilih_asli)))
        print(nama, "seed", seed, "selesai", flush=True)

df = pd.DataFrame(baris)
ringkas = (df.groupby(["dataset", "eps", "langka"])
           .agg(rasio_galat=("rasio_galat", "median"), rasio_noise=("rasio_noise", "median"),
                rasio_bias=("rasio_bias", "median"), noise_per_sinyal=("noise_per_sinyal", "median"),
                galat_per_sinyal=("galat_per_sinyal", "median"), topa_rasio_galat=("topa_rasio_galat", "median"),
                topa_a=("topa_a", "median"), topa_a_beda=("topa_a_beda", "mean"), n=("rasio_galat", "size"))
           .round(3))
ringkas.to_csv("hasil/analisis_noise_v12.csv")
print(ringkas.to_string())
assert (df.rasio_noise > 0).all() and len(df) == 10 * 4 * (8 + 8 + 9)
