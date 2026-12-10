#!/bin/zsh
# Hasil draft v14 (file _v12): FedSAMS_eksperimen.ipynb dijalankan di Apple M2 (8 GB) dari fitur Kaggle di fitur/,
# dibagi ke 5 job paralel (maksimal 4 sekaligus karena RAM), lalu digabung dan dijalankan sekali lagi untuk audit,
# waktu per ronde (tanpa beban lain), lingkungan, dan uji statistik. Urutan sekuensial biasa: python ../jalankan.py.
set -e
cd "${0:A:h}"
E="${0:A:h:h}"
PY="$E/.venv/bin/python"
export OMP_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 FEDSAMS_UKUR_WAKTU=0

job() {   # job <folder> <dataset> <seed>
  mkdir -p "$1/hasil"
  cp "$E/FedSAMS_eksperimen.ipynb" "$1/"
  ln -sfn "$E/fitur" "$1/fitur"
  (cd "$1" && FEDSAMS_DATASET="$2" FEDSAMS_SEED="$3" caffeinate -i "$PY" -m nbconvert --to notebook --execute \
     FedSAMS_eksperimen.ipynb --ExecutePreprocessor.timeout=-1 --output FedSAMS_eksperimen_hasil.ipynb > log.txt 2>&1)
}

job 1_bloodmnist bloodmnist 0,1,2,3,4,5,6,7,8,9 &
job 2_isic2019 isic2019 0,1,2,3,4,5,6,7,8,9 &
job 3_pathmnist_0-2 pathmnist 0,1,2 &
pid3=$!
# job 4 dan 5 menunggu hiperparameter PathMNIST dari job 3 (18 kunci: 6 metode x 3 algoritma)
until "$PY" -c "import json,sys; h=json.load(open('3_pathmnist_0-2/hasil/hiperparameter_v12.json')); sys.exit(sum(k.startswith('pathmnist|') for k in h) < 18)" 2>/dev/null; do
  kill -0 $pid3 2>/dev/null || { echo "job 3 berhenti sebelum hiperparameter selesai"; exit 1; }
  sleep 60
done
for j in 4_pathmnist_3-6 5_pathmnist_7-9; do mkdir -p $j/hasil; cp 3_pathmnist_0-2/hasil/hiperparameter_v12.json $j/hasil/; done
job 4_pathmnist_3-6 pathmnist 3,4,5,6 &
job 5_pathmnist_7-9 pathmnist 7,8,9 &
wait

"$PY" gabung.py
cd "$E"
FEDSAMS_UKUR_WAKTU=1 caffeinate -i "$PY" -m nbconvert --to notebook --execute FedSAMS_eksperimen.ipynb \
  --ExecutePreprocessor.timeout=-1 --output-dir hasil --output FedSAMS_eksperimen_hasil_v12 > lokal_v12/log_gabung.txt 2>&1
echo SELESAI
