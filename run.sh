#!/bin/bash
. /root/.bashrc

mkdir /RCA
cd /RCA

CURSOR_MODEL=${CURSOR_MODEL:-"composer-1.5"}

echo "[script] download logs from ${ARTIFACTS_URL}"
/downloader.sh ${ARTIFACTS_URL}

echo "[script] untar logs if any"
find /RCA -iname '*.tar.*' -exec sh -c 'file="{}"; tar -xvf $file && rm $file' \;

echo "[script] untar logs if any"
find /RCA -iname '*.tar.*' -exec sh -c 'file="{}"; tar -xvf $file && rm $file' \;


echo "[script] unzip logs if any"
find /RCA -iname '*.gz' -exec gzip -vd {} \;

echo "[script] find atop logs and convert to text"
find /RCA -iname 'atop_????????' -exec sh -c 'file="{}"; atop -p -r $file > $file.preparsed; echo $file' \;

echo "[script] run Agent with the model ${CURSOR_MODEL} and default prompt"
agent --trust --yolo -p --model "${CURSOR_MODEL}" < /root/default_prompt.txt
