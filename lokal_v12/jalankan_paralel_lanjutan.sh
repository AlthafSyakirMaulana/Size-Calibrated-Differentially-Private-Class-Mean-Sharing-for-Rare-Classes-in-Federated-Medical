#!/bin/zsh
# Lanjutan jalankan_paralel.sh (9 Desember 2026, 21.10). Skrip lama dijeda (kill -STOP) sebelum meluncurkan job 4 dan 5:
# - PathMNIST seed 3-9 dibagi ke 4 job, bukan 2, karena BloodMNIST dan ISIC hampir selesai dan inti CPU akan kosong;
# - fedsams_la ditambahkan ke notebook setelah job 1-3 dimulai, jadi run-nya untuk BloodMNIST dan ISIC (job 6, dijalankan
#   terpisah) dan PathMNIST seed 0-2 (job 9) memakai notebook yang loop-nya dibatasi ke fedsams_la saja.
# Hasil tidak berubah karena pembagian ini: RNG tiap run hanya bergantung pada seed, eps, metode, dan algoritma.
# Sisanya sama dengan skrip lama: tunggu semua job, gabung, lalu run akhir (audit, waktu, lingkungan, uji statistik).
set -e
cd "${0:A:h}"
E="${0:A:h:h}"
PY="$E/.venv/bin/python"
export OMP_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 FEDSAMS_UKUR_WAKTU=0
GAGAL="CellExecutionError\|Traceback (most recent call last)"

job() {   # job <folder> <dataset> <seed> [notebook]
  mkdir -p "$1/hasil"
  cp "${4:-$E/FedSAMS_eksperimen.ipynb}" "$1/FedSAMS_eksperimen.ipynb"
  ln -sfn "$E/fitur" "$1/fitur"
  (cd "$1" && FEDSAMS_DATASET="$2" FEDSAMS_SEED="$3" caffeinate -i "$PY" -m nbconvert --to notebook --execute \
     FedSAMS_eksperimen.ipynb --ExecutePreprocessor.timeout=-1 --output FedSAMS_eksperimen_hasil.ipynb > log.txt 2>&1)
}

HP3=3_pathmnist_0-2/hasil/hiperparameter_v12.json
until "$PY" -c "import json,sys; h=json.load(open('$HP3')); sys.exit(sum(k.startswith('pathmnist|') for k in h) < 18)" 2>/dev/null; do
  grep -q "$GAGAL" 3_pathmnist_0-2/log.txt && { echo "job 3 gagal sebelum hiperparameter selesai"; exit 1; }
  sleep 60
done
BARU=(4_pathmnist_3-4 5_pathmnist_5-6 7_pathmnist_7-8 8_pathmnist_9 9_fedsams_la_path_0-2)
for j in $BARU; do mkdir -p $j/hasil; cp $HP3 $j/hasil/; done
"$PY" - <<'EOF'
import json
nb = json.load(open("../FedSAMS_eksperimen.ipynb"))
c = "".join(nb["cells"][14]["source"])
lama = 'for metode in (METODE if algo == "fedavg" else UTAMA):'
assert c.count(lama) == 1
nb["cells"][14]["source"] = c.replace(lama, 'for metode in (["fedsams_la"] if algo == "fedavg" else []):   # job 9: hanya run yang belum ada di job 3').splitlines(keepends=True)
nb["cells"] = nb["cells"][:15]   # tanpa audit, skala K, waktu, lingkungan, uji (dihitung di run akhir)
json.dump(nb, open("9_fedsams_la_path_0-2/notebook_fedsams_la.ipynb", "w"), indent=1, ensure_ascii=False)
EOF
echo "$(date '+%H:%M') hiperparameter PathMNIST lengkap, job baru: $BARU"
job 4_pathmnist_3-4 pathmnist 3,4 &
job 5_pathmnist_5-6 pathmnist 5,6 &
job 7_pathmnist_7-8 pathmnist 7,8 &
job 8_pathmnist_9 pathmnist 9 &
job 9_fedsams_la_path_0-2 pathmnist 0,1,2 "$PWD/9_fedsams_la_path_0-2/notebook_fedsams_la.ipynb" &
wait

# job 1-3 (skrip lama) dan 6 (fedsams_la BloodMNIST dan ISIC) bukan anak skrip ini: tunggu output notebook-nya
for j in 1_bloodmnist 2_isic2019 3_pathmnist_0-2 6_fedsams_la_blood_isic $BARU; do
  until [ -f $j/FedSAMS_eksperimen_hasil.ipynb ]; do
    grep -q "$GAGAL" $j/log.txt && { echo "job $j gagal, lihat $j/log.txt"; exit 1; }
    sleep 60
  done
  ! grep -q "$GAGAL" $j/log.txt || { echo "job $j gagal, lihat $j/log.txt"; exit 1; }
done
echo "$(date '+%H:%M') semua job selesai"

"$PY" gabung.py
cd "$E"
FEDSAMS_UKUR_WAKTU=1 caffeinate -i "$PY" -m nbconvert --to notebook --execute FedSAMS_eksperimen.ipynb \
  --ExecutePreprocessor.timeout=-1 --output-dir hasil --output FedSAMS_eksperimen_hasil_v12 > lokal_v12/log_gabung.txt 2>&1
echo "$(date '+%H:%M') SELESAI"
