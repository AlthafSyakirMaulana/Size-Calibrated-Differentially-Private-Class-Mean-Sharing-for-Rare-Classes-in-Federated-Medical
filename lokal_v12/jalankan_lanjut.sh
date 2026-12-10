#!/bin/zsh
# Lanjutan setelah semua job dihentikan (10 Desember 2026, 00.05): laptop sempat tidur dan baterai tinggal 29%.
# Job 3, 4, 5, 7, dan 10 dilanjutkan di foldernya dengan salinan notebook masing-masing: run yang sudah tersimpan di
# hasil/ dilewati, jadi hasilnya sama dengan run tanpa henti. Sesudah itu gabung.py dan run akhir, seperti skrip lanjutan.
# Jalankan dengan charger terpasang dan tanpa beban lain, karena run akhir mengukur waktu per ronde.
set -e
cd "${0:A:h}"
E="${0:A:h:h}"
PY="$E/.venv/bin/python"
export OMP_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 FEDSAMS_UKUR_WAKTU=0
GAGAL="CellExecutionError\|Traceback (most recent call last)"

lanjut() {   # lanjut <folder> <seed>; log sebelumnya disimpan dengan jam penghentian
  [ ! -f "$1/log.txt" ] || mv "$1/log.txt" "$1/log_sampai_henti_$(date +%m%d%H%M).txt"
  (cd "$1" && FEDSAMS_DATASET=pathmnist FEDSAMS_SEED="$2" caffeinate -i "$PY" -m nbconvert --to notebook --execute \
     FedSAMS_eksperimen.ipynb --ExecutePreprocessor.timeout=-1 --output FedSAMS_eksperimen_hasil.ipynb > log.txt 2>&1)
}
lanjut 3_pathmnist_0-2 0,1 &
lanjut 4_pathmnist_3-4 3,4 &
lanjut 5_pathmnist_5-6 5,6 &
lanjut 7_pathmnist_7-8 7,8 &
lanjut 10_pathmnist_2 2 &
wait

for j in 1_bloodmnist 2_isic2019 3_pathmnist_0-2 4_pathmnist_3-4 5_pathmnist_5-6 6_fedsams_la_blood_isic \
         7_pathmnist_7-8 8_pathmnist_9 9_fedsams_la_path_0-2 10_pathmnist_2; do
  [ -f $j/FedSAMS_eksperimen_hasil.ipynb ] && ! grep -q "$GAGAL" $j/log.txt || { echo "job $j gagal, lihat $j/log.txt"; exit 1; }
done
echo "$(date '+%H:%M') semua job selesai"

"$PY" gabung.py
cd "$E"
FEDSAMS_UKUR_WAKTU=1 caffeinate -i "$PY" -m nbconvert --to notebook --execute FedSAMS_eksperimen.ipynb \
  --ExecutePreprocessor.timeout=-1 --output-dir hasil --output FedSAMS_eksperimen_hasil_v12 > lokal_v12/log_gabung.txt 2>&1
echo "$(date '+%H:%M') SELESAI"
